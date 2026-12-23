; ==========================================================================
; Disk NG 2 - Namcot (1990) - MSX - disquete - 07: Mappy, primer sector
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x04000


; ----------------------------------------------------------------------
; DATOS cabecera_mappy: Ceros donde el cartucho lleva "AB"
;   0x4000..0x4002  (2 bytes)
DATA_cabecera_mappy:
	defb 000h,000h	; 4000

; ----------------------------------------------------------------------
; DATOS mappy_igual: Lo demas, byte a byte el cartucho
;   0x4002..0x4200  (510 bytes)
DATA_mappy_igual:
	defb 016h,040h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,002h,04dh	; 4002  .@.............M
	defb 041h,050h,050h,059h,031h,000h,0f0h,0cdh,086h,077h,03eh,0c3h,021h,0a6h,040h,032h	; 4012  APPY1....w>.!.@2
	defb 09ah,0fdh,022h,09bh,0fdh,0afh,021h,000h,0e0h,077h,011h,001h,0e0h,001h,000h,010h	; 4022  .."...!..w......
	defb 0edh,0b0h,0cdh,0dbh,062h,0cdh,0c3h,063h,0cdh,039h,062h,0cdh,0b9h,062h,0cdh,028h	; 4032  ....b..c.9b..b.(
	defb 06ah,0cdh,017h,078h,0cdh,0f2h,073h,0cdh,0cah,040h,021h,006h,0e0h,034h,07eh,01fh	; 4042  j..x..s..@!..4~.
	defb 038h,005h,021h,08eh,040h,018h,01ah,021h,098h,040h,018h,015h,021h,000h,000h,039h	; 4052  8.!.@..!.@..!..9
	defb 0ebh,02ah,002h,0e0h,073h,02ch,072h,02ah,004h,0e0h,07dh,0c6h,002h,06fh,030h,001h	; 4062  .*..s,r*..}..o0.
	defb 024h,022h,004h,0e0h,05eh,023h,056h,0ebh,07dh,0feh,0ffh,020h,006h,07ch,0feh,0ffh	; 4072  $"..^#V.}.. .|..
	defb 0cah,04ch,040h,022h,002h,0e0h,05eh,02ch,056h,0ebh,0f9h,0c9h,000h,0efh,020h,0efh	; 4082  .L@"..^,V..... .
	defb 040h,0efh,060h,0efh,0ffh,0ffh,000h,0efh,080h,0efh,0ffh,0ffh,001h,001h,0e2h,0cdh	; 4092  @.`.............
	defb 047h,000h,018h,0feh,031h,020h,0efh,0cdh,03eh,001h,001h,001h,0c2h,0cdh,047h,000h	; 40a2  G...1 ..>.....G.
	defb 03ah,001h,0e0h,03ch,032h,001h,0e0h,0cdh,09fh,077h,0cdh,0f8h,077h,0cdh,04fh,078h	; 40b2  :..<2....w..w.Ox
	defb 0cdh,097h,073h,0cdh,05eh,040h,018h,0d4h,011h,0e4h,040h,021h,000h,0efh,006h,005h	; 40c2  ..s.^@....@!....
	defb 07dh,0c6h,01eh,077h,02ch,074h,06fh,01ah,077h,013h,02ch,01ah,077h,013h,02ch,010h	; 40d2  }..w,to.w.,.w.,.
	defb 0efh,0c9h,09eh,040h,0dch,072h,0f3h,040h,0fah,05bh,034h,05dh,0cdh,05eh,040h,018h	; 40e2  ...@.r.@.[4].^@.
	defb 0fbh,03eh,001h,032h,006h,0f0h,0cdh,010h,076h,0cdh,0dbh,05bh,006h,005h,00eh,004h	; 40f2  .>.2....v..[....
	defb 0cdh,047h,000h,006h,03fh,00eh,003h,0cdh,047h,000h,0afh,032h,06eh,0e0h,0cdh,050h	; 4102  .G..?...G..2n..P
	defb 043h,03ah,00dh,0e7h,0e6h,030h,020h,006h,0cdh,05eh,040h,0c3h,013h,041h,006h,004h	; 4112  C:...0 ..^@..A..
	defb 00eh,004h,0cdh,047h,000h,006h,03eh,00eh,003h,0cdh,047h,000h,0afh,021h,000h,00ch	; 4122  ...G..>...G..!..
	defb 001h,000h,003h,0cdh,056h,000h,03eh,001h,032h,06eh,0e0h,03eh,003h,032h,043h,0e0h	; 4132  ....V.>.2n.>.2C.
	defb 03eh,001h,032h,044h,0e0h,032h,045h,0e0h,03eh,00bh,032h,051h,0e0h,03eh,0ffh,032h	; 4142  >.2D.2E.>.2Q.>.2
	defb 04dh,0e0h,032h,04eh,0e0h,032h,04fh,0e0h,032h,050h,0e0h,0afh,032h,03bh,0e0h,032h	; 4152  M.2N.2O.2P..2..2
	defb 03ch,0e0h,032h,042h,0e0h,0cdh,023h,076h,0cdh,0dbh,05bh,0cdh,05ch,05ch,0cdh,0a5h	; 4162  <.2B..#v..[.\\..
	defb 051h,0cdh,095h,05dh,0cdh,04ch,04ch,0cdh,02ah,054h,0cdh,073h,044h,0cdh,04ah,046h	; 4172  Q..].LL.*T.sD.JF
	defb 0cdh,011h,048h,0cdh,0fah,048h,0cdh,000h,060h,0cdh,045h,061h,0cdh,09ah,075h,0cdh	; 4182  ..H..H..`.Ea..u.
	defb 08ch,05eh,0cdh,0a3h,044h,0cdh,065h,060h,0cdh,068h,052h,0cdh,005h,04dh,0cdh,085h	; 4192  .^..D.e`.hR..M..
	defb 04fh,0cdh,0a4h,054h,0cdh,0a1h,076h,03eh,001h,032h,073h,0e0h,021h,030h,000h,022h	; 41a2  O..T..v>.2s.!0."
	defb 040h,0e0h,0cdh,0f3h,042h,03eh,001h,032h,008h,0f0h,032h,009h,0f0h,0afh,032h,008h	; 41b2  @...B>.2..2...2.
	defb 0f1h,032h,009h,0f1h,03ah,042h,0e0h,0b7h,0cah,0d3h,041h,0cdh,036h,043h,0c3h,016h	; 41c2  .2..:B....A.6C..
	defb 042h,03ah,03fh,0e0h,0b7h,020h,00bh,03eh,001h,032h,008h,0f0h,032h,009h,0f0h,0c3h	; 41d2  B:?.. .>.2..2...
	defb 0ech,041h,03eh,001h,032h,00ah,0f0h,032h,00bh,0f0h,032h,073h,0e0h,0cdh,08ch,05eh	; 41e2  .A>.2..2..2s...^
	defb 0cdh,0a3h,044h,0cdh,086h,046h,0cdh,040h,048h,0cdh,0bbh,049h,0cdh,065h	; 41f2  ..D..F.@H..I.e
