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

static void execute(char *cmd) {
    if (equals(cmd, "help")) {
        print("Available commands:\r\n");
        print("  help     List commands\r\n");
        print("  version  OS version\r\n");
        print("  clear    Clear terminal\r\n");
        print("  echo     Print text\r\n");
        print("  sysinfo  System information\r\n");
        print("  about    About RoshanOS\r\n");
    } else if (equals(cmd, "version")) {
        print("RoshanOS v0.0.3\r\n");
    } else if (equals(cmd, "clear")) {
        print("\033[2J\033[H");
    } else if (starts_with(cmd, "echo ")) {
        print(cmd + 5);
        print("\r\n");
    } else if (equals(cmd, "sysinfo")) {
        print("OS: RoshanOS\r\n");
        print("Architecture: x86_64\r\n");
        print("Kernel: Roshan Kernel\r\n");
        print("Shell: Roshan Shell\r\n");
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
