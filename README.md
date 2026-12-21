# dotfiles

Personal dotfiles for macOS and Linux (Ubuntu/Debian), managed with [chezmoi](https://www.chezmoi.io/).

## Setup

Run this from the home dir:

```bash
sh -c "$(curl -fsLS get.chezmoi.io/lb)" -- init --apply "k-rl"
```

`chezmoi init` asks once whether this is a work machine. The answer is saved as `work` in
`~/.config/chezmoi/chezmoi.toml`; change it later with `chezmoi init --prompt`.

- **Personal machines** get API keys and an SSH key from Bitwarden. Before reading any
  templates, `.install-password-manager.sh` installs the Bitwarden CLI (via Homebrew on
  macOS, which it installs first if needed) and asks you to `bw login`. The repo's remote is
  switched to SSH afterwards.
- **Work machines** skip Bitwarden, the secrets file, the SSH key and the embedded (esp) Rust
  toolchain.

The `run_onchange_before_*` scripts install tools (packages, neovim, oh-my-zsh, go, uv,
node, rust, AI CLIs, tmux plugins). Each one runs on the first apply and again only when its
contents change. Use `chezmoi apply --exclude=scripts` to update config files without running
them.

Supported: macOS on Apple Silicon or Intel, and Debian-based Linux on x86_64 or arm64 (on
arm64 Linux, install `bw` to `~/.local/bin/bw` by hand for personal machines).
