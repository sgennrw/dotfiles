function fish_prompt
  set -l last_status $status
  set -l blue (set_color 5faaff)
  set -l blue_bold (set_color --bold 5faaff)
  set -l cyan (set_color 87d7ff)
  set -l red (set_color ff6b6b)
  set -l normal (set_color normal)

  printf '%s%s%s' $blue_bold (prompt_pwd) $normal
  printf '%s%s%s' $cyan (fish_git_prompt '  %s') $normal

  if test $last_status -eq 0
    printf '\n%s❯%s ' $blue $normal
  else
    printf '\n%s❯%s ' $red $normal
  end
end
