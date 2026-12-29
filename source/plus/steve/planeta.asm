; Mergulho ao carregar um jogo: o planeta inteiro visto do espaço, e a vista desce até o lugar do save na escala do jogo.
; O mapa já está montado e a música do lugar já toca; só o clarear da tela espera. Qualquer botão corta.
; Nas telas do mundo, o último quadro do mergulho é ponto a ponto a tela do jogo; dentro de cidade ou masmorra, desce na porta dela.

; Gancho no lugar de Pal_FadeIn, no fim de GameMode_LoadFieldMap.
St_Chegada:
	tst.b	(St_PlQuer).l
	beq.w	.nao
	clr.b	(St_PlQuer).l
	tst.b	(Opc_Planeta).l
	beq.w	.nao
	tst.b	(St_Desliga).l
	bne.w	.nao
	moveq	#0, d0
	move.b	(PCa_Mundo).l, d0
	beq.s	.ok				; ainda não saiu de Piata, onde a história começa
	subq.w	#1, d0
.ok:
	cmpi.w	#2, d0
	bhi.w	.nao
	movem.l	d1-d7/a0-a4, -(sp)
	move.w	(Field_Map_Index).w, d3
	cmpi.w	#2, d3
	bls.s	.nomundo
	move.w	#46*16+8, d1			; Piata (CpD_Lugares)
	move.w	#141*16+8, d2
	tst.b	(PCa_Mundo).l
	beq.s	.lugar
	move.w	(PCa_X).l, d1
	addq.w	#8, d1
	move.w	(PCa_Y).l, d2
	addq.w	#8, d2
	bra.s	.lugar
.nomundo:
	move.w	d3, d0
	move.w	(Camera_X_Pos_FG).w, d1
	add.w	(PlusW_DesvA).l, d1
	addi.w	#160, d1
	move.w	(Camera_Y_Pos_FG).w, d2
	addi.w	#112, d2
.lugar:
	move.w	d0, (St_PlMundo).l
	move.w	d1, (St_PlX).l
	move.w	d2, (St_PlY).l
	clr.w	(St_PlQ).l
	clr.w	(St_PlSome).l
	move.b	#1, (St_PlOn).l
	jsr	(VInt_Prepare).l
	jsr	(VDP_EnableDisplay).l
.laco:
	jsr	(VInt_Prepare).l
	move.w	(St_PlQ).l, d0
	cmpi.w	#Pl_QUADROS-1, d0
	bcc.s	.anda
	addq.w	#1, (St_PlQ).l
.anda:
	tst.w	(St_PlSome).l
	bne.s	.sumindo
	cmpi.w	#Pl_QUADROS-2, d0		; chegou: dissolve no jogo
	bcc.s	.sumindo
	cmpi.w	#10, d0
	bcs.s	.laco
	move.b	(Joypad_Pressed).w, d1
	or.b	(Plus_Pad6_Novo).l, d1
	beq.s	.laco
.sumindo:
	addi.w	#12, (St_PlSome).l
	cmpi.w	#256, (St_PlSome).l
	bcs.s	.laco
	clr.b	(St_PlOn).l
	clr.b	(Joypad_Pressed).w
	clr.b	(Field_Input_Buffer).w
	movem.l	(sp)+, d1-d7/a0-a4
	rts
.nao:
	jmp	(Pal_FadeIn).l

; A cena (St_Cena, com St_PlOn ligado). a3 = fim da lista.
St_PoePlaneta:
	move.w	(St_PlSome).l, d0
	beq.s	.semjogo
	bsr.w	St_Campo			; o jogo, por baixo
.semjogo:
	StCmd	StC_Planeta
	move.w	#255, d0
	sub.w	(St_PlSome).l, d0
	bpl.s	.alfa
	moveq	#0, d0
.alfa:
	move.b	d0, -32+3(a3)
	move.w	(St_PlMundo).l, d1
	move.w	d1, d0
	lsl.w	#4, d0
	lea	(St_PlTab).l, a1
	adda.w	d0, a1
	move.w	d1, d0
	add.w	d0, d0
	add.w	d0, d0
	lea	(Pl_Mundos).l, a0
	move.l	(a0,d0.w), -32+4(a3)
	move.l	(a1), -32+24(a3)		; ar e força da luz
	move.w	4(a1), -32+28(a3)		; nuvens e estrelas
	move.w	(St_Tempo+2).l, -32+30(a3)
	lea	(Pl_Caminho).l, a0
	move.w	(St_PlQ).l, d3
	move.w	d3, d0
	add.w	d0, d0
	add.w	d0, d0
	adda.w	d0, a0
	; raio
	move.w	(a0)+, d0
	mulu.w	6(a1), d0
	cmpi.w	#Pl_QUADROS-1, d3
	bcs.s	.raio
	move.l	8(a1), d0			; em cheio
.raio:
	move.l	d0, -32+16(a3)
	; o planeta gira até o lugar ficar de frente
	move.w	(a0), d1
	move.w	d1, d2
	mulu.w	12(a1), d1
	mulu.w	14(a1), d2
	moveq	#0, d0
	move.w	(St_PlX).l, d0
	swap	d0
	sub.l	d1, d0
	move.l	d0, -32+8(a3)
	moveq	#0, d0
	move.w	(St_PlY).l, d0
	swap	d0
	add.l	d2, d0
	move.l	d0, -32+12(a3)
	; entra do preto
	moveq	#24, d0
	sub.w	d3, d0
	bls.s	.fim
	mulu.w	#10, d0
	StCmd	StC_Veu
	move.b	d0, -32+15(a3)
	move.b	d0, -32+19(a3)
.fim:
	rts

; por mundo: ar RGB, força da luz; nuvens, estrelas; raio final, px; raio final 16.16; quanto gira em x e em y, px
St_PlTab:
	dc.b	$FF, $B0, $78, 235, 120, 34
	dc.w	1304
	dc.l	85445660
	dc.w	1500, 380
	dc.b	$88, $C8, $FF, 235, 150, 34
	dc.w	1304
	dc.l	85445660
	dc.w	1500, 380
	dc.b	$C8, $90, $FF, 235, 90, 60
	dc.w	652
	dc.l	42722830
	dc.w	750, 190

StC_Planeta:	St_C $20,0,0,255
	dc.l	0, 0, 0, 0
	dc.w	160*16, 112*16
	dc.l	0, 0
StC_Veu:	St_C $05,0,0,255
	dc.w	-40, 0, 400, 224
	dc.l	0, 0, 0, 0, 0

	include	"plus/steve/planeta_dados.asm"
