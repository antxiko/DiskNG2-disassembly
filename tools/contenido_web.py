"""EL CONTENIDO de la web de este disquete: lo unico que es de este juego.

jekyll.py y make_web.py son la maquinaria y no llevan dentro el nombre de ningun juego: lo leen de aqui. Las cifras estan
medidas sobre los listados y tests/test_web.py comprueba que siguen siendo esas.
"""

NOMBRE = "Disk NG 2"
EDITOR = "Namcot"
ANIO = 1990
REPOSITORIO = "https://github.com/antxiko/DiskNG2-disassembly"
SHA1 = "82c96e602bf5f881663bc2436e85adb5c4476b18"          # diskng2.dsk

CODIGO = 4300
DATOS = 40244
RUTINAS = 235
INSTRUCCIONES = 2127
COMENTARIOS = 1528


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {
    "es": "<em>Disk NG 2</em> y sus juegos son de Namco; lo public&oacute; Namcot en 1990 para MSX, en un disquete. Todos los "
          "derechos siguen siendo de sus titulares. Este trabajo es de preservaci&oacute;n, estudio y documentaci&oacute;n, y la "
          "imagen del disquete no se distribuye.",
    "en": "<em>Disk NG 2</em> and its games belong to Namco; it was published by Namcot in 1990 for the MSX on a floppy disk. All "
          "rights remain with their holders. This is preservation, study and documentation work, and the disk image is not "
          "distributed.",
}

PORTADA = {
    "es": dict(
        titulo="Disk NG 2 - desensamblado comentado",
        claim="Seis juegos de Namco en un disquete de MSX, desmontado y comentado: cinco cl&aacute;sicos de 1984 y SHM, que solo sali&oacute; "
              "aqu&iacute;. Una tecla secreta que cambia la m&uacute;sica, un Mappy que no se calla nunca, el texto japon&eacute;s de la "
              "portada traducido y un trozo de otro ordenador. Todas las im&aacute;genes y los sonidos salen de leer el disquete o de "
              "ejecutarlo.",
        ficha=["Namcot - <b>1990</b>", "Disquete de <b>720 KB</b>", "<b>MSX2</b>", "Volcado <b>82c96e60...</b>"],
        aviso="<b>Aqu&iacute; no hay capturas.</b> Cada imagen sale de <b>leer el disquete</b> o de <b>ejecutarlo</b> en un emulador "
              "propio.",
    ),
    "en": dict(
        titulo="Disk NG 2 - commented disassembly",
        claim="Six Namco games on one MSX floppy disk, taken apart and commented: five classics from 1984 and SHM, which only came out "
              "here. A secret key that changes the music, a Mappy that never goes quiet, the Japanese text of the title screen "
              "translated and a piece of another computer. Every picture and sound comes from reading the disk or running it.",
        ficha=["Namcot - <b>1990</b>", "<b>720 KB</b> floppy disk", "<b>MSX2</b>", "Dump <b>82c96e60...</b>"],
        aviso="<b>There are no screenshots here.</b> Every picture comes from <b>reading the disk</b> or <b>running it</b> on our own "
              "emulator.",
    ),
}

PAGINAS = [
    [("THE-DISK.html", "EL-DISQUETE.html", "The disk", "El disquete",
      "the title screen, the menu and the six games", "la portada, el men&uacute; y los seis juegos"),
     ("THE-GRAPHICS.html", "LOS-DIBUJOS.html", "The graphics", "Los dibujos",
      "the screens, the letters and an N made of sprites", "las pantallas, las letras y una N hecha de sprites"),
     ("THE-TEXTS.html", "LOS-TEXTOS.html", "The texts", "Los textos",
      "the whole Japanese introduction, translated", "toda la presentaci&oacute;n en japon&eacute;s, traducida"),
     ("THE-SOUND.html", "EL-SONIDO.html", "The sound", "El sonido",
      "7 tunes on two chips, in MP3", "7 m&uacute;sicas con dos chips, en MP3")],
    [("SECRETS.html", "SECRETOS.html", "Secrets and leftovers", "Secretos y restos",
      "the N trick, the Mappy that hums, Galaxian's stack and a piece of a PC-98",
      "el truco de la N, el Mappy que zumba, la pila de Galaxian y un trozo de un PC-98")],
    [("UNDER-THE-HOOD.html", "POR-DENTRO.html", "Under the hood", "Por dentro",
      "the disk sector by sector, starting up, the sound engine and how to rebuild it",
      "el disquete sector a sector, el arranque, el motor de sonido y c&oacute;mo rehacerlo")],
]

LOGOTIPO = "rotulo.png"
VIEJAS = {}
