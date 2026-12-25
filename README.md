# i3-config

My i3 setup (X11, Fedora), using the [Nord](https://www.nordtheme.com/) colors.

## Contents

| Path (inside `home/`) | Purpose |
|---|---|
| `.config/i3/config` | i3: key bindings, colors, gaps, workspaces |
| `.config/i3/brightness.sh` | Brightness of the active screens (laptop panel, and external monitors over DDC/CI) |
| `.config/i3/screenshot.sh` | Screenshots: full screen, area, delayed |
| `.config/i3/workspaces.py` | Puts workspaces back in place after docking |
| `.config/i3status/i3status.conf` | Status bar (py3status) |
| `.config/picom/`, `rofi/`, `dunst/`, `terminator/` | Compositor, launcher, notifications, terminal |
| `.config/autorandr/` | Screen profiles: `mobile`, `benq`, `docked` |
| `.XCompose` | `'` then `c` types `ç` |

## Installation

```sh
sudo dnf install $(cat packages.txt)
./install.sh --dry-run   # show what would be done
./install.sh             # create the links, back up existing files
i3-msg restart
```

The files in `$HOME` become links to this repository: editing one edits the other.

### System settings

```sh
# US international keyboard with dead keys
sudo localectl set-x11-keymap us "" intl terminate:ctrl_alt_bksp
# check the screens when resuming from sleep
sudo systemctl enable autorandr.service
# external monitor brightness without sudo (or reboot)
sudo modprobe i2c-dev
sudo udevadm control --reload && sudo udevadm trigger --subsystem-match=i2c-dev
```

## Main key bindings

`$mod` is the Super key.

| Keys | Action |
|---|---|
| `$mod+Return` | Terminal |
| `$mod+d` / `$mod+Shift+d` | Applications / commands |
| `$mod+Tab` | Open windows |
| `Print` | Screenshot of the full screen |
| `$mod+Shift+s` | Screenshot of an area |
| `$mod+Shift+x` | Screenshot after 5 s |
| `$mod+Ctrl+Left` / `Right` | Move the workspace to the other screen |
| `$mod+BackSpace` | Lock, log out, suspend, hibernate, reboot, shut down |
