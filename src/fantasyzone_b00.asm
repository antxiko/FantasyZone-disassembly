; ==========================================================================
; Fantasy Zone (Sega; Pony Canyon, 1986) - MSX - MegaROM de 128 KB - b00
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x04000


; ----------------------------------------------------------------------
; DATOS cabecera: "AB" e INIT = 0x402A; los demas punteros, a cero
;   0x4000..0x4010  (16 bytes)

; ----------------------------------------------------------------------
; ===== CABECERA Y ARRANQUE =====
; ----------------------------------------------------------------------
DATA_cabecera:
	defb 041h,042h,02ah,040h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 4000  AB*@............

; ======================================================================
; CODIGO 0x4010..0x40ad  (157 bytes)
; ======================================================================


ranura_del_cartucho:		; La ranura de la pagina 1, con la secundaria si la hay
	call 00138h		;4010   ; BIOS RSLREG - Reads the primary slot register | RSLREG
	rrca			;4013   ; los bits 2 y 3, la ranura primaria de la pagina 1
	rrca			;4014
	and 003h		;4015
	ld c,a			;4017
	ld b,000h		;4018
	ld hl,0fcc1h		;401a   ; EXPTBL
	add hl,bc			;401d
	or (hl)			;401e   ; si la ranura esta expandida (bit 7)
	ret p			;401f   ; no lo esta: ya vale
	ld c,a			;4020
	inc hl			;4021
	inc hl			;4022
	inc hl			;4023
	inc hl			;4024
	ld a,(hl)			;4025   ; SLTTBL: la secundaria que hay puesta
	and 00ch		;4026   ; la de la pagina 1
	or c			;4028
	ret			;4029
arranque:		; El cartucho entra aqui y no vuelve
	di			;402a
	im 1		;402b   ; modo 1: interrupcion en 0x38
	ld sp,0f300h		;402d   ; la pila, debajo de las variables de la BIOS
	call ranura_del_cartucho		;4030   ; ranura_del_cartucho: La ranura de la pagina 1, con la secundaria si la hay
	ld h,080h		;4033   ; H = 0x80: la pagina 2
	call 00024h		;4035   ; BIOS ENASLT - Switches to specified slot and page definitively | el cartucho tambien en 0x8000-0xBFFF
	ld hl,0e200h		;4038   ; el truco de STOP
	ld de,0e201h		;403b   ; veces que se ha pulsado STOP
	ld bc,00e50h		;403e
	dec bc			;4041
	ld (hl),000h		;4042
	ldir		;4044   ; a cero desde 0xE200 hasta 0xF04F
	ld a,000h		;4046
	ld (06000h),a		;4048   ; banco 0 en 0x4000
	ld a,001h		;404b
	ld (06800h),a		;404d   ; banco 1 en 0x6000
	ld a,002h		;4050
	ld (07000h),a		;4052   ; banco 2 en 0x8000
	ld a,003h		;4055
	ld (07800h),a		;4057   ; banco 3 en 0xA000; solo esta ventana cambia despues
	ld hl,00000h		;405a
	ld (0e203h),hl		;405d   ; record: 20.000 no, cero; lo escribe a cero otra vez
	ld a,001h		;4060   ; A = 1
	call 00132h		;4062   ; BIOS CHGCAP - Alternates the CAPS lamp status | CHGCAP
	call musica_prepara		;4065   ; musica_prepara: Todo callado y sin efecto
	ld hl,040adh		;4068   ; Las que se copian en 0xF3C7
	ld de,0f3c7h		;406b   ; las direcciones de SCREEN 2 (GRPNAM...)
	ld bc,0000ah		;406e
	ldir		;4071   ; las cinco direcciones de SCREEN 2
	ld hl,0f3e0h		;4073   ; copia de R#1 (RG1SAV)
	set 1,(hl)		;4076   ; sprites de 16x16
	ld a,001h		;4078
	ld (0f3ebh),a		;407a   ; borde negro
	call 00072h		;407d   ; BIOS INIGRP - Switches to SCREEN 2 (high resolution screen with 256*192 pixels) | INIGRP: SCREEN 2
	call 00041h		;4080   ; BIOS DISSCR - Inhibits the screen display | DISSCR: pantalla apagada
	call sprites_comunes		;4083   ; sprites_comunes: Los dibujos de sprite que valen para todas las rondas
	call graficos_portada		;4086   ; graficos_portada: Letras y colores de la portada en los tres tercios
	ld hl,01800h		;4089
	ld bc,00300h		;408c
	xor a			;408f   ; letra 0: hueco
	call 00056h		;4090   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	ld hl,01b00h		;4093
	ld bc,00080h		;4096
	xor a			;4099
	call 00056h		;409a   ; BIOS FILVRM - Fills VRAM with value | los sprites, a y = 0
	di			;409d
	ld a,0c3h		;409e
	ld (0fd9ah),a		;40a0   ; 0xC3, un `jp`: la interrupcion pasa primero por aqui
	ld hl,040b7h		;40a3
	ld (0fd9bh),hl		;40a6   ; destino de H.KEYI
	ei			;40a9
	jp bucle		;40aa   ; bucle: Una vuelta

; ----------------------------------------------------------------------
; DATOS direcciones_screen2: Las que se copian en 0xF3C7: nombres 0x1800,
;   colores 0x2000, patrones 0x0000, atributos 0x1B00 y dibujos de sprite
;   0x3800
;   0x40ad..0x40b7  (10 bytes)
DATA_direcciones_screen2:
	defw 01800h,02000h,00000h,01b00h,03800h	; 40ad

; ======================================================================
; CODIGO 0x40b7..0x42c8  (529 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LA INTERRUPCION =====
; ----------------------------------------------------------------------
interrupcion:		; Musica, teclado y mando; tambien mueve los disparos, a 60 veces por segundo
	call 0013eh		;40b7   ; BIOS RDVDP - Reads VDP status register | RDVDP: da por atendida la interrupcion
	ld a,(0f043h)		;40ba   ; en pausa, el sonido callado
	or a			;40bd
	jr z,int_musica		;40be   ; Un cuadro de musica y efectos
	ld a,008h		;40c0   ; volumen del canal A
	ld e,000h		;40c2
	call psg		;40c4   ; psg: Registro A del PSG = E
	ld a,009h		;40c7   ; volumen del canal B
	ld e,000h		;40c9
	call psg		;40cb   ; psg: Registro A del PSG = E
	ld a,00ah		;40ce   ; volumen del canal C
	ld e,000h		;40d0
	call psg		;40d2   ; psg: Registro A del PSG = E
	jr int_teclado		;40d5
int_musica:		; Un cuadro de musica y efectos
	call musica_cuadro		;40d7   ; musica_cuadro: Un cuadro
int_teclado:		; Junta GRAPH, la barra y las flechas en un byte con el orden del mando
	ld a,006h		;40da   ; fila 6
	call 00141h		;40dc   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix | SNSMAT
	and 004h		;40df   ; GRAPH: la bomba
	rra			;40e1
	ld e,a			;40e2
	ld a,008h		;40e3   ; fila 8: las flechas y la barra
	call 00141h		;40e5   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix | SNSMAT
	and 0f1h		;40e8   ; fuera SUPR, INS y HOME
	or e			;40ea
	ld e,a			;40eb
	sra a		;40ec   ; a la derecha uno: la barra queda en el acarreo y GRAPH abajo
	and 0b8h		;40ee   ; derecha, abajo, arriba e izquierda
	ld d,a			;40f0
	rla			;40f1   ; la izquierda, al bit 6
	rla			;40f2
	rla			;40f3
	and 040h		;40f4
	or d			;40f6
	ld d,a			;40f7
	ld a,e			;40f8
	and 003h		;40f9   ; la barra y GRAPH
	or d			;40fb
	rrca			;40fc
	rrca			;40fd
	rrca			;40fe
	rrca			;40ff
	cpl			;4100   ; a 1, lo pulsado
	and 03fh		;4101
	jr nz,int_botones		;4103   ; con el teclado quieto se mira el mando
	ld e,08fh		;4105   ; el mando del puerto 1
	ld a,00fh		;4107
	call 00093h		;4109   ; BIOS WRTPSG - Writes data to PSG-register | WRTPSG
	ld a,00eh		;410c   ; registro 14: el mando
	call 00096h		;410e   ; BIOS RDPSG - Reads value from PSG-register | RDPSG
	cpl			;4111
	and 03fh		;4112
int_botones:		; Anade STOP y se queda con lo recien pulsado
	ld e,a			;4114
	ld a,007h		;4115   ; fila 7
	call 00141h		;4117   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix | SNSMAT
	rla			;411a   ; STOP, al bit 6
	rla			;411b
	cpl			;411c
	and 040h		;411d
	or e			;411f
	ld e,a			;4120
	ld hl,0e520h		;4121   ; lo de antes en A, lo de ahora en la memoria
	ld a,(hl)			;4124
	ld (hl),e			;4125
	and 0f0h		;4126   ; de los botones y STOP
	and e			;4128
	xor e			;4129   ; lo que ya estaba pulsado no cuenta; las direcciones pasan tal cual
	ld (0e51fh),a		;412a   ; teclas: 0-3 direcciones, 4 disparo y 5 bomba recien pulsados
	ld a,(0e211h)		;412d   ; partida: 0 ninguna, 1 un jugador, 2 y 3 dos, y a quien le toca
	or a			;4130
	jr z,int_portada		;4131   ; sin partida, STOP no es la pausa
	ld a,(0e51fh)		;4133   ; teclas: 0-3 direcciones, 4 disparo y 5 bomba recien pulsados
	bit 6,a		;4136   ; STOP
	jr z,int_disparos		;4138   ; En partida
	ld a,001h		;413a
	ld (0f044h),a		;413c   ; se atiende en el bucle principal
	jr int_disparos		;413f
int_portada:		; Sin partida: el disparo corta la presentacion y STOP cuenta para el truco
	ld a,(0e51fh)		;4141   ; teclas: 0-3 direcciones, 4 disparo y 5 bomba recien pulsados
	bit 4,a		;4144   ; el boton de disparo
	jr z,int_truco		;4146   ; STOP veinte veces en la portada
	ld a,(0e32dh)		;4148   ; solo con la presentacion en marcha
	or a			;414b
	jr z,int_truco		;414c   ; STOP veinte veces en la portada
	ld a,000h		;414e
	ld (0e2f0h),a		;4150   ; a la portada
	ld (0f028h),a		;4153   ; 1: toca la presentacion
	ld hl,0ebc9h		;4156   ; portada: ya esta montada
	ld de,0ebcah		;4159   ; portada: que se ha elegido
	ld (hl),000h		;415c   ; todas las variables de la portada, a cero
	ld bc,00007h		;415e
	ldir		;4161   ; todo el bloque, a cero
	ret			;4163
int_truco:		; STOP veinte veces en la portada: se entra directamente en la ronda 8
	ld a,(0e51fh)		;4164   ; teclas: 0-3 direcciones, 4 disparo y 5 bomba recien pulsados
	bit 6,a		;4167
	ret z			;4169
	ld hl,0e201h		;416a   ; veces que se ha pulsado STOP
	inc (hl)			;416d
	ld a,(hl)			;416e
	cp 014h		;416f   ; la vigesima
	ret nz			;4171
	ld a,001h		;4172
	ld (0e200h),a		;4174   ; truco puesto
	ret			;4177
int_disparos:		; En partida: disparos, y se apunta el boton para la tienda
	ld a,(0f043h)		;4178   ; pausa
	or a			;417b
	ret nz			;417c
	call armas_cuadro		;417d   ; armas_cuadro: 60 veces por segundo, solo en la ronda, con el jefe y en la ronda 8
	ld a,(0e51fh)		;4180   ; teclas: 0-3 direcciones, 4 disparo y 5 bomba recien pulsados
	bit 4,a		;4183   ; el boton de disparo
	ret z			;4185
	ld a,001h		;4186
	ld (0f045h),a		;4188   ; disparo recien pulsado
	ret			;418b

; ----------------------------------------------------------------------
; ===== EL BUCLE PRINCIPAL =====
; ----------------------------------------------------------------------
bucle:		; Una vuelta: esperar la interrupcion, volcar los sprites y hacer lo del modo en que se esta
	halt			;418c
	ld a,(0f044h)		;418d   ; STOP recien pulsado
	or a			;4190
	jr z,vuelca_sprites		;4191   ; no se ha pulsado STOP
	xor a			;4193
	ld (0f044h),a		;4194   ; STOP recien pulsado
pausa:		; Hasta otro STOP
	ld a,001h		;4197
	ld (0f043h),a		;4199   ; pausa
	halt			;419c
	ld a,(0f044h)		;419d   ; STOP recien pulsado
	or a			;41a0
	jr z,pausa		;41a1   ; Hasta otro STOP
vuelca_sprites:		; La tabla de sprites sale en dos trozos que empiezan cada vez en un sitio, para que los que se tapan parpadeen por turno
	xor a			;41a3
	ld (0f043h),a		;41a4   ; pausa
	ld (0f044h),a		;41a7   ; STOP recien pulsado
	ld hl,01b00h		;41aa
	call 00053h		;41ad   ; BIOS SETWRT - Enables VDP to write | SETWRT: direccion de escritura
	ld de,042c8h		;41b0   ; Bytes del primer trozo en los ocho repartos
	ld a,(0e53dh)		;41b3   ; turno del reparto de sprites
	and 007h		;41b6   ; ocho repartos
	ld l,a			;41b8
	ld h,000h		;41b9
	add hl,de			;41bb
	ld b,(hl)			;41bc   ; cuantos bytes del primer trozo
	ld de,042d0h		;41bd   ; De donde sale el primer trozo
	ld a,(0e53dh)		;41c0   ; turno del reparto de sprites
	and 007h		;41c3
	ld l,a			;41c5
	ld h,000h		;41c6
	add hl,hl			;41c8
	add hl,de			;41c9
	ld e,(hl)			;41ca
	inc hl			;41cb
	ld d,(hl)			;41cc   ; DE = la entrada de la tabla
	ex de,hl			;41cd   ; de donde
	ld a,(00007h)		;41ce
	ld c,a			;41d1
vuelca_1:		; Primer trozo
	outi		;41d2
	jr nz,vuelca_1		;41d4   ; Primer trozo
	ld de,042e0h		;41d6   ; A donde va el segundo trozo en la VRAM
	ld a,(0e53dh)		;41d9   ; turno del reparto de sprites
	and 007h		;41dc
	ld l,a			;41de   ; el segundo trozo: donde va en la VRAM
	ld h,000h		;41df
	add hl,hl			;41e1
	add hl,de			;41e2
	ld e,(hl)			;41e3
	inc hl			;41e4
	ld d,(hl)			;41e5   ; DE = la entrada de la tabla
	ex de,hl			;41e6
	call 00053h		;41e7   ; BIOS SETWRT - Enables VDP to write | SETWRT: direccion de escritura
	ld de,042f0h		;41ea   ; Bytes del segundo trozo
	ld a,(0e53dh)		;41ed   ; turno del reparto de sprites
	and 007h		;41f0
	ld l,a			;41f2
	ld h,000h		;41f3
	add hl,de			;41f5
	ld b,(hl)			;41f6   ; cuantos bytes
	ld de,042f8h		;41f7   ; De donde sale el segundo trozo
	ld a,(0e53dh)		;41fa   ; turno del reparto de sprites
	and 007h		;41fd
	ld l,a			;41ff
	ld h,000h		;4200
	add hl,hl			;4202
	add hl,de			;4203
	ld e,(hl)			;4204
	inc hl			;4205
	ld d,(hl)			;4206   ; DE = la entrada de la tabla
	ex de,hl			;4207   ; de donde
	ld a,(00007h)		;4208
	ld c,a			;420b
vuelca_2:		; Segundo trozo
	outi		;420c
	jr nz,vuelca_2		;420e   ; Segundo trozo
	ld hl,0e53dh		;4210   ; turno del reparto de sprites
	inc (hl)			;4213   ; el reparto siguiente
	ld a,(0e2f0h)		;4214   ; modo: 0 portada y entrada, 1 ronda, 2 tienda, 3 ronda 8, 4 fin de ronda
	cp 001h		;4217   ; modo 1: la ronda
	jr z,modo_ronda		;4219   ; Un paso de la ronda
	cp 002h		;421b   ; modo 2: la tienda
	jr z,modo_tienda		;421d   ; El banco 0x0C lleva la tienda
	cp 003h		;421f   ; modo 3: la ronda 8
	jp z,modo_ronda8		;4221   ; modo_ronda8: El banco 0x0D lleva la ronda 8 y el final
	cp 004h		;4224   ; modo 4: fin de ronda
	jp z,modo_fin		;4226   ; modo_fin: Se acaba la ronda o se pierde una nave
	call 00044h		;4229   ; BIOS ENASCR - Displays the screen | ENASCR: pantalla encendida
	call portada_o_ronda		;422c   ; modo 0: portada o entrada en la ronda
	jp bucle_otra		;422f   ; bucle_otra: Otra vuelta
modo_ronda:		; Un paso de la ronda
	ld a,(0e527h)		;4232   ; 1: esta el jefe
	or a			;4235
	jr nz,modo_jefe		;4236   ; Con el jefe
	call nave		;4238   ; nave: Un paso de la nave
	call decorado		;423b   ; decorado: Hacia donde mira la nave y cuando avanza el decorado una letra
	call ronda_paso		;423e   ; ronda_paso: Un paso de todo lo que no es la nave
	call pinta_puntos		;4241   ; pinta_puntos: Los puntos de los dos y el record
	call pinta_dinero		;4244   ; pinta_dinero: El dinero del que juega
	jp bucle_otra		;4247   ; bucle_otra: Otra vuelta
modo_jefe:		; Con el jefe: la cortina primero y la pelea despues
	ld a,(0f02ah)		;424a   ; la pantalla del jefe esta lista
	or a			;424d
	jr z,modo_cortina		;424e   ; Un anillo de la cortina
	ld a,003h		;4250
	ld (07800h),a		;4252
	call nave		;4255   ; nave: Un paso de la nave
	call decorado		;4258   ; decorado: Hacia donde mira la nave y cuando avanza el decorado una letra
	call jefe_paso		;425b   ; jefe_paso: Un paso de la pelea
	call pinta_puntos		;425e   ; pinta_puntos: Los puntos de los dos y el record
	call pinta_dinero		;4261   ; pinta_dinero: El dinero del que juega
	jp bucle_otra		;4264   ; bucle_otra: Otra vuelta
modo_cortina:		; Un anillo de la cortina
	call cortina		;4267   ; cortina: Un anillo cada tres cuadros
	jp bucle_otra		;426a   ; bucle_otra: Otra vuelta
modo_tienda:		; El banco 0x0C lleva la tienda
	ld a,00ch		;426d
	ld (07800h),a		;426f
	call 0a000h		;4272
	ld a,(0e2f0h)		;4275   ; modo: 0 portada y entrada, 1 ronda, 2 tienda, 3 ronda 8, 4 fin de ronda
	cp 002h		;4278
	jp nz,sale_tienda		;427a   ; se ha salido
	call pinta_puntos		;427d   ; pinta_puntos: Los puntos de los dos y el record
	call pinta_dinero		;4280   ; pinta_dinero: El dinero del que juega
	jp bucle_otra		;4283   ; bucle_otra: Otra vuelta
sale_tienda:		; De vuelta a la ronda: su musica
	call calla		;4286   ; calla: Silencio, guardando los registros
	ld a,(0e214h)		;4289   ; 1: la vuelta final de jefes
	or a			;428c
	jr nz,sale_tienda_final		;428d   ; La tienda de antes de la vuelta de jefes
	call musica_de_ronda		;428f   ; musica_de_ronda: 2 KB del banco 0x0E o 0x0F a 0xDA00
	ld a,001h		;4292
	call suena		;4294   ; suena: Toca el sonido A guardando los registros
	jp bucle_otra		;4297
sale_tienda_final:		; La tienda de antes de la vuelta de jefes: la musica la pone el jefe
	ld a,001h		;429a
	ld (0f3ebh),a		;429c   ; color del borde y del fondo (BDRCLR)
	call 00062h		;429f   ; BIOS CHGCLR - Changes the screen colors | CHGCLR: pone el borde
	jp bucle_otra		;42a2
modo_ronda8:		; El banco 0x0D lleva la ronda 8 y el final
	ld a,00dh		;42a5
	ld (07800h),a		;42a7
	ld a,(0ed7bh)		;42aa   ; culebra de la ronda 8
	cp 009h		;42ad   ; con la culebra 9 ya es el final: sin nave
	jr z,ronda8_paso		;42af   ; Un paso de la ronda 8
	call nave		;42b1   ; nave: Un paso de la nave
	call decorado		;42b4   ; decorado: Hacia donde mira la nave y cuando avanza el decorado una letra
ronda8_paso:		; Un paso de la ronda 8
	call 0a000h		;42b7
	jp bucle_otra		;42ba
modo_fin:		; Se acaba la ronda o se pierde una nave
	ld a,003h		;42bd
	ld (07800h),a		;42bf
	call fin_de_ronda		;42c2   ; fin_de_ronda: Modo 4
bucle_otra:		; Otra vuelta
	jp bucle		;42c5   ; bucle: Una vuelta

; ----------------------------------------------------------------------
; DATOS reparto_1_largo: Bytes del primer trozo en los ocho repartos
;   0x42c8..0x42d0  (8 bytes)
DATA_reparto_1_largo:
	defb 010h,070h,060h,050h,040h,030h,020h,010h	; 42c8  .p`P@0 .

; ----------------------------------------------------------------------
; DATOS reparto_1_de: De donde sale el primer trozo
;   0x42d0..0x42e0  (16 bytes)
DATA_reparto_1_de:
	defw 0e49fh,0e4afh,0e4bfh,0e4cfh	; 42d0
	defw 0e4dfh,0e4efh,0e4ffh,0e50fh	; 42d8

; ----------------------------------------------------------------------
; DATOS reparto_2_a: A donde va el segundo trozo en la VRAM
;   0x42e0..0x42f0  (16 bytes)
DATA_reparto_2_a:
	defw 01b10h,01b70h,01b60h,01b50h	; 42e0
	defw 01b40h,01b30h,01b20h,01b10h	; 42e8

; ----------------------------------------------------------------------
; DATOS reparto_2_largo: Bytes del segundo trozo
;   0x42f0..0x42f8  (8 bytes)
DATA_reparto_2_largo:
	defb 070h,010h,020h,030h,040h,050h,060h,070h	; 42f0  p. 0@P`p

; ----------------------------------------------------------------------
; DATOS reparto_2_de: De donde sale el segundo trozo
;   0x42f8..0x4308  (16 bytes)
DATA_reparto_2_de:
	defw 0e4afh,0e49fh,0e49fh,0e49fh	; 42f8
	defw 0e49fh,0e49fh,0e49fh,0e49fh	; 4300

; ======================================================================
; CODIGO 0x4308..0x43e4  (220 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== UTILIDADES =====
; ----------------------------------------------------------------------
espera:		; HL cuadros parado
	push af			;4308
espera_otro:		; Un cuadro
	halt			;4309
	dec hl			;430a
	ld a,l			;430b   ; HL = 0?
	or h			;430c
	jr nz,espera_otro		;430d   ; Un cuadro
	pop af			;430f
	ret			;4310
a_vram_2k:		; 2048 bytes de HL a la VRAM DE
	ld bc,00800h		;4311
	call 0005ch		;4314   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ret			;4317
pantalla_limpia:		; Borde negro, letras a 0 y sprites fuera
	ld a,001h		;4318
	ld (0f3ebh),a		;431a   ; color del borde y del fondo (BDRCLR)
	call 00062h		;431d   ; BIOS CHGCLR - Changes the screen colors | CHGCLR: pone el borde
	ld hl,01800h		;4320
	ld bc,00300h		;4323
	xor a			;4326
	call 00056h		;4327   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	ld hl,01b00h		;432a
	ld bc,00080h		;432d
	ld a,0c0h		;4330   ; y = 0xC0: por debajo de la pantalla
	call 00056h		;4332   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	ld hl,0e49fh		;4335   ; sprite 0: y de la nave
	ld b,020h		;4338
quita_sprite:		; La copia de la RAM tambien
	ld (hl),0c0h		;433a
	ld de,00004h		;433c
	add hl,de			;433f
	djnz quita_sprite		;4340   ; los 32
	ret			;4342
graficos_portada:		; Letras y colores de la portada en los tres tercios
	ld hl,0b0a2h		;4343   ; Las letras de la portada, de 8 en 8 bytes
	ld de,00000h		;4346
	call a_vram_2k		;4349   ; a_vram_2k: 2048 bytes de HL a la VRAM DE
	ld hl,0b0a2h		;434c   ; tercio de en medio
	ld de,00800h		;434f
	call a_vram_2k		;4352   ; a_vram_2k: 2048 bytes de HL a la VRAM DE
	ld hl,0b0a2h		;4355   ; tercio de abajo
	ld de,01000h		;4358
	call a_vram_2k		;435b   ; a_vram_2k: 2048 bytes de HL a la VRAM DE
	ld a,008h		;435e   ; banco 8: los colores
	ld (07800h),a		;4360
	ld de,0bab0h		;4363
	ld hl,02000h		;4366   ; tercio de arriba
	call colores_tiras		;4369   ; colores_tiras: Colores en tiras
	ld de,0bab0h		;436c
	ld hl,02800h		;436f
	call colores_tiras		;4372   ; colores_tiras: Colores en tiras
	ld de,0bab0h		;4375
	ld hl,03000h		;4378
	call colores_tiras		;437b   ; colores_tiras: Colores en tiras
	ld a,003h		;437e   ; otra vez el banco de casa
	ld (07800h),a		;4380
	ret			;4383
colores_tiras:		; Colores en tiras: DE apunta a parejas (color, cuantos) y HL a la VRAM; un cuantos 0 acaba
	inc de			;4384
	ld a,(de)			;4385
	ld c,a			;4386
	ld b,000h		;4387
	or a			;4389
	ret z			;438a   ; acabado
	dec de			;438b
	ld a,(de)			;438c
	push bc			;438d
	push de			;438e
	push hl			;438f
	call 00056h		;4390   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	pop hl			;4393
	pop de			;4394
	pop bc			;4395
	add hl,bc			;4396   ; lo siguiente va detras
	inc de			;4397
	inc de			;4398
	jr colores_tiras		;4399
direccion_a_la_nave:		; De (H = y, L = x) a la nave: direccion de 0 a 15
	ld c,000h		;439b
	ex de,hl			;439d   ; D = y, E = x
	ld a,(0e49fh)		;439e   ; sprite 0: y de la nave
	sub d			;43a1   ; distancia en y
	rl c		;43a2   ; C bit 0: la nave esta mas arriba
	bit 0,c		;43a4
	jr z,dir_x		;43a6   ; La distancia en y, de 16 en 16, elige la fila
	ld d,a			;43a8
	xor a			;43a9   ; en positivo
	sub d			;43aa
dir_x:		; La distancia en y, de 16 en 16, elige la fila
	and 0f0h		;43ab
	ld h,000h		;43ad
	ld l,a			;43af
	ld a,(0e4a0h)		;43b0   ; x de la nave
	sub e			;43b3   ; distancia en x
	rl c		;43b4
	bit 0,c		;43b6
	jr z,dir_tabla		;43b8   ; La distancia en x, de 16 en 16, elige la columna
	ld e,a			;43ba
	xor a			;43bb   ; en positivo
	sub e			;43bc
dir_tabla:		; La distancia en x, de 16 en 16, elige la columna
	srl a		;43bd
	srl a		;43bf
	srl a		;43c1
	srl a		;43c3
	add a,l			;43c5
	ld l,a			;43c6
	ld de,043fch		;43c7   ; 16 filas
	add hl,de			;43ca
	ld a,(hl)			;43cb   ; el angulo dentro del cuadrante, de 0 a 4
	ld b,000h		;43cc
	sla c		;43ce   ; el cuadrante, por dos
	ld ix,043e4h		;43d0   ; Las cuatro rutinas de cuadrante
	add ix,bc		;43d4
	ld e,(ix+000h)		;43d6
	ld d,(ix+001h)		;43d9
	ex de,hl			;43dc
	push hl			;43dd
	ld hl,dir_ret		;43de   ; la vuelta es el `ret` de 0x43E3
	ex (sp),hl			;43e1
	jp (hl)			;43e2   ; a la rutina del cuadrante
dir_ret:		; La vuelta de las cuatro
	ret			;43e3

; ----------------------------------------------------------------------
; DATOS dir_cuadrantes: Las cuatro rutinas de cuadrante
;   0x43e4..0x43ec  (8 bytes)
DATA_dir_cuadrantes:
	defw 043ech,043f1h,043f4h,043f5h	; 43e4  -> dir_q0 dir_q1 dir_q2 dir_q3

; ======================================================================
; CODIGO 0x43ec..0x43fc  (16 bytes)
; ======================================================================


dir_q0:		; 8 menos el angulo
	ld e,a			;43ec
	ld a,008h		;43ed
	sub e			;43ef
	ret			;43f0
dir_q1:		; 8 mas el angulo
	add a,008h		;43f1
	ret			;43f3
dir_q2:		; El angulo tal cual
	ret			;43f4
dir_q3:		; 16 menos el angulo; el 0 se queda en 0
	or a			;43f5
	ret z			;43f6
	ld e,a			;43f7
	ld a,010h		;43f8
	sub e			;43fa
	ret			;43fb

; ----------------------------------------------------------------------
; DATOS angulos: 16 filas (distancia en y) por 16 columnas (distancia en x):
;   angulo de 0 a 4
;   0x43fc..0x44fc  (256 bytes)
DATA_angulos:
	defb 002h,003h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h,004h	; 43fc  ................
	defb 001h,002h,003h,003h,003h,003h,003h,004h,004h,004h,004h,004h,004h,004h,004h,004h	; 440c  ................
	defb 000h,001h,002h,002h,003h,003h,003h,003h,003h,003h,003h,003h,004h,004h,004h,004h	; 441c  ................
	defb 000h,001h,002h,002h,002h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h	; 442c  ................
	defb 000h,001h,001h,002h,002h,002h,002h,003h,003h,003h,003h,003h,003h,003h,003h,003h	; 443c  ................
	defb 000h,001h,001h,001h,002h,002h,002h,002h,003h,003h,003h,003h,003h,003h,003h,003h	; 444c  ................
	defb 000h,001h,001h,001h,001h,002h,002h,002h,002h,002h,003h,003h,003h,003h,003h,003h	; 445c  ................
	defb 000h,000h,001h,001h,001h,002h,002h,002h,002h,002h,002h,003h,003h,003h,003h,003h	; 446c  ................
	defb 000h,000h,001h,001h,001h,001h,002h,002h,002h,002h,002h,002h,002h,003h,003h,003h	; 447c  ................
	defb 000h,000h,001h,001h,001h,001h,001h,002h,002h,002h,002h,002h,002h,002h,003h,003h	; 448c  ................
	defb 000h,000h,001h,001h,001h,001h,001h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; 449c  ................
	defb 000h,000h,001h,001h,001h,001h,001h,001h,002h,002h,002h,002h,002h,002h,002h,002h	; 44ac  ................
	defb 000h,000h,000h,001h,001h,001h,001h,001h,001h,002h,002h,002h,002h,002h,002h,002h	; 44bc  ................
	defb 000h,000h,000h,001h,001h,001h,001h,001h,001h,002h,002h,002h,002h,002h,002h,002h	; 44cc  ................
	defb 000h,000h,000h,001h,001h,001h,001h,001h,001h,001h,002h,002h,002h,002h,002h,002h	; 44dc  ................
	defb 000h,000h,000h,001h,001h,001h,001h,001h,001h,001h,001h,002h,002h,002h,002h,002h	; 44ec  ................

; ======================================================================
; CODIGO 0x44fc..0x4546  (74 bytes)
; ======================================================================


graficos_ronda_tienda:		; Las letras de la ronda al volver de la tienda; deja puesto el banco 0x0C
	ld a,(0e213h)		;44fc   ; ronda (0 a 7)
	ld l,a			;44ff
	ld h,000h		;4500
	ld de,04546h		;4502   ; El banco de los graficos de cada ronda
	add hl,de			;4505
	ld a,(hl)			;4506   ; lo que dice la tabla
	ld (07800h),a		;4507   ; el banco de la ronda
	ld hl,0a000h		;450a
	ld de,00000h		;450d
	call a_vram_2k		;4510   ; a_vram_2k: 2048 bytes de HL a la VRAM DE
	ld hl,0a000h		;4513   ; tercio de en medio
	ld de,00800h		;4516
	call a_vram_2k		;4519   ; a_vram_2k: 2048 bytes de HL a la VRAM DE
	ld hl,0a000h		;451c   ; tercio de abajo
	ld de,01000h		;451f
	call a_vram_2k		;4522   ; a_vram_2k: 2048 bytes de HL a la VRAM DE
	ld de,0a800h		;4525
	ld hl,02000h		;4528
	call colores_tiras		;452b   ; colores_tiras: Colores en tiras
	ld de,0a800h		;452e
	ld hl,02800h		;4531
	call colores_tiras		;4534   ; colores_tiras: Colores en tiras
	ld de,0a800h		;4537
	ld hl,03000h		;453a
	call colores_tiras		;453d   ; colores_tiras: Colores en tiras
	ld a,00ch		;4540   ; el banco de la tienda, que es quien ha llamado
	ld (07800h),a		;4542
	ret			;4545

; ----------------------------------------------------------------------
; DATOS banco_ronda: El banco de los graficos de cada ronda
;   0x4546..0x454e  (8 bytes)
DATA_banco_ronda:
	defb 004h,005h,006h,007h,008h,009h,00ah,00bh	; 4546  ........

; ======================================================================
; CODIGO 0x454e..0x4767  (537 bytes)
; ======================================================================


sprites_comunes:		; Los dibujos de sprite que valen para todas las rondas
	ld a,000h		;454e
	ld hl,03800h		;4550   ; los cinco primeros, a cero: son los de la nave, que se escriben sobre la marcha
	ld bc,000a0h		;4553
	call 00056h		;4556   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	ld hl,0b84ah		;4559   ; dibujos 0x14 a 0x5B
	ld de,038a0h		;455c
	ld bc,00240h		;455f
	call 0005ch		;4562   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ld hl,0ba8ah		;4565   ; dibujos 0xEC a 0xFF: el estallido y los trozos de la nave
	ld de,03f60h		;4568
	ld bc,000a0h		;456b
	call 0005ch		;456e   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ret			;4571

; ----------------------------------------------------------------------
; ===== LA CORTINA DEL JEFE =====
; ----------------------------------------------------------------------
cortina:		; Un anillo cada tres cuadros: primero se borra la ronda de fuera adentro y despues crece el color del jefe de dentro afuera
	ld a,(0f02dh)		;4572   ; cortina: cuadros
	inc a			;4575
	ld (0f02dh),a		;4576   ; cortina: cuadros
	cp 003h		;4579   ; uno de cada tres
	ret nz			;457b
	xor a			;457c
	ld (0f02dh),a		;457d   ; cortina: cuadros
	ld a,(0f02ch)		;4580   ; cortina: fase
	or a			;4583
	jr nz,cortina_cierra		;4584   ; Fase 1
	call calla		;4586   ; callado
	ld hl,0e4a7h		;4589   ; sprite 2: las bombas
	ld de,0e4a8h		;458c
	ld (hl),000h		;458f
	ld bc,00077h		;4591
	ldir		;4594   ; sin bombas, disparos, enemigos ni balas
	ld hl,0003ch		;4596
	call espera		;4599   ; espera: HL cuadros parado
	ld a,001h		;459c   ; borde negro
	ld (0f3ebh),a		;459e   ; color del borde y del fondo (BDRCLR)
	call 00062h		;45a1   ; BIOS CHGCLR - Changes the screen colors | CHGCLR: pone el borde
	ld hl,01801h		;45a4   ; primera fila
	ld (0f02fh),hl		;45a7   ; cortina: lado de arriba
	ld hl,01ae1h		;45aa   ; ultima fila
	ld (0f031h),hl		;45ad   ; cortina: lado de abajo
	ld hl,01800h		;45b0   ; primera columna
	ld (0f033h),hl		;45b3   ; cortina: lado izquierdo
	ld hl,0181fh		;45b6   ; ultima columna
	ld (0f035h),hl		;45b9   ; cortina: lado derecho
	ld a,001h		;45bc   ; fase 1
	ld (0f02ch),a		;45be   ; cortina: fase
cortina_cierra:		; Fase 1: un anillo de letras 0
	cp 001h		;45c1
	jp nz,cortina_abre		;45c3   ; cortina_abre: Fase 2
	ld hl,(0f02fh)		;45c6   ; cortina: lado de arriba
	ld a,(0f02eh)		;45c9   ; cortina: anillo
	add a,a			;45cc
	ld b,a			;45cd
	ld a,01eh		;45ce   ; el anillo mide 30 menos dos por vuelta
	sub b			;45d0
	ld (0f037h),a		;45d1   ; cortina: largo
	ld c,a			;45d4
	ld b,000h		;45d5
	ld a,000h		;45d7
	call 00056h		;45d9   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	ld hl,(0f02fh)		;45dc   ; cortina: lado de arriba
	ld de,00021h		;45df   ; fila siguiente, columna siguiente
	add hl,de			;45e2
	ld (0f02fh),hl		;45e3   ; cortina: lado de arriba
	ld hl,(0f031h)		;45e6   ; cortina: lado de abajo
	ld a,(0f037h)		;45e9   ; cortina: largo
	ld c,a			;45ec
	ld b,000h		;45ed
	ld a,000h		;45ef
	call 00056h		;45f1   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	ld hl,(0f031h)		;45f4   ; cortina: lado de abajo
	ld de,0ffe1h		;45f7   ; fila anterior, columna siguiente
	add hl,de			;45fa
	ld (0f031h),hl		;45fb   ; cortina: lado de abajo
	ld hl,(0f033h)		;45fe   ; cortina: lado izquierdo
	ld a,(0f02eh)		;4601   ; cortina: anillo
	add a,a			;4604
	ld b,a			;4605
	ld a,018h		;4606   ; a lo alto, 24 menos dos por vuelta
	sub b			;4608
	ld (0f037h),a		;4609   ; cortina: largo
	ld b,a			;460c
cortina_cierra_izq:		; La columna izquierda, letra a letra
	push bc			;460d
	ld bc,00001h		;460e
	ld a,000h		;4611
	push hl			;4613
	call 00056h		;4614   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	pop hl			;4617
	ld de,00020h		;4618
	add hl,de			;461b
	pop bc			;461c
	djnz cortina_cierra_izq		;461d
	ld hl,(0f033h)		;461f   ; cortina: lado izquierdo
	ld de,00021h		;4622   ; la siguiente, una mas adentro
	add hl,de			;4625
	ld (0f033h),hl		;4626   ; cortina: lado izquierdo
	ld hl,(0f035h)		;4629   ; cortina: lado derecho
	ld a,(0f037h)		;462c   ; cortina: largo
	ld b,a			;462f
cortina_cierra_der:		; La columna derecha
	push bc			;4630
	ld bc,00001h		;4631
	ld a,000h		;4634
	push hl			;4636
	call 00056h		;4637   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	pop hl			;463a
	ld de,00020h		;463b
	add hl,de			;463e
	pop bc			;463f
	djnz cortina_cierra_der		;4640
	ld hl,(0f035h)		;4642   ; cortina: lado derecho
	ld de,0001fh		;4645   ; la siguiente, una mas adentro
	add hl,de			;4648
	ld (0f035h),hl		;4649   ; cortina: lado derecho
	ld a,(0f02eh)		;464c   ; cortina: anillo
	inc a			;464f
	ld (0f02eh),a		;4650   ; cortina: anillo
	cp 00ch		;4653   ; doce anillos
	ret nz			;4655
	ld a,002h		;4656   ; fase 2
	ld (0f02ch),a		;4658   ; cortina: fase
	ret			;465b
cortina_abre:		; Fase 2: prepara el centro
	cp 002h		;465c
	jp nz,cortina_abre_anillo		;465e   ; fase 3: ya preparado
	ld hl,0196ch		;4661
	ld (0f02fh),hl		;4664   ; cortina: lado de arriba
	ld hl,0198ch		;4667
	ld (0f031h),hl		;466a   ; cortina: lado de abajo
	ld hl,0196bh		;466d
	ld (0f033h),hl		;4670   ; cortina: lado izquierdo
	ld hl,01974h		;4673
	ld (0f035h),hl		;4676   ; cortina: lado derecho
	ld a,(0e213h)		;4679   ; ronda (0 a 7)
	ld l,a			;467c
	ld h,000h		;467d
	ld de,04767h		;467f   ; La letra lisa del fondo del jefe en cada ronda
	add hl,de			;4682
	ld a,(hl)			;4683   ; la letra lisa del fondo del jefe
	ld (0f038h),a		;4684   ; cortina: letra
	xor a			;4687
	ld (0f02eh),a		;4688   ; cortina: anillo
	ld a,003h		;468b   ; fase 3
	ld (0f02ch),a		;468d   ; cortina: fase
cortina_abre_anillo:		; Fase 3: un anillo del color del jefe
	ld hl,(0f02fh)		;4690   ; cortina: lado de arriba
	ld a,(0f02eh)		;4693   ; cortina: anillo
	add a,a			;4696
	add a,008h		;4697   ; mide 8 mas dos por vuelta
	ld (0f037h),a		;4699   ; cortina: largo
	ld c,a			;469c
	ld b,000h		;469d
	ld a,(0f038h)		;469f   ; cortina: letra
	call 00056h		;46a2   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	ld hl,(0f02fh)		;46a5   ; cortina: lado de arriba
	ld de,0ffdfh		;46a8   ; una fila mas arriba y una columna antes
	add hl,de			;46ab
	ld (0f02fh),hl		;46ac   ; cortina: lado de arriba
	ld hl,(0f031h)		;46af   ; cortina: lado de abajo
	ld a,(0f037h)		;46b2   ; cortina: largo
	ld c,a			;46b5
	ld b,000h		;46b6
	ld a,(0f038h)		;46b8   ; cortina: letra
	call 00056h		;46bb   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	ld hl,(0f031h)		;46be   ; cortina: lado de abajo
	ld de,0001fh		;46c1   ; una fila mas abajo y una columna antes
	add hl,de			;46c4
	ld (0f031h),hl		;46c5   ; cortina: lado de abajo
	ld hl,(0f033h)		;46c8   ; cortina: lado izquierdo
	ld a,(0f02eh)		;46cb   ; cortina: anillo
	add a,a			;46ce
	add a,002h		;46cf   ; a lo alto, 2 mas dos por vuelta
	ld (0f037h),a		;46d1   ; cortina: largo
	ld b,a			;46d4
cortina_abre_izq:		; La columna izquierda
	push bc			;46d5
	ld bc,00001h		;46d6
	ld a,(0f038h)		;46d9   ; cortina: letra
	push hl			;46dc
	call 00056h		;46dd   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	pop hl			;46e0
	ld de,00020h		;46e1
	add hl,de			;46e4
	pop bc			;46e5
	djnz cortina_abre_izq		;46e6
	ld hl,(0f033h)		;46e8   ; cortina: lado izquierdo
	ld de,0ffdfh		;46eb
	add hl,de			;46ee
	ld (0f033h),hl		;46ef   ; cortina: lado izquierdo
	ld hl,(0f035h)		;46f2   ; cortina: lado derecho
	ld a,(0f037h)		;46f5   ; cortina: largo
	ld b,a			;46f8
cortina_abre_der:		; La columna derecha
	push bc			;46f9
	ld bc,00001h		;46fa
	ld a,(0f038h)		;46fd   ; cortina: letra
	push hl			;4700
	call 00056h		;4701   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	pop hl			;4704
	ld de,00020h		;4705
	add hl,de			;4708
	pop bc			;4709
	djnz cortina_abre_der		;470a
	ld hl,(0f035h)		;470c   ; cortina: lado derecho
	ld de,0ffe1h		;470f
	add hl,de			;4712
	ld (0f035h),hl		;4713   ; cortina: lado derecho
	ld a,(0f02eh)		;4716   ; cortina: anillo
	inc a			;4719
	ld (0f02eh),a		;471a   ; cortina: anillo
	cp 00ch		;471d   ; doce anillos
	ret nz			;471f
	ld hl,0f02ch		;4720   ; cortina: fase
	ld de,0f02dh		;4723   ; cortina: cuadros
	ld bc,0000eh		;4726
	ld (hl),000h		;4729
	ldir		;472b   ; fase y contadores, a cero
	ld a,(0e213h)		;472d   ; ronda (0 a 7)
	ld l,a			;4730
	ld h,000h		;4731
	ld de,0476fh		;4733   ; El color del borde con el jefe
	add hl,de			;4736
	ld a,(hl)			;4737   ; el borde, del color del jefe
	ld (0f3ebh),a		;4738   ; color del borde y del fondo (BDRCLR)
	call 00062h		;473b   ; BIOS CHGCLR - Changes the screen colors | CHGCLR: pone el borde
	ld a,(0e213h)		;473e   ; ronda (0 a 7)
	add a,004h		;4741   ; banco de la ronda
	ld (07800h),a		;4743
	ld hl,0b980h		;4746   ; el dibujo del jefe
	ld de,0cb00h		;4749   ; la tienda, o el dibujo del jefe
	ld bc,000e6h		;474c
	ldir		;474f   ; a 0xCB00
	add a,003h		;4751   ; la ronda 0 deja A = 4 y pone el banco 7; de ese banco no se lee nada antes de volver a cambiarlo
	ld (07800h),a		;4753
	ld hl,0001eh		;4756   ; medio segundo
	call espera		;4759   ; espera: HL cuadros parado
	ld a,001h		;475c
	ld (0f02ah),a		;475e   ; la pelea puede empezar
	ld a,005h		;4761   ; musica 5: el jefe
	call suena		;4763   ; suena: Toca el sonido A guardando los registros
	ret			;4766

; ----------------------------------------------------------------------
; DATOS letra_jefe: La letra lisa del fondo del jefe en cada ronda
;   0x4767..0x476f  (8 bytes)
DATA_letra_jefe:
	defb 030h,02dh,0f3h,0fch,06ch,09fh,007h,035h	; 4767  0-..l..5

; ----------------------------------------------------------------------
; DATOS borde_jefe: El color del borde con el jefe
;   0x476f..0x4777  (8 bytes)
DATA_borde_jefe:
	defb 007h,008h,008h,005h,007h,00eh,003h,00bh	; 476f  ........

; ======================================================================
; CODIGO 0x4777..0x49c8  (593 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LA MUSICA =====
; ----------------------------------------------------------------------
musica_prepara:		; Todo callado y sin efecto
	ld a,001h		;4777
	ld (0f10fh),a		;4779   ; 1: la musica calla
	xor a			;477c
	ld (0f11ah),a		;477d   ; efecto: 1 empieza, 2 suena
	call volumenes_a_cero		;4780   ; volumenes_a_cero: Tambien deja abiertos los tres tonos y el ruido de C
	xor a			;4783
	ld (0f108h),a		;4784   ; cuadros de la nota
	ld (0f120h),a		;4787   ; marca de la musica: 1 se acaba, 2 vuelve
	ld (0f121h),a		;478a   ; la musica se ha acabado
	ret			;478d
musica_cuadro:		; Un cuadro: el efecto, las notas y las marcas de final
	ld a,(0f11ah)		;478e   ; efecto: 1 empieza, 2 suena
	cp 000h		;4791
	call z,mezcla_ritmo		;4793   ; sin efecto, el ruido del ritmo en C
	call nz,mezcla_efecto		;4796   ; con efecto, C es tono
	call efecto_cuadro		;4799   ; efecto_cuadro: Tres bytes por cuadro para el canal C
	ld a,(0f10fh)		;479c   ; 1: la musica calla
	cp 000h		;479f   ; parada
	ret nz			;47a1
	call musica_nota		;47a2   ; musica_nota: Cada tantos cuadros, nota nueva
	ld hl,(0f110h)		;47a5   ; lo que viene en la lista de patrones
	inc hl			;47a8
	ld a,(hl)			;47a9
	cp 0ffh		;47aa   ; 0xFF: se acaba
	call z,marca_acaba		;47ac   ; marca_acaba: Este es el ultimo patron
	cp 0feh		;47af   ; 0xFE: vuelve
	call z,marca_vuelve		;47b1   ; marca_vuelve: Tras este patron, desde el principio
	ld a,(0f121h)		;47b4   ; la musica se ha acabado
	cp 000h		;47b7
	ret z			;47b9   ; no se ha acabado
	ld a,(0f120h)		;47ba   ; marca de la musica: 1 se acaba, 2 vuelve
	cp 001h		;47bd
	jp z,calla		;47bf   ; tras un 0xFF, silencio
	ret			;47c2
mezcla_ritmo:		; Registro 7: tonos A y B, y ruido en C
	ld a,007h		;47c3
	ld e,09ch		;47c5
	jp psg		;47c7   ; psg: Registro A del PSG = E
mezcla_efecto:		; Registro 7: tonos A, B y C
	ld a,007h		;47ca
	ld e,0b8h		;47cc
	jp psg		;47ce   ; psg: Registro A del PSG = E
marca_acaba:		; Este es el ultimo patron
	ld a,001h		;47d1
	ld (0f120h),a		;47d3   ; marca de la musica: 1 se acaba, 2 vuelve
	ret			;47d6
marca_vuelve:		; Tras este patron, desde el principio
	ld a,002h		;47d7
	ld (0f120h),a		;47d9   ; marca de la musica: 1 se acaba, 2 vuelve
	ret			;47dc
musica_nota:		; Cada tantos cuadros, nota nueva; los demas, solo el volumen
	ld a,(0f108h)		;47dd   ; cuadros de la nota
	inc a			;47e0
	ld (0f108h),a		;47e1   ; cuadros de la nota
	ld hl,0f122h		;47e4   ; cuadros por nota
	cp (hl)			;47e7
	jr z,nota_nueva		;47e8   ; toca nota nueva
	jp volumenes		;47ea   ; volumenes: El paso siguiente de las tres curvas
nota_nueva:		; Las tres voces
	xor a			;47ed
	ld (0f108h),a		;47ee   ; cuadros de la nota
	call voz_a		;47f1   ; voz_a: Nota del canal A
	call voz_b		;47f4   ; voz_b: Nota del canal B
	call voz_c		;47f7   ; voz_c: Ritmo en el canal C
	ld a,(0f10fh)		;47fa   ; 1: la musica calla
	or a			;47fd
	ret nz			;47fe
	jp volumenes		;47ff   ; y el primer volumen
voz_a:		; Nota del canal A: 6 sigue la que habia, 7 se acaba el patron
	ld hl,(0f100h)		;4802   ; patron del canal A
	inc hl			;4805
	ld (0f100h),hl		;4806   ; patron del canal A
	ld a,(hl)			;4809
	cp 006h		;480a
	ret z			;480c
	cp 007h		;480d
	jr z,voz_a_patron		;480f   ; Patron siguiente, vuelta al principio o final
	ld e,(hl)			;4811
	ld a,000h		;4812   ; registro 0: periodo, parte fina
	call psg		;4814   ; psg: Registro A del PSG = E
	ld hl,(0f100h)		;4817   ; patron del canal A
	inc hl			;481a
	ld (0f100h),hl		;481b   ; patron del canal A
	ld e,(hl)			;481e
	ld a,001h		;481f   ; registro 1: parte gruesa
	call psg		;4821   ; psg: Registro A del PSG = E
	jp volumen_a		;4824
voz_a_patron:		; Patron siguiente, vuelta al principio o final
	ld a,(0f120h)		;4827   ; marca de la musica: 1 se acaba, 2 vuelve
	cp 000h		;482a
	jr z,voz_a_sigue		;482c   ; Patron siguiente
	cp 002h		;482e
	jr nz,voz_a_final		;4830   ; es el final
	call musica_vuelve		;4832   ; musica_vuelve: La parte que se repite es el sonido siguiente
	jp voz_a		;4835
voz_a_final:		; La musica se ha acabado
	ld a,001h		;4838
	ld (0f121h),a		;483a   ; la musica se ha acabado
	ret			;483d
voz_a_sigue:		; Patron siguiente
	call patron_a		;483e   ; patron_a: El patron siguiente del canal A
	jp voz_a		;4841
volumen_a:		; Que curva de volumen lleva esta musica en el canal A
	ld a,(0f11fh)		;4844   ; musica que suena
	cp 001h		;4847   ; la de la ronda
	jr z,L_4855		;4849
	cp 003h		;484b   ; la 3
	jr z,L_485A		;484d
	cp 005h		;484f   ; la 5
	jr z,L_485F		;4851
	jr volumen_a_7		;4853
L_4855:
	ld a,(0da01h)		;4855   ; volumen del canal A de la musica
	jr volumen_a_curva		;4858
L_485A:
	ld a,(0d4d4h)		;485a   ; volumen A de la musica 3
	jr volumen_a_curva		;485d
L_485F:
	ld a,(0d4e4h)		;485f   ; volumen A de la musica 5
	jr volumen_a_curva		;4862
volumen_a_7:		; La 7
	ld a,(0d554h)		;4864   ; volumen A de la musica 7
volumen_a_curva:		; 0 a 4: una de las cinco curvas
	cp 000h		;4867
	jr z,L_487C		;4869
	cp 001h		;486b
	jr z,L_4881		;486d
	cp 002h		;486f
	jr z,L_4886		;4871
	cp 003h		;4873
	jr z,L_488B		;4875
	ld hl,0d205h		;4877
	jr L_488E		;487a
L_487C:
	ld hl,0d000h		;487c   ; sonidos comunes
	jr L_488E		;487f
L_4881:
	ld hl,0d034h		;4881
	jr L_488E		;4884
L_4886:
	ld hl,0d12dh		;4886
	jr L_488E		;4889
L_488B:
	ld hl,0d137h		;488b
L_488E:
	ld (0f109h),hl		;488e   ; volumen del canal A
	ret			;4891
voz_b:		; Nota del canal B
	ld hl,(0f102h)		;4892   ; patron del canal B
	inc hl			;4895
	ld (0f102h),hl		;4896   ; patron del canal B
	ld a,(hl)			;4899
	cp 006h		;489a
	ret z			;489c
	cp 007h		;489d
	jr z,L_48B7		;489f
	ld e,(hl)			;48a1
	ld a,002h		;48a2   ; registro 2: parte fina
	call psg		;48a4   ; psg: Registro A del PSG = E
	ld hl,(0f102h)		;48a7   ; patron del canal B
	inc hl			;48aa
	ld (0f102h),hl		;48ab   ; patron del canal B
	ld e,(hl)			;48ae
	ld a,003h		;48af   ; registro 3: parte gruesa
	call psg		;48b1   ; psg: Registro A del PSG = E
	jp volumen_b		;48b4
L_48B7:
	call patron_b		;48b7   ; patron_b: El patron siguiente del canal B
	jp voz_b		;48ba
volumen_b:		; La curva del canal B
	ld a,(0f11fh)		;48bd   ; musica que suena
	cp 001h		;48c0
	jr z,L_48CE		;48c2
	cp 003h		;48c4
	jr z,L_48D3		;48c6
	cp 005h		;48c8
	jr z,L_48D8		;48ca
	jr L_48DD		;48cc
L_48CE:
	ld a,(0da02h)		;48ce   ; volumen del canal B de la musica
	jr L_48E0		;48d1
L_48D3:
	ld a,(0d4d5h)		;48d3   ; volumen B de la musica 3
	jr L_48E0		;48d6
L_48D8:
	ld a,(0d4e5h)		;48d8   ; volumen B de la musica 5
	jr L_48E0		;48db
L_48DD:
	ld a,(0d555h)		;48dd   ; volumen B de la musica 7
L_48E0:
	cp 000h		;48e0
	jr z,L_48F5		;48e2
	cp 001h		;48e4
	jr z,L_48FA		;48e6
	cp 002h		;48e8
	jr z,L_48FF		;48ea
	cp 003h		;48ec
	jr z,L_4904		;48ee
	ld hl,0d205h		;48f0
	jr L_4907		;48f3
L_48F5:
	ld hl,0d000h		;48f5   ; sonidos comunes
	jr L_4907		;48f8
L_48FA:
	ld hl,0d034h		;48fa
	jr L_4907		;48fd
L_48FF:
	ld hl,0d12dh		;48ff
	jr L_4907		;4902
L_4904:
	ld hl,0d137h		;4904
L_4907:
	ld (0f10bh),hl		;4907   ; volumen del canal B
	ret			;490a
voz_c:		; Ritmo en el canal C: cada valor que no es 6 ni 7 es un golpe de ruido
	ld a,(0f11eh)		;490b   ; hay ritmo
	or a			;490e
	ret z			;490f   ; sin ritmo
	ld hl,(0f106h)		;4910   ; patron del canal C
	inc hl			;4913
	ld (0f106h),hl		;4914   ; patron del canal C
	ld a,(hl)			;4917
	cp 006h		;4918
	ret z			;491a
	cp 007h		;491b
	jr z,voz_c_patron		;491d   ; Patron siguiente
	ld a,006h		;491f   ; registro 6: el ruido, siempre el mas grave
	ld e,01fh		;4921
	call psg		;4923   ; psg: Registro A del PSG = E
volumen_c:		; La curva del canal C
	ld a,(0f11fh)		;4926   ; musica que suena
	cp 001h		;4929
	jr z,L_4937		;492b
	cp 003h		;492d
	jr z,L_493C		;492f
	cp 005h		;4931
	jr z,L_4941		;4933
	jr L_4946		;4935
L_4937:
	ld a,(0da03h)		;4937   ; volumen del canal C de la musica
	jr L_4949		;493a
L_493C:
	ld a,(0d4d6h)		;493c   ; volumen C de la musica 3
	jr L_4949		;493f
L_4941:
	ld a,(0d4e6h)		;4941   ; volumen C de la musica 5
	jr L_4949		;4944
L_4946:
	ld a,(0d556h)		;4946   ; volumen C de la musica 7
L_4949:
	cp 000h		;4949
	jr z,L_495E		;494b
	cp 001h		;494d
	jr z,L_4963		;494f
	cp 002h		;4951
	jr z,L_4968		;4953
	cp 003h		;4955
	jr z,L_496D		;4957
	ld hl,0d205h		;4959
	jr L_4970		;495c
L_495E:
	ld hl,0d000h		;495e   ; sonidos comunes
	jr L_4970		;4961
L_4963:
	ld hl,0d034h		;4963
	jr L_4970		;4966
L_4968:
	ld hl,0d12dh		;4968
	jr L_4970		;496b
L_496D:
	ld hl,0d137h		;496d
L_4970:
	ld (0f10dh),hl		;4970   ; volumen del canal C
	ret			;4973
voz_c_patron:		; Patron siguiente
	call patron_c		;4974   ; patron_c: El patron siguiente del ritmo
	jp voz_c		;4977   ; voz_c: Ritmo en el canal C
musica_vuelve:		; La parte que se repite es el sonido siguiente (2, 4, 6 u 8)
	xor a			;497a
	ld (0f120h),a		;497b   ; marca de la musica: 1 se acaba, 2 vuelve
	ld a,(0f11fh)		;497e   ; musica que suena
	inc a			;4981
	jp suena_reparte		;4982   ; suena_reparte: Que se pide
calla:		; Silencio, guardando los registros
	push bc			;4985
	push de			;4986
	push hl			;4987
	push ix		;4988
	push iy		;498a
	call calla_ya		;498c   ; calla_ya: Los tres volumenes a 0 y las curvas acabadas
	pop iy		;498f
	pop ix		;4991
	pop hl			;4993
	pop de			;4994
	pop bc			;4995
	ret			;4996
calla_ya:		; Los tres volumenes a 0 y las curvas acabadas
	xor a			;4997
	ld (0f120h),a		;4998   ; marca de la musica: 1 se acaba, 2 vuelve
	ld (0f121h),a		;499b   ; la musica se ha acabado
	ld a,008h		;499e
	ld e,000h		;49a0   ; volumen 0
	call psg		;49a2   ; psg: Registro A del PSG = E
	ld a,009h		;49a5
	ld e,000h		;49a7
	call psg		;49a9   ; psg: Registro A del PSG = E
	ld a,00ah		;49ac
	ld e,000h		;49ae
	call psg		;49b0   ; psg: Registro A del PSG = E
	call volumenes_a_cero		;49b3   ; volumenes_a_cero: Tambien deja abiertos los tres tonos y el ruido de C
	ld a,001h		;49b6   ; y no sigue
	ld (0f10fh),a		;49b8   ; 1: la musica calla
	ld hl,049c8h		;49bb   ; Una curva de volumen acabada
	ld (0f109h),hl		;49be   ; volumen del canal A
	ld (0f10bh),hl		;49c1   ; volumen del canal B
	ld (0f10dh),hl		;49c4   ; volumen del canal C
	ret			;49c7

; ----------------------------------------------------------------------
; DATOS curva_vacia: Una curva de volumen acabada
;   0x49c8..0x49ca  (2 bytes)
DATA_curva_vacia:
	defb 000h,000h	; 49c8

; ======================================================================
; CODIGO 0x49ca..0x49fc  (50 bytes)
; ======================================================================


volumenes_a_cero:		; Tambien deja abiertos los tres tonos y el ruido de C
	ld a,008h		;49ca
	ld e,000h		;49cc
	call psg		;49ce   ; psg: Registro A del PSG = E
	ld a,009h		;49d1
	ld e,000h		;49d3
	call psg		;49d5   ; psg: Registro A del PSG = E
	ld a,00ah		;49d8
	ld e,000h		;49da
	call psg		;49dc   ; psg: Registro A del PSG = E
	ld a,007h		;49df
	ld e,098h		;49e1
	jp psg		;49e3   ; psg: Registro A del PSG = E
patron_a:		; El patron siguiente del canal A
	ld hl,(0f110h)		;49e6   ; orden de patrones del canal A
	inc hl			;49e9
	ld (0f110h),hl		;49ea   ; orden de patrones del canal A
	ld a,(hl)			;49ed
	dec a			;49ee   ; desde 1
	add a,a			;49ef
	ld l,a			;49f0
	ld h,000h		;49f1
	ld de,049fch		;49f3   ; 48 rutinas, una por patron del canal A
	add hl,de			;49f6
	ld e,(hl)			;49f7
	inc hl			;49f8
	ld d,(hl)			;49f9   ; DE = la entrada de la tabla
	ex de,hl			;49fa
	jp (hl)			;49fb   ; a la rutina que pone la direccion

; ----------------------------------------------------------------------
; DATOS patrones_a: 48 rutinas, una por patron del canal A
;   0x49fc..0x4a5c  (96 bytes)
DATA_patrones_a:
	defw 04a5ch,04a62h,04a68h,04a6eh,04a74h,04a7ah,04a80h,04a86h	; 49fc
	defw 04a8ch,04a92h,04a98h,04a9eh,04aa4h,04aaah,04ab0h,04ab6h	; 4a0c
	defw 04abch,04ac2h,04ac8h,04aceh,04ad4h,04adah,04ae0h,04ae6h	; 4a1c
	defw 04aech,04af2h,04af8h,04afeh,04b04h,04b0ah,04b10h,04b16h	; 4a2c
	defw 04b1ch,04b22h,04b28h,04b2eh,04b34h,04b3ah,04b3fh,04b44h	; 4a3c
	defw 04b49h,04b4eh,04b53h,04b58h,04b5dh,04b62h,04b67h,04b6ch	; 4a4c

; ======================================================================
; CODIGO 0x4a5c..0x4b89  (301 bytes)
; ======================================================================


L_4A5C:
	ld hl,0dad0h		;4a5c   ; 25 patrones de la musica de la ronda, de 34 en 34 bytes
	jp patron_a_pon		;4a5f   ; patron_a_pon: Por ahi sigue el canal A
L_4A62:
	ld hl,0daf2h		;4a62
	jp patron_a_pon		;4a65   ; patron_a_pon: Por ahi sigue el canal A
L_4A68:
	ld hl,0db14h		;4a68
	jp patron_a_pon		;4a6b   ; patron_a_pon: Por ahi sigue el canal A
L_4A6E:
	ld hl,0db36h		;4a6e
	jp patron_a_pon		;4a71   ; patron_a_pon: Por ahi sigue el canal A
L_4A74:
	ld hl,0db58h		;4a74
	jp patron_a_pon		;4a77   ; patron_a_pon: Por ahi sigue el canal A
L_4A7A:
	ld hl,0db7ah		;4a7a
	jp patron_a_pon		;4a7d   ; patron_a_pon: Por ahi sigue el canal A
L_4A80:
	ld hl,0db9ch		;4a80
	jp patron_a_pon		;4a83   ; patron_a_pon: Por ahi sigue el canal A
L_4A86:
	ld hl,0dbbeh		;4a86
	jp patron_a_pon		;4a89   ; patron_a_pon: Por ahi sigue el canal A
L_4A8C:
	ld hl,0dbe0h		;4a8c
	jp patron_a_pon		;4a8f   ; patron_a_pon: Por ahi sigue el canal A
L_4A92:
	ld hl,0dc02h		;4a92
	jp patron_a_pon		;4a95   ; patron_a_pon: Por ahi sigue el canal A
L_4A98:
	ld hl,0dc24h		;4a98
	jp patron_a_pon		;4a9b   ; patron_a_pon: Por ahi sigue el canal A
L_4A9E:
	ld hl,0dc46h		;4a9e
	jp patron_a_pon		;4aa1   ; patron_a_pon: Por ahi sigue el canal A
L_4AA4:
	ld hl,0dc68h		;4aa4
	jp patron_a_pon		;4aa7   ; patron_a_pon: Por ahi sigue el canal A
L_4AAA:
	ld hl,0dc8ah		;4aaa
	jp patron_a_pon		;4aad   ; patron_a_pon: Por ahi sigue el canal A
L_4AB0:
	ld hl,0dcach		;4ab0
	jp patron_a_pon		;4ab3   ; patron_a_pon: Por ahi sigue el canal A
L_4AB6:
	ld hl,0dcceh		;4ab6
	jp patron_a_pon		;4ab9   ; patron_a_pon: Por ahi sigue el canal A
L_4ABC:
	ld hl,0dcf0h		;4abc
	jp patron_a_pon		;4abf   ; patron_a_pon: Por ahi sigue el canal A
L_4AC2:
	ld hl,0dd12h		;4ac2
	jp patron_a_pon		;4ac5   ; patron_a_pon: Por ahi sigue el canal A
L_4AC8:
	ld hl,0dd34h		;4ac8
	jp patron_a_pon		;4acb   ; patron_a_pon: Por ahi sigue el canal A
L_4ACE:
	ld hl,0dd56h		;4ace
	jp patron_a_pon		;4ad1   ; patron_a_pon: Por ahi sigue el canal A
L_4AD4:
	ld hl,0dd78h		;4ad4
	jp patron_a_pon		;4ad7   ; patron_a_pon: Por ahi sigue el canal A
L_4ADA:
	ld hl,0dd9ah		;4ada
	jp patron_a_pon		;4add   ; patron_a_pon: Por ahi sigue el canal A
L_4AE0:
	ld hl,0ddbch		;4ae0
	jp patron_a_pon		;4ae3   ; patron_a_pon: Por ahi sigue el canal A
L_4AE6:
	ld hl,0dddeh		;4ae6
	jp patron_a_pon		;4ae9   ; patron_a_pon: Por ahi sigue el canal A
L_4AEC:
	ld hl,0de00h		;4aec
	jp patron_a_pon		;4aef   ; patron_a_pon: Por ahi sigue el canal A
L_4AF2:
	ld hl,0d581h		;4af2   ; desde aqui, los de las musicas 3, 5 y 7
	jp patron_a_pon		;4af5   ; patron_a_pon: Por ahi sigue el canal A
L_4AF8:
	ld hl,0d5a3h		;4af8
	jp patron_a_pon		;4afb   ; patron_a_pon: Por ahi sigue el canal A
L_4AFE:
	ld hl,0d5bfh		;4afe
	jp patron_a_pon		;4b01   ; patron_a_pon: Por ahi sigue el canal A
L_4B04:
	ld hl,0d5d2h		;4b04
	jp patron_a_pon		;4b07   ; patron_a_pon: Por ahi sigue el canal A
L_4B0A:
	ld hl,0d5e7h		;4b0a
	jp patron_a_pon		;4b0d   ; patron_a_pon: Por ahi sigue el canal A
L_4B10:
	ld hl,0d5fch		;4b10
	jp patron_a_pon		;4b13   ; patron_a_pon: Por ahi sigue el canal A
L_4B16:
	ld hl,0d60fh		;4b16
	jp patron_a_pon		;4b19   ; patron_a_pon: Por ahi sigue el canal A
L_4B1C:
	ld hl,0d624h		;4b1c
	jp patron_a_pon		;4b1f   ; patron_a_pon: Por ahi sigue el canal A
L_4B22:
	ld hl,0d639h		;4b22
	jp patron_a_pon		;4b25   ; patron_a_pon: Por ahi sigue el canal A
L_4B28:
	ld hl,0d64ch		;4b28
	jp patron_a_pon		;4b2b   ; patron_a_pon: Por ahi sigue el canal A
L_4B2E:
	ld hl,0d65fh		;4b2e
	jp patron_a_pon		;4b31
L_4B34:
	ld hl,0d672h		;4b34
	jp patron_a_pon		;4b37
L_4B3A:
	ld hl,0d685h		;4b3a
	jr patron_a_pon		;4b3d
L_4B3F:
	ld hl,0d698h		;4b3f
	jr patron_a_pon		;4b42
L_4B44:
	ld hl,0d6aah		;4b44
	jr patron_a_pon		;4b47
L_4B49:
	ld hl,0d6bfh		;4b49
	jr patron_a_pon		;4b4c
L_4B4E:
	ld hl,0d6d4h		;4b4e
	jr patron_a_pon		;4b51
L_4B53:
	ld hl,0d6e9h		;4b53
	jr patron_a_pon		;4b56
L_4B58:
	ld hl,0d6ffh		;4b58
	jr patron_a_pon		;4b5b
L_4B5D:
	ld hl,0d714h		;4b5d
	jr patron_a_pon		;4b60
L_4B62:
	ld hl,0d728h		;4b62
	jr patron_a_pon		;4b65
L_4B67:
	ld hl,0d73dh		;4b67
	jr patron_a_pon		;4b6a
L_4B6C:
	ld hl,0d752h		;4b6c   ; de aqui al ultimo
patron_a_pon:		; Por ahi sigue el canal A
	ld (0f100h),hl		;4b6f   ; patron del canal A
	ret			;4b72
patron_b:		; El patron siguiente del canal B
	ld hl,(0f112h)		;4b73   ; orden de patrones del canal B
	inc hl			;4b76
	ld (0f112h),hl		;4b77   ; orden de patrones del canal B
	ld a,(hl)			;4b7a
	dec a			;4b7b   ; desde 1
	add a,a			;4b7c
	ld l,a			;4b7d
	ld h,000h		;4b7e
	ld de,04b89h		;4b80   ; 37 rutinas, una por patron del canal B
	add hl,de			;4b83
	ld e,(hl)			;4b84
	inc hl			;4b85
	ld d,(hl)			;4b86   ; DE = la entrada de la tabla
	ex de,hl			;4b87
	jp (hl)			;4b88

; ----------------------------------------------------------------------
; DATOS patrones_b: 37 rutinas, una por patron del canal B
;   0x4b89..0x4bd3  (74 bytes)
DATA_patrones_b:
	defw 04bd3h,04bd9h,04bdfh,04be5h,04bebh,04bf1h,04bf7h,04bfdh	; 4b89
	defw 04c03h,04c09h,04c0fh,04c15h,04c1bh,04c21h,04c26h,04c2bh	; 4b99
	defw 04c30h,04c35h,04c3ah,04c3fh,04c44h,04c49h,04c4eh,04c53h	; 4ba9
	defw 04c58h,04c5dh,04c62h,04c67h,04c6ch,04c71h,04c76h,04c7bh	; 4bb9
	defw 04c80h,04c85h,04c8ah,04c8fh,04c94h	; 4bc9

; ======================================================================
; CODIGO 0x4bd3..0x4cb3  (224 bytes)
; ======================================================================


L_4BD3:
	ld hl,0de22h		;4bd3   ; 20 patrones de la musica de la ronda
	jp patron_b_pon		;4bd6   ; patron_b_pon: Por ahi sigue el canal B
L_4BD9:
	ld hl,0de44h		;4bd9
	jp patron_b_pon		;4bdc   ; patron_b_pon: Por ahi sigue el canal B
L_4BDF:
	ld hl,0de66h		;4bdf
	jp patron_b_pon		;4be2   ; patron_b_pon: Por ahi sigue el canal B
L_4BE5:
	ld hl,0de88h		;4be5
	jp patron_b_pon		;4be8   ; patron_b_pon: Por ahi sigue el canal B
L_4BEB:
	ld hl,0deaah		;4beb
	jp patron_b_pon		;4bee   ; patron_b_pon: Por ahi sigue el canal B
L_4BF1:
	ld hl,0decch		;4bf1
	jp patron_b_pon		;4bf4   ; patron_b_pon: Por ahi sigue el canal B
L_4BF7:
	ld hl,0deeeh		;4bf7
	jp patron_b_pon		;4bfa   ; patron_b_pon: Por ahi sigue el canal B
L_4BFD:
	ld hl,0df10h		;4bfd
	jp patron_b_pon		;4c00   ; patron_b_pon: Por ahi sigue el canal B
L_4C03:
	ld hl,0df32h		;4c03
	jp patron_b_pon		;4c06   ; patron_b_pon: Por ahi sigue el canal B
L_4C09:
	ld hl,0df54h		;4c09
	jp patron_b_pon		;4c0c   ; patron_b_pon: Por ahi sigue el canal B
L_4C0F:
	ld hl,0df76h		;4c0f
	jp patron_b_pon		;4c12   ; patron_b_pon: Por ahi sigue el canal B
L_4C15:
	ld hl,0df98h		;4c15
	jp patron_b_pon		;4c18   ; patron_b_pon: Por ahi sigue el canal B
L_4C1B:
	ld hl,0dfbah		;4c1b
	jp patron_b_pon		;4c1e   ; patron_b_pon: Por ahi sigue el canal B
L_4C21:
	ld hl,0dfdch		;4c21
	jr patron_b_pon		;4c24
L_4C26:
	ld hl,0dffeh		;4c26
	jr patron_b_pon		;4c29
L_4C2B:
	ld hl,0e020h		;4c2b
	jr patron_b_pon		;4c2e
L_4C30:
	ld hl,0e042h		;4c30
	jr patron_b_pon		;4c33
L_4C35:
	ld hl,0e064h		;4c35
	jr patron_b_pon		;4c38
L_4C3A:
	ld hl,0e086h		;4c3a
	jr patron_b_pon		;4c3d
L_4C3F:
	ld hl,0e0a8h		;4c3f
	jr patron_b_pon		;4c42
L_4C44:
	ld hl,0d765h		;4c44   ; desde aqui, los de las musicas 3, 5 y 7
	jr patron_b_pon		;4c47
L_4C49:
	ld hl,0d77fh		;4c49
	jr patron_b_pon		;4c4c
L_4C4E:
	ld hl,0d797h		;4c4e
	jr patron_b_pon		;4c51
L_4C53:
	ld hl,0d7b9h		;4c53
	jr patron_b_pon		;4c56
L_4C58:
	ld hl,0d7dbh		;4c58
	jr patron_b_pon		;4c5b
L_4C5D:
	ld hl,0d7fdh		;4c5d
	jr patron_b_pon		;4c60
L_4C62:
	ld hl,0d81fh		;4c62
	jr patron_b_pon		;4c65
L_4C67:
	ld hl,0d841h		;4c67
	jr patron_b_pon		;4c6a
L_4C6C:
	ld hl,0d863h		;4c6c
	jr patron_b_pon		;4c6f
L_4C71:
	ld hl,0d878h		;4c71
	jr patron_b_pon		;4c74
L_4C76:
	ld hl,0d88dh		;4c76
	jr patron_b_pon		;4c79
L_4C7B:
	ld hl,0d8a2h		;4c7b
	jr patron_b_pon		;4c7e
L_4C80:
	ld hl,0d8b8h		;4c80
	jr patron_b_pon		;4c83
L_4C85:
	ld hl,0d8cdh		;4c85
	jr patron_b_pon		;4c88
L_4C8A:
	ld hl,0d8e1h		;4c8a
	jr patron_b_pon		;4c8d
L_4C8F:
	ld hl,0d8f6h		;4c8f
	jr patron_b_pon		;4c92
L_4C94:
	ld hl,0d90bh		;4c94
	jr patron_b_pon		;4c97
patron_b_pon:		; Por ahi sigue el canal B
	ld (0f102h),hl		;4c99   ; patron del canal B
	ret			;4c9c
patron_c:		; El patron siguiente del ritmo
	ld hl,(0f116h)		;4c9d   ; orden de patrones del canal C
	inc hl			;4ca0
	ld (0f116h),hl		;4ca1   ; orden de patrones del canal C
	ld a,(hl)			;4ca4
	dec a			;4ca5   ; desde 1
	add a,a			;4ca6
	ld l,a			;4ca7
	ld h,000h		;4ca8
	ld de,04cb3h		;4caa   ; 9 rutinas, una por patron del ritmo
	add hl,de			;4cad
	ld e,(hl)			;4cae
	inc hl			;4caf
	ld d,(hl)			;4cb0   ; DE = la entrada de la tabla
	ex de,hl			;4cb1
	jp (hl)			;4cb2

; ----------------------------------------------------------------------
; DATOS patrones_c: 9 rutinas, una por patron del ritmo
;   0x4cb3..0x4cc5  (18 bytes)
DATA_patrones_c:
	defw 04cc5h,04ccah,04ccfh,04cd4h,04cd9h,04cdeh,04ce3h,04ce8h,04cedh	; 4cb3

; ======================================================================
; CODIGO 0x4cc5..0x52fd  (1592 bytes)
; ======================================================================


L_4CC5:
	ld hl,0e0cah		;4cc5   ; 5 patrones de la musica de la ronda, de 18 en 18 bytes
	jr patron_c_pon		;4cc8
L_4CCA:
	ld hl,0e0dch		;4cca
	jr patron_c_pon		;4ccd
L_4CCF:
	ld hl,0e0eeh		;4ccf
	jr patron_c_pon		;4cd2
L_4CD4:
	ld hl,0e100h		;4cd4
	jr patron_c_pon		;4cd7
L_4CD9:
	ld hl,0e112h		;4cd9
	jr patron_c_pon		;4cdc
L_4CDE:
	ld hl,0d91eh		;4cde   ; desde aqui, los de las musicas 3, 5 y 7
	jr patron_c_pon		;4ce1
L_4CE3:
	ld hl,0d930h		;4ce3
	jr patron_c_pon		;4ce6
L_4CE8:
	ld hl,0d942h		;4ce8
	jr patron_c_pon		;4ceb
L_4CED:
	ld hl,0d954h		;4ced
patron_c_pon:		; Por ahi sigue el ritmo
	ld (0f106h),hl		;4cf0   ; patron del canal C
	ret			;4cf3
volumenes:		; El paso siguiente de las tres curvas; un 0 las para
	ld hl,(0f109h)		;4cf4   ; volumen del canal A
	ld a,(hl)			;4cf7
	cp 000h		;4cf8
	jr z,volumenes_b		;4cfa   ; Canal B
	inc hl			;4cfc   ; canal A
	ld (0f109h),hl		;4cfd   ; volumen del canal A
	ld a,(hl)			;4d00
	ld e,a			;4d01
	ld a,008h		;4d02
	call psg		;4d04   ; psg: Registro A del PSG = E
volumenes_b:		; Canal B
	ld hl,(0f10bh)		;4d07   ; volumen del canal B
	ld a,(hl)			;4d0a
	cp 000h		;4d0b
	jr z,volumenes_c		;4d0d   ; Canal C, si no lo tiene un efecto
	inc hl			;4d0f
	ld (0f10bh),hl		;4d10   ; volumen del canal B
	ld a,(hl)			;4d13
	ld e,a			;4d14
	ld a,009h		;4d15
	call psg		;4d17   ; psg: Registro A del PSG = E
volumenes_c:		; Canal C, si no lo tiene un efecto
	ld hl,(0f10dh)		;4d1a   ; volumen del canal C
	ld a,(hl)			;4d1d
	cp 000h		;4d1e
	ret z			;4d20
	inc hl			;4d21
	ld (0f10dh),hl		;4d22   ; volumen del canal C
	ld a,(0f11ah)		;4d25   ; efecto: 1 empieza, 2 suena
	cp 000h		;4d28
	ret nz			;4d2a   ; lo tiene un efecto
	ld a,(hl)			;4d2b
	ld e,a			;4d2c
	ld a,00ah		;4d2d   ; registro 10
psg:		; Registro A del PSG = E
	di			;4d2f
	out (0a0h),a		;4d30
	push af			;4d32
	ld a,e			;4d33
	out (0a1h),a		;4d34   ; el valor
	ei			;4d36
	pop af			;4d37
	ret			;4d38
suena:		; Toca el sonido A guardando los registros: 0 silencio, 1 a 8 musica, 9 a 0x16 efecto
	push bc			;4d39
	push de			;4d3a
	push hl			;4d3b
	push ix		;4d3c
	push iy		;4d3e
	call suena_ya		;4d40   ; suena_ya: Apunta la musica y reparte
	pop iy		;4d43
	pop ix		;4d45
	pop hl			;4d47
	pop de			;4d48
	pop bc			;4d49
	ret			;4d4a
suena_ya:		; Apunta la musica y reparte
	cp 008h		;4d4b
	jr nc,suena_reparte		;4d4d   ; los efectos no cambian la musica apuntada
	ld (0f11fh),a		;4d4f   ; musica que suena
suena_reparte:		; Que se pide
	cp 000h		;4d52
	jp z,calla		;4d54   ; 0: silencio
	cp 001h		;4d57
	jp z,suena_1		;4d59   ; 1: la de la ronda, la tienda o el final, la que este en 0xDA00
	cp 002h		;4d5c
	jp z,suena_2		;4d5e   ; 2: su vuelta
	cp 003h		;4d61
	jp z,suena_3		;4d63   ; 3: jefe destruido
	cp 004h		;4d66
	jp z,suena_4		;4d68   ; 4: su vuelta
	cp 005h		;4d6b
	jp z,suena_5		;4d6d   ; 5: el jefe
	cp 006h		;4d70
	jp z,suena_6		;4d72   ; 6: su vuelta
	cp 007h		;4d75
	jp z,suena_7		;4d77   ; 7: GAME OVER
	cp 008h		;4d7a
	jp z,suena_8		;4d7c   ; 8: su vuelta
	cp 009h		;4d7f   ; 9 a 0x16: los catorce efectos
	jp z,efecto_0		;4d81   ; efecto_0: 9
	cp 00ah		;4d84
	jp z,efecto_1		;4d86   ; efecto_1: 0x0A
	cp 00bh		;4d89
	jp z,efecto_2		;4d8b   ; efecto_2: 0x0B
	cp 00ch		;4d8e
	jp z,efecto_3		;4d90   ; efecto_3: 0x0C
	cp 00dh		;4d93
	jp z,efecto_4		;4d95   ; efecto_4: 0x0D
	cp 00eh		;4d98
	jp z,efecto_5		;4d9a   ; efecto_5: 0x0E
	cp 00fh		;4d9d
	jp z,efecto_6		;4d9f   ; efecto_6: 0x0F
	cp 010h		;4da2
	jp z,efecto_7		;4da4   ; efecto_7: 0x10
	cp 011h		;4da7
	jp z,efecto_8		;4da9   ; efecto_8: 0x11
	cp 012h		;4dac
	jp z,efecto_9		;4dae   ; efecto_9: 0x12
	cp 013h		;4db1
	jp z,efecto_10		;4db3   ; efecto_10: 0x13
	cp 014h		;4db6
	jp z,efecto_11		;4db8   ; efecto_11: 0x14
	cp 015h		;4dbb
	jp z,efecto_12		;4dbd   ; efecto_12: 0x15
	cp 016h		;4dc0
	jp z,efecto_13		;4dc2   ; efecto_13: 0x16
	ret			;4dc5
suena_1:		; La musica cargada en 0xDA00
	ld a,(0da00h)		;4dc6   ; la musica de la ronda
	ld (0f122h),a		;4dc9   ; cuadros por nota
	ld hl,0da04h		;4dcc   ; la lista del canal A
	call lista_a		;4dcf   ; lista_a: Lista de patrones del canal A
	ld hl,0da48h		;4dd2   ; la lista del canal B
	call lista_b		;4dd5   ; lista_b: Lista de patrones del canal B
	ld hl,0da8ch		;4dd8   ; la lista del ritmo
	call lista_c		;4ddb   ; lista_c: Lista del ritmo
	jp musica_arranca		;4dde   ; musica_arranca: La primera nota sale en el cuadro siguiente
suena_2:		; La vuelta de la 1: las tres listas de despues del 0xFE
	ld hl,0da26h		;4de1
	call lista_a		;4de4   ; lista_a: Lista de patrones del canal A
	ld hl,0da6ah		;4de7
	call lista_b		;4dea   ; lista_b: Lista de patrones del canal B
	ld hl,0daaeh		;4ded
	jp lista_c		;4df0   ; lista_c: Lista del ritmo
suena_3:		; Jefe destruido
	ld a,(0d4d3h)		;4df3   ; musicas comunes
	ld (0f122h),a		;4df6   ; cuadros por nota
	ld hl,0d4d7h		;4df9
	call lista_a		;4dfc   ; lista_a: Lista de patrones del canal A
	ld hl,0d4dbh		;4dff
	call lista_b		;4e02   ; lista_b: Lista de patrones del canal B
	ld hl,0d4dfh		;4e05
	call lista_c		;4e08   ; lista_c: Lista del ritmo
	jp musica_arranca		;4e0b   ; musica_arranca: La primera nota sale en el cuadro siguiente
suena_4:		; La vuelta de la 3, que acaba en 0xFF y nunca la pide
	ld hl,0d4dbh		;4e0e
	call lista_a		;4e11   ; lista_a: Lista de patrones del canal A
	ld hl,0d4dfh		;4e14
	call lista_b		;4e17   ; lista_b: Lista de patrones del canal B
	ld hl,0d4e3h		;4e1a   ; cuadros por nota de la musica 5
	jp lista_c		;4e1d   ; lista_c: Lista del ritmo
suena_5:		; El jefe
	ld a,(0d4e3h)		;4e20   ; cuadros por nota de la musica 5
	ld (0f122h),a		;4e23   ; cuadros por nota
	ld hl,0d4e7h		;4e26
	call lista_a		;4e29   ; lista_a: Lista de patrones del canal A
	ld hl,0d50bh		;4e2c
	call lista_b		;4e2f   ; lista_b: Lista de patrones del canal B
	ld hl,0d52fh		;4e32
	call lista_c		;4e35   ; lista_c: Lista del ritmo
	jp musica_arranca		;4e38   ; musica_arranca: La primera nota sale en el cuadro siguiente
suena_6:		; La vuelta de la 5
	ld hl,0d4f9h		;4e3b
	call lista_a		;4e3e   ; lista_a: Lista de patrones del canal A
	ld hl,0d51dh		;4e41
	call lista_b		;4e44   ; lista_b: Lista de patrones del canal B
	ld hl,0d541h		;4e47
	jp lista_c		;4e4a
suena_7:		; GAME OVER
	ld a,(0d553h)		;4e4d   ; cuadros por nota de la musica 7
	ld (0f122h),a		;4e50   ; cuadros por nota
	ld hl,0d557h		;4e53
	call lista_a		;4e56   ; lista_a: Lista de patrones del canal A
	ld hl,0d565h		;4e59
	call lista_b		;4e5c   ; lista_b: Lista de patrones del canal B
	ld hl,0d573h		;4e5f
	call lista_c		;4e62   ; lista_c: Lista del ritmo
	jp musica_arranca		;4e65
suena_8:		; La vuelta de la 7, que acaba en 0xFF y nunca la pide
	ld hl,0d563h		;4e68
	call lista_a		;4e6b   ; lista_a: Lista de patrones del canal A
	ld hl,0d571h		;4e6e
	call lista_b		;4e71   ; lista_b: Lista de patrones del canal B
	ld hl,0d57fh		;4e74
	jp lista_c		;4e77
lista_a:		; Lista de patrones del canal A
	ld (0f110h),hl		;4e7a   ; orden de patrones del canal A
	jp patron_a		;4e7d   ; patron_a: El patron siguiente del canal A
lista_b:		; Lista de patrones del canal B
	ld (0f112h),hl		;4e80   ; orden de patrones del canal B
	jp patron_b		;4e83   ; patron_b: El patron siguiente del canal B
lista_c:		; Lista del ritmo
	ld a,001h		;4e86
	ld (0f11eh),a		;4e88   ; hay ritmo
	ld (0f116h),hl		;4e8b   ; orden de patrones del canal C
	jp patron_c		;4e8e   ; patron_c: El patron siguiente del ritmo
musica_arranca:		; La primera nota sale en el cuadro siguiente
	ld a,(0f122h)		;4e91   ; cuadros por nota
	dec a			;4e94
	ld (0f108h),a		;4e95   ; cuadros de la nota
	ld a,000h		;4e98   ; 0: que suene
	ld (0f10fh),a		;4e9a   ; 1: la musica calla
	ret			;4e9d
efecto_0:		; 9: disparo doble
	ld a,000h		;4e9e
	jr efecto_pide		;4ea0
efecto_1:		; 0x0A: bomba
	ld a,001h		;4ea2
	jr efecto_pide		;4ea4
efecto_2:		; 0x0B: moneda
	ld a,002h		;4ea6
	jr efecto_pide		;4ea8
efecto_3:		; 0x0C: golpe a una base
	ld a,003h		;4eaa
	jr efecto_pide		;4eac
efecto_4:		; 0x0D: base destruida
	ld a,004h		;4eae
	jr efecto_pide		;4eb0
efecto_5:		; 0x0E: laser
	ld a,005h		;4eb2
	jr efecto_pide		;4eb4
efecto_6:		; 0x0F: compra
	ld a,006h		;4eb6
	jr efecto_pide		;4eb8
efecto_7:		; 0x10: tiros del jefe 3
	ld a,007h		;4eba
	jr efecto_pide		;4ebc
efecto_8:		; 0x11: tiros del jefe 7
	ld a,008h		;4ebe
	jr efecto_pide		;4ec0
efecto_9:		; 0x12: tiros de los jefes 2 y 5
	ld a,009h		;4ec2
	jr efecto_pide		;4ec4
efecto_10:		; 0x13: enemigo derribado
	ld a,00ah		;4ec6
	jr efecto_pide		;4ec8
efecto_11:		; 0x14: disparo ancho
	ld a,00bh		;4eca
	jr efecto_pide		;4ecc
efecto_12:		; 0x15
	ld a,00ch		;4ece
	jr efecto_pide		;4ed0
efecto_13:		; 0x16: la nave estalla
	ld a,00dh		;4ed2
	jr efecto_pide		;4ed4
efecto_pide:		; Apunta el efecto; empieza en el cuadro siguiente
	ld (0f11bh),a		;4ed6   ; numero del efecto
	ld a,000h		;4ed9
	ld (0f119h),a		;4edb   ; efecto acabado
	ld a,001h		;4ede
	ld (0f11ah),a		;4ee0   ; efecto: 1 empieza, 2 suena
	ret			;4ee3
efecto_cuadro:		; Tres bytes por cuadro para el canal C: periodo grueso, periodo fino y volumen; 0xFF acaba
	ld a,(0f11ah)		;4ee4   ; efecto: 1 empieza, 2 suena
	cp 000h		;4ee7
	ret z			;4ee9   ; no hay
	cp 001h		;4eea
	call z,efecto_empieza		;4eec   ; empieza ahora
	ld ix,(0f11ch)		;4eef   ; por donde va el efecto
	ld a,(ix+000h)		;4ef3
	cp 0ffh		;4ef6
	jp z,efecto_acaba		;4ef8   ; se acaba
	ld e,a			;4efb
	ld a,005h		;4efc   ; registro 5
	call psg		;4efe   ; psg: Registro A del PSG = E
	ld a,(ix+001h)		;4f01
	ld e,a			;4f04
	ld a,004h		;4f05   ; registro 4
	call psg		;4f07   ; psg: Registro A del PSG = E
	ld a,(ix+002h)		;4f0a
	ld e,a			;4f0d
	ld a,00ah		;4f0e   ; registro 10
	call psg		;4f10   ; psg: Registro A del PSG = E
	inc ix		;4f13   ; el cuadro siguiente
	inc ix		;4f15
	inc ix		;4f17
	ld (0f11ch),ix		;4f19   ; por donde va el efecto
	ret			;4f1d
efecto_empieza:		; La direccion de cada efecto
	ld a,002h		;4f1e
	ld (0f11ah),a		;4f20   ; efecto: 1 empieza, 2 suena
	ld a,(0f11bh)		;4f23   ; numero del efecto
	cp 000h		;4f26
	jr z,efecto_dir_0		;4f28   ; Efecto 0
	cp 001h		;4f2a
	jr z,L_4F64		;4f2c
	cp 002h		;4f2e
	jr z,L_4F69		;4f30
	cp 003h		;4f32
	jr z,L_4F6E		;4f34
	cp 004h		;4f36
	jr z,L_4F73		;4f38
	cp 005h		;4f3a
	jr z,L_4F78		;4f3c
	cp 006h		;4f3e
	jr z,L_4F7D		;4f40
	cp 007h		;4f42
	jr z,L_4F82		;4f44
	cp 008h		;4f46
	jr z,L_4F87		;4f48
	cp 009h		;4f4a
	jr z,L_4F8C		;4f4c
	cp 00ah		;4f4e
	jr z,L_4F91		;4f50
	cp 00bh		;4f52
	jr z,L_4F96		;4f54
	cp 00ch		;4f56
	jr z,L_4F9B		;4f58
	cp 00dh		;4f5a
	jr z,L_4FA0		;4f5c
	ret			;4f5e
efecto_dir_0:		; Efecto 0
	ld hl,0d21fh		;4f5f
	jr efecto_pon		;4f62
L_4F64:
	ld hl,0d22ch		;4f64
	jr efecto_pon		;4f67
L_4F69:
	ld hl,0d269h		;4f69
	jr efecto_pon		;4f6c
L_4F6E:
	ld hl,0d282h		;4f6e
	jr efecto_pon		;4f71
L_4F73:
	ld hl,0d295h		;4f73
	jr efecto_pon		;4f76
L_4F78:
	ld hl,0d2b7h		;4f78
	jr efecto_pon		;4f7b
L_4F7D:
	ld hl,0d2d3h		;4f7d
	jr efecto_pon		;4f80
L_4F82:
	ld hl,0d2dah		;4f82
	jr efecto_pon		;4f85
L_4F87:
	ld hl,0d2e4h		;4f87
	jr efecto_pon		;4f8a
L_4F8C:
	ld hl,0d375h		;4f8c
	jr efecto_pon		;4f8f
L_4F91:
	ld hl,0d38eh		;4f91
	jr efecto_pon		;4f94
L_4F96:
	ld hl,0d3b3h		;4f96
	jr efecto_pon		;4f99
L_4F9B:
	ld hl,0d3cfh		;4f9b
	jr efecto_pon		;4f9e
L_4FA0:
	ld hl,0d42ah		;4fa0
efecto_pon:		; Por ahi empieza
	ld (0f11ch),hl		;4fa3   ; por donde va el efecto
	ret			;4fa6
efecto_acaba:		; El canal C vuelve al ritmo
	xor a			;4fa7
	ld (0f11ah),a		;4fa8   ; efecto: 1 empieza, 2 suena
	ld (0f119h),a		;4fab   ; efecto acabado
	ld a,00ah		;4fae
	ld e,000h		;4fb0
	jp psg		;4fb2   ; psg: Registro A del PSG = E

; ----------------------------------------------------------------------
; ===== LA PORTADA Y LA ENTRADA EN CADA RONDA =====
; ----------------------------------------------------------------------
portada_o_ronda:		; Modo 0: con partida, monta la ronda; sin ella, la portada o la presentacion
	ld a,(0e211h)		;4fb5   ; partida: 0 ninguna, 1 un jugador, 2 y 3 dos, y a quien le toca
	or a			;4fb8
	jp nz,ronda_monta		;4fb9   ; hay partida
	ld a,(0f028h)		;4fbc   ; 1: toca la presentacion
	or a			;4fbf
	jp nz,presentacion		;4fc0   ; toca la presentacion
	ld a,(0ebcch)		;4fc3   ; portada: ya se ha preparado
	or a			;4fc6
	jr nz,portada_monta		;4fc7   ; la portada ya esta preparada
	ld a,001h		;4fc9
	ld (0ebcch),a		;4fcb   ; portada: ya se ha preparado
	xor a			;4fce
	ld (0e32dh),a		;4fcf   ; el disparo corta la presentacion
	call sonidos_a_ram		;4fd2   ; los sonidos comunes, a la RAM
	call graficos_portada		;4fd5   ; graficos_portada: Letras y colores de la portada en los tres tercios
	call sprites_comunes		;4fd8   ; sprites_comunes: Los dibujos de sprite que valen para todas las rondas
	call pantalla_limpia		;4fdb   ; pantalla_limpia: Borde negro, letras a 0 y sprites fuera
	ld hl,0c000h		;4fde   ; mapa de la ronda
	ld de,0c001h		;4fe1
	ld (hl),000h		;4fe4
	ld bc,00bffh		;4fe6
	ldir		;4fe9   ; el texto de la presentacion empieza con una pantalla vacia
	ld a,004h		;4feb
	ld (07800h),a		;4fed
	ld hl,0bac0h		;4ff0   ; banco 4: el principio del texto
	ld de,0c300h		;4ff3   ; presentacion, texto
	ld bc,00300h		;4ff6
	ldir		;4ff9   ; de HL a DE, entero
	ld a,005h		;4ffb
	ld (07800h),a		;4ffd
	ld hl,0bac0h		;5000   ; banco 5: el resto
	ld de,0c600h		;5003   ; presentacion, texto
	ld bc,00320h		;5006
	ldir		;5009   ; de HL a DE, entero
	ld a,003h		;500b
	ld (07800h),a		;500d
portada_monta:		; Una vez: la pantalla y la moneda que hace de cursor
	ld a,(0ebc9h)		;5010   ; portada: ya esta montada
	or a			;5013
	jr nz,portada_elige		;5014   ; Lo que se eligio, o moverse entre las dos lineas
	ld a,001h		;5016
	ld (0ebc9h),a		;5018   ; portada: ya esta montada
	ld a,000h		;501b
	ld (0e4a2h),a		;501d   ; color de la nave
	ld a,(0ebcdh)		;5020   ; portada: ya esta la pantalla
	or a			;5023
	jr nz,portada_elige		;5024   ; la pantalla solo se pinta la primera vez
	ld a,001h		;5026
	ld (0ebcdh),a		;5028   ; portada: ya esta la pantalla
	ld hl,0bb2ah		;502b   ; la portada, 24 filas
	ld de,01800h		;502e
	ld bc,00300h		;5031
	call 0005ch		;5034   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	call pinta_puntos		;5037   ; los puntos y el record
	ld a,01bh		;503a   ; letra 0x1B, el 0: el cero fijo que va detras de los puntos
	ld hl,01828h		;503c
	call 0004dh		;503f   ; BIOS WRTVRM - Writes data in VRAM | WRTVRM: una letra
	ld a,01bh		;5042   ; el del record
	ld hl,01833h		;5044
	call 0004dh		;5047   ; BIOS WRTVRM - Writes data in VRAM | WRTVRM: una letra
	ld a,01bh		;504a   ; el del segundo jugador
	ld hl,0183eh		;504c
	call 0004dh		;504f   ; BIOS WRTVRM - Writes data in VRAM | WRTVRM: una letra
	ld hl,05889h		;5052   ; la moneda del cursor
	ld de,0e49fh		;5055   ; sprite 0: y de la nave
	ld bc,00004h		;5058
	ldir		;505b   ; de HL a DE, entero
portada_elige:		; Lo que se eligio, o moverse entre las dos lineas
	ld a,(0ebcah)		;505d   ; portada: que se ha elegido
	cp 001h		;5060
	jp z,a_presentacion		;5062   ; nadie toco nada: la presentacion
	cp 07bh		;5065
	jp z,un_jugador		;5067   ; y = 0x7B: un jugador
	cp 08bh		;506a
	jp z,dos_jugadores		;506c   ; y = 0x8B: dos jugadores
	ld a,(0e51fh)		;506f   ; teclas: 0-3 direcciones, 4 disparo y 5 bomba recien pulsados
	and 003h		;5072   ; arriba y abajo
	ld l,a			;5074
	ld h,000h		;5075
	add hl,hl			;5077
	ld de,0588dh		;5078   ; lo que se mueve
	add hl,de			;507b
	ld a,(hl)			;507c   ; lo que dice la tabla
	ld b,a			;507d
	ld a,(0e49fh)		;507e   ; sprite 0: y de la nave
	add a,b			;5081
	cp 07bh		;5082   ; primera linea
	jr nc,portada_tope		;5084   ; Segunda linea
	ld a,07bh		;5086
	jr portada_cursor		;5088
portada_tope:		; Segunda linea
	cp 08bh		;508a
	jr c,portada_cursor		;508c   ; La moneda, en su linea
	ld a,08bh		;508e
portada_cursor:		; La moneda, en su linea
	ld (0e49fh),a		;5090   ; sprite 0: y de la nave
	ld (0ebceh),a		;5093   ; portada: y del cursor
	ld a,(0e51fh)		;5096   ; teclas: 0-3 direcciones, 4 disparo y 5 bomba recien pulsados
	bit 4,a		;5099   ; el boton de disparo
	jr nz,portada_boton		;509b   ; Se empieza con la linea en que esta la moneda
	ld hl,(0ebcbh)		;509d   ; sin tocar nada
	inc hl			;50a0
	ld (0ebcbh),hl		;50a1   ; portada: cuadros sin tocar nada
	ld de,0029bh		;50a4   ; 667 vueltas
	xor a			;50a7
	sbc hl,de		;50a8
	ret nz			;50aa
	ld a,000h		;50ab
	ld (0ebc9h),a		;50ad   ; portada: ya esta montada
	ld (0ebcbh),a		;50b0   ; portada: cuadros sin tocar nada
	ld a,001h		;50b3
	ld (0ebcah),a		;50b5   ; portada: que se ha elegido
	ld a,001h		;50b8   ; presentacion en marcha: el disparo la corta
	ld (0e32dh),a		;50ba   ; el disparo corta la presentacion
	ret			;50bd
portada_boton:		; Se empieza con la linea en que esta la moneda
	ld a,000h		;50be
	ld (0ebc9h),a		;50c0   ; portada: ya esta montada
	ld (0ebcbh),a		;50c3   ; portada: cuadros sin tocar nada
	ld a,(0ebceh)		;50c6   ; portada: y del cursor
	ld (0ebcah),a		;50c9   ; portada: que se ha elegido
	ret			;50cc
a_presentacion:		; Un segundo y la presentacion
	ld a,000h		;50cd
	ld (0e211h),a		;50cf   ; partida: 0 ninguna, 1 un jugador, 2 y 3 dos, y a quien le toca
	ld hl,0003ch		;50d2
	call espera		;50d5   ; espera: HL cuadros parado
	ld a,001h		;50d8
	ld (0f028h),a		;50da   ; 1: toca la presentacion
	ld hl,0f022h		;50dd   ; presentacion: en marcha
	ld de,0f023h		;50e0   ; presentacion: por donde va
	ld (hl),000h		;50e3
	ld bc,00005h		;50e5
	ldir		;50e8   ; empieza por el principio
	jp presentacion		;50ea   ; presentacion: El texto sube una fila cada 30 vueltas
un_jugador:		; Partida de uno
	ld a,001h		;50ed
	ld (0e211h),a		;50ef   ; partida: 0 ninguna, 1 un jugador, 2 y 3 dos, y a quien le toca
	jr partida_nueva		;50f2
dos_jugadores:		; Partida de dos: empieza el primero
	ld a,002h		;50f4
	ld (0e211h),a		;50f6   ; partida: 0 ninguna, 1 un jugador, 2 y 3 dos, y a quien le toca
partida_nueva:		; Puntos, dinero, bases y objetos, de nuevo
	ld hl,0e205h		;50f9   ; puntos del jugador 1
	ld de,0e206h		;50fc
	ld (hl),000h		;50ff
	ld bc,0000bh		;5101
	ldir		;5104   ; puntos y dinero de los dos
	ld hl,0e212h		;5106   ; naves de reserva
	ld de,0e213h		;5109   ; ronda (0 a 7)
	ld bc,0028dh		;510c
	dec bc			;510f
	ld (hl),000h		;5110
	ldir		;5112   ; las variables de los dos jugadores
	ld a,002h		;5114   ; dos naves de reserva para cada uno
	ld (0e212h),a		;5116   ; naves de reserva
	ld (0e355h),a		;5119   ; los datos del otro jugador
	ld ix,0e225h		;511c   ; las 12 fichas de la tienda
	call fichas_tienda		;5120   ; la tienda del jugador 1
	ld ix,0e368h		;5123   ; la tienda del otro jugador
	call fichas_tienda		;5127   ; la del jugador 2
	ld hl,052fdh		;512a   ; Lo que se tiene al empezar
	ld de,0e215h		;512d   ; objetos que se tienen (14)
	ld bc,0000eh		;5130
	ldir		;5133   ; los objetos del principio: alas pequenias, disparo doble y bomba sencilla
	ld hl,052fdh		;5135   ; Lo que se tiene al empezar
	ld de,0e358h		;5138   ; objetos del otro jugador
	ld bc,0000eh		;513b
	ldir		;513e   ; de HL a DE, entero
	xor a			;5140
	ld (0e53eh),a		;5141   ; contador del bucle
parpadea_linea:		; La linea elegida parpadea 16 veces, 6 cuadros cada una
	ld hl,05895h		;5144   ; Nueve blancos, "1 PLAYER" y "2 PLAYERS"
	ld a,(0e53eh)		;5147   ; contador del bucle
	and 001h		;514a   ; una vez si y otra no
	jp z,parpadea_donde		;514c   ; La fila de cada linea
	ld hl,0589eh		;514f
	ld a,(0e211h)		;5152   ; partida: 0 ninguna, 1 un jugador, 2 y 3 dos, y a quien le toca
	cp 001h		;5155   ; un jugador
	jp z,parpadea_donde		;5157   ; La fila de cada linea
	ld hl,058a7h		;515a
parpadea_donde:		; La fila de cada linea
	ld de,01a0ch		;515d
	ld a,(0e211h)		;5160   ; partida: 0 ninguna, 1 un jugador, 2 y 3 dos, y a quien le toca
	cp 001h		;5163
	jp z,parpadea_pinta		;5165   ; Nueve letras
	ld de,01a4ch		;5168
parpadea_pinta:		; Nueve letras
	ld bc,00009h		;516b
	call 0005ch		;516e   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ld hl,00006h		;5171
	call espera		;5174   ; espera: HL cuadros parado
	ld hl,0e53eh		;5177   ; contador del bucle
	inc (hl)			;517a
	ld a,(hl)			;517b
	cp 010h		;517c
	jp nz,parpadea_linea		;517e   ; La linea elegida parpadea 16 veces, 6 cuadros cada una
	ld hl,00078h		;5181   ; dos segundos
	call espera		;5184   ; espera: HL cuadros parado
ronda_monta:		; Prepara la ronda: variables, letrero, graficos, bases y musica
	ld a,003h		;5187
	ld (07800h),a		;5189
	call graficos_portada		;518c   ; graficos_portada: Letras y colores de la portada en los tres tercios
	call sprites_comunes		;518f   ; sprites_comunes: Los dibujos de sprite que valen para todas las rondas
	ld a,001h		;5192
	ld (0f3ebh),a		;5194   ; borde negro
	call 00062h		;5197   ; BIOS CHGCLR - Changes the screen colors | CHGCLR: pone el borde
	ld a,(0e2efh)		;519a   ; ha caido la nave
	or a			;519d
	jp nz,ronda_repite		;519e   ; se ha perdido una nave: las bases destruidas siguen destruidas
	ld hl,0e2f1h		;51a1   ; bases y todo lo demas, a cero
	ld de,0e2f2h		;51a4
	ld bc,00064h		;51a7
	dec bc			;51aa
	ld (hl),000h		;51ab
	ldir		;51ad   ; todo el bloque, a cero
	ld hl,0e49fh		;51af   ; sprite 0: y de la nave
	ld de,0e4a0h		;51b2   ; x de la nave
	ld bc,00bb1h		;51b5
	dec bc			;51b8
	ld (hl),000h		;51b9
	ldir		;51bb   ; todo el bloque, a cero
	jp ronda_truco		;51bd
ronda_repite:		; Tras perder una nave: se pierden motor, armas y bombas compradas
	call pierde_todo		;51c0   ; pierde_todo: Motor, arma y bomba, los del principio, y las doce piezas otra vez a la venta
	ld hl,0e32dh		;51c3   ; las bases no se tocan
	ld de,0e32eh		;51c6
	ld bc,00028h		;51c9
	dec bc			;51cc
	ld (hl),000h		;51cd
	ldir		;51cf   ; todo el bloque, a cero
	ld hl,0e49fh		;51d1   ; sprite 0: y de la nave
	ld de,0e4a0h		;51d4   ; x de la nave
	ld bc,00bb1h		;51d7
	dec bc			;51da
	ld (hl),000h		;51db
	ldir		;51dd   ; todo el bloque, a cero
ronda_truco:		; Con el truco de STOP se va a la ronda 8
	ld a,(0e200h)		;51df   ; el truco de STOP
	or a			;51e2
	jr z,ronda_letrero		;51e3   ; "PLAYER n START"
	ld a,007h		;51e5
	ld (0e213h),a		;51e7   ; ronda (0 a 7)
ronda_letrero:		; "PLAYER n START"
	xor a			;51ea
	ld (0e2ebh),a		;51eb   ; hay un globo volando
	ld (0e2ech),a		;51ee   ; el primer globo de la ronda ya se ha probado
	call sonidos_a_ram		;51f1   ; sonidos_a_ram: Bancos 6 y 7
	call pantalla_limpia		;51f4   ; pantalla_limpia: Borde negro, letras a 0 y sprites fuera
	ld a,(0e211h)		;51f7   ; partida: 0 ninguna, 1 un jugador, 2 y 3 dos, y a quien le toca
	or a			;51fa
	jp z,ronda_graficos		;51fb   ; no hay partida
	ld hl,058b0h		;51fe   ; "PLAYER 1 START" y "PLAYER 2 START"
	ld a,(0e211h)		;5201   ; partida: 0 ninguna, 1 un jugador, 2 y 3 dos, y a quien le toca
	cp 003h		;5204
	jp nz,ronda_letrero_2		;5206   ; Quien juega
	ld hl,058beh		;5209
ronda_letrero_2:		; Quien juega
	ld de,01989h		;520c
	ld bc,0000eh		;520f
	call 0005ch		;5212   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ld hl,00032h		;5215   ; cincuenta cuadros
	call espera		;5218   ; espera: HL cuadros parado
	call pantalla_limpia		;521b   ; pantalla_limpia: Borde negro, letras a 0 y sprites fuera
ronda_graficos:		; La tienda, los graficos, el mapa y las bases
	call tienda_a_ram		;521e   ; tienda_a_ram: Las dos mitades de la tienda, de los bancos 4 y 5
	call graficos_ronda		;5221   ; graficos_ronda: Sprites, letras y colores de la ronda
	call mapa_a_ram		;5224   ; mapa_a_ram: El mapa de la ronda, 22 filas de 128 letras, a 0xC000
	call bases_prepara		;5227   ; bases_prepara: Las seis fichas, del banco de la ronda
	ld a,(0e214h)		;522a   ; 1: la vuelta final de jefes
	or a			;522d   ; la vuelta de jefes no pinta el marcador ni pone la musica de la ronda
	jr nz,ronda_empieza		;522e   ; Modo 1, nave en juego y mirando a la derecha
	call borde_ronda		;5230   ; borde_ronda: El color de la ronda para borde y fondo
	call marcador		;5233   ; marcador: Las dos filas de arriba
	call musica_de_ronda		;5236   ; la musica de la ronda, a 0xDA00
ronda_empieza:		; Modo 1, nave en juego y mirando a la derecha
	ld a,001h		;5239
	ld (0e2f0h),a		;523b   ; modo: 0 portada y entrada, 1 ronda, 2 tienda, 3 ronda 8, 4 fin de ronda
	ld (0e2eeh),a		;523e   ; marcador de partida (0, el de la portada)
	ld a,001h		;5241
	ld (0e840h),a		;5243   ; ficha de la nave
	ld (0e57ch),a		;5246   ; hacia donde corre el decorado
	ld (0e521h),a		;5249   ; hacia donde mira la nave: 1, a la derecha
	ld a,(0e214h)		;524c   ; 1: la vuelta final de jefes
	or a			;524f   ; en la vuelta de jefes, el jefe desde el principio
	jr z,ronda_musica		;5250   ; La musica de la ronda
	ld a,001h		;5252
	ld (0e527h),a		;5254   ; 1: esta el jefe
ronda_musica:		; La musica de la ronda
	ld a,(0e214h)		;5257   ; 1: la vuelta final de jefes
	or a			;525a
	jr nz,ronda_bases		;525b   ; Borra del mapa las bases ya destruidas
	ld a,001h		;525d
	call suena		;525f   ; suena: Toca el sonido A guardando los registros
ronda_bases:		; Borra del mapa las bases ya destruidas
	call borra_destruidas		;5262   ; borra_destruidas: Las bases que ya cayeron no vuelven tras perder una nave
	xor a			;5265
	ld (0e2efh),a		;5266   ; ha caido la nave
	ld a,(0e214h)		;5269   ; 1: la vuelta final de jefes
	or a			;526c
	jr nz,vuelta_de_jefes		;526d   ; Antes del primer jefe de la vuelta final, a la tienda
	ld a,(0e213h)		;526f   ; ronda (0 a 7)
	cp 007h		;5272   ; las demas rondas empiezan ya
	ret nz			;5274
	ld a,003h		;5275   ; ronda 8: modo 3
	ld (0e2f0h),a		;5277   ; modo: 0 portada y entrada, 1 ronda, 2 tienda, 3 ronda 8, 4 fin de ronda
	ld a,001h		;527a
	ld (0e527h),a		;527c   ; 1: esta el jefe
	ld c,0ffh		;527f   ; culebra 0
	ld a,(0e200h)		;5281   ; el truco de STOP
	or a			;5284
	jr z,ronda8_banco		;5285   ; Deja puesto el banco 0x0D
	ld c,008h		;5287   ; con el truco, la ultima
ronda8_banco:		; Deja puesto el banco 0x0D
	ld a,c			;5289
	ld (0ed7bh),a		;528a   ; culebra de la ronda 8
	ld a,00dh		;528d
	ld (07800h),a		;528f
	ret			;5292
vuelta_de_jefes:		; Antes del primer jefe de la vuelta final, a la tienda
	ld a,(0e213h)		;5293   ; ronda (0 a 7)
	or a			;5296
	ret nz			;5297   ; solo antes del primero
	ld a,002h		;5298
	ld (0e2f0h),a		;529a   ; modo 2: la tienda
	xor a			;529d
	ld (0e539h),a		;529e   ; tienda: 0 comprar, 1 elegir piezas
	ld (0e53ah),a		;52a1   ; tienda: 0 montar, 1 dentro, 2 salir
	ret			;52a4
sonidos_a_ram:		; Bancos 6 y 7: efectos, curvas de volumen y las musicas 3, 5 y 7
	ld a,006h		;52a5
	ld (07800h),a		;52a7
	ld hl,0bab0h		;52aa
	ld de,0d000h		;52ad   ; sonidos comunes
	ld bc,004d3h		;52b0   ; 1235 bytes
	ldir		;52b3   ; de HL a DE, entero
	ld a,007h		;52b5
	ld (07800h),a		;52b7
	ld hl,0bab0h		;52ba
	ld de,0d4d3h		;52bd   ; musicas comunes
	ld bc,004a0h		;52c0   ; 1184 bytes
	ldir		;52c3   ; de HL a DE, entero
	ld a,003h		;52c5
	ld (07800h),a		;52c7
	ret			;52ca
pierde_todo:		; Motor, arma y bomba, los del principio, y las doce piezas otra vez a la venta
	ld a,000h		;52cb
	ld (0e2e8h),a		;52cd   ; tiempo que le queda al arma (BCD)
	ld (0e2e9h),a		;52d0   ; cuenta de 28 para el tiempo del arma
	ld (0e2e6h),a		;52d3   ; bomba: 0 sencilla, 1 doble, 2 fuego, 3 inteligente, 4 pesada
	ld (0e2e7h),a		;52d6   ; arma: 0 doble, 1 ancha, 2 laser, 3 siete tiros
	ld (0e2e5h),a		;52d9   ; motor (0 a 4)
	ld b,00ch		;52dc   ; doce fichas
	ld ix,0e225h		;52de   ; las 12 fichas de la tienda
	ld de,00010h		;52e2
repone_tienda:		; Se repone, y no se lleva ninguna
	ld (ix+000h),001h		;52e5   ; queda a la venta
	ld (ix+00ch),000h		;52e9   ; cuantos se llevan
	add ix,de		;52ed
	djnz repone_tienda		;52ef
	ld hl,052fdh		;52f1   ; los objetos del principio
	ld de,0e215h		;52f4   ; objetos que se tienen (14)
	ld bc,0000eh		;52f7
	ldir		;52fa   ; de HL a DE, entero
	ret			;52fc

; ----------------------------------------------------------------------
; DATOS objetos_inicio: Lo que se tiene al empezar: 0 alas pequenias, 5
;   disparo doble, 9 bomba sencilla
;   0x52fd..0x530b  (14 bytes)
DATA_objetos_inicio:
	defb 001h,000h,000h,000h,000h,001h,000h,000h,000h,001h,000h,000h,000h,000h	; 52fd  ..............

; ======================================================================
; CODIGO 0x530b..0x5369  (94 bytes)
; ======================================================================


borra_destruidas:		; Las bases que ya cayeron no vuelven tras perder una nave
	ld a,(0e213h)		;530b   ; ronda (0 a 7)
	cp 007h		;530e   ; la ronda 8 no tiene bases
	ret z			;5310
	ld a,(0e214h)		;5311   ; 1: la vuelta final de jefes
	or a			;5314   ; la vuelta de jefes tampoco
	ret nz			;5315
	ld a,(0e527h)		;5316   ; 1: esta el jefe
	or a			;5319
	ret nz			;531a
	ld a,(0e2efh)		;531b   ; solo si se ha perdido una nave
	or a			;531e
	ret z			;531f
	xor a			;5320
	ld (0e53eh),a		;5321   ; contador del bucle
	ld ix,0e2f1h		;5324   ; las 6 bases (10 bytes cada una)
borra_destruidas_otra:		; Seis bases
	ld a,(ix+000h)		;5328   ; base: 0 destruida, 1 en pantalla, 2 fuera
	or a			;532b
	jp nz,borra_destruidas_sigue		;532c   ; La siguiente
	call borra_base		;532f   ; borra_base: Tapa la base con la letra del cielo
borra_destruidas_sigue:		; La siguiente
	ld de,0000ah		;5332
	add ix,de		;5335
	ld hl,0e53eh		;5337   ; contador del bucle
	inc (hl)			;533a
	ld a,(hl)			;533b
	cp 006h		;533c
	jp nz,borra_destruidas_otra		;533e   ; Seis bases
	ret			;5341
borra_base:		; Tapa la base con la letra del cielo (0x2F) o del suelo (0x31)
	ld a,(0e213h)		;5342   ; ronda (0 a 7)
	ld l,a			;5345
	ld h,000h		;5346
	add hl,hl			;5348
	ld de,05369h		;5349   ; Alto y ancho en letras de las bases de cada ronda
	add hl,de			;534c
	ld c,(hl)			;534d   ; alto
	inc hl			;534e
	ld b,(hl)			;534f   ; ancho
	ld l,(ix+006h)		;5350   ; donde empieza en el mapa
	ld h,(ix+007h)		;5353   ; donde esta en el mapa
borra_base_fila:		; Una fila
	push hl			;5356
	push bc			;5357
borra_base_letra:		; Una letra
	ld a,(ix+008h)		;5358   ; letra que la borra
	ld (hl),a			;535b
	inc hl			;535c
	djnz borra_base_letra		;535d
	pop bc			;535f
	pop hl			;5360
	ld de,00080h		;5361   ; el mapa tiene 128 columnas
	add hl,de			;5364
	dec c			;5365
	jr nz,borra_base_fila		;5366   ; Una fila
	ret			;5368

; ----------------------------------------------------------------------
; DATOS tamano_base: Alto y ancho en letras de las bases de cada ronda
;   0x5369..0x5377  (14 bytes)
DATA_tamano_base:
	defb 003h,006h	; 5369
	defb 003h,005h	; 536b
	defb 004h,006h	; 536d
	defb 003h,006h	; 536f
	defb 004h,004h	; 5371
	defb 004h,006h	; 5373
	defb 004h,004h	; 5375

; ======================================================================
; CODIGO 0x5377..0x53ab  (52 bytes)
; ======================================================================


musica_de_ronda:		; 2 KB del banco 0x0E o 0x0F a 0xDA00
	ld a,(0e213h)		;5377   ; ronda (0 a 7)
	ld l,a			;537a
	ld h,000h		;537b
	ld de,053bbh		;537d   ; En que banco esta
	add hl,de			;5380
	ld a,(hl)			;5381   ; el banco
	ld (07800h),a		;5382
	ld a,(0e213h)		;5385   ; ronda (0 a 7)
	ld l,a			;5388
	ld h,000h		;5389
	add hl,hl			;538b
	ld de,053abh		;538c   ; Donde empieza la musica de cada ronda en su banco
	add hl,de			;538f
	ld e,(hl)			;5390
	inc hl			;5391
	ld d,(hl)			;5392   ; DE = la entrada de la tabla
	ex de,hl			;5393   ; donde empieza
	ld de,0da00h		;5394   ; la musica de la ronda
	ld bc,00800h		;5397
	ldir		;539a   ; de HL a DE, entero
	ld a,(0e213h)		;539c   ; ronda (0 a 7)
	ld l,a			;539f
	ld h,000h		;53a0
	ld de,05579h		;53a2   ; Otra vez el banco de cada ronda
	add hl,de			;53a5
	ld a,(hl)			;53a6   ; deja puesto el banco de la ronda
	ld (07800h),a		;53a7
	ret			;53aa

; ----------------------------------------------------------------------
; DATOS musica_donde: Donde empieza la musica de cada ronda en su banco
;   0x53ab..0x53bb  (16 bytes)
DATA_musica_donde:
	defw 0a000h,0a800h,0b000h,0b800h	; 53ab
	defw 0a000h,0a800h,0b000h,0b800h	; 53b3

; ----------------------------------------------------------------------
; DATOS musica_banco: En que banco esta
;   0x53bb..0x53c3  (8 bytes)
DATA_musica_banco:
	defb 00eh,00eh,00eh,00eh,00fh,00fh,00fh,00fh	; 53bb  ........

; ======================================================================
; CODIGO 0x53c3..0x546c  (169 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LA PRESENTACION =====
; ----------------------------------------------------------------------
presentacion:		; El texto sube una fila cada 30 vueltas
	ld a,(0f022h)		;53c3   ; presentacion: en marcha
	or a			;53c6
	jp nz,presentacion_pinta		;53c7   ; ya esta en marcha
	ld hl,0c000h		;53ca   ; desde la pantalla vacia
	ld (0f023h),hl		;53cd   ; presentacion: por donde va
presentacion_pinta:		; 24 filas desde donde va
	ld hl,(0f023h)		;53d0   ; presentacion: por donde va
	ld de,01800h		;53d3
	ld bc,00300h		;53d6
	call 0005ch		;53d9   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ld a,(0f026h)		;53dc   ; presentacion: cuadros
	inc a			;53df
	ld (0f026h),a		;53e0   ; presentacion: cuadros
	cp 01eh		;53e3   ; treinta vueltas
	ret nz			;53e5
	ld a,000h		;53e6
	ld (0f026h),a		;53e8   ; presentacion: cuadros
	ld a,001h		;53eb
	ld (0f022h),a		;53ed   ; presentacion: en marcha
	ld a,(0f027h)		;53f0   ; presentacion: filas
	inc a			;53f3
	ld (0f027h),a		;53f4   ; presentacion: filas
	cp 049h		;53f7   ; 73 filas
	jp z,presentacion_acaba		;53f9   ; Dos segundos quieta y a la portada
	ld hl,(0f023h)		;53fc   ; presentacion: por donde va
	ld de,00020h		;53ff   ; una fila mas abajo
	add hl,de			;5402
	ld (0f023h),hl		;5403   ; presentacion: por donde va
	ret			;5406
presentacion_acaba:		; Dos segundos quieta y a la portada
	ld a,001h		;5407
	ld (0f025h),a		;5409   ; presentacion: acabada
	ld hl,00078h		;540c
	call espera		;540f   ; espera: HL cuadros parado
	ld hl,0ebc9h		;5412   ; portada: ya esta montada
	ld de,0ebcah		;5415   ; portada: que se ha elegido
	ld (hl),000h		;5418
	ld bc,00007h		;541a
	ldir		;541d   ; las variables de la portada, a cero
	xor a			;541f
	ld (0f028h),a		;5420   ; 1: toca la presentacion
	ret			;5423
tienda_a_ram:		; Las dos mitades de la tienda, de los bancos 4 y 5
	ld a,004h		;5424
	ld (07800h),a		;5426
	ld hl,0bde0h		;5429
	ld de,0cb00h		;542c   ; a 0xCB00
	ld bc,00220h		;542f
	ldir		;5432   ; de HL a DE, entero
	ld a,005h		;5434
	ld (07800h),a		;5436
	ld hl,0bde0h		;5439
	ld de,0cd20h		;543c   ; a 0xCD20
	ld bc,00220h		;543f
	ldir		;5442   ; de HL a DE, entero
	ld a,003h		;5444
	ld (07800h),a		;5446
	ret			;5449
fichas_tienda:		; Las doce fichas de la tienda, desde la tabla
	ld b,00ch		;544a
	ld hl,0546ch		;544c   ; Doce piezas
L_544F:
	ld (ix+000h),001h		;544f   ; a la venta
	push bc			;5453
	push hl			;5454
	push ix		;5455
	pop de			;5457
	inc de			;5458
	ld bc,0000bh		;5459
	ldir		;545c   ; objeto, donde se escribe, subida, precio, y y x
	pop hl			;545e
	pop bc			;545f
	ld de,00010h		;5460   ; 16 bytes por ficha
	add ix,de		;5463
	ld de,0000bh		;5465   ; 11 por fila de la tabla
	add hl,de			;5468
	djnz L_544F		;5469
	ret			;546b

; ----------------------------------------------------------------------
; DATOS tienda_inicio: Doce piezas: objeto, donde se escribe (2), subida del
;   precio (2, BCD), precio (3, BCD), y, x (2). Los precios van sin el cero
;   final de la pantalla
;   0x546c..0x54f0  (132 bytes)
DATA_tienda_inicio:
	defb 001h,002h,0cbh,000h,000h,010h,000h,000h,04fh,018h,000h	; 546c  ........O..
	defb 002h,002h,0cdh,000h,000h,050h,000h,000h,08fh,018h,000h	; 5477  .....P.....
	defb 003h,00ch,0cbh,000h,000h,000h,005h,000h,04fh,068h,000h	; 5482  ........Oh.
	defb 004h,00ch,0cdh,000h,000h,000h,030h,000h,08fh,068h,000h	; 548d  ......0..h.
	defb 007h,016h,0cbh,020h,000h,050h,000h,000h,04fh,0b8h,000h	; 5498  ... .P..O..
	defb 006h,016h,0cdh,060h,000h,000h,001h,000h,08fh,0b8h,000h	; 54a3  ...`.......
	defb 008h,020h,0cbh,000h,002h,050h,002h,000h,04fh,008h,001h	; 54ae  . ...P..O..
	defb 00ah,020h,0cdh,010h,000h,010h,000h,000h,08fh,008h,001h	; 54b9  . .........
	defb 00ch,02ah,0cbh,050h,000h,000h,001h,000h,04fh,058h,001h	; 54c4  .*.P....OX.
	defb 00bh,02ah,0cdh,030h,000h,000h,001h,000h,08fh,058h,001h	; 54cf  .*.0.....X.
	defb 00dh,034h,0cbh,050h,000h,000h,001h,000h,04fh,0a8h,001h	; 54da  .4.P....O..
	defb 00eh,034h,0cdh,000h,000h,050h,002h,000h,08fh,0a8h,001h	; 54e5  .4...P.....

; ======================================================================
; CODIGO 0x54f0..0x5520  (48 bytes)
; ======================================================================


borde_ronda:		; El color de la ronda para borde y fondo
	ld a,(0e213h)		;54f0   ; ronda (0 a 7)
	ld l,a			;54f3
	ld h,000h		;54f4
	ld de,05520h		;54f6   ; Color del borde y del fondo de cada ronda
	add hl,de			;54f9
	ld a,(hl)			;54fa   ; lo que dice la tabla
	ld (0f3ebh),a		;54fb   ; color del borde y del fondo (BDRCLR)
	call 00062h		;54fe   ; BIOS CHGCLR - Changes the screen colors | CHGCLR: pone el borde
	ret			;5501
marcador:		; Las dos filas de arriba
	ld hl,01800h		;5502
	ld bc,00040h		;5505
	ld a,02fh		;5508   ; letra 0x2F: el cielo de la ronda
	call 00056h		;550a   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	ld a,(0e213h)		;550d   ; ronda (0 a 7)
	cp 007h		;5510
	ret z			;5512   ; en la ronda 8 no hay marcador
	call marcador_fijo		;5513   ; marcador_fijo: Lo que no cambia
	call pinta_reserva		;5516   ; pinta_reserva: Las naves de reserva
	call pinta_ronda		;5519   ; pinta_ronda: El numero de ronda
	call pinta_equipo		;551c   ; pinta_equipo: El nombre de la bomba y del arma en el marcador
	ret			;551f

; ----------------------------------------------------------------------
; DATOS color_ronda: Color del borde y del fondo de cada ronda
;   0x5520..0x5528  (8 bytes)
DATA_color_ronda:
	defb 002h,007h,00eh,005h,004h,00bh,007h,00bh	; 5520  ........

; ======================================================================
; CODIGO 0x5528..0x5579  (81 bytes)
; ======================================================================


graficos_ronda:		; Sprites, letras y colores de la ronda
	ld a,(0e213h)		;5528   ; ronda (0 a 7)
	ld l,a			;552b
	ld h,000h		;552c
	ld de,05579h		;552e   ; Otra vez el banco de cada ronda
	add hl,de			;5531
	ld a,(hl)			;5532   ; lo que dice la tabla
	ld (07800h),a		;5533   ; el banco de la ronda
	ld hl,0ab00h		;5536   ; los dibujos de sprite de los enemigos
	ld de,03b00h		;5539
	ld bc,00380h		;553c
	call 0005ch		;553f   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ld hl,0a000h		;5542   ; las letras, tercio de arriba
	ld de,00000h		;5545
	call a_vram_2k		;5548   ; a_vram_2k: 2048 bytes de HL a la VRAM DE
	ld hl,0a000h		;554b   ; tercio de en medio
	ld de,00800h		;554e
	call a_vram_2k		;5551   ; a_vram_2k: 2048 bytes de HL a la VRAM DE
	ld hl,0a000h		;5554   ; tercio de abajo
	ld de,01000h		;5557
	call a_vram_2k		;555a   ; a_vram_2k: 2048 bytes de HL a la VRAM DE
	ld de,0a800h		;555d   ; los colores, igual tres veces
	ld hl,02000h		;5560
	call colores_tiras		;5563   ; colores_tiras: Colores en tiras
	ld de,0a800h		;5566
	ld hl,02800h		;5569
	call colores_tiras		;556c   ; colores_tiras: Colores en tiras
	ld de,0a800h		;556f
	ld hl,03000h		;5572
	call colores_tiras		;5575   ; colores_tiras: Colores en tiras
	ret			;5578

; ----------------------------------------------------------------------
; DATOS banco_ronda_2: Otra vez el banco de cada ronda
;   0x5579..0x5581  (8 bytes)
DATA_banco_ronda_2:
	defb 004h,005h,006h,007h,008h,009h,00ah,00bh	; 5579  ........

; ======================================================================
; CODIGO 0x5581..0x55bc  (59 bytes)
; ======================================================================


marcador_fijo:		; Lo que no cambia: "RD.", los ceros finales, el dolar y "1UP" o "2UP"
	ld hl,055bch		;5581   ; "RD
	ld de,0181ah		;5584
	ld bc,00003h		;5587
	call 0005ch		;558a   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ld a,01bh		;558d   ; el cero de los puntos
	ld hl,0180ch		;558f
	call 0004dh		;5592   ; BIOS WRTVRM - Writes data in VRAM | WRTVRM: una letra
	ld a,01bh		;5595   ; el cero del dinero
	ld hl,0182ch		;5597
	call 0004dh		;559a   ; BIOS WRTVRM - Writes data in VRAM | WRTVRM: una letra
	ld a,025h		;559d   ; el dolar
	ld hl,01821h		;559f
	call 0004dh		;55a2   ; BIOS WRTVRM - Writes data in VRAM | WRTVRM: una letra
	ld hl,055bfh		;55a5
	ld a,(0e211h)		;55a8   ; partida: 0 ninguna, 1 un jugador, 2 y 3 dos, y a quien le toca
	cp 003h		;55ab   ; el segundo jugador
	jr nz,marcador_quien		;55ad   ; Tres letras
	ld hl,055c2h		;55af
marcador_quien:		; Tres letras
	ld de,01801h		;55b2
	ld bc,00003h		;55b5
	call 0005ch		;55b8   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ret			;55bb

; ----------------------------------------------------------------------
; DATOS marcador_textos: "RD.", "1UP" y "2UP"
;   0x55bc..0x55c5  (9 bytes)
DATA_marcador_textos:
	defb 012h,004h,029h	; 55bc
	defb 01ch,015h,010h	; 55bf
	defb 01dh,015h,010h	; 55c2

; ======================================================================
; CODIGO 0x55c5..0x567d  (184 bytes)
; ======================================================================


pinta_reserva:		; Las naves de reserva: seis como mucho
	ld a,(0e212h)		;55c5   ; naves de reserva
	cp 007h		;55c8
	jr c,pinta_reserva_n		;55ca   ; Seis letras, una nave por cada una que queda
	ld a,006h		;55cc
pinta_reserva_n:		; Seis letras, una nave por cada una que queda
	ld l,a			;55ce
	ld h,000h		;55cf
	add hl,hl			;55d1
	ld de,05808h		;55d2   ; Las siete listas de las naves de reserva
	add hl,de			;55d5
	ld e,(hl)			;55d6
	inc hl			;55d7
	ld d,(hl)			;55d8   ; DE = la entrada de la tabla
	ex de,hl			;55d9
	ld de,0183ah		;55da
	ld bc,00006h		;55dd
	call 0005ch		;55e0   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ret			;55e3
pinta_equipo:		; El nombre de la bomba y del arma en el marcador
	ld a,(0e2e6h)		;55e4   ; bomba: 0 sencilla, 1 doble, 2 fuego, 3 inteligente, 4 pesada
	ld l,a			;55e7
	ld h,000h		;55e8
	add hl,hl			;55ea
	ld de,05840h		;55eb   ; Nombres de las bombas en el marcador
	add hl,de			;55ee
	ld e,(hl)			;55ef
	inc hl			;55f0
	ld d,(hl)			;55f1   ; DE = la entrada de la tabla
	ex de,hl			;55f2
	ld de,0182fh		;55f3
	ld bc,00007h		;55f6   ; la bomba
	call 0005ch		;55f9   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ld a,(0e2e7h)		;55fc   ; arma: 0 doble, 1 ancha, 2 laser, 3 siete tiros
	ld l,a			;55ff
	ld h,000h		;5600
	add hl,hl			;5602
	ld de,0586dh		;5603   ; Nombres de las armas en el marcador
	add hl,de			;5606
	ld e,(hl)			;5607
	inc hl			;5608
	ld d,(hl)			;5609   ; DE = la entrada de la tabla
	ex de,hl			;560a
	ld de,0180fh		;560b
	ld bc,00005h		;560e   ; el arma
	call 0005ch		;5611   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ret			;5614
pinta_ronda:		; El numero de ronda
	ld a,(0e213h)		;5615   ; ronda (0 a 7)
	add a,01ch		;5618   ; letra 0x1C: el 1
	ld hl,0181eh		;561a
	call 0004dh		;561d   ; BIOS WRTVRM - Writes data in VRAM | WRTVRM: una letra
	ret			;5620
pinta_dinero:		; El dinero del que juega
	ld de,0e20eh		;5621   ; dinero del jugador 2
	ld a,(0e211h)		;5624   ; partida: 0 ninguna, 1 un jugador, 2 y 3 dos, y a quien le toca
	cp 003h		;5627
	jr z,L_562E		;5629
	ld de,0e20bh		;562b   ; dinero del jugador 1
L_562E:
	ld hl,0e556h		;562e   ; cifras de los puntos 1
	call bcd_a_letras		;5631   ; bcd_a_letras: Tres bytes BCD
	ld hl,0e556h		;5634   ; cifras de los puntos 1
	call quita_ceros		;5637   ; los ceros de delante, en blanco
	ld hl,0e556h		;563a   ; cifras de los puntos 1
	ld de,01826h		;563d
	ld bc,00006h		;5640
	call 0005ch		;5643   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ret			;5646

; ----------------------------------------------------------------------
; ===== DINERO Y PUNTOS =====
; ----------------------------------------------------------------------
suma_dinero:		; Suma al dinero la cantidad A de la tabla
	push hl			;5647
	push bc			;5648
	push de			;5649
	push af			;564a
	push ix		;564b
	push iy		;564d
	ld hl,00000h		;564f
	ld e,a			;5652
	ld d,000h		;5653
	add hl,de			;5655   ; A por tres
	add hl,de			;5656
	add hl,de			;5657
	ld de,0567dh		;5658   ; Diez cantidades de dinero en BCD, sin el cero final
	add hl,de			;565b
	push hl			;565c
	pop ix		;565d
	ld a,(0e211h)		;565f   ; sin partida no se suma
	or a			;5662
	jp z,suma_dinero_fin		;5663   ; Devuelve los registros
	ld hl,0e20eh		;5666   ; dinero del jugador 2
	cp 003h		;5669
	jp z,suma_dinero_ya		;566b   ; Al del que juega
	ld hl,0e20bh		;566e   ; dinero del jugador 1
suma_dinero_ya:		; Al del que juega
	call suma_bcd		;5671   ; suma_bcd
suma_dinero_fin:		; Devuelve los registros
	pop iy		;5674
	pop ix		;5676
	pop af			;5678
	pop de			;5679
	pop bc			;567a
	pop hl			;567b
	ret			;567c

; ----------------------------------------------------------------------
; DATOS cantidades: Diez cantidades de dinero en BCD, sin el cero final: 0,
;   10, 50, 100, 200, 500, 1000, 2000, 5000 y 10000
;   0x567d..0x569b  (30 bytes)
DATA_cantidades:
	defb 000h,000h,000h	; 567d
	defb 001h,000h,000h	; 5680
	defb 005h,000h,000h	; 5683
	defb 010h,000h,000h	; 5686
	defb 020h,000h,000h	; 5689
	defb 050h,000h,000h	; 568c
	defb 000h,001h,000h	; 568f
	defb 000h,002h,000h	; 5692
	defb 000h,005h,000h	; 5695
	defb 000h,010h,000h	; 5698

; ======================================================================
; CODIGO 0x569b..0x57b5  (282 bytes)
; ======================================================================


pinta_puntos:		; Los puntos de los dos y el record
	ld hl,0e556h		;569b   ; cifras de los puntos 1
	ld de,0e205h		;569e   ; puntos del jugador 1
	call bcd_a_letras		;56a1   ; bcd_a_letras: Tres bytes BCD
	ld hl,0e556h		;56a4   ; cifras de los puntos 1
	call quita_ceros		;56a7   ; quita_ceros: Los ceros de delante, en blanco
	ld hl,0e55ch		;56aa   ; cifras de los puntos 2
	ld de,0e208h		;56ad   ; puntos del jugador 2
	call bcd_a_letras		;56b0   ; bcd_a_letras: Tres bytes BCD
	ld hl,0e55ch		;56b3   ; cifras de los puntos 2
	call quita_ceros		;56b6   ; quita_ceros: Los ceros de delante, en blanco
	ld hl,0e562h		;56b9   ; cifras del record
	ld de,0e202h		;56bc   ; record
	call bcd_a_letras		;56bf   ; bcd_a_letras: Tres bytes BCD
	ld hl,0e562h		;56c2   ; cifras del record
	call quita_ceros		;56c5   ; quita_ceros: Los ceros de delante, en blanco
	ld a,(0e2eeh)		;56c8   ; marcador de partida (0, el de la portada)
	cp 001h		;56cb   ; en partida, solo los del que juega
	jp z,pinta_puntos_partida		;56cd   ; Los del que juega, arriba a la izquierda
	ld hl,0e556h		;56d0   ; en la portada, los tres
	ld de,01822h		;56d3
	ld bc,00006h		;56d6
	call 0005ch		;56d9   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ld hl,0e55ch		;56dc   ; cifras de los puntos 2
	ld de,01838h		;56df
	ld bc,00006h		;56e2
	call 0005ch		;56e5   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ld hl,0e562h		;56e8   ; cifras del record
	ld de,0182dh		;56eb
	ld bc,00006h		;56ee
	call 0005ch		;56f1   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ret			;56f4
pinta_puntos_partida:		; Los del que juega, arriba a la izquierda
	ld a,(0e211h)		;56f5   ; partida: 0 ninguna, 1 un jugador, 2 y 3 dos, y a quien le toca
	cp 003h		;56f8
	jr z,pinta_puntos_2		;56fa   ; El segundo jugador
	ld hl,0e556h		;56fc   ; cifras de los puntos 1
	ld de,01806h		;56ff
	ld bc,00006h		;5702
	call 0005ch		;5705   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ret			;5708
pinta_puntos_2:		; El segundo jugador
	ld hl,0e55ch		;5709   ; cifras de los puntos 2
	ld de,01806h		;570c
	ld bc,00006h		;570f
	call 0005ch		;5712   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ret			;5715
bcd_a_letras:		; Tres bytes BCD (DE) a seis letras (HL), de mayor a menor
	ld b,003h		;5716
	inc de			;5718
	inc de			;5719
L_571A:
	ld a,(de)			;571a
	srl a		;571b   ; la cifra alta
	srl a		;571d
	srl a		;571f
	srl a		;5721
	add a,01bh		;5723   ; letra 0x1B: el 0
	ld (hl),a			;5725
	inc hl			;5726
	ld a,(de)			;5727
	and 00fh		;5728   ; la cifra baja
	add a,01bh		;572a
	ld (hl),a			;572c
	inc hl			;572d
	dec de			;572e
	djnz L_571A		;572f
	ret			;5731
quita_ceros:		; Los ceros de delante, en blanco
	ld b,006h		;5732
L_5734:
	ld a,(hl)			;5734
	cp 01bh		;5735
	ret nz			;5737   ; la primera que no es cero acaba
	ld a,02fh		;5738
	ld (hl),a			;573a
	inc hl			;573b
	djnz L_5734		;573c
	ret			;573e
suma_puntos:		; Suma a los puntos la cantidad A de la tabla, y al record si se pasa
	push hl			;573f
	push bc			;5740
	push de			;5741
	push af			;5742
	push ix		;5743
	push iy		;5745
	ld hl,00000h		;5747
	ld e,a			;574a
	ld d,000h		;574b
	add hl,de			;574d   ; A por tres
	add hl,de			;574e
	add hl,de			;574f
	ld de,057b5h		;5750   ; Seis cantidades en BCD, sin el cero final
	add hl,de			;5753
	push hl			;5754
	pop ix		;5755
	ld a,(0e211h)		;5757   ; partida: 0 ninguna, 1 un jugador, 2 y 3 dos, y a quien le toca
	cp 000h		;575a
	jp z,suma_puntos_fin		;575c   ; sin partida no se suma
	cp 003h		;575f
	jp z,suma_puntos_2		;5761   ; Los del segundo jugador
	ld hl,0e205h		;5764   ; puntos del jugador 1
	call suma_bcd		;5767   ; suma_bcd
	jp mira_record		;576a
suma_puntos_2:		; Los del segundo jugador
	ld hl,0e208h		;576d   ; puntos del jugador 2
	call suma_bcd		;5770   ; suma_bcd
	jp mira_record		;5773
mira_record:		; Compara de mayor a menor
	ld iy,0e202h		;5776   ; record
	ld a,(0e56ah)		;577a   ; suma en BCD
	cp (iy+002h)		;577d   ; byte alto
	jp z,L_5789		;5780
	jp c,suma_puntos_fin		;5783   ; Devuelve los registros
	jp record_nuevo		;5786
L_5789:
	ld a,(0e569h)		;5789   ; suma en BCD
	cp (iy+001h)		;578c   ; lo de en medio
	jp z,L_5798		;578f
	jp c,suma_puntos_fin		;5792   ; Devuelve los registros
	jp record_nuevo		;5795
L_5798:
	ld a,(0e568h)		;5798   ; suma en BCD
	cp (iy+000h)		;579b   ; byte bajo
	jp c,suma_puntos_fin		;579e   ; Devuelve los registros
record_nuevo:		; Lo que se acaba de sumar es el record
	ld de,0e202h		;57a1   ; record
	ld hl,0e568h		;57a4   ; suma en BCD
	ld bc,00003h		;57a7
	ldir		;57aa   ; de HL a DE, entero
suma_puntos_fin:		; Devuelve los registros
	pop iy		;57ac
	pop ix		;57ae
	pop af			;57b0
	pop de			;57b1
	pop bc			;57b2
	pop hl			;57b3
	ret			;57b4

; ----------------------------------------------------------------------
; DATOS puntos: Seis cantidades en BCD, sin el cero final: 0, 10, 100
;   (enemigo), 1000 (base), 10000 (jefe) y 1000000 (final)
;   0x57b5..0x57c7  (18 bytes)
DATA_puntos:
	defb 000h,000h,000h	; 57b5
	defb 001h,000h,000h	; 57b8
	defb 010h,000h,000h	; 57bb
	defb 000h,001h,000h	; 57be
	defb 000h,010h,000h	; 57c1
	defb 000h,000h,010h	; 57c4

; ======================================================================
; CODIGO 0x57c7..0x5808  (65 bytes)
; ======================================================================


suma_bcd:		; (HL) + (IX), tres bytes BCD; el resultado, en 0xE568 y en su sitio
	ld de,0e568h		;57c7   ; suma en BCD
	ld bc,00003h		;57ca
	ldir		;57cd   ; de HL a DE, entero
	ld a,(0e568h)		;57cf   ; suma en BCD
	add a,(ix+000h)		;57d2
	daa			;57d5
	ld (0e568h),a		;57d6   ; suma en BCD
	ld a,(0e569h)		;57d9   ; suma en BCD
	adc a,(ix+001h)		;57dc
	daa			;57df
	ld (0e569h),a		;57e0   ; suma en BCD
	ld a,(0e56ah)		;57e3   ; suma en BCD
	adc a,(ix+002h)		;57e6
	daa			;57e9
	ld (0e56ah),a		;57ea   ; suma en BCD
	ex de,hl			;57ed
	dec hl			;57ee
	dec de			;57ef
	ld bc,00003h		;57f0
	lddr		;57f3   ; de atras adelante
	ret			;57f5
mapa_a_ram:		; El mapa de la ronda, 22 filas de 128 letras, a 0xC000
	ld a,(0e213h)		;57f6   ; ronda (0 a 7)
	cp 007h		;57f9
	ret z			;57fb   ; la ronda 8 no tiene
	ld hl,0ae80h		;57fc
	ld de,0c000h		;57ff   ; mapa de la ronda
	ld bc,00b00h		;5802
	ldir		;5805   ; de HL a DE, entero
	ret			;5807

; ----------------------------------------------------------------------
; DATOS reserva_dir: Las siete listas de las naves de reserva
;   0x5808..0x5816  (14 bytes)
DATA_reserva_dir:
	defw 05816h,0581ch,05822h,05828h,0582eh,05834h,0583ah	; 5808

; ----------------------------------------------------------------------
; DATOS reserva: De 0 a 6 naves: la letra 0x2E es la nave y la 0x2F el cielo
;   0x5816..0x5840  (42 bytes)
DATA_reserva:
	defb 02fh,02fh,02fh,02fh,02fh,02fh	; 5816
	defb 02eh,02fh,02fh,02fh,02fh,02fh	; 581c
	defb 02eh,02eh,02fh,02fh,02fh,02fh	; 5822
	defb 02eh,02eh,02eh,02fh,02fh,02fh	; 5828
	defb 02eh,02eh,02eh,02eh,02fh,02fh	; 582e
	defb 02eh,02eh,02eh,02eh,02eh,02fh	; 5834
	defb 02eh,02eh,02eh,02eh,02eh,02eh	; 583a

; ----------------------------------------------------------------------
; DATOS bombas_dir: Nombres de las bombas en el marcador
;   0x5840..0x584a  (10 bytes)
DATA_bombas_dir:
	defw 0584ah,05851h,05858h,0585fh,05866h	; 5840

; ----------------------------------------------------------------------
; DATOS bombas_nombre: 1.BOMB, 2.BOMBS, F.BOMB, S.BOMB y H.BOMB
;   0x584a..0x586d  (35 bytes)
DATA_bombas_nombre:
	defb 01ch,029h,002h,00fh,00dh,002h,02fh	; 584a
	defb 01dh,029h,002h,00fh,00dh,002h,013h	; 5851
	defb 006h,029h,002h,00fh,00dh,002h,02fh	; 5858
	defb 013h,029h,002h,00fh,00dh,002h,02fh	; 585f
	defb 008h,029h,002h,00fh,00dh,002h,02fh	; 5866

; ----------------------------------------------------------------------
; DATOS armas_dir: Nombres de las armas en el marcador
;   0x586d..0x5875  (8 bytes)
DATA_armas_dir:
	defw 05875h,0587ah,0587fh,05884h	; 586d  -> DATA_armas_nombre 0x587a 0x587f 0x5884

; ----------------------------------------------------------------------
; DATOS armas_nombre: SHOT, WIDE, LASER y 7.WAY
;   0x5875..0x5889  (20 bytes)
DATA_armas_nombre:
	defb 013h,008h,00fh,014h,02fh	; 5875
	defb 017h,009h,004h,005h,02fh	; 587a
	defb 00ch,001h,013h,005h,012h	; 587f
	defb 022h,029h,017h,001h,019h	; 5884

; ----------------------------------------------------------------------
; DATOS cursor_portada: La moneda de la portada: y, x, dibujo 0x38 y amarillo
;   0x5889..0x588d  (4 bytes)
DATA_cursor_portada:
	defb 07bh,04ch,038h,00ah	; 5889

; ----------------------------------------------------------------------
; DATOS cursor_paso: Lo que se mueve la moneda de la portada con arriba y
;   abajo
;   0x588d..0x5895  (8 bytes)
DATA_cursor_paso:
	defb 000h,000h	; 588d
	defb 0f8h,000h	; 588f
	defb 008h,000h	; 5891
	defb 000h,000h	; 5893

; ----------------------------------------------------------------------
; DATOS lineas_portada: Nueve blancos, "1 PLAYER" y "2 PLAYERS"
;   0x5895..0x58b0  (27 bytes)
DATA_lineas_portada:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5895  .........
	defb 01ch,000h,010h,00ch,001h,019h,005h,012h,000h	; 589e  .........
	defb 01dh,000h,010h,00ch,001h,019h,005h,012h,013h	; 58a7  .........

; ----------------------------------------------------------------------
; DATOS letreros_ronda: "PLAYER 1 START" y "PLAYER 2 START"
;   0x58b0..0x58cc  (28 bytes)
DATA_letreros_ronda:
	defb 010h,00ch,001h,019h,005h,012h,000h,01ch,000h,013h,014h,001h,012h,014h	; 58b0  ..............
	defb 010h,00ch,001h,019h,005h,012h,000h,01dh,000h,013h,014h,001h,012h,014h	; 58be  ..............

; ======================================================================
; CODIGO 0x58cc..0x5c22  (854 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LA NAVE =====
; ----------------------------------------------------------------------
nave:		; Un paso de la nave: dibujos, efecto pendiente y movimiento
	ld a,(0e841h)		;58cc   ; nave: 0 colocar, 1 volando, 2 estallando
	cp 002h		;58cf
	jr z,nave_mueve		;58d1   ; estallando no cambia de dibujos
	call dibujo_bomba		;58d3   ; dibujo_bomba: El dibujo de la bomba, al hueco 0x10
	call dibujo_disparo		;58d6   ; dibujo_disparo: El dibujo del disparo, al hueco 0x0C
	call efecto_pendiente		;58d9   ; efecto_pendiente: Toca el efecto que dejo la interrupcion
	call cascadas		;58dc   ; cascadas: Ronda 7
nave_mueve:		; Segun su estado
	ld a,(0e2e5h)		;58df   ; motor (0 a 4)
	ld (0e842h),a		;58e2   ; motor de la nave
	ld ix,0e840h		;58e5   ; ficha de la nave
	ld iy,0e49fh		;58e9   ; sprite 0: y de la nave
	ld a,(ix+000h)		;58ed   ; la nave esta en juego
	or a			;58f0
	ret z			;58f1   ; no esta en juego
	ld a,(ix+001h)		;58f2   ; estado: 0 colocar, 1 volando, 2 estallando
	cp 001h		;58f5
	jp z,nave_vuela		;58f7   ; volando
	cp 002h		;58fa
	jp z,nave_estalla		;58fc   ; estallando
	ld (iy+000h),057h		;58ff   ; colocar: y = 0x57
	ld (iy+001h),068h		;5903   ; x = 0x68
	ld (iy+002h),004h		;5907   ; patron
	ld (iy+004h),067h		;590b   ; las patas, 16 mas abajo
	ld (iy+005h),068h		;590f   ; x de las patas
	ld (iy+006h),008h		;5913   ; patron de las patas
	ld hl,05c22h		;5917   ; los colores de la ronda
	ld a,(0e213h)		;591a   ; ronda (0 a 7)
	sla a		;591d
	ld e,a			;591f
	ld d,000h		;5920
	add hl,de			;5922
	ld a,(hl)			;5923   ; lo que dice la tabla
	ld (iy+003h),a		;5924   ; color
	inc hl			;5927
	ld a,(hl)			;5928
	ld (iy+007h),a		;5929   ; color de las patas
	ld hl,00000h		;592c   ; dibujo 0
	push ix		;592f
	push iy		;5931
	call nave_patrones		;5933   ; nave_patrones: H, cuerpo, y L, patas
	pop iy		;5936
	pop ix		;5938
	inc (ix+001h)		;593a   ; a volar
	ret			;593d
nave_vuela:		; Mover, limites y dibujo
	call nave_teclas		;593e   ; nave_teclas: Un paso cada dos vueltas, segun las direcciones y el motor
	call nave_limites		;5941   ; nave_limites: Hasta donde llega
	call nave_dibujo		;5944   ; nave_dibujo: El dibujo
	ret			;5947
nave_estalla:		; 32 trozos en 16 direcciones; el primer paso los prepara
	ld a,(0ee21h)		;5948   ; la nave ya ha estallado
	or a			;594b
	jp nz,trozos		;594c   ; ya estallo
	call calla		;594f   ; calla: Silencio, guardando los registros
	call trozos_prepara		;5952   ; trozos_prepara: Copia la tabla de los trozos y apunta donde estaba la nave
	ld a,016h		;5955   ; sonido 0x16
	call suena		;5957   ; suena: Toca el sonido A guardando los registros
trozos:		; Un paso de los 32
	push bc			;595a
	push iy		;595b
	push ix		;595d
	ld ix,0ed81h		;595f   ; los 32 trozos de la nave
	ld iy,0e49fh		;5963   ; sprite 0: y de la nave
	ld b,020h		;5967
trozo:		; Segun su estado
	ld a,(ix+000h)		;5969   ; trozo: 0 espera, 1 vuela, 2 a borrar, 3 borrado
	cp 001h		;596c
	jp z,trozo_vuela		;596e   ; trozo_vuela: Un paso cada dos cuadros
	cp 002h		;5971
	jp z,trozo_borra		;5973   ; trozo_borra: Fuera de la pantalla, y uno mas acabado
	cp 003h		;5976
	jp z,trozo_sigue		;5978   ; trozo_sigue: El siguiente
	dec (ix+002h)		;597b   ; aun espera
	jp nz,trozo_sigue		;597e   ; trozo_sigue: El siguiente
	ld hl,05df4h		;5981   ; sale: la direccion por dos
	ld a,(ix+001h)		;5984   ; direccion (0 a 15)
	sla a		;5987
	ld e,a			;5989
	ld d,000h		;598a
	add hl,de			;598c
	ld a,(0ee23h)		;598d   ; y del estallido
	add a,(hl)			;5990   ; desde donde cayo la nave
	ld (iy+000h),a		;5991   ; y
	inc hl			;5994
	ld a,(0ee24h)		;5995   ; x del estallido
	add a,(hl)			;5998
	ld (iy+001h),a		;5999   ; x
	ld (iy+002h),028h		;599c   ; patron
	ld hl,05e14h		;59a0   ; el color de la ronda
	ld a,(0e213h)		;59a3   ; ronda (0 a 7)
	ld e,a			;59a6
	ld d,000h		;59a7
	add hl,de			;59a9
	ld a,(hl)			;59aa   ; lo que dice la tabla
	ld (iy+003h),a		;59ab   ; color
	ld (ix+000h),001h		;59ae   ; trozo: 0 espera, 1 vuela, 2 a borrar, 3 borrado
	jp trozo_sigue		;59b2   ; trozo_sigue: El siguiente
trozo_vuela:		; Un paso cada dos cuadros
	dec (ix+003h)		;59b5   ; cuadros del paso
	jp nz,trozo_sigue		;59b8   ; trozo_sigue: El siguiente
	ld (ix+003h),002h		;59bb   ; cuadros del paso
	ld hl,05df4h		;59bf   ; trozos_paso
	ld a,(ix+001h)		;59c2   ; direccion (0 a 15)
	sla a		;59c5
	ld e,a			;59c7
	ld d,000h		;59c8
	add hl,de			;59ca
	ld a,(iy+000h)		;59cb   ; y
	add a,(hl)			;59ce
	ld (iy+000h),a		;59cf   ; y
	cp 00fh		;59d2   ; por arriba
	jp c,trozo_fuera		;59d4   ; A borrar
	cp 0b0h		;59d7   ; por abajo
	jp nc,trozo_fuera		;59d9   ; A borrar
	inc hl			;59dc
	ld a,(iy+001h)		;59dd   ; x
	add a,(hl)			;59e0
	ld (iy+001h),a		;59e1   ; x
	cp 0f1h		;59e4   ; por la derecha
	jp nc,trozo_fuera		;59e6   ; A borrar
	dec (ix+004h)		;59e9   ; 30 pasos como mucho
	jp nz,trozo_sigue		;59ec   ; El siguiente
trozo_fuera:		; A borrar
	ld (ix+000h),002h		;59ef   ; trozo: 0 espera, 1 vuela, 2 a borrar, 3 borrado
	jp trozo_sigue		;59f3
trozo_borra:		; Fuera de la pantalla, y uno mas acabado
	ld (iy+000h),0c0h		;59f6   ; y
	ld a,(0ee22h)		;59fa   ; trozos apagados
	inc a			;59fd
	ld (0ee22h),a		;59fe   ; trozos apagados
	ld (ix+000h),003h		;5a01   ; trozo: 0 espera, 1 vuela, 2 a borrar, 3 borrado
trozo_sigue:		; El siguiente
	ld de,00005h		;5a05
	add ix,de		;5a08
	ld de,00004h		;5a0a
	add iy,de		;5a0d
	dec b			;5a0f
	jp nz,trozo		;5a10   ; trozo: Segun su estado
	ld a,(0ee22h)		;5a13   ; trozos apagados
	cp 020h		;5a16   ; los 32
	jp nz,trozos_fin		;5a18   ; Devuelve los registros
	ld a,000h		;5a1b   ; nave a colocar
	ld (0ee21h),a		;5a1d   ; la nave ya ha estallado
	ld (0e841h),a		;5a20   ; nave: 0 colocar, 1 volando, 2 estallando
	ld (0ee22h),a		;5a23   ; trozos apagados
	ld a,004h		;5a26   ; modo 4: fin de ronda
	ld (0e2f0h),a		;5a28   ; modo: 0 portada y entrada, 1 ronda, 2 tienda, 3 ronda 8, 4 fin de ronda
	ld a,001h		;5a2b
	ld (0e2efh),a		;5a2d   ; se ha perdido una nave
trozos_fin:		; Devuelve los registros
	pop ix		;5a30
	pop iy		;5a32
	pop bc			;5a34
	ret			;5a35
trozos_prepara:		; Copia la tabla de los trozos y apunta donde estaba la nave
	ld hl,05d54h		;5a36   ; Los 32 trozos
	ld de,0ed81h		;5a39   ; los 32 trozos de la nave
	ld bc,000a0h		;5a3c
	ldir		;5a3f   ; 32 de 5 bytes
	ld a,001h		;5a41
	ld (0ee21h),a		;5a43   ; la nave ya ha estallado
	ld a,(0e49fh)		;5a46   ; sprite 0: y de la nave
	ld (0ee23h),a		;5a49   ; y del estallido
	ld a,(0e4a0h)		;5a4c   ; x de la nave
	ld (0ee24h),a		;5a4f   ; x del estallido
	ret			;5a52
nave_teclas:		; Un paso cada dos vueltas, segun las direcciones y el motor
	inc (ix+009h)		;5a53   ; cuadros del paso
	ld a,(ix+009h)		;5a56   ; cuadros del paso
	cp 002h		;5a59   ; una de cada dos
	ret nz			;5a5b
	ld (ix+009h),000h		;5a5c   ; cuadros del paso
	ld (ix+00ch),000h		;5a60   ; vuelve al centro
	ld a,(0e51fh)		;5a64   ; teclas: 0-3 direcciones, 4 disparo y 5 bomba recien pulsados
	and 004h		;5a67   ; izquierda
	ld c,a			;5a69
	ld a,(ix+00eh)		;5a6a   ; teclas del paso anterior
	and 004h		;5a6d
	cp c			;5a6f
	jr nz,nave_cambia		;5a70   ; ha cambiado
	or a			;5a72
	jr nz,nave_medio_gas		;5a73   ; Sigue pulsada
	ld a,(0e51fh)		;5a75   ; teclas: 0-3 direcciones, 4 disparo y 5 bomba recien pulsados
	and 008h		;5a78   ; derecha
	ld c,a			;5a7a
	ld a,(ix+00eh)		;5a7b   ; teclas del paso anterior
	and 008h		;5a7e
	cp c			;5a80
	jr nz,nave_cambia		;5a81   ; ha cambiado
	or a			;5a83
	jr nz,nave_medio_gas		;5a84   ; sigue pulsada
nave_cambia:		; Al soltar o cambiar de lado, se acaba la marcha rapida del decorado
	ld (ix+00bh),000h		;5a86   ; el decorado corre a medio gas
	jr nave_al_centro		;5a8a
nave_medio_gas:		; Sigue pulsada: ha llegado al borde del centro?
	ld a,(ix+00bh)		;5a8c   ; el decorado corre a medio gas
	or a			;5a8f
	jr z,nave_paso		;5a90   ; La tabla del motor
nave_al_centro:		; Mientras no llega al borde, la nave se va de uno en uno al lado contrario
	ld a,(0e521h)		;5a92   ; hacia donde mira la nave: 1, a la derecha
	ld c,001h		;5a95
	or a			;5a97
	jr z,nave_centro_pon		;5a98   ; mirando a la izquierda, hacia la derecha
	ld c,0ffh		;5a9a   ; mirando a la derecha, hacia la izquierda
nave_centro_pon:		; Uno por paso
	ld a,001h		;5a9c
	ld (ix+00ch),a		;5a9e   ; vuelve al centro
	ld (ix+00dh),c		;5aa1   ; paso hacia el centro
nave_paso:		; La tabla del motor: 16 combinaciones de direcciones, (dy, dx)
	ld e,(ix+002h)		;5aa4   ; motor
	sla e		;5aa7
	ld d,000h		;5aa9
	ld hl,05c32h		;5aab   ; Una tabla por motor
	add hl,de			;5aae
	ld c,(hl)			;5aaf
	inc hl			;5ab0
	ld b,(hl)			;5ab1
	ld l,c			;5ab2
	ld h,b			;5ab3
	ld a,(0e51fh)		;5ab4   ; teclas: 0-3 direcciones, 4 disparo y 5 bomba recien pulsados
	and 00fh		;5ab7   ; las cuatro direcciones
	add a,a			;5ab9
	ld e,a			;5aba
	ld d,000h		;5abb
	add hl,de			;5abd
	ld a,(iy+000h)		;5abe   ; y
	add a,(hl)			;5ac1
	ld (iy+000h),a		;5ac2   ; el cuerpo
	ld a,(iy+004h)		;5ac5   ; y de las patas
	add a,(hl)			;5ac8
	ld (iy+004h),a		;5ac9   ; las patas
	inc hl			;5acc
	ld a,(0e527h)		;5acd   ; 1: esta el jefe
	or a			;5ad0
	jr nz,nave_x		;5ad1   ; con el jefe no hay decorado que corra
	ld a,(ix+00ch)		;5ad3   ; vuelve al centro
	or a			;5ad6
	jr nz,nave_x_centro		;5ad7   ; volviendo al centro, el paso de lado es otro
nave_x:		; De lado
	ld a,(iy+001h)		;5ad9   ; x
	add a,(hl)			;5adc
	ld (iy+001h),a		;5add   ; x
	ld a,(iy+005h)		;5ae0   ; x de las patas
	add a,(hl)			;5ae3
	ld (iy+005h),a		;5ae4   ; x de las patas
	jr nave_teclas_fin		;5ae7
nave_x_centro:		; Hacia el centro
	ld a,(ix+00dh)		;5ae9   ; paso hacia el centro
	add a,(iy+001h)		;5aec   ; x
	ld (iy+001h),a		;5aef   ; x
	ld a,(ix+00dh)		;5af2   ; paso hacia el centro
	add a,(iy+005h)		;5af5   ; x de las patas
	ld (iy+005h),a		;5af8   ; x de las patas
nave_teclas_fin:		; Las teclas de este paso
	ld a,(0e51fh)		;5afb   ; teclas: 0-3 direcciones, 4 disparo y 5 bomba recien pulsados
	ld (ix+00eh),a		;5afe   ; teclas del paso anterior
	ret			;5b01
nave_limites:		; Hasta donde llega
	ld a,(0e527h)		;5b02   ; 1: esta el jefe
	or a			;5b05
	jp z,nave_limite_ronda		;5b06   ; en la ronda, la nave solo se mueve por el centro
	ld a,(iy+001h)		;5b09   ; x
	cp 0e1h		;5b0c   ; con el jefe, de 0x10 a 0xE0
	jp c,nave_limite_izq		;5b0e   ; Lado izquierdo del jefe
	ld (iy+001h),0e0h		;5b11   ; x
	ld (iy+005h),0e0h		;5b15   ; x de las patas
nave_limite_izq:		; Lado izquierdo del jefe
	cp 010h		;5b19
	jp nc,nave_alto		;5b1b   ; nave_alto: Y de arriba abajo
	ld (iy+001h),010h		;5b1e   ; x
	ld (iy+005h),010h		;5b22   ; x de las patas
	jr nave_alto		;5b26
nave_limite_ronda:		; En la ronda, x de 0x48 a 0xA8
	ld a,(iy+001h)		;5b28   ; x
	cp 0a8h		;5b2b
	jp c,nave_tope_izq		;5b2d   ; Llego al borde izquierdo del centro
	ld a,(iy+000h)		;5b30   ; y
	cp 09fh		;5b33   ; posada en el suelo
	jp nz,nave_tope_der		;5b35   ; Llego al borde derecho del centro
	ld a,(0e521h)		;5b38   ; hacia donde mira la nave: 1, a la derecha
	or a			;5b3b
	jp nz,nave_tope_der		;5b3c   ; Llego al borde derecho del centro
	ld a,001h		;5b3f   ; posada y andando hacia el otro lado: el decorado espera
	ld (0f03eh),a		;5b41   ; la nave anda por el suelo: el decorado espera
nave_tope_der:		; Llego al borde derecho del centro
	ld a,(0e521h)		;5b44   ; hacia donde mira la nave: 1, a la derecha
	or a			;5b47
	jr z,nave_x_max		;5b48   ; x = 0xA8
	ld (ix+00bh),001h		;5b4a   ; mirando a la derecha: el decorado, al ritmo del motor
nave_x_max:		; x = 0xA8
	ld (iy+001h),0a8h		;5b4e   ; x
	ld (iy+005h),0a8h		;5b52   ; x de las patas
nave_tope_izq:		; Llego al borde izquierdo del centro
	ld a,(iy+001h)		;5b56   ; x
	cp 049h		;5b59
	jr nc,nave_alto		;5b5b   ; Y de arriba abajo
	ld a,(iy+000h)		;5b5d   ; y
	cp 09fh		;5b60   ; posada en el suelo
	jp nz,nave_tope_izq_2		;5b62   ; Mirando a la izquierda
	ld a,(0e521h)		;5b65   ; hacia donde mira la nave: 1, a la derecha
	or a			;5b68
	jp z,nave_tope_izq_2		;5b69   ; Mirando a la izquierda
	ld a,001h		;5b6c
	ld (0f03eh),a		;5b6e   ; la nave anda por el suelo: el decorado espera
nave_tope_izq_2:		; Mirando a la izquierda: el decorado, al ritmo del motor
	ld a,(0e521h)		;5b71   ; hacia donde mira la nave: 1, a la derecha
	or a			;5b74
	jr nz,nave_x_min		;5b75   ; x = 0x48
	ld (ix+00bh),001h		;5b77   ; el decorado corre a medio gas
nave_x_min:		; x = 0x48
	ld (iy+001h),048h		;5b7b   ; x
	ld (iy+005h),048h		;5b7f   ; x de las patas
nave_alto:		; Y de arriba abajo
	ld a,(ix+00bh)		;5b83   ; el decorado corre a medio gas
	ld (0ebdbh),a		;5b86   ; la nave esta parada en el centro
	ld a,(iy+000h)		;5b89   ; y
	cp 0a0h		;5b8c   ; el suelo: 0x9F
	jp c,nave_techo		;5b8e   ; 0x0F
	ld (iy+000h),09fh		;5b91   ; y
	ld (iy+004h),0afh		;5b95   ; y de las patas
nave_techo:		; 0x0F
	cp 00fh		;5b99
	ret nc			;5b9b
	ld (iy+000h),00fh		;5b9c   ; y
	ld (iy+004h),01fh		;5ba0   ; y de las patas
	ret			;5ba4
nave_dibujo:		; El dibujo: volando, de pie o andando, hacia cada lado; cambia cada 5 vueltas
	ld a,(0e527h)		;5ba5   ; 1: esta el jefe
	or a			;5ba8
	jp nz,nave_volando		;5ba9   ; con el jefe no se posa
	ld a,(iy+000h)		;5bac   ; y
	cp 09fh		;5baf   ; en el suelo
	jp nz,nave_volando		;5bb1   ; Volando
	ld a,(0e51fh)		;5bb4   ; teclas: 0-3 direcciones, 4 disparo y 5 bomba recien pulsados
	and 00fh		;5bb7
	jp z,nave_posada		;5bb9   ; quieta
	cp 002h		;5bbc   ; abajo
	jp z,nave_posada		;5bbe   ; De pie
	cp 003h		;5bc1   ; arriba y abajo a la vez
	jp z,nave_posada		;5bc3   ; De pie
	ld hl,05d04h		;5bc6   ; andando
	jp nave_lado		;5bc9
nave_posada:		; De pie
	ld a,001h		;5bcc
	ld (0f03fh),a		;5bce   ; el decorado la arrastra
	ld hl,05cdch		;5bd1   ; Parejas
	jp nave_lado		;5bd4
nave_volando:		; Volando
	ld hl,05d2ch		;5bd7
nave_lado:		; 20 bytes despues, los que miran a la izquierda
	ld a,(0e521h)		;5bda   ; hacia donde mira la nave: 1, a la derecha
	or a			;5bdd
	jp nz,nave_dibujo_cuadros		;5bde   ; Cada cinco vueltas
	ld de,00014h		;5be1
	add hl,de			;5be4
nave_dibujo_cuadros:		; Cada cinco vueltas
	inc (ix+008h)		;5be5   ; cuadros del dibujo
	ld a,(ix+008h)		;5be8   ; cuadros del dibujo
	cp 005h		;5beb
	ret nz			;5bed
	ld (ix+008h),000h		;5bee   ; cuadros del dibujo
	ld a,(ix+002h)		;5bf2   ; motor
	sla a		;5bf5   ; el motor por cuatro
	sla a		;5bf7
	ld e,a			;5bf9
	ld d,000h		;5bfa
	add hl,de			;5bfc
	ld a,(ix+007h)		;5bfd   ; la pareja de dibujos
	sla a		;5c00
	ld e,a			;5c02
	ld d,000h		;5c03
	add hl,de			;5c05
	ld a,(hl)			;5c06   ; el cuerpo
	ld d,a			;5c07
	inc hl			;5c08
	ld a,(hl)			;5c09   ; las patas
	ld e,a			;5c0a
	ld l,e			;5c0b
	ld h,d			;5c0c
	ld a,(ix+007h)		;5c0d   ; dibujo de la pareja
	inc a			;5c10   ; el otro de la pareja
	and 001h		;5c11
	ld (ix+007h),a		;5c13   ; dibujo de la pareja
	push ix		;5c16
	push iy		;5c18
	call nave_patrones		;5c1a   ; nave_patrones: H, cuerpo, y L, patas
	pop iy		;5c1d
	pop ix		;5c1f
	ret			;5c21

; ----------------------------------------------------------------------
; DATOS colores_nave: Color del cuerpo y de las patas en cada ronda
;   0x5c22..0x5c32  (16 bytes)
DATA_colores_nave:
	defb 004h,00ch	; 5c22
	defb 004h,00ch	; 5c24
	defb 004h,00ch	; 5c26
	defb 002h,00ch	; 5c28
	defb 002h,00ch	; 5c2a
	defb 002h,00ch	; 5c2c
	defb 002h,00ch	; 5c2e
	defb 002h,00ch	; 5c30

; ----------------------------------------------------------------------
; DATOS velocidades_dir: Una tabla por motor
;   0x5c32..0x5c3c  (10 bytes)
DATA_velocidades_dir:
	defw 05c3ch,05c5ch,05c7ch,05c9ch,05cbch	; 5c32

; ----------------------------------------------------------------------
; DATOS velocidades: Cinco motores por 16 combinaciones de direcciones, (dy,
;   dx): 5, 7, 11, 13 y 15 puntos por paso
;   0x5c3c..0x5cdc  (160 bytes)
DATA_velocidades:
	defb 000h,000h,0fbh,000h,005h,000h,000h,000h,000h,0fbh,0fbh,0fbh,005h,0fbh,000h,000h,000h,005h,0fbh,005h,005h,005h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5c3c  ................................
	defb 000h,000h,0f9h,000h,007h,000h,000h,000h,000h,0f9h,0f9h,0f9h,007h,0f9h,000h,000h,000h,007h,0f9h,007h,007h,007h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5c5c  ................................
	defb 000h,000h,0f5h,000h,00bh,000h,000h,000h,000h,0f5h,0f5h,0f5h,00bh,0f5h,000h,000h,000h,00bh,0f5h,00bh,00bh,00bh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5c7c  ................................
	defb 000h,000h,0f3h,000h,00dh,000h,000h,000h,000h,0f3h,0f3h,0f3h,00dh,0f3h,000h,000h,000h,00dh,0f3h,00dh,00dh,00dh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5c9c  ................................
	defb 000h,000h,0f1h,000h,00fh,000h,000h,000h,000h,0f1h,0f1h,0f1h,00fh,0f1h,000h,000h,000h,00fh,0f1h,00fh,00fh,00fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 5cbc  ................................

; ----------------------------------------------------------------------
; DATOS dibujos_nave: Parejas (cuerpo, patas) de dos en dos por motor: posada,
;   andando y volando, cada una a la derecha y a la izquierda
;   0x5cdc..0x5d54  (120 bytes)
DATA_dibujos_nave:
	defb 000h,001h,000h,001h,002h,001h,002h,001h,004h,001h,004h,001h,005h,001h,005h,001h,006h,001h,006h,001h	; 5cdc  ....................
	defb 007h,004h,007h,004h,009h,004h,009h,004h,00bh,004h,00bh,004h,00ch,004h,00ch,004h,00dh,004h,00dh,004h	; 5cf0  ....................
	defb 000h,001h,000h,002h,002h,001h,002h,002h,004h,001h,004h,002h,005h,001h,005h,002h,006h,001h,006h,002h	; 5d04  ....................
	defb 007h,004h,007h,005h,009h,004h,009h,005h,00bh,004h,00bh,005h,00ch,004h,00ch,005h,00dh,004h,00dh,005h	; 5d18  ....................
	defb 000h,000h,001h,000h,002h,000h,003h,000h,004h,000h,004h,000h,005h,000h,005h,000h,006h,000h,006h,000h	; 5d2c  ....................
	defb 007h,003h,008h,003h,009h,003h,00ah,003h,00bh,003h,00bh,003h,00ch,003h,00ch,003h,00dh,003h,00dh,003h	; 5d40  ....................

; ----------------------------------------------------------------------
; DATOS trozos_inicio: Los 32 trozos: estado, direccion, cuadros que espera
;   (1, 10, 20 o 30), cuadros del paso y pasos
;   0x5d54..0x5df4  (160 bytes)
DATA_trozos_inicio:
	defb 000h,000h,001h,002h,01eh	; 5d54
	defb 000h,001h,001h,002h,01eh	; 5d59
	defb 000h,002h,001h,002h,01eh	; 5d5e
	defb 000h,003h,001h,002h,01eh	; 5d63
	defb 000h,004h,001h,002h,01eh	; 5d68
	defb 000h,005h,001h,002h,01eh	; 5d6d
	defb 000h,006h,001h,002h,01eh	; 5d72
	defb 000h,007h,001h,002h,01eh	; 5d77
	defb 000h,008h,00ah,002h,01eh	; 5d7c
	defb 000h,009h,00ah,002h,01eh	; 5d81
	defb 000h,00ah,00ah,002h,01eh	; 5d86
	defb 000h,00bh,00ah,002h,01eh	; 5d8b
	defb 000h,00ch,00ah,002h,01eh	; 5d90
	defb 000h,00dh,00ah,002h,01eh	; 5d95
	defb 000h,00eh,00ah,002h,01eh	; 5d9a
	defb 000h,00fh,00ah,002h,01eh	; 5d9f
	defb 000h,000h,014h,002h,01eh	; 5da4
	defb 000h,001h,014h,002h,01eh	; 5da9
	defb 000h,002h,014h,002h,01eh	; 5dae
	defb 000h,003h,014h,002h,01eh	; 5db3
	defb 000h,004h,014h,002h,01eh	; 5db8
	defb 000h,005h,014h,002h,01eh	; 5dbd
	defb 000h,006h,014h,002h,01eh	; 5dc2
	defb 000h,007h,014h,002h,01eh	; 5dc7
	defb 000h,008h,01eh,002h,01eh	; 5dcc
	defb 000h,009h,01eh,002h,01eh	; 5dd1
	defb 000h,00ah,01eh,002h,01eh	; 5dd6
	defb 000h,00bh,01eh,002h,01eh	; 5ddb
	defb 000h,00ch,01eh,002h,01eh	; 5de0
	defb 000h,00dh,01eh,002h,01eh	; 5de5
	defb 000h,00eh,01eh,002h,01eh	; 5dea
	defb 000h,00fh,01eh,002h,01eh	; 5def

; ----------------------------------------------------------------------
; DATOS trozos_paso: (dy, dx) de las 16 direcciones
;   0x5df4..0x5e14  (32 bytes)
DATA_trozos_paso:
	defb 0feh,001h	; 5df4
	defb 0ffh,002h	; 5df6
	defb 001h,002h	; 5df8
	defb 002h,001h	; 5dfa
	defb 002h,0ffh	; 5dfc
	defb 001h,0feh	; 5dfe
	defb 0ffh,0feh	; 5e00
	defb 0feh,0ffh	; 5e02
	defb 0feh,000h	; 5e04
	defb 0feh,002h	; 5e06
	defb 000h,002h	; 5e08
	defb 002h,002h	; 5e0a
	defb 002h,000h	; 5e0c
	defb 002h,0feh	; 5e0e
	defb 000h,0feh	; 5e10
	defb 0feh,0feh	; 5e12

; ----------------------------------------------------------------------
; DATOS trozos_color: El color en cada ronda
;   0x5e14..0x5e1c  (8 bytes)
DATA_trozos_color:
	defb 004h,004h,004h,002h,002h,004h,002h,002h	; 5e14  ........

; ======================================================================
; CODIGO 0x5e1c..0x5e48  (44 bytes)
; ======================================================================


nave_patrones:		; H, cuerpo, y L, patas: 32 bytes de cada uno a la VRAM
	push hl			;5e1c
	ld l,h			;5e1d
	ld h,000h		;5e1e
	add hl,hl			;5e20
	add hl,hl			;5e21
	add hl,hl			;5e22
	add hl,hl			;5e23
	add hl,hl			;5e24
	ld de,05e48h		;5e25   ; Catorce cuerpos de la nave
	add hl,de			;5e28
	ld de,03820h		;5e29   ; dibujo 4 de la tabla de sprites
	ld bc,00020h		;5e2c
	call 0005ch		;5e2f   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	pop hl			;5e32
	ld h,000h		;5e33
	add hl,hl			;5e35
	add hl,hl			;5e36
	add hl,hl			;5e37
	add hl,hl			;5e38
	add hl,hl			;5e39
	ld de,06008h		;5e3a   ; Seis dibujos de la parte de abajo
	add hl,de			;5e3d
	ld de,03840h		;5e3e   ; dibujo 8
	ld bc,00020h		;5e41
	call 0005ch		;5e44   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ret			;5e47

; ----------------------------------------------------------------------
; DATOS cuerpos: Catorce cuerpos de la nave: alas pequenias, grandes y los
;   tres motores, a la derecha y a la izquierda
;   0x5e48..0x6008  (448 bytes)
DATA_cuerpos:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,003h,00fh,013h,039h,039h,03fh,03fh,03fh	; 5e48  ...........99???
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0c0h,060h,0b8h,0ech,0feh,0ffh,001h,0ffh	; 5e58  .........`......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,003h,00fh,01dh,03fh,039h,039h,033h,03fh	; 5e68  ...........?993?
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0c0h,060h,0b8h,0ech,0feh,0ffh,001h,0ffh	; 5e78  .........`......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,003h,007h,001h,030h,030h,03fh,03fh,03fh	; 5e88  ...........00???
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0c0h,060h,0b8h,0ech,0feh,0ffh,001h,0ffh	; 5e98  .........`......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,003h,007h,00dh,03fh,030h,030h,021h,027h	; 5ea8  ...........?00!'
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0c0h,060h,0b8h,0ech,0feh,0ffh,081h,0ffh	; 5eb8  .........`......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,003h,00fh,01dh,01dh,035h,026h,037h,01fh	; 5ec8  ............5&7.
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0c0h,060h,0b8h,0ech,0feh,0ffh,001h,0ffh	; 5ed8  .........`......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,003h,00fh,01dh,03dh,06dh,06eh,06fh,03fh	; 5ee8  ...........=mno?
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0c0h,060h,0b8h,0ech,0feh,0ffh,001h,0ffh	; 5ef8  .........`......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,003h,00fh,01dh,0ddh,0f5h,0e6h,0f7h,0dfh	; 5f08  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0c0h,060h,0b8h,0ech,0feh,0ffh,001h,0ffh	; 5f18  .........`......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,003h,006h,01dh,037h,07fh,0ffh,080h,0ffh	; 5f28  ...........7....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0c0h,0f0h,0c8h,09ch,09ch,0fch,0fch,0fch	; 5f38  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,003h,006h,01dh,037h,07fh,0ffh,080h,0ffh	; 5f48  ...........7....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0c0h,0f0h,0b8h,0fch,09ch,09ch,0cch,0fch	; 5f58  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,003h,006h,01dh,037h,07fh,0ffh,080h,0ffh	; 5f68  ...........7....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0c0h,0e0h,080h,00ch,00ch,0fch,0fch,0fch	; 5f78  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,003h,006h,01dh,037h,07fh,0ffh,081h,0ffh	; 5f88  ...........7....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0c0h,0e0h,0b0h,0fch,00ch,00ch,084h,0e4h	; 5f98  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,003h,006h,01dh,037h,07fh,0ffh,080h,0ffh	; 5fa8  ...........7....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0c0h,0f0h,0b8h,0b8h,0ach,064h,0ech,0f8h	; 5fb8  .............d..
	defb 000h,000h,000h,000h,000h,000h,000h,000h,003h,006h,01dh,037h,07fh,0ffh,080h,0ffh	; 5fc8  ...........7....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0c0h,0f0h,0b8h,0bch,0b6h,076h,0f6h,0fch	; 5fd8  .............v..
	defb 000h,000h,000h,000h,000h,000h,000h,000h,003h,006h,01dh,037h,07fh,0ffh,080h,0ffh	; 5fe8  ...........7....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0c0h,0f0h,0b8h,0bbh,0afh,067h,0efh,0fbh	; 5ff8  .............g..

; ----------------------------------------------------------------------
; DATOS patas: Seis dibujos de la parte de abajo: volando, de pie y andando
;   0x6008..0x60c8  (192 bytes)
DATA_patas:
	defb 01fh,00fh,003h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6008  ................
	defb 0feh,0fch,0f0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6018  ................
	defb 01fh,00fh,003h,001h,001h,003h,003h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6028  ................
	defb 0feh,0fch,0f0h,0c0h,0c0h,0e0h,0f0h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6038  ................
	defb 01fh,00fh,003h,007h,01eh,01eh,00fh,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6048  ................
	defb 0feh,0fch,0f0h,03ah,01eh,03ch,038h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6058  ...:.<8.........
	defb 07fh,03fh,00fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6068  .?..............
	defb 0f8h,0f0h,0c0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6078  ................
	defb 07fh,03fh,00fh,003h,003h,007h,00fh,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6088  .?..............
	defb 0f8h,0f0h,0c0h,080h,080h,0c0h,0c0h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 6098  ................
	defb 07fh,03fh,00fh,05ch,078h,03ch,01ch,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 60a8  .?.\x<..........
	defb 0f8h,0f0h,0c0h,0e0h,078h,078h,0f0h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 60b8  ....xx..........

; ======================================================================
; CODIGO 0x60c8..0x6105  (61 bytes)
; ======================================================================


efecto_pendiente:		; Toca el efecto que dejo la interrupcion
	ld a,(0f042h)		;60c8   ; efecto pendiente
	or a			;60cb
	ret z			;60cc
	call suena		;60cd   ; suena: Toca el sonido A guardando los registros
	xor a			;60d0
	ld (0f042h),a		;60d1   ; efecto pendiente
	ret			;60d4
dibujo_disparo:		; El dibujo del disparo, al hueco 0x0C
	ld a,(0f040h)		;60d5   ; dibujo del disparo
	ld l,a			;60d8
	ld h,000h		;60d9
	ld de,06105h		;60db   ; Los siete dibujos de disparos y bombas
	add hl,de			;60de
	ld e,(hl)			;60df
	inc hl			;60e0
	ld d,(hl)			;60e1   ; DE = la entrada de la tabla
	ex de,hl			;60e2
	ld de,03860h		;60e3
	ld bc,00020h		;60e6
	call 0005ch		;60e9   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ret			;60ec
dibujo_bomba:		; El dibujo de la bomba, al hueco 0x10
	ld a,(0f041h)		;60ed   ; dibujo de la bomba
	ld l,a			;60f0
	ld h,000h		;60f1
	ld de,06105h		;60f3   ; Los siete dibujos de disparos y bombas
	add hl,de			;60f6
	ld e,(hl)			;60f7
	inc hl			;60f8
	ld d,(hl)			;60f9   ; DE = la entrada de la tabla
	ex de,hl			;60fa
	ld de,03880h		;60fb
	ld bc,00020h		;60fe
	call 0005ch		;6101   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ret			;6104

; ----------------------------------------------------------------------
; DATOS dibujos_dir: Los siete dibujos de disparos y bombas
;   0x6105..0x6113  (14 bytes)
DATA_dibujos_dir:
	defw 06113h,06133h,06153h,06173h,06193h,061b3h,061d3h	; 6105

; ----------------------------------------------------------------------
; DATOS dibujos_disparo: Los siete, de 32 bytes: disparo doble, laser, ancho,
;   siete tiros, bomba, bomba de fuego y pesa de 16 t
;   0x6113..0x61f3  (224 bytes)
DATA_dibujos_disparo:
	defb 000h,000h,000h,000h,003h,007h,003h,000h,000h,003h,007h,003h,000h,000h,000h,000h	; 6113  ................
	defb 000h,000h,000h,000h,0c0h,060h,0c0h,000h,000h,0c0h,060h,0c0h,000h,000h,000h,000h	; 6123  .....`....`.....
	defb 000h,000h,000h,000h,000h,03ch,03ch,03ch,03ch,03ch,03ch,000h,000h,000h,000h,000h	; 6133  .....<<<<<<.....
	defb 000h,000h,000h,000h,000h,03ch,03ch,03ch,03ch,03ch,03ch,000h,000h,000h,000h,000h	; 6143  .....<<<<<<.....
	defb 000h,001h,000h,001h,000h,001h,000h,001h,000h,001h,000h,001h,000h,001h,000h,001h	; 6153  ................
	defb 080h,040h,080h,040h,080h,040h,080h,040h,080h,040h,080h,040h,080h,040h,080h,040h	; 6163  .@.@.@.@.@.@.@.@
	defb 000h,000h,000h,000h,000h,001h,003h,006h,007h,003h,001h,000h,000h,000h,000h,000h	; 6173  ................
	defb 000h,000h,000h,000h,000h,080h,0c0h,0e0h,0e0h,0c0h,080h,000h,000h,000h,000h,000h	; 6183  ................
	defb 000h,000h,000h,000h,000h,003h,006h,00dh,00dh,006h,003h,000h,000h,000h,000h,000h	; 6193  ................
	defb 000h,000h,000h,000h,000h,0c0h,060h,0b0h,0b0h,060h,0c0h,000h,000h,000h,000h,000h	; 61a3  ......`..`......
	defb 000h,000h,000h,000h,000h,006h,00fh,005h,005h,005h,00fh,006h,000h,000h,000h,000h	; 61b3  ................
	defb 000h,000h,000h,000h,000h,060h,0f0h,0a0h,0a0h,0a0h,0f0h,060h,000h,000h,000h,000h	; 61c3  .....`.....`....
	defb 000h,000h,000h,000h,003h,007h,006h,01fh,01fh,034h,035h,074h,075h,0f4h,0ffh,0ffh	; 61d3  .........45tu...
	defb 000h,000h,000h,000h,0c0h,0e0h,060h,0f8h,0f8h,07ch,0ech,046h,06eh,067h,0ffh,0ffh	; 61e3  ......`..|.Fng..

; ======================================================================
; CODIGO 0x61f3..0x6246  (83 bytes)
; ======================================================================


cascadas:		; Ronda 7: ocho letras cambian de dibujo cada siete vueltas
	ld a,(0e213h)		;61f3   ; ronda (0 a 7)
	cp 006h		;61f6
	ret nz			;61f8   ; solo en la ronda 7
	ld a,(0e214h)		;61f9   ; 1: la vuelta final de jefes
	or a			;61fc
	ret nz			;61fd   ; ni en la vuelta de jefes
	ld a,(0e527h)		;61fe   ; 1: esta el jefe
	or a			;6201
	ret nz			;6202   ; ni con el jefe
	ld hl,0f04eh		;6203   ; cascadas: cuadros
	inc (hl)			;6206
	ld a,(hl)			;6207
	cp 007h		;6208   ; siete vueltas
	ret nz			;620a
	ld (hl),000h		;620b
	inc hl			;620d
	inc (hl)			;620e   ; la variable de al lado, una mas
	ld a,(hl)			;620f
	ld hl,06256h		;6210   ; un juego
	and 001h		;6213
	jr z,cascadas_pinta		;6215   ; Ocho letras
	ld hl,06296h		;6217   ; el otro
cascadas_pinta:		; Ocho letras
	xor a			;621a
	ld (0e53eh),a		;621b   ; contador del bucle
cascadas_letra:		; Una
	push hl			;621e
	ld a,(0e53eh)		;621f   ; contador del bucle
	ld l,a			;6222
	ld h,000h		;6223
	add hl,hl			;6225
	ld de,06246h		;6226   ; Donde esta cada letra en la VRAM
	add hl,de			;6229
	ld e,(hl)			;622a
	inc hl			;622b
	ld d,(hl)			;622c   ; DE = la entrada de la tabla
	pop hl			;622d
	push hl			;622e
	ld bc,00008h		;622f
	call 0005ch		;6232   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	pop hl			;6235
	ld de,00008h		;6236
	add hl,de			;6239
	ld a,(0e53eh)		;623a   ; contador del bucle
	inc a			;623d
	ld (0e53eh),a		;623e   ; contador del bucle
	cp 008h		;6241
	jr nz,cascadas_letra		;6243   ; Una
	ret			;6245

; ----------------------------------------------------------------------
; DATOS cascadas_donde: Donde esta cada letra en la VRAM
;   0x6246..0x6256  (16 bytes)
DATA_cascadas_donde:
	defw 00ad8h,00b40h,00b48h,00c30h	; 6246
	defw 012d8h,01340h,01348h,01430h	; 624e

; ----------------------------------------------------------------------
; DATOS cascadas_1: Un juego de ocho letras
;   0x6256..0x6296  (64 bytes)
DATA_cascadas_1:
	defb 084h,001h,020h,000h,040h,000h,008h,000h	; 6256  .. .@...
	defb 0ffh,0f0h,010h,080h,002h,020h,0f0h,0ffh	; 625e  ..... ..
	defb 0ffh,00fh,044h,002h,008h,020h,00fh,0ffh	; 6266  ..D.. ..
	defb 03bh,004h,080h,071h,006h,000h,000h,0e2h	; 626e  ...q....
	defb 084h,001h,020h,000h,040h,000h,008h,000h	; 6276  .. .@...
	defb 0ffh,0f0h,010h,080h,002h,020h,0f0h,0ffh	; 627e  ..... ..
	defb 0ffh,00fh,044h,002h,008h,020h,00fh,0ffh	; 6286  ..D.. ..
	defb 03bh,004h,080h,071h,006h,000h,000h,0e2h	; 628e  ...q....

; ----------------------------------------------------------------------
; DATOS cascadas_2: El otro
;   0x6296..0x62d6  (64 bytes)
DATA_cascadas_2:
	defb 064h,000h,001h,008h,000h,000h,020h,000h	; 6296  d..... .
	defb 0ffh,0f0h,010h,080h,000h,000h,0f0h,0ffh	; 629e  ........
	defb 0ffh,00fh,000h,002h,000h,020h,00fh,0ffh	; 62a6  ..... ..
	defb 006h,000h,000h,0e2h,03bh,004h,080h,071h	; 62ae  .......q
	defb 064h,000h,001h,008h,000h,000h,020h,000h	; 62b6  d..... .
	defb 0ffh,0f0h,010h,080h,000h,000h,0f0h,0ffh	; 62be  ........
	defb 0ffh,00fh,000h,002h,000h,020h,00fh,0ffh	; 62c6  ..... ..
	defb 006h,000h,000h,0e2h,03bh,004h,080h,071h	; 62ce  .......q

; ======================================================================
; CODIGO 0x62d6..0x6356  (128 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL DECORADO =====
; ----------------------------------------------------------------------
decorado:		; Hacia donde mira la nave y cuando avanza el decorado una letra
	ld a,(0e841h)		;62d6   ; nave: 0 colocar, 1 volando, 2 estallando
	cp 002h		;62d9
	ret z			;62db   ; estallando se para
	xor a			;62dc
	ld (0e57dh),a		;62dd   ; el decorado acaba de moverse
	ld a,(0e51fh)		;62e0   ; teclas: 0-3 direcciones, 4 disparo y 5 bomba recien pulsados
	and 00ch		;62e3   ; ni izquierda ni derecha
	jp z,decorado_paso		;62e5   ; Las vueltas por letra
	ld c,000h		;62e8
	ld a,(0e51fh)		;62ea   ; derecha
	and 008h		;62ed
	jp z,decorado_lado		;62ef   ; Desde ahora, hacia ese lado
	ld c,001h		;62f2
decorado_lado:		; Desde ahora, hacia ese lado
	ld a,c			;62f4
	ld (0e521h),a		;62f5   ; hacia donde mira la nave: 1, a la derecha
	ld (0e57ch),a		;62f8   ; hacia donde corre el decorado
decorado_paso:		; Las vueltas por letra: 6 mientras la nave esta en medio y de 5 a 1 con ella en el borde, segun el motor
	ld a,(0f03eh)		;62fb   ; la nave anda por el suelo: el decorado espera
	or a			;62fe
	jr nz,decorado_pinta		;62ff   ; andando por el suelo, nada
	ld l,005h		;6301   ; 5: la nave esta en medio
	ld a,(0ebdbh)		;6303   ; la nave esta parada en el centro
	or a			;6306
	jr z,decorado_cuenta		;6307   ; La cuenta
	ld a,(0e2e5h)		;6309   ; motor (0 a 4)
	ld l,a			;630c
decorado_cuenta:		; La cuenta
	xor a			;630d
	ld (0ebdbh),a		;630e   ; la nave esta parada en el centro
	ld h,000h		;6311
	ld de,06356h		;6313   ; Vueltas por letra
	add hl,de			;6316
	ld a,(hl)			;6317   ; lo que dice la tabla
	ld hl,0e574h		;6318   ; cuadros hasta el paso del decorado
	inc (hl)			;631b
	cp (hl)			;631c
	jp nc,decorado_pinta		;631d   ; todavia no
	ld a,001h		;6320   ; una letra
	ld (0e57dh),a		;6322   ; el decorado acaba de moverse
	ld (hl),000h		;6325
	inc hl			;6327
	ld a,(0e57ch)		;6328   ; hacia donde corre el decorado
	or a			;632b
	jp z,decorado_atras		;632c   ; Hacia la izquierda
	inc (hl)			;632f   ; hacia la derecha
	jp decorado_pinta		;6330
decorado_atras:		; Hacia la izquierda
	dec (hl)			;6333
decorado_pinta:		; Compone la pantalla y mira las bases
	ld a,(0e527h)		;6334   ; 1: esta el jefe
	or a			;6337
	jr nz,decorado_jefe		;6338   ; con el jefe no hay decorado
	call compone_pantalla		;633a   ; compone_pantalla: 22 filas de 32 letras del mapa, desde la columna del decorado
	call bufer_a_pantalla		;633d   ; bufer_a_pantalla: Las 22 filas del bufer, a la pantalla, en tres trozos
	call bases		;6340   ; bases: Cuales estan en pantalla y donde
	call nave_con_el_suelo		;6343   ; nave_con_el_suelo: Posada, se va con el decorado
	ret			;6346
decorado_jefe:		; Con los jefes, siempre mirando a la derecha
	ld a,(0e213h)		;6347   ; ronda (0 a 7)
	cp 007h		;634a
	ret z			;634c   ; en la ronda 8 se puede dar la vuelta
	ld a,001h		;634d
	ld (0e521h),a		;634f   ; hacia donde mira la nave: 1, a la derecha
	ld (0e57ch),a		;6352   ; hacia donde corre el decorado
	ret			;6355

; ----------------------------------------------------------------------
; DATOS decorado_cuadros: Vueltas por letra: motores 0 a 4, y con la nave en
;   medio
;   0x6356..0x635c  (6 bytes)
DATA_decorado_cuadros:
	defb 005h,004h,003h,002h,001h,006h	; 6356

; ======================================================================
; CODIGO 0x635c..0x6384  (40 bytes)
; ======================================================================


nave_con_el_suelo:		; Posada, se va con el decorado
	ld a,(0f03eh)		;635c   ; la nave anda por el suelo: el decorado espera
	or a			;635f
	ret nz			;6360
	ld a,(0f03fh)		;6361   ; la nave esta posada
	or a			;6364
	ret z			;6365
	ld a,(0e57dh)		;6366   ; el decorado acaba de moverse
	or a			;6369
	ret z			;636a
	xor a			;636b
	ld (0f03fh),a		;636c   ; la nave esta posada
	ld a,(0e521h)		;636f   ; hacia donde mira la nave: 1, a la derecha
	ld l,a			;6372
	ld h,000h		;6373
	ld de,06384h		;6375   ; Hacia donde se va con el suelo
	add hl,de			;6378
	ld a,(0e4a0h)		;6379   ; x de la nave
	add a,(hl)			;637c   ; ocho puntos
	ld (0e4a0h),a		;637d   ; x de la nave
	ld (0e4a4h),a		;6380   ; x del sprite 1
	ret			;6383

; ----------------------------------------------------------------------
; DATOS suelo_paso: Hacia donde se va con el suelo
;   0x6384..0x6386  (2 bytes)
DATA_suelo_paso:
	defb 008h,0f8h	; 6384

; ======================================================================
; CODIGO 0x6386..0x64ee  (360 bytes)
; ======================================================================


bufer_a_pantalla:		; Las 22 filas del bufer, a la pantalla, en tres trozos
	ld hl,01840h		;6386
	call 00053h		;6389   ; BIOS SETWRT - Enables VDP to write | SETWRT: direccion de escritura
	ld hl,0e580h		;638c   ; bufer de la pantalla (22 filas)
	ld a,(00007h)		;638f   ; el puerto del VDP
	ld c,a			;6392
	ld b,000h		;6393
bufer_1:		; 256 bytes
	outi		;6395
	jr nz,bufer_1		;6397   ; 256 bytes
	ld hl,01940h		;6399
	call 00053h		;639c   ; BIOS SETWRT - Enables VDP to write | SETWRT: direccion de escritura
	ld hl,0e680h		;639f
	ld a,(00007h)		;63a2
	ld c,a			;63a5
	ld b,000h		;63a6
bufer_2:		; 256 bytes
	outi		;63a8
	jr nz,bufer_2		;63aa   ; 256 bytes
	ld hl,01a40h		;63ac   ; segundo trozo, 0x1A40
	call 00053h		;63af   ; BIOS SETWRT - Enables VDP to write | SETWRT: direccion de escritura
	ld hl,0e780h		;63b2
	ld a,(00007h)		;63b5
	ld c,a			;63b8
	ld b,0c0h		;63b9   ; el tercero mide 192 bytes
bufer_3:		; 192 bytes
	outi		;63bb
	jr nz,bufer_3		;63bd   ; 192 bytes
	ret			;63bf
compone_pantalla:		; 22 filas de 32 letras del mapa, desde la columna del decorado
	ld de,0c000h		;63c0   ; mapa de la ronda
	ld ix,0e580h		;63c3   ; bufer de la pantalla (22 filas)
	call compone_fila		;63c7   ; compone_fila: Una fila
	ld de,0c080h		;63ca
	call compone_fila		;63cd   ; compone_fila: Una fila
	ld de,0c100h		;63d0
	call compone_fila		;63d3   ; compone_fila: Una fila
	ld de,0c180h		;63d6
	call compone_fila		;63d9   ; compone_fila: Una fila
	ld de,0c200h		;63dc
	call compone_fila		;63df   ; compone_fila: Una fila
	ld de,0c280h		;63e2
	call compone_fila		;63e5   ; compone_fila: Una fila
	ld de,0c300h		;63e8   ; presentacion, texto
	call compone_fila		;63eb   ; compone_fila: Una fila
	ld de,0c380h		;63ee
	call compone_fila		;63f1   ; compone_fila: Una fila
	ld de,0c400h		;63f4
	call compone_fila		;63f7   ; compone_fila: Una fila
	ld de,0c480h		;63fa
	call compone_fila		;63fd   ; compone_fila: Una fila
	ld de,0c500h		;6400
	call compone_fila		;6403   ; compone_fila: Una fila
	ld de,0c580h		;6406
	call compone_fila		;6409   ; compone_fila: Una fila
	ld de,0c600h		;640c   ; presentacion, texto
	call compone_fila		;640f   ; compone_fila: Una fila
	ld de,0c680h		;6412
	call compone_fila		;6415   ; compone_fila: Una fila
	ld de,0c700h		;6418
	call compone_fila		;641b   ; compone_fila: Una fila
	ld de,0c780h		;641e
	call compone_fila		;6421   ; compone_fila: Una fila
	ld de,0c800h		;6424
	call compone_fila		;6427   ; compone_fila: Una fila
	ld de,0c880h		;642a
	call compone_fila		;642d   ; compone_fila: Una fila
	ld de,0c900h		;6430
	call compone_fila		;6433   ; compone_fila: Una fila
	ld de,0c980h		;6436
	call compone_fila		;6439   ; compone_fila: Una fila
	ld de,0ca00h		;643c
	call compone_fila		;643f   ; compone_fila: Una fila
	ld de,0ca80h		;6442
	call compone_fila		;6445   ; compone_fila: Una fila
	ret			;6448
compone_fila:		; Una fila; el mapa se da la vuelta en la columna 128
	ld a,(0e575h)		;6449   ; columna del decorado
	ld c,a			;644c
	ld b,020h		;644d
compone_letra:		; Una letra
	ld a,c			;644f
	and 07fh		;6450   ; la vuelta
	ld l,a			;6452
	ld h,000h		;6453
	add hl,de			;6455
	ld a,(hl)			;6456   ; lo que dice la tabla
	ld (ix+000h),a		;6457
	inc c			;645a
	inc ix		;645b
	djnz compone_letra		;645d
	ret			;645f

; ----------------------------------------------------------------------
; ===== LA RONDA =====
; ----------------------------------------------------------------------
ronda_paso:		; Un paso de todo lo que no es la nave
	ld a,(0e841h)		;6460   ; nave: 0 colocar, 1 volando, 2 estallando
	cp 002h		;6463
	ret z			;6465   ; la nave esta estallando
	call formacion		;6466   ; formacion: Cada 180 vueltas, la siguiente de las ocho de la ronda
	call enemigo_de_base		;6469   ; enemigo_de_base: La primera base en pantalla suelta su enemigo
	call busca_inteligente		;646c   ; busca_inteligente: Hay una bomba inteligente en el aire?
	call enemigos		;646f   ; enemigos: Un paso de las 20 fichas
	call disparos_a_bases		;6472   ; disparos_a_bases: Cada disparo en vuelo contra las seis bases
	call balas		;6475   ; balas: Un paso de las seis
	call cuenta_jefe		;6478   ; cuenta_jefe: Sin bases, 120 vueltas y empieza el jefe
	call globo_ronda		;647b   ; globo_ronda: Al empezar la ronda, el globo de la tienda si se tiene el dinero del ultimo escalon alcanzado
	call globo_mira		;647e   ; globo_mira: Cada vez que se llega a un escalon de dinero, un globo de tienda
	call tiempo_arma		;6481   ; tiempo_arma: Baja uno cada 28 vueltas
	xor a			;6484
	ld (0f03eh),a		;6485   ; la nave anda por el suelo: el decorado espera
	call globo_cuenta		;6488   ; globo_cuenta: Acarreo mientras no hayan pasado 450 vueltas desde el ultimo
	ret			;648b
cobra:		; Lo que vale la moneda que se ha cogido
	ld a,(0e527h)		;648c   ; 1: esta el jefe
	or a			;648f
	jr z,cobra_base		;6490   ; Grupo 1
	ld c,002h		;6492   ; grupo 2: del jefe
	jr cobra_tabla		;6494
cobra_base:		; Grupo 1: de una base; grupo 0: de un enemigo
	ld a,(ix+019h)		;6496   ; salio de una base
	or a			;6499
	jr z,cobra_tabla		;649a   ; La tabla de su grupo
	ld c,001h		;649c   ; es de una base
cobra_tabla:		; La tabla de su grupo
	ld l,c			;649e
	ld h,000h		;649f
	add hl,hl			;64a1
	ld de,064eeh		;64a2   ; Punteros y listas
	add hl,de			;64a5
	ld e,(hl)			;64a6
	inc hl			;64a7
	ld d,(hl)			;64a8   ; DE = la entrada de la tabla
	ld a,c			;64a9
	cp 002h		;64aa   ; las del jefe van por turno
	jp c,cobra_ronda		;64ac   ; Las otras, por ronda
	ld a,(0e213h)		;64af   ; ronda (0 a 7)
	ld l,a			;64b2
	ld h,000h		;64b3
	add hl,hl			;64b5
	ld de,06511h		;64b6
	add hl,de			;64b9
	ld e,(hl)			;64ba
	inc hl			;64bb
	ld d,(hl)			;64bc   ; DE = la entrada de la tabla
	ld l,(ix+001h)		;64bd   ; la moneda
	ld h,000h		;64c0
	add hl,hl			;64c2
	add hl,de			;64c3
	ld e,(hl)			;64c4
	inc hl			;64c5
	ld d,(hl)			;64c6   ; DE = la entrada de la tabla
	ld a,(0ee29h)		;64c7   ; turno de los valores y tiros
	add a,001h		;64ca   ; el siguiente de cuatro
	and 003h		;64cc
	ld (0ee29h),a		;64ce   ; turno de los valores y tiros
	ld l,a			;64d1
	ld h,000h		;64d2
	add hl,de			;64d4
	jp cobra_ya		;64d5
cobra_ronda:		; Las otras, por ronda
	ld l,(ix+001h)		;64d8   ; clase (0 a 2, monedas; 2E y 2F, globos)
	ld h,000h		;64db
	add hl,hl			;64dd
	add hl,de			;64de
	ld e,(hl)			;64df
	inc hl			;64e0
	ld d,(hl)			;64e1   ; DE = la entrada de la tabla
	ld a,(0e213h)		;64e2   ; ronda (0 a 7)
	ld l,a			;64e5
	ld h,000h		;64e6
	add hl,de			;64e8
cobra_ya:		; Al dinero
	ld a,(hl)			;64e9   ; lo que dice la tabla
	call suma_dinero		;64ea   ; suma_dinero: Suma al dinero la cantidad A de la tabla
	ret			;64ed

; ----------------------------------------------------------------------
; DATOS valores_moneda: Punteros y listas: que cantidad (0x567D) vale cada
;   moneda, segun de quien es y la ronda
;   0x64ee..0x6553  (101 bytes)
DATA_valores_moneda:
	defb 0f6h,064h,003h,065h,000h,000h,000h,000h,0fch,064h,0fch,064h,0fch,064h,003h,003h	; 64ee  .d.e.....d.d.d..
	defb 004h,004h,005h,005h,006h,009h,065h,009h,065h,009h,065h,006h,006h,007h,007h,008h	; 64fe  ......e.e.e.....
	defb 008h,009h,008h,01fh,065h,01fh,065h,025h,065h,025h,065h,02bh,065h,02bh,065h,031h	; 650e  ....e.e%e%e+e+e1
	defb 065h,03bh,065h,03bh,065h,037h,065h,03fh,065h,03fh,065h,03fh,065h,043h,065h,047h	; 651e  e.e.e7e?e?e?eCeG
	defb 065h,043h,065h,04bh,065h,04fh,065h,04bh,065h,003h,003h,003h,003h,004h,005h,004h	; 652e  eCeKeOeKe.......
	defb 006h,004h,005h,006h,007h,005h,007h,006h,007h,008h,008h,008h,008h,006h,007h,006h	; 653e  ................
	defb 007h,008h,009h,008h,009h	; 654e

; ======================================================================
; CODIGO 0x6553..0x6722  (463 bytes)
; ======================================================================


mata_nave:		; La nave empieza a estallar
	ld a,002h		;6553
	ld (0e841h),a		;6555   ; nave: 0 colocar, 1 volando, 2 estallando
	call calla		;6558   ; calla: Silencio, guardando los registros
	ret			;655b
busca_inteligente:		; Hay una bomba inteligente en el aire?
	ld b,009h		;655c
	ld ix,0eaf0h		;655e   ; fichas de las bombas (2 de 16)
	ld de,00010h		;6562
L_6565:
	ld a,(ix+000h)		;6565   ; disparo: 0 libre, 1 en vuelo, 2 a borrar
	cp 001h		;6568
	jp nz,busca_inteligente_otra		;656a   ; esta en vuelo
	ld a,(ix+001h)		;656d   ; que disparo es (para el danio)
	cp 003h		;6570
	jp z,inteligente		;6572   ; y es la inteligente
busca_inteligente_otra:		; La siguiente
	add ix,de		;6575
	djnz L_6565		;6577
	ret			;6579
inteligente:		; Todos los enemigos de la pantalla estallan
	ld (ix+000h),002h		;657a   ; disparo: 0 libre, 1 en vuelo, 2 a borrar
	ld b,030h		;657e   ; las balas, fuera
	ld hl,0eb80h		;6580   ; balas enemigas (6 de 8)
	ld a,000h		;6583
inteligente_balas:		; 48 bytes
	ld (hl),a			;6585
	inc hl			;6586
	djnz inteligente_balas		;6587
	ld b,006h		;6589
	ld hl,0e507h		;658b   ; sprite 26: las balas enemigas
	ld de,00004h		;658e
inteligente_sprites:		; Seis sprites
	ld (hl),0c0h		;6591
	add hl,de			;6593
	djnz inteligente_sprites		;6594
	ld ix,0e850h		;6596   ; fichas de enemigos y monedas (20 de 32 bytes)
	ld de,00020h		;659a
	ld b,014h		;659d
inteligente_enemigo:		; Los veinte
	ld a,(ix+000h)		;659f   ; 0 libre, 1 vivo, 2 estallando
	cp 001h		;65a2
	jp nz,inteligente_sigue		;65a4   ; El siguiente
	ld a,(ix+001h)		;65a7   ; clase (0 a 2, monedas; 2E y 2F, globos)
	cp 003h		;65aa
	jp c,inteligente_sigue		;65ac   ; las monedas no
	cp 02eh		;65af
	jp z,inteligente_sigue		;65b1   ; ni el globo de la tienda
	cp 02fh		;65b4
	jp z,inteligente_sigue		;65b6   ; ni el de las piezas
	ld a,013h		;65b9   ; sonido 0x13
	call suena		;65bb   ; suena: Toca el sonido A guardando los registros
	call enemigo_cae		;65be   ; sus puntos
	ld (ix+000h),002h		;65c1   ; 0 libre, 1 vivo, 2 estallando
	ld (ix+005h),002h		;65c5   ; estado
	ld (ix+006h),000h		;65c9   ; dibujo de la animacion
	ld (ix+007h),000h		;65cd   ; cuadros del dibujo
inteligente_sigue:		; El siguiente
	add ix,de		;65d1
	djnz inteligente_enemigo		;65d3
	ret			;65d5

; ----------------------------------------------------------------------
; ===== EL TIEMPO DE LAS ARMAS =====
; ----------------------------------------------------------------------
tiempo_arma:		; Baja uno cada 28 vueltas; a cero, el arma se pierde y vuelve a la tienda
	ld a,(0e2e7h)		;65d6   ; arma: 0 doble, 1 ancha, 2 laser, 3 siete tiros
	cp 000h		;65d9
	jp z,bombas_quedan		;65db   ; el disparo doble no se gasta
	ld a,(0e2e8h)		;65de   ; tiempo que le queda al arma (BCD)
	cp 000h		;65e1
	jp z,arma_se_acaba		;65e3   ; ya a cero
	ld a,(0e2e9h)		;65e6   ; cuenta de 28 para el tiempo del arma
	inc a			;65e9
	ld (0e2e9h),a		;65ea   ; cuenta de 28 para el tiempo del arma
	cp 01ch		;65ed   ; 28 vueltas
	jp c,arma_se_acaba		;65ef   ; A cero?
	ld a,000h		;65f2
	ld (0e2e9h),a		;65f4   ; cuenta de 28 para el tiempo del arma
	ld a,(0e2e8h)		;65f7   ; tiempo que le queda al arma (BCD)
	dec a			;65fa   ; uno menos, en BCD
	daa			;65fb
	ld (0e2e8h),a		;65fc   ; tiempo que le queda al arma (BCD)
arma_se_acaba:		; A cero?
	ld a,(0e2e8h)		;65ff   ; tiempo que le queda al arma (BCD)
	cp 000h		;6602
	jp nz,pinta_tiempo		;6604   ; pinta_tiempo: El tiempo en el marcador
	ld a,(0e213h)		;6607   ; ronda (0 a 7)
	cp 007h		;660a
	jr z,arma_devuelve		;660c   ; en la ronda 8 no hay marcador
	ld a,02fh		;660e
	ld hl,01816h		;6610
	call 0004dh		;6613   ; BIOS WRTVRM - Writes data in VRAM | los dos numeros, en blanco
	ld a,02fh		;6616
	ld hl,01817h		;6618
	call 0004dh		;661b   ; BIOS WRTVRM - Writes data in VRAM | WRTVRM: una letra
arma_devuelve:		; Vuelve a la venta
	ld a,(0e2e7h)		;661e   ; arma: 0 doble, 1 ancha, 2 laser, 3 siete tiros
	ld l,a			;6621
	ld h,000h		;6622
	add hl,hl			;6624
	ld de,06722h		;6625   ; La ficha de la tienda de cada arma
	add hl,de			;6628   ; la ficha de esa arma
	ld e,(hl)			;6629
	inc hl			;662a
	ld d,(hl)			;662b   ; DE = la entrada de la tabla
	push de			;662c
	pop ix		;662d
	ld (ix+000h),001h		;662f   ; a la venta
	ld (ix+00ch),000h		;6633   ; cuantos se llevan
	ld c,(ix+001h)		;6637   ; objeto
	ld b,000h		;663a
	ld hl,0e215h		;663c   ; objetos que se tienen (14)
	add hl,bc			;663f
	ld (hl),000h		;6640   ; ya no se tiene
	ld a,000h		;6642
	ld (0e2e7h),a		;6644   ; el disparo doble
	ld a,(0e213h)		;6647   ; ronda (0 a 7)
	cp 007h		;664a
	jr z,arma_limpia		;664c   ; Fuera los siete disparos
	call pinta_equipo		;664e   ; pinta_equipo: El nombre de la bomba y del arma en el marcador
	call globo_piezas		;6651   ; y sale el globo de las piezas
arma_limpia:		; Fuera los siete disparos
	ld hl,0eb10h		;6654   ; fichas de los disparos (7 de 16)
	ld a,000h		;6657
	ld b,070h		;6659
arma_limpia_fichas:		; Sus fichas
	ld (hl),a			;665b
	inc hl			;665c
	djnz arma_limpia_fichas		;665d
	ld hl,0e4afh		;665f   ; sprite 4: los disparos
	ld b,01ch		;6662
arma_limpia_sprites:		; Sus sprites
	ld (hl),a			;6664
	inc hl			;6665
	djnz arma_limpia_sprites		;6666
	jp bombas_quedan		;6668
pinta_tiempo:		; El tiempo en el marcador
	ld a,(0e213h)		;666b   ; ronda (0 a 7)
	cp 007h		;666e
	jr z,bombas_quedan		;6670   ; Cuantas quedan de las de fuego, inteligentes y pesadas
	ld a,(0e2e8h)		;6672   ; tiempo que le queda al arma (BCD)
	srl a		;6675
	srl a		;6677
	srl a		;6679
	srl a		;667b
	add a,01bh		;667d   ; las decenas
	ld hl,01816h		;667f
	call 0004dh		;6682   ; BIOS WRTVRM - Writes data in VRAM | WRTVRM: una letra
	ld a,(0e2e8h)		;6685   ; tiempo que le queda al arma (BCD)
	and 00fh		;6688
	add a,01bh		;668a   ; las unidades
	ld hl,01817h		;668c
	call 0004dh		;668f   ; BIOS WRTVRM - Writes data in VRAM | WRTVRM: una letra
bombas_quedan:		; Cuantas quedan de las de fuego, inteligentes y pesadas
	ld a,(0e2e6h)		;6692   ; bomba: 0 sencilla, 1 doble, 2 fuego, 3 inteligente, 4 pesada
	cp 002h		;6695
	ret c			;6697   ; la sencilla y la doble no se gastan
	ld a,(0e2e6h)		;6698   ; bomba: 0 sencilla, 1 doble, 2 fuego, 3 inteligente, 4 pesada
	add a,006h		;669b   ; ficha 8, 9 o 10 de la tienda
	ld b,a			;669d
	ld hl,00000h		;669e
	ld de,00010h		;66a1
bombas_ficha:		; Su ficha
	add hl,de			;66a4
	djnz bombas_ficha		;66a5
	ex de,hl			;66a7
	ld ix,0e225h		;66a8   ; las 12 fichas de la tienda
	add ix,de		;66ac
	ld a,(ix+00ch)		;66ae   ; cuantos se llevan
	cp 000h		;66b1
	jp nz,bombas_diez		;66b3   ; quedan
	ld c,(ix+001h)		;66b6   ; objeto
	ld b,000h		;66b9
	ld hl,0e215h		;66bb   ; objetos que se tienen (14)
	add hl,bc			;66be
	ld (hl),000h		;66bf   ; se acabaron: ya no se tiene
	ld a,(0e213h)		;66c1   ; ronda (0 a 7)
	cp 007h		;66c4
	jr z,bombas_sencilla		;66c6   ; Vuelve la sencilla
	ld a,02fh		;66c8
	ld hl,01836h		;66ca
	call 0004dh		;66cd   ; BIOS WRTVRM - Writes data in VRAM | los numeros, en blanco
	ld a,02fh		;66d0
	ld hl,01837h		;66d2
	call 0004dh		;66d5   ; BIOS WRTVRM - Writes data in VRAM | WRTVRM: una letra
bombas_sencilla:		; Vuelve la sencilla
	ld a,000h		;66d8
	ld (0e2e6h),a		;66da   ; bomba: 0 sencilla, 1 doble, 2 fuego, 3 inteligente, 4 pesada
	ld a,(0e213h)		;66dd   ; ronda (0 a 7)
	cp 007h		;66e0
	jr z,L_66EA		;66e2
	call pinta_equipo		;66e4   ; pinta_equipo: El nombre de la bomba y del arma en el marcador
	call globo_piezas		;66e7   ; y sale el globo de las piezas
L_66EA:
	ret			;66ea
bombas_diez:		; Con diez se escriben dos cifras
	cp 00ah		;66eb
	jp nz,bombas_cifra		;66ed   ; Una cifra
	ld a,(0e213h)		;66f0   ; ronda (0 a 7)
	cp 007h		;66f3
	ret z			;66f5
	ld hl,01836h		;66f6
	ld a,01ch		;66f9
	call 0004dh		;66fb   ; BIOS WRTVRM - Writes data in VRAM | el uno
	ld a,01bh		;66fe
	ld hl,01837h		;6700
	call 0004dh		;6703   ; BIOS WRTVRM - Writes data in VRAM | y el cero
	ret			;6706
bombas_cifra:		; Una cifra
	ld c,a			;6707
	ld a,(0e213h)		;6708   ; ronda (0 a 7)
	cp 007h		;670b
	ret z			;670d
	ld a,c			;670e
	and 00fh		;670f
	add a,01bh		;6711
	ld hl,01837h		;6713
	call 0004dh		;6716   ; BIOS WRTVRM - Writes data in VRAM | WRTVRM: una letra
	ld a,02fh		;6719
	ld hl,01836h		;671b
	call 0004dh		;671e   ; BIOS WRTVRM - Writes data in VRAM | WRTVRM: una letra
	ret			;6721

; ----------------------------------------------------------------------
; DATOS arma_ficha: La ficha de la tienda de cada arma: ancha, laser y siete
;   tiros
;   0x6722..0x672a  (8 bytes)
DATA_arma_ficha:
	defw 00000h,0e275h,0e265h,0e285h	; 6722

; ======================================================================
; CODIGO 0x672a..0x67a4  (122 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LOS GLOBOS =====
; ----------------------------------------------------------------------
globo_ronda:		; Al empezar la ronda, el globo de la tienda si se tiene el dinero del ultimo escalon alcanzado
	ld a,(0e2ech)		;672a   ; el primer globo de la ronda ya se ha probado
	or a			;672d
	ret nz			;672e   ; una vez por ronda
	ld a,001h		;672f
	ld (0e2ech),a		;6731   ; el primer globo de la ronda ya se ha probado
	ld a,(0e2ebh)		;6734   ; hay un globo volando
	or a			;6737
	ret nz			;6738   ; ya hay uno
	ld a,(0e2eah)		;6739   ; escalon de dinero del globo de la tienda
	dec a			;673c   ; el ultimo escalon alcanzado
	cp 0ffh		;673d
	jr nz,globo_ronda_mira		;673f   ; Con ese dinero
	xor a			;6741
globo_ronda_mira:		; Con ese dinero
	call globo_dinero		;6742   ; globo_dinero: Si el dinero llega al escalon A, globo de la tienda
	ret			;6745
globo_cuenta:		; Acarreo mientras no hayan pasado 450 vueltas desde el ultimo
	ld hl,(0f04ah)		;6746   ; cuadros hasta que pueda salir otro globo
	ld a,l			;6749
	or h			;674a
	jr z,L_6753		;674b
	dec hl			;674d
	ld (0f04ah),hl		;674e   ; cuadros hasta que pueda salir otro globo
	scf			;6751
	ret			;6752
L_6753:
	xor a			;6753
	ret			;6754
globo_mira:		; Cada vez que se llega a un escalon de dinero, un globo de tienda
	ld a,(0e2ebh)		;6755   ; hay un globo volando
	or a			;6758
	ret nz			;6759   ; ya hay uno
	ld a,(0e2e8h)		;675a   ; tiempo que le queda al arma (BCD)
	or a			;675d
	ret nz			;675e   ; con un arma de tiempo, ninguno
	call globo_cuenta		;675f   ; globo_cuenta: Acarreo mientras no hayan pasado 450 vueltas desde el ultimo
	ret c			;6762   ; muy pronto
	ld a,(0e2eah)		;6763   ; escalon de dinero del globo de la tienda
	cp 010h		;6766   ; 16 escalones
	jr c,globo_escalon		;6768   ; Ha salido?
	ld a,00fh		;676a
globo_escalon:		; Ha salido?
	call globo_dinero		;676c   ; globo_dinero: Si el dinero llega al escalon A, globo de la tienda
	ret nc			;676f
	ld hl,0e2eah		;6770   ; escalon de dinero del globo de la tienda
	inc (hl)			;6773   ; el escalon siguiente
	ld a,(hl)			;6774
	or a			;6775
	ret nz			;6776
	ld (hl),0ffh		;6777
	ret			;6779
globo_dinero:		; Si el dinero llega al escalon A, globo de la tienda
	ld l,a			;677a
	ld h,000h		;677b
	add hl,hl			;677d
	add hl,hl			;677e
	ld de,067a4h		;677f   ; 16 escalones de dinero, de cuatro bytes
	add hl,de			;6782
	ld de,0e20bh		;6783   ; dinero del jugador 1
	ld a,(0e211h)		;6786   ; partida: 0 ninguna, 1 un jugador, 2 y 3 dos, y a quien le toca
	or a			;6789
	jr z,globo_dinero_no		;678a   ; sin partida, nada
	cp 003h		;678c
	jr nz,globo_compara		;678e   ; el segundo jugador
	ld de,0e20eh		;6790   ; dinero del jugador 2
globo_compara:		; Llega?
	call compara_dinero		;6793   ; compara_dinero: A = 1 si
	or a			;6796
	jr nz,globo_dinero_no		;6797   ; No sale
	ld b,02eh		;6799   ; clase 0x2E: el globo de la tienda
	call saca_globo		;679b   ; saca_globo: Un globo de clase B, por el lado contrario al que mira la nave
	jr nc,globo_dinero_no		;679e   ; No sale
	scf			;67a0
	ret			;67a1
globo_dinero_no:		; No sale
	xor a			;67a2
	ret			;67a3

; ----------------------------------------------------------------------
; DATOS escalones: 16 escalones de dinero, de cuatro bytes. No estan en BCD y
;   el dinero si: el quinto y el sexto son el mismo
;   0x67a4..0x67e4  (64 bytes)
DATA_escalones:
	defb 000h,002h,000h,000h	; 67a4
	defb 000h,004h,000h,000h	; 67a8
	defb 000h,006h,000h,000h	; 67ac
	defb 000h,008h,000h,000h	; 67b0
	defb 000h,00ah,000h,000h	; 67b4
	defb 000h,00fh,000h,000h	; 67b8
	defb 000h,014h,000h,000h	; 67bc
	defb 000h,01eh,000h,000h	; 67c0
	defb 000h,028h,000h,000h	; 67c4
	defb 000h,032h,000h,000h	; 67c8
	defb 000h,03ch,000h,000h	; 67cc
	defb 000h,050h,000h,000h	; 67d0
	defb 000h,000h,001h,000h	; 67d4
	defb 000h,014h,001h,000h	; 67d8
	defb 000h,028h,001h,000h	; 67dc
	defb 000h,03ch,001h,000h	; 67e0

; ======================================================================
; CODIGO 0x67e4..0x692c  (328 bytes)
; ======================================================================


compara_dinero:		; A = 1 si (DE) es menor que (HL); tres bytes, de mayor a menor
	inc de			;67e4
	inc de			;67e5
	inc hl			;67e6
	inc hl			;67e7
	ld a,(de)			;67e8
	cp (hl)			;67e9   ; el byte alto
	jp c,dinero_no		;67ea   ; No llega
	jp nz,dinero_si		;67ed   ; Llega
	dec de			;67f0
	dec hl			;67f1
	ld a,(de)			;67f2
	cp (hl)			;67f3   ; el de en medio
	jp c,dinero_no		;67f4   ; No llega
	jp nz,dinero_si		;67f7   ; Llega
	dec de			;67fa
	dec hl			;67fb
	ld a,(de)			;67fc
	cp (hl)			;67fd   ; el bajo
	jp nc,dinero_si		;67fe   ; Llega
dinero_no:		; No llega
	ld a,001h		;6801
	ret			;6803
dinero_si:		; Llega
	ld a,000h		;6804
	ret			;6806
globo_piezas:		; Al gastarse un arma o las bombas, el globo que lleva a elegir piezas
	ld a,(0e2ebh)		;6807   ; hay un globo volando
	or a			;680a
	ret nz			;680b
	ld a,(0e2e8h)		;680c   ; tiempo que le queda al arma (BCD)
	or a			;680f
	ret nz			;6810
	ld a,(0e527h)		;6811   ; 1: esta el jefe
	or a			;6814
	ret nz			;6815   ; con el jefe no
	ld b,02fh		;6816   ; clase 0x2F
	call saca_globo		;6818   ; saca_globo: Un globo de clase B, por el lado contrario al que mira la nave
	ret			;681b
saca_globo:		; Un globo de clase B, por el lado contrario al que mira la nave
	ld a,(0e521h)		;681c   ; hacia donde mira la nave: 1, a la derecha
	cpl			;681f   ; el otro sentido
	and 001h		;6820
	ld c,a			;6822
	xor a			;6823
	ld (0e53eh),a		;6824   ; contador del bucle
	ld ix,0e850h		;6827   ; fichas de enemigos y monedas (20 de 32 bytes)
	ld iy,0e4cbh		;682b   ; sprite 11: los enemigos
saca_globo_hueco:		; Primera ficha libre
	ld a,(ix+000h)		;682f   ; 0 libre, 1 vivo, 2 estallando
	or a			;6832
	jp nz,saca_globo_otra		;6833   ; saca_globo_otra: La siguiente
	ld (ix+000h),001h		;6836   ; 0 libre, 1 vivo, 2 estallando
	ld (ix+001h),b		;683a   ; clase (0 a 2, monedas; 2E y 2F, globos)
	ld (ix+002h),c		;683d   ; sentido
	ld (ix+003h),001h		;6840   ; corre con el decorado
	ld (ix+004h),000h		;6844   ; dispara: 1 le toca, 2 ya lo ha hecho
	ld a,(0e521h)		;6848   ; hacia donde mira la nave: 1, a la derecha
	ld c,a			;684b   ; el lado por el que sale
	ld l,a			;684c
	ld h,000h		;684d
	add hl,hl			;684f
	ld de,07b6ch		;6850   ; Las salidas, mirando a la izquierda y a la derecha
	add hl,de			;6853
	ld e,(hl)			;6854
	inc hl			;6855
	ld d,(hl)			;6856   ; DE = la entrada de la tabla
	ld l,01ah		;6857   ; la salida 26
	ld h,000h		;6859
	add hl,hl			;685b
	add hl,de			;685c
	ld e,(hl)			;685d
	inc hl			;685e
	ld d,(hl)			;685f   ; DE = la entrada de la tabla
	ld a,(de)			;6860
	ld (iy+000h),a		;6861   ; su y
	inc de			;6864
	ld a,(de)			;6865
	ld (iy+001h),a		;6866   ; su x
	ld a,001h		;6869
	ld (0e2ebh),a		;686b   ; ya hay un globo
	ld hl,001c2h		;686e   ; 450 vueltas hasta el siguiente
	ld (0f04ah),hl		;6871   ; cuadros hasta que pueda salir otro globo
	scf			;6874
	ret			;6875
saca_globo_otra:		; La siguiente
	ld de,00020h		;6876
	add ix,de		;6879
	ld de,00004h		;687b
	add iy,de		;687e
	ld a,(0e53eh)		;6880   ; contador del bucle
	inc a			;6883
	ld (0e53eh),a		;6884   ; contador del bucle
	cp 00eh		;6887   ; catorce fichas
	jp nz,saca_globo_hueco		;6889   ; saca_globo_hueco: Primera ficha libre
	xor a			;688c
	ret			;688d
cuenta_jefe:		; Sin bases, 120 vueltas y empieza el jefe
	ld a,(0e528h)		;688e   ; ya no quedan bases
	or a			;6891
	ret z			;6892
	ld hl,(0e529h)		;6893   ; cuadros hasta el jefe
	dec hl			;6896
	ld (0e529h),hl		;6897   ; cuadros hasta el jefe
	ld a,l			;689a
	or h			;689b
	ret nz			;689c
	ld a,001h		;689d
	ld (0e527h),a		;689f   ; el jefe
	xor a			;68a2
	ld (0e528h),a		;68a3   ; ya no quedan bases
	call calla		;68a6   ; callado
	ret			;68a9
moneda_de_base:		; Una base destruida deja una moneda en su sitio
	push ix		;68aa
	ld c,(ix+004h)		;68ac   ; su y
	ld b,(ix+005h)		;68af   ; su x
	xor a			;68b2
	ld (0e53eh),a		;68b3   ; contador del bucle
	ld ix,0e850h		;68b6   ; fichas de enemigos y monedas (20 de 32 bytes)
	ld hl,0e4cbh		;68ba   ; sprite 11: los enemigos
moneda_hueco:		; Primera ficha libre
	ld a,(ix+000h)		;68bd   ; 0 libre, 1 vivo, 2 estallando
	or a			;68c0
	jp nz,moneda_otra		;68c1   ; La siguiente
	ld (ix+000h),002h		;68c4   ; empieza estallando
	ld (ix+005h),002h		;68c8   ; estado
	ld (ix+006h),000h		;68cc   ; dibujo de la animacion
	ld (ix+007h),000h		;68d0   ; cuadros del dibujo
	ld (ix+019h),001h		;68d4   ; es de una base
	ld (hl),c			;68d8
	inc hl			;68d9
	ld (hl),b			;68da
	jr moneda_fin		;68db
moneda_otra:		; La siguiente
	ld de,00004h		;68dd
	add hl,de			;68e0
	ld de,00020h		;68e1
	add ix,de		;68e4
	ld a,(0e53eh)		;68e6   ; contador del bucle
	inc a			;68e9
	ld (0e53eh),a		;68ea   ; contador del bucle
	cp 00eh		;68ed   ; catorce fichas
	jp nz,moneda_hueco		;68ef   ; Primera ficha libre
moneda_fin:		; Devuelve la ficha
	pop ix		;68f2
	ret			;68f4
enemigo_con_decorado:		; Lo que va con el decorado se corre ocho puntos cuando avanza
	ld a,(0f03eh)		;68f5   ; la nave anda por el suelo: el decorado espera
	or a			;68f8
	ret nz			;68f9
	ld a,(ix+005h)		;68fa   ; estado
	or a			;68fd
	ret z			;68fe   ; aun no ha salido
	ld a,(ix+005h)		;68ff   ; estado
	cp 005h		;6902
	ret z			;6904   ; ya se quita
	ld a,(ix+003h)		;6905   ; corre con el decorado
	or a			;6908
	ret z			;6909   ; no va con el
	ld a,(0e57dh)		;690a   ; el decorado acaba de moverse
	or a			;690d
	ret z			;690e   ; no ha avanzado
	ld a,(0e521h)		;690f   ; hacia donde mira la nave: 1, a la derecha
	ld l,a			;6912
	ld h,000h		;6913
	ld de,0692ch		;6915   ; Ocho puntos a un lado o al otro
	add hl,de			;6918
	ld a,(iy+001h)		;6919   ; x
	add a,(hl)			;691c
	ld (iy+001h),a		;691d   ; x
	cp 0f8h		;6920   ; se sale por un lado
	ret c			;6922
	call enemigo_se_va		;6923   ; si era de una base, uno menos
	ld a,005h		;6926
	ld (ix+005h),a		;6928   ; estado
	ret			;692b

; ----------------------------------------------------------------------
; DATOS enemigo_corre: Ocho puntos a un lado o al otro
;   0x692c..0x692e  (2 bytes)
DATA_enemigo_corre:
	defb 008h,0f8h	; 692c

; ======================================================================
; CODIGO 0x692e..0x6959  (43 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LOS ENEMIGOS =====
; ----------------------------------------------------------------------
enemigos:		; Un paso de las 20 fichas: enemigos, monedas y globos
	xor a			;692e
	ld (0e53eh),a		;692f   ; contador del bucle
	ld ix,0e850h		;6932   ; fichas de enemigos y monedas (20 de 32 bytes)
	ld iy,0e4cbh		;6936   ; sprite 11: los enemigos
enemigo:		; Disparo, decorado, choque con la nave y lo que toque a su estado
	ld a,(ix+000h)		;693a   ; 0 libre, 1 vivo, 2 estallando
	or a			;693d
	jp z,enemigo_sigue		;693e   ; libre
	call dispara_enemigo		;6941   ; dispara_enemigo: Los que disparan lo hacen una vez, nada mas salir
	call enemigo_con_decorado		;6944   ; enemigo_con_decorado: Lo que va con el decorado se corre ocho puntos cuando avanza
	call choque_nave		;6947   ; choque_nave: La nave contra enemigo, moneda o globo
	ld l,(ix+005h)		;694a   ; estado
	ld h,000h		;694d
	add hl,hl			;694f
	ld de,06959h		;6950   ; 0 sale, 1 vivo, 2 estalla, 3 cae la moneda, 4 moneda quieta, 5 se quita, 6 nada
	add hl,de			;6953
	ld e,(hl)			;6954
	inc hl			;6955
	ld d,(hl)			;6956   ; DE = la entrada de la tabla
	ex de,hl			;6957
	jp (hl)			;6958   ; a la rutina del estado

; ----------------------------------------------------------------------
; DATOS enemigo_estados: 0 sale, 1 vivo, 2 estalla, 3 cae la moneda, 4 moneda
;   quieta, 5 se quita, 6 nada
;   0x6959..0x6967  (14 bytes)
DATA_enemigo_estados:
	defw 06967h,0696eh,0697ch,069b0h,069e0h,069e6h,069fdh	; 6959

; ======================================================================
; CODIGO 0x6967..0x6a71  (266 bytes)
; ======================================================================


en_sale:		; Estado 0: sale
	ld (ix+005h),001h		;6967   ; estado
	jp en_dibuja		;696b   ; en_dibuja: Dibujo y color
en_vivo:		; Estado 1: mira si le da un disparo y se mueve
	push ix		;696e
	push iy		;6970
	call choque_disparos		;6972   ; choque_disparos: Busca un disparo o bomba dentro del enemigo
	pop iy		;6975
	pop ix		;6977
	jp en_mueve		;6979   ; en_mueve: Un paso de su ruta
en_estalla:		; Estado 2: tres dibujos y se convierte en moneda
	ld a,(ix+006h)		;697c   ; dibujo de la animacion
	cp 003h		;697f
	jp nz,en_dibuja		;6981   ; el cuarto no llega a verse
	ld (ix+000h),001h		;6984   ; empieza otra vida
	ld (ix+002h),000h		;6988   ; sentido
	ld (ix+005h),003h		;698c   ; estado
	ld (ix+008h),000h		;6990   ; la ruta, a cero
	ld (ix+009h),000h		;6994   ; cuadros de la moneda
	ld (ix+00ah),000h		;6998   ; ya tiene ruta
	ld (ix+00bh),000h		;699c   ; cuadros del tramo
	ld (ix+00ch),000h		;69a0   ; lo que dura el tramo
	ld (ix+00dh),000h		;69a4   ; tramo de la ruta
	ld (ix+00eh),000h		;69a8
	ld (ix+00fh),000h		;69ac
en_moneda:		; Estado 3: deja moneda o no
	ld a,(0e527h)		;69b0   ; 1: esta el jefe
	cp 001h		;69b3
	jp z,en_moneda_jefe		;69b5   ; del jefe
	ld a,(ix+019h)		;69b8   ; salio de una base
	cp 001h		;69bb
	jp z,en_moneda_cae		;69bd   ; las bases, siempre
	ld a,(0f03dh)		;69c0   ; turno de las monedas de enemigos
	inc a			;69c3
	ld (0f03dh),a		;69c4   ; turno de las monedas de enemigos
	bit 0,a		;69c7   ; los enemigos, uno si y otro no
	jp z,en_sin_moneda		;69c9   ; Nada
	jp en_moneda_cae		;69cc
en_moneda_jefe:		; En la vuelta de jefes, los jefes no dejan nada
	ld a,(0e214h)		;69cf   ; 1: la vuelta final de jefes
	cp 001h		;69d2
	jp z,en_sin_moneda		;69d4   ; Nada
en_moneda_cae:		; Que moneda es y donde cae
	call moneda_empieza		;69d7   ; moneda_empieza: La altura se lleva a una banda de 16 y con ella se elige como cae
	jp en_mueve		;69da
en_sin_moneda:		; Nada
	jp en_quita		;69dd
en_moneda_quieta:		; Estado 4: 240 vueltas y se quita
	call moneda_dura		;69e0   ; moneda_dura: 240 vueltas
	jp en_mueve		;69e3
en_quita:		; Estado 5: la ficha y el sprite, a cero
	push ix		;69e6
	pop hl			;69e8
	ld b,020h		;69e9
en_quita_ficha:		; 32 bytes
	ld (hl),000h		;69eb
	inc hl			;69ed
	djnz en_quita_ficha		;69ee
	push iy		;69f0
	pop hl			;69f2
	ld b,004h		;69f3
en_quita_sprite:		; 4 bytes
	ld (hl),000h		;69f5
	inc hl			;69f7
	djnz en_quita_sprite		;69f8
	jp enemigo_sigue		;69fa
en_nada:		; Estado 6: nada
	jp en_mueve		;69fd
en_mueve:		; Un paso de su ruta
	call ruta_paso		;6a00   ; ruta_paso: Un paso de la ruta
en_dibuja:		; Dibujo y color
	call dibujo_enemigo		;6a03   ; dibujo_enemigo: Cuatro dibujos en rueda, cuatro vueltas cada uno
	call color_enemigo		;6a06   ; color_enemigo: El color
enemigo_sigue:		; El siguiente
	ld de,00004h		;6a09
	add iy,de		;6a0c
	ld de,00020h		;6a0e
	add ix,de		;6a11
	ld hl,0e53eh		;6a13   ; contador del bucle
	inc (hl)			;6a16
	ld a,(hl)			;6a17
	cp 014h		;6a18   ; veinte
	jp nz,enemigo		;6a1a   ; enemigo: Disparo, decorado, choque con la nave y lo que toque a su estado
	ret			;6a1d
dibujo_enemigo:		; Cuatro dibujos en rueda, cuatro vueltas cada uno
	ld a,(ix+000h)		;6a1e   ; 0 libre, 1 vivo, 2 estallando
	cp 000h		;6a21
	ret z			;6a23
	cp 002h		;6a24
	jp nz,dibujo_sentido		;6a26   ; estallando
	ld de,06b89h		;6a29   ; El estallido
	jp dibujo_pon		;6a2c
dibujo_sentido:		; Las clases que van a la derecha tienen sus dibujos
	ld a,(ix+002h)		;6a2f   ; sentido
	cp 000h		;6a32
	jp z,dibujo_izquierda		;6a34   ; Hacia la izquierda
	ld de,06a71h		;6a37   ; hacia la derecha
	jp dibujo_clase		;6a3a
dibujo_izquierda:		; Hacia la izquierda
	ld de,06afdh		;6a3d   ; Hacia la izquierda
dibujo_clase:		; Los de su clase
	ld l,(ix+001h)		;6a40   ; clase (0 a 2, monedas; 2E y 2F, globos)
	ld h,000h		;6a43
	add hl,hl			;6a45
	add hl,de			;6a46
	ld e,(hl)			;6a47
	inc hl			;6a48
	ld d,(hl)			;6a49   ; DE = la entrada de la tabla
dibujo_pon:		; El que toca
	ld l,(ix+006h)		;6a4a   ; dibujo de la animacion
	ld h,000h		;6a4d
	add hl,de			;6a4f
	ld a,(hl)			;6a50   ; lo que dice la tabla
	ld (iy+002h),a		;6a51   ; patron
	ld a,(ix+007h)		;6a54   ; cuadros del dibujo
	dec a			;6a57
	ld (ix+007h),a		;6a58   ; cuadros del dibujo
	cp 0ffh		;6a5b
	ret nz			;6a5d
	ld (ix+007h),003h		;6a5e   ; cuatro vueltas
	ld a,(ix+006h)		;6a62   ; dibujo de la animacion
	inc a			;6a65
	ld (ix+006h),a		;6a66   ; dibujo de la animacion
	cp 004h		;6a69   ; cuatro dibujos
	ret nz			;6a6b
	ld (ix+006h),000h		;6a6c   ; dibujo de la animacion
	ret			;6a70

; ----------------------------------------------------------------------
; DATOS dibujos_der: Los dibujos de cada clase hacia la derecha (0 a 0x45)
;   0x6a71..0x6afd  (140 bytes)
DATA_dibujos_der:
	defw 06b8dh,06b91h,06b95h,06b99h,06b9dh,06b9dh,06ba1h,06ba1h	; 6a71
	defw 06ba5h,06ba5h,06ba9h,06badh,06bb1h,06bb5h,06bb9h,06bbdh	; 6a81
	defw 06bbdh,06bc1h,06bc5h,06bc9h,06bc9h,06bcdh,06bd1h,06bd5h	; 6a91
	defw 06bd9h,06bd9h,06bddh,06be1h,06be5h,06be9h,06bedh,06bedh	; 6aa1
	defw 06bf1h,06bf5h,06bf9h,06bfdh,06c01h,06c05h,06c09h,06c0dh	; 6ab1
	defw 06c11h,06c15h,06c19h,06c1dh,06c21h,06c25h,06c29h,06c2dh	; 6ac1
	defw 06bb5h,06bb5h,06bb5h,06bb5h,06bb5h,06bb5h,06bb5h,06bb5h	; 6ad1
	defw 06bb5h,06bb5h,06bb5h,06bb5h,06bb5h,06bb5h,06bb5h,06bb5h	; 6ae1
	defw 06c15h,06c15h,06c15h,06bb5h,06bb5h,06c15h	; 6af1

; ----------------------------------------------------------------------
; DATOS dibujos_izq: Hacia la izquierda
;   0x6afd..0x6b89  (140 bytes)
DATA_dibujos_izq:
	defw 06b8dh,06b91h,06b95h,06c31h,06c35h,06c35h,06ba1h,06ba1h	; 6afd
	defw 06c39h,06c39h,06ba9h,06badh,06c3dh,06bb5h,06c41h,06bbdh	; 6b0d
	defw 06bbdh,06bc1h,06bc5h,06bc9h,06bc9h,06c45h,06bd1h,06bd5h	; 6b1d
	defw 06bd9h,06bd9h,06bddh,06c49h,06be5h,06be9h,06c4dh,06c4dh	; 6b2d
	defw 06c51h,06bf5h,06bf9h,06bfdh,06c55h,06c05h,06c09h,06c0dh	; 6b3d
	defw 06c11h,06c15h,06c59h,06c1dh,06c5dh,06c25h,06c29h,06c2dh	; 6b4d
	defw 06bb5h,06bb5h,06bb5h,06bb5h,06bb5h,06bb5h,06bb5h,06bb5h	; 6b5d
	defw 06bb5h,06bb5h,06bb5h,06bb5h,06bb5h,06bb5h,06bb5h,06bb5h	; 6b6d
	defw 06c15h,06c15h,06c15h,06c15h,06c15h,06c15h	; 6b7d

; ----------------------------------------------------------------------
; DATOS dibujos_estallido: El estallido
;   0x6b89..0x6b8d  (4 bytes)
DATA_dibujos_estallido:
	defb 050h,054h,058h,058h	; 6b89

; ----------------------------------------------------------------------
; DATOS dibujos_lista: Los patrones, de cuatro en cuatro
;   0x6b8d..0x6c61  (212 bytes)
DATA_dibujos_lista:
	defb 02ch,030h,034h,030h	; 6b8d
	defb 038h,03ch,040h,03ch	; 6b91
	defb 044h,048h,04ch,048h	; 6b95
	defb 080h,084h,088h,08ch	; 6b99
	defb 090h,094h,098h,09ch	; 6b9d
	defb 0b0h,0b4h,0b0h,0b4h	; 6ba1
	defb 0a8h,0ach,0a8h,0ach	; 6ba5
	defb 0b8h,0b8h,0bch,0bch	; 6ba9
	defb 060h,064h,068h,06ch	; 6bad
	defb 098h,09ch,098h,09ch	; 6bb1
	defb 0a0h,0a4h,0a0h,0a4h	; 6bb5
	defb 090h,094h,090h,094h	; 6bb9
	defb 080h,084h,088h,08ch	; 6bbd
	defb 078h,07ch,078h,07ch	; 6bc1
	defb 088h,08ch,088h,08ch	; 6bc5
	defb 068h,06ch,070h,074h	; 6bc9
	defb 080h,084h,080h,084h	; 6bcd
	defb 090h,094h,090h,094h	; 6bd1
	defb 090h,094h,090h,094h	; 6bd5
	defb 060h,064h,068h,06ch	; 6bd9
	defb 080h,084h,088h,08ch	; 6bdd
	defb 074h,074h,074h,074h	; 6be1
	defb 098h,09ch,098h,09ch	; 6be5
	defb 0a0h,0a4h,0a8h,0ach	; 6be9
	defb 080h,084h,088h,08ch	; 6bed
	defb 090h,094h,090h,094h	; 6bf1
	defb 078h,07ch,078h,07ch	; 6bf5
	defb 098h,09ch,098h,09ch	; 6bf9
	defb 068h,06ch,070h,074h	; 6bfd
	defb 080h,084h,080h,084h	; 6c01
	defb 088h,08ch,090h,094h	; 6c05
	defb 098h,09ch,098h,09ch	; 6c09
	defb 078h,07ch,078h,07ch	; 6c0d
	defb 070h,074h,070h,074h	; 6c11
	defb 090h,094h,090h,094h	; 6c15
	defb 088h,08ch,088h,08ch	; 6c19
	defb 078h,07ch,078h,07ch	; 6c1d
	defb 080h,084h,080h,084h	; 6c21
	defb 078h,07ch,078h,07ch	; 6c25
	defb 020h,020h,020h,020h	; 6c29
	defb 024h,024h,024h,024h	; 6c2d
	defb 060h,064h,068h,06ch	; 6c31
	defb 070h,074h,078h,07ch	; 6c35
	defb 0a0h,0a4h,0a0h,0a4h	; 6c39
	defb 078h,07ch,078h,07ch	; 6c3d
	defb 070h,074h,070h,074h	; 6c41
	defb 060h,064h,060h,064h	; 6c45
	defb 07ch,07ch,07ch,07ch	; 6c49
	defb 060h,064h,068h,06ch	; 6c4d
	defb 070h,074h,070h,074h	; 6c51
	defb 060h,064h,060h,064h	; 6c55
	defb 068h,06ch,068h,06ch	; 6c59
	defb 060h,064h,060h,064h	; 6c5d

; ======================================================================
; CODIGO 0x6c61..0x6c97  (54 bytes)
; ======================================================================


color_enemigo:		; El color
	ld a,(ix+000h)		;6c61   ; 0 libre, 1 vivo, 2 estallando
	cp 000h		;6c64
	ret z			;6c66
	cp 002h		;6c67
	jp nz,color_clase		;6c69   ; el estallido, segun la ronda
	ld a,(0e213h)		;6c6c   ; ronda (0 a 7)
	ld l,a			;6c6f
	ld h,000h		;6c70
	add hl,hl			;6c72
	ld de,06c97h		;6c73   ; Uno por ronda
	add hl,de			;6c76
	ld e,(hl)			;6c77
	inc hl			;6c78
	ld d,(hl)			;6c79   ; DE = la entrada de la tabla
	ld l,(ix+006h)		;6c7a   ; dibujo de la animacion
	ld h,000h		;6c7d
	add hl,de			;6c7f
	ld a,(hl)			;6c80   ; y segun el dibujo
	ld (iy+003h),a		;6c81   ; color
	ret			;6c84
color_clase:		; El de su clase
	ld a,(ix+001h)		;6c85   ; clase (0 a 2, monedas; 2E y 2F, globos)
	cp 003h		;6c88
	ret c			;6c8a   ; las monedas ya lo tienen
	ld l,a			;6c8b
	ld h,000h		;6c8c
	ld de,06cc7h		;6c8e   ; El color de cada clase
	add hl,de			;6c91
	ld a,(hl)			;6c92   ; lo que dice la tabla
	ld (iy+003h),a		;6c93   ; color
	ret			;6c96

; ----------------------------------------------------------------------
; DATOS colores_estallido_dir: Uno por ronda
;   0x6c97..0x6ca7  (16 bytes)
DATA_colores_estallido_dir:
	defw 06ca7h,06cabh,06cafh,06cb3h,06cb7h,06cbbh,06cbfh,06cc3h	; 6c97

; ----------------------------------------------------------------------
; DATOS colores_estallido: Tres dibujos y uno que no se ve
;   0x6ca7..0x6cc7  (32 bytes)
DATA_colores_estallido:
	defb 00eh,00eh,00eh,000h	; 6ca7
	defb 00bh,00bh,00bh,000h	; 6cab
	defb 007h,007h,007h,000h	; 6caf
	defb 00bh,00bh,00bh,000h	; 6cb3
	defb 00bh,00bh,00bh,000h	; 6cb7
	defb 009h,009h,009h,000h	; 6cbb
	defb 00eh,00eh,00eh,000h	; 6cbf
	defb 00eh,00eh,00eh,000h	; 6cc3

; ----------------------------------------------------------------------
; DATOS colores_enemigo: El color de cada clase (0 a 0x45)
;   0x6cc7..0x6d0d  (70 bytes)
DATA_colores_enemigo:
	defb 009h,009h,009h,005h,005h,005h,009h,009h,009h,009h,00ch,00bh,004h,00bh,00ah,002h	; 6cc7  ................
	defb 002h,007h,002h,009h,009h,005h,004h,008h,009h,009h,00fh,00ah,00ah,00eh,005h,005h	; 6cd7  ................
	defb 00ah,00ch,009h,00dh,009h,002h,009h,009h,00bh,00fh,00ah,00dh,00eh,009h,006h,00ah	; 6ce7  ................
	defb 00bh,00bh,00bh,00bh,00bh,00bh,00bh,00bh,00bh,00bh,00bh,00bh,00bh,00bh,00bh,00bh	; 6cf7  ................
	defb 00fh,00fh,00fh,00bh,00bh,00bh	; 6d07

; ======================================================================
; CODIGO 0x6d0d..0x6de2  (213 bytes)
; ======================================================================


choque_disparos:		; Busca un disparo o bomba dentro del enemigo
	ld (0ebbch),ix		;6d0d   ; ficha del enemigo que se mira
	ld (0ebbeh),iy		;6d11   ; sprite del enemigo que se mira
	ld ix,0eae0h		;6d15   ; una ficha antes de las bombas
	ld iy,0e4a3h		;6d19   ; sprite 1
	ld b,009h		;6d1d   ; dos bombas y siete disparos
choque_otro:		; El siguiente
	dec b			;6d1f
	ld a,b			;6d20
	cp 0ffh		;6d21
	ret z			;6d23
	ld de,00010h		;6d24
	add ix,de		;6d27
	ld de,00004h		;6d29
	add iy,de		;6d2c
	ld a,(ix+000h)		;6d2e   ; disparo: 0 libre, 1 en vuelo, 2 a borrar
	cp 000h		;6d31
	jp z,choque_otro		;6d33   ; libre
	ld a,(ix+001h)		;6d36   ; que disparo es (para el danio)
	cp 003h		;6d39
	ret z			;6d3b   ; la bomba inteligente no choca: ya los mata a todos
	ld l,(ix+001h)		;6d3c   ; que disparo es (para el danio)
	ld h,000h		;6d3f
	add hl,hl			;6d41
	ld de,06debh		;6d42   ; Medio alto y medio ancho de cada disparo
	add hl,de			;6d45
	ld a,(hl)			;6d46   ; medio alto de ese disparo
	ld (0ebc0h),a		;6d47   ; caja del choque: y menor
	ld (0ebc1h),a		;6d4a   ; caja del choque: y mayor
	inc hl			;6d4d
	ld a,(hl)			;6d4e   ; medio ancho
	ld (0ebc2h),a		;6d4f   ; caja del choque: x menor
	ld (0ebc3h),a		;6d52   ; caja del choque: x mayor
	ld hl,0ebc0h		;6d55   ; caja del choque: y menor
	ld a,(iy+000h)		;6d58   ; y
	sub 008h		;6d5b
	sub (hl)			;6d5d
	ld (hl),a			;6d5e
	ld hl,0ebc1h		;6d5f   ; caja del choque: y mayor
	ld a,(iy+000h)		;6d62   ; la caja: el disparo, con 8 puntos y su tamano a cada lado
	add a,008h		;6d65
	add a,(hl)			;6d67
	ld (hl),a			;6d68
	ld hl,0ebc2h		;6d69   ; caja del choque: x menor
	ld a,(iy+001h)		;6d6c   ; x
	sub 008h		;6d6f
	sub (hl)			;6d71
	ld (hl),a			;6d72
	ld hl,0ebc3h		;6d73   ; caja del choque: x mayor
	ld a,(iy+001h)		;6d76   ; x
	add a,008h		;6d79
	add a,(hl)			;6d7b
	ld (hl),a			;6d7c
	ld de,(0ebbeh)		;6d7d   ; sprite del enemigo que se mira
	ld hl,0ebc0h		;6d81   ; caja del choque: y menor
	ld a,(de)			;6d84
	cp (hl)			;6d85
	jp c,choque_otro		;6d86   ; por encima
	ld hl,0ebc1h		;6d89   ; caja del choque: y mayor
	ld a,(de)			;6d8c
	cp (hl)			;6d8d
	jp nc,choque_otro		;6d8e   ; por debajo
	inc de			;6d91
	ld hl,0ebc2h		;6d92   ; caja del choque: x menor
	ld a,(de)			;6d95
	cp (hl)			;6d96
	jp c,choque_otro		;6d97   ; por la izquierda
	ld hl,0ebc3h		;6d9a   ; caja del choque: x mayor
	ld a,(de)			;6d9d
	cp (hl)			;6d9e
	jp nc,choque_otro		;6d9f   ; por la derecha
	ld l,(ix+001h)		;6da2   ; que disparo es (para el danio)
	ld h,000h		;6da5
	ld de,06de2h		;6da7   ; 2
	add hl,de			;6daa
	ld a,(hl)			;6dab   ; unos disparos siguen y otros se gastan
	ld (ix+000h),a		;6dac   ; disparo: 0 libre, 1 en vuelo, 2 a borrar
	ld ix,(0ebbch)		;6daf   ; ficha del enemigo que se mira
	ld iy,(0ebbeh)		;6db3   ; sprite del enemigo que se mira
	ld a,(ix+000h)		;6db7   ; 0 libre, 1 vivo, 2 estallando
	cp 002h		;6dba
	ret z			;6dbc   ; ya estallaba
	ld a,(ix+001h)		;6dbd   ; clase (0 a 2, monedas; 2E y 2F, globos)
	cp 003h		;6dc0
	ret c			;6dc2   ; las monedas no estallan
	cp 02eh		;6dc3
	ret z			;6dc5   ; ni el globo de la tienda
	cp 02fh		;6dc6
	ret z			;6dc8   ; ni el de las piezas
	ld a,013h		;6dc9   ; sonido 0x13
	call suena		;6dcb   ; suena: Toca el sonido A guardando los registros
	call enemigo_cae		;6dce   ; sus puntos
	ld (ix+000h),002h		;6dd1   ; a estallar
	ld (ix+005h),002h		;6dd5   ; estado
	ld (ix+006h),000h		;6dd9   ; dibujo de la animacion
	ld (ix+007h),000h		;6ddd   ; cuadros del dibujo
	ret			;6de1

; ----------------------------------------------------------------------
; DATOS disparo_tras_choque: 2: se gasta; 1: sigue (bomba de fuego y pesada)
;   0x6de2..0x6deb  (9 bytes)
DATA_disparo_tras_choque:
	defb 002h,002h,001h,002h,001h,002h,002h,002h,002h	; 6de2  .........

; ----------------------------------------------------------------------
; DATOS disparo_caja: Medio alto y medio ancho de cada disparo
;   0x6deb..0x6dfd  (18 bytes)
DATA_disparo_caja:
	defb 003h,008h	; 6deb
	defb 003h,008h	; 6ded
	defb 003h,008h	; 6def
	defb 003h,008h	; 6df1
	defb 005h,00ah	; 6df3
	defb 006h,005h	; 6df5
	defb 00fh,00ah	; 6df7
	defb 004h,008h	; 6df9
	defb 004h,004h	; 6dfb

; ======================================================================
; CODIGO 0x6dfd..0x6e8c  (143 bytes)
; ======================================================================


moneda_empieza:		; La altura se lleva a una banda de 16 y con ella se elige como cae
	ld a,(iy+000h)		;6dfd   ; y
moneda_banda:		; Cuantas bandas
	sub 010h		;6e00
	inc (ix+008h)		;6e02   ; banda de altura en que cayo
	jr nc,moneda_banda		;6e05   ; Cuantas bandas
	ld l,(ix+008h)		;6e07   ; banda de altura en que cayo
	ld h,000h		;6e0a
	ld de,06e8ch		;6e0c   ; Las doce bandas de altura
	add hl,de			;6e0f
	ld a,(hl)			;6e10   ; la altura exacta de la banda
	ld (iy+000h),a		;6e11   ; y
	ld a,(0e527h)		;6e14   ; 1: esta el jefe
	or a			;6e17
	jp nz,moneda_jefe_clase		;6e18   ; con el jefe, de la lista
	ld a,(0e213h)		;6e1b   ; ronda (0 a 7)
	ld l,a			;6e1e
	ld h,000h		;6e1f
	ld a,(ix+019h)		;6e21   ; salio de una base
	or a			;6e24
	jp nz,moneda_base_clase		;6e25   ; de una base
	ld de,06e98h		;6e28   ; Que moneda dejan los enemigos en cada ronda
	add hl,de			;6e2b
	ld a,(hl)			;6e2c   ; de un enemigo
	ld (ix+001h),a		;6e2d   ; clase (0 a 2, monedas; 2E y 2F, globos)
	jp moneda_dibujo		;6e30
moneda_base_clase:		; La de las bases
	ld de,06ef9h		;6e33   ; Que moneda dejan las bases en cada ronda
	add hl,de			;6e36
	ld a,(hl)			;6e37   ; lo que dice la tabla
	ld (ix+001h),a		;6e38   ; clase (0 a 2, monedas; 2E y 2F, globos)
	jp moneda_dibujo		;6e3b
moneda_jefe_clase:		; Las del jefe: de tres en tres por una lista de 16
	ld a,(0e213h)		;6e3e   ; ronda (0 a 7)
	ld l,a			;6e41
	ld h,000h		;6e42
	add hl,hl			;6e44
	ld de,06eabh		;6e45   ; La lista del jefe de cada ronda
	add hl,de			;6e48
	ld e,(hl)			;6e49
	inc hl			;6e4a
	ld d,(hl)			;6e4b   ; DE = la entrada de la tabla
	ld a,(0ebc4h)		;6e4c   ; turno de las monedas del jefe
	add a,003h		;6e4f
	and 00fh		;6e51
	ld (0ebc4h),a		;6e53   ; turno de las monedas del jefe
	ld l,a			;6e56
	ld h,000h		;6e57
	add hl,de			;6e59
	ld a,(hl)			;6e5a   ; lo que dice la tabla
	ld (ix+001h),a		;6e5b   ; clase (0 a 2, monedas; 2E y 2F, globos)
moneda_dibujo:		; Dibujo y color; el dibujo lo pone encima 0x6A1E, y esta tabla los lleva al reves
	ld l,a			;6e5e
	ld h,000h		;6e5f
	ld de,06ea8h		;6e61   ; Los tres dibujos de moneda, en el orden contrario al de las clases
	add hl,de			;6e64
	ld a,(hl)			;6e65   ; lo que dice la tabla
	ld (iy+002h),a		;6e66   ; patron
	ld a,(0e213h)		;6e69   ; ronda (0 a 7)
	ld l,a			;6e6c
	ld h,000h		;6e6d
	ld de,06ea0h		;6e6f   ; Color de las monedas en cada ronda
	add hl,de			;6e72
	ld a,(hl)			;6e73   ; lo que dice la tabla
	ld (iy+003h),a		;6e74   ; color
	inc (ix+005h)		;6e77   ; estado 4
	ld (ix+003h),001h		;6e7a   ; va con el decorado
	ret			;6e7e
moneda_dura:		; 240 vueltas
	inc (ix+009h)		;6e7f   ; cuadros de la moneda
	ld a,(ix+009h)		;6e82   ; cuadros de la moneda
	cp 0f0h		;6e85
	ret nz			;6e87
	inc (ix+005h)		;6e88   ; estado
	ret			;6e8b

; ----------------------------------------------------------------------
; DATOS moneda_y: Las doce bandas de altura
;   0x6e8c..0x6e98  (12 bytes)
DATA_moneda_y:
	defb 000h,000h,00fh,01fh,02fh,03fh,04fh,05fh,06fh,07fh,08fh,09fh	; 6e8c  ..../?O_o...

; ----------------------------------------------------------------------
; DATOS moneda_enemigo: Que moneda dejan los enemigos en cada ronda: 0 grande,
;   1 mediana, 2 pequenia
;   0x6e98..0x6ea0  (8 bytes)
DATA_moneda_enemigo:
	defb 002h,002h,001h,001h,001h,001h,001h,000h	; 6e98  ........

; ----------------------------------------------------------------------
; DATOS moneda_color: Color de las monedas en cada ronda
;   0x6ea0..0x6ea8  (8 bytes)
DATA_moneda_color:
	defb 009h,00ah,007h,00ah,00ah,009h,009h,009h	; 6ea0  ........

; ----------------------------------------------------------------------
; DATOS moneda_patron: Los tres dibujos de moneda, en el orden contrario al de
;   las clases
;   0x6ea8..0x6eab  (3 bytes)
DATA_moneda_patron:
	defb 044h,038h,02ch	; 6ea8

; ----------------------------------------------------------------------
; DATOS moneda_jefe_dir: La lista del jefe de cada ronda
;   0x6eab..0x6eb9  (14 bytes)
DATA_moneda_jefe_dir:
	defw 06eb9h,06eb9h,06ec9h,06ec9h,06ed9h,06ed9h,06ee9h	; 6eab

; ----------------------------------------------------------------------
; DATOS moneda_jefe_lista: Cuatro listas de 16 clases
;   0x6eb9..0x6ef9  (64 bytes)
DATA_moneda_jefe_lista:
	defb 001h,001h,001h,001h,001h,001h,002h,002h,001h,001h,001h,001h,001h,001h,002h,002h	; 6eb9  ................
	defb 001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h	; 6ec9  ................
	defb 001h,001h,001h,001h,001h,001h,000h,000h,001h,001h,001h,001h,001h,001h,000h,000h	; 6ed9  ................
	defb 001h,001h,001h,001h,000h,000h,000h,000h,001h,001h,001h,001h,000h,000h,000h,000h	; 6ee9  ................

; ----------------------------------------------------------------------
; DATOS moneda_base: Que moneda dejan las bases en cada ronda
;   0x6ef9..0x6f00  (7 bytes)
DATA_moneda_base:
	defb 001h,001h,001h,001h,000h,000h,000h	; 6ef9

; ======================================================================
; CODIGO 0x6f00..0x70ce  (462 bytes)
; ======================================================================


ruta_paso:		; Un paso de la ruta; las monedas toman prestada la clase 0x32 mas su banda
	ld a,(ix+001h)		;6f00   ; clase (0 a 2, monedas; 2E y 2F, globos)
	cp 003h		;6f03
	jp nc,ruta_mira		;6f05   ; los enemigos, la suya
	ld (ix+010h),a		;6f08   ; clase de verdad de la moneda
	ld (ix+011h),001h		;6f0b   ; la clase esta prestada
	ld a,(ix+008h)		;6f0f   ; banda de altura en que cayo
	add a,032h		;6f12
	ld (ix+001h),a		;6f14   ; clase (0 a 2, monedas; 2E y 2F, globos)
ruta_mira:		; Ya tiene ruta?
	ld a,(ix+00ah)		;6f17   ; ya tiene ruta
	cp 000h		;6f1a
	jp nz,ruta_cuenta		;6f1c   ; Cuadros del tramo
	ld a,001h		;6f1f
	ld (ix+00ah),a		;6f21   ; ya tiene ruta
	call ruta_duracion		;6f24   ; ruta_duracion: Lo que dura el tramo
	jr ruta_suma		;6f27
ruta_cuenta:		; Cuadros del tramo
	ld a,(ix+00bh)		;6f29   ; cuadros del tramo
	add a,001h		;6f2c
	ld (ix+00bh),a		;6f2e   ; cuadros del tramo
	ld b,a			;6f31
	ld a,(ix+00ch)		;6f32   ; lo que dura el tramo
	cp b			;6f35
	jr nc,ruta_suma		;6f36   ; sigue en el tramo
	ld a,(ix+00dh)		;6f38   ; tramo de la ruta
	add a,001h		;6f3b   ; el tramo siguiente
	ld (ix+00dh),a		;6f3d   ; tramo de la ruta
	ld a,000h		;6f40
	ld (ix+00bh),a		;6f42   ; cuadros del tramo
	call ruta_duracion		;6f45   ; ruta_duracion: Lo que dura el tramo
ruta_suma:		; El (dy, dx) del tramo
	ld a,(ix+002h)		;6f48   ; sentido
	ld hl,07d62h		;6f4b   ; segun el sentido
	ld e,a			;6f4e
	ld d,000h		;6f4f
	sla e		;6f51
	add hl,de			;6f53
	ld e,(hl)			;6f54
	inc hl			;6f55
	ld d,(hl)			;6f56   ; DE = la entrada de la tabla
	ld a,(ix+001h)		;6f57   ; segun la clase
	ld l,a			;6f5a
	ld h,000h		;6f5b
	add hl,hl			;6f5d
	add hl,de			;6f5e
	ld e,(hl)			;6f5f
	inc hl			;6f60
	ld d,(hl)			;6f61   ; DE = la entrada de la tabla
	ld a,(ix+00dh)		;6f62   ; segun el tramo
	ld l,a			;6f65
	ld h,000h		;6f66
	add hl,hl			;6f68
	add hl,de			;6f69
	ld e,(hl)			;6f6a
	inc hl			;6f6b
	ld d,(hl)			;6f6c   ; DE = la entrada de la tabla
	ld a,(iy+000h)		;6f6d   ; y
	add a,e			;6f70
	cp 00fh		;6f71   ; por arriba
	jp c,ruta_fuera		;6f73   ; Se ha salido
	cp 0b7h		;6f76   ; por abajo
	jp nc,ruta_fuera		;6f78   ; Se ha salido
	ld (iy+000h),a		;6f7b   ; y
	ld a,(iy+001h)		;6f7e   ; x
	add a,d			;6f81
	cp 0f8h		;6f82   ; por un lado
	jp nc,ruta_fuera		;6f84   ; Se ha salido
	ld (iy+001h),a		;6f87   ; x
	ld a,(ix+011h)		;6f8a   ; la clase esta prestada
	or a			;6f8d   ; las monedas recuperan su clase
	jr z,ruta_fin		;6f8e   ; Ya
	ld (ix+011h),000h		;6f90   ; la clase esta prestada
	ld a,(ix+010h)		;6f94   ; clase de verdad de la moneda
	ld (ix+001h),a		;6f97   ; clase (0 a 2, monedas; 2E y 2F, globos)
ruta_fin:		; Ya
	ret			;6f9a
ruta_fuera:		; Se ha salido: se quita
	call enemigo_se_va		;6f9b   ; si era de una base, uno menos
	ld a,005h		;6f9e
	ld (ix+005h),a		;6fa0   ; estado
	ret			;6fa3
ruta_duracion:		; Lo que dura el tramo; un 0 da la vuelta y sigue
	ld a,(ix+001h)		;6fa4   ; clase (0 a 2, monedas; 2E y 2F, globos)
	ld e,a			;6fa7
	ld d,000h		;6fa8
	sla e		;6faa
	ld hl,07e72h		;6fac   ; 67 punteros
	add hl,de			;6faf
	ld e,(hl)			;6fb0
	inc hl			;6fb1
	ld d,(hl)			;6fb2   ; DE = la entrada de la tabla
	ld a,(ix+00dh)		;6fb3   ; tramo de la ruta
	ld l,a			;6fb6
	ld h,000h		;6fb7
	add hl,de			;6fb9
	ld a,(hl)			;6fba   ; lo que dice la tabla
	cp 000h		;6fbb
	jr nz,ruta_duracion_pon		;6fbd   ; Apuntada
	inc hl			;6fbf
	ld (ix+00bh),000h		;6fc0   ; cuadros del tramo
	inc (ix+00dh)		;6fc4   ; tramo de la ruta
	ld a,(ix+002h)		;6fc7   ; sentido
	inc a			;6fca   ; el otro sentido
	and 001h		;6fcb
	ld (ix+002h),a		;6fcd   ; sentido
	ld a,(hl)			;6fd0
ruta_duracion_pon:		; Apuntada
	ld (ix+00ch),a		;6fd1   ; lo que dura el tramo
	ret			;6fd4
enemigo_cae:		; Puntos o dinero, y uno menos si salio de una base
	ld a,(ix+001h)		;6fd5   ; clase (0 a 2, monedas; 2E y 2F, globos)
	cp 003h		;6fd8   ; las siete clases que salen de las bases, una por ronda
	jr z,base_enemigo_menos		;6fda   ; Uno menos, sin bajar de cero
	cp 00bh		;6fdc
	jr z,base_enemigo_menos		;6fde   ; Uno menos, sin bajar de cero
	cp 011h		;6fe0
	jr z,base_enemigo_menos		;6fe2   ; Uno menos, sin bajar de cero
	cp 017h		;6fe4
	jr z,base_enemigo_menos		;6fe6   ; Uno menos, sin bajar de cero
	cp 01dh		;6fe8
	jr z,base_enemigo_menos		;6fea   ; Uno menos, sin bajar de cero
	cp 023h		;6fec
	jr z,base_enemigo_menos		;6fee   ; Uno menos, sin bajar de cero
	cp 028h		;6ff0
	jr z,base_enemigo_menos		;6ff2   ; Uno menos, sin bajar de cero
	cp 02eh		;6ff4   ; el globo de la tienda
	jr z,globo_cogido		;6ff6   ; Ya puede salir otro
	cp 02fh		;6ff8   ; el de las piezas
	jr z,globo_cogido		;6ffa   ; Ya puede salir otro
	jr enemigo_premio		;6ffc
base_enemigo_menos:		; Uno menos, sin bajar de cero
	ld a,(0ebb4h)		;6ffe   ; enemigos de base vivos
	dec a			;7001
	cp 0ffh		;7002
	jr nz,base_enemigo_pon		;7004   ; Apuntado
	ld a,000h		;7006
base_enemigo_pon:		; Apuntado
	ld (0ebb4h),a		;7008   ; enemigos de base vivos
enemigo_premio:		; Un enemigo, 100 puntos
	ld a,(ix+001h)		;700b   ; clase (0 a 2, monedas; 2E y 2F, globos)
	cp 003h		;700e
	jp c,moneda_premio		;7010   ; Una moneda, su valor
	ld a,002h		;7013
	call suma_puntos		;7015   ; suma_puntos: Suma a los puntos la cantidad A de la tabla, y al record si se pasa
	ret			;7018
moneda_premio:		; Una moneda, su valor
	ld c,000h		;7019
	call cobra		;701b   ; cobra: Lo que vale la moneda que se ha cogido
	ret			;701e
globo_cogido:		; Ya puede salir otro
	xor a			;701f
	ld (0e2ebh),a		;7020   ; hay un globo volando
	ret			;7023
enemigo_se_va:		; Al salirse: la misma cuenta, sin premio
	ld a,(ix+001h)		;7024   ; clase (0 a 2, monedas; 2E y 2F, globos)
	cp 003h		;7027
	jr z,se_va_base		;7029   ; Uno menos
	cp 00bh		;702b
	jr z,se_va_base		;702d   ; Uno menos
	cp 0aah		;702f   ; 0xAA en vez de 0x11: los de la ronda 3 no se descuentan al salirse
	jr z,se_va_base		;7031   ; Uno menos
	cp 017h		;7033
	jr z,se_va_base		;7035   ; Uno menos
	cp 01dh		;7037
	jr z,se_va_base		;7039   ; Uno menos
	cp 023h		;703b
	jr z,se_va_base		;703d   ; Uno menos
	cp 028h		;703f
	jr z,se_va_base		;7041   ; Uno menos
	cp 02eh		;7043
	jr z,se_va_globo		;7045   ; Ya puede salir otro
	cp 02fh		;7047
	jr z,se_va_globo		;7049   ; Ya puede salir otro
	ret			;704b
se_va_base:		; Uno menos
	ld a,(0ebb4h)		;704c   ; enemigos de base vivos
	dec a			;704f
	cp 0ffh		;7050
	jr nz,se_va_pon		;7052   ; Apuntado
	ld a,000h		;7054
se_va_pon:		; Apuntado
	ld (0ebb4h),a		;7056   ; enemigos de base vivos
	ret			;7059
se_va_globo:		; Ya puede salir otro
	xor a			;705a
	ld (0e2ebh),a		;705b   ; hay un globo volando
	ret			;705e

; ----------------------------------------------------------------------
; ===== LAS BALAS ENEMIGAS =====
; ----------------------------------------------------------------------
dispara_enemigo:		; Los que disparan lo hacen una vez, nada mas salir
	ld a,(ix+000h)		;705f   ; 0 libre, 1 vivo, 2 estallando
	cp 001h		;7062
	ret nz			;7064   ; solo los vivos
	ld a,(ix+001h)		;7065   ; clase (0 a 2, monedas; 2E y 2F, globos)
	cp 003h		;7068
	ret c			;706a   ; las monedas no
	ld a,(ix+004h)		;706b   ; dispara: 1 le toca, 2 ya lo ha hecho
	cp 001h		;706e
	ret nz			;7070   ; no le toca
	ld (ix+004h),002h		;7071   ; ya ha disparado
	ld a,(iy+000h)		;7075   ; y
	ld (0ebd3h),a		;7078   ; y de quien dispara
	ld a,(iy+001h)		;707b   ; x
	ld (0ebd4h),a		;707e   ; x de quien dispara
	push ix		;7081
	push iy		;7083
	call bala_nueva		;7085   ; bala_nueva: Primera de las seis libre
	pop iy		;7088
	pop ix		;708a
	ret			;708c
bala_nueva:		; Primera de las seis libre
	ld b,006h		;708d
	ld ix,0eb80h		;708f   ; balas enemigas (6 de 8)
	ld iy,0e507h		;7093   ; sprite 26: las balas enemigas
bala_hueco:		; Esta libre?
	ld a,(ix+000h)		;7097   ; bala en vuelo
	or a			;709a
	jr nz,bala_hueco_otra		;709b   ; La siguiente
	ld (ix+000h),001h		;709d   ; bala en vuelo
	ld a,(0ebd3h)		;70a1   ; y de quien dispara
	ld (iy+000h),a		;70a4   ; y
	ld a,(0ebd4h)		;70a7   ; x de quien dispara
	ld (iy+001h),a		;70aa   ; x
	ld (iy+002h),01ch		;70ad   ; dibujo 0x1C
	ld a,(0e213h)		;70b1   ; ronda (0 a 7)
	ld l,a			;70b4
	ld h,000h		;70b5
	ld de,070ceh		;70b7   ; El color en cada ronda
	add hl,de			;70ba
	ld a,(hl)			;70bb   ; el color de la ronda
	ld (iy+003h),a		;70bc   ; color
	jr L_70CD		;70bf
bala_hueco_otra:		; La siguiente
	ld de,00008h		;70c1
	add ix,de		;70c4
	ld de,00004h		;70c6
	add iy,de		;70c9
	djnz bala_hueco		;70cb
L_70CD:
	ret			;70cd

; ----------------------------------------------------------------------
; DATOS bala_color: El color en cada ronda
;   0x70ce..0x70d5  (7 bytes)
DATA_bala_color:
	defb 006h,006h,00dh,00dh,006h,006h,006h	; 70ce

; ======================================================================
; CODIGO 0x70d5..0x7154  (127 bytes)
; ======================================================================


balas:		; Un paso de las seis
	ld b,006h		;70d5
	ld ix,0eb80h		;70d7   ; balas enemigas (6 de 8)
	ld iy,0e507h		;70db   ; sprite 26: las balas enemigas
bala:		; Apunta a la nave al salir y ya no cambia
	ld a,(ix+000h)		;70df   ; bala en vuelo
	or a			;70e2
	jp z,bala_sigue		;70e3   ; bala_sigue: La siguiente
	ld a,(ix+001h)		;70e6   ; direccion ya calculada
	or a			;70e9
	jp nz,bala_vuela		;70ea   ; Le da a la nave?
	ld (ix+001h),001h		;70ed   ; direccion ya calculada
	ld h,(iy+000h)		;70f1   ; y
	ld l,(iy+001h)		;70f4   ; x
	push ix		;70f7
	push bc			;70f9
	call direccion_a_la_nave		;70fa   ; hacia la nave: una de 16
	pop bc			;70fd
	pop ix		;70fe
	ld (ix+007h),a		;7100   ; direccion (0 a 15)
bala_vuela:		; Le da a la nave?
	call choque_bala		;7103   ; choque_bala: La bala o el tiro IY contra la nave
	jp c,bala_fuera		;7106   ; Se quita
	ld a,(ix+007h)		;7109   ; direccion (0 a 15)
	ld l,a			;710c
	ld h,000h		;710d
	add hl,hl			;710f
	ld de,07154h		;7110   ; (dy, dx) de su direccion
	add hl,de			;7113
	ld a,(hl)			;7114   ; lo que dice la tabla
	add a,(iy+000h)		;7115   ; y
	ld (iy+000h),a		;7118   ; y
	inc hl			;711b
	ld a,(hl)			;711c
	add a,(iy+001h)		;711d   ; x
	ld (iy+001h),a		;7120   ; x
	cp 0f8h		;7123   ; por los lados
	jr nc,bala_fuera		;7125   ; Se quita
	ld a,(iy+000h)		;7127   ; y
	cp 00fh		;712a   ; por arriba
	jr c,bala_fuera		;712c   ; Se quita
	cp 0beh		;712e   ; por abajo
	jr nc,bala_fuera		;7130   ; Se quita
	jp bala_sigue		;7132
bala_fuera:		; Se quita
	ld (ix+000h),000h		;7135   ; bala en vuelo
	ld (ix+001h),000h		;7139   ; direccion ya calculada
	ld (ix+007h),000h		;713d   ; direccion (0 a 15)
	ld (iy+000h),0c0h		;7141   ; y
bala_sigue:		; La siguiente
	ld de,00008h		;7145
	add ix,de		;7148
	ld de,00004h		;714a
	add iy,de		;714d
	dec b			;714f
	jp nz,bala		;7150   ; bala: Apunta a la nave al salir y ya no cambia
	ret			;7153

; ----------------------------------------------------------------------
; DATOS bala_paso: (dy, dx) de las 16 direcciones
;   0x7154..0x7174  (32 bytes)
DATA_bala_paso:
	defb 0fdh,000h	; 7154
	defb 0fdh,001h	; 7156
	defb 0feh,002h	; 7158
	defb 0ffh,003h	; 715a
	defb 000h,003h	; 715c
	defb 001h,003h	; 715e
	defb 002h,002h	; 7160
	defb 003h,001h	; 7162
	defb 003h,000h	; 7164
	defb 003h,0ffh	; 7166
	defb 002h,0feh	; 7168
	defb 001h,0fdh	; 716a
	defb 000h,0fdh	; 716c
	defb 0ffh,0fdh	; 716e
	defb 0feh,0feh	; 7170
	defb 0fdh,0ffh	; 7172

; ======================================================================
; CODIGO 0x7174..0x7308  (404 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LAS FORMACIONES =====
; ----------------------------------------------------------------------
formacion:		; Cada 180 vueltas, la siguiente de las ocho de la ronda
	ld hl,(0ebb1h)		;7174   ; cuadros desde la formacion
	inc hl			;7177
	ld (0ebb1h),hl		;7178   ; cuadros desde la formacion
	ld de,000b4h		;717b   ; 180
	xor a			;717e
	sbc hl,de		;717f
	ld a,l			;7181
	or h			;7182
	ret nz			;7183
	ld hl,00000h		;7184
	ld (0ebb1h),hl		;7187   ; cuadros desde la formacion
	ld a,(0e213h)		;718a   ; ronda (0 a 7)
	ld l,a			;718d
	ld h,000h		;718e
	add hl,hl			;7190
	add hl,hl			;7191
	add hl,hl			;7192
	add hl,hl			;7193
	ld de,0768ch		;7194   ; Ocho formaciones por cada una de las siete rondas
	add hl,de			;7197   ; 16 bytes por ronda
	ex de,hl			;7198
	ld a,(0ebb0h)		;7199   ; siguiente formacion
	and 007h		;719c   ; las ocho, en rueda
	ld l,a			;719e
	ld h,000h		;719f
	add hl,hl			;71a1
	add hl,de			;71a2
	ld e,(hl)			;71a3
	inc hl			;71a4
	ld d,(hl)			;71a5   ; DE = la entrada de la tabla
	ex de,hl			;71a6
	inc hl			;71a7   ; el primer byte no se mira
	ld a,(hl)			;71a8   ; por donde salen
	ld (0e53eh),a		;71a9   ; contador del bucle
	inc hl			;71ac
	push hl			;71ad
	ld a,(0e521h)		;71ae   ; segun hacia donde mira la nave
	ld c,a			;71b1
	ld l,a			;71b2
	ld h,000h		;71b3
	add hl,hl			;71b5
	ld de,07b6ch		;71b6   ; Las salidas, mirando a la izquierda y a la derecha
	add hl,de			;71b9   ; la lista de salidas de ese lado
	ld e,(hl)			;71ba
	inc hl			;71bb
	ld d,(hl)			;71bc   ; DE = la entrada de la tabla
	ld a,(0e53eh)		;71bd   ; contador del bucle
	ld l,a			;71c0
	ld h,000h		;71c1
	add hl,hl			;71c3
	add hl,de			;71c4
	ld e,(hl)			;71c5
	inc hl			;71c6
	ld d,(hl)			;71c7   ; DE = la entrada de la tabla
	pop hl			;71c8
	ld b,000h		;71c9
	ld a,(0e213h)		;71cb   ; ronda (0 a 7)
	cp 002h		;71ce   ; desde la ronda 3
	jr c,formacion_sentido		;71d0   ; Vienen de frente
	ld b,001h		;71d2   ; disparan
formacion_sentido:		; Vienen de frente
	ld a,c			;71d4
	cpl			;71d5
	and 001h		;71d6
	ld c,a			;71d8
	xor a			;71d9
	ld (0e53eh),a		;71da   ; contador del bucle
	ld (0e53fh),a		;71dd   ; contador del bucle
	ld ix,0e850h		;71e0   ; fichas de enemigos y monedas (20 de 32 bytes)
	ld iy,0e4cbh		;71e4   ; sprite 11: los enemigos
formacion_enemigo:		; Una ficha libre por enemigo
	ld a,(ix+000h)		;71e8   ; 0 libre, 1 vivo, 2 estallando
	or a			;71eb
	jp nz,formacion_hueco		;71ec   ; formacion_hueco: La ficha siguiente
	call limpia_ficha		;71ef   ; limpia_ficha: 32 bytes a cero
	ld (ix+000h),001h		;71f2   ; 0 libre, 1 vivo, 2 estallando
	ld a,(hl)			;71f6
	ld (ix+001h),a		;71f7   ; clase (0 a 2, monedas; 2E y 2F, globos)
	cp 006h		;71fa   ; clase 6: uno a cada lado
	jr z,formacion_dos		;71fc   ; El primero a un lado y el segundo al otro
	cp 012h		;71fe   ; clases 0x12 y 0x21: tres a un lado y tres al otro
	jr z,formacion_tres		;7200   ; Los tres primeros
	cp 021h		;7202
	jr nz,formacion_ficha		;7204   ; Sentido, decorado, disparo y tramo en que empieza
formacion_tres:		; Los tres primeros
	ld c,001h		;7206
	ld a,(0e53fh)		;7208   ; contador del bucle
	cp 003h		;720b
	jr c,formacion_ficha		;720d   ; Sentido, decorado, disparo y tramo en que empieza
	ld c,000h		;720f
	jp formacion_ficha		;7211
formacion_dos:		; El primero a un lado y el segundo al otro
	ld a,(0e53fh)		;7214   ; contador del bucle
	ld c,a			;7217
formacion_ficha:		; Sentido, decorado, disparo y tramo en que empieza
	ld (ix+002h),c		;7218   ; sentido
	inc hl			;721b
	ld a,(hl)			;721c
	ld (ix+003h),a		;721d   ; corre con el decorado
	ld (ix+004h),b		;7220   ; dispara: 1 le toca, 2 ya lo ha hecho
	inc hl			;7223
	ld a,(hl)			;7224
	ld (ix+00dh),a		;7225   ; tramo de la ruta
	inc hl			;7228
	inc hl			;7229   ; el cuarto byte no se mira
	ld a,(de)			;722a   ; su y
	ld (iy+000h),a		;722b   ; y
	inc de			;722e
	ld a,(de)			;722f   ; su x
	ld (iy+001h),a		;7230   ; x
	inc de			;7233
	ld a,(hl)			;7234
	cp 0ffh		;7235   ; 0xFF: no hay mas
	jp z,formacion_fin		;7237   ; La proxima vez, la siguiente
	ld a,(0e53fh)		;723a   ; contador del bucle
	inc a			;723d
	ld (0e53fh),a		;723e   ; contador del bucle
formacion_hueco:		; La ficha siguiente
	push de			;7241
	ld de,00020h		;7242
	add ix,de		;7245
	ld de,00004h		;7247
	add iy,de		;724a
	pop de			;724c
	ld a,(0e53eh)		;724d   ; contador del bucle
	inc a			;7250
	ld (0e53eh),a		;7251   ; contador del bucle
	cp 00eh		;7254   ; catorce fichas
	jp nz,formacion_enemigo		;7256   ; formacion_enemigo: Una ficha libre por enemigo
formacion_fin:		; La proxima vez, la siguiente
	ld hl,0ebb0h		;7259   ; siguiente formacion
	inc (hl)			;725c
	ret			;725d
enemigo_de_base:		; La primera base en pantalla suelta su enemigo: uno cada 60 vueltas y dos como mucho
	ld a,(0ebb4h)		;725e   ; enemigos de base vivos
	cp 002h		;7261
	ret nc			;7263   ; ya hay dos
	ld hl,0ebb5h		;7264   ; cuadros desde el ultimo enemigo de base
	inc (hl)			;7267
	ld a,(hl)			;7268
	cp 03ch		;7269
	ret c			;726b   ; 60 vueltas
	ld (hl),000h		;726c
	ld b,006h		;726e
	ld ix,0e2f1h		;7270   ; las 6 bases (10 bytes cada una)
de_base_busca:		; Una base en pantalla
	ld a,(ix+000h)		;7274   ; base: 0 destruida, 1 en pantalla, 2 fuera
	cp 001h		;7277
	jr nz,de_base_otra		;7279   ; La siguiente
	ld a,(ix+004h)		;727b   ; su y
	ld (0e53fh),a		;727e   ; contador del bucle
	ld a,(ix+005h)		;7281   ; su x
	ld (0e540h),a		;7284   ; contador del bucle
	jp de_base_sale		;7287
de_base_otra:		; La siguiente
	ld de,0000ah		;728a
	add ix,de		;728d
	djnz de_base_busca		;728f
	ret			;7291
de_base_sale:		; Hacia la nave
	ld b,000h		;7292
	ld a,(0e213h)		;7294   ; ronda (0 a 7)
	cp 002h		;7297
	jr c,de_base_sentido		;7299   ; desde la ronda 3
	ld b,001h		;729b   ; dispara
de_base_sentido:		; Segun a que lado esta la nave
	ld e,000h		;729d
	ld a,(0e4a0h)		;729f   ; x de la nave
	ld c,a			;72a2
	ld a,(0e540h)		;72a3   ; contador del bucle
	cp c			;72a6
	jr nc,de_base_ficha		;72a7   ; Busca ficha
	ld e,001h		;72a9
de_base_ficha:		; Busca ficha
	ld c,e			;72ab
	xor a			;72ac
	ld (0e53eh),a		;72ad   ; contador del bucle
	ld ix,0e850h		;72b0   ; fichas de enemigos y monedas (20 de 32 bytes)
	ld iy,0e4cbh		;72b4   ; sprite 11: los enemigos
de_base_hueco:		; Libre?
	ld a,(ix+000h)		;72b8   ; 0 libre, 1 vivo, 2 estallando
	or a			;72bb
	jp nz,de_base_hueco_otra		;72bc   ; La siguiente
	call limpia_ficha		;72bf   ; limpia_ficha: 32 bytes a cero
	ld a,(0e213h)		;72c2   ; ronda (0 a 7)
	ld l,a			;72c5
	ld h,000h		;72c6
	ld de,07308h		;72c8   ; La clase que sale de las bases en cada ronda
	add hl,de			;72cb
	ld a,(hl)			;72cc   ; la clase de la ronda
	ld (ix+000h),001h		;72cd   ; 0 libre, 1 vivo, 2 estallando
	ld (ix+001h),a		;72d1   ; clase (0 a 2, monedas; 2E y 2F, globos)
	ld (ix+002h),c		;72d4   ; sentido
	ld (ix+003h),001h		;72d7   ; va con el decorado
	ld (ix+004h),b		;72db   ; dispara: 1 le toca, 2 ya lo ha hecho
	ld a,(0e53fh)		;72de   ; contador del bucle
	ld (iy+000h),a		;72e1   ; y
	ld a,(0e540h)		;72e4   ; contador del bucle
	ld (iy+001h),a		;72e7   ; x
	ld hl,0ebb4h		;72ea   ; enemigos de base vivos
	inc (hl)			;72ed   ; uno mas
	jp de_base_fin		;72ee
de_base_hueco_otra:		; La siguiente
	ld de,00020h		;72f1
	add ix,de		;72f4
	ld de,00004h		;72f6
	add iy,de		;72f9
	ld a,(0e53eh)		;72fb   ; contador del bucle
	inc a			;72fe
	ld (0e53eh),a		;72ff   ; contador del bucle
	cp 00eh		;7302
	jp nz,de_base_hueco		;7304   ; de_base_hueco: Libre?
de_base_fin:		; Ya
	ret			;7307

; ----------------------------------------------------------------------
; DATOS de_base_clase: La clase que sale de las bases en cada ronda
;   0x7308..0x730f  (7 bytes)
DATA_de_base_clase:
	defb 003h,00bh,011h,017h,01dh,023h,028h	; 7308

; ======================================================================
; CODIGO 0x730f..0x74d1  (450 bytes)
; ======================================================================


limpia_ficha:		; 32 bytes a cero
	push hl			;730f
	push de			;7310
	push bc			;7311
	push ix		;7312
	push ix		;7314
	pop hl			;7316
	pop de			;7317
	inc de			;7318
	ld bc,0001fh		;7319
	ld (hl),000h		;731c
	ldir		;731e   ; todo el bloque, a cero
	pop bc			;7320
	pop de			;7321
	pop hl			;7322
	ret			;7323

; ----------------------------------------------------------------------
; ===== CHOQUES =====
; ----------------------------------------------------------------------
choque_nave:		; La nave contra enemigo, moneda o globo
	ld a,(ix+005h)		;7324   ; estado
	cp 005h		;7327
	jr z,choque_nada		;7329   ; ya se quita
	ld a,(ix+000h)		;732b   ; 0 libre, 1 vivo, 2 estallando
	cp 002h		;732e
	jr z,choque_nada		;7330   ; estalla
	ld a,(0e841h)		;7332   ; nave: 0 colocar, 1 volando, 2 estallando
	cp 001h		;7335
	jr nz,choque_nada		;7337   ; la nave no vuela
	ld a,(0e49fh)		;7339   ; sprite 0: y de la nave
	add a,0fch		;733c
	cp (iy+000h)		;733e   ; y
	jp nc,choque_nada		;7341   ; por encima
	ld a,(0e49fh)		;7344   ; sprite 0: y de la nave
	add a,014h		;7347
	cp (iy+000h)		;7349   ; y
	jp c,choque_nada		;734c   ; por debajo
	ld a,(0e4a0h)		;734f   ; x de la nave
	add a,0f4h		;7352
	cp (iy+001h)		;7354   ; x
	jp nc,choque_nada		;7357   ; por la izquierda
	ld a,(0e4a0h)		;735a   ; x de la nave
	add a,00ch		;735d
	cp (iy+001h)		;735f   ; x
	jp c,choque_nada		;7362   ; por la derecha
	ld (ix+005h),005h		;7365   ; lo tocado se quita
	ld a,(ix+001h)		;7369   ; clase (0 a 2, monedas; 2E y 2F, globos)
	cp 02eh		;736c
	jp z,entra_tienda		;736e   ; el globo de la tienda
	cp 02fh		;7371
	jp z,entra_piezas		;7373   ; el de las piezas
	call enemigo_cae		;7376   ; puntos o dinero
	ld a,(ix+001h)		;7379   ; clase (0 a 2, monedas; 2E y 2F, globos)
	cp 003h		;737c
	jp c,choque_moneda		;737e   ; era una moneda
	call mata_nave		;7381   ; era un enemigo: la nave estalla
	ret			;7384
choque_moneda:		; Sonido 0x0B
	ld a,00bh		;7385
	call suena		;7387   ; suena: Toca el sonido A guardando los registros
	ret			;738a
choque_nada:		; Nada
	ret			;738b
entra_tienda:		; Modo 2, a comprar
	ld a,002h		;738c
	ld (0e2f0h),a		;738e   ; modo: 0 portada y entrada, 1 ronda, 2 tienda, 3 ronda 8, 4 fin de ronda
	xor a			;7391
	ld (0e539h),a		;7392   ; tienda: 0 comprar, 1 elegir piezas
	ld (0e53ah),a		;7395   ; tienda: 0 montar, 1 dentro, 2 salir
	ld (0e2ebh),a		;7398   ; hay un globo volando
	ret			;739b
entra_piezas:		; Modo 2, a elegir entre lo que ya se tiene
	ld a,002h		;739c
	ld (0e2f0h),a		;739e   ; modo: 0 portada y entrada, 1 ronda, 2 tienda, 3 ronda 8, 4 fin de ronda
	ld a,001h		;73a1
	ld (0e539h),a		;73a3   ; tienda: 0 comprar, 1 elegir piezas
	ld a,000h		;73a6
	ld (0e53ah),a		;73a8   ; tienda: 0 montar, 1 dentro, 2 salir
	ld (0e2ebh),a		;73ab   ; hay un globo volando
	ret			;73ae
choque_bala:		; La bala o el tiro IY contra la nave; acarreo si le da
	ld a,(0e841h)		;73af   ; nave: 0 colocar, 1 volando, 2 estallando
	cp 001h		;73b2
	jr nz,choque_bala_no		;73b4   ; la nave no vuela
	ld a,(0e49fh)		;73b6   ; sprite 0: y de la nave
	add a,0fdh		;73b9
	cp (iy+000h)		;73bb   ; y
	jp nc,choque_bala_no		;73be   ; por encima
	ld a,(0e49fh)		;73c1   ; sprite 0: y de la nave
	add a,00dh		;73c4
	cp (iy+000h)		;73c6   ; y
	jp c,choque_bala_no		;73c9   ; por debajo
	ld a,(0e4a0h)		;73cc   ; x de la nave
	add a,0f8h		;73cf
	cp (iy+001h)		;73d1   ; x
	jp nc,choque_bala_no		;73d4   ; por la izquierda
	ld a,(0e4a0h)		;73d7   ; x de la nave
	add a,008h		;73da
	cp (iy+001h)		;73dc   ; x
	jp c,choque_bala_no		;73df   ; por la derecha
	call mata_nave		;73e2   ; mata_nave: La nave empieza a estallar
	scf			;73e5
	ret			;73e6
choque_bala_no:		; No le da
	xor a			;73e7
	ret			;73e8
disparos_a_bases:		; Cada disparo en vuelo contra las seis bases
	xor a			;73e9
	ld (0e53eh),a		;73ea   ; contador del bucle
	ld ix,0eaf0h		;73ed   ; fichas de las bombas (2 de 16)
	ld iy,0e4a7h		;73f1   ; sprite 2: las bombas
disparo_a_bases:		; En vuelo?
	ld a,(ix+000h)		;73f5   ; disparo: 0 libre, 1 en vuelo, 2 a borrar
	cp 001h		;73f8
	jr nz,disparo_a_bases_sigue		;73fa   ; El siguiente
	call golpe_base		;73fc   ; golpe_base: El disparo contra las bases
	jr nc,disparo_a_bases_sigue		;73ff   ; El siguiente
	ld (ix+000h),002h		;7401   ; ha dado: se gasta
disparo_a_bases_sigue:		; El siguiente
	ld de,00010h		;7405
	add ix,de		;7408
	ld de,00004h		;740a
	add iy,de		;740d
	ld hl,0e53eh		;740f   ; contador del bucle
	inc (hl)			;7412
	ld a,(hl)			;7413
	cp 009h		;7414
	jr nz,disparo_a_bases		;7416   ; En vuelo?
	ret			;7418
golpe_base:		; El disparo contra las bases; acarreo si se gasta
	ld a,(0e527h)		;7419   ; 1: esta el jefe
	or a			;741c
	jp nz,golpe_base_no		;741d   ; con el jefe no hay
	ld a,(ix+001h)		;7420   ; que disparo es (para el danio)
	ld (0e541h),a		;7423   ; de paso
	push ix		;7426
	xor a			;7428
	ld (0e542h),a		;7429   ; de paso: y de la pieza
	ld ix,0e2f1h		;742c   ; las 6 bases (10 bytes cada una)
golpe_base_mira:		; Esta en pantalla?
	ld a,(ix+000h)		;7430   ; base: 0 destruida, 1 en pantalla, 2 fuera
	cp 001h		;7433
	jp nz,golpe_base_otra		;7435   ; golpe_base_otra: La siguiente
	ld a,(0e841h)		;7438   ; nave: 0 colocar, 1 volando, 2 estallando
	cp 001h		;743b
	jp nz,golpe_base_otra		;743d   ; la nave no vuela
	ld a,(0e213h)		;7440   ; ronda (0 a 7)
	ld l,a			;7443
	ld h,000h		;7444
	add hl,hl			;7446
	add hl,hl			;7447
	ld de,074dah		;7448   ; La caja de las bases en cada ronda
	add hl,de			;744b   ; la caja de la ronda
	ld a,(ix+004h)		;744c   ; y de la base
	add a,(hl)			;744f
	cp (iy+000h)		;7450   ; y
	jp nc,golpe_base_otra		;7453   ; por encima
	inc hl			;7456
	ld a,(ix+004h)		;7457   ; y de la base
	add a,(hl)			;745a
	cp (iy+000h)		;745b   ; y
	jp c,golpe_base_otra		;745e   ; por debajo
	inc hl			;7461
	ld a,(ix+005h)		;7462   ; x de la base
	add a,(hl)			;7465
	cp (iy+001h)		;7466   ; x
	jp nc,golpe_base_otra		;7469   ; por la izquierda
	inc hl			;746c
	ld a,(ix+005h)		;746d   ; x de la base
	add a,(hl)			;7470
	cp (iy+001h)		;7471   ; x
	jp c,golpe_base_otra		;7474   ; por la derecha
	ld a,(0e541h)		;7477   ; de paso
	cp 002h		;747a   ; la bomba de fuego
	jr z,golpe_base_entera		;747c   ; Fuego y pesada
	cp 004h		;747e   ; la pesada
	jr z,golpe_base_entera		;7480   ; Fuego y pesada
	ld a,00ch		;7482   ; sonido 0x0C: golpe
	call suena		;7484   ; suena: Toca el sonido A guardando los registros
	ld a,(0e541h)		;7487   ; de paso
	ld l,a			;748a
	ld h,000h		;748b
	ld de,074d1h		;748d   ; Danio
	add hl,de			;7490
	ld c,(hl)			;7491   ; el danio de ese disparo
	ld a,(ix+009h)		;7492   ; vida
	sub c			;7495
	ld (ix+009h),a		;7496   ; vida
	jp nc,golpe_base_da		;7499   ; aguanta mientras no baje de cero
	call destruye_base		;749c   ; destruida
	ld a,003h		;749f   ; 1000 puntos
	call suma_puntos		;74a1   ; suma_puntos: Suma a los puntos la cantidad A de la tabla, y al record si se pasa
	ld a,00dh		;74a4   ; sonido 0x0D
	call suena		;74a6   ; suena: Toca el sonido A guardando los registros
golpe_base_da:		; Se gasta
	pop ix		;74a9
	scf			;74ab
	ret			;74ac
golpe_base_entera:		; Fuego y pesada: la base cae de una y la bomba sigue
	call destruye_base		;74ad   ; destruye_base: La borra del mapa y deja su moneda
	ld a,003h		;74b0
	call suma_puntos		;74b2   ; suma_puntos: Suma a los puntos la cantidad A de la tabla, y al record si se pasa
	ld a,00dh		;74b5
	call suena		;74b7   ; suena: Toca el sonido A guardando los registros
	pop ix		;74ba
	xor a			;74bc
	ret			;74bd
golpe_base_otra:		; La siguiente
	ld de,0000ah		;74be
	add ix,de		;74c1
	ld hl,0e542h		;74c3   ; de paso: y de la pieza
	inc (hl)			;74c6
	ld a,(hl)			;74c7
	cp 006h		;74c8   ; seis
	jp nz,golpe_base_mira		;74ca   ; golpe_base_mira: Esta en pantalla?
	pop ix		;74cd
golpe_base_no:		; No se gasta
	xor a			;74cf
	ret			;74d0

; ----------------------------------------------------------------------
; DATOS danio_base: Danio: bomba sencilla 8, doble 8, fuego (de una),
;   inteligente 4, pesada (de una), disparo doble 2, ancho 4, laser 8 y siete
;   tiros 4
;   0x74d1..0x74da  (9 bytes)
DATA_danio_base:
	defb 008h,008h,0ffh,004h,0ffh,002h,004h,008h,004h	; 74d1  .........

; ----------------------------------------------------------------------
; DATOS caja_base: La caja de las bases en cada ronda: arriba, abajo,
;   izquierda y derecha desde su centro
;   0x74da..0x74f6  (28 bytes)
DATA_caja_base:
	defb 0ech,010h,0e8h,018h	; 74da
	defb 0f4h,018h,0f0h,018h	; 74de
	defb 0e4h,010h,0e8h,018h	; 74e2
	defb 0fch,020h,0e8h,018h	; 74e6
	defb 0ech,010h,0e8h,018h	; 74ea
	defb 0feh,020h,0f0h,020h	; 74ee
	defb 0f4h,018h,0e8h,018h	; 74f2

; ======================================================================
; CODIGO 0x74f6..0x7524  (46 bytes)
; ======================================================================


destruye_base:		; La borra del mapa y deja su moneda
	ld (ix+000h),000h		;74f6   ; base: 0 destruida, 1 en pantalla, 2 fuera
	ld a,(0e213h)		;74fa   ; ronda (0 a 7)
	ld l,a			;74fd
	ld h,000h		;74fe
	add hl,hl			;7500
	ld de,07524h		;7501   ; Otra vez el alto y el ancho de las bases
	add hl,de			;7504
	ld c,(hl)			;7505   ; alto
	inc hl			;7506
	ld b,(hl)			;7507   ; ancho
	ld l,(ix+006h)		;7508   ; donde esta en el mapa
	ld h,(ix+007h)		;750b   ; donde esta en el mapa
destruye_fila:		; Una fila
	push hl			;750e
	push bc			;750f
destruye_letra:		; Una letra
	ld a,(ix+008h)		;7510   ; letra que la borra
	ld (hl),a			;7513
	inc hl			;7514
	djnz destruye_letra		;7515
	pop bc			;7517
	pop hl			;7518
	ld de,00080h		;7519
	add hl,de			;751c
	dec c			;751d
	jr nz,destruye_fila		;751e   ; Una fila
	call moneda_de_base		;7520   ; moneda_de_base: Una base destruida deja una moneda en su sitio
	ret			;7523

; ----------------------------------------------------------------------
; DATOS tamano_base_2: Otra vez el alto y el ancho de las bases
;   0x7524..0x7532  (14 bytes)
DATA_tamano_base_2:
	defb 003h,006h	; 7524
	defb 003h,005h	; 7526
	defb 004h,006h	; 7528
	defb 003h,006h	; 752a
	defb 004h,004h	; 752c
	defb 004h,006h	; 752e
	defb 004h,004h	; 7530

; ======================================================================
; CODIGO 0x7532..0x757f  (77 bytes)
; ======================================================================


choque_nave_base:		; La nave contra una base: caen las dos
	ld a,(0e841h)		;7532   ; nave: 0 colocar, 1 volando, 2 estallando
	cp 001h		;7535
	jr nz,choque_nave_base_no		;7537   ; la nave no vuela
	ld a,(0e213h)		;7539   ; ronda (0 a 7)
	ld l,a			;753c
	ld h,000h		;753d
	add hl,hl			;753f
	add hl,hl			;7540
	ld de,0757fh		;7541   ; La caja de las bases para la nave
	add hl,de			;7544   ; la caja de la ronda
	ld a,(0e49fh)		;7545   ; sprite 0: y de la nave
	ld c,a			;7548
	ld a,(ix+004h)		;7549   ; y de la base
	add a,(hl)			;754c
	cp c			;754d
	jp nc,choque_nave_base_no		;754e   ; por encima
	inc hl			;7551
	ld a,(0e49fh)		;7552   ; sprite 0: y de la nave
	ld c,a			;7555
	ld a,(ix+004h)		;7556   ; y de la base
	add a,(hl)			;7559
	cp c			;755a
	jp c,choque_nave_base_no		;755b   ; por debajo
	inc hl			;755e
	ld a,(0e4a0h)		;755f   ; x de la nave
	ld c,a			;7562
	ld a,(ix+005h)		;7563   ; x de la base
	add a,(hl)			;7566
	cp c			;7567
	jp nc,choque_nave_base_no		;7568   ; por la izquierda
	inc hl			;756b
	ld a,(0e4a0h)		;756c   ; x de la nave
	ld c,a			;756f
	ld a,(ix+005h)		;7570   ; x de la base
	add a,(hl)			;7573
	cp c			;7574
	jp c,choque_nave_base_no		;7575   ; por la derecha
	call destruye_base		;7578   ; destruye_base: La borra del mapa y deja su moneda
	call mata_nave		;757b   ; mata_nave: La nave empieza a estallar
choque_nave_base_no:		; No se tocan
	ret			;757e

; ----------------------------------------------------------------------
; DATOS caja_base_nave: La caja de las bases para la nave
;   0x757f..0x759b  (28 bytes)
DATA_caja_base_nave:
	defb 0e0h,008h,0e8h,018h	; 757f
	defb 0e8h,010h,0f0h,018h	; 7583
	defb 0d8h,008h,0e8h,018h	; 7587
	defb 0f0h,018h,0e8h,018h	; 758b
	defb 0e0h,008h,0e8h,018h	; 758f
	defb 0f0h,018h,0f0h,020h	; 7593
	defb 0e8h,010h,0e8h,018h	; 7597

; ======================================================================
; CODIGO 0x759b..0x768c  (241 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LAS BASES =====
; ----------------------------------------------------------------------
bases:		; Cuales estan en pantalla y donde; sin ninguna, cuenta atras para el jefe
	xor a			;759b
	ld (0e546h),a		;759c   ; contador de bases
	ld (0e547h),a		;759f   ; queda alguna base
	ld ix,0e2f1h		;75a2   ; las 6 bases (10 bytes cada una)
base:		; Destruida?
	ld a,(ix+000h)		;75a6   ; base: 0 destruida, 1 en pantalla, 2 fuera
	or a			;75a9
	jp z,base_sigue		;75aa   ; base_sigue: La siguiente
	ld a,001h		;75ad
	ld (0e547h),a		;75af   ; queda alguna base
	ld a,(ix+001h)		;75b2   ; se ve a los dos lados de la costura del mapa
	or a			;75b5
	jp nz,base_costura		;75b6   ; a caballo de la costura del mapa
	ld a,(0e575h)		;75b9   ; columna del decorado
	and 07fh		;75bc
	cp (ix+002h)		;75be   ; primera columna en que se ve
	jp c,base_fuera		;75c1   ; aun no se ve
	ld a,(ix+002h)		;75c4   ; primera columna en que se ve
	add a,01dh		;75c7   ; se ve durante 29 columnas
	and 07fh		;75c9
	ld c,a			;75cb
	ld a,(0e575h)		;75cc   ; columna del decorado
	and 07fh		;75cf
	cp c			;75d1
	jr nc,base_fuera		;75d2   ; ya no
	ld c,a			;75d4
	ld a,(ix+002h)		;75d5   ; primera columna en que se ve
	add a,01ch		;75d8
	sub c			;75da   ; a cuantas letras esta del borde
	jr base_en_pantalla		;75db
base_costura:		; Las de la costura se ven por el principio y por el final del mapa
	ld a,(0e575h)		;75dd   ; columna del decorado
	and 07fh		;75e0
	cp (ix+002h)		;75e2   ; primera columna en que se ve
	jr c,base_costura_1		;75e5   ; Con el decorado por el principio
	ld a,(0e575h)		;75e7   ; columna del decorado
	and 07fh		;75ea
	cp (ix+003h)		;75ec   ; columna en que vuelve a verse
	jr nc,base_costura_2		;75ef   ; Por el final
	jr base_fuera		;75f1
base_costura_1:		; Con el decorado por el principio
	ld a,(0e575h)		;75f3   ; columna del decorado
	and 07fh		;75f6
	ld c,a			;75f8
	ld a,(ix+002h)		;75f9   ; primera columna en que se ve
	sub 001h		;75fc
	sub c			;75fe
	jr base_en_pantalla		;75ff
base_costura_2:		; Por el final
	ld a,(0e575h)		;7601   ; columna del decorado
	and 07fh		;7604
	ld c,a			;7606
	ld a,07fh		;7607
	sub c			;7609
	add a,(ix+002h)		;760a   ; primera columna en que se ve
base_en_pantalla:		; Su x en la pantalla
	sla a		;760d
	sla a		;760f
	sla a		;7611
	add a,008h		;7613
	ld (ix+005h),a		;7615   ; x de la base
	ld (ix+000h),001h		;7618   ; base: 0 destruida, 1 en pantalla, 2 fuera
	call choque_nave_base		;761c   ; choca con la nave?
	jr base_sigue		;761f
base_fuera:		; No se ve
	ld (ix+000h),002h		;7621   ; base: 0 destruida, 1 en pantalla, 2 fuera
base_sigue:		; La siguiente
	ld de,0000ah		;7625
	add ix,de		;7628
	ld hl,0e546h		;762a   ; contador de bases
	inc (hl)			;762d
	ld a,(hl)			;762e
	cp 006h		;762f
	jp nz,base		;7631   ; base: Destruida?
	ld a,(0e547h)		;7634   ; queda alguna base
	or a			;7637
	ret nz			;7638   ; quedan bases
	ld a,(0e528h)		;7639   ; ya no quedan bases
	or a			;763c
	ret nz			;763d   ; ya se cuenta
	ld a,001h		;763e   ; no quedan: 120 vueltas y el jefe
	ld (0e528h),a		;7640   ; ya no quedan bases
	ld hl,00078h		;7643
	ld (0e529h),hl		;7646   ; cuadros hasta el jefe
	ret			;7649
bases_prepara:		; Las seis fichas, del banco de la ronda
	ld a,(0e2efh)		;764a   ; ha caido la nave
	or a			;764d
	ret nz			;764e   ; tras perder una nave siguen como estaban
	ld b,006h		;764f
	ld ix,0e2f1h		;7651   ; las 6 bases (10 bytes cada una)
	ld hl,0ba80h		;7655
base_prepara:		; Una
	ld (ix+000h),002h		;7658   ; base: 0 destruida, 1 en pantalla, 2 fuera
	ld a,(hl)			;765c
	ld (ix+001h),a		;765d   ; a caballo de la costura
	inc hl			;7660
	ld a,(hl)			;7661
	ld (ix+002h),a		;7662   ; primera columna
	inc hl			;7665
	ld a,(hl)			;7666
	ld (ix+003h),a		;7667   ; la otra
	inc hl			;766a
	ld a,(hl)			;766b
	ld (ix+004h),a		;766c   ; y
	inc hl			;766f
	ld a,(hl)			;7670
	ld (ix+009h),a		;7671   ; vida
	inc hl			;7674
	ld a,(hl)			;7675
	ld (ix+006h),a		;7676   ; donde esta en el mapa
	inc hl			;7679
	ld a,(hl)			;767a
	ld (ix+007h),a		;767b   ; donde esta en el mapa
	inc hl			;767e
	ld a,(hl)			;767f
	ld (ix+008h),a		;7680   ; letra que la borra
	ld de,0000ah		;7683
	add ix,de		;7686
	inc hl			;7688
	djnz base_prepara		;7689
	ret			;768b

; ----------------------------------------------------------------------
; DATOS formaciones_dir: Ocho formaciones por cada una de las siete rondas
;   0x768c..0x76fc  (112 bytes)
DATA_formaciones_dir:
	defw 076fch,07717h,07722h,07735h,07750h,07763h,07776h,07791h	; 768c
	defw 0779ch,077abh,077beh,077cdh,077e4h,077efh,07802h,07819h	; 769c
	defw 07830h,0784bh,0785eh,07871h,07884h,0789fh,078aah,078bdh	; 76ac
	defw 078d0h,078e3h,078f6h,07909h,0791ch,0792fh,07942h,0794dh	; 76bc
	defw 07960h,0796fh,0798ah,079a5h,079b4h,079cfh,079eah,07a05h	; 76cc
	defw 07a20h,07a33h,07a46h,07a5dh,07a74h,07a7fh,07a92h,07aa5h	; 76dc
	defw 07abch,07acfh,07ae2h,07af9h,07b14h,07b27h,07b3ah,07b51h	; 76ec

; ----------------------------------------------------------------------
; DATOS formaciones: Cuantos (no se mira), salida y, por enemigo: clase, si va
;   con el decorado, tramo en que empieza y un byte sin leer; 0xFF acaba
;   0x76fc..0x7b6c  (1136 bytes)
DATA_formaciones:
	defb 006h,000h,005h,001h,000h,000h,004h,001h,000h,000h,005h,001h,000h,000h,004h,001h	; 76fc  ................
	defb 000h,000h,005h,001h,000h,000h,004h,001h,000h,000h,0ffh,002h,006h,006h,001h,000h	; 770c  ................
	defb 000h,006h,001h,000h,000h,0ffh,004h,005h,008h,001h,000h,000h,008h,001h,000h,000h	; 771c  ................
	defb 008h,001h,000h,000h,008h,001h,000h,000h,0ffh,006h,004h,004h,001h,000h,000h,005h	; 772c  ................
	defb 001h,000h,000h,004h,001h,000h,000h,004h,001h,000h,000h,005h,001h,000h,000h,004h	; 773c  ................
	defb 001h,000h,000h,0ffh,004h,003h,007h,001h,000h,000h,007h,001h,000h,000h,007h,001h	; 774c  ................
	defb 000h,000h,007h,001h,000h,000h,0ffh,004h,001h,009h,001h,000h,000h,009h,001h,000h	; 775c  ................
	defb 000h,009h,001h,000h,000h,009h,001h,000h,000h,0ffh,006h,002h,00ah,001h,000h,000h	; 776c  ................
	defb 00ah,001h,000h,000h,00ah,001h,000h,000h,00ah,001h,000h,000h,00ah,001h,000h,000h	; 777c  ................
	defb 00ah,001h,000h,000h,0ffh,002h,006h,006h,001h,000h,000h,006h,001h,000h,000h,0ffh	; 778c  ................
	defb 003h,00bh,00ch,000h,000h,000h,00ch,000h,000h,000h,00ch,000h,000h,000h,0ffh,004h	; 779c  ................
	defb 00ch,00dh,001h,000h,000h,030h,001h,000h,000h,031h,001h,000h,000h,032h,001h,000h	; 77ac  .....0...1...2..
	defb 000h,0ffh,003h,00bh,00ch,000h,000h,000h,00ch,000h,000h,000h,00ch,000h,000h,000h	; 77bc  ................
	defb 0ffh,005h,00ah,00eh,001h,004h,000h,00eh,001h,003h,000h,00eh,001h,002h,000h,00eh	; 77cc  ................
	defb 001h,001h,000h,00eh,001h,000h,000h,0ffh,002h,008h,00fh,001h,000h,000h,00fh,001h	; 77dc  ................
	defb 000h,000h,0ffh,004h,00ch,00dh,001h,000h,000h,030h,001h,000h,000h,031h,001h,000h	; 77ec  .........0...1..
	defb 000h,032h,001h,000h,000h,0ffh,005h,009h,010h,001h,000h,000h,010h,001h,000h,000h	; 77fc  .2..............
	defb 010h,001h,000h,000h,010h,001h,000h,000h,010h,001h,000h,000h,0ffh,005h,00ah,00eh	; 780c  ................
	defb 001h,004h,000h,00eh,001h,003h,000h,00eh,001h,002h,000h,00eh,001h,001h,000h,00eh	; 781c  ................
	defb 001h,000h,000h,0ffh,006h,011h,012h,000h,000h,000h,012h,000h,000h,000h,012h,000h	; 782c  ................
	defb 000h,000h,012h,000h,000h,000h,012h,000h,000h,000h,012h,000h,000h,000h,0ffh,004h	; 783c  ................
	defb 00fh,013h,000h,000h,000h,013h,000h,000h,000h,013h,000h,000h,000h,013h,000h,000h	; 784c  ................
	defb 000h,0ffh,004h,010h,015h,001h,003h,000h,015h,001h,002h,000h,015h,001h,001h,000h	; 785c  ................
	defb 015h,001h,000h,000h,0ffh,004h,00dh,016h,001h,003h,000h,016h,001h,002h,000h,016h	; 786c  ................
	defb 001h,001h,000h,016h,001h,000h,000h,0ffh,006h,011h,012h,000h,000h,000h,012h,000h	; 787c  ................
	defb 000h,000h,012h,000h,000h,000h,012h,000h,000h,000h,012h,000h,000h,000h,012h,000h	; 788c  ................
	defb 000h,000h,0ffh,002h,00eh,014h,000h,000h,000h,014h,000h,000h,000h,0ffh,004h,010h	; 789c  ................
	defb 015h,001h,003h,000h,015h,001h,002h,000h,015h,001h,001h,000h,015h,001h,000h,000h	; 78ac  ................
	defb 0ffh,004h,00dh,016h,001h,003h,000h,016h,001h,002h,000h,016h,001h,001h,000h,016h	; 78bc  ................
	defb 001h,000h,000h,0ffh,004h,012h,01ah,001h,003h,000h,01ah,001h,002h,000h,01ah,001h	; 78cc  ................
	defb 001h,000h,01ah,001h,000h,000h,0ffh,004h,014h,01bh,000h,000h,000h,01bh,000h,000h	; 78dc  ................
	defb 000h,01bh,000h,000h,000h,01bh,000h,000h,000h,0ffh,004h,00fh,018h,000h,000h,000h	; 78ec  ................
	defb 018h,000h,000h,000h,018h,000h,000h,000h,018h,000h,000h,000h,0ffh,004h,013h,01ch	; 78fc  ................
	defb 000h,003h,000h,01ch,000h,002h,000h,01ch,000h,001h,000h,01ch,000h,000h,000h,0ffh	; 790c  ................
	defb 004h,012h,01ah,001h,003h,000h,01ah,001h,002h,000h,01ah,001h,001h,000h,01ah,001h	; 791c  ................
	defb 000h,000h,0ffh,004h,014h,01bh,000h,000h,000h,01bh,000h,000h,000h,01bh,000h,000h	; 792c  ................
	defb 000h,01bh,000h,000h,000h,0ffh,002h,00eh,019h,000h,000h,000h,019h,000h,000h,000h	; 793c  ................
	defb 0ffh,004h,013h,01ch,000h,003h,000h,01ch,000h,002h,000h,01ch,000h,001h,000h,01ch	; 794c  ................
	defb 000h,000h,000h,0ffh,003h,00bh,020h,001h,000h,000h,020h,001h,000h,000h,020h,001h	; 795c  ...... ... ... .
	defb 000h,000h,0ffh,006h,015h,022h,001h,000h,000h,022h,001h,000h,000h,022h,001h,000h	; 796c  ....."..."..."..
	defb 000h,022h,001h,000h,000h,022h,001h,000h,000h,022h,001h,000h,000h,0ffh,006h,000h	; 797c  ."..."..."......
	defb 01eh,001h,000h,000h,01fh,001h,000h,000h,01eh,001h,000h,000h,01fh,001h,000h,000h	; 798c  ................
	defb 01eh,001h,000h,000h,01fh,001h,000h,000h,0ffh,003h,00bh,020h,001h,000h,000h,020h	; 799c  ........... ...
	defb 001h,000h,000h,020h,001h,000h,000h,0ffh,006h,011h,021h,000h,000h,000h,021h,000h	; 79ac  ... ......!...!.
	defb 000h,000h,021h,000h,000h,000h,021h,000h,000h,000h,021h,000h,000h,000h,021h,000h	; 79bc  ..!...!...!...!.
	defb 000h,000h,0ffh,006h,015h,022h,001h,000h,000h,022h,001h,000h,000h,022h,001h,000h	; 79cc  ....."..."..."..
	defb 000h,022h,001h,000h,000h,022h,001h,000h,000h,022h,001h,000h,000h,0ffh,006h,004h	; 79dc  ."..."..."......
	defb 01eh,001h,000h,000h,01fh,001h,000h,000h,01eh,001h,000h,000h,01eh,001h,000h,000h	; 79ec  ................
	defb 01fh,001h,000h,000h,01eh,001h,000h,000h,0ffh,006h,011h,021h,000h,000h,000h,021h	; 79fc  ...........!...!
	defb 000h,000h,000h,021h,000h,000h,000h,021h,000h,000h,000h,021h,000h,000h,000h,021h	; 7a0c  ...!...!...!...!
	defb 000h,000h,000h,0ffh,004h,019h,02dh,001h,000h,000h,02dh,001h,000h,000h,027h,001h	; 7a1c  ......-...-...'.
	defb 000h,000h,027h,001h,000h,000h,0ffh,004h,013h,026h,000h,003h,000h,026h,000h,002h	; 7a2c  ..'......&...&..
	defb 000h,026h,000h,001h,000h,026h,000h,000h,000h,0ffh,004h,00ah,024h,001h,004h,000h	; 7a3c  .&...&......$...
	defb 024h,001h,003h,000h,024h,001h,002h,000h,024h,001h,001h,000h,024h,001h,000h,000h	; 7a4c  $...$...$...$...
	defb 0ffh,005h,009h,025h,001h,000h,000h,025h,001h,000h,000h,025h,001h,000h,000h,025h	; 7a5c  ...%...%...%...%
	defb 001h,000h,000h,025h,001h,000h,000h,0ffh,002h,017h,02dh,001h,000h,000h,027h,001h	; 7a6c  ...%......-...'.
	defb 000h,000h,0ffh,004h,013h,026h,000h,003h,000h,026h,000h,002h,000h,026h,000h,001h	; 7a7c  .....&...&...&..
	defb 000h,026h,000h,000h,000h,0ffh,004h,019h,02dh,000h,000h,000h,02dh,000h,000h,000h	; 7a8c  .&......-...-...
	defb 027h,000h,000h,000h,027h,000h,000h,000h,0ffh,004h,00ah,024h,001h,004h,000h,024h	; 7a9c  '...'......$...$
	defb 001h,003h,000h,024h,001h,002h,000h,024h,001h,001h,000h,024h,001h,000h,000h,0ffh	; 7aac  ...$...$...$....
	defb 004h,00ch,029h,001h,000h,000h,040h,001h,000h,000h,041h,001h,000h,000h,042h,001h	; 7abc  ..)...@...A...B.
	defb 000h,000h,0ffh,004h,010h,02ah,001h,003h,000h,02ah,001h,002h,000h,02ah,001h,001h	; 7acc  .....*...*...*..
	defb 000h,02ah,001h,000h,000h,0ffh,005h,018h,02ch,001h,000h,000h,02ch,001h,000h,000h	; 7adc  .*......,...,...
	defb 02ch,001h,000h,000h,02ch,001h,000h,000h,02ch,001h,000h,000h,0ffh,006h,015h,02bh	; 7aec  ,...,...,......+
	defb 001h,000h,000h,02bh,001h,000h,000h,02bh,001h,000h,000h,02bh,001h,000h,000h,02bh	; 7afc  ...+...+...+...+
	defb 001h,000h,000h,02bh,001h,000h,000h,0ffh,004h,00ch,029h,001h,000h,000h,040h,001h	; 7b0c  ...+......)...@.
	defb 000h,000h,041h,001h,000h,000h,042h,001h,000h,000h,0ffh,004h,010h,02ah,001h,003h	; 7b1c  ..A...B......*..
	defb 000h,02ah,001h,002h,000h,02ah,001h,001h,000h,02ah,001h,000h,000h,0ffh,005h,018h	; 7b2c  .*...*...*......
	defb 02ch,001h,000h,000h,02ch,001h,000h,000h,02ch,001h,000h,000h,02ch,001h,000h,000h	; 7b3c  ,...,...,...,...
	defb 02ch,001h,000h,000h,0ffh,006h,015h,02bh,001h,000h,000h,02bh,001h,000h,000h,02bh	; 7b4c  ,......+...+...+
	defb 001h,000h,000h,02bh,001h,000h,000h,02bh,001h,000h,000h,02bh,001h,000h,000h,0ffh	; 7b5c  ...+...+...+....

; ----------------------------------------------------------------------
; DATOS salidas_dir: Las salidas, mirando a la izquierda y a la derecha
;   0x7b6c..0x7b70  (4 bytes)
DATA_salidas_dir:
	defw 07c78h,07b70h	; 7b6c  -> DATA_salidas_izq DATA_salidas_der

; ----------------------------------------------------------------------
; DATOS salidas_der: 27 salidas mirando a la derecha
;   0x7b70..0x7ba6  (54 bytes)
DATA_salidas_der:
	defw 07ba6h,07bb2h,07bbah,07bc6h,07bceh,07bdah,07be2h,07be6h,07be6h	; 7b70
	defw 07beah,07bf4h,07bfeh,07c04h,07c0ch,07c14h,07c18h,07c20h,07c28h	; 7b82
	defw 07c34h,07c3ch,07c44h,07c4ch,07c58h,07c60h,07c64h,07c6eh,07c76h	; 7b94

; ----------------------------------------------------------------------
; DATOS salidas_der_yx: Parejas (y, x)
;   0x7ba6..0x7c78  (210 bytes)
DATA_salidas_der_yx:
	defb 06fh,0d0h,07fh,0d0h,06fh,0e0h,07fh,0e0h,06fh,0f0h,07fh,0f0h,037h,0e0h,047h,0e0h	; 7ba6  o...o...o...7.G.
	defb 037h,0f0h,047h,0f0h,03fh,0e0h,05fh,0d8h,07fh,0d0h,03fh,0f0h,05fh,0e8h,07fh,0e0h	; 7bb6  7.G.?._...?._...
	defb 00fh,0f0h,01fh,0f0h,02fh,0f0h,03fh,0f0h,037h,0d0h,047h,0e0h,037h,0f0h,07fh,0d0h	; 7bc6  ..../.?.7.G.7...
	defb 08fh,0e0h,07fh,0f0h,017h,0f0h,037h,0f0h,057h,0f0h,077h,0f0h,00fh,0f0h,00fh,000h	; 7bd6  ......7.W.w.....
	defb 047h,0f0h,057h,0f0h,047h,0e0h,057h,0e0h,037h,0f0h,047h,0f0h,057h,0f0h,01fh,0f0h	; 7be6  G.W.G.W.7.G.W...
	defb 02fh,0e8h,03fh,0e0h,04fh,0d8h,05fh,0d0h,06fh,0f0h,087h,0f0h,09fh,0f0h,03fh,0c0h	; 7bf6  /.?.O._.o.....?.
	defb 03fh,0f0h,06fh,0c0h,06fh,0f0h,04fh,0c0h,04fh,0d0h,04fh,0e0h,04fh,0f0h,011h,050h	; 7c06  ?.o.o.O.O.O.O..P
	defb 011h,0a0h,011h,028h,011h,050h,011h,090h,011h,0b8h,077h,0c0h,067h,0d0h,057h,0e0h	; 7c16  ...(.P....w.g.W.
	defb 047h,0f0h,037h,020h,027h,038h,017h,050h,017h,0a0h,027h,0b8h,037h,0d0h,09fh,0c0h	; 7c26  G.7 '8.P..'.7...
	defb 09fh,0d0h,09fh,0e0h,09fh,0f0h,09fh,0c0h,09fh,0d0h,09fh,0e0h,09fh,0f0h,02fh,0f0h	; 7c36  ............../.
	defb 047h,0f0h,05fh,0f0h,077h,0f0h,067h,0c0h,05fh,0d8h,06fh,0d8h,04fh,0f0h,067h,0f0h	; 7c46  G._.w.g._.o.O.g.
	defb 07fh,0f0h,047h,0f0h,05fh,0f0h,077h,0f0h,08fh,0f0h,04fh,0f0h,08fh,0f0h,047h,0f0h	; 7c56  ..G._.w...O...G.
	defb 05fh,0f0h,077h,0f0h,08fh,0f0h,0a7h,0f0h,02fh,0f0h,04fh,0f0h,06fh,0f0h,08fh,0f0h	; 7c66  _.w...../.O.o...
	defb 00fh,048h	; 7c76

; ----------------------------------------------------------------------
; DATOS salidas_izq: 27 salidas mirando a la izquierda
;   0x7c78..0x7cae  (54 bytes)
DATA_salidas_izq:
	defw 07caeh,07cbah,07cc2h,07cceh,07cd6h,07ce2h,07be2h,07ceah,07ceah	; 7c78
	defw 07ceeh,07cf8h,07d02h,07d08h,07d10h,07c14h,07c18h,07d18h,07c28h	; 7c8a
	defw 07d20h,07d28h,07d30h,07d38h,07d44h,07d4ch,07d50h,07d5ah,07c76h	; 7c9c

; ----------------------------------------------------------------------
; DATOS salidas_izq_yx: Parejas (y, x)
;   0x7cae..0x7d62  (180 bytes)
DATA_salidas_izq_yx:
	defb 06fh,000h,07fh,000h,06fh,010h,07fh,010h,06fh,020h,07fh,020h,037h,000h,047h,000h	; 7cae  o...o...o . 7.G.
	defb 037h,010h,047h,010h,03fh,000h,05fh,008h,07fh,010h,03fh,010h,05fh,018h,07fh,020h	; 7cbe  7.G.?._...?._..
	defb 00fh,000h,01fh,000h,02fh,000h,03fh,000h,037h,000h,047h,010h,037h,020h,07fh,000h	; 7cce  ..../.?.7.G.7 ..
	defb 08fh,010h,07fh,020h,017h,000h,037h,000h,057h,000h,077h,000h,047h,000h,051h,000h	; 7cde  ... ..7.W.w.G.Q.
	defb 047h,010h,057h,010h,037h,000h,047h,000h,057h,000h,01fh,000h,02fh,008h,03fh,010h	; 7cee  G.W.7.G.W.../.?.
	defb 04fh,018h,05fh,020h,06fh,000h,087h,000h,09fh,000h,03fh,030h,03fh,000h,06fh,030h	; 7cfe  O._ o.....?0?.o0
	defb 06fh,000h,04fh,030h,04fh,020h,04fh,010h,04fh,000h,077h,040h,067h,030h,057h,020h	; 7d0e  o.O0O O.O.w@g0W
	defb 047h,010h,09fh,030h,09fh,020h,09fh,010h,09fh,000h,09fh,030h,09fh,020h,09fh,010h	; 7d1e  G..0. .....0. ..
	defb 09fh,000h,02fh,000h,047h,000h,05fh,000h,077h,000h,067h,030h,05fh,018h,06fh,018h	; 7d2e  ../.G._.w.g0_.o.
	defb 04fh,000h,067h,000h,07fh,000h,047h,000h,05fh,000h,077h,000h,08fh,000h,04fh,000h	; 7d3e  O.g...G._.w...O.
	defb 08fh,000h,047h,000h,05fh,000h,077h,000h,08fh,000h,0a7h,000h,02fh,000h,04fh,000h	; 7d4e  ..G._.w...../.O.
	defb 06fh,000h,08fh,000h	; 7d5e

; ----------------------------------------------------------------------
; DATOS rutas_dir: Las rutas, por sentido
;   0x7d62..0x7d66  (4 bytes)
DATA_rutas_dir:
	defw 07d66h,07dech	; 7d62  -> DATA_rutas_izq DATA_rutas_der

; ----------------------------------------------------------------------
; DATOS rutas_izq: 67 punteros, uno por clase: los pasos hacia la izquierda
;   0x7d66..0x7dec  (134 bytes)
DATA_rutas_izq:
	defw 083a9h,083a9h,083a9h,083a9h,08552h,085ceh,084b8h,08500h	; 7d66
	defw 083e0h,08452h,08637h,08653h,086a1h,086ddh,08793h,087b2h	; 7d76
	defw 087f5h,0887ch,0894fh,08a42h,08a42h,0897fh,089e4h,08a1ch	; 7d86
	defw 08a42h,08a42h,08b3fh,08deeh,08ea8h,083a9h,08552h,085ceh	; 7d96
	defw 086a1h,0894fh,09004h,083a9h,08793h,087f5h,08ea8h,0903ah	; 7da6
	defw 0887ch,086ddh,0897fh,09004h,086a1h,09058h,09092h,09092h	; 7db6
	defw 08705h,0872dh,08755h,08084h,080eeh,08150h,081aah,0820ch	; 7dc6
	defw 08266h,082a8h,082dah,08304h,08344h,08398h,08705h,08705h	; 7dd6
	defw 08705h,0872dh,08755h	; 7de6

; ----------------------------------------------------------------------
; DATOS rutas_der: 67 punteros: los pasos hacia la derecha
;   0x7dec..0x7e72  (134 bytes)
DATA_rutas_der:
	defw 083b9h,083b9h,083b9h,083b9h,08585h,08601h,084d4h,0851eh	; 7dec
	defw 0840eh,0847eh,0863dh,08673h,086bbh,086edh,0877fh,087c8h	; 7dfc
	defw 08823h,088d2h,08935h,08a6eh,08a6eh,089abh,089feh,08a24h	; 7e0c
	defw 08a6eh,08a6eh,08c89h,08e24h,08f44h,083b9h,08585h,08601h	; 7e1c
	defw 086bbh,08935h,0901ch,083b9h,0877fh,08823h,08f44h,09046h	; 7e2c
	defw 088d2h,086edh,089abh,0901ch,086bbh,09064h,090d4h,090d4h	; 7e3c
	defw 08715h,0873dh,08765h,08585h,08f44h,083b9h,083b9h,08585h	; 7e4c
	defw 08f44h,083b9h,083b9h,08585h,08f44h,083b9h,08715h,0873dh	; 7e5c
	defw 08715h,0873dh,08765h	; 7e6c

; ----------------------------------------------------------------------
; DATOS rutas_cuadros: 67 punteros: cuantos cuadros dura cada tramo
;   0x7e72..0x7ef8  (134 bytes)
DATA_rutas_cuadros:
	defw 083a2h,083a2h,083a2h,083a2h,0853ch,085b8h,084aah,084f0h	; 7e72
	defw 083c9h,0843ch,08634h,08643h,08693h,086d5h,08775h,087a7h	; 7e82
	defw 087deh,08851h,08928h,08a2ch,08a2ch,08969h,089d7h,08a18h	; 7e92
	defw 08a2ch,08a2ch,08a9ah,08dd3h,08e5ah,083a2h,0853ch,085b8h	; 7ea2
	defw 08693h,08928h,08ff8h,083a2h,08775h,087deh,08e5ah,09034h	; 7eb2
	defw 08851h,086d5h,08969h,08ff8h,08693h,09052h,09070h,09070h	; 7ec2
	defw 086fdh,08725h,0874dh,07ef8h,07f2dh,07f5eh,07f8bh,07fbch	; 7ed2
	defw 07fe9h,08009h,08022h,08037h,08057h,08081h,08022h,08037h	; 7ee2
	defw 086fdh,08725h,0874dh	; 7ef2

; ----------------------------------------------------------------------
; DATOS cuadros_monedas: Los tramos de las monedas: once caidas, una por banda
;   de altura
;   0x7ef8..0x8084  (396 bytes)
DATA_cuadros_monedas:
	defb 004h,012h,00eh,004h,004h,00eh,00ch,004h,004h,00ch,00ah,004h,004h,00ah,008h,004h	; 7ef8  ................
	defb 004h,008h,006h,004h,004h,006h,004h,004h,004h,004h,002h,004h,004h,002h,002h,002h	; 7f08  ................
	defb 002h,002h,001h,002h,002h,001h,002h,002h,002h,002h,002h,002h,001h,001h,001h,001h	; 7f18  ................
	defb 002h,002h,002h,002h,0f0h,004h,010h,00ch,004h,004h,00ch,00ah,004h,004h,00ah,008h	; 7f28  ................
	defb 004h,004h,008h,006h,004h,004h,006h,004h,004h,004h,004h,002h,004h,004h,002h,002h	; 7f38  ................
	defb 002h,002h,002h,001h,002h,002h,001h,002h,002h,002h,002h,002h,002h,001h,001h,001h	; 7f48  ................
	defb 001h,002h,002h,002h,002h,0f0h,004h,00eh,00ah,004h,004h,00ah,008h,004h,004h,008h	; 7f58  ................
	defb 006h,004h,004h,006h,004h,004h,004h,004h,002h,004h,004h,002h,002h,002h,002h,002h	; 7f68  ................
	defb 001h,002h,002h,001h,002h,002h,002h,002h,002h,002h,001h,001h,001h,001h,002h,002h	; 7f78  ................
	defb 002h,002h,0f0h,004h,00ch,008h,004h,004h,008h,006h,004h,004h,006h,004h,004h,004h	; 7f88  ................
	defb 004h,002h,004h,004h,002h,002h,002h,002h,002h,001h,002h,002h,001h,001h,001h,001h	; 7f98  ................
	defb 001h,001h,001h,001h,001h,002h,002h,002h,002h,002h,002h,001h,001h,001h,001h,002h	; 7fa8  ................
	defb 002h,002h,002h,0f0h,004h,00ah,006h,004h,004h,006h,004h,004h,004h,004h,002h,004h	; 7fb8  ................
	defb 004h,002h,002h,002h,002h,002h,001h,002h,002h,001h,001h,001h,001h,001h,001h,001h	; 7fc8  ................
	defb 001h,001h,002h,002h,002h,002h,002h,002h,001h,001h,001h,001h,002h,002h,002h,002h	; 7fd8  ................
	defb 0ffh,004h,008h,004h,004h,004h,004h,002h,004h,004h,002h,002h,002h,002h,002h,001h	; 7fe8  ................
	defb 002h,002h,001h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; 7ff8  ................
	defb 0ffh,004h,006h,002h,004h,004h,002h,002h,002h,002h,002h,001h,002h,002h,001h,002h	; 8008  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,0ffh,004h,004h,002h,002h,002h,002h	; 8018  ................
	defb 001h,002h,002h,001h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,0ffh,007h	; 8028  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; 8038  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,0c8h,004h	; 8048  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; 8058  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h,002h	; 8068  ................
	defb 002h,002h,002h,002h,002h,002h,002h,002h,0c8h,0ffh,064h,064h	; 8078  ..........dd

; ----------------------------------------------------------------------
; DATOS pasos_monedas: Los (dy, dx) de esas once caidas
;   0x8084..0x83a2  (798 bytes)
DATA_pasos_monedas:
	defb 004h,000h,008h,000h,0f8h,000h,0fch,000h,004h,000h,008h,000h,0f8h,000h,0fch,000h	; 8084  ................
	defb 004h,000h,008h,000h,0f8h,000h,0fch,000h,004h,000h,008h,000h,0f8h,000h,0fch,000h	; 8094  ................
	defb 004h,000h,008h,000h,0f8h,000h,0fch,000h,004h,000h,008h,000h,0f8h,000h,0fch,000h	; 80a4  ................
	defb 004h,000h,008h,000h,0f8h,000h,0fch,000h,004h,000h,008h,000h,0f8h,000h,0fch,000h	; 80b4  ................
	defb 004h,000h,008h,000h,0f8h,000h,0fch,000h,004h,000h,008h,000h,0fch,000h,004h,000h	; 80c4  ................
	defb 0fch,000h,004h,000h,0fch,000h,004h,000h,0fch,000h,004h,000h,0fch,000h,004h,000h	; 80d4  ................
	defb 0feh,000h,002h,000h,0feh,000h,002h,000h,000h,000h,004h,000h,008h,000h,0f8h,000h	; 80e4  ................
	defb 0fch,000h,004h,000h,008h,000h,0f8h,000h,0fch,000h,004h,000h,008h,000h,0f8h,000h	; 80f4  ................
	defb 0fch,000h,004h,000h,008h,000h,0f8h,000h,0fch,000h,004h,000h,008h,000h,0f8h,000h	; 8104  ................
	defb 0fch,000h,004h,000h,008h,000h,0f8h,000h,0fch,000h,004h,000h,008h,000h,0f8h,000h	; 8114  ................
	defb 0fch,000h,004h,000h,008h,000h,0f8h,000h,0fch,000h,004h,000h,008h,000h,0fch,000h	; 8124  ................
	defb 004h,000h,0fch,000h,004h,000h,0fch,000h,004h,000h,0fch,000h,004h,000h,0fch,000h	; 8134  ................
	defb 004h,000h,0feh,000h,002h,000h,0feh,000h,002h,000h,000h,000h,004h,000h,008h,000h	; 8144  ................
	defb 0f8h,000h,0fch,000h,004h,000h,008h,000h,0f8h,000h,0fch,000h,004h,000h,008h,000h	; 8154  ................
	defb 0f8h,000h,0fch,000h,004h,000h,008h,000h,0f8h,000h,0fch,000h,004h,000h,008h,000h	; 8164  ................
	defb 0f8h,000h,0fch,000h,004h,000h,008h,000h,0f8h,000h,0fch,000h,004h,000h,008h,000h	; 8174  ................
	defb 0f8h,000h,0fch,000h,004h,000h,008h,000h,0fch,000h,004h,000h,0fch,000h,004h,000h	; 8184  ................
	defb 0fch,000h,004h,000h,0fch,000h,004h,000h,0fch,000h,004h,000h,0feh,000h,002h,000h	; 8194  ................
	defb 0feh,000h,002h,000h,000h,000h,004h,000h,008h,000h,0f8h,000h,0fch,000h,004h,000h	; 81a4  ................
	defb 008h,000h,0f8h,000h,0fch,000h,004h,000h,008h,000h,0f8h,000h,0fch,000h,004h,000h	; 81b4  ................
	defb 008h,000h,0f8h,000h,0fch,000h,004h,000h,008h,000h,0f8h,000h,0fch,000h,004h,000h	; 81c4  ................
	defb 008h,000h,0f8h,000h,0fch,000h,004h,000h,008h,000h,0f8h,000h,0fch,000h,004h,000h	; 81d4  ................
	defb 008h,000h,0f8h,000h,0fch,000h,004h,000h,008h,000h,0fch,000h,004h,000h,0fch,000h	; 81e4  ................
	defb 004h,000h,0fch,000h,004h,000h,0fch,000h,004h,000h,0fch,000h,004h,000h,0feh,000h	; 81f4  ................
	defb 002h,000h,0feh,000h,002h,000h,000h,000h,004h,000h,008h,000h,0f8h,000h,0fch,000h	; 8204  ................
	defb 004h,000h,008h,000h,0f8h,000h,0fch,000h,004h,000h,008h,000h,0f8h,000h,0fch,000h	; 8214  ................
	defb 004h,000h,008h,000h,0f8h,000h,0fch,000h,004h,000h,008h,000h,0f8h,000h,0fch,000h	; 8224  ................
	defb 004h,000h,008h,000h,0f8h,000h,0fch,000h,004h,000h,008h,000h,0f8h,000h,0fch,000h	; 8234  ................
	defb 004h,000h,008h,000h,0fch,000h,004h,000h,0fch,000h,004h,000h,0fch,000h,004h,000h	; 8244  ................
	defb 0fch,000h,004h,000h,0fch,000h,004h,000h,0feh,000h,002h,000h,0feh,000h,002h,000h	; 8254  ................
	defb 000h,000h,004h,000h,008h,000h,0f8h,000h,0fch,000h,004h,000h,008h,000h,0f8h,000h	; 8264  ................
	defb 0fch,000h,004h,000h,008h,000h,0f8h,000h,0fch,000h,004h,000h,008h,000h,0f8h,000h	; 8274  ................
	defb 0fch,000h,004h,000h,008h,000h,0fch,000h,004h,000h,0fch,000h,004h,000h,0fch,000h	; 8284  ................
	defb 004h,000h,0feh,000h,002h,000h,0feh,000h,002h,000h,0feh,000h,002h,000h,000h,000h	; 8294  ................
	defb 000h,000h,000h,000h,004h,000h,008h,000h,0f8h,000h,0fch,000h,004h,000h,008h,000h	; 82a4  ................
	defb 0f8h,000h,0fch,000h,004h,000h,008h,000h,0f8h,000h,0fch,000h,004h,000h,008h,000h	; 82b4  ................
	defb 0fch,000h,004h,000h,0fch,000h,004h,000h,0fch,000h,004h,000h,0feh,000h,002h,000h	; 82c4  ................
	defb 0feh,000h,002h,000h,000h,000h,004h,000h,008h,000h,0f8h,000h,0fch,000h,004h,000h	; 82d4  ................
	defb 008h,000h,0f8h,000h,0fch,000h,004h,000h,008h,000h,0fch,000h,004h,000h,0fch,000h	; 82e4  ................
	defb 004h,000h,0fch,000h,004h,000h,0feh,000h,002h,000h,0feh,000h,002h,000h,000h,000h	; 82f4  ................
	defb 004h,000h,0fch,000h,004h,000h,0fch,000h,004h,000h,0fch,000h,004h,000h,0fch,000h	; 8304  ................
	defb 004h,000h,0fch,000h,004h,000h,0feh,000h,002h,000h,0feh,000h,002h,000h,0feh,000h	; 8314  ................
	defb 002h,000h,0feh,000h,002h,000h,0feh,000h,002h,000h,0ffh,000h,001h,000h,0ffh,000h	; 8324  ................
	defb 001h,000h,0ffh,000h,001h,000h,0ffh,000h,001h,000h,0ffh,000h,001h,000h,000h,000h	; 8334  ................
	defb 004h,000h,0fch,000h,004h,000h,0fch,000h,004h,000h,0fch,000h,004h,000h,0fch,000h	; 8344  ................
	defb 004h,000h,0fch,000h,004h,000h,0feh,000h,002h,000h,0feh,000h,002h,000h,0feh,000h	; 8354  ................
	defb 002h,000h,0feh,000h,002h,000h,0feh,000h,002h,000h,0feh,000h,002h,000h,0feh,000h	; 8364  ................
	defb 002h,000h,0feh,000h,002h,000h,0feh,000h,002h,000h,0feh,000h,002h,000h,0ffh,000h	; 8374  ................
	defb 001h,000h,0ffh,000h,001h,000h,0ffh,000h,001h,000h,0ffh,000h,001h,000h,0ffh,000h	; 8384  ................
	defb 001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8394  ..............

; ----------------------------------------------------------------------
; DATOS rutas_datos: Las rutas de los enemigos y los globos: listas de
;   duraciones y listas de (dy, dx); un 0 en la duracion da la vuelta al
;   dibujo y la que sigue es la del tramo siguiente
;   0x83a2..0x9116  (3444 bytes)
DATA_rutas_datos:
	defb 00ah,05ch,00fh,000h,00fh,064h,0ffh,001h,000h,000h,0ffh,0ffh,0ffh,000h,000h,0ffh	; 83a2  .\...d..........
	defb 0ffh,000h,0ffh,000h,0f9h,000h,0eeh,001h,000h,000h,001h,0ffh,001h,000h,000h,0ffh	; 83b2  ................
	defb 001h,000h,001h,000h,007h,000h,012h,011h,008h,008h,010h,008h,010h,008h,010h,008h	; 83c2  ................
	defb 008h,008h,010h,008h,010h,008h,010h,008h,008h,008h,010h,008h,0ffh,0ffh,002h,0feh	; 83d2  ................
	defb 000h,0ffh,0feh,0feh,000h,0ffh,002h,0feh,000h,0ffh,0feh,0feh,000h,0ffh,002h,0feh	; 83e2  ................
	defb 000h,0ffh,0feh,0feh,000h,0ffh,002h,0feh,000h,0ffh,0feh,0feh,000h,0ffh,002h,0feh	; 83f2  ................
	defb 000h,0ffh,0feh,0feh,000h,0ffh,002h,0feh,000h,0f8h,000h,0eeh,002h,002h,000h,001h	; 8402  ................
	defb 0feh,002h,000h,001h,002h,002h,000h,001h,0feh,002h,000h,001h,002h,002h,000h,001h	; 8412  ................
	defb 0feh,002h,000h,001h,002h,002h,000h,001h,0feh,002h,000h,001h,002h,002h,000h,001h	; 8422  ................
	defb 0feh,002h,000h,001h,002h,002h,000h,008h,000h,012h,008h,008h,010h,008h,010h,008h	; 8432  ................
	defb 010h,008h,008h,008h,010h,008h,010h,008h,010h,008h,008h,008h,010h,008h,0ffh,0ffh	; 8442  ................
	defb 000h,0ffh,0feh,0feh,000h,0ffh,002h,0feh,000h,0ffh,0feh,0feh,000h,0ffh,002h,0feh	; 8452  ................
	defb 000h,0ffh,0feh,0feh,000h,0ffh,002h,0feh,000h,0ffh,0feh,0feh,000h,0ffh,002h,0feh	; 8462  ................
	defb 000h,0ffh,0feh,0feh,000h,0ffh,002h,0feh,000h,0f8h,000h,0eeh,000h,001h,0feh,002h	; 8472  ................
	defb 000h,001h,002h,002h,000h,001h,0feh,002h,000h,001h,002h,002h,000h,001h,0feh,002h	; 8482  ................
	defb 000h,001h,002h,002h,000h,001h,0feh,002h,000h,001h,002h,002h,000h,001h,0feh,002h	; 8492  ................
	defb 000h,001h,002h,002h,000h,008h,000h,0eeh,007h,007h,007h,007h,008h,008h,008h,008h	; 84a2  ................
	defb 008h,008h,008h,008h,0ffh,0ffh,001h,0fdh,001h,0feh,002h,0fdh,003h,0fdh,005h,0feh	; 84b2  ................
	defb 002h,000h,003h,001h,001h,002h,0ffh,002h,0fbh,003h,0fah,004h,0fch,004h,000h,007h	; 84c2  ................
	defb 000h,012h,001h,003h,001h,002h,002h,003h,003h,003h,005h,002h,002h,000h,003h,0ffh	; 84d2  ................
	defb 001h,0feh,0ffh,0feh,0fbh,0fdh,0fah,0fch,0fch,0fch,000h,0f9h,000h,0eeh,011h,001h	; 84e2  ................
	defb 001h,001h,002h,008h,008h,008h,010h,002h,004h,010h,018h,008h,0ffh,0ffh,001h,0fdh	; 84f2  ................
	defb 001h,0fbh,001h,0fdh,001h,0feh,001h,0ffh,001h,0ffh,003h,0ffh,001h,001h,0ffh,004h	; 8502  ................
	defb 0fdh,005h,0ffh,002h,0ffh,003h,0ffh,005h,000h,007h,000h,012h,001h,003h,001h,005h	; 8512  ................
	defb 001h,003h,001h,002h,001h,001h,001h,001h,003h,001h,001h,0ffh,0ffh,0fch,0fdh,0fbh	; 8522  ................
	defb 0ffh,0feh,0ffh,0fdh,0ffh,0fbh,000h,0f9h,000h,0eeh,008h,010h,008h,010h,008h,010h	; 8532  ................
	defb 008h,010h,008h,010h,008h,010h,008h,010h,008h,010h,008h,010h,008h,010h,0fah,0fah	; 8542  ................
	defb 000h,0ffh,001h,0ffh,000h,0ffh,0ffh,0ffh,000h,0ffh,001h,0ffh,000h,0ffh,0ffh,0ffh	; 8552  ................
	defb 000h,0ffh,001h,0ffh,000h,0ffh,0ffh,0ffh,000h,0ffh,001h,0ffh,000h,0ffh,0ffh,0ffh	; 8562  ................
	defb 000h,0ffh,001h,0ffh,000h,0ffh,0ffh,0ffh,000h,0ffh,001h,0ffh,000h,0ffh,0ffh,0ffh	; 8572  ................
	defb 0fbh,0fbh,0fbh,000h,001h,001h,001h,000h,001h,0ffh,001h,000h,001h,001h,001h,000h	; 8582  ................
	defb 001h,0ffh,001h,000h,001h,001h,001h,000h,001h,0ffh,001h,000h,001h,001h,001h,000h	; 8592  ................
	defb 001h,0ffh,001h,000h,001h,001h,001h,000h,001h,0ffh,001h,000h,001h,001h,001h,000h	; 85a2  ................
	defb 001h,0ffh,001h,005h,005h,005h,008h,010h,008h,010h,008h,010h,008h,010h,008h,010h	; 85b2  ................
	defb 008h,010h,008h,010h,008h,010h,008h,010h,008h,010h,0fah,0fah,000h,0ffh,0ffh,0ffh	; 85c2  ................
	defb 000h,0ffh,001h,0ffh,000h,0ffh,0ffh,0ffh,000h,0ffh,001h,0ffh,000h,0ffh,0ffh,0ffh	; 85d2  ................
	defb 000h,0ffh,001h,0ffh,000h,0ffh,0ffh,0ffh,000h,0ffh,001h,0ffh,000h,0ffh,0ffh,0ffh	; 85e2  ................
	defb 000h,0ffh,001h,0ffh,000h,0ffh,0ffh,0ffh,000h,0ffh,0ffh,0ffh,0fbh,0fbh,0fbh,000h	; 85f2  ................
	defb 001h,0ffh,001h,000h,001h,001h,001h,000h,001h,0ffh,001h,000h,001h,001h,001h,000h	; 8602  ................
	defb 001h,0ffh,001h,000h,001h,001h,001h,000h,001h,0ffh,001h,000h,001h,001h,001h,000h	; 8612  ................
	defb 001h,0ffh,001h,000h,001h,001h,001h,000h,001h,0ffh,001h,000h,001h,0ffh,001h,005h	; 8622  ................
	defb 005h,005h,0ffh,0ffh,0ffh,000h,0ffh,000h,0fbh,000h,0f2h,000h,001h,000h,0fbh,000h	; 8632  ................
	defb 00eh,001h,003h,001h,003h,001h,003h,001h,003h,001h,003h,001h,003h,001h,003h,0c8h	; 8642  ................
	defb 0c8h,0feh,000h,000h,000h,0feh,000h,000h,000h,0feh,000h,000h,000h,0feh,000h,000h	; 8652  ................
	defb 000h,0feh,000h,000h,000h,0feh,000h,000h,000h,0feh,000h,000h,000h,0feh,000h,0feh	; 8662  ................
	defb 000h,0feh,000h,000h,000h,0feh,000h,000h,000h,0feh,000h,000h,000h,0feh,000h,000h	; 8672  ................
	defb 000h,0feh,000h,000h,000h,0feh,000h,000h,000h,0feh,000h,000h,000h,0feh,000h,0feh	; 8682  ................
	defb 000h,06ch,008h,000h,008h,068h,008h,000h,008h,068h,008h,000h,008h,064h,0c8h,000h	; 8692  .l...h...h...d..
	defb 0feh,0ffh,0ffh,000h,000h,0ffh,0ffh,000h,0feh,0ffh,0ffh,000h,000h,0ffh,0ffh,000h	; 86a2  ................
	defb 0feh,0ffh,0ffh,000h,000h,0ffh,0ffh,0ffh,0fdh,000h,002h,0ffh,001h,000h,000h,0ffh	; 86b2  ................
	defb 001h,000h,002h,0ffh,001h,000h,000h,0ffh,001h,000h,002h,0ffh,001h,000h,000h,0ffh	; 86c2  ................
	defb 001h,0ffh,003h,018h,008h,008h,018h,008h,008h,0ffh,0ffh,000h,0feh,002h,002h,0feh	; 86d2  ................
	defb 0feh,000h,0feh,002h,002h,0feh,0feh,000h,0f8h,000h,0eeh,000h,002h,002h,0feh,0feh	; 86e2  ................
	defb 002h,000h,002h,002h,0feh,0feh,002h,000h,008h,000h,012h,018h,008h,008h,018h,008h	; 86f2  ................
	defb 008h,0ffh,0ffh,000h,0feh,002h,0feh,0feh,002h,000h,0feh,002h,0feh,0feh,002h,000h	; 8702  ................
	defb 0f8h,000h,0eeh,000h,002h,002h,002h,0feh,0feh,000h,002h,002h,002h,0feh,0feh,000h	; 8712  ................
	defb 008h,000h,012h,018h,008h,008h,018h,008h,008h,0ffh,0ffh,000h,0feh,0feh,002h,002h	; 8722  ................
	defb 0feh,000h,0feh,0feh,002h,002h,0feh,000h,0f8h,000h,0eeh,000h,002h,0feh,0feh,002h	; 8732  ................
	defb 002h,000h,002h,0feh,0feh,002h,002h,000h,008h,000h,012h,018h,008h,008h,018h,008h	; 8742  ................
	defb 008h,0ffh,0ffh,000h,0feh,0feh,0feh,002h,002h,000h,0feh,0feh,0feh,002h,002h,000h	; 8752  ................
	defb 0f8h,000h,0eeh,000h,002h,0feh,002h,002h,0feh,000h,002h,0feh,002h,002h,0feh,000h	; 8762  ................
	defb 008h,000h,012h,010h,010h,020h,00ah,020h,010h,020h,010h,0ffh,0ffh,000h,001h,000h	; 8772  ..... . . ......
	defb 0ffh,000h,001h,000h,0ffh,000h,001h,000h,0ffh,000h,001h,000h,0ffh,000h,008h,000h	; 8782  ................
	defb 012h,000h,0ffh,000h,001h,000h,0ffh,000h,001h,000h,0ffh,000h,001h,000h,0ffh,000h	; 8792  ................
	defb 001h,000h,0f8h,000h,0eeh,008h,008h,008h,008h,008h,010h,010h,008h,010h,008h,008h	; 87a2  ................
	defb 002h,0ffh,002h,0ffh,002h,0ffh,002h,0ffh,002h,0ffh,001h,0ffh,000h,0ffh,001h,0feh	; 87b2  ................
	defb 001h,0ffh,002h,0ffh,002h,0ffh,002h,001h,002h,001h,002h,001h,002h,001h,002h,001h	; 87c2  ................
	defb 001h,001h,000h,001h,001h,002h,001h,001h,002h,001h,002h,001h,008h,008h,008h,008h	; 87d2  ................
	defb 008h,010h,008h,010h,010h,010h,010h,010h,010h,008h,008h,008h,010h,008h,008h,010h	; 87e2  ................
	defb 010h,008h,010h,002h,0ffh,002h,0ffh,002h,0ffh,002h,0ffh,002h,0ffh,000h,0ffh,0ffh	; 87f2  ................
	defb 0feh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,000h,0ffh,000h,0ffh,0ffh,0feh,0ffh	; 8802  ................
	defb 0feh,0feh,0ffh,0ffh,000h,0feh,001h,0ffh,002h,000h,001h,000h,001h,0ffh,002h,0ffh	; 8812  ................
	defb 001h,002h,001h,002h,001h,002h,001h,002h,001h,002h,001h,000h,001h,0ffh,002h,0ffh	; 8822  ................
	defb 001h,0ffh,001h,0ffh,001h,0ffh,001h,000h,001h,000h,001h,0ffh,002h,0ffh,002h,0feh	; 8832  ................
	defb 001h,0ffh,000h,0feh,0ffh,0ffh,0feh,000h,0ffh,000h,0ffh,0ffh,0feh,0ffh,0ffh,008h	; 8842  ................
	defb 008h,008h,008h,00ch,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h	; 8852  ................
	defb 008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,01ch,010h	; 8862  ................
	defb 008h,00ch,008h,008h,008h,004h,010h,008h,004h,064h,002h,000h,002h,0feh,0feh,0feh	; 8872  .........d......
	defb 001h,0feh,002h,000h,001h,0feh,0ffh,0feh,003h,0feh,002h,000h,001h,0feh,0feh,0feh	; 8882  ................
	defb 002h,0feh,002h,000h,0feh,000h,002h,000h,0feh,000h,002h,000h,0feh,000h,002h,000h	; 8892  ................
	defb 0feh,000h,002h,000h,0feh,000h,002h,000h,0feh,000h,002h,000h,0feh,000h,002h,000h	; 88a2  ................
	defb 0feh,000h,002h,000h,0feh,000h,002h,000h,0feh,000h,001h,002h,0feh,002h,0feh,000h	; 88b2  ................
	defb 0ffh,002h,000h,002h,001h,002h,000h,002h,0feh,000h,000h,002h,002h,002h,0ffh,002h	; 88c2  ................
	defb 002h,000h,002h,002h,0feh,002h,001h,002h,002h,000h,001h,002h,0ffh,002h,003h,002h	; 88d2  ................
	defb 002h,000h,001h,002h,0feh,002h,002h,002h,002h,000h,0feh,000h,002h,000h,0feh,000h	; 88e2  ................
	defb 002h,000h,0feh,000h,002h,000h,0feh,000h,002h,000h,0feh,000h,002h,000h,0feh,000h	; 88f2  ................
	defb 002h,000h,0feh,000h,002h,000h,0feh,000h,002h,000h,0feh,000h,002h,000h,0feh,000h	; 8902  ................
	defb 001h,0feh,0feh,0feh,0feh,000h,0ffh,0feh,000h,0feh,001h,0feh,000h,0feh,0feh,000h	; 8912  ................
	defb 000h,0feh,002h,0feh,0ffh,0feh,008h,008h,008h,008h,008h,01eh,008h,008h,008h,008h	; 8922  ................
	defb 008h,008h,064h,002h,002h,002h,002h,002h,002h,002h,002h,001h,002h,000h,000h,000h	; 8932  ..d.............
	defb 002h,000h,002h,0ffh,002h,0feh,002h,0feh,002h,0feh,002h,0feh,002h,002h,0feh,002h	; 8942  ................
	defb 0feh,002h,0feh,002h,0feh,001h,0feh,000h,000h,000h,0feh,000h,0feh,0ffh,0feh,0feh	; 8952  ................
	defb 0feh,0feh,0feh,0feh,0feh,0feh,0feh,008h,008h,008h,008h,008h,008h,008h,008h,008h	; 8962  ................
	defb 008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,064h,002h,0feh,002h	; 8972  ............d...
	defb 0feh,002h,0feh,002h,0feh,002h,0feh,000h,0feh,000h,0feh,000h,0feh,000h,0feh,000h	; 8982  ................
	defb 0feh,000h,0feh,000h,0feh,0feh,002h,0feh,002h,0feh,002h,0feh,002h,0feh,0feh,0feh	; 8992  ................
	defb 0feh,0ffh,0feh,0ffh,0feh,0ffh,0feh,000h,0feh,002h,002h,002h,002h,002h,002h,002h	; 89a2  ................
	defb 002h,002h,002h,000h,002h,000h,002h,000h,002h,000h,002h,000h,002h,000h,002h,000h	; 89b2  ................
	defb 002h,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,0feh,002h,0feh,002h,0ffh,002h,0ffh	; 89c2  ................
	defb 002h,0ffh,002h,000h,002h,008h,008h,008h,008h,018h,018h,018h,010h,018h,018h,018h	; 89d2  ................
	defb 0ffh,0ffh,000h,0feh,000h,0feh,000h,0feh,000h,0feh,002h,000h,000h,0feh,0feh,000h	; 89e2  ................
	defb 000h,0feh,0feh,000h,000h,0feh,002h,000h,000h,0f8h,000h,0eeh,000h,002h,000h,002h	; 89f2  ................
	defb 000h,002h,000h,002h,002h,000h,000h,002h,0feh,000h,000h,002h,0feh,000h,000h,002h	; 8a02  ................
	defb 002h,000h,000h,008h,000h,012h,020h,030h,0ffh,0ffh,0feh,000h,000h,002h,000h,008h	; 8a12  ...... 0........
	defb 000h,012h,0feh,000h,000h,0feh,000h,0f8h,000h,0eeh,005h,008h,008h,008h,008h,008h	; 8a22  ................
	defb 008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h	; 8a32  ................
	defb 000h,000h,002h,001h,002h,0feh,002h,002h,002h,0feh,002h,002h,002h,0feh,002h,002h	; 8a42  ................
	defb 0feh,0feh,0feh,002h,0feh,0feh,0feh,002h,0feh,0feh,0feh,002h,0feh,0feh,0feh,002h	; 8a52  ................
	defb 0feh,0feh,0feh,002h,0feh,0feh,0feh,002h,0feh,0feh,0feh,002h,000h,000h,002h,001h	; 8a62  ................
	defb 002h,0feh,002h,002h,002h,0feh,002h,002h,002h,0feh,002h,002h,0feh,0feh,0feh,002h	; 8a72  ................
	defb 0feh,0feh,0feh,002h,0feh,0feh,0feh,002h,0feh,0feh,0feh,002h,0feh,0feh,0feh,002h	; 8a82  ................
	defb 0feh,0feh,0feh,002h,0feh,0feh,0feh,002h,004h,004h,004h,002h,002h,004h,001h,004h	; 8a92  ................
	defb 002h,001h,002h,004h,002h,001h,002h,001h,001h,002h,002h,001h,002h,003h,001h,004h	; 8aa2  ................
	defb 001h,003h,002h,001h,002h,002h,001h,001h,002h,001h,002h,004h,002h,001h,002h,004h	; 8ab2  ................
	defb 001h,004h,001h,002h,001h,002h,003h,002h,00ch,002h,001h,002h,001h,002h,002h,001h	; 8ac2  ................
	defb 002h,001h,002h,00ch,002h,003h,004h,002h,002h,004h,001h,004h,002h,001h,002h,004h	; 8ad2  ................
	defb 002h,001h,002h,001h,001h,002h,002h,001h,002h,003h,001h,004h,001h,003h,002h,001h	; 8ae2  ................
	defb 002h,002h,001h,001h,002h,001h,002h,004h,002h,001h,002h,004h,001h,004h,001h,002h	; 8af2  ................
	defb 001h,002h,002h,004h,001h,004h,002h,001h,002h,004h,002h,001h,002h,001h,001h,002h	; 8b02  ................
	defb 002h,001h,002h,003h,001h,004h,001h,003h,002h,001h,002h,002h,001h,001h,002h,001h	; 8b12  ................
	defb 002h,004h,002h,001h,002h,004h,001h,004h,001h,002h,001h,002h,003h,002h,00ch,002h	; 8b22  ................
	defb 001h,002h,001h,002h,002h,001h,002h,001h,002h,00ch,002h,003h,064h,000h,0feh,000h	; 8b32  ............d...
	defb 0feh,000h,0feh,001h,0fch,001h,0f8h,000h,0feh,0ffh,0f8h,0feh,0fch,0ffh,0fdh,0ffh	; 8b42  ................
	defb 0feh,0feh,0fch,0feh,0feh,0fdh,0feh,0feh,0feh,0fch,0ffh,0f8h,0ffh,0f8h,001h,0fch	; 8b52  ................
	defb 001h,0fdh,002h,0feh,001h,0fdh,005h,0ffh,003h,0ffh,008h,000h,002h,001h,008h,001h	; 8b62  ................
	defb 003h,003h,005h,002h,001h,003h,002h,004h,001h,008h,001h,008h,0ffh,004h,0ffh,002h	; 8b72  ................
	defb 0feh,003h,0feh,002h,0feh,002h,0fch,001h,0feh,001h,0fdh,002h,0fch,001h,0f8h,000h	; 8b82  ................
	defb 0feh,0ffh,0f8h,0ffh,0fdh,0ffh,0feh,0fdh,0fch,0fdh,0feh,0fch,0ffh,0feh,0ffh,0fdh	; 8b92  ................
	defb 0feh,0feh,0ffh,0feh,0fdh,0ffh,0feh,0ffh,0fch,001h,0fch,001h,0feh,002h,0fdh,002h	; 8ba2  ................
	defb 0ffh,003h,0feh,002h,0ffh,004h,0ffh,003h,0feh,002h,0feh,001h,0fch,001h,0f8h,000h	; 8bb2  ................
	defb 0feh,0ffh,0f8h,0feh,0fch,0ffh,0fdh,0ffh,0feh,0feh,0fch,0feh,0feh,0fdh,0feh,0feh	; 8bc2  ................
	defb 0feh,0fch,0ffh,0f8h,0ffh,0f8h,001h,0fch,001h,0fdh,002h,0feh,001h,0fdh,005h,0ffh	; 8bd2  ................
	defb 003h,0ffh,008h,000h,002h,001h,008h,001h,003h,003h,005h,002h,001h,003h,002h,004h	; 8be2  ................
	defb 001h,008h,001h,008h,0ffh,004h,0ffh,002h,0feh,003h,0feh,002h,0feh,002h,0fch,001h	; 8bf2  ................
	defb 0feh,001h,0fdh,002h,0fch,001h,0f8h,000h,0feh,0ffh,0f8h,0ffh,0fdh,0ffh,0feh,001h	; 8c02  ................
	defb 0fch,001h,0f8h,000h,0feh,0ffh,0f8h,0feh,0fch,0ffh,0fdh,0ffh,0feh,0feh,0fch,0feh	; 8c12  ................
	defb 0feh,0fdh,0feh,0feh,0feh,0fch,0ffh,0f8h,0ffh,0f8h,001h,0fch,001h,0fdh,002h,0feh	; 8c22  ................
	defb 001h,0fdh,005h,0ffh,003h,0ffh,008h,000h,002h,001h,008h,001h,003h,003h,005h,002h	; 8c32  ................
	defb 001h,003h,002h,004h,001h,008h,001h,008h,0ffh,004h,0ffh,002h,0feh,003h,0feh,002h	; 8c42  ................
	defb 0feh,002h,0fch,001h,0feh,001h,0fdh,002h,0fch,001h,0f8h,000h,0feh,0ffh,0f8h,0ffh	; 8c52  ................
	defb 0fdh,0ffh,0feh,0fdh,0fch,0fdh,0feh,0fch,0ffh,0feh,0ffh,0fdh,0feh,0feh,0ffh,0feh	; 8c62  ................
	defb 0fdh,0ffh,0feh,0ffh,0fch,001h,0fch,001h,0feh,002h,0fdh,002h,0ffh,003h,0feh,002h	; 8c72  ................
	defb 0ffh,004h,0ffh,003h,0feh,002h,0feh,000h,002h,000h,002h,000h,002h,001h,004h,001h	; 8c82  ................
	defb 008h,000h,002h,0ffh,008h,0feh,004h,0ffh,003h,0ffh,002h,0feh,004h,0feh,002h,0fdh	; 8c92  ................
	defb 002h,0feh,002h,0fch,001h,0f8h,001h,0f8h,0ffh,0fch,0ffh,0fdh,0feh,0feh,0ffh,0fdh	; 8ca2  ................
	defb 0fbh,0ffh,0fdh,0ffh,0f8h,000h,0feh,001h,0f8h,001h,0fdh,003h,0fbh,002h,0ffh,003h	; 8cb2  ................
	defb 0feh,004h,0ffh,008h,0ffh,008h,001h,004h,001h,002h,002h,003h,002h,002h,002h,002h	; 8cc2  ................
	defb 004h,001h,002h,001h,003h,002h,004h,001h,008h,000h,002h,0ffh,008h,0ffh,003h,0ffh	; 8cd2  ................
	defb 002h,0fdh,004h,0fdh,002h,0fch,001h,0feh,001h,0fdh,002h,0feh,001h,0feh,003h,0ffh	; 8ce2  ................
	defb 002h,0ffh,004h,001h,004h,001h,002h,002h,003h,002h,001h,003h,002h,002h,001h,004h	; 8cf2  ................
	defb 001h,003h,002h,002h,002h,001h,004h,001h,008h,000h,002h,0ffh,008h,0feh,004h,0ffh	; 8d02  ................
	defb 003h,0ffh,002h,0feh,004h,0feh,002h,0fdh,002h,0feh,002h,0fch,001h,0f8h,001h,0f8h	; 8d12  ................
	defb 0ffh,0fch,0ffh,0fdh,0feh,0feh,0ffh,0fdh,0fbh,0ffh,0fdh,0ffh,0f8h,000h,0feh,001h	; 8d22  ................
	defb 0f8h,001h,0fdh,003h,0fbh,002h,0ffh,003h,0feh,004h,0ffh,008h,0ffh,008h,001h,004h	; 8d32  ................
	defb 001h,002h,002h,003h,002h,002h,002h,002h,004h,001h,002h,001h,003h,002h,004h,001h	; 8d42  ................
	defb 008h,000h,002h,0ffh,008h,0ffh,003h,0ffh,002h,001h,004h,001h,008h,000h,002h,0ffh	; 8d52  ................
	defb 008h,0feh,004h,0ffh,003h,0ffh,002h,0feh,004h,0feh,002h,0fdh,002h,0feh,002h,0fch	; 8d62  ................
	defb 001h,0f8h,001h,0f8h,0ffh,0fch,0ffh,0fdh,0feh,0feh,0ffh,0fdh,0fbh,0ffh,0fdh,0ffh	; 8d72  ................
	defb 0f8h,000h,0feh,001h,0f8h,001h,0fdh,003h,0fbh,002h,0ffh,003h,0feh,004h,0ffh,008h	; 8d82  ................
	defb 0ffh,008h,001h,004h,001h,002h,002h,003h,002h,002h,002h,002h,004h,001h,002h,001h	; 8d92  ................
	defb 003h,002h,004h,001h,008h,000h,002h,0ffh,008h,0ffh,003h,0ffh,002h,0fdh,004h,0fdh	; 8da2  ................
	defb 002h,0fch,001h,0feh,001h,0fdh,002h,0feh,001h,0feh,003h,0ffh,002h,0ffh,004h,001h	; 8db2  ................
	defb 004h,001h,002h,002h,003h,002h,001h,003h,002h,002h,001h,004h,001h,003h,002h,002h	; 8dc2  ................
	defb 002h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h	; 8dd2  ................
	defb 008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,000h,0feh,000h,0feh	; 8de2  ................
	defb 000h,0feh,002h,000h,000h,0feh,000h,0feh,002h,000h,000h,0feh,000h,0feh,002h,000h	; 8df2  ................
	defb 000h,0feh,000h,0feh,002h,000h,000h,0feh,000h,0feh,000h,0feh,0feh,000h,000h,002h	; 8e02  ................
	defb 000h,002h,000h,002h,002h,000h,000h,0feh,000h,0feh,000h,0feh,000h,0feh,000h,0feh	; 8e12  ................
	defb 000h,0feh,000h,002h,000h,002h,000h,002h,002h,000h,000h,002h,000h,002h,002h,000h	; 8e22  ................
	defb 000h,002h,000h,002h,002h,000h,000h,002h,000h,002h,002h,000h,000h,002h,000h,002h	; 8e32  ................
	defb 000h,002h,0feh,000h,000h,002h,000h,002h,000h,002h,002h,000h,000h,002h,000h,002h	; 8e42  ................
	defb 000h,002h,000h,002h,000h,002h,000h,002h,008h,008h,008h,014h,001h,005h,001h,005h	; 8e52  ................
	defb 001h,001h,005h,001h,005h,001h,001h,005h,001h,014h,001h,005h,001h,005h,001h,001h	; 8e62  ................
	defb 005h,001h,005h,001h,001h,005h,001h,014h,001h,005h,001h,005h,001h,001h,005h,001h	; 8e72  ................
	defb 005h,001h,001h,005h,001h,014h,001h,005h,001h,005h,001h,001h,005h,001h,005h,001h	; 8e82  ................
	defb 001h,005h,001h,014h,001h,005h,001h,005h,001h,001h,005h,001h,005h,001h,001h,005h	; 8e92  ................
	defb 001h,014h,001h,005h,001h,005h,000h,0feh,000h,0feh,000h,0feh,000h,000h,001h,003h	; 8ea2  ................
	defb 000h,000h,0feh,003h,000h,000h,0feh,001h,0fdh,001h,000h,000h,0fdh,0ffh,000h,000h	; 8eb2  ................
	defb 0feh,0ffh,0feh,0fdh,000h,000h,0ffh,0fdh,000h,000h,001h,003h,000h,000h,0feh,003h	; 8ec2  ................
	defb 000h,000h,0feh,001h,0fdh,001h,000h,000h,0fdh,0ffh,000h,000h,0feh,0ffh,0feh,0fdh	; 8ed2  ................
	defb 000h,000h,0ffh,0fdh,000h,000h,001h,003h,000h,000h,0feh,003h,000h,000h,0feh,001h	; 8ee2  ................
	defb 0fdh,001h,000h,000h,0fdh,0ffh,000h,000h,0feh,0ffh,0feh,0fdh,000h,000h,0ffh,0fdh	; 8ef2  ................
	defb 000h,000h,001h,003h,000h,000h,0feh,003h,000h,000h,0feh,001h,0fdh,001h,000h,000h	; 8f02  ................
	defb 0fdh,0ffh,000h,000h,0feh,0ffh,0feh,0fdh,000h,000h,0ffh,0fdh,000h,000h,001h,003h	; 8f12  ................
	defb 000h,000h,0feh,003h,000h,000h,0feh,001h,0fdh,001h,000h,000h,0fdh,0ffh,000h,000h	; 8f22  ................
	defb 0feh,0ffh,0feh,0fdh,000h,000h,0ffh,0fdh,000h,000h,001h,003h,000h,000h,0feh,003h	; 8f32  ................
	defb 000h,000h,000h,002h,000h,002h,000h,002h,000h,000h,001h,0fdh,000h,000h,0feh,0fdh	; 8f42  ................
	defb 000h,000h,0feh,0ffh,0fdh,0ffh,000h,000h,0fdh,001h,000h,000h,0feh,001h,0feh,003h	; 8f52  ................
	defb 000h,000h,0ffh,003h,000h,000h,001h,0fdh,000h,000h,0feh,0fdh,000h,000h,0feh,0ffh	; 8f62  ................
	defb 0fdh,0ffh,000h,000h,0fdh,001h,000h,000h,0feh,001h,0feh,003h,000h,000h,0ffh,003h	; 8f72  ................
	defb 000h,000h,001h,0fdh,000h,000h,0feh,0fdh,000h,000h,0feh,0ffh,0fdh,0ffh,000h,000h	; 8f82  ................
	defb 0fdh,001h,000h,000h,0feh,001h,0feh,003h,000h,000h,0ffh,003h,000h,000h,001h,0fdh	; 8f92  ................
	defb 000h,000h,0feh,0fdh,000h,000h,0feh,0ffh,0fdh,0ffh,000h,000h,0fdh,001h,000h,000h	; 8fa2  ................
	defb 0feh,001h,0feh,003h,000h,000h,0ffh,003h,000h,000h,001h,0fdh,000h,000h,0feh,0fdh	; 8fb2  ................
	defb 000h,000h,0feh,0ffh,0fdh,0ffh,000h,000h,0fdh,001h,000h,000h,0feh,001h,0feh,003h	; 8fc2  ................
	defb 000h,000h,001h,0fdh,000h,000h,0feh,0fdh,000h,000h,0feh,0ffh,0fdh,0ffh,000h,000h	; 8fd2  ................
	defb 0fdh,001h,000h,000h,0feh,001h,0feh,003h,000h,000h,0ffh,003h,000h,000h,001h,0fdh	; 8fe2  ................
	defb 000h,000h,0feh,0fdh,000h,000h,018h,018h,020h,018h,010h,018h,010h,018h,020h,018h	; 8ff2  ........ ..... .
	defb 0ffh,0ffh,002h,000h,000h,0feh,0feh,000h,000h,0feh,0feh,000h,000h,0feh,002h,000h	; 9002  ................
	defb 000h,0feh,002h,000h,000h,0feh,000h,0f8h,000h,0eeh,002h,000h,000h,002h,0feh,000h	; 9012  ................
	defb 000h,002h,0feh,000h,000h,002h,002h,000h,000h,002h,002h,000h,000h,002h,000h,008h	; 9022  ................
	defb 000h,012h,014h,018h,010h,014h,008h,0c8h,000h,000h,000h,0feh,0feh,000h,000h,000h	; 9032  ................
	defb 002h,000h,0feh,000h,000h,000h,000h,002h,0feh,000h,000h,000h,002h,000h,0feh,000h	; 9042  ................
	defb 014h,018h,010h,014h,008h,0c8h,000h,000h,000h,0feh,002h,000h,000h,000h,0feh,000h	; 9052  ................
	defb 0feh,000h,000h,000h,000h,002h,002h,000h,000h,000h,0feh,000h,0feh,000h,010h,010h	; 9062  ................
	defb 008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h	; 9072  ................
	defb 008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,004h,004h,004h,064h	; 9082  ...............d
	defb 001h,000h,001h,000h,002h,001h,001h,001h,0ffh,001h,0feh,001h,0ffh,001h,001h,001h	; 9092  ................
	defb 002h,001h,001h,001h,0ffh,001h,0feh,001h,0ffh,001h,001h,001h,002h,001h,001h,001h	; 90a2  ................
	defb 0ffh,001h,0feh,001h,0ffh,001h,001h,001h,002h,001h,001h,001h,0ffh,001h,0feh,001h	; 90b2  ................
	defb 0ffh,001h,001h,001h,002h,001h,001h,001h,0ffh,001h,0fch,002h,0fch,000h,0fch,000h	; 90c2  ................
	defb 0fch,000h,001h,000h,001h,000h,002h,001h,001h,001h,0ffh,001h,0feh,001h,0ffh,001h	; 90d2  ................
	defb 001h,001h,002h,001h,001h,001h,0ffh,001h,0feh,001h,0ffh,001h,001h,001h,002h,001h	; 90e2  ................
	defb 001h,001h,0ffh,001h,0feh,001h,0ffh,001h,001h,001h,002h,001h,001h,001h,0ffh,001h	; 90f2  ................
	defb 0feh,001h,0ffh,001h,001h,001h,002h,001h,001h,001h,0ffh,001h,0fch,002h,0fch,000h	; 9102  ................
	defb 0fch,000h,0fch,000h	; 9112

; ======================================================================
; CODIGO 0x9116..0x92f1  (475 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== DISPAROS Y BOMBAS (DENTRO DE LA INTERRUPCION) =====
; ----------------------------------------------------------------------
armas_cuadro:		; 60 veces por segundo, solo en la ronda, con el jefe y en la ronda 8
	ld a,(0e2f0h)		;9116   ; modo: 0 portada y entrada, 1 ronda, 2 tienda, 3 ronda 8, 4 fin de ronda
	cp 001h		;9119   ; la ronda
	jr z,L_9120		;911b
	cp 003h		;911d   ; la ronda 8
	ret nz			;911f
L_9120:
	ld a,(0ed7bh)		;9120   ; culebra de la ronda 8
	cp 009h		;9123
	ret z			;9125   ; ya es el final
	ld a,(0e841h)		;9126   ; nave: 0 colocar, 1 volando, 2 estallando
	cp 001h		;9129
	ret nz			;912b   ; la nave no vuela
	ld a,(0e840h)		;912c   ; ficha de la nave
	cp 001h		;912f
	ret nz			;9131   ; no esta en juego
	ld a,(0e213h)		;9132   ; ronda (0 a 7)
	cp 007h		;9135
	jr z,L_9144		;9137
	ld a,(0e527h)		;9139   ; 1: esta el jefe
	or a			;913c
	jr z,L_9144		;913d
	ld a,(0f02ah)		;913f   ; la pantalla del jefe esta lista
	or a			;9142
	ret z			;9143   ; la cortina del jefe no ha acabado
L_9144:
	ld ix,0eaf0h		;9144   ; dos bombas y siete disparos
	ld iy,0e4a7h		;9148   ; sprite 2: las bombas
	ld c,009h		;914c
armas_mira:		; Los que no vuelan
	ld a,(ix+000h)		;914e   ; disparo: 0 libre, 1 en vuelo, 2 a borrar
	cp 001h		;9151
	jp z,armas_mira_otro		;9153   ; El siguiente
armas_limpia:		; Ficha a cero y sprite fuera
	push ix		;9156
	pop hl			;9158
	ld a,000h		;9159
	ld b,00ah		;915b
armas_limpia_byte:		; Diez bytes
	ld (hl),a			;915d
	inc hl			;915e
	djnz armas_limpia_byte		;915f
	ld (iy+000h),0c0h		;9161   ; y
armas_mira_otro:		; El siguiente
	ld de,00010h		;9165
	add ix,de		;9168
	ld de,00004h		;916a
	add iy,de		;916d
	dec c			;916f
	jp nz,armas_mira		;9170   ; Los que no vuelan
	call disparos		;9173   ; primero los disparos
	call bombas		;9176   ; bombas: Una bomba en el aire, dos con la doble, y diez cuadros entre una y otra
	ret			;9179
disparos:		; Con el disparo de siete, los siete salen a la vez; con los demas, uno cada vez
	ld ix,0eb10h		;917a   ; fichas de los disparos (7 de 16)
	ld iy,0e4afh		;917e   ; sprite 4: los disparos
	ld a,(0e2e7h)		;9182   ; el arma
	ld (ix+003h),a		;9185   ; arma
	ld a,(ix+003h)		;9188   ; arma
	cp 003h		;918b   ; los siete tiros
	jr nz,disparo_uno		;918d   ; Que disparo es, para el danio
	ld b,007h		;918f
disparos_alguno:		; Queda alguno de los siete en vuelo?
	ld a,(ix+000h)		;9191   ; disparo: 0 libre, 1 en vuelo, 2 a borrar
	or a			;9194
	jr nz,disparos_quedan		;9195   ; Si
	ld de,00010h		;9197
	add ix,de		;919a
	ld de,00004h		;919c
	add iy,de		;919f
	djnz disparos_alguno		;91a1
	ld ix,0eb10h		;91a3   ; fichas de los disparos (7 de 16)
	ld iy,0e4afh		;91a7   ; sprite 4: los disparos
	jr disparo_uno		;91ab
disparos_quedan:		; Si: a moverlos
	ld ix,0eb10h		;91ad   ; fichas de los disparos (7 de 16)
	ld iy,0e4afh		;91b1   ; sprite 4: los disparos
	jp disparos_mueve		;91b5   ; disparos_mueve: Hasta siete
disparo_uno:		; Que disparo es, para el danio
	ld l,(ix+003h)		;91b8   ; arma
	ld h,000h		;91bb
	ld de,09359h		;91bd   ; 5 doble, 6 ancho, 7 laser y 8 siete tiros
	add hl,de			;91c0
	ld a,(hl)			;91c1   ; lo que dice la tabla
	ld (ix+001h),a		;91c2   ; que disparo es (para el danio)
	ld b,007h		;91c5
	ld a,(ix+000h)		;91c7   ; disparo: 0 libre, 1 en vuelo, 2 a borrar
	cp 001h		;91ca
	jp z,disparos_mueve		;91cc   ; en vuelo
	cp 002h		;91cf
	jp z,disparo_borra		;91d1   ; a borrar
	ld a,(0e51fh)		;91d4   ; teclas: 0-3 direcciones, 4 disparo y 5 bomba recien pulsados
	bit 4,a		;91d7   ; el boton, recien pulsado
	ret z			;91d9
disparo_sale:		; Nuevo
	ld a,(ix+003h)		;91da   ; arma
	ld l,a			;91dd
	ld h,000h		;91de
	ld de,09361h		;91e0   ; El efecto de cada arma
	add hl,de			;91e3
	ld a,(hl)			;91e4   ; el efecto del arma
	ld (0f042h),a		;91e5   ; efecto pendiente
	ld (ix+000h),001h		;91e8   ; disparo: 0 libre, 1 en vuelo, 2 a borrar
	ld a,(0e521h)		;91ec   ; hacia donde mira la nave: 1, a la derecha
	ld l,a			;91ef
	ld h,000h		;91f0
	add hl,hl			;91f2
	ld de,09345h		;91f3   ; segun el lado
	add hl,de			;91f6
	ld e,(hl)			;91f7
	inc hl			;91f8
	ld d,(hl)			;91f9   ; DE = la entrada de la tabla
	ld l,(ix+003h)		;91fa   ; arma
	ld h,000h		;91fd
	add hl,hl			;91ff
	add hl,de			;9200   ; y el arma
	ld a,(hl)			;9201   ; que dibujo lleva
	ld (iy+002h),00ch		;9202   ; el hueco 0x0C
	ld (0f040h),a		;9206   ; dibujo del disparo
	ld a,(0e213h)		;9209   ; ronda (0 a 7)
	ld l,a			;920c
	ld h,000h		;920d
	add hl,hl			;920f
	ld de,09315h		;9210   ; Los colores de los disparos, por ronda
	add hl,de			;9213
	ld e,(hl)			;9214
	inc hl			;9215
	ld d,(hl)			;9216   ; DE = la entrada de la tabla
	ld l,(ix+003h)		;9217   ; arma
	ld h,000h		;921a
	add hl,de			;921c
	ld a,(hl)			;921d   ; el color, por ronda y arma
	ld (iy+003h),a		;921e   ; color
	ld a,(0e521h)		;9221   ; hacia donde mira la nave: 1, a la derecha
	ld l,a			;9224
	ld h,000h		;9225
	add hl,hl			;9227
	ld de,0935dh		;9228   ; delante de la nave
	add hl,de			;922b
	ld a,(0e49fh)		;922c   ; sprite 0: y de la nave
	add a,(hl)			;922f   ; su y
	ld (iy+000h),a		;9230   ; y
	inc hl			;9233
	ld a,(0e4a0h)		;9234   ; x de la nave
	add a,(hl)			;9237   ; su x
	ld (iy+001h),a		;9238   ; x
	ld a,(ix+003h)		;923b   ; arma
	cp 003h		;923e   ; los siete tiros
	ret c			;9240   ; los demas, uno solo
	dec b			;9241
	ret z			;9242
	ld de,00010h		;9243
	add ix,de		;9246
	ld de,00004h		;9248
	add iy,de		;924b
	ld (ix+003h),003h		;924d   ; arma
	jp disparo_sale		;9251   ; disparo_sale: Nuevo
disparos_mueve:		; Hasta siete
	ld a,007h		;9254
	ld (0ebc6h),a		;9256   ; disparos por mirar
disparo_mueve:		; Uno
	ld a,(ix+000h)		;9259   ; disparo: 0 libre, 1 en vuelo, 2 a borrar
	or a			;925c
	jp z,disparo_otro		;925d   ; disparo_otro: El siguiente
	cp 002h		;9260
	jp z,disparo_borra		;9262   ; disparo_borra: Libre
	ld a,(ix+006h)		;9265   ; sentido
	or a			;9268
	jp nz,disparo_avanza		;9269   ; ya tiene direccion
	ld a,(0e521h)		;926c   ; hacia donde mira la nave: 1, a la derecha
	ld l,a			;926f
	ld h,000h		;9270
	add hl,hl			;9272
	ld de,092f1h		;9273   ; segun el lado
	add hl,de			;9276   ; cada uno de los siete, la suya; los demas disparos usan la septima, recta
	ld e,(hl)			;9277
	inc hl			;9278
	ld d,(hl)			;9279   ; DE = la entrada de la tabla
	ld a,(0ebc6h)		;927a   ; disparos por mirar
	ld l,a			;927d
	ld h,000h		;927e
	add hl,hl			;9280
	add hl,de			;9281
	ld a,(hl)			;9282   ; lo que dice la tabla
	ld (ix+004h),a		;9283   ; paso en y
	inc hl			;9286
	ld a,(hl)			;9287
	ld (ix+005h),a		;9288   ; paso en x
	ld (ix+006h),001h		;928b   ; sentido
disparo_avanza:		; Su paso
	ld a,(iy+000h)		;928f   ; y
	add a,(ix+004h)		;9292   ; paso en y
	ld (iy+000h),a		;9295   ; y
	ld a,(iy+001h)		;9298   ; x
	add a,(ix+005h)		;929b   ; paso en x
	ld (iy+001h),a		;929e   ; x
	ld a,(iy+001h)		;92a1   ; x
	cp 008h		;92a4   ; por la izquierda
	jp c,disparo_se_sale		;92a6   ; A borrar
	cp 0f2h		;92a9   ; por la derecha
	jp nc,disparo_se_sale		;92ab   ; A borrar
	ld a,(iy+000h)		;92ae   ; y
	cp 00fh		;92b1   ; por arriba
	jp c,disparo_se_sale		;92b3   ; A borrar
	cp 0beh		;92b6   ; por abajo
	jp nc,disparo_se_sale		;92b8   ; A borrar
	ld a,(ix+003h)		;92bb   ; solo el de siete tiene mas
	cp 003h		;92be
	ret nz			;92c0
disparo_otro:		; El siguiente
	ld a,(0ebc6h)		;92c1   ; disparos por mirar
	dec a			;92c4
	ld (0ebc6h),a		;92c5   ; disparos por mirar
	ret z			;92c8
	ld de,00010h		;92c9
	add ix,de		;92cc
	ld de,00004h		;92ce
	add iy,de		;92d1
	jp disparo_mueve		;92d3   ; disparo_mueve: Uno
disparo_se_sale:		; A borrar
	ld (ix+000h),002h		;92d6   ; disparo: 0 libre, 1 en vuelo, 2 a borrar
	jr disparo_otro		;92da
disparo_borra:		; Libre
	ld (ix+000h),000h		;92dc   ; disparo: 0 libre, 1 en vuelo, 2 a borrar
	ld (iy+000h),0c0h		;92e0   ; y
	ld (ix+006h),000h		;92e4   ; sentido
	ld a,(ix+003h)		;92e8   ; arma
	cp 003h		;92eb
	ret nz			;92ed
	jp disparo_otro		;92ee

; ----------------------------------------------------------------------
; DATOS disparo_paso_dir: Los pasos, mirando a la izquierda y a la derecha
;   0x92f1..0x92f5  (4 bytes)
DATA_disparo_paso_dir:
	defw 09305h,092f5h	; 92f1  -> 0x9305 DATA_disparo_paso

; ----------------------------------------------------------------------
; DATOS disparo_paso: (dy, dx): el primero no se usa, seis en abanico y el
;   recto, de 12 puntos
;   0x92f5..0x9315  (32 bytes)
DATA_disparo_paso:
	defb 000h,000h	; 92f5
	defb 0fah,008h	; 92f7
	defb 0fdh,00bh	; 92f9
	defb 0ffh,00ch	; 92fb
	defb 001h,00ch	; 92fd
	defb 003h,00bh	; 92ff
	defb 006h,008h	; 9301
	defb 000h,00ch	; 9303
	defb 000h,000h	; 9305
	defb 0fah,0f8h	; 9307
	defb 0fdh,0f5h	; 9309
	defb 0ffh,0f4h	; 930b
	defb 001h,0f4h	; 930d
	defb 003h,0f5h	; 930f
	defb 006h,0f8h	; 9311
	defb 000h,0f4h	; 9313

; ----------------------------------------------------------------------
; DATOS disparo_color_dir: Los colores de los disparos, por ronda
;   0x9315..0x9325  (16 bytes)
DATA_disparo_color_dir:
	defw 09325h,09329h,0932dh,09331h,09335h,09339h,0933dh,09341h	; 9315

; ----------------------------------------------------------------------
; DATOS disparo_color: Disparo doble, ancho, laser y siete tiros
;   0x9325..0x9345  (32 bytes)
DATA_disparo_color:
	defb 004h,006h,006h,004h	; 9325
	defb 004h,00ah,00ah,004h	; 9329
	defb 004h,006h,006h,004h	; 932d
	defb 002h,00ah,00ah,002h	; 9331
	defb 002h,00ah,00ah,002h	; 9335
	defb 00ch,006h,006h,00ch	; 9339
	defb 00ch,006h,006h,00ch	; 933d
	defb 006h,006h,006h,006h	; 9341

; ----------------------------------------------------------------------
; DATOS disparo_dibujo_dir: Los dibujos, mirando a la izquierda y a la derecha
;   0x9345..0x9349  (4 bytes)
DATA_disparo_dibujo_dir:
	defw 09351h,09349h	; 9345  -> 0x9351 DATA_disparo_dibujo

; ----------------------------------------------------------------------
; DATOS disparo_dibujo: Que dibujo lleva cada arma, por dos
;   0x9349..0x9359  (16 bytes)
DATA_disparo_dibujo:
	defb 000h,004h,004h,006h,002h,006h,006h,004h	; 9349  ........
	defb 000h,004h,004h,006h,002h,006h,006h,004h	; 9351  ........

; ----------------------------------------------------------------------
; DATOS disparo_clase: 5 doble, 6 ancho, 7 laser y 8 siete tiros
;   0x9359..0x935d  (4 bytes)
DATA_disparo_clase:
	defb 005h,006h,007h,008h	; 9359

; ----------------------------------------------------------------------
; DATOS disparo_desde: (dy, dx) desde la nave, mirando a la izquierda y a la
;   derecha
;   0x935d..0x9361  (4 bytes)
DATA_disparo_desde:
	defb 008h,0f0h	; 935d
	defb 008h,010h	; 935f

; ----------------------------------------------------------------------
; DATOS disparo_efecto: El efecto de cada arma: 9, 0x14, 0x0E y 9
;   0x9361..0x9365  (4 bytes)
DATA_disparo_efecto:
	defb 009h,014h,00eh,009h	; 9361

; ======================================================================
; CODIGO 0x9365..0x95c0  (603 bytes)
; ======================================================================


bombas:		; Una bomba en el aire, dos con la doble, y diez cuadros entre una y otra
	ld ix,0eaf0h		;9365   ; fichas de las bombas (2 de 16)
	ld iy,0e4a7h		;9369   ; sprite 2: las bombas
	ld a,(0ebd2h)		;936d   ; cuadros hasta poder soltar otra bomba
	or a			;9370
	jr z,L_9377		;9371   ; ya puede salir otra
	dec a			;9373
	ld (0ebd2h),a		;9374   ; cuadros hasta poder soltar otra bomba
L_9377:
	ld a,(0ebc7h)		;9377   ; la bomba de fuego arde
	or a			;937a
	jp nz,llamas		;937b   ; la bomba de fuego esta ardiendo
	ld b,001h		;937e
	ld a,(0e2e6h)		;9380   ; bomba: 0 sencilla, 1 doble, 2 fuego, 3 inteligente, 4 pesada
	cp 001h		;9383   ; la doble
	jp nz,bomba		;9385   ; Una
	ld b,002h		;9388
bomba:		; Una
	ld a,(ix+000h)		;938a   ; disparo: 0 libre, 1 en vuelo, 2 a borrar
	cp 001h		;938d
	jp z,bomba_vuela		;938f   ; en vuelo
	cp 002h		;9392
	jp z,bomba_borra		;9394   ; a borrar
	ld a,(0e51fh)		;9397   ; teclas: 0-3 direcciones, 4 disparo y 5 bomba recien pulsados
	bit 5,a		;939a   ; el boton de bomba, recien pulsado
	jp z,bomba_otra		;939c   ; bomba_otra: La segunda
	ld a,(0ebd2h)		;939f   ; cuadros hasta poder soltar otra bomba
	or a			;93a2
	jr z,bomba_sale		;93a3   ; Sonido 0x0A
	ret			;93a5   ; muy pronto
bomba_sale:		; Sonido 0x0A
	ld a,00ah		;93a6
	ld (0f042h),a		;93a8   ; efecto pendiente
	ld (ix+000h),001h		;93ab   ; disparo: 0 libre, 1 en vuelo, 2 a borrar
	ld a,(0e2e6h)		;93af   ; bomba: 0 sencilla, 1 doble, 2 fuego, 3 inteligente, 4 pesada
	ld (ix+002h),a		;93b2   ; bomba
	ld (ix+001h),a		;93b5   ; que disparo es (para el danio)
	or a			;93b8
	jp z,bomba_desde		;93b9   ; la sencilla no se gasta
	cp 001h		;93bc
	jp z,bomba_desde		;93be   ; ni la doble
	ld hl,0e295h		;93c1   ; las de fuego, inteligentes y pesadas estan en las fichas 7 y siguientes
bomba_ficha:		; Su ficha de la tienda
	dec a			;93c4
	jp z,bomba_gasta		;93c5   ; Vuelve a la venta, y queda una menos
	ld de,00010h		;93c8
	add hl,de			;93cb
	jp bomba_ficha		;93cc
bomba_gasta:		; Vuelve a la venta, y queda una menos; no mira si ya eran cero
	ld (hl),001h		;93cf
	ld de,0000ch		;93d1
	add hl,de			;93d4
	dec (hl)			;93d5
bomba_desde:		; Sale de debajo de la nave
	ld (ix+008h),000h		;93d6   ; punto de la caida
	ld hl,095c0h		;93da   ; Mirando a la izquierda y a la derecha
	ld a,(0e521h)		;93dd   ; segun el lado
	or a			;93e0
	jp z,bomba_tabla		;93e1   ; Cuatro bytes por bomba
	ld de,00014h		;93e4
	add hl,de			;93e7
bomba_tabla:		; Cuatro bytes por bomba: dy, dx, dibujo y uno que no se lee
	ld a,(ix+002h)		;93e8   ; bomba
	sla a		;93eb
	sla a		;93ed
	ld e,a			;93ef
	ld d,000h		;93f0
	add hl,de			;93f2
	ld de,0e49fh		;93f3   ; sprite 0: y de la nave
	cp 010h		;93f6   ; la pesada
	jp nz,bomba_y		;93f8   ; La y de la nave mas lo suyo
	ld (iy+000h),000h		;93fb   ; cae desde arriba del todo
	jp bomba_x		;93ff
bomba_y:		; La y de la nave mas lo suyo
	ld a,(de)			;9402
	add a,(hl)			;9403
	ld (iy+000h),a		;9404   ; y
bomba_x:		; La x de la nave mas lo suyo
	inc hl			;9407
	inc de			;9408
	ld a,(de)			;9409
	add a,(hl)			;940a
	ld (iy+001h),a		;940b   ; x
	inc hl			;940e
	ld a,(hl)			;940f
	ld (iy+002h),010h		;9410   ; el hueco 0x10
	ld (0f041h),a		;9414   ; dibujo de la bomba
	ld a,(0e213h)		;9417   ; ronda (0 a 7)
	ld l,a			;941a
	ld h,000h		;941b
	add hl,hl			;941d
	ld de,09637h		;941e   ; Colores de las bombas, por ronda
	add hl,de			;9421
	ld e,(hl)			;9422
	inc hl			;9423
	ld d,(hl)			;9424   ; DE = la entrada de la tabla
	ld l,(ix+003h)		;9425   ; arma
	ld h,000h		;9428
	add hl,de			;942a
	ld a,(hl)			;942b   ; el color, por ronda; el tipo no llega a mirarse
	ld (iy+003h),a		;942c   ; color
	ld a,00ah		;942f   ; diez cuadros
	ld (0ebd2h),a		;9431   ; cuadros hasta poder soltar otra bomba
	jp bomba		;9434   ; bomba: Una
bomba_vuela:		; Un paso cada dos cuadros
	inc (ix+007h)		;9437   ; cuadros
	ld a,(ix+007h)		;943a   ; cuadros
	cp 002h		;943d
	jp c,bomba_otra		;943f   ; bomba_otra: La segunda
	ld (ix+007h),000h		;9442   ; cuadros
	ld a,(0ebc7h)		;9446   ; la bomba de fuego arde
	or a			;9449
	jp nz,llamas		;944a   ; llamas: La bomba de fuego abierta
	ld a,(ix+002h)		;944d   ; bomba
	cp 003h		;9450
	ret z			;9452   ; la inteligente ya la ha cogido 0x655C
	cp 004h		;9453
	jp nz,bomba_lado		;9455   ; la pesada
	ld (ix+008h),012h		;9458   ; cae a toda velocidad
bomba_lado:		; El lado que miraba la nave al soltarla
	ld a,(ix+000h)		;945c   ; disparo: 0 libre, 1 en vuelo, 2 a borrar
	cp 001h		;945f
	jp nz,bomba_otra		;9461   ; bomba_otra: La segunda
	ld a,(ix+009h)		;9464   ; sentido ya tomado
	or a			;9467
	jp nz,bomba_cae		;9468   ; La curva de caida
	ld a,(0e521h)		;946b   ; hacia donde mira la nave: 1, a la derecha
	ld (ix+006h),a		;946e   ; sentido
	ld (ix+009h),001h		;9471   ; sentido ya tomado
bomba_cae:		; La curva de caida
	ld hl,095e8h		;9475   ; La curva de caida hacia la izquierda, 19 puntos
	ld a,(ix+006h)		;9478   ; sentido
	or a			;947b
	jp z,bomba_punto		;947c   ; hacia la izquierda
	ld hl,0960eh		;947f   ; La curva hacia la derecha
bomba_punto:		; El (dy, dx) de este punto
	ld a,(ix+008h)		;9482   ; punto de la caida
	add a,a			;9485
	ld e,a			;9486
	ld d,000h		;9487
	add hl,de			;9489
	ld a,(iy+000h)		;948a   ; y
	add a,(hl)			;948d
	ld (iy+000h),a		;948e   ; y
	inc hl			;9491
	ld a,(iy+001h)		;9492   ; x
	add a,(hl)			;9495
	ld (iy+001h),a		;9496   ; x
	cp 0f0h		;9499
	jp nc,L_94A6		;949b   ; por los lados
	ld a,(iy+000h)		;949e   ; y
	cp 0b0h		;94a1
	jp c,bomba_fuego_mira		;94a3   ; por abajo
L_94A6:
	call limpia_disparo		;94a6   ; limpia_disparo: Ficha a cero y sprite fuera
	jp bomba_otra		;94a9   ; bomba_otra: La segunda
bomba_fuego_mira:		; La de fuego, contra las bases
	ld a,(ix+002h)		;94ac   ; bomba
	cp 002h		;94af
	jp nz,bomba_acelera		;94b1   ; no es la de fuego
	ld c,006h		;94b4
	ld hl,0e2f1h		;94b6   ; las 6 bases (10 bytes cada una)
bomba_fuego_base:		; Una base en pantalla
	ld a,(hl)			;94b9
	cp 001h		;94ba
	jp nz,bomba_fuego_otra		;94bc   ; La siguiente
	ld a,(0e49fh)		;94bf   ; sprite 0: y de la nave
	ld de,00004h		;94c2
	add hl,de			;94c5
	cp (hl)			;94c6
	jp nc,bomba_fuego_resta		;94c7   ; la nave tiene que estar mas alta que la base
	ld a,(0e4a7h)		;94ca   ; sprite 2: las bombas
	cp (hl)			;94cd
	jp nc,bomba_arde		;94ce   ; la bomba ha llegado a la altura de la base: arde
bomba_fuego_resta:		; Vuelta al principio de la ficha
	dec hl			;94d1
	dec hl			;94d2
	dec hl			;94d3
	dec hl			;94d4
bomba_fuego_otra:		; La siguiente
	dec c			;94d5
	jp z,bomba_acelera		;94d6   ; Punto siguiente de la curva
	ld de,0000ah		;94d9
	add hl,de			;94dc
	jp bomba_fuego_base		;94dd
bomba_acelera:		; Punto siguiente de la curva
	inc (ix+008h)		;94e0   ; punto de la caida
	ld a,(ix+008h)		;94e3   ; punto de la caida
	cp 013h		;94e6
	jp c,bomba_otra		;94e8   ; La segunda
	ld (ix+008h),012h		;94eb   ; el ultimo se repite
bomba_otra:		; La segunda
	dec b			;94ef
	ret z			;94f0
	ld de,00010h		;94f1
	add ix,de		;94f4
	ld de,00004h		;94f6
	add iy,de		;94f9
	jp bomba		;94fb   ; bomba: Una
llamas:		; La bomba de fuego abierta: dos llamas que corren por la altura de la base, una a cada lado
	ld b,002h		;94fe
	xor a			;9500
	ld (0ebc8h),a		;9501   ; llamas apagadas
llama:		; Cuatro puntos por cuadro
	ld a,(ix+000h)		;9504   ; disparo: 0 libre, 1 en vuelo, 2 a borrar
	cp 001h		;9507
	jp nz,llama_acaba		;9509   ; Las dos apagadas
	ld l,b			;950c
	ld h,000h		;950d
	ld de,09634h		;950f   ; 0, 4 y -4
	add hl,de			;9512
	ld a,(hl)			;9513   ; lo que dice la tabla
	add a,(iy+001h)		;9514   ; x
	ld (iy+001h),a		;9517   ; una a la derecha y otra a la izquierda
	cp 0f1h		;951a
	jp c,llama_otra		;951c   ; se sale
	call limpia_disparo		;951f   ; limpia_disparo: Ficha a cero y sprite fuera
llama_acaba:		; Las dos apagadas
	ld a,(0ebc8h)		;9522   ; llamas apagadas
	inc a			;9525
	ld (0ebc8h),a		;9526   ; llamas apagadas
	cp 002h		;9529
	jp nz,llama_otra		;952b   ; La otra
	ld a,000h		;952e
	ld (0ebc7h),a		;9530   ; la bomba de fuego arde
	jr llama_otra		;9533
llama_otra:		; La otra
	dec b			;9535
	ret z			;9536
	ld de,00010h		;9537
	add ix,de		;953a
	ld de,00004h		;953c
	add iy,de		;953f
	jp llama		;9541
bomba_borra:		; Libre
	ld a,(ix+000h)		;9544   ; disparo: 0 libre, 1 en vuelo, 2 a borrar
	cp 002h		;9547
	jp nz,bomba_borra_otra		;9549   ; La segunda
	call limpia_disparo		;954c   ; limpia_disparo: Ficha a cero y sprite fuera
bomba_borra_otra:		; La segunda
	dec b			;954f
	ret z			;9550
	ld de,00010h		;9551
	add ix,de		;9554
	ld de,00004h		;9556
	add iy,de		;9559
	jp bomba		;955b   ; bomba: Una
bomba_arde:		; La bomba se convierte en dos llamas
	ld (ix+000h),001h		;955e   ; disparo: 0 libre, 1 en vuelo, 2 a borrar
	ld a,001h		;9562
	ld (0ebc7h),a		;9564   ; la bomba de fuego arde
	ld a,(hl)			;9567   ; la y de la base
	ld (iy+000h),a		;9568   ; y
	ld c,(iy+001h)		;956b   ; x
	ld (iy+002h),014h		;956e   ; dibujo 0x14
	ld (iy+003h),006h		;9572   ; color
	ld de,00010h		;9576
	add ix,de		;9579
	ld de,00004h		;957b
	add iy,de		;957e
	ld (ix+000h),001h		;9580   ; disparo: 0 libre, 1 en vuelo, 2 a borrar
	ld (ix+001h),002h		;9584   ; que disparo es (para el danio)
	ld (ix+002h),002h		;9588   ; bomba
	ld (iy+000h),a		;958c   ; y
	ld (iy+001h),c		;958f   ; x
	ld (iy+002h),018h		;9592   ; dibujo 0x18
	ld (iy+003h),006h		;9596   ; color
	ret			;959a
limpia_disparo:		; Ficha a cero y sprite fuera
	ld (ix+000h),000h		;959b   ; disparo: 0 libre, 1 en vuelo, 2 a borrar
	ld (ix+002h),000h		;959f   ; bomba
	ld (ix+004h),000h		;95a3   ; paso en y
	ld (ix+005h),000h		;95a7   ; paso en x
	ld (ix+006h),000h		;95ab   ; sentido
	ld (ix+007h),000h		;95af   ; cuadros
	ld (ix+008h),000h		;95b3   ; punto de la caida
	ld (ix+009h),000h		;95b7   ; sentido ya tomado
	ld (iy+000h),0c0h		;95bb   ; y
	ret			;95bf

; ----------------------------------------------------------------------
; DATOS bomba_desde_donde: Mirando a la izquierda y a la derecha: dy, dx,
;   dibujo y uno que no se lee, por bomba
;   0x95c0..0x95e8  (40 bytes)
DATA_bomba_desde_donde:
	defb 010h,0f0h,008h,001h	; 95c0
	defb 010h,0f0h,008h,001h	; 95c4
	defb 010h,0f0h,00ah,001h	; 95c8
	defb 010h,0f0h,000h,000h	; 95cc
	defb 000h,000h,00ch,001h	; 95d0
	defb 010h,010h,008h,001h	; 95d4
	defb 010h,010h,008h,001h	; 95d8
	defb 010h,010h,00ah,001h	; 95dc
	defb 010h,010h,000h,000h	; 95e0
	defb 000h,000h,00ch,001h	; 95e4

; ----------------------------------------------------------------------
; DATOS caida_izq: La curva de caida hacia la izquierda, 19 puntos
;   0x95e8..0x960e  (38 bytes)
DATA_caida_izq:
	defb 002h,0fah	; 95e8
	defb 002h,0fah	; 95ea
	defb 003h,0fah	; 95ec
	defb 003h,0fah	; 95ee
	defb 004h,0fah	; 95f0
	defb 005h,0fah	; 95f2
	defb 005h,0fbh	; 95f4
	defb 005h,0fch	; 95f6
	defb 007h,0fbh	; 95f8
	defb 005h,0feh	; 95fa
	defb 004h,0feh	; 95fc
	defb 005h,0feh	; 95fe
	defb 006h,0feh	; 9600
	defb 004h,0ffh	; 9602
	defb 004h,0ffh	; 9604
	defb 005h,0ffh	; 9606
	defb 007h,0ffh	; 9608
	defb 008h,0ffh	; 960a
	defb 008h,000h	; 960c

; ----------------------------------------------------------------------
; DATOS caida_der: La curva hacia la derecha
;   0x960e..0x9634  (38 bytes)
DATA_caida_der:
	defb 002h,006h	; 960e
	defb 002h,006h	; 9610
	defb 003h,006h	; 9612
	defb 003h,006h	; 9614
	defb 004h,006h	; 9616
	defb 005h,006h	; 9618
	defb 005h,005h	; 961a
	defb 005h,003h	; 961c
	defb 007h,005h	; 961e
	defb 005h,002h	; 9620
	defb 004h,002h	; 9622
	defb 005h,002h	; 9624
	defb 006h,002h	; 9626
	defb 004h,001h	; 9628
	defb 004h,001h	; 962a
	defb 005h,001h	; 962c
	defb 007h,001h	; 962e
	defb 008h,001h	; 9630
	defb 008h,000h	; 9632

; ----------------------------------------------------------------------
; DATOS llama_paso: 0, 4 y -4
;   0x9634..0x9637  (3 bytes)
DATA_llama_paso:
	defb 000h,004h,0fch	; 9634

; ----------------------------------------------------------------------
; DATOS bomba_color_dir: Colores de las bombas, por ronda
;   0x9637..0x9647  (16 bytes)
DATA_bomba_color_dir:
	defw 09647h,0964ch,09651h,09656h,0965bh,09660h,09665h,0966ah	; 9637

; ----------------------------------------------------------------------
; DATOS bomba_color: Cinco por ronda
;   0x9647..0x966f  (40 bytes)
DATA_bomba_color:
	defb 004h,004h,006h,000h,004h	; 9647
	defb 004h,004h,00ah,000h,004h	; 964c
	defb 004h,004h,006h,000h,004h	; 9651
	defb 002h,002h,00ah,000h,00ch	; 9656
	defb 002h,002h,00ah,000h,00ch	; 965b
	defb 00ch,00ch,006h,000h,004h	; 9660
	defb 00ch,00ch,006h,000h,004h	; 9665
	defb 009h,009h,009h,000h,009h	; 966a

; ======================================================================
; CODIGO 0x966f..0x96f1  (130 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LOS JEFES =====
; ----------------------------------------------------------------------
jefe_paso:		; Un paso de la pelea
	ld a,(0e527h)		;966f   ; 1: esta el jefe
	or a			;9672
	ret z			;9673   ; no hay jefe
	ld a,(0e841h)		;9674   ; nave: 0 colocar, 1 volando, 2 estallando
	cp 002h		;9677
	ret z			;9679   ; la nave estalla
	ld a,(0e528h)		;967a   ; ya no quedan bases
	or a			;967d
	jr nz,jefe_vivo		;967e   ; Mientras vive
	call marcador		;9680   ; la primera vez
	ld a,001h		;9683
	ld (0e528h),a		;9685   ; ya no quedan bases
	ld iy,0e49fh		;9688   ; la nave, a la izquierda, a media altura
	ld (iy+000h),047h		;968c   ; y
	ld (iy+001h),048h		;9690   ; x
	ld (iy+004h),057h		;9694   ; y de las patas
	ld (iy+005h),048h		;9698   ; x de las patas
jefe_vivo:		; Mientras vive: el tiempo del arma y los choques
	ld a,(0ebe9h)		;969c   ; jefe: 1 vivo, 2 destruido
	cp 002h		;969f
	jr z,jefe_pinta		;96a1   ; Fondo liso, el jefe encima y a la pantalla
	call tiempo_arma		;96a3   ; tiempo_arma: Baja uno cada 28 vueltas
	call golpes_jefe		;96a6   ; con el cuerpo
	call choque_nave_jefe		;96a9   ; la nave contra el cuerpo
jefe_pinta:		; Fondo liso, el jefe encima y a la pantalla
	call fondo_jefe		;96ac   ; fondo_jefe: El bufer, con la letra lisa de la ronda
	call jefe		;96af   ; jefe: Un paso del cuerpo
	call bufer_a_pantalla		;96b2   ; bufer_a_pantalla: Las 22 filas del bufer, a la pantalla, en tres trozos
	ld a,(0ebe9h)		;96b5   ; jefe: 1 vivo, 2 destruido
	cp 002h		;96b8
	jr z,jefe_monedas		;96ba   ; ya esta destruido
	call jefe_piezas		;96bc   ; sus piezas
	ld a,(0e213h)		;96bf   ; ronda (0 a 7)
	cp 002h		;96c2
	ret z			;96c4   ; el jefe 3 lanza sus tiros el solo
	call tiros		;96c5   ; y los tiros
	ret			;96c8
jefe_monedas:		; Destruido: veinte monedas y 150 vueltas para cogerlas
	ld a,(0ebeah)		;96c9   ; jefe: las monedas ya han salido
	or a			;96cc
	jr z,jefe_monedas_salen		;96cd   ; Las veinte
	call enemigos		;96cf   ; enemigos: Un paso de las 20 fichas
	ld hl,(0ebebh)		;96d2   ; jefe: estado, y cuadros que quedan de monedas
	dec hl			;96d5
	ld (0ebebh),hl		;96d6   ; jefe: estado, y cuadros que quedan de monedas
	ld a,l			;96d9
	or h			;96da
	ret nz			;96db   ; quedan
	ld a,004h		;96dc   ; modo 4: fin de ronda
	ld (0e2f0h),a		;96de   ; modo: 0 portada y entrada, 1 ronda, 2 tienda, 3 ronda 8, 4 fin de ronda
	ret			;96e1
jefe_monedas_salen:		; Las veinte
	call veinte_monedas		;96e2   ; veinte_monedas: El jefe se deshace en veinte estallidos que caen como monedas
	ld a,001h		;96e5
	ld (0ebeah),a		;96e7   ; jefe: las monedas ya han salido
	ld hl,00096h		;96ea   ; 150 vueltas
	ld (0ebebh),hl		;96ed   ; jefe: estado, y cuadros que quedan de monedas
	ret			;96f0

; ----------------------------------------------------------------------
; DATOS jefe_borde: Color del borde con cada jefe
;   0x96f1..0x96f9  (8 bytes)
DATA_jefe_borde:
	defb 007h,008h,008h,005h,007h,00eh,003h,00bh	; 96f1  ........

; ======================================================================
; CODIGO 0x96f9..0x970d  (20 bytes)
; ======================================================================


jefe2_golpes:		; Las tres piezas del jefe 2
	ld iy,0e4cbh		;96f9   ; sprite 11: los enemigos
	ld hl,0970dh		;96fd   ; Caja de las piezas del jefe 2
	jp golpes_piezas		;9700
jefe3_golpes:		; Las nueve del jefe 3
	ld iy,0e4e7h		;9703   ; sprite 18: las piezas del jefe 3
	ld hl,09711h		;9707   ; Caja de las piezas del jefe 3
	jp golpes_piezas		;970a

; ----------------------------------------------------------------------
; DATOS jefe2_caja: Caja de las piezas del jefe 2
;   0x970d..0x9711  (4 bytes)
DATA_jefe2_caja:
	defb 0f0h,010h,0f0h,010h	; 970d

; ----------------------------------------------------------------------
; DATOS jefe3_caja: Caja de las piezas del jefe 3
;   0x9711..0x9715  (4 bytes)
DATA_jefe3_caja:
	defb 0f8h,008h,0f8h,008h	; 9711

; ======================================================================
; CODIGO 0x9715..0x9849  (308 bytes)
; ======================================================================


golpes_piezas:		; Cada pieza contra bombas y disparos
	xor a			;9715
	ld (0e540h),a		;9716   ; contador del bucle
	ld ix,0ee3fh		;9719   ; piezas del jefe (9 de 16)
golpes_pieza:		; Viva?
	ld a,(ix+000h)		;971d   ; pieza: 1 viva, 2 destruida
	cp 001h		;9720
	jp nz,golpes_pieza_otra		;9722   ; La siguiente
	ld (0e544h),a		;9725   ; estado, y y x, a variables de paso
	ld a,(iy+000h)		;9728   ; y
	ld (0e542h),a		;972b   ; de paso: y de la pieza
	ld a,(iy+001h)		;972e   ; x
	ld (0e543h),a		;9731   ; de paso: x de la pieza
	call golpe_pieza		;9734   ; los nueve disparos
	ld a,(0e542h)		;9737   ; de paso: y de la pieza
	ld (iy+000h),a		;973a   ; y
	ld a,(0e543h)		;973d   ; de paso: x de la pieza
	ld (iy+001h),a		;9740   ; x
	ld a,(0e544h)		;9743   ; de paso: estado de la pieza
	ld (ix+000h),a		;9746   ; pieza: 1 viva, 2 destruida
golpes_pieza_otra:		; La siguiente; mira siempre nueve
	ld de,00010h		;9749
	add ix,de		;974c
	ld de,00004h		;974e
	add iy,de		;9751
	ld a,(0e540h)		;9753   ; contador del bucle
	inc a			;9756
	ld (0e540h),a		;9757   ; contador del bucle
	cp 009h		;975a
	jp nz,golpes_pieza		;975c   ; Viva?
	ret			;975f
golpe_pieza:		; Los disparos dentro de la caja de la pieza
	push ix		;9760
	push iy		;9762
	ld b,009h		;9764
	ld iy,0e4a7h		;9766   ; sprite 2: las bombas
	ld ix,0eaf0h		;976a   ; fichas de las bombas (2 de 16)
golpe_pieza_disparo:		; En vuelo?
	push hl			;976e
	ld a,(ix+000h)		;976f   ; disparo: 0 libre, 1 en vuelo, 2 a borrar
	cp 001h		;9772
	jp nz,golpe_pieza_otro		;9774   ; golpe_pieza_otro: El disparo siguiente
	ld a,(0e544h)		;9777   ; de paso: estado de la pieza
	cp 001h		;977a
	jp nz,golpe_pieza_otro		;977c   ; la pieza ya ha caido
	ld a,(ix+001h)		;977f   ; que disparo es (para el danio)
	cp 003h		;9782
	jp z,golpe_pieza_da		;9784   ; la bomba inteligente da siempre
	ld a,(0e542h)		;9787   ; de paso: y de la pieza
	add a,(hl)			;978a
	cp (iy+000h)		;978b   ; y
	jp nc,golpe_pieza_otro		;978e   ; por encima
	inc hl			;9791
	ld a,(0e542h)		;9792   ; de paso: y de la pieza
	add a,(hl)			;9795
	cp (iy+000h)		;9796   ; y
	jp c,golpe_pieza_otro		;9799   ; por debajo
	inc hl			;979c
	ld a,(0e543h)		;979d   ; de paso: x de la pieza
	add a,(hl)			;97a0
	cp (iy+001h)		;97a1   ; x
	jp nc,golpe_pieza_otro		;97a4   ; por la izquierda
	inc hl			;97a7
	ld a,(0e543h)		;97a8   ; de paso: x de la pieza
	add a,(hl)			;97ab
	cp (iy+001h)		;97ac   ; x
	jp c,golpe_pieza_otro		;97af   ; por la derecha
golpe_pieza_da:		; Le ha dado
	ld a,(ix+001h)		;97b2   ; que disparo es (para el danio)
	cp 004h		;97b5
	jr z,golpe_pieza_cae		;97b7   ; la bomba pesada no se gasta
	ld (ix+000h),000h		;97b9   ; disparo: 0 libre, 1 en vuelo, 2 a borrar
	ld (iy+000h),0c0h		;97bd   ; y
	ld a,00ch		;97c1   ; sonido 0x0C
	call suena		;97c3   ; suena: Toca el sonido A guardando los registros
	ld hl,0ee3fh		;97c6   ; piezas del jefe (9 de 16)
	ld a,(0e540h)		;97c9   ; contador del bucle
	or a			;97cc
	jp z,golpe_pieza_danio		;97cd   ; El danio se acumula
golpe_pieza_ficha:		; La ficha de la pieza
	ld de,00010h		;97d0
	add hl,de			;97d3
	dec a			;97d4
	jp nz,golpe_pieza_ficha		;97d5   ; La ficha de la pieza
golpe_pieza_danio:		; El danio se acumula
	push hl			;97d8
	ld l,(ix+001h)		;97d9   ; que disparo es (para el danio)
	ld h,000h		;97dc
	ld de,09947h		;97de   ; Danio
	add hl,de			;97e1
	ld a,(hl)			;97e2   ; lo que dice la tabla
	pop hl			;97e3
	ld de,00006h		;97e4
	add hl,de			;97e7
	add a,(hl)			;97e8   ; el danio de ese disparo
	ld (hl),a			;97e9
	push hl			;97ea
	ld a,(0e213h)		;97eb   ; ronda (0 a 7)
	ld l,a			;97ee
	ld h,000h		;97ef
	ld de,09849h		;97f1   ; Lo que aguanta cada pieza, por ronda
	add hl,de			;97f4
	ld a,(hl)			;97f5   ; lo que dice la tabla
	pop hl			;97f6
	cp (hl)			;97f7   ; lo que aguanta: 80 las del jefe 2 y 64 las del 3
	jr nc,golpe_pieza_otro		;97f8   ; El disparo siguiente
golpe_pieza_cae:		; Una menos
	ld a,(0e213h)		;97fa   ; ronda (0 a 7)
	ld l,a			;97fd
	ld h,000h		;97fe
	ld de,0984fh		;9800   ; Cuantas piezas hay que tirar
	add hl,de			;9803   ; cuantas hay que tirar: 3 o 9
	ld a,(0e545h)		;9804   ; piezas del jefe destruidas
	inc a			;9807
	ld (0e545h),a		;9808   ; piezas del jefe destruidas
	cp (hl)			;980b
	jr nz,golpe_pieza_quita		;980c   ; Fuera de la pantalla
	ld a,002h		;980e   ; el jefe, destruido
	ld (0ebe9h),a		;9810   ; jefe: 1 vivo, 2 destruido
	ld a,000h		;9813
	ld (0ebeah),a		;9815   ; jefe: las monedas ya han salido
	call calla		;9818   ; calla: Silencio, guardando los registros
	ld a,(0e214h)		;981b   ; 1: la vuelta final de jefes
	or a			;981e
	jr nz,golpe_pieza_quita		;981f   ; Fuera de la pantalla
	ld a,003h		;9821   ; sonido 3
	call suena		;9823   ; suena: Toca el sonido A guardando los registros
	ld a,004h		;9826   ; 10000 puntos
	call suma_puntos		;9828   ; suma_puntos: Suma a los puntos la cantidad A de la tabla, y al record si se pasa
golpe_pieza_quita:		; Fuera de la pantalla
	ld a,0c0h		;982b
	ld (0e542h),a		;982d   ; de paso: y de la pieza
	ld a,002h		;9830
	ld (0e544h),a		;9832   ; de paso: estado de la pieza
golpe_pieza_otro:		; El disparo siguiente
	pop hl			;9835
	ld de,00010h		;9836
	add ix,de		;9839
	ld de,00004h		;983b
	add iy,de		;983e
	dec b			;9840
	jp nz,golpe_pieza_disparo		;9841   ; golpe_pieza_disparo: En vuelo?
	pop iy		;9844
	pop ix		;9846
	ret			;9848

; ----------------------------------------------------------------------
; DATOS pieza_vida: Lo que aguanta cada pieza, por ronda (solo las rondas 2 y
;   3)
;   0x9849..0x984f  (6 bytes)
DATA_pieza_vida:
	defb 000h,050h,040h,000h,000h,000h	; 9849

; ----------------------------------------------------------------------
; DATOS pieza_cuantas: Cuantas piezas hay que tirar (solo las rondas 2 y 3)
;   0x984f..0x9855  (6 bytes)
DATA_pieza_cuantas:
	defb 000h,003h,009h,000h,000h,000h	; 984f

; ======================================================================
; CODIGO 0x9855..0x9947  (242 bytes)
; ======================================================================


golpes_jefe:		; Los disparos contra el cuerpo, menos en las rondas 2 y 3
	ld a,(0e213h)		;9855   ; ronda (0 a 7)
	cp 001h		;9858
	ret z			;985a   ; el jefe 2 solo sufre en sus piezas
	cp 002h		;985b
	ret z			;985d   ; y el 3 igual
	ld b,009h		;985e
	ld iy,0e4a7h		;9860   ; sprite 2: las bombas
	ld ix,0eaf0h		;9864   ; fichas de las bombas (2 de 16)
golpe_jefe:		; En vuelo?
	ld a,(ix+000h)		;9868   ; disparo: 0 libre, 1 en vuelo, 2 a borrar
	cp 001h		;986b
	jp nz,golpe_jefe_otro		;986d   ; golpe_jefe_otro: El siguiente
	ld a,(ix+001h)		;9870   ; que disparo es (para el danio)
	cp 003h		;9873
	jp z,golpe_jefe_da		;9875   ; la bomba inteligente da siempre
	ld a,(0e213h)		;9878   ; ronda (0 a 7)
	ld l,a			;987b
	ld h,000h		;987c
	add hl,hl			;987e
	ld de,09957h		;987f   ; la caja del jefe
	add hl,de			;9882
	ld e,(hl)			;9883
	inc hl			;9884
	ld d,(hl)			;9885   ; DE = la entrada de la tabla
	ld l,(ix+001h)		;9886   ; que disparo es (para el danio)
	ld h,000h		;9889
	add hl,hl			;988b
	add hl,hl			;988c
	add hl,de			;988d
	ld a,(0ebech)		;988e   ; y del jefe
	add a,(hl)			;9891
	cp (iy+000h)		;9892   ; por encima
	jp nc,golpe_jefe_otro		;9895   ; golpe_jefe_otro: El siguiente
	inc hl			;9898
	ld a,(0ebech)		;9899   ; y del jefe
	add a,(hl)			;989c
	cp (iy+000h)		;989d   ; por debajo
	jp c,golpe_jefe_otro		;98a0   ; golpe_jefe_otro: El siguiente
	inc hl			;98a3
	ld a,(0ebedh)		;98a4   ; x del jefe
	add a,(hl)			;98a7
	cp (iy+001h)		;98a8   ; por la izquierda
	jp nc,golpe_jefe_otro		;98ab   ; golpe_jefe_otro: El siguiente
	inc hl			;98ae
	ld a,(0ebedh)		;98af   ; x del jefe
	add a,(hl)			;98b2
	cp (iy+001h)		;98b3   ; por la derecha
	jp c,golpe_jefe_otro		;98b6   ; golpe_jefe_otro: El siguiente
	ld a,(ix+001h)		;98b9   ; que disparo es (para el danio)
	cp 004h		;98bc
	jp z,jefe_cae		;98be   ; la bomba pesada lo destruye de una
golpe_jefe_da:		; Le ha dado
	ld a,(0e213h)		;98c1   ; ronda (0 a 7)
	cp 001h		;98c4
	jp z,golpe_jefe_gasta		;98c6   ; golpe_jefe_gasta: El disparo se gasta
	cp 002h		;98c9
	jp z,golpe_jefe_gasta		;98cb   ; golpe_jefe_gasta: El disparo se gasta
	ld l,(ix+001h)		;98ce   ; que disparo es (para el danio)
	ld h,000h		;98d1
	ld de,09947h		;98d3   ; Danio
	add hl,de			;98d6   ; el danio de ese disparo
	ld a,(hl)			;98d7   ; lo que dice la tabla
	ld (0e53eh),a		;98d8   ; contador del bucle
	ld a,(0ebfah)		;98db   ; dano que lleva el jefe
	add a,(hl)			;98de   ; se acumula
	ld (0ebfah),a		;98df   ; dano que lleva el jefe
	ld c,a			;98e2
	ld a,(0e213h)		;98e3   ; ronda (0 a 7)
	ld l,a			;98e6
	ld h,000h		;98e7
	ld de,09950h		;98e9   ; Lo que aguanta cada jefe
	add hl,de			;98ec
	ld a,(hl)			;98ed   ; lo que dice la tabla
	cp c			;98ee
	jp c,jefe_cae		;98ef   ; mas que su vida: destruido
	ld a,(0e53eh)		;98f2   ; contador del bucle
	ld c,a			;98f5
	ld a,(0ec02h)		;98f6   ; dano desde el ultimo cambio de color
	add a,c			;98f9
	ld (0ec02h),a		;98fa   ; dano desde el ultimo cambio de color
	cp 01eh		;98fd   ; cada 30 de danio, el color siguiente
	jr c,golpe_jefe_gasta		;98ff   ; El disparo se gasta
	ld a,000h		;9901
	ld (0ec02h),a		;9903   ; dano desde el ultimo cambio de color
	ld hl,0ebf6h		;9906   ; color del jefe (sube con el dano)
	inc (hl)			;9909
	ld a,(hl)			;990a
	cp 005h		;990b   ; cuatro colores
	jr nz,golpe_jefe_gasta		;990d   ; El disparo se gasta
	ld (hl),001h		;990f
	jr golpe_jefe_gasta		;9911
jefe_cae:		; Destruido
	ld a,002h		;9913
	ld (0ebe9h),a		;9915   ; jefe: 1 vivo, 2 destruido
	ld a,000h		;9918
	ld (0ebeah),a		;991a   ; jefe: las monedas ya han salido
	call calla		;991d   ; calla: Silencio, guardando los registros
	ld a,(0e214h)		;9920   ; 1: la vuelta final de jefes
	or a			;9923
	ret nz			;9924   ; en la vuelta de jefes, ni sonido ni puntos
	ld a,003h		;9925   ; sonido 3
	call suena		;9927   ; suena: Toca el sonido A guardando los registros
	ld a,004h		;992a   ; 10000 puntos
	call suma_puntos		;992c   ; suma_puntos: Suma a los puntos la cantidad A de la tabla, y al record si se pasa
	ret			;992f
golpe_jefe_gasta:		; El disparo se gasta
	ld (ix+000h),000h		;9930   ; disparo: 0 libre, 1 en vuelo, 2 a borrar
	ld (iy+000h),0c0h		;9934   ; y
golpe_jefe_otro:		; El siguiente
	ld de,00010h		;9938
	add ix,de		;993b
	ld de,00004h		;993d
	add iy,de		;9940
	dec b			;9942
	jp nz,golpe_jefe		;9943   ; golpe_jefe: En vuelo?
	ret			;9946

; ----------------------------------------------------------------------
; DATOS danio_jefe: Danio: 8, 8, 8 (fuego), 4 (inteligente), de una (pesada),
;   2, 4, 8 y 4
;   0x9947..0x9950  (9 bytes)
DATA_danio_jefe:
	defb 008h,008h,008h,004h,0ffh,002h,004h,008h,004h	; 9947  .........

; ----------------------------------------------------------------------
; DATOS jefe_vida: Lo que aguanta cada jefe
;   0x9950..0x9957  (7 bytes)
DATA_jefe_vida:
	defb 064h,050h,028h,0c8h,064h,0f0h,0f0h	; 9950

; ----------------------------------------------------------------------
; DATOS jefe_caja_dir: Todas las rondas usan la misma caja
;   0x9957..0x9967  (16 bytes)
DATA_jefe_caja_dir:
	defw 09967h,09967h,09967h,09967h,09967h,09967h,09967h,09967h	; 9957

; ----------------------------------------------------------------------
; DATOS jefe_caja: Arriba, abajo, izquierda y derecha, por disparo: iguales
;   para todos
;   0x9967..0x998b  (36 bytes)
DATA_jefe_caja:
	defb 008h,058h,0f8h,030h	; 9967
	defb 008h,058h,0f8h,030h	; 996b
	defb 008h,058h,0f8h,030h	; 996f
	defb 008h,058h,0f8h,030h	; 9973
	defb 008h,058h,0f8h,030h	; 9977
	defb 008h,058h,0f8h,030h	; 997b
	defb 008h,058h,0f8h,030h	; 997f
	defb 008h,058h,0f8h,030h	; 9983
	defb 008h,058h,0f8h,030h	; 9987

; ======================================================================
; CODIGO 0x998b..0x99d7  (76 bytes)
; ======================================================================


choque_nave_jefe:		; La nave contra el cuerpo del jefe
	ld a,(0e841h)		;998b   ; nave: 0 colocar, 1 volando, 2 estallando
	cp 002h		;998e
	ret z			;9990   ; ya estalla
	ld iy,0e49fh		;9991   ; sprite 0: y de la nave
	ld a,(0ebe9h)		;9995   ; jefe: 1 vivo, 2 destruido
	cp 001h		;9998
	ret nz			;999a   ; el jefe ya no esta
	ld a,(0e213h)		;999b   ; ronda (0 a 7)
	ld l,a			;999e
	ld h,000h		;999f
	add hl,hl			;99a1
	add hl,hl			;99a2
	ld de,099d7h		;99a3   ; Arriba, abajo, izquierda y derecha, por ronda
	add hl,de			;99a6   ; la caja de la ronda
	ld a,(0ebech)		;99a7   ; y del jefe
	add a,(hl)			;99aa
	cp (iy+000h)		;99ab   ; y
	jp nc,choque_nave_jefe_no		;99ae   ; por encima
	inc hl			;99b1
	ld a,(0ebech)		;99b2   ; y del jefe
	add a,(hl)			;99b5
	cp (iy+000h)		;99b6   ; y
	jp c,choque_nave_jefe_no		;99b9   ; por debajo
	inc hl			;99bc
	ld a,(0ebedh)		;99bd   ; x del jefe
	add a,(hl)			;99c0
	cp (iy+001h)		;99c1   ; x
	jp nc,choque_nave_jefe_no		;99c4   ; por la izquierda
	inc hl			;99c7
	ld a,(0ebedh)		;99c8   ; x del jefe
	add a,(hl)			;99cb
	cp (iy+001h)		;99cc   ; x
	jp c,choque_nave_jefe_no		;99cf   ; por la derecha
	call mata_nave		;99d2   ; mata_nave: La nave empieza a estallar
	ret			;99d5
choque_nave_jefe_no:		; No se tocan
	ret			;99d6

; ----------------------------------------------------------------------
; DATOS jefe_caja_nave: Arriba, abajo, izquierda y derecha, por ronda
;   0x99d7..0x99f3  (28 bytes)
DATA_jefe_caja_nave:
	defb 008h,058h,0f8h,030h	; 99d7
	defb 008h,078h,0f8h,078h	; 99db
	defb 008h,058h,0f8h,028h	; 99df
	defb 008h,050h,0f8h,038h	; 99e3
	defb 008h,050h,0f8h,038h	; 99e7
	defb 008h,030h,0f8h,068h	; 99eb
	defb 008h,048h,0f8h,048h	; 99ef

; ======================================================================
; CODIGO 0x99f3..0x9a43  (80 bytes)
; ======================================================================


veinte_monedas:		; El jefe se deshace en veinte estallidos que caen como monedas
	ld hl,0e850h		;99f3   ; fichas de enemigos y monedas (20 de 32 bytes)
	ld de,0e851h		;99f6
	ld bc,00280h		;99f9   ; las veinte fichas, a cero
	dec bc			;99fc
	ld (hl),000h		;99fd
	ldir		;99ff   ; todo el bloque, a cero
	ld hl,0e4cbh		;9a01   ; sprite 11: los enemigos
	ld de,0e4cch		;9a04   ; x del sprite 11
	ld bc,00050h		;9a07   ; y sus sprites
	dec bc			;9a0a
	ld (hl),000h		;9a0b
	ldir		;9a0d   ; todo el bloque, a cero
	ld b,014h		;9a0f
	ld ix,0e850h		;9a11   ; fichas de enemigos y monedas (20 de 32 bytes)
	ld iy,0e4cbh		;9a15   ; sprite 11: los enemigos
	ld hl,09a43h		;9a19   ; Las veinte
veinte_monedas_una:		; Empieza estallando
	ld (ix+000h),002h		;9a1c   ; 0 libre, 1 vivo, 2 estallando
	ld (ix+005h),002h		;9a20   ; estado
	ld (ix+006h),000h		;9a24   ; dibujo de la animacion
	ld (ix+007h),000h		;9a28   ; cuadros del dibujo
	ld a,(hl)			;9a2c   ; su y
	ld (iy+000h),a		;9a2d   ; y
	inc hl			;9a30
	ld a,(hl)			;9a31   ; su x
	ld (iy+001h),a		;9a32   ; x
	inc hl			;9a35
	ld de,00020h		;9a36
	add ix,de		;9a39
	ld de,00004h		;9a3b
	add iy,de		;9a3e
	djnz veinte_monedas_una		;9a40
	ret			;9a42

; ----------------------------------------------------------------------
; DATOS veinte_monedas_yx: Las veinte (y, x)
;   0x9a43..0x9a6b  (40 bytes)
DATA_veinte_monedas_yx:
	defb 02fh,028h	; 9a43
	defb 047h,038h	; 9a45
	defb 00fh,040h	; 9a47
	defb 027h,050h	; 9a49
	defb 03fh,058h	; 9a4b
	defb 02fh,068h	; 9a4d
	defb 047h,078h	; 9a4f
	defb 02fh,080h	; 9a51
	defb 01fh,080h	; 9a53
	defb 057h,088h	; 9a55
	defb 03fh,090h	; 9a57
	defb 01fh,098h	; 9a59
	defb 04fh,0a0h	; 9a5b
	defb 03fh,0b0h	; 9a5d
	defb 00fh,0b8h	; 9a5f
	defb 01fh,0c0h	; 9a61
	defb 047h,0d0h	; 9a63
	defb 04fh,0e0h	; 9a65
	defb 05fh,0d0h	; 9a67
	defb 06fh,0b8h	; 9a69

; ======================================================================
; CODIGO 0x9a6b..0x9a85  (26 bytes)
; ======================================================================


fondo_jefe:		; El bufer, con la letra lisa de la ronda
	ld a,(0e213h)		;9a6b   ; ronda (0 a 7)
	ld l,a			;9a6e
	ld h,000h		;9a6f
	ld de,09a85h		;9a71   ; La letra lisa de cada ronda
	add hl,de			;9a74
	ld e,(hl)			;9a75
	ld hl,0e580h		;9a76   ; bufer de la pantalla (22 filas)
	ld bc,002c0h		;9a79
fondo_jefe_letra:		; 704 letras
	ld (hl),e			;9a7c
	inc hl			;9a7d
	dec bc			;9a7e
	ld a,c			;9a7f
	or b			;9a80
	jp nz,fondo_jefe_letra		;9a81   ; 704 letras
	ret			;9a84

; ----------------------------------------------------------------------
; DATOS fondo_jefe_letras: La letra lisa de cada ronda
;   0x9a85..0x9a8d  (8 bytes)
DATA_fondo_jefe_letras:
	defb 030h,02dh,0f3h,0fch,06ch,09fh,007h,035h	; 9a85  0-..l..5

; ======================================================================
; CODIGO 0x9a8d..0x9aa6  (25 bytes)
; ======================================================================


jefe:		; Un paso del cuerpo
	ld ix,0ebe9h		;9a8d   ; jefe: 1 vivo, 2 destruido
	ld a,(ix+000h)		;9a91   ; jefe: 0 colocar, 1 vivo, 2 destruido
	cp 002h		;9a94
	ret z			;9a96   ; destruido
	ld l,(ix+002h)		;9a97   ; estado
	ld h,000h		;9a9a
	add hl,hl			;9a9c
	ld de,09aa6h		;9a9d   ; 0 colocar, 1 volar, 2 a 5 nada
	add hl,de			;9aa0
	ld e,(hl)			;9aa1
	inc hl			;9aa2
	ld d,(hl)			;9aa3   ; DE = la entrada de la tabla
	ex de,hl			;9aa4
	jp (hl)			;9aa5   ; a la rutina del estado

; ----------------------------------------------------------------------
; DATOS jefe_estados: 0 colocar, 1 volar, 2 a 5 nada
;   0x9aa6..0x9ab2  (12 bytes)
DATA_jefe_estados:
	defw 09ab2h,09b10h,09bd9h,09bdch,09bdfh,09be0h	; 9aa6

; ======================================================================
; CODIGO 0x9ab2..0x9aed  (59 bytes)
; ======================================================================


jefe_coloca:		; Su sitio, y el borde
	ld (ix+000h),001h		;9ab2   ; jefe: 0 colocar, 1 vivo, 2 destruido
	ld a,(0e213h)		;9ab6   ; ronda (0 a 7)
	ld (ix+001h),a		;9ab9   ; ronda
	ld l,(ix+001h)		;9abc   ; ronda
	ld h,000h		;9abf
	ld e,(ix+001h)		;9ac1   ; ronda
	ld d,000h		;9ac4
	add hl,hl			;9ac6
	add hl,hl			;9ac7
	add hl,de			;9ac8   ; cinco bytes por ronda
	ld de,09aedh		;9ac9   ; y, x, un byte, y desplazamiento en el bufer
	add hl,de			;9acc
	ld de,0ebech		;9acd   ; y del jefe
	ld bc,00005h		;9ad0
	ldir		;9ad3   ; y, x, lo que baja al empezar y donde se pinta
	ld (ix+002h),001h		;9ad5   ; estado 1
	ld a,(0e213h)		;9ad9   ; ronda (0 a 7)
	ld l,a			;9adc
	ld h,000h		;9add
	ld de,096f1h		;9adf   ; Color del borde con cada jefe
	add hl,de			;9ae2
	ld a,(hl)			;9ae3   ; lo que dice la tabla
	ld (0f3ebh),a		;9ae4   ; color del borde y del fondo (BDRCLR)
	call 00062h		;9ae7   ; BIOS CHGCLR - Changes the screen colors | CHGCLR: pone el borde
	jp jefe_dibuja		;9aea   ; jefe_dibuja: El cuerpo, al bufer

; ----------------------------------------------------------------------
; DATOS jefe_sitio: y, x, un byte, y desplazamiento en el bufer
;   0x9aed..0x9b10  (35 bytes)
DATA_jefe_sitio:
	defb 01fh,0a8h,000h,095h,000h	; 9aed
	defb 00fh,080h,000h,050h,000h	; 9af2
	defb 01fh,0a8h,000h,095h,000h	; 9af7
	defb 01fh,0a8h,000h,095h,000h	; 9afc
	defb 01fh,0a8h,000h,095h,000h	; 9b01
	defb 087h,050h,000h,02ah,002h	; 9b06
	defb 01fh,098h,000h,093h,000h	; 9b0b

; ======================================================================
; CODIGO 0x9b10..0x9b53  (67 bytes)
; ======================================================================


jefe_vuela:		; Moverse y animarse
	call jefe_mueve		;9b10   ; jefe_mueve: Un tramo cada tantas vueltas
	ld a,(ix+00ah)		;9b13   ; cuadros del dibujo
	inc a			;9b16
	ld (ix+00ah),a		;9b17   ; cuadros del dibujo
	cp 004h		;9b1a   ; cada cuatro vueltas
	jp nz,jefe_dibuja		;9b1c   ; jefe_dibuja: El cuerpo, al bufer
	ld (ix+00ah),000h		;9b1f   ; cuadros del dibujo
	ld l,(ix+001h)		;9b23   ; ronda
	ld h,000h		;9b26
	add hl,hl			;9b28
	ld de,09b53h		;9b29   ; Solo se animan los jefes 1, 4 y 6
	add hl,de			;9b2c
	ld e,(hl)			;9b2d
	inc hl			;9b2e
	ld d,(hl)			;9b2f   ; DE = la entrada de la tabla
	ex de,hl			;9b30
	ld a,h			;9b31
	or d			;9b32
	jp z,jefe_dibuja		;9b33   ; sin animacion
	ld d,000h		;9b36
	ld e,(ix+00bh)		;9b38   ; punto de la animacion
	add hl,de			;9b3b
	ld a,(hl)			;9b3c   ; lo que dice la tabla
	ld (ix+00ch),a		;9b3d   ; dibujo
	ld a,(ix+00bh)		;9b40   ; punto de la animacion
	inc a			;9b43
	ld (ix+00bh),a		;9b44   ; punto de la animacion
	cp 028h		;9b47   ; 40 dibujos
	jp nz,jefe_dibuja		;9b49   ; jefe_dibuja: El cuerpo, al bufer
	ld (ix+00bh),000h		;9b4c   ; punto de la animacion
	jp jefe_dibuja		;9b50   ; jefe_dibuja: El cuerpo, al bufer

; ----------------------------------------------------------------------
; DATOS jefe_animacion_dir: Solo se animan los jefes 1, 4 y 6
;   0x9b53..0x9b61  (14 bytes)
DATA_jefe_animacion_dir:
	defw 09b61h,00000h,00000h,09b89h,00000h,09bb1h,00000h	; 9b53

; ----------------------------------------------------------------------
; DATOS jefe_animacion: Tres listas de 40 dibujos
;   0x9b61..0x9bd9  (120 bytes)
DATA_jefe_animacion:
	defb 000h,000h,000h,001h,001h,001h,002h,002h,002h,002h,001h,001h,001h,000h,000h,000h,001h,001h,001h,002h,002h,002h,002h,002h,001h,001h,001h,000h,000h,000h,001h,001h,001h,002h,002h,002h,002h,001h,001h,001h	; 9b61  ........................................
	defb 000h,000h,001h,001h,002h,002h,003h,003h,003h,002h,002h,001h,001h,000h,000h,001h,001h,002h,002h,003h,003h,003h,002h,002h,001h,001h,000h,000h,000h,001h,001h,002h,002h,003h,003h,003h,002h,002h,001h,001h	; 9b89  ........................................
	defb 000h,000h,000h,000h,000h,000h,001h,001h,002h,002h,002h,003h,003h,003h,003h,002h,002h,002h,001h,001h,000h,000h,000h,000h,000h,000h,001h,001h,002h,002h,002h,003h,003h,003h,003h,002h,002h,002h,001h,001h	; 9bb1  ........................................

; ======================================================================
; CODIGO 0x9bd9..0x9c88  (175 bytes)
; ======================================================================


jefe_estado_2:		; Nadie pone este estado
	jp jefe_dibuja		;9bd9
jefe_estado_3:		; Nadie pone este estado
	jp jefe_dibuja		;9bdc
jefe_estado_4:		; Nadie pone este estado
	ret			;9bdf
jefe_estado_5:		; Nadie pone este estado
	ret			;9be0
jefe_dibuja:		; El cuerpo, al bufer
	call jefe_monta		;9be1   ; jefe_monta: El dibujo del jefe, con la pieza animada y los colores del danio
	ret			;9be4
jefe_mueve:		; Un tramo cada tantas vueltas: siempre letras enteras
	ld a,(ix+013h)		;9be5   ; cuadros del tramo
	dec a			;9be8
	ld (ix+013h),a		;9be9   ; cuadros del tramo
	cp 0ffh		;9bec   ; todavia no
	ret nz			;9bee
	ld a,(0e213h)		;9bef   ; ronda (0 a 7)
	ld l,a			;9bf2
	ld h,000h		;9bf3
	ld de,09c88h		;9bf5   ; Vueltas por tramo, en cada ronda
	add hl,de			;9bf8
	ld a,(hl)			;9bf9   ; lo que tarda el de esta ronda
	ld (ix+013h),a		;9bfa   ; cuadros del tramo
	ld l,(ix+001h)		;9bfd   ; ronda
	ld h,000h		;9c00
	ld de,09c90h		;9c02   ; Tramos de la vuelta, en cada ronda
	add hl,de			;9c05
	ld a,(hl)			;9c06   ; cuantos tramos
	inc (ix+012h)		;9c07   ; tramo del vuelo
	cp (ix+012h)		;9c0a   ; tramo del vuelo
	jp nz,jefe_tramo		;9c0d
	ld (ix+012h),000h		;9c10   ; vuelta a empezar
jefe_tramo:		; (dy, dx) en letras
	ld l,(ix+001h)		;9c14   ; ronda
	ld h,000h		;9c17
	add hl,hl			;9c19
	ld de,09c97h		;9c1a   ; Los tramos de cada ronda
	add hl,de			;9c1d
	ld e,(hl)			;9c1e
	inc hl			;9c1f
	ld d,(hl)			;9c20   ; DE = la entrada de la tabla
	ld a,e			;9c21
	or d			;9c22
	ret z			;9c23   ; el de la ronda no se mueve
	ld l,(ix+012h)		;9c24   ; tramo del vuelo
	ld h,000h		;9c27
	add hl,hl			;9c29
	add hl,hl			;9c2a
	add hl,de			;9c2b
	ld a,(hl)			;9c2c   ; lo que dice la tabla
	ld (0ec09h),a		;9c2d   ; lo que baja
	inc hl			;9c30
	ld a,(hl)			;9c31
	ld (0ec0ah),a		;9c32   ; de paso
	inc hl			;9c35
	ld a,(hl)			;9c36   ; lo que avanza
	ld (0ec0bh),a		;9c37   ; de paso
	inc hl			;9c3a
	ld a,(hl)			;9c3b
	ld (0ec0ch),a		;9c3c   ; de paso
	ld hl,(0ec09h)		;9c3f   ; de paso
	add hl,hl			;9c42   ; por ocho: puntos
	add hl,hl			;9c43
	add hl,hl			;9c44
	ld a,l			;9c45
	ld (0ec0dh),a		;9c46   ; de paso
	add hl,hl			;9c49   ; por 32: filas del bufer
	add hl,hl			;9c4a
	ld (0ec0fh),hl		;9c4b   ; de paso
	ex de,hl			;9c4e
	ld hl,(0ec0bh)		;9c4f   ; de paso
	add hl,de			;9c52
	ld (0ec0fh),hl		;9c53   ; de paso
	ld a,(0ec0bh)		;9c56   ; de paso
	add a,a			;9c59
	add a,a			;9c5a
	add a,a			;9c5b
	ld (0ec0eh),a		;9c5c   ; de paso
	ld a,(0ec0dh)		;9c5f   ; de paso
	ld (ix+008h),a		;9c62   ; paso en y
	add a,(ix+003h)		;9c65   ; su y
	ld (ix+003h),a		;9c68   ; y
	ld a,(0ec0eh)		;9c6b   ; de paso
	ld (ix+009h),a		;9c6e   ; paso en x
	add a,(ix+004h)		;9c71   ; su x
	ld (ix+004h),a		;9c74   ; x
	ld hl,(0ec0fh)		;9c77   ; de paso
	ld e,(ix+006h)		;9c7a   ; donde se pinta en el bufer
	ld d,(ix+007h)		;9c7d   ; donde se pinta en el bufer
	add hl,de			;9c80   ; donde se pinta
	ld (ix+006h),l		;9c81   ; donde se pinta en el bufer
	ld (ix+007h),h		;9c84   ; donde se pinta en el bufer
	ret			;9c87

; ----------------------------------------------------------------------
; DATOS jefe_espera: Vueltas por tramo, en cada ronda
;   0x9c88..0x9c90  (8 bytes)
DATA_jefe_espera:
	defb 005h,00ah,00ah,005h,005h,01eh,005h,005h	; 9c88  ........

; ----------------------------------------------------------------------
; DATOS jefe_tramos: Tramos de la vuelta, en cada ronda
;   0x9c90..0x9c97  (7 bytes)
DATA_jefe_tramos:
	defb 014h,00ch,014h,014h,010h,016h,010h	; 9c90

; ----------------------------------------------------------------------
; DATOS jefe_vuelo_dir: Los tramos de cada ronda
;   0x9c97..0x9ca5  (14 bytes)
DATA_jefe_vuelo_dir:
	defw 09ca5h,09cf5h,09ca5h,09ca5h,09d25h,09d65h,09dbdh	; 9c97

; ----------------------------------------------------------------------
; DATOS jefe_vuelo: Tramos de cuatro bytes: dy y dx en letras, con signo de 16
;   bits
;   0x9ca5..0x9dfd  (344 bytes)
DATA_jefe_vuelo:
	defb 0ffh,0ffh,000h,000h,0ffh,0ffh,000h,000h,0ffh,0ffh,000h,000h,0ffh,0ffh,000h,000h	; 9ca5  ................
	defb 0ffh,0ffh,000h,000h,001h,000h,000h,000h,001h,000h,000h,000h,001h,000h,000h,000h	; 9cb5  ................
	defb 001h,000h,000h,000h,001h,000h,000h,000h,001h,000h,000h,000h,001h,000h,000h,000h	; 9cc5  ................
	defb 001h,000h,000h,000h,001h,000h,000h,000h,001h,000h,000h,000h,0ffh,0ffh,000h,000h	; 9cd5  ................
	defb 0ffh,0ffh,000h,000h,0ffh,0ffh,000h,000h,0ffh,0ffh,000h,000h,0ffh,0ffh,000h,000h	; 9ce5  ................
	defb 0ffh,0ffh,000h,000h,0ffh,0ffh,000h,000h,0ffh,0ffh,000h,000h,001h,000h,000h,000h	; 9cf5  ................
	defb 001h,000h,000h,000h,001h,000h,000h,000h,001h,000h,000h,000h,001h,000h,000h,000h	; 9d05  ................
	defb 001h,000h,000h,000h,0ffh,0ffh,000h,000h,0ffh,0ffh,000h,000h,0ffh,0ffh,000h,000h	; 9d15  ................
	defb 001h,000h,0ffh,0ffh,001h,000h,0ffh,0ffh,001h,000h,0ffh,0ffh,001h,000h,0ffh,0ffh	; 9d25  ................
	defb 0ffh,0ffh,000h,000h,0ffh,0ffh,000h,000h,0ffh,0ffh,000h,000h,0ffh,0ffh,000h,000h	; 9d35  ................
	defb 001h,000h,001h,000h,001h,000h,001h,000h,001h,000h,001h,000h,001h,000h,001h,000h	; 9d45  ................
	defb 0ffh,0ffh,000h,000h,0ffh,0ffh,000h,000h,0ffh,0ffh,000h,000h,0ffh,0ffh,000h,000h	; 9d55  ................
	defb 000h,000h,0ffh,0ffh,000h,000h,0ffh,0ffh,000h,000h,0ffh,0ffh,000h,000h,0ffh,0ffh	; 9d65  ................
	defb 000h,000h,0ffh,0ffh,000h,000h,0ffh,0ffh,000h,000h,001h,000h,000h,000h,001h,000h	; 9d75  ................
	defb 000h,000h,001h,000h,000h,000h,001h,000h,000h,000h,001h,000h,000h,000h,001h,000h	; 9d85  ................
	defb 000h,000h,001h,000h,000h,000h,001h,000h,000h,000h,001h,000h,000h,000h,001h,000h	; 9d95  ................
	defb 000h,000h,001h,000h,000h,000h,0ffh,0ffh,000h,000h,0ffh,0ffh,000h,000h,0ffh,0ffh	; 9da5  ................
	defb 000h,000h,0ffh,0ffh,000h,000h,0ffh,0ffh,000h,000h,0ffh,0ffh,000h,000h,0ffh,0ffh	; 9db5  ................
	defb 001h,000h,0ffh,0ffh,001h,000h,0ffh,0ffh,001h,000h,000h,000h,001h,000h,000h,000h	; 9dc5  ................
	defb 001h,000h,001h,000h,001h,000h,001h,000h,000h,000h,001h,000h,000h,000h,001h,000h	; 9dd5  ................
	defb 0ffh,0ffh,001h,000h,0ffh,0ffh,001h,000h,0ffh,0ffh,000h,000h,0ffh,0ffh,000h,000h	; 9de5  ................
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 9df5  ........

; ======================================================================
; CODIGO 0x9dfd..0x9e91  (148 bytes)
; ======================================================================


jefe_monta:		; El dibujo del jefe, con la pieza animada y los colores del danio
	ld hl,0cb00h		;9dfd   ; la tienda, o el dibujo del jefe
	ld de,0ec13h		;9e00   ; el dibujo del jefe
	ld bc,000e0h		;9e03
	ldir		;9e06   ; una copia
	ld l,(ix+001h)		;9e08   ; ronda
	ld h,000h		;9e0b
	add hl,hl			;9e0d
	ld de,09e91h		;9e0e   ; Las doce letras que cambian
	add hl,de			;9e11
	ld e,(hl)			;9e12
	inc hl			;9e13
	ld d,(hl)			;9e14   ; DE = la entrada de la tabla
	ex de,hl			;9e15
	ld a,l			;9e16
	or h			;9e17
	jp z,jefe_al_bufer		;9e18   ; este no se anima
	exx			;9e1b
	ld l,(ix+001h)		;9e1c   ; ronda
	ld h,000h		;9e1f
	add hl,hl			;9e21
	ld de,09ecfh		;9e22   ; Los dibujos de la animacion
	add hl,de			;9e25
	ld e,(hl)			;9e26
	inc hl			;9e27
	ld d,(hl)			;9e28   ; DE = la entrada de la tabla
	ld l,(ix+00ch)		;9e29   ; dibujo
	ld h,000h		;9e2c   ; el dibujo que toca
	add hl,hl			;9e2e
	add hl,de			;9e2f
	ld e,(hl)			;9e30
	inc hl			;9e31
	ld d,(hl)			;9e32   ; DE = la entrada de la tabla
	exx			;9e33
	ld b,00ch		;9e34   ; doce letras que cambian
jefe_letra:		; Una
	exx			;9e36
	ld a,(de)			;9e37
	inc de			;9e38
	exx			;9e39
	ld e,(hl)			;9e3a
	inc hl			;9e3b
	ld d,(hl)			;9e3c
	inc hl			;9e3d
	ld (de),a			;9e3e
	djnz jefe_letra		;9e3f
jefe_al_bufer:		; Colores y copia
	call jefe_colores		;9e41   ; jefe_colores: Repinta sus letras segun el danio que lleva
	ld hl,0ec13h		;9e44   ; el dibujo del jefe
	ld (0ec09h),hl		;9e47   ; de paso
	ld l,(ix+006h)		;9e4a   ; donde se pinta en el bufer
	ld h,(ix+007h)		;9e4d   ; donde se pinta en el bufer
	ld de,0e580h		;9e50   ; bufer de la pantalla (22 filas)
	add hl,de			;9e53
	ld (0ec0bh),hl		;9e54   ; de paso
	ld l,(ix+001h)		;9e57   ; ronda
	ld h,000h		;9e5a
	add hl,hl			;9e5c
	ld de,09f77h		;9e5d   ; Alto y ancho en letras de cada jefe
	add hl,de			;9e60   ; alto
	ld a,(hl)			;9e61   ; lo que dice la tabla
	ld (0ec0dh),a		;9e62   ; de paso
	inc hl			;9e65   ; ancho
	ld a,(hl)			;9e66
	ld (0ec0eh),a		;9e67   ; de paso
jefe_fila:		; Una fila del dibujo
	ld hl,(0ec09h)		;9e6a   ; de paso
	ld de,(0ec0bh)		;9e6d   ; de paso
	ld b,000h		;9e71
	ld a,(0ec0eh)		;9e73   ; de paso
	ld c,a			;9e76
	ldir		;9e77
	ld (0ec09h),hl		;9e79   ; de paso
	ld hl,(0ec0bh)		;9e7c   ; de paso
	ld de,00020h		;9e7f   ; la fila de abajo del bufer
	add hl,de			;9e82
	ld (0ec0bh),hl		;9e83   ; de paso
	ld a,(0ec0dh)		;9e86   ; de paso
	dec a			;9e89
	ld (0ec0dh),a		;9e8a   ; de paso
	jp nz,jefe_fila		;9e8d   ; Una fila del dibujo
	ret			;9e90

; ----------------------------------------------------------------------
; DATOS jefe_letras_dir: Las doce letras que cambian
;   0x9e91..0x9e9f  (14 bytes)
DATA_jefe_letras_dir:
	defw 09e9fh,00000h,00000h,09e9fh,00000h,09eb7h,00000h	; 9e91

; ----------------------------------------------------------------------
; DATOS jefe_letras: Donde estan en la copia
;   0x9e9f..0x9ecf  (48 bytes)
DATA_jefe_letras:
	defw 0ec33h,0ec34h,0ec35h,0ec36h,0ec3bh,0ec3ch,0ec3dh,0ec3eh	; 9e9f
	defw 0ec43h,0ec44h,0ec45h,0ec46h,0ec13h,0ec14h,0ec15h,0ec16h	; 9eaf
	defw 0ec21h,0ec22h,0ec23h,0ec24h,0ec2fh,0ec30h,0ec31h,0ec32h	; 9ebf

; ----------------------------------------------------------------------
; DATOS jefe_dibujos_dir: Los dibujos de la animacion
;   0x9ecf..0x9edd  (14 bytes)
DATA_jefe_dibujos_dir:
	defw 09eddh,09eddh,09eddh,09ee3h,09eddh,09eebh,09eddh	; 9ecf

; ----------------------------------------------------------------------
; DATOS jefe_dibujos: Tres, cuatro y cuatro dibujos
;   0x9edd..0x9ef3  (22 bytes)
DATA_jefe_dibujos:
	defw 09ef3h,09effh,09f0bh,09f17h,09f23h,09f2fh,09f3bh,09f47h	; 9edd
	defw 09f53h,09f5fh,09f6bh	; 9eed

; ----------------------------------------------------------------------
; DATOS jefe_dibujos_letras: De doce letras cada uno
;   0x9ef3..0x9f77  (132 bytes)
DATA_jefe_dibujos_letras:
	defb 0f4h,0f6h,0d6h,0d7h,0f3h,0f6h,0d4h,0d5h,0f2h,0f6h,0d2h,0d3h	; 9ef3  ............
	defb 0f4h,0f6h,0d6h,0d7h,0dah,0f6h,0d4h,0d5h,0f2h,0f6h,0d2h,0d3h	; 9eff  ............
	defb 0f4h,0f6h,0d6h,0d7h,0d9h,0f6h,0d4h,0d5h,0f2h,0f6h,0d2h,0d3h	; 9f0b  ............
	defb 0fch,0fch,0fch,0eah,0fch,0fch,0fch,0fah,0fch,0fch,0ebh,0bdh	; 9f17  ............
	defb 0fch,0fch,0e9h,0eah,0fch,0fch,0f9h,0fah,0fch,0fch,0ebh,0bdh	; 9f23  ............
	defb 0fch,0fch,0e8h,0eah,0fch,0fch,0f8h,0fah,0fch,0fch,0ebh,0bdh	; 9f2f  ............
	defb 0fch,0e9h,0e7h,0eah,0fch,0f9h,0f7h,0fah,0fch,0fch,0ebh,0bdh	; 9f3b  ............
	defb 09fh,09fh,09fh,09fh,09fh,09fh,08bh,08ch,09fh,09fh,09eh,0e9h	; 9f47  ............
	defb 09fh,09fh,09fh,09fh,09fh,07ch,08eh,08fh,09fh,09fh,09bh,0e9h	; 9f53  .....|......
	defb 079h,07ah,07bh,07fh,089h,08ah,08eh,08fh,09fh,09fh,09eh,0e9h	; 9f5f  yz{.........
	defb 07ch,07dh,07eh,07fh,09fh,08dh,08eh,08fh,09fh,09fh,09eh,0e9h	; 9f6b  |}~.........

; ----------------------------------------------------------------------
; DATOS jefe_tamano: Alto y ancho en letras de cada jefe
;   0x9f77..0x9f85  (14 bytes)
DATA_jefe_tamano:
	defb 00ah,008h	; 9f77
	defb 00eh,010h	; 9f79
	defb 00ah,008h	; 9f7b
	defb 00ah,008h	; 9f7d
	defb 00ah,008h	; 9f7f
	defb 005h,00eh	; 9f81
	defb 008h,00ah	; 9f83

; ======================================================================
; CODIGO 0x9f85..0xa017  (146 bytes)
; ======================================================================


jefe_colores:		; Repinta sus letras segun el danio que lleva
	ld a,(ix+00dh)		;9f85   ; color por el danio
	or a			;9f88
	ret z			;9f89   ; sin danio
	ld a,(ix+001h)		;9f8a   ; ronda
	ld e,a			;9f8d
	sla e		;9f8e
	ld d,000h		;9f90
	ld hl,0a017h		;9f92   ; Que letras cambian en cada ronda
	add hl,de			;9f95
	ld e,(hl)			;9f96
	inc hl			;9f97
	ld d,(hl)			;9f98   ; DE = la entrada de la tabla
	ld a,e			;9f99
	or d			;9f9a
	ret z			;9f9b   ; este no cambia
	ld a,(de)			;9f9c   ; cuantas letras
	ld (0ec0ah),a		;9f9d   ; de paso
	push de			;9fa0
	ld a,(ix+001h)		;9fa1   ; ronda
	ld e,a			;9fa4
	sla e		;9fa5
	ld d,000h		;9fa7
	ld hl,0a29fh		;9fa9   ; Por ronda, los punteros por danio
	add hl,de			;9fac
	ld e,(hl)			;9fad
	inc hl			;9fae
	ld d,(hl)			;9faf   ; DE = la entrada de la tabla
	ld a,(ix+00dh)		;9fb0   ; color por el danio
	ld l,a			;9fb3
	ld h,000h		;9fb4
	add hl,hl			;9fb6   ; los colores de este danio
	add hl,de			;9fb7
	ld a,(hl)			;9fb8   ; lo que dice la tabla
	ld (0ec0bh),a		;9fb9   ; de paso
	inc hl			;9fbc
	ld a,(hl)			;9fbd
	ld (0ec0ch),a		;9fbe   ; de paso
	pop de			;9fc1
	inc de			;9fc2   ; el primer byte de cada pareja
jefe_color_letra:		; Una letra, en los tres tercios
	inc de			;9fc3
	ld a,(de)			;9fc4
	ld c,a			;9fc5
	inc de			;9fc6
	ld a,(de)			;9fc7
	ld b,a			;9fc8
	push de			;9fc9
	ld iy,02000h		;9fca   ; la tabla de colores
	add iy,bc		;9fce
	ld b,003h		;9fd0
jefe_color_tercio:		; Ocho bytes
	ld a,(0ec0bh)		;9fd2   ; de paso
	ld e,a			;9fd5
	ld a,(0ec0ch)		;9fd6   ; de paso
	ld d,a			;9fd9
	ld a,(de)			;9fda
	ld e,a			;9fdb
	ld d,000h		;9fdc
	sla e		;9fde
	ld hl,0a025h		;9fe0   ; 50 juegos de ocho colores
	add hl,de			;9fe3
	ld e,(hl)			;9fe4
	inc hl			;9fe5
	ld d,(hl)			;9fe6   ; DE = la entrada de la tabla
	ex de,hl			;9fe7
	push iy		;9fe8
	pop de			;9fea
	push bc			;9feb
	ld bc,00008h		;9fec
	call 0005ch		;9fef   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	pop bc			;9ff2
	ld de,00800h		;9ff3   ; el tercio siguiente
	add iy,de		;9ff6
	djnz jefe_color_tercio		;9ff8
	ld a,(0ec0bh)		;9ffa   ; de paso
	ld e,a			;9ffd
	ld a,(0ec0ch)		;9ffe   ; de paso
	ld d,a			;a001
	inc de			;a002
	ld a,e			;a003
	ld (0ec0bh),a		;a004   ; de paso
	ld a,d			;a007
	ld (0ec0ch),a		;a008   ; de paso
	ld a,(0ec0ah)		;a00b   ; de paso
	sub 001h		;a00e
	ld (0ec0ah),a		;a010   ; de paso
	pop de			;a013
	jr nz,jefe_color_letra		;a014   ; Una letra, en los tres tercios
	ret			;a016

; ----------------------------------------------------------------------
; DATOS jefe_color_letras_dir: Que letras cambian en cada ronda
;   0xa017..0xa025  (14 bytes)
DATA_jefe_color_letras_dir:
	defw 0a219h,00000h,00000h,0a225h,0a233h,0a26dh,0a27fh	; a017

; ----------------------------------------------------------------------
; DATOS jefe_color_filas_dir: 50 juegos de ocho colores
;   0xa025..0xa089  (100 bytes)
DATA_jefe_color_filas_dir:
	defw 0a089h,0a091h,0a099h,0a0a1h,0a0a9h,0a0b1h,0a0b9h,0a0c1h	; a025
	defw 0a0c9h,0a0d1h,0a0d9h,0a0e1h,0a0e9h,0a0f1h,0a0f9h,0a101h	; a035
	defw 0a109h,0a111h,0a119h,0a121h,0a129h,0a131h,0a139h,0a141h	; a045
	defw 0a149h,0a151h,0a159h,0a161h,0a169h,0a171h,0a179h,0a181h	; a055
	defw 0a189h,0a191h,0a199h,0a1a1h,0a1a9h,0a1b1h,0a1b9h,0a1c1h	; a065
	defw 0a1c9h,0a1d1h,0a1d9h,0a1e1h,0a1e9h,0a1f1h,0a1f9h,0a201h	; a075
	defw 0a209h,0a211h	; a085

; ----------------------------------------------------------------------
; DATOS jefe_color_filas: Los juegos, un color por linea
;   0xa089..0xa219  (400 bytes)
DATA_jefe_color_filas:
	defb 060h,060h,060h,060h,060h,060h,060h,060h	; a089  ````````
	defb 06ah,06ah,06ah,06ah,06ah,06ah,06ah,06ah	; a091  jjjjjjjj
	defb 04ah,04ah,04ah,04ah,04ah,04ah,04ah,04ah	; a099  JJJJJJJJ
	defb 040h,040h,040h,040h,040h,040h,040h,040h	; a0a1  @@@@@@@@
	defb 0eah,0eah,0eah,0eah,0eah,0eah,0eah,0eah	; a0a9  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; a0b1  ........
	defb 0fah,0fah,0fah,0fah,0fah,0fah,0fah,0fah	; a0b9  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; a0c1  ........
	defb 065h,065h,065h,065h,065h,065h,065h,065h	; a0c9  eeeeeeee
	defb 045h,045h,045h,045h,045h,045h,045h,045h	; a0d1  EEEEEEEE
	defb 075h,075h,075h,075h,075h,075h,075h,075h	; a0d9  uuuuuuuu
	defb 0a5h,0a5h,0a5h,0a5h,0a5h,0a5h,0a5h,0a5h	; a0e1  ........
	defb 069h,060h,060h,060h,060h,060h,060h,060h	; a0e9  i```````
	defb 049h,040h,040h,040h,040h,040h,040h,040h	; a0f1  I@@@@@@@
	defb 079h,070h,070h,070h,070h,070h,070h,070h	; a0f9  yppppppp
	defb 0f9h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; a101  ........
	defb 069h,069h,069h,069h,069h,069h,069h,069h	; a109  iiiiiiii
	defb 049h,049h,049h,049h,049h,049h,049h,049h	; a111  IIIIIIII
	defb 079h,079h,079h,079h,079h,079h,079h,079h	; a119  yyyyyyyy
	defb 0f9h,0f9h,0f9h,0f9h,0f9h,0f9h,0f9h,0f9h	; a121  ........
	defb 069h,069h,069h,069h,068h,060h,060h,060h	; a129  iiiih```
	defb 049h,049h,049h,049h,048h,040h,040h,040h	; a131  IIIIH@@@
	defb 079h,079h,079h,079h,078h,070h,070h,070h	; a139  yyyyxppp
	defb 0f9h,0f9h,0f9h,0f9h,0f8h,0f0h,0f0h,0f0h	; a141  ........
	defb 0a6h,0a6h,0a6h,0a6h,0a6h,0a6h,0a6h,0a6h	; a149  ........
	defb 0a6h,0a6h,0a4h,0a4h,0a4h,0a4h,0a4h,0a4h	; a151  ........
	defb 0a6h,0a6h,0a7h,0a7h,0a7h,0a7h,0a7h,0a7h	; a159  ........
	defb 0a6h,0a6h,0afh,0afh,0afh,0afh,0afh,0afh	; a161  ........
	defb 0a6h,0a4h,0a4h,0a4h,0a4h,0a4h,0a4h,0a4h	; a169  ........
	defb 0a6h,0a7h,0a7h,0a7h,0a7h,0a7h,0a7h,0a7h	; a171  ........
	defb 0a6h,0afh,0afh,0afh,0afh,0afh,0afh,0afh	; a179  ........
	defb 0a6h,0a6h,0a6h,0a6h,0a4h,0a4h,0a4h,0a4h	; a181  ........
	defb 0a6h,0a6h,0a6h,0a6h,0a7h,0a7h,0a7h,0a7h	; a189  ........
	defb 0a6h,0a6h,0a6h,0a6h,0afh,0afh,0afh,0afh	; a191  ........
	defb 066h,066h,066h,066h,066h,066h,066h,066h	; a199  ffffffff
	defb 044h,044h,044h,044h,044h,044h,044h,044h	; a1a1  DDDDDDDD
	defb 077h,077h,077h,077h,077h,077h,077h,077h	; a1a9  wwwwwwww
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; a1b1  ........
	defb 0a4h,0a4h,0a4h,0a4h,0a4h,0a4h,0a4h,0a4h	; a1b9  ........
	defb 0a7h,0a7h,0a7h,0a7h,0a7h,0a7h,0a7h,0a7h	; a1c1  ........
	defb 0afh,0afh,0afh,0afh,0afh,0afh,0afh,0afh	; a1c9  ........
	defb 0a4h,0a4h,0a4h,0a4h,0a6h,0a6h,0a6h,0a6h	; a1d1  ........
	defb 0a7h,0a7h,0a7h,0a7h,0a6h,0a6h,0a6h,0a6h	; a1d9  ........
	defb 0afh,0afh,0afh,0afh,0a6h,0a6h,0a6h,0a6h	; a1e1  ........
	defb 0a4h,0a4h,0a4h,0a4h,0a4h,0a4h,0a6h,0a6h	; a1e9  ........
	defb 0a7h,0a7h,0a7h,0a7h,0a7h,0a7h,0a6h,0a6h	; a1f1  ........
	defb 0afh,0afh,0afh,0afh,0afh,0afh,0a6h,0a6h	; a1f9  ........
	defb 0a4h,0a4h,0a4h,0a6h,0a6h,0a6h,0a6h,0a6h	; a201  ........
	defb 0a7h,0a7h,0a7h,0a6h,0a6h,0a6h,0a6h,0a6h	; a209  ........
	defb 0afh,0afh,0afh,0a6h,0a6h,0a6h,0a6h,0a6h	; a211  ........

; ----------------------------------------------------------------------
; DATOS jefe_color_letras: Por ronda: cuantas y donde esta el color de cada
;   una
;   0xa219..0xa29f  (134 bytes)
DATA_jefe_color_letras:
	defb 005h,000h,0c8h,006h,0d0h,006h,090h,007h,098h,007h,0a0h,007h,006h,000h,038h,007h	; a219  ..............8.
	defb 040h,007h,048h,007h,0b8h,007h,0c0h,007h,0c8h,007h,01ch,000h,0a8h,006h,0b0h,006h	; a229  @.H.............
	defb 0c8h,006h,0b0h,006h,0e8h,006h,0f0h,006h,000h,007h,008h,007h,010h,007h,018h,007h	; a239  ................
	defb 028h,007h,030h,007h,040h,007h,048h,007h,050h,007h,058h,007h,070h,007h,098h,007h	; a249  (.0.@.H.P.X.p...
	defb 068h,007h,080h,007h,088h,007h,0a0h,007h,0b8h,007h,0c0h,007h,0c8h,007h,0e8h,002h	; a259  h...............
	defb 0d0h,006h,078h,006h,008h,000h,058h,007h,060h,007h,068h,007h,070h,007h,078h,007h	; a269  ..x...X.`.h.p.x.
	defb 0d0h,007h,0d8h,007h,0e0h,007h,00fh,000h,040h,005h,048h,005h,050h,005h,068h,005h	; a279  ........@.H.P.h.
	defb 070h,005h,078h,005h,0d0h,005h,0d8h,005h,0f0h,005h,040h,006h,048h,006h,050h,006h	; a289  p.x.......@.H.P.
	defb 060h,006h,068h,006h,070h,006h	; a299

; ----------------------------------------------------------------------
; DATOS jefe_color_danio_dir: Por ronda, los punteros por danio
;   0xa29f..0xa2ad  (14 bytes)
DATA_jefe_color_danio_dir:
	defw 0a2adh,00000h,00000h,0a2b7h,0a2c1h,0a2cbh,0a2d5h	; a29f

; ----------------------------------------------------------------------
; DATOS jefe_color_danio: Cinco punteros por ronda
;   0xa2ad..0xa2df  (50 bytes)
DATA_jefe_color_danio:
	defw 0a2dfh,0a2dfh,0a2e4h,0a2e9h,0a2eeh	; a2ad
	defw 0a2f3h,0a2f3h,0a2f9h,0a2ffh,0a305h	; a2b7
	defw 0a30bh,0a30bh,0a327h,0a343h,0a35fh	; a2c1
	defw 0a37bh,0a37bh,0a383h,0a38bh,0a393h	; a2cb
	defw 0a39bh,0a39bh,0a3aah,0a3b9h,0a3c8h	; a2d5

; ----------------------------------------------------------------------
; DATOS jefe_color_juegos: Que juego de colores lleva cada letra
;   0xa2df..0xa3d7  (248 bytes)
DATA_jefe_color_juegos:
	defb 000h,000h,001h,000h,001h,003h,003h,002h,003h,002h,005h,005h,004h,005h,004h,007h	; a2df  ................
	defb 007h,006h,007h,006h,000h,000h,000h,000h,000h,000h,003h,003h,003h,003h,003h,003h	; a2ef  ................
	defb 005h,005h,005h,005h,005h,005h,007h,007h,007h,007h,007h,007h,008h,008h,008h,008h	; a2ff  ................
	defb 008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h,008h	; a30f  ................
	defb 008h,008h,008h,008h,008h,008h,008h,008h,009h,009h,009h,009h,009h,009h,009h,009h	; a31f  ................
	defb 009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h,009h	; a32f  ................
	defb 009h,009h,009h,009h,00ah,00ah,00ah,00ah,00ah,00ah,00ah,00ah,00ah,00ah,00ah,00ah	; a33f  ................
	defb 00ah,00ah,00ah,00ah,00ah,00ah,00ah,00ah,00ah,00ah,00ah,00ah,00ah,00ah,00ah,00ah	; a34f  ................
	defb 00bh,00bh,00bh,00bh,00bh,00bh,00bh,00bh,00bh,00bh,00bh,00bh,00bh,00bh,00bh,00bh	; a35f  ................
	defb 00bh,00bh,00bh,00bh,00bh,00bh,00bh,00bh,00bh,00bh,00bh,00bh,00ch,010h,010h,010h	; a36f  ................
	defb 00ch,014h,014h,014h,00dh,011h,011h,011h,00dh,015h,015h,015h,00eh,012h,012h,012h	; a37f  ................
	defb 00eh,016h,016h,016h,00fh,013h,013h,013h,00fh,017h,017h,017h,018h,018h,018h,018h	; a38f  ................
	defb 018h,018h,022h,018h,018h,018h,018h,018h,018h,018h,018h,019h,01ch,01fh,01fh,01ch	; a39f  ..".............
	defb 019h,023h,026h,026h,029h,02ch,02fh,02fh,02ch,029h,01ah,01dh,020h,020h,01dh,01ah	; a3af  .#&&),//,)..  ..
	defb 024h,027h,027h,02ah,02dh,030h,030h,02dh,02ah,01bh,01eh,021h,021h,01eh,01bh,025h	; a3bf  $''*-00-*..!!..%
	defb 028h,028h,02bh,02eh,031h,031h,02eh,02bh	; a3cf  ((+.11.+

; ======================================================================
; CODIGO 0xa3d7..0xa4f7  (288 bytes)
; ======================================================================


jefe_piezas:		; Las piezas de los jefes 2 y 3
	ld a,(0e213h)		;a3d7   ; ronda (0 a 7)
	cp 001h		;a3da
	jp z,jefe2		;a3dc   ; el 2
	cp 002h		;a3df
	ret nz			;a3e1   ; los demas no tienen
	call jefe3_golpes		;a3e2   ; los golpes
	ld ix,0ee3fh		;a3e5   ; piezas del jefe (9 de 16)
	ld iy,0e4e7h		;a3e9   ; sprite 18: las piezas del jefe 3
	ld a,(0ee27h)		;a3ed   ; jefe 3: hay tiros
	or a			;a3f0
	jr z,jefe3		;a3f1   ; no hay tiros
	push ix		;a3f3
	push iy		;a3f5
	call tiros		;a3f7   ; tiros: Si no hay, se cargan
	pop iy		;a3fa
	pop ix		;a3fc
jefe3:		; Nueve caras en arco; una late y dispara dos tiros
	ld a,009h		;a3fe
	ld (0ee2eh),a		;a400   ; piezas por repasar
jefe3_pieza:		; Una
	ld a,(ix+000h)		;a403   ; pieza: 1 viva, 2 destruida
	cp 002h		;a406
	jp z,jefe3_late		;a408   ; destruida
	ld a,(ix+001h)		;a40b   ; 0 colocar, 1 en juego, 2 perdida
	cp 001h		;a40e
	jp z,jefe3_sigue		;a410   ; en juego
	cp 002h		;a413
	jp z,jefe3_perdida		;a415   ; perdida
	call jefe3_sitio		;a418   ; jefe3_sitio: Su
	ld (ix+000h),001h		;a41b   ; pieza: 1 viva, 2 destruida
jefe3_coloca:		; Dibujo y color
	ld (ix+001h),001h		;a41f   ; 0 colocar, 1 en juego, 2 perdida
	ld (iy+002h),09ch		;a423   ; patron
	ld (iy+003h),00bh		;a427   ; color
	jp jefe3_otra		;a42b   ; jefe3_otra: La siguiente
jefe3_sigue:		; Va pegada al cuerpo
	call jefe3_sitio		;a42e   ; jefe3_sitio: Su
jefe3_late:		; La que late cambia de dibujo cada cinco vueltas, tambien ya destruida
	inc (ix+005h)		;a431   ; cuadros
	ld a,(ix+005h)		;a434   ; cuadros
	cp 005h		;a437
	jp nz,jefe3_golpe		;a439   ; jefe3_golpe: Nadie escribe
	ld (ix+005h),000h		;a43c   ; cuadros
	ld a,(0ee26h)		;a440   ; jefe 3: que pieza late
	ld l,a			;a443
	ld h,000h		;a444
	ld de,0a4fdh		;a446   ; Que pieza late en cada turno
	add hl,de			;a449
	ld c,(hl)			;a44a
	ld a,(0ee2eh)		;a44b   ; piezas por repasar
	cp c			;a44e
	jp nz,jefe3_golpe		;a44f   ; no es esta
	ld l,(ix+003h)		;a452   ; dibujo
	ld h,000h		;a455
	ld de,0a4f7h		;a457   ; Los seis dibujos del latido
	add hl,de			;a45a
	ld a,(hl)			;a45b   ; lo que dice la tabla
	ld (iy+002h),a		;a45c   ; patron
	inc (ix+003h)		;a45f   ; dibujo
	ld a,(ix+003h)		;a462   ; dibujo
	cp 003h		;a465   ; a mitad del latido
	jr nz,jefe3_late_fin		;a467   ; Seis dibujos y pasa a la siguiente
	ld a,(ix+000h)		;a469   ; pieza: 1 viva, 2 destruida
	cp 002h		;a46c
	jr z,jefe3_tira		;a46e   ; destruida: tira, pero sin sonido
	ld a,010h		;a470   ; sonido 0x10
	call suena		;a472   ; suena: Toca el sonido A guardando los registros
jefe3_tira:		; Dos tiros
	push ix		;a475
	push iy		;a477
	call tiros		;a479   ; tiros: Si no hay, se cargan
	pop iy		;a47c
	pop ix		;a47e
jefe3_late_fin:		; Seis dibujos y pasa a la siguiente
	ld a,(ix+003h)		;a480   ; dibujo
	cp 006h		;a483
	jp nz,jefe3_golpe		;a485   ; Nadie escribe
	ld (ix+003h),000h		;a488   ; dibujo
	ld a,(0ee26h)		;a48c   ; jefe 3: que pieza late
	inc a			;a48f
	ld (0ee26h),a		;a490   ; jefe 3: que pieza late
	cp 010h		;a493   ; dieciseis turnos
	jp nz,jefe3_golpe		;a495   ; Nadie escribe
	ld a,000h		;a498
	ld (0ee26h),a		;a49a   ; jefe 3: que pieza late
jefe3_golpe:		; Nadie escribe (ix+2): esta parte no llega a nada
	ld a,(ix+002h)		;a49d   ; punto de la vuelta
	or a			;a4a0
	jr z,jefe3_otra		;a4a1   ; La siguiente
	inc (ix+004h)		;a4a3   ; golpes
	ld a,(ix+004h)		;a4a6   ; golpes
	cp 005h		;a4a9   ; cinco golpes
	jr nz,jefe3_golpe_fin		;a4ab   ; Golpe anotado
	ld (ix+000h),002h		;a4ad   ; pieza: 1 viva, 2 destruida
	inc (ix+001h)		;a4b1   ; 0 colocar, 1 en juego, 2 perdida
	ld (ix+004h),000h		;a4b4   ; golpes
	jr jefe3_otra		;a4b8
jefe3_golpe_fin:		; Golpe anotado
	ld (ix+002h),000h		;a4ba   ; punto de la vuelta
jefe3_otra:		; La siguiente
	ld a,(0ee2eh)		;a4be   ; piezas por repasar
	dec a			;a4c1
	ld (0ee2eh),a		;a4c2   ; piezas por repasar
	ret z			;a4c5
	call tiro_otro		;a4c6   ; tiro_otro: Ficha y sprite siguientes
	jp jefe3_pieza		;a4c9   ; jefe3_pieza: Una
jefe3_perdida:		; Se limpia cada vez
	call tiro_limpia		;a4cc   ; tiro_limpia: Ficha a cero y sprite fuera
	ld (ix+001h),002h		;a4cf   ; 0 colocar, 1 en juego, 2 perdida
	ld (ix+000h),002h		;a4d3   ; pieza: 1 viva, 2 destruida
	jp jefe3_otra		;a4d7
jefe3_sitio:		; Su (dy, dx) desde el cuerpo
	ld a,(0ee2eh)		;a4da   ; piezas por repasar
	ld l,a			;a4dd
	ld h,000h		;a4de
	add hl,hl			;a4e0
	ld de,0a50eh		;a4e1   ; jefe3_sitios
	add hl,de			;a4e4
	ld c,(hl)			;a4e5
	ld a,(0ebech)		;a4e6   ; y del jefe
	add a,c			;a4e9
	ld (iy+000h),a		;a4ea   ; y
	inc hl			;a4ed
	ld c,(hl)			;a4ee
	ld a,(0ebedh)		;a4ef   ; x del jefe
	add a,c			;a4f2
	ld (iy+001h),a		;a4f3   ; x
	ret			;a4f6

; ----------------------------------------------------------------------
; DATOS jefe3_latido: Los seis dibujos del latido
;   0xa4f7..0xa4fd  (6 bytes)
DATA_jefe3_latido:
	defb 0a0h,0a4h,0a8h,0a4h,0a0h,09ch	; a4f7

; ----------------------------------------------------------------------
; DATOS jefe3_turnos: Que pieza late en cada turno; el ultimo byte no se lee
;   0xa4fd..0xa50e  (17 bytes)
DATA_jefe3_turnos:
	defb 009h,008h,007h,006h,005h,004h,003h,002h,001h,002h,003h,004h,005h,006h,007h,008h	; a4fd  ................
	defb 009h	; a50d

; ----------------------------------------------------------------------
; DATOS jefe3_sitios: (dy, dx) de cada pieza; la primera no se usa
;   0xa50e..0xa522  (20 bytes)
DATA_jefe3_sitios:
	defb 000h,000h	; a50e
	defb 010h,008h	; a510
	defb 018h,000h	; a512
	defb 020h,0f8h	; a514
	defb 028h,0f0h	; a516
	defb 030h,0f0h	; a518
	defb 038h,0f0h	; a51a
	defb 040h,0f8h	; a51c
	defb 048h,000h	; a51e
	defb 050h,008h	; a520

; ======================================================================
; CODIGO 0xa522..0xa5da  (184 bytes)
; ======================================================================


jefe2:		; Tres piezas que dan vueltas alrededor
	call jefe2_golpes		;a522   ; jefe2_golpes: Las tres piezas del jefe 2
	ld ix,0ee3fh		;a525   ; piezas del jefe (9 de 16)
	ld iy,0e4cbh		;a529   ; sprite 11: los enemigos
	ld a,003h		;a52d
	ld (0ee2dh),a		;a52f   ; tiros por repasar
jefe2_pieza:		; Una
	ld a,(ix+000h)		;a532   ; pieza: 1 viva, 2 destruida
	cp 002h		;a535
	jp z,jefe2_otra		;a537   ; destruida
	ld a,(ix+001h)		;a53a   ; 0 colocar, 1 en juego, 2 perdida
	cp 001h		;a53d
	jp z,jefe2_gira		;a53f   ; en juego
	cp 002h		;a542
	jp z,jefe2_perdida		;a544   ; perdida
	ld (ix+000h),001h		;a547   ; pieza: 1 viva, 2 destruida
	ld (ix+001h),001h		;a54b   ; 0 colocar, 1 en juego, 2 perdida
	ld a,(0ee2dh)		;a54f   ; tiros por repasar
	ld l,a			;a552
	ld h,000h		;a553
	add hl,hl			;a555
	ld de,0a5dah		;a556   ; Donde empiezan
	call jefe_sitio_pon		;a559   ; jefe_sitio_pon: y y x del cuerpo mas la pareja de la tabla
	ld (iy+002h),0ach		;a55c   ; su dibujo
	ld (iy+003h),007h		;a560   ; color
	ld a,(0ee2dh)		;a564   ; tiros por repasar
	ld l,a			;a567
	ld h,000h		;a568
	ld de,0a63ch		;a56a   ; En que punto empieza cada una
	add hl,de			;a56d
	ld a,(hl)			;a56e   ; en que punto de la vuelta empieza
	ld (ix+002h),a		;a56f   ; punto de la vuelta
jefe2_otra:		; La siguiente
	ld a,(0ee2dh)		;a572   ; tiros por repasar
	dec a			;a575
	ld (0ee2dh),a		;a576   ; tiros por repasar
	or a			;a579
	ret z			;a57a
	call tiro_otro		;a57b   ; tiro_otro: Ficha y sprite siguientes
	jp jefe2_pieza		;a57e   ; jefe2_pieza: Una
jefe2_gira:		; 44 puntos por vuelta
	ld l,(ix+002h)		;a581   ; punto de la vuelta
	ld h,000h		;a584
	add hl,hl			;a586
	ld de,0a5e2h		;a587   ; Los puntos de la vuelta
	call jefe_sitio_pon		;a58a   ; jefe_sitio_pon: y y x del cuerpo mas la pareja de la tabla
	inc (ix+002h)		;a58d   ; punto de la vuelta
	ld a,(ix+002h)		;a590   ; punto de la vuelta
	cp 02ch		;a593
	jr nz,jefe2_golpe		;a595   ; Nadie escribe
	ld (ix+002h),000h		;a597   ; punto de la vuelta
jefe2_golpe:		; Nadie escribe (ix+3): esta parte no llega a nada
	ld a,(ix+003h)		;a59b   ; dibujo
	or a			;a59e
	jp z,jefe2_otra		;a59f   ; La siguiente
	ld (ix+003h),000h		;a5a2   ; dibujo
	ld a,001h		;a5a6
	add a,(ix+004h)		;a5a8   ; golpes
	ld (ix+004h),a		;a5ab   ; golpes
	cp 005h		;a5ae
	jr nz,jefe2_otra		;a5b0   ; La siguiente
	ld (ix+001h),002h		;a5b2   ; 0 colocar, 1 en juego, 2 perdida
	ld (ix+004h),000h		;a5b6   ; golpes
	jp jefe2_otra		;a5ba   ; jefe2_otra: La siguiente
jefe2_perdida:		; Se limpia cada vez
	call tiro_limpia		;a5bd   ; tiro_limpia: Ficha a cero y sprite fuera
	ld (ix+001h),002h		;a5c0   ; 0 colocar, 1 en juego, 2 perdida
	jp jefe2_otra		;a5c4   ; jefe2_otra: La siguiente
jefe_sitio_pon:		; y y x del cuerpo mas la pareja de la tabla
	add hl,de			;a5c7
	ld c,(hl)			;a5c8
	ld a,(0ebech)		;a5c9   ; y del jefe
	add a,c			;a5cc
	ld (iy+000h),a		;a5cd   ; y
	inc hl			;a5d0
	ld c,(hl)			;a5d1
	ld a,(0ebedh)		;a5d2   ; x del jefe
	add a,c			;a5d5
	ld (iy+001h),a		;a5d6   ; x
	ret			;a5d9

; ----------------------------------------------------------------------
; DATOS jefe2_sitios: Donde empiezan; la primera no se usa
;   0xa5da..0xa5e2  (8 bytes)
DATA_jefe2_sitios:
	defb 000h,000h	; a5da
	defb 049h,025h	; a5dc
	defb 049h,05bh	; a5de
	defb 018h,040h	; a5e0

; ----------------------------------------------------------------------
; DATOS jefe2_vuelta: Los puntos de la vuelta: se usan 44
;   0xa5e2..0xa63c  (90 bytes)
DATA_jefe2_vuelta:
	defb 020h,03ch	; a5e2
	defb 021h,040h	; a5e4
	defb 022h,044h	; a5e6
	defb 025h,049h	; a5e8
	defb 028h,04dh	; a5ea
	defb 02bh,050h	; a5ec
	defb 02fh,053h	; a5ee
	defb 034h,056h	; a5f0
	defb 038h,057h	; a5f2
	defb 03ch,058h	; a5f4
	defb 040h,058h	; a5f6
	defb 044h,058h	; a5f8
	defb 048h,057h	; a5fa
	defb 04ch,056h	; a5fc
	defb 051h,053h	; a5fe
	defb 055h,050h	; a600
	defb 058h,04dh	; a602
	defb 05bh,049h	; a604
	defb 05eh,044h	; a606
	defb 05fh,040h	; a608
	defb 060h,03ch	; a60a
	defb 060h,038h	; a60c
	defb 060h,034h	; a60e
	defb 05fh,030h	; a610
	defb 05eh,02ch	; a612
	defb 05bh,027h	; a614
	defb 058h,023h	; a616
	defb 055h,020h	; a618
	defb 051h,01dh	; a61a
	defb 04ch,01ah	; a61c
	defb 048h,019h	; a61e
	defb 044h,018h	; a620
	defb 040h,018h	; a622
	defb 040h,018h	; a624
	defb 038h,019h	; a626
	defb 034h,01ah	; a628
	defb 02fh,01dh	; a62a
	defb 02bh,020h	; a62c
	defb 028h,023h	; a62e
	defb 025h,027h	; a630
	defb 022h,02ch	; a632
	defb 021h,030h	; a634
	defb 020h,034h	; a636
	defb 020h,038h	; a638
	defb 020h,03ch	; a63a

; ----------------------------------------------------------------------
; DATOS jefe2_fase: En que punto empieza cada una
;   0xa63c..0xa640  (4 bytes)
DATA_jefe2_fase:
	defb 000h,01dh,00fh,000h	; a63c

; ======================================================================
; CODIGO 0xa640..0xac52  (1554 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LOS TIROS DE LOS JEFES =====
; ----------------------------------------------------------------------
tiros_quedan:		; Jefes 2 y 5: hay alguno en vuelo?
	ld a,(0e213h)		;a640   ; ronda (0 a 7)
	cp 001h		;a643
	jr z,tiros_quedan_cuenta		;a645   ; Los quince
	cp 004h		;a647
	ret nz			;a649
tiros_quedan_cuenta:		; Los quince
	ld c,000h		;a64a
	ld b,00fh		;a64c
	ld ix,0eecfh		;a64e   ; tiros del jefe (15 de 16)
tiros_quedan_mira:		; Este
	ld a,(ix+000h)		;a652   ; tiro: 0 libre, 1 en vuelo, 2 fuera
	or a			;a655
	jr z,tiros_quedan_otro		;a656   ; El siguiente
	ld c,001h		;a658
tiros_quedan_otro:		; El siguiente
	ld de,00010h		;a65a
	add ix,de		;a65d
	djnz tiros_quedan_mira		;a65f
	ld a,c			;a661
	ld (0ee3dh),a		;a662   ; hay tiros del jefe
	ret			;a665
tiros:		; Si no hay, se cargan; si hay, se mueven
	call tiros_quedan		;a666   ; tiros_quedan: Jefes 2 y 5
	ld ix,0eecfh		;a669   ; tiros del jefe (15 de 16)
	ld iy,0e4dbh		;a66d   ; sprite 15: los tiros del jefe
	ld a,(0ee3dh)		;a671   ; hay tiros del jefe
	or a			;a674
	jp nz,tiros_mueve		;a675   ; los hay
	ld a,(0e213h)		;a678   ; ronda (0 a 7)
	cp 001h		;a67b
	jp z,tiros_carga_2		;a67d   ; jefe 2
	cp 002h		;a680
	jp z,tiros_jefe3		;a682   ; jefe 3
	cp 003h		;a685
	jp z,bolas		;a687   ; jefe 4: las bolas
	cp 004h		;a68a
	jp z,tiros_carga_2		;a68c   ; jefe 5
	cp 005h		;a68f
	jp z,tiros_jefe6		;a691   ; jefe 6: los que persiguen
	ld a,011h		;a694   ; jefes 1 y 7: sonido 0x11
	call suena		;a696   ; suena: Toca el sonido A guardando los registros
	ld a,00fh		;a699   ; quince
	ld (0ee2dh),a		;a69b   ; tiros por repasar
tiros_carga:		; Todos salen del mismo punto
	call tiro_sitio		;a69e   ; tiro_sitio: Desde el cuerpo del jefe
	ld (ix+000h),001h		;a6a1   ; tiro: 0 libre, 1 en vuelo, 2 fuera
	call tiro_dibujo		;a6a5   ; tiro_dibujo: El primero de los dibujos de la ronda
	call tiro_color		;a6a8   ; tiro_color: El color de la ronda
	ld a,(0ee2dh)		;a6ab   ; tiros por repasar
	dec a			;a6ae
	ld (0ee2dh),a		;a6af   ; tiros por repasar
	or a			;a6b2
	jr z,tiros_cargados		;a6b3   ; Ya los hay
	call tiro_otro		;a6b5   ; tiro_otro: Ficha y sprite siguientes
	jp tiros_carga		;a6b8
tiros_cargados:		; Ya los hay
	ld a,001h		;a6bb
	ld (0ee3dh),a		;a6bd   ; hay tiros del jefe
	ret			;a6c0
tiros_carga_2:		; Jefes 2 y 5: sonido 0x12 y quince
	ld a,012h		;a6c1
	call suena		;a6c3   ; suena: Toca el sonido A guardando los registros
	ld a,00fh		;a6c6
	ld (0ee2dh),a		;a6c8   ; tiros por repasar
tiros_carga_2_uno:		; Igual
	call tiro_sitio		;a6cb   ; tiro_sitio: Desde el cuerpo del jefe
	ld (ix+000h),001h		;a6ce   ; tiro: 0 libre, 1 en vuelo, 2 fuera
	call tiro_dibujo		;a6d2   ; tiro_dibujo: El primero de los dibujos de la ronda
	call tiro_color		;a6d5   ; tiro_color: El color de la ronda
	ld a,(0ee2dh)		;a6d8   ; tiros por repasar
	dec a			;a6db
	ld (0ee2dh),a		;a6dc   ; tiros por repasar
	jr z,tiros_cargados		;a6df   ; Ya los hay
	call tiro_otro		;a6e1   ; tiro_otro: Ficha y sprite siguientes
	jr tiros_carga_2_uno		;a6e4
tiros_jefe3:		; Dos, desde la cara que late
	ld a,002h		;a6e6
	ld (0ee2dh),a		;a6e8   ; tiros por repasar
	ld a,(0ee26h)		;a6eb   ; jefe 3: que pieza late
	ld l,a			;a6ee
	ld h,000h		;a6ef
	ld de,0ae2eh		;a6f1   ; En que sprite esta la cara que late
	add hl,de			;a6f4
	ld b,(hl)			;a6f5
	dec b			;a6f6
	ld hl,0e4e7h		;a6f7   ; sprite 18: las piezas del jefe 3
	or b			;a6fa
	jr z,tiros_jefe3_uno		;a6fb   ; Uno arriba y otro abajo
tiros_jefe3_cara:		; Su sprite
	ld de,00004h		;a6fd
	add hl,de			;a700
	djnz tiros_jefe3_cara		;a701
tiros_jefe3_uno:		; Uno arriba y otro abajo
	push hl			;a703
	ld a,(0ee2dh)		;a704   ; tiros por repasar
	ld l,a			;a707
	ld h,000h		;a708
	ld de,0af2ch		;a70a   ; 0, y 16 puntos a cada lado
	add hl,de			;a70d
	ld c,(hl)			;a70e
	pop hl			;a70f
	push hl			;a710
	ld a,(hl)			;a711
	ld (iy+000h),a		;a712   ; y
	inc hl			;a715
	ld a,(hl)			;a716
	add a,c			;a717
	ld (iy+001h),a		;a718   ; x
	ld (iy+002h),098h		;a71b   ; dibujo 0x98
	ld (iy+003h),006h		;a71f   ; color
	ld (ix+000h),001h		;a723   ; tiro: 0 libre, 1 en vuelo, 2 fuera
	ld (ix+004h),000h		;a727   ; paso en y
	ld (ix+005h),0f6h		;a72b   ; diez puntos a la izquierda por paso
	ld (ix+001h),001h		;a72f   ; ya tiene direccion
	pop hl			;a733
	ld a,(0ee2dh)		;a734   ; tiros por repasar
	dec a			;a737
	ld (0ee2dh),a		;a738   ; tiros por repasar
	jr z,tiros_jefe3_fin		;a73b   ; Ya los hay
	call tiro_otro		;a73d   ; tiro_otro: Ficha y sprite siguientes
	jp tiros_jefe3_uno		;a740
tiros_jefe3_fin:		; Ya los hay
	ld a,001h		;a743
	ld (0ee3dh),a		;a745   ; hay tiros del jefe
	ld (0ee27h),a		;a748   ; jefe 3: hay tiros
	ret			;a74b
tiro_color:		; El color de la ronda
	ld a,(0e213h)		;a74c   ; ronda (0 a 7)
	ld l,a			;a74f
	ld h,000h		;a750
	ld de,0af2fh		;a752   ; El color de los tiros, por ronda
	add hl,de			;a755
	ld a,(hl)			;a756   ; lo que dice la tabla
	ld (iy+003h),a		;a757   ; color
	ret			;a75a
tiro_otro:		; Ficha y sprite siguientes
	ld de,00004h		;a75b
	add iy,de		;a75e
	ld de,00010h		;a760
	add ix,de		;a763
	ret			;a765
tiro_sitio:		; Desde el cuerpo del jefe
	ld a,(0e213h)		;a766   ; ronda (0 a 7)
	ld l,a			;a769
	ld h,000h		;a76a
	add hl,hl			;a76c
	ld de,0aee6h		;a76d   ; tiro_desde
	add hl,de			;a770
	ld c,(hl)			;a771
	ld a,(0ebech)		;a772   ; y del jefe
	add a,c			;a775
	ld (iy+000h),a		;a776   ; y
	inc hl			;a779
	ld c,(hl)			;a77a
	ld a,(0ebedh)		;a77b   ; x del jefe
	add a,c			;a77e
	ld (iy+001h),a		;a77f   ; x
	ret			;a782
tiro_avanza:		; Su paso; devuelve la x
	ld a,(iy+000h)		;a783   ; y
	add a,(ix+004h)		;a786   ; paso en y
	ld (iy+000h),a		;a789   ; y
	ld a,(iy+001h)		;a78c   ; x
	add a,(ix+005h)		;a78f   ; paso en x, o punto del camino
	ld (iy+001h),a		;a792   ; x
	ret			;a795
tiro_limpia:		; Ficha a cero y sprite fuera
	ld (ix+000h),000h		;a796   ; tiro: 0 libre, 1 en vuelo, 2 fuera
	ld (ix+001h),000h		;a79a   ; ya tiene direccion
	ld (ix+002h),000h		;a79e   ; tercio en que esta la nave
	ld (ix+003h),000h		;a7a2   ; camino elegido
	ld (ix+004h),000h		;a7a6   ; paso en y
	ld (ix+005h),000h		;a7aa   ; paso en x, o punto del camino
	ld (iy+000h),0c0h		;a7ae   ; y
	ret			;a7b2
tiro_dibujo:		; El primero de los dibujos de la ronda
	ld a,(0e213h)		;a7b3   ; ronda (0 a 7)
	ld l,a			;a7b6
	ld h,000h		;a7b7
	add hl,hl			;a7b9
	ld de,0ae04h		;a7ba   ; Los dibujos del tiro de cada jefe
	add hl,de			;a7bd
	ld e,(hl)			;a7be
	inc hl			;a7bf
	ld d,(hl)			;a7c0   ; DE = la entrada de la tabla
	ld hl,00000h		;a7c1
	add hl,de			;a7c4
	ld a,(hl)			;a7c5   ; lo que dice la tabla
	ld (iy+002h),a		;a7c6   ; patron
	ret			;a7c9
tiros_mueve:		; Los de la ronda
	ld a,(0e213h)		;a7ca   ; ronda (0 a 7)
	ld l,a			;a7cd
	ld h,000h		;a7ce
	ld de,0aef4h		;a7d0   ; Cuantos tiros, por ronda
	add hl,de			;a7d3
	ld a,(hl)			;a7d4   ; lo que dice la tabla
	ld (0ee2dh),a		;a7d5   ; tiros por repasar
tiro:		; Uno
	ld a,(ix+000h)		;a7d8   ; tiro: 0 libre, 1 en vuelo, 2 fuera
	or a			;a7db
	jp z,tiro_sigue		;a7dc   ; libre
	cp 002h		;a7df
	jp z,tiro_borra		;a7e1   ; se ha salido
	ld a,(0e213h)		;a7e4   ; ronda (0 a 7)
	cp 003h		;a7e7
	jp z,tiro_ritmo		;a7e9   ; el jefe 4 tiene los suyos
	ld a,(ix+001h)		;a7ec   ; ya tiene direccion
	or a			;a7ef
	jp nz,tiro_ritmo		;a7f0   ; ya tiene direccion
	ld (ix+001h),001h		;a7f3   ; ya tiene direccion
	ld a,(0e213h)		;a7f7   ; ronda (0 a 7)
	ld l,a			;a7fa
	ld h,000h		;a7fb
	ld de,0af03h		;a7fd   ; Cuantas direcciones se usan, por ronda
	add hl,de			;a800
	ld a,(0ee29h)		;a801   ; la siguiente, de tres en tres
	add a,003h		;a804
	and (hl)			;a806
	ld (0ee29h),a		;a807   ; turno de los valores y tiros
	ld l,a			;a80a
	ld h,000h		;a80b
	add hl,hl			;a80d
	ld de,0ae5eh		;a80e   ; 32 direcciones para los jefes 1 y 7
	ld a,(0e213h)		;a811   ; jefes 1 y 7, 32 direcciones
	or a			;a814
	jr z,tiro_paso		;a815
	cp 006h		;a817
	jr z,tiro_paso		;a819
	ld de,0aed6h		;a81b   ; jefes 2 y 5, ocho
tiro_paso:		; (dy, dx)
	add hl,de			;a81e
	ld a,(hl)			;a81f   ; lo que dice la tabla
	ld (ix+004h),a		;a820   ; paso en y
	inc hl			;a823
	ld a,(hl)			;a824
	ld (ix+005h),a		;a825   ; paso en x, o punto del camino
tiro_ritmo:		; Cada tres vueltas; el jefe 3, todas
	ld a,(0e213h)		;a828   ; ronda (0 a 7)
	cp 002h		;a82b
	jr z,tiro_vuela		;a82d   ; Un paso
	inc (ix+007h)		;a82f   ; cuadros del dibujo
	ld a,(ix+007h)		;a832   ; cuadros del dibujo
	cp 003h		;a835
	jp nz,tiro_sigue		;a837   ; tiro_sigue: El siguiente
	ld (ix+007h),000h		;a83a   ; cuadros del dibujo
tiro_vuela:		; Un paso
	call tiro_avanza		;a83e   ; tiro_avanza: Su paso
	cp 008h		;a841
	jp c,tiro_se_sale		;a843   ; por la izquierda
	cp 0f8h		;a846
	jp nc,tiro_se_sale		;a848   ; por la derecha
	ld a,(iy+000h)		;a84b   ; y
	cp 008h		;a84e
	jp c,tiro_se_sale		;a850   ; por arriba
	cp 0b7h		;a853
	jp nc,tiro_fuera		;a855   ; por abajo
	call choque_bala		;a858   ; le da a la nave?
	jr nc,tiro_anima		;a85b   ; Cuatro dibujos en rueda
	call mata_nave		;a85d   ; mata_nave: La nave empieza a estallar
tiro_anima:		; Cuatro dibujos en rueda
	ld a,(0e213h)		;a860   ; ronda (0 a 7)
	ld l,a			;a863
	ld h,000h		;a864
	add hl,hl			;a866
	ld de,0ae04h		;a867   ; Los dibujos del tiro de cada jefe
	add hl,de			;a86a
	ld e,(hl)			;a86b
	inc hl			;a86c
	ld d,(hl)			;a86d   ; DE = la entrada de la tabla
	ld l,(ix+006h)		;a86e   ; dibujo
	ld h,000h		;a871
	add hl,de			;a873
	ld a,(hl)			;a874   ; lo que dice la tabla
	ld (iy+002h),a		;a875   ; patron
	inc (ix+006h)		;a878   ; dibujo
	ld a,(ix+006h)		;a87b   ; dibujo
	and 003h		;a87e
	ld (ix+006h),a		;a880   ; dibujo
tiro_sigue:		; El siguiente
	ld a,(0ee2dh)		;a883   ; tiros por repasar
	dec a			;a886
	ld (0ee2dh),a		;a887   ; tiros por repasar
	or a			;a88a
	ret z			;a88b
	call tiro_otro		;a88c   ; tiro_otro: Ficha y sprite siguientes
	jp tiro		;a88f   ; tiro: Uno
tiro_fuera:		; A borrar
	ld (ix+000h),002h		;a892   ; tiro: 0 libre, 1 en vuelo, 2 fuera
	jp tiro_sigue		;a896
tiro_borra:		; Cuando se han ido todos, otra andanada
	ld a,(0e213h)		;a899   ; ronda (0 a 7)
	ld l,a			;a89c
	ld h,000h		;a89d
	ld de,0aef4h		;a89f   ; Cuantos tiros, por ronda
	add hl,de			;a8a2
	ld c,(hl)			;a8a3
	ld a,(0ee32h)		;a8a4   ; tiros perdidos
	inc a			;a8a7
	ld (0ee32h),a		;a8a8   ; tiros perdidos
	cp c			;a8ab
	jr nz,tiro_borra_ficha		;a8ac   ; Jefe 3, dos
	ld a,000h		;a8ae
	ld (0ee3dh),a		;a8b0   ; hay tiros del jefe
	ld (0ee3eh),a		;a8b3   ; los tiros ya han vuelto a salir
	ld (0ee32h),a		;a8b6   ; tiros perdidos
tiro_borra_ficha:		; Jefe 3, dos; jefes 2 y 5, otra cuenta
	call tiro_limpia		;a8b9   ; tiro_limpia: Ficha a cero y sprite fuera
	ld a,(0e213h)		;a8bc   ; ronda (0 a 7)
	cp 002h		;a8bf
	jp z,tiro_borra_3		;a8c1   ; Los dos
	cp 001h		;a8c4
	jp z,tiro_borra_2_5		;a8c6   ; Los quince
	cp 004h		;a8c9
	jp z,tiro_borra_2_5		;a8cb   ; Los quince
	jp tiro_sigue		;a8ce   ; tiro_sigue: El siguiente
tiro_borra_2_5:		; Los quince
	ld a,(0ee38h)		;a8d1   ; tiros perdidos
	inc a			;a8d4
	ld (0ee38h),a		;a8d5   ; tiros perdidos
	cp 00fh		;a8d8
	jp nz,tiro_sigue		;a8da   ; tiro_sigue: El siguiente
	ld a,000h		;a8dd
	ld (0ee38h),a		;a8df   ; tiros perdidos
	ld (0ee39h),a		;a8e2   ; tiros recolocados
	ld (0ee2bh),a		;a8e5   ; ya se ha cambiado de columna
	jp tiro_sigue		;a8e8   ; tiro_sigue: El siguiente
tiro_borra_3:		; Los dos
	ld a,(0ee3ah)		;a8eb   ; tiros perdidos
	inc a			;a8ee
	ld (0ee3ah),a		;a8ef   ; tiros perdidos
	cp 002h		;a8f2
	jp nz,tiro_sigue		;a8f4   ; tiro_sigue: El siguiente
	ld a,000h		;a8f7
	ld (0ee3ah),a		;a8f9   ; tiros perdidos
	ld (0ee27h),a		;a8fc   ; jefe 3: hay tiros
	ld (0ee3dh),a		;a8ff   ; hay tiros del jefe
	ret			;a902
tiro_se_sale:		; Jefes 2 y 5: vuelven a caer desde arriba, una vez
	ld a,(0e213h)		;a903   ; ronda (0 a 7)
	cp 001h		;a906
	jr z,tiro_recoloca		;a908   ; Ya han vuelto una vez?
	cp 004h		;a90a
	jr z,tiro_recoloca		;a90c   ; Ya han vuelto una vez?
	jp tiro_fuera		;a90e   ; tiro_fuera: A borrar
tiro_recoloca:		; Ya han vuelto una vez?
	ld a,(0ee3eh)		;a911   ; los tiros ya han vuelto a salir
	or a			;a914
	jp nz,tiro_fuera		;a915   ; tiro_fuera: A borrar
	ld a,(0ee2bh)		;a918   ; ya se ha cambiado de columna
	or a			;a91b
	jr nz,tiro_recoloca_x		;a91c   ; Su x
	inc a			;a91e
	ld (0ee2bh),a		;a91f   ; ya se ha cambiado de columna
	ld a,(0ee2ah)		;a922   ; una de cuatro filas de salidas
	inc a			;a925
	and 003h		;a926
	ld (0ee2ah),a		;a928   ; columna de tiros
tiro_recoloca_x:		; Su x
	ld a,(0ee2ah)		;a92b   ; columna de tiros
	ld l,a			;a92e
	ld h,000h		;a92f
	add hl,hl			;a931
	ld de,0ae9eh		;a932   ; Cuatro filas de salidas
	add hl,de			;a935
	ld e,(hl)			;a936
	inc hl			;a937
	ld d,(hl)			;a938   ; DE = la entrada de la tabla
	ld a,(0f010h)		;a939   ; tiro que se recoloca
	ld l,a			;a93c
	ld h,000h		;a93d
	add hl,de			;a93f
	ld a,(hl)			;a940   ; lo que dice la tabla
	ld (iy+001h),a		;a941   ; x
	ld (iy+000h),00ah		;a944   ; desde arriba
	ld a,(0f010h)		;a948   ; tiro que se recoloca
	inc a			;a94b
	ld (0f010h),a		;a94c   ; tiro que se recoloca
	cp 00fh		;a94f
	jr nz,tiro_recoloca_paso		;a951   ; A que velocidad cae
	ld a,000h		;a953
	ld (0f010h),a		;a955   ; tiro que se recoloca
tiro_recoloca_paso:		; A que velocidad cae
	ld a,(0ee29h)		;a958   ; turno de los valores y tiros
	add a,001h		;a95b
	and 007h		;a95d
	ld (0ee29h),a		;a95f   ; turno de los valores y tiros
	ld l,a			;a962
	ld h,000h		;a963
	ld de,0aefbh		;a965   ; Las velocidades de los que caen desde arriba
	add hl,de			;a968
	ld a,(hl)			;a969   ; lo que dice la tabla
	ld (ix+004h),a		;a96a   ; paso en y
	ld (ix+005h),000h		;a96d   ; paso en x, o punto del camino
	ld a,(0ee39h)		;a971   ; tiros recolocados
	inc a			;a974
	ld (0ee39h),a		;a975   ; tiros recolocados
	cp 00fh		;a978   ; los quince
	jp nz,tiro_sigue		;a97a   ; tiro_sigue: El siguiente
	ld a,000h		;a97d
	ld (0ee39h),a		;a97f   ; tiros recolocados
	ld (0f010h),a		;a982   ; tiro que se recoloca
	ld a,001h		;a985
	ld (0ee3eh),a		;a987   ; los tiros ya han vuelto a salir
	ld (0ee3dh),a		;a98a   ; hay tiros del jefe
	jp tiro_sigue		;a98d   ; tiro_sigue: El siguiente
bolas:		; Jefe 4: catorce bolas en dos tandas de siete, por dos lados
	ld a,00eh		;a990
	ld (0ee2fh),a		;a992   ; bolas por repasar
bola:		; Una
	ld a,(ix+000h)		;a995   ; tiro: 0 libre, 1 en vuelo, 2 fuera
	cp 002h		;a998
	jp z,bola_borra		;a99a   ; a borrar
	ld a,(ix+008h)		;a99d   ; bola: 0 colocar, 1 espera, 2 vuela, 3 aparcada
	cp 001h		;a9a0
	jp z,bola_sale		;a9a2   ; espera
	cp 002h		;a9a5
	jp z,bola_vuela		;a9a7   ; vuela
	cp 003h		;a9aa
	jp z,bola_otra		;a9ac   ; aparcada
	ld (ix+000h),001h		;a9af   ; tiro: 0 libre, 1 en vuelo, 2 fuera
	ld a,(0ee35h)		;a9b3   ; las bolas ya estan repartidas
	or a			;a9b6
	jr nz,bola_espera		;a9b7   ; Lo que espera su tanda
	ld (ix+00ah),000h		;a9b9   ; tanda
	ld a,(0ee33h)		;a9bd   ; bolas repartidas
	cp 007h		;a9c0
	jr c,bola_espera		;a9c2   ; las siete primeras, la tanda 0
	ld (ix+00ah),001h		;a9c4   ; las otras, la 1
bola_espera:		; Lo que espera su tanda
	ld l,(ix+00ah)		;a9c8   ; tanda
	ld h,000h		;a9cb
	ld de,0af2ah		;a9cd   ; Lo que espera cada tanda
	add hl,de			;a9d0
	ld a,(hl)			;a9d1   ; lo que dice la tabla
	ld (ix+009h),a		;a9d2   ; cuadros que espera
	ld (ix+008h),001h		;a9d5   ; bola: 0 colocar, 1 espera, 2 vuela, 3 aparcada
	ld a,(0ee2fh)		;a9d9   ; bolas por repasar
	dec a			;a9dc
	ld (0ee2fh),a		;a9dd   ; bolas por repasar
	jr z,bolas_repartidas		;a9e0   ; Ya no se reparten mas
	call tiro_otro		;a9e2   ; tiro_otro: Ficha y sprite siguientes
	ld a,(0ee33h)		;a9e5   ; bolas repartidas
	inc a			;a9e8
	ld (0ee33h),a		;a9e9   ; bolas repartidas
	jp bola		;a9ec   ; bola: Una
bolas_repartidas:		; Ya no se reparten mas
	ld a,001h		;a9ef
	ld (0ee35h),a		;a9f1   ; las bolas ya estan repartidas
	ld a,000h		;a9f4
	ld (0ee33h),a		;a9f6   ; bolas repartidas
	ret			;a9f9
bola_sale:		; Se acabo la espera
	dec (ix+009h)		;a9fa   ; cuadros que espera
	ld a,(ix+009h)		;a9fd   ; cuadros que espera
	or a			;aa00
	jp nz,bola_otra		;aa01   ; bola_otra: La siguiente
	ld l,(ix+00ah)		;aa04   ; tanda
	ld h,000h		;aa07
	add hl,hl			;aa09
	ld de,0ae3eh		;aa0a   ; Una lista por tanda
	add hl,de			;aa0d
	ld e,(hl)			;aa0e
	inc hl			;aa0f
	ld d,(hl)			;aa10   ; DE = la entrada de la tabla
	ld a,(0f00fh)		;aa11   ; una de seis salidas, por turno
	ld l,a			;aa14
	ld h,000h		;aa15
	add hl,hl			;aa17
	add hl,de			;aa18
	ld c,(hl)			;aa19
	ld a,(0ebech)		;aa1a   ; y del jefe
	add a,c			;aa1d   ; su y
	ld (iy+000h),a		;aa1e   ; y
	inc hl			;aa21
	ld c,(hl)			;aa22
	ld a,(0ebedh)		;aa23   ; x del jefe
	add a,c			;aa26   ; su x
	ld (iy+001h),a		;aa27   ; x
	ld l,(ix+00ah)		;aa2a   ; tanda
	ld h,000h		;aa2d
	ld de,0ae02h		;aa2f   ; El dibujo de cada tanda
	add hl,de			;aa32
	ld a,(hl)			;aa33   ; su dibujo
	ld (iy+002h),a		;aa34   ; patron
	ld (iy+003h),00fh		;aa37   ; blanca
	ld a,(0f00fh)		;aa3b   ; turno de la salida de las bolas
	inc a			;aa3e
	ld (0f00fh),a		;aa3f   ; turno de la salida de las bolas
	cp 006h		;aa42
	jr nz,bola_paso		;aa44   ; Una de seis direcciones, por turno
	ld a,000h		;aa46
	ld (0f00fh),a		;aa48   ; turno de la salida de las bolas
bola_paso:		; Una de seis direcciones, por turno
	ld l,(ix+00ah)		;aa4b   ; tanda
	ld h,000h		;aa4e
	add hl,hl			;aa50
	ld de,0af0ah		;aa51   ; Una lista por tanda
	add hl,de			;aa54
	ld e,(hl)			;aa55
	inc hl			;aa56
	ld d,(hl)			;aa57   ; DE = la entrada de la tabla
	ld a,(0ee3ch)		;aa58   ; turno de la salida de las bolas
	ld l,a			;aa5b
	ld h,000h		;aa5c
	add hl,hl			;aa5e
	add hl,de			;aa5f
	ld a,(hl)			;aa60   ; lo que dice la tabla
	ld (ix+004h),a		;aa61   ; paso en y
	inc hl			;aa64
	ld a,(hl)			;aa65
	ld (ix+005h),a		;aa66   ; paso en x, o punto del camino
	inc (ix+008h)		;aa69   ; bola: 0 colocar, 1 espera, 2 vuela, 3 aparcada
	ld a,(0ee3ch)		;aa6c   ; turno de la salida de las bolas
	inc a			;aa6f
	ld (0ee3ch),a		;aa70   ; turno de la salida de las bolas
	cp 006h		;aa73
	jr nz,bola_otra		;aa75   ; La siguiente
	ld a,000h		;aa77
	ld (0ee3ch),a		;aa79   ; turno de la salida de las bolas
	jp bola_otra		;aa7c
bola_vuela:		; Un paso cada cuatro vueltas
	inc (ix+007h)		;aa7f   ; cuadros del dibujo
	ld a,(ix+007h)		;aa82   ; cuadros del dibujo
	cp 004h		;aa85
	jp nz,bola_otra		;aa87   ; La siguiente
	ld (ix+007h),000h		;aa8a   ; cuadros del dibujo
	call tiro_avanza		;aa8e   ; tiro_avanza: Su paso
	cp 0f8h		;aa91
	jp nc,bola_fuera		;aa93   ; por los lados
	ld a,(iy+000h)		;aa96   ; y
	cp 008h		;aa99
	jp c,bola_fuera		;aa9b   ; por arriba
	cp 0b1h		;aa9e
	jp nc,bola_fuera		;aaa0   ; por abajo
	call choque_bala		;aaa3   ; le da a la nave?
	jr nc,bola_otra		;aaa6   ; La siguiente
	call mata_nave		;aaa8   ; mata_nave: La nave empieza a estallar
bola_otra:		; La siguiente
	ld a,(0ee2fh)		;aaab   ; bolas por repasar
	dec a			;aaae
	ld (0ee2fh),a		;aaaf   ; bolas por repasar
	ret z			;aab2
	call tiro_otro		;aab3   ; tiro_otro: Ficha y sprite siguientes
	jp bola		;aab6   ; bola: Una
bola_fuera:		; A borrar
	ld (ix+000h),002h		;aab9   ; tiro: 0 libre, 1 en vuelo, 2 fuera
	jp bola_otra		;aabd
bola_borra:		; Se aparca hasta que esten las siete de su tanda
	call tiro_limpia		;aac0   ; tiro_limpia: Ficha a cero y sprite fuera
	ld (ix+006h),000h		;aac3   ; dibujo
	ld (ix+007h),000h		;aac7   ; cuadros del dibujo
	ld (ix+009h),000h		;aacb   ; cuadros que espera
	ld (ix+00bh),000h		;aacf
	ld (ix+00ch),000h		;aad3
	ld (ix+00dh),000h		;aad7
	ld a,(ix+00ah)		;aadb   ; tanda
	or a			;aade
	jp nz,bola_borra_1		;aadf   ; La otra tanda
	ld a,(0ee39h)		;aae2   ; tiros recolocados
	inc a			;aae5
	ld (0ee39h),a		;aae6   ; tiros recolocados
	cp 007h		;aae9
	jr z,bolas_tanda_0		;aaeb   ; la septima
	ld (ix+008h),003h		;aaed   ; bola: 0 colocar, 1 espera, 2 vuela, 3 aparcada
	jp bola_otra		;aaf1   ; bola_otra: La siguiente
bolas_tanda_0:		; Las siete, a empezar
	ld a,000h		;aaf4
	ld (0eed7h),a		;aaf6
	ld (0eee7h),a		;aaf9
	ld (0eef7h),a		;aafc
	ld (0ef07h),a		;aaff
	ld (0ef17h),a		;ab02
	ld (0ef27h),a		;ab05
	ld (0ef37h),a		;ab08
	ld (0ee39h),a		;ab0b   ; tiros recolocados
	jp bola_otra		;ab0e   ; bola_otra: La siguiente
bola_borra_1:		; La otra tanda
	ld a,(0ee3ah)		;ab11   ; tiros perdidos
	inc a			;ab14
	ld (0ee3ah),a		;ab15   ; tiros perdidos
	cp 007h		;ab18
	jr z,bolas_tanda_1		;ab1a   ; Las siete, a empezar
	ld (ix+008h),003h		;ab1c   ; bola: 0 colocar, 1 espera, 2 vuela, 3 aparcada
	jp bola_otra		;ab20   ; bola_otra: La siguiente
bolas_tanda_1:		; Las siete, a empezar
	ld a,000h		;ab23
	ld (0ef47h),a		;ab25
	ld (0ef57h),a		;ab28
	ld (0ef67h),a		;ab2b
	ld (0ef77h),a		;ab2e
	ld (0ef87h),a		;ab31
	ld (0ef97h),a		;ab34
	ld (0efa7h),a		;ab37
	ld (0ee3ah),a		;ab3a   ; tiros perdidos
	jp bola_otra		;ab3d   ; bola_otra: La siguiente
tiros_jefe6:		; Jefe 6: ocho, uno cada veinte vueltas, y cada uno elige camino segun donde esta la nave
	ld b,008h		;ab40
tiro6:		; Uno
	ld a,(ix+000h)		;ab42   ; tiro: 0 libre, 1 en vuelo, 2 fuera
	or a			;ab45
	jp nz,tiro6_vuela		;ab46   ; Un paso cada dos vueltas
	ld a,(0ee30h)		;ab49   ; jefe 6: cuadros desde el ultimo tiro
	inc a			;ab4c
	ld (0ee30h),a		;ab4d   ; jefe 6: cuadros desde el ultimo tiro
	cp 014h		;ab50
	jp c,tiro6_otro		;ab52   ; todavia no
	xor a			;ab55
	ld (0ee30h),a		;ab56   ; jefe 6: cuadros desde el ultimo tiro
	ld (ix+000h),001h		;ab59   ; tiro: 0 libre, 1 en vuelo, 2 fuera
	ld a,(0ebedh)		;ab5d   ; x del jefe
	add a,020h		;ab60   ; sale por debajo del cuerpo, ocho puntos mas alla que el anterior
	ld (iy+001h),a		;ab62   ; x
	ld a,(0ee31h)		;ab65   ; jefe 6: turno
	sla a		;ab68
	sla a		;ab6a
	sla a		;ab6c
	add a,(iy+001h)		;ab6e   ; x
	ld (iy+001h),a		;ab71   ; x
	ld (iy+000h),097h		;ab74   ; desde abajo
	ld (iy+002h),0a0h		;ab78   ; dibujo 0xA0
	ld (iy+003h),004h		;ab7c   ; color
	jp tiro6		;ab80
tiro6_vuela:		; Un paso cada dos vueltas
	inc (ix+001h)		;ab83   ; ya tiene direccion
	ld a,(ix+001h)		;ab86   ; ya tiene direccion
	cp 002h		;ab89
	jp nz,tiro6_otro		;ab8b   ; tiro6_otro: El siguiente
	ld (ix+001h),000h		;ab8e   ; ya tiene direccion
	ld a,(0e4a0h)		;ab92   ; en que tercio de 32 puntos esta la nave
	srl a		;ab95
	srl a		;ab97
	srl a		;ab99
	srl a		;ab9b
	srl a		;ab9d
	ld (ix+002h),a		;ab9f   ; tercio en que esta la nave
	ld a,(iy+001h)		;aba2   ; x
	cp 060h		;aba5
	jp c,tiro6_izquierda		;aba7   ; el tiro esta en los tres primeros
	sub 060h		;abaa
	ld c,a			;abac
	srl c		;abad
	srl c		;abaf
	srl c		;abb1
	srl c		;abb3
	srl c		;abb5
	ld a,(ix+002h)		;abb7   ; tercio en que esta la nave
	sub c			;abba   ; la diferencia, sin bajar de cero
	jp nc,tiro6_camino		;abbb   ; Uno de ocho caminos
	ld a,000h		;abbe
	jr tiro6_camino		;abc0
tiro6_izquierda:		; El tercio de la nave mas uno
	ld a,(ix+002h)		;abc2   ; tercio en que esta la nave
	inc a			;abc5
	cp 008h		;abc6
	jp c,tiro6_camino		;abc8   ; Uno de ocho caminos
	ld a,007h		;abcb
tiro6_camino:		; Uno de ocho caminos
	ld (ix+003h),a		;abcd   ; camino elegido
	ld l,(ix+003h)		;abd0   ; camino elegido
	ld h,000h		;abd3
	add hl,hl			;abd5
	ld de,0ac52h		;abd6   ; Ocho caminos
	add hl,de			;abd9
	ld e,(hl)			;abda
	inc hl			;abdb
	ld d,(hl)			;abdc   ; DE = la entrada de la tabla
	ex de,hl			;abdd
	ld a,(ix+005h)		;abde   ; paso en x, o punto del camino
	cp 009h		;abe1
	jp c,tiro6_suma		;abe3   ; los nueve primeros pasos, siempre el primero de la lista
	sub 009h		;abe6
	sla a		;abe8
	cp 033h		;abea
	jr c,tiro6_paso		;abec   ; Avanza por la lista
	ld a,032h		;abee   ; y desde el 25, siempre el ultimo
tiro6_paso:		; Avanza por la lista
	ld e,a			;abf0
	ld d,000h		;abf1
	add hl,de			;abf3
tiro6_suma:		; (dy, dx)
	ld a,(iy+000h)		;abf4   ; y
	add a,(hl)			;abf7
	ld (iy+000h),a		;abf8   ; y
	inc hl			;abfb
	ld a,(iy+001h)		;abfc   ; x
	add a,(hl)			;abff
	ld (iy+001h),a		;ac00   ; x
	cp 0f0h		;ac03
	jp nc,tiro6_fuera		;ac05   ; por los lados
	ld a,(iy+000h)		;ac08   ; y
	cp 0b0h		;ac0b
	jp c,tiro6_choca		;ac0d   ; por abajo
tiro6_fuera:		; Libre
	ld (ix+000h),000h		;ac10   ; tiro: 0 libre, 1 en vuelo, 2 fuera
	ld (ix+001h),000h		;ac14   ; ya tiene direccion
	ld (ix+002h),000h		;ac18   ; tercio en que esta la nave
	ld (ix+003h),000h		;ac1c   ; camino elegido
	ld (ix+005h),000h		;ac20   ; paso en x, o punto del camino
	ld (iy+002h),000h		;ac24   ; patron
	ld (iy+003h),000h		;ac28   ; color
	jp tiro6_otro		;ac2c
tiro6_choca:		; Le da a la nave?
	call choque_bala		;ac2f   ; choque_bala: La bala o el tiro IY contra la nave
	jr nc,tiro6_punto		;ac32   ; El punto siguiente
	call mata_nave		;ac34   ; mata_nave: La nave empieza a estallar
tiro6_punto:		; El punto siguiente
	inc (ix+005h)		;ac37   ; paso en x, o punto del camino
tiro6_otro:		; El siguiente
	ld de,00004h		;ac3a
	add iy,de		;ac3d
	ld de,00010h		;ac3f
	add ix,de		;ac42
	ld a,(0ee31h)		;ac44   ; jefe 6: turno
	inc a			;ac47
	and 007h		;ac48
	ld (0ee31h),a		;ac4a   ; jefe 6: turno
	dec b			;ac4d
	jp nz,tiro6		;ac4e   ; tiro6: Uno
	ret			;ac51

; ----------------------------------------------------------------------
; DATOS tiro6_caminos_dir: Ocho caminos
;   0xac52..0xac62  (16 bytes)
DATA_tiro6_caminos_dir:
	defw 0ac62h,0ac96h,0accah,0acfeh,0ad32h,0ad66h,0ad9ah,0adceh	; ac52

; ----------------------------------------------------------------------
; DATOS tiro6_caminos: De 26 pasos (dy, dx)
;   0xac62..0xae02  (416 bytes)
DATA_tiro6_caminos:
	defb 0f8h,000h,0f8h,0feh,0f8h,0fch,0f8h,0fbh,0fah,0fbh,0f8h,0f8h,0fch,0f8h,0fdh,0f8h,0feh,0f8h,000h,0fbh,0ffh,0fah,000h,0fah,001h,0fah	; ac62  ..........................
	defb 000h,0fbh,002h,0f8h,003h,0f8h,004h,0f8h,008h,0f8h,006h,0fbh,008h,0fbh,008h,0fch,008h,0fdh,008h,0feh,008h,0ffh,008h,0ffh,008h,000h	; ac7c  ..........................
	defb 0f8h,000h,0f8h,000h,0f8h,0ffh,0f8h,0feh,0fbh,0feh,0fah,0fdh,0fbh,0fdh,0fch,0fch,0fdh,0fbh,000h,0fah,0ffh,0fah,000h,0f8h,001h,0fah	; ac96  ..........................
	defb 000h,0fah,003h,0fbh,004h,0fbh,005h,0fch,005h,0fdh,006h,0fdh,005h,0feh,008h,0feh,008h,0ffh,008h,0ffh,008h,0ffh,008h,000h,008h,000h	; acb0  ..........................
	defb 0f8h,000h,0f8h,000h,0fah,000h,0fah,0feh,0fah,0ffh,0fah,0feh,0fbh,0feh,0fbh,0feh,0fdh,0feh,0feh,0fch,0ffh,0fch,000h,0fch,001h,0fch	; acca  ..........................
	defb 002h,0fch,003h,0feh,005h,0feh,005h,0feh,006h,0feh,006h,0ffh,006h,0feh,006h,0ffh,006h,0ffh,006h,0ffh,006h,000h,008h,000h,008h,000h	; ace4  ..........................
	defb 0f8h,000h,0f8h,000h,0fah,000h,0fah,0ffh,0fah,000h,0fah,0ffh,0fbh,0ffh,0fbh,0ffh,0fdh,0ffh,0fdh,0ffh,000h,0ffh,003h,0ffh,003h,0ffh	; acfe  ..........................
	defb 005h,0ffh,005h,0ffh,006h,0ffh,006h,000h,006h,0ffh,006h,000h,006h,000h,006h,000h,006h,000h,006h,000h,006h,000h,008h,000h,008h,000h	; ad18  ..........................
	defb 0f8h,000h,0f8h,000h,0fah,000h,0fah,002h,0fah,001h,0fah,002h,0fbh,002h,0fbh,002h,0fdh,002h,0feh,004h,0ffh,004h,000h,006h,001h,004h	; ad32  ..........................
	defb 002h,004h,003h,002h,005h,002h,005h,002h,006h,002h,006h,001h,006h,002h,006h,001h,006h,001h,006h,001h,006h,000h,008h,000h,008h,000h	; ad4c  ..........................
	defb 0f8h,000h,0f8h,001h,0f8h,001h,0fah,002h,0f9h,003h,0fah,003h,0fbh,004h,0fch,006h,0fdh,008h,000h,004h,0ffh,004h,000h,004h,001h,004h	; ad66  ..........................
	defb 000h,004h,003h,008h,004h,006h,005h,004h,006h,003h,007h,003h,006h,002h,008h,001h,008h,001h,008h,001h,008h,001h,008h,001h,008h,000h	; ad80  ..........................
	defb 0f8h,000h,0f8h,002h,0f8h,004h,0f8h,005h,0fah,005h,0f8h,006h,0fch,006h,0fdh,006h,0feh,006h,000h,005h,0ffh,004h,000h,006h,001h,004h	; ad9a  ..........................
	defb 000h,005h,002h,006h,003h,006h,004h,006h,008h,006h,006h,005h,008h,005h,008h,004h,008h,002h,008h,001h,008h,001h,008h,001h,008h,000h	; adb4  ..........................
	defb 0f8h,000h,0f8h,002h,0f8h,005h,0f8h,007h,0fah,007h,0f8h,008h,0fch,008h,0fdh,008h,0feh,008h,000h,006h,0ffh,006h,000h,008h,001h,006h	; adce  ..........................
	defb 000h,006h,002h,008h,003h,008h,004h,008h,008h,008h,006h,007h,008h,007h,008h,005h,008h,002h,008h,001h,008h,001h,008h,001h,008h,000h	; ade8  ..........................

; ----------------------------------------------------------------------
; DATOS bola_dibujos: El dibujo de cada tanda
;   0xae02..0xae04  (2 bytes)
DATA_bola_dibujos:
	defb 0a0h,0a4h	; ae02

; ----------------------------------------------------------------------
; DATOS tiro_dibujos_dir: Los dibujos del tiro de cada jefe
;   0xae04..0xae12  (14 bytes)
DATA_tiro_dibujos_dir:
	defw 0ae12h,0ae16h,0ae1ah,0ae1eh,0ae22h,0ae26h,0ae2ah	; ae04

; ----------------------------------------------------------------------
; DATOS tiro_dibujos: De cuatro en cuatro
;   0xae12..0xae2e  (28 bytes)
DATA_tiro_dibujos:
	defb 0c4h,0c8h,0cch,0c0h	; ae12
	defb 0a8h,0a8h,0a8h,0a8h	; ae16
	defb 098h,098h,098h,098h	; ae1a
	defb 000h,000h,000h,000h	; ae1e
	defb 0b0h,0b4h,0b0h,0b4h	; ae22
	defb 000h,000h,000h,000h	; ae26
	defb 098h,098h,098h,098h	; ae2a

; ----------------------------------------------------------------------
; DATOS jefe3_sprite: En que sprite esta la cara que late
;   0xae2e..0xae3e  (16 bytes)
DATA_jefe3_sprite:
	defb 001h,002h,003h,004h,005h,006h,007h,008h,009h,008h,007h,006h,005h,004h,003h,002h	; ae2e  ................

; ----------------------------------------------------------------------
; DATOS bola_salidas_dir: Una lista por tanda
;   0xae3e..0xae42  (4 bytes)
DATA_bola_salidas_dir:
	defw 0ae42h,0ae50h	; ae3e  -> DATA_bola_salidas 0xae50

; ----------------------------------------------------------------------
; DATOS bola_salidas: Siete (dy, dx) desde el cuerpo; la septima no se usa
;   0xae42..0xae5e  (28 bytes)
DATA_bola_salidas:
	defb 00ah,0fah	; ae42
	defb 00eh,0feh	; ae44
	defb 012h,002h	; ae46
	defb 016h,006h	; ae48
	defb 01ah,00ah	; ae4a
	defb 01eh,00eh	; ae4c
	defb 022h,012h	; ae4e
	defb 03eh,0fah	; ae50
	defb 03ah,0feh	; ae52
	defb 036h,002h	; ae54
	defb 032h,006h	; ae56
	defb 02eh,00ah	; ae58
	defb 02ah,00eh	; ae5a
	defb 026h,012h	; ae5c

; ----------------------------------------------------------------------
; DATOS tiro_pasos: 32 direcciones para los jefes 1 y 7
;   0xae5e..0xae9e  (64 bytes)
DATA_tiro_pasos:
	defb 0feh,0fdh,0ffh,0fdh,0ffh,0fch,0ffh,0fbh,000h,0fbh,001h,0fbh,001h,0fch,001h,0fdh	; ae5e  ................
	defb 002h,0fdh,002h,0fbh,000h,0fdh,000h,0feh,002h,0fbh,001h,0feh,000h,0f8h,002h,0feh	; ae6e  ................
	defb 003h,0fch,003h,0fdh,003h,0fbh,0fdh,0fch,0fdh,0fdh,0fdh,0fbh,000h,0fch,004h,0fch	; ae7e  ................
	defb 0fch,0fch,002h,0feh,0feh,0feh,001h,0fah,0ffh,0fah,004h,0fbh,0fch,0fbh,002h,0fah	; ae8e  ................

; ----------------------------------------------------------------------
; DATOS tiro_columnas_dir: Cuatro filas de salidas
;   0xae9e..0xaea6  (8 bytes)
DATA_tiro_columnas_dir:
	defw 0aea6h,0aeb6h,0aec6h,0aeb6h	; ae9e  -> DATA_tiro_columnas 0xaeb6 0xaec6 0xaeb6

; ----------------------------------------------------------------------
; DATOS tiro_columnas: Tres filas de 16 x; la ultima de cada una no se usa
;   0xaea6..0xaed6  (48 bytes)
DATA_tiro_columnas:
	defb 008h,064h,038h,048h,058h,060h,078h,090h,010h,0a8h,0c0h,018h,020h,06eh,0a0h,02ch	; aea6  .d8HX`x..... n.,
	defb 008h,018h,05bh,064h,048h,050h,068h,078h,088h,03ch,0b8h,02ch,0e0h,07ch,0a4h,012h	; aeb6  ..[dHPhx.<.,.|..
	defb 010h,028h,038h,050h,060h,068h,020h,098h,0b0h,080h,0b8h,0c8h,018h,0a0h,02ch,03ch	; aec6  .(8P`h .......,<

; ----------------------------------------------------------------------
; DATOS tiro_pasos_2: Ocho direcciones para los jefes 2 y 5
;   0xaed6..0xaee6  (16 bytes)
DATA_tiro_pasos_2:
	defb 0fch,0fch	; aed6
	defb 0fch,0feh	; aed8
	defb 0fch,002h	; aeda
	defb 0fch,004h	; aedc
	defb 0fch,0fdh	; aede
	defb 0fch,0ffh	; aee0
	defb 0fch,003h	; aee2
	defb 0fch,002h	; aee4

; ----------------------------------------------------------------------
; DATOS tiro_desde: (dy, dx) desde el cuerpo, por ronda
;   0xaee6..0xaef4  (14 bytes)
DATA_tiro_desde:
	defb 028h,000h	; aee6
	defb 010h,038h	; aee8
	defb 000h,000h	; aeea
	defb 000h,028h	; aeec
	defb 000h,000h	; aeee
	defb 000h,000h	; aef0
	defb 018h,0f0h	; aef2

; ----------------------------------------------------------------------
; DATOS tiro_cuantos: Cuantos tiros, por ronda
;   0xaef4..0xaefb  (7 bytes)
DATA_tiro_cuantos:
	defb 00fh,00fh,002h,00eh,00fh,000h,00fh	; aef4

; ----------------------------------------------------------------------
; DATOS tiro_caida: Las velocidades de los que caen desde arriba
;   0xaefb..0xaf03  (8 bytes)
DATA_tiro_caida:
	defb 00bh,008h,004h,007h,005h,006h,00ah,009h	; aefb  ........

; ----------------------------------------------------------------------
; DATOS tiro_mascara: Cuantas direcciones se usan, por ronda
;   0xaf03..0xaf0a  (7 bytes)
DATA_tiro_mascara:
	defb 01fh,007h,000h,000h,007h,000h,01fh	; af03

; ----------------------------------------------------------------------
; DATOS bola_pasos_dir: Una lista por tanda
;   0xaf0a..0xaf0e  (4 bytes)
DATA_bola_pasos_dir:
	defw 0af0eh,0af1ch	; af0a  -> DATA_bola_pasos 0xaf1c

; ----------------------------------------------------------------------
; DATOS bola_pasos: Siete (dy, dx); la septima no se usa
;   0xaf0e..0xaf2a  (28 bytes)
DATA_bola_pasos:
	defb 001h,0fch	; af0e
	defb 002h,0fch	; af10
	defb 003h,0fch	; af12
	defb 004h,0fch	; af14
	defb 005h,0fch	; af16
	defb 006h,0fch	; af18
	defb 007h,0fch	; af1a
	defb 0ffh,0fch	; af1c
	defb 0feh,0fch	; af1e
	defb 0fdh,0fch	; af20
	defb 0fch,0fch	; af22
	defb 0fbh,0fch	; af24
	defb 0fah,0fch	; af26
	defb 0f9h,0fch	; af28

; ----------------------------------------------------------------------
; DATOS bola_esperas: Lo que espera cada tanda
;   0xaf2a..0xaf2c  (2 bytes)
DATA_bola_esperas:
	defb 00fh,01eh	; af2a

; ----------------------------------------------------------------------
; DATOS tiro3_alto: 0, y 16 puntos a cada lado
;   0xaf2c..0xaf2f  (3 bytes)
DATA_tiro3_alto:
	defb 000h,0e0h,0f0h	; af2c

; ----------------------------------------------------------------------
; DATOS tiro_colores: El color de los tiros, por ronda
;   0xaf2f..0xaf36  (7 bytes)
DATA_tiro_colores:
	defb 004h,006h,000h,000h,004h,000h,00ah	; af2f

; ======================================================================
; CODIGO 0xaf36..0xb06c  (310 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== FIN DE RONDA, NAVES Y GAME OVER =====
; ----------------------------------------------------------------------
fin_de_ronda:		; Modo 4: ronda siguiente o una nave menos
	call calla		;af36   ; calla: Silencio, guardando los registros
	call pantalla_limpia		;af39   ; pantalla_limpia: Borde negro, letras a 0 y sprites fuera
	ld hl,0000ah		;af3c
	call espera		;af3f   ; espera: HL cuadros parado
	ld a,(0e2efh)		;af42   ; ha caido la nave
	or a			;af45
	jp nz,pierde_nave		;af46   ; se ha perdido una nave
	ld a,(0e214h)		;af49   ; 1: la vuelta final de jefes
	or a			;af4c
	jr nz,fin_jefe		;af4d   ; vuelta de jefes
	ld a,(0e213h)		;af4f   ; ronda (0 a 7)
	cp 007h		;af52
	jp z,fin_ronda8		;af54   ; la ronda 8
	ld hl,0e213h		;af57   ; ronda (0 a 7)
	inc (hl)			;af5a
	ld a,(hl)			;af5b
	cp 007h		;af5c   ; tras la 7
	jr nz,fin_sigue		;af5e   ; Modo 0
	ld (hl),000h		;af60   ; vuelve a la primera
	ld a,001h		;af62
	ld (0e214h),a		;af64   ; y empieza la vuelta de jefes
	jp fin_sigue		;af67
fin_ronda8:		; Tras el final, otra vez la ronda 1
	ld a,000h		;af6a
	ld (0e213h),a		;af6c   ; ronda (0 a 7)
	jp fin_sigue		;af6f
fin_jefe:		; El jefe siguiente
	ld hl,0e213h		;af72   ; ronda (0 a 7)
	inc (hl)			;af75
	ld a,(hl)			;af76
	cp 007h		;af77   ; tras el septimo, la ronda 8
	jr nz,fin_sigue		;af79   ; Modo 0
	ld a,000h		;af7b
	ld (0e214h),a		;af7d   ; 1: la vuelta final de jefes
fin_sigue:		; Modo 0: a montarla
	xor a			;af80
	ld (0e2f0h),a		;af81   ; modo: 0 portada y entrada, 1 ronda, 2 tienda, 3 ronda 8, 4 fin de ronda
	ret			;af84
pierde_nave:		; Una menos
	ld hl,0e212h		;af85   ; naves de reserva
	dec (hl)			;af88
	ld a,(hl)			;af89
	cp 0ffh		;af8a
	jp z,fin_partida		;af8c   ; no quedaban
	ld a,(0e211h)		;af8f   ; partida: 0 ninguna, 1 un jugador, 2 y 3 dos, y a quien le toca
	cp 001h		;af92
	jp z,pierde_nave_sigue		;af94   ; un jugador
	ld a,(0e355h)		;af97   ; los datos del otro jugador
	cp 0ffh		;af9a
	jp z,pierde_nave_sigue		;af9c   ; el otro ya ha acabado
	call cambia_jugador		;af9f   ; le toca al otro
pierde_nave_sigue:		; Modo 0
	xor a			;afa2
	ld (0e2f0h),a		;afa3   ; modo: 0 portada y entrada, 1 ronda, 2 tienda, 3 ronda 8, 4 fin de ronda
	ld a,(0e213h)		;afa6   ; ronda (0 a 7)
	cp 007h		;afa9
	jr z,pierde_nave_8		;afab   ; en la ronda 8
	ld a,(0e214h)		;afad   ; 1: la vuelta final de jefes
	or a			;afb0
	ret z			;afb1   ; en la ronda, se repite
	xor a			;afb2
	ld (0e213h),a		;afb3   ; en la vuelta de jefes, desde el primero
	ret			;afb6
pierde_nave_8:		; Al primero de los siete jefes
	xor a			;afb7
	ld (0e213h),a		;afb8   ; ronda (0 a 7)
	ld a,001h		;afbb
	ld (0e214h),a		;afbd   ; 1: la vuelta final de jefes
	ret			;afc0
fin_partida:		; GAME OVER
	call game_over		;afc1   ; game_over: Letrero, musica 7 y 560 cuadros
	ld a,(0e211h)		;afc4   ; partida: 0 ninguna, 1 un jugador, 2 y 3 dos, y a quien le toca
	cp 001h		;afc7
	jp z,a_la_portada		;afc9   ; un jugador
	ld a,(0e355h)		;afcc   ; los datos del otro jugador
	cp 0ffh		;afcf
	jp z,a_la_portada		;afd1   ; el otro ya habia acabado
	call cambia_jugador		;afd4   ; le toca al otro
	xor a			;afd7
	ld (0e2f0h),a		;afd8   ; modo: 0 portada y entrada, 1 ronda, 2 tienda, 3 ronda 8, 4 fin de ronda
	ret			;afdb
a_la_portada:		; Sin partida
	xor a			;afdc
	ld (0e211h),a		;afdd   ; partida: 0 ninguna, 1 un jugador, 2 y 3 dos, y a quien le toca
	ld (0e2f0h),a		;afe0   ; modo: 0 portada y entrada, 1 ronda, 2 tienda, 3 ronda 8, 4 fin de ronda
	ld (0e32dh),a		;afe3   ; el disparo corta la presentacion
	ld (0e2eeh),a		;afe6   ; marcador de partida (0, el de la portada)
	ld hl,0e49fh		;afe9   ; sprite 0: y de la nave
	ld de,0e4a0h		;afec   ; x de la nave
	ld bc,00bb1h		;afef
	dec bc			;aff2
	ld (hl),000h		;aff3
	ldir		;aff5   ; todo el bloque, a cero
	ret			;aff7
cambia_jugador:		; Cambia los datos de los dos, 323 bytes
	ld ix,0e355h		;aff8   ; los datos del otro jugador
	ld iy,0e212h		;affc   ; naves de reserva
	ld bc,00143h		;b000
cambia_byte:		; Uno
	ld e,(ix+000h)		;b003
	ld a,(iy+000h)		;b006
	ld (ix+000h),a		;b009
	ld (iy+000h),e		;b00c
	inc ix		;b00f
	inc iy		;b011
	dec bc			;b013
	ld a,b			;b014
	or c			;b015
	jr nz,cambia_byte		;b016   ; Uno
	ld a,(0e211h)		;b018   ; partida: 0 ninguna, 1 un jugador, 2 y 3 dos, y a quien le toca
	inc a			;b01b   ; de 2 a 3 y de 3 a 2
	and 003h		;b01c
	set 1,a		;b01e
	ld (0e211h),a		;b020   ; partida: 0 ninguna, 1 un jugador, 2 y 3 dos, y a quien le toca
	ret			;b023
game_over:		; Letrero, musica 7 y 560 cuadros
	call pantalla_limpia		;b024   ; pantalla_limpia: Borde negro, letras a 0 y sprites fuera
	call graficos_portada		;b027   ; graficos_portada: Letras y colores de la portada en los tres tercios
	ld a,007h		;b02a
	call suena		;b02c   ; suena: Toca el sonido A guardando los registros
	ld hl,0b06ch		;b02f   ; "GAME OVER", "PLAYER 1 GAME OVER" y "PLAYER 2 GAME OVER"
	ld a,(0e211h)		;b032   ; partida: 0 ninguna, 1 un jugador, 2 y 3 dos, y a quien le toca
	cp 001h		;b035   ; un jugador
	jr z,game_over_pinta		;b037   ; En el centro
	ld hl,0b07eh		;b039
	cp 003h		;b03c   ; el segundo
	jr nz,game_over_pinta		;b03e   ; En el centro
	ld hl,0b090h		;b040
game_over_pinta:		; En el centro
	ld de,01987h		;b043
	ld bc,00012h		;b046
	call 0005ch		;b049   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ld hl,00230h		;b04c   ; 560 cuadros
	call espera		;b04f   ; espera: HL cuadros parado
	call calla		;b052   ; calla: Silencio, guardando los registros
	ld a,000h		;b055
	ld (0e2eeh),a		;b057   ; marcador de partida (0, el de la portada)
	ld (0e2f0h),a		;b05a   ; modo: 0 portada y entrada, 1 ronda, 2 tienda, 3 ronda 8, 4 fin de ronda
	ld hl,0e49fh		;b05d   ; sprite 0: y de la nave
	ld de,0e4a0h		;b060   ; x de la nave
	ld bc,00bb1h		;b063
	dec bc			;b066
	ld (hl),000h		;b067
	ldir		;b069
	ret			;b06b

; ----------------------------------------------------------------------
; DATOS textos_game_over: "GAME OVER", "PLAYER 1 GAME OVER" y "PLAYER 2 GAME
;   OVER"
;   0xb06c..0xb0a2  (54 bytes)
DATA_textos_game_over:
	defb 000h,000h,000h,000h,007h,001h,00dh,005h,000h,00fh,016h,005h,012h,000h,000h,000h,000h,000h	; b06c  ..................
	defb 010h,00ch,001h,019h,005h,012h,000h,01ch,000h,007h,001h,00dh,005h,000h,00fh,016h,005h,012h	; b07e  ..................
	defb 010h,00ch,001h,019h,005h,012h,000h,01dh,000h,007h,001h,00dh,005h,000h,00fh,016h,005h,012h	; b090  ..................

; ----------------------------------------------------------------------
; DATOS portada_letras: Las letras de la portada, de 8 en 8 bytes: alfabeto,
;   SEGA, PONYCA y el titulo. Se copian 2048 bytes, asi que las ultimas se
;   llevan los primeros sprites
;   0xb0a2..0xb84a  (1960 bytes)

; ----------------------------------------------------------------------
; ===== GRAFICOS DE LA PORTADA Y SPRITES COMUNES =====
; ----------------------------------------------------------------------
DATA_portada_letras:
	defb 015h,00ch,03ch,0b2h,0ffh,0d5h,0f8h,023h	; b0a2  ..<....#
	defb 000h,01ch,036h,063h,063h,07fh,063h,063h	; b0aa  ..6cc.cc
	defb 000h,07eh,063h,063h,07eh,063h,063h,07eh	; b0b2  .~cc~cc~
	defb 000h,01eh,033h,060h,060h,060h,033h,01eh	; b0ba  ..3```3.
	defb 000h,07ch,066h,063h,063h,063h,066h,07ch	; b0c2  .|fcccf|
	defb 000h,07fh,060h,060h,07eh,060h,060h,07fh	; b0ca  ..``~``.
	defb 000h,07fh,060h,060h,07eh,060h,060h,060h	; b0d2  ..``~```
	defb 000h,01fh,030h,060h,067h,063h,033h,01fh	; b0da  ..0`gc3.
	defb 000h,063h,063h,063h,07fh,063h,063h,063h	; b0e2  .ccc.ccc
	defb 000h,03fh,00ch,00ch,00ch,00ch,00ch,03fh	; b0ea  .?.....?
	defb 000h,003h,003h,003h,003h,003h,063h,03eh	; b0f2  ......c>
	defb 000h,063h,066h,06ch,078h,07ch,06eh,067h	; b0fa  .cflx|ng
	defb 000h,060h,060h,060h,060h,060h,060h,07fh	; b102  .``````.
	defb 000h,063h,077h,07fh,07fh,06bh,063h,063h	; b10a  .cw..kcc
	defb 000h,063h,073h,07bh,07fh,06fh,067h,063h	; b112  .cs{.ogc
	defb 000h,03eh,063h,063h,063h,063h,063h,03eh	; b11a  .>ccccc>
	defb 000h,07eh,063h,063h,063h,07eh,060h,060h	; b122  .~ccc~``
	defb 000h,03eh,063h,063h,063h,06fh,066h,03dh	; b12a  .>cccof=
	defb 000h,07eh,063h,063h,067h,07ch,06eh,067h	; b132  .~ccg|ng
	defb 000h,03ch,066h,060h,03eh,003h,063h,03eh	; b13a  .<f`>.c>
	defb 000h,03fh,00ch,00ch,00ch,00ch,00ch,00ch	; b142  .?......
	defb 000h,063h,063h,063h,063h,063h,063h,03eh	; b14a  .cccccc>
	defb 000h,063h,063h,063h,077h,03eh,01ch,008h	; b152  .cccw>..
	defb 000h,063h,063h,06bh,07fh,07fh,077h,063h	; b15a  .cck..wc
	defb 000h,063h,077h,03eh,01ch,03eh,077h,063h	; b162  .cw>.>wc
	defb 000h,033h,033h,033h,01eh,00ch,00ch,00ch	; b16a  .333....
	defb 000h,07fh,007h,00eh,01ch,038h,070h,07fh	; b172  .....8p.
	defb 000h,01ch,026h,063h,063h,063h,032h,01ch	; b17a  ..&ccc2.
	defb 000h,00ch,01ch,00ch,00ch,00ch,00ch,03fh	; b182  .......?
	defb 000h,03eh,063h,007h,01eh,03ch,070h,07fh	; b18a  .>c..<p.
	defb 000h,03fh,006h,00ch,01eh,003h,063h,03eh	; b192  .?....c>
	defb 000h,00eh,01eh,036h,066h,07fh,006h,006h	; b19a  ...6f...
	defb 000h,07eh,060h,07eh,003h,003h,063h,03eh	; b1a2  .~`~..c>
	defb 000h,01eh,030h,060h,07eh,063h,063h,03eh	; b1aa  ..0`~cc>
	defb 000h,07fh,063h,006h,00ch,018h,018h,018h	; b1b2  ..c.....
	defb 000h,03ch,062h,072h,03ch,04fh,043h,03eh	; b1ba  .<br<OC>
	defb 000h,03eh,063h,063h,03fh,003h,006h,03ch	; b1c2  .>cc?..<
	defb 000h,008h,03eh,068h,03eh,00bh,03eh,008h	; b1ca  ..>h>.>.
	defb 000h,01ch,01ch,01ch,018h,018h,000h,018h	; b1d2  ........
	defb 000h,00ch,018h,030h,030h,030h,018h,00ch	; b1da  ...000..
	defb 000h,018h,00ch,006h,006h,006h,00ch,018h	; b1e2  ........
	defb 000h,000h,000h,000h,000h,000h,018h,018h	; b1ea  ........
	defb 000h,000h,018h,018h,000h,018h,018h,000h	; b1f2  ........
	defb 000h,03eh,07fh,063h,006h,01ch,000h,01ch	; b1fa  .>.c....
	defb 03ch,042h,099h,0a1h,0a1h,099h,042h,03ch	; b202  <B....B<
	defb 000h,036h,036h,024h,000h,000h,000h,000h	; b20a  .66$....
	defb 01ch,02eh,05fh,0ffh,0ffh,07eh,03ch,000h	; b212  .._..~<.
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; b21a  ........
	defb 000h,001h,007h,00fh,00fh,00fh,00fh,00fh	; b222  ........
	defb 000h,0f0h,0fch,0feh,0feh,0feh,0fch,0f0h	; b22a  ........
	defb 000h,00fh,03fh,07fh,07eh,07fh,03fh,00fh	; b232  ..?.~.?.
	defb 000h,080h,0e0h,0f0h,000h,0f0h,0e0h,080h	; b23a  ........
	defb 000h,000h,000h,000h,000h,018h,018h,030h	; b242  .......0
	defb 000h,000h,002h,004h,008h,010h,020h,000h	; b24a  ...... .
	defb 03fh,07fh,060h,07eh,03fh,003h,07fh,07eh	; b252  ?.`~?..~
	defb 03fh,07fh,060h,07eh,07eh,060h,07fh,03fh	; b25a  ?.`~~`.?
	defb 03fh,07fh,060h,06fh,06fh,063h,07fh,03fh	; b262  ?.`ooc.?
	defb 01ch,01ch,036h,036h,036h,063h,06fh,06fh	; b26a  ..666coo
	defb 000h,007h,005h,007h,004h,004h,000h,000h	; b272  ........
	defb 000h,075h,057h,057h,057h,075h,000h,000h	; b27a  .uWWWu..
	defb 000h,057h,054h,024h,024h,027h,000h,000h	; b282  .WT$$'..
	defb 000h,020h,050h,070h,050h,050h,000h,000h	; b28a  . PpPP..
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b292  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0feh,0ffh,0feh	; b29a  ........
	defb 000h,000h,000h,000h,000h,000h,003h,00fh	; b2a2  ........
	defb 000h,000h,000h,000h,000h,000h,0f0h,0feh	; b2aa  ........
	defb 000h,000h,000h,000h,001h,003h,007h,01fh	; b2b2  ........
	defb 01fh,03fh,07fh,0ffh,0ffh,0ffh,0ffh,0ffh	; b2ba  .?......
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0feh	; b2c2  ........
	defb 080h,0e0h,0f0h,0f8h,0fch,0e8h,057h,0afh	; b2ca  ......W.
	defb 000h,000h,000h,000h,000h,000h,0c0h,0f1h	; b2d2  ........
	defb 000h,000h,000h,000h,000h,000h,001h,0e3h	; b2da  ........
	defb 000h,000h,000h,000h,000h,000h,0e3h,0ffh	; b2e2  ........
	defb 000h,000h,000h,000h,000h,0f0h,0f4h,0ebh	; b2ea  ........
	defb 000h,000h,000h,000h,00fh,03fh,0ffh,0ffh	; b2f2  .....?..
	defb 000h,000h,000h,000h,0c0h,0f0h,0fch,0feh	; b2fa  ........
	defb 000h,03fh,07fh,07fh,03fh,01fh,00fh,007h	; b302  .?..?...
	defb 0ffh,0ffh,0ffh,0feh,0fdh,0fah,0f5h,0fah	; b30a  ........
	defb 0f5h,0eah,0d5h,0a0h,040h,080h,000h,000h	; b312  ....@...
	defb 07dh,0aah,055h,02ah,004h,000h,000h,000h	; b31a  }.U*....
	defb 057h,083h,003h,003h,001h,001h,001h,001h	; b322  W.......
	defb 0f3h,0ebh,0d5h,0a9h,0d0h,0a0h,0d0h,0a8h	; b32a  ........
	defb 0f7h,0efh,0d7h,0afh,05fh,0beh,07dh,0bah	; b332  ...._.}.
	defb 0ffh,0ffh,0ffh,0abh,055h,0aah,0f9h,0f8h	; b33a  ....U...
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,07fh,0ffh	; b342  ........
	defb 000h,080h,0c0h,0e0h,0f8h,0fch,0ffh,0ffh	; b34a  ........
	defb 000h,000h,000h,000h,000h,000h,010h,0f8h	; b352  ........
	defb 000h,000h,000h,000h,003h,00fh,01fh,03fh	; b35a  .......?
	defb 000h,000h,000h,000h,0f0h,0fch,0feh,0ffh	; b362  ........
	defb 000h,000h,000h,000h,000h,001h,003h,003h	; b36a  ........
	defb 000h,000h,000h,000h,000h,0e0h,0f9h,0ffh	; b372  ........
	defb 000h,000h,000h,000h,000h,000h,0c0h,0e0h	; b37a  ........
	defb 000h,000h,00fh,07fh,0ffh,0ffh,0ffh,07fh	; b382  ........
	defb 000h,0e0h,0f0h,0e8h,0f4h,0e8h,0f4h,0e8h	; b38a  ........
	defb 007h,007h,007h,007h,007h,007h,007h,00fh	; b392  ........
	defb 0f4h,0fah,0f4h,0eah,0f5h,0ebh,0efh,0ffh	; b39a  ........
	defb 01fh,03fh,07fh,0ffh,0ffh,0ffh,0ffh,0abh	; b3a2  .?......
	defb 007h,0ffh,0ffh,0ffh,0feh,0f9h,0f7h,0cfh	; b3aa  ........
	defb 081h,081h,081h,071h,0f5h,0ebh,0f5h,0e8h	; b3b2  ...q....
	defb 0d0h,0e9h,0d5h,0e9h,0f5h,0ebh,0f7h,0fbh	; b3ba  ........
	defb 0fdh,0feh,0fdh,0feh,0fdh,0feh,0fdh,0feh	; b3c2  ........
	defb 07dh,0bah,01dh,09fh,00fh,082h,001h,080h	; b3ca  }.......
	defb 0fch,0fdh,0fdh,0fbh,0f7h,0afh,05fh,0bfh	; b3d2  ......_.
	defb 0ffh,0feh,0fdh,0fah,0f5h,0eah,0d4h,0a8h	; b3da  ........
	defb 0ffh,0bfh,04fh,0b7h,078h,07fh,0ffh,0ffh	; b3e2  ..O.x...
	defb 0f4h,0eah,0f4h,0e8h,014h,0feh,0fdh,0fah	; b3ea  ........
	defb 07fh,07eh,0fdh,0feh,0fdh,07eh,07fh,03fh	; b3f2  .~...~.?
	defb 0ffh,0bfh,05fh,0afh,017h,08bh,045h,0a2h	; b3fa  .._...E.
	defb 099h,0fbh,0fdh,0fah,0f5h,0eah,0d4h,0a8h	; b402  ........
	defb 0ffh,0ffh,0ffh,0feh,0fdh,0feh,0fdh,0feh	; b40a  ........
	defb 0d0h,0a0h,050h,0a0h,041h,083h,007h,08fh	; b412  ..P.A...
	defb 07fh,07fh,0ffh,0feh,0fdh,0fah,0f5h,0fah	; b41a  ........
	defb 0d4h,0a8h,050h,0a0h,040h,080h,000h,000h	; b422  ..P.@...
	defb 00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh	; b42a  ........
	defb 0ffh,0feh,0fdh,0fah,0f5h,0fah,0f4h,0fah	; b432  ........
	defb 054h,0abh,043h,083h,003h,007h,007h,007h	; b43a  T.C.....
	defb 037h,0ebh,0d5h,0eah,0d0h,0e8h,0d0h,0e8h	; b442  7.......
	defb 0f4h,0fah,0f5h,0fah,0fdh,07eh,07dh,07eh	; b44a  .....~}~
	defb 0fbh,0fdh,0fdh,0feh,0ffh,0feh,07fh,0beh	; b452  ........
	defb 0ffh,0ffh,0ffh,0ffh,07fh,0ffh,07fh,0bfh	; b45a  ........
	defb 0fdh,0feh,0fdh,0feh,0fdh,0feh,0fdh,0feh	; b462  ........
	defb 000h,080h,000h,080h,001h,081h,043h,083h	; b46a  ......C.
	defb 07fh,07fh,0ffh,0feh,0ffh,0feh,0fdh,0fah	; b472  ........
	defb 0d1h,0a1h,053h,0bfh,07fh,0ffh,07fh,08fh	; b47a  ..S.....
	defb 0ffh,0ebh,0d7h,0ebh,0d1h,0e9h,0f1h,0fdh	; b482  ........
	defb 0fdh,0fah,0fdh,0fah,0f5h,0fah,0f5h,0fah	; b48a  ........
	defb 03fh,01fh,00fh,003h,000h,01eh,07fh,0feh	; b492  ?.......
	defb 0f9h,0feh,0ffh,0ffh,0ffh,03fh,01fh,08fh	; b49a  .....?..
	defb 050h,0a0h,000h,080h,0c0h,0e0h,0d0h,0e8h	; b4a2  P.......
	defb 0fdh,07eh,07fh,07eh,07fh,03fh,03fh,01fh	; b4aa  .~.~.??.
	defb 05fh,0bfh,07fh,0ffh,0ffh,0feh,0fdh,0fah	; b4b2  _.......
	defb 0f5h,0eah,0d4h,0a8h,050h,0a0h,040h,080h	; b4ba  ....P.@.
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0fbh	; b4c2  ........
	defb 00fh,00fh,00fh,00fh,007h,007h,007h,007h	; b4ca  ........
	defb 0f5h,0fah,0fdh,0fah,0fdh,0feh,0fdh,0feh	; b4d2  ........
	defb 007h,00fh,00fh,09fh,03fh,0bfh,05fh,087h	; b4da  ....?._.
	defb 0f5h,0ffh,0ffh,0fah,0f5h,0eah,0f4h,0e8h	; b4e2  ........
	defb 07fh,0feh,0ffh,0bfh,07fh,0bfh,01fh,01fh	; b4ea  ........
	defb 07fh,0bfh,05fh,0afh,05fh,0afh,0dfh,0eah	; b4f2  .._._...
	defb 05fh,0afh,0d7h,0ebh,0d5h,0fah,055h,0aah	; b4fa  _.....U.
	defb 0ffh,0feh,0ffh,0ffh,0ffh,0aah,015h,00ah	; b502  ........
	defb 047h,0a7h,04fh,0afh,05fh,0bah,045h,08ah	; b50a  G.O._.E.
	defb 0fdh,0fah,0f5h,0fah,0f4h,0aah,054h,0a8h	; b512  ......T.
	defb 00fh,01fh,01fh,03fh,07fh,0ffh,057h,02ah	; b51a  ...?..W*
	defb 0ffh,0ffh,0dfh,0afh,057h,0a3h,043h,0a7h	; b522  ....W.C.
	defb 0f5h,0fbh,0f7h,0fbh,0fbh,0fbh,0f5h,0fbh	; b52a  ........
	defb 0fdh,0fah,0fdh,0fah,0fdh,0fah,0fdh,0feh	; b532  ........
	defb 00fh,08fh,00fh,00fh,00fh,01fh,05fh,0bfh	; b53a  ......_.
	defb 0f4h,0e8h,0f4h,0e8h,0f4h,0e8h,0d1h,0abh	; b542  ........
	defb 01fh,03fh,03fh,07fh,07fh,0feh,0fdh,0fah	; b54a  .??.....
	defb 0f5h,0eah,0d4h,0a8h,050h,0a0h,040h,080h	; b552  ....P.@.
	defb 003h,003h,001h,001h,000h,000h,000h,000h	; b55a  ........
	defb 0ffh,0feh,0ffh,0ffh,0ffh,0ffh,07fh,07eh	; b562  .......~
	defb 047h,0a7h,057h,0abh,0d3h,0ebh,0d5h,0a8h	; b56a  G.W.....
	defb 0f4h,0eah,0f5h,0fah,0d5h,0aah,054h,0a0h	; b572  ......T.
	defb 01fh,01eh,00dh,082h,001h,000h,000h,000h	; b57a  ........
	defb 055h,0aah,050h,080h,000h,000h,000h,000h	; b582  U.P.....
	defb 054h,080h,000h,000h,000h,000h,000h,000h	; b58a  T.......
	defb 005h,000h,000h,000h,000h,000h,000h,000h	; b592  ........
	defb 040h,000h,000h,000h,000h,000h,000h,000h	; b59a  @.......
	defb 015h,00ah,000h,000h,000h,000h,000h,000h	; b5a2  ........
	defb 041h,082h,001h,000h,000h,000h,000h,000h	; b5aa  A.......
	defb 05dh,0aah,054h,028h,000h,000h,000h,000h	; b5b2  ].T(....
	defb 0ffh,0ffh,07fh,02fh,015h,00ah,005h,000h	; b5ba  .../....
	defb 0ffh,0feh,0fdh,0eah,055h,0aah,050h,000h	; b5c2  ....U.P.
	defb 05fh,0bfh,07fh,0ffh,0ffh,0afh,055h,0aah	; b5ca  _.....U.
	defb 0f5h,0eah,0d4h,0a8h,0d0h,0a0h,0d0h,0e8h	; b5d2  ........
	defb 07dh,07ah,015h,02ah,004h,000h,000h,000h	; b5da  }z.*....
	defb 050h,0a0h,000h,000h,000h,000h,000h,001h	; b5e2  P.......
	defb 040h,000h,007h,01fh,03fh,07fh,0ffh,0ffh	; b5ea  @...?...
	defb 000h,000h,0c0h,0f0h,0ffh,0ffh,0ffh,0ffh	; b5f2  ........
	defb 000h,001h,01fh,07fh,0ffh,0ffh,0ffh,0ffh	; b5fa  ........
	defb 00fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b602  ........
	defb 0c0h,0e0h,0d0h,0a8h,050h,0a0h,040h,080h	; b60a  ....P.@.
	defb 000h,000h,000h,001h,001h,000h,000h,000h	; b612  ........
	defb 000h,000h,0f0h,0ffh,0ffh,0ffh,03fh,03fh	; b61a  ......??
	defb 000h,01eh,0ffh,0feh,0fdh,0fah,0f5h,0fah	; b622  ........
	defb 000h,000h,01fh,0bfh,07fh,09fh,01fh,03fh	; b62a  .......?
	defb 000h,000h,000h,0e3h,0f7h,0efh,0d3h,0abh	; b632  ........
	defb 000h,000h,000h,080h,0c0h,0e0h,0f9h,0ffh	; b63a  ........
	defb 000h,000h,000h,00fh,03fh,07fh,0ffh,0ffh	; b642  ....?...
	defb 015h,002h,001h,080h,0c0h,0e0h,0f0h,0f8h	; b64a  ........
	defb 050h,0a8h,050h,0a0h,040h,000h,000h,000h	; b652  P.P.@...
	defb 003h,007h,003h,000h,000h,000h,000h,000h	; b65a  ........
	defb 0ffh,0ffh,0ffh,0ffh,03fh,01eh,01dh,00ah	; b662  ....?...
	defb 0fdh,0fah,0d5h,0aah,054h,0a8h,050h,0a7h	; b66a  ....T.P.
	defb 05fh,0afh,057h,08fh,01fh,03fh,0ffh,0ffh	; b672  _.W..?..
	defb 0fdh,0fah,0fdh,0fah,0f5h,0eah,0d4h,0a8h	; b67a  ........
	defb 040h,080h,000h,000h,000h,007h,01fh,03fh	; b682  @......?
	defb 000h,000h,000h,000h,000h,0a0h,0d1h,0e9h	; b68a  ........
	defb 07fh,07fh,07fh,0fdh,0fdh,0fbh,0fbh,0fbh	; b692  ........
	defb 0f4h,0fah,0f4h,0fah,0f4h,0fah,0f4h,0fah	; b69a  ........
	defb 03fh,07eh,07dh,07eh,0fdh,0feh,0fdh,0fah	; b6a2  ?~}~....
	defb 053h,0a3h,047h,08fh,05fh,0bfh,07fh,0bfh	; b6aa  S.G._...
	defb 0ffh,0ffh,0ffh,0ffh,0f5h,0eah,0d5h,0a8h	; b6b2  ........
	defb 0ffh,0ffh,0ffh,0ffh,05fh,0beh,05dh,02ah	; b6ba  ...._.]*
	defb 0f4h,0e8h,0d4h,0a8h,050h,0a0h,040h,080h	; b6c2  ....P.@.
	defb 005h,000h,001h,003h,007h,00fh,00fh,01fh	; b6ca  ........
	defb 07fh,0ffh,0ffh,0ffh,0ffh,0ffh,0feh,0feh	; b6d2  ........
	defb 0ffh,0feh,0f5h,0eah,0d5h,03fh,07fh,0ffh	; b6da  .....?..
	defb 050h,0a0h,041h,081h,003h,003h,0c7h,0efh	; b6e2  P.A.....
	defb 07fh,0fbh,0f5h,0eah,0d4h,0e8h,0d4h,0a8h	; b6ea  ........
	defb 0f5h,0fbh,0f5h,0fbh,0f7h,0fbh,0f7h,0efh	; b6f2  ........
	defb 0f7h,0fbh,0f7h,0ebh,0f5h,0e9h,0d5h,0e9h	; b6fa  ........
	defb 0f5h,0fbh,0fdh,0fbh,0fdh,0fdh,0ffh,0ffh	; b702  ........
	defb 0fdh,0fah,0fdh,0fah,0f5h,0fah,0f5h,0fah	; b70a  ........
	defb 05fh,0bfh,07fh,0ffh,0ffh,0ffh,0f5h,0eah	; b712  _.......
	defb 095h,0cah,0e4h,0f2h,0ffh,0feh,07dh,0aah	; b71a  ......}.
	defb 000h,000h,001h,007h,01fh,03fh,07fh,0feh	; b722  .....?..
	defb 000h,080h,0c0h,0a0h,050h,0a0h,040h,0a0h	; b72a  ....P.@.
	defb 000h,000h,000h,000h,000h,000h,000h,001h	; b732  ........
	defb 01fh,03fh,03fh,03fh,07fh,07fh,0ffh,0ffh	; b73a  .???....
	defb 0fdh,0fah,0fdh,0fah,0fdh,0fah,0ffh,0ffh	; b742  ........
	defb 07fh,09fh,01fh,0bfh,07fh,0ffh,0ffh,0ffh	; b74a  ........
	defb 0f7h,0f7h,0f7h,0f7h,0f7h,0f7h,0f7h,0e7h	; b752  ........
	defb 0d1h,0a1h,051h,0a3h,043h,0a7h,05fh,0beh	; b75a  ..Q.C._.
	defb 0f7h,0efh,0d7h,0efh,0d3h,0a3h,053h,0a3h	; b762  ......S.
	defb 0d0h,0e8h,0d0h,0e8h,0d4h,0eah,0f4h,0eah	; b76a  ........
	defb 0ffh,0ffh,07fh,07fh,03fh,01fh,01fh,00fh	; b772  ....?...
	defb 0f5h,0eah,0f4h,0eah,0f4h,0eah,0f5h,0fah	; b77a  ........
	defb 07fh,07fh,07fh,07fh,07fh,07fh,07fh,0ffh	; b782  ........
	defb 0d5h,0e8h,0d0h,0e8h,0d4h,0eah,0feh,0ffh	; b78a  ........
	defb 055h,0abh,057h,00fh,01fh,03fh,0ffh,0ffh	; b792  U.W..?..
	defb 0fdh,0feh,0fdh,0fah,0fdh,0fah,0f5h,0eah	; b79a  ........
	defb 040h,080h,000h,080h,000h,000h,000h,000h	; b7a2  @.......
	defb 003h,007h,007h,002h,001h,000h,000h,000h	; b7aa  ........
	defb 0ffh,0fah,0d5h,0aah,054h,0a0h,000h,000h	; b7b2  ....T...
	defb 0ffh,0afh,057h,0abh,015h,002h,001h,000h	; b7ba  ..W.....
	defb 0ffh,0feh,0fdh,0eah,055h,0a8h,050h,000h	; b7c2  ....U.P.
	defb 057h,0afh,043h,082h,001h,000h,000h,000h	; b7ca  W.C.....
	defb 0fdh,0fah,0f5h,0aah,054h,0a8h,000h,000h	; b7d2  ....T...
	defb 047h,08fh,00fh,002h,005h,002h,000h,000h	; b7da  G.......
	defb 0f5h,0fah,055h,0aah,054h,080h,000h,000h	; b7e2  ..U.T...
	defb 00fh,01fh,01dh,00ah,005h,002h,000h,000h	; b7ea  ........
	defb 0f5h,0fah,05dh,0aah,055h,00ah,000h,000h	; b7f2  ..].U...
	defb 0ffh,0feh,07dh,0aah,015h,00ah,000h,000h	; b7fa  ..}.....
	defb 0ffh,0afh,055h,0aah,055h,00ah,001h,000h	; b802  ..U.U...
	defb 0ffh,0ffh,0fdh,0fah,055h,0aah,054h,000h	; b80a  ....U.T.
	defb 0d4h,0a8h,050h,0a0h,040h,000h,000h,000h	; b812  ..P.@...
	defb 07fh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; b81a  ........
	defb 000h,07eh,063h,063h,063h,07eh,060h,060h	; b822  .~ccc~``
	defb 000h,03eh,063h,063h,063h,063h,063h,03eh	; b82a  .>ccccc>
	defb 000h,063h,073h,07bh,07fh,06fh,067h,063h	; b832  .cs{.ogc
	defb 000h,033h,033h,033h,01eh,00ch,00ch,00ch	; b83a  .333....
	defb 000h,000h,000h,000h,01eh,000h,000h,000h	; b842  ........

; ----------------------------------------------------------------------
; DATOS sprites_comunes_datos: Sprites 0x14 a 0x5B: llamas, bala, SHOP, SEL,
;   estallido, monedas y anillos
;   0xb84a..0xba8a  (576 bytes)
DATA_sprites_comunes_datos:
	defb 000h,000h,000h,000h,000h,03fh,063h,0ebh,0efh,0ech,061h,03fh,000h,000h,000h,000h	; b84a  .....?c...a?....
	defb 000h,000h,000h,000h,000h,000h,0e0h,0f8h,09fh,038h,0e0h,000h,000h,000h,000h,000h	; b85a  .........8......
	defb 000h,000h,000h,000h,000h,000h,007h,01fh,0f9h,01ch,007h,000h,000h,000h,000h,000h	; b86a  ................
	defb 000h,000h,000h,000h,000h,0fch,0c6h,0d7h,0f7h,037h,086h,0fch,000h,000h,000h,000h	; b87a  .........7......
	defb 000h,000h,000h,000h,000h,001h,003h,007h,007h,003h,001h,000h,000h,000h,000h,000h	; b88a  ................
	defb 000h,000h,000h,000h,000h,080h,0c0h,0e0h,0e0h,0c0h,080h,000h,000h,000h,000h,000h	; b89a  ................
	defb 003h,00fh,01fh,031h,073h,071h,0fdh,0f1h,0ffh,0f8h,07ah,07ah,03ah,018h,00fh,003h	; b8aa  ...1sq....zz:...
	defb 0c0h,0f0h,0f8h,05ch,05eh,01eh,05fh,05fh,0ffh,08fh,0aeh,08eh,0bch,0b8h,0f0h,0c0h	; b8ba  ...\^.__........
	defb 003h,00fh,01fh,03fh,07fh,062h,0eeh,0e2h,0fah,0e2h,07fh,07fh,03fh,01fh,00fh,003h	; b8ca  ...?.b......?...
	defb 0c0h,0f0h,0f8h,0fch,0feh,02eh,0efh,02fh,0efh,023h,0feh,0feh,0fch,0f8h,0f0h,0c0h	; b8da  ......./.#......
	defb 000h,000h,001h,021h,010h,001h,005h,002h,06ch,002h,005h,001h,010h,021h,001h,000h	; b8ea  ...!....l....!..
	defb 000h,000h,000h,008h,010h,000h,040h,080h,06ch,080h,040h,000h,010h,008h,000h,000h	; b8fa  ......@.l.@.....
	defb 003h,00fh,019h,033h,067h,04eh,0dfh,0dfh,0dfh,0cfh,06fh,07fh,03fh,01eh,00fh,003h	; b90a  ...3gN....o.?...
	defb 0c0h,0f0h,0f8h,0bch,00eh,066h,0f7h,0f7h,0f7h,0e7h,0ceh,09eh,03ch,078h,0f0h,0c0h	; b91a  .....f......<x..
	defb 003h,007h,004h,00dh,009h,00bh,00bh,00bh,00bh,00bh,00bh,009h,00dh,007h,007h,003h	; b92a  ................
	defb 0c0h,0e0h,0f0h,0f0h,0f8h,098h,0d8h,0d8h,0d8h,0d8h,098h,0b8h,0f0h,0f0h,0e0h,0c0h	; b93a  ................
	defb 000h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,003h,000h	; b94a  ................
	defb 000h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,000h	; b95a  ................
	defb 000h,000h,001h,007h,00ch,019h,013h,037h,037h,037h,013h,01bh,00fh,007h,001h,000h	; b96a  .......777......
	defb 000h,000h,0c0h,0f0h,0f8h,0bch,00ch,06eh,0eeh,0ceh,09ch,03ch,078h,0f0h,0c0h,000h	; b97a  .......n...<x...
	defb 000h,000h,000h,003h,002h,006h,004h,005h,005h,005h,005h,007h,003h,003h,000h,000h	; b98a  ................
	defb 000h,000h,080h,0c0h,060h,0e0h,0b0h,0b0h,0b0h,0b0h,030h,060h,0e0h,0c0h,080h,000h	; b99a  ....`.....0`....
	defb 000h,000h,000h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,000h,000h	; b9aa  ................
	defb 000h,000h,000h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,000h,000h	; b9ba  ................
	defb 000h,000h,000h,000h,003h,006h,00ch,009h,00bh,00fh,007h,003h,000h,000h,000h,000h	; b9ca  ................
	defb 000h,000h,000h,000h,0c0h,0e0h,0f0h,0b0h,030h,070h,0e0h,0c0h,000h,000h,000h,000h	; b9da  ........0p......
	defb 000h,000h,000h,000h,001h,003h,002h,002h,002h,002h,003h,001h,000h,000h,000h,000h	; b9ea  ................
	defb 000h,000h,000h,000h,080h,080h,0c0h,0c0h,0c0h,0c0h,080h,080h,000h,000h,000h,000h	; b9fa  ................
	defb 000h,000h,000h,000h,000h,001h,001h,001h,001h,001h,001h,000h,000h,000h,000h,000h	; ba0a  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ba1a  ................
	defb 000h,000h,000h,000h,003h,007h,00fh,00fh,00fh,00fh,007h,003h,000h,000h,000h,000h	; ba2a  ................
	defb 000h,000h,000h,000h,0c0h,0e0h,0f0h,0f0h,0f0h,0f0h,0e0h,0c0h,000h,000h,000h,000h	; ba3a  ................
	defb 000h,000h,003h,00fh,01fh,01ch,038h,038h,038h,038h,01ch,01fh,00fh,003h,000h,000h	; ba4a  ......8888......
	defb 000h,000h,0c0h,0f0h,0f8h,038h,01ch,01ch,01ch,01ch,038h,0f8h,0f0h,0c0h,000h,000h	; ba5a  .....8....8.....
	defb 007h,01fh,03fh,07ch,070h,0f0h,0e0h,0e0h,0e0h,0e0h,0f0h,070h,078h,03fh,01fh,007h	; ba6a  ..?|p......px?..
	defb 0e0h,0f8h,0fch,03eh,00eh,00fh,007h,007h,007h,007h,00fh,00eh,01eh,0fch,0f8h,0e0h	; ba7a  ...>............

; ----------------------------------------------------------------------
; DATOS sprites_comunes_2: Sprites 0xEC a 0xFF: EXIT, la nave de la tienda y
;   dos puntos
;   0xba8a..0xbb2a  (160 bytes)
DATA_sprites_comunes_2:
	defb 000h,000h,000h,000h,000h,001h,007h,007h,007h,007h,001h,000h,000h,000h,000h,000h	; ba8a  ................
	defb 000h,000h,000h,000h,000h,080h,0c0h,0e0h,0e0h,0c0h,080h,000h,000h,000h,000h,000h	; ba9a  ................
	defb 000h,000h,000h,000h,000h,000h,001h,003h,003h,001h,000h,000h,000h,000h,000h,000h	; baaa  ................
	defb 000h,000h,000h,000h,000h,000h,080h,0c0h,0c0h,080h,000h,000h,000h,000h,000h,000h	; baba  ................
	defb 03fh,07fh,0e0h,0c0h,0c0h,0cfh,0c8h,0c8h,0cfh,0c8h,0c8h,0cfh,0c0h,0e0h,07fh,03fh	; baca  ?..............?
	defb 0ffh,0ffh,000h,000h,000h,0a2h,022h,014h,088h,014h,022h,0a2h,000h,000h,0ffh,0ffh	; bada  ......"...".....
	defb 0ffh,0ffh,000h,000h,000h,039h,010h,010h,010h,010h,010h,038h,000h,000h,0ffh,0ffh	; baea  .....9.....8....
	defb 0fch,0feh,007h,003h,003h,0f3h,043h,043h,043h,043h,043h,043h,003h,007h,0feh,0fch	; bafa  ......CCCCCC....
	defb 000h,001h,003h,003h,003h,001h,001h,003h,007h,03fh,0f9h,0c1h,000h,000h,000h,000h	; bb0a  .........?......
	defb 000h,000h,000h,000h,082h,0e2h,0feh,0feh,0bfh,0bfh,0dfh,0f9h,0f0h,0c0h,000h,000h	; bb1a  ................

; ----------------------------------------------------------------------
; DATOS portada_pantalla: La portada, 24 filas de 32 letras
;   0xbb2a..0xbe2a  (768 bytes)
DATA_portada_pantalla:
	defb 000h,01ch,015h,010h,000h,000h,000h,000h,000h,000h,000h,000h,014h,00fh,010h,000h	; bb2a  ................
	defb 000h,000h,000h,000h,000h,000h,000h,01dh,015h,010h,000h,000h,000h,000h,000h,000h	; bb3a  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bb4a  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bb5a  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bb6a  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bb7a  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,040h,041h,000h,000h,000h,000h,000h,000h	; bb8a  ........@A......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bb9a  ................
	defb 000h,000h,000h,000h,000h,000h,000h,042h,043h,044h,045h,046h,047h,048h,049h,04ah	; bbaa  .......BCDEFGHIJ
	defb 04bh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bbba  K...............
	defb 000h,000h,000h,000h,000h,000h,04ch,04dh,04eh,04fh,050h,03eh,051h,03fh,052h,053h	; bbca  ......LMNOP>Q?RS
	defb 054h,055h,056h,057h,058h,059h,05ah,05bh,05ch,05dh,000h,000h,000h,000h,000h,000h	; bbda  TUVWXYZ[\]......
	defb 000h,000h,000h,000h,000h,000h,05eh,05fh,060h,061h,062h,084h,063h,064h,065h,066h	; bbea  ......^_`ab.cdef
	defb 067h,068h,069h,06ah,06bh,06ch,06dh,06eh,06fh,070h,000h,000h,000h,000h,000h,000h	; bbfa  ghijklmnop......
	defb 000h,000h,000h,000h,000h,000h,071h,072h,073h,074h,075h,076h,077h,078h,079h,07ah	; bc0a  ......qrstuvwxyz
	defb 07bh,07ch,07dh,07eh,07fh,080h,081h,082h,083h,000h,000h,000h,000h,000h,000h,000h	; bc1a  {|}~............
	defb 000h,000h,000h,000h,000h,000h,085h,086h,087h,088h,089h,08ah,08bh,08ch,08dh,08eh	; bc2a  ................
	defb 08fh,090h,091h,092h,093h,094h,095h,096h,000h,000h,000h,000h,000h,000h,000h,000h	; bc3a  ................
	defb 000h,000h,000h,000h,000h,000h,097h,098h,099h,09ah,09bh,09ch,09dh,000h,09eh,09fh	; bc4a  ................
	defb 0a0h,0a1h,0a2h,0a3h,0a4h,0a5h,0a6h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bc5a  ................
	defb 000h,000h,000h,000h,000h,000h,000h,0a7h,0a8h,0a9h,0aah,0abh,0ach,0adh,0aeh,0afh	; bc6a  ................
	defb 0b0h,0b1h,0b2h,0b3h,0b4h,0b5h,0b6h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bc7a  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0b7h,0b8h,0b9h,0bah,0bbh,0bch,0bdh,0beh	; bc8a  ................
	defb 0bfh,0c0h,0c1h,0c2h,0c3h,0c4h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bc9a  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,0c5h,0c6h,0c7h,0c8h,0c9h,0cah,0cbh	; bcaa  ................
	defb 0cch,0cdh,0efh,0ceh,0cfh,0d0h,0d1h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bcba  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0d2h,0d3h,0d4h,0d5h,0d6h,0d7h,0d8h,0d9h	; bcca  ................
	defb 0dah,0dbh,0dch,0ddh,0deh,0dfh,0e0h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bcda  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0e1h,0e2h,0e3h,0e4h,0e5h,0e6h,0e7h,0e8h	; bcea  ................
	defb 0e9h,0eah,0ebh,0ech,0edh,0eeh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bcfa  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bd0a  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bd1a  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,01ch,000h,010h,00ch	; bd2a  ................
	defb 001h,019h,005h,012h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bd3a  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bd4a  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bd5a  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,01dh,000h,010h,00ch	; bd6a  ................
	defb 001h,019h,005h,012h,013h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bd7a  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bd8a  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bd9a  ................
	defb 000h,000h,000h,000h,010h,015h,013h,008h,000h,013h,010h,001h,003h,005h,000h,00bh	; bdaa  ................
	defb 005h,019h,000h,014h,00fh,000h,013h,014h,001h,012h,014h,000h,000h,000h,000h,000h	; bdba  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bdca  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bdda  ................
	defb 000h,02ch,000h,036h,037h,038h,039h,000h,01ch,024h,023h,021h,035h,010h,012h,005h	; bdea  .,.6789..$#!5...
	defb 013h,005h,00eh,014h,005h,004h,000h,002h,019h,000h,0f0h,0f1h,0f2h,0f3h,000h,000h	; bdfa  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; be0a  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; be1a  ................

; ----------------------------------------------------------------------
; DATOS resto_b03: Sin lector: codigo de otro programa (llama a 0x4AD7 y
;   0x490F como rutinas, que aqui no lo son); el mismo relleno esta en el
;   final del banco 0x0F
;   0xbe2a..0xbf15  (235 bytes)
DATA_resto_b03:
	defb 049h,0feh,05bh,0d0h,0feh,041h,0d8h,0d6h,040h,0ebh,032h,02ch,041h,0d4h,02ah,04ah	; be2a  I.[..A..@.2,A.*J
	defb 078h,0feh,00bh,0dah,013h,049h,006h,00bh,0c5h,0ebh,0d5h,011h,02dh,041h,004h,005h	; be3a  x....I......-A..
	defb 0cah,06fh,049h,0cdh,0d7h,04ah,012h,013h,0c3h,01ah,049h,0feh,054h,0c2h,03fh,049h	; be4a  .oI..J....I.T.?I
	defb 0cdh,0d7h,04ah,0feh,054h,037h,0c0h,0cdh,0d7h,04ah,0feh,059h,037h,0c0h,09fh,0ebh	; be5a  ..J.T7...J.Y7...
	defb 0b7h,0c3h,005h,049h,0feh,04ch,0c2h,059h,049h,0cdh,0d7h,04ah,0feh,053h,037h,0c0h	; be6a  ...I.L.YI..J.S7.
	defb 0cdh,0d7h,04ah,0feh,054h,037h,0c0h,03eh,0feh,0ebh,0b7h,0c3h,005h,049h,0feh,052h	; be7a  ..J.T7.>.....I.R
	defb 037h,0c0h,0cdh,0d7h,04ah,0feh,044h,037h,0c0h,0feh,052h,037h,0c0h,03eh,0feh,0ebh	; be8a  7...J.D7..R7.>..
	defb 0b7h,0c3h,005h,049h,0e1h,0c1h,03eh,00ah,090h,0dah,080h,049h,0ebh,036h,020h,023h	; be9a  ...I..>....I.6 #
	defb 03dh,0f2h,078h,049h,0ebh,079h,006h,000h,0d6h,02eh,032h,084h,040h,0cch,02ah,04ah	; beaa  =.xI.y....2.@.*J
	defb 0ebh,0d5h,011h,035h,041h,078h,0feh,004h,0dah,098h,049h,006h,003h,004h,005h,0cah	; beba  ...5Ax....I.....
	defb 000h,006h,006h,006h,006h,001h,006h,006h,006h,006h,006h,006h,006h,001h,006h,006h	; beca  ................
	defb 006h,007h,000h,001h,006h,006h,006h,006h,006h,006h,001h,001h,006h,006h,006h,006h	; beda  ................
	defb 006h,001h,006h,007h,04eh,0c2h,0c9h,049h,032h,090h,040h,0c3h,0b7h,049h,0feh,04fh	; beea  ....N..I2.@..I.O
	defb 0c2h,0d4h,049h,032h,08fh,040h,0c3h,0b7h,049h,0feh,052h,0c2h,0dfh,049h,032h,08bh	; befa  ..I2.@..I.R..I2.
	defb 040h,0c3h,0b7h,049h,0feh,043h,0c2h,0edh,000h,000h,000h	; bf0a  @..I.C.....

; ----------------------------------------------------------------------
; DATOS resto_b03_2: Sin lector: el final de las patas, y 0x60C8 a 0x6104 y
;   los primeros dibujos de disparo de una version anterior, con las variables
;   dos y tres bytes mas abajo
;   0xbf15..0xc000  (235 bytes)
DATA_resto_b03_2:
	defb 000h,000h,000h,000h,0f8h,0f0h,0c0h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bf15  ................
	defb 000h,000h,000h,000h,07fh,03fh,00fh,003h,003h,007h,00fh,000h,000h,000h,000h,000h	; bf25  .....?..........
	defb 000h,000h,000h,000h,0f8h,0f0h,0c0h,080h,080h,0c0h,0c0h,000h,000h,000h,000h,000h	; bf35  ................
	defb 000h,000h,000h,000h,07fh,03fh,00fh,05ch,078h,03ch,01ch,000h,000h,000h,000h,000h	; bf45  .....?.\x<......
	defb 000h,000h,000h,000h,0f8h,0f0h,0c0h,0e0h,078h,078h,0f0h,000h,000h,000h,000h,000h	; bf55  ........xx......
	defb 000h,000h,000h,000h,03ah,03eh,0f0h,0b7h,0c8h,0cdh,096h,04ch,0afh,032h,03eh,0f0h	; bf65  ....:>.....L.2>.
	defb 0c9h,03ah,03ch,0f0h,06fh,026h,000h,011h,0a6h,05fh,019h,05eh,023h,056h,0ebh,011h	; bf75  .:<.o&..._.^#V..
	defb 060h,038h,001h,020h,000h,0cdh,05ch,000h,0c9h,03ah,03dh,0f0h,06fh,026h,000h,011h	; bf85  `8. ..\..:=.o&..
	defb 0a6h,05fh,019h,05eh,023h,056h,0ebh,011h,080h,038h,001h,020h,000h,0cdh,05ch,000h	; bf95  ._.^#V...8. ..\.
	defb 0c9h,0b4h,05fh,0d4h,05fh,0f4h,05fh,014h,060h,034h,060h,054h,060h,074h,060h,000h	; bfa5  .._._._.`4`T`t`.
	defb 000h,000h,000h,003h,007h,003h,000h,000h,003h,007h,003h,000h,000h,000h,000h,000h	; bfb5  ................
	defb 000h,000h,000h,0c0h,060h,0c0h,000h,000h,0c0h,060h,0c0h,000h,000h,000h,000h,000h	; bfc5  ....`....`......
	defb 000h,000h,000h,000h,03ch,03ch,03ch,03ch,03ch,03ch,000h,000h,000h,000h,000h,000h	; bfd5  ....<<<<<<......
	defb 000h,000h,000h,000h,03ch,03ch,03ch,03ch,03ch,03ch,000h,000h,000h,000h,000h,000h	; bfe5  ....<<<<<<......
	defb 001h,000h,001h,000h,001h,000h,001h,000h,001h,000h,001h	; bff5  ...........
