; Batalha de veículo: no lugar da janela verde do jogo, duas telas que saem do painel (v0.15). Arte: tools/plus_veiculo.py,
; uma moldura por veículo (Land Rover, Ice Digger, Hydrofoil), com as cores do painel de cada um.
; Esquerda: SP, o alvo, o que cada arma faz; na rodada, o dano de cada golpe; e a janela de mensagem do jogo (Vitória!, fuga,
; experiência), que sai do meio da cena e é desenhada ali dentro. Direita: um botão por ação, com os usos de cada arma.
; O jogo continua decidindo tudo (PB_*): a janela dele só não é escrita no plano A (PB_Janela, PB_Mapeia).
; Modo de 3 botões e testes sem cartas (Ct_Sem) ficam com a janela do jogo.

	include	"plus/steve/veiculo_end.asm"
Mv_RAM		= $8E2000
Mv_Sig		= Mv_RAM		; 16 bytes: o que as telas mostram
Mv_NovaSig	= Mv_RAM+$10
Mv_N		= Mv_RAM+$20		; word: comandos em Mv_Copia (0 = refazer)
Mv_XE		= Mv_RAM+$22		; word: x da tela da esquerda
Mv_XD		= Mv_RAM+$24		; word: e da direita
Mv_LogN		= Mv_RAM+$26		; byte: linhas no registro de dano (0-4)
Mv_Msg		= Mv_RAM+$27		; byte: 1 = a janela de mensagem do jogo está aberta
Mv_Serie	= Mv_RAM+$28		; word: muda a cada dano
Mv_Magic	= Mv_RAM+$2A		; word
Mv_MsgC		= Mv_RAM+$2C		; word: coluna, linha, largura, altura da janela de mensagem, em células
Mv_MsgL		= Mv_RAM+$2E
Mv_MsgW		= Mv_RAM+$30
Mv_MsgH		= Mv_RAM+$32
Mv_Log		= Mv_RAM+$40		; 4 x (nome.l, dano.w, cura.w)
Mv_Copia	= $8E3000		; as telas prontas
Mv_SY		= 124			; alto da imagem das telas; o vidro começa Mv_TOPO abaixo
Mv_TY		= Mv_SY+Mv_TOPO+7	; primeira linha de texto
Mv_MARG		= 9			; do canto da imagem ao começo do texto
Mv_FIM		= Mv_TW-9		; e ao fim
Mv_NLOG		= 4

; Z = 0 se as telas do painel estão no lugar da janela do jogo
Mv_Ativo:
	tst.b	(Ct_Sem).l
	bne.s	.nao
	tst.b	(PB_Modo).l
	bne.s	.nao
	tst.w	(Vehicle_Index).w
	beq.s	.nao
	move.w	d0, -(sp)
	moveq	#1, d0
	movem.w	(sp)+, d0
	rts
.nao:
	move.w	d0, -(sp)
	moveq	#0, d0
	movem.w	(sp)+, d0
	rts

; No lugar de "move.w (a0,d0.w), d1 / jsr loc_255C(pc)" de Fighter_TakeDamage (duas cópias), sem aumentar o código de lá
Mv_DanoJogo:
	move.w	(a0,d0.w), d1
	jsr	(Cx_NumNovo).l			; o nosso número (caixas.asm)
	bsr.s	Mv_Dano
	jmp	(loc_255C).l

; d6 = lutador (0-4 grupo, 5+ inimigos), d1 = dano que o jogo vai mostrar. Preserva tudo.
Mv_Dano:
	movem.l	d0-d2/a0-a2, -(sp)
	bsr.s	Mv_Ativo
	beq.s	.fim
	tst.w	d1
	ble.s	.fim
	; abre lugar: o mais velho sai
	lea	(Mv_Log).l, a1
	moveq	#0, d0
	move.b	(Mv_LogN).l, d0
	cmpi.w	#Mv_NLOG, d0
	bcs.s	.cabe
	moveq	#Mv_NLOG-2, d2
.sobe:
	move.l	8(a1), (a1)+
	move.l	8(a1), (a1)+
	dbf	d2, .sobe
	moveq	#Mv_NLOG-1, d0
.cabe:
	move.w	d0, d2
	lsl.w	#3, d2
	lea	(Mv_Log).l, a1
	adda.w	d2, a1
	addq.w	#1, d0
	move.b	d0, (Mv_LogN).l
	addq.w	#1, (Mv_Serie).l
	move.w	d6, d0
	jsr	(PB_Lutador).l
	movea.l	4(a0), a2			; atributos: os do grupo começam pelo nome
	cmpi.w	#5, d6
	bcs.s	.nome
	move.w	$68(a2), d0
	lea	(EnemyNames).l, a0
	jsr	(Battle_GetOffsetByID_FE_Delim).l
	jsr	(Plus_TextoA0).l
	movea.l	a0, a2
.nome:
	move.l	a2, (a1)+
	move.w	d1, (a1)+
	moveq	#0, d0
	move.b	($FFFF4183).l, d0		; o jogo mostra como cura
	move.w	d0, (a1)
.fim:
	movem.l	(sp)+, d0-d2/a0-a2
	rts

; Janelas do jogo na batalha. No veículo a moldura é de outros tiles ($198 canto, $199 beirada, $19A lado), que o comando comum
; não conhece: a moldura ia com a câmera da cena e o miolo ficava parado (a faixa vazada em cima da caixa "Vitória!", até a v0.14.1).
; d0 = 1: só marca, para a cena se mexer sem elas
Mv_Janelas:
	StCmd	StC_Janelas
	move.b	d0, -32+1(a3)
	tst.w	(Vehicle_Index).w
	beq.s	.fim
	StCmd	StC_JanVeic
	move.b	d0, -32+1(a3)
.fim:
	rts
StC_JanVeic:	St_C $17,0,0,255
	dc.w	$19A, $198, $199, $680, $7FF
	dc.w	0, 0, 0, 0, 0, 0, 0, 0, 0

; a3 = fim da lista. No lugar das janelas do jogo (St_Batalha, .janelas)
St_Veiculo:
	cmpi.w	#'Mv', (Mv_Magic).l
	beq.s	.temram
	lea	(Mv_RAM).l, a0
	moveq	#$60/4-1, d0
.zera:
	clr.l	(a0)+
	dbf	d0, .zera
	move.w	#'Mv', (Mv_Magic).l
.temram:
	cmpi.b	#EST_ABRE, (PB_Est).l		; rodada nova: o registro de dano esvazia
	bne.s	.semabre
	clr.b	(Mv_LogN).l
.semabre:
	bsr.w	Mv_AchaMsg
	tst.b	(Mv_Msg).l
	beq.s	.todas
	; as janelas do jogo, menos a de mensagem (o miolo achado e a moldura em volta): acima e abaixo dela
	StCmd	StC_Recorte
	move.w	#-160, -32+4(a3)
	move.w	#640, -32+8(a3)
	move.w	(Mv_MsgL).l, d0
	subq.w	#1, d0
	lsl.w	#3, d0
	move.w	d0, -32+10(a3)
	moveq	#0, d0
	bsr.w	Mv_Janelas
	StCmd	StC_Recorte
	move.w	#-160, -32+4(a3)
	move.w	(Mv_MsgL).l, d0
	add.w	(Mv_MsgH).l, d0
	addq.w	#1, d0
	lsl.w	#3, d0
	move.w	d0, -32+6(a3)
	move.w	#640, -32+8(a3)
	move.w	#224, -32+10(a3)
	moveq	#0, d0
	bsr.w	Mv_Janelas
	StCmd	StC_Recorte
	bra.s	.telas
.todas:
	moveq	#0, d0
	bsr.w	Mv_Janelas
.telas:
	StCmd	StC_Viva			; as telas e o texto do jogo dentro delas ficam na cor que têm
	bsr.w	Mv_Assina
	tst.w	d2
	bne.s	.refaz
	tst.w	(Mv_N).l
	bne.s	.guardado
.refaz:
	move.l	a3, -(sp)
	lea	(Mv_Copia).l, a3
	bsr.w	Mv_Monta
	move.l	a3, d0
	movea.l	(sp)+, a3
	subi.l	#Mv_Copia, d0
	lsr.l	#5, d0
	move.w	d0, (Mv_N).l
.guardado:
	moveq	#0, d0
	move.w	(Mv_N).l, d0
	beq.w	.semcopia
	lsl.l	#5, d0
	lea	(STEVE+$40).l, a0
	move.l	#Mv_Copia, (a0)
	move.l	a3, 4(a0)
	move.l	d0, 8(a0)
	move.w	#10, $24(a0)			; o motor copia
	; as telas acompanham o painel (v0.16): o painel é do plano A e anda com a câmera dos inimigos (zoom de quem age, tranco, tremor).
	; Cada peça copiada (todas SPRITE) passa pela mesma conta da CAMADA: posição pela câmera e escala multiplicada.
	movea.l	a3, a0
	adda.l	d0, a3
	lea	(St_CamE).l, a1
	cmpi.w	#256, 4(a1)
	bne.s	.anda
	tst.l	(a1)
	beq.s	.semcopia
.anda:
	move.w	(Mv_N).l, d4
	subq.w	#1, d4
.peca:
	cmpi.b	#3, (a0)
	bne.s	.outra
	move.w	8(a0), d1
	subi.w	#160*16, d1
	muls.w	4(a1), d1
	asr.l	#8, d1
	addi.w	#160*16, d1
	add.w	(a1), d1
	move.w	d1, 8(a0)
	move.w	10(a0), d1
	subi.w	#104*16, d1
	muls.w	4(a1), d1
	asr.l	#8, d1
	addi.w	#104*16, d1
	add.w	2(a1), d1
	move.w	d1, 10(a0)
	moveq	#12, d3
.esc:
	move.w	(a0,d3.w), d1
	bne.s	.tem
	move.w	#256, d1
.tem:
	mulu.w	4(a1), d1
	lsr.l	#8, d1
	move.w	d1, (a0,d3.w)
	addq.w	#2, d3
	cmpi.w	#16, d3
	bne.s	.esc
.outra:
	lea	32(a0), a0
	dbf	d4, .peca
.semcopia:
	tst.b	(Mv_Msg).l
	beq.w	.fim
	tst.w	(Mv_MsgW).l
	beq.w	.fim
	tst.w	(Mv_MsgH).l
	beq.w	.fim
	; o miolo da janela de mensagem, na tela da esquerda, abaixo do SP. Pela câmera do painel, como as telas:
	; recorte nos pontos levados pela câmera; CAMADA com pivô = (160,104) - delta, deslocamento = delta + câmera, escala da câmera
	; (delta = destino - origem sem câmera), que dá destino = câmera(origem + delta).
	lea	(St_CamE).l, a1
	move.w	(Mv_XE).l, d1
	addi.w	#Mv_MARG-1, d1			; x de destino
	move.w	#Mv_TY+13, d2			; y de destino
	movem.w	d1-d2, -(sp)
	jsr	(St_NaCamera).l
	asr.w	#4, d1
	asr.w	#4, d2
	StCmd	StC_Recorte
	move.w	d1, -32+4(a3)
	move.w	d2, -32+6(a3)
	move.w	(Mv_MsgW).l, d0
	lsl.w	#3, d0
	mulu.w	4(a1), d0
	lsr.l	#8, d0
	move.w	d0, -32+8(a3)
	move.w	(Mv_MsgH).l, d0
	lsl.w	#3, d0
	mulu.w	4(a1), d0
	lsr.l	#8, d0
	move.w	d0, -32+10(a3)
	movem.w	(sp)+, d1-d2
	StCmd	StC_Camada
	move.w	#$12, -32+4(a3)
	move.w	4(a1), -32+14(a3)
	move.w	4(a1), -32+16(a3)
	move.w	(Mv_MsgC).l, d0
	lsl.w	#3, d0
	sub.w	d0, d1
	lsl.w	#4, d1				; delta x, 1/16
	move.w	#160*16, d0
	sub.w	d1, d0
	move.w	d0, -32+10(a3)
	add.w	(a1), d1
	move.w	d1, -32+20(a3)
	move.w	(Mv_MsgL).l, d0
	lsl.w	#3, d0
	move.b	d0, -32+28(a3)			; só as linhas do miolo
	sub.w	d0, d2
	lsl.w	#4, d2				; delta y
	move.w	#104*16, d3
	sub.w	d2, d3
	move.w	d3, -32+12(a3)
	add.w	2(a1), d2
	move.w	d2, -32+22(a3)
	move.w	(Mv_MsgH).l, d1
	lsl.w	#3, d1
	add.w	d1, d0
	subq.w	#1, d0
	move.b	d0, -32+29(a3)
	StCmd	StC_Recorte
.fim:
	rts

; A janela de mensagem do jogo no meio da cena (colunas 10-29, linhas 10-14 do plano A): canto, largura e altura do MIOLO.
; Moldura do veículo = tiles $198-$19A; texto de janela = $680 para cima; inimigo e caixa de dano ficam entre uma coisa e outra.
Mv_AchaMsg:
	clr.b	(Mv_Msg).l
	lea	($FFFF8514).w, a0
	moveq	#10, d2				; linha
.linha:
	moveq	#10, d1				; coluna
	movea.l	a0, a1
.col:
	move.w	(a1)+, d0
	bsr.s	.janela
	bcs.s	.achou
	addq.w	#1, d1
	cmpi.w	#30, d1
	bne.s	.col
	lea	$80(a0), a0
	addq.w	#1, d2
	cmpi.w	#15, d2
	bne.s	.linha
	rts
.achou:
	subq.l	#2, a1
	movea.l	a1, a0
	moveq	#0, d3
.larg:
	move.w	(a0)+, d0
	bsr.s	.janela
	bcc.s	.temlarg
	addq.w	#1, d3
	cmpi.w	#24, d3
	bne.s	.larg
.temlarg:
	moveq	#0, d4
.alt:
	move.w	(a1), d0
	bsr.s	.janela
	bcc.s	.temalt
	lea	$80(a1), a1
	addq.w	#1, d4
	cmpi.w	#8, d4
	bne.s	.alt
.temalt:
	; da moldura ao miolo; abrindo (estreita demais) o miolo fica vazio e só a faixa dela some da cena
	addq.w	#1, d1
	addq.w	#1, d2
	subq.w	#2, d3
	bpl.s	.w
	moveq	#0, d3
.w:
	subq.w	#2, d4
	bpl.s	.h
	moveq	#0, d4
.h:
	move.w	d1, (Mv_MsgC).l
	move.w	d2, (Mv_MsgL).l
	move.w	d3, (Mv_MsgW).l
	move.w	d4, (Mv_MsgH).l
	move.b	#1, (Mv_Msg).l
	rts
; C = 1 se a célula d0 é de janela: moldura do veículo ou texto
.janela:
	andi.w	#$7FF, d0
	cmpi.w	#$680, d0
	bcc.s	.sim
	subi.w	#$198, d0
	cmpi.w	#3, d0
	rts
.sim:
	ori.b	#1, ccr
	rts

; -> d2 = 1 se o que as telas mostram mudou
Mv_Assina:
	jsr	(PB_AtribCur).l			; a2
	lea	(Mv_NovaSig).l, a0
	move.b	(PB_Est).l, (a0)+
	move.b	(PB_Sel).l, (a0)+
	move.b	(PB_Topo).l, (a0)+
	move.b	(PB_N).l, (a0)+
	move.b	(PB_Alvo).l, (a0)+
	move.b	(Opc_Idioma).l, (a0)+
	move.b	(Opc_Controle).l, (a0)+
	move.b	(Button_Mappings_Index+1).w, (a0)+
	move.w	curr_hp(a2), (a0)+
	move.w	(Mv_Serie).l, (a0)+
	move.b	curr_skill_uses(a2), (a0)+
	move.b	curr_skill_uses+2(a2), (a0)+
	move.b	(Vehicle_Index+1).w, d0
	lsl.b	#4, d0
	or.b	(Mv_Msg).l, d0
	add.b	(Mv_LogN).l, d0
	add.b	(Mv_LogN).l, d0
	move.b	d0, (a0)+
	move.b	(Plus_Margem+1).l, d0
	or.b	(PB_UltTem).l, d0
	move.b	d0, (a0)
	lea	(Mv_NovaSig).l, a0
	lea	(Mv_Sig).l, a1
	moveq	#3, d0
	moveq	#0, d2
.compara:
	move.l	(a0)+, d1
	cmp.l	(a1), d1
	beq.s	.igual
	moveq	#1, d2
	move.l	d1, (a1)
.igual:
	addq.l	#4, a1
	dbf	d0, .compara
	rts

; ---------------------------------------------------------------- texto, na letra do jogo
; d0 = texto PB_T_*, d1 = x, d2 = y a contar de Mv_TY, d5 = paleta -> d1 = fim
Mv_TxtN:
	move.w	d2, -(sp)
	move.w	d0, d2
	jsr	(PB_TextoPtr).l
	move.w	(sp)+, d2
	movea.l	a0, a2
; a2 = texto
Mv_Txt:
	move.w	d1, d4
	move.w	#1000, d6
	bra.w	Mn_Corrido
; número d0
Mv_Num:
	lea	(Mn_Num+15).l, a2
	st	(a2)
	bsr.w	St_PoeNum
	bra.s	Mv_Txt
; largura do texto a2 -> d0. Estraga a0
Mv_Mede:
	movem.l	d1/a2, -(sp)
	moveq	#0, d1
	lea	(Ct_LargLetra).l, a0
.l:
	moveq	#0, d0
	move.b	(a2)+, d0
	bmi.s	.fim
	cmpi.b	#$7F, d0
	bne.s	.soma
	addq.l	#1, a2
	bra.s	.l
.soma:
	move.b	(a0,d0.w), d0
	add.w	d0, d1
	bra.s	.l
.fim:
	move.w	d1, d0
	movem.l	(sp)+, d1/a2
	rts
; texto a2 terminando em x = d1
Mv_TxtDir:
	bsr.s	Mv_Mede
	sub.w	d0, d1
	bra.s	Mv_Txt
; idem, texto PB_T_* d0
Mv_TxtDirN:
	move.w	d2, -(sp)
	move.w	d0, d2
	jsr	(PB_TextoPtr).l
	move.w	(sp)+, d2
	movea.l	a0, a2
	bra.s	Mv_TxtDir

; nome do alvo -> a2
Mv_NomeAlvo:
	moveq	#0, d0
	move.b	(PB_Alvo).l, d0
	addq.w	#5, d0
	jsr	(PB_Lutador).l
	movea.l	4(a0), a0
	move.w	$68(a0), d0
	lea	(EnemyNames).l, a0
	jsr	(Battle_GetOffsetByID_FE_Delim).l
	jsr	(Plus_TextoA0).l
	movea.l	a0, a2
	rts

; d7 = qual das armas (0, 1) -> d3 = 7, d4 = id dela; Z = 1 se o veículo não tem
Mv_Arma:
	movem.l	d0-d1/d5/a2, -(sp)
	jsr	(PB_AtribCur).l
	move.b	skills(a2), d5
	moveq	#7, d3
	moveq	#0, d4
	move.w	d7, d1
	moveq	#7, d0
.bit:
	addq.b	#1, d4
	lsr.b	#1, d5
	bcc.s	.prox
	subq.w	#1, d1
	bmi.s	.tem
.prox:
	dbf	d0, .bit
	moveq	#0, d0
	bra.s	.fim
.tem:
	moveq	#1, d0
.fim:
	movem.l	(sp)+, d0-d1/d5/a2
	rts

; Controle no painel (de PB_EstPainel: d5 = apertados agora, d6 = X Y Z MODE): um botão por ação
Mv_Entrada:
	btst	#ButtonCamp, d5
	bne.s	.ataca
	btst	#ButtonStart, d5
	bne.s	.grupo
	moveq	#0, d7
	btst	#PB_BtX, d6
	bne.s	.arma
	moveq	#1, d7
	btst	#ButtonCancel, d5
	bne.s	.arma
	rts
.ataca:
	jmp	(PB_Ataca).l
.grupo:
	jmp	(PB_AbreGrupo).l
.arma:
	bsr.w	Mv_Arma
	beq.s	.nada
	jsr	(PB_AtribCur).l
	jsr	(PB_Pode).l
	beq.s	.nada
	jmp	(PB_ConfAcao).l
.nada:
	rts

; ---------------------------------------------------------------- o que pôr
Mv_Monta:
	moveq	#1, d0
	move.w	#161, d1
	tst.w	(Plus_Margem).l
	beq.s	.estreita
	moveq	#-39, d0
	move.w	#201, d1
.estreita:
	move.w	d0, (Mv_XE).l
	move.w	d1, (Mv_XD).l
	move.w	(Vehicle_Index).w, d3
	subq.w	#1, d3
	cmpi.w	#2, d3
	bls.s	.qual
	moveq	#0, d3
.qual:
	add.w	d3, d3
	move.w	d3, -(sp)
	move.l	#Mv_Tela, d0
	move.w	(Mv_XE).l, d1
	moveq	#Mv_SY, d2
	bsr.w	Mn_Imagem
	move.w	(sp)+, d3
	addq.w	#1, d3
	move.l	#Mv_Tela, d0
	move.w	(Mv_XD).l, d1
	moveq	#Mv_SY, d2
	bsr.w	Mn_Imagem
	move.w	#Mv_TY, d2
	bsr.w	Mn_Ancora
	; SP
	jsr	(PB_AtribCur).l
	movea.l	a2, a4
	move.w	(Mv_XE).l, d1
	addi.w	#Mv_MARG, d1
	moveq	#0, d2
	move.l	#Ct_PalOuro, d5
	moveq	#PB_T_SP, d0
	bsr.w	Mv_TxtN
	addq.w	#4, d1
	move.w	curr_hp(a4), d0
	bpl.s	.sp
	moveq	#0, d0
.sp:
	move.l	#Ct_PalBranco, d5
	bsr.w	Mv_Num
	move.b	(PB_Est).l, d0
	cmpi.b	#EST_PAINEL, d0
	beq.w	Mv_Painel
	cmpi.b	#EST_MAGIA, d0
	bcs.w	Mv_Rodada
	cmpi.b	#EST_DERROTA, d0
	bhi.w	Mv_Rodada
	bra.w	Mv_Lista

; Escolhendo: o alvo ao lado do SP, as armas e o que fazem; à direita, um botão por ação
Mv_Painel:
	bsr.w	Mv_NomeAlvo
	move.w	(Mv_XE).l, d1
	addi.w	#Mv_FIM, d1
	moveq	#0, d2
	move.l	#Ct_PalAzul, d5
	bsr.w	Mv_TxtDir
	moveq	#0, d7
.arma:
	bsr.w	Mv_Arma
	beq.s	.semarma
	jsr	(PB_NomeAcao).l
	movea.l	a0, a2
	move.w	(Mv_XE).l, d1
	addi.w	#Mv_MARG, d1
	move.w	d7, d2
	mulu.w	#20, d2
	addi.w	#13, d2
	move.l	#Ct_PalOuro, d5
	movem.w	d2/d4, -(sp)
	bsr.w	Mv_Txt
	movem.w	(sp)+, d2/d4
	addi.w	#9, d2
	move.w	(Mv_XE).l, d1
	addi.w	#Mv_MARG, d1
	bsr.w	Mv_Desc
.semarma:
	addq.w	#1, d7
	cmpi.w	#2, d7
	bne.s	.arma
	; direita: atacar, as duas armas, grupo
	jsr	(PB_AtribCur).l
	movea.l	a2, a4
	moveq	#3, d7
.linha:
	move.w	d7, d2
	mulu.w	#13, d2
	addq.w	#1, d2				; y do texto
	move.w	d2, -(sp)
	; botão
	moveq	#0, d3
	lea	.botao(pc), a0
	move.b	(a0,d7.w), d3
	cmpi.w	#3, d3
	bcc.s	.fixo
	bsr.w	Mn_QualBotao
.fixo:
	move.w	(Mv_XD).l, d1
	addi.w	#Mv_FIM-12, d1
	addi.w	#Mv_TY+5, d2
	bsr.w	Mn_PoeBotao
	move.w	(sp)+, d2
	; texto, terminando antes do botão
	move.l	#Ct_PalBranco, d5
	move.w	(Mv_XD).l, d1
	addi.w	#Mv_FIM-29, d1
	tst.w	d7
	beq.s	.atacar
	cmpi.w	#3, d7
	beq.s	.grupo
	move.w	d7, -(sp)
	subq.w	#1, d7
	bsr.w	Mv_Arma
	movem.w	(sp)+, d7
	beq.s	.prox
	jsr	(PB_NomeAcao).l
	move.l	a0, -(sp)			; nome
	movea.l	a4, a2
	jsr	(PB_Usos).l			; d0 = usos que restam; estraga d1
	andi.w	#$FF, d0
	movea.l	(sp)+, a2
	move.l	#Ct_PalBranco, d5
	tst.w	d0
	bne.s	.temuso
	move.l	#Mv_PalApagado, d5
.temuso:
	move.w	(Mv_XD).l, d1
	addi.w	#Mv_FIM-29, d1
	move.w	d0, -(sp)			; usos
	bsr.w	Mv_Mede
	sub.w	d0, d1
	move.w	d1, -(sp)			; começo do nome
	bsr.w	Mv_Txt
	move.w	(sp)+, d1
	subq.w	#5, d1
	move.w	(sp)+, d0
	move.l	#Ct_PalAzul, d5
	tst.w	d0
	bne.s	.usos
	move.l	#Mv_PalApagado, d5
.usos:
	lea	(Mn_Num+15).l, a2
	st	(a2)
	bsr.w	St_PoeNum
	bsr.w	Mv_TxtDir
	bra.s	.prox
.atacar:
	moveq	#PB_T_Atacar, d0
	bsr.w	Mv_TxtDirN
	bra.s	.prox
.grupo:
	moveq	#PB_T_Grupo, d0
	bsr.w	Mv_TxtDirN
.prox:
	dbf	d7, .linha
	rts
; função (abaixo de 3: ação, voltar) ou botão fixo (3 = X, 6 = START) de cada linha
.botao:	dc.b	0, 3, 1, 6

; O que a arma d3, d4 faz, a partir de (d1, d2): em quem e com que força
Mv_Desc:
	jsr	(PB_Dados).l
	beq.s	.fim
	movea.l	a0, a1
	moveq	#$F, d0
	and.b	2(a1), d0
	cmpi.b	#9, d0
	bhi.s	.poder
	addi.w	#PB_T_Alvo0, d0
	move.l	#Ct_PalBranco, d5
	bsr.w	Mv_TxtN
	addq.w	#6, d1
.poder:
	tst.b	3(a1)
	beq.s	.fim
	moveq	#PB_T_Poder, d0
	move.l	#Ct_PalAzul, d5
	bsr.w	Mv_TxtN
	addq.w	#4, d1
	moveq	#0, d0
	move.b	3(a1), d0
	move.l	#Ct_PalBranco, d5
	bsr.w	Mv_Num
.fim:
	rts

; Grupo e derrota: a lista à direita, a descrição do escolhido à esquerda
Mv_Lista:
	moveq	#0, d7
.item:
	cmp.b	(PB_N).l, d7
	bcc.w	.voltar
	cmpi.w	#4, d7
	bcc.w	.voltar
	move.w	d7, d2
	mulu.w	#11, d2
	move.l	#Ct_PalBranco, d5
	cmp.b	(PB_Sel).l, d7
	bne.s	.cor
	move.l	#Ct_PalOuro, d5
.cor:
	moveq	#PB_T_DeNovo, d0
	cmpi.b	#EST_DERROTA, (PB_Est).l
	beq.s	.texto
	move.b	d7, d4
	jsr	(PB_GrupoPode).l
	bne.s	.pode
	move.l	#Mv_PalApagado, d5
.pode:
	moveq	#PB_T_Repetir, d0
	tst.w	d7
	bne.s	.texto
	moveq	#PB_T_RepRodada, d0
	bra.s	.t0
.texto:
	add.w	d7, d0
.t0:
	move.w	(Mv_XD).l, d1
	addi.w	#Mv_FIM-29, d1
	move.w	d2, -(sp)
	bsr.w	Mv_TxtDirN
	move.w	(sp)+, d2
	cmp.b	(PB_Sel).l, d7
	bne.s	.prox
	; botão de confirmar na linha escolhida
	move.w	(Mv_XD).l, d1
	addi.w	#Mv_FIM-12, d1
	addi.w	#Mv_TY+4, d2
	moveq	#2, d3
	bsr.w	Mn_QualBotao
	bsr.w	Mn_PoeBotao
	; a descrição, na tela da esquerda
	moveq	#PB_T_DescDeNovo, d2
	cmpi.b	#EST_DERROTA, (PB_Est).l
	beq.s	.desc
	moveq	#PB_T_DescRepetir, d2
.desc:
	add.w	d7, d2
	jsr	(PB_TextoPtr).l
	movea.l	a0, a2
	move.w	(Mv_XE).l, d1
	addi.w	#Mv_MARG, d1
	move.w	d1, d4
	move.w	(Mv_XE).l, d6
	addi.w	#Mv_FIM, d6
	moveq	#13, d2
	move.l	#Ct_PalBranco, d5
	bsr.w	Mn_Corrido
.prox:
	addq.w	#1, d7
	bra.w	.item
.voltar:
	cmpi.b	#EST_DERROTA, (PB_Est).l
	beq.s	.fim
	move.w	(Mv_XD).l, d1
	addi.w	#Mv_FIM-12, d1
	move.w	#Mv_TY+4+44, d2
	moveq	#1, d3
	bsr.w	Mn_QualBotao
	bsr.w	Mn_PoeBotao
	move.w	(Mv_XD).l, d1
	addi.w	#Mv_FIM-29, d1
	moveq	#44, d2
	move.l	#Mv_PalApagado, d5
	moveq	#PB_T_Voltar, d0
	bsr.w	Mv_TxtDirN
.fim:
	rts

; Na rodada: o dano de cada golpe à esquerda (se o jogo não abriu mensagem); à direita os botões, apagados
Mv_Rodada:
	tst.b	(Mv_Msg).l
	bne.w	.direita
	moveq	#0, d7
	lea	(Mv_Log).l, a4
.log:
	cmp.b	(Mv_LogN).l, d7
	bcc.w	.direita
	move.w	d7, d2
	mulu.w	#10, d2
	addi.w	#13, d2
	movea.l	(a4), a2
	move.w	(Mv_XE).l, d1
	addi.w	#Mv_MARG, d1
	move.l	#Ct_PalAzul, d5
	move.w	d2, -(sp)
	bsr.w	Mv_Txt
	; "96 de dano", terminando na borda
	moveq	#PB_T_DeDano, d2
	jsr	(PB_TextoPtr).l
	movea.l	a0, a2
	bsr.w	Mv_Mede
	move.w	(Mv_XE).l, d1
	addi.w	#Mv_FIM, d1
	sub.w	d0, d1
	move.w	(sp), d2
	move.l	#Ct_PalBranco, d5
	tst.w	6(a4)
	beq.s	.dano
	move.l	#Ct_PalOuro, d5			; cura
.dano:
	move.w	d1, -(sp)
	bsr.w	Mv_Txt
	move.w	(sp)+, d1
	; o número antes
	lea	(Mn_Num+15).l, a2
	st	(a2)
	move.w	4(a4), d0
	bsr.w	St_PoeNum
	bsr.w	Mv_Mede
	sub.w	d0, d1
	subq.w	#4, d1
	move.w	(sp)+, d2
	bsr.w	Mv_Txt
	addq.l	#8, a4
	addq.w	#1, d7
	bra.w	.log
.direita:
	moveq	#3, d7
.linha:
	move.w	d7, d2
	mulu.w	#13, d2
	addq.w	#1, d2
	move.l	#Mv_PalApagado, d5
	move.w	(Mv_XD).l, d1
	addi.w	#Mv_FIM-29, d1
	tst.w	d7
	beq.s	.atacar
	cmpi.w	#3, d7
	beq.s	.grupo
	move.w	d7, -(sp)
	subq.w	#1, d7
	bsr.w	Mv_Arma
	movem.w	(sp)+, d7
	beq.s	.prox
	jsr	(PB_NomeAcao).l
	movea.l	a0, a2
	bsr.w	Mv_TxtDir
	bra.s	.prox
.atacar:
	moveq	#PB_T_Atacar, d0
	bsr.w	Mv_TxtDirN
	bra.s	.prox
.grupo:
	moveq	#PB_T_Grupo, d0
	bsr.w	Mv_TxtDirN
.prox:
	dbf	d7, .linha
	rts

Mv_PalApagado:	dc.l	0, $FF50C890, $FF0A1238
	even
