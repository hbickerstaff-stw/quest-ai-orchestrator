#!/usr/bin/env bash
# Lists your OpenCode prompts and replies in a date range, one row per message, from the local OpenCode service.
# Usage: oc-activity.sh SINCE UNTIL   (inclusive dates, YYYY-MM-DD, local timezone)
# Output: TSV with a header row. Read-only: uses only `opencode api get`.
set -euo pipefail

usage="usage: oc-activity.sh SINCE UNTIL"
since="${1:?$usage}"
until="${2:?$usage}"
profile="${ACTIVITY_PROFILE:-$HOME/.config/opencode/activity/profile.md}"
profile_tz="$(grep -oE 'Timezone:[[:space:]]*[A-Za-z_]+/[A-Za-z_]+' "$profile" 2>/dev/null | head -1 | sed -E 's/Timezone:[[:space:]]*//' || true)"
defaults="$(cd "$(dirname "$0")/../../../.." && pwd)/config/timesheet-defaults.yaml"
default_tz="$(sed -n 's/^timezone:[[:space:]]*//p' "$defaults" 2>/dev/null | head -1 || true)"
export TZ="${ACTIVITY_TZ:-${profile_tz:-${default_tz:-Europe/London}}}"
if [[ $# -ne 2 ]]; then
  echo "$usage" >&2
  exit 2
fi

date_re='^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
if [[ ! $since =~ $date_re || ! $until =~ $date_re ]]; then
  echo "SINCE and UNTIL must be YYYY-MM-DD" >&2
  exit 2
fi

python3 - "$since" "$until" <<'PY'
import datetime
import json
import subprocess
import sys

since, until = sys.argv[1], sys.argv[2]
start = datetime.datetime.fromisoformat(since).astimezone()
end = (datetime.datetime.fromisoformat(until) + datetime.timedelta(days=1)).astimezone()
start_ms, end_ms = start.timestamp() * 1000, end.timestamp() * 1000


def api(path):
    out = subprocess.run(["opencode", "api", "get", path], capture_output=True, text=True, check=True).stdout
    data = json.loads(out)
    return data.get("data", data) if isinstance(data, dict) else data


def clean(value):
    return " ".join(str(value or "").split())


print("source\tdatetime\tdirectory\tsession\tagent\tkind\ttitle")
for session in api("/api/session?limit=1000&parentID=null"):
    times = session.get("time") or {}
    if times.get("updated", 0) < start_ms or times.get("created", 0) >= end_ms:
        continue
    directory = (session.get("location") or {}).get("directory", "")
    for message in api(f"/api/session/{session['id']}/message"):
        kind = message.get("type")
        mtimes = message.get("time") or {}
        stamp = mtimes.get("completed") if kind == "assistant" else mtimes.get("created")
        if kind not in ("user", "assistant") or not stamp or not start_ms <= stamp < end_ms:
            continue
        when = datetime.datetime.fromtimestamp(stamp / 1000).astimezone().isoformat(timespec="seconds")
        print("\t".join(["opencode", when, directory, session["id"], clean(session.get("agent")), kind, clean(session.get("title"))]))
PY
