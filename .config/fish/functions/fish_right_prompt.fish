function fish_right_prompt
  set -l last_status $status
  set -l normal (set_color normal)
  set -l muted (set_color 5f87af)
  set -l red (set_color ff6b6b)

  if test $last_status -ne 0
    printf '%s✘ %d%s ' "$red" "$last_status" "$normal"
  end

  if test -n "$CMD_DURATION"; and test "$CMD_DURATION" -ge 2000
    set -l secs (math -s1 "$CMD_DURATION / 1000")
    printf '%s%ss%s' "$muted" "$secs" "$normal"
  end
end
