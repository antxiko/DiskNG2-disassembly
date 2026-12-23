# The disk

![Namco presents](imagenes/logotipo.png)

Disk NG 2 is a 720 KB floppy disk that Namcot published in 1990 with six MSX games: five of its 1984 cartridges and a new one, SHM, which only came out here. It follows [Disk NG 1](https://antxiko.github.io/DiskNG1-disassembly/) and also calls itself the *Namco Community Disk Magazine*.

## The title screen

A text introduces the six games, writing itself letter by letter inside the box. It takes three and a quarter minutes, and then starts again. Here it is in full and at its own speed; the translation is in [The texts](THE-TEXTS.html).

![The title screen, with its whole text](imagenes/portada.gif)

The space bar goes on to the menu, but it has to be held for a moment: the program only looks at it between letters.

## The menu

![The menu](imagenes/menu.gif)

Up and down move the arrow and the space bar chooses; joystick 1 works too. The same tune plays all along, unless you know [the N trick](SECRETS.html).

Once chosen, the whole game is read into memory and started. If the disk fails, the loader tries again, with no limit.

## The six games

![The six title screens](imagenes/juegos.png)

Every one of them has its own disassembly. This is what changes on the disk:

| Game | Against the cartridge |
|---|---|
| [Pac-Man](https://antxiko.github.io/PacMan-disassembly/) | the same; it is the second version of the cartridge, the 16 KB one |
| [Galaxian](https://antxiko.github.io/Galaxian-disassembly/) | the stack moves, so that it does not run over an MSX register: see [Secrets](SECRETS.html) |
| [Mappy](https://antxiko.github.io/Mappy-disassembly/) | it plays louder, and never goes quiet again: see [Secrets](SECRETS.html) |
| [Dig Dug](https://antxiko.github.io/DigDug-disassembly/) | the same, but for one byte it never reads |
| [Rally-X](https://antxiko.github.io/RallyX-disassembly/) | the same |
| [SHM](https://antxiko.github.io/SHM-disassembly/) | there was no cartridge: its disassembly comes from this very disk |

The five classics lack the letters "AB" at the beginning, the mark by which an MSX recognises a cartridge. In SHM it is the loader that wipes them when starting it. Here the games run from memory.
