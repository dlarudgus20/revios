DIR_BIN = bin/debug
DIR_OBJ = obj/debug

TARGET_BIN = $(DIR_BIN)/kernel.sys
TARGET_ELF = target/x86_64-unknown-none/debug/revios

.PHONY: all rust-build

all: build

build: rust-build $(TARGET_BIN)

rebuild: clean build

clean:
	-rm -rf $(DIR_BIN) $(DIR_OBJ)
	cargo clean

rust-build:
	cargo build

$(TARGET_BIN): $(TARGET_ELF)
	mkdir -p $(DIR_BIN)
	mkdir -p $(DIR_OBJ)

	nm -C --line-numbers --print-size --print-armap --numeric-sort $(TARGET_ELF) > $(DIR_OBJ)/kernel.nm
	objdump -h -C -M intel -D $(TARGET_ELF) > $(DIR_OBJ)/kernel.disasm
	objcopy -O binary -j .startup -j .text -j .rodata -j .data -j .bss -S -g $(TARGET_ELF) $(TARGET_BIN)
	objcopy -O binary -j .startup -S -g $(TARGET_ELF) $(DIR_OBJ)/startup.bin
