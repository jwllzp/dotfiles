#!/bin/sh
# Report custom tokens for the current pane, shown in herdr agent rows
# ([ui.sidebar.agents] rows in config.toml). Called from Claude Code hooks.
#   $branch -> current git branch
#   $ws     -> workspace label abbreviated to initials; digit runs kept whole
#              advent_of_code_2026 -> aoc2026, gym_tracker -> gt, dotfiles -> dotfiles
# No-op outside herdr; never fails.
[ -n "$HERDR_PANE_ID" ] || exit 0
HERDR=${HERDR_BIN_PATH:-herdr}

branch=$(git branch --show-current 2>/dev/null)

label=$("$HERDR" workspace get "${HERDR_WORKSPACE_ID:-}" </dev/null 2>/dev/null |
  sed -n 's/.*"label":"\([^"]*\)".*/\1/p')
ws=$(printf '%s\n' "$label" | awk '{
  n = split($0, p, /[-_. ]+/)
  if (n <= 1) { print $0; exit }
  out = ""
  for (i = 1; i <= n; i++) {
    if (p[i] == "") continue
    out = out (p[i] ~ /^[0-9]+$/ ? p[i] : tolower(substr(p[i], 1, 1)))
  }
  print out
}')

"$HERDR" pane report-metadata "$HERDR_PANE_ID" --source git \
  --token branch="$branch" --token ws="$ws" >/dev/null 2>&1
exit 0
