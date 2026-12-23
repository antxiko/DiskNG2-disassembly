# El sonido

Siete músicas de entre tres y nueve segundos, de una a tres voces. Normalmente solo se oyen dos, una y otra vez: la 6 en la portada y la 7 en el menú. Para oír las demás está [el truco de la N](SECRETOS.html).

Si el MSX tiene **MSX-MUSIC**, dentro o en un cartucho FM-PAC, suenan por él; si no, por el PSG. Las dos versiones salen de ejecutar el motor del disquete:

| N.º | Dónde suena | PSG | MSX-MUSIC | Instrumento del MSX-MUSIC |
|---|---|---|---|---|
| 1 | Pac-Man, con la N | <audio controls src="../audio/musica_0_psg.mp3"></audio> | <audio controls src="../audio/musica_0_fm.mp3"></audio> | vibráfono, contrabajo |
| 2 | Galaxian, con la N | <audio controls src="../audio/musica_1_psg.mp3"></audio> | <audio controls src="../audio/musica_1_fm.mp3"></audio> | guitarra |
| 3 | Mappy, con la N | <audio controls src="../audio/musica_2_psg.mp3"></audio> | <audio controls src="../audio/musica_2_fm.mp3"></audio> | clavecín, guitarra, guitarra eléctrica |
| 4 | Dig Dug, con la N | <audio controls src="../audio/musica_3_psg.mp3"></audio> | <audio controls src="../audio/musica_3_fm.mp3"></audio> | violín |
| 5 | Rally-X, con la N | <audio controls src="../audio/musica_4_psg.mp3"></audio> | <audio controls src="../audio/musica_4_fm.mp3"></audio> | vibráfono, contrabajo |
| 6 | la portada; SHM, con la N | <audio controls src="../audio/musica_5_psg.mp3"></audio> | <audio controls src="../audio/musica_5_fm.mp3"></audio> | vibráfono, guitarra eléctrica |
| 7 | el menú | <audio controls src="../audio/musica_6_psg.mp3"></audio> | <audio controls src="../audio/musica_6_fm.mp3"></audio> | sintetizador, piano |

## Cómo elige el chip

`busca_fm` (b03:4240) recorre todas las ranuras buscando «PAC2», el nombre del FM-PAC; si no está, busca «APRL», el del MSX-MUSIC de dentro del ordenador. Al FM-PAC además hay que abrirle los puertos.

Cada música se escribe una sola vez. Con MSX-MUSIC usa los instrumentos del chip. Con el PSG, que no tiene instrumentos, el motor los imita: el volumen sube y baja en cada nota, y después el tono y el volumen tiemblan un poco (`adornos`, b03:6B25).

## Lo que nadie usa

El motor es el de Disk NG 1 y sabe hacer más de lo que se le pide:

- **Cinco tambores** (`tambor`, b03:6A67). Los prepara cada vez que empieza una música, pero ninguna los toca.
- **Efectos de sonido** (`empieza`, b03:665D), con tres voces para ellos. El menú no tiene ninguno.
- **Dieciséis instrumentos** para el PSG. Los dieciséis llevan los mismos datos, así que todos suenan igual.
- **Un deslizamiento del tono** (`desliza`, b03:6CC4), que ningún instrumento pide.
