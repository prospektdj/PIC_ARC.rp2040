' SPACE INVADERS v1.0 PL - Pico Arcade, edycja samodzielna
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
CONST C_MOSS = &H005500
CONST C_YELLOW = &HFFFF00
CONST C_PINK = &HFF55FF
CONST C_LILAC = &HFFAAFF
CONST C_ORANGE = &HFF5500

CONST GAME_TITLE$ = "SPACE INVADERS"
CONST GAME_INK = C_PINK

CONST AR_RUNNING = 0
CONST AR_LOST = 1
CONST AR_WON = 2
CONST AR_MENU = 3
CONST AR_REPLAY = 4

CONST IV_COLS = 9
CONST IV_LAST = 26

DIM arcDiffName$(3), arcHelpLine$(3), arcBest(3)
DIM arcDiff, arcState, arcPoints, arcPeriod, arcDirty, arcNewBest
DIM arcLives, arcLevel, arcDrive, arcDriveUntil

DIM ivAlive(IV_LAST), ivShield(23), ivEX(1), ivEY(1)
DIM ivShip, ivX, ivY, ivDir, ivCount, ivBeat, ivFrame
DIM ivShotX, ivShotY, ivFireWait, ivSafe, ivAuto, ivFireAt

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
    arcDrive = 0
    arcDriveUntil = 0
    arcNewBest = 0
    InvStart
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
          InvKey keyIn$
      END SELECT
      IF arcState = AR_RUNNING AND TIMER >= nextAt THEN
        nextAt = TIMER
        IF nextAt > arcDriveUntil THEN arcDrive = 0
        InvTick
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
  InvFrame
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

DATA "A/D LUB LEWO/PRAWO: RUCH"
DATA "SPACJA: STRZAL  F: AUTO"
DATA "OSLONY NISZCZA SIE"
DATA "ZATRZYMAJ KOLEJNE FALE"
