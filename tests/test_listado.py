"""Lo que se afirma del disquete, comprobado contra sus bytes y su listado."""
import hashlib
import os
import re
import subprocess
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
os.chdir(RAIZ)
import cartucho as C  # noqa: E402
import formatos as F  # noqa: E402
from disco_run import Disco, juego  # noqa: E402

SHA = "d6cb51792f51fde28698f7048e85ecc0b6cd9429353c5e2301250f957a97ad4d"
_I = {}


def ins(b):
    """{direccion: instruccion} del listado del modulo b."""
    if b not in _I:
        out = {}
        with open(os.path.join(RAIZ, "src", "diskng2_b%02X.asm" % b), encoding="utf-8") as f:
            for ln in f:
                g = re.match(r"^\t(\S.*?)\s*;([0-9a-f]{4})", ln)
                if g and not g.group(1).startswith("def"):
                    out[int(g.group(2), 16)] = re.sub(r"\s+", " ", g.group(1)).strip()
        _I[b] = out
    return _I[b]


class Disquete(unittest.TestCase):
    def test_el_disquete_y_el_reensamblado(self):
        self.assertEqual(hashlib.sha256(F.disco()).hexdigest(), SHA)
        with open(os.path.join(RAIZ, "work", "reensamblado.dsk"), "rb") as f:
            self.assertEqual(hashlib.sha256(f.read()).hexdigest(), SHA)

    def test_los_seis_juegos_son_sus_originales(self):
        """Y detras solo hay relleno, el 0x2F de 0xAA8A, el anadido de Mappy y el espejo de Galaxian con su "AB"."""
        r = {n: d for n, _, d in C.comprueba_cartuchos(F.disco())}
        self.assertEqual(list(r), ["Pac-Man", "Galaxian", "Mappy", "Dig Dug", "Rally-X", "SHM"])
        self.assertEqual((r["Pac-Man"], r["Rally-X"], r["Dig Dug"], r["SHM"]), ([C.SUELTO], [C.SUELTO], [], []))
        self.assertEqual(r["Mappy"][-1], C.SUELTO)
        self.assertEqual(bytes(x for _, x in r["Mappy"][:-1]).hex(), "f57bfe0b3002c6055ff1c3930000")
        self.assertEqual(r["Galaxian"][-1], C.SUELTO)

    def test_todos_los_sectores_tienen_dueno(self):
        n = sum(x[1] for x in C.relleno(F.disco())) + sum(C.largo(b) for b in C.CARTUCHOS) + sum(C.TROZOS[b][1] for b in range(5))
        self.assertEqual(n, 1440)

    def test_ni_un_byte_sin_explicar(self):
        r = subprocess.run([sys.executable, os.path.join(RAIZ, "tools", "presupuesto.py")], capture_output=True, text=True)
        self.assertIn("TOTAL sin explicar: 0 bytes", r.stdout)

    def test_ninguna_rutina_floja_y_cada_modulo_al_60(self):
        for b in (0, 2, 3, 4, 6, 8, 9):
            r = subprocess.run([sys.executable, os.path.join(RAIZ, "tools", "densidad.py"), os.path.join(RAIZ, "src", "diskng2_b%02X.asm" % b)], capture_output=True, text=True)
            self.assertIn("---- 0 rutinas por debajo del 10 %", r.stdout, b)
            self.assertGreaterEqual(float(re.search(r"([\d.]+) %\s*$", r.stdout.strip()).group(1)), 60.0, b)


class ElMenu(unittest.TestCase):
    def test_la_n(self):
        self.assertEqual([ins(3)[a] for a in (0x401D, 0x401F, 0x4022, 0x402B)], ["ld a,004h", "call 00141h", "bit 3,a", "ld (07920h),a"])

    def test_el_msx1_estropea_la_n(self):
        for tms, r6 in ((False, 7), (True, 0)):
            g = Disco(tms=tms)
            g.hasta(0x44D5)
            g.corre(60)
            self.assertEqual(g.vr[6], r6)

    def test_cada_juego_pinta_su_pantalla(self):
        for n in range(6):
            g = juego(n)
            g.hasta(g.w(0x4002))
            g.corre(200)
            self.assertGreater(len(set(g.vram[:0x4000])), 16, n)

    def test_los_restos(self):
        d = F.disco()
        self.assertEqual(d[0x60198:0x62000], d[0x5A198:0x5C000])        # medio menu detras del cargador
        z = d[0x5EC32:0x60000]
        self.assertEqual(len(z), 5070)
        for x in (b"Format Version 4.10", b"A:\\IO.SYS", b"A:\\MSDOS.SYS", b"A:\\COMMAND.COM", "警告！ 固定ディスク".encode("cp932")):
            self.assertIn(x, z)
        self.assertEqual(d[0xB1:0x200], d[0xB3C00 + 0xB1:0xB3E00])
        self.assertEqual(0x200 - 0xB1, 335)
        self.assertNotIn(b"$", d[0x96:0xB1])


class ElSonido(unittest.TestCase):
    def test_lo_que_no_usa_ninguna_musica(self):
        for n in range(7):
            p, t = F.pista(n)
            self.assertLessEqual({x[2][0] for x in p if x[1] == "nota"}, {0, 1, 2})
            self.assertLessEqual({x[1] for x in p}, {"nota", "F2", "F3", "F4", "F6", "fin"})
            self.assertTrue(3 <= t / 60 <= 9.5, t)
        self.assertFalse([x for x in F.pista(7)[0] if x[1] == "nota" and x[2][1] != 0x3F])      # la 7 es el silencio

    def test_los_dieciseis_instrumentos_son_iguales(self):
        self.assertEqual(len({F.b(0x70CD + 11 * n, 11) for n in range(16)}), 1)
        self.assertNotIn(3, (F.b(0x70CD)[0], F.b(0x70CF)[0], F.b(0x70D3)[0]))

    def test_los_tics_leidos_y_ejecutados(self):
        from sonidos import corre
        for n in range(7):
            for chip in ("psg", "fm"):
                c = corre(n, chip)[1]
                self.assertEqual(len(c), F.pista(n)[1])
                self.assertEqual({x[0] for k in c for x in k}, {0 if chip == "psg" else 1})


class LosTextos(unittest.TestCase):
    def test_la_traduccion_va_linea_a_linea(self):
        ls = [x.replace("{P}", "").replace("\t", "") for x in F.presentacion().split("\n")]
        self.assertEqual(ls, [x[0] for x in F.TRADUCCION])

    def test_la_errata(self):
        t = F.presentacion()
        self.assertEqual((t.count("ディクダグ"), t.count("ディグダグ")), (1, 2))


if __name__ == "__main__":
    unittest.main()
