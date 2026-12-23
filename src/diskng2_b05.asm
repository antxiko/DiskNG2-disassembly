; ==========================================================================
; Disk NG 2 - Namcot (1990) - MSX - disquete - 05: Pac-Man, primer sector
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x04000


; ----------------------------------------------------------------------
; DATOS cabecera_pacman: Ceros donde el cartucho lleva "AB"
;   0x4000..0x4002  (2 bytes)
DATA_cabecera_pacman:
	defb 000h,000h	; 4000

; ----------------------------------------------------------------------
; DATOS pacman_igual: Lo demas, byte a byte el cartucho
;   0x4002..0x4200  (510 bytes)
DATA_pacman_igual:
	defb 018h,040h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,050h	; 4002  .@.............P
	defb 041h,043h,020h,04dh,041h,04eh,021h,000h,0e0h,036h,000h,011h,001h,0e0h,001h,0ffh	; 4012  AC MAN!..6......
	defb 00fh,0edh,0b0h,031h,000h,0f0h,03eh,007h,01eh,0bfh,0cdh,093h,000h,021h,06ch,05eh	; 4022  ...1..>......!l^
	defb 001h,000h,008h,0c5h,046h,0cdh,047h,000h,0c1h,023h,00ch,010h,0f6h,021h,0a6h,042h	; 4032  ....F.G..#...!.B
	defb 011h,08dh,0e5h,001h,003h,000h,0edh,0b0h,021h,000h,03fh,006h,020h,0c5h,011h,0e9h	; 4042  ........!.?. ...
	defb 064h,001h,004h,000h,0cdh,073h,05bh,07dh,0c6h,004h,06fh,0c1h,010h,0efh,021h,000h	; 4052  d....s[}..o...!.
	defb 018h,006h,000h,0c5h,011h,0fbh,063h,001h,008h,000h,0cdh,073h,05bh,07dh,0c6h,008h	; 4062  ......c....s[}..
	defb 06fh,030h,001h,024h,0c1h,010h,0ech,021h,000h,018h,011h,0edh,064h,0cdh,06bh,05bh	; 4072  o0.$...!....d.k[
	defb 021h,088h,019h,011h,06fh,066h,006h,00ch,0c5h,001h,008h,000h,0cdh,073h,05bh,07dh	; 4082  !...of.......s[}
	defb 0c6h,010h,06fh,030h,001h,024h,0c1h,010h,0efh,021h,058h,01ah,011h,0cfh,066h,001h	; 4092  ..o0.$...!X...f.
	defb 008h,000h,0cdh,073h,05bh,021h,080h,01ah,011h,0d7h,066h,0cdh,06bh,05bh,021h,080h	; 40a2  ...s[!....f.k[!.
	defb 01dh,011h,099h,069h,006h,008h,0c5h,001h,008h,000h,0cdh,073h,05bh,07dh,0c6h,010h	; 40b2  ...i.......s[}..
	defb 06fh,0c1h,010h,0f2h,021h,000h,021h,011h,0fbh,063h,001h,008h,000h,0cdh,073h,05bh	; 40c2  o...!.!..c....s[
	defb 021h,080h,021h,011h,013h,062h,0cdh,06bh,05bh,021h,000h,022h,011h,037h,063h,0cdh	; 40d2  !.!..b.k[!.".7c.
	defb 06bh,05bh,021h,008h,022h,011h,065h,062h,0cdh,06bh,05bh,021h,000h,024h,011h,041h	; 40e2  k[!.".eb.k[!.$.A
	defb 063h,0cdh,06bh,05bh,021h,000h,025h,011h,02bh,064h,0cdh,06bh,05bh,021h,070h,021h	; 40f2  c.k[!.%.+d.k[!p!
	defb 011h,09dh,064h,0cdh,06bh,05bh,021h,000h,020h,011h,0d9h,066h,001h,040h,000h,0cdh	; 4102  ..d.k[!. ..f.@..
	defb 073h,05bh,021h,080h,020h,001h,020h,000h,0cdh,073h,05bh,021h,040h,020h,001h,020h	; 4112  s[!. . ..s[!@ .
	defb 000h,0cdh,073h,05bh,021h,0c0h,025h,001h,020h,000h,0cdh,073h,05bh,021h,0c0h,020h	; 4122  ..s[!.%. ..s[!.
	defb 001h,040h,000h,0cdh,073h,05bh,021h,080h,025h,001h,020h,000h,0cdh,073h,05bh,021h	; 4132  .@..s[!.%. ..s[!
	defb 0a0h,025h,011h,08dh,064h,001h,008h,000h,0cdh,073h,05bh,021h,000h,026h,011h,0a7h	; 4142  .%..d....s[!.&..
	defb 064h,0cdh,06bh,05bh,021h,000h,023h,011h,0bdh,042h,006h,00eh,0cdh,074h,042h,021h	; 4152  d.k[!.#..B...tB!
	defb 080h,023h,011h,0cbh,042h,006h,00eh,0cdh,074h,042h,021h,080h,03fh,011h,074h,05eh	; 4162  .#..B...tB!.?.t^
	defb 0cdh,06bh,05bh,031h,000h,0f0h,021h,000h,0e0h,011h,0a9h,042h,07dh,0c6h,01eh,077h	; 4172  .k[1..!....B}..w
	defb 02ch,074h,06fh,0ebh,07eh,04fh,023h,0b6h,028h,00ch,0ebh,071h,01ah,02ch,077h,013h	; 4182  ,to.~O#.(..q.,w.
	defb 02ch,020h,0e9h,024h,018h,0e6h,0afh,032h,090h,0e5h,03eh,0c3h,032h,09ah,0fdh,021h	; 4192  , .$...2..>.2..!
	defb 0beh,041h,022h,09bh,0fdh,03eh,007h,01eh,0b8h,0cdh,093h,000h,03eh,00fh,01eh,08fh	; 41a2  .A"..>......>...
	defb 0cdh,093h,000h,001h,001h,0e2h,0cdh,047h,000h,0c3h,0bbh,041h,031h,000h,0f0h,0cdh	; 41b2  .......G...A1...
	defb 03eh,001h,001h,001h,0c2h,0cdh,047h,000h,021h,0a1h,0e5h,011h,0a0h,0e5h,001h,003h	; 41c2  >.....G.!.......
	defb 000h,0edh,0b0h,03eh,007h,0cdh,041h,001h,032h,0a3h,0e5h,021h,0a2h,0e5h,0b6h,02fh	; 41d2  ...>..A.2..!.../
	defb 02dh,0a6h,02dh,0a6h,0cbh,067h,028h,007h,03ah,090h,0e5h,02fh,032h,090h,0e5h,03ah	; 41e2  -.-..g(.:../2..:
	defb 090h,0e5h,0a7h,028h,00fh,03eh,008h,01eh,000h,006h,003h,0cdh,093h,000h	; 41f2  ...(.>........
