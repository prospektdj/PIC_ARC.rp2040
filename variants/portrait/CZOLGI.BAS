' CZOLGI v1.0 PL - Brick Game, Pico Arcade
' Waveshare RP2040-LCD-0.96 Rev 2.0 | PicoMite MMBasic 7.000057
' LCD 80x160 w pionie. Sterowanie w terminalu USB.
' W/S lub strzalki: menu. ENTER: wybor. R: rekordy. X: wyjscie.

OPTION EXPLICIT
OPTION DEFAULT INTEGER
OPTION BASE 0

CONST GAME_TITLE$ = "CZOLGI"
CONST GAME_MODE$ = "04 TANKS"
CONST GAME_SHORT$ = ""

CONST LCD_INK = &H26332B
CONST LCD_PAPER = &HC8D5A5
CONST LCD_GRID = &HA8B788
CONST LCD_SHADE = &H6E845F
CONST LCD_LIGHT = &HE5EBC7
CONST LCD_RUST = &H87412E
CONST UI_BG = &H19251F
CONST UI_ROW = &H35483A
CONST UI_LINE = &H63765E
CONST UI_TEXT = &HEDF1CE
CONST UI_MARK = &HD8ED9C

CONST BR_RUN = 0
CONST BR_LOST = 1
CONST BR_MENU = 2
CONST BR_AGAIN = 3

CONST BR_EMPTY = 0
CONST BR_BLOCK = 1
CONST BR_SHOT = 5
CONST BR_HAZARD = 6

DIM brHelp$(5), brDiffName$(3), brBest(3)
DIM brCell(9, 19), brShown(9, 19)
DIM brDiff, brState, brPoints, brStage, brLives, brPeriod, brDirty, brNewBest
DIM brNote$
DIM tankWall(9, 19), tankDx(3), tankDy(3)
DIM tankEx(4), tankEy(4), tankEd(4), tankLive(4)
DIM tankBx(4), tankBy(4), tankBd(4), tankShot(4)
DIM tankX, tankY, tankDir, tankClock, tankShield, tankRemaining, tankMoveEvery

IF MM.HRES <> 80 OR MM.VRES <> 160 THEN
  PRINT GAME_TITLE$ + ": wymagany LCD w pionie 80x160."
  PRINT "Sprawdz wymiary: PRINT MM.HRES, MM.VRES"
  PRINT "Ustawienie wyswietlacza opisano w START_PL.txt."
  END
ENDIF

BrInit
RANDOMIZE TIMER
FRAMEBUFFER CREATE
FRAMEBUFFER WRITE F
BrMainMenu
FRAMEBUFFER WRITE N
FRAMEBUFFER CLOSE F
CLS RGB(BLACK)
PRINT GAME_TITLE$ + " - koniec."
END

SUB BrInit
  LOCAL helpNo
  brDiff = 2
  brDiffName$(1) = "LATWY"
  brDiffName$(2) = "NORMALNY"
  brDiffName$(3) = "TRUDNY"
  FOR helpNo = 0 TO 5
    READ brHelp$(helpNo)
  NEXT helpNo
END SUB

FUNCTION BrKey$()
  LOCAL rawKey$
  rawKey$ = INKEY$
  BrKey$ = ""
  IF rawKey$ = "" THEN EXIT FUNCTION
  SELECT CASE ASC(rawKey$)
    CASE 10, 13
      BrKey$ = CHR$(13)
    CASE 128
      BrKey$ = "W"
    CASE 129
      BrKey$ = "S"
    CASE 130
      BrKey$ = "A"
    CASE 131
      BrKey$ = "D"
    CASE ELSE
      BrKey$ = UCASE$(rawKey$)
  END SELECT
END FUNCTION

FUNCTION BrWait$()
  LOCAL keyIn$
  DO
    keyIn$ = BrKey$()
    IF keyIn$ <> "" THEN EXIT DO
    PAUSE 8
  LOOP
  BrWait$ = keyIn$
END FUNCTION

SUB BrCenter(atY, words$, ink)
  TEXT 40, atY, words$, "CT", 7, 1, ink, -1
END SUB

SUB BrShell(page$)
  CLS UI_BG
  BOX 2, 2, 76, 156, 1, UI_LINE, -1
  BrCenter 8, "BRICK GAME", UI_MARK
  BrCenter 21, GAME_TITLE$, UI_TEXT
  LINE 8, 34, 71, 34, 1, UI_LINE
  BrCenter 40, page$, UI_MARK
END SUB

SUB BrRow(atY, words$, selected)
  IF selected THEN
    BOX 5, atY - 2, 70, 12, 0, UI_ROW, UI_ROW
    TEXT 6, atY, ">", "LT", 7, 1, UI_MARK, -1
  ENDIF
  TEXT 13, atY, words$, "LT", 7, 1, UI_TEXT, -1
END SUB

SUB BrMainMenu
  LOCAL choice, keyIn$
  choice = 0
  DO
    BrShell GAME_MODE$
    BrRow 57, "GRAJ", choice = 0
    BrRow 72, "INSTRUKCJA", choice = 1
    BrRow 87, "POZIOM", choice = 2
    BrRow 102, "WYJSCIE", choice = 3
    BrCenter 121, brDiffName$(brDiff), UI_MARK
    BrCenter 136, "W/S  ENTER", UI_TEXT
    BrCenter 147, "R REK.  X", UI_TEXT
    FRAMEBUFFER COPY F,N
    keyIn$ = BrWait$()
    SELECT CASE keyIn$
      CASE "W"
        choice = (choice + 3) MOD 4
      CASE "S"
        choice = (choice + 1) MOD 4
      CASE "H"
        BrHelpPage
      CASE "R"
        BrScores
      CASE "X", CHR$(27)
        EXIT SUB
      CASE "A"
        IF choice = 2 THEN brDiff = (brDiff + 1) MOD 3 + 1
      CASE "D"
        IF choice = 2 THEN brDiff = brDiff MOD 3 + 1
      CASE CHR$(13), " "
        SELECT CASE choice
          CASE 0
            BrPlay
          CASE 1
            BrHelpPage
          CASE 2
            brDiff = brDiff MOD 3 + 1
          CASE 3
            EXIT SUB
        END SELECT
    END SELECT
  LOOP
END SUB

SUB BrHelpPage
  LOCAL helpNo, keyIn$
  BrShell "STEROWANIE"
  FOR helpNo = 0 TO 5
    BrCenter 54 + 11 * helpNo, brHelp$(helpNo), UI_TEXT
  NEXT helpNo
  BrCenter 121, "P: PAUZA", UI_TEXT
  BrCenter 132, "M: MENU", UI_TEXT
  BrCenter 146, "ENTER: WROC", UI_MARK
  FRAMEBUFFER COPY F,N
  DO
    keyIn$ = BrWait$()
    SELECT CASE keyIn$
      CASE CHR$(13), CHR$(27), " ", "H", "M"
        EXIT SUB
    END SELECT
  LOOP
END SUB

SUB BrScores
  LOCAL idx, atY, keyIn$
  BrShell "REKORDY"
  FOR idx = 1 TO 3
    atY = 53 + 25 * (idx - 1)
    BrRow atY, brDiffName$(idx), idx = brDiff
    BrCenter atY + 11, STR$(brBest(idx)), UI_MARK
  NEXT idx
  BrCenter 132, "TEJ SESJI", UI_TEXT
  BrCenter 146, "ENTER: WROC", UI_MARK
  FRAMEBUFFER COPY F,N
  DO
    keyIn$ = BrWait$()
    SELECT CASE keyIn$
      CASE CHR$(13), CHR$(27), " ", "R", "M"
        EXIT SUB
    END SELECT
  LOOP
END SUB

SUB BrPlay
  LOCAL keyIn$, nextAt
  DO
    brState = BR_RUN
    brPoints = 0
    brStage = 1
    brLives = 3
    brNote$ = ""
    GameStart
    BrGameScreen
    nextAt = TIMER + brPeriod

    DO WHILE brState = BR_RUN
      keyIn$ = BrKey$()
      SELECT CASE keyIn$
        CASE "P"
          BrPauseMenu
          IF brState = BR_RUN THEN
            BrGameScreen
            nextAt = TIMER + brPeriod
          ENDIF
        CASE "M", CHR$(27)
          brState = BR_MENU
        CASE ELSE
          IF keyIn$ <> "" THEN GameKey keyIn$
      END SELECT
      IF brState <> BR_RUN THEN EXIT DO
      IF TIMER >= nextAt THEN
        GameTick
        nextAt = TIMER + brPeriod
      ENDIF
      IF brDirty AND brState = BR_RUN THEN BrGameFrame
      PAUSE 8
    LOOP

    brNewBest = 0
    IF brPoints > brBest(brDiff) THEN
      brBest(brDiff) = brPoints
      brNewBest = 1
    ENDIF
    IF brState = BR_LOST THEN BrResult
    IF brState <> BR_AGAIN THEN EXIT SUB
  LOOP
END SUB

SUB BrPauseMenu
  LOCAL choice, keyIn$
  choice = 0
  DO
    BrShell "PAUZA"
    BrRow 62, "WZNOW", choice = 0
    BrRow 79, "OD NOWA", choice = 1
    BrRow 96, "MENU GRY", choice = 2
    BrCenter 136, "W/S  ENTER", UI_TEXT
    BrCenter 147, "P: WZNOW", UI_MARK
    FRAMEBUFFER COPY F,N
    keyIn$ = BrWait$()
    SELECT CASE keyIn$
      CASE "W"
        choice = (choice + 2) MOD 3
      CASE "S"
        choice = (choice + 1) MOD 3
      CASE "P"
        EXIT SUB
      CASE "M", CHR$(27)
        brState = BR_MENU
        EXIT SUB
      CASE CHR$(13), " "
        IF choice = 1 THEN brState = BR_AGAIN
        IF choice = 2 THEN brState = BR_MENU
        EXIT SUB
    END SELECT
  LOOP
END SUB

SUB BrResult
  LOCAL choice, keyIn$
  choice = 0
  DO
    BrShell "KONIEC GRY"
    BrCenter 57, "WYNIK", UI_TEXT
    BrCenter 70, STR$(brPoints), UI_MARK
    IF brNewBest THEN BrCenter 83, "NOWY REKORD", UI_MARK
    BrRow 102, "OD NOWA", choice = 0
    BrRow 118, "MENU GRY", choice = 1
    BrCenter 146, "W/S  ENTER", UI_TEXT
    FRAMEBUFFER COPY F,N
    keyIn$ = BrWait$()
    SELECT CASE keyIn$
      CASE "W", "S"
        choice = 1 - choice
      CASE CHR$(13), " "
        brState = BR_AGAIN
        IF choice = 1 THEN brState = BR_MENU
        EXIT SUB
      CASE "M", "X", CHR$(27)
        brState = BR_MENU
        EXIT SUB
    END SELECT
  LOOP
END SUB

SUB BrGameScreen
  LOCAL gx, gy
  CLS LCD_PAPER
  BOX 4, 17, 72, 142, 1, LCD_INK, -1
  FOR gy = 0 TO 19
    FOR gx = 0 TO 9
      brShown(gx, gy) = -1
    NEXT gx
  NEXT gy
  BrGameFrame
END SUB

SUB BrGameFrame
  LOCAL gx, gy, tileNo, lives$
  FOR gy = 0 TO 19
    FOR gx = 0 TO 9
      brCell(gx, gy) = BR_EMPTY
    NEXT gx
  NEXT gy
  GamePaint

  FOR gy = 0 TO 19
    FOR gx = 0 TO 9
      tileNo = brCell(gx, gy)
      IF tileNo <> brShown(gx, gy) THEN
        BrDrawTile 5 + 7 * gx, 18 + 7 * gy, tileNo
        brShown(gx, gy) = tileNo
      ENDIF
    NEXT gx
  NEXT gy

  BOX 0, 0, 80, 16, 0, LCD_PAPER, LCD_PAPER
  TEXT 4, 0, "P:" + STR$(brPoints), "LT", 7, 1, LCD_INK, -1
  TEXT 76, 0, "L" + STR$(brStage), "RT", 7, 1, LCD_INK, -1
  lives$ = GAME_SHORT$
  IF brLives >= 0 THEN lives$ = "Z:" + STR$(brLives)
  TEXT 4, 8, lives$, "LT", 7, 1, LCD_INK, -1
  TEXT 76, 8, brNote$, "RT", 7, 1, LCD_INK, -1
  FRAMEBUFFER COPY F,N
  brDirty = 0
END SUB

SUB BrPut(gx, gy, tileNo)
  IF gx < 0 OR gx > 9 OR gy < 0 OR gy > 19 THEN EXIT SUB
  brCell(gx, gy) = tileNo
END SUB

SUB BrDrawTile(atX, atY, tileNo)
  BOX atX, atY, 7, 7, 0, LCD_PAPER, LCD_PAPER
  SELECT CASE tileNo
    CASE BR_EMPTY
      BOX atX + 1, atY + 1, 5, 5, 1, LCD_GRID, -1
    CASE BR_BLOCK
      BOX atX + 1, atY + 1, 5, 5, 1, LCD_INK, LCD_SHADE
    CASE BR_SHOT
      BOX atX + 2, atY + 2, 3, 3, 0, LCD_INK, LCD_INK
    CASE BR_HAZARD
      BOX atX + 2, atY + 2, 3, 3, 0, LCD_RUST, LCD_RUST
    CASE ELSE
      TankGlyph atX, atY, tileNo
  END SELECT
END SUB

' Kierunki: 0 - gora, 1 - prawo, 2 - dol, 3 - lewo.
SUB GameStart
  tankDx(1) = 1
  tankDx(3) = -1
  tankDy(0) = -1
  tankDy(2) = 1
  tankMoveEvery = 5 - brDiff
  TankWave
END SUB

SUB TankWave
  LOCAL gx, gy, wallX, enemyNo
  brPeriod = 120 - 10 * brDiff - 2 * (brStage - 1)
  IF brPeriod < 70 THEN brPeriod = 70
  FOR gy = 0 TO 19
    FOR gx = 0 TO 9
      tankWall(gx, gy) = 0
    NEXT gx
  NEXT gy
  FOR gy = 6 TO 14 STEP 4
    wallX = 1 + (brStage + gy) MOD 3
    tankWall(wallX, gy) = 1
    tankWall(wallX + 1, gy) = 1
    tankWall(9 - wallX, gy + 1) = 1
    tankWall(8 - wallX, gy + 1) = 1
  NEXT gy

  tankRemaining = 1 + brDiff + INT((brStage - 1) / 3)
  IF tankRemaining > 4 THEN tankRemaining = 4
  FOR enemyNo = 1 TO 4
    tankLive(enemyNo) = 0
    tankEx(enemyNo) = 2 * enemyNo - 1
    tankEy(enemyNo) = 1 + enemyNo MOD 2
    tankEd(enemyNo) = 2
    IF enemyNo <= tankRemaining THEN tankLive(enemyNo) = 1
    tankShot(enemyNo) = 0
  NEXT enemyNo

  tankShot(0) = 0
  tankX = 4
  tankY = 18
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
  IF gx < 0 OR gx > 9 OR gy < 0 OR gy > 19 THEN EXIT FUNCTION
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
  brDirty = 1
END SUB

SUB TankDamage
  IF tankShield > 0 OR brState = BR_LOST THEN EXIT SUB
  brLives = brLives - 1
  IF brLives = 0 THEN
    brState = BR_LOST
  ELSE
    tankShield = 10
  ENDIF
END SUB

SUB TankKill(enemyNo)
  tankLive(enemyNo) = 0
  tankRemaining = tankRemaining - 1
  brPoints = brPoints + 100
  tankShot(0) = 0
END SUB

SUB TankAdvanceShot(shotNo)
  LOCAL gx, gy, enemyNo
  IF tankShot(shotNo) = 0 THEN EXIT SUB
  gx = tankBx(shotNo) + tankDx(tankBd(shotNo))
  gy = tankBy(shotNo) + tankDy(tankBd(shotNo))
  IF gx < 0 OR gx > 9 OR gy < 0 OR gy > 19 THEN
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
  IF RND < 0.12 * brDiff THEN TankFire enemyNo
END SUB

SUB GameTick
  LOCAL idx
  tankClock = tankClock + 1
  IF tankShield > 0 THEN tankShield = tankShield - 1

  TankAdvanceShot 0
  TankAdvanceShot 0
  FOR idx = 1 TO 4
    TankAdvanceShot idx
    IF brState = BR_LOST THEN EXIT SUB
  NEXT idx
  IF tankRemaining = 0 THEN
    brStage = brStage + 1
    brPoints = brPoints + 50
    TankWave
  ELSE
    FOR idx = 1 TO 4
      IF tankLive(idx) AND (tankClock + idx) MOD tankMoveEvery = 0 THEN TankEnemyMove idx
    NEXT idx
  ENDIF
  brDirty = 1
END SUB

SUB GamePaint
  LOCAL gx, gy, idx, heroTile
  FOR gy = 0 TO 19
    FOR gx = 0 TO 9
      IF tankWall(gx, gy) THEN BrPut gx, gy, BR_BLOCK
    NEXT gx
  NEXT gy
  IF tankShot(0) THEN BrPut tankBx(0), tankBy(0), BR_SHOT
  FOR idx = 1 TO 4
    IF tankShot(idx) THEN BrPut tankBx(idx), tankBy(idx), BR_HAZARD
    IF tankLive(idx) THEN BrPut tankEx(idx), tankEy(idx), 14 + tankEd(idx)
  NEXT idx
  heroTile = 10 + tankDir
  IF tankShield MOD 2 THEN heroTile = 18 + tankDir
  BrPut tankX, tankY, heroTile
  brNote$ = "WROG:" + STR$(tankRemaining)
END SUB

SUB TankGlyph(atX, atY, tileNo)
  LOCAL faceDir, toneInk, centerX, centerY
  faceDir = (tileNo - 10) MOD 4
  toneInk = LCD_INK
  IF tileNo >= 14 AND tileNo <= 17 THEN toneInk = LCD_RUST
  IF tileNo >= 18 THEN toneInk = LCD_SHADE
  centerX = atX + 3
  centerY = atY + 3

  IF faceDir MOD 2 = 0 THEN
    BOX atX + 1, atY + 2, 1, 4, 0, toneInk, toneInk
    BOX atX + 5, atY + 2, 1, 4, 0, toneInk, toneInk
  ELSE
    BOX atX + 2, atY + 1, 4, 1, 0, toneInk, toneInk
    BOX atX + 2, atY + 5, 4, 1, 0, toneInk, toneInk
  ENDIF
  BOX atX + 2, atY + 2, 3, 3, 0, toneInk, toneInk
  LINE centerX, centerY, centerX + 3 * tankDx(faceDir), centerY + 3 * tankDy(faceDir), 1, toneInk
  PIXEL centerX, centerY, LCD_LIGHT
END SUB

DATA "WASD: RUCH", "SPACJA:", "STRZAL", "BURZ MURY", "ROZBIJ FALE", "MASZ 3 ZYCIA"
