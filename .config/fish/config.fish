# --- Homebrew ---
# Login shells do not always inherit Homebrew's PATH (notably on Apple Silicon).
if type -q brew
  env SHELL=(status fish-path) brew shellenv | source
else if test -x /opt/homebrew/bin/brew
  env SHELL=(status fish-path) /opt/homebrew/bin/brew shellenv | source
else if test -x /usr/local/bin/brew
  env SHELL=(status fish-path) /usr/local/bin/brew shellenv | source
end

# --- user binaries (e.g. ~/.local/bin/nvim takes precedence over /usr/local/bin) ---
test -d "$HOME/.local/bin"; and fish_add_path -g "$HOME/.local/bin"

# --- editor ---
set -gx EDITOR nvim
set -gx VISUAL nvim

# --- node: n ---
set -gx N_PREFIX "$HOME/.n"
fish_add_path -g "$N_PREFIX/bin"

# --- python: pyenv ---
set -gx PYENV_ROOT "$HOME/.pyenv"
test -d "$PYENV_ROOT/bin"; and fish_add_path -g "$PYENV_ROOT/bin"
test -d "$PYENV_ROOT/shims"; and fish_add_path -g "$PYENV_ROOT/shims"
if type -q pyenv
  function pyenv
    functions -e pyenv
    command pyenv init - --no-rehash fish | source
    pyenv $argv
  end
end

# --- pnpm ---
set -gx PNPM_HOME "$HOME/Library/pnpm"
fish_add_path -g "$PNPM_HOME"

# --- bun ---
set -gx BUN_INSTALL "$HOME/.bun"
fish_add_path -g "$BUN_INSTALL/bin"

# --- rust/cargo ---
if test -s "$HOME/.local/bin/env.fish"
  source "$HOME/.local/bin/env.fish"
else if test -d "$HOME/.cargo/bin"
  fish_add_path -g "$HOME/.cargo/bin"
end

# --- appearance: minimal blue ---
if status is-interactive
  set -g fish_greeting
  set -g fish_prompt_pwd_dir_length 0

  # Syntax highlighting (blue-first, high-contrast, easy to read)
  set -g fish_color_normal normal
  set -g fish_color_command 5fd787 --bold
  set -g fish_color_keyword 87d7ff --bold
  set -g fish_color_param normal
  set -g fish_color_valid_path --underline
  set -g fish_color_option 87d7ff
  set -g fish_color_quote ffd787
  set -g fish_color_escape afafff
  set -g fish_color_operator afafff
  set -g fish_color_redirection c4a7e7
  set -g fish_color_end 5f87af
  set -g fish_color_comment 7f8c98
  set -g fish_color_autosuggestion 7f8c98
  set -g fish_color_error ff6b6b --bold
  set -g fish_color_selection --background=264f78
  set -g fish_color_search_match --background=264f78
  set -g fish_color_history_current --bold

  # Completion pager
  set -g fish_pager_color_prefix 5faaff --bold --underline
  set -g fish_pager_color_completion normal
  set -g fish_pager_color_description 7f8c98 --italics
  set -g fish_pager_color_progress 87d7ff --background=1e3a5f
  set -g fish_pager_color_selected_background --background=264f78
  set -g fish_pager_color_selected_prefix 87d7ff --bold --underline
  set -g fish_pager_color_selected_completion ffffff --bold
  set -g fish_pager_color_selected_description 87d7ff

  # Git prompt
  set -g __fish_git_prompt_showcolorhints 1
  set -g __fish_git_prompt_showdirtystate 1
  set -g __fish_git_prompt_showstagedstate 1
  set -g __fish_git_prompt_showuntrackedfiles 1
  set -g __fish_git_prompt_showupstream informative
  set -g __fish_git_prompt_char_dirtystate '*'
  set -g __fish_git_prompt_char_stagedstate '+'
  set -g __fish_git_prompt_char_untrackedfiles '?'
  set -g __fish_git_prompt_char_cleanstate ''
  set -g __fish_git_prompt_color_branch 87d7ff
  set -g __fish_git_prompt_color_dirtystate ffd787
  set -g __fish_git_prompt_color_stagedstate 5fd787
  set -g __fish_git_prompt_color_untrackedfiles 5f87af
  set -g __fish_git_prompt_color_upstream 5f87af

  # Colored ls (macOS/BSD)
  set -gx CLICOLOR 1
  set -gx LSCOLORS "Exfxcxdxbxegedabagacad"
end

# --- ripgrep ---
set -gx RIPGREP_CONFIG_PATH "$HOME/.config/ripgrep/ripgreprc"

# --- snacks.nvim ---
set -gx SNACKS_GHOSTTY true

# --- fzf ---
if status is-interactive; and type -q fzf
  set -l _fzf_cache (set -q XDG_CACHE_HOME; and echo $XDG_CACHE_HOME; or echo "$HOME/.cache")/fzf-init.fish
  set -l _fzf_bin (command -v fzf)
  if not test -s "$_fzf_cache"; or test "$_fzf_bin" -nt "$_fzf_cache"
    mkdir -p (dirname "$_fzf_cache")
    fzf --fish > "$_fzf_cache" 2>/dev/null; or rm -f "$_fzf_cache"
  end
  test -s "$_fzf_cache"; and source "$_fzf_cache"
end
set -gx FZF_DEFAULT_OPTS "
  --color=hl:#5faaff,hl+:#87d7ff,info:#5f87af,prompt:#5faaff,pointer:#5faaff,marker:#5fd787,spinner:#87d7ff,header:#5f87af,border:#264f78"
set -gx FZF_CTRL_T_OPTS "
  --walker-skip .git,node_modules,target
  --preview 'bat -n --color=always {}'
  --bind 'ctrl-/:change-preview-window(down|hidden|)'
  --no-height"

# --- navigation ---
function lb
  cd "$HOME/Documents/labs/$argv[1]"
end

function ws
  cd "$HOME/Documents/workspaces/$argv[1]"
end

# --- aliases: tools ---
if type -q eza
  set -gx EZA_COLORS "gi=38;5;244"
  alias ls='eza --icons=auto --group-directories-first'
  alias ll='eza -la --git --icons=auto --group-directories-first'
  alias la='eza -a --icons=auto --group-directories-first'
end
alias zd='lazydocker'
alias zg='lazygit'
alias p='pnpm'
alias v='nvim .'

# --- aliases: git ---
alias gp='git push'
alias gl='git pull'

# --- aliases: docker-compose ---
alias dco='docker-compose'
alias dcb='docker-compose build'
alias dce='docker-compose exec'
alias dcps='docker-compose ps'
alias dcrestart='docker-compose restart'
alias dcrm='docker-compose rm'
alias dcr='docker-compose run'
alias dcstop='docker-compose stop'
alias dcu='docker-compose up'
alias dcd='docker-compose down'
alias dcl='docker-compose logs'
alias dclf='docker-compose logs -f'
