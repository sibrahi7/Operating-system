; os423 version 1.a
; Load and call by MBR, loader kernel and enter protected mode
; Then reallocate kernel to 30000:0000 based on elf format
; Copy to Secor 5 (CHS 0:0:6)
; 7/6/2013, 08/08/2016, 04/28/2025


	org 00h			;Set addressing to begin at 00H for actual run

	jmp start

;====================================================
BaseOfStack			equ	0400h		;this version needs stack
BaseOfLoader		 	equ	8000h		;segment address of loader.bin
BaseOfKernelFile		equ	3000h		;segment address of kernel.bin

OffsetOfKernelFile		equ	0000h		;offset address of kernel.bin -- 0x3000:0000
NumberOfSectors			equ	3		;kernel file size larger than 512 bytes
KernelEntryPointPhyAddr		equ	030100h		;linker.ld

TopOfStack			equ	BaseOfLoaderPhyAddr+BaseOfStack
BaseOfLoaderPhyAddr		equ	BaseOfLoader<<4			
BaseOfKernelFilePhyAddr		equ 	BaseOfKernelFile<<4	
;=====================================================
	
%include	"readV0a.inc"

;============================================================
; Part 0)  -- GDT in any 16 bit section
;============================================================

GDT:
	dd  0			;1st entry, null descriptor, reserved by 
	dd  0			;intel, should not be changed.
    
GDT_code32 equ $-GDT		;code segment descriptor 
GDT_01:				
    dw 0x0a			;1 block=4KB
    				;loader base=80000 kernel=30000
    				;locate enough space
    dw 0x00								
    db 0x00			;loader base = 0000
    db 0x9a			;read-only, code
    db 0xc0			;4K granularity, 32-bit
    db 0x00			;must change to cs
    
GDT_data equ $-GDT		;data segment descriptor
GDT_02:			
    dw 0x0a
    dw 0x00			;on purpose, must change to ds	
    db 0x00			;cs=ds=0000
    				;the default kernel needs no data!	
    db 0x92			;writeable, data
    db 0xc0			
    db 0x00
 
GDT_video equ $-GDT      	;ie 18h,next gdt entry
   dw 3999			;Limit 80*25*2-1
   dw 0x8000	       		;Base 0xb8000
   db 0x0b
   db 0x92		       	;ring 0,data,writable
   db 0x00	       		;byte granularity 16 bit
   db 0x00

;GDT_end:

GDT_dscr:		;GDT descriptor, loaded by instruction LGDT
	dw  $-GDT-1	;limit, length of GDT in byte
	dd  BaseOfLoaderPhyAddr+GDT

;============================================================
; Part 1) -- boot into real mode 
;============================================================

start:
	mov ax,cs	;Since code is in 0x8000:0000, must reset data segment
	mov ds,ax
	mov ss,ax
	mov sp,BaseOfStack
		
;dispstr:
	mov bx,0xb800					
	mov es,bx	;cs=ds=0000 by default
	lea si,[rmMsg]	;load the offset address of string
	mov di,160	;skip 1 row ds:si to es:di
	mov cx,rmLen	;length of message string
	cld		;clear DF (direction flag)
	rep movsb	;move string to video memory

;load kernel.bin from sector 7 and put in memory 0x9000:0000
	readSector BaseOfKernelFile, OffsetOfKernelFile, NumberOfSectors, 0, 7, 0

;============================================================
; Part 2) -- set GDT entry values 
;============================================================

;============================================================
; Part 3) -- prepare for protected mode 
;============================================================

	lgdt [GDT_dscr]			;load physical address of GDT
	cli				;disable interrupt

	mov eax,cr0			;set the PE (protected mode enable) flag
	or al,1				;0th bit of the CR0 register
	mov cr0,eax			;enter protected mode
		
;to Proteced Mode:
	jmp dword GDT_code32:(BaseOfLoaderPhyAddr+protected_code)	

;============================================================
; Part 4) -- code in 32 bit protected mode 
;============================================================
		
	[bits 32]			;must indicate
		
protected_code: 
	mov ax, GDT_video		;value is 0x18 (offset 24 bytes)
	mov es,ax			;in 32bit mode, es=[GDT:ax] offset not ax value
	mov ax,GDT_data			;value is 0x10 (offset 16 bytes)
	mov ds,ax			;data segment description is the 2nd in GDT			
					;need set ds for data
	mov ss, ax
	mov esp, TopOfStack
				
	lea esi,[pmMsg]		;load the offset address of string
	add esi,BaseOfLoaderPhyAddr
	mov edi,80*3			;skip 1.5 rows, ds:esi/es:edi 32 bits now
	mov ecx,pmLen			;length of message string
	cld				;clear DF (direction flag)
	rep movsb			;move string to video memory

	jmp dword GDT_code32:KernelEntryPointPhyAddr

;============================================================
; Part 5) -- message, data
;============================================================		

	[bits 16]	

; / = 0xf2 -- white on green
rmMsg db 'L/o/a/d/e/r/ /i/n/ /R/e/a/l/ /M/o/d/e/ /a/t/ /8/0/0/0/'
rmLen equ $-rmMsg

; . = 0xe2 -- yellow on green
pmMsg db 'l.o.a.d.e.r. .e.n.t.e.r. .p.r.o.t.e.c.t.e.d. .m.o.d.e.'
pmLen equ $-pmMsg

