; Vibração do controle, só com Controle = Xbox: segue os sons que o jogo pede e o HP do grupo na batalha.
; Os golpes da batalha (St_Olha) chamam St_Vibrar direto. Nada aqui escreve no jogo.

; d0.l = forte.b fraco.b quadros.w. O que já vibra mais forte vai até o fim.
St_Vibrar:
	tst.b	(Opc_Vibra).l
	beq.s	.fim
	tst.b	(Opc_Controle).l		; 0 = Xbox
	bne.s	.fim
	move.l	d1, -(sp)
	tst.w	(SV_VIBRA+2).l
	beq.s	.poe
	move.w	(SV_VIBRA).l, d1
	swap	d0
	cmp.w	d1, d0
	bcs.s	.volta
	swap	d0
.poe:
	move.l	d0, (SV_VIBRA).l
	bra.s	.sai
.volta:
	swap	d0
.sai:
	move.l	(sp)+, d1
.fim:
	rts

; Uma vez por quadro, depois da cena.
St_VibraQuadro:
	moveq	#0, d1
	move.b	(Sound_Index&$FFFFFF).l, d1	; o driver só lê e limpa no V-int
	or.b	(St_VibPede).l, d1		; pedido do próprio mod (e dos testes)
	clr.b	(St_VibPede).l
	cmp.b	(St_VibSom).l, d1
	beq.s	.semsom
	move.b	d1, (St_VibSom).l
	beq.s	.semsom
	lea	St_VibTab(pc), a0
.busca:
	move.b	(a0)+, d2
	beq.s	.semsom
	move.b	(a0)+, d3
	move.b	(a0)+, d4
	move.b	(a0)+, d5
	cmp.b	d2, d1
	bne.s	.busca
	moveq	#0, d0
	move.b	d3, d0
	lsl.w	#8, d0
	move.b	d4, d0
	swap	d0
	clr.w	d0
	move.b	d5, d0
	bsr.s	St_Vibrar
.semsom:
	; HP perdido na batalha: quanto maior o pedaço, mais forte; queda = longa. Um quadro em quatro: ninguém sente a diferença
	moveq	#3, d0
	and.w	(St_Tempo+2).l, d0
	beq.s	.olha
	rts
.olha:
	lea	(Current_Party_Slots).w, a0
	lea	(St_VibHP).l, a1
	moveq	#4, d7
.membro:
	moveq	#0, d1
	move.b	(a0)+, d1
	moveq	#0, d2
	cmpi.b	#$B, d1
	bcc.s	.guarda
	lsl.w	#7, d1
	lea	(Character_Stats).w, a2
	adda.w	d1, a2
	move.w	curr_hp(a2), d2
	bpl.s	.vivo
	moveq	#0, d2
.vivo:
	cmpi.w	#$14, (Game_Mode_Index).w
	bne.s	.guarda
	move.w	(a1), d3
	sub.w	d2, d3
	bls.s	.guarda				; não perdeu nada
	move.l	#$FFFF001E, d0			; caiu
	tst.w	d2
	beq.s	.manda
	mulu.w	#255, d3
	move.w	max_hp(a2), d4
	beq.s	.guarda
	divu.w	d4, d3
	bvs.s	.forte
	cmpi.w	#255-90, d3
	bls.s	.soma
.forte:
	move.w	#255-90, d3
.soma:
	addi.w	#90, d3
	moveq	#0, d0
	move.b	d3, d0
	lsl.w	#8, d0
	move.b	d3, d0
	swap	d0
	clr.w	d0
	lsr.w	#4, d3
	addq.w	#4, d3				; 9 a 19 quadros
	move.b	d3, d0
.manda:
	bsr.w	St_Vibrar
.guarda:
	move.w	d2, (a1)+
	dbf	d7, .membro
	rts

; som, motor forte, motor fraco, quadros
St_VibTab:
	dc.b	SFXID_Foi, $60, $90, 14
	dc.b	SFXID_Legeon, $E0, $FF, 50
	dc.b	SFXID_Megid, $FF, $FF, 60
	dc.b	SFXID_Phonon, $70, $C0, 24
	dc.b	SFXID_FireBreath, $90, $B0, 30
	dc.b	SFXID_Efess, $60, $C0, 24
	dc.b	SFXID_Zan, $50, $B0, 18
	dc.b	SFXID_Gra, $C0, $80, 30
	dc.b	SFXID_Vol, $90, $90, 24
	dc.b	SFXID_Tandle, $D0, $FF, 34
	dc.b	SFXID_Spark, $70, $E0, 20
	dc.b	SFXID_WarCry, $A0, $80, 30
	dc.b	SFXID_MoleAttack, $B0, $60, 20
	dc.b	SFXID_Fusion, $90, $FF, 40
	dc.b	SFXID_BlackWave, $D0, $B0, 50
	dc.b	SFXID_Lightning, $E0, $FF, 24
	dc.b	SFXID_Alarm, $00, $80, 20
	dc.b	SFXID_GraveOpening, $90, $50, 40
	dc.b	SFXID_Teleport, $30, $90, 40
	dc.b	SFXID_Telepipe, $30, $90, 40
	dc.b	SFXID_RidingElevator, $30, $50, 40
	dc.b	SFXID_ElevatorOpen, $40, $40, 14
	dc.b	SFXID_ChestOpened, $20, $70, 8
	dc.b	SFXID_DoorOpened, $50, $50, 10
	dc.b	SFXID_SpaceshipPropelled, $E0, $C0, 150
	dc.b	SFXID_PowerDown, $80, $60, 40
	dc.b	SFXID_BarrierBroken, $D0, $E0, 30
	dc.b	SFXID_AnotherGate, $80, $B0, 40
	dc.b	SFXID_IceBroken, $E0, $E0, 30
	dc.b	SFXID_FallingIntoHole, $B0, $70, 30
	dc.b	SFXID_Surprise, $30, $B0, 8
	dc.b	0
	even
