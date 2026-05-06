##################################################
# Makefile of os423V2x.asm (x=[1-3])
# Created: 07/03/2007
# Update: 07/10/2013, 08/08/2016, 04/27/2025
# Make sure NO TAB char at the beginning of if then else
# Make sure TAB char at the beginning of each build rule
##################################################

VER		:= V23
CCDIR		:= /home/emu/Documents/i386-elf-7.5.0-Linux-x86_64/bin
ISODIR		:= isodir
ISOBTDIR	:= $(ISODIR)/boot/
ISOFILE		= os423.iso

ASM		= $(CCDIR)/i386-elf-as
CC		= $(CCDIR)/i386-elf-gcc
CCFLAGS		= -c -ffreestanding -O2 -Wall -Wextra -fno-exceptions -mno-80387
LD		= $(CCDIR)/i386-elf-gcc 
LDFLAGS		= -T linker.ld -ffreestanding -O2 -nostdlib -lgcc

ASFILE		= boot/bootV.s
ASSRC		= $(subst V,${VER}, $(ASFILE))
AS_O 		= $(ASSRC:.s=.o)

CCFILE		= kernel/kernelV.c lib/i8259V.c lib/ioV.c kernel/idtV.c
CCSRC		= $(subst V,${VER}, $(CCFILE))
CC_O 		= $(CCSRC:.c=.o)

KER_BIN		= $(subst .c,.bin,$(word 1, $(CCSRC)))

.PHONY : everything reset

everything : compile

compile : $(AS_O) $(CC_O) $(KER_BIN)
%.o : %.s
	$(ASM) $< -o $@

%.o : %.c
	$(CC) $(CCFLAGS) $< -o $@

$(KER_BIN) : $(AS_O) $(CC_O) 
	$(LD) $(LDFLAGS) -o $@ $(AS_O) $(CC_O)

kerwrite :
	cp $(KER_BIN) $(ISOBTDIR)
	grub-mkrescue -o $(ISOFILE) $(ISODIR)

run : compile 
	qemu-system-i386 -kernel $(KER_BIN)
	
clean :	
	rm -f $(AS_O) $(CC_O) $(KER_BIN) 

reset : clean
	rm -f $(ISOFILE)
