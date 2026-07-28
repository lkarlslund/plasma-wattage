# Laptop Wattage for Plasma 6

A compact Plasma 6 panel widget that reads the Linux battery power-supply
interface and displays live power flow in watts.

![Laptop Wattage in a Plasma panel](screenshots/laptop-wattage-panel.png)

## Features

- Live wattage in a compact, panel-friendly display
- Clear charging (`+`) and discharging (`−`) direction
- Color-coded charging and discharging status
- Combined reading across all batteries or selection of a specific battery
- Configurable refresh interval, precision, icon, and direction sign
- Automatic fallback from `power_now` to current × voltage

The reading is battery power flow. While connected to AC it is not necessarily
the laptop's total wall-socket draw.

## Requirements

- KDE Plasma 6
- Linux with battery telemetry under `/sys/class/power_supply`

## Install

Download `plasma-wattage-1.2.0.plasmoid` from the
[latest release](https://github.com/lkarlslund/plasma-wattage/releases/latest),
then open it with Plasma or install it from a terminal:

```sh
kpackagetool6 --type Plasma/Applet --install plasma-wattage-1.2.0.plasmoid
```

Then open Plasma's widget picker, search for **Laptop Wattage**, and drag it
onto a panel.

## Development

Install or update a source checkout with:

```sh
kpackagetool6 --type Plasma/Applet --install .
kpackagetool6 --type Plasma/Applet --upgrade .
```

The widget contains only QML and a small POSIX shell reader; no compilation is
required.

## License

[MIT](LICENSE) © 2026 Lars Karlslund
