# Secretos y restos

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
