; os423 Read Sectors Include version 1.a
; Common code for reading sectors into memory
; Included by MBR and Loader
; 7/6/2013, 08/08/2016, 04/28/2025

%macro	readSector 6

	mov bx, %1				;es:bx input buffer
	mov es, bx
	mov bx, %2				;Set offset [ex:bx]
	mov ah, 02h				;Function 02h (read sector)
	mov al, %3				;Read number of sectors
	mov ch, %4				;Cylinder#
	mov cl, %5				;Sector#
	mov dh, %6				;Head# 
	mov dl, 0				;Drive# A, 08h=C
	int 13h

%endmacro