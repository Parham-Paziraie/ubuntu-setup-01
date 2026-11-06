#!/usr/bin/env bash
# =============================================================================
# "Open in VS Code" in the Nautilus (Files) right-click menu
# =============================================================================
# Usage: ./install-vscode-nautilus.sh
#
# Right-click a folder, or the empty background inside one, and pick
# "Open in VS Code". It always opens a NEW VS Code window on that folder
# (plain `code` with no path just reopens the last window).
#
# - Works on Ubuntu/Debian (apt), Fedora (dnf) and Arch (pacman).
# - Needs VS Code installed (`code` on PATH, deb/rpm or snap).
# - Nautilus may not inherit the login shell's PATH, so the extension
#   resolves the absolute path of `code` itself.
# =============================================================================

set -euo pipefail

GREEN='\033[0;32m'; YELLOW='\033[1;33m'; CYAN='\033[0;36m'; RED='\033[0;31m'; RESET='\033[0m'
info() { echo -e "${CYAN}ℹ  $1${RESET}"; }
ok()   { echo -e "${GREEN}✓  $1${RESET}"; }
warn() { echo -e "${YELLOW}⚠  $1${RESET}"; }

if [[ $EUID -eq 0 ]]; then
  echo -e "${RED}Do not run this with sudo. It calls sudo itself where needed.${RESET}"
  exit 1
fi

command -v nautilus &>/dev/null || { echo -e "${RED}Nautilus (GNOME Files) is not installed.${RESET}"; exit 1; }
command -v code &>/dev/null || [[ -x /snap/bin/code ]] \
  || warn "VS Code ('code') not found. The menu item stays hidden until it is installed."

# ── 1 · Nautilus Python bindings ─────────────────────────────────────────────
install_pkg() {  # $1 = check command, $2 = install command, $3 = package name
  if eval "$1" &>/dev/null; then ok "$3 already installed"
  else info "Installing $3…"; eval "$2"; fi
}
if command -v apt-get &>/dev/null; then
  install_pkg "dpkg-query -W -f='\${Status}' python3-nautilus | grep -q 'ok installed'" \
              "sudo apt-get install -y python3-nautilus" python3-nautilus
elif command -v dnf &>/dev/null; then
  install_pkg "rpm -q nautilus-python" "sudo dnf install -y nautilus-python" nautilus-python
elif command -v pacman &>/dev/null; then
  install_pkg "pacman -Q python-nautilus" "sudo pacman -S --noconfirm python-nautilus" python-nautilus
else
  warn "Unknown package manager. Install the Nautilus Python bindings (nautilus-python) manually."
fi

# ── 2 · The extension ────────────────────────────────────────────────────────
EXT_DIR="$HOME/.local/share/nautilus-python/extensions"
mkdir -p "$EXT_DIR"

cat > "$EXT_DIR/vscode.py" <<'PYEOF'
"""Nautilus extension: right-click "Open in VS Code" (always a new window).

Managed by install-vscode-nautilus.sh - local edits will be overwritten.
"""

import os
import shutil
import subprocess

# No gi.require_version: Nautilus pins its own API version (4.0, 4.1...)
# before loading extensions, and hardcoding one breaks on newer Nautilus.
from gi.repository import GObject, Nautilus


def _code():
    found = shutil.which("code")
    if found:
        return found
    return "/snap/bin/code" if os.path.exists("/snap/bin/code") else None


def _paths(files):
    paths = []
    for f in files:
        loc = f.get_location() if f.is_directory() else f.get_parent_location()
        path = loc.get_path() if loc else None  # None for remote (sftp, smb...)
        if path and path not in paths:
            paths.append(path)
    return paths if len(paths) <= 10 else []  # avoid spamming windows


class VSCodeMenuProvider(GObject.GObject, Nautilus.MenuProvider):
    def _items(self, name, files):
        code, paths = _code(), _paths(files)
        if not code or not paths:
            return []
        item = Nautilus.MenuItem(name=name, label="Open in VS Code", icon="vscode")
        item.connect("activate", self._open, code, paths)
        return [item]

    def _open(self, _item, code, paths):
        for path in paths:
            subprocess.Popen([code, "--new-window", path], cwd=path, start_new_session=True)

    def get_file_items(self, files):
        return self._items("VSCodeNautilus::open_in_vscode", files)

    def get_background_items(self, folder):
        return self._items("VSCodeNautilus::open_folder_in_vscode", [folder])
PYEOF

python3 -c "import ast,sys; ast.parse(open(sys.argv[1]).read())" "$EXT_DIR/vscode.py"
ok "Extension written to $EXT_DIR/vscode.py"

# ── 3 · Restart Nautilus ─────────────────────────────────────────────────────
nautilus -q &>/dev/null || true
ok "Nautilus restarted. Right-click a folder > Open in VS Code."
info "Not showing? Log out and back in."
