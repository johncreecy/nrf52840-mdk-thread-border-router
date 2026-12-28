# nrf52840-mdk-dongle-firmware

Build recipes for firmware for the Makerdiary nRF52840 MDK USB Dongle (and boards sold under other names that copy it). Each firmware lives in its own folder with its own Dockerfile, so nothing needs to be installed on the computer except Docker.

**Status: work in progress. The Thread RCP builds, flashes to the dongle, and answers a Spinel protocol-version request. It has not yet been used with a border router.**

## The board

- Nordic nRF52840 chip: Arm Cortex-M4F, 1 MB flash, 256 KB RAM, a 2.4 GHz radio (Bluetooth LE, Thread, Zigbee and other 802.15.4 uses, depending on firmware), a small chip antenna.
- USB plug built into the board, an RGB LED, a user button, and pins around the edge.
- Ships with a UF2 bootloader: hold the button while plugging it in and a drive appears, then copy a `.uf2` file onto it. Sources disagree on the drive's name, so look at what your computer shows.

A board like this does whatever its firmware says, so it needs a firmware before it is useful for any one job.

## Firmware

| Folder | Role | State |
|---|---|---|
| `thread-rcp/` | OpenThread radio co-processor (RCP) for a Thread border router (OTBR) | builds, flashes, answers Spinel |

## Build

Docker is the only tool needed.

```
thread-rcp/build.sh
```

The results are `thread-rcp/out/ot-rcp.hex` and `thread-rcp/out/ot-rcp.uf2`. The build uses OpenThread's `ot-nrf528xx` with `USB_trans` and `-DOT_BOOTLOADER=USB`, which places the program at `0x1000` (after the MBR) and ends it at `0xE0000`, then converts the result to UF2 with family ID `0xADA52840`. A build that starts at `0x0` would overwrite the first sector, so it must not be used with a UF2 bootloader.

## Flash

Flashing replaces whatever firmware is on the dongle.

1. Unplug the dongle. Plug it in while holding its button, so the bootloader drive appears.
2. Copy `thread-rcp/out/ot-rcp.uf2` onto that drive. The drive disappears and the dongle restarts.
3. On the Linux host, the dongle should now show up as a serial port (`/dev/ttyACM0`).

Tested on one dongle: UF2 Bootloader 0.7.1, board ID `nRF52840-MDK-USB-DONGLE`, with a SoftDevice (S132 5.1.0) in flash from the factory. The image overwrites the start of that SoftDevice, the bootloader accepted it, and the dongle restarted as a USB serial port. A Spinel `PROP_PROTOCOL_VERSION` request over that port got the reply 4.3.

Before flashing, copy `CURRENT.UF2` from the bootloader drive somewhere safe. It is a copy of the factory flash. To go back, copy it onto the drive again.

Not yet confirmed: that the radio and its clocks work well under a real border router.

## What is known so far

- No prebuilt Thread RCP image for this board was found.
- The generic nRF52840 dongle guides assume Nordic's own dongle and its `nrfutil` bootloader. This board has a different bootloader, so those steps do not carry over.
- Zephyr lists the board as `nrf52840_mdk_usb_dongle`, but its OpenThread co-processor sample only shows examples for the nRF52840 DK.
- `ot-nrf528xx` (OpenThread's bare-metal nRF port) says new projects should use the nRF Connect SDK, and does not describe UF2 or the flash layout.

## Sources

- [Makerdiary wiki for the dongle](https://wiki.makerdiary.com/nrf52840-mdk-usb-dongle/)
- [Zephyr board page](https://docs.zephyrproject.org/latest/boards/makerdiary/nrf52840_mdk_usb_dongle/doc/index.html)
- [Zephyr OpenThread co-processor sample](https://docs.zephyrproject.org/latest/samples/net/openthread/coprocessor/README.html)
- [OpenThread nRF528xx port](https://github.com/openthread/ot-nrf528xx)
- [Oniro change that builds a Zephyr RCP for this board](https://gitlab.eclipse.org/eclipse/oniro-core/meta-zephyr/-/merge_requests/24)
- [TinyGo board page (bootloader entry)](https://tinygo.org/docs/reference/microcontrollers/boards/nrf52840-mdk-usb-dongle/)

## Rules for this repository

- Never commit Thread network credentials, network keys, or anything about a particular house or network.
- Commit recipes, not built firmware.

## How it is built

AI tooling is used heavily in the development of this project. The maintainer still drives the design, reviews and refines every set of changes, and validates them on real hardware that the maintainer uses.
