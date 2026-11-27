# PIC_ARC.rp2040

Gry w PicoMite MMBasic dla Waveshare RP2040-LCD-0.96 Rev 2.0. Obraz wyświetla się na LCD płytki, a sterowanie odbywa się klawiaturą przez terminal USB, np. Tera Term.

PicoMite MMBasic games for the Waveshare RP2040-LCD-0.96 Rev 2.0. Games run on the board’s LCD and receive keyboard input through a USB terminal such as Tera Term. The games and original instructions are in Polish.

## Gry / Games

| Gra / Game | Kod / Source |
| --- | --- |
| POKE | [POKE.BAS](games/POKE.BAS) |
| POLF3D | [POLF3D_V1_3_PL.BAS](games/POLF3D_V1_3_PL.BAS) |
| Asteroids Pico | [ASTEROIDS_PICOMITE_V4.BAS](games/ASTEROIDS_PICOMITE_V4.BAS) |
| Doom Pico | [DOOM_PICO_V0_5_PL.BAS](games/DOOM_PICO_V0_5_PL.BAS) |
| Pong | [PONG.BAS](games/PONG.BAS) |
| Snake | [SNAKE.BAS](games/SNAKE.BAS) |
| Space Invaders | [INVADERS.BAS](games/INVADERS.BAS) |
| Mini Pac-Man | [PACMAN.BAS](games/PACMAN.BAS) |
| Tetris | [TETRIS.BAS](games/TETRIS.BAS) |
| Arkanoid | [ARKANOID.BAS](games/ARKANOID.BAS) |
| Wyścigi / Racing | [WYSCIGI.BAS](games/WYSCIGI.BAS) |
| Czołgi / Tanks | [CZOLGI.BAS](games/CZOLGI.BAS) |
| Żaba / Frog | [ZABA.BAS](games/ZABA.BAS) |
| Fill Shoot | [FILL.BAS](games/FILL.BAS) |

## Zestawy i wcześniejsze wersje / Collections and earlier versions

- [Pico Arcade 6](collections/PICO6.BAS) zawiera sześć gier w jednym programie / six games in one program.
- [Pico Arcade 4](collections/ARCADE4.BAS) zawiera cztery gry poziome / four landscape games in one program.
- [Brick Game](variants/portrait) zawiera cztery gry w pionie 80 × 160 / four portrait games.
- [Archiwum](archive) zawiera wcześniejsze wydania POLF3D, Asteroids Pico i Doom Pico / earlier releases.
- [Dokumentacja](docs) zawiera oryginalne instrukcje z paczek projektu / original project guides.

Łącznie 37 różnych plików .BAS. Zachowano treść oryginalnych kodów, w tym odrębne wersje pionowe.

There are 37 distinct .BAS files. The original source contents are preserved, including separate portrait editions.

## Uruchamianie / Running a game

Skonfiguruj PicoMite i LCD według [instrukcji na stronie projektu](https://pico-arcade-096.magneticchalet1.chatgpt.site). Pobierz wybrany plik .BAS i prześlij go na płytkę przez XMODEM w Tera Term. Przykład dla POKE zapisanego jako A:/POKE.BAS.

Configure PicoMite and the LCD using the [project site](https://pico-arcade-096.magneticchalet1.chatgpt.site). Download a .BAS file and transfer it to the board using XMODEM in Tera Term. For POKE saved as A:/POKE.BAS, use the following command.

```basic
RUN "A:/POKE.BAS"
```

Wydania poziome używają LCD 160 × 80. Ustawienia dla plików w variants/portrait opisano w docs/Brick_Game_RP2040_Pion_PL/START_PL.txt.

Landscape releases use a 160 × 80 LCD. Portrait settings for files in variants/portrait are described in docs/Brick_Game_RP2040_Pion_PL/START_PL.txt.

## POKE

Łapanie i ewolucja potworków, walki turowe, osiem map, zadania, arena i trzy poziomy trudności. W/A/S/D lub strzałki sterują ruchem, I otwiera statystyki, P używa mikstury, Z zapisuje, a Q kończy grę. Zapisz postęp przed wyjściem przez Q. Postęp trafia do poke3.sav w bieżącym katalogu.

Creature catching and evolution, turn-based battles, eight maps, quests, an arena and three difficulty levels. Move with W/A/S/D or the arrow keys, open stats with I, use a potion with P, save with Z and quit with Q. Save before quitting with Q. Progress is stored in poke3.sav in the current directory.

![Okładka POKE / POKE cover](artwork/POKE.webp)
