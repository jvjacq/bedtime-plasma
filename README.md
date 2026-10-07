# Bedtime (Plasma)

A KDE Plasma 6 panel widget that winds the desktop down at night.

At the scheduled start time (22:00 by default) the screen turns greyscale and
the volume is set to 0%. At the end time (06:00 by default) colour comes back
and the volume returns to what it was before bedtime.

The panel icon is a moon, bright while bedtime mode is on and faded while it
is off:

- Click it to switch bedtime mode on or off, turn the daily schedule on or
  off, and change the start and end times
- Middle-click it to toggle bedtime mode

Switching it by hand lasts until the next scheduled start or end.

## How it works

- `bin/bedtime` does the work. Greyscale uses KWin's built-in Colour Blindness
  Correction effect in its "All (greyscale mode)" setting, and the volume is
  set with `wpctl`. Run `bedtime` without arguments to list its commands.
- `bedtime.timer` runs `bedtime tick` every minute; it only acts at the start
  and end times. `bedtime.service` applies the schedule at login.
- The widget calls the script and shows its state.
- Settings live in `~/.config/bedtime.conf`.

## Installation

```bash
./install.sh
```

This installs the script to `~/.local/bin`, enables the systemd user units
and installs or updates the widget. Then add **Bedtime** to a panel.

## Uninstall

```bash
bedtime off
systemctl --user disable --now bedtime.timer bedtime.service
rm ~/.config/systemd/user/bedtime{,-tick}.service ~/.config/systemd/user/bedtime.timer
rm ~/.local/bin/bedtime ~/.config/bedtime.conf
kpackagetool6 -t Plasma/Applet -r com.jvjacq.bedtime
```

## License

GPL-2.0
