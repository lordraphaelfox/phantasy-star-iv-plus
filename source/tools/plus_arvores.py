#!/usr/bin/env python3
"""Quadros das copas das árvores (Opc_Agua): cada tile da copa andado 1 ponto para a direita e para a esquerda, a partir do próprio jogo.

    python tools/plus_arvores.py PASTA_TESTES ROM.bin     (usa o mdtest; grava ps4disasm/plus/arvores.bin e arvores.asm)

O ponto que entra por um lado do tile vem do vizinho mais comum nos mapas; o de fora da copa entra transparente.
"""
import json, struct, sys
from collections import Counter, defaultdict
from pathlib import Path
import numpy as np
SAI = Path(__file__).resolve().parent.parent / "ps4disasm/plus"
sys.path.insert(0, sys.argv[1])
from ps4 import Jogo
from wide_ref import Mapas

# arte (rótulo da base, sempre no mesmo lugar da VRAM), mapas de onde sai a vizinhança, grupos (1º tile, quantos, fase), tiles que não mexem
ARTES = [
    ("loc_11C808", (0x10, 0x39, 0x41, 0x4B, 0x54, 0x7B, 0xE0), [(0x7B, 16, 0), (0x97, 4, 1)], (0x88, 0x89)),
    ("loc_13E19C", (0x41,), [(0x295, 2, 1)], ()),
    ("loc_18F1CA", (0x120, 0x126, 0x12D, 0x136), [(0xD8, 4, 0)], ()),
    ("loc_100802", (0,), [(0x65, 12, 0), (0x79, 13, 1), (0x8A, 18, 1)], (0x67, 0x68, 0x69, 0x6A, 0x7B, 0x7C, 0x7D, 0x7E, 0x7F, 0x80, 0x81) + tuple(range(0x92, 0x9A))),
    ("loc_10FF88", (1,), [(0x16, 12, 0)], (0x1B, 0x1C, 0x1D, 0x1E, 0x20)),
]
MUNDO = {0: ("loc_107DC2", (125, 130)), 1: ("loc_115584", (128, 128))}


def tile(v, t):
    a = np.frombuffer(bytes(v[t * 32:t * 32 + 32]), np.uint8)
    return np.stack([a >> 4, a & 15], 1).reshape(8, 8)


def main():
    rom = Path(sys.argv[2]); d = rom.read_bytes()
    j = Jogo(rom, wide=False, oc="400"); md = j.md
    assert j.ate_campo(4000)
    m = Mapas(j)
    dados, asm = bytearray(), ["; Gerado por tools/plus_arvores.py: copas das árvores, por arte de mapa", "PlusC_ArvTab:"]
    corpo = []
    for n, (arte, mapas, grupos, fora) in enumerate(ARTES):
        sel = {t for a, q, _ in grupos for t in range(a, a + q)} - set(fora)
        if arte == "loc_13E19C": sel |= {0x97, 0x98, 0x99, 0x9A}
        esq, dir_, arteV = defaultdict(Counter), defaultdict(Counter), None
        for mp in mapas:
            assert m.ir(mp, *(MUNDO[mp][1] if mp in MUNDO else (0x20, 0x20))), hex(mp)
            j.w8("Opc_Agua", 0); md.run(40)
            v = md.vram()
            if arteV is None: arteV = v
            for t in sel: assert (tile(v, t) == tile(arteV, t)).all(), (hex(mp), hex(t))
            ch = np.array([[md.r16(0xFF6000 + b * 32 + i * 2) for i in range(16)] for b in range(256)]).reshape(256, 4, 4)
            if mp in MUNDO:
                a = j.a(MUNDO[mp][0])
                F = np.concatenate([np.frombuffer(d[p:p + 0x400], np.uint8) for p in struct.unpack(">16I", d[a:a + 64])]).reshape(128, 128)
            else:
                L, H = j.r8("Map_Row_Size_FG") + 1, j.r8("Map_Column_Size_FG") + 1
                F = np.array([[md.r8(j.a("Map_Layout_FG") + r * L + q) for q in range(L)] for r in range(H)])
            C = ch[F].transpose(0, 2, 1, 3).reshape(F.shape[0] * 4, F.shape[1] * 4)
            T = C & 0x7FF
            for y, x in zip(*np.nonzero(np.isin(T, list(sel)))):
                if C[y, x] & 0x1800: continue
                t = int(T[y, x])
                if x: esq[t][int(T[y, x - 1])] += 1
                if x + 1 < T.shape[1]: dir_[t][int(T[y, x + 1])] += 1
        asm.append(f"\tdc.l\t{arte}, .a{n}")
        corpo.append(f".a{n}:\tdc.w\t{len(grupos)}")
        for a, q, fase in grupos:
            qs = [[], [], []]
            for t in range(a, a + q):
                o = tile(arteV, t)
                r, l = o.copy(), o.copy()
                if t in sel and esq[t]:
                    def borda(viz, col, meu):
                        if not viz: return np.zeros(8, np.uint8)
                        k = viz.most_common(1)[0][0]
                        c = tile(arteV, k)[:, col]
                        return c if k in sel else np.where(c > 0, meu, 0)
                    r[:, 1:] = o[:, :-1]; r[:, 0] = borda(esq[t], 7, o[:, 0])
                    l[:, :-1] = o[:, 1:]; l[:, 7] = borda(dir_[t], 0, o[:, 7])
                elif t in sel: print("sem uso", hex(t))
                for k, x in enumerate((o, r, l)): qs[k].append(x)
            # testemunha: tile em que os três quadros são diferentes e cheios
            w = max(range(q), key=lambda i: min((qs[0][i] != qs[1][i]).sum(), (qs[0][i] != qs[2][i]).sum(), (qs[1][i] != qs[2][i]).sum()))
            corpo.append(f"\tdc.w\t${a * 32:X}, {q * 16}, {w * 32}, {fase}\t; tile, palavras, testemunha, fase")
            corpo.append(f"\tdc.l\tPlusC_ArvArte+${len(dados):X}")
            for k in range(3):
                for x in qs[k]:
                    b = x.reshape(-1); dados += bytes(int(b[i]) << 4 | int(b[i + 1]) for i in range(0, 64, 2))
        print(arte, len(sel), "tiles")
    asm += ["\tdc.l\t0"] + corpo + ["\talign\t$2000\t\t; o DMA não pode cruzar 128 KiB", "PlusC_ArvArte:\tbinclude \"plus/arvores.bin\"", "\teven", ""]
    assert len(dados) <= 0x2000, len(dados)
    (SAI / "arvores.bin").write_bytes(dados)
    (SAI / "arvores.asm").write_bytes("\n".join(asm).encode("utf-8"))
    print(len(dados), "bytes")


main()
