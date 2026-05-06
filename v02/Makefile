##################################################
# Makefile of os423V02.asm
# V02 - Booting and Time in Three Sectors
##################################################

ASM      = nasm
ASMFLAGS = -f bin

IMG      = a.img
DOSBOX   = dosbox
QEMU     = qemu-system-i386
BOCHS    = bochs

MBR_SRC  = os423V02.asm
MBR_BIN  = os423V02.bin

DT_SRC   = datetimeV02.asm
DT_BIN   = datetimeV02.bin

LOGO_TXT = logoV02.txt

.PHONY: everything run run-qemu run-bochs clean reset blankimg

everything: $(MBR_BIN) $(DT_BIN)
	dd if=/dev/zero of=$(IMG) bs=512 count=2880
	dd if=$(MBR_BIN) of=$(IMG) bs=512 count=1 seek=0 conv=notrunc
	dd if=$(LOGO_TXT) of=$(IMG) bs=512 count=1 seek=1 conv=notrunc
	dd if=$(DT_BIN) of=$(IMG) bs=512 count=1 seek=2 conv=notrunc

run: everything
	$(DOSBOX) $(IMG)

run-qemu: everything
	$(QEMU) -drive format=raw,file=$(IMG)

run-bochs: everything
	$(BOCHS) -f bochsrc.txt

$(MBR_BIN): $(MBR_SRC)
	$(ASM) $(ASMFLAGS) $< -o $@

$(DT_BIN): $(DT_SRC)
	$(ASM) $(ASMFLAGS) $< -o $@

clean:
	rm -f $(MBR_BIN) $(DT_BIN)

reset:
	rm -f $(MBR_BIN) $(DT_BIN) $(IMG)

blankimg:
	dd if=/dev/zero of=$(IMG) bs=512 count=2880