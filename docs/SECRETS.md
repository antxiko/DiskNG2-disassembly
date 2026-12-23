# Secrets and leftovers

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
