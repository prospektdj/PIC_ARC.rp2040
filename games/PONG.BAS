' PONG v1.0 PL - Pico Arcade, edycja samodzielna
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

CONST GAME_TITLE$ = "PONG"
CONST GAME_INK = C_CYAN

CONST AR_RUNNING = 0
CONST AR_LOST = 1
CONST AR_WON = 2
CONST AR_MENU = 3
CONST AR_REPLAY = 4

DIM arcDiffName$(3), arcHelpLine$(3), arcBest(3)
DIM arcDiff, arcState, arcPoints, arcPeriod, arcDirty, arcNewBest
DIM arcDrive, arcDriveUntil

DIM pnUser, pnCpu, pnHalf, pnUserScore, pnCpuScore
DIM pnServe, pnCpuAim, pnCpuWait
DIM FLOAT pnX, pnY, pnVX, pnVY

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
    arcDrive = 0
    arcDriveUntil = 0
    arcNewBest = 0
    PongStart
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
          PongKey keyIn$
      END SELECT
      IF arcState = AR_RUNNING AND TIMER >= nextAt THEN
        nextAt = TIMER
        IF nextAt > arcDriveUntil THEN arcDrive = 0
        PongTick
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
  PongFrame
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
    TEXT 155, 28, STR$(pnUserScore) + ":" + STR$(pnCpuScore), "RT", 7, 1, C_LILAC, -1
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

' -- PONG ------------------------------------------------------------------

SUB PongStart
  pnHalf = 10 - arcDiff
  pnUser = 45
  pnCpu = 45
  pnUserScore = 0
  pnCpuScore = 0
  arcPeriod = 26
  PongServe -1
END SUB

SUB PongServe(serveDir)
  pnServe = 1
  pnX = 80
  pnY = 45
  pnVX = serveDir * (1.45 + 0.22 * arcDiff)
  pnVY = 0.65 + RND * 0.65
  IF RND < 0.5 THEN pnVY = -pnVY
  pnCpuWait = 0
END SUB

SUB PongKey(keyIn$)
  SELECT CASE keyIn$
    CASE "W"
      ArcMove -1
    CASE "S"
      ArcMove 1
    CASE " ", CHR$(13)
      IF pnServe THEN
        pnServe = 0
        arcDirty = 1
      ENDIF
  END SELECT
END SUB

SUB PongTick
  LOCAL FLOAT xNext, yNext, speedNext
  LOCAL cpuSpeed, cpuError, beforePaddle
  IF arcDrive THEN
    beforePaddle = pnUser
    pnUser = MAX(14 + pnHalf, MIN(77 - pnHalf, pnUser + 2 * arcDrive))
    IF pnUser <> beforePaddle THEN arcDirty = 1
  ENDIF
  IF pnServe THEN EXIT SUB
  arcDirty = 1

  pnCpuWait = pnCpuWait - 1
  IF pnCpuWait <= 0 THEN
    pnCpuAim = 45
    IF pnVX > 0 THEN
      cpuError = 7 - 2 * arcDiff
      pnCpuAim = INT(pnY + 0.5) + INT(RND * (2 * cpuError + 1)) - cpuError
    ENDIF
    pnCpuWait = 10 - 2 * arcDiff
  ENDIF
  cpuSpeed = arcDiff
  pnCpu = pnCpu + MAX(-cpuSpeed, MIN(cpuSpeed, pnCpuAim - pnCpu))
  pnCpu = MAX(21, MIN(70, pnCpu))

  xNext = pnX + pnVX
  yNext = pnY + pnVY
  IF yNext < 15 THEN
    yNext = 15
    pnVY = ABS(pnVY)
  ENDIF
  IF yNext > 76 THEN
    yNext = 76
    pnVY = -ABS(pnVY)
  ENDIF

  IF pnVX < 0 AND pnX >= 11 AND xNext <= 11 THEN
    IF ABS(yNext - pnUser) <= pnHalf + 1 THEN
      speedNext = MIN(4.2, ABS(pnVX) + 0.18)
      pnVX = speedNext
      pnVY = MAX(-2.8, MIN(2.8, (yNext - pnUser) * 0.37 + 0.35 * arcDrive))
      xNext = 11
    ENDIF
  ELSEIF pnVX > 0 AND pnX <= 148 AND xNext >= 148 THEN
    IF ABS(yNext - pnCpu) <= 8 THEN
      speedNext = MIN(4.2, ABS(pnVX) + 0.18)
      pnVX = -speedNext
      pnVY = MAX(-2.8, MIN(2.8, (yNext - pnCpu) * 0.36))
      xNext = 148
    ENDIF
  ENDIF
  IF ABS(pnVY) < 0.32 THEN
    IF pnVY < 0 THEN
      pnVY = -0.32
    ELSE
      pnVY = 0.32
    ENDIF
  ENDIF
  pnX = xNext
  pnY = yNext
  IF pnX < 3 THEN
    pnCpuScore = pnCpuScore + 1
    IF pnCpuScore = 7 THEN
      arcState = AR_LOST
    ELSE
      PongServe -1
    ENDIF
  ELSEIF pnX > 156 THEN
    pnUserScore = pnUserScore + 1
    arcPoints = arcPoints + 100
    IF pnUserScore = 7 THEN
      arcPoints = arcPoints + 25 * (7 - pnCpuScore)
      arcState = AR_WON
    ELSE
      PongServe 1
    ENDIF
  ENDIF
END SUB

SUB PongFrame
  LOCAL atY
  CLS C_BLACK
  ArcHud "PONG", C_CYAN
  ArcCenter 1, STR$(pnUserScore) + " : " + STR$(pnCpuScore), C_WHITE
  ArcText 136, 1, "CPU", C_PINK
  LINE 3, 78, 156, 78, 1, C_BLUE
  FOR atY = 14 TO 74 STEP 6
    LINE 79, atY, 79, atY + 2, 1, C_BLUE
  NEXT atY
  BOX 7, pnUser - pnHalf, 3, 2 * pnHalf + 1, 0, C_CYAN, C_CYAN
  BOX 150, pnCpu - 7, 3, 15, 0, C_PINK, C_PINK
  BOX INT(pnX + 0.5) - 1, INT(pnY + 0.5) - 1, 3, 3, 0, C_WHITE, C_WHITE
  IF pnServe THEN ArcBanner 29, "SPACJA: SERW", C_YELLOW
END SUB

DATA "W/S LUB GORA/DOL: RUCH"
DATA "SPACJA: SERW"
DATA "KRAWEDZ ZMIENIA KAT"
DATA "MECZ DO 7 PUNKTOW"
