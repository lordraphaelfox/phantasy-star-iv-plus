; Câmera por cima do ombro de quem atira (bumerangue ou arma de fogo na mão). O desenho de costas do jogo cresce à esquerda, os inimigos vêm
; ao encontro pela direita e o resto do grupo desce para trás das cartas. St_OmbP (0-256) mistura com a câmera normal, quadro a quadro.

Om_ESC		= 515		; tamanho de quem atira (v0.11.5: 15% maior; era 448)
Om_X		= 113		; (v0.11.5: a 1/3 da tela, era 60) onde ele fica na tela, px, menos meia margem do widescreen
Om_ALVOX	= 212		; onde fica o inimigo escolhido
Om_ESCUM	= 352		; escala dos inimigos com um alvo só
Om_ESCTODOS	= 296		; e com todos
Om_DESCE	= 90		; px que os outros descem

; d4 = quem ataca (1-5) -> d0.b <> 0 se a arma atira. Preserva o resto
St_ArmaAtira:
	movem.l	d1-d7/a0-a2, -(sp)
	move.w	d4, d0
	bsr.w	St_Lutador
	movea.l	a0, a1
	movea.l	stats_addr(a0), a2
	moveq	#0, d0
	move.b	right_hand(a2), d0
	jsr	(Battle_GetItemType).l
	tst.b	d0
	beq.s	.esquerda
	cmpi.b	#5, d0				; escudo
	bne.s	.vale
.esquerda:
	moveq	#0, d0
	move.b	left_hand(a2), d0
	jsr	(Battle_GetItemType).l
.vale:
	cmpi.b	#2, d0				; bumerangue
	beq.s	.sim
	cmpi.b	#4, d0				; arma de fogo em todos
	beq.s	.sim
	subq.b	#1, d0
	cmpi.b	#3, d0
	bcc.s	.nao
	move.w	fighter_id(a1), d0		; Demi e Wren só usam arma de fogo
	subq.w	#7, d0
	cmpi.w	#1, d0
	bls.s	.sim
.nao:
	moveq	#0, d0
	bra.s	.fim
.sim:
	moveq	#1, d0
.fim:
	movem.l	(sp)+, d1-d7/a0-a2
	tst.b	d0
	rts

; O jogo desenha quem atira embaixo do alvo, ou no meio quando é em todos: procura a arte dele na linha 19 do plano A -> d4 = x do meio, px.
; A figura tem 6 colunas, e até a célula vazia dela usa o primeiro tile.
St_OmbColuna:
	move.w	d7, -(sp)
	moveq	#0, d7
	move.b	(St_OmbCasa).l, d7
	bsr.w	Vv_Celulas
	move.w	(a0), d1
	move.w	#$7FF, d2
	and.w	d2, d1
	lea	($FFFF8980).l, a0
	moveq	#40-1, d0
.cel:
	move.w	(a0)+, d4
	and.w	d2, d4
	sub.w	d1, d4
	cmpi.w	#36, d4
	dbcs	d0, .cel
	bcc.s	.sumiu
	moveq	#39+3, d4
	sub.w	d0, d4
	lsl.w	#3, d4
	bra.s	.fim
.sumiu:					; o golpe acabou: Vv_PoeCostas o desenha na casa dele
	add.w	d7, d7
	lea	Vv_CasaX(pc), a0
	move.w	(a0,d7.w), d4
.fim:
	move.w	(sp)+, d7
	rts

; Depois das câmeras normais prontas (CamB, CamE, CamP)
St_Ombro:
	bsr.w	Mn_Ativo			; o menu tem a câmera dele
	beq.s	.semmenu
	clr.l	(St_MOmb).l
	clr.l	(St_MOmb+4).l
	clr.w	(St_OmbP).l
	rts
.semmenu:
	moveq	#0, d5				; alvo da mola: sai mais devagar do que entra
	tst.b	(St_Atira).l
	beq.w	.mola
	move.w	(Current_Actor_Index).l, d0
	subq.w	#1, d0
	cmpi.w	#8, (St_OmbP).l
	bcs.s	.nova
	cmp.b	(St_OmbCasa).l, d0
	bne.w	.mola				; outro atirador: o de antes sai primeiro
.nova:
	move.b	d0, (St_OmbCasa).l
	move.l	#256*256, d5
	; inimigos: onde e de que tamanho
	move.w	#Om_ESCTODOS, d1
	tst.b	(St_Todos).l
	bne.s	.altura
	move.w	#Om_ESCUM, d1
.altura:					; inimigo alto: só até onde a cabeça cabe
	move.w	(St_ZMax).l, d2
	addi.w	#256+16, d2
	cmp.w	d2, d1
	ble.s	.cabe
	move.w	d2, d1
.cabe:
	move.l	#20*256, d0
	tst.b	(St_Todos).l
	bne.s	.temalvo
	move.w	(St_OmbAlvo).l, d2
	muls.w	d1, d2
	move.l	#(Om_ALVOX-160)*256, d0
	sub.l	d2, d0
.temalvo:
	move.w	d1, (St_OmbEsc).l
	lea	(St_MOmbX).l, a0
	cmpi.w	#8, (St_OmbP).l
	bcc.s	.segue
	move.l	d0, (a0)
	clr.l	4(a0)
	bra.s	.mola
.segue:
	moveq	#5, d1
	bsr.w	St_Mola
.mola:
	lea	(St_MOmb).l, a0
	move.l	d5, d0
	moveq	#5, d1
	bsr.w	St_Mola
	move.l	(St_MOmb).l, d0
	asr.l	#8, d0
	bpl.s	.p1
	moveq	#0, d0
.p1:
	cmpi.w	#256, d0
	ble.s	.p2
	move.w	#256, d0
.p2:
	move.w	d0, (St_OmbP).l
	beq.w	.fim
	move.w	d0, d7
	move.l	(St_MTranco).l, d6
	asr.l	#8, d6
	bsr.w	St_OmbColuna
	move.w	d4, (St_OmbX).l
	subi.w	#160, d4
	move.w	#Om_ESC, d3
	add.w	d6, d3
	muls.w	d3, d4
	asr.l	#4, d4				; 1/16 px
	move.w	#(Om_X-160)*16, d1
	move.w	(SV_MARGEM).l, d0
	lsl.w	#3, d0
	sub.w	d0, d1
	sub.w	d4, d1
	move.w	#256, d2			; os pés continuam na linha 168
	sub.w	d3, d2
	lsl.w	#2, d2
	lea	(St_CamP).l, a1
	bsr.s	.mistura
	; inimigos e fundo
	move.l	(St_MOmbX).l, d4
	asr.l	#4, d4
	move.w	d4, d1
	moveq	#0, d2
	move.w	(St_OmbEsc).l, d3
	add.w	d6, d3
	lea	(St_CamE).l, a1
	bsr.s	.mistura
	move.w	d4, d1
	moveq	#0, d2
	move.w	(St_OmbEsc).l, d3
	add.w	d6, d3
	lea	(St_CamB).l, a1
	tst.b	(PlusW_Fundo).l
	bmi.s	.mistura			; chefe com parte do corpo no fundo: junto
	move.w	d1, d0
	asr.w	#2, d0
	sub.w	d0, d1
	subi.w	#256, d3
	mulu.w	#170, d3
	lsr.l	#8, d3
	addi.w	#256, d3
.mistura:	; a1 = câmera, d1-d3 = a do ombro, d7 = quanto
	move.w	(a1), d0
	sub.w	d0, d1
	muls.w	d7, d1
	asr.l	#8, d1
	add.w	d1, (a1)+
	move.w	(a1), d0
	sub.w	d0, d2
	muls.w	d7, d2
	asr.l	#8, d2
	add.w	d2, (a1)+
	move.w	(a1), d0
	sub.w	d0, d3
	muls.w	d7, d3
	asr.l	#8, d3
	add.w	d3, (a1)
.fim:
	rts

; O grupo do plano A com alguém ao ombro (d4 = máscara)
St_PoeOmbro:
	move.w	(St_OmbX).l, d5
	moveq	#-120, d1
	move.w	d5, d3
	subi.w	#24, d3
	bsr.s	.outros
	move.w	d5, d1
	addi.w	#24, d1
	move.w	#440, d3
	bsr.s	.outros
	; ele, com o que falta andar de uma coluna a outra
	moveq	#0, d0
	move.b	(St_OmbCasa).l, d0
	lsl.w	#3, d0
	lea	(St_MHer).l, a1
	move.l	(a1,d0.w), d0
	asr.l	#4, d0
	move.w	#256, d1
	sub.w	(St_OmbP).l, d1
	muls.w	d1, d0
	asr.l	#8, d0
	move.w	d5, d1
	subi.w	#24, d1
	moveq	#48, d3
	add.w	d1, d3
	bsr.w	St_FatiaGrupo
	bra.w	St_CaixaIgual
.outros:
	cmp.w	d1, d3
	ble.s	.nada
	move.l	a3, -(sp)
	moveq	#0, d0
	bsr.w	St_FatiaGrupo
	cmpa.l	(sp)+, a3
	beq.s	.nada
	bsr.s	St_OmbDesce
	add.w	d0, -32+22(a3)
	bsr.w	St_CaixaIgual
.nada:
	rts
St_OmbDesce:	; -> d0 = quanto os outros já desceram, 1/16 px
	move.w	(St_OmbP).l, d0
	add.w	d0, d0				; na ida somem logo; na volta só aparecem já pequenos
	add.w	d0, d0
	cmpi.w	#256, d0
	bls.s	.d1
	move.w	#256, d0
.d1:
	mulu.w	#Om_DESCE, d0
	lsr.l	#4, d0
	rts

; -> d5 = linha que separa os sprites dos inimigos (em cima) dos de quem atira. 120, a cabeca das costas. Na tecnica (v0.11.6) o brilho na mao
; de quem conjura atravessa essa linha e saia cortado ao meio: com um sprite assim perto da coluna dele, a linha sobe ate o topo do sprite,
; no maximo ate 96. Preserva o resto
St_OmbLinha:
	moveq	#120, d5
	bsr.w	St_MagiaLonge
	beq.s	.fim
	movem.l	d0-d3/d6/a0-a1, -(sp)
	lea	(Sprite_Table_Buffer).l, a1
	movea.l	a1, a0
	moveq	#80-1, d6
.um:
	move.w	(a0), d0
	subi.w	#128, d0			; y
	cmpi.w	#120, d0
	bge.s	.prox
	moveq	#3, d1
	and.b	2(a0), d1
	addq.w	#1, d1
	lsl.w	#3, d1
	add.w	d0, d1				; fim
	cmpi.w	#120, d1
	ble.s	.prox
	move.b	2(a0), d2
	lsr.w	#2, d2
	andi.w	#3, d2
	addq.w	#1, d2
	lsl.w	#2, d2				; meia largura
	add.w	6(a0), d2
	subi.w	#128, d2
	sub.w	(St_OmbX).l, d2
	bpl.s	.pos
	neg.w	d2
.pos:
	cmpi.w	#44, d2
	bhi.s	.prox
	cmp.w	d5, d0
	bge.s	.prox
	move.w	d0, d5
.prox:
	moveq	#0, d0
	move.b	3(a0), d0
	beq.s	.acabou
	lsl.w	#3, d0
	lea	(a1,d0.w), a0
	dbf	d6, .um
.acabou:
	cmpi.w	#96, d5
	bge.s	.ok
	moveq	#96, d5
.ok:
	movem.l	(sp)+, d0-d3/d6/a0-a1
.fim:
	rts

; Sprites com alguém ao ombro (d0 = máscara): em cima da linha 120 andam com os inimigos, embaixo com quem atira
St_PoeSprOmbro:
	ori.w	#$200, d0
	move.w	d0, d4
	StCmd	StC_Camada
	move.w	d4, -32+4(a3)
	bsr.w	St_OmbLinha
	move.b	d5, -32+29(a3)
	subq.b	#1, -32+29(a3)
	lea	(St_CamE).l, a1
	bsr.w	St_PoeCamera
	StCmd	StC_RecGrupo
	StCmd	StC_Camada
	move.w	d4, -32+4(a3)
	move.b	d5, -32+28(a3)
	lea	(St_CamP).l, a1
	bsr.w	St_PoeCamera
	StCmd	StC_RecTudo
	rts
