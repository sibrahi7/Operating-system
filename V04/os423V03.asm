bits 16
org 0x7C00

    jmp short start

RET_PTR equ 0x0500

BOX_TOP    equ 2
BOX_LEFT   equ 8
BOX_W      equ 64
INNER_W    equ (BOX_W-2)
BOX_BOTTOM equ (BOX_TOP+22)
RIGHT_COL  equ (BOX_LEFT + 1 + INNER_W)

TITLE_ROW  equ (BOX_TOP+2)
ART_ROW    equ (BOX_TOP+5)
PRESS_ROW  equ (BOX_TOP+20)

ART_COL    equ (BOX_LEFT + 1 + 9)

INT_E0 equ 0xE0
INT_F0 equ 0xF0

start:
    cli
    xor ax, ax
    mov ss, ax
    mov sp, 0x7C00
    sti

    mov [boot_drive], dl

    xor ax, ax
    mov ds, ax
    mov word [RET_PTR], after_datetime
    mov word [RET_PTR+2], 0x0000

    mov word [INT_E0*4], my_clr_isr
    mov word [INT_E0*4+2], 0x0000
    mov word [INT_F0*4], my_disp_isr
    mov word [INT_F0*4+2], 0x0000

    mov ax, 0x0003
    int 0x10

    mov bh, 0x10
    int 0xE0
    call draw_frame

    ; title via int F0 (VRAM)
    push ds
    push cs
    pop ds
    mov bp, title
    mov cx, title_len
    mov dh, TITLE_ROW
    mov dl, (BOX_LEFT+18)
    mov bl, 0x0E
    int 0xF0
    pop ds

    ; press via int F0 (VRAM)
    push ds
    push cs
    pop ds
    mov bp, press
    mov cx, press_len
    mov dh, PRESS_ROW
    mov dl, (BOX_LEFT+22)
    mov bl, 0x0A
    int 0xF0
    pop ds

    xor ax, ax
    mov es, ax
    mov bx, 0x7E00

    mov ax, 0x0201
    mov ch, 0x00
    mov cl, 0x02
    mov dh, 0x00
    mov dl, [boot_drive]
    int 0x13
    jc disk_fail

    xor ax, ax
    mov ds, ax
    mov bp, 0x7E00
    mov dh, ART_ROW
    mov dl, ART_COL
    mov bl, 0x1D
    mov cx, 512
    call my_ptrstr

    xor ah, ah
    int 0x16

    mov bh, 0x10
    int 0xE0

    mov ax, 0x0003
    mov es, ax
    mov bx, 0x4567

    mov ax, 0x0201
    mov ch, 0x00
    mov cl, 0x03
    mov dh, 0x00
    mov dl, [boot_drive]
    int 0x13
    jc disk_fail

    jmp 0x0003:0x4567

after_datetime:
    mov ah, 0x02
    mov bh, 0
    mov dh, 0
    mov dl, 0
    int 0x10

    mov ah, 0x0E
    mov al, '$'
    int 0x10

disk_fail:
    jmp $

draw_frame:
    mov bl, 0x5D

    mov dh, BOX_TOP
    mov dl, BOX_LEFT
    call set_cursor
    mov al, 0xC9
    mov cx, 1
    call putc_rep

    mov al, 0xCD
    mov cx, INNER_W
    call putc_rep

    mov al, 0xBB
    mov cx, 1
    call putc_rep

    mov byte [row], (BOX_TOP+1)
.mid:
    mov al, [row]
    cmp al, BOX_BOTTOM
    ja .bottom

    mov dh, al
    mov dl, BOX_LEFT
    call set_cursor
    mov al, 0xBA
    mov cx, 1
    call putc_rep

    mov dh, al
    mov dl, BOX_LEFT+1
    call set_cursor
    mov al, ' '
    mov bl, 0x10
    mov cx, INNER_W
    call putc_rep

    mov bl, 0x5D
    mov dh, [row]
    mov dl, RIGHT_COL
    call set_cursor
    mov al, 0xBA
    mov cx, 1
    call putc_rep

    inc byte [row]
    jmp .mid

.bottom:
    mov bl, 0x5D

    mov dh, BOX_BOTTOM
    mov dl, BOX_LEFT
    call set_cursor
    mov al, 0xC8
    mov cx, 1
    call putc_rep

    mov dh, BOX_BOTTOM
    mov dl, BOX_LEFT+1
    call set_cursor
    mov al, 0xCD
    mov cx, INNER_W
    call putc_rep

    mov dh, BOX_BOTTOM
    mov dl, RIGHT_COL
    call set_cursor
    mov al, 0xBC
    mov cx, 1
    call putc_rep

    ret

my_clr_isr:
    push ax
    push bx
    push cx
    push di
    push es
    mov ax, 0xB800
    mov es, ax
    xor di, di
    mov ah, bh
    mov al, ' '
    mov cx, 80*25
.rep:
    stosw
    loop .rep
    pop es
    pop di
    pop cx
    pop bx
    pop ax
    iret

my_disp_isr:
    push ax
    push bx
    push cx
    push dx
    push bp
    push di
    push es

    mov ax, 0xB800
    mov es, ax

    mov ax, 160
    mul dh
    mov di, ax
    mov al, dl
    xor ah, ah
    shl ax, 1
    add di, ax

.loop:
    cmp cx, 0
    je .done
    mov al, [ds:bp]
    mov [es:di], al
    inc di
    mov [es:di], bl
    inc di
    inc bp
    dec cx
    jmp .loop

.done:
    pop es
    pop di
    pop bp
    pop dx
    pop cx
    pop bx
    pop ax
    iret

my_ptrstr:
    ; quick and dirty solution
    ; line break by 10,13

    mov si, cx          ;Free cx
    mov di, 0xb800      ;direct video memory access 0xb8000
    mov es, di          ;Free bx

.cursor:
    ;calculate the offset
    ;(row x 80 + col) x 2(char+color)
    ;offset = row*160 + col*2
    mov ax, 160         ;80*2
    mul dh              ;ax=al*dh (row*160)

    mov cl, dl          ;col
    add cl, cl          ;col*2
    xor ch, ch
    add ax, cx          ;ax=cx+ax (row*160 + col*2)
    mov di, ax

.loop2:
    mov ah, byte [ds:bp]
    cmp ah, 0
    je  .done

    cmp ah, 10          ;0ah, \n
    je .break
    cmp ah, 13          ;0dh, \r, ignore
    je .next

    cmp dl, RIGHT_COL-1
    jae .newline

    mov byte [es:di], ah    ;char
    inc di
    mov byte [es:di], bl    ;color
    inc di

    inc dl
    cmp dl, 80
    je .newline

.next:
    inc bp
    dec si
    jne .loop2
.done:
    ret

.newline:
    mov dl, ART_COL
    inc dh
    jmp .next

.break:
    inc bp
    mov dl, ART_COL
    inc dh
    jmp .cursor

set_cursor:
    mov ah, 0x02
    mov bh, 0
    int 0x10
    ret

putc_rep:
    mov ah, 0x09
    mov bh, 0
    int 0x10
    ret

row db 0
boot_drive db 0

title db "SrfBrd 0.0.4 by SALMA "
title_len equ $-title

press db "Press any key..."
press_len equ $-press

times 510-($-$$) db 0
dw 0xAA55