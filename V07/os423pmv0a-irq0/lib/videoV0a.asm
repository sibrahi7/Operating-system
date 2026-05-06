; os423 lib display string (with line break) version 1.a
; Every parameter is 32-bit long (dd 4)
; 7/6/2013, 08/08/2016, 04/28/2025
 
	[bits 32]
	;align 32

[section .data]

disp_pos   dd 0

[section .text]

global	__disp_str		;__ : asm util file, _ : c util file

; ========================================================================
;                  void __disp_str(char * string, int color);
; ========================================================================
__disp_str:

	push ebp		;caller clears stack, NO NOT change esp
	mov ebp,esp		;pszInfo
				;		ss  color_attr(4)
				;		ss    char_ptr (4)
				;		ss         ret_ip (4)
				;		ss		push ebp (4)
				;stack esp -> 
	
	mov esi,[ebp+8]		;char_ptr => esi	
	mov ebx,[ebp+12]	;color_attr => ebx
	mov ah,bl		;bl holds 8 bit color attr

	mov edi,[disp_pos]	;disp_pos from previous __disp_str call

.1loop:
	lodsb			;Load byte at address ds:(e)si into al
	test al,al		;string ends with 0
	jz .2stop		;end of string, stop

	cmp al,0dh		;13h, enter key
	jz .1loop		;continue, skip

	cmp al,0ah		;10h, line brek
	jnz .3disp		;not a line break, disp the char

;line break, calcuate next line

	push eax		;save eax due to div/mul
	mov eax,edi		;disp_pos => ax
	mov bl,160		;edx:eax div 160 => / to eax, % to edx
	div bl
	and eax,0ffh		;keep only ax (16 bits)
	inc eax			;next line #
	mov bl,160
	mul bl			;eax times 160 => edx:eax 
	mov edi,eax		;disp_pos => beginning of next line
	pop eax

	jmp .1loop

.3disp:
	mov [es:edi],ax		;ah=color, al=ascii
	add edi,2
	jmp .1loop

.2stop:
	mov dword [disp_pos],edi;*** 'bad design' disp_pos keeps for the 'next time' caller
				;disp_pos behaves NOT as today's typically higher PL 

	pop ebp
	ret
