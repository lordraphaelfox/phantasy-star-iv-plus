; Caixas de texto do jogo na batalha a pé (nome do golpe, número do dano ou da cura, mensagens).
;
; REGRA: caixa nunca apaga herói. O jogo escreve essas caixas no plano A nas linhas 15-20, por cima das costas do grupo, e
; guarda o que havia embaixo. Aqui, logo depois do envio do plano à VRAM, cada célula de caixa dessas linhas é escrita 6 linhas
; acima (fica acima das cabeças) e no lugar dela volta a das costas de quem está em casa (ou embaixo do inimigo que o golpeia).
; O buffer do jogo não muda: o jogo abre e fecha as janelas dele como sempre.
; Quem desenha: camera.asm (.solta de St_PoePlanoA, linhas 72-119 com a câmera do grupo). Quem mede: Vv_MedeParados.

Cx_LIN0	= $FFFF8480		; linha 9 do plano A
Cx_LIN15 = $FFFF8780

; Chamado no fim de DMA_PlaneA. Preserva tudo. Vale também com os menus do jogo (3 botões): só na rodada (PB_Fase 2).
Cx_Plano:
	ifdef CX_FORA
	rts
	endif
	move.b	#1, (Cx_Pend).l			; o plano vai de novo à VRAM: a lista tem de ir atrás dele
	movem.l	d0-d7/a0-a4, -(sp)
	cmpi.w	#$14, (Game_Mode_Index).w
	bne.w	.fora
	tst.w	(Vehicle_Index).w
	bne.w	.fora
	cmpi.b	#2, (PB_Fase).l
	bne.w	.fora
	move.w	(Battle_Routine).l, d0
	cmpi.w	#$18, d0
	beq.w	.fora
	cmpi.w	#$1A, d0
	beq.w	.fora
	; Mudou alguma coisa desde a última conta? Soma (em duas parcelas, sensível à ordem) das linhas 15-20, dos mapas das costas
	; e de onde está cada herói. Igual: a lista de antes continua valendo. O envio do plano é a cada quadro, e sem isto a conta
	; inteira custava 7 quadros/s com o jogo a 100% (medido em teste_wide_velocidade: 47 -> 37 nas lutas comuns).
	lea	(Cx_LIN15).l, a0
	moveq	#0, d0
	moveq	#0, d1
	moveq	#24-1, d2
.soma:
	rept	8
	add.l	(a0)+, d0
	add.l	d0, d1
	endm
	dbf	d2, .soma
	lea	($FFFF3000).l, a0
	moveq	#45-1, d2
.soma2:
	add.l	(a0)+, d0
	add.l	d0, d1
	add.l	(a0)+, d0
	add.l	d0, d1
	dbf	d2, .soma2
	lea	(Obj_Fighters).l, a0
	moveq	#4, d2
.soma3:
	add.w	(a0), d0
	add.w	fighter_x_pos(a0), d0
	add.l	d0, d1
	lea	$40(a0), a0
	dbf	d2, .soma3
	tst.b	(Cx_Vale).l
	beq.s	.mudou
	cmp.l	(Cx_Soma).l, d0
	bne.s	.mudou
	cmp.l	(Cx_Soma+4).l, d1
	bne.s	.mudou
	movem.l	(sp)+, d0-d7/a0-a4
	rts
.mudou:
	move.l	d0, (Cx_Soma).l
	move.l	d1, (Cx_Soma+4).l
	move.b	#1, (Cx_Vale).l
	; há caixa nas linhas do grupo? Amostra das linhas 15, 17, 19 e 20: toda caixa tem 2 linhas ou mais, pega uma delas.
	; (v0.15: a primeira versão copiava e comparava as 12 linhas a cada envio do plano e custava 12 quadros/s a 100%.)
	move.w	#$7FF, d2
	move.w	#St_CAIXA, d3
	lea	(Cx_LIN15).l, a0
	bsr.w	Cx_Amostra
	bcc.s	.tem
	lea	$80(a0), a0
	bsr.w	Cx_Amostra
	bcc.s	.tem
	lea	$80(a0), a0
	bsr.w	Cx_Amostra
	bcc.s	.tem
	bsr.w	Cx_Amostra
	bcs.w	.fim
.tem:
	; onde está cada herói com caixa por cima: em casa, ou na coluna em que o jogo pôs quem apanha (-1 = não precisa repor)
	moveq	#0, d7
	lea	(Cx_Her).l, a4
.heroi:
	move.w	#-1, (a4)
	move.w	d7, d0
	lsl.w	#6, d0
	lea	(Obj_Fighters).l, a3
	adda.w	d0, a3
	tst.w	(a3)
	ble.s	.outro
	move.w	d7, d0
	mulu.w	#$48, d0
	lea	($FFFF3000).l, a2
	adda.w	d0, a2
	tst.w	(a2)
	beq.s	.outro
	move.w	d7, d0
	add.w	d0, d0
	lea	(Cx_Col).l, a0
	move.w	(a0,d0.w), d3
	bsr.w	Cx_Casa
	bgt.s	.repoe
	beq.s	.outro				; em casa e sem caixa
	move.w	fighter_x_pos(a3), d3
	subi.w	#152, d3
	bmi.s	.outro
	asr.w	#3, d3
	cmpi.w	#64-6, d3
	bhi.s	.outro
	bsr.w	Cx_Casa
	ble.s	.outro
.repoe:
	move.w	d3, (a4)
.outro:
	addq.l	#2, a4
	addq.w	#1, d7
	cmpi.w	#5, d7
	bne.s	.heroi
	; lista do que muda em relação ao plano do jogo: (posição na VRAM, célula). Cx_Entrega escreve depois do DMA do plano.
	; Cada célula de caixa das linhas 15-20 sobe 6 linhas (fica acima das cabeças) e no lugar dela volta a das costas.
	move.w	#St_CAIXA, d3
	lea	(Cx_LIN15).l, a0
	lea	(Cx_Lista).l, a2
	moveq	#0, d5				; linha x 12, no mapa das costas
	moveq	#0, d6
.lin:
	moveq	#63, d4
.cel:
	move.w	(a0)+, d0
	and.w	d2, d0
	cmp.w	d3, d0
	dbcc	d4, .cel
	bcs.s	.fimlin
	move.w	a0, d1
	subi.w	#$4002, d1			; $FFFF8000 + n -> $4000 + n: comando de escrita na VRAM do plano A ($C000)
	move.w	d1, d7
	subi.w	#6*$80, d7
	move.w	d7, (a2)+
	move.w	-2(a0), (a2)+
	; a das costas
	move.w	d1, d7
	andi.w	#$7E, d7
	lsr.w	#1, d7				; coluna
	lea	($FFFF3000).l, a3
	lea	(Cx_XorM).l, a4
	lea	(Cx_Her).l, a1
.h:
	move.w	(a1)+, d0
	bmi.s	.hn
	neg.w	d0
	add.w	d7, d0
	cmpi.w	#6, d0
	bcc.s	.hn
	add.w	d0, d0
	add.w	d5, d0
	move.w	(a4,d0.w), d7			; com os atributos de agora (piscando)
	move.w	(a3,d0.w), d0
	eor.w	d7, d0
	bra.s	.poe
.hn:
	lea	$48(a3), a3
	lea	$48(a4), a4
	cmpa.l	#Cx_Her+10, a1
	bne.s	.h
	moveq	#0, d0
.poe:
	move.w	d1, (a2)+
	move.w	d0, (a2)+
	addq.w	#2, d6
	subq.w	#1, d4
	bpl.s	.cel
.fimlin:
	addi.w	#12, d5
	cmpi.w	#72, d5
	bne.s	.lin
	move.w	d6, (Cx_N).l
	movem.l	(sp)+, d0-d7/a0-a4
	rts
.fim:
	clr.w	(Cx_N).l
	movem.l	(sp)+, d0-d7/a0-a4
	rts
.fora:
	clr.w	(Cx_N).l
	clr.b	(Cx_Vale).l
	movem.l	(sp)+, d0-d7/a0-a4
	rts

; 64 células a partir de a0: C = 0 se alguma é de caixa. d2 = $7FF, d3 = St_CAIXA. Estraga d0, d1; a0 fica na linha seguinte se não achou
Cx_Amostra:
	moveq	#63, d1
.a:
	move.w	(a0)+, d0
	and.w	d2, d0
	cmp.w	d3, d0
	dbcc	d1, .a
	rts

; No V-int, depois da fila de DMA. Preserva tudo.
Cx_Entrega:
	ifdef CX_SEMENT
	rts
	endif
	tst.b	(Cx_Pend).l			; só depois de um envio do plano (o jogo manda a cada volta do laço, não a cada quadro)
	beq.s	.nada
	clr.b	(Cx_Pend).l
	tst.w	(Cx_N).l
	beq.s	.nada
	movem.l	d0-d1/a0/a5-a6, -(sp)
	lea	(VDP_Control_Port).l, a6
	lea	(VDP_Data_Port).l, a5
	lea	(Cx_Lista).l, a0
	move.w	(Cx_N).l, d1
	subq.w	#1, d1
.cel:
	move.w	(a0)+, (a6)
	move.w	#3, (a6)
	move.w	(a0)+, (a5)
	dbf	d1, .cel
	movem.l	(sp)+, d0-d1/a0/a5-a6
.nada:
	rts
Cx_Col:	dc.w	17, 11, 23, 5, 29		; colunas de Vv_Celulas

; a2 = mapa das costas, d3 = coluna -> d0 = caixas por cima (0 = inteiro, sem caixa), ou -1 se ele não está ali.
; Quem é curado ou apanha pisca: o jogo liga e desliga prioridade e paleta (bits $E000) das células dele, e não de todas de uma vez
; (medido: as 3 linhas de cima num quadro, as de baixo em outro). Por isso a comparação ignora esses bits, e o que difere fica guardado
; por célula em Cx_XorM (mesmo formato do mapa das costas); a célula tapada pela caixa leva o da linha dela (ou da linha de cima, se a
; linha inteira está tapada). Sem isto o herói piscando não era reconhecido e ficava sem pedaço enquanto a caixa estava aberta (v0.15).
; Estraga d1, d4, d5, d6, a0, a1
Cx_Casa:
	move.l	a4, -(sp)
	movea.l	a2, a4
	adda.l	#(Cx_XorM-$FF3000)&$FFFFFF, a4		; a2 = $FFFF3000 + n: os 24 bits de baixo dão Cx_XorM + n
	lea	(Cx_LIN15).l, a1
	adda.w	d3, a1
	adda.w	d3, a1
	movea.l	a2, a0
	moveq	#0, d0
	moveq	#0, d6
	moveq	#5, d5
.l:
	; o que a linha pisca: o da primeira célula dela que não é caixa
	moveq	#0, d4
.acha:
	move.w	(a1,d4.w), d1
	andi.w	#$7FF, d1
	cmpi.w	#St_CAIXA, d1
	bcc.s	.prox
	move.w	(a1,d4.w), d6
	move.w	(a0,d4.w), d1
	eor.w	d1, d6
	andi.w	#$E000, d6
	bra.s	.temlin
.prox:
	addq.w	#2, d4
	cmpi.w	#12, d4
	bne.s	.acha
.temlin:
	moveq	#5, d4
.c:
	move.w	(a1)+, d1
	move.w	d1, -(sp)
	andi.w	#$7FF, d1
	cmpi.w	#St_CAIXA, d1
	bcs.s	.dele
	addq.l	#2, sp				; (tirar da pilha com move mudaria as flags do cmpi)
	addq.l	#2, a0
	addq.w	#1, d0
	bra.s	.ok
.dele:
	move.w	(a0)+, d1
	eor.w	d1, (sp)
	move.w	(sp)+, d1			; o que difere do mapa
	andi.w	#$1FFF, d1
	bne.s	.ruim
.ok:
	move.w	d6, (a4)+
	dbf	d4, .c
	lea	$74(a1), a1
	dbf	d5, .l
	movea.l	(sp)+, a4
	tst.w	d0
	rts
.ruim:
	movea.l	(sp)+, a4
	moveq	#-1, d0
	rts
