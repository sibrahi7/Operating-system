ASM      = nasm
ASMFLAGS = -f bin
IMG      = a.img

MBR_SRC  = os423V04.asm
MBR_BIN  = os423V04.bin

LOGO_TXT = logoV04.txt
LOGO_BIN = logoV04.bin

DT_SRC   = datetimeV04.asm
DT_BIN   = datetimeV04.bin

.PHONY: everything run clean reset

everything: $(MBR_BIN) $(LOGO_BIN) $(DT_BIN)
	dd if=/dev/zero   of=$(IMG) bs=512 count=2880
	dd if=$(MBR_BIN)  of=$(IMG) bs=512 count=1 seek=0 conv=notrunc
	dd if=$(LOGO_BIN) of=$(IMG) bs=512 count=1 seek=1 conv=notrunc
	dd if=$(DT_BIN)   of=$(IMG) bs=512 count=1 seek=2 conv=notrunc

run: everything
	dosbox -noconfig -c "imgmount a $(IMG) -t floppy" -c "boot -l a"

$(MBR_BIN): $(MBR_SRC)
	$(ASM) $(ASMFLAGS) $< -o $@

$(DT_BIN): $(DT_SRC)
	$(ASM) $(ASMFLAGS) $< -o $@

$(LOGO_BIN): $(LOGO_TXT)
	dd if=$(LOGO_TXT) of=$(LOGO_BIN) bs=512 count=1 conv=sync

clean:
	rm -f $(MBR_BIN) $(LOGO_BIN) $(DT_BIN)

reset:
	rm -f $(MBR_BIN) $(LOGO_BIN) $(DT_BIN) $(IMG)
