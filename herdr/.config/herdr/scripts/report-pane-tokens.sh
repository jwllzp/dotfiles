#!/bin/sh
# Report custom tokens for the current pane, shown in herdr agent rows
# ([ui.sidebar.agents] rows in config.toml). Called from Claude Code hooks.
#   $branch -> current git branch; outside a branch (detached HEAD, not a repo)
#              falls back to the worktree/checkout directory name
# No-op outside herdr; never fails.
[ -n "$HERDR_PANE_ID" ] || exit 0
HERDR=${HERDR_BIN_PATH:-herdr}

branch=$(git branch --show-current 2>/dev/null)
if [ -z "$branch" ]; then
  top=$(git rev-parse --show-toplevel 2>/dev/null) || top=$PWD
  branch=$(basename "$top")
fi

common=$(git rev-parse --path-format=absolute --git-common-dir 2>/dev/null)
if [ -n "$common" ]; then
  case $common in
    */.git) repo=$(basename "$(dirname "$common")") ;;
    *) repo=$(basename "$common" .git) ;;
  esac
else
  repo=$(basename "$PWD")
fi
# Abbreviate: first letter of each _/-/./space-separated word, numbers kept whole
# (jym_tracker -> jt, advent_of_code_2026 -> aoc2026, dotfiles -> d).
repo=$(printf '%s\n' "$repo" | awk -F'[-_. ]+' '{
  s = ""
  for (i = 1; i <= NF; i++) if ($i != "") s = s ($i ~ /^[0-9]+$/ ? $i : substr($i, 1, 1))
  print tolower(s)
}')

"$HERDR" pane report-metadata "$HERDR_PANE_ID" --source git \
  --token repo="$repo" --token branch="$branch" >/dev/null 2>&1
exit 0
