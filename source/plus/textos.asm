; Phantasy Star IV Plus: textos em português e espanhol e troca de idioma.
;
; O jogo continua andando pelas tabelas inglesas; na hora de ler um texto, Plus_TextoA0 troca o endereço inglês pelo
; português.  Tudo em plus/pt/ sai de tools/portugues.py (que por sua vez lê texto/pt/); tools/gera_plus.py refaz tudo.

; a0 = começo de um texto inglês -> o mesmo texto em português ou espanhol, se o idioma pedir e ele existir.
; Só mexe em a0 (e no CCR).  Endereço que não é começo de texto (RAM, texto já em português) volta igual.
Plus_TextoA0:
	tst.b	(Opc_Idioma).l
	beq.s	.volta
	cmpa.l	#Plus_PT_Menu0, a0
	bcc.s	.volta
	movem.l	d0-d2/a1, -(sp)
	lea	(Plus_PT_Mapa).l, a1
	move.w	#Plus_PT_Mapa_Fim-Plus_PT_Mapa, d1	; depois do último
	cmpi.b	#2, (Opc_Idioma).l
	bne.s	.mapa
	lea	(Plus_ES_Mapa).l, a1
	move.w	#Plus_ES_Mapa_Fim-Plus_ES_Mapa, d1
.mapa:
	moveq	#0, d0				; primeiro da faixa, em bytes
.busca:
	cmp.w	d0, d1
	bls.s	.sai
	move.w	d0, d2
	add.w	d1, d2				; cabe em 16 bits: o mapa tem menos de 32 KB
	lsr.w	#1, d2
	andi.w	#$FFF8, d2
	cmpa.l	(a1,d2.w), a0
	beq.s	.achou
	bcs.s	.abaixo
	move.w	d2, d0
	addq.w	#8, d0
	bra.s	.busca
.abaixo:
	move.w	d2, d1
	bra.s	.busca
.achou:
	movea.l	4(a1,d2.w), a0
.sai:
	movem.l	(sp)+, d0-d2/a1
.volta:
	rts

; d0 = número do nome * 2 (VWFMenu_StripMap) -> a0 = o nome no idioma escolhido.  Usa d0 e a2.
Plus_NomeA0:
	tst.b	(Opc_Idioma).l
	bne.s	.outro
	lea	(VWFMenu_NameIdx).l, a2
	lea	(VWFMenu_NameText).l, a0
	bra.s	.pega
.outro:
	lea	(Plus_PT_NomeIdx).l, a2
	lea	(Plus_PT_NomeText).l, a0
	cmpi.b	#2, (Opc_Idioma).l
	bne.s	.pega
	lea	(Plus_ES_NomeIdx).l, a2
	lea	(Plus_ES_NomeText).l, a0
.pega:
	move.w	(a2,d0.w), d0
	andi.l	#$FFFF, d0
	adda.l	d0, a0
	rts

; Descrição curta (uma linha, até 184 px na fonte de menu, termina em $FE), para LoadWindowTiles ou loc_27DB92.
; d0.w = ID (1 em diante); a0 = Plus_DescTecnica, Plus_DescHabilidade ou Plus_DescItem -> a0 = texto.  Usa d0.
Plus_Descricao:
	subq.w	#1, d0
	mulu.w	#12, d0
	adda.w	d0, a0
	jmp	(Opc_Par).l

	even
Plus_PT_Mapa:
	include	"plus/pt/mapa.asm"
Plus_PT_Mapa_Fim:
	if (Plus_PT_Mapa_Fim-Plus_PT_Mapa) > $7FF8
	error "mapa de textos grande demais para a busca de 16 bits"
	endif
Plus_ES_Mapa:
	include	"plus/es/mapa.asm"
Plus_ES_Mapa_Fim:
	if (Plus_ES_Mapa_Fim-Plus_ES_Mapa) > $7FF8
	error "mapa de textos grande demais para a busca de 16 bits"
	endif
Plus_PT_NomeIdx:	binclude	"plus/pt/nomeidx.bin"
	even
Plus_PT_NomeText:	binclude	"plus/pt/nomes.bin"
	even
Plus_ES_NomeIdx:	binclude	"plus/es/nomeidx.bin"
	even
Plus_ES_NomeText:	binclude	"plus/es/nomes.bin"
	even
; De Plus_PT_Menu0 a Plus_PT_Menu1 tudo é composto pela fonte de menu (última linha da VWFMenu_ChromeTable).
Plus_PT_Menu0:	binclude	"plus/pt/menu0.bin"
	even
	include	"plus/pt/descricoes.asm"
Plus_PT_Menu1:	binclude	"plus/pt/menu1.bin"
Plus_PT_Menu1_Fim:
	even
Plus_PT_Dia:	binclude	"plus/pt/dia.bin"
	even
Plus_PT_Arvores:	binclude	"plus/pt/arvores.bin"
Plus_PT_Arvores_Fim:
	even
Plus_ES_Menu0:	binclude	"plus/es/menu0.bin"
	even
Plus_ES_Menu1:	binclude	"plus/es/menu1.bin"
Plus_ES_Menu1_Fim:
	even
Plus_ES_Dia:	binclude	"plus/es/dia.bin"
	even
Plus_ES_Arvores:	binclude	"plus/es/arvores.bin"
Plus_ES_Arvores_Fim:
	even
