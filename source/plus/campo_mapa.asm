; Phantasy Star IV Plus: mapa do mundo com o que já foi explorado, e o bloco de save dele.
; Imagem de 256x256 por mundo (tools/plus_mundo.py), 1 ponto = 16 pontos do mundo (8 em Rykros), no plano B; barras e nomes no plano
; A; marcas em sprites. O explorado é guardado em quadros de 256 pontos do mundo.

SvO_Campo      = $5400			; SRAM: 8 blocos de $60: 'PC', soma do slot, PLUSCAMPO_SAVE bytes, verificação, 0
SvCp_Magico    = $5043

MpW_Mundo      = CpW			; byte: mundo na tela
MpW_Sel        = CpW+1			; byte: linha de CpD_Lugares, ou -1 = o grupo
MpW_Rola       = CpW+2			; word: rolagem
MpW_Alvo       = CpW+4			; word
MpW_Tempo      = CpW+6			; word
MpV_Marca      = OpcV_Tiles+106		; 4 tiles livres da fonte: grupo, lugar, moldura do escolhido

; ---------------------------------------------------------------- save
PlusC_Zera:
	jsr	(It_Zera).l
	movem.l	d0/a0, -(sp)
	lea	(PCa_RAM).l, a0
	moveq	#$17, d0
.laco:
	clr.l	(a0)+
	dbf	d0, .laco
	movem.l	(sp)+, d0/a0
	rts

; a0 = PLUSCAMPO_SAVE bytes (par). Registradores preservados.
Plus_CampoGuarda:
	movem.l	d0/a0-a1, -(sp)
	lea	(PCa_RAM).l, a1
	moveq	#PLUSCAMPO_SAVE/4-1, d0
.laco:
	move.l	(a1)+, (a0)+
	dbf	d0, .laco
	movem.l	(sp)+, d0/a0-a1
	rts
Plus_CampoCarrega:
	movem.l	d0/a0-a1, -(sp)
	lea	(PCa_RAM).l, a1
	moveq	#PLUSCAMPO_SAVE/4-1, d0
.laco:
	move.l	(a0)+, (a1)+
	dbf	d0, .laco
	movem.l	(sp)+, d0/a0-a1
	rts

; d7 = slot (7 = foto) -> d0 = endereço
PlusC_SramEnde:
	move.w	d7, d0
	mulu.w	#$60, d0
	addi.w	#SvO_Campo, d0
	rts
PlusC_SramConta:			; a1 = bloco -> d0.w
	movem.l	d1/a1, -(sp)
	move.w	#$1993, d0
	moveq	#$2D, d1
.laco:
	rol.w	#1, d0
	add.w	(a1)+, d0
	dbf	d1, .laco
	movem.l	(sp)+, d1/a1
	rts

; d7 = slot, d6 = soma do slot. Preserva tudo.
PlusC_SramGrava:
	movem.l	d0-d1/a0-a1, -(sp)
	lea	-$60(sp), sp
	movea.l	sp, a1
	move.w	#SvCp_Magico, (a1)
	move.w	d6, 2(a1)
	lea	4(a1), a0
	bsr.w	Plus_CampoGuarda
	bsr.w	PlusC_SramConta
	move.w	d0, $5C(a1)
	clr.w	$5E(a1)
	bsr.w	PlusC_SramEnde
	moveq	#$18, d1
	jsr	(Sram_Grava).l
	lea	$60(sp), sp
	movem.l	(sp)+, d0-d1/a0-a1
	jmp	(It_SramGrava).l
; d7 = slot, d0 = soma do slot que está na RAM. Sem bloco, ou de outro save: nada explorado. Preserva tudo.
PlusC_SramLe:
	movem.l	d0-d2/a0-a1, -(sp)
	move.w	d0, d2
	bsr.w	PlusC_Zera
	lea	-$60(sp), sp
	movea.l	sp, a1
	bsr.w	PlusC_SramEnde
	moveq	#$18, d1
	jsr	(Sram_Le).l
	cmpi.w	#SvCp_Magico, (a1)
	bne.s	.fim
	cmp.w	2(a1), d2
	bne.s	.fim
	bsr.w	PlusC_SramConta
	cmp.w	$5C(a1), d0
	bne.s	.fim
	lea	4(a1), a0
	bsr.w	Plus_CampoCarrega
.fim:
	lea	$60(sp), sp
	jsr	(It_SramLe).l		; d2 = soma
	movem.l	(sp)+, d0-d2/a0-a1
	rts

; d0.b = lugar + 1
PlusC_MarcaLugar:
	movem.l	d0-d1/a0, -(sp)
	andi.w	#$FF, d0
	subq.w	#1, d0
	bcs.s	.fim
	cmpi.w	#64, d0
	bcc.s	.fim
	move.w	d0, d1
	lsr.w	#3, d1
	lea	(PCa_Lugares).l, a0
	bset	d0, (a0,d1.w)
.fim:
	movem.l	(sp)+, d0-d1/a0
	rts

; ---------------------------------------------------------------- no campo
; X no mundo (a pé ou em veículo) e START em veículo, onde o jogo não usa o botão. Z = 0 se é para abrir agora.
PlusC_PedeMapa:
	cmpi.w	#MapID_Rykros, (Field_Map_Index).w
	bhi.s	.nao
	btst	#2, (Plus_Pad6_Novo).l
	bne.s	.pede
	tst.w	(Vehicle_Index).w
	beq.s	.ve
	btst	#ButtonStart, (Joypad_Pressed).w
	beq.s	.ve
.pede:
	move.b	#1, (PCa_Pedido).l
.ve:
	tst.b	(PCa_Pedido).l
	beq.s	.nao
	tst.w	(Character_1+x_step_duration).w
	bne.s	.nao
	tst.w	(Character_1+y_step_duration).w
	bne.s	.nao
	clr.b	(PCa_Pedido).l
	clr.b	(Field_Input_Buffer).w
	move.w	#$20, (Game_Mode_Routine).w
	moveq	#1, d0
	rts
.nao:
	moveq	#0, d0
	rts

; uma vez por quadro do campo
PlusC_Explora:
	movem.l	d0-d6/a0, -(sp)
	tst.w	(Game_Mode_Routine).w
	bne.w	.fim
	move.w	(Field_Map_Index).w, d6
	cmpi.w	#MapID_Rykros, d6
	bhi.w	.fim
	tst.w	(Character_1+x_step_duration).w
	bne.w	.fim
	tst.w	(Character_1+y_step_duration).w
	bne.w	.fim
	move.w	(Character_1+curr_x_pos).w, d0
	move.w	(Character_1+curr_y_pos).w, d1
	move.b	d6, d2
	addq.b	#1, d2
	cmp.w	(PCa_X).l, d0
	bne.s	.novo
	cmp.w	(PCa_Y).l, d1
	bne.s	.novo
	cmp.b	(PCa_Mundo).l, d2
	beq.s	.fim
.novo:
	move.b	d2, (PCa_Mundo).l
	move.w	d0, (PCa_X).l
	move.w	d1, (PCa_Y).l
	lea	(PCa_Mundo0).l, a0
	moveq	#$F, d5			; máscara dos quadros
	tst.w	d6
	beq.s	.quadros
	lea	(PCa_Mundo1).l, a0
	cmpi.w	#MapID_Rykros, d6
	bne.s	.quadros
	lea	(PCa_Mundo2).l, a0
	moveq	#7, d5
.quadros:
	subi.w	#80, d1
	bsr.s	.linha
	addi.w	#160, d1
	bsr.s	.linha
.fim:
	movem.l	(sp)+, d0-d6/a0
	rts
.linha:
	move.w	d0, d2
	subi.w	#112, d2
	bsr.s	.um
	addi.w	#224, d2
.um:
	move.w	d1, d3
	lsr.w	#8, d3
	and.w	d5, d3
	move.w	d2, d4
	lsr.w	#8, d4
	and.w	d5, d4
	cmpi.w	#7, d5
	beq.s	.pequeno
	add.w	d3, d3			; 2 bytes por linha
	cmpi.w	#8, d4
	bcs.s	.pequeno
	addq.w	#1, d3
.pequeno:
	bset	d4, (a0,d3.w)
	rts

; mundo d2, quadro d0 = coluna, d1 = linha (de 16x16; em Rykros cada quadro vale 2x2) -> Z = 0 se explorado
PlusC_MpVisto:
	movem.l	d0-d1/a0, -(sp)
	lea	(PCa_Mundo0).l, a0
	tst.w	d2
	beq.s	.grande
	lea	(PCa_Mundo1).l, a0
	cmpi.w	#2, d2
	bne.s	.grande
	lea	(PCa_Mundo2).l, a0
	lsr.w	#1, d0
	lsr.w	#1, d1
	bra.s	.ve
.grande:
	add.w	d1, d1
	cmpi.w	#8, d0
	bcs.s	.ve
	addq.w	#1, d1
.ve:
	btst	d0, (a0,d1.w)
	movem.l	(sp)+, d0-d1/a0
	rts

; ---------------------------------------------------------------- a tela
PlusC_Mapa:				; rotina $20 do campo
	clr.b	(Opm_Campo).l
	addq.b	#1, (Opm_Campo).l
	jsr	(Opc_Abre).l
	bsr.w	PlusC_MapaMenu
	moveq	#0, d0
	move.l	d0, (Window_Option_Index).w
	move.w	d0, (Game_Mode_Routine).w
	move.b	d0, (Field_Input_Buffer).w
	jmp	(VInt_Prepare).l

; com a tela do Plus aberta -> d0 = 1, já de volta ao campo
PlusC_MapaMenu:
	move.b	#8, (Opm_Tela).l
	moveq	#0, d0
	move.b	(PCa_Mundo).l, d0
	bne.s	.tem
	lea	(CpT_Mapa).l, a0	; save antigo ou primeira cidade: nada a mostrar
	lea	(CpT_Aj_Volta).l, a1
	bsr.w	PlusC_Cabeca
	lea	(CpT_Mp_Sem).l, a0
	moveq	#13, d1
	move.w	#OpcA_Normal, d2
	jsr	(Opc_Centro).l
	bsr.w	PlusC_EsperaBotao
	jsr	(Opc_Fecha).l
	moveq	#1, d0
	rts
.tem:
	subq.w	#1, d0
	move.b	d0, (MpW_Mundo).l
	move	sr, -(sp)
	ori	#$700, sr
	move.l	#$40000000|(((MpV_Marca<<5)&$3FFF)<<16)|((MpV_Marca<<5)>>14), (a6)
	lea	(MpD_Marcas).l, a0
	moveq	#8*3-1, d0
.marca:
	move.l	(a0)+, (a5)
	dbf	d0, .marca
	move	(sp)+, sr
	bsr.w	PlusC_MpAbre
.quadro:
	addq.w	#1, (MpW_Tempo).l
	bsr.w	PlusC_MpRola
	bsr.w	PlusC_MpSprites
	jsr	(Opc_Quadro).l
	move.b	d0, d1
	andi.b	#$F0, d1
	bne.w	PlusC_MpFecha
	move.b	(Plus_Pad6_Novo).l, d1	; X também fecha
	andi.b	#4, d1
	bne.w	PlusC_MpFecha
	moveq	#1, d1
	btst	#1, d0
	bne.s	.lugar
	moveq	#-1, d1
	btst	#0, d0
	bne.s	.lugar
	moveq	#1, d1
	btst	#3, d0
	bne.s	.mundo
	moveq	#-1, d1
	btst	#2, d0
	beq.s	.quadro
.mundo:
	moveq	#0, d2
	move.b	(MpW_Mundo).l, d2
.outro:
	add.w	d1, d2
	bpl.s	.naoneg
	moveq	#2, d2
.naoneg:
	cmpi.w	#3, d2
	bcs.s	.cabe
	moveq	#0, d2
.cabe:
	cmp.b	(MpW_Mundo).l, d2
	beq.s	.quadro
	bsr.w	PlusC_MpTemMundo
	beq.s	.outro
	move.b	d2, (MpW_Mundo).l
	jsr	(Opc_SomMove).l
	bsr.w	PlusC_MpAbre
	bra.w	.quadro
.lugar:
	move.b	(MpW_Sel).l, d2
	ext.w	d2
.seguinte:
	add.w	d1, d2
	cmpi.w	#-2, d2
	bne.s	.naomenos
	moveq	#CpD_Lugares_N-1, d2
.naomenos:
	cmpi.w	#CpD_Lugares_N, d2
	bne.s	.naomais
	moveq	#-1, d2
.naomais:
	cmp.b	(MpW_Sel).l, d2
	beq.w	.quadro
	bsr.w	PlusC_MpLugar
	beq.s	.seguinte
	move.b	d2, (MpW_Sel).l
	jsr	(Opc_SomMove).l
	bsr.w	PlusC_MpNome
	bra.w	.quadro

; d2 = mundo -> Z = 0 se tem algo explorado
PlusC_MpTemMundo:
	movem.l	d0-d1/a0, -(sp)
	lea	(PCa_Mundo0).l, a0
	moveq	#7, d1
	tst.w	d2
	beq.s	.soma
	lea	(PCa_Mundo1).l, a0
	cmpi.w	#2, d2
	bne.s	.soma
	lea	(PCa_Mundo2).l, a0
	moveq	#1, d1
.soma:
	moveq	#0, d0
.laco:
	or.l	(a0)+, d0
	dbf	d1, .laco
	tst.l	d0
	movem.l	(sp)+, d0-d1/a0
	rts

; d2 = linha de CpD_Lugares, ou -1 = o grupo -> Z = 0 se aparece no mundo da tela; d3 = x, d4 = y no mapa
PlusC_MpLugar:
	movem.l	d0-d2/a0, -(sp)
	moveq	#0, d3
	moveq	#0, d4
	tst.w	d2
	bmi.s	.grupo
	add.w	d2, d2
	add.w	d2, d2
	lea	(CpD_Lugares).l, a0
	adda.w	d2, a0
	move.b	(a0)+, d2
	cmp.b	(MpW_Mundo).l, d2
	bne.s	.nao
	andi.w	#3, d2
	move.b	(a0)+, d3
	move.b	(a0)+, d4
	moveq	#0, d0
	move.b	(a0), d0
	move.w	d0, d1
	lsr.w	#3, d1
	lea	(PCa_Lugares).l, a0
	btst	d0, (a0,d1.w)
	beq.s	.nao
	move.w	d3, d0
	move.w	d4, d1
	lsr.w	#4, d0
	lsr.w	#4, d1
	bsr.w	PlusC_MpVisto
	beq.s	.nao
.sim:
	moveq	#1, d0
	bra.s	.fim
.grupo:
	move.b	(PCa_Mundo).l, d0
	subq.b	#1, d0
	cmp.b	(MpW_Mundo).l, d0
	bne.s	.sim			; outro mundo: ninguém escolhido, mas a volta passa por aqui
	bsr.w	PlusC_MpGrupo
	bra.s	.sim
.nao:
	moveq	#0, d0
.fim:
	movem.l	(sp)+, d0-d2/a0
	rts
PlusC_MpGrupo:				; -> d3, d4 = posição do grupo no mapa
	move.w	(PCa_X).l, d3
	move.w	(PCa_Y).l, d4
	addq.w	#8, d3
	addq.w	#8, d4
	lsr.w	#3, d3
	lsr.w	#3, d4
	cmpi.b	#3, (PCa_Mundo).l
	beq.s	.fim
	lsr.w	#1, d3
	lsr.w	#1, d4
.fim:
	andi.w	#$FF, d3
	andi.w	#$FF, d4
	rts

; põe o mundo MpW_Mundo na tela
PlusC_MpAbre:
	move.b	#-1, (MpW_Sel).l
	clr.w	(MpW_Tempo).l
	clr.w	(Sprite_Table_Buffer).w
	clr.l	(Sprite_Table_Buffer).w
	clr.l	(Sprite_Table_Buffer+4).w
	lea	(Palette_Line_4).w, a0
	moveq	#7, d0
.preto:
	clr.l	(a0)+
	dbf	d0, .preto
	jsr	(Opc_LimpaTudo).l
	jsr	(VInt_Prepare).l
; tiles: 1 a 1024; o 0 fica vazio
	move	sr, -(sp)
	ori	#$700, sr
	move.l	#$40000000, (a6)
	moveq	#7, d0
	moveq	#0, d1
.vazio:
	move.l	d1, (a5)
	dbf	d0, .vazio
	move	(sp)+, sr
	moveq	#0, d2
	move.b	(MpW_Mundo).l, d2
	move.w	d2, d0
	add.w	d0, d0
	add.w	d0, d0
	lea	(MpD_Imagens).l, a0
	movea.l	(a0,d0.w), a0
	move.w	#$20, d3		; endereço na VRAM
	moveq	#63, d4
.bloco:					; 512 bytes por vez, com as interrupções fechadas só durante o bloco
	moveq	#0, d0
	move.w	d3, d0
	lsl.l	#2, d0
	lsr.w	#2, d0
	ori.w	#$4000, d0
	swap	d0
	move	sr, -(sp)
	ori	#$700, sr
	move.l	d0, (a6)
	moveq	#127, d1
.copia:
	move.l	(a0)+, (a5)
	dbf	d1, .copia
	move	(sp)+, sr
	addi.w	#512, d3
	dbf	d4, .bloco
; plano B: 64x32 em $E000, a imagem nas colunas 4 a 35, com a linha 0 na linha 3 do plano
	moveq	#0, d5			; linha da imagem
.linha:
	move.w	d5, d0
	addq.w	#3, d0
	andi.w	#31, d0
	lsl.w	#7, d0
	addi.w	#$6000, d0
	swap	d0
	move.w	#3, d0
	move	sr, -(sp)
	ori	#$700, sr
	move.l	d0, (a6)
	moveq	#0, d0
	move.l	d0, (a5)
	move.l	d0, (a5)
	moveq	#0, d6			; coluna
.coluna:
	move.w	d6, d0
	move.w	d5, d1
	lsr.w	#1, d0
	lsr.w	#1, d1
	bsr.w	PlusC_MpVisto
	beq.s	.nevoa
	move.w	d5, d0
	lsl.w	#5, d0
	add.w	d6, d0
	addi.w	#$6001, d0
	bra.s	.poe
.nevoa:
	moveq	#0, d0
.poe:
	move.w	d0, (a5)
	addq.w	#1, d6
	cmpi.w	#32, d6
	bne.s	.coluna
	moveq	#13, d1
	moveq	#0, d0
.resto:
	move.l	d0, (a5)
	dbf	d1, .resto
	move	(sp)+, sr
	addq.w	#1, d5
	cmpi.w	#32, d5
	bne.s	.linha
; janela no plano A
	moveq	#3, d1
.janela:
	moveq	#4, d0
	moveq	#32, d3
	moveq	#0, d2
	jsr	(Opc_Faixa).l
	addq.w	#1, d1
	cmpi.w	#25, d1
	bne.s	.janela
	moveq	#0, d0
	move.b	(MpW_Mundo).l, d0
	add.w	d0, d0
	add.w	d0, d0
	lea	(OpcL_Mundos).l, a0
	movea.l	(a0,d0.w), a0
	moveq	#1, d1
	move.w	#OpcA_Titulo, d2
	jsr	(Opc_Centro).l
	bsr.w	PlusC_MpNome
	bsr.w	PlusC_MpMira
	move.w	(MpW_Alvo).l, (MpW_Rola).l
	bsr.w	PlusC_MpRola
	bsr.w	PlusC_MpSprites
	moveq	#0, d0
	move.b	(MpW_Mundo).l, d0
	lsl.w	#5, d0
	lea	(MpD_Cores).l, a0
	adda.w	d0, a0
	lea	(Palette_Line_4).w, a1
	moveq	#7, d0
.cores:
	move.l	(a0)+, (a1)+
	dbf	d0, .cores
	jmp	(VInt_Prepare).l

; nome do lugar escolhido e ajuda, embaixo
PlusC_MpNome:
	moveq	#25, d1
	moveq	#2, d4
	jsr	(Opc_LimpaLinhas).l
	move.b	(MpW_Sel).l, d0
	bmi.s	.grupo
	ext.w	d0
	add.w	d0, d0
	add.w	d0, d0
	lea	(CpD_Lugares).l, a0
	moveq	#0, d1
	move.b	3(a0,d0.w), d1
	lsl.w	#2, d1
	lea	(OpcL_Lugares).l, a0
	movea.l	(a0,d1.w), a0
	bra.s	.poe
.grupo:
	move.b	(PCa_Mundo).l, d0
	subq.b	#1, d0
	cmp.b	(MpW_Mundo).l, d0
	bne.s	.ajuda
	lea	(CpT_Mp_Aqui).l, a0
.poe:
	moveq	#25, d1
	move.w	#OpcA_Escolhido, d2
	jsr	(Opc_Centro).l
.ajuda:
	lea	(CpT_Mp_Aj).l, a0
	moveq	#0, d2
	moveq	#0, d3
.mundos:
	bsr.w	PlusC_MpTemMundo
	beq.s	.proximo
	addq.w	#1, d3
.proximo:
	addq.w	#1, d2
	cmpi.w	#3, d2
	bne.s	.mundos
	cmpi.w	#1, d3
	bls.s	.uma
	lea	(CpT_Mp_Aj2).l, a0
.uma:
	moveq	#26, d1
	move.w	#OpcA_Normal, d2
	jsr	(Opc_Centro).l
; rolagem que deixa o escolhido no meio
PlusC_MpMira:
	move.b	(MpW_Sel).l, d2
	ext.w	d2
	bsr.w	PlusC_MpLugar
	subi.w	#88, d4
	bpl.s	.cima
	moveq	#0, d4
.cima:
	moveq	#80, d0
	cmpi.b	#1, (MpW_Mundo).l	; Dezolis só usa as 104 linhas de cima
	bne.s	.baixo
	moveq	#0, d0
.baixo:
	cmp.w	d0, d4
	bls.s	.poe
	move.w	d0, d4
.poe:
	move.w	d4, (MpW_Alvo).l
	rts

PlusC_MpRola:
	move.w	(MpW_Rola).l, d0
	move.w	(MpW_Alvo).l, d1
	cmp.w	d0, d1
	beq.s	.fim
	bcs.s	.sobe
	addq.w	#2, d0
	cmp.w	d0, d1
	bcc.s	.fim
	move.w	d1, d0
	bra.s	.fim
.sobe:
	subq.w	#2, d0
	cmp.w	d0, d1
	bls.s	.fim
	move.w	d1, d0
.fim:
	move.w	d0, (MpW_Rola).l
	move.w	d0, (Camera_Y_Pos_BG).w
	rts

; marcas: o escolhido, o grupo e os lugares visitados
PlusC_MpSprites:
	lea	(Sprite_Table_Buffer).w, a1
	moveq	#1, d5			; elo do próximo
	move.b	(MpW_Sel).l, d2
	bmi.s	.grupo
	ext.w	d2
	bsr.w	PlusC_MpLugar
	move.w	#$E000|(MpV_Marca+2), d6
	btst	#3, (MpW_Tempo+1).l
	bne.s	.grupo
	bsr.s	.um
.grupo:
	move.b	(PCa_Mundo).l, d0
	subq.b	#1, d0
	cmp.b	(MpW_Mundo).l, d0
	bne.s	.lugares
	btst	#4, (MpW_Tempo+1).l
	bne.s	.lugares
	bsr.w	PlusC_MpGrupo
	move.w	#$E000|MpV_Marca, d6
	bsr.s	.um
.lugares:
	moveq	#0, d2
	move.w	#$E000|(MpV_Marca+1), d6
.laco:
	bsr.w	PlusC_MpLugar
	beq.s	.prox
	bsr.s	.um
.prox:
	addq.w	#1, d2
	cmpi.w	#CpD_Lugares_N, d2
	bne.s	.laco
	cmpa.w	#Sprite_Table_Buffer, a1
	bne.s	.termina
	clr.l	(a1)+
	clr.l	(a1)+
.termina:
	clr.b	-5(a1)			; último elo = 0
	rts
.um:					; d3, d4 = ponto do mapa
	move.w	d4, d0
	sub.w	(MpW_Rola).l, d0
	bmi.s	.fora
	cmpi.w	#176, d0
	bcc.s	.fora
	addi.w	#128+24-4, d0
	move.w	d0, (a1)+
	move.w	d5, (a1)+		; 8x8, elo
	move.w	d6, (a1)+
	move.w	d3, d0
	addi.w	#128+32-4, d0
	move.w	d0, (a1)+
	addq.w	#1, d5
.fora:
	rts

; devolve o campo
PlusC_MpFecha:
	jsr	(Opc_SomEscolhe).l
	clr.l	(Sprite_Table_Buffer).w
	clr.l	(Sprite_Table_Buffer+4).w
	lea	(Palette_Table_Buffer).w, a0
	moveq	#$1F, d7
	trap	#0
	jsr	(VInt_Prepare).l
	jsr	(Opc_DevolveTiles).l
	jsr	(VInt_Prepare).l
	lea	(OpcG_Pal+MpG_N).l, a0	; a carga dos tiles usa Chunk_Table: a guarda da tela vai para a pilha
	moveq	#MpG_N/4-1, d0
.guarda:
	move.l	-(a0), -(sp)
	dbf	d0, .guarda
	move.w	(Field_Map_Index).w, d0
	add.w	d0, d0
	add.w	d0, d0
	lea	(FieldMapPtrs).l, a0
	movea.l	(a0,d0.w), a0
	addq.l	#2, a0
	jsr	(loc_519D2).l
	jsr	(loc_51A1A).l
	jsr	(loc_51A7A).l
	movea.l	sp, a2
	lea	OpcG_Cam-OpcG_Pal(a2), a0
	lea	(Camera_Y_Pos_FG).w, a1
	moveq	#3, d0
.camera:
	move.l	(a0)+, (a1)+
	dbf	d0, .camera
	move.l	OpcG_Desv-OpcG_Pal(a2), (PlusW_DesvA).l
	move.w	OpcG_Mapa-OpcG_Pal(a2), (PlusW_MapaA).l
	movea.l	(Map_Chunk_Addr).w, a0
	jsr	(Map_LoadChunks).l
	jsr	(RefreshPlaneFG).l	; a arte de alguns mapas passa por cima dos planos na RAM
	jsr	(RefreshPlaneBG).l
	jsr	(DMAPlanes_VInt).l
	jsr	(Field_LoadSprites).l
	jsr	(Field_BuildSprites).l
	jsr	(VInt_Prepare).l
	movea.l	sp, a0
	lea	(Palette_Table_Buffer).w, a1
	moveq	#$1F, d0
.cor:
	move.l	(a0)+, (a1)+
	dbf	d0, .cor
	move.l	OpcG_HInt-OpcG_Pal(sp), (HInt_Addr).w
	lea	MpG_N(sp), sp
	clr.b	(Opm_Tela).l
	cmpi.l	#HInt, (HInt_Addr).w
	beq.s	.pronto
	move.w	#$8014, (a6)
.pronto:
	jsr	(VInt_Prepare).l
	moveq	#1, d0
	rts
MpG_N          = $190			; OpcG_Pal até depois de OpcG_Mapa

MpD_Imagens:
	dc.l	MpD_Mundo0, MpD_Mundo1, MpD_Mundo2
MpD_Marcas:				; grupo: losango vermelho e branco; lugar: quadrado branco; escolhido: moldura
	dc.l	$000EE000, $00EFFE00, $0EFFFFE0, $EFFEEFFE, $EFFEEFFE, $0EFFFFE0, $00EFFE00, $000EE000
	dc.l	$00000000, $00000000, $00EEEE00, $00EFFE00, $00EFFE00, $00EEEE00, $00000000, $00000000
	dc.l	$FFF00FFF, $F000000F, $F000000F, $00000000, $00000000, $F000000F, $F000000F, $FFF00FFF
MpD_Cores:	binclude	"plus/mundo_pal.bin"
	even
MpD_Mundo0:	binclude	"plus/mundo_0.bin"
MpD_Mundo1:	binclude	"plus/mundo_1.bin"
MpD_Mundo2:	binclude	"plus/mundo_2.bin"
	even
