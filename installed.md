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
