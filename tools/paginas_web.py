#!/usr/bin/env python3
"""Escribe docs/*.md y docs/es/*.md. Las tablas de textos y musicas salen de los datos del disquete (tools/formatos.py); la prosa, de
tools/contenido_paginas.py y tools/contenido_paginas_en.py.

Uso: paginas_web.py
"""
import os
import re
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import formatos as F  # noqa: E402


INSTRUMENTO = {1: ("violín", "violin"), 2: ("guitarra", "guitar"), 3: ("piano", "piano"), 10: ("sintetizador", "synthesizer"),
               11: ("clavecín", "harpsichord"), 12: ("vibráfono", "vibraphone"), 14: ("contrabajo", "acoustic bass"),
               15: ("guitarra eléctrica", "electric guitar")}
SUENA = [("Pac-Man, con la N", "Pac-Man, with N"), ("Galaxian, con la N", "Galaxian, with N"), ("Mappy, con la N", "Mappy, with N"),
         ("Dig Dug, con la N", "Dig Dug, with N"), ("Rally-X, con la N", "Rally-X, with N"),
         ("la portada; SHM, con la N", "title screen; SHM, with N"), ("el menú", "the menu")]


def audio(es, f):
    return '<audio controls src="%s%s"></audio>' % ("../audio/" if es else "audio/", f)


def t_textos(es):
    out = ["| Japonés | Traducción |" if es else "| Japanese | Translation |", "|---|---|"]
    ls = F.presentacion().split("\n")
    assert len(ls) == len(F.TRADUCCION)
    for l, (o, c, e) in zip(ls, F.TRADUCCION):
        assert l.replace("{P}", "").replace("\t", "") == o
        out.append("| %s | %s |" % (o, c if es else e))
    return "\n".join(out)


def t_musicas(es):
    out = ["| N.º | Dónde suena | PSG | MSX-MUSIC | Instrumento del MSX-MUSIC |" if es else "| No. | Where it plays | PSG | MSX-MUSIC | MSX-MUSIC instrument |", "|---|---|---|---|---|"]
    for n in range(7):
        ins = []
        for x in F.pista(n)[0]:
            if x[1] == "F2" and INSTRUMENTO[x[2][1]][not es] not in ins:
                ins.append(INSTRUMENTO[x[2][1]][not es])
        out.append("| %d | %s | %s | %s | %s |" % (n + 1, SUENA[n][not es], audio(es, "musica_%d_psg.mp3" % n), audio(es, "musica_%d_fm.mp3" % n), ", ".join(ins)))
    return "\n".join(out)


TABLAS = dict(TEXTOS=t_textos, MUSICAS=t_musicas)


def cifras(t, es):
    import contenido_web as W
    for k in ("CODIGO", "DATOS", "INSTRUCCIONES", "COMENTARIOS", "RUTINAS"):
        n = f"{getattr(W, k):,}"
        t = t.replace("%" + k + "%", n.replace(",", ".") if es else n)
    return t.replace("%DENSIDAD%", W.densidad("es" if es else "en"))


def en_fila(t):
    """Dos o mas imagenes en la misma linea, en una tabla: una al lado de otra."""
    out = []
    for ln in t.split("\n"):
        ims = re.findall(r"!\[[^\]]*\]\([^)]+\)", ln)
        if len(ims) > 1 and ln.strip() == " ".join(ims):
            ln = "| %s |\n|%s\n| %s |" % (" | ".join(" " for _ in ims), "---|" * len(ims), " | ".join(ims))
        out.append(ln)
    return "\n".join(out)


def main():
    from contenido_paginas import ES
    from contenido_paginas_en import EN
    for d, T, es in (("docs/es", ES, True), ("docs", EN, False)):
        os.makedirs(d, exist_ok=True)
        for n, t in T.items():
            for m, f in TABLAS.items():
                if "{{%s}}" % m in t:
                    t = t.replace("{{%s}}" % m, f(es))
            t = cifras(t, es)
            assert "{{" not in t, n
            with open(os.path.join(d, n + ".md"), "w", encoding="utf-8", newline="\n") as fh:
                fh.write(en_fila(t).strip("\n") + "\n")
    print("paginas escritas")


if __name__ == "__main__":
    main()
