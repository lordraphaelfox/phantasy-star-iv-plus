; Phantasy Star IV Plus: tela de idioma, menu de opções, controle de 6 botões.
;
; As telas são nossas, de tela cheia, com fonte própria. Abrem sem recarregar o mapa: guardam os 112 tiles que usam, a paleta e a
; câmera em Chunk_Table (que o jogo recompõe com Map_LoadChunks ao fechar qualquer janela) e escrevem o plano A direto na VRAM, sem
; tocar em Plane_A_Buffer; ao sair, basta reenviá-lo. Dados e textos: tools/plus_opcoes.py.

	include	"plus/opc_charset.asm"
Opc_Autor:
	dc.b	"SteveMauCarater", $FF
Opc_Versao:				; única constante de versão do mod
	dc.b	"v0.17.1", $FF
	charset
	even

OpcV_Tiles	= $680			; 112 tiles: $D000-$DDFF
OpcV_N		= 112
OpcV_Eua	= $100
OpcV_Brasil	= OpcV_Eua+70		; cada bandeira: 10x7 tiles
OpcV_Mexico	= OpcV_Brasil+70
OpcV_Plus	= $300			; título
OpcV_Vazada	= $320
OpcA_Normal	= $8000|OpcV_Tiles
OpcA_Escolhido	= $A000|OpcV_Tiles
OpcA_Titulo	= $C000|OpcV_Tiles
OpcA_Fraco	= $E000|OpcV_Tiles

OpcG_Tiles	= Chunk_Table		; $E00
OpcG_Pal	= Chunk_Table+$E00	; $80
OpcG_Resumo	= Chunk_Table+$E80	; 7 resumos de $20
OpcG_Cam	= Chunk_Table+$F60	; $10
OpcG_HInt	= Chunk_Table+$F70	; long
OpcG_Sat	= Chunk_Table+$F74	; 8
OpcG_Desv	= Chunk_Table+$F7C	; long: desvios do Wide, planos A e B
OpcG_Mapa	= Chunk_Table+$F80	; word: os planos mostram o mapa
OpcG_VRAM	= $D000

Opc_CruSeg	= PlusOpc_RAM+$23	; byte: botões do console sem o remapeamento do jogo (START A C B e direções)
Opc_CruNovo	= PlusOpc_RAM+$24	; byte
Opm_Linha	= PlusOpc_RAM+$25	; byte: cursor
Opm_Pag		= PlusOpc_RAM+$26	; byte: página das opções
Opm_Campo	= PlusOpc_RAM+$27	; byte: 1 = aberto no campo
Opm_N		= PlusOpc_RAM+$28	; byte: linhas da lista
Opm_Modo	= PlusOpc_RAM+$29	; byte: tela de slots: 0 continuar, 1 apagar, 2 gravar
Opm_Tela	= PlusOpc_RAM+$2A	; byte: tela aberta (testes): 0 nenhuma, 1 idioma, 2 menu, 3 opções, 4 slots
Opm_Resp	= PlusOpc_RAM+$2B	; byte: resposta do sim/não
Opm_Tab		= PlusOpc_RAM+$2C	; long: lista ou página atual
Opm_Topo	= PlusOpc_RAM+$30	; word

; =================================================================
; Boot: chamado depois de cada limpeza da RAM (MainGameProgram_Continue)
; =================================================================
Plus_BootOpcoes:
	jsr	(Sv_LeOpcoes).l
	beq.s	+
	bsr.w	Opc_TelaIdioma
	jsr	(Sv_GravaOpcoes).l
+
	rts

; =================================================================
; Controle. Chamado por ReadJoypad na V-int, com o Z80 parado: a1 = porta, d0 = botões (1 = apertado) antes do remapeamento.
; O jogo já fez o 1º pulso (TH 0, 1); aqui vão o 2º, o 3º (identificação) e o 4º. Uma leitura por quadro.
; =================================================================
Plus_LePad6:
	cmpa.l	#HW_Port_1_Data, a1
	bne.w	OpcLP_Fim
	movem.l	d0-d2, -(sp)
	move.b	(Opc_CruSeg).l, d1
	move.b	d0, (Opc_CruSeg).l
	not.b	d1
	and.b	d0, d1
	move.b	d1, (Opc_CruNovo).l
	move.b	#0, (a1)
	nop
	nop
	move.b	#$40, (a1)
	nop
	nop
	move.b	#0, (a1)
	nop
	nop
	nop
	move.b	(a1), d0		; 3º TH = 0: num controle de 6 botões, os 4 bits de baixo são 0
	move.b	#$40, (a1)
	nop
	nop
	nop
	move.b	(a1), d1		; ..CB MXYZ
	move.b	#0, (a1)
	nop
	nop
	move.b	#$40, (a1)
	moveq	#0, d2
	cmpi.b	#1, (Opc_Controle).l
	beq.s	+
	andi.b	#$F, d0
	bne.s	+
	not.b	d1
	andi.b	#$F, d1
	move.b	(Plus_Pad6_Seg).l, d2
	move.b	d1, (Plus_Pad6_Seg).l
	not.b	d2
	and.b	d1, d2
	move.b	d2, (Plus_Pad6_Novo).l
	move.b	#1, (Plus_Pad6_Tem).l
	movem.l	(sp)+, d0-d2
	rts
+
	move.b	d2, (Plus_Pad6_Seg).l
	move.b	d2, (Plus_Pad6_Novo).l
	move.b	d2, (Plus_Pad6_Tem).l
	movem.l	(sp)+, d0-d2
OpcLP_Fim:
	rts

; =================================================================
; Efeitos das opções simples
; =================================================================
; d1.w = ganho de cada um -> d1.l multiplicado, no máximo 65535 (o que a mensagem da vitória sabe escrever). Só d1 muda.
Plus_MultXP:
	move.l	d0, -(sp)
	move.b	(Opc_XP).l, d0
	bra.s	+
Plus_MultDinheiro:
	move.l	d0, -(sp)
	move.b	(Opc_Dinheiro).l, d0
+
	andi.w	#3, d0
	andi.l	#$FFFF, d1
	lsl.l	d0, d1
	cmpi.l	#$FFFF, d1
	bls.s	+
	move.l	#$FFFF, d1
+
	move.l	(sp)+, d0
	rts

; d0.w = sorteio -> d0 = 0 (e Z) se há batalha. Mexe em d1.
Plus_ChanceAPe:
	moveq	#$1F, d1
	bra.s	+
Plus_ChanceVeiculo:
	moveq	#$7F, d1
+
	cmpi.b	#1, (Opc_Batalhas).l
	bcs.s	+			; normal
	beq.s	OpcCh_Metade
	moveq	#1, d0
	rts
OpcCh_Metade:
	add.w	d1, d1
	addq.w	#1, d1
+
	and.w	d1, d0
	rts

OpcLutaPerdida = $19		; Re-Faze, ao aceitar a oferta dele: só termina com a morte do Chaz

; Dano em combate: a0 = atributos (grupo, veículo ou inimigo), d1 = dano
Plus_TiraHP:
	tst.b	(Opc_HP).l
	beq.s	+
	cmpi.b	#OpcLutaPerdida, (Event_Battle_Index).w	; feita para perder: sem isto não acaba nunca
	beq.s	+
	move.l	d0, -(sp)
	move.w	a0, d0
	subi.w	#Enemy_Stats&$FFFF, d0
	cmpi.w	#$200, d0		; 4 inimigos de $80
	movem.l	(sp)+, d0
	bcs.s	+
	move.w	max_hp(a0), curr_hp(a0)
	rts
+
	sub.w	d1, curr_hp(a0)
	rts

; Custo em combate: a0 = atributos, d1 = TP. Devolve o sinal da conta, como o sub do jogo.
Plus_TiraTP:
	tst.b	(Opc_TP).l
	beq.s	+
	move.w	max_tp(a0), curr_tp(a0)
	tst.w	d1
	rts
+
	sub.w	d1, curr_tp(a0)
	rts

; Custo no campo: a0 = atributos, d0 = TP
Plus_TiraTPCampo:
	tst.b	(Opc_TP).l
	bne.s	+
	sub.w	d0, curr_tp(a0)
+
	rts

; a1 = atributos do inimigo recém-carregado
Plus_InimigoFraco:
	tst.b	(Opc_Inimigo1).l
	beq.s	+
	move.w	#1, curr_hp(a1)
+
	rts

; Grupo e dinheiro, a cada quadro no controle (e na entrada da batalha)
Opc_TrapacasCampo:
	tst.b	(Opc_Rico).l
	beq.s	+
	move.l	#9999999, (Current_Money).w
+
	move.b	(Opc_HP).l, d0
	or.b	(Opc_TP).l, d0
	beq.s	OpcTC_Fim
	lea	(Current_Party_Slots).w, a0
	moveq	#4, d1
OpcTC_Laco:
	moveq	#0, d0
	move.b	(a0)+, d0
	bmi.s	OpcTC_Fim
	lsl.w	#7, d0
	lea	(Character_Stats).w, a1
	adda.w	d0, a1
	btst	#StatusDead, status(a1)
	bne.s	+
	tst.b	(Opc_HP).l
	beq.s	+
	move.w	max_hp(a1), curr_hp(a1)
+
	tst.b	(Opc_TP).l
	beq.s	+
	move.w	max_tp(a1), curr_tp(a1)
+
	dbf	d1, OpcTC_Laco
OpcTC_Fim:
	rts

Plus_RodadaTrapacas:			; a cada rodada: quem voltou à luta com HP parcial fica cheio
	cmpi.b	#OpcLutaPerdida, (Event_Battle_Index).w
	bne.s	Plus_EntraBatalha
	rts
Plus_EntraBatalha:			; antes de FillBattleStats
	movem.l	d0-d1/a0-a1, -(sp)
	bsr.s	Opc_TrapacasCampo
	movem.l	(sp)+, d0-d1/a0-a1
	rts

; =================================================================
; Título: PLUS, autor e versão (Plane_A_Buffer é enviado por quem chama)
; =================================================================
Plus_MarcaTitulo:
	jsr	(VInt_Prepare).l
	move.l	#OpcD_Plus>>1, d0
	move.w	#OpcV_Plus<<5, d1
	move.w	#28*16, d2
	jsr	(QueueDMACommands).l
	move.l	#OpcD_Vazada>>1, d0
	move.w	#OpcV_Vazada<<5, d1
	move.w	#OpcV_N*16, d2
	jsr	(QueueDMACommands).l
	jsr	(VInt_Prepare).l
	lea	(Plane_A_Buffer+11*$80+27*2).w, a1
	move.w	#OpcV_Plus, d0
	moveq	#3, d2
-
	moveq	#6, d1
-
	move.w	d0, (a1)+
	addq.w	#1, d0
	dbf	d1, -
	lea	$80-14(a1), a1
	dbf	d2, --
	lea	(Opc_Autor).l, a0
	lea	(Plane_A_Buffer+26*$80+9*2).w, a1
	bsr.s	OpcMT_Texto
	lea	(Opc_Versao).l, a0
	addq.l	#4, a1
OpcMT_Texto:
	moveq	#0, d0
	move.b	(a0)+, d0
	bmi.s	+
	addi.w	#$2000|OpcV_Vazada, d0
	move.w	d0, (a1)+
	bra.s	OpcMT_Texto
+
	rts

; =================================================================
; Desenho. Coordenadas em células do plano A; o plano inteiro (64x32) é coberto, então as faixas do Wide saem limpas.
; =================================================================
; d0 = coluna, d1 = linha: aponta a VRAM. Interrupções já fechadas por quem chama.
Opc_Vai:
	move.l	d0, -(sp)
	move.l	d1, -(sp)
	andi.w	#$3F, d0
	lsl.w	#6, d1
	add.w	d1, d0
	add.w	d0, d0
	andi.w	#$FFF, d0
	ori.w	#$4000, d0
	swap	d0
	move.w	#3, d0
	move.l	d0, (VDP_Control_Port).l
	move.l	(sp)+, d1
	move.l	(sp)+, d0
	rts

; a0 = par de textos -> com o controle de Xbox, o par que fala dos botões dele, se houver
Opc_PorControle:
	tst.b	(Opc_Controle).l
	bne.s	OpcPC_Fim
	movem.l	d0/a1, -(sp)
	lea	(OpcX_Tab).l, a1
-
	move.l	(a1)+, d0
	beq.s	++
	cmp.l	a0, d0
	beq.s	+
	addq.l	#4, a1
	bra.s	-
+
	movea.l	(a1), a0
+
	movem.l	(sp)+, d0/a1
OpcPC_Fim:
	rts

; a0 = os três ponteiros de um texto (inglês, português, espanhol) -> o do idioma escolhido
Opc_Par:
	move.l	d0, -(sp)
	moveq	#0, d0
	move.b	(Opc_Idioma).l, d0
	add.w	d0, d0
	add.w	d0, d0
	movea.l	(a0,d0.w), a0
	move.l	(sp)+, d0
	rts

; a0 = texto nos três idiomas, d0 = coluna, d1 = linha, d2 = atributo
Opc_TextoPar:
	move.l	a0, -(sp)
	bsr.s	Opc_PorControle
	bsr.s	Opc_Par
	bsr.s	Opc_Texto
	movea.l	(sp)+, a0
	rts

; a0 = texto ($FE quebra, $FF termina)
Opc_Texto:
	movem.l	d1-d3/a0, -(sp)
OpcTx_Linha:
	move	sr, -(sp)
	ori	#$700, sr
	bsr.s	Opc_Vai
-
	moveq	#0, d3
	move.b	(a0)+, d3
	cmpi.b	#$FE, d3
	bcc.s	+
	add.w	d2, d3
	move.w	d3, (VDP_Data_Port).l
	bra.s	-
+
	move	(sp)+, sr
	addq.w	#1, d1
	cmpi.b	#$FE, d3
	beq.s	OpcTx_Linha
	movem.l	(sp)+, d1-d3/a0
	rts

; a0 = par de textos centralizado na linha d1, atributo d2
Opc_Centro:
	movem.l	d0/a0-a1, -(sp)
	bsr.w	Opc_PorControle
	move.l	a0, -(sp)
	bsr.s	Opc_Par
	movea.l	a0, a1
	movea.l	(sp)+, a0
	moveq	#41, d0
-
	subq.w	#1, d0
	tst.b	(a1)+
	bpl.s	-
	lsr.w	#1, d0
	bsr.s	Opc_TextoPar
	movem.l	(sp)+, d0/a0-a1
	rts

; d0 = coluna, d1 = linha, d3 = quantas, d2 = palavra do tile
Opc_Faixa:
	move	sr, -(sp)
	ori	#$700, sr
	movem.l	d3, -(sp)
	bsr.w	Opc_Vai
	subq.w	#1, d3
-
	move.w	d2, (VDP_Data_Port).l
	dbf	d3, -
	movem.l	(sp)+, d3
	move	(sp)+, sr
	rts

; limpa d4 linhas a partir de d1
Opc_LimpaLinhas:
	movem.l	d0-d4, -(sp)
	moveq	#0, d0
	move.w	#OpcA_Normal, d2
	moveq	#64, d3
	subq.w	#1, d4
-
	bsr.s	Opc_Faixa
	addq.w	#1, d1
	dbf	d4, -
	movem.l	(sp)+, d0-d4
	rts

Opc_LimpaTudo:
	movem.l	d1/d4, -(sp)
	moveq	#0, d1
	moveq	#32, d4
	bsr.s	Opc_LimpaLinhas
	movem.l	(sp)+, d1/d4
	rts

; moldura: d0 = coluna, d1 = linha, d3 = largura, d4 = altura, d2 = atributo
Opc_Caixa:
	movem.l	d0-d7, -(sp)
	move.w	d0, d5
	move.w	d1, d6
	move.w	d3, d7
	subq.w	#1, d7			; d7 = largura-1
	subq.w	#1, d4			; d4 = altura-1
	move.w	d2, -(sp)
	add.w	#OpcG_Traco, d2
	bsr.s	Opc_Faixa
	add.w	d4, d1
	ori.w	#$1000, d2
	bsr.s	Opc_Faixa
	move.w	(sp), d2
	add.w	#OpcG_Lado, d2
	moveq	#1, d3
	move.w	d4, -(sp)
	subq.w	#1, d4
-
	move.w	d6, d1
	add.w	d4, d1
	move.w	d5, d0
	bsr.s	Opc_Faixa
	add.w	d7, d0
	ori.w	#$800, d2
	bsr.w	Opc_Faixa
	andi.w	#$F7FF, d2
	subq.w	#1, d4
	bgt.s	-
	move.w	(sp)+, d4
	move.w	(sp)+, d2
	add.w	#OpcG_Canto, d2
	move.w	d5, d0
	move.w	d6, d1
	bsr.w	Opc_Faixa
	add.w	d4, d1
	ori.w	#$1000, d2
	bsr.w	Opc_Faixa
	add.w	d7, d0
	ori.w	#$800, d2
	bsr.w	Opc_Faixa
	move.w	d6, d1
	andi.w	#$EFFF, d2
	bsr.w	Opc_Faixa
	movem.l	(sp)+, d0-d7
	rts

; d3.l = número, d0 = coluna do último algarismo, d1 = linha, d2 = atributo
Opc_Numero:
	movem.l	d0-d6, -(sp)
	move.w	d2, d5
	move.l	d3, d4
-
	move.l	d4, d6			; d4 = d4/10, d6 = resto
	clr.w	d6
	swap	d6
	divu.w	#10, d6
	move.w	d6, d3			; quociente alto
	move.w	d4, d6
	divu.w	#10, d6
	swap	d3
	move.w	d6, d3
	move.l	d3, d4
	swap	d6
	move.w	d6, d2
	add.w	#OpcG_Zero, d2
	add.w	d5, d2
	moveq	#1, d3
	bsr.w	Opc_Faixa
	subq.w	#1, d0
	tst.l	d4
	bne.s	-
	movem.l	(sp)+, d0-d6
	rts

; Espera um quadro -> d0 = apertados agora: direções (com repetição) do jogo, botões do console sem o remapeamento
Opc_Quadro:
	jsr	(VInt_Prepare).l
	move.b	(Joypad_Pressed).w, d0
	andi.w	#$F, d0
	move.b	(Opc_CruNovo).l, d1
	andi.b	#$F0, d1
	or.b	d1, d0
	rts

Opc_SomMove:
	move.b	#SFXID_MovingCursor, (Sound_Index&$FFFFFF).l
	rts
Opc_SomEscolhe:
	move.b	#SFXID_Selection, (Sound_Index&$FFFFFF).l
	rts

; =================================================================
; Abrir e fechar
; =================================================================
Opc_Abre:
	jsr	(VInt_Prepare).l
	move.l	(HInt_Addr).w, (OpcG_HInt).l
	move.l	#HInt, (HInt_Addr).w
	move.w	#$8004, (a6)
	move.l	(PlusW_DesvA).l, (OpcG_Desv).l
	move.w	(PlusW_MapaA).l, (OpcG_Mapa).l
	jsr	(PlusW_SemMapa).l
	lea	(Camera_Y_Pos_FG).w, a0
	lea	(OpcG_Cam).l, a1
	moveq	#3, d7
-
	move.l	(a0), (a1)+
	clr.l	(a0)+
	dbf	d7, -
	lea	(Palette_Table_Buffer).w, a0
	lea	(OpcG_Pal).l, a1
	moveq	#$1F, d7
-
	move.l	(a0), (a1)+
	clr.l	(a0)+
	dbf	d7, -
	lea	(Sprite_Table_Buffer).w, a0
	lea	(OpcG_Sat).l, a1
	move.l	(a0), (a1)+
	clr.l	(a0)+
	move.l	(a0), (a1)+
	clr.l	(a0)+
	jsr	(VInt_Prepare).l	; tela preta, sem sprites
	; guarda os tiles
	lea	(OpcG_Tiles).l, a1
	moveq	#OpcV_N/8-1, d7
	move.l	#OpcG_VRAM<<16, d0	; leitura da VRAM
	andi.l	#$3FFF0000, d0
	ori.l	#3, d0
-
	move	sr, -(sp)
	ori	#$700, sr
	move.l	d0, (a6)
	moveq	#$3F, d6
-
	move.l	(a5), (a1)+
	dbf	d6, -
	move	(sp)+, sr
	addi.l	#$1000000, d0
	dbf	d7, --

; fonte, plano limpo e cores (também usado no boot)
Opc_Veste:
	bsr.s	Opc_PoeFonte
	bsr.w	Opc_LimpaTudo
	jsr	(VInt_Prepare).l
	lea	(OpcP_Cores).l, a0
	lea	(Palette_Table_Buffer).w, a1
	moveq	#$1F, d7
-
	move.l	(a0)+, (a1)+
	dbf	d7, -
	rts

Opc_PoeFonte:
	move.l	#OpcD_Fonte>>1, d0
	move.w	#OpcG_VRAM, d1
	move.w	#OpcV_N*16, d2
	jmp	(QueueDMACommands).l

Opc_DevolveTiles:
	move.l	#(Chunk_Table&$FFFFFF)>>1, d0
	move.w	#OpcG_VRAM, d1
	move.w	#OpcV_N*16, d2
	jmp	(QueueDMACommands).l

Opc_Fecha:
	lea	(Palette_Table_Buffer).w, a0
	moveq	#$1F, d7
	trap	#0
	jsr	(VInt_Prepare).l
	bsr.s	Opc_DevolveTiles
	jsr	(VInt_Prepare).l
	lea	(OpcG_Cam).l, a0
	lea	(Camera_Y_Pos_FG).w, a1
	moveq	#3, d7
-
	move.l	(a0)+, (a1)+
	dbf	d7, -
	move.l	(OpcG_Desv).l, (PlusW_DesvA).l
	move.w	(OpcG_Mapa).l, (PlusW_MapaA).l
	lea	(OpcG_Sat).l, a0
	lea	(Sprite_Table_Buffer).w, a1
	move.l	(a0)+, (a1)+
	move.l	(a0)+, (a1)+
	jsr	(DMAPlane_A_VInt).l
	lea	(OpcG_Pal).l, a0
	lea	(Palette_Table_Buffer).w, a1
	moveq	#$1F, d7
-
	move.l	(a0)+, (a1)+
	dbf	d7, -
	move.l	(OpcG_HInt).l, (HInt_Addr).w
	clr.b	(Opm_Tela).l
	tst.b	(Opm_Campo).l
	beq.s	+
	movea.l	(Map_Chunk_Addr).w, a0
	jsr	(Map_LoadChunks).l
+
	cmpi.l	#HInt, (HInt_Addr).w
	beq.s	+
	move.w	#$8014, (a6)
+
	rts

; =================================================================
; Lista simples: a0 = lista (n-1.w, título, linhas de par...), d0 = linha inicial -> d0 = escolhida ou -1
; =================================================================
Opc_Lista:
	move.l	a0, (Opm_Tab).l
	move.b	d0, (Opm_Linha).l
	move.b	#2, (Opm_Tela).l
	bsr.w	Opc_LimpaTudo
	movea.l	(Opm_Tab).l, a1
	move.w	(a1)+, d5
	move.b	d5, (Opm_N).l
	movea.l	(a1)+, a0
	moveq	#4, d1
	bsr.w	Opc_ListaSobe
	move.w	#OpcA_Titulo, d2
	bsr.w	Opc_Centro
	moveq	#8, d0			; moldura em volta das linhas
	moveq	#8, d1
	bsr.w	Opc_ListaSobe
	moveq	#24, d3
	move.w	d5, d4
	add.w	d4, d4
	addq.w	#5, d4
	move.w	#OpcA_Normal, d2
	bsr.w	Opc_Caixa
	lea	(OpcT_Aj_Ini).l, a0
	tst.b	(Opm_Campo).l
	beq.s	+
	lea	(OpcT_Aj_Menu).l, a0
+
	moveq	#25, d1
	move.w	#OpcA_Fraco, d2
	bsr.w	Opc_Centro
OpcLi_Desenha:
	movea.l	(Opm_Tab).l, a1
	addq.l	#6, a1
	moveq	#10, d1
	bsr.w	Opc_ListaSobe
	moveq	#0, d5
-
	movea.l	(a1)+, a0
	move.w	#OpcA_Normal, d2
	cmp.b	(Opm_Linha).l, d5
	bne.s	+
	move.w	#OpcA_Escolhido, d2
+
	moveq	#10, d0
	moveq	#20, d3
	bsr.w	Opc_Faixa
	moveq	#12, d0
	bsr.w	Opc_TextoPar
	addq.w	#2, d1
	addq.w	#1, d5
	cmp.b	(Opm_N).l, d5
	bls.s	-
OpcLi_Laco:
	bsr.w	Opc_Quadro
	bsr.s	Opc_SobeDesce
	bne.s	OpcLi_Desenha
	btst	#4, d0
	bne.s	OpcLi_Volta
	btst	#7, d0
	beq.s	+
	tst.b	(Opm_Campo).l
	bne.s	OpcLi_Volta
	bra.s	OpcLi_Escolhe
+
	andi.b	#$60, d0
	beq.s	OpcLi_Laco
OpcLi_Escolhe:
	bsr.w	Opc_SomEscolhe
	moveq	#0, d0
	move.b	(Opm_Linha).l, d0
	rts
OpcLi_Volta:
	moveq	#-1, d0
	rts

; cima/baixo em Opm_Linha, de 0 a Opm_N -> Z = nada mudou. d0 preservado.
Opc_ListaSobe:				; lista de 8 linhas comeca duas acima, para caber a ajuda
	cmpi.b	#7, (Opm_N).l
	bcs.s	+
	subq.w	#2, d1
+
	rts
Opc_SobeDesce:
	move.b	(Opm_Linha).l, d1
	btst	#0, d0
	beq.s	+
	subq.b	#1, d1
	bpl.s	+
	move.b	(Opm_N).l, d1
+
	btst	#1, d0
	beq.s	+
	addq.b	#1, d1
	cmp.b	(Opm_N).l, d1
	bls.s	+
	moveq	#0, d1
+
	cmp.b	(Opm_Linha).l, d1
	beq.s	+
	move.b	d1, (Opm_Linha).l
	bsr.w	Opc_SomMove
	moveq	#1, d1
+
	rts

; =================================================================
; START no campo
; =================================================================
Plus_MenuCampo:
	move.b	#1, (Opm_Campo).l
	bsr.w	Opc_Abre
	moveq	#0, d0
OpcMC_Raiz:
	lea	(OpcL_Campo).l, a0
	bsr.w	Opc_Lista
	tst.w	d0
	beq.s	OpcMC_Salva
	bmi.s	OpcMC_Fim
	cmpi.w	#1, d0
	bne.s	+
	bsr.w	Opc_TelaOpcoes
	moveq	#1, d0
	bra.s	OpcMC_Raiz
+
	cmpi.w	#7, d0
	bcc.s	OpcMC_Fim
	move.w	d0, -(sp)		; diário, mapa, curar, combinações
	subq.w	#2, d0
	jsr	(PlusC_Menu).l
	tst.w	d0
	movem.w	(sp)+, d0		; não mexe nos sinais
	beq.s	OpcMC_Raiz
	bra.s	OpcMC_Solta		; o mapa já devolveu a tela ao campo
OpcMC_Salva:
	moveq	#2, d0
	bsr.w	Opc_TelaSlots
	tst.w	d0
	bpl.s	OpcMC_Fim		; gravou: volta ao jogo
	moveq	#0, d0
	bra.s	OpcMC_Raiz
OpcMC_Fim:
	bsr.w	Opc_Fecha
OpcMC_Solta:
	moveq	#0, d0
	move.l	d0, (Window_Option_Index).w
	move.w	d0, (Game_Mode_Routine).w
	move.b	d0, (Field_Input_Buffer).w
	jmp	(VInt_Prepare).l

; =================================================================
; Título, depois do START
; =================================================================
Plus_MenuTitulo:
	move.w	#MapID_PiataAcademy, (Field_Map_Index).w
	clr.w	(Button_Mappings_Index).w
	jsr	(Sv_Prepara).l
	clr.b	(Opm_Campo).l
	bsr.w	Opc_Abre
	jsr	(Plus_UltimoSlot).l	; com save, o cursor começa em Continuar
	spl	d0
	not.b	d0
	andi.w	#1, d0
OpcMI_Raiz:
	move.w	d0, -(sp)
	subq.l	#4, sp
	movea.l	sp, a1
	moveq	#$18, d0
	moveq	#1, d1
	jsr	(Sram_Le).l
	move.b	2(a1), d1		; jogo terminado: libera o teste de som
	addq.l	#4, sp
	move.w	(sp)+, d0
	lea	(OpcL_Titulo).l, a0
	cmpi.b	#1, d1
	bne.s	+
	lea	(OpcL_TituloSom).l, a0
+
	bsr.w	Opc_Lista
	tst.w	d0
	bmi.s	OpcMI_Nada
	add.w	d0, d0
	move.w	OpcMI_Tab(pc,d0.w), d0
	jmp	OpcMI_Tab(pc,d0.w)
OpcMI_Nada:
	moveq	#0, d0
	move.b	(Opm_Linha).l, d0
	bra.s	OpcMI_Raiz

OpcMI_Tab:
	dc.w	OpcMI_Continua-OpcMI_Tab, OpcMI_Novo-OpcMI_Tab, OpcMI_Opcoes-OpcMI_Tab, OpcMI_Apaga-OpcMI_Tab, OpcMI_Som-OpcMI_Tab

OpcMI_Opcoes:
	bsr.w	Opc_TelaOpcoes
	moveq	#2, d0
	bra.s	OpcMI_Raiz
OpcMI_Apaga:
	moveq	#1, d0
	bsr.w	Opc_TelaSlots
	tst.w	d0
	bpl.s	OpcMI_Apaga		; apagou um: continua na tela
	moveq	#3, d0
	bra.s	OpcMI_Raiz
OpcMI_Continua:
	moveq	#0, d0
	bsr.w	Opc_TelaSlots
	tst.w	d0
	bpl.s	+
	moveq	#0, d0
	bra.s	OpcMI_Raiz
+
	move.w	d0, -(sp)
	bsr.s	OpcMI_Sai
	move.w	(sp)+, d0
	jsr	(Plus_CarregaSlot).l
	move.b	#1, (St_PlQuer).l
	jmp	(VInt_Prepare).l
OpcMI_Novo:
	bsr.s	OpcMI_Sai
	jsr	(PlusC_Zera).l
	jmp	(Title_StartOption).l
OpcMI_Som:
	bsr.w	Opc_Fecha
	jmp	(Plus_TesteDeSom).l

OpcMI_Sai:				; apaga a tela e devolve as letras do jogo à VRAM
	jsr	(PalFadeOut_ClrSpriteTbl).l
	bsr.w	Opc_DevolveTiles
	jsr	(DMAPlane_A_VInt).l
	clr.b	(Opm_Tela).l
	rts

; =================================================================
; Opções
; =================================================================
Opc_TelaOpcoes:
	move.b	#3, (Opm_Tela).l
	clr.b	(Opm_Pag).l
	clr.b	(Opm_Linha).l
OpcOp_Tudo:
	bsr.w	Opc_LimpaTudo
	lea	(OpcT_Titulo_Opc).l, a0
	moveq	#1, d1
	move.w	#OpcA_Titulo, d2
	bsr.w	Opc_Centro
	bsr.w	OpcOp_Pagina		; a1 = página
	move.w	4(a1), d5		; linhas no título
	tst.b	(Opm_Campo).l
	beq.s	+
	move.w	6(a1), d5		; linhas no campo
+
	move.b	d5, (Opm_N).l
	lea	(OpcT_Aj_Opc).l, a0
	tst.w	d5
	bne.s	+
	lea	(OpcT_Aj_Cred).l, a0
+
	moveq	#27, d1
	move.w	#OpcA_Fraco, d2
	bsr.w	Opc_Centro
	tst.b	(Opm_N).l
	bne.s	+
	lea	(OpcT_Creditos).l, a0
	moveq	#2, d0
	moveq	#6, d1
	move.w	#OpcA_Normal, d2
	bsr.w	Opc_TextoPar
	bra.s	OpcOp_Linhas
+
	moveq	#0, d0
	moveq	#21, d1
	moveq	#40, d3
	moveq	#5, d4
	move.w	#OpcA_Normal, d2
	bsr.w	Opc_Caixa
OpcOp_Linhas:
	; nomes das páginas
	lea	(OpcO_Paginas).l, a1
	moveq	#0, d5
-
	movea.l	8(a1), a0
	move.w	#OpcA_Fraco, d2
	cmp.b	(Opm_Pag).l, d5
	bne.s	+
	move.w	#OpcA_Titulo, d2
	tst.b	(Opm_Linha).l
	bne.s	+
	move.w	#OpcA_Escolhido, d2
+
	move.w	$C(a1), d0
	cmpi.b	#2, (Opc_Idioma).l
	bne.s	+
	lea	(OpcO_ColEs).l, a2
	move.b	(a2,d5.w), d0
+
	moveq	#3, d1
	bsr.w	Opc_TextoPar
	lea	$E(a1), a1
	addq.w	#1, d5
	cmpi.w	#6, d5
	bne.s	-
	; opções da página
	bsr.w	OpcOp_Pagina
	movea.l	(a1), a2
	moveq	#1, d5
	moveq	#5, d1
OpcOp_Cada:
	cmp.b	(Opm_N).l, d5
	bhi.w	OpcOp_Laco
	move.w	#OpcA_Normal, d2
	cmp.b	(Opm_Linha).l, d5
	bne.s	+
	move.w	#OpcA_Escolhido, d2
+
	moveq	#1, d0
	moveq	#39, d3
	bsr.w	Opc_Faixa
	movea.l	(a2), a0
	bsr.w	Opc_TextoPar
	bsr.w	OpcOp_Valor		; d3 = índice do valor
	movea.l	8(a2), a0
	add.w	d3, d3
	add.w	d3, d3
	movea.l	(a0,d3.w), a0
	moveq	#24, d0
	bsr.w	Opc_TextoPar
	cmp.b	(Opm_Linha).l, d5
	bne.s	+
	moveq	#22, d0
	moveq	#1, d3
	move.w	d2, -(sp)
	addi.w	#OpcG_Esq, d2
	bsr.w	Opc_Faixa
	moveq	#39, d0
	addi.w	#OpcG_Dir-OpcG_Esq, d2
	bsr.w	Opc_Faixa
	move.w	(sp)+, d2
	; descrição
	movem.l	d1, -(sp)
	bsr.w	OpcOp_LimpaDesc
	movea.l	4(a2), a0
	moveq	#1, d0
	moveq	#22, d1
	move.w	#OpcA_Normal, d2
	bsr.w	Opc_TextoPar
	movem.l	(sp)+, d1
+
	lea	$12(a2), a2
	addq.w	#2, d1
	addq.w	#1, d5
	bra.w	OpcOp_Cada

OpcOp_Laco:
	tst.b	(Opm_Linha).l
	bne.s	+
	tst.b	(Opm_N).l
	beq.s	+
	bsr.w	OpcOp_LimpaDesc
+
-
	bsr.w	Opc_Quadro
	bsr.w	Opc_SobeDesce
	bne.w	OpcOp_Linhas
	move.b	d0, d1
	andi.b	#$90, d1
	bne.s	OpcOp_Sai
	btst	#6, d0
	bne.s	OpcOp_Prox
	tst.b	(Opc_Controle).l	; Xbox: os ombros trocam de aba (RB = Z, LB = Y)
	bne.s	+
	btst	#0, (Plus_Pad6_Novo).l
	bne.s	OpcOp_Prox
	btst	#1, (Plus_Pad6_Novo).l
	bne.s	OpcOp_Ant
+
	move.b	d0, d1
	andi.b	#$2C, d1		; esquerda, direita, C
	beq.s	-
	tst.b	(Opm_Linha).l
	bne.s	OpcOp_Muda
	btst	#2, d0
	beq.s	OpcOp_Prox
OpcOp_Ant:
	subq.b	#1, (Opm_Pag).l
	bpl.s	OpcOp_Nova
	move.b	#5, (Opm_Pag).l
	bra.s	OpcOp_Nova
OpcOp_Prox:
	addq.b	#1, (Opm_Pag).l
	cmpi.b	#6, (Opm_Pag).l
	bcs.s	OpcOp_Nova
	clr.b	(Opm_Pag).l
OpcOp_Nova:
	clr.b	(Opm_Linha).l
	bsr.w	Opc_SomMove
	bra.w	OpcOp_Tudo
OpcOp_Sai:
	jsr	(Sv_GravaOpcoes).l
	bra.w	Opc_SomEscolhe

OpcOp_Muda:
	move.w	d0, -(sp)
	bsr.w	OpcOp_Pagina
	movea.l	(a1), a2
	moveq	#0, d0
	move.b	(Opm_Linha).l, d0
	subq.w	#1, d0
	mulu.w	#$12, d0
	adda.w	d0, a2
	bsr.w	OpcOp_Valor
	moveq	#0, d4
	move.b	$10(a2), d4		; quantos
	move.w	(sp)+, d0
	btst	#2, d0
	beq.s	+
	subq.w	#1, d3
	bpl.s	++
	move.w	d4, d3
	subq.w	#1, d3
	bra.s	++
+
	addq.w	#1, d3
	cmp.w	d4, d3
	bcs.s	+
	moveq	#0, d3
+
	moveq	#0, d0
	move.b	$11(a2), d0		; passo
	mulu.w	d0, d3
	movea.l	$C(a2), a0
	move.b	d3, (a0)
	bsr.w	Opc_SomMove
	cmpa.l	#Opc_Idioma, a0
	beq.w	OpcOp_Tudo		; idioma: redesenha tudo na outra língua
	cmpa.l	#Opc_Controle, a0		; e controle: os nomes dos botões na ajuda
	beq.w	OpcOp_Tudo
	bra.w	OpcOp_Linhas

OpcOp_LimpaDesc:
	movem.l	d0-d4, -(sp)
	moveq	#1, d0
	moveq	#22, d1
	moveq	#38, d3
	move.w	#OpcA_Normal, d2
	bsr.w	Opc_Faixa
	addq.w	#1, d1
	bsr.w	Opc_Faixa
	addq.w	#1, d1
	bsr.w	Opc_Faixa
	movem.l	(sp)+, d0-d4
	rts

OpcOp_Pagina:				; -> a1 = página atual
	moveq	#0, d0
	move.b	(Opm_Pag).l, d0
	mulu.w	#$E, d0
	lea	(OpcO_Paginas).l, a1
	adda.w	d0, a1
	rts

OpcOp_Valor:				; a2 = opção -> d3 = índice do valor
	move.l	d0, -(sp)
	movea.l	$C(a2), a0
	moveq	#0, d3
	move.b	(a0), d3
	moveq	#0, d0
	move.b	$11(a2), d0
	divu.w	d0, d3
	andi.l	#$FFFF, d3
	move.b	$10(a2), d0
	cmp.w	d0, d3
	bcs.s	+
	moveq	#0, d3
+
	move.l	(sp)+, d0
	rts

; =================================================================
; Slots: d0 = 0 continuar, 1 apagar, 2 gravar -> d0 = slot (já apagado ou gravado) ou -1
; =================================================================
Opc_TelaSlots:
	move.b	d0, (Opm_Modo).l
	move.b	#4, (Opm_Tela).l
	bsr.w	OpcSl_Resumos
	moveq	#Sv_Slots-1, d0
	cmpi.b	#2, (Opm_Modo).l
	bne.s	+
	moveq	#Sv_Slots-2, d0		; o automático não se grava à mão
+
	move.b	d0, (Opm_N).l
	move.b	(Sv_Slot).l, d1
	tst.b	(Opm_Campo).l
	bne.s	+
	jsr	(Plus_UltimoSlot).l
	bmi.s	++
	move.b	d0, d1
+
	cmp.b	(Opm_N).l, d1
	bls.s	++
+
	moveq	#0, d1
+
	move.b	d1, (Opm_Linha).l
OpcSl_Tudo:
	bsr.w	Opc_LimpaTudo
	moveq	#0, d0
	move.b	(Opm_Modo).l, d0
	add.w	d0, d0
	add.w	d0, d0
	lea	(OpcL_TitSlots).l, a0
	movea.l	(a0,d0.w), a0
	moveq	#1, d1
	move.w	#OpcA_Titulo, d2
	bsr.w	Opc_Centro
OpcSl_Linhas:
	bsr.w	OpcSl_Desenha
	moveq	#25, d1
	moveq	#2, d4
	bsr.w	Opc_LimpaLinhas
	lea	(OpcT_Aj_Menu).l, a0
	moveq	#26, d1
	move.w	#OpcA_Fraco, d2
	bsr.w	Opc_Centro
OpcSl_Laco:
	bsr.w	Opc_Quadro
	bsr.w	Opc_SobeDesce
	beq.s	+
	bsr.w	OpcSl_Desenha
	bra.s	OpcSl_Laco
+
	btst	#4, d0
	bne.s	OpcSl_Volta
	andi.b	#$E0, d0
	beq.s	OpcSl_Laco
	bsr.w	OpcSl_Resumo		; a2 = resumo do escolhido
	cmpi.b	#2, (Opm_Modo).l
	beq.s	OpcSl_Grava
	tst.b	(a2)
	beq.s	OpcSl_Laco		; vazio
	bsr.w	Opc_SomEscolhe
	tst.b	(Opm_Modo).l
	beq.s	OpcSl_Pronto
	lea	(OpcT_Q_Apaga).l, a0
	bsr.w	Opc_SimNao
	beq.s	OpcSl_Linhas
	bsr.s	OpcSl_Escolhido
	jsr	(Plus_ApagaSlot).l
	move.b	#SFXID_EnemyKilled, (Sound_Index&$FFFFFF).l
OpcSl_Pronto:
OpcSl_Escolhido:
	moveq	#0, d0
	move.b	(Opm_Linha).l, d0
	rts
OpcSl_Volta:
	moveq	#-1, d0
	rts
OpcSl_Grava:
	bsr.w	Opc_SomEscolhe
	tst.b	(a2)
	beq.s	+
	lea	(OpcT_Q_Grava).l, a0
	bsr.w	Opc_SimNao
	beq.w	OpcSl_Linhas
+
	bsr.s	OpcSl_Escolhido
	jsr	(Plus_GravaSlot).l
	move.w	d0, -(sp)
	bsr.w	OpcSl_Resumos
	bsr.w	OpcSl_Desenha
	lea	(OpcT_M_Grava).l, a0
	tst.w	(sp)
	beq.s	+
	lea	(OpcT_M_Falha).l, a0
+
	moveq	#25, d1
	moveq	#2, d4
	bsr.w	Opc_LimpaLinhas
	moveq	#26, d1
	move.w	#OpcA_Titulo, d2
	bsr.w	Opc_Centro
	moveq	#90, d5
-
	bsr.w	Opc_Quadro
	andi.b	#$F0, d0
	bne.s	+
	dbf	d5, -
	tst.w	(sp)			; a falha fica até apertar um botão
	bne.s	-
+
	tst.w	(sp)+
	beq.s	OpcSl_Escolhido
	bra.w	OpcSl_Linhas

OpcSl_Resumo:				; -> a2 = resumo da linha do cursor
	moveq	#0, d1
	move.b	(Opm_Linha).l, d1
OpcSl_ResumoN:
	lsl.w	#5, d1
	lea	(OpcG_Resumo).l, a2
	adda.w	d1, a2
	rts

; Resumo ($20): 0 vale, 1 mundo, 2 mapa, 4 mapa de onde veio, 6 grupo (5 e fim), $C nível, $E dinheiro (long), $12 lugar+1
OpcSl_Resumos:
	moveq	#0, d7
OpcRe_Laco:
	move.w	d7, d1
	bsr.s	OpcSl_ResumoN
	movea.l	a2, a0
	moveq	#7, d1
-
	clr.l	(a0)+
	dbf	d1, -
	move.w	d7, d0
	jsr	(Sv_Confere).l
	bne.w	OpcRe_Prox
	move.b	#1, (a2)
	tst.b	(Sv_FichaOk).l
	beq.s	+
	move.b	(Sv_Ficha+$A).l, $12(a2)
+
	move.w	d7, d0
	jsr	(Sv_Endereco).l
	move.w	d0, d6
	lea	-$40(sp), sp		; $300-$33F do slot = $FFFFF400-$F43F
	movea.l	sp, a1
	addi.w	#World_Index-Event_Flags, d0
	moveq	#$10, d1
	jsr	(Sram_Le).l
	move.b	(a1), 1(a2)
	move.w	Saved_Field_Map_Index-World_Index(a1), 2(a2)
	move.w	Saved_Field_Map_Index_2-World_Index(a1), 4(a2)
	move.l	Current_Party_Slots-World_Index(a1), 6(a2)
	move.b	Current_Party_Slot_5-World_Index(a1), $A(a2)
	st	$B(a2)
	move.l	Current_Money-World_Index(a1), $E(a2)
	moveq	#0, d0
	move.b	6(a2), d0		; nível do primeiro do grupo
	cmpi.w	#$A, d0
	bls.s	+
	moveq	#0, d0
+
	lsl.w	#7, d0
	addi.w	#Character_Stats-Event_Flags+level, d0
	add.w	d6, d0
	moveq	#1, d1
	jsr	(Sram_Le).l
	move.w	(a1), $C(a2)
	lea	$40(sp), sp
OpcRe_Prox:
	addq.w	#1, d7
	cmpi.w	#Sv_Slots, d7
	bne.w	OpcRe_Laco
	rts

OpcSl_Desenha:
	moveq	#0, d7
OpcDe_Laco:
	move.w	d7, d1
	bsr.w	OpcSl_ResumoN
	move.w	d7, d1			; linha = 3 + 3*slot
	add.w	d1, d1
	add.w	d7, d1
	addq.w	#3, d1
	move.w	#OpcA_Normal, d2
	cmp.b	(Opm_Linha).l, d7
	bne.s	+
	move.w	#OpcA_Escolhido, d2
+
	moveq	#0, d0
	moveq	#40, d3
	bsr.w	Opc_Faixa
	addq.w	#1, d1
	bsr.w	Opc_Faixa
	subq.w	#1, d1
	cmpi.w	#Sv_SlotAuto, d7
	bne.s	+
	lea	(OpcT_Auto).l, a0	; "Automático" na segunda linha quando vazio, senão um A
	move.w	d2, -(sp)
	addq.w	#1, d2
	moveq	#2, d0
	moveq	#1, d3
	bsr.w	Opc_Faixa
	move.w	(sp)+, d2
	bra.s	++
+
	moveq	#0, d3
	move.w	d7, d3
	addq.w	#1, d3
	moveq	#2, d0
	bsr.w	Opc_Numero
+
	moveq	#5, d0
	tst.b	(a2)
	bne.s	OpcDe_Cheio
	lea	(OpcT_Vazio).l, a0
	bsr.w	Opc_TextoPar
	bra.w	OpcDe_Prox
OpcDe_Cheio:
	bsr.w	OpcSl_Lugar		; a0 = nome do lugar
	bsr.w	Opc_TextoPar
	move.l	$E(a2), d3
	moveq	#33, d0
	bsr.w	Opc_Numero
	lea	(OpcX_Mst).l, a0
	moveq	#35, d0
	bsr.w	Opc_Texto
	addq.w	#1, d1
	lea	6(a2), a1
	moveq	#5, d0
-
	moveq	#0, d3
	move.b	(a1)+, d3
	cmpi.b	#$A, d3
	bhi.s	+
	add.w	d3, d3
	add.w	d3, d3
	lea	(OpcL_Nomes).l, a0
	movea.l	(a0,d3.w), a0
	bsr.w	Opc_TextoPar
	addq.w	#5, d0
	cmpi.w	#30, d0
	bne.s	-
+
	lea	(OpcT_Nivel).l, a0
	moveq	#33, d0
	bsr.w	Opc_TextoPar
	moveq	#0, d3
	move.w	$C(a2), d3
	moveq	#37, d0
	bsr.w	Opc_Numero
OpcDe_Prox:
	cmpi.w	#Sv_SlotAuto, d7	; o automático leva o nome dele na linha de baixo do espaço 6 (vazia)
	bne.s	+
	lea	(OpcT_Auto).l, a0
	move.w	d7, d1
	add.w	d1, d1
	add.w	d7, d1
	addq.w	#2, d1
	moveq	#5, d0
	move.w	#OpcA_Fraco, d2
	bsr.w	Opc_TextoPar
+
	addq.w	#1, d7
	cmp.b	(Opm_N).l, d7
	bls.w	OpcDe_Laco
	rts

; a2 = resumo -> a0 = par com o nome do lugar. Mapas do mundo: nome do mundo; senão a ficha; senão a tabela do jogo; senão o mundo.
OpcSl_Lugar:
	movem.l	d0-d2, -(sp)
	cmpi.w	#MapID_Rykros, 2(a2)
	bls.s	OpcLu_Mundo
	moveq	#0, d0
	move.b	$12(a2), d0
	bne.s	OpcLu_Nome
	lea	(Plus_TabLugares).l, a0
-
	move.w	(a0), d1
	cmpi.w	#$FFFF, d1
	beq.s	OpcLu_Mundo
	cmp.w	2(a2), d1
	bne.s	+
	move.w	2(a0), d1
	cmp.w	4(a2), d1
	beq.s	OpcLu_Achou
+
	addq.l	#6, a0
	bra.s	-
OpcLu_Achou:
	move.b	4(a0), d0
	addq.w	#1, d0
OpcLu_Nome:
	subq.w	#1, d0
	cmpi.w	#54, d0
	bcc.s	OpcLu_Mundo
	lea	(OpcL_Lugares).l, a0
	bra.s	OpcLu_Pega
OpcLu_Mundo:
	moveq	#0, d0
	move.b	1(a2), d0
	cmpi.w	#6, d0
	bcs.s	+
	moveq	#0, d0
+
	lea	(OpcL_Mundos).l, a0
OpcLu_Pega:
	add.w	d0, d0
	add.w	d0, d0
	movea.l	(a0,d0.w), a0
	movem.l	(sp)+, d0-d2
	rts

; a0 = pergunta -> d0 = 1 sim, 0 não (e Z)
Opc_SimNao:
	moveq	#25, d1
	moveq	#2, d4
	bsr.w	Opc_LimpaLinhas
	moveq	#2, d0
	moveq	#26, d1
	move.w	#OpcA_Titulo, d2
	bsr.w	Opc_TextoPar
	clr.b	(Opm_Resp).l
-
	move.w	#OpcA_Escolhido, d2
	move.w	#OpcA_Fraco, d3
	tst.b	(Opm_Resp).l
	beq.s	+
	exg	d2, d3
+
	moveq	#26, d1
	moveq	#30, d0
	lea	(OpcT_Nao).l, a0
	bsr.w	Opc_TextoPar
	moveq	#35, d0
	move.w	d3, d2
	lea	(OpcT_Sim).l, a0
	bsr.w	Opc_TextoPar
	bsr.w	Opc_Quadro
	move.b	d0, d1
	andi.b	#$F, d1
	beq.s	+
	eori.b	#1, (Opm_Resp).l
	bsr.w	Opc_SomMove
	bra.s	-
+
	btst	#4, d0
	bne.s	+
	andi.b	#$E0, d0
	beq.s	-
	bsr.w	Opc_SomEscolhe
	moveq	#0, d0
	move.b	(Opm_Resp).l, d0
	rts
+
	moveq	#0, d0
	rts

; =================================================================
; Tela de idioma, antes do SEGA, só quando a SRAM não tem idioma
; =================================================================
Opc_TelaIdioma:
	movem.l	d0-a4, -(sp)
	move.b	#1, (Opm_Tela).l
	jsr	(ClearPlanes_A_B_Buf).l
	jsr	(DMAPlanes_VInt).l
	lea	(Palette_Table_Buffer).w, a0
	moveq	#$1F, d7
	trap	#0
	move.l	#OpcD_Eua>>1, d0
	move.w	#OpcV_Eua<<5, d1
	move.w	#70*16, d2
	jsr	(QueueDMACommands).l
	move.l	#OpcD_Brasil>>1, d0
	move.w	#OpcV_Brasil<<5, d1
	jsr	(QueueDMACommands).l
	move.l	#OpcD_Mexico>>1, d0
	move.w	#OpcV_Mexico<<5, d1
	jsr	(QueueDMACommands).l
	jsr	(VInt_Prepare).l
	bsr.w	Opc_Veste
	lea	(OpcP_Bandeiras).l, a0
	lea	(Palette_Line_3).w, a1
	moveq	#$1F, d7
	trap	#1
	lea	(OpcT_Id_1).l, a0
	moveq	#3, d1
	move.w	#OpcA_Normal, d2
	bsr.w	Opc_Centro
	lea	(OpcT_Id_2).l, a0
	moveq	#5, d1
	bsr.w	Opc_Centro
	lea	(OpcT_Id_5).l, a0
	moveq	#7, d1
	bsr.w	Opc_Centro
	lea	(OpcT_Id_3).l, a0
	moveq	#21, d1
	bsr.w	Opc_Centro
	lea	(OpcT_Id_4).l, a0
	moveq	#23, d1
	bsr.w	Opc_Centro
	lea	(OpcT_Id_6).l, a0
	moveq	#25, d1
	bsr.w	Opc_Centro
	moveq	#2, d0
	move.w	#$C000|OpcV_Eua, d2
	bsr.w	OpcId_Bandeira
	moveq	#15, d0
	move.w	#$E000|OpcV_Brasil, d2
	bsr.w	OpcId_Bandeira
	moveq	#28, d0
	move.w	#$C000|OpcV_Mexico, d2
	bsr.w	OpcId_Bandeira
	bsr.w	OpcId_Cursor
	jsr	(Pal_FadeIn).l
-
	bsr.w	Opc_Quadro
	move.b	d0, d1
	andi.b	#$C, d1
	beq.s	OpcId_Confirma
	move.b	(Opc_Idioma).l, d2	; English, Português, Español
	btst	#2, d1
	bne.s	+
	addq.b	#1, d2			; direita
	cmpi.b	#2, d2
	bhi.s	-
	bra.s	++
+
	subq.b	#1, d2			; esquerda
	bmi.s	-
+
	move.b	d2, (Opc_Idioma).l
	bsr.w	Opc_SomMove
	bsr.s	OpcId_Cursor
	bra.s	-
OpcId_Confirma:
	andi.b	#$F0, d0
	beq.s	-
	bsr.w	Opc_SomEscolhe
	jsr	(PalFadeOut_ClrSpriteTbl).l
	clr.b	(Opm_Tela).l
	clr.w	(Joypad_Held).w
	movem.l	(sp)+, d0-a4
	rts

OpcId_Bandeira:				; d0 = coluna, d2 = primeiro tile; 10x7, linhas 10 a 16
	moveq	#10, d1
	moveq	#6, d4
-
	move	sr, -(sp)
	ori	#$700, sr
	bsr.w	Opc_Vai
	moveq	#9, d3
-
	move.w	d2, (VDP_Data_Port).l
	addq.w	#1, d2
	dbf	d3, -
	move	(sp)+, sr
	addq.w	#1, d1
	dbf	d4, --
	rts

OpcId_Cursor:
	moveq	#0, d5
-
	moveq	#1, d0
	lea	(OpcT_Id_En).l, a0
	tst.w	d5
	beq.s	+
	moveq	#14, d0
	lea	(OpcT_Id_Pt).l, a0
	cmpi.w	#1, d5
	beq.s	+
	moveq	#27, d0
	lea	(OpcT_Id_Es).l, a0
+
	move.w	#OpcA_Normal, d2
	cmp.b	(Opc_Idioma).l, d5
	bne.s	+
	move.w	#OpcA_Escolhido, d2
+
	moveq	#9, d1
	moveq	#12, d3
	moveq	#9, d4
	bsr.w	Opc_Caixa
	moveq	#18, d1
	bsr.w	Opc_Faixa
	addq.w	#2, d0
	bsr.w	Opc_TextoPar
	addq.w	#1, d5
	cmpi.w	#3, d5
	bne.s	-
	rts

; =================================================================
; Dados
; =================================================================
OpcP_Cores:				; 1 fundo, 2 e 3 moldura, 14 sombra, 15 letra
	dc.w	$0400, $0400, $0EA8, $0842, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, $0200, $0EEE
	dc.w	$0400, $0A40, $00EE, $008C, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, $0400, $08EE
	dc.w	$0400, $0400, $0EA8, $0842, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, $0200, $0EE6
	dc.w	$0400, $0400, $0EA8, $0842, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, $0200, $0C86
OpcP_Bandeiras:
	dc.w	0, $022C, $0EEE, $0622, 0, $0460, $0248, $0024, $00AC, 0, 0, 0, 0, 0, 0, 0	; EUA (1 a 3) e México (1, 2, 5 a 8)
	dc.w	0, $0482, $00CE, $0820, $0EEE, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0

OpcL_Campo:
	dc.w	7
	dc.l	OpcT_Titulo_Campo, OpcT_It_Salva, OpcT_It_Opc, CpT_It_Diario, CpT_It_Mapa, CpT_It_Curar, CpT_It_CurarIt, CpT_It_Combos, OpcT_It_Volta
OpcL_Titulo:
	dc.w	3
	dc.l	OpcT_Titulo_Ini, OpcT_It_Cont, OpcT_It_Novo, OpcT_It_Opc, OpcT_It_Apaga
OpcL_TituloSom:
	dc.w	4
	dc.l	OpcT_Titulo_Ini, OpcT_It_Cont, OpcT_It_Novo, OpcT_It_Opc, OpcT_It_Apaga, OpcT_It_Som
OpcL_TitSlots:
	dc.l	OpcT_Titulo_Cont, OpcT_Titulo_Apaga, OpcT_Titulo_Salva

; página: opções.l, linhas no título.w, linhas no campo.w, nome.l, coluna.w
OpcO_ColEs:	dc.b	0, 6, 12, 19, 26, 33	; as abas em espanhol são mais largas
OpcO_Paginas:
	dc.l	OpcO_Jogo
	dc.w	5, 8
	dc.l	OpcT_Pg_Jogo
	dc.w	0
	dc.l	OpcO_Batalha
	dc.w	6, 6
	dc.l	OpcT_Pg_Bat
	dc.w	5
	dc.l	OpcO_Imagem
	dc.w	8, 8
	dc.l	OpcT_Pg_Img
	dc.w	12
	dc.l	OpcO_Som
	dc.w	4, 4
	dc.l	OpcT_Pg_Som
	dc.w	19
	dc.l	OpcO_Trapacas
	dc.w	4, 4
	dc.l	OpcT_Pg_Tra
	dc.w	25
	dc.l	OpcO_Trapacas
	dc.w	0, 0
	dc.l	OpcT_Pg_Cre
	dc.w	33

; opção: nome.l, descrição.l, valores.l, endereço.l, quantos.b, passo.b
OpcO_Jogo:
	dc.l	OpcT_O_Idioma, OpcT_D_Idioma, OpcW_Idioma, Opc_Idioma
	dc.b	3, 1
	dc.l	OpcT_O_Controle, OpcT_D_Controle, OpcW_Controle, Opc_Controle
	dc.b	3, 1
	dc.l	OpcT_O_Andar, OpcT_D_Andar, OpcW_Andar, Opc_Andar
	dc.b	2, 1
	dc.l	OpcT_O_Diagonal, OpcT_D_Diagonal, OpcW_NaoSim, Opc_Diagonal
	dc.b	2, 1
	dc.l	OpcT_O_Autosave, OpcT_D_Autosave, OpcW_NaoSim, Opc_Autosave
	dc.b	2, 1
	dc.l	OpcT_O_VelMsg, OpcT_D_VelMsg, OpcW_Vel, Message_Speed+1
	dc.b	5, 1
	dc.l	OpcT_O_VelBat, OpcT_D_VelBat, OpcW_Vel, Battle_Speed+1
	dc.b	5, 1
	dc.l	OpcT_O_Botoes, OpcT_D_Botoes, OpcW_Botoes, Button_Mappings_Index+1
	dc.b	6, 2
OpcO_Batalha:
	dc.l	OpcT_O_XP, OpcT_D_XP, OpcW_Vezes, Opc_XP
	dc.b	3, 1
	dc.l	OpcT_O_Dinheiro, OpcT_D_Dinheiro, OpcW_Vezes, Opc_Dinheiro
	dc.b	3, 1
	dc.l	OpcT_O_Batalhas, OpcT_D_Batalhas, OpcW_Batalhas, Opc_Batalhas
	dc.b	3, 1
	dc.l	OpcT_O_Eficacia, OpcT_D_Eficacia, OpcW_NaoSim, Opc_Eficacia
	dc.b	2, 1
	dc.l	OpcT_O_ItemTP, OpcT_D_ItemTP, OpcW_NaoSim, Opc_ItemTP
	dc.b	2, 1
	dc.l	OpcT_O_TPRegen, OpcT_D_TPRegen, OpcW_Regen, Opc_TPRegen
	dc.b	4, 1
OpcO_Imagem:
	dc.l	OpcT_O_Zoom, OpcT_D_Zoom, OpcW_NaoSim, Opc_Zoom
	dc.b	2, 1
	dc.l	OpcT_O_Efeitos, OpcT_D_Efeitos, OpcW_Efeitos, Opc_Efeitos
	dc.b	3, 1
	dc.l	OpcT_O_Cor, OpcT_D_Cor, OpcW_Cor, Opc_Cor
	dc.b	3, 1
	dc.l	OpcT_O_Transicao, OpcT_D_Transicao, OpcW_Transicao, Opc_Transicao
	dc.b	5, 1
	dc.l	OpcT_O_Clima, OpcT_D_Clima, OpcW_NaoSim, Opc_Clima
	dc.b	2, 1
	dc.l	OpcT_O_Claroes, OpcT_D_Claroes, OpcW_Claroes, Opc_Claroes
	dc.b	2, 1
	dc.l	OpcT_O_Agua, OpcT_D_Agua, OpcW_NaoSim, Opc_Agua
	dc.b	2, 1
	dc.l	OpcT_O_Planeta, OpcT_D_Planeta, OpcW_NaoSim, Opc_Planeta
	dc.b	2, 1
OpcO_Som:
	dc.l	OpcT_O_Som, OpcT_D_Som, OpcW_Som, Opc_Som
	dc.b	3, 1
	dc.l	OpcT_O_Gritos, OpcT_D_Gritos, OpcW_NaoSim, Opc_Gritos
	dc.b	2, 1
	dc.l	OpcT_O_Ambiente, OpcT_D_Ambiente, OpcW_NaoSim, Opc_Ambiente
	dc.b	2, 1
	dc.l	OpcT_O_Vibra, OpcT_D_Vibra, OpcW_NaoSim, Opc_Vibra
	dc.b	2, 1
OpcO_Trapacas:
	dc.l	OpcT_O_HP, OpcT_D_HP, OpcW_NaoSim, Opc_HP
	dc.b	2, 1
	dc.l	OpcT_O_TP, OpcT_D_TP, OpcW_NaoSim, Opc_TP
	dc.b	2, 1
	dc.l	OpcT_O_Inimigo1, OpcT_D_Inimigo1, OpcW_NaoSim, Opc_Inimigo1
	dc.b	2, 1
	dc.l	OpcT_O_Rico, OpcT_D_Rico, OpcW_NaoSim, Opc_Rico
	dc.b	2, 1

OpcW_Idioma:	dc.l	OpcT_V_En, OpcT_V_Pt, OpcT_V_Es
OpcW_Controle:	dc.l	OpcT_V_Xb, OpcT_V_3b, OpcT_V_6b
OpcW_Andar:	dc.l	OpcT_V_Orig, OpcT_V_Rapido
OpcW_NaoSim:	dc.l	OpcT_V_Nao, OpcT_V_Sim
OpcW_Efeitos:	dc.l	OpcT_V_Nao, OpcT_V_Sutil, OpcT_V_Forte
OpcW_Transicao:	dc.l	OpcT_V_Orig, OpcT_V_T1, OpcT_V_T2, OpcT_V_T3, OpcT_V_T4
OpcW_Cor:	dc.l	OpcT_V_Orig, OpcT_V_Vivas, OpcT_V_Vivas2
OpcW_Som:	dc.l	OpcT_V_Orig, OpcT_V_Limpo, OpcT_V_Rem
OpcW_Claroes:	dc.l	OpcT_V_Suave, OpcT_V_Orig2
OpcW_Vezes:	dc.l	OpcT_V_1x, OpcT_V_2x, OpcT_V_4x
OpcW_Batalhas:	dc.l	OpcT_V_Normal, OpcT_V_Metade, OpcT_V_Nenhuma
OpcW_Regen:	dc.l	OpcT_V_Desl, OpcT_V_P1, OpcT_V_P2, OpcT_V_P5
OpcW_Vel:	dc.l	OpcT_V_1, OpcT_V_2, OpcT_V_3, OpcT_V_4, OpcT_V_5
OpcW_Botoes:	dc.l	OpcT_V_B1, OpcT_V_B2, OpcT_V_B3, OpcT_V_B4, OpcT_V_B5, OpcT_V_B6

OpcL_Nomes:
	dc.l	OpcT_Nome0, OpcT_Nome1, OpcT_Nome2, OpcT_Nome3, OpcT_Nome4, OpcT_Nome5
	dc.l	OpcT_Nome6, OpcT_Nome7, OpcT_Nome8, OpcT_Nome9, OpcT_Nome10
OpcL_Mundos:
	dc.l	OpcT_Mundo0, OpcT_Mundo1, OpcT_Mundo2, OpcT_Mundo3, OpcT_Mundo4, OpcT_Mundo5
OpcL_Lugares:				; os 54 seguem juntos em opc_textos.asm, 12 bytes cada
OpcLu_N	:= 0
	rept	54
	dc.l	OpcT_Lugar0+12*OpcLu_N
OpcLu_N	:= OpcLu_N+1
	endm

	include	"plus/opc_charset.asm"
OpcX_Mst:
	dc.b	"MST", $FF
	charset
	even
	include	"plus/opc_textos.asm"

	align	$4000			; DMA não atravessa 128 KB: a arte tem menos de $4000 bytes
OpcD_Fonte:	binclude	"plus/opc_fonte.bin"
OpcD_Plus:	binclude	"plus/opc_plus.bin"
OpcD_Eua:	binclude	"plus/opc_eua.bin"
OpcD_Brasil:	binclude	"plus/opc_brasil.bin"
OpcD_Mexico:	binclude	"plus/opc_mexico.bin"
OpcD_Vazada:	binclude	"plus/opc_fonte_vazada.bin"
OpcD_Fim:
	if (OpcD_Fonte>>17)<>((OpcD_Fim-1)>>17)
	fatal	"arte das telas do Plus atravessa 128 KB"
	endif
