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

# t: open the tmux session for the folder you are in (one session per project).
#   - first run after boot: starts tmux and restores the last saved sessions
#   - a session for this folder already exists: attaches to it
#   - otherwise: creates one, named after the folder
# Run it in a fresh Ghostty window per project: each window = one project,
# its tmux tabs (windows) all start in that folder.
t() {
  local dir="$PWD" boot="" s
  local restore="$HOME/.tmux/plugins/tmux-resurrect/scripts/restore.sh"
  if ! tmux has-session 2>/dev/null; then
    # Throwaway session so the server exists while resurrect restores.
    boot="__boot"
    tmux new-session -d -s "$boot" -c "$dir"
    _t_fix_last
    tmux run-shell "$restore"
    [ "$(tmux list-sessions | wc -l)" -gt 1 ] ||
      { echo "t: nothing was restored. Saves: ~/.local/share/tmux/resurrect"; sleep 3; }
  fi

  s="$(_t_find_session "$dir")"
  if [ -z "$s" ]; then
    s="$(_t_new_name "$dir")"
    tmux new-session -d -s "$s" -c "$dir"
  fi
  [ -n "$boot" ] && tmux kill-session -t "=$boot" 2>/dev/null

  _t_drop_views
  if [ -n "${TMUX:-}" ]; then
    tmux switch-client -t "=$s"
  else
    # Project already open in another window: attach to a "view" session that
    # shares its tabs but keeps its own current tab. Gone when the window closes.
    if [ "$(tmux display-message -p -t "=$s:" '#{session_attached}')" -gt 0 ]; then
      local v="$s-2" n=3
      while tmux has-session -t "=$v" 2>/dev/null; do v="$s-$((n++))"; done
      tmux new-session -d -t "=$s" -s "$v" -c "$dir"
      # set after attaching: tmux kills an unattached session the moment it's set
      tmux attach-session -t "=$v" -c "$dir" \; set-option destroy-unattached on
      return
    fi
    # -c resets the session folder (new tabs open here), e.g. after a restore.
    tmux attach-session -t "=$s" -c "$dir"
  fi
}

# resurrect silently restores nothing when its "last" link is missing, dangling or
# points to an empty file. Point it at the newest save that has panes in it.
_t_fix_last() {
  local dir="$HOME/.local/share/tmux/resurrect" f
  grep -q '^pane' "$dir/last" 2>/dev/null && return
  f="$(grep -l '^pane' "$dir"/tmux_resurrect_*.txt 2>/dev/null | tail -n 1)"
  [ -n "$f" ] && ln -sfn "$(basename "$f")" "$dir/last"
}

# Kill leftover view sessions nobody is looking at (e.g. brought back by a restore).
_t_drop_views() {
  tmux list-sessions -F "#{session_name}"$'\t'"#{session_group}"$'\t'"#{session_grouped}"$'\t'"#{session_attached}" |
    awk -F'\t' '$3 == 1 && $1 != $2 && $4 == 0 { print $1 }' |
    while read -r x; do tmux kill-session -t "=$x"; done
}

# Session for $1 (views skipped): one started in that folder, or one named after
# it whose folder is inside it (resurrect restores the session in its first tab's folder).
_t_find_session() {
  local base
  base="$(_t_clean "$(basename "$1")")"
  tmux list-sessions -F "#{session_name}"$'\t'"#{session_path}"$'\t'"#{session_grouped}"$'\t'"#{session_group}" | awk -F'\t' -v d="$1" -v b="$base" '
    $1 == "__boot" || ($3 == 1 && $1 != $4) { next }
    $2 == d { print $1; found=1; exit }
    $1 == b && index($2 "/", d "/") == 1 { named=$1 }
    END { if (!found && named != "") print named }'
}

# Folder name, made unique: "api", then "parent-api", then "parent-api-2"...
_t_new_name() {
  local name n=2
  name="$(_t_clean "$(basename "$1")")"
  tmux has-session -t "=$name" 2>/dev/null &&
    name="$(_t_clean "$(basename "$(dirname "$1")")")-$name"
  local try="$name"
  while tmux has-session -t "=$try" 2>/dev/null; do try="$name-$((n++))"; done
  echo "$try"
}

# tmux session names cannot contain "." or ":"
_t_clean() { local x="${1//./_}"; echo "${x//:/_}"; }
