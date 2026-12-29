; Phantasy Star IV Plus: as duas ajudas de TP do menu de opcoes (v0.14). As duas vem desligadas.
;  Opc_ItemTP: item de cura (efeito $12: os tres mates e o Orvalho da Estrela) devolve TP = TP maximo x forca do item / HP maximo,
;              no campo, no "Curar: itens" e na batalha, mesmo com o HP cheio. Forca = "mental" + forca do InventoryData (48, 96, 320, 128).
;  Opc_TPRegen: 1, 2 ou 5% do TP maximo por casa andada (a pe ou de veiculo), so quem esta vivo; a fracao se acumula por heroi.
Tp_Acum		= $806B60		; 8 palavras: centesimos de TP de cada heroi

; a0 = ficha do alvo, d0.b = item. Preserva tudo.
Tp_Item:
	tst.b	(Opc_ItemTP).l
	beq.s	.fim
	movem.l	d0-d2/a1, -(sp)
	andi.w	#$FF, d0
	beq.s	.sai
	subq.w	#1, d0
	mulu.w	#$16, d0
	lea	(InventoryData).l, a1
	adda.l	d0, a1
	cmpi.b	#$12, (a1)
	bne.s	.sai
	btst	#StatusDead, status(a0)
	bne.s	.sai
	move.w	max_hp(a0), d2
	beq.s	.sai
	moveq	#0, d1
	move.b	1(a1), d1
	moveq	#0, d0
	move.b	3(a1), d0
	add.w	d0, d1
	mulu.w	max_tp(a0), d1
	divu.w	d2, d1
	bvs.s	.cheio
	add.w	curr_tp(a0), d1
	bcs.s	.cheio
	cmp.w	max_tp(a0), d1
	bls.s	.poe
.cheio:
	move.w	max_tp(a0), d1
.poe:
	move.w	d1, curr_tp(a0)
.sai:
	movem.l	(sp)+, d0-d2/a1
.fim:
	rts

; no lugar dos jsr (GetItemTechSkillEffect).l do uso de item no campo: um alvo (duas copias da rotina) e todos
Tp_ItemA:
	jsr	(GetItemTechSkillEffect).l
	movem.l	d0-d1/a0, -(sp)
	moveq	#0, d1
	move.b	(Window_Option_Index_4).w, d1
	bra.s	Tp_Casa
Tp_ItemB:
	jsr	(GetItemTechSkillEffect).l
	movem.l	d0-d1/a0, -(sp)
	moveq	#0, d1
	move.b	(Window_Option_Index_5).w, d1
	bra.s	Tp_Casa
Tp_ItemT:				; d7 = 4 - casa
	move.l	d7, -(sp)
	jsr	(GetItemTechSkillEffect).l
	move.l	(sp)+, d7
	movem.l	d0-d1/a0, -(sp)
	moveq	#4, d1
	sub.w	d7, d1
Tp_Casa:
	lea	(Current_Party_Slots).w, a0
	move.b	(a0,d1.w), d1
	bmi.s	.sai
	lsl.w	#7, d1
	lea	(Character_Stats).w, a0
	adda.w	d1, a0
	move.b	($FFFFE287).w, d0
	bsr.w	Tp_Item
.sai:
	movem.l	(sp)+, d0-d1/a0
	rts

; batalha: no lugar de move.w ($FFFF4146).l, d0 em Effect_DoItem (a4 = ficha do alvo)
Tp_Batalha:
	move.w	($FFFF4146).l, d0
	movem.l	d1/a0, -(sp)
	move.w	a4, d1
	subi.w	#Character_Stats&$FFFF, d1
	cmpi.w	#$400, d1		; 8 herois de $80
	bcc.s	.sai
	movea.l	a4, a0
	bsr.w	Tp_Item
.sai:
	movem.l	(sp)+, d1/a0
	rts

; uma casa andada: no lugar de addq.b #1,($FFFFECE2).w / andi.b #3,($FFFFECE2).w em DoCharStatsUpdate
Tp_Passo:
	addq.b	#1, ($FFFFECE2).w
	andi.b	#3, ($FFFFECE2).w
	movem.l	d0-d3/a0-a2, -(sp)
	moveq	#0, d3
	move.b	(Opc_TPRegen).l, d3
	beq.s	.sai
	move.b	.pct(pc,d3.w), d3
	lea	(Current_Party_Slots).w, a0
	moveq	#4, d2
.heroi:
	moveq	#0, d0
	move.b	(a0)+, d0
	bmi.s	.sai
	cmpi.w	#8, d0
	bcc.s	.prox
	lea	(Tp_Acum).l, a2
	adda.w	d0, a2
	adda.w	d0, a2
	lsl.w	#7, d0
	lea	(Character_Stats).w, a1
	adda.w	d0, a1
	btst	#StatusDead, status(a1)
	bne.s	.prox
	move.w	curr_tp(a1), d0
	cmp.w	max_tp(a1), d0
	bcs.s	.falta
	clr.w	(a2)
	bra.s	.prox
.falta:
	move.w	max_tp(a1), d1
	mulu.w	d3, d1
	add.w	(a2), d1		; menos de 100 + 999 x 5
	divu.w	#100, d1
	swap	d1
	move.w	d1, (a2)		; resto
	swap	d1
	add.w	d1, d0
	cmp.w	max_tp(a1), d0
	bls.s	.poe
	move.w	max_tp(a1), d0
.poe:
	move.w	d0, curr_tp(a1)
.prox:
	dbf	d2, .heroi
.sai:
	movem.l	(sp)+, d0-d3/a0-a2
	rts
.pct:	dc.b	0, 1, 2, 5
