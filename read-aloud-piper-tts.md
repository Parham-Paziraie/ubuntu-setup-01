# Read aloud - Piper TTS (offline)

Select text anywhere (Claude Code, browser, PDF), press `Super+R`, hear it. Press `Super+R` again to stop. Pause and jump ±10s while it reads.

- Player: `mpv`, controlled over its IPC socket (pause, seek, speed).
- Engine: [Piper](https://github.com/OHF-Voice/piper1-gpl), neural TTS, runs on CPU, fully offline.
- Privacy: after the one-time voice download, no text leaves the machine.
- Automated: `ubuntu-26.04-setup.sh` section 12 + `dotfiles/install.sh` do everything below.

## Tried before (all robotic, not needed)

| Package | Note |
| --- | --- |
| `espeak-ng`, `speech-dispatcher` | `espeak-ng` ships with Ubuntu; `spd-say` CLI |
| `flite` | CMU Festival-lite |
| `libttspico-utils` | SVOX Pico, `pico2wave` |
| `festival` | old Edinburgh engine |
| `okular` + `qt6-speech-speechd-plugin` | Okular "Speak text", uses speech-dispatcher |

Remove them if you want: `sudo apt remove flite libttspico-utils festival`. Keep `espeak-ng` + `speech-dispatcher` - Ubuntu's screen reader uses them. Piper bundles its own espeak-ng phonemizer.

## Requirements

- Ubuntu GNOME on Wayland.
- `wl-clipboard` (`wl-paste`) - reads the selection. `sudo apt install wl-clipboard` if missing.
- `mpv` + `socat` - player and its remote control. `sudo apt install mpv socat`.
- PipeWire (`pw-play`) - default on Ubuntu, only used in the test below.
- `uv` (or `pipx`) to install Piper.

## Manual install

### 1. Piper

```bash
uv tool install piper-tts      # or: pipx install piper-tts
piper --help                   # binary lands in ~/.local/bin/piper
```

### 2. Voice

```bash
mkdir -p ~/.local/share/piper && cd ~/.local/share/piper
b=https://huggingface.co/rhasspy/piper-voices/resolve/main/en/en_US/lessac/medium
curl -LO $b/en_US-lessac-medium.onnx        # ~60 MB model
curl -LO $b/en_US-lessac-medium.onnx.json   # config, needed next to the .onnx
```

Test:

```bash
echo "Hello, this is Piper." | piper -m ~/.local/share/piper/en_US-lessac-medium.onnx -f /tmp/t.wav && pw-play /tmp/t.wav
```

Other voices: browse [rhasspy/piper-voices](https://huggingface.co/rhasspy/piper-voices) (`low` / `medium` / `high` quality). Download both `.onnx` and `.onnx.json`.

### 3. The `read-aloud` script

Lives in `dotfiles/bin/read-aloud`, linked by `dotfiles/install.sh` (entry in `links.txt`):

```bash
cd dotfiles && ./install.sh
# or by hand:
ln -s ~/.dotfiles/bin/read-aloud ~/.local/bin/read-aloud
```

What it does:

- Already speaking -> kills the running pipeline (toggle stop).
- Text source: stdin if piped, else mouse selection (`wl-paste --primary`) or clipboard (`wl-paste`), whichever changed since the last run:
  - Why: copies over SSH (tmux in the VPS, OSC 52) set only the clipboard, so the selection holds stale text.
  - GNOME has no clipboard-change events (`wl-paste --watch` needs wlroots data-control), so the script stores hashes of both in `$XDG_RUNTIME_DIR/read-aloud.last` and compares.
  - Both changed -> clipboard (copy is deliberate, selecting happens by accident). Neither changed -> same source as last time (replay).
- GNOME shortcuts run with a non-tty, empty stdin - so empty stdin must fall through to the selection.
- Strips code blocks, markdown symbols, link URLs, Claude Code TUI glyphs (`●`, `⎿`).
- Streams Piper's raw PCM into mpv, so long text starts at once:
  ```bash
  piper -m <voice>.onnx --output-raw |
    mpv --no-video --no-terminal --cache=yes --demuxer-seekable-cache=yes \
        --demuxer=rawaudio --demuxer-rawaudio-format=s16le --demuxer-rawaudio-channels=1 \
        --demuxer-rawaudio-rate=<sample_rate> --input-ipc-server=$XDG_RUNTIME_DIR/read-aloud.sock -
  ```
- `--cache=yes --demuxer-seekable-cache=yes` = seeking inside a pipe works: back anywhere, forward up to what Piper has generated (Piper is many times faster than real-time, so usually all of it).
- Controls send JSON to the socket with `socat`, e.g. `echo '{"command":["seek",-10,"relative+exact"]}' | socat - $XDG_RUNTIME_DIR/read-aloud.sock`.
- Subcommands: `read-aloud pause | fwd | back | faster | slower`.
- Sample rate is read from the voice's `.onnx.json`.
- PID of the process group is stored in `$XDG_RUNTIME_DIR/read-aloud.pid`.

### 4. Shortcuts

| Shortcut | Command | gsettings id |
| --- | --- | --- |
| `Super+R` | `read-aloud` (start / stop) | `read-aloud` |
| `Super+Shift+R` | `read-aloud pause` | `read-aloud-pause` |
| `Super+[` | `read-aloud back` (-10s) | `read-aloud-back` |
| `Super+]` | `read-aloud fwd` (+10s) | `read-aloud-fwd` |

GUI: Settings -> Keyboard -> View and Customize Shortcuts -> Custom Shortcuts -> `+`, one per row. Command must be the full path, e.g. `/home/<user>/.local/bin/read-aloud pause` (shortcuts don't load `~/.bashrc`).

CLI (one shortcut; repeat with each id / args / binding, or see the loop in `ubuntu-26.04-setup.sh` section 12):

```bash
B=org.gnome.settings-daemon.plugins.media-keys.custom-keybinding
P=/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/read-aloud/
cur=$(gsettings get org.gnome.settings-daemon.plugins.media-keys custom-keybindings)
# append P to the list (if the list is "@as []", use "['$P']" instead)
gsettings set org.gnome.settings-daemon.plugins.media-keys custom-keybindings "${cur%]}, '$P']"
gsettings set $B:$P name    'Read aloud (Piper)'
gsettings set $B:$P command "$HOME/.local/bin/read-aloud"
gsettings set $B:$P binding '<Super>r'
```

## Usage

| Action | How |
| --- | --- |
| Read selection | select with mouse, `Super+R` |
| Read clipboard (incl. copied on VPS) | copy, `Super+R` |
| Stop | `Super+R` again |
| Pause / resume | `Super+Shift+R` |
| -10s / +10s | `Super+[` / `Super+]` |
| Speed +/-0.1 | `read-aloud faster` / `read-aloud slower` (no shortcut) |
| From terminal | `echo "text" \| read-aloud` or `read-aloud < file.txt` |
| Other voice | `PIPER_VOICE=~/.local/share/piper/<voice>.onnx read-aloud` |

Default speed: Piper's `--length-scale` (e.g. `0.85` faster, `1.2` slower) - add it to the `piper` call in the script.

## Troubleshooting

- Nothing happens: run `read-aloud` in a terminal with some text selected and look for errors.
- Silent but no error: `pgrep -af 'piper|mpv'`; kill leftovers, `rm $XDG_RUNTIME_DIR/read-aloud.{pid,sock}`.
- Reads the wrong text (selection vs clipboard): copy it again, or `rm $XDG_RUNTIME_DIR/read-aloud.last`.
- Pause / seek keys do nothing: only work while reading (the socket exists only then).
- Chipmunk / slow audio: rate mismatch - check `sample_rate` in the voice's `.onnx.json`.
- `piper: command not found` from the shortcut: confirm `~/.local/bin/piper` exists (script adds `~/.local/bin` to `PATH`).

## Uninstall

```bash
uv tool uninstall piper-tts
rm -rf ~/.local/share/piper ~/.local/bin/read-aloud
for id in read-aloud read-aloud-pause read-aloud-back read-aloud-fwd; do
  gsettings reset-recursively org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/$id/
done
# then remove those paths from the custom-keybindings list
```
