"""Lo que la maquinaria (tools/bancos.py) necesita saber de ESTE disquete, medido en sus bytes.

No lleva ficheros: el arranque lee sectores sueltos. Cada modulo es un tramo de sectores y la direccion donde corre.
Los seis juegos son los cartuchos con unos pocos bytes cambiados. De ellos se desmontan solo los sectores con cambios de codigo; el
resto se comprueba por el sha1 del cartucho (CARTUCHOS), que tiene su propio desensamblado.
"""
import hashlib

DISCO = "diskng2.dsk"
SECTOR = 512
# numero -> (primer sector, sectores, org, nombre)
TROZOS = {
    0x00: (0, 1, 0xC000, "sector de arranque"),
    0x01: (1, 13, 0x0200, "sectores 1 a 13, el sistema de ficheros vacio"),
    0x02: (1438, 1, 0xC200, "segundo arranque"),
    0x03: (720, 48, 0x4000, "menu"),
    0x04: (768, 16, 0xC800, "cargador de los juegos"),
    0x05: (832, 1, 0x4000, "Pac-Man, primer sector"),
    0x06: (896, 1, 0x4000, "Galaxian, primer sector"),
    0x07: (960, 1, 0x4000, "Mappy, primer sector"),
    0x08: (988, 1, 0x7800, "Mappy, el sector del sonido"),
    0x09: (992, 1, 0x8000, "Mappy, el anadido"),
    0x0A: (1024, 1, 0x4000, "Dig Dug, primer sector"),
    0x0B: (1088, 1, 0x4000, "Rally-X, primer sector"),
    0x0C: (1152, 1, 0x4000, "SHM, primer sector"),
}
BANCOS = sorted(TROZOS)
ORG = {b: TROZOS[b][2] for b in BANCOS}

# banco del primer sector -> (nombre, bytes del cartucho, sha1 del cartucho, [(desplazamiento, bytes que lleva el cartucho)])
CARTUCHOS = {
    0x05: ("Pac-Man", 16384, "61695eb1dc6242d8a70c7ef2172cf86a26e3c2dd", [(0x0, "4142")]),
    0x06: ("Galaxian", 8192, "e2abb08abacce57703fc008881279890328f6277", [(0x0, "4142"), (0x11, "0000"), (0x45, "0000")]),
    0x07: ("Mappy", 16384, "e7d06c0a5c7f256c061e5b8173fdcc145d2fc4d6", [(0x0, "4142"), (0x387C, "9300"), (0x3893, "9300"), (0x38AA, "9300")]),
    0x0A: ("Dig Dug", 32768, "6e2e5cff4ee4dd935fbe6684f2c54b39eca06092", [(0x0, "4142"), (0x6A8A, "06")]),
    0x0B: ("Rally-X", 16384, "fc7212c6813574224114c3bb5bfa99206c0816a5", [(0x0, "4142")]),
    0x0C: ("SHM", 34816, "4bd4d2aa811c89270aee64d01b9337de5579ba00", []),
}
RANURA = 64               # cada juego ocupa 64 sectores (32 KB) desde el 832; SHM se pasa


def largo(b):
    """Sectores que ocupa el hueco de un juego: 64, o los que hagan falta."""
    return max(RANURA, -(-CARTUCHOS[b][1] // SECTOR))


def nombre(b):
    return "b%02X" % b


# Modulos: nombre -> (desplazamiento en el disquete, bytes, org)
MODULOS = {nombre(b): (TROZOS[b][0] * SECTOR, TROZOS[b][1] * SECTOR, ORG[b]) for b in BANCOS}
ORDEN = [nombre(b) for b in BANCOS]

# Tablas de saltos: (modulo, tabla, entradas)
TABLAS = []
DESPACHA = {}
CADENAS = {}

def lee(d, m):
    a, n, _ = MODULOS[m]
    return d[a:a + n]


SUELTO = (0x6A8A, 0x2F)   # en los cinco cartuchos el disco lleva un 0x2F en 0xAA8A


def comprueba_cartuchos(d):
    """El hueco de cada juego, con los bytes del cartucho repuestos, empieza por el cartucho: [(nombre, copias, lo de detras)]."""
    out = []
    for b, (nom, tam, sha, cambios) in sorted(CARTUCHOS.items()):
        a = TROZOS[b][0] * SECTOR
        s = bytearray(d[a:a + largo(b) * SECTOR])
        for i, v in cambios:
            s[i:i + len(bytes.fromhex(v))] = bytes.fromhex(v)
        assert hashlib.sha1(s[:tam]).hexdigest() == sha, "%s no es el cartucho" % nom
        copias = 1
        while (copias + 1) * tam <= len(s) and s[copias * tam:(copias + 1) * tam] == s[:tam]:
            copias += 1
        detras = [(i, s[i]) for i in range(copias * tam, len(s)) if s[i] != 0xFF]
        out.append((nom, copias, detras))
    return out


def relleno(d):
    """Los sectores que no estan en ningun trozo ni en un cartucho: [(sector, sectores, byte)]; cada uno, de un solo byte."""
    dentro = set()
    for s, n, _, _ in TROZOS.values():
        dentro |= set(range(s, s + n))
    for b in CARTUCHOS:
        dentro |= set(range(TROZOS[b][0], TROZOS[b][0] + largo(b)))
    out = []
    for s in range(len(d) // SECTOR):
        if s in dentro:
            continue
        c = set(d[s * SECTOR:(s + 1) * SECTOR])
        assert len(c) == 1, "sector %d con datos y sin modulo" % s
        v = c.pop()
        if out and out[-1][0] + out[-1][1] == s and out[-1][2] == v:
            out[-1] = (out[-1][0], out[-1][1] + 1, v)
        else:
            out.append((s, 1, v))
    return out


if __name__ == "__main__":
    import os
    import sys
    if len(sys.argv) == 3 and sys.argv[1] == "org":
        print("%#06x" % ORG[int(sys.argv[2], 16)])
    elif len(sys.argv) == 3 and sys.argv[1] == "nombre":
        print(TROZOS[int(sys.argv[2], 16)][3])
    elif len(sys.argv) == 2 and sys.argv[1] == "parte":
        d = open(DISCO, "rb").read()
        os.makedirs("work", exist_ok=True)
        for b in BANCOS:
            open("work/%s.bin" % nombre(b), "wb").write(lee(d, nombre(b)))
    elif len(sys.argv) == 2 and sys.argv[1] == "cartuchos":
        for nom, k, _ in comprueba_cartuchos(open(DISCO, "rb").read()):
            print("%s: el cartucho, %d %s" % (nom, k, "vez" if k == 1 else "veces"))
    elif len(sys.argv) == 3 and sys.argv[1] == "junta":
        d = open(DISCO, "rb").read()
        s = bytearray(len(d))
        for a, n, v in relleno(d):
            s[a * SECTOR:(a + n) * SECTOR] = bytes([v]) * (n * SECTOR)
        comprueba_cartuchos(d)
        for b in CARTUCHOS:
            a = TROZOS[b][0] * SECTOR
            s[a:a + largo(b) * SECTOR] = d[a:a + largo(b) * SECTOR]
        for b in BANCOS:
            a, n, _ = MODULOS[nombre(b)]
            t = open("work/%s.out.bin" % nombre(b), "rb").read()
            s[a:a + n] = t
        open(sys.argv[2], "wb").write(s)
