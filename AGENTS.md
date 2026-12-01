# Dotfiles — Agent Context

## Purpose

Dotfiles repo for setting up a new macBook. Single entrypoint `install.sh` automates everything; manual GUI steps documented in README.

## Agent Safety

- `sync.sh` is a manual workflow: the user must review `git diff` before deciding whether to commit.

## Repo Structure

```
install.sh                  # entrypoint: sources all scripts in order
sync.sh                     # copy live ~/.config/* and ~/.agents/skills/ back into repo
test.sh                     # Docker smoke-test (Ubuntu 22.04)
Dockerfile                  # smoke-test image with stubbed brew/git/ohmyzsh
zsh/
  .zshrc                    # mirrors ~/.zshrc
.gitconfig                  # global git config; uses includeIf per folder
.config/
  labs.gitconfig            # git user for ~/Documents/labs/
  workspaces.gitconfig      # git user for ~/Documents/workspaces/ (fill in later)
  karabiner/
  lazygit/
  nvim/
  zed/
scripts/
  lib.sh                    # shared logging and directory sync helpers
  brew.sh                   # homebrew + all packages
  shell.sh                  # ohmyzsh, plugins, file copies
  ssh.sh                    # generate per-identity ed25519 SSH keys + ~/.ssh/config
  agents.sh                 # restore skills from repo; clone superpowers
agents/
  .skill-lock.json          # tracks installed skills
  skills/                   # non-git skills (find-skills, tdd, etc.) — auto-synced
```

## Key Decisions

- `Scripts/` directory removed — `util.sh` was unused; `lb`/`ws` inlined as aliases in `.zshrc`
- VS Code removed from toolset
- `.zshrc` lives at `zsh/.zshrc` (mirrors macOS `~/.zshrc`)
- Git identity is per-directory via `includeIf` in `.gitconfig`:
  - `~/Documents/labs/` → `~/.config/labs.gitconfig` (sgennrw / nt.salisa@gmail.com)
  - `~/Documents/workspaces/` → `~/.config/workspaces.gitconfig` (company account, TBD)
  - `useconfigonly = true` blocks commits outside these dirs without explicit identity
- `init.lua` is the canonical Neovim entrypoint; no generated `init.vim` bridge is installed
- `test.sh` uses `docker cp /root` (not `/root/.`) to preserve `.config/` path structure when extracting for inspection
- SSH keys: `~/.ssh/id_ed25519_labs` and `~/.ssh/id_ed25519_workspaces`; `~/.ssh/config` uses `Host github.com-labs` / `Host github.com-workspaces`
- `superpowers` is a git repo at `~/.agents/skills/superpowers` — NOT copied by sync; updated via `git pull`
- All other skills in `~/.agents/skills/` are plain directories — synced by `sync.sh` and restored by `agents.sh`; no names hardcoded (loop detects git repos by presence of `.git/`)

## Tools Installed (brew.sh)

Casks: raycast, obsidian, zed, karabiner-elements, dbeaver-community, colemak-dh, libracoder/kiri/kiri, ghostty
Formulae: neovim, node, bat, git-delta, fzf, lazygit, pyenv, pnpm, bun, n, rust, docker, docker-compose
Taps: jesseduffield/lazydocker/lazydocker

## .zshrc Sections (in order)

1. oh-my-zsh (theme: avit, plugins: git, zsh-syntax-highlighting, zsh-autosuggestions, docker)
2. nvm
3. n (N_PREFIX=$HOME/.n)
4. pyenv
5. pnpm
6. bun
7. rust/cargo ($HOME/.local/bin/env)
8. fzf + FZF_CTRL_T_OPTS (bat preview)
9. Navigation aliases: lb (labs), ws (workspaces)
10. Tool aliases: zd (lazydocker), zg (lazygit), p (pnpm)
11. docker-compose aliases: dco dcb dce dcps dcrestart dcrm dcr dcstop dcu dcd dcl dclf

## Sync Workflow

```zsh
./sync.sh          # copies live files into repo, shows git diff
git diff           # review
git add -A && git commit -m "chore: sync dotfiles"
```

Syncs: `~/.zshrc`, `~/.gitconfig`, `~/.config/{karabiner,lazygit,nvim,zed}`, `~/.agents/.skill-lock.json`, all non-git skill dirs.

## Smoke-Test

```zsh
./test.sh
```

Checks: .zshrc copied, lb/ws aliases present, and .gitconfig copied.

## Manual Steps (after install.sh)

None — Ghostty replaces iTerm2; if `~/.config/ghostty/config` exists, it is synced and installed automatically with `~/.config`.
