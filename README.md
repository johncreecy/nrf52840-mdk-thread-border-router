# nrf52840-mdk-thread-border-router

Docker containers to build Thread radio firmware for the Makerdiary nRF52840 MDK USB Dongle, and to run an OpenThread border router with it. The only tool you need is Docker.

This is a personal project that I work on occasionally. Updates, fixes and replies may be slow or may not happen.

Tested on one dongle and one setup. Not a long-term test.

## Build

```
thread-rcp/build.sh
```

This makes `thread-rcp/out/ot-rcp.uf2`.

## Flash

This replaces the firmware on the dongle.

1. Plug the dongle in while holding its button. A drive appears.
2. Before anything else, copy `CURRENT.UF2` from that drive somewhere safe. It is the factory firmware, and copying it back undoes this.
3. Copy `thread-rcp/out/ot-rcp.uf2` onto the drive. The dongle restarts.

On Linux it should now show up as `/dev/ttyACM0`.

The dongle I tested has a Bluetooth stack in flash from the factory. This firmware overwrites part of it, and the bootloader accepted that.

## Use it

See [thread-rcp/otbr](thread-rcp/otbr/README.md) for running it with an OpenThread border router.

## Notes

- Nothing prebuilt for this board turned up, so this builds it.
- Guides for Nordic's own dongle use a different bootloader and don't work here.
- Versions are pinned in `thread-rcp/Dockerfile`.
- Never commit Thread network keys or anything about your own network.

## License

Apache License 2.0, see [LICENSE](LICENSE). The build downloads OpenThread, Nordic's nRF5 code and Microsoft's UF2 tools, which keep their own licenses.

This project is not affiliated with Makerdiary, Nordic Semiconductor or OpenThread.

## How it is built

AI tooling is used heavily in the development of this project. The maintainer still drives the design, reviews and refines every set of changes, and validates them on real hardware that the maintainer uses.
