extern void shell_main(void);
typedef unsigned char uint8_t;
typedef unsigned short uint16_t;

static void outb(uint16_t port, uint8_t value) {
    __asm__ volatile ("outb %0, %1"
        : : "a"(value), "Nd"(port));
}

static uint8_t inb(uint16_t port) {
    uint8_t value;
    __asm__ volatile ("inb %1, %0"
        : "=a"(value) : "Nd"(port));
    return value;
}

static void print(const char *text) {
    while (*text) {
        while (!(inb(0x3FD) & 0x20)) {}
        outb(0x3F8, *text++);
    }
}

__attribute__((section(".text.entry"), noreturn))
void kernel_main(void) {
    print("\r\n");
    print("============================\r\n");
    print("       RoshanOS v0.0.4      \r\n");
    print("============================\r\n");
    print("[OK] Native C kernel running\r\n");
    print("[OK] Serial output working\r\n");
    print("Welcome to RoshanOS!\r\n");

    shell_main();

    for (;;) {
        __asm__ volatile ("cli; hlt");
    }
}
