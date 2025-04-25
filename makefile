DIR_BIN = bin/debug

TOOLS_EDIMG := tools/edimg/edimg

RAW_IMAGE = img/raw_floppy.img
TARGET_IMAGE = $(DIR_BIN)/floppy.img

BOOTLOADER_BIN = bootloader/$(DIR_BIN)/boot.bin
KERNEL_BIN = kernel/$(DIR_BIN)/kernel.sys

.PHONY: all build clean

all: build

build:
	make -C tools
	make -C kernel
	make -C bootloader
	make $(TARGET_IMAGE)

clean:
	make -C kernel clean
	make -C bootloader clean
	-rm -rf $(DIR_BIN)

run: build
	qemu-system-x86_64 -L . -m 64 -drive "file=$(TARGET_IMAGE)",index=0,if=floppy,format=raw,readonly=on -boot a -rtc base=localtime -M pc -serial stdio

$(TARGET_IMAGE): $(BOOTLOADER_BIN) $(KERNEL_BIN)
	mkdir -p $(DIR_BIN)
	$(TOOLS_EDIMG) imgin:$(RAW_IMAGE) \
		wbinimg src:$(BOOTLOADER_BIN) len:512 from:0 to:0 \
		copy from:$(KERNEL_BIN) to:@: \
		imgout:$(TARGET_IMAGE)
