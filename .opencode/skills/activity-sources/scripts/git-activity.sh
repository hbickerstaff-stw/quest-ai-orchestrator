#!/usr/bin/env bash
# Lists your git commits and local reflog events (checkouts, commits, rebases) in the repositories you
# registered with bin/qai (local/workspace.yaml: quest-ai-speckit plus each service path).
# Usage: git-activity.sh SINCE UNTIL   (inclusive dates, YYYY-MM-DD)
# Author emails come from the Identity section of ~/.config/opencode/activity/profile.md (or ACTIVITY_PROFILE).
# Timezone comes from the profile's Time section, defaulting to config/timesheet-defaults.yaml.
# Output: TSV with a header row. Read-only: runs only git log and git reflog.
set -euo pipefail

usage="usage: git-activity.sh SINCE UNTIL"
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

# Prints: TZ=<zone>, then EMAIL=<address> lines, then REPO=<name>\t<path> lines.
config="$(python3 - "$hub" "$profile" <<'PY'
import re, sys
from pathlib import Path

hub, profile = Path(sys.argv[1]), Path(sys.argv[2])
if not profile.exists():
    sys.exit(f"timesheet profile not found: {profile}; run /setup timesheets")
text = profile.read_text(encoding="utf-8")

def section(name):
    # Any heading level, optional numbering or bold, case-insensitive: "## Identity", "# 1. Identity", "## **Time**".
    match = re.search(rf"^#+\s*(?:\d+\.\s*)?\**{name}\**\s*$(.*?)(?=^#+\s|\Z)", text, re.M | re.S | re.I)
    return match.group(1) if match else ""

emails = sorted(set(re.findall(r"[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}", section("Identity"))))
if not emails:
    sys.exit(f"no git author emails in the Identity section of {profile}")
tz = re.search(r"Timezone\W*?([A-Za-z][A-Za-z0-9_+\-]*(?:/[A-Za-z0-9_+\-]+)*)", section("Time"), re.I)
if not tz:
    defaults = hub / "config" / "timesheet-defaults.yaml"
    tz = re.search(r"^timezone:\s*(\S+)", defaults.read_text(encoding="utf-8"), re.M) if defaults.exists() else None
zone = tz.group(1) if tz else "Europe/London"
try:
    from zoneinfo import ZoneInfo
    ZoneInfo(zone)
except Exception:
    sys.exit(f"invalid timezone '{zone}' in {profile}")
print(f"TZ={zone}")
for email in emails:
    print(f"EMAIL={email}")

workspace = hub / "local" / "workspace.yaml"
if not workspace.exists():
    sys.exit("local/workspace.yaml not found; run bin/qai init (or /setup projects)")
def unquote(value):
    value = value.strip()
    if value.startswith('"'):
        import json
        return json.loads(value)
    if value.startswith("'") and value.endswith("'"):
        return value[1:-1].replace("''", "'")
    return value

in_paths = False
for line in workspace.read_text(encoding="utf-8").splitlines():
    if not line.strip() or line.lstrip().startswith("#"):
        continue
    if line.startswith("speckit:"):
        print(f"REPO=quest-ai-speckit\t{unquote(line.split(':', 1)[1])}")
        in_paths = False
    elif line.startswith("paths:"):
        in_paths = True
    elif in_paths and line.startswith("  ") and ":" in line:
        name, path = line.strip().split(":", 1)
        print(f"REPO={name.strip()}\t{unquote(path)}")
    else:
        in_paths = False
PY
)"

export TZ="$(printf '%s\n' "$config" | sed -n 's/^TZ=//p')"
author_args=()
while IFS= read -r email; do
  [[ -n $email ]] && author_args+=("--author=<${email//./\\.}>")
done < <(printf '%s\n' "$config" | sed -n 's/^EMAIL=//p')

printf 'source\tdatetime\trepo\tref\tid\ttickets\tsummary\n'

printf '%s\n' "$config" | sed -n 's/^REPO=//p' | while IFS=$'\t' read -r rel repo; do
  if [[ ! -e "$repo/.git" ]]; then
    echo "skipped (not a git repository): $rel $repo" >&2
    continue
  fi
  name="${rel//%/%%}"

  # --since/--until filter on committer date; post-filter on the author date that is printed.
  { git -C "$repo" log --exclude=refs/stash --all --source --regexp-ignore-case "${author_args[@]}" \
      --since="$since 00:00:00" --until="$until 23:59:59" \
      --date=iso-strict-local --format="commit%x09%ad%x09${name}%x09%S%x09%h%x09%s" 2>/dev/null || true; } \
    | awk -F'\t' -v s="$since" -v u="$until" 'substr($2, 1, 10) >= s && substr($2, 1, 10) <= u'

  { git -C "$repo" reflog show --date=iso-strict-local \
      --format="reflog%x09%gd%x09${name}%x09HEAD%x09%h%x09%gs" 2>/dev/null || true; } \
    | sed -E 's/^reflog\tHEAD@\{([^}]*)\}\t/reflog\t\1\t/' \
    | awk -F'\t' -v s="$since" -v u="$until" 'substr($2, 1, 10) >= s && substr($2, 1, 10) <= u'
done | awk -F'\t' 'BEGIN { OFS = "\t" }
{
  keys = ""
  text = toupper($4 " " $6)
  while (match(text, /DIY-[0-9]+/)) {
    key = substr(text, RSTART, RLENGTH)
    if (index(" " keys " ", " " key " ") == 0) keys = (keys == "" ? key : keys " " key)
    text = substr(text, RSTART + RLENGTH)
  }
  print $1, $2, $3, $4, $5, keys, $6
}'
