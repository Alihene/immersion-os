BITS 32
extern bootmain

boot_entry:
    mov esp, 0x7c00
    ; We need this for loading the kernel with the BIOS later on
    ; Spoiler alert: this doesn't work
    mov [drive_num], dl

    call bootmain

    cli
idk:
    hlt
    jmp idk

saved_stack:
    dd 0

global load_sector
load_sector:
    push ebp
    mov ebp, esp

    ; Save state
    push eax
    push ebx
    push ecx
    push edx
    push edi
    push esi

    mov eax, esp
    mov [saved_stack], eax
    
    ; Switch to real mode

    lgdt [gdt_descriptor_rm]
    jmp 0x8:pm_16bit
BITS 16
pm_16bit:
    mov ax, 0x10
    mov ss, ax
    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax

    mov eax, cr0
    and al, ~1
    mov cr0, eax

    jmp 0x0:rm
rm:
    xor ax, ax
    mov ss, ax
    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax

    ; Load sector with BIOS

    mov ah, 0x42
    mov dl, 0x80 ; We need [drive_num] instead of 0x80 here but oh well
    mov si, dap_start
    sti
    int 0x13
    cli

    mov [load_status], ah

    ; Switch back to protected mode

    lgdt [gdt_descriptor]

    mov eax, cr0
    or al, 1
    mov cr0, eax

    jmp 0x8:pm_32bit
BITS 32
pm_32bit:
    mov ax, 0x10
    mov ss, ax
    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax

    mov eax, [saved_stack]
    mov esp, eax

    pop esi
    pop edi
    pop edx
    pop ecx
    pop ebx
    pop eax
    pop ebp

    mov al, [load_status]
    cmp al, 0
    jne err_occured

    jmp success

err_occured:
    xor eax, eax
    mov al, [load_status]
    ret
success:
    mov eax, 0
    ret

; A temporary 4kB buffer where we will initially put parts of the kernel as it loads
global load_buffer
load_buffer:
    times 4096 db 0
load_status:
    db 0

drive_num:
    db 0

global internal_dap
internal_dap:
dap_start:
    db 0x10 ; size of dap
    db 0
    dw 0x1 ; num_sectors
dap_offset:
    dw load_buffer
dap_segment:
    dw 0
dap_sector_index:
    dq 64

gdt_descriptor:
    dw gdt_end - gdt - 1
    dd gdt

gdt_descriptor_rm:
    dw gdt_rm_end - gdt_rm - 1
    dd gdt_rm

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

gdt_rm:
    dq 0

    dw 0xffff
    dw 0
    db 0
    db 0b10011010
    db 0
    db 0

    dw 0xffff
    dw 0
    db 0
    db 0b10010010
    db 0
    db 0
gdt_rm_end: