set -eo pipefail

export PATH="$HOME/.local/bin:$PATH"
{{- if eq .chezmoi.os "darwin" }}
# Homebrew itself is installed by .install-password-manager.sh.
export PATH="/opt/homebrew/bin:$PATH"
{{- end }}

# Download and unpack in a scratch directory.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
