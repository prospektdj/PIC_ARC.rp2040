' SNAKE v1.0 PL - Pico Arcade, edycja samodzielna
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
CONST C_LILAC = &HFFAAFF
CONST C_ORANGE = &HFF5500

CONST GAME_TITLE$ = "SNAKE"
CONST GAME_INK = C_GREEN

CONST AR_RUNNING = 0
CONST AR_LOST = 1
CONST AR_WON = 2
CONST AR_MENU = 3
CONST AR_REPLAY = 4

CONST SN_COLS = 38
CONST SN_ROWS = 16
CONST SN_LAST = SN_COLS * SN_ROWS - 1

DIM arcDiffName$(3), arcHelpLine$(3), arcBest(3)
DIM arcDiff, arcState, arcPoints, arcPeriod, arcDirty, arcNewBest
DIM arcLevel, arcFull
DIM arcDX(3), arcDY(3)

DIM snCell(SN_LAST), snUsed(SN_LAST)
DIM snHead, snTail, snLength, snFood, snDir, snTurn, snGo
DIM snErase, snBody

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
  arcDY(1) = 1
  arcDY(3) = -1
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
    arcLevel = 1
    arcNewBest = 0
    SnakeStart
    arcFull = 1
    ArcGameFrame
    nextAt = TIMER + arcPeriod
    DO WHILE arcState = AR_RUNNING
      keyIn$ = ArcReadKey$()
      SELECT CASE keyIn$
        CASE "P"
          ArcPause
          IF arcState = AR_RUNNING THEN
            arcFull = 1
            ArcGameFrame
            nextAt = TIMER + arcPeriod
          ENDIF
        CASE "M", "X", CHR$(27)
          arcState = AR_MENU
        CASE ""
          ' Brak znaku. Czas symulacji jest niezalezny od klawiatury.
        CASE ELSE
          SnakeKey keyIn$
      END SELECT
      IF arcState = AR_RUNNING AND TIMER >= nextAt THEN
        nextAt = TIMER
        SnakeTick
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
  SnakeFrame
  FRAMEBUFFER COPY F,N
  arcDirty = 0
  arcFull = 0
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

' -- SNAKE -----------------------------------------------------------------

SUB SnakeStart
  LOCAL idx
  FOR idx = 0 TO SN_LAST
    snUsed(idx) = 0
  NEXT idx
  snLength = 5
  snTail = 0
  snHead = snLength - 1
  FOR idx = 0 TO snHead
    snCell(idx) = 8 * SN_COLS + 10 + idx
    snUsed(snCell(idx)) = 1
  NEXT idx
  snDir = 0
  snTurn = -1
  snGo = 0
  snErase = -1
  snBody = -1
  arcPeriod = 155 - 18 * (arcDiff - 1)
  SnakeFood
END SUB

SUB SnakeFood
  LOCAL slot, idx
  snFood = -1
  IF snLength > SN_LAST THEN EXIT SUB
  slot = INT(RND * (SN_LAST + 1 - snLength))
  FOR idx = 0 TO SN_LAST
    IF snUsed(idx) = 0 THEN
      IF slot = 0 THEN
        snFood = idx
        EXIT SUB
      ENDIF
      slot = slot - 1
    ENDIF
  NEXT idx
END SUB

SUB SnakeKey(keyIn$)
  LOCAL desired
  desired = ArcDir(keyIn$)
  IF desired >= 0 AND snTurn < 0 THEN
    IF (desired + 2) MOD 4 <> snDir THEN snTurn = desired
  ENDIF
  IF snGo = 0 THEN
    IF keyIn$ = " " OR keyIn$ = CHR$(13) OR snTurn >= 0 THEN
      snGo = 1
      arcFull = 1
      arcDirty = 1
    ENDIF
  ENDIF
END SUB

SUB SnakeTick
  LOCAL nextCell, nextCol, nextRow, didEat
  IF snGo = 0 THEN EXIT SUB
  IF snTurn >= 0 THEN snDir = snTurn
  snTurn = -1
  snBody = snCell(snHead)
  nextCol = snBody MOD SN_COLS + arcDX(snDir)
  nextRow = snBody \ SN_COLS + arcDY(snDir)
  IF nextCol < 0 OR nextCol >= SN_COLS OR nextRow < 0 OR nextRow >= SN_ROWS THEN
    arcState = AR_LOST
    EXIT SUB
  ENDIF
  nextCell = nextRow * SN_COLS + nextCol
  didEat = nextCell = snFood
  IF snUsed(nextCell) THEN
    IF nextCell <> snCell(snTail) OR didEat THEN
      arcState = AR_LOST
      EXIT SUB
    ENDIF
  ENDIF

  snErase = -1
  IF didEat THEN
    snLength = snLength + 1
    arcPoints = arcPoints + 10
    arcLevel = 1 + (snLength - 5) \ 5
    arcPeriod = MAX(53, 155 - 18 * (arcDiff - 1) - 7 * (arcLevel - 1))
  ELSE
    snErase = snCell(snTail)
    snUsed(snErase) = 0
    snTail = (snTail + 1) MOD (SN_LAST + 1)
  ENDIF
  snHead = (snHead + 1) MOD (SN_LAST + 1)
  snCell(snHead) = nextCell
  snUsed(nextCell) = 1

  IF didEat THEN
    IF snLength = SN_LAST + 1 THEN
      arcState = AR_WON
      EXIT SUB
    ENDIF
    SnakeFood
  ENDIF
  arcDirty = 1
END SUB

SUB SnakeTile(cellId, tileInk)
  LOCAL atX, atY
  atX = 4 + 4 * (cellId MOD SN_COLS)
  atY = 14 + 4 * (cellId \ SN_COLS)
  BOX atX, atY, 4, 4, 0, C_BLACK, C_BLACK
  IF tileInk <> C_BLACK THEN BOX atX, atY, 3, 3, 0, tileInk, tileInk
  IF tileInk = C_CYAN THEN PIXEL atX + 1, atY + 1, C_WHITE
END SUB

SUB SnakeFrame
  LOCAL idx, ringAt
  IF arcFull THEN
    CLS C_BLACK
    BOX 2, 12, 156, 68, 1, C_BLUE, -1
    ringAt = snTail
    FOR idx = 1 TO snLength - 1
      SnakeTile snCell(ringAt), C_GREEN
      ringAt = (ringAt + 1) MOD (SN_LAST + 1)
    NEXT idx
  ELSE
    IF snErase >= 0 THEN SnakeTile snErase, C_BLACK
    IF snBody >= 0 THEN SnakeTile snBody, C_GREEN
  ENDIF
  SnakeTile snCell(snHead), C_CYAN
  IF snFood >= 0 THEN SnakeTile snFood, C_ORANGE
  ArcHud "SNAKE   " + STR$(arcPoints) + "  POZ " + STR$(arcLevel), C_GREEN
  IF snGo = 0 THEN ArcBanner 32, "SPACJA / RUCH", C_YELLOW
END SUB

DATA "WASD LUB STRZALKI: RUCH"
DATA "SPACJA: START"
DATA "JEDZ PUNKTY I ROSNIJ"
DATA "UWAZAJ NA SCIANY I OGON"
