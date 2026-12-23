; ==========================================================================
; Disk NG 2 - Namcot (1990) - MSX - disquete - 00: sector de arranque
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x0c000


; ----------------------------------------------------------------------
; DATOS cabecera: Salto de PC (EB FE 90), "MSX IPL1" y los datos de un disco
;   de 720 KB: 512 bytes por sector, 2 por grupo, 2 FAT, 112 entradas de
;   directorio, 1440 sectores
;   0xc000..0xc01e  (30 bytes)

; ----------------------------------------------------------------------
; ===== CABECERA DEL SECTOR (el disco lo carga en 0xC000) =====
; ----------------------------------------------------------------------
DATA_cabecera:
	defb 0ebh,0feh,090h,04dh,053h,058h,020h,049h,050h,04ch,031h,000h,002h,002h,001h,000h	; c000  ...MSX IPL1.....
	defb 002h,070h,000h,0a0h,005h,0f9h,003h,000h,009h,000h,002h,000h,000h,000h	; c010  .p............

; ======================================================================
; CODIGO 0xc01e..0xc036  (24 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== PRIMER ARRANQUE =====
; ----------------------------------------------------------------------
arranque:		; El disco llama aqui dos veces: la primera sin acarreo, y se vuelve; la segunda con acarreo, y sigue. Lee el sector 1438 en 0xC200 y salta alli
	ret nc			;c01e   ; la primera vez no toca nada
	ld a,0c3h		;c01f   ; `jp`
	ld hl,0f37dh		;c021   ; el BDOS
	ld (0dc00h),a		;c024   ; 0xDC00: jp 0xF37D
	ld (0dc01h),hl		;c027   ; su direccion
	ld hl,0dc00h		;c02a   ; 0xDA00 salta a 0xDC00...
	ld (0da00h),a		;c02d   ; 0xDA00: jp 0xDC00
	ld (0da01h),hl		;c030   ; ...y ese, al BDOS: por aqui llaman los dos arranques y el cargador
	ld sp,hl			;c033   ; la pila, debajo de 0xDC00
	jr $+18		;c034   ; por encima de la busca de RAM: la hace el segundo arranque

; ----------------------------------------------------------------------
; DATOS ram_saltada: Lo que queda de la busca de RAM del segundo arranque
;   (0xC234): el `jr` de 0xC034 pisa los dos primeros bytes de su `ld
;   hl,0x4000`
;   0xc036..0xc046  (16 bytes)
DATA_ram_saltada:
	defb 040h,0cdh,072h,0c0h,0cdh,024h,000h,021h,000h,080h,0cdh,072h,0c0h,0cdh,024h,000h	; c036  @.r..$.!...r..$.

; ======================================================================
; CODIGO 0xc046..0xc05f  (25 bytes)
; ======================================================================


lee_segundo:		; El sector 1438 a 0xC200
	ld de,0c200h		;c046   ; a donde: 0xC200
	ld c,01ah		;c049   ; funcion 0x1A: donde se deja lo que se lee
	call 0da00h		;c04b   ; BDOS
	ld de,0059eh		;c04e   ; el sector 1438, el penultimo del disco
	ld hl,00100h		;c051   ; H = 1 sector, L = unidad 0
	ld c,02fh		;c054   ; funcion 0x2F: leer sectores
	call 0da00h		;c056   ; BDOS
	or a			;c059   ; ha fallado?
	jr nz,$+13		;c05a   ; si
	jp 0c200h		;c05c   ; al segundo arranque

; ----------------------------------------------------------------------
; DATOS cola_vieja: Lo que quedo de la cola del segundo arranque (0xC25F):
;   ENASLT y `jp 0x4000`, a los que ya no se llega
;   0xc05f..0xc067  (8 bytes)
DATA_cola_vieja:
	defb 026h,000h,0cdh,024h,000h,0c3h,000h,040h	; c05f  &..$...@

; ======================================================================
; CODIGO 0xc067..0xc072  (11 bytes)
; ======================================================================


fallo:		; Escribe "Boot Error!! Please Reset" y se para
	ld de,0c096h		;c067   ; el mensaje
	ld c,009h		;c06a   ; funcion 9: escribir hasta un "$"
	call 0f37dh		;c06c   ; el BDOS
	di			;c06f   ; sin interrupciones
fallo_C070:
	jr fallo_C070		;c070   ; y aqui se queda

; ----------------------------------------------------------------------
; DATOS busca_ram_sin_usar: La misma busca de RAM del segundo arranque
;   (0xC272); aqui no la llama nadie
;   0xc072..0xc096  (36 bytes)
DATA_busca_ram_sin_usar:
	defb 03eh,000h,01eh,057h,016h,090h,0e5h,0d5h,0f5h,0cdh,014h,000h,0f1h,0d1h,0e1h,0e5h	; c072  >..W............
	defb 0d5h,0f5h,0cdh,00ch,000h,0feh,057h,028h,007h,0f1h,0d1h,0e1h,03ch,015h,020h,0e6h	; c082  ......W(....<. .
	defb 0f1h,0d1h,0e1h,0c9h	; c092

; ----------------------------------------------------------------------
; DATOS texto_fallo: "Boot Error!! Please Reset" y salto de linea, sin el "$"
;   que pide la funcion 9
;   0xc096..0xc0b1  (27 bytes)
DATA_texto_fallo:
	defb 042h,06fh,06fh,074h,020h,045h,072h,072h,06fh,072h,021h,021h,020h,050h,06ch,065h	; c096  Boot Error!! Ple
	defb 061h,073h,065h,020h,052h,065h,073h,065h,074h,00dh,00ah	; c0a6  ase Reset..

; ----------------------------------------------------------------------
; DATOS resto_format_0: 335 bytes de codigo 8086, del FORMAT de MS-DOS que
;   formateo el disco
;   0xc0b1..0xc200  (335 bytes)
DATA_resto_format_0:
	defb 02ah,07eh,004h,0c7h,007h,003h,000h,0e9h,007h,000h,08bh,05eh,004h,0c7h,007h,000h	; c0b1  *~.........^....
	defb 000h,08bh,05eh,00ah,08bh,076h,0f4h,0b1h,005h,0d3h,0e6h,080h,088h,000h,001h,080h	; c0c1  ..^..v..........
	defb 0e9h,044h,000h,08bh,05eh,00ah,08bh,076h,0f4h,0b1h,005h,0d3h,0e6h,080h,0a0h,000h	; c0d1  .D..^..v........
	defb 001h,070h,0ffh,036h,09ch,065h,0b8h,032h,000h,0f7h,06eh,0eeh,003h,046h,008h,005h	; c0e1  .p.6.e.2..n..F..
	defb 02ch,000h,050h,0e8h,084h,02fh,083h,0c4h,004h,0b8h,019h,065h,050h,0b8h,032h,000h	; c0f1  ,.P../.....eP.2.
	defb 0f7h,06eh,0eeh,003h,046h,008h,005h,031h,000h,050h,0e8h,06dh,02fh,083h,0c4h,004h	; c101  .n..F..1.P.m/...
	defb 08bh,05eh,004h,0c7h,007h,000h,000h,0e9h,044h,000h,08bh,05eh,00ah,08bh,076h,0f4h	; c111  .^......D..^..v.
	defb 0b1h,005h,0d3h,0e6h,080h,0a0h,000h,001h,070h,0ffh,036h,09ch,065h,0b8h,032h,000h	; c121  ........p.6.e.2.
	defb 0f7h,06eh,0eeh,003h,046h,008h,005h,02ch,000h,050h,0e8h,03dh,02fh,083h,0c4h,004h	; c131  .n..F..,.P.=/...
	defb 0b8h,01ch,065h,050h,0b8h,032h,000h,0f7h,06eh,0eeh,003h,046h,008h,005h,031h,000h	; c141  ..eP.2..n..F..1.
	defb 050h,0e8h,026h,02fh,083h,0c4h,004h,08bh,05eh,004h,0c7h,007h,000h,000h,0ffh,076h	; c151  P.&/....^......v
	defb 016h,0ffh,076h,00ah,0e8h,0c5h,02bh,083h,0c4h,004h,0ffh,046h,0eeh,0e9h,0d0h,0fdh	; c161  ..v...+....F....
	defb 0e9h,0adh,000h,0b8h,01fh,065h,050h,0b8h,032h,000h,08bh,05eh,00ch,0f7h,02fh,003h	; c171  .....eP.2..^../.
	defb 046h,008h,005h,031h,000h,050h,0e8h,0bch,02eh,083h,0c4h,004h,03dh,000h,000h,074h	; c181  F..1.P......=..t
	defb 003h,0e9h,00ah,000h,08bh,05eh,004h,0c7h,007h,000h,000h,0e9h,01ah,000h,083h,07eh	; c191  .....^.........~
	defb 0f6h,001h,074h,003h,0e9h,00ah,000h,08bh,05eh,004h,0c7h,007h,003h,000h,0e9h,007h	; c1a1  ..t.....^.......
	defb 000h,08bh,05eh,004h,0c7h,007h,000h,000h,0e9h,065h,000h,08bh,05eh,004h,0c7h,007h	; c1b1  ..^......e..^...
	defb 001h,000h,0e9h,05bh,000h,08bh,05eh,004h,0c7h,007h,006h,000h,0e9h,051h,000h,0e9h	; c1c1  ...[..^......Q..
	defb 04eh,000h,0e9h,04bh,000h,03dh,00ah,000h,075h,003h,0e9h,0cdh,0fch,07eh,003h,0e9h	; c1d1  N..K.=..u....~..
	defb 01bh,000h,03dh,001h,000h,075h,003h,0e9h,02eh,0fch,03dh,002h,000h,075h,003h,0e9h	; c1e1  ..=..u....=..u..
	defb 0d0h,0fbh,03dh,008h,000h,075h,003h,0e9h,0c1h,0ffh,0e9h,0d2h,0ffh,03dh,00bh	; c1f1  ..=..u.......=.
