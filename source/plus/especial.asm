; Phantasy Star IV Plus: menu do campo com "Especial" no lugar de Tecnica e Habilidade (v0.13).
; A entrada abre a lista de tecnicas; DIREITA na ultima pagina abre as habilidades do mesmo heroi por cima, ESQUERDA ou B volta.
; Heroi sem tecnica de campo (androides) vai direto para as habilidades.
Esp_Modo	= $806B54		; byte: 1 = habilidades abertas por cima das tecnicas, 2 = direto
Esp_Pag		= $806B56		; word: pagina das tecnicas para a volta

; no lugar dos dois lea de Win_MenuOptions -> a0 = texto das opcoes
Esp_MenuTexto:
	lea	Esp_Tx(pc), a0
	tst.b	(Current_Party_Slot_2).w
	bpl.s	.pega
	lea	Esp_Tx1(pc), a0
.pega:
	jmp	(Opc_Par).l
Esp_Tx:		dc.l	Esp_TxEN, Esp_TxPT, Esp_TxES
Esp_Tx1:	dc.l	Esp_TxEN1, Esp_TxPT1, Esp_TxES1
; letras da fonte das janelas: maiuscula = 1.., minuscula = $39..
Esp_TxEN:	dc.b	$67, $00, $09, $4C, $3D, $45, $FB, $FB, $67, $00, $13, $48, $3D, $3B, $41, $39, $44, $FB, $FB
		dc.b	$67, $00, $05, $49, $4D, $41, $48, $FB, $FB, $67, $00, $13, $4C, $39, $4C, $4D, $4B, $FB, $FB
		dc.b	$67, $00, $14, $39, $44, $43, $FB, $FB, $67, $00, $0D, $39, $3B, $4A, $47, $FE, $FE, $FE, $FE, $FE
Esp_TxEN1:	dc.b	$67, $00, $09, $4C, $3D, $45, $FB, $FB, $67, $00, $13, $48, $3D, $3B, $41, $39, $44, $FB, $FB
		dc.b	$67, $00, $05, $49, $4D, $41, $48, $FB, $FB, $67, $00, $13, $4C, $39, $4C, $4D, $4B, $FB, $FB
		dc.b	$67, $00, $0D, $4D, $45, $3A, $44, $3D, $FB, $FB, $67, $00, $0D, $39, $3B, $4A, $47, $FE, $FE, $FE
Esp_TxPT:	dc.b	$67, $00, $09, $4C, $3D, $45, $FB, $FB, $67, $00, $05, $4B, $48, $3D, $3B, $41, $39, $44, $FB
		dc.b	$FB, $67, $00, $05, $49, $4D, $41, $48, $39, $4A, $FB, $FB, $67, $00, $13, $4C, $39, $4C, $4D
		dc.b	$4B, $FB, $FB, $67, $00, $06, $39, $44, $39, $4A, $FB, $FB, $67, $00, $0D, $39, $3B, $4A, $47, $FE
Esp_TxPT1:	dc.b	$67, $00, $09, $4C, $3D, $45, $FB, $FB, $67, $00, $05, $4B, $48, $3D, $3B, $41, $39, $44, $FB
		dc.b	$FB, $67, $00, $05, $49, $4D, $41, $48, $39, $4A, $FB, $FB, $67, $00, $13, $4C, $39, $4C, $4D
		dc.b	$4B, $FB, $FB, $67, $00, $10, $3D, $46, $4B, $39, $4A, $FB, $FB, $67, $00, $0D, $39, $3B, $4A, $47
		dc.b	$FE
Esp_TxES:
		dc.b	$67, $00, $0F, $3A, $42, $3D, $4C, $47, $FB, $FB, $67, $00, $05, $4B, $48, $3D, $3B, $41, $39
		dc.b	$44, $FB, $FB, $67, $00, $05, $49, $4D, $41, $48, $39, $4A, $FB, $FB, $67, $00, $05, $4B, $4C
		dc.b	$39, $3C, $47, $FB, $FB, $67, $00, $08, $39, $3A, $44, $39, $4A, $FB, $FB, $67, $00, $0D, $39
		dc.b	$3B, $4A, $47, $FE
Esp_TxES1:
		dc.b	$67, $00, $0F, $3A, $42, $3D, $4C, $47, $FB, $FB, $67, $00, $05, $4B, $48, $3D, $3B, $41, $39
		dc.b	$44, $FB, $FB, $67, $00, $05, $49, $4D, $41, $48, $39, $4A, $FB, $FB, $67, $00, $05, $4B, $4C
		dc.b	$39, $3C, $47, $FB, $FB, $67, $00, $10, $3D, $46, $4B, $39, $4A, $FB, $FB, $67, $00, $0D, $39
		dc.b	$3B, $4A, $47, $FE
	even

; d0 = janela da lista de habilidades (com a lista ja carregada)
Esp_JanHab:
	move.w	#$80+7, d0
	sub.w	($FFFFE204).w, d0
	rts

; heroi sem tecnica de campo, vindo da lista de herois: no lugar de move.b #0,($FFFFE284) / move.w #$65,d0
Esp_SemTec:
	clr.b	($FFFFE284).l
	jsr	(loc_614C8).l
	move.w	#$65, d0
	tst.w	($FFFFE200).w
	beq.s	.fim
	move.b	#2, (Esp_Modo).l
	bsr.s	Esp_JanHab
.fim:
	rts
; o mesmo com um heroi so, de dentro de MenuOptions_Tech: com habilidades, sai da rotina com a janela delas
Esp_SemTec1:
	bsr.s	Esp_SemTec
	cmpi.w	#$65, d0
	beq.s	.fim
	addq.l	#4, sp
.fim:
	rts

; DIREITA na lista de tecnicas, no lugar de move.w ($E202),d5 / cmp.w ($E206),d5. Z = 1: nao ha mais pagina.
Esp_Direita:
	move.w	($FFFFE202).w, d5
	cmp.w	($FFFFE206).w, d5
	bne.s	.fim
	move.w	($FFFFE206).w, (Esp_Pag).l
	jsr	(loc_614C8).l
	tst.w	($FFFFE200).w
	beq.s	.sem
	addq.l	#4, sp			; sai de Win_TechListMain
	move.b	#1, (Esp_Modo).l
	move.b	#SFXID_MovingCursor, (Sound_Index).l
	bsr.s	Esp_JanHab
	move.l	a4, -(sp)
	jsr	(Window_Create).l
	movea.l	(sp)+, a4
	bra.s	Esp_Limpa
.sem:
	bsr.s	Esp_Tecnicas
	cmp.w	d5, d5
.fim:
	rts
Esp_Tecnicas:
	jsr	(Win_LoadTechList).l
	move.w	(Esp_Pag).l, ($FFFFE206).w
	rts
Esp_Limpa:
	clr.w	(a4)
	jsr	(loc_69F6A).l
	moveq	#0, d0
	move.b	d0, (Window_Option_Index_3).w
	move.b	d0, (Window_Init_Flag).w
	rts

; B na lista de habilidades, no lugar de btst #ButtonCancel,(Joypad_Pressed). Por cima das tecnicas, ESQUERDA e B voltam a elas.
Esp_Esquerda:
	cmpi.b	#1, (Esp_Modo).l
	beq.s	.volta
	btst	#ButtonCancel, (Joypad_Pressed).w
	rts
.volta:
	move.b	(Joypad_Pressed).w, d0
	andi.b	#ButtonCancel_Mask|ButtonLeft_Mask, d0
	beq.s	.fim
	addq.l	#4, sp			; sai de Win_SkillListMain
	clr.b	(Esp_Modo).l
	move.b	#SFXID_MovingCursor, (Sound_Index).l
	clr.w	(a4)
	jsr	(loc_69F6A).l
	jsr	(Window_Destroy).l
	bsr.s	Esp_Tecnicas
	moveq	#0, d0
	move.b	d0, (Window_Option_Index_3).w
	move.b	d0, (Window_Init_Flag).w
	rts
.fim:
	rts

; seta da direita na lista de tecnicas, no lugar de move.w ($E202),d5 / cmp.w ($E206),d5: na ultima pagina, aparece se o heroi
; tem habilidade de campo. Z = 1: sem seta.
Esp_Seta:
	move.w	($FFFFE202).w, d5
	cmp.w	($FFFFE206).w, d5
	bne.s	.fim
	movem.l	d0-d1/a0-a1, -(sp)
	moveq	#0, d0
	move.b	(Window_Option_Index_2).w, d0
	lea	(Current_Party_Slots).w, a0
	move.b	(a0,d0.w), d0
	lsl.w	#7, d0
	lea	(Character_Stats).w, a0
	lea	skills(a0,d0.w), a0
	lea	(SkillData).l, a1
	moveq	#7, d1
.hab:
	moveq	#0, d0
	move.b	(a0)+, d0
	beq.s	.prox
	subq.w	#1, d0
	lsl.w	#3, d0
	btst	#5, 2(a1,d0.w)
	bne.s	.tem
.prox:
	dbf	d1, .hab
	moveq	#0, d0			; Z = 1
	bra.s	.sai
.tem:
	moveq	#1, d0
.sai:
	movem.l	(sp)+, d0-d1/a0-a1
.fim:
	rts
