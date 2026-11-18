echo 'set -g focus-events on' >> ~/.tmux.conf
tmux source-file ~/.tmux.conf
Then detach and reattach (tmux detach, then tmux attach) so the setting reaches the running clients.

