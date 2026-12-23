# Disk NG 2 - commented disassembly

*(También [en castellano](README.es.md).)*

The commented disassembly of **Disk NG 2** (Namcot, 1990) for MSX: a 720 KB disk without files, with six games and a menu.

- **100%** of the disk explained: 4,300 bytes of code and 40,244 of named data in the boot programs, the menu, the loader and the sectors that change. The six games are checked against their originals, which have [a disassembly each](docs/THE-DISK.md).
- **71.8%** of the instructions commented, 235 routines and labels.
- The disk comes out again **byte for byte** (`make verify`).
- The N trick, the Mappy that never goes quiet and what was left of a PC-98: [SECRETS](docs/SECRETS.md).
- The seven tunes, for the PSG and for MSX-MUSIC: [THE SOUND](docs/THE-SOUND.md). The Japanese text of the title screen, translated: [THE TEXTS](docs/THE-TEXTS.md).
- Every picture and sound comes from reading the disk or running it on our own emulator (`make imagenes`, `make musica`).

The website: <https://antxiko.github.io/DiskNG2-disassembly/>
(in Spanish: <https://antxiko.github.io/DiskNG2-disassembly/es/>).

## Rebuilding it

The disk is not distributed. Put your own in the root as `diskng2.dsk` (sha1 `82c96e60...`) and run `make`. Details in [UNDER THE HOOD](docs/UNDER-THE-HOOD.md).

## Legal notice

The games belong to Namco (Bandai Namco) and its holders. The licence in `LICENSE` covers only the tools, comments, analysis and documentation here. See [LEGAL-NOTICE.md](LEGAL-NOTICE.md).
