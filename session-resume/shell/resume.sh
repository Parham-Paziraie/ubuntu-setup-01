# shellcheck shell=bash
# Sourced from ~/.bashrc by session-resume/install.sh.
#   resume        pick a recent session directory from a numbered list
#   resume 3      jump straight to row 3
#   resume -n 30  show more rows in the picker
# Goes to the directory and runs `claude --continue` or `pi --continue`,
# depending on which tool was used there last.
resume() {
  local rows=15
  if [ "${1:-}" = "-n" ]; then rows="${2:-15}"; shift 2; fi
  local list
  list="$(recent-sessions --tsv -n "$rows")" || return
  [ -n "$list" ] || { echo "no recent sessions found"; return 1; }

  local pick="${1:-}"
  if [ -z "$pick" ]; then
    recent-sessions -n "$rows"
    read -rp "resume which? (number, Enter to cancel) " pick
    [ -n "$pick" ] || return 0
  fi
  case "$pick" in *[!0-9]*) echo "not a number: $pick"; return 1 ;; esac

  local line tool dir
  line="$(sed -n "${pick}p" <<<"$list")"
  [ -n "$line" ] || { echo "no row $pick"; return 1; }
  tool="${line%%$'\t'*}"
  dir="${line##*$'\t'}"
  cd "$dir" || return
  echo "-> $dir ($tool --continue)"
  "$tool" --continue
}

# t: open tmux on the folder you are in.
#   - first run after boot: starts tmux and restores the last saved tabs
#   - a tab for this folder already exists: switches to it
#   - otherwise: opens a new tab here
# Everything lives in one tmux session called "main"; you never type it.
t() {
  local restore="$HOME/.tmux/plugins/tmux-resurrect/scripts/restore.sh"
  if ! tmux has-session -t main 2>/dev/null; then
    tmux new-session -d -s main -c "$PWD"
    # Runs to completion before we continue (replaces the empty first tab).
    [ -x "$restore" ] && [ -e "$HOME/.local/share/tmux/resurrect/last" ] &&
      tmux run-shell "$restore"
  fi

  local win
  win="$(tmux list-windows -t main -F '#{window_id} #{pane_current_path}' |
    awk -v d="$PWD" '{id=$1; $1=""; if (substr($0,2)==d) {print id; exit}}')"
  if [ -n "$win" ]; then
    tmux select-window -t "$win"
  else
    win="$(tmux new-window -P -F '#{window_id}' -t main -c "$PWD")"
  fi

  if [ -n "${TMUX:-}" ]; then
    tmux switch-client -t main
  else
    tmux attach-session -t main
  fi
}
