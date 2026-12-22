#!/usr/bin/env bash
# Lists your OpenCode prompts and replies in a date range, one row per message, from the local OpenCode service.
# Only sessions in quest-ai-orchestrator or a repository registered in local/workspace.yaml are included;
# sessions in any other directory are excluded before their messages are fetched.
# Directories are reported as aliases, never absolute paths. Timesheet runs (agent "activity") are dropped.
# Titles are sanitised (emails, URLs, UUIDs and long numbers redacted, truncated) or omitted when the
# profile says "OpenCode titles: off".
# Usage: oc-activity.sh SINCE UNTIL   (inclusive dates, YYYY-MM-DD)
# Output: TSV with a header row. Read-only: uses only `opencode api get`.
set -euo pipefail

usage="usage: oc-activity.sh SINCE UNTIL"
if [[ $# -ne 2 ]]; then
  echo "$usage" >&2
  exit 2
fi
since="$1"
until="$2"
date_re='^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
if [[ ! $since =~ $date_re || ! $until =~ $date_re ]]; then
  echo "SINCE and UNTIL must be YYYY-MM-DD" >&2
  exit 2
fi

hub="$(cd "$(dirname "$0")/../../../.." && pwd)"
profile="${ACTIVITY_PROFILE:-$HOME/.config/opencode/activity/profile.md}"
profile_tz="$(grep -oE 'Timezone[^A-Za-z]*[A-Za-z_]+/[A-Za-z0-9_+/-]+' "$profile" 2>/dev/null | head -1 | sed -E 's/^Timezone[^A-Za-z]*//' || true)"
default_tz="$(sed -n 's/^timezone:[[:space:]]*//p' "$hub/config/timesheet-defaults.yaml" 2>/dev/null | head -1 || true)"
export TZ="${ACTIVITY_TZ:-${profile_tz:-${default_tz:-Europe/London}}}"

python3 - "$since" "$until" "$hub" "$profile" <<'PY'
import datetime
import json
import re
import subprocess
import sys
from pathlib import Path

since, until, hub, profile = sys.argv[1], sys.argv[2], Path(sys.argv[3]), Path(sys.argv[4])
start = datetime.datetime.fromisoformat(since).astimezone()
end = (datetime.datetime.fromisoformat(until) + datetime.timedelta(days=1)).astimezone()
start_ms, end_ms = start.timestamp() * 1000, end.timestamp() * 1000


def unquote(value):
    value = value.strip()
    if value.startswith('"'):
        return json.loads(value)
    if value.startswith("'") and value.endswith("'"):
        return value[1:-1].replace("''", "'")
    return value


# Registered directories -> alias. Longest match wins.
aliases = {str(hub): "quest-ai-orchestrator"}
workspace = hub / "local" / "workspace.yaml"
if not workspace.exists():
    sys.exit("local/workspace.yaml not found; run bin/qai init (or /setup projects)")
in_paths = False
for line in workspace.read_text(encoding="utf-8").splitlines():
    if not line.strip() or line.lstrip().startswith("#"):
        continue
    if line.startswith("speckit:"):
        aliases[unquote(line.split(":", 1)[1])] = "quest-ai-speckit"
        in_paths = False
    elif line.startswith("paths:"):
        in_paths = True
    elif in_paths and line.startswith("  ") and ":" in line:
        name, path = line.strip().split(":", 1)
        aliases[unquote(path)] = name.strip()
    else:
        in_paths = False


def alias_for(directory):
    best = None
    for path, alias in aliases.items():
        path = path.rstrip("/")
        if directory == path or directory.startswith(path + "/"):
            if best is None or len(path) > len(best[0]):
                best = (path, alias)
    if not best:
        return None, ""
    rest = directory[len(best[0]):].lstrip("/")
    return best[1], rest


profile_text = profile.read_text(encoding="utf-8") if profile.exists() else ""
mode = re.search(r"OpenCode titles\W*(off|sanitised|sanitized)", profile_text, re.I)
titles_off = bool(mode and mode.group(1).lower() == "off")

REDACTIONS = (
    (re.compile(r"[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}"), "[email]"),
    (re.compile(r"https?://\S+"), "[url]"),
    (re.compile(r"\b[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}\b"), "[id]"),
    (re.compile(r"(?<![\w-])\d{5,}"), "[number]"),
)


def clean(value):
    return " ".join(str(value or "").split())


def sanitise(title):
    title = clean(title)
    for pattern, replacement in REDACTIONS:
        title = pattern.sub(replacement, title)
    return title[:60]


def api(path):
    out = subprocess.run(["opencode", "api", "get", path], capture_output=True, text=True, check=True).stdout
    data = json.loads(out)
    return data.get("data", data) if isinstance(data, dict) else data


excluded = 0
print("source\tdatetime\twhere\tsession\tagent\tkind\ttickets\ttitle")
for session in api("/api/session?limit=1000&parentID=null"):
    times = session.get("time") or {}
    if times.get("updated", 0) < start_ms or times.get("created", 0) >= end_ms:
        continue
    agent = clean(session.get("agent"))
    if agent == "activity":
        continue
    directory = str((session.get("location") or {}).get("directory", "")).rstrip("/")
    alias, rest = alias_for(directory)
    if alias is None:
        excluded += 1
        continue
    raw_title = clean(session.get("title"))
    tickets = " ".join(dict.fromkeys(re.findall(r"DIY-\d+", (raw_title + " " + rest).upper())))
    title = "" if titles_off else sanitise(raw_title)
    for message in api(f"/api/session/{session['id']}/message"):
        kind = message.get("type")
        mtimes = message.get("time") or {}
        stamp = mtimes.get("completed") if kind == "assistant" else mtimes.get("created")
        if kind not in ("user", "assistant") or not stamp or not start_ms <= stamp < end_ms:
            continue
        when = datetime.datetime.fromtimestamp(stamp / 1000).astimezone().isoformat(timespec="seconds")
        print("\t".join(["opencode", when, alias, session["id"], agent, kind, tickets, title]))
if excluded:
    print(f"excluded {excluded} session(s) outside quest-ai-orchestrator and registered repositories", file=sys.stderr)
PY
