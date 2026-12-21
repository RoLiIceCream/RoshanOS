#include "../include/cpu.h"

static void cpuid(u32 leaf, u32 subleaf,
                  u32 *a, u32 *b,
                  u32 *c, u32 *d) {
    __asm__ volatile ("cpuid"
        : "=a"(*a), "=b"(*b),
          "=c"(*c), "=d"(*d)
        : "a"(leaf), "c"(subleaf));
}

static void store32(char *dest, u32 value) {
    for (int i = 0; i < 4; i++)
        dest[i] = (char)(value >> (i * 8));
}

void cpu_detect(cpu_info_t *info) {
    u32 a, b, c, d;

    for (unsigned int i = 0; i < sizeof(*info); i++)
        ((unsigned char *)info)[i] = 0;

    cpuid(0, 0, &a, &b, &c, &d);
    u32 max_basic = a;

    store32(info->vendor, b);
    store32(info->vendor + 4, d);
    store32(info->vendor + 8, c);

    if (max_basic >= 1) {
        cpuid(1, 0, &a, &b, &c, &d);

        u32 family = (a >> 8) & 15;
        u32 model = (a >> 4) & 15;

        info->stepping = a & 15;
        info->family = family;
        info->model = model;

        if (family == 15)
            info->family += (a >> 20) & 255;

        if (family == 6 || family == 15)
            info->model += ((a >> 16) & 15) << 4;

        info->sse = (d >> 25) & 1;
        info->sse2 = (d >> 26) & 1;
        info->sse3 = c & 1;
        info->aes = (c >> 25) & 1;
        info->avx = (c >> 28) & 1;
        info->hypervisor = (c >> 31) & 1;
    }

    if (max_basic >= 7) {
        cpuid(7, 0, &a, &b, &c, &d);
        info->avx2 = (b >> 5) & 1;
    }

    cpuid(0x80000000, 0, &a, &b, &c, &d);
    u32 max_extended = a;

    if (max_extended >= 0x80000001) {
        cpuid(0x80000001, 0, &a, &b, &c, &d);
        info->long_mode = (d >> 29) & 1;
    }

    if (max_extended >= 0x80000004) {
        for (u32 i = 0; i < 3; i++) {
            cpuid(0x80000002 + i, 0,
                  &a, &b, &c, &d);

            char *p = info->brand + i * 16;
            store32(p, a);
            store32(p + 4, b);
            store32(p + 8, c);
            store32(p + 12, d);
        }
    }
}
