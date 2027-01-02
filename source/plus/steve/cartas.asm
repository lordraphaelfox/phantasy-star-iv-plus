; Cartas do grupo com o rosto de cada um, por cima da janela do jogo. A arte sai de tools/plus_cartas.py. Só leem o estado do jogo.
; Até 3 no grupo: cartas de 124 px, HP e TP com o máximo. Com 4 ou 5: 78 px, só o valor de agora.
; Aparecem enquanto as células de HP e TP da janela estiverem na tela; se outra janela passar por cima, fica a tela do jogo.

	include	"plus/steve/cartas_end.asm"
Ct_Y		= 168
Ct_Buf		= St_RAM+$160		; 32 bytes: número por extenso
Ct_Xt		= St_RAM+$180		; word: x do texto da carta
Ct_Dir		= St_RAM+$182		; word: margem direita
Ct_Larga	= St_RAM+$184		; byte: 1 = cartas largas
Ct_Nomes	= St_RAM+$190		; 5 x (comando.b, id.b, idioma.b, 1; endereço.l): achar o nome percorre a tabela do jogo
Ct_Feita	= St_RAM+$1BC		; byte: carta já refeita neste quadro
St_Fica		= St_RAM+$1BE		; byte: a batalha acabou de sair do ar
Ct_Copia	= $818000		; 5 blocos, um por casa: o que a carta mostra (4 longs), nº de comandos (word em +16) e os comandos (+32)
Ct_Bloco	= $640
Ct_Sem		= PlusRes_RAM+$06	; byte (testes): 1 = sem cartas

; a2 = texto (fim >= $80, $7F + n = acento), d1 = x, d2 = y, d5 = paleta, d6 = x limite. -> d1. Estraga d0, d3, a0, a2
St_Texto:
	moveq	#0, d0
	move.b	(a2)+, d0
	bmi.s	.fim
	cmpi.b	#$7F, d0
	bne.s	.letra
	move.b	(a2)+, d0
	cmpi.b	#5, d0
	bhi.s	St_Texto
	addi.w	#128, d0
	moveq	#0, d3
	bra.s	.poe
.letra:
	lea	(Ct_LargLetra).l, a0
	moveq	#0, d3
	move.b	(a0,d0.w), d3
	tst.b	d0
	beq.s	.anda
.poe:
	add.w	d1, d3
	cmp.w	d6, d3
	bgt.s	.fim
	sub.w	d1, d3
	lea	(StC_Letra).l, a0
	bsr.w	St_Cmd
	move.w	d0, -32+18(a3)
	move.w	d1, d0
	lsl.w	#4, d0
	move.w	d0, -32+8(a3)
	move.w	d2, d0
	lsl.w	#4, d0
	move.w	d0, -32+10(a3)
	move.l	d5, -32+24(a3)
.anda:
	add.w	d3, d1
	bra.s	St_Texto
.fim:
	rts

; d0 = número (0-999) -> escrito antes de a2 (que recua)
St_PoeNum:
	andi.l	#$FFFF, d0
.d:
	divu.w	#10, d0
	swap	d0
	addi.b	#27, d0
	move.b	d0, -(a2)
	clr.w	d0
	swap	d0
	tst.w	d0
	bne.s	.d
	rts

; d3 = agora, d4 = máximo, d2 = y, d5 = cor da barra (00RRGGBB)
St_Medidor:
	tst.w	d3
	bpl.s	.pos
	moveq	#0, d3
.pos:
	movem.l	d2-d5, -(sp)
	lea	(Ct_Buf+31).l, a2
	st	(a2)
	tst.b	(Ct_Larga).l
	beq.s	.so
	move.w	d4, d0
	bsr.s	St_PoeNum
	move.b	#126, -(a2)
.so:
	move.w	d3, d0
	bsr.s	St_PoeNum
	; alinhado à direita
	move.w	(Ct_Dir).l, d1
	movea.l	a2, a1
	lea	(Ct_LargLetra).l, a0
.mede:
	moveq	#0, d0
	move.b	(a1)+, d0
	bmi.s	.medido
	move.b	(a0,d0.w), d0
	sub.w	d0, d1
	bra.s	.mede
.medido:
	move.l	#Ct_PalBranco, d5
	move.w	d3, d0
	add.w	d0, d0
	add.w	d0, d0
	cmp.w	d4, d0
	bhi.s	.saudavel
	move.l	#Ct_PalOuro, d5
.saudavel:
	move.w	#1000, d6
	bsr.w	St_Texto
	movem.l	(sp)+, d2-d5
	; barra
	move.w	(Ct_Dir).l, d1
	sub.w	(Ct_Xt).l, d1
	tst.w	d4
	ble.s	.fim
	cmp.w	d4, d3
	bls.s	.cabe
	move.w	d4, d3
.cabe:
	mulu.w	d3, d1
	divu.w	d4, d1
	bne.s	.tem
	tst.w	d3
	beq.s	.fim
	moveq	#1, d1
.tem:
	StCmd	StC_Clarao
	move.w	(Ct_Xt).l, -32+4(a3)
	addq.w	#8, d2
	move.w	d2, -32+6(a3)
	move.w	d1, -32+8(a3)
	move.w	#2, -32+10(a3)
	lsl.l	#8, d5
	st	d5
	move.l	d5, -32+12(a3)
	move.l	d5, -32+16(a3)
.fim:
	rts

St_Cartas:
	tst.b	(Ct_Sem).l
	bne.w	.nada
	tst.b	(PB_Modo).l
	bne.w	.nada				; 3 botões: os comandos do jogo ficam dentro da carta
	tst.w	(Vehicle_Index).w
	bne.w	.nada
	; a janela está mesmo na tela?
	lea	(Current_Party_Slots).w, a0
	lea	(PB_CartaPos).l, a1
	moveq	#0, d7
.confere:
	tst.b	(a0,d7.w)
	bmi.s	.contado
	move.w	d7, d0
	add.w	d0, d0
	movea.w	(a1,d0.w), a2
	move.w	$100(a2), d0
	andi.w	#$7FF, d0
	cmpi.w	#$6F8, d0
	bne.w	.nada
	move.w	$180(a2), d0
	andi.w	#$7FF, d0
	cmpi.w	#$6FA, d0
	bne.w	.nada
	addq.w	#1, d7
	cmpi.w	#5, d7
	bne.s	.confere
.contado:
	tst.w	d7
	beq.w	.nada
	cmpi.w	#4, d7
	scs	(Ct_Larga).l
	clr.b	(Ct_Feita).l
	StCmd	StC_Clarao			; faixa
	move.l	#(-160)<<16|(Ct_Y-2), -32+4(a3)
	move.l	#640<<16|(224-Ct_Y+2), -32+8(a3)
	move.l	#$101A48FF, -32+12(a3)
	move.l	#$060A20FF, -32+16(a3)
	moveq	#0, d7
.casa:
	lea	(Current_Party_Slots).w, a0
	moveq	#0, d4
	move.b	(a0,d7.w), d4
	bmi.w	.escurece
	cmpi.b	#2, (PB_Fase).l			; na rodada, confere metade das cartas por quadro; a outra metade repete a do quadro anterior
	bne.s	.confereja
	move.w	d7, d0
	add.b	(St_Tempo+3).l, d0
	btst	#0, d0
	beq.s	.confereja
	move.w	d7, d5
	mulu.w	#Ct_Bloco, d5
	lea	(Ct_Copia).l, a2
	adda.l	d5, a2
	tst.b	3(a2)
	beq.s	.confereja
	cmp.b	(a2), d4
	beq.w	.usa
.confereja:
	move.w	d4, d0
	lsl.w	#7, d0
	lea	(Character_Stats).w, a4
	adda.w	d0, a4
	; o que esta carta tem de mostrar
	move.w	d4, d0
	lsl.w	#8, d0
	move.b	status(a4), d0
	swap	d0
	clr.w	d0
	tst.b	(Ct_Larga).l
	beq.s	.f1
	addq.w	#1, d0
.f1:
	btst	d7, (PB_Combo).l
	beq.s	.f2
	addq.w	#2, d0
.f2:
	cmpi.b	#1, (Opc_Idioma).l
	bcs.s	.f3
	addq.w	#4, d0
	cmpi.b	#2, (Opc_Idioma).l
	bne.s	.f3
	addi.w	#$20-4, d0
.f3:
	moveq	#$11, d1			; veneno e selo revezam com a ação
	and.b	status(a4), d1
	beq.s	.f4
	btst	#6, (St_Tempo+3).l
	beq.s	.f4
	addq.w	#8, d0
.f4:
	bsr.w	.eleito
	bne.s	.f5
	addi.w	#$10, d0
.f5:
	lsl.w	#8, d0
	move.b	#1, d0
	move.w	curr_hp(a4), d1
	swap	d1
	move.w	max_hp(a4), d1
	move.w	curr_tp(a4), d2
	swap	d2
	move.w	max_tp(a4), d2
	move.w	d7, d3
	add.w	d3, d3
	add.w	d3, d3
	lea	(Battle_Command_Data).l, a0
	move.w	(a0,d3.w), d3
	andi.l	#$FFFF, d3
	move.w	d7, d5
	mulu.w	#Ct_Bloco, d5
	lea	(Ct_Copia).l, a2
	adda.l	d5, a2
	cmp.l	(a2), d0
	bne.s	.mudou
	cmp.l	4(a2), d1
	bne.s	.mudou
	cmp.l	8(a2), d2
	bne.s	.mudou
	cmp.l	12(a2), d3
	beq.s	.usa
.mudou:
	tst.b	(Ct_Feita).l			; uma por quadro; a outra espera com o que mostrava, se for da mesma pessoa
	beq.s	.refaz
	move.l	(a2), d5
	eor.l	d0, d5
	andi.l	#$FF0001FF, d5
	bne.s	.refaz
.usa:
	moveq	#0, d4
	move.w	16(a2), d4
	lsl.w	#5, d4
	lea	(STEVE+$40).l, a0
	lea	32(a2), a2
	move.l	a2, (a0)
	move.l	a3, 4(a0)
	move.l	d4, 8(a0)
	move.w	#10, $24(a0)			; o motor copia
	adda.w	d4, a3
	bra.w	.outra
.refaz:
	st	(Ct_Feita).l
	movem.l	d0-d3, (a2)
	movem.l	a2-a3, -(sp)
	; lugar
	move.w	d7, d1
	add.w	d1, d1
	StCmd	StC_Letra
	clr.l	-32+24(a3)
	move.w	d4, -32+18(a3)
	tst.b	(Ct_Larga).l
	beq.s	.fina
	move.w	.xlarga(pc,d1.w), d1
	move.l	#Ct_ArteLarga, -32+4(a3)
	moveq	#50, d2
	moveq	#120, d3
	bra.s	.lugar
.xlarga:	dc.w	98, -30, 226, 98, 98
.xfina:	dc.w	121, 41, 201, -39, 281
.fina:
	move.w	.xfina(pc,d1.w), d1
	move.l	#Ct_ArteFina, -32+4(a3)
	moveq	#41, d2
	moveq	#74, d3
.lugar:
	add.w	d1, d2
	move.w	d2, (Ct_Xt).l
	add.w	d1, d3
	move.w	d3, (Ct_Dir).l
	move.w	d1, d0
	lsl.w	#4, d0
	move.w	d0, -32+8(a3)
	move.w	#Ct_Y*16, -32+10(a3)
	tst.w	curr_hp(a4)
	bgt.s	.vivo
	move.l	#$20081090, -32+20(a3)		; caído: rosto apagado
.vivo:
	bsr.w	.destaque
	; ação, ou o estado que a impede
	bsr.w	.acao
	beq.s	.semacao
	move.w	(Ct_Xt).l, d1
	move.w	(Ct_Dir).l, d6
	addq.w	#2, d6
	move.w	#Ct_Y+12, d2
	bsr.w	St_Texto
.semacao:
	move.w	curr_hp(a4), d3
	move.w	max_hp(a4), d4
	move.w	#Ct_Y+23, d2
	move.l	#$0068E078, d5
	move.w	d3, d0
	add.w	d0, d0
	add.w	d0, d0
	cmp.w	d4, d0
	bgt.s	.verde
	move.l	#$00F05838, d5
.verde:
	bsr.w	St_Medidor
	move.w	curr_tp(a4), d3
	move.w	max_tp(a4), d4
	move.w	#Ct_Y+34, d2
	move.l	#$0060A8F8, d5
	bsr.w	St_Medidor
	movem.l	(sp)+, a0/a2
	; a0 = bloco, a2 = onde a carta começou na lista
	move.l	a3, d4
	sub.l	a2, d4
	lsr.l	#5, d4
	move.w	d4, 16(a0)
	subq.w	#1, d4
	lea	32(a0), a0
.guarda:
	movem.l	(a2)+, d0-d3
	movem.l	d0-d3, (a0)
	movem.l	(a2)+, d0-d3
	movem.l	d0-d3, 16(a0)
	lea	32(a0), a0
	dbf	d4, .guarda
.outra:
	addq.w	#1, d7
	cmpi.w	#5, d7
	bne.w	.casa
.escurece:	; a imagem não passa pela paleta: acompanha o escurecer das janelas
	lea	(Palette_Table_Buffer+$60).w, a0
	lea	(Palette_Table_Buffer_2+$60).w, a1
	rept 8
	cmpm.l	(a0)+, (a1)+
	bne.s	.soma
	endm
	rts					; iguais: nada escurecendo
.soma:
	lea	(Palette_Table_Buffer+$60).w, a0
	lea	(Palette_Table_Buffer_2+$60).w, a1
	moveq	#0, d0
	moveq	#0, d1
	moveq	#15, d2
.cor:
	move.w	(a0)+, d3
	andi.w	#$0EE, d3
	add.w	d3, d0
	move.w	(a1)+, d3
	andi.w	#$0EE, d3
	add.w	d3, d1
	dbf	d2, .cor
	cmp.w	d1, d0
	bcc.s	.nada
	mulu.w	#255, d0
	divu.w	d1, d0
	not.b	d0				; 255 - brilho
	StCmd	StC_Clarao
	move.l	#(-160)<<16|(Ct_Y-2), -32+4(a3)
	move.l	#640<<16|(224-Ct_Y+2), -32+8(a3)
	clr.l	-32+12(a3)
	clr.l	-32+16(a3)
	move.b	d0, -32+15(a3)
	move.b	d0, -32+19(a3)
	tst.b	(St_Fica).l			; com o menu da derrota: a tela toda
	beq.s	.nada
	tst.w	(Mn_N).l
	beq.s	.nada
	move.l	#(-160)<<16, -32+4(a3)
	move.l	#640<<16|224, -32+8(a3)
.nada:
	rts

; d7 = casa -> Z = quem escolhe, ou o aliado mirado. Estraga d2
.eleito:
	cmpi.b	#1, (PB_Fase).l
	bne.s	.e2
	move.b	(PB_Cur).l, d2
	cmpi.b	#EST_ALIADO, (PB_Est).l
	bne.s	.e1
	move.b	(PB_Aliado).l, d2
.e1:
	cmp.b	d2, d7
.e2:
	rts

; borda acesa. d1 = x da carta, d7 = casa
.destaque:
	bsr.s	.eleito
	bne.s	.semborda
	move.w	(Ct_Dir).l, d3
	addq.w	#4, d3
	sub.w	d1, d3				; largura
	move.w	d1, d0
	move.w	#Ct_Y, d2
	move.w	#2, d4
	bsr.s	.traco
	move.w	#Ct_Y+46, d2
	bsr.s	.traco
	move.w	#Ct_Y, d2
	move.w	d3, d5
	moveq	#2, d3
	move.w	#48, d4
	bsr.s	.traco
	add.w	d5, d1
	subq.w	#2, d1
	bsr.s	.traco
.semborda:
	rts
.traco:
	StCmd	StC_Clarao
	movem.w	d1-d4, -32+4(a3)
	move.l	#$FFD860FF, -32+12(a3)
	move.l	#$FFB030FF, -32+16(a3)
	rts

; a4 = personagem, d7 = casa -> a2 = texto, d5 = paleta, Z = nada
.acao:
	move.b	status(a4), d1
	lea	(Ct_Estados).l, a1
.estado:
	move.b	(a1)+, d0
	beq.s	.semestado
	moveq	#0, d2
	move.b	(a1)+, d2
	and.b	d1, d0
	beq.s	.estado
	btst	#6, (St_Tempo+3).l		; veneno e selo deixam agir: revezam com a ação
	beq.s	.mostra
	cmpi.b	#36, d2
	bcc.s	.semestado
.mostra:
	lea	(Ct_EstadoTxt).l, a0
	adda.w	d2, a0
	jsr	(Opc_Par).l
	movea.l	a0, a2
	move.l	#Ct_PalOuro, d5
	moveq	#1, d0
	rts
.semestado:
	move.l	#Ct_PalAzul, d5
	btst	d7, (PB_Combo).l
	beq.s	.semcombo
	moveq	#PB_T_Combos, d2
	bra.s	.fixo
.semcombo:
	lea	(Battle_Command_Data).l, a0
	move.w	d7, d0
	add.w	d0, d0
	add.w	d0, d0
	adda.w	d0, a0
	moveq	#0, d3
	move.b	(a0)+, d3
	beq.s	.zero
	moveq	#0, d4
	move.b	(a0), d4
	moveq	#PB_T_Defender, d2
	cmpi.b	#5, d3
	beq.s	.fixo
	bhi.s	.zero
	move.b	d3, d0
	lsl.w	#8, d0
	move.b	d4, d0
	swap	d0
	move.b	(Opc_Idioma).l, d0
	lsl.w	#8, d0
	move.b	#1, d0
	lea	(Ct_Nomes).l, a1
	move.w	d7, d1
	lsl.w	#3, d1
	adda.w	d1, a1
	cmp.l	(a1), d0
	beq.s	.sabido
	move.l	d0, (a1)
	jsr	(PB_NomeAcao).l
	move.l	a0, 4(a1)
.sabido:
	movea.l	4(a1), a0
	bra.s	.nome
.fixo:
	jsr	(PB_TextoPtr).l
.nome:
	movea.l	a0, a2
	moveq	#1, d0
	rts
.zero:
	moveq	#0, d0
	rts

Ct_Estados:	; bits de status, deslocamento em Ct_EstadoTxt; a ordem é a do jogo (morto, paralisado, dormindo, técnicas seladas, veneno)
	dc.b	$44, 0, $02, 12, $28, 24, $10, 48, $01, 36, 0
	even
Ct_EstadoTxt:
	dc.l	Ct_E1, Ct_P1, Ct_S1, Ct_E2, Ct_P2, Ct_S2, Ct_E3, Ct_P3, Ct_S3, Ct_E4, Ct_P4, Ct_P4, Ct_E5, Ct_P5, Ct_S5
_ct macro texto
	irpc	L, texto
	if ("L">="A")&&("L"<="Z")
	dc.b	"L"-64
	else
	dc.b	"L"-97+57
	endif
	endm
	dc.b	$FF
	endm
Ct_E1:	_ct	"Down"
Ct_P1:	_ct	"Fora"
Ct_E2:	_ct	"Numb"
Ct_P2:	_ct	"Travado"
Ct_E3:	_ct	"Asleep"
Ct_P3:	_ct	"Dorme"
Ct_E4:	_ct	"Poison"
Ct_P4:	_ct	"Veneno"
Ct_E5:	_ct	"Sealed"
Ct_P5:	_ct	"Selado"
Ct_S1:	_ct	"Caido"
Ct_S2:	_ct	"Inmovil"
Ct_S3:	_ct	"Duerme"
Ct_S5:	_ct	"Sellado"
	even
StC_Letra:	St_C $03,0,0,255
	dc.l	Ct_ArteFonte
	dc.w	0, 0, 256, 256, 0, 0
	dc.l	0, 0, 0
Ct_PalBranco:	dc.l	0, $FFFFFFFF, $FF0A1238
Ct_PalAzul:	dc.l	0, $FFA8C8FF, $FF0A1238
Ct_PalOuro:	dc.l	0, $FFFFD860, $FF0A1238
Ct_LargLetra:	binclude "plus/steve/cartas_larg.bin"
	even
