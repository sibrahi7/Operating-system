; os423 lib IDT version 1.a
; Present for the build; active Assignment 7 clock polls RTC in kernelV0a.asm.

	[bits 32]

GDT_code32 equ 0x08

[section .text]

global __setIDT

__setIDT:
	mov eax, _int0x30
	mov word [IDT+8*0x30], ax
	shr eax, 16
	mov word [IDT+8*0x30+6], ax

	mov eax, _int0x31
	mov word [IDT+8*0x31], ax
	shr eax, 16
	mov word [IDT+8*0x31+6], ax

	lidt [IDT_dscr]
	ret

_int0x30:
	mov al, 0x20
	out 0x20, al
	iretd

_int0x31:
	in al, 0x60
	mov al, 0x20
	out 0x20, al
	iretd

[section .data]

IDT:
%rep 0x32
	dw 0
	dw GDT_code32
	dw 0x8E00
	dw 0
%endrep

IDTLen equ $-IDT-1
IDT_dscr:
	dw IDTLen
	dd IDT