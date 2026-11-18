# Convenience configs

Small quality-of-life tools installed by hand on this machine.

## git sync

One command for the everyday flow: add, commit, pull (merge), push.

- **File:** `~/.local/bin/git-sync` (executable)
- **Why `~/.local/bin`:** it is already on PATH via `~/.bashrc`. `~/bin` is only added by `~/.profile` at login, and only if it existed then.
- **Why a `git-sync` file, not an alias:** git runs any `git-<name>` on PATH as `git <name>`. A real file is easier to read and edit than a long alias in `.gitconfig`.

### Usage

```bash
git sync "goals: update Q4"   # commit with message, then pull + push
git sync                      # prompts for message if there are changes
```

### Behavior

- `git add -A`, then prints `git status --short` so you can spot stray files (`.env`, scratch)
- Nothing staged -> skips commit, still pulls and pushes
- Empty message with changes -> aborts
- Pull uses `--no-rebase` (merge)
- On conflict: stops and prints next steps. No automatic rebase fallback, since rebase usually hits the same conflict, once per commit

### Script

```bash
#!/usr/bin/env bash
# git sync ["message"] - add, commit, pull (merge), push
set -euo pipefail

msg="${1:-}"

git add -A
git status --short

if ! git diff --cached --quiet; then
  [ -z "$msg" ] && read -rp "Commit message: " msg
  [ -z "$msg" ] && { echo "Empty message, abort."; exit 1; }
  git commit -m "$msg"
else
  echo "Nothing to commit, syncing only."
fi

if ! git pull --no-rebase; then
  echo "Conflict. Fix files, then: git add -A && git commit && git push"
  exit 1
fi

git push
```

### Reinstall on a new machine

```bash
mkdir -p ~/.local/bin
# paste the script above into ~/.local/bin/git-sync
chmod +x ~/.local/bin/git-sync
which git-sync   # should print ~/.local/bin/git-sync
```

## Shell aliases

A short name that runs a longer command, e.g. `vps` for `ssh parham@vps`.

1. Open the shell config (Zsh: use `~/.zshrc`):

   ```bash
   nano ~/.bashrc
   ```

2. Add the alias at the bottom:

   ```bash
   alias vps="ssh parham@vps"
   ```

3. Save and exit (`Ctrl+O`, `Enter`, `Ctrl+X`), then reload:

   ```bash
   source ~/.bashrc
   ```

### Current aliases in `~/.bashrc`

```bash
alias vps="ssh parham@vps"

# Turn system sleep off/on (suspend, hibernate, hybrid-sleep)
alias sleep-off="sudo systemctl mask sleep.target suspend.target hibernate.target hybrid-sleep.target"
alias sleep-on="sudo systemctl unmask sleep.target suspend.target hibernate.target hybrid-sleep.target"
```

- `sleep-off`: masks the sleep targets, so lid close, idle timeout, and the menu can't suspend. Survives reboot.
- `sleep-on`: unmasks them, back to normal.
- Check state: `systemctl is-enabled sleep.target suspend.target` -> `masked` means sleep is off.
- Screen blanking/lock is separate (GNOME settings), not affected.
