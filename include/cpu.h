#ifndef ROSHAN_CPU_H
#define ROSHAN_CPU_H

typedef unsigned int u32;

typedef struct {
    char vendor[13];
    char brand[49];
    u32 family;
    u32 model;
    u32 stepping;
    int long_mode;
    int sse;
    int sse2;
    int sse3;
    int avx;
    int avx2;
    int aes;
    int hypervisor;
} cpu_info_t;

void cpu_detect(cpu_info_t *info);

#endif
