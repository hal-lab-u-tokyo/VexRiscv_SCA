.PHONY: all, clean
all: led_blink.elf

OPT_LEVEL = -O2
MEMORY_CONFIG ?= split-bram
clean:
	-$(RM) *.o *.elf *.disasm
include  ${SDK_DIR}/etc/Makefile.common

