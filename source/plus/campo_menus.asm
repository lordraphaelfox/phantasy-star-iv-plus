; Phantasy Star IV Plus: ajuda nos menus do jogo: comparação na loja e descrição de técnica, habilidade e item.

CmT_Texto      = $FFFFE240		; texto montado na hora: defesa em +0, ataque em +$10 (o jogo usa $E220 para números, nas mesmas telas)

PLUSC_JAN      = (WinGroup_Dialogue-WinGroup_Menu)/8-1

; ================================================================ descrição nas listas de item, técnica e habilidade
; Janela de uma linha embaixo, sempre no topo da pilha de janelas: sai antes que o menu abra ou feche outra. Preserva tudo.
PlusC_DescItem:
	bsr.s	.mostra
	moveq	#7, d0			; coberto pelo gancho
	move.w	($FFFFE202).w, d5
	rts
.mostra:
	movem.l	d0-d7/a0-a4, -(sp)
	lea	(Inventory).w, a1
	move.b	(Window_Option_Index_2).w, d1
	lea	(Plus_DescItem).l, a0
	move.w	#$100, d2
	bra.s	PlusC_Desc
PlusC_DescHab:
	bsr.s	.mostra
	move.w	($FFFFE204).w, d0	; coberto pelo gancho
	lea	(Window_Option_Index_3).w, a0
	rts
.mostra:
	movem.l	d0-d7/a0-a4, -(sp)
	lea	(Plus_DescHabilidade).l, a0
	move.w	#$200, d2
	bra.s	PlusC_DescLista
PlusC_DescTec:
	bsr.s	.mostra
	moveq	#7, d0			; coberto pelo gancho
	move.w	($FFFFE202).w, d5
	rts
.mostra:
	movem.l	d0-d7/a0-a4, -(sp)
	lea	(Plus_DescTecnica).l, a0
	move.w	#$300, d2
PlusC_DescLista:
	lea	($FFFFE210).w, a1
	move.b	(Window_Option_Index_3).w, d1
PlusC_Desc:				; a0 = tabela, a1 = lista, d1 = linha, d2 = tipo
	bsr.w	.aberta			; Z = 1 se a janela é a de cima
	seq	d3
	move.b	(Joypad_Pressed).w, d0
	or.b	(Joypad_Held).w, d0
	andi.b	#ButtonCancel_Mask|ButtonSpeak_Mask|ButtonCamp_Mask|ButtonStart_Mask|ButtonLeft_Mask|ButtonRight_Mask, d0
	bne.w	.fecha
	ext.w	d1
	move.w	($FFFFE206).w, d0
	lsl.w	#3, d0
	add.w	d0, d1
	cmpa.w	#Inventory&$FFFF, a1	; itens: a lista tem uma linha por item diferente
	bne.s	.direto
	move.w	d1, d0
	move.l	a0, -(sp)
	jsr	(PlusI_Linha).l
	movea.l	(sp)+, a0
	move.w	d1, d0
	bra.s	.tem
.direto:
	moveq	#0, d0
	move.b	(a1,d1.w), d0
.tem:
	tst.w	d0
	beq.s	.fecha
	or.w	d0, d2
	tst.b	d3
	beq.s	.abre
	cmp.w	(PCa_Desc).l, d2
	beq.s	.fim
	movem.l	d0/d2/a0, -(sp)		; outra linha: limpa e escreve
	move.w	#PLUSC_JAN, d0
	bset	#0, (Window_Render_Mode).w
	jsr	(Window_Draw).l
	movem.l	(sp)+, d0/d2/a0
	bra.s	.escreve
.abre:
	movem.l	d0/d2/a0, -(sp)
	move.w	#PLUSC_JAN, d0
	bset	#0, (Window_Render_Mode).w
	jsr	(Window_Create).l
	move.w	(Saved_Window_Index).w, (Window_Index).w	; quem segue no comando é a lista
	movem.l	(sp)+, d0/d2/a0
.escreve:
	move.w	d2, (PCa_Desc).l
	jsr	(Plus_Descricao).l
	moveq	#2, d0
	moveq	#$1A, d1
	move.w	#$C000, d2
	moveq	#0, d3
	moveq	#1, d4
	jsr	(LoadWindowTiles).l
	bra.s	.fim
.fecha:
	tst.b	d3
	beq.s	.fim
	bset	#0, (Window_Render_Mode).w
	jsr	(Window_Destroy).l
.fim:
	movem.l	(sp)+, d0-d7/a0-a4
	rts
.aberta:
	moveq	#0, d0
	move.b	(Windows_Opened_Num).w, d0
	beq.s	.nao
	add.w	d0, d0
	lea	(Chunk_Table-2).l, a2
	move.w	(a2,d0.w), d0
	ori.l	#$FFFF0000, d0		; Chunk_Table fica em $FFFF6000: endereço curto não serve
	movea.l	d0, a2
	cmpi.w	#PLUSC_JAN, (a2)
	rts
.nao:
	moveq	#1, d0
	rts

; ================================================================ loja: quem pode usar e quanto muda
; Janela $35 da loja. d2 = personagem, d1 = bits de quem pode, d4 = linha do nome. Preserva tudo.
; À direita do nome, a mudança do ataque e da defesa se a pessoa equipar o item agora.
PlusC_LojaCompara:
	movem.l	d0-d7/a0-a4, -(sp)
	btst	d2, d1
	bne.s	.pode
	lea	(CmT_NaoUsa).l, a0
	jsr	(PlusC_Par).l
	moveq	#8, d0
	move.w	d4, d1
	bsr.w	PlusC_Compoe
	movem.l	(sp)+, d0-d7/a0-a4
	rts
.pode:
	move.w	d4, -(sp)
	move.w	d2, d7
	movea.l	(Win_Char_Num).w, a0
	moveq	#0, d6
	move.b	(Window_Option_Index_3).w, d6
	move.b	(a0,d6.w), d6
	bsr.w	PlusC_Troca		; d0 = ataque, d1 = defesa
	move.w	d1, d6
	move.w	d0, d3
	lea	(CmT_Ataque).l, a0
	lea	(CmT_Texto+$10).w, a1
	move.w	(sp), d1
	bsr.s	.numero
	move.w	d6, d3
	lea	(CmT_Defesa).l, a0
	lea	(CmT_Texto).w, a1
	move.w	(sp)+, d1
	addq.w	#1, d1
	bsr.s	.numero
	movem.l	(sp)+, d0-d7/a0-a4
	rts
.numero:				; a0 = par do nome, a1 = onde montar, d3 = valor com sinal, d1 = linha
	jsr	(PlusC_Par).l
	move.l	a1, -(sp)
.nome:
	move.b	(a0)+, (a1)+
	cmpi.b	#$FF, (a0)
	bne.s	.nome
	move.b	#$7D, (a1)+		; +
	tst.w	d3
	bpl.s	.sinal
	neg.w	d3
	move.b	#$31, -1(a1)		; -
.sinal:
	andi.l	#$FFFF, d3
	divu.w	#100, d3
	beq.s	.dezena
	addi.b	#27, d3
	move.b	d3, (a1)+
	clr.w	d3
	swap	d3
	divu.w	#10, d3
	bra.s	.poedezena
.dezena:
	swap	d3
	andi.l	#$FFFF, d3
	divu.w	#10, d3
	beq.s	.unidade
.poedezena:
	addi.b	#27, d3
	move.b	d3, (a1)+
.unidade:
	swap	d3
	addi.b	#27, d3
	move.b	d3, (a1)+
	st	(a1)
	movea.l	(sp)+, a0
	moveq	#8, d0

; texto a0 na coluna d0, linha d1, com a fonte de menu
PlusC_Compoe:
	move.w	#$C000, d2
	moveq	#0, d3
	moveq	#1, d4
	jmp	(VWFField_LoadWindowTiles).l

PlusC_Par:				; a0 = par inglês, português -> o texto do idioma
	tst.b	(Opc_Idioma).l
	beq.s	.ingles
	addq.l	#4, a0
.ingles:
	movea.l	(a0), a0
	rts

; d7 = personagem, d6 = item -> d0 = mudança do ataque, d1 = mudança da defesa ao equipar, como a tela Equipar do jogo faz:
; arma de uma mão e escudo entram na mão que der o melhor resultado, arma de duas mãos esvazia as duas.
PlusC_Troca:
	movem.l	d2-d7/a0-a3, -(sp)
	lsl.w	#7, d7
	lea	(Character_Stats).w, a3
	adda.w	d7, a3
	subq.l	#8, sp			; 0: equipamento de teste, 4: soma de agora
	move.l	equipment(a3), (sp)
	movea.l	sp, a0
	bsr.w	.soma
	movem.w	d0-d1, 4(sp)
	bsr.w	.tipo			; d6 -> d2
	cmpi.b	#6, d2
	beq.w	.cabeca
	cmpi.b	#7, d2
	beq.w	.corpo
	cmpi.b	#5, d2
	beq.w	.escudo
	cmpi.b	#3, d2
	bcc.w	.duas
; uma mão: direita, ou esquerda se render mais
.umamao:
	move.b	d6, (sp)
	bsr.w	.soma
	movem.w	d0-d1, -(sp)
	move.l	equipment(a3), 4(sp)
	move.w	d6, d5
	moveq	#0, d6
	move.b	4(sp), d6
	bsr.w	.tipo
	move.w	d5, d6
	subq.b	#3, d2
	cmpi.b	#1, d2			; arma de duas mãos na direita: só troca por ela
	bls.s	.primeira
	move.b	d6, 5(sp)
	lea	4(sp), a0
	bsr.w	.soma
	move.w	d0, d2
	add.w	d1, d2
	move.w	(sp), d3
	add.w	2(sp), d3
	cmp.w	d3, d2
	ble.s	.primeira
	addq.l	#4, sp
	bra.s	.diferenca
.primeira:
	movem.w	(sp)+, d0-d1
	bra.s	.diferenca
.escudo:
	move.w	d6, d5
	moveq	#0, d6
	move.b	(sp), d6
	bsr.w	.tipo
	move.w	d5, d6
	subq.b	#3, d2
	cmpi.b	#1, d2
	bhi.s	.umamao
	move.b	d6, 1(sp)
	clr.b	(sp)			; larga a arma de duas mãos
	bra.s	.conta
.duas:
	move.b	d6, (sp)
	clr.b	1(sp)
	bra.s	.conta
.cabeca:
	move.b	d6, 2(sp)
	bra.s	.conta
.corpo:
	move.b	d6, 3(sp)
.conta:
	movea.l	sp, a0
	bsr.w	.soma
.diferenca:
	sub.w	4(sp), d0
	sub.w	6(sp), d1
	addq.l	#8, sp
	movem.l	(sp)+, d2-d7/a0-a3
	rts
.tipo:					; d6.b = item -> d2.b = tipo, 0 se nenhum
	moveq	#0, d2
	tst.b	d6
	beq.s	.semtipo
	move.w	d6, d2
	andi.w	#$FF, d2
	subq.w	#1, d2
	mulu.w	#$16, d2
	lea	(InventoryData).l, a2
	move.b	$A(a2,d2.w), d2
.semtipo:
	rts
.soma:					; a0 = 4 itens, a3 = ficha -> d0 = ataque, d1 = defesa (conta de UpdateCharModStats)
	movem.l	d2-d4/a0/a2, -(sp)
	moveq	#0, d0
	moveq	#0, d1
	move.b	strength(a3), d0
	move.b	agility(a3), d1
	moveq	#3, d4
.item:
	moveq	#0, d2
	move.b	(a0)+, d2
	beq.s	.vazio
	subq.w	#1, d2
	mulu.w	#$16, d2
	lea	(InventoryData).l, a2
	adda.w	d2, a2
	move.b	$B(a2), d3
	ext.w	d3
	add.w	d3, d0
	move.b	$F(a2), d3
	ext.w	d3
	add.w	d3, d0
	move.b	$D(a2), d3
	ext.w	d3
	add.w	d3, d1
	move.b	$10(a2), d3
	ext.w	d3
	add.w	d3, d1
.vazio:
	dbf	d4, .item
	movem.l	(sp)+, d2-d4/a0/a2
	rts

; ================================================================ tela Equipar: a seta entre o valor de hoje e o novo
; Fim de loc_5F880: a0 = último número a desenhar, a ficha está na pilha. Seta para cima, para baixo ou a de sempre se não muda.
PlusC_EquipSetas:
	jsr	(LoadWindowTiles).l	; coberto pelo gancho
	movea.l	(sp)+, a0
	movem.l	d0-d7/a0-a4, -(sp)
	movea.l	a0, a3
	lea	(CmT_Valores).l, a4
	moveq	#3, d7
.valor:
	moveq	#0, d5
	move.b	(a4)+, d5
	moveq	#0, d3
	move.b	(a3,d5.w), d3		; base da pessoa
	moveq	#0, d5
	move.b	(a4)+, d5
	moveq	#0, d6
	move.b	(a4)+, d6
	lea	equipment(a3), a0
	moveq	#3, d4
.item:
	moveq	#0, d2
	move.b	(a0)+, d2
	beq.s	.vazio
	subq.w	#1, d2
	mulu.w	#$16, d2
	lea	(InventoryData).l, a2
	adda.w	d2, a2
	move.b	(a2,d5.w), d2
	ext.w	d2
	add.w	d2, d3
	tst.w	d6
	beq.s	.vazio
	move.b	(a2,d6.w), d2
	ext.w	d2
	add.w	d2, d3
.vazio:
	dbf	d4, .item
	move.b	(a4)+, d5		; onde fica o novo
	tst.w	d6
	beq.s	.byte
	sub.w	(a3,d5.w), d3
	bra.s	.compara
.byte:
	moveq	#0, d2
	move.b	(a3,d5.w), d2
	sub.w	d2, d3
.compara:
	moveq	#3, d1
	sub.w	d7, d1
	add.w	d1, d1
	addq.w	#3, d1			; linha 3, 5, 7, 9
	movem.l	d7/a3-a4, -(sp)
	move.w	d3, d2			; d2 = quanto cai (> 0) ou sobe (< 0)
	moveq	#$E, d3
	move.w	d1, d4
	jsr	(GetPlaneAOffset).l
	tst.w	d2
	bne.s	.muda
	move.w	#$CEE6, (a0)
	bra.s	.proximo
.muda:					; a tela refaz os números a cada quadro: a seta só é composta quando troca
	lea	(PCa_SetaBaixo).l, a1
	bpl.s	.baixo
	bclr	d1, (a1)
	bne.s	.desenha
	bra.s	.ja
.baixo:
	bset	d1, (a1)
	beq.s	.desenha
.ja:
	cmpi.w	#$CEE6, (a0)
	bne.s	.proximo
.desenha:
	lea	(CmT_Sobe).l, a0
	tst.w	d2
	bmi.s	.sobe
	addq.l	#2, a0
.sobe:
	moveq	#$E, d0
	bsr.w	PlusC_Compoe
.proximo:
	movem.l	(sp)+, d7/a3-a4
	dbf	d7, .valor
	movem.l	(sp)+, d0-d7/a0-a4
	rts
CmT_Valores:				; base, bônus do item, segundo bônus, valor novo
	dc.b	strength, $B, $F, atk_pow
	dc.b	agility, $D, $10, dfs_pow
	dc.b	agility, $D, 0, agility_mod
	dc.b	mental, $C, 0, mental_mod
CmT_Sobe:	dc.b	$7E, $FF, $7F, $FF

	include	"general/tables/wincharset.asm"
CmT_NaoUsa:	dc.l	.en, .pt
.en:	dc.b	"cannot", $FF
.pt:	dc.b	"n", $5C, "o usa", $FF
	even
CmT_Ataque:	dc.l	.en, .pt
.en:	dc.b	"Atk ", $FF
.pt:	dc.b	"Atq ", $FF
	even
CmT_Defesa:	dc.l	.en, .en
.en:	dc.b	"Def ", $FF
	charset
	even
