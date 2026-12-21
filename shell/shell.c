#include "../include/cpu.h"
typedef unsigned char u8;
typedef unsigned short u16;

static void outb(u16 port, u8 value) {
    __asm__ volatile ("outb %0, %1"
        : : "a"(value), "Nd"(port));
}

static u8 inb(u16 port) {
    u8 value;
    __asm__ volatile ("inb %1, %0"
        : "=a"(value) : "Nd"(port));
    return value;
}

static void putchar(char c) {
    while (!(inb(0x3FD) & 0x20)) {}
    outb(0x3F8, c);
}

static char getchar(void) {
    while (!(inb(0x3FD) & 1)) {}
    return inb(0x3F8);
}

static void print(const char *s) {
    while (*s) putchar(*s++);
}

static int equals(const char *a, const char *b) {
    while (*a && *a == *b) {
        a++;
        b++;
    }
    return *a == *b;
}

static int starts_with(const char *s, const char *p) {
    while (*p) {
        if (*s++ != *p++) return 0;
    }
    return 1;
}


static void print_uint(u32 value) {
    char digits[11];
    unsigned int i = 0;

    do {
        digits[i++] = '0' + value % 10;
        value /= 10;
    } while (value);

    while (i)
        putchar(digits[--i]);
}

static void print_feature(const char *name, int supported) {
    print(name);
    print(supported ? "Supported\r\n" : "Not supported\r\n");
}

static void show_cpu(void) {
    cpu_info_t cpu;
    cpu_detect(&cpu);

    print("\r\n=== CPU INFORMATION ===\r\n");
    print("Vendor:    ");
    print(cpu.vendor);
    print("\r\nBrand:     ");
    print(cpu.brand[0] ? cpu.brand : "Unavailable");

    print("\r\nFamily:    ");
    print_uint(cpu.family);
    print("\r\nModel:     ");
    print_uint(cpu.model);
    print("\r\nStepping:  ");
    print_uint(cpu.stepping);
    print("\r\n\r\n");

    print_feature("Long mode: ", cpu.long_mode);
    print_feature("SSE:       ", cpu.sse);
    print_feature("SSE2:      ", cpu.sse2);
    print_feature("SSE3:      ", cpu.sse3);
    print_feature("AVX:       ", cpu.avx);
    print_feature("AVX2:      ", cpu.avx2);
    print_feature("AES:       ", cpu.aes);

    print("Hypervisor: ");
    print(cpu.hypervisor ? "Detected\r\n" : "Not reported\r\n");

    print("=======================\r\n\r\n");
}

static void execute(char *cmd) {
    if (equals(cmd, "help")) {
        print("Available commands:\r\n");
        print("  help     List commands\r\n");
        print("  version  OS version\r\n");
        print("  clear    Clear terminal\r\n");
        print("  echo     Print text\r\n");
        print("  sysinfo  System information\r\n");
        print("  cpuinfo  Processor information\r\n");
        print("  about    About RoshanOS\r\n");
    } else if (equals(cmd, "version")) {
        print("RoshanOS v0.0.5\r\n");
    } else if (equals(cmd, "clear")) {
        print("\033[2J\033[H");
    } else if (starts_with(cmd, "echo ")) {
        print(cmd + 5);
        print("\r\n");
    } else if (equals(cmd, "cpuinfo")) {
        show_cpu();
    } else if (equals(cmd, "sysinfo")) {
        print("OS: RoshanOS\r\n");
        print("Architecture: x86_64\r\n");
        print("Kernel: Roshan Kernel\r\n");
        print("Shell: Roshan Shell\r\n");
        show_cpu();
    } else if (equals(cmd, "about")) {
        print("RoshanOS - Built from scratch\r\n");
        print("Developer: RoLiIceCream\r\n");
    } else if (*cmd) {
        print("Unknown command: ");
        print(cmd);
        print("\r\n");
    }
}

void shell_main(void) {
    char buffer[128];

    print("[OK] Roshan Shell initialized\r\n");
    print("Type help to get started.\r\n\r\n");

    for (;;) {
        unsigned int length = 0;

        print("\033[36mroshan@RoshanOS $ \033[0m");

        for (;;) {
            char c = getchar();

            if (c == '\r' || c == '\n') {
                print("\r\n");
                break;
            }

            if (c == 8 || c == 127) {
                if (length > 0) {
                    length--;
                    print("\b \b");
                }
            } else if (c >= 32 && c <= 126) {
                if (length < sizeof(buffer) - 1) {
                    buffer[length++] = c;
                    putchar(c);
                }
            }
        }

        buffer[length] = 0;
        execute(buffer);
    }
}
