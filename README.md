# Temperature for Omarchy

A small Omarchy bar widget that shows your laptop's CPU temperature.

## Features

- **CPU temperature in the bar.** It follows the hottest point of the processor, not an average of the cores.
- **SSD on hover.** The tooltip shows both: `CPU: 53 °C · SSD: 40 °C`.
- **Turns red when hot.** At 90 °C for the CPU or 75 °C for the SSD.
- **Light.** It reads the kernel's sensors directly: every 3 seconds for the CPU, every 30 for the SSD. No root, no network, no background service.
- **Follows your theme and language.** English and Brazilian Portuguese are included.

## Requirements

- A recent Omarchy (one with the Quickshell-based shell and `omarchy plugin` commands).
- An Intel CPU. The widget reads the `x86_pkg_temp` sensor.
- An NVMe SSD for the SSD reading. Without one, the tooltip shows only the CPU.

## Install

```bash
omarchy plugin add https://github.com/gusmezomo/omarchy-temperature --enable
```

> Plugins run unsandboxed inside the Omarchy shell. As with any plugin, read the code before you install it.

To move it on the bar:

```bash
omarchy bar move gusmezomo.temperature --section left
```

## Configure

To change when it turns red, edit these values in `BarWidget.qml` and run `omarchy restart shell`:

| property   | default | meaning                      |
|------------|---------|------------------------------|
| `hotAt`    | `90`    | CPU temperature limit, in °C |
| `ssdHotAt` | `75`    | SSD temperature limit, in °C |

## Update

```bash
omarchy plugin update gusmezomo.temperature
omarchy restart shell
```

## Uninstall

```bash
omarchy plugin remove gusmezomo.temperature
```

## License

[MIT](LICENSE)
