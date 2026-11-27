' FILL SHOOT v1.0 PL - Brick Game, Pico Arcade
' Waveshare RP2040-LCD-0.96 Rev 2.0 | PicoMite MMBasic 7.000057
' LCD 80x160 w pionie. Sterowanie w terminalu USB.
' W/S lub strzalki: menu. ENTER: wybor. R: rekordy. X: wyjscie.

OPTION EXPLICIT
OPTION DEFAULT INTEGER
OPTION BASE 0

CONST GAME_TITLE$ = "FILL SHOOT"
CONST GAME_MODE$ = "08 REVERSE"
CONST GAME_SHORT$ = "FILL"

CONST LCD_INK = &H26332B
CONST LCD_PAPER = &HC8D5A5
CONST LCD_GRID = &HA8B788
CONST LCD_SHADE = &H6E845F
CONST LCD_LIGHT = &HE5EBC7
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
CONST BR_PLAYER = 2
CONST BR_SHOT = 5

DIM brHelp$(5), brDiffName$(3), brBest(3)
DIM brCell(9, 19), brShown(9, 19)
DIM brDiff, brState, brPoints, brStage, brLives, brPeriod, brDirty, brNewBest
DIM brNote$
DIM fillField(9, 18)
DIM fillX, fillShotX, fillShotY, fillShotLive, fillLines, fillWait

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
    CASE BR_PLAYER
      BOX atX + 1, atY + 1, 5, 5, 1, LCD_INK, LCD_INK
      PIXEL atX + 3, atY + 3, LCD_LIGHT
    CASE BR_SHOT
      BOX atX + 2, atY + 2, 3, 3, 0, LCD_INK, LCD_INK
  END SELECT
END SUB

' Strzal leci do sufitu lub pod najblizszy klocek w swojej kolumnie.
' Pelny rzad znika, a pola pod nim przesuwaja sie w gore.
SUB GameStart
  LOCAL gx, gy
  FOR gy = 0 TO 18
    FOR gx = 0 TO 9
      fillField(gx, gy) = 0
    NEXT gx
  NEXT gy
  FOR gy = 0 TO 2
    FillNewRow gy
  NEXT gy
  fillX = 4
  fillShotLive = 0
  fillLines = 0
  brLives = -1
  brPeriod = 43
  FillResetWait
END SUB

SUB FillNewRow(gy)
  LOCAL gx, blocksLeft
  blocksLeft = 4 + brDiff
  FOR gx = 0 TO 9
    fillField(gx, gy) = 0
    IF RND * (10 - gx) < blocksLeft THEN
      fillField(gx, gy) = 1
      blocksLeft = blocksLeft - 1
    ENDIF
  NEXT gx
END SUB

SUB FillResetWait
  fillWait = 86 - 12 * brDiff - 4 * (brStage - 1)
  IF fillWait < 25 THEN fillWait = 25
END SUB

SUB GameKey(keyIn$)
  LOCAL oldX
  oldX = fillX
  SELECT CASE keyIn$
    CASE "A"
      IF fillX > 0 THEN fillX = fillX - 1
    CASE "D"
      IF fillX < 9 THEN fillX = fillX + 1
    CASE " ", "W"
      IF fillShotLive = 0 AND fillField(fillX, 18) = 0 THEN
        fillShotLive = 1
        fillShotX = fillX
        fillShotY = 18
        brDirty = 1
      ENDIF
  END SELECT
  IF fillX <> oldX THEN brDirty = 1
END SUB

SUB FillCommit
  LOCAL gx, gy
  fillField(fillShotX, fillShotY) = 1
  fillShotLive = 0
  FOR gx = 0 TO 9
    IF fillField(gx, fillShotY) = 0 THEN EXIT SUB
  NEXT gx

  FOR gy = fillShotY TO 17
    FOR gx = 0 TO 9
      fillField(gx, gy) = fillField(gx, gy + 1)
    NEXT gx
  NEXT gy
  FOR gx = 0 TO 9
    fillField(gx, 18) = 0
  NEXT gx
  fillLines = fillLines + 1
  brPoints = brPoints + 100
  brStage = 1 + INT(fillLines / 4)
END SUB

SUB FillAdvanceShot
  LOCAL stepNo
  FOR stepNo = 1 TO 3
    IF fillShotY = 0 THEN
      FillCommit
      EXIT SUB
    ENDIF
    IF fillField(fillShotX, fillShotY - 1) THEN
      FillCommit
      EXIT SUB
    ENDIF
    fillShotY = fillShotY - 1
  NEXT stepNo
END SUB

SUB FillPush
  LOCAL gx, gy
  FOR gx = 0 TO 9
    IF fillField(gx, 18) THEN
      brState = BR_LOST
      EXIT SUB
    ENDIF
  NEXT gx

  FOR gy = 18 TO 1 STEP -1
    FOR gx = 0 TO 9
      fillField(gx, gy) = fillField(gx, gy - 1)
    NEXT gx
  NEXT gy
  FillNewRow 0

  IF fillShotLive THEN
    fillShotY = fillShotY + 1
    IF fillShotY > 18 THEN fillShotLive = 0
  ENDIF
  FillResetWait
END SUB

SUB GameTick
  IF fillShotLive THEN
    FillAdvanceShot
    brDirty = 1
  ENDIF
  fillWait = fillWait - 1
  IF fillWait = 0 THEN
    FillPush
    brDirty = 1
  ENDIF
END SUB

SUB GamePaint
  LOCAL gx, gy
  FOR gy = 0 TO 18
    FOR gx = 0 TO 9
      IF fillField(gx, gy) THEN BrPut gx, gy, BR_BLOCK
    NEXT gx
  NEXT gy
  IF fillShotLive THEN BrPut fillShotX, fillShotY, BR_SHOT
  BrPut fillX, 19, BR_PLAYER
  brNote$ = "LIN:" + STR$(fillLines)
END SUB

DATA "A/D: RUCH", "SPACJA:", "STRZELAJ W", "LUKI RZEDOW", "+100 ZA LIN", "RZEDY W DOL"
