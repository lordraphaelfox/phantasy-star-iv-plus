; Phantasy Star IV Plus: widescreen, detecção do núcleo, espera do VBlank.
;
; Ideia do campo: a câmera do jogo (Camera_X_Pos_*) não muda, e com ela eventos, colisão e gatilhos. O que muda é a
; câmera DA IMAGEM = câmera do jogo + desvio. No Wide ela para 40 px antes de cada borda do mapa. Só usam a da imagem:
; rolagem, desenho do mapa, sprites do mundo e janelas. Com Plus_Margem = 0 o desvio é sempre 0 e tudo sai como na base.
	include	"plus/nucleo.inc"

PlusW_DesvA    = PlusWide_RAM+2	; word: câmera da imagem - câmera do jogo, plano A
PlusW_DesvB    = PlusWide_RAM+4	; word: idem, plano B
PlusW_DesvSpr  = PlusWide_RAM+6	; word: desvio usado no último cálculo de X de sprite do campo
PlusW_Sonda    = PlusWide_RAM+8	; 2 bytes: status das duas sondas (testes)
PlusW_Wide     = PlusWide_RAM+10	; byte: 1 = núcleo Wide
PlusW_Voltas   = PlusWide_RAM+12	; word: esperas de V-int terminadas (testes de velocidade)
PlusW_Faltas   = PlusWide_RAM+14	; word: V-ints com o laço esperando que não fizeram o trabalho (testes)
PlusW_CorteX   = PlusWide_RAM+16	; word: $17F + 2 * margem (corte de sprites)
PlusW_Fundo    = PlusWide_RAM+18	; byte: número do fundo da batalha; $FE = nuvens do Zio, $FD = Dark Force 2 surgindo (par com o de baixo)
PlusW_FundoTipo = PlusWide_RAM+19	; byte: 0 = medir no próximo envio, 1 = 40 colunas (faixas por conta do mod), 2 = 64; bit 7 = parado (efeito desenhando no plano B)
PlusW_MapaA    = PlusWide_RAM+20	; byte: o plano A mostra o mapa do campo (só assim há desvio)
PlusW_MapaB    = PlusWide_RAM+21	; byte: idem, plano B

; ------------------------------------------------------------------------------
; Boot: Plus_Margem = 40 no Genesis Plus GX Wide, 0 nos outros. Chamada antes de MainGameVDPSetup, com SR em $2700.
; ------------------------------------------------------------------------------
PlusW_Detecta:
	movem.l	d0-d2/a0-a2, -(sp)
	jsr	(St_Boot).l
	moveq	#0, d0
	tst.b	(PlusW_Wide).l
	beq.s	.normal
	moveq	#40, d0
.normal:
	move.w	d0, (Plus_Margem).l
	add.w	d0, d0
	addi.w	#$17F, d0
	move.w	d0, (PlusW_CorteX).l
	movem.l	(sp)+, d0-d2/a0-a2
	rts


; ------------------------------------------------------------------------------
; Desvio da imagem. d0.w = câmera do jogo, d1.b = largura do mapa em chunks - 1 -> d0.w = desvio. Estraga d1.
; Os mapas do mundo (0 e 1) dão a volta e não têm borda.
; ------------------------------------------------------------------------------
PlusW_Desvio:
	tst.w	(Plus_Margem).l
	beq.s	.zero
	cmpi.w	#2, (Field_Map_Index).w
	bcs.s	.zero
	andi.w	#$FF, d1
	addq.w	#1, d1
	lsl.w	#5, d1
	subi.w	#320+40, d1	; última posição da câmera da imagem
	sub.w	d0, d1
	bmi.s	.fim		; passou: desvio negativo
	moveq	#40, d1
	sub.w	d0, d1
	bpl.s	.fim		; antes da primeira: desvio positivo
.zero:
	moveq	#0, d0
	rts
.fim:
	move.w	d1, d0
	rts

PlusW_DesvioA:
	move.w	(Camera_X_Pos_FG).w, d0
	move.b	(Map_Row_Size_FG).w, d1
PlusW_DesvioA2:
	tst.b	(PlusW_MapaA).l
	bne.s	PlusW_Desvio
	moveq	#0, d0
	rts
PlusW_DesvioB:
	move.w	(Camera_X_Pos_BG).w, d0
	move.b	(Map_Row_Size_BG).w, d1
PlusW_DesvioB2:
	tst.b	(PlusW_MapaB).l
	bne.s	PlusW_Desvio
	moveq	#0, d0
	rts

PlusW_AtualizaA:
	movem.l	d0-d1, -(sp)
	bsr.s	PlusW_DesvioA
	move.w	d0, (PlusW_DesvA).l
	movem.l	(sp)+, d0-d1
	rts

PlusW_AtualizaB:
	movem.l	d0-d1, -(sp)
	bsr.s	PlusW_DesvioB
	move.w	d0, (PlusW_DesvB).l
	movem.l	(sp)+, d0-d1
	rts

; Telas que não são mapa: a imagem volta a ser a do jogo.
PlusW_SemMapa:
	clr.w	(PlusW_DesvB).l
	clr.b	(PlusW_MapaB).l
PlusW_SemMapaA:
	clr.w	(PlusW_DesvA).l
	clr.b	(PlusW_MapaA).l
	rts

; Primeiro chunk desenhado do plano -> d5. No Wide, 2 chunks antes da câmera da imagem (a faixa esquerda); os 16 chunks
; do plano cobrem de -64 a +448 px. Refaz o desvio antes.
PlusW_ChunkInicialA:
	cmpi.w	#8, (Game_Mode_Index).w
	bne.s	.pronto
	clr.w	(St_MapaCls).l			; carga do mapa, Chunk_Table já é a nova: refaz a lista de tiles de água
.pronto:
	move.b	#1, (PlusW_MapaA).l
	bsr.s	PlusW_AtualizaA
	move.w	(Camera_X_Pos_FG).w, d5
	add.w	(PlusW_DesvA).l, d5
	bra.s	PlusW_ChunkInicial
PlusW_ChunkInicialB:
	move.b	#1, (PlusW_MapaB).l
	bsr.s	PlusW_AtualizaB
	move.w	(Camera_X_Pos_BG).w, d5
	add.w	(PlusW_DesvB).l, d5
PlusW_ChunkInicial:
	tst.w	(Plus_Margem).l
	bne.s	.wide
	lsr.w	#5, d5
	rts
.wide:
	asr.w	#5, d5
	subq.w	#2, d5
	bpl.s	.ret
	add.w	(Saved_Map_Row_Size).w, d5	; antes do começo: dá a volta, como o AdjustRowChunkNum
	addq.w	#1, d5
.ret:
	rts

; Fim de RefreshPlaneBG. The Edge ($100-$108): o plano B é uma arte de 44 colunas parada, balançada linha a linha; o resto
; do mapa é vazio. No Wide ela fica onde está (sem desvio) e as colunas 44-63 viram espelho das pontas: 44-53 = 43-34 e
; 63-54 = 0-9.
PlusW_FundoParado:
	tst.w	(Plus_Margem).l
	beq.s	.ret
	cmpi.w	#$100, (Field_Map_Index).w
	bcs.s	.ret
	cmpi.w	#$108, (Field_Map_Index).w
	bhi.s	.ret
	clr.w	(PlusW_DesvB).l
	clr.b	(PlusW_MapaB).l
	movem.l	d0/d6-d7/a0-a3, -(sp)
	lea	(Plane_B_Buffer).w, a0
	moveq	#31, d7
.linha:
	lea	88(a0), a1	; coluna 44, para a direita
	lea	(a1), a2	; coluna 43, para a esquerda
	lea	128(a0), a3	; coluna 63, para a esquerda
	moveq	#9, d6
.col:
	move.w	-(a2), d0
	eori.w	#$800, d0
	move.w	d0, (a1)+
	move.w	(a0)+, d0
	eori.w	#$800, d0
	move.w	d0, -(a3)
	dbf	d6, .col
	lea	128-20(a0), a0
	dbf	d7, .linha
	movem.l	(sp)+, d0/d6-d7/a0-a3
.ret:
	rts

; Mapas de 48 chunks das esteiras (redesenho do plano A inteiro): idem, com a largura fixa.
PlusW_ChunkInicial48:
	move.w	#$2F, (Saved_Map_Row_Size).w
	bra.w	PlusW_ChunkInicialA

; Fim de UpdateCameraXPosFG/BG, fora do mapa do mundo. d1.l = câmera do jogo antes do passo. O jogo troca a flag "coluna
; nova" quando a câmera DELE muda de chunk; no Wide quem manda é a da imagem.
PlusW_FlagA:
	tst.w	(Plus_Margem).l
	beq.s	.ret
	move.l	(PlusW_DesvA).l, -(sp)
	bsr.w	PlusW_AtualizaA
	move.w	(sp)+, d0		; desvio de antes, plano A
	addq.l	#2, sp
	swap	d1
	move.w	(Camera_X_Pos_FG).w, d2
	eor.w	d1, d2
	btst	#5, d2
	beq.s	.jogo
	bchg	#0, (Map_X_Refresh_Flags_FG).w	; desfaz a troca do jogo
.jogo:
	add.w	d0, d1
	move.w	(Camera_X_Pos_FG).w, d2
	add.w	(PlusW_DesvA).l, d2
	eor.w	d1, d2
	btst	#5, d2
	beq.s	.ret
	bchg	#0, (Map_X_Refresh_Flags_FG).w
.ret:
	rts

PlusW_FlagB:
	tst.w	(Plus_Margem).l
	beq.s	.ret
	move.l	(PlusW_DesvA).l, -(sp)
	bsr.w	PlusW_AtualizaB
	move.w	(sp)+, d0		; desvio de antes, plano A
	move.w	(sp)+, d0		; plano B
	swap	d1
	move.w	(Camera_X_Pos_BG).w, d2
	eor.w	d1, d2
	btst	#5, d2
	beq.s	.jogo
	bchg	#0, (Map_X_Refresh_Flags_BG).w	; desfaz a troca do jogo
.jogo:
	add.w	d0, d1
	move.w	(Camera_X_Pos_BG).w, d2
	add.w	(PlusW_DesvB).l, d2
	eor.w	d1, d2
	btst	#5, d2
	beq.s	.ret
	bchg	#0, (Map_X_Refresh_Flags_BG).w
.ret:
	rts

; FieldObj_CalcSpritePos: d0.l = X do objeto já menos a câmera (16.16, +$80), a4 = objeto preso ao mundo.
; Desconta o desvio que a câmera terá depois do passo deste quadro (é com ela que o sprite aparece).
PlusW_SpriteX:
	tst.w	(Plus_Margem).l
	beq.s	.ret
	movem.l	d0-d1, -(sp)
	tst.b	($FFFFEC24).w
	bne.s	.planob
	move.l	(Camera_X_Pos_FG).w, d0
	add.l	(Camera_X_Step_Counter_FG).w, d0
	move.b	(Map_Row_Size_FG).w, d1
	swap	d0
	bsr.w	PlusW_DesvioA2
	bra.s	.calc
.planob:
	move.l	(Camera_X_Pos_BG).w, d0
	add.l	(Camera_X_Step_Counter_BG).w, d0
	move.b	(Map_Row_Size_BG).w, d1
	swap	d0
	bsr.w	PlusW_DesvioB2
.calc:
	move.w	d0, (PlusW_DesvSpr).l
	swap	d0
	clr.w	d0
	sub.l	d0, (sp)
	movem.l	(sp)+, d0-d1
.ret:
	rts

; Mapa do mundo: d0.w = X de tela + $80 já calculado. Objeto do fim do mapa visto pela faixa esquerda dá a volta.
PlusW_SpriteXMundo:
	clr.w	(PlusW_DesvSpr).l
	tst.w	(Plus_Margem).l
	beq.s	.ret
	cmpi.w	#4096-128, d0
	blt.s	.ret
	subi.w	#4096, d0
.ret:
	rts

; ------------------------------------------------------------------------------
; Batalha: a arte do fundo tem 40 colunas (a dos campos abertos tem 64). Antes de cada envio de linhas do buffer do plano
; B para a VRAM, copia as pontas da própria arte para as colunas 40-63 dessas linhas. Pega todo efeito que redesenha o fundo.
; d0.l = origem / 2, d1.w = destino na VRAM, d2.w = words. Chamada por QueueDMACommands, que já guardou d0-d3/a0.
; ------------------------------------------------------------------------------
PlusW_FundoFaixas:
	cmpi.w	#$10, (Game_Mode_Index).w
	bcs.w	.ret
	tst.w	(Vehicle_Index).w
	beq.s	.planob
	cmpi.w	#$D000, d1
	bcs.w	PlusW_Painel
.planob:
	cmpi.w	#$E000, d1
	bcs.w	.ret
	cmpi.w	#$EE00, d1
	bcc.w	.ret
	movem.l	d0-d3/d7/a0-a3, -(sp)
	move.w	d1, d7
	andi.w	#$F80, d7
	lea	(Plane_B_Buffer).w, a0
	adda.w	d7, a0		; primeira linha
	lsr.w	#6, d2		; linhas
	beq.w	.fim
	tst.b	(PlusW_FundoTipo).l
	bne.s	.medido
	bsr.w	PlusW_MedeFundo
.medido:
	cmpi.b	#1, (PlusW_FundoTipo).l
	bne.w	.fim
	subq.w	#1, d2
	moveq	#0, d0
	move.b	(PlusW_Fundo).l, d0
	cmpi.b	#$FD, d0
	beq.s	.espelho
	cmpi.b	#$20, d0
	bcc.s	.volta
	lea	PlusW_FundoEspelho(pc), a1
	move.b	(a1,d0.w), d0
	bne.s	.espelho
.volta:
	movea.l	a0, a2
	cmpi.b	#$FE, (PlusW_Fundo).l
	bne.s	.copia
	cmpa.w	#(Plane_B_Buffer+21*$80)&$FFFF, a0
	bcs.s	.copia
	cmpa.w	#(Plane_B_Buffer+24*$80)&$FFFF, a0
	bcc.s	.copia
	lea	-3*$80(a0), a2	; nuvens do Zio: as linhas 21-23 só têm arte onde a janela não cobre
.copia:
	lea	80(a0), a1
	movem.l	(a2), d0-d1/d3/d7/a3
	movem.l	d0-d1/d3/d7/a3, (a1)
	move.l	20(a2), 20(a1)	; 40-51 = 0-11
	movem.l	56(a2), d0-d1/d3/d7/a3
	movem.l	d0-d1/d3/d7/a3, 24(a1)
	move.l	76(a2), 44(a1)	; 52-63 = 28-39
	lea	$80(a0), a0
	dbf	d2, .volta
	bra.s	.fim
.espelho:
	move.w	#$800, d3
	lea	80(a0), a1
	cmpi.b	#$FD, (PlusW_Fundo).l
	bne.s	.vira
	cmpa.w	#(Plane_B_Buffer+8*$80)&$FFFF, a0
	bcs.s	.vira
	moveq	#23, d7		; Dark Force 2: só as asas passam da borda; as patas não
.limpa:
	clr.w	(a1)+
	dbf	d7, .limpa
	lea	$80(a0), a0
	bra.s	.proxima
.vira:
	movea.l	a1, a2
	moveq	#11, d7
.dir:
	move.w	-(a2), d0
	eor.w	d3, d0
	move.w	d0, (a1)+	; 40-51 = 39-28 viradas
	dbf	d7, .dir
	lea	$80(a0), a1
	moveq	#11, d7
.esq:
	move.w	(a0)+, d0
	eor.w	d3, d0
	move.w	d0, -(a1)	; 63-52 = 0-11 viradas
	dbf	d7, .esq
	lea	$80-24(a0), a0
.proxima:
	dbf	d2, .espelho
.fim:
	movem.l	(sp)+, d0-d3/d7/a0-a3
.ret:
	rts

; 1 = a arte não emenda a coluna 39 com a 0: faixas espelhadas. Medido pela diferença entre as colunas de pixels.
PlusW_FundoEspelho:
	dc.b	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	dc.b	1, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 1, 0, 0

; Batalha de veículo: o painel é o plano A, linhas 15-27, 40 colunas. Nas faixas vai o espelho das pontas dele, menos onde
; uma janela aberta cobre a ponta (janela = tiles $680-$7FF: a faixa fica com o que tinha).
PlusW_Painel:
	movem.l	d0-d3/d7/a0-a2, -(sp)
	cmpi.w	#$C000, d1
	bcs.s	.fim
	lea	(Plane_A_Buffer+15*$80).w, a0
	moveq	#12, d7
.linha:
	lea	80(a0), a1	; 40-51 = 39-28 viradas
	movea.l	a1, a2
	moveq	#11, d3
.dir:
	move.w	-(a2), d0
	bsr.s	.celula
	move.w	d0, (a1)+
	dbf	d3, .dir
	lea	$80(a0), a1	; 63-52 = 0-11 viradas
	movea.l	a0, a2
	moveq	#11, d3
.esq:
	move.w	(a2)+, d0
	subq.l	#2, a1
	bsr.s	.celula
	move.w	d0, (a1)
	dbf	d3, .esq
	lea	$80(a0), a0
	dbf	d7, .linha
.fim:
	movem.l	(sp)+, d0-d3/d7/a0-a2
	rts
.celula:
	move.w	d0, d2
	beq.s	.pronta
	andi.w	#$7FF, d2
	cmpi.w	#$680, d2
	bcc.s	.janela
	eori.w	#$800, d0
	rts
.janela:
	move.w	(a1), d0
.pronta:
	rts

; X-Burst: a cada passo o jogo pinta uma coluna do fundo para cada lado, do centro para fora (d0 = passo x 2, 2 a 40;
; d2 = tile). As faixas ficam como estão e viram brancas no último passo, quando o branco chega nelas.
PlusW_Clarao:
	bset	#7, (PlusW_FundoTipo).l
	cmpi.w	#40, d0
	bne.s	.ret
	tst.w	(Plus_Margem).l
	beq.s	.ret
	movem.l	d6-d7/a0, -(sp)
	lea	(Plane_B_Buffer+80).w, a0
	moveq	#$11, d7
.linha:
	moveq	#23, d6
.col:
	move.w	d2, (a0)+
	dbf	d6, .col
	lea	80(a0), a0
	dbf	d7, .linha
	movem.l	(sp)+, d6-d7/a0
.ret:
	rts

; Colunas 40-63 todas iguais entre si nas 24 linhas da arte (0 ou um tile de enchimento) = fundo de 40 colunas.
PlusW_MedeFundo:
	movem.l	d0-d1/d6-d7/a1, -(sp)
	lea	(Plane_B_Buffer+80).w, a1
	move.w	(a1), d1
	moveq	#23, d7
.linha:
	moveq	#23, d6
.celula:
	cmp.w	(a1)+, d1
	dbne	d6, .celula
	bne.s	.largo
	lea	80(a1), a1
	dbf	d7, .linha
	moveq	#1, d0		; 40 colunas
	bra.s	.fim
.largo:
	moveq	#2, d0
.fim:
	move.b	d0, (PlusW_FundoTipo).l
	movem.l	(sp)+, d0-d1/d6-d7/a1
	rts

; Faixas horizontais da entrada de batalha: d1 = colunas a pintar -> o plano todo no Wide.
PlusW_Largura64:
	tst.w	(Plus_Margem).l
	beq.s	.ret
	moveq	#$40, d1
.ret:
	rts

; Tela "Fin." do encerramento: quadro preto de 24 colunas à esquerda do mapa, mais 5 da faixa no Wide.
PlusW_ColunaFin:
	tst.w	(Plus_Margem).l
	beq.s	.ret
	moveq	#-5, d3
.ret:
	rts
PlusW_LarguraFin:
	tst.w	(Plus_Margem).l
	beq.s	.ret
	addq.w	#5, d1
.ret:
	rts

; Arte de 40 colunas e d2 linhas já posta num plano: a1 = célula do canto no buffer. As outras 24 colunas têm o que havia
; antes (mapa ou nada); no Wide recebem as pontas da própria arte (40-51 = 0-11, 52-63 = 28-39).
PlusW_FaixasArte:
	tst.w	(Plus_Margem).l
	beq.s	.ret
	movem.l	d0-d4/d7/a0-a1, -(sp)
	moveq	#0, d4
	bra.s	PlusW_FaixasComum
.ret:
	rts

; Idem, com as pontas viradas (40-51 = 39-28, 52-63 = 11-0): paisagem que não emenda a coluna 39 com a 0.
PlusW_FaixasEspelho:
	tst.w	(Plus_Margem).l
	beq.s	.ret
	movem.l	d0-d4/d7/a0-a1, -(sp)
	moveq	#1, d4
	bra.s	PlusW_FaixasComum
.ret:
	rts

PlusW_FaixasComum:
	move.w	a1, d0
	andi.w	#$7F, d0	; coluna do canto x 2
	suba.w	d0, a1		; começo da linha
	move.w	d2, d7
	subq.w	#1, d7
.linha:
	moveq	#23, d3
.col:
	moveq	#63, d2
	sub.w	d3, d2		; coluna de destino, 40-63
	move.w	d2, d1
	tst.w	d4
	bne.s	.virada
	subi.w	#40, d1		; 40-51 -> 0-11
	cmpi.w	#12, d1
	bcs.s	.copia
	addi.w	#16, d1		; 52-63 -> 28-39
	bra.s	.copia
.virada:
	neg.w	d1
	addi.w	#79, d1		; 40-51 -> 39-28
	cmpi.w	#28, d1
	bcc.s	.copia
	subi.w	#16, d1		; 52-63 -> 11-0
.copia:
	add.w	d1, d1
	add.w	d0, d1
	andi.w	#$7E, d1
	movea.w	(a1,d1.w), a0
	add.w	d2, d2
	add.w	d0, d2
	andi.w	#$7E, d2
	move.w	a0, d1
	tst.w	d4
	beq.s	.grava
	eori.w	#$800, d1
.grava:
	move.w	d1, (a1,d2.w)
	dbf	d3, .col
	lea	$80(a1), a1
	move.w	a1, d1
	andi.w	#$F80, d1
	bne.s	.proxima
	lea	-$1000(a1), a1
.proxima:
	dbf	d7, .linha
	movem.l	(sp)+, d0-d4/d7/a0-a1
	rts

; ------------------------------------------------------------------------------
; Espera da V-int dormindo. A V-int do jogo zera VInt_Flag ao fim do trabalho do quadro e estraga os registradores de
; quem espera (VInt_Prepare os guarda antes), por isso o SR vai para a pilha.
; ------------------------------------------------------------------------------
PlusW_EsperaVInt:
	jsr	(St_Monta).l
	jsr	(It_Quadro).l		; a mochila em pilhas
	move	sr, -(sp)
	st	(VInt_Flag).w
	move.w	(sp), d0
	andi.w	#$700, d0
	cmpi.w	#$300, d0
	bhi.s	.acordado	; máscara alta: espera como a base
.laco:
	move	#$2700, sr	; a V-int que chegar entre o teste e o STOP fica pendente e acorda na hora
	tst.b	(VInt_Flag).w
	beq.s	.fim
	stop	#$2100
	rept	16		; com overclock o núcleo ainda executa algumas instruções depois do STOP
	nop
	endm
	move	#$2100, sr
	bra.s	.laco
.acordado:
	tst.b	(VInt_Flag).w
	bne.s	.acordado
.fim:
	addq.w	#1, (PlusW_Voltas).l
	move	(sp)+, sr
	rts
