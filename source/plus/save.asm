; Phantasy Star IV Plus: slots, save automático, tentar de novo.
;
; Mapa da SRAM (em bytes, 32 KB):
;   $0000 cabeçalho do jogo; $0100, $0B00, $1500 os 3 slots do jogo, no lugar e no formato originais
;   $1F00 opções do Plus; $2000 ficha de cada slot (7 de 16 bytes)
;   $2100, $2B00, $3500 slots 4 a 6; $3F00 save automático
;   $4900 foto de antes da batalha; $5300 ficha da foto
;   $5400 mapa explorado (frente campo): 8 blocos de $60, um por slot e um da foto; $5700-$7FFF livre
; Ficha: palavra 'P4', soma do slot, número de ordem (long), índice de masmorra, música, lugar, companheiros (3 bytes), verificação.
; Companheiros: $A e os 5 de Saved_Char_ID_Mem, 4 bits cada ($F = ninguém). O jogo só os tem na RAM enquanto Chaz anda sozinho.
; A ficha é apagada antes de gravar e escrita por último: slot pela metade aparece vazio, nunca carrega lixo.
SvO_Soma	= $14
SvO_Opc		= $1F00
SvO_Ficha	= $2000
SvO_Foto	= $4900
SvO_FotoCab	= $5300
Sv_Slots	= 7
Sv_SlotAuto	= 6
Sv_Magico	= $5034
Sv_BytesN	= $A00

Sv_Ficha	= PlusCampo_RAM+0	; $10: ficha do último slot consultado
Sv_Mapa		= PlusCampo_RAM+$10	; word: mapa do último save ou carga (o automático só grava quando muda)
Sv_Mapa2	= PlusCampo_RAM+$12	; word
Sv_Espera	= PlusCampo_RAM+$14	; byte: quadros com o jogador no controle
Sv_Lugar	= PlusCampo_RAM+$15	; byte: último nome de lugar mostrado + 1; 0 = nenhum
Sv_Slot		= PlusCampo_RAM+$16	; byte: último slot gravado ou carregado
Sv_FichaOk	= PlusCampo_RAM+$17	; byte: 1 = a ficha lida vale
Sv_Conta	= PlusCampo_RAM+$18	; long: quantos saves automáticos (testes)

SvT_Ende:
	dc.w	$0100, $0B00, $1500, $2100, $2B00, $3500, $3F00

; -----------------------------------------------------------------
; Opções: 'P4OP', versão, quantas, valores (até 32), soma em $2E.
; -----------------------------------------------------------------
Sv_LeOpcoes:				; -> d0 = 0 se havia opções boas; senão ficam os padrões
	movem.l	d1-d3/a0-a2, -(sp)
	lea	(SvT_Padrao).l, a0
	lea	(PlusOpc_RAM).l, a1
	moveq	#Opc_N-1, d1
-
	move.b	(a0)+, (a1)+
	dbf	d1, -
	lea	-$30(sp), sp
	movea.l	sp, a1
	move.w	#SvO_Opc, d0
	moveq	#$C, d1
	jsr	(Sram_Le).l
	moveq	#-1, d3
	cmpi.l	#"P4OP", (a1)
	bne.s	SvLO_Fim
	cmpi.b	#1, 4(a1)
	bne.s	SvLO_Fim
	bsr.w	Sv_SomaOpc
	cmp.w	$2E(a1), d0
	bne.s	SvLO_Fim
	moveq	#0, d1
	move.b	5(a1), d1
	beq.s	SvLO_Fim
	cmpi.w	#Opc_N, d1
	bls.s	+
	moveq	#Opc_N, d1
+
	subq.w	#1, d1
	addq.l	#6, a1
	lea	(SvT_Maximo).l, a0
	lea	(PlusOpc_RAM).l, a2
-
	move.b	(a1)+, d2
	cmp.b	(a0)+, d2
	bhi.s	+			; valor impossível: fica o padrão
	move.b	d2, (a2)
+
	addq.l	#1, a2
	dbf	d1, -
	moveq	#0, d3
	cmpi.b	#24, 5(sp)			; opções de antes da v0.5: o andar rápido era o padrão, e deixou de ser
	bcc.s	SvLO_Fim
	clr.b	(Opc_Andar).l
	move.b	#2, (Opc_Som).l			; e o som remasterizado passou a ser
SvLO_Fim:
	lea	$30(sp), sp
	move.l	d3, d0
	movem.l	(sp)+, d1-d3/a0-a2
	rts

Sv_GravaOpcoes:
	movem.l	d0-d1/a0-a1, -(sp)
	lea	-$30(sp), sp
	movea.l	sp, a1
	moveq	#$B, d1
-
	clr.l	(a1)+
	dbf	d1, -
	movea.l	sp, a1
	move.l	#"P4OP", (a1)+
	move.b	#1, (a1)+
	move.b	#Opc_N, (a1)+
	lea	(PlusOpc_RAM).l, a0
	moveq	#Opc_N-1, d1
-
	move.b	(a0)+, (a1)+
	dbf	d1, -
	movea.l	sp, a1
	bsr.s	Sv_SomaOpc
	move.w	d0, $2E(a1)
	move.w	#SvO_Opc, d0
	moveq	#$C, d1
	jsr	(Sram_Grava).l
	lea	$30(sp), sp
	movem.l	(sp)+, d0-d1/a0-a1
	rts

Sv_SomaOpc:				; a1 = bloco -> d0.w
	movem.l	d1-d2/a1, -(sp)
	move.w	#$5A5A, d0
	moveq	#0, d1
	moveq	#$2D, d2
-
	move.b	(a1)+, d1
	rol.w	#1, d0
	add.w	d1, d0
	dbf	d2, -
	movem.l	(sp)+, d1-d2/a1
	rts

SvT_Padrao:
	dc.b	0, 0, 0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 0, 1, 1, 1, 4, 1, 1, 2, 1, 1, 1, 1, 0, 1	; +17: transição = rajada (v0.11.6); +26: TP regenera 1% (v0.15)
SvT_Maximo:
	dc.b	1, 2, 2, 2, 2, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 4, 1, 1, 2, 1, 1, 1, 2, 1, 3
	even

; -----------------------------------------------------------------
; Cabeçalho do jogo estragado: conserta sem apagar slot nenhum (cada slot vale pela própria soma).
; -----------------------------------------------------------------
Sv_Prepara:
	movem.l	d0-d3/a0-a1, -(sp)
	lea	-$14(sp), sp
	movea.l	sp, a1
	moveq	#0, d0
	moveq	#5, d1
	jsr	(Sram_Le).l
	addq.l	#2, a1
	lea	(PS4String).l, a0
	moveq	#PS4String_End-PS4String-1, d3
-
	cmpm.b	(a0)+, (a1)+
	dbne	d3, -
	beq.s	SvPr_Fim
	lea	(PS4String).l, a0
	moveq	#2, d0
	moveq	#PS4String_End-PS4String-1, d3
-
	move.b	(a0)+, d1
	jsr	(Sram_Byte).l
	addq.w	#1, d0
	dbf	d3, -
	moveq	#0, d1
	moveq	#$12, d0		; último slot usado
	jsr	(Sram_Byte).l
	moveq	#$13, d0
	jsr	(Sram_Byte).l
	moveq	#$1A, d0		; jogo terminado
	jsr	(Sram_Byte).l
SvPr_Fim:
	lea	$14(sp), sp
	movem.l	(sp)+, d0-d3/a0-a1
	rts

; d0 = slot -> d0.w = endereço na SRAM
Sv_Endereco:
	move.l	a0, -(sp)
	lea	(SvT_Ende).l, a0
	andi.w	#7, d0
	add.w	d0, d0
	move.w	(a0,d0.w), d0
	movea.l	(sp)+, a0
	rts

; Lê a ficha do slot d0 em Sv_Ficha; Sv_FichaOk = 1 se ela vale por si.
Sv_LeFicha:
	movem.l	d0-d1/a1, -(sp)
	lsl.w	#4, d0
	addi.w	#SvO_Ficha, d0
	moveq	#4, d1
	lea	(Sv_Ficha).l, a1
	jsr	(Sram_Le).l
	clr.b	(Sv_FichaOk).l
	cmpi.w	#Sv_Magico, (a1)
	bne.s	+
	bsr.s	Sv_Verifica
	cmp.w	$E(a1), d0
	bne.s	+
	move.b	#1, (Sv_FichaOk).l
+
	movem.l	(sp)+, d0-d1/a1
	rts

Sv_Verifica:				; a1 = ficha -> d0.w
	movem.l	d1/a1, -(sp)
	move.w	#$A5C3, d0
	moveq	#6, d1
-
	rol.w	#1, d0
	add.w	(a1)+, d0
	dbf	d1, -
	movem.l	(sp)+, d1/a1
	rts

; a1 = ficha: guarda em $B-$D quem espera Chaz voltar. Preserva tudo.
Sv_GuardaGrupo:
	movem.l	d0-d2/a0, -(sp)
	lea	(Saved_Char_ID_Mem_1).w, a0
	moveq	#$A, d0
	moveq	#4, d2
-
	moveq	#$F, d1
	and.b	(a0)+, d1
	lsl.l	#4, d0
	or.b	d1, d0
	dbf	d2, -
	move.w	d0, $C(a1)
	swap	d0
	move.b	d0, $B(a1)
	movem.l	(sp)+, d0-d2/a0
	rts

; Devolve os companheiros da ficha lida; sem ficha, ou com ficha de antes disto, não mexe. Preserva tudo.
Sv_DevolveGrupo:
	movem.l	d0-d2/a0, -(sp)
	tst.b	(Sv_FichaOk).l
	beq.s	SvDG_Fim
	moveq	#0, d0
	move.b	(Sv_Ficha+$B).l, d0
	swap	d0
	move.w	(Sv_Ficha+$C).l, d0
	move.l	d0, d1
	swap	d1
	lsr.b	#4, d1
	cmpi.b	#$A, d1
	bne.s	SvDG_Fim
	lea	(Saved_Char_ID_Mem_5+1).w, a0
	moveq	#4, d2
-
	moveq	#$F, d1
	and.b	d0, d1
	cmpi.b	#$F, d1
	bne.s	+
	moveq	#-1, d1
+
	move.b	d1, -(a0)
	lsr.l	#4, d0
	dbf	d2, -
SvDG_Fim:
	movem.l	(sp)+, d0-d2/a0
	rts

; d0 = slot -> d0 = 0 se o slot tem um save bom, -1 se não. Deixa a ficha lida (Sv_FichaOk só com a soma certa).
Sv_Confere:
	movem.l	d1-d3/a1, -(sp)
	move.w	d0, d2
	bsr.w	Sv_LeFicha
	bsr.w	Sv_Endereco
	jsr	(Sram_Soma).l
	move.w	d0, d3
	beq.s	SvCo_Ruim
	cmpi.w	#3, d2
	bcc.s	SvCo_Novo
	move.w	d2, d0			; slots do jogo: a soma fica no cabeçalho
	add.w	d0, d0
	addi.w	#SvO_Soma, d0
	moveq	#1, d1
	subq.l	#4, sp
	movea.l	sp, a1
	jsr	(Sram_Le).l
	move.w	(sp), d0
	addq.l	#4, sp
	cmp.w	d0, d3
	bne.s	SvCo_Ruim
	cmp.w	(Sv_Ficha+2).l, d3
	beq.s	+
	clr.b	(Sv_FichaOk).l		; gravado pela base depois do Plus: a ficha é de outro save
+
	moveq	#0, d0
	bra.s	SvCo_Fim
SvCo_Novo:
	tst.b	(Sv_FichaOk).l
	beq.s	SvCo_Ruim
	cmp.w	(Sv_Ficha+2).l, d3
	bne.s	SvCo_Ruim
	moveq	#0, d0
	bra.s	SvCo_Fim
SvCo_Ruim:
	clr.b	(Sv_FichaOk).l
	moveq	#-1, d0
SvCo_Fim:
	movem.l	(sp)+, d1-d3/a1
	tst.w	d0
	rts

; -----------------------------------------------------------------
; Grava o jogo no slot d0 (0 a 5 manuais, 6 automático) -> d0 = 0 se a leitura de volta confere.
; -----------------------------------------------------------------
Plus_GravaSlot:
	movem.l	d1-d7/a0-a1, -(sp)
	move.w	d0, d7
	andi.w	#7, d7
	bsr.w	Sv_Prepara
	move.w	(Field_Map_Index).w, (Saved_Field_Map_Index).w
	move.w	(Field_Map_Index_2).w, (Saved_Field_Map_Index_2).w
	move.w	(Character_1+curr_x_pos).w, (Saved_Char_X_Pos).w
	move.w	(Character_1+curr_y_pos).w, (Saved_Char_Y_Pos).w
	; próximo número de ordem
	moveq	#0, d5
	moveq	#Sv_Slots-1, d0
-
	bsr.w	Sv_LeFicha
	tst.b	(Sv_FichaOk).l
	beq.s	+
	cmp.l	(Sv_Ficha+4).l, d5
	bcc.s	+
	move.l	(Sv_Ficha+4).l, d5
+
	dbf	d0, -
	addq.l	#1, d5
	; ficha inválida enquanto grava
	moveq	#0, d1
	move.w	d7, d0
	lsl.w	#4, d0
	addi.w	#SvO_Ficha, d0
	jsr	(Sram_Byte).l
	cmpi.w	#3, d7
	bcc.s	+
	bsr.w	SvGr_EndeSoma
	jsr	(Sram_Byte).l
	addq.w	#1, d0
	jsr	(Sram_Byte).l
+
	bsr.w	Sv_SomaRam
	move.w	d0, d6
	move.w	d7, d0
	bsr.w	Sv_Endereco
	move.w	#Sv_BytesN/4, d1
	lea	(Event_Flags).w, a1
	jsr	(Sram_Grava).l
	jsr	(PlusC_SramGrava).l
	cmpi.w	#3, d7
	bcc.s	+
	bsr.w	SvGr_EndeSoma		; soma no cabeçalho, na RAM e na SRAM
	lea	(SRAM_Buffer).w, a0
	move.w	d6, (a0,d0.w)
	move.w	d7, (Save_Slot).w
	move.w	d6, d1
	lsr.w	#8, d1
	jsr	(Sram_Byte).l
	addq.w	#1, d0
	move.b	d6, d1
	jsr	(Sram_Byte).l
	moveq	#$13, d0
	move.b	d7, d1
	jsr	(Sram_Byte).l
+
	lea	(Sv_Ficha).l, a1
	move.w	#Sv_Magico, (a1)
	move.w	d6, 2(a1)
	move.l	d5, 4(a1)
	move.b	(Dungeon_Teleport_Index).w, 8(a1)
	move.b	(Saved_Sound_Index).w, 9(a1)
	move.b	(Sv_Lugar).l, $A(a1)
	bsr.w	Sv_GuardaGrupo
	bsr.w	Sv_Verifica
	move.w	d0, $E(a1)
	move.w	d7, d0
	lsl.w	#4, d0
	addi.w	#SvO_Ficha, d0
	moveq	#4, d1
	jsr	(Sram_Grava).l
	move.b	d7, (Sv_Slot).l
	bsr.w	Sv_MarcaMapa
	move.w	d7, d0
	bsr.w	Sv_Confere
	movem.l	(sp)+, d1-d7/a0-a1
	rts

SvGr_EndeSoma:				; d7 = slot 0 a 2 -> d0 = endereço da soma no cabeçalho
	move.w	d7, d0
	add.w	d0, d0
	addi.w	#SvO_Soma, d0
	rts

Sv_SomaRam:
	movem.l	d1-d2/a0, -(sp)
	lea	(Event_Flags).w, a0
	move.w	#Sv_BytesN-1, d2
	moveq	#0, d0
	moveq	#0, d1
-
	move.b	(a0)+, d1
	add.w	d1, d0
	dbf	d2, -
	movem.l	(sp)+, d1-d2/a0
	rts

Sv_MarcaMapa:
	move.w	(Field_Map_Index).w, (Sv_Mapa).l
	move.w	(Field_Map_Index_2).w, (Sv_Mapa2).l
	clr.b	(Sv_Espera).l
	rts

; Apaga o slot d0
Plus_ApagaSlot:
	movem.l	d0-d3, -(sp)
	move.w	d0, d2
	moveq	#0, d1
	lsl.w	#4, d0
	addi.w	#SvO_Ficha, d0
	jsr	(Sram_Byte).l
	cmpi.w	#3, d2
	bcc.s	+
	move.w	d2, d0
	add.w	d0, d0
	addi.w	#SvO_Soma, d0
	jsr	(Sram_Byte).l
	addq.w	#1, d0
	jsr	(Sram_Byte).l
	move.w	d2, d0			; e o conteúdo, como o jogo faz
	bsr.w	Sv_Endereco
	move.w	#Sv_BytesN-1, d3
-
	jsr	(Sram_Byte).l
	addq.w	#1, d0
	dbf	d3, -
+
	movem.l	(sp)+, d0-d3
	rts

; -----------------------------------------------------------------
; Carrega o slot d0 e deixa o modo de jogo pronto para abrir o mapa -> d0 = 0, ou -1 se o slot não presta (nada muda).
; Quem chama volta ao laço principal (rts) com a tela apagada.
; -----------------------------------------------------------------
Plus_CarregaSlot:
	movem.l	d1/d7/a0-a1, -(sp)
	move.w	d0, d7
	bsr.w	Sv_Confere
	bne.w	SvCa_Fim
	move.w	d7, d0
	bsr.w	Sv_Endereco
	move.w	#Sv_BytesN/4, d1
	lea	(Event_Flags).w, a1
	jsr	(Sram_Le).l
	bsr.w	Sv_SomaRam
	jsr	(PlusC_SramLe).l
	moveq	#0, d0
	moveq	#$40, d1
	lea	(SRAM_Buffer).w, a1
	jsr	(Sram_Le).l
	move.w	d7, d0
	cmpi.w	#3, d0
	bcs.s	+
	moveq	#0, d0
+
	move.w	d0, (Save_Slot).w
	move.b	d7, (Sv_Slot).l
	move.w	(Saved_Field_Map_Index).w, (Field_Map_Index).w
	move.w	(Saved_Field_Map_Index_2).w, (Field_Map_Index_2).w
	bsr.w	Sv_MarcaMapa
	move.b	#2, (Map_Load_Flags).w
	moveq	#0, d0
	move.b	d0, (Saved_Sound_Index).w
	move.b	d0, (Dungeon_Teleport_Index).w
	move.b	d0, (Sv_Lugar).l
	move.b	d0, (Routine_Exit_Flags).w
	move.b	d0, (Field_Input_Buffer).w
	move.l	d0, (Window_Option_Index).w
	move.w	d0, (Vehicle_Index).w
	move.b	#1, ($FFFFECE0).w
	tst.b	(Sv_FichaOk).l
	beq.s	+
	; no meio de uma masmorra o mapa não diz qual é ela nem que música toca: vem da ficha
	move.b	(Sv_Ficha+8).l, (Dungeon_Teleport_Index).w
	move.b	(Sv_Ficha+$A).l, (Sv_Lugar).l
	move.b	(Sv_Ficha+9).l, d0
	beq.s	+
	move.b	d0, (Saved_Sound_Index).w
	move.b	#1, ($FFFFECED).w
+
	bsr.w	Sv_DevolveGrupo
	move.w	#8, (Game_Mode_Index).w
	clr.w	(Game_Mode_Routine).w
	moveq	#0, d0
SvCa_Fim:
	movem.l	(sp)+, d1/d7/a0-a1
	tst.w	d0
	rts

; -> d0 = slot do save mais novo (qualquer um, inclusive o automático), ou -1. Saves da base não têm ordem: valem menos.
Plus_UltimoSlot:
	movem.l	d1-d4, -(sp)
	moveq	#-1, d3
	moveq	#0, d4
	moveq	#Sv_Slots-1, d2
SvUl_Laco:
	move.w	d2, d0
	bsr.w	Sv_Confere
	bne.s	SvUl_Prox
	moveq	#0, d1
	tst.b	(Sv_FichaOk).l
	beq.s	+
	move.l	(Sv_Ficha+4).l, d1
+
	tst.w	d3
	bmi.s	+
	cmp.l	d4, d1
	bcs.s	SvUl_Prox
+
	move.l	d1, d4
	move.w	d2, d3
SvUl_Prox:
	dbf	d2, SvUl_Laco
	move.w	d3, d0
	ext.l	d0
	movem.l	(sp)+, d1-d4
	tst.w	d0
	rts

; -----------------------------------------------------------------
; Para a frente "batalha" (derrota)
; -----------------------------------------------------------------
; Fecha a batalha e volta ao save mais novo -> d0 = 0 (basta voltar ao laço principal) ou -1 (não há save; nada mudou).
Plus_CarregaUltimoSave:
	bsr.s	Plus_UltimoSlot
	bmi.s	SvCU_Nao
	movem.l	d1-d7/a0-a4, -(sp)
	move.w	d0, -(sp)
	jsr	(PalFadeOut_ClrSpriteTbl).l
	jsr	(ClearPlanes_A_B_Buf).l
	move.b	#Sound_StopAll, (Sound_Index&$FFFFFF).l
	clr.b	($FFFFEE68).w
	lea	(Enemy_Sprites).w, a0
	moveq	#$F, d7
-
	clr.w	(a0)
	lea	$20(a0), a0
	dbf	d7, -
	move.w	(sp)+, d0
	bsr.w	Plus_CarregaSlot
	movem.l	(sp)+, d1-d7/a0-a4
	tst.w	d0
	rts
SvCU_Nao:
	moveq	#-1, d0
	rts

; Guarda tudo o que um save guarda (atributos, itens, dinheiro, veículos, eventos) e os dados da batalha. Chamar com o mapa ainda
; valendo, antes de FillBattleStats. Todos os registradores preservados.
Plus_FotoAntesDaBatalha:
	movem.l	d0-d1/d6/a1, -(sp)
	moveq	#0, d1
	move.w	#SvO_FotoCab, d0
	jsr	(Sram_Byte).l
	bsr.w	Sv_SomaRam
	move.w	d0, d6
	move.w	#SvO_Foto, d0
	move.w	#Sv_BytesN/4, d1
	lea	(Event_Flags).w, a1
	jsr	(Sram_Grava).l
	move.w	d7, -(sp)
	moveq	#Sv_Slots, d7
	jsr	(PlusC_SramGrava).l
	move.w	(sp)+, d7
	lea	-$10(sp), sp
	movea.l	sp, a1
	move.w	#Sv_Magico, (a1)
	move.w	d6, 2(a1)
	move.b	(Battle_Type).w, 4(a1)
	move.b	(Event_Battle_Index).w, 5(a1)
	move.b	(Mota_Battle_BG_Index).w, 6(a1)
	move.b	(Saved_Sound_Index).w, 7(a1)
	move.w	(Field_Map_Index).w, 8(a1)
	move.w	(Field_Map_Index_2).w, $A(a1)
	clr.w	$C(a1)
	bsr.w	Sv_Verifica
	move.w	d0, $E(a1)
	move.w	#SvO_FotoCab, d0
	moveq	#4, d1
	jsr	(Sram_Grava).l
	lea	$10(sp), sp
	movem.l	(sp)+, d0-d1/d6/a1
	rts

; Devolve a foto -> d0 = 0, ou -1 se ela não presta (nada muda).
Plus_VoltaFoto:
	movem.l	d1/a1, -(sp)
	lea	-$10(sp), sp
	movea.l	sp, a1
	move.w	#SvO_FotoCab, d0
	moveq	#4, d1
	jsr	(Sram_Le).l
	cmpi.w	#Sv_Magico, (a1)
	bne.s	SvVF_Ruim
	bsr.w	Sv_Verifica
	cmp.w	$E(a1), d0
	bne.s	SvVF_Ruim
	move.w	#SvO_Foto, d0
	jsr	(Sram_Soma).l
	cmp.w	2(a1), d0
	bne.s	SvVF_Ruim
	move.b	4(a1), (Battle_Type).w
	move.b	5(a1), (Event_Battle_Index).w
	move.b	6(a1), (Mota_Battle_BG_Index).w
	move.b	7(a1), (Saved_Sound_Index).w
	move.w	#SvO_Foto, d0
	move.w	#Sv_BytesN/4, d1
	lea	(Event_Flags).w, a1
	jsr	(Sram_Le).l
	bsr.w	Sv_SomaRam
	move.w	d7, -(sp)
	moveq	#Sv_Slots, d7
	jsr	(PlusC_SramLe).l
	move.w	(sp)+, d7
	moveq	#0, d0
	bra.s	+
SvVF_Ruim:
	moveq	#-1, d0
+
	lea	$10(sp), sp
	movem.l	(sp)+, d1/a1
	tst.w	d0
	rts

; -----------------------------------------------------------------
; Uma vez por quadro com o jogador no controle, a pé, sem evento, passagem nem batalha pendente (FieldRoutine_Controls).
; -----------------------------------------------------------------
Plus_CampoQuadro:
	jsr	(Opc_TrapacasCampo).l
	move.w	(Field_Map_Index).w, d0
	cmp.w	(Sv_Mapa).l, d0
	bne.s	+
	move.w	(Field_Map_Index_2).w, d0
	cmp.w	(Sv_Mapa2).l, d0
	beq.s	SvCQ_Fim
+
	cmpi.b	#8, (Sv_Espera).l
	bcc.s	+
	addq.b	#1, (Sv_Espera).l
	rts
+
	lea	(Character_1).w, a4		; só com o grupo parado numa casa
	tst.w	x_step_duration(a4)
	bne.s	SvCQ_Fim
	tst.w	y_step_duration(a4)
	bne.s	SvCQ_Fim
	tst.b	(Opc_Autosave).l
	beq.s	+
	moveq	#Sv_SlotAuto, d0
	bsr.w	Plus_GravaSlot
	addq.l	#1, (Sv_Conta).l
+
	bra.w	Sv_MarcaMapa
SvCQ_Fim:
	rts

; Nome de lugar mostrado ao chegar (gancho em FieldRoutine_PlaceName): a0 = registro da tabela
Plus_LugarAtual:
	move.l	d0, -(sp)
	move.b	4(a0), d0
	addq.b	#1, d0
	move.b	d0, (Sv_Lugar).l
	jsr	(PlusC_MarcaLugar).l
	move.l	(sp)+, d0
	rts

	ifdef TESTE
Sv_Cmd		= PlusCampo_RAM+$1C	; byte: pedido do teste; zera ao terminar
Sv_CmdRes	= PlusCampo_RAM+$1D	; byte: resposta
Sv_Teste:
	moveq	#0, d0
	move.b	(Sv_Cmd).l, d0
	beq.s	SvTe_Fim
	cmpi.b	#1, d0
	bne.s	+
	jsr	(Plus_FotoAntesDaBatalha).l
	moveq	#0, d0
	bra.s	SvTe_Diz
+
	cmpi.b	#2, d0
	bne.s	+
	jsr	(Plus_VoltaFoto).l
	bra.s	SvTe_Diz
+
	jsr	(Plus_CarregaUltimoSave).l
SvTe_Diz:
	move.b	d0, (Sv_CmdRes).l
	clr.b	(Sv_Cmd).l
SvTe_Fim:
	rts
	endif
