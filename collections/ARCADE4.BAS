' PICO ARCADE 4 v2.2 PL - cztery gry w jednym programie
' Waveshare RP2040-LCD-0.96 Rev 2.0 | PicoMite MMBasic 7.000057
' LCD 160x80 w poziomie. Sterowanie z terminala USB.
' W/S lub strzalki wybieraja gre, Enter zatwierdza. Klawisze 1-4 otwieraja menu gry.
' W grze P otwiera pauze, M wraca do menu danej gry.
' WYBOR GIER lub X w menu gry wraca do listy czterech gier.
' R pokazuje rekordy wybranej gry. X na liscie gier konczy program.
' Rekordy i poziomy trudnosci sa zapisywane w A:/PA4DATA0.DAT i A:/PA4DATA1.DAT.
' Transfer w konsoli: XMODEM RECEIVE "A:/ARCADE4.BAS"
' Po przeslaniu pliku wpisz
' RUN "A:/ARCADE4.BAS"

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

CONST AR_RUNNING = 0
CONST AR_LOST = 1
CONST AR_MENU = 3
CONST AR_REPLAY = 4
CONST AR_SAVE_PAYLOAD = 125
CONST AR_SAVE_LENGTH = 131
CONST AR_SCORE_MAX = 999999999

DIM arcNames$(4), arcHelpLine$(4, 3), arcDiffName$(3)
DIM arcTint(4), arcGameDiff(4), arcBest(4, 3)
DIM arcName$, arcGame, arcColor
DIM arcDiff, arcState, arcPoints, arcPeriod, arcDirty, arcNewBest
DIM arcLevel, arcLives
DIM arcSavePending, arcSavedSlot, arcSavedRevision
CONST RACE_ROAD = &H18202D
CONST RACE_GRASS = &H123D23
CONST RACE_EDGE = &H3D7F39
DIM raceLane(5), raceY(5), raceActive(5)
DIM racePlayer, raceClock, raceDelay, racePassed, raceBoost, raceSafe
DIM raceStreak, raceBonus
CONST TANK_FLOOR = &H071510
CONST TANK_WALL = &HA94C27
CONST TANK_LIGHT = &HF1914B
DIM tankWall(21, 8), tankDx(3), tankDy(3)
DIM tankEx(4), tankEy(4), tankEd(4), tankHP(4)
DIM tankBx(4), tankBy(4), tankBd(4), tankShot(4)
DIM tankX, tankY, tankDir, tankClock, tankShield, tankRemaining, tankMoveEvery
CONST FROG_WATER = &H07275B
CONST FROG_BANK = &H174C28
CONST FROG_WAVE = &H15569B
CONST FROG_LOG = &H9F5A2C
CONST FROG_BARK = &HE9A84B
DIM frogDir(8), frogPhase(8), frogSpan(8), frogWidth(8), frogEvery(8)
DIM frogGoalX(2), frogHome(2)
DIM frogX, frogY, frogClock, frogSaved, frogFlyX
CONST FILL_FLOOR = &H07091B
CONST FILL_AIM = &H5CD6A6
CONST FILL_ALERT = 18
DIM fillField(13, 8)
DIM fillX, fillShotX, fillShotY, fillShotLive, fillLines, fillWait, fillMaxWait
DIM fillFlash, fillFlashRow
CONST RACE_MIN_PERIOD = 40
CONST RACE_MIN_GAP = 55
DIM raceLastLane

IF MM.HRES <> 160 OR MM.VRES <> 80 THEN
  PRINT "PICO ARCADE 4: wymagany skonfigurowany LCD 160x80."
  PRINT "Sprawdz wymiary: PRINT MM.HRES, MM.VRES"
  END
ENDIF

ArcInit
RANDOMIZE TIMER
FRAMEBUFFER CREATE
FRAMEBUFFER WRITE F
ArcLauncher
ArcSaveProgress
FRAMEBUFFER WRITE N
FRAMEBUFFER CLOSE F
CLS C_BLACK
PRINT "PICO ARCADE 4 - koniec."
END

SUB ArcInit
  LOCAL gameNo, rowNo
  arcDiffName$(1) = "LATWY"
  arcDiffName$(2) = "NORMALNY"
  arcDiffName$(3) = "TRUDNY"
  arcNames$(1) = "WYSCIGI"
  arcNames$(2) = "CZOLGI"
  arcNames$(3) = "ZABA"
  arcNames$(4) = "FILL SHOOT"
  arcTint(1) = C_CYAN
  arcTint(2) = C_GREEN
  arcTint(3) = C_GREEN
  arcTint(4) = C_PINK
  FOR gameNo = 1 TO 4
    arcGameDiff(gameNo) = 2
    FOR rowNo = 0 TO 3
      READ arcHelpLine$(gameNo, rowNo)
    NEXT rowNo
  NEXT gameNo
  ArcLoadProgress
END SUB

SUB ArcSelect(gameNo)
  arcGame = gameNo
  arcName$ = arcNames$(gameNo)
  arcColor = arcTint(gameNo)
  arcDiff = arcGameDiff(gameNo)
END SUB

SUB ArcLauncher
  LOCAL choice, rowNo, keyIn$
  choice = 0
  DO
    ArcTitle "PICO ARCADE 4  v2.2", C_CYAN
    FOR rowNo = 0 TO 3
      ArcRow 18 + 11 * rowNo, STR$(rowNo + 1) + " " + arcNames$(rowNo + 1), choice = rowNo, arcTint(rowNo + 1)
    NEXT rowNo
    ArcText 7, 61, "REKORD: " + STR$(arcBest(choice + 1, arcGameDiff(choice + 1))), C_YELLOW
    ArcText 4, 72, "1-4 ENT  R REK  X WYJDZ", C_LILAC
    FRAMEBUFFER COPY F,N
    keyIn$ = ArcWaitKey$()
    SELECT CASE keyIn$
      CASE "W"
        choice = (choice + 3) MOD 4
      CASE "S"
        choice = (choice + 1) MOD 4
      CASE "X", CHR$(27)
        EXIT SUB
      CASE "R"
        ArcSelect choice + 1
        ArcScores
      CASE CHR$(13), " ", "1", "2", "3", "4"
        IF keyIn$ >= "1" AND keyIn$ <= "4" THEN choice = VAL(keyIn$) - 1
        ArcSelect choice + 1
        ArcGameMenu
        ArcStoreDifficulty
    END SELECT
  LOOP
END SUB

SUB ArcStoreDifficulty
  IF arcGameDiff(arcGame) <> arcDiff THEN
    arcGameDiff(arcGame) = arcDiff
    arcSavePending = 1
  ENDIF
  ArcSaveProgress
END SUB

FUNCTION ArcSavePath$(slotNo)
  ArcSavePath$ = "A:/PA4DATA" + STR$(slotNo) + ".DAT"
END FUNCTION

FUNCTION ArcReadSave$(slotNo)
  LOCAL fileName$, saveLine$, readOK
  ArcReadSave$ = ""
  fileName$ = ArcSavePath$(slotNo)
  ON ERROR SKIP 1
  OPEN fileName$ FOR INPUT AS #1
  IF MM.ERRNO <> 0 THEN EXIT FUNCTION
  ON ERROR SKIP 1
  LINE INPUT #1, saveLine$
  readOK = MM.ERRNO = 0
  ON ERROR SKIP 1
  CLOSE #1
  IF readOK AND MM.ERRNO = 0 THEN ArcReadSave$ = saveLine$
END FUNCTION

FUNCTION ArcSaveChecksum(payload$)
  LOCAL digitNo, value
  value = 0
  FOR digitNo = 1 TO LEN(payload$)
    value = (value * 131 + ASC(MID$(payload$, digitNo, 1))) MOD 1000000
  NEXT digitNo
  ArcSaveChecksum = value
END FUNCTION

FUNCTION ArcSaveRevision(saveLine$)
  LOCAL digitNo, digit
  ArcSaveRevision = 0
  IF LEN(saveLine$) <> AR_SAVE_LENGTH THEN EXIT FUNCTION
  IF LEFT$(saveLine$, 4) <> "PA42" THEN EXIT FUNCTION
  FOR digitNo = 5 TO AR_SAVE_LENGTH
    digit = ASC(MID$(saveLine$, digitNo, 1))
    IF digit < 48 OR digit > 57 THEN EXIT FUNCTION
  NEXT digitNo
  IF VAL(MID$(saveLine$, AR_SAVE_PAYLOAD + 1, 6)) <> ArcSaveChecksum(LEFT$(saveLine$, AR_SAVE_PAYLOAD)) THEN EXIT FUNCTION
  ArcSaveRevision = VAL(MID$(saveLine$, 5, 9))
END FUNCTION

SUB ArcLoadProgress
  LOCAL slotNo, revision, saveLine$, newest$, gameNo, diffNo, atPos
  arcSavedSlot = 1
  arcSavedRevision = 0
  arcSavePending = 0
  FOR slotNo = 0 TO 1
    saveLine$ = ArcReadSave$(slotNo)
    revision = ArcSaveRevision(saveLine$)
    IF revision > arcSavedRevision THEN
      arcSavedSlot = slotNo
      arcSavedRevision = revision
      newest$ = saveLine$
    ENDIF
  NEXT slotNo
  IF arcSavedRevision = 0 THEN EXIT SUB
  atPos = 14
  FOR gameNo = 1 TO 4
    arcGameDiff(gameNo) = MAX(1, MIN(3, VAL(MID$(newest$, atPos, 1))))
    atPos = atPos + 1
    FOR diffNo = 1 TO 3
      arcBest(gameNo, diffNo) = VAL(MID$(newest$, atPos, 9))
      atPos = atPos + 9
    NEXT diffNo
  NEXT gameNo
END SUB

SUB ArcSaveProgress
  LOCAL slotNo, revision, saveLine$, fileName$, gameNo, diffNo, writeOK
  IF arcSavePending = 0 THEN EXIT SUB
  slotNo = 1 - arcSavedSlot
  revision = arcSavedRevision + 1
  saveLine$ = "PA42" + STR$(revision, 9, 0, "0")
  FOR gameNo = 1 TO 4
    saveLine$ = saveLine$ + STR$(arcGameDiff(gameNo))
    FOR diffNo = 1 TO 3
      saveLine$ = saveLine$ + STR$(arcBest(gameNo, diffNo), 9, 0, "0")
    NEXT diffNo
  NEXT gameNo
  saveLine$ = saveLine$ + STR$(ArcSaveChecksum(saveLine$), 6, 0, "0")
  fileName$ = ArcSavePath$(slotNo)
  ' Poprzedni zapis pozostaje dostepny, az nowy da sie odczytac w calosci.
  ON ERROR SKIP 1
  OPEN fileName$ FOR OUTPUT AS #1
  IF MM.ERRNO <> 0 THEN EXIT SUB
  ON ERROR SKIP 1
  PRINT #1, saveLine$
  writeOK = MM.ERRNO = 0
  ON ERROR SKIP 1
  CLOSE #1
  IF writeOK = 0 OR MM.ERRNO <> 0 THEN EXIT SUB
  IF ArcReadSave$(slotNo) <> saveLine$ THEN EXIT SUB
  arcSavedSlot = slotNo
  arcSavedRevision = revision
  arcSavePending = 0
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
    ArcTitle arcName$, arcColor
    ArcRow 18, "GRAJ", choice = 0, arcColor
    ArcRow 29, "INSTRUKCJA", choice = 1, arcColor
    ArcRow 40, "POZIOM: " + arcDiffName$(arcDiff), choice = 2, arcColor
    ArcRow 51, "WYBOR GIER", choice = 3, arcColor
    ArcText 7, 61, "REKORD: " + STR$(arcBest(arcGame, arcDiff)), C_YELLOW
    ArcText 4, 72, "W/S ENT R REK X WYBOR", C_LILAC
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
            ArcStoreDifficulty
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
  ArcTitle arcName$ + " / POMOC", arcColor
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
  LOCAL idx, atY, keyIn$
  ArcTitle arcName$ + " / REKORDY", arcColor
  FOR idx = 1 TO 3
    atY = 21 + 12 * (idx - 1)
    ArcRow atY, arcDiffName$(idx), idx = arcDiff, arcColor
    TEXT 151, atY, STR$(arcBest(arcGame, idx)), "RT", 7, 1, C_WHITE, -1
  NEXT idx
  IF arcSavePending THEN
    ArcText 7, 58, "BLAD ZAPISU NA A:", C_ORANGE
  ELSE
    ArcText 7, 58, "ZAPIS NA A:", C_LILAC
  ENDIF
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
    IF MIN(arcPoints, AR_SCORE_MAX) > arcBest(arcGame, arcDiff) THEN
      arcBest(arcGame, arcDiff) = MIN(arcPoints, AR_SCORE_MAX)
      arcNewBest = 1
      arcSavePending = 1
      ArcSaveProgress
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
    ArcTitle arcName$ + " / PAUZA", C_YELLOW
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
    ArcTitle arcName$ + " / WYNIK", arcColor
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
  SELECT CASE arcGame
    CASE 1
      RaceStart
    CASE 2
      TankStart
    CASE 3
      FrogStart
    CASE 4
      FillStart
  END SELECT
END SUB

SUB GameKey(keyIn$)
  SELECT CASE arcGame
    CASE 1
      RaceKey keyIn$
    CASE 2
      TankKey keyIn$
    CASE 3
      FrogKey keyIn$
    CASE 4
      FillKey keyIn$
  END SELECT
END SUB

SUB GameTick
  SELECT CASE arcGame
    CASE 1
      RaceTick
    CASE 2
      TankTick
    CASE 3
      FrogTick
    CASE 4
      FillTick
  END SELECT
END SUB

SUB GameFrame
  SELECT CASE arcGame
    CASE 1
      RaceFrame
    CASE 2
      TankFrame
    CASE 3
      FrogFrame
    CASE 4
      FillFrame
  END SELECT
END SUB

SUB RaceStart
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
  raceDelay = 14
  raceLastLane = -1
  raceBoost = 0
  raceSafe = 16
  raceStreak = 0
  raceBonus = 0
END SUB

SUB RacePace
  arcPeriod = MAX(RACE_MIN_PERIOD, 80 - 10 * arcDiff - 3 * (arcLevel - 1))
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

SUB RaceKey(keyIn$)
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

SUB RaceTick
  LOCAL carNo, stepSize
  stepSize = 1
  IF raceBoost > 0 THEN
    stepSize = 2
    raceBoost = raceBoost - 1
  ENDIF
  raceClock = (raceClock + stepSize) MOD 14
  IF raceSafe > 0 THEN raceSafe = raceSafe - 1
  IF raceBonus > 0 THEN raceBonus = raceBonus - 1

  FOR carNo = 0 TO 5
    IF raceActive(carNo) THEN
      raceY(carNo) = raceY(carNo) + stepSize
      IF raceY(carNo) > 77 THEN
        raceActive(carNo) = 0
        racePassed = racePassed + 1
        arcPoints = arcPoints + 10
        raceStreak = raceStreak + 1
        IF raceStreak MOD 5 = 0 THEN
          arcPoints = arcPoints + 30
          raceBonus = 24
        ENDIF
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
        IF raceLastLane < 0 THEN
          raceLane(carNo) = INT(RND * 3)
        ELSE
          raceLane(carNo) = (raceLastLane + 1 + INT(RND * 2)) MOD 3
        ENDIF
        raceLastLane = raceLane(carNo)
        raceY(carNo) = 1
        EXIT FOR
      ENDIF
    NEXT carNo
    ' Odstep jest mierzony w pikselach, takze podczas jazdy na turbo.
    ' 55 px daje co najmniej 600 ms calkowicie wolnej drogi miedzy autami.
    raceDelay = RACE_MIN_GAP + INT(RND * 9)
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

SUB RaceFrame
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
  IF raceSafe > 0 AND raceSafe MOD 4 < 2 THEN ink = C_WHITE
  RaceCar racePlayer, 64, ink

  LINE 121, 14, 121, 77, 1, C_BLUE
  ArcText 125, 17, "TURBO", C_YELLOW
  BOX 125, 29, 30, 5, 1, C_BLUE, C_BLACK
  boostInk = C_DARK
  IF raceBoost > 0 THEN boostInk = C_ORANGE
  BOX 126, 30, MAX(1, INT(28 * raceBoost / 12)), 3, 0, boostInk, boostInk
  ArcText 125, 42, "SERIA", C_WHITE
  ArcText 125, 53, STR$(MIN(raceStreak, 99999)), C_WHITE
  IF raceBonus > 0 THEN ArcText 125, 68, "+30", C_YELLOW
END SUB


SUB TankStart
  tankDx(1) = 1
  tankDx(3) = -1
  tankDy(0) = -1
  tankDy(2) = 1
  tankMoveEvery = 5 - arcDiff
  TankWave
END SUB

SUB TankWave
  LOCAL gx, gy, wallX, wallY, layoutNo, enemyNo
  arcPeriod = 120 - 10 * arcDiff - 2 * (arcLevel - 1)
  IF arcPeriod < 70 THEN arcPeriod = 70
  FOR gy = 0 TO 8
    FOR gx = 0 TO 21
      tankWall(gx, gy) = 0
    NEXT gx
  NEXT gy
  layoutNo = (arcLevel - 1) MOD 3
  FOR gx = 0 TO 2
    wallX = 3 + 7 * gx
    SELECT CASE layoutNo
      CASE 0
        tankWall(wallX, 3) = 1
        tankWall(wallX + 1, 3) = 1
        tankWall(wallX, 4) = 1
        tankWall(wallX + 2, 5) = 1
        tankWall(wallX + 3, 5) = 1
        tankWall(wallX + 1, 6) = 1
      CASE 1
        wallY = 3 + 2 * (gx MOD 2)
        tankWall(wallX - 1, wallY) = 1
        tankWall(wallX, wallY) = 1
        tankWall(wallX + 1, wallY) = 1
        tankWall(wallX + 1, wallY + 1) = 1
        tankWall(wallX + 3, 6) = 1
      CASE 2
        tankWall(wallX, 3) = 1
        tankWall(wallX, 4) = 1
        tankWall(wallX + 2, 4) = 1
        tankWall(wallX + 2, 5) = 1
        tankWall(wallX + 4, 6) = 1
    END SELECT
  NEXT gx

  tankRemaining = 1 + arcDiff + INT((arcLevel - 1) / 3)
  IF tankRemaining > 4 THEN tankRemaining = 4
  FOR enemyNo = 1 TO 4
    tankHP(enemyNo) = 0
    tankEx(enemyNo) = 5 * enemyNo - 2
    tankEy(enemyNo) = 1 + enemyNo MOD 2
    tankEd(enemyNo) = 2
    IF enemyNo <= tankRemaining THEN tankHP(enemyNo) = 1
    tankShot(enemyNo) = 0
  NEXT enemyNo
  IF arcLevel >= 2 THEN tankHP(1 + (arcLevel - 2) MOD tankRemaining) = 2

  tankShot(0) = 0
  tankX = 10
  tankY = 7
  tankDir = 0
  tankClock = 0
  tankShield = 0
END SUB

FUNCTION TankEnemyAt(gx, gy)
  LOCAL enemyNo
  TankEnemyAt = 0
  FOR enemyNo = 1 TO 4
    IF tankHP(enemyNo) > 0 AND tankEx(enemyNo) = gx AND tankEy(enemyNo) = gy THEN
      TankEnemyAt = enemyNo
      EXIT FUNCTION
    ENDIF
  NEXT enemyNo
END FUNCTION

FUNCTION TankOpen(gx, gy)
  TankOpen = 0
  IF gx < 0 OR gx > 21 OR gy < 0 OR gy > 8 THEN EXIT FUNCTION
  IF tankWall(gx, gy) THEN EXIT FUNCTION
  IF TankEnemyAt(gx, gy) THEN EXIT FUNCTION
  IF gx = tankX AND gy = tankY THEN EXIT FUNCTION
  TankOpen = 1
END FUNCTION

SUB TankFire(shotNo)
  IF tankShot(shotNo) THEN EXIT SUB
  IF shotNo = 0 THEN
    tankBx(0) = tankX
    tankBy(0) = tankY
    tankBd(0) = tankDir
  ELSE
    tankBx(shotNo) = tankEx(shotNo)
    tankBy(shotNo) = tankEy(shotNo)
    tankBd(shotNo) = tankEd(shotNo)
  ENDIF
  tankShot(shotNo) = 1
END SUB

SUB TankKey(keyIn$)
  LOCAL gx, gy, moveDir, shotNo
  SELECT CASE keyIn$
    CASE "W"
      moveDir = 0
    CASE "D"
      moveDir = 1
    CASE "S"
      moveDir = 2
    CASE "A"
      moveDir = 3
    CASE " "
      TankFire 0
      EXIT SUB
    CASE ELSE
      EXIT SUB
  END SELECT

  tankDir = moveDir
  gx = tankX + tankDx(moveDir)
  gy = tankY + tankDy(moveDir)
  IF TankOpen(gx, gy) THEN
    tankX = gx
    tankY = gy
    FOR shotNo = 1 TO 4
      IF tankShot(shotNo) AND tankBx(shotNo) = gx AND tankBy(shotNo) = gy THEN
        tankShot(shotNo) = 0
        TankDamage
      ENDIF
    NEXT shotNo
  ENDIF
  arcDirty = 1
END SUB

SUB TankDamage
  IF tankShield > 0 OR arcState = AR_LOST THEN EXIT SUB
  arcLives = arcLives - 1
  IF arcLives = 0 THEN
    arcState = AR_LOST
  ELSE
    tankShield = 10
  ENDIF
END SUB

SUB TankHit(enemyNo)
  tankShot(0) = 0
  tankHP(enemyNo) = tankHP(enemyNo) - 1
  IF tankHP(enemyNo) > 0 THEN
    arcPoints = arcPoints + 25
    EXIT SUB
  ENDIF
  tankRemaining = tankRemaining - 1
  arcPoints = arcPoints + 100
END SUB

SUB TankAdvanceShot(shotNo)
  LOCAL gx, gy, enemyNo
  IF tankShot(shotNo) = 0 THEN EXIT SUB
  gx = tankBx(shotNo) + tankDx(tankBd(shotNo))
  gy = tankBy(shotNo) + tankDy(tankBd(shotNo))
  IF gx < 0 OR gx > 21 OR gy < 0 OR gy > 8 THEN
    tankShot(shotNo) = 0
    EXIT SUB
  ENDIF

  IF tankWall(gx, gy) THEN
    tankWall(gx, gy) = 0
    tankShot(shotNo) = 0
    EXIT SUB
  ENDIF
  IF shotNo = 0 THEN
    enemyNo = TankEnemyAt(gx, gy)
    IF enemyNo > 0 THEN
      TankHit enemyNo
      EXIT SUB
    ENDIF
  ELSE
    IF gx = tankX AND gy = tankY THEN
      tankShot(shotNo) = 0
      TankDamage
      EXIT SUB
    ENDIF
  ENDIF
  tankBx(shotNo) = gx
  tankBy(shotNo) = gy
END SUB

SUB TankEnemyMove(enemyNo)
  LOCAL ax, ay, gx, gy, moveDir, firstDir, attempt
  ax = tankX - tankEx(enemyNo)
  ay = tankY - tankEy(enemyNo)

  IF ABS(ax) > ABS(ay) THEN
    firstDir = 1
    IF ax < 0 THEN firstDir = 3
  ELSE
    firstDir = 2
    IF ay < 0 THEN firstDir = 0
  ENDIF
  IF ax = 0 OR ay = 0 THEN
    tankEd(enemyNo) = firstDir
    TankFire enemyNo
  ENDIF
  IF RND < 0.25 THEN firstDir = INT(RND * 4)
  FOR attempt = 0 TO 3
    moveDir = (firstDir + attempt) MOD 4
    gx = tankEx(enemyNo) + tankDx(moveDir)
    gy = tankEy(enemyNo) + tankDy(moveDir)
    IF TankOpen(gx, gy) THEN
      IF tankShot(0) AND tankBx(0) = gx AND tankBy(0) = gy THEN
        TankHit enemyNo
        EXIT SUB
      ENDIF
      tankEx(enemyNo) = gx
      tankEy(enemyNo) = gy
      tankEd(enemyNo) = moveDir
      EXIT FOR
    ENDIF
  NEXT attempt
  IF RND < 0.12 * arcDiff THEN TankFire enemyNo
END SUB

SUB TankTick
  LOCAL idx
  tankClock = tankClock + 1
  IF tankShield > 0 THEN tankShield = tankShield - 1

  TankAdvanceShot 0
  TankAdvanceShot 0
  FOR idx = 1 TO 4
    TankAdvanceShot idx
    IF arcState = AR_LOST THEN EXIT SUB
  NEXT idx
  IF tankRemaining = 0 THEN
    arcLevel = arcLevel + 1
    arcPoints = arcPoints + 50
    TankWave
  ELSE
    FOR idx = 1 TO 4
      IF tankHP(idx) > 0 AND (tankClock + idx) MOD tankMoveEvery = 0 THEN TankEnemyMove idx
    NEXT idx
  ENDIF
  arcDirty = 1
END SUB

SUB TankFrame
  LOCAL gx, gy, idx, atX, atY, ink
  CLS C_BLACK
  ArcHud "TANK " + STR$(arcPoints) + " Z" + STR$(arcLives) + " F" + STR$(arcLevel) + " E" + STR$(tankRemaining), C_GREEN
  BOX 2, 14, 156, 65, 1, C_BLUE, TANK_FLOOR
  FOR gy = 0 TO 8
    FOR gx = 0 TO 21
      atX = 3 + 7 * gx
      atY = 15 + 7 * gy
      IF tankWall(gx, gy) THEN
        BOX atX, atY, 7, 7, 0, TANK_WALL, TANK_WALL
        LINE atX, atY, atX + 6, atY, 1, TANK_LIGHT
        LINE atX, atY + 3, atX + 6, atY + 3, 1, TANK_FLOOR
        LINE atX + 3, atY, atX + 3, atY + 2, 1, TANK_FLOOR
        LINE atX + 1, atY + 4, atX + 1, atY + 6, 1, TANK_FLOOR
      ELSE
        IF (gx + gy) MOD 3 = 0 THEN PIXEL atX + 3, atY + 3, &H142C1C
      ENDIF
    NEXT gx
  NEXT gy

  FOR idx = 0 TO 4
    IF tankShot(idx) THEN
      atX = 6 + 7 * tankBx(idx)
      atY = 18 + 7 * tankBy(idx)
      ink = C_YELLOW
      IF idx > 0 THEN ink = C_ORANGE
      LINE atX, atY, atX - tankDx(tankBd(idx)), atY - tankDy(tankBd(idx)), 1, ink
    ENDIF
  NEXT idx
  FOR idx = 1 TO 4
    IF tankHP(idx) > 0 THEN
      ink = C_RED
      IF tankHP(idx) = 2 THEN ink = C_ORANGE
      TankSprite tankEx(idx), tankEy(idx), tankEd(idx), ink
    ENDIF
  NEXT idx
  ink = C_GREEN
  IF tankShield MOD 2 THEN ink = C_CYAN
  TankSprite tankX, tankY, tankDir, ink
END SUB

SUB TankSprite(gx, gy, faceDir, ink)
  LOCAL atX, atY, centerX, centerY
  atX = 3 + 7 * gx
  atY = 15 + 7 * gy
  centerX = atX + 3
  centerY = atY + 3
  IF faceDir MOD 2 = 0 THEN
    BOX atX, atY + 1, 2, 5, 0, &H536774, &H536774
    BOX atX + 5, atY + 1, 2, 5, 0, &H536774, &H536774
    BOX atX + 2, atY + 1, 3, 5, 0, ink, ink
  ELSE
    BOX atX + 1, atY, 5, 2, 0, &H536774, &H536774
    BOX atX + 1, atY + 5, 5, 2, 0, &H536774, &H536774
    BOX atX + 1, atY + 2, 5, 3, 0, ink, ink
  ENDIF
  LINE centerX, centerY, centerX + 3 * tankDx(faceDir), centerY + 3 * tankDy(faceDir), 1, ink
  PIXEL centerX, centerY, C_WHITE
END SUB


SUB FrogStart
  frogGoalX(0) = 3
  frogGoalX(1) = 10
  frogGoalX(2) = 18
  FrogCourse
END SUB

SUB FrogCourse
  LOCAL gy, goalNo
  frogClock = 0
  frogSaved = 0
  frogFlyX = 2 + INT(RND * 18)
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

SUB FrogKey(keyIn$)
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
  IF gy = 4 AND gx = frogFlyX THEN
    arcPoints = arcPoints + 50
    frogFlyX = -1
  ENDIF
  IF frogDir(gy) <> 0 THEN
    IF FrogOnLog(gx, gy) = 0 THEN FrogSink
  ENDIF
END SUB

SUB FrogTick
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

SUB FrogFrame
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
  IF frogFlyX >= 0 THEN
    atX = 6 + 7 * frogFlyX
    atY = 46
    PIXEL atX - 1, atY - 1, C_WHITE
    PIXEL atX + 1, atY - 1, C_WHITE
    LINE atX, atY, atX, atY + 1, 1, C_YELLOW
  ENDIF
  FrogSprite frogX, frogY
END SUB


SUB FillStart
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

SUB FillKey(keyIn$)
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

FUNCTION FillLanding(columnNo, startRow)
  LOCAL rowNo
  FillLanding = -1
  IF fillField(columnNo, startRow) THEN EXIT FUNCTION
  rowNo = startRow
  DO WHILE rowNo > 0
    IF fillField(columnNo, rowNo - 1) THEN EXIT DO
    rowNo = rowNo - 1
  LOOP
  FillLanding = rowNo
END FUNCTION

SUB FillAdvanceShot
  LOCAL landing
  landing = FillLanding(fillShotX, fillShotY)
  IF landing < 0 THEN
    fillShotLive = 0
    EXIT SUB
  ENDIF
  IF fillShotY - landing < 2 THEN
    fillShotY = landing
    FillCommit
  ELSE
    fillShotY = fillShotY - 2
  ENDIF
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

SUB FillTick
  IF fillFlash > 0 THEN
    fillFlash = fillFlash - 1
    arcDirty = 1
  ENDIF
  IF fillShotLive THEN
    FillAdvanceShot
    arcDirty = 1
  ENDIF
  fillWait = fillWait - 1
  IF fillWait MOD 4 = 0 OR fillWait = FILL_ALERT THEN arcDirty = 1
  IF fillWait = 0 THEN
    FillPush
    arcDirty = 1
  ENDIF
END SUB

SUB FillFrame
  LOCAL gx, gy, atX, atY, ink, meterWidth, landing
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
  ELSE
    landing = FillLanding(fillX, 8)
    IF landing >= 0 THEN
      atX = 3 + 8 * fillX
      atY = 16 + 6 * landing
      BOX atX, atY, 7, 5, 1, FILL_AIM
      FOR gy = landing + 1 TO 8
        PIXEL atX + 3, 18 + 6 * gy, &H167277
      NEXT gy
    ENDIF
  ENDIF

  atX = 6 + 8 * fillX
  BOX atX - 3, 73, 7, 3, 0, C_WHITE, C_WHITE
  BOX atX - 1, 70, 3, 5, 0, C_GREEN, C_GREEN
  PIXEL atX, 69, C_YELLOW
  LINE 3, 77, 114, 77, 1, C_BLUE

  ArcText 121, 17, "SPACJA", C_YELLOW
  ArcText 121, 27, "STRZAL", C_WHITE
  ArcText 121, 41, "A/D", C_CYAN
  ink = C_ORANGE
  IF fillWait <= FILL_ALERT THEN ink = C_RED
  ArcText 121, 55, "OPAD", ink
  BOX 121, 67, 36, 6, 1, C_BLUE, C_BLACK
  meterWidth = MAX(1, INT(34 * fillWait / fillMaxWait))
  BOX 122, 68, meterWidth, 4, 0, ink, ink
END SUB


DATA "A/D LUB LEWO/PRAWO: PAS"
DATA "SPACJA LUB W: TURBO"
DATA "OMIJAJ AUTA, MASZ 3 ZYCIA"
DATA "SERIA 5 AUT: BONUS +30"
DATA "WASD LUB STRZALKI: RUCH"
DATA "SPACJA: STRZAL"
DATA "BURZ CEGLANE OSLONY"
DATA "POMARANCZOWY: 2 STRZALY"
DATA "WASD LUB STRZALKI: SKOK"
DATA "SKACZ PO BELKACH"
DATA "MUCHA NA WYSPIE: +50"
DATA "ZAJMI 3 ZOLTE CELE U GORY"
DATA "A/D LUB LEWO/PRAWO: RUCH"
DATA "SPACJA LUB W: STRZAL"
DATA "PELNY RZAD ZNIKA: +100"
DATA "OBRYS POKAZUJE TRAFIENIE"
