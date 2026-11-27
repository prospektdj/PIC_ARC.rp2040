' PICO NOTATNIK 1.2 [FMOPEN] | PIC_ARC.rp2040
' Waveshare RP2040-LCD-0.96, LCD 160x80 w poziomie, PicoMite MMBasic.
' Klawiatura komputera przez Tera Term. Ustaw UTF-8 i wylacz lokalne echo.
' XMODEM RECEIVE "A:/NOTATNIK.BAS", potem RUN "A:/NOTATNIK.BAS".
' Plik mozna zapisac tez jako EDIT.BAS. RUN przyjmuje pelna sciezke TXT/BAS jako argument.
' Z programu PICO PLIKI otwiera wskazany plik, a F3 wraca do jego folderu.
' F1 zapis, F2 otworz, F3 wyjdz, F4 nowa, F5 pomoc, F6 zapisz jako.
' Przy pierwszym zapisie i po F6 wybierz 1 (TXT) lub 2 (BAS).
' Zapis domyslnie CRLF. Przy odczycie obslugiwane sa tez LF, CR i UTF-8 BOM.
' 100 wierszy po maks. 240 bajtow. * przy nazwie oznacza zmiany.

OPTION EXPLICIT
OPTION DEFAULT INTEGER
OPTION BASE 0

CONST MAX_LINES = 100
CONST MAX_LINE_BYTES = 240
CONST MAX_PATH_BYTES = 60
CONST VIEW_ROWS = 5
CONST VIEW_COLS = 22
CONST EOL_CRLF = 1
CONST EOL_LF = 2
CONST EOL_CR = 3
CONST FLASH_ROOT = "A:/"

CONST C_BODY = &H101B25
CONST C_BAR = &H1D3041
CONST C_ROW = &H20394D
CONST C_EDGE = &H446A82
CONST C_TEXT = &HE5F0F6
CONST C_MUTED = &HA4BBCB
CONST C_ACCENT = &H62D9D1
CONST C_WARN = &HFFC77D

CONST K_UP = 128
CONST K_DOWN = 129
CONST K_LEFT = 130
CONST K_RIGHT = 131
CONST K_HOME = 134
CONST K_END = 135
CONST K_PGUP = 136
CONST K_PGDN = 137
CONST K_SAVE = 145
CONST K_OPEN = 146
CONST K_EXIT = 147
CONST K_NEW = 148
CONST K_HELP = 149
CONST K_SAVE_AS = 150

DIM note$(MAX_LINES - 1, 1) LENGTH MAX_LINE_BYTES
DIM ending(MAX_LINES - 1, 1)
DIM noteNames$(VIEW_ROWS - 1) LENGTH 63
DIM activeBank, rowCount, cursorRow, cursorAt, topRow, leftCol, wantedCol
DIM preferredEol, hasBom, dirty, finished, pageCount, pageMore
DIM lastWasCR, currentName$, message$, pendingKey$, polish$, bom$
DIM noteFolder$, returnProgram$, returnArgs$, launchDrive$

IF MM.HRES <> 160 OR MM.VRES <> 80 THEN
  PRINT "NOTATNIK: ustaw LCD 160x80 w poziomie. Sprawdz PRINT MM.HRES, MM.VRES"
  END
ENDIF

' UTF-8 w kolejnosci znakow w czcionce #10.
polish$ = CHR$(196) + CHR$(133) + CHR$(196) + CHR$(132) + CHR$(196) + CHR$(135) + CHR$(196) + CHR$(134)
polish$ = polish$ + CHR$(196) + CHR$(153) + CHR$(196) + CHR$(152) + CHR$(197) + CHR$(130) + CHR$(197) + CHR$(129)
polish$ = polish$ + CHR$(197) + CHR$(132) + CHR$(197) + CHR$(131) + CHR$(195) + CHR$(179) + CHR$(195) + CHR$(147)
polish$ = polish$ + CHR$(197) + CHR$(155) + CHR$(197) + CHR$(154) + CHR$(197) + CHR$(186) + CHR$(197) + CHR$(185)
polish$ = polish$ + CHR$(197) + CHR$(188) + CHR$(197) + CHR$(187)
bom$ = CHR$(239) + CHR$(187) + CHR$(191)

launchDrive$ = MM.INFO$(DRIVE)
noteFolder$ = FLASH_ROOT
FRAMEBUFFER CREATE
FRAMEBUFFER WRITE F
NoteBlank
message$ = "F4 Nowa  F5 Pomoc"
NoteStart MM.CMDLINE$
PRINT "PICO NOTATNIK - edytor na LCD."
NoteRun
FRAMEBUFFER WRITE N
FRAMEBUFFER CLOSE F
CLS C_BODY
PRINT "PICO NOTATNIK - koniec."
IF returnProgram$ <> "" THEN
  PRINT "Powrot do "; returnProgram$
  ON ERROR SKIP 1
  DRIVE LEFT$(returnProgram$, 2)
  IF MM.ERRNO = 0 THEN
    ON ERROR SKIP 1
    RUN returnProgram$, returnArgs$
  ENDIF
  PRINT "Powrot nieudany. Uruchom menedzer poleceniem RUN."
ENDIF
ON ERROR SKIP 1
DRIVE launchDrive$
END

SUB NoteStart(args$)
  LOCAL target$, splitAt, managerPath$
  IF args$ = "" THEN EXIT SUB
  target$ = args$
  IF LEFT$(args$, 7) = "FMOPEN|" THEN
    splitAt = INSTR(10, args$, "|")
    IF splitAt < 10 THEN
      message$ = "Nieprawidlowe otwarcie"
      EXIT SUB
    ENDIF
    managerPath$ = MID$(args$, 10, splitAt - 10)
    target$ = MID$(args$, splitAt + 1)
    IF NoteFullPathValid(managerPath$) AND UCASE$(RIGHT$(managerPath$, 4)) = ".BAS" THEN
      IF NotePathState(managerPath$) = 1 THEN
        returnProgram$ = managerPath$
        returnArgs$ = "FMRET|" + MID$(args$, 8, 2) + target$
      ENDIF
    ENDIF
  ENDIF
  IF NOT NoteFullPathValid(target$) THEN
    message$ = "Nieprawidlowa sciezka"
    EXIT SUB
  ENDIF
  NoteOpen target$
END SUB

SUB NoteRun
  LOCAL keyIn$, drawnAt
  DO
    NoteEditor
    drawnAt = TIMER
    keyIn$ = NoteWait$()
    DO
      NoteHandle keyIn$
      IF finished OR TIMER - drawnAt >= 35 THEN EXIT DO
      keyIn$ = NoteKey$()
    LOOP WHILE keyIn$ <> ""
  LOOP UNTIL finished
END SUB

SUB NoteBlank
  rowCount = 1
  note$(0, activeBank) = ""
  ending(0, activeBank) = 0
  currentName$ = ""
  hasBom = 0
  dirty = 0
  preferredEol = EOL_CRLF
  NoteResetCursor
END SUB

SUB NoteResetCursor
  cursorRow = 0
  cursorAt = 1
  topRow = 0
  leftCol = 0
  wantedCol = -1
END SUB

SUB NoteHandle(keyIn$)
  LOCAL keyCode, target$, savedOk
  message$ = ""
  IF LEN(keyIn$) > 1 THEN
    NoteInsert keyIn$
    EXIT SUB
  ENDIF

  keyCode = ASC(keyIn$)
  SELECT CASE keyCode
    CASE K_SAVE, K_SAVE_AS
      savedOk = NoteSave(keyCode = K_SAVE_AS)
    CASE K_OPEN
      target$ = NotePick$()
      IF target$ <> "" THEN
        IF NoteMayLeave() THEN NoteOpen noteFolder$ + target$
      ENDIF
    CASE K_EXIT
      IF NoteMayLeave() THEN finished = 1
    CASE K_NEW
      IF NoteMayLeave() THEN
        NoteBlank
        message$ = "Nowa notatka"
      ENDIF
    CASE K_HELP
      NoteHelp
    CASE K_UP
      NoteMoveRows -1
    CASE K_DOWN
      NoteMoveRows 1
    CASE K_PGUP
      NoteMoveRows -VIEW_ROWS
    CASE K_PGDN
      NoteMoveRows VIEW_ROWS
    CASE K_LEFT
      wantedCol = -1
      IF cursorAt > 1 THEN
        cursorAt = NotePrev(note$(cursorRow, activeBank), cursorAt)
      ELSEIF cursorRow > 0 THEN
        INC cursorRow, -1
        cursorAt = LEN(note$(cursorRow, activeBank)) + 1
      ENDIF
    CASE K_RIGHT
      wantedCol = -1
      IF cursorAt <= LEN(note$(cursorRow, activeBank)) THEN
        cursorAt = NoteNext(note$(cursorRow, activeBank), cursorAt)
      ELSEIF cursorRow < rowCount - 1 THEN
        INC cursorRow
        cursorAt = 1
      ENDIF
    CASE K_HOME
      cursorAt = 1
      wantedCol = -1
    CASE K_END
      cursorAt = LEN(note$(cursorRow, activeBank)) + 1
      wantedCol = -1
    CASE 8
      NoteErase 1
    CASE 127
      NoteErase 0
    CASE 13
      NoteSplit
    CASE 9
      NoteInsert SPACE$(4 - (NoteColumn(note$(cursorRow, activeBank), cursorAt) MOD 4))
    CASE 32 TO 126
      NoteInsert keyIn$
  END SELECT
END SUB

SUB NoteMoveRows(deltaRows)
  IF wantedCol < 0 THEN wantedCol = NoteColumn(note$(cursorRow, activeBank), cursorAt)
  cursorRow = MAX(0, MIN(rowCount - 1, cursorRow + deltaRows))
  cursorAt = NoteOffset(note$(cursorRow, activeBank), wantedCol)
END SUB

SUB NoteInsert(added$)
  LOCAL rowText$
  rowText$ = note$(cursorRow, activeBank)
  IF LEN(rowText$) + LEN(added$) > MAX_LINE_BYTES THEN
    message$ = "Limit wiersza: 240 B"
    EXIT SUB
  ENDIF
  note$(cursorRow, activeBank) = LEFT$(rowText$, cursorAt - 1) + added$ + MID$(rowText$, cursorAt)
  INC cursorAt, LEN(added$)
  NoteChanged
END SUB

SUB NoteSplit
  LOCAL rowNo, rowText$
  IF rowCount = MAX_LINES THEN
    message$ = "Limit: 100 wierszy"
    EXIT SUB
  ENDIF
  rowText$ = note$(cursorRow, activeBank)
  FOR rowNo = rowCount TO cursorRow + 2 STEP -1
    note$(rowNo, activeBank) = note$(rowNo - 1, activeBank)
    ending(rowNo, activeBank) = ending(rowNo - 1, activeBank)
  NEXT rowNo
  note$(cursorRow + 1, activeBank) = MID$(rowText$, cursorAt)
  ending(cursorRow + 1, activeBank) = ending(cursorRow, activeBank)
  note$(cursorRow, activeBank) = LEFT$(rowText$, cursorAt - 1)
  ending(cursorRow, activeBank) = preferredEol
  INC rowCount
  INC cursorRow
  cursorAt = 1
  NoteChanged
END SUB

SUB NoteErase(backward)
  LOCAL rowText$, deleteFrom, deleteTo
  rowText$ = note$(cursorRow, activeBank)
  IF backward THEN
    IF cursorAt = 1 THEN
      IF cursorRow > 0 THEN NoteJoin cursorRow - 1
      EXIT SUB
    ENDIF
    deleteFrom = NotePrev(rowText$, cursorAt)
    deleteTo = cursorAt
  ELSE
    IF cursorAt > LEN(rowText$) THEN
      IF cursorRow < rowCount - 1 THEN NoteJoin cursorRow
      EXIT SUB
    ENDIF
    deleteFrom = cursorAt
    deleteTo = NoteNext(rowText$, cursorAt)
  ENDIF
  note$(cursorRow, activeBank) = LEFT$(rowText$, deleteFrom - 1) + MID$(rowText$, deleteTo)
  cursorAt = deleteFrom
  NoteChanged
END SUB

SUB NoteJoin(joinRow)
  LOCAL rowNo, leftText$, rightText$
  leftText$ = note$(joinRow, activeBank)
  rightText$ = note$(joinRow + 1, activeBank)
  IF LEN(leftText$) + LEN(rightText$) > MAX_LINE_BYTES THEN
    message$ = "Limit wiersza: 240 B"
    EXIT SUB
  ENDIF
  note$(joinRow, activeBank) = leftText$ + rightText$
  ending(joinRow, activeBank) = ending(joinRow + 1, activeBank)
  FOR rowNo = joinRow + 1 TO rowCount - 2
    note$(rowNo, activeBank) = note$(rowNo + 1, activeBank)
    ending(rowNo, activeBank) = ending(rowNo + 1, activeBank)
  NEXT rowNo
  INC rowCount, -1
  cursorRow = joinRow
  cursorAt = LEN(leftText$) + 1
  NoteChanged
END SUB

SUB NoteChanged
  dirty = 1
  wantedCol = -1
END SUB

FUNCTION NoteMayLeave()
  LOCAL reply$
  NoteMayLeave = 1
  IF dirty = 0 THEN EXIT FUNCTION
  reply$ = NoteAsk$("ZAPISAC ZMIANY?", "T  Zapisz", "N  Pomin zapis")
  SELECT CASE reply$
    CASE "T"
      NoteMayLeave = NoteSave(0)
    CASE "A"
      NoteMayLeave = 0
  END SELECT
END FUNCTION

FUNCTION NoteAsk$(title$, yesText$, noText$)
  LOCAL reply$
  NoteFrame title$, "", "ESC WROC"
  NoteText 6, 22, yesText$, C_ACCENT
  NoteText 6, 36, noText$, C_TEXT
  FRAMEBUFFER COPY F,N
  DO
    reply$ = UCASE$(NoteWait$())
  LOOP UNTIL reply$ = "T" OR reply$ = "N" OR reply$ = CHR$(27)
  IF reply$ = CHR$(27) THEN reply$ = "A"
  NoteAsk$ = reply$
END FUNCTION

SUB NoteHelp
  LOCAL ignored$
  NoteFrame "POMOC  /  NOTATNIK", "Strzalki  Home  End", "ENTER / ESC  WROC"
  NoteText 5, 14, "F1 Zapis     Ctrl+W", C_TEXT
  NoteText 5, 23, "F2 Otworz    Ctrl+O", C_TEXT
  NoteText 5, 32, "F3 Wyjscie   Ctrl+R", C_TEXT
  NoteText 5, 41, "F4 Nowa      Ctrl+N", C_TEXT
  NoteText 5, 50, "F6 Zapisz jako", C_TEXT
  FRAMEBUFFER COPY F,N
  DO
    ignored$ = NoteWait$()
  LOOP UNTIL ignored$ = CHR$(13) OR ignored$ = CHR$(27) OR ignored$ = CHR$(K_HELP)
END SUB

SUB NoteEditor
  LOCAL visualCol, onRow, drawY, title$, status$, colText$, rowText$
  rowText$ = note$(cursorRow, activeBank)
  visualCol = NoteColumn(rowText$, cursorAt)
  topRow = MIN(topRow, cursorRow)
  topRow = MAX(topRow, cursorRow - VIEW_ROWS + 1)
  topRow = MIN(topRow, MAX(0, rowCount - VIEW_ROWS))
  leftCol = MIN(leftCol, visualCol)
  leftCol = MAX(leftCol, visualCol - VIEW_COLS + 1)
  title$ = "NOTATNIK"
  IF currentName$ <> "" THEN title$ = currentName$
  status$ = message$
  IF status$ = "" THEN
    colText$ = STR$(visualCol + 1)
    status$ = "W " + STR$(cursorRow + 1) + "/" + STR$(rowCount) + "  K " + colText$
    IF leftCol > 0 THEN status$ = status$ + "  < >"
  ENDIF

  IF returnProgram$ = "" THEN
    NoteFrame title$, status$, "F1 ZAP  F2 OTW  F3 WYJ"
  ELSE
    NoteFrame title$, status$, "F1 ZAP  F2 OTW  F3 WROC"
  ENDIF
  IF dirty THEN NoteText 148, 2, "*", C_WARN
  FOR onRow = topRow TO MIN(topRow + VIEW_ROWS - 1, rowCount - 1)
    drawY = 14 + (onRow - topRow) * 9
    IF onRow = cursorRow THEN BOX 21, drawY, 135, 9, 0, C_ROW, C_ROW
    NoteText 2, drawY, STR$(onRow + 1, 3, 0, " "), C_MUTED
    NoteDrawRun 23, drawY, note$(onRow, activeBank), leftCol, VIEW_COLS, C_TEXT
  NEXT onRow
  drawY = 22 + 9 * (cursorRow - topRow)
  LINE 23 + (visualCol - leftCol) * 6, drawY, 27 + (visualCol - leftCol) * 6, drawY, 1, C_ACCENT
  FRAMEBUFFER COPY F,N
END SUB

SUB NoteFrame(title$, status$, footer$)
  CLS C_BODY
  BOX 0, 0, 160, 12, 0, C_BAR, C_BAR
  LINE 0, 11, 159, 11, 1, C_EDGE
  LINE 0, 58, 159, 58, 1, C_EDGE
  BOX 0, 69, 160, 11, 0, C_BAR, C_BAR
  NoteDrawRun 4, 2, title$, 0, 23, C_ACCENT
  NoteText 4, 60, LEFT$(status$, 25), C_MUTED
  NoteText 4, 71, footer$, C_TEXT
END SUB

SUB NoteText(atX, atY, caption$, ink)
  IF caption$ <> "" THEN TEXT atX, atY, caption$, "LT", 7, 1, ink, -1
END SUB

SUB NoteDrawRun(atX, atY, rowText$, firstCol, maxCells, ink)
  LOCAL atByte, nextByte, cellNo, code, glyph, base$, marks$, sizeBytes
  atByte = NoteOffset(rowText$, firstCol)
  sizeBytes = LEN(rowText$)
  DO WHILE atByte <= sizeBytes AND LEN(base$) < maxCells
    code = ASC(MID$(rowText$, atByte, 1))
    nextByte = NoteNext(rowText$, atByte)
    glyph = 0
    SELECT CASE code
      CASE 9
        base$ = base$ + " "
      CASE 96
        base$ = base$ + " "
        glyph = 19
      CASE 32 TO 126
        base$ = base$ + CHR$(code)
      CASE ELSE
        IF nextByte - atByte = 2 THEN
          glyph = INSTR(polish$, MID$(rowText$, atByte, 2))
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
    atByte = nextByte
  LOOP
  NoteText atX, atY, base$, ink
  FOR cellNo = 1 TO LEN(marks$)
    glyph = ASC(MID$(marks$, cellNo, 1))
    IF glyph > 65 THEN TEXT atX + (cellNo - 1) * 6, atY, CHR$(glyph - 1), "LT", 10, 1, ink, -1
  NEXT cellNo
END SUB

FUNCTION NotePick$()
  LOCAL pageStart, selected, slot, keyCode, nameScroll, nameWidth, nameAt, pageStatus$
  NoteReadPage 0
  IF pageCount = 0 THEN EXIT FUNCTION
  DO
    nameWidth = NoteColumn(noteNames$(selected), LEN(noteNames$(selected)) + 1)
    pageStatus$ = "Str. " + STR$(1 + pageStart \ VIEW_ROWS) + "  Gora/Dol"
    IF nameWidth > 24 THEN pageStatus$ = pageStatus$ + "  < >"
    NoteFrame "OTWORZ TXT/BAS   " + LEFT$(noteFolder$, 2), pageStatus$, "ENTER OTWORZ  ESC WROC"
    FOR slot = 0 TO pageCount - 1
      nameAt = 0
      IF slot = selected THEN
        BOX 2, 13 + slot * 9, 156, 9, 0, C_ROW, C_ROW
        NoteText 4, 14 + slot * 9, ">", C_ACCENT
        nameAt = nameScroll
      ENDIF
      NoteDrawRun 14, 14 + slot * 9, noteNames$(slot), nameAt, 24, C_TEXT
    NEXT slot
    FRAMEBUFFER COPY F,N
    keyCode = ASC(NoteWait$())
    SELECT CASE keyCode
      CASE 27, K_OPEN
        EXIT FUNCTION
      CASE 13
        NotePick$ = noteNames$(selected)
        EXIT FUNCTION
      CASE K_LEFT
        nameScroll = MAX(0, nameScroll - 6)
      CASE K_RIGHT
        nameScroll = MIN(MAX(0, nameWidth - 24), nameScroll + 6)
      CASE K_UP, K_PGUP
        nameScroll = 0
        IF selected > 0 AND keyCode = K_UP THEN
          INC selected, -1
        ELSEIF pageStart > 0 THEN
          INC pageStart, -VIEW_ROWS
          NoteReadPage pageStart
          selected = 0
          IF keyCode = K_UP THEN selected = pageCount - 1
        ENDIF
      CASE K_DOWN, K_PGDN
        nameScroll = 0
        IF selected < pageCount - 1 AND keyCode = K_DOWN THEN
          INC selected
        ELSEIF pageMore THEN
          INC pageStart, VIEW_ROWS
          NoteReadPage pageStart
          selected = 0
        ENDIF
    END SELECT
    IF pageCount = 0 THEN EXIT FUNCTION
  LOOP
END FUNCTION

SUB NoteReadPage(pageStart)
  LOCAL entry$, fileIndex, firstPattern$, extension$
  pageCount = 0
  pageMore = 0
  firstPattern$ = noteFolder$ + "*"
  ON ERROR SKIP 1
  entry$ = DIR$(firstPattern$, FILE)
  DO WHILE MM.ERRNO = 0 AND entry$ <> ""
    extension$ = LCASE$(RIGHT$(entry$, 4))
    IF (extension$ = ".txt" OR extension$ = ".bas") AND LEN(noteFolder$) + LEN(entry$) <= MAX_PATH_BYTES + 2 THEN
      IF fileIndex >= pageStart THEN
        IF pageCount = VIEW_ROWS THEN
          pageMore = 1
          EXIT DO
        ENDIF
        noteNames$(pageCount) = entry$
        INC pageCount
      ENDIF
      INC fileIndex
    ENDIF
    ON ERROR SKIP 1
    entry$ = DIR$()
  LOOP
  IF MM.ERRNO <> 0 THEN
    pageCount = 0
    message$ = "Blad listy plikow"
  ELSEIF pageCount = 0 THEN
    message$ = "Brak plikow TXT/BAS"
  ENDIF
END SUB

SUB NoteOpen(diskPath$)
  LOCAL readBank, loadRow, rowText$, part$, one$, issue$, extension$, slashAt
  LOCAL remaining, takeBytes, byteAt, code, previousCR, defaultEol, foundBom, firstBlock, breakType, padding

  IF NOT NoteFullPathValid(diskPath$) THEN
    message$ = "Nieprawidlowa sciezka"
    EXIT SUB
  ENDIF
  extension$ = UCASE$(RIGHT$(diskPath$, 4))
  IF extension$ <> ".TXT" AND extension$ <> ".BAS" THEN
    message$ = "Wymagany plik TXT/BAS"
    EXIT SUB
  ENDIF
  ON ERROR SKIP 1
  OPEN diskPath$ FOR INPUT AS #1
  IF MM.ERRNO <> 0 THEN
    message$ = "Blad otwarcia pliku"
    EXIT SUB
  ENDIF
  readBank = 1 - activeBank
  firstBlock = 1
  defaultEol = EOL_CRLF
  ON ERROR SKIP 1
  remaining = LOF(#1)
  IF MM.ERRNO <> 0 THEN issue$ = "Blad odczytu pliku"
  IF remaining > MAX_LINES * (MAX_LINE_BYTES + 2) + 3 + 1023 THEN issue$ = "Plik za duzy"

  DO WHILE issue$ = "" AND remaining > 0
    takeBytes = MIN(remaining, 240)
    ON ERROR SKIP 1
    part$ = INPUT$(takeBytes, #1)
    IF MM.ERRNO <> 0 OR LEN(part$) <> takeBytes THEN
      issue$ = "Blad odczytu pliku"
      EXIT DO
    ENDIF
    INC remaining, -takeBytes
    IF firstBlock THEN
      IF LEFT$(part$, 3) = bom$ THEN
        foundBom = 1
        part$ = MID$(part$, 4)
      ENDIF
      firstBlock = 0
    ENDIF
    FOR byteAt = 1 TO LEN(part$)
      one$ = MID$(part$, byteAt, 1)
      code = ASC(one$)
      IF code = 26 THEN
        padding = 1
      ELSEIF padding THEN
        issue$ = "Wymagany plik tekstowy"
        EXIT FOR
      ELSEIF previousCR AND code = 10 THEN
        ending(loadRow - 1, readBank) = EOL_CRLF
        IF loadRow = 1 THEN defaultEol = EOL_CRLF
      ELSE
        SELECT CASE code
          CASE 10, 13
            IF loadRow = MAX_LINES - 1 THEN
              issue$ = "Limit: 100 wierszy"
              EXIT FOR
            ENDIF
            breakType = EOL_LF
            IF code = 13 THEN breakType = EOL_CR
            note$(loadRow, readBank) = rowText$
            ending(loadRow, readBank) = breakType
            IF loadRow = 0 THEN defaultEol = breakType
            INC loadRow
            rowText$ = ""
          CASE 9, 32 TO 255
            IF LEN(rowText$) = MAX_LINE_BYTES THEN
              issue$ = "Limit wiersza: 240 B"
              EXIT FOR
            ENDIF
            rowText$ = rowText$ + one$
          CASE ELSE
            issue$ = "Wymagany plik tekstowy"
            EXIT FOR
        END SELECT
      ENDIF
      previousCR = (code = 13)
    NEXT byteAt
  LOOP
  ON ERROR SKIP 1
  CLOSE #1
  IF MM.ERRNO <> 0 AND issue$ = "" THEN issue$ = "Blad odczytu pliku"
  IF issue$ <> "" THEN
    message$ = issue$
    EXIT SUB
  ENDIF

  note$(loadRow, readBank) = rowText$
  ending(loadRow, readBank) = 0
  activeBank = readBank
  rowCount = loadRow + 1
  slashAt = LEN(diskPath$)
  DO WHILE MID$(diskPath$, slashAt, 1) <> "/"
    INC slashAt, -1
  LOOP
  noteFolder$ = LEFT$(diskPath$, slashAt)
  currentName$ = MID$(diskPath$, slashAt + 1)
  hasBom = foundBom
  preferredEol = defaultEol
  dirty = 0
  NoteResetCursor
  message$ = "Otworzono plik " + UCASE$(RIGHT$(currentName$, 3))
END SUB

FUNCTION NoteFullPathValid(path$)
  LOCAL head$, tail$, cutAt, part$, bad$, indexAt, one$, code
  IF LEN(path$) < 4 OR LEN(path$) > MAX_PATH_BYTES + 2 THEN EXIT FUNCTION
  head$ = UCASE$(LEFT$(path$, 3))
  IF head$ <> "A:/" AND head$ <> "B:/" THEN EXIT FUNCTION
  bad$ = CHR$(34) + CHR$(92) + ":*?<>|"
  FOR indexAt = 4 TO LEN(path$)
    one$ = MID$(path$, indexAt, 1)
    code = ASC(one$)
    IF code < 32 OR code = 127 OR INSTR(bad$, one$) <> 0 THEN EXIT FUNCTION
  NEXT indexAt
  tail$ = MID$(path$, 4)
  DO
    cutAt = INSTR(tail$, "/")
    part$ = tail$
    IF cutAt > 0 THEN part$ = LEFT$(tail$, cutAt - 1)
    IF part$ = "" OR part$ = "." OR part$ = ".." THEN EXIT FUNCTION
    IF cutAt = 0 THEN EXIT DO
    tail$ = MID$(tail$, cutAt + 1)
  LOOP
  NoteFullPathValid = 1
END FUNCTION

FUNCTION NoteSaveFormat$()
  LOCAL selected, keyCode
  IF LCASE$(RIGHT$(currentName$, 4)) = ".bas" THEN selected = 1
  DO
    NoteFrame "FORMAT ZAPISU", "Gora/Dol lub 1/2", "ENTER DALEJ  ESC WROC"
    BOX 2, 17 + 15 * selected, 156, 12, 0, C_ROW, C_ROW
    NoteText 5, 19 + 15 * selected, ">", C_ACCENT
    NoteText 17, 19, "1  Plik tekstowy .txt", C_TEXT
    NoteText 17, 34, "2  Program .bas", C_TEXT
    FRAMEBUFFER COPY F,N
    keyCode = ASC(NoteWait$())
    SELECT CASE keyCode
      CASE 27
        EXIT FUNCTION
      CASE K_UP
        selected = 0
      CASE K_DOWN
        selected = 1
      CASE 13, 49, 50
        IF keyCode <> 13 THEN selected = keyCode - 49
        NoteSaveFormat$ = ".txt"
        IF selected = 1 THEN NoteSaveFormat$ = ".bas"
        EXIT FUNCTION
    END SELECT
  LOOP
END FUNCTION

FUNCTION NoteName$(fileExt$)
  LOCAL typed$, keyIn$, nameViewAt, nameCol, keyCode, hint$, defaultHint$, finalName$, typedExt$, available
  available = MAX_PATH_BYTES + 2 - LEN(noteFolder$)
  defaultHint$ = "Rozszerzenie " + fileExt$
  hint$ = defaultHint$
  DO
    nameCol = NoteColumn(typed$, LEN(typed$) + 1)
    nameViewAt = MAX(0, nameCol - 23)
    NoteFrame "ZAPISZ PLIK  /  " + LEFT$(noteFolder$, 2), hint$, "ENTER ZAPISZ  ESC WROC"
    BOX 2, 24, 156, 17, 1, C_EDGE, C_ROW
    NoteDrawRun 6, 28, typed$, nameViewAt, 24, C_TEXT
    LINE 6 + (nameCol - nameViewAt) * 6, 36, 10 + (nameCol - nameViewAt) * 6, 36, 1, C_ACCENT
    FRAMEBUFFER COPY F,N
    keyIn$ = NoteWait$()
    keyCode = ASC(keyIn$)
    SELECT CASE keyCode
      CASE 27
        EXIT FUNCTION
      CASE 8, 127
        IF typed$ <> "" THEN typed$ = LEFT$(typed$, NotePrev(typed$, LEN(typed$) + 1) - 1)
        hint$ = defaultHint$
      CASE 13
        finalName$ = typed$
        DO WHILE LEFT$(finalName$, 1) = " "
          finalName$ = MID$(finalName$, 2)
        LOOP
        DO WHILE RIGHT$(finalName$, 1) = " "
          finalName$ = LEFT$(finalName$, LEN(finalName$) - 1)
        LOOP
        typedExt$ = RIGHT$(finalName$, 4)
        IF LCASE$(typedExt$) = ".txt" OR LCASE$(typedExt$) = ".bas" THEN
          finalName$ = LEFT$(finalName$, LEN(finalName$) - 4)
        ENDIF
        IF finalName$ = "" OR finalName$ = "." OR finalName$ = ".." THEN
          hint$ = "Wpisz nazwe pliku"
        ELSEIF LEN(finalName$) + 4 > available THEN
          hint$ = "Nazwa za dluga"
        ELSE
          IF LCASE$(typedExt$) <> fileExt$ THEN typedExt$ = fileExt$
          NoteName$ = finalName$ + typedExt$
          EXIT FUNCTION
        ENDIF
      CASE ELSE
        IF LEN(keyIn$) > 1 OR (keyCode >= 32 AND keyCode <= 126) THEN
          IF INSTR("/\:*?" + CHR$(34) + "<>|", keyIn$) <> 0 THEN
            hint$ = "Niedozwolony znak"
          ELSEIF LEN(typed$) + LEN(keyIn$) > available THEN
            hint$ = "Nazwa za dluga"
          ELSEIF LEFT$(noteFolder$, 2) = "B:" AND LEN(keyIn$) > 1 THEN
            hint$ = "SD: wpisz znak ASCII"
          ELSE
            typed$ = typed$ + keyIn$
            hint$ = defaultHint$
          ENDIF
        ENDIF
    END SELECT
  LOOP
END FUNCTION

FUNCTION NoteSave(askName)
  LOCAL chosen$, diskPath$, targetExists, fileExt$, targetDrive$, saved
  chosen$ = currentName$
  IF chosen$ = "" OR askName THEN
    chosen$ = ""
    fileExt$ = NoteSaveFormat$()
    IF fileExt$ <> "" THEN chosen$ = NoteName$(fileExt$)
  ENDIF
  IF chosen$ = "" THEN
    message$ = "Anulowano zapis"
    EXIT FUNCTION
  ENDIF
  diskPath$ = noteFolder$ + chosen$
  IF NOT NoteFullPathValid(diskPath$) THEN
    message$ = "Za dluga lub zla sciezka"
    EXIT FUNCTION
  ENDIF
  targetExists = NotePathState(diskPath$)
  IF targetExists < 0 THEN
    message$ = "Nie mozna zapisac"
    EXIT FUNCTION
  ENDIF
  IF targetExists = 1 AND NOT NoteSameName(chosen$, currentName$) THEN
    IF NoteAsk$("NADPISAC PLIK?", "T  Nadpisz", "N  Wroc") <> "T" THEN
      message$ = "Anulowano zapis"
      EXIT FUNCTION
    ENDIF
  ELSEIF targetExists = 1 AND dirty = 0 THEN
    message$ = "Plik jest zapisany"
    NoteSave = 1
    EXIT FUNCTION
  ENDIF

  targetDrive$ = LEFT$(diskPath$, 2)
  ON ERROR SKIP 1
  DRIVE targetDrive$
  IF MM.ERRNO <> 0 THEN
    message$ = "Dysk niedostepny"
    EXIT FUNCTION
  ENDIF
  saved = NoteReplaceFile(diskPath$, targetExists)
  ON ERROR SKIP 1
  DRIVE launchDrive$
  IF NOT saved THEN EXIT FUNCTION
  currentName$ = chosen$
  dirty = 0
  message$ = "Zapisano plik " + UCASE$(RIGHT$(chosen$, 3))
  NoteSave = 1
END FUNCTION

FUNCTION NoteSameName(first$, second$)
  IF LEFT$(noteFolder$, 2) = "B:" THEN
    NoteSameName = (UCASE$(first$) = UCASE$(second$))
  ELSE
    NoteSameName = (first$ = second$)
  ENDIF
END FUNCTION

FUNCTION NoteReplaceFile(diskPath$, targetExists)
  LOCAL staging$, backup$, workBase$, counter, fileState, backupState
  ' Pliki robocze leza na tym samym dysku, wiec RENAME zachowuje dane.
  FOR counter = 1 TO 999
    workBase$ = LEFT$(diskPath$, 3) + "PICONOTE-" + STR$(counter, 3, 0, "0")
    staging$ = workBase$ + ".tmp"
    backup$ = workBase$ + ".bak"
    fileState = NotePathState(staging$)
    backupState = NotePathState(backup$)
    IF fileState = -2 OR backupState = -2 THEN EXIT FOR
    IF fileState = 0 AND backupState = 0 THEN EXIT FOR
  NEXT counter
  message$ = "Blad zapisu pliku"
  IF counter > 999 OR fileState <> 0 OR backupState <> 0 THEN EXIT FUNCTION
  IF NoteWrite(staging$) = 0 THEN
    NoteDelete staging$
    EXIT FUNCTION
  ENDIF
  IF targetExists = 1 THEN
    ON ERROR SKIP 1
    RENAME diskPath$ AS backup$
    IF MM.ERRNO <> 0 THEN
      NoteDelete staging$
      EXIT FUNCTION
    ENDIF
  ENDIF
  ON ERROR SKIP 1
  RENAME staging$ AS diskPath$
  IF MM.ERRNO <> 0 THEN
    IF targetExists = 1 THEN
      ON ERROR SKIP 1
      RENAME backup$ AS diskPath$
      IF MM.ERRNO <> 0 THEN
        PRINT "Plik: "; diskPath$
        PRINT "Kopia pliku: "; backup$
        PRINT "Nowa wersja: "; staging$
        message$ = "Kopia w .bak i .tmp"
        EXIT FUNCTION
      ENDIF
    ENDIF
    NoteDelete staging$
    EXIT FUNCTION
  ENDIF
  IF targetExists = 1 THEN NoteDelete backup$
  NoteReplaceFile = 1
END FUNCTION

FUNCTION NotePathState(diskPath$)
  LOCAL itemType
  ON ERROR SKIP 1
  itemType = MM.INFO(EXISTS FILE diskPath$)
  IF MM.ERRNO <> 0 THEN
    itemType = -2
  ELSEIF itemType = 0 THEN
    ON ERROR SKIP 1
    itemType = MM.INFO(EXISTS DIR diskPath$)
    IF itemType <> 0 THEN itemType = -1
    IF MM.ERRNO <> 0 THEN itemType = -2
  ENDIF
  NotePathState = itemType
END FUNCTION

SUB NoteDelete(diskPath$)
  ON ERROR SKIP 1
  KILL diskPath$
END SUB

FUNCTION NoteWrite(diskPath$)
  LOCAL rowNo, bytesOut$, passed, readBack$
  ON ERROR SKIP 1
  OPEN diskPath$ FOR OUTPUT AS #1
  IF MM.ERRNO <> 0 THEN EXIT FUNCTION
  passed = 1
  IF hasBom THEN
    ON ERROR SKIP 1
    PRINT #1, bom$;
    passed = (MM.ERRNO = 0)
  ENDIF
  FOR rowNo = 0 TO rowCount - 1
    IF passed = 0 THEN EXIT FOR
    bytesOut$ = NoteDiskRow$(rowNo)
    IF bytesOut$ <> "" THEN
      ON ERROR SKIP 1
      PRINT #1, bytesOut$;
      passed = (MM.ERRNO = 0)
    ENDIF
  NEXT rowNo
  ON ERROR SKIP 1
  CLOSE #1
  IF passed = 0 OR MM.ERRNO <> 0 THEN EXIT FUNCTION

  ON ERROR SKIP 1
  OPEN diskPath$ FOR INPUT AS #1
  IF MM.ERRNO <> 0 THEN EXIT FUNCTION
  IF hasBom THEN
    ON ERROR SKIP 1
    readBack$ = INPUT$(3, #1)
    passed = (MM.ERRNO = 0 AND readBack$ = bom$)
  ENDIF
  FOR rowNo = 0 TO rowCount - 1
    IF passed = 0 THEN EXIT FOR
    bytesOut$ = NoteDiskRow$(rowNo)
    IF bytesOut$ <> "" THEN
      ON ERROR SKIP 1
      readBack$ = INPUT$(LEN(bytesOut$), #1)
      passed = (MM.ERRNO = 0 AND readBack$ = bytesOut$)
    ENDIF
  NEXT rowNo
  IF passed THEN
    ON ERROR SKIP 1
    passed = EOF(#1)
    IF MM.ERRNO <> 0 THEN passed = 0
  ENDIF
  ON ERROR SKIP 1
  CLOSE #1
  NoteWrite = (passed <> 0 AND MM.ERRNO = 0)
END FUNCTION

FUNCTION NoteDiskRow$(rowNo)
  LOCAL result$
  result$ = note$(rowNo, activeBank)
  SELECT CASE ending(rowNo, activeBank)
    CASE EOL_CRLF
      result$ = result$ + CHR$(13) + CHR$(10)
    CASE EOL_LF
      result$ = result$ + CHR$(10)
    CASE EOL_CR
      result$ = result$ + CHR$(13)
      ' Po edycji CR i pusty wiersz z LF musza wciaz byc dwiema liniami.
      IF rowNo < rowCount - 1 THEN
        IF note$(rowNo + 1, activeBank) = "" AND ending(rowNo + 1, activeBank) = EOL_LF THEN
          result$ = result$ + CHR$(10)
        ENDIF
      ENDIF
  END SELECT
  NoteDiskRow$ = result$
END FUNCTION

FUNCTION NoteWait$()
  LOCAL entered$
  DO
    entered$ = NoteKey$()
    IF entered$ <> "" THEN EXIT DO
    PAUSE 5
  LOOP
  NoteWait$ = entered$
END FUNCTION

FUNCTION NoteKey$()
  LOCAL keyIn$, follow$, code, wanted, gotAt, untilTime
  IF pendingKey$ <> "" THEN
    keyIn$ = pendingKey$
    pendingKey$ = ""
  ELSE
    keyIn$ = INKEY$
  ENDIF
  IF keyIn$ = "" THEN EXIT FUNCTION

  code = ASC(keyIn$)
  IF code = 10 AND lastWasCR THEN
    lastWasCR = 0
    EXIT FUNCTION
  ENDIF
  lastWasCR = (code = 13)
  SELECT CASE code
    CASE 10
      keyIn$ = CHR$(13)
    CASE 19, 23
      keyIn$ = CHR$(K_SAVE)
    CASE 15
      keyIn$ = CHR$(K_OPEN)
    CASE 17, 18
      keyIn$ = CHR$(K_EXIT)
    CASE 14
      keyIn$ = CHR$(K_NEW)
    CASE 7
      keyIn$ = CHR$(K_HELP)
    CASE 27
      keyIn$ = NoteEscape$()
    CASE 194 TO 244
      wanted = NoteUtfBytes(code)
      FOR gotAt = 2 TO wanted
        untilTime = TIMER + 45
        DO
          follow$ = INKEY$
          IF follow$ <> "" THEN EXIT DO
          IF TIMER >= untilTime THEN EXIT FUNCTION
          PAUSE 1
        LOOP
        code = ASC(follow$)
        IF code < 128 OR code > 191 THEN
          pendingKey$ = follow$
          EXIT FUNCTION
        ENDIF
        keyIn$ = keyIn$ + follow$
      NEXT gotAt
  END SELECT
  NoteKey$ = keyIn$
END FUNCTION

' INKEY$ tlumaczy klawisze PicoMite. Obsluz tez surowe sekwencje terminala.
FUNCTION NoteEscape$()
  LOCAL prefix$, seq$, piece$, finalCode, keyCode, untilTime
  NoteEscape$ = CHR$(27)
  untilTime = TIMER + 24
  DO
    prefix$ = INKEY$
    IF prefix$ <> "" THEN EXIT DO
    IF TIMER >= untilTime THEN EXIT FUNCTION
    PAUSE 1
  LOOP
  IF prefix$ <> "[" AND prefix$ <> "O" THEN
    pendingKey$ = prefix$
    EXIT FUNCTION
  ENDIF

  NoteEscape$ = ""
  untilTime = TIMER + 24
  DO WHILE LEN(seq$) < 12
    piece$ = INKEY$
    IF piece$ = "" THEN
      IF TIMER >= untilTime THEN EXIT FUNCTION
      PAUSE 1
    ELSE
      seq$ = seq$ + piece$
      finalCode = ASC(piece$)
      IF finalCode >= 64 AND finalCode <= 126 THEN
        IF seq$ <> "[" THEN EXIT DO
      ENDIF
    ENDIF
  LOOP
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
      keyCode = K_SAVE
    CASE "Q", "12~", "[B"
      keyCode = K_OPEN
    CASE "R", "13~", "[C"
      keyCode = K_EXIT
    CASE "S", "14~", "[D"
      keyCode = K_NEW
    CASE "15~", "[E"
      keyCode = K_HELP
    CASE "17~"
      keyCode = K_SAVE_AS
  END SELECT
  IF keyCode <> 0 THEN NoteEscape$ = CHR$(keyCode)
END FUNCTION

FUNCTION NoteUtfBytes(code)
  NoteUtfBytes = 1
  SELECT CASE code
    CASE 194 TO 223
      NoteUtfBytes = 2
    CASE 224 TO 239
      NoteUtfBytes = 3
    CASE 240 TO 244
      NoteUtfBytes = 4
  END SELECT
END FUNCTION

FUNCTION NoteNext(rowText$, atByte)
  LOCAL byteCount, code, partAt
  NoteNext = atByte + 1
  code = ASC(MID$(rowText$, atByte, 1))
  IF code < 194 OR code > 244 THEN EXIT FUNCTION
  byteCount = NoteUtfBytes(code)
  IF atByte + byteCount - 1 > LEN(rowText$) THEN EXIT FUNCTION
  FOR partAt = atByte + 1 TO atByte + byteCount - 1
    code = ASC(MID$(rowText$, partAt, 1))
    IF code < 128 OR code > 191 THEN EXIT FUNCTION
  NEXT partAt
  NoteNext = atByte + byteCount
END FUNCTION

FUNCTION NotePrev(rowText$, atByte)
  LOCAL seekAt, code
  NotePrev = atByte - 1
  seekAt = atByte - 1
  DO WHILE seekAt > 1 AND atByte - seekAt < 4
    code = ASC(MID$(rowText$, seekAt, 1))
    IF code < 128 OR code > 191 THEN EXIT DO
    INC seekAt, -1
  LOOP
  IF NoteNext(rowText$, seekAt) = atByte THEN NotePrev = seekAt
END FUNCTION

FUNCTION NoteColumn(rowText$, endAt)
  LOCAL atByte, cells
  atByte = 1
  DO WHILE atByte < endAt
    atByte = NoteNext(rowText$, atByte)
    INC cells
  LOOP
  NoteColumn = cells
END FUNCTION

FUNCTION NoteOffset(rowText$, wantedCells)
  LOCAL atByte, cells, sizeBytes
  atByte = 1
  sizeBytes = LEN(rowText$)
  DO WHILE atByte <= sizeBytes AND cells < wantedCells
    atByte = NoteNext(rowText$, atByte)
    INC cells
  LOOP
  NoteOffset = atByte
END FUNCTION

' Znaki: a A c C e E l L n N o O s S z Z z Z (z ogonkami i kreskami), znak wsteczny.
DEFINEFONT #10
  13410806 7A020700 28728627 86288ABE 82228710 C8110027 000782A0 FA220700
  08FA0607 8C0F823C 608C8260 09820087 800FC228 8A328B10 2C128028 8068AAB2
  8A228710 C8110027 00278AA2 70A08710 E811002F 002F7020 21848F10 E013800F
  800F2184 21840F20 E023800F 800F2184 00008040 00000000
END DEFINEFONT
