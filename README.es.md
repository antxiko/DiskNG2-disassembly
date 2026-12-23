# Disk NG 2 - desensamblado comentado

*(Also [in English](README.md).)*

El desensamblado comentado de **Disk NG 2** (Namcot, 1990) para MSX: un disquete de 720 KB sin ficheros, con seis juegos y un menú.

- **100 %** del disquete explicado: 4.300 bytes de código y 40.244 de datos con nombre en los arranques, el menú, el cargador y los sectores que cambian. Los seis juegos se comprueban contra sus originales, que tienen [cada uno su desensamblado](docs/es/EL-DISQUETE.md).
- **71,8 %** de las instrucciones comentadas, 235 rutinas y etiquetas.
- El disquete vuelve a salir **byte a byte** (`make verify`).
- El truco de la N, el Mappy que no se calla y lo que quedó de un PC-98: [SECRETOS](docs/es/SECRETOS.md).
- Las siete músicas, para el PSG y para MSX-MUSIC: [EL SONIDO](docs/es/EL-SONIDO.md). El texto japonés de la portada, traducido: [LOS TEXTOS](docs/es/LOS-TEXTOS.md).
- Todas las imágenes y los sonidos salen de leer el disquete o de ejecutarlo en un emulador propio (`make imagenes`, `make musica`).

La web: <https://antxiko.github.io/DiskNG2-disassembly/es/>
(en inglés: <https://antxiko.github.io/DiskNG2-disassembly/>).

## Rehacerlo

El disquete no se distribuye. Pon el tuyo en la raíz como `diskng2.dsk` (sha1 `82c96e60...`) y ejecuta `make`. Los detalles, en [POR DENTRO](docs/es/POR-DENTRO.md).

## Aviso legal

Los juegos son de Namco (Bandai Namco) y de sus titulares. La licencia de `LICENSE` cubre solo las herramientas, los comentarios, el análisis y la documentación de aquí. Ver [AVISO-LEGAL.md](AVISO-LEGAL.md).
