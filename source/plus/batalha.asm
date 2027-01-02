; Phantasy Star IV Plus: interface de batalha, combos, eficácia.
;
; DESENHO
;
; Tela (células de 8 px no plano A, 40x28; a margem do Wide é o scroll, não entra aqui):
;   linha 4       etiqueta de eficácia sobre cada inimigo (5 células, centrada nele)
;   linhas 14-20  janela de comando, colunas 8-37 (no veículo, linhas 12-18, colunas 5-34: o SP fica à vista, e as faixas do Wide espelham as pontas do painel): 5 linhas de 28 células, texto proporcional
;   linhas 15-20  à esquerda da janela, as costas de quem escolhe (colunas 2-7)
;   linhas 21-26  cartas do grupo, na janela que já existe: retrato 16x16, nome, comando, estado, HP e TP com barra.
;                 A borda de cima da carta acende em quem escolhe (ou no aliado que é alvo)
;   linha 27      só no modo de 3 botões: descrição e eficácia da opção sob o cursor
;
; VRAM (tiles):
;   $15E-$17B  eram os 30 tiles de ícones de comando: 20 de retratos (5x4), 9 de barras, 1 de destaque. Duram a batalha toda
;   $674-$67D  glifos de comando e estado: linhas 29-31 do plano A, fora da tela, que vão junto no DMA do plano
;   $4DC-$567  texto da janela (5x28). Só na fase de comando e na derrota: os golpes usam essa faixa e ela é refeita a cada vez
;   $568-$57B  as 4 etiquetas de eficácia (5 tiles cada). Mesma regra
;   O pool do VWF ($680+) fica para as janelas da base; esta interface não aloca nada nele.
;
; Fluxo, com 6 botões: a janela COMD/MACR/RUN não abre. PlusBat_Abre assume Battle_Routine_2 = $44 (PlusBat_UI) e preenche
; Battle_Command_Data e Macro_Item_Slot_n exatamente como a base. No fim, Battle_Routine = $E como na base. Daí em diante, os
; turnos, o dano, os custos e a IA são o código da base.
;
; Combo garantido (única diferença de mecânica, e só para combo escolhido na lista de combos): depois que a base sorteia e ordena
; os turnos, os participantes são postos em sequência, na ordem que o combo pede, na posição do mais rápido deles. Os outros
; lutadores mantêm a ordem relativa. Técnicas iguais escolhidas à mão continuam na sorte da agilidade, como na base.
;
; Ganchos em ps4.asm: GameMode_Battle (3), RunBattleRoutines2 (rotina $44), Battle_DrawCommandIcons, loc_50B8
; (volta das macros), loc_5380, Battle_OrderTurns, GameMode_LoadBattle, loc_7382 (arte), loc_7EF0 (formação) e
; Battle_DefeatedMsg (2). Das outras frentes: Plus_FotoAntesDaBatalha, Plus_VoltaFoto, Plus_CarregaUltimoSave (save.asm), Plus_Pad6_*
; (opcoes.asm); Plus_DescTecnica, Plus_DescHabilidade, Plus_DescItem, Plus_NomeA0 e Plus_TextoA0 (textos), se existirem.

; ---------------------------------------------------------------- RAM
PB_Fase      = PlusBat_RAM+$00	; byte: 0 nada, 1 comando, 2 rodada em andamento
PB_Est       = PlusBat_RAM+$01	; byte: estado da janela (PB_Estados)
PB_Cur       = PlusBat_RAM+$02	; byte: quem escolhe (0-4, casa do grupo)
PB_Alvo      = PlusBat_RAM+$03	; byte: inimigo mirado (0-3)
PB_Sel       = PlusBat_RAM+$04	; byte: linha escolhida na lista
PB_Topo      = PlusBat_RAM+$05	; byte: primeira linha visível
PB_N         = PlusBat_RAM+$06	; byte: itens na lista
PB_Sujas     = PlusBat_RAM+$07	; byte: linhas da janela a redesenhar (bits 0-4)
PB_Combo     = PlusBat_RAM+$08	; byte: participantes do combo garantido (bits 0-4)
PB_ComboId   = PlusBat_RAM+$09	; byte
PB_ComboOrd  = PlusBat_RAM+$0A	; 4 bytes: casas, na ordem do combo; $FF fecha
PB_Ordem     = PlusBat_RAM+$0E	; byte: quem já tem ordem (bits 0-4)
PB_UltTem    = PlusBat_RAM+$0F	; byte: 1 = há rodada gravada para repetir
PB_UltCmd    = PlusBat_RAM+$10	; 20 bytes: cópia de Battle_Command_Data
PB_UltCombo  = PlusBat_RAM+$24	; 6 bytes: PB_Combo, PB_ComboId, PB_ComboOrd
PB_UltItem   = PlusBat_RAM+$2A	; 5 bytes: Macro_Item_Slot_n
PB_GrupoOculto = PlusBat_RAM+$2F	; byte: outra frente (Strike Zoom) grava 1 para esconder o grupo na rodada
PB_Pintura   = PlusBat_RAM+$30	; 30 bytes: células pintadas (5 x 6 linhas)
PB_TemPint   = PlusBat_RAM+$4E	; byte
PB_Velho     = PlusBat_RAM+$4F	; byte: quem precisa da arte de costas de volta (bits 0-4)
PB_Lista     = PlusBat_RAM+$50	; 88 bytes: 44 pares (tipo ou casa, id)
PB_Meia      = PlusBat_RAM+$A8	; byte: aceleração, 1 = o plano A da primeira volta do quadro ainda não foi mandado
PB_Pula      = PlusBat_RAM+$A9	; byte: 1 = não espera o VBlank nesta volta
PB_AcCmd     = PlusBat_RAM+$AA	; byte: ação sob o cursor (como em Battle_Command_Data)
PB_AcId      = PlusBat_RAM+$AB	; byte
PB_Muda      = PlusBat_RAM+$AC	; byte: 1 = refazer as etiquetas
PB_Passo     = PlusBat_RAM+$AD	; byte: contador da abertura
PB_Aliado    = PlusBat_RAM+$AE	; byte: casa do aliado mirado
PB_EstAnt    = PlusBat_RAM+$AF	; byte: estado de onde veio a escolha do aliado
PB_ItemCasa  = PlusBat_RAM+$B0	; byte: casa do inventário + 1 do item escolhido
PB_Usados    = PlusBat_RAM+$B1	; byte: casas usadas na busca de combo
PB_Tres      = PlusBat_RAM+$B2	; byte: modo de 3 botões, 1 = descrição na tela
PB_TresAnt   = PlusBat_RAM+$B4	; 4 bytes: cmd, id, quem e passo mostrados
PB_Escolha   = PlusBat_RAM+$B8	; byte: derrota, 1 = tentar de novo, 2 = último save
PB_DeNovo    = PlusBat_RAM+$B9	; byte: 1 = a próxima carga é a mesma batalha
PB_Veiculo   = PlusBat_RAM+$BA	; word: Vehicle_Index do começo da batalha
PB_FormN     = PlusBat_RAM+$BC	; word: formação sorteada
PB_FormTab   = PlusBat_RAM+$BE	; long: tabela da formação
PB_NumStr    = PlusBat_RAM+$C2	; 6 bytes: número em texto
PB_Prop      = PlusBat_RAM+$C8	; 4 bytes: última eficácia de cada inimigo (testes)
PB_Selo      = PlusBat_RAM+$CC	; long: PB_ASSINA. A tela de título descomprime por cima da RAM do mod; sem o selo, tudo zera
PB_ASSINA    = $50425634
PB_Vindo     = PlusBat_RAM+$D0	; byte: casa cuja arte está na fila de DMA (bits 0-4)
PB_Espera    = PlusBat_RAM+$D1	; byte: voltas até ela estar na VRAM
PB_Mapear    = PlusBat_RAM+$D2	; byte: linhas da janela cuja arte foi para a fila no quadro passado
PB_CartaVal  = PlusBat_RAM+$D4	; 5 x 8 bytes: o que cada carta mostra (long) e a soma das células dela (long)
PB_Modo      = PlusBat_RAM+$D3	; byte: 0 = interface nova; 1 = menus originais (opção, ou controle de 3 botões). Vale a batalha toda
; livre: $D4-$FF

PB_TILE    = $4DC
PB_LARG    = 28
PB_TETIQ   = PB_TILE+5*PB_LARG
PB_TRETR   = $15E
PB_TBARRA  = PB_TRETR+20
PB_TDEST   = PB_TBARRA+9
PB_TGLIFO  = $674
PB_BUF     = RAM_Start&$FFFFFF	; linha em composição, 896 bytes; duas por quadro
PB_JANPOS  = $FFFF8700+8*2	; linha 14, coluna 8

PB_LIMV = 72	; linha até onde a primeira volta do quadro pode ir para caber a segunda (C segurado). As comuns param entre
		; 20 e 60; a que passa disso carrega arte de quem vai agir, e a seguinte também é pesada
PB_BtMode = 3
PB_BtX = 2
PB_BtY = 1
PB_BtZ = 0

EST_ABRE   = 1
EST_PAINEL = 2
EST_MAGIA  = 3
EST_ITEM   = 4
EST_COMBO  = 5
EST_GRUPO  = 6
EST_ALIADO = 7
EST_DERROTA = 8

	include	"plus/batalha_texto.asm"

; ---------------------------------------------------------------- entrada da batalha
PlusBat_AntesDaBatalha:
	movem.l	d0-d7/a0-a4, -(sp)
	cmpi.l	#PB_ASSINA, (PB_Selo).l
	beq.s	.selado
	lea	(PlusBat_RAM).l, a0
	moveq	#63, d0
.z:	clr.l	(a0)+
	dbf	d0, .z
	move.l	#PB_ASSINA, (PB_Selo).l
.selado:
	moveq	#1, d0
	cmp.b	(Opc_Controle).l, d0
	beq.s	.modo
	moveq	#0, d0
	tst.b	(Plus_Pad6_Tem).l
	bne.s	.modo
	moveq	#1, d0
.modo:	move.b	d0, (PB_Modo).l
	clr.b	(PB_Fase).l
	clr.b	(PB_Est).l
	clr.b	(PB_Combo).l
	clr.b	(PB_TemPint).l
	clr.b	(PB_Velho).l
	clr.b	(PB_Espera).l
	clr.b	(PB_Pula).l
	clr.b	(PB_Meia).l
	clr.b	(PB_Tres).l
	clr.b	(PB_GrupoOculto).l
	lea	(PB_Pintura).l, a0
	moveq	#29, d0
.l:	clr.b	(a0)+
	dbf	d0, .l
	tst.b	(PB_DeNovo).l
	bne.s	.fim
	move.w	(Vehicle_Index).w, (PB_Veiculo).l
	jsr	(Plus_FotoAntesDaBatalha).l
.fim:	movem.l	(sp)+, d0-d7/a0-a4
	rts

; a0 = tabela, d0 = formação. Na volta de "tentar de novo", a mesma de antes.
PlusBat_Formacao:
	tst.b	(PB_DeNovo).l
	bne.s	.volta
	move.w	d0, (PB_FormN).l
	move.l	a0, (PB_FormTab).l
	bra.s	.fim
.volta:	clr.b	(PB_DeNovo).l
	move.w	(PB_FormN).l, d0
	movea.l	(PB_FormTab).l, a0
.fim:	lea	(RAM_Start).l, a1
	rts

; Vaga de tiles de um personagem (d0 = bytes da arte parada). Todo golpe grava 36 tiles na vaga de quem age; a base deixava
; a sobra cair na vaga seguinte, porque o grupo estava escondido. Com 36 no mínimo, o pior grupo termina em $272.
PlusBat_Vaga:
	cmpi.w	#$480, d0
	bcc.s	.ok
	move.w	#$480, d0
.ok:	add.w	d0, ($FFFFEE58).w
	rts

; Tiles $15E-$17B. No modo de 3 botões, os ícones originais.
PlusBat_CargaCartas:
	tst.b	(PB_Modo).l
	beq.s	.cartas
	lea	(loc_27D860).l, a0
	move.l	#$6BC00000, (a6)
	jmp	(NemDecomp).l
.cartas:
	movem.l	d0-d2/a0-a1, -(sp)
	move.l	#$6BC00000, (a6)
	lea	(Current_Party_Slots).w, a1
	moveq	#4, d2
	moveq	#0, d1
.c:	moveq	#0, d0
	tst.b	d1
	bne.s	.vazia
	move.b	(a1)+, d0
	bpl.s	.tem
	moveq	#1, d1
.vazia:	moveq	#31, d0
.v:	move.l	#$EEEEEEEE, (a5)
	dbf	d0, .v
	bra.s	.prox
.tem:	lsl.w	#7, d0
	lea	(PB_Retratos).l, a0
	adda.w	d0, a0
	moveq	#31, d0
.t:	move.l	(a0)+, (a5)
	dbf	d0, .t
.prox:	dbf	d2, .c
	lea	(PB_ArteBarras).l, a0
	moveq	#79, d0
.b:	move.l	(a0)+, (a5)
	dbf	d0, .b
	movem.l	(sp)+, d0-d2/a0-a1
	rts

; ---------------------------------------------------------------- cartas
; Endereço da linha do nome (22), por casa do grupo.
PB_CartaPos:
	dc.w	$8B22, $8B14, $8B30, $8B06, $8B3E

; No lugar de Battle_DrawCommandIcons. Também grava em Battle_Command_Data o que aquela rotina grava pelos estados.
PlusBat_Cartas:
	move.l	#$FFFF8E80, a1		; linhas 29-31: glifos
	lea	(PB_ArteGlifos).l, a0
	move.l	(a0), d0
	cmp.l	(a1), d0
	bne.s	.copia
	move.l	$4C(a0), d0
	cmp.l	$4C(a1), d0
	beq.s	.glifos_ok
.copia:	moveq	#79, d0
.cg:	move.l	(a0)+, (a1)+
	dbf	d0, .cg
.glifos_ok:
	moveq	#0, d7
.casa:	lea	(Current_Party_Slots).w, a3
	moveq	#0, d0
	move.b	(a3,d7.w), d0
	bmi.w	.fim
	lsl.w	#7, d0
	lea	(Character_Stats).w, a0
	adda.w	d0, a0
	lea	(Battle_Command_Data).l, a2
	move.w	d7, d0
	add.w	d0, d0
	lea	(PB_CartaPos).l, a1
	movea.w	(a1,d0.w), a1
	add.w	d0, d0
	adda.w	d0, a2
; estados: mesma lógica da base
	move.b	status(a0), d1
	move.b	d1, d2
	andi.b	#$6E, d2
	bne.s	.e1
	cmpi.b	#5, (a2)
	ble.s	.e1
	clr.b	(a2)
.e1:	move.w	#$C000, d0
	moveq	#8, d6			; caveira
	move.b	d1, d2
	andi.b	#$44, d2
	beq.s	.e2
	move.b	#8, (a2)
	bra.s	.pronto
.e2:	move.w	#$A000, d0
	moveq	#6, d6
	move.b	d1, d2
	andi.b	#$2A, d2
	beq.s	.e5
	andi.b	#$28, d2
	beq.s	.e3
	move.b	#7, (a2)
	moveq	#7, d6
.e3:	btst	#1, d1
	beq.s	.pronto
	move.b	#6, (a2)
	moveq	#6, d6
	bra.s	.pronto
.e5:	move.w	#$8000, d0
	moveq	#5, d6
	btst	#0, d1
	bne.s	.pronto
	move.w	#$E000, d0
	moveq	#9, d6
	btst	#4, d1
	bne.s	.pronto
	moveq	#-1, d6
.pronto:
	move.w	d0, d5			; atributo da carta
; retrato
	move.w	d7, d1
	add.w	d1, d1
	add.w	d1, d1
	addi.w	#$E000|PB_TRETR, d1
	move.w	d1, (a1)+
	addq.w	#1, d1
	move.w	d1, (a1)+
	addq.w	#1, d1
	move.w	d1, $7C(a1)
	addq.w	#1, d1
	move.w	d1, $7E(a1)
; destaque: quem escolhe, ou o aliado mirado
	move.w	#$E6EA, d1
	cmpi.b	#1, (PB_Fase).l
	bne.s	.borda
	move.b	(PB_Cur).l, d2
	cmpi.b	#EST_ALIADO, (PB_Est).l
	bne.s	.b1
	move.b	(PB_Aliado).l, d2
.b1:	cmp.b	d2, d7
	bne.s	.borda
	move.w	#$E000|PB_TDEST, d1
.borda:	lea	-$84(a1), a4
	moveq	#5, d2
.bl:	move.w	d1, (a4)+
	dbf	d2, .bl
; HP e TP nunca negativos, como a base
	tst.w	curr_hp(a0)
	bpl.s	.h1
	clr.w	curr_hp(a0)
.h1:	tst.w	curr_tp(a0)
	bpl.s	.t1
	clr.w	curr_tp(a0)
.t1:	bsr.w	PB_GlifoCmd
	move.w	d1, $80(a1)
	move.w	#$E680, d1
	tst.b	d6
	bmi.s	.sem
	move.w	#$E000|PB_TGLIFO, d1
	add.b	d6, d1
.sem:	move.w	d1, $84(a1)
; nome, números e barras: só se algo mudou. A soma pega qualquer célula que outra rotina tenha trocado, e a geração do
; VWF, um tile de nome que tenha mudado de dono.
	lea	(PB_CartaVal).l, a4
	move.w	d7, d1
	lsl.w	#3, d1
	adda.w	d1, a4
	move.w	(VWFMenu_TakeGen).l, d3
	swap	d3
	clr.w	d3
	lsl.l	#4, d3
	moveq	#0, d1
	move.w	curr_hp(a0), d1
	swap	d1
	lsr.l	#6, d1
	or.w	curr_tp(a0), d1
	or.l	d1, d3			; geração (12 bits), HP (10), TP (10)
	cmp.l	(a4), d3
	bne.s	.refaz
	move.w	#$6F8, d1
	add.w	d5, d1
	cmp.w	$FC(a1), d1		; cor da carta
	bne.s	.refaz
	bsr.w	PB_SomaCarta
	cmp.l	4(a4), d1
	beq.w	.prox
.refaz:	move.l	d3, (a4)
	movem.l	a1/a4, -(sp)
	movem.l	d5-d7/a0-a2, -(sp)
	moveq	#-1, d1
	jsr	(loc_27DB9C).l
	movem.l	(sp)+, d5-d7/a0-a2
	lea	$80(a1), a1		; linha 23
	addq.l	#2, a1
	move.w	#$E680, (a1)+
	addq.l	#2, a1
	move.w	#$E680, (a1)
	lea	$80-10(a1), a1		; linha 24, começo da carta
	move.w	#$6F8, d1
	add.w	d5, d1
	move.w	d1, (a1)+
	move.w	curr_hp(a0), d1
	move.w	max_hp(a0), d2
	move.w	#$E000|PB_TBARRA, d3
	bsr.s	PB_NumBarra
	lea	$80-12(a1), a1		; linha 25
	move.w	#$6FA, d1
	add.w	d5, d1
	move.w	d1, (a1)+
	move.w	curr_tp(a0), d1
	move.w	max_tp(a0), d2
	move.w	#$E000|(PB_TBARRA+4), d3
	bsr.s	PB_NumBarra
	movem.l	(sp)+, a1/a4
	bsr.s	PB_SomaCarta
	move.l	d1, 4(a4)
.prox:	addq.w	#1, d7
	cmpi.w	#5, d7
	bne.w	.casa
.fim:	rts

; d1 = soma das células do nome (a1) e das linhas de HP e TP, mais os máximos de a0
PB_SomaCarta:
	move.w	max_hp(a0), d1
	swap	d1
	move.w	max_tp(a0), d1
	add.l	(a1), d1
	add.l	4(a1), d1
	add.l	$80(a1), d1
	add.l	$84(a1), d1
	add.l	$FC(a1), d1
	add.l	$100(a1), d1
	add.l	$104(a1), d1
	add.l	$17C(a1), d1
	add.l	$180(a1), d1
	add.l	$184(a1), d1
	rts

; 3 algarismos (atributo d5) e barra de 2 células. d1 = atual, d2 = máximo, d3 = primeiro tile da cor. a1 avança 5 células.
PB_NumBarra:
	movem.l	d1-d5/a0, -(sp)
	move.w	d5, d0
	jsr	(loc_27DC62).l
	movem.l	(sp)+, d1-d5/a0
	moveq	#0, d0
	tst.w	d1
	beq.s	.d
	tst.w	d2
	beq.s	.d
	mulu.w	#8, d1
	add.l	d2, d1
	subq.l	#1, d1
	divu.w	d2, d1
	move.w	d1, d0
	cmpi.w	#8, d0
	bls.s	.d
	moveq	#8, d0
.d:	move.w	d0, d1
	cmpi.w	#4, d1
	bls.s	.c1
	moveq	#4, d1
.c1:	sub.w	d1, d0
	bsr.s	.cel
	move.w	d0, d1
.cel:	tst.w	d1
	beq.s	.vz
	add.w	d3, d1
	subq.w	#1, d1
	move.w	d1, (a1)+
	rts
.vz:	move.w	#$E000|(PB_TBARRA+8), (a1)+
	rts

; d1 = célula do comando já dado pela casa d7
PB_GlifoCmd:
	move.w	#$E680, d1
	btst	d7, (PB_Combo).l
	bne.s	.combo
	moveq	#0, d2
	move.b	(a2), d2
	beq.s	.nada
	cmpi.b	#5, d2
	bhi.s	.nada
	move.b	.tab-1(pc,d2.w), d2
	move.w	#$E000|PB_TGLIFO, d1
	add.w	d2, d1
.nada:	rts
.combo:	move.w	#$E000|(PB_TGLIFO+4), d1
	rts
.tab:	dc.b	0, 1, 1, 2, 3
	even

; ---------------------------------------------------------------- texto
PB_nib macro desl
	rol.w	#4, d0
	moveq	#$F, d1
	and.w	d0, d1
	beq.s	+
	add.w	d1, d1
	move.w	(a5,d1.w), d1
	move.w	d1, d2
	not.w	d1
	and.w	desl(a1), d1
	and.w	d6, d2
	or.w	d2, d1
	move.w	d1, desl(a1)
+
	endm

; a0 = texto no charset dos menus (fim >= $80), d0 = x em pixels, d1 = cor, a1 = linha (PB_LARG tiles). Devolve d0 = x final.
; $7F, n põe um sinal sobre a letra seguinte: 1 agudo, 2 grave, 3 circunflexo, 4 til, 5 cedilha, 6 e 7 setas, 8 barra. Assim
; os textos daqui não dependem das letras acentuadas que a fonte dos menus tiver.
PB_Texto:
	movem.l	d1-d7/a0-a6, -(sp)
	movea.l	a1, a4
	move.w	d0, d7
	tst.w	(Vehicle_Index).w
	beq.s	.cor
	lea	(PB_CorVeic).l, a2
	move.b	(a2,d1.w), d1
.cor:	move.w	d1, d6
	lsl.w	#4, d6
	or.w	d1, d6
	move.w	d6, d1
	lsl.w	#8, d1
	or.w	d1, d6
	lea	(PB_Nib).l, a5
	lea	(PB_Acentos).l, a2
.ch:	moveq	#0, d0
	move.b	(a0)+, d0
	bmi.w	.fim
	cmpi.b	#$7F, d0
	bne.s	.letra
	move.b	(a0)+, d0
	lsl.w	#3, d0
	lea	(PB_Acentos).l, a2
	adda.w	d0, a2
	bra.s	.ch
.letra:	lea	(VWFMenu_Widths).l, a1
	moveq	#0, d5
	move.b	(a1,d0.w), d5
	move.w	d7, d1
	add.w	d5, d1
	cmpi.w	#PB_LARG*8, d1
	bhi.w	.fim
	lsl.w	#3, d0
	lea	(VWFMenu_Font).l, a3
	adda.w	d0, a3
	move.w	d7, d1
	lsr.w	#3, d1
	lsl.w	#5, d1
	lea	(a4,d1.w), a1
	move.w	d7, d4
	andi.w	#7, d4
	moveq	#7, d3
.lin:	moveq	#0, d0
	move.b	(a3)+, d0
	or.b	(a2)+, d0
	beq.s	.pl
	lsl.w	#8, d0
	lsr.w	d4, d0
	PB_nib	0
	PB_nib	2
	PB_nib	32
	PB_nib	34
.pl:	addq.l	#4, a1
	dbf	d3, .lin
	add.w	d5, d7
	lea	(PB_Acentos).l, a2
	bra.w	.ch
.fim:	move.w	d7, d0
	movem.l	(sp)+, d1-d7/a0-a6
	rts

; a linha 3 da paleta é outra no veículo: cor daqui -> cor de lá
PB_CorVeic:
	dc.b	0, 1, 2, 12, 4, 4, 6, 7, 8, 12, 3, 15, 13, 13, 14, 15	; 6 a 11 são luzes que piscam
PB_Nib:	dc.w	$0000, $000F, $00F0, $00FF, $0F00, $0F0F, $0FF0, $0FFF
	dc.w	$F000, $F00F, $F0F0, $F0FF, $FF00, $FF0F, $FFF0, $FFFF
PB_Acentos:
	dc.b	0, 0, 0, 0, 0, 0, 0, 0
	dc.b	$20, $40, 0, 0, 0, 0, 0, 0
	dc.b	$40, $20, 0, 0, 0, 0, 0, 0
	dc.b	$60, $90, 0, 0, 0, 0, 0, 0
	dc.b	$50, $A0, 0, 0, 0, 0, 0, 0
	dc.b	0, 0, 0, 0, 0, 0, 0, $40
	dc.b	0, $10, $30, $70, $30, $10, 0, 0	; setas
	dc.b	0, $40, $60, $70, $60, $40, 0, 0
	dc.b	$20, $20, $40, $40, $40, $80, $80, 0	; barra

; Texto número d2 (PB_T_*) no idioma escolhido, d0 = x, d1 = cor
PB_TextoN:
	move.l	a0, -(sp)
	bsr.s	PB_TextoPtr
	bsr.w	PB_Texto
	movea.l	(sp)+, a0
	rts
PB_TextoPtr:
	movem.l	d2, -(sp)
	mulu.w	#12, d2
	lea	(PB_Textos).l, a0
	adda.w	d2, a0
	jsr	(Opc_Par).l
	movem.l	(sp)+, d2
	rts

; Número d2 (0-999), d0 = x, d1 = cor
PB_Numero:
	movem.l	d2-d3/a0, -(sp)
	lea	(PB_NumStr+4).l, a0
	st	-(a0)
	andi.l	#$FFFF, d2
.l:	divu.w	#10, d2
	swap	d2
	addi.b	#27, d2
	move.b	d2, -(a0)
	clr.w	d2
	swap	d2
	tst.w	d2
	beq.s	.f
	cmpa.l	#PB_NumStr, a0
	bne.s	.l
.f:	bsr.w	PB_Texto
	movem.l	(sp)+, d2-d3/a0
	rts

; a0 = nome original na ROM -> texto traduzido, pelo mapa do VWF dos menus
PB_Traduz:
	movem.l	d0/a2, -(sp)
	cmpa.l	#VWFMENU_NAMES_LO, a0
	bcs.s	.solto
	cmpa.l	#VWFMENU_NAMES_HI, a0
	bcc.s	.solto
	move.l	a0, d0
	subi.l	#VWFMENU_NAMES_LO, d0
	add.l	d0, d0
	lea	(VWFMenu_StripMap).l, a2
	adda.l	d0, a2
	moveq	#0, d0
	move.w	(a2), d0
	cmpi.w	#$FFFF, d0
	beq.s	.f
	add.l	d0, d0
	ifdef Plus_NomeA0
	jsr	(Plus_NomeA0).l
	else
	lea	(VWFMenu_NameIdx).l, a2
	adda.l	d0, a2
	moveq	#0, d0
	move.w	(a2), d0
	lea	(VWFMenu_NameText).l, a0
	adda.l	d0, a0
	endif
.f:	movem.l	(sp)+, d0/a2
	rts
.solto:				; nomes de combo e de ataque de veículo ficam fora da lista: são trocados como texto
	ifdef Plus_TextoA0
	jsr	(Plus_TextoA0).l
	endif
	bra.s	.f

; Nome da ação d3 (comando), d4 (id) -> a0
PB_NomeAcao:
	movem.l	d0/d2, -(sp)
	moveq	#0, d0
	move.b	d4, d0
	cmpi.b	#2, d3
	bne.s	.n3
	jsr	(loc_27DE66).l
	bra.s	.t
.n3:	cmpi.b	#3, d3
	bne.s	.n4
	jsr	(loc_27DE5E).l
	bra.s	.t
.n4:	cmpi.b	#4, d3
	bne.s	.n7
	jsr	(loc_27DE56).l
	bra.s	.t
.n7:	cmpi.b	#7, d3
	bne.s	.n8
	jsr	(loc_27DE46).l
	bra.s	.t
.n8:	cmpi.b	#8, d3
	bne.s	.n1
	jsr	(loc_27DE4E).l
.t:	bsr.w	PB_Traduz
	movem.l	(sp)+, d0/d2
	rts
.n1:	moveq	#PB_T_Atacar, d2
	bsr.w	PB_TextoPtr
	movem.l	(sp)+, d0/d2
	rts

; Dados de 8 bytes da ação (d3, d4) -> a0: efeito, custo, alvo, poder, resistência, elemento. Z=1 se não há.
PB_Dados:
	movem.l	d0/d4, -(sp)
	andi.w	#$FF, d4
	cmpi.b	#4, d3
	bne.s	.s
	move.w	d4, d0
	jsr	(Battle_GetItemOffset).l
	bra.s	.ok
.s:	lsl.w	#3, d4
	lea	(TechniqueData-8).l, a0
	cmpi.b	#2, d3
	beq.s	.som
	lea	(SkillData-8).l, a0
	cmpi.b	#3, d3
	beq.s	.som
	lea	(VehicleSkillData-8).l, a0
	cmpi.b	#7, d3
	beq.s	.som
	lea	(ComboData).l, a0
	cmpi.b	#8, d3
	beq.s	.som
	moveq	#0, d0
	movem.l	(sp)+, d0/d4
	rts
.som:	adda.w	d4, a0
.ok:	moveq	#1, d0
	movem.l	(sp)+, d0/d4
	rts

; ---------------------------------------------------------------- lutadores
; a0 = lutador da casa d0 (0-4) ou do inimigo d0-5
PB_Lutador:
	move.l	d0, -(sp)
	andi.w	#$F, d0
	lsl.w	#6, d0
	lea	(Obj_Fighters).l, a0
	adda.w	d0, a0
	move.l	(sp)+, d0
	rts
; a2 = atributos de quem escolhe
PB_AtribCur:
	movem.l	d0/a0, -(sp)
	moveq	#0, d0
	move.b	(PB_Cur).l, d0
	bsr.s	PB_Lutador
	movea.l	4(a0), a2
	movem.l	(sp)+, d0/a0
	rts
; Z=1 se a casa d0 pode receber ordem
PB_Apto:
	movem.l	d1/a0, -(sp)
	bsr.s	PB_Lutador
	tst.w	(a0)
	bne.s	.tem
	moveq	#1, d1
	bra.s	.f
.tem:	movea.l	4(a0), a0
	move.b	status(a0), d1
	andi.b	#$6E, d1
.f:	movem.l	(sp)+, d1/a0
	rts

; d0 = tipo da arma que decide o ataque de a2: 0 nenhuma, 1 um alvo, 2 todos
PB_TipoArma:
	movem.l	d1/a0, -(sp)
	tst.w	(Vehicle_Index).w
	bne.s	.um
	move.b	right_hand(a2), d0
	beq.s	.esq
	jsr	(Battle_GetItemType).l
	tst.b	d0
	beq.s	.esq
	cmpi.b	#4, d0
	bls.s	.sabe
.esq:	move.b	left_hand(a2), d0
	beq.s	.nao
	jsr	(Battle_GetItemType).l
	tst.b	d0
	beq.s	.nao
	cmpi.b	#4, d0
	bhi.s	.nao
.sabe:	btst	#0, d0
	beq.s	.todos
.um:	moveq	#1, d0
	bra.s	.f
.todos:	moveq	#2, d0
	bra.s	.f
.nao:	moveq	#0, d0
.f:	movem.l	(sp)+, d1/a0
	rts

; ---------------------------------------------------------------- eficácia
; d0 = inimigo (0-3), ação em PB_AcCmd/PB_AcId, autor PB_Cur.
; Devolve d0 = 0 imune, 1 resiste, 2 normal, 3 fraco; -1 se a ação não mira inimigo ou não há inimigo.
; O valor é o fator de elemento do alvo que o jogo usa no dano e na chance dos efeitos de estado: 2 é a escala neutra.
PB_Classe:
	movem.l	d1-d4/a0-a2, -(sp)
	addq.w	#5, d0
	bsr.w	PB_Lutador
	moveq	#-1, d0
	tst.w	(a0)
	beq.w	.f
	movea.l	4(a0), a1
	bsr.w	PB_AtribCur
	moveq	#0, d3
	move.b	(PB_AcCmd).l, d3
	move.b	(PB_AcId).l, d4
	cmpi.b	#1, d3
	beq.s	.arma
	cmpi.b	#6, d3
	bne.s	.dados
	move.b	$32(a1), d0
	andi.w	#$FF, d0
	bra.s	.class
.dados:	bsr.w	PB_Dados
	beq.s	.f
	cmpi.b	#8, d3
	beq.s	.elem
	tst.b	(a0)
	beq.s	.f
	move.b	2(a0), d1
	andi.b	#$F, d1
	subq.b	#1, d1
	cmpi.b	#1, d1
	bhi.s	.f
.elem:	cmpi.b	#1, (a0)		; efeito que não é dano e não olha resistência: pega sempre, seja qual for o elemento
	beq.s	.usa
	tst.b	4(a0)
	beq.s	.neutro
.usa:	moveq	#0, d1
	move.b	5(a0), d1
	beq.s	.neutro
	cmpi.b	#$10, d1
	bcc.s	.arma
	add.w	d1, d1
	moveq	#0, d0
	move.b	$2E(a1,d1.w), d0
	bra.s	.class
.neutro:
	moveq	#2, d0
	bra.s	.f
.arma:	bsr.w	PB_TipoArma
	tst.b	d0
	bne.s	.armado
	moveq	#-1, d0
	bra.s	.f
.armado:
	moveq	#0, d2
	move.b	right_hand(a2), d1
	bsr.s	.mao
	move.b	left_hand(a2), d1
	bsr.s	.mao
	move.w	d2, d0
.class:	cmpi.w	#3, d0
	bls.s	.f
	moveq	#3, d0
.f:	ext.w	d0
	movem.l	(sp)+, d1-d4/a0-a2
	rts
; a maior entre as mãos que não são escudo, como em Character_DamageEnemy
.mao:	moveq	#0, d0
	move.b	d1, d0
	beq.s	.mf
	jsr	(Battle_GetItemType).l
	cmpi.b	#5, d0
	beq.s	.mf
	moveq	#0, d0
	move.b	d1, d0
	jsr	(Fighter_GetElementProp).l
	andi.w	#$FF, d0
	cmp.w	d0, d2
	bcc.s	.mf
	move.w	d0, d2
.mf:	rts

; Etiqueta sobre cada inimigo. Restaura a linha 4 pela cópia da base.
PB_Etiquetas:
	bsr.w	PB_LimpaEtiq
	moveq	#0, d7
.l:	move.w	d7, d0
	bsr.w	PB_Classe
	lea	(PB_Prop).l, a0
	move.b	d0, (a0,d7.w)
	tst.b	(PB_Modo).l		; v0.16: na interface nova a etiqueta não vai ao plano (o estado aparece no cartão do inimigo, Cx_Inimigo);
	beq.s	.p				; com os menus originais (3 botões) ela fica, como na v0.15
	tst.b	(Opc_Eficacia).l
	beq.s	.p
	tst.w	d0
	bmi.s	.p
	move.w	d0, d1
	mulu.w	#5, d1
	addi.w	#$E000|PB_TETIQ, d1
	move.w	d7, d0
	addq.w	#5, d0
	bsr.w	PB_Lutador
	move.w	$C(a0), d2
	subi.w	#$80+20-4, d2
	bpl.s	.x1
	moveq	#0, d2
.x1:	lsr.w	#3, d2
	cmpi.w	#35, d2
	bls.s	.x2
	moveq	#35, d2
.x2:	add.w	d2, d2
	lea	($FFFF8200).w, a0
	adda.w	d2, a0
	moveq	#4, d2
.c:	move.w	d1, (a0)+
	addq.w	#1, d1
	dbf	d2, .c
.p:	addq.w	#1, d7
	cmpi.w	#4, d7
	bne.s	.l
	rts
PB_LimpaEtiq:
	lea	($FFFF2400+4*80).l, a0
	lea	($FFFF8200).w, a1
	moveq	#19, d0
.l:	move.l	(a0)+, (a1)+
	dbf	d0, .l
	rts

; Os 4 nomes de eficácia, numa linha, para os tiles PB_TETIQ
PB_ArteEtiq:
	lea	(PB_BUF).l, a1
	bsr.w	PB_LimpaBuf
	moveq	#0, d3
.l:	move.w	d3, d0
	mulu.w	#40, d0
	addq.w	#2, d0
	lea	(PB_CorEfic).l, a0
	moveq	#0, d1
	move.b	(a0,d3.w), d1
	moveq	#PB_T_Imune, d2
	add.w	d3, d2
	bsr.w	PB_TextoN
	addq.w	#1, d3
	cmpi.w	#4, d3
	bne.s	.l
	move.l	#PB_BUF, d0
	lsr.l	#1, d0
	move.w	#PB_TETIQ*32, d1
	move.w	#20*16, d2
	jmp	(QueueDMACommands).l
PB_CorEfic:
	dc.b	12, 5, 2, 11	; imune, resiste, normal, fraco
PB_LimpaBuf:
	move.l	#$EEEEEEEE, d0
PB_LimpaBufCor:
	movem.l	d1/a1, -(sp)
	move.w	#PB_LARG*8-1, d1
.l:	move.l	d0, (a1)+
	dbf	d1, .l
	movem.l	(sp)+, d1/a1
	rts

; ---------------------------------------------------------------- abertura e fechamento
; Gancho em loc_5380 e na volta das macros. Z=0: a interface nova assumiu.
PlusBat_Abre:
	clr.b	(PB_Fase).l
	clr.b	(PB_Combo).l
	clr.b	(PB_Pula).l
	clr.b	(PB_Meia).l
	tst.b	(PB_Modo).l
	bne.s	.nao
	move.w	#$44, (Battle_Routine_2).l
	move.b	#1, (PB_Fase).l
	move.b	#EST_ABRE, (PB_Est).l
	clr.b	(PB_Passo).l
	moveq	#1, d0
	rts
.nao:	moveq	#0, d0
	rts

; No lugar de "move.w #1, (Battle_Routine_2).l" quando a janela de macros é cancelada
PlusBat_VoltaMacro:
	move.w	#1, (Battle_Routine_2).l
	bra.s	PlusBat_Abre

PlusBat_UI:
	movem.l	d0-d7/a0-a6, -(sp)
	move.b	(Joypad_Pressed).w, d5
	move.b	(Plus_Pad6_Novo).l, d6
	moveq	#0, d0
	move.b	(PB_Est).l, d0
	add.w	d0, d0
	lea	PB_Estados(pc), a0
	adda.w	(a0,d0.w), a0
	jsr	(a0)
	bsr.w	PB_Quadro
	movem.l	(sp)+, d0-d7/a0-a6
	rts
PB_Estados:
	dc.w	PB_Nada-PB_Estados
	dc.w	PB_EstAbre-PB_Estados
	dc.w	PB_EstPainel-PB_Estados
	dc.w	PB_EstLista-PB_Estados
	dc.w	PB_EstLista-PB_Estados
	dc.w	PB_EstLista-PB_Estados
	dc.w	PB_EstLista-PB_Estados
	dc.w	PB_EstAliado-PB_Estados
	dc.w	PB_Nada-PB_Estados
PB_Nada:
	rts

PB_EstAbre:
	addq.b	#1, (PB_Passo).l
	cmpi.b	#1, (PB_Passo).l
	beq.s	.zera
	cmpi.b	#2, (PB_Passo).l
	beq.w	PB_ArteEtiq
	bsr.w	PB_Janela
	bra.w	PB_Proximo
; O mesmo que Battle_OpenMainOptions deixa pronto: alvo 6 em todos, nenhum item marcado
.zera:	lea	(Battle_Command_Data).l, a0
	moveq	#4, d0
.l:	clr.w	(a0)+
	move.w	#6, (a0)+
	dbf	d0, .l
	addq.w	#2, a0
	clr.w	(a0)
	clr.w	4(a0)
	clr.l	(Macro_Item_Slot_1).w
	clr.b	(Macro_Item_Slot_5).w
	clr.w	(Battle_Main_Option_Index).l
	clr.w	(Battle_Total_Comd_Input).l
	clr.b	(PB_Ordem).l
	clr.b	(PB_Combo).l
	clr.b	(PB_Sujas).l
	bra.w	PB_ValidaAlvo

; Moldura e células da janela no plano A
PB_Janela:
	jsr	(Mv_Ativo).l			; as telas do painel ficam no lugar dela
	beq.s	.desenha
	clr.b	(PB_Mapear).l
	rts
.desenha:
	lea	(PB_BUF).l, a0
	moveq	#PB_LARG+2, d1
	moveq	#7, d2
	jsr	(Battle_SetupWindow).l
	lea	(PB_JANPOS).l, a1
	tst.w	(Vehicle_Index).w	; no veículo não há costas à esquerda: janela no centro
	beq.s	.ape
	lea	-(2*$80+6)(a1), a1	; e duas linhas acima, para não cobrir o SP
.ape:	move.l	a1, -(sp)
	jsr	(PlaneMapToRAM).l
	movea.l	(sp)+, a1
	clr.b	(PB_Mapear).l
	rts

; Células das linhas que já têm a arte na VRAM (a janela abre vazia, sem mostrar tiles velhos)
PB_Mapeia:
	jsr	(Mv_Ativo).l
	beq.s	.desenha
	clr.b	(PB_Mapear).l
	rts
.desenha:
	lea	(PB_JANPOS+$82).l, a1
	tst.w	(Vehicle_Index).w
	beq.s	.ape
	lea	-(2*$80+6)(a1), a1
.ape:	move.b	(PB_Mapear).l, d3
	clr.b	(PB_Mapear).l
	move.w	#$E000|PB_TILE, d1
	moveq	#4, d2
.l:	lsr.b	#1, d3
	bcs.s	.sim
	lea	$80(a1), a1
	addi.w	#PB_LARG, d1
	bra.s	.p
.sim:	moveq	#PB_LARG-1, d0
.c:	move.w	d1, (a1)+
	addq.w	#1, d1
	dbf	d0, .c
	lea	$80-PB_LARG*2(a1), a1
.p:	dbf	d2, .l
	rts

; Costas de quem escolhe à esquerda da janela
PB_Costas:
	tst.w	(Vehicle_Index).w
	bne.s	.f
	lea	($FFFF8780).w, a1
	moveq	#5, d2
.lim:	clr.l	(a1)+
	clr.l	(a1)+
	clr.l	(a1)+
	clr.l	(a1)+
	lea	$70(a1), a1
	dbf	d2, .lim
	moveq	#0, d0
	move.b	(PB_Cur).l, d0
	mulu.w	#$48, d0
	lea	($FFFF3000).l, a0
	adda.w	d0, a0
	lea	($FFFF8784).w, a1
	moveq	#6, d1
	moveq	#6, d2
	jmp	(PlaneMapToRAM).l
.f:	rts

; Devolve o plano ao que a base deixou e larga os cursores
PB_FechaTela:
	lea	($FFFF2400+12*80).l, a0
	lea	($FFFF8600).w, a1
	moveq	#40, d1
	moveq	#9, d2
	tst.w	(Vehicle_Index).w
	bne.s	.lin
	lea	2*80(a0), a0
	lea	2*$80(a1), a1
	moveq	#7, d2
.lin:
	jsr	(PlaneMapToRAM).l
	bsr.w	PB_LimpaEtiq
	clr.w	(Target_Cursor).w
	clr.w	(Command_Cursor).w
	clr.b	(PB_Est).l
	clr.w	(Battle_Routine_2).l
	rts

; Todos têm ordem: começa a rodada, como a base depois do último comando
PB_Comeca:
	bsr.s	PB_FechaTela
	move.w	#$E, (Battle_Routine).l
	clr.w	(Battle_Main_Option_Index).l
	clr.w	(Battle_Total_Comd_Input).l
	tst.w	(Vehicle_Index).w
	bne.s	.f
	move.w	#5, (Battle_Total_Comd_Input).l
	lea	(Obj_Fighters+2).l, a0
	moveq	#4, d0
.l:	move.w	#3, (a0)
	lea	$40(a0), a0
	dbf	d0, .l
.f:	rts

; ---------------------------------------------------------------- quem escolhe
PB_Proximo:
	moveq	#0, d0
.l:	tst.w	(Vehicle_Index).w
	beq.s	.pe
	tst.b	d0
	bne.s	.fim
	tst.b	(PB_Ordem).l
	bne.s	.fim
	bra.s	.achou
.pe:	bsr.w	PB_Apto
	bne.s	.p
	btst	d0, (PB_Ordem).l
	beq.s	.achou
.p:	addq.w	#1, d0
	cmpi.w	#5, d0
	bne.s	.l
.fim:	bra.s	PB_Comeca
.achou:	move.b	d0, (PB_Cur).l
PB_Painel:
	move.b	#EST_PAINEL, (PB_Est).l
	clr.b	(PB_Sel).l
	clr.b	(PB_Topo).l
	bsr.w	PB_Costas
PB_TudoSujo:
	move.b	#$1F, (PB_Sujas).l
	move.b	#1, (PB_Muda).l
	rts

; Limpa a ordem da casa d0; se ela é de um combo, a de todos os participantes
PB_Desfaz:
	movem.l	d0-d2/a0, -(sp)
	moveq	#0, d1
	bset	d0, d1
	btst	d0, (PB_Combo).l
	beq.s	.um
	move.b	(PB_Combo).l, d1
	clr.b	(PB_Combo).l
.um:	moveq	#4, d0
.l:	btst	d0, d1
	beq.s	.p
	bclr	d0, (PB_Ordem).l
	lea	(Macro_Item_Slot_1).w, a0
	clr.b	(a0,d0.w)
	move.w	d0, d2
	add.w	d2, d2
	add.w	d2, d2
	lea	(Battle_Command_Data).l, a0
	clr.w	(a0,d2.w)
	move.w	#6, 2(a0,d2.w)
.p:	dbf	d0, .l
	movem.l	(sp)+, d0-d2/a0
	rts

; B no painel: a casa ordenada mais alta abaixo da atual; se não há, a mais alta de todas
PB_Volta:
	moveq	#0, d0
	move.b	(PB_Cur).l, d0
.l:	subq.w	#1, d0
	bmi.s	.nada
	btst	d0, (PB_Ordem).l
	beq.s	.l
.tem:	bsr.s	PB_Desfaz
	move.b	d0, (PB_Cur).l
	bsr.w	PB_SomEscolhe
	bra.w	PB_Painel
.nada:	moveq	#4, d0
.l2:	btst	d0, (PB_Ordem).l
	bne.s	.tem
	dbf	d0, .l2
	rts

PB_SomEscolhe:
	move.b	#SFXID_Selection, (Sound_Index&$FFFFFF).l
	rts
PB_SomMove:
	move.b	#SFXID_MovingCursor, (Sound_Index&$FFFFFF).l
	rts

; ---------------------------------------------------------------- alvo
; d0 = inimigo; Z=0 se existe
PB_TemInimigo:
	movem.l	d0/a0, -(sp)
	addq.w	#5, d0
	bsr.w	PB_Lutador
	tst.w	(a0)
	movem.l	(sp)+, d0/a0
	rts
PB_ValidaAlvo:
	moveq	#0, d0
	move.b	(PB_Alvo).l, d0
	andi.w	#3, d0
	bsr.s	PB_TemInimigo
	bne.s	.f
	moveq	#0, d0
.l:	bsr.s	PB_TemInimigo
	bne.s	.f
	addq.w	#1, d0
	cmpi.w	#4, d0
	bne.s	.l
	moveq	#0, d0
.f:	move.b	d0, (PB_Alvo).l
	rts
; Esquerda e direita trocam o inimigo mirado
PB_TrocaAlvo:
	moveq	#1, d2
	btst	#ButtonRight, d5
	bne.s	.vai
	moveq	#-1, d2
	btst	#ButtonLeft, d5
	beq.s	.f
.vai:	moveq	#0, d0
	move.b	(PB_Alvo).l, d0
	move.w	d0, d1
.l:	add.w	d2, d0
	andi.w	#3, d0
	bsr.s	PB_TemInimigo
	beq.s	.l
	cmp.w	d1, d0
	beq.s	.f
	move.b	d0, (PB_Alvo).l
	bsr.s	PB_SomMove
	bra.w	PB_TudoSujo
.f:	rts

; ---------------------------------------------------------------- painel
PB_EstPainel:
	bsr.s	PB_TrocaAlvo
	jsr	(Mv_Ativo).l			; veículo com as telas do painel: um botão por ação
	beq.s	.janela
	jmp	(Mv_Entrada).l
.janela:
	btst	#ButtonCancel, d5
	bne.w	PB_Volta
	btst	#ButtonCamp, d5
	bne.s	PB_Ataca
	btst	#PB_BtX, d6
	bne.w	PB_AbreMagia
	btst	#ButtonStart, d5
	bne.w	PB_AbreGrupo
	tst.w	(Vehicle_Index).w
	bne.s	.f
	btst	#ButtonSpeak, d5
	bne.s	PB_Defende
	btst	#PB_BtY, d6
	bne.w	PB_AbreCombo
	btst	#PB_BtZ, d6
	bne.w	PB_AbreItem
	btst	#PB_BtMode, d6			; RT no controle de Xbox
	bne.s	PB_RepeteJa
.f:	rts

; Repetir a rodada direto do painel: o mesmo que a primeira linha do menu do grupo
PB_RepeteJa:
	moveq	#0, d4
	bsr.w	PB_GrupoPode
	beq.s	.f
	bsr.w	PB_SomEscolhe
	bra.w	PB_Repete
.f:	rts

PB_Defende:
	moveq	#5, d3
	moveq	#0, d4
	moveq	#6, d2
	bra.w	PB_DaOrdem

PB_Ataca:
	moveq	#0, d0
	move.b	(PB_Cur).l, d0
	bsr.s	PB_OrdemAtaque
	beq.s	.f
	bra.w	PB_DaOrdem
.f:	rts
; Ordem de ataque da casa d0 em d3 (comando), d4 (id), d2 (alvo). Z=1 se não tem arma.
PB_OrdemAtaque:
	movem.l	d0-d1/a0/a2, -(sp)
	bsr.w	PB_Lutador
	movea.l	4(a0), a2
	moveq	#0, d2
	move.b	(PB_Alvo).l, d2
	addq.w	#6, d2
	moveq	#6, d3
	move.b	($FFFFF43D).w, d4
	tst.w	(Vehicle_Index).w
	bne.s	.sim
	moveq	#1, d3
	moveq	#0, d4
	bsr.w	PB_TipoArma
	tst.b	d0
	beq.s	.nao
	cmpi.b	#2, d0
	bne.s	.sim
	moveq	#-1, d2
.sim:	moveq	#1, d1
	bra.s	.f
.nao:	moveq	#0, d1
.f:	movem.l	(sp)+, d0-d1/a0/a2
	rts

; Grava a ordem de quem escolhe: d3 comando, d4 id, d2 alvo. Passa ao próximo.
PB_DaOrdem:
	moveq	#0, d0
	move.b	(PB_Cur).l, d0
	bsr.s	PB_GravaOrdem
	bsr.w	PB_SomEscolhe
	bra.w	PB_Proximo
; Idem para a casa d0, sem avançar
PB_GravaOrdem:
	movem.l	d0-d1/a0, -(sp)
	bset	d0, (PB_Ordem).l
	add.w	d0, d0
	add.w	d0, d0
	lea	(Battle_Command_Data).l, a0
	adda.w	d0, a0
	move.b	d3, (a0)+
	move.b	d4, (a0)+
	move.w	d2, (a0)
	movem.l	(sp)+, d0-d1/a0
	rts

; ---------------------------------------------------------------- listas
PB_AbreLista:				; d0 = estado, lista já montada
	move.b	d0, (PB_Est).l
	clr.b	(PB_Sel).l
	clr.b	(PB_Topo).l
	bsr.w	PB_SomEscolhe
	bra.w	PB_TudoSujo

; a3 = próximo par da lista
PB_Poe:					; d3, d4
	cmpi.b	#44, (PB_N).l
	bcc.s	.f
	move.b	d3, (a3)+
	move.b	d4, (a3)+
	addq.b	#1, (PB_N).l
.f:	rts

PB_AbreMagia:
	bsr.w	PB_AtribCur
	lea	(PB_Lista).l, a3
	clr.b	(PB_N).l
	tst.w	(Vehicle_Index).w
	bne.s	.veic
	moveq	#2, d3
	lea	techs+16(a2), a1
	moveq	#15, d7
.t:	move.b	-(a1), d4
	beq.s	.pt
	bsr.w	PB_Dados
	btst	#4, 2(a0)
	beq.s	.pt
	bsr.s	PB_Poe
.pt:	dbf	d7, .t
	moveq	#3, d3
	lea	skills+8(a2), a1
	moveq	#7, d7
.s:	move.b	-(a1), d4
	beq.s	.ps
	bsr.w	PB_Dados
	btst	#4, 2(a0)
	beq.s	.ps
	bsr.s	PB_Poe
.ps:	dbf	d7, .s
	moveq	#EST_MAGIA, d0
	bra.w	PB_AbreLista
.veic:	moveq	#7, d3
	move.b	skills(a2), d5
	moveq	#0, d4
	moveq	#7, d7
.v:	addq.b	#1, d4
	lsr.b	#1, d5
	bcc.s	.pv
	bsr.s	PB_Poe
.pv:	dbf	d7, .v
	moveq	#EST_MAGIA, d0
	bra.w	PB_AbreLista

; Itens de usar em batalha, repetidos numa linha só. Arma e armadura ficam de fora, mesmo as que têm efeito; a exceção é
; a Psycho Wand na luta contra Zio, que não se vence sem ela.
; Par: casa do inventário + 1 (0 = equipado), id.
PB_AbreItem:
	bsr.w	PB_AtribCur
	moveq	#0, d0
	move.b	(PB_Cur).l, d0
	lea	(Macro_Item_Slot_1).w, a0
	clr.b	(a0,d0.w)
	lea	(PB_Lista).l, a3
	clr.b	(PB_N).l
	lea	equipment(a2), a1
	moveq	#3, d7
.e:	moveq	#0, d3
	move.b	(a1)+, d4
	bsr.s	.usa
	beq.s	.pe
	bsr.w	PB_Poe
.pe:	dbf	d7, .e
	lea	(Inventory).w, a1
	moveq	#0, d7
.i:	move.b	(a1)+, d4
	addq.w	#1, d7
	bsr.s	.usa
	beq.s	.pi
	move.b	d7, d3
	bsr.s	PB_ItemLivre
	bne.s	.pi
	lea	(PB_Lista).l, a0	; já está na lista?
	moveq	#0, d0
	move.b	(PB_N).l, d0
.j:	subq.w	#1, d0
	bmi.s	.novo
	cmp.b	1(a0), d4
	bne.s	.pj
	tst.b	(a0)
	bne.s	.pi
.pj:	addq.l	#2, a0
	bra.s	.j
.novo:	bsr.w	PB_Poe
.pi:	cmpi.w	#40, d7
	bne.s	.i
	moveq	#EST_ITEM, d0
	bra.w	PB_AbreLista
; Z=0 se o item d4 tem efeito e alvo de batalha
.usa:	tst.b	d4
	beq.s	.un
	movem.l	d3, -(sp)
	moveq	#4, d3
	bsr.w	PB_Dados
	movem.l	(sp)+, d3
	tst.b	(a0)
	beq.s	.un
	cmpi.b	#8, $A(a0)
	bcc.s	.ual
	cmpi.b	#ItemID_PsycoWand, d4
	bne.s	.uz
	move.w	(Fighter_Enemy_1+fighter_id).l, d0
	cmpi.w	#EnemyID_Zio, d0
	beq.s	.ual
	cmpi.w	#EnemyID_Zio2, d0
	beq.s	.ual
	cmpi.w	#EnemyID_Zio3, d0
	beq.s	.ual
.uz:	moveq	#0, d0
	rts
.ual:	move.b	2(a0), d0
	andi.b	#$F, d0
.un:	rts
; Z=1 se ninguém mais marcou a casa d3 do inventário
PB_ItemLivre:				; v0.12: a casa e uma pilha; livre enquanto as marcas forem menos que as unidades
	movem.l	d0-d1/a0, -(sp)
	lea	(Macro_Item_Slot_1).w, a0
	moveq	#4, d0
	moveq	#0, d1
.l:	cmp.b	(a0)+, d3
	bne.s	.p
	addq.w	#1, d1
.p:	dbf	d0, .l
	moveq	#0, d0
	move.b	d3, d0
	lea	(It_Qtd-1).l, a0
	cmp.b	(a0,d0.w), d1
	bcs.s	.livre
	moveq	#1, d0
	bra.s	.f
.livre:	moveq	#0, d0
.f:	movem.l	(sp)+, d0-d1/a0
	rts

PB_AbreGrupo:
	lea	(PB_Lista).l, a3
	clr.b	(PB_N).l
	moveq	#0, d3
	moveq	#0, d4
.l:	bsr.w	PB_Poe
	addq.b	#1, d4
	cmpi.b	#4, d4
	bne.s	.l
	moveq	#EST_GRUPO, d0
	bra.w	PB_AbreLista

; par da linha d0 -> d3, d4 (nas magias e veículo, comando e id; nos itens d3 vira 4 e a casa sai em d2)
PB_Par:
	move.l	a0, -(sp)
	lea	(PB_Lista).l, a0
	move.w	d0, d2
	add.w	d2, d2
	adda.w	d2, a0
	move.b	(a0)+, d3
	move.b	(a0), d4
	move.b	d3, d2
	cmpi.b	#EST_ITEM, (PB_Est).l
	bne.s	.c
	moveq	#4, d3
.c:	cmpi.b	#EST_COMBO, (PB_Est).l
	bne.s	.f
	moveq	#8, d3
.f:	movea.l	(sp)+, a0
	rts

; Z=0 se quem tem os atributos a2 pode usar agora d3, d4 (regras de Battle_FillTechList e Battle_FillSkillList)
PB_Pode:
	movem.l	d0-d2/a0-a1, -(sp)
	cmpi.b	#2, d3
	bne.s	.hab
	bsr.w	PB_Dados
	moveq	#0, d0
	move.b	1(a0), d0
	cmp.w	curr_tp(a2), d0
	bhi.s	.nao
	bra.s	.sim
.hab:	cmpi.b	#7, d3
	beq.s	.veic
	cmpi.b	#3, d3
	bne.s	.sim
	bsr.s	PB_Usos
	tst.b	d0
	beq.s	.nao
	bsr.w	PB_Dados
	tst.b	1(a0)
	bpl.s	.sim
	bsr.w	PB_TipoArma
	tst.b	d0
	beq.s	.nao
	bra.s	.sim
.veic:	bsr.s	PB_Usos
	tst.b	d0
	beq.s	.nao
.sim:	moveq	#1, d0
	bra.s	.f
.nao:	moveq	#0, d0
.f:	movem.l	(sp)+, d0-d2/a0-a1
	rts
; d0 = usos que restam da habilidade d4 (d3 = 3) ou do veículo (d3 = 7); a2 = atributos. d1 = posição.
PB_Usos:
	move.l	a0, -(sp)
	moveq	#0, d1
	cmpi.b	#7, d3
	beq.s	.v
	lea	skills(a2), a0
.l:	cmp.b	(a0)+, d4
	beq.s	.ok
	addq.w	#1, d1
	cmpi.w	#8, d1
	bne.s	.l
	moveq	#0, d0
	bra.s	.f
.v:	move.b	skills(a2), d0		; posição = bits ligados abaixo do id
	move.w	d2, -(sp)
	moveq	#1, d2
.vl:	cmp.b	d4, d2
	bcc.s	.vf
	lsr.b	#1, d0
	bcc.s	.vp
	addq.w	#1, d1
.vp:	addq.b	#1, d2
	bra.s	.vl
.vf:	move.w	(sp)+, d2
.ok:	move.w	d1, d0
	add.w	d0, d0
	move.b	curr_skill_uses(a2,d0.w), d0
.f:	movea.l	(sp)+, a0
	rts

; ---------------------------------------------------------------- combos
; d0 = casa, d4 = código do conjunto (bit 7 = habilidade). Z=0 se ela pode entrar no combo agora.
; Mesmas exclusões da base na hora do golpe (estado $CE, técnica selada, TP, usos, arma).
PB_PodeCombo:
	movem.l	d0-d4/a0-a2, -(sp)
	bsr.w	PB_Lutador
	tst.w	(a0)
	beq.s	.nao
	movea.l	4(a0), a2
	move.b	status(a2), d1
	andi.b	#$6E, d1
	bne.s	.nao
	bclr	#7, d4
	bne.s	.hab
	btst	#4, status(a2)
	bne.s	.nao
	moveq	#2, d3
	lea	techs(a2), a1
	moveq	#15, d1
	bra.s	.proc
.hab:	moveq	#3, d3
	lea	skills(a2), a1
	moveq	#7, d1
.proc:	cmp.b	(a1)+, d4
	beq.s	.tem
	dbf	d1, .proc
	bra.s	.nao
.tem:	bsr.w	PB_Pode
	beq.s	.nao
	moveq	#1, d1
	bra.s	.f
.nao:	moveq	#0, d1
.f:	movem.l	(sp)+, d0-d4/a0-a2
	rts

; Casa os d7+1 códigos em a1 com casas distintas. Preenche PB_ComboOrd a partir de a4. Z=0 se deu.
PB_Casa:
	movem.l	d0-d1/d4/d7/a1/a4, -(sp)
	move.b	(a1)+, d4
	moveq	#0, d0
.l:	btst	d0, (PB_Usados).l
	bne.s	.p
	bsr.s	PB_PodeCombo
	beq.s	.p
	bset	d0, (PB_Usados).l
	move.b	d0, (a4)
	tst.w	d7
	beq.s	.sim
	subq.w	#1, d7
	addq.l	#1, a4
	bsr.s	PB_Casa
	bne.s	.sim
	subq.l	#1, a4
	addq.w	#1, d7
	bclr	d0, (PB_Usados).l
.p:	addq.w	#1, d0
	cmpi.w	#5, d0
	bne.s	.l
	moveq	#0, d1
	bra.s	.f
.sim:	moveq	#1, d1
.f:	movem.l	(sp)+, d0-d1/d4/d7/a1/a4
	rts

; Procura um conjunto possível do combo d4. Z=0: PB_ComboOrd e PB_Usados prontos, a1 = conjunto, d7 = participantes - 1
PB_AchaCombo:
	movem.l	d0-d1/a4, -(sp)
	lea	(ComboSetupData).l, a1
	moveq	#0, d1
	move.b	d4, d1
.pula:	subq.w	#1, d1
	beq.s	.aqui
	addq.l	#1, a1			; quantidade
.p2:	cmpi.b	#$FF, (a1)+
	bne.s	.p2
	bra.s	.pula
.aqui:	moveq	#$7F, d7
	and.b	(a1)+, d7
	subq.w	#1, d7
.conj:	cmpi.b	#$FF, (a1)
	beq.s	.nao
	clr.b	(PB_Usados).l
	move.l	#-1, (PB_ComboOrd).l
	lea	(PB_ComboOrd).l, a4
	bsr.w	PB_Casa
	bne.s	.sim
	lea	1(a1,d7.w), a1
	bra.s	.conj
.sim:	moveq	#1, d0
	bra.s	.f
.nao:	moveq	#0, d0
.f:	movem.l	(sp)+, d0-d1/a4
	rts

PB_AbreCombo:
	lea	(PB_Lista).l, a3
	clr.b	(PB_N).l
	move.b	(PB_Combo).l, -(sp)
	move.l	(PB_ComboOrd).l, -(sp)
	moveq	#1, d4
.l:	bsr.s	PB_AchaCombo
	beq.s	.p
	moveq	#8, d3
	bsr.w	PB_Poe
.p:	addq.b	#1, d4
	cmpi.b	#15, d4
	bne.s	.l
	move.l	(sp)+, (PB_ComboOrd).l
	move.b	(sp)+, (PB_Combo).l
	moveq	#EST_COMBO, d0
	bra.w	PB_AbreLista

; Combo d4 escolhido: ordens de todos os participantes
PB_FazCombo:
	bsr.w	PB_AchaCombo
	beq.w	.f
	lea	(PB_ComboOrd).l, a4
	move.l	(a4), -(sp)
	move.b	(PB_Usados).l, d6	; desfaz o que os participantes tinham
	moveq	#4, d0
.d:	btst	d0, d6
	beq.s	.pd
	btst	d0, (PB_Ordem).l
	beq.s	.pd
	bsr.w	PB_Desfaz
.pd:	dbf	d0, .d
	move.l	(sp)+, (a4)
	move.b	d6, (PB_Combo).l
	move.b	d4, (PB_ComboId).l
.o:	moveq	#0, d0
	move.b	(a4)+, d0
	moveq	#2, d3
	move.b	(a1)+, d4
	bclr	#7, d4
	beq.s	.t
	moveq	#3, d3
.t:	bsr.w	PB_Dados
	move.b	2(a0), d1
	andi.b	#$F, d1
	moveq	#6, d2			; alvo padrão da base para "todos"
	cmpi.b	#1, d1
	bne.s	.g
	moveq	#0, d2
	move.b	(PB_Alvo).l, d2
	addq.w	#6, d2
.g:	bsr.w	PB_GravaOrdem
	dbf	d7, .o
	bsr.w	PB_SomEscolhe
	bra.w	PB_Proximo
.f:	rts

; Depois da ordenação dos turnos da base (Battle_OrderTurns). Junta os participantes e guarda a rodada.
PlusBat_Ordem:
	movem.l	d0-d7/a0-a4, -(sp)
	jsr	(Plus_RodadaTrapacas).l
	move.b	#2, (PB_Fase).l
	tst.b	(Battle_Priority).w
	bmi.w	.f			; emboscada ou fuga que falhou: o grupo não age
	lea	(Battle_Command_Data).l, a0
	lea	(PB_UltCmd).l, a1
	moveq	#4, d0
.s:	move.l	(a0)+, (a1)+
	dbf	d0, .s
	lea	(PB_Combo).l, a0
	moveq	#5, d0
.s2:	move.b	(a0)+, (a1)+
	dbf	d0, .s2
	lea	(Macro_Item_Slot_1).w, a0
	moveq	#4, d0
.s3:	move.b	(a0)+, (a1)+
	dbf	d0, .s3
	move.b	#1, (PB_UltTem).l
	move.b	(PB_Combo).l, d6
	beq.s	.f
	lea	-40(sp), sp
	movea.l	sp, a2			; lista nova
	lea	(Battle_Turn_Order).w, a0
	moveq	#0, d5			; 1 = participantes já postos
	moveq	#8, d7
.l:	move.w	(a0), d0
	beq.s	.copia
	subq.w	#1, d0
	cmpi.w	#5, d0
	bcc.s	.copia
	btst	d0, d6
	beq.s	.copia
	tst.b	d5
	bne.s	.p
	moveq	#1, d5
	lea	(PB_ComboOrd).l, a1
	moveq	#3, d4
.o:	move.b	(a1)+, d1
	bmi.s	.p
	ext.w	d1
	addq.w	#1, d1
	lea	(Battle_Turn_Order).w, a3
	moveq	#8, d2
.b:	cmp.w	(a3), d1
	beq.s	.achou
	addq.l	#4, a3
	dbf	d2, .b
	bra.s	.po
.achou:	move.l	(a3), (a2)+
.po:	dbf	d4, .o
	bra.s	.p
.copia:	move.l	(a0), (a2)+
.p:	addq.l	#4, a0
	dbf	d7, .l
	movea.l	sp, a0
	lea	(Battle_Turn_Order).w, a1
	moveq	#8, d7
.v:	move.l	(a0)+, (a1)+
	dbf	d7, .v
	lea	40(sp), sp
.f:	movem.l	(sp)+, d0-d7/a0-a4
	move.w	#1, ($FFFF4140).l
	rts

; ---------------------------------------------------------------- navegação e confirmação
PB_EstLista:
	bsr.w	PB_TrocaAlvo
	tst.b	(PB_N).l
	beq.w	.conf
	moveq	#0, d0
	move.b	(PB_Sel).l, d0
	move.w	d0, d1
	moveq	#0, d2
	move.b	(PB_N).l, d2
	btst	#ButtonUp, d5
	beq.s	.baixo
	subq.w	#1, d0
	bpl.s	.mexe
	move.w	d2, d0
	subq.w	#1, d0
	bra.s	.mexe
.baixo:	btst	#ButtonDown, d5
	beq.s	.conf
	addq.w	#1, d0
	cmp.w	d2, d0
	bcs.s	.mexe
	moveq	#0, d0
.mexe:	cmp.w	d0, d1
	beq.s	.conf
	move.b	d0, (PB_Sel).l
	bsr.w	PB_SomMove
	move.b	#1, (PB_Muda).l
	moveq	#0, d3
	move.b	(PB_Topo).l, d3
	move.w	d3, d4
	cmp.w	d3, d0
	bcc.s	.m1
	move.w	d0, d3
.m1:	move.w	d3, d2
	addq.w	#3, d2
	cmp.w	d2, d0
	bls.s	.m2
	move.w	d0, d3
	subq.w	#3, d3
.m2:	cmp.w	d3, d4
	beq.s	.duas
	move.b	d3, (PB_Topo).l
	bra.w	PB_TudoSujo
.duas:	sub.w	d3, d0
	sub.w	d3, d1
	move.b	(PB_Sujas).l, d2
	bset	d0, d2
	bset	d1, d2
	bset	#4, d2
	move.b	d2, (PB_Sujas).l
	rts
.conf:	btst	#ButtonCancel, d5
	beq.s	.c1
	cmpi.b	#EST_DERROTA, (PB_Est).l
	beq.s	.f
	bsr.w	PB_SomEscolhe
	bra.w	PB_Painel
.c1:	tst.b	(PB_N).l
	beq.s	.f
	andi.b	#ButtonSpeak_Mask|ButtonCamp_Mask, d5
	beq.s	.f
	moveq	#0, d0
	move.b	(PB_Est).l, d0
	cmpi.b	#EST_GRUPO, d0
	beq.w	PB_ConfGrupo
	cmpi.b	#EST_COMBO, d0
	beq.s	.combo
	moveq	#0, d0
	move.b	(PB_Sel).l, d0
	bsr.w	PB_Par
	bsr.w	PB_AtribCur
	bsr.w	PB_Pode
	bne.s	PB_ConfAcao
.f:	rts
.combo:	move.w	d1, d0
	bsr.w	PB_Par
	bra.w	PB_FazCombo

; d3, d4 = ação que pode ser usada; d2 = casa do item
PB_ConfAcao:
	move.b	d3, (PB_AcCmd).l
	move.b	d4, (PB_AcId).l
	move.b	d2, (PB_ItemCasa).l
	bsr.w	PB_Dados
	move.b	2(a0), d1
	andi.b	#$F, d1
	moveq	#6, d2
	cmpi.b	#1, d1
	bne.s	.nini
	moveq	#0, d2
	move.b	(PB_Alvo).l, d2
	addq.w	#6, d2
	bra.s	PB_ConfFim
.nini:	cmpi.b	#4, d1
	beq.s	.ali
	cmpi.b	#6, d1
	beq.s	.ali
	cmpi.b	#8, d1
	bne.s	PB_ConfFim
.ali:	tst.b	(Current_Party_Slot_2).w	; sozinho: a base zera o alvo e usa em si
	bpl.s	.esc
	moveq	#6, d2
	andi.w	#$FF, d2
	bra.s	PB_ConfFim
.esc:	move.b	(PB_Est).l, (PB_EstAnt).l
	move.b	#EST_ALIADO, (PB_Est).l
	move.b	(PB_Cur).l, (PB_Aliado).l
	bsr.w	PB_SomEscolhe
	bra.w	PB_TudoSujo
; d2 = alvo
PB_ConfFim:
	moveq	#0, d3
	move.b	(PB_AcCmd).l, d3
	move.b	(PB_AcId).l, d4
	cmpi.b	#4, d3
	bne.s	.ni
	moveq	#0, d0
	move.b	(PB_Cur).l, d0
	lea	(Macro_Item_Slot_1).w, a0
	move.b	(PB_ItemCasa).l, (a0,d0.w)
	bsr.w	PB_IndiceItem
.ni:	cmpi.b	#7, d3
	bne.s	.nv
	bsr.w	PB_AtribCur		; a base desconta o uso por esta posição
	bsr.w	PB_Usos
	move.w	d1, (Battle_Char_Comd_Index).l
.nv:	bra.w	PB_DaOrdem

; Sem macro, a base gasta o item pela posição do cursor na lista dela: equipados primeiro, depois o inventário inteiro.
; d0 = casa de quem usa; a casa do inventário + 1 já está em Macro_Item_Slot_n (0 = equipado, que não se gasta).
PB_IndiceItem:
	movem.l	d0-d2/a0-a1, -(sp)
	moveq	#0, d1
	lea	(Macro_Item_Slot_1).w, a0
	move.b	(a0,d0.w), d1
	beq.s	.f
	subq.w	#1, d1
	bsr.w	PB_Lutador
	movea.l	4(a0), a0
	lea	equipment(a0), a0
	moveq	#3, d2
.e:	tst.b	(a0)+
	beq.s	.p
	addq.w	#1, d1
.p:	dbf	d2, .e
	add.w	d0, d0
	lea	(Battle_Item_Index).l, a1
	move.w	d1, (a1,d0.w)
.f:	movem.l	(sp)+, d0-d2/a0-a1
	rts

; Escolha do aliado: esquerda e direita na ordem da tela
PB_OrdemTela:
	dc.b	3, 1, 0, 2, 4		; casas, da esquerda para a direita
	even
PB_EstAliado:
	btst	#ButtonCancel, d5
	beq.s	.nb
	move.b	(PB_EstAnt).l, (PB_Est).l
	clr.w	(Target_Cursor).w
	bsr.w	PB_SomEscolhe
	bra.w	PB_TudoSujo
.nb:	moveq	#1, d2
	btst	#ButtonRight, d5
	bne.s	.vai
	moveq	#-1, d2
	btst	#ButtonLeft, d5
	beq.s	.conf
.vai:	moveq	#0, d0
	lea	PB_OrdemTela(pc), a1
.ac:	move.b	(a1,d0.w), d1
	cmp.b	(PB_Aliado).l, d1
	beq.s	.anda
	addq.w	#1, d0
	bra.s	.ac
.anda:	add.w	d2, d0
	bpl.s	.a1
	moveq	#4, d0
.a1:	cmpi.w	#5, d0
	bcs.s	.a2
	moveq	#0, d0
.a2:	moveq	#0, d3
	move.b	(a1,d0.w), d3
	exg	d0, d3
	bsr.w	PB_Lutador
	exg	d0, d3
	tst.w	(a0)
	beq.s	.anda
	move.b	d3, (PB_Aliado).l
	bsr.w	PB_SomMove
	bra.w	PB_TudoSujo
.conf:	andi.b	#ButtonSpeak_Mask|ButtonCamp_Mask, d5
	beq.s	.f
	bsr.s	PB_AliadoServe
	beq.s	.f
	moveq	#0, d2
	move.b	(PB_Aliado).l, d2
	addq.w	#1, d2
	clr.w	(Target_Cursor).w
	bra.w	PB_ConfFim
.f:	rts
; Z=0 se o aliado mirado é do tipo que a ação aceita (loc_DA4)
PB_AliadoServe:
	movem.l	d0-d4/a0-a1, -(sp)
	move.b	(PB_AcCmd).l, d3
	move.b	(PB_AcId).l, d4
	bsr.w	PB_Dados
	move.b	2(a0), d1
	andi.b	#$F, d1
	moveq	#0, d0
	move.b	(PB_Aliado).l, d0
	bsr.w	PB_Lutador
	movea.l	4(a0), a0
	moveq	#1, d2
	cmpi.b	#4, d1
	bne.s	.n4
	cmpi.w	#5, profession(a0)
	bne.s	.f
	moveq	#0, d2
	bra.s	.f
.n4:	cmpi.b	#6, d1
	bne.s	.f
	cmpi.w	#5, profession(a0)
	beq.s	.f
	moveq	#0, d2
.f:	tst.b	d2
	movem.l	(sp)+, d0-d4/a0-a1
	rts

; ---------------------------------------------------------------- menu do grupo
; Z=0 se a opção d4 vale agora
PB_GrupoPode:
	move.l	d0, -(sp)
	moveq	#1, d0
	tst.b	d4
	bne.s	.n0
	move.b	(PB_UltTem).l, d0
	bra.s	.f
.n0:	cmpi.b	#2, d4
	bne.s	.f
	moveq	#0, d0
	tst.w	(Vehicle_Index).w
	bne.s	.f
	tst.b	(Current_Party_Slot_2).w
	bmi.s	.f
	moveq	#1, d0
.f:	tst.b	d0
	movem.l	(sp)+, d0
	rts
PB_ConfGrupo:
	move.b	(PB_Sel).l, d4
	bsr.s	PB_GrupoPode
	bne.s	.vai
	rts
.vai:	bsr.w	PB_SomEscolhe
	tst.b	d4
	beq.w	PB_Repete
	cmpi.b	#1, d4
	beq.s	PB_AtaqueGeral
; macros e fuga: as rotinas da base, com as ordens dadas até aqui descartadas
	move.w	d4, d7
	moveq	#4, d0
.l:	btst	d0, (PB_Ordem).l
	beq.s	.p
	bsr.w	PB_Desfaz
.p:	dbf	d0, .l
	bsr.w	PB_FechaTela
	moveq	#1, d1
	moveq	#$A, d0
	cmpi.b	#2, d7
	beq.s	.g
	moveq	#2, d1
	moveq	#$C, d0
.g:	clr.b	(PB_Fase).l
	move.w	d1, (Battle_Main_Option_Index).l
	move.w	d0, (Battle_Routine).l
	clr.w	(Battle_Total_Comd_Input).l
	rts

; Quem não tem arma defende
PB_AtaqueGeral:
	moveq	#0, d0
.l:	bsr.w	PB_Apto
	bne.s	.p
	bsr.w	PB_Desfaz
	bsr.s	PB_AtaqueOuDefesa
.p:	tst.w	(Vehicle_Index).w
	bne.w	PB_Comeca
	addq.w	#1, d0
	cmpi.w	#5, d0
	bne.s	.l
	bra.w	PB_Comeca
PB_AtaqueOuDefesa:
	bsr.w	PB_OrdemAtaque
	bne.s	.g
	moveq	#5, d3
	moveq	#0, d4
	moveq	#6, d2
.g:	bra.w	PB_GravaOrdem

; Repete as ordens da última rodada. O que não dá mais (TP, usos, item acabado) vira ataque; alvo morto vira o mirado.
PB_Repete:
	moveq	#0, d0
	move.b	(PB_UltCombo).l, d6
.l:	bsr.w	PB_Apto
	beq.s	.apto
	bclr	d0, d6
	beq.s	.pp
	moveq	#0, d6			; falta um participante: sem garantia
.pp:	bra.w	.p
.apto:	bsr.w	PB_Desfaz
	bsr.w	PB_Lutador
	movea.l	4(a0), a2
	move.w	d0, d1
	add.w	d1, d1
	add.w	d1, d1
	lea	(PB_UltCmd).l, a1
	adda.w	d1, a1
	moveq	#0, d3
	move.b	(a1)+, d3
	move.b	(a1)+, d4
	move.w	(a1), d2
	cmpi.b	#7, d3
	bhi.s	.atq
	cmpi.b	#6, d3
	bcs.s	.pe
	tst.w	(Vehicle_Index).w	; ordem de veículo só vale no veículo, e a dele só nele
	beq.s	.atq
	bra.s	.tipo
.pe:	tst.w	(Vehicle_Index).w
	bne.s	.atq
.tipo:	tst.b	d3
	beq.s	.atq
	cmpi.b	#1, d3
	beq.s	.atq
	cmpi.b	#6, d3
	beq.s	.atq
	cmpi.b	#4, d3
	beq.s	.item
	cmpi.b	#5, d3
	beq.s	.g
	bsr.w	PB_Sabe
	beq.s	.atq
	bsr.w	PB_Pode
	bne.s	.alvo
.atq:	btst	d0, d6			; so perde a garantia se quem volta ao ataque era do combo (v0.12: antes, qualquer um que atacasse a desfazia)
	beq.s	.atq2
	moveq	#0, d6
.atq2:	bsr.w	PB_AtaqueRepete
	bra.s	.p
.item:	bsr.w	PB_AchaItem
	beq.s	.atq
.alvo:	bsr.w	PB_Dados
	move.b	2(a0), d1
	andi.b	#$F, d1
	cmpi.b	#1, d1
	bne.s	.g
	cmpi.w	#6, d2
	bcs.s	.g
	cmpi.w	#9, d2
	bhi.s	.g
	move.w	d0, d1
	move.w	d2, d0
	subq.w	#6, d0
	bsr.w	PB_TemInimigo
	bne.s	.vivo
	move.b	(PB_Alvo).l, d0
	move.w	d0, d2
	addq.w	#6, d2
.vivo:	move.w	d1, d0
.g:	bsr.w	PB_GravaOrdem
	cmpi.b	#7, d3
	bne.s	.p
	bsr.w	PB_Usos
	move.w	d1, (Battle_Char_Comd_Index).l
	moveq	#0, d0
.p:	tst.w	(Vehicle_Index).w
	bne.s	.fim
	addq.w	#1, d0
	cmpi.w	#5, d0
	bne.w	.l
.fim:	tst.b	d6
	beq.s	.sem
	lea	(PB_UltCombo).l, a0
	lea	(PB_Combo).l, a1
	moveq	#5, d0
.c:	move.b	(a0)+, (a1)+
	dbf	d0, .c
	bra.w	PB_Comeca
.sem:	clr.b	(PB_Combo).l
	bra.w	PB_Comeca
; ataque que mantém o alvo da rodada passada, se ele ainda está lá
PB_AtaqueRepete:
	movem.l	d1/d5, -(sp)
	move.b	(PB_Alvo).l, d5
	cmpi.w	#6, d2
	bcs.s	.a
	cmpi.w	#9, d2
	bhi.s	.a
	move.w	d0, d1
	move.w	d2, d0
	subq.w	#6, d0
	bsr.w	PB_TemInimigo
	beq.s	.b
	move.b	d0, (PB_Alvo).l
.b:	move.w	d1, d0
.a:	bsr.w	PB_AtaqueOuDefesa
	move.b	d5, (PB_Alvo).l
	movem.l	(sp)+, d1/d5
	rts
; Z=0 se a2 ainda conhece a ação d3, d4 (o grupo pode ter mudado entre batalhas)
PB_Sabe:
	movem.l	d0/a0, -(sp)
	cmpi.b	#7, d3
	beq.s	.sim
	lea	techs(a2), a0
	moveq	#15, d0
	cmpi.b	#2, d3
	beq.s	.l
	lea	skills(a2), a0
	moveq	#7, d0
.l:	cmp.b	(a0)+, d4
	beq.s	.sim
	dbf	d0, .l
	moveq	#0, d0
	bra.s	.f
.sim:	moveq	#1, d0
.f:	movem.l	(sp)+, d0/a0
	rts
; Item d4 para a casa d0: equipado (a rodada passada não marcou casa) ou o primeiro livre do inventário. Z=0 se há.
PB_AchaItem:
	movem.l	d0-d3/a0-a1, -(sp)
	lea	(PB_UltItem).l, a0
	tst.b	(a0,d0.w)
	bne.s	.inv
	lea	equipment(a2), a0
	moveq	#3, d1
.e:	cmp.b	(a0)+, d4
	beq.s	.sim
	dbf	d1, .e
	bra.s	.nao
.inv:	lea	(Inventory).w, a0
	moveq	#0, d3
.i:	addq.b	#1, d3
	cmp.b	(a0)+, d4
	bne.s	.p
	bsr.w	PB_ItemLivre
	bne.s	.p
	lea	(Macro_Item_Slot_1).w, a1
	move.b	d3, (a1,d0.w)
	bsr.w	PB_IndiceItem
	bra.s	.sim
.p:	cmpi.b	#40, d3
	bne.s	.i
.nao:	moveq	#0, d1
	bra.s	.f
.sim:	moveq	#1, d1
.f:	movem.l	(sp)+, d0-d3/a0-a1
	rts

; ---------------------------------------------------------------- desenho da janela
; Ação sob o cursor -> PB_AcCmd, PB_AcId
PB_AcaoAtual:
	moveq	#0, d3
	moveq	#0, d4
	moveq	#0, d0
	move.b	(PB_Est).l, d0
	cmpi.b	#EST_ALIADO, d0
	beq.s	.fica
	cmpi.b	#EST_PAINEL, d0
	beq.s	.atq
	cmpi.b	#EST_GRUPO, d0
	bne.s	.lista
	cmpi.b	#1, (PB_Sel).l
	bne.s	.g
.atq:	moveq	#1, d3
	tst.w	(Vehicle_Index).w
	beq.s	.g
	moveq	#6, d3
	bra.s	.g
.lista:	cmpi.b	#EST_DERROTA, d0
	bcc.s	.g
	tst.b	(PB_N).l
	beq.s	.g
	move.b	(PB_Sel).l, d0
	bsr.w	PB_Par
.g:	move.b	d3, (PB_AcCmd).l
	move.b	d4, (PB_AcId).l
.fica:	rts

; Z=0 se a ação atual pede um inimigo só
PB_UmAlvo:
	movem.l	d0-d4/a0/a2, -(sp)
	moveq	#0, d1
	move.b	(PB_AcCmd).l, d3
	beq.s	.f
	move.b	(PB_AcId).l, d4
	cmpi.b	#6, d3
	beq.s	.sim
	cmpi.b	#1, d3
	bne.s	.dad
	bsr.w	PB_AtribCur
	bsr.w	PB_TipoArma
	cmpi.b	#1, d0
	bne.s	.f
	bra.s	.sim
.dad:	bsr.w	PB_Dados
	beq.s	.f
	move.b	2(a0), d0
	andi.b	#$F, d0
	cmpi.b	#1, d0
	bne.s	.f
.sim:	moveq	#1, d1
.f:	tst.b	d1
	movem.l	(sp)+, d0-d4/a0/a2
	rts

; Uma vez por quadro com a janela aberta: etiquetas, cursor e até duas linhas de texto
PB_Quadro:
	move.b	(PB_Est).l, d0
	cmpi.b	#EST_PAINEL, d0
	bcs.w	.f
	cmpi.b	#EST_DERROTA, d0
	beq.w	.linhas
	tst.b	(PB_Muda).l
	beq.s	.cur
	clr.b	(PB_Muda).l
	bsr.w	PB_AcaoAtual
	bsr.w	PB_Etiquetas
.cur:	lea	(Target_Cursor).w, a4
	cmpi.b	#EST_ALIADO, (PB_Est).l
	bne.s	.ini
	move.w	(a4), d0
	andi.w	#$FF, d0
	cmpi.w	#$18, d0
	beq.s	.xa
	move.w	#$18, (a4)
.xa:	moveq	#0, d0
	move.b	(PB_Aliado).l, d0
	add.w	d0, d0
	lea	PB_XCarta(pc), a0
	move.w	(a0,d0.w), $2C(a4)
	bra.s	.linhas
.ini:	bsr.w	PB_UmAlvo
	bne.s	.um
	clr.w	(a4)
	bra.s	.linhas
.um:	move.w	(a4), d0
	andi.w	#$FF, d0
	cmpi.w	#$C, d0
	beq.s	.xi
	move.w	#$C, (a4)
.xi:	moveq	#5, d0
	add.b	(PB_Alvo).l, d0
	bsr.w	PB_Lutador
	move.w	$C(a0), $2C(a4)
.linhas:
	tst.b	(PB_Mapear).l
	beq.s	.mapa
	bsr.w	PB_Mapeia
.mapa:	lea	(PB_BUF).l, a4
	moveq	#1, d6
.dl:	move.b	(PB_Sujas).l, d0
	beq.s	.f
	moveq	#0, d7
.ac:	btst	d7, d0
	bne.s	.acha
	addq.w	#1, d7
	bra.s	.ac
.acha:	bclr	d7, (PB_Sujas).l
	bset	d7, (PB_Mapear).l
	movem.l	d6/a4, -(sp)
	bsr.s	PB_Linha
	movem.l	(sp)+, d6/a4
	move.l	a4, d0
	lsr.l	#1, d0
	move.w	d7, d1
	mulu.w	#PB_LARG*32, d1
	addi.w	#PB_TILE*32, d1
	move.w	#PB_LARG*16, d2
	jsr	(QueueDMACommands).l
	lea	PB_LARG*32(a4), a4
	dbf	d6, .dl
.f:	rts
PB_XCarta:
	dc.w	$120, $E8, $158, $B0, $190

; Compõe a linha d7 no buffer a4
PB_Linha:
	movem.l	d7, -(sp)
	movea.l	a4, a1
	moveq	#0, d0
	move.b	(PB_Est).l, d0
	add.w	d0, d0
	lea	.tab(pc), a0
	adda.w	(a0,d0.w), a0
	jsr	(a0)
	movem.l	(sp)+, d7
	rts
.tab:	dc.w	PB_LimpaBuf-.tab
	dc.w	PB_LimpaBuf-.tab
	dc.w	PB_LinPainel-.tab
	dc.w	PB_LinLista-.tab
	dc.w	PB_LinLista-.tab
	dc.w	PB_LinLista-.tab
	dc.w	PB_LinLista-.tab
	dc.w	PB_LinAliado-.tab
	dc.w	PB_LinLista-.tab

; Nome de quem está na casa d2, em x d0 e cor d1
PB_NomeCasa:
	movem.l	d2/a0, -(sp)
	exg	d0, d2
	bsr.w	PB_Lutador
	exg	d0, d2
	movea.l	4(a0), a0
	bsr.w	PB_Texto
	movem.l	(sp)+, d2/a0
	rts

; Eficácia contra o alvo, em x d0. A ação é a de PB_AcCmd/PB_AcId.
PB_PoeEfic:
	tst.b	(Opc_Eficacia).l
	beq.s	.f
	move.w	d0, -(sp)
	moveq	#0, d0
	move.b	(PB_Alvo).l, d0
	bsr.w	PB_Classe
	move.w	d0, d2
	move.w	(sp)+, d0
	tst.w	d2
	bmi.s	.f
	lea	(PB_CorEfic).l, a0
	moveq	#0, d1
	move.b	(a0,d2.w), d1
	addi.w	#PB_T_Imune, d2
	bra.w	PB_TextoN
.f:	rts

PB_LinPainel:
	bsr.w	PB_LimpaBuf
	tst.w	d7
	bne.s	.cmds
; "Chaz > Xanafalgue   Fraco"
	tst.w	(Vehicle_Index).w
	bne.s	.sn
	moveq	#4, d0
	moveq	#11, d1
	moveq	#0, d2
	move.b	(PB_Cur).l, d2
	bsr.s	PB_NomeCasa
.sn:	bsr.w	PB_AtribCur
	bsr.w	PB_TipoArma
	moveq	#PB_T_SemArma, d2
	tst.b	d0
	beq.s	.txt
	moveq	#PB_T_Todos, d2
	cmpi.b	#2, d0
	beq.s	.txt
	moveq	#0, d0
	move.b	(PB_Alvo).l, d0
	addq.w	#5, d0
	bsr.w	PB_Lutador
	movea.l	4(a0), a0
	move.w	$68(a0), d0
	lea	(EnemyNames).l, a0
	jsr	(Battle_GetOffsetByID_FE_Delim).l
	ifdef Plus_TextoA0
	jsr	(Plus_TextoA0).l
	endif
	moveq	#44, d0
	moveq	#15, d1
	bsr.w	PB_Texto
	bra.s	.ef
.txt:	moveq	#44, d0
	moveq	#2, d1
	bsr.w	PB_TextoN
.ef:	move.w	#176, d0
	bra.w	PB_PoeEfic
; duas colunas de botões
.cmds:	move.w	d7, d3
	subq.w	#1, d3
	add.w	d3, d3
	moveq	#4, d0
	bsr.s	.um
	addq.w	#1, d3
	moveq	#112, d0
.um:	lea	PB_Botoes(pc), a2
	tst.w	(Vehicle_Index).w
	beq.s	.u1
	lea	PB_BotoesVeic(pc), a2
.u1:	move.w	d3, d2
	add.w	d2, d2
	adda.w	d2, a2
	moveq	#0, d2
	move.b	(a2)+, d2
	beq.s	.uf
	move.w	d0, -(sp)
	moveq	#11, d1
	tst.b	(Opc_Controle).l		; Xbox: o nome do botão de lá
	bne.s	.md
	cmpi.b	#PB_T_START, d2
	bcc.s	.md
	move.b	.xbox-1(pc,d2.w), d2
.md:	bsr.w	PB_TextoN
	move.w	(sp)+, d0
	addi.w	#14, d0
	cmpi.b	#PB_T_START, d2
	bne.s	.u2
	addi.w	#16, d0
.u2:	moveq	#0, d2
	move.b	(a2), d2
	moveq	#15, d1
	bsr.w	PB_TextoN
.uf:	rts
.xbox:	dc.b	PB_T_X, PB_T_B, PB_T_A, PB_T_Y, PB_T_LB, PB_T_RB
PB_Botoes:
	dc.b	PB_T_A, PB_T_Atacar, PB_T_X, PB_T_Magias
	dc.b	PB_T_B, PB_T_Voltar, PB_T_Y, PB_T_Combos
	dc.b	PB_T_C, PB_T_Defender, PB_T_Z, PB_T_Itens
	dc.b	PB_T_START, PB_T_Grupo, PB_T_Setas, PB_T_Alvo
PB_BotoesVeic:
	dc.b	PB_T_A, PB_T_Atacar, PB_T_X, PB_T_Opcoes
	dc.b	PB_T_START, PB_T_Grupo, PB_T_Setas, PB_T_Alvo
	dc.b	0, 0, 0, 0
	dc.b	0, 0, 0, 0

; Lista: 4 linhas e a descrição
PB_LinLista:
	cmpi.w	#4, d7
	beq.w	PB_LinDesc
	moveq	#0, d3
	move.b	(PB_Topo).l, d3
	add.w	d7, d3			; item da linha
	move.l	#$EEEEEEEE, d0
	cmp.b	(PB_Sel).l, d3
	bne.s	.fundo
	cmp.b	(PB_N).l, d3
	bcc.s	.fundo
	move.l	#$99999999, d0
	tst.w	(Vehicle_Index).w
	beq.s	.fundo
	move.l	#$CCCCCCCC, d0
.fundo:	bsr.w	PB_LimpaBufCor
	cmp.b	(PB_N).l, d3
	bcs.s	.tem
	or.b	(PB_N).l, d3
	bne.s	.nv
	moveq	#PB_T_Vazio, d2
	cmpi.b	#EST_COMBO, (PB_Est).l
	bne.s	.v1
	moveq	#PB_T_SemCombo, d2
.v1:	moveq	#8, d0
	moveq	#2, d1
	bra.w	PB_TextoN
.nv:	rts
.tem:	move.w	d3, d7
	cmpi.b	#EST_DERROTA, (PB_Est).l
	beq.w	.derrota
	cmpi.b	#EST_GRUPO, (PB_Est).l
	beq.w	.grupo
	move.w	d7, d0
	bsr.w	PB_Par
	bsr.w	PB_AtribCur
	moveq	#15, d1
	bsr.w	PB_Pode
	bne.s	.cor
	bsr.w	PB_CorNao
.cor:	bsr.w	PB_NomeAcao
	moveq	#8, d0
	bsr.w	PB_Texto
	cmpi.b	#EST_COMBO, (PB_Est).l
	beq.w	.combo
; custo
	cmpi.b	#2, d3
	bne.s	.usos
	bsr.w	PB_Dados
	move.w	#112, d0
	move.w	d1, -(sp)
	moveq	#10, d1
	moveq	#PB_T_TP, d2
	bsr.w	PB_TextoN
	move.w	(sp)+, d1
	moveq	#0, d2
	move.b	1(a0), d2
	move.w	#128, d0
	bsr.w	PB_Numero
	bra.s	.efic
.usos:	cmpi.b	#4, d3
	beq.s	.quant
	move.w	d1, -(sp)
	bsr.w	PB_Usos
	moveq	#0, d2
	move.b	d0, d2
	move.w	(sp)+, d1
	move.w	#128, d0
	bsr.w	PB_Numero
	addq.w	#4, d0
	moveq	#PB_T_Usos, d2
	bsr.w	PB_TextoN
	bra.s	.efic
.quant:	tst.b	d2
	bne.s	.conta
	move.w	#112, d0
	moveq	#PB_T_Equipado, d2
	bsr.w	PB_TextoN
	bra.s	.efic
.conta:	jsr	(PB_ItemSobra).l	; quantos livres na mochila
	moveq	#4, d3
	move.w	d2, -(sp)
	move.w	#120, d0
	moveq	#PB_T_Vezes, d2
	bsr.w	PB_TextoN
	move.w	(sp)+, d2
	move.w	#128, d0
	bsr.w	PB_Numero
.efic:	move.w	#176, d0
; a eficácia desta linha, não a da escolhida
.ef2:	move.w	(PB_AcCmd).l, -(sp)
	move.b	d3, (PB_AcCmd).l
	move.b	d4, (PB_AcId).l
	bsr.w	PB_PoeEfic
	move.w	(sp)+, (PB_AcCmd).l
	rts
.combo:	move.l	(PB_ComboOrd).l, -(sp)	; participantes
	movem.l	d3-d4/a1, -(sp)
	bsr.w	PB_AchaCombo
	movem.l	(sp)+, d3-d4/a1
	lea	(PB_ComboOrd).l, a3
	moveq	#88, d0
	moveq	#3, d5
.cn:	moveq	#0, d2
	move.b	(a3)+, d2
	bmi.s	.cf
	moveq	#10, d1
	bsr.w	PB_NomeCasa
	addq.w	#4, d0
	dbf	d5, .cn
.cf:	move.l	(sp)+, (PB_ComboOrd).l
	move.w	#184, d0
	bra.s	.ef2
.grupo:	move.b	d7, d4
	moveq	#15, d1
	bsr.w	PB_GrupoPode
	bne.s	.g1
	bsr.w	PB_CorNao
.g1:	moveq	#PB_T_Repetir, d2
	add.w	d7, d2
	moveq	#8, d0
	bra.w	PB_TextoN
.derrota:
	moveq	#PB_T_DeNovo, d2
	add.w	d7, d2
	moveq	#15, d1
	moveq	#8, d0
	bra.w	PB_TextoN

; d1 = cor de quem não pode ser usado: preto na linha escolhida, cinza escuro nas outras (d7 = item)
PB_CorNao:
	moveq	#3, d1
	cmp.b	(PB_Sel).l, d7
	bne.s	.f
	moveq	#1, d1
.f:	rts

; Descrição da ação escolhida
PB_LinDesc:
	bsr.w	PB_LimpaBuf
	tst.b	(PB_N).l
	bne.s	.cheia
	rts
.cheia:	moveq	#0, d0
	move.b	(PB_Sel).l, d0
	cmpi.b	#EST_DERROTA, (PB_Est).l
	bne.s	.nd
	addi.w	#PB_T_DescDeNovo, d0
	bra.s	.txt
.nd:	cmpi.b	#EST_GRUPO, (PB_Est).l
	bne.s	.acao
	addi.w	#PB_T_DescRepetir, d0
.txt:	move.w	d0, d2
	moveq	#4, d0
	moveq	#10, d1
	bra.w	PB_TextoN
.acao:	bsr.w	PB_Par
	bra.w	PB_Descreve

; Aliado: a ação, o nome e o HP de quem recebe, e a descrição ou o motivo de não servir
PB_LinAliado:
	bsr.w	PB_LimpaBuf
	move.b	(PB_AcCmd).l, d3
	move.b	(PB_AcId).l, d4
	tst.w	d7
	bne.s	.n0
	bsr.w	PB_NomeAcao
	moveq	#8, d0
	moveq	#15, d1
	bsr.w	PB_Texto
	addq.w	#8, d0
	moveq	#2, d1
	moveq	#PB_T_EmQuem, d2
	bra.w	PB_TextoN
.n0:	cmpi.w	#2, d7
	bne.s	.n2
	moveq	#0, d2
	move.b	(PB_Aliado).l, d2
	moveq	#8, d0
	moveq	#11, d1
	bsr.w	PB_NomeCasa
	move.w	d2, d0
	bsr.w	PB_Lutador
	movea.l	4(a0), a2
	moveq	#64, d0
	moveq	#10, d1
	moveq	#PB_T_HP, d2
	bsr.w	PB_TextoN
	moveq	#80, d0
	moveq	#15, d1
	move.w	curr_hp(a2), d2
	bsr.w	PB_Numero
	addq.w	#1, d0
	moveq	#2, d1
	moveq	#PB_T_Barra, d2
	bsr.w	PB_TextoN
	move.w	max_hp(a2), d2
	bra.w	PB_Numero
.n2:	cmpi.w	#4, d7
	bne.s	.f
	bsr.w	PB_AliadoServe
	bne.w	PB_Descreve
	moveq	#4, d0
	moveq	#12, d1
	moveq	#PB_T_NaoServe, d2
	bra.w	PB_TextoN
.f:	rts

; Descrição da ação d3, d4 na linha a1. Usa as tabelas da frente de textos quando existem:
; dc.l EN, PT por ID a partir de 1, texto no charset dos menus com fim $FE ou $FF, ponteiro 0 = sem texto.
; Sem elas, ou sem texto, monta a frase a partir dos dados da ação: efeito, elemento, alvo e poder.
PB_Descreve:
	movem.l	d3-d4/a0/a2, -(sp)
	andi.w	#$FF, d4
	bsr.w	PB_DescTab
	beq.s	.gera
	moveq	#4, d0
	moveq	#10, d1
	bsr.w	PB_Texto
	bra.w	.f
.gera:	bsr.w	PB_Dados
	beq.w	.f
	movea.l	a0, a2
	moveq	#4, d0
	moveq	#10, d1
	moveq	#0, d2
	move.b	(a2), d2
	cmpi.b	#1, d2
	bne.s	.efeito
	moveq	#0, d2			; dano: "Dano de fogo"
	move.b	5(a2), d2
	cmpi.b	#$10, d2
	bcs.s	.el
	moveq	#0, d2
.el:	addi.w	#PB_T_Dano, d2
	bsr.w	PB_TextoN
	bra.s	.alvo
.efeito:
	cmpi.b	#$2B, d2
	bhi.s	.alvo
	lea	(PB_EfeitoTexto).l, a0
	move.b	(a0,d2.w), d2
	bsr.w	PB_TextoN
.alvo:	addq.w	#8, d0
	moveq	#2, d1
	moveq	#0, d2
	move.b	2(a2), d2
	andi.w	#$F, d2
	cmpi.b	#9, d2
	bhi.s	.poder
	addi.w	#PB_T_Alvo0, d2
	bsr.w	PB_TextoN
.poder:	cmpi.b	#8, d3
	beq.s	.f
	moveq	#0, d3
	move.b	3(a2), d3
	beq.s	.f
	move.b	(a2), d2
	cmpi.b	#1, d2
	beq.s	.pp
	cmpi.b	#$12, d2
	bne.s	.f
.pp:	addq.w	#8, d0
	moveq	#PB_T_Poder, d2
	bsr.w	PB_TextoN
	addq.w	#4, d0
	moveq	#15, d1
	move.w	d3, d2
	bsr.w	PB_Numero
.f:	movem.l	(sp)+, d3-d4/a0/a2
	rts
; d3, d4 = ação -> a0 = descrição, Z=1 se não há. d0 estragado
PB_DescTab:
	ifdef Plus_DescTecnica
	lea	(Plus_DescTecnica).l, a0
	cmpi.b	#2, d3
	beq.s	.pega
	endif
	ifdef Plus_DescHabilidade
	lea	(Plus_DescHabilidade).l, a0
	cmpi.b	#3, d3
	beq.s	.pega
	endif
	ifdef Plus_DescItem
	lea	(Plus_DescItem).l, a0
	cmpi.b	#4, d3
	beq.s	.pega
	endif
	moveq	#0, d0
	rts
.pega:	move.w	d4, d0
	subq.w	#1, d0
	mulu.w	#12, d0
	adda.w	d0, a0
	jsr	(Opc_Par).l
	move.l	a0, d0
	rts

; ---------------------------------------------------------------- grupo visível durante a rodada
; Costas do grupo pintadas no fim do quadro, só nas células vazias do plano A, e retiradas no começo do quadro seguinte.
; O código da base nunca as vê: apaga, desenha e copia o plano como se o grupo não estivesse lá.
PB_CostasPos:
	dc.w	$87A2, $8796, $87AE, $878A, $87BA

PlusBat_Despinta:
	tst.b	(PB_TemPint).l
	beq.w	.f
	movem.l	d0-d7/a0-a3, -(sp)
	clr.b	(PB_TemPint).l
	lea	(PB_Pintura).l, a2
	lea	($FFFF3000).l, a0
	lea	PB_CostasPos(pc), a3
	moveq	#4, d7
.casa:	movea.w	(a3)+, a1
	moveq	#5, d6
.lin:	move.b	(a2), d3
	bne.s	.tem
	addq.l	#1, a2
	lea	12(a0), a0
	lea	$80(a1), a1
	bra.s	.pl
.tem:	clr.b	(a2)+
	addq.b	#1, d3			; $FF = a linha toda veio do mapa
	bne.s	.partes
	movem.l	(a0)+, d0-d2
	cmp.l	(a1), d0
	bne.s	.desvia
	cmp.l	4(a1), d1
	bne.s	.desvia
	cmp.l	8(a1), d2
	bne.s	.desvia
	moveq	#0, d0
	move.l	d0, (a1)+
	move.l	d0, (a1)+
	move.l	d0, (a1)+
	lea	$74(a1), a1
	dbf	d6, .lin
	dbf	d7, .casa
	bra.s	.pronto
.desvia:
	lea	-12(a0), a0		; a base escreveu por cima de parte da linha: célula a célula
	moveq	#$3F+1, d3
.partes:
	subq.b	#1, d3
	moveq	#5, d5
.col:	lsr.b	#1, d3
	bcc.s	.pc
	move.w	(a0), d0
	cmp.w	(a1), d0
	bne.s	.pc
	clr.w	(a1)
.pc:	addq.l	#2, a0
	addq.l	#2, a1
	dbf	d5, .col
	lea	$74(a1), a1
.pl:	dbf	d6, .lin
	dbf	d7, .casa
.pronto:
	movem.l	(sp)+, d0-d7/a0-a3
.f:	rts

PB_Pinta:
	cmpi.b	#2, (PB_Fase).l
	bne.w	.sai
	tst.w	(Vehicle_Index).w
	bne.w	.sai
	move.w	(Battle_Routine).l, d0
	cmpi.w	#$18, d0		; vitória e derrota: a tela é da base
	beq.s	.acaba
	cmpi.w	#$1A, d0
	bne.s	.vai
.acaba:	clr.b	(PB_Fase).l
	bra.w	.sai
.vai:	tst.b	(PB_GrupoOculto).l
	bne.w	.sai
	bsr.w	PB_Ocultos		; d6 = quem está agindo, caiu ou não existe; d4 = quem o alvo de um inimigo tapa, e ele
	or.b	d6, (PB_Velho).l
	or.b	d4, d6
	tst.b	(PB_Espera).l
	beq.s	.chegou
	subq.b	#1, (PB_Espera).l
	or.b	(PB_Vindo).l, d6
.chegou:
	moveq	#0, d7
	move.b	(PB_Espera).l, d5	; uma recarga de arte por vez
.casa:	btst	d7, d6
	bne.w	.p
	btst	d7, (PB_Velho).l
	beq.s	.arte_ok
	tst.b	d5
	bne.w	.p
	bsr.w	PB_FilaCheia
	bne.w	.p
	bclr	d7, (PB_Velho).l
	moveq	#0, d5
	bset	d7, d5
	move.b	d5, (PB_Vindo).l
	move.b	#2, (PB_Espera).l
	movem.l	d5-d7, -(sp)
	move.w	d7, d0
	bsr.w	PB_Lutador
	movea.l	a0, a4
	move.w	d7, d0			; quem agiu ficou com o X do centro da tela: volta para a casa dele
	add.w	d0, d0
	lea	PB_XCarta(pc), a1
	move.w	(a1,d0.w), $C(a4)
	jsr	(loc_822C).l		; arte e mapa parados
	movem.l	(sp)+, d5-d7
	bra.w	.p
.arte_ok:
	move.w	d7, d0
	lsl.w	#6, d0
	lea	(Obj_Fighters+$C).l, a0		; o alvo de um inimigo fica com o X dele: volta para o da casa
	adda.w	d0, a0
	move.w	d7, d0
	add.w	d0, d0
	lea	PB_XCarta(pc), a1
	move.w	(a1,d0.w), (a0)
	lea	PB_CostasPos(pc), a1
	movea.w	(a1,d0.w), a1
	move.w	d7, d0
	mulu.w	#$48, d0
	lea	($FFFF3000).l, a0
	adda.w	d0, a0
	move.w	d7, d0
	mulu.w	#6, d0
	lea	(PB_Pintura).l, a2
	adda.w	d0, a2
	moveq	#5, d4
.lin:	movem.l	(a1), d0-d2
	or.l	d0, d1
	or.l	d1, d2
	bne.s	.partes
	movem.l	(a0)+, d0-d2		; linha livre: vai inteira
	move.l	d0, (a1)+
	move.l	d1, (a1)+
	move.l	d2, (a1)+
	or.l	d0, d1
	or.l	d1, d2
	sne	(a2)+
	beq.s	.pn
	move.b	#1, (PB_TemPint).l
	bra.s	.pn
.partes:
	moveq	#0, d3
	moveq	#0, d2
.col:	tst.w	(a1)
	bne.s	.pc
	move.w	(a0), d0
	beq.s	.pc
	move.w	d0, (a1)
	bset	d2, d3
.pc:	addq.l	#2, a0
	addq.l	#2, a1
	addq.w	#1, d2
	cmpi.w	#6, d2
	bne.s	.col
	move.b	d3, (a2)+
	beq.s	.pn
	move.b	#1, (PB_TemPint).l
.pn:	lea	$74(a1), a1
	dbf	d4, .lin
.p:	addq.w	#1, d7
	cmpi.w	#5, d7
	bne.w	.casa
.sai:	rts

; Z = 0: a fila de DMA deste quadro já tem mais de 2 KB (com o plano A e uma arte de costas, não caberia no VBlank)
PB_FilaCheia:
	movem.l	d0-d2/a0, -(sp)
	moveq	#0, d2
	move.w	(DMA_Commands_Buf_Slot).w, d0
	beq.s	.f
	cmpi.w	#8, d0
	bhi.s	.cheia
	lea	(DMA_Commands_Buffer).w, a0
	subq.w	#1, d0
	moveq	#0, d1
.l:	move.b	3(a0), -(sp)			; tamanho em words
	move.w	(sp)+, d2
	move.b	1(a0), d2
	add.w	d2, d1
	lea	$10(a0), a0
	dbf	d0, .l
	moveq	#0, d2
	cmpi.w	#$400, d1
	bls.s	.f
.cheia:	moveq	#1, d2
.f:	tst.w	d2
	movem.l	(sp)+, d0-d2/a0
	rts

; d6 = casas que a base controla neste momento (bits 0-4). d4 = casas que não se pintam, mas cuja arte está em ordem
PB_Ocultos:
	moveq	#0, d4
	moveq	#0, d6
	moveq	#0, d7
	lea	(Obj_Fighters).l, a0
.l:	tst.w	(a0)
	beq.s	.oc
	movea.l	4(a0), a1
	move.b	status(a1), d0
	andi.b	#$44, d0
	bne.s	.oc
	move.b	3(a0), d0		; rotina: 6 e 7, $A, $B, $F-$13 são golpe, defesa ou queda
	cmpi.b	#6, d0
	beq.s	.oc
	cmpi.b	#7, d0
	beq.s	.oc
	cmpi.b	#$A, d0
	beq.s	.oc
	cmpi.b	#$B, d0
	beq.s	.oc
	cmpi.b	#$F, d0
	bcc.s	.oc
	bra.s	.p
.oc:	bset	d7, d6
.p:	lea	$40(a0), a0
	addq.w	#1, d7
	cmpi.w	#5, d7
	bne.s	.l
	move.w	(Battle_Routine).l, d0	; $E e $10: ninguém age ainda
	cmpi.w	#$E, d0
	beq.s	.f
	cmpi.w	#$10, d0
	beq.s	.f
	cmpi.w	#8, d0			; começo da rodada seguinte
	bcs.s	.zero
.ator:	move.w	(Current_Actor_Index).l, d0
	subq.w	#1, d0
	bmi.s	.f
	cmpi.w	#5, d0
	bcc.s	.inimigo
	bset	d0, d6
	lea	($FFFF3830).l, a0	; participantes do combo em andamento
	move.w	(a0)+, d1
	cmpi.b	#8, ($FFFF4146).l
	bne.s	.f
	subq.w	#1, d1
	bmi.s	.f
	cmpi.w	#3, d1
	bhi.s	.f
.c:	move.w	(a0), d0
	addq.l	#4, a0
	subq.w	#1, d0
	cmpi.w	#5, d0
	bcc.s	.pc
	bset	d0, d6
.pc:	dbf	d1, .c
.f:	rts
; Battle_Routine 0 acontece no meio do golpe; 2, 4 e 6, entre rodadas
.zero:	tst.w	d0
	beq.s	.ator
	rts
; Golpe de inimigo num só personagem: a base desenha o alvo na frente do inimigo. Ele não fica também na casa dele, e some
; quem ele taparia quase todo.
.inimigo:
	move.w	(Current_Target_Index).l, d1
	subq.w	#1, d1
	cmpi.w	#5, d1
	bcc.s	.f
	move.w	d1, d0
	lsl.w	#6, d0
	lea	(Obj_Fighters+$C).l, a0
	move.w	(a0,d0.w), d2			; X do alvo
	lea	PB_XCarta(pc), a1
	move.w	d1, d0
	add.w	d0, d0
	cmp.w	(a1,d0.w), d2
	beq.s	.f				; está na casa dele
	bset	d1, d4
	moveq	#4, d1
.viz:	move.w	d1, d0
	add.w	d0, d0
	move.w	(a1,d0.w), d0
	sub.w	d2, d0
	addi.w	#16, d0
	cmpi.w	#32, d0
	bhi.s	.pv
	bset	d1, d4
.pv:	dbf	d1, .viz
	rts

; ---------------------------------------------------------------- fim do quadro
; No lugar de DMA_PlaneA. Decide se este quadro lógico é intermediário (C segurado) e, se não for, pinta e manda o plano.
PlusBat_Plano:
	movem.l	d0-d7/a0-a4, -(sp)
	clr.b	(PB_Pula).l
	tst.b	(PB_Modo).l
	bne.w	.tres
	cmpi.b	#2, (PB_Fase).l
	bne.w	.normal
	tst.b	(PB_Meia).l
	bne.w	.normal
	btst	#ButtonSpeak, (Joypad_Held).w
	beq.w	.normal
	move.w	(DMA_Commands_Buf_Slot).w, d0	; arte a caminho: se vem da RAM, a volta seguinte poderia trocá-la antes do envio
	beq.s	.livre
	cmpi.w	#4, d0
	bhi.s	.normal
	lea	(DMA_Commands_Buffer).w, a0
	subq.w	#1, d0
.dma:	cmpi.b	#$7F, 9(a0)
	bne.s	.rom
	move.w	$A(a0), d1		; tabela de rolagem ou de sprites ($F000 em diante): sai sempre da mesma RAM para o
	andi.w	#$3000, d1		; mesmo lugar, e só vale a última (o chefe final manda uma todo quadro)
	cmpi.w	#$3000, d1
	bne.s	.normal
	moveq	#3, d1
	and.w	$C(a0), d1
	subq.w	#3, d1
	bne.s	.normal
.rom:	lea	$10(a0), a0
	dbf	d0, .dma
.livre:	move.b	(VDP_Control_Port+4).l, d0	; contador V: linhas gastas desde o VBlank
	subi.b	#$E0, d0
	cmpi.b	#PB_LIMV+$20, d0
	bhi.s	.normal			; passou do meio do quadro: outra volta não caberia e só atrasaria a tela
	move.b	#1, (PB_Meia).l
	move.b	#1, (PB_Pula).l
	bra.s	.f
.tres:	bsr.w	PB_TresBotoes
.normal:
	clr.b	(PB_Meia).l		; nada devendo
	bsr.w	PB_Pinta
	jsr	(DMA_PlaneA).l
.f:	movem.l	(sp)+, d0-d7/a0-a4
	rts
; Z=0: outra volta sem esperar o VBlank
PlusBat_FimQuadro:
	tst.b	(PB_Pula).l
	beq.s	.espera
	clr.b	(PB_Pula).l
	moveq	#1, d0
	rts
.espera:
	tst.b	(PB_Meia).l
	beq.s	.mandado
	clr.b	(PB_Meia).l
; Segunda volta sem PlusBat_Plano: a base não manda o plano A enquanto alguém está na rotina 5 (levou o golpe). O da
; primeira volta ficou devendo, e a arte dela já está na fila: sem isto, a pose nova sairia com o mapa da velha.
	movem.l	d0-d7/a0-a4, -(sp)
	bsr.w	PB_Pinta
	jsr	(DMA_PlaneA).l
	movem.l	(sp)+, d0-d7/a0-a4
.mandado:
	moveq	#0, d0
	rts

; ---------------------------------------------------------------- modo de 3 botões
; Menus da base; esta parte só escreve a descrição na linha 27 e as etiquetas nos inimigos.
PB_TresBotoes:
	bsr.w	.acao			; d3, d4; d3 = 0 se nada a mostrar
	tst.b	d3
	bne.s	.tem
	tst.b	(PB_Tres).l
	beq.w	.f
	clr.b	(PB_Tres).l
	bsr.w	PB_LimpaEtiq
	tst.w	(Vehicle_Index).w
	bne.w	.f
	lea	($FFFF8D80).w, a0
	moveq	#19, d0
.ap:	clr.l	(a0)+
	dbf	d0, .ap
	rts
.tem:	lea	(PB_TresAnt).l, a3
	moveq	#0, d0
	move.b	(Battle_Total_Comd_Input+1).l, d0
	tst.w	(Vehicle_Index).w
	beq.s	.t0
	moveq	#0, d0
.t0:	tst.b	(PB_Tres).l
	beq.s	.novo
	cmp.b	(a3), d3
	bne.s	.troca
	cmp.b	1(a3), d4
	bne.s	.troca
	cmp.b	2(a3), d0
	beq.s	.passo
	bra.s	.troca
.novo:	clr.b	3(a3)
	move.b	#1, (PB_Tres).l
	move.b	d3, (a3)
	move.b	d4, 1(a3)
	move.b	d0, 2(a3)
	move.b	d0, (PB_Cur).l
	bra.w	PB_ArteEtiq		; primeiro quadro: arte das etiquetas
.troca:	move.b	d3, (a3)
	move.b	d4, 1(a3)
	move.b	d0, 2(a3)
	move.b	d0, (PB_Cur).l
	clr.b	3(a3)
.passo:	tst.b	3(a3)
	bne.w	.mantem
	move.b	#1, 3(a3)
	move.b	d3, (PB_AcCmd).l
	move.b	d4, (PB_AcId).l
	lea	(PB_BUF).l, a1
	bsr.w	PB_LimpaBuf
	cmpi.b	#1, d3
	beq.s	.semd
	cmpi.b	#6, d3
	beq.s	.semd
	bsr.w	PB_Descreve
.semd:	tst.w	(Vehicle_Index).w	; no veículo a linha 27 é do painel dele
	bne.s	.mantem
	move.l	#PB_BUF, d0
	lsr.l	#1, d0
	move.w	#PB_TILE*32, d1
	move.w	#PB_LARG*16, d2
	jsr	(QueueDMACommands).l
.mantem:
	bsr.w	PB_Etiquetas
	tst.w	(Vehicle_Index).w
	bne.s	.f
	cmpi.b	#1, (PB_AcCmd).l
	beq.s	.f
	lea	($FFFF8D80+6*2).w, a0
	move.w	#$E000|PB_TILE, d1
	moveq	#PB_LARG-1, d0
.c:	move.w	d1, (a0)+
	addq.w	#1, d1
	dbf	d0, .c
.f:	rts
; Ação sob o cursor dos menus da base
.acao:	moveq	#0, d3
	moveq	#0, d4
	move.w	(Battle_Total_Comd_Input).l, d1
	cmpi.w	#4, d1
	bhi.s	.f
	add.w	d1, d1
	move.w	(Battle_Routine_2).l, d0
	andi.w	#$7FFF, d0
	cmpi.w	#5, d0			; barra de ícones: ataque
	bne.s	.a1
	lea	(Battle_Char_Comd_Index).l, a0
	tst.w	(a0,d1.w)
	bne.s	.f
	moveq	#1, d3
	rts
.a1:	cmpi.w	#8, d0
	bne.s	.a2
	lea	(Battle_Tech_Index).l, a0
	move.w	(a0,d1.w), d0
	lea	(Battle_Tech_List).l, a0
	moveq	#$7F, d4
	and.b	(a0,d0.w), d4
	beq.s	.f
	moveq	#2, d3
	rts
.a2:	cmpi.w	#$11, d0
	bne.s	.a3
	lea	(Battle_Skill_Index).l, a0
	move.w	(a0,d1.w), d0
	add.w	d0, d0
	lea	(Battle_Skill_List).l, a0
	moveq	#$7F, d4
	and.b	(a0,d0.w), d4
	beq.s	.f
	moveq	#3, d3
	rts
.a3:	cmpi.w	#$17, d0
	bne.s	.a4
	lea	(Battle_Item_Index).l, a0
	move.w	(a0,d1.w), d0
	lea	(Battle_Item_List).l, a0
	move.b	(a0,d0.w), d4
	beq.s	.af
	moveq	#4, d3
.af:	rts
.a4:	cmpi.w	#$C, d0			; alvo: a ordem já tem comando e id
	beq.s	.a5
	cmpi.w	#$D, d0
	bne.s	.a6
.a5:	add.w	d1, d1
	lea	(Battle_Command_Data).l, a0
	move.b	(a0,d1.w), d3
	move.b	1(a0,d1.w), d4
	rts
.a6:	cmpi.w	#$37, d0		; armas do veículo
	bne.s	.af
	move.w	(Battle_Char_Comd_Index).l, d0
	andi.w	#1, d0
	lea	(Vehicle_Stats+skills).l, a0
	move.b	(a0), d1
.v:	addq.b	#1, d4
	lsr.b	#1, d1
	bcc.s	.v
	dbf	d0, .v
	moveq	#7, d3
	rts

; ---------------------------------------------------------------- derrota
; Em Battle_DefeatedMsg, a cada quadro. Z=0: o menu está aberto, a base espera.
PlusBat_Derrota:
	movem.l	d0-d7/a0-a4, -(sp)
	cmpi.b	#EST_DERROTA, (PB_Est).l
	beq.s	.menu
	move.b	#EST_DERROTA, (PB_Est).l
	clr.b	(PB_Escolha).l
	clr.b	(PB_Sel).l
	clr.b	(PB_Topo).l
	clr.b	(PB_Fase).l
	move.b	#2, (PB_N).l
	bsr.w	PB_Janela
	bsr.w	PB_TudoSujo
.menu:	move.b	(Joypad_Pressed).w, d5
	andi.b	#ButtonUp_Mask|ButtonDown_Mask, d5
	beq.s	.nm
	eori.b	#1, (PB_Sel).l
	bsr.w	PB_SomMove
	move.b	#$1F, (PB_Sujas).l
.nm:	move.b	(Joypad_Pressed).w, d5
	andi.b	#ButtonSpeak_Mask|ButtonCamp_Mask|ButtonStart_Mask, d5
	bne.s	.conf
	bsr.w	PB_Quadro
	moveq	#1, d0
	bra.s	.f
.conf:	bsr.w	PB_SomEscolhe
	clr.b	(PB_Est).l
	moveq	#1, d0
	add.b	(PB_Sel).l, d0
	move.b	d0, (PB_Escolha).l
	clr.w	($FFFF4184).l		; a base encerra a tela agora
	moveq	#0, d0
.f:	movem.l	(sp)+, d0-d7/a0-a4
	rts
; Depois que a base apagou a tela
PlusBat_DepoisDerrota:
	cmpi.b	#1, (PB_Escolha).l
	beq.s	.novo
.save:	jsr	(Plus_CarregaUltimoSave).l
	tst.w	d0
	beq.s	.f
	clr.w	(Game_Mode_Index).w	; sem save: a abertura, como na base
.f:	rts
.novo:	movem.l	d0-d7/a0-a4, -(sp)
	jsr	(Plus_VoltaFoto).l
	tst.w	d0
	beq.s	.foto
	movem.l	(sp)+, d0-d7/a0-a4
	bra.s	.save
.foto:
	move.w	(PB_Veiculo).l, (Vehicle_Index).w
	move.b	#1, (PB_DeNovo).l
	lea	(Camera_Y_Pos_FG).w, a1
	lea	($FFFFEF80).w, a0
	move.l	(a0)+, (a1)+
	clr.b	($FFFFEE68).w
	move.l	(a0)+, (a1)+
	move.l	(a0)+, (a1)+
	move.l	(a0)+, (a1)+
	move.w	#$10, (Game_Mode_Index).w
	movem.l	(sp)+, d0-d7/a0-a4
	rts

; ---------------------------------------------------------------- arte
PB_Retratos:
	binclude	"plus/batalha_retratos.bin"	; 11 x 4 tiles, das cabeças dos personagens no campo
	include	"plus/batalha_arte.inc"
	even
