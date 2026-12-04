# Dotfiles

The setup that works for me.

## Tools

- [Homebrew](https://brew.sh)
- [Fish](https://fishshell.com) — interactive shell
- [Rex](https://www.superlogical.com/rex) — terminal & persistent multiplexer with the checked-in Lua configuration
- [Neovim](https://neovim.io) with the checked-in Lua configuration
- [bat](https://github.com/sharkdp/bat) — cat with wings
- [eza](https://eza.rocks) — modern `ls` replacement
- [delta](https://dandavison.github.io/delta/) — git diff
- [Symbols Nerd Font](https://www.nerdfonts.com) (`font-symbols-only-nerd-font`) — terminal icons
- [Raycast](https://www.raycast.com)
- [Obsidian](https://obsidian.md)
- [Zed](https://zed.dev)
- [Karabiner-Elements](https://karabiner-elements.pqrs.org) & [Colemak-DH](https://colemakmods.github.io/mod-dh/)
- [DBeaver](https://dbeaver.io)
- [Kiri](https://github.com/libracoder/kiri)
- [fzf](https://github.com/junegunn/fzf)
- [ripgrep](https://github.com/BurntSushi/ripgrep) — search for editor integrations
- [n](https://github.com/tj/n), [pnpm](https://pnpm.io), [bun](https://bun.sh), [pyenv](https://github.com/pyenv/pyenv), & [Rust](https://www.rust-lang.org)
- [lazygit](https://github.com/jesseduffield/lazygit)
- [lazydocker](https://github.com/jesseduffield/lazydocker), [Docker](https://www.docker.com), & Docker Compose

## Quick Start

```zsh
git clone <this-repo> ~/dotfiles
cd ~/dotfiles
bash install.sh
```

The script automates everything, including installing Rex and its configuration (`.config/rex/init.lua`). There are no manual terminal setup steps.

Homebrew is discovered from PATH or its standard Apple Silicon/Intel locations and initialized before package installation. New fish shells initialize it too. Node uses `n`. Zed uses its native file finder and search.

After installation, restart your terminal and complete the setup steps below.

## Rex

`.config/rex/init.lua` configures Rex with tmux-compatible `Ctrl+b` prefix bindings and Colemak-DH (`mnei`) pane navigation:

- **Sessions & tabs:** `Ctrl+b s` / `(` / `)` to switch sessions; `Ctrl+b c`, `p`, `,`, `&`, and `1`–`9` for tabs
- **Panes:** `Ctrl+b m/n/e/i` or `Option+m/n/e/i` to focus; `Option+Shift+m/n/e/i` to move; `Ctrl+b M/N/E/I` to enter resize mode; `Ctrl+b z` (zoom), `x` (close), `[` (copy mode)
- **Project picker:** `Ctrl+b o` opens a project from `~/Documents/workspaces` or `~/Documents/labs` in a new session running Neovim
- **Reload config:** `Ctrl+b r`

## Managed Configuration and Backups

Installation and sync copy `.config` files except those excluded by Git's ignore rules. `.gitignore` is the place to exclude unwanted configuration or application data; new non-ignored files are picked up automatically.

Ignored application data, including Zed prompts, Karabiner automatic backups, and Fish universal variables, is not copied or deleted. Git metadata is always skipped. Paths containing symlinks are rejected. Files absent from the source are left untouched at the destination.

Before replacing existing managed settings, installation saves copies in a unique `~/.local/state/dotfiles-backups/install-<timestamp>-<suffix>/` directory and prints its location. Backup paths mirror your home directory. To restore a setting, close the relevant application, inspect the backup, and copy that individual file back. For example, replace the placeholder with the printed directory:

```sh
cp "$HOME/.local/state/dotfiles-backups/install-<timestamp>-<suffix>/.config/fish/config.fish" ~/.config/fish/config.fish
```

Do not paste the placeholder literally. Restore other files the same way, then reopen the application. Installation preserves unmanaged files and existing SSH keys.

## After Installation

1. Set fish as your default shell (using the Homebrew fish path printed at the end of `install.sh`):

   ```sh
   grep -qxF /opt/homebrew/bin/fish /etc/shells || echo /opt/homebrew/bin/fish | sudo tee -a /etc/shells
   chsh -s /opt/homebrew/bin/fish
   ```

2. Set your company identity in `~/.config/workspaces.gitconfig`, replacing the placeholders with your own values:

   ```zsh
   git config --file ~/.config/workspaces.gitconfig user.name "Your Name"
   git config --file ~/.config/workspaces.gitconfig user.email "you@company.example"
   ```

   Labs repositories belong under `~/Documents/labs/`; company repositories belong under `~/Documents/workspaces/`. Git refuses commits without an explicit identity outside these directories, and in workspaces until configured. Check the effective identity from within a repository with `git var GIT_AUTHOR_IDENT`.

3. Register `~/.ssh/id_ed25519_labs.pub` and `~/.ssh/id_ed25519_workspaces.pub` with their respective GitHub accounts. Keep the private keys local. Use the matching SSH host alias when cloning or setting a remote:

   ```zsh
   git clone git@github.com-labs:OWNER/REPOSITORY.git ~/Documents/labs/REPOSITORY
   git remote set-url origin git@github.com-workspaces:COMPANY/REPOSITORY.git
   ssh -T git@github.com-labs
   ssh -T git@github.com-workspaces
   ```

   Run `set-url` inside the relevant company repository. Successful GitHub authentication prints the account name; GitHub does not provide shell access.

4. Open Neovim and Zed on the Mac, allow their initial plugin/tool setup to finish, and check file finding and project search. Check `brew --version`, `node --version`, and `rg --version` in a new terminal. These real-machine checks are separate from the Docker smoke suite.

## Testing

Run the isolated Ubuntu Docker suite (requires a running Docker daemon):

```zsh
./test.sh
```

The suite mocks Homebrew packages and downloads. It checks Homebrew discovery, repeat installation, backups, preserved runtime data/keys, Git identity, and interactive sync behavior. Each run owns its container and image and removes them afterward.

Passing this suite does not verify actual macOS package installation or editor startup. Complete the fresh-Mac checks above.

## Sync Workflow

Run `./sync.sh` from an interactive terminal. Select one or more groups by number:

- `1` — `~/.gitconfig`
- `2` — `~/.config` files (including `~/.config/fish/config.fish`), excluding Git-ignored paths
- `a` — all groups

For example, enter `1 2` to sync gitconfig and non-ignored `.config` files, then type `sync` to confirm.

The summary includes untracked files as well as tracked changes. Review `git diff` and inspect newly added files shown by `git status --short` before deciding whether to commit. Sync never commits automatically.

```zsh
git diff
git status --short
git add -A && git commit -m "chore: sync dotfiles"
```
