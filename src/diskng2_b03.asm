; ==========================================================================
; Disk NG 2 - Namcot (1990) - MSX - disquete - 03: menu
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x04000


; ======================================================================
; CODIGO 0x4000..0x4052  (82 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== ARRANQUE DEL MENU =====
; ----------------------------------------------------------------------
menu_arranque:		; Copia el cargador a 0xC000, prepara el VDP y el sonido, se cuelga de H.TIMI y va a la portada
	di			;4000   ; sin interrupciones mientras prepara
	ld sp,08c32h		;4001   ; la pila, en el hueco de detras de las variables
	ld hl,0a000h		;4004   ; el cargador, que viene detras del menu
	ld de,0c800h		;4007   ; a 0xC800
	ld bc,00800h		;400a   ; 2 KB
	ldir		;400d   ; copiado
	xor a			;400f   ; a cero...
	ld (0792eh),a		;4010   ; nada pedido a la interrupcion
	ld (07923h),a		;4013   ; sin encadenar musicas
	ld (0792dh),a		;4016   ; sin el letrero que parpadea
	dec a			;4019   ; A = 0xFF: todos los botones
	call mandos_al_pulsar		;401a   ; valen solo al pulsar
	ld a,004h		;401d   ; la fila 4 del teclado
	call 00141h		;401f   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix | SNSMAT
	bit 3,a		;4022   ; la N
	jr nz,sin_la_n		;4024   ; sin apretar
	ld a,001h		;4026   ; 1: una musica por juego
	jr apunta_la_n		;4028   ; apunta_la_n: 0x7920 = 1 si la N estaba apretada al arrancar
sin_la_n:
	xor a			;402a   ; 0: una sola musica en cada pantalla
apunta_la_n:		; 0x7920 = 1 si la N estaba apretada al arrancar
	ld (07920h),a		;402b   ; queda apuntado
	call busca_fm		;402e   ; hay MSX-MUSIC?
	call prepara_vdp		;4031   ; el VDP
	ld a,(0fd9fh)		;4034   ; lo que hubiera en H.TIMI
	ld (04052h),a		;4037   ; se guarda para devolverlo al salir
	ld hl,(0fda0h)		;403a   ; y su direccion
	ld (04053h),hl		;403d   ; guardada
	ld a,0c3h		;4040   ; H.TIMI = jp...
	ld (0fd9fh),a		;4042   ; 0xFD9F H.TIMI
	ld hl,06338h		;4045   ; ...cuadro
	ld (0fda0h),hl		;4048
	call borra_sonido		;404b   ; las variables del sonido a cero
	ei			;404e   ; interrupciones
	jp portada		;404f   ; a la portada

; ----------------------------------------------------------------------
; DATOS h_timi_guardado: Lo que habia en H.TIMI
;   0x4052..0x4055  (3 bytes)
DATA_h_timi_guardado:
	defb 000h,000h,000h	; 4052

; ======================================================================
; CODIGO 0x4055..0x40b1  (92 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== PANTALLA =====
; ----------------------------------------------------------------------
pantalla_si:		; Enciende la pantalla: lo escribe la interrupcion siguiente
	ld a,062h		;4055   ; R#1 = 0x62: pantalla, interrupcion y sprites de 16x16
	ld (0f3e0h),a		;4057   ; en la copia de la BIOS
	jr espera_cuadro		;405a   ; y a esperarla
pantalla_no:		; La apaga
	ld a,022h		;405c   ; R#1 = 0x22: sin pantalla
	ld (0f3e0h),a		;405e   ; en la copia de la BIOS
espera_cuadro:		; Espera a la interrupcion siguiente
	ld a,001h		;4061   ; 1...
	ld (0c200h),a		;4063   ; ...que la interrupcion pone a 0
espera_cuadro_vuelta:
	ld a,(0c200h)		;4066   ; ha pasado ya?
	or a			;4069
	jr nz,espera_cuadro_vuelta		;406a   ; no
	ret			;406c
sprites_fuera:		; Los 32 sprites en la linea 200, debajo de la pantalla
	di			;406d   ; sin que la interrupcion toque el VDP
	ld hl,01c00h		;406e   ; la tabla de sprites
	call para_escribir		;4071   ; desde ahi
	ld b,020h		;4074   ; los 32
sprites_fuera_otro:
	ld a,0c8h		;4076   ; 200 en los cuatro bytes
	call a_vram		;4078   ; la Y
	call a_vram		;407b   ; la X
	call a_vram		;407e   ; la forma
	call a_vram		;4081   ; el color
	djnz sprites_fuera_otro		;4084   ; los 32
	ei			;4086
	ret			;4087
a_vram:		; A por el puerto de datos del VDP
	push bc			;4088
	ld bc,(00007h)		;4089   ; el puerto, de la BIOS
	out (c),a		;408d   ; escrito
	pop bc			;408f
	ret			;4090
a_vdp:		; A por el puerto de ordenes del VDP
	push bc			;4091
	ld bc,(00007h)		;4092   ; el puerto de datos, de la BIOS
	inc c			;4096   ; mas uno
	out (c),a		;4097   ; escrito
	pop bc			;4099
	ret			;409a
prepara_vdp:		; Los ocho registros, de 0x40B1
	ld a,022h		;409b   ; la pantalla apagada
	ld (0f3e0h),a		;409d   ; en la copia de la BIOS
	ld hl,040b1h		;40a0   ; los ocho valores
	ld bc,00800h		;40a3   ; B = 8, C = desde el 0
prepara_vdp_registro:
	push bc			;40a6
	ld b,(hl)			;40a7   ; el valor
	call 00047h		;40a8   ; BIOS WRTVDP - Writes data in the VDP-register | WRTVDP
	pop bc			;40ab
	inc hl			;40ac   ; el siguiente
	inc c			;40ad   ; su registro
	djnz prepara_vdp_registro		;40ae   ; los ocho
	ret			;40b0

; ----------------------------------------------------------------------
; DATOS registros_vdp: R#0-R#7: SCREEN 2, nombres en 0x1800, colores en
;   0x2000, formas en 0x0000, sprites en 0x1C00 y sus formas en 0x3800
;   0x40b1..0x40b9  (8 bytes)
DATA_registros_vdp:
	defb 002h,022h,006h,0ffh,003h,038h,007h,004h	; 40b1  ."...8..

; ======================================================================
; CODIGO 0x40b9..0x4198  (223 bytes)
; ======================================================================


borra_pantalla:		; La tabla de nombres con espacios
	ld hl,01800h		;40b9   ; los nombres
	ld a,020h		;40bc   ; espacio
	ld bc,00300h		;40be   ; 768
	call 00056h		;40c1   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	ret			;40c4
sube:		; BC bytes de DE a la VRAM en HL
	ex de,hl			;40c5   ; LDIRVM los quiere al reves
	jp 0005ch		;40c6   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM, que vuelve por nosotros

; ----------------------------------------------------------------------
; ===== TEXTOS =====
; ----------------------------------------------------------------------
situa:		; Columna y fila, en los dos bytes de detras del call
	ex (sp),hl			;40c9   ; HL = lo que sigue al call
	push de			;40ca
	ld e,(hl)			;40cb   ; la columna
	inc hl			;40cc
	ld d,(hl)			;40cd   ; la fila
	inc hl			;40ce
	ld (0792fh),de		;40cf   ; guardadas
	pop de			;40d3
	ex (sp),hl			;40d4   ; y vuelve detras de los dos bytes
	ret			;40d5
texto:		; El texto de detras del call, hasta un 0
	ex (sp),hl			;40d6   ; HL = lo que sigue al call
	push af			;40d7
texto_letra:
	ld a,(hl)			;40d8   ; la letra
	inc hl			;40d9
	or a			;40da   ; el 0 acaba
	jr nz,texto_sigue		;40db   ; texto_sigue
	pop af			;40dd
	ex (sp),hl			;40de   ; y vuelve detras del texto
	ret			;40df
texto_sigue:
	call letra		;40e0   ; la letra
	jr texto_letra		;40e3   ; y otra
letra:		; Escribe A donde toca y pasa a la columna siguiente. Los signos japoneses 0xDE y 0xDF van encima de la letra anterior
	push af			;40e5
	push bc			;40e6
	push de			;40e7
	push hl			;40e8
	ld hl,07931h		;40e9   ; en hiragana?
	inc (hl)			;40ec   ; solo mira si es 0
	dec (hl)			;40ed
	call nz,a_hiragana		;40ee   ; si: la letra pasa al otro silabario
	cp 0deh		;40f1   ; el signo de las sonoras (dakuten)?
	jr nz,letra_dakuten_no		;40f3   ; letra_dakuten_no
	ld de,(0792fh)		;40f5   ; donde se escribe
	dec e			;40f9   ; la columna de la letra anterior
	push de			;40fa   ; se guarda
	dec d			;40fb   ; una fila mas arriba
	ld (0792fh),de		;40fc   ; ahi
	call pinta_letra		;4100   ; escrito
	pop de			;4103
	ld (0792fh),de		;4104   ; y se vuelve a la fila
	jr letra_avanza		;4108   ; a avanzar
letra_dakuten_no:
	cp 0dfh		;410a   ; el circulo (handakuten)?
	jr nz,letra_normal		;410c   ; letra_normal
	ld de,(0792fh)		;410e   ; lo mismo
	dec e			;4112   ; la columna de la letra anterior
	push de			;4113
	dec d			;4114   ; una fila mas arriba
	ld (0792fh),de		;4115   ; 0x792F columna donde se escribe
	call pinta_letra		;4119   ; escrito
	pop de			;411c
	ld (0792fh),de		;411d   ; y se vuelve a la fila
	jr letra_avanza		;4121   ; a avanzar
letra_normal:
	call pinta_letra		;4123   ; escrita
letra_avanza:
	ld a,(0792fh)		;4126   ; la columna
	inc a			;4129   ; la siguiente
	cp 020h		;412a   ; fin de la linea?
	jr nz,letra_columna		;412c   ; letra_columna
	ld hl,07930h		;412e   ; la fila
	inc (hl)			;4131   ; la siguiente
	xor a			;4132   ; desde la columna 0
letra_columna:
	ld (0792fh),a		;4133   ; guardada
	pop hl			;4136
	pop de			;4137
	pop bc			;4138
	pop af			;4139
	ret			;413a
pinta_letra:		; A en la tabla de nombres, en la columna y la fila de 0x792F
	push de			;413b
	push hl			;413c
	ld hl,(07930h)		;413d   ; la fila
	ld h,000h		;4140
	call por_32		;4142   ; 32 por fila
	ld de,(0792fh)		;4145   ; la columna
	ld d,000h		;4149
	add hl,de			;414b
	ld de,01800h		;414c   ; los nombres
	add hl,de			;414f
	di			;4150   ; sin que la interrupcion toque el VDP
	push af			;4151
	call para_escribir		;4152   ; desde ahi
	pop af			;4155
	call a_vram		;4156   ; la letra
	ei			;4159
	pop hl			;415a
	pop de			;415b
	ret			;415c
para_escribir:		; La VRAM, lista para escribir desde HL
	xor a			;415d   ; los dos bits altos, a 0
	call a_vdp		;415e   ; a_vdp: A por el puerto de ordenes del VDP
	ld a,08eh		;4161   ; R#14, que solo esta en el MSX2
	call a_vdp		;4163   ; a_vdp: A por el puerto de ordenes del VDP
	ld a,l			;4166   ; la mitad baja
	call a_vdp		;4167   ; a_vdp: A por el puerto de ordenes del VDP
	ld a,h			;416a   ; la mitad alta
	and 03fh		;416b   ; solo 14 bits
	or 040h		;416d   ; para escribir
	call a_vdp		;416f   ; a_vdp: A por el puerto de ordenes del VDP
	ret			;4172
a_hiragana:		; El codigo de media anchura, que es de katakana, al dibujo de la hiragana que le toca
	cp 0a6h		;4173   ; 0xA6-0xAF: la o de complemento y las letras pequenas
	jr c,a_hiragana_1		;4175   ; a_hiragana_1
	cp 0b0h		;4177   ; desde el 0xB0, no
	jr nc,a_hiragana_1		;4179   ; a_hiragana_1
	jr a_hiragana_menos		;417b   ; son esas
a_hiragana_1:
	cp 0b1h		;417d   ; 0xB1-0xBF: de la a a la so
	jr c,a_hiragana_2		;417f   ; a_hiragana_2
	cp 0c0h		;4181   ; desde el 0xC0, no
	jr nc,a_hiragana_2		;4183   ; a_hiragana_2
	jr a_hiragana_menos		;4185   ; son esas
a_hiragana_2:
	cp 0c0h		;4187   ; 0xC0-0xDD: de la ta a la n
	jr c,a_hiragana_igual		;4189   ; a_hiragana_igual: Lo demas, tal cual
	cp 0deh		;418b   ; los signos se quedan
	jr nc,a_hiragana_igual		;418d   ; a_hiragana_igual: Lo demas, tal cual
	jr a_hiragana_mas		;418f   ; son esas
a_hiragana_igual:		; Lo demas, tal cual
	ret			;4191
a_hiragana_menos:
	sub 020h		;4192   ; su dibujo esta 32 antes
	ret			;4194
a_hiragana_mas:
	add a,020h		;4195   ; su dibujo esta 32 despues
	ret			;4197

; ----------------------------------------------------------------------
; DATOS por_64: Un `add hl,hl` de mas delante de la rutina: HL por 64, si
;   alguien entrara por aqui
;   0x4198..0x4199  (1 bytes)
DATA_por_64:
	defb 029h	; 4198

; ======================================================================
; CODIGO 0x4199..0x41b2  (25 bytes)
; ======================================================================


por_32:		; HL por 32
	add hl,hl			;4199   ; x2
	add hl,hl			;419a   ; x4
	add hl,hl			;419b   ; x8
	add hl,hl			;419c   ; x16
	add hl,hl			;419d   ; x2
	ret			;419e
letra_a_maquina:		; La letra A y una espera, salvo que detras venga un signo, que va con ella
	call letra		;419f   ; escrita
	ld a,(hl)			;41a2   ; la que viene
	cp 0deh		;41a3   ; dakuten?
	jr z,letra_a_maquina_fin		;41a5   ; letra_a_maquina_fin
	cp 0dfh		;41a7   ; handakuten?
	jr z,letra_a_maquina_fin		;41a9   ; letra_a_maquina_fin
	call espera		;41ab   ; si no, espera
letra_a_maquina_fin:
	ret			;41ae

; ----------------------------------------------------------------------
; ===== EL TEXTO DE LA PORTADA =====
; ----------------------------------------------------------------------
presenta:		; Escribe el texto de HL letra a letra: 1 hiragana, 2 katakana, 3 pausa, 13 linea, 0 fin. Acarreo si se pulsa el espacio o un boton
	call situa		;41af   ; columna 3, fila 11

; ----------------------------------------------------------------------
; DATOS sitio_presenta: Columna 3, fila 11
;   0x41b2..0x41b4  (2 bytes)
DATA_sitio_presenta:
	defb 003h,00bh	; 41b2

; ======================================================================
; CODIGO 0x41b4..0x4220  (108 bytes)
; ======================================================================


	ld bc,00001h		;41b4   ; sin pausa la primera vez
presenta_pausa:		; BC vueltas mirando los botones
	push bc			;41b7
	call lee_mandos		;41b8   ; los mandos y el teclado
	bit 4,a		;41bb   ; disparo?
	jr z,presenta_pausa_sigue		;41bd   ; presenta_pausa_sigue
	pop bc			;41bf
	scf			;41c0   ; si: acarreo
	ret			;41c1
presenta_pausa_sigue:
	pop bc			;41c2
	dec bc			;41c3   ; una vuelta menos
	ld a,c			;41c4   ; quedan?
	or b			;41c5
	jr nz,presenta_pausa		;41c6   ; presenta_pausa: BC vueltas mirando los botones
	ld bc,00001h		;41c8   ; 1 vuelta para la siguiente
	ld a,(hl)			;41cb   ; la letra
	inc hl			;41cc
	or a			;41cd   ; el 0 acaba
	ret z			;41ce
	cp 001h		;41cf   ; 1?
	jr nz,presenta_no_1		;41d1   ; presenta_no_1
	ld (07931h),a		;41d3   ; desde ahora, hiragana
	jr presenta_pausa		;41d6   ; presenta_pausa: BC vueltas mirando los botones
presenta_no_1:
	cp 002h		;41d8   ; 2?
	jr nz,presenta_no_2		;41da   ; presenta_no_2
	xor a			;41dc
	ld (07931h),a		;41dd   ; desde ahora, katakana
	jr presenta_pausa		;41e0   ; presenta_pausa: BC vueltas mirando los botones
presenta_no_2:
	cp 003h		;41e2   ; 3?
	jr nz,presenta_no_3		;41e4   ; presenta_no_3
	ld bc,00800h		;41e6   ; 0x800 vueltas de pausa
	jr presenta_pausa		;41e9   ; presenta_pausa: BC vueltas mirando los botones
presenta_no_3:
	cp 00dh		;41eb   ; fin de linea?
	jr nz,presenta_letra		;41ed   ; presenta_letra
	call baja_linea		;41ef   ; baja de linea
	jr presenta_pausa		;41f2   ; presenta_pausa: BC vueltas mirando los botones
presenta_letra:
	call letra_a_maquina		;41f4   ; la letra, con su espera
	jr presenta_pausa		;41f7   ; presenta_pausa: BC vueltas mirando los botones
baja_linea:		; Dos filas mas abajo: de la 11 a la 13, y pasada la 13 la interrupcion sube las lineas
	call espera		;41f9   ; una espera
	ld a,(07930h)		;41fc   ; la fila
	inc a			;41ff   ; dos mas
	inc a			;4200
	ld (07930h),a		;4201   ; guardada
	push af			;4204
	ld a,003h		;4205   ; columna 3
	ld (0792fh),a		;4207   ; 0x792F columna donde se escribe
	pop af			;420a
	cp 00fh		;420b   ; se ha pasado de la 13?
	jr nz,baja_linea_fin		;420d   ; baja_linea_fin
	ld a,001h		;420f   ; la orden 1 para la interrupcion
	ld (0792eh),a		;4211   ; subir las lineas
baja_linea_espera:
	ld a,(0792eh)		;4214   ; lo ha hecho?
	or a			;4217
	jr nz,baja_linea_espera		;4218   ; no
	ld a,00dh		;421a   ; a la fila 13 otra vez
	ld (07930h),a		;421c   ; guardada
baja_linea_fin:
	ret			;421f

; ----------------------------------------------------------------------
; DATOS espera_larga: Sin llamar: otra espera, dos veces 0xC000 vueltas
;   0x4220..0x4233  (19 bytes)
DATA_espera_larga:
	defb 0c5h,006h,002h,0c5h,001h,000h,0c0h,0e3h,0e3h,00bh,079h,0b0h,020h,0f9h,0c1h,010h	; 4220  ..........y. ...
	defb 0f2h,0c1h,0c9h	; 4230

; ======================================================================
; CODIGO 0x4233..0x42d0  (157 bytes)
; ======================================================================


espera:		; 0x2000 vueltas
	push bc			;4233
	ld bc,02000h		;4234   ; 0x2000 vueltas
espera_vuelta:
	ex (sp),hl			;4237   ; solo gasta tiempo
	ex (sp),hl			;4238   ; y otra vez
	dec bc			;4239   ; una menos
	ld a,c			;423a   ; quedan?
	or b			;423b
	jr nz,espera_vuelta		;423c   ; espera_vuelta
	pop bc			;423e
	ret			;423f

; ----------------------------------------------------------------------
; ===== BUSCA EL MSX-MUSIC =====
; ----------------------------------------------------------------------
busca_fm:		; 0x792A = la ranura del MSX-MUSIC, o 0xFF. El FM-PAC hay que encenderlo; el que va dentro del ordenador, no
	ld hl,042d8h		;4240   ; "PAC2OPLL"
	call busca_en_ranuras		;4243   ; en alguna ranura?
	ld (0792ah),a		;4246   ; su ranura
	inc a			;4249   ; 0xFF: no esta
	jr z,busca_fm_interno		;424a   ; busca_fm_interno
	ld hl,07ff6h		;424c   ; 0x7FF6 del FM-PAC
	dec a			;424f   ; la ranura
	push af			;4250
	push hl			;4251
	call 0000ch		;4252   ; BIOS RDSLT - Reads the value of an address in another slot | RDSLT: lo que hay
	or 001h		;4255   ; el bit 0 abre los puertos 0x7C y 0x7D
	ld e,a			;4257
	pop hl			;4258
	pop af			;4259
	call 00014h		;425a   ; BIOS WRSLT - Writes a value to an address in another slot | WRSLT: abiertos
	jr busca_fm_fin		;425d   ; listo
busca_fm_interno:
	ld hl,042d0h		;425f   ; "APRLOPLL"
	call busca_en_ranuras		;4262   ; en alguna ranura?
	ld (0792ah),a		;4265   ; su ranura, o 0xFF
busca_fm_fin:
	ret			;4268
busca_en_ranuras:		; Busca en todas las ranuras las letras de HL en 0x4018. A = la ranura, o 0xFF con acarreo
	xor a			;4269   ; desde la ranura 0
	ld (0792bh),a		;426a   ; 0x792B la ranura que se mira
	ld de,0fcc1h		;426d   ; EXPTBL
busca_en_ranuras_otra:
	ld a,(de)			;4270   ; expandida?
	inc de			;4271   ; la siguiente
	and 080h		;4272   ; el bit 7
	jr nz,busca_en_ranuras_expandida		;4274   ; busca_en_ranuras_expandida
	call compara_ranura		;4276   ; no: mira esta
	jr c,busca_en_ranuras_sigue		;4279   ; no es
busca_en_ranuras_si:
	ld a,(0792bh)		;427b   ; la ranura
	or a			;427e   ; sin acarreo
	ret			;427f
busca_en_ranuras_no:
	ld a,0ffh		;4280   ; no esta
	scf			;4282
	ret			;4283
busca_en_ranuras_expandida:
	ld a,(0792bh)		;4284   ; la ranura
	or 080h		;4287   ; con el bit de las expandidas
	ld (0792bh),a		;4289   ; 0x792B la ranura que se mira
	ld b,004h		;428c   ; sus cuatro
busca_en_ranuras_sub:
	call compara_ranura		;428e   ; mira esta
	jr nc,busca_en_ranuras_si		;4291   ; es
	ld a,(0792bh)		;4293   ; la ranura
	add a,004h		;4296   ; la subranura siguiente
	ld (0792bh),a		;4298   ; 0x792B la ranura que se mira
	djnz busca_en_ranuras_sub		;429b   ; las cuatro
busca_en_ranuras_sigue:
	ld a,(0792bh)		;429d   ; la ranura
	and 003h		;42a0   ; sin la subranura
	cp 003h		;42a2   ; era la 3?
	jr z,busca_en_ranuras_no		;42a4   ; la ultima: no esta
	inc a			;42a6   ; la siguiente
	ld (0792bh),a		;42a7   ; 0x792B la ranura que se mira
	jr busca_en_ranuras_otra		;42aa   ; busca_en_ranuras_otra
compara_ranura:		; Sin acarreo si la ranura de 0x792B tiene en 0x4018 las cuatro primeras letras de DE
	push bc			;42ac
	push de			;42ad
	push hl			;42ae
	ex de,hl			;42af   ; DE = las letras
	ld hl,04018h		;42b0   ; donde lleva su nombre
	ld b,004h		;42b3   ; solo mira 4 de las 8
compara_ranura_letra:
	ld a,(0792bh)		;42b5   ; la ranura
	push bc			;42b8
	push de			;42b9
	call 0000ch		;42ba   ; BIOS RDSLT - Reads the value of an address in another slot | RDSLT
	pop de			;42bd
	ld b,a			;42be   ; lo que hay
	ld a,(de)			;42bf   ; lo que se busca
	cp b			;42c0   ; igual?
	pop bc			;42c1
	jr nz,compara_ranura_no		;42c2   ; no
	inc de			;42c4   ; la siguiente
	inc hl			;42c5
	djnz compara_ranura_letra		;42c6   ; las cuatro
	or a			;42c8   ; es
	jr compara_ranura_fin		;42c9   ; compara_ranura_fin
compara_ranura_no:
	scf			;42cb   ; no es
compara_ranura_fin:
	pop hl			;42cc
	pop de			;42cd
	pop bc			;42ce
	ret			;42cf

; ----------------------------------------------------------------------
; DATOS texto_aprl: "APRLOPLL", el del MSX-MUSIC de dentro del ordenador
;   0x42d0..0x42d8  (8 bytes)
DATA_texto_aprl:
	defb 041h,050h,052h,04ch,04fh,050h,04ch,04ch	; 42d0  APRLOPLL

; ----------------------------------------------------------------------
; DATOS texto_pac2: "PAC2OPLL", el del FM-PAC
;   0x42d8..0x42e0  (8 bytes)
DATA_texto_pac2:
	defb 050h,041h,043h,032h,04fh,050h,04ch,04ch	; 42d8  PAC2OPLL

; ======================================================================
; CODIGO 0x42e0..0x430c  (44 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL MENU =====
; ----------------------------------------------------------------------
lee_mandos:		; Los cursores y el espacio, juntos con el mando 1
	push bc			;42e0
	call teclado		;42e1   ; el teclado
	ld b,a			;42e4   ; aparte
	call mando_1		;42e5   ; el mando 1
	or b			;42e8   ; juntos
	pop bc			;42e9
	ret			;42ea
menu:		; Escribe las opciones de detras del call y deja elegir con arriba y abajo. A = la elegida (0-5). Cada opcion suena con su musica
	ex (sp),hl			;42eb   ; HL = lo que sigue al call
	push bc			;42ec
	push de			;42ed
	ld e,000h		;42ee   ; E = cuantas opciones hay, menos una
	ld bc,(0792fh)		;42f0   ; donde se empieza
	push bc			;42f4
menu_opcion:
	ld a,(hl)			;42f5   ; la letra
	inc hl			;42f6
	cp 00dh		;42f7   ; fin de una opcion?
	jr nz,menu_letra		;42f9   ; menu_letra
	inc b			;42fb   ; dos filas mas abajo
	inc b			;42fc
	ld (0792fh),bc		;42fd   ; guardada
	inc e			;4301   ; una opcion mas
	jr menu_opcion		;4302   ; menu_opcion
menu_letra:
	or a			;4304   ; el 0 acaba
	jr z,$+11		;4305
	call letra		;4307   ; la letra
	jr menu_opcion		;430a   ; menu_opcion

; ----------------------------------------------------------------------
; DATOS primera_flecha: Columna y fila de la flecha en la primera opcion
;   0x430c..0x430e  (2 bytes)
DATA_primera_flecha:
	defb 000h,000h	; 430c

; ----------------------------------------------------------------------
; DATOS ultima_flecha: Y en la ultima
;   0x430e..0x4310  (2 bytes)
DATA_ultima_flecha:
	defb 000h,000h	; 430e

; ======================================================================
; CODIGO 0x4310..0x4522  (530 bytes)
; ======================================================================


menu_elige:
	ld (0430eh),bc		;4310   ; la fila de la ultima opcion
	pop bc			;4314
	ld d,000h		;4315
	ld a,(07920h)		;4317   ; hay una musica por juego?
	or a			;431a
	jr z,elige_flecha		;431b   ; no
	ld a,080h		;431d   ; musica 0
	call pide_sonido		;431f   ; suena
elige_flecha:
	dec c			;4322   ; dos columnas a la izquierda
	dec c			;4323
	ld (0792fh),bc		;4324   ; ahi va la flecha
	ld (0430ch),bc		;4328   ; la de la primera
	ld a,c			;432c   ; su columna...
	ld (0430eh),a		;432d   ; ...vale para la ultima
	ld a,090h		;4330   ; 0x90: la flecha
	call letra		;4332   ; pintada
menu_espera:
	call lee_mandos		;4335   ; los mandos y el teclado
	or a			;4338
	jr z,menu_espera		;4339   ; nada
	bit 1,a		;433b   ; arriba?
	jr nz,menu_arriba		;433d   ; menu_arriba
	bit 3,a		;433f   ; abajo?
	jr nz,menu_abajo		;4341   ; menu_abajo
	bit 4,a		;4343   ; disparo?
	jr z,menu_espera_otra		;4345   ; menu_espera_otra
	ld a,d			;4347   ; A = la elegida
	pop de			;4348
	pop bc			;4349
	ex (sp),hl			;434a
	or a			;434b   ; sin acarreo
	ret			;434c
menu_espera_otra:
	jr menu_espera		;434d   ; menu_espera
menu_arriba:
	ld (0792fh),bc		;434f   ; donde esta la flecha
	ld a,020h		;4353   ; espacio
	call letra		;4355   ; borrada
	ld a,d			;4358   ; la elegida
	cp 001h		;4359   ; es la primera?
	jr c,menu_a_la_ultima		;435b   ; menu_a_la_ultima
	dec d			;435d   ; la de encima
	ld a,(07920h)		;435e   ; hay una musica por juego?
	or a			;4361
	jr z,menu_arriba_pinta		;4362   ; no
	ld a,d			;4364   ; la elegida
	add a,080h		;4365   ; su musica
	call pide_sonido		;4367   ; suena
menu_arriba_pinta:
	dec b			;436a   ; dos filas mas arriba
	dec b			;436b
	ld (0792fh),bc		;436c   ; 0x792F columna donde se escribe
	ld a,090h		;4370   ; 0x90: la flecha
	call letra		;4372   ; pintada
	jr menu_espera		;4375   ; menu_espera
menu_a_la_ultima:
	ld d,e			;4377   ; de la primera a la ultima
	ld a,(07920h)		;4378   ; hay una musica por juego?
	or a			;437b
	jr z,menu_a_la_ultima_pinta		;437c   ; no
	ld a,d			;437e   ; la elegida
	add a,080h		;437f   ; su musica
	call pide_sonido		;4381   ; suena
menu_a_la_ultima_pinta:
	ld bc,(0430eh)		;4384   ; donde va
	ld (0792fh),bc		;4388   ; 0x792F columna donde se escribe
	ld a,090h		;438c   ; 0x90: la flecha
	call letra		;438e   ; pintada
	jr menu_espera		;4391   ; menu_espera
menu_abajo:
	ld (0792fh),bc		;4393   ; donde esta la flecha
	ld a,020h		;4397   ; espacio
	call letra		;4399   ; borrada
	ld a,d			;439c   ; la elegida
	cp e			;439d   ; es la ultima?
	jr nc,menu_a_la_primera		;439e   ; menu_a_la_primera
	inc d			;43a0   ; la de debajo
	ld a,(07920h)		;43a1   ; hay una musica por juego?
	or a			;43a4
	jr z,menu_abajo_pinta		;43a5   ; no
	ld a,d			;43a7   ; la elegida
	add a,080h		;43a8   ; su musica
	call pide_sonido		;43aa   ; suena
menu_abajo_pinta:
	inc b			;43ad   ; dos filas mas abajo
	inc b			;43ae
	ld (0792fh),bc		;43af   ; 0x792F columna donde se escribe
	ld a,090h		;43b3   ; 0x90: la flecha
	call letra		;43b5   ; pintada
	jp menu_espera		;43b8   ; menu_espera
menu_a_la_primera:
	ld d,000h		;43bb   ; de la ultima a la primera
	ld a,(07920h)		;43bd   ; hay una musica por juego?
	or a			;43c0
	jr z,menu_a_la_primera_pinta		;43c1   ; no
	ld a,d			;43c3   ; la elegida
	add a,080h		;43c4   ; su musica
	call pide_sonido		;43c6   ; suena
menu_a_la_primera_pinta:
	ld bc,(0430ch)		;43c9   ; donde va
	ld (0792fh),bc		;43cd   ; 0x792F columna donde se escribe
	ld a,090h		;43d1   ; 0x90: la flecha
	call letra		;43d3   ; pintada
	jp menu_espera		;43d6   ; menu_espera

; ----------------------------------------------------------------------
; ===== EL LOGOTIPO DE NAMCO Y LA PORTADA =====
; ----------------------------------------------------------------------
portada:		; El logotipo de Namco, la portada con el texto que se escribe solo y el menu de los seis juegos
	ld hl,00000h		;43d9   ; las formas de los caracteres
	xor a			;43dc   ; a cero
	ld bc,01800h		;43dd   ; 6 KB
	call 00056h		;43e0   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	ld hl,01800h		;43e3   ; los nombres
	ld a,0ffh		;43e6   ; el caracter 0xFF, vacio
	ld bc,00300h		;43e8   ; 768
	call 00056h		;43eb   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	ld de,05c43h		;43ee   ; los 33 caracteres del logotipo
	ld bc,00108h		;43f1   ; 264 bytes
	ld hl,00800h		;43f4   ; en el tercio de en medio, desde el 0
	call sube		;43f7   ; a la VRAM
	ld hl,02800h		;43fa   ; sus colores
	ld a,080h		;43fd   ; 0x80: rojo
	ld bc,000d0h		;43ff   ; los 26 primeros caracteres
	call 00056h		;4402   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	ld hl,028d0h		;4405   ; los demas
	ld a,0f0h		;4408   ; 0xF0: blanco
	ld bc,00030h		;440a   ; 6 caracteres
	call 00056h		;440d   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	ld de,05d4bh		;4410   ; 13 caracteres
	ld bc,0000dh		;4413
	ld hl,01929h		;4416   ; fila 9, columna 9
	call sube		;4419   ; la mitad de arriba del logotipo
	ld de,05d58h		;441c   ; otros 13
	ld bc,0000dh		;441f
	ld hl,01949h		;4422   ; fila 10, columna 9
	call sube		;4425   ; la de abajo
	ld de,05d65h		;4428   ; 8 caracteres
	ld bc,00008h		;442b
	ld hl,0198ch		;442e   ; fila 12, columna 12
	call sube		;4431   ; "PRESENTS"
	call pantalla_si		;4434   ; a la vista
	ld bc,01000h		;4437   ; 0x1000 vueltas, a lo sumo
portada_espera:
	call lee_mandos		;443a   ; los mandos y el teclado
	bit 4,a		;443d   ; disparo?
	jr nz,portada_pinta		;443f   ; no espera mas
	dec bc			;4441   ; una menos
	ld a,c			;4442   ; quedan?
	or b			;4443
	jr nz,portada_espera		;4444   ; portada_espera
portada_pinta:
	call pantalla_no		;4446   ; apagada
	ld de,04dc3h		;4449   ; las formas del rotulo de arriba
	ld bc,00600h		;444c   ; 0x600 bytes: los 64 ultimos son ya colores
	ld hl,00000h		;444f   ; el primer tercio
	call sube		;4452   ; a la VRAM
	ld de,05383h		;4455   ; sus colores
	ld bc,00600h		;4458   ; 0x600 bytes: los 64 ultimos son ya nombres
	ld hl,02000h		;445b   ; el primer tercio
	call sube		;445e   ; a la VRAM
	ld de,045c3h		;4461   ; el juego de letras
	ld bc,00800h		;4464   ; 256 letras
	ld hl,00800h		;4467   ; en el segundo tercio
	call sube		;446a   ; a la VRAM
	ld de,045c3h		;446d   ; otra vez
	ld bc,00800h		;4470
	ld hl,01000h		;4473   ; en el tercero
	call sube		;4476   ; a la VRAM
	ld hl,02800h		;4479   ; los colores de los dos tercios
	ld a,0f0h		;447c   ; 0xF0: blanco
	ld bc,01000h		;447e   ; 4 KB
	call 00056h		;4481   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	ld hl,03080h		;4484   ; los de 9 letras del tercero, desde la 0x10
	ld a,080h		;4487   ; 0x80: rojo
	ld bc,00048h		;4489   ; 72 bytes
	call 00056h		;448c   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	ld de,05943h		;448f   ; los nombres
	ld bc,00300h		;4492   ; 768
	ld hl,01800h		;4495
	call sube		;4498   ; a la VRAM
	call sprites_fuera		;449b   ; fuera los sprites
	ld de,05d6dh		;449e   ; las formas de los sprites
	ld hl,03800h		;44a1   ; donde las busca el VDP
	ld bc,00100h		;44a4   ; 8 de 16x16
	call sube		;44a7   ; a la VRAM
	ld de,05e6dh		;44aa   ; 8 sprites
	ld hl,01c00h		;44ad   ; la tabla de sprites
	ld bc,00020h		;44b0   ; 32 bytes
	call sube		;44b3   ; a la VRAM
	xor a			;44b6
	ld (0792ch),a		;44b7   ; la cuenta del parpadeo, a 0
	inc a			;44ba
	ld (0792dh),a		;44bb   ; que parpadee PUSH SPACE KEY
	ld a,001h		;44be
	ld (07923h),a		;44c0   ; que las musicas se encadenen
	ld a,(07920h)		;44c3   ; hay una musica por juego?
	or a			;44c6
	jr z,portada_una_musica		;44c7   ; no
	ld a,080h		;44c9   ; si: empieza por la primera, y siguen las otras cinco
	jr portada_suena		;44cb   ; portada_suena
portada_una_musica:
	ld a,085h		;44cd   ; no: la sexta, la de SHM, una y otra vez
portada_suena:
	call pide_sonido		;44cf   ; suena
	call pantalla_si		;44d2   ; a la vista
portada_texto:
	ld hl,05e8dh		;44d5   ; el texto
	call presenta		;44d8   ; letra a letra
	jr c,elige_juego		;44db   ; han pulsado
	call baja_linea		;44dd   ; dos lineas en blanco
	call baja_linea		;44e0   ; baja_linea: Dos filas mas abajo
	jr portada_texto		;44e3   ; y desde el principio
elige_juego:
	call pantalla_no		;44e5   ; apagada
	ld a,087h		;44e8   ; la musica 7: silencio
	call pide_sonido		;44ea   ; callado
	xor a			;44ed
	ld (0792dh),a		;44ee   ; sin parpadeo
	ld (07923h),a		;44f1   ; sin encadenar musicas
	call borra_pantalla		;44f4   ; en blanco
	call sprites_fuera		;44f7   ; fuera los sprites
	ld hl,02000h		;44fa   ; los colores del primer tercio
	ld a,0f0h		;44fd   ; 0xF0: blanco
	ld bc,00800h		;44ff   ; 256 letras
	call 00056h		;4502   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	ld de,045c3h		;4505   ; el juego de letras
	ld bc,00800h		;4508
	ld hl,00000h		;450b   ; en el primer tercio
	call sube		;450e   ; a la VRAM
	ld a,(07920h)		;4511   ; hay una musica por juego?
	or a			;4514
	jr nz,elige_juego_pinta		;4515   ; si: la pone el menu
	ld a,086h		;4517   ; no: la musica 6
	call pide_sonido		;4519   ; suena
elige_juego_pinta:
	call pantalla_si		;451c   ; a la vista
	call situa		;451f   ; columna 10, fila 2

; ----------------------------------------------------------------------
; DATOS sitio_select: Columna 10, fila 2
;   0x4522..0x4524  (2 bytes)
DATA_sitio_select:
	defb 00ah,002h	; 4522

; ======================================================================
; CODIGO 0x4524..0x4527  (3 bytes)
; ======================================================================


	call texto		;4524   ; "SELECT GAMES"

; ----------------------------------------------------------------------
; DATOS texto_select: "SELECT GAMES"
;   0x4527..0x4534  (13 bytes)
DATA_texto_select:
	defb 053h,045h,04ch,045h,043h,054h,020h,047h,041h,04dh,045h,053h,000h	; 4527  SELECT GAMES.

; ======================================================================
; CODIGO 0x4534..0x4537  (3 bytes)
; ======================================================================


	call situa		;4534   ; columna 11, fila 19

; ----------------------------------------------------------------------
; DATOS sitio_namco: Columna 11, fila 19
;   0x4537..0x4539  (2 bytes)
DATA_sitio_namco:
	defb 00bh,013h	; 4537

; ======================================================================
; CODIGO 0x4539..0x453c  (3 bytes)
; ======================================================================


	call texto		;4539   ; el logotipo pequeno, con sus 9 dibujos

; ----------------------------------------------------------------------
; DATOS texto_namco: Los 9 dibujos del logotipo pequeno, 0x10-0x18
;   0x453c..0x4546  (10 bytes)
DATA_texto_namco:
	defb 010h,011h,012h,013h,014h,015h,016h,017h,018h,000h	; 453c  ..........

; ======================================================================
; CODIGO 0x4546..0x4549  (3 bytes)
; ======================================================================


elige_juego_menu:
	call situa		;4546   ; columna 9, fila 5

; ----------------------------------------------------------------------
; DATOS sitio_menu: Columna 12, fila 5
;   0x4549..0x454b  (2 bytes)
DATA_sitio_menu:
	defb 00ch,005h	; 4549

; ======================================================================
; CODIGO 0x454b..0x454e  (3 bytes)
; ======================================================================


	call menu		;454b   ; los seis juegos: A = el elegido

; ----------------------------------------------------------------------
; DATOS texto_menu: Los seis juegos: PACMAN, GALAXIAN, MAPPY, DIG DUG, RALLY-X
;   y SHM
;   0x454e..0x4578  (42 bytes)
DATA_texto_menu:
	defb 050h,041h,043h,04dh,041h,04eh,00dh,047h,041h,04ch,041h,058h,049h,041h,04eh,00dh	; 454e  PACMAN.GALAXIAN.
	defb 04dh,041h,050h,050h,059h,00dh,044h,049h,047h,020h,044h,055h,047h,00dh,052h,041h	; 455e  MAPPY.DIG DUG.RA
	defb 04ch,04ch,059h,02dh,058h,00dh,053h,048h,04dh,000h	; 456e  LLY-X.SHM.

; ======================================================================
; CODIGO 0x4578..0x4587  (15 bytes)
; ======================================================================


	push af			;4578
	ld a,087h		;4579   ; la musica 7: silencio
	call pide_sonido		;457b   ; callado
	call pantalla_no		;457e   ; apagada
	call borra_pantalla		;4581   ; en blanco
	call situa		;4584   ; columna 13, fila 10

; ----------------------------------------------------------------------
; DATOS sitio_wait: Columna 13, fila 10
;   0x4587..0x4589  (2 bytes)
DATA_sitio_wait:
	defb 00dh,00ah	; 4587

; ======================================================================
; CODIGO 0x4589..0x458c  (3 bytes)
; ======================================================================


	call texto		;4589   ; "WAIT!"

; ----------------------------------------------------------------------
; DATOS texto_wait: "WAIT!"
;   0x458c..0x4592  (6 bytes)
DATA_texto_wait:
	defb 057h,041h,049h,054h,021h,000h	; 458c

; ======================================================================
; CODIGO 0x4592..0x4595  (3 bytes)
; ======================================================================


	call situa		;4592   ; columna 8, fila 12

; ----------------------------------------------------------------------
; DATOS sitio_cargando: Columna 8, fila 12
;   0x4595..0x4597  (2 bytes)
DATA_sitio_cargando:
	defb 008h,00ch	; 4595

; ======================================================================
; CODIGO 0x4597..0x459a  (3 bytes)
; ======================================================================


	call texto		;4597   ; "DISK LOADING NOW!"

; ----------------------------------------------------------------------
; DATOS texto_cargando: "DISK LOADING NOW!"
;   0x459a..0x45ac  (18 bytes)
DATA_texto_cargando:
	defb 044h,049h,053h,04bh,020h,04ch,04fh,041h,044h,049h,04eh,047h,020h,04eh,04fh,057h	; 459a  DISK LOADING NOW
	defb 021h,000h	; 45aa

; ======================================================================
; CODIGO 0x45ac..0x45c1  (21 bytes)
; ======================================================================


	call pantalla_si		;45ac   ; a la vista
	di			;45af
	ld a,(04052h)		;45b0   ; lo que habia en H.TIMI
	ld (0fd9fh),a		;45b3   ; en su sitio
	ld hl,(04053h)		;45b6   ; y su direccion
	ld (0fda0h),hl		;45b9
	ei			;45bc
	pop af			;45bd   ; A = el juego
	jp 0c800h		;45be   ; al cargador

; ----------------------------------------------------------------------
; DATOS parado: Un `jr` a si mismo al que no se llega
;   0x45c1..0x45c3  (2 bytes)
DATA_parado:
	defb 018h,0feh	; 45c1

; ----------------------------------------------------------------------
; DATOS letras: Las 256 letras, con hiragana y katakana, y el logotipo pequeno
;   en las 0x10-0x18
;   0x45c3..0x4dc3  (2048 bytes)

; ----------------------------------------------------------------------
; ===== DIBUJOS Y TEXTOS =====
; ----------------------------------------------------------------------
DATA_letras:
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 45c3  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 45cb  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 45d3  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 45db  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 45e3  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 45eb  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 45f3  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 45fb  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 4603  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 460b  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 4613  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 461b  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 4623  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 462b  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 4633  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 463b  ........
	defb 003h,003h,003h,003h,003h,003h,003h,003h	; 4643  ........
	defb 0f8h,0fch,00ch,00ch,00ch,00ch,00ch,00ch	; 464b  ........
	defb 07fh,07fh,003h,07fh,0ffh,0c3h,0ffh,07fh	; 4653  ........
	defb 01fh,09fh,099h,099h,099h,099h,099h,099h	; 465b  ........
	defb 0f0h,0f9h,099h,099h,099h,099h,099h,098h	; 4663  ........
	defb 0feh,0feh,080h,080h,080h,080h,0feh,0feh	; 466b  ........
	defb 03fh,07fh,060h,060h,060h,060h,07fh,03fh	; 4673  ?.````.?
	defb 08fh,0cfh,0c1h,0c1h,0c1h,0c1h,0c1h,081h	; 467b  ........
	defb 0f0h,0f0h,080h,080h,080h,080h,080h,080h	; 4683  ........
	defb 000h,000h,000h,00fh,01fh,01ch,018h,018h	; 468b  ........
	defb 000h,000h,000h,0f0h,0f8h,038h,018h,018h	; 4693  .....8..
	defb 018h,018h,01ch,01fh,00fh,000h,000h,000h	; 469b  ........
	defb 018h,018h,038h,0f8h,0f0h,000h,000h,000h	; 46a3  ..8.....
	defb 000h,000h,000h,0ffh,0ffh,000h,000h,000h	; 46ab  ........
	defb 018h,018h,018h,018h,018h,018h,018h,018h	; 46b3  ........
	defb 092h,044h,028h,092h,028h,044h,092h,000h	; 46bb  .D(.(D..
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 46c3  ........
	defb 038h,038h,038h,030h,030h,000h,030h,000h	; 46cb  88800.0.
	defb 036h,036h,06ch,000h,000h,000h,000h,000h	; 46d3  66l.....
	defb 06ch,0feh,06ch,06ch,06ch,0feh,06ch,000h	; 46db  l.lll.l.
	defb 010h,07ch,0d0h,07ch,016h,0fch,010h,000h	; 46e3  .|.|....
	defb 062h,0a4h,0c8h,010h,026h,04ah,08ch,000h	; 46eb  b...&J..
	defb 070h,0d8h,0d8h,070h,0dah,0cch,07eh,000h	; 46f3  p..p..~.
	defb 030h,030h,060h,000h,000h,000h,000h,000h	; 46fb  00`.....
	defb 00ch,018h,030h,030h,030h,018h,00ch,000h	; 4703  ..000...
	defb 060h,030h,018h,018h,018h,030h,060h,000h	; 470b  `0...0`.
	defb 000h,06ch,038h,0feh,038h,06ch,000h,000h	; 4713  .l8.8l..
	defb 000h,018h,018h,07eh,018h,018h,000h,000h	; 471b  ...~....
	defb 000h,000h,000h,000h,000h,030h,030h,060h	; 4723  .....00`
	defb 000h,000h,000h,0feh,000h,000h,000h,000h	; 472b  ........
	defb 000h,000h,000h,000h,000h,030h,030h,000h	; 4733  .....00.
	defb 002h,004h,008h,010h,020h,040h,080h,000h	; 473b  .... @..
	defb 038h,04ch,0c6h,0c6h,0c6h,064h,038h,000h	; 4743  8L...d8.
	defb 018h,038h,018h,018h,018h,018h,07eh,000h	; 474b  .8....~.
	defb 07ch,0c6h,00eh,03ch,078h,0e0h,0feh,000h	; 4753  |..<x...
	defb 07eh,00ch,018h,03ch,006h,0c6h,07ch,000h	; 475b  ~..<..|.
	defb 01ch,03ch,06ch,0cch,0feh,00ch,00ch,000h	; 4763  .<l.....
	defb 0fch,0c0h,0fch,006h,006h,0c6h,07ch,000h	; 476b  ......|.
	defb 03ch,060h,0c0h,0fch,0c6h,0c6h,07ch,000h	; 4773  <`....|.
	defb 0feh,0c6h,00ch,018h,030h,030h,030h,000h	; 477b  ....000.
	defb 078h,0c4h,0e4h,078h,09eh,086h,07ch,000h	; 4783  x..x..|.
	defb 07ch,0c6h,0c6h,07eh,006h,00ch,078h,000h	; 478b  |..~..x.
	defb 000h,030h,030h,000h,030h,030h,000h,000h	; 4793  .00.00..
	defb 000h,030h,030h,000h,030h,030h,060h,000h	; 479b  .00.00`.
	defb 00ch,018h,030h,060h,030h,018h,00ch,000h	; 47a3  ..0`0...
	defb 000h,000h,0feh,000h,0feh,000h,000h,000h	; 47ab  ........
	defb 060h,030h,018h,00ch,018h,030h,060h,000h	; 47b3  `0...0`.
	defb 07ch,0feh,0c6h,00ch,038h,000h,038h,000h	; 47bb  |...8.8.
	defb 03ch,042h,099h,0a1h,0a1h,099h,042h,03ch	; 47c3  <B....B<
	defb 038h,06ch,0c6h,0c6h,0feh,0c6h,0c6h,000h	; 47cb  8l......
	defb 0fch,0c6h,0c6h,0fch,0c6h,0c6h,0fch,000h	; 47d3  ........
	defb 03ch,066h,0c0h,0c0h,0c0h,066h,03ch,000h	; 47db  <f...f<.
	defb 0f8h,0cch,0c6h,0c6h,0c6h,0cch,0f8h,000h	; 47e3  ........
	defb 0feh,0c0h,0c0h,0fch,0c0h,0c0h,0feh,000h	; 47eb  ........
	defb 0feh,0c0h,0c0h,0fch,0c0h,0c0h,0c0h,000h	; 47f3  ........
	defb 03eh,060h,0c0h,0ceh,0c6h,066h,03eh,000h	; 47fb  >`...f>.
	defb 0c6h,0c6h,0c6h,0feh,0c6h,0c6h,0c6h,000h	; 4803  ........
	defb 07eh,018h,018h,018h,018h,018h,07eh,000h	; 480b  ~.....~.
	defb 006h,006h,006h,006h,006h,0c6h,07ch,000h	; 4813  ......|.
	defb 0c6h,0cch,0d8h,0f0h,0f8h,0dch,0ceh,000h	; 481b  ........
	defb 060h,060h,060h,060h,060h,060h,07eh,000h	; 4823  ``````~.
	defb 0c6h,0eeh,0feh,0feh,0d6h,0c6h,0c6h,000h	; 482b  ........
	defb 0c6h,0e6h,0f6h,0feh,0deh,0ceh,0c6h,000h	; 4833  ........
	defb 07ch,0c6h,0c6h,0c6h,0c6h,0c6h,07ch,000h	; 483b  |.....|.
	defb 0fch,0c6h,0c6h,0c6h,0fch,0c0h,0c0h,000h	; 4843  ........
	defb 07ch,0c6h,0c6h,0c6h,0deh,0cch,07ah,000h	; 484b  |.....z.
	defb 0fch,0c6h,0c6h,0ceh,0f8h,0dch,0ceh,000h	; 4853  ........
	defb 078h,0cch,0c0h,07ch,006h,0c6h,07ch,000h	; 485b  x..|..|.
	defb 07eh,018h,018h,018h,018h,018h,018h,000h	; 4863  ~.......
	defb 0c6h,0c6h,0c6h,0c6h,0c6h,0c6h,07ch,000h	; 486b  ......|.
	defb 0c6h,0c6h,0c6h,0eeh,07ch,038h,010h,000h	; 4873  ....|8..
	defb 0c6h,0c6h,0d6h,0feh,0feh,0eeh,0c6h,000h	; 487b  ........
	defb 0c6h,0eeh,07ch,038h,07ch,0eeh,0c6h,000h	; 4883  ..|8|...
	defb 066h,066h,066h,03ch,018h,018h,018h,000h	; 488b  fff<....
	defb 0feh,00eh,01ch,038h,070h,0e0h,0feh,000h	; 4893  ...8p...
	defb 03ch,030h,030h,030h,030h,030h,03ch,000h	; 489b  <00000<.
	defb 080h,040h,020h,010h,008h,004h,002h,000h	; 48a3  .@ .....
	defb 078h,018h,018h,018h,018h,018h,078h,000h	; 48ab  x.....x.
	defb 038h,06ch,000h,000h,000h,000h,000h,000h	; 48b3  8l......
	defb 000h,000h,000h,07ch,000h,000h,000h,000h	; 48bb  ...|....
	defb 000h,000h,000h,000h,000h,01ch,07ch,000h	; 48c3  ......|.
	defb 000h,000h,07ch,006h,07eh,0c6h,07eh,000h	; 48cb  ..|.~.~.
	defb 0c0h,0c0h,0fch,0c6h,0c6h,0c6h,07ch,000h	; 48d3  ......|.
	defb 000h,000h,07eh,0c0h,0c0h,0c0h,07eh,000h	; 48db  ..~...~.
	defb 006h,006h,07eh,0c6h,0c6h,0c6h,07eh,000h	; 48e3  ..~...~.
	defb 000h,000h,07ch,0c6h,0feh,0c0h,07ch,000h	; 48eb  ..|...|.
	defb 00eh,018h,07eh,018h,018h,018h,018h,000h	; 48f3  ..~.....
	defb 000h,000h,07eh,0c6h,0c6h,07eh,006h,07ch	; 48fb  ..~..~.|
	defb 0c0h,0c0h,0fch,0c6h,0c6h,0c6h,0c6h,000h	; 4903  ........
	defb 018h,000h,038h,018h,018h,018h,07eh,000h	; 490b  ..8...~.
	defb 00ch,000h,01ch,00ch,00ch,00ch,00ch,078h	; 4913  .......x
	defb 0c0h,0c0h,0ceh,0fch,0f8h,0dch,0ceh,000h	; 491b  ........
	defb 038h,018h,018h,018h,018h,018h,07eh,000h	; 4923  8.....~.
	defb 000h,000h,0fch,0b6h,0b6h,0b6h,0b6h,000h	; 492b  ........
	defb 000h,000h,0fch,0c6h,0c6h,0c6h,0c6h,000h	; 4933  ........
	defb 000h,000h,07ch,0c6h,0c6h,0c6h,07ch,000h	; 493b  ..|...|.
	defb 000h,000h,0fch,0c6h,0c6h,0fch,0c0h,0c0h	; 4943  ........
	defb 000h,000h,07eh,0c6h,0c6h,07eh,006h,006h	; 494b  ..~..~..
	defb 000h,000h,06eh,070h,060h,060h,060h,000h	; 4953  ..np```.
	defb 000h,000h,07ch,0c0h,07ch,006h,0fch,000h	; 495b  ..|.|...
	defb 018h,018h,07eh,018h,018h,018h,018h,000h	; 4963  ..~.....
	defb 000h,000h,0c6h,0c6h,0c6h,0c6h,07eh,000h	; 496b  ......~.
	defb 000h,000h,066h,066h,066h,03ch,018h,000h	; 4973  ..fff<..
	defb 000h,000h,0b6h,0b6h,0b6h,0b6h,07eh,000h	; 497b  ......~.
	defb 000h,000h,0c6h,0feh,038h,0feh,0c6h,000h	; 4983  ....8...
	defb 000h,000h,0c6h,0c6h,0c6h,07eh,006h,07ch	; 498b  .....~.|
	defb 000h,000h,0feh,01ch,038h,070h,0feh,000h	; 4993  ....8p..
	defb 00ch,018h,018h,030h,018h,018h,00ch,000h	; 499b  ...0....
	defb 018h,018h,018h,000h,018h,018h,018h,000h	; 49a3  ........
	defb 060h,030h,030h,018h,030h,030h,060h,000h	; 49ab  `00.00`.
	defb 000h,000h,070h,0bah,01ch,000h,000h,000h	; 49b3  ..p.....
	defb 0feh,0feh,0feh,0feh,0feh,0feh,0feh,000h	; 49bb  ........
	defb 010h,010h,0eeh,044h,028h,054h,06ch,000h	; 49c3  ...D(Tl.
	defb 010h,010h,0feh,07ch,038h,07ch,0c6h,000h	; 49cb  ...|8|..
	defb 038h,044h,092h,0aah,092h,044h,038h,000h	; 49d3  8D...D8.
	defb 010h,038h,07ch,0feh,07ch,038h,010h,000h	; 49db  .8|.|8..
	defb 038h,044h,082h,082h,082h,044h,038h,000h	; 49e3  8D...D8.
	defb 038h,07ch,0feh,0feh,0feh,07ch,038h,000h	; 49eb  8|...|8.
	defb 0feh,060h,0feh,07ch,0cch,0c0h,07eh,000h	; 49f3  .`.|..~.
	defb 000h,000h,07ch,030h,02ch,054h,06ch,000h	; 49fb  ..|0,Tl.
	defb 000h,000h,048h,04ch,044h,060h,020h,000h	; 4a03  ..HLD` .
	defb 000h,000h,038h,000h,078h,00ch,038h,000h	; 4a0b  ..8.x.8.
	defb 000h,000h,018h,07ch,018h,030h,05ch,000h	; 4a13  ...|.0\.
	defb 000h,000h,078h,014h,038h,054h,024h,000h	; 4a1b  ..x.8T$.
	defb 000h,000h,028h,078h,024h,028h,020h,000h	; 4a23  ..(x$( .
	defb 000h,000h,010h,058h,074h,054h,058h,000h	; 4a2b  ...XtTX.
	defb 000h,000h,018h,01ch,038h,058h,034h,000h	; 4a33  ....8X4.
	defb 000h,000h,078h,00ch,00ch,00ch,038h,000h	; 4a3b  ..x...8.
	defb 008h,00ch,07ah,041h,07ah,00ch,008h,000h	; 4a43  ..zAz...
	defb 0feh,020h,07ch,0aeh,0b6h,0a6h,04ch,000h	; 4a4b  . |...L.
	defb 088h,084h,086h,086h,0c6h,0e0h,040h,000h	; 4a53  ......@.
	defb 038h,000h,0fch,006h,006h,00ch,078h,000h	; 4a5b  8.....x.
	defb 038h,000h,0feh,01ch,038h,078h,0ceh,000h	; 4a63  8...8x..
	defb 0fah,032h,07ch,0b6h,0b6h,0b6h,06ch,000h	; 4a6b  .2|...l.
	defb 044h,0f2h,05ah,058h,058h,098h,030h,000h	; 4a73  D.ZXX.0.
	defb 0feh,00ch,0feh,00ch,0c6h,0c0h,078h,000h	; 4a7b  ......x.
	defb 018h,030h,060h,060h,030h,018h,00ch,000h	; 4a83  .0``0...
	defb 08ch,0beh,08ch,08ch,08ch,00ch,038h,000h	; 4a8b  ......8.
	defb 07ch,006h,000h,000h,080h,0c0h,07eh,000h	; 4a93  |.....~.
	defb 00ch,0feh,00ch,00ch,0c6h,0c0h,078h,000h	; 4a9b  ......x.
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,062h,03ch,000h	; 4aa3  .....b<.
	defb 0feh,03ch,04ch,04ch,03ch,00ch,078h,000h	; 4aab  .<LL<.x.
	defb 06ch,0feh,06ch,06ch,060h,060h,03ch,000h	; 4ab3  l.ll``<.
	defb 0feh,00ch,0feh,030h,060h,060h,03eh,000h	; 4abb  ...0``>.
	defb 0feh,0feh,07ch,07ch,038h,038h,010h,000h	; 4ac3  ..||88..
	defb 000h,000h,000h,060h,090h,090h,060h,000h	; 4acb  ...`..`.
	defb 00fh,008h,008h,008h,000h,000h,000h,000h	; 4ad3  ........
	defb 000h,000h,000h,010h,010h,010h,0f0h,000h	; 4adb  ........
	defb 000h,000h,000h,080h,040h,060h,030h,000h	; 4ae3  ....@`0.
	defb 000h,000h,010h,038h,010h,000h,000h,000h	; 4aeb  ...8....
	defb 0feh,006h,006h,0feh,006h,00ch,038h,000h	; 4af3  ......8.
	defb 000h,000h,07ch,034h,038h,030h,060h,000h	; 4afb  ..|480`.
	defb 000h,000h,00ch,018h,078h,018h,018h,000h	; 4b03  ....x...
	defb 000h,000h,010h,07ch,04ch,00ch,018h,000h	; 4b0b  ...|L...
	defb 000h,000h,03ch,018h,018h,018h,07ch,000h	; 4b13  ..<...|.
	defb 000h,000h,00ch,03eh,00ch,01ch,024h,000h	; 4b1b  ...>..$.
	defb 000h,000h,010h,03eh,014h,018h,018h,000h	; 4b23  ...>....
	defb 000h,000h,038h,018h,018h,018h,07ch,000h	; 4b2b  ..8...|.
	defb 000h,000h,07ch,00ch,07ch,00ch,07ch,000h	; 4b33  ..|.|.|.
	defb 000h,000h,054h,054h,004h,00ch,038h,000h	; 4b3b  ..TT..8.
	defb 000h,000h,000h,0feh,000h,000h,000h,000h	; 4b43  ........
	defb 0feh,006h,034h,038h,030h,030h,060h,000h	; 4b4b  ..4800`.
	defb 006h,00ch,018h,038h,0f8h,018h,018h,000h	; 4b53  ...8....
	defb 018h,0feh,0c6h,0c6h,006h,00ch,078h,000h	; 4b5b  ......x.
	defb 07eh,018h,018h,018h,018h,018h,0feh,000h	; 4b63  ~.......
	defb 00ch,0feh,00ch,01ch,03ch,06ch,0cch,000h	; 4b6b  ....<l..
	defb 030h,0feh,036h,036h,066h,04eh,084h,000h	; 4b73  0.66fN..
	defb 030h,0feh,038h,038h,0feh,018h,018h,000h	; 4b7b  0.88....
	defb 07eh,066h,0c6h,006h,006h,00ch,038h,000h	; 4b83  ~f....8.
	defb 060h,07eh,06ch,0cch,00ch,00ch,018h,000h	; 4b8b  `~l.....
	defb 0feh,006h,006h,006h,006h,006h,0feh,000h	; 4b93  ........
	defb 06ch,0feh,06ch,06ch,00ch,00ch,038h,000h	; 4b9b  l.ll..8.
	defb 0e6h,006h,0e6h,006h,006h,00ch,0f8h,000h	; 4ba3  ........
	defb 0feh,006h,00ch,018h,03ch,066h,086h,000h	; 4bab  ....<f..
	defb 060h,0feh,066h,06ch,060h,060h,03eh,000h	; 4bb3  `.fl``>.
	defb 0c6h,0c6h,066h,006h,00ch,018h,070h,000h	; 4bbb  ..f...p.
	defb 07eh,066h,0e6h,03eh,00eh,00ch,038h,000h	; 4bc3  ~f.>..8.
	defb 006h,07eh,018h,0feh,018h,018h,070h,000h	; 4bcb  .~....p.
	defb 0b6h,0b6h,0b6h,006h,006h,00ch,078h,000h	; 4bd3  ......x.
	defb 07ch,000h,0feh,018h,018h,018h,030h,000h	; 4bdb  |.....0.
	defb 060h,060h,060h,078h,06eh,066h,060h,000h	; 4be3  ```xnf`.
	defb 018h,0feh,018h,018h,018h,018h,070h,000h	; 4beb  ......p.
	defb 07ch,000h,000h,000h,000h,000h,0feh,000h	; 4bf3  |.......
	defb 0feh,006h,006h,066h,01ch,03ch,0e6h,000h	; 4bfb  ...f.<..
	defb 018h,0feh,006h,01ch,03eh,0fah,018h,000h	; 4c03  ....>...
	defb 006h,006h,006h,00eh,01ch,038h,0e0h,000h	; 4c0b  .....8..
	defb 068h,06ch,066h,066h,066h,046h,086h,000h	; 4c13  hlfffF..
	defb 0c0h,0feh,0c0h,0c0h,0c0h,0c6h,07eh,000h	; 4c1b  ......~.
	defb 000h,0feh,006h,006h,00ch,038h,0e0h,000h	; 4c23  .....8..
	defb 000h,030h,078h,0cch,086h,002h,000h,000h	; 4c2b  .0x.....
	defb 030h,0feh,030h,030h,0b4h,0b6h,0b6h,000h	; 4c33  0.00....
	defb 0feh,006h,046h,03ch,018h,00ch,00ch,000h	; 4c3b  ..F<....
	defb 0fch,006h,070h,01ch,000h,0fch,00eh,000h	; 4c43  ..p.....
	defb 030h,030h,060h,06ch,0c6h,0deh,0e6h,000h	; 4c4b  00`l....
	defb 006h,006h,026h,018h,018h,036h,0c2h,000h	; 4c53  ..&..6..
	defb 07ch,030h,0feh,030h,030h,030h,01ch,000h	; 4c5b  |0.000..
	defb 060h,0feh,066h,06ch,030h,030h,030h,000h	; 4c63  `.fl000.
	defb 078h,018h,018h,018h,018h,018h,0feh,000h	; 4c6b  x.......
	defb 0feh,006h,006h,0feh,006h,006h,0feh,000h	; 4c73  ........
	defb 07ch,000h,0feh,006h,006h,00ch,078h,000h	; 4c7b  |.....x.
	defb 0c6h,0c6h,0c6h,0c6h,006h,00ch,038h,000h	; 4c83  ......8.
	defb 058h,058h,058h,058h,05ah,05eh,098h,000h	; 4c8b  XXXXZ^..
	defb 0c0h,0c0h,0c0h,0c2h,0c2h,0c4h,0f8h,000h	; 4c93  ........
	defb 0feh,0c6h,0c6h,0c6h,0c6h,0c6h,0feh,000h	; 4c9b  ........
	defb 0feh,0feh,0c6h,0c6h,006h,00ch,078h,000h	; 4ca3  ......x.
	defb 0e6h,006h,006h,006h,006h,00ch,0f8h,000h	; 4cab  ........
	defb 000h,000h,000h,000h,002h,009h,005h,004h	; 4cb3  ........
	defb 000h,000h,000h,000h,006h,009h,009h,006h	; 4cbb  ........
	defb 060h,0feh,040h,0deh,0c0h,0d0h,0ceh,000h	; 4cc3  `.@.....
	defb 060h,0feh,060h,07ch,006h,006h,0fch,000h	; 4ccb  `.`|....
	defb 0fch,006h,006h,006h,006h,00ch,078h,000h	; 4cd3  ......x.
	defb 0feh,018h,030h,060h,060h,060h,03ch,000h	; 4cdb  ..0```<.
	defb 060h,060h,07eh,0e0h,0c0h,0c0h,07eh,000h	; 4ce3  ``~...~.
	defb 060h,0feh,048h,0ceh,0dch,0f3h,01ch,000h	; 4ceb  `.H.....
	defb 0ceh,0d0h,0c0h,0c0h,0c0h,0f0h,04eh,000h	; 4cf3  ......N.
	defb 048h,07ch,0d6h,0b6h,0aeh,0d6h,04ah,000h	; 4cfb  H|....J.
	defb 020h,0fch,026h,066h,06eh,0f6h,0aah,000h	; 4d03   .&fn...
	defb 038h,06ch,0a6h,0a6h,0a6h,0a6h,04ch,000h	; 4d0b  8l....L.
	defb 08ch,0beh,08ch,08ch,0bch,0eeh,0bah,000h	; 4d13  ........
	defb 0f0h,020h,04eh,0c4h,0c6h,0c6h,07ch,000h	; 4d1b  . N...|.
	defb 078h,00ch,038h,09ah,09ah,09ah,030h,000h	; 4d23  x.8...0.
	defb 000h,030h,078h,0cch,086h,002h,000h,000h	; 4d2b  .0x.....
	defb 0beh,08ch,0beh,08ch,0bch,0ceh,0b6h,000h	; 4d33  ........
	defb 0feh,00ch,0feh,00ch,07ch,0ceh,07ah,000h	; 4d3b  ....|.z.
	defb 0f0h,034h,034h,07eh,0b4h,0b4h,064h,000h	; 4d43  .44~..d.
	defb 034h,0fah,032h,070h,0b2h,0b2h,07ch,000h	; 4d4b  4.2p..|.
	defb 07ah,06ch,0aeh,0b6h,0b6h,0a6h,04ch,000h	; 4d53  zl....L.
	defb 030h,0feh,030h,0feh,030h,030h,01eh,000h	; 4d5b  0.0.00..
	defb 06ch,0fch,066h,066h,06ch,060h,060h,000h	; 4d63  l.ffl``.
	defb 010h,0bch,0d6h,096h,096h,0b6h,09ch,000h	; 4d6b  ........
	defb 018h,01eh,018h,018h,07ch,09eh,076h,000h	; 4d73  ....|.v.
	defb 0e0h,000h,0c0h,0fch,006h,006h,0fch,000h	; 4d7b  ........
	defb 0c6h,0c6h,0e6h,0c6h,006h,00ch,038h,000h	; 4d83  ......8.
	defb 0feh,00ch,03ch,006h,076h,0deh,07ch,000h	; 4d8b  ..<.v.|.
	defb 024h,0ech,03ch,06ch,06ch,0eeh,0a4h,000h	; 4d93  $.<ll...
	defb 0feh,00ch,03ch,006h,006h,086h,07ch,000h	; 4d9b  ..<...|.
	defb 020h,0fch,026h,066h,066h,0e6h,0ach,000h	; 4da3   .&ff...
	defb 030h,030h,060h,062h,0f2h,0d2h,0cch,000h	; 4dab  00`b....
	defb 010h,028h,028h,044h,044h,082h,0feh,000h	; 4db3  .((DD...
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 4dbb  ........

; ----------------------------------------------------------------------
; DATOS portada_formas: Las 184 formas del rotulo de la portada
;   0x4dc3..0x5383  (1472 bytes)
DATA_portada_formas:
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 4dc3  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 4dcb  ........
	defb 000h,07fh,0ffh,0ffh,0f0h,0e0h,0e0h,0e0h	; 4dd3  ........
	defb 000h,0feh,0feh,0ffh,007h,003h,003h,001h	; 4ddb  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 4de3  ........
	defb 001h,000h,000h,000h,000h,000h,000h,000h	; 4deb  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 4df3  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 4dfb  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 4e03  ........
	defb 000h,006h,00fh,00fh,00fh,00fh,00fh,00fh	; 4e0b  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 4e13  ........
	defb 00eh,00eh,00eh,00eh,00eh,00eh,00eh,00eh	; 4e1b  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 4e23  ........
	defb 00eh,00eh,00eh,00eh,00eh,01eh,07eh,0fch	; 4e2b  ......~.
	defb 0e3h,0e7h,0ffh,0ffh,0fch,0f8h,060h,000h	; 4e33  ......`.
	defb 0f0h,0e0h,080h,000h,000h,000h,000h,000h	; 4e3b  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 4e43  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 4e4b  ........
	defb 000h,007h,00fh,00fh,00fh,08eh,08eh,0ceh	; 4e53  ........
	defb 000h,0ffh,0ffh,0ffh,001h,000h,000h,000h	; 4e5b  ........
	defb 0ceh,0eeh,0eeh,07eh,07eh,03eh,03eh,01eh	; 4e63  ...~~>>.
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 4e6b  ........
	defb 01eh,00ch,000h,000h,000h,000h,000h,000h	; 4e73  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 4e7b  ........
	defb 000h,000h,000h,000h,080h,080h,0c0h,0c0h	; 4e83  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 4e8b  ........
	defb 0e0h,0e0h,070h,070h,038h,039h,01fh,01fh	; 4e93  ..pp89..
	defb 003h,007h,01fh,03fh,0fch,0f8h,0e0h,0c0h	; 4e9b  ...?....
	defb 00fh,006h,000h,000h,000h,000h,000h,000h	; 4ea3  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 4eab  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 4eb3  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 4ebb  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 4ec3  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 4ecb  ........
	defb 000h,0c0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 4ed3  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 4edb  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 4ee3  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 4eeb  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 4ef3  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 4efb  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 4f03  ........
	defb 000h,000h,000h,030h,040h,080h,000h,000h	; 4f0b  ...0@...
	defb 0e0h,0e0h,080h,000h,000h,000h,000h,000h	; 4f13  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 4f1b  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 4f23  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 4f2b  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 4f33  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 4f3b  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 4f43  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 4f4b  ........
	defb 000h,07fh,0ffh,0ffh,0ffh,0ffh,0fch,0f8h	; 4f53  ........
	defb 000h,0ffh,0ffh,0ffh,0ffh,0ffh,000h,000h	; 4f5b  ........
	defb 0f8h,0f8h,0f8h,0f8h,0f8h,0f8h,0f8h,0f8h	; 4f63  ........
	defb 000h,07fh,0ffh,0ffh,0ffh,07fh,007h,01fh	; 4f6b  ........
	defb 0f8h,0f8h,0f9h,0ffh,0ffh,0ffh,0ffh,0ffh	; 4f73  ........
	defb 03fh,0ffh,0ffh,0ffh,0fch,0f8h,0e0h,0c0h	; 4f7b  ?.......
	defb 0ffh,0feh,0f8h,070h,000h,000h,000h,000h	; 4f83  ...p....
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 4f8b  ........
	defb 000h,007h,01ch,030h,040h,000h,000h,000h	; 4f93  ...0@...
	defb 0fch,0ffh,01fh,007h,003h,003h,001h,001h	; 4f9b  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 4fa3  ........
	defb 001h,003h,003h,007h,007h,00eh,01ch,038h	; 4fab  .......8
	defb 000h,000h,001h,007h,01fh,07fh,07fh,000h	; 4fb3  ........
	defb 070h,0e0h,080h,000h,0ffh,0ffh,0ffh,000h	; 4fbb  p.......
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 4fc3  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 4fcb  ........
	defb 000h,0f0h,0f8h,0f8h,0f8h,0f8h,0f0h,000h	; 4fd3  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 4fdb  ........
	defb 000h,0f0h,0f8h,0f8h,0f8h,0f8h,0f8h,0f8h	; 4fe3  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 4feb  ........
	defb 0f0h,0e0h,080h,000h,000h,000h,000h,000h	; 4ff3  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 4ffb  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 5003  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 500b  ........
	defb 000h,000h,080h,080h,0c0h,0c0h,0c0h,0c0h	; 5013  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 501b  ........
	defb 0c0h,0c0h,080h,080h,000h,000h,000h,000h	; 5023  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 502b  ........
	defb 000h,000h,000h,010h,0f0h,0f0h,0f0h,000h	; 5033  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 503b  ........
	defb 066h,076h,07eh,07eh,06eh,066h,000h,000h	; 5043  fv~~nf..
	defb 031h,079h,0cdh,0cdh,0fdh,0cdh,000h,000h	; 504b  1y......
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 5053  ........
	defb 000h,000h,0f9h,0cch,0cch,0cch,0cch,0f9h	; 505b  ........
	defb 08ch,0ddh,0fdh,0adh,08dh,08ch,000h,000h	; 5063  ........
	defb 0f1h,09bh,083h,083h,09bh,0f1h,000h,000h	; 506b  ........
	defb 000h,000h,0e7h,0cch,0c6h,0c1h,0cch,0e7h	; 5073  ........
	defb 000h,000h,099h,0dbh,01eh,09eh,0dbh,099h	; 507b  ........
	defb 0e0h,030h,030h,030h,030h,0e0h,000h,000h	; 5083  .0000...
	defb 007h,00ch,00ch,00ch,00ch,007h,000h,000h	; 508b  ........
	defb 000h,000h,080h,000h,000h,000h,000h,080h	; 5093  ........
	defb 000h,000h,00ch,00eh,00fh,00dh,00ch,00ch	; 509b  ........
	defb 08fh,0d9h,019h,019h,0d9h,08fh,000h,000h	; 50a3  ........
	defb 031h,0bbh,0bfh,0b5h,0b1h,031h,000h,000h	; 50ab  1....1..
	defb 000h,000h,063h,0e7h,0ech,06ch,06fh,06ch	; 50b3  ..c..lol
	defb 000h,000h,00fh,098h,0d8h,0dbh,0d9h,0cfh	; 50bb  ........
	defb 0b1h,0bbh,0bfh,0b5h,0b1h,0b1h,000h,000h	; 50c3  ........
	defb 0b3h,0b3h,0b3h,0b3h,0b3h,09eh,000h,000h	; 50cb  ........
	defb 000h,000h,08ch,01eh,033h,0b3h,0bfh,0b3h	; 50d3  ....3...
	defb 000h,000h,07eh,006h,01ch,038h,060h,07eh	; 50db  ..~..8`~
	defb 066h,076h,07eh,07eh,06eh,066h,000h,000h	; 50e3  fv~~nf..
	defb 0f7h,061h,061h,061h,061h,0f1h,000h,000h	; 50eb  .aaaa...
	defb 000h,000h,0f6h,067h,067h,067h,066h,0f6h	; 50f3  ...gggf.
	defb 000h,000h,06fh,06ch,0efh,0ech,0ech,06fh	; 50fb  ..ol...o
	defb 0ech,08ch,08ch,087h,083h,083h,000h,000h	; 5103  ........
	defb 0c0h,0c0h,0c0h,080h,000h,000h,000h,000h	; 510b  ........
	defb 000h,000h,0c0h,000h,080h,000h,000h,0c0h	; 5113  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 511b  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 5123  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 512b  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 5133  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 513b  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 5143  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 514b  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 5153  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 515b  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 5163  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 516b  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 5173  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 517b  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 5183  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 518b  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 5193  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 519b  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 51a3  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 51ab  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 51b3  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 51bb  ........
	defb 000h,01fh,03fh,070h,060h,060h,060h,060h	; 51c3  ..?p````
	defb 000h,0ffh,0ffh,000h,000h,000h,000h,000h	; 51cb  ........
	defb 060h,060h,060h,060h,060h,060h,060h,060h	; 51d3  ````````
	defb 0ffh,0ffh,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h	; 51db  ........
	defb 060h,060h,060h,060h,060h,060h,060h,060h	; 51e3  ````````
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0ffh,0ffh	; 51eb  ........
	defb 060h,060h,060h,060h,070h,03fh,01fh,000h	; 51f3  ````p?..
	defb 000h,000h,000h,000h,000h,0ffh,0ffh,000h	; 51fb  ........
	defb 000h,0f0h,0feh,00fh,001h,000h,000h,000h	; 5203  ........
	defb 000h,000h,000h,080h,0c0h,060h,030h,030h	; 520b  .....`00
	defb 0c0h,0f0h,038h,01ch,00eh,006h,006h,006h	; 5213  ..8.....
	defb 018h,018h,018h,00ch,00ch,00ch,00ch,00ch	; 521b  ........
	defb 006h,006h,006h,00eh,01ch,038h,0f0h,0c0h	; 5223  .....8..
	defb 00ch,00ch,00ch,00ch,00ch,018h,018h,018h	; 522b  ........
	defb 000h,000h,000h,001h,00fh,0feh,0f0h,000h	; 5233  ........
	defb 030h,030h,060h,0c0h,080h,000h,000h,000h	; 523b  00`.....
	defb 000h,00fh,01fh,038h,030h,030h,030h,030h	; 5243  ...80000
	defb 000h,0e0h,0f0h,038h,018h,018h,018h,018h	; 524b  ...8....
	defb 030h,030h,030h,030h,030h,030h,030h,030h	; 5253  00000000
	defb 018h,018h,018h,018h,018h,018h,018h,018h	; 525b  ........
	defb 030h,030h,030h,030h,030h,030h,030h,030h	; 5263  00000000
	defb 018h,018h,018h,018h,018h,018h,018h,018h	; 526b  ........
	defb 030h,030h,030h,030h,038h,01fh,00fh,000h	; 5273  00008...
	defb 018h,018h,018h,018h,038h,0f0h,0e0h,000h	; 527b  ....8...
	defb 000h,000h,003h,00fh,01ch,018h,030h,030h	; 5283  ......00
	defb 000h,07fh,0ffh,080h,000h,000h,000h,07fh	; 528b  ........
	defb 030h,061h,061h,060h,060h,030h,030h,01ch	; 5293  0aa``00.
	defb 0ffh,080h,080h,0fch,07fh,003h,000h,000h	; 529b  ........
	defb 00fh,003h,000h,006h,01fh,039h,060h,060h	; 52a3  .....9``
	defb 000h,0e0h,0fch,01fh,003h,080h,0e0h,07fh	; 52ab  ........
	defb 060h,030h,018h,00eh,007h,001h,000h,000h	; 52b3  `0......
	defb 01fh,000h,000h,000h,0c0h,0ffh,03fh,000h	; 52bb  ......?.
	defb 000h,0c0h,0f8h,03eh,007h,001h,000h,080h	; 52c3  ...>....
	defb 000h,000h,000h,001h,001h,081h,0c1h,061h	; 52cb  .......a
	defb 0e0h,070h,019h,00fh,086h,0f0h,07ch,00fh	; 52d3  .p....|.
	defb 061h,061h,0c1h,081h,001h,001h,001h,001h	; 52db  aa......
	defb 003h,000h,000h,0e0h,0f0h,018h,018h,0f0h	; 52e3  ........
	defb 081h,0c1h,0c1h,061h,061h,061h,061h,0c1h	; 52eb  ...aaaa.
	defb 0e0h,000h,001h,003h,01fh,0fch,0e0h,000h	; 52f3  ........
	defb 0c1h,0c1h,081h,081h,001h,000h,000h,000h	; 52fb  ........
	defb 000h,07fh,0ffh,0c1h,080h,080h,080h,080h	; 5303  ........
	defb 000h,000h,080h,0c0h,0c1h,0c3h,0c6h,0cch	; 530b  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 5313  ........
	defb 0d8h,0f0h,0e0h,0c0h,080h,000h,000h,000h	; 531b  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 5323  ........
	defb 000h,000h,000h,018h,038h,06ch,0c6h,0c6h	; 532b  ....8l..
	defb 080h,080h,080h,080h,0c1h,0ffh,07fh,000h	; 5333  ........
	defb 0c3h,0c1h,0c1h,0c0h,0c0h,080h,000h,000h	; 533b  ........
	defb 000h,038h,07ch,0c6h,083h,001h,001h,001h	; 5343  .8|.....
	defb 000h,000h,000h,000h,000h,080h,080h,080h	; 534b  ........
	defb 003h,006h,00ch,018h,030h,060h,0c0h,060h	; 5353  ....0`.`
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 535b  ........
	defb 030h,030h,018h,00ch,00ch,006h,003h,003h	; 5363  00......
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 536b  ........
	defb 001h,081h,081h,0c1h,067h,07eh,038h,000h	; 5373  ....g~8.
	defb 080h,080h,080h,080h,000h,000h,000h,000h	; 537b  ........

; ----------------------------------------------------------------------
; DATOS portada_colores: Sus colores
;   0x5383..0x5943  (1472 bytes)
DATA_portada_colores:
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 5383  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 538b  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 5393  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 539b  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 53a3  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 53ab  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 53b3  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 53bb  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 53c3  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 53cb  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 53d3  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 53db  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 53e3  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 53eb  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 53f3  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 53fb  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 5403  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 540b  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 5413  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 541b  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 5423  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 542b  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 5433  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 543b  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 5443  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 544b  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 5453  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 545b  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 5463  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 546b  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 5473  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 547b  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 5483  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 548b  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 5493  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 549b  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 54a3  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 54ab  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 54b3  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 54bb  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 54c3  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 54cb  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 54d3  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 54db  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 54e3  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 54eb  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 54f3  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 54fb  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 5503  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 550b  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 5513  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 551b  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 5523  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 552b  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 5533  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 553b  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 5543  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 554b  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 5553  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 555b  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 5563  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 556b  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 5573  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 557b  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 5583  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 558b  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 5593  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 559b  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 55a3  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 55ab  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 55b3  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 55bb  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 55c3  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 55cb  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 55d3  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 55db  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 55e3  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 55eb  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 55f3  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 55fb  ........
	defb 0f0h,0f0h,0f0h,0f0h,0e0h,0e0h,0f0h,0f0h	; 5603  ........
	defb 0f0h,0f0h,0f0h,0f0h,0e0h,0e0h,0f0h,0f0h	; 560b  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 5613  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0e0h,0e0h	; 561b  ........
	defb 0f0h,0f0h,0f0h,0f0h,0e0h,0e0h,0f0h,0f0h	; 5623  ........
	defb 0f0h,0f0h,0f0h,0f0h,0e0h,0e0h,0f0h,0f0h	; 562b  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0e0h,0e0h	; 5633  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0e0h,0e0h	; 563b  ........
	defb 0f0h,0f0h,0f0h,0f0h,0e0h,0e0h,0f0h,0f0h	; 5643  ........
	defb 0f0h,0f0h,0f0h,0f0h,0e0h,0e0h,0f0h,0f0h	; 564b  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 5653  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0e0h,0e0h	; 565b  ........
	defb 0f0h,0f0h,0f0h,0f0h,0e0h,0e0h,0f0h,0f0h	; 5663  ........
	defb 0f0h,0f0h,0f0h,0f0h,0e0h,0e0h,0f0h,0f0h	; 566b  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0e0h,0e0h	; 5673  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0e0h,0e0h	; 567b  ........
	defb 0f0h,0f0h,0f0h,0f0h,0e0h,0e0h,0f0h,0f0h	; 5683  ........
	defb 0f0h,0f0h,0f0h,0f0h,0e0h,0e0h,0f0h,0f0h	; 568b  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0e0h,0e0h	; 5693  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0e0h,0e0h	; 569b  ........
	defb 0f0h,0f0h,0f0h,0f0h,0e0h,0e0h,0f0h,0f0h	; 56a3  ........
	defb 0f0h,0f0h,0f0h,0f0h,0e0h,0e0h,0f0h,0f0h	; 56ab  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0e0h,0e0h	; 56b3  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0e0h,0e0h	; 56bb  ........
	defb 0f0h,0f0h,0f0h,0f0h,0e0h,0e0h,0f0h,0f0h	; 56c3  ........
	defb 0f0h,0f0h,0f0h,0f0h,0e0h,0e0h,0f0h,0f0h	; 56cb  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0e0h,0e0h	; 56d3  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 56db  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 56e3  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 56eb  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 56f3  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 56fb  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 5703  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 570b  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 5713  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 571b  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 5723  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 572b  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 5733  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 573b  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 5743  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 574b  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 5753  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 575b  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 5763  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 576b  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 5773  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 577b  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 5783  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 578b  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 5793  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 579b  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 57a3  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 57ab  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 57b3  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 57bb  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 57c3  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 57cb  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 57d3  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 57db  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 57e3  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 57eb  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 57f3  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 57fb  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 5803  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 580b  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 5813  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 581b  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 5823  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 582b  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 5833  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 583b  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 5843  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 584b  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 5853  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 585b  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 5863  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 586b  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 5873  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 587b  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 5883  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 588b  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 5893  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 589b  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 58a3  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 58ab  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 58b3  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 58bb  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 58c3  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 58cb  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 58d3  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 58db  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 58e3  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 58eb  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 58f3  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 58fb  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 5903  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 590b  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 5913  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 591b  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 5923  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 592b  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 5933  ........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 593b  ........

; ----------------------------------------------------------------------
; DATOS portada_nombres: La pantalla de la portada, 24 filas de 32
;   0x5943..0x5c43  (768 bytes)
DATA_portada_nombres:
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h,001h,010h,011h,020h,030h,031h,040h,041h,0ffh,0ffh,0ffh,0ffh	; 5943  ....................... 01@A....
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,080h,081h,088h,089h,090h,091h,098h,099h,0a0h,0a1h,0a8h,0a9h,0b0h,0b1h,002h,003h,012h,013h,022h,032h,033h,042h,0ffh,0ffh,0ffh,0ffh,0ffh	; 5963  ......................."23B.....
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,082h,083h,08ah,08bh,092h,093h,09ah,09bh,0a2h,0a3h,0aah,0abh,0b2h,0b3h,004h,005h,014h,015h,024h,034h,035h,044h,04bh,0ffh,0ffh,0ffh,0ffh	; 5983  .......................$45DK....
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,084h,085h,08ch,08dh,094h,095h,09ch,09dh,0a4h,0a5h,0ach,0adh,0b4h,0b5h,006h,007h,016h,017h,026h,036h,037h,046h,0ffh,0ffh,0ffh,0ffh,0ffh	; 59a3  .......................&67F.....
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,086h,087h,08eh,08fh,096h,097h,09eh,09fh,0a6h,0a7h,0aeh,0afh,0b6h,0b7h,008h,009h,018h,019h,028h,038h,039h,048h,0ffh,0ffh,0ffh,0ffh,0ffh	; 59c3  .......................(89H.....
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,00ah,00bh,01ah,01bh,02ah,03ah,03bh,04ah,04bh,0ffh,0ffh,0ffh,0ffh	; 59e3  .......................*:.JK....
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,050h,051h,054h,055h,058h,059h,05ch,05dh,060h,061h,064h,065h,068h,069h,00ch,00dh,01ch,01dh,02ch,03ch,03dh,04ch,04dh,0ffh,0ffh,0ffh,0ffh	; 5a03  .....PQTUXY\]`adehi....,<=LM....
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,052h,053h,056h,057h,05ah,05bh,05eh,05fh,062h,063h,066h,067h,06ah,06bh,00eh,00fh,01eh,01fh,02eh,03eh,03fh,04eh,04fh,0ffh,0ffh,0ffh,0ffh	; 5a23  .....RSVWZ[^_bcfgjk.....>?NO....
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5a43  ................................
	defb 0ffh,019h,01dh,01dh,01dh,01dh,01dh,01dh,01dh,01dh,01dh,01dh,01dh,01dh,01dh,01dh,01dh,01dh,01dh,01dh,01dh,01dh,01dh,01dh,01dh,01dh,01dh,01dh,01dh,01dh,01ah,0ffh	; 5a63  ................................
	defb 0ffh,01eh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,01eh,0ffh	; 5a83  ................................
	defb 0ffh,01eh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,01eh,0ffh	; 5aa3  ................................
	defb 0ffh,01eh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,01eh,0ffh	; 5ac3  ................................
	defb 0ffh,01eh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,01eh,0ffh	; 5ae3  ................................
	defb 0ffh,01eh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,01eh,0ffh	; 5b03  ................................
	defb 0ffh,01bh,01dh,01dh,01dh,01dh,01dh,01dh,01dh,01dh,01dh,01dh,01dh,01dh,01dh,01dh,01dh,01dh,01dh,01dh,01dh,01dh,01dh,01dh,01dh,01dh,01dh,01dh,01dh,01dh,01ch,0ffh	; 5b23  ................................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5b43  ................................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,050h,052h,045h,053h,053h,0ffh,04bh,045h,059h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5b63  ...........PRESS.KEY............
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5b83  ................................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,010h,011h,012h,013h,014h,015h,016h,017h,018h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5ba3  ................................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5bc3  ................................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,040h,0ffh,031h,039h,039h,030h,0ffh,04eh,041h,04dh,043h,04fh,0ffh,04ch,054h,044h,02eh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5be3  ........@.1990.NAMCO.LTD........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,041h,04ch,04ch,0ffh,052h,049h,047h,048h,054h,053h,0ffh,052h,045h,053h,045h,052h,056h,045h,044h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5c03  .......ALL.RIGHTS.RESERVED......
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5c23  ................................

; ----------------------------------------------------------------------
; DATOS logo_formas: Los 33 caracteres del logotipo del principio
;   0x5c43..0x5d4b  (264 bytes)
DATA_logo_formas:
	defb 0ffh,0ffh,0ffh,0ffh,0f0h,0f0h,0f0h,0f0h	; 5c43  ........
	defb 0fch,0feh,0ffh,0ffh,00fh,00fh,00fh,00fh	; 5c4b  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 5c53  ........
	defb 00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh	; 5c5b  ........
	defb 003h,003h,003h,003h,000h,000h,003h,007h	; 5c63  ........
	defb 0ffh,0ffh,0ffh,0ffh,000h,000h,0ffh,0ffh	; 5c6b  ........
	defb 00fh,00fh,00fh,00fh,00fh,00fh,007h,003h	; 5c73  ........
	defb 0ffh,0ffh,000h,000h,0ffh,0ffh,0ffh,0ffh	; 5c7b  ........
	defb 0f0h,0f8h,0fch,0fch,0fch,0fch,0fch,0fch	; 5c83  ........
	defb 03fh,03fh,03fh,03fh,03ch,03ch,03ch,03ch	; 5c8b  ????<<<<
	defb 0fch,0fch,0fch,0fch,0fch,0fch,0fch,0fch	; 5c93  ........
	defb 03ch,03ch,03ch,03ch,03ch,03ch,03ch,03ch	; 5c9b  <<<<<<<<
	defb 0ffh,0ffh,0ffh,0ffh,03ch,03ch,03ch,03ch	; 5ca3  ....<<<<
	defb 0f0h,0f8h,0fch,0fch,03ch,03ch,03ch,03ch	; 5cab  ....<<<<
	defb 03ch,03ch,03ch,03ch,03ch,03ch,03ch,03ch	; 5cb3  <<<<<<<<
	defb 03ch,03ch,03ch,03ch,03ch,03ch,03ch,03ch	; 5cbb  <<<<<<<<
	defb 00fh,01fh,03fh,03fh,03ch,03ch,03ch,03ch	; 5cc3  ..??<<<<
	defb 0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h	; 5ccb  ........
	defb 03ch,03ch,03ch,03ch,03fh,03fh,01fh,00fh	; 5cd3  <<<<??..
	defb 000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh	; 5cdb  ........
	defb 0c0h,0c1h,0c3h,0c3h,003h,003h,003h,003h	; 5ce3  ........
	defb 0ffh,0ffh,0ffh,0ffh,0c0h,0c0h,0c0h,0c0h	; 5ceb  ........
	defb 003h,003h,003h,003h,0c3h,0c3h,0c1h,0c0h	; 5cf3  ........
	defb 0c0h,0c0h,0c0h,0c0h,0ffh,0ffh,0ffh,0ffh	; 5cfb  ........
	defb 0fch,0feh,0ffh,0ffh,00fh,00fh,00fh,00fh	; 5d03  ........
	defb 00fh,00fh,00fh,00fh,0ffh,0ffh,0feh,0fch	; 5d0b  ........
	defb 0fch,0c6h,0c6h,0c6h,0fch,0c0h,0c0h,000h	; 5d13  ........
	defb 0fch,0c6h,0c6h,0ceh,0f8h,0dch,0ceh,000h	; 5d1b  ........
	defb 0feh,0c0h,0c0h,0fch,0c0h,0c0h,0feh,000h	; 5d23  ........
	defb 078h,0cch,0c0h,07ch,006h,0c6h,07ch,000h	; 5d2b  x..|..|.
	defb 0c6h,0e6h,0f6h,0feh,0deh,0ceh,0c6h,000h	; 5d33  ........
	defb 07eh,018h,018h,018h,018h,018h,018h,000h	; 5d3b  ~.......
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 5d43  ........

; ----------------------------------------------------------------------
; DATOS logo_fila_1: La fila de arriba del logotipo
;   0x5d4b..0x5d58  (13 bytes)
DATA_logo_fila_1:
	defb 000h,001h,004h,005h,008h,009h,00ch,00dh,010h,011h,014h,015h,018h	; 5d4b  .............

; ----------------------------------------------------------------------
; DATOS logo_fila_2: La de abajo
;   0x5d58..0x5d65  (13 bytes)
DATA_logo_fila_2:
	defb 002h,003h,006h,007h,00ah,00bh,00eh,00fh,012h,013h,016h,017h,019h	; 5d58  .............

; ----------------------------------------------------------------------
; DATOS logo_presents: "PRESENTS"
;   0x5d65..0x5d6d  (8 bytes)
DATA_logo_presents:
	defb 01ah,01bh,01ch,01dh,01ch,01eh,01fh,01dh	; 5d65  ........

; ----------------------------------------------------------------------
; DATOS sprites_formas: Las 8 formas de sprite de la portada, de 16x16
;   0x5d6d..0x5e6d  (256 bytes)
DATA_sprites_formas:
	defb 000h,000h,000h,000h,00fh,01fh,01fh,01fh	; 5d6d  ........
	defb 01fh,01fh,01fh,01fh,01fh,01fh,01fh,01fh	; 5d75  ........
	defb 000h,000h,000h,000h,0f8h,0fch,0fch,0feh	; 5d7d  ........
	defb 0feh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5d85  ........
	defb 000h,000h,000h,000h,000h,001h,001h,001h	; 5d8d  ........
	defb 001h,001h,001h,081h,081h,0c1h,0c1h,0e1h	; 5d95  ........
	defb 000h,000h,000h,000h,0feh,0ffh,0ffh,0ffh	; 5d9d  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5da5  ........
	defb 01fh,01fh,01fh,01fh,01fh,01fh,01fh,01fh	; 5dad  ........
	defb 01fh,01fh,01fh,01fh,01fh,01fh,01fh,01fh	; 5db5  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5dbd  ........
	defb 0ffh,0f9h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 5dc5  ........
	defb 0e1h,0f3h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5dcd  ........
	defb 0ffh,0ffh,0ffh,0ffh,07fh,07fh,03fh,03fh	; 5dd5  ......??
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5ddd  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 5de5  ........
	defb 01fh,01fh,01fh,01fh,01fh,01fh,01fh,01fh	; 5ded  ........
	defb 01fh,01fh,01fh,01fh,01fh,01fh,01fh,01fh	; 5df5  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 5dfd  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0e0h,080h,000h	; 5e05  ........
	defb 01fh,01fh,00fh,00fh,007h,006h,000h,000h	; 5e0d  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 5e15  ........
	defb 0fch,0f8h,0e0h,0c0h,000h,000h,000h,000h	; 5e1d  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 5e25  ........
	defb 01ch,018h,000h,000h,000h,000h,000h,000h	; 5e2d  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 5e35  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 5e3d  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 5e45  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 5e4d  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 5e55  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 5e5d  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 5e65  ........

; ----------------------------------------------------------------------
; DATOS sprites_tabla: Los 8 sprites: Y, X, forma y color
;   0x5e6d..0x5e8d  (32 bytes)
DATA_sprites_tabla:
	defb 007h,098h,000h,00ch	; 5e6d
	defb 007h,0a8h,004h,00ch	; 5e71
	defb 017h,098h,008h,00ch	; 5e75
	defb 017h,0a8h,00ch,00ch	; 5e79
	defb 027h,098h,010h,00ch	; 5e7d
	defb 027h,0a8h,014h,00ch	; 5e81
	defb 037h,098h,018h,00ch	; 5e85
	defb 037h,0a8h,01ch,00ch	; 5e89

; ----------------------------------------------------------------------
; DATOS texto_presenta: La presentacion de los seis juegos, en japones de
;   media anchura: 1 hiragana, 2 katakana, 3 pausa, 13 linea y 0 fin
;   0x5e8d..0x6338  (1195 bytes)
DATA_texto_presenta:
	defb 001h,0bah,0c9h,002h,0bfh,0cch,0c4h,001h,0cah,0a4h,002h,036h,0c0h,0b2h,0c4h,0d9h	; 5e8d  ...........6....
	defb 001h,0c9h,002h,0b9h,0deh,0b0h,0d1h,001h,0b6h,0deh,0c0h,0c9h,0bch,0d2h,0cfh,0bdh	; 5e9d  ................
	defb 0a1h,00dh,002h,0cah,0dfh,0afh,0b8h,0cfh,0ddh,020h,020h,020h,0b7h,0deh,0ach,0d7h	; 5ead  .........   ....
	defb 0b8h,0bch,0b1h,0ddh,020h,020h,020h,0cfh,0afh,0cbh,0dfh,0b0h,00dh,0c3h,0deh,0a8h	; 5ebd  ....   .........
	defb 0b8h,0deh,0c0h,0deh,0b8h,0deh,020h,020h,020h,0d7h,0d8h,0b0h,058h,001h,020h,020h	; 5ecd  ......   ...X.
	defb 020h,0bfh,0bch,0c3h,0a5h,0a5h,0a5h,00dh,0bah,0c9h,002h,0bfh,0cch,0c4h,001h,0c0h	; 5edd   ...............
	defb 0deh,0b9h,0c9h,002h,0b5h,0d8h,0bch,0deh,0c5h,0d9h,0b9h,0deh,0b0h,0d1h,021h,00dh	; 5eed  ..............!.
	defb 001h,053h,048h,04dh,00dh,053h,048h,04dh,0c4h,0cah,0a5h,0a5h,0a5h,0a5h,0a5h,03fh	; 5efd  .SHM.SHM.......?
	defb 00dh,002h,033h,044h,028h,0bdh,0d8h,0b0h,0c3h,0deh,0a8h,0d2h,0ddh,0bch,0deh,0aeh	; 5f0d  ..3D(...........
	defb 0ddh,029h,020h,0bch,0adh,0b0h,0c3h,0a8h,0ddh,0b8h,0deh,021h,00dh,0cah,0dfh,0dch	; 5f1d  .) ........!....
	defb 0b0h,0b1h,0afh,0cch,0dfh,021h,0c3h,0deh,0b6h,0b7h,0ach,0d7h,001h,0c5h,0c4h,0deh	; 5f2d  .....!..........
	defb 002h,0bdh,0d8h,0d9h,001h,0c0h,0afh,0cch,0dfh,0d8h,021h,003h,00dh,0bfh,0bch,0c3h	; 5f3d  ..........!.....
	defb 0a4h,0b5h,0c5h,0bch,0deh,0d0h,002h,0bfh,0cch,0c4h,001h,0b6h,0deh,0bfh,0deh,0b8h	; 5f4d  ................
	defb 0bfh,0deh,0b8h,0a4h,0c4h,0b3h,0bch,0deh,0aeh,0b3h,0bch,0cfh,0bdh,0a1h,003h,00dh	; 5f5d  ................
	defb 009h,002h,0cah,0dfh,0afh,0b8h,0cfh,0ddh,028h,050h,041h,043h,04dh,041h,04eh,029h	; 5f6d  ........(PACMAN)
	defb 00dh,001h,0b1h,0cch,0deh,0c5h,0b2h,021h,0c3h,0ddh,0d2h,0c2h,0bdh,0d9h,020h,002h	; 5f7d  .......!...... .
	defb 0b4h,0bbh,020h,001h,0a6h,020h,0b8h,0b4h,021h,00dh,0d2h,0b2h,0dbh,0c6h,0c5h,0d7h	; 5f8d  .. .. ..!.......
	defb 0ddh,0c0h,0deh,002h,0b4h,0bbh,001h,0a6h,00dh,0c4h,0deh,0ddh,0c4h,0deh,0ddh,0c0h	; 5f9d  ................
	defb 0cdh,0deh,0d9h,020h,0b7h,0b2h,0dbh,0b2h,002h,0cah,0dfh,0afh,0b8h,0cfh,0ddh,021h	; 5fad  ... ...........!
	defb 00dh,001h,0bfh,0dah,0a6h,002h,0bch,0deh,0ach,0cfh,001h,0bdh,0d9h,020h,034h,0cbh	; 5fbd  ............. 4.
	defb 0b7h,0c9h,020h,002h,0d3h,0ddh,0bdh,0c0h,0b0h,001h,0c4h,0c9h,00dh,002h,0c3h,001h	; 5fcd  .. .............
	defb 0c6h,002h,0b1h,0beh,001h,0c6h,0b7h,0deh,0d9h,020h,0c2h,0b2h,0b9h,0deh,0b7h,0beh	; 5fdd  ......... ......
	defb 0ddh,021h,021h,00dh,0c3h,0ddh,0d2h,0c2h,0bdh,0d9h,020h,002h,0cah,0dfh,0dch,0b0h	; 5fed  .!!....... .....
	defb 0b4h,0bbh,001h,0c3h,0deh,020h,0c0h,0c1h,0cah,0deh,0b6h,0deh,020h,0b7h,0deh,0ach	; 5ffd  ..... ...... ...
	defb 0b8h,0c3h,0ddh,021h,00dh,002h,0b2h,0bch,0deh,0b9h,0d3h,0ddh,0bdh,0c0h,0b0h,001h	; 600d  ...!............
	defb 0a6h,020h,0d4h,0afh,0c2h,0b9h,0dbh,021h,00dh,0d5h,0b6h,0b2h,0c5h,002h,0cah,0dfh	; 601d  . .....!........
	defb 0afh,0b8h,0cfh,0ddh,0bch,0aeh,0b0h,001h,0c3h,0deh,0cbh,0c4h,0d4h,0bdh,0d0h,0a1h	; 602d  ................
	defb 00dh,002h,0bah,0d0h,0b6h,0d9h,0b1h,0b8h,0bch,0aeh,0ddh,0b9h,0deh,0b0h,0d1h,0a2h	; 603d  ................
	defb 0cah,0dfh,0afh,0b8h,0cfh,0ddh,0a3h,003h,00dh,009h,002h,0b7h,0deh,0ach,0d7h,0b8h	; 604d  ................
	defb 0bch,0b1h,0ddh,028h,047h,041h,04ch,041h,058h,049h,041h,04eh,029h,00dh,001h,0bch	; 605d  ...(GALAXIAN)...
	defb 0dah,0b2h,021h,020h,002h,0b4h,0b2h,0d8h,0b1h,0ddh,001h,0a6h,020h,002h,0b9h,0deh	; 606d  ..! ........ ...
	defb 0b7h,0cah,020h,001h,0beh,0d6h,021h,00dh,002h,0b4h,0b2h,0d8h,0b1h,0ddh,001h,0c9h	; 607d  .. ...!.........
	defb 020h,0c0h,0deh,0b2h,0cdh,0ddh,0c0h,0b2h,021h,00dh,002h,0b7h,0deh,0ach,0d7h,0b8h	; 608d   .......!.......
	defb 0bch,0afh,0cch,0dfh,001h,0c3h,0deh,020h,0c2h,0b2h,0b9h,0deh,0b7h,020h,0c0h,0deh	; 609d  ....... ..... ..
	defb 021h,00dh,0c2h,0b7h,0deh,0c2h,0b7h,0deh,0c6h,020h,0bah,0b3h,0b9h,0deh,0b7h,0bdh	; 60ad  !........ ......
	defb 0d9h,020h,0c3h,0b7h,0a6h,020h,0c0h,0b8h,0d0h,0c6h,0b6h,0dch,0bch,00dh,002h,0bah	; 60bd  . ... ..........
	defb 0bdh,0d0h,0afh,0b8h,0d0h,0bbh,0b2h,0d9h,001h,0c3h,0deh,020h,002h,0b9h,0deh,0b7h	; 60cd  ........... ....
	defb 0cah,001h,020h,0beh,0d6h,021h,00dh,002h,0c5h,0d1h,0bah,001h,0c9h,002h,0bdh,0cdh	; 60dd  .. ..!..........
	defb 0dfh,0b0h,0bdh,0b9h,0deh,0b0h,0d1h,001h,0c9h,0b9h,0deh,0ddh,0c3h,0ddh,002h,0a2h	; 60ed  ................
	defb 0b7h,0deh,0ach,0d7h,0b8h,0bch,0b1h,0ddh,0a3h,003h,00dh,009h,002h,0cfh,0afh,0cbh	; 60fd  ................
	defb 0dfh,0b0h,028h,04dh,041h,050h,050h,059h,029h,00dh,001h,0b5h,0afh,0c3h,0a4h,0b5h	; 610d  ..(MAPPY).......
	defb 0dch,0dah,0c3h,0a5h,0a5h,0a5h,043h,041h,054h,020h,043h,048h,041h,053h,045h,020h	; 611d  ......CAT CHASE
	defb 047h,041h,04dh,045h,00dh,0beh,0b2h,0b7h,0deh,0b6h,0ddh,020h,0b1h,0cch,0dah,0d9h	; 612d  GAME....... ....
	defb 020h,0b9h,0deh,0ddh,0b7h,0c5h,002h,0ceh,0dfh,0d8h,0bdh,0a4h,0cfh,0afh,0cbh,0dfh	; 613d   ...............
	defb 0b0h,021h,00dh,001h,0c4h,0b3h,0cbh,0ddh,0bbh,0b6h,0deh,0bch,0c3h,0a4h,0b2h,0afh	; 614d  .!..............
	defb 0c0h,0d8h,0b7h,0c0h,0d8h,0a4h,0b5h,0b2h,0b6h,0b9h,0afh,0bah,0a1h,00dh,002h,0c6h	; 615d  ................
	defb 0ach,0b0h,0d1h,0bah,001h,0c0h,0c1h,0c6h,020h,0b7h,0a6h,0c2h,0b9h,0dbh,021h,00dh	; 616d  ........ .....!.
	defb 002h,0c4h,0d7h,0ddh,0ceh,0dfh,0d8h,0ddh,0a4h,0cah,0dfh,0dch,0b0h,0c4h,0deh,0b1h	; 617d  ................
	defb 001h,0a6h,020h,0b3h,0cfh,0b8h,0c2h,0b6h,0afh,0c3h,002h,0b8h,0d8h,0b1h,021h,00dh	; 618d  .. ...........!.
	defb 001h,0b6h,0dch,0b2h,0b2h,0a4h,0c0h,0c9h,0bch,0b2h,020h,0dch,0dah,0d7h,0b6h,0deh	; 619d  .......... .....
	defb 002h,0a2h,0cfh,0afh,0cbh,0dfh,0b0h,0a3h,003h,00dh,009h,002h,0c3h,0deh,0a8h,0b8h	; 61ad  ................
	defb 0c0h,0deh,0b8h,0deh,028h,044h,049h,047h,020h,044h,055h,047h,029h,00dh,0cah,0dfh	; 61bd  ....(DIG DUG)...
	defb 0ddh,0b8h,001h,0bbh,0beh,0d9h,0d6h,0d8h,0a4h,0c2h,0cch,0deh,0bch,0c1h,0ach,0b4h	; 61cd  ................
	defb 021h,00dh,0bch,0deh,0aeh,0b3h,0b9h,0deh,0bbh,0d5h,0b3h,0c6h,020h,0c1h,0c1h,0adh	; 61dd  !........... ...
	defb 0b3h,0a6h,020h,0ceh,0d8h,0bdh,0bdh,0d0h,0a4h,00dh,002h,0d3h,0ddh,0bdh,0c0h,0b0h	; 61ed  .. .............
	defb 028h,0cch,0dfh,0b0h,0b6h,0a4h,0cch,0a7h,0b2h,0b6h,0deh,0b0h,029h,001h,0c0h,0b2h	; 61fd  (...........)...
	defb 0bch,0deh,021h,00dh,002h,0ceh,0dfh,0ddh,0cch,0dfh,001h,0c3h,0deh,020h,0c3h,0b7h	; 620d  ..!.......... ..
	defb 0a6h,020h,002h,0cch,0dfh,0b8h,0cch,0dfh,0b8h,0ceh,0dfh,0ddh,021h,021h,00dh,001h	; 621d  . ..........!!..
	defb 0cbh,0afh,0bbh,0c2h,021h,020h,0b6h,0deh,0ddh,0beh,0b7h,0b5h,0c4h,0bch,0c3h,0deh	; 622d  ....! ..........
	defb 020h,0b2h,0c1h,0d3h,0b3h,0c0h,0deh,0bch,0deh,0ddh,021h,00dh,0beh,0ddh,0d8h,0ach	; 623d   .........!.....
	defb 0b8h,0c3h,0b7h,0b1h,0c5h,0ceh,0d8h,002h,0b9h,0deh,0b0h,0d1h,0a2h,0c3h,0deh,0a8h	; 624d  ................
	defb 0b8h,0deh,0c0h,0deh,0b8h,0deh,0a3h,003h,00dh,009h,002h,0d7h,0d8h,0b0h,058h,028h	; 625d  ..............X(
	defb 052h,041h,04ch,04ch,059h,02dh,058h,029h,00dh,0dah,0b0h,0c0h,0deh,0b0h,001h,0c3h	; 626d  RALLY-X)........
	defb 0deh,002h,020h,0c1h,0aah,0afh,0b8h,0ceh,0dfh,0b2h,0ddh,0c4h,001h,0a6h,020h,0bbh	; 627d  .. ........... .
	defb 0b6h,0deh,0beh,021h,00dh,0d2h,0b2h,0dbh,0c6h,020h,0b6h,0b8h,0bbh,0dah,0c0h,020h	; 628d  ...!..... .....
	defb 002h,0c1h,0aah,0afh,0b8h,0ceh,0dfh,0b2h,0ddh,0c4h,021h,00dh,0dah,0b0h,0c0h,0deh	; 629d  ..........!.....
	defb 0b0h,001h,0c0h,0d6h,0d8h,0c6h,020h,002h,0b8h,0d8h,0b1h,001h,0bdh,0d9h,002h,0d7h	; 62ad  ...... .........
	defb 0d8h,0b0h,0b9h,0deh,0b0h,0d1h,021h,00dh,0bah,0b0h,0bdh,001h,0cah,020h,0c0h,0b2h	; 62bd  ......!...... ..
	defb 0bah,0b3h,0bch,0ach,020h,0bch,0aeh,0b3h,0b6h,0deh,0b2h,0cch,0deh,0c2h,0b1h,0d8h	; 62cd  .... ...........
	defb 0c9h,00dh,0c5h,0b6h,0c5h,0b6h,0c9h,0c5h,0ddh,002h,0bah,0b0h,0bdh,00dh,0bah,0b0h	; 62dd  ................
	defb 0bdh,001h,0c9h,0d6h,0d0h,0a4h,0bdh,0cah,0deh,0d4h,0b2h,020h,0cah,0ddh,0c0h,0deh	; 62ed  ........... ....
	defb 0ddh,021h,021h,00dh,0b4h,0ddh,0cfh,0b8h,020h,0cah,0afh,0c3h,020h,0c3h,0b7h,0a6h	; 62fd  .!!..... ... ...
	defb 020h,0b6h,0b2h,0cbh,020h,0bch,0dbh,021h,021h,00dh,002h,0a2h,0d7h,0d8h,0b0h,058h	; 630d   ... ..!!......X
	defb 0a3h,001h,0b9h,0b2h,0b6h,0b2h,0c5h,042h,047h,04dh,0b6h,0deh,0bbh,0bdh,0b6h,0deh	; 631d  .......BGM......
	defb 002h,0c5h,0d1h,0bah,001h,0c3h,0deh,0bdh,0a1h,003h,000h	; 632d  ...........

; ======================================================================
; CODIGO 0x6338..0x63b3  (123 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LA INTERRUPCION (H.TIMI) =====
; ----------------------------------------------------------------------
cuadro:		; Escribe R#1, un tic del sonido, encadena las musicas, sube las lineas si se lo han pedido y hace parpadear PUSH SPACE KEY
	push af			;6338
	push bc			;6339
	push de			;633a
	push hl			;633b
	push ix		;633c
	push iy		;633e
	ld bc,(00007h)		;6340   ; el puerto de datos del VDP
	inc c			;6344   ; el de ordenes
	ld a,(0f3e0h)		;6345   ; la copia de R#1
	out (c),a		;6348   ; el valor
	ld a,081h		;634a   ; registro 1
	out (c),a		;634c   ; escrito
	call tic		;634e   ; el sonido
	ld a,(07920h)		;6351   ; hay una musica por juego?
	or a			;6354
	jr z,cuadro_repite		;6355   ; no
	ld a,(07923h)		;6357   ; se encadenan las musicas?
	or a			;635a
	jr z,cuadro_a_la_orden		;635b   ; cuadro_a_la_orden
	ld a,(07921h)		;635d   ; se ha acabado la que sonaba?
	or a			;6360
	jr z,cuadro_a_la_orden		;6361   ; cuadro_a_la_orden
	xor a			;6363   ; apuntado
	ld (07921h),a		;6364   ; visto
	ld a,(07922h)		;6367   ; la que sonaba
	inc a			;636a   ; la siguiente
	cp 086h		;636b   ; era la 5?
	jr nz,cuadro_la_siguiente		;636d   ; cuadro_la_siguiente
	ld a,080h		;636f   ; a la 0
cuadro_la_siguiente:
	ld (07c41h),a		;6371   ; pedida
cuadro_a_la_orden:
	jr cuadro_orden		;6374   ; cuadro_orden
cuadro_repite:
	ld a,(07921h)		;6376   ; se ha acabado la que sonaba?
	or a			;6379
	jr z,cuadro_orden		;637a   ; cuadro_orden
	xor a			;637c   ; apuntado
	ld (07921h),a		;637d   ; 0x7921 la musica se ha acabado
	ld a,(07922h)		;6380   ; la misma
	ld (07c41h),a		;6383   ; otra vez
cuadro_orden:
	ld a,(0792eh)		;6386   ; le han pedido algo?
	or a			;6389
	call nz,orden_cuadro		;638a   ; si: hazlo
	ld a,(0792dh)		;638d   ; parpadea el letrero?
	or a			;6390
	call nz,parpadea		;6391   ; si
	xor a			;6394
	ld (0c200h),a		;6395   ; ha pasado un cuadro
	pop iy		;6398
	pop ix		;639a
	pop hl			;639c
	pop de			;639d
	pop bc			;639e
	pop af			;639f
	ret			;63a0
orden_cuadro:		; La orden A - 1 de la tabla. Solo hay una
	dec a			;63a1   ; desde 0
	ld h,000h		;63a2   ; HL = la orden
	ld l,a			;63a4
	add hl,hl			;63a5   ; dos bytes cada una
	ld de,063b3h		;63a6   ; la tabla
	add hl,de			;63a9
	xor a			;63aa
	ld (0792eh),a		;63ab   ; ya no esta pedida
	ld a,(hl)			;63ae   ; HL = su rutina
	inc hl			;63af
	ld h,(hl)			;63b0
	ld l,a			;63b1
	jp (hl)			;63b2   ; salta

; ----------------------------------------------------------------------
; DATOS ordenes_cuadro: La unica: sube_lineas
;   0x63b3..0x63b5  (2 bytes)
DATA_ordenes_cuadro:
	defw 063b5h	; 63b3  -> sube_lineas

; ======================================================================
; CODIGO 0x63b5..0x642f  (122 bytes)
; ======================================================================


sube_lineas:		; Las filas 12 y 13 pasan a la 10 y la 11, y se borran
	ld hl,01983h		;63b5   ; fila 12, columna 3
	ld de,07932h		;63b8   ; aqui
	ld b,002h		;63bb   ; dos filas
sube_lineas_lee:
	push bc			;63bd
	ld bc,0001ah		;63be   ; 26 letras
	push de			;63c1
	push hl			;63c2
	call 00059h		;63c3   ; BIOS LDIRMV - Block transfers to memory from VRAM | LDIRMV
	pop hl			;63c6
	pop de			;63c7
	ld bc,00020h		;63c8   ; 32 mas alla
	add hl,bc			;63cb   ; la fila siguiente
	ex de,hl			;63cc
	add hl,bc			;63cd   ; y su sitio
	ex de,hl			;63ce
	pop bc			;63cf
	djnz sube_lineas_lee		;63d0   ; las dos
	ld de,01943h		;63d2   ; fila 10, columna 3
	ld hl,07932h		;63d5   ; lo leido
	ld b,002h		;63d8   ; dos filas
sube_lineas_pone:
	push bc			;63da
	ld bc,0001ah		;63db   ; 26 letras
	push de			;63de
	push hl			;63df
	call 0005ch		;63e0   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	pop hl			;63e3
	pop de			;63e4
	ld bc,00020h		;63e5   ; 32 mas alla
	add hl,bc			;63e8   ; la fila siguiente
	ex de,hl			;63e9
	add hl,bc			;63ea
	ex de,hl			;63eb
	pop bc			;63ec
	djnz sube_lineas_pone		;63ed   ; las dos
	ld hl,01983h		;63ef   ; fila 12
	ld bc,0001ah		;63f2   ; 26 letras
	ld a,020h		;63f5   ; espacio
	call 00056h		;63f7   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	ld hl,019a3h		;63fa   ; fila 13
	ld bc,0001ah		;63fd
	ld a,020h		;6400   ; espacio
	call 00056h		;6402   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	ret			;6405
parpadea:		; PUSH SPACE KEY: 30 cuadros no y 30 si
	ld hl,0792ch		;6406   ; la cuenta
	inc (hl)			;6409   ; un cuadro mas
	ld a,(hl)			;640a
	cp 01eh		;640b   ; 30?
	jr z,parpadea_no		;640d   ; se borra
	cp 03ch		;640f   ; 60?
	jr z,parpadea_si		;6411   ; se escribe
	ret			;6413
parpadea_si:
	xor a			;6414
	ld (0792ch),a		;6415   ; la cuenta, a 0
	ld de,01a29h		;6418   ; fila 17, columna 9
	ld hl,0642fh		;641b   ; "PUSH SPACE KEY"
	ld bc,0000eh		;641e   ; 14 letras
	jp 0005ch		;6421   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
parpadea_no:
	ld hl,01a29h		;6424   ; fila 17, columna 9
	ld a,020h		;6427   ; espacio
	ld bc,0000eh		;6429   ; 14
	jp 00056h		;642c   ; BIOS FILVRM - Fills VRAM with value | FILVRM

; ----------------------------------------------------------------------
; DATOS texto_push: "PUSH SPACE KEY"
;   0x642f..0x643d  (14 bytes)
DATA_texto_push:
	defb 050h,055h,053h,048h,020h,053h,050h,041h,043h,045h,020h,04bh,045h,059h	; 642f  PUSH SPACE KEY

; ======================================================================
; CODIGO 0x643d..0x6481  (68 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LOS MANDOS =====
; ----------------------------------------------------------------------
mandos_al_pulsar:		; A = los bits que solo valen en el momento de pulsar; borra lo leido antes
	push af			;643d
	push bc			;643e
	push de			;643f
	push hl			;6440
	ld (07925h),a		;6441   ; guardados
	xor a			;6444
	ld (0f3dbh),a		;6445   ; sin el ruido de las teclas
	ld hl,07926h		;6448   ; lo leido de los cuatro
	ld b,004h		;644b   ; cuatro
mandos_al_pulsar_otro:
	ld (hl),a			;644d   ; a cero
	inc hl			;644e
	djnz mandos_al_pulsar_otro		;644f   ; los cuatro
	pop hl			;6451
	pop de			;6452
	pop bc			;6453
	pop af			;6454
	ret			;6455
mando_1:		; El mando 1 en bits: 0 izquierda, 1 arriba, 2 derecha, 3 abajo, 4 y 5 los botones
	push bc			;6456
	push de			;6457
	push hl			;6458
	ld a,001h		;6459   ; el mando 1
	call gtstck		;645b   ; GTSTCK
	call rumbo_a_bits		;645e   ; de rumbo a bits
	ld d,a			;6461
	ld a,001h		;6462   ; el boton 1
	call gttrig		;6464   ; GTTRIG
	inc a			;6467   ; 0xFF si esta pulsado
	jr nz,mando_1_b		;6468   ; mando_1_b
	set 4,d		;646a   ; disparo
mando_1_b:
	ld a,003h		;646c   ; el boton 2
	call gttrig		;646e   ; GTTRIG
	inc a			;6471   ; 0xFF si esta pulsado
	jr nz,mando_1_fin		;6472   ; mando_1_fin
	set 5,d		;6474   ; el otro
mando_1_fin:
	ld a,d			;6476
	ld hl,07926h		;6477   ; lo que habia antes
	call solo_al_pulsar		;647a   ; solo lo que cambia
	pop hl			;647d
	pop de			;647e
	pop bc			;647f
	ret			;6480

; ----------------------------------------------------------------------
; DATOS mando_2: Sin llamar: lo mismo con el mando 2
;   0x6481..0x64ac  (43 bytes)
DATA_mando_2:
	defb 0c5h,0d5h,0e5h,03eh,002h,0cdh,053h,065h,0cdh,02dh,065h,057h,03eh,002h,0cdh,050h	; 6481  ...>..Se.-eW>..P
	defb 065h,03ch,020h,002h,0cbh,0e2h,03eh,004h,0cdh,050h,065h,03ch,020h,002h,0cbh,0eah	; 6491  e< ...>..Pe< ...
	defb 07ah,021h,027h,079h,0cdh,03fh,065h,0e1h,0d1h,0c1h,0c9h	; 64a1  z!'y.?e....

; ======================================================================
; CODIGO 0x64ac..0x64e4  (56 bytes)
; ======================================================================


teclado:		; Los cursores, el espacio, SHIFT y ESC, en los mismos bits
	push bc			;64ac
	push de			;64ad
	push hl			;64ae
	ld a,000h		;64af   ; los cursores
	call gtstck		;64b1   ; GTSTCK
	call rumbo_a_bits		;64b4   ; de rumbo a bits
	ld d,a			;64b7
	ld a,008h		;64b8   ; la fila 8
	call snsmat		;64ba   ; SNSMAT
	bit 0,a		;64bd   ; el espacio
	jr nz,teclado_shift		;64bf   ; teclado_shift
	set 4,d		;64c1   ; disparo
teclado_shift:
	ld a,006h		;64c3   ; la fila 6
	call snsmat		;64c5   ; SNSMAT
	bit 0,a		;64c8   ; SHIFT
	jr nz,teclado_esc		;64ca   ; teclado_esc
	set 5,d		;64cc   ; el otro
teclado_esc:
	ld a,007h		;64ce   ; la fila 7
	call snsmat		;64d0   ; SNSMAT
	bit 2,a		;64d3   ; ESC
	jr nz,teclado_fin		;64d5   ; teclado_fin
	set 6,d		;64d7   ; el bit 6
teclado_fin:
	ld a,d			;64d9
	ld hl,07928h		;64da   ; lo que habia antes
	call solo_al_pulsar		;64dd   ; solo lo que cambia
	pop hl			;64e0
	pop de			;64e1
	pop bc			;64e2
	ret			;64e3

; ----------------------------------------------------------------------
; DATOS teclas_letras: Sin llamar: las mismas direcciones y botones con las
;   teclas F, T, G y V (izquierda, arriba, derecha y abajo), X y Z
;   0x64e4..0x652d  (73 bytes)
DATA_teclas_letras:
	defb 0c5h,0d5h,0e5h,016h,000h,03eh,003h,0cdh,04dh,065h,0cbh,05fh,020h,002h,0cbh,0c2h	; 64e4  .....>..Me._ ...
	defb 0cbh,067h,020h,002h,0cbh,0d2h,03eh,005h,0cdh,04dh,065h,0cbh,04fh,020h,002h,0cbh	; 64f4  .g ...>..Me.O ..
	defb 0cah,0cbh,05fh,020h,002h,0cbh,0dah,0cbh,06fh,020h,002h,0cbh,0e2h,0cbh,07fh,020h	; 6504  .._ ....o .....
	defb 002h,0cbh,0eah,03eh,007h,0cdh,04dh,065h,0cbh,057h,020h,002h,0cbh,0f2h,07ah,021h	; 6514  ...>..Me.W ...z!
	defb 029h,079h,0cdh,03fh,065h,0e1h,0d1h,0c1h,0c9h	; 6524  )y.?e....

; ======================================================================
; CODIGO 0x652d..0x6536  (9 bytes)
; ======================================================================


rumbo_a_bits:		; El rumbo de GTSTCK (0-8) en bits
	ld h,000h		;652d
	ld l,a			;652f   ; HL = el rumbo
	ld de,06536h		;6530   ; la tabla
	add hl,de			;6533
	ld a,(hl)			;6534   ; sus bits
	ret			;6535

; ----------------------------------------------------------------------
; DATOS rumbos: Los bits de los 9 rumbos: nada, arriba, arriba y derecha,
;   derecha...
;   0x6536..0x653f  (9 bytes)
DATA_rumbos:
	defb 000h,002h,006h,004h,00ch,008h,009h,001h,003h	; 6536  .........

; ======================================================================
; CODIGO 0x653f..0x67a8  (617 bytes)
; ======================================================================


solo_al_pulsar:		; De los bits de 0x7925 deja solo los que acaban de pulsarse; los demas, tal cual
	ld b,a			;653f   ; lo de ahora
	xor (hl)			;6540   ; lo que ha cambiado
	and b			;6541   ; y esta pulsado
	ld (hl),b			;6542   ; guardado para la proxima
	ld hl,07925h		;6543   ; los que valen solo al pulsar
	and (hl)			;6546   ; esos
	ld c,a			;6547
	ld a,(hl)			;6548   ; y los demas
	cpl			;6549   ; al reves
	and b			;654a   ; tal cual
	or c			;654b   ; juntos
	ret			;654c
snsmat:		; SNSMAT
	jp 00141h		;654d   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix | SNSMAT
gttrig:		; GTTRIG
	jp 000d8h		;6550   ; BIOS GTTRIG - Returns current trigger status | GTTRIG
gtstck:		; GTSTCK
	jp 000d5h		;6553   ; BIOS GTSTCK - Returns the joystick status | GTSTCK

; ----------------------------------------------------------------------
; ===== EL MOTOR DE SONIDO: SALIDA =====
; ----------------------------------------------------------------------
fm_canal:		; Escribe E en el registro D + el canal de la voz, y guarda una copia
	push af			;6556
	push bc			;6557
	push hl			;6558
	call canal_de_voz		;6559   ; el canal de la voz
	add a,d			;655c   ; el registro
	ld b,000h		;655d
	ld c,a			;655f
	ld hl,07d9ah		;6560   ; las copias
	add hl,bc			;6563
	ld (hl),e			;6564   ; copiado
	out (07ch),a		;6565   ; registro del MSX-MUSIC
	ld a,e			;6567
	out (07dh),a		;6568   ; su valor
	pop hl			;656a
	pop bc			;656b
	pop af			;656c
	ret			;656d
fm_copia:		; A = lo ultimo escrito en el registro D + el canal
	push bc			;656e
	push hl			;656f
	call canal_de_voz		;6570   ; el canal de la voz
	add a,d			;6573   ; el registro
	ld b,000h		;6574
	ld c,a			;6576
	ld hl,07d9ah		;6577   ; las copias
	add hl,bc			;657a
	ld a,(hl)			;657b   ; lo que hay
	pop hl			;657c
	pop bc			;657d
	ret			;657e
fm_registro:		; El registro A del MSX-MUSIC = E
	push af			;657f
	out (07ch),a		;6580   ; registro del MSX-MUSIC
	ld a,e			;6582
	out (07dh),a		;6583   ; su valor
	pop af			;6585
	ret			;6586
pide_sonido:		; Lo que se pida en A lo hace la interrupcion: 0x80-0x85 musicas, 0xFF silencio
	push af			;6587
	ld (07c41h),a		;6588   ; pedido
	xor a			;658b
	ld (07da2h),a		;658c   ; una variable que nadie lee
	pop af			;658f
	ret			;6590
borra_sonido:		; Las variables del sonido, a cero
	ld hl,07c32h		;6591   ; desde 0x7C32
	ld de,07c33h		;6594
	ld bc,0016fh		;6597   ; 367 bytes
	ld (hl),000h		;659a
	ldir		;659c
	ret			;659e

; ----------------------------------------------------------------------
; ===== EL MOTOR DE SONIDO: LAS VARIABLES DE CADA VOZ =====
; ----------------------------------------------------------------------
byte_pista:		; El byte siguiente de la musica o del efecto, segun 0x7D9E
	push de			;659f
	push hl			;65a0
	ld hl,(07d9eh)		;65a1   ; 0 la musica, 1 el efecto
	ld h,000h		;65a4
	add hl,hl			;65a6   ; dos bytes por puntero
	ld de,07c32h		;65a7   ; los punteros
	add hl,de			;65aa
	push hl			;65ab
	ld e,(hl)			;65ac   ; por donde va
	inc hl			;65ad
	ld d,(hl)			;65ae
	ld a,(de)			;65af   ; el byte
	inc de			;65b0   ; el siguiente
	pop hl			;65b1
	ld (hl),e			;65b2   ; guardado
	inc hl			;65b3
	ld (hl),d			;65b4
	pop hl			;65b5
	pop de			;65b6
	ret			;65b7
canal_de_voz:		; A = el canal del chip de la voz de 0x7C40
	ld hl,07c6bh		;65b8   ; y cae en la siguiente
lee_voz:		; A = la variable HL de la voz de 0x7C40
	push hl			;65bb
	push de			;65bc
	ld de,(07c40h)		;65bd   ; la voz
	ld d,000h		;65c1
	add hl,de			;65c3   ; su sitio
	ld a,(hl)			;65c4   ; leida
	pop de			;65c5
	pop hl			;65c6
	ret			;65c7
lee_voz_doble:		; BC = la variable de dos bytes HL de la voz
	push hl			;65c8
	push de			;65c9
	push hl			;65ca
	ld hl,(07c40h)		;65cb   ; la voz
	ld h,000h		;65ce
	add hl,hl			;65d0   ; dos bytes
	ex de,hl			;65d1
	pop hl			;65d2
	add hl,de			;65d3
	ld c,(hl)			;65d4   ; la mitad baja
	inc hl			;65d5
	ld b,(hl)			;65d6   ; la alta
	pop de			;65d7
	pop hl			;65d8
	ret			;65d9
pon_voz:		; La variable HL de la voz = A
	push hl			;65da
	push de			;65db
	ld de,(07c40h)		;65dc   ; la voz
	ld d,000h		;65e0
	add hl,de			;65e2   ; su sitio
	ld (hl),a			;65e3   ; puesta
	pop de			;65e4
	pop hl			;65e5
	ret			;65e6
pon_voz_doble:		; La variable de dos bytes HL de la voz = BC
	push hl			;65e7
	push de			;65e8
	push hl			;65e9
	ld hl,(07c40h)		;65ea   ; la voz
	ld h,000h		;65ed
	add hl,hl			;65ef   ; dos bytes
	ex de,hl			;65f0
	pop hl			;65f1
	add hl,de			;65f2
	ld (hl),c			;65f3   ; la mitad baja
	inc hl			;65f4
	ld (hl),b			;65f5   ; la alta
	pop de			;65f6
	pop hl			;65f7
	ret			;65f8
sube_voz:		; Suma 1 a la variable HL de la voz
	call lee_voz		;65f9   ; lee_voz: A = la variable HL de la voz de 0x7C40
	inc a			;65fc   ; uno mas
	jr pon_voz		;65fd   ; pon_voz: La variable HL de la voz = A
baja_voz:		; Le resta 1
	call lee_voz		;65ff   ; lee_voz: A = la variable HL de la voz de 0x7C40
	dec a			;6602   ; uno menos
	jr pon_voz		;6603   ; pon_voz: La variable HL de la voz = A

; ----------------------------------------------------------------------
; ===== EL MOTOR DE SONIDO: UN TIC =====
; ----------------------------------------------------------------------
tic:		; Lo llama la interrupcion: atiende lo pedido y hace un tic
	push af			;6605
	ld hl,07c41h		;6606   ; lo que han pedido
	ld a,(hl)			;6609
	ld (hl),000h		;660a   ; atendido
	call tic_orden		;660c   ; tic_orden: A
	pop af			;660f
	ret			;6610
tic_orden:		; A: 0xFF calla, 0 nada nuevo, 1-0x7F un efecto, 0x80 en adelante una musica
	push bc			;6611
	push de			;6612
	push hl			;6613
	cp 0ffh		;6614   ; callar?
	jr z,calla		;6616   ; calla: Las voces de la musica y las del efecto, calladas
	or a			;6618   ; algo nuevo?
	call nz,empieza		;6619   ; a empezarlo
	ld a,(07da0h)		;661c   ; suena la musica?
	or a			;661f
	jr nz,tic_pistas		;6620   ; tic_pistas
	ld a,(07da1h)		;6622   ; tiene que volver a empezar? (aqui nadie lo pide)
	or a			;6625
	jr z,tic_pistas		;6626   ; tic_pistas
	ld hl,(07c36h)		;6628   ; su principio
	ld (07c32h),hl		;662b   ; desde ahi
	ld hl,07d9fh		;662e   ; lo que suena
	ld a,(hl)			;6631
	or 002h		;6632   ; la musica
	ld (hl),a			;6634
	ld a,001h		;6635
	ld (07da0h),a		;6637   ; suena
	call voces_musica		;663a   ; sus voces
tic_pistas:
	call pistas		;663d   ; las notas
	call adornos		;6640   ; los volumenes del PSG
tic_fin:
	pop hl			;6643
	pop de			;6644
	pop bc			;6645
	ret			;6646
calla:		; Las voces de la musica y las del efecto, calladas
	xor a			;6647
	ld (07d9fh),a		;6648   ; no suena nada
	ld a,000h		;664b   ; la musica
	ld (07d9eh),a		;664d   ; 0x7D9E 0 la musica, 1 el efecto
	call fin_pista		;6650   ; acabada
	ld a,001h		;6653   ; el efecto
	ld (07d9eh),a		;6655   ; 0x7D9E 0 la musica, 1 el efecto
	call fin_pista		;6658   ; acabado
	jr tic_fin		;665b   ; tic_fin
empieza:		; Un efecto (1-0x7F) o una musica (bit 7). Este menu no tiene efectos
	bit 7,a		;665d   ; musica?
	jr nz,empieza_musica		;665f   ; empieza_musica: La musica A - 0x80
	dec a			;6661   ; desde 0
	ld h,000h		;6662
	ld l,a			;6664
	add hl,hl			;6665   ; dos bytes cada uno
	ld de,0717dh		;6666   ; la tabla
	add hl,de			;6669   ; el suyo
	ld e,(hl)			;666a
	inc hl			;666b
	ld d,(hl)			;666c
	ld (07c34h),de		;666d   ; por donde va
	ld hl,07d9fh		;6671   ; lo que suena
	ld a,(hl)			;6674
	or 001h		;6675   ; un efecto
	ld (hl),a			;6677
	ld hl,00001h		;6678   ; al siguiente tic
	ld (07c3ah),hl		;667b   ; 0x7C3A lo que falta para el efecto
	ld hl,00032h		;667e   ; ritmo 50
	ld (07c3eh),hl		;6681   ; 0x7C3E el ritmo del efecto
	ld a,007h		;6684   ; las voces 7, 8 y 9
	ld (07c40h),a		;6686   ; 0x7C40 la voz
empieza_efecto_voz:
	call prepara_voz		;6689   ; lista
	ld hl,07c40h		;668c   ; 0x7C40 la voz
	inc (hl)			;668f   ; la siguiente
	ld a,(hl)			;6690
	cp 00ah		;6691   ; hasta la 9
	jr nz,empieza_efecto_voz		;6693   ; empieza_efecto_voz
	ret			;6695
empieza_musica:		; La musica A - 0x80
	ld (07922h),a		;6696   ; cual es, para encadenar la siguiente
	and 07fh		;6699   ; sin el bit 7
	ld h,000h		;669b
	ld l,a			;669d
	add hl,hl			;669e   ; dos bytes cada una
	ld de,0717dh		;669f   ; la tabla
	add hl,de			;66a2   ; la suya
	ld e,(hl)			;66a3
	inc hl			;66a4
	ld d,(hl)			;66a5
	ld (07c32h),de		;66a6   ; por donde va
	ld (07c36h),de		;66aa   ; el principio
	ld hl,07d9fh		;66ae   ; lo que suena
	ld a,(hl)			;66b1
	or 002h		;66b2   ; la musica
	ld (hl),a			;66b4
	ld hl,00001h		;66b5   ; al siguiente tic
	ld (07c38h),hl		;66b8   ; 0x7C38 lo que falta para la musica
	ld hl,00032h		;66bb   ; ritmo 50, hasta que la pista diga otro
	ld (07c3ch),hl		;66be   ; 0x7C3C el ritmo de la musica
	ld a,(0792ah)		;66c1   ; hay MSX-MUSIC?
	inc a			;66c4
	call nz,prepara_fm		;66c5   ; si: su ritmo
	xor a			;66c8
	ld (07da1h),a		;66c9   ; sin repetir
	ld (07921h),a		;66cc   ; no se ha acabado
	inc a			;66cf
	ld (07da0h),a		;66d0   ; suena
voces_musica:		; Las 7 voces de la musica
	xor a			;66d3
	ld (07c40h),a		;66d4   ; desde la 0
voces_musica_voz:
	call prepara_voz		;66d7   ; lista
	ld hl,07c40h		;66da   ; 0x7C40 la voz
	inc (hl)			;66dd   ; la siguiente
	ld a,(hl)			;66de
	cp 007h		;66df   ; hasta la 6
	jr nz,voces_musica_voz		;66e1   ; voces_musica_voz
	ret			;66e3
prepara_voz:		; La voz sin envolvente, vibrato, deslizamiento ni tremolo, y sin transporte
	call sin_adornos		;66e4   ; sin adornos
	xor a			;66e7
	ld hl,07c57h		;66e8   ; el transporte
	jp pon_voz		;66eb   ; pon_voz: La variable HL de la voz = A
prepara_fm:		; El MSX-MUSIC con los tambores en marcha
	ld a,00eh		;66ee   ; registro 0x0E
	ld e,020h		;66f0   ; el modo de tambores
	call fm_registro		;66f2   ; fm_registro: El registro A del MSX-MUSIC = E
	ld a,e			;66f5
	ld (07d99h),a		;66f6   ; la copia
	ld a,017h		;66f9   ; los tonos de los tambores: 0x17
	ld e,020h		;66fb
	call fm_registro		;66fd   ; fm_registro: El registro A del MSX-MUSIC = E
	inc a			;6700   ; y 0x18
	jp fm_registro		;6701   ; fm_registro: El registro A del MSX-MUSIC = E
pistas:		; Un tic del efecto y otro de la musica, si suenan
	ld a,(07d9fh)		;6704   ; lo que suena
	srl a		;6707   ; bit 0: el efecto
	push af			;6709
	jr nc,pistas_musica		;670a   ; pistas_musica
	ld a,001h		;670c   ; el efecto
	ld (07d9eh),a		;670e   ; 0x7D9E 0 la musica, 1 el efecto
	call efecto_tic		;6711   ; su tic
pistas_musica:
	pop af			;6714
	srl a		;6715   ; bit 1: la musica
	ret nc			;6717
	ld hl,(07c38h)		;6718   ; lo que falta para seguir leyendo
	ld de,(07c3ch)		;671b   ; el ritmo
	or a			;671f   ; sin acarreo
	sbc hl,de		;6720   ; menos el ritmo
	ld (07c38h),hl		;6722   ; 0x7C38 lo que falta para la musica
	ret nc			;6725   ; todavia no
	push hl			;6726
	ld a,000h		;6727   ; la musica
	ld (07d9eh),a		;6729   ; 0x7D9E 0 la musica, 1 el efecto
	call lee_pista		;672c   ; lee hasta la espera siguiente
	pop hl			;672f
	add hl,de			;6730   ; mas lo que sobraba
	ld (07c38h),hl		;6731   ; 0x7C38 lo que falta para la musica
	ret			;6734
efecto_tic:		; Lo mismo con el efecto
	ld hl,(07c3ah)		;6735   ; lo que falta para seguir leyendo
	ld de,(07c3eh)		;6738   ; el ritmo
	or a			;673c
	or a			;673d   ; sin acarreo
	sbc hl,de		;673e   ; menos el ritmo
	ld (07c3ah),hl		;6740   ; 0x7C3A lo que falta para el efecto
	ret nc			;6743   ; todavia no
	push hl			;6744
	ld a,001h		;6745   ; el efecto
	ld (07d9eh),a		;6747   ; 0x7D9E 0 la musica, 1 el efecto
	call lee_pista		;674a   ; lee hasta la espera siguiente
	pop hl			;674d
	add hl,de			;674e   ; mas lo que sobraba
	ld (07c3ah),hl		;674f   ; 0x7C3A lo que falta para el efecto
	ret			;6752

; ----------------------------------------------------------------------
; ===== EL MOTOR DE SONIDO: LA PISTA =====
; ----------------------------------------------------------------------
lee_pista:		; Lee notas y ordenes hasta una espera (0xC0), que deja en DE: 0xFE el fin, 0x80 + voz y nota, 0xF1-0xFA ordenes
	call byte_pista		;6753   ; el byte siguiente
	cp 0feh		;6756   ; el fin?
	jp z,fin_pista		;6758   ; fin_pista: Se acaba el efecto o la musica
	ld b,a			;675b
	and 0c0h		;675c   ; los dos bits altos
	cp 0c0h		;675e   ; una orden?
	jr z,lee_pista_orden		;6760   ; lee_pista_orden
	ld a,b			;6762
	and 01fh		;6763   ; la voz
	ld hl,07d9eh		;6765   ; de la musica o del efecto?
	dec (hl)			;6768
	jr nz,lee_pista_nota		;6769   ; lee_pista_nota
	add a,007h		;676b   ; las del efecto empiezan en la 7
lee_pista_nota:
	inc (hl)			;676d   ; como estaba
	ld (07c40h),a		;676e   ; la voz
	call byte_pista		;6771   ; la nota
	cp 03fh		;6774   ; 0x3F: callar la voz
	jp z,orden_calla		;6776   ; orden_calla: La nota 0x3F
	add a,018h		;6779   ; dos octavas mas arriba
	ld b,a			;677b
	ld hl,07c57h		;677c   ; el transporte
	call lee_voz		;677f   ; lee_voz: A = la variable HL de la voz de 0x7C40
	add a,b			;6782   ; sumado
	call nota		;6783   ; que suene
	jr lee_pista		;6786   ; y sigue leyendo
lee_pista_orden:
	ld a,b			;6788
	and 03fh		;6789   ; la orden
	jr z,$+45		;678b   ; 0xC0: esperar
	cp 031h		;678d   ; 0xF1: el ritmo
	jr z,$+57		;678f
	cp 032h		;6791   ; 0xF2: el instrumento
	jr z,$+76		;6793
	sub 033h		;6795   ; 0xF3 en adelante: un valor para una voz
	ld h,000h		;6797
	ld l,a			;6799
	add hl,hl			;679a   ; dos bytes cada una
	ld de,067a8h		;679b   ; que variable cambia
	add hl,de			;679e
	ld a,(hl)			;679f   ; HL = la variable
	inc hl			;67a0
	ld h,(hl)			;67a1
	ld l,a			;67a2
	call voz_y_valor		;67a3   ; la voz y el valor
	jr lee_pista		;67a6   ; lee_pista: Lee notas y ordenes hasta una espera

; ----------------------------------------------------------------------
; DATOS variables_orden: La variable que cambia cada orden, de la 0xF3 a la
;   0xFA: volumen, transporte, una que nadie lee, canal, tres que nadie lee y
;   el acento
;   0x67a8..0x67b8  (16 bytes)
DATA_variables_orden:
	defw 07c4dh	; 67a8
	defw 07c57h	; 67aa
	defw 07c61h	; 67ac
	defw 07c6bh	; 67ae
	defw 07c75h	; 67b0
	defw 07c7fh	; 67b2
	defw 07c89h	; 67b4
	defw 07c93h	; 67b6

; ======================================================================
; CODIGO 0x67b8..0x6831  (121 bytes)
; ======================================================================


orden_espera:		; 0xC0 n: la espera, n x 64, en DE
	call byte_pista		;67b8   ; cuanto
	ld h,a			;67bb   ; n x 256
	ld l,000h		;67bc
	srl h		;67be   ; entre 4
	rr l		;67c0
	srl h		;67c2
	rr l		;67c4
	ex de,hl			;67c6   ; en DE
	ret			;67c7
orden_ritmo:		; 0xF1: lo que se resta en cada tic, dos bytes
	ld hl,07c3ch		;67c8   ; el de la musica
	ld a,(07d9eh)		;67cb   ; o el del efecto?
	or a			;67ce
	jr z,orden_ritmo_pone		;67cf   ; orden_ritmo_pone
	inc hl			;67d1   ; el del efecto
	inc hl			;67d2
orden_ritmo_pone:
	call byte_pista		;67d3   ; la mitad baja
	ld (hl),a			;67d6
	inc hl			;67d7
	call byte_pista		;67d8   ; la alta
	ld (hl),a			;67db
	jp lee_pista		;67dc   ; lee_pista: Lee notas y ordenes hasta una espera
orden_instrumento:		; 0xF2: el instrumento de una voz. Con el PSG, ademas, sus adornos
	ld hl,07c43h		;67df   ; el instrumento
	call voz_y_valor		;67e2   ; la voz y el numero
	ld a,(07d9eh)		;67e5   ; de la musica?
	or a			;67e8
	jr nz,instrumento		;67e9   ; instrumento: Los adornos del instrumento de la voz
	ld a,(0792ah)		;67eb   ; hay MSX-MUSIC?
	inc a			;67ee
	jr z,instrumento		;67ef   ; instrumento: Los adornos del instrumento de la voz
	jp lee_pista		;67f1   ; si: basta con el numero
voz_y_valor:		; La variable HL de la voz del byte siguiente = el otro byte
	call byte_pista		;67f4   ; la voz
	ld b,a			;67f7
	ld a,(07d9eh)		;67f8   ; de la musica?
	or a			;67fb
	jr z,voz_y_valor_pone		;67fc   ; voz_y_valor_pone
	ld a,007h		;67fe   ; las del efecto empiezan en la 7
	add a,b			;6800
	ld b,a			;6801
voz_y_valor_pone:
	ld a,b			;6802
	ld (07c40h),a		;6803   ; la voz
	call byte_pista		;6806   ; el valor
	jp pon_voz		;6809   ; pon_voz: La variable HL de la voz = A

; ----------------------------------------------------------------------
; ===== EL MOTOR DE SONIDO: LOS INSTRUMENTOS DEL PSG =====
; ----------------------------------------------------------------------
instrumento:		; Los adornos del instrumento de la voz: ordenes de la tabla 0x6831 hasta un 0
	call sin_adornos		;680c   ; sin los de antes
	ld hl,07c43h		;680f   ; el instrumento
	call lee_voz		;6812   ; lee_voz: A = la variable HL de la voz de 0x7C40
	ld h,000h		;6815
	ld l,a			;6817
	add hl,hl			;6818   ; dos bytes cada uno
	ld de,0707dh		;6819   ; la tabla
	add hl,de			;681c
	ld e,(hl)			;681d   ; DE = sus ordenes
	inc hl			;681e
	ld d,(hl)			;681f
instrumento_orden:
	ld a,(de)			;6820   ; la orden
	inc de			;6821
	push de			;6822
	ld h,000h		;6823
	ld l,a			;6825
	add hl,hl			;6826   ; dos bytes cada una
	ld de,06831h		;6827   ; la tabla
	add hl,de			;682a
	ld a,(hl)			;682b   ; su rutina
	inc hl			;682c
	ld h,(hl)			;682d
	ld l,a			;682e
	pop de			;682f
	jp (hl)			;6830

; ----------------------------------------------------------------------
; DATOS ordenes_instrumento: 0 el fin (vuelve a la pista), 1 la envolvente, 2
;   el vibrato, 3 el deslizamiento y 4 el tremolo
;   0x6831..0x683b  (10 bytes)
DATA_ordenes_instrumento:
	defw 06753h	; 6831  -> lee_pista
	defw 0683bh	; 6833  -> inst_envolvente
	defw 06888h	; 6835  -> inst_vibrato
	defw 068aah	; 6837  -> inst_desliza
	defw 068c4h	; 6839  -> inst_tremolo

; ======================================================================
; CODIGO 0x683b..0x6a7e  (579 bytes)
; ======================================================================


inst_envolvente:		; Orden 1: una de las 16 envolventes, segun el volumen de la voz
	xor a			;683b
	ld hl,07cd9h		;683c   ; en marcha
	call pon_voz		;683f   ; pon_voz: La variable HL de la voz = A
	ld a,(de)			;6842   ; cual es
	inc de			;6843
	ld h,000h		;6844
	ld l,a			;6846
	push hl			;6847
	pop bc			;6848
	add hl,hl			;6849   ; tres bytes cada una
	add hl,bc			;684a
	ld bc,0709dh		;684b   ; la tabla
	add hl,bc			;684e
	ld b,(hl)			;684f   ; B = la fuerza del ataque
	inc hl			;6850
	push hl			;6851
	ld hl,07c4dh		;6852   ; el volumen de la voz
	call lee_voz		;6855   ; lee_voz: A = la variable HL de la voz de 0x7C40
	ld hl,07ca7h		;6858   ; hasta donde sube
	call pon_voz		;685b   ; pon_voz: La variable HL de la voz = A
	ld h,000h		;685e
	ld l,b			;6860
	add hl,hl			;6861   ; 16 por fuerza
	add hl,hl			;6862   ; x4
	add hl,hl			;6863   ; x8
	add hl,hl			;6864   ; x16
	ld d,000h		;6865
	ld e,a			;6867
	add hl,de			;6868   ; mas el volumen
	ld de,06f7dh		;6869   ; la tabla de volumenes
	add hl,de			;686c
	ld a,(hl)			;686d   ; el volumen de salida
	ld hl,07c9dh		;686e   ; guardado
	call pon_voz		;6871   ; pon_voz: La variable HL de la voz = A
	pop hl			;6874
	ld a,(hl)			;6875   ; tics de cada paso de la subida
	inc hl			;6876
	push hl			;6877
	ld hl,07cb1h		;6878   ; 0x7CB1 envolvente: tics de subida
	call pon_voz		;687b   ; pon_voz: La variable HL de la voz = A
	pop hl			;687e
	ld a,(hl)			;687f   ; tics de cada paso de la bajada
	ld hl,07cbbh		;6880   ; 0x7CBB envolvente: tics de bajada
	call pon_voz		;6883   ; pon_voz: La variable HL de la voz = A
	jr $-102		;6886
inst_vibrato:		; Orden 2: retraso, tics por paso y pasos
	xor a			;6888
	ld hl,07d15h		;6889   ; en marcha
	call pon_voz		;688c   ; pon_voz: La variable HL de la voz = A
	ld a,(de)			;688f   ; el retraso
	inc de			;6890
	ld hl,07ce3h		;6891   ; 0x7CE3 vibrato: retraso
	call pon_voz		;6894   ; pon_voz: La variable HL de la voz = A
	ld a,(de)			;6897   ; los tics
	inc de			;6898
	ld hl,07cedh		;6899   ; 0x7CED vibrato: tics
	call pon_voz		;689c   ; pon_voz: La variable HL de la voz = A
	ld a,(de)			;689f   ; los pasos
	inc de			;68a0
	ld hl,07cf7h		;68a1   ; 0x7CF7 vibrato: pasos
	call pon_voz		;68a4   ; pon_voz: La variable HL de la voz = A
	jp instrumento_orden		;68a7   ; instrumento_orden
inst_desliza:		; Orden 3: cada cuantos tics y cuanto baja el periodo. Ningun instrumento la usa
	xor a			;68aa
	ld hl,07d51h		;68ab   ; en marcha
	call pon_voz		;68ae   ; pon_voz: La variable HL de la voz = A
	ld a,(de)			;68b1   ; cada cuantos tics
	inc de			;68b2
	ld hl,07d33h		;68b3   ; 0x7D33 deslizamiento: cada cuantos tics
	call pon_voz		;68b6   ; pon_voz: La variable HL de la voz = A
	ld a,(de)			;68b9   ; cuanto
	inc de			;68ba
	ld hl,07d47h		;68bb   ; 0x7D47 deslizamiento: cuanto
	call pon_voz		;68be   ; pon_voz: La variable HL de la voz = A
	jp instrumento_orden		;68c1   ; instrumento_orden
inst_tremolo:		; Orden 4: retraso, tics por paso y pasos
	xor a			;68c4
	ld hl,07d8dh		;68c5   ; en marcha
	call pon_voz		;68c8   ; pon_voz: La variable HL de la voz = A
	ld a,(de)			;68cb   ; el retraso
	inc de			;68cc
	ld hl,07d5bh		;68cd   ; 0x7D5B tremolo: retraso
	call pon_voz		;68d0   ; pon_voz: La variable HL de la voz = A
	ld a,(de)			;68d3   ; los tics
	inc de			;68d4
	ld hl,07d65h		;68d5   ; 0x7D65 tremolo: tics
	call pon_voz		;68d8   ; pon_voz: La variable HL de la voz = A
	ld a,(de)			;68db   ; los pasos
	inc de			;68dc
	ld hl,07d6fh		;68dd   ; 0x7D6F tremolo: pasos
	call pon_voz		;68e0   ; pon_voz: La variable HL de la voz = A
	jp instrumento_orden		;68e3   ; instrumento_orden
sin_adornos:		; La voz sin envolvente, vibrato, deslizamiento ni tremolo
	ld a,0ffh		;68e6   ; 0xFF: no hay
	ld hl,07cd9h		;68e8   ; 0x7CD9 envolvente: tramo
	call pon_voz		;68eb   ; pon_voz: La variable HL de la voz = A
	ld hl,07d15h		;68ee   ; 0x7D15 vibrato: tramo
	call pon_voz		;68f1   ; pon_voz: La variable HL de la voz = A
	ld hl,07d51h		;68f4   ; 0x7D51 deslizamiento: tramo
	call pon_voz		;68f7   ; pon_voz: La variable HL de la voz = A
	ld hl,07d8dh		;68fa   ; 0x7D8D tremolo: tramo
	jp pon_voz		;68fd   ; pon_voz: La variable HL de la voz = A

; ----------------------------------------------------------------------
; ===== EL MOTOR DE SONIDO: ACABAR Y CALLAR =====
; ----------------------------------------------------------------------
fin_pista:		; Se acaba el efecto o la musica: sus voces, calladas
	ld a,(07d9eh)		;6900   ; era el efecto?
	cp 001h		;6903
	jr nz,fin_musica		;6905   ; fin_musica
	ld hl,07d9fh		;6907   ; lo que suena
	ld a,(hl)			;690a
	and 0feh		;690b   ; sin el efecto
	ld (hl),a			;690d
	ld a,007h		;690e   ; sus voces, desde la 7
	ld (07c40h),a		;6910   ; 0x7C40 la voz
fin_efecto_voz:
	call calla_voz		;6913   ; callada
	ld hl,07c40h		;6916   ; 0x7C40 la voz
	inc (hl)			;6919   ; la siguiente
	ld a,(hl)			;691a
	cp 00ah		;691b   ; hasta la 9
	jr nz,fin_efecto_voz		;691d   ; fin_efecto_voz
	ret			;691f
fin_musica:
	ld hl,07d9fh		;6920   ; lo que suena
	ld a,(hl)			;6923
	and 0fdh		;6924   ; sin la musica
	ld (hl),a			;6926
	xor a			;6927
	ld (07da0h),a		;6928   ; no suena
	ld (07c40h),a		;692b   ; desde la voz 0
	inc a			;692e
	ld (07921h),a		;692f   ; para encadenar la siguiente
fin_musica_voz:
	call calla_voz		;6932   ; callada
	ld hl,07c40h		;6935   ; 0x7C40 la voz
	inc (hl)			;6938   ; la siguiente
	ld a,(hl)			;6939
	cp 007h		;693a   ; hasta la 6
	ret z			;693c
	jr fin_musica_voz		;693d   ; fin_musica_voz
orden_calla:		; La nota 0x3F: la voz calla
	call calla_voz		;693f   ; callada
	jp lee_pista		;6942   ; y sigue leyendo
calla_voz:		; La voz marcada como callada, y su canal del MSX-MUSIC sin tecla o el del PSG a cero
	ld a,001h		;6945   ; 1: calla
	ld hl,07ccfh		;6947   ; 0x7CCF voz: calla
	call pon_voz		;694a   ; pon_voz: La variable HL de la voz = A
	ld a,(07d9eh)		;694d   ; el efecto va siempre por el PSG
	or a			;6950
	jr nz,calla_voz_psg		;6951   ; calla_voz_psg
	ld a,(0792ah)		;6953   ; hay MSX-MUSIC?
	inc a			;6956
	jr z,calla_voz_psg		;6957   ; calla_voz_psg
	call canal_de_voz		;6959   ; el canal
	cp 006h		;695c   ; los tambores no se callan
	ret z			;695e
	ld d,020h		;695f   ; el registro 0x20 + canal
	call fm_copia		;6961   ; lo que tiene
	and 0efh		;6964   ; sin la tecla
	ld e,a			;6966
	jp fm_canal		;6967   ; escrito
calla_voz_psg:
	call canal_de_voz		;696a   ; el canal
	cp 003h		;696d   ; el PSG solo tiene tres
	ret nc			;696f
	add a,008h		;6970   ; su volumen
	ld e,000h		;6972   ; a cero
	out (0a0h),a		;6974   ; registro del PSG
	ld a,e			;6976
	out (0a1h),a		;6977   ; callado
	ret			;6979

; ----------------------------------------------------------------------
; ===== EL MOTOR DE SONIDO: UNA NOTA =====
; ----------------------------------------------------------------------
nota:		; La nota A en la voz: al PSG o al MSX-MUSIC
	ld (07c42h),a		;697a   ; la nota
	xor a			;697d
	ld hl,07ccfh		;697e   ; la voz ya no calla
	call pon_voz		;6981   ; pon_voz: La variable HL de la voz = A
	ld a,(07d9eh)		;6984   ; el efecto va siempre por el PSG
	or a			;6987
	jr nz,nota_psg		;6988   ; nota_psg: Por el PSG
	ld a,(0792ah)		;698a   ; hay MSX-MUSIC?
	inc a			;698d
	jr nz,nota_fm		;698e   ; si: por alli
nota_psg:		; Por el PSG: el periodo, y los adornos desde el principio
	call canal_de_voz		;6990   ; el canal
	cp 003h		;6993   ; el PSG solo tiene tres
	ret nc			;6995
	call adornos_a_cero		;6996   ; los adornos, a empezar
	ld hl,(07c42h)		;6999   ; la nota
	ld h,000h		;699c
	add hl,hl			;699e   ; dos bytes por periodo
	ld de,06ebdh		;699f   ; los periodos
	add hl,de			;69a2
	push hl			;69a3
	call canal_de_voz		;69a4   ; el canal
	add a,a			;69a7   ; sus dos registros
	pop hl			;69a8
	ld e,(hl)			;69a9
	ld c,e			;69aa   ; C = la mitad baja
	inc hl			;69ab
	call psg_registro		;69ac   ; escrita
	inc a			;69af   ; el registro siguiente
	ld e,(hl)			;69b0
	ld b,e			;69b1   ; B = la mitad alta
	call psg_registro		;69b2   ; escrita
	ld hl,07d1fh		;69b5   ; el periodo que suena
	call pon_voz_doble		;69b8   ; pon_voz_doble: La variable de dos bytes HL de la voz = BC
	ld hl,07c4dh		;69bb   ; el volumen
	call lee_voz		;69be   ; lee_voz: A = la variable HL de la voz de 0x7C40
	ld e,a			;69c1
	call canal_de_voz		;69c2   ; el canal
	add a,008h		;69c5   ; su volumen
psg_registro:		; El registro A del PSG = E
	push af			;69c7
	out (0a0h),a		;69c8   ; registro del PSG
	ld a,e			;69ca
	out (0a1h),a		;69cb   ; su valor
	pop af			;69cd
	ret			;69ce
adornos_a_cero:		; Los adornos que tenga la voz vuelven a empezar
	ld hl,07cd9h		;69cf   ; la envolvente
	call lee_voz		;69d2   ; lee_voz: A = la variable HL de la voz de 0x7C40
	inc a			;69d5   ; 0xFF: no tiene
	jr z,adornos_vibrato		;69d6   ; adornos_vibrato
	xor a			;69d8
	call pon_voz		;69d9   ; desde el principio
adornos_vibrato:
	ld hl,07d15h		;69dc   ; el vibrato
	call lee_voz		;69df   ; lee_voz: A = la variable HL de la voz de 0x7C40
	inc a			;69e2   ; 0xFF: no tiene
	jr z,adornos_desliza		;69e3   ; adornos_desliza
	xor a			;69e5
	call pon_voz		;69e6   ; desde el principio
adornos_desliza:
	ld hl,07d51h		;69e9   ; el deslizamiento
	call lee_voz		;69ec   ; lee_voz: A = la variable HL de la voz de 0x7C40
	inc a			;69ef   ; 0xFF: no tiene
	jr z,adornos_tremolo		;69f0   ; adornos_tremolo
	xor a			;69f2
	call pon_voz		;69f3   ; desde el principio
adornos_tremolo:
	ld hl,07d8dh		;69f6   ; el tremolo
	call lee_voz		;69f9   ; lee_voz: A = la variable HL de la voz de 0x7C40
	inc a			;69fc   ; 0xFF: no tiene
	ret z			;69fd
	xor a			;69fe
	jp pon_voz		;69ff   ; desde el principio
nota_fm:		; Por el MSX-MUSIC: el tono, la tecla suelta y pulsada, y el instrumento con su volumen
	call canal_de_voz		;6a02   ; el canal
	cp 006h		;6a05   ; el 6 son los tambores
	jr z,tambor		;6a07   ; tambor: La voz 6
	ld hl,(07c42h)		;6a09   ; la nota
	ld h,000h		;6a0c
	add hl,hl			;6a0e   ; dos bytes cada una
	ld de,06de5h		;6a0f   ; su octava y su grado
	add hl,de			;6a12
	ld b,(hl)			;6a13   ; B = la octava
	inc hl			;6a14
	ld l,(hl)			;6a15   ; el grado
	ld h,000h		;6a16
	add hl,hl			;6a18   ; dos bytes cada uno
	ld de,06ea5h		;6a19   ; los tonos de una octava
	add hl,de			;6a1c
	ld a,(hl)			;6a1d   ; la mitad baja
	inc hl			;6a1e
	ld d,010h		;6a1f   ; el registro 0x10 + canal
	ld e,a			;6a21
	call fm_canal		;6a22   ; escrito
	ld a,(hl)			;6a25   ; la mitad alta
	sla b		;6a26   ; la octava, en los bits 1-3
	or b			;6a28   ; juntas
	push af			;6a29
	ld d,020h		;6a2a   ; el registro 0x20 + canal
	ld e,a			;6a2c
	call fm_canal		;6a2d   ; con la tecla suelta
	pop af			;6a30
	or 010h		;6a31   ; la tecla
	ld d,020h		;6a33   ; el registro 0x20 + canal
	ld e,a			;6a35
	call fm_canal		;6a36   ; y pulsada
	ld hl,07c43h		;6a39   ; el instrumento
	call lee_voz		;6a3c   ; lee_voz: A = la variable HL de la voz de 0x7C40
	sla a		;6a3f   ; en los cuatro bits altos
	sla a		;6a41
	sla a		;6a43
	sla a		;6a45
	ld b,a			;6a47
	ld hl,07c4dh		;6a48   ; el volumen
	call lee_voz		;6a4b   ; lee_voz: A = la variable HL de la voz de 0x7C40
	ld c,a			;6a4e
	ld hl,07c93h		;6a4f   ; mas el acento de esta nota
	call lee_voz		;6a52   ; lee_voz: A = la variable HL de la voz de 0x7C40
	add a,c			;6a55
	and 00fh		;6a56   ; de 0 a 15
	ld c,a			;6a58
	xor a			;6a59
	call pon_voz		;6a5a   ; el acento vale para una sola nota
	ld a,00fh		;6a5d   ; el chip atenua: 15 menos el volumen
	sub c			;6a5f
	or b			;6a60   ; con el instrumento
	ld d,030h		;6a61   ; el registro 0x30 + canal
	ld e,a			;6a63
	jp fm_canal		;6a64   ; escrito
tambor:		; La voz 6: cinco notas son los cinco tambores
	call tambor_volumen		;6a67   ; el volumen, en B y en C
	ld a,(07c42h)		;6a6a   ; la nota
	sub 018h		;6a6d   ; sin las dos octavas de mas
	sub 009h		;6a6f   ; desde la 9
	ld h,000h		;6a71
	ld l,a			;6a73
	add hl,hl			;6a74   ; dos bytes cada uno
	ld de,06a7eh		;6a75   ; su rutina
	add hl,de			;6a78
	ld a,(hl)			;6a79
	inc hl			;6a7a
	ld h,(hl)			;6a7b
	ld l,a			;6a7c
	jp (hl)			;6a7d   ; salta

; ----------------------------------------------------------------------
; DATOS tambores: Las rutinas de los cinco: bombo, caja, tom, plato y charles
;   0x6a7e..0x6a88  (10 bytes)
DATA_tambores:
	defw 06a88h	; 6a7e  -> tambor_bombo
	defw 06a95h	; 6a80  -> tambor_caja
	defw 06aaah	; 6a82  -> tambor_tom
	defw 06abfh	; 6a84  -> tambor_plato
	defw 06ad4h	; 6a86  -> tambor_charles

; ======================================================================
; CODIGO 0x6a88..0x6de5  (861 bytes)
; ======================================================================


tambor_bombo:
	ld d,0efh		;6a88   ; su bit, a 0
	ld e,010h		;6a8a   ; y a 1
	call tambor_toca		;6a8c   ; suelto y pulsado
	ld e,c			;6a8f   ; su volumen
	ld a,036h		;6a90   ; el registro 0x36
	jp fm_registro		;6a92   ; fm_registro: El registro A del MSX-MUSIC = E
tambor_caja:
	ld d,0f7h		;6a95   ; su bit, a 0
	ld e,008h		;6a97   ; y a 1
	call tambor_toca		;6a99   ; suelta y pulsada
	ld hl,07d97h		;6a9c   ; el volumen que comparte con el charles
	ld a,(hl)			;6a9f
	and 0f0h		;6aa0   ; el del otro se queda
	or c			;6aa2
	ld (hl),a			;6aa3
	ld e,a			;6aa4   ; su volumen
	ld a,037h		;6aa5   ; el registro 0x37
	jp fm_registro		;6aa7   ; fm_registro: El registro A del MSX-MUSIC = E
tambor_tom:
	ld d,0fbh		;6aaa   ; su bit, a 0
	ld e,004h		;6aac   ; y a 1
	call tambor_toca		;6aae   ; suelto y pulsado
	ld hl,07d98h		;6ab1   ; el volumen que comparte con el plato
	ld a,(hl)			;6ab4
	and 00fh		;6ab5   ; el del otro se queda
	or b			;6ab7
	ld (hl),a			;6ab8
	ld e,a			;6ab9   ; su volumen
	ld a,038h		;6aba   ; el registro 0x38
	jp fm_registro		;6abc   ; fm_registro: El registro A del MSX-MUSIC = E
tambor_plato:
	ld d,0fdh		;6abf   ; su bit, a 0
	ld e,002h		;6ac1   ; y a 1
	call tambor_toca		;6ac3   ; suelto y pulsado
	ld hl,07d98h		;6ac6   ; el volumen que comparte con el tom
	ld a,(hl)			;6ac9
	and 0f0h		;6aca   ; el del otro se queda
	or c			;6acc
	ld (hl),a			;6acd
	ld e,a			;6ace   ; su volumen
	ld a,038h		;6acf   ; el registro 0x38
	jp fm_registro		;6ad1   ; fm_registro: El registro A del MSX-MUSIC = E
tambor_charles:
	ld d,0feh		;6ad4   ; su bit, a 0
	ld e,001h		;6ad6   ; y a 1
	call tambor_toca		;6ad8   ; suelto y pulsado
	ld hl,07d97h		;6adb   ; el volumen que comparte con la caja
	ld a,(hl)			;6ade
	and 00fh		;6adf   ; el del otro se queda
	or b			;6ae1
	ld (hl),a			;6ae2
	ld e,a			;6ae3   ; su volumen
	ld a,037h		;6ae4   ; el registro 0x37
	jp fm_registro		;6ae6   ; fm_registro: El registro A del MSX-MUSIC = E
tambor_volumen:		; 15 menos el volumen con su acento: en C, y en los bits altos de B
	ld hl,07c4dh		;6ae9   ; el volumen
	call lee_voz		;6aec   ; lee_voz: A = la variable HL de la voz de 0x7C40
	ld c,a			;6aef
	ld hl,07c93h		;6af0   ; mas el acento
	call lee_voz		;6af3   ; lee_voz: A = la variable HL de la voz de 0x7C40
	add a,c			;6af6
	and 00fh		;6af7   ; de 0 a 15
	push af			;6af9
	xor a			;6afa
	call pon_voz		;6afb   ; el acento, a cero
	pop af			;6afe
	ld c,a			;6aff
	ld a,00fh		;6b00   ; el chip atenua
	sub c			;6b02
	ld c,a			;6b03   ; en C
	sla a		;6b04   ; en los cuatro bits altos
	sla a		;6b06
	sla a		;6b08
	sla a		;6b0a
	ld b,a			;6b0c   ; en B
	ret			;6b0d
tambor_toca:		; El registro 0x0E sin el bit de D y luego con el de E
	ld hl,07d99h		;6b0e   ; la copia del registro 0x0E
	ld a,(hl)			;6b11
	and d			;6b12   ; suelto
	ld (hl),a			;6b13
	push af			;6b14
	push de			;6b15
	ld e,a			;6b16
	ld a,00eh		;6b17   ; el registro 0x0E
	call fm_registro		;6b19   ; escrito
	pop de			;6b1c
	pop af			;6b1d
	or e			;6b1e   ; y pulsado
	ld e,a			;6b1f
	ld a,00eh		;6b20   ; el registro 0x0E
	jp fm_registro		;6b22   ; fm_registro: El registro A del MSX-MUSIC = E

; ----------------------------------------------------------------------
; ===== EL MOTOR DE SONIDO: LOS ADORNOS, SOLO EN EL PSG =====
; ----------------------------------------------------------------------
adornos:		; Un tic de envolvente, vibrato, deslizamiento y tremolo de cada voz del PSG que suene
	ld a,(0792ah)		;6b25   ; hay MSX-MUSIC?
	inc a			;6b28
	jr nz,adornos_efecto		;6b29   ; si: la musica no los necesita
	xor a			;6b2b
	ld (07c40h),a		;6b2c   ; desde la voz 0
adornos_musica:
	ld hl,07ccfh		;6b2f   ; calla?
	call lee_voz		;6b32   ; lee_voz: A = la variable HL de la voz de 0x7C40
	or a			;6b35
	jr nz,adornos_musica_otra		;6b36   ; adornos_musica_otra
	call envolvente		;6b38   ; la envolvente
	call vibrato		;6b3b   ; el vibrato
	call desliza		;6b3e   ; el deslizamiento
	call tremolo		;6b41   ; el tremolo
adornos_musica_otra:
	ld hl,07c40h		;6b44   ; 0x7C40 la voz
	inc (hl)			;6b47   ; la siguiente
	ld a,(hl)			;6b48
	cp 003h		;6b49   ; tres voces
	jr z,adornos_efecto		;6b4b   ; adornos_efecto
	jr adornos_musica		;6b4d   ; adornos_musica
adornos_efecto:
	ld a,(07d9fh)		;6b4f   ; suena un efecto?
	and 001h		;6b52
	ret z			;6b54
	ld a,007h		;6b55   ; desde la voz 7
	ld (07c40h),a		;6b57   ; 0x7C40 la voz
adornos_efecto_voz:
	ld hl,07ccfh		;6b5a   ; calla?
	call lee_voz		;6b5d   ; lee_voz: A = la variable HL de la voz de 0x7C40
	or a			;6b60
	jr nz,adornos_efecto_otra		;6b61   ; adornos_efecto_otra
	call envolvente		;6b63   ; la envolvente
	call vibrato		;6b66   ; el vibrato
	call desliza		;6b69   ; el deslizamiento
	call tremolo		;6b6c   ; el tremolo
adornos_efecto_otra:
	ld hl,07c40h		;6b6f   ; 0x7C40 la voz
	inc (hl)			;6b72   ; la siguiente
	ld a,(hl)			;6b73
	cp 00ah		;6b74   ; hasta la 9
	jr nz,adornos_efecto_voz		;6b76   ; adornos_efecto_voz
	ret			;6b78
envolvente:		; Sube paso a paso hasta el volumen y luego baja hasta 0
	ld hl,07cd9h		;6b79   ; en que tramo va
	call lee_voz		;6b7c   ; lee_voz: A = la variable HL de la voz de 0x7C40
	cp 001h		;6b7f   ; subiendo?
	jr z,envolvente_sube		;6b81   ; envolvente_sube
	cp 002h		;6b83   ; bajando?
	jr z,envolvente_baja		;6b85   ; envolvente_baja
	ld hl,07c9dh		;6b87   ; el primer tic: el volumen de salida
	call lee_voz		;6b8a   ; lee_voz: A = la variable HL de la voz de 0x7C40
	ld hl,07c4dh		;6b8d   ; puesto
	call pon_voz		;6b90   ; pon_voz: La variable HL de la voz = A
	call volumen_psg		;6b93   ; y al PSG
	ld hl,07cd9h		;6b96   ; al tramo de subir
	call sube_voz		;6b99   ; sube_voz: Suma 1 a la variable HL de la voz
	xor a			;6b9c
	ld hl,07cc5h		;6b9d   ; la cuenta de tics
	jp pon_voz		;6ba0   ; pon_voz: La variable HL de la voz = A
envolvente_sube:
	ld hl,07cb1h		;6ba3   ; tics de cada paso
	call lee_voz		;6ba6   ; lee_voz: A = la variable HL de la voz de 0x7C40
	ld b,a			;6ba9
	ld hl,07cc5h		;6baa   ; uno mas
	call sube_voz		;6bad   ; sube_voz: Suma 1 a la variable HL de la voz
	cp b			;6bb0   ; toca?
	ret nz			;6bb1
	xor a			;6bb2
	call pon_voz		;6bb3   ; la cuenta, a cero
	ld hl,07c4dh		;6bb6   ; un paso mas de volumen
	call sube_voz		;6bb9   ; sube_voz: Suma 1 a la variable HL de la voz
	ld e,a			;6bbc
	call volumen_psg		;6bbd   ; al PSG
	ld hl,07ca7h		;6bc0   ; hasta donde
	call lee_voz		;6bc3   ; lee_voz: A = la variable HL de la voz de 0x7C40
	cp e			;6bc6   ; ha llegado?
	ret nz			;6bc7
	ld hl,07cd9h		;6bc8   ; si: a bajar
	call sube_voz		;6bcb   ; sube_voz: Suma 1 a la variable HL de la voz
envolvente_baja:
	ld hl,07cbbh		;6bce   ; tics de cada paso
	call lee_voz		;6bd1   ; lee_voz: A = la variable HL de la voz de 0x7C40
	ld b,a			;6bd4
	ld hl,07cc5h		;6bd5   ; los que lleva
	call lee_voz		;6bd8   ; lee_voz: A = la variable HL de la voz de 0x7C40
	inc a			;6bdb   ; uno mas
	call pon_voz		;6bdc   ; pon_voz: La variable HL de la voz = A
	cp b			;6bdf   ; toca?
	ret nz			;6be0
	xor a			;6be1
	call pon_voz		;6be2   ; la cuenta, a cero
	ld hl,07c4dh		;6be5   ; el volumen
	call lee_voz		;6be8   ; lee_voz: A = la variable HL de la voz de 0x7C40
	or a			;6beb   ; ya es 0?
	ret z			;6bec
	dec a			;6bed   ; un paso menos
	call pon_voz		;6bee   ; pon_voz: La variable HL de la voz = A
volumen_psg:		; El volumen A, al canal de la voz
	push af			;6bf1
	push de			;6bf2
	push hl			;6bf3
	and 00fh		;6bf4   ; de 0 a 15
	ld e,a			;6bf6
	call canal_de_voz		;6bf7   ; el canal
	add a,008h		;6bfa   ; su registro de volumen
	out (0a0h),a		;6bfc   ; registro del PSG
	ld a,e			;6bfe
	out (0a1h),a		;6bff   ; su valor
	pop hl			;6c01
	pop de			;6c02
	pop af			;6c03
	ret			;6c04
vibrato:		; Tras el retraso, el periodo sube unos pasos y los vuelve a bajar
	ld hl,07d15h		;6c05   ; en que tramo va
	call lee_voz		;6c08   ; lee_voz: A = la variable HL de la voz de 0x7C40
	cp 001h		;6c0b   ; en el retraso?
	jr z,vibrato_retraso		;6c0d   ; vibrato_retraso
	cp 002h		;6c0f   ; subiendo?
	jr z,vibrato_sube		;6c11   ; vibrato_sube
	cp 003h		;6c13   ; bajando?
	jr z,vibrato_baja		;6c15   ; vibrato_baja
	ld hl,07ce3h		;6c17   ; el primer tic: el retraso
	call lee_voz		;6c1a   ; lee_voz: A = la variable HL de la voz de 0x7C40
	ld hl,07d0bh		;6c1d   ; a la cuenta
	call pon_voz		;6c20   ; pon_voz: La variable HL de la voz = A
	ld hl,07d15h		;6c23   ; 0x7D15 vibrato: tramo
	jp sube_voz		;6c26   ; y a esperarlo
vibrato_retraso:
	ld hl,07d0bh		;6c29   ; 0x7D0B vibrato: cuenta
	call baja_voz		;6c2c   ; un tic menos
	or a			;6c2f
	ret nz			;6c30   ; todavia
	ld hl,07d15h		;6c31   ; a subir
	call sube_voz		;6c34   ; sube_voz: Suma 1 a la variable HL de la voz
	ld hl,07cedh		;6c37   ; los tics de cada paso
	call lee_voz		;6c3a   ; lee_voz: A = la variable HL de la voz de 0x7C40
	ld hl,07d0bh		;6c3d   ; a la cuenta
	call pon_voz		;6c40   ; pon_voz: La variable HL de la voz = A
	xor a			;6c43
	ld hl,07d01h		;6c44   ; ningun paso dado
	jp pon_voz		;6c47   ; pon_voz: La variable HL de la voz = A
vibrato_sube:
	ld hl,07d0bh		;6c4a   ; 0x7D0B vibrato: cuenta
	call baja_voz		;6c4d   ; un tic menos
	or a			;6c50
	ret nz			;6c51   ; todavia
	ld hl,07cedh		;6c52   ; los tics de cada paso
	call lee_voz		;6c55   ; lee_voz: A = la variable HL de la voz de 0x7C40
	ld hl,07d0bh		;6c58   ; a la cuenta
	call pon_voz		;6c5b   ; pon_voz: La variable HL de la voz = A
	ld hl,07d1fh		;6c5e   ; el periodo
	call lee_voz_doble		;6c61   ; lee_voz_doble: BC = la variable de dos bytes HL de la voz
	inc bc			;6c64   ; uno mas
	call pon_voz_doble		;6c65   ; guardado
	call periodo_psg		;6c68   ; al PSG
	ld hl,07d01h		;6c6b   ; un paso mas
	call sube_voz		;6c6e   ; sube_voz: Suma 1 a la variable HL de la voz
	ld b,a			;6c71
	ld hl,07cf7h		;6c72   ; cuantos son
	call lee_voz		;6c75   ; lee_voz: A = la variable HL de la voz de 0x7C40
	cp b			;6c78   ; todos?
	ret nz			;6c79
	xor a			;6c7a
	ld hl,07d01h		;6c7b   ; si: a cero
	call pon_voz		;6c7e   ; pon_voz: La variable HL de la voz = A
	ld hl,07d15h		;6c81   ; y a bajar
	jp sube_voz		;6c84   ; sube_voz: Suma 1 a la variable HL de la voz
vibrato_baja:
	ld hl,07d0bh		;6c87   ; 0x7D0B vibrato: cuenta
	call baja_voz		;6c8a   ; un tic menos
	or a			;6c8d
	ret nz			;6c8e   ; todavia
	ld hl,07cedh		;6c8f   ; los tics de cada paso
	call lee_voz		;6c92   ; lee_voz: A = la variable HL de la voz de 0x7C40
	ld hl,07d0bh		;6c95   ; a la cuenta
	call pon_voz		;6c98   ; pon_voz: La variable HL de la voz = A
	ld hl,07d1fh		;6c9b   ; el periodo
	call lee_voz_doble		;6c9e   ; lee_voz_doble: BC = la variable de dos bytes HL de la voz
	dec bc			;6ca1   ; uno menos
	call pon_voz_doble		;6ca2   ; guardado
	call periodo_psg		;6ca5   ; al PSG
	ld hl,07d01h		;6ca8   ; un paso mas
	call sube_voz		;6cab   ; sube_voz: Suma 1 a la variable HL de la voz
	ld b,a			;6cae
	ld hl,07cf7h		;6caf   ; cuantos son
	call lee_voz		;6cb2   ; lee_voz: A = la variable HL de la voz de 0x7C40
	cp b			;6cb5   ; todos?
	ret nz			;6cb6
	xor a			;6cb7
	ld hl,07d01h		;6cb8   ; si: a cero
	call pon_voz		;6cbb   ; pon_voz: La variable HL de la voz = A
	ld hl,07d15h		;6cbe   ; y a subir otra vez
	jp baja_voz		;6cc1   ; baja_voz: Le resta 1
desliza:		; Cada tantos tics baja el periodo. No se usa: ningun instrumento lleva la orden 3
	ld hl,07d51h		;6cc4   ; en marcha?
	call lee_voz		;6cc7   ; lee_voz: A = la variable HL de la voz de 0x7C40
	cp 001h		;6cca
	jr z,desliza_tic		;6ccc   ; desliza_tic
	ld hl,07d33h		;6cce   ; el primer tic: cada cuantos
	call lee_voz		;6cd1   ; lee_voz: A = la variable HL de la voz de 0x7C40
	ld hl,07d3dh		;6cd4   ; a la cuenta
	call pon_voz		;6cd7   ; pon_voz: La variable HL de la voz = A
	ld hl,07d51h		;6cda   ; 0x7D51 deslizamiento: tramo
	jp sube_voz		;6cdd   ; en marcha
desliza_tic:
	ld hl,07d3dh		;6ce0   ; 0x7D3D deslizamiento: cuenta
	call baja_voz		;6ce3   ; un tic menos
	or a			;6ce6
	ret nz			;6ce7   ; todavia
	ld hl,07d33h		;6ce8   ; cada cuantos
	call lee_voz		;6ceb   ; lee_voz: A = la variable HL de la voz de 0x7C40
	ld hl,07d3dh		;6cee   ; a la cuenta
	call pon_voz		;6cf1   ; pon_voz: La variable HL de la voz = A
	ld hl,07d47h		;6cf4   ; cuanto
	call lee_voz		;6cf7   ; lee_voz: A = la variable HL de la voz de 0x7C40
	ld hl,07d1fh		;6cfa   ; el periodo
	call lee_voz_doble		;6cfd   ; lee_voz_doble: BC = la variable de dos bytes HL de la voz
	neg		;6d00   ; lo que se quita
	add a,c			;6d02   ; sumado, con el signo cambiado
	ld c,a			;6d03
	ld a,b			;6d04
	adc a,000h		;6d05
	ld b,a			;6d07
	call pon_voz_doble		;6d08   ; guardado
periodo_psg:		; El periodo BC, al canal de la voz
	call canal_de_voz		;6d0b   ; el canal
	add a,a			;6d0e   ; sus dos registros
	ld e,c			;6d0f   ; la mitad baja
	push af			;6d10
	out (0a0h),a		;6d11   ; registro del PSG
	ld a,e			;6d13
	out (0a1h),a		;6d14   ; su valor
	pop af			;6d16
	inc a			;6d17   ; el siguiente
	ld e,b			;6d18   ; la mitad alta
	out (0a0h),a		;6d19   ; registro del PSG
	ld a,e			;6d1b
	out (0a1h),a		;6d1c   ; su valor
	ret			;6d1e
tremolo:		; Tras el retraso, el volumen baja unos pasos y los vuelve a subir
	ld hl,07d8dh		;6d1f   ; en que tramo va
	call lee_voz		;6d22   ; lee_voz: A = la variable HL de la voz de 0x7C40
	cp 001h		;6d25   ; en el retraso?
	jr z,tremolo_retraso		;6d27   ; tremolo_retraso
	cp 002h		;6d29   ; bajando?
	jr z,tremolo_baja		;6d2b   ; tremolo_baja
	cp 003h		;6d2d   ; subiendo?
	jr z,tremolo_sube		;6d2f   ; tremolo_sube
	ld hl,07d5bh		;6d31   ; el primer tic: el retraso
	call lee_voz		;6d34   ; lee_voz: A = la variable HL de la voz de 0x7C40
	ld hl,07d83h		;6d37   ; a la cuenta
	call pon_voz		;6d3a   ; pon_voz: La variable HL de la voz = A
	ld hl,07d8dh		;6d3d   ; 0x7D8D tremolo: tramo
	jp sube_voz		;6d40   ; y a esperarlo
tremolo_retraso:
	ld hl,07d83h		;6d43   ; 0x7D83 tremolo: cuenta
	call baja_voz		;6d46   ; un tic menos
	or a			;6d49
	ret nz			;6d4a   ; todavia
	ld hl,07d8dh		;6d4b   ; a bajar
	call sube_voz		;6d4e   ; sube_voz: Suma 1 a la variable HL de la voz
	ld hl,07d65h		;6d51   ; los tics de cada paso
	call lee_voz		;6d54   ; lee_voz: A = la variable HL de la voz de 0x7C40
	ld hl,07d83h		;6d57   ; a la cuenta
	call pon_voz		;6d5a   ; pon_voz: La variable HL de la voz = A
	xor a			;6d5d
	ld hl,07d79h		;6d5e   ; ningun paso dado
	jp pon_voz		;6d61   ; pon_voz: La variable HL de la voz = A
tremolo_baja:
	ld hl,07d83h		;6d64   ; 0x7D83 tremolo: cuenta
	call baja_voz		;6d67   ; un tic menos
	or a			;6d6a
	ret nz			;6d6b   ; todavia
	ld hl,07d65h		;6d6c   ; los tics de cada paso
	call lee_voz		;6d6f   ; lee_voz: A = la variable HL de la voz de 0x7C40
	ld hl,07d83h		;6d72   ; a la cuenta
	call pon_voz		;6d75   ; pon_voz: La variable HL de la voz = A
	ld hl,07c4dh		;6d78   ; el volumen
	call lee_voz		;6d7b   ; lee_voz: A = la variable HL de la voz de 0x7C40
	or a			;6d7e   ; ya es 0?
	jr z,tremolo_baja_paso		;6d7f   ; tremolo_baja_paso
	dec a			;6d81   ; uno menos
	call pon_voz		;6d82   ; pon_voz: La variable HL de la voz = A
	call volumen_psg		;6d85   ; al PSG
tremolo_baja_paso:
	ld hl,07d79h		;6d88   ; un paso mas
	call sube_voz		;6d8b   ; sube_voz: Suma 1 a la variable HL de la voz
	ld b,a			;6d8e
	ld hl,07d6fh		;6d8f   ; cuantos son
	call lee_voz		;6d92   ; lee_voz: A = la variable HL de la voz de 0x7C40
	cp b			;6d95   ; todos?
	ret nz			;6d96
	xor a			;6d97
	ld hl,07d79h		;6d98   ; si: a cero
	call pon_voz		;6d9b   ; pon_voz: La variable HL de la voz = A
	ld hl,07d8dh		;6d9e   ; y a subir
	jp sube_voz		;6da1   ; sube_voz: Suma 1 a la variable HL de la voz
tremolo_sube:
	ld hl,07d83h		;6da4   ; 0x7D83 tremolo: cuenta
	call baja_voz		;6da7   ; un tic menos
	or a			;6daa
	ret nz			;6dab   ; todavia
	ld hl,07d65h		;6dac   ; los tics de cada paso
	call lee_voz		;6daf   ; lee_voz: A = la variable HL de la voz de 0x7C40
	ld hl,07d83h		;6db2   ; a la cuenta
	call pon_voz		;6db5   ; pon_voz: La variable HL de la voz = A
	ld hl,07c4dh		;6db8   ; el volumen
	call lee_voz		;6dbb   ; lee_voz: A = la variable HL de la voz de 0x7C40
	cp 00fh		;6dbe   ; ya es 15?
	jr nc,tremolo_sube_paso		;6dc0   ; tremolo_sube_paso
	inc a			;6dc2   ; uno mas
	call pon_voz		;6dc3   ; pon_voz: La variable HL de la voz = A
	call volumen_psg		;6dc6   ; al PSG
tremolo_sube_paso:
	ld hl,07d79h		;6dc9   ; un paso mas
	call sube_voz		;6dcc   ; sube_voz: Suma 1 a la variable HL de la voz
	ld b,a			;6dcf
	ld hl,07d6fh		;6dd0   ; cuantos son
	call lee_voz		;6dd3   ; lee_voz: A = la variable HL de la voz de 0x7C40
	cp b			;6dd6   ; todos?
	ret nz			;6dd7
	xor a			;6dd8
	ld hl,07d79h		;6dd9   ; si: a cero
	call pon_voz		;6ddc   ; pon_voz: La variable HL de la voz = A
	ld hl,07d8dh		;6ddf   ; y a bajar otra vez
	jp baja_voz		;6de2   ; baja_voz: Le resta 1

; ----------------------------------------------------------------------
; DATOS notas_fm: Las 96 notas del MSX-MUSIC: octava y grado
;   0x6de5..0x6ea5  (192 bytes)

; ----------------------------------------------------------------------
; ===== TABLAS DEL SONIDO =====
; ----------------------------------------------------------------------
DATA_notas_fm:
	defb 000h,000h,000h,001h,000h,002h,000h,003h,000h,004h,000h,005h,000h,006h,000h,007h,000h,008h,000h,009h,000h,00ah,000h,00bh	; 6de5  ........................
	defb 001h,000h,001h,001h,001h,002h,001h,003h,001h,004h,001h,005h,001h,006h,001h,007h,001h,008h,001h,009h,001h,00ah,001h,00bh	; 6dfd  ........................
	defb 002h,000h,002h,001h,002h,002h,002h,003h,002h,004h,002h,005h,002h,006h,002h,007h,002h,008h,002h,009h,002h,00ah,002h,00bh	; 6e15  ........................
	defb 003h,000h,003h,001h,003h,002h,003h,003h,003h,004h,003h,005h,003h,006h,003h,007h,003h,008h,003h,009h,003h,00ah,003h,00bh	; 6e2d  ........................
	defb 004h,000h,004h,001h,004h,002h,004h,003h,004h,004h,004h,005h,004h,006h,004h,007h,004h,008h,004h,009h,004h,00ah,004h,00bh	; 6e45  ........................
	defb 005h,000h,005h,001h,005h,002h,005h,003h,005h,004h,005h,005h,005h,006h,005h,007h,005h,008h,005h,009h,005h,00ah,005h,00bh	; 6e5d  ........................
	defb 006h,000h,006h,001h,006h,002h,006h,003h,006h,004h,006h,005h,006h,006h,006h,007h,006h,008h,006h,009h,006h,00ah,006h,00bh	; 6e75  ........................
	defb 007h,000h,007h,001h,007h,002h,007h,003h,007h,004h,007h,005h,007h,006h,007h,007h,007h,008h,007h,009h,007h,00ah,007h,00bh	; 6e8d  ........................

; ----------------------------------------------------------------------
; DATOS tonos_fm: Los tonos de los 12 grados
;   0x6ea5..0x6ebd  (24 bytes)
DATA_tonos_fm:
	defw 000abh,000b5h,000c0h,000cch,000d8h,000e5h,000f2h,00101h,00110h,00120h,00131h,00143h	; 6ea5

; ----------------------------------------------------------------------
; DATOS periodos: Los periodos del PSG de las mismas 96 notas
;   0x6ebd..0x6f7d  (192 bytes)
DATA_periodos:
	defw 00d5dh,00c9ch,00be7h,00b3ch,00a9bh,00a02h,00973h,008ebh,0086bh,007f2h,00780h,00714h	; 6ebd
	defw 006afh,0064eh,005f4h,0059eh,0054eh,00501h,004bah,00476h,00436h,003f9h,003c0h,0038ah	; 6ed5
	defw 00357h,00327h,002fah,002cfh,002a7h,00281h,0025dh,0023bh,0021bh,001fdh,001e0h,001c5h	; 6eed
	defw 001ach,00194h,0017dh,00168h,00153h,00140h,0012eh,0011dh,0010dh,000feh,000f0h,000e3h	; 6f05
	defw 000d6h,000cah,000beh,000b4h,000aah,000a0h,00097h,0008fh,00087h,0007fh,00078h,00071h	; 6f1d
	defw 0006bh,00065h,0005fh,0005ah,00055h,00050h,0004ch,00047h,00043h,00040h,0003ch,00039h	; 6f35
	defw 00035h,00032h,00030h,0002dh,0002ah,00028h,00026h,00024h,00022h,00020h,0001eh,0001ch	; 6f4d
	defw 0001bh,00019h,00018h,00016h,00015h,00014h,00013h,00012h,00011h,00010h,0000fh,0000eh	; 6f65

; ----------------------------------------------------------------------
; DATOS volumenes: Volumen de salida por la fuerza de la envolvente (16) y el
;   volumen de la voz (16)
;   0x6f7d..0x707d  (256 bytes)
DATA_volumenes:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6f7d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h	; 6f8d  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,001h,001h,001h,001h,001h,002h	; 6f9d  ................
	defb 000h,000h,000h,000h,000h,001h,001h,001h,001h,001h,002h,002h,002h,002h,002h,003h	; 6fad  ................
	defb 000h,000h,000h,000h,001h,001h,001h,001h,002h,002h,002h,002h,003h,003h,003h,004h	; 6fbd  ................
	defb 000h,000h,000h,001h,001h,001h,002h,002h,002h,003h,003h,003h,004h,004h,004h,005h	; 6fcd  ................
	defb 000h,000h,000h,001h,001h,002h,002h,002h,003h,003h,004h,004h,004h,005h,005h,006h	; 6fdd  ................
	defb 000h,000h,000h,001h,001h,002h,002h,003h,003h,004h,004h,005h,005h,006h,006h,007h	; 6fed  ................
	defb 000h,000h,001h,001h,002h,002h,003h,003h,004h,004h,005h,005h,006h,006h,007h,008h	; 6ffd  ................
	defb 000h,000h,001h,001h,002h,003h,003h,004h,004h,005h,006h,006h,007h,007h,008h,009h	; 700d  ................
	defb 000h,000h,001h,002h,002h,003h,004h,004h,005h,006h,006h,007h,008h,008h,009h,00ah	; 701d  ................
	defb 000h,000h,001h,002h,002h,003h,004h,005h,005h,006h,007h,008h,008h,009h,00ah,00bh	; 702d  ................
	defb 000h,000h,001h,002h,003h,004h,004h,005h,006h,007h,008h,008h,009h,00ah,00bh,00ch	; 703d  ................
	defb 000h,000h,001h,002h,003h,004h,005h,006h,006h,007h,008h,009h,00ah,00bh,00ch,00dh	; 704d  ................
	defb 000h,000h,001h,002h,003h,004h,005h,006h,007h,008h,009h,00ah,00bh,00ch,00dh,00eh	; 705d  ................
	defb 000h,001h,002h,003h,004h,005h,006h,007h,008h,009h,00ah,00bh,00ch,00dh,00eh,00fh	; 706d  ................

; ----------------------------------------------------------------------
; DATOS instrumentos: Los 16 instrumentos
;   0x707d..0x709d  (32 bytes)
DATA_instrumentos:
	defw 070cdh,070d8h,070e3h,070eeh,070f9h,07104h,0710fh,0711ah	; 707d
	defw 07125h,07130h,0713bh,07146h,07151h,0715ch,07167h,07172h	; 708d

; ----------------------------------------------------------------------
; DATOS envolventes: Las 16 envolventes: fuerza, tics de cada paso de la
;   subida y de la bajada
;   0x709d..0x70cd  (48 bytes)
DATA_envolventes:
	defb 00eh,002h,008h	; 709d
	defb 00ch,003h,005h	; 70a0
	defb 00eh,001h,004h	; 70a3
	defb 00eh,001h,003h	; 70a6
	defb 00eh,001h,003h	; 70a9
	defb 00eh,001h,003h	; 70ac
	defb 00eh,001h,003h	; 70af
	defb 00eh,001h,003h	; 70b2
	defb 00eh,001h,003h	; 70b5
	defb 00eh,001h,003h	; 70b8
	defb 00eh,001h,003h	; 70bb
	defb 00eh,001h,003h	; 70be
	defb 00eh,001h,003h	; 70c1
	defb 00eh,001h,003h	; 70c4
	defb 00eh,001h,003h	; 70c7
	defb 00eh,001h,003h	; 70ca

; ----------------------------------------------------------------------
; DATOS instrumentos_ordenes: Las ordenes de los 16, 11 bytes cada uno. Los 16
;   son iguales: envolvente 0, vibrato 8-2-2 y tremolo 8-2-2
;   0x70cd..0x717d  (176 bytes)
DATA_instrumentos_ordenes:
	defb 001h,000h,002h,008h,002h,002h,004h,008h,002h,002h,000h	; 70cd  ...........
	defb 001h,000h,002h,008h,002h,002h,004h,008h,002h,002h,000h	; 70d8  ...........
	defb 001h,000h,002h,008h,002h,002h,004h,008h,002h,002h,000h	; 70e3  ...........
	defb 001h,000h,002h,008h,002h,002h,004h,008h,002h,002h,000h	; 70ee  ...........
	defb 001h,000h,002h,008h,002h,002h,004h,008h,002h,002h,000h	; 70f9  ...........
	defb 001h,000h,002h,008h,002h,002h,004h,008h,002h,002h,000h	; 7104  ...........
	defb 001h,000h,002h,008h,002h,002h,004h,008h,002h,002h,000h	; 710f  ...........
	defb 001h,000h,002h,008h,002h,002h,004h,008h,002h,002h,000h	; 711a  ...........
	defb 001h,000h,002h,008h,002h,002h,004h,008h,002h,002h,000h	; 7125  ...........
	defb 001h,000h,002h,008h,002h,002h,004h,008h,002h,002h,000h	; 7130  ...........
	defb 001h,000h,002h,008h,002h,002h,004h,008h,002h,002h,000h	; 713b  ...........
	defb 001h,000h,002h,008h,002h,002h,004h,008h,002h,002h,000h	; 7146  ...........
	defb 001h,000h,002h,008h,002h,002h,004h,008h,002h,002h,000h	; 7151  ...........
	defb 001h,000h,002h,008h,002h,002h,004h,008h,002h,002h,000h	; 715c  ...........
	defb 001h,000h,002h,008h,002h,002h,004h,008h,002h,002h,000h	; 7167  ...........
	defb 001h,000h,002h,008h,002h,002h,004h,008h,002h,002h,000h	; 7172  ...........

; ----------------------------------------------------------------------
; DATOS musicas: Las ocho musicas; la 7 esta la primera en memoria
;   0x717d..0x718d  (16 bytes)
DATA_musicas:
	defw 0719fh,072c2h,07419h,075a4h,076c7h,077a7h,0783eh,0718dh	; 717d

; ----------------------------------------------------------------------
; DATOS musica_7: El silencio: calla las tres voces y termina
;   0x718d..0x719f  (18 bytes)
DATA_musica_7:
	defb 0f6h,000h,000h,080h,03fh,0f6h,001h,001h,081h,03fh,0f6h,002h,002h,082h,03fh,0c0h	; 718d  ....?....?....?.
	defb 0c0h,0feh	; 719d

; ----------------------------------------------------------------------
; DATOS musica_0: La de Pac-Man, y la primera de la portada con la N apretada
;   0x719f..0x72c2  (291 bytes)
DATA_musica_0:
	defb 0f6h,000h,000h,0f3h,000h,00fh,0f2h,000h,00ch,0f1h,0e1h,000h,080h,018h,0f6h,001h	; 719f  ................
	defb 001h,081h,03fh,0f6h,002h,002h,0f3h,002h,00fh,0f2h,002h,00eh,082h,00ch,0c0h,00ch	; 71af  ..?.............
	defb 080h,03fh,0c0h,00ch,080h,024h,0c0h,00ch,080h,03fh,0c0h,00ch,080h,01fh,082h,03fh	; 71bf  .?...$...?.....?
	defb 0c0h,00ch,080h,03fh,0c0h,00ch,080h,01ch,082h,013h,0c0h,00ch,080h,03fh,0c0h,00ch	; 71cf  ...?.........?..
	defb 080h,024h,082h,00ch,0c0h,00ch,080h,01fh,0c0h,00ch,080h,03fh,0c0h,018h,080h,01ch	; 71df  .$.........?....
	defb 082h,03fh,0c0h,018h,080h,03fh,082h,013h,0c0h,018h,080h,019h,082h,00dh,0c0h,00ch	; 71ef  .?...?..........
	defb 080h,03fh,0c0h,00ch,080h,025h,0c0h,00ch,080h,03fh,0c0h,00ch,080h,020h,082h,03fh	; 71ff  .?...%...?... .?
	defb 0c0h,00ch,080h,03fh,0c0h,00ch,080h,01dh,082h,014h,0c0h,00ch,080h,03fh,0c0h,00ch	; 720f  ...?.........?..
	defb 080h,025h,082h,00dh,0c0h,00ch,080h,020h,0c0h,00ch,080h,03fh,0c0h,018h,080h,01dh	; 721f  .%..... ...?....
	defb 082h,03fh,0c0h,018h,080h,03fh,082h,014h,0c0h,018h,080h,018h,082h,00ch,0c0h,00ch	; 722f  .?...?..........
	defb 080h,03fh,0c0h,00ch,080h,024h,0c0h,00ch,080h,03fh,0c0h,00ch,080h,01fh,082h,03fh	; 723f  .?...$...?.....?
	defb 0c0h,00ch,080h,03fh,0c0h,00ch,080h,01ch,082h,013h,0c0h,00ch,080h,03fh,0c0h,00ch	; 724f  ...?.........?..
	defb 080h,024h,082h,00ch,0c0h,00ch,080h,01fh,0c0h,00ch,080h,03fh,0c0h,018h,080h,01ch	; 725f  .$.........?....
	defb 082h,03fh,0c0h,018h,080h,03fh,082h,013h,0c0h,018h,080h,01bh,082h,013h,0c0h,00ch	; 726f  .?...?..........
	defb 080h,01ch,0c0h,00ch,080h,01dh,0c0h,00ch,080h,03fh,0c0h,00ch,080h,01dh,082h,015h	; 727f  .........?......
	defb 0c0h,00ch,080h,01eh,0c0h,00ch,080h,01fh,0c0h,00ch,080h,03fh,0c0h,00ch,080h,01fh	; 728f  ...........?....
	defb 082h,017h,0c0h,00ch,080h,020h,0c0h,00ch,080h,021h,0c0h,00ch,080h,03fh,0c0h,00ch	; 729f  ..... ...!...?..
	defb 080h,024h,082h,018h,0c0h,018h,080h,03fh,0c0h,018h,080h,03fh,081h,03fh,082h,03fh	; 72af  .$.....?...?.?.?
	defb 0c0h,0c0h,0feh	; 72bf

; ----------------------------------------------------------------------
; DATOS musica_1: La de Galaxian
;   0x72c2..0x7419  (343 bytes)
DATA_musica_1:
	defb 0f6h,000h,000h,0f3h,000h,00fh,0f2h,000h,002h,0f1h,068h,001h,080h,030h,0f6h,001h	; 72c2  ..........h..0..
	defb 001h,081h,03fh,0f6h,002h,002h,082h,03fh,0c0h,00ch,080h,02fh,0c0h,00ch,080h,02dh	; 72d2  ..?....?.../...-
	defb 0c0h,00ch,080h,02bh,0c0h,00ch,080h,029h,0c0h,00ch,080h,028h,0c0h,00ch,080h,026h	; 72e2  ...+...)...(...&
	defb 0c0h,00ch,080h,024h,0c0h,00ch,080h,023h,0c0h,00ch,080h,021h,0c0h,00ch,080h,01fh	; 72f2  ...$...#...!....
	defb 0c0h,00ch,080h,013h,0c0h,018h,080h,018h,0c0h,018h,080h,013h,0c0h,00ch,0c0h,00ch	; 7302  ................
	defb 080h,018h,0c0h,018h,080h,01ch,0c0h,018h,080h,018h,0c0h,018h,080h,01ch,0c0h,018h	; 7312  ................
	defb 080h,01fh,0c0h,018h,080h,01ch,0c0h,018h,080h,01fh,0c0h,018h,080h,024h,0c0h,00ch	; 7322  .............$..
	defb 0c0h,024h,080h,03fh,0c0h,030h,080h,013h,0c0h,018h,080h,018h,0c0h,018h,080h,013h	; 7332  .$.?.0..........
	defb 0c0h,018h,080h,018h,0c0h,018h,080h,01ch,0c0h,00ch,0c0h,00ch,080h,018h,0c0h,018h	; 7342  ................
	defb 080h,01ch,0c0h,018h,080h,01fh,0c0h,018h,080h,01ch,0c0h,018h,080h,01fh,0c0h,018h	; 7352  ................
	defb 080h,024h,0c0h,030h,080h,03fh,0c0h,00ch,0c0h,024h,080h,01ch,0c0h,018h,080h,01ah	; 7362  .$.0.?...$......
	defb 0c0h,00ch,080h,01bh,0c0h,00ch,080h,01ah,0c0h,00ch,080h,01bh,0c0h,00ch,080h,01ah	; 7372  ................
	defb 0c0h,00ch,080h,01bh,0c0h,00ch,080h,01ah,0c0h,00ch,080h,01bh,0c0h,00ch,080h,01ah	; 7382  ................
	defb 0c0h,00ch,080h,01bh,0c0h,00ch,080h,01ah,0c0h,00ch,080h,01bh,0c0h,00ch,080h,01ah	; 7392  ................
	defb 0c0h,00ch,080h,01bh,0c0h,00ch,080h,01ah,0c0h,00ch,080h,01bh,0c0h,00ch,080h,018h	; 73a2  ................
	defb 0c0h,006h,080h,01ah,0c0h,006h,080h,01bh,0c0h,006h,080h,01dh,0c0h,006h,080h,01fh	; 73b2  ................
	defb 0c0h,006h,080h,021h,0c0h,006h,080h,023h,0c0h,006h,080h,024h,0c0h,006h,080h,018h	; 73c2  ...!...#...$....
	defb 0c0h,006h,080h,01ah,0c0h,006h,080h,01bh,0c0h,006h,080h,01dh,0c0h,006h,080h,01fh	; 73d2  ................
	defb 0c0h,006h,080h,021h,0c0h,006h,080h,023h,0c0h,006h,080h,024h,0c0h,006h,080h,018h	; 73e2  ...!...#...$....
	defb 0c0h,006h,080h,01ah,0c0h,006h,080h,01bh,0c0h,006h,080h,01dh,0c0h,006h,080h,01fh	; 73f2  ................
	defb 0c0h,006h,080h,021h,0c0h,006h,080h,023h,081h,03fh,082h,03fh,0c0h,006h,080h,024h	; 7402  ...!...#.?.?...$
	defb 0c0h,006h,080h,03fh,0c0h,0b4h,0feh	; 7412

; ----------------------------------------------------------------------
; DATOS musica_2: La de Mappy
;   0x7419..0x75a4  (395 bytes)
DATA_musica_2:
	defb 0f6h,000h,000h,0f3h,000h,00eh,0f2h,000h,00bh,0f1h,0c8h,000h,080h,01bh,0f6h,001h	; 7419  ................
	defb 001h,0f3h,001h,00eh,0f2h,001h,002h,081h,023h,0f6h,002h,002h,0f3h,002h,00dh,0f2h	; 7429  ........#.......
	defb 002h,00fh,082h,010h,0c0h,030h,080h,023h,082h,03fh,0c0h,030h,080h,021h,081h,020h	; 7439  .....0.#.?.0.!.
	defb 082h,00bh,0c0h,030h,080h,023h,081h,028h,082h,03fh,0c0h,024h,082h,010h,0c0h,00ch	; 7449  ...0.#.(.?.$....
	defb 080h,024h,081h,023h,0c0h,018h,082h,03fh,0c0h,00ch,082h,010h,0c0h,00ch,082h,00bh	; 7459  .$.#...?........
	defb 0c0h,024h,080h,023h,081h,023h,082h,03fh,0c0h,00ch,081h,026h,082h,010h,0c0h,024h	; 7469  .$.#.#.?...&...$
	defb 082h,012h,0c0h,00ch,081h,024h,082h,014h,0c0h,024h,082h,03fh,0c0h,00ch,080h,021h	; 7479  .....$...$.?...!
	defb 081h,023h,082h,015h,0c0h,030h,080h,023h,082h,03fh,0c0h,024h,081h,024h,0c0h,00ch	; 7489  .#...0.#.?.$.$..
	defb 080h,021h,081h,023h,082h,010h,0c0h,024h,080h,01fh,0c0h,00ch,080h,01ch,081h,021h	; 7499  .!.#...$.......!
	defb 082h,03fh,0c0h,024h,080h,021h,082h,015h,0c0h,00ch,081h,01fh,0c0h,018h,082h,03fh	; 74a9  .?.$.!.........?
	defb 0c0h,00ch,082h,015h,0c0h,00ch,082h,013h,0c0h,024h,081h,01eh,082h,03fh,0c0h,00ch	; 74b9  .........$...?..
	defb 081h,01ch,082h,012h,0c0h,024h,082h,03fh,0c0h,00ch,081h,01bh,082h,010h,0c0h,024h	; 74c9  .....$.?.......$
	defb 082h,03fh,0c0h,00ch,080h,03fh,081h,01ah,082h,00eh,0c0h,018h,081h,03fh,0c0h,018h	; 74d9  .?...?.......?..
	defb 080h,021h,081h,021h,082h,03fh,0c0h,024h,081h,023h,0c0h,00ch,080h,020h,081h,021h	; 74e9  .!.!.?.$.#... .!
	defb 082h,009h,0c0h,024h,081h,01fh,0c0h,00ch,080h,021h,081h,01ch,082h,03fh,0c0h,018h	; 74f9  ...$.....!...?..
	defb 081h,03fh,0c0h,00ch,082h,00eh,0c0h,00ch,080h,023h,081h,021h,0c0h,018h,082h,03fh	; 7509  .?.......#.!...?
	defb 0c0h,00ch,081h,023h,082h,00eh,0c0h,00ch,081h,021h,082h,009h,0c0h,024h,080h,021h	; 7519  ...#.....!...$.!
	defb 081h,01fh,082h,03fh,0c0h,00ch,081h,01ch,082h,00eh,0c0h,018h,081h,03fh,0c0h,00ch	; 7529  ...?.........?..
	defb 082h,010h,0c0h,00ch,081h,01ah,082h,012h,0c0h,024h,081h,01ch,082h,03fh,0c0h,00ch	; 7539  .........$...?..
	defb 080h,01fh,081h,01fh,082h,013h,0c0h,030h,080h,021h,081h,021h,082h,03fh,0c0h,030h	; 7549  .......0.!.!.?.0
	defb 080h,01fh,081h,023h,082h,00eh,0c0h,024h,080h,01ch,0c0h,00ch,081h,024h,082h,03fh	; 7559  ...#...$.....$.?
	defb 0c0h,024h,080h,01ah,082h,013h,0c0h,00ch,081h,026h,0c0h,018h,082h,03fh,0c0h,00ch	; 7569  .$.......&...?..
	defb 082h,013h,0c0h,00ch,081h,024h,082h,00eh,0c0h,024h,082h,03fh,0c0h,00ch,081h,023h	; 7579  .....$...$.?...#
	defb 082h,00dh,0c0h,024h,082h,03fh,0c0h,00ch,081h,021h,082h,00ch,0c0h,024h,082h,03fh	; 7589  ...$.?...!...$.?
	defb 0c0h,00ch,080h,03fh,081h,03fh,082h,03fh,0c0h,0c0h,0feh	; 7599  ...?.?.?...

; ----------------------------------------------------------------------
; DATOS musica_3: La de Dig Dug
;   0x75a4..0x76c7  (291 bytes)
DATA_musica_3:
	defb 0f6h,000h,000h,0f3h,000h,00fh,0f2h,000h,001h,0f1h,070h,000h,080h,02ah,0f6h,001h	; 75a4  ..........p..*..
	defb 001h,0f3h,001h,00fh,0f2h,001h,001h,081h,01eh,0f6h,002h,002h,082h,03fh,0c0h,00ch	; 75b4  .............?..
	defb 080h,02bh,081h,01fh,0c0h,00ch,080h,02bh,081h,01fh,0c0h,00ch,080h,02bh,081h,01fh	; 75c4  .+.....+.....+..
	defb 0c0h,00ch,080h,01eh,081h,012h,0c0h,00ch,080h,01fh,081h,013h,0c0h,00ch,080h,01eh	; 75d4  ................
	defb 081h,012h,0c0h,00ch,080h,01fh,081h,013h,0c0h,00ch,080h,03fh,081h,012h,0c0h,00ch	; 75e4  ...........?....
	defb 081h,013h,0c0h,00ch,081h,013h,0c0h,00ch,081h,013h,0c0h,00ch,080h,03fh,081h,03fh	; 75f4  .............?.?
	defb 0c0h,00ch,080h,02bh,081h,013h,0c0h,00ch,080h,02bh,081h,015h,0c0h,00ch,080h,02bh	; 7604  ...+.....+.....+
	defb 081h,017h,0c0h,00ch,080h,02bh,081h,018h,0c0h,00ch,080h,03fh,081h,013h,0c0h,00ch	; 7614  .....+.....?....
	defb 080h,028h,081h,018h,0c0h,00ch,080h,03fh,081h,013h,0c0h,00ch,080h,02bh,081h,018h	; 7624  .(.....?.....+..
	defb 0c0h,00ch,080h,028h,081h,013h,0c0h,00ch,081h,018h,0c0h,00ch,080h,02bh,081h,013h	; 7634  ...(.........+..
	defb 0c0h,00ch,080h,02dh,081h,018h,0c0h,00ch,080h,028h,081h,013h,0c0h,00ch,080h,028h	; 7644  ...-.....(.....(
	defb 081h,018h,0c0h,00ch,080h,028h,081h,013h,0c0h,00ch,081h,018h,0c0h,00ch,080h,026h	; 7654  .....(.........&
	defb 081h,013h,0c0h,00ch,080h,024h,081h,018h,0c0h,00ch,081h,013h,0c0h,00ch,080h,025h	; 7664  .....$.........%
	defb 081h,016h,0c0h,00ch,080h,03fh,081h,013h,0c0h,00ch,080h,01fh,081h,016h,0c0h,00ch	; 7674  .....?..........
	defb 080h,03fh,081h,013h,0c0h,00ch,080h,025h,081h,016h,0c0h,00ch,080h,01fh,081h,013h	; 7684  .?.....%........
	defb 0c0h,00ch,081h,016h,0c0h,00ch,080h,025h,081h,013h,0c0h,00ch,080h,025h,081h,017h	; 7694  .......%.....%..
	defb 0c0h,00ch,080h,026h,081h,013h,0c0h,00ch,080h,026h,081h,017h,0c0h,00ch,080h,026h	; 76a4  ...&.....&.....&
	defb 081h,013h,0c0h,00ch,080h,03fh,081h,03fh,0c0h,030h,080h,03fh,081h,03fh,082h,03fh	; 76b4  .....?.?.0.?.?.?
	defb 0c0h,0c0h,0feh	; 76c4

; ----------------------------------------------------------------------
; DATOS musica_4: La de Rally-X
;   0x76c7..0x77a7  (224 bytes)
DATA_musica_4:
	defb 0f6h,000h,000h,0f3h,000h,00fh,0f2h,000h,00ch,0f1h,0c8h,000h,080h,01fh,0f6h,001h	; 76c7  ................
	defb 001h,0f3h,001h,00eh,0f2h,001h,00ch,081h,01fh,0f6h,002h,002h,0f3h,002h,00eh,0f2h	; 76d7  ................
	defb 002h,00eh,0f4h,002h,0f4h,082h,015h,0c0h,024h,080h,021h,0c0h,00ch,080h,024h,082h	; 76e7  ........$.!...$.
	defb 021h,0c0h,024h,080h,028h,081h,01ch,0c0h,00ch,082h,015h,0c0h,024h,080h,024h,081h	; 76f7  !.$.(.......$.$.
	defb 018h,0c0h,00ch,080h,021h,082h,021h,0c0h,030h,080h,01fh,081h,01fh,082h,015h,0c0h	; 7707  ....!.!.0.......
	defb 024h,080h,021h,0c0h,00ch,080h,024h,082h,021h,0c0h,024h,080h,027h,081h,01bh,0c0h	; 7717  $.!...$.!.$.'...
	defb 00ch,082h,015h,0c0h,024h,080h,024h,081h,018h,0c0h,00ch,080h,021h,082h,021h,0c0h	; 7727  ....$.$.....!.!.
	defb 030h,080h,01fh,081h,01fh,082h,015h,0c0h,024h,080h,021h,0c0h,00ch,080h,024h,082h	; 7737  0.......$.!...$.
	defb 021h,0c0h,024h,080h,028h,081h,01ch,0c0h,00ch,082h,015h,0c0h,024h,080h,024h,081h	; 7747  !.$.(.......$.$.
	defb 018h,0c0h,00ch,080h,028h,082h,021h,0c0h,024h,080h,029h,081h,01fh,0c0h,00ch,080h	; 7757  ....(.!.$.).....
	defb 02bh,081h,01bh,082h,011h,0c0h,024h,080h,029h,081h,018h,082h,01dh,0c0h,00ch,080h	; 7767  +.....$.).......
	defb 027h,081h,00fh,082h,013h,0c0h,024h,080h,024h,081h,01fh,082h,01fh,0c0h,00ch,080h	; 7777  '.....$.$.......
	defb 029h,081h,017h,082h,00ch,0c0h,024h,080h,024h,081h,00ch,082h,018h,0c0h,030h,080h	; 7787  ).....$.$.....0.
	defb 03fh,081h,03fh,082h,03fh,0c0h,00ch,080h,03fh,081h,03fh,082h,03fh,0c0h,0c0h,0feh	; 7797  ?.?.?...?.?.?...

; ----------------------------------------------------------------------
; DATOS musica_5: La de SHM; sin la N, la de la portada
;   0x77a7..0x783e  (151 bytes)
DATA_musica_5:
	defb 0f6h,000h,000h,0f3h,000h,00fh,0f2h,000h,00ch,0f1h,04bh,000h,080h,029h,0f6h,001h	; 77a7  ..........K..)..
	defb 001h,0f3h,001h,00eh,0f2h,001h,00ch,081h,03fh,0f6h,002h,002h,0f3h,002h,00fh,0f2h	; 77b7  ........?.......
	defb 002h,00fh,082h,00eh,0c0h,00ch,081h,015h,082h,011h,0c0h,006h,080h,028h,0c0h,006h	; 77c7  .............(..
	defb 080h,029h,0c0h,00ch,081h,03fh,082h,00eh,0c0h,006h,080h,028h,0c0h,006h,080h,026h	; 77d7  .)...?.....(...&
	defb 081h,015h,082h,011h,0c0h,018h,080h,028h,081h,03fh,082h,00ch,0c0h,012h,080h,026h	; 77e7  .......(.?.....&
	defb 0c0h,006h,080h,024h,081h,013h,082h,010h,0c0h,018h,080h,026h,081h,03fh,082h,00ah	; 77f7  ...$.......&.?..
	defb 0c0h,00ch,081h,011h,082h,00eh,0c0h,006h,080h,025h,0c0h,006h,080h,026h,0c0h,00ch	; 7807  .........%...&..
	defb 081h,03fh,082h,00ah,0c0h,006h,080h,024h,0c0h,006h,080h,022h,081h,011h,082h,00eh	; 7817  .?.....$..."....
	defb 0c0h,018h,080h,024h,081h,03fh,082h,009h,0c0h,012h,080h,022h,0c0h,006h,080h,021h	; 7827  ...$.?....."...!
	defb 081h,010h,082h,00dh,0c0h,018h,0feh	; 7837

; ----------------------------------------------------------------------
; DATOS musica_6: La del menu sin la N
;   0x783e..0x7920  (226 bytes)
DATA_musica_6:
	defb 0f6h,000h,000h,0f3h,000h,00fh,0f2h,000h,00ah,0f1h,096h,000h,080h,03fh,0f6h,001h	; 783e  .............?..
	defb 001h,0f3h,001h,00dh,0f2h,001h,003h,081h,03fh,0f6h,002h,002h,0f3h,002h,00fh,0f2h	; 784e  ........?.......
	defb 002h,00ah,0f4h,002h,0f4h,082h,00bh,0c0h,018h,082h,017h,0c0h,018h,082h,00bh,0c0h	; 785e  ................
	defb 018h,082h,017h,0c0h,018h,082h,00eh,0c0h,018h,082h,01ah,0c0h,018h,082h,00eh,0c0h	; 786e  ................
	defb 018h,082h,01ah,0c0h,018h,082h,010h,0c0h,018h,082h,01ch,0c0h,018h,082h,010h,0c0h	; 787e  ................
	defb 018h,082h,01ch,0c0h,018h,082h,00dh,0c0h,018h,082h,019h,0c0h,018h,082h,00dh,0c0h	; 788e  ................
	defb 018h,080h,01eh,082h,019h,0c0h,018h,080h,023h,081h,023h,082h,00bh,0c0h,018h,081h	; 789e  ........#.#.....
	defb 023h,082h,017h,0c0h,018h,081h,023h,082h,00bh,0c0h,018h,080h,021h,081h,023h,082h	; 78ae  #.....#.....!.#.
	defb 017h,0c0h,00ch,081h,023h,0c0h,00ch,082h,00eh,0c0h,00ch,081h,023h,0c0h,00ch,081h	; 78be  ....#.......#...
	defb 023h,082h,01ah,0c0h,018h,081h,023h,082h,00eh,0c0h,018h,081h,023h,082h,01ah,0c0h	; 78ce  #.....#.....#...
	defb 018h,081h,023h,082h,010h,0c0h,018h,080h,026h,081h,023h,082h,01ch,0c0h,018h,081h	; 78de  ..#.....&.#.....
	defb 023h,082h,010h,0c0h,018h,081h,023h,082h,01ch,0c0h,00ch,081h,023h,0c0h,00ch,080h	; 78ee  #.....#.....#...
	defb 026h,082h,00dh,0c0h,00ch,081h,023h,0c0h,00ch,080h,03fh,081h,023h,082h,019h,0c0h	; 78fe  &.....#...?.#...
	defb 018h,080h,025h,081h,023h,082h,00dh,0c0h,018h,080h,03fh,081h,023h,082h,019h,0c0h	; 790e  ..%.#.....?.#...
	defb 018h,0feh	; 791e

; ----------------------------------------------------------------------
; DATOS variables: Las variables del menu y, desde 0x7932, las dos filas que
;   suben
;   0x7920..0x7c32  (786 bytes)

; ----------------------------------------------------------------------
; ===== VARIABLES Y RESTOS =====
; ----------------------------------------------------------------------
DATA_variables:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7920  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7930  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7940  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7950  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7960  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7970  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7980  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7990  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 79a0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 79b0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 79c0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 79d0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 79e0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 79f0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7a00  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7a10  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7a20  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7a30  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7a40  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7a50  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7a60  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7a70  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7a80  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7a90  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7aa0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7ab0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7ac0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7ad0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7ae0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7af0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7b00  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7b10  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7b20  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7b30  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7b40  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7b50  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7b60  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7b70  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7b80  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7b90  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7ba0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7bb0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7bc0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7bd0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7be0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7bf0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7c00  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7c10  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7c20  ................
	defb 000h,000h	; 7c30

; ----------------------------------------------------------------------
; DATOS variables_sonido: Las del sonido: punteros y cuentas, y una tabla de
;   10 voces por variable (7 de la musica y 3 del efecto)
;   0x7c32..0x7da1  (367 bytes)
DATA_variables_sonido:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7c32  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7c42  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7c52  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7c62  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7c72  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7c82  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7c92  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7ca2  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7cb2  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7cc2  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7cd2  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7ce2  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7cf2  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7d02  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7d12  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7d22  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7d32  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7d42  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7d52  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7d62  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7d72  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7d82  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7d92  ...............

; ----------------------------------------------------------------------
; DATOS hueco: Ceros. La pila acaba en 0x8C31
;   0x7da1..0x8c32  (3729 bytes)
DATA_hueco:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7da1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7db1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7dc1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7dd1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7de1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7df1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7e01  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7e11  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7e21  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7e31  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7e41  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7e51  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7e61  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7e71  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7e81  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7e91  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7ea1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7eb1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7ec1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7ed1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7ee1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7ef1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7f01  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7f11  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7f21  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7f31  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7f41  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7f51  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7f61  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7f71  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7f81  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7f91  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7fa1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7fb1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7fc1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7fd1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7fe1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 7ff1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8001  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8011  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8021  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8031  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8041  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8051  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8061  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8071  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8081  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8091  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 80a1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 80b1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 80c1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 80d1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 80e1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 80f1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8101  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8111  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8121  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8131  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8141  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8151  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8161  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8171  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8181  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8191  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 81a1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 81b1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 81c1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 81d1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 81e1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 81f1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8201  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8211  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8221  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8231  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8241  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8251  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8261  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8271  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8281  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8291  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 82a1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 82b1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 82c1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 82d1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 82e1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 82f1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8301  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8311  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8321  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8331  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8341  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8351  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8361  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8371  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8381  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8391  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 83a1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 83b1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 83c1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 83d1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 83e1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 83f1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8401  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8411  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8421  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8431  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8441  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8451  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8461  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8471  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8481  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8491  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 84a1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 84b1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 84c1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 84d1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 84e1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 84f1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8501  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8511  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8521  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8531  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8541  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8551  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8561  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8571  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8581  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8591  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 85a1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 85b1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 85c1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 85d1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 85e1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 85f1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8601  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8611  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8621  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8631  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8641  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8651  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8661  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8671  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8681  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8691  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 86a1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 86b1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 86c1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 86d1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 86e1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 86f1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8701  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8711  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8721  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8731  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8741  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8751  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8761  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8771  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8781  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8791  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 87a1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 87b1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 87c1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 87d1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 87e1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 87f1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8801  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8811  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8821  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8831  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8841  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8851  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8861  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8871  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8881  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8891  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 88a1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 88b1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 88c1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 88d1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 88e1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 88f1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8901  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8911  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8921  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8931  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8941  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8951  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8961  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8971  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8981  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8991  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 89a1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 89b1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 89c1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 89d1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 89e1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 89f1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8a01  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8a11  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8a21  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8a31  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8a41  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8a51  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8a61  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8a71  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8a81  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8a91  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8aa1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8ab1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8ac1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8ad1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8ae1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8af1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8b01  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8b11  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8b21  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8b31  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8b41  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8b51  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8b61  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8b71  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8b81  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8b91  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8ba1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8bb1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8bc1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8bd1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8be1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8bf1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8c01  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8c11  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8c21  ................
	defb 000h	; 8c31

; ----------------------------------------------------------------------
; DATOS resto_format: 5.070 bytes del FORMAT 4.10 de MS-DOS de un NEC PC-98:
;   codigos de pantalla, "A:\IO.SYS", "A:\MSDOS.SYS", "A:\COMMAND.COM" y sus
;   mensajes en japones (Shift-JIS). Se cargan con el menu y nadie los usa
;   0x8c32..0xa000  (5070 bytes)
DATA_resto_format:
	defb 010h,05dh,05bh,02fh,048h,05dh,05bh,02fh,036h,05dh,05bh,02fh,050h,05dh,05bh,02fh	; 8c32  .][/H][/6][/P][/
	defb 04dh,05dh,05dh,07ch,02fh,03fh,000h,00ah,000h,01bh,045h,01bh,04dh,01bh,04dh,01bh	; 8c42  M]]|/?....E.M.M.
	defb 05bh,04bh,030h,020h,020h,031h,030h,020h,020h,032h,030h,020h,020h,033h,030h,020h	; 8c52  [K0  10  20  30
	defb 020h,034h,030h,020h,020h,035h,030h,020h,020h,036h,030h,020h,020h,037h,030h,020h	; 8c62   40  50  60  70
	defb 020h,038h,030h,020h,020h,039h,030h,020h,020h,031h,030h,030h,00ah,000h,01bh,045h	; 8c72   80  90  100...E
	defb 01bh,04dh,01bh,05bh,04bh,086h,05fh,086h,043h,086h,043h,086h,043h,086h,080h,086h	; 8c82  .M.[K._.C.C.C...
	defb 043h,086h,043h,086h,043h,086h,080h,086h,043h,086h,043h,086h,043h,086h,080h,086h	; 8c92  C.C.C...C.C.C...
	defb 043h,086h,043h,086h,043h,086h,080h,086h,043h,086h,043h,086h,043h,086h,080h,086h	; 8ca2  C.C.C...C.C.C...
	defb 043h,086h,043h,086h,043h,086h,080h,086h,043h,086h,043h,086h,043h,086h,080h,086h	; 8cb2  C.C.C...C.C.C...
	defb 043h,086h,043h,086h,043h,086h,080h,086h,043h,086h,043h,086h,043h,086h,080h,086h	; 8cc2  C.C.C...C.C.C...
	defb 043h,086h,043h,086h,043h,086h,067h,020h,028h,025h,025h,029h,000h,01bh,05bh,037h	; 8cd2  C.C.C.g (%%)..[7
	defb 06dh,020h,01bh,05bh,030h,06dh,000h,01bh,05bh,034h,043h,000h,01bh,05bh,037h,06dh	; 8ce2  m .[0m..[4C..[7m
	defb 020h,020h,020h,020h,01bh,05bh,030h,06dh,000h,000h,000h,000h,000h,000h,00ch,003h	; 8cf2      .[0m........
	defb 000h,002h,000h,040h,0dah,000h,000h,000h,000h,000h,000h,000h,000h,000h,045h,03ah	; 8d02  ...@..........E:
	defb 05ch,000h,02fh,000h,041h,045h,045h,000h,000h,004h,000h,000h,000h,000h,000h,000h	; 8d12  \./.AEE.........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8d22  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8d32  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8d42  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8d52  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8d62  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8d72  ................
	defb 041h,03ah,05ch,049h,04fh,02eh,053h,059h,053h,000h,000h,000h,000h,000h,000h,000h	; 8d82  A:\IO.SYS.......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,041h,03ah,05ch,04dh	; 8d92  ............A:\M
	defb 053h,044h,04fh,053h,02eh,053h,059h,053h,000h,000h,000h,000h,000h,000h,000h,000h	; 8da2  SDOS.SYS........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,041h,03ah,05ch,043h,04fh	; 8db2  ...........A:\CO
	defb 04dh,04dh,041h,04eh,044h,02eh,043h,04fh,04dh,000h,0ffh,000h,000h,000h,000h,000h	; 8dc2  MMAND.COM.......
	defb 008h,005h,0c4h,0dah,0d0h,003h,03ch,000h,020h,043h,030h,020h,000h,008h,000h,000h	; 8dd2  ......<. C0 ....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8de2  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0ffh,000h,000h,000h,000h,000h,0ffh,005h	; 8df2  ................
	defb 03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,000h,000h,000h,000h,000h	; 8e02  ???????????.....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8e12  ................
	defb 000h,000h,000h,000h,000h,000h,041h,041h,041h,046h,046h,046h,046h,046h,046h,04fh	; 8e22  ......AAAFFFFFFO
	defb 052h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8e32  R...............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,041h,03ah,043h,04fh,04eh	; 8e42  ...........A:CON
	defb 000h,000h,041h,03ah,05ch,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8e52  ..A:\...........
	defb 000h,000h,000h,000h,000h,000h,006h,000h,006h,000h,000h,000h,000h,002h,000h,000h	; 8e62  ................
	defb 002h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,008h,005h,005h	; 8e72  ................
	defb 005h,005h,005h,050h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8e82  ...P............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8e92  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8ea2  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8eb2  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8ec2  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8ed2  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8ee2  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8ef2  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8f02  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8f12  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8f22  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8f32  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8f42  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8f52  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8f62  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8f72  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8f82  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8f92  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8fa2  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8fb2  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8fc2  ................
	defb 000h,000h,000h,000h,000h,000h,079h,06eh,00dh,00ah,082h,0b1h,082h,0cch,083h,056h	; 8fd2  ......yn.......V
	defb 083h,058h,083h,065h,083h,080h,082h,0c5h,082h,0cdh,08eh,067h,097h,070h,082h,0c5h	; 8fe2  .X.e.......g.p..
	defb 082h,0abh,082h,0dch,082h,0b9h,082h,0f1h,00dh,00ah,024h,00dh,00ah,083h,056h,083h	; 8ff2  ..........$...V.
	defb 058h,083h,065h,083h,080h,083h,074h,083h,040h,083h,043h,083h,08bh,082h,0aah,08ch	; 9002  X.e...t.@.C.....
	defb 0a9h,082h,0c2h,082h,0a9h,082h,0e8h,082h,0dch,082h,0b9h,082h,0f1h,00dh,00ah,000h	; 9012  ................
	defb 05dh,009h,00dh,00ah,083h,049h,081h,05bh,083h,076h,083h,093h,082h,0b3h,082h,0eah	; 9022  ]....I.[.v......
	defb 082h,0c4h,082h,0a2h,082h,0e9h,083h,074h,083h,040h,083h,043h,083h,08bh,082h,0aah	; 9032  .......t.@.C....
	defb 091h,0bdh,082h,0b7h,082h,0ach,082h,0dch,082h,0b7h,00dh,00ah,000h,084h,009h,00dh	; 9042  ................
	defb 00ah,046h,06fh,072h,06dh,061h,074h,020h,056h,065h,072h,073h,069h,06fh,06eh,020h	; 9052  .Format Version
	defb 034h,02eh,031h,030h,020h,00dh,00ah,000h,0b1h,009h,00dh,00ah,083h,06ch,083h,062h	; 9062  4.10 ........l.b
	defb 083h,067h,083h,08fh,081h,05bh,083h,04eh,083h,068h,083h,089h,083h,043h,083h,075h	; 9072  .g...[.N.h...C.u
	defb 082h,0cdh,083h,074h,083h,048h,081h,05bh,083h,07dh,083h,062h,083h,067h,082h,0c5h	; 9082  ...t.H.[.}.b.g..
	defb 082h,0abh,082h,0dch,082h,0b9h,082h,0f1h,00dh,00ah,000h,0cch,009h,090h,056h,082h	; 9092  ..............V.
	defb 0b5h,082h,0a2h,083h,066h,083h,042h,083h,058h,083h,04eh,082h,0f0h,083h,068h,083h	; 90a2  ....f.B.X.N...h.
	defb 089h,083h,043h,083h,075h,025h,073h,000h,0ffh,009h,01eh,00ah,078h,03ah,020h,082h	; 90b2  ..C.u%s.....x: .
	defb 0c9h,091h,07dh,093h,0fch,082h,0b5h,02ch,00dh,00ah,082h,0c7h,082h,0eah,082h,0a9h	; 90c2  ..}....,........
	defb 083h,04ch,081h,05bh,082h,0f0h,089h,09fh,082h,0b5h,082h,0c4h,082h,0adh,082h,0beh	; 90d2  .L.[............
	defb 082h,0b3h,082h,0a2h,000h,08ch,078h,08dh,090h,081h,049h,020h,08ch,0c5h,092h,0e8h	; 90e2  ......x...I ....
	defb 083h,066h,083h,042h,083h,058h,083h,04eh,00dh,00ah,083h,068h,083h,089h,083h,043h	; 90f2  .f.B.X.N...h...C
	defb 083h,075h,020h,025h,063h,020h,093h,0e0h,082h,0cch,091h,053h,083h,066h,081h,05bh	; 9102  .u %c .....S.f.[
	defb 083h,05eh,082h,0aah,08eh,0b8h,082h,0edh,082h,0eah,082h,0dch,082h,0b7h,00dh,00ah	; 9112  .^..............
	defb 082h,0e6h,082h,0ebh,082h,0b5h,082h,0a2h,082h,0c5h,082h,0b7h,082h,0a9h,020h,03ch	; 9122  .............. <
	defb 059h,02fh,04eh,03eh,03fh,020h,000h,047h,00ah,09dh,00ah,045h,01bh,05bh,032h,031h	; 9132  Y/N>? .G...E.[21
	defb 03bh,031h,048h,01bh,05bh,030h,04ah,01bh,05bh,032h,031h,03bh,031h,048h,083h,056h	; 9142  .1H.[0J.[21.1H.V
	defb 083h,058h,083h,065h,083h,080h,082h,0f0h,093h,05dh,091h,097h,082h,0b5h,082h,0dch	; 9152  .X.e.....]......
	defb 082h,0b5h,082h,0bdh,00dh,00ah,082h,0c7h,082h,0eah,082h,0a9h,083h,04ch,081h,05bh	; 9162  .............L.[
	defb 082h,0f0h,089h,09fh,082h,0b5h,082h,0c4h,082h,0adh,082h,0beh,082h,0b3h,082h,0a2h	; 9172  ................
	defb 000h,00dh,00ah,083h,056h,083h,058h,083h,065h,083h,080h,082h,0f0h,093h,05dh,091h	; 9182  ....V.X.e.....].
	defb 097h,082h,0b5h,082h,0dch,082h,0b5h,082h,0bdh,000h,09eh,00ah,0e3h,00ah,095h,0cah	; 9192  ................
	defb 082h,0cch,083h,066h,083h,042h,083h,058h,083h,04eh,082h,0f0h,083h,074h,083h,048h	; 91a2  ...f.B.X.N...t.H
	defb 081h,05bh,083h,07dh,083h,062h,083h,067h,082h,0b5h,082h,0dch,082h,0b7h,082h,0a9h	; 91b2  .[.}.b.g........
	defb 020h,03ch,059h,02fh,04eh,03eh,03fh,020h,000h,000h,00bh,00dh,00ah,000h,02dh,00bh	; 91c2   <Y/N>? ......-.
	defb 01bh,05bh,032h,031h,03bh,031h,048h,01bh,05bh,030h,04ah,01bh,05bh,032h,031h,03bh	; 91d2  .[21.1H.[0J.[21.
	defb 031h,048h,083h,07bh,083h,08ah,083h,085h,081h,05bh,083h,080h,083h,089h,083h,078h	; 91e2  1H.{.....[.....x
	defb 083h,08bh,082h,0c9h,08eh,067h,082h,0a6h,082h,0c8h,082h,0a2h,095h,0b6h,08eh,09ah	; 91f2  .....g..........
	defb 082h,0aah,082h,0a0h,082h,0e8h,082h,0dch,082h,0b7h,00dh,00ah,082h,0c7h,082h,0eah	; 9202  ................
	defb 082h,0a9h,083h,04ch,081h,05bh,082h,0f0h,089h,09fh,082h,0b5h,082h,0c4h,082h,0adh	; 9212  ...L.[..........
	defb 082h,0beh,082h,0b3h,082h,0a2h,000h,00dh,00ah,083h,07bh,083h,08ah,083h,085h,081h	; 9222  ..........{.....
	defb 05bh,083h,080h,083h,089h,083h,078h,083h,08bh,082h,0c9h,08eh,067h,082h,0a6h,082h	; 9232  [.....x.....g...
	defb 0c8h,082h,0a2h,095h,0b6h,08eh,09ah,082h,0aah,082h,0a0h,082h,0e8h,082h,0dch,082h	; 9242  ................
	defb 0b7h,000h,032h,00bh,089h,00bh,00dh,00ah,083h,068h,083h,089h,083h,043h,083h,075h	; 9252  ..2......h...C.u
	defb 082h,0cch,08eh,077h,092h,0e8h,082h,0aah,088h,0e1h,082h,0a2h,082h,0dch,082h,0b7h	; 9262  ...w............
	defb 00dh,00ah,000h,0b8h,00bh,00dh,00ah,00dh,00ah,083h,070h,083h,089h,083h,081h,081h	; 9272  ..........p.....
	defb 05bh,083h,05eh,08eh,077h,092h,0e8h,082h,0c9h,08ch,0ebh,082h,0e8h,082h,0aah,082h	; 9282  [.^.w...........
	defb 0a0h,082h,0e8h,082h,0dch,082h,0b7h,00dh,00ah,000h,01bh,05bh,032h,031h,03bh,031h	; 9292  ...........[21.1
	defb 048h,01bh,05bh,030h,04ah,01bh,05bh,032h,031h,03bh,031h,048h,083h,070h,083h,089h	; 92a2  H.[0J.[21.1H.p..
	defb 083h,081h,081h,05bh,083h,05eh,08eh,077h,092h,0e8h,082h,0c9h,08ch,0ebh,082h,0e8h	; 92b2  ...[.^.w........
	defb 082h,0aah,082h,0a0h,082h,0e8h,082h,0dch,082h,0b7h,00dh,00ah,082h,0c7h,082h,0eah	; 92c2  ................
	defb 082h,0a9h,083h,04ch,081h,05bh,082h,0f0h,089h,09fh,082h,0b5h,082h,0c4h,082h,0adh	; 92d2  ...L.[..........
	defb 082h,0beh,082h,0b3h,082h,0a2h,000h,0fch,00bh,0d7h,00bh,00dh,00ah,083h,066h,083h	; 92e2  ..............f.
	defb 042h,083h,058h,083h,04eh,082h,0f0h,083h,068h,083h,089h,083h,043h,083h,075h,020h	; 92f2  B.X.N...h...C.u
	defb 025h,073h,000h,04dh,00ch,01eh,00ah,00dh,00ah,044h,04fh,053h,083h,066h,083h,042h	; 9302  %s.M.....DOS.f.B
	defb 083h,058h,083h,04eh,082h,0f0h,083h,068h,083h,089h,083h,043h,083h,075h,020h,025h	; 9312  .X.N...h...C.u %
	defb 073h,000h,069h,00ch,01eh,00ah,01bh,05bh,032h,031h,03bh,030h,048h,083h,066h,083h	; 9322  s.i....[21.0H.f.
	defb 042h,083h,058h,083h,04eh,082h,0f0h,083h,068h,083h,089h,083h,043h,083h,075h,020h	; 9332  B.X.N...h...C.u
	defb 020h,020h,020h,025h,073h,000h,088h,00ch,01eh,00ah,01bh,05bh,032h,031h,03bh,030h	; 9342     %s......[21.0
	defb 048h,044h,04fh,053h,083h,066h,083h,042h,083h,058h,083h,04eh,082h,0f0h,083h,068h	; 9352  HDOS.f.B.X.N...h
	defb 083h,089h,083h,043h,083h,075h,020h,025h,073h,000h,0ach,00ch,01eh,00ah,00dh,00ah	; 9362  ...C.u %s.......
	defb 083h,074h,083h,048h,081h,05bh,083h,07dh,083h,062h,083h,067h,082h,0c5h,082h,0abh	; 9372  .t.H.[.}.b.g....
	defb 082h,0dch,082h,0b9h,082h,0f1h,00dh,00ah,000h,0d0h,00ch,00dh,00ah,082h,0b1h,082h	; 9382  ................
	defb 0cch,083h,066h,083h,042h,083h,058h,083h,04eh,082h,0cdh,083h,056h,083h,058h,083h	; 9392  ..f.B.X.N...V.X.
	defb 065h,083h,080h,083h,066h,083h,042h,083h,058h,083h,04eh,082h,0c6h,082h,0b5h,082h	; 93a2  e...f.B.X.N.....
	defb 0c4h,082h,0cdh,08eh,067h,082h,0a6h,082h,0dch,082h,0b9h,082h,0f1h,00dh,00ah,000h	; 93b2  ....g...........
	defb 0edh,00ch,01bh,05bh,030h,04bh,083h,067h,083h,089h,083h,062h,083h,04eh,020h,030h	; 93c2  ...[0K.g...b.N 0
	defb 020h,082h,0aah,095h,073h,097h,0c7h,082h,0c5h,082h,0b7h,020h,082h,0b1h,082h,0cch	; 93d2   ...s...... ....
	defb 083h,066h,083h,042h,083h,058h,083h,04eh,082h,0cdh,08eh,067h,082h,0a6h,082h,0dch	; 93e2  .f.B.X.N...g....
	defb 082h,0b9h,082h,0f1h,00dh,00ah,000h,024h,00dh,00dh,00ah,083h,056h,083h,058h,083h	; 93f2  .......$....V.X.
	defb 065h,083h,080h,082h,0f0h,093h,05dh,091h,097h,082h,0b7h,082h,0e9h,082h,0bdh,082h	; 9402  e.....].........
	defb 0dfh,082h,0cch,083h,081h,083h,082h,083h,08ah,082h,0aah,091h,0abh,082h,0e8h,082h	; 9412  ................
	defb 0dch,082h,0b9h,082h,0f1h,00dh,00ah,000h,05bh,00dh,025h,06ch,031h,030h,064h,020h	; 9422  ........[.%l10d
	defb 083h,06fh,083h,043h,083h,067h,081h,040h,091h,053h,083h,066h,083h,042h,083h,058h	; 9432  .o.C.g.@.S.f.B.X
	defb 083h,04eh,097h,065h,097h,0cah,000h,08ch,00dh,000h,024h,00bh,000h,025h,06ch,031h	; 9442  .N.e......$..%l1
	defb 030h,064h,020h,083h,06fh,083h,043h,083h,067h,081h,040h,083h,056h,083h,058h,083h	; 9452  0d .o.C.g.@.V.X.
	defb 065h,083h,080h,097h,0cch,088h,0e6h,000h,0afh,00dh,000h,000h,000h,000h,025h,06ch	; 9462  e.............%l
	defb 031h,030h,064h,020h,083h,06fh,083h,043h,083h,067h,081h,040h,095h,073h,097h,0c7h	; 9472  10d .o.C.g.@.s..
	defb 083h,05ah,083h,04eh,083h,05eh,000h,0d0h,00dh,000h,000h,000h,000h,025h,06ch,031h	; 9482  .Z.N.^.......%l1
	defb 030h,064h,020h,083h,06fh,083h,043h,083h,067h,081h,040h,08eh,067h,097h,070h,089h	; 9492  0d .o.C.g.@.g.p.
	defb 0c2h,094h,05ch,083h,066h,083h,042h,083h,058h,083h,04eh,097h,065h,097h,0cah,00dh	; 94a2  ..\.f.B.X.N.e...
	defb 00ah,000h,0efh,00dh,000h,024h,00bh,000h,041h,053h,053h,049h,047h,04eh,082h,0dch	; 94b2  .....$..ASSIGN..
	defb 082h,0bdh,082h,0cdh,053h,055h,042h,053h,054h,082h,0b3h,082h,0eah,082h,0bdh,083h	; 94c2  ....SUBST.......
	defb 068h,083h,089h,083h,043h,083h,075h,082h,0cdh,083h,074h,083h,048h,081h,05bh,083h	; 94d2  h...C.u...t.H.[.
	defb 07dh,083h,062h,083h,067h,082h,0c5h,082h,0abh,082h,0dch,082h,0b9h,082h,0f1h,00dh	; 94e2  }.b.g...........
	defb 00ah,000h,01ah,00eh,01bh,05bh,032h,031h,03bh,031h,048h,01bh,05bh,030h,04ah,01bh	; 94f2  .....[21.1H.[0J.
	defb 05bh,032h,030h,03bh,031h,048h,00dh,00ah,083h,066h,083h,042h,083h,058h,083h,04eh	; 9502  [20.1H...f.B.X.N
	defb 082h,0cch,083h,07bh,083h,08ah,083h,085h,081h,05bh,083h,080h,083h,089h,083h,078h	; 9512  ...{.....[.....x
	defb 083h,08bh,082h,0f0h,093h,0fch,097h,0cdh,082h,0b5h,082h,0c4h,082h,0adh,082h,0beh	; 9522  ................
	defb 082h,0b3h,082h,0a2h,00dh,00ah,08ah,0bfh,08eh,09ah,081h,07ch,082h,054h,095h,0b6h	; 9532  ...........|.T..
	defb 08eh,09ah,081h,043h,089h,070h,090h,094h,08eh,09ah,081h,07ch,082h,050h,082h,050h	; 9542  ...C.p.....|.P.P
	defb 095h,0b6h,08eh,09ah,081h,043h,096h,0b3h,096h,0bch,08fh,0cch,081h,07ch,083h,08ah	; 9552  .....C.......|..
	defb 083h,05eh,081h,05bh,083h,093h,083h,04ch,081h,05bh,020h,020h,00dh,00ah,081h,069h	; 9562  .^.[...L.[  ...i
	defb 082h,064h,082h,072h,082h,062h,083h,04ch,081h,05bh,082h,0f0h,089h,09fh,082h,0b7h	; 9572  .d.r.b.L.[......
	defb 082h,0c6h,08fh,088h,097h,09dh,082h,0f0h,092h,086h,08eh,07eh,082h,0b5h,081h,041h	; 9582  ...........~...A
	defb 091h,04fh,082h,0cch,089h,0e6h,096h,0cah,082h,0c9h,096h,0dfh,082h,0e8h,082h,0dch	; 9592  .O..............
	defb 082h,0b7h,081h,06ah,083h,07bh,083h,08ah,083h,085h,081h,05bh,083h,080h,083h,089h	; 95a2  ...j.{.....[....
	defb 083h,078h,083h,08bh,081h,081h,000h,00dh,00ah,083h,066h,083h,042h,083h,058h,083h	; 95b2  .x........f.B.X.
	defb 04eh,082h,0cch,083h,07bh,083h,08ah,083h,085h,081h,05bh,083h,080h,083h,089h,083h	; 95c2  N...{.....[.....
	defb 078h,083h,08bh,082h,0f0h,093h,0fch,097h,0cdh,082h,0b5h,082h,0c4h,082h,0adh,082h	; 95d2  x...............
	defb 0beh,082h,0b3h,082h,0a2h,00dh,00ah,08ah,0bfh,08eh,09ah,081h,07ch,082h,054h,095h	; 95e2  ............|.T.
	defb 0b6h,08eh,09ah,081h,043h,089h,070h,090h,094h,08eh,09ah,081h,07ch,082h,050h,082h	; 95f2  ....C.p.....|.P.
	defb 050h,095h,0b6h,08eh,09ah,081h,043h,096h,0b3h,096h,0bch,08fh,0cch,081h,07ch,083h	; 9602  P.....C.......|.
	defb 08ah,083h,05eh,081h,05bh,083h,093h,083h,04ch,081h,05bh,020h,020h,00dh,00ah,00dh	; 9612  ..^.[...L.[  ...
	defb 00ah,083h,07bh,083h,08ah,083h,085h,081h,05bh,083h,080h,083h,089h,083h,078h,083h	; 9622  ..{.....[.....x.
	defb 08bh,081h,081h,000h,056h,00eh,019h,00fh,01bh,05bh,032h,034h,03bh,031h,048h,083h	; 9632  ....V....[24.1H.
	defb 074h,083h,08dh,083h,062h,083h,073h,081h,05bh,083h,066h,083h,042h,083h,058h,083h	; 9642  t...b.s.[.f.B.X.
	defb 04eh,000h,01bh,05bh,032h,034h,03bh,032h,031h,048h,081h,040h,08ch,0c5h,081h,040h	; 9652  N..[24.21H.@...@
	defb 092h,0e8h,081h,040h,083h,066h,083h,042h,083h,058h,083h,04eh,000h,083h,074h,083h	; 9662  ...@.f.B.X.N..t.
	defb 08dh,083h,062h,083h,073h,081h,05bh,083h,066h,083h,042h,083h,058h,083h,04eh,000h	; 9672  ..b.s.[.f.B.X.N.
	defb 081h,040h,08ch,0c5h,081h,040h,092h,0e8h,081h,040h,083h,066h,083h,042h,083h,058h	; 9682  .@...@...@.f.B.X
	defb 083h,04eh,000h,025h,073h,000h,01bh,05bh,035h,03bh,033h,031h,048h,000h,025h,073h	; 9692  .N.%s..[5.31H.%s
	defb 000h,01bh,05bh,032h,031h,03bh,031h,048h,01bh,05bh,030h,04ah,000h,025h,073h,000h	; 96a2  ..[21.1H.[0J.%s.
	defb 025h,073h,000h,01bh,05bh,03eh,031h,06ch,01bh,05bh,032h,04ah,000h,01bh,05bh,03eh	; 96b2  %s..[>1l.[2J..[>
	defb 031h,068h,01bh,05bh,03eh,033h,06ch,000h,01bh,05bh,035h,03bh,031h,031h,048h,091h	; 96c2  1h.[>3l..[5.11H.
	defb 095h,081h,040h,092h,075h,081h,040h,096h,0bch,00ah,000h,000h,09ah,00fh,0b4h,00fh	; 96d2  ..@.u.@.........
	defb 01bh,05bh,032h,031h,03bh,031h,048h,083h,074h,083h,048h,081h,05bh,083h,07dh,083h	; 96e2  .[21.1H.t.H.[.}.
	defb 062h,083h,067h,082h,0b7h,082h,0e9h,091h,095h,092h,075h,096h,0bch,082h,0f0h,08eh	; 96f2  b.g.......u.....
	defb 077h,092h,0e8h,082h,0b5h,082h,0c4h,082h,0adh,082h,0beh,082h,0b3h,082h,0a2h,00ah	; 9702  w...............
	defb 081h,069h,082h,064h,082h,072h,082h,062h,083h,04ch,081h,05bh,082h,0f0h,089h,09fh	; 9712  .i.d.r.b.L.[....
	defb 082h,0b7h,082h,0c6h,08fh,088h,097h,09dh,082h,0f0h,092h,086h,08eh,07eh,082h,0b7h	; 9722  .............~..
	defb 082h,0e9h,082h,0b1h,082h,0c6h,082h,0aah,082h,0c5h,082h,0abh,082h,0dch,082h,0b7h	; 9732  ................
	defb 081h,06ah,000h,000h,01bh,05bh,032h,034h,03bh,031h,048h,083h,074h,083h,08dh,083h	; 9742  .j...[24.1H.t...
	defb 062h,083h,073h,081h,05bh,083h,066h,083h,042h,083h,058h,083h,04eh,081h,040h,081h	; 9752  b.s.[.f.B.X.N.@.
	defb 040h,08ch,0c5h,081h,040h,092h,0e8h,081h,040h,083h,066h,083h,042h,083h,058h,083h	; 9762  @...@...@.f.B.X.
	defb 04eh,000h,0cfh,00fh,0e2h,00fh,01bh,05bh,032h,034h,03bh,031h,048h,082h,0cdh,081h	; 9772  N......[24.1H...
	defb 040h,082h,0a2h,000h,01bh,05bh,032h,034h,03bh,039h,048h,082h,0a2h,082h,0a2h,082h	; 9782  @....[24.9H.....
	defb 0a6h,000h,01bh,05bh,032h,031h,03bh,031h,048h,01bh,05bh,030h,04ah,000h,025h,073h	; 9792  ...[21.1H.[0J.%s
	defb 000h,000h,01bh,05bh,032h,031h,03bh,031h,048h,08fh,088h,097h,09dh,082h,0f0h,092h	; 97a2  ...[21.1H.......
	defb 086h,08eh,07eh,082h,0b5h,082h,0dch,082h,0b7h,082h,0a9h,081h,040h,081h,069h,082h	; 97b2  ..~.........@.i.
	defb 0cdh,082h,0a2h,081h,046h,092h,086h,08eh,07eh,082h,0b7h,082h,0e9h,081h,040h,082h	; 97c2  ....F...~.....@.
	defb 0a2h,082h,0a2h,082h,0a6h,081h,046h,091h,0b1h,08dh,073h,082h,0b7h,082h,0e9h,081h	; 97d2  ......F...s.....
	defb 06ah,00ah,000h,000h,0d8h,010h,0e6h,010h,01bh,05bh,035h,03bh,031h,031h,048h,091h	; 97e2  j........[5.11H.
	defb 095h,092h,075h,094h,0d4h,08dh,086h,000h,01bh,05bh,037h,03bh,031h,031h,048h,083h	; 97f2  ..u......[7.11H.
	defb 056h,083h,058h,083h,065h,083h,080h,000h,01bh,05bh,039h,03bh,031h,031h,048h,083h	; 9802  V.X.e....[9.11H.
	defb 07bh,083h,08ah,083h,085h,081h,05bh,083h,080h,083h,089h,083h,078h,083h,08bh,000h	; 9812  {.....[.....x...
	defb 01bh,05bh,031h,031h,03bh,031h,031h,048h,094h,07dh,091h,0cch,08eh,0edh,095h,0cah	; 9822  .[11.11H.}......
	defb 000h,01bh,05bh,031h,033h,03bh,031h,031h,048h,08eh,0c0h,081h,040h,08dh,073h,000h	; 9832  ..[13.11H...@.s.
	defb 01bh,05bh,031h,035h,03bh,031h,031h,048h,08fh,049h,081h,040h,097h,0b9h,000h,093h	; 9842  .[15.11H.I.@....
	defb 05dh,091h,097h,082h,0b7h,082h,0e9h,081h,040h,000h,093h,05dh,091h,097h,082h,0b5h	; 9852  ].......@..]....
	defb 082h,0c8h,082h,0a2h,000h,031h,04dh,042h,020h,020h,020h,046h,044h,020h,020h,020h	; 9862  .....1MB   FD
	defb 020h,020h,020h,000h,036h,034h,030h,04bh,042h,020h,046h,044h,028h,038h,0beh,0b8h	; 9872     .640KB FD(8..
	defb 0c0h,029h,000h,036h,034h,030h,04bh,042h,020h,046h,044h,028h,039h,0beh,0b8h,0c0h	; 9882  .).640KB FD(9...
	defb 029h,000h,041h,03ah,000h,042h,03ah,000h,043h,03ah,000h,044h,03ah,000h,045h,03ah	; 9892  ).A:.B:.C:.D:.E:
	defb 000h,046h,03ah,000h,047h,03ah,000h,048h,03ah,000h,049h,03ah,000h,04ah,03ah,000h	; 98a2  .F:.G:.H:.I:.J:.
	defb 04bh,03ah,000h,04ch,03ah,000h,04dh,03ah,000h,04eh,03ah,000h,04fh,03ah,000h,050h	; 98b2  K:.L:.M:.N:.O:.P
	defb 03ah,000h,051h,03ah,000h,052h,03ah,000h,053h,03ah,000h,054h,03ah,000h,055h,03ah	; 98c2  :.Q:.R:.S:.T:.U:
	defb 000h,056h,03ah,000h,057h,03ah,000h,058h,03ah,000h,059h,03ah,000h,05ah,03ah,000h	; 98d2  .V:.W:.X:.Y:.Z:.
	defb 025h,073h,000h,025h,073h,000h,025h,073h,000h,025h,073h,000h,025h,073h,000h,025h	; 98e2  %s.%s.%s.%s.%s.%
	defb 073h,000h,025h,073h,000h,01bh,05bh,037h,06dh,025h,073h,01bh,05bh,06dh,000h,01bh	; 98f2  s.%s..[7m%s.[m..
	defb 05bh,035h,03bh,033h,031h,048h,025h,073h,000h,01bh,05bh,037h,03bh,033h,031h,048h	; 9902  [5.31H%s..[7.31H
	defb 025h,073h,000h,01bh,05bh,039h,03bh,033h,031h,048h,01bh,05bh,030h,04bh,000h,01bh	; 9912  %s..[9.31H.[0K..
	defb 05bh,039h,03bh,033h,031h,048h,025h,073h,000h,01bh,05bh,031h,031h,03bh,033h,031h	; 9922  [9.31H%s..[11.31
	defb 048h,025h,073h,000h,01bh,05bh,035h,03bh,031h,031h,048h,091h,095h,092h,075h,094h	; 9932  H%s..[5.11H...u.
	defb 0d4h,08dh,086h,000h,01bh,05bh,037h,03bh,031h,031h,048h,083h,056h,083h,058h,083h	; 9942  .....[7.11H.V.X.
	defb 065h,083h,080h,000h,01bh,05bh,039h,03bh,031h,031h,048h,083h,07bh,083h,08ah,083h	; 9952  e....[9.11H.{...
	defb 085h,081h,05bh,083h,080h,083h,089h,083h,078h,083h,08bh,000h,01bh,05bh,031h,031h	; 9962  ..[.....x....[11
	defb 03bh,031h,031h,048h,094h,07dh,091h,0cch,08eh,0edh,095h,0cah,000h,000h,01bh,05bh	; 9972  .11H.}.........[
	defb 031h,033h,03bh,031h,031h,048h,08eh,0c0h,081h,040h,08dh,073h,000h,000h,01bh,05bh	; 9982  13.11H...@.s...[
	defb 031h,035h,03bh,031h,031h,048h,08fh,049h,081h,040h,097h,0b9h,000h,000h,04ah,011h	; 9992  15.11H.I.@....J.
	defb 05ah,011h,06ah,011h,082h,011h,093h,011h,0a2h,011h,0b1h,011h,0bch,011h,0c7h,011h	; 99a2  Z.j.............
	defb 0d6h,011h,0e5h,011h,0f4h,011h,0f7h,011h,0fah,011h,0fdh,011h,000h,012h,003h,012h	; 99b2  ................
	defb 006h,012h,009h,012h,00ch,012h,00fh,012h,012h,012h,015h,012h,018h,012h,01bh,012h	; 99c2  ................
	defb 01eh,012h,021h,012h,024h,012h,027h,012h,02ah,012h,02dh,012h,030h,012h,033h,012h	; 99d2  ..!.$.'.*.-.0.3.
	defb 036h,012h,039h,012h,03ch,012h,03fh,012h,041h,03ah,000h,042h,03ah,000h,043h,03ah	; 99e2  6.9.<.?.A:.B:.C:
	defb 000h,044h,03ah,000h,045h,03ah,000h,046h,03ah,000h,047h,03ah,000h,048h,03ah,000h	; 99f2  .D:.E:.F:.G:.H:.
	defb 049h,03ah,000h,04ah,03ah,000h,04bh,03ah,000h,04ch,03ah,000h,04dh,03ah,000h,04eh	; 9a02  I:.J:.K:.L:.M:.N
	defb 03ah,000h,04fh,03ah,000h,050h,03ah,000h,051h,03ah,000h,052h,03ah,000h,053h,03ah	; 9a12  :.O:.P:.Q:.R:.S:
	defb 000h,054h,03ah,000h,055h,03ah,000h,056h,03ah,000h,057h,03ah,000h,058h,03ah,000h	; 9a22  .T:.U:.V:.W:.X:.
	defb 059h,03ah,000h,05ah,03ah,000h,01bh,05bh,032h,034h,03bh,031h,048h,000h,01bh,05bh	; 9a32  Y:.Z:..[24.1H..[
	defb 032h,034h,03bh,034h,048h,000h,01bh,05bh,032h,034h,03bh,037h,048h,000h,01bh,05bh	; 9a42  24.4H..[24.7H..[
	defb 032h,034h,03bh,031h,030h,048h,000h,01bh,05bh,032h,034h,03bh,031h,033h,048h,000h	; 9a52  24.10H..[24.13H.
	defb 01bh,05bh,032h,034h,03bh,031h,036h,048h,000h,01bh,05bh,032h,034h,03bh,031h,039h	; 9a62  .[24.16H..[24.19
	defb 048h,000h,01bh,05bh,032h,034h,03bh,032h,032h,048h,000h,01bh,05bh,032h,034h,03bh	; 9a72  H..[24.22H..[24.
	defb 032h,035h,048h,000h,01bh,05bh,032h,034h,03bh,032h,038h,048h,000h,01bh,05bh,032h	; 9a82  25H..[24.28H..[2
	defb 034h,03bh,033h,031h,048h,000h,01bh,05bh,032h,034h,03bh,033h,034h,048h,000h,01bh	; 9a92  4.31H..[24.34H..
	defb 05bh,032h,034h,03bh,033h,037h,048h,000h,01bh,05bh,032h,034h,03bh,034h,030h,048h	; 9aa2  [24.37H..[24.40H
	defb 000h,01bh,05bh,032h,034h,03bh,034h,033h,048h,000h,01bh,05bh,032h,034h,03bh,034h	; 9ab2  ..[24.43H..[24.4
	defb 036h,048h,000h,01bh,05bh,032h,034h,03bh,034h,039h,048h,000h,01bh,05bh,032h,034h	; 9ac2  6H..[24.49H..[24
	defb 03bh,035h,032h,048h,000h,01bh,05bh,032h,034h,03bh,035h,035h,048h,000h,01bh,05bh	; 9ad2  .52H..[24.55H..[
	defb 032h,034h,03bh,035h,038h,048h,000h,01bh,05bh,032h,034h,03bh,036h,031h,048h,000h	; 9ae2  24.58H..[24.61H.
	defb 01bh,05bh,032h,034h,03bh,036h,034h,048h,000h,01bh,05bh,032h,034h,03bh,036h,037h	; 9af2  .[24.64H..[24.67
	defb 048h,000h,01bh,05bh,032h,034h,03bh,037h,030h,048h,000h,01bh,05bh,032h,034h,03bh	; 9b02  H..[24.70H..[24.
	defb 037h,033h,048h,000h,01bh,05bh,032h,034h,03bh,037h,036h,048h,000h,01bh,05bh,032h	; 9b12  73H..[24.76H..[2
	defb 034h,03bh,031h,048h,041h,03ah,000h,01bh,05bh,032h,034h,03bh,034h,048h,042h,03ah	; 9b22  4.1HA:..[24.4HB:
	defb 000h,01bh,05bh,032h,034h,03bh,037h,048h,043h,03ah,000h,01bh,05bh,032h,034h,03bh	; 9b32  ..[24.7HC:..[24.
	defb 031h,030h,048h,044h,03ah,000h,01bh,05bh,032h,034h,03bh,031h,033h,048h,045h,03ah	; 9b42  10HD:..[24.13HE:
	defb 000h,01bh,05bh,032h,034h,03bh,031h,036h,048h,046h,03ah,000h,01bh,05bh,032h,034h	; 9b52  ..[24.16HF:..[24
	defb 03bh,031h,039h,048h,047h,03ah,000h,01bh,05bh,032h,034h,03bh,032h,032h,048h,048h	; 9b62  .19HG:..[24.22HH
	defb 03ah,000h,01bh,05bh,032h,034h,03bh,032h,035h,048h,049h,03ah,000h,01bh,05bh,032h	; 9b72  :..[24.25HI:..[2
	defb 034h,03bh,032h,038h,048h,04ah,03ah,000h,01bh,05bh,032h,034h,03bh,033h,031h,048h	; 9b82  4.28HJ:..[24.31H
	defb 04bh,03ah,000h,01bh,05bh,032h,034h,03bh,033h,034h,048h,04ch,03ah,000h,01bh,05bh	; 9b92  K:..[24.34HL:..[
	defb 032h,034h,03bh,033h,037h,048h,04dh,03ah,000h,01bh,05bh,032h,034h,03bh,034h,030h	; 9ba2  24.37HM:..[24.40
	defb 048h,04eh,03ah,000h,01bh,05bh,032h,034h,03bh,034h,033h,048h,04fh,03ah,000h,01bh	; 9bb2  HN:..[24.43HO:..
	defb 05bh,032h,034h,03bh,034h,036h,048h,050h,03ah,000h,01bh,05bh,032h,034h,03bh,034h	; 9bc2  [24.46HP:..[24.4
	defb 039h,048h,051h,03ah,000h,01bh,05bh,032h,034h,03bh,035h,032h,048h,052h,03ah,000h	; 9bd2  9HQ:..[24.52HR:.
	defb 01bh,05bh,032h,034h,03bh,035h,035h,048h,053h,03ah,000h,01bh,05bh,032h,034h,03bh	; 9be2  .[24.55HS:..[24.
	defb 035h,038h,048h,054h,03ah,000h,01bh,05bh,032h,034h,03bh,036h,031h,048h,055h,03ah	; 9bf2  58HT:..[24.61HU:
	defb 000h,01bh,05bh,032h,034h,03bh,036h,034h,048h,056h,03ah,000h,01bh,05bh,032h,034h	; 9c02  ..[24.64HV:..[24
	defb 03bh,036h,037h,048h,057h,03ah,000h,01bh,05bh,032h,034h,03bh,037h,030h,048h,058h	; 9c12  .67HW:..[24.70HX
	defb 03ah,000h,01bh,05bh,032h,034h,03bh,037h,033h,048h,059h,03ah,000h,01bh,05bh,032h	; 9c22  :..[24.73HY:..[2
	defb 034h,03bh,037h,036h,048h,05ah,03ah,000h,01bh,05bh,032h,031h,03bh,031h,048h,01bh	; 9c32  4.76HZ:..[21.1H.
	defb 05bh,030h,04ah,000h,025h,073h,000h,000h,01bh,05bh,032h,031h,03bh,031h,048h,091h	; 9c42  [0J.%s...[21.1H.
	defb 095h,092h,075h,094h,0d4h,08dh,086h,082h,0f0h,08eh,077h,092h,0e8h,082h,0b5h,082h	; 9c52  ..u.......w.....
	defb 0c4h,082h,0adh,082h,0beh,082h,0b3h,082h,0a2h,00ah,096h,0eeh,088h,0f3h,083h,04ch	; 9c62  ...............L
	defb 081h,05bh,081h,069h,081h,0aah,081h,045h,081h,0abh,081h,045h,081h,0a9h,081h,045h	; 9c72  .[.i...E...E...E
	defb 081h,0a8h,081h,06ah,082h,0c5h,08dh,080h,096h,0dah,082h,0f0h,091h,049h,091h,0f0h	; 9c82  ...j.........I..
	defb 082h,0b5h,081h,041h,083h,08ah,083h,05eh,081h,05bh,083h,093h,083h,04ch,081h,05bh	; 9c92  ...A...^.[...L.[
	defb 082h,0f0h,089h,09fh,082h,0b5h,082h,0c4h,082h,0adh,082h,0beh,082h,0b3h,082h,0a2h	; 9ca2  ................
	defb 00ah,081h,069h,082h,064h,082h,072h,082h,062h,083h,04ch,081h,05bh,082h,0f0h,089h	; 9cb2  ..i.d.r.b.L.[...
	defb 09fh,082h,0b7h,082h,0c6h,08fh,088h,097h,09dh,082h,0f0h,092h,086h,08eh,07eh,082h	; 9cc2  ..............~.
	defb 0b7h,082h,0e9h,082h,0b1h,082h,0c6h,082h,0aah,082h,0c5h,082h,0abh,082h,0dch,082h	; 9cd2  ................
	defb 0b7h,081h,06ah,000h,04ah,013h,04dh,013h,050h,013h,053h,013h,056h,013h,059h,013h	; 9ce2  ..j.J.M.P.S.V.Y.
	defb 05ch,013h,05fh,013h,062h,013h,065h,013h,068h,013h,06bh,013h,06eh,013h,071h,013h	; 9cf2  \._.b.e.h.k.n.q.
	defb 074h,013h,077h,013h,07ah,013h,07dh,013h,080h,013h,083h,013h,086h,013h,089h,013h	; 9d02  t.w.z.}.........
	defb 08ch,013h,08fh,013h,092h,013h,095h,013h,098h,013h,0a0h,013h,0a8h,013h,0b0h,013h	; 9d12  ................
	defb 0b9h,013h,0c2h,013h,0cbh,013h,0d4h,013h,0ddh,013h,0e6h,013h,0efh,013h,0f8h,013h	; 9d22  ................
	defb 001h,014h,00ah,014h,013h,014h,01ch,014h,025h,014h,02eh,014h,037h,014h,040h,014h	; 9d32  ........%...7.@.
	defb 049h,014h,052h,014h,05bh,014h,064h,014h,06dh,014h,076h,014h,07fh,014h,089h,014h	; 9d42  I.R.[.d.m.v.....
	defb 093h,014h,09dh,014h,0a8h,014h,0b3h,014h,0beh,014h,0c9h,014h,0d4h,014h,0dfh,014h	; 9d52  ................
	defb 0eah,014h,0f5h,014h,000h,015h,00bh,015h,016h,015h,021h,015h,02ch,015h,037h,015h	; 9d62  ..........!.,.7.
	defb 042h,015h,04dh,015h,058h,015h,063h,015h,06eh,015h,079h,015h,084h,015h,08fh,015h	; 9d72  B.M.X.c.n.y.....
	defb 01bh,05bh,032h,034h,03bh,031h,048h,093h,05dh,091h,097h,082h,0b7h,082h,0e9h,000h	; 9d82  .[24.1H.].......
	defb 01bh,05bh,032h,034h,03bh,031h,031h,048h,093h,05dh,091h,097h,082h,0b5h,082h,0c8h	; 9d92  .[24.11H.]......
	defb 082h,0a2h,000h,093h,05dh,091h,097h,082h,0b7h,082h,0e9h,000h,093h,05dh,091h,097h	; 9da2  ....]........]..
	defb 082h,0b5h,082h,0c8h,082h,0a2h,000h,01bh,05bh,032h,031h,03bh,031h,048h,01bh,05bh	; 9db2  ........[21.1H.[
	defb 030h,04ah,000h,025h,073h,000h,01bh,05bh,032h,031h,03bh,031h,048h,083h,056h,083h	; 9dc2  0J.%s..[21.1H.V.
	defb 058h,083h,065h,083h,080h,082h,0f0h,093h,05dh,091h,097h,082h,0b5h,082h,0dch,082h	; 9dd2  X.e.....].......
	defb 0b7h,082h,0a9h,00ah,096h,0eeh,088h,0f3h,083h,04ch,081h,05bh,081h,069h,081h,0aah	; 9de2  .........L.[.i..
	defb 081h,045h,081h,0abh,081h,045h,081h,0a9h,081h,045h,081h,0a8h,081h,06ah,082h,0c5h	; 9df2  .E...E...E...j..
	defb 08dh,080h,096h,0dah,082h,0f0h,091h,049h,091h,0f0h,082h,0b5h,081h,041h,083h,08ah	; 9e02  .......I.....A..
	defb 083h,05eh,081h,05bh,083h,093h,083h,04ch,081h,05bh,082h,0f0h,089h,09fh,082h,0b5h	; 9e12  .^.[...L.[......
	defb 082h,0c4h,082h,0adh,082h,0beh,082h,0b3h,082h,0a2h,00ah,081h,069h,082h,064h,082h	; 9e22  ............i.d.
	defb 072h,082h,062h,083h,04ch,081h,05bh,082h,0f0h,089h,09fh,082h,0b7h,082h,0c6h,08fh	; 9e32  r.b.L.[.........
	defb 088h,097h,09dh,082h,0f0h,092h,086h,08eh,07eh,082h,0b7h,082h,0e9h,082h,0b1h,082h	; 9e42  ........~.......
	defb 0c6h,082h,0aah,082h,0c5h,082h,0abh,082h,0dch,082h,0b7h,081h,06ah,000h,0e2h,016h	; 9e52  ............j...
	defb 0f2h,016h,005h,017h,00eh,017h,01bh,05bh,032h,031h,03bh,031h,048h,01bh,05bh,030h	; 9e62  .......[21.1H.[0
	defb 04ah,000h,025h,073h,000h,025h,073h,000h,01bh,05bh,032h,031h,03bh,031h,048h,083h	; 9e72  J.%s.%s..[21.1H.
	defb 07bh,083h,08ah,083h,085h,081h,05bh,083h,080h,083h,089h,083h,078h,083h,08bh,082h	; 9e82  {.....[.....x...
	defb 0f0h,093h,0fch,097h,0cdh,082h,0b5h,082h,0c4h,082h,0adh,082h,0beh,082h,0b3h,082h	; 9e92  ................
	defb 0a2h,00ah,08ah,0bfh,08eh,09ah,03ch,091h,053h,08ah,070h,03eh,082h,0cdh,082h,054h	; 9ea2  ......<.S.p>...T
	defb 095h,0b6h,08eh,09ah,081h,041h,089h,070h,090h,094h,08eh,09ah,03ch,094h,0bch,08ah	; 9eb2  .....A.p....<...
	defb 070h,03eh,082h,0cdh,082h,050h,082h,050h,095h,0b6h,08eh,09ah,082h,0dch,082h,0c5h	; 9ec2  p>...P.P........
	defb 081h,041h,095h,04bh,097h,076h,082h,0c8h,082h,0afh,082h,0eah,082h,0ceh,083h,08ah	; 9ed2  .A.K.v..........
	defb 083h,05eh,081h,05bh,083h,093h,083h,04ch,081h,05bh,00ah,081h,069h,082h,064h,082h	; 9ee2  .^.[...L.[..i.d.
	defb 072h,082h,062h,083h,04ch,081h,05bh,082h,0f0h,089h,09fh,082h,0b7h,082h,0c6h,08fh	; 9ef2  r.b.L.[.........
	defb 088h,097h,09dh,082h,0f0h,092h,086h,08eh,07eh,082h,0b7h,082h,0e9h,082h,0b1h,082h	; 9f02  ........~.......
	defb 0c6h,082h,0aah,082h,0c5h,082h,0abh,082h,0dch,082h,0b7h,081h,06ah,000h,01bh,05bh	; 9f12  ............j..[
	defb 032h,034h,03bh,031h,048h,083h,07bh,083h,08ah,083h,085h,081h,05bh,083h,080h,083h	; 9f22  24.1H.{.....[...
	defb 089h,083h,078h,083h,08bh,081h,081h,000h,01bh,05bh,032h,034h,03bh,031h,048h,000h	; 9f32  ..x......[24.1H.
	defb 01bh,05bh,032h,034h,03bh,031h,037h,048h,000h,01bh,05bh,032h,034h,03bh,033h,033h	; 9f42  .[24.17H..[24.33
	defb 048h,000h,020h,020h,020h,031h,04dh,042h,020h,020h,020h,046h,044h,020h,020h,020h	; 9f52  H.   1MB   FD
	defb 000h,036h,034h,030h,04bh,042h,020h,046h,044h,028h,038h,0beh,0b8h,0c0h,029h,000h	; 9f62  .640KB FD(8...).
	defb 036h,034h,030h,04bh,042h,020h,046h,044h,028h,039h,0beh,0b8h,0c0h,029h,000h,01bh	; 9f72  640KB FD(9...)..
	defb 05bh,032h,034h,03bh,031h,048h,020h,020h,020h,031h,04dh,042h,020h,020h,020h,046h	; 9f82  [24.1H   1MB   F
	defb 044h,020h,020h,020h,000h,01bh,05bh,032h,034h,03bh,031h,037h,048h,036h,034h,030h	; 9f92  D   ..[24.17H640
	defb 04bh,042h,020h,046h,044h,028h,038h,0beh,0b8h,0c0h,029h,000h,01bh,05bh,032h,034h	; 9fa2  KB FD(8...)..[24
	defb 03bh,033h,033h,048h,036h,034h,030h,04bh,042h,020h,046h,044h,028h,039h,0beh,0b8h	; 9fb2  .33H640KB FD(9..
	defb 0c0h,029h,000h,01bh,05bh,032h,031h,03bh,031h,048h,01bh,05bh,030h,04ah,000h,025h	; 9fc2  .)..[21.1H.[0J.%
	defb 073h,000h,01bh,05bh,032h,031h,03bh,031h,048h,094h,07dh,091h,0cch,082h,0cch,08eh	; 9fd2  s..[21.1H.}.....
	defb 0edh,095h,0cah,082h,0f0h,08eh,077h,092h,0e8h,082h,0b5h,082h,0c4h,082h,0adh,082h	; 9fe2  ......w.........
	defb 0beh,082h,0b3h,082h,0a2h,00ah,096h,0eeh,088h,0f3h,083h,04ch,081h,05bh	; 9ff2  ...........L.[
