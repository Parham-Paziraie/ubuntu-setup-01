Why it doesn't work here
- Voice dictation records from the microphone on the machine where the claude process runs. Here that's the VPS, not your laptop.
- I checked: you're connected over SSH, and the VPS has no microphone device (/dev/snd only has seq and timer) and no recording tools (arecord, sox).
- Your laptop's mic can't reach the VPS on its own.

What it would take (not worth it)
- Send your laptop's mic audio to the VPS over SSH, using a PulseAudio or PipeWire tunnel or a reverse port forward.
- Install a virtual audio device and recording tools on the VPS.
- Fragile setup, it adds delay, and it breaks whenever you reconnect.

Zero-config alternative
- Use your laptop's own dictation. It types into the SSH terminal like a keyboard, so the VPS doesn't need anything:
  - macOS: press Fn twice (Dictation)
  - Windows: Win + H
  - Linux desktop: e.g. GNOME's built-in voice typing, or nerd-dictation
- Or run Claude Code on your laptop and work on the VPS from there. Native voice then works.
