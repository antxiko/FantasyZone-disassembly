; ==========================================================================
; Fantasy Zone (Sega; Pony Canyon, 1986) - MSX - MegaROM de 128 KB - b0D
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x0a000


; ======================================================================
; CODIGO 0xa000..0xa0a3  (163 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LA RONDA 8 =====
; ----------------------------------------------------------------------
ronda8:		; Un paso; lo llama el modo 3
	ld a,(0e841h)		;a000   ; nave: 0 colocar, 1 volando, 2 estallando
	cp 002h		;a003
	ret z			;a005   ; la nave estalla
	ld a,(0ed7dh)		;a006   ; ronda 8: 0 montar, 1 culebra, 2 final
	cp 001h		;a009
	jp z,culebra_paso		;a00b   ; hay culebra
	cp 002h		;a00e
	jp z,final		;a010   ; es el final
	ld a,(0ed7bh)		;a013   ; la siguiente
	inc a			;a016
	ld (0ed7bh),a		;a017   ; culebra de la ronda 8
	cp 009h		;a01a
	jr nz,culebra_monta		;a01c   ; las nueve han caido?
	ld a,(0e200h)		;a01e   ; el truco de STOP
	or a			;a021
	jr z,al_final		;a022   ; con el truco de STOP
	call culebra_monta		;a024   ; se monta una vez la pantalla
al_final:		; Sprites fuera, puntos y musica
	ld a,002h		;a027
	ld (0ed7dh),a		;a029   ; desde ahora, el final
	call 04985h		;a02c   ; callado
	ld hl,0b800h		;a02f   ; la musica del final a 0xDA00
	ld de,0da00h		;a032   ; la musica de la ronda
	ld bc,00800h		;a035
	ldir		;a038   ; de HL a DE, entero
	ld hl,01b00h		;a03a
	ld bc,00080h		;a03d
	ld a,0c0h		;a040
	call 00056h		;a042   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	ld hl,0e49fh		;a045   ; sprite 0: y de la nave
	ld b,020h		;a048
al_final_sprites:		; La copia de la RAM tambien
	ld (hl),0c0h		;a04a
	ld de,00004h		;a04c
	add hl,de			;a04f
	djnz al_final_sprites		;a050
	ld a,005h		;a052   ; 1000000 de puntos
	call 0573fh		;a054   ; suma_puntos: Suma a los puntos la cantidad A de la tabla, y al record si se pasa
	ld hl,00000h		;a057   ; el truco se gasta
	ld (0e200h),hl		;a05a   ; el truco de STOP
	ld hl,0001eh		;a05d   ; medio segundo
	call 04308h		;a060   ; espera: HL cuadros parado
	ld a,001h		;a063   ; sonido 1: la musica cargada
	call 04d39h		;a065   ; suena: Toca el sonido A guardando los registros
	jr ronda8		;a068
culebra_monta:		; Campo vacio con el morro a la derecha, y la cabeza dentro
	call campo_vacio		;a06a   ; campo_vacio: 704 letras 0x2F
	call campo_morro		;a06d   ; campo_morro: Dos columnas en el borde derecho
	call campo_a_pantalla		;a070   ; campo_a_pantalla: Las 22 filas del bufer a la pantalla
	ld a,001h		;a073
	ld (0ed7dh),a		;a075   ; hay culebra
	ld hl,0f010h		;a078   ; tiro que se recoloca
	ld de,0f011h		;a07b   ; la culebra: donde esta la cabeza en el bufer
	ld (hl),000h		;a07e
	ld bc,00007h		;a080
	ldir		;a083   ; sus variables, a cero
	ld hl,0a0a3h		;a085   ; Sprite de la cabeza
	ld de,0e4cbh		;a088   ; sprite 11: los enemigos
	ld bc,00004h		;a08b
	ldir		;a08e   ; la cabeza
	xor a			;a090   ; sin danio
	ld (0f046h),a		;a091   ; dano que lleva la culebra
	ld hl,0aa01h		;a094   ; El dibujo del final
	ld de,0c000h		;a097   ; mapa de la ronda
	ld bc,002c0h		;a09a
	ldir		;a09d   ; el dibujo del final, a 0xC000
	call creditos_a_ram		;a09f   ; creditos_a_ram: Despliega el texto detras del dibujo
	ret			;a0a2

; ----------------------------------------------------------------------
; DATOS cabeza: Sprite de la cabeza: y = 0x5B, x = 0xEC, dibujo 0x9C y color
;   negro
;   0xa0a3..0xa0a7  (4 bytes)
DATA_cabeza:
	defb 05bh,0ech,09ch,001h	; a0a3

; ======================================================================
; CODIGO 0xa0a7..0xa12b  (132 bytes)
; ======================================================================


culebra_paso:		; La culebra, la nave y los choques
	ld a,(0e841h)		;a0a7   ; nave: 0 colocar, 1 volando, 2 estallando
	cp 002h		;a0aa
	jr z,culebra_quieta		;a0ac   ; La nave estalla
	call culebra		;a0ae   ; culebra: La cabeza sigue un recorrido y deja cuerpo
	call campo_a_pantalla		;a0b1   ; campo_a_pantalla: Las 22 filas del bufer a la pantalla
	call 065d6h		;a0b4   ; el tiempo del arma
	call choque_cuerpo		;a0b7   ; choque_cuerpo: El cuerpo es una pared
	call choque_cabeza		;a0ba   ; choque_cabeza: La nave contra la cabeza
	ret			;a0bd
culebra_quieta:		; La nave estalla: todo parado
	ret			;a0be
campo_a_pantalla:		; Las 22 filas del bufer a la pantalla
	ld hl,01840h		;a0bf
	call 00053h		;a0c2   ; BIOS SETWRT - Enables VDP to write | SETWRT: direccion de escritura
	ld hl,0e580h		;a0c5   ; bufer de la pantalla (22 filas)
	ld a,(00007h)		;a0c8
	ld c,a			;a0cb
	ld b,000h		;a0cc
campo_1:		; 256 bytes
	outi		;a0ce
	jr nz,campo_1		;a0d0   ; 256 bytes
	ld hl,01940h		;a0d2
	call 00053h		;a0d5   ; BIOS SETWRT - Enables VDP to write | SETWRT: direccion de escritura
	ld hl,0e680h		;a0d8
	ld a,(00007h)		;a0db
	ld c,a			;a0de
	ld b,000h		;a0df
campo_2:		; 256 bytes
	outi		;a0e1
	jr nz,campo_2		;a0e3   ; 256 bytes
	ld hl,01a40h		;a0e5
	call 00053h		;a0e8   ; BIOS SETWRT - Enables VDP to write | SETWRT: direccion de escritura
	ld hl,0e780h		;a0eb
	ld a,(00007h)		;a0ee
	ld c,a			;a0f1
	ld b,0c0h		;a0f2
campo_3:		; 192 bytes
	outi		;a0f4
	jr nz,campo_3		;a0f6   ; 192 bytes
	ret			;a0f8
campo_vacio:		; 704 letras 0x2F
	ld hl,0e580h		;a0f9   ; bufer de la pantalla (22 filas)
	ld de,0e581h		;a0fc
	ld (hl),02fh		;a0ff
	ld bc,002bfh		;a101
	ldir		;a104   ; de HL a DE, entero
	ret			;a106
campo_morro:		; Dos columnas en el borde derecho: el morro de la nave gigante del final
	ld ix,0a12bh		;a107   ; Columna 30
	ld hl,0e67eh		;a10b
	call campo_columna		;a10e   ; campo_columna: Nueve letras
	ld ix,0a134h		;a111   ; Columna 31
	ld hl,0e67fh		;a115
	call campo_columna		;a118   ; campo_columna: Nueve letras
	ret			;a11b
campo_columna:		; Nueve letras
	ld b,009h		;a11c
campo_letra:		; Una
	ld a,(ix+000h)		;a11e
	ld (hl),a			;a121
	ld de,00020h		;a122
	add hl,de			;a125
	inc ix		;a126
	djnz campo_letra		;a128
	ret			;a12a

; ----------------------------------------------------------------------
; DATOS morro_1: Columna 30
;   0xa12b..0xa134  (9 bytes)
DATA_morro_1:
	defb 035h,035h,07ah,08ah,099h,0aah,0bbh,0c8h,035h	; a12b  55z.....5

; ----------------------------------------------------------------------
; DATOS morro_2: Columna 31
;   0xa134..0xa13d  (9 bytes)
DATA_morro_2:
	defb 05bh,06ah,07bh,08bh,09ah,0abh,0bch,0c9h,0d5h	; a134  [j{......

; ======================================================================
; CODIGO 0xa13d..0xa20e  (209 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LA CULEBRA =====
; ----------------------------------------------------------------------
culebra:		; La cabeza sigue un recorrido y deja cuerpo: ocupa una letra cada tantas vueltas
	ld a,(0ed7bh)		;a13d   ; culebra de la ronda 8
	ld l,a			;a140
	ld h,000h		;a141
	ld de,0a226h		;a143   ; Vueltas por letra
	add hl,de			;a146
	ld c,(hl)			;a147   ; vueltas por letra, segun la culebra
	ld a,(0f013h)		;a148   ; la culebra: cuadros
	inc a			;a14b
	ld (0f013h),a		;a14c   ; la culebra: cuadros
	cp c			;a14f
	ret nz			;a150   ; todavia no
	xor a			;a151
	ld (0f013h),a		;a152   ; la culebra: cuadros
	ld a,(0ed7bh)		;a155   ; culebra de la ronda 8
	add a,a			;a158
	ld l,a			;a159
	ld h,000h		;a15a
	ld de,0a22fh		;a15c   ; Los nueve recorridos
	add hl,de			;a15f
	ld e,(hl)			;a160
	inc hl			;a161
	ld d,(hl)			;a162   ; el recorrido de esta
	ld a,(0f014h)		;a163   ; la culebra: orden
	add a,a			;a166
	ld l,a			;a167
	ld h,000h		;a168
	add hl,de			;a16a
	push hl			;a16b   ; cada orden: hacia donde y cuantas letras
	pop ix		;a16c
	ld a,(0f017h)		;a16e   ; la culebra va hacia atras
	or a			;a171
	jr nz,culebra_atras		;a172   ; va hacia atras
	ld a,(hl)			;a174
	cp 0ffh		;a175
	jr z,culebra_llega		;a177   ; 0xFF: ha llegado
	add a,a			;a179
	ld l,a			;a17a
	ld h,000h		;a17b
	ld de,0a21eh		;a17d   ; Lo que se corre la cabeza
	add hl,de			;a180
	ld c,(hl)			;a181
	inc hl			;a182   ; (dy, dx) de la cabeza
	ld b,(hl)			;a183
	ld l,a			;a184
	ld h,000h		;a185
	ld de,0a20eh		;a187   ; Lo que se corre en el bufer
	add hl,de			;a18a
	ld e,(hl)			;a18b
	inc hl			;a18c
	ld d,(hl)			;a18d   ; lo que avanza en el bufer
	ld a,(0f010h)		;a18e   ; tiro que se recoloca
	or a			;a191
	jr nz,culebra_avanza		;a192   ; Letra 0xD0
	ld hl,0e6deh		;a194   ; empieza en la fila 10, columna 30
	ld (0f011h),hl		;a197   ; la culebra: donde esta la cabeza en el bufer
	ld a,001h		;a19a
	ld (0f010h),a		;a19c   ; tiro que se recoloca
culebra_avanza:		; Letra 0xD0: el cuerpo
	ld hl,(0f011h)		;a19f   ; la culebra: donde esta la cabeza en el bufer
	add hl,de			;a1a2
	ld (hl),0d0h		;a1a3   ; deja cuerpo
	ld (0f011h),hl		;a1a5   ; la culebra: donde esta la cabeza en el bufer
	ld a,(0e4cbh)		;a1a8   ; sprite 11: los enemigos
	add a,c			;a1ab
	ld (0e4cbh),a		;a1ac   ; la cabeza, ocho puntos
	ld a,(0e4cch)		;a1af   ; x del sprite 11
	add a,b			;a1b2
	ld (0e4cch),a		;a1b3   ; x del sprite 11
	ld a,(0f015h)		;a1b6   ; la culebra: pasos de la orden
	inc a			;a1b9
	ld (0f015h),a		;a1ba   ; la culebra: pasos de la orden
	ld b,(ix+001h)		;a1bd
	cp b			;a1c0
	ret c			;a1c1   ; quedan pasos de esta orden
	xor a			;a1c2
	ld (0f015h),a		;a1c3   ; la culebra: pasos de la orden
	ld a,(0f014h)		;a1c6   ; la culebra: orden
	inc a			;a1c9   ; la orden siguiente
	ld (0f014h),a		;a1ca   ; la culebra: orden
	ret			;a1cd
culebra_llega:		; La nave ya no tiene sitio: estalla
	ld a,001h		;a1ce
	ld (0f016h),a		;a1d0   ; la culebra ha llegado
	ld a,002h		;a1d3
	ld (0e841h),a		;a1d5   ; nave: 0 colocar, 1 volando, 2 estallando
	ret			;a1d8
culebra_atras:		; Recorrido al reves; nadie pone 0xF017, asi que no se usa
	ld a,(hl)			;a1d9
	add a,a			;a1da
	ld l,a			;a1db
	ld h,000h		;a1dc
	ld de,0a216h		;a1de   ; los desplazamientos, del reves
	add hl,de			;a1e1
	ld e,(hl)			;a1e2
	inc hl			;a1e3
	ld d,(hl)			;a1e4   ; DE = la entrada de la tabla
	ld hl,(0f011h)		;a1e5   ; la culebra: donde esta la cabeza en el bufer
	add hl,de			;a1e8
	ld (hl),0d0h		;a1e9
	ld (0f011h),hl		;a1eb   ; la culebra: donde esta la cabeza en el bufer
	ld a,(0f015h)		;a1ee   ; la culebra: pasos de la orden
	inc a			;a1f1
	ld (0f015h),a		;a1f2   ; la culebra: pasos de la orden
	ld b,(ix+001h)		;a1f5
	cp b			;a1f8
	ret c			;a1f9
	xor a			;a1fa
	ld (0f015h),a		;a1fb   ; la culebra: pasos de la orden
	ld a,(0f014h)		;a1fe   ; la culebra: orden
	dec a			;a201
	ld (0f014h),a		;a202   ; la culebra: orden
	cp 0ffh		;a205   ; ha vuelto a la boca
	ret c			;a207
	ld a,001h		;a208
	ld (0f016h),a		;a20a   ; la culebra ha llegado
	ret			;a20d

; ----------------------------------------------------------------------
; DATOS culebra_bufer: Lo que se corre en el bufer: izquierda, derecha, arriba
;   y abajo
;   0xa20e..0xa216  (8 bytes)
DATA_culebra_bufer:
	defw 0ffffh,00001h,0ffe0h,00020h	; a20e

; ----------------------------------------------------------------------
; DATOS culebra_bufer_atras: Lo contrario
;   0xa216..0xa21e  (8 bytes)
DATA_culebra_bufer_atras:
	defw 00001h,0ffffh,00020h,0ffe0h	; a216

; ----------------------------------------------------------------------
; DATOS culebra_sprite: Lo que se corre la cabeza: (dy, dx)
;   0xa21e..0xa226  (8 bytes)
DATA_culebra_sprite:
	defb 000h,0f8h	; a21e
	defb 000h,008h	; a220
	defb 0f8h,000h	; a222
	defb 008h,000h	; a224

; ----------------------------------------------------------------------
; DATOS culebra_vueltas: Vueltas por letra: de 9 la primera a 1 la novena
;   0xa226..0xa22f  (9 bytes)
DATA_culebra_vueltas:
	defb 009h,008h,007h,006h,005h,004h,003h,002h,001h	; a226  .........

; ----------------------------------------------------------------------
; DATOS culebra_dir: Los nueve recorridos
;   0xa22f..0xa241  (18 bytes)
DATA_culebra_dir:
	defw 0a2d8h,0a34fh,0a241h,0a3e4h,0a463h,0a4dah,0a571h,0a5f0h,0a643h	; a22f

; ----------------------------------------------------------------------
; DATOS culebra_recorridos: Parejas (hacia donde, cuantas letras) hasta 0xFF:
;   0 izquierda, 1 derecha, 2 arriba y 3 abajo
;   0xa241..0xa6b6  (1141 bytes)
DATA_culebra_recorridos:
	defb 000h,002h,002h,009h,000h,01bh,003h,001h,001h,01ah,003h,011h,000h,001h,002h,010h	; a241  ................
	defb 000h,019h,003h,001h,001h,018h,003h,00fh,000h,001h,002h,00eh,000h,017h,003h,001h	; a251  ................
	defb 001h,016h,003h,00dh,000h,001h,002h,00ch,000h,015h,003h,001h,001h,014h,003h,00bh	; a261  ................
	defb 000h,001h,002h,00ah,000h,013h,003h,001h,001h,012h,003h,009h,000h,001h,002h,008h	; a271  ................
	defb 000h,011h,003h,001h,001h,010h,003h,007h,000h,001h,002h,006h,000h,00fh,003h,001h	; a281  ................
	defb 001h,00eh,003h,005h,000h,001h,002h,004h,000h,00dh,003h,001h,001h,00ch,003h,003h	; a291  ................
	defb 000h,001h,002h,002h,000h,001h,003h,002h,000h,001h,002h,002h,000h,001h,003h,002h	; a2a1  ................
	defb 000h,001h,002h,002h,000h,001h,003h,002h,000h,001h,002h,002h,000h,001h,003h,002h	; a2b1  ................
	defb 000h,001h,002h,002h,000h,001h,003h,002h,000h,001h,002h,002h,000h,001h,003h,003h	; a2c1  ................
	defb 001h,01bh,002h,009h,001h,001h,0ffh,000h,002h,002h,009h,000h,001h,003h,012h,000h	; a2d1  ................
	defb 001h,002h,012h,000h,001h,003h,012h,000h,001h,002h,012h,000h,001h,003h,012h,000h	; a2e1  ................
	defb 001h,002h,012h,000h,001h,003h,012h,000h,001h,002h,012h,000h,001h,003h,012h,000h	; a2f1  ................
	defb 001h,002h,012h,000h,001h,003h,012h,000h,001h,002h,012h,000h,001h,003h,012h,000h	; a301  ................
	defb 001h,002h,012h,000h,001h,003h,012h,000h,001h,002h,012h,000h,001h,003h,012h,000h	; a311  ................
	defb 001h,002h,012h,000h,001h,003h,012h,000h,001h,002h,012h,000h,001h,003h,012h,000h	; a321  ................
	defb 001h,002h,012h,000h,001h,003h,012h,000h,001h,002h,012h,000h,001h,003h,012h,000h	; a331  ................
	defb 001h,002h,012h,000h,001h,003h,013h,001h,01bh,002h,009h,001h,001h,0ffh,000h,002h	; a341  ................
	defb 002h,009h,000h,01bh,003h,013h,001h,01bh,002h,009h,000h,001h,003h,008h,000h,019h	; a351  ................
	defb 002h,011h,001h,019h,003h,008h,000h,001h,002h,007h,000h,017h,003h,00fh,001h,017h	; a361  ................
	defb 002h,007h,000h,001h,003h,006h,000h,015h,002h,00dh,001h,015h,003h,006h,000h,001h	; a371  ................
	defb 002h,005h,000h,013h,003h,00bh,001h,013h,002h,005h,000h,001h,003h,004h,000h,011h	; a381  ................
	defb 002h,009h,001h,011h,003h,004h,000h,001h,002h,003h,000h,00fh,003h,007h,001h,00fh	; a391  ................
	defb 002h,003h,000h,001h,003h,002h,000h,00dh,002h,005h,001h,00dh,003h,002h,000h,001h	; a3a1  ................
	defb 002h,001h,000h,00bh,003h,003h,001h,001h,002h,002h,001h,001h,003h,002h,001h,001h	; a3b1  ................
	defb 002h,002h,001h,001h,003h,002h,001h,001h,002h,002h,001h,001h,003h,002h,001h,001h	; a3c1  ................
	defb 002h,002h,001h,001h,003h,002h,001h,001h,002h,002h,001h,001h,003h,002h,001h,001h	; a3d1  ................
	defb 002h,001h,0ffh,000h,004h,002h,007h,000h,003h,003h,010h,000h,003h,002h,010h,000h	; a3e1  ................
	defb 003h,003h,010h,000h,003h,002h,010h,000h,003h,003h,010h,000h,003h,002h,010h,000h	; a3f1  ................
	defb 003h,003h,010h,000h,003h,002h,011h,001h,001h,003h,010h,001h,001h,002h,010h,001h	; a401  ................
	defb 005h,003h,010h,001h,001h,002h,010h,001h,005h,003h,010h,001h,001h,002h,010h,001h	; a411  ................
	defb 005h,003h,010h,001h,001h,002h,010h,001h,005h,003h,007h,001h,001h,002h,008h,000h	; a421  ................
	defb 01bh,003h,013h,001h,005h,002h,010h,001h,001h,003h,010h,001h,005h,002h,010h,001h	; a431  ................
	defb 001h,003h,010h,001h,005h,002h,010h,001h,001h,003h,010h,001h,005h,002h,010h,001h	; a441  ................
	defb 001h,003h,010h,001h,001h,002h,009h,001h,001h,003h,009h,001h,001h,002h,009h,001h	; a451  ................
	defb 001h,0ffh,000h,002h,003h,009h,000h,01bh,002h,013h,001h,001h,003h,012h,001h,001h	; a461  ................
	defb 002h,012h,001h,001h,003h,012h,001h,001h,002h,012h,001h,001h,003h,012h,001h,001h	; a471  ................
	defb 002h,012h,001h,001h,003h,012h,001h,001h,002h,012h,001h,001h,003h,012h,001h,001h	; a481  ................
	defb 002h,012h,001h,001h,003h,012h,001h,001h,002h,012h,001h,001h,003h,012h,001h,001h	; a491  ................
	defb 002h,012h,001h,001h,003h,012h,001h,001h,002h,012h,001h,001h,003h,012h,001h,001h	; a4a1  ................
	defb 002h,012h,001h,001h,003h,012h,001h,001h,002h,012h,001h,001h,003h,012h,001h,001h	; a4b1  ................
	defb 002h,012h,001h,001h,003h,012h,001h,001h,002h,012h,001h,001h,003h,012h,001h,001h	; a4c1  ................
	defb 002h,012h,001h,001h,003h,009h,001h,001h,0ffh,000h,002h,003h,00ah,000h,01bh,002h	; a4d1  ................
	defb 003h,001h,001h,003h,002h,001h,001h,002h,002h,001h,001h,003h,002h,001h,001h,002h	; a4e1  ................
	defb 002h,001h,001h,003h,002h,001h,001h,002h,002h,001h,001h,003h,002h,001h,001h,002h	; a4f1  ................
	defb 002h,001h,001h,003h,002h,001h,001h,002h,002h,001h,001h,003h,002h,001h,001h,002h	; a501  ................
	defb 003h,000h,00ch,002h,001h,001h,00dh,003h,004h,001h,001h,002h,005h,000h,00eh,002h	; a511  ................
	defb 001h,001h,00fh,003h,006h,001h,001h,002h,007h,000h,010h,002h,001h,001h,011h,003h	; a521  ................
	defb 008h,001h,001h,002h,009h,000h,012h,002h,001h,001h,013h,003h,00ah,001h,001h,002h	; a531  ................
	defb 00bh,000h,014h,002h,001h,001h,015h,003h,00ch,001h,001h,002h,00dh,000h,016h,002h	; a541  ................
	defb 001h,001h,017h,003h,00eh,001h,001h,002h,00fh,000h,018h,002h,001h,001h,019h,003h	; a551  ................
	defb 010h,001h,001h,002h,011h,000h,01ah,002h,001h,001h,01bh,003h,009h,001h,001h,0ffh	; a561  ................
	defb 000h,002h,003h,009h,000h,001h,002h,009h,000h,001h,003h,009h,000h,001h,002h,010h	; a571  ................
	defb 000h,001h,003h,010h,000h,005h,002h,010h,000h,001h,003h,010h,000h,005h,002h,010h	; a581  ................
	defb 000h,001h,003h,010h,000h,005h,002h,010h,000h,001h,003h,010h,000h,005h,002h,013h	; a591  ................
	defb 001h,01bh,003h,008h,000h,001h,002h,007h,000h,005h,003h,010h,000h,001h,002h,010h	; a5a1  ................
	defb 000h,005h,003h,010h,000h,001h,002h,010h,000h,005h,003h,010h,000h,001h,002h,010h	; a5b1  ................
	defb 000h,005h,003h,010h,000h,001h,002h,010h,000h,001h,003h,011h,001h,003h,002h,010h	; a5c1  ................
	defb 001h,003h,003h,010h,001h,003h,002h,010h,001h,003h,003h,010h,001h,003h,002h,010h	; a5d1  ................
	defb 001h,003h,003h,010h,001h,003h,002h,010h,001h,003h,003h,007h,001h,003h,0ffh,000h	; a5e1  ................
	defb 01ch,002h,007h,001h,01ah,003h,001h,000h,019h,003h,001h,001h,019h,003h,001h,000h	; a5f1  ................
	defb 019h,003h,001h,001h,019h,003h,001h,000h,019h,003h,001h,001h,01ah,002h,007h,000h	; a601  ................
	defb 01ch,003h,009h,001h,01ah,003h,001h,000h,01ah,003h,001h,001h,01ah,003h,001h,000h	; a611  ................
	defb 01ah,003h,001h,001h,01ah,003h,001h,000h,01ah,003h,001h,001h,01ah,003h,001h,000h	; a621  ................
	defb 01ah,003h,001h,001h,01ah,003h,001h,000h,01ah,003h,001h,001h,01bh,002h,00ah,001h	; a631  ................
	defb 001h,0ffh,000h,00ah,002h,007h,001h,007h,003h,005h,000h,005h,002h,003h,001h,003h	; a641  ................
	defb 003h,001h,000h,002h,003h,001h,001h,003h,002h,003h,000h,005h,003h,005h,001h,007h	; a651  ................
	defb 002h,007h,000h,01bh,003h,001h,001h,012h,003h,001h,000h,012h,003h,001h,001h,012h	; a661  ................
	defb 003h,001h,000h,012h,003h,001h,001h,012h,003h,001h,000h,012h,003h,001h,001h,012h	; a671  ................
	defb 003h,001h,000h,012h,003h,001h,001h,01ah,003h,001h,000h,01ah,003h,001h,001h,01ah	; a681  ................
	defb 003h,001h,000h,01ah,003h,001h,001h,01ah,003h,001h,000h,01ah,003h,001h,001h,01ah	; a691  ................
	defb 003h,001h,000h,01ah,003h,001h,001h,01ah,003h,001h,000h,01ah,003h,001h,001h,01bh	; a6a1  ................
	defb 002h,00ah,001h,001h,0ffh	; a6b1

; ======================================================================
; CODIGO 0xa6b6..0xa871  (443 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== CHOQUES DE LA RONDA 8 =====
; ----------------------------------------------------------------------
choque_cuerpo:		; El cuerpo es una pared: si la nave se mete en una letra que no es fondo, vuelve a donde estaba
	ld ix,0e840h		;a6b6   ; ficha de la nave
	ld iy,0e49fh		;a6ba   ; sprite 0: y de la nave
	ld a,(iy+000h)		;a6be   ; su fila
	sub 010h		;a6c1
	srl a		;a6c3
	srl a		;a6c5
	srl a		;a6c7
	ld (0ec09h),a		;a6c9   ; de paso
	ld a,(iy+001h)		;a6cc   ; su columna
	srl a		;a6cf
	srl a		;a6d1
	srl a		;a6d3
	ld (0ec0ah),a		;a6d5   ; de paso
	ld a,(iy+000h)		;a6d8   ; y
	cp (ix+003h)		;a6db   ; y anterior
	jp c,choque_cuerpo_x		;a6de   ; baja: se miran sus pies
	ld a,(0ec09h)		;a6e1   ; de paso
	inc a			;a6e4
	inc a			;a6e5
	inc a			;a6e6
	ld (0ec09h),a		;a6e7   ; de paso
choque_cuerpo_x:		; Y de lado
	ld a,(iy+001h)		;a6ea   ; x
	cp (ix+004h)		;a6ed   ; x anterior
	jp c,choque_cuerpo_letra		;a6f0   ; a la derecha: su borde de delante
	ld a,(0ec0ah)		;a6f3   ; de paso
	inc a			;a6f6
	inc a			;a6f7
	ld (0ec0ah),a		;a6f8   ; de paso
choque_cuerpo_letra:		; La letra que toca
	ld a,(0ec09h)		;a6fb   ; de paso
	ld b,a			;a6fe
	ld hl,00000h		;a6ff
	ld de,00020h		;a702
choque_cuerpo_fila:		; 32 por fila
	add hl,de			;a705
	djnz choque_cuerpo_fila		;a706
	ld a,(0ec0ah)		;a708   ; de paso
	ld e,a			;a70b
	ld d,000h		;a70c
	add hl,de			;a70e
	ld de,0e580h		;a70f   ; bufer de la pantalla (22 filas)
	add hl,de			;a712
	ld (0ec0bh),hl		;a713   ; de paso
	ld a,(hl)			;a716
	cp 02fh		;a717
	jp nz,choque_cuerpo_vuelve		;a719   ; no es fondo
	ld hl,00020h		;a71c
	ld a,(iy+000h)		;a71f   ; y
	cp (ix+003h)		;a722   ; y anterior
	jp c,choque_cuerpo_2		;a725   ; la de debajo
	ld hl,0ffe0h		;a728   ; o la de encima
choque_cuerpo_2:		; Y la de al lado
	ld de,00001h		;a72b
	ld a,(iy+001h)		;a72e   ; x
	cp (ix+004h)		;a731   ; x anterior
	jp c,choque_cuerpo_mira		;a734   ; La segunda letra
	ld de,0ffffh		;a737
choque_cuerpo_mira:		; La segunda letra
	add hl,de			;a73a
	ex de,hl			;a73b
	ld hl,(0ec0bh)		;a73c   ; de paso
	add hl,de			;a73f
	ld a,(hl)			;a740   ; lo que dice la tabla
	cp 02fh		;a741
	jp nz,choque_cuerpo_vuelve		;a743   ; tampoco es fondo
	ld a,(iy+000h)		;a746   ; y
	ld (ix+003h),a		;a749   ; aqui se puede estar
	ld a,(iy+001h)		;a74c   ; x
	ld (ix+004h),a		;a74f   ; x anterior
	ret			;a752
choque_cuerpo_vuelve:		; A la posicion anterior
	ld a,(ix+003h)		;a753   ; y anterior
	ld (iy+000h),a		;a756   ; y
	add a,010h		;a759   ; las patas, 16 mas abajo
	ld (iy+004h),a		;a75b   ; y de las patas
	ld a,(ix+004h)		;a75e   ; x anterior
	ld (iy+001h),a		;a761   ; x
	ld (iy+005h),a		;a764   ; x de las patas
	ret			;a767
choque_cabeza:		; La nave contra la cabeza
	ld ix,0e49fh		;a768   ; sprite 0: y de la nave
	ld iy,0e4cbh		;a76c   ; sprite 11: los enemigos
	ld a,(ix+000h)		;a770   ; y
	add a,000h		;a773
	cp (iy+000h)		;a775   ; y
	jp nc,choque_cabeza_no		;a778   ; por encima
	ld a,(ix+000h)		;a77b   ; y
	add a,010h		;a77e
	cp (iy+000h)		;a780   ; y
	jp c,choque_cabeza_no		;a783   ; por debajo
	ld a,(ix+001h)		;a786   ; x
	add a,0f8h		;a789
	cp (iy+001h)		;a78b   ; x
	jp nc,choque_cabeza_no		;a78e   ; por la izquierda
	ld a,(ix+001h)		;a791   ; x
	add a,010h		;a794
	cp (iy+001h)		;a796   ; x
	jp c,choque_cabeza_no		;a799   ; por la derecha
	ld a,002h		;a79c   ; la nave estalla
	ld (0e841h),a		;a79e   ; nave: 0 colocar, 1 volando, 2 estallando
choque_cabeza_no:		; Los disparos contra la cabeza
	ld (0ebbeh),iy		;a7a1   ; sprite del enemigo que se mira
	call golpes_cabeza		;a7a5   ; golpes_cabeza: Nueve disparos
	ret			;a7a8
golpes_cabeza:		; Nueve disparos
	ld ix,0eae0h		;a7a9   ; una ficha antes de las bombas
	ld iy,0e4a3h		;a7ad   ; sprite 1
	ld b,009h		;a7b1
golpe_cabeza:		; En vuelo?
	dec b			;a7b3
	ld a,b			;a7b4
	cp 0ffh		;a7b5
	ret z			;a7b7
	ld de,00010h		;a7b8
	add ix,de		;a7bb
	ld de,00004h		;a7bd
	add iy,de		;a7c0
	ld a,(ix+000h)		;a7c2   ; disparo: 0 libre, 1 en vuelo, 2 a borrar
	cp 001h		;a7c5
	jp nz,golpe_cabeza		;a7c7   ; no
	ld a,(ix+001h)		;a7ca   ; que disparo es (para el danio)
	cp 003h		;a7cd
	jp z,culebra_cae		;a7cf   ; la bomba inteligente la mata de una
	ld l,(ix+001h)		;a7d2   ; que disparo es (para el danio)
	ld h,000h		;a7d5
	add hl,hl			;a7d7
	ld de,0a88ch		;a7d8   ; Medio alto y medio ancho de cada disparo
	add hl,de			;a7db
	ld a,(hl)			;a7dc   ; medio alto
	ld (0ebc0h),a		;a7dd   ; caja del choque: y menor
	ld (0ebc1h),a		;a7e0   ; caja del choque: y mayor
	inc hl			;a7e3
	ld a,(hl)			;a7e4   ; medio ancho
	ld (0ebc2h),a		;a7e5   ; caja del choque: x menor
	ld (0ebc3h),a		;a7e8   ; caja del choque: x mayor
	ld hl,0ebc0h		;a7eb   ; caja del choque: y menor
	ld a,(iy+000h)		;a7ee   ; y
	sub 008h		;a7f1
	sub (hl)			;a7f3
	ld (hl),a			;a7f4
	ld hl,0ebc1h		;a7f5   ; caja del choque: y mayor
	ld a,(iy+000h)		;a7f8   ; la caja: el disparo, con 8 puntos y su tamano a cada lado
	add a,008h		;a7fb
	add a,(hl)			;a7fd
	ld (hl),a			;a7fe
	ld hl,0ebc2h		;a7ff   ; caja del choque: x menor
	ld a,(iy+001h)		;a802   ; x
	sub 008h		;a805
	sub (hl)			;a807
	ld (hl),a			;a808
	ld hl,0ebc3h		;a809   ; caja del choque: x mayor
	ld a,(iy+001h)		;a80c   ; x
	add a,008h		;a80f
	add a,(hl)			;a811
	ld (hl),a			;a812
	ld de,(0ebbeh)		;a813   ; sprite del enemigo que se mira
	ld hl,0ebc0h		;a817   ; caja del choque: y menor
	ld a,(de)			;a81a
	cp (hl)			;a81b
	jp c,golpe_cabeza		;a81c   ; por encima
	ld hl,0ebc1h		;a81f   ; caja del choque: y mayor
	ld a,(de)			;a822
	cp (hl)			;a823
	jp nc,golpe_cabeza		;a824   ; por debajo
	inc de			;a827
	ld hl,0ebc2h		;a828   ; caja del choque: x menor
	ld a,(de)			;a82b
	cp (hl)			;a82c
	jp c,golpe_cabeza		;a82d   ; por la izquierda
	ld hl,0ebc3h		;a830   ; caja del choque: x mayor
	ld a,(de)			;a833
	cp (hl)			;a834
	jp nc,golpe_cabeza		;a835   ; por la derecha
	ld l,(ix+001h)		;a838   ; que disparo es (para el danio)
	ld h,000h		;a83b
	ld de,0a883h		;a83d   ; 2
	add hl,de			;a840
	ld a,(hl)			;a841   ; se gasta o sigue
	ld (ix+000h),a		;a842   ; disparo: 0 libre, 1 en vuelo, 2 a borrar
	ld l,(ix+001h)		;a845   ; que disparo es (para el danio)
	ld h,000h		;a848
	ld de,0a871h		;a84a   ; Danio
	add hl,de			;a84d
	ld a,(hl)			;a84e   ; lo que dice la tabla
	ld (0e53eh),a		;a84f   ; contador del bucle
	ld a,(0f046h)		;a852   ; el danio que lleva
	add a,(hl)			;a855   ; mas el de este disparo
	ld (0f046h),a		;a856   ; dano que lleva la culebra
	ld c,a			;a859
	ld a,(0ed7bh)		;a85a   ; culebra de la ronda 8
	ld l,a			;a85d
	ld h,000h		;a85e
	ld de,0a87ah		;a860   ; Lo que aguanta cada una de las nueve
	add hl,de			;a863
	ld a,(hl)			;a864   ; lo que aguanta esta culebra
	cp c			;a865
	ret nc			;a866   ; aguanta
culebra_cae:		; Cae: a por la siguiente
	ld a,000h		;a867
	ld (0ed7dh),a		;a869   ; ronda 8: 0 montar, 1 culebra, 2 final
	ld (ix+000h),002h		;a86c   ; disparo: 0 libre, 1 en vuelo, 2 a borrar
	ret			;a870

; ----------------------------------------------------------------------
; DATOS danio_culebra: Danio: 8, 8, 8 (fuego), 4 (inteligente, no se llega a
;   usar), de una (pesada), 2, 4, 8 y 4
;   0xa871..0xa87a  (9 bytes)
DATA_danio_culebra:
	defb 008h,008h,008h,004h,0ffh,002h,004h,008h,004h	; a871  .........

; ----------------------------------------------------------------------
; DATOS culebra_vida: Lo que aguanta cada una de las nueve
;   0xa87a..0xa883  (9 bytes)
DATA_culebra_vida:
	defb 008h,010h,020h,040h,040h,040h,040h,040h,030h	; a87a  .. @@@@@0

; ----------------------------------------------------------------------
; DATOS disparo_tras_culebra: 2: se gasta; 1: sigue
;   0xa883..0xa88c  (9 bytes)
DATA_disparo_tras_culebra:
	defb 002h,002h,001h,002h,001h,002h,002h,002h,002h	; a883  .........

; ----------------------------------------------------------------------
; DATOS caja_culebra: Medio alto y medio ancho de cada disparo
;   0xa88c..0xa89e  (18 bytes)
DATA_caja_culebra:
	defb 003h,008h	; a88c
	defb 003h,008h	; a88e
	defb 003h,008h	; a890
	defb 003h,008h	; a892
	defb 00fh,00fh	; a894
	defb 00fh,00ah	; a896
	defb 014h,00ah	; a898
	defb 00fh,00ah	; a89a
	defb 004h,004h	; a89c

; ======================================================================
; CODIGO 0xa89e..0xaa01  (355 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL FINAL =====
; ----------------------------------------------------------------------
final:		; La nave gigante entra por la derecha, le brilla la cabina y pasan los creditos
	ld a,(0ebe8h)		;a89e   ; final: a los creditos
	or a			;a8a1
	jr nz,final_texto		;a8a2   ; ya toca el texto
	call campo_vacio		;a8a4   ; campo_vacio: 704 letras 0x2F
	call entra_gigante		;a8a7   ; entra_gigante: El dibujo entra por la derecha, una columna cada diez vueltas
	call campo_a_pantalla		;a8aa   ; campo_a_pantalla: Las 22 filas del bufer a la pantalla
	ret			;a8ad
final_texto:		; El texto
	call creditos		;a8ae   ; creditos: Suben una fila cada 17 vueltas, detras del dibujo
	ret			;a8b1
creditos:		; Suben una fila cada 17 vueltas, detras del dibujo
	ld a,(0f021h)		;a8b2   ; creditos: en marcha
	or a			;a8b5
	jp nz,creditos_pinta		;a8b6   ; ya en marcha
	ld hl,0c000h		;a8b9   ; desde el dibujo
	ld (0f01fh),hl		;a8bc   ; creditos: por donde van
creditos_pinta:		; 24 filas desde donde van
	ld hl,(0f01fh)		;a8bf   ; creditos: por donde van
	ld de,01800h		;a8c2
	ld bc,00300h		;a8c5
	call 0005ch		;a8c8   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ld a,(0f01eh)		;a8cb   ; creditos: acabados
	or a			;a8ce
	ret nz			;a8cf   ; acabados
	ld a,(0f01ch)		;a8d0   ; creditos: cuadros
	inc a			;a8d3
	ld (0f01ch),a		;a8d4   ; creditos: cuadros
	cp 011h		;a8d7   ; 17 vueltas
	ret nz			;a8d9
	ld a,000h		;a8da
	ld (0f01ch),a		;a8dc   ; creditos: cuadros
	ld a,001h		;a8df
	ld (0f021h),a		;a8e1   ; creditos: en marcha
	ld a,(0f01dh)		;a8e4   ; creditos: filas
	inc a			;a8e7
	ld (0f01dh),a		;a8e8   ; creditos: filas
	cp 061h		;a8eb   ; 97 filas
	jp z,creditos_fin		;a8ed   ; 500 cuadros con el ultimo letrero y otra vez la ronda 1
	ld hl,(0f01fh)		;a8f0   ; creditos: por donde van
	ld de,00020h		;a8f3   ; una fila mas abajo
	add hl,de			;a8f6
	ld (0f01fh),hl		;a8f7   ; creditos: por donde van
	ret			;a8fa
creditos_fin:		; 500 cuadros con el ultimo letrero y otra vez la ronda 1
	ld a,001h		;a8fb
	ld (0f01eh),a		;a8fd   ; creditos: acabados
	ld hl,001f4h		;a900   ; 500 cuadros
	call 04308h		;a903   ; espera: HL cuadros parado
	call 04318h		;a906   ; pantalla_limpia: Borde negro, letras a 0 y sprites fuera
	ld a,004h		;a909   ; modo 4: fin de ronda
	ld (0e2f0h),a		;a90b   ; modo: 0 portada y entrada, 1 ronda, 2 tienda, 3 ronda 8, 4 fin de ronda
	ld a,000h		;a90e
	ld (0e2efh),a		;a910   ; no se ha perdido ninguna nave
	call 04985h		;a913   ; calla: Silencio, guardando los registros
	ld hl,00078h		;a916   ; dos segundos
	call 04308h		;a919   ; espera: HL cuadros parado
	ret			;a91c
entra_gigante:		; El dibujo entra por la derecha, una columna cada diez vueltas
	ld bc,00020h		;a91d
	ld ix,0e59fh		;a920
	ld iy,0c000h		;a924   ; mapa de la ronda
	ld a,(0ebddh)		;a928   ; cuantas columnas
	ld e,a			;a92b
	ld d,000h		;a92c
	add iy,de		;a92e
	ld a,(0ebddh)		;a930   ; final: columnas que han entrado
	ld (0ebdeh),a		;a933   ; final: columnas por pintar
entra_columna:		; 22 filas
	ld e,016h		;a936
	ld (0ebe0h),ix		;a938   ; final: columna de la pantalla
	ld (0ebe2h),iy		;a93c   ; final: columna del dibujo
entra_letra:		; Una
	ld a,(iy+000h)		;a940
	ld (ix+000h),a		;a943
	add ix,bc		;a946
	add iy,bc		;a948
	dec e			;a94a
	jp nz,entra_letra		;a94b   ; Una
	ld a,(0ebdeh)		;a94e   ; final: columnas por pintar
	or a			;a951
	jp z,entra_brilla		;a952   ; no quedan
	dec a			;a955
	ld (0ebdeh),a		;a956   ; final: columnas por pintar
	ld ix,(0ebe0h)		;a959   ; final: columna de la pantalla
	ld iy,(0ebe2h)		;a95d   ; final: columna del dibujo
	dec ix		;a961   ; la columna anterior
	dec iy		;a963
	jp entra_columna		;a965
entra_brilla:		; Ya ha entrado: el destello
	ld a,(0ebdfh)		;a968   ; final: ya ha entrado
	or a			;a96b
	jp z,entra_cuenta		;a96c   ; Diez vueltas por columna
	ld a,(0ebe8h)		;a96f   ; final: a los creditos
	or a			;a972
	call z,destello		;a973   ; destello: Quince dibujos de 4 por 4 letras, diez vueltas cada uno
	ret			;a976
entra_cuenta:		; Diez vueltas por columna
	ld a,(0ebe4h)		;a977   ; final: cuadros
	inc a			;a97a
	ld (0ebe4h),a		;a97b   ; final: cuadros
	cp 00ah		;a97e
	ret nz			;a980
	ld a,000h		;a981
	ld (0ebe4h),a		;a983   ; final: cuadros
	ld a,(0ebddh)		;a986   ; final: columnas que han entrado
	inc a			;a989
	ld (0ebddh),a		;a98a   ; final: columnas que han entrado
	ld (0ebdeh),a		;a98d   ; final: columnas por pintar
	cp 01fh		;a990   ; 31 columnas
	ret nz			;a992
	ld a,001h		;a993   ; ya esta dentro
	ld (0ebdfh),a		;a995   ; final: ya ha entrado
	ret			;a998
destello:		; Quince dibujos de 4 por 4 letras, diez vueltas cada uno
	ld ix,0e631h		;a999   ; donde esta el destello en el bufer
	ld a,(0ebe7h)		;a99d   ; final: dibujo del destello
	ld iy,0acc1h		;a9a0   ; 16 letras por dibujo
	sla a		;a9a4
	sla a		;a9a6
	sla a		;a9a8
	sla a		;a9aa
	ld e,a			;a9ac
	ld d,000h		;a9ad
	add iy,de		;a9af
	ld b,004h		;a9b1
destello_fila:		; Cuatro letras
	ld a,(iy+000h)		;a9b3
	ld (ix+000h),a		;a9b6
	inc iy		;a9b9
	inc ix		;a9bb
	ld a,(iy+000h)		;a9bd
	ld (ix+000h),a		;a9c0
	inc iy		;a9c3
	inc ix		;a9c5
	ld a,(iy+000h)		;a9c7
	ld (ix+000h),a		;a9ca
	inc iy		;a9cd
	inc ix		;a9cf
	ld a,(iy+000h)		;a9d1
	ld (ix+000h),a		;a9d4
	inc iy		;a9d7
	ld de,0001dh		;a9d9
	add ix,de		;a9dc
	dec b			;a9de
	jp nz,destello_fila		;a9df   ; Cuatro letras
	ld a,(0ebe5h)		;a9e2   ; final: cuadros del destello
	inc a			;a9e5
	ld (0ebe5h),a		;a9e6   ; final: cuadros del destello
	cp 00ah		;a9e9   ; diez vueltas
	ret nz			;a9eb
	ld a,000h		;a9ec
	ld (0ebe5h),a		;a9ee   ; final: cuadros del destello
	ld a,(0ebe7h)		;a9f1   ; final: dibujo del destello
	inc a			;a9f4
	ld (0ebe7h),a		;a9f5   ; final: dibujo del destello
	cp 00fh		;a9f8   ; quince dibujos
	ret c			;a9fa
	ld a,001h		;a9fb   ; al texto
	ld (0ebe8h),a		;a9fd   ; final: a los creditos
	ret			;aa00

; ----------------------------------------------------------------------
; DATOS gigante: El dibujo del final: 22 filas de 32 letras
;   0xaa01..0xacc1  (704 bytes)
DATA_gigante:
	defb 035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h	; aa01  55555555555555555555555555555555
	defb 035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,040h,041h,042h,043h,044h,045h,045h,046h,047h,048h,049h,035h,035h,035h,035h,035h,035h,035h	; aa21  55555555555555@ABCDEEFGHI5555555
	defb 035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,050h,051h,052h,053h,054h,055h,056h,056h,057h,058h,059h,05ah,036h,035h,035h,035h,035h,035h,035h	; aa41  5555555555555PQRSTUVVWXYZ6555555
	defb 035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,060h,061h,062h,063h,079h,069h,037h,038h,039h,06ch,06ch,064h,065h,066h,067h,068h,035h,035h,035h,035h,035h	; aa61  55555555555`abcyi789lldefgh55555
	defb 035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,070h,071h,072h,073h,076h,077h,078h,06ch,06ch,06ch,06ch,06ch,064h,065h,03dh,074h,075h,035h,035h,035h,035h,035h	; aa81  5555555555pqrsvwxlllllde=tu55555
	defb 035h,035h,035h,035h,035h,035h,035h,035h,035h,03ah,04bh,080h,087h,088h,089h,06ch,06ch,06ch,06ch,06ch,06ch,06ch,064h,065h,03dh,04dh,081h,082h,035h,035h,035h,035h	; aaa1  555555555:K....lllllllde=M..5555
	defb 035h,035h,035h,035h,035h,035h,035h,035h,03ah,04bh,0bah,085h,086h,06ch,06ch,06ch,06ch,06ch,06ch,06ch,06ch,06ch,03bh,03ch,03dh,04dh,03eh,03fh,035h,035h,035h,035h	; aac1  55555555:K...lllllllll.<=M>?5555
	defb 035h,035h,035h,035h,035h,035h,035h,04ah,04bh,04ch,083h,084h,06ch,06ch,06ch,06ch,06ch,06ch,06ch,06ch,06ch,06dh,07fh,08ch,08dh,04dh,04eh,04fh,035h,035h,035h,035h	; aae1  5555555JKL..lllllllllm...MNO5555
	defb 035h,035h,035h,035h,035h,035h,05bh,05ch,05dh,097h,098h,06ch,06ch,06ch,06ch,06ch,06ch,06ch,06ch,06ch,06dh,07fh,08ch,08dh,08eh,08fh,05eh,05fh,035h,035h,035h,035h	; ab01  555555[\]..lllllllllm.....^_5555
	defb 035h,035h,035h,035h,035h,035h,06ah,06bh,06ch,06ch,06ch,06ch,06ch,06ch,06ch,06ch,06ch,06ch,06ch,06dh,07fh,08ch,08dh,08eh,08fh,0bdh,06eh,06fh,035h,035h,035h,035h	; ab21  555555jklllllllllllm......no5555
	defb 035h,035h,035h,035h,035h,07ah,07bh,07ch,07dh,07dh,07dh,07dh,07dh,07dh,07dh,07dh,07dh,07dh,07eh,07fh,08ch,08dh,08eh,08fh,0bdh,0bdh,09eh,09fh,035h,035h,035h,035h	; ab41  55555z{|}}}}}}}}}}~.........5555
	defb 035h,035h,035h,035h,035h,08ah,08bh,08bh,08bh,08bh,08bh,08bh,08bh,08bh,08bh,08bh,08bh,08bh,08bh,08ch,08dh,08eh,08fh,0bdh,0bdh,0bdh,09eh,09fh,035h,035h,035h,035h	; ab61  55555.......................5555
	defb 035h,035h,035h,035h,035h,099h,09ah,09ah,09ah,09ah,09ah,09ah,09ah,09ah,09ah,09ah,09ah,09ah,09ah,09bh,09ch,09dh,0bdh,0bdh,0bdh,0bdh,09eh,09fh,035h,035h,035h,035h	; ab81  55555.......................5555
	defb 035h,035h,035h,035h,035h,0aah,0abh,0ach,0ach,0ach,0ach,0ach,0ach,0ach,0ach,0ach,0ach,0ach,0ach,0adh,0dch,0cbh,0cch,0bdh,0bdh,0bdh,0aeh,0afh,035h,035h,035h,035h	; aba1  55555.......................5555
	defb 035h,035h,035h,035h,035h,0bbh,0bch,0d9h,0d9h,0d9h,0d9h,0d9h,0d9h,0d9h,0d9h,0d9h,0d9h,0d9h,0d9h,0dah,0dbh,0dch,0cbh,0cch,0bdh,0bdh,0beh,0bfh,035h,035h,035h,035h	; abc1  55555.......................5555
	defb 035h,035h,035h,035h,035h,0c8h,0c9h,0cah,0d9h,0d9h,0d9h,0d9h,0d9h,0d9h,0d9h,0d9h,0d9h,0d9h,0d9h,0d9h,0dah,0dbh,0dch,0ddh,0cch,0cdh,0ceh,0cfh,035h,035h,035h,035h	; abe1  55555.......................5555
	defb 035h,035h,035h,035h,035h,035h,0d5h,0d6h,0d7h,0d8h,0d9h,0d9h,0d9h,0d9h,0d9h,0d9h,0d9h,0d9h,0d9h,0d9h,0d9h,0dah,0dbh,0dch,0ddh,0deh,0dfh,035h,035h,035h,035h,035h	; ac01  555555.....................55555
	defb 035h,035h,035h,035h,035h,035h,035h,0e5h,0e6h,0e7h,0e8h,0e9h,0eah,0eah,0eah,0eah,0eah,0eah,0eah,0eah,0eah,0ebh,0ech,0edh,0eeh,0efh,035h,035h,035h,035h,035h,035h	; ac21  5555555...................555555
	defb 035h,035h,035h,035h,035h,035h,035h,035h,0f7h,0f8h,0f9h,0fah,0fbh,0fbh,0fbh,0fbh,0fbh,0fbh,0fbh,0fbh,0fbh,0fch,0fdh,0feh,0ffh,035h,035h,035h,035h,035h,035h,035h	; ac41  55555555.................5555555
	defb 035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h	; ac61  55555555555555555555555555555555
	defb 035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h	; ac81  55555555555555555555555555555555
	defb 035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h,035h	; aca1  55555555555555555555555555555555

; ----------------------------------------------------------------------
; DATOS destello_dibujos: Quince dibujos de 4 por 4 letras
;   0xacc1..0xadb1  (240 bytes)
DATA_destello_dibujos:
	defb 06ch,06ch,06ch,06ch	; acc1
	defb 06ch,06ch,06ch,06ch	; acc5
	defb 06ch,06ch,06ch,06ch	; acc9
	defb 06ch,06ch,06ch,06dh	; accd
	defb 06ch,06ch,06ch,06ch	; acd1
	defb 06ch,0a9h,06ch,06ch	; acd5
	defb 06ch,06ch,06ch,06ch	; acd9
	defb 06ch,06ch,06ch,06dh	; acdd
	defb 06ch,06ch,06ch,06ch	; ace1
	defb 06ch,0a7h,0a8h,06ch	; ace5
	defb 06ch,0b7h,0b8h,06ch	; ace9
	defb 06ch,06ch,06ch,06dh	; aced
	defb 06ch,06ch,06ch,06ch	; acf1
	defb 094h,06ch,096h,06ch	; acf5
	defb 0a4h,0a5h,0a6h,06ch	; acf9
	defb 06ch,06ch,06ch,06dh	; acfd
	defb 06ch,06ch,06ch,06ch	; ad01
	defb 091h,06ch,093h,06ch	; ad05
	defb 0a1h,0a2h,0a3h,06ch	; ad09
	defb 06ch,06ch,06ch,06dh	; ad0d
	defb 06ch,06ch,06ch,06ch	; ad11
	defb 094h,06ch,090h,06ch	; ad15
	defb 0a4h,0a5h,0a0h,06ch	; ad19
	defb 06ch,06ch,06ch,06dh	; ad1d
	defb 06ch,06ch,06ch,06ch	; ad21
	defb 091h,06ch,093h,06ch	; ad25
	defb 0a1h,0a2h,0a3h,06ch	; ad29
	defb 06ch,06ch,06ch,06dh	; ad2d
	defb 06ch,06ch,06ch,06ch	; ad31
	defb 094h,06ch,090h,06ch	; ad35
	defb 0a4h,0a5h,0a0h,06ch	; ad39
	defb 06ch,06ch,06ch,06dh	; ad3d
	defb 06ch,06ch,06ch,06ch	; ad41
	defb 091h,06ch,093h,06ch	; ad45
	defb 0a1h,0a2h,0a3h,06ch	; ad49
	defb 06ch,06ch,06ch,06dh	; ad4d
	defb 06ch,06ch,06ch,06ch	; ad51
	defb 094h,06ch,090h,06ch	; ad55
	defb 0a4h,0a5h,0a0h,06ch	; ad59
	defb 06ch,06ch,06ch,06dh	; ad5d
	defb 06ch,06ch,095h,06ch	; ad61
	defb 091h,06ch,0b6h,06ch	; ad65
	defb 0a1h,0b9h,0c6h,06ch	; ad69
	defb 06ch,06ch,092h,06dh	; ad6d
	defb 06ch,06ch,0f6h,06ch	; ad71
	defb 094h,0c7h,0b5h,0c7h	; ad75
	defb 0a4h,0a5h,0c5h,06ch	; ad79
	defb 06ch,06ch,0f6h,06dh	; ad7d
	defb 06ch,0b2h,06ch,06ch	; ad81
	defb 06ch,0b3h,0b4h,06ch	; ad85
	defb 0c2h,0c3h,0c4h,06ch	; ad89
	defb 06ch,06ch,06ch,06dh	; ad8d
	defb 06ch,06ch,06ch,06ch	; ad91
	defb 06ch,0d3h,0d4h,06ch	; ad95
	defb 06ch,0e3h,0e4h,06ch	; ad99
	defb 06ch,06ch,06ch,06dh	; ad9d
	defb 06ch,06ch,06ch,06ch	; ada1
	defb 06ch,06ch,06ch,06ch	; ada5
	defb 06ch,06ch,06ch,06ch	; ada9
	defb 06ch,06ch,06ch,06dh	; adad

; ======================================================================
; CODIGO 0xadb1..0xadd5  (36 bytes)
; ======================================================================


creditos_a_ram:		; Despliega el texto detras del dibujo: 0xBB son ocho huecos y 0xAA el final; lo demas va de ocho en ocho
	ld hl,0add5h		;adb1   ; El final contado y los creditos, 98 filas
	ld de,0c2c0h		;adb4   ; creditos
creditos_trozo:		; Ocho letras
	ld b,008h		;adb7
	ld a,(hl)			;adb9
	cp 0aah		;adba
	jr z,creditos_ya		;adbc   ; se acabo
	cp 0bbh		;adbe
	jr z,creditos_huecos		;adc0   ; ocho huecos
creditos_copia:		; Tal cual
	ld a,(hl)			;adc2
	ld (de),a			;adc3
	inc hl			;adc4
	inc de			;adc5
	djnz creditos_copia		;adc6
	jr creditos_trozo		;adc8
creditos_huecos:		; Ocho ceros
	ld a,000h		;adca
	ld (de),a			;adcc
	inc de			;adcd
	djnz creditos_huecos		;adce
	inc hl			;add0
	jp creditos_trozo		;add1
creditos_ya:		; Desplegado
	ret			;add4

; ----------------------------------------------------------------------
; DATOS creditos_texto: El final contado y los creditos, 98 filas; el marcador
;   de fin 0xAA esta en 0xB235
;   0xadd5..0xb236  (1121 bytes)
DATA_creditos_texto:
	defb 0bbh,0bbh,0bbh,0bbh,000h,00fh,010h,001h,0f5h,00fh,010h,001h,000h,027h,014h,008h	; add5  .............'..
	defb 005h,000h,010h,00ch,001h,019h,005h,012h,028h,000h,008h,001h,013h,000h,00eh,00fh	; ade5  ........(.......
	defb 017h,000h,000h,000h,0bbh,0bbh,0bbh,0bbh,000h,004h,005h,013h,014h,012h,00fh,019h	; adf5  ................
	defb 005h,004h,000h,014h,008h,005h,000h,009h,00eh,016h,001h,004h,009h,00eh,007h,000h	; ae05  ................
	defb 001h,012h,00dh,019h,000h,000h,000h,000h,0bbh,0bbh,0bbh,0bbh,000h,001h,00eh,004h	; ae15  ................
	defb 000h,012h,005h,013h,014h,00fh,012h,005h,004h,000h,010h,005h,001h,003h,005h,000h	; ae25  ................
	defb 014h,00fh,000h,014h,008h,005h,000h,000h,000h,000h,000h,000h,0bbh,0bbh,0bbh,0bbh	; ae35  ................
	defb 000h,02dh,006h,001h,00eh,014h,001h,013h,019h,000h,01ah,00fh,00eh,005h,02dh,029h	; ae45  .-............-)
	defb 0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,000h,008h,00fh,017h,005h,016h	; ae55  ................
	defb 005h,012h,034h,000h,008h,005h,000h,008h,001h,013h,000h,00dh,009h,018h,005h,004h	; ae65  ..4.............
	defb 000h,000h,0bbh,0bbh,0bbh,0bbh,0bbh,000h,005h,00dh,00fh,014h,009h,00fh,00eh,013h	; ae75  ................
	defb 000h,002h,005h,003h,001h,015h,013h,005h,000h,008h,009h,013h,000h,00ch,00fh,00eh	; ae85  ................
	defb 007h,000h,000h,000h,000h,000h,000h,0bbh,0bbh,0bbh,0bbh,000h,00ch,00fh,013h,014h	; ae95  ................
	defb 000h,006h,001h,014h,008h,005h,012h,000h,017h,001h,013h,000h,014h,008h,005h,000h	; aea5  ................
	defb 003h,008h,009h,005h,006h,000h,00fh,006h,000h,000h,000h,0bbh,0bbh,0bbh,0bbh,000h	; aeb5  ................
	defb 014h,008h,005h,000h,005h,00eh,005h,00dh,019h,000h,006h,00fh,012h,003h,005h,013h	; aec5  ................
	defb 029h,000h,000h,000h,000h,000h,000h,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh	; aed5  )...............
	defb 000h,00fh,00eh,005h,000h,002h,015h,012h,00eh,009h,00eh,007h,000h,011h,015h,005h	; aee5  ................
	defb 013h,014h,009h,00fh,00eh,000h,014h,008h,001h,014h,000h,000h,000h,000h,000h,000h	; aef5  ................
	defb 0bbh,0bbh,0bbh,0bbh,000h,017h,009h,00ch,00ch,000h,012h,005h,00dh,001h,009h,00eh	; af05  ................
	defb 000h,017h,009h,014h,008h,000h,008h,009h,00dh,000h,015h,00eh,014h,009h,00ch,000h	; af15  ................
	defb 000h,000h,000h,000h,0bbh,0bbh,0bbh,0bbh,000h,008h,009h,013h,000h,004h,019h,009h	; af25  ................
	defb 00eh,007h,000h,004h,001h,019h,013h,029h,029h,029h,029h,029h,000h,02dh,017h,001h	; af35  .......))))).-..
	defb 013h,000h,00dh,019h,000h,000h,000h,000h,0bbh,0bbh,0bbh,0bbh,000h,016h,009h,003h	; af45  ................
	defb 014h,00fh,012h,019h,000h,012h,005h,001h,00ch,00ch,019h,000h,017h,00fh,012h,014h	; af55  ................
	defb 008h,000h,014h,008h,005h,000h,000h,000h,000h,000h,000h,000h,0bbh,0bbh,0bbh,0bbh	; af65  ................
	defb 000h,010h,012h,009h,003h,005h,000h,009h,000h,008h,001h,004h,000h,014h,00fh,000h	; af75  ................
	defb 010h,001h,019h,000h,02bh,02dh,000h,000h,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh	; af85  ....+-..........
	defb 0bbh,0bbh,000h,000h,000h,000h,014h,008h,005h,000h,000h,005h,00eh,004h,000h,000h	; af95  ................
	defb 000h,000h,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh	; afa5  ................
	defb 000h,000h,000h,000h,000h,013h,014h,001h,006h,006h,000h,02ah,000h,000h,000h,000h	; afb5  ...........*....
	defb 0bbh,0bbh,0bbh,0bbh,0bbh,000h,000h,000h,010h,012h,00fh,007h,012h,001h,00dh,00dh	; afc5  ................
	defb 005h,004h,000h,002h,019h,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,000h,000h,000h,015h	; afd5  ................
	defb 00ch,014h,012h,005h,000h,00dh,001h,00eh,000h,000h,000h,000h,0bbh,0bbh,0bbh,0bbh	; afe5  ................
	defb 0bbh,0bbh,000h,000h,000h,010h,015h,013h,008h,000h,006h,015h,00bh,001h,01ah,001h	; aff5  ................
	defb 017h,001h,000h,010h,00fh,010h,000h,000h,000h,000h,0bbh,0bbh,0bbh,0bbh,0bbh,000h	; b005  ................
	defb 000h,000h,002h,00fh,013h,013h,000h,008h,009h,012h,00fh,019h,015h,00bh,009h,0bbh	; b015  ................
	defb 0bbh,0bbh,0bbh,0bbh,0bbh,000h,000h,000h,01fh,02ah,01eh,01bh,000h,00eh,00fh,000h	; b025  .........*......
	defb 019h,015h,009h,003h,008h,009h,000h,000h,000h,000h,000h,000h,000h,0bbh,0bbh,0bbh	; b035  ................
	defb 0bbh,0bbh,000h,000h,000h,00bh,00fh,002h,001h,019h,001h,013h,008h,009h,000h,013h	; b045  ................
	defb 005h,00eh,013h,005h,009h,000h,000h,000h,000h,000h,0bbh,0bbh,0bbh,0bbh,0bbh,000h	; b055  ................
	defb 000h,000h,00fh,010h,001h,0f5h,00fh,010h,001h,000h,014h,001h,00bh,001h,00bh,00fh	; b065  ................
	defb 000h,02eh,000h,000h,000h,000h,000h,0bbh,0bbh,0bbh,0bbh,000h,000h,000h,004h,005h	; b075  ................
	defb 013h,009h,007h,00eh,005h,004h,000h,002h,019h,000h,000h,0bbh,0bbh,0bbh,0bbh,0bbh	; b085  ................
	defb 0bbh,0bbh,000h,000h,000h,007h,005h,000h,007h,005h,000h,007h,005h,000h,00eh,00fh	; b095  ................
	defb 000h,014h,005h,012h,001h,01ah,00fh,015h,000h,000h,0bbh,000h,000h,000h,000h,029h	; b0a5  ...............)
	defb 000h,000h,000h,000h,029h,000h,000h,000h,000h,000h,000h,0bbh,0bbh,000h,000h,000h	; b0b5  ....)...........
	defb 00bh,009h,004h,034h,000h,014h,005h,014h,029h,000h,01bh,01bh,01fh,0bbh,0bbh,0bbh	; b0c5  ...4....).......
	defb 0bbh,0bbh,000h,000h,000h,00dh,015h,013h,009h,003h,000h,002h,019h,000h,000h,000h	; b0d5  ................
	defb 000h,000h,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,000h,000h,000h,013h,019h,015h,015h	; b0e5  ................
	defb 014h,001h,000h,003h,019h,001h,00eh,000h,01eh,01bh,000h,000h,000h,000h,000h,000h	; b0f5  ................
	defb 000h,0bbh,0bbh,0bbh,0bbh,000h,000h,000h,004h,009h,012h,005h,003h,014h,005h,004h	; b105  ................
	defb 000h,002h,019h,000h,000h,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,000h,000h,000h,00dh	; b115  ................
	defb 012h,029h,000h,00bh,015h,00dh,001h,002h,005h,000h,000h,000h,0bbh,0bbh,0bbh,0bbh	; b125  .)..............
	defb 0bbh,000h,000h,000h,013h,010h,005h,003h,009h,001h,00ch,000h,014h,008h,001h,00eh	; b135  ................
	defb 00bh,013h,000h,014h,00fh,000h,000h,000h,000h,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,000h	; b145  ................
	defb 000h,000h,014h,001h,003h,00bh,019h,000h,003h,019h,001h,00eh,000h,000h,000h,0bbh	; b155  ................
	defb 0bbh,0bbh,0bbh,0bbh,0bbh,000h,000h,000h,014h,001h,00bh,005h,003h,019h,001h,00eh	; b165  ................
	defb 000h,00dh,001h,00eh,000h,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,000h,000h,000h,00eh,001h	; b175  ................
	defb 00bh,001h,00bh,00fh,008h,01ah,009h,029h,010h,029h,003h,012h,005h,005h,010h,026h	; b185  .......).).....&
	defb 02ch,000h,000h,0bbh,0bbh,0bbh,0bbh,0bbh,000h,000h,000h,019h,015h,00bh,009h,00dh	; b195  ,...............
	defb 009h,000h,010h,001h,010h,001h,000h,000h,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh	; b1a5  ................
	defb 0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh	; b1b5  ................
	defb 0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh	; b1c5  ................
	defb 0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,000h,000h,000h	; b1d5  ................
	defb 010h,012h,00fh,004h,015h,003h,005h,004h,000h,002h,019h,000h,0b0h,0b1h,0c0h,0c1h	; b1e5  ................
	defb 000h,030h,031h,032h,033h,0f4h,000h,0f0h,0f1h,0f2h,0f3h,000h,000h,0bbh,0bbh,000h	; b1f5  .0123...........
	defb 000h,000h,000h,0e0h,0e1h,0e2h,0d2h,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh	; b205  ................
	defb 0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh	; b215  ................
	defb 0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh,0bbh	; b225  ................
	defb 0aah	; b235

; ----------------------------------------------------------------------
; DATOS resto_colores: Sin lector: parejas (color, cuantos) como las de
;   0x4384, que acaban en 0x11 0x19 y ceros
;   0xb236..0xb359  (291 bytes)
DATA_resto_colores:
	defb 01fh,002h,015h,001h,017h,001h,0a4h,001h,01ah,001h,01fh,004h,015h,001h,01ah,001h	; b236  ................
	defb 017h,001h,01fh,005h,015h,001h,017h,002h,01fh,005h,018h,001h,017h,001h,01fh,006h	; b246  ................
	defb 011h,008h,01fh,006h,017h,001h,01ah,001h,01fh,006h,017h,002h,01fh,006h,017h,001h	; b256  ................
	defb 015h,001h,01fh,006h,017h,001h,012h,001h,01fh,004h,08fh,001h,01fh,001h,017h,002h	; b266  ................
	defb 01fh,006h,017h,001h,087h,001h,07fh,018h,01fh,003h,08fh,004h,087h,001h,05fh,004h	; b276  .............._.
	defb 058h,001h,05ah,001h,052h,002h,04fh,008h,01fh,003h,05fh,003h,01fh,001h,04fh,001h	; b286  X.Z.R.O..._...O.
	defb 01fh,003h,05fh,003h,01fh,009h,048h,001h,011h,008h,01ah,002h,017h,001h,01fh,005h	; b296  .._...H.........
	defb 018h,001h,017h,001h,01fh,001h,05fh,003h,01fh,002h,015h,002h,017h,001h,01fh,005h	; b2a6  ......_.........
	defb 012h,001h,01ah,001h,017h,001h,01fh,005h,015h,001h,017h,001h,01fh,006h,087h,002h	; b2b6  ................
	defb 017h,001h,01fh,005h,08fh,002h,087h,003h,08fh,001h,01fh,002h,08fh,006h,01fh,002h	; b2c6  ................
	defb 08fh,002h,087h,003h,08fh,001h,01fh,003h,087h,001h,08fh,004h,01fh,002h,078h,001h	; b2d6  ..............x.
	defb 052h,002h,05ah,001h,058h,001h,05fh,003h,04fh,008h,054h,001h,04fh,001h,01fh,001h	; b2e6  R.Z.X._.O.T.O...
	defb 05fh,003h,01fh,002h,05fh,001h,01fh,002h,05fh,003h,01fh,002h,048h,002h,01fh,006h	; b2f6  _..._..._...H...
	defb 011h,008h,04fh,00eh,04ah,002h,04fh,008h,08fh,008h,05fh,002h,05ah,006h,05fh,008h	; b306  ..O.J.O..._.Z._.
	defb 085h,001h,08ah,007h,085h,001h,08ah,007h,085h,001h,08ah,007h,085h,001h,08ah,007h	; b316  ................
	defb 085h,001h,08ah,007h,011h,028h,04fh,008h,04ah,005h,04fh,00bh,08fh,008h,05ah,001h	; b326  .....(O.J.O...Z.
	defb 08ah,001h,028h,004h,02fh,002h,05fh,001h,0afh,001h,02fh,006h,08ah,007h,085h,001h	; b336  ..(./._.../.....
	defb 08ah,007h,085h,001h,08ah,007h,085h,001h,08ah,007h,085h,001h,08ah,007h,085h,001h	; b346  ................
	defb 011h,028h,012h	; b356

; ----------------------------------------------------------------------
; DATOS resto_creditos: Sin lector: los creditos desde MUSIC BY sin desplegar,
;   cuatro columnas mas a la derecha, y detras restos de otro programa
;   0xb359..0xb800  (1191 bytes)
DATA_resto_creditos:
	defb 0ffh,012h,069h,011h,019h,000h,000h,000h,000h,000h,000h,000h,000h,013h,009h,003h,000h,002h,019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b359  ..i.............................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b379  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,013h,019h,015h,015h,014h,001h,000h,003h,019h,001h,00eh,000h,01eh	; b399  ................................
	defb 01bh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b3b9  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,004h,009h,012h,005h,003h,014h,005h,004h,000h,002h,019h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b3d9  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b3f9  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,00dh,012h,029h,000h,00bh,015h,00dh,001h,002h,005h,000h,000h,000h	; b419  .....................)..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b439  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,013h,010h,005h,003h,009h,001h,00ch,000h,014h,008h,001h,00eh,00bh,013h,000h,014h,00fh,000h,000h,000h,000h	; b459  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b479  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,014h,001h,003h,00bh,019h,000h,003h,019h,001h,00eh,000h,000h,000h	; b499  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b4b9  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,014h,001h,00bh,005h,003h,019h,001h,00eh,000h,00dh,001h,00eh,000h	; b4d9  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b4f9  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,00eh,001h,00bh,001h,00bh,00fh,008h,01ah,009h,029h,010h,029h,003h	; b519  ............................).).
	defb 012h,005h,005h,010h,026h,02ch,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b539  ....&,..........................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,019h,015h,00bh,009h,00dh,009h,000h,010h,001h,010h,001h,000h,000h	; b559  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b579  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b599  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b5b9  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b5d9  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b5f9  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b619  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b639  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b659  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b679  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b699  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b6b9  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b6d9  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b6f9  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,010h,012h,00fh,004h,015h,003h,005h,004h,000h,002h,019h,000h,0b0h,0b1h,0c0h,0c1h,000h,030h,031h,032h,033h	; b719  ............................0123
	defb 0f4h,000h,0f0h,0f1h,0f2h,0f3h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0e0h,0e1h,0e2h,0d2h	; b739  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b759  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b779  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b799  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b7b9  ................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b7d9  ................................
	defb 000h,000h,000h,000h,000h,000h,000h	; b7f9

; ----------------------------------------------------------------------
; DATOS musica_final: 10 cuadros por nota y la curva de volumen de A, B y C
;   0xb800..0xb804  (4 bytes)

; ----------------------------------------------------------------------
; ===== MUSICA: EL FINAL =====
; ----------------------------------------------------------------------
DATA_musica_final:
	defb 00ah,001h,003h,002h	; b800

; ----------------------------------------------------------------------
; DATOS listas_final: Listas de patrones de 34 en 34: A, su vuelta, B, su
;   vuelta, C y su vuelta. Un byte que no se lee, los patrones y 0xFE (vuelve)
;   o 0xFF (acaba)
;   0xb804..0xb8d0  (204 bytes)
DATA_listas_final:
	defb 000h,001h,002h,003h,004h,005h,006h,007h,008h,009h,00ah,00bh,00ch,009h,00dh,00eh,00fh,010h,011h,012h,0ffh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b804  ..................................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,0cdh,029h,00bh,0feh,029h,0c4h,09dh,004h,0c3h,040h,00bh,03eh,001h,032h,02fh,03dh,0c3h,059h,02bh,0afh,032h,02fh,03dh,0c3h,059h	; b826  ..........)..)....@.>.2/=.Y+.2/=.Y
	defb 000h,001h,002h,003h,004h,005h,006h,007h,008h,009h,00ah,00bh,00ch,009h,00dh,00eh,00fh,010h,011h,012h,012h,00eh,00ch,0c4h,024h,00ch,0c2h,03ah,02bh,07eh,0f6h,040h,077h,0f1h	; b848  ........................$..:+~.@w.
	defb 0feh,02ch,0c0h,0cdh,055h,00bh,0c2h,0c1h,004h,0c3h,02ch,02bh,03eh,001h,032h,02dh,03dh,0c9h,03eh,0ffh,032h,02eh,03dh,0c3h,059h,02bh,0afh,032h,02eh,03dh,0c3h,040h,00bh,03eh	; b86a  .,..U.....,+>.2-=.>.2.=.Y+.2.=.@.>
	defb 000h,001h,001h,001h,001h,001h,001h,001h,002h,001h,001h,001h,002h,001h,001h,001h,001h,003h,004h,005h,005h,03ah,0ech,03ch,0b7h,0cah,059h,02bh,07dh,032h,08dh,040h,032h,02ah	; b88c  .....................:.<..Y+}2.@2*
	defb 03dh,0c3h,059h,02bh,03eh,001h,032h,0eah,03ch,0c3h,059h,02bh,0afh,032h,0eah,03ch,0c3h,059h,02bh,03eh,0ffh,032h,0f2h,03ch,0cdh,0c4h,028h,0afh,032h,0f2h,03ch,07ah,0b7h,0c2h	; b8ae  =.Y+>.2.<.Y+.2.<.Y+>.2.<..(.2.<z..

; ----------------------------------------------------------------------
; DATOS canal_a_final: Patrones 1 a 18 del canal A: un byte que no se lee, 16
;   notas (periodo fino y grueso; 6, sigue) y 7
;   0xb8d0..0xbb34  (612 bytes)
DATA_canal_a_final:
	defb 000h,069h,000h,006h,006h,006h,069h,000h,006h,006h,006h,069h,000h,006h,006h,006h,069h,000h,069h,000h,006h,006h,007h,0afh,067h,06bh,0c3h,034h,01bh,0cdh,0c4h,028h,07ah,0b7h	; b8d0  .i....i....i....i.i.....gk.4...(z.
	defb 000h,069h,000h,006h,006h,006h,006h,006h,069h,000h,069h,000h,07eh,000h,006h,07eh,000h,006h,07eh,000h,006h,08ah,000h,006h,007h,02bh,07bh,032h,032h,03dh,0cdh,02bh,019h,0cdh	; b8f2  .i......i.i.~..~..~......+{22=.+..
	defb 000h,096h,000h,006h,006h,006h,096h,000h,0bdh,000h,096h,000h,07eh,000h,05eh,000h,006h,006h,006h,069h,000h,05eh,000h,069h,000h,006h,007h,03dh,077h,023h,022h,03fh,03dh,03ah	; b914  ............~.^....i.^.i...=w#"?=:
	defb 000h,069h,000h,006h,006h,006h,069h,000h,006h,006h,070h,000h,070h,000h,006h,006h,006h,070h,000h,07eh,000h,006h,006h,007h,00bh,02ah,046h,03dh,02bh,0cdh,071h,04eh,0b7h,0cah	; b936  .i....i...p.p....p.~.....*F=+.qN..
	defb 000h,085h,000h,006h,006h,006h,006h,006h,006h,006h,05eh,000h,006h,006h,006h,069h,000h,006h,070h,000h,006h,007h,0d2h,035h,02ch,0c9h,0cdh,0c8h,00bh,0feh,028h,0c2h,09dh,004h	; b958  ..........^....i..p....5,.....(...
	defb 000h,070h,000h,006h,006h,006h,070h,000h,006h,006h,069h,000h,069h,000h,006h,006h,006h,069h,000h,07eh,000h,070h,000h,069h,000h,007h,004h,0cdh,040h,00bh,03ah,0ech,03ch,0b7h	; b97a  .p....p...i.i....i.~.p.i....@.:.<.
	defb 000h,05eh,000h,006h,006h,006h,006h,006h,006h,006h,069h,000h,006h,006h,006h,070h,000h,006h,006h,006h,007h,0b5h,004h,01ah,077h,023h,013h,005h,0c2h,084h,02ch,070h,0c9h,0cdh	; b99c  .^........i....p........w#....,p..
	defb 000h,05eh,000h,006h,006h,069h,000h,069h,000h,006h,006h,006h,070h,000h,006h,069h,000h,006h,053h,000h,006h,046h,000h,006h,007h,0fch,00ch,023h,07eh,0e6h,0d0h,0c2h,0b5h,004h	; b9be  .^...i.i....p..i..S..F.....#~.....
	defb 000h,069h,000h,006h,07eh,000h,07eh,000h,07eh,000h,07eh,000h,070h,000h,069h,000h,05eh,000h,006h,069h,000h,069h,000h,069h,000h,07eh,000h,006h,006h,007h,032h,0e9h,03dh,0f1h	; b9e0  .i..~.~.~.~.p.i.^..i.i.i.~....2.=.
	defb 000h,08dh,000h,006h,053h,000h,006h,006h,08dh,000h,08dh,000h,006h,07eh,000h,006h,08dh,000h,006h,046h,000h,006h,053h,000h,006h,007h,015h,02dh,0d1h,07eh,0b2h,077h,023h,07eh	; ba02  ....S........~.....F..S....-.~.w#~
	defb 000h,04fh,000h,006h,006h,006h,006h,006h,04fh,000h,046h,000h,04fh,000h,006h,006h,006h,053h,000h,006h,04fh,000h,006h,007h,010h,077h,0cdh,0b5h,004h,0c3h,0ffh,02ch,07eh,0e6h	; ba24  .O......O.F.O....S..O....w.....,~.
	defb 000h,053h,000h,006h,006h,006h,053h,000h,04fh,000h,006h,006h,05eh,000h,006h,006h,006h,05eh,000h,006h,063h,000h,006h,007h,0d4h,0c1h,004h,023h,07eh,0feh,010h,0cah,03eh,02dh	; ba46  .S....S.O...^....^..c......#~...>-
	defb 000h,069h,000h,006h,053h,000h,006h,006h,08dh,000h,08dh,000h,006h,07eh,000h,08dh,000h,07eh,000h,006h,046h,000h,006h,053h,000h,006h,007h,0e6h,080h,0c2h,0afh,004h,078h,0f6h	; ba68  .i..S........~...~..F..S........x.
	defb 000h,04fh,000h,006h,006h,05eh,000h,006h,006h,07eh,000h,006h,07eh,000h,006h,006h,006h,05eh,000h,006h,006h,006h,007h,03eh,0b7h,0c8h,0c3h,0cdh,004h,022h,043h,03dh,07eh,0f6h	; ba8a  .O...^...~..~....^.....>....."C=~.
	defb 000h,069h,000h,006h,006h,006h,006h,006h,006h,006h,063h,000h,006h,006h,006h,053h,000h,006h,006h,006h,007h,023h,07eh,0e6h,094h,0c2h,0b5h,004h,07eh,0e6h,040h,0b0h,0f6h,020h	; baac  .i........c....S.....#~.....~.@..
	defb 000h,069h,000h,006h,07eh,000h,006h,070h,000h,006h,006h,069h,000h,006h,006h,069h,000h,006h,006h,05eh,000h,006h,006h,007h,0fah,03fh,0b7h,0c4h,077h,02fh,03ah,0f3h,03ch,0b7h	; bace  .i..~..p...i...i...^.....?..w/:.<.
	defb 000h,04fh,000h,006h,006h,006h,006h,04fh,000h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,007h,02dh,021h,031h,03eh,07eh,0b7h,0c2h,0e2h,02dh,021h,0d5h,040h,023h,001h	; baf0  .O.....O............-!1>~...-!.@#.
	defb 000h,006h,034h,000h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,007h,004h,02eh,0feh,00dh,0cah,004h,02eh,012h,013h,004h,00dh,0c2h,0e8h,02dh,021h	; bb12  ..4.............................-!

; ----------------------------------------------------------------------
; DATOS resto_a_final: Los patrones 19 a 25 no estan en ninguna lista: relleno
;   0xbb34..0xbc22  (238 bytes)
DATA_resto_a_final:
	defb 056h,03fh,070h,023h,022h,03fh,03dh,00eh,002h,0cdh,0a9h,01bh,0cdh,032h,027h,021h,035h,04fh,022h,01bh,040h,0cdh,0c4h,00ch,0dah,041h,02eh,022h,03fh,03dh,07eh,0e6h,07fh,077h	; bb34  V?p#"?=......2'!5O".@....A."?=~..w
	defb 023h,07eh,0e6h,040h,0c2h,06bh,02fh,07eh,0e6h,004h,0cah,01ah,02eh,023h,05eh,023h,056h,001h,005h,000h,0cdh,0a9h,01bh,0c3h,01ah,02eh,02ah,0d8h,03dh,0ebh,001h,00ah,000h,0cdh	; bb56  #~.@.k/~.....#^#V.........*.=.....
	defb 0a9h,01bh,001h,00dh,001h,02ah,0d6h,03dh,0ebh,07bh,0b2h,0c4h,0a9h,01bh,0c3h,06eh,001h,02ah,046h,03dh,0f5h,0d4h,083h,020h,0d5h,0c5h,0cdh,02bh,019h,021h,0ffh,0ffh,022h,034h	; bb78  .....*.=.{.....n.*F=... ...+.!.."4
	defb 03dh,022h,036h,03dh,07dh,032h,02fh,03dh,0cdh,070h,01ah,021h,0f4h,02fh,0cdh,0d5h,01ah,021h,033h,03dh,034h,034h,021h,072h,03fh,03eh,005h,0cdh,097h,03bh,0cdh,05ah,01ah,03ah	; bb9a  ="6=}2/=.p.!./...!3=44!r?>.....Z.:
	defb 033h,03dh,0feh,038h,0d4h,070h,01ah,021h,033h,03dh,034h,034h,021h,0e9h,02fh,0cdh,0d5h,01ah,021h,0b4h,03fh,03eh,003h,0cdh,097h,03bh,0cdh,05ah,01ah,0cdh,0b4h,02fh,02ah,0edh	; bbbc  3=.8.p.!3=44!./...!.?>.....Z.../*.
	defb 03ch,07ch,0b5h,0cah,0cbh,02eh,0e5h,0cdh,0dfh,01ah,0e1h,03ah,0b4h,040h,03ch,032h,05bh,03fh,0c4h,0dfh,01ah,0afh,032h,05bh,03fh,0c3h,0d1h,02eh,021h,04ch,02fh,0cdh,0d0h,02fh	; bbde  <|.........:.@<2[?....2[?...!L/../
	defb 021h,04fh,02fh,0cdh,0d0h,02fh,02ah,0efh,03ch,07ch,0b5h,0cah,006h,02fh,03eh,02ch,0cdh,076h,04ch,03ah,0b4h,040h,03ch,03eh,02ch,0c4h,0eeh,04ah,0e5h,0cdh,0dfh,01ah,0e1h,03ah	; bc00  !O/../*.<|.../>,.vL:.@<>,..J.....:

; ----------------------------------------------------------------------
; DATOS canal_b_final: Patrones 1 a 18 del canal B
;   0xbc22..0xbe86  (612 bytes)
DATA_canal_b_final:
	defb 000h,0abh,001h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,0abh,001h,01ch,001h,006h,006h,007h,02fh,0c1h,0d1h,0f1h,0d2h,014h,02fh,006h,000h,011h,000h,000h,0cdh	; bc22  ...................../...../......
	defb 000h,03fh,001h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,03fh,001h,006h,03fh,001h,006h,007h,01ch,02fh,001h,00fh,000h,0cdh,0a9h,01bh,006h,000h,0cdh,02bh,01ch	; bc44  .?............?..?..../.........+.
	defb 000h,07ch,001h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,07ch,001h,02dh,001h,0fdh,000h,006h,007h,06fh,000h,020h,046h,061h,074h,061h,06ch,020h,065h,072h,072h	; bc66  .|............|.-.....o. Fatal err
	defb 000h,01ch,001h,006h,006h,006h,01ch,001h,006h,006h,01ch,001h,01ch,001h,006h,006h,01ch,001h,01ch,001h,02dh,001h,006h,006h,007h,0a9h,01bh,0c3h,01ah,02eh,0cdh,0cdh,02fh,021h	; bc88  ....................-.........../!
	defb 000h,052h,001h,006h,006h,006h,006h,006h,006h,006h,052h,001h,052h,001h,0e1h,000h,00ch,001h,052h,001h,006h,07ch,001h,006h,007h,04dh,041h,043h,052h,04fh,000h,055h,06eh,074h	; bcaa  .R........R.R.....R..|...MACRO.Unt
	defb 000h,0fch,001h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,0fch,001h,006h,0fch,001h,0c4h,001h,007h,01bh,03eh,00dh,0cdh,05ah,01ah,03eh,00ah,0cdh,05ah,01ah,03ah	; bccc  .......................>..Z.>..Z.:
	defb 000h,07ch,001h,006h,006h,006h,006h,006h,006h,006h,02dh,001h,006h,006h,006h,01ch,001h,08dh,000h,006h,006h,007h,03ah,0b4h,040h,03ch,0c8h,0c3h,0cch,046h,043h,06fh,06eh,064h	; bcee  .|........-...........:.@<...FCond
	defb 000h,0abh,001h,006h,006h,006h,0abh,001h,006h,0abh,001h,006h,0abh,001h,0abh,001h,0abh,001h,0abh,001h,0abh,001h,0abh,001h,0abh,001h,0abh,001h,007h,021h,0e2h,0ffh,039h,0ebh	; bd10  .............................!..9.
	defb 000h,03fh,001h,006h,006h,006h,006h,006h,01ch,001h,006h,00ch,001h,006h,006h,006h,01ch,001h,006h,03fh,001h,006h,007h,0f8h,03fh,0c2h,023h,030h,02ah,029h,040h,02bh,03ch,032h	; bd32  .?.................?....?.#0*)@+<2
	defb 000h,0abh,001h,006h,006h,006h,006h,006h,006h,006h,0fch,001h,006h,006h,093h,001h,006h,006h,052h,001h,006h,007h,0f8h,03fh,0c9h,025h,0ebh,0e5h,0cdh,04fh,03bh,0e1h,0c3h,02eh	; bd54  ..................R....?.%...O....
	defb 000h,07ch,001h,006h,006h,006h,006h,006h,006h,006h,07ch,001h,006h,006h,07ch,001h,052h,001h,03fh,001h,006h,006h,007h,0f1h,0e6h,008h,0eeh,008h,0c0h,03ah,005h,040h,0b7h,0c8h	; bd76  .|........|...|.R.?..........:.@..
	defb 000h,01ch,001h,006h,006h,01ch,001h,01ch,001h,006h,006h,01ch,001h,01ch,001h,006h,006h,01ch,001h,01ch,001h,006h,006h,052h,001h,007h,0b7h,0c2h,05eh,030h,0f1h,037h,0c9h,022h	; bd98  .......................R....^0.7."
	defb 000h,0abh,001h,0d4h,000h,006h,006h,0abh,001h,006h,0abh,001h,006h,0fch,001h,006h,006h,0fdh,000h,006h,052h,001h,006h,093h,001h,007h,030h,0feh,009h,0cah,0cfh,030h,0e5h,0c5h	; bdba  ....................R.....0....0..
	defb 000h,07ch,001h,006h,006h,006h,006h,006h,006h,006h,02dh,001h,006h,006h,006h,02dh,001h,006h,006h,006h,007h,031h,0feh,026h,0c2h,0d1h,030h,03ah,0fch,03fh,0b7h,0c2h,0d6h,030h	; bddc  .|........-....-.....1.&..0:.?...0
	defb 000h,0abh,001h,006h,006h,006h,006h,006h,006h,006h,0fch,001h,006h,006h,006h,0fdh,000h,006h,052h,001h,006h,007h,00bh,031h,011h,0e9h,03dh,01ah,0beh,0c2h,000h,031h,04fh,02bh	; bdfe  ..................R....1..=....1O+
	defb 000h,080h,002h,006h,0f9h,002h,006h,006h,006h,006h,006h,006h,006h,05ch,002h,006h,006h,006h,006h,006h,007h,031h,004h,0c3h,0e2h,030h,03ah,010h,040h,0b7h,0c0h,02ah,011h,040h	; be20  .............\.......1...0:.@..*.@
	defb 000h,01ah,002h,006h,006h,006h,03ch,002h,006h,006h,006h,05ch,002h,006h,006h,006h,006h,006h,006h,006h,007h,031h,031h,00dh,0c2h,023h,031h,0afh,078h,0c9h,02bh,07eh,0feh,007h	; be42  ......<....\.........11..#1.x.+~..
	defb 000h,057h,003h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,007h,030h,0c2h,077h,031h,047h,0f1h,0e1h,0f5h,07eh,023h,0feh,020h,0cah,05ch,031h	; be64  .W.................0.w1G...~#. .\1

; ----------------------------------------------------------------------
; DATOS resto_b_final: Los patrones 19 a 20 no estan en ninguna lista: relleno
;   0xbe86..0xbeca  (68 bytes)
DATA_resto_b_final:
	defb 0feh,009h,0c2h,064h,031h,0e5h,0cdh,0d1h,030h,0e1h,0c3h,050h,031h,078h,0cdh,0d1h,030h,0f1h,047h,0f5h,0f1h,0c2h,0c3h,030h,0feh,026h,0c2h,0c3h,030h,0c3h,036h,00bh,0f1h,0e1h	; be86  ...d1...0..P1x..0.G....0.&..0.6...
	defb 0f5h,022h,046h,03dh,0cdh,0eah,00ah,0feh,020h,0cah,090h,031h,0feh,009h,0cah,090h,031h,0cdh,036h,00bh,0c3h,096h,031h,0cdh,0d1h,030h,0c3h,07dh,031h,0cdh,0b1h,00bh,0c2h,06bh	; bea8  ."F=.... ..1....1.6...1..0.}1....k

; ----------------------------------------------------------------------
; DATOS ritmo_final: Patrones 1 a 5 del ritmo
;   0xbeca..0xbf24  (90 bytes)
DATA_ritmo_final:
	defb 000h,001h,006h,006h,006h,001h,006h,001h,006h,001h,006h,006h,006h,001h,006h,001h,006h,007h	; beca  ..................
	defb 000h,001h,006h,006h,001h,001h,006h,006h,006h,001h,006h,001h,001h,001h,001h,001h,001h,007h	; bedc  ..................
	defb 000h,006h,006h,006h,006h,001h,006h,006h,001h,006h,006h,006h,006h,006h,006h,006h,006h,007h	; beee  ..................
	defb 000h,001h,006h,006h,006h,001h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,007h	; bf00  ..................
	defb 000h,001h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,006h,007h	; bf12  ..................

; ----------------------------------------------------------------------
; DATOS resto_c_final: Se copia a la RAM y no se toca: relleno
;   0xbf24..0xc000  (220 bytes)
DATA_resto_c_final:
	defb 0ddh,077h,002h,0fdh,07eh,003h,0ddh,077h,003h,0fdh,07eh,004h,0ddh,077h,004h,011h	; bf24  .w..~..w..~..w..
	defb 040h,000h,0ddh,019h,011h,005h,000h,0fdh,019h,010h,0d6h,0d1h,0ddh,0e1h,0c9h,0b6h	; bf34  @...............
	defb 0b7h,0b8h,0b9h,0bah,0c6h,0c7h,0c8h,0c9h,0cah,02fh,070h,071h,072h,02fh,02fh,080h	; bf44  ........./pqr//.
	defb 081h,082h,02fh,02fh,073h,074h,075h,02fh,02fh,083h,084h,085h,02fh,02fh,076h,077h	; bf54  ..//stu//...//vw
	defb 078h,02fh,02fh,086h,087h,088h,02fh,02fh,079h,07ah,07bh,02fh,02fh,089h,08ah,08bh	; bf64  x//...//yz{//...
	defb 02fh,02fh,07ch,07dh,07eh,02fh,02fh,08ch,08dh,08eh,02fh,02fh,090h,091h,092h,02fh	; bf74  //|}~//...//.../
	defb 02fh,0a0h,0a1h,0a2h,02fh,02fh,093h,094h,095h,02fh,02fh,0a3h,0a4h,0a5h,02fh,02fh	; bf84  /...//...//...//
	defb 096h,097h,098h,02fh,02fh,0a6h,0a7h,0a8h,02fh,02fh,099h,09ah,09bh,02fh,02fh,0a9h	; bf94  ...//...//...//.
	defb 0aah,0abh,02fh,02fh,09ch,09dh,09eh,02fh,02fh,0ach,0adh,0aeh,02fh,02fh,0b0h,0b1h	; bfa4  ..//...//...//..
	defb 0b2h,02fh,02fh,0c0h,0c1h,0c2h,02fh,02fh,0b3h,0b4h,0b5h,02fh,02fh,0c3h,0c4h,0c5h	; bfb4  .//...//...//...
	defb 02fh,03eh,001h,032h,0ebh,0f3h,0cdh,062h,000h,0cdh,051h,0a4h,0cdh,0f2h,042h,021h	; bfc4  />.2...b..Q...B!
	defb 005h,000h,0cdh,0e2h,042h,021h,000h,0b8h,011h,000h,0dah,001h,000h,008h,0edh,0b0h	; bfd4  ....B!..........
	defb 021h,080h,0a9h,011h,000h,000h,0cdh,0ebh,042h,021h,080h,0a9h,011h,000h,008h,0cdh	; bfe4  !.......B!......
	defb 0ebh,042h,021h,080h,0a9h,011h,000h,010h,0cdh,0ebh,042h,011h	; bff4  .B!.......B.
