' PICO PLIKI 1.1 | PIC_ARC.rp2040
' Waveshare RP2040-LCD-0.96, PicoMite MMBasic 7.00.00RC7, LCD 160x80.
' Tera Term (USB): XMODEM RECEIVE "A:/PLIKI.BAS", wyslij plik, RUN "A:/PLIKI.BAS".
' F10/Tab/M menu, F1 pomoc, F2 zmien nazwe, F3 wlasciwosci, F4/K Kosz.
' F6/E: Otworz za pomoca. Notatnik 1.2 zainstaluj jako NOTATNIK.BAS lub EDIT.BAS.
' Inny program BASIC otrzymuje pelna sciezke pliku w MM.CMDLINE$.
' Enter otwiera, Backspace cofa, Del/U usuwa, R przywraca z Kosza, Q konczy.
' A: flash; B: karta SD jesli jest skonfigurowana w PicoMite. 1/2 zmienia dysk.
' Data utworzenia jest zapisywana dla nowych obiektow utworzonych tutaj
' przy ustawionym zegarze. Modyfikacje odczytuje MM.INFO$(MODIFIED ...).
' Kosz jest na tym samym dysku co plik. _PICARCF, _PICACFG i .PFD to dane programu.
' Limit sciezek obslugi tego PicoMite: 60 bajtow bez prefiksu dysku.
' Ustaw zegar w konsoli: DATE$ = "DD-MM-RRRR", TIME$ = "GG:MM:SS".
' Zapis plikow z Notatnika pozostaje niezalezny od rejestru .PFD.

OPTION EXPLICIT
OPTION DEFAULT INTEGER
OPTION BASE 0

CONST PATH_LIMIT = 60, CACHE_SIZE = 15, VIEW_SIZE = 3
CONST ITEM_FILE = 1, ITEM_DIR = 2, ITEM_UP = 3, ITEM_TRASH = 4
CONST STORE_DIR = "/_PICARCF", STORE_STAGE = "/_PICACFG", STORE_ID = "PICOFILE1", DATE_FILE = ".PFD"
CONST K_UP = 128, K_DOWN = 129, K_LEFT = 130, K_RIGHT = 131
CONST K_HOME = 134, K_END = 135, K_PGUP = 136, K_PGDN = 137
CONST K_F1 = 145, K_F2 = 146, K_F3 = 147, K_F4 = 148, K_F5 = 149, K_F6 = 150, K_F10 = 154
CONST ACT_OPEN = 1, ACT_INFO = 2, ACT_RENAME = 3, ACT_REMOVE = 4, ACT_NEW = 5, ACT_EXIT = 6
CONST ACT_GRID = 7, ACT_LIST = 8, ACT_REFRESH = 9, ACT_FLASH = 10, ACT_SD = 11, ACT_HELP = 12
CONST ACT_TRASH = 13, ACT_RESTORE = 14, ACT_OPEN_WITH = 15

CONST INK = &H000000, PAPER = &HFFFFFF, DESK = &H00FFFF
CONST TITLE_BLUE = &H0000FF, SHADE = &H004000, FACE = PAPER
CONST FOLDER_YELLOW = &HFFFF00, FOLDER_TAB = &HFF8000, TEAL = &H00FFFF

DIM itemName$(CACHE_SIZE - 1), itemId$(CACHE_SIZE - 1) LENGTH 8
DIM itemKind(CACHE_SIZE - 1), menuText$(6) LENGTH 23, menuCmd(6)
DIM activeDrive$, launchDrive$, directoryPath$, message$, pendingKey$, polish$
DIM ownProgram$, nextProgram$, nextArgs$
DIM inTrash, gridView, finished, selection, returnSelection, nameShift, lastWasCR
DIM listingFirst, listingCount, foundFocus, scanError, trashNumber, menuCount, persistDateOk
DIM wordProps$, wordRename$, wordDelete$, wordBack$, wordOpenWith$, polishBits$

IF MM.HRES <> 160 OR MM.VRES <> 80 THEN
  PRINT "PLIKI: wymagany ekran 160x80 w poziomie (PRINT MM.HRES, MM.VRES)."
  END
ENDIF

polish$ = CHR$(196) + CHR$(133) + CHR$(196) + CHR$(132) + CHR$(196) + CHR$(135) + CHR$(196) + CHR$(134)
polish$ = polish$ + CHR$(196) + CHR$(153) + CHR$(196) + CHR$(152) + CHR$(197) + CHR$(130) + CHR$(197) + CHR$(129)
polish$ = polish$ + CHR$(197) + CHR$(132) + CHR$(197) + CHR$(131) + CHR$(195) + CHR$(179) + CHR$(195) + CHR$(147)
polish$ = polish$ + CHR$(197) + CHR$(155) + CHR$(197) + CHR$(154) + CHR$(197) + CHR$(186) + CHR$(197) + CHR$(185)
polish$ = polish$ + CHR$(197) + CHR$(188) + CHR$(197) + CHR$(187)
wordProps$ = "W" + MID$(polish$, 13, 2) + "a" + MID$(polish$, 25, 2) + "ciwo" + MID$(polish$, 25, 2) + MID$(polish$, 5, 2) + "i"
wordRename$ = "Zmie" + MID$(polish$, 17, 2) + " nazw" + MID$(polish$, 9, 2)
wordDelete$ = "Usu" + MID$(polish$, 17, 2)
wordBack$ = "Wr" + MID$(polish$, 21, 2) + MID$(polish$, 5, 2)
wordOpenWith$ = "Otw" + MID$(polish$, 21, 2) + "rz za pomoc" + MID$(polish$, 1, 2)

' Mapy 6x8 znakow z czcionki PICO NOTATNIK.
polishBits$ = polishBits$ + CHR$(0) + CHR$(7) + CHR$(2) + CHR$(122) + CHR$(39) + CHR$(134) + CHR$(114) + CHR$(40) + CHR$(190) + CHR$(138) + CHR$(40) + CHR$(134)
polishBits$ = polishBits$ + CHR$(16) + CHR$(135) + CHR$(34) + CHR$(130) + CHR$(39) + CHR$(0) + CHR$(17) + CHR$(200) + CHR$(160) + CHR$(130) + CHR$(7) + CHR$(0)
polishBits$ = polishBits$ + CHR$(0) + CHR$(7) + CHR$(34) + CHR$(250) + CHR$(7) + CHR$(6) + CHR$(250) + CHR$(8) + CHR$(60) + CHR$(130) + CHR$(15) + CHR$(140)
polishBits$ = polishBits$ + CHR$(96) + CHR$(130) + CHR$(140) + CHR$(96) + CHR$(135) + CHR$(0) + CHR$(130) + CHR$(9) + CHR$(40) + CHR$(194) + CHR$(15) + CHR$(128)
polishBits$ = polishBits$ + CHR$(16) + CHR$(139) + CHR$(50) + CHR$(138) + CHR$(40) + CHR$(128) + CHR$(18) + CHR$(44) + CHR$(178) + CHR$(170) + CHR$(104) + CHR$(128)
polishBits$ = polishBits$ + CHR$(16) + CHR$(135) + CHR$(34) + CHR$(138) + CHR$(39) + CHR$(0) + CHR$(17) + CHR$(200) + CHR$(162) + CHR$(138) + CHR$(39) + CHR$(0)
polishBits$ = polishBits$ + CHR$(16) + CHR$(135) + CHR$(160) + CHR$(112) + CHR$(47) + CHR$(0) + CHR$(17) + CHR$(232) + CHR$(32) + CHR$(112) + CHR$(47) + CHR$(0)
polishBits$ = polishBits$ + CHR$(16) + CHR$(143) + CHR$(132) + CHR$(33) + CHR$(15) + CHR$(128) + CHR$(19) + CHR$(224) + CHR$(132) + CHR$(33) + CHR$(15) + CHR$(128)
polishBits$ = polishBits$ + CHR$(32) + CHR$(15) + CHR$(132) + CHR$(33) + CHR$(15) + CHR$(128) + CHR$(35) + CHR$(224) + CHR$(132) + CHR$(33) + CHR$(15) + CHR$(128)
polishBits$ = polishBits$ + CHR$(64) + CHR$(128) + CHR$(0) + CHR$(0) + CHR$(0) + CHR$(0)

launchDrive$ = MM.INFO$(DRIVE)
ON ERROR SKIP 1
ownProgram$ = MM.INFO$(CURRENT)
FRAMEBUFFER CREATE
FRAMEBUFFER WRITE F
gridView = 1
FmSwitchDrive "A:"
FmResume MM.CMDLINE$
PRINT "PICO PLIKI - klawiatura przez Tera Term. F1 pomoc, Q wyjscie."
DO
  FmDrawBrowser -1
  FmHandle FmKey$()
LOOP UNTIL finished
FRAMEBUFFER WRITE N
FRAMEBUFFER CLOSE F
CLS DESK
IF nextProgram$ <> "" THEN
  DRIVE LEFT$(nextProgram$, 2)
  RUN nextProgram$, nextArgs$
ENDIF
ON ERROR SKIP 1
DRIVE launchDrive$
END

SUB FmHandle(pressed$)
  LOCAL keyCode, action, stepBy
  message$ = ""
  IF LEN(pressed$) <> 1 THEN EXIT SUB
  pressed$ = UCASE$(pressed$)
  keyCode = ASC(pressed$)
  SELECT CASE keyCode
    CASE K_UP, K_DOWN
      stepBy = 1
      IF gridView THEN stepBy = VIEW_SIZE
      IF keyCode = K_UP THEN stepBy = -stepBy
      FmSelect selection + stepBy
    CASE K_LEFT, K_RIGHT
      stepBy = 1
      IF keyCode = K_LEFT THEN stepBy = -1
      IF gridView THEN
        FmSelect selection + stepBy
      ELSE
        nameShift = MAX(0, MIN(FmCells(itemName$(FmIndex())) - 21, nameShift + 4 * stepBy))
      ENDIF
    CASE K_PGUP
      FmSelect selection - VIEW_SIZE
    CASE K_PGDN
      FmSelect selection + VIEW_SIZE
    CASE K_HOME
      FmSelect 0
    CASE K_END
      FmSelect listingCount - 1
    CASE 8, 27
      FmUp
    CASE 9, K_F10, 77  ' Tab / F10 / M
      action = FmMenu()
    CASE 13
      action = ACT_OPEN
    CASE K_F1, 72
      action = ACT_HELP
    CASE K_F2, 90
      action = ACT_RENAME
    CASE K_F3, 87
      action = ACT_INFO
    CASE K_F4, 75
      action = ACT_TRASH
    CASE K_F5
      action = ACT_REFRESH
    CASE K_F6, 69
      action = ACT_OPEN_WITH
    CASE 127, 85
      action = ACT_REMOVE
    CASE 82
      action = ACT_RESTORE
    CASE 78
      action = ACT_NEW
    CASE 81
      action = ACT_EXIT
    CASE 49
      action = ACT_FLASH
    CASE 50
      action = ACT_SD
  END SELECT
  SELECT CASE action
    CASE ACT_OPEN
      FmOpen
    CASE ACT_OPEN_WITH
      FmOpenWith
    CASE ACT_INFO
      FmProperties
    CASE ACT_RENAME
      FmRename
    CASE ACT_REMOVE
      IF inTrash THEN
        FmPurge
      ELSE
        FmTrashMove
      ENDIF
    CASE ACT_NEW
      FmNew
    CASE ACT_EXIT
      finished = 1
    CASE ACT_GRID, ACT_LIST
      gridView = (action = ACT_GRID)
      nameShift = 0
    CASE ACT_REFRESH
      ON ERROR SKIP 1
      DRIVE activeDrive$
      FmRefresh ""
    CASE ACT_FLASH
      FmSwitchDrive "A:"
    CASE ACT_SD
      FmSwitchDrive "B:"
    CASE ACT_HELP
      FmHelp
    CASE ACT_TRASH
      FmToggleTrash
    CASE ACT_RESTORE
      FmRestore
  END SELECT
END SUB

SUB FmSwitchDrive(nextDrive$)
  LOCAL cardState$
  IF nextDrive$ = "B:" THEN
    ON ERROR SKIP 1
    cardState$ = UCASE$(MM.INFO$(SDCARD))
    IF MM.ERRNO <> 0 OR cardState$ <> "READY" THEN
      message$ = "B: brak karty SD"
      EXIT SUB
    ENDIF
  ENDIF
  ON ERROR SKIP 1
  DRIVE nextDrive$
  IF MM.ERRNO <> 0 THEN
    message$ = "Dysk niedostepny"
    EXIT SUB
  ENDIF
  activeDrive$ = nextDrive$
  directoryPath$ = "/"
  inTrash = 0
  selection = 0
  trashNumber = 0
  FmRefresh ""
END SUB

SUB FmResume(args$)
  LOCAL target$
  IF LEFT$(args$, 6) <> "FMRET|" THEN EXIT SUB
  target$ = MID$(args$, 9)
  IF NOT FmFullPathValid(target$) THEN EXIT SUB
  IF MID$(args$, 8, 1) = "A" OR MID$(args$, 8, 1) = "B" THEN launchDrive$ = MID$(args$, 8, 1) + ":"
  gridView = (MID$(args$, 7, 1) = "I")
  IF LEFT$(target$, 2) <> activeDrive$ THEN FmSwitchDrive LEFT$(target$, 2)
  IF LEFT$(target$, 2) <> activeDrive$ THEN EXIT SUB
  target$ = MID$(target$, 3)
  directoryPath$ = FmParent$(target$)
  IF directoryPath$ <> "/" THEN
    IF FmType(LEFT$(directoryPath$, LEN(directoryPath$) - 1)) <> ITEM_DIR THEN directoryPath$ = "/"
  ENDIF
  FmRefresh FmLeaf$(target$)
END SUB

FUNCTION FmIndex()
  FmIndex = selection - listingFirst
END FUNCTION

SUB FmSelect(indexWanted)
  selection = MAX(0, MIN(listingCount - 1, indexWanted))
  nameShift = 0
  IF selection < listingFirst OR selection >= listingFirst + CACHE_SIZE THEN FmRefresh ""
END SUB

SUB FmRefresh(focus$)
  LOCAL firstItem
  nameShift = 0
  firstItem = selection - (selection MOD CACHE_SIZE)
  FmReadDirectory firstItem, focus$
  IF foundFocus >= 0 THEN selection = foundFocus
  selection = MAX(0, MIN(listingCount - 1, selection))
  IF selection < listingFirst OR selection >= listingFirst + CACHE_SIZE THEN
    firstItem = selection - (selection MOD CACHE_SIZE)
    FmReadDirectory firstItem, ""
  ENDIF
  IF scanError THEN message$ = "Blad odczytu katalogu"
END SUB

SUB FmReadDirectory(firstItem, focus$)
  LOCAL entry$, masks$, origin$, objectKind, hiddenStore, hiddenStage, hiddenDates, passNo
  listingCount = 0
  listingFirst = firstItem
  foundFocus = -1
  scanError = 0
  IF inTrash OR directoryPath$ <> "/" THEN
    FmRecordItem "..", "", ITEM_UP, focus$
  ELSE
    FmRecordItem "Kosz", "", ITEM_TRASH, focus$
  ENDIF
  IF inTrash THEN
    IF FmStoreReady() = 0 THEN EXIT SUB
    masks$ = STORE_DIR + "/T*"
    ON ERROR SKIP 1
    entry$ = DIR$(activeDrive$ + masks$, DIR)
    DO WHILE MM.ERRNO = 0 AND entry$ <> ""
      IF FmSlotValid(entry$) THEN
        origin$ = FmOrigin$(entry$)
        IF origin$ <> "" THEN
          objectKind = ITEM_FILE
          IF MID$(origin$, 4, 1) = "D" THEN objectKind = ITEM_DIR
          FmRecordItem FmLeaf$(MID$(origin$, 24)), entry$, objectKind, focus$
        ENDIF
      ENDIF
      ON ERROR SKIP 1
      entry$ = DIR$()
    LOOP
    scanError = (MM.ERRNO <> 0)
    EXIT SUB
  ENDIF

  IF directoryPath$ = "/" THEN
    hiddenStore = FmStoreReady()
    hiddenStage = FmIsStore(STORE_STAGE)
  ENDIF
  IF LEN(directoryPath$ + DATE_FILE) <= PATH_LIMIT THEN hiddenDates = FmDateOwned(directoryPath$ + DATE_FILE)
  masks$ = directoryPath$ + "*"
  FOR passNo = ITEM_DIR TO ITEM_FILE STEP -1
    IF passNo = ITEM_DIR THEN
      ON ERROR SKIP 1
      entry$ = DIR$(activeDrive$ + masks$, DIR)
    ELSE
      ON ERROR SKIP 1
      entry$ = DIR$(activeDrive$ + masks$, FILE)
    ENDIF
    DO WHILE MM.ERRNO = 0 AND entry$ <> ""
      IF entry$ <> "." AND entry$ <> ".." THEN
        IF NOT (hiddenStore AND FmSame(entry$, MID$(STORE_DIR, 2))) THEN
          IF NOT (hiddenStage AND FmSame(entry$, MID$(STORE_STAGE, 2))) THEN
            IF NOT (hiddenDates AND FmSame(entry$, DATE_FILE)) THEN FmRecordItem entry$, "", passNo, focus$
          ENDIF
        ENDIF
      ENDIF
      ON ERROR SKIP 1
      entry$ = DIR$()
    LOOP
    IF MM.ERRNO <> 0 THEN
      scanError = 1
      EXIT FOR
    ENDIF
  NEXT passNo
END SUB

SUB FmRecordItem(label$, slot$, objectKind, focus$)
  LOCAL cacheIndex
  cacheIndex = listingCount - listingFirst
  IF cacheIndex >= 0 AND cacheIndex < CACHE_SIZE THEN
    itemName$(cacheIndex) = label$
    itemKind(cacheIndex) = objectKind
    itemId$(cacheIndex) = slot$
  ENDIF
  IF focus$ <> "" AND objectKind <= ITEM_DIR THEN
    IF inTrash THEN
      IF FmSame(slot$, focus$) THEN foundFocus = listingCount
    ELSE
      IF FmSame(label$, focus$) THEN foundFocus = listingCount
    ENDIF
  ENDIF
  INC listingCount
END SUB

SUB FmToggleTrash
  IF inTrash THEN
    inTrash = 0
    selection = returnSelection
  ELSE
    inTrash = 1
    returnSelection = selection
    selection = 0
  ENDIF
  FmRefresh ""
END SUB

SUB FmUp
  LOCAL oldName$
  IF inTrash THEN
    FmToggleTrash
  ELSEIF directoryPath$ <> "/" THEN
    oldName$ = LEFT$(directoryPath$, LEN(directoryPath$) - 1)
    directoryPath$ = FmParent$(oldName$)
    selection = 0
    FmRefresh FmLeaf$(oldName$)
  ENDIF
END SUB

SUB FmOpen
  LOCAL objectKind, target$, extension$
  objectKind = itemKind(FmIndex())
  IF objectKind = ITEM_UP THEN
    FmUp
    EXIT SUB
  ENDIF
  IF objectKind = ITEM_TRASH THEN
    FmToggleTrash
    EXIT SUB
  ENDIF
  IF inTrash THEN
    FmProperties
    EXIT SUB
  ENDIF
  target$ = FmTarget$()
  IF target$ = "" THEN EXIT SUB
  IF objectKind = ITEM_DIR THEN
    IF LEN(target$) + 2 > PATH_LIMIT THEN
      message$ = "Za dluga sciezka"
      EXIT SUB
    ENDIF
    IF FmType(target$) <> ITEM_DIR THEN
      message$ = "Folder niedostepny"
      EXIT SUB
    ENDIF
    directoryPath$ = target$ + "/"
    selection = 0
    FmRefresh ""
  ELSE
    extension$ = UCASE$(RIGHT$(target$, 4))
    IF extension$ = ".TXT" OR extension$ = ".BAS" THEN
      FmPreview target$
    ELSE
      FmProperties
    ENDIF
  ENDIF
END SUB

SUB FmOpenWith
  LOCAL filePath$, target$, appPath$, extension$, picked, hint$, editorLabel$, editorVersion
  IF inTrash THEN
    message$ = "Najpierw przywroc plik"
    EXIT SUB
  ENDIF
  IF itemKind(FmIndex()) <> ITEM_FILE THEN
    message$ = "Zaznacz plik"
    EXIT SUB
  ENDIF
  target$ = FmTarget$()
  IF target$ = "" THEN EXIT SUB
  IF FmType(target$) <> ITEM_FILE THEN
    message$ = "Plik niedostepny"
    EXIT SUB
  ENDIF
  filePath$ = activeDrive$ + target$
  extension$ = UCASE$(RIGHT$(target$, 4))
  menuCount = 0
  IF extension$ = ".TXT" OR extension$ = ".BAS" THEN
    appPath$ = FmEditor$(editorVersion)
    SELECT CASE editorVersion
      CASE 0
        editorLabel$ = "Notatnik [brak]"
      CASE 1
        editorLabel$ = "Notatnik [aktualizuj]"
      CASE 2
        editorLabel$ = "Notatnik " + FmLeaf$(appPath$)
    END SELECT
    FmMenuAdd editorLabel$, 1
    FmMenuAdd "Podglad", 2
  ENDIF
  FmMenuAdd "Inny program .BAS", 3
  picked = FmChoices(wordOpenWith$, 0)
  IF picked < 0 THEN EXIT SUB
  SELECT CASE menuCmd(picked)
    CASE 1
      IF editorVersion <> 2 THEN
        message$ = "Wgraj Notatnik 1.2"
        EXIT SUB
      ENDIF
    CASE 2
      FmPreview target$
      EXIT SUB
    CASE 3
      appPath$ = FmEditName$("Sciezka programu .BAS", activeDrive$ + directoryPath$, 1)
      IF appPath$ = "" THEN EXIT SUB
      IF FmSamePath(appPath$, filePath$) OR FmSamePath(appPath$, ownProgram$) THEN
        message$ = "Wybierz inny program"
        EXIT SUB
      ENDIF
      IF NOT FmProgramExists(appPath$) THEN
        message$ = "Brak programu .BAS"
        EXIT SUB
      ENDIF
      editorVersion = FmEditorVersion(appPath$)
      IF editorVersion = 1 THEN
        message$ = "Wgraj Notatnik 1.2"
        EXIT SUB
      ENDIF
  END SELECT
  IF editorVersion = 2 AND extension$ <> ".TXT" AND extension$ <> ".BAS" THEN
    message$ = "Notatnik: pliki TXT/BAS"
    EXIT SUB
  ENDIF
  nextProgram$ = appPath$
  nextArgs$ = filePath$
  IF editorVersion = 2 AND FmFullPathValid(ownProgram$) THEN
    hint$ = "L"
    IF gridView THEN hint$ = "I"
    nextArgs$ = "FMOPEN|" + hint$
    IF launchDrive$ = "B:" THEN
      nextArgs$ = nextArgs$ + "B"
    ELSE
      nextArgs$ = nextArgs$ + "A"
    ENDIF
    nextArgs$ = nextArgs$ + ownProgram$ + "|" + filePath$
  ENDIF
  finished = 1
END SUB

FUNCTION FmEditor$(selectedVersion)
  LOCAL candidate$, best$, candidateVersion, indexAt, hasCard, cardState$
  selectedVersion = 0
  hasCard = (activeDrive$ = "B:")
  IF NOT hasCard THEN
    ON ERROR SKIP 1
    cardState$ = UCASE$(MM.INFO$(SDCARD))
    hasCard = (MM.ERRNO = 0 AND cardState$ = "READY")
  ENDIF
  FOR indexAt = 0 TO 3
    candidate$ = "A:/"
    IF indexAt >= 2 THEN
      IF NOT hasCard THEN EXIT FOR
      candidate$ = "B:/"
    ENDIF
    IF indexAt MOD 2 = 0 THEN
      candidate$ = candidate$ + "EDIT.BAS"
    ELSE
      candidate$ = candidate$ + "NOTATNIK.BAS"
    ENDIF
    candidateVersion = FmEditorVersion(candidate$)
    IF candidateVersion = 2 THEN
      selectedVersion = 2
      FmEditor$ = candidate$
      EXIT FUNCTION
    ENDIF
    IF candidateVersion = 1 AND best$ = "" THEN
      selectedVersion = 1
      best$ = candidate$
    ENDIF
  NEXT indexAt
  FmEditor$ = best$
END FUNCTION

FUNCTION FmEditorVersion(appPath$)
  LOCAL signature$, gotLine
  IF NOT FmProgramExists(appPath$) THEN EXIT FUNCTION
  ON ERROR SKIP 1
  OPEN appPath$ FOR INPUT AS #1
  IF MM.ERRNO <> 0 THEN EXIT FUNCTION
  ON ERROR SKIP 1
  LINE INPUT #1, signature$
  gotLine = (MM.ERRNO = 0)
  ON ERROR SKIP 1
  CLOSE #1
  IF NOT gotLine THEN EXIT FUNCTION
  IF INSTR(signature$, "PICO NOTATNIK") = 0 THEN EXIT FUNCTION
  FmEditorVersion = 1
  IF INSTR(signature$, "[FMOPEN]") > 0 THEN FmEditorVersion = 2
END FUNCTION

FUNCTION FmProgramExists(appPath$)
  LOCAL found
  IF NOT FmFullPathValid(appPath$) OR UCASE$(RIGHT$(appPath$, 4)) <> ".BAS" THEN EXIT FUNCTION
  ON ERROR SKIP 1
  found = MM.INFO(EXISTS FILE appPath$)
  FmProgramExists = (MM.ERRNO = 0 AND found = 1)
END FUNCTION

FUNCTION FmSamePath(first$, second$)
  IF LEFT$(first$, 2) = "B:" THEN
    FmSamePath = (UCASE$(first$) = UCASE$(second$))
  ELSE
    FmSamePath = (first$ = second$)
  ENDIF
END FUNCTION

FUNCTION FmFullPathValid(path$)
  LOCAL volume$
  volume$ = UCASE$(LEFT$(path$, 2))
  IF volume$ <> "A:" AND volume$ <> "B:" THEN EXIT FUNCTION
  FmFullPathValid = FmPathValid(MID$(path$, 3))
END FUNCTION

FUNCTION FmTarget$()
  LOCAL objectKind, candidate$
  objectKind = itemKind(FmIndex())
  IF objectKind > ITEM_DIR THEN
    message$ = "Wybierz plik lub folder"
    EXIT FUNCTION
  ENDIF
  IF LEN(directoryPath$) + LEN(itemName$(FmIndex())) > PATH_LIMIT THEN
    message$ = "Za dluga sciezka"
    EXIT FUNCTION
  ENDIF
  candidate$ = directoryPath$ + itemName$(FmIndex())
  IF NOT FmPathValid(candidate$) THEN
    message$ = "Nazwa lub sciezka poza limitem"
    EXIT FUNCTION
  ENDIF
  FmTarget$ = candidate$
END FUNCTION

FUNCTION FmLeaf$(path$)
  LOCAL at
  at = LEN(path$)
  DO WHILE at > 0
    IF MID$(path$, at, 1) = "/" THEN EXIT DO
    INC at, -1
  LOOP
  IF at < LEN(path$) THEN FmLeaf$ = MID$(path$, at + 1)
END FUNCTION

FUNCTION FmParent$(path$)
  FmParent$ = LEFT$(path$, LEN(path$) - LEN(FmLeaf$(path$)))
END FUNCTION

FUNCTION FmSame(first$, second$)
  IF activeDrive$ = "B:" THEN
    FmSame = (UCASE$(first$) = UCASE$(second$))
  ELSE
    FmSame = (first$ = second$)
  ENDIF
END FUNCTION

FUNCTION FmNameValid(leaf$)
  LOCAL at, one$, code
  IF leaf$ = "" OR leaf$ = "." OR leaf$ = ".." THEN EXIT FUNCTION
  FOR at = 1 TO LEN(leaf$)
    one$ = MID$(leaf$, at, 1)
    code = ASC(one$)
    IF code < 32 OR code = 127 THEN EXIT FUNCTION
    IF INSTR("/:*?<>|" + CHR$(34) + CHR$(92), one$) > 0 THEN EXIT FUNCTION
  NEXT at
  FmNameValid = 1
END FUNCTION

FUNCTION FmPathValid(path$)
  LOCAL at, tail$, piece$
  IF LEN(path$) < 2 OR LEN(path$) > PATH_LIMIT OR LEFT$(path$, 1) <> "/" THEN EXIT FUNCTION
  tail$ = MID$(path$, 2)
  DO
    at = INSTR(tail$, "/")
    IF at = 0 THEN EXIT DO
    piece$ = LEFT$(tail$, at - 1)
    IF NOT FmNameValid(piece$) THEN EXIT FUNCTION
    tail$ = MID$(tail$, at + 1)
  LOOP
  FmPathValid = FmNameValid(tail$)
END FUNCTION

FUNCTION FmType(path$)
  LOCAL found
  FmType = -1
  IF LEN(path$) > PATH_LIMIT THEN EXIT FUNCTION
  ON ERROR SKIP 1
  found = MM.INFO(EXISTS FILE activeDrive$ + path$)
  IF MM.ERRNO <> 0 THEN EXIT FUNCTION
  IF found = 1 THEN
    FmType = ITEM_FILE
    EXIT FUNCTION
  ENDIF
  ON ERROR SKIP 1
  found = MM.INFO(EXISTS DIR activeDrive$ + path$)
  IF MM.ERRNO <> 0 OR found < 0 THEN EXIT FUNCTION
  FmType = 0
  IF found THEN FmType = ITEM_DIR
END FUNCTION

FUNCTION FmMakeDir(path$)
  ON ERROR SKIP 1
  MKDIR activeDrive$ + path$
  FmMakeDir = (MM.ERRNO = 0)
END FUNCTION

FUNCTION FmMove(source$, dest$)
  IF FmType(dest$) <> 0 THEN EXIT FUNCTION
  ON ERROR SKIP 1
  RENAME activeDrive$ + source$ AS activeDrive$ + dest$
  FmMove = (MM.ERRNO = 0)
END FUNCTION

FUNCTION FmReadRecord$(path$)
  LOCAL fileBytes, recordData$, ok
  ON ERROR SKIP 1
  OPEN activeDrive$ + path$ FOR INPUT AS #1
  IF MM.ERRNO <> 0 THEN EXIT FUNCTION
  ON ERROR SKIP 1
  fileBytes = LOF(#1)
  IF MM.ERRNO = 0 AND fileBytes > 0 AND fileBytes <= PATH_LIMIT + 23 THEN
    ON ERROR SKIP 1
    recordData$ = INPUT$(fileBytes, #1)
    ok = (MM.ERRNO = 0 AND LEN(recordData$) = fileBytes)
  ENDIF
  ON ERROR SKIP 1
  CLOSE #1
  IF ok AND MM.ERRNO = 0 THEN FmReadRecord$ = recordData$
END FUNCTION

FUNCTION FmWriteRecord(path$, recordData$)
  LOCAL ok
  IF FmType(path$) <> 0 THEN EXIT FUNCTION
  ON ERROR SKIP 1
  OPEN activeDrive$ + path$ FOR OUTPUT AS #1
  IF MM.ERRNO <> 0 THEN EXIT FUNCTION
  ON ERROR SKIP 1
  PRINT #1, recordData$;
  ok = (MM.ERRNO = 0)
  ON ERROR SKIP 1
  CLOSE #1
  IF ok AND MM.ERRNO = 0 THEN FmWriteRecord = (FmReadRecord$(path$) = recordData$)
END FUNCTION

' Kazdy wpis Kosza ma manifest i obiekt w osobnym katalogu.
' Manifest zapisujemy i odczytujemy kontrolnie przed przeniesieniem obiektu.
FUNCTION FmIsStore(path$)
  IF FmType(path$) <> ITEM_DIR THEN EXIT FUNCTION
  FmIsStore = (FmReadRecord$(path$ + "/ID") = STORE_ID)
END FUNCTION

FUNCTION FmStoreReady()
  FmStoreReady = FmIsStore(STORE_DIR)
END FUNCTION

FUNCTION FmEnsureStore()
  FmEnsureStore = FmStoreReady()
  IF FmEnsureStore THEN EXIT FUNCTION
  IF FmType(STORE_DIR) <> 0 THEN EXIT FUNCTION
  IF NOT FmIsStore(STORE_STAGE) THEN
    IF FmType(STORE_STAGE) <> 0 THEN EXIT FUNCTION
    IF NOT FmMakeDir(STORE_STAGE) THEN EXIT FUNCTION
    IF NOT FmWriteRecord(STORE_STAGE + "/ID", STORE_ID) THEN
      ON ERROR SKIP 1
      KILL activeDrive$ + STORE_STAGE + "/ID"
      ON ERROR SKIP 1
      RMDIR activeDrive$ + STORE_STAGE
      EXIT FUNCTION
    ENDIF
  ENDIF
  FmEnsureStore = FmMove(STORE_STAGE, STORE_DIR)
END FUNCTION

FUNCTION FmSlotValid(slot$)
  LOCAL at, digit
  IF LEN(slot$) <> 7 OR LEFT$(slot$, 1) <> "T" THEN EXIT FUNCTION
  FOR at = 2 TO 7
    digit = ASC(MID$(slot$, at, 1))
    IF digit < 48 OR digit > 57 THEN EXIT FUNCTION
  NEXT at
  FmSlotValid = 1
END FUNCTION

FUNCTION FmOrigin$(slot$)
  LOCAL folder$, record$, originPath$, objectKind, realKind
  IF NOT FmSlotValid(slot$) THEN EXIT FUNCTION
  folder$ = STORE_DIR + "/" + slot$
  record$ = FmReadRecord$(folder$ + "/ORIGIN")
  IF LEN(record$) < 25 OR LEFT$(record$, 3) <> "PF1" THEN EXIT FUNCTION
  objectKind = ITEM_FILE
  SELECT CASE MID$(record$, 4, 1)
    CASE "D"
      objectKind = ITEM_DIR
    CASE "F"
      objectKind = ITEM_FILE
    CASE ELSE
      EXIT FUNCTION
  END SELECT
  originPath$ = MID$(record$, 24)
  IF NOT FmPathValid(originPath$) THEN EXIT FUNCTION
  IF FmSame(originPath$, STORE_STAGE) THEN EXIT FUNCTION
  IF FmSame(originPath$, STORE_DIR) OR FmSame(LEFT$(originPath$, LEN(STORE_DIR) + 1), STORE_DIR + "/") THEN EXIT FUNCTION
  realKind = FmType(folder$ + "/ITEM")
  IF realKind = objectKind THEN FmOrigin$ = record$
END FUNCTION

FUNCTION FmNewSlot$()
  LOCAL attempt, slot$, folder$, state
  FOR attempt = 1 TO 999999
    trashNumber = (trashNumber MOD 999999) + 1
    slot$ = "T" + RIGHT$("000000" + STR$(trashNumber), 6)
    folder$ = STORE_DIR + "/" + slot$
    state = FmType(folder$)
    IF state = 0 THEN
      IF FmMakeDir(folder$) THEN FmNewSlot$ = slot$
      EXIT FUNCTION
    ENDIF
    IF state < 0 THEN EXIT FUNCTION
  NEXT attempt
END FUNCTION

SUB FmCleanSlot(folder$)
  IF FmType(folder$ + "/ITEM") <> 0 THEN EXIT SUB
  ON ERROR SKIP 1
  KILL activeDrive$ + folder$ + "/ORIGIN"
  ON ERROR SKIP 1
  RMDIR activeDrive$ + folder$
END SUB

SUB FmTrashMove
  LOCAL source$, folder$, slot$, objectKind, record$, itemTag$, created$, checkPath$, longest
  source$ = FmTarget$()
  IF source$ = "" THEN EXIT SUB
  objectKind = itemKind(FmIndex())
  IF NOT FmConfirm("Przeniesc do Kosza?", FmLeaf$(source$)) THEN EXIT SUB
  IF FmType(source$) <> objectKind THEN
    FmRefresh ""
    message$ = "Element niedostepny"
    EXIT SUB
  ENDIF
  IF objectKind = ITEM_DIR THEN
    checkPath$ = STORE_DIR + "/T000000/ITEM"
    longest = PATH_LIMIT - MAX(0, LEN(checkPath$) - LEN(source$))
    IF NOT FmTreeFits(source$, longest) THEN
      message$ = "Za dlugie sciezki w folderze"
      EXIT SUB
    ENDIF
  ENDIF
  IF NOT FmEnsureStore() THEN
    message$ = "Kosz niedostepny"
    EXIT SUB
  ENDIF
  slot$ = FmNewSlot$()
  IF slot$ = "" THEN
    message$ = "Brak miejsca w Koszu"
    EXIT SUB
  ENDIF
  folder$ = STORE_DIR + "/" + slot$
  itemTag$ = "F"
  IF objectKind = ITEM_DIR THEN itemTag$ = "D"
  created$ = FmCreated$(source$)
  IF created$ = "" THEN created$ = SPACE$(19)
  record$ = "PF1" + itemTag$ + created$ + source$
  IF NOT FmWriteRecord(folder$ + "/ORIGIN", record$) THEN
    FmCleanSlot folder$
    message$ = "Blad zapisu Kosza"
    EXIT SUB
  ENDIF
  IF NOT FmMove(source$, folder$ + "/ITEM") THEN
    FmCleanSlot folder$
    message$ = "Przeniesienie nieudane"
    EXIT SUB
  ENDIF
  FmWriteDate source$, ""
  FmRefresh ""
  message$ = "Przeniesiono do Kosza"
END SUB

SUB FmRestore
  LOCAL slot$, origin$, target$, folder$, parent$, created$, targetState
  IF NOT inTrash OR itemKind(FmIndex()) > ITEM_DIR THEN
    message$ = "Wybierz element w Koszu"
    EXIT SUB
  ENDIF
  slot$ = itemId$(FmIndex())
  origin$ = FmOrigin$(slot$)
  IF origin$ = "" THEN
    FmRefresh ""
    message$ = "Wpis niedostepny"
    EXIT SUB
  ENDIF
  target$ = MID$(origin$, 24)
  parent$ = FmParent$(target$)
  IF parent$ <> "/" THEN
    IF FmType(LEFT$(parent$, LEN(parent$) - 1)) <> ITEM_DIR THEN
      message$ = "Brak folderu docelowego"
      EXIT SUB
    ENDIF
  ENDIF
  targetState = FmType(target$)
  IF targetState <> 0 THEN
    message$ = "Nazwa jest juz zajeta"
    IF targetState < 0 THEN message$ = "Blad dostepu do folderu"
    EXIT SUB
  ENDIF
  IF NOT FmConfirm("Przywroc element?", activeDrive$ + target$) THEN EXIT SUB
  folder$ = STORE_DIR + "/" + slot$
  IF NOT FmMove(folder$ + "/ITEM", target$) THEN
    message$ = "Przywrocenie nieudane"
    EXIT SUB
  ENDIF
  FmCleanSlot folder$
  created$ = MID$(origin$, 5, 19)
  IF NOT FmDateValid(created$) THEN created$ = ""
  FmWriteDate target$, created$
  FmRefresh ""
  message$ = "Przywrocono element"
  IF created$ <> "" AND NOT persistDateOk THEN message$ = "Przywr. bez daty utw."
END SUB

SUB FmPurge
  LOCAL slot$, origin$, folder$, failed
  IF NOT inTrash OR itemKind(FmIndex()) > ITEM_DIR THEN
    message$ = "Wybierz element w Koszu"
    EXIT SUB
  ENDIF
  slot$ = itemId$(FmIndex())
  origin$ = FmOrigin$(slot$)
  IF origin$ = "" THEN
    FmRefresh ""
    message$ = "Wpis niedostepny"
    EXIT SUB
  ENDIF
  IF NOT FmConfirm("Usun trwale?", FmLeaf$(MID$(origin$, 24))) THEN EXIT SUB
  folder$ = STORE_DIR + "/" + slot$
  FmDrawDialog "KOSZ", "CZEKAJ..."
  FmText 13, 38, "Usuwanie elementu", 22, INK
  FRAMEBUFFER COPY F,N
  failed = FmDeleteTree(folder$ + "/ITEM")
  IF NOT failed THEN FmCleanSlot folder$
  FmRefresh ""
  IF failed THEN
    message$ = "Przerwano. Reszta w Koszu"
  ELSE
    message$ = "Usunieto trwale"
  ENDIF
END SUB

' Bez rekurencji i bez KILL z maska. Nowy odczyt po kazdej zmianie katalogu.
FUNCTION FmDeleteTree(root$)
  LOCAL node$, scan$, entry$, slotKind
  FmDeleteTree = 1
  node$ = root$
  DO
    slotKind = FmType(node$)
    SELECT CASE slotKind
      CASE ITEM_FILE
        ON ERROR SKIP 1
        KILL activeDrive$ + node$
        IF MM.ERRNO <> 0 THEN EXIT FUNCTION
      CASE ITEM_DIR
        scan$ = node$ + "/*"
        IF LEN(scan$) > PATH_LIMIT THEN EXIT FUNCTION
        ON ERROR SKIP 1
        entry$ = DIR$(activeDrive$ + scan$, ALL)
        IF MM.ERRNO <> 0 THEN EXIT FUNCTION
        DO WHILE entry$ = "." OR entry$ = ".."
          ON ERROR SKIP 1
          entry$ = DIR$()
          IF MM.ERRNO <> 0 THEN EXIT FUNCTION
        LOOP
        IF entry$ <> "" THEN
          IF LEN(node$ + "/" + entry$) > PATH_LIMIT OR NOT FmNameValid(entry$) THEN
            EXIT FUNCTION
          ENDIF
          node$ = node$ + "/" + entry$
          CONTINUE DO
        ENDIF
        ON ERROR SKIP 1
        RMDIR activeDrive$ + node$
        IF MM.ERRNO <> 0 THEN EXIT FUNCTION
      CASE ELSE
        EXIT FUNCTION
    END SELECT
    IF node$ = root$ THEN EXIT DO
    node$ = FmParent$(node$)
    node$ = LEFT$(node$, LEN(node$) - 1)
  LOOP
  FmDeleteTree = 0
END FUNCTION

' Sprawdz sciezki w folderze przed przeniesieniem. Stos przechowuje pozycje podfolderow.
FUNCTION FmTreeFits(root$, pathMax)
  LOCAL nextDir(31), node$, child$, scan$, depth, seen
  node$ = root$
  DO
    scan$ = node$ + "/*"
    IF LEN(node$) + 2 > pathMax THEN EXIT FUNCTION
    IF nextDir(depth) = 0 THEN
      ON ERROR SKIP 1
      child$ = DIR$(activeDrive$ + scan$, ALL)
      DO WHILE MM.ERRNO = 0 AND child$ <> ""
        IF child$ <> "." AND child$ <> ".." THEN
          IF LEN(node$) + LEN(child$) + 1 > pathMax OR NOT FmNameValid(child$) THEN EXIT FUNCTION
        ENDIF
        ON ERROR SKIP 1
        child$ = DIR$()
      LOOP
      IF MM.ERRNO <> 0 THEN EXIT FUNCTION
    ENDIF
    ON ERROR SKIP 1
    child$ = DIR$(activeDrive$ + scan$, DIR)
    seen = 0
    DO WHILE MM.ERRNO = 0 AND child$ <> ""
      IF child$ <> "." AND child$ <> ".." THEN
        INC seen
        IF seen > nextDir(depth) THEN EXIT DO
      ENDIF
      ON ERROR SKIP 1
      child$ = DIR$()
    LOOP
    IF MM.ERRNO <> 0 THEN EXIT FUNCTION
    IF child$ <> "" THEN
      nextDir(depth) = seen
      INC depth
      nextDir(depth) = 0
      node$ = node$ + "/" + child$
    ELSE
      IF depth = 0 THEN EXIT DO
      INC depth, -1
      node$ = FmParent$(node$)
      node$ = LEFT$(node$, LEN(node$) - 1)
    ENDIF
  LOOP
  FmTreeFits = 1
END FUNCTION

SUB FmRename
  LOCAL source$, newName$, target$, created$, statusCode, objectKind, longest
  IF inTrash THEN
    message$ = "Najpierw przywroc element"
    EXIT SUB
  ENDIF
  source$ = FmTarget$()
  IF source$ = "" THEN EXIT SUB
  objectKind = itemKind(FmIndex())
  newName$ = FmEditName$(wordRename$, FmLeaf$(source$), 0)
  IF newName$ = "" OR newName$ = FmLeaf$(source$) THEN EXIT SUB
  target$ = directoryPath$ + newName$
  IF FmReserved(target$) THEN
    message$ = "Nazwa zarezerwowana"
    EXIT SUB
  ENDIF
  IF FmType(source$) <> objectKind THEN
    FmRefresh ""
    message$ = "Element niedostepny"
    EXIT SUB
  ENDIF
  statusCode = FmType(target$)
  IF statusCode <> 0 AND NOT FmSame(source$, target$) THEN
    message$ = "Nazwa jest juz zajeta"
    EXIT SUB
  ENDIF
  IF objectKind = ITEM_DIR AND LEN(target$) + 2 > PATH_LIMIT THEN
    message$ = "Za dluga sciezka"
    EXIT SUB
  ENDIF
  IF objectKind = ITEM_DIR AND LEN(target$) > LEN(source$) THEN
    longest = PATH_LIMIT - (LEN(target$) - LEN(source$))
    IF NOT FmTreeFits(source$, longest) THEN
      message$ = "Za dlugie sciezki w folderze"
      EXIT SUB
    ENDIF
  ENDIF
  created$ = FmCreated$(source$)
  IF activeDrive$ = "B:" AND statusCode = objectKind AND FmSame(source$, target$) THEN
    ' FatFS sam sprawdza tozsamosc wpisu przy zmianie wielkosci liter.
    ON ERROR SKIP 1
    RENAME activeDrive$ + source$ AS activeDrive$ + target$
    statusCode = (MM.ERRNO = 0)
  ELSE
    statusCode = FmMove(source$, target$)
  ENDIF
  IF NOT statusCode THEN
    message$ = "Zmiana nazwy nieudana"
    EXIT SUB
  ENDIF
  IF NOT FmSame(source$, target$) THEN FmWriteDate source$, ""
  FmWriteDate target$, created$
  FmRefresh newName$
  message$ = "Zmieniono nazwe"
  IF created$ <> "" AND NOT persistDateOk THEN message$ = "Zmieniono. Brak daty utw."
END SUB

SUB FmNew
  LOCAL choice, typed$, target$, objectKind, ok, created$
  IF inTrash THEN
    message$ = "Wyjdz z Kosza (Esc)"
    EXIT SUB
  ENDIF
  menuCount = 3
  menuText$(0) = "Folder"
  menuText$(1) = "Plik .TXT"
  menuText$(2) = "Program .BAS"
  choice = FmChoices("NOWY", 0)
  IF choice < 0 THEN EXIT SUB
  objectKind = ITEM_FILE
  SELECT CASE choice
    CASE 0
      objectKind = ITEM_DIR
      typed$ = FmEditName$("Nazwa folderu", "", 0)
    CASE 1
      typed$ = FmEditName$("Nazwa pliku TXT", "", 0)
    CASE 2
      typed$ = FmEditName$("Nazwa programu BAS", "", 0)
  END SELECT
  IF typed$ = "" THEN EXIT SUB
  IF choice = 1 AND UCASE$(RIGHT$(typed$, 4)) <> ".TXT" THEN typed$ = typed$ + ".TXT"
  IF choice = 2 AND UCASE$(RIGHT$(typed$, 4)) <> ".BAS" THEN typed$ = typed$ + ".BAS"
  target$ = directoryPath$ + typed$
  IF objectKind = ITEM_DIR AND LEN(target$) + 2 > PATH_LIMIT THEN
    message$ = "Za dluga sciezka"
    EXIT SUB
  ENDIF
  IF NOT FmPathValid(target$) THEN
    message$ = "Za dluga sciezka"
    EXIT SUB
  ENDIF
  IF FmReserved(target$) THEN
    message$ = "Nazwa zarezerwowana"
    EXIT SUB
  ENDIF
  IF FmType(target$) <> 0 THEN
    message$ = "Nazwa jest juz zajeta"
    EXIT SUB
  ENDIF
  IF objectKind = ITEM_DIR THEN
    ok = FmMakeDir(target$)
  ELSE
    ON ERROR SKIP 1
    OPEN activeDrive$ + target$ FOR OUTPUT AS #1
    IF MM.ERRNO = 0 THEN
      ON ERROR SKIP 1
      CLOSE #1
      ok = (MM.ERRNO = 0)
    ENDIF
  ENDIF
  IF NOT ok THEN
    FmRefresh ""
    message$ = "Tworzenie nieudane"
    EXIT SUB
  ENDIF
  created$ = FmNow$()
  FmWriteDate target$, created$
  FmRefresh typed$
  message$ = "Utworzono element"
  IF NOT persistDateOk THEN message$ = "Utw. bez zapisu daty"
  IF created$ = "" THEN message$ = "Utworzono. Ustaw zegar"
END SUB

FUNCTION FmReserved(path$)
  FmReserved = FmSame(FmLeaf$(path$), DATE_FILE) OR FmSame(path$, STORE_DIR) OR FmSame(path$, STORE_STAGE)
END FUNCTION

' Rejestr dat jest lokalny dla folderu, dzieki czemu podfoldery zachowuja dane po przeniesieniu.
FUNCTION FmDateOwned(path$)
  LOCAL recordLine$, ok
  IF FmType(path$) <> ITEM_FILE THEN EXIT FUNCTION
  ON ERROR SKIP 1
  OPEN activeDrive$ + path$ FOR INPUT AS #2
  IF MM.ERRNO <> 0 THEN EXIT FUNCTION
  ON ERROR SKIP 1
  LINE INPUT #2, recordLine$
  ok = (MM.ERRNO = 0 AND recordLine$ = "PFD1")
  ON ERROR SKIP 1
  CLOSE #2
  FmDateOwned = (ok AND MM.ERRNO = 0)
END FUNCTION

FUNCTION FmCreated$(path$)
  LOCAL datePath$, recordLine$, leaf$, stamp$, readOk
  datePath$ = FmParent$(path$) + DATE_FILE
  IF LEN(datePath$) > PATH_LIMIT OR NOT FmDateOwned(datePath$) THEN EXIT FUNCTION
  leaf$ = FmLeaf$(path$)
  ON ERROR SKIP 1
  OPEN activeDrive$ + datePath$ FOR INPUT AS #2
  IF MM.ERRNO <> 0 THEN EXIT FUNCTION
  DO
    ON ERROR SKIP 1
    readOk = EOF(#2)
    IF MM.ERRNO <> 0 THEN EXIT DO
    IF readOk THEN EXIT DO
    ON ERROR SKIP 1
    LINE INPUT #2, recordLine$
    IF MM.ERRNO <> 0 THEN EXIT DO
    IF LEN(recordLine$) > 19 AND FmSame(MID$(recordLine$, 20), leaf$) THEN stamp$ = LEFT$(recordLine$, 19)
  LOOP
  ON ERROR SKIP 1
  CLOSE #2
  IF MM.ERRNO = 0 AND readOk AND FmDateValid(stamp$) THEN FmCreated$ = stamp$
END FUNCTION

SUB FmWriteDate(path$, stamp$)
  LOCAL datePath$, modeCode, owned, recordLine$, ok
  persistDateOk = 0
  datePath$ = FmParent$(path$) + DATE_FILE
  IF LEN(datePath$) > PATH_LIMIT THEN EXIT SUB
  modeCode = FmType(datePath$)
  IF modeCode = 0 AND stamp$ = "" THEN
    persistDateOk = 1
    EXIT SUB
  ENDIF
  IF modeCode = ITEM_FILE THEN owned = FmDateOwned(datePath$)
  IF modeCode <> 0 AND NOT owned THEN EXIT SUB
  IF stamp$ = "" THEN stamp$ = SPACE$(19)
  IF modeCode = 0 THEN
    ON ERROR SKIP 1
    OPEN activeDrive$ + datePath$ FOR OUTPUT AS #2
    IF MM.ERRNO <> 0 THEN EXIT SUB
    ON ERROR SKIP 1
    PRINT #2, "PFD1"
    ok = (MM.ERRNO = 0)
  ELSE
    ON ERROR SKIP 1
    OPEN activeDrive$ + datePath$ FOR APPEND AS #2
    IF MM.ERRNO <> 0 THEN EXIT SUB
    ' Nowy wpis po separatorze, takze po przerwanym poprzednim zapisie.
    ON ERROR SKIP 1
    PRINT #2, ""
    ok = (MM.ERRNO = 0)
  ENDIF
  IF ok THEN
    recordLine$ = stamp$ + FmLeaf$(path$)
    ON ERROR SKIP 1
    PRINT #2, recordLine$
    ok = (MM.ERRNO = 0)
  ENDIF
  ON ERROR SKIP 1
  CLOSE #2
  persistDateOk = (ok AND MM.ERRNO = 0)
END SUB

FUNCTION FmNow$()
  LOCAL today$, clock$, stamp$
  today$ = DATE$
  clock$ = TIME$
  IF DATE$ <> today$ THEN
    today$ = DATE$
    clock$ = TIME$
  ENDIF
  stamp$ = RIGHT$(today$, 4) + "-" + MID$(today$, 4, 2) + "-" + LEFT$(today$, 2) + " " + clock$
  ' Poczatkowy dzien zegara PicoMite po wlaczeniu bez ustawionego RTC.
  IF LEFT$(stamp$, 10) = "2024-01-01" THEN EXIT FUNCTION
  IF FmDateValid(stamp$) THEN FmNow$ = stamp$
END FUNCTION

FUNCTION FmDateValid(stamp$)
  LOCAL yy, mm, dd, hh, minutes, seconds, digitAt, symbol$
  IF LEN(stamp$) <> 19 THEN EXIT FUNCTION
  IF MID$(stamp$, 5, 1) <> "-" OR MID$(stamp$, 8, 1) <> "-" OR MID$(stamp$, 11, 1) <> " " THEN EXIT FUNCTION
  IF MID$(stamp$, 14, 1) <> ":" OR MID$(stamp$, 17, 1) <> ":" THEN EXIT FUNCTION
  FOR digitAt = 1 TO 19
    SELECT CASE digitAt
      CASE 5, 8, 11, 14, 17
        ' Separatory sprawdzone powyzej.
      CASE ELSE
        symbol$ = MID$(stamp$, digitAt, 1)
        IF symbol$ < "0" OR symbol$ > "9" THEN EXIT FUNCTION
    END SELECT
  NEXT digitAt
  yy = VAL(LEFT$(stamp$, 4))
  mm = VAL(MID$(stamp$, 6, 2))
  dd = VAL(MID$(stamp$, 9, 2))
  hh = VAL(MID$(stamp$, 12, 2))
  minutes = VAL(MID$(stamp$, 15, 2))
  seconds = VAL(MID$(stamp$, 18, 2))
  IF yy < 1980 OR yy > 2107 OR mm < 1 OR mm > 12 OR dd < 1 OR dd > 31 THEN EXIT FUNCTION
  IF hh > 23 OR minutes > 59 OR seconds > 59 THEN EXIT FUNCTION
  FmDateValid = 1
END FUNCTION

SUB FmProperties
  LOCAL target$, origin$, slot$, shownPath$, stamp$, changed$, bytes, objectKind, info$, key$, sizeText$, shiftBy
  objectKind = itemKind(FmIndex())
  IF objectKind > ITEM_DIR THEN
    message$ = "Wybierz plik lub folder"
    EXIT SUB
  ENDIF
  IF inTrash THEN
    slot$ = itemId$(FmIndex())
    origin$ = FmOrigin$(slot$)
    IF origin$ = "" THEN
      message$ = "Wpis niedostepny"
      EXIT SUB
    ENDIF
    target$ = STORE_DIR + "/" + slot$ + "/ITEM"
    shownPath$ = activeDrive$ + MID$(origin$, 24)
    stamp$ = MID$(origin$, 5, 19)
  ELSE
    target$ = FmTarget$()
    IF target$ = "" THEN EXIT SUB
    IF FmType(target$) <> objectKind THEN
      message$ = "Element niedostepny"
      EXIT SUB
    ENDIF
    shownPath$ = activeDrive$ + target$
    stamp$ = FmCreated$(target$)
  ENDIF
  IF NOT FmDateValid(stamp$) THEN stamp$ = "brak danych"
  ON ERROR SKIP 1
  changed$ = MM.INFO$(MODIFIED activeDrive$ + target$)
  IF MM.ERRNO <> 0 OR NOT FmDateValid(changed$) THEN changed$ = "brak danych"
  IF activeDrive$ = "A:" AND LEFT$(changed$, 10) = "2024-01-01" THEN changed$ = "brak danych"
  IF objectKind = ITEM_FILE THEN
    bytes = -1
    ON ERROR SKIP 1
    OPEN activeDrive$ + target$ FOR INPUT AS #1
    IF MM.ERRNO = 0 THEN
      ON ERROR SKIP 1
      bytes = LOF(#1)
      IF MM.ERRNO <> 0 THEN bytes = -1
      ON ERROR SKIP 1
      CLOSE #1
    ENDIF
    sizeText$ = "Rozmiar niedostepny"
    IF bytes >= 0 THEN sizeText$ = "Rozmiar " + STR$(bytes) + " B"
  ELSE
    sizeText$ = "Typ: folder"
  ENDIF
  DO
    info$ = "ENTER / ESC       OK"
    IF FmCells(shownPath$) > 23 THEN info$ = "< >  SCIEZKA   ESC OK"
    FmDrawDialog wordProps$, info$
    FmText 11, 21, MID$(shownPath$, FmOffset(shownPath$, shiftBy)), 23, INK
    FmText 11, 32, sizeText$, 23, INK
    FmText 11, 42, "Utw " + stamp$, 23, INK
    FmText 11, 52, "Mod " + changed$, 23, INK
    FRAMEBUFFER COPY F,N
    key$ = FmKey$()
    SELECT CASE ASC(key$)
      CASE K_LEFT
        shiftBy = MAX(0, shiftBy - 8)
      CASE K_RIGHT
        shiftBy = MAX(0, MIN(FmCells(shownPath$) - 23, shiftBy + 8))
      CASE 13, 27, K_F3
        EXIT SUB
    END SELECT
  LOOP
END SUB

SUB FmPreview(path$)
  LOCAL position, fileBytes, consumed, block$, keyCode, failed, bye, leafName$
  LOCAL pageNo, oldestPage, pageOffset(31), rewindAt, rewindPage
  ON ERROR SKIP 1
  OPEN activeDrive$ + path$ FOR INPUT AS #1
  IF MM.ERRNO <> 0 THEN
    message$ = "Blad otwarcia pliku"
    EXIT SUB
  ENDIF
  ON ERROR SKIP 1
  fileBytes = LOF(#1)
  failed = (MM.ERRNO <> 0 OR fileBytes < 0)
  leafName$ = FmLeaf$(path$)
  DO WHILE NOT failed AND NOT bye
    block$ = FmReadPreview$(position, fileBytes)
    IF LEN(block$) <> MIN(240, fileBytes - position) THEN
      failed = 1
      EXIT DO
    ENDIF
    FmDrawDialog leafName$, "PGUP PGDN    ESC WROC"
    IF fileBytes = 0 THEN FmText 14, 35, "Pusty plik", 21, INK
    consumed = FmPreviewPage(block$, position, fileBytes, 1)
    FRAMEBUFFER COPY F,N
    keyCode = ASC(FmKey$())
    SELECT CASE keyCode
      CASE 13, 27
        bye = 1
      CASE K_HOME
        position = 0
        pageNo = 0
        oldestPage = 0
      CASE K_UP, K_LEFT, K_PGUP
        IF pageNo > 0 THEN
          INC pageNo, -1
          IF pageNo < oldestPage THEN
            ' Odtworz granice stron ze zrodla po wyczerpaniu pamieci ostatnich stron.
            rewindAt = 0
            oldestPage = MAX(0, pageNo - 31)
            FOR rewindPage = 0 TO pageNo
              pageOffset(rewindPage MOD 32) = rewindAt
              IF rewindPage < pageNo THEN
                block$ = FmReadPreview$(rewindAt, fileBytes)
                consumed = FmPreviewPage(block$, rewindAt, fileBytes, 0)
                IF consumed = 0 THEN
                  failed = 1
                  EXIT FOR
                ENDIF
                INC rewindAt, consumed
              ENDIF
            NEXT rewindPage
          ENDIF
          position = pageOffset(pageNo MOD 32)
        ENDIF
      CASE K_DOWN, K_RIGHT, K_PGDN
        IF consumed > 0 AND position + consumed < fileBytes THEN
          INC position, consumed
          INC pageNo
          pageOffset(pageNo MOD 32) = position
          oldestPage = MAX(oldestPage, pageNo - 31)
        ENDIF
    END SELECT
  LOOP
  ON ERROR SKIP 1
  CLOSE #1
  IF failed OR MM.ERRNO <> 0 THEN message$ = "Blad podgladu pliku"
END SUB

FUNCTION FmReadPreview$(position, fileBytes)
  LOCAL amount
  amount = MIN(240, fileBytes - position)
  IF amount <= 0 THEN EXIT FUNCTION
  ON ERROR SKIP 1
  SEEK #1, position + 1
  IF MM.ERRNO <> 0 THEN EXIT FUNCTION
  ON ERROR SKIP 1
  FmReadPreview$ = INPUT$(amount, #1)
END FUNCTION

' Piec wierszy na strone, z zawijaniem i bez ciecia znaku UTF-8 przy granicy bufora.
FUNCTION FmPreviewPage(block$, position, fileBytes, renderPage)
  LOCAL atByte, nextByte, rowNo, rowText$, colNo, ch, lastByte
  atByte = 1
  lastByte = LEN(block$)
  IF position + lastByte < fileBytes THEN INC lastByte, -3
  IF position = 0 AND LEFT$(block$, 3) = CHR$(239) + CHR$(187) + CHR$(191) THEN atByte = 4
  FOR rowNo = 0 TO 4
    rowText$ = ""
    colNo = 0
    DO WHILE atByte <= lastByte
      ch = ASC(MID$(block$, atByte, 1))
      IF ch = 13 OR ch = 10 THEN
        INC atByte
        IF ch = 13 AND MID$(block$, atByte, 1) = CHR$(10) THEN INC atByte
        EXIT DO
      ENDIF
      IF colNo = 22 THEN EXIT DO
      nextByte = FmNextByte(block$, atByte)
      IF renderPage THEN
        IF ch = 9 THEN
          rowText$ = rowText$ + " "
        ELSE
          rowText$ = rowText$ + MID$(block$, atByte, nextByte - atByte)
        ENDIF
      ENDIF
      atByte = nextByte
      INC colNo
    LOOP
    IF renderPage THEN FmText 13, 19 + 9 * rowNo, rowText$, 22, INK
    IF atByte > lastByte THEN EXIT FOR
  NEXT rowNo
  FmPreviewPage = atByte - 1
END FUNCTION

FUNCTION FmEditName$(caption$, typed$, fullPath)
  LOCAL cursorAt, firstCell, cursorCell, key$, keyCode, available, issue$, nextAt, added$, candidate$, invalid$
  available = PATH_LIMIT - LEN(directoryPath$)
  invalid$ = "/:*?<>|" + CHR$(34) + CHR$(92)
  IF fullPath THEN
    available = PATH_LIMIT + 2
    invalid$ = MID$(invalid$, 3)
  ENDIF
  cursorAt = LEN(typed$) + 1
  DO
    cursorCell = FmCells(LEFT$(typed$, cursorAt - 1))
    firstCell = MIN(firstCell, cursorCell)
    firstCell = MAX(firstCell, cursorCell - 21)
    FmDrawDialog caption$, "ENTER OK     ESC WROC"
    BOX 12, 28, 136, 17, 1, INK, PAPER
    FmText 15, 32, MID$(typed$, FmOffset(typed$, firstCell)), 22, INK
    LINE 15 + (cursorCell - firstCell) * 6, 41, 19 + (cursorCell - firstCell) * 6, 41, 1, TITLE_BLUE
    FmText 13, 51, issue$, 23, INK
    FRAMEBUFFER COPY F,N
    key$ = FmKey$()
    issue$ = ""
    keyCode = ASC(key$)
    IF LEN(key$) > 1 THEN keyCode = 32
    SELECT CASE keyCode
      CASE 27
        EXIT FUNCTION
      CASE 13
        IF fullPath THEN
          candidate$ = UCASE$(LEFT$(typed$, 1)) + MID$(typed$, 2)
          IF FmFullPathValid(candidate$) AND UCASE$(RIGHT$(candidate$, 4)) = ".BAS" THEN
            FmEditName$ = candidate$
            EXIT FUNCTION
          ENDIF
          issue$ = "Np. A:/EDIT.BAS"
        ELSEIF FmNameValid(typed$) AND LEFT$(typed$, 1) <> " " AND RIGHT$(typed$, 1) <> " " AND RIGHT$(typed$, 1) <> "." THEN
          FmEditName$ = typed$
          EXIT FUNCTION
        ELSE
          issue$ = "Nieprawidlowa nazwa"
        ENDIF
      CASE K_HOME
        cursorAt = 1
      CASE K_END
        cursorAt = LEN(typed$) + 1
      CASE K_LEFT, 8
        IF cursorAt > 1 THEN
          nextAt = FmPrevByte(typed$, cursorAt)
          IF keyCode = 8 THEN typed$ = LEFT$(typed$, nextAt - 1) + MID$(typed$, cursorAt)
          cursorAt = nextAt
        ENDIF
      CASE K_RIGHT, 127
        IF cursorAt <= LEN(typed$) THEN
          nextAt = FmNextByte(typed$, cursorAt)
          IF keyCode = 127 THEN
            typed$ = LEFT$(typed$, cursorAt - 1) + MID$(typed$, nextAt)
          ELSE
            cursorAt = nextAt
          ENDIF
        ENDIF
      CASE 21  ' Ctrl+U
        typed$ = ""
        cursorAt = 1
      CASE 32 TO 126
        added$ = key$
        IF LEN(typed$) + LEN(added$) > available THEN
          issue$ = "Limit dlugosci sciezki"
        ELSEIF LEN(added$) = 1 AND INSTR(invalid$, added$) > 0 THEN
          issue$ = "Niedozwolony znak"
        ELSEIF NOT fullPath AND activeDrive$ = "B:" AND LEN(added$) > 1 THEN
          issue$ = "SD: wpisz znak ASCII"
        ELSE
          typed$ = LEFT$(typed$, cursorAt - 1) + added$ + MID$(typed$, cursorAt)
          INC cursorAt, LEN(added$)
        ENDIF
    END SELECT
  LOOP
END FUNCTION

FUNCTION FmMenu()
  LOCAL activeMenu, menuAt, topRow, rowNo, keyCode, fore
  DO
    FmMenuEntries activeMenu
    menuAt = MAX(0, MIN(menuAt, menuCount - 1))
    topRow = MAX(0, MIN(menuAt, menuCount - 4))
    FmDrawBrowser activeMenu
    BOX 8, 27, 145, 39, 0, SHADE, SHADE
    BOX 5, 24, 145, 39, 1, INK, PAPER
    FOR rowNo = topRow TO MIN(topRow + 3, menuCount - 1)
      fore = INK
      IF rowNo = menuAt THEN
        BOX 7, 25 + 9 * (rowNo - topRow), 141, 9, 0, TITLE_BLUE, TITLE_BLUE
        fore = PAPER
      ENDIF
      FmText 11, 26 + 9 * (rowNo - topRow), menuText$(rowNo), 22, fore
    NEXT rowNo
    LINE 32, 69, 151, 69, 1, INK
    BOX 3, 70, 154, 8, 0, FACE, FACE
    FmText 7, 71, "< > MENU  ENTER  ESC", 24, INK
    FRAMEBUFFER COPY F,N
    keyCode = ASC(FmKey$())
    SELECT CASE keyCode
      CASE K_LEFT, K_RIGHT, 9
        IF keyCode = K_LEFT THEN
          activeMenu = (activeMenu + 2) MOD 3
        ELSE
          activeMenu = (activeMenu + 1) MOD 3
        ENDIF
        menuAt = 0
      CASE K_UP
        menuAt = (menuAt + menuCount - 1) MOD menuCount
      CASE K_DOWN
        menuAt = (menuAt + 1) MOD menuCount
      CASE 13
        FmMenu = menuCmd(menuAt)
        EXIT FUNCTION
      CASE 27, K_F10, 77, 109
        EXIT FUNCTION
    END SELECT
  LOOP
END FUNCTION

SUB FmMenuEntries(tabNo)
  menuCount = 0
  SELECT CASE tabNo
    CASE 0
      IF inTrash THEN
        FmMenuAdd wordProps$, ACT_INFO
        FmMenuAdd "Przywroc   R", ACT_RESTORE
        FmMenuAdd wordDelete$ + " trwale", ACT_REMOVE
        FmMenuAdd "Wyjdz z Kosza", ACT_TRASH
      ELSE
        FmMenuAdd "Otworz", ACT_OPEN
        FmMenuAdd wordOpenWith$ + " F6", ACT_OPEN_WITH
        FmMenuAdd wordProps$, ACT_INFO
        FmMenuAdd wordRename$, ACT_RENAME
        FmMenuAdd wordDelete$ + " do Kosza", ACT_REMOVE
        FmMenuAdd "Nowy...    N", ACT_NEW
      ENDIF
      FmMenuAdd "Zakoncz    Q", ACT_EXIT
    CASE 1
      FmMenuAdd "Ikony", ACT_GRID
      FmMenuAdd "Lista", ACT_LIST
      FmMenuAdd "Odswiez    F5", ACT_REFRESH
    CASE 2
      FmMenuAdd "A:  Flash  (1)", ACT_FLASH
      FmMenuAdd "B:  SD     (2)", ACT_SD
      FmMenuAdd "Kosz       F4", ACT_TRASH
      FmMenuAdd "Pomoc      F1", ACT_HELP
  END SELECT
END SUB

SUB FmMenuAdd(label$, action)
  menuText$(menuCount) = label$
  menuCmd(menuCount) = action
  INC menuCount
END SUB

FUNCTION FmChoices(caption$, choice)
  LOCAL at, keyCode, fore
  FmChoices = -1
  DO
    FmDrawDialog caption$, "ENTER OK     ESC WROC"
    FOR at = 0 TO menuCount - 1
      fore = INK
      IF at = choice THEN
        BOX 12, 21 + 13 * at, 134, 11, 0, TITLE_BLUE, TITLE_BLUE
        fore = PAPER
      ENDIF
      FmText 16, 23 + 13 * at, menuText$(at), 21, fore
    NEXT at
    FRAMEBUFFER COPY F,N
    keyCode = ASC(FmKey$())
    SELECT CASE keyCode
      CASE K_UP
        choice = (choice + menuCount - 1) MOD menuCount
      CASE K_DOWN
        choice = (choice + 1) MOD menuCount
      CASE 13
        FmChoices = choice
        EXIT FUNCTION
      CASE 27
        EXIT FUNCTION
    END SELECT
  LOOP
END FUNCTION

FUNCTION FmConfirm(question$, label$)
  LOCAL keyCode
  FmDrawDialog "POTWIERDZENIE", "T TAK  N NIE  ESC WROC"
  FmText 13, 24, question$, 23, INK
  FmText 13, 42, label$, 22, TITLE_BLUE
  FRAMEBUFFER COPY F,N
  DO
    keyCode = ASC(UCASE$(FmKey$()))
    SELECT CASE keyCode
      CASE 84
        FmConfirm = 1
        EXIT FUNCTION
      CASE 13, 27, 78
        EXIT FUNCTION
    END SELECT
  LOOP
END FUNCTION

SUB FmHelp
  LOCAL pageNo, keyCode
  DO
    FmDrawDialog "POMOC " + STR$(pageNo + 1) + "/3", "ENTER DALEJ  ESC WROC"
    SELECT CASE pageNo
      CASE 0
        FmText 13, 21, "Strzalki  Wybierz", 22, INK
        FmText 13, 30, "Enter     Otworz", 22, INK
        FmText 13, 39, "Backspace Wroc", 22, INK
        FmText 13, 48, "F10/Tab/M Menu", 22, INK
        FmText 13, 57, "Q         Wyjdz", 22, INK
      CASE 1
        FmText 13, 21, "F2 / Z  " + wordRename$, 22, INK
        FmText 13, 30, "F3 / W  " + wordProps$, 22, INK
        FmText 13, 39, "Del / U " + wordDelete$, 22, INK
        FmText 13, 48, "F4 / K  Kosz", 22, INK
        FmText 13, 57, "R       Przywroc", 22, INK
      CASE 2
        FmText 13, 21, "N       Nowy element", 22, INK
        FmText 13, 30, "F6 / E  Otw. za pomoca", 22, INK
        FmText 13, 39, "F5      Odswiez", 22, INK
        FmText 13, 48, "Ctrl+U  Wyczysc nazwe", 22, INK
        FmText 13, 57, "PgUp/PgDn  Przewijaj", 22, INK
    END SELECT
    FRAMEBUFFER COPY F,N
    keyCode = ASC(FmKey$())
    IF keyCode = 27 OR keyCode = K_F1 THEN EXIT SUB
    IF keyCode = K_LEFT THEN pageNo = (pageNo + 2) MOD 3
    IF keyCode = K_RIGHT OR keyCode = 13 THEN pageNo = (pageNo + 1) MOD 3
  LOOP
END SUB

SUB FmDrawBrowser(openMenu)
  LOCAL pathLabel$, position$, statusLine$, label$, slotNo, at, firstShown, drawX, drawY, highlight
  CLS DESK
  BOX 1, 1, 158, 78, 1, INK, PAPER
  BOX 2, 2, 156, 11, 0, TITLE_BLUE, TITLE_BLUE
  BOX 3, 3, 10, 9, 1, INK, PAPER
  LINE 6, 7, 9, 7, 1, INK
  FmText 50, 4, "PICO PLIKI", 15, PAPER
  BOX 145, 3, 11, 9, 1, INK, PAPER
  LINE 148, 8, 150, 5, 1, INK
  LINE 150, 5, 153, 8, 1, INK
  FmTab 4, 29, "Plik", (openMenu = 0)
  FmTab 35, 40, "Widok", (openMenu = 1)
  FmTab 78, 35, "Dysk", (openMenu = 2)
  FmText 128, 15, "[" + activeDrive$ + "]", 4, TITLE_BLUE
  LINE 2, 23, 157, 23, 1, INK
  pathLabel$ = activeDrive$ + directoryPath$
  IF inTrash THEN pathLabel$ = activeDrive$ + "/Kosz"
  IF FmCells(pathLabel$) > 17 THEN pathLabel$ = "<" + MID$(pathLabel$, FmOffset(pathLabel$, FmCells(pathLabel$) - 16))
  FmText 6, 25, pathLabel$, 17, INK
  position$ = STR$(selection + 1) + "/" + STR$(listingCount)
  FmText 154 - 6 * LEN(position$), 25, position$, 10, TITLE_BLUE
  LINE 2, 33, 157, 33, 1, INK

  firstShown = (selection \ VIEW_SIZE) * VIEW_SIZE
  FOR slotNo = 0 TO MIN(VIEW_SIZE - 1, listingCount - firstShown - 1)
    at = firstShown + slotNo - listingFirst
    highlight = (firstShown + slotNo = selection)
    IF gridView THEN
      drawX = 5 + slotNo * 50
      label$ = itemName$(at)
      IF itemKind(at) = ITEM_UP THEN label$ = wordBack$
      FmIcon drawX + 17, 38, itemKind(at), label$
      FmGridName drawX, 55, label$, highlight
    ELSE
      drawY = 35 + slotNo * 11
      FmListRow drawY, at, highlight
    ENDIF
  NEXT slotNo
  IF listingCount = 1 AND inTrash THEN FmText 59, 51, "Kosz pusty", 12, INK
  IF listingCount = 1 AND NOT inTrash THEN FmText 59, 51, "Pusty folder", 14, INK
  LINE 2, 68, 157, 68, 1, INK
  BOX 2, 69, 156, 9, 0, FACE, FACE
  statusLine$ = message$
  IF statusLine$ = "" THEN
    IF inTrash THEN
      statusLine$ = "R Przywroc  Del Usun"
    ELSE
      statusLine$ = "F10 Menu  F4 Kosz  F1 ?"
    ENDIF
  ENDIF
  FmText 6, 70, FmShort$(statusLine$, 25), 25, INK
  IF openMenu < 0 THEN FRAMEBUFFER COPY F,N
END SUB

SUB FmTab(atX, width, caption$, active)
  LOCAL fore
  fore = INK
  IF active THEN
    BOX atX, 14, width, 9, 0, TITLE_BLUE, TITLE_BLUE
    fore = PAPER
  ENDIF
  FmText atX + 3, 15, caption$, 6, fore
END SUB

SUB FmGridName(atX, atY, label$, highlight)
  LOCAL fore, shown$, width, extension$, labelX
  fore = INK
  shown$ = FmShort$(label$, 8)
  IF FmCells(label$) > 8 THEN
    extension$ = RIGHT$(label$, 4)
    IF LEFT$(extension$, 1) = "." AND FmCells(extension$) = 4 THEN shown$ = FmShort$(label$, 4) + extension$
  ENDIF
  width = FmCells(shown$) * 6
  IF highlight THEN
    BOX atX, atY, 49, 11, 0, TITLE_BLUE, TITLE_BLUE
    fore = PAPER
  ENDIF
  labelX = atX + (49 - width) \ 2
  FmText labelX, atY + 1, shown$, 8, fore
END SUB

SUB FmListRow(atY, cacheIndex, highlight)
  LOCAL fore, label$, startAt, kind
  fore = INK
  IF highlight THEN
    BOX 4, atY, 152, 10, 0, TITLE_BLUE, TITLE_BLUE
    fore = PAPER
    startAt = nameShift
  ENDIF
  label$ = itemName$(cacheIndex)
  kind = itemKind(cacheIndex)
  SELECT CASE kind
    CASE ITEM_DIR
      BOX 8, atY + 2, 5, 2, 0, FOLDER_TAB, FOLDER_TAB
      BOX 7, atY + 4, 11, 4, 0, FOLDER_YELLOW, FOLDER_YELLOW
    CASE ITEM_FILE
      BOX 8, atY + 1, 8, 8, 1, fore, PAPER
      LINE 10, atY + 4, 13, atY + 4, 1, TITLE_BLUE
      LINE 10, atY + 6, 13, atY + 6, 1, TITLE_BLUE
    CASE ITEM_TRASH
      BOX 9, atY + 4, 7, 5, 1, fore, DESK
      LINE 8, atY + 3, 16, atY + 3, 1, fore
    CASE ITEM_UP
      label$ = wordBack$
      LINE 8, atY + 5, 12, atY + 1, 1, fore
      LINE 12, atY + 1, 16, atY + 5, 1, fore
      LINE 12, atY + 1, 12, atY + 8, 1, fore
  END SELECT
  FmText 23, atY + 1, FmShort$(MID$(label$, FmOffset(label$, startAt)), 21), 21, fore
END SUB

SUB FmIcon(atX, atY, kind, label$)
  LOCAL accent, extension$
  SELECT CASE kind
    CASE ITEM_DIR
      BOX atX + 1, atY + 2, 8, 7, 1, INK, FOLDER_TAB
      BOX atX, atY + 5, 16, 10, 1, INK, FOLDER_YELLOW
      LINE atX + 1, atY + 6, atX + 14, atY + 6, 1, PAPER
      LINE atX + 2, atY + 12, atX + 13, atY + 12, 1, FOLDER_TAB
    CASE ITEM_FILE
      BOX atX + 2, atY, 11, 15, 1, INK, PAPER
      LINE atX + 8, atY, atX + 12, atY + 4, 1, INK
      LINE atX + 8, atY + 4, atX + 12, atY + 4, 1, INK
      LINE atX + 8, atY + 1, atX + 8, atY + 4, 1, INK
      accent = SHADE
      extension$ = UCASE$(RIGHT$(label$, 4))
      IF extension$ = ".TXT" THEN accent = TEAL
      IF extension$ = ".BAS" THEN accent = TITLE_BLUE
      LINE atX + 4, atY + 7, atX + 10, atY + 7, 1, accent
      LINE atX + 4, atY + 9, atX + 10, atY + 9, 1, accent
      LINE atX + 4, atY + 11, atX + 8, atY + 11, 1, accent
    CASE ITEM_TRASH
      BOX atX + 2, atY + 5, 12, 10, 1, INK, TEAL
      BOX atX + 5, atY + 1, 6, 4, 1, INK, PAPER
      BOX atX, atY + 4, 16, 3, 1, INK, PAPER
      LINE atX + 5, atY + 8, atX + 5, atY + 12, 1, INK
      LINE atX + 8, atY + 8, atX + 8, atY + 12, 1, INK
      LINE atX + 11, atY + 8, atX + 11, atY + 12, 1, INK
    CASE ITEM_UP
      BOX atX + 1, atY + 1, 14, 14, 1, INK, PAPER
      LINE atX + 4, atY + 7, atX + 8, atY + 3, 1, TITLE_BLUE
      LINE atX + 8, atY + 3, atX + 12, atY + 7, 1, TITLE_BLUE
      LINE atX + 8, atY + 4, atX + 8, atY + 11, 1, TITLE_BLUE
  END SELECT
END SUB

SUB FmDrawDialog(caption$, footer$)
  CLS DESK
  BOX 9, 7, 148, 71, 0, SHADE, SHADE
  BOX 6, 4, 148, 71, 1, INK, PAPER
  BOX 7, 5, 146, 12, 0, TITLE_BLUE, TITLE_BLUE
  BOX 8, 6, 9, 9, 1, INK, PAPER
  LINE 11, 10, 13, 10, 1, INK
  FmText 21, 7, FmShort$(caption$, 21), 21, PAPER
  LINE 7, 64, 152, 64, 1, INK
  BOX 7, 65, 146, 9, 0, FACE, FACE
  FmText 12, 66, footer$, 23, INK
END SUB

FUNCTION FmShort$(caption$, maxCells)
  LOCAL endAt
  endAt = FmOffset(caption$, maxCells)
  FmShort$ = caption$
  IF endAt <= LEN(caption$) THEN FmShort$ = LEFT$(caption$, FmPrevByte(caption$, endAt) - 1) + ">"
END FUNCTION

SUB FmText(atX, atY, caption$, maxCells, fore)
  LOCAL atByte, nextAt, indexAt, glyph, code, base$, marks$
  atByte = 1
  DO WHILE atByte <= LEN(caption$) AND LEN(base$) < maxCells
    code = ASC(MID$(caption$, atByte, 1))
    nextAt = FmNextByte(caption$, atByte)
    glyph = 0
    SELECT CASE code
      CASE 96
        glyph = 19
        base$ = base$ + " "
      CASE 32 TO 126
        base$ = base$ + CHR$(code)
      CASE ELSE
        IF nextAt - atByte = 2 THEN
          glyph = INSTR(polish$, MID$(caption$, atByte, 2))
          IF glyph MOD 2 = 1 THEN
            glyph = (glyph + 1) \ 2
          ELSE
            glyph = 0
          ENDIF
        ENDIF
        IF glyph > 0 THEN
          base$ = base$ + " "
        ELSE
          base$ = base$ + "?"
        ENDIF
    END SELECT
    marks$ = marks$ + CHR$(65 + glyph)
    atByte = nextAt
  LOOP
  IF base$ <> "" THEN TEXT atX, atY, base$, "LT", 7, 1, fore, -1
  FOR indexAt = 1 TO LEN(marks$)
    glyph = ASC(MID$(marks$, indexAt, 1))
    IF glyph > 65 THEN GUI BITMAP atX + 6 * (indexAt - 1), atY, MID$(polishBits$, (glyph - 66) * 6 + 1, 6), 6, 8, 1, fore, -1
  NEXT indexAt
END SUB

FUNCTION FmUtfBytes(code)
  FmUtfBytes = 1
  SELECT CASE code
    CASE 194 TO 223
      FmUtfBytes = 2
    CASE 224 TO 239
      FmUtfBytes = 3
    CASE 240 TO 244
      FmUtfBytes = 4
  END SELECT
END FUNCTION

FUNCTION FmNextByte(caption$, atByte)
  LOCAL sizeBytes, partAt, code
  FmNextByte = atByte + 1
  sizeBytes = FmUtfBytes(ASC(MID$(caption$, atByte, 1)))
  IF atByte + sizeBytes - 1 > LEN(caption$) THEN EXIT FUNCTION
  FOR partAt = atByte + 1 TO atByte + sizeBytes - 1
    code = ASC(MID$(caption$, partAt, 1))
    IF code < 128 OR code > 191 THEN EXIT FUNCTION
  NEXT partAt
  FmNextByte = atByte + sizeBytes
END FUNCTION

FUNCTION FmPrevByte(caption$, atByte)
  LOCAL beforeAt, code
  beforeAt = atByte - 1
  DO WHILE beforeAt > 1 AND atByte - beforeAt < 4
    code = ASC(MID$(caption$, beforeAt, 1))
    IF code < 128 OR code > 191 THEN EXIT DO
    INC beforeAt, -1
  LOOP
  FmPrevByte = atByte - 1
  IF FmNextByte(caption$, beforeAt) = atByte THEN FmPrevByte = beforeAt
END FUNCTION

FUNCTION FmCells(caption$)
  LOCAL atByte, cells
  atByte = 1
  DO WHILE atByte <= LEN(caption$)
    atByte = FmNextByte(caption$, atByte)
    INC cells
  LOOP
  FmCells = cells
END FUNCTION

FUNCTION FmOffset(caption$, skipCells)
  LOCAL atByte, cells
  atByte = 1
  DO WHILE atByte <= LEN(caption$) AND cells < skipCells
    atByte = FmNextByte(caption$, atByte)
    INC cells
  LOOP
  FmOffset = atByte
END FUNCTION

FUNCTION FmKey$()
  LOCAL typed$, code, bytes, at, tail$, deadline
  DO
    IF pendingKey$ <> "" THEN
      typed$ = pendingKey$
      pendingKey$ = ""
    ELSE
      typed$ = INKEY$
    ENDIF
    IF typed$ <> "" THEN
      code = ASC(typed$)
      IF code <> 10 OR NOT lastWasCR THEN
        lastWasCR = (code = 13)
        IF code = 10 THEN typed$ = CHR$(13)
        IF code = 27 THEN typed$ = FmEscape$()
        bytes = FmUtfBytes(code)
        FOR at = 2 TO bytes
          deadline = TIMER + 45
          DO
            tail$ = INKEY$
            IF tail$ <> "" OR TIMER >= deadline THEN EXIT DO
            PAUSE 1
          LOOP
          IF tail$ = "" THEN
            typed$ = ""
            EXIT FOR
          ENDIF
          IF ASC(tail$) < 128 OR ASC(tail$) > 191 THEN
            pendingKey$ = tail$
            typed$ = ""
            EXIT FOR
          ENDIF
          typed$ = typed$ + tail$
        NEXT at
        IF typed$ <> "" THEN
          FmKey$ = typed$
          EXIT FUNCTION
        ENDIF
      ELSE
        lastWasCR = 0
      ENDIF
    ENDIF
    PAUSE 5
  LOOP
END FUNCTION

FUNCTION FmEscape$()
  LOCAL prefix$, seq$, one$, keyCode, deadline
  FmEscape$ = CHR$(27)
  deadline = TIMER + 24
  DO
    prefix$ = INKEY$
    IF prefix$ <> "" THEN EXIT DO
    IF TIMER >= deadline THEN EXIT FUNCTION
    PAUSE 1
  LOOP
  IF prefix$ <> "[" AND prefix$ <> "O" THEN
    pendingKey$ = prefix$
    EXIT FUNCTION
  ENDIF
  FmEscape$ = ""
  deadline = TIMER + 24
  DO WHILE LEN(seq$) < 12
    one$ = INKEY$
    IF one$ = "" THEN
      IF TIMER >= deadline THEN EXIT FUNCTION
      PAUSE 1
    ELSE
      seq$ = seq$ + one$
      keyCode = ASC(one$)
      IF keyCode >= 64 AND keyCode <= 126 AND seq$ <> "[" THEN EXIT DO
    ENDIF
  LOOP
  keyCode = 0
  SELECT CASE seq$
    CASE "A"
      keyCode = K_UP
    CASE "B"
      keyCode = K_DOWN
    CASE "C"
      keyCode = K_RIGHT
    CASE "D"
      keyCode = K_LEFT
    CASE "H", "1~", "7~"
      keyCode = K_HOME
    CASE "F", "4~", "8~"
      keyCode = K_END
    CASE "3~"
      keyCode = 127
    CASE "5~"
      keyCode = K_PGUP
    CASE "6~"
      keyCode = K_PGDN
    CASE "P", "11~", "[A"
      keyCode = K_F1
    CASE "Q", "12~", "[B"
      keyCode = K_F2
    CASE "R", "13~", "[C"
      keyCode = K_F3
    CASE "S", "14~", "[D"
      keyCode = K_F4
    CASE "15~", "[E"
      keyCode = K_F5
    CASE "17~"
      keyCode = K_F6
    CASE "21~"
      keyCode = K_F10
  END SELECT
  IF keyCode THEN FmEscape$ = CHR$(keyCode)
END FUNCTION

