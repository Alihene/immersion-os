# ok, this is a basic makefile for building the os on linux for x86_64
# we need to support windows eventually and other archs (also maybe not use different gcc toolchains for 32 bit and 64 bit?)

NASM = nasm

GXX_I686 = g++
LD_I686 = ld

GXX_FLAGS=-ffreestanding -fno-PIE -std=c++26 -Wall -Wextra

BUILD_DIR = build
BUILD_DIR_BOOT = $(BUILD_DIR)/boot

BOOTLOADER_OUT = $(BUILD_DIR_BOOT)/bootloader

BOOTSECT_SRC = boot/mbr.asm
BOOTSECT_OUT = $(BUILD_DIR_BOOT)/bootsect

BOOT_ENTRY_SRC = boot/boot.asm
BOOT_ENTRY_OUT = $(BUILD_DIR_BOOT)/boot.o

BOOTLOADER_CXX_SRC = $(shell find boot -name "*.cxx")
BOOTLOADER_CXX_OUT = $(patsubst boot/%.cxx,$(BUILD_DIR)/boot/%.o,$(BOOTLOADER_CXX_SRC))

BOOTLOADER_LINK_LD = boot/link.ld

IMG_OUT = $(BUILD_DIR)/out.img

.PHONY: build
build: create_dirs build_bootloader make_iso

build_bootloader: $(BOOTLOADER_CXX_OUT)
	$(NASM) -fbin $(BOOTSECT_SRC) -o $(BOOTSECT_OUT)
	$(NASM) -felf32 $(BOOT_ENTRY_SRC) -o $(BOOT_ENTRY_OUT)

	$(GXX_I686) -T $(BOOTLOADER_LINK_LD) -o $(BOOTLOADER_OUT) -ffreestanding -fno-exceptions -nostdlib -lgcc $(BOOTLOADER_CXX_OUT) $(BOOT_ENTRY_OUT)

$(BOOTLOADER_CXX_OUT): $(BUILD_DIR)/boot/%.o: boot/%.cxx
	$(GXX_I686) -c $^ -o $@ -fno-exceptions

# todo
build_kernel:

make_iso:
	dd if=/dev/zero of=$(IMG_OUT) bs=512 count=2880
	dd if=$(BOOTSECT_OUT) of=$(IMG_OUT) bs=512 count=1
	dd if=$(BOOTLOADER_OUT) of=$(IMG_OUT) seek=1 bs=512 count=32

create_dirs:
	mkdir -p $(BUILD_DIR)
	mkdir -p $(BUILD_DIR_BOOT)

qemu_run:
	qemu-system-x86_64 -drive file=$(IMG_OUT)

.PHONY: clean
clean:
	rm -rf $(BUILD_DIR)
