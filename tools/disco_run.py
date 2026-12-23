#!/usr/bin/env python3
"""El disquete ejecutado: tools/maquina.c compilado y manejado con ctypes. Todo lo que se ve y se oye sale del disquete.

Uso (como modulo):  g = Disco(); g.hasta(0x43D9); g.foto().save("x.png")
"""
import ctypes as ct
import os
import subprocess
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(AQUI)
sys.path.insert(0, AQUI)
import vdp  # noqa: E402

FUENTE, DLL = os.path.join(AQUI, "maquina.c"), os.path.join(RAIZ, "work", "maquina.dll")
IMAGEN = os.path.join(RAIZ, "diskng2.dsk")
GCC = r"C:\msys64\mingw64\bin\gcc.exe"
TECLAS = {"espacio": (8, 0), "izquierda": (8, 4), "arriba": (8, 5), "abajo": (8, 6), "derecha": (8, 7), "STOP": (7, 4), "F4": (7, 0), "ESC": (7, 2), "N": (4, 3), "F5": (7, 1), "RETURN": (7, 7)}
JUEGOS = ["Pac-Man", "Galaxian", "Mappy", "Dig Dug", "Rally-X", "SHM"]


class Z(ct.Structure):
    _fields_ = [(n, ct.c_uint16) for n in ("pc", "sp", "ix", "iy")] + [(n, ct.c_uint8) for n in "a f b c d e h l a2 f2 b2 c2 d2 e2 h2 l2 iff im halt r".split()]


class Disco:
    def __init__(self, fm=False, malo=None, codigo=4, imagen=None, tms=False):
        if not os.path.exists(DLL) or os.path.getmtime(DLL) < os.path.getmtime(FUENTE):
            subprocess.check_call([GCC, "-O2", "-shared", "-static", "-o", DLL, FUENTE], env=dict(os.environ, PATH=os.path.dirname(GCC) + os.pathsep + os.environ["PATH"]))
        d = self.d = ct.CDLL(DLL)              # una maquina por proceso
        v = lambda n, t: t.in_dll(d, n)        # noqa: E731
        self.mem = v("ram", ct.c_uint8 * 65536)
        self.vram = v("vram", ct.c_uint8 * 131072)
        self.vr = v("vr", ct.c_uint8 * 64)
        self.teclas = v("teclas", ct.c_uint8 * 16)
        self.z = v("z", Z)
        self._paradas, self._np = v("paradas", ct.c_int * 64), v("n_paradas", ct.c_int)
        self._parado, self._mal = v("parado", ct.c_int), v("desconocida", ct.c_int)
        self._son, self._sont, self._ns = v("sonido", ct.c_uint32 * (1 << 20)), v("sonido_t", ct.c_uint32 * (1 << 20)), v("n_sonido", ct.c_int)
        self._cuadro = v("cuadro", ct.c_int64)
        self._dicho = v("dicho", ct.c_char * 4096)
        if imagen is None:
            with open(IMAGEN, "rb") as f:
                imagen = f.read()
        ct.memmove(v("disco", ct.c_uint8 * 737280), bytes(imagen), 737280)
        self._leidos, self._nl = v("leidos", ct.c_int * 1024), v("n_leidos", ct.c_int)
        v("con_fm", ct.c_int).value = int(fm)
        v("tms", ct.c_int).value = int(tms)
        v("malo", ct.c_int).value = -1 if malo is None else malo
        v("malo_codigo", ct.c_int).value = codigo
        d.prepara()

    @property
    def cuadro(self):
        return self._cuadro.value

    @property
    def dicho(self):
        return self._dicho.raw[:ct.c_int.in_dll(self.d, "n_dicho").value].decode("latin-1")

    def w(self, a):
        return self.mem[a] | self.mem[a + 1] << 8

    def _mira(self):
        if self._mal.value >= 0:
            raise RuntimeError("no se lo que es: %X (pc %04X, cuadro %d)" % (self._mal.value, self.z.pc, self.cuadro))

    def corre(self, n=1):
        """n cuadros del MSX."""
        self._np.value = 0
        k = self.d.corre(n)
        self._mira()
        return k

    def hasta(self, *dirs, tope=6000):
        """Corre hasta que el programa pase por una de esas direcciones; devuelve cual."""
        for i, a in enumerate(dirs):
            self._paradas[i] = a
        self._np.value = len(dirs)
        self.d.corre(tope)
        self._np.value = 0
        self._mira()
        if self._parado.value <= 0:
            raise RuntimeError("no llega a %s en %d cuadros (pc %04X)" % ([hex(x) for x in dirs], tope, self.z.pc))
        return self._parado.value

    def tecla(self, *que):
        """Esas teclas apretadas, y ninguna mas."""
        for i in range(16):
            self.teclas[i] = 0xFF
        for q in que:
            f, b = TECLAS[q]
            self.teclas[f] &= ~(1 << b) & 0xFF

    def pulsa(self, *que, cuadros=4):
        """Aprieta y suelta."""
        self.tecla(*que)
        self.corre(cuadros)
        self.tecla()
        self.corre(cuadros)

    def foto(self, escala=1):
        return vdp.imagen(bytes(self.vram[:0x4000]), bytes(self.vr[:8]), escala)

    def sonidos(self):
        """[(ciclo, chip, registro, valor)] desde la ultima vez; chip 0 el PSG, 1 el MSX-MUSIC."""
        n = self._ns.value
        out = [(self._sont[i], self._son[i] >> 16, self._son[i] >> 8 & 255, self._son[i] & 255) for i in range(n)]
        self._ns.value = 0
        return out

    def vigila(self, a):
        """Cuenta desde ahora las lecturas y escrituras de la direccion a; vigiladas() las da."""
        ct.c_int.in_dll(self.d, "vigila").value = a
        for n in ("n_leida", "n_escrita"):
            ct.c_int.in_dll(self.d, n).value = 0

    def vigiladas(self):
        return tuple(ct.c_int.in_dll(self.d, n).value for n in ("n_leida", "n_escrita"))

    def guarda(self):
        b = (ct.c_uint8 * self.d.estado(None, 0))()
        self.d.estado(b, 0)
        return b

    def repon(self, b):
        self.d.estado(b, 1)

    def leidos(self):
        """[(sector, cuantos)] de las lecturas del disquete, desde el arranque."""
        return [(self._leidos[i] >> 8, self._leidos[i] & 255) for i in range(self._nl.value)]


def al_menu(con_n=False, **k):
    """El menu de los seis juegos, esperando (0x4335). con_n: con la N apretada al arrancar."""
    g = Disco(**k)
    if con_n:
        g.tecla("N")
    g.hasta(0x443A)                 # el logotipo
    g.pulsa("espacio")
    g.hasta(0x44D5)                 # la portada
    g.corre(4)
    g.pulsa("espacio", cuadros=16)  # la portada solo mira el boton entre letra y letra, cada 12 cuadros (0x4233)
    g.hasta(0x4335)
    g.corre(2)
    return g


def con_cartucho(n):
    """La imagen del disquete con los bytes del cartucho repuestos en el juego n."""
    import cartucho as C
    with open(IMAGEN, "rb") as f:
        d = bytearray(f.read())
    b = sorted(C.CARTUCHOS)[n]
    for i, v in C.CARTUCHOS[b][3]:
        if i:                                   # la marca "AB" no: la borra el cargador
            for k, x in enumerate(bytes.fromhex(v)):
                d[C.TROZOS[b][0] * 512 + i + k] = x
    return bytes(d)


def juego(n, **k):
    """El juego n (0-5), elegido en el menu; parado en su INIT, ya en 0x4000-0xBFFF."""
    g = al_menu(**k)
    for _ in range(n):
        g.pulsa("abajo")
    g.pulsa("espacio", cuadros=2)
    g.hasta(0xC83C)
    return g
