# nbfc-xfce-tray

A tiny fan-control front-end for [nbfc-linux](https://github.com/nbfc-linux/nbfc-linux),
designed for an XFCE panel but usable from any launcher or the command line.

It shows your **CPU/GPU temps and current fan speed** right in the panel, lets
you **left-click to cycle** through boost levels, and gives a **right-click menu**
to jump straight to a level or back to automatic.

```
💻46°  🎮44°  🌀31%      <- auto (silent idle)
💻72°  🎮61°  💨65%      <- boosted
💻86°  🎮70°  🔥100%     <- max
```

## Why

nbfc-linux gives you a great `nbfc` CLI, but no desktop integration. This wraps
it in a single script (`nbfc-fan`) plus a `.desktop` launcher so you can drive
fans from the panel without dropping to a terminal — including a **live readout**
and a **graduated boost** (not just off/on-100%), which is handy on laptops whose
automatic curve stays conservative/quiet until it suddenly jumps to a jet engine.

## Requirements

- [nbfc-linux](https://github.com/nbfc-linux/nbfc-linux) installed and working
  (`nbfc status` shows your fans, `nbfc_service` running with a selected config).
- `lm_sensors` for CPU temperature (`sensors`). GPU temp is shown only if
  `nvidia-smi` is present (optional).
- XFCE with the **Generic Monitor** (`xfce4-genmon-plugin`) panel plugin, if you
  want the panel widget. The CLI and launcher work without it.
- `notify-send` (optional) for the mode-change notifications.

## Install

```sh
git clone https://github.com/rferrari/nbfc-xfce-tray
cd nbfc-xfce-tray
./install.sh
```

The installer copies `nbfc-fan` to `~/.local/bin` and the launcher to
`~/.local/share/applications`, then prints the two manual steps:

1. **Passwordless sudo** — a panel click has nowhere to type a password, so the
   tool needs `nbfc` (and a `nbfc_service` restart) allowed without one. A
   sample scoped drop-in is in [`etc/sudoers.d/nbfc-fan`](etc/sudoers.d/nbfc-fan);
   the installer shows the exact command to install it for your user.
2. **Add the panel widget** — add a *Generic Monitor*, set its command to
   `~/.local/bin/nbfc-fan genmon` and period to ~5s.

## Usage

```
nbfc-fan genmon    # print the panel line (temps + fan% + mode); click cycles
nbfc-fan cycle     # advance: auto -> 50 -> 65 -> 75 -> 90 -> max -> auto
nbfc-fan set 65    # force both fans to 65% (100 = max)
nbfc-fan auto      # return to automatic control (clean spin-down to idle)
nbfc-fan status    # current mode + per-fan speeds
```

- **Left-click** the panel widget → `cycle`.
- **Right-click** the "Fan Control" launcher (desktop or app menu) → jump to a
  specific level or back to Auto.

## Configuration

Override the boost steps in `~/.config/nbfc-fan.conf`:

```sh
LEVELS="40 55 70 85"   # the steps 'cycle' walks through (before max)
```

## Notes & gotchas

- **Returning to auto restarts `nbfc_service` on purpose.** `nbfc set -a`
  re-enables automatic control but can leave a fan lingering at its previous
  high speed; a service restart forces a clean recompute down to the real idle
  floor. That's why `auto` needs the `systemctl restart nbfc_service` sudo rule.
- The tool applies a set speed to **all** fans your config exposes (fan 0, 1, …).
- Temperatures are cosmetic (panel readout only); fan control goes entirely
  through `nbfc`.

## License

MIT — see [LICENSE](LICENSE).

This project only *drives* nbfc-linux; it bundles none of its code. Fan curves
and the actual EC control belong to nbfc-linux and your model's config.
