OUTPUT_FORMAT("binary")

SECTIONS {
    . = 0x7e00;

    .text : {
        *(.text)
    }

    .rodata : {
        *(.rodata)
    }

    .data : {
        *(.data)
    }

    .bss : {
		*(COMMON)
		*(.bss)
		*(.stack)
	}
}
