BITS 16
ORG 0x7C00

_start:
    ; set cs to 0
    jmp word 0x0:start

start:
    ; setup segments and stack
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax
    mov ss, ax

    mov sp, 0x2000

    ; load 2nd stage from disk

    mov [drive_num], dl

    ; todo: check if lba addressing works

    mov dl, [drive_num]
    mov si, dap_start
    mov word [dap_segment], 0x7e0
    mov word [dap_sector_index], 1
    mov ah, 0x42

    sti
    int 0x13
    cli

    ; enable a20 and enter protected mode
    in al, 0x92
    or al, 2
    out 0x92, al

    lgdt [gdt_descriptor]
    mov eax, cr0
    or al, 1
    mov cr0, eax

    jmp 0x8:pmode

BITS 32
pmode:
    mov ax, 0x10
    mov ds, ax
    mov es, ax
    mov ss, ax

    ; jump to 2nd stage

    mov dl, [drive_num]

    mov eax, 0x7e00
    jmp eax

    cli
    hlt

drive_num:
    db 0

dap_start:
    db 0x10
    db 0
    dw 0x20 ; Load 32 sectors
dap_offset:
    dw 0
dap_segment:
    dw 0
dap_sector_index:
    dq 0

gdt_descriptor:
    dw gdt_end - gdt - 1
    dd gdt

gdt:
    dq 0

    dw 0xffff
    dw 0
    db 0
    db 0b10011011
    db 0b11001111
    db 0

    dw 0xffff
    dw 0
    db 0
    db 0b10010011
    db 0b11001111
    db 0
gdt_end:

times 510-($-$$) db 0
dw 0xAA55
