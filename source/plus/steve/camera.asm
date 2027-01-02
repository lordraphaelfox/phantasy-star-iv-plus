; Câmera e luz da batalha. Só leem o estado do jogo.
;
; Quatro camadas, cada uma com escala e deslocamento: fundo (plano B), inimigos (plano A, tiles do $276 em diante), grupo (plano A, tiles
; antes do $276, linhas 120-191) e sprites (poses de ataque, golpes e efeitos). Quando alguém age, o grupo desliza até quem ataca ficar
; diante do alvo, e o que está atrás anda ao contrário, menos: a câmera dá a volta na cena. Tudo por molas, sem salto.

St_CAIXA	= $5E4		; primeiro tile das caixas de texto da batalha (dano, mensagens); os inimigos ficam antes
Cam_ATAQUE	= 102		; do aviso ao último golpe, um alvo só: 40%
Cam_TODOS	= 36		; em todos os inimigos, para caberem
Cam_AJUDA	= 48		; no próprio grupo
Cam_ACAO	= 12		; golpes de inimigos, ou câmera do golpe desligada
Cam_TRANCO	= 14		; empurrão de cada impacto, por cima
Cam_ABERTURA	= 150
Cam_LIMITE	= 68		; px que o grupo desliza no máximo

; a0 -> posição.l, velocidade.l; d0.l = alvo; d1 = k (4 = viva, 5 = suave, 6 = lenta, 2 = seca). Estraga d0, d2, d3
St_Mola:
	sub.l	(a0), d0
	move.l	4(a0), d2
	move.l	d0, d3
	addi.l	#40, d3
	cmpi.l	#80, d3
	bhi.s	.anda
	move.l	d2, d3
	addi.l	#40, d3
	cmpi.l	#80, d3
	bhi.s	.anda
	add.l	d0, (a0)			; chegou
	clr.l	4(a0)
	rts
.anda:
	asr.l	d1, d0
	cmpi.w	#2, d1
	bls.s	.seca
	cmpi.w	#4, d1
	bne.s	.lenta
	asr.l	#1, d2
	add.l	d2, d0
	bra.s	.seca
.lenta:
	move.l	d2, d3
	asr.l	#2, d3
	sub.l	d3, d2
	asr.l	#1, d3
	sub.l	d3, d2
	add.l	d2, d0
.seca:
	move.l	d0, 4(a0)
	add.l	d0, (a0)
	rts

; d0 = x, d1 = y, d2 = tipo da faísca que acabou de nascer. Preserva tudo.
St_LuzImpacto:
	move.l	d3, -(sp)
	move.w	d0, (St_ImpX).l
	move.w	d1, (St_ImpY).l
	cmpi.w	#3, d2
	seq	d3
	move.b	d3, (St_ImpCam).l
	move.w	#96, d3
	cmpi.w	#1, d2
	bne.s	.poe
	move.w	#160, d3
.poe:
	move.w	d3, (St_Impacto).l
	move.l	(sp)+, d3
	rts

; d0 = lutador 1-9 -> a0 = objeto dele
St_Lutador:
	subq.w	#1, d0
	lsl.w	#6, d0
	lea	(Obj_Fighters).l, a0
	adda.w	d0, a0
	rts

; Quem age e em quem. -> d6.l = quanto deslizar (1/256 px), d7.l = foco (1/256 px a partir do centro), St_Age
St_Acao:
	clr.b	(St_SegPar).l
	moveq	#0, d6
	moveq	#0, d7
	clr.b	(St_Age).l
	clr.w	(St_Atira).l			; e St_Todos
	tst.b	(PB_Modo).l
	bne.s	.comando			; 3 botões: menus da base, sem PB_Fase
	cmpi.b	#2, (PB_Fase).l
	bne.w	.nada
.comando:
	tst.w	(Battle_Routine).l
	bne.w	.nada
	tst.w	(Vehicle_Index).w		; veículo: acabada a luta (vitória, resultados, saída) a ordem velha continua na RAM e prendia o zoom; o texto
	beq.s	.luta				; da tela esquerda do painel saía da imagem (v0.16.2)
	tst.w	(Battle_Routine_2).l
	bne.w	.nada
.luta:
	move.w	(Current_Actor_Index).l, d4
	beq.w	.nada
	cmpi.w	#9, d4
	bhi.w	.nada
	move.w	(Current_Target_Index).l, d5
	move.w	(Current_Command).l, d0
	andi.w	#$F00, d0
	cmpi.w	#$500, d0			; defesa
	beq.w	.nada
	moveq	#3, d1
	cmpi.w	#6, d4
	bcc.s	.tipo
	moveq	#2, d1
	cmpi.w	#$100, d0
	bne.s	.tipo
	moveq	#1, d1
.tipo:
	move.b	d1, (St_Age).l
	cmpi.b	#3, d1
	beq.s	.semarma
	; acabou: o número do dano de algum inimigo já apareceu
	lea	(Obj_Fighters+5*$40).l, a0
	moveq	#3, d2
.dano:
	tst.w	(a0)
	beq.s	.outrodano
	cmpi.b	#$D, fighter_routine+1(a0)
	beq.w	.abriu
.outrodano:
	lea	$40(a0), a0
	dbf	d2, .dano
	cmpi.b	#1, d1
	bne.s	.magia
	tst.b	(Opc_Zoom).l
	beq.s	.semarma
	tst.b	(Opc_Efeitos).l
	beq.s	.semarma
	tst.w	(Vehicle_Index).w
	bne.s	.semarma
	tst.b	(Vv_Est).l			; com outra arma na outra mão ele vai até o inimigo
	beq.s	.arma
	cmpi.b	#3, (Vv_Est).l
	bne.s	.semarma
.arma:
	bsr.w	St_ArmaAtira
	sne	(St_Atira).l
	bra.s	.semarma
.magia:
	bsr.w	St_MagiaLonge
	sne	(St_Atira).l
.semarma:
	tst.w	d5
	sle	(St_Todos).l
	ble.w	.fim				; em todos: sem deslizar
	cmpi.w	#9, d5
	bhi.w	.fim
	move.w	d5, d0
	bsr.w	St_Lutador
	tst.w	(a0)
	ble.w	.fim
	move.b	fighter_routine+1(a0), d2
	cmpi.b	#$D, d2				; número do dano na tela
	beq.w	.abriu
	move.w	fighter_x_pos(a0), d7		; alvo
	subi.w	#$80+160, d7
	move.w	d7, (St_OmbAlvo).l
	move.w	d4, d0
	bsr.w	St_Lutador
	move.w	fighter_x_pos(a0), d6
	subi.w	#$80+160, d6			; ator
	tst.b	(St_HerMasc).l
	beq.w	.semcasa
	; alguém está na casa dele, e não onde o jogo o desenhou: a câmera anda a distância toda, grupo para um lado e inimigos para o outro
	move.w	d5, d0
	cmpi.w	#6, d4
	bcc.s	.quem
	cmpi.w	#6, d5
	bcs.w	.semcasa			; cura
	move.w	d4, d0
.quem:
	cmpi.w	#6, d0
	bcc.w	.semcasa
	move.w	d0, d2
	bsr.w	St_Afasta
	move.w	d0, d3
	move.w	d2, d0
	bsr.w	St_Lutador
	move.w	fighter_x_pos(a0), d2
	subi.w	#$80+160, d2
	add.w	d3, d2				; a casa do herói
	move.w	d6, d3				; o inimigo: quem age ou o alvo
	cmpi.w	#6, d4
	bcc.s	.par
	move.w	d7, d3
.par:
	st	(St_SegPar).l
	move.w	d3, d6
	sub.w	d2, d6
	ext.l	d6
	lsl.l	#8, d6
	ext.l	d2
	ext.l	d3
	lsl.l	#8, d2
	lsl.l	#8, d3
	lea	(St_MSegE).l, a0
	cmpi.l	#8*256, (St_MSeg).l
	bcc.s	.segue
	move.l	d3, (a0)+			; ainda não alinhou: vale direto
	clr.l	(a0)+
	move.l	d2, (a0)+
	clr.l	(a0)
	bra.s	.pronto
.segue:
	move.l	d2, -(sp)
	move.l	d3, d0
	moveq	#5, d1
	bsr.w	St_Mola
	move.l	(sp)+, d0
	addq.l	#8, a0
	bsr.w	St_Mola
.pronto:
	ext.l	d7
	lsl.l	#8, d7
	rts
.semcasa:
	cmpi.w	#6, d5
	bcs.s	.alvogrupo
	cmpi.w	#6, d4
	bcc.s	.reto				; inimigo em inimigo
	; grupo -> inimigo
	neg.w	d6
	add.w	d7, d6
	cmpi.b	#1, (St_Age).l
	bne.s	.medida
	asr.w	#1, d6				; no ataque quem bate já está ao lado do alvo
	bra.s	.medida
.alvogrupo:
	cmpi.w	#6, d4
	bcs.s	.cura
	sub.w	d7, d6				; inimigo -> grupo: o jogo já pôs quem apanha embaixo do golpe (St_Herois); aqui, o que faltar
	bra.s	.medida
.cura:
	move.w	d7, d6
	neg.w	d6
	asr.w	#2, d6
	bra.s	.medida
.reto:
	moveq	#0, d6
.medida:
	cmpi.w	#Cam_LIMITE, d6
	ble.s	.max
	move.w	#Cam_LIMITE, d6
.max:
	cmpi.w	#-Cam_LIMITE, d6
	bge.s	.min
	move.w	#-Cam_LIMITE, d6
.min:
	muls.w	#228, d6			; 8/9: os inimigos vêm 1/8 ao encontro
	ext.l	d7
	lsl.l	#8, d7
.fim:
	rts
.abriu:
	move.w	d4, (St_Abriu).l		; some o número e o inimigo ainda morre na vez do mesmo ator: sem isto a câmera chegava perto de novo (v0.17)
.nada:
	moveq	#0, d6
	moveq	#0, d7
	clr.b	(St_Age).l
	rts

; O golpe deste ator já mostrou o número: a câmera continua aberta até a vez passar. Só a câmera: St_Age segue valendo para luz e partículas.
; -> Z = 0 se aberta (aí d6 = d7 = 0)
St_JaAbriu:
	move.w	(St_Abriu).l, d0
	beq.s	.nao
	cmp.w	(Current_Actor_Index).l, d0
	bne.s	.solta
	tst.w	(Battle_Routine).l
	bne.s	.solta
	moveq	#0, d6
	moveq	#0, d7
	clr.b	(St_Atira).l
	clr.b	(St_SegPar).l
	moveq	#1, d0
	rts
.solta:
	clr.w	(St_Abriu).l
	moveq	#0, d0
.nao:
	rts

; Os sprites do quadro: quantos, centro e cor da paleta deles. -> St_LuzN, X, Y, Cor
St_MedeSprites:
	lea	(Sprite_Table_Buffer).w, a0
	moveq	#0, d0				; soma x
	moveq	#0, d1				; soma y
	moveq	#0, d2				; quantos
	moveq	#0, d6				; paleta
	moveq	#79, d7
.um:
	move.w	(a0), d3
	beq.s	.fimlista
	move.w	6(a0), d4
	beq.s	.pula
	subi.w	#$80, d3
	cmpi.w	#-32, d3
	ble.s	.pula
	cmpi.w	#192, d3
	bge.s	.pula
	subi.w	#$80, d4
	moveq	#3, d5
	and.b	2(a0), d5
	lsl.w	#2, d5
	addq.w	#4, d5
	add.w	d5, d3
	moveq	#$C, d5
	and.b	2(a0), d5
	addq.w	#4, d5
	add.w	d5, d4
	ext.l	d3
	ext.l	d4
	add.l	d3, d1
	add.l	d4, d0
	addq.w	#1, d2
	move.b	4(a0), d6
.pula:
	tst.b	3(a0)
	beq.s	.fimlista
	addq.l	#8, a0
	dbf	d7, .um
.fimlista:
	move.w	d2, (St_LuzN).l
	beq.w	.fim
	divs.w	d2, d0
	divs.w	d2, d1
	move.w	d0, (St_LuzX).l
	move.w	d1, (St_LuzY).l
	; cor: soma das claras da linha da paleta, puxada para o tom dominante
	andi.w	#$60, d6
	lea	(Palette_Table_Buffer+2).w, a0
	adda.w	d6, a0
	moveq	#0, d0
	moveq	#0, d1
	moveq	#0, d2
	moveq	#14, d7
.cor:
	move.w	(a0)+, d3
	move.w	d3, d4
	andi.w	#$888, d4
	beq.s	.escura
	moveq	#$E, d4
	and.w	d3, d4
	add.w	d4, d0				; R
	lsr.w	#4, d3
	moveq	#$E, d4
	and.w	d3, d4
	add.w	d4, d1				; G
	lsr.w	#4, d3
	moveq	#$E, d4
	and.w	d3, d4
	add.w	d4, d2				; B
.escura:
	dbf	d7, .cor
	move.w	d0, d3				; menor
	cmp.w	d1, d3
	bls.s	.m1
	move.w	d1, d3
.m1:
	cmp.w	d2, d3
	bls.s	.m2
	move.w	d2, d3
.m2:
	lsr.w	#1, d3
	sub.w	d3, d0
	sub.w	d3, d1
	sub.w	d3, d2
	move.w	d0, d3				; maior
	cmp.w	d1, d3
	bcc.s	.m3
	move.w	d1, d3
.m3:
	cmp.w	d2, d3
	bcc.s	.m4
	move.w	d2, d3
.m4:
	move.l	#$FFE0B0, d4
	tst.w	d3
	beq.s	.guarda
	moveq	#0, d4
	bsr.s	.parte
	move.w	d1, d0
	bsr.s	.parte
	move.w	d2, d0
	bsr.s	.parte
.guarda:
	move.l	d4, (St_LuzCor).l
.fim:
	rts
.parte:					; d4 = d4<<8 | d0 x 255 / d3
	mulu.w	#255, d0
	divu.w	d3, d0
	lsl.l	#8, d4
	move.b	d0, d4
	rts

; Herói que mudou de coluna: começa na antiga e anda até a nova.
St_Herois:
	move.l	a3, -(sp)
	clr.b	(St_HerAnda).l
	bsr.w	St_VeSegura
	lea	(Obj_Fighters).l, a1
	lea	(St_MHer).l, a0
	lea	(St_HerAnt).l, a2
	moveq	#4, d7
.um:
	moveq	#0, d4
	tst.w	(a1)
	ble.w	.guarda
	move.w	fighter_x_pos(a1), d4
	; parado, o x guardado é o das janelas dele, afastado do desenho; o desenho está na casa
	move.w	d7, d0
	add.w	d0, d0
	add.w	d0, d0
	lea	.casa(pc), a3
	adda.w	d0, a3
	cmp.w	(a3)+, d4
	bne.s	.exato
	move.w	(a3), d4
.exato:
	tst.b	(St_Segura).l
	beq.w	.livre
	cmpi.w	#6, (Current_Actor_Index).l	; ligado de novo em 28/12/2026 (v0.11.3): com o grupo deslizando ele ainda viu defeito na caixa
	bcs.s	.nacasa
	; golpe de inimigo: quem apanha aparece sozinho e já embaixo do inimigo, onde o jogo o pôs; os outros descem (St_SoQuem). Ninguém anda
	clr.l	(a0)
	clr.l	4(a0)
	move.w	(a3), d0
	sub.w	d4, d0
	addi.w	#11, d0
	cmpi.w	#22, d0
	bhi.s	.soele
	; o inimigo pode estar bem em cima da casa dele (o do meio de três, na do primeiro herói): aí o jogo não o tira do lugar. Vale o alvo
	moveq	#5, d0
	sub.w	d7, d0
	cmp.w	(Current_Target_Index).l, d0
	bne.w	.guarda
	move.w	(Current_Actor_Index).l, d0
	subq.w	#1, d0
	lsl.w	#6, d0
	move.l	a0, -(sp)
	lea	(Obj_Fighters).l, a0
	move.w	fighter_x_pos(a0,d0.w), d0
	movea.l	(sp)+, a0
	cmp.w	fighter_x_pos(a1), d0
	bne.w	.guarda
.soele:
	moveq	#4, d0
	sub.w	d7, d0
	bset	d0, (St_SoMasc).l
	bra.w	.guarda
.nacasa:
	; o jogo põe quem conjura na coluna do alvo e esconde os vizinhos: na tela ele fica na casa dele
	move.w	(a3), d0
	sub.w	d4, d0
	move.w	d0, d1
	addi.w	#11, d1
	cmpi.w	#22, d1
	bhi.s	.fora
	moveq	#0, d0
.fora:
	ext.l	d0
	asl.l	#8, d0
	move.l	d0, (a0)
	clr.l	4(a0)
	tst.l	d0
	beq.s	.guarda
	st	(St_HerAnda).l
	moveq	#4, d0
	sub.w	d7, d0
	bset	d0, (St_HerMasc).l
	bra.s	.guarda
.livre:
	move.w	(a2), d0
	beq.s	.guarda				; acabou de entrar
	sub.w	d4, d0
	move.w	d0, d1
	bpl.s	.pos
	neg.w	d1
.pos:
	cmpi.w	#12, d1
	bcs.s	.anda
	tst.b	(Opc_Efeitos).l
	beq.s	.anda
	tst.w	(Vehicle_Index).w
	bne.s	.anda
	ext.l	d0
	asl.l	#8, d0
	add.l	d0, (a0)
	clr.l	4(a0)
.anda:
	tst.l	(a0)
	beq.s	.guarda
	moveq	#0, d0
	moveq	#4, d1
	bsr.w	St_Mola
	st	(St_HerAnda).l
.guarda:
	move.w	d4, (a2)+
	addq.l	#8, a0
	lea	$40(a1), a1
	dbf	d7, .um
	movea.l	(sp)+, a3
	move.b	(St_SoMasc).l, d0
	beq.s	.sosai
	move.b	d0, (St_SoUlt).l
	cmpi.b	#So_T, (St_SoT).l
	bcc.s	.sofim
	addq.b	#1, (St_SoT).l
	rts
.sosai:
	tst.b	(St_SoT).l
	beq.s	.sofim
	subq.b	#1, (St_SoT).l
.sofim:
	rts
.casa:					; do quinto ao primeiro: x em repouso, x do desenho
	dc.w	400, 384, 176, 192, 344, 336, 232, 240, 288, 288

; Golpe de inimigo ou técnica, habilidade e item do grupo: St_Segura. No ataque com arma e na combinação, quem age vai mesmo até o inimigo
St_VeSegura:
	clr.w	(St_Segura).l			; e St_HerMasc
	clr.b	(St_SoMasc).l
	bsr.w	Mn_Ativo			; escolhendo o comando, o ator e o alvo sao os da rodada que passou (v0.11.5): sem eles
	beq.s	.semmenu
	clr.b	(St_SoT).l
	cmpi.b	#EST_DERROTA, (PB_Est).l
	beq.s	.mfim
	clr.w	(Current_Actor_Index).l	; como na primeira rodada: sem isso o comeco da rodada seguinte ainda ve o ator antigo
.mfim:
	rts
.semmenu:
	tst.b	(Opc_Efeitos).l
	beq.s	.fim
	tst.w	(Vehicle_Index).w
	bne.s	.fim
	tst.w	(St_OmbP).l
	bne.s	.fim
	move.w	(Current_Actor_Index).l, d0
	beq.s	.fim
	cmpi.w	#9, d0
	bhi.s	.fim
	cmpi.w	#6, d0
	bcc.s	.sim
	move.b	(Current_Command).l, d0
	cmpi.b	#1, d0
	beq.s	.fim
	cmpi.b	#8, d0
	beq.s	.fim
	bsr.w	St_MagiaLonge			; tecnica em inimigo: camera do ombro, como quem atira
	bne.s	.fim
.sim:
	st	(St_Segura).l
.fim:
	rts

; Z = 0: alguem do grupo conjura tecnica ou habilidade nos inimigos, um ou todos (v0.11.5: camera do ombro). Preserva tudo
St_MagiaLonge:
	movem.l	d0-d4/a0, -(sp)
	moveq	#0, d3
	move.w	(Current_Actor_Index).l, d0
	beq.s	.fim
	cmpi.w	#6, d0
	bcc.s	.fim
	move.b	(Current_Command).l, d0
	subq.b	#2, d0
	cmpi.b	#2, d0
	bcc.s	.fim
	tst.b	(Opc_Zoom).l
	beq.s	.fim
	tst.b	(Opc_Efeitos).l
	beq.s	.fim
	tst.w	(Vehicle_Index).w
	bne.s	.fim
	move.w	(Current_Target_Index).l, d0
	ble.s	.todos
	cmpi.w	#9, d0
	bhi.s	.todos
	cmpi.w	#6, d0
	bcs.s	.fim
	bra.s	.sim
.todos:
	bsr.w	Vv_QualElem_
	cmpi.b	#6, d4				; cura e apoio sao no proprio lado
	beq.s	.fim
	cmpi.b	#12, d4
	beq.s	.fim
.sim:
	moveq	#1, d3
.fim:
	tst.w	d3
	movem.l	(sp)+, d0-d4/a0
	rts

; -> d0.b = casas de quem apanha sozinho (um bit por casa), 0 = ninguém; Z de acordo. Vale também enquanto os outros sobem de volta
St_SoQuem:
	move.b	(St_SoMasc).l, d0
	bne.s	.fim
	tst.b	(St_SoT).l
	beq.s	.fim
	move.b	(St_SoUlt).l, d0
.fim:
	tst.b	d0
	rts
So_T	= 10
; -> d0 = quanto os outros desceram, 1/16 px
St_SoDesce:
	moveq	#0, d0
	move.b	(St_SoT).l, d0
	mulu.w	#Om_DESCE*16/So_T, d0
	rts
; d7 = casa, d1 = x (fighter_x_pos) -> Z se a arte dele está nessa coluna do plano A: as 6 células da linha 19 são dele, ou da caixa de dano
; por cima. Preserva o resto
St_SoTem:
	movem.l	d2-d3/a0-a1, -(sp)
	bsr.w	Vv_Celulas
	move.w	(a0), d2
	andi.w	#$7FF, d2
	bsr.s	.tem
	movem.l	(sp)+, d2-d3/a0-a1
	tst.w	d0
	rts
.tem:
	move.w	d1, d0
	subi.w	#152, d0
	bmi.s	.fora
	asr.w	#3, d0
	cmpi.w	#64-6, d0
	bhi.s	.fora
	add.w	d0, d0
	lea	($FFFF8980).l, a1
	adda.w	d0, a1
	moveq	#5, d3
.cel:
	move.w	(a1)+, d0
	andi.w	#$7FF, d0
	cmpi.w	#St_CAIXA, d0
	bcc.s	.dele
	sub.w	d2, d0
	cmpi.w	#36, d0
	bcc.s	.fora
.dele:
	dbf	d3, .cel
	moveq	#0, d0
	rts
.fora:
	moveq	#1, d0
	rts

; d0 = lutador 1-5 -> d0 = quanto a tela o afasta de onde o jogo o desenhou, px. Preserva o resto
St_Afasta:
	move.l	a0, -(sp)
	lsl.w	#3, d0
	lea	(St_MHer-8).l, a0
	move.l	(a0,d0.w), d0
	asr.l	#8, d0
	movea.l	(sp)+, a0
	rts

; Até onde dá para aproximar sem cortar a cabeça do inimigo: a primeira linha do plano A com arte dele (tile $276 em diante) -> St_ZMax. Preserva d0
St_MedeAltura:
	movem.l	d0-d2/a0, -(sp)
	lea	($FFFF8000).l, a0
	moveq	#0, d1
.linha:
	moveq	#39, d2
.cel:
	move.w	(a0)+, d0
	andi.w	#$7FF, d0
	cmpi.w	#$276, d0
	dbcc	d2, .cel
	bcc.s	.achou
	lea	$30(a0), a0
	addq.w	#2, d1
	cmpi.w	#8, d1
	bne.s	.linha
.achou:
	move.w	.max(pc,d1.w), (St_ZMax).l
	movem.l	(sp)+, d0-d2/a0
	rts
.max:	dc.w	28, 28, 40, 64, 256

; O fundo termina 40 px além da tela de 320: ampliado, só pode andar o que sobrou (e uma folga pequena, que a borda repetida disfarça)
St_PrendeFundo:
	lea	(St_CamB).l, a1
	move.w	4(a1), d1
	subi.w	#256, d1
	bpl.s	.p
	moveq	#0, d1
.p:
	mulu.w	#200, d1
	lsr.l	#4, d1				; 1/16 px
	addi.w	#10*16, d1
	move.w	(a1), d0
	cmp.w	d1, d0
	ble.s	.dir
	move.w	d1, d0
.dir:
	neg.w	d1
	cmp.w	d1, d0
	bge.s	.esq
	move.w	d1, d0
.esq:
	move.w	d0, (a1)
	rts

; Leva o grupo inteiro até a casa do herói ficar na coluna do inimigo, com o zoom que houver
St_Alinha:
	move.l	(St_MSeg).l, d2
	asr.l	#8, d2
	ble.s	.fim
	lea	(St_CamE).l, a0
	move.l	(St_MSegE).l, d0
	asr.l	#8, d0
	muls.w	4(a0), d0
	asr.l	#4, d0				; 1/16 px
	add.w	(a0), d0
	move.l	(St_MSegH).l, d1
	asr.l	#8, d1
	muls.w	(St_CamP+4).l, d1
	asr.l	#4, d1
	sub.w	d1, d0
	sub.w	(St_CamP).l, d0
	muls.w	d2, d0
	asr.l	#8, d0
	add.w	d0, (St_CamP).l
.fim:
	rts

; Molas e as quatro câmeras.
St_Camera:
	bsr.w	St_MedeSprites
	bsr.w	St_Herois
	bsr.w	St_Acao
	bsr.w	St_JaAbriu
	tst.w	(Vehicle_Index).w
	bne.s	.semdesl			; no veículo o jogo já centraliza o alvo
	tst.b	(Opc_Efeitos).l
	bne.s	.molas
	moveq	#0, d6				; sem efeitos: só aproxima
	bra.s	.molas
.semdesl:
	moveq	#0, d6
	moveq	#0, d7
.molas:
	lea	(St_MSeg).l, a0
	moveq	#0, d0
	tst.b	(St_SegPar).l
	beq.s	.sempar
	move.l	#256*256, d0
.sempar:
	moveq	#5, d1
	bsr.w	St_Mola
	lea	(St_MPan).l, a0
	moveq	#0, d0
	tst.b	(St_SegPar).l			; alinhado por St_Alinha
	bne.s	.pan
	move.l	d6, d0
.pan:
	moveq	#5, d1
	bsr.w	St_Mola
	lea	(St_MFoco).l, a0
	move.l	d7, d0
	moveq	#5, d1
	bsr.w	St_Mola
	move.l	d6, d0				; os inimigos: 1/8 ao contrário; com o grupo no lugar, 1/4
	asr.l	#8, d0
	tst.b	(St_SegPar).l
	beq.s	.oitavo
	muls.w	#-64, d0
	bra.s	.panE
.oitavo:
	muls.w	#-32, d0
.panE:
	lea	(St_MPanE).l, a0
	moveq	#5, d1
	bsr.w	St_Mola
	; zoom: um só, do aviso ao último golpe
	moveq	#0, d0
	tst.w	(St_Abriu).l
	bne.s	.alvozoom
	move.b	(St_Age).l, d1
	beq.s	.alvozoom
	moveq	#Cam_ACAO, d0
	cmpi.b	#3, d1
	beq.s	.acao
	tst.b	(Opc_Zoom).l
	beq.s	.acao
	moveq	#Cam_TODOS, d0
	tst.b	(St_Todos).l
	bne.s	.alvozoom
	tst.w	(Vehicle_Index).w
	bne.s	.alvozoom
	moveq	#Cam_AJUDA, d0
	cmpi.w	#6, (Current_Target_Index).l
	bcs.s	.alvozoom
	moveq	#Cam_ATAQUE, d0
	bra.s	.alvozoom
.acao:
	tst.b	(Opc_Efeitos).l
	bne.s	.alvozoom
	moveq	#0, d0
.alvozoom:
	tst.b	(Opc_Efeitos).l
	bne.s	.temage
	clr.b	(St_Age).l
	clr.b	(St_Atira).l
.temage:
	tst.b	(St_Age).l
	bne.s	.agindo
	clr.w	(St_ZMax).l
	bra.s	.cabe
.agindo:
	tst.w	(St_ZMax).l
	bne.s	.limita
	bsr.w	St_MedeAltura			; uma vez por ação
.limita:
	cmp.w	(St_ZMax).l, d0
	ble.s	.cabe
	move.w	(St_ZMax).l, d0
.cabe:
	lsl.l	#8, d0
	moveq	#5, d1				; chega mais depressa do que sai
	cmp.l	(St_MZoom).l, d0
	bge.s	.chega
	moveq	#6, d1
.chega:
	lea	(St_MZoom).l, a0
	bsr.w	St_Mola
	; o tranco do impacto
	lea	(St_MTranco).l, a0
	moveq	#0, d0
	moveq	#5, d1
	tst.w	(St_ZAlvo).l
	beq.s	.solta
	move.l	#Cam_TRANCO*256, d0
	moveq	#2, d1
.solta:
	bsr.w	St_Mola
	; abertura: o close espera a transição sair da frente
	lea	(St_MAb).l, a0
	move.w	(St_Ab).l, d0
	beq.s	.abrindo
	clr.l	4(a0)
	move.l	#Cam_ABERTURA*256, (a0)
	tst.b	(St_Tr).l
	bne.s	.semabrir
	clr.w	(St_Ab).l
	bra.s	.semabrir
.abrindo:
	moveq	#0, d0
	moveq	#5, d1
	bsr.w	St_Mola
.semabrir:
	; tremor
	moveq	#0, d6
	moveq	#0, d7
	move.w	(St_Treme).l, d0
	beq.s	.semtremor
	tst.b	(Opc_Efeitos).l
	beq.s	.parado
	move.w	d0, d6
	move.w	(St_Tempo+2).l, d2
	btst	#1, d2
	beq.s	.direita
	neg.w	d6
.direita:
	move.w	d6, d7
	asr.w	#1, d7
	btst	#2, d2
	beq.s	.parado
	neg.w	d7
.parado:
	move.w	d0, d1
	lsr.w	#3, d1
	addq.w	#1, d1
	sub.w	d1, d0
	bcc.s	.sobra
	moveq	#0, d0
.sobra:
	move.w	d0, (St_Treme).l
.semtremor:
	; aproximação total, 8.8
	move.l	(St_MZoom).l, d5
	add.l	(St_MAb).l, d5
	add.l	(St_MTranco).l, d5
	asr.l	#8, d5
	bpl.s	.positivo
	moveq	#0, d5
.positivo:
	move.w	d5, (St_ZoomT).l
	move.l	(St_MPan).l, d4
	asr.l	#4, d4				; 1/16 px
	; inimigos: anda 1/8 ao contrário
	lea	(St_CamE).l, a1
	move.l	(St_MPanE).l, d0
	asr.l	#4, d0
	move.w	d5, d1
	bsr.w	.poe
	; fundo: 3/16, e amplia menos. Chefe com parte do corpo no plano B: igual aos inimigos
	lea	(St_CamB).l, a1
	move.l	(St_MPanE).l, d0
	asr.l	#4, d0
	move.w	d5, d1
	tst.b	(PlusW_Fundo).l
	bmi.s	.junto
	tst.w	(Vehicle_Index).w
	bne.s	.junto
	move.w	d0, d2
	asr.w	#1, d2
	add.w	d2, d0
	mulu.w	#160, d1
	lsr.w	#8, d1
.junto:
	bsr.s	.poe
	; grupo: mais perto, amplia mais; na abertura sobe de baixo
	lea	(St_CamP).l, a1
	move.w	d4, d0
	move.w	d5, d1
	mulu.w	#300, d1
	lsr.l	#8, d1
	bsr.s	.poe
	move.l	(St_MAb).l, d0
	asr.l	#5, d0				; 150 -> 75 px
	add.w	d0, 2(a1)
	bsr.w	St_Alinha
	bsr.w	St_Ombro
	tst.b	(PlusW_Fundo).l
	bmi.s	.corpo				; chefe com parte do corpo no fundo: os dois planos juntos
	bsr.w	St_PrendeFundo
.corpo:
	bsr.w	Mn_Heroi
	bra.s	.sprites
.poe:	; d0 = desliza, d1 = aproximação da camada -> câmera em a1
	move.l	(St_MFoco).l, d2
	asr.l	#8, d2
	neg.w	d2
	muls.w	d1, d2				; px x escala 8.8 -> 1/256 px; o alvo vem ao centro
	asr.l	#4, d2
	move.w	d2, d3				; a 40%, o alvo fica à metade da distância do centro
	add.w	d2, d2
	asr.w	#2, d3
	add.w	d3, d2
	add.w	d2, d0
	add.w	d6, d0
	move.w	d0, (a1)
	move.w	d7, 2(a1)
	addi.w	#256, d1
	move.w	d1, 4(a1)
	rts
.sprites:
	; golpe no inimigo anda com ele, efeito no grupo anda com o grupo; no meio do caminho, no meio
	moveq	#0, d0				; 0 = inimigos, 16 = grupo
	tst.w	(St_LuzN).l
	beq.w	.mistura
	move.b	(St_Age).l, d1
	beq.w	.mistura
	cmpi.b	#1, d1
	beq.w	.mistura
	cmpi.b	#2, d1
	beq.s	.poraltura
	tst.b	(St_HerMasc).l			; ator e alvo na mesma coluna: a altura decide
	bne.s	.poraltura
	tst.b	(St_SoMasc).l
	bne.s	.poraltura
	; golpe de inimigo: vale quem está mais perto na horizontal, ator ou alvo
	move.w	(Current_Target_Index).l, d0
	ble.s	.poraltura
	cmpi.w	#6, d0
	bcc.s	.inimigo
	bsr.w	St_Lutador
	move.w	fighter_x_pos(a0), d1
	subi.w	#$80, d1
	sub.w	(St_LuzX).l, d1
	bpl.s	.a1
	neg.w	d1
.a1:
	move.w	(Current_Actor_Index).l, d0
	bsr.w	St_Lutador
	move.w	fighter_x_pos(a0), d2
	subi.w	#$80, d2
	sub.w	(St_LuzX).l, d2
	bpl.s	.a2
	neg.w	d2
.a2:
	moveq	#16, d0
	cmp.w	d2, d1
	bcs.s	.mistura
.inimigo:
	moveq	#0, d0
	bra.s	.mistura
.poraltura:
	move.w	(St_LuzY).l, d0
	subi.w	#104, d0
	bpl.s	.p1
	moveq	#0, d0
.p1:
	cmpi.w	#16, d0
	bls.s	.mistura
	moveq	#16, d0
.mistura:
	lea	(St_CamE).l, a0
	lea	(St_CamP).l, a1
	lea	(St_CamS).l, a2
	moveq	#2, d3
.campo:
	move.w	(a1)+, d1
	move.w	(a0)+, d2
	sub.w	d2, d1
	muls.w	d0, d1
	asr.l	#4, d1
	add.w	d2, d1
	move.w	d1, (a2)+
	dbf	d3, .campo
	tst.b	(St_HerMasc).l
	beq.w	Mn_Cena
	; o que o jogo pôs junto do herói vai com ele para a casa
	move.w	d0, d4
	move.w	(Current_Actor_Index).l, d0
	cmpi.w	#6, d0
	bcs.s	.dono
	move.w	(Current_Target_Index).l, d0
	ble.w	Mn_Cena
	cmpi.w	#6, d0
	bcc.w	Mn_Cena
.dono:
	bsr.w	St_Afasta
	muls.w	(St_CamP+4).l, d0
	asr.l	#4, d0				; 1/16 px
	muls.w	d4, d0
	asr.l	#4, d0
	add.w	d0, (St_CamS).l
	bra.w	Mn_Cena

; a1 = câmera -> campos da CAMADA recém-posta. Pivô fixo em (160, 104).
St_PoeCamera:
	move.l	#(160*16)<<16|(104*16), -32+10(a3)
	move.w	4(a1), -32+14(a3)
	move.w	4(a1), -32+16(a3)
	move.l	(a1), -32+20(a3)
	rts

; ponto da cena (d1 = x, d2 = y, px) pela câmera a1 -> d1, d2 em 1/16 px. Estraga d3
St_NaCamera:
	subi.w	#160, d1
	muls.w	4(a1), d1
	asr.l	#4, d1
	addi.w	#160*16, d1
	add.w	(a1), d1
	subi.w	#104, d2
	muls.w	4(a1), d2
	asr.l	#4, d2
	addi.w	#104*16, d2
	add.w	2(a1), d2
	rts

St_Batalha:
	cmpi.b	#1, (St_Bat).l
	bne.s	.anda
	move.b	#2, (St_Bat).l			; primeiro quadro: tudo parado
	clr.w	(St_ZAlvo).l
	clr.w	(St_Treme).l
	clr.l	(St_Escuro).l
	clr.w	(St_Clarao).l
	lea	(St_RotAnt).l, a0
	moveq	#(St_Fai+St_FaiN*8-St_RotAnt)/4-1, d0
.zera:
	clr.l	(a0)+
	dbf	d0, .zera
	lea	(St_MPan).l, a0
	moveq	#(St_CamFim-St_MPan)/4-1, d0
.zeracam:
	clr.l	(a0)+
	dbf	d0, .zeracam
	lea	(St_MOmb).l, a0
	moveq	#(St_OmbFim-St_MOmb)/4-1, d0
.zeraomb:
	clr.l	(a0)+
	dbf	d0, .zeraomb
.anda:
	bsr.w	St_Olha
	bsr.w	St_Camera
	bsr.w	Vv_Quadro
	move.w	(St_Escuro).l, d0
	move.w	(St_EscAlvo).l, d1
	moveq	#4, d2
	bsr.w	St_Chega
	move.w	d0, (St_Escuro).l
	tst.b	(Opc_Efeitos).l
	bne.s	.cheia
	cmpi.w	#256, (St_CamE+4).l
	bne.s	.cheia
	bsr.w	Mn_Ativo
	bne.s	.cheia
	jsr	(Mv_Ativo).l			; as telas do painel do veículo também são do núcleo
	bne.s	.cheia
	StCmd	StC_Vdp				; efeitos desligados e sem zoom
	bra.w	.transicao
.cheia:
	moveq	#0, d0
	bsr.w	St_Viva
	moveq	#1, d0				; marca as janelas, para a cena se mexer sem elas
	jsr	(Mv_Janelas).l
	; fundo, com a câmera viva
	StCmd	StC_Camada
	move.b	#4, -32+1(a3)
	move.w	#$109, -32+4(a3)
	lea	(St_CamB).l, a1
	bsr.w	St_PoeCamera
	move.w	(St_Escuro).l, d0
	lsr.w	#3, d0
	move.b	d0, -32+27(a3)
	tst.b	(Opc_Efeitos).l
	beq.w	.figuras
	tst.w	(Vehicle_Index).w
	bne.s	.semviva
	moveq	#0, d0
	move.w	(St_Tempo+2).l, d0
	lsl.w	#7, d0
	moveq	#56, d1
	bsr.w	St_Seno
	andi.w	#$FFF0, d0
	add.w	d0, -32+20(a3)
	; o chão continua ao lado das cartas: as linhas 160-191 de novo, 32 abaixo
	lea	-32(a3), a0
	bsr.w	St_Cmd
	move.b	#0, -32+1(a3)
	move.w	#9, -32+4(a3)
	move.b	#160, -32+28(a3)
	move.b	#191, -32+29(a3)
	move.w	(St_CamB+4).l, d0
	add.w	d0, d0				; 32 px x escala, em 1/16
	add.w	d0, -32+22(a3)
.semviva:
	bsr.w	St_AmbBatalha
	bsr.w	Vv_Cenario
	bsr.w	St_PoeNevoa
	bsr.w	Vv_SombraInimigos
	bsr.w	Vv_Espelho
	StCmd	StC_Chao
	lea	(St_CamE).l, a1
	move.l	#(160*16)<<16|(104*16), -32+20(a3)
	move.w	4(a1), -32+24(a3)
	move.l	(a1), -32+26(a3)
.figuras:
	moveq	#2, d0				; plano A, prioridade baixa
	bsr.w	St_PoePlanoA
	bsr.w	St_PoeLuzes
	bsr.w	Vv_SombraAtor
	moveq	#4, d0
	bsr.w	Vv_PoeSprites
	bsr.w	Vv_PoeVolta
	bsr.w	Vv_PoeCostas
	moveq	#$10, d0
	bsr.w	St_PoePlanoA
	moveq	#$20, d0
	bsr.w	Vv_PoeSprites
	tst.b	(Opc_Efeitos).l
	beq.w	.janelas
	bsr.w	St_PoeClima
	bsr.w	St_PoeFaiscas
	bsr.w	Vv_PoeParticulas
	move.w	(St_Escuro).l, d0
	cmpi.w	#32, d0
	bcs.s	.sembrilho
	mulu.w	#140, d0
	lsr.w	#8, d0
	StCmd	StC_Brilho
	move.b	d0, -32+5(a3)
.sembrilho:
	move.w	(St_Clarao).l, d0
	beq.s	.janelas
	move.w	d0, d1
	lsr.w	#2, d1
	addq.w	#4, d1
	sub.w	d1, d0
	bcc.s	.clareia
	moveq	#0, d0
.clareia:
	move.w	d0, (St_Clarao).l
	lsr.w	#4, d0				; só um sopro: quem brilha é o lugar do golpe
	StCmd	StC_Clarao
	move.b	d0, -32+15(a3)
	move.b	d0, -32+19(a3)
.janelas:
	jsr	(Mv_Ativo).l
	beq.s	.ape
	jsr	(St_Veiculo).l
	bra.s	.transicao
.ape:
	bsr.w	Mn_Ativo
	beq.s	.todas
	StCmd	StC_RecMenu
	StCmd	StC_Janelas
	StCmd	StC_RecTudo
	bsr.w	St_Menu
	bra.s	.transicao
.todas:
	bsr.w	St_Menu				; só esquece o que mostrava
	moveq	#0, d0
	jsr	(Mv_Janelas).l
.transicao:
	bsr.w	St_Cartas
	jsr	(Cx_Sobre).l			; números, letreiro e mensagens nossos, por cima de tudo (caixas.asm)
	cmpi.b	#3, (St_Tr).l
	bne.s	.fim
	bsr.w	St_PoeFoto
	bsr.w	St_PoeTransicao
.fim:
	rts

; d0 = máscara do plano A. Inimigos (e o que sobrar em cima da linha 120) e depois o grupo, que está na frente.
St_PoePlanoA:
	ori.w	#$200, d0
	move.w	d0, d4
	StCmd	StC_Camada
	move.w	d4, -32+4(a3)
	lea	(St_CamE).l, a1
	bsr.w	St_PoeCamera
	tst.w	(Vehicle_Index).w		; veículo: o plano A inteiro anda junto
	bne.w	.fim
	move.w	#$276, -32+6(a3)
	move.w	#St_CAIXA-1, -32+8(a3)		; a caixa de dano fica em cima das costas: nas linhas do grupo ela vai com o grupo (St_GrupoTodo)
	StCmd	StC_Camada
	move.w	d4, -32+4(a3)
	move.w	#St_CAIXA, -32+6(a3)
	move.b	#71, -32+29(a3)			; linhas 9-14: caixas que Cx_Plano subiu de cima do grupo; vão com ele (.solta)
	bsr.w	St_PoeCamera
	move.w	d4, -(sp)
	StCmd	StC_Camada
	move.w	d4, -32+4(a3)
	move.w	#St_CAIXA, -32+6(a3)
	move.b	#168, -32+28(a3)
	bsr.w	St_PoeCamera
	StCmd	StC_Camada
	move.w	d4, -32+4(a3)
	move.w	#$275, -32+8(a3)
	move.b	#119, -32+29(a3)
	bsr.w	St_PoeCamera
	tst.w	(St_OmbP).l
	beq.s	.semombro
	bsr.w	St_PoeOmbro
	bra.w	.solta
.semombro:
	bsr.w	St_SoQuem
	beq.w	.semso
	tst.b	(St_SoMasc).l
	bne.s	.temso
	move.w	(Current_Actor_Index).l, d1	; a vez passou a alguém do grupo: assim que o jogo repinta as costas, todos voltam de uma vez
	beq.s	.temso
	cmpi.w	#6, d1
	bcc.s	.temso
	moveq	#4, d7
.qual:
	btst	d7, d0
	dbne	d7, .qual
	move.w	(St_SoX).l, d1
	bsr.w	St_SoTem
	beq.s	.temso0
	clr.b	(St_SoT).l
	bra.w	.semso
.temso0:
	bsr.w	St_SoQuem
.temso:
	; golpe de inimigo num herói: do plano A só a fatia dele, na coluna em que o jogo o pôs; os outros são figuras que descem (Vv_PoeCostas)
	move.b	d0, d6
	lea	(St_HerAnt).l, a2
	moveq	#0, d7
.so:
	btst	d7, d6
	beq.s	.soutro
	moveq	#0, d5				; quanto desce
	tst.b	(St_SoMasc).l
	beq.s	.sosai
	move.w	(a2), d1
	bsr.w	St_SoTem
	bne.s	.soutro				; o jogo leva 2 ou 3 quadros para o redesenhar embaixo do inimigo
	move.w	d1, (St_SoX).l
	bra.s	.sopoe
.sosai:	; o golpe acabou: fica onde estava enquanto o jogo não o repinta; depois sobe na casa dele junto com os outros
	move.w	(St_SoX).l, d1
	bsr.w	St_SoTem
	beq.s	.sopoe
	move.w	(a2), d1
	bsr.w	St_SoTem
	bne.s	.soutro
	bsr.w	St_SoDesce
	move.w	d0, d5
.sopoe:
	subi.w	#$80+23, d1			; 1 px a menos de cada lado: ampliada, a borda da fatia pegava um fio do vizinho
	moveq	#46, d3
	add.w	d1, d3
	moveq	#0, d0
	move.l	a3, -(sp)
	bsr.w	St_FatiaGrupo
	cmpa.l	(sp)+, a3
	beq.s	.soutro
	add.w	d5, -32+22(a3)
	bsr.w	St_CaixaIgual
.soutro:
	addq.l	#2, a2
	addq.w	#1, d7
	cmpi.w	#5, d7
	bne.s	.so
	bra.w	.solta
.semso:
	tst.b	(St_HerMasc).l			; o resto do grupo sai das costas guardadas (Vv_PoeCostas)
	bne.w	.quemanda
	tst.b	(St_HerAnda).l
	bne.w	.umaum
	tst.b	(Vv_Parados).l
	beq.s	.inteiro
	bsr.w	Vv_PoeGrupo
	bra.w	.solta
.inteiro:
	StCmd	StC_RecGrupo			; recortado no topo das cartas: ampliado ou subindo, não aparece embaixo delas
	moveq	#0, d0
	bsr.w	St_GrupoTodo
	bsr.w	St_CaixaIgual
	bra.w	.solta
.umaum:	; alguém está mudando de coluna: o desenho já está na nova. Primeiro o resto da tela, entre as fatias de 48 px dessas colunas
	moveq	#-120, d5			; até onde já desenhou, px da cena
.vao:
	move.w	#1000, d6			; próxima fatia
	lea	(St_HerAnt).l, a2
	lea	(St_MHer).l, a1
	moveq	#4, d7
.acha:
	tst.l	(a1)
	beq.s	.naoeste
	move.w	(a2), d0
	subi.w	#$80+20, d0
	cmp.w	d5, d0
	blt.s	.naoeste
	cmp.w	d6, d0
	bge.s	.naoeste
	move.w	d0, d6
.naoeste:
	addq.l	#8, a1
	addq.l	#2, a2
	dbf	d7, .acha
	move.w	d5, d1
	move.w	d6, d3
	cmpi.w	#440, d3
	ble.s	.cabe
	move.w	#440, d3
.cabe:
	moveq	#0, d0
	bsr.w	St_FatiaGrupo
	bsr.w	St_CaixaIgual
	moveq	#48, d5
	add.w	d6, d5
	cmpi.w	#1000, d6
	bne.s	.vao
	; e quem anda, por cima
.quemanda:
	lea	(St_HerAnt).l, a2
	lea	(St_MHer).l, a4
	moveq	#4, d7
.heroi:
	move.l	(a4), d0
	beq.s	.outro
	asr.l	#4, d0				; 1/16 px
	muls.w	(St_CamP+4).l, d0
	asr.l	#8, d0
	move.w	(a2), d1
	subi.w	#$80+20, d1
	moveq	#48, d3
	add.w	d1, d3
	move.l	a3, -(sp)
	bsr.w	St_FatiaGrupo
	cmpa.l	(sp)+, a3
	beq.s	.outro
	bsr.w	St_CaixaIgual
.outro:
	addq.l	#8, a4
	addq.l	#2, a2
	dbf	d7, .heroi
.solta:
	StCmd	StC_RecTudo
	move.w	(sp)+, d4
	StCmd	StC_Camada			; as caixas de texto do jogo, acima das cabeças, com a câmera do grupo
	move.w	d4, -32+4(a3)
	move.w	#St_CAIXA, -32+6(a3)
	move.b	#72, -32+28(a3)
	move.b	#119, -32+29(a3)
	lea	(St_CamP).l, a1
	bsr.w	St_PoeCamera
.fim:
	rts
St_FatiaGrupo:	; d4 = máscara, d1 a d3 = colunas da cena, d0 = deslocamento
	lea	(St_CamP).l, a1
	move.w	d3, -(sp)
	moveq	#0, d2
	bsr.w	St_NaCamera
	add.w	d0, d1
	asr.w	#4, d1
	move.w	d1, -(sp)
	move.w	2(sp), d1
	moveq	#0, d2
	bsr.w	St_NaCamera
	add.w	d0, d1
	asr.w	#4, d1
	move.w	(sp)+, d2
	addq.l	#2, sp
	sub.w	d2, d1
	ble.s	.nada
	StCmd	StC_RecGrupo
	move.w	d2, -32+4(a3)
	move.w	d1, -32+8(a3)
	bra.s	St_GrupoTodo
.nada:
	rts
St_GrupoTodo:	; d0 = quanto somar no x, 1/16 px
	StCmd	StC_Camada
	move.w	d4, -32+4(a3)
	move.w	#$275, -32+8(a3)
	move.b	#120, -32+28(a3)
	lea	(St_CamP).l, a1
	bsr.w	St_PoeCamera
	add.w	d0, -32+20(a3)
	rts
; A caixa de dano escrita por cima das costas: o mesmo comando do grupo recém-posto (câmera, deslocamento, respiração, descida), só com os tiles
; da caixa. Chamar DEPOIS de acertar o comando do grupo: quem mexe em -32(a3) espera achar lá o grupo. Sem grupo recém-posto, nada. Preserva tudo
Cx_SOBE	= 36		; px que a caixa de dano sobe
; a0 = lutador do grupo -> Z se o número do dano dele está na tela (rotinas $C a $E). Preserva tudo
St_TemCaixa:
	move.w	d0, -(sp)
	move.b	fighter_routine+1(a0), d0
	subi.b	#$C, d0
	cmpi.b	#2, d0
	bhi.s	.nao
	tst.w	(a0)
	ble.s	.nao
	move.w	(sp)+, d0
	cmp.w	d0, d0
	rts
.nao:
	move.w	(sp)+, d0
	andi	#$FB, ccr
	rts
St_CaixaIgual:
	cmpi.b	#$02, -32(a3)
	bne.s	.nao
	cmpi.w	#$275, -32+8(a3)
	bne.s	.nao
	cmpi.b	#120, -32+28(a3)
	bne.s	.nao
	move.l	a0, -(sp)
	lea	-32(a3), a0
	bsr.w	St_Cmd
	movea.l	(sp)+, a0
	move.w	#St_CAIXA, -32+6(a3)
	move.w	#$7FF, -32+8(a3)
	move.b	#167, -32+29(a3)
	move.l	d0, -(sp)			; acima da cabeça: sobre as costas, que deslizam e respiram, ela saía torta
	bsr.w	St_SoQuem			; quem apanha sozinho está parado: a caixa fica onde o jogo a escreve
	bne.s	.fica
	move.w	-32+16(a3), d0
	mulu.w	#Cx_SOBE*16, d0
	lsr.l	#8, d0
	sub.w	d0, -32+22(a3)
.fica:
	move.l	(sp)+, d0
.nao:
	rts

St_PoeSprites:
	tst.b	(Vv_Est).l			; quem golpeia de perto está nos sprites e passa da linha 120: a câmera do ombro de quem atirou antes
	bne.s	.inteira			; (ainda saindo) cortava as botas dele e as desenhava com o grupo
	tst.w	(St_OmbP).l
	bne.w	St_PoeSprOmbro
.inteira:
	ori.w	#$200, d0
	move.w	d0, d4
	StCmd	StC_Camada
	move.w	d4, -32+4(a3)
	lea	(St_CamS).l, a1
	bra.w	St_PoeCamera

; Luz da cena: penumbra durante a técnica, a cor do efeito em volta dele e no chão, o lampejo do impacto e um halo em quem escolhe.
St_PoeLuzes:
	tst.b	(Opc_Efeitos).l
	bne.s	.tem
	rts
.tem:
	moveq	#0, d5				; bit 0 = há luz ou penumbra
	; efeito
	lea	(St_MLuz).l, a0
	moveq	#0, d0
	cmpi.b	#2, (St_Age).l
	bcs.s	.alvoluz
	tst.w	(St_LuzN).l
	beq.s	.alvoluz
	move.l	#84*256, d0			; mais que isso queima a cena e esconde as partículas
	cmpi.b	#6, (Vv_Elem).l
	beq.s	.branda				; cura e apoio: o grupo já é claro
	cmpi.b	#12, (Vv_Elem).l
	bne.s	.alvoluz
.branda:
	moveq	#34, d0
	lsl.l	#8, d0
.alvoluz:
	moveq	#2, d1
	bsr.w	St_Mola
	move.l	(St_MLuz).l, d6
	asr.l	#8, d6
	cmpi.w	#8, d6
	blt.w	.semefeito
	moveq	#1, d5
	lea	(St_CamS).l, a1
	move.w	(St_LuzX).l, d1
	move.w	(St_LuzY).l, d2
	bsr.w	St_NaCamera
	StCmd	StC_LuzB
	move.w	d1, -32+4(a3)
	move.w	d2, -32+6(a3)
	move.w	(St_LuzN).l, d0
	lsl.w	#2, d0
	addi.w	#72, d0
	cmpi.w	#130, d0
	bls.s	.raio
	move.w	#130, d0
.raio:
	move.w	d0, -32+8(a3)
	bsr.s	.corluz
	; a mesma luz espalhada no chão
	StCmd	StC_LuzB
	move.w	d1, -32+4(a3)
	move.w	#156*16, -32+6(a3)
	move.w	#190, -32+8(a3)
	move.w	#70, -32+14(a3)
	lsr.w	#1, d6
	bsr.s	.corluz
	bra.s	.semefeito
.corluz:
	moveq	#0, d0
	move.b	(Vv_Elem).l, d0
	beq.s	.dapaleta
	add.w	d0, d0
	add.w	d0, d0
	lea	(Gp_Cores).l, a0
	move.l	(a0,d0.w), d0
	bra.s	.tomcor
.dapaleta:
	move.l	(St_LuzCor).l, d0
.tomcor:
	move.b	d0, -32+12(a3)
	lsr.l	#8, d0
	move.b	d0, -32+11(a3)
	lsr.l	#8, d0
	move.b	d0, -32+10(a3)
	move.b	d6, -32+13(a3)
	rts
.semefeito:
	; impacto
	move.w	(St_Impacto).l, d6
	beq.w	.semimpacto
	moveq	#1, d5
	lea	(St_CamE).l, a1
	tst.b	(St_ImpCam).l
	beq.s	.doinimigo
	lea	(St_CamP).l, a1
.doinimigo:
	move.w	(St_ImpX).l, d1
	move.w	(St_ImpY).l, d2
	bsr.w	St_NaCamera
	StCmd	StC_LuzB
	move.w	d1, -32+4(a3)
	move.w	d2, -32+6(a3)
	move.b	d6, -32+13(a3)
	move.w	d6, d0
	lsr.w	#3, d0
	addq.w	#3, d0
	sub.w	d0, d6
	bcc.s	.some
	moveq	#0, d6
.some:
	move.w	d6, (St_Impacto).l
.semimpacto:
	; quem está escolhendo
	cmpi.b	#1, (PB_Fase).l
	bne.w	.semescolha
	tst.w	(Vehicle_Index).w
	bne.w	.semescolha
	tst.b	(PB_Modo).l
	bne.w	.semescolha
	cmpi.w	#16*256, (St_MAb+2).l
	bhi.w	.semescolha
	moveq	#0, d0
	move.b	(PB_Cur).l, d0
	cmpi.w	#4, d0
	bhi.w	.semescolha
	addq.w	#1, d0
	bsr.w	St_Lutador
	tst.w	(a0)
	ble.s	.semescolha
	moveq	#1, d5
	bsr.w	Mn_Ativo
	beq.s	.semescolha
	moveq	#40, d1				; as costas dele, à esquerda
	moveq	#124, d2
	lea	(St_CamP).l, a1
	bsr.w	St_NaCamera
	StCmd	StC_LuzB
	move.w	d1, -32+4(a3)
	move.w	d2, -32+6(a3)
	move.w	#96, -32+8(a3)
	; respira
	moveq	#0, d0
	move.w	(St_Tempo+2).l, d0
	mulu.w	#900, d0
	andi.l	#$FFFF, d0
	moveq	#14, d1
	bsr.w	St_Seno
	addi.w	#70, d0
	move.b	d0, -32+13(a3)
.semescolha:
	move.w	(St_Escuro).l, d4
	bne.s	.aplica
	tst.w	d5
	beq.s	.fim
.aplica:
	StCmd	StC_AplicaLuz
	moveq	#-1, d1
	moveq	#110, d0
	bsr.s	.ambiente
	move.b	d1, -32+4(a3)
	moveq	#104, d0
	bsr.s	.ambiente
	move.b	d1, -32+5(a3)
	moveq	#76, d0
	bsr.s	.ambiente
	move.b	d1, -32+6(a3)
.fim:
	rts
.ambiente:
	mulu.w	d4, d0
	lsr.w	#8, d0
	move.w	#255, d1
	sub.w	d0, d1
	rts

StC_RecGrupo:	St_C $14,0,0,255
	dc.w	-160, 0, 640, 168
	dc.l	0, 0, 0, 0, 0
StC_RecTudo:	St_C $14,0,0,255
	dc.l	0, 0, 0, 0, 0, 0, 0
StC_LuzB:	St_C $06,0,0,255
	dc.w	0, 0, 96
	dc.b	$FF, $E8, $B8, 0
	dc.w	256
	dc.l	0, 0, 0, 0

; Faíscas vivas, presas à camada de quem levou.
St_PoeFaiscas:
	lea	(St_Fai).l, a2
	moveq	#St_FaiN-1, d6
.uma:
	move.w	(a2), d0
	beq.s	.proxima
	moveq	#0, d1
	move.b	6(a2), d1
	lea	(St_CamE).l, a1
	cmpi.w	#3, d1
	bne.s	.inimigo
	lea	(St_CamP).l, a1
.inimigo:
	lsl.w	#5, d1
	lea	(StC_Faiscas).l, a0
	adda.w	d1, a0
	bsr.w	St_Cmd
	move.w	d0, -32+8(a3)
	move.b	7(a2), -32+11(a3)
	move.w	2(a2), d1
	move.w	4(a2), d2
	bsr.w	St_NaCamera
	move.w	d1, -32+4(a3)
	move.w	d2, -32+6(a3)
	addq.w	#1, d0
	cmp.w	-32+20(a3), d0
	bls.s	.vive
	moveq	#0, d0
.vive:
	move.w	d0, (a2)
.proxima:
	addq.l	#8, a2
	dbf	d6, .uma
	rts
