#!/usr/bin/env python3
"""Desenha os três mapas do mundo do Plus (256x256, 4 bpp, uma linha de paleta) a partir do próprio jogo: layout, blocos, tiles e cores.

    python tools/plus_mundo.py PASTA_TESTES ROM.bin     (usa o mdtest; grava ps4disasm/plus/mundo_N.bin e mundo_pal.bin)
"""
import struct, sys
from pathlib import Path
import numpy as np
from PIL import Image
SAI = Path(__file__).resolve().parent.parent / "ps4disasm/plus"
sys.path.insert(0, sys.argv[1])
from ps4 import Jogo
from wide_ref import Mapas


def blocos(md, base, vram, cores):
    """Imagem RGB e máscara de cada bloco de 32x32 (16 palavras de plano)."""
    r = md.ram() if hasattr(md, "ram") else None
    img, op = np.zeros((256, 32, 32, 3)), np.zeros((256, 32, 32), bool)
    for b in range(256):
        for i in range(16):
            w = md.r16(base + b * 32 + i * 2)
            t = np.frombuffer(vram[(w & 0x7FF) * 32:][:32], np.uint8)
            px = np.stack([t >> 4, t & 15], 1).reshape(8, 8)
            if w & 0x800: px = px[:, ::-1]
            if w & 0x1000: px = px[::-1]
            y, x = i // 4 * 8, i % 4 * 8
            img[b, y:y + 8, x:x + 8] = cores[(w >> 13 & 3) * 16 + px]
            op[b, y:y + 8, x:x + 8] = px > 0
    return img, op


def main():
    rom = Path(sys.argv[2])
    d = rom.read_bytes()
    j = Jogo(rom, wide=False, oc="400")
    assert j.ate_campo(4000)
    m = Mapas(j)
    pal = b""
    for n, (x, y) in enumerate(((125, 130), (128, 128), (60, 60))):
        assert m.ir(n, x, y), n
        md = j.md
        md.run(30)
        v, c = md.vram(), md.cram()
        cores = np.array([[(w & 7) * 36, (w >> 3 & 7) * 36, (w >> 6 & 7) * 36] for w in struct.unpack(">64H" if False else "<64H", bytes(c)[:128])] if isinstance(c, (bytes, bytearray))
                         else [[(w & 7) * 36, (w >> 3 & 7) * 36, (w >> 6 & 7) * 36] for w in c], float)
        img, op = blocos(md, 0xFF6000, v, cores)
        if n < 2:
            fg, bg = (("loc_107DC2", "loc_10BE02"), ("loc_115584", "loc_1175C4"))[n]
            def lay(s):
                a = j.a(s)
                return np.concatenate([np.frombuffer(d[p:p + 0x400], np.uint8) for p in struct.unpack(">16I", d[a:a + 64])]).reshape(128, 128)
            F, B, L = lay(fg), lay(bg), 128
        else:
            L = j.r8("Map_Row_Size_FG") + 1
            H = j.r8("Map_Column_Size_FG") + 1
            def lay(s):
                return np.array([[md.r8(j.a(s) + r * L + q) for q in range(L)] for r in range(H)], np.uint8)
            F, B = lay("Map_Layout_FG"), lay("Map_Layout_BG")
            print("Rykros", L, H)
        q = 256 // L                       # pontos por bloco
        s = 32 // q
        A = np.zeros((F.shape[0] * 32, L * 32, 3), np.float32)
        for r in range(F.shape[0]):
            for k in range(L):
                f, b = F[r, k], B[r, k]
                im = np.where(op[b][..., None], img[b], cores[0])
                A[r * 32:r * 32 + 32, k * 32:k * 32 + 32] = np.where(op[f][..., None], img[f], im)
        P = A.reshape(F.shape[0] * q, s, 256, s, 3).mean((1, 3)).clip(0, 255).astype(np.uint8)
        im = Image.new("RGB", (256, 256))
        im.paste(Image.fromarray(P), (0, 0))
        # 13 cores do mapa em 1..13; 0 = não explorado, 14 e 15 livres para marcas
        qz = im.quantize(13, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)
        pl = np.array(qz.getpalette()[:39]).reshape(-1, 3)
        ix = np.array(qz) + 1
        im2 = np.zeros((256, 256, 3), np.uint8)
        t = np.array([[0, 0, 0]] + [list(np.round(c / 36.0).clip(0, 7) * 36) for c in pl], np.uint8)
        im2 = t[ix]
        Image.fromarray(im2).save(Path(sys.argv[3]) / f"mundo{n}.png") if len(sys.argv) > 3 else None
        out = bytearray()
        for ty in range(0, 256, 8):
            for tx in range(0, 256, 8):
                b = ix[ty:ty + 8, tx:tx + 8].reshape(-1)
                out += bytes(int(b[i]) << 4 | int(b[i + 1]) for i in range(0, 64, 2))
        (SAI / f"mundo_{n}.bin").write_bytes(out)
        ws = [0x0200] + [int(round(c[0] / 36)) * 2 | int(round(c[1] / 36)) * 32 | int(round(c[2] / 36)) * 512 for c in pl.astype(float)]
        pal += struct.pack(">16H", *(ws + [0] * (14 - len(ws)) + [0x000E, 0x0EEE]))
    (SAI / "mundo_pal.bin").write_bytes(pal)


main()
