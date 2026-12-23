"""La prosa de la web en castellano."""
ES = {}
ES["EL-DISQUETE"] = """# El disquete

![Namco presenta](../imagenes/logotipo.png)

Disk NG 2 es un disquete de 720 KB que Namcot publicó en 1990 con seis juegos de MSX: cinco de sus cartuchos de 1984 y uno nuevo, SHM, que solo salió aquí. Es la continuación de [Disk NG 1](https://antxiko.github.io/DiskNG1-disassembly/es/) y también se presenta como *Namco Community Disk Magazine*.

## La portada

Un texto presenta los seis juegos y se escribe solo, letra a letra, dentro del recuadro. Tarda tres minutos y cuarto, y al acabar vuelve a empezar. Aquí está entero y a su velocidad; la traducción, en [Los textos](LOS-TEXTOS.html).

![La portada, con todo su texto](../imagenes/portada.gif)

Con la barra espaciadora se pasa al menú, pero hay que mantenerla un momento: el programa solo la mira entre letra y letra.

## El menú

![El menú](../imagenes/menu.gif)

Arriba y abajo mueven la flecha y la barra elige; también vale el mando 1. Suena siempre la misma música, salvo que se conozca [el truco de la N](SECRETOS.html).

Al elegir, el juego se lee entero en la memoria y arranca. Si el disco falla, el cargador lo vuelve a intentar sin límite.

## Los seis juegos

![Las seis pantallas de título](../imagenes/juegos.png)

Todos están desmontados aparte. Esto es lo que cambia en el disquete:

| Juego | Frente al cartucho |
|---|---|
| [Pac-Man](https://antxiko.github.io/PacMan-disassembly/es/) | igual; es la segunda versión del cartucho, la de 16 KB |
| [Galaxian](https://antxiko.github.io/Galaxian-disassembly/es/) | cambia la pila, para que no pise un registro del MSX: está en [Secretos](SECRETOS.html) |
| [Mappy](https://antxiko.github.io/Mappy-disassembly/es/) | suena más fuerte, y ya no se calla nunca: está en [Secretos](SECRETOS.html) |
| [Dig Dug](https://antxiko.github.io/DigDug-disassembly/es/) | igual, salvo un byte que no lee |
| [Rally-X](https://antxiko.github.io/RallyX-disassembly/es/) | igual |
| [SHM](https://antxiko.github.io/SHM-disassembly/es/) | no hubo cartucho: su desensamblado sale de este disquete |

A los cinco clásicos les faltan las letras «AB» del principio, la marca por la que un MSX reconoce un cartucho. A SHM se las borra el cargador al arrancarlo. Aquí los juegos corren desde la memoria.
"""

ES["LOS-TEXTOS"] = """# Los textos

La portada está en japonés. Este es el texto completo, línea a línea, con su traducción:

{{TEXTOS}}

Dig Dug sale con una errata: en su título pone ディ**ク**ダグ, «Dikudagu», y en las otras dos líneas donde aparece, ディ**グ**ダグ, «Digudagu», que es lo correcto. El «Pac-Man Show» son las escenas cómicas que salen entre pantalla y pantalla, y Nyamco, el jefe de los gatos de Mappy.

## Cómo está escrito

El texto va en el código japonés de un byte por letra, que solo tiene katakana. El programa le añade cinco códigos (`presenta`, b03:41AF):

| Código | Qué hace |
|---|---|
| 1 | desde aquí, hiragana |
| 2 | desde aquí, katakana |
| 3 | una pausa |
| 13 | línea nueva |
| 0 | fin |

En hiragana, cada código se cambia por el del dibujo que toca (`a_hiragana`, b03:4173). Los dos signos que modifican una letra, ゛ y ゜, no caben a su lado: se pintan en la línea de encima, y por eso entre las dos líneas del recuadro hay siempre una vacía (`letra`, b03:40E5).

## En inglés

| Texto | Traducción |
|---|---|
| NAMCO COMMUNITY DISK MAGAZINE | Revista en disco de la comunidad de Namco |
| PUSH SPACE KEY | Pulsa la barra espaciadora |
| SELECT GAMES | Elige un juego |
| WAIT! DISK LOADING NOW! | ¡Espera! ¡Se está leyendo el disco! |
| Boot Error!! Please Reset | ¡Error al arrancar! Reinicia, por favor |

El último solo sale si el disco falla al arrancar.
"""

ES["LOS-DIBUJOS"] = """# Los dibujos

Todo está en SCREEN 2, un modo de los primeros MSX. Cada imagen sale de leer el disquete o de ejecutarlo.

## La portada

![La portada](../imagenes/portada.png)

La N verde no es parte del fondo: son **ocho sprites** encima de una N que solo tiene el borde rojo. Así un mismo cuadro de 8 puntos puede llevar tres colores por línea, y el fondo solo admite dos.

![La N, montada](../imagenes/n_verde.png)

![Los ocho sprites](../imagenes/sprites.png)

## Las letras

El juego de letras del menú: alfabeto, katakana, hiragana y el logotipo de namcot, partido en nueve trozos.

![Las 256 letras](../imagenes/letras.png)

## Las otras pantallas

| El logotipo | El menú | La espera |
|---|---|---|
| ![Namco presenta](../imagenes/logotipo.png) | ![El menú](../imagenes/menu.png) | ![Leyendo el disco](../imagenes/cargando.png) |
"""

ES["EL-SONIDO"] = """# El sonido

Siete músicas de entre tres y nueve segundos, de una a tres voces. Normalmente solo se oyen dos, una y otra vez: la 6 en la portada y la 7 en el menú. Para oír las demás está [el truco de la N](SECRETOS.html).

Si el MSX tiene **MSX-MUSIC**, dentro o en un cartucho FM-PAC, suenan por él; si no, por el PSG. Las dos versiones salen de ejecutar el motor del disquete:

{{MUSICAS}}

## Cómo elige el chip

`busca_fm` (b03:4240) recorre todas las ranuras buscando «PAC2», el nombre del FM-PAC; si no está, busca «APRL», el del MSX-MUSIC de dentro del ordenador. Al FM-PAC además hay que abrirle los puertos.

Cada música se escribe una sola vez. Con MSX-MUSIC usa los instrumentos del chip. Con el PSG, que no tiene instrumentos, el motor los imita: el volumen sube y baja en cada nota, y después el tono y el volumen tiemblan un poco (`adornos`, b03:6B25).

## Lo que nadie usa

El motor es el de Disk NG 1 y sabe hacer más de lo que se le pide:

- **Cinco tambores** (`tambor`, b03:6A67). Los prepara cada vez que empieza una música, pero ninguna los toca.
- **Efectos de sonido** (`empieza`, b03:665D), con tres voces para ellos. El menú no tiene ninguno.
- **Dieciséis instrumentos** para el PSG. Los dieciséis llevan los mismos datos, así que todos suenan igual.
- **Un deslizamiento del tono** (`desliza`, b03:6CC4), que ningún instrumento pide.
"""

ES["SECRETOS"] = """# Secretos y restos

## El truco de la N

**Mantén pulsada la N mientras arranca el disquete**, hasta que salga el logotipo de Namco. El programa mira esa tecla una sola vez, al empezar (`apunta_la_n`, b03:402B), y si está pulsada cambia la música:

| | Normal | Con la N |
|---|---|---|
| Portada | una música, repetida | seis, una detrás de otra |
| Menú | una música para todo | **cada juego tiene la suya** |

Así es como funciona siempre Disk NG 1. Aquí quedó escondido, y ningún texto del disquete lo dice. Las siete músicas están en [El sonido](EL-SONIDO.html).

## El Mappy que no se calla

En el disquete, los tres volúmenes de Mappy pasan antes por un añadido de 13 bytes detrás del juego (`mappy_sube_volumen`, b09:8000): si el volumen es menor de 11, le suma 5. Suena más fuerte que el cartucho.

El problema es que **el 0 también es menor de 11**. Mappy calla un canal poniéndole volumen 0 y deja puesta la última nota, así que en el disquete esa nota se queda sonando a volumen 5. En vez de silencio hay un zumbido:

| Cartucho | Disquete |
|---|---|
| <audio controls src="../audio/mappy_cartucho.mp3"></audio> | <audio controls src="../audio/mappy_disco.mp3"></audio> |

Son los mismos 25 segundos en los dos: la pantalla de título, el arranque de la partida y el juego sin tocar nada.

## La pila de Galaxian

El cartucho de Galaxian pone la pila en 0x0000, y lo primero que guarda en ella cae en la última dirección de la memoria, 0xFFFF. En un MSX esa dirección es especial: si la ranura está ampliada, ahí se elige qué parte de la ampliación se ve. Escribir cualquier cosa puede hacer desaparecer la memoria que se está usando.

En el disquete la pila empieza en 0xFFFF y ya no toca esa dirección (`galaxian_init`, b06:4010, y `galaxian_cuadro`, b06:4044). Medido con nuestro emulador en un minuto de juego: el cartucho escribe ahí más de 54.000 veces; el del disquete, ninguna.

## Un 0x2F perdido

En el disquete, los cinco clásicos llevan un 0x2F en la dirección 0xAA8A que los cartuchos no tienen. En cuatro de ellos cae en el relleno de detrás del juego. En Dig Dug cae dentro y cambia un 0x06, pero en una zona que el juego no lee: es una copia repetida de sus datos. No sabemos de dónde sale, y no estorba a ninguno.

## La N rota en un MSX1

![La portada con el chip de vídeo de un MSX1](../imagenes/portada_msx1.png)

Para escribir cada letra, el menú toca el registro 14 del chip de vídeo (`para_escribir`, b03:415D). Ese registro es del MSX2. El chip del MSX1 solo tiene ocho y solo mira los tres últimos bits del número, así que 14 es para él el 6: el que dice dónde están los dibujos de los sprites. Desde la primera letra, la N verde se rellena con trozos de otros dibujos.

No impide jugar: la imagen es de nuestro emulador con esa regla puesta, y el menú funciona igual.

## Restos de otras cosas

- **El programa que formateó el disco.** Con el menú se cargan 5.070 bytes que no son del MSX: un trozo del FORMAT 4.10 del MS-DOS de un NEC PC-98. Están sus mensajes en japonés, como «警告！ 固定ディスク» («¡Atención! Disco duro»), el menú con el que se elegía la unidad y los nombres IO.SYS, MSDOS.SYS y COMMAND.COM. En los dos sectores de arranque quedan otros 335 bytes, de código para el procesador 8086.
- **Un mensaje sin final.** «Boot Error!! Please Reset» se escribe con una función que para en el signo «$», y aquí falta. Si el disco falla al arrancar, detrás del mensaje sale basura hasta que aparezca un «$» en la memoria.
- **Medio menú repetido.** Detrás del cargador hay una copia del propio menú, sin el principio. Tampoco se usa.

## Código sin estrenar

- Una lectura del mando 2.
- Otra con las teclas T, F, G y V para moverse y X y Z para disparar: un segundo jugador en el mismo teclado.
- Una espera larga que nadie llama.
"""

ES["POR-DENTRO"] = """# Por dentro

- Código: %CODIGO% bytes. Datos: %DATOS%. Sin explicar: 0.
- %INSTRUCCIONES% instrucciones, %COMENTARIOS% comentadas (%DENSIDAD% %), %RUTINAS% rutinas y etiquetas.
- Volcado: sha1 `82c96e602bf5f881663bc2436e85adb5c4476b18`.

Esas cifras son de los dos arranques, el menú, el cargador, el primer sector de cada juego y los dos de Mappy con código cambiado. Los seis juegos tienen su propio desensamblado, y aquí se comprueba que lo demás son esos mismos bytes.

## El disquete, sector a sector

![Los 1.440 sectores](../imagenes/disquete.png)

Cada cuadrito es un sector de 512 bytes; en gris oscuro, los vacíos.

| Sectores | Color | Módulo | Lo que lleva |
|---|---|---|---|
| 0 | blanco | b00 | el primer arranque; corre en 0xC000 |
| 1 a 13 | gris claro | b01 | la lista de ficheros, vacía |
| 720 a 767 | azul claro | b03 | el menú, en 0x4000; en rojo, el trozo del FORMAT |
| 768 a 783 | azul oscuro | b04 | el cargador, que se copia a 0xC800 |
| 832 a 895 | amarillo | b05 | Pac-Man |
| 896 a 959 | verde | b06 | Galaxian |
| 960 a 1023 | morado | b07, b08, b09 | Mappy |
| 1024 a 1087 | naranja | b0A | Dig Dug |
| 1088 a 1151 | azul | b0B | Rally-X |
| 1152 a 1219 | rosa | b0C | SHM |
| 1438 | blanco | b02 | el segundo arranque |

No hay ficheros: todo se lee por número de sector. **El juego N empieza en el sector 832 + 64 × N**, y siempre se leen 68, que son 34 KB (`lee_juego`, b04:C83F). Los necesita SHM; con los demás entran también, sin molestar, los cuatro primeros sectores del siguiente.

## El arranque

1. El MSX carga el sector 0 en 0xC000 y salta a él (`arranque`, b00:C01E). Solo sirve para leer otro sector, el 1438, el penúltimo del disco.
2. Ese es el arranque de verdad (`segundo_arranque`, b02:C200). Se copia encima del primero, busca memoria para 0x4000-0xBFFF (`busca_ram`, b02:C272) y lee los 64 sectores del menú.
3. El menú deja el cargador en 0xC800 (`menu_arranque`, b03:4000), mira la N y, al elegir un juego, le pasa su número (`cargador`, b04:C800).
4. El cargador lee el juego encima del menú, limpia la pantalla y entra por la dirección de arranque que lleva en su cabecera.

El primer arranque conserva la rutina del segundo que busca memoria, pero un salto le pasa por encima. A diferencia de Disk NG 1, no hay cifrado ni ninguna comprobación contra copias.

## El motor de sonido

La interrupción llama una vez por cuadro a `tic` (b03:6605). Una pista es una lista de bytes (`lee_pista`, b03:6753):

| Bytes | Qué hacen |
|---|---|
| 0x80 + voz, nota | toca una nota; la 0x3F calla la voz |
| 0xC0, n | espera |
| 0xF1, dos bytes | el ritmo |
| 0xF2, voz, n | el instrumento |
| 0xF3, voz, n | el volumen |
| 0xF4, voz, n | sube el tono de la voz n notas |
| 0xF6, voz, n | el canal del chip |
| 0xFE | fin |

## Rehacer el disquete

El repositorio lleva los trece listados en `src/`. Con el disquete en la raíz como `diskng2.dsk`:

```
make verify     # reensambla y compara el disquete entero
make sanity     # ni un byte sin explicar
make test       # los tests
make imagenes musica web
```

De los seis juegos, `make verify` comprueba la huella con los bytes originales repuestos, y los pone como están. El emulador es `tools/maquina.c`.
"""
