; os423 Master Boot Record Sector version 1.9
; 8259 IRQ timer
; Copy to Sector 0 (C0:H0:S1)
; 7/6/2013, 08/08/2016, 04/28/2025

	;bit16			;16bit by default
	org 0x7c00
	
;====================================================
BaseOfStack	equ	0100h	;this version needs stack
BaseOfLoader	equ	8000h	;segment address of loader.bin
OffsetOfLoader	equ	0000h	;offset address of loader.bin -- 0x8000:0000
;=====================================================
	
	jmp short start
	nop
bsOEM	db "os423 v.1.a"		;OEM String

%include	"readV0a.inc"

start: 
;	mov ax,cs		;default is 0000
;	mov ds,ax
;	mov es,ax
;	mov ss,ax
	mov sp,BaseOfStack

;cls:
	mov ah,06h		;function 06h (scroll screen)
	mov al,0		;scroll all lines
	mov bh,2ah		;attribute (lightgreen on green) 
	mov ch,0		;upper left row is zero
	mov cl,0		;upper left column is zero
	mov dh,24		;lower left row is 24
	mov dl,79		;lower left column is 79
	int 10h

;;printHello
	mov ah,13h		;Function 13h (display string)
	mov al,1		;write mode is zero
	mov bh,0		;use video page of zero
	mov bl,2ah		;attribute (lightgreen on green)
	mov cx,mlen		;character string length
	mov dh,0		;position on row 0
	mov dl,0		;column 0
	lea bp,[msg]		;Load the offset address of string into BP
	int 10h

;;hideCursor
	mov ah,01h		;Function 01h (set cursor shape)
	mov ch,0x20		;ch bit 5=1, hide cursor
	int 10h
	
;;load loader.bin from sector 5 and put in memory 0x8000:0000
	readSector BaseOfLoader, OffsetOfLoader, 1, 0, 6, 0
	jmp word BaseOfLoader:OffsetOfLoader
				;Run program on sector 5, ex:bx 8000:0000	

msg db 'os423, a real OS, version 1.a (c)  in protected mode ...'
mlen equ $-msg

padding	times 510-($-$$) db 0		;to make MBR 512 bytes
bootSig	db 0x55,0xaa			;signature (optional)
