; os423 Kernel in Protected Mode version 1.a
; Assignment 7: foreground RTC clock in protected mode

	[bits 32]
[section .text]

global _start

GDT_data32 equ 0x10
GDT_video  equ 0x18

_start:
	; set proper segments
	mov ax, GDT_data32
	mov ds, ax
	mov ss, ax
	mov esp, 0x9FC00
	cld

	mov ax, GDT_video
	mov es, ax

	; Clear screen (space, attr 0x10 = blue background).
	mov edi, 0
	mov ecx, 80*25
	mov ax, 0x1020
.fill:
	mov [es:edi], ax
	add edi, 2
	loop .fill

	; Draw decorative double-line box: rows 6-16, cols 18-61.
	mov ah, 0x5D

	mov al, 0xC9
	mov [es:(6*80+18)*2], ax
	mov al, 0xBB
	mov [es:(6*80+61)*2], ax
	mov al, 0xC8
	mov [es:(16*80+18)*2], ax
	mov al, 0xBC
	mov [es:(16*80+61)*2], ax

	mov al, 0xCD
	mov ecx, 61-19
	mov edi, (6*80+19)*2
.h1:
	mov [es:edi], ax
	add edi, 2
	loop .h1

	mov ecx, 61-19
	mov edi, (16*80+19)*2
.h2:
	mov [es:edi], ax
	add edi, 2
	loop .h2

	mov al, 0xBA
	mov ecx, 16-7
	mov edi, (7*80+18)*2
.v1:
	mov [es:edi], ax
	add edi, 160
	loop .v1

	mov ecx, 16-7
	mov edi, (7*80+61)*2
.v2:
	mov [es:edi], ax
	add edi, 160
	loop .v2

	; Welcome message
	mov ah, 0x0E
	mov esi, splash
	mov edi, (9*80+22)*2
	call puts

	mov ah, 0x0A
	mov esi, prompt
	mov edi, (11*80+20)*2
	call puts

	mov ah, 0x2E
	mov esi, clock_label
	mov edi, (13*80+28)*2
	call puts

	mov ah, 0x2E
	mov esi, date_label
	mov edi, (14*80+27)*2
	call puts

	; Wait for ENTER before showing live RTC values.
.wait_enter:
	call poll_key
	cmp byte [started], 1
	jne .wait_enter

	mov byte [last_second], 0xFF

.clock_loop:
	call poll_key

	cmp byte [paused], 1
	je .clock_delay

	call read_rtc_second
	cmp al, [last_second]
	je .clock_delay
	mov [last_second], al
	call draw_rtc

.clock_delay:
	mov ecx, 250000
.delay:
	nop
	loop .delay
	jmp .clock_loop

; poll_key: ENTER and Ctrl+S
poll_key:
	in al, 0x64
	test al, 1
	jz .done

	in al, 0x60

	cmp al, 0x1D
	je .ctrl_down
	cmp al, 0x9D
	je .ctrl_up
	cmp al, 0x9F
	je .s_up

	cmp al, 0x1C
	jne .check_s
	mov byte [started], 1
	jmp .done

.check_s:
	cmp al, 0x1F
	jne .done
	cmp byte [ctrl_held], 1
	jne .done
	cmp byte [s_held], 1
	je .done
	mov byte [s_held], 1
	xor byte [paused], 1
	jmp .done

.ctrl_down:
	mov byte [ctrl_held], 1
	jmp .done

.ctrl_up:
	mov byte [ctrl_held], 0
	jmp .done

.s_up:
	mov byte [s_held], 0

.done:
	ret

; returns BCD seconds in AL
read_rtc_second:
	call wait_rtc_ready
	mov al, 0x80 | 0x00
	out 0x70, al
	in al, 0x71
	ret

; wait until RTC UIP bit clears
wait_rtc_ready:
	mov al, 0x80 | 0x0A
	out 0x70, al
	in al, 0x71
	test al, 0x80
	jnz wait_rtc_ready
	ret

; input AL = CMOS register number, output AL = value
read_cmos:
	or al, 0x80
	out 0x70, al
	in al, 0x71
	ret

; BL = BCD, EDI = video offset, AH = color
draw_bcd:
	mov al, bl
	shr al, 4
	and al, 0x0F
	add al, '0'
	mov [es:edi], ax

	mov al, bl
	and al, 0x0F
	add al, '0'
	mov [es:edi+2], ax
	ret

; draw RTC time/date
draw_rtc:
	call wait_rtc_ready
	mov ah, 0x2E

	; hour
	mov al, 0x04
	call read_cmos
	mov bl, al
	mov edi, (13*80+34)*2
	call draw_bcd

	mov al, ':'
	mov [es:(13*80+36)*2], ax

	; minute
	mov al, 0x02
	call read_cmos
	mov bl, al
	mov edi, (13*80+37)*2
	call draw_bcd

	mov al, ':'
	mov [es:(13*80+39)*2], ax

	; second
	mov al, 0x00
	call read_cmos
	mov bl, al
	mov edi, (13*80+40)*2
	call draw_bcd

	; month
	mov al, 0x08
	call read_cmos
	mov bl, al
	mov edi, (14*80+33)*2
	call draw_bcd

	mov al, '/'
	mov [es:(14*80+35)*2], ax

	; day
	mov al, 0x07
	call read_cmos
	mov bl, al
	mov edi, (14*80+36)*2
	call draw_bcd

	mov al, '/'
	mov [es:(14*80+38)*2], ax

	mov al, '2'
	mov [es:(14*80+39)*2], ax
	mov al, '0'
	mov [es:(14*80+40)*2], ax

	; year
	mov al, 0x09
	call read_cmos
	mov bl, al
	mov edi, (14*80+41)*2
	call draw_bcd

	ret

; AH = color, ESI = ptr, EDI = video offset
puts:
.next:
	mov al, [esi]
	test al, al
	jz .done
	mov [es:edi], ax
	inc esi
	add edi, 2
	jmp .next
.done:
	ret

[section .data]

splash      db "Welcome to Salma OS V07", 0
prompt      db "Press ENTER to start...", 0
clock_label db "Clock 00:00:00", 0
date_label  db "Date 00/00/0000", 0

started     db 0
paused      db 0
ctrl_held   db 0
s_held      db 0
last_second db 0xFF