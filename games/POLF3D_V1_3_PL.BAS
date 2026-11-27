' POLF3D v1.3 PL - nawigacja, grafika, szybki obrot
' Waveshare RP2040-LCD-0.96 Rev 2.0
' PicoMite MMBasic 7.000057 - LCD 160 x 80
' Wymaga skonfigurowanego LCD i terminala USB
' Napisy LCD bez polskich znakow z uwagi na czcionke PicoMite
' Rendering: synchronous FRAMEBUFFER COPY F,N
' Autorski projekt retro FPS: bez zasobow Wolfenstein 3D
'
OPTION EXPLICIT
OPTION BASE 1

CONST SW = 160
CONST SH = 80
CONST VH = 64
CONST PI2 = 6.283185307
CONST FOV = 1.05
CONST RAYS = 32
CONST STEP3D = 0.25
CONST FAR3D = 12

DIM maze$(12)
DIM dist(32) AS FLOAT
DIM px AS FLOAT, py AS FLOAT, pa AS FLOAT
DIM nx AS FLOAT, ny AS FLOAT
DIM ang AS FLOAT, dx AS FLOAT, dy AS FLOAT
DIM rx AS FLOAT, ry AS FLOAT, dd AS FLOAT
DIM correctD AS FLOAT, wallH AS INTEGER
DIM wallTop AS INTEGER, wallBottom AS INTEGER
DIM i AS INTEGER, j AS INTEGER, x AS INTEGER
DIM c AS INTEGER, quit AS INTEGER, playing AS INTEGER
DIM lives AS INTEGER, ammo AS INTEGER, score AS INTEGER
DIM rifleAmmo AS INTEGER, hitMarker AS INTEGER
DIM kills AS INTEGER, shotFlash AS INTEGER, invuln AS INTEGER
DIM enemyX(3) AS FLOAT, enemyY(3) AS FLOAT
DIM enemyAlive(3) AS INTEGER
DIM ex AS FLOAT, ey AS FLOAT, front AS FLOAT, side AS FLOAT
DIM screenX AS INTEGER, enemyH AS INTEGER, enemyW AS INTEGER
DIM enemyD AS FLOAT, k$ AS STRING, gameState AS INTEGER
DIM hit AS INTEGER, aim AS FLOAT, best AS FLOAT, target AS INTEGER
DIM wallC AS INTEGER, clock AS INTEGER
DIM frameNum AS INTEGER
DIM level AS INTEGER, hp AS INTEGER, armor AS INTEGER
DIM keys AS INTEGER, weapon AS INTEGER, shells AS INTEGER
DIM pickupX(10) AS FLOAT, pickupY(10) AS FLOAT
DIM pickupKind(10) AS INTEGER, pickupOn(10) AS INTEGER
DIM pickupD AS FLOAT, pickupSX AS INTEGER, pickupH AS INTEGER
DIM wallType AS INTEGER, wallShade AS INTEGER
DIM prevKey$ AS STRING, savedTime AS INTEGER
DIM enemyHP(3) AS INTEGER, totalKills AS INTEGER
DIM msg$ AS STRING, msgTimer AS INTEGER
DIM mapLevel AS INTEGER
DIM difficulty AS INTEGER, damage AS INTEGER
DIM enemyColour AS INTEGER, enemyEye AS INTEGER
DIM blink AS INTEGER, showHelp AS INTEGER
DIM enemyType(3) AS INTEGER, enemyHit(3) AS INTEGER
DIM highScore AS INTEGER, detailMode AS INTEGER
DIM gunKick AS INTEGER, cooldown AS INTEGER
DIM offsetGun AS INTEGER, tileColour AS INTEGER
DIM secrets AS INTEGER
DIM radarMode AS INTEGER, crossMode AS INTEGER
DIM exitX AS FLOAT, exitY AS FLOAT
DIM exitD AS FLOAT, exitSX AS INTEGER, exitH AS INTEGER
DIM exitFront AS FLOAT, exitSide AS FLOAT
DIM exitReady AS INTEGER, exitAnnounced AS INTEGER
DIM bossMessage AS INTEGER, missionShots AS INTEGER
DIM missionHits AS INTEGER, missionSteps AS INTEGER
DIM texY AS INTEGER, texX AS INTEGER, hpBar AS INTEGER
DIM enemyTop AS INTEGER, enemyLeft AS INTEGER
DIM damageFlash AS INTEGER, navMode AS INTEGER
DIM navX AS FLOAT, navY AS FLOAT
DIM navFront AS FLOAT, navSide AS FLOAT

maze$(1)  = "111111111111"
maze$(2)  = "100000000001"
maze$(3)  = "101100010001"
maze$(4)  = "100000010001"
maze$(5)  = "100011000001"
maze$(6)  = "100000000101"
maze$(7)  = "101000100001"
maze$(8)  = "100000000001"
maze$(9)  = "100010001001"
maze$(10) = "100000000001"
maze$(11) = "100000000001"
maze$(12) = "111111111111"

FRAMEBUFFER CREATE
FRAMEBUFFER WRITE F
gameState = 0
quit = 0
difficulty = 1
detailMode = 1
highScore = 0
radarMode = 0
crossMode = 1
navMode = 1

DO WHILE quit = 0
  IF gameState = 0 THEN
    CLS RGB(BLACK)
    LINE 14, 4, 145, 4, 1, RGB(BLUE)
    LINE 14, 24, 145, 24, 1, RGB(BLUE)
    LINE 14, 4, 14, 24, 1, RGB(BLUE)
    LINE 145, 4, 145, 24, 1, RGB(BLUE)
    LINE 18, 8, 141, 8, 1, RGB(40,40,120)
    LINE 18, 20, 141, 20, 1, RGB(40,40,120)
    TEXT 35, 7, "POLF3D",,,,RGB(20,60,160)
    TEXT 34, 6, "POLF3D",,,,RGB(255,255,255)
    TEXT 33, 5, "POLF3D",,,,RGB(YELLOW)
    LINE 9, 29, 150, 29, 1, RGB(BLUE)
    LINE 6, 13, 12, 13, 1, RGB(YELLOW)
    LINE 147, 13, 153, 13, 1, RGB(YELLOW)
    TEXT 9, 32, "1 GRAJ  2 POMOC",,,,RGB(GREEN)
    IF difficulty = 1 THEN
      TEXT 9, 46, "3 TRUD: NORMAL",,,,RGB(YELLOW)
    ELSE
      TEXT 9, 46, "3 TRUD: TRUDNA",,,,RGB(RED)
    ENDIF
    TEXT 9, 60, "0 WYJSCIE",,,,RGB(WHITE)
    IF highScore > 0 THEN TEXT 90,60,"R:"+STR$(highScore),,,,RGB(YELLOW)
    FRAMEBUFFER COPY F,N
    DO
      k$ = UCASE$(INKEY$)
      IF k$ = "1" THEN
        InitGame
        gameState = 1
        EXIT DO
      ENDIF
      IF k$ = "2" THEN
        gameState = 2
        EXIT DO
      ENDIF
      IF k$ = "3" THEN
        difficulty = 3 - difficulty
        EXIT DO
      ENDIF
      IF k$ = "0" OR k$ = "X" THEN
        quit = 1
        EXIT DO
      ENDIF
      PAUSE 25
    LOOP
  ENDIF

  IF gameState = 2 THEN
    CLS RGB(BLACK)
    TEXT 4, 2, "POLF3D - POMOC",,,,RGB(CYAN)
    TEXT 4, 16, "A/D OBROT W/S RUCH",,,,RGB(WHITE)
    TEXT 4, 28, "SPACJA STRZAL  1/2/3 BRON",,,,RGB(WHITE)
    TEXT 4, 40, "P PAUZA Q MAPA T RADAR",,,,RGB(WHITE)
    TEXT 4, 52, "E DRZWI R OBROT N CEL",,,,RGB(WHITE)
    TEXT 4, 65, "I RAPORT F DETAL C CEL",,,,RGB(GREEN)
    FRAMEBUFFER COPY F,N
    DO
      k$ = INKEY$
      IF k$ <> "" THEN EXIT DO
      PAUSE 25
    LOOP
    gameState = 0
  ENDIF

  IF gameState = 1 THEN
    clock = TIMER
    DO WHILE gameState = 1
      k$ = UCASE$(INKEY$)
      IF k$ = "A" THEN pa = pa - 0.18
      IF k$ = "D" THEN pa = pa + 0.18
      IF k$ = "R" THEN pa = pa + 3.141592654
      IF pa < 0 THEN pa = pa + PI2
      IF pa >= PI2 THEN pa = pa - PI2

      IF k$ = "W" OR k$ = "S" THEN
        nx = px + COS(pa) * 0.25
        ny = py + SIN(pa) * 0.25
        IF k$ = "S" THEN
          nx = px - COS(pa) * 0.20
          ny = py - SIN(pa) * 0.20
        ENDIF
        IF IsWall(nx,py) = 0 THEN px = nx
        IF IsWall(px,ny) = 0 THEN py = ny
        missionSteps = missionSteps + 1
      ENDIF

      IF k$ = "1" THEN weapon = 1
      IF k$ = "2" AND shells > 0 THEN weapon = 2
      IF k$ = "3" AND rifleAmmo > 0 THEN weapon = 3
      IF k$ = "E" THEN OpenDoor
      IF k$ = "I" THEN ShowStats
      IF k$ = "F" THEN detailMode = 1 - detailMode
      IF k$ = "T" THEN radarMode = 1 - radarMode
      IF k$ = "C" THEN crossMode = 1 - crossMode
      IF k$ = "N" THEN navMode = 1 - navMode
      IF k$ = " " AND cooldown = 0 THEN
        IF weapon = 1 AND ammo > 0 THEN
          ammo = ammo - 1
          shotFlash = 3
          gunKick = 3
          cooldown = 2
          missionShots = missionShots + 1
          Shoot
        ELSEIF weapon = 2 AND shells > 0 THEN
          shells = shells - 1
          shotFlash = 4
          gunKick = 4
          cooldown = 5
          missionShots = missionShots + 1
          Shoot
        ELSEIF weapon = 3 AND rifleAmmo > 0 THEN
          rifleAmmo = rifleAmmo - 1
          shotFlash = 2
          gunKick = 1
          cooldown = 1
          missionShots = missionShots + 1
          Shoot
        ELSE
          msg$ = "BRAK AMUNICJI"
          msgTimer = 15
        ENDIF
      ENDIF
      IF k$ = "P" THEN
        PauseGame
      ENDIF
      IF k$ = "Q" THEN
        ShowMap
      ENDIF
      IF k$ = "M" THEN
        gameState = 0
        EXIT DO
      ENDIF
      IF k$ = "X" THEN
        quit = 1
        gameState = 0
        EXIT DO
      ENDIF

      IF gameState <> 1 THEN EXIT DO
      frameNum = frameNum + 1
      IF frameNum MOD 8 = 0 THEN UpdateEnemies
      CheckPickups
      RenderGame
      IF shotFlash > 0 THEN shotFlash = shotFlash - 1
      IF invuln > 0 THEN invuln = invuln - 1
      IF cooldown > 0 THEN cooldown = cooldown - 1
      IF gunKick > 0 THEN gunKick = gunKick - 1
      IF hitMarker > 0 THEN hitMarker = hitMarker - 1
      IF damageFlash > 0 THEN damageFlash = damageFlash - 1
      FOR j = 1 TO 3
        IF enemyHit(j) > 0 THEN enemyHit(j) = enemyHit(j) - 1
      NEXT j
      IF msgTimer > 0 THEN msgTimer = msgTimer - 1
      IF gameState <> 1 THEN EXIT DO

      ' Po wyeliminowaniu wrogow odnajdz wyjscie z etapu
      IF kills = totalKills THEN
        exitReady = 1
        IF exitAnnounced = 0 THEN
          msg$ = "ZNAJDZ WYJSCIE"
          msgTimer = 35
          exitAnnounced = 1
        ENDIF
      ENDIF
      IF exitReady = 1 THEN
        IF (px-exitX)^2 + (py-exitY)^2 < 0.35 THEN
          IF level < 7 THEN
            CLS RGB(BLACK)
            TEXT 15, 12, "ETAP " + STR$(level) + " OK",,,,RGB(GREEN)
            TEXT 13, 38, "DOWOLNY KLAWISZ",,,,RGB(CYAN)
            FRAMEBUFFER COPY F,N
            WaitKey
            score = score + 100 * level
            level = level + 1
            InitLevel
            clock = TIMER
          ELSE
            CLS RGB(BLACK)
            score = score + 1000
            TEXT 14, 10, "ZWYCIESTWO!",,,,RGB(GREEN)
            TEXT 12, 30, "PUNKTY:" + STR$(score),,,,RGB(WHITE)
            TEXT 12, 55, "DOWOLNY KLAWISZ",,,,RGB(CYAN)
            FRAMEBUFFER COPY F,N
            WaitKey
            IF score > highScore THEN highScore = score
            gameState = 0
            EXIT DO
          ENDIF
        ENDIF
      ENDIF
      IF hp <= 0 THEN
        CLS RGB(BLACK)
        TEXT 30, 9, "KONIEC GRY",,,,RGB(RED)
        TEXT 12, 29, "PUNKTY:" + STR$(score),,,,RGB(WHITE)
        TEXT 12, 55, "DOWOLNY KLAWISZ",,,,RGB(CYAN)
        FRAMEBUFFER COPY F,N
        WaitKey
        IF score > highScore THEN highScore = score
        gameState = 0
        EXIT DO
      ENDIF
      ' Limit frame rate without increasing display traffic
      IF TIMER - clock < 100 THEN PAUSE 100 - (TIMER - clock)
      clock = TIMER
    LOOP
  ENDIF
LOOP

FRAMEBUFFER WRITE N
FRAMEBUFFER CLOSE
CLS RGB(BLACK)
PRINT "POLF3D: zakonczono gre"
END

SUB InitGame
  px = 1.5
  py = 1.5
  pa = 0.0
  level = 1
  hp = 100
  armor = 0
  ammo = 30
  shells = 8
  rifleAmmo = 30
  hitMarker = 0
  damageFlash = 0
  weapon = 1
  score = 0
  secrets = 0
  invuln = 0
  shotFlash = 0
  gunKick = 0
  cooldown = 0
  frameNum = 0
  missionShots = 0
  missionHits = 0
  missionSteps = 0
  InitLevel
  msg$ = ""
  msgTimer = 0
END SUB

SUB InitLevel
  IF level = 1 THEN
    maze$(1)  = "111111111111"
    maze$(2)  = "100000000001"
    maze$(3)  = "101100010001"
    maze$(4)  = "100000010001"
    maze$(5)  = "100011000001"
    maze$(6)  = "100000000101"
    maze$(7)  = "101000100001"
    maze$(8)  = "100000000001"
    maze$(9)  = "100010001001"
    maze$(10) = "100000000001"
    maze$(11) = "100000000001"
    maze$(12) = "111111111111"
    enemyX(1) = 5.5: enemyY(1) = 2.5
    enemyX(2) = 8.5: enemyY(2) = 5.5
    enemyX(3) = 7.5: enemyY(3) = 9.5
    pickupX(1) = 3.5: pickupY(1) = 1.5: pickupKind(1) = 1
    pickupX(2) = 6.5: pickupY(2) = 3.5: pickupKind(2) = 2
    pickupX(3) = 8.5: pickupY(3) = 7.5: pickupKind(3) = 3
    pickupX(4) = 3.5: pickupY(4) = 9.5: pickupKind(4) = 4
    pickupX(5) = 9.5: pickupY(5) = 10.5: pickupKind(5) = 1
    pickupX(6) = 8.5: pickupY(6) = 10.5: pickupKind(6) = 2
  ELSEIF level = 2 THEN
    maze$(1)  = "111111111111"
    maze$(2)  = "100000000001"
    maze$(3)  = "101101011101"
    maze$(4)  = "100001000001"
    maze$(5)  = "100000020001"
    maze$(6)  = "101100010101"
    maze$(7)  = "100000000001"
    maze$(8)  = "100011000001"
    maze$(9)  = "100000010001"
    maze$(10) = "100100000001"
    maze$(11) = "100000000001"
    maze$(12) = "111111111111"
    enemyX(1) = 4.5: enemyY(1) = 3.5
    enemyX(2) = 9.5: enemyY(2) = 6.5
    enemyX(3) = 8.5: enemyY(3) = 10.5
    pickupX(1) = 3.5: pickupY(1) = 1.5: pickupKind(1) = 4
    pickupX(2) = 6.5: pickupY(2) = 4.5: pickupKind(2) = 2
    pickupX(3) = 4.5: pickupY(3) = 6.5: pickupKind(3) = 1
    pickupX(4) = 2.5: pickupY(4) = 10.5: pickupKind(4) = 3
    pickupX(5) = 9.5: pickupY(5) = 10.5: pickupKind(5) = 2
    pickupX(6) = 5.5: pickupY(6) = 8.5: pickupKind(6) = 1
  ELSEIF level = 3 THEN
    maze$(1)  = "111111111111"
    maze$(2)  = "100000000001"
    maze$(3)  = "101011001101"
    maze$(4)  = "100000000001"
    maze$(5)  = "110100010101"
    maze$(6)  = "100000000001"
    maze$(7)  = "101001020101"
    maze$(8)  = "100000000001"
    maze$(9)  = "100101100001"
    maze$(10) = "100000000001"
    maze$(11) = "100000000001"
    maze$(12) = "111111111111"
    enemyX(1) = 6.5: enemyY(1) = 3.5
    enemyX(2) = 8.5: enemyY(2) = 5.5
    enemyX(3) = 9.5: enemyY(3) = 9.5
    pickupX(1) = 3.5: pickupY(1) = 1.5: pickupKind(1) = 2
    pickupX(2) = 5.5: pickupY(2) = 5.5: pickupKind(2) = 4
    pickupX(3) = 8.5: pickupY(3) = 3.5: pickupKind(3) = 1
    pickupX(4) = 4.5: pickupY(4) = 7.5: pickupKind(4) = 3
    pickupX(5) = 8.5: pickupY(5) = 10.5: pickupKind(5) = 2
    pickupX(6) = 2.5: pickupY(6) = 9.5: pickupKind(6) = 1
  ELSEIF level = 4 THEN
    ' POZIOM 4 - wrogowie, drzwi i zasoby
    maze$(1)  = "111111111111"
    maze$(2)  = "100000000001"
    maze$(3)  = "101110110101"
    maze$(4)  = "100000000001"
    maze$(5)  = "101011010101"
    maze$(6)  = "100000020001"
    maze$(7)  = "101010010101"
    maze$(8)  = "100000000001"
    maze$(9)  = "101101011001"
    maze$(10) = "100000000001"
    maze$(11) = "100000000001"
    maze$(12) = "111111111111"
    enemyX(1) = 5.5: enemyY(1) = 3.5
    enemyX(2) = 9.5: enemyY(2) = 7.5
    enemyX(3) = 6.5: enemyY(3) = 10.5
    pickupX(1) = 3.5: pickupY(1) = 1.5: pickupKind(1) = 4
    pickupX(2) = 7.5: pickupY(2) = 3.5: pickupKind(2) = 2
    pickupX(3) = 2.5: pickupY(3) = 7.5: pickupKind(3) = 1
    pickupX(4) = 9.5: pickupY(4) = 5.5: pickupKind(4) = 3
    pickupX(5) = 8.5: pickupY(5) = 10.5: pickupKind(5) = 2
    pickupX(6) = 4.5: pickupY(6) = 9.5: pickupKind(6) = 5
  ELSEIF level = 5 THEN
    ' POZIOM 5
    maze$(1)  = "111111111111"
    maze$(2)  = "100000000001"
    maze$(3)  = "101101110101"
    maze$(4)  = "100000000001"
    maze$(5)  = "101011010101"
    maze$(6)  = "100000020001"
    maze$(7)  = "101110010101"
    maze$(8)  = "100000000001"
    maze$(9)  = "101011101001"
    maze$(10) = "100000000001"
    maze$(11) = "100000000001"
    maze$(12) = "111111111111"
    enemyX(1) = 6.5: enemyY(1) = 3.5
    enemyX(2) = 9.5: enemyY(2) = 7.5
    enemyX(3) = 8.5: enemyY(3) = 10.5
    pickupX(1) = 3.5: pickupY(1) = 1.5: pickupKind(1) = 4
    pickupX(2) = 6.5: pickupY(2) = 4.5: pickupKind(2) = 2
    pickupX(3) = 2.5: pickupY(3) = 7.5: pickupKind(3) = 1
    pickupX(4) = 9.5: pickupY(4) = 5.5: pickupKind(4) = 3
    pickupX(5) = 8.5: pickupY(5) = 10.5: pickupKind(5) = 5
    pickupX(6) = 4.5: pickupY(6) = 9.5: pickupKind(6) = 6
  ELSEIF level = 6 THEN
    ' POZIOM 6 - STARA TWIERDZA, tajne przejscie (3)
    maze$(1)  = "111111111111"
    maze$(2)  = "100300000001"
    maze$(3)  = "101010110101"
    maze$(4)  = "100000000001"
    maze$(5)  = "101011010101"
    maze$(6)  = "100000020001"
    maze$(7)  = "101010010101"
    maze$(8)  = "100000000001"
    maze$(9)  = "101001010101"
    maze$(10) = "100000000001"
    maze$(11) = "100000000001"
    maze$(12) = "111111111111"
    enemyX(1) = 6.5: enemyY(1) = 3.5
    enemyX(2) = 9.5: enemyY(2) = 7.5
    enemyX(3) = 8.5: enemyY(3) = 10.5
    pickupX(1) = 5.5: pickupY(1) = 1.5: pickupKind(1) = 7
    pickupX(2) = 3.5: pickupY(2) = 3.5: pickupKind(2) = 2
    pickupX(3) = 8.5: pickupY(3) = 3.5: pickupKind(3) = 1
    pickupX(4) = 6.5: pickupY(4) = 7.5: pickupKind(4) = 3
    pickupX(5) = 9.5: pickupY(5) = 9.5: pickupKind(5) = 5
    pickupX(6) = 4.5: pickupY(6) = 9.5: pickupKind(6) = 6
  ELSE
    ' ETAP 7 - BASTION. Finalowy przeciwnik w centralnej sali.
    maze$(1)  = "111111111111"
    maze$(2)  = "100000000001"
    maze$(3)  = "101011110101"
    maze$(4)  = "100010000001"
    maze$(5)  = "101000010101"
    maze$(6)  = "100000000001"
    maze$(7)  = "101010100101"
    maze$(8)  = "100000000001"
    maze$(9)  = "101101010001"
    maze$(10) = "100000000001"
    maze$(11) = "100000000001"
    maze$(12) = "111111111111"
    enemyX(1) = 5.5: enemyY(1) = 3.5
    enemyX(2) = 8.5: enemyY(2) = 7.5
    enemyX(3) = 7.5: enemyY(3) = 5.5
    pickupX(1) = 3.5: pickupY(1) = 1.5: pickupKind(1) = 8
    pickupX(2) = 5.5: pickupY(2) = 5.5: pickupKind(2) = 6
    pickupX(3) = 9.5: pickupY(3) = 7.5: pickupKind(3) = 3
    pickupX(4) = 3.5: pickupY(4) = 9.5: pickupKind(4) = 5
    pickupX(5) = 9.5: pickupY(5) = 10.5: pickupKind(5) = 7
    pickupX(6) = 6.5: pickupY(6) = 10.5: pickupKind(6) = 2
  ENDIF
  ' Rezerwa na trzy paczki wypadajace z przeciwnikow
  FOR j = 7 TO 10
    pickupKind(j) = 0
    pickupOn(j) = 0
  NEXT j
  px = 1.5: py = 1.5: pa = 0
  exitX = 9.5: exitY = 1.5
  exitReady = 0: exitAnnounced = 0
  bossMessage = 0
  keys = 0: kills = 0: totalKills = 3
  invuln = 36
  msg$ = "ETAP " + STR$(level)
  msgTimer = 22
  FOR j = 1 TO 3
    enemyAlive(j) = 1
    enemyHP(j) = 1
    IF level = 2 THEN enemyHP(j) = 2
    IF level = 3 THEN enemyHP(j) = 3
    IF level >= 4 THEN enemyHP(j) = 3
    enemyType(j) = 1
    IF level >= 2 AND j = 2 THEN enemyType(j) = 2
    IF level >= 3 AND j = 3 THEN enemyType(j) = 3
    IF level >= 5 AND j = 1 THEN enemyType(j) = 3
    IF enemyType(j) = 2 THEN enemyHP(j) = enemyHP(j) + 1
    IF enemyType(j) = 3 THEN enemyHP(j) = enemyHP(j) + 2
    IF level = 7 AND j = 3 THEN
      enemyType(j) = 4
      enemyHP(j) = 14
    ENDIF
    IF difficulty = 2 THEN enemyHP(j) = enemyHP(j) + 1
    enemyHit(j) = 0
  NEXT j
  FOR j = 1 TO 10
    pickupOn(j) = 0
    IF pickupKind(j) > 0 THEN pickupOn(j) = 1
  NEXT j
END SUB

SUB CheckPickups
  LOCAL n AS INTEGER, dd2 AS FLOAT
  FOR n = 1 TO 10
    IF pickupOn(n) THEN
      dd2 = (pickupX(n)-px)^2 + (pickupY(n)-py)^2
      IF dd2 < 0.23 THEN
        pickupOn(n) = 0
        SELECT CASE pickupKind(n)
          CASE 1
            msg$ = "ZDROWIE +30"
            hp = hp + 30
            IF hp > 100 THEN hp = 100
          CASE 2
            msg$ = "AMUNICJA +12"
            ammo = ammo + 12
            IF ammo > 99 THEN ammo = 99
            shells = shells + 3
            IF shells > 30 THEN shells = 30
          CASE 3
            msg$ = "PANCERZ +40"
            armor = armor + 40
            IF armor > 100 THEN armor = 100
          CASE 4
            msg$ = "ZEBRANO KLUCZ"
            keys = keys + 1
          CASE 5
            msg$ = "NABOJE STRZELBY +6"
            shells = shells + 6
            IF shells > 30 THEN shells = 30
          CASE 7
            msg$ = "SKARB +250"
            score = score + 250
          CASE 8
            msg$ = "NABOJE KARABIN +15"
            rifleAmmo = rifleAmmo + 15
            IF rifleAmmo > 99 THEN rifleAmmo = 99
          CASE 6
            msg$ = "PAKIET PRZETRWANIA"
            hp = hp + 40
            IF hp > 100 THEN hp = 100
            armor = armor + 30
            IF armor > 100 THEN armor = 100
        END SELECT
        score = score + 25
        msgTimer = 20
      ENDIF
    ENDIF
  NEXT n
END SUB

SUB OpenDoor
  LOCAL nx2 AS INTEGER, ny2 AS INTEGER
  LOCAL row$ AS STRING
  nx2 = INT(px + COS(pa)*0.85)
  ny2 = INT(py + SIN(pa)*0.85)
  IF nx2 < 0 OR nx2 > 11 OR ny2 < 0 OR ny2 > 11 THEN EXIT SUB
  IF MID$(maze$(ny2+1),nx2+1,1) = "3" THEN
    row$ = maze$(ny2+1)
    row$ = LEFT$(row$,nx2) + "0" + MID$(row$,nx2+2)
    maze$(ny2+1) = row$
    secrets = secrets + 1
    score = score + 150
    msg$ = "SEKRET +150"
    msgTimer = 22
    EXIT SUB
  ENDIF
  IF MID$(maze$(ny2+1),nx2+1,1) <> "2" THEN EXIT SUB
  IF keys < 1 THEN
    msg$ = "BRAK KLUCZA"
    msgTimer = 20
    EXIT SUB
  ENDIF
  row$ = maze$(ny2+1)
  row$ = LEFT$(row$,nx2) + "0" + MID$(row$,nx2+2)
  maze$(ny2+1) = row$
  keys = keys - 1
  score = score + 50
  msg$ = "DRZWI OTWARTE"
  msgTimer = 20
END SUB

FUNCTION IsWall(xx, yy)
  IF xx < 0 OR yy < 0 OR xx >= 12 OR yy >= 12 THEN
    IsWall = 1
  ELSE
    IsWall = VAL(MID$(maze$(INT(yy)+1),INT(xx)+1,1))
  ENDIF
END FUNCTION

SUB RenderGame
  FRAMEBUFFER WRITE F
  CLS RGB(BLACK)
  ' Kolory poziomow bez dodatkowych operacji renderowania
  IF level MOD 3 = 1 THEN
    BOX 0,0,SW,32,0,RGB(30,45,75),RGB(30,45,75)
    BOX 0,32,SW,32,0,RGB(52,46,40),RGB(52,46,40)
  ELSEIF level MOD 3 = 2 THEN
    BOX 0,0,SW,32,0,RGB(35,38,55),RGB(35,38,55)
    BOX 0,32,SW,32,0,RGB(50,42,43),RGB(50,42,43)
  ELSE
    BOX 0,0,SW,32,0,RGB(39,51,48),RGB(39,51,48)
    BOX 0,32,SW,32,0,RGB(56,48,34),RGB(56,48,34)
  ENDIF

  FOR i = 1 TO RAYS
    ang = pa + ((i - 0.5) / RAYS - 0.5) * FOV
    dx = COS(ang)
    dy = SIN(ang)
    dd = STEP3D
    DO WHILE dd < FAR3D
      rx = px + dx * dd
      ry = py + dy * dd
      IF IsWall(rx,ry) <> 0 THEN EXIT DO
      dd = dd + STEP3D
    LOOP
    correctD = dd * COS(ang - pa)
    IF correctD < 0.2 THEN correctD = 0.2
    dist(i) = correctD
    wallH = INT(56 / correctD)
    IF wallH > VH THEN wallH = VH
    wallTop = INT((VH-wallH)/2)
    wallBottom = wallTop + wallH
    IF wallBottom > VH-1 THEN wallBottom = VH-1
    wallType = IsWall(rx,ry)
    IF correctD < 2 THEN
      wallC = RGB(160,170,190)
    ELSEIF correctD < 4 THEN
      wallC = RGB(110,125,155)
    ELSEIF correctD < 7 THEN
      wallC = RGB(75,90,120)
    ELSE
      wallC = RGB(45,60,85)
    ENDIF
    IF wallType = 2 THEN wallC = RGB(155,100,30)
    IF wallType = 3 THEN wallC = RGB(115,120,125)
    BOX (i-1)*5,wallTop,5,wallBottom-wallTop+1,0,wallC,wallC
    ' POLF3D 1.2 - wzory cegiel, paneli i drzwi.
    ' Ograniczamy rysowanie do widocznej sciany (0..63).
    IF detailMode = 1 AND correctD < 5 AND wallH > 12 THEN
      texX = (i-1)*5
      IF wallType = 1 THEN
        ' Dwa poziome spojenia i naprzemienne laczenia cegiel.
        texY = wallTop + INT(wallH/3)
        IF texY >= wallTop AND texY <= wallBottom THEN
          LINE texX,texY,texX+4,texY,1,RGB(47,52,67)
        ENDIF
        texY = wallTop + INT(wallH*2/3)
        IF texY >= wallTop AND texY <= wallBottom THEN
          LINE texX,texY,texX+4,texY,1,RGB(47,52,67)
        ENDIF
        IF wallH > 20 THEN
          texY = wallTop + 2
          LINE texX+2,texY,texX+2,wallTop+INT(wallH/3)-2,1,RGB(57,62,80)
        ENDIF
      ELSEIF wallType = 2 THEN
        ' Drzwi: metalowe okucie i centralny panel.
        LINE texX+2,wallTop+2,texX+2,wallBottom-2,1,RGB(95,61,22)
        texY = wallTop + INT(wallH/2)
        LINE texX,texY,texX+4,texY,1,RGB(210,145,55)
      ELSEIF wallType = 3 THEN
        ' Kamienny panel / sekretna sciana.
        texY = wallTop+INT(wallH/2)
        LINE texX,texY,texX+4,texY,1,RGB(69,77,82)
      ENDIF
    ENDIF
  NEXT i

  ' Collectible objects: health, ammo, armor, key, shells
  FOR j = 1 TO 10
    IF pickupOn(j) THEN
      ex = pickupX(j) - px
      ey = pickupY(j) - py
      front = ex*COS(pa) + ey*SIN(pa)
      side = -ex*SIN(pa) + ey*COS(pa)
      IF front > 0.35 THEN
        pickupSX = INT(80 + (side/front)*130)
        pickupH = INT(14/front)
        IF pickupH > 15 THEN pickupH = 15
        IF pickupH < 2 THEN pickupH = 2
        IF pickupSX >= 4 AND pickupSX <= 155 THEN
          i = INT(pickupSX/5)+1
          pickupD = SQR(ex*ex+ey*ey)
          IF i >= 1 AND i <= RAYS THEN
            IF pickupD < dist(i) - 0.15 THEN
              SELECT CASE pickupKind(j)
                CASE 1
                  wallC = RGB(CYAN)
                CASE 2
                  wallC = RGB(YELLOW)
                CASE 3
                  wallC = RGB(BLUE)
                CASE 4
                  wallC = RGB(GREEN)
                CASE 5
                  wallC = RGB(255,130,20)
                CASE 6
                  wallC = RGB(255,80,180)
                CASE 7
                  wallC = RGB(255,215,40)
                CASE 8
                  wallC = RGB(80,220,255)
              END SELECT
              BOX pickupSX-2,40,5,pickupH,1,wallC,wallC
            ENDIF
          ENDIF
        ENDIF
      ENDIF
    ENDIF
  NEXT j

  ' Sprites: depth test against the wall column
  FOR j = 1 TO 3
    IF enemyAlive(j) THEN
      ex = enemyX(j) - px
      ey = enemyY(j) - py
      front = ex * COS(pa) + ey * SIN(pa)
      side = -ex * SIN(pa) + ey * COS(pa)
      IF front > 0.3 THEN
        screenX = INT(80 + (side/front)*130)
        enemyD = SQR(ex*ex + ey*ey)
        enemyH = INT(40/front)
        IF enemyH > 42 THEN enemyH = 42
        IF enemyH < 4 THEN enemyH = 4
        enemyW = INT(enemyH/2)
        IF screenX >= enemyW AND screenX < 160-enemyW THEN
          i = INT(screenX/5)+1
          IF i >= 1 AND i <= RAYS THEN
            IF enemyD < dist(i) - 0.15 THEN
              ' Two-frame walking animation, conservative coordinates
              enemyColour = RGB(140,30,30)
              IF enemyType(j) = 2 THEN enemyColour = RGB(140,100,20)
              IF enemyType(j) = 3 THEN enemyColour = RGB(90,45,135)
              IF enemyType(j) = 4 THEN enemyColour = RGB(160,45,80)
              IF frameNum MOD 12 >= 6 THEN enemyColour = RGB(175,45,40)
              IF enemyType(j) = 2 AND frameNum MOD 12 >= 6 THEN enemyColour = RGB(175,130,35)
              IF enemyType(j) = 3 AND frameNum MOD 12 >= 6 THEN enemyColour = RGB(130,60,170)
              IF enemyType(j) = 4 AND frameNum MOD 12 >= 6 THEN enemyColour = RGB(210,55,105)
              IF enemyHit(j) > 0 THEN enemyColour = RGB(255,240,240)
              enemyLeft = INT(screenX-enemyW/2)
              enemyTop = INT(32-enemyH/2)
              BOX enemyLeft,enemyTop,enemyW,enemyH,1,RGB(RED),enemyColour
              ' Sylwetka: helm, pas i oczy - tylko przy dostatecznym rozmiarze.
              IF enemyH >= 14 AND enemyW >= 7 THEN
                BOX enemyLeft+1,enemyTop+1,enemyW-2,3,0,RGB(35,35,45),RGB(35,35,45)
                LINE enemyLeft+1,enemyTop+INT(enemyH*2/3),enemyLeft+enemyW-2,enemyTop+INT(enemyH*2/3),1,RGB(35,32,40)
                enemyEye = RGB(YELLOW)
                IF difficulty = 2 THEN enemyEye = RGB(CYAN)
                PIXEL screenX-2,enemyTop+5,enemyEye
                PIXEL screenX+1,enemyTop+5,enemyEye
              ENDIF
            ENDIF
          ENDIF
        ENDIF
      ENDIF
    ENDIF
  NEXT j

  ' Zielony znacznik wyjscia. Widoczny po oczyszczeniu etapu.
  ' Rendering z ograniczeniem wspolrzednych do obszaru LCD.
  IF exitReady = 1 THEN
    ex = exitX - px
    ey = exitY - py
    exitFront = ex*COS(pa) + ey*SIN(pa)
    exitSide = -ex*SIN(pa) + ey*COS(pa)
    IF exitFront > 0.4 THEN
      exitSX = INT(80 + (exitSide/exitFront)*130)
      exitH = INT(35/exitFront)
      IF exitH > 35 THEN exitH = 35
      IF exitH < 4 THEN exitH = 4
      exitD = SQR(ex*ex+ey*ey)
      IF exitSX >= 4 AND exitSX <= 155 THEN
        i = INT(exitSX/5)+1
        IF i >= 1 AND i <= RAYS THEN
          IF exitD < dist(i) - 0.15 THEN
            BOX exitSX-3,INT(32-exitH/2),7,exitH,1,RGB(GREEN),RGB(0,90,35)
            LINE exitSX,INT(32-exitH/2),exitSX,INT(32+exitH/2),1,RGB(YELLOW)
          ENDIF
        ENDIF
      ENDIF
    ENDIF
  ENDIF

  ' Bron: odrzut po strzale i animacja lufy
  offsetGun = gunKick * 2
  IF weapon = 1 THEN
    BOX 68,51+offsetGun,24,13,1,RGB(WHITE),RGB(50,55,65)
    BOX 75,46+offsetGun,10,12,1,RGB(WHITE),RGB(95,105,115)
  ELSEIF weapon = 2 THEN
    BOX 63,53+offsetGun,34,11,1,RGB(WHITE),RGB(75,48,28)
    BOX 74,44+offsetGun,12,14,1,RGB(WHITE),RGB(95,105,115)
  ELSE
    BOX 66,52+offsetGun,28,12,1,RGB(WHITE),RGB(30,70,65)
    BOX 77,41+offsetGun,6,18,1,RGB(CYAN),RGB(55,115,115)
    LINE 69,54+offsetGun,91,54+offsetGun,1,RGB(100,220,190)
  ENDIF
  IF shotFlash > 0 THEN
    LINE 80,45,80,35,1,RGB(YELLOW)
    LINE 75,40,85,40,1,RGB(YELLOW)
    LINE 77,37,83,43,1,RGB(255,150,30)
    LINE 77,43,83,37,1,RGB(255,150,30)
  ENDIF
  IF crossMode = 1 THEN
    LINE 77,32,83,32,1,RGB(GREEN)
    LINE 80,29,80,35,1,RGB(GREEN)
  ENDIF
  IF hitMarker > 0 THEN
    LINE 74,26,77,29,1,RGB(YELLOW)
    LINE 83,35,86,38,1,RGB(YELLOW)
    LINE 83,29,86,26,1,RGB(YELLOW)
    LINE 74,38,77,35,1,RGB(YELLOW)
  ENDIF
  IF radarMode = 1 THEN DrawRadar
  IF exitReady = 1 THEN
    IF navMode = 1 THEN
      navX = exitX - px
      navY = exitY - py
      navFront = navX*COS(pa) + navY*SIN(pa)
      navSide = -navX*SIN(pa) + navY*COS(pa)
      IF navFront < -ABS(navSide) THEN
        TEXT 48,1,"CEL:TYL",,,,RGB(YELLOW)
      ELSEIF navSide > ABS(navFront)*0.4 THEN
        TEXT 48,1,"CEL:>>",,,,RGB(YELLOW)
      ELSEIF navSide < -ABS(navFront)*0.4 THEN
        TEXT 48,1,"CEL:<<",,,,RGB(YELLOW)
      ELSE
        TEXT 48,1,"CEL:PROSTO",,,,RGB(GREEN)
      ENDIF
    ELSE
      TEXT 2,1,"WYJSCIE!",,,,RGB(GREEN)
    ENDIF
  ENDIF
  IF damageFlash > 0 THEN
    LINE 0,0,159,0,1,RGB(RED)
    LINE 0,63,159,63,1,RGB(RED)
    LINE 0,0,0,63,1,RGB(RED)
    LINE 159,0,159,63,1,RGB(RED)
  ENDIF

  ' 16px HUD
  BOX 0,64,160,16,0,RGB(10,10,15),RGB(10,10,15)
  TEXT 1,65,"H" + STR$(hp),,,,RGB(GREEN)
  ' Pasek zdrowia, zawsze w obrebie HUD.
  hpBar = INT(hp*36/100)
  IF hpBar < 0 THEN hpBar = 0
  IF hpBar > 36 THEN hpBar = 36
  BOX 1,75,38,4,1,RGB(90,90,90),RGB(25,30,35)
  IF hpBar > 0 THEN BOX 2,76,hpBar,2,0,RGB(GREEN),RGB(GREEN)
  TEXT 43,65,"A" + STR$(armor),,,,RGB(CYAN)
  IF weapon = 1 THEN
    TEXT 85,65,"B" + STR$(ammo),,,,RGB(YELLOW)
  ELSEIF weapon = 2 THEN
    TEXT 85,65,"S" + STR$(shells),,,,RGB(YELLOW)
  ELSE
    TEXT 85,65,"K" + STR$(rifleAmmo),,,,RGB(CYAN)
  ENDIF
  TEXT 130,65,"L" + STR$(level),,,,RGB(WHITE)
  IF keys > 0 THEN TEXT 130,72,"KL",,,,RGB(YELLOW)
  TEXT 89,73,"W"+STR$(totalKills-kills),,,,RGB(RED)
  IF msgTimer > 0 THEN
    BOX 20,0,120,10,0,RGB(0,0,0),RGB(0,0,0)
    TEXT 23,1,msg$,,,,RGB(YELLOW)
  ENDIF
  FRAMEBUFFER COPY F,N
END SUB

' Radar 24x24 w prawym gornym rogu, tylko gdy wlaczony.
' Wszystkie wspolrzedne mieszczą sie w obszarze 160x80.
SUB DrawRadar
  LOCAL rr AS INTEGER, cc AS INTEGER, rc AS INTEGER
  LOCAL ee AS INTEGER
  BOX 133,2,26,26,1,RGB(CYAN),RGB(5,10,18)
  FOR rr = 1 TO 12
    FOR cc = 1 TO 12
      rc = IsWall(cc-0.5,rr-0.5)
      IF rc <> 0 THEN
        PIXEL 133+cc*2,2+rr*2,RGB(75,105,140)
      ENDIF
    NEXT cc
  NEXT rr
  FOR ee = 1 TO 3
    IF enemyAlive(ee) THEN
      PIXEL 133+INT(enemyX(ee))*2+2,2+INT(enemyY(ee))*2+2,RGB(RED)
    ENDIF
  NEXT ee
  IF exitReady = 1 THEN
    PIXEL 133+INT(exitX)*2+2,2+INT(exitY)*2+2,RGB(YELLOW)
  ENDIF
  PIXEL 133+INT(px)*2+2,2+INT(py)*2+2,RGB(GREEN)
END SUB

SUB ShowMap
  LOCAL rowN AS INTEGER, colN AS INTEGER
  LOCAL tileC AS INTEGER
  CLS RGB(BLACK)
  TEXT 4,2,"MAPA (KLAWISZ)",,,,RGB(CYAN)
  TEXT 4,22,"PUNKTY",,,,RGB(WHITE)
  TEXT 4,34,STR$(score),,,,RGB(GREEN)
  IF exitReady = 1 THEN
    TEXT 4,47,"CEL:WYJSCIE",,,,RGB(GREEN)
  ELSE
    TEXT 4,47,"WROG:"+STR$(totalKills-kills),,,,RGB(RED)
  ENDIF
  TEXT 4,62,"SEK:"+STR$(secrets),,,,RGB(YELLOW)
  FOR rowN = 1 TO 12
    FOR colN = 1 TO 12
      IF MID$(maze$(rowN),colN,1) = "1" THEN
        tileC = RGB(85,115,170)
      ELSEIF MID$(maze$(rowN),colN,1) = "2" THEN
        tileC = RGB(155,100,30)
      ELSEIF MID$(maze$(rowN),colN,1) = "3" THEN
        tileC = RGB(90,110,110)
      ELSE
        tileC = RGB(20,25,35)
      ENDIF
      BOX 51+colN*4,12+rowN*4,4,4,0,tileC,tileC
    NEXT colN
  NEXT rowN
  IF exitReady = 1 THEN
    BOX 51+(INT(exitX)+1)*4,12+(INT(exitY)+1)*4,4,4,0,RGB(YELLOW),RGB(YELLOW)
  ENDIF
  BOX 51+(INT(px)+1)*4,12+(INT(py)+1)*4,4,4,0,RGB(GREEN),RGB(GREEN)
  FRAMEBUFFER COPY F,N
  WaitKey
END SUB

SUB UpdateEnemies
  LOCAL n AS INTEGER, mx AS FLOAT, my AS FLOAT
  LOCAL vx AS FLOAT, vy AS FLOAT, d AS FLOAT
  FOR n = 1 TO 3
    IF enemyAlive(n) THEN
      vx = px - enemyX(n)
      vy = py - enemyY(n)
      d = SQR(vx*vx+vy*vy)
      IF d < 0.55 THEN
        IF invuln = 0 THEN
          IF armor > 0 THEN
            armor = armor - 15
            IF armor < 0 THEN armor = 0
            damage = 8
            IF difficulty = 2 THEN damage = 12
            IF enemyType(n) = 4 THEN hp = hp - 7
            hp = hp - damage
            IF hp < 0 THEN hp = 0
          ELSE
            damage = 20
            IF difficulty = 2 THEN damage = 28
            IF enemyType(n) = 4 THEN hp = hp - 7
            hp = hp - damage
            IF hp < 0 THEN hp = 0
          ENDIF
          invuln = 24
          damageFlash = 5
          msg$ = "OBRAZENIA!"
          msgTimer = 12
        ENDIF
      ELSEIF d < 6 AND d > 0.001 THEN
        IF difficulty = 1 THEN
          mx = enemyX(n) + (vx/d) * 0.12
          my = enemyY(n) + (vy/d) * 0.12
        ELSE
          mx = enemyX(n) + (vx/d) * 0.17
          my = enemyY(n) + (vy/d) * 0.17
        ENDIF
        IF enemyType(n) = 2 THEN
          mx = enemyX(n) + (mx-enemyX(n)) * 1.25
          my = enemyY(n) + (my-enemyY(n)) * 1.25
        ENDIF
        IF enemyType(n) = 4 THEN
          mx = enemyX(n) + (mx-enemyX(n)) * 0.65
          my = enemyY(n) + (my-enemyY(n)) * 0.65
        ENDIF
        IF enemyType(n) = 3 THEN
          mx = enemyX(n) + (mx-enemyX(n)) * 0.75
          my = enemyY(n) + (my-enemyY(n)) * 0.75
        ENDIF
        IF IsWall(mx,enemyY(n)) = 0 THEN enemyX(n) = mx
        IF IsWall(enemyX(n),my) = 0 THEN enemyY(n) = my
      ENDIF
    ENDIF
  NEXT n
END SUB

SUB Shoot
  LOCAL jj AS INTEGER, eXv AS FLOAT, eYv AS FLOAT
  LOCAL fwd AS FLOAT, sid AS FLOAT, aimBest AS FLOAT
  LOCAL candidate AS INTEGER, d AS FLOAT
  aimBest = 100
  candidate = 0
  FOR jj = 1 TO 3
    IF enemyAlive(jj) THEN
      eXv = enemyX(jj) - px
      eYv = enemyY(jj) - py
      fwd = eXv * COS(pa) + eYv * SIN(pa)
      sid = ABS(-eXv * SIN(pa) + eYv * COS(pa))
      d = SQR(eXv*eXv + eYv*eYv)
      IF fwd > 0 AND sid < fwd * 0.12 AND d < aimBest THEN
        aimBest = d
        candidate = jj
      ENDIF
    ENDIF
  NEXT jj
  IF candidate = 0 THEN EXIT SUB
  ' Trace bullet to the enemy to reject shots through walls
  d = STEP3D
  DO WHILE d < aimBest
    IF IsWall(px+COS(pa)*d,py+SIN(pa)*d) THEN EXIT SUB
    d = d + STEP3D
  LOOP
  missionHits = missionHits + 1
  enemyHP(candidate) = enemyHP(candidate) - 1
  enemyHit(candidate) = 3
  hitMarker = 3
  IF weapon = 2 THEN enemyHP(candidate) = enemyHP(candidate) - 1
  IF enemyHP(candidate) <= 0 THEN
    enemyAlive(candidate) = 0
    ' Paczka nabojow karabinu na miejscu pokonanego wroga
    pickupX(7+candidate) = enemyX(candidate)
    pickupY(7+candidate) = enemyY(candidate)
    pickupKind(7+candidate) = 8
    pickupOn(7+candidate) = 1
    score = score + 100
    IF enemyType(candidate) = 4 THEN score = score + 500
    kills = kills + 1
    msg$ = "WROG +100"
    msgTimer = 18
    IF kills = totalKills THEN
      msg$ = "ZNAJDZ WYJSCIE"
      msgTimer = 35
      exitReady = 1
      exitAnnounced = 1
    ENDIF
  ENDIF
END SUB

SUB ShowStats
  CLS RGB(BLACK)
  TEXT 5,2,"RAPORT MISJI",,,,RGB(CYAN)
  LINE 5,14,155,14,1,RGB(BLUE)
  TEXT 5,18,"ETAP:"+STR$(level)+"  PUNKTY:"+STR$(score),,,,RGB(WHITE)
  TEXT 5,30,"WROGOWIE:"+STR$(kills)+"/"+STR$(totalKills),,,,RGB(GREEN)
  TEXT 5,42,"STRZALY:"+STR$(missionShots),,,,RGB(YELLOW)
  TEXT 5,54,"TRAFIENIA:"+STR$(missionHits),,,,RGB(YELLOW)
  TEXT 5,67,"KLAWISZ = POWROT",,,,RGB(CYAN)
  FRAMEBUFFER COPY F,N
  WaitKey
END SUB

SUB PauseGame
  CLS RGB(BLACK)
  TEXT 41,22,"PAUZA",,,,RGB(YELLOW)
  TEXT 14,45,"P GRAJ  M MENU",,,,RGB(WHITE)
  FRAMEBUFFER COPY F,N
  DO
    k$ = UCASE$(INKEY$)
    IF k$ = "P" THEN EXIT DO
    IF k$ = "M" THEN gameState = 0: EXIT DO
    IF k$ = "X" THEN gameState = 0: quit = 1: EXIT DO
    PAUSE 30
  LOOP
END SUB

SUB WaitKey
  LOCAL kk$ AS STRING
  DO
    kk$ = INKEY$
    IF kk$ <> "" THEN EXIT DO
    PAUSE 30
  LOOP
END SUB
