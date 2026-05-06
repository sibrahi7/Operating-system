bits 16
org 0x4567

RET_PTR equ 0x0500            ; far return pointer back to MBR

%macro makedt 4               ; convert BCD byte -> 2 ASCII digits in buffer
    mov bh,%1
    shr bh,4
    add bh,30h
    mov [%2 + %3],bh
    mov bh,%1
    and bh,0fh
    add bh,30h
    mov [%2 + %4],bh
%endmacro

start:
    push cs
    pop ds

    int 0xE0             ; VRAM clear (v04 requirement)

    mov ah,04h           ; BIOS: get date (BCD)
    int 1Ah

    makedt dh, dtfld, 0, 1
    makedt dl, dtfld, 3, 4
    makedt ch, dtfld, 6, 7
    makedt cl, dtfld, 8, 9

    mov ah,02h           ; BIOS: get time (BCD)
    int 1Ah

    makedt ch, tmfld, 0, 1
    makedt cl, tmfld, 3, 4
    makedt dh, tmfld, 6, 7

    ; show date/time using BIOS 10h/13h
    push cs
    pop es

    mov ah,13h
    mov al,0
    mov bh,0
    mov bl,0x0F
    mov cx,10
    mov dh,23
    mov dl,10
    lea bp,[dtfld]
    int 10h

    mov ah,13h
    mov al,0
    mov bh,0
    mov bl,0x0F
    mov cx,8
    mov dh,23
    mov dl,22
    lea bp,[tmfld]
    int 10h

    xor ah,ah            ; wait key
    int 16h

    mov ah, 01h
    mov bh, 10h
    int 0xE0             ; VRAM clear then return to MBR

    xor ax,ax
    mov ds,ax
    jmp far [RET_PTR]


dtfld db '00/00/0000'
tmfld db '00:00:00'

times 512-($-$$) db 0
