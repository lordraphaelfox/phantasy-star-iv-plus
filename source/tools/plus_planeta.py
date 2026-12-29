#!/usr/bin/env python3
"""Mapas inteiros dos três mundos para o comando PLANETA do núcleo Steve (mergulho ao carregar), a partir do próprio jogo.

    python tools/plus_planeta.py ROM.bin     (de fonte/; usa o mdtest; grava ../recursos/planetas.bin e ps4disasm/plus/steve/planeta_dados.asm)

Blocos de 32x32 sem repetição, cada um também em 16, 8, 4, 2 e 1 ponto de lado (a média), com uma paleta de até 256 cores por mundo.
"""
import struct, sys
from pathlib import Path
import numpy as np
from PIL import Image
AQUI = Path(__file__).resolve().parent; PROJ = AQUI.parent.parent; SAI = AQUI.parent / "ps4disasm/plus/steve"
sys.path[:0] = [str(PROJ / "testes"), str(PROJ.parent / "phantasy-star-iv/testes")]
from ps4 import Jogo
from wide_ref import Mapas
REC = PROJ / "recursos"
BASE = 0x400000 + sum((REC / n).stat().st_size for n in ("recursos.bin", "cartas.bin", "menu.bin"))


def blocos(md, base, vram, cores):
    img, op = np.zeros((256, 32, 32, 3), np.uint8), np.zeros((256, 32, 32), bool)
    for b in range(256):
        for i in range(16):
            w = md.r16(base + b * 32 + i * 2)
            t = np.frombuffer(vram[(w & 0x7FF) * 32:][:32], np.uint8)
            px = np.stack([t >> 4, t & 15], 1).reshape(8, 8)
            if w & 0x800: px = px[:, ::-1]
            if w & 0x1000: px = px[::-1]
            y, x = i // 4 * 8, i % 4 * 8
            img[b, y:y + 8, x:x + 8] = cores[(w >> 13 & 1) * 16 + px]
            op[b, y:y + 8, x:x + 8] = px > 0
    return img, op


def main():
    rom = Path(sys.argv[1]); d = rom.read_bytes()
    j = Jogo(rom, wide=False, oc="400"); assert j.ate_campo(4000)
    m = Mapas(j); saida, ends = b"", []
    for n, (x, y) in enumerate(((125, 130), (128, 128), (60, 60))):
        assert m.ir(n, x, y), n
        md = j.md; md.run(30)
        v, c = md.vram(), md.cram()
        c = struct.unpack("<64H", bytes(c)[:128]) if isinstance(c, (bytes, bytearray)) else c
        cores = np.array([[NIVEL[w >> s & 7] for s in (0, 3, 6)] for w in c], np.uint8)
        img, op = blocos(md, 0xFF6000, v, cores)
        if n < 2:
            fg, bg = (("loc_107DC2", "loc_10BE02"), ("loc_115584", "loc_1175C4"))[n]
            def lay(s):
                a = j.a(s)
                return np.concatenate([np.frombuffer(d[p:p + 0x400], np.uint8) for p in struct.unpack(">16I", d[a:a + 64])]).reshape(128, 128)
        else:
            L, H = j.r8("Map_Row_Size_FG") + 1, j.r8("Map_Column_Size_FG") + 1
            def lay(s):
                return np.array([[md.r8(j.a(s) + r * L + q) for q in range(L)] for r in range(H)], np.uint8)
        F, B = (lay(fg), lay(bg)) if n < 2 else (lay("Map_Layout_FG"), lay("Map_Layout_BG"))
        pares, ix = np.unique(F.astype(int) * 256 + B, return_inverse=True)
        bl = np.zeros((len(pares), 32, 32, 3), np.uint8)
        for k, p in enumerate(pares):
            f, b = p >> 8, p & 255
            bl[k] = np.where(op[f][..., None], img[f], np.where(op[b][..., None], img[b], cores[0]))
        niveis = [bl]
        for _ in range(5):
            q = niveis[-1].astype(float); s = q.shape[1] // 2
            niveis.append(q.reshape(len(q), s, 2, s, 2, 3).mean((2, 4)))
        exatas = np.unique(bl.reshape(-1, 3), axis=0)
        resto = np.concatenate([q.reshape(-1, 3) for q in niveis[1:]]).clip(0, 255).astype(np.uint8)
        # cada nível pesa igual
        pesos = np.concatenate([np.repeat(q.reshape(-1, 3), 4 ** k, 0) for k, q in enumerate(niveis[1:])]).clip(0, 255).astype(np.uint8)
        im = Image.fromarray(pesos[: len(pesos) // 512 * 512].reshape(-1, 512, 3)).quantize(256 - len(exatas), method=Image.Quantize.MEDIANCUT)
        pal = np.concatenate([exatas, np.array(im.getpalette()[: (256 - len(exatas)) * 3], np.uint8).reshape(-1, 3)])
        def indices(q, p):
            u, inv = np.unique(q.reshape(-1, 3).clip(0, 255).astype(np.uint8), axis=0, return_inverse=True)
            r = np.concatenate([((u[i:i + 4096, None].astype(int) - p[None].astype(int)) ** 2 * (3, 4, 2)).sum(2).argmin(1) for i in range(0, len(u), 4096)])
            return r[inv.reshape(-1)].astype(np.uint8)
        dados = b"".join(indices(q, exatas if k == 0 else pal).tobytes() for k, q in enumerate(niveis))
        h, w = F.shape
        ix = ix.reshape(h, w)
        if h < w:                                                   # Rykros não é quadrado: o que falta repete
            ix = np.concatenate([ix] * (w // h + 1))[:w]; h = w
        peca = struct.pack(">2sBBHHHHHH", b"SI", 2, 0, w * 32, h * 32, 0, 0, len(pares), len(pal))
        peca += b"".join(struct.pack(">I", 0xFF000000 | int(r) << 16 | int(g) << 8 | int(b)) for r, g, b in pal) + ix.astype(">u2").tobytes() + dados
        peca += bytes(-len(peca) % 16)
        ends.append((BASE + len(saida), w * 32, h * 32)); saida += peca
        print(n, F.shape, "blocos", len(pares), "cores", len(exatas), len(peca))
    saida += bytes(-len(saida) % 0x10000)
    (REC / "planetas.bin").write_bytes(saida)
    # raio (16.16, em fração do raio final) e quanto falta girar (0.16), quadro a quadro
    N = 230; linhas = ["; Gerado por tools/plus_planeta.py: endereços em recursos/planetas.bin e o caminho do mergulho", "Pl_Mundos:"]
    linhas += [f"\tdc.l\t${a:X}\t\t; {w}x{h}" for a, w, h in ends] + [f"Pl_QUADROS\t= {N}", "Pl_Caminho:\t; raio sobre o final (0.16), giro que falta (0.16)"]
    for i in range(N):
        t = min(1, (i + 1) / (N - 6))                                      # os 6 últimos parados, ponto a ponto com a tela do jogo
        e = t * t * t * (t * (6 * t - 15) + 10) * 0.75 + t * 0.25          # parte e chega macio, sem parar
        e = 1 - (1 - e) ** 1.15
        r = np.exp(np.log(0.055) * (1 - e)); g = (1 - t) ** 3
        linhas.append(f"\tdc.w\t{min(65535, round(r * 65536))}, {round(g * 65535)}")
    (SAI / "planeta_dados.asm").write_text("\n".join(linhas) + "\n", encoding="utf-8", newline="\n")
    print(hex(BASE), len(saida))


NIVEL = [34 * i for i in range(8)]                                   # as cores do motor (steve_vdp.c)
main()
