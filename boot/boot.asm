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

    mov [boot_drive], dl

    mov si, loading
    call print

    ; Check extended disk support
    mov ah, 0x41
    mov bx, 0x55AA
    mov dl, [boot_drive]
    int 0x13
    jc disk_error

    cmp bx, 0xAA55
    jne disk_error

    test cx, 1
    jz disk_error

    ; Load stage 2 using LBA
    mov si, disk_packet
    mov ah, 0x42
    mov dl, [boot_drive]
    int 0x13
    jc disk_error

    mov dl, [boot_drive]
    jmp 0x0000:0x8000

disk_error:
    mov si, error
    call print

halt:
    cli
    hlt
    jmp halt

print:
    lodsb
    test al, al
    jz done
    mov ah, 0x0E
    mov bx, 0x0007
    int 0x10
    jmp print

done:
    ret

align 4
disk_packet:
    db 0x10
    db 0
    dw 8
    dw 0x8000
    dw 0x0000
    dq 1

boot_drive: db 0

loading:
    db "RoshanOS: LBA bootloader", 13, 10, 0

error:
    db "RoshanOS: Disk error!", 13, 10, 0

times 510-($-$$) db 0
dw 0xAA55
