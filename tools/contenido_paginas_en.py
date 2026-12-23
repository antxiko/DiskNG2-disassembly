"""La prosa de la web en ingles."""
EN = {}
EN["THE-DISK"] = """# The disk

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
"""

EN["THE-TEXTS"] = """# The texts

The title screen is in Japanese. This is the whole text, line by line, with its translation:

{{TEXTOS}}

Dig Dug has a typo: its heading reads ディ**ク**ダグ, "Dikudagu", while the other two lines that name it have ディ**グ**ダグ, "Digudagu", which is right. The "Pac-Man Show" is the comic scenes between boards, and Nyamco is the boss of the cats in Mappy.

## How it is written

The text uses the Japanese one-byte code, which only has katakana. The program adds five codes to it (`presenta`, b03:41AF):

| Code | What it does |
|---|---|
| 1 | hiragana from here on |
| 2 | katakana from here on |
| 3 | a pause |
| 13 | new line |
| 0 | end |

In hiragana, each code is swapped for that of the right shape (`a_hiragana`, b03:4173). The two signs that modify a letter, ゛ and ゜, do not fit beside it: they are drawn on the line above, which is why there is always an empty line between the two lines in the box (`letra`, b03:40E5).

## In English

The rest is in English already: NAMCO COMMUNITY DISK MAGAZINE, PUSH SPACE KEY, SELECT GAMES, WAIT! DISK LOADING NOW! and Boot Error!! Please Reset. The last one only shows up if the disk fails while starting.
"""

EN["THE-GRAPHICS"] = """# The graphics

Everything is in SCREEN 2, a mode from the first MSX computers. Every picture comes from reading the disk or running it.

## The title screen

![The title screen](imagenes/portada.png)

The green N is not part of the background: it is **eight sprites** on top of an N that only has its red outline. That way a single 8-dot cell can hold three colours per line, while the background only allows two.

![The N, put together](imagenes/n_verde.png)

![The eight sprites](imagenes/sprites.png)

## The letters

The character set of the menu: the alphabet, katakana, hiragana and the namcot logo, cut into nine pieces.

![The 256 letters](imagenes/letras.png)

## The other screens

| The logo | The menu | The wait |
|---|---|---|
| ![Namco presents](imagenes/logotipo.png) | ![The menu](imagenes/menu.png) | ![Reading the disk](imagenes/cargando.png) |
"""

EN["THE-SOUND"] = """# The sound

Seven tunes between three and nine seconds long, with one to three voices. Normally only two are heard, over and over: number 6 on the title screen and number 7 in the menu. To hear the others there is [the N trick](SECRETS.html).

If the MSX has **MSX-MUSIC**, built in or in an FM-PAC cartridge, they play through it; otherwise, through the PSG. Both versions come from running the disk's own engine:

{{MUSICAS}}

## How it picks the chip

`busca_fm` (b03:4240) goes through every slot looking for "PAC2", the name of the FM-PAC; failing that, it looks for "APRL", that of an MSX-MUSIC inside the computer. The FM-PAC also needs its ports opened.

Each tune is written only once. With MSX-MUSIC it uses the instruments of the chip. With the PSG, which has no instruments, the engine imitates them: the volume rises and falls on each note, and then pitch and volume tremble a little (`adornos`, b03:6B25).

## What nobody uses

The engine is the one from Disk NG 1 and can do more than it is asked to:

- **Five drums** (`tambor`, b03:6A67). It sets them up every time a tune starts, but none of them plays them.
- **Sound effects** (`empieza`, b03:665D), with three voices of their own. The menu has none.
- **Sixteen instruments** for the PSG. All sixteen hold the same data, so they all sound the same.
- **A pitch slide** (`desliza`, b03:6CC4), which no instrument asks for.
"""

EN["SECRETS"] = """# Secrets and leftovers

## The N trick

**Hold down N while the disk starts**, until the Namco logo appears. The program looks at that key only once, at the very beginning (`apunta_la_n`, b03:402B), and if it is down the music changes:

| | Normal | With N |
|---|---|---|
| Title screen | one tune, repeated | six, one after another |
| Menu | one tune for everything | **each game has its own** |

That is how Disk NG 1 always works. Here it was left hidden, and no text on the disk mentions it. The seven tunes are in [The sound](THE-SOUND.html).

## The Mappy that never goes quiet

On the disk, Mappy's three volumes first go through a 13-byte addition behind the game (`mappy_sube_volumen`, b09:8000): if the volume is below 11, it adds 5. It plays louder than the cartridge.

The trouble is that **0 is below 11 too**. Mappy silences a channel by setting its volume to 0 and leaves the last note in place, so on the disk that note goes on sounding at volume 5. Instead of silence there is a hum:

| Cartridge | Disk |
|---|---|
| <audio controls src="audio/mappy_cartucho.mp3"></audio> | <audio controls src="audio/mappy_disco.mp3"></audio> |

Both are the same 25 seconds: the title screen, the start of a game and the game left alone.

## Galaxian's stack

The Galaxian cartridge puts its stack at 0x0000, and the first thing it saves there lands on the last address in memory, 0xFFFF. On an MSX that address is special: if the slot is expanded, it chooses which part of the expansion is visible. Writing just anything there can make the memory in use disappear.

On the disk the stack starts at 0xFFFF and no longer touches that address (`galaxian_init`, b06:4010, and `galaxian_cuadro`, b06:4044). Measured on our emulator over one minute of play: the cartridge writes there more than 54,000 times; the one on the disk, never.

## A stray 0x2F

On the disk, all five classics have a 0x2F at address 0xAA8A that the cartridges lack. In four of them it falls in the padding behind the game. In Dig Dug it falls inside and replaces a 0x06, but in an area the game does not read: a repeated copy of its data. We do not know where it comes from, and it bothers none of them.

## The broken N on an MSX1

![The title screen with the video chip of an MSX1](imagenes/portada_msx1.png)

To write each letter, the menu touches register 14 of the video chip (`para_escribir`, b03:415D). That register belongs to the MSX2. The MSX1 chip only has eight and only looks at the last three bits of the number, so to it 14 means 6: the one that says where the sprite shapes are. From the first letter on, the green N fills up with bits of other shapes.

It does not stop you from playing: the picture is from our emulator with that rule applied, and the menu works just the same.

## Leftovers from other things

- **The program that formatted the disk.** Along with the menu come 5,070 bytes that are not from the MSX: a piece of the MS-DOS FORMAT 4.10 of a NEC PC-98. Its Japanese messages are there, such as "警告！ 固定ディスク" ("Warning! Hard disk"), the menu for choosing the drive and the names IO.SYS, MSDOS.SYS and COMMAND.COM. The two boot sectors hold another 335 bytes, of code for the 8086 processor.
- **A message with no end.** "Boot Error!! Please Reset" is written with a function that stops at a "$" sign, and here it is missing. If the disk fails while starting, garbage follows the message until a "$" turns up in memory.
- **Half the menu, repeated.** Behind the loader there is a copy of the menu itself, without its beginning. It is not used either.

## Code never used

- A routine to read joystick 2.
- Another for the keys T, F, G and V to move and X and Z to fire: a second player on the same keyboard.
- A long wait that nobody calls.
"""

EN["UNDER-THE-HOOD"] = """# Under the hood

- Code: %CODIGO% bytes. Data: %DATOS%. Unexplained: 0.
- %INSTRUCCIONES% instructions, %COMENTARIOS% commented (%DENSIDAD%%), %RUTINAS% routines and labels.
- Dump: sha1 `82c96e602bf5f881663bc2436e85adb5c4476b18`.

Those figures are for the two boot programs, the menu, the loader, the first sector of each game and the two of Mappy with altered code. All six games have a disassembly of their own, and here we check that the rest are those very bytes.

## The disk, sector by sector

![The 1,440 sectors](imagenes/disquete.png)

Each little square is a 512-byte sector; the dark grey ones are empty.

| Sectors | Colour | Module | What they hold |
|---|---|---|---|
| 0 | white | b00 | the first boot program; it runs at 0xC000 |
| 1 to 13 | light grey | b01 | the file list, empty |
| 720 to 767 | light blue | b03 | the menu, at 0x4000; in red, the piece of FORMAT |
| 768 to 783 | dark blue | b04 | the loader, copied to 0xC800 |
| 832 to 895 | yellow | b05 | Pac-Man |
| 896 to 959 | green | b06 | Galaxian |
| 960 to 1023 | purple | b07, b08, b09 | Mappy |
| 1024 to 1087 | orange | b0A | Dig Dug |
| 1088 to 1151 | blue | b0B | Rally-X |
| 1152 to 1219 | pink | b0C | SHM |
| 1438 | white | b02 | the second boot program |

There are no files: everything is read by sector number. **Game N starts at sector 832 + 64 × N**, and 68 are always read, which is 34 KB (`lee_juego`, b04:C83F). SHM needs them; with the others, the first four sectors of the next game come in too, harmlessly.

## Starting up

1. The MSX loads sector 0 at 0xC000 and jumps to it (`arranque`, b00:C01E). All it does is read another sector, 1438, the last but one on the disk.
2. That one is the real boot program (`segundo_arranque`, b02:C200). It copies itself over the first, finds memory for 0x4000-0xBFFF (`busca_ram`, b02:C272) and reads the 64 sectors of the menu.
3. The menu leaves the loader at 0xC800 (`menu_arranque`, b03:4000), looks at the N key and, once a game is chosen, hands over its number (`cargador`, b04:C800).
4. The loader reads the game on top of the menu, clears the screen and goes in through the start address in its header.

The first boot program still has the second one's routine to look for memory, but a jump skips it. Unlike Disk NG 1, there is no encryption and no check against copies.

## The sound engine

The interrupt calls `tic` (b03:6605) once per frame. A track is a list of bytes (`lee_pista`, b03:6753):

| Bytes | What they do |
|---|---|
| 0x80 + voice, note | plays a note; 0x3F silences the voice |
| 0xC0, n | waits |
| 0xF1, two bytes | the tempo |
| 0xF2, voice, n | the instrument |
| 0xF3, voice, n | the volume |
| 0xF4, voice, n | raises the voice by n notes |
| 0xF6, voice, n | the chip channel |
| 0xFE | the end |

## Rebuilding the disk

The repository has the thirteen listings in `src/`. With the disk in the root as `diskng2.dsk`:

```
make verify     # reassembles it and compares the whole disk
make sanity     # not one byte unexplained
make test       # the tests
make imagenes musica web
```

For the six games, `make verify` checks the fingerprint with the original bytes put back, and leaves them as they are. The emulator is `tools/maquina.c`.
"""
