; Phantasy Star IV Plus: RAM do mod. Única lista; ninguém declara RAM do mod em outro lugar.
; $FFFF3200-$FFFF34FF: buraco do antigo buffer de diálogo comprimido (a base usa diálogo solto na ROM). O jogo não o
; cita e não escreveu nele em 28 batalhas de evento e 3 passeios (testes/medir_ram.py). Zerado no boot.
Plus_RAM       = ramaddr($FFFF3200)
PlusWide_RAM   = Plus_RAM		; $30: núcleo, margem, espera do VBlank
PlusOpc_RAM    = Plus_RAM+$30		; $50: opções e idioma
PlusCampo_RAM  = Plus_RAM+$80		; $80: save automático, campo, mapa, diário
PlusBat_RAM    = Plus_RAM+$100		; $100: interface de batalha, combos, repetir, tentar de novo
PlusZoom_RAM   = Plus_RAM+$200		; $C0: Strike Zoom e efeitos
PlusRes_RAM    = Plus_RAM+$2C0		; $40: reserva
Plus_RAM_Fim   = Plus_RAM+$300

; Opções (cópia de trabalho; a gravada fica na SRAM). Dona: frente "opcoes". Todos leem, só ela escreve.
Opc_Idioma     = PlusOpc_RAM+0		; byte: 0 = English, 1 = Português, 2 = Español
Opc_Controle   = PlusOpc_RAM+1		; byte: 0 = Xbox (6 botões com os nomes dele), 1 = MD3, 2 = MD6. Era 0 = 6 botões: save antigo vira Xbox
Opc_XP         = PlusOpc_RAM+2		; byte: deslocamento, 0 = 1x, 1 = 2x, 2 = 4x
Opc_Dinheiro   = PlusOpc_RAM+3		; byte: idem
Opc_Batalhas   = PlusOpc_RAM+4		; byte: 0 = normal, 1 = metade, 2 = nenhuma
Opc_Andar      = PlusOpc_RAM+5		; byte: 1 = rápido (segurar = lento), 0 = original
Opc_Autosave   = PlusOpc_RAM+6		; byte: 1 = ligado
Opc_Zoom       = PlusOpc_RAM+7		; byte: 1 = Strike Zoom
Opc_Efeitos    = PlusOpc_RAM+8		; byte: 0 = nenhum, 1 = sutis, 2 = fortes
Opc_Claroes    = PlusOpc_RAM+9		; byte: 0 = suaves, 1 = originais
Opc_HP         = PlusOpc_RAM+10	; byte: 1 = HP sempre cheio
Opc_TP         = PlusOpc_RAM+11	; byte: 1 = TP sempre cheio
Opc_Inimigo1   = PlusOpc_RAM+12	; byte: 1 = inimigos com 1 de HP
Opc_Rico       = PlusOpc_RAM+13	; byte: 1 = dinheiro no máximo
Opc_Eficacia   = PlusOpc_RAM+14	; byte: 1 = mostra a eficácia
Opc_Agua       = PlusOpc_RAM+15	; byte: 1 = água animada
Opc_Diagonal   = PlusOpc_RAM+16	; byte: 1 = anda na diagonal
Opc_Transicao  = PlusOpc_RAM+17	; byte: transição de batalha: 0 = original, 1 estilhaço, 2 cortes, 3 redemoinho, 4 rajada
Opc_Clima      = PlusOpc_RAM+18	; byte: 1 = névoa, clima e luz dos lugares
Opc_Vibra      = PlusOpc_RAM+19	; byte: 1 = vibração
Opc_Som        = PlusOpc_RAM+20	; byte: 0 = original, 1 = chip limpo, 2 = remasterizado
Opc_Gritos     = PlusOpc_RAM+21	; byte: 1 = gritos de batalha
Opc_Ambiente   = PlusOpc_RAM+22	; byte: 1 = sons de ambiente
Opc_Planeta    = PlusOpc_RAM+23	; byte: 1 = mergulho no planeta ao carregar
Opc_Cor        = PlusOpc_RAM+24	; byte: 0 = originais, 1 = vivas, 2 = muito vivas
Opc_ItemTP     = PlusOpc_RAM+25	; byte: 1 = item de cura tambem devolve TP (v0.14)
Opc_TPRegen    = PlusOpc_RAM+26	; byte: TP por casa andada: 0 = desligado, 1 = 1%, 2 = 2%, 3 = 5%
Opc_N          = 27
Plus_Pad6_Seg  = PlusOpc_RAM+$20	; byte: X Y Z MODE segurados (bits 2, 1, 0, 3 como no console)
Plus_Pad6_Novo = PlusOpc_RAM+$21	; byte: idem, apertados agora
Plus_Pad6_Tem  = PlusOpc_RAM+$22	; byte: 1 = controle de 6 botões presente

Plus_Margem    = PlusWide_RAM+0	; word: 0 no núcleo normal, 40 no Wide
