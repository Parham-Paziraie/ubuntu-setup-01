# Installed Manually

Tools set up outside `ubuntu-26.04-setup.sh`.

## Pi coding agent

The installer pulls the npm package `@earendil-works/pi-coding-agent`, so it
needs Node and npm already on PATH - run it after section 5 of the setup script
(nvm + Node LTS).

```bash
curl -fsSL https://pi.dev/install.sh | sh
```

Once the installation completes, reload your shell configuration or restart the
terminal:

```bash
source ~/.bashrc
```
Best way: npm (official) — latest + self-updating                                                                                                                                                                                                                                                                       ```bash
   npm install -g --ignore-scripts @earendil-works/pi-coding-agent                                                                                           ```
 Or the official installer, which pulls the same latest release:                                                                                                                                                                                                                                                         ```bash
   curl -fsSL https://pi.dev/install.sh | sh                                                                                                                 ```
 Both give you the current npm version (pi publishes updates to npm continuously), and pi updates itself — it checks pi.dev/api/latest-version at startup,   and you force it anytime with:
                                                                                                                                                             ```bash                                                                                                                                                       pi update --self        # update pi only
   pi update --all        
   
# update pi + packages
   
   
____________



curl -fsSL https://get.pnpm.io/install.sh | sh -

If you hit this class of problem again with some other tool, the general cure is to carry globals forward when you upgrade Node:

nvm install --lts --reinstall-packages-from=current


______________________

sudo apt update
sudo apt install intel-media-va-driver-non-free
sudo usermod -aG render $USER


_____________

  V=$(curl -s https://api.github.com/repos/supabase/cli/releases/latest | grep -oP '"tag_name": "v\K[^"]+')
  curl -fsSLo /tmp/supabase.deb https://github.com/supabase/cli/releases/download/v$V/supabase_${V}_linux_amd64.deb
  sudo dpkg -i /tmp/supabase.deb
  supabase --version
  
  _________________________
  
  ## voice to text
  
  
  sudo add-apt-repository ppa:canonical-desktop-team/myna
sudo apt install myna-config

## Read aloud (Piper, offline TTS)

See [read-aloud-piper-tts.md](read-aloud-piper-tts.md). `Super+R` reads the selection, press again to stop. `Super+Shift+R` pause, `Super+[` / `Super+]` seek ±10s.


__________________________

1. 
sudo apt update && sudo apt install -y curl
Use code with caution.
2. Run the official Antigravity CLI installer:bash
curl -fsSL https://antigravity.google/cli/install.sh | bash
Use code with caution.
3. Ensure ~/.local/bin is in your PATH and reload your shell:bash
export PATH="$HOME/.local/bin:$PATH"
source ~/.bashrc
Use code with caution.
(Use source ~/.zshrc if you use Zsh. If agy is still not found after reopening your terminal, add export PATH="$HOME/.local/bin:$PATH" to your ~/.bashrc.)
4. Verify and launch:bash
agy --version

### Enable `auto` mode on Ubuntu 24.04+ / 26.04 (AppArmor)

Ubuntu's `kernel.apparmor_restrict_unprivileged_userns = 1` blocks `agy`'s Linux namespace terminal sandbox, causing `auto` mode to be hidden from `Shift+Tab` and `/config`. Add a targeted AppArmor profile allowing `userns` for `~/.local/bin/agy*` (the wildcard covers auto-updated binaries):

```bash
printf 'abi <abi/4.0>,\ninclude <tunables/global>\n\nprofile agy /home/%s/.local/bin/agy* flags=(unconfined) {\n  userns,\n}\n' "$USER" | sudo tee /etc/apparmor.d/agy && sudo apparmor_parser -r /etc/apparmor.d/agy
```

Then restart the shared CLI server so new sessions pick up the profile:

```bash
agy server restart
```

Verify by launching `agy` and pressing `Shift+Tab` — `auto` should now appear between `accept-edits` and `plan` (requires a personal Google account or GCP Pay-As-You-Go; not yet available on Workspace/Enterprise accounts).

## AFFiNE (AppImage)

Download the linux-x64 `.appimage` from https://github.com/toeverything/AFFiNE/releases.

- Needs FUSE 2: `sudo apt install libfuse2t64`
- Ubuntu 26.04 blocks the Electron sandbox (`kernel.apparmor_restrict_unprivileged_userns = 1`), so launch with `--no-sandbox`.

```bash
mkdir -p ~/Applications ~/.local/share/icons
mv ~/Downloads/affine-*-linux-x64.appimage ~/Applications/affine.appimage
chmod +x ~/Applications/affine.appimage

# icon
cd /tmp && ~/Applications/affine.appimage --appimage-extract 'usr/share/icons/hicolor/512x512/apps/affine-electron.png'
cp squashfs-root/usr/share/icons/hicolor/512x512/apps/affine-electron.png ~/.local/share/icons/affine.png
rm -rf squashfs-root

# menu entry
cat > ~/.local/share/applications/affine.desktop <<DESK
[Desktop Entry]
Name=AFFiNE
Exec=$HOME/Applications/affine.appimage --no-sandbox %U
Type=Application
Categories=Office;
Terminal=false
Icon=$HOME/.local/share/icons/affine.png
DESK
```

Update: replace `~/Applications/affine.appimage` with the new download (same name).
