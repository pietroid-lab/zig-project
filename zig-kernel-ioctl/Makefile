KDIR ?= /lib/modules/$(shell uname -r)/build
ZIG ?= zig
MACHINE := $(shell uname -m)

ifeq ($(MACHINE),x86_64)
ZIG_TARGET ?= x86_64-linux-none
ZIG_KERNEL_FLAGS ?= -mcmodel=kernel -mno-red-zone -fno-PIC -fno-stack-protector -fno-unwind-tables -O ReleaseFast
else ifeq ($(MACHINE),aarch64)
ZIG_TARGET ?= aarch64-linux-none
ZIG_KERNEL_FLAGS ?= -fno-PIC -fno-stack-protector -fno-unwind-tables -O ReleaseFast
else
$(error Unsupported machine '$(MACHINE)'. Set a supported target and Zig flags for this architecture.)
endif

.PHONY: all clean

all:
	$(MAKE) -C "$(KDIR)" M="$(CURDIR)/kernel" ZIG="$(ZIG)" ZIG_TARGET="$(ZIG_TARGET)" ZIG_KERNEL_FLAGS="$(ZIG_KERNEL_FLAGS)" modules

clean:
	$(MAKE) -C "$(KDIR)" M="$(CURDIR)/kernel" clean
