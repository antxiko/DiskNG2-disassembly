# Under the hood

- Code: 4,300 bytes. Data: 40,244. Unexplained: 0.
- 2,127 instructions, 1,528 commented (71.8%), 235 routines and labels.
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
