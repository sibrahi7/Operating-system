	org 0x1234

	mov ah,13h		;Function 13h (display string), XT machine only
	mov al,1		;Write mode is zero: cursor stay after last char
	mov bh,0		;Use video page of zero
	mov bl,1eh		;Attribute (yellow on blue)
	mov cx,mlen		;Character string length
	mov dh,10		;Position on row 10
	mov dl,40		;And column 40
	lea bp,[msg]		;Load the offset address of string into BP, es:bp
				;Same as mov bp, msg  
	int 10h


msg db '2nd sector msg'
mlen equ $-msg
