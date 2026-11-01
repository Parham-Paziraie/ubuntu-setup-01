#!/bin/bash
# session-resume installer. Safe to re-run.
#   - links ~/.tmux.conf -> this folder's tmux.conf (old file backed up)
#   - installs TPM + tmux-resurrect + tmux-continuum into ~/.tmux/plugins
#   - links ~/.local/bin/recent-sessions
#   - sources shell/resume.sh from ~/.bashrc (adds `resume` and `t`)
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TPM="$HOME/.tmux/plugins/tpm"
BASHRC="$HOME/.bashrc"
SOURCE_LINE="[ -f \"$DIR/shell/resume.sh\" ] && . \"$DIR/shell/resume.sh\""

green() { printf '\033[32m%s\033[0m\n' "$*"; }
yellow() { printf '\033[33m%s\033[0m\n' "$*"; }

link() { # $1 = source, $2 = target
  if [ -L "$2" ] && [ "$(readlink "$2")" = "$1" ]; then echo "ok      $2"; return; fi
  if [ -e "$2" ] || [ -L "$2" ]; then
    mv "$2" "$2.bak.$(date +%Y%m%d-%H%M%S)"
    yellow "backed up old $2"
  fi
  mkdir -p "$(dirname "$2")"
  ln -s "$1" "$2"
  green "linked  $2 -> $1"
}

command -v tmux >/dev/null || sudo apt install -y tmux
command -v git >/dev/null || sudo apt install -y git

link "$DIR/tmux.conf" "$HOME/.tmux.conf"
link "$DIR/bin/recent-sessions" "$HOME/.local/bin/recent-sessions"

if [ -d "$TPM/.git" ]; then
  echo "ok      $TPM"
else
  git clone --depth 1 https://github.com/tmux-plugins/tpm "$TPM"
fi
# Installs/updates the plugins listed in tmux.conf (works without a running tmux).
"$TPM/bin/install_plugins"
"$TPM/bin/update_plugins" all >/dev/null

touch "$BASHRC"
if grep -qF "$SOURCE_LINE" "$BASHRC"; then
  echo "ok      ~/.bashrc sources resume.sh"
else
  printf '\n# session-resume: resume picker + t (tmux on this folder)\n%s\n' "$SOURCE_LINE" >> "$BASHRC"
  green "added resume.sh source line to ~/.bashrc"
fi

# A running tmux server keeps its old config until reloaded.
if tmux info >/dev/null 2>&1; then
  tmux source-file "$HOME/.tmux.conf" && green "reloaded config in running tmux"
fi

echo
green "done. open a new terminal, then type: t"
