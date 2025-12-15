#pragma once

#include "int_types.hxx"

constexpr u32 KERNEL_LOAD_ADDR = 0x100000;

struct LogicalAddr {
    u16 offset;
    u16 segment;

    LogicalAddr(u32 x): offset(x & 0x0000FFFF), segment(x & 0xFFFF0000) {}
};

struct DAP {
    u8 size; /* 0x10 or 0x18 */
    u8 reserved;
    u16 num_sectors;
    LogicalAddr dst_buffer;
    u64 lba_addr;
};

/* Loads a 4kB chunk from the disk at lba_addr into dst */
i32 load_chunk_from_disk(u64 lba_addr, void *dst);