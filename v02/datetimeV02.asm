[BITS 16]

start_dt:
    ; --------------------------------
    ; set DS = CS, ES = CS
    ; --------------------------------
    mov ax, cs
    mov ds, ax
    mov es, ax

    ; --------------------------------
    ; Hide cursor
    ; --------------------------------
    mov ah, 01h
    mov ch, 20h
    mov cl, 0
    int 10h

    ; --------------------------------
    ; Get current date from BIOS
    ; INT 1Ah, AH=04h
    ; CH = century (BCD)
    ; CL = year    (BCD)
    ; DH = month   (BCD)
    ; DL = day     (BCD)
    ; --------------------------------
    mov ah, 04h
    int 1Ah

    mov [century], ch
    mov [year],    cl
    mov [month],   dh
    mov [day],     dl

    ; --------------------------------
    ; Get current time from BIOS
    ; INT 1Ah, AH=02h
    ; CH = hour   (BCD)
    ; CL = minute (BCD)
    ; DH = second (BCD)
    ; --------------------------------
    mov ah, 02h
    int 1Ah

    mov [hour],   ch
    mov [minute], cl
    mov [second], dh

    ; --------------------------------
    ; Convert date to ASCII: MM/DD/YYYY
    ; --------------------------------
    mov al, [month]
    call bcd_to_ascii
    mov [date_str+0], ah
    mov [date_str+1], al

    mov byte [date_str+2], '/'

    mov al, [day]
    call bcd_to_ascii
    mov [date_str+3], ah
    mov [date_str+4], al

    mov byte [date_str+5], '/'

    mov al, [century]
    call bcd_to_ascii
    mov [date_str+6], ah
    mov [date_str+7], al

    mov al, [year]
    call bcd_to_ascii
    mov [date_str+8], ah
    mov [date_str+9], al

    ; --------------------------------
    ; Convert time to ASCII: HH:MM:SS
    ; --------------------------------
    mov al, [hour]
    call bcd_to_ascii
    mov [time_str+0], ah
    mov [time_str+1], al

    mov byte [time_str+2], ':'

    mov al, [minute]
    call bcd_to_ascii
    mov [time_str+3], ah
    mov [time_str+4], al

    mov byte [time_str+5], ':'

    mov al, [second]
    call bcd_to_ascii
    mov [time_str+6], ah
    mov [time_str+7], al

    ; --------------------------------
    ; Print date
    ; --------------------------------
    mov ah, 13h
    mov al, 1
    mov bh, 0
    mov bl, 0Ch
    mov cx, 10
    mov dh, 14
    mov dl, 30
    mov bp, date_str
    int 10h

    ; --------------------------------
    ; Print time
    ; --------------------------------
    mov ah, 13h
    mov al, 1
    mov bh, 0
    mov bl, 0Ch
    mov cx, 8
    mov dh, 16
    mov dl, 31
    mov bp, time_str
    int 10h

    ; --------------------------------
    ; Print command prompt $
    ; --------------------------------
    mov ah, 02h
    mov bh, 0
    mov dh, 22
    mov dl, 0
    int 10h

    mov ah, 0Eh
    mov bh, 0
    mov bl, 0Ah
    mov al, '$'
    int 10h

hang:
    jmp hang

bcd_to_ascii:
    mov ah, al
    and ah, 0F0h
    shr ah, 4
    add ah, '0'
    and al, 0Fh
    add al, '0'
    ret

century db 0
year    db 0
month   db 0
day     db 0
hour    db 0
minute  db 0
second  db 0

date_str db "00/00/0000"
time_str db "00:00:00"

times 512-($-$$) db 0make cl