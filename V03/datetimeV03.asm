; OS423 Version 0.3
; datetimeV03.asm - Sector 2
; Loaded to 0003:4567
; Displays date/time, waits for key, clears by VRAM, returns to MBR

[BITS 16]
org 0x4567

; ---------------------------------
; Macro: convert BCD to ASCII
; %1 = source register byte
; %2 = destination buffer
; %3 = first digit offset
; %4 = second digit offset
; ---------------------------------
%macro makedt 4
    mov bh, %1
    shr bh, 4
    add bh, 30h
    mov [%2 + %3], bh

    mov bh, %1
    and bh, 0Fh
    add bh, 30h
    mov [%2 + %4], bh
%endmacro

; ---------------------------------
; Macro: display string by BIOS 10h AH=13h
; %1 = length
; %2 = row
; %3 = col
; %4 = label
; ---------------------------------
%macro dsp 4
    mov ah, 13h
    mov al, 0
    mov bh, 0
    mov bl, 0Ch
    mov cx, %1
    mov dh, %2
    mov dl, %3
    lea bp, [%4]
    int 10h
%endmacro

start:
    ; synchronize data/code segments after far jump
    push cs
    pop ds
    push cs
    pop es

    ; -----------------------------
    ; Get DATE from BIOS
    ; CH = century, CL = year
    ; DH = month,   DL = day
    ; -----------------------------
    mov ah, 04h
    int 1Ah

    makedt dh, dtfld, 0, 1
    makedt dl, dtfld, 3, 4
    makedt ch, dtfld, 6, 7
    makedt cl, dtfld, 8, 9

    ; display date
    dsp 10, 10, 30, dtfld

    ; -----------------------------
    ; Get TIME from BIOS
    ; CH = hour, CL = minute, DH = second
    ; -----------------------------
    mov ah, 02h
    int 1Ah

    makedt ch, tmfld, 0, 1
    makedt cl, tmfld, 3, 4
    makedt dh, tmfld, 6, 7

    ; display time
    dsp 8, 12, 31, tmfld

    ; -----------------------------
    ; Display continue message
    ; -----------------------------
    dsp msg2_len, 15, 20, msg2

    ; -----------------------------
    ; Wait for a key
    ; -----------------------------
    mov ah, 00h
    int 16h

    ; -----------------------------
    ; Clear screen by VRAM using '.'
    ; -----------------------------
    mov bh, 0Ah
    mov ch, 0
    mov cl, 0
    mov dh, 24
    mov dl, 79
    call my_clr

    ; -----------------------------
    ; Return automatically to MBR
    ; -----------------------------
    retf

; ---------------------------------
; my_clr()
; Same parameter style as BIOS 10h AH=06h except AL unused
; BH = attribute
; CH,CL = upper-left row/col
; DH,DL = lower-right row/col
; Fills area with '.'
; ---------------------------------
my_clr:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    push es
    push bp

    mov al, bh

    mov bx, 0B800h
    mov es, bx

    ; start offset = row*160 + col*2
    xor ax, ax
    mov al, ch
    mov bl, 160
    mul bl

    xor bx, bx
    mov bl, cl
    add bx, bx
    add ax, bx
    mov di, ax

    ; width = dl - cl + 1
    xor ax, ax
    mov al, dl
    sub al, cl
    inc al
    mov si, ax

    ; rows = dh - ch + 1
    xor ax, ax
    mov al, dh
    sub al, ch
    inc al
    mov bp, ax

.row_loop:
    push di
    mov cx, si

.col_loop:
    mov byte [es:di], '.'
    inc di
    mov byte [es:di], al
    inc di
    loop .col_loop

    pop di
    add di, 160
    dec bp
    jnz .row_loop

    pop bp
    pop es
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

dtfld db '00/00/0000'
tmfld db '00:00:00'

msg2 db 'Press a key to continue ...'
msg2_len equ $ - msg2

times 512-($-$$) db 0