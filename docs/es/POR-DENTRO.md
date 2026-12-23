# Por dentro

- Código: 4.300 bytes. Datos: 40.244. Sin explicar: 0.
- 2.127 instrucciones, 1.528 comentadas (71,8 %), 235 rutinas y etiquetas.
- Volcado: sha1 `82c96e602bf5f881663bc2436e85adb5c4476b18`.

Esas cifras son de los dos arranques, el menú, el cargador, el primer sector de cada juego y los dos de Mappy con código cambiado. Los seis juegos tienen su propio desensamblado, y aquí se comprueba que lo demás son esos mismos bytes.

## El disquete, sector a sector

![Los 1.440 sectores](../imagenes/disquete.png)

Cada cuadrito es un sector de 512 bytes; en gris oscuro, los vacíos.

| Sectores | Color | Módulo | Lo que lleva |
|---|---|---|---|
| 0 | blanco | b00 | el primer arranque; corre en 0xC000 |
| 1 a 13 | gris claro | b01 | la lista de ficheros, vacía |
| 720 a 767 | azul claro | b03 | el menú, en 0x4000; en rojo, el trozo del FORMAT |
| 768 a 783 | azul oscuro | b04 | el cargador, que se copia a 0xC800 |
| 832 a 895 | amarillo | b05 | Pac-Man |
| 896 a 959 | verde | b06 | Galaxian |
| 960 a 1023 | morado | b07, b08, b09 | Mappy |
| 1024 a 1087 | naranja | b0A | Dig Dug |
| 1088 a 1151 | azul | b0B | Rally-X |
| 1152 a 1219 | rosa | b0C | SHM |
| 1438 | blanco | b02 | el segundo arranque |

No hay ficheros: todo se lee por número de sector. **El juego N empieza en el sector 832 + 64 × N**, y siempre se leen 68, que son 34 KB (`lee_juego`, b04:C83F). Los necesita SHM; con los demás entran también, sin molestar, los cuatro primeros sectores del siguiente.

## El arranque

1. El MSX carga el sector 0 en 0xC000 y salta a él (`arranque`, b00:C01E). Solo sirve para leer otro sector, el 1438, el penúltimo del disco.
2. Ese es el arranque de verdad (`segundo_arranque`, b02:C200). Se copia encima del primero, busca memoria para 0x4000-0xBFFF (`busca_ram`, b02:C272) y lee los 64 sectores del menú.
3. El menú deja el cargador en 0xC800 (`menu_arranque`, b03:4000), mira la N y, al elegir un juego, le pasa su número (`cargador`, b04:C800).
4. El cargador lee el juego encima del menú, limpia la pantalla y entra por la dirección de arranque que lleva en su cabecera.

El primer arranque conserva la rutina del segundo que busca memoria, pero un salto le pasa por encima. A diferencia de Disk NG 1, no hay cifrado ni ninguna comprobación contra copias.

## El motor de sonido

La interrupción llama una vez por cuadro a `tic` (b03:6605). Una pista es una lista de bytes (`lee_pista`, b03:6753):

| Bytes | Qué hacen |
|---|---|
| 0x80 + voz, nota | toca una nota; la 0x3F calla la voz |
| 0xC0, n | espera |
| 0xF1, dos bytes | el ritmo |
| 0xF2, voz, n | el instrumento |
| 0xF3, voz, n | el volumen |
| 0xF4, voz, n | sube el tono de la voz n notas |
| 0xF6, voz, n | el canal del chip |
| 0xFE | fin |

## Rehacer el disquete

El repositorio lleva los trece listados en `src/`. Con el disquete en la raíz como `diskng2.dsk`:

```
make verify     # reensambla y compara el disquete entero
make sanity     # ni un byte sin explicar
make test       # los tests
make imagenes musica web
```

De los seis juegos, `make verify` comprueba la huella con los bytes originales repuestos, y los pone como están. El emulador es `tools/maquina.c`.
