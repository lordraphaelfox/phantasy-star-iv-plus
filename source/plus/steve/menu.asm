; Menus da batalha por cima da janela do jogo, que continua lá embaixo e é quem decide tudo: aqui só se lê PB_*.
; Quem escolhe fica grande no meio, com os botões dos dois lados e o texto por fora: ombros e gatilhos à esquerda, A B X Y à direita.
; Técnicas, itens, combos e grupo: a lista à direita, com o custo no losango, e a descrição do escolhido no cartão à esquerda. Arte: tools/plus_menu.py. Veículo e modo de 3 botões ficam com as janelas do jogo.

	include	"plus/steve/menu_end.asm"
Mn_Y0		= St_RAM+$1C2		; word: linha de onde o texto conta, 1/16 px
Mn_N		= St_RAM+$1C6		; word: comandos em Mn_Copia (0 = refazer)
Mn_Sig		= St_RAM+$1C8		; 16 bytes: o que o menu mostra
Mn_T		= St_RAM+$1D8		; byte: quadros desde que esta tela abriu
Mn_TH		= St_RAM+$1D9		; byte: quadros desde que este herói entrou
Mn_EstAnt	= St_RAM+$1DA		; byte
Mn_CurAnt	= St_RAM+$1DB		; byte: casa + 1
Mn_Alto		= St_RAM+$1DC		; word: quanto a cena subiu para dar lugar ao menu, px
Mn_Desl		= St_RAM+$1DE		; word: a lista, para a esquerda
Mn_Num		= St_RAM+$1E0		; 16 bytes: número por extenso
Mn_Linha	= St_RAM+$1F0		; word: y da próxima linha da lista
Mn_NovaSig	= St_RAM+$1F4		; 16 bytes
Mn_TX		= St_RAM+$204		; word: começo do texto do cartão
Mn_DeslE	= St_RAM+$206		; word: o cartão, para a direita
Mn_Copia	= $81C000		; o menu pronto, sem a entrada
; x na conta do jogo: 0 é a borda da tela de 320; no Wide a tela vai de -40 a 360
Mn_BE		= 110			; centro da coluna de botões da esquerda, px
Mn_BD		= 224			; e da direita
Mn_XE		= 99			; borda das placas da esquerda, que crescem para fora
Mn_XD		= 233			; e das da direita
Mn_MEIO		= 167
Mn_XC		= -34			; cartão
Mn_CX1		= 111			; fim do texto dele
Mn_VOLTAR	= 158			; linha de baixo: centro, px
Mn_ULTIMA	= 141			; última linha da lista
Mn_SUBIDA	= 14
Mn_ENTRA	= 8			; quadros da entrada

; Z = 0 se o menu novo está na tela
Mn_Ativo:
	tst.b	(Ct_Sem).l
	bne.s	.nao
	tst.b	(PB_Modo).l
	bne.s	.nao
	tst.w	(Vehicle_Index).w
	bne.s	.nao
	cmpi.b	#EST_PAINEL, (PB_Est).l
	bcs.s	.nao
	cmpi.b	#EST_DERROTA, (PB_Est).l
	bhi.s	.nao
	move.w	d0, -(sp)
	moveq	#1, d0
	movem.w	(sp)+, d0
	rts
.nao:
	move.w	d0, -(sp)
	moveq	#0, d0
	movem.w	(sp)+, d0
	rts

; Fundo e inimigos sobem enquanto o menu está aberto (o cursor e as etiquetas ficam). Depois de St_CamS pronta.
Mn_Cena:
	moveq	#0, d1
	bsr.s	Mn_Ativo
	beq.s	.alvo
	moveq	#Mn_SUBIDA, d1
.alvo:
	move.w	(Mn_Alto).l, d0
	cmp.w	d1, d0
	beq.s	.poe
	bcs.s	.sobe
	subq.w	#2, d0
	bpl.s	.poe
	moveq	#0, d0
	bra.s	.poe
.sobe:
	addq.w	#1, d0
.poe:
	move.w	d0, (Mn_Alto).l
	lsl.w	#4, d0
	sub.w	d0, (St_CamE+2).l
	sub.w	d0, (St_CamB+2).l
	rts

; A câmera do grupo com alguém escolhendo: o dobro do tamanho, no meio, com os pés nas cartas. O desenho das costas está em (40, 144).
Mn_Heroi:
	bsr.s	Mn_Ativo
	beq.s	.nada
	cmpi.b	#EST_DERROTA, (PB_Est).l
	beq.s	.nada
	moveq	#1, d0
	add.b	(PB_Cur).l, d0
	cmp.b	(Mn_CurAnt).l, d0
	beq.s	.mesmo
	move.b	d0, (Mn_CurAnt).l
	clr.b	(Mn_TH).l
.mesmo:
	moveq	#0, d0
	move.b	(Mn_TH).l, d0
	cmpi.b	#10, d0
	bcc.s	.parado
	addq.b	#1, (Mn_TH).l
.parado:
	subi.w	#10, d0
	muls.w	d0, d0
	lsl.w	#3, d0				; entra pela esquerda, freando
	neg.w	d0
	addi.w	#248*16, d0
	lea	(St_CamP).l, a1
	move.w	d0, (a1)+
	move.w	#-64*16, (a1)+
	move.w	#512, (a1)
	rts
.nada:
	clr.b	(Mn_CurAnt).l
	rts

; a3 = fim da lista
St_Menu:
	bsr.w	Mn_Ativo
	bne.s	.sim
	clr.w	(Mn_N).l
	clr.b	(Mn_EstAnt).l
	rts
.sim:
	move.b	(PB_Sujas).l, d0
	or.b	(PB_Mapear).l, d0
	cmpi.b	#EST_DERROTA, (PB_Est).l	; ali PB_Muda não volta a zero
	beq.s	.semmuda
	or.b	(PB_Muda).l, d0
.semmuda:
	tst.b	d0
	beq.s	.livre
	tst.w	(Mn_N).l			; o jogo ainda refaz a janela dele, que é pesado: até lá fica o menu de antes
	bne.w	Mn_Guardado
	rts
.livre:
	; o que ele mostra
	lea	(Mn_NovaSig).l, a0
	move.b	(PB_Est).l, (a0)+
	move.b	(PB_Cur).l, (a0)+
	move.b	(PB_Sel).l, (a0)+
	move.b	(PB_Topo).l, (a0)+
	move.b	(PB_N).l, (a0)+
	move.b	(PB_Alvo).l, (a0)+
	move.b	(PB_Aliado).l, (a0)+
	move.b	(PB_Combo).l, (a0)+
	move.w	(PB_AcCmd).l, (a0)+
	move.b	(Opc_Idioma).l, (a0)+
	move.b	(Opc_Controle).l, (a0)+
	move.b	(Button_Mappings_Index+1).w, (a0)+
	move.b	(Opc_Eficacia).l, (a0)+
	clr.w	(a0)
	lea	(Mn_NovaSig).l, a0
	lea	(Mn_Sig).l, a1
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
	; tela nova: entra deslizando
	move.b	(PB_Est).l, d0
	cmp.b	(Mn_EstAnt).l, d0
	beq.s	.mesma
	move.b	d0, (Mn_EstAnt).l
	clr.b	(Mn_T).l
.mesma:
	cmpi.b	#1, (Mn_TH).l			; outro herói
	bne.s	.mesmoheroi
	clr.b	(Mn_T).l
.mesmoheroi:
	tst.w	d2
	bne.s	.refaz
	tst.w	(Mn_N).l
	bne.s	Mn_Guardado
.refaz:
	move.l	a3, -(sp)
	lea	(Mn_Copia).l, a3
	bsr.w	Mn_Monta
	move.l	a3, d0
	movea.l	(sp)+, a3
	subi.l	#Mn_Copia, d0
	lsr.l	#5, d0
	move.w	d0, (Mn_N).l
; o menu como ficou da última vez
Mn_Guardado:
	moveq	#0, d0
	move.w	(Mn_N).l, d0
	beq.s	.fim
	move.l	a3, d2
	move.w	d0, d3
	lsl.l	#5, d0
	lea	(STEVE+$40).l, a0
	move.l	#Mn_Copia, (a0)
	move.l	a3, 4(a0)
	move.l	d0, 8(a0)
	move.w	#10, $24(a0)			; o motor copia
	adda.l	d0, a3
	cmpi.b	#Mn_ENTRA, (Mn_T).l
	bcc.s	.fim
	; entrando: desloca e clareia
	moveq	#0, d0
	move.b	(Mn_T).l, d0
	addq.b	#1, (Mn_T).l
	move.w	d0, d1
	addq.w	#1, d1
	mulu.w	#255/(Mn_ENTRA+1), d1
	subi.w	#Mn_ENTRA, d0
	muls.w	d0, d0
	lsl.w	#4, d0
	neg.w	d0
	movea.l	d2, a0
	subq.w	#1, d3
.entra:
	move.b	d1, 3(a0)
	cmpi.w	#Mn_MEIO*16, 8(a0)		; cada lado vem de fora
	blt.s	.esq
	sub.w	d0, 8(a0)
	bra.s	.foi
.esq:
	add.w	d0, 8(a0)
.foi:
	lea	32(a0), a0
	dbf	d3, .entra
.fim:
	rts

; ---------------------------------------------------------------- peças
; d0.l = imagem, d1 = x, d2 = y do canto (px), d3 = quadro
Mn_Imagem:
	StCmd	StC_Letra
	clr.l	-32+24(a3)
	move.l	d0, -32+4(a3)
	move.w	d3, -32+18(a3)
	move.w	d1, d0
	lsl.w	#4, d0
	move.w	d0, -32+8(a3)
	move.w	d2, d0
	lsl.w	#4, d0
	move.w	d0, -32+10(a3)
	rts

; O texto passa a contar da linha d2 (px). Estraga d0
Mn_Ancora:
	move.w	d2, d0
	lsl.w	#4, d0
	move.w	d0, (Mn_Y0).l
	rts
; d2 px abaixo da âncora -> d0 em 1/16 px
Mn_Y:
	move.w	d2, d0
	lsl.w	#4, d0
	add.w	(Mn_Y0).l, d0
	rts

; largura do texto a2 na letra de Mn_Texto -> d0. Estraga a0
Mn_Mede:
	movem.l	d1/d3/a2, -(sp)
	moveq	#0, d1
	lea	(Mn_LargLetra).l, a0
.l:
	moveq	#0, d0
	move.b	(a2)+, d0
	bmi.s	.fim
	cmpi.b	#$7F, d0
	bne.s	.soma
	move.b	(a2)+, d3
	cmpi.b	#6, d3
	bcs.s	.l				; o acento não muda a largura
	moveq	#126, d0
.soma:
	move.b	(a0,d0.w), d0
	add.w	d0, d1
	bra.s	.l
.fim:
	move.w	d1, d0
	movem.l	(sp)+, d1/d3/a2
	rts
; texto a2 terminando em x = d1
Mn_TextoDir:
	bsr.s	Mn_Mede
	sub.w	d0, d1
	; segue

; Versaletes. a2 = texto (fim >= $80; $7F, n = acento na letra seguinte), d1 = x, d2 = y na placa, d5 = paleta, d6 = x limite -> d1. Estraga d0, d3, a0, a2
Mn_Texto:
	moveq	#0, d3
	move.b	(a2)+, d3
	bmi.w	.fim
	cmpi.b	#$7F, d3
	bne.s	.letra
	moveq	#0, d0
	move.b	(a2)+, d0
	subq.w	#1, d0
	cmpi.w	#4, d0
	bhi.s	.barra
	move.b	(a2)+, d3
	bmi.w	.fim
	lsl.w	#7, d0
	add.w	d3, d0
	lea	(Mn_Acento).l, a0
	move.b	(a0,d0.w), d0
	beq.s	.letra
	moveq	#0, d3
	move.b	d0, d3
	bra.s	.letra
.barra:
	cmpi.w	#7, d0
	bne.w	Mn_Texto
	moveq	#126, d3
.letra:
	lea	(Mn_LargLetra).l, a0
	moveq	#0, d0
	move.b	(a0,d3.w), d0
	beq.w	Mn_Texto
	add.w	d1, d0
	cmp.w	d6, d0
	bgt.w	.fim
	move.w	d0, -(sp)
	tst.w	d3
	beq.s	.anda
	StCmd	StC_Letra
	move.l	#Mn_Fonte, -32+4(a3)
	move.w	d3, -32+18(a3)
	bsr.w	Mn_Y
	move.w	d0, -32+10(a3)
	move.w	d1, d0
	subq.w	#1, d0
	lsl.w	#4, d0
	move.w	d0, -32+8(a3)
	move.l	d5, -32+24(a3)
.anda:
	move.w	(sp)+, d1
	bra.w	Mn_Texto
.fim:
	rts

; número d0 na mesma letra
Mn_Numero:
	lea	(Mn_Num+15).l, a2
	st	(a2)
	bsr.w	St_PoeNum
	bra.w	Mn_Texto

; texto da lista PB_T_* d0
Mn_TextoN:
	move.w	d2, -(sp)
	move.w	d0, d2
	jsr	(PB_TextoPtr).l
	move.w	(sp)+, d2
	movea.l	a0, a2
	bra.w	Mn_Texto

; Texto corrido na letra do jogo, com quebra. a2 = texto, d1 = x, d2 = y, d4 = x da margem, d5 = paleta, d6 = x limite -> d1, d2
Mn_Corrido:
	movem.l	d3/d7/a1, -(sp)
.palavra:
	; quanto mede a palavra
	movea.l	a2, a1
	lea	(Ct_LargLetra).l, a0
	move.w	d1, d3
.mede:
	moveq	#0, d0
	move.b	(a1)+, d0
	bmi.s	.medida
	beq.s	.medida
	cmpi.b	#$7F, d0
	bne.s	.mletra
	addq.l	#1, a1
	bra.s	.mede
.mletra:
	move.b	(a0,d0.w), d0
	add.w	d0, d3
	bra.s	.mede
.medida:
	cmp.w	d6, d3
	ble.s	.letra
	cmp.w	d4, d1
	beq.s	.letra
	move.w	d4, d1
	addi.w	#9, d2
.letra:
	moveq	#0, d0
	move.b	(a2)+, d0
	bmi.s	.fim
	bne.s	.glifo
	lea	(Ct_LargLetra).l, a0
	move.b	(a0), d0
	add.w	d0, d1
	bra.s	.palavra
.glifo:
	moveq	#0, d3
	cmpi.b	#$7F, d0
	bne.s	.simples
	move.b	(a2)+, d0
	cmpi.b	#5, d0
	bhi.s	.letra
	addi.w	#128, d0
	bra.s	.poe
.simples:
	lea	(Ct_LargLetra).l, a0
	move.b	(a0,d0.w), d3
.poe:
	StCmd	StC_Letra
	move.w	d0, -32+18(a3)
	bsr.w	Mn_Y
	move.w	d0, -32+10(a3)
	move.w	d1, d0
	lsl.w	#4, d0
	move.w	d0, -32+8(a3)
	move.l	d5, -32+24(a3)
	add.w	d3, d1
	bra.s	.letra
.fim:
	movem.l	(sp)+, d3/d7/a1
	rts

; Botão d3 (0-8: A B C X Y Z START direcional MODE) com o centro em (d1, d2)
Mn_PoeBotao:
	movem.w	d1-d3, -(sp)
	tst.b	(Opc_Controle).l
	bne.s	.md
	addi.w	#9, d3
.md:
	subi.w	#13, d1
	subq.w	#8, d2
	move.l	#Mn_Botao, d0
	bsr.w	Mn_Imagem
	movem.w	(sp)+, d1-d3
	rts

; d3 = função (0 ação, 1 voltar, 2 falar) -> d3 = qual dos botões A B C faz isso, pela escolha do jogador
Mn_QualBotao:
	move.w	(Button_Mappings_Index).w, d0
	add.w	(Button_Mappings_Index).w, d0
	add.w	(Button_Mappings_Index).w, d0
	lsr.w	#1, d0				; 3 x posição
	add.w	d0, d3
	move.b	.tab(pc,d3.w), d3
	ext.w	d3
	rts
.tab:	dc.b	0,1,2, 2,1,0, 0,2,1, 2,0,1, 1,0,2, 1,2,0
	even

; ---------------------------------------------------------------- o que pôr
Mn_Monta:
	move.b	(PB_Est).l, d0
	cmpi.b	#EST_PAINEL, d0
	beq.s	Mn_Painel
	cmpi.b	#EST_ALIADO, d0
	beq.w	Mn_Aliado
	bra.w	Mn_Lista

Mn_Painel:
	lea	.itens(pc), a1
	moveq	#7, d7
.item:
	moveq	#0, d2
	move.b	(a1)+, d2			; linha
	bsr.w	Mn_Ancora
	move.b	2(a1), d2
	jsr	(PB_TextoPtr).l
	movea.l	a0, a2
	bsr.w	Mn_Mede
	moveq	#3, d3
	and.w	d7, d3
	move.w	#92, d4				; largura da placa
	moveq	#4, d5				; quantas há de cada lado
	move.l	#Mn_Placa, d1
	cmpi.w	#64, d0
	bls.s	.cabe
	move.w	#124, d4
	moveq	#2, d5
	moveq	#1, d3
	and.w	d7, d3
	move.l	#Mn_PlacaG, d1
.cabe:
	move.l	d1, d0
	moveq	#0, d2
	move.b	-1(a1), d2
	subi.w	#12, d2
	move.w	#Mn_XD-6, d1
	tst.b	(a1)
	beq.s	.direita
	add.w	d5, d3
	move.w	#Mn_XE+6, d1
	sub.w	d4, d1
.direita:
	bsr.w	Mn_Imagem
	; botão
	move.w	#Mn_BD, d1
	tst.b	(a1)
	beq.s	.bd
	move.w	#Mn_BE, d1
.bd:
	addi.w	#12, d2
	moveq	#0, d3
	move.b	1(a1), d3
	cmpi.w	#3, d3
	bcc.s	.fixo
	bsr.w	Mn_QualBotao
.fixo:
	bsr.w	Mn_PoeBotao
	; texto
	move.l	#Mn_PalBranco, d5
	move.b	2(a1), d0
	cmpi.b	#PB_T_RepRodada, d0
	bne.s	.ataque
	tst.b	(PB_UltTem).l
	bra.s	.cor
.ataque:
	cmpi.b	#PB_T_Atacar, d0
	bne.s	.pode
	movem.l	d0/a2, -(sp)
	jsr	(PB_AtribCur).l
	jsr	(PB_TipoArma).l
	tst.b	d0				; sem arma não ataca
	movem.l	(sp)+, d0/a2
.cor:
	bne.s	.pode
	move.l	#Mn_PalCinza, d5
.pode:
	moveq	#-9, d2
	move.w	#1000, d6
	move.w	#Mn_XD+6, d1
	tst.b	(a1)
	beq.s	.td
	move.w	#Mn_XE-6, d1
	bsr.w	Mn_TextoDir
	bra.s	.prox
.td:
	bsr.w	Mn_Texto
.prox:
	addq.l	#3, a1
	dbf	d7, .item
	rts
; linha, esquerda, botão (abaixo de 3: função), texto
.itens:
	dc.b	107, 1, 4, PB_T_Combos
	dc.b	124, 1, 5, PB_T_Itens
	dc.b	141, 1, 6, PB_T_Grupo
	dc.b	158, 1, 8, PB_T_RepRodada
	dc.b	107, 0, 0, PB_T_Atacar
	dc.b	124, 0, 3, PB_T_Magias
	dc.b	141, 0, 2, PB_T_Defender
	dc.b	158, 0, 1, PB_T_Voltar
	even

; Placa da lista na linha (Mn_Linha), quadro d3 (3 = a escolhida, com o botão de confirmar); o texto passa a contar dela
Mn_Faixa_:
	move.w	(Mn_Linha).l, d2
	bsr.w	Mn_Ancora
	move.w	#Mn_XD-6, d1
	sub.w	(Mn_Desl).l, d1
	subi.w	#11, d2
	move.l	#Mn_Faixa, d0
	bsr.w	Mn_Imagem
	cmpi.w	#3, d3
	bne.s	.fim
	addi.w	#11, d2
	move.w	#Mn_BD, d1
	sub.w	(Mn_Desl).l, d1
	moveq	#2, d3
	bsr.w	Mn_QualBotao
	bra.w	Mn_PoeBotao
.fim:
	rts
Mn_PoeVoltar:
	move.w	#Mn_VOLTAR, (Mn_Linha).l
	moveq	#1, d3
	bsr.s	Mn_Faixa_
	move.w	#Mn_BD, d1
	sub.w	(Mn_Desl).l, d1
	move.w	#Mn_VOLTAR, d2
	moveq	#1, d3
	bsr.w	Mn_QualBotao
	bsr.w	Mn_PoeBotao
	move.w	#Mn_XD+6, d1
	sub.w	(Mn_Desl).l, d1
	moveq	#-9, d2
	move.w	#1000, d6
	move.l	#Mn_PalBranco, d5
	moveq	#PB_T_Voltar, d0
	bra.w	Mn_TextoN
; Cartão da descrição; o texto passa a contar da borda de cima
Mn_PoeCartao:
	moveq	#Mn_XC, d1
	add.w	(Mn_DeslE).l, d1
	moveq	#112, d2
	moveq	#0, d3
	move.l	#Mn_Cartao, d0
	bsr.w	Mn_Imagem
	moveq	#117, d2
	bra.w	Mn_Ancora

; Na tela de 320 a lista encosta no ombro de quem escolhe e o texto do cartão começa na borda
Mn_Largura:
	clr.w	(Mn_DeslE).l
	clr.w	(Mn_Desl).l
	move.w	#-18, (Mn_TX).l
	tst.w	(Plus_Margem).l
	bne.s	.larga
	move.w	#40, (Mn_Desl).l
	move.w	#4, (Mn_TX).l
.larga:
	rts

Mn_Lista:
	bsr.s	Mn_Largura
	cmpi.b	#EST_DERROTA, (PB_Est).l
	bne.s	.volta
	move.w	#40, (Mn_Desl).l		; ninguém no meio: os dois lados se juntam
	move.w	#40, (Mn_DeslE).l
	move.w	#22, (Mn_TX).l
	bra.s	.semvolta
.volta:
	bsr.w	Mn_PoeVoltar
.semvolta:
	moveq	#0, d0
	move.b	(PB_N).l, d0
	bne.s	.tem
	bsr.w	Mn_PoeCartao
	moveq	#PB_T_Vazio, d2
	cmpi.b	#EST_COMBO, (PB_Est).l
	bne.s	.v
	moveq	#PB_T_SemCombo, d2
.v:
	jsr	(PB_TextoPtr).l
	movea.l	a0, a2
	move.w	(Mn_TX).l, d1
	move.w	(Mn_TX).l, d4
	moveq	#19, d2
	move.w	#Mn_CX1, d6
	move.l	#Ct_PalBranco, d5
	bra.w	Mn_Corrido
.tem:
	cmpi.w	#4, d0
	bls.s	.cabem
	moveq	#4, d0
.cabem:
	subq.w	#1, d0
	mulu.w	#14, d0
	move.w	#Mn_ULTIMA, d2
	sub.w	d0, d2
	move.w	d2, (Mn_Linha).l
	; posição na lista, quando não cabe
	cmpi.b	#5, (PB_N).l
	bcs.s	.semconta
	subi.w	#15, d2
	bsr.w	Mn_Ancora
	move.w	#Mn_XD+84, d1
	sub.w	(Mn_Desl).l, d1
	moveq	#-9, d2
	move.w	#1000, d6
	move.l	#Mn_PalOuro, d5
	moveq	#1, d0
	add.b	(PB_Sel).l, d0
	bsr.w	Mn_Numero
	lea	.barra(pc), a2
	bsr.w	Mn_Texto
	moveq	#0, d0
	move.b	(PB_N).l, d0
	bsr.w	Mn_Numero
.semconta:
	moveq	#0, d7
	move.b	(PB_Topo).l, d7
.linha:
	cmp.b	(PB_N).l, d7
	bcc.s	.fim
	moveq	#4, d0
	add.b	(PB_Topo).l, d0
	cmp.b	d0, d7
	bcc.s	.fim
	moveq	#3, d3
	cmp.b	(PB_Sel).l, d7
	beq.s	.escolhido
	and.w	d7, d3
	cmpi.w	#3, d3
	bne.s	.escolhido
	moveq	#0, d3
.escolhido:
	bsr.w	Mn_Faixa_
	bsr.s	Mn_Item
	addi.w	#14, (Mn_Linha).l
	addq.w	#1, d7
	bra.s	.linha
.fim:
	rts
.barra:	dc.b	126, $FF

; Linha do item d7 e, se é o escolhido, o cartão
Mn_Item:
	move.w	d7, -(sp)
	move.w	#Mn_XD+6, d1
	sub.w	(Mn_Desl).l, d1
	moveq	#-9, d2
	move.w	#Mn_XD+106, d6
	sub.w	(Mn_Desl).l, d6
	move.l	#Mn_PalBranco, d5
	cmp.b	(PB_Sel).l, d7
	bne.s	.cor
	move.l	#Mn_PalOuro, d5
.cor:
	cmpi.b	#EST_DERROTA, (PB_Est).l
	beq.w	.derrota
	cmpi.b	#EST_GRUPO, (PB_Est).l
	beq.w	.grupo
	move.w	d7, d0
	jsr	(PB_Par).l			; -> d3, d4 = ação, d2 = casa do item
	move.w	d2, -(sp)
	jsr	(PB_AtribCur).l			; -> a2
	movea.l	a2, a4
	; eficácia contra o alvo: na cor do nome e, no cartão, por extenso
	moveq	#-1, d0
	tst.b	(Opc_Eficacia).l
	beq.s	.semefic
	move.w	(PB_AcCmd).l, -(sp)
	move.b	d3, (PB_AcCmd).l
	move.b	d4, (PB_AcId).l
	moveq	#0, d0
	move.b	(PB_Alvo).l, d0
	jsr	(PB_Classe).l
	move.w	(sp)+, (PB_AcCmd).l
	tst.w	d0
	bmi.s	.semefic
	cmpi.w	#2, d0				; o normal não precisa dizer nada
	bne.s	.efic
	moveq	#-1, d0
	bra.s	.semefic
.efic:
	move.l	#Mn_PalFraco, d5
	cmpi.w	#3, d0
	beq.s	.semefic
	move.l	#Mn_PalResiste, d5
.semefic:
	move.w	d0, -(sp)
	jsr	(PB_Pode).l
	sne	d0
	move.b	d0, -(sp)
	bne.s	.pode
	move.l	#Mn_PalCinza, d5
.pode:
	cmpi.w	#8, d3
	bne.s	.nome
	addi.w	#14, d6				; combo não tem custo à direita: o nome pode ir até lá
.nome:
	jsr	(PB_NomeAcao).l
	movea.l	a0, a2
	moveq	#-9, d2
	move.w	d3, -(sp)
	bsr.w	Mn_Texto
	move.w	(sp)+, d3
	move.b	(sp)+, d0			; pode
	move.w	(sp)+, d1			; eficácia
	move.w	(sp)+, d2			; casa do item
	move.w	d1, -(sp)
	bsr.w	Mn_Custo
	move.w	(sp)+, d1
	cmp.b	(PB_Sel).l, d7
	bne.w	.fim
	; o cartão
	movem.w	d1/d3, -(sp)
	bsr.w	Mn_PoeCartao
	movem.w	(sp), d1/d3
	jsr	(PB_NomeAcao).l
	movea.l	a0, a2
	move.w	(Mn_TX).l, d1
	moveq	#1, d2
	move.w	#Mn_CX1+4, d6
	move.l	#Mn_PalOuro, d5
	bsr.w	Mn_Texto
	move.w	d1, d6				; fim do nome
	movem.w	(sp)+, d0/d3
	tst.w	d0
	bmi.s	.descricao
	move.l	#Mn_PalFraco, d5
	cmpi.w	#3, d0
	beq.s	.corefic
	move.l	#Mn_PalResiste, d5
.corefic:
	addi.w	#PB_T_Imune, d0
	move.w	d0, d2
	jsr	(PB_TextoPtr).l
	movea.l	a0, a2
	bsr.w	Mn_Mede
	move.w	#Mn_CX1+1, d1
	sub.w	d0, d1
	addq.w	#4, d6
	cmp.w	d6, d1
	bge.s	.xefic
	move.w	d6, d1
.xefic:
	moveq	#1, d2
	move.w	#Mn_CX1+11, d6
	move.w	d3, -(sp)
	bsr.w	Mn_Texto
	move.w	(sp)+, d3
.descricao:
	move.w	(Mn_TX).l, d1
	moveq	#17, d2
	move.w	#Mn_CX1, d6
	cmpi.b	#8, d3
	bne.s	.descreve
	bsr.w	Mn_Participantes
	move.w	(Mn_TX).l, d1
	moveq	#26, d2
.descreve:
	bsr.w	Mn_Descreve
.fim:
	move.w	(sp)+, d7
	rts
.derrota:
	moveq	#PB_T_DeNovo, d0
	moveq	#PB_T_DescDeNovo, d4
	bra.s	.fixo
.grupo:
	move.b	d7, d4
	jsr	(PB_GrupoPode).l
	bne.s	.g1
	move.l	#Mn_PalCinza, d5
.g1:
	moveq	#PB_T_Repetir, d0
	moveq	#PB_T_DescRepetir, d4
	tst.w	d7
	bne.s	.fixo
	moveq	#PB_T_RepRodada, d0
.fixo:
	add.w	d7, d0
	add.w	d7, d4
	move.w	d0, -(sp)
	bsr.w	Mn_TextoN
	move.w	(sp)+, d0
	cmp.b	(PB_Sel).l, d7
	bne.s	.fim
	move.w	d0, -(sp)
	bsr.w	Mn_PoeCartao
	move.w	(sp)+, d0
	move.w	(Mn_TX).l, d1
	moveq	#1, d2
	move.w	#1000, d6
	move.l	#Mn_PalOuro, d5
	bsr.w	Mn_TextoN
	move.w	d4, d2
	jsr	(PB_TextoPtr).l
	movea.l	a0, a2
	move.w	(Mn_TX).l, d1
	move.w	d1, d4
	moveq	#17, d2
	move.w	#Mn_CX1, d6
	add.w	(Mn_DeslE).l, d6
	move.l	#Ct_PalBranco, d5
	bsr.w	Mn_Corrido
	bra.w	.fim

; Losango azul com o custo em TP (ou quantos itens há); vermelho com xN, os usos que restam da habilidade; apagado = não dá. d0 = pode, d2 = casa do item, d3, d4 = ação, a4 = atributos
Mn_Custo:
	movem.l	d2-d4/d7/a4, -(sp)
	movea.l	a4, a2
	move.b	d0, d7
	cmpi.b	#8, d3
	beq.w	.nada
	cmpi.b	#2, d3
	bne.s	.usos
	jsr	(PB_Dados).l
	moveq	#0, d0
	move.b	1(a0), d0
	bra.s	.poe
.usos:
	cmpi.b	#4, d3
	beq.s	.itens
	jsr	(PB_Usos).l
	andi.w	#$FF, d0
	moveq	#2, d4				; habilidade: o losango vermelho
	bra.s	.losango
.itens:
	tst.b	d2
	bne.s	.conta
	moveq	#-1, d0				; está no corpo de alguém: E
	bra.s	.poe
.conta:
	jsr	(PB_ItemSobra).l
	move.w	d2, d0
.poe:
	moveq	#0, d4
.losango:
	move.w	d0, -(sp)
	move.w	(Mn_Linha).l, d2
	subq.w	#8, d2
	move.w	#Mn_XD+100, d1
	sub.w	(Mn_Desl).l, d1
	move.w	d4, d3
	tst.b	d7
	bne.s	.pode
	addq.w	#1, d3
.pode:
	move.w	d4, -(sp)
	move.l	#Mn_Losango, d0
	bsr.w	Mn_Imagem
	move.w	(sp)+, d4
	move.w	(sp)+, d0
	lea	.equip(pc), a2
	tst.w	d0
	bmi.s	.texto
	lea	(Mn_Num+15).l, a2
	st	(a2)
	bsr.w	St_PoeNum
	tst.w	d4
	beq.s	.texto
	move.b	#80, -(a2)			; x
.texto:
	bsr.w	Mn_Mede
	lsr.w	#1, d0
	move.w	#Mn_XD+115, d1
	sub.w	d4, d1				; o de usos é mais largo para a esquerda
	sub.w	(Mn_Desl).l, d1
	sub.w	d0, d1
	moveq	#-9, d2
	move.w	#1000, d6
	move.l	#Mn_PalBranco, d5
	bsr.w	Mn_Texto
.nada:
	movem.l	(sp)+, d2-d4/d7/a4
	rts
.equip:	dc.b	5, $FF

; Combo d4: quem entra
Mn_Participantes:
	movem.l	d3-d4/d7, -(sp)
	move.w	(PB_ComboOrd+2).l, -(sp)
	move.w	(PB_ComboOrd).l, -(sp)
	movem.l	a1/a3, -(sp)
	jsr	(PB_AchaCombo).l
	movem.l	(sp)+, a1/a3
	move.l	(PB_ComboOrd).l, d7
	move.w	(sp)+, (PB_ComboOrd).l
	move.w	(sp)+, (PB_ComboOrd+2).l
	move.l	#Ct_PalOuro, d5
	move.w	(Mn_TX).l, d4
	moveq	#3, d3
.cada:
	rol.l	#8, d7
	tst.b	d7
	bmi.s	.fim
	moveq	#0, d0
	move.b	d7, d0
	bsr.s	Mn_NomeCasa
	addq.w	#6, d1
	dbf	d3, .cada
.fim:
	movem.l	(sp)+, d3-d4/d7
	rts
; nome de quem está na casa d0
Mn_NomeCasa:
	jsr	(PB_Lutador).l
	movea.l	4(a0), a2			; os atributos começam pelo nome
	bra.w	Mn_Corrido

; Descrição da ação d3, d4 a partir de (d1, d2): a do jogo, ou montada com os dados dela, como PB_Descreve
Mn_Descreve:
	movem.l	d3-d4/d7, -(sp)
	andi.w	#$FF, d4
	jsr	(PB_DescTab).l
	beq.s	.gera
	movea.l	a0, a2
	move.w	(Mn_TX).l, d4
	move.l	#Ct_PalBranco, d5
	bsr.w	Mn_Corrido
	bra.w	.fim
.gera:
	jsr	(PB_Dados).l
	beq.w	.fim
	movea.l	a0, a4
	move.w	(Mn_TX).l, d4
	move.l	#Ct_PalBranco, d5
	moveq	#0, d0
	move.b	(a4), d0
	cmpi.b	#1, d0
	bne.s	.efeito
	move.b	5(a4), d0
	cmpi.b	#$10, d0
	bcs.s	.el
	moveq	#0, d0
.el:
	addi.w	#PB_T_Dano, d0
	bra.s	.p1
.efeito:
	cmpi.b	#$2B, d0
	bhi.s	.alvo
	lea	(PB_EfeitoTexto).l, a0
	move.b	(a0,d0.w), d0
.p1:
	bsr.s	.txt
.alvo:
	moveq	#$F, d0
	and.b	2(a4), d0
	cmpi.b	#9, d0
	bhi.s	.poder
	addi.w	#PB_T_Alvo0, d0
	move.l	#Ct_PalAzul, d5
	bsr.s	.txt
.poder:
	cmpi.b	#8, d3
	beq.s	.fim
	tst.b	3(a4)
	beq.s	.fim
	cmpi.b	#1, (a4)
	beq.s	.pp
	cmpi.b	#$12, (a4)
	bne.s	.fim
.pp:
	moveq	#PB_T_Poder, d0
	bsr.s	.txt
	subq.w	#4, d1
	moveq	#0, d0
	move.b	3(a4), d0
	lea	(Mn_Num+15).l, a2
	st	(a2)
	bsr.w	St_PoeNum
	move.l	#Ct_PalBranco, d5
	bsr.w	Mn_Corrido
.fim:
	movem.l	(sp)+, d3-d4/d7
	rts
.txt:
	move.w	d2, -(sp)
	move.w	d0, d2
	jsr	(PB_TextoPtr).l
	move.w	(sp)+, d2
	movea.l	a0, a2
	bsr.w	Mn_Corrido
	addq.w	#8, d1
	rts

; Em qual aliado: à direita quem recebe; no cartão, a ação, o HP dele e a descrição ou o motivo de não servir
Mn_Aliado:
	bsr.w	Mn_Largura
	bsr.w	Mn_PoeVoltar
	move.w	#Mn_ULTIMA-14, (Mn_Linha).l
	moveq	#0, d3
	bsr.w	Mn_Faixa_
	move.w	#Mn_BD, d1			; esquerda e direita escolhem
	sub.w	(Mn_Desl).l, d1
	move.w	#Mn_ULTIMA-14, d2
	moveq	#7, d3
	bsr.w	Mn_PoeBotao
	move.w	#Mn_XD+6, d1
	sub.w	(Mn_Desl).l, d1
	moveq	#-9, d2
	move.w	#1000, d6
	move.l	#Mn_PalCinza, d5
	moveq	#PB_T_EmQuem, d0
	bsr.w	Mn_TextoN
	move.w	#Mn_ULTIMA, (Mn_Linha).l
	moveq	#3, d3
	bsr.w	Mn_Faixa_
	moveq	#0, d0
	move.b	(PB_Aliado).l, d0
	jsr	(PB_Lutador).l
	movea.l	4(a0), a2			; os atributos começam pelo nome
	move.w	#Mn_XD+6, d1
	sub.w	(Mn_Desl).l, d1
	moveq	#-9, d2
	move.w	#1000, d6
	move.l	#Mn_PalOuro, d5
	bsr.w	Mn_Texto
	; cartão
	bsr.w	Mn_PoeCartao
	moveq	#0, d3
	moveq	#0, d4
	move.b	(PB_AcCmd).l, d3
	move.b	(PB_AcId).l, d4
	move.w	d4, d7
	jsr	(PB_NomeAcao).l
	movea.l	a0, a2
	move.w	(Mn_TX).l, d1
	moveq	#1, d2
	move.w	#Mn_CX1+4, d6
	move.l	#Mn_PalOuro, d5
	move.w	d3, -(sp)
	bsr.w	Mn_Texto
	move.w	(sp)+, d3
	move.w	(Mn_TX).l, d1
	moveq	#17, d2
	move.w	(Mn_TX).l, d4
	move.w	#Mn_CX1, d6
	move.l	#Ct_PalOuro, d5
	moveq	#0, d0
	move.b	(PB_Aliado).l, d0
	move.w	d0, -(sp)
	bsr.w	Mn_NomeCasa
	addq.w	#8, d1
	move.w	(sp)+, d0
	jsr	(PB_Lutador).l
	movea.l	4(a0), a4
	lea	(Mn_Num+15).l, a2
	st	(a2)
	move.w	max_hp(a4), d0
	bsr.w	St_PoeNum
	move.b	#126, -(a2)
	move.w	curr_hp(a4), d0
	bpl.s	.hp
	moveq	#0, d0
.hp:
	bsr.w	St_PoeNum
	clr.b	-(a2)
	move.b	#'P'-64, -(a2)
	move.b	#'H'-64, -(a2)
	move.l	#Ct_PalBranco, d5
	bsr.w	Mn_Corrido
	move.w	(Mn_TX).l, d1
	moveq	#26, d2
	jsr	(PB_AliadoServe).l
	beq.s	.nao
	move.w	d7, d4
	bra.w	Mn_Descreve
.nao:
	move.l	#Ct_PalOuro, d5
	move.w	d2, -(sp)
	moveq	#PB_T_NaoServe, d2
	jsr	(PB_TextoPtr).l
	move.w	(sp)+, d2
	movea.l	a0, a2
	bra.w	Mn_Corrido

StC_RecMenu:	St_C $14,0,0,255		; as janelas do jogo só da linha 112 para cima: a de comando fica por baixo do menu
	dc.w	-160, 0, 640, 112
	dc.l	0, 0, 0, 0, 0
Mn_LargLetra:	binclude "plus/steve/menu_letra.bin"
Mn_Acento	= Mn_LargLetra+128
	even
