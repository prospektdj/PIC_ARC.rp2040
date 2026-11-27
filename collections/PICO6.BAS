' PICO ARCADE 6 v1.0 PL - szesc gier w jednym pliku
' Waveshare RP2040-LCD-0.96 Rev 2.0 | PicoMite MMBasic 7.000057
' LCD 160x80 w poziomie, konsola USB (np. Tera Term).
' Bez dodatkowych bibliotek, zmian OPTION LCDPANEL i zapisu do flash.
' Napisy LCD: ASCII. Grafika: 4-bitowy bufor, synchroniczny COPY F,N.

OPTION EXPLICIT
OPTION DEFAULT INTEGER
OPTION BASE 0

CONST C_BLACK = &H000000
CONST C_WHITE = &HFFFFFF
CONST C_CYAN = &H00FFFF
CONST C_BLUE = &H0055FF
CONST C_DARK = &H0000FF
CONST C_GREEN = &H00FF00
CONST C_MOSS = &H005500
CONST C_YELLOW = &HFFFF00
CONST C_RED = &HFF0000
CONST C_PINK = &HFF55FF
CONST C_LILAC = &HFFAAFF
CONST C_ORANGE = &HFF5500

CONST G_PONG = 1
CONST G_SNAKE = 2
CONST G_INV = 3
CONST G_PAC = 4
CONST G_TET = 5
CONST G_ARK = 6

CONST AR_RUNNING = 0
CONST AR_LOST = 1
CONST AR_WON = 2
CONST AR_MENU = 3
CONST AR_REPLAY = 4

CONST SN_COLS = 38
CONST SN_ROWS = 16
CONST SN_LAST = SN_COLS * SN_ROWS - 1
CONST IV_COLS = 9
CONST IV_LAST = 26
CONST PC_COLS = 23
CONST PC_ROWS = 11
CONST PC_LAST = PC_COLS * PC_ROWS - 1
CONST TET_X = 64
CONST TET_Y = 15

DIM arcName$(6), arcDiffName$(3), arcHelpLine$(6, 3)
DIM arcInk(6), arcSetting(6), arcBest(6, 3)
DIM arcDX(3), arcDY(3)
DIM arcGame, arcDiff, arcQuit, arcState
DIM arcPoints, arcLives, arcLevel, arcPeriod
DIM arcFull, arcDirty, arcDrive, arcDriveUntil, arcNewBest

DIM pnUser, pnCpu, pnHalf, pnUserScore, pnCpuScore
DIM pnServe, pnCpuAim, pnCpuWait
DIM FLOAT pnX, pnY, pnVX, pnVY

DIM snCell(SN_LAST), snUsed(SN_LAST)
DIM snHead, snTail, snLength, snFood, snDir, snTurn, snGo
DIM snErase, snBody

DIM ivAlive(IV_LAST), ivShield(23), ivEX(1), ivEY(1)
DIM ivShip, ivX, ivY, ivDir, ivCount, ivBeat, ivFrame
DIM ivShotX, ivShotY, ivFireWait, ivSafe, ivAuto, ivFireAt

DIM pcMap$(21), pcTile(PC_LAST), pcGhost(1), pcStart(1)
DIM pcGhostDir(1), pcGhostWait(1), pcOldGhost(1)
DIM pcPlayer, pcOldPlayer, pcHome, pcDir, pcTurn
DIM pcLeft, pcPower, pcBeat, pcCrash

DIM ttBoard(9, 19), ttDX(6, 3, 3), ttDY(6, 3, 3)
DIM ttInk(6), ttBag(6), ttKickX(5), ttKickY(5), ttValue(4)
DIM ttBagAt, ttKind, ttNext, ttX, ttY, ttRot
DIM ttLines, ttFall, ttLock, ttResets

DIM akBrick(39), akLeft, akPaddle, akHalf, akServe, akHit
DIM FLOAT akX, akY, akVX, akVY

IF MM.HRES <> 160 OR MM.VRES <> 80 THEN
  PRINT "PICO ARCADE 6: wymagany skonfigurowany LCD 160x80."
  PRINT "Sprawdz wymiary poleceniem: PRINT MM.HRES, MM.VRES"
  END
ENDIF

ArcInit
RANDOMIZE TIMER
FRAMEBUFFER CREATE
FRAMEBUFFER WRITE F
arcGame = G_PONG
DO WHILE arcQuit = 0
  ArcLauncher
LOOP
FRAMEBUFFER WRITE N
FRAMEBUFFER CLOSE F
CLS C_BLACK
PRINT "PICO ARCADE 6 - koniec."
END

SUB ArcInit
  LOCAL idx, rowNo
  arcName$(1) = "PONG"
  arcName$(2) = "SNAKE"
  arcName$(3) = "SPACE INVADERS"
  arcName$(4) = "MINI PAC-MAN"
  arcName$(5) = "TETRIS"
  arcName$(6) = "ARKANOID"
  arcInk(1) = C_CYAN
  arcInk(2) = C_GREEN
  arcInk(3) = C_PINK
  arcInk(4) = C_YELLOW
  arcInk(5) = C_ORANGE
  arcInk(6) = C_CYAN
  arcDiffName$(1) = "LATWY"
  arcDiffName$(2) = "NORMALNY"
  arcDiffName$(3) = "TRUDNY"
  arcDX(0) = 1
  arcDY(1) = 1
  arcDX(2) = -1
  arcDY(3) = -1
  FOR idx = 1 TO 6
    arcSetting(idx) = 2
    FOR rowNo = 0 TO 3
      READ arcHelpLine$(idx, rowNo)
    NEXT rowNo
  NEXT idx
  FOR rowNo = 0 TO 21
    READ pcMap$(rowNo)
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

' Terminal daje znaki, wiec kazdy znak ruchu podtrzymuje go przez 140 ms.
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

SUB ArcIcon(gameId, atX, atY)
  LOCAL idx, ink
  ink = arcInk(gameId)
  SELECT CASE gameId
    CASE G_PONG
      BOX atX + 2, atY + 6, 3, 14, 0, ink, ink
      BOX atX + 33, atY + 11, 3, 14, 0, C_PINK, C_PINK
      FOR idx = 0 TO 6
        LINE atX + 19, atY + idx * 4, atX + 19, atY + idx * 4 + 1, 1, C_BLUE
      NEXT idx
      BOX atX + 23, atY + 9, 4, 4, 0, C_WHITE, C_WHITE
    CASE G_SNAKE
      BOX atX + 3, atY + 18, 24, 5, 0, C_MOSS, C_MOSS
      BOX atX + 22, atY + 6, 5, 13, 0, ink, ink
      BOX atX + 22, atY + 5, 9, 6, 0, ink, ink
      PIXEL atX + 28, atY + 6, C_WHITE
      BOX atX + 34, atY + 8, 3, 3, 0, C_ORANGE, C_ORANGE
    CASE G_INV
      BOX atX + 9, atY + 7, 20, 9, 0, ink, ink
      BOX atX + 5, atY + 11, 28, 5, 0, ink, ink
      BOX atX + 10, atY + 16, 4, 5, 0, ink, ink
      BOX atX + 24, atY + 16, 4, 5, 0, ink, ink
      BOX atX + 12, atY + 4, 3, 4, 0, ink, ink
      BOX atX + 23, atY + 4, 3, 4, 0, ink, ink
      BOX atX + 12, atY + 10, 3, 2, 0, C_BLACK, C_BLACK
      BOX atX + 23, atY + 10, 3, 2, 0, C_BLACK, C_BLACK
    CASE G_PAC
      CIRCLE atX + 13, atY + 13, 9, 0, 1, ink, ink
      TRIANGLE atX + 13, atY + 13, atX + 23, atY + 8, atX + 23, atY + 18, C_BLACK, C_BLACK
      PIXEL atX + 13, atY + 8, C_BLACK
      BOX atX + 26, atY + 12, 3, 3, 0, C_WHITE, C_WHITE
      BOX atX + 33, atY + 12, 3, 3, 0, C_WHITE, C_WHITE
    CASE G_TET
      FOR idx = 0 TO 2
        BOX atX + 8 + idx * 7, atY + 12, 7, 7, 1, C_BLACK, ink
      NEXT idx
      BOX atX + 15, atY + 5, 7, 7, 1, C_BLACK, ink
      BOX atX + 22, atY + 19, 7, 7, 1, C_BLACK, C_BLUE
      BOX atX + 29, atY + 19, 7, 7, 1, C_BLACK, C_BLUE
    CASE G_ARK
      FOR idx = 0 TO 3
        BOX atX + 3 + idx * 8, atY + 4, 7, 4, 0, C_ORANGE, C_ORANGE
      NEXT idx
      BOX atX + 9, atY + 21, 20, 3, 0, ink, ink
      BOX atX + 22, atY + 13, 3, 3, 0, C_WHITE, C_WHITE
  END SELECT
END SUB

SUB ArcLauncher
  LOCAL idx, atY, keyIn$
  CLS C_BLACK
  TEXT 4, 2, "PICO ARCADE", "LT", 7, 2, C_CYAN, -1
  ArcText 143, 6, "06", C_YELLOW
  LINE 4, 19, 155, 19, 1, C_BLUE
  FOR idx = 1 TO 6
    atY = 21 + 8 * (idx - 1)
    IF idx = arcGame THEN
      BOX 3, atY, 100, 8, 0, C_DARK, C_DARK
      ArcText 5, atY, STR$(idx), arcInk(idx)
    ELSE
      ArcText 5, atY, STR$(idx), C_LILAC
    ENDIF
    ArcText 15, atY, arcName$(idx), C_WHITE
  NEXT idx
  BOX 108, 23, 48, 43, 1, C_BLUE, C_BLACK
  ArcIcon arcGame, 113, 26
  TEXT 132, 55, STR$(arcGame) + "/6", "CT", 7, 1, arcInk(arcGame), -1
  ArcFooter "W/S  ENTER  R WYNIKI  X"
  FRAMEBUFFER COPY F,N
  keyIn$ = ArcWaitKey$()
  SELECT CASE keyIn$
    CASE "W", "A"
      arcGame = (arcGame + 4) MOD 6 + 1
    CASE "S", "D"
      arcGame = arcGame MOD 6 + 1
    CASE CHR$(13), " "
      ArcGameMenu
    CASE "1", "2", "3", "4", "5", "6"
      arcGame = VAL(keyIn$)
      ArcGameMenu
    CASE "R"
      ArcScores
    CASE "H"
      ArcHelp
    CASE "X", CHR$(27)
      arcQuit = 1
  END SELECT
END SUB

SUB ArcGameMenu
  LOCAL choice, keyIn$, diffAt
  choice = 0
  DO
    diffAt = arcSetting(arcGame)
    ArcTitle arcName$(arcGame), arcInk(arcGame)
    ArcRow 18, "GRAJ", choice = 0, arcInk(arcGame)
    ArcRow 29, "INSTRUKCJA", choice = 1, arcInk(arcGame)
    ArcRow 40, "POZIOM: " + arcDiffName$(diffAt), choice = 2, arcInk(arcGame)
    ArcRow 51, "LISTA GIER", choice = 3, arcInk(arcGame)
    ArcText 7, 61, "REKORD: " + STR$(arcBest(arcGame, diffAt)), C_YELLOW
    ArcText 4, 72, "W/S   ENTER   M WROC", C_LILAC
    FRAMEBUFFER COPY F,N
    keyIn$ = ArcWaitKey$()
    SELECT CASE keyIn$
      CASE "W"
        choice = (choice + 3) MOD 4
      CASE "S"
        choice = (choice + 1) MOD 4
      CASE "H"
        ArcHelp
      CASE "M", "X", CHR$(27)
        EXIT SUB
      CASE "A"
        IF choice = 2 THEN arcSetting(arcGame) = (diffAt + 1) MOD 3 + 1
      CASE "D"
        IF choice = 2 THEN arcSetting(arcGame) = diffAt MOD 3 + 1
      CASE CHR$(13), " "
        SELECT CASE choice
          CASE 0
            ArcPlay
          CASE 1
            ArcHelp
          CASE 2
            arcSetting(arcGame) = diffAt MOD 3 + 1
          CASE 3
            EXIT SUB
        END SELECT
    END SELECT
  LOOP
END SUB

SUB ArcHelp
  LOCAL rowNo, keyIn$
  ArcTitle arcName$(arcGame) + " / POMOC", arcInk(arcGame)
  FOR rowNo = 0 TO 3
    ArcText 4, 18 + 11 * rowNo, arcHelpLine$(arcGame, rowNo), C_WHITE
  NEXT rowNo
  ArcFooter "P PAUZA  M MENU  ENT WROC"
  FRAMEBUFFER COPY F,N
  DO
    keyIn$ = ArcWaitKey$()
    IF keyIn$ = CHR$(13) OR keyIn$ = CHR$(27) OR keyIn$ = "M" OR keyIn$ = " " THEN EXIT SUB
  LOOP
END SUB

SUB ArcScores
  LOCAL idx, diffAt, keyIn$
  diffAt = arcSetting(arcGame)
  DO
    ArcTitle "REKORDY / " + arcDiffName$(diffAt), C_YELLOW
    FOR idx = 1 TO 6
      ArcText 4, 17 + 8 * (idx - 1), arcName$(idx), arcInk(idx)
      TEXT 154, 17 + 8 * (idx - 1), STR$(arcBest(idx, diffAt)), "RT", 7, 1, C_WHITE, -1
    NEXT idx
    ArcFooter "A/D POZIOM   ENTER WROC"
    FRAMEBUFFER COPY F,N
    keyIn$ = ArcWaitKey$()
    SELECT CASE keyIn$
      CASE "A"
        diffAt = (diffAt + 1) MOD 3 + 1
      CASE "D"
        diffAt = diffAt MOD 3 + 1
      CASE "R", "M", "X", CHR$(13), CHR$(27), " "
        EXIT SUB
    END SELECT
  LOOP
END SUB

SUB ArcPlay
  LOCAL keyIn$, nextAt, keepPlaying
  arcDiff = arcSetting(arcGame)
  keepPlaying = 1
  DO WHILE keepPlaying
    arcState = AR_RUNNING
    arcPoints = 0
    arcLives = 0
    arcLevel = 1
    arcDrive = 0
    arcDriveUntil = 0
    arcNewBest = 0
    SELECT CASE arcGame
      CASE G_PONG
        PongStart
      CASE G_SNAKE
        SnakeStart
      CASE G_INV
        InvStart
      CASE G_PAC
        PacStart
      CASE G_TET
        TetStart
      CASE G_ARK
        ArkStart
    END SELECT
    arcFull = 1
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
            arcFull = 1
            ArcGameFrame
            nextAt = TIMER + arcPeriod
          ENDIF
        CASE "M", "X", CHR$(27)
          arcState = AR_MENU
        CASE ""
          ' Brak znaku. Czas symulacji jest niezalezny od klawiatury.
        CASE ELSE
          ArcGameKey keyIn$
      END SELECT
      IF arcState = AR_RUNNING AND TIMER >= nextAt THEN
        nextAt = TIMER
        IF nextAt > arcDriveUntil THEN arcDrive = 0
        ArcGameTick
        nextAt = nextAt + arcPeriod
      ENDIF
      IF arcDirty AND arcState = AR_RUNNING THEN ArcGameFrame
      PAUSE 2
    LOOP
    IF arcState = AR_LOST OR arcState = AR_WON THEN
      IF arcPoints > arcBest(arcGame, arcDiff) THEN
        arcBest(arcGame, arcDiff) = arcPoints
        arcNewBest = 1
      ENDIF
      ArcResult
    ENDIF
    keepPlaying = arcState = AR_REPLAY
  LOOP
END SUB

SUB ArcGameKey(keyIn$)
  SELECT CASE arcGame
    CASE G_PONG
      PongKey keyIn$
    CASE G_SNAKE
      SnakeKey keyIn$
    CASE G_INV
      InvKey keyIn$
    CASE G_PAC
      PacKey keyIn$
    CASE G_TET
      TetKey keyIn$
    CASE G_ARK
      ArkKey keyIn$
  END SELECT
END SUB

SUB ArcGameTick
  SELECT CASE arcGame
    CASE G_PONG
      PongTick
    CASE G_SNAKE
      SnakeTick
    CASE G_INV
      InvTick
    CASE G_PAC
      PacTick
    CASE G_TET
      TetTick
    CASE G_ARK
      ArkTick
  END SELECT
END SUB

SUB ArcGameFrame
  SELECT CASE arcGame
    CASE G_PONG
      PongFrame
    CASE G_SNAKE
      SnakeFrame
    CASE G_INV
      InvFrame
    CASE G_PAC
      PacFrame
    CASE G_TET
      TetFrame
    CASE G_ARK
      ArkFrame
  END SELECT
  FRAMEBUFFER COPY F,N
  arcDirty = 0
  arcFull = 0
END SUB

SUB ArcPause
  LOCAL choice, keyIn$, canResumeAt
  canResumeAt = TIMER + 260
  choice = 0
  DO
    ArcTitle arcName$(arcGame) + " / PAUZA", C_YELLOW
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
    ArcTitle arcName$(arcGame) + " / WYNIK", arcInk(arcGame)
    IF arcState = AR_WON THEN
      ArcText 4, 17, "WYGRANA!", C_GREEN
    ELSE
      ArcText 4, 17, "KONIEC GRY", C_ORANGE
    ENDIF
    IF arcNewBest THEN ArcText 83, 17, "NOWY REKORD", C_YELLOW
    ArcText 4, 28, "PUNKTY: " + STR$(arcPoints), C_WHITE
    IF arcGame = G_PONG THEN
      TEXT 155, 28, STR$(pnUserScore) + ":" + STR$(pnCpuScore), "RT", 7, 1, C_LILAC, -1
    ENDIF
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

' -- SPACE INVADERS --------------------------------------------------------

SUB InvStart
  arcLives = 3
  arcPeriod = 32
  ivAuto = 0
  ivFireAt = 0
  InvWave
END SUB

SUB InvWave
  LOCAL idx, shieldSlot
  ivShip = 80
  ivX = 23
  ivY = 15 + MIN(arcLevel - 1, 3)
  ivDir = 1
  ivCount = IV_LAST + 1
  ivBeat = 1
  ivFrame = 0
  ivShotY = -1
  ivEY(0) = -1
  ivEY(1) = -1
  ivFireWait = 25
  ivSafe = 15
  FOR idx = 0 TO IV_LAST
    ivAlive(idx) = 1
  NEXT idx
  FOR idx = 0 TO 23
    shieldSlot = idx MOD 8
    ivShield(idx) = 2
    IF shieldSlot = 0 OR shieldSlot = 3 THEN ivShield(idx) = 0
  NEXT idx
  arcDirty = 1
END SUB

SUB InvKey(keyIn$)
  SELECT CASE keyIn$
    CASE "A"
      ArcMove -1
    CASE "D"
      ArcMove 1
    CASE " "
      IF ivShotY < 0 THEN InvShoot
    CASE "F"
      IF TIMER >= ivFireAt THEN
        ivAuto = 1 - ivAuto
        ivFireAt = TIMER + 260
      ENDIF
  END SELECT
END SUB

SUB InvShoot
  ivShotX = ivShip
  ivShotY = 67
END SUB

SUB InvMarch
  LOCAL idx, minCol, maxCol, bottomRow, colAt, rowAt
  LOCAL xNext, jumpSize
  minCol = IV_COLS
  maxCol = 0
  bottomRow = 0
  FOR idx = 0 TO IV_LAST
    IF ivAlive(idx) THEN
      colAt = idx MOD IV_COLS
      rowAt = idx \ IV_COLS
      minCol = MIN(minCol, colAt)
      maxCol = MAX(maxCol, colAt)
      bottomRow = MAX(bottomRow, rowAt)
    ENDIF
  NEXT idx
  jumpSize = 2
  IF ivCount < 7 THEN jumpSize = 3
  xNext = ivX + ivDir * jumpSize
  IF xNext + 10 * minCol < 4 OR xNext + 10 * maxCol > 149 THEN
    ivDir = -ivDir
    ivY = ivY + 3
  ELSE
    ivX = xNext
  ENDIF
  ivBeat = MAX(1, 6 - arcDiff + ivCount \ 9 - MIN(arcLevel - 1, 4))
  IF ivY + bottomRow * 7 >= 63 THEN
    arcLives = 0
    arcState = AR_LOST
  ENDIF
END SUB

FUNCTION InvShieldHit(shotAt, oldY, newY)
  LOCAL localX, groupNo, atY, direction, shieldId
  InvShieldHit = 0
  IF MAX(oldY, newY) < 57 OR MIN(oldY, newY) > 64 THEN EXIT FUNCTION
  IF shotAt < 18 THEN EXIT FUNCTION
  groupNo = (shotAt - 18) \ 53
  localX = (shotAt - 18) MOD 53
  IF groupNo > 2 OR localX >= 16 THEN EXIT FUNCTION
  direction = 1
  IF newY < oldY THEN direction = -1
  FOR atY = oldY TO newY STEP direction
    IF atY >= 57 AND atY <= 64 THEN
      shieldId = groupNo * 8 + localX \ 4 + 4 * ((atY - 57) \ 4)
      IF ivShield(shieldId) THEN
        ivShield(shieldId) = ivShield(shieldId) - 1
        InvShieldHit = 1
        EXIT FUNCTION
      ENDIF
    ENDIF
  NEXT atY
END FUNCTION

SUB InvPlayerShot
  LOCAL newY, idx, alienX, alienY
  IF ivShotY < 0 THEN EXIT SUB
  newY = ivShotY - 4
  IF InvShieldHit(ivShotX, ivShotY, newY) THEN
    ivShotY = -1
    EXIT SUB
  ENDIF
  FOR idx = IV_LAST TO 0 STEP -1
    IF ivAlive(idx) THEN
      alienX = ivX + 10 * (idx MOD IV_COLS)
      alienY = ivY + 7 * (idx \ IV_COLS)
      IF ivShotX >= alienX AND ivShotX <= alienX + 6 AND newY <= alienY + 4 AND ivShotY >= alienY THEN
        ivAlive(idx) = 0
        ivCount = ivCount - 1
        ivShotY = -1
        arcPoints = arcPoints + 30 - 10 * (idx \ IV_COLS)
        EXIT SUB
      ENDIF
    ENDIF
  NEXT idx
  ivShotY = newY
  IF ivShotY < 14 THEN ivShotY = -1
END SUB

SUB InvSpawnShot
  LOCAL slot, maxSlot, scanCol, stepCol, atCol, atRow, idx
  maxSlot = 1
  IF arcDiff = 1 AND arcLevel < 3 THEN maxSlot = 0
  FOR slot = 0 TO maxSlot
    IF ivEY(slot) < 0 THEN EXIT FOR
  NEXT slot
  IF slot > maxSlot THEN EXIT SUB
  scanCol = INT(RND * IV_COLS)
  FOR stepCol = 0 TO IV_COLS - 1
    atCol = (scanCol + stepCol) MOD IV_COLS
    FOR atRow = 2 TO 0 STEP -1
      idx = atRow * IV_COLS + atCol
      IF ivAlive(idx) THEN
        ivEX(slot) = ivX + 10 * atCol + 3
        ivEY(slot) = ivY + 7 * atRow + 5
        EXIT SUB
      ENDIF
    NEXT atRow
  NEXT stepCol
END SUB

SUB InvEnemyShots
  LOCAL slot, newY
  FOR slot = 0 TO 1
    IF ivEY(slot) >= 0 THEN
      newY = ivEY(slot) + 2
      IF arcDiff = 3 THEN newY = newY + 1
      IF InvShieldHit(ivEX(slot), ivEY(slot), newY) THEN
        ivEY(slot) = -1
      ELSEIF ivSafe = 0 AND ABS(ivEX(slot) - ivShip) <= 4 AND newY >= 69 AND ivEY(slot) <= 75 THEN
        arcLives = arcLives - 1
        IF arcLives <= 0 THEN
          arcState = AR_LOST
        ELSE
          ivSafe = 29
          ivShip = 80
          ivEY(0) = -1
          ivEY(1) = -1
          ivFireWait = 12
        ENDIF
        EXIT SUB
      ELSE
        ivEY(slot) = newY
        IF newY >= 77 THEN ivEY(slot) = -1
      ENDIF
    ENDIF
  NEXT slot
END SUB

SUB InvTick
  ivFrame = ivFrame + 1
  arcDirty = 1
  ivShip = MAX(8, MIN(151, ivShip + arcDrive * 3))
  IF ivSafe > 0 THEN ivSafe = ivSafe - 1
  ivBeat = ivBeat - 1
  IF ivBeat <= 0 THEN InvMarch
  IF arcState <> AR_RUNNING THEN EXIT SUB

  InvPlayerShot
  IF ivCount = 0 THEN
    arcPoints = arcPoints + 100
    arcLevel = arcLevel + 1
    InvWave
    EXIT SUB
  ENDIF
  IF ivAuto AND ivShotY < 0 THEN InvShoot

  InvEnemyShots
  IF arcState <> AR_RUNNING THEN EXIT SUB
  ivFireWait = ivFireWait - 1
  IF ivFireWait <= 0 THEN
    InvSpawnShot
    ivFireWait = MAX(6, 26 - 4 * arcDiff - 2 * (arcLevel - 1)) + INT(RND * 9)
  ENDIF
END SUB

SUB InvFrame
  LOCAL idx, atX, atY, tileInk
  CLS C_BLACK
  ArcHud "INV  " + STR$(arcPoints) + "  Z" + STR$(arcLives) + "  F" + STR$(arcLevel), C_PINK
  IF ivAuto THEN ArcText 129, 1, "AUTO", C_GREEN
  FOR idx = 0 TO IV_LAST
    IF ivAlive(idx) THEN
      atX = ivX + 10 * (idx MOD IV_COLS)
      atY = ivY + 7 * (idx \ IV_COLS)
      tileInk = C_CYAN
      IF idx < 18 THEN tileInk = C_GREEN
      IF idx < 9 THEN tileInk = C_PINK
      BOX atX + 1, atY, 5, 4, 0, tileInk, tileInk
      LINE atX, atY + 2, atX + 6, atY + 2, 1, tileInk
      PIXEL atX + 2, atY + 1, C_BLACK
      PIXEL atX + 4, atY + 1, C_BLACK
      IF ivDir > 0 THEN
        PIXEL atX, atY + 4, tileInk
        PIXEL atX + 5, atY + 4, tileInk
      ELSE
        PIXEL atX + 1, atY + 4, tileInk
        PIXEL atX + 6, atY + 4, tileInk
      ENDIF
    ENDIF
  NEXT idx
  FOR idx = 0 TO 23
    IF ivShield(idx) THEN
      atX = 18 + 53 * (idx \ 8) + 4 * (idx MOD 4)
      atY = 57 + 4 * ((idx MOD 8) \ 4)
      tileInk = C_GREEN
      IF ivShield(idx) = 1 THEN tileInk = C_MOSS
      BOX atX, atY, 4, 4, 0, tileInk, tileInk
    ENDIF
  NEXT idx
  IF ivSafe = 0 OR ivFrame MOD 6 < 3 THEN
    BOX ivShip - 4, 72, 9, 3, 0, C_WHITE, C_WHITE
    BOX ivShip - 1, 69, 3, 4, 0, C_CYAN, C_CYAN
  ENDIF
  IF ivShotY >= 0 THEN LINE ivShotX, ivShotY, ivShotX, ivShotY + 2, 1, C_YELLOW
  FOR idx = 0 TO 1
    IF ivEY(idx) >= 0 THEN LINE ivEX(idx), ivEY(idx), ivEX(idx), ivEY(idx) + 1, 1, C_ORANGE
  NEXT idx
  LINE 3, 78, 156, 78, 1, C_BLUE
END SUB

' -- MINI PAC-MAN ----------------------------------------------------------

SUB PacStart
  arcLives = 3
  PacStage
END SUB

SUB PacStage
  LOCAL atX, atY, layoutAt, cellId, ghostId, symbol$
  layoutAt = ((arcLevel - 1) MOD 2) * PC_ROWS
  ghostId = 0
  pcLeft = 0
  FOR atY = 0 TO PC_ROWS - 1
    FOR atX = 0 TO PC_COLS - 1
      cellId = atY * PC_COLS + atX
      symbol$ = MID$(pcMap$(layoutAt + atY), atX + 1, 1)
      pcTile(cellId) = 0
      SELECT CASE symbol$
        CASE "#"
          pcTile(cellId) = 1
        CASE "."
          pcTile(cellId) = 2
          pcLeft = pcLeft + 1
        CASE "O"
          pcTile(cellId) = 3
          pcLeft = pcLeft + 1
        CASE "P"
          pcHome = cellId
        CASE "G"
          pcStart(ghostId) = cellId
          ghostId = ghostId + 1
      END SELECT
    NEXT atX
  NEXT atY
  arcPeriod = MAX(69, 129 - 9 * arcDiff - 5 * (arcLevel - 1))
  PacRespawn
END SUB

SUB PacRespawn
  LOCAL idx
  pcPlayer = pcHome
  pcDir = -1
  pcTurn = -1
  pcPower = 0
  pcBeat = 0
  pcCrash = 0
  FOR idx = 0 TO 1
    pcGhost(idx) = pcStart(idx)
    pcGhostDir(idx) = -1
    pcGhostWait(idx) = 4 + 4 * idx
  NEXT idx
  arcFull = 1
  arcDirty = 1
END SUB

SUB PacKey(keyIn$)
  LOCAL desired
  desired = ArcDir(keyIn$)
  IF desired >= 0 THEN pcTurn = desired
END SUB

FUNCTION PacNeighbor(cellId, direction)
  LOCAL nextCol, nextRow, targetCell
  PacNeighbor = -1
  nextRow = cellId \ PC_COLS + arcDY(direction)
  IF nextRow < 0 OR nextRow >= PC_ROWS THEN EXIT FUNCTION
  nextCol = (cellId MOD PC_COLS + arcDX(direction) + PC_COLS) MOD PC_COLS
  targetCell = nextRow * PC_COLS + nextCol
  IF pcTile(targetCell) <> 1 THEN PacNeighbor = targetCell
END FUNCTION

SUB PacContacts
  LOCAL idx
  FOR idx = 0 TO 1
    IF pcGhostWait(idx) = 0 AND pcGhost(idx) = pcPlayer THEN
      IF pcPower > 0 THEN
        arcPoints = arcPoints + 200
        pcGhost(idx) = pcStart(idx)
        pcGhostDir(idx) = -1
        pcGhostWait(idx) = 12
      ELSE
        pcCrash = 1
        EXIT SUB
      ENDIF
    ENDIF
  NEXT idx
END SUB

SUB PacGhostStep(ghostId)
  LOCAL direction, nextCell, backDir, backCell, goalX, goalY
  LOCAL bestCell, bestDir, bestCost, thisCost, pace, distanceTo
  IF pcGhostWait(ghostId) > 0 THEN
    pcGhostWait(ghostId) = pcGhostWait(ghostId) - 1
    EXIT SUB
  ENDIF

  pace = 2 + arcDiff + MIN(2, arcLevel - 1)
  IF (pcBeat + ghostId) MOD pace = 0 THEN EXIT SUB
  IF pcPower > 0 AND (pcBeat + ghostId) MOD 3 = 0 THEN EXIT SUB

  goalX = pcPlayer MOD PC_COLS
  goalY = pcPlayer \ PC_COLS
  IF ghostId = 1 THEN
    goalX = goalX + 3 * arcDX(pcDir)
    goalY = goalY + 3 * arcDY(pcDir)
  ENDIF
  IF pcPower = 0 AND (pcBeat + 13 * ghostId) MOD 43 >= 36 THEN
    goalX = 1 + ghostId * (PC_COLS - 3)
    goalY = 1 + ghostId * (PC_ROWS - 3)
  ENDIF

  backDir = -1
  IF pcGhostDir(ghostId) >= 0 THEN backDir = (pcGhostDir(ghostId) + 2) MOD 4
  backCell = -1
  bestCell = -1
  bestCost = 10000
  FOR direction = 0 TO 3
    nextCell = PacNeighbor(pcGhost(ghostId), direction)
    IF nextCell >= 0 THEN
      IF direction = backDir THEN
        backCell = nextCell
      ELSE
        distanceTo = ABS(nextCell MOD PC_COLS - goalX) + ABS(nextCell \ PC_COLS - goalY)
        IF pcPower > 0 THEN distanceTo = -distanceTo
        thisCost = 3 * distanceTo + INT(RND * 5)
        IF thisCost < bestCost THEN
          bestCost = thisCost
          bestCell = nextCell
          bestDir = direction
        ENDIF
      ENDIF
    ENDIF
  NEXT direction
  IF bestCell < 0 AND backCell >= 0 THEN
    bestCell = backCell
    bestDir = backDir
  ENDIF
  IF bestCell >= 0 THEN
    pcGhost(ghostId) = bestCell
    pcGhostDir(ghostId) = bestDir
  ENDIF
END SUB

SUB PacTick
  LOCAL nextCell, idx
  IF pcTurn >= 0 THEN
    IF PacNeighbor(pcPlayer, pcTurn) >= 0 THEN
      pcDir = pcTurn
      pcTurn = -1
    ENDIF
  ENDIF
  IF pcDir < 0 THEN EXIT SUB
  pcBeat = pcBeat + 1
  nextCell = PacNeighbor(pcPlayer, pcDir)
  IF nextCell >= 0 THEN
    pcPlayer = nextCell
    SELECT CASE pcTile(pcPlayer)
      CASE 2
        arcPoints = arcPoints + 10
        pcLeft = pcLeft - 1
        pcTile(pcPlayer) = 0
      CASE 3
        arcPoints = arcPoints + 50
        pcLeft = pcLeft - 1
        pcTile(pcPlayer) = 0
        pcPower = 47 - 5 * arcDiff
    END SELECT
  ENDIF

  PacContacts
  IF pcCrash = 0 AND pcLeft > 0 THEN
    FOR idx = 0 TO 1
      PacGhostStep idx
    NEXT idx
    PacContacts
  ENDIF

  IF pcCrash THEN
    arcLives = arcLives - 1
    IF arcLives = 0 THEN
      arcState = AR_LOST
    ELSE
      PacRespawn
    ENDIF
  ELSEIF pcLeft = 0 THEN
    arcPoints = arcPoints + 250
    arcLevel = arcLevel + 1
    PacStage
  ELSEIF pcPower > 0 THEN
    pcPower = pcPower - 1
  ENDIF
  arcDirty = 1
END SUB

SUB PacPaintCell(cellId)
  LOCAL atX, atY, kind
  atX = 11 + 6 * (cellId MOD PC_COLS)
  atY = 13 + 6 * (cellId \ PC_COLS)
  kind = pcTile(cellId)
  IF kind = 1 THEN
    BOX atX, atY, 6, 6, 0, C_DARK, C_DARK
    LINE atX + 1, atY + 1, atX + 4, atY + 1, 1, C_BLUE
  ELSE
    BOX atX, atY, 6, 6, 0, C_BLACK, C_BLACK
    IF kind = 2 THEN PIXEL atX + 2, atY + 2, C_LILAC
    IF kind = 3 THEN BOX atX + 1, atY + 1, 3, 3, 0, C_YELLOW, C_YELLOW
  ENDIF
END SUB

SUB PacPaintGhost(ghostId)
  LOCAL atX, atY, tileInk
  atX = 11 + 6 * (pcGhost(ghostId) MOD PC_COLS)
  atY = 13 + 6 * (pcGhost(ghostId) \ PC_COLS)
  tileInk = C_RED
  IF ghostId = 1 THEN tileInk = C_PINK
  IF pcPower > 0 THEN tileInk = C_BLUE
  IF pcPower > 0 AND pcPower < 9 AND pcBeat MOD 2 = 0 THEN tileInk = C_LILAC
  IF pcGhostWait(ghostId) > 0 THEN tileInk = C_LILAC
  LINE atX + 2, atY + 1, atX + 3, atY + 1, 1, tileInk
  BOX atX + 1, atY + 2, 4, 3, 0, tileInk, tileInk
  PIXEL atX + 1, atY + 3, C_WHITE
  PIXEL atX + 3, atY + 3, C_WHITE
END SUB

SUB PacPaintPlayer
  LOCAL atX, atY, mouthDir
  atX = 11 + 6 * (pcPlayer MOD PC_COLS)
  atY = 13 + 6 * (pcPlayer \ PC_COLS)
  BOX atX + 1, atY + 1, 4, 4, 0, C_YELLOW, C_YELLOW
  mouthDir = pcDir
  IF mouthDir < 0 THEN mouthDir = 0
  IF pcBeat MOD 2 = 0 THEN
    SELECT CASE mouthDir
      CASE 0
        PIXEL atX + 4, atY + 3, C_BLACK
      CASE 1
        PIXEL atX + 3, atY + 4, C_BLACK
      CASE 2
        PIXEL atX + 1, atY + 3, C_BLACK
      CASE 3
        PIXEL atX + 3, atY + 1, C_BLACK
    END SELECT
  ENDIF
END SUB

SUB PacFrame
  LOCAL idx
  IF arcFull THEN
    CLS C_BLACK
    FOR idx = 0 TO PC_LAST
      PacPaintCell idx
    NEXT idx
  ELSE
    PacPaintCell pcOldPlayer
    PacPaintCell pcOldGhost(0)
    PacPaintCell pcOldGhost(1)
    PacPaintCell pcPlayer
    PacPaintCell pcGhost(0)
    PacPaintCell pcGhost(1)
  ENDIF
  PacPaintGhost 0
  PacPaintGhost 1
  PacPaintPlayer
  pcOldPlayer = pcPlayer
  pcOldGhost(0) = pcGhost(0)
  pcOldGhost(1) = pcGhost(1)
  ArcHud "PAC  " + STR$(arcPoints) + "  Z" + STR$(arcLives) + "  L" + STR$(arcLevel), C_YELLOW
  IF pcDir < 0 THEN ArcText 128, 1, "RUCH", C_CYAN
  IF pcPower > 0 THEN ArcText 134, 1, "MOC", C_CYAN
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

' -- INSTRUKCJE I PLANSZE ---------------------------------------------------

DATA "W/S LUB GORA/DOL: RUCH"
DATA "SPACJA: SERW"
DATA "KRAWEDZ ZMIENIA KAT"
DATA "MECZ DO 7 PUNKTOW"

DATA "WASD LUB STRZALKI: RUCH"
DATA "SPACJA: START"
DATA "JEDZ PUNKTY I ROSNIJ"
DATA "UWAZAJ NA SCIANY I OGON"

DATA "A/D LUB LEWO/PRAWO: RUCH"
DATA "SPACJA: STRZAL  F: AUTO"
DATA "OSLONY NISZCZA SIE"
DATA "ZATRZYMAJ KOLEJNE FALE"

DATA "WASD LUB STRZALKI: RUCH"
DATA "ZBIERZ WSZYSTKIE KROPKI"
DATA "DUZA KROPKA DAJE MOC"
DATA "UNIKAJ DUCHOW. Z = ZYCIA"

DATA "A/D RUCH  S OPUSZCZANIE"
DATA "W/Z: OBROT W OBIE STRONY"
DATA "SPACJA: TWARDY ZRZUT"
DATA "WYPELNIAJ CALE LINIE"

DATA "A/D LUB LEWO/PRAWO: RUCH"
DATA "SPACJA: WYSTRZEL PILKE"
DATA "KRAWEDZ ZMIENIA KAT"
DATA "BIALA RYSA: DWA TRAFIENIA"

DATA "#######################"
DATA "#O...................O#"
DATA "#.##.#..#.#.#.#..#.##.#"
DATA "#....#..#.....#..#....#"
DATA "####.#..#.#.#.#..#.####"
DATA ".....#..#.G.G.#..#....."
DATA "####.#..#.#.#.#..#.####"
DATA "#....#..#.....#..#....#"
DATA "#.##.#..#.#.#.#..#.##.#"
DATA "#O.........P.........O#"
DATA "#######################"

DATA "#######################"
DATA "#O...................O#"
DATA "#.###.#.###.###.#.###.#"
DATA "#.....#.........#.....#"
DATA "#.#.###.#.#.#.#.###.#.#"
DATA "....#...#.G.G.#...#...."
DATA "#.#.#.#.#.#.#.#.#.#.#.#"
DATA "#...#.#.........#.#...#"
DATA "#.#.#.#.###.###.#.#.#.#"
DATA "#O.........P.........O#"
DATA "#######################"

' Tetromina I, O, T, S, Z, J, L. Po cztery obroty, wspolrzedne XY.
DATA "01112131", "20212223", "32221202", "13121110"
DATA "10201121", "10201121", "10201121", "10201121"
DATA "10011121", "21101112", "12211101", "01121110"
DATA "10200111", "21221011", "12022111", "01001211"
DATA "00101121", "20211112", "22121101", "02011110"
DATA "00011121", "20101112", "22211101", "02121110"
DATA "20011121", "22101112", "02211101", "00121110"
