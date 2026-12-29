; Phantasy Star IV Plus: andar, diagonal, mapa, diário, curar, água.

; ---------------------------------------------------------------- RAM (PlusCampo_RAM+$20 a +$7F; só acesso .l)
PCa_RAM        = PlusCampo_RAM+$20
PCa_Mundo0     = PCa_RAM+0		; $20: Motavia explorada, 16x16 quadros de 256 px, um bit cada
PCa_Mundo1     = PCa_RAM+$20		; $20: Dezolis, idem
PCa_Mundo2     = PCa_RAM+$40		; 8: Rykros, 8x8 quadros de 256 px
PCa_Lugares    = PCa_RAM+$48		; 8: lugares visitados, um bit por nome de PlaceNames
PCa_Mundo      = PCa_RAM+$50		; byte: mundo em que o grupo esteve por último + 1 (0 = nenhum)
PCa_X          = PCa_RAM+$52		; word: posição nele
PCa_Y          = PCa_RAM+$54		; word
PLUSCAMPO_SAVE = $58			; tudo até aqui vai para o save
PCa_Rapido     = PCa_RAM+$58		; byte: índice de velocidade do passo em curso do líder (os seguidores usam o mesmo)
PCa_Pedido     = PCa_RAM+$59		; byte: mapa pedido no meio de um passo
PCa_AguaTempo  = PCa_RAM+$5A		; byte
PCa_AguaPasso  = PCa_RAM+$5B		; byte
PCa_Desc       = PCa_RAM+$5C		; word: descrição na tela (id), 0 = nenhuma
PCa_SetaBaixo  = PCa_RAM+$5E		; byte, bits 3, 5, 7 e 1: setas da tela Equipar que apontam para baixo; +$5F livre

; ================================================================ andar rápido e diagonal
; Velocidade do passo que começa agora (índice na tabela da base: 1 = 2 px por quadro, 2 = 4 px por quadro).
; Só o grupo, só com o jogador no controle (Game_Mode_Routine = 0) e só quando o jogo pede a velocidade normal.
; Segurando B (Cancel), que no campo só desligava o desvio das quinas, vale a velocidade original.
; Sai: d1.b = índice. Preserva o resto.
PlusC_Veloc:
	move.b	($FFFFECE0).w, d1
	tst.w	(Game_Mode_Routine).w
	bne.s	.fim
	cmpi.b	#1, d1
	bne.s	.fim
	cmpa.w	#$C180, a4
	bcc.s	.fim
	cmpa.w	#Field_Objects_Memory&$FFFF, a4
	bne.s	.segue
	bsr.s	PlusC_Rapido
	move.b	d1, (PCa_Rapido).l
.fim:
	rts
.segue:
	move.b	(PCa_Rapido).l, d1
	bne.s	.fim
	moveq	#1, d1
	rts

; Veículos: mesma regra (4 -> 8 px por quadro).
PlusC_VelocVeic:
	move.b	($FFFFECE0).w, d1
	tst.w	(Game_Mode_Routine).w
	bne.s	PlusC_Volta
	cmpi.b	#1, d1
	bne.s	PlusC_Volta
	cmpi.w	#VehicleID_Hydrofoil, (Vehicle_Index).w	; o Hydrofoil já anda a 8
	beq.s	PlusC_Volta
	add.b	(Opc_Andar).l, d1	; nos veículos A, B e C descem: não há botão de andar devagar
	rts
PlusC_Rapido:
	moveq	#1, d1
	tst.b	(Opc_Andar).l
	beq.s	PlusC_Volta
	btst	#ButtonCancel, (Joypad_Held).w
	bne.s	PlusC_Volta
	moveq	#2, d1
PlusC_Volta:
	rts

; Começo de FieldObj_Move, com o personagem parado. d0 = direção pedida.
; Sai com Z = 1 para seguir na base (d0 pode ter virado um eixo só) ou Z = 0 quando o passo já foi tratado aqui.
PlusC_Passo:
	tst.w	(Game_Mode_Routine).w
	bne.w	.base
	tst.b	(Opc_Diagonal).l
	beq.w	.base
	cmpa.w	#$C180, a4
	bcc.s	.base
	cmpa.w	#Field_Objects_Memory&$FFFF, a4
	beq.s	.lider
; Seguidor: se o lugar que o da frente deixou está nos dois eixos, vai na diagonal também.
	btst	#0, (Char_Move_Flags).w
	bne.w	.base
	move.w	d0, -(sp)
	moveq	#0, d0
	jsr	(loc_47698).l
	jsr	(loc_476E2).l
	bsr.w	PlusC_EhDiagonal
	bne.w	.segdiag
	move.w	(sp)+, d0
.base:
	moveq	#0, d1
	rts
.segdiag:
	addq.w	#2, sp
	bra.w	PlusC_PassoDiag

.lider:
	btst	#ButtonCancel, (Joypad_Held).w
	bne.w	.base
	btst	#0, (Tile_Coll_Run_Event_Flag).w
	bne.w	.base
	bsr.w	PlusC_EhDiagonal
	beq.w	.base
	bsr.w	PlusC_Bloqueios		; d2: bit 0 horizontal, 1 vertical, 2 diagonal; bits 4-6: tile especial
	move.w	d2, d1
	andi.w	#$77, d1
	beq.w	PlusC_PassoDiag		; tudo livre e sem porta nem evento
	btst	#0, d2
	bne.s	.semhoriz
	btst	#1, d2
	bne.s	.sohoriz
; Os dois eixos livres e a diagonal não: segue o eixo que não entra em porta, de preferência o horizontal.
	btst	#4, d2
	beq.s	.sohoriz
	btst	#5, d2
	bne.s	.sohoriz
.sovert:
	andi.w	#3, d0
	bra.w	.base
.semhoriz:
	btst	#1, d2
	beq.s	.sovert
; Canto fechado: para, virado para onde já estava ou para o lado.
	bsr.w	PlusC_Vira
	move.w	curr_x_pos(a4), dest_x_pos(a4)
	move.w	curr_y_pos(a4), dest_y_pos(a4)
	moveq	#0, d3
	move.l	d3, x_step_constant(a4)
	move.l	d3, y_step_constant(a4)
	move.b	d3, mappings_idx(a4)
	move.b	#1, mappings_duration(a4)
	bset	#6, render_flags(a4)
	moveq	#1, d1
	rts
.sohoriz:
	andi.w	#$C, d0
	bra.w	.base

; Z = 0 se d0 tem exatamente um sentido em cada eixo.
PlusC_EhDiagonal:
	move.w	d0, d1
	andi.w	#3, d1
	beq.s	.nao
	cmpi.w	#3, d1
	beq.s	.nao
	move.w	d0, d1
	andi.w	#$C, d1
	beq.s	.nao
	cmpi.w	#$C, d1
	beq.s	.nao
	moveq	#1, d1
	rts
.nao:
	moveq	#0, d1
	rts

; Passo diagonal de um tile (16 px em cada eixo, no tempo de um passo comum). d0 = direções.
PlusC_PassoDiag:
	bsr.w	PlusC_Veloc
	andi.w	#3, d1
	lsl.w	#7, d1
	lea	(loc_47AA8).l, a1
	lea	(a1,d1.w), a1
	move.w	d0, d2
	andi.w	#$C, d2
	lsl.w	#3, d2
	move.w	2(a1,d2.w), d3
	ext.l	d3
	asl.l	#8, d3
	move.l	d3, x_step_constant(a4)
	move.w	d0, d2
	andi.w	#3, d2
	lsl.w	#3, d2
	move.w	4(a1,d2.w), d4
	ext.l	d4
	asl.l	#8, d4
	move.l	d4, y_step_constant(a4)
	move.w	#$1000, x_step_duration(a4)
	move.w	#$1000, y_step_duration(a4)
	bsr.w	PlusC_Vira
	bset	#6, render_flags(a4)
	lea	$40(a4), a1
	cmpa.w	#$C180, a1
	bcc.s	.ultimo
	move.w	curr_x_pos(a4), dest_x_pos(a1)
	move.w	curr_y_pos(a4), dest_y_pos(a1)
.ultimo:
	cmpa.w	#Field_Objects_Memory&$FFFF, a4
	bne.s	.anda
	bsr.w	PlusC_Alvo
	move.w	d5, dest_x_pos(a4)
	move.w	d6, dest_y_pos(a4)
.anda:
	move.b	#3, ($FFFFECE5).w
	moveq	#1, d1
	rts

; Lado para onde olha na diagonal: fica como está se for um dos dois sentidos; senão, o horizontal.
PlusC_Vira:
	move.w	facing_dir(a4), d1
	lsr.w	#2, d1
	andi.w	#3, d1
	move.b	.bit(pc,d1.w), d1
	btst	d1, d0
	bne.s	.fim
	moveq	#8, d1			; direita
	btst	#3, d0
	bne.s	.poe
	moveq	#$C, d1			; esquerda
.poe:
	move.w	d1, facing_dir(a4)
.fim:
	rts
.bit:	dc.b	1, 0, 3, 2		; facing 0 baixo, 4 cima, 8 direita, $C esquerda -> bit do controle

; d5, d6 = posição do personagem um passo adiante na diagonal d0.
PlusC_Alvo:
	move.w	curr_x_pos(a4), d5
	move.w	curr_y_pos(a4), d6
	addi.w	#$10, d5
	btst	#3, d0
	bne.s	.y
	subi.w	#$20, d5
.y:
	addi.w	#$10, d6
	btst	#1, d0
	bne.s	.fim
	subi.w	#$20, d6
.fim:
	rts

PlusC_Viz:	dc.w	Tile_Collision_Right&$FFFF, Tile_Collision_Up_1&$FFFF, Tile_Collision_Top_Right_1&$FFFF
	dc.w	Tile_Collision_Right&$FFFF, Tile_Collision_Down&$FFFF, Tile_Collision_Bottom_Right&$FFFF
	dc.w	Tile_Collision_Left_1&$FFFF, Tile_Collision_Up_1&$FFFF, Tile_Collision_Top_Left_1&$FFFF
	dc.w	Tile_Collision_Left_1&$FFFF, Tile_Collision_Down&$FFFF, Tile_Collision_Bottom_Left&$FFFF
PlusC_Classe: dc.b	0, $80, $80, 0, 0, 0, 0, 0, 1, 1, 1, 1, $80, 0, 0, 0
	even

; O que há nos três tiles do passo diagonal d0. Sai: d2 bits 0/1/2 = horizontal/vertical/diagonal fechado, bits
; 4/5/6 = tile especial (troca de mapa, evento ou balcão). Preserva d0 e a4.
PlusC_Bloqueios:
	moveq	#0, d2
	moveq	#0, d3
	btst	#1, d0
	beq.s	.cima
	addq.w	#1, d3
.cima:
	btst	#2, d0
	beq.s	.direita
	addq.w	#2, d3
.direita:
	mulu.w	#6, d3			; 0 cima-direita, 1 baixo-direita, 2 cima-esquerda, 3 baixo-esquerda
	lea	PlusC_Viz(pc,d3.w), a1
	moveq	#0, d3
.tile:
	movea.w	(a1)+, a0
	move.b	(a0), d1
	andi.w	#$F, d1
	move.b	PlusC_Classe(pc,d1.w), d1
	beq.s	.prox
	bmi.s	.especial
	bset	d3, d2
	bra.s	.prox
.especial:
	addq.w	#4, d3
	bset	d3, d2
	subq.w	#4, d3
.prox:
	addq.w	#1, d3
	cmpi.w	#3, d3
	bne.s	.tile
; Pessoas e objetos do mapa (a base não confere isso no mapa do mundo nem quando $FFFFECF6 está ligada).
	move.w	(Field_Map_Index).w, d1
	andi.w	#$FFFE, d1
	beq.s	.fim
	tst.b	($FFFFECF6).w
	bne.s	.fim
	bsr.w	PlusC_Alvo
	lea	(Field_Obj_Secondary).w, a3
	moveq	#$33, d7
.obj:
	tst.w	(a3)
	beq.s	.proxobj
	btst	#3, 2(a3)
	beq.s	.proxobj
	move.w	$28(a3), d3		; posição onde o objeto vai parar
	lsr.w	#8, d3
	tst.w	$20(a3)
	bpl.s	.ox
	neg.w	d3
.ox:
	add.w	$30(a3), d3
	move.w	$2A(a3), d4
	lsr.w	#8, d4
	tst.w	$24(a3)
	bpl.s	.oy
	neg.w	d4
.oy:
	add.w	$34(a3), d4
	moveq	#0, d1			; bit 0: na coluna do alvo; bit 1: na linha do alvo
	cmp.w	d5, d3
	beq.s	.col
	cmp.w	curr_x_pos(a4), d3
	bne.s	.proxobj
	bra.s	.lin
.col:
	addq.w	#1, d1
.lin:
	cmp.w	d6, d4
	beq.s	.lin2
	cmp.w	curr_y_pos(a4), d4
	bne.s	.proxobj
	bra.s	.marca
.lin2:
	addq.w	#2, d1
.marca:
	tst.w	d1
	beq.s	.proxobj
	subq.w	#1, d1
	bset	d1, d2
.proxobj:
	lea	$40(a3), a3
	dbf	d7, .obj
.fim:
	rts

	include	"plus/campo_telas.asm"
	include	"plus/campo_menus.asm"
	include	"plus/campo_agua.asm"
