OUTPUT_FORMAT(elf64-x86-64)
ENTRY(_start)

SECTIONS
{
    .startup 0x8000 :
    {
        KEEP(*(.startup))
        . = ALIGN(16);
    }

    __kernel_displacement = 0x200000 - .;
    . = 0x200000;

    .text ALIGN(16) : AT(ADDR(.text) - __kernel_displacement)
    {
        __kernel_start = .;
        KEEP(*(.text))
        *(.stub .text.* .gnu.linkonce.t.*)
    }
    __kernel_lma_start = __kernel_start - __kernel_displacement;

    .rodata ALIGN(16) : AT(ADDR(.rodata) - __kernel_displacement)
    {
        *(.rodata .rodata.* .gnu.linkonce.r.*)
        *(.rodata1)
    }

    .data ALIGN(16) : AT(ADDR(.data) - __kernel_displacement)
    {
        *(.data .data.* .gnu.linkonce.d.*)
        *(.data1)
        . = ALIGN(16);
        __kernel_end = .;
    }
    __kernel_size = __kernel_end - __kernel_start;
    __kernel_lma_end = __kernel_lma_start + __kernel_size;

    .bss ALIGN(16) : AT(ADDR(.bss) - __kernel_displacement)
    {
        __bss_start = .;
        *(COMMON)
        *(.bss .bss.* .gnu.linkonce.b.*)
        . = ALIGN(16);
        __bss_end = .;
    }
    __bss_size = __bss_end - __bss_start;

    __stack_top = 0x400000;

    . = 0;
}
