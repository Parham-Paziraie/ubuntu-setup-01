# session-resume

Get your Claude Code and pi sessions back after the laptop turns off.

There are two tools here. Use one or both:

| Tool | What it does | Needs tmux? |
|---|---|---|
| **`t` (tmux + resurrect + continuum)** | One Ghostty window per project, tabs inside it. After a reboot, every project and tab comes back in its folder and relaunches `claude --continue` / `pi --continue` | yes |
| **`resume`** | Lists the folders where you last used claude/pi, newest first. Pick a number and it opens that one | no |

## Install

```bash
cd ~/created-by-me2/8-ubuntu-setup/session-resume
./install.sh
```

Then open a new terminal. Safe to re-run.

What it does:
- `~/.tmux.conf` -> symlink to `tmux.conf` here (an old one gets backed up as `.bak.<date>`)
- Clones TPM (the tmux plugin manager) and installs `tmux-resurrect` + `tmux-continuum` into `~/.tmux/plugins/`
- `~/.local/bin/recent-sessions` -> symlink to `bin/recent-sessions`
- Adds one line to `~/.bashrc` that loads `shell/resume.sh` (the `resume` and `t` commands)

---

## Part 1: `t`, one tmux session per project

### The model

Same as plain Ghostty (one window per project, tabs inside), but it survives closing the window and rebooting:

```
Ghostty window  "ubuntu-setup - ..."   <- tmux session = one project folder
 ├─ tab 1: ubuntu-setup                <- tmux windows, start in that folder
 └─ tab 2: session-resume
Ghostty window  "my-universe - ..."    <- another project, its own window
 └─ tab 1: my-universe
```

- **session** = one project = one Ghostty window. Named after the folder (`parent-folder` if that name is taken). Drag/maximize each window like before.
- **window** = a tab in the bottom bar. The tab name follows the folder you `cd` into.
- **pane** = a split inside a tab (optional).
- Ghostty window title = `project - tab`, so Alt+Tab shows which project is which.

### How to use

1. In Files, right-click a project folder, **Open in Ghostty**.
2. Type `t`.
   - First `t` after boot: starts tmux, **restores all saved projects**, then opens this folder's session.
   - Session for this folder exists: opens it (your tabs, your claude).
   - None yet: creates one for this folder.
   - Project already open in another Ghostty window: the new window shares the same tabs but shows its own tab (a "view" session, `project-2`). Closing that window removes the view only, the tabs stay.
3. Work as usual. New tabs open in the project folder.
4. Done for now? Just close the Ghostty window. Everything keeps running; `t` in that folder brings it back.

Repeat per project: each one gets its own Ghostty window.

### Keys

`Ctrl+b` is the "prefix": press Ctrl+b, let go, then press the key.

**Mouse**

| Action | Does |
|---|---|
| Click a tab | switch to it |
| Double-click empty bottom bar | new tab in the project folder |
| Right-click a tab | menu: **New After** (`w`) / **New At End** (`W`) in that tab's folder, **Move to Session** (`M`), Rename (`n`), Kill (`X`), Swap Left/Right |
| Click a split | focus it |
| Drag a split border | resize |
| Wheel | scroll back (`q` leaves scroll mode; tuned to 1 line per event in `tmux.conf` so Ghostty scrolls 3 lines per wheel click instead of 15) |
| Drag / double-click / triple-click | copy selection; when scrolled up, stays at your scroll position with highlight kept (click to clear, `q`/`Esc` or scroll to bottom to exit); when already at the bottom, exits scroll mode so you can keep typing |
| Shift + drag | select text with Ghostty's own selection (copy as usual) |

**Tabs**

| Key | Does |
|---|---|
| `Ctrl+b c` | new tab in the current folder |
| `Ctrl+b 1..9` | go to tab N |
| `Ctrl+b n` / `p` | next / previous tab |
| `Ctrl+b ,` | rename tab (stops following the folder) |
| `Ctrl+b &` | close tab |
| `Ctrl+b M` | move this tab to another project (pick from the list) |

**Projects (sessions)**

| Key | Does |
|---|---|
| `Ctrl+b s` | list all projects, Enter to jump, `x` to kill one |
| `Ctrl+b w` | list all projects + their tabs |
| `Ctrl+b $` | rename this project |
| `Ctrl+b d` | detach (same as closing the window) |

**Splits**

| Key | Does |
|---|---|
| `Ctrl+b %` | split side by side |
| `Ctrl+b "` | split top/bottom |
| `Ctrl+b z` | zoom this split full-tab (again to unzoom) |
| `Ctrl+b x` | close this split |

**Save / config**

| Key | Does |
|---|---|
| `Ctrl+b Ctrl+s` | save now (auto-save runs every 5 min) |
| `Ctrl+b Ctrl+r` | restore by hand |
| `Ctrl+b r` | reload `tmux.conf` |

Don't use Ghostty's own new tab (`Ctrl+Shift+T`) inside tmux: that tab is a plain shell and isn't saved.

### What happens on shutdown and boot

```
while you work    continuum saves all tabs + folders + what was running, every 5 min
                  -> ~/.local/share/tmux/resurrect/last
laptop off        tmux dies (that's normal)
laptop on         open Ghostty in a project folder, type t
                  -> t sees tmux is not running and restores the last save:
                     every project session + tab, in its folder, with its old screen text
                  -> other projects: open Ghostty in that folder, t (already restored)
                  -> tabs that had claude run:  claude --continue
                     tabs that had pi run:      pi --continue
```

`--continue` reopens the **latest conversation in that folder**, so you're back where you left off.

### Gotchas

- **Up to 5 minutes can be lost.** Work done after the last auto-save isn't saved. Before a planned shutdown, press `Ctrl+b Ctrl+s`.
- **Two claude tabs in the same folder** both come back as `claude --continue`, which is the *latest* conversation in that folder. For the other one, quit and run `claude --resume` to pick it from the list.
- **Restore only runs from `t`** when tmux is not running yet (the first `t` after boot). Plain `tmux` does not restore. If tmux is already running, `Ctrl+b Ctrl+r` restores by hand.
- Plain `tmux` (without `t`) makes numbered sessions (`0`, `1`, ...) that aren't tied to a folder. Use `t`; kill stray ones from `Ctrl+b s` with `x`.
- **Scroll speed in `agy` / `pi` vs `claude`:** `claude` uses alternate screen + mouse reporting and scrolls itself, while normal-screen TUIs (`agy`, `pi`, plain shells) fall back to tmux `copy-mode`. Because Ghostty sends 3 wheel events per mouse click (`mouse-scroll-multiplier = discrete:3`) and tmux's default `copy-mode` scrolls 5 lines per event (`3 × 5 = 15` lines/click), `tmux.conf` overrides `WheelUpPane`/`WheelDownPane` in `copy-mode` and `copy-mode-vi` to `-N 1` (3 lines/click). Change `-N 1` in `tmux.conf` and reload (`Ctrl+b r`) to adjust.
- **Selecting text while scrolled up doesn't jump to the bottom:** tmux's default `MouseDragEnd1Pane` / `DoubleClick1Pane` / `TripleClick1Pane` runs `copy-pipe-and-cancel`, which exits `copy-mode` and snaps back to the end of the conversation. `tmux.conf` checks `#{>:#{scroll_position},0}`: when scrolled up it runs `copy-pipe-no-clear` (copies and stays put; clicking clears the highlight, `q`/`Esc` or scrolling to the bottom exits), and when already at the bottom it still runs `copy-pipe-and-cancel` so you can type right away.

### If the tabs don't come back

- `t` prints `nothing was restored` when a restore brings back no sessions.
- Saves are kept for 30 days in `~/.local/share/tmux/resurrect/`. A `tmux_resurrect_<date>.txt` of several KB has many tabs; ~200 bytes means one tab.
- `last` is a link to the save that gets restored. To go back to an older one, point it there, then press `Ctrl+b Ctrl+r` (adds missing tabs, keeps open ones, and starts `claude --continue` in the tabs that had claude):

```bash
cd ~/.local/share/tmux/resurrect && ls -la
ln -sfn tmux_resurrect_<date>.txt last
```

### Fix log

**2026-12-27: tabs gone after the Dec 25 reboot**

- **Symptom:** after the reboot, `t` opened only the current folder. The save from Dec 25 15:30 (51 tabs) was fine.
- **Cause:** the restore never ran. Most likely the `last` link was missing or broken at boot, and `t` skipped the restore silently. Not proven: later autosaves had already replaced the link.
- **Fix 1:** `t` checks `last` before restoring (`_t_fix_last` in `shell/resume.sh`). If it is missing, broken or empty, it uses the newest save that has tabs. Tested with a broken link, a missing link and no saves.
- **Fix 2:** tabs with an empty title were saved with shifted columns, so they came back in the wrong folder. `bin/fix-save` corrects each save (hook in `tmux.conf`).
- **One-time recovery:** the 49 missing tabs were rebuilt by a throwaway script from the 15:30 save, with the last messages and reopen command printed in the old claude/agy tabs. This is not part of the setup: the next reboot restores the normal way.

---

## Part 2: `resume` (no tmux needed)

**What it is:** a command you type in any terminal. No Claude session needed, nothing to open first.

**What it replaces:** remembering the folder yourself. Without it you would `cd ~/some/project` then run `claude --continue`. `resume` shows you the folders, you pick a number, and it does the `cd` + `--continue` for you.

**When to use it:**
- You're not using tmux (or tmux wasn't running before shutdown)
- You forgot where you were working last week

```
$ resume
  1       now  claude  ~/created-by-me2/8-ubuntu-setup
  2   34m ago  claude  ~/created-by-me2/7-agentic-dev
  3    7h ago  pi      ~/created-by-me2/my-universe/marketing
resume which? (number, Enter to cancel) 2
-> /home/x13/created-by-me2/7-agentic-dev (claude --continue)
```

- `resume`: show the list and ask for a number
- `resume 2`: jump straight to row 2
- `resume -n 30 [N]`: show more rows (default is 15)
- `recent-sessions`: only print the list, don't open anything
- `recent-sessions --all`: also show folders that were deleted (old worktrees)

It runs `claude --continue` or `pi --continue`, depending on which tool you used there last. It continues the **latest** conversation in that folder; for an older one, run `/resume` inside claude afterwards. Inside tmux, press `Ctrl+b c` first so it opens in a new tab.

Where it reads from (read-only):
- Claude Code: `~/.claude/projects/*/<session>.jsonl` (the `cwd` field)
- pi: `~/.pi/agent/sessions/*/<session>.jsonl` (the first line's `cwd`)

---

## Files

| File | Purpose |
|---|---|
| `install.sh` | sets everything up |
| `tmux.conf` | tmux config: mouse, tab names from folders, window titles, right-click menu, plugins, auto save/restore |
| `bin/recent-sessions` | Python script: lists the newest session folder per project |
| `bin/fix-save` | runs after each tmux save, keeps the folder of tabs with an empty title |
| `shell/resume.sh` | `resume` and `t` (per-project sessions), loaded from `~/.bashrc` |

## Uninstall

```bash
rm ~/.tmux.conf ~/.local/bin/recent-sessions
rm -rf ~/.tmux/plugins ~/.local/share/tmux/resurrect
# then delete the "session-resume" line from ~/.bashrc
```
