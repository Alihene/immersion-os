#include "int_types.hxx"

extern "C" void bootmain() {
    char *vga_mem = (char*)((u32) 0xB8000);
    vga_mem[0] = 'A';
    while(true) {}
}
