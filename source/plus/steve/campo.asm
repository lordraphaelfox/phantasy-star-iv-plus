; Mapa do campo: água, sombras, ambiente e luz.

St_Campo:
	tst.b	(Opc_Efeitos).l
	beq.w	.vdp
	tst.b	(Opm_Tela).l
	bne.w	.vdp
	tst.b	(Panel_Num).w
	bne.w	St_Paineis
	tst.b	(PlusW_MapaA).l
	beq.w	St_Faixas
	move.w	(Field_Map_Index).w, d0
	move.w	d0, d1
	addq.w	#1, d1
	cmp.w	(St_MapaCls).l, d1
	beq.s	.sabe
	move.w	d1, (St_MapaCls).l
	bsr.w	St_Classifica
	bsr.w	St_LzMapa
	bsr.w	St_VzMapa
.sabe:
	bsr.w	St_LugarCampo
	move.w	(Camera_X_Pos_FG).w, d0
	add.w	(PlusW_DesvA).l, d0
	move.w	d0, (St_CamX).l
	move.w	(Camera_Y_Pos_FG).w, (St_CamY).l
	move.l	#($FFC0<<16)|288, (St_NevY0).l
	bsr.w	St_MedeForca

	moveq	#4, d0
	bsr.w	St_Viva
	StCmd	StC_Camada			; chão: tudo que é baixo nos planos
	move.w	#$143, -32+4(a3)
	btst	#0, (St_TemCls).l
	beq.s	.semagua
	tst.b	(Opc_Agua).l
	beq.s	.semagua
	StCmd	StC_Agua
	move.l	(St_CamX).l, -32+26(a3)
	move.w	(St_Tempo+2).l, d0
	mulu.w	#700, d0
	move.w	d0, -32+16(a3)
	moveq	#110, d0
	bsr.w	St_Alfa
	beq.s	.semagua
	StCmd	StC_Reflexos
	move.b	d0, -32+3(a3)
	move.l	(St_CamX).l, -32+26(a3)
	move.w	(St_Tempo+2).l, -32+16(a3)
.semagua:
	bsr.w	St_PoeSombras
	bsr.w	St_Poeira
	StCmd	StC_Camada			; sprites e tudo que é alto
	move.w	#$BC, -32+4(a3)
	bsr.w	St_Beira
	bsr.w	St_PoeNevoa
	tst.b	(St_VzTem).l
	beq.s	.semvazio
	bsr.w	St_PoeRestias
	bsr.w	St_PoeClima
	bsr.w	St_PoeVazio
	bsr.w	St_Beira
.semvazio:
	move.w	(Character_1+$2C).w, d2
	subi.w	#$80-8, d2
	lsl.w	#4, d2
	move.w	(Character_1+$2E).w, d3
	subi.w	#$80-12, d3
	lsl.w	#4, d3
	bsr.w	St_PoeLuz
	moveq	#1, d5
	bsr.w	St_LzPoe
	tst.b	(St_VzTem).l
	bne.s	.jaclima
	bsr.w	St_PoeRestias
	bsr.w	St_PoeClima
.jaclima:
	clr.l	(St_CamE).l			; faíscas soltas: sem câmera
	move.w	#256, (St_CamE+4).l
	bsr.w	St_PoeFaiscas
	cmpi.w	#2, (Field_Map_Index).w
	bcs.s	.semrecorte
	StCmd	StC_Recorte
.semrecorte:
	StCmd	StC_Janelas
	StCmd	StC_JanTiles
	rts
.vdp:
	StCmd	StC_Vdp
	rts

; Tela de 320 px (título, viagem, créditos): o fundo (plano B) continua espelhado nas faixas laterais, sem emenda e sem o texto.
St_Faixas:
	StCmd	StC_Vdp
	tst.w	(Plus_Margem).l
	beq.s	.fim
	tst.b	(Opm_Tela).l
	bne.s	.fim
	tst.b	(Opc_Efeitos).l
	beq.s	.fim
	StCmd	StC_Recorte
	move.l	#$FFD80000, -32+4(a3)		; x = -40
	move.l	#(40<<16)|224, -32+8(a3)
	StCmd	StC_Espelho
	StCmd	StC_Recorte
	move.l	#320<<16, -32+4(a3)
	move.l	#(40<<16)|224, -32+8(a3)
	StCmd	StC_Espelho
	move.w	#320*16, -32+10(a3)
	StCmd	StC_Recorte
.fim:
	rts

; Cena com quadros. Cada quadro tem o desenho da frente no plano A (com a moldura) e o do fundo no B: o fundo passeia devagar
; atrás da frente, ampliado o bastante para nunca mostrar além da borda. Sombra atrás de cada quadro.
; Ambiente do mapa atual
St_LugarCampo:
	move.w	(Field_Map_Index).w, d0
	lea	(St_AmbMapas).l, a0
	move.b	(a0,d0.w), d1
	cmpi.w	#1, d0
	bne.s	.amb
	move.w	#EventFlag_SnowstormGone, d0
	jsr	(EventFlags_Test).l
	bne.s	.amb
	moveq	#3, d1				; Dezolis antes de acabar a nevasca
.amb:
	moveq	#0, d0
	move.b	d1, d0
	bra.w	St_UsaAmb

St_Paineis:
	StCmd	StC_Vdp
	move.w	#256, (St_Forca).l
	lea	(Panel_Tile_Backup_List).w, a2
	moveq	#0, d7
	move.b	(Panel_Num).w, d7
	cmpi.w	#8, d7
	bls.s	.cabe
	moveq	#8, d7
.cabe:
	subq.w	#1, d7
	moveq	#0, d6
.painel:
	moveq	#-1, d0
	move.w	(a2)+, d0
	movea.l	d0, a0
	move.w	(a0), d0
	movem.l	d6-d7/a2-a3, -(sp)
	jsr	(Panel_GetData).l
	movem.l	(sp)+, d6-d7/a2-a3
	movea.l	a0, a1
	; retângulo na tela
	moveq	#0, d2
	move.b	8(a1), d2
	lsl.w	#3, d2
	move.w	(Camera_X_Pos_FG).w, d0
	andi.w	#7, d0
	sub.w	d0, d2
	sub.w	(PlusW_DesvA).l, d2
	moveq	#0, d3
	move.b	9(a1), d3
	lsl.w	#3, d3
	move.w	(Camera_Y_Pos_FG).w, d0
	andi.w	#7, d0
	sub.w	d0, d3
	moveq	#0, d4
	move.b	6(a1), d4
	lsl.w	#3, d4
	moveq	#0, d5
	move.b	7(a1), d5
	lsl.w	#3, d5
	StCmd	StC_SombraQuadro
	movem.w	d2-d5, -32+4(a3)
	addq.w	#5, -32+4(a3)
	addq.w	#5, -32+6(a3)
	StCmd	StC_Recorte
	movem.w	d2-d5, -32+4(a3)
	StCmd	StC_Camada
	cmpi.w	#$FFFF, $14(a1)
	beq.s	.semfundo
	cmpi.w	#$FFFF, $A(a1)
	beq.s	.semfundo
	move.w	#$109, -32+4(a3)
	move.w	d4, d0
	lsr.w	#1, d0
	add.w	d2, d0
	lsl.w	#4, d0
	move.w	d0, -32+10(a3)
	move.w	d5, d0
	lsr.w	#1, d0
	add.w	d3, d0
	lsl.w	#4, d0
	move.w	d0, -32+12(a3)
	move.w	#$116, -32+14(a3)		; 1,086x: sobra 4% de cada lado
	move.w	#$116, -32+16(a3)
	move.w	(St_Tempo+2).l, d0
	lsl.w	#6, d0
	move.w	d6, d1
	mulu.w	#$5000, d1
	add.w	d1, d0				; cada quadro no seu passo
	move.w	d0, -(sp)
	move.w	d4, d1
	lsr.w	#1, d1				; 1/16 px: metade da largura = 3% dela
	bsr.w	St_Seno
	move.w	d0, -32+20(a3)
	move.w	(sp)+, d0
	addi.w	#$4000, d0
	move.w	d5, d1
	lsr.w	#1, d1
	bsr.w	St_Seno
	move.w	d0, -32+22(a3)
	StCmd	StC_Camada
	move.w	#$F6, -32+4(a3)
.semfundo:
	StCmd	StC_Recorte
	addq.w	#1, d6
	dbf	d7, .painel
	StCmd	StC_Janelas
	StCmd	StC_JanTiles
	rts

; Sombra embaixo de cada pessoa: sprite de 2 células de largura por 3 ou 4 de altura na lista do quadro.
St_PoeSombras:
	lea	(Sprite_Table_Buffer).w, a1
	moveq	#79, d7
	moveq	#23, d6
.sprite:
	move.w	(a1), d1
	beq.s	.fim
	move.b	2(a1), d2
	move.b	d2, d3
	andi.b	#$E, d2
	cmpi.b	#6, d2			; largura 2 (bits 2-3 = 01) e altura 3 ou 4 (bits 0-1 = 10 ou 11)
	bne.s	.proximo
	andi.w	#3, d3
	addq.w	#1, d3
	lsl.w	#3, d3
	add.w	d1, d3
	subi.w	#$80+3, d3
	move.w	6(a1), d1
	andi.w	#$1FF, d1
	subi.w	#$80-8, d1
	StCmd	StC_Sombra
	lsl.w	#4, d1
	move.w	d1, -32+4(a3)
	lsl.w	#4, d3
	move.w	d3, -32+6(a3)
	moveq	#110, d0
	bsr.w	St_Alfa
	move.b	d0, -32+3(a3)
	dbf	d6, .proximo
	bra.s	.fim
.proximo:
	tst.b	3(a1)
	beq.s	.fim
	addq.l	#8, a1
	dbf	d7, .sprite
.fim:
	rts

; Refeita a cada mapa desenhado (PlusW_ChunkInicialA zera St_MapaCls): antes de carregar, Chunk_Table ainda é do mapa anterior.
; Marca em St_Tab o que cada tile do mapa é: água (colisão 9, e só ela).
St_Classifica:
	lea	(St_Tab).l, a2
	movea.l	a2, a0
	move.w	#(2048+256)/4-1, d0
.zera:
	clr.l	(a0)+
	dbf	d0, .zera
	lea	(St_Usado).l, a1
	lea	(Map_Layout_FG).l, a0
	move.w	#$1FFF, d1
	moveq	#0, d0
.cita:
	move.b	(a0)+, d0
	st	(a1,d0.w)
	dbf	d1, .cita
	lea	(Chunk_Table).l, a0
	moveq	#0, d6
	moveq	#0, d5				; achou água?
.chunk:
	tst.b	(a1,d6.w)
	beq.s	.pula
	moveq	#3, d7				; quatro quartos: +0, +4, +$10, +$14
	movea.l	a0, a4
.quarto:
	moveq	#4, d4
	btst	#6, (a4)
	beq.s	.outra
	btst	#6, $A(a4)
	beq.s	.outra
	btst	#6, 2(a4)
	bne.s	.outra
	btst	#6, 8(a4)
	bne.s	.outra
	moveq	#1, d4
	moveq	#1, d5
.outra:
	move.w	#$7FF, d3
	move.w	(a4), d0
	and.w	d3, d0
	or.b	d4, (a2,d0.w)
	move.w	2(a4), d0
	and.w	d3, d0
	or.b	d4, (a2,d0.w)
	move.w	8(a4), d0
	and.w	d3, d0
	or.b	d4, (a2,d0.w)
	move.w	$A(a4), d0
	and.w	d3, d0
	or.b	d4, (a2,d0.w)
	addq.l	#4, a4
	btst	#0, d7
	bne.s	.lado
	addq.l	#8, a4
.lado:
	dbf	d7, .quarto
.pula:
	lea	32(a0), a0
	addq.w	#1, d6
	cmpi.w	#256, d6
	bcs.s	.chunk
	movea.l	a2, a0				; água que também aparece em terra não conta
	move.w	#2047, d0
.limpa:
	btst	#2, (a0)
	beq.s	.pura
	clr.b	(a0)
.pura:
	addq.l	#1, a0
	dbf	d0, .limpa
	move.b	d5, (St_TemCls).l
	rts

StC_Agua:	St_C $0B,8,0,255
	dc.w	-40, 0, 360, 224, 14, 22, 0, 0
	dc.l	St_Tab-$800000+$80000000
	dc.w	$100, 0, 0, 0
StC_Reflexos:	St_C $0C,8,1,0
	dc.w	-40, 0, 360, 224
	dc.b	150, 0
	dc.w	150, 0
	dc.b	190, 220
	dc.l	St_Tab-$800000+$80000000
	dc.w	$100, 0, 0, 0
StC_Sombra:	St_C $12,0,0,110
	dc.w	0, 0, 9, 4
	dc.l	0, 0, 0, 0, 0
StC_Recorte:	St_C $14,0,0,255
	dc.l	0, 0, 0, 0, 0, 0, 0
StC_SombraQuadro:	St_C $05,0,0,255
	dc.w	0, 0, 0, 0
	dc.l	$00000078, $00000078, 0, 0, 0
StC_Espelho:	St_C $02,16,0,255
	dc.w	$109, 0, $7FF, 0, 0, 256, 256, 0, 0, 0
	dc.l	0, 0

; Win_UpdateStatsElems: a0 = atributos de quem foi escolhido. START na lista de quem equipar chega aqui sem ninguém escolhido ainda; o valor
; é resto de outra tela, e um ímpar travava o jogo (defeito do original). Aí não há o que recalcular.
PlusF_QuemEquipa:
	lea	(Character_Stats).w, a0
	move.w	(Saved_Char_Stats_Offset).w, d0
	cmpi.w	#$580, d0
	bcc.s	.ninguem
	moveq	#$7F, d1
	and.w	d0, d1
	bne.s	.ninguem
	lea	(a0,d0.w), a0
	rts
.ninguem:
	addq.l	#4, sp
	rts
