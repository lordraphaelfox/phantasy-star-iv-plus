; Gerado por arte/golpes.py. Elemento de cada golpe e moldes de partículas.
Gp_TecnicaN	= 41
Gp_Tecnica:
	dc.b	0,1,1,1,2,2,2,3,3,3,4,4,4,5,5,5,7,8,8,8,11,11,11,11
	dc.b	6,6,6,6,6,6,12,12,12,12,6,6,6,6,12,0,0
Gp_HabilidadeN	= 52
Gp_Habilidade:
	dc.b	0,9,7,9,1,10,4,8,4,9,4,3,7,7,10,3,9,10,10,11,10,9,8,3
	dc.b	8,7,8,7,12,12,8,5,3,9,9,3,11,8,12,12,12,12,6,6,6,6,12,12
	dc.b	9,1,4,3
Gp_ComboN	= 15
Gp_Combo:
	dc.b	0,7,1,2,3,7,4,7,10,8,5,3,7,8,10
Gp_InimigoN	= 113
Gp_Inimigo:
	dc.b	0,0,1,10,10,3,0,0,9,10,9,3,0,0,10,1,0,11,0,0,0,10,7,0
	dc.b	10,10,11,0,10,12,3,9,10,1,7,4,11,11,12,12,11,11,11,9,4,12,2,8
	dc.b	5,5,5,11,0,4,7,5,5,2,0,0,9,9,6,2,2,0,7,9,1,6,6,4
	dc.b	1,6,7,8,8,11,8,4,11,8,3,8,8,7,7,11,3,9,1,11,3,3,7,3
	dc.b	8,8,12,10,8,3,10,0,0,12,4,12,8,8,8,12,8
Gp_Maquinas:
	dc.b	2,3,4,6,7,8,17,18,19,20,21,24,25,26,27,28,29,44,45,46,47,48,49,50
	dc.b	51,52,53,54,55,255
; contínuo, contínuo 2, impacto, impacto 2 (molde, 255 = nada)
Gp_Efeitos:
	dc.b	255,255,255,255,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20
	dc.b	21,22,255,255,23,24,25,26,27,28,29,30,255,255,31,255,255,255,32,33,34,35,255,255
	dc.b	36,37,255,255
	even
Gp_Cores:
	dc.l	$00FFE8B8
	dc.l	$00FF9030
	dc.l	$0090D8FF
	dc.l	$00C0C8FF
	dc.l	$00A0FFB0
	dc.l	$00E0B060
	dc.l	$0090FFB0
	dc.l	$00FFF4C0
	dc.l	$00B060FF
	dc.l	$00E8F0FF
	dc.l	$00FFC060
	dc.l	$00A0D040
	dc.l	$0080C8FF
GP_CONJ	= 0
GP_MORTE	= 38
GP_CINZA	= 39
GP_MAQF	= 40
GP_MAQA	= 41
GP_PANC	= 42
GP_SALTO	= 43
GP_RUNE	= 44
GP_PEDRA	= 45
GP_PEDRI	= 46
GP_PED	= 47
GP_PED2	= 48
Gp_Moldes:
; 0 conjuração
	dc.b	$1A,0,1,200
	dc.w	0,0
	dc.b	20,16
	dc.w	0,26
	dc.b	14,4
	dc.l	$FFFFFF01
	dc.w	34,150,$C000,$3000,0,0
; 1 brasas
	dc.b	$1A,0,1,230
	dc.w	0,14
	dc.b	20,10
	dc.w	0,40
	dc.b	30,1
	dc.l	$FF781802
	dc.w	44,420,$C000,$2800,-260,0
; 2 fumaça
	dc.b	$1A,0,0,80
	dc.w	0,0
	dc.b	16,6
	dc.w	0,40
	dc.b	7,5
	dc.l	$38282005
	dc.w	56,150,$C000,$2000,-160,0
; 3 labareda
	dc.b	$1A,0,1,230
	dc.w	0,0
	dc.b	10,10
	dc.w	0,0
	dc.b	26,1
	dc.l	$FF902802
	dc.w	34,560,$C000,$B000,-420,0
; 4 faíscas de fogo
	dc.b	$1A,0,1,230
	dc.w	0,0
	dc.b	0,0
	dc.w	0,0
	dc.b	12,6
	dc.l	$FFB04002
	dc.w	26,760,$C000,$FFFF,700,0
; 5 cristais
	dc.b	$1A,0,1,230
	dc.w	0,0
	dc.b	22,18
	dc.w	0,36
	dc.b	18,2
	dc.l	$70C0FF03
	dc.w	50,200,$C000,$9000,240,0
; 6 bruma fria
	dc.b	$1A,0,0,120
	dc.w	0,18
	dc.b	30,5
	dc.w	0,36
	dc.b	16,5
	dc.l	$A8D0F808
	dc.w	64,120,$0,$FFFF,-30,0
; 7 estilhaços
	dc.b	$1A,0,1,230
	dc.w	0,0
	dc.b	8,10
	dc.w	0,0
	dc.b	18,2
	dc.l	$B8E8FF03
	dc.w	36,600,$C000,$FFFF,1100,0
; 8 pó de gelo
	dc.b	$1A,0,1,230
	dc.w	0,0
	dc.b	26,24
	dc.w	0,16
	dc.b	9,9
	dc.l	$D0F0FF04
	dc.w	40,200,$C000,$FFFF,0,0
; 9 arcos
	dc.b	$1A,0,1,230
	dc.w	0,0
	dc.b	22,22
	dc.w	0,36
	dc.b	7,7
	dc.l	$80A0FF03
	dc.w	12,260,$C000,$FFFF,0,0
; 10 fagulhas
	dc.b	$1A,0,1,230
	dc.w	0,0
	dc.b	12,12
	dc.w	0,30
	dc.b	12,6
	dc.l	$C0D8FF02
	dc.w	24,620,$C000,$FFFF,1300,0
; 11 descarga
	dc.b	$1A,0,1,230
	dc.w	0,0
	dc.b	8,8
	dc.w	0,0
	dc.b	10,7
	dc.l	$A0B8FF05
	dc.w	16,700,$C000,$FFFF,0,0
; 12 estalo
	dc.b	$1A,0,1,230
	dc.w	0,0
	dc.b	0,0
	dc.w	0,0
	dc.b	22,6
	dc.l	$E8F0FF03
	dc.w	24,940,$C000,$FFFF,900,0
; 13 folhas
	dc.b	$1A,0,0,230
	dc.w	0,0
	dc.b	40,22
	dc.w	0,40
	dc.b	16,3
	dc.l	$70C05002
	dc.w	54,620,$F000,$4000,120,0
; 14 sopro
	dc.b	$1A,0,1,110
	dc.w	0,0
	dc.b	48,26
	dc.w	0,40
	dc.b	12,6
	dc.l	$C8F0D804
	dc.w	26,1000,$F800,$1000,0,0
; 15 rajada de folhas
	dc.b	$1A,0,0,230
	dc.w	0,0
	dc.b	8,10
	dc.w	0,0
	dc.b	16,3
	dc.l	$90D86802
	dc.w	44,700,$C000,$FFFF,200,0
; 16 corte de ar
	dc.b	$1A,0,1,230
	dc.w	0,0
	dc.b	0,0
	dc.w	0,0
	dc.b	14,6
	dc.l	$E0FFE803
	dc.w	18,1100,$0,$3000,0,0
; 17 poeira do chão
	dc.b	$1A,0,0,170
	dc.w	0,22
	dc.b	44,3
	dc.w	0,50
	dc.b	20,5
	dc.l	$C8A87807
	dc.w	56,260,$C000,$6000,-40,0
; 18 pedras soltas
	dc.b	$1A,0,0,230
	dc.w	0,22
	dc.b	34,4
	dc.w	0,44
	dc.b	18,8
	dc.l	$E0B88003
	dc.w	54,360,$C000,$2000,-500,0
; 19 lascas
	dc.b	$1A,0,0,230
	dc.w	0,0
	dc.b	10,8
	dc.w	0,0
	dc.b	20,8
	dc.l	$C8A87803
	dc.w	44,680,$C000,$9000,2200,0
; 20 poeirão
	dc.b	$1A,0,0,120
	dc.w	0,16
	dc.b	14,4
	dc.w	0,0
	dc.b	12,5
	dc.l	$B0987008
	dc.w	42,420,$C000,$8000,0,0
; 21 motes de cura
	dc.b	$1A,0,1,230
	dc.w	0,0
	dc.b	22,14
	dc.w	0,62
	dc.b	26,4
	dc.l	$50FF9002
	dc.w	56,330,$C000,$1400,-200,0
; 22 brilho de cura
	dc.b	$1A,0,1,230
	dc.w	0,0
	dc.b	22,22
	dc.w	0,54
	dc.b	8,9
	dc.l	$D0FFD805
	dc.w	36,90,$C000,$FFFF,0,0
; 23 motes de luz
	dc.b	$1A,0,1,230
	dc.w	0,0
	dc.b	26,22
	dc.w	0,40
	dc.b	18,4
	dc.l	$FFE89002
	dc.w	46,260,$C000,$FFFF,-160,0
; 24 centelhas
	dc.b	$1A,0,1,230
	dc.w	0,0
	dc.b	28,26
	dc.w	0,40
	dc.b	10,9
	dc.l	$FFF8D006
	dc.w	30,160,$C000,$FFFF,0,0
; 25 explosão de luz
	dc.b	$1A,0,1,230
	dc.w	0,0
	dc.b	6,6
	dc.w	0,0
	dc.b	20,4
	dc.l	$FFF0B002
	dc.w	32,760,$C000,$FFFF,0,0
; 26 raios de luz
	dc.b	$1A,0,1,230
	dc.w	0,0
	dc.b	0,0
	dc.w	0,0
	dc.b	18,6
	dc.l	$FFFFE005
	dc.w	20,1100,$C000,$FFFF,0,0
; 27 trevas
	dc.b	$1A,0,0,190
	dc.w	0,12
	dc.b	26,12
	dc.w	0,50
	dc.b	20,5
	dc.l	$30105006
	dc.w	54,180,$C000,$5000,-160,0
; 28 almas
	dc.b	$1A,0,1,230
	dc.w	0,12
	dc.b	24,12
	dc.w	0,44
	dc.b	20,4
	dc.l	$A050FF02
	dc.w	54,230,$C000,$3000,-260,0
; 29 ruptura
	dc.b	$1A,0,1,230
	dc.w	0,0
	dc.b	0,0
	dc.w	0,0
	dc.b	18,4
	dc.l	$C070FF02
	dc.w	34,620,$C000,$FFFF,0,0
; 30 cinza negra
	dc.b	$1A,0,0,230
	dc.w	0,0
	dc.b	0,0
	dc.w	0,0
	dc.b	16,8
	dc.l	$28183802
	dc.w	40,520,$C000,$FFFF,500,0
; 31 faíscas de lâmina
	dc.b	$1A,0,1,230
	dc.w	0,0
	dc.b	0,0
	dc.w	0,0
	dc.b	14,6
	dc.l	$FFE8C003
	dc.w	22,1000,$E800,$5000,1500,0
; 32 estouro
	dc.b	$1A,0,1,230
	dc.w	0,0
	dc.b	6,6
	dc.w	0,0
	dc.b	18,1
	dc.l	$FFA04002
	dc.w	30,640,$C000,$FFFF,-200,0
; 33 fumaça do tiro
	dc.b	$1A,0,0,120
	dc.w	0,0
	dc.b	8,8
	dc.w	0,0
	dc.b	8,5
	dc.l	$48444006
	dc.w	44,260,$C000,$FFFF,-200,0
; 34 gás
	dc.b	$1A,0,0,130
	dc.w	0,0
	dc.b	28,14
	dc.w	0,50
	dc.b	18,5
	dc.l	$90C03808
	dc.w	66,120,$C000,$FFFF,-60,0
; 35 bolhas
	dc.b	$1A,0,1,230
	dc.w	0,10
	dc.b	24,14
	dc.w	0,44
	dc.b	14,4
	dc.l	$A8E04001
	dc.w	54,160,$C000,$3000,-120,0
; 36 motes de apoio
	dc.b	$1A,0,1,230
	dc.w	0,0
	dc.b	22,12
	dc.w	0,56
	dc.b	24,4
	dc.l	$50A0FF02
	dc.w	52,340,$C000,$1000,-160,0
; 37 centelha de apoio
	dc.b	$1A,0,1,230
	dc.w	0,0
	dc.b	22,22
	dc.w	0,44
	dc.b	7,9
	dc.l	$C8E8FF05
	dc.w	34,80,$C000,$FFFF,0,0
; 38 poeira da queda
	dc.b	$1A,0,0,190
	dc.w	0,16
	dc.b	26,6
	dc.w	0,26
	dc.b	26,5
	dc.l	$D0C4B408
	dc.w	50,360,$0,$FFFF,-120,0
; 39 desfaz em cinza
	dc.b	$1A,0,0,210
	dc.w	0,0
	dc.b	22,22
	dc.w	0,30
	dc.b	46,4
	dc.l	$A890FF01
	dc.w	56,300,$C000,$5000,-420,0
; 40 faíscas de máquina
	dc.b	$1A,0,1,230
	dc.w	0,0
	dc.b	0,0
	dc.w	0,0
	dc.b	14,6
	dc.l	$A8D8FF02
	dc.w	30,700,$C000,$FFFF,1900,0
; 41 curto-circuito
	dc.b	$1A,0,1,230
	dc.w	0,0
	dc.b	16,18
	dc.w	0,26
	dc.b	4,7
	dc.l	$70B0FF03
	dc.w	14,260,$C000,$FFFF,0,0
; 42 poeira da pancada
	dc.b	$1A,0,0,100
	dc.w	0,0
	dc.b	6,6
	dc.w	0,0
	dc.b	8,5
	dc.l	$B8A89004
	dc.w	26,360,$C000,$FFFF,0,0
; 43 poeira do salto
	dc.b	$1A,0,0,95
	dc.w	0,0
	dc.b	8,1
	dc.w	0,0
	dc.b	8,5
	dc.l	$A89C8803
	dc.w	24,300,$0,$FFFF,0,0
; 44 clarão do Rune
	dc.b	$1A,0,1,230
	dc.w	0,0
	dc.b	12,22
	dc.w	0,0
	dc.b	12,9
	dc.l	$B0E8FF05
	dc.w	26,260,$C000,$FFFF,0,0
; 45 pedras no ar
	dc.b	$1A,0,0,230
	dc.w	0,0
	dc.b	200,30
	dc.w	0,65535
	dc.b	12,8
	dc.l	$8C847803
	dc.w	190,46,$C000,$800,-20,0
; 46 pedrinhas no ar
	dc.b	$1A,0,0,200
	dc.w	0,0
	dc.b	200,40
	dc.w	0,65535
	dc.b	26,8
	dc.l	$605A5401
	dc.w	240,36,$C000,$1000,-12,0
; 47 lascas do inimigo
	dc.b	$1A,0,0,230
	dc.w	0,0
	dc.b	9,12
	dc.w	0,0
	dc.b	7,8
	dc.l	$C8B8A001
	dc.w	34,560,$C000,$9000,1900,0
; 48 pedaços do inimigo
	dc.b	$1A,0,0,230
	dc.w	0,0
	dc.b	7,9
	dc.w	0,0
	dc.b	3,8
	dc.l	$C8B8A002
	dc.w	42,460,$C000,$7000,1700,0
