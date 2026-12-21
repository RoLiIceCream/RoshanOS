ENTRY(kernel_main)

SECTIONS {
    . = 0x100000;

    .text : {
        KEEP(*(.text.entry))
        *(.text*)
    }

    .rodata : { *(.rodata*) }
    .data : { *(.data*) }
    .bss : { *(.bss*) *(COMMON) }

    /DISCARD/ : {
        *(.eh_frame*)
        *(.note*)
        *(.comment*)
    }
}
