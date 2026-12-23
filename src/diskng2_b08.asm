; ==========================================================================
; Disk NG 2 - Namcot (1990) - MSX - disquete - 08: Mappy, el sector del sonido
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x07800


; ----------------------------------------------------------------------
; DATOS mappy_igual_1: Byte a byte el cartucho
;   0x7800..0x7868  (104 bytes)
DATA_mappy_igual_1:
	defb 041h,001h,077h,00ch,02ch,010h,0f7h,01eh,08fh,03eh,00fh,0cdh,093h,000h,03eh,00eh	; 7800  A.w.,....>....>.
	defb 0cdh,096h,000h,032h,010h,0e0h,0c9h,021h,000h,0f0h,011h,001h,0f0h,001h,0afh,001h	; 7810  ...2...!........
	defb 0afh,077h,0edh,0b0h,03eh,0b8h,032h,0abh,0f1h,05fh,03eh,007h,0cdh,093h,000h,01eh	; 7820  .w..>.2.._>.....
	defb 000h,03eh,006h,0cdh,093h,000h,021h,041h,07ah,006h,000h,07eh,023h,0feh,0ffh,020h	; 7830  .>....!Az..~#..
	defb 005h,07eh,0feh,0ffh,028h,004h,023h,004h,018h,0f1h,078h,032h,0ach,0f1h,0c9h,0cdh	; 7840  .~..(.#...x2....
	defb 068h,078h,0cdh,0adh,078h,021h,000h,0f0h,0e5h,0cdh,0b8h,078h,0e1h,02ch,03ah,0ach	; 7850  hx..x!.....x.,:.
	defb 0f1h,0bdh,020h,0f4h,0cdh,00ah,07ah,0c9h	; 7860  .. ...z.

; ======================================================================
; CODIGO 0x7868..0x78ad  (69 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL SONIDO DE MAPPY, CON LOS VOLUMENES POR EL ANADIDO =====
; ----------------------------------------------------------------------
mappy_sonido_al_psg:		; Los tres canales de 0xF1A0 (tono bajo, tono alto, volumen) al PSG. Los tres volumenes pasan por 0x8000, y en el cartucho van directos a WRTPSG
	ld hl,0f1a0h		;7868   ; el canal A
	ld e,(hl)			;786b   ; el tono bajo...
	xor a			;786c   ; R0
	call 00093h		;786d   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	inc l			;7870   ; el siguiente
	ld e,(hl)			;7871   ; el alto
	ld a,001h		;7872   ; R1
	call 00093h		;7874   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	inc l			;7877   ; el siguiente
	ld e,(hl)			;7878   ; el volumen
	ld a,008h		;7879   ; R8
	call 08000h		;787b   ; por el anadido (0x0093 en el cartucho)
	ld hl,0f1a3h		;787e   ; el canal B
	ld e,(hl)			;7881   ; el tono bajo...
	ld a,002h		;7882   ; R2
	call 00093h		;7884   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	inc l			;7887   ; el siguiente
	ld e,(hl)			;7888   ; el alto
	ld a,003h		;7889   ; R3
	call 00093h		;788b   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	inc l			;788e   ; el siguiente
	ld e,(hl)			;788f   ; el volumen
	ld a,009h		;7890   ; R9
	call 08000h		;7892   ; por el anadido (0x0093 en el cartucho)
	ld hl,0f1a6h		;7895   ; el canal C
	ld e,(hl)			;7898   ; el tono bajo...
	ld a,004h		;7899   ; R4
	call 00093h		;789b   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	inc l			;789e   ; el siguiente
	ld e,(hl)			;789f   ; el alto
	ld a,005h		;78a0   ; R5
	call 00093h		;78a2   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	inc l			;78a5   ; el siguiente
	ld e,(hl)			;78a6   ; el volumen
	ld a,00ah		;78a7   ; R10
	call 08000h		;78a9   ; por el anadido (0x0093 en el cartucho)
	ret			;78ac

; ----------------------------------------------------------------------
; DATOS mappy_igual_2: Byte a byte el cartucho
;   0x78ad..0x7a00  (339 bytes)
DATA_mappy_igual_2:
	defb 0afh,032h,0a2h,0f1h,032h,0a5h,0f1h,032h,0a8h,0f1h,0c9h,07eh,01fh,0d2h,0f3h,078h	; 78ad  .2..2..2...~...x
	defb 01fh,038h,00bh,024h,07eh,025h,0b7h,028h,005h,036h,000h,0c3h,0f3h,078h,036h,000h	; 78bd  .8.$~%.(.6...x6.
	defb 024h,036h,001h,0ebh,07bh,087h,021h,041h,07ah,085h,06fh,030h,001h,024h,015h,07bh	; 78cd  $6..{.!Az.o0.$.{
	defb 0c6h,080h,05fh,07eh,012h,023h,07bh,0c6h,020h,05fh,07eh,012h,0ebh,07dh,0d6h,080h	; 78dd  .._~.#{. _~..}..
	defb 06fh,036h,000h,0d6h,020h,06fh,024h,07eh,0b7h,0c8h,025h,07dh,0c6h,020h,06fh,07eh	; 78ed  o6.. o$~..%}. o~
	defb 0b7h,028h,009h,03dh,077h,07dh,0c6h,020h,06fh,0c3h,0ddh,079h,07dh,0c6h,060h,06fh	; 78fd  .(.=w}. o..y}.`o
	defb 0cdh,012h,079h,018h,013h,0d5h,05eh,07dh,0c6h,020h,06fh,056h,01ah,0f5h,013h,072h	; 790d  ..y...^}. oV...r
	defb 07dh,0d6h,020h,06fh,073h,0f1h,0d1h,0c9h,0feh,0f0h,038h,056h,0feh,0ffh,028h,036h	; 791d  }. os.....8V..(6
	defb 0feh,0feh,028h,009h,0feh,0fdh,028h,013h,0feh,0fch,028h,032h,0c9h,0cdh,012h,079h	; 792d  ..(...(...(2...y
	defb 047h,024h,07dh,0d6h,060h,06fh,070h,025h,0c3h,009h,079h,0cdh,012h,079h,05fh,0cdh	; 793d  G$}.`op%..y..y_.
	defb 012h,079h,057h,024h,07dh,0d6h,040h,06fh,073h,07dh,0c6h,020h,06fh,072h,025h,07dh	; 794d  .yW$}.@os}. or%}
	defb 0d6h,040h,06fh,0c3h,009h,079h,024h,07dh,0d6h,080h,06fh,036h,000h,0c9h,0cdh,012h	; 795d  .@o..y$}..o6....
	defb 079h,05fh,0cdh,012h,079h,057h,073h,07dh,0c6h,020h,06fh,072h,0d6h,080h,06fh,0c3h	; 796d  y_..yWs}. or..o.
	defb 009h,079h,0f5h,0e6h,003h,03ch,047h,024h,07dh,0d6h,060h,06fh,04eh,0afh,081h,010h	; 797d  .y...<G$}.`oN...
	defb 0fdh,025h,03dh,077h,0f1h,0e6h,0fch,0feh,0ech,0cah,0cch,079h,00fh,0ebh,021h,071h	; 798d  .%=w.......y..!q
	defb 07ah,085h,06fh,030h,001h,024h,04eh,023h,046h,0cbh,021h,0cbh,010h,07bh,0c6h,0a0h	; 799d  z.o0.$N#F.!..{..
	defb 05fh,079h,012h,07bh,0c6h,020h,05fh,078h,012h,0ebh,024h,07dh,0d6h,0a0h,06fh,05eh	; 79ad  _y.{. _x..$}..o^
	defb 07dh,0c6h,020h,06fh,056h,025h,072h,07dh,0d6h,020h,06fh,073h,0c3h,0ddh,079h,07dh	; 79bd  }. oV%r}. os..y}
	defb 0c6h,020h,06fh,011h,06fh,07ah,073h,07dh,0c6h,020h,06fh,072h,07dh,0d6h,020h,06fh	; 79cd  . o.ozs}. or}. o
	defb 05eh,07dh,0c6h,020h,06fh,056h,01ah,0feh,010h,028h,012h,0feh,011h,028h,00fh,047h	; 79dd  ^}. oV...(...(.G
	defb 013h,072h,07dh,0d6h,020h,06fh,073h,024h,07dh,0c6h,040h,06fh,070h,0c9h,024h,07dh	; 79ed  .r}. os$}.@op.$}
	defb 04fh,0d6h,020h	; 79fd
