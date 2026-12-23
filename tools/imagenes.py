#!/usr/bin/env python3
"""Las imagenes y los GIF de la web, leidos del disquete (tools/formatos.py) o ejecutandolo (tools/disco_run.py).

Uso: imagenes.py <carpeta> [que ...]      sin nada, todo
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
from PIL import Image, ImageDraw  # noqa: E402
import formatos as F  # noqa: E402
import vdp  # noqa: E402
from disco_run import JUEGOS, Disco, al_menu, juego  # noqa: E402

PAL = [tuple(c) for c in vdp.PALETA]
FONDO = (40, 40, 48)


def guarda(im, sal, nombre, escala=1):
    if escala > 1:
        im = im.resize((im.width * escala, im.height * escala), Image.NEAREST)
    im.save(os.path.join(sal, nombre), optimize=True)
    print("  %s %dx%d" % (nombre, im.width, im.height), flush=True)


class Gif:
    """Cuadros con su duracion real; los iguales seguidos se juntan."""
    def __init__(self):
        self.im, self.ms, self.ult = [], [], None

    def pon(self, im, cuadros=1):
        b = im.tobytes()
        if b == self.ult:
            self.ms[-1] += cuadros * 1000 / 60
        else:
            self.ult = b
            self.im.append(im)
            self.ms.append(cuadros * 1000 / 60)

    def guarda(self, sal, nombre):
        # las duraciones de un GIF van en centesimas: se reparte lo que sobra para no perder el ritmo
        d, resto = [], 0.0
        for m in self.ms:
            v = m + resto
            c = max(2, round(v / 10)) * 10
            resto = v - c
            d.append(c)
        self.im[0].save(os.path.join(sal, nombre), save_all=True, append_images=self.im[1:], duration=d, loop=0, optimize=False, disposal=1)
        print("  %s %d imagenes, %.1f s" % (nombre, len(self.im), sum(d) / 1000), flush=True)


def graba(g, gif, cuadros, cada=1):
    for _ in range(0, cuadros, cada):
        antes = g.cuadro
        g.corre(cada)
        gif.pon(g.foto(), g.cuadro - antes)         # leer el disco se come muchos de golpe


def pantallas(sal):
    g = Disco()
    g.hasta(0x443A)
    g.corre(3)
    guarda(g.foto(), sal, "logotipo.png", 2)
    g.hasta(0x44D5)
    g.corre(60)                                     # PUSH SPACE KEY a la vista
    while bytes(g.vram[0x1A29:0x1A37]) != b"PUSH SPACE KEY":
        g.corre(1)
    v, r = bytearray(g.vram[:0x4000]), bytes(g.vr[:8])
    guarda(vdp.imagen(bytes(v), r, 1), sal, "portada.png", 2)
    # el rotulo solo, para la cabecera
    im = vdp.imagen(bytes(v), r, 1)
    guarda(im.crop((36, 4, 220, 68)), sal, "rotulo.png", 3)
    g = al_menu()
    guarda(g.foto(), sal, "menu.png", 2)
    g.tecla("espacio")
    g.hasta(0x45AF)                                 # ya esta escrito: ahora salta al cargador
    guarda(g.foto(), sal, "cargando.png", 2)
    # la misma portada con un VDP de MSX1
    g = Disco(tms=True)
    g.hasta(0x44D5)
    g.corre(120)
    guarda(g.foto(), sal, "portada_msx1.png", 2)


def juegos(sal):
    """La primera pantalla quieta de cada juego, cargado desde el menu."""
    h = Image.new("RGB", (3 * 256 + 2 * 8, 2 * 192 + 8), FONDO)
    for n in range(6):
        g = juego(n)
        g.hasta(g.w(0x4002))
        g.corre(500)
        h.paste(g.foto().convert("RGB"), ((n % 3) * 264, (n // 3) * 200))
    guarda(h, sal, "juegos.png")


def letras(sal):
    b = F.b(0x45C3, 0x800)
    im = Image.new("RGB", (32 * 9 + 1, 8 * 9 + 1), FONDO)
    for c in range(256):
        for y in range(8):
            for x in range(8):
                p = b[c * 8 + y] >> (7 - x) & 1
                im.putpixel((1 + c % 32 * 9 + x, 1 + c // 32 * 9 + y), (PAL[8] if 0x10 <= c <= 0x18 else PAL[15]) if p else (0, 0, 0))
    guarda(im, sal, "letras.png", 3)


def sprites(sal):
    """La N de la portada: los 8 sprites sueltos y montados con sus coordenadas."""
    p, t = F.b(0x5D6D, 0x100), F.b(0x5E6D, 32)

    def uno(im, x0, y0, n):
        y, x, d, c = t[4 * n:4 * n + 4]
        for q in range(4):
            for f in range(8):
                for k in range(8):
                    if p[(d & 0xFC) * 8 + q * 8 + f] >> (7 - k) & 1:
                        im.putpixel((x0 + (q >> 1) * 8 + k, y0 + (q & 1) * 8 + f), PAL[c & 15])
    im = Image.new("RGB", (8 * 18 + 2, 20), (0, 0, 0))
    for n in range(8):
        uno(im, 2 + n * 18, 2, n)
    guarda(im, sal, "sprites.png", 4)
    xs, ys = [t[4 * n + 1] for n in range(8)], [t[4 * n] for n in range(8)]
    im = Image.new("RGB", (max(xs) - min(xs) + 20, max(ys) - min(ys) + 20), (0, 0, 0))
    for n in reversed(range(8)):
        uno(im, xs[n] - min(xs) + 2, ys[n] - min(ys) + 2, n)
    guarda(im.crop(im.getbbox()), sal, "n_verde.png", 4)


def mapa(sal):
    """El disquete, un cuadrito por sector y 64 por fila."""
    import cartucho as C
    col = {0: (255, 255, 255), 1438: (255, 255, 255)}
    for i in range(1, 14):
        col[i] = (130, 130, 140)
    for k, c in ((3, (90, 200, 255)), (4, (0, 110, 170)), (5, (255, 215, 60)), (6, (60, 200, 80)), (7, (180, 90, 255)), (0x0A, (255, 140, 40)), (0x0B, (70, 90, 255)), (0x0C, (255, 120, 190))):
        s = C.TROZOS[k][0]
        n = C.TROZOS[k][1] if k < 5 else -(-C.CARTUCHOS[k][1] // 512) + (k == 7)        # Mappy lleva un sector mas, el anadido
        for i in range(s, s + (C.TROZOS[k][1] if k < 5 else C.largo(k))):
            b = F.disco()[i * 512:i * 512 + 512]
            col[i] = (62, 62, 70) if len(set(b)) == 1 or i >= s + n else c
    for i in range(758, 768):                       # el trozo del FORMAT
        col[i] = (255, 60, 60)
    im = Image.new("RGB", (64 * 6 + 2, 23 * 6 + 2), (0, 0, 0))
    dr = ImageDraw.Draw(im)
    for i in range(1440):
        x, y = 2 + i % 64 * 6, 2 + i // 64 * 6
        dr.rectangle([x, y, x + 4, y + 4], fill=col.get(i, (24, 24, 28)))
    guarda(im, sal, "disquete.png", 2)


def corre_a(g, dire, n):
    """n cuadros, o menos si el programa pasa por dire; True si ha pasado."""
    g._paradas[0], g._np.value = dire, 1
    g.d.corre(n)
    g._np.value = 0
    g._mira()
    return g._parado.value == dire


def gif_portada(sal):
    """El texto de la portada, entero, a su ritmo."""
    g = Disco()
    gif = Gif()
    g.hasta(0x4437)
    while not corre_a(g, 0x44DD, 2):                # hasta que el texto se acaba y va a empezar otra vez
        gif.pon(g.foto(), 2)
        assert g.cuadro < 60 * 400
    gif.guarda(sal, "portada.gif")


def gif_menu(sal):
    """La flecha por los seis juegos, y la carga del ultimo."""
    g = al_menu()
    gif = Gif()
    graba(g, gif, 40)
    for _ in range(5):
        g.tecla("abajo")
        graba(g, gif, 4)
        g.tecla()
        graba(g, gif, 30)
    g.tecla("espacio")
    while not corre_a(g, 0x45AF, 1):                # WAIT!, ya escrito
        gif.pon(g.foto())
    im = g.foto()
    antes = g.cuadro
    g.hasta(0xC80C)                                 # el juego, ya leido
    gif.pon(im, g.cuadro - antes)
    gif.guarda(sal, "menu.gif")


TODO = dict(pantallas=pantallas, juegos=juegos, letras=letras, sprites=sprites, mapa=mapa, gif_portada=gif_portada, gif_menu=gif_menu)
if __name__ == "__main__":
    os.makedirs(sys.argv[1], exist_ok=True)
    for q in sys.argv[2:] or TODO:
        TODO[q](sys.argv[1])
