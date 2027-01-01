; Phantasy Star IV Plus no núcleo Genesis Plus GX Steve (nucleo-steve/INTERFACE.md).
;
; A imagem é uma lista de comandos montada em PlusW_EsperaVInt (St_Monta: a lógica do quadro acabou) e entregue no V-int, junto com
; o DMA (St_Entrega): lista e VRAM trocam no mesmo quadro. V-int atrasado mantém a lista anterior.
; Os efeitos só LEEM o estado do jogo. O que eles guardam fica na RAM extra. Fora daqui só existem as chamadas às rotinas St_*.

; comando de desenho parado: St_C código,opções,mistura,alfa  + o corpo em dc
St_C macro cod,fl,mist,alfa
	dc.b	cod, fl, mist, alfa
	endm
; copia o comando parado para a lista; depois, campos em -32+n(a3)
StCmd macro tab
	lea	(tab).l, a0
	bsr.w	St_Cmd
	endm

; ------------------------------------------------------------------------------
; Boot, com a RAM zerada, SR em $2700. Sem o núcleo: aviso e fim. -> PlusW_Wide = 1 se a tela larga foi aceita.
; ------------------------------------------------------------------------------
St_Boot:
	cmpi.l	#$53544556, (STEVE).l	; 'STEV'
	bne.w	St_Aviso
	move.w	#400, (SV_LARG).l
	move.w	(SV_LARG).l, d0
	cmpi.w	#400, d0
	seq	d0
	neg.b	d0
	move.b	d0, (PlusW_Wide).l
	move.w	#32, (SV_MARGEM).l
	clr.w	(SV_CTRL).l
	rts

St_Aviso:
	lea	($C00004).l, a1
	lea	($C00000).l, a2
	tst.w	(a1)
	lea	.regs(pc), a0
	moveq	#18, d1
	move.w	#$8000, d0
.reg:
	move.b	(a0)+, d0
	move.w	d0, (a1)
	addi.w	#$100, d0
	dbf	d1, .reg
	moveq	#0, d0
	move.l	#$40000000, (a1)	; VRAM limpa
	move.w	#$3FFF, d1
.zera:
	move.l	d0, (a2)
	dbf	d1, .zera
	move.l	#$40000010, (a1)
	moveq	#19, d1
.vs:
	move.l	d0, (a2)
	dbf	d1, .vs
	move.l	#$C0000000, (a1)
	move.l	#$00000EEE, (a2)
	move.l	#$40000000, (a1)
	lea	(St_AvisoArte).l, a0
	move.w	(a0)+, d2
	lsl.w	#3, d2
	subq.w	#1, d2
.linha:
	move.b	(a0)+, d3
	moveq	#7, d1
.ponto:
	lsl.l	#4, d0
	add.b	d3, d3
	bcc.s	.apagado
	addq.b	#1, d0
.apagado:
	dbf	d1, .ponto
	move.l	d0, (a2)
	dbf	d2, .linha
	move.l	#$40000003, d0		; plano A em $C000, 64 células por linha
	moveq	#27, d2
.lin:
	move.l	d0, (a1)
	moveq	#39, d1
.cel:
	move.w	(a0)+, (a2)
	dbf	d1, .cel
	addi.l	#$800000, d0
	dbf	d2, .lin
	move.w	#$8144, (a1)
.para:
	bra.s	.para
.regs:	; planos A $C000 e B $E000, sprites $F800, rolagem $FC00, 40 colunas, plano 64x32
	dc.b	$04, $04, $30, $3C, $07, $7C, $00, $00, $00, $00, $FF, $00, $81, $3F, $00, $02, $01, $00, $00
	even
St_AvisoArte:	binclude "plus/steve/aviso.bin"
	even

; ------------------------------------------------------------------------------
; Fim da lógica do quadro (PlusW_EsperaVInt). Preserva tudo.
; ------------------------------------------------------------------------------
St_Monta:
	movem.l	d0-a6, -(sp)
	addq.l	#1, (St_Tempo).l
	lea	(St_Lista0).l, a3
	tst.b	(St_Qual).l
	beq.s	.qual
	lea	(St_Lista1).l, a3
.qual:
	move.l	a3, -(sp)
	clr.l	(St_Amb).l
	bsr.w	St_Cena
	move.l	a3, -(sp)
	bsr.w	St_Som
	jsr	(St_VibraQuadro).l
	move.l	(sp)+, a3
	move.l	(sp)+, d0
	move.l	a3, d1
	sub.l	d0, d1
	lsr.l	#5, d1
	move.w	d1, (St_N).l
	cmp.w	(St_NMax).l, d1
	bls.s	.nmax
	move.w	d1, (St_NMax).l
.nmax:
	tst.w	d1
	sne	(St_Pronta).l
	movem.l	(sp)+, d0-a6
	rts

; V-int, junto do DMA (PlusZoom_VInt). Estraga d0.
St_Entrega:
	tst.b	(St_Pronta).l
	beq.s	.nada
	move.l	#St_Lista0, d0
	tst.b	(St_Qual).l
	beq.s	.qual
	move.l	#St_Lista1, d0
.qual:
	not.b	(St_Qual).l
	clr.b	(St_Pronta).l
	move.l	d0, (SV_LISTA).l
	move.w	(St_N).l, (SV_N).l
	move.w	d0, (SV_ENTREGA).l
	moveq	#1, d0
	cmpi.b	#1, (St_Desliga).l		; 2 = lista ligada, sem as caixas novas da batalha (testes)
	bne.s	.liga
	moveq	#0, d0
.liga:
	move.w	d0, (SV_CTRL).l
.nada:
	rts

; ------------------------------------------------------------------------------
; Escolhe o que desenhar. a3 = fim da lista.
; ------------------------------------------------------------------------------
St_Cena:
	tst.b	(St_PlOn).l
	beq.s	.semplaneta
	jmp	(St_PoePlaneta).l
.semplaneta:
	cmpi.b	#2, (St_Tr).l
	beq.w	.nada				; carregando: quem manda é o V-int
	cmpi.w	#$14, (Game_Mode_Index).w
	bne.s	.fora
	tst.b	(St_Bat).l			; ligado por St_AbreBatalha, com os inimigos no lugar
	bne.w	St_Batalha
	bra.w	.vdp
.fora:
	tst.b	(St_Bat).l
	beq.s	.semsobra
	st	(St_Fica).l
.semsobra:
	clr.b	(St_Bat).l
	tst.b	(St_Fica).l			; "tentar de novo": a tela da batalha escurece já em outro modo, e as cartas vão até o fim
	beq.s	.semcartas
	tst.w	(Game_Mode_Index).w
	bne.s	.semfica
	tst.w	(Mn_N).l
	beq.s	.semmenu
	StCmd	StC_Janelas			; a escolha fica na tela, no lugar da janela do jogo
	move.b	#1, -32+1(a3)
	StCmd	StC_Camada
	move.w	#$33F, -32+4(a3)
	jsr	(Mn_Guardado).l
	jmp	(St_Cartas).l
.semmenu:
	StCmd	StC_Vdp
	jmp	(St_Cartas).l
.semfica:
	clr.b	(St_Fica).l
.semcartas:
	cmpi.b	#1, (St_Tr).l
	beq.w	.foto
	clr.b	(St_Tr).l
.mapa:
	cmpi.w	#$C, (Game_Mode_Index).w
	beq.w	St_Campo
	bcs.w	St_Faixas			; logo, título e abertura
	bra.w	.vdp
.foto:
	bsr.s	.mapa
	bra.w	St_PoeFoto
.vdp:
	StCmd	StC_Vdp
.nada:
	rts

; Cores mais vivas nas camadas que vierem depois. d0 = 0 batalha, 4 mapa
St_Viva:
	tst.b	(Opc_Cor).l
	beq.s	.nada
	move.w	d0, d1
	cmpi.b	#2, (Opc_Cor).l
	bne.s	.tab
	addq.w	#8, d1
.tab:
	StCmd	StC_Viva
	move.l	.forca(pc,d1.w), -32+4(a3)
.nada:
	rts
.forca:	; plano B, plano A, sprites. Na batalha o plano A são os inimigos e o grupo
	dc.b	110, 190, 190, 0
	dc.b	120, 120, 190, 0
	dc.b	190, 255, 255, 0
	dc.b	190, 190, 255, 0
StC_Viva:	St_C $23,0,0,255
	dc.l	0, 0, 0, 0, 0, 0, 0

StC_Vdp:	St_C $16,0,0,255
	dc.l	0, 0, 0, 0, 0, 0, 0
StC_Janelas:	St_C $17,0,0,255
	dc.w	$6F3, $680, $7FF, $55C, $57F	; da borda esquerda a direita, mais os tiles de janela
	dc.w	0, 0, 0, 0, 0, 0, 0, 0, 0
; v0.13.1: segunda passada so pelos tiles, no campo. Com janela por cima de janela (Tecnica sobre o menu) o nucleo larga o pedaco da de tras
; ao achar a segunda borda esquerda; sem a borda (v0.12) o miolo da caixa de fala, que nao e tile de janela, sumia no preto em volta da sala.
StC_JanTiles:	St_C $17,0,0,255
	dc.w	$FFFF, $680, $7FF, $55C, $57F
	dc.w	0, 0, 0, 0, 0, 0, 0, 0, 0
StC_Camada:	St_C $02,0,0,255
	dc.w	$1FF, 0, $7FF, 160*16, 112*16, 256, 256, 0, 0, 0
	dc.l	0, 0

	include	"plus/steve/transicao.asm"
	include	"plus/steve/batalha.asm"
St_Cmd:
	rept	8
	move.l	(a0)+, (a3)+
	endm
	rts

	include	"plus/steve/ambiente.asm"
	include	"plus/steve/som.asm"
	include	"plus/steve/cartas.asm"
	include	"plus/steve/menu.asm"
	include	"plus/steve/veiculo.asm"
	include	"plus/steve/planeta.asm"
	include	"plus/steve/vibra.asm"
	include	"plus/steve/caixas_end.asm"
	include	"plus/steve/caixas.asm"
