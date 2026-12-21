BITS 16
ORG 0x8000

start:
    cli
    cld
    xor ax, ax
    mov ds, ax
    mov es, ax

    mov [boot_drive], dl

    ; Enable A20
    in al, 0x92
    or al, 2
    and al, 0xFE
    out 0x92, al

    ; Load kernel from disk
    call load_kernel

    ; Load descriptor table
    lgdt [gdt_pointer]

    ; Enable protected mode
    mov eax, cr0
    or eax, 1
    mov cr0, eax

    jmp 0x08:protected_mode

load_kernel:
    mov dword [destination], 0x100000
    mov word [chunks], 32

read_chunk:
    mov word [disk_packet + 2], 64
    mov si, disk_packet
    mov dl, [boot_drive]
    mov ah, 0x42
    sti
    int 0x13
    cli
    jc disk_error

    cld
    lgdt [gdt_pointer]

    mov eax, cr0
    or eax, 1
    mov cr0, eax
    jmp 0x08:copy_chunk

BITS 32
copy_chunk:
    mov ax, 0x10
    mov ds, ax
    mov es, ax

    mov esi, 0x10000
    mov edi, [destination]
    mov ecx, 8192
    rep movsd
    mov [destination], edi

    jmp 0x20:return_protected16

BITS 16
return_protected16:
    mov ax, 0x28
    mov ds, ax
    mov es, ax

    mov eax, cr0
    and eax, 0xFFFFFFFE
    mov cr0, eax
    jmp 0x0000:return_real

return_real:
    xor ax, ax
    mov ds, ax
    mov es, ax

    add dword [disk_packet + 8], 64
    dec word [chunks]
    jnz read_chunk
    ret

disk_error:
    mov si, disk_error_msg

error_print:
    lodsb
    test al, al
    jz error_halt
    mov ah, 0x0E
    mov bx, 7
    int 0x10
    jmp error_print

error_halt:
    cli
    hlt
    jmp error_halt

align 4
disk_packet:
    db 0x10, 0
    dw 64
    dw 0
    dw 0x1000
    dq 9

boot_drive: db 0
chunks: dw 0
destination: dd 0
disk_error_msg: db "Kernel disk read failed!", 0

BITS 32

protected_mode:
    mov ax, 0x10
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov fs, ax
    mov gs, ax
    mov esp, 0x70000

    ; Clear three page tables
    mov edi, 0x1000
    xor eax, eax
    mov ecx, 3072
    rep stosd

    ; Create identity mapping
    mov dword [0x1000], 0x2003
    mov dword [0x2000], 0x3003
    mov edi, 0x3000
    mov eax, 0x0083
    mov ecx, 8

map_memory:
    mov [edi], eax
    add eax, 0x200000
    add edi, 8
    loop map_memory

    ; Enable PAE
    mov eax, cr4
    or eax, 1 << 5
    mov cr4, eax

    ; Load page table address
    mov eax, 0x1000
    mov cr3, eax

    ; Enable long mode
    mov ecx, 0xC0000080
    rdmsr
    or eax, 1 << 8
    wrmsr

    ; Enable paging
    mov eax, cr0
    or eax, 1 << 31
    mov cr0, eax

    jmp 0x18:long_mode

BITS 64

long_mode:
    mov ax, 0x10
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov rsp, 0x70000

    ; Initialize COM1 serial port
    mov dx, 0x3F9
    xor al, al
    out dx, al

    mov dx, 0x3FB
    mov al, 0x80
    out dx, al

    mov dx, 0x3F8
    mov al, 1
    out dx, al

    mov dx, 0x3F9
    xor al, al
    out dx, al

    mov dx, 0x3FB
    mov al, 3
    out dx, al

    mov dx, 0x3FA
    mov al, 0xC7
    out dx, al

    mov dx, 0x3FC
    mov al, 0x0B
    out dx, al

    mov rsi, message

print:
    lodsb
    test al, al
    jz launch_kernel
    mov bl, al

wait_serial:
    mov dx, 0x3FD
    in al, dx
    test al, 0x20
    jz wait_serial

    mov dx, 0x3F8
    mov al, bl
    out dx, al
    jmp print

launch_kernel:
    mov rax, 0x100000
    call rax

halt:
    cli
    hlt
    jmp halt

message:
    db 13, 10
    db "RoshanOS v0.0.4", 13, 10
    db "[OK] 1 MiB kernel region loaded", 13, 10
    db "[OK] 64-bit long mode active", 13, 10
    db "[OK] Paging enabled", 13, 10
    db "[OK] Serial driver online", 13, 10
    db 0

align 8
gdt:
    dq 0x0000000000000000
    dq 0x00CF9A000000FFFF
    dq 0x00CF92000000FFFF
    dq 0x00AF9A000000FFFF
    dq 0x00009A000000FFFF
    dq 0x000092000000FFFF
gdt_end:

gdt_pointer:
    dw gdt_end - gdt - 1
    dd gdt

times 4096-($-$$) db 0
