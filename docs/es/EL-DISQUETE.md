# El disquete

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
