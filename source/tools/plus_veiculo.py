"""Arte do menu da batalha de veículo no núcleo Steve: as duas telas que saem do painel (esquerda: SP, alvo e armas; direita: botões), uma por veículo,
o texto usa a letra do jogo.
    python tools/plus_veiculo.py     (na pasta fonte) -> ../recursos/veiculo.bin (depois de vozes.bin), plus/steve/veiculo_end.asm e tools/veiculo.png"""
import struct; from pathlib import Path
from PIL import Image, ImageDraw
D = Path(__file__).resolve().parents[1] / "ps4disasm"; OUT = D / "plus/steve"; REC = D.parents[1] / "recursos"
FT = "C:/Windows/Fonts/consolab.ttf"; K = 4
def si(w, h, quadros, pal=None):
    d = b"".join(quadros); return b"SI" + bytes([0 if pal else 1, 0]) + struct.pack(">6H", w, h, 0, 0, len(quadros), len(pal or [])) + b"".join(struct.pack(">I", c) for c in pal or []) + d
argb = lambda im: b"".join(bytes((a, r, g, b)) for r, g, b, a in im.convert("RGBA").getdata())
# ---- telas: escuro, médio, claro, brilho, luz 1, luz 2 de cada painel (cores lidas da tela de batalha de cada veículo)
VEIC = [((0x15, 0x15, 0x53), (0x5d, 0x5d, 0xa5), (0xaf, 0xaf, 0xec), (0xf4, 0xf4, 0xf4), (0xff, 0x0c, 0xff), (0x00, 0xdd, 0xf2)),      # Land Rover
        ((0x13, 0x13, 0x97), (0x21, 0x63, 0xe8), (0x6d, 0xb5, 0xff), (0xf4, 0xf4, 0xf4), (0xff, 0x4d, 0x00), (0x00, 0xff, 0xf2)),      # Ice Digger
        ((0x46, 0x0d, 0x8d), (0x98, 0x51, 0xda), (0xe2, 0xa3, 0xff), (0xf4, 0xf4, 0xf4), (0x00, 0xff, 0xff), (0xff, 0xb0, 0x20))]      # Hydrofoil
V0, V1, V2, V3 = (0, 0, 0), (0, 0x66, 0x44), (0, 0x96, 0x52), (0, 0xdd, 0x9c)
TW, TH, TOPO = 158, 70, 6               # a tela começa TOPO px abaixo do alto da imagem (a antena de luzes fica em cima)
def tela(v, lado):
    esc, med, cla, br, l1, l2 = VEIC[v]; im = Image.new("RGBA", (TW, TH)); d = ImageDraw.Draw(im); x0, y0, x1, y1, c = 0, TOPO, TW - 1, TH - 1, 6
    ax = 14 if lado == 0 else TW - 46
    d.rectangle((ax, 0, ax + 31, TOPO), fill=med, outline=esc); d.line((ax + 1, 1, ax + 30, 1), fill=cla)
    for k, cor in enumerate((l1, l2, l2, l1, l2)): d.rectangle((ax + 4 + k * 5, 3, ax + 6 + k * 5, 4), fill=cor)
    d.polygon([(x0 + c, y0), (x1 - c, y0), (x1, y0 + c), (x1, y1 - c), (x1 - c, y1), (x0 + c, y1), (x0, y1 - c), (x0, y0 + c)], fill=med, outline=esc)
    d.line((x0 + c, y0 + 1, x1 - c, y0 + 1), fill=br); d.line((x0 + 1, y0 + c, x0 + 1, y1 - c), fill=cla); d.line((x0 + 2, y0 + c - 1, x0 + c - 1, y0 + 2), fill=cla)
    d.line((x0 + c, y1 - 1, x1 - c, y1 - 1), fill=esc); d.line((x1 - 1, y0 + c, x1 - 1, y1 - c), fill=esc)
    a, b, e, f = x0 + 5, y0 + 4, x1 - 5, y1 - 4
    d.polygon([(a + 3, b), (e - 3, b), (e, b + 3), (e, f - 3), (e - 3, f), (a + 3, f), (a, f - 3), (a, b + 3)], fill=V1, outline=V0)
    d.line((a + 4, b + 1, e - 4, b + 1), fill=V3); d.line((a + 1, b + 4, a + 1, f - 4), fill=V3)
    for k, (dx, cor) in enumerate(((0, l1), (10, l2))): d.rectangle((e - 26 + dx, f - 3, e - 19 + dx, f - 2), fill=cor) if lado == 0 else d.rectangle((a + 12 + dx, f - 3, a + 19 + dx, f - 2), fill=cor)
    return im
def main():
    telas = [tela(v, l) for v in range(3) for l in range(2)]; partes = [("Tela", si(TW, TH, [argb(i) for i in telas]))]
    base = 0x400000 + sum((REC / f).stat().st_size for f in ("recursos.bin", "cartas.bin", "menu.bin", "planetas.bin", "vozes.bin")); tudo = b""
    asm = "; Gerado por tools/plus_veiculo.py: endereços em recursos/veiculo.bin\n"
    for n, b in partes: asm += f"Mv_{n}	= ${base + len(tudo):X}\n"; tudo += b + bytes(-len(b) % 16)
    asm += f"Mv_TW	= {TW}\nMv_TH	= {TH}\nMv_TOPO	= {TOPO}\n"
    (REC / "veiculo.bin").write_bytes(tudo + b"\xff" * (-len(tudo) % 65536)); (OUT / "veiculo_end.asm").write_text(asm, encoding="utf-8", newline="\n")
    f = Image.new("RGB", (TW * 2 + 6, (TH + 2) * 3 + 4), (70, 74, 60))
    for k, i in enumerate(telas): f.paste(i, (2 + k % 2 * (TW + 2), 2 + k // 2 * (TH + 2)), i)
    f.resize((f.width * 3, f.height * 3), 0).save(Path(__file__).with_name("veiculo.png")); print(len(tudo)); print(asm)
main()
