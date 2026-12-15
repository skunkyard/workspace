#!/bin/sh
# Claude Code status line, four lines:
#   model · full path · repo:name branch:name
#   session name · goal
#   context used · tokens in / out
#   5-hour and 7-day usage left, with reset times
# Point ~/.claude/settings.json at it: "statusLine": {"type": "command", "command": "sh ~/code/statusline.sh"}
input=$(cat)
get() { echo "$input" | jq -r "$1 // empty"; }

model=$(get '.model.display_name')
dir=$(get '.workspace.current_dir')
branch=$([ -n "$dir" ] && git -C "$dir" --no-optional-locks symbolic-ref --short HEAD 2>/dev/null)
name=$(get '.session_name')
goal_file="$HOME/.claude/session-goals/$(get '.session_id')"
goal=$([ -f "$goal_file" ] && head -n 1 "$goal_file")

# Line 1: where you are.
printf '%s · %s' "${model:-Claude}" "$dir"
repo=$([ -n "$dir" ] && git -C "$dir" rev-parse --show-toplevel 2>/dev/null)
[ -n "$repo" ] && printf ' · repo:%s branch:%s' "$(basename "$repo")" "${branch:-detached}"
printf '\n'

# Line 2: what this session is for.
printf 'session: %s · goal: %s\n' "${name:-unnamed, use /rename}" "${goal:-not set}"

# Line 3: context and tokens.
pct=$(get '.context_window.used_percentage')
tin=$(get '.context_window.total_input_tokens')
tout=$(get '.context_window.total_output_tokens')
printf 'ctx: %s%%' "$(printf '%.0f' "${pct:-0}")"
[ -n "$tin" ] && awk -v i="$tin" -v o="${tout:-0}" 'BEGIN { printf " · tokens: %.1fK in / %.1fK out", i/1000, o/1000 }'
printf '\n'

# Line 4: plan usage left. rate_limits appears only on Pro, Max, and Ultra, after the first reply.
left() {
  used=$(get ".rate_limits.$1.used_percentage")
  at=$(get ".rate_limits.$1.resets_at")
  [ -z "$used" ] && return
  # date -d is Linux; date -r is macOS (on Linux, -r reads a file).
  when=$({ date -d "@$at" "$3" 2>/dev/null || date -r "$at" "$3"; } | tr '[:upper:]' '[:lower:]' | tr -s ' ' | sed 's/^ //')
  awk -v u="$used" -v n="$2" -v w="$when" 'BEGIN { printf "%s: %.0f%% left (resets %s)", n, 100 - u, w }'
}
five=$(left five_hour 5h '+%l:%M%p')
week=$(left seven_day week '+%a %l:%M%p')
printf '%s' "${five:-5h: n/a}"
[ -n "$week" ] && printf ' · %s' "$week"
printf '\n'
