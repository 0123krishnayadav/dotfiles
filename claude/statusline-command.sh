#!/bin/bash
# Status line: model effort · context %left · 5h/7d limits %left · dir ·
# git branch · session name.
# Missing parts are skipped.
input=$(cat)

# Context % left counts against autoCompactWindow (set by setup.sh), not the
# full window: a 1M session compacts at 256k.
COMPACT_AT=$(jq -r '.autoCompactWindow | numbers' ~/.claude/settings.json 2>/dev/null)
[[ "$COMPACT_AT" =~ ^[0-9]+$ ]] || COMPACT_AT=256000

US=$'\x1f'
IFS="$US" read -r model effort dir name context context_size five reset5 week reset7 < <(
  echo "$input" | jq -r --argjson compact_at "$COMPACT_AT" '
    def left: if . == null then "" else (100 - .) | round | tostring end;
    def window_size: if . == null then "" elif . >= 1000000 then "\((. / 1000000 * 10 | round) / 10)M" elif . >= 1000 then "\((. / 1000 | round))K" else tostring end;
    def until: if . == null or . <= now then "" else (. - now) / 60 | ceil as $m |
      if $m >= 1440 then "\($m / 1440 | floor)d"
      elif $m >= 60 then "\($m / 60 | floor)h"
      else "\($m)m" end end;
    [ .model.display_name // "",
      .effort.level // "",
      .workspace.current_dir // .cwd // "",
      .session_name // "",
      # Count the tokens in context: the used_percentage field is not a share
      # of context_window_size, so it cannot be rescaled to the compact limit.
      (.context_window as $c
        | ([$c.context_window_size // $compact_at, $compact_at] | min) as $limit
        | if $c.current_usage != null then
            ($c.current_usage | (.input_tokens // 0) + (.cache_creation_input_tokens // 0) + (.cache_read_input_tokens // 0)) as $used
            | [100 - $used * 100 / $limit, 0] | max | round | tostring
          elif $c.remaining_percentage != null then $c.remaining_percentage | round | tostring
          else "" end),
      ([.context_window.context_window_size // empty, $compact_at] | min | window_size),
      (.rate_limits.five_hour.used_percentage | left),
      (.rate_limits.five_hour.resets_at | until),
      (.rate_limits.seven_day.used_percentage | left),
      (.rate_limits.seven_day.resets_at | until)
    ] | join("\u001f")' 2>/dev/null
)

branch=""
[ -n "$dir" ] && branch=$(git --no-optional-locks -C "$dir" branch --show-current 2>/dev/null)

short_dir="$dir"
case "$dir" in "$HOME"*) short_dir="~${dir#"$HOME"}" ;; esac

parts=()
add() { # add R;G;B TEXT
  [ -n "$2" ] && parts+=("$(printf '\033[38;2;%sm%s\033[0m' "$1" "$2")")
}

label="$model"
[ -n "$effort" ] && label="${label:+$label }$effort"

add "229;200;144" "$label"
[ -n "$context" ] && add "203;166;247" "ctx ${context}% left${context_size:+ ($context_size)}"
[ -n "$five" ] && add "243;139;168" "5h $five%${reset5:+ ($reset5)}"
[ -n "$week" ] && add "148;226;213" "7d $week%${reset7:+ ($reset7)}"
add "166;227;161" "$short_dir"
add "137;180;250" "$branch"
add "203;166;247" "$name"

sep=$'\033[38;2;108;112;134m · \033[0m'
out=""
for p in "${parts[@]}"; do out="${out:+$out$sep}$p"; done
printf '%s\n' "$out"
