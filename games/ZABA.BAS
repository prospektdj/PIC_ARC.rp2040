' ZABA v2.0 PL - Pico Arcade, edycja pozioma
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

CONST GAME_TITLE$ = "ZABA"
CONST GAME_INK = C_GREEN

CONST AR_RUNNING = 0
CONST AR_LOST = 1
CONST AR_MENU = 3
CONST AR_REPLAY = 4

DIM arcDiffName$(3), arcHelpLine$(3), arcBest(3)
DIM arcDiff, arcState, arcPoints, arcPeriod, arcDirty, arcNewBest
DIM arcLevel, arcLives
CONST FROG_WATER = &H07275B
CONST FROG_BANK = &H174C28
CONST FROG_WAVE = &H15569B
CONST FROG_LOG = &H9F5A2C
CONST FROG_BARK = &HE9A84B
DIM frogDir(8), frogPhase(8), frogSpan(8), frogWidth(8), frogEvery(8)
DIM frogGoalX(2), frogHome(2)
DIM frogX, frogY, frogClock, frogSaved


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
  frogGoalX(0) = 3
  frogGoalX(1) = 10
  frogGoalX(2) = 18
  FrogCourse
END SUB

SUB FrogCourse
  LOCAL gy, goalNo
  frogClock = 0
  frogSaved = 0
  FOR goalNo = 0 TO 2
    frogHome(goalNo) = 0
  NEXT goalNo
  FOR gy = 2 TO 6
    IF gy <> 4 THEN
      frogDir(gy) = 1
      IF (gy + arcLevel) MOD 2 = 0 THEN frogDir(gy) = -1
      frogSpan(gy) = 7 + gy MOD 2
      frogWidth(gy) = 7 - arcDiff
      frogEvery(gy) = 5 - arcDiff + gy MOD 2
      frogPhase(gy) = INT(RND * frogSpan(gy))
    ENDIF
  NEXT gy

  arcPeriod = 180 - 15 * arcDiff - 5 * (arcLevel - 1)
  IF arcPeriod < 90 THEN arcPeriod = 90
  FrogRespawn
END SUB

SUB FrogRespawn
  frogX = 10
  frogY = 8
  arcDirty = 1
END SUB

SUB FrogSink
  arcLives = arcLives - 1
  IF arcLives = 0 THEN
    arcState = AR_LOST
  ELSE
    FrogRespawn
  ENDIF
END SUB

FUNCTION FrogOnLog(gx, gy)
  FrogOnLog = (gx - frogPhase(gy) + frogSpan(gy)) MOD frogSpan(gy) < frogWidth(gy)
END FUNCTION

SUB FrogDock(gx)
  LOCAL goalNo
  FOR goalNo = 0 TO 2
    IF ABS(gx - frogGoalX(goalNo)) <= 1 AND frogHome(goalNo) = 0 THEN
      frogHome(goalNo) = 1
      frogSaved = frogSaved + 1
      arcPoints = arcPoints + 100
      IF frogSaved = 3 THEN
        arcLevel = arcLevel + 1
        arcPoints = arcPoints + 50
        FrogCourse
      ELSE
        FrogRespawn
      ENDIF
      EXIT SUB
    ENDIF
  NEXT goalNo
END SUB

SUB GameKey(keyIn$)
  LOCAL gx, gy
  gx = frogX
  gy = frogY
  SELECT CASE keyIn$
    CASE "W"
      gy = gy - 1
    CASE "D"
      gx = gx + 1
    CASE "S"
      gy = gy + 1
    CASE "A"
      gx = gx - 1
    CASE ELSE
      EXIT SUB
  END SELECT

  IF gx < 0 OR gx > 21 OR gy < 0 OR gy > 8 THEN EXIT SUB
  IF gy = 0 THEN
    FrogDock gx
    EXIT SUB
  ENDIF
  frogX = gx
  frogY = gy
  arcDirty = 1
  IF frogDir(gy) <> 0 THEN
    IF FrogOnLog(gx, gy) = 0 THEN FrogSink
  ENDIF
END SUB

SUB GameTick
  LOCAL gy
  frogClock = frogClock + 1
  FOR gy = 2 TO 6
    IF frogDir(gy) <> 0 THEN
      IF (frogClock + gy) MOD frogEvery(gy) = 0 THEN
        frogPhase(gy) = (frogPhase(gy) + frogDir(gy) + frogSpan(gy)) MOD frogSpan(gy)
        IF frogY = gy THEN frogX = frogX + frogDir(gy)
        arcDirty = 1
      ENDIF
    ENDIF
  NEXT gy
  IF frogX < 0 OR frogX > 21 THEN FrogSink
END SUB

SUB FrogSprite(gx, gy)
  LOCAL atX, atY
  atX = 3 + 7 * gx
  atY = 15 + 7 * gy
  BOX atX + 1, atY + 1, 5, 5, 0, C_GREEN, C_GREEN
  PIXEL atX + 1, atY, C_WHITE
  PIXEL atX + 5, atY, C_WHITE
  PIXEL atX + 1, atY + 1, C_BLACK
  PIXEL atX + 5, atY + 1, C_BLACK
  LINE atX, atY + 2, atX, atY + 5, 1, C_GREEN
  LINE atX + 6, atY + 2, atX + 6, atY + 5, 1, C_GREEN
  PIXEL atX + 2, atY + 6, C_GREEN
  PIXEL atX + 4, atY + 6, C_GREEN
  LINE atX + 2, atY + 4, atX + 4, atY + 4, 1, &H14A034
END SUB

SUB GameFrame
  LOCAL gx, gy, atX, atY, goalNo, ink
  CLS C_BLACK
  ArcHud "ZABA " + STR$(arcPoints) + " Z" + STR$(arcLives) + " L" + STR$(arcLevel) + " C" + STR$(frogSaved) + "/3", C_GREEN
  BOX 2, 14, 156, 65, 1, C_BLUE, FROG_BANK

  FOR gy = 1 TO 8
    atY = 15 + 7 * gy
    IF frogDir(gy) <> 0 THEN
      BOX 3, atY, 154, 7, 0, FROG_WATER, FROG_WATER
      FOR gx = 0 TO 21
        atX = 3 + 7 * gx
        IF FrogOnLog(gx, gy) THEN
          BOX atX, atY + 1, 7, 5, 0, FROG_LOG, FROG_LOG
          LINE atX, atY + 1, atX + 6, atY + 1, 1, FROG_BARK
          LINE atX + 2, atY + 3, atX + 5, atY + 3, 1, &H6C371F
        ELSE
          IF (gx + frogClock) MOD 3 = 0 THEN LINE atX + 1, atY + 4, atX + 4, atY + 4, 1, FROG_WAVE
        ENDIF
      NEXT gx
    ELSE
      FOR gx = 0 TO 21 STEP 3
        PIXEL 6 + 7 * gx, atY + 4, &H2F7134
      NEXT gx
    ENDIF
  NEXT gy

  FOR goalNo = 0 TO 2
    atX = 3 + 7 * (frogGoalX(goalNo) - 1)
    ink = C_YELLOW
    IF frogHome(goalNo) THEN ink = C_CYAN
    BOX atX, 15, 21, 7, 1, ink, FROG_WATER
    IF frogHome(goalNo) THEN FrogSprite frogGoalX(goalNo), 0
  NEXT goalNo
  FrogSprite frogX, frogY
END SUB

DATA "WASD LUB STRZALKI: SKOK"
DATA "SKACZ PO BELKACH"
DATA "NURT PRZENOSI ZABE"
DATA "ZAJMI 3 ZOLTE CELE U GORY"
