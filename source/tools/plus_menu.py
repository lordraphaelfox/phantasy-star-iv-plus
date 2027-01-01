"""Menus da batalha em placas de tinta: arte, letra e botões.
    python tools/plus_menu.py       (na pasta fonte) -> ../recursos/menu.bin (depois de cartas.bin), plus/steve/menu_end.asm, menu_letra.bin e tools/menu.png para conferir"""
import struct, random, math
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont, ImageFilter
D = Path(__file__).resolve().parents[1] / "ps4disasm"; OUT = D / "plus/steve"; REC = D.parents[1] / "recursos"
FT = "C:/Windows/Fonts/palab.ttf"; K = 4                       # desenha 4x maior e reduz
OURO = (226, 164, 52)
def si(w, h, quadros, pal=None):
    d = b"".join(quadros); return b"SI" + bytes([0 if pal else 1, 0]) + struct.pack(">6H", w, h, 0, 0, len(quadros), len(pal or [])) + b"".join(struct.pack(">I", c) for c in pal or []) + d
argb = lambda im: b"".join(bytes((a, r, g, b)) for r, g, b, a in im.getdata())
# ---- letra: versaletes; código do jogo -> glifo; acento solto ($7F, n) + letra -> glifo composto
COD = {0: " "}; COD.update({1 + i: chr(65 + i) for i in range(26)}); COD.update({27 + i: str(i) for i in range(10)}); COD.update({37 + i: str(i) for i in range(10)})
COD.update({57 + i: chr(97 + i) for i in range(26)})
COD.update({0x31: "-", 0x32: "!", 0x33: "?", 0x34: ":", 0x35: "°", 0x53: ".", 0x54: "'", 0x55: ",", 0x57: "ü", 0x7B: "(", 0x7C: ")", 0x7D: "+", 126: "/"})
COD.update({0x58: "á", 0x59: "à", 0x5B: "â", 0x5C: "ã", 0x5D: "é", 0x5E: "ê", 0x5F: "í", 0x60: "ó", 0x61: "ô", 0x62: "õ", 0x63: "ú", 0x64: "ç", 0x65: "Á", 0x69: "À", 0x6A: "Â", 0x6B: "Ã",
            0x6C: "É", 0x6D: "Ê", 0x6E: "Í", 0x6F: "Ó", 0x70: "Ô", 0x73: "Õ", 0x74: "Ú", 0x75: "Ç"})
glifos = [COD.get(c, "") for c in range(128)]; ACE = bytearray(5 * 128)
for n, tab in enumerate(("áéíóúÁÉÍÓÚ", "àÀ", "âêôÂÊÔ", "ãõÃÕ", "çÇ")):
    base = str.maketrans("áéíóúàâêôãõçÁÉÍÓÚÀÂÊÔÃÕÇ", "aeiouaaeoaocAEIOUAAEOAOC")
    for ch in tab: ACE[n * 128 + [c for c, v in COD.items() if v == ch.translate(base)][0]] = [c for c, v in COD.items() if v == ch][0]
GW, GH = 16, 17; GR, PQ = ImageFont.truetype(FT, 11 * K), ImageFont.truetype(FT, 9 * K)
def letra(c):
    if not c or c == " ": return bytes(GW * GH), 3 if c else 0
    f = GR if c.isupper() or not c.isalpha() else PQ; c = c.upper(); im = Image.new("L", (GW * K, GH * K)); ImageDraw.Draw(im).text((K, 13 * K), c, font=f, fill=255, anchor="ls")
    t = im.resize((GW, GH), Image.BOX); s = Image.new("L", (GW, GH)); s.paste(t, (1, 1)); s = Image.eval(s.filter(ImageFilter.BoxBlur(.6)), lambda v: min(255, v * 2))
    return bytes(min(15, round((a / 255) ** .8 * 15)) * 4 + round(b / 255 * 3) for a, b in zip(t.getdata(), s.getdata())), max(2, round(f.getlength(c) / K + .2))
def paleta(cor):
    p = []
    for t in range(16):
        for s in range(4):
            a, b = t / 15, s / 3 * .8; x = a + b * (1 - a); p.append(0 if x == 0 else round(x * 255) << 24 | round(cor[0] * a / x) << 16 | round(cor[1] * a / x) << 8 | round(cor[2] * a / x))
    return p
CORES = {"Branco": (250, 246, 232), "Ouro": (255, 206, 96), "Cinza": (128, 124, 116), "Fraco": (255, 128, 84), "Resiste": (148, 172, 196)}
# ---- placas
def borda(r, a, b, passo, forca): return [(a + (b - a) * i / passo, r.uniform(-forca, forca)) for i in range(passo + 1)]
def tinta(w, h, incl, alt, sem, filete=True, pincel=True, dourado=False):
    """Placa preta de borda rasgada: começa em x=6; alt = altura; incl = descida por px"""
    r = random.Random(sem); im = Image.new("RGBA", (w * K, h * K)); topo = (h - alt - abs(incl) * w) / 2 + (abs(incl) * w if incl < 0 else 0)
    y = lambda x, dy: (topo + incl * x + dy) * K; d = ImageDraw.Draw(im); X0, X1 = 6, w - 12
    if pincel:                                                  # pincelada dourada por baixo
        a, b = r.uniform(.30, .40) * w, r.uniform(.80, .9) * w
        for i in range(26):
            u = r.uniform(a - 14, b); v = u + r.uniform(8, 34); k = alt + r.uniform(-3.5, 2.2) * (1 - abs((u - a) / (b - a) - .3)); d.line([(u * K, y(u, k)), (min(v, b + 12) * K, y(min(v, b + 12), k + r.uniform(-.4, .4)))], fill=OURO + (r.randint(150, 255),), width=r.choice((2, 3, 5)))
        d.polygon([(26 * K, y(26, .5)), (44 * K, y(44, -3.6)), (39 * K, y(39, .5))], fill=OURO + (235,))
    corpo = Image.new("RGBA", im.size); c = ImageDraw.Draw(corpo)
    cima = [(x * K, y(x, dy)) for x, dy in borda(r, X0, X1, w // 5, .45)]; baixo = [(x * K, y(x, alt + dy)) for x, dy in borda(r, X0, X1, w // 5, .45)]
    direita = [((X1 + r.uniform(-9, 8)) * K, y(X1, alt * i / 9)) for i in range(1, 9)]
    c.polygon(cima + direita + baixo[::-1], fill=(10, 10, 12, 226))
    for i in range(w // 7):                                     # respingos e falhas do pincel no fim
        u = X1 + r.uniform(-20, 10); v = r.uniform(0, alt); c.line([(u * K, y(u, v)), ((u + r.uniform(3, 10)) * K, y(u + 6, v))], fill=(10, 10, 12, r.choice((0, 0, 200))), width=r.choice((1, 2, 3)))
    for i in range(10):                                         # riscos claros dentro
        u = r.uniform(X0 + 40, X1 - 20); v = r.uniform(2, alt - 2); c.line([(u * K, y(u, v)), ((u + r.uniform(6, 26)) * K, y(u + 14, v))], fill=(60, 56, 50, 200), width=1)
    im.alpha_composite(corpo); d = ImageDraw.Draw(im)
    if filete:
        k = OURO if dourado else (214, 208, 190); d.line([(X0 * K, y(X0, alt - 1.2)), (w * .62 * K, y(w * .62, alt - 1.2))], fill=k + (150,), width=3)
        d.line([((X0 + .5) * K, y(X0, -1)), ((X0 + .5) * K, y(X0, alt + 1))], fill=k + (255,), width=5 if dourado else 3)
    if dourado: d.line([(X0 * K, y(X0, .6)), (w * .8 * K, y(w * .8, .6))], fill=OURO + (220,), width=3)
    p = im.convert("RGBa").resize((w, h), Image.BOX).convert("RGBA"); return p
# ---- botões
BW, BH = 26, 17
def botao(nome, cor, xbox):
    im = Image.new("RGBA", (BW * K, BH * K)); d = ImageDraw.Draw(im); cx, cy = BW * K / 2, BH * K / 2
    largo = nome in ("LB", "RB", "LT", "RT", "START", "MODE"); m = {"LB": 9.5, "RB": 9.5, "LT": 9.5, "RT": 9.5, "START": 12.5, "MODE": 12}.get(nome, 7.4) * K; n = (6 if largo else 7.4) * K
    f = (12, 12, 14, 245); an = (236, 230, 212, 255)
    if largo: d.rounded_rectangle([cx - m, cy - n, cx + m, cy + n], 4 * K, fill=f, outline=an, width=K)
    else: d.ellipse([cx - m, cy - n, cx + m, cy + n], fill=f, outline=an, width=K)
    if nome == "≡":
        for i in (-1, 0, 1): d.line([cx - 3 * K, cy + i * 2.4 * K, cx + 3 * K, cy + i * 2.4 * K], fill=an, width=K)
    elif nome == "+":
        for s in (-1, 1): d.polygon([(cx + s * 5.2 * K, cy), (cx + s * 1.4 * K, cy - 3.4 * K), (cx + s * 1.4 * K, cy + 3.4 * K)], fill=an)
    else: d.text((cx, cy + .2 * K), nome, font=ImageFont.truetype("C:/Windows/Fonts/arialbd.ttf", round((7 if nome in ("START", "MODE") else 8.5 if largo else 10.5) * K)), fill=cor + (255,), anchor="mm")
    return im.convert("RGBa").resize((BW, BH), Image.BOX).convert("RGBA")
CL = (240, 236, 220)
# ordem: A B C X Y Z START direcional MODE do Mega Drive; no Xbox, o que o .rmp põe em cada um
MD = [(n, CL) for n in ("A", "B", "C", "X", "Y", "Z", "START", "+", "MODE")]
XB = [("X", (96, 160, 255)), ("B", (255, 96, 80)), ("A", (120, 220, 96)), ("Y", (255, 208, 64)), ("LB", CL), ("RB", CL), ("LT", CL), ("+", CL), ("RT", CL)]
LW = 25                                                       # a folha; os losangos encostam à direita, o de usos é mais largo ("x12")
def losango(cor, larg, claro=90):
    im = Image.new("RGBA", (LW * K, 17 * K)); d = ImageDraw.Draw(im); e = LW - larg; m = e + larg / 2; p = [(m * K, .5 * K), ((LW - .5) * K, 8.5 * K), (m * K, 16.5 * K), ((e + .5) * K, 8.5 * K)]
    d.polygon(p, fill=cor + (255,)); d.line(p + p[:1], fill=tuple(min(255, c + claro) for c in cor) + (255,), width=K); return im.convert("RGBa").resize((LW, 17), Image.BOX).convert("RGBA")
# TP, TP que não dá, usos ("xN"), sem usos
LOSANGOS = [((36, 84, 176), 21, 90), ((44, 50, 64), 21, 46), ((176, 44, 40), 25, 90), ((66, 44, 42), 25, 46)]
def main():
    G = [letra(c) for c in glifos]; partes = [("Fonte", si(GW, GH, [g for g, _ in G], paleta(CORES["Branco"])))]
    partes += [("Pal" + n, b"".join(struct.pack(">I", c) for c in paleta(v))) for n, v in CORES.items()]
    vira = lambda q: [i.transpose(Image.FLIP_LEFT_RIGHT) for i in q]; reta = lambda w, alt, sem, **k: tinta(w, alt + 10, 0, alt, sem, pincel=False, **k)
    # retas, com a borda firme do lado do personagem: metade para a direita, metade espelhada para a esquerda
    p, g = [reta(92, 14, s) for s in (3, 8, 21, 34)], [reta(124, 14, s) for s in (5, 6)]
    folhas = {"Placa": p + vira(p), "PlacaG": g + vira(g), "Faixa": [reta(130, 12, s) for s in (1, 2, 40)] + [reta(130, 12, 4, dourado=True)], "Cartao": vira([reta(156, 48, 77, dourado=True)]),
              "Botao": [botao(*b, 0) for b in MD] + [botao(*b, 1) for b in XB], "Losango": [losango(*q) for q in LOSANGOS]}
    partes += [(n, si(*q[0].size, [argb(i) for i in q])) for n, q in folhas.items()]
    base = 0x400000 + sum((REC / f).stat().st_size for f in ("recursos.bin", "cartas.bin")); tudo = b""; asm = "; Gerado por tools/plus_menu.py: endereços em recursos/menu.bin\n"
    for n, b in partes: asm += f"Mn_{n}	= ${base + len(tudo):X}\n"; tudo += b + bytes(-len(b) % 16)
    (REC / "menu.bin").write_bytes(tudo + b"\xff" * (-len(tudo) % 65536)); (OUT / "menu_end.asm").write_text(asm, encoding="utf-8", newline="\n"); (OUT / "menu_letra.bin").write_bytes(bytes(w for _, w in G) + ACE)
    f = Image.new("RGB", (460, 330), (70, 74, 60)); y = 2; x = 2
    for q in folhas.values():
        for i in q:
            if x + i.width > 455: x = 2; y += alt + 2
            f.paste(i, (x, y), i); x += i.width + 3; alt = i.height
        x = 2; y += alt + 2
    f.resize((f.width * 3, f.height * 3), 0).save(Path(__file__).with_name("menu.png")); print(len(tudo), asm)
main()
