; Gerado por arte/ambientes.py. Não editar.
ST_AMBTAM = 74
St_AmbTab:
; 0 nada: névoa (cor.l, alfa, mistura, vx, vy, escala), clima (32 bytes de comando), luz.l, vento.w, faíscas.w
	dc.l	$0
	dc.w	0, 0, $0, $0, 256
	dc.l	0, 0, 0, 0, 0, 0, 0, 0
	dc.l	$0
	dc.w	0, 0
	dc.l	$605848
	dc.w	0, 0, 0, 0, 0, 0, 0, 0
; 1 areia: névoa (cor.l, alfa, mistura, vx, vy, escala), clima (32 bytes de comando), luz.l, vento.w, faíscas.w
	dc.l	$D8B070
	dc.w	70, 0, $18, $0, 256
	dc.b	9, 0, 0, 130, 5, 70
	dc.w	$1A4
	dc.l	0
	dc.w	0, 0
	dc.l	$E8C89001
	dc.w	0, 0, 38, 256
	dc.l	0
	dc.l	$0
	dc.w	70, 0
	dc.l	$605848
	dc.w	0, 0, 0, 0, 0, 0, 0, 0
; 2 poeira: névoa (cor.l, alfa, mistura, vx, vy, escala), clima (32 bytes de comando), luz.l, vento.w, faíscas.w
	dc.l	$0
	dc.w	0, 0, $0, $0, 256
	dc.b	9, 0, 0, 150, 3, 26
	dc.w	$5A
	dc.l	0
	dc.w	0, 0
	dc.l	$FFE8B001
	dc.w	0, 0, 69, 256
	dc.l	0
	dc.l	$0
	dc.w	0, 0
	dc.l	$605848
	dc.w	0, 0, 0, 0, 0, 0, 0, 0
; 3 nevasca: névoa (cor.l, alfa, mistura, vx, vy, escala), clima (32 bytes de comando), luz.l, vento.w, faíscas.w
	dc.l	$E0E8FF
	dc.w	90, 0, $22, $6, 256
	dc.b	9, 0, 0, 230, 2, 150
	dc.w	$208
	dc.l	0
	dc.w	0, 0
	dc.l	$FFFFFF01
	dc.w	0, 0, 100, 256
	dc.l	0
	dc.l	$0
	dc.w	190, 0
	dc.l	$605848
	dc.w	0, 0, 0, 0, 0, 0, 0, 0
; 4 neve: névoa (cor.l, alfa, mistura, vx, vy, escala), clima (32 bytes de comando), luz.l, vento.w, faíscas.w
	dc.l	$E0E8FF
	dc.w	40, 0, $8, $0, 256
	dc.b	9, 0, 0, 220, 2, 60
	dc.w	$78
	dc.l	0
	dc.w	0, 0
	dc.l	$FFFFFF01
	dc.w	0, 0, 131, 256
	dc.l	0
	dc.l	$0
	dc.w	60, 0
	dc.l	$605848
	dc.w	0, 0, 0, 0, 0, 0, 0, 0
; 5 caverna: névoa (cor.l, alfa, mistura, vx, vy, escala), clima (32 bytes de comando), luz.l, vento.w, faíscas.w
	dc.l	$8090B0
	dc.w	18, 0, $5, $0, 256
	dc.b	9, 0, 0, 110, 1, 5
	dc.w	$0
	dc.l	0
	dc.w	0, 0
	dc.l	$A0C0FF02
	dc.w	0, 0, 162, 256
	dc.l	0
	dc.l	$565672
	dc.w	0, 0
	dc.l	$BEBAA6
	dc.w	0, 0, 0, 0, 0, 0, 0, 0
; 6 brasas: névoa (cor.l, alfa, mistura, vx, vy, escala), clima (32 bytes de comando), luz.l, vento.w, faíscas.w
	dc.l	$602010
	dc.w	7, 0, $6, $3, 256
	dc.b	9, 0, 1, 230, 4, 26
	dc.w	$3C
	dc.l	0
	dc.w	0, 0
	dc.l	$FF904001
	dc.w	0, 0, 193, 256
	dc.l	0
	dc.l	$0
	dc.w	0, 0
	dc.l	$605848
	dc.w	0, 0, 0, 0, 0, 0, 0, 0
; 7 vapor: névoa (cor.l, alfa, mistura, vx, vy, escala), clima (32 bytes de comando), luz.l, vento.w, faíscas.w
	dc.l	$C0C8D0
	dc.w	16, 0, $6, $2, 256
	dc.b	9, 0, 0, 130, 7, 9
	dc.w	$3C
	dc.l	0
	dc.w	0, 0
	dc.l	$D8E0E802
	dc.w	0, 0, 224, 256
	dc.l	0
	dc.l	$0
	dc.w	0, 0
	dc.l	$605848
	dc.w	0, 0, 0, 0, 0, 0, 0, 0
; 8 motes: névoa (cor.l, alfa, mistura, vx, vy, escala), clima (32 bytes de comando), luz.l, vento.w, faíscas.w
	dc.l	$0
	dc.w	0, 0, $0, $0, 256
	dc.b	9, 0, 1, 200, 3, 34
	dc.w	$1E
	dc.l	0
	dc.w	0, 0
	dc.l	$A0E0FF01
	dc.w	0, 0, 255, 256
	dc.l	0
	dc.l	$0
	dc.w	0, 0
	dc.l	$605848
	dc.w	0, 0, 0, 0, 0, 0, 0, 0
; 9 maquina: névoa (cor.l, alfa, mistura, vx, vy, escala), clima (32 bytes de comando), luz.l, vento.w, faíscas.w
	dc.l	$A0B0C0
	dc.w	10, 0, $4, $0, 256
	dc.b	9, 0, 0, 100, 7, 4
	dc.w	$28
	dc.l	0
	dc.w	0, 0
	dc.l	$C8D8E802
	dc.w	0, 0, 286, 256
	dc.l	0
	dc.l	$0
	dc.w	0, 1
	dc.l	$605848
	dc.w	0, 0, 0, 0, 0, 0, 0, 0
; 10 bruma: névoa (cor.l, alfa, mistura, vx, vy, escala), clima (32 bytes de comando), luz.l, vento.w, faíscas.w
	dc.l	$D0E0F0
	dc.w	80, 0, $E, $0, 256
	dc.l	0, 0, 0, 0, 0, 0, 0, 0
	dc.l	$0
	dc.w	40, 0
	dc.l	$605848
	dc.w	0, 0, 0, 0, 0, 0, 0, 0
; 11 cinza: névoa (cor.l, alfa, mistura, vx, vy, escala), clima (32 bytes de comando), luz.l, vento.w, faíscas.w
	dc.l	$505058
	dc.w	76, 0, $8, $0, 256
	dc.b	9, 0, 0, 170, 6, 16
	dc.w	$0
	dc.l	0
	dc.w	0, 0
	dc.l	$B0A8A001
	dc.w	0, 0, 348, 256
	dc.l	0
	dc.l	$0
	dc.w	40, 0
	dc.l	$605848
	dc.w	0, 0, 0, 0, 0, 0, 0, 0
; 12 abismo: névoa (cor.l, alfa, mistura, vx, vy, escala), clima (32 bytes de comando), luz.l, vento.w, faíscas.w
	dc.l	$300048
	dc.w	18, 0, $5, $2, 384
	dc.b	9, 0, 1, 200, 6, 30
	dc.w	$0
	dc.l	0
	dc.w	0, 0
	dc.l	$C080FF01
	dc.w	0, 0, 379, 256
	dc.l	0
	dc.l	$0
	dc.w	0, 0
	dc.l	$605848
	dc.w	0, 0, 0, 0, 0, 0, 0, 0
; 13 vale: névoa (cor.l, alfa, mistura, vx, vy, escala), clima (32 bytes de comando), luz.l, vento.w, faíscas.w
	dc.l	$D8E0F0
	dc.w	140, 0, $A, $0, 256
	dc.l	0, 0, 0, 0, 0, 0, 0, 0
	dc.l	$0
	dc.w	30, 0
	dc.l	$605848
	dc.w	0, 0, 0, 0, 0, 0, 0, 0
; 14 incenso: névoa (cor.l, alfa, mistura, vx, vy, escala), clima (32 bytes de comando), luz.l, vento.w, faíscas.w
	dc.l	$FFE0B0
	dc.w	10, 0, $3, $0, 256
	dc.b	9, 0, 1, 180, 3, 16
	dc.w	$14
	dc.l	0
	dc.w	0, 0
	dc.l	$FFD89001
	dc.w	0, 0, 441, 256
	dc.l	0
	dc.l	$0
	dc.w	0, 0
	dc.l	$605848
	dc.w	0, 0, 0, 0, 0, 0, 0, 0
; 15 esporos: névoa (cor.l, alfa, mistura, vx, vy, escala), clima (32 bytes de comando), luz.l, vento.w, faíscas.w
	dc.l	$90A060
	dc.w	7, 0, $4, $0, 256
	dc.b	9, 0, 1, 170, 3, 40
	dc.w	$28
	dc.l	0
	dc.w	0, 0
	dc.l	$C8FF9001
	dc.w	0, 0, 472, 256
	dc.l	0
	dc.l	$0
	dc.w	0, 0
	dc.l	$605848
	dc.w	0, 0, 0, 0, 0, 0, 0, 0
; 16 bar: névoa (cor.l, alfa, mistura, vx, vy, escala), clima (32 bytes de comando), luz.l, vento.w, faíscas.w
	dc.l	$C0B8B0
	dc.w	14, 0, $4, $0, 256
	dc.l	0, 0, 0, 0, 0, 0, 0, 0
	dc.l	$0
	dc.w	0, 0
	dc.l	$605848
	dc.w	0, 0, 0, 0, 0, 0, 0, 0
; 17 nuvens: névoa (cor.l, alfa, mistura, vx, vy, escala), clima (32 bytes de comando), luz.l, vento.w, faíscas.w
	dc.l	$10
	dc.w	28, 0, $E, $3, 640
	dc.b	9, 0, 0, 120, 3, 14
	dc.w	$C8
	dc.l	0
	dc.w	0, 0
	dc.l	$FFF0C801
	dc.w	0, 0, 534, 256
	dc.l	0
	dc.l	$0
	dc.w	30, 0
	dc.l	$605848
	dc.w	0, 0, 0, 0, 0, 0, 0, 0
; 18 enferma: névoa (cor.l, alfa, mistura, vx, vy, escala), clima (32 bytes de comando), luz.l, vento.w, faíscas.w
	dc.l	$909098
	dc.w	110, 0, $8, $0, 256
	dc.b	9, 0, 0, 200, 2, 60
	dc.w	$78
	dc.l	0
	dc.w	0, 0
	dc.l	$FFFFFF01
	dc.w	0, 0, 565, 256
	dc.l	0
	dc.l	$0
	dc.w	60, 0
	dc.l	$605848
	dc.w	0, 0, 0, 0, 0, 0, 0, 0
; 19 terremoto: névoa (cor.l, alfa, mistura, vx, vy, escala), clima (32 bytes de comando), luz.l, vento.w, faíscas.w
	dc.l	$0
	dc.w	0, 0, $0, $0, 256
	dc.b	9, 0, 0, 160, 3, 30
	dc.w	$3C
	dc.l	0
	dc.w	0, 0
	dc.l	$E0C09001
	dc.w	0, 0, 596, 256
	dc.l	0
	dc.l	$0
	dc.w	0, 0
	dc.l	$605848
	dc.w	0, 0, 0, 0, 0, 0, 0, 0
; 20 gruta: névoa (cor.l, alfa, mistura, vx, vy, escala), clima (32 bytes de comando), luz.l, vento.w, faíscas.w
	dc.l	$B0C0D8
	dc.w	26, 0, $A, $0, 256
	dc.b	9, 0, 0, 110, 1, 5
	dc.w	$0
	dc.l	0
	dc.w	0, 0
	dc.l	$A0C0FF02
	dc.w	0, 0, 627, 256
	dc.l	0
	dc.l	$565672
	dc.w	20, 0
	dc.l	$BEBAA6
	dc.w	0, 0, 0, 0, 0, 0, 0, 0
St_AmbMapas:
	dc.b	17, 4, 8, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	dc.b	2, 14, 14, 14, 14, 5, 5, 5, 0, 0, 0, 0, 0, 2, 11, 0
	dc.b	0, 0, 0, 0, 16, 0, 0, 0, 0, 0, 2, 5, 5, 0, 0, 0
	dc.b	0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0
	dc.b	11, 2, 0, 0, 0, 0, 0, 5, 5, 5, 5, 2, 0, 0, 0, 0
	dc.b	0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	dc.b	0, 0, 0, 0, 0, 0, 0, 0, 2, 14, 16, 0, 0, 0, 0, 0
	dc.b	0, 0, 0, 19, 0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0
	dc.b	0, 5, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 2, 2, 2, 2
	dc.b	2, 2, 5, 5, 5, 5, 5, 5, 5, 1, 8, 5, 5, 5, 5, 5
	dc.b	5, 5, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 15, 9, 9
	dc.b	9, 9, 9, 9, 9, 9, 9, 7, 7, 7, 9, 9, 9, 9, 9, 7
	dc.b	7, 7, 7, 7, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9, 9
	dc.b	9, 9, 9, 9, 7, 9, 9, 9, 1, 1, 1, 1, 0, 0, 0, 0
	dc.b	2, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 5, 5, 0, 0
	dc.b	8, 8, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 6, 6, 6, 0
	dc.b	12, 12, 12, 12, 12, 12, 12, 12, 12, 0, 0, 0, 0, 0, 0, 0
	dc.b	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	dc.b	4, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 18, 0, 0
	dc.b	0, 0, 0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0
	dc.b	0, 0, 0, 14, 4, 0, 0, 0, 0, 0, 0, 0, 14, 4, 4, 4
	dc.b	0, 0, 0, 0, 0, 0, 0, 0, 20, 20, 20, 20, 20, 5, 5, 7
	dc.b	4, 14, 14, 14, 14, 14, 4, 14, 14, 14, 14, 14, 14, 4, 8, 8
	dc.b	6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6
	dc.b	6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 6, 0, 0, 9, 0
	dc.b	9, 9, 9, 9, 9, 9, 9, 9, 9, 15, 15, 15, 15, 15, 15, 15
	dc.b	0, 0
	even
St_AmbFundos:
	dc.b	1, 10, 2, 10, 4, 3, 9, 9, 9, 9, 7, 9, 9, 2, 2, 6, 15, 5, 6, 5, 10, 8, 2, 4, 8, 8, 6, 12, 8, 5, 15, 12
	even
St_PoCores:
	dc.l	$0, $FFF6DC00, $FFF2D000, $FFFFFF00, $FFFFFF00, $A8A09400, $C8A89800, $0, $0, $0, $0, $D0CCC800, $0, $F4F4F400, $0, $E0E8C000, $FFF6DC00, $FFF6DC00, $F4F4FC00, $FFF0D800, $A8A8B400
St_ReCores:
	dc.l	$0, $0, $FFF0C830, $0, $0, $0, $0, $0, $C0F0FF30, $0, $0, $0, $0, $FFF4E040, $FFE4B030, $0, $FFE0B838, $0, $0, $0, $0
