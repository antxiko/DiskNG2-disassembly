; ==========================================================================
; Disk NG 2 - Namcot (1990) - MSX - disquete - 02: segundo arranque
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x0c200


; ======================================================================
; CODIGO 0xc200..0xc20e  (14 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== SEGUNDO ARRANQUE (sector 1438) =====
; ----------------------------------------------------------------------
segundo_arranque:		; Se copia encima del primero, a 0xC01F, y sigue alli
	ld hl,0c21fh		;c200   ; desde 0xC21F...
	ld de,0c01fh		;c203   ; ...a 0xC01F
	ld bc,000a0h		;c206   ; 160 bytes
	ldir		;c209   ; encima del primer arranque
	jp 0c01fh		;c20b   ; y sigue alli

; ----------------------------------------------------------------------
; DATOS cabecera_rota: Los datos del disco de la cabecera de un sector de
;   arranque, desde los sectores por grupo: aqui no los lee nadie
;   0xc20e..0xc21f  (17 bytes)
DATA_cabecera_rota:
	defb 001h,000h,002h,070h,000h,0a0h,005h,0f9h,003h,000h,009h,000h,002h,000h,000h,000h	; c20e  ...p............
	defb 0d0h	; c21e

; ======================================================================
; CODIGO 0xc21f..0xc296  (119 bytes)
; ======================================================================


arranque_de_verdad:		; Corre en 0xC01F: RAM en 0x4000-0xBFFF, el menu entero y a el
	ld a,0c3h		;c21f   ; `jp`
	ld hl,0f37dh		;c221   ; el BDOS
	ld (0dc00h),a		;c224   ; 0xDC00: jp 0xF37D
	ld (0dc01h),hl		;c227   ; su direccion
	ld hl,0dc00h		;c22a   ; 0xDA00 salta a 0xDC00...
	ld (0da00h),a		;c22d   ; 0xDA00: jp 0xDC00
	ld (0da01h),hl		;c230   ; ...y ese, al BDOS
	ld sp,hl			;c233   ; la pila, debajo de 0xDC00
	ld hl,04000h		;c234   ; la pagina 1
	call 0c072h		;c237   ; busca su RAM (0xC272, que corre en 0xC072)
	call 00024h		;c23a   ; BIOS ENASLT - Switches to specified slot and page definitively | ENASLT: puesta
	ld hl,08000h		;c23d   ; la pagina 2
	call 0c072h		;c240   ; busca su RAM
	call 00024h		;c243   ; BIOS ENASLT - Switches to specified slot and page definitively | ENASLT: puesta
	ld de,04000h		;c246   ; a donde: 0x4000
	ld c,01ah		;c249   ; funcion 0x1A: donde se deja lo que se lee
	call 0da00h		;c24b   ; BDOS
	ld de,002d0h		;c24e   ; el sector 720
	ld hl,04000h		;c251   ; H = 64 sectores (32 KB), L = unidad 0
	ld c,02fh		;c254   ; funcion 0x2F: leer sectores
	call 0da00h		;c256   ; BDOS
	or a			;c259   ; ha fallado?
	jr nz,fallo_2		;c25a   ; si
	ld a,(0fcc1h)		;c25c   ; EXPTBL: la ranura de la BIOS
	ld h,000h		;c25f   ; la pagina 0
	call 00024h		;c261   ; BIOS ENASLT - Switches to specified slot and page definitively | ENASLT: la BIOS en 0x0000
	jp 04000h		;c264   ; al menu
fallo_2:		; Escribe "Boot Error!! Please Reset" y se para
	ld de,0c096h		;c267   ; el mensaje
	ld c,009h		;c26a   ; funcion 9: escribir hasta un "$"
	call 0f37dh		;c26c   ; el BDOS
	di			;c26f   ; sin interrupciones
fallo_2_C270:
	jr fallo_2_C270		;c270   ; y aqui se queda
busca_ram:		; A = la primera ranura donde se puede escribir en HL
	ld a,000h		;c272   ; desde la ranura 0
	ld e,057h		;c274   ; lo que se escribe
	ld d,090h		;c276   ; cuantas se miran
busca_ram_otra:
	push hl			;c278   ; guardados
	push de			;c279
	push af			;c27a
	call 00014h		;c27b   ; BIOS WRSLT - Writes a value to an address in another slot | WRSLT: escribe 0x57
	pop af			;c27e
	pop de			;c27f
	pop hl			;c280
	push hl			;c281   ; guardados
	push de			;c282
	push af			;c283
	call 0000ch		;c284   ; BIOS RDSLT - Reads the value of an address in another slot | RDSLT: y lo lee
	cp 057h		;c287   ; se ha quedado?
	jr z,busca_ram_hallada		;c289   ; si: es RAM
	pop af			;c28b   ; no
	pop de			;c28c
	pop hl			;c28d
	inc a			;c28e   ; la siguiente
	dec d			;c28f   ; una menos
	jr nz,busca_ram_otra		;c290   ; quedan?
busca_ram_hallada:
	pop af			;c292   ; A = la ranura
	pop de			;c293
	pop hl			;c294
	ret			;c295

; ----------------------------------------------------------------------
; DATOS texto_fallo_2: El mismo mensaje, tambien sin "$"
;   0xc296..0xc2b1  (27 bytes)
DATA_texto_fallo_2:
	defb 042h,06fh,06fh,074h,020h,045h,072h,072h,06fh,072h,021h,021h,020h,050h,06ch,065h	; c296  Boot Error!! Ple
	defb 061h,073h,065h,020h,052h,065h,073h,065h,074h,00dh,00ah	; c2a6  ase Reset..

; ----------------------------------------------------------------------
; DATOS resto_format_2: Los mismos 335 bytes de 8086 que en el sector 0
;   0xc2b1..0xc400  (335 bytes)
DATA_resto_format_2:
	defb 02ah,07eh,004h,0c7h,007h,003h,000h,0e9h,007h,000h,08bh,05eh,004h,0c7h,007h,000h	; c2b1  *~.........^....
	defb 000h,08bh,05eh,00ah,08bh,076h,0f4h,0b1h,005h,0d3h,0e6h,080h,088h,000h,001h,080h	; c2c1  ..^..v..........
	defb 0e9h,044h,000h,08bh,05eh,00ah,08bh,076h,0f4h,0b1h,005h,0d3h,0e6h,080h,0a0h,000h	; c2d1  .D..^..v........
	defb 001h,070h,0ffh,036h,09ch,065h,0b8h,032h,000h,0f7h,06eh,0eeh,003h,046h,008h,005h	; c2e1  .p.6.e.2..n..F..
	defb 02ch,000h,050h,0e8h,084h,02fh,083h,0c4h,004h,0b8h,019h,065h,050h,0b8h,032h,000h	; c2f1  ,.P../.....eP.2.
	defb 0f7h,06eh,0eeh,003h,046h,008h,005h,031h,000h,050h,0e8h,06dh,02fh,083h,0c4h,004h	; c301  .n..F..1.P.m/...
	defb 08bh,05eh,004h,0c7h,007h,000h,000h,0e9h,044h,000h,08bh,05eh,00ah,08bh,076h,0f4h	; c311  .^......D..^..v.
	defb 0b1h,005h,0d3h,0e6h,080h,0a0h,000h,001h,070h,0ffh,036h,09ch,065h,0b8h,032h,000h	; c321  ........p.6.e.2.
	defb 0f7h,06eh,0eeh,003h,046h,008h,005h,02ch,000h,050h,0e8h,03dh,02fh,083h,0c4h,004h	; c331  .n..F..,.P.=/...
	defb 0b8h,01ch,065h,050h,0b8h,032h,000h,0f7h,06eh,0eeh,003h,046h,008h,005h,031h,000h	; c341  ..eP.2..n..F..1.
	defb 050h,0e8h,026h,02fh,083h,0c4h,004h,08bh,05eh,004h,0c7h,007h,000h,000h,0ffh,076h	; c351  P.&/....^......v
	defb 016h,0ffh,076h,00ah,0e8h,0c5h,02bh,083h,0c4h,004h,0ffh,046h,0eeh,0e9h,0d0h,0fdh	; c361  ..v...+....F....
	defb 0e9h,0adh,000h,0b8h,01fh,065h,050h,0b8h,032h,000h,08bh,05eh,00ch,0f7h,02fh,003h	; c371  .....eP.2..^../.
	defb 046h,008h,005h,031h,000h,050h,0e8h,0bch,02eh,083h,0c4h,004h,03dh,000h,000h,074h	; c381  F..1.P......=..t
	defb 003h,0e9h,00ah,000h,08bh,05eh,004h,0c7h,007h,000h,000h,0e9h,01ah,000h,083h,07eh	; c391  .....^.........~
	defb 0f6h,001h,074h,003h,0e9h,00ah,000h,08bh,05eh,004h,0c7h,007h,003h,000h,0e9h,007h	; c3a1  ..t.....^.......
	defb 000h,08bh,05eh,004h,0c7h,007h,000h,000h,0e9h,065h,000h,08bh,05eh,004h,0c7h,007h	; c3b1  ..^......e..^...
	defb 001h,000h,0e9h,05bh,000h,08bh,05eh,004h,0c7h,007h,006h,000h,0e9h,051h,000h,0e9h	; c3c1  ...[..^......Q..
	defb 04eh,000h,0e9h,04bh,000h,03dh,00ah,000h,075h,003h,0e9h,0cdh,0fch,07eh,003h,0e9h	; c3d1  N..K.=..u....~..
	defb 01bh,000h,03dh,001h,000h,075h,003h,0e9h,02eh,0fch,03dh,002h,000h,075h,003h,0e9h	; c3e1  ..=..u....=..u..
	defb 0d0h,0fbh,03dh,008h,000h,075h,003h,0e9h,0c1h,0ffh,0e9h,0d2h,0ffh,03dh,00bh	; c3f1  ..=..u.......=.
