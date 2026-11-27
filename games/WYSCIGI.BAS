' WYSCIGI v2.0 PL - Pico Arcade, edycja pozioma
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

CONST GAME_TITLE$ = "WYSCIGI"
CONST GAME_INK = C_CYAN

CONST AR_RUNNING = 0
CONST AR_LOST = 1
CONST AR_MENU = 3
CONST AR_REPLAY = 4

DIM arcDiffName$(3), arcHelpLine$(3), arcBest(3)
DIM arcDiff, arcState, arcPoints, arcPeriod, arcDirty, arcNewBest
DIM arcLevel, arcLives
CONST RACE_ROAD = &H18202D
CONST RACE_GRASS = &H123D23
CONST RACE_EDGE = &H3D7F39
DIM raceLane(5), raceY(5), raceActive(5)
DIM racePlayer, raceClock, raceDelay, racePassed, raceBoost, raceSafe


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
  racePassed = 0
  RaceResetRoad
  RacePace
END SUB

SUB RaceResetRoad
  LOCAL carNo
  FOR carNo = 0 TO 5
    raceActive(carNo) = 0
  NEXT carNo
  racePlayer = 1
  raceClock = 0
  raceDelay = 6
  raceBoost = 0
  raceSafe = 16
END SUB

SUB RacePace
  arcPeriod = MAX(28, 80 - 10 * arcDiff - 3 * (arcLevel - 1))
END SUB

FUNCTION RaceHit()
  LOCAL carNo
  RaceHit = 0
  FOR carNo = 0 TO 5
    IF raceActive(carNo) AND raceLane(carNo) = racePlayer THEN
      IF raceY(carNo) >= 52 AND raceY(carNo) <= 76 THEN
        RaceHit = 1
        EXIT FUNCTION
      ENDIF
    ENDIF
  NEXT carNo
END FUNCTION

SUB RaceCrash
  arcLives = arcLives - 1
  IF arcLives = 0 THEN
    arcState = AR_LOST
  ELSE
    RaceResetRoad
  ENDIF
  arcDirty = 1
END SUB

SUB GameKey(keyIn$)
  LOCAL oldLane
  oldLane = racePlayer
  SELECT CASE keyIn$
    CASE "A"
      IF racePlayer > 0 THEN racePlayer = racePlayer - 1
    CASE "D"
      IF racePlayer < 2 THEN racePlayer = racePlayer + 1
    CASE " ", "W"
      raceBoost = 12
      arcDirty = 1
  END SELECT
  IF racePlayer <> oldLane THEN
    arcDirty = 1
    IF RaceHit() THEN RaceCrash
  ENDIF
END SUB

SUB GameTick
  LOCAL carNo, stepSize
  stepSize = 1
  IF raceBoost > 0 THEN
    stepSize = 2
    raceBoost = raceBoost - 1
  ENDIF
  raceClock = (raceClock + stepSize) MOD 14
  IF raceSafe > 0 THEN raceSafe = raceSafe - 1

  FOR carNo = 0 TO 5
    IF raceActive(carNo) THEN
      raceY(carNo) = raceY(carNo) + stepSize
      IF raceY(carNo) > 77 THEN
        raceActive(carNo) = 0
        racePassed = racePassed + 1
        arcPoints = arcPoints + 10
        arcLevel = 1 + INT(racePassed / 8)
      ENDIF
    ENDIF
  NEXT carNo
  IF RaceHit() THEN
    RaceCrash
    EXIT SUB
  ENDIF

  raceDelay = raceDelay - stepSize
  IF raceDelay <= 0 THEN
    FOR carNo = 0 TO 5
      IF raceActive(carNo) = 0 THEN
        raceActive(carNo) = 1
        raceLane(carNo) = INT(RND * 3)
        raceY(carNo) = 1
        EXIT FOR
      ENDIF
    NEXT carNo
    raceDelay = 25 - 2 * arcDiff + INT(RND * 5)
  ENDIF
  RacePace
  arcDirty = 1
END SUB

SUB RaceCar(laneNo, atY, ink)
  LOCAL atX
  atX = 22 + 38 * laneNo
  ArcBox atX - 6, atY + 2, 2, 3, C_BLACK
  ArcBox atX + 5, atY + 2, 2, 3, C_BLACK
  ArcBox atX - 6, atY + 9, 2, 3, C_BLACK
  ArcBox atX + 5, atY + 9, 2, 3, C_BLACK
  ArcBox atX - 4, atY, 9, 13, ink
  ArcBox atX - 2, atY + 3, 5, 5, C_DARK
  ArcBox atX - 2, atY + 3, 5, 1, C_CYAN
  ArcBox atX - 3, atY, 2, 1, C_WHITE
  ArcBox atX + 2, atY, 2, 1, C_WHITE
  ArcBox atX - 3, atY + 12, 2, 1, C_RED
  ArcBox atX + 2, atY + 12, 2, 1, C_RED
END SUB

SUB GameFrame
  LOCAL rowNo, carNo, ink, boostInk
  CLS C_BLACK
  ArcHud "RACE " + STR$(arcPoints) + "  Z" + STR$(arcLives) + "  L" + STR$(arcLevel), C_CYAN
  BOX 3, 13, 116, 65, 0, RACE_GRASS, RACE_GRASS
  BOX 11, 13, 100, 65, 0, RACE_ROAD, RACE_ROAD
  LINE 10, 13, 10, 77, 1, C_WHITE
  LINE 111, 13, 111, 77, 1, C_WHITE
  FOR rowNo = 0 TO 77 STEP 14
    ArcBox 3, rowNo + raceClock, 6, 5, RACE_EDGE
    ArcBox 113, rowNo + raceClock, 6, 5, RACE_EDGE
    ArcBox 41, rowNo + raceClock, 1, 6, C_WHITE
    ArcBox 79, rowNo + raceClock, 1, 6, C_WHITE
  NEXT rowNo
  FOR carNo = 0 TO 5
    IF raceActive(carNo) THEN
      ink = C_ORANGE
      IF carNo MOD 3 = 1 THEN ink = C_PINK
      IF carNo MOD 3 = 2 THEN ink = C_YELLOW
      RaceCar raceLane(carNo), raceY(carNo), ink
    ENDIF
  NEXT carNo
  ink = C_CYAN
  IF raceSafe MOD 4 < 2 THEN ink = C_WHITE
  RaceCar racePlayer, 64, ink

  LINE 121, 14, 121, 77, 1, C_BLUE
  ArcText 125, 17, "TURBO", C_YELLOW
  BOX 125, 29, 30, 5, 1, C_BLUE, C_BLACK
  boostInk = C_DARK
  IF raceBoost > 0 THEN boostInk = C_ORANGE
  BOX 126, 30, MAX(1, INT(28 * raceBoost / 12)), 3, 0, boostInk, boostInk
  ArcText 125, 42, "A/D", C_WHITE
  ArcText 125, 53, "SPAC.", C_WHITE
  ArcText 125, 68, "P/M", C_LILAC
END SUB

DATA "A/D LUB LEWO/PRAWO: PAS"
DATA "SPACJA LUB W: TURBO"
DATA "OMIJAJ AUTA, MASZ 3 ZYCIA"
DATA "PUNKTY ZWIEKSZAJA TEMPO"
