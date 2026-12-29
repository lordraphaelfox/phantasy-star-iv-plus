; Névoa, clima e luz de cada lugar, no mapa e na batalha. Tabelas em ambientes.asm (arte/ambientes.py).
	include	"plus/steve/ambientes.asm"

; d0 = ambiente
St_UsaAmb:
	mulu.w	#ST_AMBTAM, d0
	addi.l	#St_AmbTab, d0
	move.l	d0, (St_Amb).l
	rts

St_AmbBatalha:
	moveq	#0, d0
	move.b	(PlusW_Fundo).l, d0
	bpl.s	.fundo
	moveq	#$1F, d0			; $FD, $FE: efeitos de chefe no plano B
.fundo:
	andi.w	#$1F, d0
	lea	(St_AmbFundos).l, a0
	move.b	(a0,d0.w), d0
	bsr.s	St_UsaAmb
	clr.l	(St_CamX).l
	move.l	#(84<<16)|210, (St_NevY0).l
	; segue: força

; Força = claridade da paleta sobre a da paleta cheia, para os efeitos sumirem junto com a tela, vezes a opção.
St_MedeForca:
	lea	(Palette_Table_Buffer).w, a0
	lea	(Palette_Table_Buffer_2).w, a1
	moveq	#0, d0
	moveq	#0, d1
	moveq	#31, d2
	move.w	#$0EE, d3
.cor:
	move.w	(a0), d4
	and.w	d3, d4
	add.w	d4, d0
	move.w	(a1), d4
	and.w	d3, d4
	add.w	d4, d1
	addq.l	#4, a0
	addq.l	#4, a1
	dbf	d2, .cor
	move.w	#256, d2
	tst.w	d1
	beq.s	.cheia
	cmp.w	d1, d0
	bcc.s	.cheia
	lsl.l	#8, d0
	divu.w	d1, d0
	move.w	d0, d2
.cheia:
	cmpi.b	#2, (Opc_Efeitos).l
	bne.s	.sutil
	move.w	d2, d0
	lsr.w	#1, d0
	add.w	d0, d2
.sutil:
	move.w	d2, (St_Forca).l
	rts

; d0 = alfa -> d0 x força, até 255. Z = nada a desenhar
St_Alfa:
	mulu.w	(St_Forca).l, d0
	lsr.l	#8, d0
	cmpi.w	#255, d0
	bls.s	.cabe
	move.w	#255, d0
.cabe:
	tst.w	d0
	rts

St_PoeNevoa:
	tst.b	(Opc_Clima).l
	beq.s	.fim
	movea.l	(St_Amb).l, a1
	move.w	4(a1), d0
	bsr.s	St_Alfa
	beq.s	.fim
	StCmd	StC_Nevoa
	move.b	7(a1), -32+2(a3)
	move.b	d0, -32+3(a3)
	move.l	(a1), d0
	lsl.l	#8, d0
	move.l	d0, -32+4(a3)
	move.w	(St_Tempo+2).l, d1
	move.w	8(a1), d0			; vento
	muls.w	d1, d0
	asr.l	#4, d0
	add.w	(St_CamX).l, d0
	move.w	d0, -32+8(a3)
	move.w	10(a1), d0
	muls.w	d1, d0
	asr.l	#4, d0
	add.w	(St_CamY).l, d0
	move.w	d0, -32+10(a3)
	move.w	12(a1), -32+12(a3)
	move.l	(St_NevY0).l, -32+14(a3)
	move.w	d1, -32+18(a3)
.fim:
	rts

St_PoeClima:
	tst.b	(Opc_Clima).l
	beq.s	.fim
	movea.l	(St_Amb).l, a1
	lea	14(a1), a0
	tst.b	(a0)
	beq.s	.semclima
	moveq	#0, d0
	move.b	3(a0), d0
	bsr.w	St_Alfa
	beq.s	.fim
	bsr.w	St_Cmd
	move.b	d0, -32+3(a3)
	move.l	(St_Tempo).l, -32+8(a3)
	move.l	(St_CamX).l, -32+12(a3)
.semclima:
	tst.w	14+32+6(a1)			; faíscas soltas
	beq.s	.fim
	move.w	(St_Tempo+2).l, d0
	andi.w	#$7F, d0
	bne.s	.fim
	move.w	(SV_SORTE).l, d0
	btst	#15, d0
	bne.s	.fim
	move.w	(SV_SORTE).l, d1
	andi.w	#$1FF, d0
	subi.w	#96, d0
	andi.w	#$7F, d1
	addi.w	#24, d1
	moveq	#4, d2
	bsr.w	St_NovaFaisca
.fim:
	rts

; Penumbra do lugar com uma luz macia no líder. d2, d3 = centro da luz, 1/16 px
St_PoeLuz:
	tst.b	(Opc_Clima).l
	beq.s	.fim
	movea.l	(St_Amb).l, a1
	move.l	14+32(a1), d1
	bne.s	.escuro
	tst.l	(St_LzLista).l			; lugar claro: só a luz das fontes do desenho, multiplicando a arte
	beq.s	.fim
	moveq	#0, d5
	bsr.w	St_LzPoe
	cmpi.w	#St_LzMaxQ, d4
	beq.s	.fim				; nenhuma na tela
	StCmd	StC_AplicaLuz
	move.l	#$FFFFFF00, -32+4(a3)
	rts
.escuro:
	StCmd	StC_Luz
	move.w	d2, -32+4(a3)
	move.w	d3, -32+6(a3)
	move.l	14+32+8(a1), d0			; cor da luz do grupo
	lsl.l	#8, d0
	st	d0				; força 255
	move.l	d0, -32+10(a3)
	move.l	d1, -(sp)
	moveq	#0, d5
	bsr.w	St_LzPoe
	move.l	(sp)+, d1
	StCmd	StC_AplicaLuz
	lsl.l	#8, d1
	move.l	d1, -32+4(a3)
.fim:
	rts

; Ar, luz e clima só dentro do mapa: o preto em volta das salas fica preto
St_Beira:
	cmpi.w	#2, (Field_Map_Index).w
	bcs.s	.fim				; os mundos dão a volta: não têm beira
	StCmd	StC_Recorte
	lea	-32+4(a3), a0
	moveq	#0, d0
	sub.w	(St_CamX).l, d0
	move.w	d0, (a0)+
	moveq	#0, d0
	sub.w	(St_CamY).l, d0
	move.w	d0, (a0)+
	moveq	#0, d0
	move.b	(Map_Row_Size_FG).w, d0
	addq.w	#1, d0
	lsl.w	#5, d0
	move.w	d0, (a0)+
	moveq	#0, d0
	move.b	(Map_Column_Size_FG).w, d0
	addq.w	#1, d0
	lsl.w	#5, d0
	move.w	d0, (a0)
.fim:
	rts

StC_Nevoa:	St_C $08,0,0,0
	dc.l	0, 0, 0, 0, 0, 0, 0
StC_Luz:	St_C $06,0,0,255
	dc.w	0, 0, 120
	dc.b	$60, $58, $48, 255
	dc.w	256
	dc.l	0, 0, 0, 0
StC_AplicaLuz:	St_C $07,0,0,255
	dc.l	0, 0, 0, 0, 0, 0, 0

	include	"plus/steve/campo.asm"
	include	"plus/steve/luz_campo.asm"
