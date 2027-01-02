# Phantasy Star IV Plus

[English](README.md) | **Português**

Mod de Phantasy Star IV: The End of the Millennium, do Mega Drive. Menus de batalha novos, câmera que chega perto em cada ataque, imagem de 400 pixels, luz e clima, música remasterizada, gritos de batalha, vários espaços de save e o jogo em inglês, português do Brasil ou espanhol. Versão 0.17.1 beta.

> [!IMPORTANT]
> **Este mod só roda no núcleo [Genesis Plus GX Steve](https://github.com/lordraphaelfox/genesis-plus-gx-steve), do RetroArch, com CPU Speed em 500%.** Em qualquer outro núcleo aparece uma tela de aviso. Desde a 0.16 ele pede a **v0.10 ou mais nova** desse núcleo: se você instalou o seu antes de janeiro de 2027, atualize. O passo a passo está em [Como instalar](#como-instalar).

**[Baixar o mod (phantasy-star-iv-plus.bps)](../../raw/main/patches/phantasy-star-iv-plus.bps)**

Vídeo: https://youtu.be/4h_qupE511w

![O grupo ataca e a câmera fecha, na tela de 400 pixels](imagens/batalha.png)

![Rika lança Wat, com o nome da técnica no alto da tela](imagens/golpe.png)

![O menu da batalha: um botão por comando, com custo e descrição](imagens/menu-batalha.png)

![Piata em widescreen](imagens/cidade.png)

O arquivo tem só as mudanças, cerca de 1,5 MB. Para jogar você precisa da sua própria ROM de Phantasy Star IV.

- [O que muda](#o-que-muda)
- [Como instalar](#como-instalar)
- [Controles](#controles)
- [Limites conhecidos](#limites-conhecidos)
- [Sobre o código](#sobre-o-código)
- [Créditos e licença](#créditos-e-licença)

## O que muda

### Batalha

- **Menus novos para seis botões.** Atacar, Defender, Especial (técnicas e habilidades numa lista só), Combos, Itens e Voltar têm um botão cada. O menu do grupo repete a rodada, manda todos atacarem, usa as macros ou foge.
- **Cartas do grupo**, com o rosto de cada um, HP e TP ao vivo e a ação escolhida.
- **A lista diz o que você está escolhendo:** custo, descrição e se o inimigo é fraco, resiste ou é imune.
- **Combos numa lista.** Só aparecem os que dá para fazer agora. Um toque dá as ordens e os participantes agem em sequência, então o combo sai.
- **Strike Zoom e câmera viva.** Ela chega perto em cada ataque e especial, e olha por cima do ombro de quem atira ou lança técnica num inimigo. Batalha de veículo também tem zoom.
- **As caixas azuis do jogo saíram da batalha.** O dano aparece como um número grande ao lado de quem apanhou: branco no inimigo, vermelho no seu grupo, verde na cura, azul no TP.
- **Golpe especial se anuncia.** O nome da técnica, habilidade ou combo se abre em dourado no alto da tela, e o do inimigo também.
- **Mensagens, experiência e subida de nível** vêm num cartão pequeno embaixo da ação, e o inimigo na mira tem o nome no canto. No controle MD3, os menus de comando originais ficam.
- **Batalha de veículo com painel próprio.** Cada um dos três veículos tem o seu: um botão por ação à direita e, à esquerda, uma tela com a arma, o alcance, o poder e as mensagens do jogo. As telas acompanham o painel quando a câmera dá zoom.
- **Quem ataca vai até o alvo e volta**, com faíscas no golpe e lascas na cor do inimigo.
- **Segurar o botão de defender** acelera a rodada.
- **Na derrota**, dá para tentar a mesma luta de novo ou voltar ao último save.
- **Cinco entradas de batalha:** Estilhaço, Cortes, Redemoinho, Rajada (o padrão) ou a original.

### Mapa e menus

- **Menu do START** com opções, salvar, um diário que diz o próximo objetivo e acompanha os trabalhos da Guilda dos Caçadores, o mapa do que você já explorou, curar o grupo com técnicas ou com itens e a lista das 14 combinações.
- **Especial** entra no lugar de Técnica e Habilidade no menu do campo, com as duas juntas.
- **Itens em pilhas**, até 20 de cada, e a loja deixa comprar vários de uma vez. Na batalha a lista só mostra o que dá para usar.
- **Comparação de equipamento:** setas de melhora e piora na tela Equipar, a loja mostra a mudança de ataque e defesa de cada personagem, e as listas de itens, técnicas e habilidades têm descrição.
- **Andar na diagonal** e, se quiser, andar no dobro da velocidade.

### Opções

Seis páginas. Entre elas:

- Inglês, português ou espanhol. Na primeira vez, uma tela com bandeiras pergunta.
- Controle: Xbox (padrão), MD3 (os menus originais da batalha) ou MD6.
- Experiência e mesetas em 1x, 2x ou 4x. Batalhas no caminho normais, pela metade ou nenhuma.
- Itens que também devolvem TP (desligado de fábrica) e TP que volta enquanto você anda (desligado, 1%, 2% ou 5%, **1% de fábrica**).
- Velocidade do texto e da batalha (as duas começam em 1, a mais rápida) e ordem dos botões, guardadas em cada save.
- Strike Zoom, efeitos visuais, cores, clarões, clima e luz, cenário vivo, mergulho no planeta, vibração.
- Chip de som, gritos de batalha e sons do lugar.
- Uma página de truques: HP sempre cheio, TP sempre cheio, inimigos com 1 de HP, mesetas sem fim.

### Imagem, luz e efeitos

- **Widescreen**, 400 pixels no mapa e na batalha, com as laterais do título e da abertura preenchidas.
- **Uma luz para cada lugar.** Névoa, areia, neve e brasas, brilho de lâmpadas, telas, lava e chamas, cavernas mais escuras, sombras macias.
- **Mergulho no planeta.** Ao carregar um save, a vista desce do espaço até onde você parou.
- **Profundidade nos quadros da história**, mar que brilha no mapa do mundo e poeira nos passos.
- **Cores vivas** de fábrica, sem mexer em pele, rostos e textos. As originais ficam numa opção.
- **Clarões suaves** de fábrica.

### Som

- **Música remasterizada:** as mesmas músicas, refeitas em alta qualidade pelo núcleo. Também dá para escolher o chip original ou uma versão limpa dele.
- **110 gritos de batalha**, dez para cada um dos onze personagens, para ataques, técnicas, dor e queda. São sem palavras e feitos com IA.
- **Vento** por trás da música, ao ar livre e na neve.
- **Teste de som** na tela de título.

### Saves

- Seis espaços e mais um automático, gravado quando você entra em outro lugar.
- Dá para salvar em qualquer lugar, inclusive em masmorra, e apagar um espaço.

### Tradução e correções

- O texto em inglês é a **[retradução do Excalibur_Z](https://github.com/ExcalZ/ps4-retranslation)**, feita do japonês, embutida no mod. Voltei aos nomes conhecidos (Chaz, Alys, Rune, Wren, Foi, Res).
- O português do Brasil e o espanhol foram escritos para este mod. O espanhol é o latino neutro, com "ustedes".
- Entram as correções da disassembly do lory90, inclusive **quatro mudanças de equilíbrio** que o patch do Excalibur_Z deixa de fora: a Igglanova fica imune a status como os outros chefes, a Psy-Robe protege de ataque psíquico, o Raja não equipa a Psycho Wand e a Shadow Blade penaliza menos os atributos. Os dois inimigos que o jogo nunca usou voltaram.

## Como instalar

### 1. Aplicar o patch

| | |
|---|---|
| ROM necessária | `Phantasy Star IV (USA)` (No-Intro), 3.145.728 bytes, CRC32 `FE236442` |
| Resultado | 6.881.280 bytes, CRC32 `04DE413C` |

Aplique o `phantasy-star-iv-plus.bps` na ROM americana original com o [Flips](https://github.com/Sir-Walrus/Flips) ou o [Rom Patcher JS](https://www.marcrobledo.com/RomPatcher.js/). Não aplique por cima de outra tradução ou hack. Dê ao resultado o nome `Phantasy Star IV Plus.bin`.

### 2. Instalar o núcleo

Baixe o Genesis Plus GX Steve [na página dele](https://github.com/lordraphaelfox/genesis-plus-gx-steve). Há arquivos para Android (64 e 32 bits) e Windows (64 bits), mais um `.info`.

- **Android:** no RetroArch, **Carregar núcleo > Instalar ou restaurar um núcleo**, e escolha o `.so`.
- **Windows:** com o RetroArch fechado, ponha o `.dll` na pasta `cores` e o `.info` na pasta `info`.

### 3. Configurar

Abra o jogo com o Genesis Plus GX Steve e ponha **CPU Speed em 500%** nas opções do núcleo.

O controle de Xbox precisa do arquivo de remapeamento. Pegue os dois arquivos da pasta [retroarch](retroarch) e coloque na pasta de configuração do RetroArch:

- `config/remaps/Genesis Plus GX Steve/Phantasy Star IV Plus.rmp`
- `config/Genesis Plus GX Steve/Phantasy Star IV Plus.opt` (as minhas opções do núcleo, com o CPU Speed)

Os nomes têm que ser iguais ao da ROM. Se não quiser o remapeamento, mude o Controle para MD6 ou MD3 nas opções do jogo.

A vibração precisa do Controle em Xbox. Se quem vibrar for o aparelho Android, desligue a vibração do dispositivo nos ajustes de entrada do RetroArch.

## Controles

Na batalha, com o remapeamento e o Controle em Xbox:

| Botão | Faz |
|---|---|
| X | Atacar |
| Y | Especial (técnicas e habilidades) |
| A | Defender. Segure para acelerar a rodada |
| B | Voltar |
| LB | Combos |
| RB | Itens |
| LT | Menu do grupo |
| RT | Repetir a última rodada |

No MD6: A ataca, B volta, C defende, X é especial, Y são os combos e Z os itens. O analógico esquerdo vale como direcional.

## Limites conhecidos

É um beta.

- A mochila leva 40 itens diferentes, 20 de cada.
- Com a mochila cheia, a troca no baú joga fora a pilha inteira do item escolhido.
- Com 40 itens diferentes, usar um e trocar no fim da batalha pode perder o item novo.
- Desequipar algo de que você já tem 20 faz a peça sumir.
- Save feito numa montagem de teste anterior às pilhas fica com no máximo 20 de cada item.
- No modo MD3, dois personagens não usam a mesma pilha na mesma rodada.
- Experiência e mesetas param em 65.535 por batalha.
- Jogo novo grava por cima do save automático.
- "Tentar de novo" recomeça a mesma luta. Se o grupo não tem como vencer, carregue o último save.
- Não testei carregar um save feito no jogo original.
- Na batalha de veículo, o zoom corta por um instante a ponta do texto da tela da esquerda.
- Com CPU Speed em 100% as batalhas ficam lentas e alguns efeitos se desligam. Use 500%.
- Em aparelho fraco o núcleo corta alguns efeitos para manter a velocidade.
- O netplay entre dois aparelhos não foi testado, e a vibração não foi conferida em todo controle.
- Savestate não passa de uma versão do mod para outra nem entre núcleo de 64 e de 32 bits. O save normal passa de um núcleo para o outro.

Achou algo quebrado? Abra uma [Issue](../../issues) com o aparelho e o que aconteceu.

## Sobre o código

Em [source/plus](source/plus) está o código 68000 do mod e em [source/tools](source/tools) os geradores em Python que escrevi para ele. **Eles não montam sozinhos.** A disassembly do jogo, os ganchos dentro dela, o motor de texto da retradução, o roteiro traduzido e todo gráfico tirado do jogo ficam fora deste repositório, e alguns geradores precisam disso.

## Créditos e licença

Mod de SteveMauCarater, 2026, com código escrito pelo Claude, da Anthropic.

- **Excalibur_Z**, pela [retradução de Phantasy Star IV](https://github.com/ExcalZ/ps4-retranslation): o roteiro em inglês e o motor de texto que estão por baixo deste mod, sob licença MIT ([licença](third-party/excalibur_z-LICENSE.txt), [o readme dele](third-party/excalibur_z-readme_template.txt)).
- **lory90**, pela disassembly e pelas correções.

Os gritos de batalha são vozes de IA feitas com o [VoxCPM2](https://huggingface.co/openbmb/VoxCPM2). A lista completa está em [CREDITS.md](CREDITS.md).

O código, o texto e as imagens do mod são [CC BY-NC-SA 4.0](LICENSE): pode mudar e republicar com crédito, sem vender. Os scripts de `source/tools` são [MIT](source/tools/LICENSE). Nenhuma das duas licenças cobre o trabalho dos outros nem o jogo.

Phantasy Star IV é da SEGA. Este é um projeto de fã, gratuito e sem ligação com a SEGA. Não há ROM aqui.
