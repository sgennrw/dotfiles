# Dotfiles

The setup that works for me.

## Tools

- [Homebrew](https://brew.sh)
- [Ghostty](https://ghostty.org)
- [Neovim](https://neovim.io) with the checked-in Lua configuration
- [bat](https://github.com/sharkdp/bat) — cat with wings
- [delta](https://dandavison.github.io/delta/) — git diff
- [Raycast](https://www.raycast.com)
- [Obsidian](https://obsidian.md)
- [Zed](https://zed.dev)
- [Karabiner-Elements](https://karabiner-elements.pqrs.org)
- [DBeaver](https://dbeaver.io)
- [fzf](https://github.com/junegunn/fzf)
- [lazygit](https://github.com/jesseduffield/lazygit)
- [lazydocker](https://github.com/jesseduffield/lazydocker)

## Quick Start

```zsh
git clone <this-repo> ~/dotfiles
cd ~/dotfiles
bash install.sh
```

The script automates everything, including installing Ghostty. There are no manual terminal setup steps; if `~/.config/ghostty/config` is present, `sync.sh` and `install.sh` automatically sync and install it with the rest of `~/.config`.

## Testing

Smoke-test that the install script runs cleanly (requires Docker):

```zsh
./test.sh
```

## Updating Superpowers

Superpowers is a git repo and is not touched by `sync.sh`. Update it manually:

```zsh
git -C ~/.agents/skills/superpowers pull
```
