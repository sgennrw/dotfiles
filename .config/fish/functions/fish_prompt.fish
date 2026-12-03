function fish_prompt
  set -l last_status $status
  set -l blue (set_color 3b82f6)
  set -l dir_bg (set_color --bold --background=3b82f6 ffffff)
  set -l dir_arrow (set_color 3b82f6)
  set -l cyan (set_color 87d7ff)
  set -l red (set_color ff6b6b)
  set -l normal (set_color normal)

  set -l folder_icon ''
  if test "$PWD" = "$HOME"
    set folder_icon ''
  end

  printf '\n%s  %s %s  %s%s%s' "$dir_bg" "$folder_icon" (prompt_pwd) "$normal" "$dir_arrow" "$normal"
  printf '%s%s%s' "$cyan" (fish_git_prompt '  %s' | string collect) "$normal"

  if test $last_status -eq 0
    printf '\n%s➜%s ' "$blue" "$normal"
  else
    printf '\n%s➜%s ' "$red" "$normal"
  end
end
