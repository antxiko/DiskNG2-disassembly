; ==========================================================================
; Disk NG 2 - Namcot (1990) - MSX - disquete - 0B: Rally-X, primer sector
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x04000


; ----------------------------------------------------------------------
; DATOS cabecera_rallyx: Ceros donde el cartucho lleva "AB"
;   0x4000..0x4002  (2 bytes)
DATA_cabecera_rallyx:
	defb 000h,000h	; 4000

; ----------------------------------------------------------------------
; DATOS rallyx_igual: Lo demas, byte a byte el cartucho
;   0x4002..0x4200  (510 bytes)
DATA_rallyx_igual:
	defb 024h,040h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,009h,06eh	; 4002  $@.............n
	defb 065h,077h,052h,041h,04ch,04ch,059h,058h,066h,06fh,072h,020h,04dh,053h,058h,020h	; 4012  ewRALLYXfor MSX
	defb 049h,049h,031h,080h,0f3h,0f3h,0cdh,00eh,04dh,021h,05bh,040h,03eh,0c3h,032h,09ah	; 4022  II1.....M![@>.2.
	defb 0fdh,022h,09bh,0fdh,021h,000h,0e0h,011h,001h,0e0h,001h,0ffh,006h,036h,000h,0edh	; 4032  ."..!........6..
	defb 0b0h,021h,073h,043h,022h,085h,0e0h,0cdh,05ah,065h,0cdh,0efh,054h,0cdh,0dch,068h	; 4042  .!sC"...Ze..T..h
	defb 0fbh,001h,001h,0e2h,0cdh,047h,000h,018h,0feh,031h,080h,0f3h,0cdh,03eh,001h,0cdh	; 4052  .....G...1...>..
	defb 0e0h,040h,03ah,0c8h,0e0h,0a7h,028h,006h,0cdh,0cbh,040h,0fbh,018h,0feh,021h,0b6h	; 4062  .@:...(...@...!.
	defb 0e0h,034h,07eh,01fh,030h,0d4h,03ah,0c6h,0e0h,01fh,038h,008h,001h,004h,003h,0cdh	; 4072  .4~.0.:...8.....
	defb 047h,000h,018h,006h,001h,004h,001h,0cdh,047h,000h,001h,001h,0c2h,0cdh,047h,000h	; 4082  G.......G.....G.
	defb 001h,002h,001h,03ah,08eh,0e0h,0a7h,028h,003h,001h,002h,005h,0cdh,047h,000h,021h	; 4092  ...:...(.....G.!
	defb 087h,0e0h,034h,021h,000h,0e0h,022h,094h,0e0h,011h,000h,007h,001h,080h,000h,0cdh	; 40a2  ..4!..".........
	defb 05ch,000h,02ah,085h,0e0h,0e9h,0e1h,022h,085h,0e0h,02ah,094h,0e0h,036h,0d0h,0c3h	; 40b2  \.*...."..*..6..
	defb 04fh,040h,0e1h,022h,085h,0e0h,0c3h,04fh,040h,03eh,008h,01eh,000h,0cdh,093h,000h	; 40c2  O@."...O@>......
	defb 03eh,009h,01eh,000h,0cdh,093h,000h,03eh,00ah,01eh,000h,0c3h,093h,000h,03ah,080h	; 40d2  >......>......:.
	defb 0e0h,0a7h,028h,018h,03eh,007h,0cdh,041h,001h,021h,0c7h,0e0h,017h,017h,017h,017h	; 40e2  ..(.>..A.!......
	defb 0cbh,016h,07eh,0e6h,00fh,0feh,00ch,0c0h,03ah,0c8h,0e0h,02fh,032h,0c8h,0e0h,0c9h	; 40f2  ..~.....:../2...
	defb 006h,018h,0c5h,0e5h,001h,017h,000h,03eh,040h,0cdh,056h,000h,0e1h,001h,020h,000h	; 4102  .......>@.V... .
	defb 009h,0c1h,010h,0eeh,0c9h,021h,000h,004h,0cdh,002h,041h,021h,000h,014h,0cdh,002h	; 4112  .....!....A!....
	defb 041h,021h,000h,00ch,001h,000h,001h,0afh,0cdh,056h,000h,021h,000h,01ch,001h,000h	; 4122  A!.......V.!....
	defb 001h,0afh,0cdh,056h,000h,021h,0b3h,042h,011h,000h,00dh,001h,080h,000h,0cdh,05ch	; 4132  ...V.!.B.......\
	defb 000h,021h,0b3h,042h,011h,000h,01dh,001h,080h,000h,0cdh,05ch,000h,021h,0b3h,042h	; 4142  .!.B.......\.!.B
	defb 011h,080h,00dh,001h,080h,000h,0cdh,05ch,000h,021h,0b3h,042h,011h,080h,01dh,001h	; 4152  .......\.!.B....
	defb 080h,000h,0cdh,05ch,000h,021h,0b3h,042h,011h,000h,00eh,001h,080h,000h,0cdh,05ch	; 4162  ...\.!.B.......\
	defb 000h,021h,0b3h,042h,011h,000h,01eh,001h,080h,000h,0cdh,05ch,000h,021h,0b3h,042h	; 4172  .!.B.......\.!.B
	defb 011h,080h,00eh,001h,080h,000h,0cdh,05ch,000h,021h,0b3h,042h,011h,080h,01eh,001h	; 4182  .......\.!.B....
	defb 080h,000h,0cdh,05ch,000h,021h,0d3h,041h,011h,000h,00fh,001h,000h,001h,0cdh,05ch	; 4192  ...\.!.A.......\
	defb 000h,021h,0d3h,041h,011h,000h,01fh,001h,000h,001h,0cdh,05ch,000h,021h,033h,043h	; 41a2  .!.A.......\.!3C
	defb 03ah,0b0h,0e0h,01fh,01fh,0e6h,003h,028h,00fh,021h,043h,043h,03dh,028h,009h,021h	; 41b2  :......(.!CC=(.!
	defb 053h,043h,03dh,028h,003h,021h,063h,043h,011h,090h,007h,001h,010h,000h,0c3h,05ch	; 41c2  SC=(.!cC.......\
	defb 000h,000h,001h,001h,001h,001h,001h,001h,000h,000h,003h,003h,003h,003h,003h,003h	; 41d2  ................
	defb 000h,000h,007h,007h,007h,007h,007h,007h,000h,000h,00fh,00fh,00fh,00fh,00fh,00fh	; 41e2  ................
	defb 000h,000h,01fh,01fh,01fh,01fh,01fh,01fh,000h,000h,03fh,03fh,03fh,03fh	; 41f2  ..........????
