# The texts

The title screen is in Japanese. This is the whole text, line by line, with its translation:

| Japanese | Translation |
|---|---|
| このソフトは、6タイトルのゲームがたのしめます。 | This software lets you enjoy six games. |
| パックマン   ギャラクシアン   マッピー | Pac-Man, Galaxian, Mappy, |
| ディグダグ   ラリーX   そして・・・ | Dig Dug, Rally-X, and... |
| このソフトだけのオリジナルゲーム! | an original game found only here! |
| SHM | SHM |
| SHMとは・・・・・? | What is SHM? |
| 3D(スリーディメンジョン) シューティング! | 3D (three-dimension) shooting! |
| パワーアップ!デカキャラなどスリルたっぷり! | Power-ups, giant characters and plenty of thrills! |
| そして、おなじみソフトがぞくぞく、とうじょうします。 | And then the old favourites, one after another. |
| パックマン(PACMAN) | PACMAN |
| あぶない!てんめつする エサ を くえ! | Danger! Eat the flashing food! |
| めいろにならんだエサを | The food lined up in the maze |
| どんどんたべる きいろいパックマン! | is gobbled up by yellow Pac-Man! |
| それをジャマする 4ひきの モンスターとの | Four monsters get in the way: |
| テにアセにぎる ついげきせん!! | a chase that makes your palms sweat!! |
| てんめつする パワーエサで たちばが ぎゃくてん! | The flashing power food turns the tables! |
| イジケモンスターを やっつけろ! | Beat the cowering monsters! |
| ゆかいなパックマンショーでひとやすみ。 | Take a break with the funny Pac-Man Show. |
| コミカルアクションゲーム「パックマン」 | "Pac-Man", the comical action game |
| ギャラクシアン(GALAXIAN) | GALAXIAN |
| しれい! エイリアンを ゲキハ せよ! | Your orders: destroy the aliens! |
| エイリアンの だいへんたい! | A huge formation of aliens! |
| ギャラクシップで ついげき だ! | Chase them in the Galaxip! |
| つぎつぎに こうげきする てきを たくみにかわし | Skilfully dodge the enemies as they attack one after another |
| コスミックミサイルで ゲキハ せよ! | and destroy them with cosmic missiles! |
| ナムコのスペースゲームのげんてん「ギャラクシアン」 | "Galaxian", where Namco's space games began |
| マッピー(MAPPY) | MAPPY |
| おって、おわれて・・・CAT CHASE GAME | Chase and be chased... CAT CHASE GAME |
| せいぎかん あふれる げんきなポリス、マッピー! | Mappy, a lively policeman with a great sense of justice! |
| とうひんさがして、いったりきたり、おいかけっこ。 | Looking for stolen goods, back and forth, playing tag. |
| ニャームコたちに きをつけろ! | Watch out for Nyamco and his gang! |
| トランポリン、パワードアを うまくつかってクリア! | Use the trampolines and power doors well to clear it! |
| かわいい、たのしい われらが「マッピー」 | Our cute and fun "Mappy" |
| ディクダグ(DIG DUG) | DIG DUG (misspelt in the Japanese) |
| パンクさせるより、つぶしちゃえ! | Don't burst them, squash them! |
| じょうげさゆうに ちちゅうを ほりすすみ、 | Dig underground, up, down, left and right, |
| モンスター(プーカ、ファイガー)たいじ! | and get rid of the monsters (Pooka and Fygar)! |
| ポンプで てきを プクプクポン!! | With the pump the enemy swells, swells and pops!! |
| ひっさつ! がんせきおとしで いちもうだじん! | The killer blow: drop a rock and get them all at once! |
| せんりゃくてきあなほりゲーム「ディグダグ」 | "Dig Dug", the strategic digging game |
| ラリーX(RALLY-X) | RALLY-X |
| レーダーで チェックポイントを さがせ! | Find the check points with the radar! |
| めいろに かくされた チェックポイント! | Check points hidden in a maze! |
| レーダーたよりに クリアするラリーゲーム! | A rally game you clear by trusting the radar! |
| コースは たいこうしゃ しょうがいぶつありの | The course, with oncoming cars and obstacles, |
| なかなかのなんコース | is quite a tough one. |
| コースのよみ、すばやい はんだん!! | Read the course and decide quickly!! |
| えんまく はって てきを かいひ しろ!! | Lay a smoke screen and avoid the enemy!! |
| 「ラリーX」けいかいなBGMがさすがナムコです。 | "Rally-X": the lively BGM is just what you expect from Namco. |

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
