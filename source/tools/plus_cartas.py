"""Cartas do grupo na batalha, com o rosto de cada um: retratos de diálogo do próprio jogo + moldura, nome e fonte dos menus.
    python tools/plus_cartas.py       (na pasta fonte) -> ../recursos/cartas.bin (depois de recursos.bin), cartas_end.asm e tools/cartas.png para conferir"""
import struct
from pathlib import Path
from PIL import Image
from nemesis_dec import nemesis
D = Path(__file__).resolve().parents[1] / "ps4disasm"; OUT = D / "plus/steve"
NOMES = "Chaz Alys Hahn Rune Gryz Rika Demi Wren Raja Kyra Seth".split()
LINHA2 = [0x0, 0x0, 0x16d, 0xdb, 0xef, 0x5d, 0xb, 0x71, 0x61, 0x159, 0x1b2, 0x77, 0xcf, 0x6, 0xc8, 0x1ff]     # CRAM das janelas de diálogo
rgb = lambda v: tuple((v >> s & 7) * 255 // 7 for s in (0, 3, 6))
F = (D / "vwf/menufont.bin").read_bytes(); W = bytearray((D / "vwf/menuwidth.bin").read_bytes())
ACENTOS = {1: "2040", 2: "4020", 3: "6090", 4: "50A0", 5: "00000000000000" "40"}
glifo = [bytearray(F[c * 8:c * 8 + 8]) for c in range(128)] + [bytearray(8) for _ in range(8)]
glifo[126] = bytearray([0x10, 0x10, 0x20, 0x20, 0x40, 0x80, 0x80, 0]); W[126] = 5
for k, h in ACENTOS.items(): b = bytes.fromhex(h); glifo[128 + k][:len(b)] = b
def si(w, h, quadros, pal):
    dados = b"".join(quadros); assert len(dados) == w * h * len(quadros)
    return b"SI" + bytes([0, 0]) + struct.pack(">6H", w, h, 0, 0, len(quadros), len(pal)) + b"".join(struct.pack(">I", c) for c in pal) + dados
def fonte():
    q = []
    for g in glifo:
        b = bytearray(90)
        for y in range(8):
            for x in range(8):
                if g[y] >> (7 - x) & 1:
                    b[(y + 1) * 9 + x + 1] = b[(y + 1) * 9 + x + 1] or 2; b[y * 9 + x] = 1
        q.append(bytes(b))
    return si(9, 10, q, [0, 0xFFFFFFFF, 0xFF0A1238])
cod = lambda c: ord(c) - 64 if c.isupper() else ord(c) - 97 + 57
def texto(im, x, y, s, cor):
    for c in s:
        c = cod(c)
        for dx, dy, k in ((1, 1, (10, 18, 56)), (0, 0, cor)):
            for j in range(8):
                for i in range(8):
                    if glifo[c][j] >> (7 - i) & 1: im.putpixel((x + i + dx, y + j + dy), k + (255,))
        x += W[c]
def carta(rosto, nome, w, wr, xt):
    im = Image.new("RGBA", (w, 48))
    for y in range(48):
        for x in range(w):
            d = min(x, w - 1 - x, y, 47 - y); canto = min(x, w - 1 - x) + min(y, 47 - y)
            if canto < 2: continue
            t = y / 47; f = tuple(round(a + (b - a) * t) for a, b in zip((56, 92, 192), (22, 44, 124)))
            im.putpixel((x, y), ((206, 216, 248) if d == 0 or canto < 3 else (18, 30, 84) if d == 1 else f) + (255,))
    corte = (48 - wr) // 2; im.paste(rosto.crop((corte, 2, corte + wr, 46)), (2, 2))
    for y in range(2, 46): im.putpixel((2 + wr, y), (18, 30, 84, 255))
    texto(im, xt, 3, nome, (255, 255, 255))
    for y, s in ((23, "HP"), (34, "TP")):
        texto(im, xt, y, s, (152, 180, 240))
        for x in range(xt, w - 4):
            for j in (8, 9): im.putpixel((x, y + j), (12, 18, 52, 255))
    return im
def main():
    A, B = [], []; partes = []
    for n in NOMES:
        q, px = nemesis((D / f"field/portrait art/nemesis/{n}.bin").read_bytes()); r = Image.new("RGBA", (48, 48))
        for t in range(36):
            for i in range(64): r.putpixel((t % 6 * 8 + i % 8, t // 6 * 8 + i // 8), rgb(LINHA2[px[t * 64 + i]]) + (255,))
        A.append(carta(r, n, 124, 44, 50)); B.append(carta(r, n, 78, 36, 41))
    for nome, L in (("larga", A), ("fina", B)):
        pal = {(0, 0, 0, 0): 0}; qs = []
        for im in L: qs.append(bytes(pal.setdefault(p, len(pal)) for p in im.getdata()))
        assert len(pal) <= 256, len(pal)
        partes.append((nome, si(*L[0].size, qs, [p[3] << 24 | p[0] << 16 | p[1] << 8 | p[2] for p in pal])))
    partes.append(("fonte", fonte())); REC = D.parents[1] / "recursos"; base = 0x400000 + (REC / "recursos.bin").stat().st_size; tudo = b""; asm = "; Gerado por tools/plus_cartas.py: endereços em recursos/cartas.bin\n"
    for n, b in partes: asm += f"Ct_Arte{n.capitalize()}	= ${base + len(tudo):X}\n"; tudo += b + bytes(-len(b) % 16)
    (REC / "cartas.bin").write_bytes(tudo + b"\xff" * (-len(tudo) % 65536)); (OUT / "cartas_end.asm").write_text(asm, encoding="utf-8", newline="\n"); (OUT / "cartas_larg.bin").write_bytes(bytes(W))
    f = Image.new("RGB", (128 * 3 + 4, 50 * 8), (10, 16, 48))
    for k, im in enumerate(A): f.paste(im, (k % 3 * 128 + 2, k // 3 * 50), im)
    for k, im in enumerate(B[:11]): f.paste(im, (k % 4 * 80, 200 + k // 4 * 50), im)
    f.resize((f.width * 2, f.height * 2), 0).save(Path(__file__).with_name("cartas.png"))
main()
