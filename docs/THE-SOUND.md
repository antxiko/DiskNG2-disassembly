# The sound

Seven tunes between three and nine seconds long, with one to three voices. Normally only two are heard, over and over: number 6 on the title screen and number 7 in the menu. To hear the others there is [the N trick](SECRETS.html).

If the MSX has **MSX-MUSIC**, built in or in an FM-PAC cartridge, they play through it; otherwise, through the PSG. Both versions come from running the disk's own engine:

| No. | Where it plays | PSG | MSX-MUSIC | MSX-MUSIC instrument |
|---|---|---|---|---|
| 1 | Pac-Man, with N | <audio controls src="audio/musica_0_psg.mp3"></audio> | <audio controls src="audio/musica_0_fm.mp3"></audio> | vibraphone, acoustic bass |
| 2 | Galaxian, with N | <audio controls src="audio/musica_1_psg.mp3"></audio> | <audio controls src="audio/musica_1_fm.mp3"></audio> | guitar |
| 3 | Mappy, with N | <audio controls src="audio/musica_2_psg.mp3"></audio> | <audio controls src="audio/musica_2_fm.mp3"></audio> | harpsichord, guitar, electric guitar |
| 4 | Dig Dug, with N | <audio controls src="audio/musica_3_psg.mp3"></audio> | <audio controls src="audio/musica_3_fm.mp3"></audio> | violin |
| 5 | Rally-X, with N | <audio controls src="audio/musica_4_psg.mp3"></audio> | <audio controls src="audio/musica_4_fm.mp3"></audio> | vibraphone, acoustic bass |
| 6 | title screen; SHM, with N | <audio controls src="audio/musica_5_psg.mp3"></audio> | <audio controls src="audio/musica_5_fm.mp3"></audio> | vibraphone, electric guitar |
| 7 | the menu | <audio controls src="audio/musica_6_psg.mp3"></audio> | <audio controls src="audio/musica_6_fm.mp3"></audio> | synthesizer, piano |

## How it picks the chip

`busca_fm` (b03:4240) goes through every slot looking for "PAC2", the name of the FM-PAC; failing that, it looks for "APRL", that of an MSX-MUSIC inside the computer. The FM-PAC also needs its ports opened.

Each tune is written only once. With MSX-MUSIC it uses the instruments of the chip. With the PSG, which has no instruments, the engine imitates them: the volume rises and falls on each note, and then pitch and volume tremble a little (`adornos`, b03:6B25).

## What nobody uses

The engine is the one from Disk NG 1 and can do more than it is asked to:

- **Five drums** (`tambor`, b03:6A67). It sets them up every time a tune starts, but none of them plays them.
- **Sound effects** (`empieza`, b03:665D), with three voices of their own. The menu has none.
- **Sixteen instruments** for the PSG. All sixteen hold the same data, so they all sound the same.
- **A pitch slide** (`desliza`, b03:6CC4), which no instrument asks for.
