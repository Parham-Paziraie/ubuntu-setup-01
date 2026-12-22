# Antigravity CLI (`agy`) — Modes, Sandbox & Permissions

Guide for setting up `agy` on Ubuntu 24.04+ / 26.04, enabling sandboxed `auto` mode under AppArmor, and stopping repeated command permission prompts.

- **Binary:** `~/.local/bin/agy`
- **Config:** `~/.gemini/antigravity-cli/settings.json` (also editable in-session via `/config` and `/permissions`)

## Install

```bash
sudo apt update && sudo apt install -y curl
curl -fsSL https://antigravity.google/cli/install.sh | bash
```

Ensure `~/.local/bin` is on `PATH` (in `~/.bashrc` or `~/.zshrc`):

```bash
export PATH="$HOME/.local/bin:$PATH"
source ~/.bashrc
agy --version
```

## Execution modes

Cycle modes inside a session with `Shift+Tab` (`default` -> `accept-edits` -> `auto` -> `plan`), pass `--mode=<mode>` at launch, or set **Agent Mode** in `/config` (`agentMode` in `settings.json`).

| Mode | File edits | Terminal commands | Best for |
| --- | --- | --- | --- |
| `default` | Prompts with diff review | Prompts (unless covered by allow rules) | Careful review of every change |
| `accept-edits` | Auto-approved in workspace | Still prompts | Trusted edits with manual shell approval |
| `auto` | Auto-approved in workspace (+ safe outside reads/edits) | Runs in OS sandbox; safe unsandboxed commands auto-approved, risky ones prompt | Autonomous work with OS isolation |
| `plan` | Read-only planning first (`/plan`) | Read-only until plan approved | Complex or unfamiliar changes |

Precedence: explicit **Deny > Ask > Allow** rules and global overrides (`--dangerously-skip-permissions`, `toolPermission: "always-proceed"`, `strict`) take precedence over execution modes.

## Why `auto` mode is hidden on Ubuntu 24.04+ / 26.04

If `Shift+Tab` only cycles through `default` -> `accept-edits` -> `plan` (skipping `auto`), check two things:

1. **AppArmor blocks unprivileged user namespaces (most common on Ubuntu):**
   - Ubuntu 24.04+ and 26.04 set `kernel.apparmor_restrict_unprivileged_userns = 1`.
   - `agy`'s Linux terminal sandbox uses kernel user namespaces. When AppArmor blocks it, `agy` silently hides `auto`, **Sandbox Mode**, and `proceed-in-sandbox` from `Shift+Tab` and `/config`.
2. **Account eligibility:**
   - `auto` mode is available on personal Google accounts and Google Cloud Project Pay-As-You-Go (`v1.5.6+`).
   - It is not yet available on organization-managed Google Workspace or Gemini Enterprise accounts.

## Fix: Enable `auto` mode on Ubuntu (AppArmor profile)

Verify the kernel setting and binary path first:

```bash
sysctl kernel.apparmor_restrict_unprivileged_userns   # 1 means restricted
which agy                                             # default: /home/$USER/.local/bin/agy
```

Add a targeted AppArmor profile allowing `userns` for `~/.local/bin/agy*` (the `*` wildcard keeps auto-updated binaries covered):

```bash
printf 'abi <abi/4.0>,\ninclude <tunables/global>\n\nprofile agy /home/%s/.local/bin/agy* flags=(unconfined) {\n  userns,\n}\n' "$USER" | sudo tee /etc/apparmor.d/agy && sudo apparmor_parser -r /etc/apparmor.d/agy
```

*(If `which agy` returned a different path, replace `/home/%s/.local/bin/agy*` with that path.)*

Restart the shared `agy` server so it picks up the new AppArmor profile:

```bash
agy server restart
```

Open a new `agy` session and press `Shift+Tab` (or run `agy --mode=auto`) to verify `auto` appears.

### Temporary test / rollback

- **Test without creating a profile** (resets on reboot):
  ```bash
  sudo sysctl -w kernel.apparmor_restrict_unprivileged_userns=0
  agy server restart
  ```
- **Remove the AppArmor profile:**
  ```bash
  sudo apparmor_parser -R /etc/apparmor.d/agy && sudo rm /etc/apparmor.d/agy
  ```

## Stopping repeated command prompts

Even in `auto` mode, commands that need network access or mutate remotes (like `git push`) can still prompt unless allow-listed.

### Option 1: Persistent allow/deny rules (recommended)

Use `/permissions` in the TUI, or add rules to `~/.gemini/antigravity-cli/settings.json`:

```json
{
  "agentMode": "auto",
  "permissions": {
    "allow": [
      "command(git)",
      "command(npm test)"
    ],
    "deny": [
      "command(rm -rf)",
      "command(sudo)"
    ]
  }
}
```

- `command(git)` covers all `git ...` subcommands (`git add`, `git commit`, `git push`, chained commands) both inside and outside the sandbox.
- Conflicting rules resolve as **Deny > Ask > Allow**.

### Option 2: Auto-approve everything (no sandbox / no `sudo`)

If you want zero prompts without configuring AppArmor or fine-grained rules (tradeoff: commands run directly on the host without sandboxing):

- **Single session:**
  ```bash
  agy --dangerously-skip-permissions
  ```
- **Persistent** in `~/.gemini/antigravity-cli/settings.json` (or via `/config`):
  ```json
  {
    "agentMode": "accept-edits",
    "toolPermission": "always-proceed"
  }
  ```
  - `agentMode: "accept-edits"` auto-approves workspace file edits.
  - `toolPermission: "always-proceed"` auto-approves terminal commands.
