if in Files, the photo and video thumbnail was loading:
> nautilus -q 

## Obsidian: "EMFILE: too many open files, watch ..."

- **Cause:** all inotify instances (file watchers) for the user were taken. The default limit is 128 per user, and many open `agy`, VS Code, Claude and Chrome processes add up. The app showing the error is usually not the one using them.
- **Fix** (applies right away, survives reboot):

```bash
printf 'fs.inotify.max_user_instances = 1024\nfs.inotify.max_user_watches = 524288\n' | sudo tee /etc/sysctl.d/60-inotify.conf
sudo sysctl -p /etc/sysctl.d/60-inotify.conf
```

- **Check:** `sysctl fs.inotify`
- **Undo:** `sudo rm /etc/sysctl.d/60-inotify.conf`, then reboot.
- **Find forgotten agent sessions** (closing a terminal does not close what runs in tmux):

```bash
ps -C agy,claude -o pid,tty,etime,rss,args --sort=-rss
```
