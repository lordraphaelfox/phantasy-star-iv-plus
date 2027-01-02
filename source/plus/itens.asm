; Phantasy Star IV Plus: itens repetidos numa linha só, com a quantidade, e compra em quantidade.
;
; Inventory continua como o jogo grava: um byte por item, sem buracos. As listas do campo, da venda e da troca do baú mostram
; uma linha por item diferente, na ordem em que aparecem; aqui se passa da linha para a casa (a primeira com aquele item).

ItN_Texto	= CmT_Texto+$1C		; 4 bytes: "x12" e o fim; a comparação da loja usa até +$1B

; d4.w = linhas a pular -> a0 = casa da primeira unidade daquela linha, d1 = item (0 = a linha não existe), d4 = $FFFF se achou.
ItN_Anda:
	movem.l	d2-d3, -(sp)
	clr.l	-(sp)			; um bit por item já visto
	clr.l	-(sp)
	clr.l	-(sp)
	clr.l	-(sp)
	clr.l	-(sp)
	clr.l	-(sp)
	clr.l	-(sp)
	clr.l	-(sp)
	lea	(Inventory).w, a0
	moveq	#39, d2
.l:	moveq	#0, d1
	move.b	(a0)+, d1
	beq.s	.p
	move.w	d1, d3
	lsr.w	#3, d3
	bset	d1, (sp,d3.w)
	bne.s	.p
	subq.w	#1, d4
	bmi.s	.achou
.p:	dbf	d2, .l
	moveq	#0, d1
.achou:	subq.l	#1, a0
	lea	32(sp), sp
	movem.l	(sp)+, d2-d3
	rts

; d1.w = quantos itens diferentes. Só d1 muda.
PlusI_Conta:
	movem.l	d4/a0, -(sp)
	move.w	#$7FFF, d4
	bsr.w	ItN_Anda
	move.w	#$7FFF, d1
	sub.w	d4, d1
	movem.l	(sp)+, d4/a0
	rts

; d0.w = linha -> a0 = casa, d1 = item, Z = 1 se não há
PlusI_Linha:
	move.l	d4, -(sp)
	move.w	d0, d4
	bsr.w	ItN_Anda
	move.l	(sp)+, d4
	tst.w	d1
	rts

; Linha sob o cursor -> a0 = Inventory, d0.w = casa, como o jogo fazia com página * 8 + cursor
PlusI_Campo:
	move.w	($FFFFE206).w, d0
	lsl.w	#3, d0
	add.b	(Window_Option_Index_2).w, d0
	bra.s	ItN_Casa
PlusI_Venda:
	move.w	($FFFFE3E2).w, d0
	lsl.w	#3, d0
	add.b	(Window_Option_Index_3).w, d0
	bra.s	ItN_Casa
PlusI_Bau:
	move.w	($FFFFE3FC).w, d0
	lsl.w	#3, d0
	add.b	(Window_Option_Index).w, d0
ItN_Casa:
	move.l	d1, -(sp)
	andi.w	#$FF, d0
	bsr.w	PlusI_Linha
	move.l	(sp)+, d1
	move.l	a0, d0
	lea	(Inventory).w, a0
	sub.l	a0, d0
	rts

; Desenha uma linha da lista: a2 = Inventory + linha (avança), d0/d1 = coluna e linha da tela, d2, d4 como em LoadWindowTiles
PlusI_Desenha:
	movem.l	d0-d5/a0-a1, -(sp)
	move.l	a2, d0
	subi.l	#Inventory, d0
	addq.l	#1, a2
	bsr.w	PlusI_Linha
	beq.s	.fim
	move.w	d1, d5
	move.w	d1, d0
	subq.w	#1, d0
	lea	(InventoryNames).l, a0
	jsr	(GetOffsetByID_FE_Delim).l
	movem.l	(sp), d0-d1
	jsr	(LoadWindowTiles).l
	move.w	d5, d0			; quantas unidades
	bsr.w	It_Total
	move.w	d1, d3
	cmpi.w	#1, d3
	bne.s	.mostra
	move.w	d5, d0
	bsr.w	PlusI_Tipo
	cmpi.b	#8, d0			; arma, armadura e item da história: só quando há mais de um
	bne.s	.fim
.mostra:
	bsr.w	ItN_Numero
	movem.l	(sp), d0-d2
	addi.w	#ITN_COL, d0
	moveq	#1, d4
	jsr	(LoadWindowTiles).l
.fim:
	movem.l	(sp)+, d0-d5/a0-a1
	rts
ITN_COL	= 10			; as janelas das listas têm 2 colunas a mais que no jogo

; d3.w = 1 a 40 -> a0 = "x12". Só a0 muda.
ItN_Numero:
	movem.l	d3/a1, -(sp)
	lea	(ItN_Texto).w, a1
	move.b	#80, (a1)+		; x
	ext.l	d3
	divu.w	#10, d3
	tst.w	d3
	beq.s	.u
	addi.b	#27, d3
	move.b	d3, (a1)+
.u:	swap	d3
	addi.b	#27, d3
	move.b	d3, (a1)+
	move.b	#$FE, (a1)
	lea	(ItN_Texto).w, a0
	movem.l	(sp)+, d3/a1
	rts

; d0.w = item -> d0.b = tipo: 0 a 7 arma ou armadura, 8 de usar, 9 e 10 da história
PlusI_Tipo:
	move.l	a0, -(sp)
	lea	(InventoryData-$16).l, a0
	andi.w	#$FF, d0
	mulu.w	#$16, d0
	move.b	$A(a0,d0.w), d0
	movea.l	(sp)+, a0
	rts

; ================================================================ troca do baú com a mochila cheia: páginas e linhas de verdade
; d0.w = última linha da página, a0 = cursor
PlusI_BauLinhas:
	move.l	d1, -(sp)
	bsr.w	PlusI_Conta
	subq.w	#1, d1
	move.w	($FFFFE3FC).w, d0
	lsl.w	#3, d0
	sub.w	d0, d1
	moveq	#7, d0
	cmp.w	d0, d1
	bcc.s	.f
	move.w	d1, d0
.f:	move.l	(sp)+, d1
	lea	(Window_Option_Index).w, a0
	rts
; Z = 1 se o cursor está na última linha; d0 = linha dele
PlusI_BauFim:
	movem.l	d1/a0, -(sp)
	bsr.w	PlusI_BauLinhas
	move.w	d0, d1
	moveq	#0, d0
	move.b	(Window_Option_Index).w, d0
	cmp.b	d1, d0
	movem.l	(sp)+, d1/a0
	rts
; Z = 1 na última página
PlusI_BauPag:
	move.l	d1, -(sp)
	bsr.w	PlusI_Conta
	subq.w	#1, d1
	lsr.w	#3, d1
	cmp.w	($FFFFE3FC).w, d1
	movem.l	(sp)+, d1
	rts
; as bolinhas da lista: d7 = última linha, a0 = desenho
PlusI_BauBolas:
	move.l	d0, -(sp)
	bsr.w	PlusI_BauLinhas
	move.w	d0, d7
	move.l	(sp)+, d0
	lea	(loc_2AA0C6).l, a0
	rts

; ================================================================ menu Macro: a lista de itens
; Só o que se usa em batalha, uma vez cada. a3 = destino, ($E200) = quantos.
PlusI_Macro:
	lea	($FFFFE260).w, a3
	moveq	#0, d0
	clr.w	($FFFFE200).w
	moveq	#0, d3
.l:	move.w	d3, d0
	bsr.w	PlusI_Linha
	beq.s	.fim
	move.w	d1, d0
	bsr.w	PlusI_Luta
	beq.s	.p
	move.b	d1, (a3)+
	addq.w	#1, ($FFFFE200).w
.p:	addq.w	#1, d3
	bra.s	.l
.fim:	moveq	#0, d1			; o jogo soma d1 em seguida
	rts

; d0.w = item -> Z = 0 se é de usar em batalha: tem efeito e alvo, e não é arma nem armadura. Preserva tudo.
PlusI_Luta:
	movem.l	d0-d1/a0, -(sp)
	lea	(InventoryData-$16).l, a0
	andi.w	#$FF, d0
	mulu.w	#$16, d0
	adda.w	d0, a0
	tst.b	(a0)
	beq.s	.nao
	cmpi.b	#8, $A(a0)
	bcs.s	.nao
	move.b	2(a0), d0
	andi.b	#$F, d0
	bra.s	.f
.nao:	moveq	#0, d0
.f:	movem.l	(sp)+, d0-d1/a0
	rts

; ================================================================ loja: quantos
; No lugar de Win_ShopBuyConfirm. Arma e armadura seguem com o Sim ou Não do jogo; o resto pergunta quantos.
; Cima e baixo: 1; direita e esquerda: 10. Window_Option_Index_4 guarda a quantidade.
ItN_Item:				; -> d0 = item escolhido na lista da loja
	movea.l	(Win_Char_Num).w, a0
	moveq	#0, d0
	move.b	(Window_Option_Index_3).w, d0
	move.b	(a0,d0.w), d0
	rts
PlusI_Compra:
	bsr.w	ItN_Item
	bsr.w	PlusI_Tipo
	cmpi.b	#8, d0
	bcc.s	.quantos
	jmp	(Win_ShopBuyConfirm).l
.quantos:
	lea	(Red_Cursor).w, a4
	bset	#0, (Window_Init_Flag).w
	bne.s	.corre
	move.b	#1, (Window_Option_Index_4).w
	bra.w	.mostra
.corre:
	bsr.w	ItN_Maximo		; d2
	move.b	(Joypad_Pressed).w, d7
	moveq	#0, d3
	move.b	(Window_Option_Index_4).w, d3
	btst	#ButtonUp, d7
	beq.s	.b
	addq.w	#1, d3
	cmp.w	d2, d3
	bls.s	.novo
	moveq	#1, d3
	bra.s	.novo
.b:	btst	#ButtonDown, d7
	beq.s	.d
	subq.w	#1, d3
	bne.s	.novo
	move.w	d2, d3
	bra.s	.novo
.d:	btst	#ButtonRight, d7
	beq.s	.e
	addi.w	#10, d3
	cmp.w	d2, d3
	bls.s	.novo
	move.w	d2, d3
	bra.s	.novo
.e:	btst	#ButtonLeft, d7
	beq.s	.botao
	subi.w	#10, d3
	bgt.s	.novo
	moveq	#1, d3
.novo:
	cmp.b	(Window_Option_Index_4).w, d3
	beq.s	.fim
	move.b	d3, (Window_Option_Index_4).w
	move.b	#SFXID_MovingCursor, (Sound_Index).l
	bra.s	.mostra
.botao:
	btst	#ButtonCancel, d7
	beq.s	.sim
	jmp	(loc_6535E).l		; o "Não" do jogo
.sim:
	andi.b	#ButtonSpeak_Mask|ButtonCamp_Mask, d7
	beq.s	.fim
	move.b	#SFXID_Selection, (Sound_Index).l
	move.w	($FFFFE3F8).w, d1	; o jogo cobra o total e põe a última unidade; as outras entram aqui
	mulu.w	d3, d1
	move.w	d1, ($FFFFE3F8).w
	subq.w	#1, d3
	move.b	d3, (It_LojaN).l	; It_LojaCabe poe todas
	jmp	(Plus_LojaSim).l
.fim:
	rts
.mostra:
	move.w	(Window_Index).w, d0
	bset	#0, (Window_Render_Mode).w
	jsr	(Window_Draw).l
	movea.l	(Win_Group_Start_Addr).w, a0
	move.w	(Window_Index).w, d0
	lsl.w	#3, d0
	adda.w	d0, a0
	moveq	#0, d0
	moveq	#0, d1
	move.b	2(a0), d0
	move.b	3(a0), d1
	addq.w	#2, d0
	addq.w	#1, d1
	move.w	#$C000, d2
	moveq	#0, d3
	move.b	(Window_Option_Index_4).w, d3
	bsr.w	ItN_Numero
	move.w	d3, d5
	moveq	#0, d3
	moveq	#1, d4
	jsr	(LoadWindowTiles).l
	movem.l	d0-d1, -(sp)
	move.w	($FFFFE3F8).w, d0
	mulu.w	d5, d0
	moveq	#0, d1
	jsr	(ConvertToDec5Digits).l
	movem.l	(sp)+, d0-d1
	subq.w	#1, d0
	addq.w	#2, d1
	lea	($FFFFE220).w, a0
	jmp	(LoadWindowTiles).l

; d2.w = quantos cabem na mochila e no dinheiro, no mínimo 1 (o jogo então diz o que falta). O total cabe numa palavra.
ItN_Maximo:
	movem.l	d0-d1/d3/a0, -(sp)
	bsr.w	ItN_Item
	bsr.w	It_Total
	moveq	#It_MAX, d3		; cabem 20 menos os que ja tem; item novo precisa de casa livre
	sub.w	d1, d3
	bhi.s	.tem
	moveq	#0, d3
	bra.s	.conta
.tem:	tst.w	d1
	bne.s	.conta
	bsr.w	It_TemCasa
	bne.s	.conta
	moveq	#0, d3
.conta:
	moveq	#0, d0
	move.w	($FFFFE3F8).w, d0
	moveq	#0, d1
	moveq	#0, d2
.n:	cmp.w	d3, d2
	bcc.s	.f
	add.l	d0, d1
	cmp.l	(Current_Money).w, d1
	bhi.s	.f
	cmpi.l	#$FFFF, d1
	bhi.s	.f
	addq.w	#1, d2
	bra.s	.n
.f:	tst.w	d2
	bne.s	.ok
	moveq	#1, d2
.ok:	movem.l	(sp)+, d0-d1/d3/a0
	rts

; a0 = tabela com o fim da frase de quem vende, um texto por jeito de falar
PlusI_Pergunta:
	move.l	d0, -(sp)
	bsr.w	ItN_Item
	bsr.w	PlusI_Tipo
	lea	(loc_68334).l, a0
	cmpi.b	#8, d0
	bcs.s	.f
	lea	(ItN_Quantos).l, a0
	jsr	(Opc_Par).l
.f:	move.l	(sp)+, d0
	rts
ItN_QuantosEN:	dc.l	ItN_En, ItN_En, ItN_En, ItN_En
ItN_QuantosPT:	dc.l	ItN_Pt, ItN_Pt, ItN_Pt, ItN_Pt
ItN_QuantosES:	dc.l	ItN_Es, ItN_Es, ItN_Es, ItN_Es
ItN_Quantos:	dc.l	ItN_QuantosEN, ItN_QuantosPT, ItN_QuantosES
	include	"script/charset.asm"
ItN_En:	dc.b	".", $FC, "How many do you want?", $FF
ItN_Pt:	dc.b	".", $FC, "Quantos vai levar?", $FF
ItN_Es:	dc.b	".", $FC, $6C, "Cu", $51, "ntos vas a llevar?", $FF	; ¿ á
	charset
	even
