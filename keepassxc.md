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

## Use from the terminal

```bash
DB=~/Secrets/secrets.kdbx
KEY=~/.config/keepassxc/secrets.keyx

keepassxc-cli ls -k "$KEY" "$DB" "API keys"
keepassxc-cli show -s -a password -k "$KEY" "$DB" "API keys/anthropic"
keepassxc-cli clip -k "$KEY" "$DB" "API keys/anthropic"   # copy, clears after 10s
```

- It asks for the passphrase on every call. Don't put the passphrase in scripts or shell history

## Offline backup

- Every few months, copy `secrets.kdbx` + the key file to a USB stick kept at home
- Sync copies deletions and corruption too, so this copy is your real backup

## New machine checklist

1. `sudo apt install keepassxc syncthing`
2. `systemctl --user enable --now syncthing`, then pair with an existing device and accept the `Secrets` folder
3. Copy the key file to `~/.config/keepassxc/secrets.keyx` (`chmod 600`)
4. Open `~/Secrets/secrets.kdbx` and check that it unlocks
