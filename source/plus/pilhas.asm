; Phantasy Star IV Plus: a mochila em pilhas (v0.12). Ate 20 de cada item; cada casa de Inventory e um item diferente (40 no maximo).
;
; Inventory segue como o jogo conhece: um byte por casa, sem buracos. O que muda e que cada casa vale It_Qtd unidades.
; O jogo continua a tirar e a por itens do jeito dele (apaga a casa, escreve na primeira livre); It_Acerta, chamada a cada
; quadro e antes de toda conta, compara a mochila com a sombra do quadro anterior e traduz:
;   casa que sumiu      -> uma unidade a menos; se ainda sobram, o item volta para a casa
;   casa nova           -> uma unidade a mais; se o item ja tinha casa, as duas viram uma (teto de 20, o resto se perde)
; A conta e por item (quantas casas tinha, quantas tem), nao por posicao: troca de equipamento e arrumacao do jogo dao certo.
; It_Tudo ligado: casa apagada leva a pilha inteira (troca com a mochila cheia: so assim a casa fica livre).

It_MAX		= 20
It_Qtd		= $806B00		; 40 bytes: unidades de cada casa
It_Somb		= $806B28		; 40 bytes: Inventory como estava da ultima vez
It_Tudo		= $806B50		; byte
It_LojaN	= $806B51		; byte: unidades alem da primeira nesta compra
It_Modo		= $806B52		; byte: <> 0 o ultimo quadro foi de batalha
SvO_Itens	= $5700			; SRAM: 8 blocos de $30, um por slot
It_Magico	= $4954

It_Zera:
	movem.l	d0/a0, -(sp)
	lea	(It_Qtd).l, a0
	moveq	#(It_Modo+4-It_Qtd)/4-1, d0
.l:	clr.l	(a0)+
	dbf	d0, .l
	movem.l	(sp)+, d0/a0
	rts
It_NovoJogo:				; no lugar de move.w #39,d7 / moveq #0,d0, quando o jogo zera a mochila
	bsr.s	It_Zera
	move.w	#39, d7
	moveq	#0, d0
	rts

; A cada quadro (PlusW_EsperaVInt). Preserva tudo.
It_Quadro:
	cmpi.w	#8, (Game_Mode_Index).w
	bcs.s	.f
	cmpi.w	#$10, (Game_Mode_Index).w
	bcc.s	.luta
	tst.b	(It_Modo).l
	beq.s	It_Acerta
	clr.b	(It_Modo).l		; saiu da batalha: os buracos que ela deixou
	bsr.s	It_Acerta
	bra.w	It_Compacta
.luta:	st	(It_Modo).l
	bra.s	It_Acerta
.f:	rts

It_Acerta:
	movem.l	d0/a0-a1, -(sp)
	lea	(Inventory).w, a0
	lea	(It_Somb).l, a1
	moveq	#9, d0
.c:	cmpm.l	(a0)+, (a1)+
	dbne	d0, .c
	beq.s	.f
	bsr.s	It_Refaz
.f:	movem.l	(sp)+, d0/a0-a1
	rts

; Refaz as quantidades a partir do que mudou. Preserva tudo.
It_Refaz:
	movem.l	d0-d3/a0-a3, -(sp)
	lea	-256(sp), sp
	movea.l	sp, a3			; unidades por item
	movea.l	a3, a0
	moveq	#63, d0
.z:	clr.l	(a0)+
	dbf	d0, .z
	lea	(Inventory).w, a0
	lea	(It_Qtd).l, a1
	lea	(It_Somb).l, a2
	moveq	#0, d0
	moveq	#39, d2			; 1) o que havia
.t:	move.b	(a2,d2.w), d0
	beq.s	.tp
	move.b	(a1,d2.w), d1
	bne.s	.t1
	moveq	#1, d1
.t1:	add.b	d1, (a3,d0.w)
.tp:	dbf	d2, .t
	moveq	#39, d2			; 2) casas que mudaram
.m:	moveq	#0, d0
	move.b	(a2,d2.w), d0
	moveq	#0, d1
	move.b	(a0,d2.w), d1
	cmp.b	d0, d1
	beq.s	.mp
	tst.b	d0
	beq.s	.m2
	moveq	#1, d3
	tst.b	(It_Tudo).l
	beq.s	.m1
	move.b	(a1,d2.w), d3
	bne.s	.m1
	moveq	#1, d3
.m1:	sub.b	d3, (a3,d0.w)
	bcc.s	.m2
	clr.b	(a3,d0.w)
.m2:	tst.b	d1
	beq.s	.mp
	addq.b	#1, (a3,d1.w)
.mp:	dbf	d2, .m
	moveq	#0, d2			; 3) a primeira casa de cada item leva tudo; casa repetida some
.q:	moveq	#0, d0
	move.b	(a0,d2.w), d0
	beq.s	.q0
	move.b	(a3,d0.w), d1
	cmpi.b	#$FF, d1
	beq.s	.qrep
	tst.b	d1
	bne.s	.q1
	moveq	#1, d1
.q1:	cmpi.b	#It_MAX, d1
	bls.s	.q2
	moveq	#It_MAX, d1
.q2:	move.b	d1, (a1,d2.w)
	st	(a3,d0.w)
	bra.s	.qp
.qrep:	clr.b	(a0,d2.w)
.q0:	clr.b	(a1,d2.w)
.qp:	addq.w	#1, d2
	cmpi.w	#40, d2
	bne.s	.q
	moveq	#0, d2			; 4) item com unidades e sem casa: volta para a dele, ou para a primeira livre
.r:	moveq	#0, d0
	move.b	(a2,d2.w), d0
	beq.s	.rp
	move.b	(a3,d0.w), d1
	beq.s	.rp
	cmpi.b	#$FF, d1
	beq.s	.rp
	st	(a3,d0.w)
	cmpi.b	#It_MAX, d1
	bls.s	.r3
	moveq	#It_MAX, d1
.r3:	move.w	d2, d3
	tst.b	(a0,d3.w)
	beq.s	.r1
	moveq	#0, d3
.r0:	tst.b	(a0,d3.w)
	beq.s	.r1
	addq.w	#1, d3
	cmpi.w	#40, d3
	bne.s	.r0
	bra.s	.rp			; 40 itens diferentes: este se perde
.r1:	move.b	d0, (a0,d3.w)
	move.b	d1, (a1,d3.w)
.rp:	addq.w	#1, d2
	cmpi.w	#40, d2
	bne.s	.r
	moveq	#9, d0			; 5) sombra nova
.s:	move.l	(a0)+, (a2)+
	dbf	d0, .s
	lea	256(sp), sp
	movem.l	(sp)+, d0-d3/a0-a3
	cmpi.w	#$10, (Game_Mode_Index).w
	bcs.s	It_Compacta		; na batalha as casas nao andam: os herois guardam a casa do item que escolheram
	rts

; Tira os buracos. Preserva tudo.
It_Compacta:
	movem.l	d0-d2/a0-a2, -(sp)
	lea	(Inventory).w, a0
	lea	(It_Qtd).l, a1
	lea	(It_Somb).l, a2
	moveq	#0, d1
	moveq	#0, d2
.l:	move.b	(a0,d2.w), d0
	beq.s	.p
	cmp.w	d1, d2
	beq.s	.i
	move.b	d0, (a0,d1.w)
	move.b	(a1,d2.w), (a1,d1.w)
	clr.b	(a0,d2.w)
	clr.b	(a1,d2.w)
.i:	addq.w	#1, d1
.p:	addq.w	#1, d2
	cmpi.w	#40, d2
	bne.s	.l
	moveq	#9, d0
.s:	move.l	(a0)+, (a2)+
	dbf	d0, .s
	movem.l	(sp)+, d0-d2/a0-a2
	rts

; No lugar de ReorderInventory e da arrumacao da batalha (loc_27E178). Preserva tudo.
It_Reordena:
	bsr.w	It_Acerta
	bra.s	It_Compacta
It_ReordTudo:				; a casa apagada sai inteira
	st	(It_Tudo).l
	bsr.s	It_Reordena
	clr.b	(It_Tudo).l
	rts
It_Livre0:				; no comeco de GetFreeInventorySlot
	bsr.s	It_Reordena
	lea	(Inventory).w, a0
	moveq	#0, d1
	rts

; d0.b = item -> d1.w = quantas unidades ha. So d1 muda.
It_Total:
	movem.l	d2/a0-a1, -(sp)
	bsr.w	It_Acerta
	lea	(Inventory).w, a0
	lea	(It_Qtd).l, a1
	moveq	#0, d1
	tst.b	d0
	beq.s	.f
	moveq	#39, d2
.l:	cmp.b	(a0,d2.w), d0
	bne.s	.p
	add.b	(a1,d2.w), d1
.p:	dbf	d2, .l
.f:	movem.l	(sp)+, d2/a0-a1
	rts

; d0.b = item, d1.w = quantos -> d1.w = quantos entraram (o teto e 20; sem casa livre para item novo, nenhum). So d1 muda.
It_Soma:
	movem.l	d2-d3/a0-a2, -(sp)
	bsr.w	It_Acerta
	tst.b	d0
	beq.s	.nada
	lea	(Inventory).w, a0
	lea	(It_Qtd).l, a1
	lea	(It_Somb).l, a2
	moveq	#0, d2
.l:	cmp.b	(a0,d2.w), d0
	beq.s	.tem
	addq.w	#1, d2
	cmpi.w	#40, d2
	bne.s	.l
	moveq	#0, d2
.v:	tst.b	(a0,d2.w)
	beq.s	.nova
	addq.w	#1, d2
	cmpi.w	#40, d2
	bne.s	.v
.nada:	moveq	#0, d1
	bra.s	.fim
.nova:	tst.w	d1
	beq.s	.fim
	move.b	d0, (a0,d2.w)
	move.b	d0, (a2,d2.w)
	clr.b	(a1,d2.w)
.tem:	moveq	#It_MAX, d3
	sub.b	(a1,d2.w), d3
	bcc.s	.c
	moveq	#0, d3
.c:	cmp.w	d3, d1
	bls.s	.ok
	move.w	d3, d1
.ok:	add.b	d1, (a1,d2.w)
.fim:	movem.l	(sp)+, d2-d3/a0-a2
	rts

; Z = 1 se nao ha casa livre. Preserva tudo.
It_TemCasa:
	movem.l	d0/a0, -(sp)
	lea	(Inventory).w, a0
	moveq	#39, d0
.v:	tst.b	(a0)+
	dbeq	d0, .v
	seq	d0
	tst.b	d0
	movem.l	(sp)+, d0/a0
	rts

; ================================================================ loja
; Em Plus_LojaSim, no lugar da contagem de casas. Z = 1: nao cabe (o jogo diz que a mochila esta cheia).
; Cabendo, ($E3FA) = casa do item e, havendo dinheiro, as unidades ja entram aqui (o jogo so reescreve o mesmo item na casa).
It_LojaCabe:
	movem.l	d1-d3/a0, -(sp)
	bsr.w	ItN_Item
	bsr.w	It_Total
	cmpi.w	#It_MAX, d1
	bcc.s	.cheio
	lea	(Inventory).w, a0
	moveq	#0, d3
	tst.w	d1
	beq.s	.livre
.p:	cmp.b	(a0,d3.w), d0
	beq.s	.casa
	addq.w	#1, d3
	cmpi.w	#40, d3
	bne.s	.p
	moveq	#0, d3
.livre:	tst.b	(a0,d3.w)
	beq.s	.casa
	addq.w	#1, d3
	cmpi.w	#40, d3
	bne.s	.livre
.cheio:	clr.b	(It_LojaN).l
	moveq	#0, d0
	bra.s	.fim
.casa:	move.w	d3, ($FFFFE3FA).w
	moveq	#0, d3
	move.w	($FFFFE3F8).w, d3
	cmp.l	(Current_Money).w, d3
	bhi.s	.semgrana		; o jogo vai dizer quanto falta
	moveq	#0, d1
	move.b	(It_LojaN).l, d1
	addq.w	#1, d1
	bsr.w	It_Soma
.semgrana:
	clr.b	(It_LojaN).l
	moveq	#1, d0
.fim:	movem.l	(sp)+, d1-d3/a0
	rts

; ================================================================ bau
; Em FieldRoutine_ItemFound, no lugar de moveq #0,d0 / move.b (Found_Item).w,d0. Com 20 daquele item, avisa e sai sem
; abrir nem marcar o bau: o item fica la.
It_BauPode:
	moveq	#0, d0
	move.b	(Found_Item).w, d0
	tst.b	(Found_Item_Type).w
	bne.s	.ok
	move.l	d1, -(sp)
	bsr.w	It_Total
	cmpi.w	#It_MAX, d1
	movem.l	(sp)+, d1
	bcs.s	.ok
	addq.l	#4, sp
	move.w	#0, d0
	move.b	#2, (Window_Render_Mode).w
	jsr	(Window_Create).l
	movea.l	(Win_Group_Start_Addr).w, a0
	move.w	(Window_Index).w, d0
	lsl.w	#3, d0
	lea	(a0,d0.w), a0
	move.b	2(a0), d0
	move.b	3(a0), d1
	addq.w	#1, d0
	addq.w	#1, d1
	move.w	#$C000, d2
	move.w	#0, d3
	moveq	#1, d4
	lea	(It_Tx).l, a0
	jsr	(Opc_Par).l
	jsr	(LoadWindowTiles).l
	jmp	(loc_66E48).l		; espera o botao, fecha e volta ao mapa
.ok:	rts
	include	"general/tables/wincharset.asm"
It_TxEN:	dc.b	"Limit: 20 per item.", $FE
It_TxPT:	dc.b	"Limite: 20 por item", $FE
It_TxES:	dc.b	"L", $5F, "mite: 20 por objeto", $FE
	charset
	even
It_Tx:	dc.l	It_TxEN, It_TxPT, It_TxES

; No lugar da contagem de casas: o jogo segue com bcs (cabe). Cabe se ja ha uma pilha dele ou se ha casa livre.
It_BauCabe:
	move.l	d1, -(sp)
	move.b	($FFFFE3FF).w, d0
	bsr.w	It_Total
	tst.w	d1
	movem.l	(sp)+, d1
	bne.s	.cabe
	bsr.w	It_TemCasa
	bne.s	.cabe
	moveq	#40, d0
	bra.s	.f
.cabe:	moveq	#0, d0
.f:	cmpi.w	#40, d0
	rts
; No lugar de por o item achado na primeira casa livre. Preserva tudo.
It_BauDa:
	movem.l	d0-d1, -(sp)
	move.b	($FFFFE3FF).w, d0
	moveq	#1, d1
	bsr.w	It_Soma
	movem.l	(sp)+, d0-d1
	rts
It_BauTroca:				; depois da troca com a mochila cheia; a0 = Inventory, como o jogo deixava
	bsr.s	It_BauDa
	lea	(Inventory).w, a0
	rts

; ================================================================ item que o inimigo deixa
; Em Battle_CheckItemDrop, no lugar de olhar a ultima casa. Com 20 daquele item, nao cai nada.
It_DropCabe:
	movem.l	d0-d1, -(sp)
	move.b	(Dropped_Item).l, d0
	bsr.w	It_Total
	cmpi.w	#It_MAX, d1
	bcs.s	.menos
	subq.w	#1, ($FFFF4190).l
	bra.s	.fim
.menos:	tst.w	d1
	bne.s	.fim
	bsr.w	It_TemCasa
	bne.s	.fim
	addq.w	#2, ($FFFF4190).l	; 40 itens diferentes: a troca do jogo
.fim:	movem.l	(sp)+, d0-d1
	rts
It_Drop:				; no lugar de escrever Dropped_Item numa casa. Preserva tudo.
	movem.l	d0-d1, -(sp)
	move.b	(Dropped_Item).l, d0
	moveq	#1, d1
	bsr.w	It_Soma
	movem.l	(sp)+, d0-d1
	rts

; ================================================================ batalha: quantas unidades do item d4 ninguem marcou
; -> d2.w. d3 e a0 mudam, como no laco que havia.
PB_ItemSobra:
	movem.l	d0-d1/a1, -(sp)
	moveq	#0, d2
	moveq	#0, d3
	lea	(Inventory).w, a0
.ci:	addq.b	#1, d3
	cmp.b	(a0)+, d4
	bne.s	.cp
	lea	(It_Qtd-1).l, a1
	moveq	#0, d0
	move.b	(a1,d3.w), d0
	lea	(Macro_Item_Slot_1).w, a1
	moveq	#4, d1
.m:	cmp.b	(a1)+, d3
	bne.s	.mp
	subq.w	#1, d0
.mp:	dbf	d1, .m
	tst.w	d0
	ble.s	.cp
	add.w	d0, d2
.cp:	cmpi.b	#40, d3
	bne.s	.ci
	movem.l	(sp)+, d0-d1/a1
	rts

; ================================================================ save: as quantidades de cada slot
It_SramEnde:				; d7 = slot -> d0.w
	move.w	d7, d0
	mulu.w	#$30, d0
	addi.w	#SvO_Itens, d0
	rts
It_SramConta:				; a1 = bloco -> d0.w
	movem.l	d1-d2/a0, -(sp)
	lea	4(a1), a0
	move.w	#It_Magico, d0
	moveq	#0, d1
	moveq	#39, d2
.l:	move.b	(a0)+, d1
	add.w	d1, d0
	rol.w	#1, d0
	dbf	d2, .l
	movem.l	(sp)+, d1-d2/a0
	rts
; d7 = slot, d6 = soma do slot. Preserva tudo.
It_SramGrava:
	movem.l	d0-d1/a0-a1, -(sp)
	lea	-$30(sp), sp
	movea.l	sp, a1
	move.w	#It_Magico, (a1)+
	move.w	d6, (a1)+
	lea	(It_Qtd).l, a0
	moveq	#9, d0
.c:	move.l	(a0)+, (a1)+
	dbf	d0, .c
	movea.l	sp, a1
	bsr.w	It_SramConta
	move.w	d0, $2C(a1)
	clr.w	$2E(a1)
	bsr.w	It_SramEnde
	moveq	#$C, d1
	jsr	(Sram_Grava).l
	lea	$30(sp), sp
	movem.l	(sp)+, d0-d1/a0-a1
	rts
; d7 = slot, d2 = soma do slot que esta na RAM. Sem bloco, ou de outro save (os de antes da v0.12): uma unidade por casa, e
; as casas repetidas viram pilha. Preserva tudo.
It_SramLe:
	movem.l	d0-d1/a0-a2, -(sp)
	bsr.w	It_Zera
	lea	-$30(sp), sp
	movea.l	sp, a1
	bsr.w	It_SramEnde
	moveq	#$C, d1
	jsr	(Sram_Le).l
	cmpi.w	#It_Magico, (a1)
	bne.s	.sem
	cmp.w	2(a1), d2
	bne.s	.sem
	bsr.w	It_SramConta
	cmp.w	$2C(a1), d0
	bne.s	.sem
	lea	4(a1), a0
	lea	(It_Qtd).l, a2
	moveq	#9, d0
.c:	move.l	(a0)+, (a2)+
	dbf	d0, .c
.sem:	lea	$30(sp), sp
	lea	(Inventory).w, a0
	lea	(It_Qtd).l, a1
	lea	(It_Somb).l, a2
	moveq	#39, d0
.s:	move.b	(a0)+, d1
	move.b	d1, (a2)+
	beq.s	.s0
	move.b	(a1), d1
	beq.s	.s1
	cmpi.b	#It_MAX, d1
	bls.s	.sp
.s1:	move.b	#1, (a1)
	bra.s	.sp
.s0:	clr.b	(a1)
.sp:	addq.l	#1, a1
	dbf	d0, .s
	bsr.w	It_Refaz		; junta as casas repetidas
	bsr.w	It_Compacta
	movem.l	(sp)+, d0-d1/a0-a2
	rts
