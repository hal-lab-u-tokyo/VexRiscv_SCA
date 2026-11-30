.PHONY: all, clean
all: hello.elf

OPT_LEVEL = -O2
MEMORY_CONFIG ?= split-bram
clean:
	-$(RM) *.o *.elf *.elf.link-config *.disasm
include  ${SDK_DIR}/etc/Makefile.common

