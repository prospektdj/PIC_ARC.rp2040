# PIC_ARC.rp2040

**PL** Gry w PicoMite MMBasic dla Waveshare RP2040-LCD-0.96 Rev 2.0. Obraz wyświetla się na LCD płytki, a sterowanie odbywa się klawiaturą przez terminal USB, np. Tera Term.

**EN** PicoMite MMBasic games for the Waveshare RP2040-LCD-0.96 Rev 2.0. Games run on the board’s LCD and receive keyboard input through a USB terminal such as Tera Term. The games and original instructions are in Polish.

<img src="artwork/site/waveshare-board.webp" alt="Stylizowana płytka Waveshare z grą Asteroids / Stylized Waveshare board showing Asteroids" width="605">

[Strona projektu / Project site](https://pico-arcade-096.magneticchalet1.chatgpt.site) · [Gry / Games](#gry--games) · [Programy / Programs](#programy--programs) · [Instalacja / Setup](#instalacja--setup) · [Grafiki / Artwork](#grafiki--artwork)

## Zawartość repozytorium / Repository contents

| Katalog / Directory | Pliki / Files | Zawartość / Contents |
| --- | --- | --- |
| [games](games) | 14 | Aktualne wydania 14 gier / Current releases of 14 games |
| [collections](collections) | 2 | Pico Arcade 6 i Pico Arcade 4 / Combined game collections |
| [variants/portrait](variants/portrait) | 4 | Pionowe wersje Brick Game / Portrait editions |
| [archive](archive) | 17 | Wcześniejsze wydania Asteroids, Doom Pico i POLF3D / Earlier releases |
| [programs](programs) | 9 | Menedżery, edytor, kalkulatory i narzędzia / File managers, editor, calculators and tools |
| [docs](docs) | 11 | Oryginalne instrukcje z paczek projektu / Original package guides |
| [artwork](artwork) | 51 | Okładki, oryginały PNG i grafiki strony / Covers, PNG originals and site graphics |

**PL** Łącznie są tu 46 plików .BAS, w tym 37 źródeł gier, zestawów i wcześniejszych wydań oraz 9 programów użytkowych. Każdy plik .BAS jest samodzielnym programem. Instrukcje i opisy poniżej wskazują jego sterowanie, orientację LCD i powiązane materiały.

**EN** There are 46 .BAS files, comprising 37 game, collection and earlier-release sources plus 9 utilities. Each .BAS file is a standalone program. The descriptions below explain its controls, LCD orientation and related files.

## Instalacja / Setup

### Sprzęt i ekran / Hardware and display

**PL** Platformą projektu jest Waveshare RP2040-LCD-0.96 Rev 2.0 z wbudowanym ekranem ST7735S. Gry z games/ i collections/ oraz programy LCD korzystają z poziomego obrazu 160 × 80. Wersje z variants/portrait/ używają obrazu 80 × 160. Nagłówki gier opisują firmware odniesienia PicoMite 7.000057, a materiały strony zawierają również PicoMiteRP2040V7.00.00RC7.uf2.

**EN** The target board is the Waveshare RP2040-LCD-0.96 Rev 2.0 with its built-in ST7735S display. Games in games/ and collections/ and the LCD utilities use 160 × 80 landscape. Files in variants/portrait/ use 80 × 160 portrait. Game headers name PicoMite 7.000057 as their reference firmware, and the project site also supplies PicoMiteRP2040V7.00.00RC7.uf2.

| Sygnał / Signal | GPIO |
| --- | --- |
| LCD DC | GP8 |
| LCD CS | GP9 |
| LCD CLK | GP10 |
| LCD DIN | GP11 |
| LCD RST | GP12 |
| Podświetlenie / Backlight | GP25 |

**PL** Przed wymianą firmware zachowaj pliki .BAS i zapisy .SAV. Przytrzymaj BOOTSEL podczas podłączania USB, otwórz dysk RPI-RP2 i skopiuj właściwy plik UF2 PicoMite. Po ponownym uruchomieniu połącz się z portem szeregowym płytki.

**EN** Save your .BAS files and .SAV progress before replacing the firmware. Hold BOOTSEL while connecting USB, open the RPI-RP2 drive and copy the appropriate PicoMite UF2. After the board restarts, connect to its serial port.

**PL** Dla nowej konfiguracji LCD ustawiaj poniższe opcje pojedynczo. Po restarcie ponownie otwórz właściwy port COM i poczekaj na znak zachęty >. GP28 jest parametrem MISO w konfiguracji SPI projektu.

**EN** For a fresh LCD setup, enter the following options individually. Reopen the board’s COM port after a restart and wait for the > prompt. GP28 is the MISO parameter used in the project’s SPI configuration.

```basic
OPTION HEARTBEAT OFF
OPTION SYSTEM SPI GP10, GP11, GP28
OPTION LCDPANEL ST7735S, LANDSCAPE, GP8, GP12, GP9, GP25
```

**PL** Przed zmianą działającej konfiguracji zachowaj wynik OPTION LIST. Odtwórz parametr INVERT, jeżeli występował w ustawieniach płytki. Weryfikację obrazu wykonaj poleceniami poniżej. Dla poziomu wynik rozdzielczości wynosi 160 i 80.

**EN** Save the output of OPTION LIST before changing a working configuration. Retain INVERT when it was present in the board’s settings. Check the display using the commands below. A landscape configuration reports 160 and 80.

```basic
OPTION LIST
PRINT MM.HRES, MM.VRES
GUI TEST LCDPANEL
```

### Tera Term i przesyłanie plików / Terminal and file transfer

**PL** Zainstaluj Tera Term z oficjalnej strony projektu, wybierz połączenie Serial i port COM przypisany do płytki. Użyj ustawień 115200, 8 bitów danych, bez parzystości, 1 bit stopu i bez kontroli przepływu. Ustaw UTF-8 i wyłącz lokalne echo. Klawisze wysyłaj z aktywnego okna terminala.

**EN** Install Tera Term from its official project site, choose Serial and select the board’s COM port. Use 115200 baud, 8 data bits, no parity, 1 stop bit and no flow control. Select UTF-8 and turn local echo off. Keep the terminal window focused when sending keys.

[Tera Term](https://teratermproject.github.io/)

**PL** Pobierz plik .BAS z GitHuba przez Download raw file albo pobierz repozytorium przez Code → Download ZIP i rozpakuj archiwum. Przykład przesłania POKE do pamięci flash płytki.

**EN** Download a .BAS file using GitHub’s Download raw file action, or choose Code → Download ZIP and extract the repository. The following example transfers POKE to the board’s flash filesystem.

```basic
XMODEM RECEIVE "A:/POKE.BAS"
```

**PL** W Tera Term wybierz File → Transfer → XMODEM → Send, wskaż POKE.BAS i poczekaj na zakończenie transmisji. Następnie uruchom grę.

**EN** In Tera Term, choose File → Transfer → XMODEM → Send, select POKE.BAS and wait for the transfer to finish. Then start the game.

```basic
RUN "A:/POKE.BAS"
```

**PL** Dla innych gier i programów podstaw ich nazwę pliku. Aby wrócić do konsoli z działającego programu, użyj jego klawisza wyjścia lub Ctrl+C. Klawisz R w menu Pico Arcade pokazuje rekordy. Rekordy tych gier są przechowywane w pamięci bieżącego uruchomienia.

**EN** Substitute another filename to run a different game or utility. Return to the console using the program’s exit key or Ctrl+C. In Pico Arcade menus, R opens the records screen. These game records are held in memory for the current session.

<img src="artwork/site/tera-term-archive.jpg" alt="Archiwalne okno Tera Term / Archive Tera Term window" width="381">

**PL** Archiwalny zrzut przedstawia Tera Term 4.71 połączony z Maximite. Port COM własnej płytki wybierz z listy urządzeń systemu. W materiałach strony znajdują się także interpreter MMBasic.exe dla Windows oraz podręczniki języka i wersji DOS/Windows.

**EN** The archive screenshot shows Tera Term 4.71 connected to a Maximite. Select your own board’s COM port from the operating system’s device list. The project site also provides the Windows MMBasic.exe interpreter and the language and DOS/Windows manuals.

## Gry / Games

**PL** Każda pozycja poniżej prowadzi do kodu, okładki i pełnego oryginału grafiki, jeżeli ma on wersję PNG. Gry rysują ekran poleceniami MMBasic. Okładki są ilustracjami koncepcyjnymi projektu.

**EN** Each entry links to its source, cover and full original artwork when a PNG is available. Games draw their screens using MMBasic commands. Covers are concept illustrations for the project.

### POKE

<img src="artwork/POKE.webp" alt="POKE" width="420">

**PL** Eksploracja ośmiu map, drużyna trzech potworków, magazyn dziesięciu stworzeń, ewolucje, cykl dnia i nocy, sklepy, lecznice, dziesięć zadań i arena pięciu rund. Ognik, Wodnik i Listek są stworzeniami startowymi.

**EN** Explore eight maps with a three-creature team and storage for ten more. The game includes evolution, a day/night cycle, shops, healing stations, ten quests and a five-round arena. Ognik, Wodnik and Listek are the starter creatures.

| Sterowanie | Controls |
| --- | --- |
| `WASD` lub strzałki, `I` statystyki, `P` mikstura, `Z` zapis, `Q` wyjście. | `WASD` or arrows, `I` stats, `P` potion, `Z` save, `Q` quit. |

[Kod / Source](games/POKE.BAS) · [Oryginał PNG / Original PNG](artwork/originals/poke.png)

**PL** W walce wybierz 1 atak, 2 kulę, 3 ucieczkę, 4 zmianę potworka, 5 miksturę, 6 atak specjalny lub 7 superkulę. W menu początkowym 1 rozpoczyna nową grę, a 2 wczytuje postęp. Zapis trafia do poke3.sav w bieżącym katalogu. Program odczytuje również poke2.sav i poke.sav. Przed wyjściem klawiszem Q zapisz postęp klawiszem Z. Lecznica także zapisuje grę.

**EN** In battle, choose 1 attack, 2 orb, 3 escape, 4 switch creature, 5 potion, 6 special attack or 7 super orb. At the start, 1 begins a new game and 2 loads progress. Saves go to poke3.sav in the current directory. The program also loads poke2.sav and poke.sav. Save with Z before quitting with Q. Healing stations also save progress.

### POLF3D 1.3 PL

<img src="artwork/covers/polf3d.svg" alt="POLF3D 1.3 PL" width="420">

**PL** Siedem etapów, trzy bronie, finałowy dowódca, sekrety, zapasy i raport misji. Wersja 1.3 dodaje szybki obrót, wskazanie wyjścia i licznik przeciwników.

**EN** Seven stages, three weapons, a final commander, secrets, supplies and a mission report. Version 1.3 adds a quick turn, an exit guide and an enemy counter.

| Sterowanie | Controls |
| --- | --- |
| `W/S` ruch, `A/D` obrót, spacja strzał, `1–3` broń, `E` drzwi i sekrety, `R` obrót o 180°, `Q` mapa, `T` radar, `N` kierunek wyjścia, `C` celownik, `F` detale, `I` raport, `P` pauza, `M` menu, `X` wyjście. | `W/S` move, `A/D` turn, Space fire, `1–3` weapons, `E` doors and secrets, `R` 180° turn, `Q` map, `T` radar, `N` exit guide, `C` crosshair, `F` detail, `I` report, `P` pause, `M` menu, `X` quit. |

[Kod / Source](games/POLF3D_V1_3_PL.BAS) · [Okładka SVG / SVG cover](artwork/covers/polf3d.svg)

### Asteroids Pico 4.0

<img src="artwork/covers/asteroids.svg" alt="Asteroids Pico 4.0" width="420">

**PL** Strzelanka ze statkiem poruszającym się z bezwładnością. Rozbijaj asteroidy, unikaj UFO i zbieraj bonusy. Dostępne są trzy poziomy trudności oraz skok nadprzestrzenny.

**EN** Pilot a ship with inertia, break up asteroids, avoid UFOs and collect bonuses. There are three difficulty levels and a hyperspace jump.

| Sterowanie | Controls |
| --- | --- |
| `A/D` obrót, `W` ciąg, spacja strzał, `H` skok nadprzestrzenny, `P` pauza, `M` menu, `X` wyjście. W menu `W/S` wybór, Enter zatwierdzenie, `H` pomoc. | `A/D` turn, `W` thrust, Space fire, `H` hyperspace, `P` pause, `M` menu, `X` quit. In menus, `W/S` selects, Enter confirms and `H` opens help. |

[Kod / Source](games/ASTEROIDS_PICOMITE_V4.BAS) · [Okładka SVG / SVG cover](artwork/covers/asteroids.svg)

### Doom Pico 0.5 PL

<img src="artwork/covers/doom-pico.webp" alt="Doom Pico 0.5 PL" width="420">

**PL** Prototyp strzelanki pseudo-3D z pięcioma etapami, przeciwnikami, drzwiami, kluczami i zapasami. Wydanie 0.5 rozwija rysowanie ścian, reakcje na trafienia i animację broni.

**EN** A five-stage pseudo-3D shooter prototype with enemies, doors, keys and supplies. Release 0.5 develops wall detail, hit reactions and weapon animation.

| Sterowanie | Controls |
| --- | --- |
| `W/S` ruch, `A/D` obrót, spacja strzał, `1/2` broń, `E` drzwi, `Q` mapa, `F` detale, `P` pauza, `M` menu, `X` wyjście. `2` w menu pokazuje pomoc. | `W/S` move, `A/D` turn, Space fire, `1/2` weapons, `E` doors, `Q` map, `F` detail, `P` pause, `M` menu, `X` quit. Press `2` in the menu for help. |

[Kod / Source](games/DOOM_PICO_V0_5_PL.BAS) · [Oryginał PNG / Original PNG](artwork/originals/doom-pico.png)

### Pong

<img src="artwork/covers/pong.webp" alt="Pong" width="420">

**PL** Pojedynek z komputerem do siedmiu punktów. Miejsce odbicia od paletki wpływa na kierunek piłki. Wybierz jeden z trzech poziomów trudności.

**EN** Play the computer to seven points. The impact point on the paddle affects the ball’s direction. Choose from three difficulty levels.

| Sterowanie | Controls |
| --- | --- |
| `W/S` lub góra/dół porusza paletką. Spacja serwuje. | `W/S` or up/down moves the paddle. Space serves. |

[Kod / Source](games/PONG.BAS) · [Oryginał PNG / Original PNG](artwork/originals/pong.png)

### Snake

<img src="artwork/covers/snake.webp" alt="Snake" width="420">

**PL** Zbieraj jedzenie, wydłużaj węża i zdobywaj punkty. Tempo rośnie w trakcie gry. Ściany i własny ogon są przeszkodami.

**EN** Collect food, grow the snake and score points. The pace increases as you play. Avoid walls and your own tail.

| Sterowanie | Controls |
| --- | --- |
| `WASD` lub strzałki zmienia kierunek. Spacja rozpoczyna ruch w prawo. | `WASD` or arrows changes direction. Space starts movement to the right. |

[Kod / Source](games/SNAKE.BAS) · [Oryginał PNG / Original PNG](artwork/originals/snake.png)

### Space Invaders

<img src="artwork/covers/invaders.webp" alt="Space Invaders" width="420">

**PL** Broń dolnej części ekranu przed kolejnymi falami najeźdźców. Pociski uszkadzają osłony. Można przełączać automatyczny ogień.

**EN** Defend the bottom of the screen against waves of invaders. Shots damage the shields. Automatic fire can be toggled.

| Sterowanie | Controls |
| --- | --- |
| `A/D` lub lewo/prawo porusza statkiem, spacja strzela, `F` przełącza automatyczny ogień. | `A/D` or left/right moves the ship, Space fires and `F` toggles autofire. |

[Kod / Source](games/INVADERS.BAS) · [Oryginał PNG / Original PNG](artwork/originals/invaders.png)

### Mini Pac-Man

<img src="artwork/covers/pacman.webp" alt="Mini Pac-Man" width="420">

**PL** Zbieraj kropki w labiryncie i unikaj duchów. Duże kropki dają chwilową przewagę nad duchami. Tunel łączy boki planszy. Zebranie wszystkich kropek otwiera następny labirynt.

**EN** Collect dots in a maze and avoid ghosts. Power pellets give a temporary advantage over ghosts. A tunnel connects the sides of the board. Clear all dots to reach the next maze.

| Sterowanie | Controls |
| --- | --- |
| `WASD` lub strzałki steruje ruchem. | `WASD` or arrows moves the character. |

[Kod / Source](games/PACMAN.BAS) · [Oryginał PNG / Original PNG](artwork/originals/pacman.png)

### Tetris

<img src="artwork/covers/tetris.webp" alt="Tetris" width="420">

**PL** Układaj opadające klocki i zamykaj pełne linie. Gra pokazuje następny klocek i miejsce lądowania aktywnego klocka.

**EN** Arrange falling pieces to complete lines. The game shows the next piece and a landing guide for the active one.

| Sterowanie | Controls |
| --- | --- |
| `A/D` ruch, `W` obrót w prawo, `Z` obrót w lewo, `S` szybszy opad, spacja natychmiastowy zrzut. Dostępne są też strzałki. | `A/D` moves, `W` rotates clockwise, `Z` counterclockwise, `S` soft-drops and Space hard-drops. Arrow keys are also supported. |

[Kod / Source](games/TETRIS.BAS) · [Oryginał PNG / Original PNG](artwork/originals/tetris.png)

### Arkanoid

<img src="artwork/covers/arkanoid.webp" alt="Arkanoid" width="420">

**PL** Odbijaj piłkę i rozbijaj cegły w trzech powtarzających się układach. Cegła oznaczona białą kreską wymaga dwóch trafień.

**EN** Bounce the ball to clear bricks in three repeating layouts. A brick marked with a white line takes two hits.

| Sterowanie | Controls |
| --- | --- |
| `A/D` lub lewo/prawo porusza paletką. Spacja wypuszcza piłkę. | `A/D` or left/right moves the paddle. Space launches the ball. |

[Kod / Source](games/ARKANOID.BAS) · [Oryginał PNG / Original PNG](artwork/originals/arkanoid.png)

### Wyścigi / Racing

<img src="artwork/covers/racing.webp" alt="Wyścigi / Racing" width="420">

**PL** Omijaj ruch uliczny na trzech pasach i używaj krótkiego turbo. Gra ma trzy życia, a kolejne etapy zwiększają tempo. Ominięty samochód daje dziesięć punktów.

**EN** Dodge traffic in three lanes and use a short boost. There are three lives, and later stages increase the pace. Each passed car scores ten points.

| Sterowanie | Controls |
| --- | --- |
| `A/D` lub lewo/prawo zmienia pas. Spacja lub `W` włącza turbo. | `A/D` or left/right changes lanes. Space or `W` activates the boost. |

[Kod / Source](games/WYSCIGI.BAS) · [Oryginał PNG / Original PNG](artwork/originals/racing.png)

### Czołgi / Tanks

<img src="artwork/covers/tanks.webp" alt="Czołgi / Tanks" width="420">

**PL** Walcz na szerokiej arenie z kolejnymi falami czołgów. Ceglane osłony można przestrzelić. Przeciwnik daje sto punktów, a ukończenie fali dodatkowe pięćdziesiąt.

**EN** Fight waves of tanks in a wide arena with destructible brick cover. Each enemy scores one hundred points, and clearing a wave adds fifty more.

| Sterowanie | Controls |
| --- | --- |
| `WASD` lub strzałki kieruje czołgiem. Spacja strzela. | `WASD` or arrows drives the tank. Space fires. |

[Kod / Source](games/CZOLGI.BAS) · [Oryginał PNG / Original PNG](artwork/originals/tanks.png)

### Żaba / Frog

<img src="artwork/covers/frog.webp" alt="Żaba / Frog" width="420">

**PL** Przepraw się przez rzekę po ruchomych kładkach i zajmij trzy cele. Kładka przenosi stojącą na niej żabę. Woda i spłynięcie poza bok planszy kosztują życie.

**EN** Cross the river on moving platforms and reach three goals. A platform carries the frog standing on it. Water and drifting off the edge cost a life.

| Sterowanie | Controls |
| --- | --- |
| `WASD` lub strzałki wykonuje skok. | `WASD` or arrows jumps. |

[Kod / Source](games/ZABA.BAS) · [Oryginał PNG / Original PNG](artwork/originals/frog.png)

### Fill Shoot

<img src="artwork/covers/fill-shoot.webp" alt="Fill Shoot" width="420">

**PL** Strzelaj klockami w luki w opadającej konstrukcji. Pełny rząd znika i daje sto punktów. Wskaźnik OPAD pokazuje czas do kolejnego obniżenia konstrukcji.

**EN** Fire blocks into gaps in a descending structure. Completing a row clears it for one hundred points. The OPAD indicator counts down to the next descent.

| Sterowanie | Controls |
| --- | --- |
| `A/D` lub lewo/prawo przesuwa wyrzutnię. Spacja lub `W` strzela klockiem. | `A/D` or left/right moves the launcher. Space or `W` fires a block. |

[Kod / Source](games/FILL.BAS) · [Oryginał PNG / Original PNG](artwork/originals/fill-shoot.png)

**PL** Samodzielne wydania Pico Arcade mają menu obsługiwane klawiszami W/S lub strzałkami oraz Enter. Pozycja POZIOM zmienia trudność. R pokazuje rekordy, P otwiera pauzę, a M wraca z gry do menu. W edycji czterech gier działa także Esc. X w menu kończy program.

**EN** Standalone Pico Arcade releases use W/S or arrow keys and Enter in their menus. POZIOM changes difficulty, R shows records, P pauses and M returns from the game to its menu. The four-game edition also supports Esc. X in the menu exits the program.

## Zestawy i orientacja / Collections and orientation

### Pico Arcade 6

<img src="artwork/covers/arcade-six.webp" alt="Pico Arcade 6" width="420">

**PL** Pong, Snake, Space Invaders, Mini Pac-Man, Tetris i Arkanoid we wspólnym programie. Klawisze 1–6 wybierają grę. Każda gra ma własne menu, instrukcję, trzy poziomy trudności i rekordy bieżącej sesji.

**EN** Pong, Snake, Space Invaders, Mini Pac-Man, Tetris and Arkanoid in one program. Keys 1–6 select a game. Each game has its own menu, instructions, three difficulty levels and records for the current session.

[Kod / Source](collections/PICO6.BAS) · [Instrukcja / Guide](docs/Pico_Arcade_6_v1_0_PL/START_PL.txt) · [Oryginał PNG / Original PNG](artwork/originals/arcade-six.png)

### Pico Arcade 4

<img src="artwork/covers/arcade-four.webp" alt="Pico Arcade 4" width="420">

**PL** Wyścigi, Czołgi, Żaba i Fill Shoot w jednym programie na LCD 160 × 80. Zestaw korzysta z układu menu i sterowania znanego z Pico Arcade. Wersje samodzielne są w katalogu games/.

**EN** Racing, Tanks, Frog and Fill Shoot in one program for the 160 × 80 LCD. The collection uses the Pico Arcade menu and control layout. Standalone editions are in games/.

[Kod / Source](collections/ARCADE4.BAS) · [Instrukcja / Guide](docs/Pico_Arcade_4_Poziom_PL/START_PL.txt) · [Oryginał PNG / Original PNG](artwork/originals/arcade-four.png)

### Brick Game

<img src="artwork/covers/brick-game.webp" alt="Brick Game" width="420">

**PL** Cztery samodzielne gry w pionie 80 × 160. Każda ma menu, trzy poziomy trudności i własne rekordy. Pełne nazwy plików pokrywają się z wydaniami poziomymi, dlatego wybierz właściwy wariant przed wysłaniem na płytkę.

**EN** Four standalone games in 80 × 160 portrait, each with a menu, three difficulty levels and its own records. Filenames match the landscape releases, so select the intended edition before transferring it to the board.

[Kod / Source](variants/portrait) · [Instrukcja / Guide](docs/Brick_Game_RP2040_Pion_PL/START_PL.txt) · [Oryginał PNG / Original PNG](artwork/originals/brick-game.png)

| Wersja pionowa / Portrait file | Rozgrywka / Gameplay |
| --- | --- |
| [WYSCIGI.BAS](variants/portrait/WYSCIGI.BAS) | Trzy pasy i turbo / Three lanes and boost |
| [CZOLGI.BAS](variants/portrait/CZOLGI.BAS) | Czołgi i niszczalne osłony / Tanks and destructible cover |
| [ZABA.BAS](variants/portrait/ZABA.BAS) | Ruchome kładki i trzy cele / Moving platforms and three goals |
| [FILL.BAS](variants/portrait/FILL.BAS) | Wyrzutnia klocków i pełne rzędy / Block launcher and completed rows |

**PL** Przed obróceniem działającego LCD zachowaj OPTION LIST. Następnie wpisz polecenia poniżej pojedynczo i sprawdź wynik 80 i 160. Dla powrotu do poziomu odtwórz zapisaną linię OPTION LCDPANEL. Jeśli była używana opcja INVERT, uwzględnij ją w konfiguracji.

**EN** Save OPTION LIST before rotating a working LCD. Enter the following commands individually and check for a result of 80 and 160. Restore the saved OPTION LCDPANEL line to return to landscape. Include INVERT when it was part of the previous configuration.

```basic
OPTION LCDPANEL DISABLE
OPTION LCDPANEL ST7735S, PORTRAIT, GP8, GP12, GP9, GP25
PRINT MM.HRES, MM.VRES
```

## Programy / Programs

**PL** Dziewięć programów jest dostępnych w katalogu programs/. Przesyła się je przez XMODEM i uruchamia poleceniem RUN tak samo jak gry. Kalkulator tekstowy i FontFix korzystają z konsoli. Pozostałe programy prezentują interfejs lub wynik na LCD.

**EN** Nine utilities are available in programs/. Transfer them using XMODEM and start them with RUN in the same way as the games. The terminal calculator and FontFix use the console. The other programs show their interface or result on the LCD.

### Pico Pliki 1.1

<img src="artwork/covers/files.webp" alt="Pico Pliki 1.1" width="420">

**PL** Menedżer plików z ikonami, folderami, właściwościami i Koszem. Obsługuje pamięć A: i skonfigurowaną kartę SD jako B:. Pokazuje rozmiar i czas modyfikacji. Dla obiektów utworzonych w menedżerze zapisuje datę utworzenia przy ustawionym zegarze. Otwórz za pomocą przekazuje ścieżkę wybranego pliku do edytora lub innego programu BASIC.

**EN** A file manager with icons, folders, properties and a recycle bin. It supports flash drive A: and a configured SD card as B:. It shows size and modification time, and records creation time for objects created in the manager when the clock is set. Open with passes the selected file’s path to the editor or another BASIC program.

| Sterowanie | Controls |
| --- | --- |
| `F10`, Tab lub `M` menu, `F1` pomoc, `F2` nazwa, `F3` właściwości, `F4/K` Kosz, `F6/E` Otwórz za pomocą, Enter otwarcie, Backspace powrót, Del/`U` usunięcie, `R` przywrócenie, `1/2` dysk, `Q` wyjście. | `F10`, Tab or `M` menu, `F1` help, `F2` rename, `F3` properties, `F4/K` recycle bin, `F6/E` Open with, Enter open, Backspace back, Del/`U` delete, `R` restore, `1/2` drive, `Q` quit. |

[Kod / Source](programs/PLIKI.BAS) · [Oryginał PNG / Original PNG](artwork/originals/files.png)

### Pico Notatnik 1.2 / Notepad

<img src="artwork/covers/notepad.webp" alt="Pico Notatnik 1.2 / Notepad" width="420">

**PL** Edytor tekstu i kodu BASIC, który tworzy i odczytuje pliki TXT oraz BAS. Bufor ma 100 wierszy po maksymalnie 240 bajtów. Obsługuje odczyt zakończeń CRLF, LF i CR oraz BOM UTF-8. Gwiazdka przy nazwie wskazuje zmiany. Współpracuje z Pico Pliki i może być zapisany również pod nazwą EDIT.BAS.

**EN** A text and BASIC editor that creates and reads TXT and BAS files. Its buffer holds 100 lines of up to 240 bytes each. It reads CRLF, LF and CR line endings and UTF-8 BOM files. An asterisk by the name indicates changes. It integrates with Pico Pliki and can also be saved as EDIT.BAS.

| Sterowanie | Controls |
| --- | --- |
| `F1` zapis, `F2` otwarcie, `F3` wyjście, `F4` nowy plik, `F5` pomoc, `F6` Zapisz jako. Przy pierwszym zapisie i po F6 wybierz TXT lub BAS. | `F1` save, `F2` open, `F3` exit, `F4` new file, `F5` help, `F6` Save as. Choose TXT or BAS on first save and after F6. |

[Kod / Source](programs/NOTATNIK.BAS) · [Oryginał PNG / Original PNG](artwork/originals/notepad.png)

### FM 1.1 · Claude

<img src="artwork/covers/fm.webp" alt="FM 1.1 · Claude" width="420">

**PL** Menedżer w stylistyce wczesnego Windowsa. Ma siatkę ikon, właściwości, zmianę nazw, tworzenie folderów, Kosz z przywracaniem i trwałym usuwaniem oraz informacje o dysku i zegarze. Wydanie 1.1 używa czcionki 7 i dodaje wybór programu w Otwórz za pomocą.

**EN** A file manager inspired by early Windows, with an icon grid, properties, renaming, folder creation, a recycle bin with restore and permanent deletion, and disk and clock information. Release 1.1 uses font 7 and adds program selection in Open with.

| Sterowanie | Controls |
| --- | --- |
| `WASD` lub strzałki wybiera ikonę, Enter otwiera, `M` menu, `I` właściwości, `O` Otwórz za pomocą, `B` lub Backspace cofa, `H/0` otwiera główny folder A:. Menu pokazuje dostępne operacje. | `WASD` or arrows selects an icon, Enter opens, `M` opens the menu, `I` properties, `O` Open with, `B` or Backspace goes back and `H/0` opens the A: root. The menu lists available operations. |

[Kod / Source](programs/FM.BAS) · [Oryginał PNG / Original PNG](artwork/originals/fm.png)

### FM 1.0 · archiwum / archive

**PL** Wcześniejszy menedżer plików z czcionką 1. Zachowuje foldery, właściwości, zmianę nazw, Kosz, informacje o dysku i zegarze oraz uruchamianie plików BAS. Stanowi osobny punkt odniesienia dla rozwoju FM 1.1.

**EN** The earlier font-1 file manager, with folders, properties, renaming, a recycle bin, disk and clock information and BAS launching. It provides a separate reference point for the development of FM 1.1.

| Sterowanie | Controls |
| --- | --- |
| `WASD` lub strzałki wybiera ikonę, Enter otwiera, `M` pokazuje menu, `I` właściwości, `B` lub Backspace cofa. | `WASD` or arrows selects an icon, Enter opens, `M` shows the menu, `I` properties and `B` or Backspace goes back. |

[Kod / Source](programs/FM_ARCHIVE.BAS)

### FontFix · Claude

<img src="artwork/covers/fontfix.webp" alt="FontFix · Claude" width="420">

**PL** Narzędzie dostosowujące czcionkę w plikach BASIC. Po podaniu nazwy pliku z bieżącego katalogu i wyborze czcionki 7 lub 8 dodaje FONT na początku, jeśli potrzeba, oraz zamienia czcionkę 1 w rozpoznanych zapisach LT, CT, CM i RT. Wynik zapisuje jako f_ poprzedzające nazwę pliku.

**EN** A BASIC font-adjustment utility. Enter a filename from the current directory and select font 7 or 8. It adds FONT at the start when needed and replaces font 1 in recognized LT, CT, CM and RT text patterns. The output filename starts with f_.

| Sterowanie | Controls |
| --- | --- |
| Wpisz nazwę .BAS i numer czcionki w konsoli. Domyślny wybór to 7. | Enter the .BAS filename and font number in the console. The default is 7. |

[Kod / Source](programs/FONTFIX.BAS) · [Oryginał PNG / Original PNG](artwork/originals/fontfix.png)

### Kalkulator tekstowy 1.0 / Terminal calculator

<img src="artwork/covers/calculator-terminal.webp" alt="Kalkulator tekstowy 1.0 / Terminal calculator" width="420">

**PL** Cztery działania arytmetyczne obsługiwane w terminalu USB. Wybierasz działanie i podajesz dwie liczby. Wynik oraz komunikaty, w tym dzielenie przez zero, pojawiają się w konsoli.

**EN** Four arithmetic operations controlled through the USB terminal. Select an operation and enter two numbers. Results and messages, including division by zero, appear in the console.

| Sterowanie | Controls |
| --- | --- |
| `1` dodawanie, `2` odejmowanie, `3` mnożenie, `4` dzielenie, `0` wyjście. | `1` addition, `2` subtraction, `3` multiplication, `4` division, `0` exit. |

[Kod / Source](programs/KALKULATOR.BAS) · [Oryginał PNG / Original PNG](artwork/originals/calculator-terminal.png)

### Kalkulator LCD 1.1 / LCD calculator

<img src="artwork/covers/calculator-lcd.webp" alt="Kalkulator LCD 1.1 / LCD calculator" width="420">

**PL** Kalkulator czterech działań, w którym liczby i wybór operacji podaje się w terminalu, a ekran płytki pokazuje menu i wynik. Pozwala przećwiczyć współpracę INPUT z rysowaniem tekstu na LCD.

**EN** A four-operation calculator that takes numbers and operation choices in the terminal and displays the menu and result on the board’s screen. It demonstrates combining INPUT with LCD text drawing.

| Sterowanie | Controls |
| --- | --- |
| `1` dodawanie, `2` odejmowanie, `3` mnożenie, `4` dzielenie, `0` wyjście. Liczby wpisuj w terminalu. | `1` addition, `2` subtraction, `3` multiplication, `4` division, `0` exit. Enter numbers in the terminal. |

[Kod / Source](programs/KALKULATOR_LCD.BAS) · [Oryginał PNG / Original PNG](artwork/originals/calculator-lcd.png)

### Pico LCD Test

<img src="artwork/covers/lcd-test.webp" alt="Pico LCD Test" width="420">

**PL** Krótki test napisów, kolorów i linii na LCD 160 × 80. Rysuje przykładowy nagłówek PICO CALC i działanie 12 + 8 = 20. Przydaje się do sprawdzenia konfiguracji wyświetlacza przed uruchomieniem większych programów.

**EN** A short text, colour and line test for the 160 × 80 LCD. It draws a PICO CALC heading and the example 12 + 8 = 20. Use it to check the display configuration before running larger programs.

| Sterowanie | Controls |
| --- | --- |
| Uruchom przez RUN. Program rysuje statyczny ekran i kończy działanie. | Start with RUN. The program draws a static screen and finishes. |

[Kod / Source](programs/LCD_TEST.BAS) · [Oryginał PNG / Original PNG](artwork/originals/lcd-test.png)

### Hello, World!

<img src="artwork/covers/hello.webp" alt="Hello, World!" width="420">

**PL** Minimalny przykład z czyszczeniem ekranu, czcionką 7 i białym napisem Hello, World! na środku LCD. Może służyć jako pierwszy program wpisany w Notatniku.

**EN** A minimal example that clears the display and draws a centred white Hello, World! message using font 7. It can be the first program typed in Notepad.

| Sterowanie | Controls |
| --- | --- |
| Uruchom przez RUN. Napis pojawi się na środku LCD. | Start with RUN. The message appears in the centre of the LCD. |

[Kod / Source](programs/HELLO.BAS) · [Oryginał PNG / Original PNG](artwork/originals/hello.png)

**PL** Aby otwierać TXT i BAS z Pico Pliki, prześlij na płytkę zarówno PLIKI.BAS, jak i NOTATNIK.BAS. Edytor przyjmuje ścieżkę wskazanego pliku przez MM.CMDLINE$, a F3 pozwala wrócić do menedżera. Dla układu korzystającego z nazwy EDIT.BAS użyj tej nazwy przy przesyłaniu edytora.

**EN** To open TXT and BAS files from Pico Pliki, transfer both PLIKI.BAS and NOTATNIK.BAS to the board. The editor receives the selected path through MM.CMDLINE$, and F3 returns to the manager. For a setup using the EDIT.BAS name, use that name when transferring the editor.

## Wersje archiwalne / Earlier releases

**PL** W katalogu archive/ znajduje się 17 odrębnych wersji źródeł. Najnowsze wydania rodzin gier opisano w sekcji Gry. Poniższe pliki pozwalają prześledzić rozwój funkcji i poprawek.

**EN** The archive/ directory contains 17 distinct earlier source releases. Current releases are described in Games. These files show the development of features and fixes.

| Plik / File | Opis / Description |
| --- | --- |
| [ASTEROIDS_PICOMITE.BAS](archive/ASTEROIDS_PICOMITE.BAS) | v1.0, początkowy wariant strzelanki ze statkiem i asteroidami / initial ship-and-asteroids shooter. |
| [ASTEROIDS_PICOMITE_V1_CIRCLE_FIX.BAS](archive/ASTEROIDS_PICOMITE_V1_CIRCLE_FIX.BAS) | v1.0 z poprawionymi argumentami CIRCLE dla asteroid i pocisków / fixes CIRCLE arguments for rocks and shots. |
| [ASTEROIDS_PICOMITE_V2.BAS](archive/ASTEROIDS_PICOMITE_V2.BAS) | Wydanie z buforowaniem obrazu i FRAMEBUFFER CREATE / buffered graphics using FRAMEBUFFER CREATE. |
| [ASTEROIDS_PICOMITE_V3.BAS](archive/ASTEROIDS_PICOMITE_V3.BAS) | Rozbudowane menu, pomoc, trudność i buforowana grafika / expanded menu, help, difficulty and buffered graphics. |
| [ASTEROIDS_PICOMITE_V3_1_SAFE.BAS](archive/ASTEROIDS_PICOMITE_V3_1_SAFE.BAS) | Zmniejszone limity aktywnych obiektów i wielkości fal / reduced active-object and wave limits. |
| [ASTEROIDS_PICOMITE_V3_2_FIX.BAS](archive/ASTEROIDS_PICOMITE_V3_2_FIX.BAS) | Poprawki CIRCLE dla rysowania asteroid i ognia UFO / CIRCLE fixes for asteroid drawing and UFO shots. |
| [DOOM_PICO_V0_1.BAS](archive/DOOM_PICO_V0_1.BAS) | Początkowy prototyp FPS pseudo-3D / initial pseudo-3D FPS prototype. |
| [DOOM_PICO_V0_2.BAS](archive/DOOM_PICO_V0_2.BAS) | Rozwinięcie prototypu z ekwipunkiem, zasobami i drzwiami / develops inventory, supplies and doors. |
| [DOOM_PICO_V0_2_COMPAT.BAS](archive/DOOM_PICO_V0_2_COMPAT.BAS) | Wariant z prostymi warunkami zamiast części MIN/MAX i składaniem tekstu zamiast przypisania MID$ / compatibility variant using explicit bounds and string reconstruction. |
| [DOOM_PICO_V0_3_PL.BAS](archive/DOOM_PICO_V0_3_PL.BAS) | Polskie menu i komunikaty na LCD / Polish menus and LCD messages. |
| [DOOM_PICO_V0_4_PL.BAS](archive/DOOM_PICO_V0_4_PL.BAS) | Czwarty etap i wybór normalnej lub trudnej rozgrywki / adds a fourth stage and normal or hard difficulty. |
| [POLF3D_V0_6_PL.BAS](archive/POLF3D_V0_6_PL.BAS) | Początek rodziny POLF3D, sześć etapów, sekrety i skarby / first POLF3D release with six stages, secrets and treasure. |
| [POLF3D_V0_8_PL.BAS](archive/POLF3D_V0_8_PL.BAS) | Radar, przełączany celownik i bonus za etap / radar, toggleable crosshair and a stage bonus. |
| [POLF3D_V0_9_PL.BAS](archive/POLF3D_V0_9_PL.BAS) | Wyszukiwanie i osiąganie wyjścia po pokonaniu przeciwników / adds finding and reaching an exit after defeating enemies. |
| [POLF3D_V1_0_PL.BAS](archive/POLF3D_V1_0_PL.BAS) | Karabin jako trzecia broń, osobna amunicja i znaczniki trafienia / rifle as a third weapon, separate ammunition and hit markers. |
| [POLF3D_V1_1_PL.BAS](archive/POLF3D_V1_1_PL.BAS) | Siódmy poziom BASTION, dowódca i raport misji / seventh BASTION stage, a commander and mission report. |
| [POLF3D_V1_2_PL.BAS](archive/POLF3D_V1_2_PL.BAS) | Wzory ścian, sylwetki przeciwników, pasek zdrowia i logo / wall patterns, enemy silhouettes, a health bar and logo. |

## Dokumentacja / Documentation

| Instrukcja / Guide | Zakres / Scope |
| --- | --- |
| [Brick_Game_RP2040_Pion_PL](docs/Brick_Game_RP2040_Pion_PL/START_PL.txt) | Brick Game RP2040 Pion PL · pionowy LCD i cztery gry / portrait LCD and four games |
| [POLF3D_V0_6_PL](docs/POLF3D_V0_6_PL/POLF3D_INSTRUKCJA.txt) | POLF3D V0 6 PL · nowości, sterowanie i uruchamianie / changes, controls and running |
| [POLF3D_V0_8_PL](docs/POLF3D_V0_8_PL/POLF3D_V0_8_INSTRUKCJA.txt) | POLF3D V0 8 PL · nowości, sterowanie i uruchamianie / changes, controls and running |
| [POLF3D_V0_9_PL](docs/POLF3D_V0_9_PL/POLF3D_V0_9_INSTRUKCJA.txt) | POLF3D V0 9 PL · nowości, sterowanie i uruchamianie / changes, controls and running |
| [POLF3D_V1_0_PL](docs/POLF3D_V1_0_PL/POLF3D_V1_0_INSTRUKCJA.txt) | POLF3D V1 0 PL · nowości, sterowanie i uruchamianie / changes, controls and running |
| [POLF3D_V1_1_PL](docs/POLF3D_V1_1_PL/POLF3D_V1_1_INSTRUKCJA.txt) | POLF3D V1 1 PL · nowości, sterowanie i uruchamianie / changes, controls and running |
| [POLF3D_V1_2_PL](docs/POLF3D_V1_2_PL/POLF3D_V1_2_INSTRUKCJA.txt) | POLF3D V1 2 PL · nowości, sterowanie i uruchamianie / changes, controls and running |
| [POLF3D_V1_3_PL](docs/POLF3D_V1_3_PL/POLF3D_V1_3_INSTRUKCJA.txt) | POLF3D V1 3 PL · nowości, sterowanie i uruchamianie / changes, controls and running |
| [Pico_Arcade_4_Poziom_PL](docs/Pico_Arcade_4_Poziom_PL/START_PL.txt) | Pico Arcade 4 Poziom PL · instalacja, menu i sterowanie / installation, menus and controls |
| [Pico_Arcade_6_Osobne_Gry_PL](docs/Pico_Arcade_6_Osobne_Gry_PL/START_PL.txt) | Pico Arcade 6 Osobne Gry PL · sześć samodzielnych gier / six standalone games |
| [Pico_Arcade_6_v1_0_PL](docs/Pico_Arcade_6_v1_0_PL/START_PL.txt) | Pico Arcade 6 v1 0 PL · instalacja, menu i sterowanie / installation, menus and controls |

## Grafiki / Artwork

**PL** Katalog artwork/ zawiera 51 plików graficznych. Oryginały 23 wygenerowanych okładek PNG mają rozdzielczość 1774 × 887. Ich podglądy WebP mają 512 × 256. Dwie kolejne okładki gier są zapisane jako SVG. Dodatkowe trzy grafiki służą do prezentacji urządzenia, marki i terminala.

**EN** The artwork/ directory contains 51 graphics. The 23 generated PNG cover originals are 1774 × 887, with 512 × 256 WebP previews. Two further game covers are SVG files. Three additional graphics illustrate the device, project identity and terminal.

**PL** Okładki w podglądach powyżej są powiązane z kodami odpowiednich gier i programów. Tabela pozwala otworzyć pełne PNG oraz wersję używaną na stronie. POKE zachowuje ścieżkę artwork/POKE.webp.

**EN** The covers above are associated with their respective games and programs. The table links each full PNG to the version used on the site. POKE keeps its artwork/POKE.webp path.

| Materiał / Subject | Wersja strony / Site cover | Oryginał / Original |
| --- | --- | --- |
| Pikselowa parada retro arcade | [WebP](artwork/covers/arcade-four.webp) | [PNG 1774 × 887](artwork/originals/arcade-four.png) |
| Pikselowa kolekcja sześciu retro gier | [WebP](artwork/covers/arcade-six.webp) | [PNG 1774 × 887](artwork/originals/arcade-six.png) |
| Pikselowy arkanoid z neonowymi klockami | [WebP](artwork/covers/arkanoid.webp) | [PNG 1774 × 887](artwork/originals/arkanoid.png) |
| Retro konsola z opadającymi blokami | [WebP](artwork/covers/brick-game.webp) | [PNG 1774 × 887](artwork/originals/brick-game.png) |
| Pikselowe równanie z liczbą 42 | [WebP](artwork/covers/calculator-lcd.webp) | [PNG 1774 × 887](artwork/originals/calculator-lcd.png) |
| Zielony kalkulator retro w pikselach | [WebP](artwork/covers/calculator-terminal.webp) | [PNG 1774 × 887](artwork/originals/calculator-terminal.png) |
| Retro tunel z żelazną bramą | [WebP](artwork/covers/doom-pico.webp) | [PNG 1774 × 887](artwork/originals/doom-pico.png) |
| Retro pikselowy menedżer plików | [WebP](artwork/covers/files.webp) | [PNG 1774 × 887](artwork/originals/files.png) |
| Pixelowa strzelanka do kolorowych bloków | [WebP](artwork/covers/fill-shoot.webp) | [PNG 1774 × 887](artwork/originals/fill-shoot.png) |
| Retro menedżer plików w pikselach | [WebP](artwork/covers/fm.webp) | [PNG 1774 × 887](artwork/originals/fm.png) |
| Pikselowa transformacja litery A | [WebP](artwork/covers/fontfix.webp) | [PNG 1774 × 887](artwork/originals/fontfix.png) |
| Pixelowa żabka na rzecznej przeprawie | [WebP](artwork/covers/frog.webp) | [PNG 1774 × 887](artwork/originals/frog.png) |
| Miętowy kursor na retro ekranie | [WebP](artwork/covers/hello.webp) | [PNG 1774 × 887](artwork/originals/hello.png) |
| Kosmiczna obrona przed fioletowymi najeźdźcami | [WebP](artwork/covers/invaders.webp) | [PNG 1774 × 887](artwork/originals/invaders.png) |
| Pikselowa plansza testowa RGB | [WebP](artwork/covers/lcd-test.webp) | [PNG 1774 × 887](artwork/originals/lcd-test.png) |
| Retro edytor z limonkowym kursorem | [WebP](artwork/covers/notepad.webp) | [PNG 1774 × 887](artwork/originals/notepad.png) |
| Indygo labirynt, złoty klin i dwa duchy | [WebP](artwork/covers/pacman.webp) | [PNG 1774 × 887](artwork/originals/pacman.png) |
| Pixelowa wyprawa: Ognik, Wodnik i Listek | [WebP](artwork/POKE.webp) | [PNG 1774 × 887](artwork/originals/poke.png) |
| Pong na zielonym ekranie CRT | [WebP](artwork/covers/pong.webp) | [PNG 1774 × 887](artwork/originals/pong.png) |
| Pikselowy wyścig przez trzy pasy | [WebP](artwork/covers/racing.webp) | [PNG 1774 × 887](artwork/originals/racing.png) |
| Zielony wąż na turkusowej siatce | [WebP](artwork/covers/snake.webp) | [PNG 1774 × 887](artwork/originals/snake.png) |
| Pikselowa potyczka czołgów | [WebP](artwork/covers/tanks.webp) | [PNG 1774 × 887](artwork/originals/tanks.png) |
| Turkusowy klocek nad kolorową wieżą | [WebP](artwork/covers/tetris.webp) | [PNG 1774 × 887](artwork/originals/tetris.png) |

| Pozostały plik / Other file | Zastosowanie / Use |
| --- | --- |
| [polf3d.svg](artwork/covers/polf3d.svg) | Wektorowa ilustracja korytarza POLF3D / vector POLF3D corridor cover |
| [asteroids.svg](artwork/covers/asteroids.svg) | Wektorowa scena statku wśród asteroid / vector ship-and-asteroids cover |
| [favicon.svg](artwork/site/favicon.svg) | Ikona projektu PIC_ARC.rp2040 / project icon |
| [waveshare-board.webp](artwork/site/waveshare-board.webp) | Stylizowana płytka z Asteroids na LCD, użyta w nagłówku strony / stylized board with Asteroids, used in the site hero |
| [tera-term-archive.jpg](artwork/site/tera-term-archive.jpg) | Archiwalne okno terminala z materiałów MMBasic / archival terminal window from the MMBasic materials |

## Rozwój projektu / Development

**PL** Projekt jest przeznaczony dla hobbystów uczących się BASIC-a i tworzących małe gry oraz narzędzia. Kod można rozwijać przy pomocy modeli GPT w ChatGPT i Claude. W opisie zadania podaj płytkę, wersję PicoMite, rozdzielczość, orientację ekranu i klawisze. Zmieniaj jedną mechanikę na raz i sprawdzaj wynik na własnej płytce. Przy błędzie dołącz numer linii i dokładny komunikat z konsoli.

**EN** The project is for hobbyists learning BASIC and building small games and utilities. GPT models in ChatGPT and Claude can assist with development. Include the board, PicoMite version, resolution, orientation and controls in the task. Change one mechanic at a time and check the result on your board. For an error, provide its line number and exact console message.

[ChatGPT / GPT](https://chatgpt.com/) · [Claude](https://claude.ai/)

## Materiały zewnętrzne / External resources

- [Waveshare RP2040-LCD-0.96 · dokumentacja urządzenia / board documentation](https://www.waveshare.com/wiki/RP2040-LCD-0.96)
- [MMBasic · język / language](https://mmbasic.com)
- [PicoMite · firmware i dokumentacja / firmware and documentation](https://geoffg.net/picomite.html)
- [PicoMite · wydania / releases](https://github.com/UKTailwind/PicoMite/releases)
- [Tera Term · oficjalna strona / official site](https://teratermproject.github.io/)
- [Strona projektu · firmware, podręczniki i pobieranie / firmware, manuals and downloads](https://pico-arcade-096.magneticchalet1.chatgpt.site/#downloads)
