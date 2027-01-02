; Phantasy Star IV Plus: diário, combinações, curar o grupo e mapa do mundo. Telas cheias, abertas pelo menu de START (Opc_Abre já
; foi chamado) ou, no caso do mapa, por X no campo. Usam o desenho das telas de opções (plus/opcoes.asm).

CpW            = Chunk_Table+$1000	; área de trabalho com a tela aberta: os blocos do mapa são recarregados ao fechar

; d0 = 0 diário, 1 mapa, 2 curar, 3 combinações -> d0 = 1 se o campo já foi devolvido (mapa), 0 para voltar ao menu
PlusC_Menu:
	add.w	d0, d0
	add.w	d0, d0
	jsr	.tab(pc,d0.w)
	rts
.tab:
	bra.w	PlusC_Diario
	bra.w	PlusC_MapaMenu
	bra.w	PlusC_Curar
	bra.w	PlusC_CurarIt
	bra.w	PlusC_Combos

; limpa, título centrado a0 na linha 1 e ajuda a1 na linha 26
PlusC_Cabeca:
	jsr	(Opc_LimpaTudo).l
	moveq	#1, d1
	move.w	#OpcA_Titulo, d2
	jsr	(Opc_Centro).l
	movea.l	a1, a0
	moveq	#26, d1
	move.w	#OpcA_Fraco, d2
	jmp	(Opc_Centro).l

; linha horizontal na linha d1
PlusC_Risco:
	moveq	#1, d0
	moveq	#38, d3
	move.w	#OpcA_Normal+OpcG_Traco, d2
	jmp	(Opc_Faixa).l

; espera qualquer botão A, B, C ou START
PlusC_EsperaBotao:
	jsr	(Opc_Quadro).l
	andi.b	#$F0, d0
	beq.s	PlusC_EsperaBotao
	rts

; ================================================================ diário
; -> a1 = registro do passo atual em CpD_Passos
PlusC_PassoAtual:
	movem.l	d0/d7, -(sp)
	lea	(CpD_Passos).l, a1
	moveq	#CpD_Passos_N-1, d7
.laco:
	moveq	#0, d0
	move.b	(a1), d0
	cmpi.b	#$FF, d0
	beq.s	.dois
	jsr	(EventFlags_Test).l
	beq.s	.prox
.dois:
	moveq	#0, d0
	move.b	1(a1), d0
	cmpi.b	#$FF, d0
	beq.s	.tres
	jsr	(EventFlags_Test).l
	beq.s	.prox
.tres:
	moveq	#0, d0
	move.b	2(a1), d0
	cmpi.b	#$FF, d0
	beq.s	.fim
	jsr	(EventFlags_Test).l
	beq.s	.fim
.prox:
	lea	12(a1), a1
	dbf	d7, .laco
	lea	-12(a1), a1
.fim:
	movem.l	(sp)+, d0/d7
	rts

PlusC_Diario:
	move.b	#5, (Opm_Tela).l
	lea	(CpT_Diario).l, a0
	lea	(CpT_Aj_Volta).l, a1
	bsr.w	PlusC_Cabeca
	moveq	#3, d1
	bsr.w	PlusC_Risco
	lea	(CpT_Objetivo).l, a0
	moveq	#1, d0
	moveq	#5, d1
	move.w	#OpcA_Fraco, d2
	jsr	(Opc_TextoPar).l
	bsr.w	PlusC_PassoAtual
	move.b	3(a1), (CpW).l		; número do passo (testes)
	movea.l	4(a1), a0
	moveq	#1, d0
	moveq	#7, d1
	move.w	#OpcA_Escolhido, d2
	jsr	(Opc_TextoPar).l
	movea.l	8(a1), a0
	moveq	#9, d1
	move.w	#OpcA_Normal, d2
	jsr	(Opc_TextoPar).l
; trabalhos da Guilda aceitos e ainda não pagos
	lea	(CpD_Guilda).l, a1
	moveq	#20, d4
.guilda:
	moveq	#0, d0
	move.b	(a1), d0
	cmpi.b	#$FF, d0
	beq.s	.fim
	jsr	(EventFlags_Test).l
	beq.s	.prox
	moveq	#0, d0
	move.b	1(a1), d0
	jsr	(EventFlags_Test).l
	bne.s	.prox
	moveq	#0, d0
	move.b	2(a1), d0
	cmpi.b	#$FF, d0
	beq.s	.vale
	jsr	(EventFlags_Test).l
	bne.s	.prox
.vale:
	cmpi.w	#20, d4
	bne.s	.linha
	moveq	#17, d1
	bsr.w	PlusC_Risco
	lea	(CpT_Guilda).l, a0
	moveq	#1, d0
	moveq	#18, d1
	move.w	#OpcA_Fraco, d2
	jsr	(Opc_TextoPar).l
.linha:
	cmpi.w	#23, d4
	bhi.s	.fim
	movea.l	4(a1), a0
	moveq	#1, d0
	move.w	d4, d1
	move.w	#OpcA_Normal, d2
	jsr	(Opc_TextoPar).l
	addq.w	#3, d4
.prox:
	addq.l	#8, a1
	bra.s	.guilda
.fim:
	bsr.w	PlusC_EsperaBotao
	moveq	#0, d0
	rts

; ================================================================ combinações
CbW_Cursor     = CpW			; byte
CbW_Pode       = CpW+2			; 14 bytes: 1 = o grupo atual pode fazer
CbW_Masc       = CpW+$10		; 4 bytes: quem do grupo sabe cada técnica da linha em exame

; d0 = técnica (ou $80 + habilidade) -> d1 = bits de quem do grupo atual sabe (bit 0 = primeiro)
PlusC_QuemSabe:
	movem.l	d2-d5/a0-a2, -(sp)
	moveq	#0, d1
	lea	(Current_Party_Slots).w, a0
	moveq	#0, d4
.pessoa:
	moveq	#0, d2
	move.b	(a0)+, d2
	bmi.s	.fim
	lsl.w	#7, d2
	lea	(Character_Stats).w, a1
	adda.w	d2, a1
	lea	techs(a1), a2
	moveq	#$F, d3
	move.b	d0, d5
	bclr	#7, d5
	beq.s	.busca
	lea	skills(a1), a2
	moveq	#7, d3
.busca:
	tst.b	(a2)
	beq.s	.nada
	cmp.b	(a2), d5
	beq.s	.sabe
.nada:
	addq.l	#1, a2
	tst.b	d0			; as habilidades têm 8 bytes; as técnicas, 16
	dbf	d3, .busca
	bra.s	.prox
.sabe:
	bset	d4, d1
.prox:
	addq.w	#1, d4
	cmpi.w	#5, d4
	bcs.s	.pessoa
.fim:
	movem.l	(sp)+, d2-d5/a0-a2
	rts

; d6 = quantas técnicas faltam casar, a2 = máscaras, d5 = quem já foi usado -> Z = 0 se dá (cada uma com uma pessoa diferente)
PlusC_Casa:
	tst.w	d6
	bne.s	.tem
	moveq	#1, d0
	rts
.tem:
	movem.l	d4-d6/a2, -(sp)
	move.b	(a2)+, d4
	subq.w	#1, d6
	moveq	#4, d3
.tenta:
	btst	d3, d4
	beq.s	.prox
	btst	d3, d5
	bne.s	.prox
	bset	d3, d5
	move.w	d3, -(sp)
	bsr.w	PlusC_Casa
	movem.w	(sp)+, d3		; movem não mexe nos sinais
	bne.s	.fim
	bclr	d3, d5
.prox:
	dbf	d3, .tenta
	moveq	#0, d0
.fim:
	movem.l	(sp)+, d4-d6/a2
	rts

; enche CbW_Pode pela tabela do próprio jogo (ComboSetupData)
PlusC_VeCombos:
	lea	(ComboSetupData).l, a1
	lea	(CbW_Pode).l, a3
	moveq	#13, d7
.combo:
	clr.b	(a3)
	moveq	#0, d6
	move.b	(a1)+, d6
	andi.w	#$F, d6
.linha:
	cmpi.b	#$FF, (a1)
	beq.s	.prox
	lea	(CbW_Masc).l, a2
	move.w	d6, d2
	subq.w	#1, d2
.tec:
	move.b	(a1)+, d0
	bsr.w	PlusC_QuemSabe
	move.b	d1, (a2)+
	dbf	d2, .tec
	lea	(CbW_Masc).l, a2
	moveq	#0, d5
	bsr.w	PlusC_Casa
	beq.s	.linha
	move.b	#1, (a3)
	bra.s	.linha
.prox:
	addq.l	#1, a1
	addq.l	#1, a3
	dbf	d7, .combo
	rts

PlusC_Combos:
	move.b	#6, (Opm_Tela).l
	clr.b	(CbW_Cursor).l
	bsr.w	PlusC_VeCombos
	lea	(CpT_Combos).l, a0
	lea	(CpT_Aj_Volta).l, a1
	bsr.w	PlusC_Cabeca
	lea	(CpT_Cb_Pode).l, a0
	moveq	#2, d0
	moveq	#3, d1
	move.w	#OpcA_Fraco, d2
	jsr	(Opc_TextoPar).l
	moveq	#19, d1
	bsr.w	PlusC_Risco
.desenha:
	moveq	#0, d5
.item:
	move.w	d5, d1
	moveq	#3, d0
	cmpi.w	#7, d5
	bcs.s	.col
	subq.w	#7, d1
	moveq	#22, d0
.col:
	add.w	d1, d1
	addq.w	#5, d1
	lea	(CbW_Pode).l, a1
	move.w	#OpcA_Fraco, d2
	tst.b	(a1,d5.w)
	beq.s	.cor
	move.w	#OpcA_Normal, d2
.cor:
	cmp.b	(CbW_Cursor).l, d5
	bne.s	.nome
	move.w	#OpcA_Escolhido, d2
.nome:
	move.w	d2, d4
	moveq	#1, d3
	subq.w	#2, d0
	tst.b	(a1,d5.w)
	beq.s	.semmais
	addi.w	#CpG_Mais, d2
.semmais:
	jsr	(Opc_Faixa).l
	addq.w	#2, d0
	move.w	d4, d2
	bsr.w	.registro
	movea.l	(a1), a0
	jsr	(Opc_TextoPar).l
	addq.w	#1, d5
	cmpi.w	#14, d5
	bne.s	.item
; detalhe da combinação do cursor
	moveq	#20, d1
	moveq	#5, d4
	jsr	(Opc_LimpaLinhas).l
	moveq	#0, d5
	move.b	(CbW_Cursor).l, d5
	bsr.w	.registro
	lea	(CpT_Cb_Livre).l, a0
	tst.b	4(a1)
	beq.s	.ordem
	lea	(CpT_Cb_Ordem).l, a0
.ordem:
	moveq	#1, d0
	moveq	#20, d1
	move.w	#OpcA_Fraco, d2
	jsr	(Opc_TextoPar).l
	moveq	#0, d6
	move.b	5(a1), d6
	addq.l	#6, a1
	moveq	#1, d4			; com dois participantes cabe uma linha em branco entre eles
	cmpi.w	#2, d6
	bne.s	.parte
	moveq	#2, d4
.parte:
	add.w	d4, d1
	movea.l	(a1)+, a0
	moveq	#1, d0
	move.w	#OpcA_Normal, d2
	jsr	(Opc_TextoPar).l
	bsr.w	.quem
	addq.l	#8, a1
	subq.w	#1, d6
	bne.s	.parte
.laco:
	jsr	(Opc_Quadro).l
	move.b	d0, d1
	andi.b	#$F0, d1
	bne.s	.sai
	moveq	#0, d1
	move.b	(CbW_Cursor).l, d1
	btst	#0, d0
	beq.s	.baixo
	subq.w	#1, d1
	bpl.s	.baixo
	moveq	#13, d1
.baixo:
	btst	#1, d0
	beq.s	.lado
	addq.w	#1, d1
	cmpi.w	#14, d1
	bcs.s	.lado
	moveq	#0, d1
.lado:
	andi.b	#$C, d0
	beq.s	.muda
	addq.w	#7, d1
	cmpi.w	#14, d1
	bcs.s	.muda
	subi.w	#14, d1
.muda:
	cmp.b	(CbW_Cursor).l, d1
	beq.s	.laco
	move.b	d1, (CbW_Cursor).l
	jsr	(Opc_SomMove).l
	bra.w	.desenha
.sai:
	moveq	#0, d0
	rts
.registro:				; d5 = combinação -> a1
	lea	(CpD_Combos).l, a1
	move.w	d5, d3
	add.w	d3, d3
	add.w	d3, d3
	movea.l	(a1,d3.w), a1
	rts
; nomes de quem sabe alguma das técnicas do registro a1 (quantas.b, técnicas), a partir da coluna 28 da linha d1
.quem:
	movem.l	d1-d7/a1, -(sp)
	move.w	d1, d7
	moveq	#0, d6
	moveq	#0, d5
	move.b	(a1)+, d5
	subq.w	#1, d5
.id:
	move.b	(a1)+, d0
	bsr.w	PlusC_QuemSabe
	or.b	d1, d6
	dbf	d5, .id
	moveq	#26, d0
	move.w	d7, d1
	move.w	#OpcA_Titulo, d2
	tst.b	d6
	bne.s	.nomes
	lea	(CpT_Cb_Ninguem).l, a0
	move.w	#OpcA_Fraco, d2
	jsr	(Opc_TextoPar).l
	bra.s	.fimquem
.nomes:
	lea	(Current_Party_Slots).w, a1
	moveq	#4, d5
.nomeia:
	moveq	#0, d3
	move.b	(a1)+, d3
	lsr.b	#1, d6
	bcc.s	.outro
	cmpi.w	#37, d0
	bcc.s	.fimquem
	add.w	d3, d3
	add.w	d3, d3
	lea	(OpcL_Nomes).l, a0
	movea.l	(a0,d3.w), a0
	jsr	(Opc_TextoPar).l
	addq.w	#6, d0
.outro:
	dbf	d5, .nomeia
.fimquem:
	movem.l	(sp)+, d1-d7/a1
	rts

; ================================================================ curar o grupo
; Procura o menor gasto de TP com o valor médio de cada cura (Mental + força da técnica). Todo custo é múltiplo de 3, então a conta
; é por unidades de 3 TP: CuW_F[n] = o máximo que n unidades curam numa pessoa, CuW_G[n] = o mesmo para o grupo inteiro.
; Na hora de curar vale o sorteio do próprio jogo (GetItemTechSkillEffect) e a conta é refeita depois de cada técnica.
CuW            = CpW
CuW_P          = CuW			; 5 fichas de $10
CuP_Ficha      = 0			; long
CuP_HP         = 4			; word
CuP_Max        = 6
CuP_TP         = 8
CuP_Status     = $A			; byte
CuP_Vale       = $B			; byte: 1 = existe e pode ser curado, 2 = androide, 0 = vazio
CuP_Gasto      = $C			; word
CuP_Id         = $E			; byte
CuW_N          = CuW+$50		; word: quantos no grupo
CuW_Real       = CuW+$52		; byte: 0 = só a conta, 1 = valendo
CuW_Total      = CuW+$54		; word: TP gasto
CuW_Uma        = CuW+$58		; curas de uma pessoa: unidades.b, técnica.b, quem.w, valor.w; termina em 0.w
CuW_Todos      = CuW+$C0		; curas do grupo, idem
CuW_F          = CuW+$140		; 65 palavras
CuW_FE         = CuW+$1C2		; 65 palavras: endereço da cura escolhida
CuW_G          = CuW+$244
CuW_GE         = CuW+$2C6
CuW_Antes      = CuW+$348		; 5 palavras: HP de antes
Cu_Unid        = 64
CuW_Modo       = CuW+$56		; byte: 0 = tecnicas, 1 = itens
CuW_Est        = CuW+$352		; 7 bytes: unidades de cada item de cura (Cu_Itens)
CuW_Uso        = CuW+$35A		; 7 bytes: quantas a conta usa

PlusC_CurarIt:
	move.b	#1, (CuW_Modo).l
	lea	(CpT_CurarIt).l, a0
	bra.s	PlusC_CurarJa
PlusC_Curar:
	clr.b	(CuW_Modo).l
	lea	(CpT_Curar).l, a0
PlusC_CurarJa:
	move.b	#7, (Opm_Tela).l
	lea	(CpT_Cu_Sim).l, a1
	tst.b	(Opc_Controle).l	; Xbox: o nome do botao de la
	bne.s	+
	lea	(CpT_Cu_SimX).l, a1
+
	bsr.w	PlusC_Cabeca
	moveq	#3, d1
	bsr.w	PlusC_Risco
	bsr.w	PlusC_CuCarrega
	lea	(CuW_P+CuP_HP).l, a0
	lea	(CuW_Antes).l, a1
	moveq	#4, d7
.antes:
	move.w	(a0), (a1)+
	lea	$10(a0), a0
	dbf	d7, .antes
	clr.b	(CuW_Real).l
	bsr.w	PlusC_CuPlano
	bsr.w	PlusC_CuDesenha
	lea	(CpT_Cu_Gasta).l, a0
	bsr.w	.modo
	bsr.w	.total
	tst.w	(CuW_Total).l
	bne.s	.espera
	lea	(CpT_Cu_Nada).l, a0
	bsr.w	PlusC_CuFalta
	beq.w	.msg
	lea	(CpT_Cu_Sem).l, a0
	bsr.w	.modo
	bra.s	.msg
.espera:
	bsr.w	PlusC_CuFalta
	beq.s	.laco
	lea	(CpT_Cu_Parcial).l, a0
	bsr.w	.avisa
.laco:
	jsr	(Opc_Quadro).l
	btst	#4, d0
	bne.s	.sai
	andi.b	#$E0, d0
	beq.s	.laco
	bpl.s	.cura			; START também volta
	bra.s	.sai
.cura:
	bsr.w	PlusC_CuCarrega
	move.b	#1, (CuW_Real).l
	bsr.w	PlusC_CuPlano
	move.b	#SFXID_Res, (Sound_Index&$FFFFFF).l
	moveq	#4, d1
	moveq	#21, d4
	jsr	(Opc_LimpaLinhas).l
	bsr.w	PlusC_CuDesenha
	lea	(CpT_Cu_Feito).l, a0
	bsr.w	.modo
	bsr.s	.total
	moveq	#26, d1
	moveq	#1, d4
	jsr	(Opc_LimpaLinhas).l
	lea	(CpT_Aj_Volta).l, a0
	move.w	#OpcA_Fraco, d2
	jsr	(Opc_Centro).l
	bra.s	.fim
.msg:
	bsr.s	.avisa
.fim:
	bsr.w	PlusC_EsperaBotao
.sai:
	moveq	#0, d0
	rts
.modo:					; o texto dos itens vem logo depois do das tecnicas
	tst.b	(CuW_Modo).l
	beq.s	.modof
	lea	CpT_Cu_GastaIt-CpT_Cu_Gasta(a0), a0
.modof:
	rts
.avisa:
	moveq	#22, d1
	move.w	#OpcA_Titulo, d2
	jmp	(Opc_Centro).l
.total:
	moveq	#3, d0
	moveq	#19, d1
	move.w	#OpcA_Normal, d2
	jsr	(Opc_TextoPar).l
	moveq	#0, d3
	move.w	(CuW_Total).l, d3
	moveq	#36, d0
	move.w	#OpcA_Escolhido, d2
	jmp	(Opc_Numero).l

; Z = 0 se ainda falta curar alguém
PlusC_CuFalta:
	movem.l	d0-d1/d7/a1, -(sp)
	lea	(CuW_P).l, a1
	moveq	#4, d7
.laco:
	cmpi.b	#1, CuP_Vale(a1)
	bne.s	.prox
	move.b	CuP_Status(a1), d0
	andi.b	#StatusPoisoned_Mask|StatusParalyzed_Mask|StatusDead_Mask, d0
	bne.s	.sai
	bsr.w	PlusC_CuFaltaHP
	bne.s	.sai
.prox:
	lea	$10(a1), a1
	dbf	d7, .laco
	moveq	#0, d0
.sai:
	movem.l	(sp)+, d0-d1/d7/a1
	rts

; a1 = ficha -> d1 = HP que falta (0 se morto, androide, ou se faltar só 1/16 do máximo); sinais por d1
PlusC_CuFaltaHP:
	moveq	#0, d1
	cmpi.b	#1, CuP_Vale(a1)
	bne.s	.fim
	btst	#StatusDead, CuP_Status(a1)
	bne.s	.fim
	move.w	CuP_Max(a1), d1
	move.w	d1, -(sp)
	sub.w	CuP_HP(a1), d1
	move.w	(sp)+, d0
	lsr.w	#4, d0
	cmp.w	d0, d1
	bhi.s	.fim
	moveq	#0, d1
.fim:
	tst.w	d1
	rts

PlusC_CuCarrega:
	lea	(CuW_P).l, a1
	moveq	#$13, d0
.zera:
	clr.l	(a1)+
	dbf	d0, .zera
	clr.w	(CuW_Total).l
	clr.w	(CuW_N).l
	lea	(CuW_P).l, a1
	lea	(Current_Party_Slots).w, a0
	moveq	#4, d7
.pessoa:
	moveq	#0, d0
	move.b	(a0)+, d0
	bmi.s	.fim
	move.b	d0, CuP_Id(a1)
	move.b	#1, CuP_Vale(a1)
	cmpi.b	#CharID_Demi, d0
	beq.s	.andr
	cmpi.b	#CharID_Wren, d0
	bne.s	.gente
.andr:
	move.b	#2, CuP_Vale(a1)
.gente:
	lsl.w	#7, d0
	lea	(Character_Stats).w, a2
	adda.w	d0, a2
	move.l	a2, CuP_Ficha(a1)
	bsr.w	PlusC_CuLe
	addq.w	#1, (CuW_N).l
	lea	$10(a1), a1
	dbf	d7, .pessoa
.fim:
	lea	(CuW_Est).l, a1
	lea	Cu_Itens(pc), a0
	moveq	#6, d7
.est:
	moveq	#0, d0
	move.b	(a0)+, d0
	jsr	(It_Total).l
	move.b	d1, (a1)+
	clr.b	CuW_Uso-CuW_Est-1(a1)
	dbf	d7, .est
	rts
PlusC_CuLe:				; a1 = ficha de trabalho, a2 = ficha do jogo
	move.w	curr_hp(a2), CuP_HP(a1)
	move.w	max_hp(a2), CuP_Max(a1)
	move.w	curr_tp(a2), CuP_TP(a1)
	move.b	status(a2), CuP_Status(a1)
	rts

; repete: escolhe a próxima técnica e usa
PlusC_CuPlano:
	tst.b	(CuW_Modo).l
	bne.w	PlusC_CuPlanoIt
	moveq	#40, d7			; nunca mais que isso
.laco:
	bsr.w	PlusC_CuEstado
	bne.s	.usou
	bsr.w	PlusC_CuEscolhe
	beq.s	.fim
	bsr.w	PlusC_CuUsa
.usou:
	dbf	d7, .laco
.fim:
	rts

; quem pode usar a técnica d0 (custo d1): vivo, sem paralisia, com TP; o de mais TP -> a2 = ficha de trabalho, Z = 1 se ninguém
PlusC_CuQuem:
	movem.l	d2-d4/a0-a1/a3, -(sp)
	suba.l	a2, a2
	moveq	#0, d3
	lea	(CuW_P).l, a1
	move.w	(CuW_N).l, d2
	bra.s	.conta
.pessoa:
	move.b	CuP_Status(a1), d4
	andi.b	#StatusParalyzed_Mask|StatusDead_Mask, d4
	bne.s	.prox
	cmp.w	CuP_TP(a1), d1
	bhi.s	.prox
	movea.l	CuP_Ficha(a1), a0
	lea	techs(a0), a3
	moveq	#$F, d4
.tec:
	cmp.b	(a3)+, d0
	dbeq	d4, .tec
	bne.s	.prox
	cmp.w	CuP_TP(a1), d3
	bcc.s	.prox
	move.w	CuP_TP(a1), d3
	movea.l	a1, a2
.prox:
	lea	$10(a1), a1
.conta:
	dbf	d2, .pessoa
	tst.w	d3
	movem.l	(sp)+, d2-d4/a0-a1/a3
	rts

; paralisia, morte e veneno, nesta ordem. Z = 0 se usou alguma técnica
PlusC_CuEstado:
	lea	.tab(pc), a3
.tipo:
	move.b	(a3)+, d3		; bit do estado
	bmi.w	.nada
	lea	(CuW_P).l, a1
	move.w	(CuW_N).l, d2
	bra.s	.conta
.pessoa:
	cmpi.b	#1, CuP_Vale(a1)
	bne.s	.prox
	btst	d3, CuP_Status(a1)
	bne.s	.achou
.prox:
	lea	$10(a1), a1
.conta:
	dbf	d2, .pessoa
.fimtipo:
	addq.l	#4, a3
	bra.s	.tipo
.achou:
	moveq	#0, d0
	moveq	#0, d1
	move.b	(a3), d0
	move.b	1(a3), d1
	bsr.w	PlusC_CuQuem
	bne.s	.usa
	move.b	2(a3), d0		; segunda técnica (Regen no lugar de Rever)
	beq.s	.fimtipo
	move.b	3(a3), d1
	bsr.w	PlusC_CuQuem
	beq.s	.fimtipo
.usa:					; a2 = quem usa, a1 = alvo, d0 = técnica, d1 = custo
	bsr.w	PlusC_CuPaga
	tst.b	(CuW_Real).l
	bne.s	.real
	cmpi.b	#TechID_Rever, d0
	bcs.s	.sostatus
	clr.b	CuP_Status(a1)
	move.w	CuP_Max(a1), d2
	cmpi.b	#TechID_Regen, d0
	beq.s	.cheio
	lsr.w	#2, d2
.cheio:
	move.w	d2, CuP_HP(a1)
	bra.s	.feito
.sostatus:
	bclr	d3, CuP_Status(a1)
	bra.s	.feito
.real:
	bsr.w	PlusC_CuAplica
.feito:
	moveq	#1, d0
	rts
.nada:
	moveq	#0, d0
	rts
.tab:
	dc.b	StatusParalyzed, TechID_Rimpa, 5, 0, 0
	dc.b	StatusDead, TechID_Rever, 12, TechID_Regen, 36
	dc.b	StatusPoisoned, TechID_Anti, 2, 0, 0
	dc.b	$FF
	even

; a2 = quem usa, d1 = custo: tira o TP (na ficha do jogo só quando vale)
PlusC_CuPaga:
	sub.w	d1, CuP_TP(a2)
	add.w	d1, CuP_Gasto(a2)
	add.w	d1, (CuW_Total).l
	tst.b	(CuW_Real).l
	beq.s	.fim
	movem.l	d0/a0, -(sp)
	move.w	d1, d0
	movea.l	CuP_Ficha(a2), a0
	jsr	(Plus_TiraTPCampo).l
	move.w	curr_tp(a0), CuP_TP(a2)
	movem.l	(sp)+, d0/a0
.fim:
	rts

; valendo: efeito da técnica d0 usada por a2 em a1, com a conta e o sorteio do jogo, como em loc_60B32
PlusC_CuAplica:
	movem.l	d0-d7/a0-a3, -(sp)
	move.w	d0, d6
	movea.l	CuP_Ficha(a2), a0
	moveq	#0, d1
	jsr	(GetItemTechSkillEffect).l	; d0 = HP, d1 = estados que ficam
	movem.l	(sp), d2-d7/a0		; só para não depender do que a rotina deixou
	movem.l	$20(sp), a0-a3
PlusC_CuAplicaPoe:
	movea.l	CuP_Ficha(a1), a0
	cmpi.w	#1, d0
	bne.s	.soma
	move.w	max_hp(a0), d0
	lsr.w	#2, d0
.soma:
	add.w	curr_hp(a0), d0
	cmp.w	max_hp(a0), d0
	bcs.s	.poe
	move.w	max_hp(a0), d0
.poe:
	move.w	d0, curr_hp(a0)
	and.b	d1, status(a0)
	movea.l	a0, a2
	bsr.w	PlusC_CuLe
	movem.l	(sp)+, d0-d7/a0-a3
	rts

; monta as listas de curas possíveis agora
; ---------------------------------------------------------------- com itens
; Um item por vez, ate ninguem precisar ou acabarem: estado primeiro, depois o menor mate que cobre o que falta (ou o maior que houver).
PlusC_CuPlanoIt:
	moveq	#99, d7
.laco:
	bsr.s	PlusC_CuItPasso
	dbeq	d7, .laco
	rts
; Z = 0 se usou um item
PlusC_CuItPasso:
	lea	(CuW_P).l, a1
	lea	(CuW_Est).l, a3
	move.w	(CuW_N).l, d6
	bra.w	.conta
.pessoa:
	cmpi.b	#2, CuP_Vale(a1)
	beq.s	.andr
	moveq	#4, d2
	btst	#StatusParalyzed, CuP_Status(a1)
	bne.s	.tenta
.semp:
	btst	#StatusDead, CuP_Status(a1)
	beq.s	.vivo
	moveq	#5, d2
	tst.b	(a3,d2.w)
	bne.w	PlusC_CuItUsa
	bra.s	.prox
.vivo:
	moveq	#3, d2
	btst	#StatusPoisoned, CuP_Status(a1)
	beq.s	.hp
	tst.b	(a3,d2.w)
	bne.w	PlusC_CuItUsa
.hp:
	bsr.w	PlusC_CuFaltaHP
	beq.s	.prox
	moveq	#-1, d3			; o maior que houver
	moveq	#0, d2
.mate:
	tst.b	(a3,d2.w)
	beq.s	.pmate
	move.w	d2, d3
	move.w	d2, d0
	add.w	d0, d0
	move.w	Cu_ItVal(pc,d0.w), d0
	cmp.w	d1, d0
	bcc.s	.achou
.pmate:
	addq.w	#1, d2
	cmpi.w	#3, d2
	bcs.s	.mate
.achou:
	move.w	d3, d2
	bpl.w	PlusC_CuItUsa
	bra.s	.prox
.tenta:
	tst.b	(a3,d2.w)
	bne.w	PlusC_CuItUsa
	bra.s	.semp
.andr:
	btst	#StatusDead, CuP_Status(a1)
	bne.s	.prox
	move.w	CuP_Max(a1), d1
	move.w	d1, d0
	sub.w	CuP_HP(a1), d1
	lsr.w	#4, d0
	cmp.w	d0, d1
	bls.s	.prox
	moveq	#6, d2
	tst.b	(a3,d2.w)
	bne.s	PlusC_CuItUsa
.prox:
	lea	$10(a1), a1
.conta:
	dbf	d6, .pessoa
	moveq	#0, d0
	rts
Cu_Itens:	dc.b	ItemID_Monomate, ItemID_Dimate, ItemID_Trimate, ItemID_Antidote, ItemID_CureParal, ItemID_MoonDew, ItemID_RepairKit
	even
Cu_ItVal:	dc.w	48, 96, 320		; valor medio de cada mate: "mental" + forca (InventoryData), como em CalcHealingValue
; d2 = qual item (Cu_Itens), a1 = alvo, a3 = CuW_Est
PlusC_CuItUsa:
	subq.b	#1, (a3,d2.w)
	addq.b	#1, CuW_Uso-CuW_Est(a3,d2.w)
	addq.w	#1, (CuW_Total).l
	tst.b	(CuW_Real).l
	bne.s	.real
	cmpi.w	#3, d2
	bcc.s	.estado
	move.w	d2, d0
	add.w	d0, d0
	move.w	Cu_ItVal(pc,d0.w), d0
	add.w	CuP_HP(a1), d0
	cmp.w	CuP_Max(a1), d0
	bls.s	.poe
.cheio:
	move.w	CuP_Max(a1), d0
.poe:
	move.w	d0, CuP_HP(a1)
	bra.s	.feito
.estado:
	cmpi.w	#6, d2
	beq.s	.cheio
	cmpi.w	#5, d2
	beq.s	.revive
	cmpi.w	#3, d2
	bne.s	.paral
	bclr	#StatusPoisoned, CuP_Status(a1)
	bra.s	.feito
.paral:
	bclr	#StatusParalyzed, CuP_Status(a1)
	bra.s	.feito
.revive:
	clr.b	CuP_Status(a1)
	move.w	CuP_Max(a1), d0
	lsr.w	#2, d0
	bra.s	.poe
.real:
	moveq	#0, d0
	move.b	Cu_Itens(pc,d2.w), d0
	bsr.s	PlusC_CuTira
	bsr.s	PlusC_CuAplicaIt
.feito:
	moveq	#1, d0
	rts
; tira uma unidade do item d0 da mochila (a casa some e as pilhas se acertam)
PlusC_CuTira:
	movem.l	d1/a0, -(sp)
	jsr	(It_Acerta).l
	lea	(Inventory).w, a0
	moveq	#39, d1
.p:
	cmp.b	(a0)+, d0
	dbeq	d1, .p
	bne.s	.f
	clr.b	-(a0)
	jsr	(It_Acerta).l
.f:
	movem.l	(sp)+, d1/a0
	rts
; valendo: efeito do item d0 em a1, com a conta e o sorteio do jogo
PlusC_CuAplicaIt:
	movem.l	d0-d7/a0-a3, -(sp)
	moveq	#2, d1
	movea.l	CuP_Ficha(a1), a0
	jsr	(Tp_Item).l		; v0.14: com a opcao ligada, o item devolve TP
	jsr	(GetItemTechSkillEffect).l
	movem.l	$20(sp), a0-a3
	bra.w	PlusC_CuAplicaPoe

; os itens que a conta usa: nome e quantos, em duas colunas, das linhas 15 a 18
PlusC_CuDesIt:
	lea	(CuW_Uso).l, a2
	lea	(CpT_Cu_I0).l, a3
	moveq	#0, d6			; quantos ja desenhou
	moveq	#6, d7
.item:
	moveq	#0, d3
	move.b	(a2)+, d3
	beq.s	.prox
	move.w	d6, d1
	lsr.w	#1, d1
	addi.w	#15, d1
	moveq	#2, d0
	btst	#0, d6
	beq.s	.col
	moveq	#21, d0
.col:
	movea.l	a3, a0
	move.w	#OpcA_Normal, d2
	jsr	(Opc_TextoPar).l
	addi.w	#15, d0
	move.w	#OpcA_Escolhido, d2
	jsr	(Opc_Numero).l
	addq.w	#1, d6
.prox:
	lea	12(a3), a3
	dbf	d7, .item
	rts

PlusC_CuListas:
	lea	(CuW_Uma).l, a0
	lea	(CuW_Todos).l, a4
	lea	(CuW_P).l, a2
	move.w	(CuW_N).l, d2
	bra.w	.conta
.pessoa:
	move.b	CuP_Status(a2), d4
	andi.b	#StatusParalyzed_Mask|StatusDead_Mask, d4
	bne.s	.prox
	movea.l	CuP_Ficha(a2), a1
	lea	techs(a1), a3
	moveq	#$F, d3
.tec:
	moveq	#0, d0
	move.b	(a3)+, d0
	cmpi.b	#TechID_Res, d0
	bcs.s	.proxtec
	cmpi.b	#TechID_Nasar, d0
	bhi.s	.proxtec
	move.w	d0, d1
	subq.w	#1, d1
	lsl.w	#3, d1
	lea	(TechniqueData).l, a5
	adda.w	d1, a5
	moveq	#0, d1
	move.b	1(a5), d1		; custo
	cmp.w	CuP_TP(a2), d1
	bhi.s	.proxtec
	divu.w	#3, d1
	moveq	#0, d5
	move.b	mental_mod(a1), d5	; valor médio: mental/2 + mental*64/128 + força
	andi.w	#$FE, d5
	moveq	#0, d4
	move.b	3(a5), d4
	add.w	d4, d5
	cmpi.b	#TechID_Sar, d0
	bcc.s	.grupo
	move.b	d1, (a0)+
	move.b	d0, (a0)+
	move.w	a2, (a0)+
	move.w	d5, (a0)+
	bra.s	.proxtec
.grupo:
	move.b	d1, (a4)+
	move.b	d0, (a4)+
	move.w	a2, (a4)+
	move.w	d5, (a4)+
.proxtec:
	dbf	d3, .tec
.prox:
	lea	$10(a2), a2
.conta:
	dbf	d2, .pessoa
	clr.w	(a0)
	clr.w	(a4)
	lea	(VDP_Data_Port).l, a5
	rts

; a0 = lista, a1 = valores, a3 = escolhas: o máximo de cura com n unidades, n = 0 a Cu_Unid
PlusC_CuTabela:
	clr.w	(a1)
	clr.w	(a3)
	moveq	#1, d1
.unid:
	move.w	d1, d2
	add.w	d2, d2
	move.w	-2(a1,d2.w), d3		; pelo menos o mesmo que n-1
	moveq	#0, d4
	movea.l	a0, a4
.cura:
	moveq	#0, d5
	move.b	(a4), d5
	beq.s	.poe
	cmp.w	d1, d5
	bhi.s	.prox
	add.w	d5, d5
	neg.w	d5
	add.w	d2, d5
	move.w	(a1,d5.w), d5
	add.w	4(a4), d5
	cmp.w	d5, d3
	bcc.s	.prox
	move.w	d5, d3
	move.w	a4, d4
.prox:
	addq.l	#6, a4
	bra.s	.cura
.poe:
	move.w	d3, (a1,d2.w)
	move.w	d4, (a3,d2.w)
	addq.w	#1, d1
	cmpi.w	#Cu_Unid, d1
	bls.s	.unid
	rts

; d1 = HP a curar -> d2 = unidades (999 se não dá); a0 = CuW_F
PlusC_CuUnidades:
	moveq	#0, d2
	tst.w	d1
	ble.s	.fim
	move.l	a0, -(sp)
.laco:
	cmp.w	(a0)+, d1
	bls.s	.achou
	addq.w	#1, d2
	cmpi.w	#Cu_Unid, d2
	bls.s	.laco
	move.w	#999, d2
.achou:
	movea.l	(sp)+, a0
.fim:
	rts

; próxima técnica de cura de HP -> a4 = cura, a1 = alvo (0 = todos), Z = 1 se não há o que fazer
PlusC_CuEscolhe:
	movem.l	d1-d7/a0/a2-a3, -(sp)
	bsr.w	PlusC_CuListas
	lea	(CuW_Uma).l, a0
	lea	(CuW_F).l, a1
	lea	(CuW_FE).l, a3
	bsr.w	PlusC_CuTabela
	lea	(CuW_Todos).l, a0
	lea	(CuW_G).l, a1
	lea	(CuW_GE).l, a3
	bsr.w	PlusC_CuTabela
; k unidades em curas do grupo mais o que faltar a cada um: o menor total
	move.w	#999, d6		; melhor total
	moveq	#0, d7			; seu k
	moveq	#0, d3
.k:
	move.w	d3, d4			; total deste k
	lea	(CuW_P).l, a1
	moveq	#4, d5
.pessoa:
	bsr.w	PlusC_CuFaltaHP
	beq.s	.prox
	move.w	d3, d0
	add.w	d0, d0
	lea	(CuW_G).l, a2
	sub.w	(a2,d0.w), d1
	lea	(CuW_F).l, a0
	bsr.w	PlusC_CuUnidades
	add.w	d2, d4
.prox:
	lea	$10(a1), a1
	dbf	d5, .pessoa
	cmp.w	d6, d4
	bcc.s	.proxk
	move.w	d4, d6
	move.w	d3, d7
.proxk:
	addq.w	#4, d3
	cmpi.w	#Cu_Unid, d3
	bls.s	.k
	tst.w	d6
	beq.w	.nada
	cmpi.w	#999, d6
	bcc.s	.falta
	tst.w	d7
	beq.s	.uma
	add.w	d7, d7
	lea	(CuW_GE).l, a0
	movea.w	(a0,d7.w), a4
	adda.l	#$FFFF0000, a4	; Chunk_Table não cabe em endereço curto
	suba.l	a1, a1
	bra.s	.tem
.uma:					; o primeiro que precisa, com a cura que a tabela escolheu
	lea	(CuW_P).l, a1
.procura:
	bsr.w	PlusC_CuFaltaHP
	bne.s	.este
	lea	$10(a1), a1
	bra.s	.procura
.este:
	lea	(CuW_F).l, a0
	bsr.w	PlusC_CuUnidades
	add.w	d2, d2
	lea	(CuW_FE).l, a0
	movea.w	(a0,d2.w), a4
	adda.l	#$FFFF0000, a4	; Chunk_Table não cabe em endereço curto
	bra.s	.tem
; não dá para curar todos: a cura mais forte em quem mais precisa
.falta:
	suba.l	a2, a2
	moveq	#0, d3
	lea	(CuW_P).l, a1
	moveq	#4, d5
.pior:
	bsr.w	PlusC_CuFaltaHP
	cmp.w	d1, d3
	bcc.s	.proxpior
	move.w	d1, d3
	movea.l	a1, a2
.proxpior:
	lea	$10(a1), a1
	dbf	d5, .pior
	move.l	a2, d0
	beq.s	.nada
	movea.l	a2, a1
	lea	(CuW_Uma).l, a0
	bsr.s	.maior
	bne.s	.tem
	suba.l	a1, a1
	lea	(CuW_Todos).l, a0
	bsr.s	.maior
	bne.s	.tem
.nada:
	moveq	#0, d0
	bra.s	.fim
.tem:
	moveq	#1, d0
.fim:
	movem.l	(sp)+, d1-d7/a0/a2-a3
	rts
.maior:					; a0 = lista -> a4 = a de maior valor, Z = 1 se vazia
	suba.l	a4, a4
	moveq	#0, d2
.maiorl:
	tst.b	(a0)
	beq.s	.maiorf
	cmp.w	4(a0), d2
	bcc.s	.maiorp
	move.w	4(a0), d2
	movea.l	a0, a4
.maiorp:
	addq.l	#6, a0
	bra.s	.maiorl
.maiorf:
	tst.w	d2
	rts

; usa a cura a4 em a1 (0 = todos)
PlusC_CuUsa:
	movea.w	2(a4), a2
	adda.l	#$FFFF0000, a2	; Chunk_Table não cabe em endereço curto
	moveq	#0, d1
	move.b	(a4), d1
	mulu.w	#3, d1
	bsr.w	PlusC_CuPaga
	moveq	#0, d0
	move.b	1(a4), d0
	move.l	a1, d2
	bne.s	.um
	lea	(CuW_P).l, a1
	moveq	#4, d5
.cada:
	cmpi.b	#1, CuP_Vale(a1)
	bne.s	.prox
	btst	#StatusDead, CuP_Status(a1)
	bne.s	.prox
	bsr.s	.um
.prox:
	lea	$10(a1), a1
	dbf	d5, .cada
	rts
.um:
	tst.b	(CuW_Real).l
	bne.w	PlusC_CuAplica
	move.w	CuP_HP(a1), d2
	add.w	4(a4), d2
	cmp.w	CuP_Max(a1), d2
	bls.s	.poe
	move.w	CuP_Max(a1), d2
.poe:
	move.w	d2, CuP_HP(a1)
	rts

; uma linha por pessoa: nome, HP de antes > depois / máximo, TP que gasta
PlusC_CuDesenha:
	lea	(CuW_P).l, a1
	lea	(CuW_Antes).l, a2
	moveq	#5, d1
	move.w	(CuW_N).l, d7
	moveq	#0, d6
	bra.w	.conta
.pessoa:
	moveq	#0, d3
	move.b	CuP_Id(a1), d3
	add.w	d3, d3
	add.w	d3, d3
	lea	(OpcL_Nomes).l, a0
	movea.l	(a0,d3.w), a0
	moveq	#2, d0
	move.w	#OpcA_Titulo, d2
	jsr	(Opc_TextoPar).l
	move.w	#OpcA_Normal, d2
	moveq	#0, d3
	move.w	(a2), d3
	moveq	#13, d0
	jsr	(Opc_Numero).l
	move.w	CuP_HP(a1), d3
	cmp.w	(a2), d3
	beq.s	.max
	move.w	#OpcA_Escolhido, d2
	moveq	#19, d0
	jsr	(Opc_Numero).l
	moveq	#15, d0
	moveq	#1, d3
	addi.w	#OpcG_Dir, d2
	jsr	(Opc_Faixa).l
.max:
	move.w	#OpcA_Fraco, d2
	moveq	#0, d3
	move.w	CuP_Max(a1), d3
	moveq	#24, d0
	jsr	(Opc_Numero).l
	moveq	#21, d0
	moveq	#1, d3
	addi.w	#CpG_Barra, d2
	jsr	(Opc_Faixa).l
	tst.b	(CuW_Modo).l
	bne.s	.prox
	cmpi.b	#2, CuP_Vale(a1)
	bne.s	.tp
	moveq	#1, d6
	bra.s	.prox
.tp:
	moveq	#0, d3
	move.w	CuP_Gasto(a1), d3
	beq.s	.prox
	moveq	#36, d0
	move.w	#OpcA_Escolhido, d2
	jsr	(Opc_Numero).l
	moveq	#32, d0
	moveq	#1, d3
	move.w	#OpcA_Escolhido+CpG_Menos, d2
	jsr	(Opc_Faixa).l
.prox:
	lea	$10(a1), a1
	addq.l	#2, a2
	addq.w	#2, d1
.conta:
	dbf	d7, .pessoa
	tst.b	(CuW_Modo).l
	bne.w	PlusC_CuDesIt
	tst.w	d6
	beq.s	.fim
	lea	(CpT_Cu_Andr).l, a0
	moveq	#16, d1
	move.w	#OpcA_Fraco, d2
	jsr	(Opc_Centro).l
.fim:
	rts

	include	"plus/campo_mapa.asm"
	include	"plus/campo_textos.asm"
