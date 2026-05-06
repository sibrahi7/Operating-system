; OS423 Version 0.3
; MBR - Sector 0
; Loads logo from sector 1 to 0000:7E00
; Loads datetime from sector 2 to 0003:4567
; Clears screen by VRAM
; Displays logo by VRAM (extra credit)
; Displays prompt after datetime returns

[BITS 16]
org 0x7C00

jmp short start
nop
bsOEM db "OS423V03"

start:
    ; Keep DS consistent with current code segment
    push cs
    pop ds

    ; ---------------------------------
    ; Clear screen by VRAM using '.'
    ; BH = color, CH/CL = upper row/col, DH/DL = lower row/col
    ; ---------------------------------
    mov bh, 0Ah
    mov ch, 0
    mov cl, 0
    mov dh, 24
    mov dl, 79
    call my_clr

    ; ---------------------------------
    ; Load logo sector (logical sector 1 -> CHS sector 2)
    ; into memory 0000:7E00
    ; ---------------------------------
    xor ax, ax
    mov es, ax
    mov bx, 0x7E00

    mov ah, 02h
    mov al, 1
    mov ch, 0
    mov cl, 2
    mov dh, 0
    mov dl, 0
    int 13h

    ; ---------------------------------
    ; Display logo by VRAM
    ; DS:BP -> 0000:7E00
    ; BL = color, CX = length, DH = row, DL = col
    ; ---------------------------------
    xor ax, ax
    mov ds, ax
    mov bp, 0x7E00
    mov bl, 0Ah
    mov cx, logo_len
    mov dh, 1
    mov dl, 15
    call my_ptstr

    ; restore DS back to current code segment
    push cs
    pop ds

    ; ---------------------------------
    ; Display extra message by BIOS
    ; ---------------------------------
    push cs
    pop es
    mov ah, 13h
    mov al, 0
    mov bh, 0
    mov bl, 0Eh
    mov cx, msg_len
    mov dh, 14
    mov dl, 18
    lea bp, [msg]
    int 10h

    ; ---------------------------------
    ; Load datetime sector (logical sector 2 -> CHS sector 3)
    ; into memory 0003:4567
    ; ---------------------------------
    mov ax, 0x0003
    mov es, ax
    mov bx, 0x4567

    mov ah, 02h
    mov al, 1
    mov ch, 0
    mov cl, 3
    mov dh, 0
    mov dl, 0
    int 13h

    ; ---------------------------------
    ; Automatic return setup by stack
    ; ---------------------------------
    push cs
    lea bp, [dsprompt]
    push bp
    jmp word 0x0003:0x4567

dsprompt:
    ; ---------------------------------
    ; Back from datetimeV03.asm
    ; Display prompt '$' by BIOS
    ; ---------------------------------
    mov ah, 02h
    mov bh, 0
    mov dh, 0
    mov dl, 0
    int 10h

    mov ah, 0Eh
    mov al, '$'
    int 10h

hang:
    jmp hang

; ---------------------------------
; my_clr()
; Clear rectangular area by VRAM
; Same parameters as BIOS 10h AH=06h except AL unused
; Fills with '.'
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

; ---------------------------------
; my_ptstr()
; Display string by VRAM
; Handles line breaks 10 and 13
; DS:BP = string
; BL = color
; CX = length
; DH = row
; DL = col
; ---------------------------------
my_ptstr:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    push es

    mov si, cx              ; total bytes to read
    mov bh, dl              ; save original starting column

    mov di, 0B800h
    mov es, di

.cursor:
    ; offset = row*160 + col*2
    mov al, 160
    mul dh

    mov cl, dl
    add cl, cl
    mov ch, 0
    add ax, cx
    mov di, ax

.loop2:
    cmp si, 0
    je .done

    mov al, byte [ds:bp]
    cmp al, 10
    je .break

    cmp al, 13
    je .next

    cmp al, ' '
    je .skip_space

    mov byte [es:di], al
    inc di
    mov byte [es:di], bl
    inc di
    jmp .after_char

.skip_space:
    inc di
    inc di

.after_char:
    inc dl
    cmp dl, 80
    je .newline

.next:
    inc bp
    dec si
    jmp .loop2

.newline:
    mov dl, bh
    inc dh
    jmp .next

.break:
    inc bp
    dec si
    mov dl, bh
    inc dh
    jmp .cursor

.done:
    pop es
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret

msg db 'Booting Date and Time in Three Sectors'
msg_len equ $ - msg

; Update this to match: wc -c logoV03.txt
logo_len equ 286

times 510-($-$$) db 0
dw 0AA55h