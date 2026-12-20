#!/bin/bash
set -e
cd "$(dirname "$0")"

exec qemu-system-x86_64 \
    -drive file=build/roshanos.img,format=raw,if=floppy \
    -boot a \
    -m 128M \
    -nographic \
    -no-reboot \
    -no-shutdown
