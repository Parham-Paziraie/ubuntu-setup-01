# session-resume

Get your Claude Code and pi sessions back after the laptop turns off.

There are two tools here. Use one or both:

| Tool | What it does | Needs tmux? |
|---|---|---|
| **tmux + resurrect + continuum** | Restores every terminal tab in its folder and relaunches `claude --continue` / `pi --continue` on its own | yes |
| **`resume`** | Lists the folders where you last used claude/pi, newest first. Pick a number and it opens that one | no |

## Install

```bash
cd ~/created-by-me2/random-project/ubuntu-setup/session-resume
./install.sh
```

Then open a new terminal. Safe to re-run.

What it does:
- `~/.tmux.conf` -> symlink to `tmux.conf` here (an old one gets backed up as `.bak.<date>`)
- Clones TPM (the tmux plugin manager) and installs `tmux-resurrect` + `tmux-continuum` into `~/.tmux/plugins/`
- `~/.local/bin/recent-sessions` -> symlink to `bin/recent-sessions`
- Adds one line to `~/.bashrc` that loads `shell/resume.sh` (the `resume` and `t` commands)

---

## Part 1: tmux, the short version

### The fear: "do I need a new tmux per folder and remember its name?"

No. **Use one tmux session for everything.** It's called `main`, and you never type that name yourself.

```
tmux session "main"            <- one, always the same
 ├─ window 1: ubuntu-setup     <- names come from the folder, automatically
 ├─ window 2: my-universe
 └─ window 3: firstmate
```

- **session** = the whole workspace. You only ever have one (`main`).
- **window** = a tab inside it. One per project folder. **The name is set automatically** to the folder you're in (`cd` somewhere and the name changes).
- **pane** = a split inside a window (optional, e.g. claude on the left, a shell on the right).

### Daily use

Your normal flow stays the same: in Files, right-click a folder, **Open in Ghostty**, then type `t`.

`t` looks at the folder you are in:

| Situation | What `t` does |
|---|---|
| First `t` after boot | starts tmux, **restores all saved tabs**, then goes to the tab for this folder (or opens one) |
| A tab for this folder already exists | switches to it (so you land on that project's claude) |
| No tab for this folder yet | opens a new tab here. Run `claude` in it |

No `cd`, no names to remember.

| You want to | Do this |
|---|---|
| Open a project | Files, right-click, Open in Ghostty, `t` |
| Switch tabs | click the tab in the bottom bar, or `Ctrl+b` then the tab number |
| Split the screen | `Ctrl+b` then `%` (side by side) or `"` (top/bottom) |
| Move between splits | click it |
| Scroll back | mouse wheel (press `q` to leave scroll mode) |
| Close a tab | exit the program, then type `exit` |
| Leave tmux but keep it all running | `Ctrl+b` then `d` (detach), or just close Ghostty. `t` brings it back |
| Save right now | `Ctrl+b` then `Ctrl+s` |
| Restore by hand | `Ctrl+b` then `Ctrl+r` |

`Ctrl+b` is the "prefix": press Ctrl+b, let go, then press the next key.

### What happens on shutdown and boot

```
while you work    continuum saves all tabs + folders + what was running, every 5 min
                  -> ~/.local/share/tmux/resurrect/last
laptop off        tmux dies (that's normal)
laptop on         open Ghostty anywhere, type t
                  -> t sees tmux is not running and restores the last save:
                     every tab, in its folder, with its old screen text
                  -> tabs that had claude run:  claude --continue
                     tabs that had pi run:      pi --continue
```

`--continue` reopens the **latest conversation in that folder**, so you're back where you left off.

### Gotchas

- **Up to 5 minutes can be lost.** Work done after the last auto-save isn't saved. Before a planned shutdown, press `Ctrl+b Ctrl+s`.
- **Two claude tabs in the same folder** both come back as `claude --continue`, which is the *latest* conversation in that folder. For the other one, quit and run `claude --resume` to pick it from the list.
- **Restore only runs from `t`** when tmux is not running yet (the first `t` after boot). Plain `tmux` does not restore. If tmux is already running, `Ctrl+b Ctrl+r` restores by hand.
- The bottom bar's tab names follow the folder of whatever is running in the tab. Want a fixed name? `Ctrl+b ,` to rename it.
- Changed `tmux.conf`? `Ctrl+b r` reloads it.

---

## Part 2: `resume` (no tmux needed)

**What it is:** a command you type in any terminal. No Claude session needed, nothing to open first.

**What it replaces:** remembering the folder yourself. Without it you would `cd ~/some/project` then run `claude --continue`. `resume` shows you the folders, you pick a number, and it does the `cd` + `--continue` for you.

**When to use it:**
- You're not using tmux (or tmux wasn't running before shutdown)
- You forgot where you were working last week

```
$ resume
  1       now  claude  ~/created-by-me2/random-project/ubuntu-setup
  2   34m ago  claude  ~/created-by-me2/random-project/agentic-dev
  3    7h ago  pi      ~/created-by-me2/my-universe/marketing
resume which? (number, Enter to cancel) 2
-> /home/x13/created-by-me2/random-project/agentic-dev (claude --continue)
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
| `tmux.conf` | tmux config: mouse, tab names from folder names, plugins, auto save/restore |
| `bin/recent-sessions` | Python script: lists the newest session folder per project |
| `shell/resume.sh` | `resume` and `t` commands, loaded from `~/.bashrc` |

## Uninstall

```bash
rm ~/.tmux.conf ~/.local/bin/recent-sessions
rm -rf ~/.tmux/plugins ~/.local/share/tmux/resurrect
# then delete the "session-resume" line from ~/.bashrc
```
