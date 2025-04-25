.intel_syntax noprefix

.extern __kernel_lma_start, __kernel_start, __kernel_size
.extern __bss_start, __bss_size
.extern __stack_top
.extern kmain

.set MEMORY_MAP, 0x6000

.section .startup, "ax", @progbits
.code16
    cli

    // enable a20 gate
    call a20_check
    test ax, ax
    jnz 1f

    mov ax, 0x2401
    int 0x15
    jc 0f
    test ax, 0
    jnz 1f
0:
    mov si, offset a20_failmsg
    jmp panic16
1:

    // memory detection
    xor bp, bp
    xor ebx, ebx
    mov es, bx
    mov di, MEMORY_MAP + 8
0:
    mov dword ptr es:[di + 20], 1
    mov edx, 0x534d4150
    mov ecx, 24
    mov eax, 0xe820
    int 0x15
    mov si, offset a20_failmsg
    jc panic16
    cmp eax, 0x534d4150
    jne panic16
1:
    jcxz 3f
    cmp cl, 20
    jbe 2f
    test byte ptr es:[di + 20], 1
    jz 3f
2:
    mov ecx, es:[di + 8]
    or ecx, es:[di + 12]
    jz 3f
    inc bp
    add di, 24
3:
    test ebx, ebx
    jnz 0b
    mov [MEMORY_MAP], bp
    clc

    lgdt [gdtr]
    mov eax, cr0
    or eax, 0x00000001
    and eax, 0x7fffffff
    mov cr0, eax
    jmp .+2
    jmp 0x18:pm_start

a20_check:
    push ds
    push es
    push si
    push di
    xor ax, ax
    mov es, ax
    not ax
    mov ds, ax
    mov di, 0x0500
    mov si, 0x0510

    mov dh, es:[di]
    mov dl, ds:[si]
    mov byte ptr es:[di], 0x00
    mov byte ptr ds:[si], 0xff
    cmp byte ptr es:[di], 0xff

    mov es:[di], dh
    mov ds:[si], dl
    mov ax, 0
    je 0f
    mov ax, 1
0:
    pop di
    pop si
    pop es
    pop ds
    ret

panic16:
    cld
0:
    lodsb
    test al, al
    jz 1f
    mov bx, 0x07
    mov ah, 0x0e
    int 0x10
    jmp 0b
1:
    hlt
    jmp 1b

.code32
pm_start:
    mov eax, 0x20
    mov ds, eax
    mov es, eax
    mov fs, eax
    mov gs, eax
    mov ss, eax
    mov esp, 0x7c00
    cld

    // clear screen
    mov edi, 0xb8000
    mov ecx, 1000
    mov eax, 0x07000700
    repne stosd

    // check if cpuid is supported
    pushfd
    pop eax
    mov ecx, eax
    xor eax, 1 << 21
    push eax
    popfd
    pushfd
    pop eax
    push ecx
    popfd
    xor eax, ecx
    jz panic32

    // check if long mode is supported
    mov eax, 0x80000000
    cpuid
    cmp eax, 0x80000001
    jb panic32
    mov eax, 0x80000001
    cpuid
    test edx, 1 << 29
    jz panic32

    // set up lower 8MB identity paging at 0x1000
    mov ebx, 0x1000
    mov edi, ebx
    mov ecx, 0x4000
    xor eax, eax
    rep stosd

    mov dword ptr [ebx], 0x2003
    add ebx, 0x1000
    mov dword ptr [ebx], 0x3003
    add ebx, 0x1000
    mov dword ptr [ebx], 0x83
    add ebx, 8
    mov dword ptr [ebx], 0x200083
    add ebx, 8
    mov dword ptr [ebx], 0x400083
    add ebx, 8
    mov dword ptr [ebx], 0x600083
    add ebx, 8

    mov eax, 0x1000
    mov cr3, eax
    mov eax, cr4
    or eax, 1 << 5
    mov cr4, eax

    // enter long mode
    mov ecx, 0xc0000080
    rdmsr
    or eax, 1 << 8
    wrmsr
    mov eax, cr0
    or eax, 1 << 31
    mov cr0, eax
    jmp 0x08:lm_start

panic32:
    mov esi, offset lm_failmsg
    mov edi, 0xb8000
    mov ah, 0x07
    cld
0:
    lodsb
    test al, al
    jz 1f
    stosw
    jmp 0b
1:
    hlt
    jmp 1b

.code64
lm_start:
    mov rax, 0x10
    mov ds, rax
    mov es, rax
    mov fs, rax
    mov gs, rax
    mov ss, rax
    mov rsp, offset __stack_top
    mov rbp, rsp
    cld

    mov rsi, offset __kernel_lma_start
    mov rdi, offset __kernel_start
    mov rcx, offset __kernel_size
    add rcx, 7
    shr rcx, 3
    rep movsq

    mov rdi, offset __bss_start
    mov rcx, offset __bss_size
    add rcx, 7
    shr rcx, 3
    xor rax, rax
    rep stosq

    jmp _start

gdtr:
    .word gdt_end - gdt - 1
    .long gdt
gdt:
    .long 0, 0
    // 64bit code segment
    .word 0xffff
    .word 0x0000
    .byte 0x00
    .byte 0b10011010
    .byte 0b10101111
    .byte 0x00
    // 64bit data segment
    .word 0xffff
    .word 0x0000
    .byte 0x00
    .byte 0b10010010
    .byte 0b10101111
    .byte 0x00
    // 32bit code segment
    .word 0xffff
    .word 0x0000
    .byte 0x00
    .byte 0b10011010
    .byte 0b11001111
    .byte 0x00
    // 32bit data segment
    .word 0xffff
    .word 0x0000
    .byte 0x00
    .byte 0b10010010
    .byte 0b11001111
    .byte 0x00
gdt_end:

a20_failmsg: .asciz "Cannot enable A20 gate"
mem_failmsg: .asciz "Cannot detect memory"
lm_failmsg: .asciz "This computer does not support 64bit mode"

.code64
.section .text
.global _start
_start:
    call kmain
    cli
    hlt
    jmp .-2
