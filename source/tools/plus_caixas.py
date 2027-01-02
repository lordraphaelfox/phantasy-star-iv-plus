"""Caixas da batalha no nosso estilo (v0.16): fontes 'SF' do comando TEXTO do núcleo Steve (versão 2) e a faixa do nome do golpe.
    python tools/plus_caixas.py       (na pasta fonte) -> ../recursos/caixas.bin (depois de veiculo.bin), plus/steve/caixas_end.asm e tools/caixas.png para conferir
Números: Impact; nome do golpe: Perpetua Titling Bold (as duas vêm no Windows; vão desenhadas em imagem, o arquivo da fonte não vai na ROM).
Código da letra na fonte do nome = código do jogo + $20 (o texto do comando acaba em 0, e no jogo 0 é o espaço)."""
import struct
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont
D = Path(__file__).resolve().parents[1] / "ps4disasm"; OUT = D / "plus/steve"; REC = D.parents[1] / "recursos"; K = 4
ANTES = ("recursos.bin", "cartas.bin", "menu.bin", "planetas.bin", "vozes.bin", "veiculo.bin")
def sf(glifos, cw, ch, prim, larguras, lh=0):
    d = b"SF" + bytes([1, 1]) + struct.pack(">HH", prim, len(glifos)) + bytes([cw, ch, 0, lh]) + bytes(4) + bytes(larguras) + bytes(len(larguras) & 1)
    return d + b"".join(glifos)
def si(w, h, quadros, px=0, py=0): return b"SI" + bytes([1, 0]) + struct.pack(">6H", w, h, px, py, len(quadros), 0) + b"".join(quadros)
# o cartão das mensagens: o mesmo traço do cartão de descrição do menu (tools/plus_menu.py), em duas alturas; na ROM estica na largura
MENU = {"__file__": str(Path(__file__).with_name("plus_menu.py"))}; exec(Path(MENU["__file__"]).read_text(encoding="utf-8").rsplit("\nmain()", 1)[0], MENU)
def cartao(alt, sem):
    im = MENU["tinta"](156, alt + 10, 0, alt, sem, pincel=False, dourado=True).transpose(Image.FLIP_LEFT_RIGHT); x0, y0, x1, y1 = im.getchannel("A").point(lambda a: 255 * (a > 128)).getbbox()
    return si(im.width, im.height, [MENU["argb"](im)], (x0 + x1) // 2, (y0 + y1) // 2), x1 - x0, im
def glifo(c, f, cw, ch, base, dx=1):
    """Letra c na célula cw x ch, linha de base em `base`: cobertura de 8 bits e avanço."""
    if not c or c == " ": return bytes(cw * ch), 0
    im = Image.new("L", (cw * K, ch * K)); ImageDraw.Draw(im).text((dx * K, base * K), c, font=f, fill=255, anchor="ls")
    return im.resize((cw, ch), Image.BOX).tobytes(), round(f.getlength(c) / K)
# ---- números: Impact, algarismo de 24 px
NW, NH = 20, 28; FN = ImageFont.truetype("C:/Windows/Fonts/impact.ttf", 29 * K)
num = [glifo(str(i), FN, NW, NH, 26) for i in range(10)]; lnum = max(w for _, w in num) + 1          # largura fixa: o número não dança ao mudar
# ---- nome do golpe: Perpetua Titling Bold, só maiúsculas (minúscula do jogo = a mesma letra), acentos do português
COD = {0: " "}; COD.update({1 + i: chr(65 + i) for i in range(26)}); COD.update({27 + i: str(i) for i in range(10)}); COD.update({37 + i: str(i) for i in range(10)})
COD.update({57 + i: chr(65 + i) for i in range(26)})
COD.update({0x31: "-", 0x32: "!", 0x33: "?", 0x34: ":", 0x35: "°", 0x53: ".", 0x54: "'", 0x55: ",", 0x57: "Ü", 0x7B: "(", 0x7C: ")", 0x7D: "+", 126: "/"})
COD.update({0x58: "Á", 0x59: "À", 0x5B: "Â", 0x5C: "Ã", 0x5D: "É", 0x5E: "Ê", 0x5F: "Í", 0x60: "Ó", 0x61: "Ô", 0x62: "Õ", 0x63: "Ú", 0x64: "Ç", 0x65: "Á", 0x69: "À", 0x6A: "Ñ", 0x6B: "Ã",
            0x6C: "É", 0x6D: "Ñ", 0x6E: "Í", 0x6F: "Ó", 0x70: "¿", 0x73: "¡", 0x74: "Ú", 0x75: "Ç"})
TW, TH = 18, 18; FT = ImageFont.truetype("C:/Windows/Fonts/PERTIBD.TTF", 15 * K)
nome = [glifo(COD.get(c, ""), FT, TW, TH, 15) for c in range(128)]; lnome = [w + 1 if w else 0 for _, w in nome]; lnome[0] = 5
# ---- faixa do nome: corpo escuro que some nas pontas (16 px de altura, esticado na vertical para abrir) e o filete dourado de 1 px
FW = 280
def faixa(h, cor, amax):
    return b"".join(bytes((int(amax * min(1, max(0, 1 - abs(x - FW / 2 + .5) / (FW / 2)) * 1.6)),) + cor) for _ in range(h) for x in range(FW))
def main():
    partes = [("FonteNum", sf([g for g, _ in num], NW, NH, 0x30, [lnum] * 10)), ("FonteNome", sf([g for g, _ in nome], TW, TH, 0x20, lnome)),
              ("Faixa", si(FW, 16, [faixa(16, (8, 8, 16), 205)], FW // 2, 8)), ("Filete", si(FW, 1, [faixa(1, (226, 164, 52), 255)], FW // 2, 0))]
    c1, w1, i1 = cartao(18, 77); c3, w3, i3 = cartao(34, 78); partes += [("Cartao1", c1), ("Cartao3", c3)]; print("cartões", w1, w3, i1.size, i3.size); i1.save(Path(__file__).with_name("caixas_cartao1.png")); i3.save(Path(__file__).with_name("caixas_cartao3.png"))
    base = 0x400000 + sum((REC / f).stat().st_size for f in ANTES); tudo = b""; asm = "; Gerado por tools/plus_caixas.py: endereços em recursos/caixas.bin\n"
    for n, b in partes: asm += f"Cx_{n}	= ${base + len(tudo):X}\n"; tudo += b + bytes(-len(b) % 16)
    asm += f"Cx_NUMW	= {lnum}\nCx_NUMH	= {NH}\nCx_FAIXAW	= {FW}\nCx_CARTAOW	= {min(w1, w3)}\n"
    (REC / "caixas.bin").write_bytes(tudo + b"\xff" * (-len(tudo) % 65536)); (OUT / "caixas_end.asm").write_text(asm, encoding="utf-8", newline="\n")
    f = Image.new("RGB", (330, 110), (70, 74, 60)); x = 2
    for g, w in num: f.paste((255, 255, 255), (x, 2), Image.frombytes("L", (NW, NH), g)); x += lnum
    x = 2; y = 34
    for c in range(128):
        g, _ = nome[c]
        if not lnome[c]: continue
        if x + TW > 326: x = 2; y += TH + 1
        f.paste((255, 206, 96), (x, y), Image.frombytes("L", (TW, TH), g)); x += lnome[c]
    f.resize((f.width * 3, f.height * 3), 0).save(Path(__file__).with_name("caixas.png")); print(len(tudo), asm)
main()
