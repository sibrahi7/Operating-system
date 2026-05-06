[BITS 16]
org 0x7C00

jmp short start
nop
bsOEM db "OS423V02"

start:
    ; --------------------------------
    ; Initialize segment registers
    ; --------------------------------
    xor ax, ax
    mov ds, ax
    mov es, ax

    ; --------------------------------
    ; Clear screen
    ; BIOS INT 10h, AH=06h
    ; --------------------------------
    mov ah, 06h
    mov al, 0
    mov bh, 0Ah
    mov ch, 0
    mov cl, 0
    mov dh, 24
    mov dl, 79
    int 10h

    ; --------------------------------
    ; Hide cursor
    ; BIOS INT 10h, AH=01h
    ; --------------------------------
    mov ah, 01h
    mov ch, 20h
    mov cl, 0
    int 10h

    ; --------------------------------
    ; Load logo text from logical sector 1
    ; CHS sector 2
    ; Load to 0000:7E00
    ; --------------------------------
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

        ; --------------------------------
    ; Display logo from 0000:7E00
    ; BIOS teletype output AH=0Eh
    ; --------------------------------
    xor ax, ax
    mov ds, ax
    mov si, 0x7E00
    mov cx, logo_len

    mov ah, 02h
    mov bh, 0
    mov dh, 8
    mov dl, 20
    int 10h

print_logo:
    lodsb

    cmp al, 0Dh
    je do_newline

    cmp al, 0Ah
    je next_char

    mov ah, 0Eh
    mov bh, 0
    mov bl, 0Ah
    int 10h
    jmp next_char

do_newline:
    mov ah, 0Eh
    mov bh, 0
    mov bl, 0Ah
    mov al, 0Dh
    int 10h
    mov al, 0Ah
    int 10h

    mov ah, 03h
    mov bh, 0
    int 10h

    mov ah, 02h
    mov bh, 0
    mov dl, 20
    int 10h

next_char:
    loop prinmakt_logo

logo_done:
    ; --------------------------------
    ; Display extra message
    ; BIOS INT 10h, AH=13h
    ; --------------------------------
    push cs
    pop es

    mov ah, 13h
    mov al, 1
    mov bh, 0
    mov bl, 0Eh
    mov cx, msg_len
    mov dh, 18
    mov dl, 20
    mov bp, msg
    int 10h

    ; --------------------------------
    ; Load datetime code from logical sector 2
    ; CHS sector 3
    ; Load to 0003:4567
    ; --------------------------------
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

    ; --------------------------------
    ; Jump to datetime code
    ; --------------------------------
    jmp 0x0003:0x4567

hang:
    jmp hang

; --------------------------------
; Data
; --------------------------------
msg db 'Booting and Time in Three Sectors'
msg_len equ $ - msg

logo_len equ 5

times 510-($-$$) db 0
dw 0xAA55
; jmp 0x0003:0x4567