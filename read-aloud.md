Shortcuts (all set up on your machine):

┌───────────────┬──────────────────────────────────────────────────────────────────────────────────────────────────┐
│      Key      │                                              Action                                              │
├───────────────┼──────────────────────────────────────────────────────────────────────────────────────────────────┤
│ Super+R       │ start reading the selection or clipboard, or stop                                                │
├───────────────┼──────────────────────────────────────────────────────────────────────────────────────────────────┤
│ Super+Shift+R │ pause / resume                                                                                   │
├───────────────┼──────────────────────────────────────────────────────────────────────────────────────────────────┤
│ Super+[       │ -10s                                                                                             │
├───────────────┼──────────────────────────────────────────────────────────────────────────────────────────────────┤
│ Super+]       │ +10s (only as far as Piper has generated, which is usually the whole text after a second or two) │
└───────────────┴──────────────────────────────────────────────────────────────────────────────────────────────────┘

In the terminal, the same things work as read-aloud pause | back | fwd. There are also read-aloud faster | slower, which change the speed by 0.1 without changing the pitch. Those two have no shortcut.

_____________
older:


How to use it:
- Select text with the mouse (in Claude Code, the browser, anywhere), then press Super+R.
- Press Super+R again to stop.
- If nothing is selected, it reads the clipboard instead.
- From a terminal: echo "text" | read-aloud.
- Code blocks and markdown symbols (*, #, the ● bullets in Claude Code) are removed before reading.
- Long texts start right away, because the audio plays while Piper is still generating it.

Tested: piping text in and stopping it with a second run both worked, and nothing was left running. The shortcut itself is set up but untested, so please try it: select some text and press Super+R.

Saved in your repo (so it won't get lost again):
- dotfiles/bin/read-aloud is the script. It's added to links.txt and linked to ~/.local/bin/read-aloud.
- ubuntu-26.04-setup.sh section 12 now installs Piper, downloads the voice and sets the shortcut.
- installed.md has a "Read aloud" note, including the list of old robotic packages you tried.
- The dotfiles README table has a new row for the script.
