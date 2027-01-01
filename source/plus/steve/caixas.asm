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

; ---------------------------------------------------------------- v0.16: as caixas do jogo saem, entram as nossas
; Todo mapa de janela passa por PlaneMapToRAM (a0 = origem, a1 = destino no plano, d1 x d2 células) ou PlaneMapToRAM2 (d3 = célula).
Cx_LOG	= $8E8000		; só na ROM de teste: registro das cópias na batalha (16 bytes: quem chamou, a0, a1, d1.b d2.b, rotina 2)
Cx_Mapa:
	cmpi.w	#$14, (Game_Mode_Index).w
	bne.s	.copia
	bsr.w	Cx_Filtro			; na batalha as caixas do jogo não chegam ao plano
	bcs.s	.nada
.copia:
	ifdef TESTE
	bsr.w	Cx_Anota
	endif
	movem.l	d0-d2/a0-a2, -(sp)
	subq.w	#1, d1
	jmp	(PlaneMapToRAM_Volta).l
.nada:
	rts
Cx_Mapa2:
	ifdef TESTE
	bsr.s	Cx_Anota
	endif
	movem.l	d0-d2/a0-a2, -(sp)
	subq.w	#1, d1
	jmp	(PlaneMapToRAM2_Volta).l
	ifdef TESTE
Cx_Anota:
	cmpi.w	#$14, (Game_Mode_Index).w
	bne.s	.fim
	movem.l	d0/a2, -(sp)
	move.l	#'CxLg', (Cx_LOG-10).l
	move.l	#'MaRk', (Cx_LOG-6).l
	moveq	#0, d0
	move.w	(Cx_LOG-2).l, d0
	cmpi.w	#$7F0, d0
	bcc.s	.cheio
	addq.w	#1, (Cx_LOG-2).l
	lsl.l	#4, d0
	lea	(Cx_LOG).l, a2
	adda.l	d0, a2
	move.l	12(sp), (a2)+			; quem chamou (depois de d0, a2 e do retorno deste bsr)
	move.l	a0, (a2)+
	move.l	a1, (a2)+
	move.b	d1, (a2)+
	move.b	d2, (a2)+
	move.w	(Battle_Routine_2).l, (a2)+
.cheio:
	movem.l	(sp)+, d0/a2
.fim:
	rts
	endif

; ---------------------------------------------------------------- o número do dano e da cura (v0.16)
; A caixa de número do jogo continua a existir por dentro (é ela que segura o tempo e tira o HP), mas é escrita na linha 29 do plano,
; que não aparece (Cx_Onde, no lugar de loc_29B4). O que se vê é o nosso número: comando TEXTO do núcleo (versão 2), fonte Cx_FonteNum,
; ao lado de quem recebe, com a batida (entra grande e translúcido, assenta, fica, some subindo).
Cx_Nums		= $8E1400		; 9 x 16: quando nasceu.l (contador de quadros do núcleo; 0 = nada), tipo.b, forte.b, 2 livres, texto (até 7 + 0)
Cx_NUMDURA	= 61
Cx_RECNUM	= $80000000+Cx_Nums-$800000

; No lugar do começo de loc_29B4: a4 = lutador -> a1 = onde a caixa de número dele é escrita. Linha 29, 5 células por lutador.
Cx_Onde:
	move.w	a4, d0
	subi.w	#$4400, d0
	lsr.w	#6, d0
	mulu.w	#10, d0
	lea	($FFFF8E80).w, a1
	adda.w	d0, a1
	rts

; Chamado de Mv_DanoJogo: a0 = tabela ($FFFF415A dano, d6 = lutador de 0; $FFFF4158 cura, d6 de 1), d1 = valor. Preserva tudo.
Cx_NumNovo:
	movem.l	d0-d3/a0-a1, -(sp)
	move.w	d6, d2
	moveq	#2, d3				; cura
	cmpa.l	#$FFFF4158, a0
	bne.s	.dano
	subq.w	#1, d2
	cmpi.w	#$032E, (Current_Command).l	; a habilidade que devolve TP
	bne.s	.tipo
	moveq	#3, d3
	bra.s	.tipo
.dano:
	moveq	#0, d3
	cmpi.w	#5, d2
	bcc.s	.tipo
	moveq	#1, d3
.tipo:
	cmpi.w	#9, d2
	bcc.s	.fim
	tst.w	d1
	ble.s	.fim
	move.w	d2, d0
	lsl.w	#4, d0
	lea	(Cx_Nums).l, a1
	adda.w	d0, a1
	move.l	(STEVE+$18).l, d0
	bne.s	.tem
	moveq	#1, d0
.tem:
	move.l	d0, (a1)+
	move.b	d3, (a1)+
	lea	($FFFF4150).l, a0
	cmpi.b	#1, (a0,d2.w)			; acerto crítico
	seq	d0
	cmpi.b	#2, d3
	bcs.s	.forte
	moveq	#0, d0
.forte:
	move.b	d0, (a1)+
	addq.l	#2, a1
	; o número em letras, sem zeros à esquerda
	moveq	#0, d0
	move.w	d1, d0
	moveq	#0, d3				; já saiu algum algarismo
	lea	.pot(pc), a0
.alg:
	move.w	(a0)+, d2
	beq.s	.ult
	divu.w	d2, d0
	tst.w	d0
	bne.s	.poe
	tst.w	d3
	beq.s	.pula
.poe:
	moveq	#1, d3
	addi.b	#'0', d0
	move.b	d0, (a1)+
.pula:
	clr.w	d0
	swap	d0
	bra.s	.alg
.ult:
	addi.b	#'0', d0
	move.b	d0, (a1)+
	clr.b	(a1)
.fim:
	movem.l	(sp)+, d0-d3/a0-a1
	rts
.pot:	dc.w	10000, 1000, 100, 10, 0

; a3 = fim da lista: por cima de tudo na batalha. Preserva o resto.
Cx_Sobre:
	cmpi.b	#2, (St_Desliga).l		; teste_steve: a lista sem nada nosso por cima
	beq.w	Cx_SobreFim
	movem.l	d0-d7/a0-a2/a4, -(sp)
	bsr.w	Cx_Nova
	lea	(Cx_Nums).l, a4
	moveq	#0, d7
.num:
	move.l	(a4), d0
	beq.w	.prox
	move.l	(STEVE+$18).l, d4
	sub.l	d0, d4				; idade em quadros
	cmpi.l	#Cx_NUMDURA, d4
	bcs.s	.vivo
	clr.l	(a4)
	bra.w	.prox
.vivo:
	; onde: ao lado de quem recebe, pela câmera dele
	cmpi.w	#5, d7
	bcc.s	.inimigo
	tst.w	(Vehicle_Index).w
	beq.s	.heroi
	move.w	#160, d1			; o veículo
	move.w	#104, d2
	lea	(St_CamE).l, a1
	bra.s	.camera
.heroi:
	move.w	d7, d0
	lsl.w	#6, d0
	lea	(Obj_Fighters).l, a0
	move.w	fighter_x_pos(a0,d0.w), d1	; quem apanha sai da casa: o jogo o põe na coluna de (x - 152) / 8
	subi.w	#152-24-20, d1
	cmpi.w	#320, d1
	bcs.s	.emcasa
	move.w	d7, d0
	add.w	d0, d0
	lea	(Cx_Col).l, a0
	move.w	(a0,d0.w), d1
	lsl.w	#3, d1
	addi.w	#24+20, d1
.emcasa:
	move.w	#124, d2
	lea	(St_CamP).l, a1
	bra.s	.camera
.inimigo:
	move.w	d7, d0
	lsl.w	#6, d0
	lea	(Obj_Fighters).l, a0
	move.w	fighter_x_pos(a0,d0.w), d1
	subi.w	#$80-26, d1
	move.w	#58, d2
	lea	(St_CamE).l, a1
.camera:
	jsr	(St_NaCamera).l			; d1, d2 em 1/16
	move.w	d4, d0
	add.w	d0, d0
	add.w	d4, d0
	add.w	d0, d0
	lea	Cx_Batida(pc), a0
	adda.w	d0, a0
	move.w	(a0)+, d5			; escala
	move.w	(a0)+, d6			; alfa
	add.w	(a0)+, d2
	tst.b	5(a4)
	beq.s	.comum
	mulu.w	#360, d5			; golpe forte: 40% maior
	lsr.l	#8, d5
.comum:
	move.w	d5, d0
	mulu.w	#Cx_NUMH*8, d0			; metade da altura, em 1/16, na escala
	lsr.l	#8, d0
	sub.w	d0, d2
	StCmd	StC_Num
	move.b	d6, -32+3(a3)
	move.l	a4, d0
	addi.l	#Cx_RECNUM-Cx_Nums+8, d0
	move.l	d0, -32+8(a3)
	move.w	d1, -32+12(a3)
	move.w	d2, -32+14(a3)
	move.w	d5, -32+16(a3)
	move.w	d5, -32+18(a3)
	moveq	#0, d0
	move.b	4(a4), d0
	lsl.w	#2, d0
	lea	Cx_CorNum(pc), a0
	move.l	(a0,d0.w), d0
	move.b	d6, d0				; o contorno some junto
	move.l	d0, -32+20(a3)
	cmpi.w	#256, d5
	beq.s	.prox
	bset	#6, -32+1(a3)			; filtro suave fora do tamanho natural
.prox:
	lea	16(a4), a4
	addq.w	#1, d7
	cmpi.w	#9, d7
	bne.w	.num
	bsr.w	Cx_Cartao
	bsr.w	Cx_Inimigo
	bsr.w	Cx_Letreiro
	movem.l	(sp)+, d0-d7/a0-a2/a4
Cx_SobreFim:
	rts
; dano no inimigo, herói ferido, cura, TP (RGB; o 4.º byte vira o alfa do contorno)
Cx_CorNum:	dc.l	$FFFFFF00, $FF584000, $8CF07800, $78BEFF00
StC_Num:	St_C $30,1+8,0,255
	dc.l	Cx_FonteNum, 0
	dc.w	0, 0, 256, 256
	dc.l	$FFFFFFFF, $180E1400
	dc.w	0, 0
Cx_Batida:
	dc.w	484, 98, 0
	dc.w	402, 127, 0
	dc.w	340, 156, 0
	dc.w	296, 185, 0
	dc.w	267, 213, 0
	dc.w	249, 242, 0
	dc.w	239, 255, 0
	dc.w	236, 255, 0
	dc.w	236, 255, 0
	dc.w	242, 255, 0
	dc.w	247, 255, 0
	dc.w	251, 255, 0
	dc.w	254, 255, 0
	dc.w	255, 255, 0
	dc.w	256, 255, 0
	dc.w	256, 255, 0
	dc.w	256, 255, -2
	dc.w	256, 255, -3
	dc.w	256, 255, -5
	dc.w	256, 255, -6
	dc.w	256, 255, -8
	dc.w	256, 255, -10
	dc.w	256, 255, -11
	dc.w	256, 255, -13
	dc.w	256, 255, -14
	dc.w	256, 255, -16
	dc.w	256, 255, -18
	dc.w	256, 255, -19
	dc.w	256, 255, -21
	dc.w	256, 255, -22
	dc.w	256, 255, -24
	dc.w	256, 255, -26
	dc.w	256, 255, -27
	dc.w	256, 255, -29
	dc.w	256, 255, -30
	dc.w	256, 255, -32
	dc.w	256, 255, -34
	dc.w	256, 255, -35
	dc.w	256, 255, -37
	dc.w	256, 255, -38
	dc.w	256, 255, -40
	dc.w	256, 255, -42
	dc.w	256, 255, -43
	dc.w	256, 255, -45
	dc.w	256, 255, -46
	dc.w	257, 231, -49
	dc.w	258, 208, -50
	dc.w	259, 186, -54
	dc.w	260, 165, -58
	dc.w	261, 145, -64
	dc.w	262, 125, -70
	dc.w	263, 107, -79
	dc.w	264, 90, -88
	dc.w	265, 73, -99
	dc.w	266, 58, -110
	dc.w	267, 44, -124
	dc.w	268, 31, -138
	dc.w	268, 20, -154
	dc.w	269, 11, -170
	dc.w	270, 3, -189
	dc.w	271, 0, -208

; ---------------------------------------------------------------- as outras caixas do jogo saem e entram as nossas (v0.16)
; Toda janela passageira da batalha passa por PlaneMapToRAM (Cx_Mapa). O jogo continua a compor e a "abrir" cada uma (é o que marca
; o tempo e espera o botão); só a cópia para o plano é barrada (Cx_Filtro), pela linha e pela origem:
;   linha 1, 3 linhas: nomes dos grupos de inimigos (origem RAM_Start na animação, $FFFF3168... no fim; a restauração vem de $FFFF24xx)
;                      e o nome do golpe do inimigo (loc_B4A4: rascunho $FFFF3700)
;   linha 18, 3 linhas: nome do golpe, defender e mensagens (origem RAM_Start ou $FFFF3500; a restauração vem de $FFFF29A0)
;   linha 16, 5 linhas: vitória e resultados (idem)
; A composição começa sempre com a moldura de $FFFF3500 copiada para o rascunho ($FFFF08xx-$FFFF0Dxx): dali sai a classe da janela.
; No lugar delas: o letreiro do nome do golpe (texto pego em loc_27DB92, letra Cx_FonteNome), o cartão de mensagem (o mapa que o
; jogo compôs, desenhado pelo comando FUNDO com a arte da VRAM e uma paleta só com a cor da letra) e o cartão do inimigo mirado.
Cx_J		= $8E1500
Cx_Visto	= Cx_J			; long: último quadro em que Cx_Sobre rodou
Cx_CTipo	= Cx_J+4		; byte: janela que o jogo compõe: 0 nada, 1 nome de golpe, 2 nome que não se mostra, 3 mensagem, 4 nome de combo
Cx_Aberta	= Cx_J+5		; byte: a cópia final da janela já passou (as cópias de RAM_Start seguintes são o fechamento)
Cx_JEst		= Cx_J+6		; byte: cartão de mensagem na tela
Cx_LEst		= Cx_J+7		; byte: letreiro na tela (1; 2 = combo, maior)
Cx_JT0		= Cx_J+8		; long: quadro em que o cartão entrou
Cx_JT1		= Cx_J+12		; long: em que começou a sair (0 = está aberto)
Cx_LT0		= Cx_J+16
Cx_LT1		= Cx_J+20
Cx_JW		= Cx_J+24		; word: largura do mapa, em células
Cx_JH		= Cx_J+26
Cx_JLarg	= Cx_J+28		; word: largura do texto, em pontos
Cx_NEst		= Cx_J+30		; byte: os nomes dos inimigos estão à mostra
Cx_LDe1		= Cx_J+31		; byte: o letreiro aberto é de golpe de inimigo (fecha quando o jogo repõe a linha 1)
Cx_LTexto	= Cx_J+32		; 32: nome do golpe, nos códigos de Cx_FonteNome
Cx_NTexto	= Cx_J+64		; 32: nome do inimigo
Cx_JMapa	= Cx_J+$100		; o mapa da janela de mensagem (até 24 x 8)
Cx_LABRE	= 12			; quadros para o letreiro abrir
Cx_LFECHA	= 9
Cx_VAZIO	= $E680			; célula sem letra

; a0 = origem, a1 = destino, d1 = colunas, d2 = linhas, 4(sp) = quem chamou PlaneMapToRAM. C ligado = não copia. Preserva tudo.
Cx_Filtro:
	movem.l	d0/d3/a2, -(sp)
	move.w	a1, d0
	move.w	a0, d3
	cmpi.w	#$1000, d0
	bcc.w	.plano				; só o rascunho, que fica no começo da RAM
	cmpi.w	#$3700, d3
	bne.s	.heroi
	clr.b	(Cx_Aberta).l			; o golpe do inimigo: janela da linha 1, rascunho próprio
	st	(Cx_LDe1).l
	moveq	#1, d3
	bra.s	.classe
.heroi:
	cmpi.w	#$3500, d3
	bne.s	.plano
	; o jogo começa a compor uma janela
	clr.b	(Cx_Aberta).l
	clr.b	(Cx_LDe1).l
	moveq	#3, d3
	cmpi.w	#$C, d1
	bne.s	.classe
	moveq	#2, d3
	movea.l	16(sp), a2
	cmpa.l	#loc_49AC, a2
	bcs.s	.nome
	cmpa.l	#loc_4A0E, a2
	bcs.s	.classe				; defender
	cmpa.l	#loc_4ACA, a2
	bcs.s	.nome
	cmpa.l	#loc_4B42, a2
	bcc.s	.item
	cmpi.b	#4, (Current_Command).l		; ação de herói: técnica 2, habilidade 3, item 4, combo acima
	beq.s	.classe
	bcs.s	.nome
	moveq	#4, d3
	bra.s	.classe
.item:
	cmpa.l	#loc_A7F4, a2
	bcs.s	.nome
	cmpa.l	#loc_A830, a2
	bcs.s	.classe
.nome:
	moveq	#1, d3
.classe:
	move.b	d3, (Cx_CTipo).l
	bra.s	.passa
.plano:
	cmpi.w	#$8000, d0
	bcs.s	.passa
	cmpi.w	#$8E00, d0
	bcc.s	.passa
	subi.w	#$8000, d0
	lsr.w	#7, d0				; linha do plano
	cmpi.w	#3, d2
	bne.s	.cinco
	cmpi.w	#1, d0
	bne.s	.l18
	cmpi.w	#$2400, d3
	bcs.s	.nomes
	cmpi.w	#$2500, d3
	bcc.s	.nomes
	clr.b	(Cx_NEst).l			; o jogo repõe a linha: os nomes saíram
	tst.b	(Cx_LDe1).l
	beq.s	.passa
	clr.b	(Cx_LDe1).l
	bsr.w	Cx_Fecha			; e o golpe do inimigo acabou
	bra.s	.passa
.nomes:
	cmpi.w	#$3100, d3
	bcs.s	.barra				; abrindo ou fechando
	cmpi.w	#$3300, d3
	bcc.s	.barra				; a janela do golpe do inimigo
	st	(Cx_NEst).l
	bra.s	.barra
.l18:
	cmpi.w	#18, d0
	bne.s	.passa
	bra.s	.janela
.cinco:
	cmpi.w	#5, d2
	bne.s	.passa
	cmpi.w	#16, d0
	bne.s	.passa
.janela:
	cmpi.w	#$3500, d3
	beq.s	.mostra
	tst.w	d3
	beq.s	.anima
	bsr.s	Cx_Fecha			; outra origem: o jogo repõe o que havia embaixo
.passa:
	movem.l	(sp)+, d0/d3/a2
	andi	#$FE, ccr
	rts
.anima:
	tst.b	(Cx_Aberta).l
	beq.s	.barra
	bsr.s	Cx_Fecha
	bra.s	.barra
.mostra:
	bsr.s	Cx_Mostra
.barra:
	movem.l	(sp)+, d0/d3/a2
	ori	#1, ccr
	rts

; A janela do jogo fechou: o que é nosso começa a sair. Estraga d0
Cx_Fecha:
	clr.b	(Cx_Aberta).l
	move.l	(STEVE+$18).l, d0
	tst.b	(Cx_JEst).l
	beq.s	.l
	tst.l	(Cx_JT1).l
	bne.s	.l
	move.l	d0, (Cx_JT1).l
.l:	tst.b	(Cx_LEst).l
	beq.s	.f
	tst.l	(Cx_LT1).l
	bne.s	.f
	move.l	d0, (Cx_LT1).l
.f:	rts

; A cópia final de uma janela (a0 = $FFFF3500, d1 x d2): a de mensagem vira o nosso cartão. Estraga d0, d3, a2
Cx_Mostra:
	st	(Cx_Aberta).l
	cmpi.w	#$C, d1
	beq.w	.f				; nome de golpe: o letreiro já saiu do texto
	movem.l	d4-d7/a0-a1, -(sp)
	move.w	d1, (Cx_JW).l
	move.w	d2, (Cx_JH).l
	move.w	d1, d0
	mulu.w	d2, d0
	subq.w	#1, d0
	lea	(Cx_JMapa).l, a1
.c:	move.w	(a0)+, (a1)+
	dbf	d0, .c
	; até onde vai o texto: a última coluna do miolo com letra
	moveq	#0, d4
	moveq	#0, d6				; linha do miolo
	moveq	#0, d7				; a última com letra
	move.w	d2, d0
	subq.w	#3, d0
	bmi.s	.medido
	lea	(Cx_JMapa).l, a1
.lin:
	addq.w	#1, d6
	adda.w	d1, a1
	adda.w	d1, a1
	move.w	d1, d3
	subq.w	#2, d3
.col:
	move.w	d3, d5
	add.w	d5, d5
	cmpi.w	#Cx_VAZIO, (a1,d5.w)
	bne.s	.tem
	subq.w	#1, d3
	bne.s	.col
	bra.s	.prox
.tem:
	move.w	d6, d7
	cmp.w	d4, d3
	bls.s	.prox
	move.w	d3, d4
.prox:
	dbf	d0, .lin
.medido:
	lsl.w	#3, d4
	move.w	d4, (Cx_JLarg).l
	bne.s	.texto
	clr.b	(Cx_JEst).l
	bra.s	.sai
.texto:
	addq.w	#2, d7
	move.w	d7, (Cx_JH).l			; o cartão acaba na última linha escrita
	tst.b	(Cx_JEst).l
	beq.s	.novo
	tst.l	(Cx_JT1).l
	beq.s	.ok
.novo:
	move.l	(STEVE+$18).l, (Cx_JT0).l
.ok:
	clr.l	(Cx_JT1).l
	st	(Cx_JEst).l
.sai:
	movem.l	(sp)+, d4-d7/a0-a1
.f:	rts

; Em loc_27DB92, depois da tradução: a0 = texto, a1 = onde vai. O nome do golpe que o jogo escreve vira o letreiro. Preserva tudo.
Cx_Texto:
	cmpi.b	#1, (Cx_CTipo).l
	beq.s	.eh
	cmpi.b	#4, (Cx_CTipo).l
	bne.w	.fim
.eh:
	cmpi.w	#$14, (Game_Mode_Index).w
	bne.s	.fim
	movem.l	d0-d1/a0-a1, -(sp)
	move.w	a1, d0
	cmpi.w	#$1000, d0
	bcc.s	.sai
	lea	(Cx_LTexto).l, a1
	moveq	#29, d1
.l:	move.b	(a0)+, d0
	bpl.s	.letra
	cmpi.b	#$FE, d0
	bcc.s	.fimtexto
	bra.s	.l				; símbolo: fica de fora
.letra:
	cmpi.b	#$7F, d0
	bne.s	.poe
	addq.l	#1, a0				; acento solto
	bra.s	.l
.poe:
	addi.b	#$20, d0
	move.b	d0, (a1)+
	dbf	d1, .l
.fimtexto:
	cmpa.l	#Cx_LTexto, a1
	beq.s	.vazio
	cmpi.b	#$20, -1(a1)			; espaços do fim
	bne.s	.aparado
	subq.l	#1, a1
	bra.s	.fimtexto
.aparado:
	clr.b	(a1)
	moveq	#1, d0
	cmpi.b	#4, (Cx_CTipo).l
	bne.s	.est
	moveq	#2, d0
.est:	move.b	d0, (Cx_LEst).l
	move.l	(STEVE+$18).l, (Cx_LT0).l
	clr.l	(Cx_LT1).l
.vazio:
	clr.b	(Cx_CTipo).l
.sai:
	movem.l	(sp)+, d0-d1/a0-a1
.fim:	rts

; Batalha nova (Cx_Sobre ficou sem rodar): nada nosso na tela. Estraga d0, d1, a0
Cx_Nova:
	move.l	(STEVE+$18).l, d0
	move.l	d0, d1
	sub.l	(Cx_Visto).l, d1
	move.l	d0, (Cx_Visto).l
	cmpi.l	#40, d1
	bls.s	.f
	lea	(Cx_J+4).l, a0
	moveq	#6, d0
.z:	clr.l	(a0)+
	dbf	d0, .z
	lea	(Cx_Nums).l, a0
	moveq	#8, d0
.n:	clr.l	(a0)
	lea	16(a0), a0
	dbf	d0, .n
.f:	rts

; O nome do golpe no alto: os dois filetes partem juntos do meio e se abrem, mostrando a faixa e o nome; na saída fecham.
Cx_Letreiro:
	tst.b	(Cx_LEst).l
	beq.w	.fim
	move.l	(STEVE+$18).l, d7
	move.l	d7, d4
	sub.l	(Cx_LT0).l, d4
	cmpi.l	#300, d4
	bcs.s	.novo
	tst.l	(Cx_LT1).l
	bne.s	.novo
	move.l	d7, (Cx_LT1).l			; ficou aberto demais: fecha
.novo:
	cmpi.l	#Cx_LABRE, d4
	bls.s	.ab
	moveq	#Cx_LABRE, d4
.ab:
	add.w	d4, d4
	lea	Cx_Abre(pc), a0
	move.w	(a0,d4.w), d5			; abertura, 0 a 256
	move.l	(Cx_LT1).l, d0
	beq.s	.aberto
	sub.l	d0, d7
	cmpi.l	#Cx_LFECHA, d7
	bcs.s	.fecha
	clr.b	(Cx_LEst).l
	bra.w	.fim
.fecha:
	moveq	#Cx_LFECHA, d0
	sub.w	d7, d0
	mulu.w	d0, d5
	divu.w	#Cx_LFECHA, d5
.aberto:
	tst.w	d5
	beq.w	.fim
	move.w	#17*16, d6			; o meio, em 1/16
	move.w	#9*16, d3			; metade da abertura cheia
	move.w	#256, d2			; escala da letra
	cmpi.b	#2, (Cx_LEst).l
	bne.s	.medido
	move.w	#20*16, d6
	move.w	#12*16, d3
	move.w	#344, d2
.medido:
	mulu.w	d5, d3
	lsr.l	#8, d3				; metade da abertura agora
	move.w	d5, d4
	cmpi.w	#255, d4
	bls.s	.alfa
	move.w	#255, d4
.alfa:
	cmpi.w	#16, d3
	bcs.s	.semfaixa
	StCmd	StC_CxFaixa
	move.b	d4, -32+3(a3)
	move.w	d6, -32+10(a3)
	move.w	d3, d0
	add.w	d0, d0
	move.w	d0, -32+14(a3)			; altura = a abertura (a imagem tem 16)
.semfaixa:
	move.w	d5, d1
	mulu.w	#96, d1
	lsr.l	#8, d1
	addi.w	#160, d1			; os filetes crescem de 62% a 100% da largura
	move.w	d5, d7
	lsl.w	#2, d7
	cmpi.w	#255, d7
	bls.s	.af
	move.w	#255, d7
.af:
	StCmd	StC_CxFilete
	move.b	d7, -32+3(a3)
	move.w	d6, d0
	sub.w	d3, d0
	subi.w	#16, d0
	move.w	d0, -32+10(a3)
	move.w	d1, -32+12(a3)
	StCmd	StC_CxFilete
	move.b	d7, -32+3(a3)
	move.w	d6, d0
	add.w	d3, d0
	move.w	d0, -32+10(a3)
	move.w	d1, -32+12(a3)
	; o nome, só no vão entre os filetes
	move.w	d3, d0
	lsr.w	#3, d0				; altura do vão em pontos
	beq.s	.fim
	StCmd	StC_Recorte
	move.w	#-40, -32+4(a3)
	move.w	#400, -32+8(a3)
	move.w	d0, -32+10(a3)
	move.w	d6, d0
	sub.w	d3, d0
	asr.w	#4, d0
	move.w	d0, -32+6(a3)
	StCmd	StC_CxNome
	move.b	d4, -32+3(a3)
	move.w	d2, -32+16(a3)
	move.w	d2, -32+18(a3)
	move.w	d2, d0
	mulu.w	#152, d0			; o meio da letra fica a 9,5 pontos do topo
	lsr.l	#8, d0
	neg.w	d0
	add.w	d6, d0
	move.w	d0, -32+14(a3)
	move.w	d4, d0
	mulu.w	#200, d0
	lsr.l	#8, d0
	move.b	d0, -32+23(a3)
	cmpi.w	#256, d2
	beq.s	.nat
	bset	#6, -32+1(a3)
.nat:
	StCmd	StC_Recorte
.fim:	rts

; O cartão de mensagem: embaixo, no centro, justo ao texto. O texto é o que o jogo compôs (mapa + arte da VRAM).
Cx_Cartao:
	tst.b	(Cx_JEst).l
	beq.w	.fim
	cmpi.b	#EST_DERROTA, (PB_Est).l	; no menu de derrota o jogo deixa a mensagem "... caiu" aberta: ela taparia o menu
	beq.w	.fim
	move.l	(STEVE+$18).l, d7
	move.l	d7, d4
	sub.l	(Cx_JT0).l, d4
	addq.l	#1, d4
	cmpi.l	#6, d4
	bls.s	.ab
	moveq	#6, d4
.ab:
	mulu.w	#42, d4				; alfa
	cmpi.w	#252, d4			; aberto = opaco de verdade (252 deixava o fundo vazar 1 tom nas letras)
	bcs.s	.al
	move.w	#255, d4
.al:
	move.l	(Cx_JT1).l, d0
	beq.s	.aberto
	sub.l	d0, d7
	cmpi.l	#6, d7
	bcs.s	.fecha
	clr.b	(Cx_JEst).l
	bra.w	.fim
.fecha:
	moveq	#6, d0
	sub.w	d7, d0
	mulu.w	d0, d4
	divu.w	#6, d4
.aberto:
	move.w	(Cx_JLarg).l, d5
	move.w	(Cx_JH).l, d6
	subq.w	#2, d6
	lsl.w	#3, d6				; altura do miolo
	lea	(StC_CxCartao1).l, a0
	cmpi.w	#8, d6
	bls.s	.um
	lea	(StC_CxCartao3).l, a0
.um:
	jsr	(St_Cmd).l
	move.b	d4, -32+3(a3)
	move.w	#Cx_YMSG, d2
	move.w	d6, d0
	addi.w	#10, d0
	lsr.w	#1, d0
	sub.w	d0, d2				; meio do cartão
	move.w	d2, d0
	lsl.w	#4, d0
	move.w	d0, -32+10(a3)
	moveq	#0, d0
	move.w	d5, d0
	addi.w	#18, d0
	lsl.l	#8, d0
	divu.w	#Cx_CARTAOW, d0
	move.w	d0, -32+12(a3)
	StCmd	StC_Recorte
	move.w	#160, d1
	move.w	d5, d0
	lsr.w	#1, d0
	sub.w	d0, d1				; x do texto
	move.w	d1, -32+4(a3)
	move.w	d6, d0
	lsr.w	#1, d0
	move.w	d2, d3
	sub.w	d0, d3				; y do texto
	move.w	d3, -32+6(a3)
	move.w	d5, -32+8(a3)
	move.w	d6, -32+10(a3)
	StCmd	StC_CxFundo
	move.b	d4, -32+3(a3)
	move.w	(Cx_JW).l, -32+8(a3)
	move.w	(Cx_JH).l, -32+10(a3)
	moveq	#8, d0
	sub.w	d1, d0
	move.w	d0, -32+18(a3)
	moveq	#8, d0
	sub.w	d3, d0
	move.w	d0, -32+20(a3)
	StCmd	StC_Recorte
.fim:	rts

; O inimigo mirado, no canto: nome em dourado e, com a eficácia ligada, o estado embaixo. No lugar das caixas azuis de nome
; e das etiquetas sobre cada um.
Cx_Inimigo:
	tst.b	(Cx_NEst).l
	beq.w	.fim
	moveq	#0, d7
	move.b	(PB_Alvo).l, d7
	andi.w	#3, d7
	moveq	#3, d6
.acha:
	move.w	d7, d0
	addq.w	#5, d0
	jsr	(PB_Lutador).l
	tst.w	(a0)
	bne.s	.achou
	addq.w	#1, d7
	andi.w	#3, d7
	dbf	d6, .acha
	bra.w	.fim
.achou:
	movea.l	4(a0), a2
	move.w	$68(a2), d0
	lea	(EnemyNames).l, a0
	jsr	(Battle_GetOffsetByID_FE_Delim).l
	jsr	(Plus_TextoA0).l
	lea	(Cx_NTexto).l, a1
	lea	(Cx_FonteNome+16).l, a2
	moveq	#0, d5				; largura do nome
	moveq	#0, d2
	moveq	#29, d1
.n:	moveq	#0, d0
	move.b	(a0)+, d0
	bpl.s	.nl
	cmpi.b	#$FE, d0
	bcc.s	.nf
	bra.s	.n
.nl:	cmpi.b	#$7F, d0
	bne.s	.np
	addq.l	#1, a0
	bra.s	.n
.np:	move.b	(a2,d0.w), d2
	add.w	d2, d5
	addi.b	#$20, d0
	move.b	d0, (a1)+
	dbf	d1, .n
.nf:	clr.b	(a1)
	mulu.w	#Cx_ESCNOME, d5
	lsr.l	#8, d5
	; o estado
	moveq	#-1, d6
	moveq	#0, d4				; largura dele
	tst.b	(Opc_Eficacia).l
	beq.s	.larg
	tst.b	(PB_Modo).l
	bne.s	.larg
	lea	(PB_Prop).l, a0
	move.b	(a0,d7.w), d6
	ext.w	d6
	bmi.s	.larg
	moveq	#PB_T_Imune, d2
	add.w	d6, d2
	jsr	(PB_TextoPtr).l
	movea.l	a0, a4
	lea	(Ct_LargLetra).l, a1
	moveq	#0, d0
.e:	move.b	(a0)+, d0
	bmi.s	.larg
	cmpi.b	#$7F, d0
	bne.s	.el
	addq.l	#1, a0
	bra.s	.e
.el:	moveq	#0, d2
	move.b	(a1,d0.w), d2
	add.w	d2, d4
	bra.s	.e
.larg:
	cmp.w	d4, d5
	bcc.s	.maior
	move.w	d4, d5
.maior:
	lea	(StC_CxCartao1).l, a0
	moveq	#Cx_YNOME+9, d2
	tst.w	d6
	bmi.s	.um
	lea	(StC_CxCartao3).l, a0
	moveq	#Cx_YNOME+17, d2
.um:
	jsr	(St_Cmd).l
	lsl.w	#4, d2
	move.w	d2, -32+10(a3)
	move.w	d5, d0
	addi.w	#18, d0
	move.w	d0, d1
	lsl.w	#3, d1				; metade, em 1/16
	addi.w	#Cx_XNOME*16, d1
	move.w	d1, -32+8(a3)
	ext.l	d0
	lsl.l	#8, d0
	divu.w	#Cx_CARTAOW, d0
	move.w	d0, -32+12(a3)
	StCmd	StC_CxNome
	move.b	#4+64, -32+1(a3)		; da esquerda, com sombra e filtro
	move.l	#$80000000+Cx_NTexto-$800000, -32+8(a3)
	move.w	#(Cx_XNOME+9)*16, -32+12(a3)
	move.w	#(Cx_YNOME+2)*16, -32+14(a3)
	move.w	#Cx_ESCNOME, -32+16(a3)
	move.w	#Cx_ESCNOME, -32+18(a3)
	clr.b	-32+27(a3)
	tst.w	d6
	bmi.s	.fim
	move.w	(Mn_Y0).l, -(sp)
	clr.w	(Mn_Y0).l
	movea.l	a4, a2
	moveq	#Cx_XNOME+9, d1
	moveq	#Cx_YNOME+20, d2
	moveq	#Cx_XNOME+9, d4
	lsl.w	#2, d6
	lea	Cx_PalEst(pc), a0
	move.l	(a0,d6.w), d5
	move.w	#400, d6
	jsr	(Mn_Corrido).l
	move.w	(sp)+, (Mn_Y0).l
.fim:	rts
Cx_XNOME	= 12
Cx_YNOME	= 6
Cx_ESCNOME	= 224
Cx_YMSG		= 146				; onde acaba o cartão de mensagem: logo acima das casas dos heróis
Cx_PalEst:	dc.l	Ct_PalAzul, Ct_PalAzul, Ct_PalBranco, Ct_PalOuro	; imune, resiste, normal, fraco
StC_CxFaixa:	St_C $03,0,0,255
	dc.l	Cx_Faixa
	dc.w	160*16, 0, 256, 256, 0, 0
	dc.l	0, 0, 0
StC_CxFilete:	St_C $03,0,0,255
	dc.l	Cx_Filete
	dc.w	160*16, 0, 256, 256, 0, 0
	dc.l	0, 0, 0
StC_CxCartao1:	St_C $03,0,0,255
	dc.l	Cx_Cartao1
	dc.w	160*16, 0, 256, 256, 0, 0
	dc.l	0, 0, 0
StC_CxCartao3:	St_C $03,0,0,255
	dc.l	Cx_Cartao3
	dc.w	160*16, 0, 256, 256, 0, 0
	dc.l	0, 0, 0
StC_CxNome:	St_C $30,1+4,0,255
	dc.l	Cx_FonteNome, $80000000+Cx_LTexto-$800000
	dc.w	160*16, 0, 256, 256
	dc.l	$FFCE6000, $0A060201
	dc.w	0, 0
StC_CxFundo:	St_C $31,0,3,255
	dc.l	$80000000+Cx_JMapa-$800000
	dc.w	0, 0
	dc.l	0
	dc.w	0, 0, 0
	dc.l	0, Cx_PalTexto
	dc.w	0
; só a cor da letra (15 de cada linha); o resto é preto e, clareando, não aparece
Cx_PalTexto:
	rept	4
	dc.l	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, $00F6F2E6
	endm
; a abertura do letreiro, quadro a quadro (0 a 256): sai rápido e assenta
Cx_Abre:	dc.w	0, 54, 101, 141, 174, 201, 221, 236, 246, 252, 255, 256, 256
