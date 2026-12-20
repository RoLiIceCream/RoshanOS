BITS 16
ORG 0x8000

start:
    cli
    cld
    xor ax, ax
    mov ds, ax
    mov es, ax

    ; Enable A20
    in al, 0x92
    or al, 2
    and al, 0xFE
    out 0x92, al

    ; Load descriptor table
    lgdt [gdt_pointer]

    ; Enable protected mode
    mov eax, cr0
    or eax, 1
    mov cr0, eax

    jmp 0x08:protected_mode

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
    mov dword [0x3000], 0x0083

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
    mov rax, 0x9000
    call rax

halt:
    cli
    hlt
    jmp halt

message:
    db 13, 10
    db "RoshanOS v0.0.3", 13, 10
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
gdt_end:

gdt_pointer:
    dw gdt_end - gdt - 1
    dd gdt

times 4096-($-$$) db 0
