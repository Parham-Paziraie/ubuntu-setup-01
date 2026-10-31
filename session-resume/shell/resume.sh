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

# One tmux session for everything: attach if it exists, create it if not.
alias t='tmux new-session -A -s main'
