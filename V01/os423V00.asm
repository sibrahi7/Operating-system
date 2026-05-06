org 7C00h
bits 16

jmp start
nop
db 'OS423V00   '

drv db 0

start:
    xor ax,ax
    mov ds,ax
    mov es,ax
    mov ss,ax
    mov sp,7C00h
    mov [drv],dl

    mov ax,0003h
    int 10h

    mov ax,0600h
    mov bh,00h
    mov cx,0000h
    mov dx,184Fh
    int 10h

    ; titles
    mov bp,osname
    mov cx,oslen
    mov dh,2
    mov dl,31
    mov bl,0Ah
    call puts

    mov bp,myname
    mov cx,nmlen
    mov dh,3
    mov dl,33
    mov bl,0Eh
    call puts

    mov bp,ver
    mov cx,verlen
    mov dh,4
    mov dl,34
    mov bl,09h
    call puts

    ; block chars
    mov dh,5
    mov dl,36
    mov al,0DBh
    mov bl,0Ch
    call putc
    inc dl
    mov al,0B0h
    mov bl,0Eh
    call putc
    inc dl
    mov al,0DCh
    mov bl,0Ah
    call putc

    ; top border
    mov dh,8
    mov dl,18
    mov al,0C9h
    mov bl,0Dh
    call putc

    mov dh,8
    mov dl,19
    mov cx,42
    mov al,0CDh
    mov bl,0Ch
    call hline

    mov dh,8
    mov dl,61
    mov al,0BBh
    mov bl,0Dh
    call putc

    ; sides
    mov dh,9
vloop:
    cmp dh,16
    ja bottom

    mov dl,18
    mov al,0BAh
    mov bl,0Ah
    call putc

    mov dl,61
    mov al,0BAh
    mov bl,0Eh
    call putc

    inc dh
    jmp vloop

bottom:
    mov dh,17
    mov dl,18
    mov al,0C8h
    mov bl,0Dh
    call putc

    mov dh,17
    mov dl,19
    mov cx,42
    mov al,0CDh
    mov bl,09h
    call hline

    mov dh,17
    mov dl,61
    mov al,0BCh
    mov bl,0Dh
    call putc

    ; read logo sector to 0000:7E00
    xor ax,ax
    mov es,ax
    mov bx,7E00h
    mov ah,02h
    mov al,1
    mov ch,0
    mov cl,2
    mov dh,0
    mov dl,[drv]
    int 13h

    ; logo lines, no loop here
    mov bp,7E00h
    mov dh,10
    mov bl,0Ch
    call showlogo

    mov bp,7E1Fh
    mov dh,11
    mov bl,0Ah
    call showlogo

    mov bp,7E3Eh
    mov dh,12
    mov bl,0Eh
    call showlogo

    mov bp,7E5Dh
    mov dh,13
    mov bl,09h
    call showlogo

    mov bp,7E7Ch
    mov dh,14
    mov bl,0Dh
    call showlogo

    ; press key msg
    mov bp,press
    mov cx,prlen
    mov dh,20
    mov dl,27
    mov bl,0Fh
    call puts

    xor ah,ah
    int 16h

    mov ax,0003h
    int 10h

    mov ah,0Eh
    mov al,'$'
    int 10h

hang:
    jmp hang

; ES:BP text, CX len, DH row, DL col, BL color
puts:
    mov ah,13h
    mov al,1
    xor bh,bh
    int 10h
    ret

; BP line addr, DH row, BL color
showlogo:
    mov cx,30
    mov dl,24
    mov ah,13h
    mov al,1
    xor bh,bh
    int 10h
    ret

; AL char, BL color, DH row, DL col
putc:
    push ax
    push bx
    push cx
    push dx
    mov ah,02h
    xor bh,bh
    int 10h
    mov ah,09h
    xor bh,bh
    mov cx,1
    int 10h
    pop dx
    pop cx
    pop bx
    pop ax
    ret

; long horizontal line, loop required
hline:
.hl:
    push cx
    call putc
    inc dl
    pop cx
    loop .hl
    ret

osname db 'SALMA OS'
oslen  equ $-osname

myname db 'Salma'
nmlen  equ $-myname

ver    db 'v0.1'
verlen equ $-ver

press  db 'Press any key...'
prlen  equ $-press

times 510-($-$$) db 0
dw 0AA55h