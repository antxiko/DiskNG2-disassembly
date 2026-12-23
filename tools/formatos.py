#!/usr/bin/env python3
"""Los datos del menu, leidos del disquete: musicas, letras, rotulo, sprites y textos."""
import os
import unicodedata

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
_D = None
MENU = 0x5A000


def disco():
    global _D
    if _D is None:
        with open(os.path.join(RAIZ, "diskng2.dsk"), "rb") as f:
            _D = f.read()
    return _D


def b(a, n=1):
    """n bytes del menu, por su direccion en memoria (0x4000-0x9FFF)."""
    return disco()[MENU + a - 0x4000:MENU + a - 0x4000 + n]


def w(a):
    x = b(a, 2)
    return x[0] | x[1] << 8


def pista(n):
    """La musica n (0-6): [(tic, orden, valores)] y los tics que dura. Ver 0x6753 y 0x6704."""
    a = w(0x717D + 2 * n)
    ritmo, falta, tic, out = 50, 1, 0, []
    while True:
        falta -= ritmo                       # un tic
        while falta < 0:
            espera = None
            while espera is None:
                c = b(a)[0]
                a += 1
                if c == 0xFE:
                    return out + [(tic, "fin", ())], tic + 1
                if c & 0xC0 != 0xC0:
                    out.append((tic, "nota", (c & 31, b(a)[0])))
                    a += 1
                elif c & 63 == 0:
                    espera = b(a)[0] * 64
                    a += 1
                elif c == 0xF1:
                    ritmo = w(a)
                    a += 2
                else:
                    out.append((tic, "%02X" % c, (b(a)[0], b(a + 1)[0])))
                    a += 2
            falta += espera
        tic += 1


def _kana(s):
    return unicodedata.normalize("NFC", unicodedata.normalize("NFKC", s))


def texto(datos):
    """El texto japones de media anchura en letras corrientes, con los cambios de silabario (1 y 2), {P} por la pausa y linea por 13."""
    out, hira = [], False
    for c in datos:
        if c in (1, 2):
            hira = c == 1
        elif c == 3:
            out.append("{P}")
        elif c == 13:
            out.append("\n")
        elif 0xA1 <= c <= 0xDF:
            k = {0xDE: "゙", 0xDF: "゚"}.get(c) or unicodedata.normalize("NFKC", chr(0xFF61 + c - 0xA1))
            if hira and 0x30A1 <= ord(k[0]) <= 0x30F6:
                k = chr(ord(k) - 0x60)
            out.append(k)
        else:
            out.append(chr(c))
    return unicodedata.normalize("NFC", "".join(out))


def presentacion():
    return texto(b(0x5E8D, 0x6337 - 0x5E8D))


# (texto original, castellano, ingles)
TRADUCCION = [
    ("このソフトは、6タイトルのゲームがたのしめます。", "Con este programa puedes disfrutar de seis juegos.", "This software lets you enjoy six games."),
    ("パックマン   ギャラクシアン   マッピー", "Pac-Man, Galaxian, Mappy,", "Pac-Man, Galaxian, Mappy,"),
    ("ディグダグ   ラリーX   そして・・・", "Dig Dug, Rally-X y además...", "Dig Dug, Rally-X, and..."),
    ("このソフトだけのオリジナルゲーム!", "¡un juego original que solo está aquí!", "an original game found only here!"),
    ("SHM", "SHM", "SHM"),
    ("SHMとは・・・・・?", "¿Qué es SHM?", "What is SHM?"),
    ("3D(スリーディメンジョン) シューティング!", "¡Disparos en 3D (tres dimensiones)!", "3D (three-dimension) shooting!"),
    ("パワーアップ!デカキャラなどスリルたっぷり!", "¡Mejoras, enemigos enormes y muchas emociones!", "Power-ups, giant characters and plenty of thrills!"),
    ("そして、おなじみソフトがぞくぞく、とうじょうします。", "Y además, los juegos de siempre, uno detrás de otro.", "And then the old favourites, one after another."),
    ("パックマン(PACMAN)", "PACMAN", "PACMAN"),
    ("あぶない!てんめつする エサ を くえ!", "¡Peligro! ¡Come el cebo que parpadea!", "Danger! Eat the flashing food!"),
    ("めいろにならんだエサを", "El cebo repartido por el laberinto", "The food lined up in the maze"),
    ("どんどんたべる きいろいパックマン!", "lo devora sin parar el amarillo Pac-Man.", "is gobbled up by yellow Pac-Man!"),
    ("それをジャマする 4ひきの モンスターとの", "Cuatro monstruos se lo quieren impedir:", "Four monsters get in the way:"),
    ("テにアセにぎる ついげきせん!!", "¡una persecución que hace sudar las manos!", "a chase that makes your palms sweat!!"),
    ("てんめつする パワーエサで たちばが ぎゃくてん!", "¡Con el cebo de poder, que parpadea, cambian las tornas!", "The flashing power food turns the tables!"),
    ("イジケモンスターを やっつけろ!", "¡Acaba con los monstruos acobardados!", "Beat the cowering monsters!"),
    ("ゆかいなパックマンショーでひとやすみ。", "Y un descanso con el divertido Pac-Man Show.", "Take a break with the funny Pac-Man Show."),
    ("コミカルアクションゲーム「パックマン」", "«Pac-Man», el juego de acción cómico", "\"Pac-Man\", the comical action game"),
    ("ギャラクシアン(GALAXIAN)", "GALAXIAN", "GALAXIAN"),
    ("しれい! エイリアンを ゲキハ せよ!", "¡Es una orden! ¡Destruye a los alienígenas!", "Your orders: destroy the aliens!"),
    ("エイリアンの だいへんたい!", "¡Una enorme formación de alienígenas!", "A huge formation of aliens!"),
    ("ギャラクシップで ついげき だ!", "¡Persíguelos con la Galaxip!", "Chase them in the Galaxip!"),
    ("つぎつぎに こうげきする てきを たくみにかわし", "Esquiva con destreza a los enemigos, que atacan sin parar,", "Skilfully dodge the enemies as they attack one after another"),
    ("コスミックミサイルで ゲキハ せよ!", "¡y destrúyelos con tus misiles cósmicos!", "and destroy them with cosmic missiles!"),
    ("ナムコのスペースゲームのげんてん「ギャラクシアン」", "«Galaxian», el origen de los juegos espaciales de Namco", "\"Galaxian\", where Namco's space games began"),
    ("マッピー(MAPPY)", "MAPPY", "MAPPY"),
    ("おって、おわれて・・・CAT CHASE GAME", "Perseguir y ser perseguido... CAT CHASE GAME (persecución de gatos)", "Chase and be chased... CAT CHASE GAME"),
    ("せいぎかん あふれる げんきなポリス、マッピー!", "¡Mappy, un policía lleno de energía y de sentido de la justicia!", "Mappy, a lively policeman with a great sense of justice!"),
    ("とうひんさがして、いったりきたり、おいかけっこ。", "Busca lo robado, de aquí para allá, jugando al pillapilla.", "Looking for stolen goods, back and forth, playing tag."),
    ("ニャームコたちに きをつけろ!", "¡Cuidado con Nyamco y los suyos!", "Watch out for Nyamco and his gang!"),
    ("トランポリン、パワードアを うまくつかってクリア!", "¡Usa bien las camas elásticas y las puertas de poder para superarlo!", "Use the trampolines and power doors well to clear it!"),
    ("かわいい、たのしい われらが「マッピー」", "Nuestro simpático y divertido «Mappy»", "Our cute and fun \"Mappy\""),
    ("ディクダグ(DIG DUG)", "DIG DUG (en japonés, con una errata)", "DIG DUG (misspelt in the Japanese)"),
    ("パンクさせるより、つぶしちゃえ!", "¡Mejor aplastarlos que reventarlos!", "Don't burst them, squash them!"),
    ("じょうげさゆうに ちちゅうを ほりすすみ、", "Cava bajo tierra en todas direcciones", "Dig underground, up, down, left and right,"),
    ("モンスター(プーカ、ファイガー)たいじ!", "¡y acaba con los monstruos Pooka y Fygar!", "and get rid of the monsters (Pooka and Fygar)!"),
    ("ポンプで てきを プクプクポン!!", "¡Con la bomba, el enemigo se hincha, se hincha y pum!", "With the pump the enemy swells, swells and pops!!"),
    ("ひっさつ! がんせきおとしで いちもうだじん!", "¡El golpe mortal: una roca, y caen todos de una vez!", "The killer blow: drop a rock and get them all at once!"),
    ("せんりゃくてきあなほりゲーム「ディグダグ」", "«Dig Dug», el juego estratégico de cavar hoyos", "\"Dig Dug\", the strategic digging game"),
    ("ラリーX(RALLY-X)", "RALLY-X", "RALLY-X"),
    ("レーダーで チェックポイントを さがせ!", "¡Busca los puntos de control con el radar!", "Find the check points with the radar!"),
    ("めいろに かくされた チェックポイント!", "¡Puntos de control escondidos en un laberinto!", "Check points hidden in a maze!"),
    ("レーダーたよりに クリアするラリーゲーム!", "¡Un rally que se supera guiándose por el radar!", "A rally game you clear by trusting the radar!"),
    ("コースは たいこうしゃ しょうがいぶつありの", "El circuito, con coches de frente y obstáculos,", "The course, with oncoming cars and obstacles,"),
    ("なかなかのなんコース", "es de los difíciles.", "is quite a tough one."),
    ("コースのよみ、すばやい はんだん!!", "¡Lee el circuito y decide deprisa!", "Read the course and decide quickly!!"),
    ("えんまく はって てきを かいひ しろ!!", "¡Suelta una cortina de humo y esquiva al enemigo!", "Lay a smoke screen and avoid the enemy!!"),
    ("「ラリーX」けいかいなBGMがさすがナムコです。", "«Rally-X»: con esa música tan animada, se nota que es de Namco.", "\"Rally-X\": the lively BGM is just what you expect from Namco."),
]
if __name__ == "__main__":
    for n in range(8):
        p, t = pista(n)
        print(n, t, "tics,", len([1 for x in p if x[1] == "nota"]), "notas, voces", sorted({x[2][0] for x in p if x[1] == "nota"}), [x[1:] for x in p if x[1] not in ("nota", "fin")])
    ls = [x.replace("{P}", "").replace("\t", "") for x in presentacion().split("\n")]
    for (o, _, _), l in zip(TRADUCCION, ls):
        assert o == l, (o, l)
    print(len(ls), len(TRADUCCION), "lineas")
