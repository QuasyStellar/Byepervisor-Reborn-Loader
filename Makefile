.PHONY: all clean

PS5_PAYLOAD_SDK ?= /opt/ps5-payload-sdk
include $(PS5_PAYLOAD_SDK)/toolchain/prospero.mk

# Host tools for the AP payload link (macOS Homebrew defaults; override if needed).
LD_LLD ?= /opt/homebrew/bin/ld.lld
LLVM_READELF ?= /opt/homebrew/opt/llvm/bin/llvm-readelf

BIN := bin/byepervisor-reborn-loader.elf
# Parked (other-FW support, not in this build): prepare_resume.c hv_defeat_0304/0506/0607.c
SRC := $(filter-out src/prepare_resume.c src/hv_defeat_0304.c src/hv_defeat_0506.c src/hv_defeat_0607.c,$(wildcard src/*.c))
OBJS := $(SRC:.c=.o)

# Load-bearing flags: do not change without re-testing rest+wake.
CFLAGS  := -std=c23 -Wall -DXOM_DEFEAT_ONLY -DXOM_SKIP_POST_PROBE \
	-DXOM_CLEAR_XOTEXT -DXOM_HOOK_ACPI_SITE -DDEBUG=1 \
	-Iinclude -Ishellcode/hv -Ishellcode/kernel
LDFLAGS :=

SC_0607_H := shellcode/0607/shellcode_0607.h
SC_HV_H := shellcode/hv/shellcode_hv.h
SC_K_H := shellcode/kernel/shellcode_kernel.h
SC_K_13XX_H := shellcode/kernel_13xx/shellcode_kernel_13xx.h
SC_K_1160_H := shellcode/kernel_1160/shellcode_kernel_1160.h
SC_K_89_H := shellcode/kernel_89/shellcode_kernel_89.h
SC_BREAK_HV_H := shellcode/break_hv/break_hv.h

all: $(SC_BREAK_HV_H) $(BIN)

$(SC_0607_H):
	$(MAKE) -C shellcode/0607

$(SC_HV_H):
	$(MAKE) -C shellcode/hv

$(SC_K_H): $(SC_HV_H)
	$(MAKE) -C shellcode/kernel

$(SC_K_13XX_H): $(SC_HV_H) shellcode/kernel/main.c \
		shellcode/kernel/boot_payload.c shellcode/kernel/utils.c \
		shellcode/kernel/main.h shellcode/kernel/boot_payload.h \
		shellcode/kernel/utils.h shellcode/kernel/shellcode_kernel_args.h \
		shellcode/kernel/linker.ld include/config.h include/payload.h \
		shellcode/kernel_13xx/Makefile
	$(MAKE) -C shellcode/kernel_13xx

$(SC_K_1160_H): $(SC_HV_H) shellcode/kernel/main.c \
		shellcode/kernel/boot_payload.c shellcode/kernel/utils.c \
		shellcode/kernel/main.h shellcode/kernel/boot_payload.h \
		shellcode/kernel/utils.h shellcode/kernel/shellcode_kernel_args.h \
		shellcode/kernel/linker.ld include/config.h include/payload.h \
		shellcode/kernel_1160/Makefile shellcode/kernel_1160/display_ops_1160.c \
		shellcode/kernel_1160/display_ops_1160.h \
		shellcode/kernel_1160/shellcode_kernel_args_validate.h
	$(MAKE) -C shellcode/kernel_1160

$(SC_K_89_H): $(SC_HV_H) $(SC_K_1160_H) shellcode/kernel/main.c \
		shellcode/kernel/boot_payload.c shellcode/kernel/utils.c \
		shellcode/kernel/main.h shellcode/kernel/boot_payload.h \
		shellcode/kernel/utils.h shellcode/kernel/shellcode_kernel_args.h \
		shellcode/kernel/linker.ld include/config.h include/payload.h \
		shellcode/kernel_89/Makefile shellcode/kernel_1160/display_ops_1160.c
	$(MAKE) -C shellcode/kernel_89

$(SC_BREAK_HV_H): shellcode/break_hv/break_hv.c \
		shellcode/break_hv/break_hv_params.h shellcode/break_hv/entry.S \
		shellcode/break_hv/link.ld shellcode/break_hv/Makefile
	$(MAKE) -C shellcode/break_hv CC=$(PS5_PAYLOAD_SDK)/bin/prospero-clang LD=$(LD_LLD) OBJCOPY=$(PS5_PAYLOAD_SDK)/bin/llvm-objcopy READELF=$(LLVM_READELF)

$(OBJS): %.o: %.c include/config.h include/offsets.h include/utils.h
	$(CC) $(CFLAGS) -c -o $@ $<

src/prepare_resume.o: $(SC_K_13XX_H) $(SC_K_1160_H) $(SC_K_89_H)
src/hv_defeat_1160.o: $(SC_BREAK_HV_H)

$(BIN): $(OBJS)
	@mkdir -p $(dir $@)
	$(CC) $(OBJS) $(LDFLAGS) -o $@

clean:
	rm -f $(BIN) $(OBJS)
	$(MAKE) -C shellcode/0607 clean
	$(MAKE) -C shellcode/hv clean
	$(MAKE) -C shellcode/kernel clean
	$(MAKE) -C shellcode/kernel_13xx clean
	$(MAKE) -C shellcode/kernel_1160 clean
	$(MAKE) -C shellcode/kernel_89 clean
	$(MAKE) -C shellcode/break_hv clean
