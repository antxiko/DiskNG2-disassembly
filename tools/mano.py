#!/usr/bin/env python3
"""Compila las notas a mano, work/mNN.txt (con `4014 texto` como abreviatura de `C 0x4014 texto`), a src/bNN.mano y
comprueba que cada direccion sea una instruccion del listado y que no haya nombres repetidos."""
import difflib, glob, os, re, sys
AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import ver  # noqa: E402

# Codigo repetido entre bancos: (banco y tramo del original, banco y principio de la copia, coletilla de sus nombres).
# Los nombres y los comentarios del original pasan a la copia, instruccion a instruccion.
COPIAS = []
JUEGO = {}


def ins(b):
    if b not in JUEGO:
        JUEGO[b] = [(a, i) for a, i, _ in ver.lineas(b) if a is not None]
    return JUEGO[b]


def norma(i):
    """La instruccion sin las direcciones ni los nombres de etiquetas."""
    g = re.match(r"^(call|jp|jr|djnz)\s+(?:(n?z|n?c|p[oe]?|m),)?\S+$", i)
    return "%s %s" % (g[1], g[2]) if g else i


def main():
    mal, dir_ = 0, {}
    notas = {}
    for f in sorted(glob.glob("work/m[01]?.txt")):
        b = int(f[-6:-4], 16)
        out = []
        for ln in open(f, encoding="utf-8"):
            ln = ln.rstrip("\n")
            if re.match(r"^[0-9a-f]{4} ", ln):
                ln = "C 0x" + ln[:4].upper() + ln[4:]
            out.append(ln)
        notas[b] = out

    def tiene(b):
        return {(p[0], int(p[1], 16)): p for p in (x.split(None, 3 if x[0] == "L" else 2) for x in notas.get(b, []) if x[:2] in ("L ", "C "))}
    for bo, a0, a1, bc, c0, coleta in COPIAS:
        O, K, T, D = ins(bo), ins(bc), tiene(bo), tiene(bc)
        i = next(k for k, x in enumerate(O) if x[0] == a0)
        j = next(k for k, x in enumerate(K) if x[0] == c0)
        if ("B", c0) not in D:
            notas[bc].append("B 0x%04X --- copia de b%02X:%04X ---" % (c0, bo, a0))
        trozo = [x for x in O[i:] if x[0] <= a1]
        otro = K[j:j + len(trozo) + 20]
        for bloque in difflib.SequenceMatcher(None, [norma(x[1]) for x in trozo], [norma(x[1]) for x in otro], False).get_matching_blocks():
            for k in range(bloque.size):
                ao, ac = trozo[bloque.a + k][0], otro[bloque.b + k][0]
                for q in "LC":
                    p = T.get((q, ao))
                    if p and (q, ac) not in D:
                        D[(q, ac)] = p
                        if q == "L":
                            notas[bc].append("L 0x%04X %s_%s  %s" % (ac, p[2], coleta, p[3] if len(p) > 3 else ""))
                        else:
                            notas[bc].append("C 0x%04X %s" % (ac, p[2]))
    visto = {}
    for b in sorted(notas):
        dirs = {a for a, _ in ins(b)}
        hechos = set()
        for ln in notas[b]:
            p = ln.split(None, 3)
            if len(p) > 1 and p[0] in "LC":
                a = int(p[1], 16)
                if a not in dirs:
                    print("b%02X: no es instruccion: %s" % (b, ln[:80])); mal += 1
                if (p[0], a) in hechos:
                    print("b%02X: repetido: %s" % (b, ln[:80])); mal += 1
                hechos.add((p[0], a))
                if p[0] == "L":
                    if p[2] in visto:
                        print("b%02X: nombre repetido (%s): %s" % (b, visto[p[2]], p[2])); mal += 1
                    visto[p[2]] = "b%02X" % b
        # las etiquetas sin nombre propio: el de su rutina y la direccion
        nom = {int(x.split()[1], 16): x.split()[2] for x in notas[b] if x.startswith("L ")}
        actual = None
        for a, i, _ in ver.lineas(b):
            if a is None:
                continue
            if a in nom:
                actual = nom[a]
            elif a in ETI[b] and actual:
                notas[b].append("L 0x%04X %s_%04X" % (a, actual, a))
            elif a in ETI[b]:
                print("b%02X: %04X sin rutina delante" % (b, a)); mal += 1
        open("src/b%02X.mano" % b, "w", encoding="utf-8", newline="\n").write("\n".join(notas[b]) + "\n")
    return 1 if mal else 0


class _Eti(dict):
    """Las direcciones con etiqueta de cada banco: las entradas del trazado y los destinos de salto."""
    def __missing__(self, b):
        import json
        self[b] = set(json.load(open("work/b%02X.trace.json" % b))["entries"]) & {a for a, _ in ins(b)}
        return self[b]


ETI = _Eti()
if __name__ == "__main__":
    sys.exit(main())
