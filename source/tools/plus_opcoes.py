#!/usr/bin/env python3
"""Gera os dados das telas do Plus: fonte, bandeiras, letreiro PLUS e textos (ps4disasm/plus/opc_*).

    python tools/plus_opcoes.py ROM_BASE.bin

As letras saem da fonte de 8x8 do próprio jogo (ArtNem_Font); acentos, setas, molduras, bandeiras e o PLUS são desenhos do mod.
"""
import sys
from pathlib import Path
from PIL import Image, ImageDraw
AQUI = Path(__file__).resolve().parent
sys.path.insert(0, str(AQUI))
import espanhol_mod as ES
SAI = AQUI.parent / "ps4disasm/plus"

# ------------------------------------------------------------------ fonte
BASE = {}


def le_fonte():
    from decomp import decompress
    d = decompress((AQUI.parent / "ps4disasm/general/art/nemesis/Font.bin").read_bytes(), 0)
    d = d if isinstance(d, (bytes, bytearray)) else d[0]
    def g(t):
        return ["".join("#" if (d[t * 32 + y * 4 + x // 2] >> (4 * (1 - x % 2)) & 15) == 15 else "." for x in range(8)) for y in range(8)]
    for i in range(26):
        BASE[chr(65 + i)] = g(i)
        BASE[chr(97 + i)] = g(0x38 + i)
    for i in range(10):
        BASE["0123456789"[i]] = g(0x24 + i)


FORMAS = {
    " ": [], ".": ["", "", "", "", "", "..##....", "..##...."], ",": ["", "", "", "", "", "..##....", "..##....", ".##....."],
    ":": ["", "", "..##....", "..##....", "", "..##....", "..##...."],
    ";": ["", "", "..##....", "..##....", "", "..##....", "..##....", ".##....."],
    "!": ["..##....", "..##....", "..##....", "..##....", "", "..##....", "..##...."],
    "?": [".#####..", "##...##.", "....##..", "...##...", "...##...", "", "...##..."],
    "-": ["", "", "", ".#####..", ""], "/": [".....##.", "....##..", "....##..", "...##...", "..##....", "..##....", ".##....."],
    "(": ["...##...", "..##....", ".##.....", ".##.....", ".##.....", "..##....", "...##..."],
    ")": [".##.....", "..##....", "...##...", "...##...", "...##...", "..##....", ".##....."],
    "'": ["..##....", "..##....", ".##....."], "&": ["..###...", ".##.##..", "..###...", ".###.##.", "##.###..", "##..##..", ".###.##."],
    "%": ["##...##.", "##..##..", "...##...", "..##....", ".##.....", "##..##..", "#...##.."],
    "+": ["", "...##...", "...##...", ".######.", "...##...", "...##..."],
    "_": ["", "", "", "", "", "", ".######."],
    "<": [".....#..", "...###..", ".#####..", "#######.", ".#####..", "...###..", ".....#.."],       # seta esquerda
    ">": [".#......", ".###....", ".#####..", ".######.", ".#####..", ".###....", ".#......"],       # seta direita
    "¿": ["...##...", "", "...##...", "..##....", ".##.....", ".##..##.", "..####.."], "¡": ["..##....", "..##....", "", "..##....", "..##....", "..##....", "..##...."],
    "*": [".#......", ".###....", ".#####..", ".######.", ".#####..", ".###....", ".#......"],
}
AGUDO, GRAVE, CIRC, TIL = ["....##..", "...##..."], ["..##....", "...##..."], ["...#....", "..#.#..."], ["..##.#..", ".#.##..."]
ACENTOS = {"á": ("a", AGUDO), "à": ("a", GRAVE), "â": ("a", CIRC), "ã": ("a", TIL), "é": ("e", AGUDO), "ê": ("e", CIRC),
           "ñ": ("n", TIL), "Ñ": ("N", TIL), "ó": ("o", AGUDO), "ô": ("o", CIRC), "õ": ("o", TIL), "ú": ("u", AGUDO),
           "Á": ("A", AGUDO), "Â": ("A", CIRC), "Ã": ("A", TIL), "É": ("E", AGUDO), "Ê": ("E", CIRC), "Í": ("I", AGUDO),
           "Ó": ("O", AGUDO), "Ô": ("O", CIRC), "Õ": ("O", TIL), "Ú": ("U", AGUDO)}
BORDAS = ["\x01", "\x02", "\x03"]       # canto, traço, lado (o resto por espelho)
LETRAS = (" ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789.,:;!?-/()'&%+_<>"
          "áàâãçéêíóôõúÁñÑÇÉ¿ÍÓ¡ÕÚ")      # Â Ã Ê Ô não aparecem em texto nenhum: dão lugar ao espanhol
COD = {c: i for i, c in enumerate(LETRAS)}
N_GLIFOS = 112
COD_CANTO, COD_TRACO, COD_LADO = len(LETRAS), len(LETRAS) + 1, len(LETRAS) + 2
assert COD_LADO < N_GLIFOS, len(LETRAS)


def glifo(c):
    if c in FORMAS:
        g = [l.ljust(8, ".") for l in FORMAS[c]]
    elif c in ACENTOS:
        b, ac = ACENTOS[c]
        o = BASE[b]
        if b.islower():
            g = ac + o[2:]
        else:                           # maiúscula com 6 linhas sob o acento
            fica = {"E": [0, 1, 3, 4, 5, 6], "A": [0, 1, 3, 4, 5, 6]}.get(b, [0, 1, 2, 4, 5, 6])
            g = ac + [o[i] for i in fica]
    elif c == "ç":
        g = BASE["c"][:7] + ["...##..."]
    elif c == "Ç":
        g = BASE["C"][:7] + ["...##..."]
    elif c == "í":
        g = ["....##..", "...##..."] + BASE["i"][2:]
        g[2] = "........" if BASE["i"][2] == "........" else g[2]
        g[1:3] = ["...##...", "........"]
    else:
        g = BASE[c]
    return (list(g) + ["." * 8] * 8)[:8]


def tile(px):
    return bytes(px[i] << 4 | px[i + 1] for i in range(0, 64, 2))


def faz_fonte(fundo):
    s = b""
    for c in LETRAS:
        g = glifo(c)
        px = [fundo] * 64
        for y in range(8):
            for x in range(8):
                if g[y][x] == "#":
                    if x < 7 and y < 7 and g[y + 1][x + 1] != "#":
                        px[y * 8 + 8 + x + 1] = 14
        for y in range(8):
            for x in range(8):
                if g[y][x] == "#":
                    px[y * 8 + x] = 15
        s += tile(px)
    f = fundo
    canto = [f] * 64
    traco = [f] * 64
    lado = [f] * 64
    for i in range(8):
        for k, cor in ((3, 2), (4, 3)):
            traco[k * 8 + i] = cor
            lado[i * 8 + k] = cor
            if i >= k:
                canto[k * 8 + i] = cor
                canto[i * 8 + k] = cor
    canto[3 * 8 + 3] = f
    s += tile(canto) + tile(traco) + tile(lado)
    return s.ljust(N_GLIFOS * 32, bytes([fundo * 17]))


# ------------------------------------------------------------------ figuras
def para_tiles(img):
    w, h = img.size
    p = img.load()
    return b"".join(tile([p[tx + x, ty + y] for y in range(8) for x in range(8)]) for ty in range(0, h, 8) for tx in range(0, w, 8))


def bandeira_eua():
    """96x64. Cores: 1 vermelho, 2 branco, 3 azul, 4 contorno."""
    im = Image.new("P", (96, 64))
    d = ImageDraw.Draw(im)
    ys = [round(i * 64 / 13) for i in range(14)]
    for i in range(13):
        d.rectangle((0, ys[i], 95, ys[i + 1] - 1), fill=1 if i % 2 == 0 else 2)
    d.rectangle((0, 0, 43, ys[7] - 1), fill=3)
    for l in range(9):                                      # 50 estrelas: 6 e 5 por fileira
        for c in range(6 if l % 2 == 0 else 5):
            x, y = 3 + c * 7 + (3 if l % 2 else 0), 2 + round(l * 3.6)
            for dx, dy in ((0, 0), (1, 0), (0, 1), (1, 1)):
                im.putpixel((x + dx, y + dy), 2)
    return im


def bandeira_brasil():
    """96x64. Cores: 1 verde, 2 amarelo, 3 azul, 4 branco."""
    E = 8
    im = Image.new("P", (96 * E, 64 * E), 1)
    d = ImageDraw.Draw(im)
    d.polygon([(8 * E, 32 * E), (48 * E, 6 * E), (88 * E, 32 * E), (48 * E, 58 * E)], fill=2)
    cx, cy, r = 48 * E, 32 * E, 16 * E
    d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=3)
    faixa = Image.new("1", im.size)                         # a faixa branca é um arco cortado pelo círculo
    f = ImageDraw.Draw(faixa)
    R, fy = 40 * E, 68 * E
    f.ellipse((cx - 6 * E - R, fy - R, cx - 6 * E + R, fy + R), fill=1)
    R2 = R - 4 * E
    f.ellipse((cx - 6 * E - R2, fy - R2, cx - 6 * E + R2, fy + R2), fill=0)
    circ = Image.new("1", im.size)
    ImageDraw.Draw(circ).ellipse((cx - r, cy - r, cx + r, cy + r), fill=1)
    from PIL import ImageChops
    im.paste(4, mask=ImageChops.logical_and(faixa, circ).convert("L"))
    im = im.resize((96, 64), Image.NEAREST)
    for x, y in ((54, 25), (40, 37), (44, 41), (49, 38), (53, 42), (57, 38), (47, 45), (52, 46), (42, 34), (59, 35)):
        if im.getpixel((x, y)) == 3:
            im.putpixel((x, y), 4)
    return im


def reduz(im):
    """96x64 -> 80x56, para caberem três na tela: cada ponto leva a cor que mais aparece nele."""
    im = im.resize((96 * 5, 64 * 7), Image.NEAREST)
    p, o = im.load(), Image.new("P", (80, 56))
    for y in range(56):
        for x in range(80):
            c = [p[x * 6 + i, y * 8 + j] for i in range(6) for j in range(8)]
            o.putpixel((x, y), max(set(c), key=c.count))
    return o


def bandeira_mexico():
    """80x56, na paleta da americana. Cores: 1 vermelho, 2 branco, 5 verde, 6 marrom da águia, 7 marrom escuro, 8 dourado."""
    im = Image.new("P", (80, 56), 2)
    d = ImageDraw.Draw(im)
    d.rectangle((0, 0, 26, 55), fill=5)
    d.rectangle((53, 0, 79, 55), fill=1)
    aguia = ["......666......", ".....66686.....", "....6666.8.....", "66..6666.......", "666.66666..66..", ".6666666666666.", ".76666666666666", "..7666666666776",
             "...76666667776.", "....766666677..", ".....7666677...", "....8.7667.....", "...8..8.78.....", ".5...8888....5.", ".55...55....55.", "..555.555.555..", "....5555555...."]
    for y, l in enumerate(aguia):
        for x, c in enumerate(l):
            if c != ".":
                im.putpixel((32 + x + (x > 7), 19 + y), int(c))
                if x == 7:
                    im.putpixel((40, 19 + y), int(c))
    return im


def plus():
    """PLUS dourado de 56x32 para o título, com os índices da paleta 0 do logo (1 claro, 2..5 dourado ao marrom), contorno 9."""
    E, W, H = 8, 56, 32
    im = Image.new("L", (W * E, H * E))
    d = ImageDraw.Draw(im)
    def pol(*p): d.polygon([(x * E, y * E) for x, y in p], fill=255)
    # P: haste em lâmina e barriga
    pol((3, 5), (8, 4), (7.5, 24), (5, 30), (4, 24))
    d.ellipse((3 * E, 4 * E, 15 * E, 17 * E), fill=255); d.ellipse((7.2 * E, 7 * E, 12 * E, 14 * E), fill=0)
    pol((0.5, 6), (6, 3.5), (6, 7), (2, 8))
    # L
    pol((17, 5), (21.5, 4), (21, 22), (28, 20.5), (27, 25.5), (17.5, 26))
    # U
    d.pieslice((28.5 * E, 12 * E, 40.5 * E, 26 * E), 0, 180, fill=255); pol((28.5, 5), (33, 4), (32.5, 20), (28.5, 20)); pol((36.7, 5), (40.7, 4), (40.5, 20), (36.7, 20))
    d.pieslice((32.4 * E, 15 * E, 36.8 * E, 23 * E), 0, 180, fill=0); d.rectangle((32.6 * E, 4.2 * E, 36.6 * E, 19 * E), fill=0)
    # S em espada
    L = 4 * E
    d.arc((42 * E, 4 * E, 53 * E, 16 * E), 80, 345, fill=255, width=int(3.7 * E))
    d.arc((42 * E, 12.4 * E, 53.5 * E, 26 * E), 262, 180, fill=255, width=int(3.7 * E))
    m = im.resize((W, H), Image.BOX).point(lambda v: 255 if v > 118 else 0)
    out = Image.new("P", (W, H))
    p, o = m.load(), out.load()
    grad = [1, 1, 1, 1, 1, 2, 2, 2, 2, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5, 6, 6, 6, 6, 7, 7, 7, 7]
    for y in range(H):
        for x in range(W):
            if p[x, y]:
                o[x, y] = grad[y]
            elif any(0 <= x + a < W and 0 <= y + b < H and p[x + a, y + b] for a in (-1, 0, 1) for b in (-1, 0, 1)):
                o[x, y] = 9
    return out


# ------------------------------------------------------------------ textos: nome -> (inglês, português)
LN = "\n"
T = {
    "Titulo_Ini": ("PHANTASY STAR IV PLUS", "PHANTASY STAR IV PLUS"),
    "Titulo_Campo": ("SYSTEM", "SISTEMA"),
    "Titulo_Opc": ("OPTIONS", "OPÇÕES"),
    "Titulo_Cont": ("CONTINUE", "CONTINUAR"),
    "Titulo_Apaga": ("ERASE A SAVE", "APAGAR UM SAVE"),
    "Titulo_Salva": ("SAVE THE GAME", "SALVAR O JOGO"),
    "It_Cont": ("Continue", "Continuar"),
    "It_Novo": ("New game", "Novo jogo"),
    "It_Opc": ("Options", "Opções"),
    "It_Apaga": ("Erase a save", "Apagar um save"),
    "It_Som": ("Sound test", "Teste de som"),
    "It_Salva": ("Save", "Salvar"),
    "It_Volta": ("Back to the game", "Voltar ao jogo"),
    "Aj_Menu": ("C: choose   B: back", "C: escolhe   B: volta"),
    "Aj_Ini": ("C or START: choose", "C ou START: escolhe"),
    "Aj_Opc": ("<>: change   A: next page   B: back", "<>: muda   A: outra página   B: volta"),
    "Aj_Cred": ("<>: page   B: back", "<>: página   B: volta"),
    "Vazio": ("empty", "vazio"),
    "Auto": ("Autosave", "Automático"),
    "Nivel": ("Lv", "Nv"),
    "Nao": ("No", "Não"),
    "Sim": ("Yes", "Sim"),
    "Q_Apaga": ("Erase this save for good?", "Apagar este save de vez?"),
    "Q_Grava": ("Save over this one?", "Gravar por cima deste?"),
    "M_Grava": ("Game saved.", "Jogo salvo."),
    "M_Falha": ("The save failed! Check the save memory.", "Não gravou! Confira a memória de save."),
    # páginas
    "Pg_Jogo": ("Game", "Jogo"),
    "Pg_Bat": ("Battle", "Luta"),
    "Pg_Img": ("Image", "Imagem"),
    "Pg_Som": ("Sound", "Som"),
    "Pg_Tra": ("Cheats", "Truques"),
    "Pg_Cre": ("Credits", "Autores"),
    # valores
    "V_En": ("English", "English"),
    "V_Pt": ("Português", "Português"),
    "V_Es": ("Español", "Español"),
    "V_6b": ("MD6", "MD6"), "V_Xb": ("Xbox", "Xbox"),
    "V_3b": ("MD3", "MD3"),
    "V_1x": ("1x", "1x"), "V_2x": ("2x", "2x"), "V_4x": ("4x", "4x"),
    "V_Normal": ("Normal", "Normal"), "V_Metade": ("Half", "Metade"), "V_Nenhuma": ("None", "Nenhuma"),
    "V_Nao": ("Off", "Não"), "V_Sim": ("On", "Sim"),
    "V_Rapido": ("Fast", "Rápido"), "V_Orig": ("Original", "Original"),
    "V_Sutil": ("Subtle", "Sutis"), "V_Forte": ("Strong", "Fortes"),
    "V_T1": ("Shatter", "Estilhaço"), "V_T2": ("Slashes", "Cortes"), "V_T3": ("Whirlpool", "Redemoinho"), "V_T4": ("Rush", "Rajada"),
    "V_Limpo": ("Clean", "Limpo"), "V_Rem": ("Remastered", "Remasterizado"),
    "V_Suave": ("Soft", "Suaves"), "V_Orig2": ("Original", "Originais"),
    "V_1": ("1 (fastest)", "1 (rápida)"), "V_2": ("2", "2"), "V_3": ("3", "3"), "V_4": ("4", "4"), "V_5": ("5 (slowest)", "5 (lenta)"),
    "V_B1": ("Menu Back Talk", "Menu Volta Fala"), "V_B2": ("Talk Back Menu", "Fala Volta Menu"),
    "V_B3": ("Menu Talk Back", "Menu Fala Volta"), "V_B4": ("Back Talk Menu", "Volta Fala Menu"),
    "V_B5": ("Back Menu Talk", "Volta Menu Fala"), "V_B6": ("Talk Menu Back", "Fala Menu Volta"),
    # opções e descrições
    "O_Idioma": ("Language", "Idioma"),
    "D_Idioma": ("Language of the whole game.", "Idioma do jogo inteiro."),
    "O_Controle": ("Controller", "Controle"),
    "D_Controle": ("MD3: the original battle menus.\nMD6: A attack, B back, C defend,\nX special, Y combos, Z items.",
                   "MD3: os menus originais da batalha.\nMD6: A ataca, B volta, C defende,\nX especial, Y combos, Z itens."),
    # com o controle de Xbox: o que o .rmp do mod põe em cada botão (X = A, B = B, A = C, Y = X, LB = Y, RB = Z)
    "X_D_Controle": ("Xbox: X attack, Y special, A defend,\nB back, LB combos, RB items,\nLT party, RT repeats the round.",
                     "Xbox: X ataca, Y especial, A defende,\nB volta, LB combos, RB itens,\nLT grupo, RT repete a rodada."),
    "X_Aj_Menu": ("A: choose   B: back", "A: escolhe   B: volta"),
    "X_Aj_Ini": ("A or Menu: choose", "A ou Menu: escolhe"),
    "X_Aj_Opc": ("LB RB: page   <>: change   B: back", "LB RB: página   <>: muda   B: volta"),
    "X_O_Botoes": ("Buttons X B A", "Botões X B A"),
    "X_D_Botoes": ("What X, B and A do, in this order.\nKept in each save.", "O que X, B e A fazem, nesta ordem.\nFica guardado em cada save."),
    "O_Andar": ("Walking speed", "Andar"),
    "D_Andar": ("Fast: twice the speed. Hold B to walk\nslowly.", "Rápido: o dobro da velocidade. Segure\nB para andar devagar."),
    "O_Diagonal": ("Diagonal walking", "Andar na diagonal"),
    "D_Diagonal": ("Walk in eight directions in towns,\ndungeons and on the map.", "Anda em oito direções nas cidades,\nmasmorras e no mapa."),
    "O_Autosave": ("Autosave", "Save automático"),
    "D_Autosave": ("Saves in its own slot every time you\nenter another area.", "Salva num espaço próprio toda vez que\nvocê entra em outro lugar."),
    "O_VelMsg": ("Message speed", "Velocidade do texto"),
    "D_VelMsg": ("How fast the dialogue is written.\nKept in each save.", "Rapidez com que as falas aparecem.\nFica guardada em cada save."),
    "O_VelBat": ("Battle speed", "Vel. da batalha"),
    "D_VelBat": ("How long battle messages stay up.\nKept in each save.", "Tempo das mensagens da batalha.\nFica guardada em cada save."),
    "O_Botoes": ("Buttons A B C", "Botões A B C"),
    "D_Botoes": ("What A, B and C do, in this order.\nKept in each save.", "O que A, B e C fazem, nesta ordem.\nFica guardado em cada save."),
    "O_XP": ("Experience", "Experiência"),
    "D_XP": ("Experience earned in battles.", "Experiência ganha nas batalhas."),
    "O_Dinheiro": ("Meseta", "Mesetas"),
    "D_Dinheiro": ("Meseta earned in battles.", "Mesetas ganhas nas batalhas."),
    "O_Batalhas": ("Random battles", "Batalhas no caminho"),
    "D_Batalhas": ("How often enemies show up as you\nwalk. Story battles always happen.", "Com que frequência os inimigos\naparecem. As da história não mudam."),
    "O_ItemTP": ("Items heal TP", "Itens curam TP"),
    "D_ItemTP": ("Healing items also restore TP,\nin the same share as their HP.", "Itens de cura também devolvem TP,\nna mesma proporção do HP."),
    "O_TPRegen": ("TP regen", "TP regenera"),
    "D_TPRegen": ("Share of max TP that comes back\nwith every step you walk.", "Parte do TP máximo que volta\na cada casa andada."),
    "V_Desl": ("Off", "Desl."), "V_P1": ("1%", "1%"), "V_P2": ("2%", "2%"), "V_P5": ("5%", "5%"),
    "O_Eficacia": ("Show effectiveness", "Mostrar eficácia"),
    "D_Eficacia": ("Shows if the enemy is weak, resistant\nor immune to the chosen attack.", "Mostra se o inimigo é fraco, resiste\nou é imune ao golpe escolhido."),
    "O_Zoom": ("Strike Zoom", "Strike Zoom"),
    "D_Zoom": ("The camera closes in on each attack.\nShooters get an over-shoulder view.", "A câmera chega perto em cada ataque,\nou olha do ombro de quem atira."),
    "O_Cor": ("Colors", "Cores"),
    "D_Cor": ("Richer colors in maps and battles.\nCharacters stand out from the scenery.", "Cores mais fortes nos mapas e nas\nlutas. Os personagens se destacam."),
    "V_Vivas": ("Vivid", "Vivas"), "V_Vivas2": ("Extra vivid", "Muito vivas"),
    "O_Efeitos": ("Visual effects", "Efeitos visuais"),
    "D_Efeitos": ("Moving camera, shadows, sparks and\ndepth in the story scenes.", "Câmera viva, sombras, faíscas e\nprofundidade nas cenas da história."),
    "O_Transicao": ("Battle transition", "Entrada da batalha"),
    "D_Transicao": ("How the map gives way to a battle.", "Como o mapa dá lugar à batalha."),
    "O_Clima": ("Weather and light", "Clima e luz"),
    "D_Clima": ("Fog, sand, snow, embers and the light\nof each place.", "Névoa, areia, neve, brasas e a luz de\ncada lugar."),
    "O_Som": ("Sound chip", "Chip de som"),
    "D_Som": ("Remastered: the same music, replayed\nin high quality. Clean: only no hiss.", "Remasterizado: as mesmas músicas em\nalta qualidade. Limpo: só sem chiado."),
    "O_Gritos": ("Battle cries", "Gritos de batalha"),
    "D_Gritos": ("The party shouts when it attacks or\nis hit.", "O grupo grita ao atacar e ao apanhar."),
    "O_Ambiente": ("Ambient sounds", "Sons do lugar"),
    "D_Ambiente": ("Wind behind the music, in the open and\nin the snow.", "Vento por trás da música, ao ar livre\ne na neve."),
    "O_Vibra": ("Vibration", "Vibração"),
    "D_Vibra": ("Shakes with blows, spells, doors and\nexplosions. Needs Controller: Xbox.", "Treme com golpes, magias, portas e\nexplosões. Só com Controle: Xbox."),
    "O_Claroes": ("Flashes", "Clarões"),
    "D_Claroes": ("Soft flashes are easier on the eyes.", "Os suaves cansam menos a vista."),
    "O_Planeta": ("Planet dive", "Mergulho no planeta"),
    "D_Planeta": ("Loading a save shows the planet from\nspace and falls to where you stopped.", "Ao carregar, a vista desce do espaço\naté o lugar onde você parou."),
    "O_Agua": ("Living scenery", "Cenário vivo"),
    "D_Agua": ("The sea shimmers on the map.", "O mar brilha e se mexe no mapa."),
    "O_HP": ("HP always full", "HP sempre cheio"),
    "D_HP": ("Attacks do not take HP from the party.", "Os golpes não tiram HP do grupo."),
    "O_TP": ("TP always full", "TP sempre cheio"),
    "D_TP": ("Techniques cost no TP.", "As técnicas não gastam TP."),
    "O_Inimigo1": ("Enemies with 1 HP", "Inimigos com 1 de HP"),
    "D_Inimigo1": ("Any hit defeats an enemy. Valid from\nthe next battle on.", "Qualquer golpe derrota o inimigo. Vale\na partir da próxima batalha."),
    "O_Rico": ("Endless meseta", "Mesetas sem fim"),
    "D_Rico": ("Meseta stays at the maximum. The money\nyou had is not given back.", "As mesetas ficam no máximo. O valor\nque você tinha não volta."),
    # créditos
    "Creditos": (
        "Phantasy Star IV Plus\n  SteveMauCarater\n\nEnglish retranslation\n  Excalibur_Z\n\nDisassembly and bug fixes\n  lory90\n\n"
        "Notes on the game's inner workings\n  Nemesis, Sonic Retro, ValleyBell,\n  FreshFeeling, Sixfortyfive,\n  Zuccace, BGE, Flamewing\n\n"
        "Ideas and reference\n  PSIVRecomp, by PsiLok\n\nCore and voices\n  Genesis Plus GX (Eke-Eke), VoxCPM2",
        "Phantasy Star IV Plus\n  SteveMauCarater\n\nRetradução em inglês\n  Excalibur_Z\n\nDisassembly e correções\n  lory90\n\n"
        "Notas sobre o funcionamento do jogo\n  Nemesis, Sonic Retro, ValleyBell,\n  FreshFeeling, Sixfortyfive,\n  Zuccace, BGE, Flamewing\n\n"
        "Ideias e referência\n  PSIVRecomp, de PsiLok\n\nNúcleo e vozes\n  Genesis Plus GX (Eke-Eke), VoxCPM2"),
    # tela de idioma: as duas línguas ao mesmo tempo
    "Id_1": ("Choose your language", "Choose your language"),
    "Id_2": ("Escolha o seu idioma", "Escolha o seu idioma"),
    "Id_En": ("English", "English"),
    "Id_Pt": ("Português", "Português"),
    "Id_Es": ("Español", "Español"),
    "Id_5": ("Elige tu idioma", "Elige tu idioma"),
    "Id_6": ("Puedes cambiarlo luego en las opciones.",) * 2,
    "Id_3": ("You can change it later in the options.", "You can change it later in the options."),
    "Id_4": ("Dá para mudar depois nas opções.", "Dá para mudar depois nas opções."),
}
NOMES = ["Chaz", "Alys", "Hahn", "Rune", "Gryz", "Rika", "Demi", "Wren", "Raja", "Kyra", "Seth"]
MUNDOS = [("Motavia", "Motavia"), ("Dezolis", "Dezolis"), ("Rykros", "Rykros"), ("Zelan", "Zelan"), ("Kuran", "Kuran"), ("Air Castle", "Castelo Aéreo")]
LUGARES = [  # na ordem de PlaceNames
    "Piata", "Mile", "Zema", "Birth Valley", ("Bio-Plant", "Bioplanta"), "Molcum", "Krup", ("Valley Maze", "Labirinto do Vale"), "Tonoe",
    ("Tonoe basement", "Porão de Tonoe"), "Nalya", ("Wreckage", "Destroços"), "Aiedo", ("Passageway", "Passagem"), "Kadary", ("Zio's Fort", "Forte de Zio"),
    "Nurvus", ("Machine Center", "Centro de Máquinas"), "Monsen", ("Plate System", "Sist. de Placas"), "Termi", ("Ladea Tower", "Torre Ladea"), "Zelan",
    "Kuran", ("Raja's Temple", "Templo de Raja"), "Ryuon", "Tyler", ("Hangar", "Hangar"), "Zosa", ("Mystery Vale", "Vale Místico"),
    ("Climate Center", "Centro do Clima"), "Reshel", "Meese", ("Ghoul Forest", "Floresta Macabra"), ("Esper Mansion", "Mansão Esper"), "Jut",
    ("Weapon Plant", "Fábrica de Armas"), "Gumbious", ("Air Castle", "Castelo Aéreo"), ("Garuberk Tower", "Torre Garuberk"),
    ("Island Cave", "Caverna da Ilha"), ("Warriors' Temple", "T. dos Guerreiros"), "Uzo", "Torinco", ("Vahal Fort", "Forte Vahal"),
    ("Silence Temple", "Templo do Silêncio"), ("Courage Tower", "Torre da Coragem"), ("Strength Tower", "Torre da Força"),
    ("Elsydeon Cave", "Cav. da Elsydeon"), ("The Edge", "O Limiar"), ("Spaceport", "Espaçoporto"), ("Anger Tower", "Torre da Ira"),
    ("The Hole", "O Buraco"), ("Rappy Cave", "Caverna Rappy")]
assert len(LUGARES) == 54


def cod(s):
    return [0xFE if c == "\n" else COD[c] for c in s] + [0xFF]


def main():
    le_fonte()
    (SAI / "opc_fonte.bin").write_bytes(faz_fonte(1))
    (SAI / "opc_fonte_vazada.bin").write_bytes(faz_fonte(0))
    for nome, im, n in (("opc_eua", reduz(bandeira_eua()), 70), ("opc_brasil", reduz(bandeira_brasil()), 70), ("opc_mexico", bandeira_mexico(), 70), ("opc_plus", plus(), 28)):
        b = para_tiles(im)
        assert len(b) == n * 32
        (SAI / (nome + ".bin")).write_bytes(b)
    L = ["; Gerado por tools/plus_opcoes.py: não editar à mão.", "; Textos das telas do Plus na fonte própria ($FE quebra a linha, $FF termina)."]
    L += [f"OpcG_{n} = {v}" for n, v in (("Zero", COD["0"]), ("Canto", COD_CANTO), ("Traco", COD_TRACO), ("Lado", COD_LADO),
                                          ("Esq", COD["<"]), ("Dir", COD[">"]), ("Traco2", COD["-"]))]
    def db(rot, s):
        b = cod(s)
        L.append(f"{rot}:")
        for i in range(0, len(b), 24):
            L.append("\tdc.b\t" + ", ".join(f"${x:02X}" for x in b[i:i + 24]))
    def par(nome, en, pt, es, maxl=38):
        for s in (en, pt, es):
            for l in s.split("\n"):
                assert len(l) <= maxl, (nome, l, len(l))
        L.append(f"OpcT_{nome}:\tdc.l\tOpcTe_{nome}, OpcT{'e' if en == pt else 'p'}_{nome}, OpcT{'e' if es == en else 'p' if es == pt else 's'}_{nome}")
    assert not set(ES.OPC) - set(T), set(ES.OPC) - set(T)
    todos = {k: (*v, ES.OPC.get(k, v[0])) for k, v in T.items()}
    for i, n in enumerate(NOMES):
        todos[f"Nome{i}"] = (n, n, n)
    for i, n in enumerate(MUNDOS):
        todos[f"Mundo{i}"] = (*n, ES.MUNDOS.get(n[0], n[0]))
    for i, n in enumerate(LUGARES):
        todos[f"Lugar{i}"] = (n, n, n) if isinstance(n, str) else (*n, ES.LUGARES.get(n[0], n[0]))
        assert all(len(x) <= 18 for x in todos[f"Lugar{i}"]), n
    L.append("\teven")
    for k, (en, pt, es) in todos.items():
        if k[:2] in ("O_",):
            assert max(len(en), len(pt), len(es)) <= 20, k
        if k[:2] == "V_":
            assert max(len(en), len(pt), len(es)) <= 15, k
        par(k, en, pt, es, 39 if k.startswith(("M_", "Id_")) else 38)
    for k, (en, pt, es) in todos.items():
        db(f"OpcTe_{k}", en)
        if pt != en:
            db(f"OpcTp_{k}", pt)
        if es not in (en, pt):
            db(f"OpcTs_{k}", es)
    L.append("\teven")
    L.append("OpcX_Tab:\t; par do Mega Drive, par com os botões do Xbox")
    L.extend(f"\tdc.l\tOpcT_{k[2:]}, OpcT_{k}" for k in T if k.startswith("X_")); L.append("\tdc.l\t0")
    (SAI / "opc_textos.asm").write_text("\n".join(L) + "\n", encoding="ascii", errors="replace", newline="\n")
    # charset para escrever nessa fonte dentro do asm (só ASCII)
    C = ["; Gerado por tools/plus_opcoes.py: fonte das telas do Plus para dc.b com texto ASCII."]
    C += [f"\tcharset\t'{a}', '{b}', {COD[a]}" for a, b in (("A", "Z"), ("a", "z"), ("0", "9"))] + ["\tcharset\t' ', 0", f"\tcharset\t'.', {COD['.']}"]
    (SAI / "opc_charset.asm").write_text("\n".join(C) + "\n", newline="\n")
    print(len(LETRAS), "letras")


if __name__ == "__main__":
    main()
