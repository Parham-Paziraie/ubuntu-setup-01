# KeePassXC secrets store

One encrypted `.kdbx` file holds all coding secrets (API keys, tokens, SSH keys, `.env` contents), and it's copied between laptops, servers, and phone.

- **Google Password Manager:** only for website logins you type in a browser
- **KeePassXC `.kdbx`:** coding secrets, the master copy
- **Agent Vault (VPS):** what agents use; seed it by hand from the `.kdbx`

## Install

```bash
# Laptop: full build (browser integration, YubiKey). Ubuntu 26.04 ships 2.7.x
sudo apt install keepassxc

# Server: CLI only (keepassxc-cli)
sudo apt install keepassxc-minimal
```

- Snap (`sudo snap install keepassxc`) has a newer version (2.8), but its sandbox makes browser integration harder and limits file access to home + removable media. Use it only if you need a 2.8 feature.

## Create the database (once)

1. `Database > New Database`, name it `secrets.kdbx`
2. Encryption: keep the defaults (KDBX 4, Argon2id, AES-256 or ChaCha20)
3. Password: use the generator's **Passphrase** mode, 6+ words
4. Optional key file (second factor): `Database > Database Security > Add additional protection > Key File > Generate`. Save it as `~/.config/keepassxc/secrets.keyx`, **outside** the sync folder.

### Layout

- `API keys/` - one entry per service. Put the key in the password field and the service URL in URL
- `SSH/` - private keys as attachments, passphrase in the password field
- `Servers/` - VPS logins, DB passwords
- `Env files/` - whole `.env` blocks in Notes, one entry per project
- `Recovery codes/` - 2FA backup codes

## Passphrase

- Memorize it
- Write a paper backup and keep it somewhere safe at home
- Never store it in a note app, a photo, Google Password Manager, or the same cloud as the `.kdbx`
- With a key file, the `.kdbx` alone is useless: someone also needs the passphrase **and** the key file

## Sync between devices: Syncthing over Tailscale

The `.kdbx` is encrypted, so storing it in OneDrive or Google Drive is safe. But neither has an official Ubuntu client. Syncthing keeps it on your own devices.

```bash
sudo apt install syncthing
systemctl --user enable --now syncthing
# Web UI: http://127.0.0.1:8384
```

On each device:

1. Create the folder `~/Secrets/` and share it in Syncthing (`Add Folder`)
2. Add the other devices by device ID (`Actions > Show ID`)
3. Keep it on the tailnet only: in each remote device's settings, set Addresses to `tcp://<tailscale-hostname>:22000`. Then under `Settings > Connections`, turn off Global Discovery and Relaying
4. Folder settings: turn on `File Versioning > Simple` (keeps old copies if a bad save syncs)

VPS (headless): open the UI through an SSH tunnel

```bash
ssh -L 8385:127.0.0.1:8384 vps   # then open http://127.0.0.1:8385 on the laptop
```

Rules:

- Edit on one device at a time. If a `secrets.sync-conflict-*.kdbx` shows up, open the main file, run `Database > Merge from Database` with the conflict copy, then delete the conflict copy
- Copy the key file to each device by hand once (USB or `scp`), never through the sync folder

## Phone

- Android: KeePassDX (free) + Syncthing-Fork
- iOS: KeePassium or Strongbox; sync the file with Möbius Sync (Syncthing client)
- Key file: import it into the app once

## Settings (laptop GUI)

`Tools > Settings` (applies to the app, all databases):

| Where | Setting | Set to | Why |
|---|---|---|---|
| General | Automatically save after every change | on | Edits reach Syncthing right away |
| General | Automatically reload the database when modified externally | on | Picks up edits synced from other devices |
| General | Backup database file before saving | on | Keeps `secrets.old.kdbx` next to the file in case a save goes bad |
| General | Safely save database files | on | Turn off only if Syncthing shows half-written files |
| General | Minimize instead of app exit / show tray icon | on | Closing the window keeps it unlocked for Secret Service |
| Security | Clear clipboard after | 10 sec | Copied keys don't stay in the clipboard |
| Security | Lock databases after inactivity of | 1800 sec (30 min) | How often you retype the passphrase. Shorter is safer |
| Security | Lock databases when session is locked or lid is closed | on | Leaving the laptop locks the secrets too |
| Security | Hide passwords in the entry preview panel | on | Nobody behind you sees keys on screen |
| SSH Agent | Enable SSH Agent integration | on (optional) | See [SSH keys](#ssh-keys) |
| Secret Service Integration | Enable KeePassXC Freedesktop.org Secret Service integration | on (optional) | See [Option C](#option-c-secret-service-laptop-scripts-read-while-unlocked) |

`Database > Database Settings` (stored inside the `.kdbx`, so it syncs):

- Security > Encryption: KDBX 4, Argon2id. Raise the "decryption time" until unlocking takes about 1 s on the slowest device (phone)
- Secret Service Integration: expose **one group** only (for example `API keys`), never the root

## Unlock once, use many times

You don't type the passphrase on every use. Pick per device:

| Option | Where | Passphrase prompts | Who can read secrets while unlocked |
|---|---|---|---|
| A. GUI | laptop | once, until auto-lock | only you, through the window |
| B. `kpenv` / `keepassxc-cli open` | laptop + VPS | once per shell or per load | only that shell |
| C. Secret Service | laptop | once, until auto-lock | any program running as your user (exposed group only) |

Recommended: **A + C** on the laptop, **B** on the VPS. Agents on the VPS go through Agent Vault, not the `.kdbx`.

### Option A: GUI

- Unlock once; it stays open until the auto-lock or screen-lock settings above kick in
- Copy a value: select the entry, `Ctrl+C` (clears after 10 s)

### Option B: terminal

Put each project's env in an entry under `Env files/<project>`, `KEY=value` one per line in **Notes**.

Add to `~/.bashrc`:

```bash
KP_DB=~/Secrets/secrets.kdbx
KP_KEY=~/.config/keepassxc/secrets.keyx

# kpenv <project> - load Env files/<project> into this shell (asks passphrase once)
kpenv() {
  set -a
  source <(keepassxc-cli show -s -a notes -k "$KP_KEY" "$KP_DB" "Env files/$1")
  set +a
}
```

```bash
kpenv myproject    # passphrase once, then the vars are set in this shell only
```

Interactive shell, for browsing several entries:

```bash
keepassxc-cli open -k "$KP_KEY" "$KP_DB"
> ls "API keys"
> show -s "API keys/anthropic"
> clip "API keys/anthropic"
> exit
```

- Never put the passphrase in scripts, `.bashrc`, or shell history
- `kpenv` vars live only in that shell. A new terminal needs `kpenv` again

### Option C: Secret Service (laptop, scripts read while unlocked)

While the KeePassXC window is unlocked, any script can read the exposed group with no prompt:

```bash
export ANTHROPIC_API_KEY=$(secret-tool lookup Title anthropic)
```

Setup:

1. `sudo apt install libsecret-tools` (provides `secret-tool`)
2. Turn off GNOME Keyring's Secret Service so KeePassXC can take it over:
   ```bash
   systemctl --user mask gnome-keyring-daemon.service gnome-keyring-daemon.socket
   cp /etc/xdg/autostart/gnome-keyring-secrets.desktop ~/.config/autostart/
   echo "Hidden=true" >> ~/.config/autostart/gnome-keyring-secrets.desktop
   ```
3. Log out and back in
4. Turn on both Secret Service settings from the tables above (app + database group)
5. Test: `secret-tool lookup Title anthropic`

Know before doing it:

- Apps that save logins in the keyring (Chrome, VS Code, `gh`, Git credential helpers) will now save into the KeePassXC exposed group, and need KeePassXC unlocked to read them. Old tokens in GNOME Keyring are not moved, so log in to those apps again
- Undo: `systemctl --user unmask gnome-keyring-daemon.service gnome-keyring-daemon.socket`, delete `~/.config/autostart/gnome-keyring-secrets.desktop`, log out and back in
- KeePassXC must start on login: `Settings > General > Automatically launch KeePassXC at system startup`

## SSH keys

KeePassXC can load SSH keys into `ssh-agent` on unlock and remove them on lock, so key files don't sit unencrypted in `~/.ssh/`.

1. `Settings > SSH Agent > Enable SSH Agent integration`
2. Entry under `SSH/`: private key as an attachment, its passphrase in the password field
3. Entry's `SSH Agent` tab: choose the attachment, tick "Add key to agent when database is opened/unlocked" and "Remove key from agent when database is closed/locked"
4. Test: unlock, then `ssh-add -l` lists the key

## Offline backup

- Every few months, copy `secrets.kdbx` + the key file to a USB stick kept at home
- Sync copies deletions and corruption too, so this copy is your real backup

## New machine checklist

1. `sudo apt install keepassxc syncthing`
2. `systemctl --user enable --now syncthing`, then pair with an existing device and accept the `Secrets` folder
3. Copy the key file to `~/.config/keepassxc/secrets.keyx` (`chmod 600`)
4. Open `~/Secrets/secrets.kdbx` and check that it unlocks
