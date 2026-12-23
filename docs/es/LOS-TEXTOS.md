# Los textos

La portada está en japonés. Este es el texto completo, línea a línea, con su traducción:

| Japonés | Traducción |
|---|---|
| このソフトは、6タイトルのゲームがたのしめます。 | Con este programa puedes disfrutar de seis juegos. |
| パックマン   ギャラクシアン   マッピー | Pac-Man, Galaxian, Mappy, |
| ディグダグ   ラリーX   そして・・・ | Dig Dug, Rally-X y además... |
| このソフトだけのオリジナルゲーム! | ¡un juego original que solo está aquí! |
| SHM | SHM |
| SHMとは・・・・・? | ¿Qué es SHM? |
| 3D(スリーディメンジョン) シューティング! | ¡Disparos en 3D (tres dimensiones)! |
| パワーアップ!デカキャラなどスリルたっぷり! | ¡Mejoras, enemigos enormes y muchas emociones! |
| そして、おなじみソフトがぞくぞく、とうじょうします。 | Y además, los juegos de siempre, uno detrás de otro. |
| パックマン(PACMAN) | PACMAN |
| あぶない!てんめつする エサ を くえ! | ¡Peligro! ¡Come el cebo que parpadea! |
| めいろにならんだエサを | El cebo repartido por el laberinto |
| どんどんたべる きいろいパックマン! | lo devora sin parar el amarillo Pac-Man. |
| それをジャマする 4ひきの モンスターとの | Cuatro monstruos se lo quieren impedir: |
| テにアセにぎる ついげきせん!! | ¡una persecución que hace sudar las manos! |
| てんめつする パワーエサで たちばが ぎゃくてん! | ¡Con el cebo de poder, que parpadea, cambian las tornas! |
| イジケモンスターを やっつけろ! | ¡Acaba con los monstruos acobardados! |
| ゆかいなパックマンショーでひとやすみ。 | Y un descanso con el divertido Pac-Man Show. |
| コミカルアクションゲーム「パックマン」 | «Pac-Man», el juego de acción cómico |
| ギャラクシアン(GALAXIAN) | GALAXIAN |
| しれい! エイリアンを ゲキハ せよ! | ¡Es una orden! ¡Destruye a los alienígenas! |
| エイリアンの だいへんたい! | ¡Una enorme formación de alienígenas! |
| ギャラクシップで ついげき だ! | ¡Persíguelos con la Galaxip! |
| つぎつぎに こうげきする てきを たくみにかわし | Esquiva con destreza a los enemigos, que atacan sin parar, |
| コスミックミサイルで ゲキハ せよ! | ¡y destrúyelos con tus misiles cósmicos! |
| ナムコのスペースゲームのげんてん「ギャラクシアン」 | «Galaxian», el origen de los juegos espaciales de Namco |
| マッピー(MAPPY) | MAPPY |
| おって、おわれて・・・CAT CHASE GAME | Perseguir y ser perseguido... CAT CHASE GAME (persecución de gatos) |
| せいぎかん あふれる げんきなポリス、マッピー! | ¡Mappy, un policía lleno de energía y de sentido de la justicia! |
| とうひんさがして、いったりきたり、おいかけっこ。 | Busca lo robado, de aquí para allá, jugando al pillapilla. |
| ニャームコたちに きをつけろ! | ¡Cuidado con Nyamco y los suyos! |
| トランポリン、パワードアを うまくつかってクリア! | ¡Usa bien las camas elásticas y las puertas de poder para superarlo! |
| かわいい、たのしい われらが「マッピー」 | Nuestro simpático y divertido «Mappy» |
| ディクダグ(DIG DUG) | DIG DUG (en japonés, con una errata) |
| パンクさせるより、つぶしちゃえ! | ¡Mejor aplastarlos que reventarlos! |
| じょうげさゆうに ちちゅうを ほりすすみ、 | Cava bajo tierra en todas direcciones |
| モンスター(プーカ、ファイガー)たいじ! | ¡y acaba con los monstruos Pooka y Fygar! |
| ポンプで てきを プクプクポン!! | ¡Con la bomba, el enemigo se hincha, se hincha y pum! |
| ひっさつ! がんせきおとしで いちもうだじん! | ¡El golpe mortal: una roca, y caen todos de una vez! |
| せんりゃくてきあなほりゲーム「ディグダグ」 | «Dig Dug», el juego estratégico de cavar hoyos |
| ラリーX(RALLY-X) | RALLY-X |
| レーダーで チェックポイントを さがせ! | ¡Busca los puntos de control con el radar! |
| めいろに かくされた チェックポイント! | ¡Puntos de control escondidos en un laberinto! |
| レーダーたよりに クリアするラリーゲーム! | ¡Un rally que se supera guiándose por el radar! |
| コースは たいこうしゃ しょうがいぶつありの | El circuito, con coches de frente y obstáculos, |
| なかなかのなんコース | es de los difíciles. |
| コースのよみ、すばやい はんだん!! | ¡Lee el circuito y decide deprisa! |
| えんまく はって てきを かいひ しろ!! | ¡Suelta una cortina de humo y esquiva al enemigo! |
| 「ラリーX」けいかいなBGMがさすがナムコです。 | «Rally-X»: con esa música tan animada, se nota que es de Namco. |

Dig Dug sale con una errata: en su título pone ディ**ク**ダグ, «Dikudagu», y en las otras dos líneas donde aparece, ディ**グ**ダグ, «Digudagu», que es lo correcto. El «Pac-Man Show» son las escenas cómicas que salen entre pantalla y pantalla, y Nyamco, el jefe de los gatos de Mappy.

## Cómo está escrito

El texto va en el código japonés de un byte por letra, que solo tiene katakana. El programa le añade cinco códigos (`presenta`, b03:41AF):

| Código | Qué hace |
|---|---|
| 1 | desde aquí, hiragana |
| 2 | desde aquí, katakana |
| 3 | una pausa |
| 13 | línea nueva |
| 0 | fin |

En hiragana, cada código se cambia por el del dibujo que toca (`a_hiragana`, b03:4173). Los dos signos que modifican una letra, ゛ y ゜, no caben a su lado: se pintan en la línea de encima, y por eso entre las dos líneas del recuadro hay siempre una vacía (`letra`, b03:40E5).

## En inglés

| Texto | Traducción |
|---|---|
| NAMCO COMMUNITY DISK MAGAZINE | Revista en disco de la comunidad de Namco |
| PUSH SPACE KEY | Pulsa la barra espaciadora |
| SELECT GAMES | Elige un juego |
| WAIT! DISK LOADING NOW! | ¡Espera! ¡Se está leyendo el disco! |
| Boot Error!! Please Reset | ¡Error al arrancar! Reinicia, por favor |

El último solo sale si el disco falla al arrancar.
