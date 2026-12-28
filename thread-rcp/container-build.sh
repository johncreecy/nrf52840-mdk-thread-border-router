#!/usr/bin/env bash
# Runs inside the container. Builds the RCP and writes ot-rcp.hex and
# ot-rcp.uf2 into /out.
set -euo pipefail

cd /src/ot-nrf528xx

# The USB variant starts the program at 0x1000, just after the MBR, and ends
# it at 0xE0000. The plain build starts at 0x0 and would overwrite the MBR.
./script/build nrf52840 USB_trans -DOT_BOOTLOADER=USB

arm-none-eabi-size build/bin/ot-rcp
echo "sections that go into flash:"
arm-none-eabi-objdump -h build/bin/ot-rcp | grep -E '^ +[0-9]+ \.(text|data|isr_vector|ot_flash)' || true

arm-none-eabi-objcopy -O ihex build/bin/ot-rcp /out/ot-rcp.hex
python3 /src/uf2/utils/uf2conv.py -c -f 0xADA52840 -o /out/ot-rcp.uf2 /out/ot-rcp.hex
ls -l /out
