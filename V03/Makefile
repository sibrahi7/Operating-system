##################################################
# Makefile of os423V03.asm
##################################################

ASM      = nasm
ASMFLAGS = -f bin
IMG      = a.img
QEMU     = qemu-system-x86_64

MBR_SRC  = os423V03.asm
MBR_BIN  = os423V03.bin

DT_SRC   = datetimeV03.asm
DT_BIN   = datetimeV03.bin

LOGO_TXT = logoV03.txt

.PHONY: everything run clean reset blankimg

everything: $(MBR_BIN) $(DT_BIN)
	dd if=/dev/zero of=$(IMG) bs=512 count=2880
	dd if=$(MBR_BIN) of=$(IMG) bs=512 count=1 conv=notrunc
	dd if=$(LOGO_TXT) of=$(IMG) bs=512 count=1 seek=1 conv=notrunc
	dd if=$(DT_BIN) of=$(IMG) bs=512 count=1 seek=2 conv=notrunc

run: everything
	$(QEMU) -fda $(IMG)

run-dosbox: everything
	dosbox $(IMG)

run-bochs: everything
	bochs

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