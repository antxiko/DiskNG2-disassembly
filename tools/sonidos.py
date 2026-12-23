#!/usr/bin/env python3
"""Las siete musicas del menu, por el PSG y por el MSX-MUSIC, ejecutando su motor: 6587 pide una y 6605 es un cuadro. Lo que
escribe a los puertos va a tools/fmsynth.c, que sintetiza los dos chips. Ninguna da vueltas: acaban en 0xFE y el menu pasa a la
siguiente. Se graba entera, una vez.

Y el sonido del Mappy del disquete frente al del cartucho.

Uso: sonidos.py <carpeta_mp3>
"""
import os
import struct
import subprocess
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(AQUI)
sys.path.insert(0, AQUI)
from disco_run import GCC, Disco  # noqa: E402

CPU = 3579545.0
FS = CPU / 72
SALIDA = 44100
EXE, FUENTE = os.path.join(RAIZ, "work", "fmsynth.exe"), os.path.join(AQUI, "fmsynth.c")
GANANCIA = {"psg": (0.70, 0.90), "fm": (0.42, 0.90)}     # el equilibrio de openMSX (ver fmsynth.c)
SITIO = 0xE000                                           # RAM libre para el trocito que llama al motor


def corre(n, chip, tope=60 * 300):
    """(preparacion, cuadros [(chip, registro, valor)])."""
    g = Disco(fm=chip == "fm")
    g.hasta(0x43D9)                                      # el menu, ya preparado y con el MSX-MUSIC buscado
    assert (g.mem[0x792A] != 0xFF) == (chip == "fm")
    # di / ld a,n / call 6587 / <CUADRO> nop / call 6605 / jr CUADRO
    cod = bytes([0xF3, 0x3E, 0x80 | n, 0xCD, 0x87, 0x65, 0x00, 0xCD, 0x05, 0x66, 0x18, 0xFA])
    for i, b in enumerate(cod):
        g.mem[SITIO + i] = b
    g.z.pc, g.z.sp, g.z.iff = SITIO, 0xDF00, 0
    g.sonidos()
    g.hasta(SITIO + 6)
    ini, out = [x[1:] for x in g.sonidos()], []
    for k in range(tope):
        g.hasta(SITIO + 6)
        out.append([x[1:] for x in g.sonidos()])
        if g.mem[0x7921]:                                # se ha acabado
            return ini, out
    raise RuntimeError("no acaba: %d" % n)


def mappy(como, cuadros=1500):
    """El Mappy del disquete, o con sus tres llamadas a WRTPSG del cartucho: el titulo, la musica y la partida sin tocar nada."""
    from disco_run import con_cartucho, juego
    g = juego(2, imagen=con_cartucho(2) if como == "cartucho" else None)
    g.hasta(g.w(0x4002))
    g.sonidos()
    out = []
    for k in range(cuadros):
        if k in (200, 210):
            g.tecla(*(["espacio"] if k == 200 else []))
        g.corre(1)
        out.append([x[1:] for x in g.sonidos()])
    return [], out


def sintetiza(inicio, cuadros, chip):
    import numpy as np
    if not os.path.exists(EXE) or os.path.getmtime(EXE) < os.path.getmtime(FUENTE):
        subprocess.check_call([GCC, "-O2", "-o", EXE, FUENTE, "-lm"], env=dict(os.environ, PATH=os.path.dirname(GCC) + os.pathsep + os.environ["PATH"]))
    ent, sal = os.path.join(RAIZ, "work", "fm_ev.bin"), os.path.join(RAIZ, "work", "fm_sal.raw")
    with open(ent, "wb") as f:
        for k, c in enumerate([inicio] + cuadros):
            t = int(round(max(k - 1, 0) * FS / 60))
            for q, r, v in c:
                f.write(struct.pack("<IBBBB", t, q, r, v, 0))
    gp, gf = GANANCIA[chip]
    subprocess.check_call([EXE, ent, sal, str(int(len(cuadros) * FS / 60))], env=dict(os.environ, FM_GPSG=str(gp), FM_GFM=str(gf)))
    return np.fromfile(sal, dtype=np.int16)


def mp3(x, ruta):
    import lameenc
    import numpy as np
    pico = np.max(np.abs(x))
    if pico > 32000:
        x = x * (32000 / pico)
    e = lameenc.Encoder()
    e.set_bit_rate(96), e.set_in_sample_rate(SALIDA), e.set_channels(1), e.set_quality(2)
    with open(ruta, "wb") as f:
        f.write(e.encode(x.astype(np.int16).tobytes()) + e.flush())


if __name__ == "__main__":
    import numpy as np
    os.makedirs(sys.argv[1], exist_ok=True)
    for como in ("disco", "cartucho"):
        x = sintetiza(*mappy(como), "psg").astype(float)
        mp3(x, os.path.join(sys.argv[1], "mappy_%s.mp3" % como))
        print("mappy %-8s %6.1f s  pico %5d  media %5d" % (como, len(x) / SALIDA, np.max(np.abs(x)), np.sqrt(np.mean(x * x))), flush=True)
    for n in range(7):
        for chip in ("psg", "fm"):
            ini, c = corre(n, chip)
            x = sintetiza(ini, c + [[]] * 45, chip).astype(float)
            mp3(x, os.path.join(sys.argv[1], "musica_%d_%s.mp3" % (n, chip)))
            r = sorted({(q, a) for k in c for q, a, _ in k})
            print("%d %-3s %5d cuadros %6.1f s  pico %5d  media %5d  chips %s" % (n, chip, len(c), len(c) / 60, np.max(np.abs(x)), np.sqrt(np.mean(x * x)), sorted({q for q, _ in r})), flush=True)
