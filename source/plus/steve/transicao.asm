; Transição para a batalha. O mapa é fotografado, a foto se desfaz e a batalha aparece embaixo já montada.
; Opc_Transicao: 0 = original, 1 estilhaço, 2 cortes, 3 redemoinho, 4 rajada.

; Gancho no começo de FieldRoutine_Battle2 (cobre 8 bytes: a leitura de Battle_Type e o primeiro desvio).
St_Battle2:
	move.b	(Opc_Transicao).l, d0
	bne.s	.nova
	move.b	(Battle_Type).w, d0
	bne.s	.resto
	jmp	(loc_58482).l
.resto:
	jmp	(FieldRoutine_Battle2+8).l
.nova:
	move.b	d0, (St_TrTipo).l
	addq.w	#1, (St_TrSerie).l
	clr.l	(St_TrP).l
	move.w	#$80, (St_TrVel).l
	move.b	#1, (St_Tr).l
	jsr	(VInt_Prepare).l	; lista com CAPTURA entregue
	jsr	(VInt_Prepare).l	; quadro desenhado e fotografado
	jsr	(VInt_Prepare).l
	move.b	#2, (St_Tr).l
	jmp	(loc_585C8).l

; Gancho no lugar do branco inicial (loc_6B20): na transição nova a paleta já é a da batalha. Preserva o que o laço usa.
St_Branco:
	tst.b	(St_Tr).l
	bne.s	.fim
	lea	(Palette_Table_Buffer).w, a0
	move.w	#$EEE, d0
	moveq	#$3F, d7
.cor:
	move.w	d0, (a0)+
	dbf	d7, .cor
.fim:
	rts

; Os inimigos estão no lugar (PlusZoom_FimEntrada).
St_AbreBatalha:
	move.b	#1, (St_Bat).l
	clr.w	(St_Ab).l
	tst.b	(Opc_Efeitos).l
	beq.s	.semclose
	move.w	#256, (St_Ab).l
.semclose:
	cmpi.b	#2, (St_Tr).l
	bne.s	.fim
	move.b	#3, (St_Tr).l
.fim:
	rts

; Todo V-int, também nos quadros em que o jogo está carregando. Os registradores já foram guardados.
St_VInt:
	move.b	(St_Tr).l, d0
	beq.w	.fim
	cmpi.b	#2, d0
	bcs.w	.fim
	; devagar enquanto carrega (só as primeiras rachaduras), depois acelera
	cmpi.b	#3, d0
	beq.s	.abrindo
	cmpi.w	#24, (St_TrP).l
	bcc.s	.anda
	bra.s	.soma
.abrindo:
	move.w	(St_TrVel).l, d1
	addi.w	#$60, d1
	cmpi.w	#$800, d1
	bcs.s	.vel
	move.w	#$800, d1
.vel:
	move.w	d1, (St_TrVel).l
.soma:
	moveq	#0, d1
	move.w	(St_TrVel).l, d1
	lsl.l	#8, d1
	add.l	d1, (St_TrP).l
	cmpi.w	#256, (St_TrP).l
	bcs.s	.anda
	clr.b	(St_Tr).l
.anda:
	cmpi.b	#2, d0
	bne.s	.fim
	tst.b	(St_Desliga).l
	bne.s	.fim
	lea	(St_ListaV).l, a3
	move.l	a3, (SV_LISTA).l
	bsr.w	St_PoeFoto
	StCmd	StC_Preto
	bsr.w	St_PoeTransicao
	move.w	#3, (SV_N).l
	move.w	d0, (SV_ENTREGA).l
	move.w	#1, (SV_CTRL).l
.fim:
	jmp	(JumpTo_UpdateSound).l

St_PoeFoto:
	StCmd	StC_Foto
	move.w	(St_TrSerie).l, -32+6(a3)
	rts
St_PoeTransicao:
	StCmd	StC_Trans
	move.b	(St_TrTipo).l, -32+4(a3)
	move.w	(St_TrP).l, -32+6(a3)
	move.w	(St_TrSerie).l, -32+8(a3)
	rts

StC_Preto:	St_C $01,0,0,255
	dc.l	0, 0, 0, 0, 0, 0, 0
StC_Foto:	St_C $0D,0,0,255
	dc.l	0, 0, 0, 0, 0, 0, 0
StC_Trans:	St_C $0F,0,0,255
	dc.b	1, 0
	dc.w	0, 0
	dc.w	0
	dc.l	0, 0, 0, 0, 0
