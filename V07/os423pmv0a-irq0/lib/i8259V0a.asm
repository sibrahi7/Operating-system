; os423 lib Intel 8259 PIC setting version 1.a
; Maps IRQ0 to int 0x30 and IRQ1 to int 0x31.

	[bits 32]

global __init8259

__init8259:
	mov al, 0x11
	out 0x20, al
	call io_wait
	out 0xA0, al
	call io_wait

	mov al, 0x30
	out 0x21, al
	call io_wait

	mov al, 0x38
	out 0xA1, al
	call io_wait

	mov al, 0x04
	out 0x21, al
	call io_wait

	mov al, 0x02
	out 0xA1, al
	call io_wait

	mov al, 0x01
	out 0x21, al
	call io_wait
	out 0xA1, al
	call io_wait

	mov al, 11111100b
	out 0x21, al
	call io_wait

	mov al, 11111111b
	out 0xA1, al
	call io_wait

	ret

io_wait:
	nop
	nop
	nop
	nop
	ret