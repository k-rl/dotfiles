#!/bin/sh
# Installs and logs in to the Bitwarden CLI before chezmoi reads the source state,
# since templates that call bitwarden are evaluated before any run_before_ script.
# chezmoi runs this on every command that reads the source state, so exit fast.
set -eu

BW="$HOME/.local/bin/bw"
[ -x "$BW" ] && exit 0

mkdir -p "$HOME/.local/bin"
case "$(uname -s)" in
Darwin)
    # Bitwarden only ships a native x64 macOS binary, so use Homebrew's build instead.
    export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"
    if ! command -v brew >/dev/null 2>&1; then
        /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    fi
    brew install bitwarden-cli
    ln -sf "$(brew --prefix)/bin/bw" "$BW"
    ;;
Linux)
    if [ "$(uname -m)" != x86_64 ]; then
        echo "Bitwarden only ships a native x86_64 Linux CLI; install bw to $BW by hand." >&2
        exit 1
    fi
    tmp=$(mktemp -d)
    trap 'rm -rf "$tmp"' EXIT
    curl -fsSL -o "$tmp/bw.zip" "https://vault.bitwarden.com/download/?app=cli&platform=linux"
    python3 -m zipfile -e "$tmp/bw.zip" "$tmp"
    install -m 755 "$tmp/bw" "$BW"
    ;;
*)
    echo "unsupported OS: $(uname -s)" >&2
    exit 1
    ;;
esac

"$BW" login --check >/dev/null 2>&1 || "$BW" login
