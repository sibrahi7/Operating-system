##################################################
# Makefile of os423pmV0x.asm (x=[8-b])
# Created: 07/03/2007
# Update: 07/10/2013, 08/08/2016, 04/27/2025
##################################################

VER		= V0a
SECTORS		= 5
IMG		= a.img
DOSBOX		= dosbox

ASM		= nasm
BINFLAGS	= -f bin -I boot/include/
ELFFLAGS	= -f elf
CC		= gcc
CCFLAGS		= -m32 -c -I include/
LD		= ld
LDFLAGS		= -m elf_i386 -Tlinker.ld -s

RMFILE		= boot/os423pmV.asm boot/loaderV.asm
RMSRC		= $(subst V,${VER}, $(RMFILE))
RM_BIN 		= $(RMSRC:.asm=.bin)

PMFILE		= kernel/kernelV.asm kernel/idtV.asm lib/videoV.asm lib/i8259V.asm
PMSRC		= $(subst V,${VER}, $(PMFILE))
PM_O 		= $(PMSRC:.asm=.o)

CCFILE		= kernel/utilV.c
CCSRC		= $(subst V,${VER}, $(CCFILE))
CC_O 		= $(CCSRC:.c=.o)

KER_BIN		= $(subst .asm,.bin,$(word 1, $(PMSRC)))

.PHONY : everything reset

everything : compile ddwrite

compile : $(RM_BIN) $(PM_O) $(CC_O) $(KER_BIN)

%.bin : %.asm
	$(ASM) $(BINFLAGS) $< -o $@

%.o : %.asm
	$(ASM) $(ELFFLAGS) $< -o $@

%.o : %.c
	$(CC) $(CCFLAGS) $< -o $@

$(KER_BIN) : $(PM_O) $(CC_O)
	$(LD) $(LDFLAGS) -o $@ $(PM_O) $(CC_O)

ddwrite :
ifneq ($(wildcard $(IMG)), )
else
	dd if=/dev/zero of=$(IMG) bs=512 count=2880
endif
	dd if=$(word 1, $(RM_BIN)) of=$(IMG) bs=512 count=1 conv=notrunc
	dd if=$(word 2, $(RM_BIN)) of=$(IMG) bs=512 count=1 seek=5 conv=notrunc
	dd if=$(KER_BIN) of=$(IMG) bs=512 count=$(SECTORS) seek=6 conv=notrunc

run : everything
	$(DOSBOX) $(IMG)

clean :
	rm -f $(RM_BIN) $(PM_O) $(CC_O) $(KER_BIN)

reset : clean
	rm -f $(IMG)

blankimg:
	dd if=/dev/zero of=$(IMG) bs=512 count=2880