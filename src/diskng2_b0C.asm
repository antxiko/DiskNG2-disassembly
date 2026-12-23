; ==========================================================================
; Disk NG 2 - Namcot (1990) - MSX - disquete - 0C: SHM, primer sector
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x04000


; ----------------------------------------------------------------------
; DATOS shm_igual: Igual que en el desensamblado de SHM, que sale de este
;   disco: aqui si esta la marca "AB"
;   0x4000..0x4200  (512 bytes)
DATA_shm_igual:
	defb 041h,042h,010h,040h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4000  AB.@............
	defb 0f3h,031h,000h,0f0h,021h,000h,0c8h,054h,05dh,013h,001h,0ffh,017h,036h,000h,0edh	; 4010  .1..!..T]....6..
	defb 0b0h,02ah,09ah,0fdh,022h,013h,0cdh,02ah,09ch,0fdh,022h,015h,0cdh,021h,0f1h,0c3h	; 4020  .*.."..*.."..!..
	defb 022h,09ah,0fdh,021h,041h,071h,022h,09ch,0fdh,0fbh,0cdh,040h,040h,0c3h,074h,049h	; 4030  "..!Aq"....@@.tI
	defb 03eh,0a2h,032h,0e0h,0f3h,021h,074h,040h,001h,000h,008h,0c5h,046h,0cdh,047h,000h	; 4040  >.2..!t@....F.G.
	defb 0c1h,023h,00ch,010h,0f6h,021h,020h,044h,022h,01dh,0c8h,0cdh,00dh,044h,03eh,0e0h	; 4050  .#...! D"....D>.
	defb 0cdh,03dh,043h,0cdh,07ch,040h,0cdh,002h,045h,021h,000h,018h,03eh,02bh,001h,000h	; 4060  .=C.|@..E!..>+..
	defb 003h,0c3h,056h,000h,002h,0a2h,006h,0ffh,003h,038h,007h,000h,021h,04eh,09eh,001h	; 4070  ..V......8..!N..
	defb 080h,001h,011h,000h,000h,0e5h,0c5h,0cdh,05ch,000h,0c1h,0e1h,011h,000h,008h,0e5h	; 4080  ........\.......
	defb 0c5h,0cdh,05ch,000h,0c1h,0e1h,011h,000h,010h,0cdh,05ch,000h,021h,000h,020h,03eh	; 4090  ..\.......\.!. >
	defb 0f0h,001h,000h,018h,0cdh,056h,000h,018h,000h,021h,0b6h,0a8h,001h,050h,000h,011h	; 40a0  .....V...!...P..
	defb 080h,001h,0c5h,0cdh,05ch,000h,0c1h,021h,080h,021h,03eh,0e0h,0c5h,0cdh,056h,000h	; 40b0  ....\..!.!>...V.
	defb 0c1h,021h,006h,0a9h,001h,008h,001h,011h,0d0h,001h,0cdh,05ch,000h,011h,01eh,0abh	; 40c0  .!.........\....
	defb 021h,0d0h,021h,0cdh,018h,048h,021h,0b6h,0a8h,001h,050h,000h,011h,080h,009h,0c5h	; 40d0  !.!..H!...P.....
	defb 0cdh,05ch,000h,0c1h,021h,080h,029h,03eh,0e0h,0c5h,0cdh,056h,000h,0c1h,021h,006h	; 40e0  .\..!.)>...V..!.
	defb 0a9h,001h,008h,001h,011h,0d0h,009h,0cdh,05ch,000h,011h,037h,0abh,021h,0d0h,029h	; 40f0  ........\..7.!.)
	defb 0cdh,018h,048h,021h,00eh,0aah,001h,050h,000h,011h,080h,011h,0c5h,0cdh,05ch,000h	; 4100  ..H!...P......\.
	defb 0c1h,021h,080h,031h,03eh,0e0h,0c5h,0cdh,056h,000h,0c1h,021h,05eh,0aah,001h,020h	; 4110  .!.1>...V..!^..
	defb 000h,011h,0d0h,011h,0cdh,05ch,000h,011h,05ch,0abh,021h,0d0h,031h,0cdh,018h,048h	; 4120  .....\..\.!.1..H
	defb 0c9h,03ah,08ch,0c8h,03dh,020h,005h,0cdh,044h,000h,018h,003h,0cdh,041h,000h,0c9h	; 4130  .:..= ..D....A..
	defb 0e3h,0f5h,07eh,023h,032h,004h,0c8h,0f1h,0e3h,0c9h,0e3h,0d5h,05eh,023h,056h,023h	; 4140  ..~#2.......^#V#
	defb 0edh,053h,005h,0c8h,0d1h,0e3h,0c9h,00eh,000h,018h,004h,00eh,000h,0c6h,030h,0f5h	; 4150  .S............0.
	defb 0e5h,0d5h,02ah,005h,0c8h,026h,000h,0cdh,02fh,044h,011h,000h,018h,019h,0edh,05bh	; 4160  ..*..&../D.....[
	defb 006h,0c8h,016h,000h,019h,0feh,020h,020h,006h,00ch,00dh,020h,002h,03eh,05bh,0d6h	; 4170  ......  ... .>[.
	defb 030h,0cdh,04dh,000h,021h,006h,0c8h,034h,0d1h,0e1h,0f1h,0c9h,0e6h,00fh,0feh,00ah	; 4180  0.M.!..4........
	defb 038h,002h,0c6h,007h,0c6h,030h,0cdh,057h,041h,0c9h,04eh,041h,04dh,043h,04fh,054h	; 4190  8....0.WA.NAMCOT
	defb 020h,020h,088h,013h,04eh,041h,04dh,043h,04fh,054h,020h,020h,0a0h,00fh,04eh,041h	; 41a0    ..NAMCOT  ..NA
	defb 04dh,043h,04fh,054h,020h,020h,0b8h,00bh,04eh,041h,04dh,043h,04fh,054h,020h,020h	; 41b0  MCOT  ..NAMCOT
	defb 0d0h,007h,04eh,041h,04dh,043h,04fh,054h,020h,020h,0e8h,003h,000h,0f5h,0c5h,0d5h	; 41c0  ..NAMCOT  ......
	defb 0e5h,00eh,000h,07eh,023h,0feh,030h,028h,002h,00eh,001h,0feh,030h,020h,006h,00ch	; 41d0  ...~#.0(....0 ..
	defb 00dh,020h,002h,03eh,020h,0feh,020h,020h,002h,00eh,000h,0cdh,05fh,041h,010h,0e3h	; 41e0  . .> .  ...._A..
	defb 0c3h,026h,043h,0f5h,0c5h,0d5h,0e5h,00eh,000h,07eh,023h,0feh,030h,028h,002h,00eh	; 41f0  .&C......~#.0(..
