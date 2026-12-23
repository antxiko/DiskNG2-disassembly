; ==========================================================================
; Disk NG 2 - Namcot (1990) - MSX - disquete - 06: Galaxian, primer sector
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x04000


; ----------------------------------------------------------------------
; DATOS cabecera_galaxian: La cabecera del cartucho sin la marca "AB", con su
;   INIT
;   0x4000..0x4010  (16 bytes)
DATA_cabecera_galaxian:
	defb 000h,000h,010h,040h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4000  ...@............

; ======================================================================
; CODIGO 0x4010..0x4013  (3 bytes)
; ======================================================================


galaxian_init:		; INIT. La pila, en 0xFFFF: lo primero que se apila va a 0xFFFE y 0xFFFD. En el cartucho es 0x0000, y lo primero cae en 0xFFFF, el registro de las subranuras
	ld sp,0ffffh		;4010   ; la pila (0x0000 en el cartucho)

; ----------------------------------------------------------------------
; DATOS galaxian_igual: Byte a byte el cartucho
;   0x4013..0x4044  (49 bytes)
DATA_galaxian_igual:
	defb 0f3h,0cdh,003h,047h,0cdh,0c3h,05ch,021h,044h,040h,03eh,0c3h,032h,09ah,0fdh,022h	; 4013  ...G..\!D@>.2.."
	defb 09bh,0fdh,021h,000h,0e0h,011h,001h,0e0h,001h,0ffh,00fh,036h,000h,0edh,0b0h,021h	; 4023  ..!........6...!
	defb 0eeh,040h,022h,000h,0e0h,0fbh,001h,001h,0e2h,0cdh,047h,000h,0cdh,0deh,05ch,018h	; 4033  .@".......G...\.
	defb 0feh	; 4043

; ======================================================================
; CODIGO 0x4044..0x4047  (3 bytes)
; ======================================================================


galaxian_cuadro:		; La interrupcion del juego empieza pila nueva en cada cuadro
	ld sp,0ffffh		;4044   ; la pila (0x0000 en el cartucho)

; ----------------------------------------------------------------------
; DATOS galaxian_igual_2: Desde aqui, byte a byte el cartucho
;   0x4047..0x4200  (441 bytes)
DATA_galaxian_igual_2:
	defb 0cdh,03eh,001h,001h,001h,0c2h,0cdh,047h,000h,021h,003h,0e0h,034h,0cdh,0b7h,040h	; 4047  .>.....G.!..4..@
	defb 03ah,09ch,0e0h,0a7h,020h,0dbh,021h,000h,0e2h,011h,000h,0eah,006h,03ah,07eh,0feh	; 4057  :... .!......:~.
	defb 006h,0dah,086h,040h,07dh,0c6h,005h,06fh,07eh,012h,013h,07dh,0c6h,004h,06fh,07eh	; 4067  ...@}..o~..}..o~
	defb 012h,013h,023h,023h,07eh,012h,013h,023h,07eh,012h,013h,07dh,0e6h,0e0h,06fh,078h	; 4077  ..##~..#~..}..ox
	defb 001h,020h,000h,009h,047h,010h,0d7h,03eh,0d0h,012h,021h,000h,0eah,011h,000h,03ch	; 4087  . ..G..>..!....<
	defb 001h,080h,000h,0cdh,05ch,000h,0cdh,0ddh,048h,0cdh,06ah,04ah,02ah,000h,0e0h,0e9h	; 4097  ....\...H.jJ*...
	defb 0e1h,022h,000h,0e0h,0cdh,092h,058h,0cdh,041h,059h,0cdh,09ah,051h,0c3h,038h,040h	; 40a7  ."....X.AY..Q.8@
	defb 03eh,007h,0cdh,041h,001h,01fh,0e6h,008h,04fh,021h,09dh,0e0h,07eh,01fh,0e6h,007h	; 40b7  >..A....O!..~...
	defb 0b1h,077h,0feh,00ch,0c0h,03ah,048h,0e0h,0a7h,028h,00eh,0afh,032h,048h,0e0h,05fh	; 40c7  .w...:H..(..2H._
	defb 03ch,032h,09ch,0e0h,03eh,009h,0c3h,093h,000h,03ah,09ch,0e0h,0a7h,0c8h,0afh,032h	; 40d7  <2..>....:.....2
	defb 09ch,0e0h,03ch,032h,048h,0e0h,0c9h,0cdh,098h,043h,0afh,032h,06ah,0e0h,032h,06ch	; 40e7  ..<2H....C.2j.2l
	defb 0e0h,03eh,005h,032h,06bh,0e0h,0c3h,06fh,041h,010h,00ah,016h,00eh,024h,018h,01fh	; 40f7  .>.2k..oA....$..
	defb 00eh,01bh,019h,01eh,01ch,011h,024h,01ch,019h,00ah,00ch,00eh,024h,014h,00eh,022h	; 4107  ......$.....$.."
	defb 011h,012h,026h,01ch,00ch,018h,01bh,00eh,01ch,00ch,018h,01bh,00eh,028h,029h,02ah	; 4117  ..&..........()*
	defb 02bh,02ch,02dh,02eh,02fh,027h,024h,001h,009h,007h,009h,024h,001h,009h,008h,004h	; 4127  +,-./'$....$....
	defb 024h,017h,00ah,016h,00ch,018h,024h,015h,01dh,00dh,025h,00ah,015h,015h,024h,01bh	; 4137  $.....$...%...$.
	defb 012h,010h,011h,01dh,01ch,024h,01bh,00eh,01ch,00eh,01bh,01fh,00eh,00dh,021h,000h	; 4147  .....$........!.
	defb 041h,011h,0a8h,039h,001h,009h,000h,0cdh,05ch,000h,03eh,06ah,032h,003h,0e0h,0cdh	; 4157  A..9....\.>j2...
	defb 0a7h,040h,03ah,003h,0e0h,0a7h,020h,0f7h,0afh,032h,048h,0e0h,0cdh,098h,043h,021h	; 4167  .@:... ..2H...C!
	defb 017h,041h,011h,031h,038h,001h,008h,000h,0cdh,05ch,000h,021h,01fh,041h,011h,026h	; 4177  .A.18....\.!.A.&
	defb 038h,001h,005h,000h,0cdh,05ch,000h,021h,06ah,0e0h,0cdh,0bah,05bh,021h,073h,0e0h	; 4187  8....\.!j...[!s.
	defb 011h,052h,038h,001h,006h,000h,0cdh,05ch,000h,021h,06dh,0e0h,0cdh,0bah,05bh,021h	; 4197  .R8....\.!m...[!
	defb 073h,0e0h,011h,045h,038h,001h,006h,000h,0cdh,05ch,000h,021h,000h,0eah,03eh,080h	; 41a7  s..E8....\.!..>.
	defb 077h,023h,03ch,020h,0fbh,021h,000h,0eah,011h,0a0h,038h,001h,080h,000h,0cdh,05ch	; 41b7  w#< .!....8....\
	defb 000h,021h,009h,041h,011h,088h,039h,001h,00eh,000h,0cdh,05ch,000h,021h,024h,041h	; 41c7  .!.A..9....\.!$A
	defb 011h,0ebh,039h,001h,008h,000h,0cdh,05ch,000h,021h,02ch,041h,011h,064h,03ah,001h	; 41d7  ..9....\.!,A.d:.
	defb 016h,000h,0cdh,05ch,000h,021h,042h,041h,011h,0a6h,03ah,001h,013h,000h,0cdh,05ch	; 41e7  ...\.!BA..:....\
	defb 000h,0cdh,0a7h,040h,0cdh,00ch,059h,07bh,02fh	; 41f7  ...@..Y{/
