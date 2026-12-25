; ==========================================================================
; Fantasy Zone (Sega; Pony Canyon, 1986) - MSX - MegaROM de 128 KB - b0C
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x0a000


; ======================================================================
; CODIGO 0xa000..0xa040  (64 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LA TIENDA =====
; ----------------------------------------------------------------------
tienda:		; Un paso; lo llama el modo 2
	ld a,(0e539h)		;a000   ; tienda: 0 comprar, 1 elegir piezas
	or a			;a003
	jp nz,piezas		;a004   ; es la pantalla de elegir piezas
	ld a,(0e53ah)		;a007   ; tienda: 0 montar, 1 dentro, 2 salir
	cp 001h		;a00a
	jp z,tienda_dentro		;a00c   ; ya se esta dentro
	call 04985h		;a00f   ; callado
	ld hl,0000ah		;a012
	call 04308h		;a015   ; espera: HL cuadros parado
	ld b,00ch		;a018   ; doce piezas
	ld ix,0e225h		;a01a   ; las 12 fichas de la tienda
tienda_monta_pieza:		; El precio y el cartel; sin poner 0xE53E, asi que la primera vuelta ensenia doce veces el mismo dibujo
	push bc			;a01e
	call pinta_precio		;a01f   ; el precio
	call cartel		;a022   ; el dibujo, o SOLD OUT
	ld de,00010h		;a025
	add ix,de		;a028
	pop bc			;a02a
	djnz tienda_monta_pieza		;a02b
	call tienda_monta		;a02d   ; la pantalla y la musica
	ld hl,0a040h		;a030   ; La nave de la tienda y las dos mitades de EXIT
	ld de,0e49fh		;a033   ; sprite 0: y de la nave
	ld bc,0000ch		;a036
	ldir		;a039   ; la nave y el letrero EXIT
	xor a			;a03b
	ld (0f045h),a		;a03c   ; el disparo que se traia no cuenta
	ret			;a03f

; ----------------------------------------------------------------------
; DATOS tienda_sprites: La nave de la tienda y las dos mitades de EXIT: y, x,
;   dibujo y color
;   0xa040..0xa04c  (12 bytes)
DATA_tienda_sprites:
	defb 0adh,078h,0fch,007h	; a040
	defb 0afh,070h,0f4h,009h	; a044
	defb 0afh,080h,0f8h,009h	; a048

; ======================================================================
; CODIGO 0xa04c..0xa21f  (467 bytes)
; ======================================================================


tienda_dentro:		; La nave va por la tienda; en los bordes corre la tienda
	ld b,000h		;a04c   ; B = 1: toca correr
	ld iy,0e49fh		;a04e   ; sprite 0: y de la nave
	ld a,(0e51fh)		;a052   ; teclas: 0-3 direcciones, 4 disparo y 5 bomba recien pulsados
	bit 2,a		;a055   ; izquierda
	jp z,tienda_derecha		;a057   ; Derecha
	ld a,(iy+001h)		;a05a   ; x
	cp 028h		;a05d   ; en el borde
	jp nc,tienda_mueve		;a05f   ; Tres puntos por vuelta
	ld (iy+001h),028h		;a062   ; x
	ld a,000h		;a066
	ld (0e521h),a		;a068   ; mira a la izquierda
	ld b,001h		;a06b
	jp tienda_mueve		;a06d
tienda_derecha:		; Derecha
	bit 3,a		;a070
	jp z,tienda_mueve		;a072   ; Tres puntos por vuelta
	ld a,(iy+001h)		;a075   ; x
	cp 0d8h		;a078
	jp c,tienda_mueve		;a07a   ; en el borde
	ld (iy+001h),0d8h		;a07d   ; x
	ld a,001h		;a081
	ld (0e521h),a		;a083   ; mira a la derecha
	ld b,001h		;a086
tienda_mueve:		; Tres puntos por vuelta
	ld a,(0e51fh)		;a088   ; teclas: 0-3 direcciones, 4 disparo y 5 bomba recien pulsados
	and 00fh		;a08b   ; las cuatro direcciones
	ld l,a			;a08d
	ld h,000h		;a08e
	add hl,hl			;a090
	ld de,0a451h		;a091   ; tienda_paso
	add hl,de			;a094
	ld a,(hl)			;a095   ; lo que dice la tabla
	add a,(iy+000h)		;a096   ; y
	ld (iy+000h),a		;a099   ; y
	inc hl			;a09c
	ld a,(hl)			;a09d
	add a,(iy+001h)		;a09e   ; x
	ld (iy+001h),a		;a0a1   ; x
	ld a,(iy+000h)		;a0a4   ; y
	cp 027h		;a0a7   ; techo: 0x27
	jp nc,tienda_suelo		;a0a9   ; Suelo
	ld (iy+000h),027h		;a0ac   ; y
	jp tienda_corre		;a0b0
tienda_suelo:		; Suelo: 0xAF
	ld a,(iy+000h)		;a0b3   ; y
	cp 0afh		;a0b6
	jp c,tienda_corre		;a0b8   ; Una letra cada dos vueltas en el borde
	ld (iy+000h),0afh		;a0bb   ; y
tienda_corre:		; Una letra cada dos vueltas en el borde
	dec b			;a0bf
	jp nz,tienda_pinta		;a0c0   ; 17 filas a la pantalla
	ld hl,0e537h		;a0c3   ; cuenta del paso de la tienda
	inc (hl)			;a0c6
	ld a,(hl)			;a0c7
	cp 002h		;a0c8   ; cada dos
	jp nz,tienda_pinta		;a0ca   ; 17 filas a la pantalla
	ld (hl),000h		;a0cd
	inc hl			;a0cf
	ld a,(0e521h)		;a0d0   ; hacia donde mira la nave: 1, a la derecha
	or a			;a0d3
	jp z,tienda_corre_izq		;a0d4   ; Hacia la izquierda, sin pasar de 0
	inc (hl)			;a0d7
	ld a,(hl)			;a0d8
	cp 021h		;a0d9   ; hasta la columna 32
	jp nz,tienda_pinta		;a0db   ; 17 filas a la pantalla
	ld (hl),020h		;a0de
	jp tienda_pinta		;a0e0
tienda_corre_izq:		; Hacia la izquierda, sin pasar de 0
	ld a,(hl)			;a0e3
	sub 001h		;a0e4
	ld (hl),a			;a0e6
	cp 0ffh		;a0e7
	jp nz,tienda_pinta		;a0e9   ; 17 filas a la pantalla
	ld (hl),000h		;a0ec
tienda_pinta:		; 17 filas a la pantalla
	call tienda_compone		;a0ee   ; tienda_compone: 17 filas de 32 letras desde la columna de la tienda
	ld hl,01880h		;a0f1
	call 00053h		;a0f4   ; BIOS SETWRT - Enables VDP to write | SETWRT: direccion de escritura
	ld hl,0e580h		;a0f7   ; de la fila 4 en adelante
	ld a,(00007h)		;a0fa
	ld c,a			;a0fd
	ld b,000h		;a0fe
tienda_pinta_1:		; 256 bytes
	outi		;a100
	jr nz,tienda_pinta_1		;a102   ; 256 bytes
	ld hl,01980h		;a104
	call 00053h		;a107   ; BIOS SETWRT - Enables VDP to write | SETWRT: direccion de escritura
	ld hl,0e680h		;a10a
	ld a,(00007h)		;a10d
	ld c,a			;a110
	ld b,000h		;a111
tienda_pinta_2:		; 256 bytes
	outi		;a113
	jr nz,tienda_pinta_2		;a115   ; 256 bytes
	ld hl,01a80h		;a117
	call 00053h		;a11a   ; BIOS SETWRT - Enables VDP to write | SETWRT: direccion de escritura
	ld hl,0e780h		;a11d
	ld a,(00007h)		;a120
	ld c,a			;a123
	ld b,020h		;a124
tienda_pinta_3:		; 32 bytes
	outi		;a126
	jr nz,tienda_pinta_3		;a128   ; 32 bytes
	call carteles		;a12a   ; los carteles, la compra y la salida
	ret			;a12d

; ----------------------------------------------------------------------
; ===== ELEGIR ENTRE LO QUE SE TIENE =====
; ----------------------------------------------------------------------
piezas:		; Un menu con lo que ya se tiene: motor, arma y bomba
	ld a,(0e53ah)		;a12e   ; tienda: 0 montar, 1 dentro, 2 salir
	cp 001h		;a131
	jp z,piezas_dentro		;a133   ; ya montado
	cp 002h		;a136
	jp z,tienda_sale		;a138   ; a salir
	call 04985h		;a13b   ; calla: Silencio, guardando los registros
	call tienda_monta		;a13e   ; tienda_monta: Los sprites de la ronda se guardan
	ld hl,0a343h		;a141   ; "PARTS SELECT"
	ld de,0186ah		;a144   ; "PARTS SELECT"
	ld bc,0000ch		;a147
	call 0005ch		;a14a   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ld hl,0a34fh		;a14d   ; "EXIT" y "SPEED UP"
	ld de,018cdh		;a150   ; "SPEED UP" y "EXIT"
	ld bc,0001eh		;a153
	call 0005ch		;a156   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ld hl,0a251h		;a159   ; El cursor y los tres anillos
	ld de,0e49fh		;a15c   ; sprite 0: y de la nave
	ld bc,00010h		;a15f
	ldir		;a162   ; cuatro sprites: el cursor y tres anillos
	ld a,033h		;a164   ; y de la primera linea
	ld (0e541h),a		;a166   ; de paso
	xor a			;a169
	ld (0e53eh),a		;a16a   ; contador del bucle
	ld (0e352h),a		;a16d   ; linea elegida del menu de piezas
	ld a,001h		;a170   ; la linea 0 es EXIT
	ld (0e351h),a		;a172   ; lineas del menu de piezas
	ld ix,0e215h		;a175   ; objetos que se tienen (14)
	ld de,018edh		;a179
	ld iy,0e332h		;a17c   ; la clase de cada linea del menu de piezas
pieza_linea:		; Solo las que se tienen
	ld a,(ix+000h)		;a180
	or a			;a183
	jp z,pieza_otra		;a184   ; pieza_otra: El objeto siguiente
	push de			;a187
	push de			;a188
	ld c,000h		;a189
	ld a,(0e53eh)		;a18b   ; contador del bucle
	cp 005h		;a18e   ; 0 a 4: motores
	jr c,pieza_clase		;a190   ; A que grupo pertenece esta linea
	ld c,001h		;a192
	cp 009h		;a194   ; 5 a 8: armas
	jr c,pieza_clase		;a196   ; A que grupo pertenece esta linea
	ld c,002h		;a198   ; 9 a 13: bombas
pieza_clase:		; A que grupo pertenece esta linea
	ld (iy+000h),c		;a19a
	ld a,(0e53eh)		;a19d   ; contador del bucle
	cp 005h		;a1a0   ; delante de la primera arma, "WEAPON 1"
	jr nz,pieza_rotulo_bomba		;a1a2   ; Y delante de la primera bomba, "WEAPON 2"
	call rotulo_armas		;a1a4   ; rotulo_armas: "WEAPON 1", diez letras antes
	jr pieza_nombre		;a1a7
pieza_rotulo_bomba:		; Y delante de la primera bomba, "WEAPON 2"
	ld a,(0e53eh)		;a1a9   ; contador del bucle
	cp 009h		;a1ac
	jr nz,pieza_nombre		;a1ae   ; Su nombre, 13 letras
	call rotulo_bombas		;a1b0   ; rotulo_bombas: "WEAPON 2", diez letras antes
pieza_nombre:		; Su nombre, 13 letras
	ld a,(0e53eh)		;a1b3   ; contador del bucle
	ld l,a			;a1b6
	ld h,000h		;a1b7
	add hl,hl			;a1b9
	ld de,0a37dh		;a1ba   ; Los nombres de los catorce objetos
	add hl,de			;a1bd
	ld e,(hl)			;a1be
	inc hl			;a1bf
	ld d,(hl)			;a1c0   ; DE = la entrada de la tabla
	ex de,hl			;a1c1
	pop de			;a1c2
	ld bc,0000dh		;a1c3
	call 0005ch		;a1c6   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ld a,(0e53eh)		;a1c9   ; contador del bucle
	ld l,a			;a1cc
	ld h,000h		;a1cd
	ld de,0a21fh		;a1cf   ; El valor de cada objeto dentro de su grupo
	add hl,de			;a1d2
	ld a,(hl)			;a1d3   ; el valor que se guardara al elegirla
	ld (iy+010h),a		;a1d4
	ld de,0e2e5h		;a1d7   ; motor (0 a 4)
	ld hl,0e4a3h		;a1da   ; sprite 1
	ld a,(0e53eh)		;a1dd   ; contador del bucle
	cp 005h		;a1e0   ; un motor: anillo 1
	jr c,pieza_puesta		;a1e2   ; Si es lo que lleva puesto, el anillo va en su linea
	ld de,0e2e7h		;a1e4   ; arma: 0 doble, 1 ancha, 2 laser, 3 siete tiros
	ld hl,0e4a7h		;a1e7   ; sprite 2: las bombas
	cp 009h		;a1ea   ; un arma: anillo 2
	jr c,pieza_puesta		;a1ec   ; Si es lo que lleva puesto, el anillo va en su linea
	ld de,0e2e6h		;a1ee   ; una bomba: anillo 3
	ld hl,0e4abh		;a1f1   ; sprite 3
pieza_puesta:		; Si es lo que lleva puesto, el anillo va en su linea
	ld a,(de)			;a1f4
	cp (iy+010h)		;a1f5
	jr nz,pieza_linea_sigue		;a1f8   ; Ocho puntos mas abajo
	ld a,(0e541h)		;a1fa   ; de paso
	ld (hl),a			;a1fd
pieza_linea_sigue:		; Ocho puntos mas abajo
	ld a,(0e541h)		;a1fe   ; de paso
	add a,008h		;a201
	ld (0e541h),a		;a203   ; de paso
	pop hl			;a206
	ld de,00020h		;a207
	add hl,de			;a20a
	ex de,hl			;a20b
	ld hl,0e351h		;a20c   ; lineas del menu de piezas
	inc (hl)			;a20f
	inc iy		;a210
pieza_otra:		; El objeto siguiente
	inc ix		;a212
	ld hl,0e53eh		;a214   ; contador del bucle
	inc (hl)			;a217
	ld a,(hl)			;a218
	cp 00eh		;a219   ; catorce
	jp nz,pieza_linea		;a21b   ; pieza_linea: Solo las que se tienen
	ret			;a21e

; ----------------------------------------------------------------------
; DATOS pieza_valor: El valor de cada objeto dentro de su grupo. La
;   inteligente es la 3 y la de fuego la 2
;   0xa21f..0xa22d  (14 bytes)
DATA_pieza_valor:
	defb 000h,001h,002h,003h,004h,000h,001h,002h,003h,000h,001h,003h,002h,004h	; a21f  ..............

; ======================================================================
; CODIGO 0xa22d..0xa251  (36 bytes)
; ======================================================================


rotulo_armas:		; "WEAPON 1", diez letras antes
	push de			;a22d
	ex de,hl			;a22e
	ld de,0fff6h		;a22f
	add hl,de			;a232
	ex de,hl			;a233
	ld hl,0a36dh		;a234   ; "WEAPON 1"
	ld bc,00008h		;a237
	call 0005ch		;a23a   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	pop de			;a23d
	ret			;a23e
rotulo_bombas:		; "WEAPON 2", diez letras antes
	push de			;a23f
	ex de,hl			;a240
	ld de,0fff6h		;a241
	add hl,de			;a244
	ex de,hl			;a245
	ld hl,0a375h		;a246   ; "WEAPON 2"
	ld bc,00008h		;a249
	call 0005ch		;a24c   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	pop de			;a24f
	ret			;a250

; ----------------------------------------------------------------------
; DATOS piezas_sprites: El cursor y los tres anillos
;   0xa251..0xa261  (16 bytes)
DATA_piezas_sprites:
	defb 02bh,054h,0ech,008h	; a251
	defb 02bh,05ch,0f0h,001h	; a255
	defb 02bh,05ch,0f0h,001h	; a259
	defb 02bh,05ch,0f0h,001h	; a25d

; ======================================================================
; CODIGO 0xa261..0xa343  (226 bytes)
; ======================================================================


piezas_dentro:		; El disparo baja una linea y la bomba elige
	ld a,(0e51fh)		;a261   ; teclas: 0-3 direcciones, 4 disparo y 5 bomba recien pulsados
	bit 4,a		;a264   ; disparo
	jr z,piezas_elige		;a266   ; El boton de bomba
	ld a,(0e49fh)		;a268   ; sprite 0: y de la nave
	add a,008h		;a26b   ; ocho puntos
	ld (0e49fh),a		;a26d   ; sprite 0: y de la nave
	ld hl,0e352h		;a270   ; linea elegida del menu de piezas
	inc (hl)			;a273
	ld a,(0e351h)		;a274   ; cuantas lineas hay
	cp (hl)			;a277
	jp nz,piezas_elige		;a278   ; El boton de bomba
	ld (hl),000h		;a27b   ; vuelta arriba
	ld a,02bh		;a27d
	ld (0e49fh),a		;a27f   ; sprite 0: y de la nave
piezas_elige:		; El boton de bomba
	ld a,(0e51fh)		;a282   ; teclas: 0-3 direcciones, 4 disparo y 5 bomba recien pulsados
	bit 5,a		;a285
	jr z,piezas_equipo		;a287   ; Los nombres del marcador
	ld a,(0e352h)		;a289   ; linea elegida del menu de piezas
	or a			;a28c   ; la linea 0: EXIT
	jp z,piezas_exit		;a28d   ; piezas_exit: A salir
	ld de,0e341h		;a290   ; el valor de cada linea del menu de piezas
	ld a,(0e352h)		;a293   ; linea elegida del menu de piezas
	ld l,a			;a296
	ld h,000h		;a297
	add hl,de			;a299
	ld c,(hl)			;a29a
	ld a,(0e352h)		;a29b   ; linea elegida del menu de piezas
	ld l,a			;a29e
	ld h,000h		;a29f
	ld de,0e331h		;a2a1   ; la clase de cada linea del menu de piezas
	add hl,de			;a2a4
	ld a,(hl)			;a2a5   ; lo que dice la tabla
	ld hl,0e2e5h		;a2a6   ; motor (0 a 4)
	or a			;a2a9   ; un motor
	jr z,piezas_pon		;a2aa   ; Se lo pone
	ld hl,0e2e7h		;a2ac   ; arma: 0 doble, 1 ancha, 2 laser, 3 siete tiros
	cp 001h		;a2af   ; un arma
	jr z,piezas_pon		;a2b1   ; Se lo pone
	dec hl			;a2b3   ; una bomba
piezas_pon:		; Se lo pone
	ld (hl),c			;a2b4
	ld a,(0e352h)		;a2b5   ; linea elegida del menu de piezas
	ld l,a			;a2b8
	ld h,000h		;a2b9
	ld de,0e331h		;a2bb   ; la clase de cada linea del menu de piezas
	add hl,de			;a2be
	ld a,(hl)			;a2bf   ; el anillo de su grupo
	sla a		;a2c0
	sla a		;a2c2
	ld e,a			;a2c4
	ld d,000h		;a2c5
	ld iy,0e4a3h		;a2c7   ; sprite 1
	add iy,de		;a2cb
	ld a,(0e49fh)		;a2cd   ; sprite 0: y de la nave
	ld (iy+000h),a		;a2d0
	ld (iy+001h),05ch		;a2d3   ; al lado de la linea
	ld (iy+002h),0f0h		;a2d7
	ld (iy+003h),001h		;a2db
piezas_equipo:		; Los nombres del marcador
	call 055e4h		;a2df   ; pinta_equipo: El nombre de la bomba y del arma en el marcador
	ret			;a2e2
piezas_exit:		; A salir
	ld a,002h		;a2e3
	ld (0e53ah),a		;a2e5   ; tienda: 0 montar, 1 dentro, 2 salir
	ret			;a2e8

; ----------------------------------------------------------------------
; ===== LA SALIDA =====
; ----------------------------------------------------------------------
tienda_sale:		; Con arma de tiempo, 15 otra vez
	ld a,(0e2e7h)		;a2e9   ; arma: 0 doble, 1 ancha, 2 laser, 3 siete tiros
	or a			;a2ec
	jr z,tienda_sale_ya		;a2ed   ; el disparo doble no lleva tiempo
	ld a,015h		;a2ef
	ld (0e2e8h),a		;a2f1   ; 15 en BCD
tienda_sale_ya:		; Devuelve la ronda como estaba
	ld a,001h		;a2f4
	ld (0f3ebh),a		;a2f6   ; color del borde y del fondo (BDRCLR)
	call 00062h		;a2f9   ; BIOS CHGCLR - Changes the screen colors | CHGCLR: pone el borde
	call 04318h		;a2fc   ; pantalla_limpia: Borde negro, letras a 0 y sprites fuera
	ld hl,0000ah		;a2ff
	call 04308h		;a302   ; espera: HL cuadros parado
	call 044fch		;a305   ; las letras de la ronda
	ld a,001h		;a308   ; modo 1
	ld (0e2f0h),a		;a30a   ; modo: 0 portada y entrada, 1 ronda, 2 tienda, 3 ronda 8, 4 fin de ronda
	ld hl,00000h		;a30d   ; los cuatro bytes de la tienda, a cero
	ld (0e539h),hl		;a310   ; tienda: 0 comprar, 1 elegir piezas
	ld (0e53bh),hl		;a313   ; de la tienda
	call devuelve_sprites		;a316   ; devuelve_sprites: Los mismos
	call 054f0h		;a319   ; borde_ronda: El color de la ronda para borde y fondo
	ld a,(0e214h)		;a31c   ; 1: la vuelta final de jefes
	or a			;a31f
	jr nz,tienda_sale_jefes		;a320   ; en la vuelta de jefes no hay ronda que pintar
	ld hl,001c2h		;a322
	ld (0f04ah),hl		;a325   ; 450 vueltas hasta otro globo
	call 05502h		;a328   ; marcador: Las dos filas de arriba
	call 04985h		;a32b   ; calla: Silencio, guardando los registros
	ld a,001h		;a32e
	ld (0e57ch),a		;a330   ; mirando a la derecha
	ld (0e521h),a		;a333   ; hacia donde mira la nave: 1, a la derecha
	ret			;a336
tienda_sale_jefes:		; Borde negro y al jefe
	call 04985h		;a337   ; calla: Silencio, guardando los registros
	ld a,001h		;a33a
	ld (0f3ebh),a		;a33c   ; color del borde y del fondo (BDRCLR)
	call 00062h		;a33f   ; BIOS CHGCLR - Changes the screen colors | CHGCLR: pone el borde
	ret			;a342

; ----------------------------------------------------------------------
; DATOS texto_piezas: "PARTS SELECT"
;   0xa343..0xa34f  (12 bytes)
DATA_texto_piezas:
	defb 0dfh,0d0h,0e1h,0e3h,0e2h,03fh,0e2h,0d4h,0dbh,0d4h,0d2h,0e3h	; a343  .....?......

; ----------------------------------------------------------------------
; DATOS texto_piezas_2: "EXIT" y "SPEED UP"
;   0xa34f..0xa36d  (30 bytes)
DATA_texto_piezas_2:
	defb 0d4h,0e7h,0d8h,0e3h,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh,03fh	; a34f  ....????????????
	defb 03fh,03fh,03fh,03fh,03fh,03fh,0e2h,0dfh,0d4h,0d4h,0d3h,03fh,0e4h,0dfh	; a35f  ??????.....?..

; ----------------------------------------------------------------------
; DATOS texto_armas: "WEAPON 1"
;   0xa36d..0xa375  (8 bytes)
DATA_texto_armas:
	defb 0e6h,0d4h,0d0h,0dfh,0deh,0ddh,03fh,0ebh	; a36d  ......?.

; ----------------------------------------------------------------------
; DATOS texto_bombas: "WEAPON 2"
;   0xa375..0xa37d  (8 bytes)
DATA_texto_bombas:
	defb 0e6h,0d4h,0d0h,0dfh,0deh,0ddh,03fh,0ech	; a375  ......?.

; ----------------------------------------------------------------------
; DATOS piezas_nombres_dir: Los nombres de los catorce objetos
;   0xa37d..0xa399  (28 bytes)
DATA_piezas_nombres_dir:
	defw 0a399h,0a3a6h,0a3b3h,0a3c0h,0a3cdh,0a3dah,0a3e7h	; a37d
	defw 0a3f4h,0a401h,0a40eh,0a41dh,0a42ah,0a437h,0a444h	; a38b

; ----------------------------------------------------------------------
; DATOS piezas_nombres: Trece letras cada uno; aqui HEAVY BOMB esta bien
;   escrito y en la tienda no
;   0xa399..0xa451  (184 bytes)
DATA_piezas_nombres:
	defb 0e2h,0dch,0d0h,0dbh,0dbh,03fh,0e6h,0d8h,0ddh,0d6h,0e2h,03fh,03fh	; a399  .....?.....??
	defb 0d1h,0d8h,0d6h,03fh,0e6h,0d8h,0ddh,0d6h,0e2h,03fh,03fh,03fh,03fh	; a3a6  ...?.....????
	defb 0d9h,0d4h,0e3h,03fh,0d4h,0ddh,0d6h,0d8h,0ddh,0d4h,03fh,03fh,03fh	; a3b3  ...?......???
	defb 0e3h,0e4h,0e1h,0d1h,0deh,03fh,0d4h,0ddh,0d6h,0d8h,0ddh,0d4h,03fh	; a3c0  .....?......?
	defb 0e1h,0deh,0d2h,0dah,0d4h,0e3h,03fh,0d4h,0ddh,0d6h,0d8h,0ddh,0d4h	; a3cd  ......?......
	defb 0e3h,0e6h,0d8h,0ddh,03fh,0e2h,0d7h,0deh,0e3h,03fh,03fh,03fh,03fh	; a3da  ....?....????
	defb 0e6h,0d8h,0d3h,0d4h,03fh,0d1h,0d4h,0d0h,0dch,03fh,03fh,03fh,03fh	; a3e7  ....?....????
	defb 0dbh,0d0h,0e2h,0d4h,0e1h,03fh,0d1h,0d4h,0d0h,0dch,03fh,03fh,03fh	; a3f4  .....?....???
	defb 0f1h,03fh,0e6h,0d0h,0e8h,03fh,0e2h,0d7h,0deh,0e3h,03fh,03fh,03fh	; a401  .?...?....???
	defb 0e2h,0d8h,0ddh,0d6h,0dbh,0d4h,03fh,0d1h,0deh,0dch,0d1h,03fh,03fh	; a40e  ......?....??
	defb 03fh,03fh,0e3h,0e6h,0d8h,0ddh,03fh,0d1h,0deh,0dch,0d1h,0e2h,03fh	; a41b  ??....?.....?
	defb 03fh,03fh,0e2h,0dch,0d0h,0e1h,0e3h,03fh,0d1h,0deh,0dch,0d1h,03fh	; a428  ??.....?....?
	defb 03fh,03fh,0d5h,0d8h,0e1h,0d4h,03fh,0d1h,0deh,0dch,0d1h,03fh,03fh	; a435  ??....?....??
	defb 03fh,03fh,0d7h,0d4h,0d0h,0e5h,0e8h,03fh,0d1h,0deh,0dch,0d1h,03fh	; a442  ??.....?....?
	defb 03fh,03fh	; a44f

; ----------------------------------------------------------------------
; DATOS tienda_paso: (dy, dx) de las 16 combinaciones de direcciones: tres
;   puntos
;   0xa451..0xa471  (32 bytes)
DATA_tienda_paso:
	defb 000h,000h	; a451
	defb 0fdh,000h	; a453
	defb 003h,000h	; a455
	defb 000h,000h	; a457
	defb 000h,0fdh	; a459
	defb 0fdh,0fdh	; a45b
	defb 003h,0fdh	; a45d
	defb 000h,000h	; a45f
	defb 000h,003h	; a461
	defb 0fdh,003h	; a463
	defb 003h,003h	; a465
	defb 000h,000h	; a467
	defb 000h,000h	; a469
	defb 000h,000h	; a46b
	defb 000h,000h	; a46d
	defb 000h,000h	; a46f

; ======================================================================
; CODIGO 0xa471..0xa6c3  (594 bytes)
; ======================================================================


guarda_sprites:		; Los 128 bytes de la ronda
	ld hl,0e49fh		;a471   ; sprite 0: y de la nave
	ld de,0ecf3h		;a474   ; sprites guardados al entrar en la tienda
	ld bc,00080h		;a477
	ldir		;a47a   ; de HL a DE, entero
	ret			;a47c
devuelve_sprites:		; Los mismos
	ld hl,0ecf3h		;a47d   ; sprites guardados al entrar en la tienda
	ld de,0e49fh		;a480   ; sprite 0: y de la nave
	ld bc,00080h		;a483
	ldir		;a486   ; de HL a DE, entero
	ret			;a488

; ----------------------------------------------------------------------
; ===== CARTELES Y COMPRA =====
; ----------------------------------------------------------------------
carteles:		; El dibujo de las doce, el color de la nave y la compra
	xor a			;a489
	ld (0e53eh),a		;a48a   ; contador del bucle
	ld ix,0e225h		;a48d   ; las 12 fichas de la tienda
cartel_uno:		; Uno
	call cartel		;a491   ; cartel: El dibujo de la pieza, o SOLD OUT si esta agotada
	ld bc,00010h		;a494
	add ix,bc		;a497
	ld hl,0e53eh		;a499   ; contador del bucle
	inc (hl)			;a49c
	ld a,(hl)			;a49d
	cp 00ch		;a49e
	jp nz,cartel_uno		;a4a0   ; Uno
	call color_sobre_pieza		;a4a3   ; parpadea sobre lo que se puede comprar
	call subida_nave		;a4a6   ; el precio de la nave siguiente
	ld a,(0f045h)		;a4a9   ; disparo recien pulsado
	or a			;a4ac   ; el boton de disparo
	ret z			;a4ad
	xor a			;a4ae
	ld (0f045h),a		;a4af   ; disparo recien pulsado
	call compra		;a4b2   ; compra
	ld iy,0e49fh		;a4b5   ; sprite 0: y de la nave
	ld a,(0e4a3h)		;a4b9   ; la nave toca EXIT?
	add a,0f8h		;a4bc
	cp (iy+000h)		;a4be   ; por encima
	jp nc,carteles_fin		;a4c1   ; Ya
	ld a,(0e4a3h)		;a4c4   ; sprite 1
	add a,008h		;a4c7
	cp (iy+000h)		;a4c9   ; por debajo
	jp c,carteles_fin		;a4cc   ; Ya
	ld a,(0e4a4h)		;a4cf   ; x del sprite 1
	add a,0f8h		;a4d2
	cp (iy+001h)		;a4d4   ; por la izquierda
	jp nc,carteles_fin		;a4d7   ; Ya
	ld a,(0e4a4h)		;a4da   ; x del sprite 1
	add a,018h		;a4dd
	cp (iy+001h)		;a4df   ; por la derecha
	jp c,carteles_fin		;a4e2   ; Ya
	ld a,001h		;a4e5   ; al menu de piezas
	ld (0e539h),a		;a4e7   ; tienda: 0 comprar, 1 elegir piezas
	xor a			;a4ea
	ld (0e53ah),a		;a4eb   ; tienda: 0 montar, 1 dentro, 2 salir
	call devuelve_sprites		;a4ee   ; devuelve_sprites: Los mismos
carteles_fin:		; Ya
	ret			;a4f1
tienda_compone:		; 17 filas de 32 letras desde la columna de la tienda; cada fila mide 64
	ld de,0cb00h		;a4f2   ; la tienda, o el dibujo del jefe
	ld ix,0e580h		;a4f5   ; bufer de la pantalla (22 filas)
	call tienda_fila		;a4f9   ; tienda_fila: Una fila
	ld de,0cb40h		;a4fc
	call tienda_fila		;a4ff   ; tienda_fila: Una fila
	ld de,0cb80h		;a502
	call tienda_fila		;a505   ; tienda_fila: Una fila
	ld de,0cbc0h		;a508
	call tienda_fila		;a50b   ; tienda_fila: Una fila
	ld de,0cc00h		;a50e
	call tienda_fila		;a511   ; tienda_fila: Una fila
	ld de,0cc40h		;a514
	call tienda_fila		;a517   ; tienda_fila: Una fila
	ld de,0cc80h		;a51a
	call tienda_fila		;a51d   ; tienda_fila: Una fila
	ld de,0ccc0h		;a520
	call tienda_fila		;a523   ; tienda_fila: Una fila
	ld de,0cd00h		;a526
	call tienda_fila		;a529   ; tienda_fila: Una fila
	ld de,0cd40h		;a52c
	call tienda_fila		;a52f   ; tienda_fila: Una fila
	ld de,0cd80h		;a532
	call tienda_fila		;a535   ; tienda_fila: Una fila
	ld de,0cdc0h		;a538
	call tienda_fila		;a53b   ; tienda_fila: Una fila
	ld de,0ce00h		;a53e
	call tienda_fila		;a541   ; tienda_fila: Una fila
	ld de,0ce40h		;a544
	call tienda_fila		;a547   ; tienda_fila: Una fila
	ld de,0ce80h		;a54a
	call tienda_fila		;a54d   ; tienda_fila: Una fila
	ld de,0cec0h		;a550
	call tienda_fila		;a553   ; tienda_fila: Una fila
	ld de,0cf00h		;a556
	call tienda_fila		;a559   ; tienda_fila: Una fila
	ret			;a55c
tienda_fila:		; Una fila
	ld a,(0e538h)		;a55d   ; columna de la tienda
	ld c,a			;a560
	ld b,020h		;a561
tienda_letra:		; Una letra
	ld a,c			;a563
	ld l,a			;a564
	ld h,000h		;a565
	add hl,de			;a567
	ld a,(hl)			;a568   ; lo que dice la tabla
	ld (ix+000h),a		;a569   ; queda a la venta
	inc c			;a56c
	inc ix		;a56d
	djnz tienda_letra		;a56f
	ret			;a571
color_sobre_pieza:		; La nave cambia de color encima de una pieza que se puede pagar
	ld a,(0e538h)		;a572   ; columna de la tienda
	ld l,a			;a575
	ld h,000h		;a576
	add hl,hl			;a578   ; x en la tienda: columna por ocho mas la x de la nave
	add hl,hl			;a579
	add hl,hl			;a57a
	ld a,(0e4a0h)		;a57b   ; x de la nave
	ld e,a			;a57e
	ld d,000h		;a57f
	add hl,de			;a581
	ex de,hl			;a582
	xor a			;a583
	ld (0e53eh),a		;a584   ; contador del bucle
	ld ix,0e225h		;a587   ; las 12 fichas de la tienda
color_pieza:		; Cada pieza ocupa 56 por 40 puntos
	ld l,(ix+00ah)		;a58b   ; x del objeto
	ld h,(ix+00bh)		;a58e   ; x del objeto
	xor a			;a591
	sbc hl,de		;a592
	jp nc,color_pieza_otra		;a594   ; mas a la izquierda
	ld l,(ix+00ah)		;a597   ; x del objeto
	ld h,(ix+00bh)		;a59a   ; x del objeto
	ld bc,00038h		;a59d
	add hl,bc			;a5a0
	xor a			;a5a1
	sbc hl,de		;a5a2
	jp c,color_pieza_otra		;a5a4   ; mas a la derecha
	ld a,(0e49fh)		;a5a7   ; sprite 0: y de la nave
	cp (ix+009h)		;a5aa   ; y del objeto
	jp nc,color_pieza_otra		;a5ad   ; mas arriba
	add a,028h		;a5b0
	cp (ix+009h)		;a5b2   ; y del objeto
	jp c,color_pieza_otra		;a5b5   ; mas abajo
	ld a,(ix+000h)		;a5b8   ; queda a la venta
	or a			;a5bb
	jp z,color_pieza_otra		;a5bc   ; agotada
	call no_llega		;a5bf   ; no_llega: A = 1 si no hay dinero para esta pieza
	cp 001h		;a5c2
	jp z,color_pieza_otra		;a5c4   ; no hay dinero
	ld a,000h		;a5c7
	ld (0e4a2h),a		;a5c9   ; color 0
	ld a,(0f03ch)		;a5cc   ; tres vueltas sin color y cuatro con el
	inc a			;a5cf
	ld (0f03ch),a		;a5d0   ; color al pasar por un objeto
	cp 003h		;a5d3
	jp c,color_pieza_otra		;a5d5   ; Color 4 y la siguiente
	cp 007h		;a5d8
	ret c			;a5da
	ld a,000h		;a5db
	ld (0f03ch),a		;a5dd   ; color al pasar por un objeto
	ret			;a5e0
color_pieza_otra:		; Color 4 y la siguiente
	ld a,004h		;a5e1
	ld (0e4a2h),a		;a5e3   ; color de la nave
	ld bc,00010h		;a5e6
	add ix,bc		;a5e9
	ld hl,0e53eh		;a5eb   ; contador del bucle
	inc (hl)			;a5ee
	ld a,(hl)			;a5ef
	cp 00ch		;a5f0
	jp nz,color_pieza		;a5f2   ; color_pieza: Cada pieza ocupa 56 por 40 puntos
	ret			;a5f5
compra:		; La pieza que esta debajo de la nave
	ld a,(0e538h)		;a5f6   ; columna de la tienda
	ld l,a			;a5f9
	ld h,000h		;a5fa
	add hl,hl			;a5fc   ; x en la tienda
	add hl,hl			;a5fd
	add hl,hl			;a5fe
	ld a,(0e4a0h)		;a5ff   ; x de la nave
	ld e,a			;a602
	ld d,000h		;a603
	add hl,de			;a605
	ex de,hl			;a606
	xor a			;a607
	ld (0e53eh),a		;a608   ; contador del bucle
	ld ix,0e225h		;a60b   ; las 12 fichas de la tienda
compra_pieza:		; Una
	ld a,(ix+000h)		;a60f   ; queda a la venta
	or a			;a612
	jp z,compra_otra		;a613   ; agotada
	ld l,(ix+00ah)		;a616   ; x del objeto
	ld h,(ix+00bh)		;a619   ; x del objeto
	xor a			;a61c
	sbc hl,de		;a61d
	jp nc,compra_otra		;a61f   ; mas a la izquierda
	ld l,(ix+00ah)		;a622   ; x del objeto
	ld h,(ix+00bh)		;a625   ; x del objeto
	ld bc,00038h		;a628
	add hl,bc			;a62b
	xor a			;a62c
	sbc hl,de		;a62d
	jp c,compra_otra		;a62f   ; mas a la derecha
	ld a,(0e49fh)		;a632   ; sprite 0: y de la nave
	cp (ix+009h)		;a635   ; y del objeto
	jp nc,compra_otra		;a638   ; mas arriba
	add a,028h		;a63b
	cp (ix+009h)		;a63d   ; y del objeto
	jp c,compra_otra		;a640   ; mas abajo
	call no_llega		;a643   ; no_llega: A = 1 si no hay dinero para esta pieza
	cp 001h		;a646
	jp z,compra_otra		;a648   ; no hay dinero
	ld a,(ix+001h)		;a64b   ; objeto
	cp 00eh		;a64e
	jp nz,compra_ya		;a650   ; la nave de reserva
	inc (ix+00dh)		;a653   ; una comprada mas: cambia la subida
	ld a,(0e212h)		;a656   ; naves de reserva
	inc a			;a659   ; una nave mas
	ld (0e212h),a		;a65a   ; naves de reserva
	call reserva_pinta		;a65d   ; en el marcador
compra_ya:		; Se tiene, se paga y sube de precio
	ld c,(ix+001h)		;a660   ; objeto
	ld b,000h		;a663
	ld iy,0e215h		;a665   ; objetos que se tienen (14)
	add iy,bc		;a669
	ld (iy+000h),001h		;a66b   ; el objeto
	ld a,00fh		;a66f   ; sonido 0x0F
	call 04d39h		;a671   ; suena: Toca el sonido A guardando los registros
	call paga		;a674   ; paga: Resta el precio al dinero del que juega
	call 05621h		;a677   ; pinta_dinero: El dinero del que juega
	call sube_precio		;a67a   ; el precio nuevo
	call pinta_precio		;a67d   ; en el cartel
	inc (ix+00ch)		;a680   ; una mas
	call llega_al_tope		;a683   ; llega_al_tope: A = 1 si ya se lleva todo lo que se puede de esta pieza
	cp 001h		;a686   ; aun se puede llevar otra
	jp nz,compra_otra		;a688   ; La siguiente
	ld (ix+000h),000h		;a68b   ; agotada
	call cartel		;a68f   ; el letrero
compra_otra:		; La siguiente
	ld bc,00010h		;a692
	add ix,bc		;a695
	ld hl,0e53eh		;a697   ; contador del bucle
	inc (hl)			;a69a
	ld a,(hl)			;a69b
	cp 00ch		;a69c
	jp nz,compra_pieza		;a69e   ; compra_pieza: Una
	ret			;a6a1
reserva_pinta:		; Las naves del marcador
	push de			;a6a2
	ld a,(0e212h)		;a6a3   ; naves de reserva
	cp 007h		;a6a6
	jr c,reserva_pinta_ya		;a6a8   ; Seis como mucho
	ld a,006h		;a6aa
reserva_pinta_ya:		; Seis como mucho
	ld l,a			;a6ac
	ld h,000h		;a6ad
	add hl,hl			;a6af
	ld de,0a6c3h		;a6b0   ; Las siete listas
	add hl,de			;a6b3
	ld e,(hl)			;a6b4
	inc hl			;a6b5
	ld d,(hl)			;a6b6   ; DE = la entrada de la tabla
	ex de,hl			;a6b7
	ld de,0183ah		;a6b8
	ld bc,00006h		;a6bb
	call 0005ch		;a6be   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	pop de			;a6c1
	ret			;a6c2

; ----------------------------------------------------------------------
; DATOS reserva_dir_2: Las siete listas
;   0xa6c3..0xa6d1  (14 bytes)
DATA_reserva_dir_2:
	defw 0a6d1h,0a6d7h,0a6ddh,0a6e3h,0a6e9h,0a6efh,0a6f5h	; a6c3

; ----------------------------------------------------------------------
; DATOS reserva_2: Copia de la tabla 0x5816
;   0xa6d1..0xa6fb  (42 bytes)
DATA_reserva_2:
	defb 02fh,02fh,02fh,02fh,02fh,02fh	; a6d1
	defb 02eh,02fh,02fh,02fh,02fh,02fh	; a6d7
	defb 02eh,02eh,02fh,02fh,02fh,02fh	; a6dd
	defb 02eh,02eh,02eh,02fh,02fh,02fh	; a6e3
	defb 02eh,02eh,02eh,02eh,02fh,02fh	; a6e9
	defb 02eh,02eh,02eh,02eh,02eh,02fh	; a6ef
	defb 02eh,02eh,02eh,02eh,02eh,02eh	; a6f5

; ======================================================================
; CODIGO 0xa6fb..0xa763  (104 bytes)
; ======================================================================


cartel:		; El dibujo de la pieza, o SOLD OUT si esta agotada: dos filas de cinco letras
	push ix		;a6fb
	push de			;a6fd
	ld a,(ix+000h)		;a6fe   ; agotada?
	ld (0ec0ah),a		;a701   ; de paso
	ld l,(ix+002h)		;a704   ; donde se escribe
	ld h,(ix+003h)		;a707   ; donde se escribe
	ld bc,00083h		;a70a   ; dos filas mas abajo del titulo, tres letras a la derecha
	add hl,bc			;a70d
	push hl			;a70e
	pop ix		;a70f
	ld b,002h		;a711
	ld a,(0ec0ah)		;a713   ; de paso
	cp 000h		;a716
	jp nz,cartel_dibujo		;a718   ; Diez letras por pieza
	ld iy,0a763h		;a71b   ; SOLD OUT
	jp cartel_fila		;a71f
cartel_dibujo:		; Diez letras por pieza
	ld a,(0e53eh)		;a722   ; contador del bucle
	ld l,a			;a725
	ld h,000h		;a726
	add hl,hl			;a728
	ld d,h			;a729
	ld e,l			;a72a
	add hl,hl			;a72b
	add hl,hl			;a72c
	add hl,de			;a72d
	ld de,0a76dh		;a72e   ; Las doce piezas, dos filas de cinco letras
	add hl,de			;a731
	push hl			;a732
	pop iy		;a733
cartel_fila:		; Cinco letras
	ld a,(iy+000h)		;a735
	ld (ix+000h),a		;a738
	ld a,(iy+001h)		;a73b
	ld (ix+001h),a		;a73e
	ld a,(iy+002h)		;a741
	ld (ix+002h),a		;a744
	ld a,(iy+003h)		;a747
	ld (ix+003h),a		;a74a
	ld a,(iy+004h)		;a74d
	ld (ix+004h),a		;a750
	ld de,00040h		;a753
	add ix,de		;a756
	ld de,00005h		;a758
	add iy,de		;a75b
	djnz cartel_fila		;a75d
	pop de			;a75f
	pop ix		;a760
	ret			;a762

; ----------------------------------------------------------------------
; DATOS cartel_agotado: SOLD OUT
;   0xa763..0xa76d  (10 bytes)
DATA_cartel_agotado:
	defb 0b6h,0b7h,0b8h,0b9h,0bah	; a763
	defb 0c6h,0c7h,0c8h,0c9h,0cah	; a768

; ----------------------------------------------------------------------
; DATOS cartel_letras: Las doce piezas, dos filas de cinco letras
;   0xa76d..0xa7e5  (120 bytes)
DATA_cartel_letras:
	defb 02fh,070h,071h,072h,02fh	; a76d
	defb 02fh,080h,081h,082h,02fh	; a772
	defb 02fh,073h,074h,075h,02fh	; a777
	defb 02fh,083h,084h,085h,02fh	; a77c
	defb 02fh,076h,077h,078h,02fh	; a781
	defb 02fh,086h,087h,088h,02fh	; a786
	defb 02fh,079h,07ah,07bh,02fh	; a78b
	defb 02fh,089h,08ah,08bh,02fh	; a790
	defb 02fh,07ch,07dh,07eh,02fh	; a795
	defb 02fh,08ch,08dh,08eh,02fh	; a79a
	defb 02fh,090h,091h,092h,02fh	; a79f
	defb 02fh,0a0h,0a1h,0a2h,02fh	; a7a4
	defb 02fh,093h,094h,095h,02fh	; a7a9
	defb 02fh,0a3h,0a4h,0a5h,02fh	; a7ae
	defb 02fh,096h,097h,098h,02fh	; a7b3
	defb 02fh,0a6h,0a7h,0a8h,02fh	; a7b8
	defb 02fh,099h,09ah,09bh,02fh	; a7bd
	defb 02fh,0a9h,0aah,0abh,02fh	; a7c2
	defb 02fh,09ch,09dh,09eh,02fh	; a7c7
	defb 02fh,0ach,0adh,0aeh,02fh	; a7cc
	defb 02fh,0b0h,0b1h,0b2h,02fh	; a7d1
	defb 02fh,0c0h,0c1h,0c2h,02fh	; a7d6
	defb 02fh,0b3h,0b4h,0b5h,02fh	; a7db
	defb 02fh,0c3h,0c4h,0c5h,02fh	; a7e0

; ======================================================================
; CODIGO 0xa7e5..0xa96c  (391 bytes)
; ======================================================================


tienda_monta:		; Los sprites de la ronda se guardan; letras, colores y musica de la tienda
	ld a,001h		;a7e5
	ld (0f3ebh),a		;a7e7   ; color del borde y del fondo (BDRCLR)
	call 00062h		;a7ea   ; BIOS CHGCLR - Changes the screen colors | CHGCLR: pone el borde
	call guarda_sprites		;a7ed   ; guarda_sprites: Los 128 bytes de la ronda
	call 04318h		;a7f0   ; pantalla_limpia: Borde negro, letras a 0 y sprites fuera
	ld hl,00005h		;a7f3
	call 04308h		;a7f6   ; espera: HL cuadros parado
	ld hl,0b800h		;a7f9   ; la musica a 0xDA00
	ld de,0da00h		;a7fc   ; la musica de la ronda
	ld bc,00800h		;a7ff
	ldir		;a802   ; de HL a DE, entero
	ld hl,0a9a0h		;a804   ; las letras en los tres tercios
	ld de,00000h		;a807
	call 04311h		;a80a   ; a_vram_2k: 2048 bytes de HL a la VRAM DE
	ld hl,0a9a0h		;a80d   ; Las 256 letras de la tienda
	ld de,00800h		;a810
	call 04311h		;a813   ; a_vram_2k: 2048 bytes de HL a la VRAM DE
	ld hl,0a9a0h		;a816   ; Las 256 letras de la tienda
	ld de,01000h		;a819
	call 04311h		;a81c   ; a_vram_2k: 2048 bytes de HL a la VRAM DE
	ld de,0b1a0h		;a81f   ; y los colores
	ld hl,02000h		;a822
	call 04384h		;a825   ; colores_tiras: Colores en tiras
	ld de,0b1a0h		;a828   ; Los colores de la tienda, en tiras
	ld hl,02800h		;a82b
	call 04384h		;a82e   ; colores_tiras: Colores en tiras
	ld de,0b1a0h		;a831   ; Los colores de la tienda, en tiras
	ld hl,03000h		;a834
	call 04384h		;a837   ; colores_tiras: Colores en tiras
	ld a,002h		;a83a   ; borde verde
	ld (0f3ebh),a		;a83c   ; color del borde y del fondo (BDRCLR)
	call 00062h		;a83f   ; BIOS CHGCLR - Changes the screen colors | CHGCLR: pone el borde
	ld hl,01800h		;a842
	ld bc,00300h		;a845
	ld a,03fh		;a848   ; letra 0x3F: hueco
	call 00056h		;a84a   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	call 05502h		;a84d   ; marcador: Las dos filas de arriba
	ld a,001h		;a850   ; ya dentro
	ld (0e53ah),a		;a852   ; tienda: 0 montar, 1 dentro, 2 salir
	ld hl,00000h		;a855
	ld (0e537h),hl		;a858   ; cuenta del paso de la tienda
	ld hl,00005h		;a85b
	call 04308h		;a85e   ; espera: HL cuadros parado
	ld a,001h		;a861   ; sonido 1: la musica cargada
	call 04d39h		;a863   ; suena: Toca el sonido A guardando los registros
	ret			;a866
paga:		; Resta el precio al dinero del que juega
	push hl			;a867
	push af			;a868
	push bc			;a869
	push de			;a86a
	push ix		;a86b
	push iy		;a86d
	ld a,(0e211h)		;a86f   ; partida: 0 ninguna, 1 un jugador, 2 y 3 dos, y a quien le toca
	ld hl,0e20eh		;a872   ; el segundo jugador
	cp 003h		;a875
	jp z,paga_ya		;a877   ; En BCD
	ld hl,0e20bh		;a87a   ; dinero del jugador 1
paga_ya:		; En BCD
	ld de,0e568h		;a87d   ; suma en BCD
	ld bc,00003h		;a880
	ldir		;a883   ; de HL a DE, entero
	ld a,(0e568h)		;a885   ; suma en BCD
	sub (ix+006h)		;a888   ; precio
	daa			;a88b
	ld (0e568h),a		;a88c   ; suma en BCD
	ld a,(0e569h)		;a88f   ; suma en BCD
	sbc a,(ix+007h)		;a892   ; precio
	daa			;a895
	ld (0e569h),a		;a896   ; suma en BCD
	ld a,(0e56ah)		;a899   ; suma en BCD
	sbc a,(ix+008h)		;a89c   ; precio
	daa			;a89f
	ld (0e56ah),a		;a8a0   ; suma en BCD
	jp c,paga_fin		;a8a3   ; no llegaba: no se toca
	ex de,hl			;a8a6
	dec hl			;a8a7
	dec de			;a8a8
	ld bc,00003h		;a8a9
	lddr		;a8ac   ; apuntado
paga_fin:		; Devuelve los registros
	pop iy		;a8ae
	pop ix		;a8b0
	pop de			;a8b2
	pop bc			;a8b3
	pop af			;a8b4
	pop hl			;a8b5
	ret			;a8b6
no_llega:		; A = 1 si no hay dinero para esta pieza
	push hl			;a8b7
	push bc			;a8b8
	push de			;a8b9
	push ix		;a8ba
	push iy		;a8bc
	ld a,(0e211h)		;a8be   ; partida: 0 ninguna, 1 un jugador, 2 y 3 dos, y a quien le toca
	ld hl,0e20eh		;a8c1   ; el segundo jugador
	cp 003h		;a8c4
	jp z,no_llega_mira		;a8c6   ; De mayor a menor
	ld hl,0e20bh		;a8c9   ; dinero del jugador 1
no_llega_mira:		; De mayor a menor
	inc hl			;a8cc
	inc hl			;a8cd
	ld a,(hl)			;a8ce
	cp (ix+008h)		;a8cf   ; precio
	jp c,no_llega_no		;a8d2   ; No llega
	jp nz,no_llega_si		;a8d5   ; Llega
	dec hl			;a8d8
	ld a,(hl)			;a8d9
	cp (ix+007h)		;a8da   ; precio
	jp c,no_llega_no		;a8dd   ; No llega
	jp nz,no_llega_si		;a8e0   ; Llega
	dec hl			;a8e3
	ld a,(hl)			;a8e4
	cp (ix+006h)		;a8e5   ; precio
	jp nc,no_llega_si		;a8e8   ; Llega
no_llega_no:		; No llega
	ld a,001h		;a8eb
	jp no_llega_fin		;a8ed
no_llega_si:		; Llega
	ld a,000h		;a8f0
	jp no_llega_fin		;a8f2
no_llega_fin:		; Devuelve los registros
	pop iy		;a8f5
	pop ix		;a8f7
	pop de			;a8f9
	pop bc			;a8fa
	pop hl			;a8fb
	ret			;a8fc
sube_precio:		; El precio mas la subida, en BCD
	push af			;a8fd
	push bc			;a8fe
	ld a,(ix+006h)		;a8ff   ; precio
	add a,(ix+004h)		;a902   ; subida del precio
	daa			;a905
	ld (ix+006h),a		;a906   ; precio
	ld a,(ix+007h)		;a909   ; precio
	adc a,(ix+005h)		;a90c   ; subida del precio
	daa			;a90f
	ld (ix+007h),a		;a910   ; precio
	ld a,(ix+008h)		;a913   ; precio
	ld b,000h		;a916
	adc a,b			;a918
	daa			;a919
	ld (ix+008h),a		;a91a   ; precio
	pop bc			;a91d
	pop af			;a91e
	ret			;a91f
pinta_precio:		; El precio en su cartel, seis cifras
	push hl			;a920
	push af			;a921
	push bc			;a922
	push de			;a923
	push ix		;a924
	push iy		;a926
	push ix		;a928
	pop hl			;a92a
	ld de,00006h		;a92b   ; el precio
	add hl,de			;a92e
	ex de,hl			;a92f
	ld hl,0e556h		;a930   ; cifras de los puntos 1
	call 05716h		;a933   ; bcd_a_letras: Tres bytes BCD
	ld hl,0e556h		;a936   ; cifras de los puntos 1
	call 05732h		;a939   ; sin los ceros de delante
	ld l,(ix+002h)		;a93c   ; donde se escribe
	ld h,(ix+003h)		;a93f   ; donde se escribe
	ld de,001c3h		;a942   ; siete filas mas abajo
	add hl,de			;a945
	ex de,hl			;a946
	ld hl,0e556h		;a947   ; cifras de los puntos 1
	ld bc,00006h		;a94a
	ldir		;a94d   ; de HL a DE, entero
	pop iy		;a94f
	pop ix		;a951
	pop de			;a953
	pop bc			;a954
	pop af			;a955
	pop hl			;a956
	ret			;a957
llega_al_tope:		; A = 1 si ya se lleva todo lo que se puede de esta pieza
	ld a,(0e53eh)		;a958   ; contador del bucle
	ld l,a			;a95b
	ld h,000h		;a95c
	ld de,0a96ch		;a95e   ; Una de cada
	add hl,de			;a961
	ld a,(hl)			;a962   ; lo que dice la tabla
	cp (ix+00ch)		;a963   ; cuantos se llevan
	ld a,001h		;a966
	ret z			;a968
	ld a,000h		;a969
	ret			;a96b

; ----------------------------------------------------------------------
; DATOS pieza_tope: Una de cada; diez bombas de fuego, inteligentes o pesadas;
;   255 naves
;   0xa96c..0xa978  (12 bytes)
DATA_pieza_tope:
	defb 001h,001h,001h,001h,001h,001h,001h,001h,00ah,00ah,00ah,0ffh	; a96c  ............

; ======================================================================
; CODIGO 0xa978..0xa998  (32 bytes)
; ======================================================================


subida_nave:		; La subida del precio de la nave, segun las que se han comprado
	ld a,(0e2e2h)		;a978   ; naves compradas
	cp 004h		;a97b
	jp nc,subida_nave_no		;a97d   ; A partir de la cuarta no sube mas
	ld l,a			;a980
	ld h,000h		;a981
	add hl,hl			;a983
	ld de,0a998h		;a984   ; 7500, 15000, 25000 y 50000 en BCD, el byte alto primero
	add hl,de			;a987
	ld d,(hl)			;a988
	inc hl			;a989
	ld e,(hl)			;a98a
	jp subida_nave_pon		;a98b
subida_nave_no:		; A partir de la cuarta no sube mas
	ld de,00000h		;a98e
subida_nave_pon:		; En su ficha
	ld hl,0e2d9h		;a991   ; subida del precio de la nave
	ld (hl),e			;a994
	inc hl			;a995
	ld (hl),d			;a996
	ret			;a997

; ----------------------------------------------------------------------
; DATOS subidas_nave: 7500, 15000, 25000 y 50000 en BCD, el byte alto primero
;   0xa998..0xa9a0  (8 bytes)
DATA_subidas_nave:
	defb 007h,050h	; a998
	defb 015h,000h	; a99a
	defb 025h,000h	; a99c
	defb 050h,000h	; a99e

; ----------------------------------------------------------------------
; DATOS tienda_letras: Las 256 letras de la tienda
;   0xa9a0..0xb1a0  (2048 bytes)
DATA_tienda_letras:
	defb 015h,00ch,03ch,0b2h,0ffh,0d5h,0f8h,023h	; a9a0  ..<....#
	defb 000h,01ch,036h,063h,063h,07fh,063h,063h	; a9a8  ..6cc.cc
	defb 000h,07eh,063h,063h,07eh,063h,063h,07eh	; a9b0  .~cc~cc~
	defb 000h,01eh,033h,060h,060h,060h,033h,01eh	; a9b8  ..3```3.
	defb 000h,07ch,066h,063h,063h,063h,066h,07ch	; a9c0  .|fcccf|
	defb 000h,07fh,060h,060h,07eh,060h,060h,07fh	; a9c8  ..``~``.
	defb 000h,07fh,060h,060h,07eh,060h,060h,060h	; a9d0  ..``~```
	defb 000h,01fh,030h,060h,067h,063h,033h,01fh	; a9d8  ..0`gc3.
	defb 000h,063h,063h,063h,07fh,063h,063h,063h	; a9e0  .ccc.ccc
	defb 000h,03fh,00ch,00ch,00ch,00ch,00ch,03fh	; a9e8  .?.....?
	defb 000h,003h,003h,003h,003h,003h,063h,03eh	; a9f0  ......c>
	defb 000h,063h,066h,06ch,078h,07ch,06eh,067h	; a9f8  .cflx|ng
	defb 000h,060h,060h,060h,060h,060h,060h,07fh	; aa00  .``````.
	defb 000h,063h,077h,07fh,07fh,06bh,063h,063h	; aa08  .cw..kcc
	defb 000h,063h,073h,07bh,07fh,06fh,067h,063h	; aa10  .cs{.ogc
	defb 000h,03eh,063h,063h,063h,063h,063h,03eh	; aa18  .>ccccc>
	defb 000h,07eh,063h,063h,063h,07eh,060h,060h	; aa20  .~ccc~``
	defb 000h,03eh,063h,063h,063h,06fh,066h,03dh	; aa28  .>cccof=
	defb 000h,07eh,063h,063h,067h,07ch,06eh,067h	; aa30  .~ccg|ng
	defb 000h,03ch,066h,060h,03eh,003h,063h,03eh	; aa38  .<f`>.c>
	defb 000h,03fh,00ch,00ch,00ch,00ch,00ch,00ch	; aa40  .?......
	defb 000h,063h,063h,063h,063h,063h,063h,03eh	; aa48  .cccccc>
	defb 000h,063h,063h,063h,077h,03eh,01ch,008h	; aa50  .cccw>..
	defb 000h,063h,063h,06bh,07fh,07fh,077h,063h	; aa58  .cck..wc
	defb 000h,063h,077h,03eh,01ch,03eh,077h,063h	; aa60  .cw>.>wc
	defb 000h,033h,033h,033h,01eh,00ch,00ch,00ch	; aa68  .333....
	defb 000h,07fh,007h,00eh,01ch,038h,070h,07fh	; aa70  .....8p.
	defb 000h,01ch,026h,063h,063h,063h,032h,01ch	; aa78  ..&ccc2.
	defb 000h,00ch,01ch,00ch,00ch,00ch,00ch,03fh	; aa80  .......?
	defb 000h,03eh,063h,007h,01eh,03ch,070h,07fh	; aa88  .>c..<p.
	defb 000h,03fh,006h,00ch,01eh,003h,063h,03eh	; aa90  .?....c>
	defb 000h,00eh,01eh,036h,066h,07fh,006h,006h	; aa98  ...6f...
	defb 000h,07eh,060h,07eh,003h,003h,063h,03eh	; aaa0  .~`~..c>
	defb 000h,01eh,030h,060h,07eh,063h,063h,03eh	; aaa8  ..0`~cc>
	defb 000h,07fh,063h,006h,00ch,018h,018h,018h	; aab0  ..c.....
	defb 000h,03ch,062h,072h,03ch,04fh,043h,03eh	; aab8  .<br<OC>
	defb 000h,03eh,063h,063h,03fh,003h,006h,03ch	; aac0  .>cc?..<
	defb 000h,008h,03eh,068h,03eh,00bh,03eh,008h	; aac8  ..>h>.>.
	defb 000h,01ch,01ch,01ch,018h,018h,000h,018h	; aad0  ........
	defb 000h,00ch,018h,030h,030h,030h,018h,00ch	; aad8  ...000..
	defb 000h,018h,00ch,006h,006h,006h,00ch,018h	; aae0  ........
	defb 000h,000h,000h,000h,000h,000h,018h,018h	; aae8  ........
	defb 000h,000h,018h,018h,000h,018h,018h,000h	; aaf0  ........
	defb 000h,03eh,07fh,063h,006h,01ch,000h,01ch	; aaf8  .>.c....
	defb 03ch,042h,099h,0a1h,0a1h,099h,042h,03ch	; ab00  <B....B<
	defb 000h,036h,036h,024h,000h,000h,000h,000h	; ab08  .66$....
	defb 01ch,02eh,05fh,0ffh,0ffh,07eh,03ch,000h	; ab10  .._..~<.
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ab18  ........
	defb 000h,000h,000h,000h,000h,001h,003h,007h	; ab20  ........
	defb 000h,000h,000h,000h,000h,080h,0c0h,0e0h	; ab28  ........
	defb 007h,003h,001h,000h,000h,000h,000h,000h	; ab30  ........
	defb 0e0h,0c0h,080h,000h,000h,000h,000h,000h	; ab38  ........
	defb 0e7h,0c3h,081h,000h,000h,000h,000h,000h	; ab40  ........
	defb 000h,000h,000h,000h,000h,081h,0c3h,0e7h	; ab48  ........
	defb 000h,000h,000h,000h,000h,0ffh,0ffh,0ffh	; ab50  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; ab58  ........
	defb 0ffh,0ffh,0ffh,000h,000h,000h,000h,000h	; ab60  ........
	defb 007h,007h,007h,007h,007h,007h,007h,007h	; ab68  ........
	defb 0e7h,0e7h,0e7h,0e7h,0e7h,0e7h,0e7h,0e7h	; ab70  ........
	defb 0ffh,0ffh,0ffh,000h,000h,0ffh,0ffh,0ffh	; ab78  ........
	defb 007h,003h,001h,000h,000h,001h,003h,007h	; ab80  ........
	defb 0e0h,0c0h,080h,000h,000h,080h,0c0h,0e0h	; ab88  ........
	defb 0e7h,0c3h,081h,000h,000h,081h,0c3h,0e7h	; ab90  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; ab98  ........
	defb 000h,01ch,036h,063h,063h,07fh,063h,063h	; aba0  ..6cc.cc
	defb 000h,07eh,063h,063h,07eh,063h,063h,07eh	; aba8  .~cc~cc~
	defb 000h,01eh,033h,060h,060h,060h,033h,01eh	; abb0  ..3```3.
	defb 000h,07ch,066h,063h,063h,063h,066h,07ch	; abb8  .|fcccf|
	defb 000h,07fh,060h,060h,07eh,060h,060h,07fh	; abc0  ..``~``.
	defb 000h,07fh,060h,060h,07eh,060h,060h,060h	; abc8  ..``~```
	defb 000h,01fh,030h,060h,067h,063h,033h,01fh	; abd0  ..0`gc3.
	defb 000h,063h,063h,063h,07fh,063h,063h,063h	; abd8  .ccc.ccc
	defb 000h,03fh,00ch,00ch,00ch,00ch,00ch,03fh	; abe0  .?.....?
	defb 000h,003h,003h,003h,003h,003h,063h,03eh	; abe8  ......c>
	defb 000h,063h,066h,06ch,078h,07ch,06eh,067h	; abf0  .cflx|ng
	defb 000h,060h,060h,060h,060h,060h,060h,07fh	; abf8  .``````.
	defb 000h,063h,077h,07fh,07fh,06bh,063h,063h	; ac00  .cw..kcc
	defb 000h,063h,073h,07bh,07fh,06fh,067h,063h	; ac08  .cs{.ogc
	defb 000h,03eh,063h,063h,063h,063h,063h,03eh	; ac10  .>ccccc>
	defb 000h,07eh,063h,063h,063h,07eh,060h,060h	; ac18  .~ccc~``
	defb 000h,03eh,063h,063h,063h,06fh,066h,03dh	; ac20  .>cccof=
	defb 000h,07eh,063h,063h,067h,07ch,06eh,067h	; ac28  .~ccg|ng
	defb 000h,03ch,066h,060h,03eh,003h,063h,03eh	; ac30  .<f`>.c>
	defb 000h,03fh,00ch,00ch,00ch,00ch,00ch,00ch	; ac38  .?......
	defb 000h,063h,063h,063h,063h,063h,063h,03eh	; ac40  .cccccc>
	defb 000h,063h,063h,063h,077h,03eh,01ch,008h	; ac48  .cccw>..
	defb 000h,063h,063h,06bh,07fh,07fh,077h,063h	; ac50  .cck..wc
	defb 000h,063h,077h,03eh,01ch,03eh,077h,063h	; ac58  .cw>.>wc
	defb 000h,033h,033h,033h,01eh,00ch,00ch,00ch	; ac60  .333....
	defb 000h,07fh,007h,00eh,01ch,038h,070h,07fh	; ac68  .....8p.
	defb 000h,01ch,026h,063h,063h,063h,032h,01ch	; ac70  ..&ccc2.
	defb 000h,00ch,01ch,00ch,00ch,00ch,00ch,03fh	; ac78  .......?
	defb 000h,03eh,063h,007h,01eh,03ch,070h,07fh	; ac80  .>c..<p.
	defb 000h,03fh,006h,00ch,01eh,003h,063h,03eh	; ac88  .?....c>
	defb 000h,00eh,01eh,036h,066h,07fh,006h,006h	; ac90  ...6f...
	defb 000h,07eh,060h,07eh,003h,003h,063h,03eh	; ac98  .~`~..c>
	defb 000h,01eh,030h,060h,07eh,063h,063h,03eh	; aca0  ..0`~cc>
	defb 000h,07fh,063h,006h,00ch,018h,018h,018h	; aca8  ..c.....
	defb 000h,03ch,062h,072h,03ch,04fh,043h,03eh	; acb0  .<br<OC>
	defb 000h,03eh,063h,063h,03fh,003h,006h,03ch	; acb8  .>cc?..<
	defb 000h,008h,03eh,068h,03eh,00bh,03eh,008h	; acc0  ..>h>.>.
	defb 000h,01ch,01ch,01ch,018h,018h,000h,018h	; acc8  ........
	defb 000h,00ch,018h,030h,030h,030h,018h,00ch	; acd0  ...000..
	defb 000h,018h,00ch,006h,006h,006h,00ch,018h	; acd8  ........
	defb 000h,000h,000h,000h,000h,000h,018h,018h	; ace0  ........
	defb 000h,000h,018h,018h,000h,018h,018h,000h	; ace8  ........
	defb 000h,03eh,07fh,063h,006h,01ch,000h,01ch	; acf0  .>.c....
	defb 03ch,042h,099h,0a1h,0a1h,099h,042h,03ch	; acf8  <B....B<
	defb 000h,036h,036h,024h,000h,000h,000h,000h	; ad00  .66$....
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; ad08  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; ad10  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; ad18  ........
	defb 000h,000h,000h,000h,001h,00eh,033h,064h	; ad20  ......3d
	defb 000h,000h,007h,03fh,0d2h,092h,06dh,092h	; ad28  ...?..m.
	defb 000h,0f0h,00ch,0e2h,079h,045h,085h,045h	; ad30  ....yE.E
	defb 000h,000h,001h,002h,03fh,04ah,097h,095h	; ad38  ....?J..
	defb 000h,000h,0f8h,014h,0ffh,004h,0f8h,058h	; ad40  .......X
	defb 000h,000h,000h,0fch,00eh,012h,027h,029h	; ad48  ......')
	defb 000h,000h,000h,003h,004h,00fh,035h,04bh	; ad50  ......5K
	defb 000h,07fh,08ah,08ah,0e5h,09fh,021h,0feh	; ad58  ......!.
	defb 000h,000h,000h,000h,000h,0c0h,03ch,046h	; ad60  ......<F
	defb 000h,000h,01eh,025h,049h,091h,092h,092h	; ad68  ...%I...
	defb 000h,000h,007h,00fh,0f0h,028h,047h,048h	; ad70  .....(GH
	defb 000h,000h,0f0h,048h,028h,07eh,095h,075h	; ad78  ...H(~.u
	defb 000h,000h,000h,003h,004h,035h,048h,091h	; ad80  .....5H.
	defb 000h,000h,000h,080h,070h,0ceh,095h,0e8h	; ad88  ....p...
	defb 000h,000h,000h,000h,000h,020h,05eh,0b1h	; ad90  ..... ^.
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; ad98  ........
	defb 089h,0afh,051h,02ah,01dh,007h,000h,000h	; ada0  ..Q*....
	defb 024h,024h,0dbh,022h,054h,0dfh,0fch,000h	; ada8  $$."T...
	defb 092h,0e2h,024h,042h,061h,09eh,000h,000h	; adb0  ..$Ba...
	defb 097h,094h,04ah,03fh,004h,003h,000h,000h	; adb8  ..J?....
	defb 0f8h,008h,004h,0ffh,014h,0fch,000h,000h	; adc0  ........
	defb 029h,027h,012h,00eh,0fch,000h,000h,000h	; adc8  )'......
	defb 088h,0a8h,08bh,04ah,035h,00fh,000h,000h	; add0  ...J5...
	defb 000h,000h,0eeh,02ah,015h,0ffh,000h,000h	; add8  ...*....
	defb 089h,0a9h,08dh,046h,03ch,0c0h,000h,000h	; ade0  ...F<...
	defb 092h,092h,091h,049h,025h,01eh,000h,000h	; ade8  ...I%...
	defb 048h,047h,028h,0f0h,00fh,007h,007h,000h	; adf0  HG(.....
	defb 015h,095h,0eeh,048h,0f0h,000h,000h,000h	; adf8  ...H....
	defb 095h,09ah,04dh,036h,001h,000h,000h,000h	; ae00  ..M6....
	defb 008h,088h,005h,00eh,0f0h,000h,000h,000h	; ae08  ........
	defb 0a5h,0b1h,05eh,020h,000h,000h,000h,000h	; ae10  ..^ ....
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; ae18  ........
	defb 000h,000h,000h,000h,001h,036h,04bh,090h	; ae20  .....6K.
	defb 000h,000h,000h,0f8h,004h,0feh,005h,078h	; ae28  .......x
	defb 000h,000h,000h,004h,00ah,01ah,071h,091h	; ae30  ......q.
	defb 000h,000h,000h,000h,001h,036h,04bh,090h	; ae38  .....6K.
	defb 000h,000h,000h,0ffh,033h,0ffh,012h,0e5h	; ae40  ....3...
	defb 000h,000h,000h,00ch,092h,025h,0d1h,0c5h	; ae48  .....%..
	defb 000h,000h,000h,00eh,01fh,01bh,035h,02ah	; ae50  ......5*
	defb 000h,000h,000h,000h,000h,000h,081h,081h	; ae58  ........
	defb 000h,000h,000h,070h,0d8h,0a8h,0dch,0ach	; ae60  ...p....
	defb 000h,000h,000h,07fh,07fh,03eh,00ch,07ch	; ae68  .....>.|
	defb 000h,000h,000h,015h,0aah,0f5h,0eah,0f5h	; ae70  ........
	defb 000h,000h,000h,0e0h,0f8h,0fch,0eeh,0f6h	; ae78  ........
	defb 000h,000h,000h,03fh,03fh,01fh,07fh,0f0h	; ae80  ...??...
	defb 000h,000h,000h,0f8h,078h,0b0h,0ffh,000h	; ae88  ....x...
	defb 000h,000h,000h,000h,000h,000h,0feh,0c1h	; ae90  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; ae98  ........
	defb 095h,09ah,04dh,036h,001h,000h,000h,000h	; aea0  ..M6....
	defb 088h,0f8h,005h,0feh,0f8h,0f0h,000h,000h	; aea8  ........
	defb 091h,091h,071h,01ah,00ah,004h,000h,000h	; aeb0  ..q.....
	defb 095h,09ah,04dh,036h,001h,000h,000h,000h	; aeb8  ..M6....
	defb 005h,08dh,0f6h,014h,0f8h,000h,000h,000h	; aec0  ........
	defb 0d1h,0c5h,0d1h,025h,012h,00ch,000h,000h	; aec8  ...%....
	defb 020h,064h,0e4h,0e4h,0ffh,0c4h,000h,000h	; aed0   d......
	defb 081h,0c3h,0e7h,0e7h,0e7h,066h,000h,000h	; aed8  .....f..
	defb 004h,026h,027h,027h,0ffh,023h,000h,000h	; aee0  .&''.#..
	defb 07fh,07ch,00ch,03eh,07fh,07fh,000h,000h	; aee8  .|.>....
	defb 0eah,0f5h,0eah,0f5h,0aah,015h,000h,000h	; aef0  ........
	defb 0f6h,0feh,0feh,0fch,0f8h,0e0h,000h,000h	; aef8  ........
	defb 03fh,0f0h,07fh,01fh,03fh,03fh,000h,000h	; af00  ?...??..
	defb 0f0h,000h,0ffh,0b0h,078h,0f8h,000h,000h	; af08  ....x...
	defb 0c1h,0c1h,0feh,000h,000h,000h,000h,000h	; af10  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; af18  ........
	defb 000h,000h,000h,000h,001h,003h,006h,005h	; af20  ........
	defb 000h,03ch,07eh,066h,0ffh,0ffh,0ffh,047h	; af28  .<~f...G
	defb 000h,000h,000h,000h,080h,0c0h,0e0h,0e0h	; af30  ........
	defb 000h,000h,003h,00fh,01fh,03fh,03fh,07fh	; af38  .....??.
	defb 000h,000h,0fch,0bfh,0b9h,0beh,0bfh,0dfh	; af40  ........
	defb 000h,000h,000h,080h,0e0h,070h,0f8h,0fch	; af48  .....p..
	defb 000h,07fh,040h,040h,04ch,052h,052h,048h	; af50  ..@@LRRH
	defb 000h,0ffh,000h,000h,064h,094h,094h,094h	; af58  ....d...
	defb 000h,0ffh,000h,000h,070h,048h,048h,048h	; af60  ....pHHH
	defb 000h,0ffh,000h,000h,064h,094h,094h,094h	; af68  ....d...
	defb 000h,0feh,002h,002h,0bah,092h,092h,092h	; af70  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; af78  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; af80  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; af88  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; af90  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; af98  ........
	defb 00dh,00fh,01fh,01fh,00fh,007h,000h,000h	; afa0  ........
	defb 05dh,044h,055h,044h,0ffh,0ffh,000h,000h	; afa8  ]DUD....
	defb 0f0h,0f0h,0f8h,0f8h,0f0h,0e0h,000h,000h	; afb0  ........
	defb 07fh,07fh,07fh,03fh,01fh,007h,000h,000h	; afb8  ...?....
	defb 0f7h,0f8h,01fh,03fh,07fh,0ffh,000h,000h	; afc0  ...?....
	defb 0feh,0feh,0fch,0f8h,0e0h,080h,000h,000h	; afc8  ........
	defb 044h,052h,052h,04ch,040h,040h,07fh,000h	; afd0  DRRL@@..
	defb 094h,094h,094h,067h,000h,000h,0ffh,000h	; afd8  ...g....
	defb 048h,048h,048h,070h,000h,000h,0ffh,000h	; afe0  HHHp....
	defb 094h,094h,094h,063h,000h,000h,0ffh,000h	; afe8  ...c....
	defb 092h,092h,092h,012h,002h,002h,0feh,000h	; aff0  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; aff8  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b000  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b008  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b010  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b018  ........
	defb 000h,01ch,036h,063h,063h,07fh,063h,063h	; b020  ..6cc.cc
	defb 000h,07eh,063h,063h,07eh,063h,063h,07eh	; b028  .~cc~cc~
	defb 000h,01eh,033h,060h,060h,060h,033h,01eh	; b030  ..3```3.
	defb 000h,07ch,066h,063h,063h,063h,066h,07ch	; b038  .|fcccf|
	defb 000h,07fh,060h,060h,07eh,060h,060h,07fh	; b040  ..``~``.
	defb 000h,07fh,060h,060h,07eh,060h,060h,060h	; b048  ..``~```
	defb 000h,01fh,030h,060h,067h,063h,033h,01fh	; b050  ..0`gc3.
	defb 000h,063h,063h,063h,07fh,063h,063h,063h	; b058  .ccc.ccc
	defb 000h,03fh,00ch,00ch,00ch,00ch,00ch,03fh	; b060  .?.....?
	defb 000h,003h,003h,003h,003h,003h,063h,03eh	; b068  ......c>
	defb 000h,063h,066h,06ch,078h,07ch,06eh,067h	; b070  .cflx|ng
	defb 000h,060h,060h,060h,060h,060h,060h,07fh	; b078  .``````.
	defb 000h,063h,077h,07fh,07fh,06bh,063h,063h	; b080  .cw..kcc
	defb 000h,063h,073h,07bh,07fh,06fh,067h,063h	; b088  .cs{.ogc
	defb 000h,03eh,063h,063h,063h,063h,063h,03eh	; b090  .>ccccc>
	defb 000h,07eh,063h,063h,063h,07eh,060h,060h	; b098  .~ccc~``
	defb 000h,03eh,063h,063h,063h,06fh,066h,03dh	; b0a0  .>cccof=
	defb 000h,07eh,063h,063h,067h,07ch,06eh,067h	; b0a8  .~ccg|ng
	defb 000h,03ch,066h,060h,03eh,003h,063h,03eh	; b0b0  .<f`>.c>
	defb 000h,03fh,00ch,00ch,00ch,00ch,00ch,00ch	; b0b8  .?......
	defb 000h,063h,063h,063h,063h,063h,063h,03eh	; b0c0  .cccccc>
	defb 000h,063h,063h,063h,077h,03eh,01ch,008h	; b0c8  .cccw>..
	defb 000h,063h,063h,06bh,07fh,07fh,077h,063h	; b0d0  .cck..wc
	defb 000h,063h,077h,03eh,01ch,03eh,077h,063h	; b0d8  .cw>.>wc
	defb 000h,033h,033h,033h,01eh,00ch,00ch,00ch	; b0e0  .333....
	defb 000h,07fh,007h,00eh,01ch,038h,070h,07fh	; b0e8  .....8p.
	defb 000h,01ch,026h,063h,063h,063h,032h,01ch	; b0f0  ..&ccc2.
	defb 000h,00ch,01ch,00ch,00ch,00ch,00ch,03fh	; b0f8  .......?
	defb 000h,03eh,063h,007h,01eh,03ch,070h,07fh	; b100  .>c..<p.
	defb 000h,03fh,006h,00ch,01eh,003h,063h,03eh	; b108  .?....c>
	defb 000h,00eh,01eh,036h,066h,07fh,006h,006h	; b110  ...6f...
	defb 000h,07eh,060h,07eh,003h,003h,063h,03eh	; b118  .~`~..c>
	defb 000h,01eh,030h,060h,07eh,063h,063h,03eh	; b120  ..0`~cc>
	defb 000h,07fh,063h,006h,00ch,018h,018h,018h	; b128  ..c.....
	defb 000h,03ch,062h,072h,03ch,04fh,043h,03eh	; b130  .<br<OC>
	defb 000h,03eh,063h,063h,03fh,003h,006h,03ch	; b138  .>cc?..<
	defb 000h,008h,03eh,068h,03eh,00bh,03eh,008h	; b140  ..>h>.>.
	defb 000h,01ch,01ch,01ch,018h,018h,000h,018h	; b148  ........
	defb 000h,00ch,018h,030h,030h,030h,018h,00ch	; b150  ...000..
	defb 000h,018h,00ch,006h,006h,006h,00ch,018h	; b158  ........
	defb 000h,000h,000h,000h,000h,000h,018h,018h	; b160  ........
	defb 000h,000h,018h,018h,000h,018h,018h,000h	; b168  ........
	defb 000h,03eh,07fh,063h,006h,01ch,000h,01ch	; b170  .>.c....
	defb 03ch,042h,099h,0a1h,0a1h,099h,042h,03ch	; b178  <B....B<
	defb 000h,036h,036h,024h,000h,000h,000h,000h	; b180  .66$....
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b188  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b190  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b198  ........

; ----------------------------------------------------------------------
; DATOS tienda_colores: Los colores de la tienda, en tiras
;   0xb1a0..0xb360  (448 bytes)
DATA_tienda_colores:
	defb 011h,008h,01fh,0ffh,01fh,069h,07fh,004h,03fh,004h,0f2h,080h,02fh,008h,08fh,0ffh	; b1a0  .....i..?.../...
	defb 08fh,069h,011h,018h,01fh,01dh,017h,002h,015h,001h,01fh,005h,017h,002h,01ah,001h	; b1b0  .i..............
	defb 01fh,005h,017h,002h,015h,001h,01fh,007h,017h,001h,01fh,002h,01eh,003h,018h,002h	; b1c0  ................
	defb 017h,001h,01fh,007h,017h,001h,01fh,005h,017h,002h,015h,001h,01fh,002h,08fh,002h	; b1d0  ................
	defb 018h,001h,08fh,001h,017h,002h,01fh,005h,08fh,001h,017h,002h,01fh,006h,017h,001h	; b1e0  ................
	defb 015h,001h,01fh,006h,018h,001h,017h,001h,01fh,007h,017h,001h,011h,008h,01fh,018h	; b1f0  ................
	defb 015h,001h,017h,002h,01fh,005h,015h,001h,017h,002h,01fh,005h,015h,001h,017h,002h	; b200  ................
	defb 01fh,005h,015h,001h,017h,002h,01fh,005h,015h,001h,017h,002h,018h,002h,01fh,003h	; b210  ................
	defb 015h,001h,017h,002h,01fh,005h,015h,001h,017h,002h,01fh,005h,015h,001h,017h,001h	; b220  ................
	defb 07ah,001h,01ah,001h,0afh,002h,01fh,002h,015h,001h,017h,001h,0a4h,001h,01ah,001h	; b230  z...............
	defb 01fh,004h,015h,001h,01ah,001h,017h,001h,01fh,005h,015h,001h,017h,002h,01fh,005h	; b240  ................
	defb 018h,001h,017h,001h,01fh,006h,011h,008h,01fh,006h,017h,001h,01ah,001h,01fh,006h	; b250  ................
	defb 017h,002h,01fh,006h,017h,001h,015h,001h,01fh,006h,017h,001h,012h,001h,01fh,004h	; b260  ................
	defb 08fh,001h,01fh,001h,017h,002h,01fh,006h,017h,001h,087h,001h,07fh,018h,01fh,003h	; b270  ................
	defb 08fh,004h,087h,001h,05fh,004h,058h,001h,05ah,001h,052h,002h,04fh,008h,01fh,003h	; b280  ...._.X.Z.R.O...
	defb 05fh,003h,01fh,001h,04fh,001h,01fh,003h,05fh,003h,01fh,009h,048h,001h,011h,008h	; b290  _...O..._...H...
	defb 01ah,002h,017h,001h,01fh,005h,018h,001h,017h,001h,01fh,001h,05fh,003h,01fh,002h	; b2a0  ............_...
	defb 015h,002h,017h,001h,01fh,005h,012h,001h,01ah,001h,017h,001h,01fh,005h,015h,001h	; b2b0  ................
	defb 017h,001h,01fh,006h,087h,002h,017h,001h,01fh,005h,08fh,002h,087h,003h,08fh,001h	; b2c0  ................
	defb 01fh,002h,08fh,006h,01fh,002h,08fh,002h,087h,003h,08fh,001h,01fh,003h,087h,001h	; b2d0  ................
	defb 08fh,004h,01fh,002h,078h,001h,052h,002h,05ah,001h,058h,001h,05fh,003h,04fh,008h	; b2e0  ....x.R.Z.X._.O.
	defb 054h,001h,04fh,001h,01fh,001h,05fh,003h,01fh,002h,05fh,001h,01fh,002h,05fh,003h	; b2f0  T.O..._..._..._.
	defb 01fh,002h,048h,002h,01fh,006h,011h,008h,04fh,00eh,04ah,002h,04fh,008h,08fh,008h	; b300  ..H.....O.J.O...
	defb 05fh,002h,05ah,006h,05fh,008h,085h,001h,08ah,007h,085h,001h,08ah,007h,085h,001h	; b310  _.Z._...........
	defb 08ah,007h,085h,001h,08ah,007h,085h,001h,08ah,007h,011h,028h,04fh,008h,04ah,005h	; b320  ...........(O.J.
	defb 04fh,00bh,08fh,008h,05ah,001h,08ah,001h,028h,004h,02fh,002h,05fh,001h,0afh,001h	; b330  O...Z...(./._...
	defb 02fh,006h,08ah,007h,085h,001h,08ah,007h,085h,001h,08ah,007h,085h,001h,08ah,007h	; b340  /...............
	defb 085h,001h,08ah,007h,085h,001h,011h,028h,012h,0ffh,012h,069h,011h,019h,000h,000h	; b350  .......(...i....

; ----------------------------------------------------------------------
; DATOS resto_tienda: Sin lector: relleno
;   0xb360..0xb800  (1184 bytes)
DATA_resto_tienda:
	defb 000h,000h,000h,000h,000h,000h,013h,009h,003h,000h,002h,019h,000h,000h,000h,000h	; b360  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b370  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b380  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b390  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,013h,019h,015h,015h	; b3a0  ................
	defb 014h,001h,000h,003h,019h,001h,00eh,000h,01eh,01bh,000h,000h,000h,000h,000h,000h	; b3b0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b3c0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b3d0  ................
	defb 000h,000h,000h,000h,004h,009h,012h,005h,003h,014h,005h,004h,000h,002h,019h,000h	; b3e0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b3f0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b400  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b410  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,00dh,012h,029h,000h	; b420  ..............).
	defb 00bh,015h,00dh,001h,002h,005h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b430  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b440  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b450  ................
	defb 000h,000h,000h,000h,013h,010h,005h,003h,009h,001h,00ch,000h,014h,008h,001h,00eh	; b460  ................
	defb 00bh,013h,000h,014h,00fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b470  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b480  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b490  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,014h,001h,003h,00bh	; b4a0  ................
	defb 019h,000h,003h,019h,001h,00eh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b4b0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b4c0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b4d0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,014h,001h,00bh,005h	; b4e0  ................
	defb 003h,019h,001h,00eh,000h,00dh,001h,00eh,000h,000h,000h,000h,000h,000h,000h,000h	; b4f0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b500  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b510  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,00eh,001h,00bh,001h	; b520  ................
	defb 00bh,00fh,008h,01ah,009h,029h,010h,029h,003h,012h,005h,005h,010h,026h,02ch,000h	; b530  .....).).....&,.
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b540  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b550  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h,015h,00bh,009h	; b560  ................
	defb 00dh,009h,000h,010h,001h,010h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b570  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b580  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b590  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b5a0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b5b0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b5c0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b5d0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b5e0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b5f0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b600  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b610  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b620  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b630  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b640  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b650  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b660  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b670  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b680  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b690  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b6a0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b6b0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b6c0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b6d0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b6e0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b6f0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b700  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b710  ................
	defb 000h,000h,000h,000h,010h,012h,00fh,004h,015h,003h,005h,004h,000h,002h,019h,000h	; b720  ................
	defb 0b0h,0b1h,0c0h,0c1h,000h,030h,031h,032h,033h,0f4h,000h,0f0h,0f1h,0f2h,0f3h,000h	; b730  .....0123.......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b740  ................
	defb 000h,000h,000h,000h,000h,0e0h,0e1h,0e2h,0d2h,000h,000h,000h,000h,000h,000h,000h	; b750  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b760  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b770  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b780  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b790  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b7a0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b7b0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b7c0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b7d0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b7e0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b7f0  ................

; ----------------------------------------------------------------------
; DATOS musica_tienda: 6 cuadros por nota y la curva de volumen de A, B y C
;   0xb800..0xb804  (4 bytes)

; ----------------------------------------------------------------------
; ===== MUSICA: LA TIENDA =====
; ----------------------------------------------------------------------
DATA_musica_tienda:
	defb 006h,004h,001h,002h	; b800

; ----------------------------------------------------------------------
; DATOS listas_tienda: Listas de patrones de 34 en 34: A, su vuelta, B, su
;   vuelta, C y su vuelta. Un byte que no se lee, los patrones y 0xFE (vuelve)
;   o 0xFF (acaba)
;   0xb804..0xb8d0  (204 bytes)
DATA_listas_tienda:
	defb 000h,001h,001h,001h,001h,002h,003h,001h,001h,001h,001h,002h,004h,005h,005h,005h,005h,006h,004h,005h,005h,005h,005h,006h,003h,0feh,000h,000h,000h,000h,000h,000h,000h,000h	; b804  ..................................
	defb 000h,001h,001h,001h,001h,002h,003h,001h,001h,001h,001h,002h,004h,005h,005h,005h,005h,006h,004h,005h,005h,005h,005h,006h,003h,0feh,059h,02bh,0afh,032h,02fh,03dh,0c3h,059h	; b826  ..........................Y+.2/=.Y
	defb 000h,001h,001h,001h,001h,002h,003h,001h,001h,001h,001h,002h,003h,001h,001h,001h,001h,004h,003h,001h,001h,001h,001h,004h,003h,003h,0c2h,03ah,02bh,07eh,0f6h,040h,077h,0f1h	; b848  ...........................:+~.@w.
	defb 000h,001h,001h,001h,001h,002h,003h,001h,001h,001h,001h,002h,003h,001h,001h,001h,001h,004h,003h,001h,001h,001h,001h,004h,003h,003h,0afh,032h,02eh,03dh,0c3h,040h,00bh,03eh	; b86a  ...........................2.=.@.>
	defb 000h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,059h,02bh,07dh,032h,08dh,040h,032h,02ah	; b88c  ..........................Y+}2.@2*
	defb 000h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,028h,0afh,032h,0f2h,03ch,07ah,0b7h,0c2h	; b8ae  ..........................(.2.<z..

; ----------------------------------------------------------------------
; DATOS canal_a_tienda: Patrones 1 a 6 del canal A: un byte que no se lee, 16
;   notas (periodo fino y grueso; 6, sigue) y 7
;   0xb8d0..0xb99c  (204 bytes)
DATA_canal_a_tienda:
	defb 000h,01ch,001h,006h,01ch,001h,006h,0e1h,000h,006h,0e1h,000h,0d4h,000h,006h,0d4h,000h,006h,0d4h,000h,0bdh,000h,006h,006h,006h,007h,0c3h,034h,01bh,0cdh,0c4h,028h,07ah,0b7h	; b8d0  ...........................4...(z.
	defb 000h,0d4h,000h,006h,006h,006h,006h,006h,006h,006h,0fdh,000h,006h,006h,006h,006h,006h,006h,006h,007h,03eh,0feh,020h,0c2h,0e1h,02bh,07bh,032h,032h,03dh,0cdh,02bh,019h,0cdh	; b8f2  ....................>. ..+{22=.+..
	defb 000h,0eeh,000h,006h,006h,006h,0fdh,000h,006h,006h,006h,01ch,001h,006h,006h,006h,03fh,001h,006h,02dh,001h,006h,007h,03eh,007h,021h,0e3h,03dh,077h,023h,022h,03fh,03dh,03ah	; b914  ................?..-...>.!.=w#"?=:
	defb 000h,0eeh,000h,006h,006h,006h,0fdh,000h,006h,006h,006h,01ch,001h,006h,006h,006h,09fh,000h,006h,096h,000h,006h,007h,0c8h,00bh,02ah,046h,03dh,02bh,0cdh,071h,04eh,0b7h,0cah	; b936  .........................*F=+.qN..
	defb 000h,08dh,000h,006h,08dh,000h,006h,070h,000h,006h,070h,000h,069h,000h,006h,069h,000h,006h,069h,000h,05eh,000h,006h,006h,006h,007h,0cdh,0c8h,00bh,0feh,028h,0c2h,09dh,004h	; b958  .......p..p.i..i..i.^.........(...
	defb 000h,0d4h,000h,006h,006h,006h,006h,006h,006h,006h,0d4h,000h,006h,006h,006h,006h,006h,006h,006h,007h,029h,00bh,0feh,029h,0c2h,09dh,004h,0cdh,040h,00bh,03ah,0ech,03ch,0b7h	; b97a  ....................)..)....@.:.<.

; ----------------------------------------------------------------------
; DATOS resto_a_tienda: Los patrones 7 a 25 no estan en ninguna lista: relleno
;   0xb99c..0xbc22  (646 bytes)
DATA_resto_a_tienda:
	defb 0c0h,03ah,0e9h,03dh,0feh,006h,0dah,078h,02ch,03eh,006h,011h,0eah,03dh,021h,05dh,03fh,047h,07eh,0b7h,0c2h,0b5h,004h,01ah,077h,023h,013h,005h,0c2h,084h,02ch,070h,0c9h,0cdh	; b99c  .:.=...x,>...=!]?G~.....w#....,p..
	defb 0d4h,02ch,0cdh,0c8h,00bh,0feh,02fh,0c2h,09dh,004h,0cdh,055h,00bh,0c4h,0cch,02ch,0feh,02fh,0c2h,09dh,004h,0cdh,040h,00bh,0cdh,0fch,00ch,023h,07eh,0e6h,0d0h,0c2h,0b5h,004h	; b9be  .,..../....U...,./....@....#~.....
	defb 0e5h,07eh,0f6h,024h,077h,0cdh,032h,027h,0e1h,02bh,022h,0dah,03dh,03eh,003h,032h,0d1h,03dh,021h,000h,000h,022h,0d2h,03dh,0c3h,0b1h,026h,0f5h,03eh,001h,032h,0e9h,03dh,0f1h	; b9e0  .~.$w.2'.+".=>.2.=!..".=..&.>.2.=.
	defb 0c9h,03ah,0e4h,03dh,0b7h,0c8h,0c1h,0c3h,0c7h,004h,011h,080h,000h,0cdh,055h,00bh,0c2h,006h,02dh,0f5h,0b7h,0d5h,0cdh,0fch,00ch,0cdh,015h,02dh,0d1h,07eh,0b2h,077h,023h,07eh	; ba02  .:.=..........U...-........-.~.w#~
	defb 0e6h,064h,0c2h,00ch,02dh,07eh,0e6h,003h,0b3h,077h,0f1h,0feh,02ch,0cah,0e0h,02ch,0c9h,0cdh,09dh,004h,0c3h,000h,02dh,0f6h,010h,077h,0cdh,0b5h,004h,0c3h,0ffh,02ch,07eh,0e6h	; ba24  .d..-~...w..,..,......-..w.....,~.
	defb 07fh,0feh,042h,0d8h,0afh,077h,0e5h,0afh,023h,077h,023h,077h,023h,077h,0e1h,0c9h,0cdh,055h,00bh,0cdh,015h,005h,07eh,087h,0d4h,0c1h,004h,023h,07eh,0feh,010h,0cah,03eh,02dh	; ba46  ..B..w..#w#w#w...U....~....#~...>-
	defb 0feh,00fh,0c4h,0c1h,004h,011h,080h,004h,0c3h,0e0h,02ch,022h,043h,03dh,0cdh,06dh,02dh,03ah,011h,03eh,032h,031h,03dh,0feh,055h,0c8h,078h,0e6h,080h,0c2h,0afh,004h,078h,0f6h	; ba68  ..........,"C=.m-:.>21=.U.x.....x.
	defb 020h,032h,030h,03dh,02ah,043h,03dh,022h,03fh,03dh,0cdh,0dbh,00dh,0ebh,078h,0c3h,034h,01bh,0cdh,083h,020h,03ah,0c2h,03eh,0b7h,0c8h,0c3h,0cdh,004h,022h,043h,03dh,07eh,0f6h	; ba8a   20=*C="?=....x.4... :.>....."C=~.
	defb 080h,077h,07ch,032h,031h,03dh,0cdh,06dh,02dh,078h,0e6h,080h,0c2h,0afh,004h,02ah,043h,03dh,0cdh,015h,02dh,023h,07eh,0e6h,094h,0c2h,0b5h,004h,07eh,0e6h,040h,0b0h,0f6h,020h	; baac  .w|21=.m-x.....*C=..-#~.....~.@..
	defb 077h,023h,073h,023h,072h,023h,0d5h,0ebh,02ah,0deh,03dh,0ebh,073h,023h,072h,0e1h,0c3h,034h,01bh,0f5h,0cdh,0b8h,04bh,03ah,0fah,03fh,0b7h,0c4h,077h,02fh,03ah,0f3h,03ch,0b7h	; bace  w#s#r#..*.=.s#r..4....K:.?..w/:.<.
	defb 0c4h,0a8h,02fh,0f1h,021h,0ech,03ch,034h,07eh,03dh,0c2h,05ah,02eh,021h,05dh,03fh,07eh,0b7h,0c2h,0e2h,02dh,021h,031h,03eh,07eh,0b7h,0c2h,0e2h,02dh,021h,0d5h,040h,023h,001h	; baf0  ../.!.<4~=.Z.!]?~...-!1>~...-!.@#.
	defb 006h,000h,011h,05dh,03fh,07eh,023h,0feh,020h,0cah,004h,02eh,0feh,009h,0cah,004h,02eh,0b7h,0cah,004h,02eh,0feh,00dh,0cah,004h,02eh,012h,013h,004h,00dh,0c2h,0e8h,02dh,021h	; bb12  ...]?~#. .......................-!
	defb 056h,03fh,070h,023h,022h,03fh,03dh,00eh,002h,0cdh,0a9h,01bh,0cdh,032h,027h,021h,035h,04fh,022h,01bh,040h,0cdh,0c4h,00ch,0dah,041h,02eh,022h,03fh,03dh,07eh,0e6h,07fh,077h	; bb34  V?p#"?=......2'!5O".@....A."?=~..w
	defb 023h,07eh,0e6h,040h,0c2h,06bh,02fh,07eh,0e6h,004h,0cah,01ah,02eh,023h,05eh,023h,056h,001h,005h,000h,0cdh,0a9h,01bh,0c3h,01ah,02eh,02ah,0d8h,03dh,0ebh,001h,00ah,000h,0cdh	; bb56  #~.@.k/~.....#^#V.........*.=.....
	defb 0a9h,01bh,001h,00dh,001h,02ah,0d6h,03dh,0ebh,07bh,0b2h,0c4h,0a9h,01bh,0c3h,06eh,001h,02ah,046h,03dh,0f5h,0d4h,083h,020h,0d5h,0c5h,0cdh,02bh,019h,021h,0ffh,0ffh,022h,034h	; bb78  .....*.=.{.....n.*F=... ...+.!.."4
	defb 03dh,022h,036h,03dh,07dh,032h,02fh,03dh,0cdh,070h,01ah,021h,0f4h,02fh,0cdh,0d5h,01ah,021h,033h,03dh,034h,034h,021h,072h,03fh,03eh,005h,0cdh,097h,03bh,0cdh,05ah,01ah,03ah	; bb9a  ="6=}2/=.p.!./...!3=44!r?>.....Z.:
	defb 033h,03dh,0feh,038h,0d4h,070h,01ah,021h,033h,03dh,034h,034h,021h,0e9h,02fh,0cdh,0d5h,01ah,021h,0b4h,03fh,03eh,003h,0cdh,097h,03bh,0cdh,05ah,01ah,0cdh,0b4h,02fh,02ah,0edh	; bbbc  3=.8.p.!3=44!./...!.?>.....Z.../*.
	defb 03ch,07ch,0b5h,0cah,0cbh,02eh,0e5h,0cdh,0dfh,01ah,0e1h,03ah,0b4h,040h,03ch,032h,05bh,03fh,0c4h,0dfh,01ah,0afh,032h,05bh,03fh,0c3h,0d1h,02eh,021h,04ch,02fh,0cdh,0d0h,02fh	; bbde  <|.........:.@<2[?....2[?...!L/../
	defb 021h,04fh,02fh,0cdh,0d0h,02fh,02ah,0efh,03ch,07ch,0b5h,0cah,006h,02fh,03eh,02ch,0cdh,076h,04ch,03ah,0b4h,040h,03ch,03eh,02ch,0c4h,0eeh,04ah,0e5h,0cdh,0dfh,01ah,0e1h,03ah	; bc00  !O/../*.<|.../>,.vL:.@<>,..J.....:

; ----------------------------------------------------------------------
; DATOS canal_b_tienda: Patrones 1 a 4 del canal B
;   0xbc22..0xbcaa  (136 bytes)
DATA_canal_b_tienda:
	defb 000h,006h,006h,01ch,001h,006h,006h,006h,01ch,001h,006h,006h,006h,01ch,001h,006h,052h,001h,006h,02dh,001h,006h,007h,0d1h,0f1h,0d2h,014h,02fh,006h,000h,011h,000h,000h,0cdh	; bc22  ................R..-......./......
	defb 000h,02dh,001h,006h,006h,006h,02dh,001h,006h,006h,006h,02dh,001h,006h,006h,006h,02dh,001h,006h,006h,006h,007h,02fh,001h,00fh,000h,0cdh,0a9h,01bh,006h,000h,0cdh,02bh,01ch	; bc44  .-....-....-....-...../.........+.
	defb 000h,0eeh,000h,006h,006h,006h,0d4h,000h,006h,0a8h,000h,006h,006h,006h,052h,001h,006h,006h,006h,02dh,001h,006h,007h,000h,020h,046h,061h,074h,061h,06ch,020h,065h,072h,072h	; bc66  ..............R....-.... Fatal err
	defb 000h,03fh,001h,006h,006h,006h,03fh,001h,006h,006h,006h,03fh,001h,006h,006h,006h,03fh,001h,006h,03fh,001h,006h,007h,047h,0cdh,0a9h,01bh,0c3h,01ah,02eh,0cdh,0cdh,02fh,021h	; bc88  .?....?....?....?..?...G......../!

; ----------------------------------------------------------------------
; DATOS resto_b_tienda: Los patrones 5 a 20 no estan en ninguna lista: relleno
;   0xbcaa..0xbeca  (544 bytes)
DATA_resto_b_tienda:
	defb 086h,02fh,0cdh,0d0h,02fh,0cdh,029h,01bh,0c3h,0b4h,02fh,052h,045h,050h,054h,02fh,049h,052h,050h,02fh,049h,052h,050h,043h,02fh,04dh,041h,043h,052h,04fh,000h,055h,06eh,074h	; bcaa  ./../.).../REPT/IRP/IRPC/MACRO.Unt
	defb 065h,072h,06dh,069h,06eh,061h,074h,065h,064h,020h,000h,0cdh,0cdh,02fh,021h,0ddh,02fh,0cdh,0d0h,02fh,0cdh,029h,01bh,03eh,00dh,0cdh,05ah,01ah,03eh,00ah,0cdh,05ah,01ah,03ah	; bccc  erminated .../!./../.).>..Z.>..Z.:
	defb 0b4h,040h,03ch,0c8h,03eh,00dh,0cdh,0eeh,04ah,03eh,00ah,0c3h,0eeh,04ah,021h,09ah,02fh,0e5h,0cdh,0d5h,01ah,0e1h,03ah,0b4h,040h,03ch,0c8h,0c3h,0cch,046h,043h,06fh,06eh,064h	; bcee  .@<.>...J>...J!./.....:.@<...FCond
	defb 069h,074h,069h,06fh,06eh,061h,06ch,000h,053h,079h,06dh,062h,06fh,06ch,073h,03ah,00dh,00ah,000h,04dh,061h,063h,072h,06fh,073h,03ah,00dh,00ah,000h,021h,0e2h,0ffh,039h,0ebh	; bd10  itional.Symbols:...Macros:...!..9.
	defb 02ah,029h,040h,0cdh,08dh,00dh,0d2h,014h,034h,03ah,0fah,03fh,0b7h,021h,000h,000h,022h,023h,040h,022h,025h,040h,02ah,0f8h,03fh,0c2h,023h,030h,02ah,029h,040h,02bh,03ch,032h	; bd32  *)@.....4:.?.!.."#@"%@*.?.#0*)@+<2
	defb 0fah,03fh,0afh,032h,0fbh,03fh,032h,005h,040h,0ebh,02ah,01fh,040h,024h,0cdh,08dh,00dh,0d2h,03eh,030h,0ebh,022h,0f8h,03fh,0c9h,025h,0ebh,0e5h,0cdh,04fh,03bh,0e1h,0c3h,02eh	; bd54  .?.2.?2.@.*.@$....>0.".?.%...O....
	defb 030h,0cdh,015h,005h,0c0h,07eh,0b7h,03ch,0f0h,03dh,0f5h,0e6h,010h,0cah,072h,030h,03ah,005h,040h,03ch,032h,005h,040h,0f1h,0e6h,008h,0eeh,008h,0c0h,03ah,005h,040h,0b7h,0c8h	; bd76  0....~.<.=....r0:.@<2.@......:.@..
	defb 03ah,005h,040h,03dh,032h,005h,040h,03ch,0c9h,023h,07eh,0feh,01bh,0c2h,05eh,030h,03ah,005h,040h,0b7h,0c2h,05eh,030h,03ah,00fh,040h,0b7h,0c2h,05eh,030h,0f1h,037h,0c9h,022h	; bd98  :.@=2.@<.#~...^0:.@..^0:.@..^0.7."
	defb 0f8h,03fh,03ah,0fah,03fh,03dh,032h,0fah,03fh,0c9h,0cdh,0eah,00ah,0feh,026h,0c2h,0d1h,030h,02ah,046h,03dh,07eh,0feh,020h,0cah,0cfh,030h,0feh,009h,0cah,0cfh,030h,0e5h,0c5h	; bdba  .?:.?=2.?.....&..0*F=~. ..0....0..
	defb 0cdh,055h,00bh,0cdh,0ddh,030h,0c1h,0e1h,022h,046h,03dh,0c2h,0cfh,030h,03eh,026h,032h,0fch,03fh,0c3h,03eh,031h,0feh,026h,0c2h,0d1h,030h,03ah,0fch,03fh,0b7h,0c2h,0d6h,030h	; bddc  .U...0.."F=..0>&2.?.>1.&..0:.?...0
	defb 03eh,026h,0cdh,03bh,03ah,0b7h,0f8h,0f5h,0afh,032h,0fch,03fh,0f1h,0c9h,02ah,007h,040h,006h,000h,07eh,0b7h,0cah,00bh,031h,011h,0e9h,03dh,01ah,0beh,0c2h,000h,031h,04fh,02bh	; bdfe  >&..:....2.?..*.@..~...1..=....1O+
	defb 013h,01ah,0beh,0c2h,000h,031h,00dh,0c2h,0f0h,030h,078h,0f6h,080h,0bfh,0c9h,02bh,07eh,0feh,007h,0d2h,000h,031h,004h,0c3h,0e2h,030h,03ah,010h,040h,0b7h,0c0h,02ah,011h,040h	; be20  .....1...0x....+~....1...0:.@..*.@
	defb 006h,0c0h,07eh,0b7h,0cah,03ch,031h,011h,0e9h,03dh,01ah,0beh,0c2h,031h,031h,04fh,02bh,013h,01ah,0beh,0c2h,031h,031h,00dh,0c2h,023h,031h,0afh,078h,0c9h,02bh,07eh,0feh,007h	; be42  ..~..<1..=...11O+....11..#1.x.+~..
	defb 0d2h,031h,031h,004h,0c3h,015h,031h,03ch,0c9h,02ah,046h,03dh,0e5h,0cdh,055h,00bh,0f5h,0cdh,0ddh,030h,0c2h,077h,031h,047h,0f1h,0e1h,0f5h,07eh,023h,0feh,020h,0cah,05ch,031h	; be64  .11...1<.*F=..U....0.w1G...~#. .\1
	defb 0feh,009h,0c2h,064h,031h,0e5h,0cdh,0d1h,030h,0e1h,0c3h,050h,031h,078h,0cdh,0d1h,030h,0f1h,047h,0f5h,0f1h,0c2h,0c3h,030h,0feh,026h,0c2h,0c3h,030h,0c3h,036h,00bh,0f1h,0e1h	; be86  ...d1...0..P1x..0.G....0.&..0.6...
	defb 0f5h,022h,046h,03dh,0cdh,0eah,00ah,0feh,020h,0cah,090h,031h,0feh,009h,0cah,090h,031h,0cdh,036h,00bh,0c3h,096h,031h,0cdh,0d1h,030h,0c3h,07dh,031h,0cdh,0b1h,00bh,0c2h,06bh	; bea8  ."F=.... ..1....1.6...1..0.}1....k

; ----------------------------------------------------------------------
; DATOS ritmo_tienda: Patrones 1 a 1 del ritmo
;   0xbeca..0xbedc  (18 bytes)
DATA_ritmo_tienda:
	defb 000h,006h,006h,006h,006h,001h,001h,006h,006h,006h,006h,006h,006h,001h,006h,001h,006h,007h	; beca  ..................

; ----------------------------------------------------------------------
; DATOS resto_c_tienda: Se copia a la RAM y no se toca: relleno
;   0xbedc..0xc000  (292 bytes)
DATA_resto_c_tienda:
	defb 00ah,0feh,03bh,0cah,0c7h,031h,0c3h,0b9h,031h,0cdh,0c6h,03ah,0cdh,0d1h,030h,0feh	; bedc  .....1..1..:..0.
	defb 00dh,0cah,09eh,03ah,0cdh,0eah,00ah,0c3h,0b9h,031h,0cdh,0c6h,03ah,0cdh,0c6h,03ah	; beec  ...:.....1..:..:
	defb 0feh,020h,0cah,0cah,031h,0feh,009h,0cah,0cah,031h,0b7h,0cdh,0edh,03ah,022h,025h	; befc  . ..1....1...:"%
	defb 040h,0cah,09eh,03ah,0feh,00dh,019h,022h,00bh,0ech,07eh,0feh,02fh,0c2h,053h,0a7h	; bf0c  @..:..."..~./.S.
	defb 021h,020h,000h,0fdh,07eh,000h,0ddh,0beh,003h,0dah,02bh,0a7h,021h,0e0h,0ffh,011h	; bf1c  ! ..~.....+.!...
	defb 001h,000h,0fdh,07eh,001h,0ddh,0beh,004h,0dah,03ah,0a7h,011h,0ffh,0ffh,019h,0ebh	; bf2c  ...~.....:......
	defb 02ah,00bh,0ech,019h,07eh,0feh,02fh,0c2h,053h,0a7h,0fdh,07eh,000h,0ddh,077h,003h	; bf3c  *...~./.S..~..w.
	defb 0fdh,07eh,001h,0ddh,077h,004h,0c9h,0ddh,07eh,003h,0fdh,077h,000h,0c6h,010h,0fdh	; bf4c  .~..w...~..w....
	defb 077h,004h,0ddh,07eh,004h,0fdh,077h,001h,0fdh,077h,005h,0c9h,0ddh,021h,09fh,0e4h	; bf5c  w..~..w..w...!..
	defb 0fdh,021h,0cbh,0e4h,0ddh,07eh,000h,0c6h,000h,0fdh,0beh,000h,0d2h,0a1h,0a7h,0ddh	; bf6c  .!...~..........
	defb 07eh,000h,0c6h,010h,0fdh,0beh,000h,0dah,0a1h,0a7h,0ddh,07eh,001h,0c6h,0f8h,0fdh	; bf7c  ~..........~....
	defb 0beh,001h,0d2h,0a1h,0a7h,0ddh,07eh,001h,0c6h,010h,0fdh,0beh,001h,0dah,0a1h,0a7h	; bf8c  ......~.........
	defb 03eh,002h,032h,041h,0e8h,0fdh,022h,0beh,0ebh,0cdh,0a9h,0a7h,0c9h,0ddh,021h,0e0h	; bf9c  >.2A..".......!.
	defb 0eah,0fdh,021h,0a3h,0e4h,006h,009h,005h,078h,0feh,0ffh,0c8h,011h,010h,000h,0ddh	; bfac  ..!.....x.......
	defb 019h,011h,004h,000h,0fdh,019h,0ddh,07eh,000h,0feh,001h,0c2h,0b3h,0a7h,0ddh,07eh	; bfbc  .......~.......~
	defb 001h,0feh,003h,0cah,067h,0a8h,0ddh,06eh,001h,026h,000h,029h,011h,08ch,0a8h,019h	; bfcc  ....g..n.&.)....
	defb 07eh,032h,0c0h,0ebh,032h,0c1h,0ebh,023h,07eh,032h,0c2h,0ebh,032h,0c3h,0ebh,021h	; bfdc  ~2..2..#~2..2..!
	defb 0c0h,0ebh,0fdh,07eh,000h,0d6h,008h,096h,077h,021h,0c1h,0ebh,0fdh,07eh,000h,0c6h	; bfec  ...~....w!...~..
	defb 008h,086h,077h,021h	; bffc
