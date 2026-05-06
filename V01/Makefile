##################################################
# Makefile of os423V0x.asm
##################################################

VER      = V00
ASM      = nasm
ASMFLAGS = -f bin
IMG      = a.img
DOSBOX   = dosbox

MBR      = os423V.asm
MBR_SRC  = $(subst V,$(VER),$(MBR))
MBR_BIN  = $(subst .asm,.bin,$(MBR_SRC))
LOGO     = logo.txt

.PHONY: everything run clean reset blankimg

everything: $(MBR_BIN)
	dd if=/dev/zero of=$(IMG) bs=512 count=2880
	dd if=$(MBR_BIN) of=$(IMG) bs=512 count=1 conv=notrunc
	dd if=$(LOGO) of=$(IMG) bs=512 seek=1 count=1 conv=notrunc

run: everything
	$(DOSBOX) $(IMG)

$(MBR_BIN): $(MBR_SRC)
	$(ASM) $(ASMFLAGS) $< -o $@

clean:
	rm -f $(MBR_BIN)

reset: clean
	rm -f $(IMG)

blankimg:
	dd if=/dev/zero of=$(IMG) bs=512 count=2880