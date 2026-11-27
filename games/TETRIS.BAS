' TETRIS v1.0 PL - Pico Arcade, edycja samodzielna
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
CONST C_RED = &HFF0000
CONST C_PINK = &HFF55FF
CONST C_LILAC = &HFFAAFF
CONST C_ORANGE = &HFF5500

CONST GAME_TITLE$ = "TETRIS"
CONST GAME_INK = C_ORANGE

CONST AR_RUNNING = 0
CONST AR_LOST = 1
CONST AR_WON = 2
CONST AR_MENU = 3
CONST AR_REPLAY = 4

CONST TET_X = 64
CONST TET_Y = 15

DIM arcDiffName$(3), arcHelpLine$(3), arcBest(3)
DIM arcDiff, arcState, arcPoints, arcPeriod, arcDirty, arcNewBest
DIM arcLevel
DIM arcDX(3)

DIM ttBoard(9, 19), ttDX(6, 3, 3), ttDY(6, 3, 3)
DIM ttInk(6), ttBag(6), ttKickX(5), ttKickY(5), ttValue(4)
DIM ttBagAt, ttKind, ttNext, ttX, ttY, ttRot
DIM ttLines, ttFall, ttLock, ttResets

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
  arcDX(0) = 1
  arcDX(2) = -1
  FOR rowNo = 0 TO 3
    READ arcHelpLine$(rowNo)
  NEXT rowNo
  TetReadShapes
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

FUNCTION ArcDir(keyIn$)
  ArcDir = -1
  SELECT CASE keyIn$
    CASE "D"
      ArcDir = 0
    CASE "S"
      ArcDir = 1
    CASE "A"
      ArcDir = 2
    CASE "W"
      ArcDir = 3
  END SELECT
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
    arcNewBest = 0
    TetStart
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
        CASE ""
          ' Brak znaku. Czas symulacji jest niezalezny od klawiatury.
        CASE ELSE
          TetKey keyIn$
      END SELECT
      IF arcState = AR_RUNNING AND TIMER >= nextAt THEN
        nextAt = TIMER
        TetTick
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
  TetFrame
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

' -- TETRIS ----------------------------------------------------------------

SUB TetReadShapes
  LOCAL kind, rotation, idx, shape$
  FOR kind = 0 TO 6
    FOR rotation = 0 TO 3
      READ shape$
      FOR idx = 0 TO 3
        ttDX(kind, rotation, idx) = VAL(MID$(shape$, idx * 2 + 1, 1))
        ttDY(kind, rotation, idx) = VAL(MID$(shape$, idx * 2 + 2, 1))
      NEXT idx
    NEXT rotation
  NEXT kind
  ttInk(0) = C_CYAN
  ttInk(1) = C_YELLOW
  ttInk(2) = C_PINK
  ttInk(3) = C_GREEN
  ttInk(4) = C_RED
  ttInk(5) = C_BLUE
  ttInk(6) = C_ORANGE
  ttKickX(1) = -1
  ttKickX(2) = 1
  ttKickX(3) = -2
  ttKickX(4) = 2
  ttKickY(5) = -1
  ttValue(1) = 100
  ttValue(2) = 300
  ttValue(3) = 500
  ttValue(4) = 800
END SUB

SUB TetStart
  LOCAL atX, atY
  FOR atY = 0 TO 19
    FOR atX = 0 TO 9
      ttBoard(atX, atY) = 0
    NEXT atX
  NEXT atY
  arcPeriod = 32
  ttLines = 0
  ttBagAt = 7
  ttNext = TetBagDraw()
  TetSpawn
END SUB

FUNCTION TetBagDraw()
  LOCAL idx, pick, tempKind
  IF ttBagAt = 7 THEN
    FOR idx = 0 TO 6
      ttBag(idx) = idx
    NEXT idx
    FOR idx = 6 TO 1 STEP -1
      pick = INT(RND * (idx + 1))
      tempKind = ttBag(idx)
      ttBag(idx) = ttBag(pick)
      ttBag(pick) = tempKind
    NEXT idx
    ttBagAt = 0
  ENDIF
  TetBagDraw = ttBag(ttBagAt)
  ttBagAt = ttBagAt + 1
END FUNCTION

SUB TetSpawn
  ttKind = ttNext
  ttNext = TetBagDraw()
  ttX = 3
  ttY = -1
  ttRot = 0
  ttFall = 0
  ttLock = 0
  ttResets = 0
  IF TetFits(ttX, ttY, ttRot) = 0 THEN arcState = AR_LOST
  arcDirty = 1
END SUB

FUNCTION TetFits(baseX, baseY, rotation)
  LOCAL idx, atX, atY
  TetFits = 0
  FOR idx = 0 TO 3
    atX = baseX + ttDX(ttKind, rotation, idx)
    atY = baseY + ttDY(ttKind, rotation, idx)
    IF atX < 0 OR atX > 9 OR atY > 19 THEN EXIT FUNCTION
    IF atY >= 0 THEN
      IF ttBoard(atX, atY) THEN EXIT FUNCTION
    ENDIF
  NEXT idx
  TetFits = 1
END FUNCTION

FUNCTION TetGhostY()
  LOCAL landing
  landing = ttY
  DO WHILE TetFits(ttX, landing + 1, ttRot)
    landing = landing + 1
  LOOP
  TetGhostY = landing
END FUNCTION

SUB TetResetLock
  IF ttLock > 0 AND ttResets < 8 THEN
    ttLock = 0
    ttResets = ttResets + 1
  ENDIF
END SUB

SUB TetRotate(turnBy)
  LOCAL rotation, kick, nextX, nextY
  IF ttKind = 1 THEN EXIT SUB
  rotation = (ttRot + turnBy + 4) MOD 4
  FOR kick = 0 TO 5
    nextX = ttX + ttKickX(kick)
    nextY = ttY + ttKickY(kick)
    IF TetFits(nextX, nextY, rotation) THEN
      ttX = nextX
      ttY = nextY
      ttRot = rotation
      TetResetLock
      arcDirty = 1
      EXIT SUB
    ENDIF
  NEXT kick
END SUB

SUB TetKey(keyIn$)
  LOCAL nextX, landAt
  SELECT CASE keyIn$
    CASE "A", "D"
      nextX = ttX + arcDX(ArcDir(keyIn$))
      IF TetFits(nextX, ttY, ttRot) THEN
        ttX = nextX
        TetResetLock
        arcDirty = 1
      ENDIF
    CASE "W"
      TetRotate 1
    CASE "Z"
      TetRotate -1
    CASE "S"
      IF TetFits(ttX, ttY + 1, ttRot) THEN
        ttY = ttY + 1
        ttFall = 0
        arcPoints = arcPoints + 1
        arcDirty = 1
      ENDIF
    CASE " "
      landAt = TetGhostY()
      arcPoints = arcPoints + 2 * (landAt - ttY)
      ttY = landAt
      TetCommit
  END SELECT
END SUB

SUB TetCommit
  LOCAL idx, atX, atY, destRow, filled, cleared
  FOR idx = 0 TO 3
    IF ttY + ttDY(ttKind, ttRot, idx) < 0 THEN
      arcState = AR_LOST
      EXIT SUB
    ENDIF
  NEXT idx
  FOR idx = 0 TO 3
    atX = ttX + ttDX(ttKind, ttRot, idx)
    atY = ttY + ttDY(ttKind, ttRot, idx)
    ttBoard(atX, atY) = ttKind + 1
  NEXT idx

  destRow = 19
  FOR atY = 19 TO 0 STEP -1
    filled = 1
    FOR atX = 0 TO 9
      IF ttBoard(atX, atY) = 0 THEN
        filled = 0
        EXIT FOR
      ENDIF
    NEXT atX
    IF filled THEN
      cleared = cleared + 1
    ELSE
      IF destRow <> atY THEN
        FOR atX = 0 TO 9
          ttBoard(atX, destRow) = ttBoard(atX, atY)
        NEXT atX
      ENDIF
      destRow = destRow - 1
    ENDIF
  NEXT atY
  FOR atY = destRow TO 0 STEP -1
    FOR atX = 0 TO 9
      ttBoard(atX, atY) = 0
    NEXT atX
  NEXT atY

  IF cleared THEN
    arcPoints = arcPoints + ttValue(cleared) * arcLevel
    ttLines = ttLines + cleared
    arcLevel = 1 + ttLines \ 8
  ENDIF
  TetSpawn
END SUB

SUB TetTick
  LOCAL fallDelay
  fallDelay = MAX(72, 620 - 95 * (arcDiff - 1) - 43 * (arcLevel - 1))
  ttFall = ttFall + arcPeriod
  IF ttFall >= fallDelay THEN
    ttFall = ttFall - fallDelay
    IF TetFits(ttX, ttY + 1, ttRot) THEN
      ttY = ttY + 1
      arcDirty = 1
    ENDIF
  ENDIF
  IF TetFits(ttX, ttY + 1, ttRot) THEN
    ttLock = 0
  ELSE
    ttLock = ttLock + 1
    IF ttLock >= 13 THEN TetCommit
  ENDIF
END SUB

SUB TetFrame
  LOCAL atX, atY, idx, landAt, tileInk
  CLS C_BLACK
  ArcHud "TETRIS", C_ORANGE
  ArcText 4, 17, "PUNKTY", C_LILAC
  ArcText 4, 26, STR$(arcPoints), C_WHITE
  ArcText 4, 39, "LINIE " + STR$(ttLines), C_WHITE
  ArcText 4, 52, "POZ " + STR$(arcLevel), C_YELLOW
  BOX TET_X - 1, TET_Y - 1, 32, 62, 1, C_BLUE, C_BLACK

  FOR atY = 0 TO 19
    FOR atX = 0 TO 9
      IF ttBoard(atX, atY) THEN
        tileInk = ttInk(ttBoard(atX, atY) - 1)
        BOX TET_X + 3 * atX, TET_Y + 3 * atY, 2, 2, 0, tileInk, tileInk
      ENDIF
    NEXT atX
  NEXT atY

  landAt = TetGhostY()
  FOR idx = 0 TO 3
    atX = ttX + ttDX(ttKind, ttRot, idx)
    atY = landAt + ttDY(ttKind, ttRot, idx)
    IF atY >= 0 THEN PIXEL TET_X + 3 * atX, TET_Y + 3 * atY, C_BLUE
    atY = ttY + ttDY(ttKind, ttRot, idx)
    tileInk = ttInk(ttKind)
    IF atY >= 0 THEN BOX TET_X + 3 * atX, TET_Y + 3 * atY, 3, 3, 1, tileInk, C_WHITE
  NEXT idx

  ArcText 101, 17, "NASTEPNY", C_LILAC
  BOX 101, 27, 55, 21, 1, C_BLUE, C_BLACK
  tileInk = ttInk(ttNext)
  FOR idx = 0 TO 3
    atX = 119 + 5 * ttDX(ttNext, 0, idx)
    atY = 30 + 5 * ttDY(ttNext, 0, idx)
    BOX atX, atY, 4, 4, 0, tileInk, tileInk
  NEXT idx
  ArcText 101, 53, "W OBROT", C_WHITE
  ArcText 101, 64, "SPC ZRZUT", C_WHITE
END SUB

DATA "A/D RUCH  S OPUSZCZANIE"
DATA "W/Z: OBROT W OBIE STRONY"
DATA "SPACJA: TWARDY ZRZUT"
DATA "WYPELNIAJ CALE LINIE"

' Tetromina I, O, T, S, Z, J, L. Po cztery obroty, wspolrzedne XY.
DATA "01112131", "20212223", "32221202", "13121110"
DATA "10201121", "10201121", "10201121", "10201121"
DATA "10011121", "21101112", "12211101", "01121110"
DATA "10200111", "21221011", "12022111", "01001211"
DATA "00101121", "20211112", "22121101", "02011110"
DATA "00011121", "20101112", "22211101", "02121110"
DATA "20011121", "22101112", "02211101", "00121110"
