; Som do núcleo: chip limpo, vento do lugar e gritos do grupo. Os recursos ficam depois de $400000 (arte/gritos_escolhe.py).

St_Som:
	lea	(SV_SOM).l, a1
	move.b	(Opc_Som).l, d0
	addq.b	#1, d0
	cmp.b	(St_SomAnt).l, d0
	beq.w	.chip
	move.b	d0, (St_SomAnt).l
	lea	St_SomOrig(pc), a0
	cmpi.b	#2, d0
	bcs.s	.guarda
	lea	St_SomLimpo(pc), a0
	beq.s	.guarda
	lea	St_SomRem(pc), a0
.guarda:
	move.l	a0, (St_SomTab).l
	move.l	a0, (St_SomPtr).l
.poe:
	move.w	(a0)+, d0
	bmi.s	.chip
	move.w	(a0)+, (a1,d0.w)
	bra.s	.poe
.chip:
	btst	#0, (St_Tempo+3).l		; o resto, um quadro sim, outro não
	bne.s	.semefeito
	movea.l	(St_SomPtr).l, a0		; um registro por quadro, sempre: um savestate antigo traz os novos zerados
	move.w	(a0)+, d0
	bpl.s	.repoe
	movea.l	(St_SomTab).l, a0
	move.w	(a0)+, d0
.repoe:
	move.w	(a0)+, (a1,d0.w)
	move.l	a0, (St_SomPtr).l
	cmpi.b	#2, (Opc_Som).l
	bne.s	.semefeito
	lea	($FF5220).l, a0			; trilhas de efeito sonoro do driver: o canal delas fica seco e no centro
	moveq	#8, d2
	moveq	#0, d1
.trilha:
	tst.b	(a0)
	bpl.s	.parada
	move.b	1(a0), d0
	bmi.s	.parada				; PSG
	andi.w	#7, d0
	cmpi.w	#4, d0
	bcs.s	.canal
	subq.w	#1, d0
.canal:
	bset	d0, d1
.parada:
	lea	$30(a0), a0
	dbf	d2, .trilha
	move.w	d1, $3C(a1)
.semefeito:
	moveq	#0, d1
	tst.b	(Opc_Ambiente).l
	beq.s	.vento
	tst.l	(St_Amb).l
	bne.s	.lugar
	cmpi.w	#$14, (Game_Mode_Index).w
	bne.s	.campo
	bsr.w	St_AmbBatalha
	bra.s	.lugar
.campo:
	cmpi.w	#$C, (Game_Mode_Index).w
	bne.s	.vento
	tst.b	(PlusW_MapaA).l
	beq.s	.vento
	bsr.w	St_LugarCampo
.lugar:
	movea.l	(St_Amb).l, a0
	move.w	14+32+4(a0), d1
.vento:
	cmp.w	(St_VentoAnt).l, d1
	beq.s	.fim
	move.w	d1, (St_VentoAnt).l
	move.w	#90, (SV_AMB+4).l
	move.w	d1, (SV_AMB+2).l
.fim:
	rts

St_SomOrig:	; registro (a partir de $100), valor
	dc.w	$02, $100, $00, 0, $0A, 0, $18, 0, $08, $A0, -1
St_SomRem:				; remasterizado: o núcleo refaz cada voz do chip em ponto flutuante
	dc.w	$02, $118, $00, 2, $0A, $30, $12, 104, $14, 150, $16, $70, $18, 0, $08, $A0
	dc.w	$20, 128, $22, 100, $24, 156, $26, 112, $28, 144, $2A, 128
	dc.w	$2C, 96, $2E, 160, $30, 128, $34, 110, $36, 60, $38, 80, $3A, 48, -1
St_SomLimpo:
	dc.w	$02, $118, $00, 1, $0A, $38, $12, 104, $14, 150, $16, $70, $18, 28, $08, $A0
	dc.w	$20, 128, $22, 100, $24, 156, $26, 112, $28, 144, $2A, 128
	dc.w	$2C, 96, $2E, 160, $30, 128, $32, 128, -1

; Grito de alguém do grupo. d6 = lugar no grupo (0-4), d0 = x na tela, d1 = 0 ataque, 1 técnica, 2 dor, 3 queda. Preserva tudo.
St_Grito:
	movem.l	d0-d3/a0-a1, -(sp)
	tst.b	(Opc_Gritos).l
	beq.w	.fim
	tst.w	(Vehicle_Index).w		; no veículo quem luta é ele
	bne.w	.fim
	lea	(SV_VOZ).l, a1
	cmpi.w	#2, $1E(a1)			; dois de cada vez, no máximo
	bcc.w	.fim
	lea	(Current_Party_Slots).w, a0
	moveq	#0, d2
	move.b	(a0,d6.w), d2
	cmpi.w	#10, d2
	bhi.w	.fim
	mulu.w	#10, d2
	add.w	d1, d1
	lea	(St_GritoTab).l, a0
	adda.w	d1, a0
	moveq	#0, d1
	move.b	(a0)+, d1
	add.w	d1, d2				; primeiro grito deste tipo
	move.w	(SV_SORTE).l, d1
	andi.w	#$FF, d1
	moveq	#0, d3
	move.b	(a0), d3
	mulu.w	d3, d1
	lsr.w	#8, d1
	add.w	d2, d1
	cmp.w	(St_GritoQ).l, d1		; não repete o último: vai para o seguinte do mesmo tipo
	bne.s	.outro
	addq.w	#1, d1
	add.w	d2, d3
	cmp.w	d3, d1
	bcs.s	.outro
	move.w	d2, d1
.outro:
	move.w	d1, d2
	move.w	d2, (St_GritoQ).l
	lsl.w	#3, d2
	lea	(St_Vozes).l, a0
	adda.w	d2, a0
	move.l	(a0)+, (a1)
	move.l	(a0)+, d2
	beq.s	.fim
	move.l	d2, 4(a1)
	clr.l	8(a1)
	clr.l	$C(a1)
	move.w	#2, $10(a1)			; ADPCM
	move.w	#22050, $12(a1)
	move.w	#$90, $14(a1)
	subi.w	#160, d0
	asr.w	#2, d0
	addi.w	#128, d0
	move.w	d0, $16(a1)
	move.w	d0, $18(a1)
	addq.w	#1, (St_GritoN).l
.fim:
	movem.l	(sp)+, d0-d3/a0-a1
	rts
St_GritoTab:
	dc.b	0, 4, 4, 3, 7, 2, 9, 1		; primeiro e quantos: ataque, técnica, dor, queda

	include	"plus/steve/vozes.asm"
