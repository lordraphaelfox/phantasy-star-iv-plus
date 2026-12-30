; Batalha no núcleo Steve: Strike Zoom, câmera, sombras, luz, faíscas, tremor e vibração. Substitui plus/zoom.asm da versão só de ROM;
; as entradas PlusZoom_* são as mesmas, porque os ganchos em ps4.asm não podem mudar de tamanho.
;
; Strike Zoom: no impacto do golpe físico a cena congela por Zm_DURACAO quadros e a câmera (camera.asm) a amplia. Nada muda na VRAM; por isso vale
; em qualquer batalha, inclusive chefes que enchem a VRAM e veículos.

Zm_DURACAO	= 9		; quadros congelados no impacto
Zm_ANTES	= 12		; e antes do golpe, para a câmera chegar primeiro

Zm_Estado	= PlusZoom_RAM+$80	; byte: 0 = nada, $80 = golpe começou, 1 = à espera do impacto
Zm_Uma		= PlusZoom_RAM+$83	; byte: bit 0 = só um zoom neste golpe; resto = 2 x quadros até aceitar outro impacto
Zm_Alvo		= PlusZoom_RAM+$84	; word: endereço baixo do inimigo que leva o golpe
Zm_Pisca	= PlusZoom_RAM+$B5	; byte: bits 0-2 = quadros com menos de 24 sprites (0 = o de agora); 7 = repetir a lista
Zm_Conta	= PlusZoom_RAM+$BD	; byte: zooms feitos (testes)

; Gancho no começo de Character_Attack (as duas instruções cobertas).
PlusZoom_Ataque:
	clr.w	$24(a4)
	clr.w	action_routine(a4)
	clr.b	(Zm_Estado).l
	tst.b	(Opc_Zoom).l
	beq.s	.fim
	move.b	#$80, (Zm_Estado).l
.fim:
	rts

; Gancho no começo de GameMode_Battle.
PlusZoom_Quadro:
	jsr	(PlusBat_Despinta).l
	tst.b	(Zm_Estado).l
	bne.s	.vai
	rts
.vai:
	movem.l	d0-d7/a0-a4, -(sp)
	tst.b	(Zm_Estado).l
	bpl.s	.andando
	bsr.w	Zm_Prepara
	bsr.w	Zm_Pausa
	bra.s	.fim
.andando:
	move.w	(Current_Actor_Index).l, d0
	beq.s	.desiste
	cmpi.w	#5, d0
	bhi.s	.desiste
	tst.w	(Battle_Routine).l		; <> 0: o golpe acabou. A pose de quem ataca não serve: o bumerangue acerta depois dela
	bne.s	.desiste
	cmpi.b	#2, (Zm_Uma).l
	bcs.s	.aceita
	subq.b	#2, (Zm_Uma).l		; o objeto do dano repete a rotina 5 no quadro seguinte
	bra.s	.fim
.aceita:
	move.l	#$FFFF0000, d0
	move.w	(Zm_Alvo).l, d0
	movea.l	d0, a0
	cmpi.w	#5, fighter_routine(a0)	; acabou de levar o golpe (ainda não rodou a animação)
	bne.s	.fim
	bsr.w	Zm_Impacto
	bra.s	.fim
.desiste:
	clr.b	(Zm_Estado).l
.fim:
	movem.l	(sp)+, d0-d7/a0-a4
	rts

; Escolhe o alvo do golpe que começou.
Zm_Prepara:
	clr.b	(Zm_Estado).l
	clr.b	(Zm_Uma).l
	move.w	(Current_Actor_Index).l, d0
	beq.w	.nao
	cmpi.w	#5, d0
	bhi.w	.nao
	jsr	(Battle_GetFighterAddr).l
	movea.l	a0, a3			; a3 = ator
	tst.w	action_routine(a3)
	bmi.w	.nao			; sem arma
	; alvo: o escolhido; no golpe em todos, o primeiro que o bumerangue acerta
	lea	(Fighters_Hit_Flags-1).l, a1
	move.w	(Current_Target_Index).l, d0
	bmi.s	.todos
	cmpi.w	#6, d0
	bcs.s	.nao
	tst.b	(a1,d0.w)
	bmi.s	.nao			; errou
	bra.s	.temalvo
.todos:
	move.b	#1, (Zm_Uma).l
	moveq	#9, d0
	moveq	#-1, d2
	movea.l	stats_addr(a3), a2
	move.b	right_hand(a2), d1
	exg	d0, d1
	jsr	(Battle_GetItemType).l
	exg	d0, d1
	cmpi.b	#2, d1
	beq.s	.procura
	moveq	#6, d0			; só na mão esquerda (vem da esquerda) ou arma de fogo
	moveq	#1, d2
.procura:
	moveq	#3, d7
.outro:
	tst.b	(a1,d0.w)
	bpl.s	.temalvo
	add.w	d2, d0
	dbf	d7, .outro
	bra.s	.nao
.temalvo:
	jsr	(Battle_GetFighterAddr).l
	tst.w	(a0)
	beq.s	.nao
	move.w	a0, (Zm_Alvo).l
	move.b	#1, (Zm_Estado).l
.nao:
	rts

; Antes do golpe do grupo: a câmera chega primeiro
Zm_Pausa:
	move.w	(Current_Actor_Index).l, d0
	beq.s	Zm_Volta
	cmpi.w	#5, d0
	bhi.s	Zm_Volta
	moveq	#Zm_ANTES-1, d7
	moveq	#Zm_ANTES/2-1, d6
	bra.s	Zm_Congela
Zm_Volta:
	rts
Zm_Impacto:
	move.w	#256, (St_ZAlvo).l
	moveq	#Zm_DURACAO-1, d7
	moveq	#Zm_DURACAO/2-1, d6
	bsr.s	Zm_Congela
	clr.w	(St_ZAlvo).l
	addq.b	#1, (Zm_Conta).l
	addq.b	#2*4, (Zm_Uma).l
	btst	#0, (Zm_Uma).l
	beq.s	Zm_Volta
	clr.b	(Zm_Estado).l
	rts
; Congela a cena por d7+1 quadros (d6+1 com C segurado, que acelera a rodada). O jogo não nota: contadores e sorteio voltam ao que eram.
Zm_Congela:
	tst.b	(PB_Meia).l		; segunda volta do quadro (C segurado): a primeira ficou devendo o envio do plano A
	beq.s	.emdia
	clr.b	(PB_Meia).l
	jsr	(DMA_PlaneA).l
.emdia:
	move.l	(RNG_Seed).w, -(sp)
	move.w	(VInt_Frame_Count).w, -(sp)
	move.w	(Main_Frame_Count).w, -(sp)
	btst	#ButtonSpeak, (Joypad_Held).w
	beq.s	.espera
	move.w	d6, d7
.espera:
	jsr	(VInt_Prepare).l
	dbf	d7, .espera
	move.w	(sp)+, (Main_Frame_Count).w
	move.w	(sp)+, (VInt_Frame_Count).w
	move.l	(sp)+, (RNG_Seed).w
	rts

; Gancho no fim de GameMode_Battle, com a lista de sprites do quadro pronta.
; Clarões suaves: Gizan e Nazan mostram uma folha de luz do tamanho da tela num quadro sim, outro não; repetindo a última
; lista cheia no quadro vazio, ela fica acesa.
PlusZoom_FimQuadro:
	bsr.s	PlusZoom_Fim
	jmp	(VInt_Prepare).l
; GameMode_LoadBattle, com os inimigos no lugar
PlusZoom_FimEntrada:
	jsr	(St_AbreBatalha).l
	jmp	(DMA_PlaneB).l

PlusZoom_Fim:
	move.b	(Zm_Pisca).l, d0
	add.b	d0, d0
	lea	(Sprite_Table_Buffer+24*8).w, a0	; "vazio" = menos de 24 sprites
	moveq	#23, d1
.conta:
	subq.w	#8, a0
	tst.w	(a0)
	beq.s	.vazio
	tst.b	3(a0)
	beq.s	.vazio
	dbf	d1, .conta
	bra.s	.tem
.vazio:
	addq.b	#1, d0
.tem:
	andi.b	#7, d0
	tst.b	(Opc_Claroes).l
	bne.s	.guarda
	cmpi.b	#5, d0			; vazio agora, cheio antes, vazio antes disso
	bne.s	.guarda
	move.b	#$85, d0
.guarda:
	move.b	d0, (Zm_Pisca).l
	rts

; Gancho no V-int, antes do envio dos sprites -> Z = 0: não enviar.
PlusZoom_Sprites:
	tst.b	(Zm_Pisca).l
	bpl.s	.envia
	cmpi.w	#$14, (Game_Mode_Index).w
	bne.s	.envia
	andi.b	#7, (Zm_Pisca).l
	moveq	#1, d0
	rts
.envia:
	move.w	(VDP_Reg1_Val).w, d4
	bset	#4, d4
	move.w	d4, (a6)
	moveq	#0, d0
	rts

; Gancho em QueueDMACommands -> Z = 0: completar as colunas 40-63 do fundo da batalha. No Wide, sempre; na tela normal, só
; por causa do balanço, que mostra até 3 px delas.
PlusZoom_Faixas:
	tst.w	(Plus_Margem).l
	bne.s	.fim
	tst.w	(Vehicle_Index).w
	bne.s	.nao
	tst.b	(Opc_Efeitos).l
.fim:
	rts
.nao:
	cmp.w	d0, d0
	rts

; Clarão do acerto crítico (PalObj_CriticalHit): lavava a cena inteira; agora só o lugar do golpe acende (St_Impacto).
; Opc_Claroes = 1 traz de volta o original, que pisca.
PlusZoom_Critico:
	tst.b	(Opc_Claroes).l
	beq.s	.apaga
	btst	#1, 2(a4)
	beq.s	.apaga
	jmp	(loc_35CE2).l
.apaga:
	jmp	(loc_35CEA).l

; Gancho no V-int, com o jogo esperando e o Z80 parado.
PlusZoom_VInt:
	jsr	(St_Entrega).l
	jsr	(CheckDMAQueue).l
	jsr	(Cx_Entrega).l
	cmpi.w	#$14, (Game_Mode_Index).w
	beq.s	.fim
	clr.b	(Zm_Estado).l		; fora da batalha: zera (a tela de título deixa lixo nesta RAM)
	clr.b	(Zm_Conta).l
	clr.b	(Zm_Pisca).l
.fim:
	rts

PlusZoom_HInt:
	rte

; ==============================================================================
; Efeitos: só leem o estado da batalha.
; ==============================================================================

; Novo grupo de faíscas. d0 = x, d1 = y (tela), d2.b = tipo
St_NovaFaisca:
	movem.l	d3/a0, -(sp)
	lea	(St_Fai).l, a0
	moveq	#St_FaiN-1, d3
.vaga:
	tst.w	(a0)
	beq.s	.usa
	addq.l	#8, a0
	dbf	d3, .vaga
	bra.s	.fim
.usa:
	move.w	#1, (a0)+
	move.w	d0, (a0)+
	move.w	d1, (a0)+
	move.b	d2, (a0)+
	move.b	(St_Tempo+3).l, (a0)
.fim:
	movem.l	(sp)+, d3/a0
	rts

; Quem acabou de levar golpe (rotina 5) ou morrer (7), e se há técnica em andamento.
St_Olha:
	lea	(Obj_Fighters).l, a1
	lea	(St_RotAnt).l, a2
	lea	(Fighters_Hit_Flags).l, a4
	moveq	#0, d6
.lutador:
	moveq	#0, d3
	tst.w	(a1)
	ble.s	.vazio
	move.b	fighter_routine+1(a1), d3
.vazio:
	cmp.b	(a2), d3
	beq.w	.proximo
	move.b	d3, (a2)
	move.w	fighter_x_pos(a1), d0
	subi.w	#$80, d0
	cmpi.w	#5, d6
	bcc.s	.calado
	moveq	#0, d1
	cmpi.b	#6, d3
	beq.s	.grita
	moveq	#1, d1
	cmpi.b	#$A, d3
	beq.s	.grita
	cmpi.b	#$B, d3
	beq.s	.grita
	cmpi.b	#$11, d3
	bne.s	.calado
.grita:
	bsr.w	St_Grito
	bra.w	.proximo
.calado:
	cmpi.b	#7, d3
	beq.w	.morreu
	cmpi.b	#5, d3
	bne.w	.proximo
	tst.b	(a4)
	bmi.w	.proximo			; errou
	cmpi.w	#5, d6
	bcs.s	.aliado
	moveq	#96, d1
	moveq	#0, d2
	move.w	#20, d4
	move.l	#$38500006, d5
	tst.b	(a4)
	beq.s	.poe
	moveq	#1, d2				; crítico
	move.w	#56, d4
	move.w	#255, (St_Clarao).l
	move.l	#$C0C0000E, d5
	bra.s	.poe
.aliado:
	btst	d6, (St_HerMasc).l
	beq.s	.nacoluna
	move.w	d6, d0
	add.w	d0, d0
	lea	(Vv_CasaX).l, a0
	move.w	(a0,d0.w), d0
.nacoluna:
	moveq	#2, d1
	bsr.w	St_Grito
	move.w	#148, d1
	moveq	#3, d2
	move.w	#44, d4
	move.l	#$70A0000A, d5
	bra.s	.poe
.morreu:
	cmpi.w	#5, d6
	bcc.s	.inimigo
	moveq	#3, d1
	bsr.w	St_Grito
	bra.w	.proximo
.inimigo:
	moveq	#92, d1
	moveq	#2, d2
	moveq	#16, d4
	move.l	#$20600008, d5
.poe:
	tst.w	(Vehicle_Index).w		; no veículo o jogo traz o alvo para o meio da tela
	beq.s	.nolugar
	cmpi.w	#5, d6
	bcs.s	.nolugar
	move.w	(Current_Target_Index).l, d3
	subq.w	#6, d3
	cmpi.w	#3, d3
	bhi.s	.nolugar
	lsl.w	#6, d3
	lea	(Fighter_Enemy_1).l, a0
	sub.w	fighter_x_pos(a0,d3.w), d0
	addi.w	#$80+160, d0
.nolugar:
	bsr.w	St_NovaFaisca
	bsr.w	St_LuzImpacto
	bsr.w	Vv_Golpe
	cmp.w	(St_Treme).l, d4
	bcs.s	.menor
	move.w	d4, (St_Treme).l
.menor:
	move.l	d5, d0
	jsr	(St_Vibrar).l
.proximo:
	addq.l	#1, a2
	addq.l	#1, a4
	lea	$40(a1), a1
	addq.w	#1, d6
	cmpi.w	#9, d6
	bcs.w	.lutador

	; técnica, habilidade ou combinação: o fundo escurece e o que brilha vaza luz
	moveq	#0, d0
	move.w	(Current_Actor_Index).l, d1
	beq.s	.semtecnica
	cmpi.w	#9, d1
	bhi.s	.semtecnica
	subq.w	#1, d1
	lea	(St_RotAnt).l, a2
	move.b	(a2,d1.w), d2
	cmpi.b	#$A, d2
	beq.s	.tecnica
	cmpi.b	#$B, d2
	beq.s	.tecnica
	cmpi.b	#$11, d2
	beq.s	.tecnica
	cmpi.b	#6, d2				; inimigo: tudo passa pela rotina 6
	bne.s	.semtecnica
	cmpi.w	#5, d1
	bcs.s	.semtecnica
	move.w	(Current_Command).l, d2
	subq.w	#2, d2
	cmpi.w	#1, d2
	bhi.s	.semtecnica
.tecnica:
	move.w	#256, d0
.semtecnica:
	move.w	d0, (St_EscAlvo).l
	rts

; d0 = atual, d1 = alvo, d2 = divisor (deslocamento) -> d0. Chega ao alvo.
St_Chega:
	sub.w	d0, d1
	beq.s	.fim
	bmi.s	.desce
	asr.w	d2, d1
	addq.w	#4, d1
	add.w	d1, d0
	cmpi.w	#256, d0
	bls.s	.fim
	move.w	#256, d0
	rts
.desce:
	asr.w	d2, d1
	subq.w	#4, d1
	add.w	d1, d0
	bpl.s	.fim
	moveq	#0, d0
.fim:
	rts

; d0.w = ângulo, d1.w = raio -> d0.w = raio x seno
St_Seno:
	ext.l	d1
	move.l	d0, (STEVE+$40).l
	move.l	d1, (STEVE+$44).l
	move.w	#6, (STEVE+$64).l
	move.l	(STEVE+$60).l, d0
	rts

	include	"plus/steve/camera.asm"
	include	"plus/steve/ombro.asm"
	include	"plus/steve/vivo.asm"

StC_Chao:	St_C $18,0,0,105
	dc.w	2, $276, $5FF, 40, 152, 0
	dc.b	0, 0, 0, 6
	dc.w	0, 0, 0, 0, 0, 0
StC_Brilho:	St_C $11,0,0,255
	dc.b	150, 0
	dc.w	0
	dc.l	0, 0, 0, 0, 0, 0
StC_Clarao:	St_C $05,0,0,255
	dc.w	-160, 0, 640, 192
	dc.l	$FFFFFF00, $FFFFFF00, 0, 0, 0
StC_Faiscas:
	; centro, idade, semente, quantas.b rastro.b, velocidade, RGB tamanho.b, vida, peso, direção, abertura
	St_C	$0A,0,1,230		; 0 golpe
	dc.w	0, 0, 0, 0
	dc.b	16, 3
	dc.w	620
	dc.l	$FFD08001
	dc.w	22, 14, 0, -1
	dc.l	0
	St_C	$0A,0,1,255		; 1 crítico
	dc.w	0, 0, 0, 0
	dc.b	44, 6
	dc.w	1000
	dc.l	$FFE8A002
	dc.w	34, 14, 0, -1
	dc.l	0
	St_C	$0A,0,1,220		; 2 morte: sobe
	dc.w	0, 0, 0, 0
	dc.b	40, 2
	dc.w	360
	dc.l	$90B8FF01
	dc.w	46, -10, 0, -1
	dc.l	0
	St_C	$0A,0,1,230		; 3 no grupo
	dc.w	0, 0, 0, 0
	dc.b	18, 3
	dc.w	640
	dc.l	$FF705001
	dc.w	24, 14, 0, -1
	dc.l	0
	St_C	$0A,0,1,220		; 4 faísca solta de máquina
	dc.w	0, 0, 0, 0
	dc.b	12, 3
	dc.w	420
	dc.l	$A0D8FF01
	dc.w	26, 26, 0, -1
	dc.l	0
