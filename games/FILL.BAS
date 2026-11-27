' FILL SHOOT v2.0 PL - Pico Arcade, edycja pozioma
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

CONST GAME_TITLE$ = "FILL SHOOT"
CONST GAME_INK = C_PINK

CONST AR_RUNNING = 0
CONST AR_LOST = 1
CONST AR_MENU = 3
CONST AR_REPLAY = 4

DIM arcDiffName$(3), arcHelpLine$(3), arcBest(3)
DIM arcDiff, arcState, arcPoints, arcPeriod, arcDirty, arcNewBest
DIM arcLevel, arcLives
CONST FILL_FLOOR = &H07091B
DIM fillField(13, 8)
DIM fillX, fillShotX, fillShotY, fillShotLive, fillLines, fillWait, fillMaxWait
DIM fillFlash, fillFlashRow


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
  LOCAL gx, gy
  FOR gy = 0 TO 8
    FOR gx = 0 TO 13
      fillField(gx, gy) = 0
    NEXT gx
  NEXT gy
  FOR gy = 0 TO 1
    FillNewRow gy
  NEXT gy
  fillX = 6
  fillShotLive = 0
  fillFlash = 0
  fillLines = 0
  arcLives = -1
  arcPeriod = 40
  FillResetWait
END SUB

SUB FillNewRow(gy)
  LOCAL gx, blocksLeft
  blocksLeft = 12 - arcDiff
  FOR gx = 0 TO 13
    fillField(gx, gy) = 0
    IF RND * (14 - gx) < blocksLeft THEN
      fillField(gx, gy) = 1
      blocksLeft = blocksLeft - 1
    ENDIF
  NEXT gx
END SUB

SUB FillResetWait
  fillMaxWait = MAX(37, 120 - 14 * arcDiff - 5 * (arcLevel - 1))
  fillWait = fillMaxWait
END SUB

SUB GameKey(keyIn$)
  LOCAL oldX
  oldX = fillX
  SELECT CASE keyIn$
    CASE "A"
      IF fillX > 0 THEN fillX = fillX - 1
    CASE "D"
      IF fillX < 13 THEN fillX = fillX + 1
    CASE " ", "W"
      IF fillShotLive = 0 AND fillField(fillX, 8) = 0 THEN
        fillShotLive = 1
        fillShotX = fillX
        fillShotY = 8
        arcDirty = 1
      ENDIF
  END SELECT
  IF fillX <> oldX THEN arcDirty = 1
END SUB

SUB FillCommit
  LOCAL gx, gy
  fillField(fillShotX, fillShotY) = 1
  fillShotLive = 0
  FOR gx = 0 TO 13
    IF fillField(gx, fillShotY) = 0 THEN EXIT SUB
  NEXT gx

  FOR gy = fillShotY TO 7
    FOR gx = 0 TO 13
      fillField(gx, gy) = fillField(gx, gy + 1)
    NEXT gx
  NEXT gy
  FOR gx = 0 TO 13
    fillField(gx, 8) = 0
  NEXT gx
  fillFlash = 4
  fillFlashRow = fillShotY
  fillLines = fillLines + 1
  arcPoints = arcPoints + 100
  arcLevel = 1 + INT(fillLines / 4)
END SUB

SUB FillAdvanceShot
  LOCAL stepNo
  FOR stepNo = 1 TO 2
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
  FOR gx = 0 TO 13
    IF fillField(gx, 8) THEN
      arcState = AR_LOST
      EXIT SUB
    ENDIF
  NEXT gx

  FOR gy = 8 TO 1 STEP -1
    FOR gx = 0 TO 13
      fillField(gx, gy) = fillField(gx, gy - 1)
    NEXT gx
  NEXT gy
  FillNewRow 0

  IF fillShotLive THEN
    fillShotY = fillShotY + 1
    IF fillShotY > 8 THEN fillShotLive = 0
  ENDIF
  FillResetWait
END SUB

SUB GameTick
  IF fillFlash > 0 THEN
    fillFlash = fillFlash - 1
    arcDirty = 1
  ENDIF
  IF fillShotLive THEN
    FillAdvanceShot
    arcDirty = 1
  ENDIF
  fillWait = fillWait - 1
  IF fillWait MOD 4 = 0 THEN arcDirty = 1
  IF fillWait = 0 THEN
    FillPush
    arcDirty = 1
  ENDIF
END SUB

SUB GameFrame
  LOCAL gx, gy, atX, atY, ink, meterWidth
  CLS C_BLACK
  ArcHud "FILL " + STR$(arcPoints) + " L" + STR$(arcLevel) + " LIN" + STR$(fillLines), C_PINK
  BOX 2, 15, 114, 62, 1, C_BLUE, FILL_FLOOR
  FOR gy = 0 TO 8
    FOR gx = 0 TO 13
      IF fillField(gx, gy) THEN
        atX = 3 + 8 * gx
        atY = 16 + 6 * gy
        ink = C_PINK
        IF gy MOD 3 = 1 THEN ink = C_CYAN
        IF gy MOD 3 = 2 THEN ink = C_BLUE
        IF gy >= 7 THEN ink = C_ORANGE
        BOX atX, atY, 7, 5, 0, ink, ink
        LINE atX, atY, atX + 6, atY, 1, C_WHITE
        PIXEL atX + 6, atY + 4, C_DARK
      ENDIF
    NEXT gx
  NEXT gy
  IF fillFlash > 0 THEN
    atY = 16 + 6 * fillFlashRow
    BOX 3, atY, 112, 2, 0, C_WHITE, C_WHITE
  ENDIF
  IF fillShotLive THEN
    atX = 6 + 8 * fillShotX
    atY = 18 + 6 * fillShotY
    BOX atX - 1, atY - 1, 3, 3, 0, C_YELLOW, C_YELLOW
  ENDIF

  atX = 6 + 8 * fillX
  BOX atX - 3, 73, 7, 3, 0, C_WHITE, C_WHITE
  BOX atX - 1, 70, 3, 5, 0, C_GREEN, C_GREEN
  PIXEL atX, 69, C_YELLOW
  LINE 3, 77, 114, 77, 1, C_BLUE

  ArcText 121, 17, "SPACJA", C_YELLOW
  ArcText 121, 27, "STRZAL", C_WHITE
  ArcText 121, 41, "A/D", C_CYAN
  ArcText 121, 55, "OPAD", C_ORANGE
  BOX 121, 67, 36, 6, 1, C_BLUE, C_BLACK
  meterWidth = MAX(1, INT(34 * fillWait / fillMaxWait))
  BOX 122, 68, meterWidth, 4, 0, C_ORANGE, C_ORANGE
END SUB

DATA "A/D LUB LEWO/PRAWO: RUCH"
DATA "SPACJA LUB W: STRZAL"
DATA "PELNY RZAD ZNIKA: +100"
DATA "KLOCKI SCHODZA W DOL"
