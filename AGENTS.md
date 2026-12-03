# Dotfiles — Agent Context

## Purpose

Dotfiles repo for setting up a new MacBook. Single entrypoint `install.sh` automates setup; account configuration, Docker startup, and manual GUI steps are documented in README.

## Agent Safety

- `sync.sh` is a manual workflow: the user must review `git diff` before deciding whether to commit.
- Review untracked files shown by `git status --short` too. Never run the Docker-only fixture scripts against the host.

## Repo Structure

```
install.sh                  # entrypoint: sources all scripts in order
sync.sh                     # copy selected managed configuration into repo
test.sh                     # Docker smoke-test (Ubuntu 22.04)
Dockerfile                  # smoke-test image with stubbed brew
.gitconfig                  # global git config; uses includeIf per folder
.config/
  fish/config.fish          # mirrors ~/.config/fish/config.fish
  labs.gitconfig            # git user for ~/Documents/labs/
  workspaces.gitconfig      # git user for ~/Documents/workspaces/ (fill in later)
  karabiner/
  lazygit/
  nvim/
  zed/
scripts/
  lib.sh                    # shared logging, safe transfers, symlink rejection, installer backups
  brew.sh                   # homebrew + all packages
  shell.sh                  # .gitconfig and .config copies + fish default shell note
  ssh.sh                    # generate per-identity ed25519 SSH keys + ~/.ssh/config
tests/                      # bootstrap and install/sync regression checks
```

## Key Decisions

- `Scripts/` directory removed — `util.sh` was unused; `lb`/`ws` defined as functions in `config.fish`
- VS Code removed from toolset
- Fish config lives at `.config/fish/config.fish` (mirrors macOS `~/.config/fish/config.fish`); zsh/oh-my-zsh removed
- Git identity is per-directory via `includeIf` in `.gitconfig`:
  - `~/Documents/labs/` → `~/.config/labs.gitconfig` (sgennrw / nt.salisa@gmail.com)
  - `~/Documents/workspaces/` → `~/.config/workspaces.gitconfig` (company account, TBD)
  - `useconfigonly = true` blocks commits outside these dirs without explicit identity
- `init.lua` is the canonical Neovim entrypoint; no generated `init.vim` bridge is installed
- `.config` transfers use Git's ignore rules; exclude unwanted files in `.gitignore`. New non-ignored files are picked up automatically, Git metadata is always skipped, and files absent from the source remain untouched at the destination.
- Managed transfer boundaries reject symlinks. Installation backs up existing settings under a unique `~/.local/state/dotfiles-backups/install-<timestamp>-<suffix>/`, preserving home-relative paths; restore individual files manually after reviewing them.
- Homebrew is resolved from PATH, `/opt/homebrew/bin/brew`, then `/usr/local/bin/brew`, and `shellenv` is initialized before packages and in new shells.
- Node uses `n` only. Zed uses native search/file finding; there are no Television tasks.
- `test.sh` uses `docker cp /root` (not `/root/.`) to preserve `.config/` path structure when extracting for inspection
- SSH keys: `~/.ssh/id_ed25519_labs` and `~/.ssh/id_ed25519_workspaces`; `~/.ssh/config` uses `Host github.com-labs` / `Host github.com-workspaces`

## Tools Installed (brew.sh)

Casks: raycast, obsidian, zed, karabiner-elements, dbeaver-community, colemak-dh, libracoder/kiri/kiri, ghostty
Formulae: fish, neovim, node, bat, ripgrep, git-delta, fzf, lazygit, pyenv, pnpm, bun, n, rust, docker, docker-compose, colima
Taps: jesseduffield/lazydocker/lazydocker

## config.fish Sections (in order)

1. Homebrew shellenv
2. n (N_PREFIX=$HOME/.n)
3. pyenv
4. pnpm
5. bun
6. rust/cargo ($HOME/.local/bin/env.fish or $HOME/.cargo/bin)
7. fzf + FZF_CTRL_T_OPTS (bat preview)
8. Navigation functions: lb (labs), ws (workspaces)
9. Tool aliases: zd (lazydocker), zg (lazygit), p (pnpm)
10. docker-compose aliases: dco dcb dce dcps dcrestart dcrm dcr dcstop dcu dcd dcl dclf

## Sync Workflow

```sh
./sync.sh          # select one or more groups, then review the diff
git diff           # review
git status --short # inspect untracked files too
git add -A && git commit -m "chore: sync dotfiles"
```

Selections: `1` `~/.gitconfig`, `2` non-ignored `~/.config` files (including `~/.config/fish/config.fish`), or `a` for all.

## Smoke-Test

```zsh
./test.sh
```

Checks cover Homebrew discovery, repeat installation/backups, preserved runtime data/keys, Git identities, and interactive sync behavior. The disposable Ubuntu container mocks external package installation and downloads. Containers and images are unique per run and cleaned up. This does not verify actual macOS installation or editor startup.

## Manual Steps (after install.sh)

See README's After Installation section: fill in the workspace Git identity, register each SSH public key with its GitHub account and use host-alias remotes, run `colima start` and `docker info`, and check tool versions and both editors on a fresh Mac. Ghostty replaces iTerm2; if `~/.config/ghostty/config` exists, it is synced and installed automatically with `~/.config`.
