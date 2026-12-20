BITS 16
ORG 0x7C00

start:
    cli
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00
    sti
    cld

    mov si, message

print:
    lodsb
    test al, al
    jz halt

    mov ah, 0x0E
    mov bx, 0x0007
    int 0x10
    jmp print

halt:
    cli
    hlt
    jmp halt

message:
    db "RoshanOS Bootloader v0.0.1", 13, 10
    db "Boot successful!", 13, 10, 0

times 510-($-$$) db 0
dw 0xAA55
