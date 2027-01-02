; Núcleo Steve: registradores e RAM extra ($800000, 1 MB, zerada ao ligar e no reset). Única lista.
STEVE		= $9F0000
SV_CTRL		= STEVE+$08
SV_LARG		= STEVE+$0A
SV_LARGMAX	= STEVE+$0C
SV_MARGEM	= STEVE+$0E
SV_LISTA	= STEVE+$10
SV_N		= STEVE+$14
SV_ENTREGA	= STEVE+$16
SV_SORTE	= STEVE+$1C
SV_PAD		= STEVE+$80
SV_VIBRA	= STEVE+$C0
SV_SOM		= STEVE+$100
SV_VOZ		= STEVE+$200
SV_AMB		= STEVE+$380

St_Lista0	= $810000		; 2 listas de até 512 comandos
St_Lista1	= $814000
St_RAM		= $802000
St_ListaV	= $803000		; lista montada no V-int (carga da batalha)
St_Tempo	= St_RAM+0		; long: quadros do jogo (listas montadas)
St_Qual		= St_RAM+4		; byte: lista em montagem
St_Pronta	= St_RAM+5		; byte: há lista para entregar no próximo V-int
St_N		= St_RAM+6		; word: comandos dela
St_Desliga	= PlusRes_RAM+0		; byte (testes): 1 = sem lista, a tela do VDP; 2 = lista ligada, sem os números, o letreiro e os cartões da batalha (caixas.asm)

; transição para a batalha
St_Tr		= St_RAM+$10		; byte: 0 nada, 1 fotografa o mapa, 2 carregando, 3 abrindo sobre a batalha
St_TrTipo	= St_RAM+$11		; byte: 1 estilhaço, 2 cortes, 3 redemoinho, 4 rajada
St_TrSerie	= St_RAM+$12		; word: número da foto
St_TrP		= St_RAM+$14		; word (e a fração na seguinte): progresso, 0-256
St_TrVel	= St_RAM+$18		; word: passo, em 1/256

; batalha
St_ZAlvo	= St_RAM+$22		; word: 0 ou 256: congelado no impacto
St_Ab		= St_RAM+$26		; word: 256 = abertura em close, à espera da transição
St_Treme	= St_RAM+$28		; word: tremor, 1/16 de pixel
St_Escuro	= St_RAM+$2A		; word: fundo escurecido durante técnica, 0-256
St_EscAlvo	= St_RAM+$2C		; word
St_Clarao	= St_RAM+$38		; word: clarão do crítico, 0-255
St_Bat		= St_RAM+$3A		; byte: a batalha já começou para os efeitos
St_BatP		= St_RAM+$3B		; byte
St_RotAnt	= St_RAM+$40		; 9 bytes: rotina de cada lutador no quadro anterior
St_FaiN		= 6
St_Fai		= St_RAM+$50		; St_FaiN x 8: idade.w, x.w, y.w, tipo.b, semente.b (idade 0 = livre)
St_Tab		= $804000		; 2048 bytes: classe de cada tile (bit 0 água, bit 1 copa)

; mapa e ambiente
St_Amb		= St_RAM+$A0		; long: ambiente em uso (St_AmbTab)
St_CamX		= St_RAM+$A4		; word: câmera da imagem, px
St_CamY		= St_RAM+$A6		; word
St_Forca	= St_RAM+$A8		; word: força dos efeitos agora (0-256: acompanha o escurecer da tela; opção Forte passa disso)
St_MapaCls	= St_RAM+$AA		; word: mapa + 1 cujos tiles estão em St_Tab
St_TemCls	= St_RAM+$AC		; byte: classes que existem no mapa
St_NevY0	= St_RAM+$AE		; 2 words: linhas da névoa
St_SomAnt	= St_RAM+$B2		; byte: Opc_Som em vigor + 1
St_VentoAnt	= St_RAM+$B4		; word: vento pedido
St_NMax		= PlusRes_RAM+8		; word (testes): a maior lista, em comandos; cabem 512
St_GritoN	= PlusRes_RAM+2		; word: gritos dados (testes)
St_GritoQ	= PlusRes_RAM+4		; word: último

; câmera da batalha (camera.asm). Molas: posição.l e velocidade.l, em 1/256
St_MPan		= St_RAM+$C0		; quanto o grupo desliza
St_MZoom	= St_RAM+$C8		; aproximação: 256 = 1/256 de escala
St_MFoco	= St_RAM+$D0		; x para onde a câmera olha, a partir do centro
St_MAb		= St_RAM+$D8		; close da abertura
St_MLuz		= St_RAM+$E0		; força da luz do efeito, 0-255
St_CamB		= St_RAM+$F0		; uma por camada: deslocamento x.w, y.w (1/16 px), escala.w (8.8). Fundo
St_CamE		= St_RAM+$F6		; inimigos
St_CamP		= St_RAM+$FC		; grupo
St_CamS		= St_RAM+$102		; sprites: golpes e efeitos
St_LuzX		= St_RAM+$108		; word: centro dos sprites na tela, px
St_LuzY		= St_RAM+$10A		; word
St_LuzCor	= St_RAM+$10C		; long: 00RRGGBB
St_LuzN		= St_RAM+$110		; word: sprites no quadro
St_Impacto	= St_RAM+$112		; word: luz do impacto, 0-255
St_ImpX		= St_RAM+$114		; word
St_ImpY		= St_RAM+$116		; word
St_ImpCam	= St_RAM+$118		; byte: 1 = no grupo
St_Age		= St_RAM+$11C		; byte: 0 parado, 1 grupo ataca, 2 técnica ou item, 3 inimigo
St_MHer		= St_RAM+$120		; 5 molas: o jogo muda o herói de coluna de um quadro para o outro; a tela o leva andando
St_HerAnt	= St_RAM+$148		; 5 words: x de cada herói no quadro anterior
St_HerAnda	= St_RAM+$152		; byte: algum herói a caminho
St_CamFim	= St_RAM+$154
; mergulho no planeta (planeta.asm) e campo novo: $806800-$806FFF
St_PlQuer	= PlusRes_RAM+$20		; byte: o próximo mapa abre com o mergulho
St_PlOn		= PlusRes_RAM+$21		; byte: mergulhando
St_PlMundo	= $806802		; word: 0-2
St_PlX		= $806804		; word: destino no mapa do mundo, px
St_PlY		= $806806		; word
St_PlQ		= $806808		; word: quadro do mergulho
St_PlSome	= $80680A		; word: quanto já se dissolveu no jogo, 0-256
St_VibHP	= $80680C		; 5 words: HP do grupo no quadro anterior
St_VibPede	= PlusRes_RAM+$22	; byte: som a sentir, sem tocar
St_VibSom	= $806816		; byte: último som visto
St_LzLista	= $806818		; long: luzes do mapa (St_LzMapas), 0 = nenhuma
St_LzCx		= $80681C		; 4 words: câmera e tamanho do plano em exame
St_PoX		= $806824		; 2 words: onde saiu a última poeira
St_PoY		= $806826
St_PoVez	= $806828		; word
St_LzTab	= $806840		; 2 x 256 bytes: luz de cada bloco, planos A e B
St_PoN		= 10
St_PoTab	= $806A40		; St_PoN x 8: idade.w, x.w, y.w
St_SomTab	= $806A90		; long: tabela de som em vigor
St_SomPtr	= $806A94		; long: próximo registro a repor
St_MOmb		= $806AA0		; mola: câmera do ombro, 256 = toda
St_MTranco	= $806AA8		; mola: empurrão do impacto
St_MOmbX	= $806AB0		; mola: deslocamento dos inimigos, 1/256 px
St_OmbAlvo	= $806AB8		; word: x do inimigo escolhido, a partir do centro
St_OmbEsc	= $806ABA		; word: escala dos inimigos
St_OmbX		= $806ABC		; word: coluna de quem atira, px
St_Atira	= $806ABE		; byte: <> 0 quem age ataca com arma de tiro
St_Todos	= $806ABF		; byte: <> 0 o alvo são todos
St_OmbCasa	= $806AC0		; byte: 0-4
St_ZMax		= $806AC2		; word: até onde a câmera pode aproximar sem cortar o inimigo; 0 = medir
St_MPanE	= $806AC4		; mola: quanto os inimigos andam ao contrário do grupo
St_Segura	= $806ACC		; byte: ninguém do grupo sai do lugar nesta ação; quem anda é a câmera
St_HerMasc	= $806ACD		; byte: casas que o jogo desenhou noutra coluna e a tela mantém no lugar
St_MSeg		= $806AD0		; mola: quanto o grupo está alinhado com o inimigo, 0-256
St_MSegE	= $806AD8		; molas: x do inimigo e da casa do herói, a partir do centro
St_MSegH	= $806AE0
St_SegPar	= $806AE8		; byte: há par para alinhar neste quadro
St_SoMasc	= $806AE9		; byte: casa de quem o inimigo golpeia neste quadro: só ele aparece, onde o jogo o pôs; ninguém anda
St_SoUlt	= $806AEA		; byte: a última
St_SoT		= $806AEB		; byte: 0 a So_T, quanto os outros já desceram para trás das cartas
St_SoX		= $806AEC		; word: x em que a arte dele estava no plano A
St_Abriu	= $806AEE		; word: ator cujo golpe já mostrou o número: a câmera abre uma vez só na vez dele; 0 = nenhum
St_OmbFim	= $806AF0
Vv_PedCor	= $806AF0		; 4 longs: cor das lascas de cada inimigo, RGB
St_LzF		= $806E0A		; byte: força da fonte em exame
St_VzTab	= $806C00		; 2 x 256 bytes: blocos só pretos, planos A e B (1 transparente, 2 preto baixo, 3 preto alto)
St_VzTem	= $806E00		; byte: o mapa tem algum
St_VzCx		= $806E02		; 2 words: câmera
St_VzUlt	= $806E06		; long: última faixa posta na lista, 0 = nenhuma
St_OmbP		= PlusRes_RAM+$24	; word: quanto da câmera do ombro, 0-256
St_ZoomT	= PlusRes_RAM+$26	; word (testes): aproximação da câmera, 1/256
St_Usado	= $804800		; 256 bytes: chunks citados no mapa

; batalha viva (vivo.asm): $805000-$8058FF
Vv_RAM		= $805000
Vv_Est		= Vv_RAM+0		; byte: quem ataca: 0 em casa, 1 indo, 2 no golpe, 3 voltando
Vv_Casa		= Vv_RAM+1		; byte: casa dele (0-4)
Vv_T		= Vv_RAM+2		; word: quadros neste estado
Vv_Dur		= Vv_RAM+4		; word
Vv_X		= Vv_RAM+6		; word: pés da imagem do jogo, px da cena
Vv_Y		= Vv_RAM+8		; word
Vv_DeX		= Vv_RAM+$A		; word: de onde saiu
Vv_DeY		= Vv_RAM+$C		; word
Vv_DeE		= Vv_RAM+$E		; word: tamanho lá, 8.8 (256 = saiu de outro alvo)
Vv_N		= Vv_RAM+$10		; word: peças guardadas
Vv_Ident	= Vv_RAM+$12		; word: personagem
Vv_MIncl	= Vv_RAM+$14		; mola: inclinação no golpe
Vv_Tile		= Vv_RAM+$1C		; word: primeiro tile da casa dele
Vv_Parados	= Vv_RAM+$1E		; byte: casas com as costas paradas pintadas no plano A
Vv_Ausente	= Vv_RAM+$1F		; byte: casas de quem agiu e ainda não foi repintado
Vv_AusT		= Vv_RAM+$20		; word: quadros da ação do inimigo
Vv_Chave	= Vv_RAM+$22		; long: ator e comando da ação em curso
Vv_Elem		= Vv_RAM+$26		; byte
Vv_Espera	= Vv_RAM+$27		; byte: 1 = efeito ainda não apareceu
Vv_Lente	= Vv_RAM+$28		; word: clarão de lente, 255 a 0
Vv_LenX		= Vv_RAM+$2A		; word
Vv_LenY		= Vv_RAM+$2C		; word
Vv_Passo	= Vv_RAM+$2E		; word: 1, ou 2 com a rodada acelerada
Vv_Final	= Vv_RAM+$30		; byte: cenário: 0 comum, 1 Zio, 2 mar, 3 túnel, 4 máquinas, 5 pedras
Vv_ArteNova	= Vv_RAM+$34		; long: arte pedida por DMA para a casa de quem age
Vv_Arte		= Vv_RAM+$38		; long: a da última imagem dele, na ROM
Cx_Her		= $8E0000		; 5 words: coluna de cada herói com caixa por cima (-1 = nenhuma) (caixas.asm)
Cx_XorM		= $8E0100		; 5 x $48: por célula da casa de cada um, os atributos ($E000) que o jogo trocou (piscando)
Cx_Soma		= $8E0010		; 2 longs: assinatura do que a última conta viu
Cx_Vale		= $8E0018		; byte: a assinatura vale
Cx_Pend		= $8E0019		; byte: o plano foi enviado e a lista ainda não
Cx_N		= $8E0600		; word: entradas de Cx_Lista
Cx_Lista	= $8E0800		; até 768 x (posição.w, célula.w)
; Vv_RAM+$3C, $3D: rascunho de Vv_MedeParados
Vv_Emi		= Vv_RAM+$40		; Vv_EmiN x 12: idade.w, dura.w, x.w, y.w, molde.b, semente.b, câmera.b, elemento.b
Vv_EmiN		= 16
Vv_EmiFim	= Vv_Emi+Vv_EmiN*12
Vv_Conta	= PlusRes_RAM+$A	; word (testes): idas ao inimigo
Vv_Nasceu	= PlusRes_RAM+$C	; word (testes): emissores criados
Vv_Moldes	= PlusRes_RAM+$E	; 8 bytes (testes): moldes que já nasceram, um bit cada
Vv_EstT		= PlusRes_RAM+$16	; byte (testes): cópia de Vv_Est
Vv_Pecas	= Vv_RAM+$180		; 32 x 8: última imagem de quem atacou, relativa aos pés
Vv_Costas	= Vv_RAM+$280		; 5 x 288: costas de cada casa, em peças
Vv_CosN		= Vv_Costas+5*288	; 5 words: peças de cada uma
Vv_CosTile	= Vv_CosN+10		; 5 words: primeiro tile de cada uma
Vv_VInt		= Vv_CosTile+10		; word: contador de quadros do núcleo na volta anterior
Vv_Peso		= Vv_VInt+2		; word: quadros perdidos há pouco, x 16
Vv_Lento	= Vv_VInt+4		; byte: 1 = sem folga de CPU, a respiração e as costas de quem agiu descansam
