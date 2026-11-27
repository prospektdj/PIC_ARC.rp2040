' CZOLGI v2.0 PL - Pico Arcade, edycja pozioma
' Waveshare RP2040-LCD-0.96 Rev 2.0 | PicoMite MMBasic 7.000057
' LCD 160x80. Klawisze z terminala USB, np. Tera Term.
' Menu i sterowanie zgodne z Pico Arcade 6.

OPTION EXPLICIT
OPTION DEFAULT INTEGER
OPTION BASE 0

CONST C_BLACK = &H000000
CONST C_WHITE = &HFFFFFF
CONST C_CYAN = &H00FFFF
CONST C_BLUE = &H0055FF
CONST C_DARK = &H000060
CONST C_GREEN = &H00FF00
CONST C_YELLOW = &HFFFF00
CONST C_RED = &HFF0000
CONST C_PINK = &HFF55FF
CONST C_LILAC = &HFFAAFF
CONST C_ORANGE = &HFF5500

CONST GAME_TITLE$ = "CZOLGI"
CONST GAME_INK = C_GREEN

CONST AR_RUNNING = 0
CONST AR_LOST = 1
CONST AR_MENU = 3
CONST AR_REPLAY = 4

DIM arcDiffName$(3), arcHelpLine$(3), arcBest(3)
DIM arcDiff, arcState, arcPoints, arcPeriod, arcDirty, arcNewBest
DIM arcLevel, arcLives
CONST TANK_FLOOR = &H071510
CONST TANK_WALL = &HA94C27
CONST TANK_LIGHT = &HF1914B
DIM tankWall(21, 8), tankDx(3), tankDy(3)
DIM tankEx(4), tankEy(4), tankEd(4), tankLive(4)
DIM tankBx(4), tankBy(4), tankBd(4), tankShot(4)
DIM tankX, tankY, tankDir, tankClock, tankShield, tankRemaining, tankMoveEvery


IF MM.HRES <> 160 OR MM.VRES <> 80 THEN
  PRINT GAME_TITLE$ + ": wymagany skonfigurowany LCD 160x80."
  PRINT "Sprawdz wymiary: PRINT MM.HRES, MM.VRES"
  END
ENDIF

ArcInit
RANDOMIZE TIMER
FRAMEBUFFER CREATE
FRAMEBUFFER WRITE F
ArcGameMenu
FRAMEBUFFER WRITE N
FRAMEBUFFER CLOSE F
CLS C_BLACK
PRINT GAME_TITLE$ + " - koniec."
END

SUB ArcInit
  LOCAL rowNo
  arcDiff = 2
  arcDiffName$(1) = "LATWY"
  arcDiffName$(2) = "NORMALNY"
  arcDiffName$(3) = "TRUDNY"
  FOR rowNo = 0 TO 3
    READ arcHelpLine$(rowNo)
  NEXT rowNo
END SUB

FUNCTION ArcReadKey$()
  LOCAL rawKey$
  rawKey$ = INKEY$
  ArcReadKey$ = ""
  IF rawKey$ = "" THEN EXIT FUNCTION
  SELECT CASE ASC(rawKey$)
    CASE 10, 13
      ArcReadKey$ = CHR$(13)
    CASE 128
      ArcReadKey$ = "W"
    CASE 129
      ArcReadKey$ = "S"
    CASE 130
      ArcReadKey$ = "A"
    CASE 131
      ArcReadKey$ = "D"
    CASE ELSE
      ArcReadKey$ = UCASE$(rawKey$)
  END SELECT
END FUNCTION

FUNCTION ArcWaitKey$()
  LOCAL keyIn$
  DO
    keyIn$ = ArcReadKey$()
    IF keyIn$ <> "" THEN EXIT DO
    PAUSE 8
  LOOP
  ArcWaitKey$ = keyIn$
END FUNCTION

SUB ArcText(atX, atY, caption$, ink)
  TEXT atX, atY, caption$, "LT", 7, 1, ink, -1
END SUB

SUB ArcTitle(caption$, ink)
  CLS C_BLACK
  ArcText 4, 3, caption$, ink
  LINE 4, 14, 155, 14, 1, C_BLUE
END SUB

SUB ArcRow(atY, caption$, selected, ink)
  IF selected THEN
    BOX 4, atY - 1, 152, 10, 0, C_DARK, C_DARK
    ArcText 7, atY, ">", ink
  ENDIF
  ArcText 17, atY, caption$, C_WHITE
END SUB

SUB ArcFooter(caption$)
  LINE 4, 68, 155, 68, 1, C_BLUE
  ArcText 4, 71, caption$, C_LILAC
END SUB

SUB ArcGameMenu
  LOCAL choice, keyIn$
  choice = 0
  DO
    ArcTitle GAME_TITLE$, GAME_INK
    ArcRow 18, "GRAJ", choice = 0, GAME_INK
    ArcRow 29, "INSTRUKCJA", choice = 1, GAME_INK
    ArcRow 40, "POZIOM: " + arcDiffName$(arcDiff), choice = 2, GAME_INK
    ArcRow 51, "WYJSCIE", choice = 3, GAME_INK
    ArcText 7, 61, "REKORD: " + STR$(arcBest(arcDiff)), C_YELLOW
    ArcText 4, 72, "W/S  ENTER  R REK.  X", C_LILAC
    FRAMEBUFFER COPY F,N
    keyIn$ = ArcWaitKey$()
    SELECT CASE keyIn$
      CASE "W"
        choice = (choice + 3) MOD 4
      CASE "S"
        choice = (choice + 1) MOD 4
      CASE "H"
        ArcHelp
      CASE "R"
        ArcScores
      CASE "X", CHR$(27)
        EXIT SUB
      CASE "A"
        IF choice = 2 THEN arcDiff = (arcDiff + 1) MOD 3 + 1
      CASE "D"
        IF choice = 2 THEN arcDiff = arcDiff MOD 3 + 1
      CASE CHR$(13), " "
        SELECT CASE choice
          CASE 0
            ArcPlay
          CASE 1
            ArcHelp
          CASE 2
            arcDiff = arcDiff MOD 3 + 1
          CASE 3
            EXIT SUB
        END SELECT
    END SELECT
  LOOP
END SUB

SUB ArcHelp
  LOCAL rowNo, keyIn$
  ArcTitle GAME_TITLE$ + " / POMOC", GAME_INK
  FOR rowNo = 0 TO 3
    ArcText 4, 18 + 11 * rowNo, arcHelpLine$(rowNo), C_WHITE
  NEXT rowNo
  ArcFooter "P PAUZA  M MENU  ENT WROC"
  FRAMEBUFFER COPY F,N
  DO
    keyIn$ = ArcWaitKey$()
    IF keyIn$ = CHR$(13) OR keyIn$ = CHR$(27) OR keyIn$ = "M" OR keyIn$ = " " THEN EXIT SUB
  LOOP
END SUB

SUB ArcScores
  LOCAL idx, atY, keyIn$
  ArcTitle GAME_TITLE$ + " / REKORDY", GAME_INK
  FOR idx = 1 TO 3
    atY = 21 + 12 * (idx - 1)
    ArcRow atY, arcDiffName$(idx), idx = arcDiff, GAME_INK
    TEXT 151, atY, STR$(arcBest(idx)), "RT", 7, 1, C_WHITE, -1
  NEXT idx
  ArcText 7, 58, "REKORDY TEJ SESJI", C_LILAC
  ArcFooter "ENTER LUB M  WROC"
  FRAMEBUFFER COPY F,N
  DO
    keyIn$ = ArcWaitKey$()
    SELECT CASE keyIn$
      CASE "R", "M", "X", CHR$(13), CHR$(27), " "
        EXIT SUB
    END SELECT
  LOOP
END SUB

SUB ArcPlay
  LOCAL keyIn$, nextAt, keepPlaying
  keepPlaying = 1
  DO WHILE keepPlaying
    arcState = AR_RUNNING
    arcPoints = 0
    arcLevel = 1
    arcLives = 3
    arcNewBest = 0
    GameStart
    ArcGameFrame
    nextAt = TIMER + arcPeriod
    DO WHILE arcState = AR_RUNNING
      keyIn$ = ArcReadKey$()
      SELECT CASE keyIn$
        CASE "P"
          ArcPause
          IF arcState = AR_RUNNING THEN
            ArcGameFrame
            nextAt = TIMER + arcPeriod
          ENDIF
        CASE "M", "X", CHR$(27)
          arcState = AR_MENU
        CASE ELSE
          IF keyIn$ <> "" THEN GameKey keyIn$
      END SELECT
      IF arcState = AR_RUNNING AND TIMER >= nextAt THEN
        nextAt = TIMER
        GameTick
        nextAt = nextAt + arcPeriod
      ENDIF
      IF arcDirty AND arcState = AR_RUNNING THEN ArcGameFrame
      PAUSE 2
    LOOP
    IF arcPoints > arcBest(arcDiff) THEN
      arcBest(arcDiff) = arcPoints
      arcNewBest = 1
    ENDIF
    IF arcState = AR_LOST THEN
      ArcResult
    ENDIF
    keepPlaying = arcState = AR_REPLAY
  LOOP
END SUB

SUB ArcGameFrame
  GameFrame
  FRAMEBUFFER COPY F,N
  arcDirty = 0
END SUB

SUB ArcPause
  LOCAL choice, keyIn$, canResumeAt
  canResumeAt = TIMER + 260
  choice = 0
  DO
    ArcTitle GAME_TITLE$ + " / PAUZA", C_YELLOW
    ArcRow 21, "WZNOW", choice = 0, C_CYAN
    ArcRow 35, "OD NOWA", choice = 1, C_CYAN
    ArcRow 49, "MENU GRY", choice = 2, C_CYAN
    ArcFooter "W/S  ENTER   P WZNOW"
    FRAMEBUFFER COPY F,N
    keyIn$ = ArcWaitKey$()
    SELECT CASE keyIn$
      CASE "W"
        choice = (choice + 2) MOD 3
      CASE "S"
        choice = (choice + 1) MOD 3
      CASE "P"
        IF TIMER >= canResumeAt THEN EXIT SUB
      CASE "M", "X", CHR$(27)
        arcState = AR_MENU
        EXIT SUB
      CASE CHR$(13), " "
        IF choice = 1 THEN arcState = AR_REPLAY
        IF choice = 2 THEN arcState = AR_MENU
        EXIT SUB
    END SELECT
  LOOP
END SUB

SUB ArcResult
  LOCAL choice, keyIn$
  choice = 0
  DO
    ArcTitle GAME_TITLE$ + " / WYNIK", GAME_INK
    ArcText 4, 17, "KONIEC GRY", C_ORANGE
    IF arcNewBest THEN ArcText 83, 17, "NOWY REKORD", C_YELLOW
    ArcText 4, 28, "PUNKTY: " + STR$(arcPoints), C_WHITE
    ArcRow 42, "ZAGRAJ PONOWNIE", choice = 0, C_CYAN
    ArcRow 55, "MENU GRY", choice = 1, C_CYAN
    ArcFooter "W/S  ENTER   M MENU GRY"
    FRAMEBUFFER COPY F,N
    keyIn$ = ArcWaitKey$()
    SELECT CASE keyIn$
      CASE "W", "S"
        choice = 1 - choice
      CASE "M", "X", CHR$(27)
        arcState = AR_MENU
        EXIT SUB
      CASE CHR$(13), " "
        IF choice = 0 THEN
          arcState = AR_REPLAY
        ELSE
          arcState = AR_MENU
        ENDIF
        EXIT SUB
    END SELECT
  LOOP
END SUB

SUB ArcHud(caption$, ink)
  BOX 0, 0, 160, 12, 0, C_BLACK, C_BLACK
  ArcText 4, 1, caption$, ink
  LINE 3, 11, 156, 11, 1, C_BLUE
END SUB

' Przycinanie ruchomych sprite'ow do pola rozgrywki.
SUB ArcBox(atX, atY, wide, high, ink)
  LOCAL leftX, topY, rightX, bottomY
  leftX = MAX(0, atX)
  topY = MAX(13, atY)
  rightX = MIN(159, atX + wide - 1)
  bottomY = MIN(77, atY + high - 1)
  IF leftX > rightX OR topY > bottomY THEN EXIT SUB
  BOX leftX, topY, rightX - leftX + 1, bottomY - topY + 1, 0, ink, ink
END SUB

SUB GameStart
  tankDx(1) = 1
  tankDx(3) = -1
  tankDy(0) = -1
  tankDy(2) = 1
  tankMoveEvery = 5 - arcDiff
  TankWave
END SUB

SUB TankWave
  LOCAL gx, gy, wallX, enemyNo
  arcPeriod = 120 - 10 * arcDiff - 2 * (arcLevel - 1)
  IF arcPeriod < 70 THEN arcPeriod = 70
  FOR gy = 0 TO 8
    FOR gx = 0 TO 21
      tankWall(gx, gy) = 0
    NEXT gx
  NEXT gy
  FOR gx = 0 TO 2
    wallX = 3 + 7 * gx
    tankWall(wallX, 3) = 1
    tankWall(wallX + 1, 3) = 1
    tankWall(wallX, 4) = 1
    tankWall(wallX + 2, 5) = 1
    tankWall(wallX + 3, 5) = 1
    IF arcLevel MOD 2 THEN tankWall(wallX + 1, 6) = 1
  NEXT gx

  tankRemaining = 1 + arcDiff + INT((arcLevel - 1) / 3)
  IF tankRemaining > 4 THEN tankRemaining = 4
  FOR enemyNo = 1 TO 4
    tankLive(enemyNo) = 0
    tankEx(enemyNo) = 5 * enemyNo - 2
    tankEy(enemyNo) = 1 + enemyNo MOD 2
    tankEd(enemyNo) = 2
    IF enemyNo <= tankRemaining THEN tankLive(enemyNo) = 1
    tankShot(enemyNo) = 0
  NEXT enemyNo

  tankShot(0) = 0
  tankX = 10
  tankY = 7
  tankDir = 0
  tankClock = 0
  tankShield = 0
END SUB

FUNCTION TankEnemyAt(gx, gy)
  LOCAL enemyNo
  TankEnemyAt = 0
  FOR enemyNo = 1 TO 4
    IF tankLive(enemyNo) AND tankEx(enemyNo) = gx AND tankEy(enemyNo) = gy THEN
      TankEnemyAt = enemyNo
      EXIT FUNCTION
    ENDIF
  NEXT enemyNo
END FUNCTION

FUNCTION TankOpen(gx, gy)
  TankOpen = 0
  IF gx < 0 OR gx > 21 OR gy < 0 OR gy > 8 THEN EXIT FUNCTION
  IF tankWall(gx, gy) THEN EXIT FUNCTION
  IF TankEnemyAt(gx, gy) THEN EXIT FUNCTION
  IF gx = tankX AND gy = tankY THEN EXIT FUNCTION
  TankOpen = 1
END FUNCTION

SUB TankFire(shotNo)
  IF tankShot(shotNo) THEN EXIT SUB
  IF shotNo = 0 THEN
    tankBx(0) = tankX
    tankBy(0) = tankY
    tankBd(0) = tankDir
  ELSE
    tankBx(shotNo) = tankEx(shotNo)
    tankBy(shotNo) = tankEy(shotNo)
    tankBd(shotNo) = tankEd(shotNo)
  ENDIF
  tankShot(shotNo) = 1
END SUB

SUB GameKey(keyIn$)
  LOCAL gx, gy, moveDir, shotNo
  SELECT CASE keyIn$
    CASE "W"
      moveDir = 0
    CASE "D"
      moveDir = 1
    CASE "S"
      moveDir = 2
    CASE "A"
      moveDir = 3
    CASE " "
      TankFire 0
      EXIT SUB
    CASE ELSE
      EXIT SUB
  END SELECT

  tankDir = moveDir
  gx = tankX + tankDx(moveDir)
  gy = tankY + tankDy(moveDir)
  IF TankOpen(gx, gy) THEN
    tankX = gx
    tankY = gy
    FOR shotNo = 1 TO 4
      IF tankShot(shotNo) AND tankBx(shotNo) = gx AND tankBy(shotNo) = gy THEN
        tankShot(shotNo) = 0
        TankDamage
      ENDIF
    NEXT shotNo
  ENDIF
  arcDirty = 1
END SUB

SUB TankDamage
  IF tankShield > 0 OR arcState = AR_LOST THEN EXIT SUB
  arcLives = arcLives - 1
  IF arcLives = 0 THEN
    arcState = AR_LOST
  ELSE
    tankShield = 10
  ENDIF
END SUB

SUB TankKill(enemyNo)
  tankLive(enemyNo) = 0
  tankRemaining = tankRemaining - 1
  arcPoints = arcPoints + 100
  tankShot(0) = 0
END SUB

SUB TankAdvanceShot(shotNo)
  LOCAL gx, gy, enemyNo
  IF tankShot(shotNo) = 0 THEN EXIT SUB
  gx = tankBx(shotNo) + tankDx(tankBd(shotNo))
  gy = tankBy(shotNo) + tankDy(tankBd(shotNo))
  IF gx < 0 OR gx > 21 OR gy < 0 OR gy > 8 THEN
    tankShot(shotNo) = 0
    EXIT SUB
  ENDIF

  IF tankWall(gx, gy) THEN
    tankWall(gx, gy) = 0
    tankShot(shotNo) = 0
    EXIT SUB
  ENDIF
  IF shotNo = 0 THEN
    enemyNo = TankEnemyAt(gx, gy)
    IF enemyNo > 0 THEN
      TankKill enemyNo
      EXIT SUB
    ENDIF
  ELSE
    IF gx = tankX AND gy = tankY THEN
      tankShot(shotNo) = 0
      TankDamage
      EXIT SUB
    ENDIF
  ENDIF
  tankBx(shotNo) = gx
  tankBy(shotNo) = gy
END SUB

SUB TankEnemyMove(enemyNo)
  LOCAL ax, ay, gx, gy, moveDir, firstDir, attempt
  ax = tankX - tankEx(enemyNo)
  ay = tankY - tankEy(enemyNo)

  IF ABS(ax) > ABS(ay) THEN
    firstDir = 1
    IF ax < 0 THEN firstDir = 3
  ELSE
    firstDir = 2
    IF ay < 0 THEN firstDir = 0
  ENDIF
  IF ax = 0 OR ay = 0 THEN
    tankEd(enemyNo) = firstDir
    TankFire enemyNo
  ENDIF
  IF RND < 0.25 THEN firstDir = INT(RND * 4)
  FOR attempt = 0 TO 3
    moveDir = (firstDir + attempt) MOD 4
    gx = tankEx(enemyNo) + tankDx(moveDir)
    gy = tankEy(enemyNo) + tankDy(moveDir)
    IF TankOpen(gx, gy) THEN
      IF tankShot(0) AND tankBx(0) = gx AND tankBy(0) = gy THEN
        TankKill enemyNo
        EXIT SUB
      ENDIF
      tankEx(enemyNo) = gx
      tankEy(enemyNo) = gy
      tankEd(enemyNo) = moveDir
      EXIT FOR
    ENDIF
  NEXT attempt
  IF RND < 0.12 * arcDiff THEN TankFire enemyNo
END SUB

SUB GameTick
  LOCAL idx
  tankClock = tankClock + 1
  IF tankShield > 0 THEN tankShield = tankShield - 1

  TankAdvanceShot 0
  TankAdvanceShot 0
  FOR idx = 1 TO 4
    TankAdvanceShot idx
    IF arcState = AR_LOST THEN EXIT SUB
  NEXT idx
  IF tankRemaining = 0 THEN
    arcLevel = arcLevel + 1
    arcPoints = arcPoints + 50
    TankWave
  ELSE
    FOR idx = 1 TO 4
      IF tankLive(idx) AND (tankClock + idx) MOD tankMoveEvery = 0 THEN TankEnemyMove idx
    NEXT idx
  ENDIF
  arcDirty = 1
END SUB

SUB GameFrame
  LOCAL gx, gy, idx, atX, atY, heroInk
  CLS C_BLACK
  ArcHud "TANK " + STR$(arcPoints) + " Z" + STR$(arcLives) + " F" + STR$(arcLevel) + " E" + STR$(tankRemaining), C_GREEN
  BOX 2, 14, 156, 65, 1, C_BLUE, TANK_FLOOR
  FOR gy = 0 TO 8
    FOR gx = 0 TO 21
      atX = 3 + 7 * gx
      atY = 15 + 7 * gy
      IF tankWall(gx, gy) THEN
        BOX atX, atY, 7, 7, 0, TANK_WALL, TANK_WALL
        LINE atX, atY, atX + 6, atY, 1, TANK_LIGHT
        LINE atX, atY + 3, atX + 6, atY + 3, 1, TANK_FLOOR
        LINE atX + 3, atY, atX + 3, atY + 2, 1, TANK_FLOOR
        LINE atX + 1, atY + 4, atX + 1, atY + 6, 1, TANK_FLOOR
      ELSE
        IF (gx + gy) MOD 3 = 0 THEN PIXEL atX + 3, atY + 3, &H142C1C
      ENDIF
    NEXT gx
  NEXT gy

  FOR idx = 0 TO 4
    IF tankShot(idx) THEN
      atX = 6 + 7 * tankBx(idx)
      atY = 18 + 7 * tankBy(idx)
      heroInk = C_YELLOW
      IF idx > 0 THEN heroInk = C_ORANGE
      LINE atX, atY, atX - tankDx(tankBd(idx)), atY - tankDy(tankBd(idx)), 1, heroInk
    ENDIF
  NEXT idx
  FOR idx = 1 TO 4
    IF tankLive(idx) THEN TankSprite tankEx(idx), tankEy(idx), tankEd(idx), C_RED
  NEXT idx
  heroInk = C_GREEN
  IF tankShield MOD 2 THEN heroInk = C_CYAN
  TankSprite tankX, tankY, tankDir, heroInk
END SUB

SUB TankSprite(gx, gy, faceDir, ink)
  LOCAL atX, atY, centerX, centerY
  atX = 3 + 7 * gx
  atY = 15 + 7 * gy
  centerX = atX + 3
  centerY = atY + 3
  IF faceDir MOD 2 = 0 THEN
    BOX atX, atY + 1, 2, 5, 0, &H536774, &H536774
    BOX atX + 5, atY + 1, 2, 5, 0, &H536774, &H536774
    BOX atX + 2, atY + 1, 3, 5, 0, ink, ink
  ELSE
    BOX atX + 1, atY, 5, 2, 0, &H536774, &H536774
    BOX atX + 1, atY + 5, 5, 2, 0, &H536774, &H536774
    BOX atX + 1, atY + 2, 5, 3, 0, ink, ink
  ENDIF
  LINE centerX, centerY, centerX + 3 * tankDx(faceDir), centerY + 3 * tankDy(faceDir), 1, ink
  PIXEL centerX, centerY, C_WHITE
END SUB

DATA "WASD LUB STRZALKI: RUCH"
DATA "SPACJA: STRZAL"
DATA "BURZ CEGLANE OSLONY"
DATA "POKONAJ KOLEJNE FALE"
