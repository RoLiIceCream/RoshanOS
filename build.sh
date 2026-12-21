#!/bin/bash
set -e
cd "$(dirname "$0")"

mkdir -p build

FLAGS="-m64 -ffreestanding -fno-pie -fno-stack-protector -mno-red-zone -mgeneral-regs-only -fno-asynchronous-unwind-tables -O2"

echo "[1/5] Compiling bootloader"
nasm -f bin boot/boot.asm -o build/boot.bin
nasm -f bin boot/stage2.asm -o build/stage2.bin

echo "[2/5] Compiling kernel"
gcc $FLAGS -c kernel/kernel.c -o build/kernel.o

echo "[3/5] Compiling shell"
gcc $FLAGS -c shell/shell.c -o build/shell.o

echo "[CPU] Compiling CPU driver"
gcc $FLAGS -c drivers/cpu.c -o build/cpu.o

echo "[4/5] Linking RoshanOS"
ld -m elf_x86_64 -T kernel/linker.ld \
    -o build/kernel.elf \
    build/kernel.o build/shell.o build/cpu.o

objcopy -O binary build/kernel.elf build/kernel.bin

SIZE=$(stat -c%s build/kernel.bin)

if [ "$SIZE" -gt 1048576 ]; then
    echo "[ERROR] Kernel exceeds 1 MiB limit"
    exit 1
fi

test "$(stat -c%s build/boot.bin)" -eq 512
test "$(stat -c%s build/stage2.bin)" -eq 4096

echo "[5/5] Creating disk image"

cat build/boot.bin build/stage2.bin \
    build/kernel.bin > build/roshanos.img

truncate -s 16777216 build/roshanos.img

echo "[OK] Build successful"
echo "Kernel size: $SIZE / 1048576 bytes"
