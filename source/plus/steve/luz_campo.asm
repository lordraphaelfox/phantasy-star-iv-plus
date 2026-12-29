; Mapa vivo: a luz das lâmpadas, telas, lava e chamas que já estão no desenho, poeira nos passos e réstias de sol.
; Só lê o mapa e a posição do grupo.
	include	"plus/steve/luzes.asm"
	include	"plus/steve/vazio.asm"
	even

; Mapa novo: que blocos dele são só preto. Estraga tudo menos a3.
St_VzMapa:
	lea	(St_VzTab).l, a1
	movea.l	a1, a0
	move.w	#512/4, d0			; e St_VzTem
.zera:
	clr.l	(a0)+
	dbf	d0, .zera
	lea	(St_VzMapas).l, a0
	move.w	(Field_Map_Index).w, d1
.acha:
	move.w	(a0)+, d0
	bmi.s	.fim
	move.w	(a0)+, d2
	cmp.w	d1, d0
	beq.s	.este
	add.w	d2, d2
	adda.w	d2, a0
	bra.s	.acha
.este:
	st	(St_VzTem).l
	subq.w	#1, d2
.um:
	moveq	#0, d0
	move.b	(a0), d0
	andi.w	#$80, d0
	add.w	d0, d0
	move.b	1(a0), d0
	moveq	#3, d3
	and.b	(a0), d3
	move.b	d3, (a1,d0.w)
	addq.l	#2, a0
	dbf	d2, .um
.fim:
	rts

; Névoa e clima não aparecem no preto em volta das salas: volta o preto e, por cima, quem estiver com a cabeça nele.
St_PoeVazio:
	tst.b	(St_VzTem).l
	beq.w	.fim
	clr.l	(St_VzUlt).l
	move.w	(St_CamX).l, (St_VzCx).l
	move.w	(St_CamY).l, (St_VzCx+2).l
	lea	(St_VzTab).l, a2
	moveq	#0, d7				; <> 0: o plano B anda com o A, dá para saber o que há atrás do transparente
	move.w	(Camera_X_Pos_BG).w, d0
	add.w	(PlusW_DesvB).l, d0
	cmp.w	(St_CamX).l, d0
	bne.s	.sofrente
	move.w	(Camera_Y_Pos_BG).w, d0
	cmp.w	(St_CamY).l, d0
	bne.s	.sofrente
	move.b	(Map_Row_Size_BG).w, d0
	cmp.b	(Map_Row_Size_FG).w, d0
	bne.s	.sofrente
	moveq	#1, d7
.sofrente:
	move.w	(St_CamY).l, d6
	asr.w	#5, d6				; linha
	moveq	#8-1, d5
.linha:
	tst.w	d6
	bmi.w	.outralinha
	moveq	#0, d0
	move.b	(Map_Column_Size_FG).w, d0
	cmp.w	d0, d6
	bhi.w	.fim
	moveq	#0, d3
	move.b	(Map_Row_Size_FG).w, d3		; última coluna
	move.w	d3, d0
	addq.w	#1, d0
	mulu.w	d6, d0
	lea	(Map_Layout_FG).l, a0
	adda.l	d0, a0
	lea	(Map_Layout_BG).l, a1
	adda.l	d0, a1
	move.w	(St_CamX).l, d1
	subi.w	#40, d1
	asr.w	#5, d1				; coluna
	moveq	#14-1, d4
	moveq	#0, d2				; classe da faixa em curso | início << 16
.coluna:
	moveq	#0, d0
	cmp.w	d3, d1
	bhi.s	.tem				; fora do mapa
	move.b	(a0,d1.w), d0
	move.b	(a2,d0.w), d0
	beq.s	.tem
	cmpi.b	#3, d0
	beq.s	.tem				; preto alto tapa tudo; nos outros o plano B pode aparecer (Garuberk)
	tst.w	d7
	beq.s	.cheio
	move.b	(a1,d1.w), d0
	addi.w	#256, d0
	move.b	(a2,d0.w), d0
	andi.w	#$FF, d0
	beq.s	.tem
	moveq	#2, d0
	bra.s	.tem
.cheio:
	moveq	#0, d0
.tem:
	cmp.w	d2, d0
	beq.s	.segue
	bsr.s	.fecha
	move.w	d1, d2
	swap	d2
	move.w	d0, d2
.segue:
	addq.w	#1, d1
	dbf	d4, .coluna
	bsr.s	.fecha
.outralinha:
	addq.w	#1, d6
	dbf	d5, .linha
.fim:
	rts

; faixa da classe d2 até a coluna d1 - 1, na linha d6
.fecha:
	tst.w	d2
	beq.s	.fim
	movem.l	d0-d3/a0-a1, -(sp)
	move.l	d2, d0
	swap	d0				; coluna inicial
	sub.w	d0, d1
	lsl.w	#5, d1				; largura
	lsl.w	#5, d0
	sub.w	(St_VzCx).l, d0
	move.w	d6, d3
	lsl.w	#5, d3
	sub.w	(St_VzCx+2).l, d3
	move.l	(St_VzUlt).l, d2
	beq.s	.nova
	movea.l	d2, a1				; igual à de cima: só estica
	cmp.w	4(a1), d0
	bne.s	.nova
	cmp.w	8(a1), d1
	bne.s	.nova
	move.w	6(a1), d2
	add.w	10(a1), d2
	cmp.w	d2, d3
	bne.s	.nova
	addi.w	#32, 10(a1)
	addi.w	#32, 32+10(a1)
	bra.s	.pronta
.nova:
	move.l	a3, (St_VzUlt).l
	StCmd	StC_Recorte
	movem.w	d0-d1/d3, -(sp)
	move.w	d0, -32+4(a3)
	move.w	d3, -32+6(a3)
	move.w	d1, -32+8(a3)
	move.w	#32, -32+10(a3)
	StCmd	StC_VzPreto
	movem.w	(sp)+, d0-d1/d3
	move.w	d0, -32+4(a3)
	move.w	d3, -32+6(a3)
	move.w	d1, -32+8(a3)
	cmpi.w	#3, 8+2(sp)			; preto alto cobre os personagens
	beq.s	.pronta
	StCmd	StC_Camada
	move.w	#$24, -32+4(a3)
.pronta:
	movem.l	(sp)+, d0-d3/a0-a1
	rts
StC_VzPreto:	St_C $05,0,0,255
	dc.w	0, 0, 0, 32
	dc.l	$000000FF, $000000FF, 0, 0, 0

St_LzMaxQ	= 40				; halos por quadro

; Mapa novo: que blocos dele têm luz. Estraga tudo menos a3.
St_LzMapa:
	lea	(St_LzTab).l, a0
	moveq	#512/4-1, d0
.zera:
	clr.l	(a0)+
	dbf	d0, .zera
	clr.l	(St_LzLista).l
	lea	(St_PoTab).l, a0
	moveq	#St_PoN*2-1, d0
.po:
	clr.l	(a0)+
	dbf	d0, .po
	lea	(St_LzMapas).l, a0
	move.w	(Field_Map_Index).w, d1
.acha:
	move.w	(a0)+, d0
	bmi.s	.fim
	move.w	(a0)+, d2
	cmp.w	d1, d0
	beq.s	.este
	mulu.w	#6, d2
	adda.w	d2, a0
	bra.s	.acha
.este:
	move.l	a0, (St_LzLista).l
	lea	(St_LzTab).l, a1
	moveq	#0, d3
	subq.w	#1, d2
.um:
	addq.w	#1, d3				; 1.. = lugar na lista
	moveq	#0, d0
	move.b	(a0), d0
	andi.w	#$80, d0
	add.w	d0, d0
	move.b	1(a0), d0
	move.b	d3, (a1,d0.w)
	addq.l	#6, a0
	dbf	d2, .um
.fim:
	rts

; d5 = 0: a luz que clareia a penumbra (antes de APLICA LUZ); 1: os halos
St_LzPoe:
	tst.l	(St_LzLista).l
	beq.w	.fim
	tst.b	(Opc_Clima).l
	beq.w	.fim
	moveq	#St_LzMaxQ, d4
	move.w	(St_CamX).l, d0
	move.w	(St_CamY).l, d1
	moveq	#0, d6
	move.b	(Map_Row_Size_FG).w, d6
	moveq	#0, d7
	move.b	(Map_Column_Size_FG).w, d7
	lea	(Map_Layout_FG).l, a1
	lea	(St_LzTab).l, a2
	bsr.s	.plano
	move.w	(Camera_X_Pos_BG).w, d0
	add.w	(PlusW_DesvB).l, d0
	move.w	(Camera_Y_Pos_BG).w, d1
	moveq	#0, d6
	move.b	(Map_Row_Size_BG).w, d6
	moveq	#0, d7
	move.b	(Map_Column_Size_BG).w, d7
	lea	(Map_Layout_BG).l, a1
	lea	(St_LzTab+256).l, a2
.plano:
	movem.w	d0-d1/d6-d7, (St_LzCx).l	; câmera x, y; última coluna e linha do mapa
	asr.w	#5, d1
	subq.w	#1, d1				; uma linha acima e uma abaixo: o halo passa do bloco
	moveq	#9, d3
.linha:
	tst.w	d1
	bmi.w	.outralinha
	cmp.w	d7, d1
	bhi.w	.fim
	move.w	d6, d0
	addq.w	#1, d0
	mulu.w	d1, d0
	lea	(a1,d0.w), a4
	move.w	(St_LzCx).l, d0
	subi.w	#40+32, d0
	asr.w	#5, d0
	moveq	#14, d2
.coluna:
	cmp.w	d6, d0
	bhi.s	.outra				; fora do mapa (negativo também)
	moveq	#0, d7
	move.b	(a4,d0.w), d7
	move.b	(a2,d7.w), d7
	beq.s	.outra
	bsr.s	.luz
	tst.w	d4
	beq.w	.fim
.outra:
	addq.w	#1, d0
	dbf	d2, .coluna
	move.w	(St_LzCx+6).l, d7
.outralinha:
	addq.w	#1, d1
	dbf	d3, .linha
.fim:
	rts

; d7 = lugar na lista, d0 = coluna, d1 = linha
.luz:
	movem.l	d0-d3/d6-d7/a1, -(sp)
	subq.w	#1, d7
	mulu.w	#6, d7
	movea.l	(St_LzLista).l, a1
	adda.w	d7, a1
	lsl.w	#5, d0
	lsl.w	#5, d1
	moveq	#0, d2
	move.b	2(a1), d2
	add.w	d2, d0
	move.b	3(a1), d2
	add.w	d2, d1
	move.w	d0, d6				; semente do balanço: o lugar no mapa
	mulu.w	#37, d6
	move.w	d1, d7
	mulu.w	#59, d7
	add.w	d7, d6
	sub.w	(St_LzCx).l, d0
	sub.w	(St_LzCx+2).l, d1
	lsl.w	#4, d0
	lsl.w	#4, d1
	moveq	#0, d7
	move.b	(a1), d7
	andi.w	#$7F, d7
	lsl.w	#2, d7
	move.b	5(a1), (St_LzF).l
	move.b	4(a1), d2
	lsl.w	#2, d2
	lea	(St_LzCores).l, a1
	move.l	(a1,d2.w), d2			; RRGGBB00
	lea	(St_LzTipos).l, a1
	adda.w	d7, a1
	tst.w	d5
	bne.s	.halo
	moveq	#0, d3
	move.b	3(a1), d3
	beq.w	.volta
	StCmd	StC_Luz
	movem.w	d0-d1/d3, -32+4(a3)
	addi.w	#10*16, -32+6(a3)		; a luz cai no chão à frente da fonte, numa poça achatada
	move.w	#176, -32+14(a3)
	moveq	#0, d3
	move.b	(St_LzF).l, d3			; força já limitada pela cor mais clara em volta (arte/luzes.py)
	beq.w	.semluz
	cmpi.b	#50, 2(a1)
	bcs.s	.firme				; fogo, lava e cristal tremulam; tela e tubo ficam firmes
	lea	(St_Seno64).l, a0
	move.w	(St_Tempo+2).l, d7
	add.w	d7, d7
	add.w	d6, d7
	andi.w	#$3F, d7
	move.b	(a0,d7.w), d7
	ext.w	d7
	muls.w	d3, d7
	asr.l	#8, d7
	asr.w	#2, d7				; +-12%
	add.w	d7, d3
.firme:
	move.b	d3, d2
	move.l	d2, -32+10(a3)
	bra.s	.conta
.semluz:
	lea	-32(a3), a3
	bra.w	.volta
.halo:
	lea	(St_Seno64).l, a0
	move.w	(St_Tempo+2).l, d3
	add.w	d3, d3
	add.w	d6, d3
	andi.w	#$3F, d3
	move.b	(a0,d3.w), d3
	ext.w	d3
	move.w	(St_Tempo+2).l, d7
	mulu.w	#5, d7
	add.w	d6, d7
	lsr.w	#1, d7
	andi.w	#$3F, d7
	move.b	(a0,d7.w), d7
	ext.w	d7
	add.w	d7, d3				; duas ondas: não repete à vista
	moveq	#0, d7
	move.b	2(a1), d7
	muls.w	d7, d3
	asr.l	#8, d3
	moveq	#0, d7
	move.b	1(a1), d7
	add.w	d7, d3
	bpl.s	.pos
	moveq	#0, d3
.pos:
	StCmd	StC_Halo
	movem.w	d0-d1, -32+4(a3)
	move.w	d3, d0
	bsr.w	St_Alfa
	move.b	d0, -32+3(a3)
	moveq	#0, d0
	move.b	(a1), d0
	move.w	d0, -32+8(a3)
	move.w	d0, -32+10(a3)
	move.l	d2, -32+12(a3)
.conta:
	subq.w	#1, d4
.volta:
	movem.l	(sp)+, d0-d3/d6-d7/a1
	rts

; Poeira nos passos do líder (e atrás dos veículos): bolhas no chão que ficam no mapa, crescem e somem.
St_Poeira:
	tst.b	(Opc_Clima).l
	beq.w	.fim
	movea.l	(St_Amb).l, a1
	move.l	a1, d0
	subi.l	#St_AmbTab, d0
	divu.w	#ST_AMBTAM, d0
	add.w	d0, d0
	add.w	d0, d0
	lea	(St_PoCores).l, a0
	move.l	(a0,d0.w), d5
	beq.w	.fim				; dentro de casa e em metal não levanta
	cmpi.w	#VehicleID_Hydrofoil, (Vehicle_Index).w
	bne.s	.terra
	move.l	#$D8ECFF00, d5
.terra:
	move.w	(Character_1+$2C).w, d0
	subi.w	#$80-8, d0
	move.w	(Character_1+$2E).w, d1
	subi.w	#$80-28, d1
	add.w	(St_CamX).l, d0
	add.w	(St_CamY).l, d1
	move.w	d0, d2
	sub.w	(St_PoX).l, d2
	bpl.s	.dx
	neg.w	d2
.dx:
	move.w	d1, d3
	sub.w	(St_PoY).l, d3
	bpl.s	.dy
	neg.w	d3
.dy:
	add.w	d3, d2
	cmpi.w	#10, d2				; uma a cada 10 px andados
	bcs.s	.desenha
	cmpi.w	#48, d2
	movem.w	d0-d1, (St_PoX).l
	bcc.s	.desenha			; salto: chegou de outro lugar
	lea	(St_PoTab).l, a0
	move.w	(St_PoVez).l, d2
	addq.w	#8, d2
	cmpi.w	#St_PoN*8, d2
	bcs.s	.vez
	moveq	#0, d2
.vez:
	move.w	d2, (St_PoVez).l
	adda.w	d2, a0
	move.w	(SV_SORTE).l, d3
	andi.w	#7, d3
	add.w	d3, d0
	subq.w	#4, d0
	move.w	#1, (a0)+
	movem.w	d0-d1, (a0)
.desenha:
	lea	(St_PoTab).l, a1
	moveq	#St_PoN-1, d7
.bolha:
	move.w	(a1), d2
	beq.s	.outra
	addq.w	#1, (a1)
	cmpi.w	#28, d2
	bcs.s	.viva
	clr.w	(a1)
	bra.s	.outra
.viva:
	moveq	#28, d0
	sub.w	d2, d0
	mulu.w	#8, d0
	bsr.w	St_Alfa
	beq.s	.outra
	StCmd	StC_Halo
	clr.b	-32+2(a3)
	move.b	d0, -32+3(a3)
	move.w	2(a1), d0
	sub.w	(St_CamX).l, d0
	lsl.w	#4, d0
	move.w	d0, -32+4(a3)
	move.w	4(a1), d0
	sub.w	(St_CamY).l, d0
	lsl.w	#4, d0
	move.w	d2, d1
	lsl.w	#2, d1
	sub.w	d1, d0				; sobe devagar
	move.w	d0, -32+6(a3)
	lsr.w	#1, d2
	addq.w	#5, d2
	tst.w	(Vehicle_Index).w
	beq.s	.ape
	addq.w	#5, d2
.ape:
	move.w	d2, -32+8(a3)
	lsr.w	#1, d2
	addq.w	#1, d2
	move.w	d2, -32+10(a3)
	move.l	d5, -32+12(a3)
.outra:
	addq.l	#8, a1
	dbf	d7, .bolha
.fim:
	rts

; Sol entrando pelas frestas, nos lugares da lista
St_PoeRestias:
	tst.b	(Opc_Clima).l
	beq.s	.fim
	move.l	(St_Amb).l, d0
	subi.l	#St_AmbTab, d0
	divu.w	#ST_AMBTAM, d0
	lsl.w	#2, d0
	lea	(St_ReCores).l, a0
	move.l	(a0,d0.w), d2
	beq.s	.fim
	moveq	#0, d0
	move.b	d2, d0
	bsr.w	St_Alfa
	beq.s	.fim
	StCmd	StC_Restias
	move.b	d0, -32+3(a3)
	move.l	d2, -32+8(a3)
	move.l	(St_CamX).l, -32+12(a3)
	move.w	(St_Tempo+2).l, -32+16(a3)
.fim:
	rts

St_Seno64:
	dc.b	0, 12, 24, 36, 48, 59, 70, 80, 89, 97, 105, 111, 116, 121, 124, 126
	dc.b	127, 126, 124, 121, 116, 111, 105, 97, 89, 80, 70, 59, 48, 36, 24, 12
	dc.b	0, -12, -24, -36, -48, -59, -70, -80, -89, -97, -105, -111, -116, -121, -124, -126
	dc.b	-127, -126, -124, -121, -116, -111, -105, -97, -89, -80, -70, -59, -48, -36, -24, -12
StC_Halo:	St_C $21,0,1,255
	dc.l	0, 0, 0, 0, 0, 0, 0
StC_Restias:	St_C $22,0,1,255
	dc.w	-150, 210
	dc.l	0, 0
	dc.w	0, 250
	dc.l	0, 0, 0
