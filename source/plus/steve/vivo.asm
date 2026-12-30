; Batalha viva: quem ataca vai até o inimigo e volta, os parados respiram, as sombras do desenho ficam macias, cada tipo de golpe tem as
; suas partículas e alguns cenários se mexem. Só lê o estado do jogo; o que guarda fica em Vv_RAM.

Vv_IDA		= 12		; quadros da ida: a primeira pose do jogo dura 9 a 13
Vv_VOLTA	= 18
Vv_CASAY	= 200		; pés de quem está na casa dele, embaixo das cartas
Vv_CASAE	= 420		; tamanho lá, 8.8

	include	"plus/steve/golpes.asm"

; Depois de St_Camera. Estado do quadro.
Vv_Quadro:
	bsr.w	.quadro
	move.b	(Vv_Est).l, (Vv_EstT).l
	rts
.quadro:
	tst.b	(Opc_Efeitos).l
	beq.s	.nada
	tst.w	(Vehicle_Index).w
	beq.s	.vai
	bsr.w	Vv_Acao				; no veículo só as partículas
.nada:
	clr.b	(Vv_Est).l
	clr.b	(Vv_Parados).l
	clr.b	(Vv_Ausente).l
	rts
.vai:
	moveq	#1, d0
	btst	#ButtonSpeak, (Joypad_Held).w
	beq.s	.passo
	moveq	#2, d0
.passo:
	move.w	d0, (Vv_Passo).l
	bsr.w	Vv_Acao
	bsr.w	Vv_MedeParados
	move.b	(St_HerMasc).l, d0		; alguém fora da coluna dele: os outros saem das costas guardadas, e ninguém some nem é atravessado
	bne.s	.fora
	bsr.w	St_SoQuem			; ou apanhando sozinho embaixo do inimigo: os outros descem
	beq.s	.inteiros
.fora:
	not.b	d0
	andi.b	#$1F, d0
	move.b	d0, (Vv_Ausente).l
	bra.s	.nolugar
.inteiros:					; antes de o jogo o redesenhar, quem vai apanhar fica uns quadros apagado
	tst.b	(St_Segura).l
	beq.s	.nolugar
	cmpi.w	#6, (Current_Actor_Index).l
	bcs.s	.nolugar
	or.b	d6, (Vv_Ausente).l
.nolugar:
	; caixas do jogo: Cx_Plano (caixas.asm) sobe a caixa e repõe as costas no envio do plano; quem está em casa segue parado
	; quem age e tem imagem nos sprites
	move.w	(Current_Actor_Index).l, d4
	subq.w	#1, d4
	bmi.w	.semator
	cmpi.w	#5, d4
	bcc.w	.semator
	move.w	d4, d0
	addq.w	#1, d0
	bsr.w	St_Lutador
	tst.w	(a0)
	ble.w	.semator
	bsr.w	Vv_PegaArte
	bsr.w	Vv_Mede				; d5 = peças, d6 = x, d7 = y dos pés
	tst.w	d5
	beq.w	.semator
	move.b	(Vv_Est).l, d0
	beq.s	.apareceu
	cmpi.b	#3, d0
	beq.s	.voltou
	cmp.b	(Vv_Casa).l, d4
	bne.s	.apareceu
	cmpi.b	#2, d0
	bne.w	.guarda
	; no golpe: foi para outro alvo?
	move.w	d6, d0
	sub.w	(Vv_X).l, d0
	bpl.s	.dif
	neg.w	d0
.dif:
	cmpi.w	#36, d0
	bcs.w	.guarda
	move.w	(Vv_X).l, (Vv_DeX).l
	move.w	(Vv_Y).l, (Vv_DeY).l
	move.w	#256, (Vv_DeE).l
	moveq	#8, d0
	bra.w	.parte
.voltou:
	cmp.b	(Vv_Casa).l, d4
	bne.s	.apareceu
	cmpi.w	#4, (Vv_T).l			; piscou: continua no golpe
	bhi.s	.apareceu
	move.b	#2, (Vv_Est).l
	bra.s	.guarda
.apareceu:
	move.b	d4, (Vv_Casa).l
	move.w	fighter_id(a0), (Vv_Ident).l
	clr.l	(Vv_MIncl).l
	clr.l	(Vv_MIncl+4).l
	move.w	d4, d0
	add.w	d0, d0
	lea	Vv_CasaX(pc), a1
	move.w	(a1,d0.w), d1
	move.w	d1, (Vv_DeX).l
	move.w	#Vv_CASAY, (Vv_DeY).l
	move.w	#Vv_CASAE, (Vv_DeE).l
	addq.w	#1, (Vv_Conta).l
	movem.l	d4-d7, -(sp)
	move.w	d1, d0
	move.w	#158, d1
	moveq	#GP_SALTO, d2
	cmpi.w	#4, (Vv_Ident).l
	bne.s	.semclarao
	moveq	#GP_RUNE, d2
.semclarao:
	moveq	#1, d3
	bsr.w	Vv_Nasce
	movem.l	(sp)+, d4-d7
	moveq	#Vv_IDA, d0
.parte:
	move.w	d0, (Vv_Dur).l
	clr.w	(Vv_T).l
	move.b	#1, (Vv_Est).l
.guarda:
	move.w	d6, (Vv_X).l
	move.w	d7, (Vv_Y).l
	tst.b	(Vv_Lento).l			; sem folga de CPU: a cópia para a volta sai um quadro sim, outro não
	beq.s	.copia
	btst	#0, (St_Tempo+3).l
	bne.s	.copiada
.copia:
	bsr.w	Vv_Copia
.copiada:
	cmpi.b	#1, (Vv_Est).l
	bne.s	.golpe
	move.w	(Vv_Passo).l, d0
	add.w	d0, (Vv_T).l
	move.w	(Vv_T).l, d0
	cmp.w	(Vv_Dur).l, d0
	bcs.s	.incl
	move.b	#2, (Vv_Est).l
	clr.w	(Vv_T).l
	move.w	(Vv_X).l, d0
	move.w	(Vv_Y).l, d1
	moveq	#GP_SALTO, d2
	cmpi.w	#4, (Vv_Ident).l
	bne.s	.pousa
	subi.w	#28, d1
	moveq	#GP_RUNE, d2
.pousa:
	moveq	#0, d3
	bsr.w	Vv_Nasce
	bra.s	.incl
.golpe:
	addq.w	#1, (Vv_T).l
.incl:
	; inclina para o alvo: um pouco ao armar, mais no impacto, e solta
	moveq	#0, d0
	cmpi.b	#2, (Vv_Est).l
	bne.s	.mola
	cmpi.w	#24, (Vv_T).l
	bhi.s	.solto
	move.l	#$180*256, d0			; armando: para trás
	cmpi.w	#4, (Vv_T).l
	bcs.s	.solto
	move.l	#-$480*256, d0
.solto:
	tst.w	(St_ZAlvo).l
	beq.s	.mola
	move.l	#-$800*256, d0
.mola:
	lea	(Vv_MIncl).l, a0
	moveq	#2, d1
	bra.w	St_Mola

.semator:	; ninguém nos sprites
	move.b	(Vv_Est).l, d0
	beq.s	.fim
	cmpi.b	#3, d0
	beq.s	.volta
	move.b	#3, (Vv_Est).l
	clr.w	(Vv_T).l
	move.w	#Vv_VOLTA, (Vv_Dur).l
	moveq	#0, d0
	move.b	(Vv_Casa).l, d0
	add.w	d0, d0
	lea	Vv_CasaX(pc), a1
	move.w	(a1,d0.w), (Vv_DeX).l
	move.w	#Vv_CASAY, (Vv_DeY).l
	move.w	#Vv_CASAE, (Vv_DeE).l
	rts
.volta:
	move.w	(Vv_Passo).l, d0
	add.w	d0, (Vv_T).l
	move.w	(Vv_T).l, d0
	cmp.w	(Vv_Dur).l, d0
	bcc.s	.chegou
	moveq	#0, d1				; o jogo já repintou as costas: acabou
	move.b	(Vv_Casa).l, d1
	btst	d1, (Vv_Parados).l
	beq.s	.fim
.chegou:
	clr.b	(Vv_Est).l
.fim:
	rts

Vv_CasaX:	dc.w	160, 112, 208, 64, 256

; a0 = lutador -> peças dele nos sprites do quadro: d5 = quantas, d6 = x do meio, d7 = y dos pés (tela). Vv_Tile. Preserva a0, d4
Vv_Mede:
	move.w	vdp_dest_addr(a0), d0
	lsr.w	#5, d0
	move.w	d0, (Vv_Tile).l
	lea	(Sprite_Table_Buffer).w, a1
	moveq	#0, d5
	move.w	#1000, d2			; x mínimo e máximo
	move.w	#-1000, d3
	moveq	#-100, d7
	moveq	#79, d1
	movea.l	d4, a2
.uma:
	tst.w	(a1)
	beq.s	.fim
	tst.w	6(a1)
	beq.s	.pula
	move.w	4(a1), d6
	andi.w	#$7FF, d6
	sub.w	d0, d6
	cmpi.w	#36, d6
	bcc.s	.pula
	move.w	6(a1), d6
	subi.w	#$80, d6
	cmp.w	d2, d6
	bge.s	.min
	move.w	d6, d2
.min:
	moveq	#$C, d4
	and.b	2(a1), d4
	add.w	d4, d4
	addq.w	#8, d4
	add.w	d4, d6
	cmp.w	d3, d6
	ble.s	.max
	move.w	d6, d3
.max:
	moveq	#3, d4
	and.b	2(a1), d4
	lsl.w	#3, d4
	addq.w	#8, d4
	add.w	(a1), d4
	subi.w	#$80, d4
	cmp.w	d7, d4
	ble.s	.baixo
	move.w	d4, d7
.baixo:
	addq.w	#1, d5
.pula:
	tst.b	3(a1)
	beq.s	.fim
	addq.l	#8, a1
	dbf	d1, .uma
.fim:
	move.l	a2, d4
	move.w	d2, d6
	add.w	d3, d6
	asr.w	#1, d6
	tst.w	d5
	beq.s	.sem
	cmpi.w	#-40, d7			; fora da tela não conta
	bgt.s	.tem
	moveq	#0, d5
.sem:
	rts
.tem:
	; os pés: o objeto do jogo diz onde ele pisa, sem o vaivém da pose
	lea	(Battle_Objects_Memory+$800).l, a1
	move.w	(a1), d0
	andi.w	#$7FFC, d0
	cmpi.w	#$1C, d0
	beq.s	.pisa
	cmpi.w	#$20, d0
	bne.s	.sem
.pisa:
	move.w	battle_x_pos(a1), d6
	subi.w	#$80, d6
	rts

; a0 = lutador: a arte que o jogo mandou para a casa dele neste quadro, lida da fila de DMA -> Vv_ArteNova
Vv_PegaArte:
	move.w	(DMA_Commands_Buf_Slot).w, d0
	beq.s	.fim
	cmpi.w	#16, d0
	bhi.s	.fim
	lea	(DMA_Commands_Buffer).w, a1
	move.w	vdp_dest_addr(a0), d1
	andi.w	#$3FFF, d1
	ori.w	#$4000, d1
	move.w	vdp_dest_addr(a0), d2
	rol.w	#2, d2
	andi.w	#3, d2
	subq.w	#1, d0
.um:
	cmp.w	10(a1), d1
	bne.s	.outro
	moveq	#3, d3
	and.w	12(a1), d3
	cmp.w	d2, d3
	bne.s	.outro
	moveq	#0, d3
	move.b	9(a1), d3
	lsl.w	#8, d3
	move.b	7(a1), d3
	lsl.l	#8, d3
	move.b	5(a1), d3
	add.l	d3, d3
	cmpi.l	#$400000, d3
	bcc.s	.outro
	move.l	d3, (Vv_ArteNova).l
.outro:
	lea	$10(a1), a1
	dbf	d0, .um
.fim:
	rts

; guarda as peças dele e da arma, relativas aos pés
Vv_Copia:
	move.l	(Vv_ArteNova).l, d0
	beq.s	.mesma
	move.l	d0, (Vv_Arte).l
	clr.l	(Vv_ArteNova).l
.mesma:
	lea	(Sprite_Table_Buffer).w, a1
	lea	(Vv_Pecas).l, a2
	move.w	(Vv_Tile).l, d0
	moveq	#79, d1
	moveq	#0, d5
.uma:
	move.w	(a1), d2
	beq.s	.fim
	move.w	6(a1), d3
	beq.s	.pula
	move.w	4(a1), d6
	andi.w	#$7FF, d6
	sub.w	d0, d6
	cmpi.w	#36, d6
	bcc.s	.pula
	subi.w	#$80, d2
	sub.w	(Vv_Y).l, d2
	subi.w	#$80, d3
	sub.w	(Vv_X).l, d3
	move.w	d2, (a2)+
	move.b	2(a1), (a2)+
	clr.b	(a2)+
	move.w	4(a1), (a2)+
	move.w	d3, (a2)+
	addq.w	#1, d5
	cmpi.w	#32, d5
	beq.s	.fim
.pula:
	tst.b	3(a1)
	beq.s	.fim
	addq.l	#8, a1
	dbf	d1, .uma
.fim:
	move.w	d5, (Vv_N).l
	rts

; Vv_Lento = 1 por uns 30 s quando a rodada perde uns 10 quadros quase seguidos (CPU Speed baixo): a respiração e as costas de quem agiu são o que mais custa à CPU
Vv_Folga:
	move.w	(STEVE+$1A).l, d0		; quadros do núcleo: o VInt_Frame_Count do jogo não conta os perdidos
	move.w	d0, d1
	sub.w	(Vv_VInt).l, d1
	move.w	d0, (Vv_VInt).l
	cmpi.b	#2, (PB_Fase).l
	bne.s	.fim
	move.w	(Vv_Peso).l, d0
	subq.w	#2, d1
	cmpi.w	#6, d1
	bhi.s	.emdia
	addi.w	#16, d0
	cmpi.w	#160, d0
	bcs.s	.guarda
	st	(Vv_Lento).l
	move.w	#1800, d0
	bra.s	.guarda
.emdia:
	subq.w	#1, d0
	bpl.s	.guarda
	clr.b	(Vv_Lento).l
	moveq	#0, d0
.guarda:
	move.w	d0, (Vv_Peso).l
.fim:
	rts

; Casas com as costas paradas no plano A (Vv_Parados), e há quanto tempo a de quem agiu está vazia (Vv_AusT)
Vv_MedeParados:
	moveq	#0, d6
	bsr.w	Vv_Folga
	cmpi.b	#2, (PB_Fase).l
	bne.w	.fora
	tst.b	(Vv_Lento).l			; console sem folga: as casas ficam como no jogo original
	bne.w	.fora
	tst.b	(PB_Modo).l
	bne.w	.fora
	tst.b	(PB_GrupoOculto).l
	bne.w	.fora
	move.w	(Battle_Routine).l, d0		; vitória e derrota: a tela é da base
	cmpi.w	#$18, d0
	beq.w	.fora
	cmpi.w	#$1A, d0
	beq.w	.fora
	moveq	#0, d7
.casa:
	bsr.w	Vv_Celulas			; a1 = plano, a0 = mapa
	tst.w	(a0)				; casa sem ninguém
	beq.s	.outra
	movea.l	a1, a2
	moveq	#5, d5
.lin:						; roda em todo quadro: sai na primeira diferença
	rept	3
	cmpm.l	(a0)+, (a1)+
	bne.s	.diferente
	endm
	lea	$74(a1), a1
	dbf	d5, .lin
	bset	d7, (Vv_RAM+$3C).l
	bra.s	.outra
.diferente:
	bsr.w	Vv_Celulas			; em casa, só com caixa de texto do jogo por cima? O envio do plano repõe as costas (Cx_Plano): segue parada
	movea.l	a1, a2
	moveq	#5, d5
.linc:
	moveq	#5, d1
.celc:
	move.w	(a1)+, d0
	cmp.w	(a0)+, d0
	beq.s	.celok
	andi.w	#$7FF, d0
	cmpi.w	#St_CAIXA, d0
	bcs.s	.vaz
.celok:
	dbf	d1, .celc
	lea	$74(a1), a1
	dbf	d5, .linc
	bset	d7, (Vv_RAM+$3C).l
	bra.s	.outra
.vaz:
	moveq	#5, d5				; vazia? Caixa de texto do jogo por cima da casa vazia não conta: com "Ataque caiu!" aberta em cima
.linv:						; da casa de quem conjurava, ele não era nem "em casa" nem "ausente" e sumia da tela (até a v0.15)
	moveq	#5, d1
.celv:
	move.w	(a2)+, d0
	beq.s	.vok
	andi.w	#$7FF, d0
	cmpi.w	#St_CAIXA, d0
	bcs.s	.outra
.vok:
	dbf	d1, .celv
	lea	$74(a2), a2
	dbf	d5, .linv
	bset	d7, (Vv_RAM+$3D).l
.outra:
	addq.w	#1, d7
	cmpi.w	#5, d7
	bne.w	.casa
	move.b	(Vv_RAM+$3C).l, (Vv_Parados).l
	move.b	(Vv_RAM+$3D).l, d6	; vazias
	clr.w	(Vv_RAM+$3C).l
	; quem agiu e ainda não foi repintado (Vv_Ausente, um bit por casa)
	move.b	(Vv_Ausente).l, d1
	move.w	(Current_Actor_Index).l, d0
	beq.s	.poe
	cmpi.w	#5, d0
	bhi.s	.inimigo
	clr.w	(Vv_AusT).l
	cmpi.b	#8, (Current_Command).l		; combinação: todos os participantes
	bne.s	.um
	lea	($FFFF3830).l, a0
	move.w	(a0)+, d2
	subq.w	#1, d2
	bmi.s	.um
	cmpi.w	#3, d2
	bhi.s	.um
.parte:
	move.w	(a0), d3
	addq.l	#4, a0
	subq.w	#1, d3
	cmpi.w	#5, d3
	bcc.s	.pparte
	bset	d3, d1
.pparte:
	dbf	d2, .parte
.um:
	subq.w	#1, d0
	bset	d0, d1
	bra.s	.poe
.inimigo:
	addq.w	#1, (Vv_AusT).l			; no golpe dele o jogo esconde quem ficaria na frente
	cmpi.w	#12, (Vv_AusT).l
	bhi.s	.semausente
	move.w	(Current_Target_Index).l, d0
	subq.w	#1, d0
	cmpi.w	#5, d0
	bcc.s	.poe
	bclr	d0, d1
.poe:
	and.b	d6, d1
	move.b	d1, (Vv_Ausente).l
	rts
.fora:
	clr.b	(Vv_Parados).l
.semausente:
	clr.b	(Vv_Ausente).l
	rts

; d7 = casa -> a1 = células dela no plano A, a0 = mapa das costas. Preserva os outros
Vv_Celulas:
	move.w	d7, d0
	add.w	d0, d0
	lea	.pos(pc), a1
	movea.w	(a1,d0.w), a1
	move.w	d7, d0
	mulu.w	#$48, d0
	lea	($FFFF3000).l, a0
	adda.w	d0, a0
	rts
.pos:	dc.w	$87A2, $8796, $87AE, $878A, $87BA	; PB_CostasPos

; ------------------------------------------------------------------------------
; Onde está quem vai ou volta: d1, d2 = pés na tela (1/16 px, sem a altura do salto), d3 = escala, d4 = altura do salto (1/16), d0 = 0-256 (0 = na casa)
; d5 = progresso a usar, em quadros
Vv_Caminho:
	movem.l	d6-d7/a1, -(sp)
	mulu.w	#256, d5
	divu.w	(Vv_Dur).l, d5
	andi.l	#$FFFF, d5
	cmpi.w	#256, d5
	bls.s	.cabe
	move.w	#256, d5
.cabe:
	move.w	d5, d4				; 4p(1-p)
	move.w	#256, d0
	sub.w	d5, d0
	mulu.w	d0, d4
	lsr.l	#6, d4				; 0-256
	move.w	d4, -(sp)
	move.w	d5, d0				; suave: p²(3-2p)
	mulu.w	d5, d0
	lsr.l	#8, d0
	move.w	#768, d1
	sub.w	d5, d1
	sub.w	d5, d1
	mulu.w	d1, d0
	lsr.l	#8, d0
	cmpi.b	#3, (Vv_Est).l
	bne.s	.indo
	neg.w	d0
	addi.w	#256, d0
.indo:
	move.w	d0, d7
	; casa
	lea	(St_CamP).l, a1
	cmpi.w	#256, (Vv_DeE).l
	bne.s	.dacasa
	lea	(St_CamS).l, a1
.dacasa:
	move.w	(Vv_DeX).l, d1
	move.w	(Vv_DeY).l, d2
	bsr.w	St_NaCamera
	move.w	d1, d5
	move.w	d2, d6
	move.w	(Vv_DeE).l, d0
	mulu.w	4(a1), d0
	lsr.l	#8, d0
	move.w	d0, -(sp)
	; golpe
	lea	(St_CamS).l, a1
	move.w	(Vv_X).l, d1
	move.w	(Vv_Y).l, d2
	bsr.w	St_NaCamera
	sub.w	d5, d1
	muls.w	d7, d1
	asr.l	#8, d1
	add.w	d5, d1
	sub.w	d6, d2
	muls.w	d7, d2
	asr.l	#8, d2
	add.w	d6, d2
	move.w	(sp)+, d0
	move.w	4(a1), d3
	sub.w	d0, d3
	muls.w	d7, d3
	asr.l	#8, d3
	add.w	d0, d3
	move.w	(sp)+, d4			; salto: 34 px, ou 14 de um alvo a outro
	moveq	#34, d0
	cmpi.w	#256, (Vv_DeE).l
	bne.s	.alto
	moveq	#14, d0
.alto:
	cmpi.w	#6, (Vv_Ident).l		; Rika corre rente ao chão
	bne.s	.salta
	moveq	#6, d0
.salta:
	mulu.w	d0, d4
	lsr.l	#4, d4
	move.w	d7, d0
	movem.l	(sp)+, d6-d7/a1
	rts

; No lugar de St_PoeSprites (d0 = máscara): põe a camada dos sprites onde o personagem está
Vv_PoeSprites:
	move.b	(Vv_Est).l, d1
	beq.w	St_PoeSprites
	cmpi.b	#3, d1
	beq.w	St_PoeSprites
	cmpi.b	#2, d1
	bne.s	.indo
	bsr.w	St_PoeSprites			; no golpe: só inclina, em volta dos pés
	move.l	(Vv_MIncl).l, d0
	asr.l	#8, d0
	beq.s	.fim
	move.w	d0, -32+18(a3)
	move.w	d0, d5
	lea	(St_CamS).l, a1
	bsr.w	Vv_Pivo
	muls.w	#5, d5				; e avança: 5 px a 11 graus
	asr.l	#7, d5
	add.w	d5, -32+20(a3)
.fim:
	rts
.indo:
	move.w	d0, d7
	StCmd	StC_RecGrupo
	cmpi.w	#6, (Vv_Ident).l
	bne.s	.semrastro
	moveq	#3, d6				; Rika: imagens atrás dela
.rastro:
	move.w	(Vv_T).l, d5
	move.w	d6, d0
	add.w	d0, d0
	sub.w	d0, d5
	bmi.s	.semesta
	bsr.w	.uma
	moveq	#4, d0
	sub.w	d6, d0
	mulu.w	#44, d0
	move.b	d0, -32+3(a3)
	move.l	#$FF80A060, -32+24(a3)
.semesta:
	subq.w	#1, d6
	bne.s	.rastro
.semrastro:
	move.w	(Vv_T).l, d5
	cmpi.w	#4, (Vv_Ident).l
	bne.s	.normal
	; Rune: um vulto branco que some na casa e surge no golpe
	cmpi.w	#Vv_IDA/2, d5
	bcc.s	.surge
	moveq	#0, d5
	bsr.w	.uma
	move.w	(Vv_T).l, d0
	neg.w	d0
	addi.w	#Vv_IDA/2, d0
	bra.s	.vulto
.surge:
	move.w	(Vv_Dur).l, d5
	bsr.w	.uma
	move.w	(Vv_T).l, d0
	subi.w	#Vv_IDA/2-1, d0
.vulto:
	mulu.w	#42, d0
	cmpi.w	#255, d0
	bls.s	.v1
	move.w	#255, d0
.v1:
	move.b	d0, -32+3(a3)
	not.b	d0
	move.l	#$D0F0FF00, -32+24(a3)
	move.b	d0, -32+27(a3)
	bra.s	.solta
.normal:
	bsr.w	.uma
.solta:
	StCmd	StC_RecTudo
	rts
.uma:	; d5 = quadro, d7 = máscara
	movem.l	d6-d7, -(sp)
	bsr.w	Vv_Caminho
	movem.l	(sp)+, d6-d7
	movem.w	d1-d4, -(sp)
	move.w	d0, -(sp)
	move.w	d7, d0
	bsr.w	St_PoeSprites
	move.w	(sp)+, d0
	movem.w	(sp)+, d1-d4
	sub.w	d4, d2
	bsr.w	Vv_PoeEm
	; inclinado para a frente na subida
	move.w	(Vv_DeX).l, d1
	cmp.w	(Vv_X).l, d1
	bge.s	.esq
	neg.w	d4
.esq:
	asr.w	#1, d4
	muls.w	#-5, d4
	move.w	d4, -32+18(a3)
	rts

; a CAMADA recém-posta: pés da imagem em d1, d2 (1/16), escala d3
Vv_PoeEm:
	move.w	(Vv_X).l, d0
	lsl.w	#4, d0
	move.w	d0, -32+10(a3)
	sub.w	d0, d1
	move.w	d1, -32+20(a3)
	move.w	(Vv_Y).l, d0
	lsl.w	#4, d0
	move.w	d0, -32+12(a3)
	sub.w	d0, d2
	move.w	d2, -32+22(a3)
	move.w	d3, -32+14(a3)
	move.w	d3, -32+16(a3)
	rts
; a mesma imagem, com o pivô nos pés. a1 = câmera
Vv_Pivo:
	move.w	(Vv_X).l, d1
	move.w	(Vv_Y).l, d2
	bsr.w	St_NaCamera
	move.w	4(a1), d3
	bra.s	Vv_PoeEm

; Sombra de quem está nos sprites, antes deles
Vv_SombraAtor:
	move.b	(Vv_Est).l, d0
	beq.w	.fim
	cmpi.b	#3, d0
	beq.s	.elipse
	cmpi.b	#2, d0
	bne.s	.elipse
	StCmd	StC_SomAtor
	move.w	(Vv_Tile).l, d0
	move.w	d0, -32+6(a3)
	addi.w	#35, d0
	move.w	d0, -32+8(a3)
	bsr.w	.faixa
	move.w	d0, -32+10(a3)
	lea	(St_CamS).l, a1
	bra.w	Vv_CamDe20
.elipse:	; no ar: a tira do desenho sai, e uma elipse o acompanha pelo chão
	StCmd	StC_SomAtor
	move.b	#12, -32+1(a3)
	move.w	(Vv_Tile).l, d0
	move.w	d0, -32+6(a3)
	addi.w	#35, d0
	move.w	d0, -32+8(a3)
	bsr.w	.faixa
	move.w	d0, -32+10(a3)
	cmpi.w	#4, (Vv_Ident).l
	beq.s	.fim
	move.w	(Vv_T).l, d5
	bsr.w	Vv_Caminho
	StCmd	StC_RecGrupo
	StCmd	StC_SomElipse
	move.w	d1, -32+4(a3)
	subi.w	#32, d2
	move.w	d2, -32+6(a3)
	mulu.w	#22, d3
	lsr.l	#8, d3
	move.w	d3, -32+8(a3)
	lsr.w	#2, d3
	move.w	d3, -32+10(a3)
	lsr.w	#3, d4				; mais alto, mais fraca
	moveq	#120, d0
	sub.w	d4, d0
	bpl.s	.forca
	moveq	#0, d0
.forca:
	move.b	d0, -32+3(a3)
	StCmd	StC_RecTudo
.fim:
	rts
.faixa:	; a sombra pintada tem 3 linhas, contadas do pé (Vv_Y - 1); mais acima são as botas pretas
	move.w	(Vv_Y).l, d0
	subq.w	#3, d0
	rts

; quem volta, com a última imagem do golpe
Vv_PoeVolta:
	cmpi.b	#3, (Vv_Est).l
	bne.w	.fim
	tst.w	(Vv_N).l
	beq.w	.fim
	move.w	(Vv_T).l, d5
	bsr.w	Vv_Caminho
	StCmd	StC_RecGrupo
	StCmd	StC_Figura
	move.w	(Vv_N).l, -32+8(a3)
	move.l	(Vv_Arte).l, -32+24(a3)
	move.w	(Vv_Tile).l, -32+28(a3)
	move.w	d1, -32+10(a3)
	sub.w	d4, d2
	move.w	d2, -32+12(a3)
	move.w	d3, -32+14(a3)
	move.w	d3, -32+16(a3)
	cmpi.w	#4, (Vv_Ident).l
	bne.s	.normal
	move.w	(Vv_T).l, d0			; Rune só some; as costas aparecem na casa
	mulu.w	#28, d0
	cmpi.w	#255, d0
	bls.s	.v1
	move.w	#255, d0
.v1:
	move.l	#$D0F0FF00, -32+20(a3)
	move.b	d0, -32+23(a3)
	not.b	d0
	move.b	d0, -32+3(a3)
	lea	(St_CamS).l, a1
	move.w	(Vv_X).l, d1
	move.w	(Vv_Y).l, d2
	bsr.w	St_NaCamera
	move.w	d1, -32+10(a3)
	move.w	d2, -32+12(a3)
	move.w	4(a1), -32+14(a3)
	move.w	4(a1), -32+16(a3)
.normal:
	StCmd	StC_RecTudo
.fim:
	rts

; As costas de quem agiu, na casa dele, enquanto o jogo não as repinta.
Vv_PoeCostas:
	moveq	#0, d7				; a cada 8 quadros uma casa fica guardada em repouso
	move.w	(St_Tempo+2).l, d7
	moveq	#7, d0
	and.w	d7, d0
	bne.s	.guardada
	lsr.w	#3, d7
	divu.w	#5, d7
	swap	d7
	bsr.w	Vv_GuardaCostas
.guardada:
	moveq	#4, d7
.casa:
	btst	d7, (Vv_Ausente).l
	beq.s	.outra
	move.w	#255, d6
	cmp.b	(Vv_Casa).l, d7
	bne.s	.aparece
	move.b	(Vv_Est).l, d0
	beq.s	.aparece
	cmpi.b	#3, d0				; indo ou no golpe: não está em casa
	bne.s	.outra
	move.w	(Vv_T).l, d6			; volta: surgem no fim
	subi.w	#Vv_VOLTA-6, d6
	bmi.s	.outra
	mulu.w	#42, d6
	cmpi.w	#255, d6
	bls.s	.aparece
	move.w	#255, d6
.aparece:
	move.w	d7, -(sp)
	bsr.w	.desenha
	move.w	(sp)+, d7
.outra:
	dbf	d7, .casa
	rts
.desenha:
	move.w	d7, d0
	addq.w	#1, d0
	bsr.w	St_Lutador
	tst.w	(a0)
	ble.w	.fim
	cmpi.b	#5, fighter_routine+1(a0)	; apanhando: o piscar é do jogo
	beq.w	.fim
	movea.l	stats_addr(a0), a1
	move.b	status(a1), d0
	andi.b	#$44, d0
	bne.w	.fim
	movea.l	fighter_art_ptrs(a0), a4
	bsr.w	Vv_Celulas
	move.w	(a0), d5			; a primeira célula é sempre o primeiro tile; numa combinação o jogo muda a casa de lugar na VRAM
	andi.w	#$7FF, d5
	move.w	d7, d0
	addq.w	#1, d0
	bsr.w	St_Lutador
	bsr.w	St_SoQuem
	bne.s	.livre
	bsr.w	St_TemCaixa			; com a caixa de dano: sempre, por cima do buraco
	beq.w	.livre
	tst.b	(St_HerMasc).l
	bne.s	.livre
	; desenhado noutra coluna do plano A (tiro, bumerangue, conjuração)? Então ele não está ausente
	lea	($FFFF8800).l, a1		; linhas 16 e 19: a figura tem 6 linhas, e até a célula vazia dela usa o primeiro tile
	moveq	#1, d3
	move.w	#$7FF, d1
	moveq	#36, d4
.linA:
	moveq	#39, d2
.celA:
	move.w	(a1)+, d0
	and.w	d1, d0
	sub.w	d5, d0
	cmp.w	d4, d0
	bcs.w	.fim
	dbf	d2, .celA
	lea	$130(a1), a1
	dbf	d3, .linA
	cmpi.b	#8, (Current_Command).l		; participante de combinação nos sprites
	bne.s	.livre
	movem.w	d5-d7, -(sp)
	move.w	(Vv_Tile).l, -(sp)
	bsr.w	Vv_Mede
	move.w	(sp)+, (Vv_Tile).l
	tst.w	d5
	movem.w	(sp)+, d5-d7
	bne.w	.fim
.livre:
	move.w	d7, d0
	add.w	d0, d0
	lea	(Vv_CosN).l, a1
	move.w	(a1,d0.w), d3
	beq.w	.fim				; ainda não passou a vez dela
	lea	(Vv_CosTile).l, a1
	move.w	(a1,d0.w), d5
	move.w	d7, d4
	mulu.w	#288, d4
	addi.l	#$80000000+Vv_Costas-$800000, d4
	StCmd	StC_RecGrupo
	StCmd	StC_Figura
	clr.b	-32+1(a3)
	move.b	d6, -32+3(a3)
	move.l	d4, -32+4(a3)
	move.w	d3, -32+8(a3)
	move.l	2(a4), -32+24(a3)
	move.w	d5, -32+28(a3)
	bsr.w	Vv_Fole
	move.w	d7, d0
	add.w	d0, d0
	lea	Vv_CasaX(pc), a1
	move.w	(a1,d0.w), d1
	move.w	#168, d2
	lea	(St_CamP).l, a1
	bsr.w	St_NaCamera
	cmp.b	(St_OmbCasa).l, d7
	beq.s	.noombro
	bsr.w	St_OmbDesce
	add.w	d0, d2
.noombro:
	bsr.w	St_SoDesce
	add.w	d0, d2
	move.w	d1, -32+10(a3)
	move.w	d2, -32+12(a3)
	move.w	4(a1), -32+14(a3)
	move.w	4(a1), d0
	mulu.w	d6, d0
	lsr.l	#8, d0
	move.w	d0, -32+16(a3)
	StCmd	StC_RecTudo
.fim:
	rts

; Guarda as costas da casa d7 em peças. Numa combinação o jogo troca o mapa da casa pela pose do golpe: aí vale a cópia de antes. Estraga d0-d3, a0-a2
Vv_GuardaCostas:
	cmpi.b	#8, (Current_Command).l
	beq.s	.fim
	bsr.w	Vv_Celulas
	move.w	(a0), d0			; a primeira célula é sempre o primeiro tile da casa
	andi.w	#$7FF, d0
	move.w	d7, d1
	add.w	d1, d1
	lea	(Vv_CosTile).l, a1
	move.w	d0, (a1,d1.w)
	move.w	d7, d0
	mulu.w	#288, d0
	lea	(Vv_Costas).l, a2
	adda.l	d0, a2
	moveq	#0, d3				; peças
	moveq	#-48, d1			; y
.lin:
	moveq	#-24, d2
.col:
	move.w	(a0)+, d0
	beq.s	.vazia
	move.w	d1, (a2)+
	clr.w	(a2)+
	move.w	d0, (a2)+
	move.w	d2, (a2)+
	addq.w	#1, d3
.vazia:
	addq.w	#8, d2
	cmpi.w	#24, d2
	bne.s	.col
	addq.w	#8, d1
	bne.s	.lin
	move.w	d7, d1
	add.w	d1, d1
	lea	(Vv_CosN).l, a1
	move.w	d3, (a1,d1.w)
.fim:
	rts

; d7 = casa -> d6 = escala vertical da respiração, 8.8. Quem está mal respira mais depressa e mais fundo. Estraga d0, d1, a0, a1
Vv_Fole:
	move.w	d7, d0
	addq.w	#1, d0
	bsr.w	St_Lutador
	moveq	#4, d1
	move.w	#620, d6			; volta em 105 quadros
	movea.l	stats_addr(a0), a1
	move.w	max_hp(a1), d0
	lsr.w	#2, d0
	cmp.w	curr_hp(a1), d0
	bls.s	.bem
	moveq	#6, d1
	move.w	#1300, d6
.bem:
	move.w	(St_Tempo+2).l, d0
	mulu.w	d6, d0
	move.w	d7, d6
	mulu.w	#$3700, d6
	add.w	d6, d0
	andi.l	#$FFFF, d0
	move.w	d1, d6
	bsr.w	St_Seno
	add.w	d0, d6
	addi.w	#256, d6
	rts

; O grupo no plano A (d4 = máscara), cada casa parada com a sua respiração. No lugar do desenho inteiro quando há alguém parado
Vv_PoeGrupo:
	moveq	#-120, d5			; coluna da cena
	lea	.ordem(pc), a4
.fatia:
	move.b	(a4)+, d7
	bmi.s	.resto
	ext.w	d7
	btst	d7, (Vv_Parados).l
	beq.s	.fatia
	move.w	d7, d0
	add.w	d0, d0
	lea	Vv_CasaX(pc), a1
	move.w	(a1,d0.w), d3
	subi.w	#24, d3
	move.w	d5, d1
	cmp.w	d1, d3
	ble.s	.semvao
	movem.l	d3/d7, -(sp)
	moveq	#0, d0
	bsr.w	St_FatiaGrupo
	bsr.w	St_CaixaIgual
	movem.l	(sp)+, d3/d7
.semvao:
	move.w	d3, d1
	addi.w	#48, d3
	move.w	d3, d5
	moveq	#0, d0
	bsr.w	St_FatiaGrupo
	; pivô embaixo: a escala vertical respira
	move.w	#168*16, d0
	move.w	d0, -32+12(a3)
	bsr.w	Vv_Fole
	lea	(St_CamP).l, a1
	moveq	#0, d1
	move.w	#168, d2
	bsr.w	St_NaCamera
	subi.w	#168*16, d2
	move.w	d2, -32+22(a3)
	move.w	4(a1), d0
	mulu.w	d6, d0
	lsr.l	#8, d0
	move.w	d0, -32+16(a3)
	bsr.w	St_CaixaIgual
	bra.s	.fatia
.resto:
	move.w	d5, d1
	move.w	#440, d3
	moveq	#0, d0
	bsr.w	St_FatiaGrupo
	bra.w	St_CaixaIgual
.ordem:	dc.b	3, 1, 0, 2, 4, -1		; da esquerda para a direita
	even

; câmera a1 nos campos 20-28 (SOMBRAS, ESPELHO, CHÃO)
Vv_CamDe20:
	move.l	#(160*16)<<16|(104*16), -32+20(a3)
	move.w	4(a1), -32+24(a3)
	move.l	(a1), -32+26(a3)
	rts

; Antes do CHÃO: as sombras pretas do desenho dos inimigos. Depois dele, o espelho do piso das máquinas
Vv_SombraInimigos:
	tst.w	(Vehicle_Index).w
	bne.s	.fim
	StCmd	StC_SomInimigo
	lea	(St_CamE).l, a1
	bra.s	Vv_CamDe20
.fim:
	rts
Vv_Espelho:
	cmpi.b	#4, (Vv_Final).l
	bne.s	.fim
	moveq	#120, d0
	bsr.w	St_Alfa
	beq.s	.fim
	StCmd	StC_Piso
	move.b	d0, -32+3(a3)
	move.w	(St_Tempo+2).l, -32+14(a3)
	lea	(St_CamE).l, a1
	bsr.w	Vv_CamDe20
.fim:
	rts

; ------------------------------------------------------------------------------
; Partículas
; ------------------------------------------------------------------------------
; d0 = x, d1 = y (cena), d2.b = molde (-1 = nada), d3 = 1 no grupo. Preserva tudo
Vv_Nasce:
	tst.b	d2
	bmi.s	.sai
	tst.b	(Opc_Efeitos).l
	beq.s	.sai
	movem.l	d2/d4/a0-a1, -(sp)
	lea	(Vv_Emi).l, a0
	moveq	#Vv_EmiN-1, d4
.vaga:
	tst.w	(a0)
	beq.s	.usa
	lea	12(a0), a0
	dbf	d4, .vaga
	bra.s	.fim
.usa:
	addq.w	#1, (Vv_Nasceu).l
	andi.w	#$FF, d2
	move.w	#1, (a0)+
	move.w	d2, d4
	lsr.w	#3, d4
	lea	(Vv_Moldes).l, a1
	bset	d2, (a1,d4.w)
	move.w	d2, d4
	lsl.w	#5, d4
	lea	(Gp_Moldes).l, a1
	adda.w	d4, a1
	move.w	12(a1), d4
	add.w	20(a1), d4
	move.w	d4, (a0)+
	move.w	d0, (a0)+
	move.w	d1, (a0)+
	move.b	d2, (a0)+
	move.b	(SV_SORTE+1).l, (a0)+
	move.b	d3, (a0)+
	move.b	(Vv_Elem).l, (a0)
.fim:
	movem.l	(sp)+, d2/d4/a0-a1
.sai:
	rts

; Elemento da ação em curso -> d0
Vv_QualElem:
	moveq	#0, d0
	move.w	(Current_Command).l, d1
	move.w	d1, d2
	andi.w	#$FF, d1
	lsr.w	#8, d2
	cmpi.w	#6, (Current_Actor_Index).l
	bcs.s	.grupo
	cmpi.w	#2, d2
	beq.s	.tec
	cmpi.w	#3, d2
	bne.s	.fim
	lea	(Gp_Inimigo).l, a0
	cmpi.w	#Gp_InimigoN, d1
	bcc.s	.fim
	bra.s	.pega
.grupo:
	cmpi.w	#4, d2
	bne.s	.naoitem
	moveq	#12, d0
	rts
.naoitem:
	cmpi.w	#8, d2
	bne.s	.naocombo
	lea	(Gp_Combo).l, a0
	cmpi.w	#Gp_ComboN, d1
	bcc.s	.fim
	bra.s	.pega
.naocombo:
	cmpi.w	#3, d2
	bne.s	.tec1
	lea	(Gp_Habilidade).l, a0
	cmpi.w	#Gp_HabilidadeN, d1
	bcc.s	.fim
	bra.s	.pega
.tec1:
	cmpi.w	#2, d2
	bne.s	.fim
.tec:
	lea	(Gp_Tecnica).l, a0
	cmpi.w	#Gp_TecnicaN, d1
	bcc.s	.fim
.pega:
	move.b	(a0,d1.w), d0
.fim:
	rts

; Começo da ação: motes em quem conjura. Quando o efeito aparece na tela: o ar do elemento em volta de cada alvo.
Vv_Acao:
	move.w	(Current_Actor_Index).l, d0
	beq.s	.nada
	cmpi.w	#9, d0
	bhi.s	.nada
	tst.w	(Battle_Routine).l
	bne.s	.nada
	cmpi.b	#2, (St_Age).l
	bcc.s	.age
	bne.s	.nada
.age:
	swap	d0
	move.w	(Current_Command).l, d0
	cmp.l	(Vv_Chave).l, d0
	beq.s	.mesma
	move.l	d0, (Vv_Chave).l
	bsr.w	Vv_QualElem
	move.b	d0, (Vv_Elem).l
	sne	(Vv_Espera).l
	beq.s	.fim
	cmpi.b	#9, d0
	beq.s	.fim
	move.w	(Current_Actor_Index).l, d0
	bsr.w	Vv_Lugar
	moveq	#GP_CONJ, d2
	bra.w	Vv_Nasce
.nada:
	cmpi.b	#1, (St_Age).l			; no ataque simples a chave se desfaz: a próxima técnica começa de novo
	beq.s	.solta
	tst.w	(Battle_Routine).l
	beq.s	.fim
.solta:
	clr.l	(Vv_Chave).l
	clr.b	(Vv_Espera).l
	clr.b	(Vv_Elem).l
.fim:
	rts
.mesma:
	tst.b	(Vv_Espera).l
	beq.s	.fim
	cmpi.w	#2, (St_LuzN).l
	bcs.s	.fim
	; de que lado estão os alvos
	moveq	#0, d6
	move.b	(Vv_Elem).l, d6
	lsl.w	#2, d6
	move.w	(Current_Target_Index).l, d5
	ble.s	.todos
	cmpi.w	#9, d5
	bhi.s	.todos
	bsr.w	.noalvo
	beq.s	.fim				; o efeito ainda não chegou ao lado dele
	clr.b	(Vv_Espera).l
	move.w	d5, d0
	bra.s	.solta1
.todos:
	moveq	#6, d5
	cmpi.w	#6, (Current_Actor_Index).l
	scs	d0
	cmpi.b	#6*4, d6			; cura e apoio são no próprio lado
	beq.s	.troca
	cmpi.b	#12*4, d6
	bne.s	.lado
.troca:
	not.b	d0
.lado:
	tst.b	d0
	bne.s	.temlado
	moveq	#1, d5
.temlado:
	bsr.w	.noalvo
	beq.s	.fim
	clr.b	(Vv_Espera).l
	moveq	#4, d4
	cmpi.w	#1, d5
	beq.s	.cada
	moveq	#3, d4
.cada:
	move.w	d5, d0
	movem.w	d4-d6, -(sp)
	bsr.w	.solta1
	movem.w	(sp)+, d4-d6
	addq.w	#1, d5
	dbf	d4, .cada
	rts
.noalvo:	; Z = 1: os sprites ainda estão longe do lado de d5
	move.w	(St_LuzY).l, d0
	cmpi.w	#6, d5
	bcs.s	.baixo
	cmpi.w	#118, d0
	scs	d0
	tst.b	d0
	rts
.baixo:
	cmpi.w	#84, d0
	scc	d0
	tst.b	d0
	rts
.solta1:	; d0 = alvo, d6 = elemento x 4
	bsr.w	Vv_Lugar
	beq.s	.semalvo
	lea	(Gp_Efeitos).l, a0
	move.b	(a0,d6.w), d2
	bsr.w	Vv_Nasce
	move.b	1(a0,d6.w), d2
	bsr.w	Vv_Nasce
	cmpi.b	#7*4, d6
	beq.w	Vv_AcendeLente
.semalvo:
	rts

; d0 = lutador 1-9 -> d0, d1 = meio dele, d3 = 1 no grupo. Z = 1: vazio
Vv_Lugar:
	move.w	d0, d3
	bsr.w	St_Lutador
	cmpi.w	#6, d3
	bcs.s	.grupo
	moveq	#0, d3
	moveq	#88, d1
	move.w	fighter_x_pos(a0), d0
	subi.w	#$80, d0
	tst.w	(Vehicle_Index).w
	beq.s	.pronto
	move.w	#160, d0
	bra.s	.pronto
.grupo:
	add.w	d3, d3
	lea	Vv_CasaX-2(pc), a1
	move.w	(a1,d3.w), d1
	move.w	fighter_x_pos(a0), d0		; quem conjura ou apanha pode estar em outra coluna
	subi.w	#$80, d0
	move.w	d0, d3
	sub.w	d1, d3
	addi.w	#18, d3
	cmpi.w	#36, d3
	bls.s	.nacasa
	tst.b	(St_HerMasc).l			; a tela o mantém na casa
	beq.s	.fora
.nacasa:
	move.w	d1, d0				; perto da casa: o x guardado é o da janela dele
.fora:
	moveq	#1, d3
	move.w	#148, d1
.pronto:
	tst.w	(a0)
	rts

; Gancho em St_Olha, com a faísca escolhida: d0 = x, d1 = y, d2 = tipo (2 = morreu, 3 = no grupo), d6 = lutador 0-8. Preserva tudo
Vv_Golpe:
	movem.l	d0-d7/a0-a2, -(sp)
	move.w	d2, d7
	moveq	#0, d3
	cmpi.w	#5, d6
	scs	d3
	neg.b	d3
	tst.b	(Vv_Espera).l			; o golpe chegou antes de o efeito encostar no alvo: o ar do elemento nasce agora
	beq.s	.javeio
	clr.b	(Vv_Espera).l
	moveq	#0, d4
	move.b	(Vv_Elem).l, d4
	lsl.w	#2, d4
	lea	(Gp_Efeitos).l, a2
	move.b	(a2,d4.w), d2
	bsr.w	Vv_Nasce
	move.b	1(a2,d4.w), d2
	bsr.w	Vv_Nasce
.javeio:
	bsr.w	Vv_Lascas
	cmpi.w	#2, d7
	beq.w	.morre
	moveq	#0, d4
	move.b	(St_Age).l, d5
	cmpi.b	#2, d5
	bcs.s	.arma
	bsr.w	Vv_QualElem_
	bra.s	.elem
.arma:
	moveq	#9, d4				; lâmina; Demi e Wren atiram
	move.w	(Current_Actor_Index).l, d5
	cmpi.w	#6, d5
	bcc.s	.pancada
	move.l	d0, -(sp)
	move.w	d5, d0
	bsr.w	St_Lutador
	move.l	(sp)+, d0
	move.w	fighter_id(a0), d5
	subq.w	#7, d5
	cmpi.w	#1, d5
	bhi.s	.elem
	moveq	#10, d4
	bra.s	.elem
.pancada:
	moveq	#GP_PANC, d2
	bsr.w	Vv_Nasce
	moveq	#0, d4
.elem:
	lsl.w	#2, d4
	lea	(Gp_Efeitos+2).l, a2
	move.b	(a2,d4.w), d2
	bsr.w	Vv_Nasce
	move.b	1(a2,d4.w), d2
	bsr.w	Vv_Nasce
	cmpi.w	#1, d7				; crítico
	beq.s	.lente
	cmpi.w	#7*4, d4
	bne.s	.maquina
.lente:
	bsr.w	Vv_AcendeLente
.maquina:
	bsr.w	Vv_EMaquina
	bne.s	.fim
	moveq	#GP_MAQF, d2
	bsr.w	Vv_Nasce
	moveq	#GP_MAQA, d2
	bsr.w	Vv_Nasce
	bra.s	.fim
.morre:
	moveq	#GP_MORTE, d2
	bsr.w	Vv_Nasce
	bsr.w	Vv_EMaquina
	bne.s	.cinza
	lea	(Gp_Efeitos+10*4+2).l, a2
	move.b	(a2), d2
	bsr.w	Vv_Nasce
	move.b	1(a2), d2
	bsr.w	Vv_Nasce
	moveq	#GP_MAQF, d2
	bsr.w	Vv_Nasce
	bra.s	.fim
.cinza:
	moveq	#GP_CINZA, d2
	bsr.w	Vv_Nasce
.fim:
	movem.l	(sp)+, d0-d7/a0-a2
	rts

; Pedacinhos do inimigo que saltam no golpe, na cor mais viva dele. d0, d1 = lugar, d6 = lutador 0-8, d7 = 2 morreu. Preserva tudo
Vv_Lascas:
	movem.l	d0-d7/a0-a1, -(sp)
	subq.w	#5, d6
	bmi.w	.fim
	andi.w	#3, d6
	; a linha da paleta: a primeira célula com arte de inimigo na coluna dele
	move.w	d0, d4
	asr.w	#3, d4
	cmpi.w	#39, d4
	bhi.w	.fim
	add.w	d4, d4
	lea	($FFFF8000).l, a0
	adda.w	d4, a0
	moveq	#14, d5
.cel:
	move.w	(a0), d4
	move.w	d4, d2
	andi.w	#$7FF, d2
	cmpi.w	#$276, d2
	bcc.s	.achou
	lea	$80(a0), a0
	dbf	d5, .cel
	bra.s	.nasce				; fica a cor que ele tinha
.achou:
	andi.w	#$6000, d4
	rol.w	#8, d4				; linha x 32
	lea	(Palette_Table_Buffer+2).w, a0
	adda.w	d4, a0
	moveq	#3, d5				; a melhor diferença até aqui: cinza não serve
	move.l	#$C8B8A0, d4
	moveq	#14, d3
.cor:
	move.w	(a0)+, d2
	movem.w	d0-d1/d3, -(sp)
	moveq	#$E, d0				; menor em d0, maior em d1
	moveq	#0, d1
	moveq	#2, d3
.canal:
	move.w	d2, -(sp)
	andi.w	#$E, d2
	cmp.w	d0, d2
	bcc.s	.naomenor
	move.w	d2, d0
.naomenor:
	cmp.w	d1, d2
	bls.s	.naomaior
	move.w	d2, d1
.naomaior:
	move.w	(sp)+, d2
	ror.w	#4, d2
	dbf	d3, .canal
	ror.w	#4, d2
	sub.w	d0, d1
	cmp.w	d5, d1
	ble.s	.nao
	move.w	d1, d5
	moveq	#0, d4				; BGR de 4 bits -> RGB de 8
	moveq	#2, d3
.junta:
	move.w	d2, d0
	andi.w	#$E, d0
	mulu.w	#17, d0
	lsl.l	#8, d4
	move.b	d0, d4
	lsr.w	#4, d2
	dbf	d3, .junta
.nao:
	movem.w	(sp)+, d0-d1/d3
	dbf	d3, .cor
	lea	(Vv_PedCor).l, a1
	move.w	d6, d2
	lsl.w	#2, d2
	move.l	d4, (a1,d2.w)
.nasce:
	moveq	#0, d3
	move.b	(Vv_Elem).l, -(sp)
	move.b	d6, (Vv_Elem).l
	moveq	#GP_PED, d2
	bsr.w	Vv_Nasce
	tst.w	d7				; crítico e morte: mais alguns, maiores
	beq.s	.poucos
	moveq	#GP_PED2, d2
	bsr.w	Vv_Nasce
.poucos:
	move.b	(sp)+, (Vv_Elem).l
.fim:
	movem.l	(sp)+, d0-d7/a0-a1
	rts

Vv_QualElem_:	; -> d4, sem estragar d0-d2
	movem.l	d0-d2/a0, -(sp)
	bsr.w	Vv_QualElem
	move.w	d0, d4
	movem.l	(sp)+, d0-d2/a0
	rts

; d6 = lutador 0-8 -> Z = 1: máquina. Estraga d5, a0
Vv_EMaquina:
	cmpi.w	#5, d6
	bcs.s	.nao
	lea	(Obj_Fighters).l, a0
	move.w	d6, d5
	lsl.w	#6, d5
	move.w	fighter_id(a0,d5.w), d5
	lea	(Gp_Maquinas).l, a0
.um:
	cmp.b	(a0), d5
	beq.s	.fim
	cmpi.b	#$FF, (a0)+
	bne.s	.um
.nao:
	moveq	#1, d5
.fim:
	rts

Vv_AcendeLente:
	move.w	#130, (Vv_Lente).l
	move.w	d0, (Vv_LenX).l
	move.w	d1, (Vv_LenY).l
	rts

; Emissores e lente, com St_PoeFaiscas
Vv_PoeParticulas:
	lea	(Vv_Emi).l, a2
	moveq	#Vv_EmiN-1, d6
.uma:
	move.w	(a2), d0
	beq.w	.proxima
	lea	(St_CamE).l, a1
	tst.b	10(a2)
	beq.s	.inimigo
	lea	(St_CamP).l, a1
.inimigo:
	moveq	#0, d1
	move.b	8(a2), d1
	move.w	d1, d5
	lsl.w	#5, d1
	lea	(Gp_Moldes).l, a0
	adda.w	d1, a0
	bsr.w	St_Cmd
	move.w	d0, -32+10(a3)
	move.b	9(a2), -32+31(a3)
	moveq	#0, d2				; forte: mais
	cmpi.b	#2, (Opc_Efeitos).l
	bne.s	.sutil
	move.b	-32+14(a3), d2
	move.w	d2, d1
	lsr.w	#1, d1
	add.w	d1, d2
	addq.w	#2, d2
	move.b	d2, -32+14(a3)
.sutil:
	cmpi.w	#GP_PED, d5
	bcs.s	.semlasca
	moveq	#3, d1				; lascas: a cor de quem levou o golpe
	and.b	11(a2), d1
	lsl.w	#2, d1
	lea	(Vv_PedCor).l, a0
	move.l	(a0,d1.w), d1
	lsl.l	#8, d1
	move.b	-32+19(a3), d1
	move.l	d1, -32+16(a3)
	bra.s	.cor
.semlasca:
	cmpi.w	#GP_CONJ, d5
	bne.s	.cor
	moveq	#0, d1
	move.b	11(a2), d1
	lsl.w	#2, d1
	lea	(Gp_Cores).l, a0
	move.l	(a0,d1.w), d1
	lsl.l	#8, d1
	move.b	#1, d1
	move.l	d1, -32+16(a3)
.cor:
	move.w	4(a2), d1
	move.w	6(a2), d2
	add.w	-32+6(a3), d2
	bsr.w	St_NaCamera
	move.w	d1, -32+4(a3)
	move.w	d2, -32+6(a3)
	addq.w	#1, d0
	cmp.w	2(a2), d0
	bls.s	.vive
	moveq	#0, d0
.vive:
	move.w	d0, (a2)
.proxima:
	lea	12(a2), a2
	dbf	d6, .uma
	move.w	(Vv_Lente).l, d0
	beq.s	.fim
	lea	(St_CamE).l, a1
	move.w	(Vv_LenX).l, d1
	move.w	(Vv_LenY).l, d2
	bsr.w	St_NaCamera
	StCmd	StC_Lente
	move.w	d1, -32+4(a3)
	move.w	d2, -32+6(a3)
	move.b	d0, -32+3(a3)
	subi.w	#7, d0
	bcc.s	.lente
	moveq	#0, d0
.lente:
	move.w	d0, (Vv_Lente).l
.fim:
	rts

; ------------------------------------------------------------------------------
; Cenários, logo depois do plano B
; ------------------------------------------------------------------------------
Vv_Cenario:
	moveq	#0, d7
	move.w	(Fighter_Enemy_1+fighter_id).l, d0
	move.b	(PlusW_Fundo).l, d1
	tst.w	(Vehicle_Index).w
	beq.s	.ape
	cmpi.w	#3, (Vehicle_Index).w
	bne.w	.guarda
	cmpi.b	#3, d1
	bne.w	.guarda
	moveq	#2, d7
	bra.w	.guarda
.ape:
	cmpi.b	#$FE, d1
	bne.s	.naozio
	cmpi.w	#EnemyID_Zio, d0
	beq.s	.zio
	cmpi.w	#EnemyID_Zio2, d0
	beq.s	.zio
	cmpi.w	#EnemyID_Zio3, d0
	bne.w	.guarda
.zio:
	moveq	#1, d7
	bra.w	.guarda
.naozio:
	cmpi.w	#EnemyID_ProfoundDarkness1, d0
	bcs.s	.naofinal
	cmpi.w	#EnemyID_ProfoundDarkness3, d0
	bhi.s	.naofinal
	moveq	#3, d7
	bra.s	.guarda
.naofinal:
	cmpi.b	#6, d1
	bcs.s	.guarda
	cmpi.b	#$C, d1
	bhi.s	.naomaq
	moveq	#4, d7
	bra.s	.guarda
.naomaq:
	cmpi.b	#$F, d1
	beq.s	.pedras
	cmpi.b	#$12, d1
	beq.s	.pedras
	cmpi.b	#$1B, d1
	bne.s	.guarda
.pedras:
	moveq	#5, d7
.guarda:
	move.b	d7, (Vv_Final).l
	cmpi.b	#1, d7
	beq.s	.pzio
	cmpi.b	#2, d7
	beq.w	.pmar
	cmpi.b	#3, d7
	beq.w	.pfinal
	cmpi.b	#5, d7
	beq.w	.ppedras
	rts
.pzio:
	move.w	#200, d0
	bsr.w	St_Alfa
	beq.w	.fim
	StCmd	StC_MarZio
	move.b	d0, -32+3(a3)
	bra.s	.mar
.mar:
	move.l	(St_Tempo).l, -32+8(a3)
	move.w	(St_CamB+2).l, d0
	asr.w	#4, d0
	add.w	d0, -32+4(a3)
	move.w	(St_CamB).l, d0
	asr.w	#4, d0
	neg.w	d0
	move.w	d0, -32+26(a3)
	rts
.pmar:
	move.w	#235, d0
	bsr.w	St_Alfa
	beq.w	.fim
	StCmd	StC_MarAgua
	move.b	d0, -32+3(a3)
	bra.w	.mar
.pfinal:
	StCmd	StC_Tunel
	move.l	(St_Tempo).l, -32+8(a3)
	move.w	(St_CamB).l, d0
	asr.w	#4, d0
	add.w	d0, -32+4(a3)
	; o corpo dele continua no plano B, da linha 120 para baixo
	StCmd	StC_Camada
	move.w	#1, -32+4(a3)
	move.w	#9, -32+6(a3)
	move.b	#120, -32+28(a3)
	lea	(St_CamB).l, a1
	bra.w	St_PoeCamera
.ppedras:
	tst.b	(Opc_Clima).l
	beq.s	.fim
	move.w	#230, d0
	bsr.w	St_Alfa
	beq.s	.fim
	moveq	#GP_PEDRI, d1
	bsr.w	.pedra
	moveq	#GP_PEDRA, d1
.pedra:
	lsl.w	#5, d1
	lea	(Gp_Moldes).l, a0
	adda.w	d1, a0
	bsr.w	St_Cmd
	move.b	d0, -32+3(a3)
	move.w	(St_Tempo+2).l, d2
	andi.w	#$3FFF, d2
	addi.w	#300, d2
	move.w	d2, -32+10(a3)
	move.w	#160, d1
	moveq	#96, d2
	lea	(St_CamB).l, a1
	bsr.w	St_NaCamera
	move.w	d1, -32+4(a3)
	move.w	d2, -32+6(a3)
.fim:
	rts

StC_SomInimigo:	St_C $1D,0,0,150
	dc.w	$12, $276, $5FF, 90, 126		; o balanço do jogo desce o plano alguns pontos
	dc.b	2, 7
	dc.w	0, 0, 0, 0, 0, 0, 0, 0
StC_SomAtor:	St_C $1D,8,0,150
	dc.w	$24, 0, 0, 92, 150
	dc.b	1, 7
	dc.w	0, 0, 0, 0, 0, 0, 0, 0
StC_SomElipse:	St_C $12,0,0,120
	dc.w	0, 0, 0, 0
	dc.l	$04040A00, 0, 0, 0, 0
StC_Figura:	St_C $19,16,0,255
	dc.l	$80000000+Vv_Pecas-$800000	; endereço de recurso
	dc.w	0, 0, 0, 256, 256, 0
	dc.l	0, 0
	dc.w	0, $100
StC_Lente:	St_C $13,1,0,255
	dc.w	0, 0, 30
	dc.b	$FF, $F4, $D8, 0
	dc.w	0
	dc.l	0, 0, 0, 0
StC_Piso:	St_C $1E,0,0,80
	dc.w	$12, $276, $5FF, 112, 40, 0
	dc.b	5, 0
	dc.w	0, 0, 0, 0, 0, 0
	dc.b	26, 0
StC_MarZio:	St_C $1B,0,0,200
	dc.w	62, 192
	dc.l	0, $08247800, $80C8FF40
	dc.w	3, -14, 200, 0
	dc.l	$F0FCFF00
StC_MarAgua:	St_C $1B,0,0,235
	dc.w	86, 128
	dc.l	0, $10308801, $4878C8FF
	dc.w	2, -26, 150, 0
	dc.l	$D0E8FF00
StC_Tunel:	St_C $1C,0,0,255
	dc.w	160, 64
	dc.l	0
	dc.b	3, 6				; as seis cores que o jogo faz correr no fundo
	dc.w	24, 0, 200, 0, 192
	dc.b	0, 0, 0, 200
	dc.w	40, 0
