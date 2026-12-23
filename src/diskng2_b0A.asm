; ==========================================================================
; Disk NG 2 - Namcot (1990) - MSX - disquete - 0A: Dig Dug, primer sector
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x04000


; ----------------------------------------------------------------------
; DATOS cabecera_digdug: Ceros donde el cartucho lleva "AB"
;   0x4000..0x4002  (2 bytes)
DATA_cabecera_digdug:
	defb 000h,000h	; 4000

; ----------------------------------------------------------------------
; DATOS digdug_igual: Lo demas, byte a byte el cartucho
;   0x4002..0x4200  (510 bytes)
DATA_digdug_igual:
	defb 018h,040h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,008h,044h	; 4002  .@.............D
	defb 049h,047h,020h,044h,055h,047h,0cdh,038h,001h,0e6h,0cfh,04fh,0e6h,00ch,087h,087h	; 4012  IG DUG.8...O....
	defb 0b1h,0cdh,03bh,001h,021h,000h,0e0h,036h,000h,011h,001h,0e0h,001h,0ffh,00fh,0edh	; 4022  ....!..6........
	defb 0b0h,031h,000h,0f0h,03eh,007h,01eh,0bfh,0cdh,093h,000h,021h,000h,080h,001h,000h	; 4032  .1..>......!....
	defb 008h,0c5h,046h,0cdh,047h,000h,0c1h,023h,00ch,010h,0f6h,021h,0c9h,040h,011h,001h	; 4042  ..F.G..#...!.@..
	defb 0e0h,001h,003h,000h,0edh,0b0h,021h,0f8h,040h,006h,005h,0cdh,0b3h,040h,021h,000h	; 4052  ......!.@....@!.
	defb 03fh,03eh,0e0h,001h,080h,000h,0cdh,027h,081h,021h,040h,021h,011h,0cch,040h,006h	; 4062  ?>.....'.!@!..@.
	defb 008h,0cdh,039h,081h,031h,000h,0f0h,021h,000h,0e1h,011h,0d4h,040h,0cdh,066h,042h	; 4072  ..9.1..!....@.fB
	defb 021h,002h,0e1h,036h,0ffh,011h,020h,000h,019h,036h,0ffh,0afh,032h,011h,0e7h,03eh	; 4082  !..6.. ..6..2..>
	defb 0c3h,032h,09ah,0fdh,021h,00ch,041h,022h,09bh,0fdh,03eh,007h,01eh,0b8h,0cdh,093h	; 4092  .2..!.A"..>.....
	defb 000h,03eh,00fh,01eh,08fh,0cdh,093h,000h,001h,001h,0e2h,0cdh,047h,000h,0c3h,0b0h	; 40a2  .>..........G...
	defb 040h,0c5h,05eh,023h,056h,023h,04eh,023h,046h,023h,0e5h,021h,000h,000h,009h,0cdh	; 40b2  @.^#V#N#F#.!....
	defb 02ah,081h,0e1h,0c1h,010h,0ebh,0c9h,000h,020h,000h,011h,012h,025h,01ch,00ch,018h	; 40c2  *....... ...%...
	defb 01bh,00eh,0b3h,042h,0ceh,086h,0eah,051h,0a9h,047h,022h,049h,028h,049h,02eh,049h	; 40d2  ...B...Q.G"I(I.I
	defb 034h,049h,062h,04bh,068h,04bh,06eh,04bh,074h,04bh,04ah,04bh,050h,04bh,056h,04bh	; 40e2  4IbKhKnKtKJKPKVK
	defb 05ch,04bh,0f5h,054h,000h,000h,073h,097h,000h,018h,0f5h,09bh,080h,01dh,0f7h,09ch	; 40f2  \K.T..s.........
	defb 000h,01fh,083h,094h,000h,020h,008h,080h,080h,03fh,031h,000h,0f0h,0cdh,03eh,001h	; 4102  ..... ...?1...>.
	defb 001h,001h,0c2h,0cdh,047h,000h,03eh,007h,0cdh,041h,001h,011h,020h,0e7h,0cdh,075h	; 4112  ....G.>..A.. ..u
	defb 081h,0cbh,067h,028h,007h,03ah,011h,0e7h,02fh,032h,011h,0e7h,03ah,011h,0e7h,0a7h	; 4122  ..g(.:../2..:...
	defb 028h,00fh,03eh,008h,01eh,000h,006h,003h,0cdh,093h,000h,03ch,010h,0fah,0c3h,036h	; 4132  (.>........<...6
	defb 042h,021h,010h,0e7h,034h,021h,000h,03fh,011h,000h,0e6h,001h,004h,000h,0cdh,032h	; 4142  B!..4!.?.......2
	defb 081h,021h,004h,03fh,03ah,010h,0e7h,0cbh,047h,020h,00bh,011h,004h,0e6h,001h,07ch	; 4152  .!.?:...G .....|
	defb 000h,0cdh,032h,081h,018h,01ch,011h,07ch,0e6h,006h,01fh,0c5h,001h,004h,000h,0cdh	; 4162  ..2....|........
	defb 032h,081h,001h,004h,000h,009h,0e5h,0ebh,001h,008h,000h,0edh,042h,0ebh,0e1h,0c1h	; 4172  2...........B...
	defb 010h,0e9h,0cdh,07fh,042h,03ah,004h,0e7h,0a7h,028h,00dh,0afh,032h,028h,0e7h,032h	; 4182  ....B:...(..2(.2
	defb 029h,0e7h,032h,02dh,0e4h,0c3h,014h,042h,03eh,00eh,0cdh,096h,000h,032h,02ah,0e7h	; 4192  ).2-...B>....2*.
	defb 03eh,008h,0cdh,041h,001h,032h,02bh,0e7h,03eh,005h,0cdh,041h,001h,02fh,0e6h,0a0h	; 41a2  >..A.2+.>..A./..
	defb 007h,04fh,03ah,02bh,0e7h,02fh,0e6h,001h,0b1h,04fh,00fh,0b1h,0e6h,0c0h,00fh,00fh	; 41b2  .O:+./...O......
	defb 04fh,03ah,02ah,0e7h,02fh,0e6h,030h,0b1h,032h,029h,0e7h,02fh,011h,024h,0e7h,0cdh	; 41c2  O:*./.0.2)./.$..
	defb 075h,081h,032h,028h,0e7h,03ah,02ah,0e7h,02fh,0e6h,00fh,028h,00eh,0cbh,047h,020h	; 41d2  u.2(.:*./..(..G
	defb 028h,0cbh,04fh,020h,020h,0cbh,057h,020h,024h,018h,016h,03ah,02bh,0e7h,0cbh,07fh	; 41e2  (.O  .W $..:+...
	defb 028h,00fh,0cbh,077h,028h,00fh,0cbh,06fh,028h,00fh,0cbh,067h,028h,00fh	; 41f2  (..w(..o(..g(.
