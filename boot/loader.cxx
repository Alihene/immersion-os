#include "loader.hxx"

extern volatile DAP internal_dap;

extern "C" i32 load_sector();

extern volatile u32 load_buffer[];

i32 load_chunk_from_disk(u64 lba_addr, void *dst) {
    internal_dap.lba_addr = lba_addr;
    i32 result = load_sector();
    if(result > 0) {
        return result;
    }
    for(u32 i = 0; i < 4096 / sizeof(u32); i++) {
        ((u32*)(dst))[i] = load_buffer[i];
    }
    return 0;
}