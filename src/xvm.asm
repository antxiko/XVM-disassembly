; ==========================================================================
; XVM - ROM de 32 KB
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x04000


; ----------------------------------------------------------------------
; DATOS cabecera: Cabecera del cartucho: AB, INIT 0x400C
;   0x4000..0x400c  (12 bytes)
DATA_cabecera:
	defb 041h,042h,00ch,040h,000h,000h,000h,000h,000h,000h,000h,000h	; 4000  AB.@........

; ======================================================================
; CODIGO 0x400c..0x4086  (122 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== ARRANQUE Y ESCRITURA EN PANTALLA =====
; ----------------------------------------------------------------------
arranque:		; INIT: el cartucho en 0x8000-0xBFFF, la pantalla y al juego. En el disco no esta: alli el modulo ya carga en RAM
	ld sp,0f000h		;400c   ; la pila, debajo de las variables del sistema
	call 00138h		;400f   ; BIOS RSLREG - Reads the primary slot register | RSLREG: las ranuras de ahora
	rrca			;4012   ; la de la pagina 1, que es esta
	rrca			;4013
	and 003h		;4014   ; los dos bits de la ranura
	ld c,a			;4016   ; en BC
	ld b,000h		;4017
	ld hl,0fcc1h		;4019   ; EXPTBL: si esta expandida
	add hl,bc			;401c
	ld a,(hl)			;401d
	and 080h		;401e   ; el bit 7
	or c			;4020   ; con la ranura
	ld c,a			;4021
	inc hl			;4022   ; SLTTBL, cuatro bytes despues
	inc hl			;4023
	inc hl			;4024
	inc hl			;4025
	ld a,(hl)			;4026   ; el registro de subranuras
	and 00ch		;4027   ; la subranura de la pagina 1
	or c			;4029   ; el identificador entero
	ld h,080h		;402a   ; la pagina 2
	call 00024h		;402c   ; BIOS ENASLT - Switches to specified slot and page definitively | ENASLT: 32 KB seguidos
	call prepara_vdp		;402f   ; los registros y las letras
	jp juego		;4032   ; y no vuelve
prepara_vdp:		; Los ocho registros del VDP (0x4086), las letras grandes en los tres tercios y la pantalla vacia
	ld hl,04086h		;4035   ; los ocho valores
	ld bc,00800h		;4038   ; B = 8 registros, C = el primero
prepara_vdp_registro:
	push bc			;403b
	ld b,(hl)			;403c   ; el valor
	call 00047h		;403d   ; BIOS WRTVDP - Writes data in the VDP-register | WRTVDP
	pop bc			;4040
	inc hl			;4041   ; el siguiente valor
	inc c			;4042   ; el siguiente registro
	djnz prepara_vdp_registro		;4043
	call 00044h		;4045   ; BIOS ENASCR - Displays the screen | ENASCR
	ld a,0ffh		;4048   ; todo el mando, solo al pulsar
	call empieza_mando		;404a
	ld hl,0baefh		;404d   ; las 48 letras de 8x8
	ld bc,00180h		;4050   ; 48 caracteres
	ld de,00280h		;4053   ; desde el caracter 0x50, primer tercio
	push hl			;4056
	push bc			;4057
	call 0005ch		;4058   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	pop bc			;405b
	pop hl			;405c
	ld de,00a80h		;405d   ; segundo tercio
	push hl			;4060
	push bc			;4061
	call 0005ch		;4062   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	pop bc			;4065
	pop hl			;4066
	ld de,01280h		;4067   ; tercer tercio
	call 0005ch		;406a   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ld hl,02000h		;406d   ; la tabla de colores
	ld a,0f0h		;4070   ; blanco sobre transparente
	ld bc,01800h		;4072   ; los tres tercios
	call 00056h		;4075   ; BIOS FILVRM - Fills VRAM with value | FILVRM
limpia_pantalla:		; Los sprites fuera y la pantalla llena del caracter 0x7B, que es el espacio
	call esconde_sprites		;4078
	ld hl,01800h		;407b   ; la tabla de nombres
	ld a,07bh		;407e   ; el caracter en blanco
	ld bc,00300h		;4080   ; las 24 filas
	jp 00056h		;4083   ; BIOS FILVRM - Fills VRAM with value | FILVRM y vuelve

; ----------------------------------------------------------------------
; DATOS registros_vdp: Los registros 0-7: SCREEN 2 (02), pantalla con
;   interrupcion y sprites de 16x16 (22: apagada), nombres en 0x1800, colores
;   en 0x2000, patrones en 0, atributos en 0x1C00, sprites en 0x3800 y borde
;   transparente
;   0x4086..0x408e  (8 bytes)
DATA_registros_vdp:
	defb 002h,022h,006h,0ffh,003h,038h,007h,000h	; 4086  ."...8..

; ======================================================================
; CODIGO 0x408e..0x431c  (654 bytes)
; ======================================================================


situa:		; Pone la fila y la columna con los dos bytes que van detras del `call`
	ex (sp),hl			;408e   ; HL = lo que sigue al call
	push de			;408f
	ld e,(hl)			;4090   ; la fila
	inc hl			;4091
	ld d,(hl)			;4092   ; la columna
	inc hl			;4093
	ld (0c085h),de		;4094   ; 0xC085: la fila donde se escribe
	pop de			;4098
	ex (sp),hl			;4099   ; vuelve detras de los dos bytes
	ret			;409a
letra:		; Escribe la letra A con el juego de letras del cartucho: ASCII + 0x20, y el espacio es 0x7B
	push af			;409b
	push hl			;409c
	push de			;409d
	add a,020h		;409e   ; las letras estan 0x20 mas arriba
	cp 040h		;40a0   ; era un espacio?
	jr nz,L_40A6		;40a2
	ld a,07bh		;40a4   ; el blanco
L_40A6:
	jr caracter_escribe		;40a6
caracter:		; Escribe el caracter A donde toca y avanza una columna
	push af			;40a8
	push hl			;40a9
	push de			;40aa
caracter_escribe:
	ld hl,(0c085h)		;40ab   ; 0xC085: la fila donde se escribe
	ld h,000h		;40ae   ; la fila
	call por_32		;40b0   ; por 32
	ld de,01800h		;40b3   ; la tabla de nombres
	add hl,de			;40b6
	ld de,(0c086h)		;40b7   ; 0xC086: la columna donde se escribe
	ld d,000h		;40bb   ; la columna
	add hl,de			;40bd
	call 0004dh		;40be   ; BIOS WRTVRM - Writes data in VRAM | WRTVRM
	ld hl,0c086h		;40c1   ; 0xC086: la columna donde se escribe
	inc (hl)			;40c4   ; una columna mas
	pop de			;40c5
	pop hl			;40c6
	pop af			;40c7
	ret			;40c8
cifra_hex:		; Escribe la cifra baja de A, 0-9 o A-F
	and 00fh		;40c9
	cp 00ah		;40cb   ; pasa de nueve?
	jr c,L_40D1		;40cd
	add a,007h		;40cf   ; de la A a la F
L_40D1:
	add a,030h		;40d1   ; en ASCII
	call letra		;40d3
	ret			;40d6
enciende:		; Enciende la pantalla: registro 1 = 0x62
	push af			;40d7
	push bc			;40d8
	di			;40d9
	ld bc,(00006h)		;40da   ; el puerto del VDP, de la BIOS
	inc c			;40de   ; el de las ordenes
	ld a,062h		;40df   ; pantalla, interrupcion y sprites de 16x16
	out (c),a		;40e1
	ld a,081h		;40e3   ; registro 1
	out (c),a		;40e5
	ei			;40e7
	pop bc			;40e8
	pop af			;40e9
	ret			;40ea
apaga:		; Apaga la pantalla: registro 1 = 0x22
	push af			;40eb
	push bc			;40ec
	di			;40ed
	ld bc,(00006h)		;40ee   ; el puerto del VDP
	inc c			;40f2
	ld a,022h		;40f3   ; lo mismo sin el bit de pantalla
	out (c),a		;40f5
	ld a,081h		;40f7   ; registro 1
	out (c),a		;40f9
	ei			;40fb
	pop bc			;40fc
	pop af			;40fd
	ret			;40fe
escribe_crudo:		; Escribe B caracteres desde HL sin traducir; los ceros de la izquierda, en blanco
	push af			;40ff
	push bc			;4100
	push de			;4101
	push hl			;4102
	ld c,000h		;4103   ; todavia no ha salido ninguna cifra
L_4105:
	ld a,(hl)			;4105
	inc hl			;4106
	cp 030h		;4107   ; un cero?
	jr z,L_410D		;4109
	ld c,001h		;410b   ; ya hay una cifra
L_410D:
	cp 030h		;410d
	jr nz,L_4117		;410f
	inc c			;4111   ; C es cero?
	dec c			;4112
	jr nz,L_4117		;4113
	ld a,020h		;4115   ; cero a la izquierda: en blanco
L_4117:
	call caracter		;4117   ; tal cual, sin sumar 0x20
	djnz L_4105		;411a
	jp recupera		;411c   ; recupera los registros y vuelve
escribe_numero:		; Como 0x40FF, con las letras del cartucho: los numeros de la partida
	push af			;411f
	push bc			;4120
	push de			;4121
	push hl			;4122
	ld c,000h		;4123   ; todavia no ha salido ninguna cifra
L_4125:
	ld a,(hl)			;4125
	inc hl			;4126
	cp 030h		;4127   ; un cero?
	jr z,L_412D		;4129
	ld c,001h		;412b   ; ya hay una cifra
L_412D:
	cp 030h		;412d
	jr nz,L_4137		;412f
	inc c			;4131   ; C es cero?
	dec c			;4132
	jr nz,L_4137		;4133
	ld a,020h		;4135   ; cero a la izquierda: en blanco
L_4137:
	call letra		;4137
	djnz L_4125		;413a
	jp recupera		;413c   ; recupera los registros y vuelve
escribe_grande:		; B letras desde HL en letra grande, desde el caracter A
	push af			;413f
	push bc			;4140
	push de			;4141
	push hl			;4142
	ld d,000h		;4143   ; todavia no ha salido ninguna cifra
	ld e,a			;4145   ; E = el caracter libre
L_4146:
	push bc			;4146
	ld a,(hl)			;4147
	inc hl			;4148
	cp 030h		;4149   ; un cero?
	jr z,L_414F		;414b
	ld d,001h		;414d   ; ya hay una cifra
L_414F:
	cp 030h		;414f
	jr nz,L_4159		;4151
	inc d			;4153   ; D es cero?
	dec d			;4154
	jr nz,L_4159		;4155
	ld a,020h		;4157   ; cero a la izquierda: en blanco
L_4159:
	ld b,e			;4159   ; el caracter que se estrena
	call letra_grande		;415a
	inc e			;415d   ; el siguiente
	pop bc			;415e
	djnz L_4146		;415f
	jp recupera		;4161   ; recupera los registros y vuelve
texto_grande:		; El texto que va detras del `call`, en letra grande, desde el caracter A
	ex (sp),hl			;4164
	push af			;4165
	push bc			;4166
texto_grande_desde:
	ld b,a			;4167   ; B = el caracter libre
L_4168:
	ld a,(hl)			;4168
	inc hl			;4169
	or a			;416a   ; el 0 acaba
	jr nz,texto_grande_letra		;416b
	pop bc			;416d
	pop af			;416e
	ex (sp),hl			;416f   ; vuelve detras del texto
	ret			;4170
texto_grande_letra:
	call letra_grande		;4171
	inc b			;4174   ; el siguiente caracter
	jr L_4168		;4175
rotulo_grande:		; Fila, columna, color, primer caracter y texto, todo detras del `call`
	ex (sp),hl			;4177   ; HL = lo que sigue al call
	push af			;4178
	push bc			;4179
	ld e,(hl)			;417a   ; la fila
	inc hl			;417b
	ld d,(hl)			;417c   ; la columna
	inc hl			;417d
	ld (0c085h),de		;417e   ; 0xC085: la fila donde se escribe
	ld a,(hl)			;4182   ; el color
	inc hl			;4183
	ld (0c084h),a		;4184   ; 0xC084: el color de la letra grande
	ld a,(hl)			;4187   ; el primer caracter
	inc hl			;4188
	jr texto_grande_desde		;4189
letra_grande:		; La letra A copiada en el caracter B con su color, y escrita: asi cada rotulo tiene el suyo
	push af			;418b
	push bc			;418c
	push de			;418d
	push hl			;418e
	cp 020h		;418f   ; un espacio?
	jr nz,L_4195		;4191
	ld a,05bh		;4193   ; el hueco del juego de letras
L_4195:
	sub 030h		;4195   ; la primera es el "0"
	ld h,000h		;4197
	ld l,a			;4199
	call por_8		;419a   ; por 8
	ld de,0baefh		;419d   ; el juego de letras
	add hl,de			;41a0
	ld a,b			;41a1   ; en el caracter B
	call copia_letra		;41a2
	call caracter		;41a5   ; y se escribe
	jp recupera		;41a8   ; recupera los registros y vuelve
copia_letra:		; El dibujo HL en el caracter A de los tres tercios, con el color de 0xC084
	push af			;41ab
	push bc			;41ac
	push de			;41ad
	push hl			;41ae
	push hl			;41af
	ld h,000h		;41b0
	ld l,a			;41b2
	call por_8		;41b3   ; por 8
	ld de,00000h		;41b6   ; la tabla de patrones
	add hl,de			;41b9
	ex de,hl			;41ba
	pop hl			;41bb
	ld b,003h		;41bc   ; tres tercios
copia_letra_tercio:
	push bc			;41be
	push de			;41bf
	push hl			;41c0
	ld bc,00008h		;41c1   ; 8 bytes
	push de			;41c4
	call 0005ch		;41c5   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	pop de			;41c8
	ex de,hl			;41c9
	ld bc,02000h		;41ca   ; la tabla de colores
	add hl,bc			;41cd
	ld a,(0c084h)		;41ce   ; 0xC084: el color de la letra grande
	ld bc,00008h		;41d1   ; 8 bytes
	call 00056h		;41d4   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	pop hl			;41d7
	pop de			;41d8
	ex de,hl			;41d9
	ld bc,00800h		;41da   ; el siguiente tercio
	add hl,bc			;41dd
	ex de,hl			;41de
	pop bc			;41df
	djnz copia_letra_tercio		;41e0
	jp recupera		;41e2   ; recupera los registros y vuelve
texto_crudo:		; Los caracteres que van detras del `call`, hasta el 0, sin traducir
	ex (sp),hl			;41e5
	push af			;41e6
L_41E7:
	ld a,(hl)			;41e7
	inc hl			;41e8
	or a			;41e9   ; el 0 acaba
	jr nz,L_41EF		;41ea
	pop af			;41ec
	ex (sp),hl			;41ed   ; vuelve detras del texto
	ret			;41ee
L_41EF:
	call caracter		;41ef
	jr L_41E7		;41f2
texto:		; El texto que va detras del `call`, hasta el 0, con las letras del cartucho
	ex (sp),hl			;41f4
	push af			;41f5
L_41F6:
	ld a,(hl)			;41f6
	inc hl			;41f7
	or a			;41f8   ; el 0 acaba
	jr nz,L_41FE		;41f9
	pop af			;41fb
	ex (sp),hl			;41fc   ; vuelve detras del texto
	ret			;41fd
L_41FE:
	call letra		;41fe
	jr L_41F6		;4201
texto_a_maquina:		; El texto que va detras del `call`, letra a letra y con ruido; 0x0D baja de linea
	ex (sp),hl			;4203
	push af			;4204
L_4205:
	ld a,(hl)			;4205
	inc hl			;4206
	or a			;4207   ; el 0 acaba
	jr nz,texto_a_maquina_letra		;4208
	pop af			;420a
	ex (sp),hl			;420b   ; vuelve detras del texto
	ret			;420c
texto_a_maquina_letra:
	cp 00dh		;420d   ; fin de linea?
	jr nz,L_4216		;420f
	call linea_nueva		;4211
	jr L_4205		;4214
L_4216:
	call teclea		;4216
	jr L_4205		;4219
teclea:		; Una letra del mensaje: la escribe, suena y espera; al llegar a la columna 19 baja de linea
	push af			;421b
	push bc			;421c
	push de			;421d
	push hl			;421e
	add a,020h		;421f   ; las letras del cartucho
	cp 040h		;4221   ; el espacio no suena
	jr z,teclea_avanza		;4223
	ld hl,(0c085h)		;4225   ; 0xC085: la fila donde se escribe
	ld h,000h		;4228   ; la fila
	call por_32		;422a   ; por 32
	ld de,01800h		;422d   ; la tabla de nombres
	add hl,de			;4230
	ld de,(0c086h)		;4231   ; 0xC086: la columna donde se escribe
	ld d,000h		;4235
	add hl,de			;4237
	call 0004dh		;4238   ; BIOS WRTVRM - Writes data in VRAM | WRTVRM
	ld a,004h		;423b   ; el ruido de tecla
	call suena		;423d
	call espera		;4240   ; la espera entre letras
teclea_avanza:
	ld a,(0c086h)		;4243   ; 0xC086: la columna donde se escribe
	inc a			;4246
	cp 013h		;4247   ; la ultima columna de la ventana
	jr nz,L_4250		;4249
	call linea_nueva		;424b
	jr L_4253		;424e
L_4250:
	ld (0c086h),a		;4250   ; 0xC086: la columna donde se escribe
L_4253:
	jr recupera		;4253
linea_nueva:		; Baja una linea; en la ultima, sube el texto de la ventana
	push af			;4255
	ld a,(0c085h)		;4256   ; 0xC085: la fila donde se escribe
	cp 00eh		;4259   ; la ultima fila de la ventana
	jr nz,L_4262		;425b
	call sube_ventana		;425d
	jr L_4263		;4260
L_4262:
	inc a			;4262
L_4263:
	ld (0c085h),a		;4263   ; 0xC085: la fila donde se escribe
	ld a,003h		;4266   ; la primera columna
	ld (0c086h),a		;4268   ; 0xC086: la columna donde se escribe
	pop af			;426b
	ret			;426c
sube_ventana:		; Copia cinco lineas de la ventana una mas arriba y borra la ultima
	push af			;426d
	push bc			;426e
	push de			;426f
	push hl			;4270
	ld hl,01943h		;4271   ; fila 10, columna 3
	ld de,01923h		;4274   ; fila 9, columna 3
	ld b,005h		;4277   ; cinco lineas
L_4279:
	push bc			;4279
	ld bc,00010h		;427a   ; 16 caracteres
	call copia_vram		;427d
	ld bc,00020h		;4280   ; 32 por fila
	add hl,bc			;4283
	ex de,hl			;4284   ; la otra fila, igual
	add hl,bc			;4285
	ex de,hl			;4286
	pop bc			;4287
	djnz L_4279		;4288
	ld hl,019c3h		;428a   ; la fila 14
	ld a,07bh		;428d   ; en blanco
	ld bc,00010h		;428f
	call 00056h		;4292   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	jr recupera		;4295
texto_crudo_en:		; Fila, columna y caracteres sin traducir, detras del `call`
	ex (sp),hl			;4297
	push af			;4298
	ld a,(hl)			;4299
	inc hl			;429a
	ld (0c085h),a		;429b   ; 0xC085: la fila donde se escribe
	ld a,(hl)			;429e
	inc hl			;429f
	ld (0c086h),a		;42a0   ; 0xC086: la columna donde se escribe
	jp L_41E7		;42a3   ; sigue como 0x41E5
copia_vram:		; Copia BC bytes de HL a DE dentro de la VRAM, de uno en uno
	push af			;42a6
	push bc			;42a7
	push de			;42a8
	push hl			;42a9
L_42AA:
	call 0004ah		;42aa   ; BIOS RDVRM - Reads the content of VRAM | RDVRM
	ex de,hl			;42ad
	call 0004dh		;42ae   ; BIOS WRTVRM - Writes data in VRAM | WRTVRM
	ex de,hl			;42b1
	inc hl			;42b2
	inc de			;42b3
	dec bc			;42b4   ; uno menos
	ld a,c			;42b5
	or b			;42b6
	jr nz,L_42AA		;42b7
recupera:		; El final comun: HL, DE, BC y AF, y vuelve
	pop hl			;42b9
	pop de			;42ba
	pop bc			;42bb
	pop af			;42bc
	ret			;42bd
a_vram:		; Saca A por el puerto de datos del VDP; la direccion ya va puesta con SETWRT
	push bc			;42be
	ld bc,(00007h)		;42bf   ; el puerto de datos, de la BIOS
	out (c),a		;42c3
	pop bc			;42c5
	ret			;42c6
a_vram_ei:		; Como 0x42BE y vuelve a abrir las interrupciones
	call a_vram		;42c7
	ei			;42ca
	ret			;42cb
de_vram:		; Lee un byte de la VRAM; la direccion ya va puesta con SETRD
	push bc			;42cc
	ld bc,(00006h)		;42cd   ; el puerto de datos, de la BIOS
	in a,(c)		;42d1
	pop bc			;42d3
	ret			;42d4

; ----------------------------------------------------------------------
; ===== LA VENTANA DE TEXTO Y EL MENU =====
; ----------------------------------------------------------------------
abre_ventana:		; Guarda lo que hay debajo (18 x 8 caracteres y las Y de los sprites) y dibuja el marco
	push af			;42d5
	push bc			;42d6
	push hl			;42d7
	ld hl,01902h		;42d8   ; fila 8, columna 2
	call 00050h		;42db   ; BIOS SETRD - Enables VDP to read | SETRD
	di			;42de
	ld hl,0c0c6h		;42df   ; 0xC0C6: copia de la ventana de texto (18 x 8)
	ld b,008h		;42e2   ; ocho filas
L_42E4:
	push bc			;42e4
	ld b,012h		;42e5   ; 18 columnas
L_42E7:
	call de_vram		;42e7
	ld (hl),a			;42ea
	inc hl			;42eb
	djnz L_42E7		;42ec
	ld b,00eh		;42ee   ; las 14 que quedan hasta la fila siguiente
L_42F0:
	call de_vram		;42f0
	djnz L_42F0		;42f3
	pop bc			;42f5
	djnz L_42E4		;42f6
	ei			;42f8
	ld hl,01c00h		;42f9   ; la tabla de sprites
	call 00050h		;42fc   ; BIOS SETRD - Enables VDP to read | SETRD
	di			;42ff
	ld hl,0c156h		;4300   ; 0xC156: copia de las Y de los 32 sprites
	ld b,020h		;4303   ; los 32 sprites
L_4305:
	call de_vram		;4305   ; su fila
	ld (hl),a			;4308
	inc hl			;4309
	call de_vram		;430a   ; lo demas se salta
	call de_vram		;430d
	call de_vram		;4310
	djnz L_4305		;4313
	ei			;4315
	call esconde_sprites		;4316   ; y los sprites, fuera
	call texto_crudo_en		;4319

; ----------------------------------------------------------------------
; DATOS caracteres_431c: caracteres en fila 8, columna 2
;   0x431c..0x4320  (4 bytes)
DATA_caracteres_431c:
	defb 008h,002h,05ah,000h	; 431c

; ======================================================================
; CODIGO 0x4320..0x432c  (12 bytes)
; ======================================================================


	ld b,010h		;4320   ; 16 de ancho
L_4322:
	ld a,05eh		;4322   ; el borde de arriba
	call caracter		;4324
	djnz L_4322		;4327
	call texto_crudo		;4329

; ----------------------------------------------------------------------
; DATOS caracteres_432c: caracteres tal cual, hasta el 0
;   0x432c..0x432e  (2 bytes)
DATA_caracteres_432c:
	defb 05bh,000h	; 432c

; ======================================================================
; CODIGO 0x432e..0x433a  (12 bytes)
; ======================================================================


	ld hl,00209h		;432e   ; fila 9, columna 2
	ld b,006h		;4331   ; seis lineas
L_4333:
	push bc			;4333
	ld (0c085h),hl		;4334   ; 0xC085: la fila donde se escribe
	call texto_crudo		;4337

; ----------------------------------------------------------------------
; DATOS caracteres_433a: caracteres tal cual, hasta el 0
;   0x433a..0x433c  (2 bytes)
DATA_caracteres_433a:
	defb 05fh,000h	; 433a

; ======================================================================
; CODIGO 0x433c..0x4348  (12 bytes)
; ======================================================================


	ld b,010h		;433c   ; 16 de ancho
L_433E:
	ld a,07bh		;433e   ; el hueco
	call caracter		;4340
	djnz L_433E		;4343
	call texto_crudo		;4345

; ----------------------------------------------------------------------
; DATOS caracteres_4348: caracteres tal cual, hasta el 0
;   0x4348..0x434a  (2 bytes)
DATA_caracteres_4348:
	defb 05fh,000h	; 4348

; ======================================================================
; CODIGO 0x434a..0x4351  (7 bytes)
; ======================================================================


	inc l			;434a   ; la linea siguiente
	pop bc			;434b
	djnz $-25		;434c
	call texto_crudo_en		;434e

; ----------------------------------------------------------------------
; DATOS caracteres_4351: caracteres en fila 15, columna 2
;   0x4351..0x4355  (4 bytes)
DATA_caracteres_4351:
	defb 00fh,002h,05ch,000h	; 4351

; ======================================================================
; CODIGO 0x4355..0x4361  (12 bytes)
; ======================================================================


	ld b,010h		;4355   ; 16 de ancho
L_4357:
	ld a,05eh		;4357   ; el borde de abajo
	call caracter		;4359
	djnz L_4357		;435c
	call texto_crudo		;435e

; ----------------------------------------------------------------------
; DATOS caracteres_4361: caracteres tal cual, hasta el 0
;   0x4361..0x4363  (2 bytes)
DATA_caracteres_4361:
	defb 05dh,000h	; 4361

; ======================================================================
; CODIGO 0x4363..0x436d  (10 bytes)
; ======================================================================


	pop hl			;4363
	pop bc			;4364
	pop af			;4365
	ret			;4366
cierra_ventana:		; Devuelve lo que habia debajo y las filas de los sprites
	push bc			;4367
	push de			;4368
	push hl			;4369
	call situa		;436a   ; fila 8, columna 2

; ----------------------------------------------------------------------
; DATOS pos_436d: posicion: fila 8, columna 2
;   0x436d..0x436f  (2 bytes)
DATA_pos_436d:
	defb 008h,002h	; 436d

; ======================================================================
; CODIGO 0x436f..0x44f6  (391 bytes)
; ======================================================================


	ld de,(0c085h)		;436f   ; 0xC085: la fila donde se escribe
	ld hl,0c0c6h		;4373   ; 0xC0C6: copia de la ventana de texto (18 x 8)
	ld b,008h		;4376   ; ocho filas
L_4378:
	push bc			;4378
	ld b,012h		;4379   ; 18 columnas
	call escribe_crudo		;437b
	ld bc,00012h		;437e   ; la fila siguiente de la copia
	add hl,bc			;4381
	inc e			;4382
	ld (0c085h),de		;4383   ; 0xC085: la fila donde se escribe
	pop bc			;4387
	djnz L_4378		;4388
	ld hl,01c00h		;438a   ; la tabla de sprites
	ld de,0c156h		;438d   ; 0xC156: copia de las Y de los 32 sprites
	ld b,020h		;4390   ; los 32
L_4392:
	push bc			;4392
	call 00053h		;4393   ; BIOS SETWRT - Enables VDP to write | SETWRT
	di			;4396
	ld a,(de)			;4397
	inc de			;4398
	call a_vram		;4399   ; su fila, como estaba
	ei			;439c
	ld bc,00004h		;439d   ; el sprite siguiente
	add hl,bc			;43a0
	pop bc			;43a1
	djnz L_4392		;43a2
	ei			;43a4
	pop hl			;43a5
	pop de			;43a6
	pop bc			;43a7
	ret			;43a8
menu:		; Un menu con las opciones detras del `call`: D la elegida y acarreo si nadie toca nada en 16.384 vueltas
	ex (sp),hl			;43a9
	push bc			;43aa
	push de			;43ab
	ld e,000h		;43ac   ; cuantas opciones hay, menos una
	ld bc,(0c085h)		;43ae   ; 0xC085: la fila donde se escribe
	push bc			;43b2
L_43B3:
	ld a,(hl)			;43b3
	inc hl			;43b4
	cp 0feh		;43b5   ; 0xFE: la opcion siguiente
	jr nz,L_43C2		;43b7
	inc c			;43b9   ; dos filas mas abajo
	inc c			;43ba
	ld (0c085h),bc		;43bb   ; 0xC085: la fila donde se escribe
	inc e			;43bf
	jr L_43B3		;43c0
L_43C2:
	cp 0ffh		;43c2   ; 0xFF: no hay mas
	jr z,L_43CB		;43c4
	call caracter		;43c6   ; el texto, sin traducir
	jr L_43B3		;43c9
L_43CB:
	ld d,000h		;43cb   ; la primera
	ld bc,04000h		;43cd   ; la espera
	ld (0c081h),bc		;43d0   ; 0xC081: la espera del menu
	pop bc			;43d4
	dec b			;43d5   ; dos columnas a la izquierda del texto
	dec b			;43d6
	ld (0c085h),bc		;43d7   ; 0xC085: la fila donde se escribe
	ld a,021h		;43db   ; la flecha
	call caracter		;43dd
menu_espera:
	push hl			;43e0
	ld hl,(0c081h)		;43e1   ; 0xC081: la espera del menu
	dec hl			;43e4   ; una vuelta menos
	ld (0c081h),hl		;43e5   ; 0xC081: la espera del menu
	ld a,l			;43e8
	or h			;43e9
	jr nz,menu_mira		;43ea
	pop hl			;43ec   ; se acabo la espera
	pop de			;43ed
	pop bc			;43ee
	ex (sp),hl			;43ef
	scf			;43f0   ; acarreo: nadie toco nada
	ret			;43f1
menu_mira:
	pop hl			;43f2
	call lee_mando_1		;43f3   ; el mando y el teclado
	or a			;43f6
	jr z,menu_espera		;43f7
	bit 1,a		;43f9   ; arriba?
	jr nz,menu_sube		;43fb
	bit 3,a		;43fd   ; abajo?
	jr nz,menu_baja		;43ff
	bit 4,a		;4401   ; disparo?
	jr z,L_440B		;4403
	ld a,d			;4405   ; la elegida
	pop de			;4406
	pop bc			;4407
	ex (sp),hl			;4408
	or a			;4409   ; sin acarreo
	ret			;440a
L_440B:
	jr menu_espera		;440b
menu_sube:
	ld a,d			;440d
	cp 001h		;440e   ; ya es la primera?
	jr c,L_4426		;4410
	ld (0c085h),bc		;4412   ; 0xC085: la fila donde se escribe
	xor a			;4416   ; borra la flecha
	call caracter		;4417
	dec d			;441a
	dec c			;441b   ; dos filas arriba
	dec c			;441c
	ld (0c085h),bc		;441d   ; 0xC085: la fila donde se escribe
	ld a,021h		;4421   ; y la pinta
	call caracter		;4423
L_4426:
	jr menu_espera		;4426
menu_baja:
	ld a,d			;4428   ; ya es la ultima?
	cp e			;4429
	jr nc,L_4440		;442a
	ld (0c085h),bc		;442c   ; 0xC085: la fila donde se escribe
	xor a			;4430   ; borra la flecha
	call caracter		;4431
	inc d			;4434
	inc c			;4435   ; dos filas abajo
	inc c			;4436
	ld (0c085h),bc		;4437   ; 0xC085: la fila donde se escribe
	ld a,021h		;443b   ; y la pinta
	call caracter		;443d
L_4440:
	jr menu_espera		;4440

; ----------------------------------------------------------------------
; ===== EL MANDO =====
; ----------------------------------------------------------------------
empieza_mando:		; Que bits del mando solo valen al pulsar (A), el clic de las teclas quitado y lo leido a cero
	push af			;4442
	push bc			;4443
	push de			;4444
	push hl			;4445
	ld (0c0c5h),a		;4446   ; 0xC0C5: que bits del mando solo valen al pulsar
	xor a			;4449
	ld (0f3dbh),a		;444a   ; CLIKSW: sin clic
	ld hl,0c0bfh		;444d   ; 0xC0BF: lo ultimo leido de los mandos
	ld b,006h		;4450   ; los tres mandos y sus copias
L_4452:
	ld (hl),a			;4452
	inc hl			;4453
	djnz L_4452		;4454
	jp recupera		;4456
mando_1:		; El mando 1: bits 0-3 izquierda, arriba, derecha y abajo; 4 el boton A y 5 el B
	push bc			;4459
	push de			;445a
	push hl			;445b
	ld a,001h		;445c   ; el mando 1
	call 000d5h		;445e   ; BIOS GTSTCK - Returns the joystick status | GTSTCK
	call rumbo_a_bits		;4461   ; de rumbo a bits
	ld d,a			;4464
	ld a,001h		;4465   ; el boton A del mando 1
	call 000d8h		;4467   ; BIOS GTTRIG - Returns current trigger status | GTTRIG
	inc a			;446a
	jr nz,L_446F		;446b
	set 4,d		;446d   ; dispara
L_446F:
	ld a,003h		;446f   ; el boton B del mando 1
	call 000d8h		;4471   ; BIOS GTTRIG - Returns current trigger status | GTTRIG
	inc a			;4474
	jr nz,L_4479		;4475
	set 5,d		;4477   ; bomba
L_4479:
	ld a,d			;4479
	ld hl,0c0bfh		;447a   ; 0xC0BF: lo ultimo leido de los mandos
	call solo_al_pulsar		;447d
	pop hl			;4480
	pop de			;4481
	pop bc			;4482
	ret			;4483
mando_2:		; Lo mismo con el mando 2
	push bc			;4484
	push de			;4485
	push hl			;4486
	ld a,002h		;4487   ; el mando 2
	call 000d5h		;4489   ; BIOS GTSTCK - Returns the joystick status | GTSTCK
	call rumbo_a_bits		;448c   ; de rumbo a bits
	ld d,a			;448f
	ld a,002h		;4490   ; el boton A del mando 2
	call 000d8h		;4492   ; BIOS GTTRIG - Returns current trigger status | GTTRIG
	inc a			;4495
	jr nz,L_449A		;4496
	set 4,d		;4498   ; dispara
L_449A:
	ld a,004h		;449a   ; el boton B del mando 2
	call 000d8h		;449c   ; BIOS GTTRIG - Returns current trigger status | GTTRIG
	inc a			;449f
	jr nz,L_44A4		;44a0
	set 5,d		;44a2   ; bomba
L_44A4:
	ld a,d			;44a4
	ld hl,0c0c0h		;44a5   ; 0xC0C0: lo ultimo del mando 2
	call solo_al_pulsar		;44a8
	pop hl			;44ab
	pop de			;44ac
	pop bc			;44ad
	ret			;44ae
teclado:		; Los cursores; espacio o X disparan, Z suelta la bomba y ESC es la pausa
	push bc			;44af
	push de			;44b0
	push hl			;44b1
	ld a,000h		;44b2   ; los cursores
	call 000d5h		;44b4   ; BIOS GTSTCK - Returns the joystick status | GTSTCK
	call rumbo_a_bits		;44b7   ; de rumbo a bits
	ld d,a			;44ba
	ld a,008h		;44bb   ; la fila 8
	call 00141h		;44bd   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix | SNSMAT
	bit 0,a		;44c0   ; el espacio
	jr nz,L_44C6		;44c2
	set 4,d		;44c4   ; dispara
L_44C6:
	ld a,005h		;44c6   ; la fila 5
	call 00141h		;44c8   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix | SNSMAT
	bit 5,a		;44cb   ; la X
	jr nz,L_44D1		;44cd
	set 4,d		;44cf   ; dispara
L_44D1:
	bit 7,a		;44d1   ; la Z
	jr nz,L_44D7		;44d3
	set 5,d		;44d5   ; bomba
L_44D7:
	ld a,007h		;44d7   ; la fila 7
	call 00141h		;44d9   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix | SNSMAT
	bit 2,a		;44dc   ; ESC
	jr nz,L_44E2		;44de
	set 6,d		;44e0   ; pausa
L_44E2:
	ld a,d			;44e2
	ld hl,0c0c1h		;44e3   ; 0xC0C1: lo ultimo del teclado
	call solo_al_pulsar		;44e6
	pop hl			;44e9
	pop de			;44ea
	pop bc			;44eb
	ret			;44ec
rumbo_a_bits:		; El rumbo de GTSTCK (0-8) en bits: 0 izquierda, 1 arriba, 2 derecha, 3 abajo
	ld h,000h		;44ed
	ld l,a			;44ef
	ld de,044f6h		;44f0   ; la tabla
	add hl,de			;44f3
	ld a,(hl)			;44f4
	ret			;44f5

; ----------------------------------------------------------------------
; DATOS rumbos: Los nueve rumbos: quieto, arriba, arriba derecha, derecha,
;   abajo derecha, abajo, abajo izquierda, izquierda, arriba izquierda
;   0x44f6..0x44ff  (9 bytes)
DATA_rumbos:
	defb 000h,002h,006h,004h,00ch,008h,009h,001h,003h	; 44f6  .........

; ======================================================================
; CODIGO 0x44ff..0x4848  (841 bytes)
; ======================================================================


solo_al_pulsar:		; De los bits de 0xC0C5 deja solo los que acaban de pulsarse; los demas pasan tal cual. HL, lo leido antes
	ld b,a			;44ff   ; B = lo de ahora
	xor (hl)			;4500   ; lo que ha cambiado
	and b			;4501   ; y ahora esta pulsado
	ld (hl),b			;4502   ; se guarda para la proxima
	ld hl,0c0c5h		;4503   ; 0xC0C5: que bits del mando solo valen al pulsar
	and (hl)			;4506   ; los que solo valen al pulsar
	ld c,a			;4507
	ld a,(hl)			;4508   ; y los otros
	cpl			;4509
	and b			;450a   ; tal cual
	or c			;450b   ; juntos
	ret			;450c

; ----------------------------------------------------------------------
; ===== EL MAPA DE LA FASE =====
; ----------------------------------------------------------------------
lee_fila:		; Una fila del mapa: 22 casillas con ordenes en medio (0-7, 0x10-0x1F y 0x30-0x3F); lo que no se escribe se queda como en la fila anterior
	push af			;450d
	push bc			;450e
	push de			;450f
	push hl			;4510
L_4511:
	ld hl,0c091h		;4511   ; 0xC091: la fila del mapa que se prepara
	xor a			;4514   ; la columna 0
	ld (0c0bdh),a		;4515   ; 0xC0BD: la columna de la fila
lee_fila_orden:
	call byte_del_mapa		;4518
	or a			;451b   ; 0: el final del mapa
	jr z,L_4511		;451c
	cp 001h		;451e   ; 1: repetir
	jp z,orden_repite		;4520
	cp 002h		;4523   ; 2: se acabo la fila
	jr z,lee_fila_fin		;4525
	cp 003h		;4527   ; 3: punto de control
	jp z,orden_control		;4529
	cp 004h		;452c   ; 4: un enemigo del aire
	jr nz,L_4535		;452e
	call orden_enemigo		;4530   ; por arriba, sin ocupar casilla
	jr lee_fila_sigue		;4533
L_4535:
	cp 005h		;4535   ; 5: un premio
	jp z,orden_premio		;4537
	cp 006h		;453a   ; 6: saltar a una columna
	jr nz,L_454D		;453c
	call byte_del_mapa		;453e   ; cual
	ld (0c0bdh),a		;4541   ; 0xC0BD: la columna de la fila
	ld d,000h		;4544
	ld e,a			;4546
	ld hl,0c091h		;4547   ; el principio de la fila
	add hl,de			;454a   ; esa columna
	jr lee_fila_sigue		;454b
L_454D:
	cp 007h		;454d   ; 7: se acabo la fila
	jr z,lee_fila_fin		;454f
	cp 010h		;4551   ; 0x10-0x1F: la mitad de abajo de un objetivo de tierra
	jr c,L_4571		;4553
	cp 020h		;4555
	jr nc,L_4571		;4557
	push hl			;4559
	call crea_tierra		;455a   ; lo crea y define sus dos caracteres
	pop hl			;455d
lee_fila_pareja:
	dec a			;455e   ; el primero de los dos caracteres
	ld (hl),a			;455f
	inc hl			;4560
	inc a			;4561   ; y el segundo
	ld (hl),a			;4562
	inc hl			;4563
	call byte_del_mapa		;4564   ; el segundo byte del mapa sobra
	ld a,(0c0bdh)		;4567   ; 0xC0BD: la columna de la fila
	inc a			;456a   ; dos columnas mas
	inc a			;456b
	ld (0c0bdh),a		;456c   ; 0xC0BD: la columna de la fila
	jr lee_fila_sigue		;456f
L_4571:
	cp 030h		;4571   ; 0x30-0x3F: la mitad de arriba
	jr c,lee_fila_casilla		;4573
	cp 040h		;4575
	jr nc,lee_fila_casilla		;4577
	push hl			;4579
	call tierra_arriba		;457a   ; define los otros dos caracteres
	pop hl			;457d
	jr lee_fila_pareja		;457e
lee_fila_casilla:		; Un caracter del fondo, tal cual
	ld (hl),a			;4580
	inc hl			;4581
	ld a,(0c0bdh)		;4582   ; 0xC0BD: la columna de la fila
	inc a			;4585   ; una columna mas
	ld (0c0bdh),a		;4586   ; 0xC0BD: la columna de la fila
lee_fila_sigue:
	ld a,(0c0bdh)		;4589   ; 0xC0BD: la columna de la fila
	cp 016h		;458c   ; 22 columnas?
	jr c,lee_fila_orden		;458e
lee_fila_fin:
	ld hl,(0c08fh)		;4590   ; 0xC08F: por donde va el mapa de la fase
	ld a,(hl)			;4593   ; lo siguiente
	or a			;4594   ; es el 0 del final?
	jr nz,L_45A1		;4595
	ld a,001h		;4597   ; se acabo el mapa
	ld (0c185h),a		;4599   ; 0xC185: 1: el mapa se ha acabado
	ld a,086h		;459c   ; la musica del final de la fase
	call suena		;459e
L_45A1:
	ld hl,0c091h		;45a1   ; la fila recien hecha
	ld de,0c0a7h		;45a4   ; 0xC0A7: la fila anterior
	ld bc,00016h		;45a7   ; 22 casillas
	ldir		;45aa   ; pasa a ser la anterior
	jp recupera		;45ac
borra_tierra:		; Los 19 objetivos de tierra vacios, cada uno con sus cuatro caracteres: del 4 al 79
	ld hl,0c1f7h		;45af   ; 0xC1F7: los 19 objetivos de tierra, 8 bytes cada uno
	ld d,h			;45b2
	ld e,l			;45b3
	inc de			;45b4
	ld bc,00097h		;45b5   ; 19 fichas de 8 bytes
	ld (hl),000h		;45b8
	ldir		;45ba   ; a cero
	xor a			;45bc
	ld (0c1f6h),a		;45bd   ; 0xC1F6: (se borra y nadie la lee)
	ld hl,0c1fbh		;45c0   ; 0xC1FB: el primer caracter de cada objetivo de tierra
	ld a,004h		;45c3   ; el primer caracter: 4
	ld b,013h		;45c5   ; 19 objetivos
borra_tierra_ficha:
	ld (hl),a			;45c7   ; su primer caracter
	add a,004h		;45c8   ; cuatro cada uno
	ld de,00008h		;45ca   ; la ficha siguiente
	add hl,de			;45cd
	djnz borra_tierra_ficha		;45ce
	ret			;45d0
define_caracter:		; El dibujo HL en el caracter A de los tres tercios, con el color de 0xC1F5
	push af			;45d1
	push bc			;45d2
	push de			;45d3
	push hl			;45d4
	push af			;45d5
	push hl			;45d6
	ld h,000h		;45d7
	ld l,a			;45d9
	call por_8		;45da   ; por 8
	ld de,00000h		;45dd   ; la tabla de patrones
	add hl,de			;45e0
	ex de,hl			;45e1
	pop hl			;45e2
	ld b,003h		;45e3   ; tres tercios
define_caracter_tercio:
	push bc			;45e5
	push de			;45e6
	push hl			;45e7
	ld bc,00008h		;45e8   ; 8 bytes
	call 0005ch		;45eb   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	pop hl			;45ee
	pop de			;45ef
	ld bc,00800h		;45f0   ; el siguiente tercio
	ex de,hl			;45f3
	add hl,bc			;45f4
	ex de,hl			;45f5
	pop bc			;45f6
	djnz define_caracter_tercio		;45f7
	pop af			;45f9
	ld h,000h		;45fa
	ld l,a			;45fc
	call por_8		;45fd   ; por 8
	ld de,02000h		;4600   ; la tabla de colores
	add hl,de			;4603
	ld a,(0c1f5h)		;4604   ; 0xC1F5: el color del objetivo de tierra
	ld bc,00008h		;4607   ; 8 bytes
	push hl			;460a
	call 00056h		;460b   ; BIOS FILVRM - Fills VRAM with value | FILVRM, primer tercio
	pop hl			;460e
	ld bc,00800h		;460f   ; el segundo
	add hl,bc			;4612
	ld a,(0c1f5h)		;4613   ; 0xC1F5: el color del objetivo de tierra
	ld bc,00008h		;4616   ; 8 bytes
	push hl			;4619
	call 00056h		;461a   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	pop hl			;461d
	ld bc,00800h		;461e   ; el tercero
	add hl,bc			;4621
	ld a,(0c1f5h)		;4622   ; 0xC1F5: el color del objetivo de tierra
	ld bc,00008h		;4625   ; 8 bytes
	call 00056h		;4628   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	jp recupera		;462b
crea_tierra:		; Un objetivo de tierra nuevo en la primera ficha libre de las 19: tipo, fila, columna y su primera cuenta
	sub 010h		;462e   ; el tipo, 0-3
	ld c,a			;4630
	inc c			;4631   ; en la ficha va mas uno
	ld h,000h		;4632
	ld l,a			;4634
	ld de,058d5h		;4635   ; su color
	add hl,de			;4638
	ld a,(hl)			;4639
	ld (0c1f5h),a		;463a   ; 0xC1F5: el color del objetivo de tierra
	ld hl,0c1f7h		;463d   ; 0xC1F7: los 19 objetivos de tierra, 8 bytes cada uno
	ld b,013h		;4640   ; 19 fichas
crea_tierra_busca:
	push bc			;4642
	ld a,(hl)			;4643
	or a			;4644   ; libre?
	jr nz,crea_tierra_otra		;4645
	ld (hl),c			;4647   ; el tipo
	inc hl			;4648
	ld (hl),000h		;4649   ; el primer dibujo
	inc hl			;464b
	ld (hl),0f8h		;464c   ; entra por encima de la pantalla
	inc hl			;464e
	ld a,(0c0bdh)		;464f   ; 0xC0BD: la columna de la fila
	add a,a			;4652   ; la columna por 8
	add a,a			;4653
	add a,a			;4654
	ld (hl),a			;4655
	inc hl			;4656
	ld a,(hl)			;4657   ; su primer caracter
	inc hl			;4658
	push af			;4659
	ld (hl),000h		;465a   ; sin nada que redibujar
	inc hl			;465c
	ld a,(0c080h)		;465d   ; 0xC080: el contador de vueltas del juego
	and 00fh		;4660   ; de 0 a 15, segun la vuelta
	ld b,a			;4662
	ld a,(0c0bdh)		;4663   ; 0xC0BD: la columna de la fila
	add a,b			;4666   ; mas la columna
	add a,025h		;4667   ; mas 37: cada uno dispara a su ritmo
	ld (hl),a			;4669
	inc hl			;466a
	ld (hl),000h		;466b   ; el paso 0
	ld a,c			;466d
	dec a			;466e
	ld h,000h		;466f
	ld l,a			;4671
	add hl,hl			;4672   ; dos bytes por tipo
	ld bc,0b8c7h		;4673   ; los dibujos de cada tipo
	add hl,bc			;4676
	ld a,(hl)			;4677
	inc hl			;4678
	ld h,(hl)			;4679
	ld l,a			;467a
	pop af			;467b
	call define_caracter		;467c   ; la esquina inferior izquierda
	ld bc,00008h		;467f   ; el dibujo siguiente
	add hl,bc			;4682
	inc a			;4683   ; el caracter siguiente
	call define_caracter		;4684   ; la inferior derecha
	pop bc			;4687
	ret			;4688
crea_tierra_otra:
	ld bc,00008h		;4689   ; la ficha siguiente
	add hl,bc			;468c
	pop bc			;468d
	djnz crea_tierra_busca		;468e
	ret			;4690
tierra_arriba:		; Los dos caracteres de arriba de un objetivo: siguen a los que puso la fila anterior
	sub 030h		;4691   ; el tipo, 0-3
	ld h,000h		;4693
	ld l,a			;4695
	push hl			;4696
	ld de,058d5h		;4697   ; su color
	add hl,de			;469a
	ld a,(hl)			;469b
	ld (0c1f5h),a		;469c   ; 0xC1F5: el color del objetivo de tierra
	pop hl			;469f
	add hl,hl			;46a0   ; dos bytes por tipo
	ld bc,0b8c7h		;46a1   ; los dibujos de cada tipo
	add hl,bc			;46a4
	ld a,(hl)			;46a5
	inc hl			;46a6
	ld h,(hl)			;46a7
	ld l,a			;46a8
	ld de,00010h		;46a9   ; la mitad de arriba
	add hl,de			;46ac
	push hl			;46ad
	ld hl,(0c0bdh)		;46ae   ; 0xC0BD: la columna de la fila
	ld h,000h		;46b1   ; la columna
	ld de,0c0a7h		;46b3   ; lo que hay justo debajo
	add hl,de			;46b6
	ld a,(hl)			;46b7
	inc a			;46b8   ; dos caracteres mas alla
	inc a			;46b9
	pop hl			;46ba
	call define_caracter		;46bb   ; la esquina superior izquierda
	ld bc,00008h		;46be   ; el dibujo siguiente
	add hl,bc			;46c1
	inc a			;46c2
	jp define_caracter		;46c3   ; la superior derecha
orden_control:		; Orden 3 del mapa: un punto de control. Se reanuda en el PENULTIMO por el que se paso
	ld a,(0c1d3h)		;46c6   ; 0xC1D3: 1: la nave esta estallando
	or a			;46c9
	jr nz,L_46F6		;46ca   ; con la nave estallando no cuenta
	push bc			;46cc
	push de			;46cd
	push hl			;46ce
	ld hl,(0c1cfh)		;46cf   ; 0xC1CF: el jugador que juega (0 o 1)
	ld h,000h		;46d2   ; el jugador
	add hl,hl			;46d4   ; dos bytes por jugador
	push hl			;46d5
	push hl			;46d6
	ld de,0c181h		;46d7   ; 0xC181: el ultimo punto de control del jugador 1
	add hl,de			;46da
	ld c,(hl)			;46db   ; el que habia
	inc hl			;46dc
	ld b,(hl)			;46dd
	inc hl			;46de
	pop hl			;46df
	ld de,0c17dh		;46e0   ; pasa a ser donde se reanuda
	add hl,de			;46e3
	ld (hl),c			;46e4
	inc hl			;46e5
	ld (hl),b			;46e6
	pop hl			;46e7
	ld de,0c181h		;46e8   ; 0xC181: el ultimo punto de control del jugador 1
	add hl,de			;46eb
	ld de,(0c08fh)		;46ec   ; 0xC08F: por donde va el mapa de la fase
	ld (hl),e			;46f0   ; y este queda pendiente
	inc hl			;46f1
	ld (hl),d			;46f2
	pop hl			;46f3
	pop de			;46f4
	pop bc			;46f5
L_46F6:
	jp lee_fila_sigue		;46f6
orden_repite:		; Orden 1 del mapa: un caracter C veces
	call byte_del_mapa		;46f9   ; el caracter
	ld d,a			;46fc
	call byte_del_mapa		;46fd   ; cuantas
	ld c,a			;4700
orden_repite_una:
	ld (hl),d			;4701
	inc hl			;4702
	ld a,(0c0bdh)		;4703   ; 0xC0BD: la columna de la fila
	inc a			;4706   ; una columna mas
	ld (0c0bdh),a		;4707   ; 0xC0BD: la columna de la fila
	dec c			;470a
	jr nz,orden_repite_una		;470b
	jp lee_fila_sigue		;470d
orden_enemigo:		; Orden 4 del mapa: tipo y columna de un enemigo que entra por arriba
	call byte_del_mapa		;4710   ; el tipo
	ld c,a			;4713
	ld e,0f0h		;4714   ; la fila 0xF0: fuera, por arriba
	call byte_del_mapa		;4716   ; la columna
	ld d,a			;4719
	ld a,(0c08eh)		;471a   ; 0xC08E: 1: se monta la pantalla, no salen enemigos
	or a			;471d
	ret nz			;471e   ; mientras se monta la pantalla no salen
crea_aire:		; Un enemigo del tipo C en la fila E y la columna D, en la primera ficha libre de las 16; si no hay, no sale
	push hl			;471f
	ld hl,0c28fh		;4720   ; 0xC28F: los 16 enemigos del aire, 8 bytes cada uno
	ld b,010h		;4723   ; 16 fichas
crea_aire_busca:
	push bc			;4725
	ld a,(hl)			;4726
	or a			;4727   ; libre?
	jr nz,crea_aire_otra		;4728
	ld (hl),c			;472a   ; el tipo
	inc hl			;472b
	ld (hl),000h		;472c   ; el estado 0
	inc hl			;472e
	ld (hl),e			;472f
	inc hl			;4730
	ld (hl),d			;4731
	inc hl			;4732
	inc hl			;4733
	inc hl			;4734
	ld (hl),001h		;4735   ; la cuenta, 1
	inc hl			;4737
	ld a,(0c1f4h)		;4738   ; 0xC1F4: (se copia a la ficha y nadie la escribe)
	ld (hl),a			;473b
	pop bc			;473c
	jr L_4746		;473d   ; ya esta
crea_aire_otra:
	ld bc,00008h		;473f   ; la ficha siguiente
	add hl,bc			;4742
	pop bc			;4743
	djnz crea_aire_busca		;4744
L_4746:
	pop hl			;4746
	ret			;4747
orden_premio:		; Orden 5 del mapa: un premio puesto a mano (tipo, fila y columna). Ninguna de las tres fases la usa
	call byte_del_mapa		;4748   ; el tipo
	ld c,a			;474b
	call byte_del_mapa		;474c   ; la fila
	ld e,a			;474f
	call byte_del_mapa		;4750   ; la columna
	ld d,a			;4753
	ld a,(0c08eh)		;4754   ; 0xC08E: 1: se monta la pantalla, no salen enemigos
	or a			;4757
	jr nz,L_476B		;4758   ; mientras se monta la pantalla no sale
	ld a,c			;475a
	ld (0c1ech),a		;475b   ; 0xC1EC: el premio que cae (0: ninguno)
	ld (0c1eeh),de		;475e   ; 0xC1EE: la fila del premio
	xor a			;4762
	ld (0c1edh),a		;4763   ; 0xC1ED: hacia donde se mece el premio
	ld a,040h		;4766   ; 64 vueltas hacia cada lado
	ld (0c1f1h),a		;4768   ; 0xC1F1: lo que falta para que el premio cambie de lado
L_476B:
	jp lee_fila_sigue		;476b
byte_del_mapa:		; El byte siguiente del mapa
	push hl			;476e
	ld hl,(0c08fh)		;476f   ; 0xC08F: por donde va el mapa de la fase
	ld a,(hl)			;4772
	inc hl			;4773   ; el siguiente
	ld (0c08fh),hl		;4774   ; 0xC08F: por donde va el mapa de la fase
	pop hl			;4777
	ret			;4778

; ----------------------------------------------------------------------
; ===== EL DESPLAZAMIENTO =====
; ----------------------------------------------------------------------
baja_mapa:		; Cada 36 vueltas baja la pantalla una fila (8 puntos) y pone arriba la siguiente del mapa. No baja con el tiempo parado
	push af			;4779
	push bc			;477a
	push de			;477b
	push hl			;477c
	ld a,(0c179h)		;477d   ; 0xC179: el ultimo premio cogido; 3 es el tiempo parado
	cp 003h		;4780   ; el tiempo esta parado?
	jr z,L_47D4		;4782
	ld hl,0c0beh		;4784   ; 0xC0BE: las vueltas que faltan para bajar una fila
	ld a,(hl)			;4787
	or a			;4788
	jr z,L_478D		;4789
	dec a			;478b   ; una vuelta menos
	ld (hl),a			;478c
L_478D:
	or a			;478d
	jr nz,L_47D4		;478e   ; todavia no
	ld (hl),024h		;4790   ; 36 vueltas mas
	call baja_tierra		;4792   ; los objetivos de tierra bajan con ella
	ld hl,01ac0h		;4795   ; la fila 22
	ld de,01ae0h		;4798   ; la fila 23
	ld b,017h		;479b   ; 23 filas
baja_mapa_fila:
	push bc			;479d
	push hl			;479e
	push de			;479f
	ld de,0c091h		;47a0   ; 0xC091: la fila del mapa que se prepara
	ld bc,00016h		;47a3   ; 22 casillas
	push bc			;47a6
	call 00059h		;47a7   ; BIOS LDIRMV - Block transfers to memory from VRAM | LDIRMV: la fila de arriba
	pop bc			;47aa
	pop de			;47ab
	pop hl			;47ac
	push hl			;47ad
	push de			;47ae
	ld hl,0c091h		;47af   ; 0xC091: la fila del mapa que se prepara
	call 0005ch		;47b2   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM: una mas abajo
	pop de			;47b5
	pop hl			;47b6
	ld bc,0ffe0h		;47b7   ; la fila anterior
	add hl,bc			;47ba
	ex de,hl			;47bb
	add hl,bc			;47bc
	ex de,hl			;47bd
	pop bc			;47be
	djnz baja_mapa_fila		;47bf
	xor a			;47c1
	ld (0c08eh),a		;47c2   ; 0xC08E: 1: se monta la pantalla, no salen enemigos
	call lee_fila		;47c5   ; la fila nueva
	ld hl,0c091h		;47c8   ; 0xC091: la fila del mapa que se prepara
	ld de,01800h		;47cb   ; la primera de la pantalla
	ld bc,00016h		;47ce
	call 0005ch		;47d1   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
L_47D4:
	jp recupera		;47d4
baja_tierra:		; Los objetivos de tierra, y la bomba que ya estalla, 8 puntos mas abajo; el que sale por abajo se borra
	ld hl,0c1f7h		;47d7   ; 0xC1F7: los 19 objetivos de tierra, 8 bytes cada uno
	ld b,013h		;47da   ; 19 fichas
baja_tierra_ficha:
	push bc			;47dc
	push hl			;47dd
	ld a,(hl)			;47de
	or a			;47df   ; vacia
	jr z,L_47F6		;47e0
	inc hl			;47e2   ; la fila
	inc hl			;47e3
	ld a,(hl)			;47e4
	cp 0c0h		;47e5   ; por debajo de la pantalla?
	jr c,L_47F3		;47e7
	cp 0f0h		;47e9   ; no: esta entrando por arriba
	jr nc,L_47F3		;47eb
	dec hl			;47ed
	dec hl			;47ee
	ld (hl),000h		;47ef   ; se borra
	jr L_47F6		;47f1
L_47F3:
	add a,008h		;47f3   ; ocho puntos
	ld (hl),a			;47f5
L_47F6:
	pop hl			;47f6
	ld bc,00008h		;47f7   ; la ficha siguiente
	add hl,bc			;47fa
	pop bc			;47fb
	djnz baja_tierra_ficha		;47fc
	ld a,(0c1d9h)		;47fe   ; 0xC1D9: el dibujo de la bomba; desde 5, estalla
	cp 005h		;4801   ; la bomba todavia vuela
	jr c,L_4811		;4803
	ld a,(0c1d6h)		;4805   ; 0xC1D6: la fila de la bomba (0xDC: no hay)
	cp 0dch		;4808   ; no hay bomba
	jr z,L_4811		;480a
	add a,008h		;480c   ; la explosion tambien baja
	ld (0c1d6h),a		;480e   ; 0xC1D6: la fila de la bomba (0xDC: no hay)
L_4811:
	ret			;4811
por_64:		; HL por 64
	add hl,hl			;4812
por_32:		; HL por 32
	add hl,hl			;4813
por_16:
	add hl,hl			;4814
por_8:		; HL por 8
	add hl,hl			;4815
	add hl,hl			;4816
	add hl,hl			;4817
	ret			;4818
espera:		; 4.096 vueltas de espera
	push af			;4819
	push bc			;481a
	ld bc,01000h		;481b   ; 4.096
espera_vuelta:
	ex (sp),hl			;481e   ; dos `ex (sp),hl` que solo gastan tiempo
	ex (sp),hl			;481f
	dec bc			;4820   ; una menos
	ld a,c			;4821   ; ha llegado a cero?
	or b			;4822
	jr nz,espera_vuelta		;4823
	pop bc			;4825
	pop af			;4826
	ret			;4827

; ----------------------------------------------------------------------
; ===== NUMEROS =====
; ----------------------------------------------------------------------
a_cinco_cifras:		; Los 16 bits de (HL) en cinco cifras ASCII desde 0xC1CA
	push af			;4828
	push bc			;4829
	push de			;482a
	push hl			;482b
	ld a,005h		;482c   ; cinco cifras
	ld e,(hl)			;482e
	inc hl			;482f
	ld d,(hl)			;4830
L_4831:
	ld bc,00000h		;4831   ; 32 bits: los altos a cero
	ld hl,0c1cah		;4834   ; 0xC1CA: las cifras de un numero
	call a_cifras		;4837
	jp recupera		;483a
a_dos_cifras:		; El byte de (HL) en dos cifras
	push af			;483d
	push bc			;483e
	push de			;483f
	push hl			;4840
	ld a,002h		;4841   ; dos cifras
	ld d,000h		;4843   ; el byte alto a cero
	ld e,(hl)			;4845
	jr L_4831		;4846

; ----------------------------------------------------------------------
; DATOS potencias: Las diez potencias de 10, 32 bits cada una: 1, 10, 100...
;   1.000.000.000
;   0x4848..0x4870  (40 bytes)
DATA_potencias:
	defb 001h,000h,000h,000h	; 4848
	defb 00ah,000h,000h,000h	; 484c
	defb 064h,000h,000h,000h	; 4850
	defb 0e8h,003h,000h,000h	; 4854
	defb 010h,027h,000h,000h	; 4858
	defb 0a0h,086h,001h,000h	; 485c
	defb 040h,042h,00fh,000h	; 4860
	defb 080h,096h,098h,000h	; 4864
	defb 000h,0e1h,0f5h,005h	; 4868
	defb 000h,0cah,09ah,03bh	; 486c

; ======================================================================
; CODIGO 0x4870..0x498c  (284 bytes)
; ======================================================================


a_cifras:		; BC:DE en A cifras desde HL: resta cada potencia de 10 las veces que quepa
	ld (0c087h),a		;4870   ; 0xC087: cuantas cifras
	ld (0c088h),hl		;4873   ; 0xC088: donde van las cifras
	ld (0c08ah),de		;4876   ; 0xC08A: el numero, 16 bits bajos
	ld (0c08ch),bc		;487a   ; 0xC08C: el numero, 16 bits altos
	ld a,00ah		;487e   ; diez potencias, de la mayor a la menor
a_cifras_potencia:
	push af			;4880
	ld hl,04844h		;4881   ; cuatro bytes antes de la tabla
	add a,a			;4884   ; cuatro bytes por potencia
	add a,a			;4885
	ld d,000h		;4886
	ld e,a			;4888
	add hl,de			;4889
	xor a			;488a   ; ninguna resta todavia
a_cifras_resta:
	call resta_32		;488b   ; cabe otra vez?
	jr c,L_489C		;488e
	add a,001h		;4890   ; una mas
	ld (0c08ah),de		;4892   ; lo que queda
	ld (0c08ch),bc		;4896   ; 0xC08C: el numero, 16 bits altos
	jr a_cifras_resta		;489a
L_489C:
	ld b,a			;489c   ; la cifra
	pop af			;489d
	ld c,a			;489e
	ld a,(0c087h)		;489f   ; 0xC087: cuantas cifras
	cp c			;48a2   ; se piden tantas cifras?
	jr c,L_48B1		;48a3
	sub c			;48a5   ; su sitio
	ld e,a			;48a6
	ld d,000h		;48a7
	ld hl,(0c088h)		;48a9   ; 0xC088: donde van las cifras
	add hl,de			;48ac
	ld a,030h		;48ad   ; en ASCII
	or b			;48af
	ld (hl),a			;48b0
L_48B1:
	ld a,c			;48b1
	dec a			;48b2   ; la potencia siguiente
	jr nz,a_cifras_potencia		;48b3
	ret			;48b5
resta_32:		; 0xC08A-0xC08D menos la potencia de HL; acarreo si no cabe
	push hl			;48b6
	ld e,(hl)			;48b7
	inc hl			;48b8
	ld d,(hl)			;48b9
	inc hl			;48ba
	ld c,(hl)			;48bb
	inc hl			;48bc
	ld b,(hl)			;48bd
	ld hl,(0c08ah)		;48be   ; 0xC08A: el numero, 16 bits bajos
	or a			;48c1
	sbc hl,de		;48c2   ; los 16 bits bajos
	ex de,hl			;48c4
	ld hl,(0c08ch)		;48c5   ; 0xC08C: el numero, 16 bits altos
	sbc hl,bc		;48c8   ; y los altos, con el acarreo
	ld b,h			;48ca
	ld c,l			;48cb
	pop hl			;48cc
	ret			;48cd

; ----------------------------------------------------------------------
; ===== EL SONIDO, DESDE EL JUEGO =====
; ----------------------------------------------------------------------
calla:		; Silencio
	ld a,0ffh		;48ce
suena:		; Pide el sonido A (1-8 efectos, 0x80-0x86 musicas, 0xFF silencio); en la demo no suena nada
	push hl			;48d0
	ld hl,0c18ch		;48d1   ; 0xC18C: 1: es la demo
	inc (hl)			;48d4   ; es cero si no es la demo
	dec (hl)			;48d5
	call z,pide_sonido		;48d6   ; al motor
	pop hl			;48d9
	ret			;48da
espera_musica:		; Espera a que acabe la musica
	call suena_musica		;48db
	jr c,espera_musica		;48de
	ret			;48e0

; ----------------------------------------------------------------------
; ===== EL TITULO =====
; ----------------------------------------------------------------------
juego:		; La entrada del juego: los cinco mejores, el record y el titulo
	ld hl,04f23h		;48e1
	ld de,0c194h		;48e4   ; en RAM, para poder cambiarlos
	ld bc,00032h		;48e7   ; cinco de 10 bytes
	ldir		;48ea
	ld a,0e0h		;48ec   ; espacio, X y Z solo valen al pulsar
	call empieza_mando		;48ee
	ld hl,01388h		;48f1   ; 5.000 centenas: 500.000 puntos
	ld (0c18eh),hl		;48f4   ; 0xC18E: el record, en centenas
	call calla		;48f7   ; el motor de sonido, en silencio
	call empieza_sonido		;48fa   ; los ganchos de la interrupcion
	xor a			;48fd   ; en el disco, lo mismo
	ld (0c18dh),a		;48fe   ; 0xC18D: 1: ya hay una partida grabada
	ld (0c1cfh),a		;4901   ; 0xC1CF: el jugador que juega (0 o 1)
	ld hl,0c190h		;4904   ; 0xC190: fase del jugador 1 (0-2)
	ld (hl),a			;4907
	inc hl			;4908
	ld (hl),a			;4909
	inc a			;490a   ; las rondas empiezan en 1
	ld hl,0c192h		;490b   ; 0xC192: ronda del jugador 1
	ld (hl),a			;490e
	inc hl			;490f
	ld (hl),a			;4910
titulo:		; Monta el titulo: dibujos, colores, sprites, el mapa de XVM y los creditos
	call apaga		;4911
	call esconde_sprites		;4914   ; los sprites fuera
	ld hl,01800h		;4917   ; la tabla de nombres
	ld bc,00300h		;491a
	xor a			;491d   ; el caracter 0, vacio
	call 00056h		;491e   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	ld hl,0bc8fh		;4921   ; 56 caracteres del titulo
	ld bc,001c0h		;4924
	ld de,00000h		;4927   ; desde el caracter 0
	push hl			;492a
	push bc			;492b
	call 0005ch		;492c   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM, primer tercio
	pop bc			;492f
	pop hl			;4930
	ld de,00800h		;4931   ; el segundo
	push hl			;4934
	push bc			;4935
	call 0005ch		;4936   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	pop bc			;4939
	pop hl			;493a
	ld de,01000h		;493b   ; el tercero
	call 0005ch		;493e   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ld de,0be2fh		;4941   ; los colores, comprimidos
	ld hl,02000h		;4944   ; primer tercio
	call descomprime		;4947
	ld hl,02800h		;494a   ; segundo
	call descomprime		;494d
	ld hl,03000h		;4950   ; tercero
	call descomprime		;4953
	ld hl,0be41h		;4956   ; ocho sprites de 16x16
	ld de,03800h		;4959   ; la tabla de sprites
	ld bc,00100h		;495c
	call 0005ch		;495f   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ld hl,0bf41h		;4962   ; sus ocho fichas
	ld de,01c00h		;4965   ; la tabla de atributos
	ld bc,00020h		;4968   ; 32 bytes
	call 0005ch		;496b   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ld de,0bf61h		;496e   ; el rotulo XVM, 18 x 6 caracteres
	ld hl,00803h		;4971   ; fila 3, columna 8
	ld b,006h		;4974   ; seis filas
L_4976:
	push bc			;4976
	push hl			;4977
	ld (0c085h),hl		;4978   ; 0xC085: la fila donde se escribe
	ld b,012h		;497b   ; 18 columnas
L_497D:
	ld a,(de)			;497d
	inc de			;497e
	call caracter		;497f
	djnz L_497D		;4982
	pop hl			;4984
	inc l			;4985   ; la fila siguiente
	pop bc			;4986
	djnz L_4976		;4987
	call situa		;4989   ; fila 17, columna 11

; ----------------------------------------------------------------------
; DATOS pos_498c: posicion: fila 17, columna 11
;   0x498c..0x498e  (2 bytes)
DATA_pos_498c:
	defb 011h,00bh	; 498c

; ======================================================================
; CODIGO 0x498e..0x4991  (3 bytes)
; ======================================================================


	call texto_crudo		;498e   ; NAMCOT, con los caracteres de su marca

; ----------------------------------------------------------------------
; DATOS caracteres_4991: caracteres tal cual, hasta el 0
;   0x4991..0x499b  (10 bytes)
DATA_caracteres_4991:
	defb 018h,019h,01ah,01bh,01ch,01dh,01eh,01fh,020h,000h	; 4991  ........ .

; ======================================================================
; CODIGO 0x499b..0x499e  (3 bytes)
; ======================================================================


	call situa		;499b   ; fila 19, columna 8

; ----------------------------------------------------------------------
; DATOS pos_499e: posicion: fila 19, columna 8
;   0x499e..0x49a0  (2 bytes)
DATA_pos_499e:
	defb 013h,008h	; 499e

; ======================================================================
; CODIGO 0x49a0..0x49ab  (11 bytes)
; ======================================================================


	ld hl,0bfcdh		;49a0   ; los creditos
	ld b,011h		;49a3   ; 17 caracteres
	call escribe_crudo		;49a5
	call situa		;49a8   ; fila 21, columna 7

; ----------------------------------------------------------------------
; DATOS pos_49ab: posicion: fila 21, columna 7
;   0x49ab..0x49ad  (2 bytes)
DATA_pos_49ab:
	defb 015h,007h	; 49ab

; ======================================================================
; CODIGO 0x49ad..0x49c0  (19 bytes)
; ======================================================================


	ld hl,0bfdeh		;49ad   ; la segunda linea
	ld b,013h		;49b0   ; 19 caracteres
	call escribe_crudo		;49b2
	ld a,0ffh		;49b5   ; todo el mando, solo al pulsar
	ld (0c0c5h),a		;49b7   ; 0xC0C5: que bits del mando solo valen al pulsar
	call enciende		;49ba   ; ya se puede ver
	call situa		;49bd   ; fila 12, columna 12

; ----------------------------------------------------------------------
; DATOS pos_49c0: posicion: fila 12, columna 12
;   0x49c0..0x49c2  (2 bytes)
DATA_pos_49c0:
	defb 00ch,00ch	; 49c0

; ======================================================================
; CODIGO 0x49c2..0x49c5  (3 bytes)
; ======================================================================


	call menu		;49c2   ; 1 PLAYER o 2 PLAYERS

; ----------------------------------------------------------------------
; DATOS opciones_49c5: las opciones, separadas por 0xFE
;   0x49c5..0x49d8  (19 bytes)
DATA_opciones_49c5:
	defb 001h,000h,012h,00eh,007h,017h,00ah,013h,0feh,002h,000h,012h,00eh,007h,017h,00ah	; 49c5  ................
	defb 013h,014h,0ffh	; 49d5

; ======================================================================
; CODIGO 0x49d8..0x4adb  (259 bytes)
; ======================================================================


	jr nc,titulo_partida		;49d8   ; alguien ha elegido
	ld a,001h		;49da   ; nadie: la demo
	ld (0c18ch),a		;49dc   ; 0xC18C: 1: es la demo
	ld a,0ffh		;49df   ; cualquier tecla la corta, pero solo al pulsar
	ld (0c0c5h),a		;49e1   ; 0xC0C5: que bits del mando solo valen al pulsar
	ld a,(0c18dh)		;49e4   ; hay partida grabada?
	or a			;49e7
	jr nz,titulo_demo		;49e8
	call mejores_cinco		;49ea   ; no: los cinco mejores
	jp titulo		;49ed
titulo_demo:		; La demo es la ultima partida, jugada otra vez con el mando que se grabo
	jr empieza_partida		;49f0
titulo_partida:
	ld (0c1d0h),a		;49f2   ; lo elegido: 0 uno, 1 dos
	xor a			;49f5   ; no es la demo
	ld (0c18ch),a		;49f6   ; 0xC18C: 1: es la demo
	ld (0c0c5h),a		;49f9   ; 0xC0C5: que bits del mando solo valen al pulsar
	inc a			;49fc   ; y desde ahora hay partida grabada
	ld (0c18dh),a		;49fd   ; 0xC18D: 1: ya hay una partida grabada

; ----------------------------------------------------------------------
; ===== LA PARTIDA =====
; ----------------------------------------------------------------------
empieza_partida:		; Tres vidas, cero puntos, la primera fase y los dibujos comunes
	ld a,003h		;4a00   ; tres vidas
	ld hl,0c188h		;4a02   ; 0xC188: vidas del jugador 1
	ld (hl),a			;4a05
	inc hl			;4a06
	ld (hl),a			;4a07
	ld hl,00000h		;4a08   ; cero puntos
	ld (0c1c6h),hl		;4a0b   ; 0xC1C6: los puntos del jugador 1, en centenas
	ld (0c1c8h),hl		;4a0e   ; 0xC1C8: los puntos del jugador 2, en centenas
	xor a			;4a11
	ld (0c1cfh),a		;4a12   ; 0xC1CF: el jugador que juega (0 o 1)
	ld hl,0c190h		;4a15   ; 0xC190: fase del jugador 1 (0-2)
	ld (hl),a			;4a18
	inc hl			;4a19
	ld (hl),a			;4a1a
	inc a			;4a1b   ; las rondas, en 1
	ld hl,0c192h		;4a1c   ; 0xC192: ronda del jugador 1
	ld (hl),a			;4a1f
	inc hl			;4a20
	ld (hl),a			;4a21
	ld hl,0824ch		;4a22   ; el principio de la fase 1
	ld (0c17dh),hl		;4a25   ; 0xC17D: donde se reanuda la fase el jugador 1
	ld (0c17fh),hl		;4a28   ; 0xC17F: donde se reanuda la fase el jugador 2
	ld (0c181h),hl		;4a2b   ; 0xC181: el ultimo punto de control del jugador 1
	ld (0c183h),hl		;4a2e   ; 0xC183: el ultimo punto de control del jugador 2
	ld hl,0c439h		;4a31   ; la grabacion, desde el principio
	ld (0c18ah),hl		;4a34   ; 0xC18A: por donde va la grabacion del mando
	ld hl,06426h		;4a37   ; los 32 sprites comunes: nave, disparos, explosiones y enemigos
	ld de,03800h		;4a3a   ; desde el sprite 0
	ld bc,00400h		;4a3d   ; 32 sprites de 32 bytes
	call 0005ch		;4a40   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ld hl,06826h		;4a43   ; seis mas: la bomba en el aire y la mira
	ld de,03f40h		;4a46   ; desde el sprite 0xE8
	ld bc,000c0h		;4a49
	call 0005ch		;4a4c   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
empieza_vida:		; Cada vida: sin disparos ni enemigos, la nave a su velocidad minima y sin laser
	call esconde_sprites		;4a4f   ; los sprites fuera
	ld hl,0c1e2h		;4a52   ; los tres disparos
	ld d,h			;4a55
	ld e,l			;4a56
	inc de			;4a57
	ld (hl),0ffh		;4a58   ; (0xFF, no 0xDC: van solos hasta 0xDC)
	ld bc,00005h		;4a5a
	ldir		;4a5d
	ld hl,0c28fh		;4a5f   ; las 16 fichas del aire
	ld d,h			;4a62
	ld e,l			;4a63
	inc de			;4a64
	ld (hl),000h		;4a65   ; vacias
	ld bc,0007fh		;4a67   ; 128 bytes
	ldir		;4a6a
	call borra_tierra		;4a6c   ; los objetivos de tierra
	ld a,0dch		;4a6f   ; sin bomba
	ld (0c1d6h),a		;4a71   ; 0xC1D6: la fila de la bomba (0xDC: no hay)
	ld a,0c3h		;4a74   ; 195: tres cuartos de punto por vuelta
	ld (0c1deh),a		;4a76   ; 0xC1DE: la velocidad de la nave, en 1/256 de punto por vuelta
	ld (0c1eah),a		;4a79   ; 0xC1EA: la velocidad de los disparos
	ld a,009h		;4a7c   ; el disparo normal alcanza 9 puntos
	ld (0c1e0h),a		;4a7e   ; 0xC1E0: el alto que alcanza el disparo
	ld a,024h		;4a81   ; 36 vueltas por fila de mapa
	ld (0c0beh),a		;4a83   ; 0xC0BE: las vueltas que faltan para bajar una fila
	xor a			;4a86
	ld hl,0c1d2h		;4a87   ; 0xC1D2: 1: la nave ya ha estallado del todo
	ld (hl),a			;4a8a
	inc hl			;4a8b
	ld (hl),a			;4a8c
	inc hl			;4a8d
	ld (hl),a			;4a8e
	ld (0c1d1h),a		;4a8f   ; 0xC1D1: la ficha del aire que se pinta primero
	ld (0c1ech),a		;4a92   ; 0xC1EC: el premio que cae (0: ninguno)
	ld (0c1edh),a		;4a95   ; 0xC1ED: hacia donde se mece el premio
	ld (0c179h),a		;4a98   ; 0xC179: el ultimo premio cogido; 3 es el tiempo parado
	ld (0c1e1h),a		;4a9b   ; 0xC1E1: 1: laser
	ld (0c1d9h),a		;4a9e   ; 0xC1D9: el dibujo de la bomba; desde 5, estalla
	ld (0c17ah),a		;4aa1   ; 0xC17A: 1: en pausa
	ld (0c080h),a		;4aa4   ; 0xC080: el contador de vueltas del juego
	ld (0c1f2h),a		;4aa7   ; 0xC1F2: las vueltas que parpadea la nave
	ld (0c1f0h),a		;4aaa   ; 0xC1F0: 1: ya salio el laser en esta vida
	ld (0c185h),a		;4aad   ; 0xC185: 1: el mapa se ha acabado
	ld (0c186h),a		;4ab0   ; 0xC186: 1: fase limpia
	ld (0c1dfh),a		;4ab3   ; 0xC1DF: la fraccion de punto de la nave
	ld (0c1ebh),a		;4ab6   ; 0xC1EB: la fraccion de los disparos
	inc a			;4ab9
	ld (0c1e8h),a		;4aba   ; 0xC1E8: (se pone a 1 y nadie la lee)
	ld (0c1dch),a		;4abd   ; 0xC1DC: lo que dura cada dibujo de la explosion
	ld (0c1ddh),a		;4ac0   ; 0xC1DD: la velocidad que se ensena (1-7)
	ld (0c1d8h),a		;4ac3   ; 0xC1D8: lo que dura cada dibujo de la bomba
empieza_fase:
	call sprites_fase		;4ac6   ; los sprites de la fase
	call calla		;4ac9
	ld a,(0c18ch)		;4acc   ; en la demo no se anuncia
	or a			;4acf
	jr nz,$+97		;4ad0
	call apaga		;4ad2
	call limpia_pantalla		;4ad5
	call situa		;4ad8   ; fila 10, columna 8

; ----------------------------------------------------------------------
; DATOS pos_4adb: posicion: fila 10, columna 8
;   0x4adb..0x4add  (2 bytes)
DATA_pos_4adb:
	defb 00ah,008h	; 4adb

; ======================================================================
; CODIGO 0x4add..0x4ae0  (3 bytes)
; ======================================================================


	call texto		;4add   ; escribe "PLAYER"

; ----------------------------------------------------------------------
; DATOS texto_4ae0: texto: "PLAYER "
;   0x4ae0..0x4ae8  (8 bytes)
DATA_texto_4ae0:
	defb 050h,04ch,041h,059h,045h,052h,020h,000h	; 4ae0  PLAYER .

; ======================================================================
; CODIGO 0x4ae8..0x4af2  (10 bytes)
; ======================================================================


	ld a,(0c1cfh)		;4ae8   ; el jugador, en 1 o 2
	inc a			;4aeb
	call cifra_hex		;4aec
	call situa		;4aef   ; fila 10, columna 17

; ----------------------------------------------------------------------
; DATOS pos_4af2: posicion: fila 10, columna 17
;   0x4af2..0x4af4  (2 bytes)
DATA_pos_4af2:
	defb 00ah,011h	; 4af2

; ======================================================================
; CODIGO 0x4af4..0x4af7  (3 bytes)
; ======================================================================


	call texto		;4af4   ; escribe "READY"

; ----------------------------------------------------------------------
; DATOS texto_4af7: texto: "READY"
;   0x4af7..0x4afd  (6 bytes)
DATA_texto_4af7:
	defb 052h,045h,041h,044h,059h,000h	; 4af7

; ======================================================================
; CODIGO 0x4afd..0x4b0d  (16 bytes)
; ======================================================================


	ld a,060h		;4afd   ; la nave, en el centro
	ld (0c1dah),a		;4aff   ; 0xC1DA: la fila de la nave
	ld a,050h		;4b02
	ld (0c1dbh),a		;4b04   ; 0xC1DB: la columna de la nave
	call nave_pinta		;4b07   ; se pinta
	call situa		;4b0a   ; fila 13, columna 13

; ----------------------------------------------------------------------
; DATOS pos_4b0d: posicion: fila 13, columna 13
;   0x4b0d..0x4b0f  (2 bytes)
DATA_pos_4b0d:
	defb 00dh,00dh	; 4b0d

; ======================================================================
; CODIGO 0x4b0f..0x4b12  (3 bytes)
; ======================================================================


	call texto		;4b0f   ; escribe "X"

; ----------------------------------------------------------------------
; DATOS texto_4b12: texto: "X "
;   0x4b12..0x4b15  (3 bytes)
DATA_texto_4b12:
	defb 058h,020h,000h	; 4b12

; ======================================================================
; CODIGO 0x4b15..0x4b84  (111 bytes)
; ======================================================================


	ld de,0c188h		;4b15   ; 0xC188: vidas del jugador 1
	call del_jugador		;4b18   ; las vidas que quedan
	call a_dos_cifras		;4b1b   ; en dos cifras
	ld hl,0c1cah		;4b1e   ; 0xC1CA: las cifras de un numero
	ld b,002h		;4b21
	call escribe_numero		;4b23
	ld a,080h		;4b26   ; la musica de empezar
	call suena		;4b28
	call enciende		;4b2b
	call espera_musica		;4b2e   ; hasta que acabe
empieza_pantalla:
	call sprites_fase		;4b31   ; los sprites de la fase, otra vez
	ld a,0f0h		;4b34   ; las direcciones valen mientras se mantienen
	ld (0c0c5h),a		;4b36   ; 0xC0C5: que bits del mando solo valen al pulsar
	call pantalla_partida		;4b39   ; la pantalla de la partida
	ld a,0a0h		;4b3c   ; abajo, en el centro
	ld (0c1dah),a		;4b3e   ; 0xC1DA: la fila de la nave
	ld a,050h		;4b41
	ld (0c1dbh),a		;4b43   ; 0xC1DB: la columna de la nave
empieza_musica:
	call musica_fase		;4b46   ; la musica de la fase
	ld hl,(0c1cfh)		;4b49   ; el jugador
	ld h,000h		;4b4c
	add hl,hl			;4b4e   ; dos bytes por jugador
	ld de,0c17dh		;4b4f   ; 0xC17D: donde se reanuda la fase el jugador 1
	add hl,de			;4b52
	ld c,(hl)			;4b53   ; donde se reanuda
	inc hl			;4b54
	ld b,(hl)			;4b55
	inc hl			;4b56
	inc hl			;4b57   ; el punto de control, en el mismo sitio
	inc hl			;4b58
	ld (hl),c			;4b59
	inc hl			;4b5a
	ld (hl),b			;4b5b
bucle:		; El bucle del juego. No espera a la pantalla: da las vueltas que el Z80 le deja
	ld a,(0c18ch)		;4b5c   ; 0xC18C: 1: es la demo
	or a			;4b5f
	jp nz,bucle_demo		;4b60   ; la demo lee la grabacion
bucle_mando:
	call lee_mando		;4b63
	push af			;4b66
	bit 6,a		;4b67   ; ESC?
	jr nz,bucle_pausa		;4b69
	ld a,(0c17ah)		;4b6b   ; 0xC17A: 1: en pausa
	or a			;4b6e
	jr z,L_4B74		;4b6f   ; en pausa no se sigue
	pop af			;4b71
	jr bucle_mando		;4b72
L_4B74:
	jp bucle_juega		;4b74   ; a jugar
bucle_pausa:		; ESC pone y quita la pausa
	ld hl,0c17ah		;4b77   ; 0xC17A: 1: en pausa
	ld a,001h		;4b7a
	xor (hl)			;4b7c   ; cambia
	ld (hl),a			;4b7d
	or a			;4b7e
	jr nz,$+24		;4b7f
	call situa		;4b81   ; fila 9, columna 24

; ----------------------------------------------------------------------
; DATOS pos_4b84: posicion: fila 9, columna 24
;   0x4b84..0x4b86  (2 bytes)
DATA_pos_4b84:
	defb 009h,018h	; 4b84

; ======================================================================
; CODIGO 0x4b86..0x4b89  (3 bytes)
; ======================================================================


	call texto		;4b86   ; borra PAUSE

; ----------------------------------------------------------------------
; DATOS texto_4b89: texto: "     "
;   0x4b89..0x4b8f  (6 bytes)
DATA_texto_4b89:
	defb 020h,020h,020h,020h,020h,000h	; 4b89

; ======================================================================
; CODIGO 0x4b8f..0x4b9a  (11 bytes)
; ======================================================================


	call cierra_ventana		;4b8f   ; y la ventana
	call musica_fase		;4b92   ; la musica desde el principio
	jr $+124		;4b95
L_4B97:
	call situa		;4b97   ; fila 9, columna 24

; ----------------------------------------------------------------------
; DATOS pos_4b9a: posicion: fila 9, columna 24
;   0x4b9a..0x4b9c  (2 bytes)
DATA_pos_4b9a:
	defb 009h,018h	; 4b9a

; ======================================================================
; CODIGO 0x4b9c..0x4b9f  (3 bytes)
; ======================================================================


	call texto		;4b9c   ; PAUSE

; ----------------------------------------------------------------------
; DATOS texto_4b9f: texto: "PAUSE"
;   0x4b9f..0x4ba5  (6 bytes)
DATA_texto_4b9f:
	defb 050h,041h,055h,053h,045h,000h	; 4b9f

; ======================================================================
; CODIGO 0x4ba5..0x4bb0  (11 bytes)
; ======================================================================


	ld a,083h		;4ba5   ; la musica de la pausa
	call suena		;4ba7
	call abre_ventana		;4baa   ; la ventana con la velocidad y el arma
	call situa		;4bad   ; fila 9, columna 4

; ----------------------------------------------------------------------
; DATOS pos_4bb0: posicion: fila 9, columna 4
;   0x4bb0..0x4bb2  (2 bytes)
DATA_pos_4bb0:
	defb 009h,004h	; 4bb0

; ======================================================================
; CODIGO 0x4bb2..0x4bb5  (3 bytes)
; ======================================================================


	call texto		;4bb2   ; escribe "_INFOMATION_"

; ----------------------------------------------------------------------
; DATOS texto_4bb5: texto: "_INFOMATION_"
;   0x4bb5..0x4bc2  (13 bytes)
DATA_texto_4bb5:
	defb 05fh,049h,04eh,046h,04fh,04dh,041h,054h,049h,04fh,04eh,05fh,000h	; 4bb5  _INFOMATION_.

; ======================================================================
; CODIGO 0x4bc2..0x4bc5  (3 bytes)
; ======================================================================


	call situa		;4bc2   ; fila 11, columna 5

; ----------------------------------------------------------------------
; DATOS pos_4bc5: posicion: fila 11, columna 5
;   0x4bc5..0x4bc7  (2 bytes)
DATA_pos_4bc5:
	defb 00bh,005h	; 4bc5

; ======================================================================
; CODIGO 0x4bc7..0x4bca  (3 bytes)
; ======================================================================


	call texto		;4bc7   ; escribe "^SPEED"

; ----------------------------------------------------------------------
; DATOS texto_4bca: texto: "^SPEED  "
;   0x4bca..0x4bd3  (9 bytes)
DATA_texto_4bca:
	defb 05eh,053h,050h,045h,045h,044h,020h,020h,000h	; 4bca  ^SPEED  .

; ======================================================================
; CODIGO 0x4bd3..0x4be4  (17 bytes)
; ======================================================================


	ld hl,0c1ddh		;4bd3   ; 0xC1DD: la velocidad que se ensena (1-7)
	call a_dos_cifras		;4bd6   ; la velocidad, en dos cifras
	ld hl,0c1cah		;4bd9   ; 0xC1CA: las cifras de un numero
	ld b,002h		;4bdc
	call escribe_numero		;4bde
	call situa		;4be1   ; fila 13, columna 5

; ----------------------------------------------------------------------
; DATOS pos_4be4: posicion: fila 13, columna 5
;   0x4be4..0x4be6  (2 bytes)
DATA_pos_4be4:
	defb 00dh,005h	; 4be4

; ======================================================================
; CODIGO 0x4be6..0x4be9  (3 bytes)
; ======================================================================


	call texto		;4be6   ; escribe "^BEAM"

; ----------------------------------------------------------------------
; DATOS texto_4be9: texto: "^BEAM   "
;   0x4be9..0x4bf2  (9 bytes)
DATA_texto_4be9:
	defb 05eh,042h,045h,041h,04dh,020h,020h,020h,000h	; 4be9  ^BEAM   .

; ======================================================================
; CODIGO 0x4bf2..0x4bfb  (9 bytes)
; ======================================================================


	ld a,(0c1e1h)		;4bf2   ; 0xC1E1: 1: laser
	or a			;4bf5
	jr nz,$+14		;4bf6
	call texto		;4bf8   ; NORMAL

; ----------------------------------------------------------------------
; DATOS texto_4bfb: texto: "NORMAL"
;   0x4bfb..0x4c02  (7 bytes)
DATA_texto_4bfb:
	defb 04eh,04fh,052h,04dh,041h,04ch,000h	; 4bfb

; ======================================================================
; CODIGO 0x4c02..0x4c07  (5 bytes)
; ======================================================================


	jr $+11		;4c02
L_4C04:
	call texto		;4c04   ; o LASER

; ----------------------------------------------------------------------
; DATOS texto_4c07: texto: "LASER"
;   0x4c07..0x4c0d  (6 bytes)
DATA_texto_4c07:
	defb 04ch,041h,053h,045h,052h,000h	; 4c07

; ======================================================================
; CODIGO 0x4c0d..0x4d0a  (253 bytes)
; ======================================================================


L_4C0D:
	pop af			;4c0d
	jp bucle_mando		;4c0e
bucle_juega:
	pop af			;4c11
	and 03fh		;4c12   ; sin el bit de la pausa
	ld (0c17ch),a		;4c14   ; 0xC17C: el mando de esta vuelta
	call graba_mando		;4c17   ; graba el mando de esta vuelta
	jr vuelta		;4c1a
bucle_demo:		; La demo: cualquier tecla la corta; al acabar la grabacion, los cinco mejores
	call lee_mando		;4c1c
	or a			;4c1f
	jp nz,titulo		;4c20
	call lee_grabacion		;4c23   ; el mando grabado
	jr nc,bucle_demo_sigue		;4c26
	call mejores_cinco		;4c28   ; se acabo: los cinco mejores
	jp titulo		;4c2b
bucle_demo_sigue:
	ld (0c17ch),a		;4c2e   ; 0xC17C: el mando de esta vuelta
vuelta:		; Una vuelta del juego
	call tiempo_parado		;4c31   ; el tiempo parado
	ld a,(0c185h)		;4c34   ; 0xC185: 1: el mapa se ha acabado
	or a			;4c37
	call z,baja_mapa		;4c38   ; el mapa, si no se ha acabado
	call nave		;4c3b   ; la nave
	call tierra		;4c3e   ; los objetivos de tierra
	call mira		;4c41   ; la mira
	call disparos		;4c44   ; los disparos
	call bomba		;4c47   ; la bomba
	call aire		;4c4a   ; los enemigos del aire
	call premio		;4c4d   ; el premio
	ld hl,0c080h		;4c50   ; una vuelta mas
	inc (hl)			;4c53
	ld a,(0c186h)		;4c54   ; 0xC186: 1: fase limpia
	or a			;4c57
	jr nz,vuelta_limpia		;4c58
	ld a,(0c185h)		;4c5a   ; el mapa se acabo
	or a			;4c5d
	jr z,vuelta_limpia		;4c5e
	call queda_alguien		;4c60   ; queda alguien?
	jr nc,vuelta_limpia		;4c63
	xor a			;4c65
	ld (0c187h),a		;4c66   ; 0xC187: la espera de la fase limpia
	inc a			;4c69   ; fase limpia
	ld (0c186h),a		;4c6a   ; 0xC186: 1: fase limpia
vuelta_limpia:
	ld a,(0c186h)		;4c6d   ; 0xC186: 1: fase limpia
	or a			;4c70
	jr z,vuelta_muerte		;4c71
	ld hl,0c187h		;4c73   ; 256 vueltas de espera
	inc (hl)			;4c76
	ld a,(hl)			;4c77
	or a			;4c78
	jp z,fase_limpia		;4c79   ; y el mensaje
vuelta_muerte:
	ld a,(0c1d2h)		;4c7c   ; 0xC1D2: 1: la nave ya ha estallado del todo
	or a			;4c7f
	jr z,L_4CD1		;4c80
	ld hl,0c1d4h		;4c82   ; 256 vueltas despues de estallar
	inc (hl)			;4c85
	ld a,(hl)			;4c86
	jr nz,L_4CD1		;4c87
	ld a,(0c18ch)		;4c89   ; en la demo, a los cinco mejores
	or a			;4c8c
	jr z,L_4C95		;4c8d
	call mejores_cinco		;4c8f
	jp titulo		;4c92
L_4C95:
	ld a,(0c1d0h)		;4c95   ; dos jugadores?
	or a			;4c98
	jr z,vuelta_un_jugador		;4c99
	ld de,0c188h		;4c9b   ; 0xC188: vidas del jugador 1
	call del_jugador		;4c9e
	dec (hl)			;4ca1   ; una vida menos
	jr nz,L_4CAB		;4ca2
	call fin_de_partida		;4ca4   ; sin vidas: GAME OVER
	xor a			;4ca7   ; y sigue el otro solo
	ld (0c1d0h),a		;4ca8   ; 0xC1D0: 1: dos jugadores
L_4CAB:
	ld a,(0c188h)		;4cab   ; las de los dos
	ld hl,0c189h		;4cae   ; 0xC189: vidas del jugador 2
	or (hl)			;4cb1
	jp z,titulo		;4cb2   ; ninguna: al titulo
	ld hl,0c1cfh		;4cb5   ; le toca al otro
	ld a,001h		;4cb8
	xor (hl)			;4cba
	ld (hl),a			;4cbb
	jp empieza_vida		;4cbc
vuelta_un_jugador:
	ld de,0c188h		;4cbf   ; 0xC188: vidas del jugador 1
	call del_jugador		;4cc2
	dec (hl)			;4cc5   ; una vida menos
	jr nz,vuelta_otra_vida		;4cc6
	call fin_de_partida		;4cc8   ; sin vidas: GAME OVER
	jp titulo		;4ccb   ; al titulo
vuelta_otra_vida:		; Sigue desde el punto de control
	jp empieza_vida		;4cce
L_4CD1:
	jp bucle		;4cd1
del_jugador:		; HL = DE + el jugador, y A lo que hay ahi
	ld hl,(0c1cfh)		;4cd4   ; 0xC1CF: el jugador que juega (0 o 1)
	ld h,000h		;4cd7
	add hl,de			;4cd9
	ld a,(hl)			;4cda
	ret			;4cdb
musica_fase:		; La musica de la fase, o la del final si el mapa ya se acabo
	ld a,(0c185h)		;4cdc   ; 0xC185: 1: el mapa se ha acabado
	or a			;4cdf
	jr nz,L_4CE6		;4ce0
	ld a,085h		;4ce2   ; la de la fase
	jr L_4CE8		;4ce4
L_4CE6:
	ld a,086h		;4ce6   ; la del final
L_4CE8:
	jp suena		;4ce8
sprites_fase:		; Los 26 sprites de la fase del jugador, desde el sprite 0x80
	ld de,03c00h		;4ceb   ; la tabla de sprites, desde el 0x80
	ld bc,(0c1cfh)		;4cee   ; 0xC1CF: el jugador que juega (0 o 1)
	ld b,000h		;4cf2
	ld hl,0c190h		;4cf4   ; su fase
	add hl,bc			;4cf7
	ld l,(hl)			;4cf8
	ld h,000h		;4cf9
	add hl,hl			;4cfb   ; dos bytes por fase
	ld bc,04d0ah		;4cfc   ; la tabla 0x4D0A
	add hl,bc			;4cff
	ld a,(hl)			;4d00
	inc hl			;4d01
	ld h,(hl)			;4d02
	ld l,a			;4d03
	ld bc,00340h		;4d04   ; 832 bytes: 26 sprites
	jp 0005ch		;4d07   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM

; ----------------------------------------------------------------------
; DATOS dibujos_fases: Los sprites de cada fase: 0x68E6, 0x6B06 y 0x6D66. Se
;   pisan: cada una copia 26 sprites aunque use menos, y la tercera se lleva
;   96 bytes de codigo detras de los dibujos
;   0x4d0a..0x4d10  (6 bytes)
DATA_dibujos_fases:
	defw 068e6h,06b06h,06d66h	; 4d0a  -> DATA_sprites_fase_1 DATA_sprites_fase_2 DATA_sprites_fase_3

; ======================================================================
; CODIGO 0x4d10..0x4d20  (16 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== FASE LIMPIA =====
; ----------------------------------------------------------------------
fase_limpia:		; El mensaje de la fase, letra a letra, y a la siguiente
	xor a			;4d10
	ld (0c185h),a		;4d11   ; 0xC185: 1: el mapa se ha acabado
	ld (0c186h),a		;4d14   ; 0xC186: 1: fase limpia
	call calla		;4d17   ; silencio
	call abre_ventana		;4d1a   ; la ventana
	call situa		;4d1d   ; fila 9, columna 4

; ----------------------------------------------------------------------
; DATOS pos_4d20: posicion: fila 9, columna 4
;   0x4d20..0x4d22  (2 bytes)
DATA_pos_4d20:
	defb 009h,004h	; 4d20

; ======================================================================
; CODIGO 0x4d22..0x4d25  (3 bytes)
; ======================================================================


	call texto_a_maquina		;4d22   ; CONGRATURATION

; ----------------------------------------------------------------------
; DATOS texto_4d25: texto: "CONGRATURATION//"
;   0x4d25..0x4d36  (17 bytes)
DATA_texto_4d25:
	defb 043h,04fh,04eh,047h,052h,041h,054h,055h,052h,041h,054h,049h,04fh,04eh,00dh,00dh	; 4d25  CONGRATURATION..
	defb 000h	; 4d35

; ======================================================================
; CODIGO 0x4d36..0x4d46  (16 bytes)
; ======================================================================


	call espera		;4d36   ; una espera
	ld de,0c190h		;4d39   ; la fase de antes
	call del_jugador		;4d3c
	inc (hl)			;4d3f   ; una mas
	or a			;4d40
	jr nz,$+96		;4d41   ; era la primera?
	call texto_a_maquina		;4d43   ; a por la segunda

; ----------------------------------------------------------------------
; DATOS texto_4d46: texto: " YOU CLEARED 1ST/    STAGE//  AND YOU MUST//
;   CHALLENGE NEXT//    STAGE/"
;   0x4d46..0x4d8e  (72 bytes)
DATA_texto_4d46:
	defb 020h,059h,04fh,055h,020h,043h,04ch,045h,041h,052h,045h,044h,020h,031h,053h,054h	; 4d46   YOU CLEARED 1ST
	defb 00dh,020h,020h,020h,020h,053h,054h,041h,047h,045h,00dh,00dh,020h,020h,041h,04eh	; 4d56  .    STAGE..  AN
	defb 044h,020h,059h,04fh,055h,020h,04dh,055h,053h,054h,00dh,00dh,020h,043h,048h,041h	; 4d66  D YOU MUST.. CHA
	defb 04ch,04ch,045h,04eh,047h,045h,020h,04eh,045h,058h,054h,00dh,00dh,020h,020h,020h	; 4d76  LLENGE NEXT..   
	defb 020h,053h,054h,041h,047h,045h,00dh,000h	; 4d86   STAGE..

; ======================================================================
; CODIGO 0x4d8e..0x4da8  (26 bytes)
; ======================================================================


	ld bc,09284h		;4d8e   ; el principio de la fase 2
	ld hl,(0c1cfh)		;4d91   ; 0xC1CF: el jugador que juega (0 o 1)
	ld h,000h		;4d94
	add hl,hl			;4d96   ; dos bytes por jugador
	ld de,0c17dh		;4d97   ; 0xC17D: donde se reanuda la fase el jugador 1
	add hl,de			;4d9a
	ld (hl),c			;4d9b
	inc hl			;4d9c
	ld (hl),b			;4d9d
	jp fase_limpia_sigue		;4d9e
fase_limpia_segunda:
	cp 001h		;4da1   ; era la segunda?
	jr nz,$+98		;4da3
	call texto_a_maquina		;4da5   ; a por la tercera

; ----------------------------------------------------------------------
; DATOS texto_4da8: texto: "  YOU ARE GOOD//    FIGHTER//  3RD STAGE IS//
;   COMMING SOON//   GOOD LUCK/"
;   0x4da8..0x4df3  (75 bytes)
DATA_texto_4da8:
	defb 020h,020h,059h,04fh,055h,020h,041h,052h,045h,020h,047h,04fh,04fh,044h,00dh,00dh	; 4da8    YOU ARE GOOD..
	defb 020h,020h,020h,020h,046h,049h,047h,048h,054h,045h,052h,00dh,00dh,020h,020h,033h	; 4db8      FIGHTER..  3
	defb 052h,044h,020h,053h,054h,041h,047h,045h,020h,049h,053h,00dh,00dh,020h,020h,043h	; 4dc8  RD STAGE IS..  C
	defb 04fh,04dh,04dh,049h,04eh,047h,020h,053h,04fh,04fh,04eh,00dh,00dh,020h,020h,020h	; 4dd8  OMMING SOON..   
	defb 047h,04fh,04fh,044h,020h,04ch,055h,043h,04bh,00dh,000h	; 4de8  GOOD LUCK..

; ======================================================================
; CODIGO 0x4df3..0x4e08  (21 bytes)
; ======================================================================


	ld bc,0a691h		;4df3   ; el principio de la fase 3
	ld hl,(0c1cfh)		;4df6   ; 0xC1CF: el jugador que juega (0 o 1)
	ld h,000h		;4df9
	add hl,hl			;4dfb   ; dos bytes por jugador
	ld de,0c17dh		;4dfc   ; 0xC17D: donde se reanuda la fase el jugador 1
	add hl,de			;4dff
	ld (hl),c			;4e00
	inc hl			;4e01
	ld (hl),b			;4e02
	jr $+107		;4e03
fase_limpia_tercera:		; Tras la tercera, la primera otra vez con una ronda mas
	call texto_a_maquina		;4e05

; ----------------------------------------------------------------------
; DATOS texto_4e08: texto: "YOU ARE THE MOST/ GRATEST FIGHTER/AND YOU MUST//
;   CHALLENGE 1ST// STAGE AGAIN/"
;   0x4e08..0x4e56  (78 bytes)
DATA_texto_4e08:
	defb 059h,04fh,055h,020h,041h,052h,045h,020h,054h,048h,045h,020h,04dh,04fh,053h,054h	; 4e08  YOU ARE THE MOST
	defb 00dh,020h,047h,052h,041h,054h,045h,053h,054h,020h,046h,049h,047h,048h,054h,045h	; 4e18  . GRATEST FIGHTE
	defb 052h,00dh,041h,04eh,044h,020h,059h,04fh,055h,020h,04dh,055h,053h,054h,00dh,00dh	; 4e28  R.AND YOU MUST..
	defb 020h,043h,048h,041h,04ch,04ch,045h,04eh,047h,045h,020h,031h,053h,054h,00dh,00dh	; 4e38   CHALLENGE 1ST..
	defb 020h,053h,054h,041h,047h,045h,020h,041h,047h,041h,049h,04eh,00dh,000h	; 4e48   STAGE AGAIN..

; ======================================================================
; CODIGO 0x4e56..0x4e91  (59 bytes)
; ======================================================================


	ld (hl),000h		;4e56   ; la fase, a cero
	inc hl			;4e58
	inc hl			;4e59
	inc (hl)			;4e5a   ; la ronda, una mas: solo se ensena, no cambia nada
	ld bc,0824ch		;4e5b   ; el principio de la fase 1
	ld hl,(0c1cfh)		;4e5e   ; 0xC1CF: el jugador que juega (0 o 1)
	ld h,000h		;4e61
	add hl,hl			;4e63   ; dos bytes por jugador
	ld de,0c17dh		;4e64   ; 0xC17D: donde se reanuda la fase el jugador 1
	add hl,de			;4e67
	ld (hl),c			;4e68
	inc hl			;4e69
	ld (hl),b			;4e6a
	jp empieza_fase		;4e6b   ; monta la pantalla desde cero
fase_limpia_sigue:
	call ronda_y_fase		;4e6e   ; la ronda y la fase, a la derecha
	call sprites_fase		;4e71   ; los sprites de la fase nueva
	ld b,040h		;4e74   ; 64 esperas
fase_limpia_espera:
	push bc			;4e76
	call espera		;4e77
	pop bc			;4e7a
	djnz fase_limpia_espera		;4e7b
	call cierra_ventana		;4e7d   ; quita la ventana
	jp empieza_musica		;4e80   ; sigue el mapa donde estaba: la fase nueva va detras
ronda_del_jugador:		; Sin llamar: la ronda del jugador que juega
	push de			;4e83
	push hl			;4e84
	ld de,0c192h		;4e85   ; 0xC192: ronda del jugador 1
	call del_jugador		;4e88
	pop hl			;4e8b
	pop de			;4e8c
	ret			;4e8d
ronda_y_fase:		; Escribe ROUND y STAGE con sus numeros
	call situa		;4e8e   ; fila 12, columna 23

; ----------------------------------------------------------------------
; DATOS pos_4e91: posicion: fila 12, columna 23
;   0x4e91..0x4e93  (2 bytes)
DATA_pos_4e91:
	defb 00ch,017h	; 4e91

; ======================================================================
; CODIGO 0x4e93..0x4e96  (3 bytes)
; ======================================================================


	call texto		;4e93   ; escribe "ROUND"

; ----------------------------------------------------------------------
; DATOS texto_4e96: texto: "ROUND "
;   0x4e96..0x4e9d  (7 bytes)
DATA_texto_4e96:
	defb 052h,04fh,055h,04eh,044h,020h,000h	; 4e96

; ======================================================================
; CODIGO 0x4e9d..0x4eb5  (24 bytes)
; ======================================================================


	ld hl,(0c1cfh)		;4e9d   ; 0xC1CF: el jugador que juega (0 o 1)
	ld h,000h		;4ea0
	push hl			;4ea2
	ld de,0c192h		;4ea3   ; 0xC192: ronda del jugador 1
	add hl,de			;4ea6
	call a_dos_cifras		;4ea7   ; la ronda, en dos cifras
	ld hl,0c1cah		;4eaa   ; 0xC1CA: las cifras de un numero
	ld b,002h		;4ead
	call escribe_numero		;4eaf
	call situa		;4eb2   ; fila 14, columna 23

; ----------------------------------------------------------------------
; DATOS pos_4eb5: posicion: fila 14, columna 23
;   0x4eb5..0x4eb7  (2 bytes)
DATA_pos_4eb5:
	defb 00eh,017h	; 4eb5

; ======================================================================
; CODIGO 0x4eb7..0x4eba  (3 bytes)
; ======================================================================


	call texto		;4eb7   ; escribe "STAGE"

; ----------------------------------------------------------------------
; DATOS texto_4eba: texto: "STAGE  "
;   0x4eba..0x4ec2  (8 bytes)
DATA_texto_4eba:
	defb 053h,054h,041h,047h,045h,020h,020h,000h	; 4eba  STAGE  .

; ======================================================================
; CODIGO 0x4ec2..0x4f23  (97 bytes)
; ======================================================================


	pop hl			;4ec2
	ld de,0c190h		;4ec3   ; 0xC190: fase del jugador 1 (0-2)
	add hl,de			;4ec6
	ld a,(hl)			;4ec7
	inc a			;4ec8   ; la fase, de 1 a 3
	call cifra_hex		;4ec9
	ret			;4ecc
queda_alguien:		; Cuenta los objetivos de tierra enteros y los enemigos del aire; acarreo si no queda ninguno, y C cuantos
	ld hl,0c1f7h		;4ecd   ; 0xC1F7: los 19 objetivos de tierra, 8 bytes cada uno
	ld c,000h		;4ed0
	ld b,013h		;4ed2   ; 19 fichas de tierra
L_4ED4:
	ld a,(hl)			;4ed4   ; vacia?
	or a			;4ed5
	jr z,L_4EDD		;4ed6
	cp 0feh		;4ed8   ; 0xFE: destruido
	jr z,L_4EDD		;4eda
	inc c			;4edc
L_4EDD:
	ld de,00008h		;4edd   ; la ficha siguiente
	add hl,de			;4ee0
	djnz L_4ED4		;4ee1
	ld hl,0c28fh		;4ee3   ; 0xC28F: los 16 enemigos del aire, 8 bytes cada uno
	ld b,010h		;4ee6   ; 16 fichas del aire
L_4EE8:
	ld a,(hl)			;4ee8
	or a			;4ee9
	jr z,L_4EED		;4eea
	inc c			;4eec
L_4EED:
	ld de,00008h		;4eed
	add hl,de			;4ef0
	djnz L_4EE8		;4ef1
	ld a,c			;4ef3   ; cuantos son
	or a			;4ef4
	jr nz,L_4EF9		;4ef5
	scf			;4ef7   ; ninguno
	ret			;4ef8
L_4EF9:
	or a			;4ef9
	ret			;4efa
tiempo_parado:		; Con el premio 3, ocho tics de 48 vueltas: 384 vueltas sin que nadie se mueva
	ld a,(0c179h)		;4efb   ; 0xC179: el ultimo premio cogido; 3 es el tiempo parado
	cp 003h		;4efe   ; el tiempo esta parado?
	jr nz,L_4F22		;4f00
	ld hl,0c177h		;4f02   ; 0xC177: lo que falta para el siguiente tic del tiempo parado
	ld a,(hl)			;4f05
	or a			;4f06
	jr z,L_4F0B		;4f07
	dec a			;4f09
	ld (hl),a			;4f0a
L_4F0B:
	or a			;4f0b
	jr nz,L_4F22		;4f0c
	ld (hl),030h		;4f0e   ; 48 vueltas
	ld hl,0c178h		;4f10   ; 0xC178: los tics del tiempo parado
	inc (hl)			;4f13
	ld a,(hl)			;4f14
	cp 008h		;4f15   ; ocho tics
	jr nz,L_4F1D		;4f17
	xor a			;4f19
	ld (0c179h),a		;4f1a   ; se acabo
L_4F1D:
	ld a,002h		;4f1d   ; el tic del reloj
	call suena		;4f1f
L_4F22:
	ret			;4f22

; ----------------------------------------------------------------------
; DATOS mejores: Los cinco mejores de fabrica: NAMCOT con 500.000, 400.000,
;   300.000, 200.000 y 100.000 puntos
;   0x4f23..0x4f55  (50 bytes)
DATA_mejores:
	defb 04eh,041h,04dh,043h,04fh,054h,020h,020h	; 4f23  NAMCOT  
	defb 088h,013h	; 4f2b
	defb 04eh,041h,04dh,043h,04fh,054h,020h,020h	; 4f2d  NAMCOT  
	defb 0a0h,00fh	; 4f35
	defb 04eh,041h,04dh,043h,04fh,054h,020h,020h	; 4f37  NAMCOT  
	defb 0b8h,00bh	; 4f3f
	defb 04eh,041h,04dh,043h,04fh,054h,020h,020h	; 4f41  NAMCOT  
	defb 0d0h,007h	; 4f49
	defb 04eh,041h,04dh,043h,04fh,054h,020h,020h	; 4f4b  NAMCOT  
	defb 0e8h,003h	; 4f53

; ======================================================================
; CODIGO 0x4f55..0x4f69  (20 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== GAME OVER Y LOS CINCO MEJORES =====
; ----------------------------------------------------------------------
fin_de_partida:		; GAME OVER, con la entrada del nombre si toca
	ld a,(0c18ch)		;4f55   ; 0xC18C: 1: es la demo
	or a			;4f58   ; en la demo no
	jr nz,$+34		;4f59
	call entra_en_mejores		;4f5b   ; entra en los cinco mejores?
	call limpia_pantalla		;4f5e
	ld a,082h		;4f61   ; la musica de GAME OVER
	call suena		;4f63
	call situa		;4f66   ; fila 13, columna 11

; ----------------------------------------------------------------------
; DATOS pos_4f69: posicion: fila 13, columna 11
;   0x4f69..0x4f6b  (2 bytes)
DATA_pos_4f69:
	defb 00dh,00bh	; 4f69

; ======================================================================
; CODIGO 0x4f6b..0x4f6e  (3 bytes)
; ======================================================================


	call texto		;4f6b   ; escribe "GAME OVER"

; ----------------------------------------------------------------------
; DATOS texto_4f6e: texto: "GAME OVER"
;   0x4f6e..0x4f78  (10 bytes)
DATA_texto_4f6e:
	defb 047h,041h,04dh,045h,020h,04fh,056h,045h,052h,000h	; 4f6e  GAME OVER.

; ======================================================================
; CODIGO 0x4f78..0x4fe6  (110 bytes)
; ======================================================================


	jp espera_musica		;4f78   ; hasta que acabe
L_4F7B:
	ret			;4f7b
entra_en_mejores:		; Busca el puesto de los puntos, baja a los de detras y pide el nombre
	ld hl,(0c1cfh)		;4f7c   ; 0xC1CF: el jugador que juega (0 o 1)
	ld h,000h		;4f7f   ; el jugador
	add hl,hl			;4f81   ; dos bytes por jugador
	ld de,0c1c6h		;4f82   ; 0xC1C6: los puntos del jugador 1, en centenas
	add hl,de			;4f85
	ld e,(hl)			;4f86   ; DE = sus puntos
	inc hl			;4f87
	ld d,(hl)			;4f88
	ld hl,0c19ch		;4f89   ; 0xC19C: los puntos del 1.o
	ld b,005h		;4f8c   ; cinco puestos
entra_en_mejores_puesto:
	push bc			;4f8e
	push hl			;4f8f
	ld a,(hl)			;4f90   ; los puntos del puesto
	inc hl			;4f91
	ld h,(hl)			;4f92
	ld l,a			;4f93
	or a			;4f94   ; los de ahora son mas?
	sbc hl,de		;4f95
	jr nc,L_4F9D		;4f97
	pop hl			;4f99
	pop bc			;4f9a
	jr entra_en_mejores_mete		;4f9b
L_4F9D:
	pop hl			;4f9d
	ld bc,0000ah		;4f9e   ; 10 bytes por puesto
	add hl,bc			;4fa1
	pop bc			;4fa2
	djnz entra_en_mejores_puesto		;4fa3
	ret			;4fa5   ; no entra
entra_en_mejores_mete:
	push hl			;4fa6
	ld a,b			;4fa7   ; el puesto, de 5 a 1
	ld (0c17bh),a		;4fa8   ; 0xC17B: el puesto en los cinco mejores (5 el primero, 0 ninguno)
	push hl			;4fab
	push de			;4fac
	ld de,0fff8h		;4fad   ; el nombre va 8 bytes antes
	add hl,de			;4fb0
	push hl			;4fb1
	dec b			;4fb2   ; el quinto no empuja a nadie
	jr z,L_4FC8		;4fb3
	ld h,000h		;4fb5
	ld l,b			;4fb7
	ld d,h			;4fb8   ; por 10 los que hay detras
	ld e,l			;4fb9
	add hl,hl			;4fba
	add hl,hl			;4fbb
	add hl,de			;4fbc
	add hl,hl			;4fbd
	ld b,h			;4fbe
	ld c,l			;4fbf
	ld hl,0c1bbh		;4fc0   ; 0xC1BB: el final del 4.o
	ld de,0c1c5h		;4fc3   ; 0xC1C5: el final del 5.o
	lddr		;4fc6   ; un puesto mas abajo
L_4FC8:
	pop hl			;4fc8
	ld d,h			;4fc9
	ld e,l			;4fca
	inc de			;4fcb
	ld (hl),020h		;4fcc   ; el nombre, en blanco
	ld bc,00007h		;4fce   ; 8 letras
	ldir		;4fd1
	pop de			;4fd3
	pop hl			;4fd4
	ld (hl),e			;4fd5   ; y sus puntos
	inc hl			;4fd6
	ld (hl),d			;4fd7
	call apaga		;4fd8
	call limpia_pantalla		;4fdb
	ld a,081h		;4fde   ; la musica del nombre
	call suena		;4fe0
	call rotulo_grande		;4fe3   ; "INPUT YOUR NAME" en letra grande

; ----------------------------------------------------------------------
; DATOS rotulo_4fe6: fila 3, columna 8, color 90, desde el caracter 00: "INPUT
;   YOUR NAME"
;   0x4fe6..0x4ffa  (20 bytes)
DATA_rotulo_4fe6:
	defb 003h,008h,090h,000h,049h,04eh,050h,055h,054h,020h,059h,04fh,055h,052h,020h,04eh	; 4fe6  ....INPUT YOUR N
	defb 041h,04dh,045h,000h	; 4ff6

; ======================================================================
; CODIGO 0x4ffa..0x4ffd  (3 bytes)
; ======================================================================


	call rotulo_grande		;4ffa   ; "SCORE" en letra grande

; ----------------------------------------------------------------------
; DATOS rotulo_4ffd: fila 5, columna 8, color 50, desde el caracter 0F:
;   "SCORE"
;   0x4ffd..0x5007  (10 bytes)
DATA_rotulo_4ffd:
	defb 005h,008h,050h,00fh,053h,043h,04fh,052h,045h,000h	; 4ffd  ..P.SCORE.

; ======================================================================
; CODIGO 0x5007..0x500a  (3 bytes)
; ======================================================================


	call rotulo_grande		;5007   ; "NAME" en letra grande

; ----------------------------------------------------------------------
; DATOS rotulo_500a: fila 5, columna 20, color 50, desde el caracter 14:
;   "NAME"
;   0x500a..0x5013  (9 bytes)
DATA_rotulo_500a:
	defb 005h,014h,050h,014h,04eh,041h,04dh,045h,000h	; 500a  ..P.NAME.

; ======================================================================
; CODIGO 0x5013..0x5019  (6 bytes)
; ======================================================================


	call escribe_mejores		;5013   ; los cinco mejores debajo
	call texto_crudo_en		;5016

; ----------------------------------------------------------------------
; DATOS caracteres_5019: caracteres en fila 6, columna 7
;   0x5019..0x5023  (10 bytes)
DATA_caracteres_5019:
	defb 006h,007h,03ch,03dh,03eh,03fh,040h,041h,042h,000h	; 5019  ..<=>?@AB.

; ======================================================================
; CODIGO 0x5023..0x502e  (11 bytes)
; ======================================================================


	call enciende		;5023
	pop hl			;5026
	ld bc,0fff8h		;5027
	add hl,bc			;502a
	call situa		;502b   ; el nombre va aqui

; ----------------------------------------------------------------------
; DATOS pos_502e: posicion: fila 6, columna 18
;   0x502e..0x5030  (2 bytes)
DATA_pos_502e:
	defb 006h,012h	; 502e

; ======================================================================
; CODIGO 0x5030..0x50b3  (131 bytes)
; ======================================================================


	ld de,(0c085h)		;5030   ; E columna, D fila
	ld c,043h		;5034   ; C = el caracter de la primera letra
	xor a			;5036
	ld (0c083h),a		;5037   ; 0xC083: el parpadeo de la letra que se elige
	dec a			;503a   ; solo al pulsar
	ld (0c0c5h),a		;503b   ; 0xC0C5: que bits del mando solo valen al pulsar
	ld b,008h		;503e   ; ocho letras
elige_letra:
	push bc			;5040
	ld (hl),041h		;5041   ; empieza en la A
elige_letra_espera:
	ld a,(0c083h)		;5043   ; 0xC083: el parpadeo de la letra que se elige
	inc a			;5046
	ld (0c083h),a		;5047   ; 0xC083: el parpadeo de la letra que se elige
	bit 6,a		;504a   ; parpadea cada 64 vueltas
	jr nz,elige_letra_apagada		;504c
	ld a,080h		;504e   ; rojo
	jr L_5053		;5050
elige_letra_apagada:
	xor a			;5052
L_5053:
	ld (0c084h),a		;5053   ; 0xC084: el color de la letra grande
	ld a,(hl)			;5056
	ld (0c085h),de		;5057   ; 0xC085: la fila donde se escribe
	ld b,c			;505b
	call letra_grande		;505c
	call lee_mando		;505f   ; el mando
	bit 0,a		;5062   ; izquierda
	jr nz,elige_letra_atras		;5064
	bit 2,a		;5066   ; derecha
	jr nz,elige_letra_adelante		;5068
	bit 4,a		;506a   ; disparo: la acepta
	jr z,elige_letra_espera		;506c
	ld a,080h		;506e   ; se queda en rojo
	ld (0c084h),a		;5070   ; 0xC084: el color de la letra grande
	ld a,(hl)			;5073
	ld (0c085h),de		;5074   ; 0xC085: la fila donde se escribe
	ld b,c			;5078
	call letra_grande		;5079
	inc hl			;507c   ; la letra siguiente
	inc d			;507d
	call espera		;507e   ; una espera
	pop bc			;5081
	inc c			;5082
	djnz elige_letra		;5083
	jp calla		;5085   ; silencio
elige_letra_atras:		; Una letra atras; se saltan los codigos 0x3A-0x3F
	ld a,(hl)			;5088
	cp 040h		;5089   ; delante de la @ va el 9
	jr nz,L_508F		;508b
	ld a,03ah		;508d
L_508F:
	cp 030h		;508f   ; delante del 0 va el ultimo
	jr nz,L_5095		;5091
	ld a,060h		;5093
L_5095:
	dec a			;5095
	ld (hl),a			;5096
	jr elige_letra_espera		;5097
elige_letra_adelante:
	ld a,(hl)			;5099
	cp 05fh		;509a   ; detras del ultimo va el 0
	jr nz,L_50A0		;509c
	ld a,02fh		;509e
L_50A0:
	cp 039h		;50a0   ; detras del 9 va la @
	jr nz,L_50A6		;50a2
	ld a,03fh		;50a4
L_50A6:
	inc a			;50a6
	ld (hl),a			;50a7
	jr elige_letra_espera		;50a8
mejores_cinco:		; La pantalla de los cinco mejores, sin puesto marcado
	call apaga		;50aa
	call limpia_pantalla		;50ad
	call rotulo_grande		;50b0   ; SCORE BEST 5

; ----------------------------------------------------------------------
; DATOS rotulo_50b3: fila 3, columna 10, color 90, desde el caracter 00:
;   "SCORE BEST 5"
;   0x50b3..0x50c4  (17 bytes)
DATA_rotulo_50b3:
	defb 003h,00ah,090h,000h,053h,043h,04fh,052h,045h,020h,042h,045h,053h,054h,020h,035h	; 50b3  ....SCORE BEST 5
	defb 000h	; 50c3

; ======================================================================
; CODIGO 0x50c4..0x50d4  (16 bytes)
; ======================================================================


	xor a			;50c4   ; ningun puesto en color
	ld (0c17bh),a		;50c5   ; 0xC17B: el puesto en los cinco mejores (5 el primero, 0 ninguno)
	call escribe_mejores		;50c8
	call enciende		;50cb
	jp espera_o_tecla		;50ce   ; espera un rato o una tecla
escribe_mejores:		; SCORE y NAME, y los cinco puestos; el que acaba de entrar, en letra grande de color
	call rotulo_grande		;50d1   ; "SCORE" en letra grande

; ----------------------------------------------------------------------
; DATOS rotulo_50d4: fila 9, columna 10, color B0, desde el caracter 30:
;   "SCORE"
;   0x50d4..0x50de  (10 bytes)
DATA_rotulo_50d4:
	defb 009h,00ah,0b0h,030h,053h,043h,04fh,052h,045h,000h	; 50d4  ...0SCORE.

; ======================================================================
; CODIGO 0x50de..0x50e1  (3 bytes)
; ======================================================================


	call rotulo_grande		;50de   ; "NAME" en letra grande

; ----------------------------------------------------------------------
; DATOS rotulo_50e1: fila 9, columna 22, color B0, desde el caracter 35:
;   "NAME"
;   0x50e1..0x50ea  (9 bytes)
DATA_rotulo_50e1:
	defb 009h,016h,0b0h,035h,04eh,041h,04dh,045h,000h	; 50e1  ...5NAME.

; ======================================================================
; CODIGO 0x50ea..0x50fa  (16 bytes)
; ======================================================================


	ld hl,0c19ch		;50ea   ; los puntos del 1.o
	call a_cinco_cifras		;50ed
	ld a,(0c17bh)		;50f0   ; 0xC17B: el puesto en los cinco mejores (5 el primero, 0 ninguno)
	cp 005h		;50f3   ; es el que acaba de entrar?
	jr nz,$+34		;50f5
	call rotulo_grande		;50f7   ; "1ST" en letra grande

; ----------------------------------------------------------------------
; DATOS rotulo_50fa: fila 11, columna 4, color 80, desde el caracter 39: "1ST"
;   0x50fa..0x5102  (8 bytes)
DATA_rotulo_50fa:
	defb 00bh,004h,080h,039h,031h,053h,054h,000h	; 50fa  ...91ST.

; ======================================================================
; CODIGO 0x5102..0x5105  (3 bytes)
; ======================================================================


	call situa		;5102   ; fila 11, columna 9

; ----------------------------------------------------------------------
; DATOS pos_5105: posicion: fila 11, columna 9
;   0x5105..0x5107  (2 bytes)
DATA_pos_5105:
	defb 00bh,009h	; 5105

; ======================================================================
; CODIGO 0x5107..0x510d  (6 bytes)
; ======================================================================


	call puntos_grandes		;5107   ; sus puntos, en grande
	call situa		;510a   ; fila 11, columna 20

; ----------------------------------------------------------------------
; DATOS pos_510d: posicion: fila 11, columna 20
;   0x510d..0x510f  (2 bytes)
DATA_pos_510d:
	defb 00bh,014h	; 510d

; ======================================================================
; CODIGO 0x510f..0x511a  (11 bytes)
; ======================================================================


	ld hl,0c194h		;510f   ; 0xC194: los cinco mejores: 8 letras y 2 bytes de puntos
	call nombre_grande		;5112   ; y su nombre
	jr $+35		;5115
L_5117:
	call situa		;5117   ; fila 11, columna 4

; ----------------------------------------------------------------------
; DATOS pos_511a: posicion: fila 11, columna 4
;   0x511a..0x511c  (2 bytes)
DATA_pos_511a:
	defb 00bh,004h	; 511a

; ======================================================================
; CODIGO 0x511c..0x511f  (3 bytes)
; ======================================================================


	call texto		;511c   ; escribe "1ST"

; ----------------------------------------------------------------------
; DATOS texto_511f: texto: "1ST"
;   0x511f..0x5123  (4 bytes)
DATA_texto_511f:
	defb 031h,053h,054h,000h	; 511f

; ======================================================================
; CODIGO 0x5123..0x5126  (3 bytes)
; ======================================================================


	call situa		;5123   ; fila 11, columna 9

; ----------------------------------------------------------------------
; DATOS pos_5126: posicion: fila 11, columna 9
;   0x5126..0x5128  (2 bytes)
DATA_pos_5126:
	defb 00bh,009h	; 5126

; ======================================================================
; CODIGO 0x5128..0x512e  (6 bytes)
; ======================================================================


	call escribe_cifras		;5128   ; los puntos
	call situa		;512b   ; fila 11, columna 20

; ----------------------------------------------------------------------
; DATOS pos_512e: posicion: fila 11, columna 20
;   0x512e..0x5130  (2 bytes)
DATA_pos_512e:
	defb 00bh,014h	; 512e

; ======================================================================
; CODIGO 0x5130..0x5148  (24 bytes)
; ======================================================================


	ld hl,0c194h		;5130   ; 0xC194: los cinco mejores: 8 letras y 2 bytes de puntos
	ld b,008h		;5133   ; ocho letras
	call escribe_numero		;5135
L_5138:
	ld hl,0c1a6h		;5138   ; 0xC1A6: los puntos del 2.o
	call a_cinco_cifras		;513b
	ld a,(0c17bh)		;513e   ; 0xC17B: el puesto en los cinco mejores (5 el primero, 0 ninguno)
	cp 004h		;5141   ; el 2.o acaba de entrar?
	jr nz,$+34		;5143
	call rotulo_grande		;5145   ; "2ND" en letra grande

; ----------------------------------------------------------------------
; DATOS rotulo_5148: fila 13, columna 4, color 80, desde el caracter 39: "2ND"
;   0x5148..0x5150  (8 bytes)
DATA_rotulo_5148:
	defb 00dh,004h,080h,039h,032h,04eh,044h,000h	; 5148  ...92ND.

; ======================================================================
; CODIGO 0x5150..0x5153  (3 bytes)
; ======================================================================


	call situa		;5150   ; fila 13, columna 9

; ----------------------------------------------------------------------
; DATOS pos_5153: posicion: fila 13, columna 9
;   0x5153..0x5155  (2 bytes)
DATA_pos_5153:
	defb 00dh,009h	; 5153

; ======================================================================
; CODIGO 0x5155..0x515b  (6 bytes)
; ======================================================================


	call puntos_grandes		;5155
	call situa		;5158   ; fila 13, columna 20

; ----------------------------------------------------------------------
; DATOS pos_515b: posicion: fila 13, columna 20
;   0x515b..0x515d  (2 bytes)
DATA_pos_515b:
	defb 00dh,014h	; 515b

; ======================================================================
; CODIGO 0x515d..0x5168  (11 bytes)
; ======================================================================


	ld hl,0c19eh		;515d   ; 0xC19E: el nombre del 2.o
	call nombre_grande		;5160
	jr $+35		;5163
L_5165:
	call situa		;5165   ; fila 13, columna 4

; ----------------------------------------------------------------------
; DATOS pos_5168: posicion: fila 13, columna 4
;   0x5168..0x516a  (2 bytes)
DATA_pos_5168:
	defb 00dh,004h	; 5168

; ======================================================================
; CODIGO 0x516a..0x516d  (3 bytes)
; ======================================================================


	call texto		;516a   ; escribe "2ND"

; ----------------------------------------------------------------------
; DATOS texto_516d: texto: "2ND"
;   0x516d..0x5171  (4 bytes)
DATA_texto_516d:
	defb 032h,04eh,044h,000h	; 516d

; ======================================================================
; CODIGO 0x5171..0x5174  (3 bytes)
; ======================================================================


	call situa		;5171   ; fila 13, columna 9

; ----------------------------------------------------------------------
; DATOS pos_5174: posicion: fila 13, columna 9
;   0x5174..0x5176  (2 bytes)
DATA_pos_5174:
	defb 00dh,009h	; 5174

; ======================================================================
; CODIGO 0x5176..0x517c  (6 bytes)
; ======================================================================


	call escribe_cifras		;5176
	call situa		;5179   ; fila 13, columna 20

; ----------------------------------------------------------------------
; DATOS pos_517c: posicion: fila 13, columna 20
;   0x517c..0x517e  (2 bytes)
DATA_pos_517c:
	defb 00dh,014h	; 517c

; ======================================================================
; CODIGO 0x517e..0x5196  (24 bytes)
; ======================================================================


	ld hl,0c19eh		;517e   ; 0xC19E: el nombre del 2.o
	ld b,008h		;5181   ; ocho letras
	call escribe_numero		;5183
L_5186:
	ld hl,0c1b0h		;5186   ; 0xC1B0: los puntos del 3.o
	call a_cinco_cifras		;5189
	ld a,(0c17bh)		;518c   ; 0xC17B: el puesto en los cinco mejores (5 el primero, 0 ninguno)
	cp 003h		;518f   ; el 3.o acaba de entrar?
	jr nz,$+34		;5191
	call rotulo_grande		;5193   ; "3RD" en letra grande

; ----------------------------------------------------------------------
; DATOS rotulo_5196: fila 15, columna 4, color 80, desde el caracter 39: "3RD"
;   0x5196..0x519e  (8 bytes)
DATA_rotulo_5196:
	defb 00fh,004h,080h,039h,033h,052h,044h,000h	; 5196  ...93RD.

; ======================================================================
; CODIGO 0x519e..0x51a1  (3 bytes)
; ======================================================================


	call situa		;519e   ; fila 15, columna 9

; ----------------------------------------------------------------------
; DATOS pos_51a1: posicion: fila 15, columna 9
;   0x51a1..0x51a3  (2 bytes)
DATA_pos_51a1:
	defb 00fh,009h	; 51a1

; ======================================================================
; CODIGO 0x51a3..0x51a9  (6 bytes)
; ======================================================================


	call puntos_grandes		;51a3
	call situa		;51a6   ; fila 15, columna 20

; ----------------------------------------------------------------------
; DATOS pos_51a9: posicion: fila 15, columna 20
;   0x51a9..0x51ab  (2 bytes)
DATA_pos_51a9:
	defb 00fh,014h	; 51a9

; ======================================================================
; CODIGO 0x51ab..0x51b6  (11 bytes)
; ======================================================================


	ld hl,0c1a8h		;51ab   ; 0xC1A8: el nombre del 3.o
	call nombre_grande		;51ae
	jr $+35		;51b1
L_51B3:
	call situa		;51b3   ; fila 15, columna 4

; ----------------------------------------------------------------------
; DATOS pos_51b6: posicion: fila 15, columna 4
;   0x51b6..0x51b8  (2 bytes)
DATA_pos_51b6:
	defb 00fh,004h	; 51b6

; ======================================================================
; CODIGO 0x51b8..0x51bb  (3 bytes)
; ======================================================================


	call texto		;51b8   ; escribe "3RD"

; ----------------------------------------------------------------------
; DATOS texto_51bb: texto: "3RD"
;   0x51bb..0x51bf  (4 bytes)
DATA_texto_51bb:
	defb 033h,052h,044h,000h	; 51bb

; ======================================================================
; CODIGO 0x51bf..0x51c2  (3 bytes)
; ======================================================================


	call situa		;51bf   ; fila 15, columna 9

; ----------------------------------------------------------------------
; DATOS pos_51c2: posicion: fila 15, columna 9
;   0x51c2..0x51c4  (2 bytes)
DATA_pos_51c2:
	defb 00fh,009h	; 51c2

; ======================================================================
; CODIGO 0x51c4..0x51ca  (6 bytes)
; ======================================================================


	call escribe_cifras		;51c4
	call situa		;51c7   ; fila 15, columna 20

; ----------------------------------------------------------------------
; DATOS pos_51ca: posicion: fila 15, columna 20
;   0x51ca..0x51cc  (2 bytes)
DATA_pos_51ca:
	defb 00fh,014h	; 51ca

; ======================================================================
; CODIGO 0x51cc..0x51e4  (24 bytes)
; ======================================================================


	ld hl,0c1a8h		;51cc   ; 0xC1A8: el nombre del 3.o
	ld b,008h		;51cf   ; ocho letras
	call escribe_numero		;51d1
L_51D4:
	ld hl,0c1bah		;51d4   ; 0xC1BA: los puntos del 4.o
	call a_cinco_cifras		;51d7
	ld a,(0c17bh)		;51da   ; 0xC17B: el puesto en los cinco mejores (5 el primero, 0 ninguno)
	cp 002h		;51dd   ; el 4.o acaba de entrar?
	jr nz,$+34		;51df
	call rotulo_grande		;51e1   ; "4TH" en letra grande

; ----------------------------------------------------------------------
; DATOS rotulo_51e4: fila 17, columna 4, color 80, desde el caracter 39: "4TH"
;   0x51e4..0x51ec  (8 bytes)
DATA_rotulo_51e4:
	defb 011h,004h,080h,039h,034h,054h,048h,000h	; 51e4  ...94TH.

; ======================================================================
; CODIGO 0x51ec..0x51ef  (3 bytes)
; ======================================================================


	call situa		;51ec   ; fila 17, columna 9

; ----------------------------------------------------------------------
; DATOS pos_51ef: posicion: fila 17, columna 9
;   0x51ef..0x51f1  (2 bytes)
DATA_pos_51ef:
	defb 011h,009h	; 51ef

; ======================================================================
; CODIGO 0x51f1..0x51f7  (6 bytes)
; ======================================================================


	call puntos_grandes		;51f1
	call situa		;51f4   ; fila 17, columna 20

; ----------------------------------------------------------------------
; DATOS pos_51f7: posicion: fila 17, columna 20
;   0x51f7..0x51f9  (2 bytes)
DATA_pos_51f7:
	defb 011h,014h	; 51f7

; ======================================================================
; CODIGO 0x51f9..0x5204  (11 bytes)
; ======================================================================


	ld hl,0c1b2h		;51f9   ; 0xC1B2: el nombre del 4.o
	call nombre_grande		;51fc
	jr $+35		;51ff
L_5201:
	call situa		;5201   ; fila 17, columna 4

; ----------------------------------------------------------------------
; DATOS pos_5204: posicion: fila 17, columna 4
;   0x5204..0x5206  (2 bytes)
DATA_pos_5204:
	defb 011h,004h	; 5204

; ======================================================================
; CODIGO 0x5206..0x5209  (3 bytes)
; ======================================================================


	call texto		;5206   ; escribe "4TH"

; ----------------------------------------------------------------------
; DATOS texto_5209: texto: "4TH"
;   0x5209..0x520d  (4 bytes)
DATA_texto_5209:
	defb 034h,054h,048h,000h	; 5209

; ======================================================================
; CODIGO 0x520d..0x5210  (3 bytes)
; ======================================================================


	call situa		;520d   ; fila 17, columna 9

; ----------------------------------------------------------------------
; DATOS pos_5210: posicion: fila 17, columna 9
;   0x5210..0x5212  (2 bytes)
DATA_pos_5210:
	defb 011h,009h	; 5210

; ======================================================================
; CODIGO 0x5212..0x5218  (6 bytes)
; ======================================================================


	call escribe_cifras		;5212
	call situa		;5215   ; fila 17, columna 20

; ----------------------------------------------------------------------
; DATOS pos_5218: posicion: fila 17, columna 20
;   0x5218..0x521a  (2 bytes)
DATA_pos_5218:
	defb 011h,014h	; 5218

; ======================================================================
; CODIGO 0x521a..0x5232  (24 bytes)
; ======================================================================


	ld hl,0c1b2h		;521a   ; 0xC1B2: el nombre del 4.o
	ld b,008h		;521d   ; ocho letras
	call escribe_numero		;521f
L_5222:
	ld hl,0c1c4h		;5222   ; 0xC1C4: los puntos del 5.o
	call a_cinco_cifras		;5225
	ld a,(0c17bh)		;5228   ; 0xC17B: el puesto en los cinco mejores (5 el primero, 0 ninguno)
	cp 001h		;522b   ; el 5.o acaba de entrar?
	jr nz,$+32		;522d
	call rotulo_grande		;522f   ; "5TH" en letra grande

; ----------------------------------------------------------------------
; DATOS rotulo_5232: fila 19, columna 4, color 80, desde el caracter 39: "5TH"
;   0x5232..0x523a  (8 bytes)
DATA_rotulo_5232:
	defb 013h,004h,080h,039h,035h,054h,048h,000h	; 5232  ...95TH.

; ======================================================================
; CODIGO 0x523a..0x523d  (3 bytes)
; ======================================================================


	call situa		;523a   ; fila 19, columna 9

; ----------------------------------------------------------------------
; DATOS pos_523d: posicion: fila 19, columna 9
;   0x523d..0x523f  (2 bytes)
DATA_pos_523d:
	defb 013h,009h	; 523d

; ======================================================================
; CODIGO 0x523f..0x5245  (6 bytes)
; ======================================================================


	call puntos_grandes		;523f
	call situa		;5242   ; fila 19, columna 20

; ----------------------------------------------------------------------
; DATOS pos_5245: posicion: fila 19, columna 20
;   0x5245..0x5247  (2 bytes)
DATA_pos_5245:
	defb 013h,014h	; 5245

; ======================================================================
; CODIGO 0x5247..0x5250  (9 bytes)
; ======================================================================


	ld hl,0c1bch		;5247   ; 0xC1BC: el nombre del 5.o
	jp nombre_grande		;524a
L_524D:
	call situa		;524d   ; fila 19, columna 4

; ----------------------------------------------------------------------
; DATOS pos_5250: posicion: fila 19, columna 4
;   0x5250..0x5252  (2 bytes)
DATA_pos_5250:
	defb 013h,004h	; 5250

; ======================================================================
; CODIGO 0x5252..0x5255  (3 bytes)
; ======================================================================


	call texto		;5252   ; escribe "5TH"

; ----------------------------------------------------------------------
; DATOS texto_5255: texto: "5TH"
;   0x5255..0x5259  (4 bytes)
DATA_texto_5255:
	defb 035h,054h,048h,000h	; 5255

; ======================================================================
; CODIGO 0x5259..0x525c  (3 bytes)
; ======================================================================


	call situa		;5259   ; fila 19, columna 9

; ----------------------------------------------------------------------
; DATOS pos_525c: posicion: fila 19, columna 9
;   0x525c..0x525e  (2 bytes)
DATA_pos_525c:
	defb 013h,009h	; 525c

; ======================================================================
; CODIGO 0x525e..0x5264  (6 bytes)
; ======================================================================


	call escribe_cifras		;525e
	call situa		;5261   ; fila 19, columna 20

; ----------------------------------------------------------------------
; DATOS pos_5264: posicion: fila 19, columna 20
;   0x5264..0x5266  (2 bytes)
DATA_pos_5264:
	defb 013h,014h	; 5264

; ======================================================================
; CODIGO 0x5266..0x52ef  (137 bytes)
; ======================================================================


	ld hl,0c1bch		;5266   ; 0xC1BC: el nombre del 5.o
	ld b,008h		;5269   ; ocho letras
	jp escribe_numero		;526b
espera_o_tecla:		; 8.192 vueltas o una tecla
	ld a,0ffh		;526e
	ld (0c0c5h),a		;5270   ; 0xC0C5: que bits del mando solo valen al pulsar
	ld hl,02000h		;5273   ; 8.192
L_5276:
	dec hl			;5276
	ld a,l			;5277
	or h			;5278
	ret z			;5279   ; se acabo
	call lee_mando		;527a   ; el mando
	or a			;527d
	jr z,L_5276		;527e
	ret			;5280
lee_mando:		; El mando del jugador que juega: el teclado y su mando, juntos
	ld a,(0c1cfh)		;5281   ; 0xC1CF: el jugador que juega (0 o 1)
	or a			;5284   ; el segundo?
	jr nz,lee_mando_2		;5285
lee_mando_1:		; Teclado y mando 1
	push bc			;5287
	call teclado		;5288
	ld b,a			;528b
	call mando_1		;528c
	or b			;528f   ; juntos
	pop bc			;5290
	ret			;5291
lee_mando_2:		; Teclado y mando 2
	push bc			;5292
	call teclado		;5293
	ld b,a			;5296
	call mando_2		;5297
	or b			;529a   ; juntos
	pop bc			;529b
	ret			;529c
esconde_sprites:		; Los 32 sprites a la fila 0xDC, debajo de la pantalla
	ld hl,01c00h		;529d   ; la tabla de atributos
	ld b,020h		;52a0   ; los 32
L_52A2:
	call 00053h		;52a2   ; BIOS SETWRT - Enables VDP to write | SETWRT
	di			;52a5
	ld a,0dch		;52a6   ; fuera de la pantalla
	call a_vram		;52a8
	ei			;52ab
	ld de,00004h		;52ac   ; cuatro bytes por sprite
	add hl,de			;52af
	djnz L_52A2		;52b0
	ret			;52b2
suma_puntos:		; Suma HL centenas al jugador, y sube el record si lo pasa; en la demo no
	ld a,(0c18ch)		;52b3   ; 0xC18C: 1: es la demo
	or a			;52b6
	jr nz,L_52EB		;52b7   ; en la demo no suma
	ld a,(0c1cfh)		;52b9   ; 0xC1CF: el jugador que juega (0 o 1)
	or a			;52bc
	jr z,suma_puntos_1		;52bd
	ld de,(0c1c8h)		;52bf   ; 0xC1C8: los puntos del jugador 2, en centenas
	add hl,de			;52c3   ; los puntos del jugador 2
	ld (0c1c8h),hl		;52c4   ; 0xC1C8: los puntos del jugador 2, en centenas
	push hl			;52c7
	call escribe_puntos_2		;52c8   ; y se escriben
	pop hl			;52cb
	jr suma_puntos_record		;52cc
suma_puntos_1:
	ld de,(0c1c6h)		;52ce   ; 0xC1C6: los puntos del jugador 1, en centenas
	add hl,de			;52d2   ; los puntos del jugador 1
	ld (0c1c6h),hl		;52d3   ; 0xC1C6: los puntos del jugador 1, en centenas
	push hl			;52d6
	call escribe_puntos_1		;52d7   ; y se escriben
	pop hl			;52da
suma_puntos_record:
	ld de,(0c18eh)		;52db   ; 0xC18E: el record, en centenas
	ex de,hl			;52df
	or a			;52e0
	sbc hl,de		;52e1   ; pasa del record?
	jr nc,L_52EB		;52e3
	ld (0c18eh),de		;52e5   ; record nuevo
	jr escribe_record		;52e9
L_52EB:
	ret			;52eb
escribe_record:		; El record, fila 1
	call situa		;52ec   ; fila 1, columna 24

; ----------------------------------------------------------------------
; DATOS pos_52ef: posicion: fila 1, columna 24
;   0x52ef..0x52f1  (2 bytes)
DATA_pos_52ef:
	defb 001h,018h	; 52ef

; ======================================================================
; CODIGO 0x52f1..0x52f9  (8 bytes)
; ======================================================================


	ld hl,0c18eh		;52f1   ; 0xC18E: el record, en centenas
	jr $+20		;52f4
escribe_puntos_1:		; Los puntos del jugador 1, fila 4
	call situa		;52f6   ; fila 4, columna 24

; ----------------------------------------------------------------------
; DATOS pos_52f9: posicion: fila 4, columna 24
;   0x52f9..0x52fb  (2 bytes)
DATA_pos_52f9:
	defb 004h,018h	; 52f9

; ======================================================================
; CODIGO 0x52fb..0x5303  (8 bytes)
; ======================================================================


	ld hl,0c1c6h		;52fb   ; 0xC1C6: los puntos del jugador 1, en centenas
	jr $+10		;52fe
escribe_puntos_2:		; Los puntos del jugador 2, fila 7
	call situa		;5300   ; fila 7, columna 24

; ----------------------------------------------------------------------
; DATOS pos_5303: posicion: fila 7, columna 24
;   0x5303..0x5305  (2 bytes)
DATA_pos_5303:
	defb 007h,018h	; 5303

; ======================================================================
; CODIGO 0x5305..0x5316  (17 bytes)
; ======================================================================


	ld hl,0c1c8h		;5305   ; 0xC1C8: los puntos del jugador 2, en centenas
escribe_puntos:		; Cinco cifras y "00"
	call a_cinco_cifras		;5308
escribe_cifras:
	ld hl,0c1cah		;530b   ; 0xC1CA: las cifras de un numero
	ld b,005h		;530e   ; cinco cifras
	call escribe_numero		;5310
	call texto		;5313   ; y dos ceros fijos

; ----------------------------------------------------------------------
; DATOS texto_5316: texto: "00"
;   0x5316..0x5319  (3 bytes)
DATA_texto_5316:
	defb 030h,030h,000h	; 5316

; ======================================================================
; CODIGO 0x5319..0x5329  (16 bytes)
; ======================================================================


	ret			;5319
puntos_grandes:		; Los puntos en letra grande de color
	ld hl,0c1cah		;531a   ; 0xC1CA: las cifras de un numero
	ld b,005h		;531d   ; cinco cifras
	ld a,03ch		;531f   ; desde el caracter 0x3C
	call escribe_grande		;5321
	ld a,041h		;5324   ; los dos ceros
	call texto_grande		;5326

; ----------------------------------------------------------------------
; DATOS texto_5329: texto: "00"
;   0x5329..0x532c  (3 bytes)
DATA_texto_5329:
	defb 030h,030h,000h	; 5329

; ======================================================================
; CODIGO 0x532c..0x53b4  (136 bytes)
; ======================================================================


	ret			;532c
nombre_grande:		; El nombre en letra grande de color
	ld b,008h		;532d   ; ocho letras
	ld a,043h		;532f   ; desde el caracter 0x43
	jp escribe_grande		;5331
descomprime:		; Colores a la VRAM: un byte tal cual, 1 + valor + cuantos para repetir, 0 para acabar
	push de			;5334
	call 00053h		;5335   ; BIOS SETWRT - Enables VDP to write | SETWRT
	di			;5338
L_5339:
	ld a,(de)			;5339
	inc de			;533a
	or a			;533b   ; el 0 acaba
	jr nz,descomprime_orden		;533c
	ei			;533e
	pop de			;533f
	ret			;5340
descomprime_orden:
	cp 001h		;5341   ; 1: repetir
	jr nz,descomprime_byte		;5343
	call descomprime_repite		;5345
	jr L_534D		;5348
descomprime_byte:
	call a_vram		;534a
L_534D:
	jr L_5339		;534d
descomprime_repite:
	ld a,(de)			;534f   ; el valor
	inc de			;5350
	push af			;5351
	ld a,(de)			;5352   ; cuantas veces
	inc de			;5353
	ld b,a			;5354
	pop af			;5355
L_5356:
	call a_vram		;5356
	djnz L_5356		;5359
	ret			;535b

; ----------------------------------------------------------------------
; ===== LA PANTALLA DE LA PARTIDA =====
; ----------------------------------------------------------------------
pantalla_partida:		; Los caracteres del fondo, las 24 filas del mapa y la columna de los marcadores
	call apaga		;535c
	call limpia_pantalla		;535f
	ld hl,07edch		;5362   ; 128 caracteres
	ld bc,00400h		;5365
	ld de,00400h		;5368   ; desde el caracter 0x80
	push hl			;536b
	push bc			;536c
	call 0005ch		;536d   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM, primer tercio
	pop bc			;5370
	pop hl			;5371
	ld de,00c00h		;5372   ; segundo
	push hl			;5375
	push bc			;5376
	call 0005ch		;5377   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	pop bc			;537a
	pop hl			;537b
	ld de,01400h		;537c   ; tercero
	call 0005ch		;537f   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ld de,081dch		;5382   ; sus colores, comprimidos
	ld hl,02400h		;5385
	push de			;5388
	call descomprime		;5389
	pop de			;538c
	ld hl,02c00h		;538d
	push de			;5390
	call descomprime		;5391
	pop de			;5394
	ld hl,03400h		;5395
	call descomprime		;5398
	ld hl,(0c1cfh)		;539b   ; el jugador
	ld h,000h		;539e
	add hl,hl			;53a0   ; dos bytes por jugador
	ld de,0c17dh		;53a1   ; 0xC17D: donde se reanuda la fase el jugador 1
	add hl,de			;53a4
	ld a,(hl)			;53a5   ; donde se reanuda la fase
	inc hl			;53a6
	ld h,(hl)			;53a7
	ld l,a			;53a8
	ld (0c08fh),hl		;53a9   ; 0xC08F: por donde va el mapa de la fase
	ld a,001h		;53ac   ; sin enemigos mientras se monta
	ld (0c08eh),a		;53ae   ; 0xC08E: 1: se monta la pantalla, no salen enemigos
	call situa		;53b1   ; fila 23, columna 0

; ----------------------------------------------------------------------
; DATOS pos_53b4: posicion: fila 23, columna 0
;   0x53b4..0x53b6  (2 bytes)
DATA_pos_53b4:
	defb 017h,000h	; 53b4

; ======================================================================
; CODIGO 0x53b6..0x53d6  (32 bytes)
; ======================================================================


	ld de,(0c085h)		;53b6   ; 0xC085: la fila donde se escribe
	ld b,018h		;53ba   ; 24 filas
pantalla_partida_fila:
	push bc			;53bc
	call lee_fila		;53bd
	ld hl,0c091h		;53c0   ; 0xC091: la fila del mapa que se prepara
	ld b,016h		;53c3   ; 22 casillas
	call escribe_crudo		;53c5
	call baja_tierra		;53c8   ; los de tierra, a su sitio
	pop bc			;53cb
	dec e			;53cc   ; una fila mas arriba
	ld (0c085h),de		;53cd   ; 0xC085: la fila donde se escribe
	djnz pantalla_partida_fila		;53d1
	call situa		;53d3   ; fila 0, columna 23

; ----------------------------------------------------------------------
; DATOS pos_53d6: posicion: fila 0, columna 23
;   0x53d6..0x53d8  (2 bytes)
DATA_pos_53d6:
	defb 000h,017h	; 53d6

; ======================================================================
; CODIGO 0x53d8..0x53db  (3 bytes)
; ======================================================================


	call texto		;53d8   ; HI SCORE

; ----------------------------------------------------------------------
; DATOS texto_53db: texto: "HI SCORE"
;   0x53db..0x53e4  (9 bytes)
DATA_texto_53db:
	defb 048h,049h,020h,053h,043h,04fh,052h,045h,000h	; 53db  HI SCORE.

; ======================================================================
; CODIGO 0x53e4..0x53ea  (6 bytes)
; ======================================================================


	call escribe_record		;53e4
	call situa		;53e7   ; fila 3, columna 23

; ----------------------------------------------------------------------
; DATOS pos_53ea: posicion: fila 3, columna 23
;   0x53ea..0x53ec  (2 bytes)
DATA_pos_53ea:
	defb 003h,017h	; 53ea

; ======================================================================
; CODIGO 0x53ec..0x53ef  (3 bytes)
; ======================================================================


	call texto		;53ec   ; 1UP

; ----------------------------------------------------------------------
; DATOS texto_53ef: texto: "1UP"
;   0x53ef..0x53f3  (4 bytes)
DATA_texto_53ef:
	defb 031h,055h,050h,000h	; 53ef

; ======================================================================
; CODIGO 0x53f3..0x53f9  (6 bytes)
; ======================================================================


	call escribe_puntos_1		;53f3
	call situa		;53f6   ; fila 6, columna 23

; ----------------------------------------------------------------------
; DATOS pos_53f9: posicion: fila 6, columna 23
;   0x53f9..0x53fb  (2 bytes)
DATA_pos_53f9:
	defb 006h,017h	; 53f9

; ======================================================================
; CODIGO 0x53fb..0x53fe  (3 bytes)
; ======================================================================


	call texto		;53fb   ; 2UP

; ----------------------------------------------------------------------
; DATOS texto_53fe: texto: "2UP"
;   0x53fe..0x5402  (4 bytes)
DATA_texto_53fe:
	defb 032h,055h,050h,000h	; 53fe

; ======================================================================
; CODIGO 0x5402..0x58cd  (1227 bytes)
; ======================================================================


	call escribe_puntos_2		;5402
	call ronda_y_fase		;5405   ; la ronda y la fase
	call enciende		;5408
escribe_vidas:		; Las naves que quedan, abajo a la derecha: como mucho seis
	ld a,(0c18ch)		;540b   ; 0xC18C: 1: es la demo
	or a			;540e
	ret nz			;540f   ; en la demo no
	ld hl,0bc6fh		;5410   ; la nave pequena, cuatro caracteres
	ld de,01000h		;5413   ; desde el caracter 0, tercer tercio
	ld bc,00020h		;5416
	call 0005ch		;5419   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM
	ld a,0f0h		;541c   ; blanco
	ld hl,03000h		;541e   ; los colores
	ld bc,00020h		;5421
	call 00056h		;5424   ; BIOS FILVRM - Fills VRAM with value | FILVRM
	ld de,0c188h		;5427   ; 0xC188: vidas del jugador 1
	call del_jugador		;542a   ; las vidas
	ld e,a			;542d
	ld hl,01713h		;542e   ; fila 19, columna 23
	ld b,002h		;5431   ; dos filas
escribe_vidas_fila:
	push hl			;5433
	push bc			;5434
	ld b,003h		;5435   ; tres por fila
escribe_vidas_una:
	dec e			;5437   ; la que se juega no se pinta
	jr nz,escribe_vidas_pinta		;5438
	pop bc			;543a
	pop hl			;543b
	ret			;543c
escribe_vidas_pinta:
	call pinta_nave		;543d
	inc h			;5440   ; tres columnas
	inc h			;5441
	inc h			;5442
	djnz escribe_vidas_una		;5443
	pop bc			;5445
	pop hl			;5446
	inc l			;5447   ; tres filas mas abajo
	inc l			;5448
	inc l			;5449
	djnz escribe_vidas_fila		;544a
	ret			;544c
pinta_nave:		; Una nave pequena de 2 x 2 caracteres
	ld (0c085h),hl		;544d   ; 0xC085: la fila donde se escribe
	push hl			;5450
	xor a			;5451   ; los caracteres 0 y 1
	call caracter		;5452
	inc a			;5455
	call caracter		;5456
	inc l			;5459   ; la fila de abajo
	ld (0c085h),hl		;545a   ; 0xC085: la fila donde se escribe
	inc a			;545d   ; los caracteres 2 y 3
	call caracter		;545e
	inc a			;5461
	call caracter		;5462
	pop hl			;5465
	ld (0c085h),hl		;5466   ; 0xC085: la fila donde se escribe
	ret			;5469
vida_extra:		; Una vida mas
	ld de,0c188h		;546a   ; 0xC188: vidas del jugador 1
	call del_jugador		;546d
	inc (hl)			;5470
	jr escribe_vidas		;5471

; ----------------------------------------------------------------------
; ===== LOS PREMIOS =====
; ----------------------------------------------------------------------
premio:		; El premio que cae: baja un punto por vuelta meciendose, y se coge a menos de 16 puntos
	ld a,(0c1ech)		;5473   ; 0xC1EC: el premio que cae (0: ninguno)
	or a			;5476   ; hay premio?
	ret z			;5477
	call premio_toca		;5478   ; lo coge?
	jr nc,premio_cae		;547b
	ld a,(0c1ech)		;547d   ; 0xC1EC: el premio que cae (0: ninguno)
	ld (0c179h),a		;5480   ; 0xC179: el ultimo premio cogido; 3 es el tiempo parado
	jr premio_cogido		;5483
premio_cae:
	ld hl,0c1eeh		;5485   ; 0xC1EE: la fila del premio
	inc (hl)			;5488   ; un punto mas abajo
	ld a,(hl)			;5489
	inc hl			;548a
	cp 0bfh		;548b   ; llego abajo?
	jp z,premio_quita		;548d
	ld a,(0c1edh)		;5490   ; 0xC1ED: hacia donde se mece el premio
	or a			;5493   ; el primer paso?
	jr nz,premio_mece		;5494
	ld a,(hl)			;5496
	cp 050h		;5497   ; a que lado empieza
	jr nc,premio_izquierda		;5499
	ld a,001h		;549b   ; hacia la derecha
	ld (0c1edh),a		;549d   ; 0xC1ED: hacia donde se mece el premio
	jr L_54A7		;54a0
premio_izquierda:
	ld a,0ffh		;54a2
	ld (0c1edh),a		;54a4   ; 0xC1ED: hacia donde se mece el premio
L_54A7:
	jr premio_pinta		;54a7
premio_mece:
	ld hl,0c1f1h		;54a9   ; 0xC1F1: lo que falta para que el premio cambie de lado
	ld a,(hl)			;54ac
	or a			;54ad
	jr z,L_54B2		;54ae
	dec a			;54b0
	ld (hl),a			;54b1
L_54B2:
	or a			;54b2
	jr nz,premio_mueve		;54b3
	ld (hl),040h		;54b5   ; 64 vueltas
	ld a,(0c1edh)		;54b7   ; 0xC1ED: hacia donde se mece el premio
	neg		;54ba   ; al otro lado
	ld (0c1edh),a		;54bc   ; 0xC1ED: hacia donde se mece el premio
premio_mueve:
	ld a,(0c1edh)		;54bf   ; 0xC1ED: hacia donde se mece el premio
	ld hl,0c1efh		;54c2   ; 0xC1EF: la columna del premio
	add a,(hl)			;54c5   ; un punto de lado
	ld (hl),a			;54c6
premio_pinta:
	ld hl,01c14h		;54c7   ; el sprite 5
	call 00053h		;54ca   ; BIOS SETWRT - Enables VDP to write | SETWRT
	di			;54cd
	ld a,(0c1eeh)		;54ce   ; 0xC1EE: la fila del premio
	call a_vram		;54d1
	ld a,(0c1efh)		;54d4   ; 0xC1EF: la columna del premio
	call a_vram		;54d7
	ld a,(0c1ech)		;54da   ; el tipo, de 1 a 4
	dec a			;54dd
	add a,a			;54de   ; cuatro por dibujo
	add a,a			;54df
	add a,010h		;54e0   ; desde el 0x10
	call a_vram		;54e2
	ld a,00dh		;54e5   ; magenta
	jp a_vram_ei		;54e7
premio_cogido:
	ld hl,0000ah		;54ea   ; 10: mil puntos
	call suma_puntos		;54ed
	ld a,00fh		;54f0   ; la nave parpadea
	ld (0c1f3h),a		;54f2   ; 0xC1F3: el color del parpadeo
	ld a,040h		;54f5   ; 64 vueltas
	ld (0c1f2h),a		;54f7   ; 0xC1F2: las vueltas que parpadea la nave
	ld a,(0c179h)		;54fa   ; 0xC179: el ultimo premio cogido; 3 es el tiempo parado
	cp 003h		;54fd   ; el 3, el tiempo parado?
	jr nz,premio_velocidad		;54ff
	ld a,030h		;5501   ; 48 vueltas hasta el primer tic
	ld (0c177h),a		;5503   ; 0xC177: lo que falta para el siguiente tic del tiempo parado
	xor a			;5506
	ld (0c178h),a		;5507   ; 0xC178: los tics del tiempo parado
	jr premio_quita		;550a
premio_velocidad:
	cp 001h		;550c   ; el 1, la velocidad?
	jr nz,premio_laser		;550e
	ld hl,0c1deh		;5510   ; 0xC1DE: la velocidad de la nave, en 1/256 de punto por vuelta
	ld a,(hl)			;5513
	add a,00ah		;5514   ; 10/256 de punto mas por vuelta
	ld (hl),a			;5516
	ld hl,0c1ddh		;5517   ; 0xC1DD: la velocidad que se ensena (1-7)
	inc (hl)			;551a   ; y el numero que se ensena
	jr premio_suena		;551b
premio_laser:
	cp 002h		;551d   ; el 2, el laser?
	jr nz,premio_vida		;551f
	ld a,010h		;5521   ; el doble de alto
	ld (0c1e0h),a		;5523   ; 0xC1E0: el alto que alcanza el disparo
	ld a,001h		;5526
	ld (0c1e1h),a		;5528   ; 0xC1E1: 1: laser
	ld (0c1f0h),a		;552b   ; 0xC1F0: 1: ya salio el laser en esta vida
	ld a,0ffh		;552e   ; y mas rapido
	ld (0c1eah),a		;5530   ; 0xC1EA: la velocidad de los disparos
	jr premio_suena		;5533
premio_vida:
	cp 004h		;5535   ; el 4, una vida
	jr nz,premio_suena		;5537
	call vida_extra		;5539
premio_suena:
	ld a,001h		;553c
	call suena		;553e
premio_quita:		; Se acabo el premio
	xor a			;5541
	ld (0c1ech),a		;5542   ; 0xC1EC: el premio que cae (0: ninguno)
	ld (0c1edh),a		;5545   ; 0xC1ED: hacia donde se mece el premio
	ld hl,01c14h		;5548   ; el sprite 5
	call 00053h		;554b   ; BIOS SETWRT - Enables VDP to write | SETWRT
	di			;554e
	ld a,0dch		;554f   ; fuera
	jp a_vram_ei		;5551
premio_toca:		; Acarreo si la nave esta a menos de 16 puntos del premio en las dos direcciones
	ld a,(0c1d3h)		;5554   ; 0xC1D3: 1: la nave esta estallando
	or a			;5557
	jr nz,L_557A		;5558   ; estallando no coge nada
	ld a,(0c1dbh)		;555a   ; 0xC1DB: la columna de la nave
	ld hl,0c1efh		;555d   ; 0xC1EF: la columna del premio
	sub (hl)			;5560   ; la distancia en columnas
	jr nc,L_5565		;5561
	neg		;5563
L_5565:
	cp 010h		;5565   ; 16 puntos
	jr nc,L_557A		;5567
	ld a,(0c1dah)		;5569   ; 0xC1DA: la fila de la nave
	ld hl,0c1eeh		;556c   ; 0xC1EE: la fila del premio
	sub (hl)			;556f   ; y en filas
	jr nc,L_5574		;5570
	neg		;5572
L_5574:
	cp 010h		;5574   ; 16 puntos
	jr nc,L_557A		;5576
	scf			;5578   ; lo coge
	ret			;5579
L_557A:
	or a			;557a
	ret			;557b

; ----------------------------------------------------------------------
; ===== LA MIRA, LA BOMBA Y LOS DISPAROS =====
; ----------------------------------------------------------------------
mira:		; La mira de las bombas, 64 puntos por delante de la nave
	ld a,(0c1d3h)		;557c   ; 0xC1D3: 1: la nave esta estallando
	or a			;557f
	jr nz,mira_fuera		;5580   ; estallando no hay mira
	ld hl,01c18h		;5582   ; el sprite 6
	call 00053h		;5585   ; BIOS SETWRT - Enables VDP to write | SETWRT
	di			;5588
	ld a,(0c1dah)		;5589   ; 0xC1DA: la fila de la nave
	cp 030h		;558c   ; cerca del borde de arriba no cabe
	jr nc,mira_fila		;558e
	ld a,0dch		;5590   ; fuera
	jr L_5596		;5592
mira_fila:
	sub 040h		;5594   ; 64 puntos mas arriba
L_5596:
	call a_vram		;5596
	ld a,(0c1dbh)		;5599   ; 0xC1DB: la columna de la nave
	call a_vram		;559c
	ld a,0fch		;559f   ; el dibujo 0xFC
	call a_vram		;55a1
	ld a,00fh		;55a4   ; blanco
	jp a_vram_ei		;55a6
mira_fuera:
	ld hl,01c18h		;55a9   ; el sprite 6
	call 00053h		;55ac   ; BIOS SETWRT - Enables VDP to write | SETWRT
	di			;55af
	ld a,0dch		;55b0
	jp a_vram_ei		;55b2
bomba:		; La bomba: 50 vueltas subiendo un punto y cuatro dibujos de explosion. Solo hay una
	ld a,(0c17ch)		;55b5   ; 0xC17C: el mando de esta vuelta
	bit 5,a		;55b8   ; el boton de la bomba
	call nz,suelta_bomba		;55ba
	ld a,(0c1d6h)		;55bd   ; 0xC1D6: la fila de la bomba (0xDC: no hay)
	cp 0dch		;55c0   ; no hay bomba
	ret z			;55c2
	ld a,(0c1d9h)		;55c3   ; 0xC1D9: el dibujo de la bomba; desde 5, estalla
	cp 005h		;55c6   ; ya estalla?
	jr nc,bomba_estalla		;55c8
	ld hl,01c1ch		;55ca   ; el sprite 7
	call 00053h		;55cd   ; BIOS SETWRT - Enables VDP to write | SETWRT
	di			;55d0
	ld de,0c1d6h		;55d1   ; 0xC1D6: la fila de la bomba (0xDC: no hay)
	ld a,(de)			;55d4
	inc de			;55d5
	call a_vram		;55d6
	ld a,(de)			;55d9
	inc de			;55da
	call a_vram		;55db
	ld a,(0c1d9h)		;55de   ; el dibujo, de 0 a 4
	add a,a			;55e1   ; cuatro por dibujo
	add a,a			;55e2
	add a,0e8h		;55e3   ; desde el 0xE8
	call a_vram		;55e5
	ld a,00fh		;55e8   ; blanco
	call a_vram_ei		;55ea
	ld hl,0c1d6h		;55ed   ; 0xC1D6: la fila de la bomba (0xDC: no hay)
	ld a,(hl)			;55f0
	cp 0dch		;55f1
	jr z,L_55F7		;55f3
	dec a			;55f5   ; un punto mas arriba
	ld (hl),a			;55f6
L_55F7:
	cp 0f0h		;55f7
	jr nc,L_5602		;55f9   ; no pasa del borde de arriba
	cp 0dch		;55fb
	jr c,L_5602		;55fd
	ld a,0dch		;55ff
	ld (hl),a			;5601
L_5602:
	ld hl,0c1d8h		;5602   ; lo que dura el dibujo
	ld a,(hl)			;5605
	or a			;5606
	jr z,L_560B		;5607
	dec a			;5609
	ld (hl),a			;560a
L_560B:
	or a			;560b
	jr nz,L_5614		;560c
	ld (hl),00ah		;560e   ; diez vueltas
	ld hl,0c1d9h		;5610   ; 0xC1D9: el dibujo de la bomba; desde 5, estalla
	inc (hl)			;5613   ; el siguiente
L_5614:
	ret			;5614
suelta_bomba:
	ld a,(0c1d3h)		;5615   ; 0xC1D3: 1: la nave esta estallando
	or a			;5618
	jr nz,L_5639		;5619   ; estallando no
	ld a,(0c1d6h)		;561b   ; 0xC1D6: la fila de la bomba (0xDC: no hay)
	cp 0dch		;561e   ; ya hay una
	jr nz,L_5639		;5620
	ld a,(0c1dah)		;5622   ; 0xC1DA: la fila de la nave
	sub 008h		;5625   ; ocho puntos por delante de la nave
	ld (0c1d6h),a		;5627   ; 0xC1D6: la fila de la bomba (0xDC: no hay)
	ld a,(0c1dbh)		;562a   ; 0xC1DB: la columna de la nave
	ld (0c1d7h),a		;562d   ; 0xC1D7: la columna de la bomba
	xor a			;5630
	ld (0c1d9h),a		;5631   ; 0xC1D9: el dibujo de la bomba; desde 5, estalla
	ld a,005h		;5634   ; el ruido de la bomba al caer
	call suena		;5636
L_5639:
	ret			;5639
bomba_estalla:
	cp 005h		;563a
	jr nz,L_5643		;563c   ; acaba de llegar?
	ld a,006h		;563e   ; la explosion
	call suena		;5640
L_5643:
	ld a,(0c1d6h)		;5643   ; 0xC1D6: la fila de la bomba (0xDC: no hay)
	cp 0dch		;5646
	ret z			;5648   ; no hay bomba
	ld hl,0c1d8h		;5649   ; 0xC1D8: lo que dura cada dibujo de la bomba
	ld a,(hl)			;564c
	or a			;564d
	jr z,L_5652		;564e
	dec a			;5650
	ld (hl),a			;5651
L_5652:
	or a			;5652
	jr nz,L_568B		;5653
	ld (hl),00ah		;5655   ; diez vueltas
	ld a,(0c1d9h)		;5657   ; 0xC1D9: el dibujo de la bomba; desde 5, estalla
	cp 009h		;565a   ; el ultimo dibujo?
	jr nz,bomba_pinta		;565c
	ld a,0dch		;565e   ; se acabo
	ld (0c1d6h),a		;5660   ; 0xC1D6: la fila de la bomba (0xDC: no hay)
bomba_pinta:
	ld hl,01c1ch		;5663   ; el sprite 7
	call 00053h		;5666   ; BIOS SETWRT - Enables VDP to write | SETWRT
	di			;5669
	ld a,(0c1d6h)		;566a   ; 0xC1D6: la fila de la bomba (0xDC: no hay)
	call a_vram		;566d
	ld a,(0c1d7h)		;5670   ; 0xC1D7: la columna de la bomba
	call a_vram		;5673
	ld a,(0c1d9h)		;5676   ; 0xC1D9: el dibujo de la bomba; desde 5, estalla
	sub 005h		;5679   ; los dibujos de la explosion
	add a,a			;567b
	add a,a			;567c
	add a,020h		;567d   ; desde el 0x20
	call a_vram		;567f
	ld a,00fh		;5682   ; blanco
	call a_vram_ei		;5684
	ld hl,0c1d9h		;5687   ; 0xC1D9: el dibujo de la bomba; desde 5, estalla
	inc (hl)			;568a   ; el siguiente
L_568B:
	ret			;568b
disparos:		; Los disparos: tres a la vez, como mucho
	call mueve_disparos		;568c   ; se mueven
	ld a,(0c17ch)		;568f   ; 0xC17C: el mando de esta vuelta
	bit 4,a		;5692   ; el boton de disparo
	call nz,dispara		;5694
	ld hl,01c08h		;5697   ; el sprite 2
	call 00053h		;569a   ; BIOS SETWRT - Enables VDP to write | SETWRT
	di			;569d
	ld de,0c1e2h		;569e   ; 0xC1E2: los tres disparos: fila y columna
	ld b,003h		;56a1   ; tres
disparos_pinta:
	ld a,(de)			;56a3
	inc de			;56a4
	call a_vram		;56a5
	ld a,(de)			;56a8
	inc de			;56a9
	call a_vram		;56aa
	ld a,(0c1e1h)		;56ad   ; 0xC1E1: 1: laser
	or a			;56b0   ; laser?
	jr nz,disparos_laser		;56b1
	ld a,008h		;56b3   ; el disparo normal
	ld c,00fh		;56b5   ; blanco
	jr L_56BD		;56b7
disparos_laser:
	ld a,00ch		;56b9   ; el dibujo del laser
	ld c,007h		;56bb   ; cian
L_56BD:
	call a_vram		;56bd   ; el dibujo
	ld a,c			;56c0   ; el color
	call a_vram		;56c1
	djnz disparos_pinta		;56c4   ; el siguiente disparo
	ei			;56c6
	ret			;56c7
mueve_disparos:		; Dos puntos hacia arriba cada vez que la fraccion se acaba: tres de cada cuatro vueltas, o casi todas con el laser
	ld de,0c1ebh		;56c8   ; 0xC1EB: la fraccion de los disparos
	ld hl,0c1eah		;56cb   ; 0xC1EA: la velocidad de los disparos
	ld a,(de)			;56ce
	sub (hl)			;56cf   ; la fraccion
	ld (de),a			;56d0
	jr nc,L_56F1		;56d1   ; todavia no
	ld hl,0c1e2h		;56d3   ; 0xC1E2: los tres disparos: fila y columna
	ld b,003h		;56d6   ; tres
mueve_disparos_uno:
	ld a,(hl)			;56d8
	ld c,a			;56d9
	cp 0dch		;56da   ; no hay
	jr z,mueve_disparos_borde		;56dc
	dec c			;56de   ; dos puntos
	dec c			;56df
	ld (hl),c			;56e0
mueve_disparos_borde:
	ld a,c			;56e1
	cp 0f0h		;56e2   ; por encima del borde?
	jr nc,L_56ED		;56e4
	cp 0dch		;56e6
	jr c,L_56ED		;56e8
	ld a,0dch		;56ea   ; se acabo el disparo
	ld (hl),a			;56ec
L_56ED:
	inc hl			;56ed
	inc hl			;56ee
	djnz mueve_disparos_uno		;56ef
L_56F1:
	ret			;56f1
dispara:		; Un disparo nuevo desde la nave, si hay sitio
	ld a,(0c1d3h)		;56f2   ; 0xC1D3: 1: la nave esta estallando
	or a			;56f5
	jr nz,L_5722		;56f6   ; estallando no
	ld hl,0c1e2h		;56f8   ; 0xC1E2: los tres disparos: fila y columna
	ld b,003h		;56fb   ; tres
L_56FD:
	ld a,(hl)			;56fd
	cp 0dch		;56fe   ; libre?
	jr nz,dispara_otro		;5700
	ld a,(0c1dah)		;5702   ; 0xC1DA: la fila de la nave
	ld (hl),a			;5705   ; sale de la nave
	inc hl			;5706
	ld a,(0c1dbh)		;5707   ; 0xC1DB: la columna de la nave
	ld (hl),a			;570a
	xor a			;570b
	ld (0c1ebh),a		;570c   ; 0xC1EB: la fraccion de los disparos
	ld a,(0c1e1h)		;570f   ; 0xC1E1: 1: laser
	or a			;5712   ; laser?
	jr nz,L_5719		;5713
	ld a,007h		;5715   ; el ruido del disparo
	jr L_571B		;5717
L_5719:
	ld a,008h		;5719   ; el ruido del laser
L_571B:
	jp suena		;571b
dispara_otro:
	inc hl			;571e
	inc hl			;571f
	djnz L_56FD		;5720
L_5722:
	ret			;5722

; ----------------------------------------------------------------------
; ===== LOS OBJETIVOS DE TIERRA =====
; ----------------------------------------------------------------------
tierra:		; Los 19 objetivos de tierra: primero las cuentas de todos, luego se redibujan los que cambian
	ld hl,0c1f7h		;5723   ; 0xC1F7: los 19 objetivos de tierra, 8 bytes cada uno
	push hl			;5726
	ld b,013h		;5727   ; 19 fichas
tierra_ficha:
	push bc			;5729
	push hl			;572a
	push hl			;572b
	ld de,0c30fh		;572c   ; la copia de trabajo
	ld bc,00008h		;572f   ; 8 bytes
	ldir		;5732
	call tierra_vuelta		;5734   ; su vuelta
	pop de			;5737
	ld hl,0c30fh		;5738   ; 0xC30F: la ficha que se trabaja: el tipo
	ld bc,00008h		;573b   ; 8 bytes
	ldir		;573e   ; y de vuelta a su sitio
	pop hl			;5740
	ld bc,00008h		;5741   ; 8 bytes por ficha
	add hl,bc			;5744
	pop bc			;5745
	djnz tierra_ficha		;5746
	pop de			;5748
	ld b,013h		;5749   ; 19 fichas
tierra_dibuja:
	push bc			;574b
	push de			;574c
	ld a,(de)			;574d
	or a			;574e   ; vacia
	jr z,tierra_dibuja_sigue		;574f
	cp 0feh		;5751   ; 0xFE: destruido
	jr z,tierra_dibuja_sigue		;5753
	ld h,d			;5755
	ld l,e			;5756
	inc hl			;5757
	inc hl			;5758
	inc hl			;5759
	inc hl			;575a
	inc hl			;575b
	ld a,(hl)			;575c
	or a			;575d   ; ha cambiado?
	jr z,tierra_dibuja_sigue		;575e
	ld a,(de)			;5760
	inc de			;5761
	dec a			;5762   ; el tipo
	ld h,000h		;5763
	ld l,a			;5765
	push de			;5766
	push hl			;5767
	ld de,058d5h		;5768   ; su color
	add hl,de			;576b
	ld a,(hl)			;576c
	ld (0c1f5h),a		;576d   ; 0xC1F5: el color del objetivo de tierra
	pop hl			;5770
	pop de			;5771
	add hl,hl			;5772   ; dos bytes por tipo
	ld bc,0b8c7h		;5773   ; los dibujos de cada tipo
	add hl,bc			;5776
	ld a,(hl)			;5777
	inc hl			;5778
	ld h,(hl)			;5779
	ld l,a			;577a
	ld b,h			;577b
	ld c,l			;577c
	ld a,(de)			;577d   ; el paso
	inc de			;577e
	ld h,000h		;577f
	ld l,a			;5781
	call por_32		;5782   ; 32 bytes por dibujo
	add hl,bc			;5785
	inc de			;5786
	inc de			;5787
	ld a,(de)			;5788   ; su primer caracter
	ld b,004h		;5789   ; cuatro caracteres
tierra_dibuja_uno:
	push bc			;578b
	call define_caracter		;578c
	ld bc,00008h		;578f   ; el dibujo siguiente
	add hl,bc			;5792
	inc a			;5793   ; el caracter siguiente
	pop bc			;5794
	djnz tierra_dibuja_uno		;5795
tierra_dibuja_sigue:
	pop de			;5797
	ld bc,00008h		;5798   ; 8 bytes por ficha
	ex de,hl			;579b
	add hl,bc			;579c
	ex de,hl			;579d
	pop bc			;579e
	djnz tierra_dibuja		;579f
	ret			;57a1
tierra_vuelta:		; Un objetivo: al acabar su cuenta cambia de dibujo y hace lo suyo; si la bomba estalla encima, cae y puede soltar un premio
	ld hl,0c30fh		;57a2   ; 0xC30F: la ficha que se trabaja: el tipo
	ld a,(hl)			;57a5
	or a			;57a6   ; vacia
	ret z			;57a7
	cp 0feh		;57a8   ; 0xFE: destruido
	ret z			;57aa
	cp 0ffh		;57ab   ; 0xFF: estalla
	jp z,tierra_escombro		;57ad
	dec a			;57b0
	ld h,000h		;57b1
	ld l,a			;57b3
	add hl,hl			;57b4   ; dos bytes por tipo
	ld de,058cdh		;57b5   ; la tabla 0x58CD
	add hl,de			;57b8
	ld a,(hl)			;57b9
	inc hl			;57ba
	ld h,(hl)			;57bb
	ld l,a			;57bc
	xor a			;57bd   ; sin cambios
	ld (0c314h),a		;57be   ; 0xC314: ficha: el color; en tierra, si hay que redibujar
	call cuenta_atras		;57c1   ; su cuenta
	or a			;57c4
	jr nz,L_57F0		;57c5
	ld a,(hl)			;57c7   ; las vueltas de cada dibujo
	inc hl			;57c8
	ld (0c315h),a		;57c9   ; 0xC315: ficha: la cuenta
	ld a,001h		;57cc   ; hay que redibujarlo
	ld (0c314h),a		;57ce   ; 0xC314: ficha: el color; en tierra, si hay que redibujar
tierra_paso:
	push hl			;57d1
	ld a,(0c316h)		;57d2   ; 0xC316: ficha: el paso
	inc a			;57d5   ; el paso siguiente
	ld (0c316h),a		;57d6   ; 0xC316: ficha: el paso
	ld d,000h		;57d9
	ld e,a			;57db
	add hl,de			;57dc
	ld a,(hl)			;57dd
	cp 0ffh		;57de   ; se acabo la lista?
	jr z,tierra_paso_primero		;57e0
	ld (0c310h),a		;57e2   ; el dibujo
	pop hl			;57e5
	jr tierra_actua		;57e6
tierra_paso_primero:
	pop hl			;57e8
	ld a,0ffh		;57e9
	ld (0c316h),a		;57eb   ; vuelve al primero
	jr tierra_paso		;57ee
L_57F0:
	jr tierra_bomba		;57f0
tierra_actua:
	ld a,(0c179h)		;57f2   ; 0xC179: el ultimo premio cogido; 3 es el tiempo parado
	cp 003h		;57f5   ; con el tiempo parado no dispara
	jr z,tierra_bomba		;57f7
	ld a,(0c30fh)		;57f9   ; 0xC30F: la ficha que se trabaja: el tipo
	dec a			;57fc
	ld h,000h		;57fd
	ld l,a			;57ff
	add hl,hl			;5800   ; dos bytes por tipo
	ld de,058fch		;5801   ; su rutina
	add hl,de			;5804
	ld a,(hl)			;5805
	inc hl			;5806
	ld h,(hl)			;5807
	ld l,a			;5808
	call salta_hl		;5809
tierra_bomba:
	call tierra_tocada		;580c   ; la bomba estalla encima?
	jr nc,L_5884		;580f
	ld hl,0000ah		;5811   ; mil puntos
	call suma_puntos		;5814
	xor a			;5817
	ld (0c310h),a		;5818   ; 0xC310: ficha: el estado
	dec a			;581b
	ld (0c30fh),a		;581c   ; 0xFF: estalla
	ld a,(0c179h)		;581f   ; 0xC179: el ultimo premio cogido; 3 es el tiempo parado
	cp 003h		;5822   ; con el tiempo parado no suelta nada
	ret z			;5824
	ld a,(0c1ech)		;5825   ; 0xC1EC: el premio que cae (0: ninguno)
	or a			;5828   ; ya cae un premio
	jr nz,L_5884		;5829
	ld a,(0c080h)		;582b   ; el contador de vueltas decide
	cp 003h		;582e   ; de 0 a 2: una vida
	jr nc,tierra_premio_tiempo		;5830
	ld a,004h		;5832
	jr tierra_premio_sale		;5834
tierra_premio_tiempo:
	cp 007h		;5836   ; de 3 a 6: el tiempo parado
	jr nc,tierra_premio_comun		;5838
	call queda_alguien		;583a
	cp 007h		;583d   ; solo si quedan siete o mas
	jr c,L_584B		;583f
	ld a,(0c185h)		;5841   ; 0xC185: 1: el mapa se ha acabado
	or a			;5844   ; y no al final de la fase
	jr nz,L_584B		;5845
	ld a,003h		;5847
	jr tierra_premio_sale		;5849
L_584B:
	ret			;584b
tierra_premio_comun:
	cp 07fh		;584c   ; de 7 a 126, velocidad (par) o laser (impar); de 127 en adelante, nada
	jr nc,L_5884		;584e
	and 001h		;5850
	inc a			;5852   ; 1 velocidad, 2 laser
	push af			;5853
	cp 002h		;5854
	jr nz,tierra_premio_tope		;5856
	ld a,(0c1f0h)		;5858   ; 0xC1F0: 1: ya salio el laser en esta vida
	or a			;585b   ; el laser sale una vez por vida
	jr z,tierra_premio_tope		;585c
	pop af			;585e
	ret			;585f
tierra_premio_tope:
	pop af			;5860
	push af			;5861
	cp 001h		;5862
	jr nz,L_586F		;5864
	ld a,(0c1deh)		;5866   ; 0xC1DE: la velocidad de la nave, en 1/256 de punto por vuelta
	cp 0ffh		;5869   ; ya va al maximo?
	jr nz,L_586F		;586b
	pop af			;586d
	ret			;586e
L_586F:
	pop af			;586f
tierra_premio_sale:
	ld (0c1ech),a		;5870   ; 0xC1EC: el premio que cae (0: ninguno)
	ld de,(0c311h)		;5873   ; sale de donde estaba el objetivo
	ld (0c1eeh),de		;5877   ; 0xC1EE: la fila del premio
	xor a			;587b
	ld (0c1edh),a		;587c   ; 0xC1ED: hacia donde se mece el premio
	ld a,040h		;587f   ; 64 vueltas hacia cada lado
	ld (0c1f1h),a		;5881   ; 0xC1F1: lo que falta para que el premio cambie de lado
L_5884:
	ret			;5884
tierra_escombro:		; El objetivo se cambia por el dibujo de los escombros
	ld a,0e8h		;5885   ; gris sobre rojo
	ld (0c1f5h),a		;5887   ; 0xC1F5: el color del objetivo de tierra
	ld a,(0c313h)		;588a   ; 0xC313: ficha: el dibujo
	ld hl,0bacfh		;588d   ; los escombros
	ld b,004h		;5890   ; cuatro caracteres
tierra_escombro_uno:
	push bc			;5892
	call define_caracter		;5893
	ld bc,00008h		;5896   ; 8 bytes
	add hl,bc			;5899
	inc a			;589a
	pop bc			;589b
	djnz tierra_escombro_uno		;589c
	ld a,0feh		;589e   ; 0xFE: destruido
	ld (0c30fh),a		;58a0   ; 0xC30F: la ficha que se trabaja: el tipo
	ret			;58a3
tierra_tocada:		; Acarreo si la bomba estalla a menos de 16 puntos en las dos direcciones
	ld a,(0c1d9h)		;58a4   ; 0xC1D9: el dibujo de la bomba; desde 5, estalla
	cp 005h		;58a7   ; la bomba estalla?
	jr c,L_58CB		;58a9
	ld a,(0c1d6h)		;58ab   ; 0xC1D6: la fila de la bomba (0xDC: no hay)
	ld hl,0c311h		;58ae   ; 0xC311: ficha: la fila
	sub (hl)			;58b1   ; la distancia en filas
	jr nc,L_58B6		;58b2
	neg		;58b4
L_58B6:
	cp 010h		;58b6   ; 16 puntos
	jr nc,L_58CB		;58b8
	ld a,(0c1d7h)		;58ba   ; 0xC1D7: la columna de la bomba
	ld hl,0c312h		;58bd   ; 0xC312: ficha: la columna
	sub (hl)			;58c0   ; y en columnas
	jr nc,L_58C5		;58c1
	neg		;58c3
L_58C5:
	cp 010h		;58c5   ; 16 puntos
	jr nc,L_58CB		;58c7
	scf			;58c9   ; le ha dado
	ret			;58ca
L_58CB:
	or a			;58cb
	ret			;58cc

; ----------------------------------------------------------------------
; DATOS tierra_animaciones: La animacion de cada tipo de tierra
;   0x58cd..0x58d5  (8 bytes)
DATA_tierra_animaciones:
	defw 058d9h,058e1h,058ebh,058f2h	; 58cd  -> DATA_tierra_pasos 0x58e1 0x58eb 0x58f2

; ----------------------------------------------------------------------
; DATOS tierra_colores: El color de cada tipo de tierra: E0, E0, F0 y C0
;   0x58d5..0x58d9  (4 bytes)
DATA_tierra_colores:
	defb 0e0h,0e0h,0f0h,0c0h	; 58d5

; ----------------------------------------------------------------------
; DATOS tierra_pasos: Las cuatro animaciones: las vueltas de cada dibujo, los
;   dibujos y 0xFF
;   0x58d9..0x58fc  (35 bytes)
DATA_tierra_pasos:
	defb 024h,000h,000h,000h,001h,002h,001h,0ffh,030h,000h,001h,002h,003h,004h,005h,006h	; 58d9  $.......0.......
	defb 007h,0ffh,040h,000h,001h,002h,003h,004h,0ffh,010h,000h,001h,002h,003h,004h,005h	; 58e9  ..@.............
	defb 006h,007h,0ffh	; 58f9

; ----------------------------------------------------------------------
; DATOS tierra_rutinas: La rutina de cada tipo de tierra
;   0x58fc..0x5904  (8 bytes)
DATA_tierra_rutinas:
	defw 05904h,05915h,059a2h,059afh	; 58fc  -> tierra_0 tierra_1 tierra_2 tierra_3

; ======================================================================
; CODIGO 0x5904..0x5995  (145 bytes)
; ======================================================================


tierra_0:		; Dispara al abrirse del todo (dibujo 2)
	ld a,(0c310h)		;5904   ; 0xC310: ficha: el estado
	cp 002h		;5907   ; abierto?
	jr nz,L_5914		;5909
	ld c,013h		;590b   ; el disparo apuntado
	ld de,(0c311h)		;590d   ; 0xC311: ficha: la fila
	call crea_aire		;5911
L_5914:
	ret			;5914
tierra_1:		; La torreta: gira hacia la nave y dispara en su rumbo, solo en las 31 primeras vueltas de cada 256
	call rumbo_a_nave		;5915   ; mira hacia la nave
	ld (0c310h),a		;5918   ; 0xC310: ficha: el estado
	ld a,(0c080h)		;591b   ; 0xC080: el contador de vueltas del juego
	cp 01fh		;591e   ; pasa de 31?
	jr nc,L_5949		;5920
	ld a,(0c310h)		;5922   ; 0xC310: ficha: el estado
	ld h,000h		;5925
	ld l,a			;5927
	add hl,hl			;5928   ; dos bytes por rumbo
	ld de,06376h		;5929   ; los ocho pasos
	add hl,de			;592c
	ld a,(0c311h)		;592d   ; 0xC311: ficha: la fila
	ld b,a			;5930
	ld a,(hl)			;5931
	inc hl			;5932
	add a,a			;5933   ; 16 puntos hacia alla
	add a,a			;5934
	add a,a			;5935
	add a,a			;5936
	add a,b			;5937
	ld e,a			;5938
	ld a,(0c312h)		;5939   ; 0xC312: ficha: la columna
	ld b,a			;593c
	ld a,(hl)			;593d
	add a,a			;593e   ; y 16 de lado
	add a,a			;593f
	add a,a			;5940
	add a,a			;5941
	add a,b			;5942
	ld d,a			;5943
	ld c,013h		;5944   ; el disparo apuntado
	call crea_aire		;5946
L_5949:
	ret			;5949
rumbo_a_nave:		; A = el rumbo (0-7) de la ficha a la nave: 0 izquierda, 2 arriba, 4 derecha, 6 abajo
	push bc			;594a
	push de			;594b
	push hl			;594c
	ld b,000h		;594d   ; ningun bit
	ld a,(0c312h)		;594f   ; la columna
	ld hl,0c1dbh		;5952   ; 0xC1DB: la columna de la nave
	sub (hl)			;5955
	jr nc,L_595E		;5956
	neg		;5958   ; la nave esta a la derecha
	set 2,b		;595a
	jr L_5960		;595c
L_595E:
	set 0,b		;595e   ; a la izquierda
L_5960:
	ld e,a			;5960
	srl a		;5961   ; la mitad
	ld c,a			;5963
	ld a,(0c311h)		;5964   ; la fila
	ld hl,0c1dah		;5967   ; 0xC1DA: la fila de la nave
	sub (hl)			;596a
	jr nc,L_5973		;596b
	neg		;596d   ; la nave esta abajo
	set 3,b		;596f
	jr L_5975		;5971
L_5973:
	set 1,b		;5973   ; arriba
L_5975:
	ld h,a			;5975
	srl a		;5976   ; la mitad
	ld d,a			;5978
	ld a,h			;5979
	sub c			;597a   ; menos de la mitad que la otra?
	jr nc,L_5981		;597b
	res 3,b		;597d   ; entonces va recto
	res 1,b		;597f
L_5981:
	ld a,e			;5981
	sub d			;5982   ; y al reves
	jr nc,L_5989		;5983
	res 2,b		;5985
	res 0,b		;5987
L_5989:
	ld h,000h		;5989
	ld l,b			;598b
	ld de,05995h		;598c   ; de bits a rumbo
	add hl,de			;598f
	ld a,(hl)			;5990
	pop hl			;5991
	pop de			;5992
	pop bc			;5993
	ret			;5994

; ----------------------------------------------------------------------
; DATOS bits_a_rumbo: De los cuatro bits de lado al rumbo 0-7
;   0x5995..0x59a2  (13 bytes)
DATA_bits_a_rumbo:
	defb 000h,000h,002h,001h,004h,000h,003h,000h,006h,007h,000h,000h,005h	; 5995  .............

; ======================================================================
; CODIGO 0x59a2..0x5cbb  (793 bytes)
; ======================================================================


tierra_2:		; Dispara al abrirse (dibujo 2)
	ld a,(0c310h)		;59a2   ; 0xC310: ficha: el estado
	cp 002h		;59a5   ; abierto?
	jr nz,L_59AE		;59a7
	ld c,013h		;59a9
	jp dispara_desde_aqui		;59ab
L_59AE:
	ret			;59ae
tierra_3:		; Dispara cuando su giro pasa por el rumbo de la nave
	call rumbo_a_nave		;59af   ; el rumbo de la nave
	ld hl,0c310h		;59b2   ; 0xC310: ficha: el estado
	cp (hl)			;59b5   ; mira hacia alli?
	jr nz,L_59BD		;59b6
	ld c,013h		;59b8
	jp dispara_desde_aqui		;59ba
L_59BD:
	ret			;59bd

; ----------------------------------------------------------------------
; ===== LOS ENEMIGOS DEL AIRE =====
; ----------------------------------------------------------------------
aire:		; Las 16 fichas del aire, una vuelta cada una, y sus sprites. Cada vuelta empieza a pintar por una ficha distinta, para que no parpadeen siempre los mismos
	ld hl,0c28fh		;59be   ; 0xC28F: los 16 enemigos del aire, 8 bytes cada uno
	push hl			;59c1
	ld b,010h		;59c2   ; 16 fichas
aire_ficha:
	push bc			;59c4
	push hl			;59c5
	push hl			;59c6
	ld de,0c30fh		;59c7   ; la copia de trabajo
	ld bc,00008h		;59ca   ; 8 bytes por ficha
	ldir		;59cd
	call aire_vuelta		;59cf   ; su vuelta
	pop de			;59d2
	ld hl,0c30fh		;59d3   ; 0xC30F: la ficha que se trabaja: el tipo
	ld bc,00008h		;59d6   ; 8 bytes
	ldir		;59d9   ; y de vuelta a su sitio
	pop hl			;59db
	ld bc,00008h		;59dc   ; la ficha siguiente
	add hl,bc			;59df
	pop bc			;59e0
	djnz aire_ficha		;59e1
	pop de			;59e3
	ld a,(0c1d1h)		;59e4   ; la primera que se pinta
	ld h,000h		;59e7
	ld l,a			;59e9
	call por_8		;59ea   ; por 8
	add hl,de			;59ed
	ex de,hl			;59ee
	ld hl,01c40h		;59ef   ; el sprite 16
	call 00053h		;59f2   ; BIOS SETWRT - Enables VDP to write | SETWRT
	di			;59f5
	ld b,010h		;59f6   ; 16 fichas
aire_pinta:
	push bc			;59f8
	push de			;59f9
	ld a,(de)			;59fa
	inc de			;59fb
	inc de			;59fc
	or a			;59fd   ; vacia?
	jr nz,aire_pinta_ficha		;59fe
	ld a,0dch		;5a00   ; fuera de la pantalla
	ld (de),a			;5a02
aire_pinta_ficha:
	ld b,004h		;5a03   ; fila, columna, dibujo y color
L_5A05:
	ld a,(de)			;5a05
	inc de			;5a06
	call a_vram		;5a07
	djnz L_5A05		;5a0a
	pop de			;5a0c
	ld bc,00008h		;5a0d   ; la ficha siguiente
	ex de,hl			;5a10
	add hl,bc			;5a11
	ex de,hl			;5a12
	ld hl,0c30fh		;5a13   ; detras de la ultima
	or a			;5a16
	sbc hl,de		;5a17   ; se paso?
	jr nz,L_5A1E		;5a19
	ld de,0c28fh		;5a1b   ; la primera
L_5A1E:
	pop bc			;5a1e
	djnz aire_pinta		;5a1f
	ei			;5a21
	ld a,(0c1d1h)		;5a22   ; 0xC1D1: la ficha del aire que se pinta primero
	inc a			;5a25
	cp 010h		;5a26   ; 16 fichas
	jr nz,L_5A2B		;5a28
	xor a			;5a2a
L_5A2B:
	ld (0c1d1h),a		;5a2b   ; la proxima vuelta empieza una mas alla
	ret			;5a2e
aire_vuelta:		; Un enemigo: su rutina, los bordes de la pantalla, el choque con la nave, el disparo y su dibujo
	ld a,(0c30fh)		;5a2f   ; 0xC30F: la ficha que se trabaja: el tipo
	or a			;5a32
	ret z			;5a33   ; vacia
	cp 0ffh		;5a34   ; 0xFF: estalla
	jp z,aire_estalla		;5a36
	ld a,(0c30fh)		;5a39   ; 0xC30F: la ficha que se trabaja: el tipo
	dec a			;5a3c
	ld h,000h		;5a3d   ; dos punteros por tipo
	ld l,a			;5a3f
	add hl,hl			;5a40
	add hl,hl			;5a41
	ld de,05cbbh		;5a42   ; la tabla 0x5CBB
	add hl,de			;5a45
	push hl			;5a46
	ld a,(hl)			;5a47
	inc hl			;5a48
	ld h,(hl)			;5a49
	ld l,a			;5a4a
	ld a,(0c179h)		;5a4b   ; con el tiempo parado no se mueve
	cp 003h		;5a4e
	call nz,salta_hl		;5a50   ; su rutina
	pop hl			;5a53
	inc hl			;5a54
	inc hl			;5a55
	ld a,(hl)			;5a56   ; su animacion: puntos, color y un dibujo por estado
	inc hl			;5a57
	ld h,(hl)			;5a58
	ld l,a			;5a59
	ld a,(0c312h)		;5a5a   ; 0xC312: ficha: la columna
	cp 0a1h		;5a5d   ; se va por un lado
	jr nc,aire_fuera		;5a5f
	ld a,(0c311h)		;5a61   ; 0xC311: ficha: la fila
	cp 0c0h		;5a64   ; 0xC0-0xEE: fuera por abajo
	jr c,L_5A6C		;5a66
	cp 0efh		;5a68
	jr c,aire_fuera		;5a6a
L_5A6C:
	ld a,(0c310h)		;5a6c   ; 0xC310: ficha: el estado
	inc a			;5a6f   ; el estado 0xFF no choca
	jr z,aire_dibujo		;5a70
	call choca_nave		;5a72   ; choca con la nave?
	jr nc,aire_disparo		;5a75
	call aire_puntos		;5a77   ; sus puntos tambien cuentan
	ld a,084h		;5a7a   ; la musica de la muerte
	call suena		;5a7c
aire_disparo:
	call disparo_da		;5a7f   ; le ha dado un disparo?
	jr nc,aire_dibujo		;5a82
	call aire_puntos		;5a84   ; sus puntos
	ld a,003h		;5a87   ; el ruido
	call suena		;5a89
	ld a,001h		;5a8c   ; el primer dibujo de la explosion, enseguida
	ld (0c315h),a		;5a8e   ; 0xC315: ficha: la cuenta
	dec a			;5a91
	ld (0c310h),a		;5a92   ; 0xC310: ficha: el estado
	dec a			;5a95
	ld (0c30fh),a		;5a96   ; 0xFF: estalla
aire_dibujo:
	inc hl			;5a99   ; detras de los puntos
	ld a,(hl)			;5a9a   ; el color
	inc hl			;5a9b
	ld (0c314h),a		;5a9c   ; 0xC314: ficha: el color; en tierra, si hay que redibujar
	ld de,(0c310h)		;5a9f   ; 0xC310: ficha: el estado
	ld d,000h		;5aa3
	add hl,de			;5aa5   ; el dibujo del estado
	ld a,(hl)			;5aa6
	ld (0c313h),a		;5aa7   ; 0xC313: ficha: el dibujo
	ret			;5aaa
aire_puntos:		; Suma los puntos del tipo: el primer byte de su animacion
	push hl			;5aab
	ld l,(hl)			;5aac   ; los puntos, en centenas
	ld h,000h		;5aad
	call suma_puntos		;5aaf   ; al marcador
	pop hl			;5ab2
	ret			;5ab3
aire_fuera:		; Fuera de la pantalla: la ficha queda libre
	xor a			;5ab4
	ld (0c30fh),a		;5ab5   ; 0xC30F: la ficha que se trabaja: el tipo
	ret			;5ab8
cuenta_atras:		; Baja la cuenta de la ficha sin pasar de cero, y la deja en A
	ld a,(0c315h)		;5ab9   ; 0xC315: ficha: la cuenta
	or a			;5abc
	jr z,L_5AC3		;5abd
	dec a			;5abf
	ld (0c315h),a		;5ac0   ; 0xC315: ficha: la cuenta
L_5AC3:
	ret			;5ac3
cuenta:		; Baja la cuenta de la ficha y la deja en A; HL la senala, para volver a ponerla
	ld hl,0c315h		;5ac4   ; 0xC315: ficha: la cuenta
	dec (hl)			;5ac7
	ld a,(hl)			;5ac8
	ret			;5ac9
aire_estalla:		; Cuatro dibujos de explosion, 16 vueltas cada uno
	call cuenta_atras		;5aca
	or a			;5acd
	jr nz,L_5AF0		;5ace
	ld a,010h		;5ad0
	push hl			;5ad2
	ld hl,0c315h		;5ad3   ; 16 vueltas mas
	ld (hl),010h		;5ad6
	pop hl			;5ad8
	ld a,(0c310h)		;5ad9   ; 0xC310: ficha: el estado
	inc a			;5adc
	cp 004h		;5add   ; el ultimo?
	jr z,aire_fuera		;5adf
	ld (0c310h),a		;5ae1   ; 0xC310: ficha: el estado
	add a,a			;5ae4   ; cuatro por dibujo
	add a,a			;5ae5
	add a,020h		;5ae6   ; desde el 0x20
	ld (0c313h),a		;5ae8   ; 0xC313: ficha: el dibujo
	ld a,00fh		;5aeb   ; blanco
	ld (0c314h),a		;5aed   ; 0xC314: ficha: el color; en tierra, si hay que redibujar
L_5AF0:
	ret			;5af0
salta_hl:		; Salta a la rutina de HL: hace de `call (hl)`
	jp (hl)			;5af1
disparo_da:		; Acarreo si alguno de los tres disparos toca la ficha. El disparo normal desaparece; el laser sigue
	push hl			;5af2
	ld hl,0c1e2h		;5af3   ; 0xC1E2: los tres disparos: fila y columna
	ld a,(0c1e0h)		;5af6   ; 0xC1E0: el alto que alcanza el disparo
	ld c,a			;5af9
	ld b,003h		;5afa   ; tres disparos
disparo_da_uno:
	push hl			;5afc
	ld a,(0c311h)		;5afd   ; 0xC311: ficha: la fila
	sub (hl)			;5b00   ; la distancia en filas
	jr nc,L_5B05		;5b01
	neg		;5b03
L_5B05:
	cp c			;5b05   ; el alto del disparo: 9 o 16
	jr nc,disparo_da_otro		;5b06
	inc hl			;5b08
	ld a,(0c312h)		;5b09   ; 0xC312: ficha: la columna
	sub (hl)			;5b0c   ; y en columnas
	jr nc,L_5B11		;5b0d
	neg		;5b0f
L_5B11:
	cp 00eh		;5b11   ; 14 puntos
	jr nc,disparo_da_otro		;5b13
	pop hl			;5b15
	ld a,(0c1e1h)		;5b16   ; 0xC1E1: 1: laser
	or a			;5b19
	jr nz,disparo_da_si		;5b1a
	ld (hl),0dch		;5b1c   ; el disparo normal se gasta
disparo_da_si:
	scf			;5b1e
	jr L_5B27		;5b1f
disparo_da_otro:
	pop hl			;5b21
	inc hl			;5b22
	inc hl			;5b23
	djnz disparo_da_uno		;5b24
	or a			;5b26
L_5B27:
	pop hl			;5b27
	ret			;5b28
choca_nave:		; Acarreo si la ficha esta a menos de 14 puntos de la nave en las dos direcciones, y la nave empieza a estallar
	push hl			;5b29
	ld a,(0c1d3h)		;5b2a   ; 0xC1D3: 1: la nave esta estallando
	or a			;5b2d
	jr nz,L_5B62		;5b2e   ; ya estaba estallando
	ld hl,0c1dah		;5b30   ; 0xC1DA: la fila de la nave
	ld a,(0c311h)		;5b33   ; 0xC311: ficha: la fila
	sub (hl)			;5b36   ; la distancia en filas
	jr nc,L_5B3B		;5b37
	neg		;5b39
L_5B3B:
	cp 00eh		;5b3b   ; 14 puntos
	jr nc,L_5B62		;5b3d
	inc hl			;5b3f
	ld a,(0c312h)		;5b40   ; 0xC312: ficha: la columna
	sub (hl)			;5b43   ; y en columnas
	jr nc,L_5B48		;5b44
	neg		;5b46
L_5B48:
	cp 00eh		;5b48   ; 14 puntos
	jr nc,L_5B62		;5b4a
	ld a,0ffh		;5b4c   ; el primer dibujo sera el 0
	ld (0c1d5h),a		;5b4e   ; 0xC1D5: el dibujo de la explosion de la nave
	xor a			;5b51
	ld (0c30fh),a		;5b52   ; el enemigo desaparece
	ld (0c310h),a		;5b55   ; 0xC310: ficha: el estado
	inc a			;5b58
	ld (0c1d3h),a		;5b59   ; 0xC1D3: 1: la nave esta estallando
	ld (0c1dch),a		;5b5c   ; 0xC1DC: lo que dura cada dibujo de la explosion
	scf			;5b5f   ; ha chocado
	jr L_5B63		;5b60
L_5B62:
	or a			;5b62
L_5B63:
	pop hl			;5b63
	ret			;5b64

; ----------------------------------------------------------------------
; ===== LA NAVE =====
; ----------------------------------------------------------------------
nave:		; La nave: se mueve un punto cada vez que la fraccion se acaba; parpadea al coger un premio
	ld a,(0c1dfh)		;5b65   ; 0xC1DF: la fraccion de punto de la nave
	ld hl,0c1deh		;5b68   ; 0xC1DE: la velocidad de la nave, en 1/256 de punto por vuelta
	sub (hl)			;5b6b   ; menos la velocidad
	ld (0c1dfh),a		;5b6c   ; 0xC1DF: la fraccion de punto de la nave
	jr nc,nave_sigue		;5b6f   ; todavia no
	ld a,(0c17ch)		;5b71   ; 0xC17C: el mando de esta vuelta
	bit 0,a		;5b74   ; izquierda
	call nz,nave_izquierda		;5b76
	bit 1,a		;5b79   ; arriba
	call nz,nave_arriba		;5b7b
	bit 2,a		;5b7e   ; derecha
	call nz,nave_derecha		;5b80
	bit 3,a		;5b83   ; abajo
	call nz,nave_abajo		;5b85
nave_sigue:
	ld a,(0c1d3h)		;5b88   ; 0xC1D3: 1: la nave esta estallando
	or a			;5b8b
	jp nz,nave_estalla		;5b8c   ; estalla
	ld a,(0c1f2h)		;5b8f   ; 0xC1F2: las vueltas que parpadea la nave
	or a			;5b92   ; parpadea?
	jr nz,nave_parpadea		;5b93
nave_pinta:		; Los dos sprites de la nave: gris el primero, blanco el segundo
	ld hl,01c00h		;5b95   ; el sprite 0
	call 00053h		;5b98   ; BIOS SETWRT - Enables VDP to write | SETWRT
	di			;5b9b
	ld a,(0c1dah)		;5b9c   ; 0xC1DA: la fila de la nave
	call a_vram		;5b9f
	ld a,(0c1dbh)		;5ba2   ; 0xC1DB: la columna de la nave
	call a_vram		;5ba5
	xor a			;5ba8   ; el dibujo 0
	call a_vram		;5ba9
	ld a,00eh		;5bac   ; gris
	call a_vram		;5bae
	ld a,(0c1dah)		;5bb1   ; 0xC1DA: la fila de la nave
	call a_vram		;5bb4
	ld a,(0c1dbh)		;5bb7   ; 0xC1DB: la columna de la nave
	call a_vram		;5bba
	ld a,004h		;5bbd   ; el dibujo 4
	call a_vram		;5bbf
	ld a,00fh		;5bc2   ; blanco
	jp a_vram_ei		;5bc4
nave_parpadea:		; Lo mismo, con el segundo sprite entre blanco y rojo
	dec a			;5bc7
	ld (0c1f2h),a		;5bc8   ; 0xC1F2: las vueltas que parpadea la nave
	ld hl,01c00h		;5bcb   ; el sprite 0
	call 00053h		;5bce   ; BIOS SETWRT - Enables VDP to write | SETWRT
	di			;5bd1
	ld a,(0c1dah)		;5bd2   ; 0xC1DA: la fila de la nave
	call a_vram		;5bd5
	ld a,(0c1dbh)		;5bd8   ; 0xC1DB: la columna de la nave
	call a_vram		;5bdb
	xor a			;5bde   ; el dibujo 0
	call a_vram		;5bdf
	ld a,00eh		;5be2   ; gris
	call a_vram		;5be4
	ld a,(0c1dah)		;5be7   ; 0xC1DA: la fila de la nave
	call a_vram		;5bea
	ld a,(0c1dbh)		;5bed   ; 0xC1DB: la columna de la nave
	call a_vram		;5bf0
	ld a,004h		;5bf3   ; el dibujo 4
	call a_vram		;5bf5
	ld a,(0c1f3h)		;5bf8   ; 0xC1F3: el color del parpadeo
	call a_vram		;5bfb
	ei			;5bfe
	ld a,(0c1f3h)		;5bff   ; 0xC1F3: el color del parpadeo
	cp 00fh		;5c02   ; era blanco?
	jr nz,nave_parpadea_blanco		;5c04
	ld a,009h		;5c06   ; rojo claro
	jr L_5C0C		;5c08
nave_parpadea_blanco:
	ld a,00fh		;5c0a
L_5C0C:
	ld (0c1f3h),a		;5c0c   ; 0xC1F3: el color del parpadeo
	ret			;5c0f
nave_estalla:		; Cuatro dibujos de explosion, 16 vueltas cada uno
	ld hl,0c1dch		;5c10   ; 0xC1DC: lo que dura cada dibujo de la explosion
	ld a,(hl)			;5c13
	or a			;5c14
	jr z,L_5C19		;5c15
	dec a			;5c17
	ld (hl),a			;5c18
L_5C19:
	or a			;5c19
	jr nz,L_5C5E		;5c1a
	ld (hl),010h		;5c1c   ; 16 vueltas
	ld a,(0c1d5h)		;5c1e   ; 0xC1D5: el dibujo de la explosion de la nave
	inc a			;5c21
	cp 005h		;5c22   ; el ultimo?
	jr nz,nave_estalla_dibujo		;5c24
	ld a,001h		;5c26   ; ya puede acabar la vida
	ld (0c1d2h),a		;5c28   ; 0xC1D2: 1: la nave ya ha estallado del todo
	ret			;5c2b
nave_estalla_dibujo:
	ld (0c1d5h),a		;5c2c   ; 0xC1D5: el dibujo de la explosion de la nave
	cp 004h		;5c2f
	jr nz,nave_estalla_pinta		;5c31
	ld a,0dch		;5c33   ; despues, fuera de la pantalla
	ld (0c1dah),a		;5c35   ; 0xC1DA: la fila de la nave
nave_estalla_pinta:
	add a,a			;5c38   ; cuatro por dibujo
	add a,a			;5c39
	add a,020h		;5c3a   ; desde el 0x20
	push af			;5c3c
	ld hl,01c00h		;5c3d   ; el sprite 0
	call 00053h		;5c40   ; BIOS SETWRT - Enables VDP to write | SETWRT
	di			;5c43
	ld a,(0c1dah)		;5c44   ; 0xC1DA: la fila de la nave
	call a_vram		;5c47
	ld a,(0c1dbh)		;5c4a   ; 0xC1DB: la columna de la nave
	call a_vram		;5c4d
	pop af			;5c50
	call a_vram		;5c51
	ld a,00fh		;5c54   ; blanco
	call a_vram		;5c56
	ld a,0dch		;5c59   ; el segundo, fuera
	jp a_vram_ei		;5c5b
L_5C5E:
	ret			;5c5e
nave_izquierda:
	push af			;5c5f
	ld de,0c1dbh		;5c60   ; 0xC1DB: la columna de la nave
	ld a,(de)			;5c63
	or a			;5c64   ; el borde
	jr z,L_5C69		;5c65
	dec a			;5c67
	ld (de),a			;5c68
L_5C69:
	pop af			;5c69
	ret			;5c6a
nave_arriba:
	push af			;5c6b
	ld de,0c1dah		;5c6c   ; 0xC1DA: la fila de la nave
	ld a,(de)			;5c6f
	or a			;5c70   ; el borde
	jr z,L_5C75		;5c71
	dec a			;5c73
	ld (de),a			;5c74
L_5C75:
	pop af			;5c75
	ret			;5c76
nave_derecha:
	push af			;5c77
	ld de,0c1dbh		;5c78   ; 0xC1DB: la columna de la nave
	ld a,(de)			;5c7b
	cp 0a0h		;5c7c   ; hasta la columna 160
	jr nc,L_5C82		;5c7e
	inc a			;5c80
	ld (de),a			;5c81
L_5C82:
	pop af			;5c82
	ret			;5c83
nave_abajo:
	push af			;5c84
	ld de,0c1dah		;5c85   ; 0xC1DA: la fila de la nave
	ld a,(de)			;5c88
	cp 0b0h		;5c89   ; hasta la fila 176
	jr nc,L_5C8F		;5c8b
	inc a			;5c8d
	ld (de),a			;5c8e
L_5C8F:
	pop af			;5c8f
	ret			;5c90

; ----------------------------------------------------------------------
; ===== LA GRABACION DEL MANDO =====
; ----------------------------------------------------------------------
lee_grabacion:		; El mando grabado en esta vuelta; acarreo si se acabo
	ld hl,(0c18ah)		;5c91   ; 0xC18A: por donde va la grabacion del mando
	ld a,(hl)			;5c94
	inc hl			;5c95
	ld de,0e439h		;5c96   ; 8.192 bytes desde 0xC439
	ex de,hl			;5c99
	or a			;5c9a
	sbc hl,de		;5c9b
	jr nz,L_5CA1		;5c9d
	scf			;5c9f   ; no hay mas
	ret			;5ca0
L_5CA1:
	ld (0c18ah),de		;5ca1   ; 0xC18A: por donde va la grabacion del mando
	or a			;5ca5
	ret			;5ca6
graba_mando:		; Apunta el mando de esta vuelta; cuando se llena, machaca el ultimo byte
	ld hl,(0c18ah)		;5ca7   ; 0xC18A: por donde va la grabacion del mando
	ld (hl),a			;5caa
	inc hl			;5cab
	ld de,0e439h		;5cac   ; 8.192 bytes desde 0xC439
	ex de,hl			;5caf
	or a			;5cb0
	sbc hl,de		;5cb1
	jr nz,L_5CB6		;5cb3
	dec de			;5cb5   ; lleno: se queda en el ultimo
L_5CB6:
	ld (0c18ah),de		;5cb6   ; 0xC18A: por donde va la grabacion del mando
	ret			;5cba

; ----------------------------------------------------------------------
; DATOS aire_tipos: Los 33 tipos del aire: su rutina y su animacion
;   0x5cbb..0x5d3f  (132 bytes)

; ----------------------------------------------------------------------
; ===== LAS FICHAS DE LOS ENEMIGOS =====
; ----------------------------------------------------------------------
DATA_aire_tipos:
	defw 063d8h,05d3fh	; 5cbb  -> aire_01 DATA_aire_animaciones
	defw 06386h,05d48h	; 5cbf  -> aire_02 0x5d48
	defw 06330h,05d4eh	; 5cc3  -> aire_03 0x5d4e
	defw 05deah,05d59h	; 5cc7  -> aire_04 0x5d59
	defw 05e2eh,05d5eh	; 5ccb  -> aire_05 0x5d5e
	defw 05e56h,05d63h	; 5ccf  -> aire_baja 0x5d63
	defw 05e5bh,05d66h	; 5cd3  -> aire_07 0x5d66
	defw 05eaah,05d6ah	; 5cd7  -> aire_08 0x5d6a
	defw 05eeah,05d6eh	; 5cdb  -> aire_09 0x5d6e
	defw 05f0eh,05d73h	; 5cdf  -> aire_0a 0x5d73
	defw 05f4ah,05d7ah	; 5ce3  -> aire_0b 0x5d7a
	defw 05f8eh,05d7fh	; 5ce7  -> aire_0c 0x5d7f
	defw 05fb5h,05d83h	; 5ceb  -> aire_0d 0x5d83
	defw 05fe4h,05d87h	; 5cef  -> aire_0e 0x5d87
	defw 06058h,05d8bh	; 5cf3  -> aire_0f 0x5d8b
	defw 0609ah,05d90h	; 5cf7  -> aire_10 0x5d90
	defw 060c6h,05d94h	; 5cfb  -> aire_11 0x5d94
	defw 060e3h,05d98h	; 5cff  -> aire_12 0x5d98
	defw 06260h,05d9eh	; 5d03  -> aire_13 0x5d9e
	defw 06279h,05da2h	; 5d07  -> aire_14 0x5da2
	defw 05e56h,05da6h	; 5d0b  -> aire_baja 0x5da6
	defw 06279h,05daah	; 5d0f  -> aire_14 0x5daa
	defw 06279h,05daeh	; 5d13  -> aire_14 0x5dae
	defw 06279h,05db2h	; 5d17  -> aire_14 0x5db2
	defw 06291h,05db6h	; 5d1b  -> aire_19 0x5db6
	defw 06100h,05dbbh	; 5d1f  -> aire_1a 0x5dbb
	defw 06131h,05dbfh	; 5d23  -> aire_1b 0x5dbf
	defw 0614bh,05dcah	; 5d27  -> aire_1c 0x5dca
	defw 0614eh,05dcfh	; 5d2b  -> aire_1d 0x5dcf
	defw 0618fh,05dd5h	; 5d2f  -> aire_1e 0x5dd5
	defw 061bfh,05dd9h	; 5d33  -> aire_1f 0x5dd9
	defw 06210h,05ddfh	; 5d37  -> aire_20 0x5ddf
	defw 0627fh,05dcfh	; 5d3b  -> aire_21 0x5dcf

; ----------------------------------------------------------------------
; DATOS aire_animaciones: La animacion de cada tipo: los puntos, en centenas,
;   el color y un dibujo por estado
;   0x5d3f..0x5de3  (164 bytes)
DATA_aire_animaciones:
	defb 002h,00fh,030h,034h,038h,030h,03ch,040h,03ch,001h,00fh,044h,048h,044h,048h,005h	; 5d3f  ..0480<@<..DHDH.
	defb 001h,064h,064h,068h,04ch,050h,054h,058h,05ch,060h,001h,00fh,080h,084h,088h,002h	; 5d4f  .ddhLPTX\`......
	defb 004h,080h,084h,088h,002h,00fh,070h,003h,004h,08ch,090h,001h,00fh,074h,078h,002h	; 5d5f  ......p......tx.
	defb 00fh,08ch,090h,094h,003h,00fh,0a0h,09ch,098h,0a4h,0a8h,001h,00fh,0ach,0b0h,0ach	; 5d6f  ................
	defb 004h,00fh,0b4h,0b8h,002h,00fh,094h,098h,005h,004h,09ch,0a0h,003h,00fh,0bch,0bch	; 5d7f  ................
	defb 0bch,004h,004h,0a4h,0a8h,003h,001h,09ch,0a0h,003h,001h,0ach,0b0h,0ach,0b4h,003h	; 5d8f  ................
	defb 00ch,06ch,06ch,000h,001h,0c0h,0c0h,000h,001h,008h,008h,000h,001h,0b8h,0b8h,000h	; 5d9f  .ll.............
	defb 001h,07ch,07ch,000h,001h,0bch,0bch,003h,001h,0c8h,0c4h,06ch,003h,001h,080h,084h	; 5daf  .||........l....
	defb 003h,001h,088h,088h,08ch,090h,094h,098h,09ch,0a0h,0a4h,003h,001h,0a8h,0ach,0a8h	; 5dbf  ................
	defb 003h,001h,0b0h,0b4h,0b8h,0b4h,003h,001h,0bch,0c0h,003h,001h,0c4h,0c8h,0cch,0d0h	; 5dcf  ................
	defb 003h,001h,0d4h,0d8h	; 5ddf

; ======================================================================
; CODIGO 0x5de3..0x6366  (1411 bytes)
; ======================================================================


dispara_desde_aqui:		; Crea un enemigo del tipo C en el sitio de la ficha
	ld de,(0c311h)		;5de3   ; 0xC311: ficha: la fila
	jp crea_aire		;5de7

; ----------------------------------------------------------------------
; ===== COMO SE MUEVE CADA TIPO =====
; ----------------------------------------------------------------------
aire_04:		; Baja recto y, a 32 puntos de la nave, se echa a un lado, hacia ella
	call cuenta		;5dea
	or a			;5ded
	jr nz,L_5DF2		;5dee
	ld (hl),03ch		;5df0   ; 60 vueltas
L_5DF2:
	ld a,(0c316h)		;5df2   ; 0xC316: ficha: el paso
	or a			;5df5   ; ya se ha echado a un lado?
	jr nz,aire_04_mueve		;5df6
	ld a,(0c1dah)		;5df8   ; 0xC1DA: la fila de la nave
	ld hl,0c311h		;5dfb   ; 0xC311: ficha: la fila
	sub (hl)			;5dfe   ; la distancia en filas
	cp 020h		;5dff   ; a 32 puntos justos
	jr nz,aire_04_mueve		;5e01
	ld a,(0c1dbh)		;5e03   ; 0xC1DB: la columna de la nave
	ld hl,0c312h		;5e06   ; 0xC312: ficha: la columna
	sub (hl)			;5e09   ; a que lado queda
	ld a,002h		;5e0a   ; a la derecha, 2
	jr nc,L_5E0F		;5e0c
	dec a			;5e0e   ; a la izquierda, 1
L_5E0F:
	ld (0c310h),a		;5e0f   ; 0xC310: ficha: el estado
	dec a			;5e12   ; un punto de lado
	jr nz,L_5E16		;5e13
	dec a			;5e15
L_5E16:
	ld (0c316h),a		;5e16   ; 0xC316: ficha: el paso
aire_04_mueve:
	ld a,(0c310h)		;5e19   ; 0xC310: ficha: el estado
	or a			;5e1c
	jr nz,aire_04_lado		;5e1d   ; ya no baja
	ld hl,0c311h		;5e1f   ; 0xC311: ficha: la fila
	inc (hl)			;5e22   ; un punto abajo
	jr L_5E2D		;5e23
aire_04_lado:
	ld a,(0c316h)		;5e25   ; 0xC316: ficha: el paso
	ld hl,0c312h		;5e28   ; 0xC312: ficha: la columna
	add a,(hl)			;5e2b
	ld (hl),a			;5e2c
L_5E2D:
	ret			;5e2d
aire_05:		; Baja en zigzag: cambia de lado cada 50 vueltas
	call cuenta		;5e2e
	or a			;5e31
	jr nz,aire_05_mueve		;5e32
	ld (hl),032h		;5e34   ; 50 vueltas
	ld hl,0c310h		;5e36   ; 0xC310: ficha: el estado
	inc (hl)			;5e39
	ld a,(hl)			;5e3a
	ld b,a			;5e3b
	cp 002h		;5e3c   ; el tercer estado?
	jr c,aire_05_lado		;5e3e
	ld a,0ffh		;5e40   ; a la izquierda
	ld b,002h		;5e42
aire_05_lado:
	ld hl,0c316h		;5e44   ; 0xC316: ficha: el paso
	ld (hl),a			;5e47
	ld a,b			;5e48
	ld (0c310h),a		;5e49   ; 0xC310: ficha: el estado
aire_05_mueve:
	ld a,(0c316h)		;5e4c   ; 0xC316: ficha: el paso
	ld hl,0c312h		;5e4f   ; 0xC312: ficha: la columna
	add a,(hl)			;5e52
	ld (hl),a			;5e53
	jr aire_baja		;5e54
aire_baja:		; Un punto abajo, y nada mas
	ld hl,0c311h		;5e56   ; 0xC311: ficha: la fila
	inc (hl)			;5e59
	ret			;5e5a
aire_07:		; Baja hacia el lado de la nave y dispara recto cada dos cambios
	call cuenta		;5e5b
	jr nz,aire_07_mueve		;5e5e
	ld a,(0c1dbh)		;5e60   ; 0xC1DB: la columna de la nave
	ld hl,0c312h		;5e63   ; 0xC312: ficha: la columna
	sub (hl)			;5e66   ; a que lado queda
	ld a,001h		;5e67   ; a la derecha
	jr nc,aire_07_lado		;5e69
	ld a,0ffh		;5e6b   ; a la izquierda
aire_07_lado:
	ld (0c316h),a		;5e6d   ; 0xC316: ficha: el paso
	ld a,014h		;5e70   ; 20 vueltas
	ld (0c315h),a		;5e72   ; 0xC315: ficha: la cuenta
	ld a,(0c310h)		;5e75   ; 0xC310: ficha: el estado
	cp 001h		;5e78   ; en el estado 1
	jr nz,aire_07_estado		;5e7a
	ld a,(0c1dah)		;5e7c   ; 0xC1DA: la fila de la nave
	ld hl,0c311h		;5e7f   ; 0xC311: ficha: la fila
	sub (hl)			;5e82
	cp 010h		;5e83   ; a menos de 16 puntos no dispara
	jr c,aire_07_estado		;5e85
	ld c,016h		;5e87   ; un disparo del tipo 0x16
	ld de,(0c311h)		;5e89   ; 0xC311: ficha: la fila
	ld a,00ah		;5e8d   ; diez puntos por delante
	add a,e			;5e8f
	ld e,a			;5e90
	call crea_aire		;5e91
aire_07_estado:
	ld a,(0c310h)		;5e94   ; 0xC310: ficha: el estado
	inc a			;5e97
	cp 002h		;5e98   ; dos dibujos
	jr c,L_5E9D		;5e9a
	xor a			;5e9c
L_5E9D:
	ld (0c310h),a		;5e9d   ; 0xC310: ficha: el estado
aire_07_mueve:
	ld a,(0c316h)		;5ea0   ; 0xC316: ficha: el paso
	ld hl,0c312h		;5ea3   ; 0xC312: ficha: la columna
	add a,(hl)			;5ea6
	ld (hl),a			;5ea7
	jr aire_baja		;5ea8
aire_08:		; Baja disparando cada 60 vueltas; al pasar de largo se da la vuelta y sube
	ld a,(0c310h)		;5eaa   ; 0xC310: ficha: el estado
	or a			;5ead   ; ya sube?
	jr nz,aire_08_mueve		;5eae
	ld a,(0c311h)		;5eb0   ; 0xC311: ficha: la fila
	ld hl,0c1dah		;5eb3   ; 0xC1DA: la fila de la nave
	sub (hl)			;5eb6
	cp 010h		;5eb7   ; a su altura, hasta 16 puntos por debajo
	jr nc,aire_08_mueve		;5eb9
	ld a,001h		;5ebb   ; da la vuelta
	ld (0c310h),a		;5ebd   ; 0xC310: ficha: el estado
aire_08_mueve:
	ld a,(0c310h)		;5ec0   ; 0xC310: ficha: el estado
	or a			;5ec3
	jr z,aire_08_baja		;5ec4
	ld hl,0c311h		;5ec6   ; 0xC311: ficha: la fila
	dec (hl)			;5ec9   ; un punto arriba
	ret			;5eca
aire_08_baja:
	ld a,(0c1dah)		;5ecb   ; 0xC1DA: la fila de la nave
	ld hl,0c311h		;5ece   ; 0xC311: ficha: la fila
	sub (hl)			;5ed1
	call cuenta		;5ed2
	or a			;5ed5
	jr nz,L_5EE7		;5ed6
	ld (hl),03ch		;5ed8   ; 60 vueltas
	ld c,017h		;5eda   ; un disparo del tipo 0x17
	ld de,(0c311h)		;5edc   ; 0xC311: ficha: la fila
	ld a,00ah		;5ee0   ; diez puntos por delante
	add a,e			;5ee2
	ld e,a			;5ee3
	call crea_aire		;5ee4
L_5EE7:
	jp aire_baja		;5ee7
aire_09:		; Baja y, al pasar de largo, sube. Ninguna fase lo saca
	ld a,(0c310h)		;5eea   ; 0xC310: ficha: el estado
	or a			;5eed   ; ya sube?
	jr nz,aire_09_mueve		;5eee
	ld a,(0c311h)		;5ef0   ; 0xC311: ficha: la fila
	ld hl,0c1dah		;5ef3   ; 0xC1DA: la fila de la nave
	sub (hl)			;5ef6
	cp 010h		;5ef7   ; a su altura, hasta 16 puntos por debajo
	jr nc,aire_09_mueve		;5ef9
	ld a,001h		;5efb   ; da la vuelta
	ld (0c310h),a		;5efd   ; 0xC310: ficha: el estado
aire_09_mueve:
	ld hl,0c311h		;5f00   ; 0xC311: ficha: la fila
	ld a,(0c310h)		;5f03   ; 0xC310: ficha: el estado
	or a			;5f06
	jr nz,aire_09_sube		;5f07
	inc (hl)			;5f09   ; abajo
	jr L_5F0D		;5f0a
aire_09_sube:
	dec (hl)			;5f0c
L_5F0D:
	ret			;5f0d
aire_0a:		; Baja y, a la altura de la nave, cruza hacia ella
	ld a,(0c310h)		;5f0e   ; 0xC310: ficha: el estado
	or a			;5f11   ; ya cruza?
	jr nz,aire_0a_mueve		;5f12
	ld a,(0c1dah)		;5f14   ; 0xC1DA: la fila de la nave
	ld hl,0c311h		;5f17   ; 0xC311: ficha: la fila
	sub (hl)			;5f1a
	cp 010h		;5f1b   ; a menos de 16 puntos
	jr c,aire_0a_cruza		;5f1d
	xor a			;5f1f   ; todavia no
	ld (0c316h),a		;5f20   ; 0xC316: ficha: el paso
	jr aire_0a_mueve		;5f23
aire_0a_cruza:
	ld a,(0c1dbh)		;5f25   ; 0xC1DB: la columna de la nave
	ld hl,0c312h		;5f28   ; 0xC312: ficha: la columna
	sub (hl)			;5f2b   ; a que lado queda
	ld a,001h		;5f2c   ; a la derecha
	jr nc,aire_0a_estado		;5f2e
	ld a,0ffh		;5f30   ; a la izquierda
aire_0a_estado:
	ld (0c316h),a		;5f32   ; 0xC316: ficha: el paso
	add a,002h		;5f35   ; el dibujo: 1 o 3
	ld (0c310h),a		;5f37   ; 0xC310: ficha: el estado
aire_0a_mueve:
	or a			;5f3a
	jr nz,aire_0a_lado		;5f3b
	ld hl,0c311h		;5f3d   ; 0xC311: ficha: la fila
	inc (hl)			;5f40   ; un punto abajo
aire_0a_lado:
	ld a,(0c316h)		;5f41   ; 0xC316: ficha: el paso
	ld hl,0c312h		;5f44   ; 0xC312: ficha: la columna
	add a,(hl)			;5f47
	ld (hl),a			;5f48
	ret			;5f49
aire_0b:		; Da vueltas en circulo: un rumbo cada diez vueltas. Ninguna fase lo saca
	ld a,(0c310h)		;5f4a   ; 0xC310: ficha: el estado
	or a			;5f4d
	jr nz,aire_0b_gira		;5f4e
	ld a,001h		;5f50   ; la primera vez
	ld (0c310h),a		;5f52   ; 0xC310: ficha: el estado
	ld a,028h		;5f55   ; 40 vueltas
	ld (0c315h),a		;5f57   ; 0xC315: ficha: la cuenta
aire_0b_gira:
	call cuenta		;5f5a
	or a			;5f5d
	jr nz,aire_rumbo_giro		;5f5e
	ld hl,0c316h		;5f60   ; 0xC316: ficha: el paso
	inc (hl)			;5f63
	ld a,(hl)			;5f64
	cp 008h		;5f65   ; ocho rumbos
	jr nz,aire_0b_cuenta		;5f67
	xor a			;5f69
	ld (hl),a			;5f6a
	ld (0c310h),a		;5f6b   ; 0xC310: ficha: el estado
aire_0b_cuenta:
	ld a,00ah		;5f6e
	push hl			;5f70
	ld hl,0c315h		;5f71   ; 0xC315: ficha: la cuenta
	ld (hl),00ah		;5f74   ; diez vueltas
	pop hl			;5f76
aire_rumbo_giro:
	ld de,06366h		;5f77   ; los ocho pasos en circulo
aire_rumbo:		; Suma a la ficha el paso 0xC316 de la tabla DE: fila y columna
	ld a,(0c316h)		;5f7a   ; 0xC316: ficha: el paso
aire_rumbo_a:		; Lo mismo con el paso A
	ld h,000h		;5f7d
	ld l,a			;5f7f
	add hl,hl			;5f80   ; dos bytes por paso
	add hl,de			;5f81
	ld de,0c311h		;5f82   ; la fila
	ld a,(de)			;5f85
	add a,(hl)			;5f86
	ld (de),a			;5f87
	inc hl			;5f88
	inc de			;5f89   ; la columna
	ld a,(de)			;5f8a
	add a,(hl)			;5f8b
	ld (de),a			;5f8c
	ret			;5f8d
aire_0c:		; Baja disparando cada 80 vueltas
	call cuenta		;5f8e
	or a			;5f91
	jr nz,aire_0c_baja		;5f92
	ld (hl),028h		;5f94   ; 40 vueltas
	ld a,(0c310h)		;5f96   ; 0xC310: ficha: el estado
	inc a			;5f99
	cp 002h		;5f9a   ; dos dibujos
	jr c,aire_0c_estado		;5f9c
	xor a			;5f9e
aire_0c_estado:
	ld (0c310h),a		;5f9f   ; 0xC310: ficha: el estado
	dec a			;5fa2
	jr nz,aire_0c_baja		;5fa3   ; una de cada dos
	ld c,017h		;5fa5   ; un disparo del tipo 0x17
	ld de,(0c311h)		;5fa7   ; 0xC311: ficha: la fila
	ld a,008h		;5fab   ; ocho puntos por delante
	add a,e			;5fad
	ld e,a			;5fae
	call crea_aire		;5faf
aire_0c_baja:
	jp aire_baja		;5fb2
aire_0d:		; Baja y dispara una vez, a 90 puntos de la nave. Ninguna fase lo saca
	call cuenta		;5fb5
	or a			;5fb8
	jr nz,aire_0d_mira		;5fb9
	ld (hl),028h		;5fbb   ; 40 vueltas
	ld a,(0c310h)		;5fbd   ; 0xC310: ficha: el estado
	inc a			;5fc0
	cp 002h		;5fc1   ; dos dibujos
	jr c,aire_0d_estado		;5fc3
	xor a			;5fc5
aire_0d_estado:
	ld (0c310h),a		;5fc6   ; 0xC310: ficha: el estado
aire_0d_mira:
	ld a,(0c1dah)		;5fc9   ; 0xC1DA: la fila de la nave
	ld hl,0c311h		;5fcc   ; 0xC311: ficha: la fila
	sub (hl)			;5fcf
	cp 05ah		;5fd0   ; 90 puntos justos
	jr nz,L_5FE1		;5fd2
	ld c,017h		;5fd4   ; un disparo del tipo 0x17
	ld de,(0c311h)		;5fd6   ; 0xC311: ficha: la fila
	ld a,00ah		;5fda   ; diez puntos por delante
	add a,e			;5fdc
	ld e,a			;5fdd
	call crea_aire		;5fde
L_5FE1:
	jp aire_baja		;5fe1
aire_0e:		; Se para a 100 puntos de la nave y suelta tres disparos por vuelta mientras queden fichas libres
	call cuenta		;5fe4
	or a			;5fe7
	jr nz,aire_0e_mira		;5fe8
	ld (hl),028h		;5fea   ; 40 vueltas
	ld a,(0c310h)		;5fec   ; 0xC310: ficha: el estado
	inc a			;5fef
	cp 002h		;5ff0   ; dos dibujos
	jr c,aire_0e_estado		;5ff2
	xor a			;5ff4
aire_0e_estado:
	ld (0c310h),a		;5ff5   ; 0xC310: ficha: el estado
aire_0e_mira:
	ld a,(0c315h)		;5ff8   ; 0xC315: ficha: la cuenta
	cp 029h		;5ffb   ; con la cuenta por encima de 40 esta parado
	jr c,aire_0e_baja		;5ffd
	srl a		;5fff   ; la cuenta entre 32: vale 3 de la 127 a la 96
	srl a		;6001
	srl a		;6003
	srl a		;6005
	srl a		;6007
	and 003h		;6009
	cp 003h		;600b   ; 32 vueltas seguidas
	jr nz,aire_0e_baja		;600d
	call rafaga		;600f   ; tres disparos en cada una
	jr L_6028		;6012
aire_0e_baja:
	ld a,(0c1dah)		;6014   ; 0xC1DA: la fila de la nave
	ld hl,0c311h		;6017   ; 0xC311: ficha: la fila
	sub (hl)			;601a
	cp 064h		;601b   ; 100 puntos justos
	jr nz,aire_0e_mueve		;601d
	ld a,0c8h		;601f   ; se para 160 vueltas
	ld (0c315h),a		;6021   ; 0xC315: ficha: la cuenta
aire_0e_mueve:
	ld hl,0c311h		;6024   ; 0xC311: ficha: la fila
	inc (hl)			;6027
L_6028:
	ret			;6028
rafaga:		; Tres disparos del tipo 0x18, a la derecha, en medio y a la izquierda
	ld c,018h		;6029
	ld de,(0c311h)		;602b   ; 0xC311: ficha: la fila
	ld a,012h		;602f   ; 18 puntos a la derecha
	add a,d			;6031
	ld d,a			;6032
	ld a,00ah		;6033   ; diez por delante
	add a,e			;6035
	ld e,a			;6036
	call crea_aire		;6037
	ld c,018h		;603a   ; en medio
	ld de,(0c311h)		;603c   ; 0xC311: ficha: la fila
	ld a,00ah		;6040   ; diez por delante
	add a,e			;6042
	ld e,a			;6043
	call crea_aire		;6044
	ld c,018h		;6047   ; 18 puntos a la izquierda
	ld de,(0c311h)		;6049   ; 0xC311: ficha: la fila
	ld a,0eeh		;604d
	add a,d			;604f
	ld d,a			;6050
	ld a,00ah		;6051   ; diez por delante
	add a,e			;6053
	ld e,a			;6054
	jp crea_aire		;6055
aire_0f:		; Gira en circulo, 20 vueltas por rumbo y 50 el primero. Ninguna fase lo saca con este numero
	ld a,(0c310h)		;6058   ; 0xC310: ficha: el estado
	or a			;605b   ; la primera vez
	jr nz,aire_0f_gira		;605c
	xor a			;605e
	ld (0c316h),a		;605f   ; 0xC316: ficha: el paso
	ld a,032h		;6062   ; 50 vueltas
	ld (0c315h),a		;6064   ; 0xC315: ficha: la cuenta
aire_0f_gira:
	ld hl,0c315h		;6067   ; 0xC315: ficha: la cuenta
	dec (hl)			;606a
	ld a,(hl)			;606b
	or a			;606c
	jr nz,aire_0f_dibujo		;606d
	ld a,014h		;606f   ; 20 vueltas
	ld (hl),a			;6071
	ld hl,0c316h		;6072   ; 0xC316: ficha: el paso
	inc (hl)			;6075   ; el rumbo siguiente
aire_0f_dibujo:
	ld a,(0c315h)		;6076   ; 0xC315: ficha: la cuenta
	and 001h		;6079   ; un dibujo cada vuelta
	jr nz,aire_0f_otro		;607b
	ld a,001h		;607d
	jr aire_0f_rumbo		;607f
aire_0f_otro:
	ld a,002h		;6081
aire_0f_rumbo:
	ld (0c310h),a		;6083   ; 0xC310: ficha: el estado
	ld hl,0c316h		;6086   ; 0xC316: ficha: el paso
	ld a,(hl)			;6089
	cp 008h		;608a   ; ocho rumbos
	jr c,aire_0f_mueve		;608c
	xor a			;608e
	ld (hl),a			;608f
	ld hl,0c310h		;6090   ; 0xC310: ficha: el estado
	ld (hl),a			;6093
aire_0f_mueve:
	ld de,06366h		;6094
	jp aire_rumbo		;6097
aire_10:		; Baja y suelta dos enemigos del tipo 0x19, en las filas 100 y 120
	call cuenta		;609a
	or a			;609d
	jr nz,aire_10_mira		;609e
	ld (hl),005h		;60a0   ; cinco vueltas
	ld a,(0c310h)		;60a2   ; 0xC310: ficha: el estado
	inc a			;60a5
	cp 002h		;60a6   ; dos dibujos
	jr c,aire_10_estado		;60a8
	xor a			;60aa
aire_10_estado:
	ld (0c310h),a		;60ab   ; 0xC310: ficha: el estado
aire_10_mira:
	ld a,(0c311h)		;60ae   ; 0xC311: ficha: la fila
	cp 064h		;60b1   ; la fila 100
	jr nz,aire_10_segunda		;60b3
	ld c,019h		;60b5   ; el tipo 0x19
	call dispara_desde_aqui		;60b7
aire_10_segunda:
	cp 078h		;60ba   ; la fila 120
	jr nz,aire_10_baja		;60bc
	ld c,019h		;60be   ; el tipo 0x19
	call dispara_desde_aqui		;60c0
aire_10_baja:
	jp aire_baja		;60c3
aire_11:		; Baja a tirones, sin disparar. Ninguna fase lo saca
	call cuenta		;60c6
	or a			;60c9
	jr nz,aire_11_baja		;60ca
	ld (hl),014h		;60cc   ; 20 vueltas
	ld a,(0c310h)		;60ce   ; 0xC310: ficha: el estado
	inc a			;60d1
	cp 002h		;60d2   ; dos dibujos
	jr c,aire_11_estado		;60d4
	xor a			;60d6
aire_11_estado:
	ld (0c310h),a		;60d7   ; 0xC310: ficha: el estado
aire_11_baja:
	ld a,(0c315h)		;60da   ; 0xC315: ficha: la cuenta
	and 002h		;60dd   ; dos vueltas si y dos no
	ret nz			;60df
	jp aire_baja		;60e0
aire_12:		; Baja a tirones, con cuatro dibujos y sin disparar
	call cuenta		;60e3
	or a			;60e6
	jr nz,aire_12_baja		;60e7
	ld (hl),014h		;60e9   ; 20 vueltas
	ld a,(0c310h)		;60eb   ; 0xC310: ficha: el estado
	inc a			;60ee
	cp 004h		;60ef   ; cuatro dibujos
	jr c,aire_12_estado		;60f1
	xor a			;60f3
aire_12_estado:
	ld (0c310h),a		;60f4   ; 0xC310: ficha: el estado
aire_12_baja:
	ld a,(0c315h)		;60f7   ; 0xC315: ficha: la cuenta
	and 002h		;60fa   ; dos vueltas si y dos no
	ret nz			;60fc
	jp aire_baja		;60fd
aire_1a:		; Baja a tirones y dispara a la nave cada 70 vueltas
	call cuenta		;6100
	or a			;6103
	jr nz,aire_1a_baja		;6104
	ld (hl),023h		;6106   ; 35 vueltas
	ld a,(0c310h)		;6108   ; 0xC310: ficha: el estado
	inc a			;610b
	cp 002h		;610c   ; dos dibujos
	jr c,aire_1a_estado		;610e
	xor a			;6110
aire_1a_estado:
	ld (0c310h),a		;6111   ; 0xC310: ficha: el estado
	cp 001h		;6114
	jr nz,aire_1a_baja		;6116
	ld c,013h		;6118   ; el disparo apuntado
	ld de,(0c311h)		;611a   ; 0xC311: ficha: la fila
	ld a,00ah		;611e   ; diez puntos por delante
	add a,e			;6120
	ld e,a			;6121
	call crea_aire		;6122
aire_1a_baja:
	ld a,(0c315h)		;6125   ; 0xC315: ficha: la cuenta
	and 002h		;6128   ; dos vueltas si y dos no
	jr nz,aire_1a_fin		;612a
	ld hl,0c311h		;612c   ; 0xC311: ficha: la fila
	inc (hl)			;612f
aire_1a_fin:
	ret			;6130
aire_1b:		; Como el tipo 3. Tiene un disparo a 48 puntos de la nave que nunca sale: pide el estado 0 y 0x6330 acaba de quitarlo
	call aire_03		;6131
	ld a,(0c310h)		;6134   ; 0xC310: ficha: el estado
	or a			;6137   ; el estado 0 dura una vuelta y ya ha pasado: siempre salta
	jr nz,aire_1b_fin		;6138
	ld a,(0c1dah)		;613a   ; 0xC1DA: la fila de la nave
	ld hl,0c311h		;613d   ; 0xC311: ficha: la fila
	sub (hl)			;6140
	cp 030h		;6141   ; a 48 puntos justos
	jr nz,aire_1b_fin		;6143
	ld c,013h		;6145   ; el disparo apuntado
	call dispara_desde_aqui		;6147
aire_1b_fin:
	ret			;614a
aire_1c:		; Se mueve como el tipo 0x0F
	jp aire_0f		;614b
aire_1d:		; Baja a tirones y suelta dos disparos del tipo 0x21 cada 30 vueltas, uno a cada lado
	ld hl,0c315h		;614e   ; 0xC315: ficha: la cuenta
	dec (hl)			;6151
	ld a,(hl)			;6152
	or a			;6153
	jr nz,aire_1d_baja		;6154
	ld (hl),01eh		;6156   ; 30 vueltas
	ld a,(0c310h)		;6158   ; 0xC310: ficha: el estado
	inc a			;615b
	cp 004h		;615c   ; cuatro dibujos
	jr c,aire_1d_dispara		;615e
	xor a			;6160
aire_1d_dispara:
	ld (0c310h),a		;6161   ; 0xC310: ficha: el estado
	ld c,021h		;6164   ; el tipo 0x21
	ld de,(0c311h)		;6166   ; 0xC311: ficha: la fila
	ld a,012h		;616a   ; 18 puntos a la derecha
	add a,d			;616c
	ld d,a			;616d
	ld a,00ah		;616e   ; diez por delante
	add a,e			;6170
	ld e,a			;6171
	call crea_aire		;6172
	ld c,021h		;6175   ; el tipo 0x21
	ld de,(0c311h)		;6177   ; 0xC311: ficha: la fila
	ld a,0eeh		;617b   ; 18 puntos a la izquierda
	add a,d			;617d
	ld d,a			;617e
	ld a,00ah		;617f   ; diez por delante
	add a,e			;6181
	ld e,a			;6182
	call crea_aire		;6183
aire_1d_baja:
	ld a,(0c315h)		;6186   ; 0xC315: ficha: la cuenta
	and 002h		;6189   ; dos vueltas si y dos no
	ret nz			;618b
	jp aire_baja		;618c
aire_1e:		; Baja hasta la altura de la nave, le dispara y sube
	ld a,(0c310h)		;618f   ; 0xC310: ficha: el estado
	or a			;6192   ; ya sube?
	jr nz,aire_1e_mueve		;6193
	ld a,(0c311h)		;6195   ; 0xC311: ficha: la fila
	ld hl,0c1dah		;6198   ; 0xC1DA: la fila de la nave
	sub (hl)			;619b
	cp 020h		;619c   ; a su altura, hasta 32 puntos por debajo
	jr nc,aire_1e_mueve		;619e
	ld a,001h		;61a0
	ld (0c310h),a		;61a2   ; 0xC310: ficha: el estado
	ld c,013h		;61a5   ; el disparo apuntado
	ld de,(0c311h)		;61a7   ; 0xC311: ficha: la fila
	ld a,00ah		;61ab   ; diez puntos por delante
	add a,e			;61ad
	ld e,a			;61ae
	call crea_aire		;61af
aire_1e_mueve:
	ld hl,0c311h		;61b2   ; 0xC311: ficha: la fila
	ld a,(0c310h)		;61b5   ; 0xC310: ficha: el estado
	or a			;61b8
	jr nz,aire_1e_sube		;61b9
	inc (hl)			;61bb   ; un punto abajo
	ret			;61bc
aire_1e_sube:
	dec (hl)			;61bd
	ret			;61be
aire_1f:		; Como el tipo 7, con cuatro dibujos y el disparo del tipo 0x17
	call cuenta		;61bf
	jp nz,aire_lado_y_baja		;61c2
	ld a,(0c1dbh)		;61c5   ; 0xC1DB: la columna de la nave
	ld hl,0c312h		;61c8   ; 0xC312: ficha: la columna
	sub (hl)			;61cb   ; a que lado queda
	ld a,001h		;61cc   ; a la derecha
	jr nc,aire_1f_lado		;61ce
	ld a,0ffh		;61d0   ; a la izquierda
aire_1f_lado:
	ld (0c316h),a		;61d2   ; 0xC316: ficha: el paso
	ld a,014h		;61d5   ; 20 vueltas
	ld (0c315h),a		;61d7   ; 0xC315: ficha: la cuenta
	ld a,(0c310h)		;61da   ; 0xC310: ficha: el estado
	cp 001h		;61dd   ; en el estado 1
	jr nz,aire_1f_estado		;61df
	ld a,(0c1dah)		;61e1   ; 0xC1DA: la fila de la nave
	ld hl,0c311h		;61e4   ; 0xC311: ficha: la fila
	sub (hl)			;61e7
	cp 010h		;61e8   ; a menos de 16 puntos no dispara
	jr c,aire_1f_estado		;61ea
	ld c,017h		;61ec   ; un disparo del tipo 0x17
	ld de,(0c311h)		;61ee   ; 0xC311: ficha: la fila
	ld a,00ah		;61f2   ; diez puntos por delante
	add a,e			;61f4
	ld e,a			;61f5
	call crea_aire		;61f6
aire_1f_estado:
	ld a,(0c310h)		;61f9   ; 0xC310: ficha: el estado
	inc a			;61fc
	cp 004h		;61fd   ; cuatro dibujos
	jr c,aire_1f_mueve		;61ff
	xor a			;6201
aire_1f_mueve:
	ld (0c310h),a		;6202   ; 0xC310: ficha: el estado
	ld a,(0c316h)		;6205   ; 0xC316: ficha: el paso
	ld hl,0c312h		;6208   ; 0xC312: ficha: la columna
	add a,(hl)			;620b
	ld (hl),a			;620c
	jp aire_baja		;620d
aire_20:		; Como el tipo 0x1F, con dos dibujos
	call cuenta		;6210
	jr nz,aire_lado_y_baja		;6213
	ld a,(0c1dbh)		;6215   ; 0xC1DB: la columna de la nave
	ld hl,0c312h		;6218   ; 0xC312: ficha: la columna
	sub (hl)			;621b   ; a que lado queda
	ld a,001h		;621c   ; a la derecha
	jr nc,aire_20_lado		;621e
	ld a,0ffh		;6220   ; a la izquierda
aire_20_lado:
	ld (0c316h),a		;6222   ; 0xC316: ficha: el paso
	ld a,014h		;6225   ; 20 vueltas
	ld (0c315h),a		;6227   ; 0xC315: ficha: la cuenta
	ld a,(0c310h)		;622a   ; 0xC310: ficha: el estado
	cp 001h		;622d   ; en el estado 1
	jr nz,aire_20_estado		;622f
	ld a,(0c1dah)		;6231   ; 0xC1DA: la fila de la nave
	ld hl,0c311h		;6234   ; 0xC311: ficha: la fila
	sub (hl)			;6237
	cp 010h		;6238   ; a menos de 16 puntos no dispara
	jr c,aire_20_estado		;623a
	ld c,017h		;623c   ; un disparo del tipo 0x17
	ld de,(0c311h)		;623e   ; 0xC311: ficha: la fila
	ld a,00ah		;6242   ; diez puntos por delante
	add a,e			;6244
	ld e,a			;6245
	call crea_aire		;6246
aire_20_estado:
	ld a,(0c310h)		;6249   ; 0xC310: ficha: el estado
	inc a			;624c
	cp 002h		;624d   ; dos dibujos
	jr c,aire_20_guarda		;624f
	xor a			;6251
aire_20_guarda:
	ld (0c310h),a		;6252   ; 0xC310: ficha: el estado
aire_lado_y_baja:		; Un punto de lado y otro abajo
	ld a,(0c316h)		;6255   ; 0xC316: ficha: el paso
	ld hl,0c312h		;6258   ; 0xC312: ficha: la columna
	add a,(hl)			;625b
	ld (hl),a			;625c
	jp aire_baja		;625d
aire_13:		; El disparo apuntado: al nacer toma el rumbo de la nave y ya no lo cambia. Vale 300 puntos y se puede derribar
	ld a,(0c310h)		;6260   ; 0xC310: ficha: el estado
	cp 001h		;6263   ; ya tiene rumbo?
	jr z,aire_13_vuela		;6265
	call rumbo_a_nave		;6267   ; el rumbo hacia la nave
	ld (0c316h),a		;626a   ; 0xC316: ficha: el paso
	ld a,001h		;626d   ; ya lo tiene
	ld (0c310h),a		;626f   ; 0xC310: ficha: el estado
	ret			;6272
aire_13_vuela:
	ld de,06376h		;6273   ; los ocho pasos
	jp aire_rumbo		;6276
aire_14:		; Un disparo que baja recto, dos puntos por vuelta
	ld hl,0c311h		;6279   ; 0xC311: ficha: la fila
	inc (hl)			;627c
	inc (hl)			;627d
	ret			;627e
aire_21:		; Un disparo recto que gira: tres dibujos, dos puntos por vuelta
	ld a,(0c310h)		;627f   ; 0xC310: ficha: el estado
	inc a			;6282
	cp 003h		;6283   ; tres dibujos
	jr c,aire_21_baja		;6285
	xor a			;6287
aire_21_baja:
	ld (0c310h),a		;6288   ; 0xC310: ficha: el estado
	ld hl,0c311h		;628b   ; 0xC311: ficha: la fila
	inc (hl)			;628e
	inc (hl)			;628f
	ret			;6290
aire_19:		; Lo que suelta el tipo 0x10: sube, se abre hacia el lado de la nave, cae en diagonal diez vueltas y luego recto
	ld a,(0c310h)		;6291   ; 0xC310: ficha: el estado
	push af			;6294
	or a			;6295
	jr nz,aire_19_abre		;6296   ; el estado 0, sube
	ld a,(0c316h)		;6298   ; 0xC316: ficha: el paso
	or a			;629b
	jr nz,aire_19_sube		;629c   ; ya tiene lado?
	ld a,(0c1dbh)		;629e   ; 0xC1DB: la columna de la nave
	ld hl,0c312h		;62a1   ; 0xC312: ficha: la columna
	sub (hl)			;62a4   ; a que lado queda
	ld a,001h		;62a5   ; a la derecha
	jr nc,aire_19_lado		;62a7
	ld a,0ffh		;62a9   ; a la izquierda
aire_19_lado:
	ld (0c316h),a		;62ab   ; 0xC316: ficha: el paso
	ld a,014h		;62ae   ; 20 vueltas
	ld (0c315h),a		;62b0   ; 0xC315: ficha: la cuenta
aire_19_sube:
	call cuenta		;62b3
	jr nz,aire_19_arriba		;62b6
	ld a,(0c310h)		;62b8   ; 0xC310: ficha: el estado
	inc a			;62bb
	ld (0c310h),a		;62bc   ; 0xC310: ficha: el estado
	ld a,01eh		;62bf   ; 30 vueltas
	ld (0c315h),a		;62c1   ; 0xC315: ficha: la cuenta
aire_19_arriba:
	ld hl,0c311h		;62c4   ; 0xC311: ficha: la fila
	dec (hl)			;62c7
aire_19_abre:
	pop af			;62c8
	push af			;62c9
	cp 001h		;62ca   ; el estado 1, se abre
	jr nz,aire_19_vaiven		;62cc
	ld a,(0c316h)		;62ce   ; 0xC316: ficha: el paso
	ld hl,0c312h		;62d1   ; 0xC312: ficha: la columna
	add a,(hl)			;62d4
	ld (hl),a			;62d5
	ld hl,0c311h		;62d6   ; 0xC311: ficha: la fila
	ld a,(0c315h)		;62d9   ; 0xC315: ficha: la cuenta
	dec a			;62dc
	ld (0c315h),a		;62dd   ; 0xC315: ficha: la cuenta
	cp 014h		;62e0   ; las diez primeras sube y luego baja
	jr nc,aire_19_abre_sube		;62e2
	inc (hl)			;62e4   ; baja
	jr aire_19_abre_fin		;62e5
aire_19_abre_sube:
	dec (hl)			;62e7
aire_19_abre_fin:
	or a			;62e8
	jr nz,aire_19_vaiven		;62e9
	ld a,(0c310h)		;62eb   ; 0xC310: ficha: el estado
	inc a			;62ee
	ld (0c310h),a		;62ef   ; 0xC310: ficha: el estado
	ld a,014h		;62f2   ; 20 vueltas
	ld (0c315h),a		;62f4   ; 0xC315: ficha: la cuenta
aire_19_vaiven:
	pop af			;62f7
	cp 002h		;62f8   ; el estado 2, se mece
	jr nz,aire_19_fin		;62fa
	call cuenta		;62fc
	jr nz,aire_19_mece		;62ff
	ld a,(0c316h)		;6301   ; 0xC316: ficha: el paso
	neg		;6304   ; el paso, al reves; ya no se usa
	ld (0c316h),a		;6306   ; 0xC316: ficha: el paso
	jr aire_19_cambia		;6309
aire_19_mece:
	cp 00ah		;630b   ; las diez ultimas, sin lado
	jr c,aire_19_baja		;630d
	ld a,(0c316h)		;630f   ; 0xC316: ficha: el paso
	ld hl,0c312h		;6312   ; 0xC312: ficha: la columna
	add a,(hl)			;6315
	ld (hl),a			;6316
aire_19_baja:
	jp aire_baja		;6317
aire_19_fin:
	ret			;631a
aire_19_cambia:
	ld a,002h		;631b
	ld (0c315h),a		;631d   ; dos vueltas
	ld hl,0c316h		;6320   ; y el paso, uno menos
	dec (hl)			;6323
	or a			;6324   ; A vale 2: nunca es cero y lo de abajo no se ejecuta
	jr nz,aire_19_vuelve		;6325
	ld a,028h		;6327   ; (nunca llega aqui)
	ld (0c316h),a		;6329   ; 0xC316: ficha: el paso
	jp aire_baja		;632c
aire_19_vuelve:
	ret			;632f
aire_03:		; Baja recto 64 vueltas y luego da circulos: 24 vueltas por rumbo, y 96 bajando entre uno y otro
	ld a,(0c310h)		;6330   ; 0xC310: ficha: el estado
	or a			;6333
	jr z,aire_03_empieza		;6334   ; la primera vez
	dec a			;6336
	ld de,06366h		;6337   ; los ocho pasos en circulo
	call aire_rumbo_a		;633a
	call cuenta_atras		;633d
	or a			;6340
	jr nz,aire_03_fin		;6341
	ld a,018h		;6343   ; 24 vueltas
	ld (0c315h),a		;6345   ; 0xC315: ficha: la cuenta
	ld a,(0c310h)		;6348   ; 0xC310: ficha: el estado
	inc a			;634b
	cp 009h		;634c   ; dio la vuelta entera?
	jr nz,aire_03_estado		;634e
	ld a,060h		;6350   ; 96 vueltas
	ld (0c315h),a		;6352   ; 0xC315: ficha: la cuenta
	ld a,001h		;6355
aire_03_estado:
	ld (0c310h),a		;6357   ; 0xC310: ficha: el estado
aire_03_fin:
	ret			;635a
aire_03_empieza:
	ld a,040h		;635b   ; 64 vueltas bajando
	ld (0c315h),a		;635d   ; 0xC315: ficha: la cuenta
	ld a,001h		;6360
	ld (0c310h),a		;6362   ; 0xC310: ficha: el estado
	ret			;6365

; ----------------------------------------------------------------------
; DATOS circulo: Los ocho pasos de una vuelta, fila y columna: abajo, abajo
;   izquierda, izquierda, arriba izquierda, arriba, arriba derecha... Empieza
;   bajando
;   0x6366..0x6376  (16 bytes)
DATA_circulo:
	defb 001h,000h	; 6366
	defb 001h,0ffh	; 6368
	defb 000h,0ffh	; 636a
	defb 0ffh,0ffh	; 636c
	defb 0ffh,000h	; 636e
	defb 0ffh,001h	; 6370
	defb 000h,001h	; 6372
	defb 001h,001h	; 6374

; ----------------------------------------------------------------------
; DATOS pasos_rumbo: El paso de cada rumbo de 0x594A, fila y columna:
;   izquierda, arriba izquierda, arriba, arriba derecha, derecha, abajo
;   derecha, abajo, abajo izquierda
;   0x6376..0x6386  (16 bytes)
DATA_pasos_rumbo:
	defb 000h,0ffh	; 6376
	defb 0ffh,0ffh	; 6378
	defb 0ffh,000h	; 637a
	defb 0ffh,001h	; 637c
	defb 000h,001h	; 637e
	defb 001h,001h	; 6380
	defb 001h,000h	; 6382
	defb 001h,0ffh	; 6384

; ======================================================================
; CODIGO 0x6386..0x6426  (160 bytes)
; ======================================================================


aire_02:		; Baja de dos en dos hasta la fila 64, dispara a la nave y se va por donde vino
	ld a,(0c310h)		;6386   ; 0xC310: ficha: el estado
	cp 002h		;6389   ; ya sube?
	jr nc,aire_02_sube		;638b
	ld hl,0c311h		;638d   ; dos puntos abajo
	inc (hl)			;6390
	inc (hl)			;6391
	ld a,(hl)			;6392
	cp 040h		;6393   ; la fila 64
	jr nz,aire_02_baja		;6395
	ld a,002h		;6397   ; a subir
	ld (0c310h),a		;6399   ; 0xC310: ficha: el estado
	ld c,013h		;639c   ; el disparo apuntado
	call dispara_desde_aqui		;639e
aire_02_baja:
	ld hl,0c315h		;63a1   ; 0xC315: ficha: la cuenta
	ld a,(hl)			;63a4
	cp 001h		;63a5
	jr c,L_63AB		;63a7
	dec a			;63a9
	ld (hl),a			;63aa
L_63AB:
	or a			;63ab
	jr nz,aire_02_fin		;63ac
	ld (hl),004h		;63ae   ; cuatro vueltas por dibujo
	ld a,(0c310h)		;63b0   ; 0xC310: ficha: el estado
	inc a			;63b3
	and 001h		;63b4   ; dos dibujos
	ld (0c310h),a		;63b6   ; 0xC310: ficha: el estado
aire_02_fin:
	ret			;63b9
aire_02_sube:
	ld hl,0c311h		;63ba   ; dos puntos arriba
	dec (hl)			;63bd
	dec (hl)			;63be
	call cuenta_atras		;63bf
	or a			;63c2
	jr nz,aire_02_nada		;63c3
	ld a,004h		;63c5   ; cuatro vueltas por dibujo
	ld (0c315h),a		;63c7   ; 0xC315: ficha: la cuenta
	ld a,(0c310h)		;63ca   ; 0xC310: ficha: el estado
	inc a			;63cd
	cp 004h		;63ce   ; los dibujos 2 y 3
	jr nz,aire_02_estado		;63d0
	ld a,002h		;63d2
aire_02_estado:
	ld (0c310h),a		;63d4   ; 0xC310: ficha: el estado
aire_02_nada:
	ret			;63d7
aire_01:		; Baja hasta la fila 64 y desde ahi cae en diagonal hacia el lado de la nave
	ld a,(0c310h)		;63d8   ; 0xC310: ficha: el estado
	cp 003h		;63db   ; ya va en diagonal?
	jr nc,aire_01_diagonal		;63dd
	inc a			;63df
	cp 003h		;63e0   ; tres dibujos
	jr nz,aire_01_estado		;63e2
	xor a			;63e4
aire_01_estado:
	ld (0c310h),a		;63e5   ; 0xC310: ficha: el estado
	ld hl,0c311h		;63e8   ; un punto abajo
	inc (hl)			;63eb
	ld a,(hl)			;63ec
	cp 040h		;63ed   ; la fila 64
	jr nz,aire_01_fin		;63ef
	ld a,003h		;63f1
	ld (0c310h),a		;63f3   ; 0xC310: ficha: el estado
	ld hl,0c1dbh		;63f6   ; 0xC1DB: la columna de la nave
	ld a,(0c312h)		;63f9   ; a que lado esta la nave
	cp (hl)			;63fc
	jr nc,aire_01_izquierda		;63fd   ; a la izquierda, o justo encima
	ld a,001h		;63ff   ; a la derecha
	jr aire_01_lado		;6401
aire_01_izquierda:
	ld a,0ffh		;6403
aire_01_lado:
	ld (0c316h),a		;6405   ; 0xC316: ficha: el paso
aire_01_fin:
	ret			;6408
aire_01_diagonal:
	ld a,(0c310h)		;6409   ; 0xC310: ficha: el estado
	inc a			;640c
	cp 006h		;640d   ; los dibujos 3, 4 y 5
	jr nz,aire_01_cae		;640f
	ld a,003h		;6411
aire_01_cae:
	ld (0c310h),a		;6413   ; 0xC310: ficha: el estado
	ld a,(0c311h)		;6416   ; 0xC311: ficha: la fila
	inc a			;6419   ; un punto abajo
	ld (0c311h),a		;641a   ; 0xC311: ficha: la fila
	ld a,(0c316h)		;641d   ; y otro de lado
	ld hl,0c312h		;6420   ; 0xC312: ficha: la columna
	add a,(hl)			;6423
	ld (hl),a			;6424
	ret			;6425

; ----------------------------------------------------------------------
; DATOS sprites_comunes: Los sprites 0x00-0x7C: la nave, los disparos, los
;   premios, la explosion y los enemigos que salen en mas de una fase
;   0x6426..0x6826  (1024 bytes)

; ----------------------------------------------------------------------
; ===== LOS SPRITES =====
; ----------------------------------------------------------------------
DATA_sprites_comunes:
	defb 001h,003h,003h,016h,014h,01dh,015h,015h,034h,077h,0f6h,0f5h,0fdh,0f8h,006h,006h,080h,0c0h,0c0h,048h,028h,0b8h,0a8h,0a8h,02ch,0eeh,06fh,0afh,0bfh,01fh,060h,060h	; 6426  ........4w.........H(...,.o...``
	defb 001h,003h,003h,017h,017h,01fh,01fh,01fh,03fh,07fh,0ffh,0ffh,0ffh,0ffh,006h,006h,080h,0c0h,0c0h,0c8h,0e8h,0f8h,0f8h,0f8h,0fch,0feh,0ffh,0ffh,0ffh,0ffh,060h,060h	; 6446  ........?.....................``
	defb 000h,000h,000h,000h,000h,000h,000h,060h,060h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,006h,006h,000h,000h,000h,000h,000h,000h,000h	; 6466  .......``.......................
	defb 040h,040h,060h,020h,040h,040h,060h,020h,040h,040h,060h,020h,040h,040h,060h,020h,002h,002h,006h,004h,002h,002h,006h,004h,002h,002h,006h,004h,002h,002h,006h,004h	; 6486  @@` @@` @@` @@` ................
	defb 07fh,0bfh,0c0h,0cfh,0dfh,0d8h,0d8h,0dfh,0cfh,0c0h,0d8h,0dfh,0cfh,0c0h,0bfh,07fh,0feh,0fdh,003h,0f3h,0fbh,01bh,003h,0f3h,0fbh,01bh,01bh,0fbh,0f3h,003h,0fdh,0feh	; 64a6  ................................
	defb 07fh,0bfh,0c0h,0dfh,0dfh,0d8h,0d8h,0dfh,0dfh,0d8h,0d8h,0d8h,0d8h,0c0h,0bfh,07fh,0feh,0fdh,003h,0f3h,0fbh,01bh,01bh,0fbh,0f3h,003h,003h,003h,003h,003h,0fdh,0feh	; 64c6  ................................
	defb 07fh,0bfh,0c0h,0dfh,0dfh,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c0h,0bfh,07fh,0feh,0fdh,003h,0fbh,0fbh,083h,083h,083h,083h,083h,083h,083h,083h,003h,0fdh,0feh	; 64e6  ................................
	defb 07fh,0bfh,0c0h,0cfh,0dfh,0d8h,0d8h,0d8h,0d8h,0d8h,0d8h,0dfh,0cfh,0c0h,0bfh,07fh,0feh,0fdh,003h,0f3h,0fbh,01bh,01bh,01bh,01bh,01bh,01bh,0fbh,0f3h,003h,0fdh,0feh	; 6506  ................................
	defb 000h,000h,002h,010h,003h,004h,028h,008h,008h,028h,004h,003h,010h,002h,000h,000h,000h,000h,040h,008h,0c0h,020h,014h,010h,010h,014h,020h,0c0h,008h,040h,000h,000h	; 6526  ......(..(........@.. .... ..@..
	defb 000h,002h,020h,002h,008h,003h,056h,004h,004h,056h,003h,008h,002h,020h,002h,000h,000h,040h,004h,040h,010h,0c0h,06ah,020h,020h,06ah,0c0h,010h,040h,004h,040h,000h	; 6546  .. ...V..V... ...@.@..j  j..@.@.
	defb 004h,040h,002h,010h,000h,080h,021h,003h,003h,021h,080h,000h,010h,002h,040h,004h,020h,002h,040h,008h,000h,001h,084h,0c0h,0c0h,084h,001h,000h,008h,040h,002h,020h	; 6566  .@....!..!....@. .@..........@. 
	defb 000h,004h,020h,000h,000h,040h,000h,000h,000h,000h,040h,000h,000h,020h,004h,000h,000h,020h,004h,000h,000h,002h,000h,000h,000h,000h,002h,000h,000h,004h,020h,000h	; 6586  .. ..@....@.. ... ............ .
	defb 007h,01dh,031h,061h,041h,0c1h,081h,0ffh,0ffh,081h,0c1h,041h,061h,031h,01dh,007h,0e0h,0b8h,08ch,086h,082h,083h,081h,0ffh,0ffh,081h,083h,082h,086h,08ch,0b8h,0e0h	; 65a6  ..1aA......Aa1..................
	defb 007h,01ch,036h,066h,043h,0c3h,081h,083h,08fh,0bdh,0f0h,040h,060h,030h,01ch,007h,0e0h,038h,00ch,006h,002h,00fh,0bdh,0f1h,0c1h,081h,0c3h,0c2h,066h,06ch,038h,0e0h	; 65c6  ..6fC......@`0...8..........fl8.
	defb 007h,01ch,030h,060h,040h,0f0h,0bdh,08fh,083h,081h,0c3h,043h,066h,036h,01ch,007h,0e0h,038h,06ch,066h,0c2h,0c3h,081h,0c1h,0f1h,0bdh,00fh,002h,006h,00ch,038h,0e0h	; 65e6  ..0`@......Cf6...8lf..........8.
	defb 003h,007h,005h,00dh,00dh,009h,019h,01fh,01fh,019h,009h,00dh,00dh,005h,007h,003h,0c0h,0e0h,0a0h,0b0h,0b0h,090h,098h,0f8h,0f8h,098h,090h,0b0h,0b0h,0a0h,0e0h,0c0h	; 6606  ................................
	defb 001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,001h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h,080h	; 6626  ................................
	defb 001h,007h,007h,000h,001h,005h,00dh,01dh,001h,03eh,03eh,001h,01dh,00dh,005h,001h,080h,0e0h,0e0h,000h,080h,0a0h,0b0h,0b8h,080h,07ch,07ch,080h,0b8h,0b0h,0a0h,080h	; 6646  .........>>..............||.....
	defb 001h,007h,007h,001h,011h,03bh,01dh,00eh,017h,03ah,03ah,017h,00eh,01dh,03bh,011h,080h,0e0h,0e0h,080h,088h,0dch,0b8h,070h,0e8h,05ch,05ch,0e8h,070h,0b8h,0dch,088h	; 6666  .....;...::...;........p.\\.p...
	defb 000h,000h,000h,000h,000h,000h,03fh,0f8h,0f8h,03fh,000h,000h,000h,000h,000h,000h,000h,000h,007h,01fh,01fh,000h,0ffh,07fh,07fh,0ffh,000h,01fh,01fh,007h,000h,000h	; 6686  ......?..?......................
	defb 000h,060h,078h,03ch,03ah,011h,008h,005h,003h,001h,000h,001h,001h,001h,000h,000h,000h,000h,000h,000h,000h,000h,080h,0dch,0eeh,0f7h,0fah,07ch,0b8h,0d0h,0e0h,040h	; 66a6  .`x<:......................|...@
	defb 001h,001h,003h,003h,003h,002h,002h,002h,002h,003h,003h,01bh,01bh,03bh,03bh,03bh,080h,080h,0c0h,0c0h,0c0h,040h,040h,040h,040h,0c0h,0c0h,0d8h,0d8h,0dch,0dch,0dch	; 66c6  .............;;;.....@@@@.......
	defb 000h,000h,000h,000h,000h,000h,001h,03bh,077h,0efh,05fh,03eh,01dh,00bh,007h,002h,000h,006h,01eh,03ch,05ch,088h,010h,0a0h,0c0h,080h,000h,080h,080h,080h,000h,000h	; 66e6  .......;w._>.......<\...........
	defb 000h,000h,0e0h,0f8h,0f8h,000h,0ffh,0feh,0feh,0ffh,000h,0f8h,0f8h,0e0h,000h,000h,000h,000h,000h,000h,000h,000h,0fch,01fh,01fh,0fch,000h,000h,000h,000h,000h,000h	; 6706  ................................
	defb 002h,007h,00bh,01dh,03eh,05fh,0efh,077h,03bh,001h,000h,000h,000h,000h,000h,000h,000h,000h,080h,080h,080h,000h,080h,0c0h,0a0h,010h,088h,05ch,03ch,01eh,006h,000h	; 6726  ....>_.w;..................\<...
	defb 03bh,03bh,03bh,01bh,01bh,003h,003h,002h,002h,002h,002h,003h,003h,003h,001h,001h,0dch,0dch,0dch,0d8h,0d8h,0c0h,0c0h,040h,040h,040h,040h,0c0h,0c0h,0c0h,080h,080h	; 6746  ;;;....................@@@@.....
	defb 000h,000h,001h,001h,001h,000h,001h,003h,005h,008h,011h,03ah,03ch,078h,060h,000h,040h,0e0h,0d0h,0b8h,07ch,0fah,0f7h,0eeh,0dch,080h,000h,000h,000h,000h,000h,000h	; 6766  ...........:<x`.@...|...........
	defb 007h,01ch,030h,060h,043h,0c6h,08ch,088h,088h,08ch,0c6h,043h,060h,030h,01ch,007h,0e0h,038h,00ch,006h,0c2h,063h,031h,011h,011h,031h,063h,0c2h,006h,00ch,038h,0e0h	; 6786  ..0`C......C`0...8...c1..1c...8.
	defb 00eh,01fh,00fh,001h,001h,003h,013h,03bh,02bh,03fh,07fh,0ffh,0ffh,0ffh,03ah,013h,070h,0f8h,0f0h,080h,080h,0c0h,0c8h,0dch,0d4h,0fch,0feh,0ffh,0ffh,0ffh,05ch,0c8h	; 67a6  .......;+?....:.p.............\.
	defb 080h,0c0h,0e0h,0e0h,0f1h,0f3h,0fbh,0fbh,0fbh,0f9h,0feh,0feh,0feh,07fh,03dh,001h,001h,003h,007h,007h,08fh,0cfh,0dfh,0dfh,0dfh,09fh,07fh,07fh,07fh,0feh,0bch,080h	; 67c6  ..............=.................
	defb 001h,03dh,07fh,0feh,0feh,0feh,0f9h,0fbh,0fbh,0fbh,0f3h,0f1h,0e0h,0e0h,0c0h,080h,080h,0bch,0feh,07fh,07fh,07fh,09fh,0dfh,0dfh,0dfh,0cfh,08fh,007h,007h,003h,001h	; 67e6  .=..............................
	defb 004h,003h,003h,007h,007h,007h,007h,007h,007h,003h,003h,003h,003h,003h,001h,001h,020h,0c0h,0c0h,0e0h,060h,060h,060h,060h,0e0h,0c0h,0c0h,0c0h,0c0h,0c0h,080h,080h	; 6806  ................ ...````........

; ----------------------------------------------------------------------
; DATOS sprites_bomba: Los sprites 0xE8-0xFC: la bomba en el aire, cinco
;   tamanos, y la mira
;   0x6826..0x68e6  (192 bytes)
DATA_sprites_bomba:
	defb 000h,000h,001h,001h,003h,003h,003h,007h,00bh,013h,013h,013h,017h,018h,010h,000h,000h,000h,080h,080h,0c0h,0c0h,0c0h,0e0h,0d0h,0c8h,0c8h,0c8h,0e8h,018h,008h,000h	; 6826  ................................
	defb 000h,000h,000h,000h,001h,003h,003h,007h,00bh,013h,016h,01bh,010h,000h,000h,000h,000h,000h,000h,000h,080h,0c0h,0c0h,0e0h,0d0h,0c8h,068h,0d8h,008h,000h,000h,000h	; 6846  ..........................h.....
	defb 000h,000h,000h,000h,000h,001h,003h,003h,007h,00eh,01bh,010h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,0c0h,0c0h,0e0h,070h,0d8h,008h,000h,000h,000h,000h	; 6866  .........................p......
	defb 000h,000h,000h,000h,000h,000h,003h,01eh,01eh,003h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h,078h,078h,0c0h,000h,000h,000h,000h,000h,000h	; 6886  .......................xx.......
	defb 000h,000h,000h,000h,000h,000h,003h,00eh,003h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,0e0h,080h,000h,000h,000h,000h,000h,000h,000h	; 68a6  ................................
	defb 001h,001h,01eh,021h,021h,020h,021h,0dbh,021h,020h,021h,021h,01eh,001h,001h,000h,000h,000h,0f0h,008h,008h,008h,008h,0b6h,008h,008h,008h,008h,0f0h,000h,000h,000h	; 68c6  ...!! !.! !!....................

; ----------------------------------------------------------------------
; DATOS sprites_fase_1: Los sprites 0x80 en adelante de la fase 1: 17 de 32
;   bytes
;   0x68e6..0x6b06  (544 bytes)
DATA_sprites_fase_1:
	defb 000h,000h,010h,010h,010h,010h,011h,0f9h,0fdh,0ffh,0ffh,07dh,03dh,01dh,00fh,00bh,000h,000h,008h,008h,008h,008h,088h,09fh,0bfh,0ffh,0ffh,0beh,0bch,0b8h,0f0h,0d0h	; 68e6  ...........}=...................
	defb 007h,00fh,01fh,03fh,0ffh,07eh,0c4h,0ffh,0ffh,0c4h,07eh,0ffh,03fh,01fh,00fh,007h,080h,080h,080h,0fch,080h,000h,000h,0c0h,0c0h,000h,000h,080h,0fch,080h,080h,080h	; 6906  ...?.~....~.?...................
	defb 001h,001h,001h,03fh,001h,000h,000h,003h,003h,000h,000h,001h,03fh,001h,001h,001h,0e0h,0f0h,0f8h,0fch,0ffh,062h,03fh,0ffh,0ffh,023h,07eh,0ffh,0fch,0f8h,0f0h,0e0h	; 6926  ...?........?........b?..#~.....
	defb 006h,0c2h,0f6h,0feh,0deh,0deh,0dfh,0dbh,0fbh,0fbh,0fbh,0cbh,003h,001h,001h,001h,060h,043h,06fh,07fh,07bh,07bh,0fbh,0dbh,0dfh,0dfh,0dfh,0d3h,0c0h,080h,080h,080h	; 6946  ................`Co.{{..........
	defb 001h,001h,001h,003h,0cbh,0fbh,0fbh,0fbh,0dbh,0dfh,0deh,0deh,0feh,0f6h,0c2h,006h,080h,080h,080h,0c0h,0d3h,0dfh,0dfh,0dfh,0dbh,0fbh,07bh,07bh,07fh,06fh,043h,060h	; 6966  ..........................{{.oC`
	defb 007h,013h,017h,01fh,01fh,01bh,01bh,01bh,01bh,01fh,01fh,01bh,013h,001h,001h,001h,060h,048h,068h,078h,078h,078h,0f8h,0f8h,0f8h,0f8h,0d8h,0c8h,0c0h,080h,080h,080h	; 6986  ................`Hhxxx..........
	defb 000h,000h,000h,002h,027h,073h,039h,09eh,07fh,0ffh,07fh,00fh,003h,000h,000h,000h,000h,000h,000h,000h,040h,0c0h,0e0h,0e0h,080h,0b0h,0d8h,0e8h,0f8h,05ch,00eh,006h	; 69a6  ....'s9.............@........\..
	defb 000h,000h,000h,007h,003h,007h,03ch,0f3h,0f3h,03ch,007h,003h,007h,000h,000h,000h,030h,070h,0f0h,0fch,0e0h,0ceh,07eh,090h,090h,07eh,0ceh,0e0h,0fch,0f0h,070h,030h	; 69c6  ......<..<......0p....~..~....p0
	defb 000h,006h,016h,016h,0f3h,0fah,07eh,03dh,01dh,01dh,016h,002h,003h,003h,001h,001h,000h,060h,068h,068h,0cfh,05fh,07eh,0bch,0b8h,0b8h,068h,040h,0c0h,0c0h,080h,080h	; 69e6  ......~=.........`hh._~...h@....
	defb 00ch,00eh,00fh,03fh,007h,073h,07eh,009h,009h,07eh,073h,007h,03fh,00fh,00eh,00ch,000h,000h,000h,0e0h,0c0h,0e0h,03ch,0cfh,0cfh,03ch,0e0h,0c0h,0e0h,000h,000h,000h	; 6a06  ...?.s~..~s.?.........<..<......
	defb 000h,000h,000h,000h,002h,003h,007h,007h,001h,00dh,01bh,017h,01fh,03ah,070h,060h,000h,000h,000h,040h,0e4h,0ceh,09ch,079h,0feh,0ffh,0feh,0f0h,0c0h,000h,000h,000h	; 6a26  .............:p`...@...y........
	defb 003h,006h,006h,007h,007h,07bh,0feh,09dh,09dh,0feh,07bh,007h,007h,006h,006h,003h,0c0h,060h,060h,0e0h,0e0h,0deh,07fh,0b9h,0b9h,07fh,0deh,0e0h,0e0h,060h,060h,0c0h	; 6a46  .....{....{......``..........``.
	defb 000h,03ch,04eh,04eh,07eh,07fh,03eh,005h,005h,03eh,07fh,07eh,04eh,04eh,03ch,000h,000h,03ch,072h,072h,07eh,0feh,07ch,0a0h,0a0h,07ch,0feh,07eh,072h,072h,03ch,000h	; 6a66  .<NN~.>..>.~NN<..<rr~.|..|.~rr<.
	defb 003h,007h,009h,009h,007h,03fh,07fh,0ffh,0feh,0feh,0feh,0feh,0feh,0feh,03eh,01eh,0c0h,0e0h,090h,090h,0e0h,0fch,0feh,0ffh,07fh,07fh,07fh,07fh,07fh,07fh,07ch,078h	; 6a86  .....?........>...............|x
	defb 003h,007h,009h,009h,007h,03fh,07fh,0ffh,0feh,0feh,0fch,0f8h,0f0h,0e0h,0c0h,000h,0c0h,0e0h,090h,090h,0e0h,0fch,0feh,0ffh,07fh,07fh,03fh,01fh,00fh,007h,003h,000h	; 6aa6  .....?....................?.....
	defb 0a1h,053h,0afh,05bh,035h,02ah,075h,0fbh,0fbh,075h,02ah,035h,05bh,0afh,053h,0a1h,085h,0cah,0f5h,0dah,0ach,054h,0aeh,0dfh,0dfh,0aeh,054h,0ach,0dah,0f5h,0cah,085h	; 6ac6  .S.[5*u..u*5[.S......T....T.....
	defb 000h,000h,000h,000h,000h,000h,000h,060h,060h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,006h,006h,000h,000h,000h,000h,000h,000h,000h	; 6ae6  .......``.......................

; ----------------------------------------------------------------------
; DATOS sprites_fase_2: Los de la fase 2: 19
;   0x6b06..0x6d66  (608 bytes)
DATA_sprites_fase_2:
	defb 001h,001h,001h,001h,001h,001h,001h,001h,07dh,083h,07dh,083h,087h,07bh,005h,003h,080h,080h,080h,080h,080h,080h,080h,080h,0beh,0c1h,0beh,0c1h,0e1h,0deh,0a0h,0c0h	; 6b06  ........}.}..{..................
	defb 008h,018h,018h,00ch,00ch,006h,006h,003h,003h,07dh,083h,07dh,083h,07ch,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,03eh,0c1h,0beh,0c1h,0feh,0f0h,068h,0f0h	; 6b26  .........}.}.|..........>.....h.
	defb 000h,000h,000h,000h,000h,000h,000h,000h,07ch,083h,07dh,083h,07fh,00fh,016h,00fh,010h,018h,018h,030h,030h,060h,060h,0c0h,0c0h,0beh,0c1h,0beh,0c1h,03eh,080h,000h	; 6b46  ........|.}........00``......>..
	defb 003h,005h,00ah,015h,01ah,00dh,0c6h,067h,03fh,01bh,071h,0f6h,08ch,0e6h,001h,001h,0c0h,0a0h,050h,0a8h,058h,0b0h,063h,0e6h,0fch,0d8h,08eh,06fh,031h,067h,080h,080h	; 6b66  .......g?.q.......P.X.c....o1g..
	defb 003h,005h,0cah,0d5h,0dah,0cdh,0c6h,0e7h,07fh,01bh,011h,076h,06ch,0c6h,0c1h,0c1h,0c0h,0a0h,053h,0abh,05bh,0b3h,063h,0e7h,0feh,0d8h,088h,06eh,036h,063h,083h,083h	; 6b86  ...........vl.....S.[.c....n6c..
	defb 000h,002h,002h,082h,083h,082h,0cbh,0cdh,0edh,0efh,0ffh,0ffh,0bdh,04bh,07bh,031h,000h,040h,040h,041h,0c1h,041h,0d3h,0b3h,0b7h,0f7h,0ffh,0ffh,0bdh,0d2h,0deh,08ch	; 6ba6  .............K{1.@@A.A..........
	defb 000h,002h,012h,012h,013h,012h,01bh,01dh,01dh,01fh,01fh,00fh,00dh,003h,003h,001h,000h,040h,048h,048h,0c8h,048h,0d8h,0b8h,0b8h,0f8h,0f8h,0f0h,0b0h,0c0h,0c0h,080h	; 6bc6  .................@HH.H..........
	defb 000h,007h,09fh,0bfh,0bfh,07fh,07fh,077h,07fh,07fh,03bh,03fh,01fh,067h,0c7h,0c3h,000h,0e0h,0f9h,0fdh,07dh,0feh,0feh,076h,0feh,0feh,06ch,0fch,0f8h,0e6h,0e3h,0c3h	; 6be6  .......w..;?.g......}..v..l.....
	defb 000h,007h,09fh,0beh,0beh,07fh,066h,066h,07fh,073h,032h,03eh,01fh,067h,0c7h,0c3h,000h,0e0h,0f9h,07dh,07dh,0feh,066h,066h,0feh,0ceh,04ch,07ch,0f8h,0e6h,0e3h,0c3h	; 6c06  ......ff.s2>.g.....}}.ff..L|....
	defb 001h,003h,007h,007h,002h,061h,0f2h,07bh,03eh,01bh,006h,00fh,00dh,007h,001h,000h,080h,0c0h,0e0h,0e0h,040h,086h,04fh,0deh,07ch,0d8h,060h,0f0h,0b0h,0e0h,080h,000h	; 6c26  .....a.{>...........@.O.|.`.....
	defb 000h,001h,003h,003h,002h,001h,002h,01bh,03eh,07bh,0f6h,06fh,00dh,007h,001h,000h,000h,080h,0c0h,0c0h,040h,080h,040h,0d8h,07ch,0deh,06fh,0f6h,0b0h,0e0h,080h,000h	; 6c46  ........>{.o........@.@.|.o.....
	defb 003h,005h,004h,002h,001h,001h,001h,003h,003h,037h,07dh,0fbh,0d9h,0cch,068h,030h,0c0h,0a0h,020h,040h,080h,080h,080h,0c0h,0c0h,0ech,0beh,0dfh,09bh,033h,016h,00ch	; 6c66  .........7}...h0.. @.........3..
	defb 003h,005h,004h,002h,001h,039h,07dh,0ffh,0dbh,0cbh,069h,033h,001h,000h,000h,000h,0c0h,0a0h,020h,040h,080h,080h,080h,0c0h,0e0h,0ech,0beh,0dfh,09bh,013h,016h,00ch	; 6c86  .....9}...i3...... @............
	defb 003h,005h,004h,002h,001h,001h,001h,003h,003h,037h,07dh,0fbh,0d9h,0cch,068h,030h,0c0h,0a0h,020h,040h,080h,09ch,0beh,0ffh,0dbh,0d3h,096h,0cch,080h,000h,000h,000h	; 6ca6  .........7}...h0.. @............
	defb 000h,000h,001h,003h,003h,003h,007h,00fh,01fh,03fh,03fh,03fh,03fh,01fh,00fh,007h,000h,000h,080h,080h,0c0h,0c0h,0e0h,0f0h,0f8h,0fch,0ech,0ech,0dch,038h,0f0h,0e0h	; 6cc6  .........????................8..
	defb 000h,000h,001h,003h,003h,006h,01ch,038h,038h,01ch,006h,003h,003h,001h,000h,000h,000h,000h,080h,0c0h,0c0h,060h,038h,05ch,05ch,0b8h,060h,0c0h,0c0h,080h,000h,000h	; 6ce6  .......88............`8\\.`.....
	defb 007h,018h,020h,040h,040h,080h,080h,080h,080h,080h,080h,040h,040h,020h,018h,007h,0e0h,018h,004h,002h,002h,001h,001h,001h,001h,001h,001h,002h,002h,004h,018h,0e0h	; 6d06  .. @@......@@ ..................
	defb 000h,000h,000h,003h,00fh,00fh,01fh,01fh,01fh,01fh,00fh,00eh,003h,000h,000h,000h,000h,000h,000h,0c0h,0f0h,0f0h,0f8h,0f8h,0f8h,0c8h,090h,030h,0c0h,000h,000h,000h	; 6d26  ...........................0....
	defb 000h,000h,000h,000h,000h,001h,003h,007h,007h,003h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,0c0h,0e0h,0e0h,0c0h,080h,000h,000h,000h,000h,000h	; 6d46  ................................

; ----------------------------------------------------------------------
; DATOS sprites_fase_3: Los de la fase 3: 23
;   0x6d66..0x7046  (736 bytes)
DATA_sprites_fase_3:
	defb 000h,019h,01dh,00fh,006h,009h,016h,019h,096h,0d9h,0f6h,0fdh,0f3h,063h,003h,001h,0c0h,098h,0b8h,0f0h,060h,090h,068h,098h,069h,09bh,06fh,0bfh,0cfh,0c6h,0c0h,080h	; 6d66  .............c......`.h.i.o.....
	defb 000h,005h,00fh,00fh,006h,089h,0d6h,0d9h,0f6h,0f9h,0f6h,07dh,033h,003h,003h,001h,080h,0a0h,0f0h,0f0h,060h,091h,06bh,09bh,06fh,09fh,06fh,0beh,0cch,0c0h,0c0h,080h	; 6d86  ...........}3.......`.k.o.o.....
	defb 004h,004h,005h,003h,007h,013h,03dh,07ah,07ah,03dh,01dh,016h,006h,003h,001h,001h,020h,020h,0a0h,0c0h,0e0h,0c8h,0bch,05eh,05eh,0bch,0b8h,068h,060h,0c0h,080h,080h	; 6da6  ......=zz=......  .....^^..h`...
	defb 000h,000h,006h,00fh,00fh,01fh,02fh,00eh,01dh,00ah,019h,03fh,03dh,018h,000h,000h,000h,008h,090h,062h,074h,0f8h,078h,024h,078h,0fch,0fch,0f8h,020h,040h,000h,000h	; 6dc6  ....../....?=......bt.x$x... @..
	defb 000h,001h,003h,00fh,007h,01eh,039h,0e6h,0e6h,039h,01eh,007h,00fh,003h,001h,000h,000h,080h,0c0h,0e0h,0c0h,057h,0b8h,07ch,07ch,0b8h,057h,0c0h,0e0h,0c0h,080h,000h	; 6de6  ......9..9...........W.||.W.....
	defb 000h,000h,018h,03dh,03eh,019h,00ah,01dh,00eh,02fh,01fh,00fh,00fh,006h,000h,000h,000h,000h,040h,020h,0f8h,0fch,0fch,078h,024h,078h,0f8h,074h,062h,090h,008h,000h	; 6e06  ...=>..../........@ ...x$x.tb...
	defb 001h,001h,003h,006h,016h,01dh,03dh,07ah,07ah,03dh,013h,007h,003h,005h,004h,004h,080h,080h,0c0h,060h,068h,0b8h,0bch,05eh,05eh,0bch,0c8h,0e0h,0c0h,0a0h,020h,020h	; 6e26  ......=zz=.........`h..^^.....  
	defb 000h,000h,002h,004h,01fh,03fh,03fh,01eh,024h,01eh,01fh,02eh,046h,009h,010h,000h,000h,000h,018h,0bch,0fch,098h,050h,0b8h,070h,0f4h,0f8h,0f0h,0f0h,060h,000h,000h	; 6e46  .....??.$...F.........P.p....`..
	defb 000h,001h,003h,007h,003h,0eah,01dh,03fh,03fh,01dh,0eah,003h,007h,003h,001h,000h,000h,080h,0c0h,0f0h,0e0h,078h,0cch,037h,037h,0cch,078h,0e0h,0f0h,0c0h,080h,000h	; 6e66  .......??............x.77.x.....
	defb 000h,010h,009h,046h,02eh,01fh,01eh,024h,01eh,03fh,03fh,01fh,004h,002h,000h,000h,000h,000h,060h,0f0h,0f0h,0f8h,0f4h,070h,0b8h,050h,098h,0fch,0bch,018h,000h,000h	; 6e86  ...F...$.??.......`....p.P......
	defb 007h,007h,000h,000h,078h,0ffh,0ceh,0c4h,0c4h,0c6h,0c7h,00eh,00ch,00ch,00fh,007h,0e0h,0f0h,030h,030h,070h,0e3h,063h,023h,023h,073h,0ffh,01eh,000h,000h,0e0h,0e0h	; 6ea6  ....x.............00p.c##s......
	defb 018h,03eh,067h,0c3h,081h,003h,006h,01ch,03ch,076h,063h,0c1h,0c1h,060h,030h,018h,018h,00ch,006h,083h,083h,0c6h,06eh,03ch,038h,060h,0c0h,081h,0c3h,0e6h,07ch,018h	; 6ec6  .>g.....<vc..`0.......n<8`....|.
	defb 000h,000h,000h,000h,000h,000h,001h,007h,003h,001h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,080h,0c0h,060h,080h,000h,000h,000h,000h,000h,000h	; 6ee6  ........................`.......
	defb 000h,000h,000h,001h,007h,00fh,00fh,01fh,01fh,00fh,00fh,007h,001h,000h,000h,000h,000h,000h,000h,080h,0e0h,0f0h,0f0h,0f8h,038h,030h,0f0h,0e0h,080h,000h,000h,000h	; 6f06  ........................80......
	defb 000h,001h,006h,00fh,01fh,03fh,03fh,05fh,05eh,03eh,03fh,01fh,00fh,006h,001h,000h,000h,080h,060h,0f0h,0f8h,0fch,0fch,03ah,0dah,0dch,03ch,0f8h,0f0h,060h,080h,000h	; 6f26  .....??_^>?.......`....:..<..`..
	defb 000h,000h,018h,018h,0f8h,0f8h,0dch,0dch,0feh,07eh,01fh,00bh,00dh,008h,008h,018h,000h,000h,018h,018h,01fh,01fh,03bh,03bh,07fh,07eh,0f8h,0d0h,0b0h,010h,010h,018h	; 6f46  .........~............;;.~......
	defb 018h,008h,008h,00dh,00bh,01fh,07eh,0feh,0dch,0dch,0f8h,0f8h,018h,018h,000h,000h,018h,010h,010h,0b0h,0d0h,0f8h,07eh,07fh,03bh,03bh,01fh,01fh,018h,018h,000h,000h	; 6f66  ......~...............~.;;......
	defb 000h,000h,001h,003h,007h,00eh,00fh,007h,003h,000h,000h,000h,001h,007h,03ah,00fh,060h,0c0h,080h,000h,000h,000h,000h,0c0h,0f0h,0f8h,078h,0f0h,0e0h,080h,0e0h,000h	; 6f86  ..............:.`.........x.....
	defb 006h,003h,001h,000h,000h,000h,001h,001h,003h,007h,007h,007h,003h,007h,03dh,007h,000h,000h,080h,0c0h,0c0h,0c0h,0c0h,0c0h,080h,000h,000h,000h,080h,0c0h,078h,0c0h	; 6fa6  ..............=...............x.
	defb 006h,003h,001h,000h,000h,000h,000h,003h,00fh,01fh,01eh,00fh,007h,001h,007h,000h,000h,000h,080h,0c0h,0e0h,070h,0f0h,0e0h,0c0h,000h,000h,000h,080h,0e0h,05ch,0f0h	; 6fc6  .....................p........\.
	defb 000h,000h,001h,003h,003h,003h,003h,003h,001h,000h,000h,000h,001h,003h,01eh,003h,060h,0c0h,080h,000h,000h,000h,080h,080h,0c0h,0e0h,0e0h,0e0h,0c0h,0e0h,0bch,0e0h	; 6fe6  ................`...............
	defb 000h,001h,001h,001h,03dh,007h,03bh,07fh,07bh,07bh,07bh,03fh,00fh,002h,003h,001h,000h,080h,080h,080h,0bch,0e0h,0dch,0feh,0deh,0deh,0deh,0fch,0f0h,040h,0c0h,080h	; 7006  ....=.;.{{{?.................@..
	defb 078h,03dh,00dh,00dh,007h,003h,003h,033h,07bh,07fh,07bh,07bh,07bh,03eh,01bh,001h,01eh,0bch,0b0h,0b0h,0e0h,0c0h,0c0h,0cch,0deh,0feh,0deh,0deh,0deh,07ch,0d8h,080h	; 7026  x=.....3{.{{{>...............|..

; ======================================================================
; CODIGO 0x7046..0x73f2  (940 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL MOTOR DE SONIDO =====
; ----------------------------------------------------------------------
suena_musica:		; Acarreo si suena una musica
	push af			;7046
	ld a,(0c319h)		;7047   ; 0xC319: 1: suena una musica
	or a			;704a   ; suena?
	jr z,suena_musica_no		;704b
	pop af			;704d
	scf			;704e   ; si
	ret			;704f
suena_musica_no:
	pop af			;7050
	or a			;7051
	ret			;7052
empieza_sonido:		; Las variables a cero y los dos ganchos: H.KEYI se queda la interrupcion entera y H.TIMI mueve el sonido
	push af			;7053
	push bc			;7054
	push de			;7055
	push hl			;7056
	di			;7057
	ld hl,0c317h		;7058   ; 0xC317-0xC438
	ld d,h			;705b
	ld e,l			;705c
	inc de			;705d
	ld (hl),000h		;705e
	ld bc,00121h		;7060   ; 290 bytes
	ldir		;7063
	ld hl,0c3f1h		;7065   ; F1 C3: `pop af` y `jp`
	ld (0fd9ah),hl		;7068   ; H.KEYI
	ld hl,interrupcion		;706b   ; a donde salta
	ld (0fd9ch),hl		;706e   ; 0xFD9A queda en `pop af / jp 0x7087`
	ld a,0c3h		;7071   ; `jp`
	ld hl,cuadro_sonido		;7073   ; a donde salta
	ld (0fda0h),hl		;7076   ; H.TIMI
	ld (0fd9fh),a		;7079   ; `jp 0x70BB`
	ld a,0ffh		;707c   ; ningun efecto
	ld (0c317h),a		;707e   ; 0xC317: el efecto que suena (0xFF: ninguno)
	ei			;7081
	pop hl			;7082
	pop de			;7083
	pop bc			;7084
	pop af			;7085
	ret			;7086
interrupcion:		; La interrupcion, en lugar de la de la BIOS: llama a H.TIMI si es la de la pantalla y vuelve al juego sin leer el teclado
	di			;7087
	ld bc,(00006h)		;7088   ; el puerto del VDP, de la BIOS
	inc c			;708c
	in a,(c)		;708d   ; el registro de estado
	and 080h		;708f   ; fin de la pantalla?
	jr z,interrupcion_vuelve		;7091
	call 0fd9fh		;7093   ; H.TIMI
interrupcion_vuelve:
	pop ix		;7096   ; los registros que guardo la BIOS
	pop iy		;7098
	pop af			;709a
	pop bc			;709b
	pop de			;709c
	pop hl			;709d
	ex af,af'			;709e   ; el juego alternativo
	exx			;709f
	pop af			;70a0
	pop bc			;70a1
	pop de			;70a2
	pop hl			;70a3
	ei			;70a4
	ret			;70a5
quita_sonido:		; Sin llamar: deja H.TIMI en `ret`
	push af			;70a6
	push hl			;70a7
	di			;70a8
	ld a,0c9h		;70a9   ; `ret`
	ld (0fd9fh),a		;70ab   ; H.TIMI
	ei			;70ae
	pop hl			;70af
	pop af			;70b0
	ret			;70b1
psg:		; El registro D del PSG con el valor E
	push af			;70b2
	ld a,d			;70b3
	out (0a0h),a		;70b4   ; el registro
	ld a,e			;70b6
	out (0a1h),a		;70b7   ; el valor
	pop af			;70b9
	ret			;70ba
cuadro_sonido:		; Lo que hace H.TIMI: un tic del motor
	push af			;70bb   ; los registros que toca el motor
	push bc			;70bc
	push de			;70bd
	push hl			;70be
	ld a,(0c318h)		;70bf   ; 0 un tic, 0xFF nada
	call motor		;70c2   ; el tic
	pop hl			;70c5   ; y como estaban
	pop de			;70c6
	pop bc			;70c7
	pop af			;70c8
	ret			;70c9
pide_sonido:		; Atiende el sonido A en el acto y deja a la interrupcion seguir
	push af			;70ca
	push bc			;70cb
	push de			;70cc
	push hl			;70cd
	di			;70ce
	push af			;70cf
	call motor		;70d0
	pop af			;70d3
	cp 0ffh		;70d4   ; silencio?
	jr z,pide_sonido_deja		;70d6
	xor a			;70d8   ; desde ahora, un tic por interrupcion
pide_sonido_deja:
	ld (0c318h),a		;70d9   ; 0xC318: lo que se pide al sonido en la interrupcion
	ei			;70dc
	pop hl			;70dd
	pop de			;70de
	pop bc			;70df
	pop af			;70e0
	ret			;70e1
motor:		; A: 0xFF calla, 0 un tic, 1-0x7F empieza un efecto y 0x80 en adelante una musica
	cp 0ffh		;70e2
	jr nz,motor_efecto		;70e4
	call calla_todo		;70e6   ; silencio
	jp L_7188		;70e9   ; y nada mas
motor_efecto:
	or a			;70ec
	jr z,motor_tic		;70ed   ; un tic
	or a			;70ef
	jp m,motor_musica		;70f0   ; una musica
	ld hl,0c317h		;70f3   ; 0xC317: el efecto que suena (0xFF: ninguno)
	cp (hl)			;70f6   ; el mismo que suena?
	jr z,L_70FD		;70f7
	cp (hl)			;70f9
	jr nc,L_7117		;70fa   ; el numero menor manda: uno mayor no lo corta
	ld (hl),a			;70fc
L_70FD:
	dec a			;70fd   ; de 1 en adelante
	ld h,000h		;70fe
	ld l,a			;7100
	add hl,hl			;7101   ; dos bytes por efecto
	ld de,07b2eh		;7102   ; la tabla 0x7B2E
	add hl,de			;7105
	ld e,(hl)			;7106
	inc hl			;7107
	ld d,(hl)			;7108
	ld (0c3eeh),de		;7109   ; 0xC3EE: por donde va el efecto
	ld hl,0c3deh		;710d   ; 0xC3DE: que suena: bit 0 un efecto, bit 1 una musica
	ld a,(hl)			;7110
	or 001h		;7111   ; suena un efecto
	ld (hl),a			;7113
	call prepara_efecto		;7114   ; las tres voces del efecto
L_7117:
	ret			;7117
motor_musica:
	push af			;7118
	call calla_todo		;7119   ; antes, silencio
	pop af			;711c
	and 07fh		;711d   ; el numero, sin el bit 7
	ld h,000h		;711f
	ld l,a			;7121
	add hl,hl			;7122   ; dos bytes por musica
	ld de,07be6h		;7123   ; la tabla 0x7BE6
	add hl,de			;7126
	ld e,(hl)			;7127
	inc hl			;7128
	ld d,(hl)			;7129
	ld (0c3ech),de		;712a   ; 0xC3EC: por donde va la musica
	ld (0c3f0h),de		;712e   ; 0xC3F0: el principio de la musica
	ld hl,0c3deh		;7132   ; 0xC3DE: que suena: bit 0 un efecto, bit 1 una musica
	ld a,(hl)			;7135
	or 002h		;7136   ; suena una musica
	ld (hl),a			;7138
	call prepara_musica		;7139   ; las tres voces de la musica
	xor a			;713c   ; no vuelve a empezar, salvo que lo pida
	ld (0c3ddh),a		;713d   ; 0xC3DD: 1: la musica vuelve a empezar
	inc a			;7140
	ld (0c319h),a		;7141   ; 0xC319: 1: suena una musica
	ret			;7144
motor_tic:		; Un tic: la musica que acaba y tiene la orden 0xFD vuelve a empezar; luego el efecto, la musica y los volumenes
	ld a,(0c319h)		;7145   ; 0xC319: 1: suena una musica
	or a			;7148   ; suena la musica?
	jr nz,motor_tic_efecto		;7149
	ld a,(0c3ddh)		;714b   ; 0xC3DD: 1: la musica vuelve a empezar
	or a			;714e   ; vuelve a empezar?
	jr z,motor_tic_efecto		;714f
	ld hl,(0c3f0h)		;7151   ; el principio
	ld (0c3ech),hl		;7154   ; 0xC3EC: por donde va la musica
	ld hl,0c3deh		;7157   ; 0xC3DE: que suena: bit 0 un efecto, bit 1 una musica
	ld a,(hl)			;715a
	or 002h		;715b   ; suena una musica
	ld (hl),a			;715d
	ld a,001h		;715e
	ld (0c319h),a		;7160   ; 0xC319: 1: suena una musica
	call prepara_musica		;7163   ; las voces
motor_tic_efecto:
	ld a,(0c3deh)		;7166   ; 0xC3DE: que suena: bit 0 un efecto, bit 1 una musica
	srl a		;7169   ; el bit 0, el efecto
	jr nc,motor_tic_musica		;716b
	push af			;716d
	ld a,001h		;716e   ; el efecto
	ld (0c3dfh),a		;7170   ; 0xC3DF: 0 la musica, 1 el efecto
	call efecto_tic		;7173
	pop af			;7176
motor_tic_musica:
	srl a		;7177   ; el bit 1, la musica
	jr nc,motor_tic_voces		;7179
	push af			;717b
	ld a,000h		;717c   ; la musica
	ld (0c3dfh),a		;717e   ; 0xC3DF: 0 la musica, 1 el efecto
	call musica_tic		;7181
	pop af			;7184
motor_tic_voces:
	call voces_tic		;7185
L_7188:
	ret			;7188
musica_tic:		; Resta el ritmo; al pasar de cero lee notas hasta la siguiente espera
	ld a,(0c319h)		;7189   ; 0xC319: 1: suena una musica
	or a			;718c
	ret z			;718d
	ld hl,(0c3e2h)		;718e   ; 0xC3E2: lo que falta para el siguiente byte de la musica
	ld de,(0c3e6h)		;7191   ; 0xC3E6: el ritmo de la musica
	or a			;7195
	sbc hl,de		;7196   ; menos el ritmo
	ld (0c3e2h),hl		;7198   ; 0xC3E2: lo que falta para el siguiente byte de la musica
	ret nc			;719b   ; todavia no
	push hl			;719c
	call lee_pista		;719d   ; A = lo que dura
	call por_64		;71a0   ; por 64
	pop de			;71a3
	add hl,de			;71a4   ; mas lo que sobraba
	ld (0c3e2h),hl		;71a5   ; 0xC3E2: lo que falta para el siguiente byte de la musica
	ret			;71a8
efecto_tic:		; Lo mismo con el efecto
	ld hl,(0c3e4h)		;71a9   ; 0xC3E4: lo que falta para el siguiente byte del efecto
	ld de,(0c3e8h)		;71ac   ; 0xC3E8: el ritmo del efecto
	or a			;71b0
	sbc hl,de		;71b1   ; menos el ritmo
	ld (0c3e4h),hl		;71b3   ; 0xC3E4: lo que falta para el siguiente byte del efecto
	ret nc			;71b6   ; todavia no
	push hl			;71b7
	call lee_pista		;71b8   ; A = lo que dura
	call por_64		;71bb   ; por 64
	pop de			;71be
	add hl,de			;71bf   ; mas lo que sobraba
	ld (0c3e4h),hl		;71c0   ; 0xC3E4: lo que falta para el siguiente byte del efecto
	ret			;71c3
palabra_pista:		; Dos bytes de la pista en HL
	call byte_pista		;71c4
	ld l,a			;71c7
	call byte_pista		;71c8
	ld h,a			;71cb
	ret			;71cc
byte_pista:		; El byte siguiente de la musica o del efecto, segun 0xC3DF
	push de			;71cd
	push hl			;71ce
	ld hl,(0c3dfh)		;71cf   ; 0xC3DF: 0 la musica, 1 el efecto
	ld h,000h		;71d2
	add hl,hl			;71d4   ; dos bytes por puntero
	ld de,0c3ech		;71d5   ; el de la musica o el del efecto
	add hl,de			;71d8
	push hl			;71d9
	ld e,(hl)			;71da
	inc hl			;71db
	ld d,(hl)			;71dc
	ld a,(de)			;71dd   ; el byte
	inc de			;71de   ; el siguiente
	pop hl			;71df
	ld (hl),e			;71e0
	inc hl			;71e1
	ld (hl),d			;71e2
	pop hl			;71e3
	pop de			;71e4
	ret			;71e5
prepara_musica:		; Ritmo 150 y las voces 0, 1 y 2
	ld hl,00096h		;71e6   ; el ritmo de siempre
	ld (0c3e6h),hl		;71e9   ; 0xC3E6: el ritmo de la musica
	xor a			;71ec
	ld (0c3f4h),a		;71ed   ; 0xC3F4: la voz: 0-2 musica, 3-5 efecto
prepara_musica_voz:
	call prepara_voz		;71f0
	ld hl,0c3f4h		;71f3   ; 0xC3F4: la voz: 0-2 musica, 3-5 efecto
	inc (hl)			;71f6
	ld a,(hl)			;71f7
	cp 003h		;71f8   ; tres voces
	jr nz,prepara_musica_voz		;71fa
	ld hl,00001h		;71fc   ; en la interrupcion siguiente
	ld (0c3e2h),hl		;71ff   ; 0xC3E2: lo que falta para el siguiente byte de la musica
	ret			;7202
prepara_voz:		; La voz de 0xC3F4 callada y con todo a cero; el volumen maximo, 14
	ld a,00eh		;7203   ; 14
	ld hl,0c415h		;7205   ; 0xC415: el volumen maximo
	call pon_voz		;7208
	xor a			;720b
	ld hl,0c40fh		;720c   ; 0xC40F: la atenuacion
	call pon_voz		;720f
	ld hl,0c3fdh		;7212   ; 0xC3FD: el transporte
	call pon_voz		;7215
	ld hl,0c421h		;7218   ; 0xC421: (la orden F5 la escribe y nadie la lee)
	call pon_voz		;721b
	ld hl,0c427h		;721e   ; 0xC427: (la orden F8 la escribe y nadie la lee)
	call pon_voz		;7221
	ld hl,0c42dh		;7224   ; 0xC42D: la desafinacion
	call pon_voz		;7227
	ld hl,0c433h		;722a   ; 0xC433: (la orden FA la escribe y nadie la lee)
	call pon_voz		;722d
	ld hl,0c3f7h		;7230   ; 0xC3F7: 1: la voz calla
	call pon_voz		;7233
	ld hl,0c31ah		;7236   ; 0xC31A: el descenso del volumen: cada cuantos tics
	call pon_voz		;7239
	ld hl,0c344h		;723c   ; 0xC344: la envolvente: hasta donde sube
	call pon_voz		;723f
	ld hl,0c3bch		;7242   ; 0xC3BC: cuanto sube y baja el tremolo
	call pon_voz		;7245
	ld hl,0c398h		;7248   ; 0xC398: los pasos del vibrato
	call pon_voz		;724b
	ld hl,0c32ch		;724e   ; 0xC32C: el deslizamiento: cada cuantos tics
	call pon_voz		;7251
	ld hl,0c3f7h		;7254   ; calla?
	call lee_voz		;7257
	or a			;725a
	call z,calla_canal		;725b   ; y su canal en silencio
	ret			;725e
prepara_efecto:		; Ritmo 400 y las voces 3, 4 y 5
	ld hl,00190h		;725f   ; el ritmo de los efectos
	ld (0c3e8h),hl		;7262   ; 0xC3E8: el ritmo del efecto
	ld a,003h		;7265   ; desde la voz 3
	ld (0c3f4h),a		;7267   ; 0xC3F4: la voz: 0-2 musica, 3-5 efecto
prepara_efecto_voz:
	call prepara_voz		;726a
	ld hl,0c3f4h		;726d   ; 0xC3F4: la voz: 0-2 musica, 3-5 efecto
	inc (hl)			;7270
	ld a,(hl)			;7271
	cp 006h		;7272   ; hasta la 5
	jr nz,prepara_efecto_voz		;7274
	ld hl,00000h		;7276   ; en la interrupcion siguiente
	ld (0c3e4h),hl		;7279   ; 0xC3E4: lo que falta para el siguiente byte del efecto
	ret			;727c
lee_pista:		; Lee bytes hasta una espera, que vuelve en HL: 0xFE el final, 0xC0 en adelante espera u orden, y lo demas notas
	call byte_pista		;727d
	cp 0feh		;7280   ; 0xFE: se acabo
	jr z,lee_pista_fin		;7282
	ld b,a			;7284
	and 0c0h		;7285   ; los dos bits altos
	cp 0c0h		;7287   ; los dos a 1: espera u orden
	jp z,orden_pista		;7289
	rlca			;728c   ; son la voz
	rlca			;728d
	ld hl,0c3dfh		;728e   ; 0xC3DF: 0 la musica, 1 el efecto
	dec (hl)			;7291   ; es el efecto?
	jr nz,lee_pista_voz		;7292
	add a,003h		;7294   ; sus voces son la 3, la 4 y la 5
lee_pista_voz:
	inc (hl)			;7296
	ld (0c3f4h),a		;7297   ; 0xC3F4: la voz: 0-2 musica, 3-5 efecto
	ld a,b			;729a
	and 03fh		;729b   ; los seis bajos, la nota
	cp 03fh		;729d   ; 0x3F: silencio
	jr nz,lee_pista_nota		;729f
	call calla_voz		;72a1   ; calla la voz
	jr lee_pista_sigue		;72a4
lee_pista_nota:
	add a,00ch		;72a6   ; una octava mas arriba
	ld b,a			;72a8
	ld hl,0c3fdh		;72a9   ; 0xC3FD: el transporte
	call lee_voz		;72ac   ; el transporte
	add a,b			;72af
	ld (0c3f5h),a		;72b0   ; 0xC3F5: la nota
	call nota		;72b3
lee_pista_sigue:
	jr lee_pista		;72b6
lee_pista_fin:
	ld a,(0c3dfh)		;72b8   ; 0xC3DF: 0 la musica, 1 el efecto
	cp 001h		;72bb   ; era el efecto?
	jr nz,lee_pista_fin_musica		;72bd
	ld hl,0c3deh		;72bf   ; 0xC3DE: que suena: bit 0 un efecto, bit 1 una musica
	ld a,(hl)			;72c2
	and 0feh		;72c3   ; ya no suena
	ld (hl),a			;72c5
	ld a,003h		;72c6   ; sus tres voces
	ld (0c3f4h),a		;72c8   ; 0xC3F4: la voz: 0-2 musica, 3-5 efecto
lee_pista_fin_voz:
	ld hl,0c403h		;72cb   ; 0xC403: el canal de la voz (0x35-0x37)
	call lee_voz		;72ce
	sub 035h		;72d1   ; su canal, 0-2
	ld h,000h		;72d3
	ld l,a			;72d5
	ld b,a			;72d6
	ld de,0c3dah		;72d7   ; 0xC3DA: los tres canales: 1 si los tiene un efecto
	add hl,de			;72da
	ld a,(hl)			;72db
	or a			;72dc   ; lo tenia el efecto?
	jr z,lee_pista_fin_otra		;72dd
	ld (hl),000h		;72df   ; lo suelta
	call apaga_canal		;72e1   ; el volumen a cero
	call prepara_voz		;72e4
lee_pista_fin_otra:
	ld hl,0c3f4h		;72e7   ; 0xC3F4: la voz: 0-2 musica, 3-5 efecto
	inc (hl)			;72ea
	ld a,(hl)			;72eb
	cp 006h		;72ec   ; hasta la voz 5
	jr nz,lee_pista_fin_voz		;72ee
	ld a,0ffh		;72f0   ; ningun efecto
	ld (0c317h),a		;72f2   ; 0xC317: el efecto que suena (0xFF: ninguno)
	ret			;72f5
lee_pista_fin_musica:
	ld hl,0c3deh		;72f6   ; 0xC3DE: que suena: bit 0 un efecto, bit 1 una musica
	ld a,(hl)			;72f9
	and 0fdh		;72fa   ; ya no suena
	ld (hl),a			;72fc
	xor a			;72fd
	ld (0c319h),a		;72fe   ; 0xC319: 1: suena una musica
	ld (0c3f4h),a		;7301   ; 0xC3F4: la voz: 0-2 musica, 3-5 efecto
lee_pista_fin_musica_voz:
	ld hl,0c403h		;7304   ; 0xC403: el canal de la voz (0x35-0x37)
	call lee_voz		;7307
	sub 035h		;730a   ; su canal, 0-2
	ld h,000h		;730c
	ld l,a			;730e
	ld b,a			;730f
	ld de,0c3dah		;7310   ; 0xC3DA: los tres canales: 1 si los tiene un efecto
	add hl,de			;7313
	ld a,(hl)			;7314
	or a			;7315   ; lo tiene un efecto?
	jr nz,lee_pista_fin_musica_otra		;7316
	call apaga_canal		;7318   ; el volumen a cero
	call prepara_voz		;731b
lee_pista_fin_musica_otra:
	ld hl,0c3f4h		;731e   ; 0xC3F4: la voz: 0-2 musica, 3-5 efecto
	inc (hl)			;7321
	ld a,(hl)			;7322
	cp 003h		;7323   ; tres voces
	jr nz,lee_pista_fin_musica_voz		;7325
	ret			;7327
apaga_canal:		; El volumen del canal B a cero
	ld a,b			;7328
	add a,008h		;7329   ; el registro 8, 9 o 10
	ld d,a			;732b
	ld e,000h		;732c   ; cero
	jp psg		;732e
calla_todo:		; Los tres canales libres y las seis voces calladas
	xor a			;7331
	ld hl,0c3dah		;7332   ; 0xC3DA: los tres canales: 1 si los tiene un efecto
	ld (hl),a			;7335
	inc hl			;7336
	ld (hl),a			;7337
	inc hl			;7338
	ld (hl),a			;7339
	ld (0c3f4h),a		;733a   ; 0xC3F4: la voz: 0-2 musica, 3-5 efecto
calla_todo_voz:
	call calla_canal		;733d
	ld hl,0c3f4h		;7340   ; 0xC3F4: la voz: 0-2 musica, 3-5 efecto
	inc (hl)			;7343
	ld a,(hl)			;7344
	cp 006h		;7345   ; seis voces
	jr nz,calla_todo_voz		;7347
	xor a			;7349
	ld (0c319h),a		;734a   ; 0xC319: 1: suena una musica
	ld (0c3ddh),a		;734d   ; 0xC3DD: 1: la musica vuelve a empezar
	ret			;7350
calla_voz:		; Una nota de silencio: la voz calla; si es del efecto, suelta el canal
	ld a,(0c3dfh)		;7351   ; 0xC3DF: 0 la musica, 1 el efecto
	cp 001h		;7354   ; es el efecto?
	jr nz,calla_voz_musica		;7356
	ld hl,0c403h		;7358   ; 0xC403: el canal de la voz (0x35-0x37)
	call lee_voz		;735b
	sub 035h		;735e   ; su canal, 0-2
	ld h,000h		;7360
	ld l,a			;7362
	ld de,0c3dah		;7363   ; 0xC3DA: los tres canales: 1 si los tiene un efecto
	add hl,de			;7366
	ld (hl),000h		;7367   ; lo suelta
	jr calla_canal		;7369
calla_voz_musica:
	ld hl,0c403h		;736b   ; 0xC403: el canal de la voz (0x35-0x37)
	call lee_voz		;736e
	sub 035h		;7371   ; su canal, 0-2
	ld h,000h		;7373
	ld l,a			;7375
	ld de,0c3dah		;7376   ; 0xC3DA: los tres canales: 1 si los tiene un efecto
	add hl,de			;7379
	ld a,(hl)			;737a
	or a			;737b
	ret nz			;737c   ; lo tiene un efecto: no lo toca
calla_canal:		; La voz marcada como callada y el volumen de su canal a cero
	ld a,001h		;737d
	ld hl,0c3f7h		;737f   ; 0xC3F7: 1: la voz calla
	call pon_voz		;7382
	ld hl,0c403h		;7385   ; 0xC403: el canal de la voz (0x35-0x37)
	call lee_voz		;7388
	sub 02dh		;738b   ; 0x35 - 0x2D: el registro 8
	ld d,a			;738d
	xor a			;738e   ; el volumen, cero
	ld e,a			;738f
	jp psg		;7390
lee_voz:		; A = la variable HL de la voz de 0xC3F4
	push de			;7393
	push hl			;7394
	ld de,(0c3f4h)		;7395   ; 0xC3F4: la voz: 0-2 musica, 3-5 efecto
	ld d,000h		;7399
	add hl,de			;739b
	ld a,(hl)			;739c
	pop hl			;739d
	pop de			;739e
	ret			;739f
pon_voz:		; La variable HL de la voz de 0xC3F4 = A
	push de			;73a0
	push hl			;73a1
	ld de,(0c3f4h)		;73a2   ; 0xC3F4: la voz: 0-2 musica, 3-5 efecto
	ld d,000h		;73a6
	add hl,de			;73a8
	ld (hl),a			;73a9
	pop hl			;73aa
	pop de			;73ab
	ret			;73ac
lee_voz_doble:		; Lo mismo en una tabla de dos bytes por voz
	push de			;73ad
	push hl			;73ae
	ld a,(0c3f4h)		;73af   ; 0xC3F4: la voz: 0-2 musica, 3-5 efecto
	add a,a			;73b2   ; dos bytes por voz
	ld d,000h		;73b3
	ld e,a			;73b5
	add hl,de			;73b6
	ld a,(hl)			;73b7
	pop hl			;73b8
	pop de			;73b9
	ret			;73ba
pon_voz_doble:
	push de			;73bb
	push hl			;73bc
	ex de,hl			;73bd
	ld hl,(0c3f4h)		;73be   ; 0xC3F4: la voz: 0-2 musica, 3-5 efecto
	ld h,000h		;73c1
	add hl,hl			;73c3   ; dos bytes por voz
	add hl,de			;73c4
	ld (hl),a			;73c5
	pop hl			;73c6
	pop de			;73c7
	ret			;73c8
copia_voz:		; Copia la variable HL de la voz en la DE
	call lee_voz		;73c9
	ex de,hl			;73cc
	call pon_voz		;73cd
	ex de,hl			;73d0
	ret			;73d1
orden_pista:		; Los bytes de 0xC0 a 0xF0 esperan esas unidades (0-48), 0xFF espera las del byte siguiente, y de 0xF1 a 0xFD son ordenes
	ld a,b			;73d2
	and 03fh		;73d3   ; los seis bits bajos
	cp 031h		;73d5   ; menor que 0x31: una espera
	jr c,$+53		;73d7
	cp 03fh		;73d9   ; 0x3F: la espera va en el byte siguiente
	jr nz,orden_pista_salta		;73db
	call byte_pista		;73dd
	jr $+44		;73e0
orden_pista_salta:
	sub 031h		;73e2   ; desde 0
	ld h,000h		;73e4
	ld l,a			;73e6
	add hl,hl			;73e7   ; dos bytes por orden
	ld de,073f2h		;73e8   ; la tabla 0x73F2
	add hl,de			;73eb
	ld a,(hl)			;73ec
	inc hl			;73ed
	ld h,(hl)			;73ee
	inc hl			;73ef
	ld l,a			;73f0
	jp (hl)			;73f1   ; a su rutina

; ----------------------------------------------------------------------
; DATOS ordenes_pista: Las 13 ordenes, de 0xF1 a 0xFD
;   0x73f2..0x740c  (26 bytes)
DATA_ordenes_pista:
	defw 07410h,07445h,07570h,07575h,0757ah,075b5h,075d1h,0757fh,07584h,07589h,0740fh,0758eh,075d3h	; 73f2

; ======================================================================
; CODIGO 0x740c..0x79f9  (1517 bytes)
; ======================================================================


espera_pista:		; La espera, en HL
	ld h,000h		;740c
	ld l,a			;740e
orden_fb:		; 0xFB: nada; vuelve con HL en la propia rutina. Ninguna pista la usa
	ret			;740f
orden_f1:		; 0xF1: el ritmo, en dos bytes
	ld hl,0c3e6h		;7410   ; 0xC3E6: el ritmo de la musica
	ld a,(0c3dfh)		;7413   ; 0xC3DF: 0 la musica, 1 el efecto
	cp 001h		;7416   ; es el efecto?
	jr nz,orden_f1_musica		;7418
	call palabra_pista		;741a
	ld (0c3e8h),hl		;741d   ; 0xC3E8: el ritmo del efecto
	ld hl,00000h		;7420   ; cuenta desde ahora
	ld (0c3e4h),hl		;7423   ; 0xC3E4: lo que falta para el siguiente byte del efecto
	jr orden_f1_sigue		;7426
orden_f1_musica:
	call palabra_pista		;7428
	ld (0c3e6h),hl		;742b   ; 0xC3E6: el ritmo de la musica
	ld (0c3eah),hl		;742e   ; 0xC3EA: (copia del ritmo; nadie la lee)
	ld hl,00000h		;7431   ; cuenta desde ahora
	ld (0c3e2h),hl		;7434   ; 0xC3E2: lo que falta para el siguiente byte de la musica
orden_f1_sigue:
	jp lee_pista		;7437
byte_instrumento:		; El byte siguiente del instrumento
	push hl			;743a
	ld hl,(0c3f2h)		;743b   ; 0xC3F2: por donde va el instrumento
	ld a,(hl)			;743e
	inc hl			;743f   ; el siguiente
	ld (0c3f2h),hl		;7440   ; 0xC3F2: por donde va el instrumento
	pop hl			;7443
	ret			;7444
orden_f2:		; 0xF2: el instrumento de una voz (los dos bits altos, la voz)
	call byte_pista		;7445
	ld b,a			;7448
	and 0c0h		;7449   ; los dos bits altos
	rlca			;744b   ; son la voz
	rlca			;744c
	ld hl,0c3dfh		;744d   ; 0xC3DF: 0 la musica, 1 el efecto
	dec (hl)			;7450   ; es el efecto?
	jr nz,orden_f2_voz		;7451
	add a,003h		;7453   ; las voces 3, 4 y 5
orden_f2_voz:
	inc (hl)			;7455
	ld (0c3f6h),a		;7456   ; 0xC3F6: la voz que recibe el instrumento
	call borra_instrumento		;7459   ; el instrumento de antes, fuera
	ld a,b			;745c
	and 03fh		;745d   ; cual
	add a,a			;745f   ; dos bytes por instrumento
	ld e,a			;7460
	ld d,000h		;7461
	ld hl,07ad5h		;7463   ; la tabla 0x7AD5
	add hl,de			;7466
	ld e,(hl)			;7467
	inc hl			;7468
	ld d,(hl)			;7469
	ld (0c3f2h),de		;746a   ; 0xC3F2: por donde va el instrumento
instrumento:		; Las ordenes del instrumento, hasta 0xFF: F0 descenso, F1 vibrato, F2 tremolo, F4 envolvente, F6 deslizamiento y F7 atenuacion; F3 y F5 no hacen nada
	call byte_instrumento		;746e
	cp 0ffh		;7471   ; 0xFF: se acabo
	jp z,lee_pista		;7473
	cp 0f1h		;7476   ; 0xF1: vibrato
	jp z,instrumento_vibrato		;7478
	cp 0f2h		;747b   ; 0xF2: tremolo
	jp z,instrumento_tremolo		;747d
	cp 0f3h		;7480   ; 0xF3
	jr z,instrumento_f3		;7482
	cp 0f4h		;7484   ; 0xF4: envolvente
	jr z,instrumento_envolvente		;7486
	cp 0f5h		;7488   ; 0xF5
	jr z,instrumento_f5		;748a
	cp 0f6h		;748c   ; 0xF6: deslizamiento
	jr z,instrumento_desliza		;748e
	cp 0f7h		;7490   ; 0xF7: atenuacion
	jr z,instrumento_atenua		;7492
	ld hl,0c31ah		;7494   ; cualquier otra: el descenso, dos bytes
	call pon_de_instrumento		;7497
	ld hl,0c326h		;749a   ; 0xC326: cuanto baja el volumen (se lee y no se usa: baja siempre 1)
	call pon_de_instrumento		;749d
	jr instrumento_sigue		;74a0
instrumento_desliza:
	ld hl,0c32ch		;74a2   ; 0xC32C: el deslizamiento: cada cuantos tics
	call pon_de_instrumento		;74a5
	ld hl,0c338h		;74a8   ; 0xC338: cuanto se desliza
	call pon_de_instrumento		;74ab
	jr instrumento_sigue		;74ae
instrumento_atenua:
	ld hl,0c40fh		;74b0   ; 0xC40F: la atenuacion
	call pon_de_instrumento		;74b3
	jr instrumento_sigue		;74b6
instrumento_f5:
	ld hl,0c3c8h		;74b8   ; 0xC3C8: (la orden F5 del instrumento la escribe y nadie la lee)
	call pon_de_instrumento		;74bb
	jr instrumento_sigue		;74be
instrumento_envolvente:		; Una de las cuatro envolventes de 0x7AB9: siete bytes
	call byte_instrumento		;74c0
	ld b,a			;74c3   ; por 7
	add a,a			;74c4
	ld c,a			;74c5
	add a,a			;74c6
	add a,b			;74c7
	add a,c			;74c8
	ld d,000h		;74c9
	ld e,a			;74cb
	ld hl,07ab9h		;74cc   ; la tabla 0x7AB9
	add hl,de			;74cf
	ex de,hl			;74d0
	ld hl,0c33eh		;74d1   ; 0xC33E: la envolvente: los tics de la subida
	call pon_de_tabla		;74d4
	ld hl,0c344h		;74d7   ; 0xC344: la envolvente: hasta donde sube
	call pon_de_tabla		;74da
	ld hl,0c34ah		;74dd   ; 0xC34A: la envolvente: los tics de la caida
	call pon_de_tabla		;74e0
	ld hl,0c350h		;74e3   ; 0xC350: la envolvente: hasta donde cae
	call pon_de_tabla		;74e6
	ld hl,0c356h		;74e9   ; 0xC356: la envolvente: los tics del sosten
	call pon_de_tabla		;74ec
	ld hl,0c35ch		;74ef   ; 0xC35C: la envolvente: hasta donde baja el sosten
	call pon_de_tabla		;74f2
	ld hl,0c362h		;74f5   ; 0xC362: la envolvente: los tics del final
	call pon_de_tabla		;74f8
instrumento_sigue:
	jp instrumento		;74fb
instrumento_f3:
	call byte_instrumento		;74fe
	ld hl,0c409h		;7501   ; 0xC409: (la orden F3 del instrumento la escribe y nadie la lee)
	call pon_voz_instrumento		;7504
	jr instrumento_sigue		;7507
instrumento_vibrato:		; Retraso, tics y pasos
	ld hl,0c38ch		;7509   ; 0xC38C: el retraso del vibrato
	call pon_de_instrumento		;750c
	ld hl,0c392h		;750f   ; 0xC392: los tics del vibrato
	call pon_de_instrumento		;7512
	ld hl,0c398h		;7515   ; 0xC398: los pasos del vibrato
	call pon_de_instrumento		;7518
	jr instrumento_sigue		;751b
instrumento_tremolo:		; Retraso, tics y cuanto
	ld hl,0c3b0h		;751d   ; 0xC3B0: el retraso del tremolo
	call pon_de_instrumento		;7520
	ld hl,0c3b6h		;7523   ; 0xC3B6: los tics del tremolo
	call pon_de_instrumento		;7526
	ld hl,0c3bch		;7529   ; 0xC3BC: cuanto sube y baja el tremolo
	call pon_de_instrumento		;752c
	jr instrumento_sigue		;752f
pon_de_tabla:		; La variable HL de la voz del instrumento = (DE), y DE al siguiente
	ld a,(de)			;7531
	inc de			;7532
	jr pon_voz_instrumento		;7533
pon_de_instrumento:		; La variable HL de la voz del instrumento = el byte siguiente
	call byte_instrumento		;7535
pon_voz_instrumento:		; La variable HL de la voz del instrumento = A
	push de			;7538
	push hl			;7539
	ld de,(0c3f6h)		;753a   ; 0xC3F6: la voz que recibe el instrumento
	ld d,000h		;753e
	add hl,de			;7540
	ld (hl),a			;7541
	pop hl			;7542
	pop de			;7543
	ret			;7544
lee_voz_instrumento:		; Sin llamar desde nada que se ejecute: la usa 0x75DA
	push de			;7545
	push hl			;7546
	ld de,(0c3f6h)		;7547   ; 0xC3F6: la voz que recibe el instrumento
	ld d,000h		;754b
	add hl,de			;754d
	ld a,(hl)			;754e
	pop hl			;754f
	pop de			;7550
	ret			;7551
borra_instrumento:		; Sin descenso, envolvente, tremolo, vibrato ni deslizamiento
	xor a			;7552
	ld hl,0c31ah		;7553   ; 0xC31A: el descenso del volumen: cada cuantos tics
	call pon_voz_instrumento		;7556
	ld hl,0c344h		;7559   ; 0xC344: la envolvente: hasta donde sube
	call pon_voz_instrumento		;755c
	ld hl,0c3bch		;755f   ; 0xC3BC: cuanto sube y baja el tremolo
	call pon_voz_instrumento		;7562
	ld hl,0c398h		;7565   ; 0xC398: los pasos del vibrato
	call pon_voz_instrumento		;7568
	ld hl,0c32ch		;756b   ; 0xC32C: el deslizamiento: cada cuantos tics
	jr pon_voz_instrumento		;756e   ; y el deslizamiento, con el mismo cero
orden_f3:		; 0xF3: el volumen maximo de una voz
	ld hl,0c415h		;7570   ; 0xC415: el volumen maximo
	jr orden_con_voz_1		;7573
orden_f4:		; 0xF4: el transporte de una voz, con signo
	ld hl,0c3fdh		;7575   ; 0xC3FD: el transporte
orden_con_voz_1:
	jr orden_con_voz_2		;7578
orden_f5:		; 0xF5: escribe 0xC421, que nadie lee
	ld hl,0c421h		;757a   ; 0xC421: (la orden F5 la escribe y nadie la lee)
orden_con_voz_2:
	jr orden_con_voz_3		;757d
orden_f8:		; 0xF8: escribe 0xC427, que nadie lee
	ld hl,0c427h		;757f   ; 0xC427: (la orden F8 la escribe y nadie la lee)
orden_con_voz_3:
	jr orden_con_voz_4		;7582
orden_f9:		; 0xF9: la desafinacion de una voz
	ld hl,0c42dh		;7584   ; 0xC42D: la desafinacion
orden_con_voz_4:
	jr orden_con_voz_5		;7587
orden_fa:		; 0xFA: escribe 0xC433, que nadie lee
	ld hl,0c433h		;7589   ; 0xC433: (la orden FA la escribe y nadie la lee)
orden_con_voz_5:
	jr orden_con_voz		;758c
orden_fc:		; 0xFC: la atenuacion de una voz
	ld hl,0c40fh		;758e   ; 0xC40F: la atenuacion
orden_con_voz:		; Los dos bits altos, la voz; los seis bajos, el valor con signo
	call byte_pista		;7591
	ld b,a			;7594
	and 0c0h		;7595   ; los dos bits altos
	rlca			;7597   ; son la voz
	rlca			;7598
	push hl			;7599
	ld hl,0c3dfh		;759a   ; 0xC3DF: 0 la musica, 1 el efecto
	dec (hl)			;759d   ; es el efecto?
	jr nz,orden_con_voz_guarda		;759e
	add a,003h		;75a0   ; las voces 3, 4 y 5
orden_con_voz_guarda:
	inc (hl)			;75a2
	pop hl			;75a3
	ld e,a			;75a4
	ld d,000h		;75a5
	add hl,de			;75a7
	ld a,b			;75a8
	and 03fh		;75a9   ; los seis bajos
	bit 5,a		;75ab   ; negativo?
	jr z,orden_con_voz_pone		;75ad
	or 0c0h		;75af   ; con su signo
orden_con_voz_pone:
	ld (hl),a			;75b1
	jp orden_sigue		;75b2
orden_f6:		; 0xF6: el canal del PSG de una voz: 0x35, 0x36 o 0x37
	call byte_pista		;75b5
	ld b,a			;75b8
	and 0c0h		;75b9   ; los dos bits altos
	rlca			;75bb   ; son la voz
	rlca			;75bc
	ld hl,0c3dfh		;75bd   ; 0xC3DF: 0 la musica, 1 el efecto
	dec (hl)			;75c0   ; es el efecto?
	jr nz,orden_f6_pone		;75c1
	add a,003h		;75c3   ; las voces 3, 4 y 5
orden_f6_pone:
	inc (hl)			;75c5
	ld e,a			;75c6
	ld d,000h		;75c7
	ld hl,0c403h		;75c9   ; 0xC403: el canal de la voz (0x35-0x37)
	add hl,de			;75cc
	ld a,b			;75cd
	and 03fh		;75ce   ; los seis bajos, el canal
	ld (hl),a			;75d0
orden_f7:		; 0xF7: nada
	jr orden_sigue		;75d1
orden_fd:		; 0xFD: la musica volvera a empezar
	ld a,001h		;75d3
	ld (0c3ddh),a		;75d5   ; 0xC3DD: 1: la musica vuelve a empezar
	jr orden_sigue		;75d8
tono_suelto:		; Sin llamar: una nota con el periodo escrito en la pista. Llama a 0x76CF y vuelve a leer
	ld hl,0c3f7h		;75da   ; 0xC3F7: 1: la voz calla
	xor a			;75dd   ; la voz suena
	call pon_voz_instrumento		;75de
	ld hl,0c403h		;75e1   ; 0xC403: el canal de la voz (0x35-0x37)
	call lee_voz_instrumento		;75e4
	sub 035h		;75e7   ; su canal, 0-2
	ld c,a			;75e9
	add a,008h		;75ea   ; el registro del volumen
	ld d,a			;75ec
	ld hl,0c40fh		;75ed   ; 0xC40F: la atenuacion
	call lee_voz_instrumento		;75f0
	ld b,a			;75f3
	ld hl,0c415h		;75f4   ; 0xC415: el volumen maximo
	call lee_voz_instrumento		;75f7
	sub b			;75fa   ; menos la atenuacion
	and 00fh		;75fb
	ld e,a			;75fd
	ld hl,0c41bh		;75fe   ; 0xC41B: el volumen que suena
	call pon_voz_instrumento		;7601
	call psg		;7604   ; el volumen
	ld d,007h		;7607   ; el registro 7
	ld e,0b8h		;7609   ; tres tonos, sin ruido
	call psg		;760b
	ld hl,0c42dh		;760e   ; 0xC42D: la desafinacion
	call lee_voz_instrumento		;7611
	ld b,a			;7614
	call byte_pista		;7615   ; el periodo, byte bajo
	sub b			;7618   ; menos la desafinacion
	ld e,a			;7619
	ld hl,0c374h		;761a   ; 0xC374: el tono que suena, byte bajo
	call pon_voz_instrumento		;761d
	ld a,c			;7620
	add a,a			;7621   ; dos registros por canal
	ld d,a			;7622
	call psg		;7623
	call byte_pista		;7626   ; y el alto
	ld e,a			;7629
	ld hl,0c375h		;762a   ; 0xC375: el tono que suena, byte alto
	call pon_voz_instrumento		;762d
	inc d			;7630
	call psg		;7631
	call nota_cuentas		;7634
orden_sigue:		; A por el byte siguiente
	jp lee_pista		;7637
nota:		; Empieza la nota de 0xC3F5: volumen, periodo y todas las cuentas del instrumento
	ld a,(0c3dfh)		;763a   ; 0xC3DF: 0 la musica, 1 el efecto
	cp 001h		;763d   ; es el efecto?
	jr nz,nota_musica		;763f
	ld hl,0c403h		;7641   ; 0xC403: el canal de la voz (0x35-0x37)
	call lee_voz		;7644
	sub 035h		;7647   ; su canal, 0-2
	ld e,a			;7649
	ld d,000h		;764a
	ld hl,0c3dah		;764c   ; 0xC3DA: los tres canales: 1 si los tiene un efecto
	add hl,de			;764f
	ld (hl),001h		;7650   ; desde ahora es suyo
	jr nota_suena		;7652
nota_musica:
	ld hl,0c403h		;7654   ; 0xC403: el canal de la voz (0x35-0x37)
	call lee_voz		;7657
	sub 035h		;765a   ; su canal, 0-2
	ld e,a			;765c
	ld d,000h		;765d
	ld hl,0c3dah		;765f   ; 0xC3DA: los tres canales: 1 si los tiene un efecto
	add hl,de			;7662
	ld a,(hl)			;7663
	or a			;7664
	ret nz			;7665   ; lo tiene un efecto: la nota no suena
nota_suena:
	xor a			;7666   ; la voz suena
	ld hl,0c3f7h		;7667   ; 0xC3F7: 1: la voz calla
	call pon_voz		;766a
	ld hl,0c403h		;766d   ; 0xC403: el canal de la voz (0x35-0x37)
	call lee_voz		;7670
	sub 035h		;7673   ; su canal, 0-2
	ld c,a			;7675
	add a,008h		;7676   ; el registro del volumen
	ld d,a			;7678
	ld hl,0c40fh		;7679   ; 0xC40F: la atenuacion
	call lee_voz		;767c   ; la atenuacion
	ld b,a			;767f
	ld hl,0c415h		;7680   ; 0xC415: el volumen maximo
	call lee_voz		;7683   ; el volumen maximo
	sub b			;7686   ; menos la atenuacion
	call pon_voz		;7687
	and 00fh		;768a   ; de 0 a 15
	ld e,a			;768c
	ld hl,0c41bh		;768d   ; 0xC41B: el volumen que suena
	call pon_voz		;7690
	call psg		;7693   ; el volumen
	ld d,007h		;7696   ; el registro 7
	ld e,0b8h		;7698   ; tres tonos, sin ruido
	call psg		;769a
	ld a,(0c3f5h)		;769d   ; 0xC3F5: la nota
	add a,a			;76a0   ; dos bytes por nota
	ld e,a			;76a1
	ld d,000h		;76a2
	ld hl,079f9h		;76a4   ; los periodos
	add hl,de			;76a7
	ld e,(hl)			;76a8
	inc hl			;76a9
	push hl			;76aa
	ld hl,0c42dh		;76ab   ; 0xC42D: la desafinacion
	call lee_voz		;76ae   ; la desafinacion
	ld b,a			;76b1
	ld a,e			;76b2
	sub b			;76b3   ; se resta al periodo
	ld e,a			;76b4
	ld hl,0c374h		;76b5   ; 0xC374: el tono que suena, byte bajo
	call pon_voz_doble		;76b8
	ld a,c			;76bb
	add a,a			;76bc   ; dos registros por canal
	ld d,a			;76bd
	call psg		;76be   ; el periodo, byte bajo
	pop hl			;76c1
	ld e,(hl)			;76c2
	inc hl			;76c3
	ld a,e			;76c4
	ld hl,0c375h		;76c5   ; 0xC375: el tono que suena, byte alto
	call pon_voz_doble		;76c8
	inc d			;76cb
	call psg		;76cc   ; y el alto
nota_cuentas:
	xor a			;76cf   ; el primer tramo de la envolvente
	ld hl,0c36eh		;76d0   ; 0xC36E: el tramo de la envolvente (0-3)
	call pon_voz		;76d3
	ld hl,0c39eh		;76d6   ; 0xC39E: hacia donde va el vibrato
	call pon_voz		;76d9
	ld hl,0c3c2h		;76dc   ; 0xC3C2: hacia donde va el tremolo
	call pon_voz		;76df
	ld hl,0c33eh		;76e2   ; las cuentas, a su valor
	ld de,0c368h		;76e5   ; 0xC368: lo que falta para mover la envolvente
	call copia_voz		;76e8
	ld hl,0c31ah		;76eb   ; 0xC31A: el descenso del volumen: cada cuantos tics
	ld de,0c320h		;76ee   ; 0xC320: lo que falta para el descenso
	call copia_voz		;76f1
	ld hl,0c38ch		;76f4   ; 0xC38C: el retraso del vibrato
	ld de,0c380h		;76f7   ; 0xC380: lo que falta para el vibrato
	call copia_voz		;76fa
	ld hl,0c3b0h		;76fd   ; 0xC3B0: el retraso del tremolo
	ld de,0c3a4h		;7700   ; 0xC3A4: lo que falta para el tremolo
	call copia_voz		;7703
	ld hl,0c32ch		;7706   ; 0xC32C: el deslizamiento: cada cuantos tics
	ld de,0c332h		;7709   ; 0xC332: lo que falta para deslizar
	jp copia_voz		;770c
voces_tic:		; Un tic de las seis voces: las de la musica solo si su canal no lo tiene un efecto, y las del efecto solo si lo tienen
	xor a			;770f
voces_tic_musica:
	push af			;7710
	ld (0c3f4h),a		;7711   ; 0xC3F4: la voz: 0-2 musica, 3-5 efecto
	ld hl,0c403h		;7714   ; 0xC403: el canal de la voz (0x35-0x37)
	call lee_voz		;7717
	sub 035h		;771a   ; su canal, 0-2
	ld h,000h		;771c
	ld l,a			;771e
	ld de,0c3dah		;771f   ; 0xC3DA: los tres canales: 1 si los tiene un efecto
	add hl,de			;7722
	ld a,(hl)			;7723
	or a			;7724   ; lo tiene un efecto?
	jr nz,voces_tic_musica_otra		;7725
	ld hl,0c3f7h		;7727   ; 0xC3F7: 1: la voz calla
	call lee_voz		;772a
	or a			;772d   ; calla?
	jr nz,voces_tic_musica_otra		;772e
	call tremolo		;7730   ; el tremolo
	call descenso		;7733   ; el descenso
	call envolvente		;7736   ; la envolvente
	call vibrato		;7739   ; el vibrato
	call desliza		;773c   ; el deslizamiento
voces_tic_musica_otra:
	pop af			;773f
	inc a			;7740
	cp 003h		;7741   ; tres voces
	jr nz,voces_tic_musica		;7743
voces_tic_efecto:
	push af			;7745
	ld (0c3f4h),a		;7746   ; 0xC3F4: la voz: 0-2 musica, 3-5 efecto
	ld hl,0c403h		;7749   ; 0xC403: el canal de la voz (0x35-0x37)
	call lee_voz		;774c
	sub 035h		;774f   ; su canal, 0-2
	ld h,000h		;7751
	ld l,a			;7753
	ld de,0c3dah		;7754   ; 0xC3DA: los tres canales: 1 si los tiene un efecto
	add hl,de			;7757
	ld a,(hl)			;7758
	or a			;7759   ; lo tiene el efecto?
	jr z,voces_tic_efecto_otra		;775a
	ld hl,0c3f7h		;775c   ; 0xC3F7: 1: la voz calla
	call lee_voz		;775f
	or a			;7762   ; calla?
	jr nz,voces_tic_efecto_otra		;7763
	call tremolo		;7765   ; el tremolo
	call descenso		;7768   ; el descenso
	call envolvente		;776b   ; la envolvente
	call vibrato		;776e   ; el vibrato
	call desliza		;7771   ; el deslizamiento
voces_tic_efecto_otra:
	pop af			;7774
	inc a			;7775
	cp 006h		;7776   ; hasta la voz 5
	jr nz,voces_tic_efecto		;7778
	ret			;777a
descenso:		; El volumen baja uno cada tantos tics
	ld hl,0c31ah		;777b   ; 0xC31A: el descenso del volumen: cada cuantos tics
	call lee_voz		;777e
	or a			;7781   ; no hay
	ret z			;7782
	ld hl,0c320h		;7783   ; 0xC320: lo que falta para el descenso
	call lee_voz		;7786
	dec a			;7789   ; todavia no
	jp nz,pon_voz		;778a
	ld hl,0c31ah		;778d   ; 0xC31A: el descenso del volumen: cada cuantos tics
	call lee_voz		;7790
	ld hl,0c320h		;7793   ; 0xC320: lo que falta para el descenso
	call pon_voz		;7796
	ld hl,0c326h		;7799   ; 0xC326: cuanto baja el volumen (se lee y no se usa: baja siempre 1)
	call lee_voz		;779c
	ld b,a			;779f   ; (se lee y no se usa)
	ld hl,0c41bh		;77a0   ; 0xC41B: el volumen que suena
	call lee_voz		;77a3
	or a			;77a6   ; no pasa de cero
	jr z,pon_volumen		;77a7
	dec a			;77a9
pon_volumen:		; El volumen de la voz, y al PSG
	ld hl,0c41bh		;77aa   ; 0xC41B: el volumen que suena
	call pon_voz		;77ad
	push af			;77b0
	ld hl,0c403h		;77b1   ; 0xC403: el canal de la voz (0x35-0x37)
	call lee_voz		;77b4
	sub 035h		;77b7   ; su canal, 0-2
	add a,008h		;77b9   ; el registro del volumen
	ld d,a			;77bb
	pop af			;77bc
	and 00fh		;77bd   ; de 0 a 15
	ld e,a			;77bf
	jp psg		;77c0
envolvente:		; Cuatro tramos: sube hasta un volumen, cae hasta otro, baja despacio hasta un tercero y se apaga
	ld hl,0c344h		;77c3   ; 0xC344: la envolvente: hasta donde sube
	call lee_voz		;77c6
	or a			;77c9   ; no hay
	ret z			;77ca
	ld hl,0c368h		;77cb   ; 0xC368: lo que falta para mover la envolvente
	call lee_voz		;77ce
	dec a			;77d1   ; todavia no
	or a			;77d2
	jp nz,pon_voz		;77d3
	ld hl,0c36eh		;77d6   ; 0xC36E: el tramo de la envolvente (0-3)
	call lee_voz		;77d9
	cp 001h		;77dc   ; el segundo tramo
	jr z,envolvente_cae		;77de
	cp 002h		;77e0   ; el tercero
	jr z,envolvente_sosten		;77e2
	cp 003h		;77e4   ; el cuarto
	jp z,envolvente_apaga		;77e6
	ld hl,0c33eh		;77e9   ; el primero: sube
	ld de,0c368h		;77ec   ; 0xC368: lo que falta para mover la envolvente
	call copia_voz		;77ef
	ld hl,0c344h		;77f2   ; 0xC344: la envolvente: hasta donde sube
	call lee_voz		;77f5
	ld b,a			;77f8
	ld hl,0c41bh		;77f9   ; 0xC41B: el volumen que suena
	call lee_voz		;77fc
	inc a			;77ff   ; uno mas
	cp b			;7800   ; ha llegado?
	jr c,envolvente_pone		;7801
	ld hl,0c34ah		;7803   ; 0xC34A: la envolvente: los tics de la caida
	ld de,0c368h		;7806   ; 0xC368: lo que falta para mover la envolvente
	call copia_voz		;7809
	ld a,001h		;780c   ; si: al segundo tramo
	ld hl,0c36eh		;780e   ; 0xC36E: el tramo de la envolvente (0-3)
	call pon_voz		;7811
	ld hl,0c344h		;7814   ; 0xC344: la envolvente: hasta donde sube
	call lee_voz		;7817
envolvente_pone:
	jr pon_volumen		;781a
envolvente_cae:		; Falta el `call lee_voz` que si esta en 0x7860: compara el destino con el destino menos uno, y la caida se hace de golpe
	ld hl,0c34ah		;781c   ; 0xC34A: la envolvente: los tics de la caida
	ld de,0c368h		;781f   ; 0xC368: lo que falta para mover la envolvente
	call copia_voz		;7822
	ld hl,0c350h		;7825   ; 0xC350: la envolvente: hasta donde cae
	call lee_voz		;7828
	ld b,a			;782b   ; B = hasta donde
	ld hl,0c41bh		;782c   ; HL si, pero no se lee: A sigue siendo el destino
	dec a			;782f   ; destino menos uno
	cp b			;7830   ; siempre es menor
	jr nc,envolvente_cae_pone		;7831
	ld hl,0c356h		;7833   ; 0xC356: la envolvente: los tics del sosten
	ld de,0c368h		;7836   ; 0xC368: lo que falta para mover la envolvente
	call copia_voz		;7839
	ld a,002h		;783c   ; al tercer tramo
	ld hl,0c36eh		;783e   ; 0xC36E: el tramo de la envolvente (0-3)
	call pon_voz		;7841   ; y el volumen, ya en el destino
	ld hl,0c350h		;7844   ; 0xC350: la envolvente: hasta donde cae
	call lee_voz		;7847
envolvente_cae_pone:
	jp pon_volumen		;784a
envolvente_sosten:
	ld hl,0c356h		;784d   ; 0xC356: la envolvente: los tics del sosten
	ld de,0c368h		;7850   ; 0xC368: lo que falta para mover la envolvente
	call copia_voz		;7853
	ld hl,0c35ch		;7856   ; 0xC35C: la envolvente: hasta donde baja el sosten
	call lee_voz		;7859
	ld b,a			;785c   ; B = hasta donde
	ld hl,0c41bh		;785d   ; 0xC41B: el volumen que suena
	call lee_voz		;7860
	dec a			;7863   ; uno menos
	cp b			;7864   ; ha llegado?
	jr nc,envolvente_sosten_pone		;7865
	ld hl,0c362h		;7867   ; 0xC362: la envolvente: los tics del final
	ld de,0c368h		;786a   ; 0xC368: lo que falta para mover la envolvente
	call copia_voz		;786d
	ld a,003h		;7870   ; al cuarto tramo
	ld hl,0c36eh		;7872   ; 0xC36E: el tramo de la envolvente (0-3)
	call pon_voz		;7875
	ld hl,0c35ch		;7878   ; 0xC35C: la envolvente: hasta donde baja el sosten
	call lee_voz		;787b
envolvente_sosten_pone:
	jp pon_volumen		;787e
envolvente_apaga:
	ld hl,0c362h		;7881   ; 0xC362: la envolvente: los tics del final
	ld de,0c368h		;7884   ; 0xC368: lo que falta para mover la envolvente
	call copia_voz		;7887
	ld hl,0c41bh		;788a   ; 0xC41B: el volumen que suena
	call lee_voz		;788d
	or a			;7890   ; ya es cero
	jr z,envolvente_apaga_pone		;7891
	dec a			;7893   ; uno menos
envolvente_apaga_pone:
	jp pon_volumen		;7894
tremolo:		; El volumen sube y baja una cantidad fija
	ld hl,0c3bch		;7897   ; 0xC3BC: cuanto sube y baja el tremolo
	call lee_voz		;789a
	or a			;789d   ; no hay
	ret z			;789e
	ld hl,0c3a4h		;789f   ; 0xC3A4: lo que falta para el tremolo
	call lee_voz		;78a2
	dec a			;78a5
	or a			;78a6   ; todavia no
	jp nz,pon_voz		;78a7
	ld hl,0c3c2h		;78aa   ; 0xC3C2: hacia donde va el tremolo
	call lee_voz		;78ad
	or a			;78b0   ; que toca?
	jr z,tremolo_sube		;78b1
	ld hl,0c3b6h		;78b3   ; 0xC3B6: los tics del tremolo
	ld de,0c3a4h		;78b6   ; 0xC3A4: lo que falta para el tremolo
	call copia_voz		;78b9
	ld hl,0c3c2h		;78bc   ; 0xC3C2: hacia donde va el tremolo
	xor a			;78bf   ; la proxima, sube
	call pon_voz		;78c0
	ld hl,0c3bch		;78c3   ; 0xC3BC: cuanto sube y baja el tremolo
	call lee_voz		;78c6
	ld b,a			;78c9
	ld hl,0c41bh		;78ca   ; 0xC41B: el volumen que suena
	call lee_voz		;78cd
	sub b			;78d0   ; baja
	jr nc,tremolo_pone		;78d1
	xor a			;78d3   ; sin pasar de cero
tremolo_pone:
	jp pon_volumen		;78d4
tremolo_sube:
	ld hl,0c3b6h		;78d7   ; 0xC3B6: los tics del tremolo
	ld de,0c3a4h		;78da   ; 0xC3A4: lo que falta para el tremolo
	call copia_voz		;78dd
	ld hl,0c3c2h		;78e0   ; 0xC3C2: hacia donde va el tremolo
	ld a,001h		;78e3   ; la proxima, baja
	call pon_voz		;78e5
	ld hl,0c3bch		;78e8   ; 0xC3BC: cuanto sube y baja el tremolo
	call lee_voz		;78eb
	ld b,a			;78ee
	ld hl,0c41bh		;78ef   ; 0xC41B: el volumen que suena
	call lee_voz		;78f2
	add a,b			;78f5   ; sube
	cp 010h		;78f6   ; sin pasar de 15
	jr c,tremolo_sube_pone		;78f8
	ld a,00fh		;78fa
tremolo_sube_pone:
	jp pon_volumen		;78fc
vibrato:		; El periodo baja unos pasos y vuelve a subirlos
	ld hl,0c398h		;78ff   ; 0xC398: los pasos del vibrato
	call lee_voz		;7902
	or a			;7905   ; no hay
	ret z			;7906
	ld hl,0c380h		;7907   ; 0xC380: lo que falta para el vibrato
	call lee_voz		;790a
	dec a			;790d
	or a			;790e   ; todavia no
	jp nz,pon_voz		;790f
	ld hl,0c39eh		;7912   ; 0xC39E: hacia donde va el vibrato
	call lee_voz		;7915
	cp 001h		;7918   ; hacia donde va?
	jr z,vibrato_sube		;791a
	ld hl,0c392h		;791c   ; 0xC392: los tics del vibrato
	ld de,0c380h		;791f   ; 0xC380: lo que falta para el vibrato
	call copia_voz		;7922
	ld hl,0c398h		;7925   ; 0xC398: los pasos del vibrato
	call lee_voz		;7928
	ld b,a			;792b
	ld hl,0c386h		;792c   ; 0xC386: los pasos dados del vibrato
	call lee_voz		;792f
	inc a			;7932   ; un paso mas
	call pon_voz		;7933
	cp b			;7936   ; todos?
	jr c,vibrato_baja		;7937
	xor a			;7939   ; la proxima, al reves
	ld hl,0c386h		;793a   ; 0xC386: los pasos dados del vibrato
	call pon_voz		;793d
	inc a			;7940
	ld hl,0c39eh		;7941   ; 0xC39E: hacia donde va el vibrato
	call pon_voz		;7944
vibrato_baja:
	ld hl,0c374h		;7947   ; 0xC374: el tono que suena, byte bajo
	call lee_voz_doble		;794a
	ld c,a			;794d
	ld hl,0c375h		;794e   ; 0xC375: el tono que suena, byte alto
	call lee_voz_doble		;7951
	ld b,a			;7954
	dec bc			;7955   ; el periodo, uno menos: mas agudo
	jr pon_periodo		;7956
vibrato_sube:
	ld hl,0c392h		;7958   ; 0xC392: los tics del vibrato
	ld de,0c380h		;795b   ; 0xC380: lo que falta para el vibrato
	call copia_voz		;795e
	ld hl,0c398h		;7961   ; 0xC398: los pasos del vibrato
	call lee_voz		;7964
	ld b,a			;7967
	ld hl,0c386h		;7968   ; 0xC386: los pasos dados del vibrato
	call lee_voz		;796b
	inc a			;796e   ; un paso mas
	call pon_voz		;796f
	cp b			;7972   ; todos?
	jr c,vibrato_sube_periodo		;7973
	xor a			;7975   ; la proxima, al reves
	ld hl,0c39eh		;7976   ; 0xC39E: hacia donde va el vibrato
	call pon_voz		;7979
	ld hl,0c386h		;797c   ; 0xC386: los pasos dados del vibrato
	call pon_voz		;797f
vibrato_sube_periodo:
	ld hl,0c374h		;7982   ; 0xC374: el tono que suena, byte bajo
	call lee_voz_doble		;7985
	ld c,a			;7988
	ld hl,0c375h		;7989   ; 0xC375: el tono que suena, byte alto
	call lee_voz_doble		;798c
	ld b,a			;798f
	inc bc			;7990   ; el periodo, uno mas: mas grave
pon_periodo:		; El periodo BC de la voz, y al PSG
	ld a,c			;7991
	ld hl,0c374h		;7992   ; 0xC374: el tono que suena, byte bajo
	call pon_voz_doble		;7995
	ld a,b			;7998
	ld hl,0c375h		;7999   ; 0xC375: el tono que suena, byte alto
	call pon_voz_doble		;799c
	push af			;799f
	ld hl,0c403h		;79a0   ; 0xC403: el canal de la voz (0x35-0x37)
	call lee_voz		;79a3
	sub 035h		;79a6   ; su canal, 0-2
	add a,a			;79a8   ; dos registros por canal
	ld d,a			;79a9
	pop af			;79aa
	ld e,c			;79ab
	call psg		;79ac   ; el byte bajo
	inc d			;79af   ; el siguiente registro
	ld e,b			;79b0
	jp psg		;79b1   ; y el alto
desliza:		; Cada tantos tics suma al periodo una cantidad con signo
	ld hl,0c32ch		;79b4   ; 0xC32C: el deslizamiento: cada cuantos tics
	call lee_voz		;79b7
	or a			;79ba   ; no hay
	ret z			;79bb
	ld hl,0c332h		;79bc   ; 0xC332: lo que falta para deslizar
	call lee_voz		;79bf
	dec a			;79c2
	or a			;79c3   ; todavia no
	jp nz,pon_voz		;79c4
	ld hl,0c32ch		;79c7   ; 0xC32C: el deslizamiento: cada cuantos tics
	call lee_voz		;79ca
	ld hl,0c332h		;79cd   ; 0xC332: lo que falta para deslizar
	call pon_voz		;79d0
	ld hl,0c338h		;79d3   ; 0xC338: cuanto se desliza
	call lee_voz		;79d6
	bit 7,a		;79d9   ; negativa?
	jr z,desliza_positivo		;79db
	ld d,0ffh		;79dd   ; con su signo
	jr desliza_suma		;79df
desliza_positivo:
	ld d,000h		;79e1
desliza_suma:
	ld e,a			;79e3
	ld hl,0c374h		;79e4   ; 0xC374: el tono que suena, byte bajo
	call lee_voz_doble		;79e7
	ld c,a			;79ea
	ld hl,0c375h		;79eb   ; 0xC375: el tono que suena, byte alto
	call lee_voz_doble		;79ee
	ld b,a			;79f1
	ld h,b			;79f2
	ld l,c			;79f3
	add hl,de			;79f4   ; el periodo nuevo
	ld b,h			;79f5
	ld c,l			;79f6
	jr pon_periodo		;79f7

; ----------------------------------------------------------------------
; DATOS periodos: Los periodos del PSG de 96 notas, dos bytes cada una: ocho
;   octavas desde el do de 33 Hz
;   0x79f9..0x7ab9  (192 bytes)
DATA_periodos:
	defw 00d5dh,00c9ch,00be7h,00b3ch,00a9bh,00a02h,00973h,008ebh,0086bh,007f2h,00780h,00714h	; 79f9
	defw 006afh,0064eh,005f4h,0059eh,0054eh,00501h,004bah,00476h,00436h,003f9h,003c0h,0038ah	; 7a11
	defw 00357h,00327h,002fah,002cfh,002a7h,00281h,0025dh,0023bh,0021bh,001fdh,001e0h,001c5h	; 7a29
	defw 001ach,00194h,0017dh,00168h,00153h,00140h,0012eh,0011dh,0010dh,000feh,000f0h,000e3h	; 7a41
	defw 000d6h,000cah,000beh,000b4h,000aah,000a0h,00097h,0008fh,00087h,0007fh,00078h,00071h	; 7a59
	defw 0006bh,00065h,0005fh,0005ah,00055h,00050h,0004ch,00047h,00043h,00040h,0003ch,00039h	; 7a71
	defw 00035h,00032h,00030h,0002dh,0002ah,00028h,00026h,00024h,00022h,00020h,0001eh,0001ch	; 7a89
	defw 0001bh,00019h,00018h,00016h,00015h,00014h,00013h,00012h,00011h,00010h,0000fh,0000eh	; 7aa1

; ----------------------------------------------------------------------
; DATOS envolventes: Las cuatro envolventes: tics de la subida, hasta donde,
;   tics de la caida, hasta donde, tics del sosten, hasta donde, tics del
;   final
;   0x7ab9..0x7ad5  (28 bytes)
DATA_envolventes:
	defb 002h,00fh,008h,00dh,006h,00ch,006h	; 7ab9
	defb 002h,00fh,015h,00eh,015h,00dh,035h	; 7ac0
	defb 005h,00fh,002h,00dh,002h,00ch,002h	; 7ac7
	defb 001h,00fh,002h,00dh,002h,00bh,005h	; 7ace

; ----------------------------------------------------------------------
; DATOS instrumentos: Los nueve instrumentos
;   0x7ad5..0x7ae7  (18 bytes)
DATA_instrumentos:
	defw 07ae7h,07af2h,07afdh,07b01h,07b08h,07b0ch,07b15h,07b1eh,07b27h	; 7ad5

; ----------------------------------------------------------------------
; DATOS instrumentos_datos: Sus ordenes, cada uno hasta 0xFF
;   0x7ae7..0x7b2e  (71 bytes)
DATA_instrumentos_datos:
	defb 0f4h,000h,0f2h,00ah,005h,001h,0f1h,00ah,005h,001h,0ffh,0f4h,001h,0f2h,021h,011h	; 7ae7  ..............!.
	defb 001h,0f1h,021h,011h,001h,0ffh,0f0h,003h,001h,0ffh,0f4h,003h,0f2h,005h,002h,003h	; 7af7  ..!.............
	defb 0ffh,0f6h,001h,03ch,0ffh,0f7h,002h,0f0h,007h,003h,0f6h,001h,03ch,0ffh,0f7h,001h	; 7b07  ...<........<...
	defb 0f0h,00ah,001h,0f6h,001h,03ch,0ffh,0f7h,0ffh,0f0h,002h,001h,0f6h,001h,0fbh,0ffh	; 7b17  .....<..........
	defb 0f0h,002h,001h,0f6h,001h,0fbh,0ffh	; 7b27

; ----------------------------------------------------------------------
; DATOS efectos: Los ocho efectos: coger un premio, el tic del tiempo parado,
;   derribar a un enemigo, la tecla de los mensajes, la bomba al caer, la
;   explosion, el disparo y el laser
;   0x7b2e..0x7b3e  (16 bytes)
DATA_efectos:
	defw 07bb0h,07ec8h,07b7bh,07bdah,07b53h,07b5bh,07b65h,07b3eh	; 7b2e

; ----------------------------------------------------------------------
; DATOS efecto_8: Efecto 8: el laser
;   0x7b3e..0x7b53  (21 bytes)
DATA_efecto_8:
	defb 0f6h,036h,0f2h,008h,03bh,0cch,03bh,0cch,03bh,0cch,03bh,0cch,03bh,0cch,03bh,0cch	; 7b3e  .6..;.;.;.;.;.;.
	defb 03bh,0cch,03bh,0cch,0feh	; 7b4e

; ----------------------------------------------------------------------
; DATOS efecto_5: Efecto 5: la bomba al caer
;   0x7b53..0x7b5b  (8 bytes)
DATA_efecto_5:
	defb 0f6h,036h,0f2h,006h,017h,0ffh,060h,0feh	; 7b53  .6....`.

; ----------------------------------------------------------------------
; DATOS efecto_6: Efecto 6: la explosion de la bomba
;   0x7b5b..0x7b65  (10 bytes)
DATA_efecto_6:
	defb 0f6h,036h,0f2h,004h,0f1h,0b4h,000h,007h,0f0h,0feh	; 7b5b  .6........

; ----------------------------------------------------------------------
; DATOS efecto_7: Efecto 7: el disparo
;   0x7b65..0x7b7b  (22 bytes)
DATA_efecto_7:
	defb 0f6h,036h,0f3h,011h,0f2h,005h,0f4h,00ch,0f1h,0c8h,000h,035h,0d8h,035h,0d8h,035h	; 7b65  .6.........5.5.5
	defb 0d8h,035h,0d8h,035h,0d8h,0feh	; 7b75

; ----------------------------------------------------------------------
; DATOS efecto_3: Efecto 3: derribar a un enemigo
;   0x7b7b..0x7b87  (12 bytes)
DATA_efecto_3:
	defb 0f6h,036h,0f2h,004h,0f3h,00fh,0f1h,0c8h,000h,005h,0f0h,0feh	; 7b7b  .6..........

; ----------------------------------------------------------------------
; DATOS musica_4: Musica 0x84: la nave estalla
;   0x7b87..0x7ba1  (26 bytes)
DATA_musica_4:
	defb 0f6h,036h,0f3h,00fh,0f2h,006h,0f4h,00ch,0f1h,064h,000h,03ch,0d8h,03ch,0d8h,03ch	; 7b87  .6.......d.<.<.<
	defb 0d8h,03ch,0d8h,03ch,0d8h,03ch,0d8h,03ch,0f0h,0feh	; 7b97  .<.<.<.<..

; ----------------------------------------------------------------------
; DATOS musica_3: Musica 0x83: la pausa
;   0x7ba1..0x7bb0  (15 bytes)
DATA_musica_3:
	defb 0f6h,036h,0f2h,003h,0f4h,00ch,032h,0f6h,077h,0f2h,043h,07bh,0ffh,0c0h,0feh	; 7ba1  .6....2.w.C{...

; ----------------------------------------------------------------------
; DATOS efecto_1: Efecto 1: coger un premio
;   0x7bb0..0x7bda  (42 bytes)
DATA_efecto_1:
	defb 0f6h,036h,0f3h,004h,0f2h,007h,0f1h,0c8h,000h,038h,0cch,038h,0cch,038h,0cch,038h	; 7bb0  .6.......8.8.8.8
	defb 0cch,038h,0cch,038h,0cch,038h,0cch,038h,0cch,038h,0cch,038h,0cch,038h,0cch,038h	; 7bc0  .8.8.8.8.8.8.8.8
	defb 0cch,038h,0cch,038h,0cch,038h,0cch,038h,0cch,0feh	; 7bd0  .8.8.8.8..

; ----------------------------------------------------------------------
; DATOS efecto_4: Efecto 4: la tecla de los mensajes
;   0x7bda..0x7be6  (12 bytes)
DATA_efecto_4:
	defb 0f6h,037h,0f2h,000h,0f1h,076h,000h,021h,0cch,03fh,0e4h,0feh	; 7bda  .7...v.!.?..

; ----------------------------------------------------------------------
; DATOS musicas: Las siete musicas: empezar, el nombre, GAME OVER, la pausa,
;   la muerte, la fase y el final de la fase
;   0x7be6..0x7bf4  (14 bytes)
DATA_musicas:
	defw 07c66h,07d26h,07dfch,07ba1h,07b87h,07bf4h,07e55h	; 7be6

; ----------------------------------------------------------------------
; DATOS musica_5: Musica 0x85: la fase
;   0x7bf4..0x7c66  (114 bytes)
DATA_musica_5:
	defb 0fdh,0f6h,035h,0f2h,000h,01bh,0f6h,076h,0f2h,040h,058h,0f6h,0b7h,0f2h,082h,0f3h	; 7bf4  ..5....v.@X.....
	defb 08fh,08ch,0d8h,087h,0d8h,08ah,0d8h,01dh,05ah,08fh,0d8h,08ch,0d8h,087h,0d8h,01fh	; 7c04  ........Z.......
	defb 05bh,08ah,0d8h,08fh,0d8h,08ch,0d8h,01dh,05ah,087h,0d8h,08ah,0d8h,08fh,0d8h,01bh	; 7c14  [.......Z.......
	defb 058h,08ch,0d8h,087h,0d8h,01ah,056h,08ah,0d8h,08fh,0d8h,018h,054h,088h,0d8h,08ch	; 7c24  X.....V.....T...
	defb 0d8h,083h,0d8h,087h,0d8h,088h,0d8h,08ch,0d8h,083h,0d8h,087h,0d8h,088h,0d8h,08ch	; 7c34  ................
	defb 0d8h,083h,0d8h,087h,0d8h,018h,054h,088h,0cch,014h,051h,0cch,016h,053h,08ch,0cch	; 7c44  ......T...Q..S..
	defb 018h,054h,0cch,01ah,056h,083h,0cch,016h,053h,0cch,018h,054h,087h,0cch,01ah,056h	; 7c54  .T..V...S..T...V
	defb 0cch,0feh	; 7c64

; ----------------------------------------------------------------------
; DATOS musica_0: Musica 0x80: empezar
;   0x7c66..0x7d26  (192 bytes)
DATA_musica_0:
	defb 0f6h,035h,0f2h,000h,0f1h,02ch,001h,01dh,0f6h,076h,0f2h,040h,058h,0f6h,0b7h,0f2h	; 7c66  .5...,...v.@X...
	defb 082h,0f3h,08fh,091h,0d8h,03fh,07fh,08ch,0d8h,018h,055h,089h,0d8h,018h,055h,091h	; 7c76  .....?....U...U.
	defb 0d8h,01dh,058h,08ch,0d8h,089h,0d8h,091h,0d8h,08ch,0d8h,03fh,07fh,089h,0d8h,01fh	; 7c86  ..X........?....
	defb 058h,093h,0d8h,08ch,0d8h,089h,0d8h,01dh,058h,093h,0d8h,08ch,0d8h,01fh,058h,089h	; 7c96  X.......X.....X.
	defb 0d8h,093h,0d8h,01dh,058h,091h,0d8h,03fh,07fh,08ch,0d8h,018h,055h,089h,0d8h,018h	; 7ca6  ....X..?....U...
	defb 055h,091h,0d8h,01dh,058h,08ch,0d8h,089h,0d8h,091h,0d8h,08ch,0d8h,03fh,07fh,089h	; 7cb6  U...X........?..
	defb 0d8h,01fh,058h,093h,0d8h,08ch,0d8h,089h,0d8h,01dh,058h,093h,0d8h,08ch,0d8h,01fh	; 7cc6  ..X.......X.....
	defb 058h,089h,0d8h,093h,0d8h,01dh,05dh,085h,0d8h,01ch,05ch,087h,0d8h,01dh,05dh,089h	; 7cd6  X.....]...\...].
	defb 0d8h,01ah,05ah,087h,0d8h,01ch,05ch,089h,0d8h,01ah,05ah,08ah,0d8h,01ch,05ch,089h	; 7ce6  ..Z...\...Z...\.
	defb 0d8h,018h,058h,08ah,0d8h,018h,058h,08ch,0d8h,01ah,05ah,08ah,0d8h,01ch,05ch,08ch	; 7cf6  ..X...X...Z...\.
	defb 0d8h,01dh,05dh,08eh,0d8h,01ah,05ah,08ah,0d8h,018h,058h,08ch,0d8h,01ah,05ah,08eh	; 7d06  ..]...Z...X...Z.
	defb 0d8h,018h,058h,090h,0d8h,01dh,05dh,091h,0ffh,060h,0f0h,03fh,07fh,0bfh,0f0h,0feh	; 7d16  ..X...]..`.?....

; ----------------------------------------------------------------------
; DATOS musica_1: Musica 0x81: la entrada del nombre
;   0x7d26..0x7dfc  (214 bytes)
DATA_musica_1:
	defb 0fdh,0f6h,035h,0f2h,001h,03fh,0f6h,076h,0f2h,041h,0f9h,042h,07fh,0f6h,0b7h,0f2h	; 7d26  ..5..?.v.A.B....
	defb 082h,0f3h,08fh,08ch,0d8h,01fh,058h,0d8h,07fh,0bfh,0d8h,08ch,0d8h,01ch,058h,087h	; 7d36  ......X.......X.
	defb 0d8h,03fh,07fh,0d8h,01dh,0bfh,0d8h,03fh,058h,087h,0d8h,07fh,08ch,0d8h,01fh,058h	; 7d46  .?.....?X......X
	defb 0d8h,03fh,07fh,08bh,0d8h,018h,058h,0cch,07fh,0cch,058h,089h,0cch,07fh,0cch,058h	; 7d56  .?....X...X....X
	defb 0cch,07fh,0cch,058h,087h,0d8h,07fh,0d8h,01ah,07fh,087h,0d8h,01ch,0d8h,01dh,05ah	; 7d66  ...X...........Z
	defb 0bfh,0d8h,01fh,05ch,087h,0d8h,01dh,05dh,08eh,0d8h,05fh,0d8h,01ch,05fh,0bfh,0d8h	; 7d76  ...\...].._.._..
	defb 08eh,0d8h,01ch,05fh,0bfh,0d8h,01ah,087h,0d8h,05ah,0d8h,03fh,058h,0bfh,0d8h,01ah	; 7d86  ..._.....Z.?X...
	defb 057h,087h,0f0h,03fh,07fh,0bfh,0f0h,01ch,058h,08ch,0d8h,01dh,057h,0d8h,01fh,058h	; 7d96  W..?....X...W..X
	defb 0bfh,0d8h,021h,05ah,08ch,0d8h,01fh,05ch,087h,0f0h,01fh,058h,0bfh,0d8h,087h,0d8h	; 7da6  ..!Z...\...X....
	defb 03fh,05ch,0bfh,0d8h,024h,05dh,087h,0d8h,05ch,0bfh,0d8h,03fh,05ah,087h,0d8h,01fh	; 7db6  ?\..$]..\..?Z...
	defb 058h,08ch,0d8h,0bfh,0d8h,03fh,07fh,087h,0f0h,01dh,057h,087h,0f0h,01ch,055h,0bfh	; 7dc6  X....?....W...U.
	defb 0d8h,053h,087h,0d8h,01ah,055h,08ch,0d8h,0bfh,0d8h,018h,057h,087h,0f0h,03fh,058h	; 7dd6  .S...U.....W..?X
	defb 0bfh,0d8h,018h,053h,08ch,0d8h,050h,0bfh,0d8h,03fh,053h,087h,0d8h,018h,04ch,08ch	; 7de6  ...S..P..?S...L.
	defb 0f0h,03fh,07fh,0bfh,0f0h,0feh	; 7df6

; ----------------------------------------------------------------------
; DATOS musica_2: Musica 0x82: GAME OVER
;   0x7dfc..0x7e55  (89 bytes)
DATA_musica_2:
	defb 0f6h,035h,0f2h,000h,0f1h,0c8h,000h,01ch,0f6h,076h,0f2h,040h,0f9h,042h,05ch,0f6h	; 7dfc  .5.......v.@.B\.
	defb 0b7h,0f2h,082h,08ch,0d8h,018h,058h,090h,0d8h,01ch,05ch,0bfh,0d8h,01fh,05fh,08ch	; 7e0c  ......X...\..._.
	defb 0d8h,024h,064h,08eh,0d8h,0bfh,0d5h,08bh,0c3h,01fh,05fh,0d8h,01ch,05ch,0bfh,0d8h	; 7e1c  .$d......._..\..
	defb 017h,057h,08ch,0d8h,018h,058h,087h,0d8h,01ah,05ah,089h,0d8h,017h,057h,08bh,0d8h	; 7e2c  .W...X...Z...W..
	defb 018h,058h,08ch,0cch,03fh,07fh,0bfh,0cch,013h,053h,08ch,0cch,03fh,07fh,0bfh,0cch	; 7e3c  .X..?....S..?...
	defb 018h,058h,08ch,0cch,03fh,07fh,0bfh,0e4h,0feh	; 7e4c  .X..?....

; ----------------------------------------------------------------------
; DATOS musica_6: Musica 0x86: el final de la fase
;   0x7e55..0x7ec8  (115 bytes)
DATA_musica_6:
	defb 0f6h,035h,0f2h,000h,0f1h,096h,000h,03fh,0f6h,076h,0f2h,042h,07fh,0f6h,0b7h,0f2h	; 7e55  .5.....?.v.B....
	defb 082h,0f4h,0b4h,08bh,0d8h,097h,0d8h,08bh,0d8h,097h,0d8h,08eh,0d8h,09ah,0d8h,08eh	; 7e65  ................
	defb 0d8h,09ah,0d8h,0fdh,090h,0d8h,09ch,0d8h,090h,0d8h,09ch,0d8h,08dh,0d8h,099h,0d8h	; 7e75  ................
	defb 08dh,0d8h,01eh,099h,0d8h,023h,063h,08bh,0d8h,063h,097h,0d8h,063h,08bh,0d8h,021h	; 7e85  .....#c..c..c..!
	defb 063h,097h,0cch,063h,0cch,08eh,0cch,063h,0cch,063h,09ah,0d8h,063h,08eh,0d8h,063h	; 7e95  c..c...c.c..c..c
	defb 09ah,0d8h,063h,090h,0d8h,026h,063h,09ch,0d8h,063h,090h,0d8h,063h,09ch,0cch,063h	; 7ea5  ..c..&c..c..c..c
	defb 0cch,026h,08dh,0cch,063h,0cch,03fh,063h,099h,0d8h,025h,063h,08dh,0d8h,03fh,063h	; 7eb5  .&..c.?c..%c..?c
	defb 099h,0d8h,0feh	; 7ec5

; ----------------------------------------------------------------------
; DATOS efecto_2: Efecto 2: el tic del tiempo parado
;   0x7ec8..0x7edc  (20 bytes)
DATA_efecto_2:
	defb 0f6h,035h,0f2h,000h,0f1h,076h,000h,021h,0f6h,076h,0f2h,040h,0f9h,043h,061h,0cch	; 7ec8  .5...v.!.v.@.Ca.
	defb 03fh,07fh,0e4h,0feh	; 7ed8

; ----------------------------------------------------------------------
; DATOS fondo_patrones: Los patrones de los caracteres 0x80-0xDF, el terreno.
;   0x5362 copia 256 bytes de mas
;   0x7edc..0x81dc  (768 bytes)

; ----------------------------------------------------------------------
; ===== EL FONDO Y LAS FASES =====
; ----------------------------------------------------------------------
DATA_fondo_patrones:
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 7edc  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 7ee4  ........
	defb 000h,018h,024h,000h,000h,081h,042h,000h	; 7eec  ..$...B.
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7ef4  ........
	defb 055h,0aah,055h,0aah,055h,0aah,055h,0aah	; 7efc  U.U.U.U.
	defb 0aah,055h,0aah,055h,0aah,055h,0aah,055h	; 7f04  .U.U.U.U
	defb 0ffh,0ffh,0ffh,0f0h,0e0h,0e3h,0e7h,0e7h	; 7f0c  ........
	defb 0ffh,0ffh,0ffh,00fh,007h,0c7h,0e7h,0e7h	; 7f14  ........
	defb 0e7h,0e7h,0e3h,0e0h,0f0h,0ffh,0ffh,0ffh	; 7f1c  ........
	defb 0e7h,0e7h,0c7h,007h,00fh,0ffh,0ffh,0ffh	; 7f24  ........
	defb 0ffh,0ffh,0ffh,000h,000h,0ffh,0ffh,0ffh	; 7f2c  ........
	defb 0e7h,0e7h,0e7h,0e7h,0e7h,0e7h,0e7h,0e7h	; 7f34  ........
	defb 000h,000h,01fh,03fh,03fh,03fh,03eh,03ch	; 7f3c  ...???><
	defb 000h,000h,0f8h,0fch,0fch,0fch,07ch,03ch	; 7f44  ......|<
	defb 03ch,03eh,03fh,03fh,03fh,01fh,000h,000h	; 7f4c  <>???...
	defb 03ch,07ch,0fch,0fch,0fch,0f8h,000h,000h	; 7f54  <|......
	defb 0aah,000h,055h,000h,0a0h,000h,040h,000h	; 7f5c  ..U...@.
	defb 0aah,000h,055h,000h,002h,000h,005h,000h	; 7f64  ..U.....
	defb 0a0h,000h,040h,000h,0aah,000h,055h,000h	; 7f6c  ..@...U.
	defb 002h,000h,005h,000h,0aah,000h,055h,000h	; 7f74  ......U.
	defb 0aah,000h,055h,000h,000h,000h,000h,000h	; 7f7c  ..U.....
	defb 0a0h,000h,040h,000h,0a0h,000h,040h,000h	; 7f84  ..@...@.
	defb 000h,000h,000h,000h,0aah,000h,055h,000h	; 7f8c  ......U.
	defb 002h,000h,005h,000h,002h,000h,005h,000h	; 7f94  ........
	defb 0aah,000h,055h,000h,0aah,000h,055h,000h	; 7f9c  ..U...U.
	defb 000h,000h,0ffh,0ffh,0ffh,0ffh,000h,000h	; 7fa4  ........
	defb 03ch,03ch,03ch,03ch,03ch,03ch,03ch,03ch	; 7fac  <<<<<<<<
	defb 03ch,03ch,0ffh,0ffh,0ffh,0ffh,03ch,03ch	; 7fb4  <<....<<
	defb 0aah,055h,0aah,055h,0aah,055h,0aah,055h	; 7fbc  .U.U.U.U
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 7fc4  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; 7fcc  ........
	defb 03ch,03ch,03ch,0c3h,0c3h,03ch,03ch,03ch	; 7fd4  <<<..<<<
	defb 0ffh,0ffh,0ffh,0ffh,0fch,0f8h,0f0h,0f0h	; 7fdc  ........
	defb 0ffh,0ffh,0ffh,0ffh,03fh,01fh,00fh,00fh	; 7fe4  ....?...
	defb 0f0h,0f0h,0f8h,0fch,0ffh,0ffh,0ffh,0ffh	; 7fec  ........
	defb 00fh,00fh,01fh,03fh,0ffh,0ffh,0ffh,0ffh	; 7ff4  ...?....
	defb 0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h	; 7ffc  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8004  ........
	defb 000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh	; 800c  ........
	defb 00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh	; 8014  ........
	defb 0f0h,0e0h,0e0h,080h,000h,000h,000h,000h	; 801c  ........
	defb 00fh,007h,007h,001h,000h,000h,000h,000h	; 8024  ........
	defb 000h,000h,000h,000h,080h,0e0h,0e0h,0f0h	; 802c  ........
	defb 000h,000h,000h,000h,001h,007h,007h,00fh	; 8034  ........
	defb 000h,000h,000h,00fh,01fh,01ch,018h,018h	; 803c  ........
	defb 000h,000h,000h,0f0h,0f8h,038h,018h,018h	; 8044  .....8..
	defb 018h,018h,01ch,01fh,00fh,000h,000h,000h	; 804c  ........
	defb 018h,018h,038h,0f8h,0f0h,000h,000h,000h	; 8054  ..8.....
	defb 0ffh,0ffh,0ffh,0ffh,0fch,0f8h,0f0h,0f0h	; 805c  ........
	defb 0ffh,0ffh,0ffh,0ffh,03fh,01fh,00fh,00fh	; 8064  ....?...
	defb 0f0h,0f0h,0f8h,0fch,0ffh,0ffh,0ffh,0ffh	; 806c  ........
	defb 00fh,00fh,01fh,03fh,0ffh,0ffh,0ffh,0ffh	; 8074  ...?....
	defb 0ffh,0ffh,0ffh,0ffh,000h,000h,000h,000h	; 807c  ........
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 8084  ........
	defb 000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh	; 808c  ........
	defb 00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh	; 8094  ........
	defb 0f0h,0f0h,0e0h,0c0h,000h,000h,000h,000h	; 809c  ........
	defb 00fh,00fh,007h,003h,000h,000h,000h,000h	; 80a4  ........
	defb 000h,000h,000h,000h,0c0h,0e0h,0f0h,0f0h	; 80ac  ........
	defb 000h,000h,000h,000h,003h,007h,00fh,00fh	; 80b4  ........
	defb 000h,000h,000h,0ffh,0ffh,000h,000h,000h	; 80bc  ........
	defb 018h,018h,018h,018h,018h,018h,018h,018h	; 80c4  ........
	defb 018h,018h,018h,0f8h,0f8h,018h,018h,018h	; 80cc  ........
	defb 018h,018h,000h,000h,000h,000h,018h,018h	; 80d4  ........
	defb 055h,0aah,055h,0aah,057h,0afh,05fh,0afh	; 80dc  U.U.W._.
	defb 055h,0aah,055h,0aah,0d5h,0eah,0f5h,0fah	; 80e4  U.U.....
	defb 05fh,0afh,057h,0abh,055h,0aah,055h,0aah	; 80ec  _.W.U.U.
	defb 0f5h,0fah,0f5h,0eah,055h,0aah,055h,0aah	; 80f4  ....U.U.
	defb 055h,0aah,055h,0aah,0ffh,0ffh,0ffh,0ffh	; 80fc  U.U.....
	defb 05fh,0afh,05fh,0afh,05fh,0afh,05fh,0afh	; 8104  _._._._.
	defb 0ffh,0ffh,0ffh,0ffh,055h,0aah,055h,0aah	; 810c  ....U.U.
	defb 0f5h,0fah,0f5h,0fah,0f5h,0fah,0f5h,0fah	; 8114  ........
	defb 05fh,0bfh,07fh,0ffh,0ffh,0ffh,0ffh,0ffh	; 811c  _.......
	defb 0f5h,0fah,0fdh,0feh,0ffh,0ffh,0ffh,0ffh	; 8124  ........
	defb 0ffh,0ffh,0ffh,0ffh,07fh,0bfh,05fh,0afh	; 812c  ......_.
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0feh,0fdh,0fah	; 8134  ........
	defb 000h,018h,018h,000h,066h,062h,000h,018h	; 813c  ....fb..
	defb 006h,006h,040h,060h,000h,006h,046h,0c0h	; 8144  ..@`..F.
	defb 010h,000h,003h,033h,030h,000h,0c6h,0c6h	; 814c  ...30...
	defb 080h,018h,018h,003h,003h,060h,066h,004h	; 8154  .....`f.
	defb 0ffh,099h,0bdh,0ffh,0ffh,0bdh,099h,0ffh	; 815c  ........
	defb 0ffh,0c0h,09fh,0bfh,0bfh,0bfh,0beh,0bdh	; 8164  ........
	defb 0ffh,003h,0f9h,0fdh,0fdh,0fdh,07dh,0bdh	; 816c  ......}.
	defb 0bdh,0beh,0bfh,0bfh,0bfh,09fh,0c0h,0ffh	; 8174  ........
	defb 0bdh,07dh,0fdh,0fdh,0fdh,0f9h,003h,0ffh	; 817c  .}......
	defb 0b9h,0bdh,0b9h,0bdh,0b9h,0bdh,0b9h,0bdh	; 8184  ........
	defb 0ffh,000h,0ffh,0ffh,0ffh,055h,000h,0ffh	; 818c  .....U..
	defb 0ffh,000h,0ffh,0ffh,0ffh,055h,07eh,03ch	; 8194  .....U~<
	defb 03ch,07eh,0ffh,0ffh,0ffh,055h,000h,0ffh	; 819c  <~...U..
	defb 039h,07dh,0f9h,0fdh,0f9h,0fdh,079h,03dh	; 81a4  9}....y=
	defb 0b8h,0beh,0bbh,0bfh,0bbh,0bfh,0bah,0bch	; 81ac  ........
	defb 0aah,000h,055h,000h,0aah,000h,055h,000h	; 81b4  ..U...U.
	defb 000h,000h,0ffh,0ffh,0ffh,0ffh,03ch,03ch	; 81bc  ......<<
	defb 03ch,03ch,0ffh,0ffh,0ffh,0ffh,000h,000h	; 81c4  <<......
	defb 03ch,03ch,03fh,03fh,03fh,03fh,03ch,03ch	; 81cc  <<????<<
	defb 03ch,03ch,0fch,0fch,0fch,0fch,03ch,03ch	; 81d4  <<....<<

; ----------------------------------------------------------------------
; DATOS fondo_colores: Sus colores, comprimidos (0x5334)
;   0x81dc..0x824c  (112 bytes)
DATA_fondo_colores:
	defb 001h,0f3h,008h,001h,0fbh,008h,001h,0f5h,008h,001h,063h,008h,001h,061h,008h,001h	; 81dc  ..........c..a..
	defb 0c3h,008h,001h,06bh,030h,001h,0e3h,020h,001h,0f5h,048h,001h,0e3h,018h,001h,0f7h	; 81ec  ...k0.. ..H.....
	defb 008h,001h,0f5h,008h,001h,0e0h,008h,0e3h,0e3h,0e3h,05eh,05eh,0e3h,0e3h,0e3h,001h	; 81fc  ..........^^....
	defb 0b3h,060h,001h,053h,020h,001h,06bh,060h,001h,053h,018h,053h,053h,05eh,05eh,05eh	; 820c  .`.S .k`.S.SS^^^
	defb 05eh,053h,053h,001h,061h,060h,083h,083h,083h,063h,063h,063h,043h,043h,053h,053h	; 821c  ^SS.a`...cccCCSS
	defb 0e3h,0e3h,0c3h,0c3h,0c3h,0d3h,043h,0c3h,0c3h,0c3h,0c3h,073h,073h,073h,0d3h,0e3h	; 822c  ......C....sss..
	defb 0e3h,063h,063h,083h,083h,083h,001h,0e0h,058h,001h,0fah,008h,001h,0e3h,020h,000h	; 823c  .cc.....X..... .

; ----------------------------------------------------------------------
; DATOS mapa_fase_1: La fase 1, fila a fila desde abajo (0x450D)
;   0x824c..0x9284  (4152 bytes)
DATA_mapa_fase_1:
	defb 001h,084h,00ah,0c5h,0b5h,0a5h,001h,080h,004h,0a9h,0a1h,0b9h,0b1h,0c7h,006h,009h	; 824c  ................
	defb 0c2h,0cah,006h,011h,0a7h,0b9h,0b1h,0c9h,0c1h,0c3h,006h,004h,0c2h,0c3h,084h,0c2h	; 825c  ................
	defb 0c6h,0cah,0b2h,0bah,006h,012h,0b7h,0c9h,0c1h,084h,0cbh,0c3h,084h,084h,0c5h,0cbh	; 826c  ................
	defb 0c6h,0cah,0b2h,0b6h,0bah,0a2h,0aah,006h,013h,0c7h,084h,002h,083h,0cbh,0c6h,0c6h	; 827c  ................
	defb 0cah,0b2h,0b6h,0b6h,0bah,081h,0aah,080h,080h,006h,013h,0cbh,0c3h,002h,001h,0b6h	; 828c  ................
	defb 005h,0bah,081h,081h,081h,0a2h,080h,006h,012h,0bbh,0b3h,0cbh,0c3h,004h,001h,014h	; 829c  ................
	defb 001h,0a6h,006h,0aah,080h,080h,080h,006h,011h,0abh,0a3h,0b7h,083h,0c7h,001h,080h	; 82ac  ................
	defb 007h,006h,011h,080h,0a7h,0b7h,0c9h,0c1h,006h,014h,0c7h,084h,006h,014h,0cbh,0c3h	; 82bc  ................
	defb 004h,001h,08ch,006h,009h,092h,096h,096h,096h,093h,006h,013h,0bbh,0b3h,0c7h,096h	; 82cc  ................
	defb 096h,093h,006h,008h,092h,082h,082h,094h,094h,082h,096h,093h,080h,080h,0abh,0a3h	; 82dc  ................
	defb 0b7h,0cbh,082h,082h,094h,098h,006h,008h,098h,082h,097h,080h,080h,095h,082h,082h	; 82ec  ................
	defb 093h,080h,080h,0a7h,0bbh,0b6h,082h,097h,080h,080h,006h,008h,080h,095h,097h,080h	; 82fc  ................
	defb 092h,082h,082h,082h,097h,080h,080h,0abh,0a6h,0a3h,082h,082h,093h,006h,008h,092h	; 830c  ................
	defb 082h,082h,096h,082h,001h,094h,004h,098h,001h,080h,004h,082h,082h,082h,096h,096h	; 831c  ................
	defb 093h,080h,092h,001h,082h,004h,091h,001h,080h,005h,002h,004h,001h,03ch,006h,003h	; 832c  .............<..
	defb 082h,082h,082h,096h,094h,094h,082h,082h,097h,080h,080h,080h,092h,096h,093h,002h	; 833c  ................
	defb 09dh,006h,006h,097h,080h,080h,095h,006h,00eh,092h,082h,082h,082h,093h,002h,004h	; 834c  ................
	defb 001h,064h,09dh,09dh,09dh,006h,008h,092h,082h,082h,082h,096h,096h,082h,006h,012h	; 835c  .d..............
	defb 082h,093h,002h,006h,003h,09dh,082h,082h,082h,096h,082h,006h,00ch,082h,082h,006h	; 836c  ................
	defb 013h,082h,093h,002h,006h,004h,09dh,001h,082h,005h,09dh,006h,010h,09dh,09dh,082h	; 837c  ................
	defb 082h,082h,096h,006h,005h,09dh,006h,009h,001h,09dh,00ah,082h,082h,082h,006h,006h	; 838c  ................
	defb 09dh,09dh,09dh,006h,013h,09dh,002h,006h,014h,09dh,09dh,003h,001h,09dh,005h,001h	; 839c  ................
	defb 082h,009h,001h,09dh,008h,006h,004h,082h,006h,008h,001h,094h,004h,002h,006h,007h	; 83ac  ................
	defb 091h,001h,080h,004h,095h,082h,082h,002h,006h,006h,097h,080h,0a7h,081h,0a8h,080h	; 83bc  ................
	defb 090h,002h,004h,002h,03ch,006h,008h,080h,081h,0a5h,080h,080h,095h,082h,082h,002h	; 83cc  ....<...........
	defb 006h,008h,0a7h,006h,010h,082h,002h,006h,00ch,098h,002h,006h,008h,0abh,0a6h,0aah	; 83dc  ................
	defb 080h,080h,090h,094h,082h,082h,082h,002h,006h,008h,001h,080h,007h,095h,002h,004h	; 83ec  ................
	defb 002h,078h,006h,008h,092h,093h,080h,080h,092h,096h,096h,082h,002h,006h,006h,082h	; 83fc  .x..............
	defb 096h,082h,082h,096h,098h,098h,001h,082h,004h,09dh,002h,006h,004h,09dh,082h,082h	; 840c  ................
	defb 082h,094h,094h,091h,080h,080h,095h,082h,082h,09dh,002h,004h,003h,06eh,006h,005h	; 841c  .............n..
	defb 09dh,082h,097h,080h,098h,080h,002h,006h,005h,082h,082h,091h,080h,0a9h,0a4h,0a8h	; 842c  ................
	defb 080h,090h,082h,082h,082h,002h,004h,003h,082h,006h,006h,097h,080h,080h,0a7h,081h	; 843c  ................
	defb 0a0h,080h,080h,095h,002h,006h,006h,082h,093h,006h,00bh,081h,080h,080h,090h,082h	; 844c  ................
	defb 082h,082h,002h,006h,007h,082h,098h,0a7h,010h,030h,0a8h,080h,080h,095h,002h,006h	; 845c  .........0......
	defb 007h,097h,080h,0a7h,030h,030h,081h,0a0h,002h,006h,009h,0abh,001h,081h,004h,0a5h	; 846c  ....00..........
	defb 002h,006h,005h,09dh,082h,082h,093h,080h,0abh,0a3h,006h,00fh,090h,082h,082h,082h	; 847c  ................
	defb 002h,004h,003h,064h,006h,008h,082h,093h,080h,0abh,0a6h,0a6h,0aah,080h,090h,082h	; 848c  ...d............
	defb 082h,082h,002h,004h,003h,078h,006h,006h,09dh,082h,082h,082h,096h,093h,001h,080h	; 849c  .....x..........
	defb 005h,095h,082h,09dh,002h,006h,007h,09dh,001h,082h,004h,001h,096h,005h,082h,082h	; 84ac  ................
	defb 082h,002h,006h,008h,09dh,09dh,001h,082h,007h,002h,003h,001h,082h,005h,001h,09dh	; 84bc  ................
	defb 011h,094h,006h,005h,082h,082h,002h,080h,090h,094h,094h,006h,007h,082h,082h,082h	; 84cc  ................
	defb 002h,004h,006h,014h,001h,080h,004h,090h,094h,006h,00ah,082h,002h,001h,0a4h,004h	; 84dc  ................
	defb 0a8h,080h,090h,094h,006h,00bh,082h,082h,002h,004h,006h,050h,001h,081h,004h,0a0h	; 84ec  ...........P....
	defb 0a8h,080h,080h,090h,006h,00dh,082h,082h,082h,002h,006h,004h,081h,0a0h,0a8h,080h	; 84fc  ................
	defb 080h,090h,094h,094h,006h,010h,082h,082h,002h,004h,006h,08ch,0b0h,0b8h,006h,005h	; 850c  ................
	defb 081h,0a0h,0a8h,001h,080h,004h,095h,006h,012h,082h,002h,083h,083h,0b0h,0b8h,081h	; 851c  ................
	defb 081h,081h,0a0h,0a8h,006h,00ch,090h,094h,094h,094h,006h,013h,082h,002h,083h,083h	; 852c  ................
	defb 083h,0b0h,0b8h,081h,081h,081h,0a0h,006h,00ch,001h,080h,004h,090h,094h,082h,082h	; 853c  ................
	defb 082h,002h,006h,003h,083h,0b0h,0b8h,081h,081h,081h,0a0h,0a8h,006h,010h,080h,080h	; 854c  ................
	defb 095h,082h,082h,082h,0c0h,006h,004h,083h,0b5h,006h,009h,081h,0a5h,080h,010h,030h	; 855c  ...............0
	defb 006h,012h,090h,094h,002h,084h,0c0h,006h,00ch,030h,030h,006h,012h,080h,080h,090h	; 856c  .........00.....
	defb 002h,084h,084h,006h,00ch,080h,080h,006h,014h,080h,095h,004h,001h,046h,006h,005h	; 857c  .............F..
	defb 0b0h,006h,00dh,0a1h,081h,081h,0a8h,002h,006h,005h,083h,006h,009h,0a2h,0aah,080h	; 858c  ................
	defb 0a9h,001h,081h,004h,0a8h,006h,015h,090h,006h,005h,0b2h,081h,0a2h,0aah,080h,080h	; 859c  ................
	defb 0a9h,081h,006h,011h,0a0h,006h,015h,080h,006h,005h,0bah,081h,0a5h,080h,080h,0a9h	; 85ac  ................
	defb 081h,006h,011h,081h,0a5h,002h,084h,084h,0c8h,083h,083h,081h,081h,0a0h,0a1h,081h	; 85bc  ................
	defb 081h,0b9h,0b4h,0b4h,0b4h,0b8h,006h,013h,010h,030h,002h,084h,084h,084h,0c8h,006h	; 85cc  .........0......
	defb 007h,001h,081h,004h,0b1h,083h,083h,083h,0b5h,006h,013h,030h,030h,002h,006h,003h	; 85dc  ...........00...
	defb 0c0h,083h,0b8h,006h,00ah,0b9h,083h,006h,00fh,0bah,006h,013h,080h,080h,002h,004h	; 85ec  ................
	defb 006h,014h,006h,003h,084h,0c8h,001h,083h,006h,006h,00fh,081h,081h,0a2h,0aah,002h	; 85fc  ................
	defb 006h,004h,0c0h,0c8h,006h,00eh,0b2h,081h,0aah,001h,080h,004h,092h,006h,004h,084h	; 860c  ................
	defb 0c5h,006h,00dh,0b2h,0bah,081h,080h,006h,014h,092h,082h,003h,001h,084h,005h,0c5h	; 861c  ................
	defb 001h,083h,007h,0b5h,081h,0a5h,001h,080h,004h,095h,082h,006h,004h,0c2h,0cah,006h	; 862c  ................
	defb 00ch,0b2h,0bah,002h,006h,004h,0c5h,083h,006h,00bh,0b2h,0bah,081h,0a2h,0aah,002h	; 863c  ................
	defb 004h,008h,014h,006h,003h,0c2h,0cah,006h,00ah,0b2h,0bah,081h,081h,0a5h,080h,006h	; 864c  ................
	defb 013h,092h,082h,002h,006h,003h,0c5h,083h,006h,009h,0b2h,0bah,081h,006h,013h,095h	; 865c  ................
	defb 002h,004h,008h,08ch,084h,084h,0c2h,0cah,006h,009h,0b5h,081h,081h,081h,0a2h,0aah	; 866c  ................
	defb 002h,084h,084h,0c5h,083h,006h,008h,0b2h,0bah,006h,00dh,0a5h,080h,006h,012h,092h	; 867c  ................
	defb 082h,002h,004h,008h,028h,006h,008h,0b5h,081h,081h,081h,0a2h,0aah,006h,012h,095h	; 868c  ....(...........
	defb 002h,006h,007h,0b2h,0bah,006h,00ch,0a5h,080h,002h,004h,008h,078h,006h,007h,0b5h	; 869c  ............x...
	defb 081h,006h,015h,094h,006h,007h,0b0h,0b8h,006h,00ch,0a0h,0a8h,006h,014h,091h,083h	; 86ac  ................
	defb 004h,008h,064h,084h,084h,0c0h,0c8h,006h,007h,083h,0b0h,0b8h,081h,081h,081h,0a5h	; 86bc  ..d.............
	defb 006h,011h,092h,082h,097h,083h,002h,084h,084h,084h,0c5h,006h,008h,083h,0b5h,006h	; 86cc  ................
	defb 00dh,0a0h,0a8h,080h,080h,095h,002h,006h,009h,0b0h,0b8h,081h,081h,081h,0a5h,080h	; 86dc  ................
	defb 080h,090h,002h,006h,003h,0c0h,0c8h,006h,009h,083h,0b0h,0b8h,081h,081h,0a0h,0a8h	; 86ec  ................
	defb 080h,080h,095h,082h,093h,002h,004h,001h,032h,006h,003h,084h,0c0h,0c8h,006h,00ah	; 86fc  ........2.......
	defb 083h,0b0h,0b8h,081h,081h,0a0h,0a4h,0a8h,090h,082h,082h,096h,006h,004h,084h,0c0h	; 870c  ................
	defb 0c8h,006h,00bh,083h,0b0h,0b8h,081h,081h,081h,0a0h,0a8h,090h,082h,082h,006h,005h	; 871c  ................
	defb 084h,0c0h,0c8h,006h,00ch,083h,0b0h,0b4h,0b4h,0b8h,081h,0a5h,080h,090h,002h,004h	; 872c  ................
	defb 001h,06eh,006h,006h,084h,0c0h,0c8h,006h,00dh,083h,083h,083h,0b0h,0b8h,0a0h,0a8h	; 873c  .n..............
	defb 080h,095h,006h,007h,084h,0c0h,0c8h,006h,010h,083h,0b5h,081h,0a5h,080h,090h,006h	; 874c  ................
	defb 008h,084h,0c0h,0c4h,0c8h,006h,015h,080h,006h,009h,084h,084h,0c0h,0c4h,0c4h,0c8h	; 875c  ................
	defb 083h,083h,0b0h,0b8h,002h,006h,00bh,084h,084h,084h,0c0h,0c8h,083h,083h,0b5h,002h	; 876c  ................
	defb 006h,00eh,084h,0c5h,002h,001h,084h,00fh,0c5h,083h,083h,0b5h,0a0h,0a8h,080h,004h	; 877c  ................
	defb 001h,014h,006h,00fh,0c0h,0c8h,083h,0b0h,0b8h,0a0h,0a8h,006h,00fh,084h,0c0h,0c8h	; 878c  ................
	defb 083h,0b0h,0b8h,0a0h,084h,084h,010h,030h,084h,084h,010h,030h,006h,010h,084h,0c0h	; 879c  .......0...0....
	defb 0c8h,083h,0b5h,081h,084h,084h,030h,030h,084h,084h,030h,030h,006h,011h,084h,0c5h	; 87ac  ......00..00....
	defb 083h,0b0h,0b8h,004h,001h,08ch,001h,084h,008h,006h,012h,0c0h,0c8h,083h,0b0h,006h	; 87bc  ................
	defb 012h,084h,0c5h,083h,083h,084h,084h,010h,030h,084h,084h,010h,030h,002h,084h,084h	; 87cc  ........0...0...
	defb 030h,030h,084h,084h,030h,030h,002h,001h,084h,008h,006h,013h,0c0h,0c8h,002h,006h	; 87dc  00..00..........
	defb 013h,084h,0c5h,002h,004h,00ah,014h,002h,006h,014h,0c0h,0c8h,006h,014h,084h,0c5h	; 87ec  ................
	defb 004h,00ah,028h,0c6h,0c6h,0c6h,0c3h,006h,015h,0c0h,0b6h,0b6h,0b3h,0cbh,0c6h,0c6h	; 87fc  ..(.............
	defb 0c3h,006h,015h,084h,004h,00ch,03ch,081h,081h,0bbh,0b6h,0b6h,0b3h,0cbh,0c3h,002h	; 880c  ......<.........
	defb 001h,081h,005h,0bbh,0b3h,0cbh,0c3h,002h,006h,005h,081h,0bbh,0b3h,0cbh,0c3h,002h	; 881c  ................
	defb 004h,00ah,050h,0a6h,0a3h,006h,006h,081h,0bbh,0b3h,0c7h,002h,004h,00ah,078h,080h	; 882c  ..P...........x.
	defb 0abh,0a6h,0a3h,006h,007h,081h,0b7h,0cbh,0c3h,002h,004h,00ah,03ch,080h,080h,080h	; 883c  ............<...
	defb 0abh,0a3h,006h,008h,0bbh,0b3h,0c7h,002h,085h,085h,085h,080h,0abh,0a3h,081h,081h	; 884c  ................
	defb 081h,0b7h,002h,096h,093h,085h,080h,080h,0a7h,002h,094h,091h,085h,080h,080h,0a7h	; 885c  ................
	defb 081h,081h,081h,0b7h,0c7h,001h,084h,00bh,085h,085h,002h,001h,080h,004h,0a9h,0a1h	; 886c  ................
	defb 006h,012h,011h,031h,002h,006h,003h,0a9h,0a1h,081h,081h,081h,0b9h,0b1h,006h,012h	; 887c  ...1............
	defb 031h,031h,002h,080h,0a9h,0a4h,0a1h,081h,006h,008h,0b7h,0c9h,0c1h,006h,012h,084h	; 888c  11..............
	defb 084h,002h,0a4h,0a1h,081h,081h,006h,007h,0b9h,0b1h,0c7h,084h,006h,00fh,010h,030h	; 889c  ...............0
	defb 002h,081h,081h,006h,005h,0b9h,0b4h,0b1h,0c9h,0c1h,006h,00fh,030h,030h,002h,006h	; 88ac  ............00..
	defb 004h,0b9h,0b1h,0c9h,0c4h,0c1h,084h,006h,00fh,084h,084h,002h,001h,0b4h,004h,0b1h	; 88bc  ................
	defb 0c9h,0c1h,084h,084h,006h,00ch,011h,031h,006h,012h,011h,031h,002h,001h,0c4h,005h	; 88cc  .......1...1....
	defb 0c1h,084h,006h,00ch,031h,031h,006h,012h,031h,031h,002h,08ah,089h,001h,084h,004h	; 88dc  ....11..11......
	defb 006h,00ch,084h,084h,006h,012h,084h,084h,002h,084h,086h,089h,006h,00fh,010h,030h	; 88ec  ...............0
	defb 002h,084h,084h,086h,089h,006h,00fh,030h,030h,002h,084h,084h,084h,08bh,006h,00fh	; 88fc  .......00.......
	defb 084h,084h,002h,006h,012h,011h,031h,002h,006h,012h,031h,031h,002h,006h,003h,086h	; 890c  ......1...11....
	defb 089h,006h,012h,084h,084h,002h,006h,003h,084h,08bh,002h,002h,002h,006h,004h,086h	; 891c  ................
	defb 089h,002h,006h,004h,084h,08bh,002h,004h,001h,014h,006h,005h,086h,089h,002h,006h	; 892c  ................
	defb 005h,084h,086h,08ah,089h,002h,001h,084h,008h,08bh,001h,084h,00dh,002h,006h,007h	; 893c  ................
	defb 088h,087h,002h,006h,005h,088h,08ah,087h,084h,002h,006h,005h,08bh,084h,084h,002h	; 894c  ................
	defb 004h,008h,050h,006h,003h,088h,08ah,087h,002h,084h,084h,088h,087h,084h,084h,002h	; 895c  ..P.............
	defb 084h,088h,087h,084h,002h,004h,00ch,028h,088h,087h,084h,002h,087h,084h,002h,004h	; 896c  .......(........
	defb 008h,064h,084h,002h,002h,004h,00ch,078h,002h,002h,002h,006h,005h,010h,030h,006h	; 897c  .d.....x......0.
	defb 00bh,010h,030h,006h,011h,010h,030h,002h,006h,005h,030h,030h,006h,00bh,030h,030h	; 898c  ..0...0...00..00
	defb 006h,011h,030h,030h,002h,006h,005h,084h,084h,006h,00bh,084h,084h,006h,011h,084h	; 899c  ..00............
	defb 084h,002h,002h,002h,002h,006h,005h,010h,030h,006h,00bh,010h,030h,006h,011h,010h	; 89ac  ........0...0...
	defb 030h,002h,006h,005h,030h,030h,006h,00bh,030h,030h,006h,011h,030h,030h,002h,006h	; 89bc  0...00..00..00..
	defb 005h,084h,084h,006h,00bh,084h,084h,006h,011h,084h,084h,002h,003h,001h,084h,014h	; 89cc  ................
	defb 0c2h,0c6h,006h,014h,0c5h,083h,004h,003h,03ch,002h,006h,013h,0c2h,0cah,002h,006h	; 89dc  ........<.......
	defb 013h,0c5h,083h,002h,004h,003h,050h,002h,006h,012h,0c2h,0cah,002h,006h,012h,0c5h	; 89ec  ......P.........
	defb 083h,002h,004h,003h,08ch,006h,011h,0c2h,0cah,002h,006h,010h,0c2h,0cah,083h,083h	; 89fc  ................
	defb 0b2h,0b6h,006h,00fh,0c2h,0cah,083h,083h,083h,0b5h,081h,006h,00eh,0c2h,0cah,083h	; 8a0c  ................
	defb 083h,083h,0b2h,0bah,002h,006h,00dh,0c2h,0cah,083h,006h,013h,0b5h,081h,002h,006h	; 8a1c  ................
	defb 00ch,0c2h,0cah,083h,006h,012h,0b2h,0bah,002h,006h,00bh,0c2h,0cah,083h,006h,011h	; 8a2c  ................
	defb 0b2h,0bah,081h,002h,004h,008h,028h,006h,009h,0c2h,0c6h,0cah,083h,006h,010h,0b2h	; 8a3c  ......(.........
	defb 0bah,081h,081h,0a2h,0a6h,0c6h,0c3h,084h,0c2h,001h,0c6h,005h,0cah,083h,083h,006h	; 8a4c  ................
	defb 00fh,0b2h,0bah,081h,081h,0a2h,0aah,080h,083h,0cbh,0c6h,0cah,001h,083h,006h,006h	; 8a5c  ................
	defb 00dh,0b2h,0b6h,0bah,081h,081h,0a2h,0aah,080h,002h,004h,008h,03ch,001h,083h,004h	; 8a6c  ............<...
	defb 006h,008h,0b2h,001h,0b6h,004h,0bah,081h,081h,081h,0a2h,0aah,080h,002h,0b6h,0b6h	; 8a7c  ................
	defb 0b3h,083h,0b2h,0b6h,0b6h,0b6h,0bah,001h,081h,006h,0a2h,0a6h,0aah,080h,080h,08eh	; 8a8c  ................
	defb 099h,081h,081h,0bbh,0b6h,0bah,001h,081h,006h,0a2h,0a6h,0a6h,0a6h,0aah,001h,080h	; 8a9c  ................
	defb 004h,09ah,080h,004h,008h,050h,001h,081h,005h,006h,00ah,0a2h,0aah,001h,080h,006h	; 8aac  .....P..........
	defb 08eh,099h,08dh,002h,006h,004h,0a2h,001h,0a6h,005h,0aah,080h,006h,011h,08eh,08dh	; 8abc  ................
	defb 080h,080h,002h,001h,0a6h,004h,0aah,001h,080h,006h,006h,011h,09ah,080h,002h,001h	; 8acc  ................
	defb 080h,011h,09ah,080h,010h,030h,080h,006h,010h,08eh,08dh,080h,030h,030h,002h,006h	; 8adc  .....0......00..
	defb 00bh,08eh,001h,099h,004h,08dh,001h,080h,004h,002h,006h,00ah,08eh,08dh,001h,080h	; 8aec  ................
	defb 007h,010h,030h,002h,006h,00ah,09ah,080h,006h,013h,030h,030h,002h,006h,006h,08eh	; 8afc  ..0.......00....
	defb 099h,099h,099h,08dh,006h,013h,080h,080h,002h,006h,004h,08eh,099h,08dh,001h,080h	; 8b0c  ................
	defb 004h,002h,006h,003h,08eh,08dh,080h,080h,006h,015h,092h,099h,099h,099h,08dh,080h	; 8b1c  ................
	defb 006h,014h,092h,082h,080h,080h,010h,030h,006h,013h,092h,082h,002h,080h,080h,030h	; 8b2c  .......0.......0
	defb 030h,006h,011h,092h,096h,082h,002h,001h,080h,004h,006h,010h,092h,082h,082h,002h	; 8b3c  0...............
	defb 006h,005h,092h,001h,096h,00ah,082h,006h,015h,09dh,080h,080h,092h,096h,096h,001h	; 8b4c  ................
	defb 082h,00bh,006h,013h,09dh,09dh,002h,004h,001h,08ch,096h,096h,082h,082h,082h,006h	; 8b5c  ................
	defb 012h,09dh,002h,082h,082h,006h,006h,001h,09dh,00ch,002h,006h,005h,09dh,09dh,09dh	; 8b6c  ................
	defb 001h,082h,007h,002h,004h,001h,078h,001h,09dh,007h,082h,082h,001h,094h,005h,082h	; 8b7c  ......x.........
	defb 082h,002h,006h,005h,082h,082h,094h,091h,001h,080h,005h,095h,002h,006h,006h,097h	; 8b8c  ................
	defb 080h,080h,080h,081h,081h,081h,002h,004h,001h,050h,006h,008h,081h,081h,081h,080h	; 8b9c  .........P......
	defb 080h,002h,006h,008h,001h,080h,004h,092h,096h,082h,002h,006h,006h,082h,001h,096h	; 8bac  ................
	defb 005h,082h,082h,082h,09dh,002h,006h,007h,001h,082h,006h,09dh,09dh,002h,003h,001h	; 8bbc  ................
	defb 09dh,016h,006h,006h,001h,082h,004h,002h,006h,005h,082h,082h,094h,001h,082h,005h	; 8bcc  ................
	defb 002h,006h,006h,097h,085h,095h,082h,094h,001h,082h,006h,002h,006h,003h,001h,082h	; 8bdc  ................
	defb 004h,096h,082h,097h,085h,095h,006h,011h,082h,082h,082h,002h,004h,006h,014h,09dh	; 8bec  ................
	defb 09dh,082h,006h,007h,082h,006h,00eh,094h,094h,006h,014h,082h,082h,09dh,082h,082h	; 8bfc  ................
	defb 082h,001h,094h,004h,082h,082h,096h,082h,082h,091h,085h,085h,095h,002h,082h,082h	; 8c0c  ................
	defb 082h,091h,001h,080h,004h,090h,082h,082h,082h,097h,085h,085h,092h,082h,082h,094h	; 8c1c  ................
	defb 094h,002h,082h,082h,097h,080h,0a9h,0a4h,0a4h,0a8h,080h,095h,082h,082h,082h,096h	; 8c2c  ................
	defb 096h,094h,082h,097h,085h,085h,095h,002h,006h,004h,0a7h,010h,030h,0a5h,080h,095h	; 8c3c  ............0...
	defb 094h,082h,082h,082h,097h,085h,095h,097h,085h,092h,082h,002h,006h,005h,030h,030h	; 8c4c  ..............00
	defb 0a5h,080h,098h,085h,095h,082h,082h,082h,096h,082h,082h,096h,082h,002h,006h,004h	; 8c5c  ................
	defb 0abh,0a6h,0a6h,0aah,080h,095h,096h,082h,082h,094h,001h,082h,007h,09dh,004h,006h	; 8c6c  ................
	defb 050h,082h,094h,082h,093h,001h,080h,004h,092h,082h,082h,082h,097h,085h,095h,006h	; 8c7c  P...............
	defb 014h,09dh,002h,097h,085h,095h,082h,001h,096h,004h,082h,006h,00ch,082h,096h,001h	; 8c8c  ................
	defb 094h,004h,082h,082h,082h,002h,006h,004h,001h,082h,004h,006h,00dh,091h,001h,080h	; 8c9c  ................
	defb 004h,090h,082h,082h,082h,082h,096h,082h,006h,007h,094h,094h,094h,082h,082h,097h	; 8cac  ................
	defb 080h,0a9h,0a4h,0a4h,0a8h,080h,095h,002h,082h,082h,082h,094h,094h,082h,097h,085h	; 8cbc  ................
	defb 085h,085h,095h,006h,00eh,0a7h,010h,030h,0a5h,002h,082h,082h,091h,085h,085h,095h	; 8ccc  .......0........
	defb 097h,085h,098h,098h,094h,006h,00fh,030h,030h,002h,082h,097h,085h,085h,092h,082h	; 8cdc  .......00.......
	defb 082h,096h,097h,085h,085h,095h,097h,080h,0abh,0a6h,0a6h,0aah,002h,082h,082h,096h	; 8cec  ................
	defb 096h,001h,082h,004h,097h,085h,092h,082h,082h,093h,001h,080h,004h,092h,082h,082h	; 8cfc  ................
	defb 09dh,004h,006h,08ch,001h,082h,005h,09dh,09dh,082h,082h,096h,001h,082h,004h,001h	; 8d0c  ................
	defb 096h,004h,082h,082h,09dh,002h,001h,09dh,008h,082h,082h,082h,09dh,09dh,001h,082h	; 8d1c  ................
	defb 006h,09dh,002h,006h,008h,001h,09dh,00bh,002h,002h,003h,001h,09dh,016h,002h,002h	; 8d2c  ................
	defb 002h,002h,004h,00ch,014h,002h,002h,002h,002h,004h,00ch,050h,002h,002h,002h,002h	; 8d3c  ...........P....
	defb 004h,00ch,03ch,002h,002h,002h,002h,004h,00ch,014h,002h,002h,002h,002h,004h,001h	; 8d4c  ..<.............
	defb 078h,002h,002h,002h,003h,001h,09dh,016h,006h,00ch,082h,082h,082h,002h,006h,00bh	; 8d5c  x...............
	defb 082h,082h,094h,082h,082h,002h,006h,007h,082h,082h,082h,09dh,082h,097h,09ch,095h	; 8d6c  ................
	defb 002h,082h,082h,082h,006h,006h,082h,082h,094h,082h,082h,09dh,082h,096h,082h,082h	; 8d7c  ................
	defb 09dh,082h,002h,082h,094h,082h,082h,006h,007h,097h,09ch,095h,006h,00dh,082h,082h	; 8d8c  ................
	defb 09dh,082h,094h,082h,082h,002h,097h,09ch,095h,006h,007h,082h,096h,082h,082h,001h	; 8d9c  ................
	defb 09dh,004h,082h,091h,09ch,095h,002h,082h,096h,082h,006h,006h,09dh,082h,082h,09dh	; 8dac  ................
	defb 09dh,006h,00eh,082h,097h,09ch,006h,014h,082h,002h,004h,004h,032h,082h,082h,006h	; 8dbc  ............2...
	defb 007h,09dh,09dh,082h,082h,082h,006h,00fh,082h,096h,096h,082h,094h,082h,082h,001h	; 8dcc  ................
	defb 09dh,006h,001h,082h,004h,094h,082h,082h,09dh,09dh,082h,082h,082h,097h,09ch,095h	; 8ddc  ................
	defb 002h,006h,005h,082h,094h,082h,082h,097h,09ch,095h,082h,082h,001h,09dh,004h,082h	; 8dec  ................
	defb 096h,082h,002h,004h,004h,06eh,006h,004h,082h,097h,09ch,095h,082h,082h,096h,082h	; 8dfc  .....n..........
	defb 082h,094h,082h,082h,09dh,082h,082h,094h,094h,002h,006h,003h,082h,082h,082h,096h	; 8e0c  ................
	defb 001h,082h,005h,097h,09ch,095h,082h,082h,082h,091h,09ch,09ch,095h,006h,004h,094h	; 8e1c  ................
	defb 094h,082h,082h,09dh,09dh,082h,082h,082h,096h,082h,082h,082h,097h,09ch,09ch,092h	; 8e2c  ................
	defb 082h,09dh,09dh,082h,097h,09ch,09ch,095h,09dh,082h,082h,094h,001h,082h,004h,094h	; 8e3c  ................
	defb 082h,082h,096h,096h,082h,09dh,006h,003h,082h,096h,096h,082h,09dh,082h,097h,09ch	; 8e4c  ................
	defb 082h,09dh,082h,097h,09ch,095h,082h,082h,082h,002h,09dh,082h,094h,082h,082h,082h	; 8e5c  ................
	defb 09dh,09dh,09dh,082h,096h,001h,082h,004h,096h,082h,094h,082h,082h,09dh,002h,004h	; 8e6c  ................
	defb 004h,08ch,09dh,097h,09ch,095h,082h,09dh,001h,082h,006h,094h,082h,082h,082h,097h	; 8e7c  ................
	defb 09ch,095h,082h,094h,082h,09dh,082h,096h,082h,09dh,082h,097h,09ch,09ch,082h,082h	; 8e8c  ................
	defb 097h,09ch,095h,082h,09dh,082h,096h,082h,097h,09ch,095h,001h,082h,006h,094h,093h	; 8e9c  ................
	defb 006h,00fh,082h,082h,082h,002h,082h,094h,094h,082h,082h,097h,09ch,095h,096h,082h	; 8eac  ................
	defb 082h,082h,096h,082h,082h,082h,094h,094h,082h,082h,096h,082h,097h,09ch,09ch,095h	; 8ebc  ................
	defb 082h,082h,096h,082h,082h,082h,094h,001h,082h,004h,097h,09ch,09ch,095h,082h,082h	; 8ecc  ................
	defb 002h,097h,09ch,092h,082h,09dh,001h,082h,004h,097h,09ch,095h,082h,09dh,082h,082h	; 8edc  ................
	defb 096h,096h,082h,09dh,09dh,09dh,082h,096h,082h,082h,001h,09dh,004h,082h,082h,096h	; 8eec  ................
	defb 082h,082h,09dh,09dh,082h,082h,082h,002h,003h,082h,082h,094h,082h,001h,09dh,006h	; 8efc  ................
	defb 082h,094h,082h,09dh,09dh,082h,082h,094h,082h,09dh,09dh,09dh,004h,001h,014h,082h	; 8f0c  ................
	defb 097h,09ch,095h,082h,082h,094h,082h,09dh,09dh,097h,09ch,095h,082h,09dh,082h,097h	; 8f1c  ................
	defb 09ch,095h,002h,006h,005h,097h,09ch,095h,082h,09dh,082h,096h,001h,082h,005h,096h	; 8f2c  ................
	defb 082h,082h,094h,082h,082h,094h,096h,082h,082h,082h,096h,082h,09dh,001h,082h,004h	; 8f3c  ................
	defb 094h,094h,082h,09dh,09dh,082h,097h,09ch,095h,097h,09ch,095h,082h,09dh,082h,082h	; 8f4c  ................
	defb 006h,00bh,094h,091h,09ch,09ch,090h,082h,09dh,082h,082h,096h,082h,082h,096h,082h	; 8f5c  ................
	defb 082h,082h,09dh,09dh,09dh,082h,082h,091h,010h,030h,09ch,09ch,09ch,095h,082h,082h	; 8f6c  .........0......
	defb 094h,082h,002h,09dh,082h,082h,094h,082h,082h,09dh,082h,082h,091h,09ch,030h,030h	; 8f7c  ..............00
	defb 09ch,09ch,092h,082h,082h,097h,09ch,095h,002h,09dh,082h,097h,09ch,095h,006h,008h	; 8f8c  ................
	defb 097h,001h,09ch,005h,092h,001h,082h,004h,096h,082h,002h,09dh,09dh,082h,096h,001h	; 8f9c  ................
	defb 082h,005h,096h,093h,09ch,09ch,092h,082h,082h,09dh,001h,082h,004h,09dh,09dh,082h	; 8fac  ................
	defb 082h,082h,006h,007h,094h,082h,082h,082h,093h,09ch,095h,082h,09dh,09dh,082h,094h	; 8fbc  ................
	defb 082h,09dh,002h,082h,082h,094h,006h,006h,097h,09ch,095h,082h,082h,082h,096h,082h	; 8fcc  ................
	defb 094h,082h,082h,097h,09ch,095h,082h,002h,004h,008h,046h,082h,097h,09ch,095h,094h	; 8fdc  ..........F.....
	defb 094h,094h,096h,082h,082h,09dh,082h,082h,097h,09ch,095h,082h,082h,096h,082h,082h	; 8fec  ................
	defb 082h,082h,082h,096h,097h,09ch,09ch,09ch,090h,006h,00bh,09dh,082h,082h,096h,001h	; 8ffc  ................
	defb 082h,005h,094h,002h,09dh,082h,082h,082h,093h,09ch,09ch,09ch,095h,082h,09dh,001h	; 900c  ................
	defb 082h,004h,006h,013h,097h,09ch,095h,004h,008h,078h,082h,094h,082h,082h,082h,096h	; 901c  .........x......
	defb 096h,096h,001h,082h,004h,001h,094h,005h,082h,082h,082h,096h,082h,097h,09ch,095h	; 902c  ................
	defb 09dh,001h,082h,005h,094h,094h,091h,001h,09ch,005h,090h,094h,094h,082h,002h,082h	; 903c  ................
	defb 096h,082h,006h,006h,094h,094h,091h,09ch,09ch,09ch,006h,011h,09ch,09ch,09ch,090h	; 904c  ................
	defb 094h,004h,008h,028h,09dh,001h,082h,004h,091h,09ch,09ch,09ch,006h,014h,09ch,09ch	; 905c  ...(............
	defb 006h,003h,094h,091h,09ch,002h,082h,082h,091h,09ch,09ch,002h,004h,008h,08ch,094h	; 906c  ................
	defb 091h,09ch,002h,09ch,09ch,002h,002h,002h,001h,09ch,016h,002h,004h,001h,014h,002h	; 907c  ................
	defb 004h,001h,08ch,002h,002h,006h,009h,001h,0d0h,004h,002h,006h,00ah,010h,030h,002h	; 908c  ..............0.
	defb 006h,00ah,030h,030h,002h,006h,006h,001h,0d0h,00ah,002h,006h,007h,010h,030h,0d0h	; 909c  ..00..........0.
	defb 09ch,09ch,0d0h,010h,030h,002h,006h,007h,030h,030h,006h,00dh,030h,030h,002h,006h	; 90ac  ....0...00..00..
	defb 003h,001h,0d0h,010h,002h,006h,004h,010h,030h,0d0h,09ch,09ch,0d0h,011h,031h,0d0h	; 90bc  ........0.....1.
	defb 09ch,09ch,0d0h,010h,030h,002h,006h,004h,030h,030h,006h,00ah,031h,031h,006h,010h	; 90cc  ....0...00..11..
	defb 030h,030h,002h,006h,004h,001h,0d0h,00eh,002h,006h,003h,09ch,09ch,09ch,0d0h,010h	; 90dc  00..............
	defb 030h,0d0h,09ch,09ch,0d0h,010h,030h,0d0h,09ch,09ch,09ch,002h,006h,007h,030h,030h	; 90ec  0.....0.......00
	defb 006h,00dh,030h,030h,002h,006h,007h,001h,0d0h,008h,002h,006h,006h,09ch,09ch,09ch	; 90fc  ..00............
	defb 0d0h,010h,030h,0d0h,09ch,09ch,09ch,002h,006h,00ah,030h,030h,002h,006h,00ah,0d0h	; 910c  ..0.......00....
	defb 0d0h,002h,006h,009h,001h,09ch,004h,002h,002h,004h,001h,050h,002h,003h,001h,09ch	; 911c  ...........P....
	defb 016h,002h,002h,002h,004h,001h,014h,002h,002h,002h,004h,001h,08ch,002h,002h,002h	; 912c  ................
	defb 004h,008h,028h,002h,002h,002h,004h,008h,078h,002h,002h,002h,004h,00ch,032h,002h	; 913c  ..(.....x.....2.
	defb 002h,002h,004h,00ch,082h,002h,002h,002h,004h,003h,06eh,002h,002h,001h,09ch,016h	; 914c  ..........n.....
	defb 002h,002h,004h,00ch,014h,002h,002h,002h,004h,00ch,08ch,002h,002h,002h,004h,008h	; 915c  ................
	defb 050h,002h,0d3h,001h,0d6h,004h,0d3h,001h,0d6h,00ah,0d4h,001h,0d6h,004h,0d4h,0d5h	; 916c  P...............
	defb 0d3h,0d6h,0d6h,0d4h,0d5h,001h,0d0h,004h,012h,032h,001h,0d0h,004h,0d5h,0d3h,0d6h	; 917c  .........2......
	defb 0d6h,0d4h,0d5h,0d5h,0d5h,011h,031h,0d5h,0d5h,0d3h,0d6h,0d6h,0d4h,032h,032h,0d3h	; 918c  ......1......22.
	defb 0d6h,0d6h,0d4h,0d5h,0d5h,011h,031h,0d5h,002h,0d5h,0d5h,031h,031h,0d5h,0d5h,0d5h	; 919c  ......1....11...
	defb 010h,030h,0d5h,0d0h,0d0h,0d5h,010h,030h,0d5h,0d5h,0d5h,031h,031h,002h,0d5h,0d1h	; 91ac  .0.....0...11...
	defb 0d6h,0d6h,0d2h,0d5h,0d5h,030h,030h,0d1h,0d6h,0d6h,0d2h,030h,030h,0d5h,0d5h,0d1h	; 91bc  .....00....00...
	defb 0d6h,0d6h,0d2h,002h,0d3h,001h,0d6h,004h,0d2h,0d1h,0d6h,0d4h,0d3h,0d6h,0d6h,0d4h	; 91cc  ................
	defb 0d3h,0d6h,0d2h,0d1h,001h,0d6h,004h,0d4h,0d5h,0d0h,010h,030h,0d0h,012h,032h,0d0h	; 91dc  ...........0..2.
	defb 0d5h,0d5h,011h,031h,0d5h,0d5h,0d0h,012h,032h,0d0h,010h,030h,0d0h,0d5h,0d5h,0d0h	; 91ec  ...1....2..0....
	defb 030h,030h,0d0h,032h,032h,006h,00ah,031h,031h,006h,00fh,032h,032h,0d0h,030h,030h	; 91fc  00.22..11..22.00
	defb 002h,0d1h,001h,0d6h,004h,0d4h,0d3h,0d6h,0d2h,0d1h,0d6h,0d6h,0d2h,0d1h,0d6h,0d4h	; 920c  ................
	defb 0d3h,001h,0d6h,004h,0d2h,0d5h,0d3h,0d6h,0d6h,0d4h,0d5h,0d5h,010h,030h,0d3h,0d6h	; 921c  .............0..
	defb 0d6h,0d4h,010h,030h,0d5h,0d5h,0d3h,0d6h,0d6h,0d4h,0d5h,0d5h,0d5h,011h,031h,0d5h	; 922c  ...0..........1.
	defb 0d5h,0d5h,030h,030h,0d5h,0d0h,0d0h,0d5h,030h,030h,0d5h,0d5h,0d5h,011h,031h,0d5h	; 923c  ..00....00....1.
	defb 002h,0d5h,0d5h,031h,031h,0d5h,0d5h,0d1h,0d6h,0d6h,0d2h,012h,032h,0d1h,0d6h,0d6h	; 924c  ...11.......2...
	defb 0d2h,0d5h,0d5h,031h,031h,002h,0d5h,0d1h,0d6h,0d6h,0d2h,0d5h,001h,0d0h,004h,032h	; 925c  ...11..........2
	defb 032h,001h,0d0h,004h,0d5h,0d1h,0d6h,0d6h,0d2h,002h,0d1h,001h,0d6h,004h,0d1h,001h	; 926c  2...............
	defb 0d6h,00ah,0d2h,001h,0d6h,004h,0d2h,000h	; 927c  ........

; ----------------------------------------------------------------------
; DATOS mapa_fase_2: La fase 2, fila a fila desde abajo (0x450D)
;   0x9284..0xa691  (5133 bytes)
DATA_mapa_fase_2:
	defb 001h,09ch,016h,002h,002h,004h,005h,014h,002h,002h,004h,005h,08ch,002h,002h,002h	; 9284  ................
	defb 004h,005h,028h,002h,002h,004h,005h,050h,002h,002h,004h,005h,064h,002h,002h,006h	; 9294  ..(....P....d...
	defb 013h,092h,096h,096h,093h,006h,00fh,092h,096h,096h,096h,082h,082h,082h,082h,096h	; 92a4  ................
	defb 096h,096h,093h,006h,00ch,092h,096h,096h,09dh,082h,094h,082h,082h,09dh,09dh,001h	; 92b4  ................
	defb 082h,004h,09dh,001h,096h,007h,09dh,082h,082h,094h,091h,09ch,095h,002h,004h,007h	; 92c4  ................
	defb 01eh,082h,082h,094h,082h,082h,082h,094h,094h,001h,082h,006h,097h,09ch,09ch,002h	; 92d4  ................
	defb 082h,091h,09ch,095h,082h,097h,09ch,09ch,095h,082h,082h,09dh,094h,006h,010h,092h	; 92e4  ................
	defb 096h,082h,09dh,002h,097h,09ch,006h,005h,082h,096h,096h,082h,094h,09dh,097h,09ch	; 92f4  ................
	defb 095h,082h,096h,082h,082h,002h,004h,007h,082h,082h,096h,096h,082h,082h,082h,094h	; 9304  ................
	defb 082h,097h,09ch,095h,006h,00fh,082h,082h,09dh,082h,082h,082h,002h,082h,082h,09dh	; 9314  ................
	defb 094h,082h,097h,09ch,095h,082h,096h,082h,082h,096h,082h,082h,09dh,09dh,082h,082h	; 9324  ................
	defb 094h,082h,082h,082h,082h,097h,09ch,095h,082h,096h,001h,082h,007h,09dh,006h,012h	; 9334  ................
	defb 097h,09ch,095h,002h,003h,082h,094h,09dh,096h,082h,09dh,09dh,082h,001h,09dh,007h	; 9344  ................
	defb 082h,09dh,09dh,082h,096h,082h,09dh,097h,09ch,095h,082h,094h,082h,082h,094h,082h	; 9354  ................
	defb 006h,00eh,082h,094h,082h,09dh,09dh,082h,09dh,002h,082h,096h,082h,091h,09ch,095h	; 9364  ................
	defb 097h,09ch,095h,082h,09dh,09dh,082h,082h,097h,09ch,095h,082h,09dh,09dh,002h,004h	; 9374  ................
	defb 012h,014h,09dh,082h,097h,09ch,09ch,095h,082h,096h,082h,09dh,09dh,082h,094h,082h	; 9384  ................
	defb 09dh,096h,082h,09dh,09dh,09dh,082h,002h,09dh,09dh,082h,096h,096h,001h,082h,004h	; 9394  ................
	defb 09dh,082h,097h,09ch,095h,082h,082h,09dh,09dh,09dh,082h,094h,082h,006h,003h,001h	; 93a4  ................
	defb 082h,004h,094h,094h,082h,09dh,082h,096h,082h,09dh,09dh,082h,09dh,082h,097h,09ch	; 93b4  ................
	defb 095h,004h,012h,064h,09dh,082h,094h,082h,09dh,082h,097h,09ch,09ch,095h,082h,09dh	; 93c4  ...d............
	defb 082h,09dh,09dh,082h,094h,082h,09dh,082h,096h,082h,082h,097h,09ch,095h,082h,082h	; 93d4  ................
	defb 082h,096h,096h,082h,001h,09dh,004h,082h,097h,09ch,095h,082h,09dh,082h,09dh,006h	; 93e4  ................
	defb 005h,09dh,09dh,001h,082h,004h,006h,00eh,09dh,082h,096h,082h,09dh,09dh,09dh,002h	; 93f4  ................
	defb 004h,012h,028h,09dh,082h,096h,082h,001h,09dh,004h,082h,094h,094h,082h,006h,00fh	; 9404  ..(.............
	defb 09dh,082h,09dh,09dh,082h,002h,09dh,09dh,082h,09dh,006h,007h,082h,091h,09ch,09ch	; 9414  ................
	defb 095h,082h,006h,010h,09dh,09dh,082h,094h,082h,002h,09dh,09dh,09dh,006h,006h,082h	; 9424  ................
	defb 097h,09ch,09ch,092h,082h,09dh,006h,011h,082h,097h,09ch,095h,082h,004h,012h,08ch	; 9434  ................
	defb 006h,006h,09dh,082h,096h,096h,082h,09dh,006h,011h,09dh,082h,096h,082h,09dh,006h	; 9444  ................
	defb 007h,09dh,082h,082h,09dh,006h,012h,09dh,082h,09dh,002h,006h,007h,082h,006h,013h	; 9454  ................
	defb 09dh,002h,006h,006h,082h,094h,094h,094h,082h,002h,006h,005h,082h,091h,080h,080h	; 9464  ................
	defb 080h,090h,082h,082h,002h,004h,001h,014h,006h,006h,080h,006h,00ah,080h,090h,094h	; 9474  ................
	defb 001h,082h,004h,002h,006h,004h,082h,091h,080h,0a9h,001h,0a4h,005h,090h,094h,094h	; 9484  ................
	defb 094h,082h,002h,006h,003h,082h,097h,080h,0a9h,0a1h,0b9h,001h,0b4h,006h,0b8h,081h	; 9494  ................
	defb 090h,082h,002h,004h,001h,028h,006h,006h,0a7h,0b9h,0b1h,001h,083h,006h,0b5h,081h	; 94a4  .....(..........
	defb 081h,095h,082h,002h,006h,007h,0b7h,0b2h,001h,0b6h,006h,0bah,081h,092h,082h,09dh	; 94b4  ................
	defb 002h,006h,003h,09dh,082h,093h,0a7h,0bbh,0bah,092h,093h,081h,081h,092h,096h,096h	; 94c4  ................
	defb 096h,082h,09dh,002h,006h,004h,09dh,082h,096h,096h,096h,082h,082h,096h,096h,001h	; 94d4  ................
	defb 082h,004h,09dh,002h,082h,094h,082h,09dh,09dh,001h,082h,00fh,09dh,09dh,097h,09ch	; 94e4  ................
	defb 095h,082h,001h,09dh,00ch,082h,094h,094h,082h,082h,002h,004h,003h,078h,082h,096h	; 94f4  .............x..
	defb 082h,09dh,09dh,09dh,082h,082h,006h,00fh,082h,091h,080h,080h,090h,002h,09dh,082h	; 9504  ................
	defb 09dh,082h,082h,082h,094h,094h,082h,082h,006h,00eh,082h,091h,001h,09ch,004h,095h	; 9514  ................
	defb 082h,09dh,082h,082h,094h,094h,091h,080h,080h,090h,094h,001h,082h,004h,097h,080h	; 9524  ................
	defb 09ch,010h,030h,09ch,090h,002h,082h,094h,091h,001h,080h,007h,090h,094h,094h,006h	; 9534  ..0.............
	defb 011h,030h,030h,09ch,080h,095h,004h,001h,064h,097h,080h,080h,09ch,09ch,080h,080h	; 9544  .00.....d.......
	defb 0a9h,001h,0a4h,004h,0a8h,090h,006h,011h,09ch,09ch,002h,097h,080h,09ch,09ch,080h	; 9554  ................
	defb 0a9h,0a4h,0a1h,0b9h,0b4h,0b4h,0b8h,0a0h,0a8h,095h,096h,093h,080h,080h,080h,092h	; 9564  ................
	defb 082h,006h,005h,0a7h,0b9h,0b4h,0b1h,010h,030h,0b0h,0b8h,0a5h,095h,082h,082h,096h	; 9574  ........0.......
	defb 096h,096h,082h,09dh,082h,093h,080h,080h,080h,0a7h,0b7h,083h,083h,030h,030h,083h	; 9584  .............00.
	defb 0b5h,0a5h,090h,001h,082h,005h,09dh,002h,09dh,082h,096h,093h,080h,0a7h,0bbh,0b6h	; 9594  ................
	defb 0b3h,083h,083h,006h,00eh,080h,095h,082h,09dh,082h,094h,082h,002h,082h,09dh,082h	; 95a4  ................
	defb 097h,080h,0abh,0a6h,0a3h,0bbh,0b6h,0b6h,0b6h,0bah,006h,011h,082h,097h,09ch,095h	; 95b4  ................
	defb 082h,004h,00eh,028h,094h,082h,09dh,082h,093h,080h,080h,0abh,001h,0a6h,005h,0aah	; 95c4  ...(............
	defb 006h,011h,09dh,082h,096h,082h,09dh,09ch,095h,082h,09dh,082h,096h,093h,001h,080h	; 95d4  ................
	defb 007h,092h,082h,09dh,09dh,09dh,082h,09dh,002h,096h,082h,09dh,09dh,09dh,082h,082h	; 95e4  ................
	defb 001h,096h,007h,001h,082h,004h,09dh,09dh,002h,001h,082h,00bh,09dh,082h,082h,082h	; 95f4  ................
	defb 094h,094h,082h,082h,082h,002h,082h,001h,094h,008h,082h,09dh,09dh,09dh,082h,097h	; 9604  ................
	defb 080h,080h,090h,094h,002h,004h,00eh,050h,091h,001h,080h,008h,090h,082h,006h,011h	; 9614  .......P........
	defb 080h,080h,095h,082h,002h,080h,080h,0a9h,001h,0a4h,005h,0a8h,080h,090h,082h,006h	; 9624  ................
	defb 012h,092h,082h,09dh,002h,004h,00eh,078h,0a4h,0a4h,0a1h,0b9h,0b4h,0b4h,0b4h,0b8h	; 9634  .......x........
	defb 0a0h,0a8h,080h,090h,082h,09dh,082h,096h,096h,096h,082h,09dh,002h,0b9h,0b4h,0b4h	; 9644  ................
	defb 0b1h,0c9h,0c4h,0c8h,0b0h,0b8h,0a0h,0a8h,080h,095h,082h,09dh,082h,082h,082h,09dh	; 9654  ................
	defb 082h,002h,0b7h,0c9h,0c4h,0c4h,0c1h,084h,0c0h,0c8h,0b0h,0b8h,0a5h,006h,00fh,09dh	; 9664  ................
	defb 09dh,09dh,082h,094h,082h,002h,0b7h,0c7h,010h,030h,084h,010h,030h,0c0h,0c8h,0b5h	; 9674  .........0..0...
	defb 006h,011h,082h,097h,09ch,095h,082h,0b7h,0c7h,030h,030h,084h,030h,030h,084h,0c5h	; 9684  .........00.00..
	defb 006h,011h,09dh,082h,096h,082h,09dh,003h,0b7h,0c7h,001h,084h,006h,0c5h,0b5h,0a5h	; 9694  ................
	defb 080h,095h,082h,001h,09dh,008h,006h,007h,0c2h,0cah,002h,006h,006h,0c2h,0cah,0b2h	; 96a4  ................
	defb 0bah,006h,00eh,082h,002h,004h,00eh,014h,006h,004h,0c2h,0c6h,0cah,0b2h,0bah,0a2h	; 96b4  ................
	defb 0aah,092h,001h,082h,00ah,0b7h,0cbh,0c6h,0c6h,0cah,0b2h,0b6h,0bah,0a2h,0aah,080h	; 96c4  ................
	defb 095h,082h,094h,082h,082h,094h,006h,014h,094h,002h,0b7h,083h,0b2h,0b6h,0b6h,0bah	; 96d4  ................
	defb 0a2h,0a6h,0aah,080h,092h,082h,097h,09ch,095h,097h,084h,095h,082h,091h,084h,095h	; 96e4  ................
	defb 004h,008h,014h,0bbh,0b6h,0bah,0a2h,0a6h,0a6h,0aah,080h,080h,092h,082h,09dh,09dh	; 96f4  ................
	defb 096h,082h,006h,012h,097h,084h,002h,0a6h,0a6h,0a6h,0aah,080h,080h,080h,092h,096h	; 9704  ................
	defb 082h,094h,082h,09dh,082h,082h,09dh,096h,082h,097h,084h,092h,082h,001h,080h,004h	; 9714  ................
	defb 092h,096h,096h,082h,094h,097h,084h,095h,082h,094h,094h,082h,082h,094h,082h,096h	; 9724  ................
	defb 094h,09dh,001h,096h,004h,082h,082h,082h,097h,09ch,095h,096h,082h,097h,084h,084h	; 9734  ................
	defb 095h,097h,084h,095h,097h,09ch,095h,004h,008h,028h,094h,082h,082h,082h,09dh,09dh	; 9744  .........(......
	defb 082h,09dh,096h,082h,094h,082h,082h,096h,096h,082h,082h,096h,082h,09dh,096h,082h	; 9754  ................
	defb 09ch,095h,094h,082h,082h,082h,094h,082h,094h,091h,084h,095h,082h,082h,082h,094h	; 9764  ................
	defb 082h,082h,09dh,082h,094h,002h,096h,097h,084h,095h,082h,097h,084h,098h,084h,084h	; 9774  ................
	defb 084h,095h,09dh,082h,091h,084h,095h,094h,082h,097h,084h,095h,082h,082h,096h,082h	; 9784  ................
	defb 09dh,082h,096h,097h,084h,084h,092h,082h,082h,097h,084h,084h,098h,09ch,095h,082h	; 9794  ................
	defb 096h,082h,004h,001h,050h,094h,094h,082h,082h,094h,082h,082h,097h,084h,092h,082h	; 97a4  ....P...........
	defb 094h,082h,082h,096h,096h,082h,096h,082h,082h,082h,002h,084h,084h,095h,097h,084h	; 97b4  ................
	defb 095h,082h,09dh,096h,082h,097h,084h,095h,001h,082h,004h,001h,094h,005h,004h,00eh	; 97c4  ................
	defb 014h,006h,003h,082h,096h,001h,082h,005h,094h,098h,001h,094h,004h,091h,001h,080h	; 97d4  ................
	defb 005h,096h,096h,082h,082h,082h,001h,094h,004h,091h,001h,080h,008h,08eh,099h,099h	; 97e4  ................
	defb 099h,004h,008h,078h,082h,082h,094h,094h,091h,001h,080h,006h,08eh,001h,099h,006h	; 97f4  ...x............
	defb 08dh,080h,080h,080h,094h,091h,001h,080h,004h,08eh,001h,099h,004h,08dh,001h,080h	; 9804  ................
	defb 007h,002h,080h,080h,080h,08eh,099h,099h,08dh,001h,080h,005h,002h,099h,099h,099h	; 9814  ................
	defb 08dh,080h,080h,080h,002h,004h,00eh,064h,001h,080h,004h,002h,002h,003h,001h,080h	; 9824  .......d........
	defb 010h,001h,085h,004h,080h,080h,001h,0a4h,008h,0a8h,006h,011h,09ch,09ch,002h,001h	; 9834  ................
	defb 0b4h,007h,0b8h,0a0h,0a4h,0a8h,002h,004h,002h,014h,001h,0c4h,006h,0c8h,0b0h,0b4h	; 9844  ................
	defb 0b8h,0a0h,0a4h,0a8h,006h,011h,085h,085h,002h,001h,084h,006h,0c0h,0c4h,0c8h,0b0h	; 9854  ................
	defb 0b4h,0b8h,0a0h,0a4h,0a8h,001h,080h,005h,002h,006h,006h,084h,084h,0c0h,0c4h,0c8h	; 9864  ................
	defb 0b0h,0b4h,0b8h,0a0h,0a8h,002h,004h,002h,064h,084h,088h,001h,08ah,004h,089h,084h	; 9874  ........d.......
	defb 084h,084h,0c0h,0c4h,0c8h,0b5h,081h,0a5h,002h,084h,08bh,0d3h,0d6h,0d6h,0d4h,08bh	; 9884  ................
	defb 006h,00ah,084h,084h,0c5h,006h,013h,08eh,099h,099h,084h,08bh,0d5h,011h,031h,0d5h	; 9894  ..............1.
	defb 006h,00bh,0c2h,0cah,0b5h,0a2h,0aah,006h,013h,09ah,080h,080h,006h,003h,031h,031h	; 98a4  ..............11
	defb 006h,00ah,0c2h,0cah,0b2h,0bah,0a5h,080h,002h,084h,08bh,0d1h,0d6h,0d6h,0d2h,006h	; 98b4  ................
	defb 009h,0c2h,0cah,0b2h,0bah,0a2h,0aah,080h,080h,08eh,099h,08dh,002h,084h,086h,001h	; 98c4  ................
	defb 08ah,004h,087h,084h,0c2h,0cah,0b2h,0bah,0a2h,0aah,080h,080h,080h,09ah,080h,080h	; 98d4  ................
	defb 080h,092h,004h,005h,028h,001h,084h,007h,0c2h,0cah,0b2h,0bah,0a2h,0aah,080h,006h	; 98e4  ....(...........
	defb 015h,095h,006h,005h,0c2h,0c6h,0cah,0b2h,0bah,0a2h,0aah,080h,080h,08eh,099h,099h	; 98f4  ................
	defb 08dh,002h,084h,0c2h,0c6h,0c6h,0c6h,0cah,0b2h,0b6h,0bah,0a2h,0aah,080h,080h,080h	; 9904  ................
	defb 09ah,001h,080h,004h,092h,096h,082h,004h,008h,050h,0c6h,0cah,0b2h,0b6h,0b6h,0b6h	; 9914  .........P......
	defb 0bah,0a2h,0a6h,0aah,080h,08eh,099h,099h,08dh,080h,080h,092h,096h,082h,082h,002h	; 9924  ................
	defb 0b6h,0b6h,0bah,0a2h,0a6h,0a6h,0a6h,0aah,080h,080h,080h,09ah,080h,080h,080h,092h	; 9934  ................
	defb 096h,082h,082h,082h,094h,002h,0a6h,0a6h,0a6h,0aah,08eh,001h,099h,006h,08dh,092h	; 9944  ................
	defb 096h,096h,082h,082h,094h,082h,097h,09ch,095h,004h,005h,078h,001h,099h,004h,08dh	; 9954  ...........x....
	defb 092h,001h,096h,006h,082h,094h,082h,094h,097h,09ch,095h,082h,096h,082h,001h,096h	; 9964  ................
	defb 005h,082h,094h,082h,082h,094h,082h,082h,097h,09ch,098h,09ch,095h,096h,082h,082h	; 9974  ................
	defb 082h,002h,001h,082h,005h,097h,09ch,095h,097h,09ch,095h,082h,082h,096h,082h,096h	; 9984  ................
	defb 082h,082h,082h,094h,094h,094h,006h,005h,082h,096h,082h,082h,096h,082h,082h,001h	; 9994  ................
	defb 094h,006h,091h,080h,080h,080h,001h,094h,00bh,091h,080h,080h,0bdh,001h,080h,004h	; 99a4  ................
	defb 002h,001h,080h,00ch,002h,001h,080h,00eh,0bdh,001h,085h,007h,080h,08eh,001h,099h	; 99b4  ................
	defb 006h,08fh,006h,012h,08eh,099h,099h,099h,099h,08dh,001h,09ch,006h,08ch,099h,08fh	; 99c4  ................
	defb 006h,012h,09ah,0cch,0cdh,0cch,004h,00eh,014h,09ch,09ch,006h,008h,09ch,09ch,08ch	; 99d4  ................
	defb 08fh,080h,080h,0ach,0afh,006h,013h,0ceh,0cfh,0ceh,006h,00ah,09ch,09ah,080h,080h	; 99e4  ................
	defb 080h,0bdh,006h,013h,0cch,0cdh,0cch,006h,00eh,0aeh,0adh,08eh,099h,09bh,099h,099h	; 99f4  ................
	defb 099h,006h,00eh,0bdh,08eh,08dh,085h,09ah,0ceh,0cfh,0ceh,004h,00eh,050h,006h,00bh	; 9a04  .............P..
	defb 0deh,099h,099h,0bfh,0dfh,085h,085h,09ah,0cch,0cdh,0cch,006h,00bh,09ah,080h,080h	; 9a14  ................
	defb 0bdh,08ch,08fh,085h,09ah,0ceh,0cfh,0ceh,006h,00eh,0ach,0afh,09ah,085h,09ah,0cch	; 9a24  ................
	defb 0cdh,0cch,006h,00dh,085h,085h,0bdh,006h,013h,0ceh,0cfh,0ceh,004h,00eh,028h,006h	; 9a34  ..............(.
	defb 00ah,08eh,08dh,006h,013h,0cch,0cdh,0cch,006h,009h,08eh,08dh,080h,006h,010h,08ch	; 9a44  ................
	defb 099h,09bh,099h,099h,099h,006h,008h,08eh,08dh,080h,006h,010h,085h,085h,09ah,085h	; 9a54  ................
	defb 085h,085h,001h,099h,008h,08dh,080h,006h,00dh,0aeh,0bch,0beh,002h,004h,00eh,078h	; 9a64  ...............x
	defb 001h,080h,00ah,0aeh,0bch,0bch,0adh,085h,0bdh,002h,006h,006h,0aeh,0bch,0bch,0bch	; 9a74  ................
	defb 0adh,001h,085h,004h,0ach,0bch,0afh,08ch,08fh,002h,001h,0bch,006h,0adh,001h,080h	; 9a84  ................
	defb 008h,085h,085h,0ach,0afh,08ch,08fh,002h,080h,012h,032h,080h,080h,012h,032h,006h	; 9a94  ..........2...2.
	defb 00fh,080h,085h,085h,0ach,0afh,08ch,08fh,080h,032h,032h,080h,080h,032h,032h,006h	; 9aa4  .........22..22.
	defb 010h,080h,080h,080h,0ach,0afh,08ch,080h,080h,080h,011h,031h,080h,080h,006h,012h	; 9ab4  ...........1....
	defb 085h,085h,0ach,0afh,006h,003h,031h,031h,006h,014h,085h,0ach,080h,012h,032h,080h	; 9ac4  ......11......2.
	defb 080h,012h,032h,006h,015h,085h,080h,032h,032h,080h,080h,032h,032h,002h,003h,001h	; 9ad4  ..2....22..22...
	defb 0a4h,004h,0a8h,001h,080h,00dh,001h,085h,004h,0b4h,0b4h,0b8h,081h,0a0h,0a4h,0a8h	; 9ae4  ................
	defb 002h,004h,005h,078h,0c4h,0c8h,0b0h,0b8h,081h,081h,0a5h,08eh,099h,099h,0ddh,099h	; 9af4  ...x............
	defb 099h,0ddh,099h,099h,0ddh,001h,099h,005h,084h,0c0h,0c8h,0b0h,0b4h,0b8h,0a5h,09ah	; 9b04  ................
	defb 085h,085h,09ah,085h,085h,09ah,085h,085h,09ah,001h,085h,005h,004h,005h,028h,084h	; 9b14  ..............(.
	defb 084h,0c0h,0c8h,083h,0b5h,006h,00fh,0aeh,09fh,001h,0bch,005h,084h,084h,084h,0c5h	; 9b24  ................
	defb 006h,00fh,0bdh,09ah,001h,085h,005h,004h,001h,014h,006h,003h,0c0h,0c8h,0b5h,0a5h	; 9b34  ................
	defb 0deh,099h,099h,09bh,099h,099h,09bh,099h,0bfh,0dfh,002h,006h,003h,084h,0c5h,0b5h	; 9b44  ................
	defb 0a5h,09ah,0ceh,0cfh,09ah,0cfh,0ceh,09ah,0ceh,0bdh,09ah,002h,004h,005h,064h,006h	; 9b54  ..............d.
	defb 008h,0cch,0cdh,09ah,0cdh,0aeh,09fh,0bch,0adh,002h,006h,003h,0c2h,0cah,0b5h,0a5h	; 9b64  ................
	defb 0deh,099h,099h,0dch,099h,0bfh,0dch,099h,099h,09bh,001h,099h,005h,004h,005h,03ch	; 9b74  ...............<
	defb 006h,003h,0c5h,0b2h,0bah,0a5h,09ah,0ceh,080h,080h,080h,0bdh,080h,0ceh,0cfh,09ah	; 9b84  ................
	defb 085h,085h,085h,0aeh,0bch,084h,084h,0c2h,0cah,0b5h,0a2h,0aah,09ah,080h,080h,0ceh	; 9b94  ................
	defb 006h,00eh,0cch,0cdh,006h,014h,0bdh,085h,084h,084h,0c5h,083h,0b5h,0a5h,08eh,08dh	; 9ba4  ................
	defb 080h,080h,080h,0aeh,0adh,080h,080h,080h,002h,004h,001h,08ch,084h,0c2h,0cah,006h	; 9bb4  ................
	defb 006h,09ah,080h,080h,0aeh,0bch,0adh,080h,006h,013h,0aeh,0adh,002h,0c6h,0cah,0b2h	; 9bc4  ................
	defb 0b6h,0bah,006h,008h,0ceh,0bdh,080h,080h,0ceh,080h,0ceh,0cfh,006h,013h,0bdh,085h	; 9bd4  ................
	defb 002h,004h,00eh,046h,0b6h,0b6h,0bah,081h,081h,006h,008h,080h,0bdh,0ceh,080h,080h	; 9be4  ...F............
	defb 080h,0cch,0cdh,002h,001h,0a6h,005h,0aah,0deh,099h,099h,0bfh,001h,099h,006h,08dh	; 9bf4  ................
	defb 002h,004h,00eh,028h,001h,099h,004h,0ddh,099h,08dh,080h,092h,093h,001h,080h,007h	; 9c04  ...(............
	defb 085h,0aeh,0adh,002h,001h,080h,004h,09ah,080h,080h,080h,095h,082h,093h,006h,00fh	; 9c14  ................
	defb 0aeh,0bch,0bch,0beh,085h,002h,006h,003h,0aeh,09fh,0bch,098h,096h,082h,082h,082h	; 9c24  ................
	defb 093h,098h,098h,0bch,0adh,080h,085h,0bdh,002h,004h,005h,03ch,080h,0aeh,0bch,0adh	; 9c34  ...........<....
	defb 09ah,080h,080h,090h,094h,082h,082h,097h,001h,080h,004h,002h,004h,005h,078h,0bch	; 9c44  ..............x.
	defb 0adh,080h,080h,006h,007h,080h,080h,090h,082h,082h,093h,006h,012h,0ach,0afh,002h	; 9c54  ................
	defb 001h,099h,004h,08dh,006h,009h,080h,090h,094h,094h,098h,0bch,0afh,080h,085h,085h	; 9c64  ................
	defb 0ach,0afh,002h,001h,080h,005h,006h,00ah,001h,080h,005h,0bdh,006h,013h,085h,0ach	; 9c74  ................
	defb 0bch,003h,001h,080h,00fh,0bdh,080h,001h,085h,005h,006h,00fh,0ach,0bch,0afh,002h	; 9c84  ................
	defb 006h,00fh,080h,080h,0bdh,002h,002h,006h,011h,0ach,0afh,002h,001h,0a4h,005h,0a8h	; 9c94  ................
	defb 006h,011h,080h,0bdh,002h,004h,010h,014h,0b4h,0b8h,081h,081h,081h,0a5h,080h,080h	; 9ca4  ................
	defb 0d3h,0d6h,0d6h,0d4h,0d3h,0d6h,0d6h,0d4h,002h,0c8h,0b0h,0b8h,006h,008h,0d5h,010h	; 9cb4  ................
	defb 030h,0d5h,0d5h,010h,030h,0d5h,080h,080h,0ach,0bch,0bch,0bch,0c0h,0c8h,0b5h,081h	; 9cc4  0...0...........
	defb 081h,0a0h,0a8h,080h,0d5h,030h,030h,0d1h,0d2h,030h,030h,006h,012h,001h,080h,004h	; 9cd4  .....00..00.....
	defb 084h,0c5h,0b0h,0b8h,081h,081h,0a5h,080h,0d1h,0d6h,0d4h,011h,031h,0d3h,0d6h,0d2h	; 9ce4  ............1...
	defb 002h,084h,0c0h,0c8h,0b5h,006h,008h,0d3h,0d6h,0d2h,031h,031h,0d1h,0d6h,0d4h,002h	; 9cf4  ..........11....
	defb 084h,084h,0c5h,0b0h,0b8h,006h,008h,0d5h,010h,030h,0d3h,0d4h,010h,030h,0d5h,002h	; 9d04  .........0...0..
	defb 084h,084h,0c0h,0c8h,0b0h,0b8h,006h,009h,030h,030h,0d5h,0d5h,030h,030h,002h,004h	; 9d14  ........00..00..
	defb 010h,078h,084h,084h,084h,0c0h,0c8h,0b5h,0a0h,0a8h,0d1h,0d6h,0d6h,0d2h,0d1h,0d6h	; 9d24  .x..............
	defb 0d6h,0d2h,098h,002h,006h,003h,084h,0c5h,0b0h,0b8h,0a5h,001h,080h,007h,092h,082h	; 9d34  ................
	defb 096h,093h,002h,006h,004h,0c0h,0c8h,0b5h,006h,00eh,092h,082h,082h,082h,091h,080h	; 9d44  ................
	defb 080h,092h,004h,010h,050h,006h,004h,084h,0c5h,006h,00dh,092h,082h,082h,082h,097h	; 9d54  ....P...........
	defb 080h,080h,080h,095h,006h,00dh,095h,006h,011h,091h,080h,080h,092h,082h,006h,010h	; 9d64  ................
	defb 097h,080h,080h,080h,095h,002h,006h,004h,0c2h,0cah,006h,00ch,092h,082h,006h,013h	; 9d74  ................
	defb 092h,082h,002h,004h,010h,028h,006h,004h,0c5h,0b2h,0bah,006h,00ch,090h,006h,010h	; 9d84  .....(..........
	defb 082h,093h,080h,095h,082h,09dh,006h,005h,0b5h,0a2h,0aah,006h,00ch,080h,090h,082h	; 9d94  ................
	defb 082h,094h,094h,096h,082h,09dh,002h,001h,0c6h,004h,0cah,0b5h,0a5h,080h,006h,00dh	; 9da4  ................
	defb 080h,090h,091h,080h,080h,095h,002h,001h,0b6h,005h,0bah,006h,00eh,080h,080h,080h	; 9db4  ................
	defb 092h,082h,002h,003h,001h,0a6h,005h,0aah,001h,080h,00bh,095h,082h,09dh,09dh,09dh	; 9dc4  ................
	defb 001h,080h,006h,006h,010h,092h,082h,09dh,002h,006h,010h,095h,002h,004h,002h,014h	; 9dd4  ................
	defb 002h,002h,006h,00fh,092h,082h,09dh,002h,001h,0a4h,006h,0a8h,006h,00eh,092h,082h	; 9de4  ................
	defb 09dh,09dh,001h,082h,004h,004h,003h,078h,001h,0b4h,005h,0b8h,0a5h,006h,00eh,095h	; 9df4  .......x........
	defb 082h,09dh,082h,001h,094h,004h,001h,0c4h,004h,0c8h,0b5h,006h,010h,082h,097h,001h	; 9e04  ................
	defb 084h,004h,0d3h,0d6h,0d6h,0d4h,0c5h,006h,013h,0d3h,0d6h,0d6h,0d5h,011h,031h,0d5h	; 9e14  ..............1.
	defb 006h,013h,0d5h,011h,031h,0d5h,031h,031h,006h,014h,031h,031h,0d1h,0d6h,0d6h,0d2h	; 9e24  ....1.11..11....
	defb 006h,013h,0d1h,0d6h,0d6h,001h,0c6h,004h,0cah,006h,00eh,090h,006h,013h,084h,084h	; 9e34  ................
	defb 084h,001h,0b6h,005h,0bah,006h,00eh,080h,090h,082h,082h,001h,096h,004h,004h,007h	; 9e44  ................
	defb 064h,001h,0a6h,006h,080h,006h,00fh,080h,095h,001h,082h,005h,001h,080h,006h,006h	; 9e54  d...............
	defb 012h,001h,09dh,004h,002h,002h,002h,004h,007h,01eh,006h,010h,090h,002h,006h,010h	; 9e64  ................
	defb 080h,090h,082h,082h,002h,006h,011h,080h,095h,002h,004h,007h,032h,002h,003h,0b4h	; 9e74  ............2...
	defb 0b8h,0a5h,001h,080h,00fh,090h,082h,082h,09dh,0c8h,0b5h,006h,012h,080h,095h,002h	; 9e84  ................
	defb 0c5h,0b5h,0a0h,0a8h,002h,0c5h,0b0h,0b8h,0a0h,0a8h,006h,013h,090h,002h,0c0h,0c8h	; 9e94  ................
	defb 0b0h,0b8h,0a5h,006h,013h,080h,095h,082h,004h,005h,014h,084h,0c0h,0c8h,0b5h,002h	; 9ea4  ................
	defb 084h,084h,0c5h,0b5h,0a0h,0a8h,002h,006h,003h,0b0h,0b8h,0a5h,002h,084h,084h,0c0h	; 9eb4  ................
	defb 0c8h,0b5h,002h,084h,084h,084h,0c5h,0b5h,0a0h,0a8h,002h,004h,005h,050h,006h,004h	; 9ec4  .............P..
	defb 0b0h,0b8h,0a5h,006h,014h,090h,09dh,006h,003h,0c0h,0c8h,0b5h,0a0h,0a8h,006h,014h	; 9ed4  ................
	defb 080h,095h,006h,003h,084h,0c5h,0b5h,081h,0a5h,002h,004h,005h,064h,002h,002h,004h	; 9ee4  ............d...
	defb 002h,046h,002h,002h,004h,005h,078h,006h,003h,0c2h,0cah,0b5h,0a2h,0aah,002h,006h	; 9ef4  .F....x.........
	defb 003h,0c5h,0b2h,0bah,0a5h,080h,002h,006h,004h,0b5h,0a2h,0aah,002h,004h,002h,082h	; 9f04  ................
	defb 006h,005h,0a5h,080h,002h,084h,084h,0c2h,0cah,006h,014h,092h,082h,084h,084h,0c5h	; 9f14  ................
	defb 0b2h,0bah,006h,014h,095h,002h,006h,003h,0b5h,0a2h,0aah,006h,013h,092h,082h,09dh	; 9f24  ................
	defb 003h,084h,084h,0c5h,0b5h,0a5h,001h,080h,00dh,092h,082h,09dh,09dh,0c6h,0c6h,0cah	; 9f34  ................
	defb 006h,011h,092h,082h,002h,0b6h,0b6h,0b6h,0bah,006h,011h,095h,082h,09dh,002h,004h	; 9f44  ................
	defb 002h,06eh,001h,0a6h,004h,0aah,006h,010h,092h,082h,09dh,002h,001h,080h,005h,006h	; 9f54  .n..............
	defb 010h,095h,002h,0bch,0bch,0afh,002h,004h,001h,014h,080h,080h,0bdh,006h,00fh,092h	; 9f64  ................
	defb 082h,002h,080h,080h,0ach,0afh,006h,00eh,092h,082h,082h,09dh,002h,004h,001h,08ch	; 9f74  ................
	defb 080h,080h,080h,0bdh,006h,00dh,092h,082h,082h,09dh,002h,006h,00bh,092h,096h,082h	; 9f84  ................
	defb 082h,09dh,002h,006h,009h,092h,096h,082h,082h,09dh,09dh,09dh,082h,082h,082h,002h	; 9f94  ................
	defb 004h,005h,03ch,080h,080h,0aeh,0adh,006h,008h,092h,082h,082h,001h,09dh,004h,082h	; 9fa4  ..<.............
	defb 094h,094h,094h,082h,002h,080h,080h,0bdh,080h,006h,007h,092h,082h,09dh,09dh,006h	; 9fb4  ................
	defb 00eh,082h,091h,080h,080h,080h,090h,082h,082h,004h,00eh,050h,006h,007h,095h,006h	; 9fc4  ...........P....
	defb 00dh,082h,097h,080h,006h,013h,080h,090h,09dh,080h,0aeh,0adh,006h,014h,080h,095h	; 9fd4  ................
	defb 0bch,0beh,080h,006h,011h,011h,031h,002h,080h,0ach,09dh,09dh,080h,080h,092h,082h	; 9fe4  ......1.........
	defb 09dh,006h,011h,031h,031h,002h,080h,080h,080h,09dh,09dh,09dh,082h,006h,011h,080h	; 9ff4  ...11...........
	defb 080h,002h,006h,004h,080h,080h,095h,006h,011h,012h,032h,002h,080h,080h,0aeh,0beh	; a004  ..........2.....
	defb 006h,00dh,09dh,082h,093h,080h,032h,032h,002h,0bch,0bch,0adh,0bdh,006h,00fh,097h	; a014  ......22........
	defb 001h,080h,004h,092h,082h,080h,080h,080h,006h,013h,092h,082h,09dh,004h,005h,028h	; a024  ...............(
	defb 006h,00eh,09dh,082h,093h,080h,080h,095h,002h,006h,00fh,09dh,082h,096h,096h,082h	; a034  ................
	defb 09dh,002h,003h,080h,080h,080h,0bdh,080h,080h,095h,082h,001h,09dh,00eh,0bch,0bch	; a044  ................
	defb 0bch,0adh,080h,092h,082h,09dh,002h,004h,005h,014h,099h,08fh,080h,080h,080h,095h	; a054  ................
	defb 006h,00fh,082h,002h,080h,09ah,080h,080h,092h,082h,09dh,006h,00ah,082h,006h,00eh	; a064  ................
	defb 082h,094h,082h,002h,006h,004h,095h,006h,009h,082h,094h,082h,09dh,082h,097h,080h	; a074  ................
	defb 090h,082h,002h,004h,005h,028h,006h,003h,0dbh,006h,008h,082h,097h,080h,095h,082h	; a084  .....(..........
	defb 09dh,082h,093h,080h,095h,082h,002h,006h,008h,09dh,082h,096h,09dh,006h,00fh,097h	; a094  ................
	defb 002h,006h,008h,082h,094h,082h,082h,094h,082h,09dh,082h,096h,082h,09dh,002h,004h	; a0a4  ................
	defb 005h,078h,08eh,08dh,0dbh,006h,007h,082h,091h,080h,095h,097h,080h,095h,082h,09dh	; a0b4  .x..............
	defb 082h,09dh,002h,09ah,080h,0dbh,092h,082h,09dh,082h,097h,080h,092h,082h,082h,096h	; a0c4  ................
	defb 082h,001h,09dh,005h,082h,002h,08dh,0dbh,0dbh,095h,006h,007h,082h,096h,082h,09dh	; a0d4  ................
	defb 09dh,082h,09dh,082h,006h,012h,082h,094h,082h,002h,004h,005h,08ch,080h,0dbh,092h	; a0e4  ................
	defb 082h,001h,09dh,004h,082h,09dh,082h,082h,09dh,082h,094h,082h,09dh,082h,097h,080h	; a0f4  ................
	defb 095h,082h,080h,0dbh,095h,006h,008h,09dh,082h,094h,094h,082h,097h,080h,095h,082h	; a104  ................
	defb 094h,082h,096h,082h,09dh,080h,0dbh,090h,006h,008h,082h,091h,080h,080h,095h,082h	; a114  ................
	defb 096h,082h,097h,080h,095h,082h,09dh,002h,08fh,0dbh,0dbh,095h,082h,09dh,09dh,082h	; a124  ................
	defb 097h,080h,006h,00eh,082h,09dh,082h,096h,082h,09dh,002h,09ah,080h,006h,00eh,09dh	; a134  ................
	defb 09dh,09dh,082h,09dh,002h,004h,010h,050h,006h,010h,082h,002h,09ah,080h,080h,006h	; a144  .......P........
	defb 007h,09dh,082h,096h,096h,096h,082h,09dh,09dh,082h,094h,094h,082h,002h,006h,008h	; a154  ................
	defb 09dh,09dh,082h,094h,082h,09dh,082h,097h,080h,080h,095h,082h,002h,006h,003h,090h	; a164  ................
	defb 006h,009h,082h,097h,080h,095h,082h,006h,011h,092h,082h,09dh,002h,004h,010h,014h	; a174  ................
	defb 08ch,08fh,080h,080h,095h,082h,006h,009h,09dh,082h,096h,082h,09dh,09dh,082h,096h	; a184  ................
	defb 082h,09dh,002h,080h,09ah,080h,080h,090h,006h,00ah,09dh,082h,001h,09dh,004h,082h	; a194  ................
	defb 09dh,002h,080h,08ch,08fh,080h,080h,090h,082h,006h,00bh,09dh,006h,010h,09dh,002h	; a1a4  ................
	defb 080h,080h,09ah,080h,080h,080h,095h,082h,002h,003h,080h,080h,09ah,080h,080h,080h	; a1b4  ................
	defb 095h,082h,001h,09dh,00eh,080h,080h,08ch,08fh,002h,0a8h,080h,080h,09ah,002h,004h	; a1c4  ................
	defb 008h,014h,0a0h,0a8h,080h,08ch,08fh,002h,081h,0a0h,0a8h,080h,09ah,080h,090h,002h	; a1d4  ................
	defb 081h,081h,0a0h,0a8h,08ch,08fh,080h,090h,082h,002h,004h,008h,050h,0a6h,0a3h,081h	; a1e4  ............P...
	defb 0a5h,080h,08ch,08fh,080h,095h,082h,006h,012h,082h,002h,085h,0abh,0a3h,0a0h,0a8h	; a1f4  ................
	defb 080h,09ah,080h,090h,006h,011h,082h,094h,082h,002h,085h,085h,0abh,0a3h,0a5h,080h	; a204  ................
	defb 08ch,08fh,080h,095h,082h,006h,010h,082h,097h,080h,090h,082h,002h,004h,008h,08ch	; a214  ................
	defb 099h,08fh,085h,0a7h,0a5h,080h,080h,09ah,080h,090h,006h,013h,080h,095h,082h,080h	; a224  ................
	defb 09ah,085h,0a7h,0a0h,0a8h,006h,009h,080h,095h,082h,006h,00fh,082h,082h,091h,080h	; a234  ................
	defb 080h,090h,002h,006h,003h,0abh,0a3h,0a5h,080h,08ch,08fh,006h,010h,097h,001h,080h	; a244  ................
	defb 004h,095h,080h,08ch,08fh,085h,0a7h,0a0h,0a8h,080h,09ah,006h,012h,011h,031h,080h	; a254  ..............1.
	defb 090h,093h,080h,09ah,085h,0abh,0a3h,0a5h,006h,012h,031h,031h,080h,080h,097h,080h	; a264  ..........11....
	defb 08ch,08fh,085h,0a7h,006h,012h,080h,080h,002h,097h,080h,080h,09ah,085h,0a7h,0a0h	; a274  ................
	defb 0a8h,09ah,080h,090h,006h,00eh,082h,082h,082h,093h,006h,015h,092h,006h,005h,0abh	; a284  ................
	defb 0a3h,0a5h,08ch,08fh,080h,090h,082h,082h,094h,094h,094h,082h,096h,096h,096h,082h	; a294  ................
	defb 006h,005h,085h,0a7h,0a5h,085h,08ch,08fh,080h,090h,091h,080h,080h,080h,095h,082h	; a2a4  ................
	defb 082h,082h,09dh,004h,005h,028h,082h,093h,080h,08ch,08fh,006h,009h,085h,09ah,080h	; a2b4  .....(..........
	defb 080h,080h,006h,013h,09dh,09dh,002h,082h,097h,080h,080h,09ah,085h,0abh,0aah,006h	; a2c4  ................
	defb 00bh,0ceh,0cfh,006h,010h,092h,082h,09dh,002h,004h,005h,064h,006h,004h,08ch,08fh	; a2d4  ...........d....
	defb 085h,085h,006h,00bh,0cch,0cdh,080h,080h,092h,082h,09dh,002h,082h,091h,080h,080h	; a2e4  ................
	defb 080h,09ah,006h,00bh,080h,080h,080h,092h,082h,09dh,002h,097h,080h,006h,005h,08ch	; a2f4  ................
	defb 001h,099h,004h,08dh,080h,080h,092h,082h,09dh,002h,082h,096h,093h,001h,080h,00ah	; a304  ................
	defb 095h,002h,003h,09dh,082h,097h,001h,080h,00ah,095h,082h,001h,09dh,007h,09dh,09dh	; a314  ................
	defb 082h,093h,006h,007h,0a9h,0a4h,0a4h,0a8h,002h,006h,003h,097h,006h,007h,0a7h,081h	; a324  ................
	defb 081h,0a5h,080h,080h,090h,002h,004h,003h,050h,09dh,09dh,09dh,082h,093h,080h,080h	; a334  ........P.......
	defb 0abh,0a3h,081h,0a0h,0a8h,080h,080h,095h,082h,002h,006h,003h,09dh,082h,096h,093h	; a344  ................
	defb 080h,0abh,0a3h,081h,0a0h,0a8h,080h,090h,002h,006h,004h,09dh,082h,097h,080h,080h	; a354  ................
	defb 0abh,0a3h,081h,0a0h,0a8h,080h,090h,082h,002h,004h,003h,064h,006h,005h,09dh,082h	; a364  ...........d....
	defb 093h,080h,080h,0a7h,081h,081h,0a5h,080h,080h,090h,082h,002h,006h,006h,09dh,082h	; a374  ................
	defb 093h,006h,00dh,0a0h,0a8h,080h,080h,090h,082h,002h,082h,006h,008h,097h,006h,00dh	; a384  ................
	defb 081h,0a5h,080h,080h,080h,002h,004h,003h,078h,090h,082h,006h,00ah,0abh,0a3h,006h	; a394  ........x.......
	defb 011h,092h,002h,080h,095h,082h,006h,00ah,080h,0a7h,006h,010h,092h,082h,09dh,002h	; a3a4  ................
	defb 006h,007h,09dh,082h,093h,006h,010h,095h,002h,004h,003h,08ch,006h,009h,097h,080h	; a3b4  ................
	defb 0abh,0a3h,002h,080h,090h,006h,00bh,080h,0a7h,002h,080h,080h,095h,082h,006h,010h	; a3c4  ................
	defb 090h,002h,006h,008h,09dh,082h,093h,006h,00eh,0a0h,0a8h,080h,090h,082h,002h,006h	; a3d4  ................
	defb 00ah,097h,080h,0abh,0a3h,081h,0a0h,0a8h,080h,095h,082h,002h,080h,080h,090h,006h	; a3e4  ................
	defb 00ch,080h,0a7h,081h,081h,0a5h,002h,004h,008h,014h,080h,080h,080h,095h,082h,006h	; a3f4  ................
	defb 009h,09dh,082h,093h,080h,0abh,0a3h,002h,006h,003h,090h,006h,00bh,097h,080h,080h	; a404  ................
	defb 0abh,0a6h,0aah,002h,006h,003h,080h,090h,082h,006h,00ah,09dh,082h,096h,093h,080h	; a414  ................
	defb 080h,080h,092h,082h,09dh,002h,006h,004h,080h,095h,082h,006h,00bh,09dh,082h,082h	; a424  ................
	defb 096h,096h,096h,082h,09dh,002h,004h,008h,078h,006h,005h,090h,006h,00ch,09dh,09dh	; a434  ........x.......
	defb 082h,082h,082h,09dh,002h,006h,005h,080h,095h,082h,006h,00ch,001h,082h,004h,09dh	; a444  ................
	defb 002h,001h,080h,006h,095h,082h,09dh,09dh,082h,097h,001h,080h,004h,095h,082h,001h	; a454  ................
	defb 09dh,004h,006h,006h,090h,006h,00dh,010h,030h,002h,006h,006h,080h,095h,082h,006h	; a464  ........0.......
	defb 00dh,030h,030h,002h,006h,00dh,080h,080h,002h,006h,007h,090h,082h,09dh,09dh,082h	; a474  .00.............
	defb 001h,096h,004h,082h,09dh,002h,004h,005h,050h,006h,007h,080h,095h,082h,09dh,09dh	; a484  ........P.......
	defb 001h,082h,004h,09dh,002h,0a9h,0a4h,0a4h,0a8h,006h,00ch,001h,09dh,004h,002h,0a7h	; a494  ................
	defb 011h,031h,0a5h,002h,0a7h,031h,031h,002h,0abh,0a6h,0a6h,0aah,006h,011h,001h,082h	; a4a4  .1...11.........
	defb 004h,002h,0a9h,0a4h,0a4h,0a8h,006h,007h,092h,082h,09dh,006h,010h,082h,001h,094h	; a4b4  ................
	defb 004h,082h,0a7h,010h,030h,0a5h,006h,007h,095h,006h,00fh,082h,097h,001h,080h,004h	; a4c4  ....0...........
	defb 095h,0a7h,030h,030h,006h,012h,011h,031h,002h,0abh,0a6h,0a6h,0aah,080h,080h,092h	; a4d4  ..00...1........
	defb 082h,09dh,006h,012h,031h,031h,002h,001h,080h,005h,092h,082h,09dh,006h,012h,080h	; a4e4  ....11..........
	defb 080h,002h,006h,004h,092h,082h,09dh,006h,00ch,001h,082h,005h,001h,096h,004h,082h	; a4f4  ................
	defb 006h,003h,092h,082h,09dh,006h,00bh,082h,001h,094h,004h,001h,082h,005h,09dh,080h	; a504  ................
	defb 080h,092h,001h,082h,004h,006h,00ah,082h,097h,001h,080h,004h,095h,082h,09dh,09dh	; a514  ................
	defb 09dh,002h,080h,092h,082h,001h,094h,004h,082h,006h,00dh,010h,030h,002h,092h,082h	; a524  ............0...
	defb 097h,001h,080h,004h,095h,082h,006h,00dh,030h,030h,002h,082h,006h,004h,011h,031h	; a534  ........00.....1
	defb 006h,00dh,080h,080h,002h,09dh,006h,004h,031h,031h,006h,00ah,09dh,082h,001h,096h	; a544  ........11......
	defb 004h,082h,09dh,002h,004h,005h,08ch,006h,004h,080h,080h,006h,00bh,09dh,001h,082h	; a554  ................
	defb 004h,09dh,002h,09dh,09dh,082h,001h,096h,004h,082h,006h,00ch,001h,09dh,004h,002h	; a564  ................
	defb 09dh,09dh,09dh,001h,082h,004h,001h,09dh,00fh,006h,003h,001h,09dh,004h,002h,002h	; a574  ................
	defb 002h,004h,001h,050h,002h,002h,002h,004h,001h,064h,002h,006h,009h,001h,082h,004h	; a584  ...P.....d......
	defb 002h,004h,001h,014h,006h,005h,001h,082h,004h,001h,094h,004h,001h,082h,004h,002h	; a594  ................
	defb 006h,004h,082h,094h,094h,094h,091h,0d3h,0d6h,0d6h,0d4h,090h,094h,094h,094h,082h	; a5a4  ................
	defb 002h,006h,003h,082h,097h,0d3h,0d6h,0d6h,0d4h,0d5h,012h,032h,0d5h,0d3h,0d6h,0d6h	; a5b4  ...........2....
	defb 0d4h,095h,082h,002h,006h,005h,0d5h,013h,033h,0d5h,0d5h,032h,032h,0d5h,0d5h,013h	; a5c4  ........3..22...
	defb 033h,0d5h,002h,006h,006h,033h,033h,0d5h,0dah,0d6h,0d6h,0d9h,0d5h,033h,033h,002h	; a5d4  3....33......33.
	defb 006h,004h,091h,0d1h,0d6h,0d6h,0d2h,0d5h,010h,030h,0d5h,0d1h,0d6h,0d6h,0d2h,090h	; a5e4  .........0......
	defb 002h,09dh,09dh,082h,097h,0d3h,0d6h,0d6h,0d8h,0d6h,0d2h,030h,030h,0d1h,0d6h,0d8h	; a5f4  ...........00...
	defb 0d6h,0d6h,0d4h,095h,082h,002h,006h,004h,0d5h,012h,032h,0d5h,010h,030h,011h,031h	; a604  ..........2..0.1
	defb 010h,030h,0d5h,012h,032h,0d5h,002h,006h,005h,032h,032h,0d5h,030h,030h,031h,031h	; a614  .0..2....22.0011
	defb 030h,030h,0d5h,032h,032h,002h,006h,004h,0d1h,0d6h,0d6h,0d7h,0d6h,0d4h,010h,030h	; a624  00.22..........0
	defb 0d3h,0d6h,0d7h,0d6h,0d6h,0d2h,002h,09dh,09dh,09dh,082h,093h,0d3h,0d6h,0d6h,0d4h	; a634  ................
	defb 0d5h,030h,030h,0d5h,0d3h,0d6h,0d6h,0d4h,092h,082h,09dh,002h,006h,004h,097h,0d5h	; a644  .00.............
	defb 013h,033h,0d5h,0dah,0d6h,0d6h,0d9h,0d5h,013h,033h,0d5h,095h,002h,006h,006h,033h	; a654  .3.......3.....3
	defb 033h,0d5h,0d5h,012h,032h,0d5h,0d5h,033h,033h,002h,006h,005h,0d1h,0d6h,0d6h,0d2h	; a664  3...2..33.......
	defb 0d5h,032h,032h,0d5h,0d1h,0d6h,0d6h,0d2h,002h,006h,003h,09dh,082h,096h,096h,096h	; a674  .22.............
	defb 093h,0d1h,0d6h,0d6h,0d2h,092h,096h,096h,096h,082h,09dh,002h,000h	; a684  .............

; ----------------------------------------------------------------------
; DATOS mapa_fase_3: La fase 3, fila a fila desde abajo (0x450D)
;   0xa691..0xb8c7  (4662 bytes)
DATA_mapa_fase_3:
	defb 001h,09dh,005h,001h,082h,004h,001h,096h,004h,001h,082h,004h,001h,09dh,005h,006h	; a691  ................
	defb 005h,001h,09dh,004h,001h,082h,004h,001h,09dh,004h,002h,006h,009h,001h,09dh,004h	; a6a1  ................
	defb 002h,002h,004h,008h,014h,002h,002h,002h,004h,008h,078h,002h,002h,002h,004h,008h	; a6b1  ..........x.....
	defb 050h,082h,002h,094h,082h,002h,080h,090h,082h,002h,004h,008h,046h,080h,080h,090h	; a6c1  P...........F...
	defb 082h,082h,002h,080h,080h,080h,090h,094h,082h,002h,004h,008h,05ah,006h,003h,080h	; a6d1  ............Z...
	defb 080h,090h,082h,002h,006h,005h,080h,090h,082h,002h,006h,006h,080h,095h,082h,002h	; a6e1  ................
	defb 006h,007h,090h,002h,004h,001h,014h,001h,0a4h,004h,0a8h,080h,080h,080h,090h,082h	; a6f1  ................
	defb 082h,002h,0b4h,0b8h,081h,081h,0a5h,006h,008h,080h,090h,094h,082h,082h,002h,0c8h	; a701  ................
	defb 0b0h,0b4h,0b8h,0a0h,0a4h,0a4h,0a8h,080h,080h,080h,090h,082h,082h,002h,004h,001h	; a711  ................
	defb 050h,0c0h,0c4h,0c8h,0b0h,0b4h,0b4h,0b8h,0a5h,006h,00bh,080h,090h,094h,082h,002h	; a721  P...............
	defb 084h,084h,0c0h,0c4h,0c4h,0c8h,0b5h,006h,00ch,080h,080h,095h,082h,002h,003h,0d3h	; a731  ................
	defb 0d6h,0d6h,0d4h,084h,0c5h,0b5h,0a5h,001h,080h,006h,095h,082h,001h,09dh,006h,004h	; a741  ................
	defb 001h,03ch,0d5h,011h,031h,0d5h,006h,008h,0d3h,0d6h,0d6h,0d4h,002h,0d5h,031h,031h	; a751  .<..1.........11
	defb 0d5h,0c2h,0cah,0b5h,0a5h,0d5h,010h,030h,0d5h,002h,004h,001h,032h,0d1h,0d6h,0d6h	; a761  .......0....2...
	defb 0d2h,0c5h,0b2h,0bah,0a5h,0d5h,030h,030h,002h,084h,084h,084h,0c2h,0cah,0b5h,0a2h	; a771  ......00........
	defb 0aah,0d1h,0d6h,0d6h,0d2h,002h,004h,001h,028h,084h,0c2h,0c6h,0cah,0b2h,0bah,0a5h	; a781  ........(.......
	defb 001h,080h,005h,006h,011h,082h,082h,002h,0c6h,0cah,0b2h,0b6h,0bah,0a2h,0aah,092h	; a791  ................
	defb 093h,006h,00dh,092h,082h,09dh,082h,094h,094h,082h,002h,004h,001h,064h,0b6h,0b6h	; a7a1  .............d..
	defb 0bah,0a2h,0a6h,0aah,092h,082h,082h,093h,006h,00dh,095h,082h,082h,097h,080h,080h	; a7b1  ................
	defb 095h,082h,002h,004h,01ah,014h,0a6h,0a6h,0a6h,0aah,080h,092h,082h,09dh,082h,097h	; a7c1  ................
	defb 080h,080h,092h,082h,082h,09dh,082h,096h,096h,082h,09dh,002h,001h,080h,005h,095h	; a7d1  ................
	defb 006h,00bh,092h,082h,082h,094h,082h,09dh,082h,082h,002h,006h,004h,092h,082h,09dh	; a7e1  ................
	defb 09dh,082h,091h,080h,095h,082h,097h,080h,095h,082h,082h,094h,094h,082h,002h,004h	; a7f1  ................
	defb 01ah,08ch,006h,003h,092h,082h,09dh,09dh,082h,097h,080h,092h,082h,09dh,006h,011h	; a801  ................
	defb 097h,080h,080h,095h,082h,080h,080h,092h,082h,09dh,09dh,082h,094h,094h,096h,082h	; a811  ................
	defb 082h,09dh,082h,096h,082h,082h,091h,002h,080h,080h,090h,094h,082h,082h,091h,080h	; a821  ................
	defb 080h,095h,082h,09dh,082h,094h,082h,09dh,097h,080h,080h,092h,082h,09dh,004h,01ah	; a831  ................
	defb 028h,0a4h,0a4h,0a4h,0a8h,090h,091h,080h,080h,092h,082h,09dh,082h,097h,080h,095h	; a841  (...............
	defb 082h,09dh,096h,096h,082h,09dh,002h,0b4h,0b4h,0b8h,0a5h,001h,080h,004h,090h,082h	; a851  ................
	defb 09dh,09dh,082h,096h,082h,09dh,001h,082h,005h,002h,004h,01ah,078h,0c4h,0c8h,0b5h	; a861  ............x...
	defb 0a0h,0a8h,006h,008h,080h,090h,082h,09dh,09dh,082h,09dh,082h,001h,094h,004h,082h	; a871  ................
	defb 082h,084h,0c5h,0b0h,0b8h,0a5h,006h,009h,080h,090h,082h,09dh,09dh,082h,097h,001h	; a881  ................
	defb 080h,004h,095h,002h,004h,01bh,096h,084h,0c0h,0c8h,0b5h,006h,00ah,080h,095h,082h	; a891  ................
	defb 09dh,09dh,082h,093h,002h,084h,084h,0c5h,0b5h,0a0h,0a8h,0d3h,0d6h,0d6h,0d4h,006h	; a8a1  ................
	defb 00dh,082h,082h,09dh,091h,080h,080h,092h,082h,09dh,006h,003h,0b0h,0b8h,0a5h,0d5h	; a8b1  ................
	defb 010h,030h,0d5h,006h,00dh,094h,082h,097h,080h,080h,080h,095h,002h,084h,084h,0c0h	; a8c1  .0..............
	defb 0c8h,0b5h,0a5h,0d5h,030h,030h,006h,00ch,097h,080h,095h,082h,096h,096h,096h,082h	; a8d1  ....00..........
	defb 09dh,002h,004h,01bh,014h,084h,084h,084h,0c5h,0b5h,0a5h,0d1h,0d6h,0d6h,0d2h,080h	; a8e1  ................
	defb 095h,082h,096h,082h,09dh,082h,082h,082h,09dh,002h,006h,006h,001h,080h,004h,092h	; a8f1  ................
	defb 082h,09dh,082h,001h,09dh,005h,002h,003h,084h,084h,084h,0c5h,0b5h,0a5h,001h,080h	; a901  ................
	defb 004h,095h,082h,001h,09dh,00ah,006h,009h,092h,082h,09dh,002h,004h,01bh,08ch,006h	; a911  ................
	defb 009h,095h,002h,004h,01bh,028h,084h,084h,0c2h,0cah,006h,008h,092h,082h,09dh,002h	; a921  .....(..........
	defb 084h,0c2h,0cah,083h,006h,008h,095h,002h,004h,01ch,014h,084h,0c5h,083h,0b2h,0bah	; a931  ................
	defb 002h,0c6h,0cah,083h,0b5h,081h,002h,0b6h,0b6h,0b6h,0bah,002h,004h,01ch,028h,001h	; a941  ..............(.
	defb 0a6h,005h,0aah,080h,098h,09dh,002h,001h,080h,008h,095h,002h,002h,004h,01ch,050h	; a951  ...............P
	defb 002h,002h,093h,006h,008h,090h,002h,004h,01ch,064h,082h,093h,006h,008h,080h,090h	; a961  .........d......
	defb 082h,002h,082h,097h,006h,009h,080h,095h,082h,002h,082h,082h,093h,006h,00ah,090h	; a971  ................
	defb 002h,004h,01ch,03ch,090h,082h,082h,093h,006h,00ah,080h,090h,082h,002h,080h,095h	; a981  ...<............
	defb 082h,097h,006h,00bh,080h,090h,082h,082h,002h,080h,090h,006h,00ch,080h,090h,094h	; a991  ................
	defb 082h,002h,004h,01dh,050h,080h,080h,095h,082h,093h,006h,00dh,080h,080h,090h,082h	; a9a1  ....P...........
	defb 082h,002h,006h,004h,097h,006h,00fh,080h,090h,094h,082h,002h,006h,010h,080h,080h	; a9b1  ................
	defb 090h,082h,002h,096h,096h,082h,09dh,082h,093h,006h,012h,080h,095h,082h,002h,003h	; a9c1  ................
	defb 001h,082h,005h,091h,080h,080h,0a9h,001h,0a4h,007h,0a8h,080h,080h,095h,082h,09dh	; a9d1  ................
	defb 004h,01dh,028h,09dh,09dh,09dh,082h,097h,080h,080h,0a9h,0a1h,0b9h,001h,0b4h,005h	; a9e1  ..(.............
	defb 0b8h,0a0h,0a8h,002h,006h,007h,0a7h,0b9h,0b1h,0c9h,0c4h,0c4h,0c4h,0c8h,0b0h,0b8h	; a9f1  ................
	defb 0a0h,0a8h,002h,006h,006h,0a9h,0a1h,0b7h,0c9h,0c1h,084h,084h,084h,0c0h,0c8h,0b0h	; aa01  ................
	defb 0b8h,0a5h,090h,002h,006h,006h,0a7h,0b9h,0b1h,0c7h,084h,006h,00eh,084h,0c0h,0c8h	; aa11  ................
	defb 0b5h,0a5h,080h,095h,082h,004h,01dh,014h,006h,004h,091h,080h,0a7h,0b7h,0c9h,0c1h	; aa21  ................
	defb 006h,00fh,084h,0c5h,006h,014h,090h,002h,09dh,09dh,082h,097h,080h,006h,008h,0c7h	; aa31  ................
	defb 084h,084h,0c2h,0c6h,0c6h,0c3h,006h,014h,080h,095h,006h,00ah,0c2h,0cah,083h,083h	; aa41  ................
	defb 0cbh,0c6h,0cah,002h,004h,01dh,078h,006h,008h,0cbh,0c6h,0cah,0b2h,001h,0b6h,005h	; aa51  ......x.........
	defb 0bah,002h,006h,007h,0bbh,0b6h,0b6h,0b6h,0bah,001h,0a6h,006h,0aah,002h,09dh,09dh	; aa61  ................
	defb 09dh,082h,093h,080h,0abh,001h,0a6h,005h,0aah,092h,093h,001h,080h,005h,092h,082h	; aa71  ................
	defb 004h,01dh,032h,006h,004h,097h,001h,080h,007h,092h,082h,082h,093h,080h,080h,092h	; aa81  ..2.............
	defb 096h,082h,09dh,006h,00ch,095h,082h,09dh,082h,096h,096h,082h,082h,002h,006h,00eh	; aa91  ................
	defb 082h,094h,082h,082h,09dh,082h,094h,082h,004h,01dh,050h,006h,004h,091h,006h,00ah	; aaa1  ..........P.....
	defb 092h,096h,082h,094h,097h,084h,095h,082h,082h,097h,084h,095h,09dh,09dh,082h,097h	; aab1  ................
	defb 080h,006h,009h,092h,082h,082h,091h,084h,095h,096h,082h,094h,082h,082h,096h,082h	; aac1  ................
	defb 006h,008h,092h,082h,09dh,097h,084h,092h,082h,082h,097h,084h,095h,082h,082h,09dh	; aad1  ................
	defb 09dh,082h,094h,094h,098h,096h,096h,096h,082h,082h,082h,097h,084h,095h,006h,014h	; aae1  ................
	defb 09dh,002h,004h,002h,050h,082h,097h,080h,080h,080h,090h,082h,082h,082h,094h,094h	; aaf1  ....P...........
	defb 082h,096h,082h,082h,094h,082h,096h,082h,09dh,002h,004h,002h,05ah,082h,091h,006h	; ab01  ............Z...
	defb 005h,080h,090h,082h,097h,084h,084h,095h,082h,094h,091h,080h,090h,082h,09dh,082h	; ab11  ................
	defb 002h,004h,002h,046h,091h,080h,006h,006h,080h,090h,094h,096h,096h,082h,097h,001h	; ab21  ...F............
	defb 080h,004h,095h,082h,094h,082h,002h,004h,002h,064h,080h,006h,007h,080h,080h,095h	; ab31  .........d......
	defb 082h,006h,010h,092h,082h,097h,084h,095h,082h,006h,00eh,092h,096h,082h,002h,004h	; ab41  ................
	defb 01bh,014h,006h,00bh,09dh,082h,096h,082h,082h,09dh,09dh,082h,096h,082h,09dh,001h	; ab51  ................
	defb 080h,009h,095h,001h,082h,00ch,0a4h,0a4h,0a4h,0a8h,006h,00ch,001h,098h,009h,002h	; ab61  ................
	defb 0b4h,0b4h,0b8h,0a0h,0a8h,006h,008h,092h,082h,09dh,082h,098h,0d3h,0d6h,0d6h,0d8h	; ab71  ................
	defb 0d6h,0d6h,0d4h,002h,0c4h,0c8h,0b0h,0b8h,0a5h,006h,008h,095h,006h,00dh,0d5h,010h	; ab81  ................
	defb 030h,0d5h,011h,031h,0d5h,002h,084h,0c0h,0c8h,0b5h,006h,00eh,030h,030h,0d5h,031h	; ab91  0..1........00.1
	defb 031h,002h,084h,084h,0c5h,006h,008h,090h,082h,082h,082h,098h,0dah,0d6h,0d6h,0d0h	; aba1  1...............
	defb 0d6h,0d6h,0d9h,002h,006h,004h,0a0h,0a8h,080h,080h,080h,095h,006h,00dh,0d5h,011h	; abb1  ................
	defb 031h,0d5h,010h,030h,0d5h,002h,006h,003h,0b0h,0b8h,0a0h,0a8h,006h,00eh,031h,031h	; abc1  1..0..........11
	defb 0d5h,030h,030h,002h,084h,084h,0c0h,0c8h,0b0h,0b8h,0a5h,006h,00dh,0d1h,0d6h,0d6h	; abd1  .00.............
	defb 0d7h,0d6h,0d6h,0d2h,002h,004h,01bh,032h,084h,084h,084h,0c0h,0c8h,0b5h,006h,00dh	; abe1  .......2........
	defb 001h,098h,007h,002h,006h,003h,084h,0c5h,006h,009h,090h,001h,082h,00bh,002h,006h	; abf1  ................
	defb 009h,080h,090h,082h,001h,09dh,00ah,004h,01bh,078h,006h,006h,0a0h,0a8h,080h,080h	; ac01  .........x......
	defb 080h,090h,082h,082h,002h,006h,005h,0b0h,0b8h,0a5h,006h,00bh,080h,090h,094h,082h	; ac11  ................
	defb 002h,004h,01eh,050h,006h,004h,0c0h,0c8h,0b5h,0a0h,0a8h,006h,00ch,080h,080h,090h	; ac21  ...P............
	defb 082h,082h,002h,006h,004h,084h,0c5h,0b0h,0b8h,0a5h,006h,00eh,080h,090h,002h,004h	; ac31  ................
	defb 01eh,014h,006h,005h,0c0h,0c8h,0b5h,0a0h,0a8h,006h,00fh,080h,095h,082h,002h,006h	; ac41  ................
	defb 005h,084h,0c5h,0b0h,0b8h,0a0h,0a4h,0a8h,006h,010h,090h,002h,006h,006h,0c0h,0c8h	; ac51  ................
	defb 0b0h,0b4h,0b8h,0a0h,0a8h,006h,010h,080h,095h,082h,002h,004h,01bh,08ch,006h,006h	; ac61  ................
	defb 084h,0c0h,0c4h,0c8h,0b0h,0b8h,0a0h,0a8h,006h,011h,090h,082h,082h,002h,006h,007h	; ac71  ................
	defb 084h,084h,0c0h,0c8h,0b0h,0b8h,0a0h,0a8h,080h,080h,080h,090h,094h,082h,082h,006h	; ac81  ................
	defb 009h,084h,0c0h,0c8h,0b0h,0b8h,0a5h,006h,012h,080h,080h,090h,002h,004h,01fh,03ch	; ac91  ...............<
	defb 006h,00ah,084h,0c0h,0c8h,0b5h,006h,014h,080h,095h,006h,00bh,084h,0c5h,002h,003h	; aca1  ................
	defb 001h,084h,00ch,0c5h,0b5h,0a5h,001h,080h,006h,095h,004h,01fh,06eh,002h,006h,014h	; acb1  ............n...
	defb 092h,082h,006h,014h,095h,002h,006h,00ch,0cah,006h,013h,092h,082h,09dh,004h,006h	; acc1  ................
	defb 064h,006h,00bh,0c5h,083h,006h,012h,092h,082h,002h,006h,009h,0aeh,001h,0bch,005h	; acd1  d...............
	defb 0afh,080h,080h,095h,082h,09dh,002h,006h,006h,0aeh,0bch,0bch,0adh,084h,0c0h,0c8h	; ace1  ................
	defb 0b5h,0a5h,0ach,0afh,080h,090h,082h,082h,002h,004h,006h,050h,006h,005h,0aeh,0adh	; acf1  ...........P....
	defb 001h,084h,005h,0c5h,0b5h,0a5h,080h,0ach,0afh,080h,095h,002h,006h,003h,0aeh,0bch	; ad01  ................
	defb 0adh,084h,006h,010h,080h,0ach,0bch,002h,004h,006h,032h,084h,0aeh,0bch,0adh,084h	; ad11  ..........2.....
	defb 084h,006h,00eh,0a0h,0a8h,080h,080h,080h,090h,002h,0bch,0adh,084h,084h,006h,00dh	; ad21  ................
	defb 0b0h,0b8h,0a5h,006h,013h,080h,095h,082h,084h,084h,006h,00ch,0c0h,0c8h,0b5h,0a0h	; ad31  ................
	defb 0a8h,006h,014h,090h,002h,006h,00ch,084h,0c5h,0b0h,0b8h,0a0h,0a8h,080h,080h,080h	; ad41  ................
	defb 090h,006h,00dh,0c0h,0c8h,0b0h,0b8h,0a0h,0a8h,080h,080h,080h,004h,006h,028h,006h	; ad51  ..............(.
	defb 00dh,084h,0c0h,0c8h,0b0h,0b8h,0a0h,0a4h,0a8h,002h,006h,00eh,084h,0c0h,0c8h,0b0h	; ad61  ................
	defb 0b4h,0b8h,0a5h,002h,004h,01dh,064h,006h,00fh,084h,0c0h,0c4h,0c8h,0b5h,002h,006h	; ad71  ......d.........
	defb 010h,084h,084h,0c5h,0b5h,0a0h,0a8h,006h,013h,0b0h,0b4h,0b8h,004h,006h,014h,006h	; ad81  ................
	defb 012h,0c0h,0c4h,0c8h,0b0h,006h,012h,084h,084h,0c0h,0c8h,006h,014h,084h,0c0h,006h	; ad91  ................
	defb 015h,084h,0d3h,0d6h,0d6h,0d4h,001h,084h,00eh,0d3h,0d6h,0d6h,0d4h,0d5h,011h,031h	; ada1  ...............1
	defb 0d5h,006h,012h,0d5h,011h,031h,0d5h,0d5h,031h,031h,006h,013h,031h,031h,002h,004h	; adb1  .....1..11..11..
	defb 001h,014h,0d1h,0d6h,0d6h,0d2h,006h,012h,0d1h,0d6h,0d6h,0d2h,001h,084h,004h,006h	; adc1  ................
	defb 012h,001h,084h,004h,006h,005h,0c2h,001h,0c6h,007h,0c3h,002h,004h,001h,050h,006h	; add1  ..............P.
	defb 004h,0c2h,0cah,0b2h,001h,0b6h,005h,0b3h,0cbh,0c6h,0c3h,002h,006h,004h,0c5h,0b2h	; ade1  ................
	defb 0bah,0a2h,0a6h,0a6h,0a6h,0a3h,0bbh,0b6h,0b3h,0cbh,0c6h,0c3h,002h,004h,001h,078h	; adf1  ...............x
	defb 006h,005h,0b5h,0a2h,0aah,080h,080h,080h,0abh,0a6h,0a3h,0bbh,0b6h,0b3h,0c7h,002h	; ae01  ................
	defb 006h,006h,0a5h,080h,006h,00bh,080h,080h,0abh,0a6h,0a3h,0b7h,002h,006h,008h,010h	; ae11  ................
	defb 030h,080h,011h,031h,080h,080h,0a7h,002h,006h,008h,030h,030h,080h,031h,031h,002h	; ae21  0..1......00.11.
	defb 006h,008h,001h,080h,005h,002h,006h,008h,012h,032h,080h,013h,033h,002h,006h,006h	; ae31  .........2..3...
	defb 0a0h,0a8h,032h,032h,080h,033h,033h,080h,0a9h,0a1h,002h,006h,005h,0b0h,0b8h,0a0h	; ae41  ..22.33.........
	defb 0a8h,001h,080h,004h,0a9h,0a1h,0b9h,0b1h,002h,006h,004h,0c0h,0c8h,0b0h,0b8h,0a0h	; ae51  ................
	defb 0a8h,080h,080h,0a9h,0a1h,0b9h,0b1h,0c9h,0c1h,002h,004h,001h,03ch,006h,004h,084h	; ae61  ............<...
	defb 0c0h,0c8h,0b0h,0b8h,0a0h,0a4h,0a4h,0a1h,0b9h,0b1h,0c9h,0c1h,084h,002h,006h,005h	; ae71  ................
	defb 084h,0c0h,0c8h,0b0h,001h,0b4h,004h,0b1h,0c9h,0c1h,084h,002h,006h,006h,084h,0c0h	; ae81  ................
	defb 001h,0c4h,006h,0c1h,084h,002h,0d3h,0d6h,0d6h,0d4h,006h,007h,001h,084h,008h,006h	; ae91  ................
	defb 012h,0d3h,0d6h,0d6h,0d4h,0d5h,011h,031h,0d5h,006h,012h,0d5h,011h,031h,0d5h,004h	; aea1  .......1.....1..
	defb 020h,050h,0d5h,031h,031h,006h,013h,031h,031h,002h,0d1h,0d6h,0d6h,0d2h,006h,012h	; aeb1   P.11..11.......
	defb 0d1h,0d6h,0d6h,0d2h,003h,001h,084h,016h,002h,002h,002h,004h,01ah,032h,002h,002h	; aec1  .............2..
	defb 002h,006h,015h,0c2h,004h,020h,028h,084h,084h,092h,096h,093h,006h,012h,0c2h,0c6h	; aed1  ..... (.........
	defb 0c6h,0cah,084h,084h,095h,082h,082h,093h,006h,010h,0c2h,0c6h,0cah,0b2h,0b6h,0b6h	; aee1  ................
	defb 084h,092h,082h,09dh,082h,097h,006h,010h,0c5h,0b2h,0b6h,0bah,0a2h,0a6h,084h,095h	; aef1  ................
	defb 006h,00fh,0c2h,0cah,0b5h,0a2h,0a6h,0aah,092h,004h,01ah,046h,084h,090h,006h,00eh	; af01  ...........F....
	defb 0c2h,0cah,0b2h,0bah,0a5h,080h,080h,095h,084h,084h,095h,082h,006h,00dh,0c2h,0cah	; af11  ................
	defb 0b2h,0bah,0a2h,0aah,002h,006h,004h,094h,091h,006h,00bh,0c2h,0c6h,0cah,0b2h,0bah	; af21  ................
	defb 0a2h,0aah,080h,080h,098h,082h,004h,020h,08ch,084h,084h,090h,091h,084h,084h,006h	; af31  ....... ........
	defb 00bh,0c5h,0b2h,0b6h,0bah,0a2h,0aah,001h,080h,004h,095h,001h,084h,004h,006h,00ah	; af41  ................
	defb 0c2h,0cah,0b5h,0a2h,0a6h,0aah,080h,006h,014h,092h,082h,006h,009h,0c2h,0cah,0b2h	; af51  ................
	defb 0bah,0a5h,080h,080h,006h,013h,092h,082h,09dh,006h,009h,0c5h,0b2h,0bah,0a2h,0aah	; af61  ................
	defb 006h,012h,092h,082h,09dh,002h,004h,003h,050h,006h,00ah,0b5h,0a2h,0aah,080h,006h	; af71  ........P.......
	defb 012h,095h,002h,004h,003h,05ah,006h,008h,0c2h,0cah,0b5h,0a5h,080h,002h,006h,008h	; af81  .....Z..........
	defb 0c5h,0b2h,0bah,002h,004h,003h,08ch,006h,007h,0c2h,0cah,0b5h,0a2h,0aah,002h,006h	; af91  ................
	defb 007h,0c5h,0b2h,0bah,0aah,080h,006h,011h,092h,082h,09dh,002h,003h,001h,084h,007h	; afa1  ................
	defb 0c5h,0b5h,0a5h,0d3h,0d6h,0d6h,0d4h,080h,080h,095h,082h,001h,09dh,004h,006h,00ah	; afb1  ................
	defb 0d5h,010h,030h,0d5h,002h,006h,00bh,030h,030h,002h,006h,00ah,0d1h,0d6h,0d6h,0d2h	; afc1  ..0....00.......
	defb 080h,092h,082h,09dh,002h,006h,006h,0c2h,0cah,0b5h,0a5h,001h,080h,004h,092h,082h	; afd1  ................
	defb 09dh,002h,006h,006h,0c5h,0b2h,0bah,006h,00eh,095h,002h,004h,001h,050h,006h,005h	; afe1  .............P..
	defb 0c2h,0cah,0b5h,0a2h,0aah,002h,006h,005h,0c5h,0b2h,0bah,0a5h,080h,002h,0d3h,0d6h	; aff1  ................
	defb 0d6h,0d4h,084h,0c5h,0b5h,0a2h,0aah,006h,00dh,092h,082h,09dh,09dh,09dh,0d3h,0d6h	; b001  ................
	defb 0d6h,0d4h,0d5h,011h,031h,0d5h,006h,007h,0a5h,080h,006h,00dh,095h,006h,012h,0d5h	; b011  ....1...........
	defb 011h,031h,0d5h,0d5h,031h,031h,0d5h,0c2h,0cah,006h,00ch,092h,082h,09dh,006h,013h	; b021  .1..11..........
	defb 031h,031h,002h,0d1h,0d6h,0d6h,0d2h,0cah,0b2h,0bah,006h,00bh,092h,082h,09dh,006h	; b031  11..............
	defb 012h,0d1h,0d6h,0d6h,0d2h,084h,084h,084h,0c5h,0b2h,0bah,0a2h,0aah,006h,00bh,095h	; b041  ................
	defb 006h,012h,001h,09dh,004h,004h,001h,064h,006h,004h,0b5h,0a2h,0aah,080h,002h,006h	; b051  .......d........
	defb 005h,0a5h,080h,002h,006h,00ah,092h,082h,09dh,002h,006h,00ah,095h,002h,002h,002h	; b061  ................
	defb 084h,084h,0c2h,0cah,002h,004h,001h,014h,084h,084h,0c5h,083h,002h,002h,084h,084h	; b071  ................
	defb 0c0h,0c8h,006h,00ah,090h,002h,084h,084h,084h,0c5h,006h,00ah,080h,095h,082h,002h	; b081  ................
	defb 003h,084h,084h,084h,0c5h,0b5h,0a5h,001h,080h,005h,095h,082h,001h,09dh,009h,004h	; b091  ................
	defb 01fh,050h,006h,005h,0a0h,0a8h,006h,00bh,090h,002h,006h,004h,0b0h,0b8h,0a0h,0a8h	; b0a1  .P..............
	defb 006h,00bh,080h,090h,082h,002h,004h,01fh,03ch,006h,003h,0c0h,0c8h,0b0h,0b8h,0a5h	; b0b1  ........<.......
	defb 006h,00ch,080h,095h,082h,002h,006h,003h,084h,0c0h,0c8h,0b5h,006h,00dh,090h,002h	; b0c1  ................
	defb 006h,004h,084h,0c5h,006h,00dh,0dbh,095h,082h,002h,004h,01ah,014h,002h,006h,00ch	; b0d1  ................
	defb 0dbh,002h,004h,01fh,046h,006h,00eh,090h,002h,006h,00eh,0dbh,090h,082h,002h,004h	; b0e1  ....F...........
	defb 01fh,064h,006h,00fh,0dbh,095h,082h,002h,006h,00ch,080h,002h,004h,01ah,050h,006h	; b0f1  .d............P.
	defb 004h,0c2h,0cah,002h,006h,004h,0c5h,0b2h,0bah,002h,004h,01fh,032h,006h,005h,0b5h	; b101  ............2...
	defb 0a2h,0aah,006h,00dh,080h,0dbh,0dbh,090h,002h,006h,003h,0c2h,0cah,0b5h,0a5h,080h	; b111  ................
	defb 006h,010h,0dbh,095h,082h,002h,006h,003h,0c5h,0b2h,0bah,006h,00eh,080h,002h,004h	; b121  ................
	defb 01ah,064h,084h,084h,0c2h,0cah,0b5h,0a2h,0aah,08eh,099h,099h,0ddh,099h,099h,08fh	; b131  .d..............
	defb 002h,084h,084h,0c5h,0b2h,0bah,0a5h,085h,09ah,0ceh,0cfh,09ah,085h,085h,09ah,002h	; b141  ................
	defb 004h,01fh,06eh,084h,0c2h,0cah,0b5h,0a2h,0aah,085h,09ah,0cch,0cdh,006h,010h,092h	; b151  ..n.............
	defb 082h,09dh,002h,0c6h,0cah,0b2h,0bah,0a5h,085h,085h,0deh,099h,099h,09bh,099h,099h	; b161  ................
	defb 0dfh,080h,080h,095h,002h,004h,01ah,078h,0b6h,0b6h,0bah,0a2h,0aah,085h,085h,09ah	; b171  .......x........
	defb 0ceh,0cfh,09ah,085h,085h,09ah,002h,0a6h,0a6h,0a6h,0aah,085h,006h,008h,0cch,0cdh	; b181  ................
	defb 002h,001h,099h,007h,0dch,099h,099h,0dch,099h,099h,0dfh,002h,001h,0a4h,005h,0a8h	; b191  ................
	defb 001h,080h,007h,09ah,080h,080h,095h,082h,001h,09dh,004h,0b4h,0b4h,0b4h,0b8h,081h	; b1a1  ................
	defb 0a5h,080h,080h,001h,0d0h,004h,002h,0c4h,0c4h,0c8h,0b0h,0b8h,006h,009h,013h,033h	; b1b1  ...............3
	defb 002h,084h,084h,0c0h,0c8h,0b5h,0a0h,0a4h,0a8h,0d0h,033h,033h,0d0h,08eh,08dh,002h	; b1c1  ..........33....
	defb 084h,084h,084h,0c5h,0b0h,0b8h,081h,0a5h,001h,0d0h,004h,09ah,080h,080h,092h,082h	; b1d1  ................
	defb 002h,006h,003h,0c0h,0c8h,0b5h,081h,0a5h,001h,080h,004h,006h,00fh,095h,082h,09dh	; b1e1  ................
	defb 002h,006h,003h,084h,0c5h,0b0h,0b8h,002h,004h,01ch,032h,006h,005h,083h,0b5h,002h	; b1f1  ..........2.....
	defb 006h,004h,0c0h,0c8h,002h,006h,004h,084h,0c5h,006h,00bh,08eh,08dh,002h,004h,01ch	; b201  ................
	defb 046h,006h,00bh,09ah,080h,002h,006h,00ah,08eh,08dh,080h,080h,092h,082h,002h,004h	; b211  F...............
	defb 01ah,028h,001h,0d0h,004h,006h,00ah,09ah,080h,080h,092h,082h,082h,09dh,002h,0d0h	; b221  .(..............
	defb 013h,033h,006h,00dh,095h,082h,09dh,002h,004h,01ah,064h,0d0h,033h,033h,002h,001h	; b231  .3........d.33..
	defb 0d0h,004h,0c2h,0cah,002h,001h,084h,004h,0c5h,083h,006h,009h,08eh,08dh,002h,004h	; b241  ................
	defb 01ch,05ah,006h,005h,0b2h,0bah,0a5h,080h,09ah,080h,080h,092h,082h,002h,006h,005h	; b251  .Z..............
	defb 0b5h,081h,006h,00ch,095h,082h,09dh,006h,012h,001h,094h,004h,006h,008h,08eh,08dh	; b261  ................
	defb 006h,011h,097h,001h,0d0h,004h,006h,003h,0c2h,0cah,0b5h,0a2h,0aah,09ah,080h,080h	; b271  ................
	defb 092h,082h,006h,013h,013h,033h,002h,004h,01fh,046h,006h,003h,0c5h,083h,0b5h,0a5h	; b281  .....3...F......
	defb 080h,09ah,080h,092h,082h,082h,09dh,006h,013h,033h,033h,002h,004h,01fh,050h,006h	; b291  .........33...P.
	defb 004h,0b2h,0bah,006h,00ah,095h,082h,09dh,006h,013h,0d0h,0d0h,002h,004h,01fh,05ah	; b2a1  ...............Z
	defb 006h,004h,0b5h,0a2h,0aah,006h,011h,09dh,001h,096h,004h,003h,084h,084h,084h,0c5h	; b2b1  ................
	defb 0b5h,0a5h,001h,080h,004h,095h,082h,001h,09dh,00ah,006h,009h,092h,082h,002h,006h	; b2c1  ................
	defb 008h,092h,082h,082h,09dh,002h,006h,008h,095h,082h,09dh,002h,002h,004h,01dh,014h	; b2d1  ................
	defb 084h,084h,0c2h,0cah,006h,007h,092h,082h,002h,084h,0c2h,0cah,0b2h,0bah,0a5h,080h	; b2e1  ................
	defb 095h,082h,09dh,002h,004h,01eh,050h,084h,0c5h,0b2h,0bah,0a2h,0aah,002h,084h,0c5h	; b2f1  ......P.........
	defb 0b5h,0a2h,0aah,080h,002h,004h,01dh,032h,006h,003h,0a5h,080h,080h,092h,082h,09dh	; b301  .......2........
	defb 002h,0c6h,0cah,006h,006h,095h,002h,004h,01eh,046h,0b6h,0b6h,0bah,002h,0a6h,0a6h	; b311  .........F......
	defb 0a6h,0aah,080h,092h,082h,09dh,002h,004h,01dh,03ch,001h,080h,005h,095h,002h,006h	; b321  .........<......
	defb 004h,092h,082h,002h,004h,01eh,064h,006h,004h,095h,082h,09dh,002h,006h,003h,092h	; b331  ......d.........
	defb 082h,002h,004h,01dh,050h,006h,003h,095h,082h,09dh,002h,002h,002h,004h,01ch,08ch	; b341  ....P...........
	defb 002h,080h,080h,092h,082h,002h,004h,01ch,078h,080h,080h,095h,082h,09dh,002h,080h	; b351  ........x.......
	defb 092h,082h,002h,003h,080h,095h,082h,001h,09dh,013h,006h,00ah,001h,082h,005h,002h	; b361  ................
	defb 004h,008h,050h,006h,009h,082h,082h,001h,094h,004h,082h,082h,002h,006h,00ah,097h	; b371  ..P.............
	defb 001h,085h,004h,095h,002h,006h,00ah,082h,001h,096h,004h,082h,002h,004h,008h,064h	; b381  ...............d
	defb 092h,082h,082h,09dh,001h,082h,004h,09dh,09dh,09dh,001h,082h,004h,09dh,09dh,002h	; b391  ................
	defb 004h,01ah,05ah,082h,082h,09dh,082h,082h,094h,094h,082h,082h,001h,09dh,006h,002h	; b3a1  ..Z.............
	defb 082h,09dh,09dh,082h,097h,085h,085h,095h,082h,082h,082h,006h,00fh,082h,082h,002h	; b3b1  ................
	defb 004h,008h,046h,09dh,006h,006h,092h,082h,082h,082h,094h,082h,09dh,09dh,082h,082h	; b3c1  ..F.............
	defb 094h,082h,002h,004h,01fh,032h,006h,004h,082h,096h,082h,082h,082h,091h,085h,095h	; b3d1  .....2..........
	defb 082h,09dh,082h,097h,085h,090h,082h,002h,09dh,082h,082h,09dh,082h,082h,09dh,082h	; b3e1  ................
	defb 097h,085h,006h,00dh,082h,082h,09dh,093h,085h,095h,082h,002h,004h,01bh,078h,082h	; b3f1  ..............x.
	defb 094h,082h,09dh,09dh,09dh,006h,00ah,092h,082h,082h,082h,094h,082h,09dh,096h,082h	; b401  ................
	defb 002h,097h,085h,095h,082h,006h,008h,082h,096h,082h,09dh,082h,097h,085h,095h,082h	; b411  ................
	defb 082h,082h,09dh,002h,004h,01fh,014h,082h,096h,082h,09dh,09dh,09dh,082h,094h,094h	; b421  ................
	defb 094h,082h,082h,09dh,082h,096h,082h,082h,09dh,082h,082h,082h,002h,09dh,082h,09dh	; b431  ................
	defb 082h,082h,082h,097h,085h,085h,085h,095h,082h,09dh,09dh,082h,082h,09dh,082h,082h	; b441  ................
	defb 094h,082h,082h,004h,01dh,06eh,09dh,09dh,082h,082h,094h,094h,082h,096h,096h,096h	; b451  .....n..........
	defb 082h,09dh,082h,082h,094h,082h,082h,082h,097h,085h,095h,002h,006h,003h,097h,085h	; b461  ................
	defb 085h,095h,082h,082h,082h,006h,00dh,097h,085h,095h,082h,082h,082h,096h,082h,002h	; b471  ................
	defb 004h,01fh,028h,006h,008h,09dh,09dh,09dh,006h,00fh,090h,082h,09dh,082h,082h,082h	; b481  ..(.............
	defb 09dh,006h,005h,092h,082h,09dh,09dh,082h,082h,09dh,082h,082h,093h,085h,095h,082h	; b491  ................
	defb 09dh,09dh,09dh,002h,004h,001h,014h,006h,003h,082h,096h,082h,09dh,09dh,082h,094h	; b4a1  ................
	defb 001h,082h,005h,096h,082h,002h,001h,09dh,004h,082h,082h,09dh,082h,097h,085h,090h	; b4b1  ................
	defb 094h,094h,001h,082h,004h,09dh,002h,004h,01fh,03ch,006h,004h,001h,09dh,004h,082h	; b4c1  .........<......
	defb 093h,085h,085h,085h,095h,082h,09dh,09dh,002h,006h,008h,09dh,082h,096h,096h,096h	; b4d1  ................
	defb 082h,002h,006h,00ah,001h,082h,004h,09dh,002h,001h,09dh,016h,002h,002h,004h,01ah	; b4e1  ................
	defb 028h,002h,002h,004h,001h,050h,002h,002h,002h,004h,001h,078h,002h,002h,004h,01bh	; b4f1  (....P.....x....
	defb 08ch,002h,002h,004h,01ch,032h,006h,010h,0d3h,0d6h,0d6h,0d4h,002h,004h,01bh,014h	; b501  .....2..........
	defb 0d3h,0d6h,0d6h,0d4h,006h,008h,094h,006h,00ch,094h,094h,09dh,09dh,0d5h,013h,033h	; b511  ...............3
	defb 0d5h,002h,0d5h,012h,032h,0d5h,006h,007h,091h,09ch,095h,09dh,097h,09ch,09ch,095h	; b521  ....2...........
	defb 09dh,0d5h,033h,033h,002h,0d5h,032h,032h,006h,006h,097h,09ch,006h,00bh,09dh,096h	; b531  ..33..22........
	defb 096h,09dh,09dh,0d1h,0d6h,0d6h,0d2h,002h,0d1h,0d6h,0d6h,0d2h,006h,008h,092h,09dh	; b541  ................
	defb 09dh,09dh,094h,001h,09dh,004h,094h,094h,09dh,002h,09dh,09dh,09dh,094h,09dh,09dh	; b551  ................
	defb 09dh,096h,09dh,09dh,09dh,097h,09ch,095h,09dh,09dh,097h,09ch,09ch,095h,002h,004h	; b561  ................
	defb 01ch,08ch,09dh,09dh,091h,09ch,095h,09dh,09dh,09dh,006h,00bh,09dh,096h,001h,09dh	; b571  ................
	defb 004h,096h,096h,09dh,002h,09dh,097h,09ch,092h,09dh,006h,00ch,09dh,006h,011h,09dh	; b581  ................
	defb 09dh,002h,09dh,09dh,096h,09dh,09dh,094h,094h,006h,00ah,094h,09dh,0d3h,0d6h,0d6h	; b591  ................
	defb 0d4h,09dh,09dh,094h,002h,001h,09dh,004h,091h,09ch,09ch,095h,09dh,097h,09ch,095h	; b5a1  ................
	defb 0d5h,012h,032h,0d5h,09dh,097h,09ch,095h,002h,004h,01fh,050h,006h,003h,097h,09ch	; b5b1  ..2........P....
	defb 09ch,092h,09dh,006h,00dh,032h,032h,0d5h,09dh,09dh,096h,09dh,002h,004h,01fh,064h	; b5c1  .....22........d
	defb 006h,003h,09dh,096h,096h,001h,09dh,004h,096h,09dh,0d1h,0d6h,0d6h,0d2h,09dh,09dh	; b5d1  ................
	defb 09dh,002h,09dh,09dh,082h,082h,09dh,09dh,082h,082h,001h,09dh,005h,001h,082h,009h	; b5e1  ................
	defb 004h,001h,014h,09dh,082h,082h,094h,082h,082h,094h,094h,082h,082h,09dh,09dh,082h	; b5f1  ................
	defb 082h,094h,082h,082h,001h,094h,004h,002h,082h,082h,097h,09ch,095h,097h,09ch,09ch	; b601  ................
	defb 090h,094h,082h,082h,082h,097h,09ch,090h,097h,0d3h,0d6h,0d6h,0d4h,095h,082h,094h	; b611  ................
	defb 094h,098h,094h,006h,008h,09ch,09ch,095h,082h,09dh,097h,09ch,09ch,098h,0d5h,010h	; b621  ................
	defb 030h,0d5h,002h,097h,0d3h,0d6h,0d6h,0d4h,098h,006h,00ah,090h,082h,082h,006h,012h	; b631  0...............
	defb 030h,030h,002h,097h,0d5h,010h,030h,0d5h,006h,00ah,09ch,090h,082h,082h,093h,09ch	; b641  00....0.........
	defb 098h,0d1h,0d6h,0d6h,0d2h,002h,004h,020h,03ch,097h,0d5h,030h,030h,0d5h,095h,093h	; b651  ....... <..00...
	defb 006h,00bh,09ch,090h,082h,082h,096h,082h,096h,096h,096h,098h,082h,097h,0d1h,0d6h	; b661  ................
	defb 0d6h,0d2h,095h,097h,006h,00ch,09ch,095h,082h,09dh,09dh,082h,082h,091h,09ch,095h	; b671  ................
	defb 082h,096h,098h,096h,096h,082h,082h,093h,006h,00dh,090h,082h,082h,09dh,082h,097h	; b681  ................
	defb 09ch,002h,004h,001h,078h,082h,097h,09ch,095h,082h,082h,082h,097h,006h,00dh,09ch	; b691  ....x...........
	defb 090h,082h,082h,082h,091h,002h,082h,082h,096h,082h,082h,082h,094h,006h,00eh,09ch	; b6a1  ................
	defb 090h,082h,097h,09ch,002h,004h,002h,028h,09dh,001h,082h,004h,097h,09ch,098h,09ch	; b6b1  .......(........
	defb 0d3h,0d6h,0d6h,0d4h,09ch,09ch,09ch,095h,002h,082h,082h,094h,094h,082h,082h,096h	; b6c1  ................
	defb 097h,09ch,0d5h,012h,032h,0d5h,002h,082h,097h,09ch,09ch,095h,082h,082h,006h,00ah	; b6d1  ....2...........
	defb 032h,032h,002h,004h,002h,050h,006h,005h,09dh,006h,009h,0d1h,0d6h,0d6h,0d2h,006h	; b6e1  22...P..........
	defb 014h,092h,082h,09dh,082h,096h,096h,082h,082h,082h,091h,001h,09ch,005h,006h,010h	; b6f1  ................
	defb 090h,082h,096h,096h,082h,002h,082h,082h,094h,082h,082h,094h,091h,09ch,09ch,0d3h	; b701  ................
	defb 0d6h,0d6h,0d4h,006h,010h,09ch,095h,082h,082h,082h,09dh,004h,002h,032h,094h,091h	; b711  .............2..
	defb 09ch,090h,091h,001h,09ch,004h,0d5h,012h,032h,0d5h,006h,011h,090h,094h,082h,082h	; b721  ........2.......
	defb 082h,001h,09ch,005h,006h,00ah,032h,032h,006h,011h,09ch,09ch,090h,094h,094h,004h	; b731  ......22........
	defb 002h,064h,006h,009h,0d1h,0d6h,0d6h,0d2h,006h,013h,09ch,09ch,09ch,0d3h,0d6h,0d6h	; b741  .d..............
	defb 0d4h,006h,009h,001h,09ch,004h,006h,012h,0d3h,0d6h,0d6h,0d4h,0d5h,011h,031h,0d5h	; b751  ..............1.
	defb 006h,012h,0d5h,011h,031h,0d5h,0d5h,031h,031h,006h,013h,031h,031h,002h,004h,001h	; b761  ....1..11..11...
	defb 050h,0d1h,0d6h,0d6h,0d2h,006h,012h,0d1h,0d6h,0d6h,0d2h,001h,09ch,016h,002h,004h	; b771  P...............
	defb 01ch,014h,002h,002h,002h,004h,01ch,08ch,002h,002h,004h,001h,032h,002h,004h,001h	; b781  ............2...
	defb 050h,002h,002h,004h,003h,064h,002h,002h,002h,004h,003h,078h,001h,0d6h,016h,0d3h	; b791  P....d.....x....
	defb 0d6h,0d6h,0d8h,0d6h,0d6h,0d4h,0d3h,0d4h,0d3h,0d6h,0d6h,0d4h,0d3h,0d4h,0d3h,0d6h	; b7a1  ................
	defb 0d6h,0d8h,0d6h,0d6h,0d4h,004h,001h,08ch,0d5h,010h,030h,0d5h,012h,032h,001h,0d5h	; b7b1  ..........0..2..
	defb 004h,013h,033h,001h,0d5h,004h,012h,032h,0d5h,010h,030h,0d5h,0d5h,030h,030h,0d5h	; b7c1  ..3....2..0..00.
	defb 032h,032h,0d5h,0d1h,0d9h,0d5h,033h,033h,0d5h,0dah,0d2h,0d5h,032h,032h,0d5h,030h	; b7d1  22....33....22.0
	defb 030h,002h,0dah,0d6h,0d6h,0d9h,0d3h,0d6h,0d7h,0d4h,0d5h,0d1h,0d6h,0d6h,0d2h,0d5h	; b7e1  0...............
	defb 0d3h,0d7h,0d6h,0d4h,0dah,0d6h,0d6h,0d9h,0d5h,012h,032h,0d5h,0d5h,010h,030h,0d5h	; b7f1  ..........2...0.
	defb 0dah,001h,0d6h,004h,0d9h,0d5h,010h,030h,0d5h,0d5h,012h,032h,0d5h,0d5h,032h,032h	; b801  .......0...2..22
	defb 0d5h,0d5h,030h,030h,0d5h,0d5h,0d3h,0d6h,0d6h,0d4h,0d5h,0d5h,030h,030h,0d5h,0d5h	; b811  ..00........00..
	defb 032h,032h,002h,0dah,0d6h,0d6h,0d9h,0dah,0d6h,0d6h,0d2h,0d5h,0d5h,011h,031h,0d5h	; b821  22............1.
	defb 0d5h,0d1h,0d6h,0d6h,0d9h,0dah,0d6h,0d6h,0d9h,006h,007h,0d4h,0d5h,0d5h,031h,031h	; b831  ..............11
	defb 0d5h,0d5h,0d3h,002h,0d5h,012h,032h,0d5h,0d5h,010h,030h,0d5h,0d5h,0d1h,0d6h,0d6h	; b841  ......2...0.....
	defb 0d2h,0d5h,0d5h,010h,030h,0d5h,0d5h,012h,032h,0d5h,0d5h,032h,032h,0d5h,0d5h,030h	; b851  ....0...2..22..0
	defb 030h,0d5h,0dah,001h,0d6h,004h,0d9h,0d5h,030h,030h,0d5h,0d5h,032h,032h,002h,0dah	; b861  0.......00..22..
	defb 0d6h,0d6h,0d9h,0d1h,0d6h,0d8h,0d2h,0d5h,0d3h,0d6h,0d6h,0d4h,0d5h,0d1h,0d8h,0d6h	; b871  ................
	defb 0d2h,0dah,0d6h,0d6h,0d9h,0d5h,010h,030h,0d5h,012h,032h,0d5h,0d3h,0d9h,0d5h,013h	; b881  .......0..2.....
	defb 033h,0d5h,0dah,0d4h,0d5h,012h,032h,0d5h,010h,030h,0d5h,0d5h,030h,030h,0d5h,032h	; b891  3.....2..0..00.2
	defb 032h,001h,0d5h,004h,033h,033h,001h,0d5h,004h,032h,032h,0d5h,030h,030h,002h,0d1h	; b8a1  2...33...22.00..
	defb 0d6h,0d6h,0d7h,0d6h,0d6h,0d2h,0d1h,0d2h,0d1h,0d6h,0d6h,0d2h,0d1h,0d2h,0d1h,0d6h	; b8b1  ................
	defb 0d6h,0d7h,0d6h,0d6h,0d2h,000h	; b8c1

; ----------------------------------------------------------------------
; DATOS tierra_dibujos: Donde estan los dibujos de cada tipo de tierra; el 1 y
;   el 3 comparten los suyos
;   0xb8c7..0xb8cf  (8 bytes)
DATA_tierra_dibujos:
	defw 0b8cfh,0b92fh,0ba2fh,0b92fh	; b8c7  -> DATA_tierra_dibujos_0 DATA_tierra_dibujos_1 DATA_tierra_dibujos_2 DATA_tierra_dibujos_1

; ----------------------------------------------------------------------
; DATOS tierra_dibujos_0: Tipo 0: tres dibujos de cuatro caracteres, primero
;   los dos de abajo
;   0xb8cf..0xb92f  (96 bytes)
DATA_tierra_dibujos_0:
	defb 0bfh,0bfh,09fh,09fh,08fh,0e3h,0e0h,0ffh,0f5h,0e9h,0f1h,0e9h,051h,0c7h,007h,0ffh,0ffh,0e0h,0e3h,08fh,09fh,09fh,0bfh,0bfh,0ffh,007h,0c7h,0f1h,0f9h,0f9h,0f5h,0f9h	; b8cf  ............Q...................
	defb 0bch,0beh,09fh,09fh,08fh,0e3h,0e0h,0ffh,035h,069h,0f1h,0e9h,051h,0c7h,007h,0ffh,0ffh,0e0h,0e3h,08fh,09fh,09fh,0beh,0bch,0ffh,007h,0c7h,0f1h,0f9h,0f9h,075h,039h	; b8ef  ........5i..Q.................u9
	defb 0b8h,0b8h,09ch,09fh,08fh,0e3h,0e0h,0ffh,015h,009h,031h,0e9h,051h,0c7h,007h,0ffh,0ffh,0e0h,0e3h,08fh,09fh,09ch,0b8h,0b8h,0ffh,007h,0c7h,0f1h,0f9h,039h,015h,019h	; b90f  ..........1.Q................9..

; ----------------------------------------------------------------------
; DATOS tierra_dibujos_1: Tipos 1 y 3: los ocho rumbos de la torreta
;   0xb92f..0xba2f  (256 bytes)
DATA_tierra_dibujos_1:
	defb 0aah,095h,080h,0fbh,04ch,04fh,038h,00fh,095h,055h,00dh,0dfh,032h,0f2h,01ch,0f0h,00fh,038h,04fh,04ch,0fbh,080h,0aah,0bfh,0f0h,01ch,0f2h,032h,0dfh,00dh,095h,0d5h	; b92f  ....LO8..U..2....8OL.......2....
	defb 0a5h,0aah,0b5h,0fah,04ch,04fh,038h,00fh,0d5h,0b5h,06dh,0dfh,032h,0f2h,01ch,0f0h,00fh,030h,045h,04ah,09dh,0aeh,097h,0abh,0f0h,01ch,0f2h,032h,05fh,0adh,055h,0a5h	; b94f  ....LO8...m.2....0EJ.......2_.U.
	defb 0a9h,0aah,0b0h,0fbh,04ch,04fh,038h,00fh,0d5h,095h,00dh,0dfh,032h,0f2h,01ch,0f0h,00fh,038h,049h,04ah,0f9h,0b2h,0a9h,0aah,0f0h,01ch,0d2h,092h,0dfh,08dh,0d5h,095h	; b96f  ....LO8.....2....8IJ............
	defb 0abh,0adh,0b6h,0fbh,04ch,04fh,038h,00fh,0a5h,055h,0adh,05fh,032h,0f2h,01ch,0f0h,00fh,038h,04fh,04ch,0fah,0b5h,0aah,0a5h,0f0h,01ch,0a2h,052h,0bbh,075h,0e9h,0d5h	; b98f  ....LO8..U._2....8OL.......R.u..
	defb 0abh,0aah,0b0h,0fbh,04ch,04fh,038h,00fh,0fdh,0a9h,001h,0dfh,032h,0f2h,01ch,0f0h,00fh,038h,04fh,04ch,0fbh,0b0h,0a9h,0aah,0f0h,01ch,0f2h,032h,0dfh,001h,055h,0a9h	; b9af  ....LO8.....2....8OL.......2..U.
	defb 0a5h,0aah,0b5h,0fah,04ch,04fh,038h,00fh,0d5h,0e9h,075h,0bbh,052h,0a2h,01ch,0f0h,00fh,038h,04fh,04ch,0fbh,0b6h,0adh,0abh,0f0h,01ch,0f2h,032h,05fh,0adh,055h,0a5h	; b9cf  ....LO8...u.R....8OL.......2_.U.
	defb 0abh,0a9h,0b3h,0f9h,04bh,049h,038h,00fh,095h,055h,08dh,05fh,092h,052h,01ch,0f0h,00fh,038h,04fh,04ch,0fbh,0b0h,0abh,0a9h,0f0h,01ch,0f2h,032h,0dfh,00dh,095h,055h	; b9ef  ....KI8..U._.R...8OL.......2...U
	defb 0abh,097h,0aeh,0ddh,04ah,045h,038h,00fh,0a5h,055h,0adh,05eh,032h,0f2h,01ch,0e0h,00fh,038h,04fh,04ch,0fah,0b5h,0aah,0a5h,0f0h,01ch,0f2h,032h,0dfh,06dh,0b5h,0d5h	; ba0f  ....JE8..U.^2....8OL.......2.m..

; ----------------------------------------------------------------------
; DATOS tierra_dibujos_2: Tipo 2: cinco dibujos
;   0xba2f..0xbacf  (160 bytes)
DATA_tierra_dibujos_2:
	defb 005h,004h,003h,000h,000h,000h,000h,000h,0a0h,020h,0c0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,003h,004h,005h,000h,000h,000h,000h,000h,0c0h,020h,0a0h	; ba2f  ......... .................... .
	defb 013h,011h,010h,010h,00fh,000h,000h,000h,048h,088h,008h,008h,0f0h,000h,000h,000h,000h,000h,000h,00fh,010h,010h,011h,013h,000h,000h,000h,0f0h,008h,008h,088h,048h	; ba4f  ........H......................H
	defb 087h,087h,083h,080h,080h,080h,080h,07fh,061h,061h,0c1h,001h,001h,001h,001h,0feh,07fh,080h,080h,080h,080h,083h,087h,087h,0feh,001h,001h,001h,001h,0c1h,0e1h,061h	; ba6f  ........aa.....................a
	defb 0b5h,0b5h,099h,081h,081h,081h,081h,07eh,0b5h,0b5h,099h,081h,081h,081h,081h,07eh,07eh,081h,081h,081h,081h,099h,0bdh,0b5h,07eh,081h,081h,081h,081h,099h,0bdh,0b5h	; ba8f  .......~.......~~.......~.......
	defb 07eh,081h,099h,0bdh,0b5h,099h,081h,07eh,07eh,081h,099h,0bdh,0b5h,099h,081h,07eh,07eh,081h,099h,0bdh,0b5h,099h,081h,07eh,07eh,081h,099h,0bdh,0b5h,099h,081h,07eh	; baaf  ~......~~......~~......~~......~

; ----------------------------------------------------------------------
; DATOS escombros: Lo que queda de un objetivo destruido
;   0xbacf..0xbaef  (32 bytes)
DATA_escombros:
	defb 098h,084h,092h,092h,088h,023h,0e0h,0f9h,094h,001h,041h,008h,050h,0c5h,007h,0efh,0f8h,080h,083h,080h,098h,090h,00ah,000h,03fh,005h,044h,011h,009h,021h,084h,099h	; bacf  .....#....A.P...........?.D..!..

; ----------------------------------------------------------------------
; DATOS letras: Las 48 letras de 8x8: las cifras, seis trozos de marco
;   (0x3A-0x3F), el copyright en la @, de la A a la Z y cinco signos
;   0xbaef..0xbc6f  (384 bytes)

; ----------------------------------------------------------------------
; ===== LAS LETRAS Y EL TITULO =====
; ----------------------------------------------------------------------
DATA_letras:
	defb 038h,04ch,0c6h,0c6h,0c6h,064h,038h,000h	; baef  8L...d8.
	defb 018h,038h,018h,018h,018h,018h,07eh,000h	; baf7  .8....~.
	defb 07ch,0c6h,00eh,03ch,078h,0e0h,0feh,000h	; baff  |..<x...
	defb 07eh,00ch,018h,03ch,006h,0c6h,07ch,000h	; bb07  ~..<..|.
	defb 01ch,03ch,06ch,0cch,0feh,00ch,00ch,000h	; bb0f  .<l.....
	defb 0fch,0c0h,0fch,006h,006h,0c6h,07ch,000h	; bb17  ......|.
	defb 03ch,060h,0c0h,0fch,0c6h,0c6h,07ch,000h	; bb1f  <`....|.
	defb 0feh,0c6h,00ch,018h,030h,030h,030h,000h	; bb27  ....000.
	defb 078h,0c4h,0e4h,078h,09eh,086h,07ch,000h	; bb2f  x..x..|.
	defb 07ch,0c6h,0c6h,07eh,006h,00ch,078h,000h	; bb37  |..~..x.
	defb 000h,000h,000h,00fh,01fh,018h,018h,018h	; bb3f  ........
	defb 000h,000h,000h,0f0h,0f8h,018h,018h,018h	; bb47  ........
	defb 018h,018h,018h,01fh,00fh,000h,000h,000h	; bb4f  ........
	defb 018h,018h,018h,0f8h,0f0h,000h,000h,000h	; bb57  ........
	defb 000h,000h,000h,0ffh,0ffh,000h,000h,000h	; bb5f  ........
	defb 018h,018h,018h,018h,018h,018h,018h,018h	; bb67  ........
	defb 03ch,042h,099h,0a1h,0a1h,099h,042h,03ch	; bb6f  <B....B<
	defb 038h,06ch,0c6h,0c6h,0feh,0c6h,0c6h,000h	; bb77  8l......
	defb 0fch,0c6h,0c6h,0fch,0c6h,0c6h,0fch,000h	; bb7f  ........
	defb 03ch,066h,0c0h,0c0h,0c0h,066h,03ch,000h	; bb87  <f...f<.
	defb 0f8h,0cch,0c6h,0c6h,0c6h,0cch,0f8h,000h	; bb8f  ........
	defb 0feh,0c0h,0c0h,0fch,0c0h,0c0h,0feh,000h	; bb97  ........
	defb 0feh,0c0h,0c0h,0fch,0c0h,0c0h,0c0h,000h	; bb9f  ........
	defb 03eh,060h,0c0h,0ceh,0c6h,066h,03eh,000h	; bba7  >`...f>.
	defb 0c6h,0c6h,0c6h,0feh,0c6h,0c6h,0c6h,000h	; bbaf  ........
	defb 07eh,018h,018h,018h,018h,018h,07eh,000h	; bbb7  ~.....~.
	defb 006h,006h,006h,006h,006h,0c6h,07ch,000h	; bbbf  ......|.
	defb 0c6h,0cch,0d8h,0f0h,0f8h,0dch,0ceh,000h	; bbc7  ........
	defb 060h,060h,060h,060h,060h,060h,07eh,000h	; bbcf  ``````~.
	defb 0c6h,0eeh,0feh,0feh,0d6h,0c6h,0c6h,000h	; bbd7  ........
	defb 0c6h,0e6h,0f6h,0feh,0deh,0ceh,0c6h,000h	; bbdf  ........
	defb 07ch,0c6h,0c6h,0c6h,0c6h,0c6h,07ch,000h	; bbe7  |.....|.
	defb 0fch,0c6h,0c6h,0c6h,0fch,0c0h,0c0h,000h	; bbef  ........
	defb 07ch,0c6h,0c6h,0c6h,0deh,0cch,07ah,000h	; bbf7  |.....z.
	defb 0fch,0c6h,0c6h,0ceh,0f8h,0dch,0ceh,000h	; bbff  ........
	defb 078h,0cch,0c0h,07ch,006h,0c6h,07ch,000h	; bc07  x..|..|.
	defb 07eh,018h,018h,018h,018h,018h,018h,000h	; bc0f  ~.......
	defb 0c6h,0c6h,0c6h,0c6h,0c6h,0c6h,07ch,000h	; bc17  ......|.
	defb 0c6h,0c6h,0c6h,0eeh,07ch,038h,010h,000h	; bc1f  ....|8..
	defb 0c6h,0c6h,0d6h,0feh,0feh,0eeh,0c6h,000h	; bc27  ........
	defb 0c6h,0eeh,07ch,038h,07ch,0eeh,0c6h,000h	; bc2f  ..|8|...
	defb 066h,066h,066h,03ch,018h,018h,018h,000h	; bc37  fff<....
	defb 0feh,00eh,01ch,038h,070h,0e0h,0feh,000h	; bc3f  ...8p...
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; bc47  ........
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bc4f  ........
	defb 000h,000h,0ffh,07eh,03ch,018h,000h,000h	; bc57  ...~<...
	defb 03ch,07eh,0ffh,0ffh,0ffh,0ffh,07eh,03ch	; bc5f  <~....~<
	defb 010h,010h,0feh,07ch,038h,06ch,0c6h,000h	; bc67  ...|8l..

; ----------------------------------------------------------------------
; DATOS nave_pequena: La nave pequena de las vidas, cuatro caracteres
;   0xbc6f..0xbc8f  (32 bytes)
DATA_nave_pequena:
	defb 001h,003h,003h,016h,014h,01dh,015h,015h,080h,0c0h,0c0h,048h,028h,0b8h,0a8h,0a8h	; bc6f  ...........H(...
	defb 034h,077h,0f6h,0f5h,0fdh,0f8h,006h,006h,02ch,0eeh,06fh,0afh,0bfh,01fh,060h,060h	; bc7f  4w......,.o...``

; ----------------------------------------------------------------------
; DATOS titulo_patrones: Los caracteres del titulo, del 0x00 al 0x33. 0x4921
;   copia 32 bytes de mas
;   0xbc8f..0xbe2f  (416 bytes)
DATA_titulo_patrones:
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; bc8f  ........
	defb 018h,038h,018h,018h,018h,018h,07eh,000h	; bc97  .8....~.
	defb 07ch,0c6h,00eh,03ch,078h,0e0h,0feh,000h	; bc9f  |..<x...
	defb 078h,0c4h,0e4h,078h,09eh,086h,07ch,000h	; bca7  x..x..|.
	defb 07ch,0c6h,0c6h,07eh,006h,00ch,078h,000h	; bcaf  |..~..x.
	defb 000h,000h,000h,000h,000h,030h,030h,000h	; bcb7  .....00.
	defb 03ch,042h,099h,0a1h,0a1h,099h,042h,03ch	; bcbf  <B....B<
	defb 038h,06ch,0c6h,0c6h,0feh,0c6h,0c6h,000h	; bcc7  8l......
	defb 03ch,066h,0c0h,0c0h,0c0h,066h,03ch,000h	; bccf  <f...f<.
	defb 0f8h,0cch,0c6h,0c6h,0c6h,0cch,0f8h,000h	; bcd7  ........
	defb 0feh,0c0h,0c0h,0fch,0c0h,0c0h,0feh,000h	; bcdf  ........
	defb 03eh,060h,0c0h,0ceh,0c6h,066h,03eh,000h	; bce7  >`...f>.
	defb 0c6h,0c6h,0c6h,0feh,0c6h,0c6h,0c6h,000h	; bcef  ........
	defb 07eh,018h,018h,018h,018h,018h,07eh,000h	; bcf7  ~.....~.
	defb 060h,060h,060h,060h,060h,060h,07eh,000h	; bcff  ``````~.
	defb 0c6h,0eeh,0feh,0feh,0d6h,0c6h,0c6h,000h	; bd07  ........
	defb 0c6h,0e6h,0f6h,0feh,0deh,0ceh,0c6h,000h	; bd0f  ........
	defb 07ch,0c6h,0c6h,0c6h,0c6h,0c6h,07ch,000h	; bd17  |.....|.
	defb 0fch,0c6h,0c6h,0c6h,0fch,0c0h,0c0h,000h	; bd1f  ........
	defb 0fch,0c6h,0c6h,0ceh,0f8h,0dch,0ceh,000h	; bd27  ........
	defb 078h,0cch,0c0h,07ch,006h,0c6h,07ch,000h	; bd2f  x..|..|.
	defb 07eh,018h,018h,018h,018h,018h,018h,000h	; bd37  ~.......
	defb 0c6h,0c6h,0c6h,0eeh,07ch,038h,010h,000h	; bd3f  ....|8..
	defb 066h,066h,066h,03ch,018h,018h,018h,000h	; bd47  fff<....
	defb 003h,003h,003h,003h,003h,003h,003h,003h	; bd4f  ........
	defb 0f8h,0fch,00ch,00ch,00ch,00ch,00ch,00ch	; bd57  ........
	defb 07fh,07fh,003h,07fh,0ffh,0c3h,0ffh,07fh	; bd5f  ........
	defb 01fh,09fh,099h,099h,099h,099h,099h,099h	; bd67  ........
	defb 0f0h,0f9h,099h,099h,099h,099h,099h,098h	; bd6f  ........
	defb 0feh,0feh,080h,080h,080h,080h,0feh,0feh	; bd77  ........
	defb 03fh,07fh,060h,060h,060h,060h,07fh,03fh	; bd7f  ?.````.?
	defb 08fh,0cfh,0c1h,0c1h,0c1h,0c1h,0c1h,081h	; bd87  ........
	defb 0f0h,0f0h,080h,080h,080h,080h,080h,080h	; bd8f  ........
	defb 03ch,07eh,0f3h,0f3h,0ffh,0ffh,07eh,03ch	; bd97  <~....~<
	defb 0ffh,0ffh,0ffh,07fh,07fh,07fh,03fh,03fh	; bd9f  ......??
	defb 0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh	; bda7  ........
	defb 03fh,01fh,01fh,01fh,00fh,00fh,00fh,007h	; bdaf  ?.......
	defb 007h,007h,003h,003h,003h,001h,001h,001h	; bdb7  ........
	defb 0ffh,0ffh,0ffh,07fh,07fh,07fh,03fh,03fh	; bdbf  ......??
	defb 03fh,01fh,01fh,01fh,00fh,00fh,00fh,007h	; bdc7  ?.......
	defb 000h,000h,000h,080h,080h,080h,0c0h,0c0h	; bdcf  ........
	defb 0c0h,0e0h,0e0h,0e0h,0f0h,0f0h,0f0h,0f8h	; bdd7  ........
	defb 0f8h,0f8h,0fch,0fch,0fch,0feh,0feh,0feh	; bddf  ........
	defb 000h,000h,000h,080h,080h,080h,0c0h,0c0h	; bde7  ........
	defb 0c0h,0e0h,0e0h,0e0h,0f0h,0f0h,0f0h,0f8h	; bdef  ........
	defb 0f8h,0f8h,0fch,0fch,0fch,0feh,0feh,0feh	; bdf7  ........
	defb 007h,007h,003h,003h,003h,001h,001h,001h	; bdff  ........
	defb 0c0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0c0h	; be07  ........
	defb 0c0h,0c0h,080h,080h,080h,000h,000h,000h	; be0f  ........
	defb 00fh,00fh,00fh,01fh,01fh,01fh,03fh,03fh	; be17  ......??
	defb 03fh,01fh,01fh,01fh,00fh,00fh,00fh,007h	; be1f  ?.......
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; be27  ........

; ----------------------------------------------------------------------
; DATOS titulo_colores: Sus colores, comprimidos
;   0xbe2f..0xbe41  (18 bytes)
DATA_titulo_colores:
	defb 001h,0fch,0c0h,001h,08ch,048h,04ch,04ch,04fh,04fh,04fh,04ch,04ch,04ch,001h,01ch	; be2f  .....HLLOOOLLL..
	defb 090h,000h	; be3f

; ----------------------------------------------------------------------
; DATOS titulo_sprites: Los ocho sprites del titulo
;   0xbe41..0xbf41  (256 bytes)
DATA_titulo_sprites:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,006h,006h	; be41  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; be51  ................
	defb 006h,00fh,00fh,00fh,01fh,01fh,01fh,03fh,03fh,03fh,07fh,07fh,07fh,0ffh,0ffh,0ffh	; be61  .......???......
	defb 000h,000h,000h,000h,080h,080h,080h,0c0h,0c0h,0c0h,0e0h,0e0h,0e0h,0f0h,0f0h,0f0h	; be71  ................
	defb 00fh,00fh,00fh,007h,007h,007h,003h,003h,003h,001h,001h,001h,000h,000h,000h,000h	; be81  ................
	defb 0ffh,0ffh,0ffh,0feh,0feh,0feh,0fch,0fch,0fch,0f8h,0f8h,0f8h,0f0h,0f0h,0f0h,060h	; be91  ...............`
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bea1  ................
	defb 060h,060h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; beb1  ``..............
	defb 0ffh,0ffh,0ffh,07fh,07fh,07fh,03fh,03fh,03fh,01fh,01fh,01fh,00fh,00fh,00fh,007h	; bec1  ......???.......
	defb 0ffh,0ffh,0ffh,0feh,0feh,0feh,0fch,0fch,0fch,0f8h,0f8h,0f8h,0f0h,0f0h,0f0h,0e0h	; bed1  ................
	defb 007h,007h,003h,003h,003h,001h,001h,001h,000h,000h,000h,000h,000h,000h,000h,000h	; bee1  ................
	defb 0e0h,0e0h,0c0h,0c0h,0c0h,080h,080h,080h,000h,000h,000h,000h,000h,000h,000h,000h	; bef1  ................
	defb 007h,00fh,00fh,00fh,01fh,01fh,01fh,03fh,03fh,03fh,07fh,07fh,07fh,0ffh,0ffh,0ffh	; bf01  .......???......
	defb 0e0h,0f0h,0f0h,0f0h,0f8h,0f8h,0f8h,0fch,0fch,0fch,0feh,0feh,0feh,0ffh,0ffh,0ffh	; bf11  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,001h,003h,003h,003h,007h,007h	; bf21  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,080h,080h,080h,0c0h,0c0h,0c0h,0e0h,0e0h	; bf31  ................

; ----------------------------------------------------------------------
; DATOS titulo_fichas: Donde va cada uno: fila, columna, dibujo y color
;   0xbf41..0xbf61  (32 bytes)
DATA_titulo_fichas:
	defb 027h,040h,000h,008h	; bf41
	defb 037h,040h,004h,008h	; bf45
	defb 017h,050h,008h,008h	; bf49
	defb 027h,050h,00ch,008h	; bf4d
	defb 017h,080h,010h,008h	; bf51
	defb 027h,080h,014h,008h	; bf55
	defb 037h,090h,018h,008h	; bf59
	defb 027h,090h,01ch,008h	; bf5d

; ----------------------------------------------------------------------
; DATOS titulo_mapa: El rotulo XVM, 18 x 6 caracteres
;   0xbf61..0xbfcd  (108 bytes)
DATA_titulo_mapa:
	defb 022h,023h,028h,000h,000h,022h,023h,028h,000h,000h,000h,031h,023h,028h,031h,023h,028h,000h	; bf61  "#(.."#(...1#(1#(.
	defb 024h,023h,029h,000h,000h,024h,023h,029h,000h,000h,000h,032h,023h,029h,032h,023h,029h,000h	; bf73  $#)..$#)...2#)2#).
	defb 025h,023h,02ah,000h,000h,025h,023h,02ah,000h,000h,000h,025h,023h,02ah,025h,023h,02ah,000h	; bf85  %#*..%#*...%#*%#*.
	defb 000h,026h,023h,02bh,000h,000h,026h,023h,02bh,000h,000h,000h,026h,023h,02bh,026h,023h,02bh	; bf97  .&#+..&#+...&#+&#+
	defb 000h,027h,023h,02ch,000h,000h,027h,023h,02fh,000h,000h,000h,027h,023h,02ch,027h,023h,02ch	; bfa9  .'#,..'#/...'#,'#,
	defb 000h,02eh,023h,02dh,000h,000h,02eh,023h,030h,000h,000h,000h,02eh,023h,02dh,02eh,023h,02dh	; bfbb  ..#-...#0....#-.#-

; ----------------------------------------------------------------------
; DATOS creditos_1: La primera linea de los creditos, con las letras pequenas
;   del titulo
;   0xbfcd..0xbfde  (17 bytes)
DATA_creditos_1:
	defb 006h,000h,001h,004h,003h,004h,000h,010h,007h,00fh,008h,011h,000h,00eh,015h,009h	; bfcd  ................
	defb 005h	; bfdd

; ----------------------------------------------------------------------
; DATOS creditos_2: La segunda linea
;   0xbfde..0xbff1  (19 bytes)
DATA_creditos_2:
	defb 007h,00eh,00eh,000h,013h,00dh,00bh,00ch,015h,014h,000h,013h,00ah,014h,00ah,013h	; bfde  ................
	defb 016h,00ah,009h	; bfee

; ----------------------------------------------------------------------
; DATOS sobra: 15 bytes que nadie lee
;   0xbff1..0xc000  (15 bytes)
DATA_sobra:
	defb 0dfh,0dfh,03bh,006h,0e9h,03ch,075h,0cdh,0ach,00ah,0c0h,075h,0c8h,0e8h,069h	; bff1  ..;..<u....u..i
