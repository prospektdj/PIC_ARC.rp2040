' ARKANOID v1.0 PL - Pico Arcade, edycja samodzielna
' Waveshare RP2040-LCD-0.96 Rev 2.0 | PicoMite MMBasic 7.000057
' LCD 160x80 w poziomie, konsola USB (np. Tera Term).
' W/S lub strzalki: menu. ENTER: wybor. R: rekordy. X: wyjscie.

OPTION EXPLICIT
OPTION DEFAULT INTEGER
OPTION BASE 0

CONST C_BLACK = &H000000
CONST C_WHITE = &HFFFFFF
CONST C_CYAN = &H00FFFF
CONST C_BLUE = &H0055FF
CONST C_DARK = &H0000FF
CONST C_GREEN = &H00FF00
CONST C_YELLOW = &HFFFF00
CONST C_PINK = &HFF55FF
CONST C_LILAC = &HFFAAFF
CONST C_ORANGE = &HFF5500

CONST GAME_TITLE$ = "ARKANOID"
CONST GAME_INK = C_CYAN

CONST AR_RUNNING = 0
CONST AR_LOST = 1
CONST AR_WON = 2
CONST AR_MENU = 3
CONST AR_REPLAY = 4

DIM arcDiffName$(3), arcHelpLine$(3), arcBest(3)
DIM arcDiff, arcState, arcPoints, arcPeriod, arcDirty, arcNewBest
DIM arcLives, arcLevel, arcDrive, arcDriveUntil

DIM akBrick(39), akLeft, akPaddle, akHalf, akServe, akHit
DIM FLOAT akX, akY, akVX, akVY

IF MM.HRES <> 160 OR MM.VRES <> 80 THEN
  PRINT GAME_TITLE$ + ": wymagany skonfigurowany LCD 160x80."
  PRINT "Sprawdz wymiary poleceniem: PRINT MM.HRES, MM.VRES"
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

' Znak kierunku podtrzymuje ruch przez 140 ms.
SUB ArcMove(signOfMove)
  arcDrive = signOfMove
  arcDriveUntil = TIMER + 140
END SUB

SUB ArcText(atX, atY, caption$, ink)
  TEXT atX, atY, caption$, "LT", 7, 1, ink, -1
END SUB

SUB ArcCenter(atY, caption$, ink)
  TEXT 80, atY, caption$, "CT", 7, 1, ink, -1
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

SUB ArcBanner(atY, caption$, ink)
  BOX 24, atY, 112, 14, 1, C_BLUE, C_BLACK
  ArcCenter atY + 3, caption$, ink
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
    arcLives = 0
    arcLevel = 1
    arcDrive = 0
    arcDriveUntil = 0
    arcNewBest = 0
    ArkStart
    ArcGameFrame
    nextAt = TIMER + arcPeriod
    DO WHILE arcState = AR_RUNNING
      keyIn$ = ArcReadKey$()
      SELECT CASE keyIn$
        CASE "P"
          ArcPause
          IF arcState = AR_RUNNING THEN
            arcDrive = 0
            arcDriveUntil = 0
            ArcGameFrame
            nextAt = TIMER + arcPeriod
          ENDIF
        CASE "M", "X", CHR$(27)
          arcState = AR_MENU
        CASE ""
          ' Brak znaku. Czas symulacji jest niezalezny od klawiatury.
        CASE ELSE
          ArkKey keyIn$
      END SELECT
      IF arcState = AR_RUNNING AND TIMER >= nextAt THEN
        nextAt = TIMER
        IF nextAt > arcDriveUntil THEN arcDrive = 0
        ArkTick
        nextAt = nextAt + arcPeriod
      ENDIF
      IF arcDirty AND arcState = AR_RUNNING THEN ArcGameFrame
      PAUSE 2
    LOOP
    IF arcState = AR_LOST OR arcState = AR_WON THEN
      IF arcPoints > arcBest(arcDiff) THEN
        arcBest(arcDiff) = arcPoints
        arcNewBest = 1
      ENDIF
      ArcResult
    ENDIF
    keepPlaying = arcState = AR_REPLAY
  LOOP
END SUB

SUB ArcGameFrame
  ArkFrame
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
    IF arcState = AR_WON THEN
      ArcText 4, 17, "WYGRANA!", C_GREEN
    ELSE
      ArcText 4, 17, "KONIEC GRY", C_ORANGE
    ENDIF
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
      CASE CHR$(13)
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

' -- ARKANOID --------------------------------------------------------------

SUB ArkStart
  arcLives = 3
  akHalf = 12 - arcDiff
  arcPeriod = 27
  ArkStage
END SUB

SUB ArkStage
  LOCAL idx, atCol, atRow, patternId
  patternId = (arcLevel - 1) MOD 3
  akLeft = 0
  FOR idx = 0 TO 39
    atCol = idx MOD 10
    atRow = idx \ 10
    akBrick(idx) = 1
    SELECT CASE patternId
      CASE 0
        IF atRow = 0 AND arcDiff > 1 THEN akBrick(idx) = 2
      CASE 1
        IF (atCol + atRow) MOD 3 = 0 THEN akBrick(idx) = 0
        IF atRow = 1 AND akBrick(idx) THEN akBrick(idx) = 2
      CASE 2
        IF atCol < atRow OR atCol >= 10 - atRow THEN akBrick(idx) = 0
        IF atRow = 2 AND akBrick(idx) THEN akBrick(idx) = 2
    END SELECT
    IF akBrick(idx) THEN akLeft = akLeft + 1
  NEXT idx
  akPaddle = 80
  ArkDock
END SUB

SUB ArkDock
  akServe = 1
  akX = akPaddle
  akY = 70
  arcDirty = 1
END SUB

SUB ArkKey(keyIn$)
  SELECT CASE keyIn$
    CASE "A"
      ArcMove -1
    CASE "D"
      ArcMove 1
    CASE " ", CHR$(13)
      IF akServe THEN
        akServe = 0
        akVX = 1.32
        IF RND < 0.5 THEN akVX = -akVX
        akVY = -MIN(3.25, 1.95 + 0.18 * arcDiff + 0.11 * (arcLevel - 1))
        arcDirty = 1
      ENDIF
  END SELECT
END SUB

FUNCTION ArkBrickAt(probeX AS FLOAT, probeY AS FLOAT)
  LOCAL atCol, atRow, colLow, colHigh, rowLow, rowHigh, boxX, boxY, idx
  ArkBrickAt = -1
  IF probeY + 1 < 17 OR probeY - 1 > 38 OR probeX + 1 < 5 OR probeX - 1 > 152 THEN EXIT FUNCTION
  colLow = MAX(0, INT((probeX - 6) / 15))
  colHigh = MIN(9, INT((probeX - 4) / 15))
  rowLow = MAX(0, INT((probeY - 18) / 6))
  rowHigh = MIN(3, INT((probeY - 16) / 6))
  FOR atRow = rowLow TO rowHigh
    boxY = 17 + 6 * atRow
    FOR atCol = colLow TO colHigh
      idx = atRow * 10 + atCol
      IF akBrick(idx) THEN
        boxX = 5 + 15 * atCol
        IF probeX + 1 >= boxX AND probeX - 1 <= boxX + 12 AND probeY + 1 >= boxY AND probeY - 1 <= boxY + 3 THEN
          ArkBrickAt = idx
          EXIT FUNCTION
        ENDIF
      ENDIF
    NEXT atCol
  NEXT atRow
END FUNCTION

SUB ArkDamage(brickId)
  IF brickId = akHit THEN EXIT SUB
  akHit = brickId
  akBrick(brickId) = akBrick(brickId) - 1
  IF akBrick(brickId) = 0 THEN
    akLeft = akLeft - 1
    arcPoints = arcPoints + 25
  ELSE
    arcPoints = arcPoints + 10
  ENDIF
END SUB

SUB ArkTick
  LOCAL part, brickId, oldPaddle
  LOCAL FLOAT nextX, nextY, offsetBy, ballSpeed
  oldPaddle = akPaddle
  akPaddle = MAX(4 + akHalf, MIN(155 - akHalf, akPaddle + arcDrive * 3))
  IF akServe THEN
    akX = akPaddle
    IF akPaddle <> oldPaddle THEN arcDirty = 1
    EXIT SUB
  ENDIF

  arcDirty = 1
  akHit = -1
  FOR part = 1 TO 2
    nextX = akX + akVX / 2
    IF nextX < 4 OR nextX > 155 THEN
      nextX = MAX(4, MIN(155, nextX))
      akVX = -akVX
    ENDIF
    brickId = ArkBrickAt(nextX, akY)
    IF brickId >= 0 THEN
      ArkDamage brickId
      akVX = -akVX
    ELSE
      akX = nextX
    ENDIF

    nextY = akY + akVY / 2
    IF nextY < 15 THEN
      nextY = 15
      akVY = ABS(akVY)
    ENDIF
    IF akVY > 0 AND akY <= 72 AND nextY >= 72 AND ABS(akX - akPaddle) <= akHalf + 1 THEN
      offsetBy = MAX(-1, MIN(1, (akX - akPaddle) / akHalf))
      ballSpeed = MIN(3.75, 2.3 + 0.23 * arcDiff + 0.12 * (arcLevel - 1))
      akVX = offsetBy * ballSpeed + 0.25 * arcDrive
      IF ABS(akVX) < 0.58 THEN
        IF akVX < 0 THEN
          akVX = -0.58
        ELSE
          akVX = 0.58
        ENDIF
      ENDIF
      akVY = -MAX(1.65, ballSpeed - ABS(akVX) * 0.36)
      nextY = 71.8
    ENDIF
    brickId = ArkBrickAt(akX, nextY)
    IF brickId >= 0 THEN
      ArkDamage brickId
      akVY = -akVY
    ELSE
      akY = nextY
    ENDIF

    IF akLeft = 0 THEN
      arcPoints = arcPoints + 100
      arcLevel = arcLevel + 1
      ArkStage
      EXIT SUB
    ENDIF
    IF akY > 78 THEN
      arcLives = arcLives - 1
      IF arcLives = 0 THEN
        arcState = AR_LOST
      ELSE
        ArkDock
      ENDIF
      EXIT SUB
    ENDIF
  NEXT part
END SUB

SUB ArkFrame
  LOCAL idx, atX, atY, tileInk
  CLS C_BLACK
  ArcHud "ARK  " + STR$(arcPoints) + "  Z" + STR$(arcLives) + "  L" + STR$(arcLevel), C_CYAN
  LINE 2, 13, 2, 78, 1, C_BLUE
  LINE 157, 13, 157, 78, 1, C_BLUE
  FOR idx = 0 TO 39
    IF akBrick(idx) THEN
      atX = 5 + 15 * (idx MOD 10)
      atY = 17 + 6 * (idx \ 10)
      SELECT CASE idx \ 10
        CASE 0
          tileInk = C_ORANGE
        CASE 1
          tileInk = C_PINK
        CASE 2
          tileInk = C_YELLOW
        CASE 3
          tileInk = C_GREEN
      END SELECT
      BOX atX, atY, 13, 4, 0, tileInk, tileInk
      IF akBrick(idx) = 2 THEN LINE atX + 2, atY + 1, atX + 10, atY + 1, 1, C_WHITE
    ENDIF
  NEXT idx
  BOX akPaddle - akHalf, 73, 2 * akHalf + 1, 3, 0, C_CYAN, C_CYAN
  BOX INT(akX + 0.5) - 1, INT(akY + 0.5) - 1, 3, 3, 0, C_WHITE, C_WHITE
  IF akServe THEN ArcBanner 44, "SPACJA: START", C_YELLOW
END SUB

DATA "A/D LUB LEWO/PRAWO: RUCH"
DATA "SPACJA: WYSTRZEL PILKE"
DATA "KRAWEDZ ZMIENIA KAT"
DATA "BIALA RYSA: DWA TRAFIENIA"
