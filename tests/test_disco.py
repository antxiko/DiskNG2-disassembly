"""El disquete ejecutado: lo que la web afirma de la N, del mensaje de error y de los tres juegos retocados."""
import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(RAIZ)
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import cartucho as C  # noqa: E402
from disco_run import Disco, al_menu, con_cartucho, juego  # noqa: E402


def musicas(g, n=5):
    """La musica pedida (0x7922) en cada opcion del menu, bajando."""
    out = [g.mem[0x7922]]
    for _ in range(n):
        g.pulsa("abajo")
        out.append(g.mem[0x7922])
    return out


def entra(n, **k):
    g = juego(n, **k)
    g.hasta(g.w(0x4002))
    g.sonidos()
    return g


def partida(g, n):
    """n cuadros: el espacio en el 200 y despues, nada."""
    for k in range(n):
        if k in (200, 210):
            g.tecla(*(["espacio"] if k == 200 else []))
        g.corre(1)
        yield k


class Arranque(unittest.TestCase):
    def test_lee_dos_veces(self):
        self.assertEqual(al_menu().leidos(), [(1438, 1), (720, 64)])

    def test_cada_juego(self):
        for n in range(6):
            g = juego(n)
            self.assertEqual(g.leidos()[-1], (832 + 64 * n, 68))
            self.assertEqual(bytes(g.mem[0x4000:0x4002]), b"\0\0")

    def test_error_sin_dolar(self):
        g = Disco(malo=720)
        g.corre(400)
        self.assertIn("Boot Error!! Please Reset", g.dicho)
        self.assertGreater(len(g.dicho), 300)

    def test_error_primero(self):
        g = Disco(malo=1438)
        g.corre(400)
        self.assertTrue(g.dicho.startswith("Boot Error!! Please Reset\r\n"))
        self.assertGreater(len(g.dicho), 300)


class LaN(unittest.TestCase):
    def test_sin_n(self):
        self.assertEqual(musicas(al_menu()), [0x86] * 6)

    def test_con_n(self):
        self.assertEqual(musicas(al_menu(con_n=True)), [0x80 + n for n in range(6)])

    def portada(self, con_n):
        g = Disco()
        if con_n:
            g.tecla("N")
        g.hasta(0x443A)
        g.tecla()
        g.hasta(0x44D5)
        out = []
        for _ in range(2200):
            g.corre(1)
            if not out or out[-1] != g.mem[0x7922]:
                out.append(g.mem[0x7922])
        return out

    def test_portada(self):
        self.assertEqual(self.portada(False), [0x85])
        self.assertEqual(self.portada(True)[:7], [0x80, 0x81, 0x82, 0x83, 0x84, 0x85, 0x80])


class Retoques(unittest.TestCase):
    def test_galaxian(self):
        """La pila del cartucho pasa por 0xFFFF; la del disquete, no."""
        for im, toca in ((None, False), (con_cartucho(1), True)):
            g = entra(1, imagen=im)
            g.vigila(0xFFFF)
            for _ in partida(g, 600):
                pass
            self.assertEqual(g.vigiladas()[1] > 0, toca)

    def test_mappy(self):
        """Los mismos tonos, y todo volumen de 0 a 10 sube 5: en los silencios quedan los tres canales a 5."""
        v = []
        for im in (None, con_cartucho(2)):
            g, p, o = entra(2, imagen=im), [0] * 16, []
            for _ in partida(g, 1200):
                for _, chip, r, x in g.sonidos():
                    p[r] = x
                    if r == 10:                  # el ultimo de los tres volumenes
                        o.append(tuple(p[:11]))
            v.append(o)
        callados = 0
        for d, c in zip(*v):
            self.assertEqual(d[:6], c[:6])
            self.assertEqual(d[8:], tuple(x + 5 if x < 11 else x for x in c[8:]))
            callados += c[8:] == (0, 0, 0)
        self.assertGreater(callados, 300)

    def test_dig_dug(self):
        g = entra(3)
        g.vigila(0xAA8A)
        for _ in partida(g, 1800):
            pass
        self.assertEqual(g.vigiladas(), (0, 0))

    def test_0x2F(self):
        with open(C.DISCO, "rb") as f:
            d = f.read()
        self.assertEqual([d[C.TROZOS[b][0] * 512 + 0x6A8A] == 0x2F for b in sorted(C.CARTUCHOS)], [True] * 5 + [False])


if __name__ == "__main__":
    unittest.main()
