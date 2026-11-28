# Silakka54 ZMK Configuration

A ZMK firmware configuration for the **Silakka54** split ergonomic keyboard.

## Overview

The Silakka54 is a 54-key split keyboard using a native `silakka54` ZMK shield/keymap. The layout is modeled directly as 54 physical positions (no compatibility dead slots).

Both keyboard halves are BLE peripherals. A switchless USB-powered dongle is the
split central for both halves, runs the keymap, and provides USB/BLE host output
and ZMK Studio over USB. The dongle is required; neither half is a standalone
central. The existing matrix, 54-key transform, and nice!view screens are retained.

### Dongle hardware restriction

**`silakka54_dongle_nosd.uf2` is ONLY for nice!nano UF2 Bootloader 0.6.0
with no SoftDevice**, confirmed on dongle serial `9334726186A3C03E`.
Its application starts at `0x1000`, not standard nice!nano's `0x26000`.
Code occupies `0x1000..0xEC000`; settings remain at `0xEC000..0xF4000`.
**Never flash this image on an ordinary nice!nano with S140 installed.**
The dedicated `silakka54_dongle_nosd` shield/artifact names isolate this
hardware-specific layout while reusing the compatible `nice_nano` board drivers.
No generic dongle image or S140 dongle target is provided.

### Hardware

- **Controller**: nice!nano
- **Display**: nice!view
- **Layout**: Split ergonomic (54 keys)
- **Features**: Bluetooth, deep sleep, mouse emulation

## Layers

The keymap includes 7 active layers:

| Layer | Name | Description |
|-------|------|-------------|
| 0 | `base` | Base typing layer |
| 1 | `overflow` | Fn/media, USB/BLE output and Bluetooth controls + Studio unlock |
| 2 | `nav` | Navigation layer (arrows + Alt+Tab + Alt+F4) |
| 3 | `desktop-move` | Desktop-move layer (Ctrl+Alt arrows) |
| 4 | `onehand-mirror` | One-shot mirrored right-hand typing layer |
| 5 | `mouse` | Mouse buttons on `J / K / L`; on while the stick moves or `0` is held |
| 6 | `scroll` | Hold-on-`2`/`9` scroll layer with mirrored wheel controls |

## Features

### Hold-tap layer access

- `0`: tap for `0`, hold for the `mouse` layer.
- `2`: tap for `2` (still `Alt+F2` when `Alt` is held), hold for the `scroll` layer.
- `9`: tap for `9`, hold for the `scroll` layer.
- `[`: tap for `[`, hold for `LAlt`.
- `=`: tap for `=`, hold for the `nav` layer.
- `]`: tap for key, hold for `overflow` layer.
- `-`: tap for key, hold for `desktop-move` layer.
- `TD(1)` remains on `]`:
  - Tap `]`
  - Hold for `overflow`
  - Double-tap enables one-shot `onehand-mirror` for the next keypress, then returns to base

### Mirrored direction cluster

On both mirrored layers, the visible direction cluster is on `, . / '`:

- `, . / '` on `nav` -> Left / Right / Down / Up arrows
- `, . / '` on `desktop-move` -> Ctrl+Alt+Left / Right / Down / Up

### USB/BLE output and Bluetooth controls

Hold `]` to access `overflow`, then tap the appropriate key:
- `W` -> select USB host output.
- `E` -> select BLE host output.
- `R` -> select Bluetooth profile 1.
- `Tab` -> clear bonding for the currently selected Bluetooth profile.
- `[` -> select Bluetooth profile 0.
- `Space` -> select Bluetooth profile 3.
- `-` -> select Bluetooth profile 2.

Output selection is silent. Selecting USB does not turn Bluetooth off; Bluetooth remains enabled for the BLE split link.

### Mouse and scroll layers

While the mouse layer is active, `J / K / L` are Left / Middle / Right mouse button. Every other key is unchanged. The layer is active while `0` is held, or after the PSP joystick moves (see below). Cursor movement comes from the joystick only.

While holding `2` or `9`, the same mirrored physical clusters become scroll controls:

- Left hand:
  - `A / Z / X / C` -> Scroll Up / Down / Left / Right
  - `S / D / F` -> Left / Middle / Right mouse button
- Right hand:
  - `'` / `/` / `,` / `.` -> Scroll Up / Down / Left / Right
  - `J / K / L` -> Left / Middle / Right mouse button

Scroll uses ZMK mouse scroll bindings. It repeats while held at constant speed (`&msc` configured without a ramp).

### PSP joystick (experimental)

What it is: a PSP analog stick on the right half. X and Y connect to D20 and D21 (silkscreen 029 and 031). Its power comes from D4 (silkscreen 022), switched on only during each read.

How to use it:

- Move the stick to move the cursor.
- Moving the stick turns on the mouse layer: `J / K / L` are Left / Middle / Right click. It turns off 1 s after the stick stops, or when any other key is pressed. Holding `0` also turns it on.
- Hold `9` or `2` to scroll with the stick.

Status: experimental. Calibration values are placeholders (centre 2048, endpoints 0/4095) and still need to be measured; fine movements are still twitchy.

Pinout (back view of the right-half controller):

| Wire | Pad (silkscreen) | nRF52840 | Role |
|---|---|---|---|
| White | GND (right side, pin 3) | GND | Ground |
| Black | 022 / D4 (right side, pin 7) | P0.22 | Power enable, pulse-read |
| Purple | 029 / D20 (left side, pin 6) | P0.29, AIN5 | X axis |
| Gray | 031 / D21 (left side, pin 5) | P0.31, AIN7 | Y axis |

3D model (mounts the stick board on the right half):

- Source: [`docs/joystick/psp_adapter.scad`](docs/joystick/psp_adapter.scad)
- Print file: [`docs/joystick/psp_adapter.stl`](docs/joystick/psp_adapter.stl)
- Preview: ![PSP adapter preview](docs/joystick/previews.png)

### Screenshot behavior

- `TD(0)`: tap `PrintScreen`, double-tap `M2` (Shift+Alt+PrintScreen)

### Combos

- `H + J -> Left`
- `J + U -> Up`
- `J + K -> Right`
- `J + M -> Down`

### Alt shortcuts on base layer

- Hold `Alt` + tap `2` -> `Alt+F2`
- Hold `Alt` + tap `4` -> `Alt+F4`
- Hold `Alt` + tap `;` -> `Alt+Tab`

### Fn usage + Studio unlock

- `overflow` carries media, USB/BLE output selectors, Bluetooth profile/clear controls, and `studio_unlock`.

### Dongle bootloader touch

The dongle exposes a dedicated CDC ACM UART in addition to Studio's UART.
A **baud-rate change to 1200** on that dedicated interface schedules a warm
reboot into the UF2 bootloader, after setting ZMK's retained boot-mode request.
Studio traffic and other baud rates do not request a reset. Identify the dedicated
interface rather than assuming a fixed `/dev/ttyACM*` number. Repeating an unchanged
1200-baud setting does not retrigger the pinned CDC driver; change away first.
Physical reset remains available. Host tests cover callback/work logic, not USB
hardware enumeration or the physical bootloader.

### Bluetooth

- Profiles are selected on `overflow` (`BT_SEL 0..3`); hold `]` and tap `[`, `R`, `-`, or `Space` for profiles 0, 1, 2, or 3 respectively.
- `BT_CLR` on `overflow` clears bonding for the currently selected Bluetooth profile. Hold `]` and tap `Tab`.
- Bluetooth remains enabled for the BLE split link even when USB is selected as host output.

### Display / power

- nice!view support enabled on both halves (not on the dongle)
- Deep sleep enabled (`CONFIG_ZMK_SLEEP=y`)
- USB logging disabled on both halves; Studio USB transport is on the dongle

## Keymap Visualization

Generated layout docs are committed under `docs/generated/`.

- Regenerate YAML + SVG: `make keymap-docs`
- Canonical rendered keymap: [`docs/generated/silakka54.svg`](docs/generated/silakka54.svg)

![Generated Silakka54 keymap](docs/generated/silakka54.svg)

## Building

Firmware is built automatically via GitHub Actions. Push to the repository to trigger a build.

The workflow generates firmware for:
- `silakka54_left` with nice!view
- `silakka54_right` with nice!view
- `silakka54_dongle_nosd` (no-SoftDevice central, Studio USB)
- `settings_reset` (standard-layout halves only; **not the no-SD dongle**)

### Local Build (Docker)

Requirements:
- Docker
- GNU Make
- C11 compiler for `make test` (module host tests, also run by build/release CI)

Run:

```bash
make build
```

Outputs are written to `artifacts/`:
- `artifacts/silakka54_left.uf2`
- `artifacts/silakka54_right.uf2`
- `artifacts/silakka54_dongle_nosd.uf2`
- `artifacts/settings_reset.uf2` (standard-layout halves only)

GitHub Actions uses the same `make build` path. Every build configures pristine,
so removed snippets or changed split roles cannot survive in CMake caches.
Dependencies and compiler results remain cached; CI does not cache build trees.
Use `BUILD_DIR=build/scratch ARTIFACTS_DIR=artifacts/scratch` for isolated builds.

Tagged releases package these same four UF2 files in `firmware.zip`, alongside
`SHA256SUMS` containing the archive checksum. Check the dongle hardware restriction
before choosing any image; UF2 filenames are warnings, not a flashing interlock.

## Installation

1. Download the matching firmware artifacts and verify the dongle's loader/layout.
2. Put each controller into bootloader mode using its physical reset control.
3. Install `silakka54_left.uf2` and `silakka54_right.uf2` on the matching halves,
   and `silakka54_dongle_nosd.uf2` only on the confirmed no-SoftDevice dongle.
4. Power the dongle and both halves. Pair the host with the dongle for BLE output,
   or select USB output. Studio connects to the dongle, not the left half.

When migrating from left-central firmware, clear old split bonds on both halves
with `settings_reset.uf2`, then reinstall their normal firmware and restart all
three controllers. This reset image starts at `0x26000` and must **not** be used
on the no-SD dongle; no dongle settings-reset image is supplied. A previously
bonded dongle needs a compatible no-SD settings-clear procedure before reuse.
Host BLE pairings may also need removal/re-pairing after changing central.
To roll back, restore both halves from the same pre-dongle release (left central);
do not mix central/peripheral generations. No bootloader/reset thumb bindings
are present: mouse-layer thumbs retain Enter/Space.

## File Structure

```
├── .github/
│   └── workflows/
│       └── build.yml       # GitHub Actions workflow
├── config/
│   ├── silakka54.conf      # ZMK configuration options
│   ├── silakka54.keymap    # Keymap definition
│   ├── macros.dtsi         # Macro definitions
│   ├── boards/shields/silakka54/ # Native Silakka54 shield definition
│   └── west.yml            # West manifest
├── build.yaml              # Build matrix configuration
└── README.md
```

## Resources

- [ZMK Documentation](https://zmk.dev/docs)
- [ZMK Keycodes](https://zmk.dev/docs/keymaps/behaviors)
- [nice!nano Documentation](https://nicekeyboards.com/docs/nice-nano/)
- [nice!view Documentation](https://nicekeyboards.com/docs/nice-view/)

## License

This configuration is provided as-is for personal use with the Silakka54 keyboard.