# ubuntu-setup

Scripts and notes for setting up a fresh Ubuntu 26.04 machine.

## Sections

- **System setup**: `ubuntu-26.04-setup.sh`, `ubuntu-26.04-setup-asus-q540vj.sh`, `install-terminals-nautilus.sh`, `install-vscode-nautilus.sh` (right-click "Open in VS Code" in Files, always a new window). `installed.md` and `commands.md` are reference notes.
- **OBS**: `ubuntu-26.04-setup-obs-vst.sh`, `obs-vst-setup.sh`, `obs-restore.sh`, `obs/`, `obs-config.md`.
- **Dotfiles (Claude Code and agent configs)**: [`dotfiles/`](dotfiles/README.md). Run `dotfiles/install.sh` to symlink them into `$HOME`.
- **Antigravity CLI (`agy`)**: [`antigravity-cli.md`](antigravity-cli.md). Install, execution modes (`auto`), Ubuntu AppArmor `userns` fix, and permission rules.
- **Secrets**: [`keepassxc.md`](keepassxc.md). KeePassXC `.kdbx` for coding secrets, synced with Syncthing over Tailscale, passphrase + key file.
- **Session resume**: [`session-resume/`](session-resume/README.md). tmux + resurrect/continuum restores claude/pi tabs after reboot; `resume` lists recent session folders. Run `session-resume/install.sh`.

## Keep the summary current

- If you added a new feature, add it in `~/created-by-me2/1-my-universe/side-projects/ubuntu-setup.md`.
