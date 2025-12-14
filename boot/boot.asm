BITS 32
extern bootmain

boot_entry:
    call bootmain

    cli
idk:
    hlt
    jmp idk

saved_stack:
    dq 0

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



    ; Load sector with BIOS

    ; switch back to protected mode

; A temporary 4kB buffer where we will initially put parts of the kernel as it loads
load_buffer:
    times 4096 db 0
