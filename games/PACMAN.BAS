' MINI PAC-MAN v1.0 PL - Pico Arcade, edycja samodzielna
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

CONST GAME_TITLE$ = "MINI PAC-MAN"
CONST GAME_INK = C_YELLOW

CONST AR_RUNNING = 0
CONST AR_LOST = 1
CONST AR_WON = 2
CONST AR_MENU = 3
CONST AR_REPLAY = 4

CONST PC_COLS = 23
CONST PC_ROWS = 11
CONST PC_LAST = PC_COLS * PC_ROWS - 1

DIM arcDiffName$(3), arcHelpLine$(3), arcBest(3)
DIM arcDiff, arcState, arcPoints, arcPeriod, arcDirty, arcNewBest
DIM arcLives, arcLevel, arcFull
DIM arcDX(3), arcDY(3)

DIM pcMap$(21), pcTile(PC_LAST), pcGhost(1), pcStart(1)
DIM pcGhostDir(1), pcGhostWait(1), pcOldGhost(1)
DIM pcPlayer, pcOldPlayer, pcHome, pcDir, pcTurn
DIM pcLeft, pcPower, pcBeat, pcCrash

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
  FOR rowNo = 0 TO 21
    READ pcMap$(rowNo)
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
    arcLives = 0
    arcLevel = 1
    arcNewBest = 0
    PacStart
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
          PacKey keyIn$
      END SELECT
      IF arcState = AR_RUNNING AND TIMER >= nextAt THEN
        nextAt = TIMER
        PacTick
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
  PacFrame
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

DATA "WASD LUB STRZALKI: RUCH"
DATA "ZBIERZ WSZYSTKIE KROPKI"
DATA "DUZA KROPKA DAJE MOC"
DATA "UNIKAJ DUCHOW. Z = ZYCIA"

' Dwa labirynty po 11 wierszy.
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
