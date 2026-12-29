; Phantasy Star IV Plus: acesso à SRAM. Fica na ROM baixa (incluído junto do InitSRAM): com a SRAM ligada em $200000, num cartucho
; de verdade a ROM acima de 2 MiB some, então quem mexe nela não pode morar lá. Interrupções fechadas a cada 32 palavras longas.
; Endereço sempre em bytes a partir do começo da SRAM (o byte N fica em $200001+2N).

; d0.w = endereço, d1.w = quantas palavras longas, a1 = destino na RAM (par)
Sram_Le:
	movem.l	d0-d3/a0-a1, -(sp)
	bsr.w	Sram_Ende
SramLe_Bloco:
	moveq	#31, d3
	move	sr, -(sp)
	ori	#$700, sr
	move.b	#1, (HW_Write_Mode).l
-
	movep.l	1(a0), d2
	move.l	d2, (a1)+
	addq.l	#8, a0
	subq.w	#1, d1
	dbeq	d3, -
	move.b	#0, (HW_Write_Mode).l
	move	(sp)+, sr
	tst.w	d1
	bne.s	SramLe_Bloco
	movem.l	(sp)+, d0-d3/a0-a1
	rts

; idem, a1 = origem na RAM (par)
Sram_Grava:
	movem.l	d0-d3/a0-a1, -(sp)
	bsr.w	Sram_Ende
SramGr_Bloco:
	moveq	#31, d3
	move	sr, -(sp)
	ori	#$700, sr
	move.b	#1, (HW_Write_Mode).l
-
	move.l	(a1)+, d2
	movep.l	d2, 1(a0)
	addq.l	#8, a0
	subq.w	#1, d1
	dbeq	d3, -
	move.b	#0, (HW_Write_Mode).l
	move	(sp)+, sr
	tst.w	d1
	bne.s	SramGr_Bloco
	movem.l	(sp)+, d0-d3/a0-a1
	rts

; d0.w = endereço, d1.b = valor
Sram_Byte:
	move.l	a0, -(sp)
	bsr.s	Sram_Ende
	move	sr, -(sp)
	ori	#$700, sr
	move.b	#1, (HW_Write_Mode).l
	move.b	d1, 1(a0)
	move.b	#0, (HW_Write_Mode).l
	move	(sp)+, sr
	movea.l	(sp)+, a0
	rts

; soma dos $A00 bytes a partir de d0.w (a mesma conta do jogo) -> d0.w
Sram_Soma:
	movem.l	d1-d4/a0, -(sp)
	bsr.s	Sram_Ende
	moveq	#0, d0
	moveq	#0, d2
	move.w	#$A00, d1
	addq.l	#1, a0
SramSo_Bloco:
	moveq	#127, d3
	move	sr, -(sp)
	ori	#$700, sr
	move.b	#1, (HW_Write_Mode).l
-
	move.b	(a0), d2
	add.w	d2, d0
	addq.l	#2, a0
	dbf	d3, -
	move.b	#0, (HW_Write_Mode).l
	move	(sp)+, sr
	subi.w	#128, d1
	bne.s	SramSo_Bloco
	movem.l	(sp)+, d1-d4/a0
	rts

Sram_Ende:				; a0 = $200000+2*d0; só a0 muda
	move.l	d0, -(sp)
	andi.l	#$7FFF, d0
	add.l	d0, d0
	addi.l	#SRAM_Start-1, d0
	movea.l	d0, a0
	move.l	(sp)+, d0
	rts
