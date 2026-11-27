FONT 7
DIM fn$(79) LENGTH 40
DIM rp$(119) LENGTH 60
DIM rd$(119) LENGTH 20
DIM tnm$(59) LENGTH 40
DIM tor$(59) LENGTH 60
DIM tdt$(59) LENGTH 20
DIM pl$(14) LENGTH 40
DIM wpis$
DIM INTEGER pid(14), pn
DIM INTEGER n, cur, ofs, koniec, rc, tc, regd, wpOk
DIM INTEGER cK, cW, cC
Glowna
END

FUNCTION Klawisz$()
  LOCAL k$
  DO
    k$ = INKEY$
  LOOP UNTIL k$ <> ""
  Klawisz$ = k$
END FUNCTION

SUB Czekaj
  LOCAL k$
  k$ = Klawisz$()
END SUB

FUNCTION CwP$()
  LOCAL c$, r$, i
  c$ = CWD$
  r$ = ""
  FOR i = 1 TO LEN(c$)
    IF MID$(c$, i, 1) = "\" THEN
      r$ = r$ + "/"
    ELSE
      r$ = r$ + MID$(c$, i, 1)
    ENDIF
  NEXT i
  IF MID$(r$, 2, 1) = ":" THEN r$ = MID$(r$, 3)
  IF r$ = "" THEN r$ = "/"
  IF LEN(r$) > 1 AND RIGHT$(r$, 1) = "/" THEN r$ = LEFT$(r$, LEN(r$) - 1)
  CwP$ = r$
END FUNCTION

FUNCTION Pelna$(nm$)
  LOCAL c$
  c$ = CwP$()
  IF c$ = "/" THEN
    Pelna$ = "/" + nm$
  ELSE
    Pelna$ = c$ + "/" + nm$
  ENDIF
END FUNCTION

FUNCTION WKoszu()
  IF UCASE$(CwP$()) = "/KOSZ" THEN
    WKoszu = 1
  ELSE
    WKoszu = 0
  ENDIF
END FUNCTION

FUNCTION Chroniony(nm$)
  Chroniony = 0
  IF UCASE$(nm$) = "KOSZ" AND CwP$() = "/" THEN Chroniony = 1
END FUNCTION

FUNCTION Zly(s$)
  LOCAL i, c$
  Zly = 0
  FOR i = 1 TO LEN(s$)
    c$ = MID$(s$, i, 1)
    IF c$ = "/" OR c$ = "\" OR c$ = ";" OR c$ = ":" OR c$ = "*" OR c$ = "?" THEN Zly = 1
  NEXT i
END FUNCTION

FUNCTION DataOk(s$)
  LOCAL d, m, y
  DataOk = 0
  IF LEN(s$) = 10 THEN
    d = VAL(LEFT$(s$, 2))
    m = VAL(MID$(s$, 4, 2))
    y = VAL(RIGHT$(s$, 4))
    IF MID$(s$, 3, 1) = "-" AND MID$(s$, 6, 1) = "-" THEN
      IF d >= 1 AND d <= 31 AND m >= 1 AND m <= 12 AND y >= 2000 AND y <= 2099 THEN DataOk = 1
    ENDIF
  ENDIF
END FUNCTION

FUNCTION CzasOk(s$)
  LOCAL h, m, c
  CzasOk = 0
  IF LEN(s$) = 8 THEN
    h = VAL(LEFT$(s$, 2))
    m = VAL(MID$(s$, 4, 2))
    c = VAL(RIGHT$(s$, 2))
    IF MID$(s$, 3, 1) = ":" AND MID$(s$, 6, 1) = ":" THEN
      IF h >= 0 AND h <= 23 AND m >= 0 AND m <= 59 AND c >= 0 AND c <= 59 THEN CzasOk = 1
    ENDIF
  ENDIF
END FUNCTION

SUB RegLoad
  LOCAL l$, p
  rc = 0
  IF MM.INFO(FILESIZE "/FM.DAT") < 1 THEN EXIT SUB
  OPEN "/FM.DAT" FOR INPUT AS #1
  DO WHILE EOF(#1) = 0 AND rc < 120
    LINE INPUT #1, l$
    p = INSTR(l$, ";")
    IF p > 1 THEN
      rp$(rc) = LEFT$(l$, p - 1)
      rd$(rc) = MID$(l$, p + 1, 19)
      rc = rc + 1
    ENDIF
  LOOP
  CLOSE #1
END SUB

SUB RegSave
  LOCAL i
  OPEN "/FM.DAT" FOR OUTPUT AS #1
  FOR i = 0 TO rc - 1
    PRINT #1, rp$(i) + ";" + rd$(i)
  NEXT i
  CLOSE #1
  regd = 0
END SUB

FUNCTION RegFind(k$)
  LOCAL i, r
  r = -1
  FOR i = 0 TO rc - 1
    IF rp$(i) = k$ THEN r = i
  NEXT i
  RegFind = r
END FUNCTION

FUNCTION Utw$(k$, nm$)
  LOCAL i, m$
  i = RegFind(k$)
  IF i >= 0 THEN
    Utw$ = rd$(i)
  ELSE
    m$ = LEFT$(MM.INFO$(MODIFIED nm$), 19)
    IF rc < 120 AND LEN(k$) <= 60 AND m$ <> "" THEN
      rp$(rc) = k$
      rd$(rc) = m$
      rc = rc + 1
      regd = 1
    ENDIF
    Utw$ = m$
  ENDIF
END FUNCTION

SUB RegMove(a$, b$)
  LOCAL i
  i = RegFind(a$)
  IF i >= 0 AND LEN(b$) <= 60 THEN
    rp$(i) = b$
    regd = 1
  ENDIF
END SUB

SUB RegDel(k$)
  LOCAL i
  i = RegFind(k$)
  IF i >= 0 THEN
    rp$(i) = rp$(rc - 1)
    rd$(i) = rd$(rc - 1)
    rc = rc - 1
    regd = 1
  ENDIF
END SUB

SUB TrsLoad
  LOCAL l$, p1, p2, r$
  tc = 0
  IF MM.INFO(FILESIZE "/FM.TRS") < 1 THEN EXIT SUB
  OPEN "/FM.TRS" FOR INPUT AS #1
  DO WHILE EOF(#1) = 0 AND tc < 60
    LINE INPUT #1, l$
    p1 = INSTR(l$, ";")
    IF p1 > 1 THEN
      r$ = MID$(l$, p1 + 1)
      p2 = INSTR(r$, ";")
      IF p2 > 1 THEN
        tnm$(tc) = LEFT$(l$, p1 - 1)
        tor$(tc) = LEFT$(r$, p2 - 1)
        tdt$(tc) = MID$(r$, p2 + 1, 19)
        tc = tc + 1
      ENDIF
    ENDIF
  LOOP
  CLOSE #1
END SUB

SUB TrsSave
  LOCAL i
  OPEN "/FM.TRS" FOR OUTPUT AS #1
  FOR i = 0 TO tc - 1
    PRINT #1, tnm$(i) + ";" + tor$(i) + ";" + tdt$(i)
  NEXT i
  CLOSE #1
END SUB

FUNCTION TrsFind(t$)
  LOCAL i, r
  r = -1
  FOR i = 0 TO tc - 1
    IF tnm$(i) = t$ THEN r = i
  NEXT i
  TrsFind = r
END FUNCTION

SUB TrsAdd(t$, o$, d$)
  IF tc < 60 THEN
    tnm$(tc) = LEFT$(t$, 40)
    tor$(tc) = LEFT$(o$, 60)
    tdt$(tc) = LEFT$(d$, 19)
    tc = tc + 1
  ENDIF
END SUB

SUB TrsDel(t$)
  LOCAL i
  i = TrsFind(t$)
  IF i >= 0 THEN
    tnm$(i) = tnm$(tc - 1)
    tor$(i) = tor$(tc - 1)
    tdt$(i) = tdt$(tc - 1)
    tc = tc - 1
    TrsSave
  ENDIF
END SUB

SUB Lista
  LOCAL f$, k, i, j, t$, kat$, d$, u$
  n = 0
  kat$ = CwP$()
  FOR k = 1 TO 2
    IF k = 1 THEN
      f$ = DIR$("*", DIR)
    ELSE
      f$ = DIR$("*", FILE)
    ENDIF
    DO WHILE f$ <> "" AND n < 80
      IF LEFT$(f$, 1) <> "." AND LEN(f$) <= 38 THEN
        u$ = UCASE$(f$)
        IF kat$ <> "/" OR (u$ <> "FM.DAT" AND u$ <> "FM.TRS" AND u$ <> "FM.ARG") THEN
          fn$(n) = STR$(k) + f$
          n = n + 1
          IF k = 2 THEN d$ = Utw$(Pelna$(f$), f$)
        ENDIF
      ENDIF
      f$ = DIR$()
    LOOP
  NEXT k
  FOR i = 1 TO n - 1
    t$ = fn$(i)
    j = i - 1
    DO
      IF j < 0 THEN EXIT DO
      IF fn$(j) <= t$ THEN EXIT DO
      fn$(j + 1) = fn$(j)
      j = j - 1
    LOOP
    fn$(j + 1) = t$
  NEXT i
  IF cur > n - 1 THEN cur = n - 1
  IF cur < 0 THEN cur = 0
  IF regd = 1 THEN RegSave
END SUB

SUB Szukaj(code$)
  LOCAL i
  FOR i = 0 TO n - 1
    IF fn$(i) = code$ THEN cur = i
  NEXT i
END SUB

SUB Ikona(x, y, t, sel)
  LOCAL fg, bg, ac
  IF sel = 1 THEN
    fg = cW
    bg = cK
    ac = cK
  ELSE
    fg = cK
    bg = cW
    ac = cC
  ENDIF
  IF t = 1 THEN
    BOX x, y, 6, 3, 1, fg, bg
    BOX x, y + 2, 13, 8, 1, fg, ac
    LINE x + 2, y + 5, x + 10, y + 5, 1, fg
  ELSEIF t = 2 THEN
    LINE x + 1, y + 1, x + 11, y + 1, 1, fg
    LINE x + 4, y, x + 8, y, 1, fg
    BOX x + 2, y + 2, 9, 8, 1, fg, bg
    LINE x + 5, y + 4, x + 5, y + 8, 1, fg
    LINE x + 8, y + 4, x + 8, y + 8, 1, fg
  ELSEIF t = 3 THEN
    BOX x + 1, y, 11, 10, 1, fg, bg
    LINE x + 4, y + 2, x + 4, y + 7, 1, fg
    LINE x + 4, y + 2, x + 9, y + 4, 1, fg
    LINE x + 4, y + 7, x + 9, y + 4, 1, fg
  ELSE
    BOX x + 1, y, 11, 10, 1, fg, bg
    LINE x + 8, y, x + 8, y + 3, 1, fg
    LINE x + 8, y + 3, x + 11, y + 3, 1, fg
    LINE x + 3, y + 5, x + 9, y + 5, 1, fg
    LINE x + 3, y + 7, x + 9, y + 7, 1, fg
  ENDIF
END SUB

SUB Rysuj
  LOCAL i, idx, x, y, nm$, tp, ic, fg, bg, d$, sz, s$, r1, r0, sl
  r1 = INT(cur / 4)
  r0 = INT(ofs / 4)
  IF r1 < r0 THEN r0 = r1
  IF r1 > r0 + 2 THEN r0 = r1 - 2
  ofs = r0 * 4
  BOX 0, 0, 160, 80, 1, cK, cW
  LINE 0, 10, 159, 10, 1, cK
  LINE 0, 69, 159, 69, 1, cK
  TEXT 3, 1, LEFT$("A:" + CwP$(), 18), "LT", 7, 1, cK, cW
  TEXT 157, 1, "M:menu", "RT", 7, 1, cK, cW
  IF n = 0 THEN TEXT 80, 36, "(pusto)", "CT", 7, 1, cK, cW
  FOR i = 0 TO 11
    idx = ofs + i
    IF idx < n THEN
      x = 2 + (i MOD 4) * 39
      y = 12 + INT(i / 4) * 19
      nm$ = MID$(fn$(idx), 2)
      tp = VAL(LEFT$(fn$(idx), 1))
      ic = 0
      IF tp = 1 THEN
        ic = 1
        IF UCASE$(nm$) = "KOSZ" AND CwP$() = "/" THEN ic = 2
      ELSEIF UCASE$(RIGHT$(nm$, 4)) = ".BAS" THEN
        ic = 3
      ENDIF
      sl = 0
      fg = cK
      bg = cW
      IF idx = cur THEN
        sl = 1
        fg = cW
        bg = cK
      ENDIF
      BOX x, y, 38, 19, 1, bg, bg
      Ikona x + 12, y + 1, ic, sl
      d$ = nm$
      IF LEN(d$) > 6 THEN d$ = LEFT$(d$, 5) + "~"
      TEXT x + 19, y + 11, d$, "CT", 7, 1, fg, bg
    ENDIF
  NEXT i
  IF n > 0 THEN
    nm$ = MID$(fn$(cur), 2)
    tp = VAL(LEFT$(fn$(cur), 1))
    TEXT 3, 71, LEFT$(nm$, 17), "LT", 7, 1, cK, cW
    IF tp = 1 THEN
      s$ = "<DIR>"
    ELSE
      sz = MM.INFO(FILESIZE nm$)
      IF sz >= 1024 THEN
        s$ = STR$(INT(sz / 1024)) + " KB"
      ELSE
        s$ = STR$(sz) + " B"
      ENDIF
    ENDIF
    TEXT 157, 71, s$, "RT", 7, 1, cK, cW
  ENDIF
END SUB

SUB Komunikat(s$)
  BOX 8, 20, 144, 38, 1, cK, cW
  TEXT 80, 28, s$, "CT", 7, 1, cK, cW
  TEXT 80, 42, "Klawisz...", "CT", 7, 1, cK, cW
  Czekaj
END SUB

FUNCTION Pytaj(q$)
  LOCAL k$
  BOX 8, 20, 144, 40, 1, cK, cW
  TEXT 80, 28, q$, "CT", 7, 1, cK, cW
  TEXT 80, 44, "T = tak   N = nie", "CT", 7, 1, cK, cW
  DO
    k$ = LCASE$(Klawisz$())
  LOOP UNTIL k$ = "t" OR k$ = "n" OR k$ = CHR$(27)
  IF k$ = "t" THEN
    Pytaj = 1
  ELSE
    Pytaj = 0
  ENDIF
END FUNCTION

SUB Wpisz(p$, v$)
  LOCAL k$, c, s$
  s$ = v$
  wpOk = 0
  DO
    BOX 6, 16, 148, 48, 1, cK, cW
    TEXT 10, 20, p$, "LT", 7, 1, cK, cW
    BOX 10, 34, 140, 12, 1, cK, cW
    TEXT 12, 36, RIGHT$(s$ + "_", 22) + " ", "LT", 7, 1, cK, cW
    TEXT 10, 50, "Enter=OK  Esc=anuluj", "LT", 7, 1, cK, cW
    k$ = Klawisz$()
    c = ASC(k$)
    IF c = 13 OR c = 10 THEN
      wpOk = 1
    ELSEIF c = 27 THEN
      wpOk = 2
    ELSEIF c = 8 OR c = 127 THEN
      IF LEN(s$) > 0 THEN s$ = LEFT$(s$, LEN(s$) - 1)
    ELSEIF c >= 32 AND c < 127 AND LEN(s$) < 38 THEN
      s$ = s$ + k$
    ENDIF
  LOOP UNTIL wpOk > 0
  wpis$ = s$
END SUB

SUB Wlasc
  LOCAL nm$, tp, sz, m$, u$, i
  IF n = 0 THEN EXIT SUB
  nm$ = MID$(fn$(cur), 2)
  tp = VAL(LEFT$(fn$(cur), 1))
  BOX 0, 0, 160, 80, 1, cK, cW
  LINE 0, 10, 159, 10, 1, cK
  TEXT 80, 1, "WLASCIWOSCI", "CT", 7, 1, cK, cW
  TEXT 3, 12, "Nazwa: " + LEFT$(nm$, 19), "LT", 7, 1, cK, cW
  m$ = LEFT$(MM.INFO$(MODIFIED nm$), 19)
  IF m$ = "" THEN m$ = "brak danych"
  IF tp = 1 THEN
    TEXT 3, 21, "Typ: Folder", "LT", 7, 1, cK, cW
    TEXT 3, 30, "Rozmiar: -", "LT", 7, 1, cK, cW
  ELSE
    sz = MM.INFO(FILESIZE nm$)
    IF UCASE$(RIGHT$(nm$, 4)) = ".BAS" THEN
      TEXT 3, 21, "Typ: Program BASIC", "LT", 7, 1, cK, cW
    ELSE
      TEXT 3, 21, "Typ: Plik", "LT", 7, 1, cK, cW
    ENDIF
    IF sz >= 1024 THEN
      TEXT 3, 30, "Rozmiar: " + STR$(sz) + " B (" + STR$(INT(sz / 1024)) + " KB)", "LT", 7, 1, cK, cW
    ELSE
      TEXT 3, 30, "Rozmiar: " + STR$(sz) + " B", "LT", 7, 1, cK, cW
    ENDIF
  ENDIF
  TEXT 3, 39, "Zmodyfikowano:", "LT", 7, 1, cK, cW
  TEXT 3, 48, m$, "LT", 7, 1, cK, cW
  IF WKoszu() = 1 THEN
    i = TrsFind(nm$)
    IF i >= 0 THEN
      TEXT 3, 57, "Usunieto: " + LEFT$(tdt$(i), 10), "LT", 7, 1, cK, cW
      TEXT 3, 66, "Z: " + RIGHT$(tor$(i), 23), "LT", 7, 1, cK, cW
    ELSE
      TEXT 3, 57, "Brak danych o usunieciu", "LT", 7, 1, cK, cW
    ENDIF
  ELSE
    u$ = Utw$(Pelna$(nm$), nm$)
    IF u$ = "" THEN u$ = "brak danych"
    TEXT 3, 57, "Utworzono:", "LT", 7, 1, cK, cW
    TEXT 3, 66, u$, "LT", 7, 1, cK, cW
    IF regd = 1 THEN RegSave
  ENDIF
  Czekaj
END SUB

SUB DyskInfo
  LOCAL tot, fr
  tot = INT(MM.INFO(DISK SIZE) / 1024)
  fr = INT(MM.INFO(FREE SPACE) / 1024)
  BOX 0, 0, 160, 80, 1, cK, cW
  LINE 0, 10, 159, 10, 1, cK
  TEXT 80, 1, "DYSK A:", "CT", 7, 1, cK, cW
  TEXT 3, 16, "Pojemnosc: " + STR$(tot) + " KB", "LT", 7, 1, cK, cW
  TEXT 3, 28, "Wolne:     " + STR$(fr) + " KB", "LT", 7, 1, cK, cW
  TEXT 3, 40, "Uzyte:     " + STR$(tot - fr) + " KB", "LT", 7, 1, cK, cW
  TEXT 3, 56, "W folderze: " + STR$(n) + " poz.", "LT", 7, 1, cK, cW
  Czekaj
END SUB

SUB DataCzas
  Wpisz "Data DD-MM-RRRR", DATE$
  IF wpOk = 1 THEN
    IF DataOk(wpis$) = 1 THEN
      DATE$ = wpis$
    ELSE
      Komunikat "Zly format daty"
    ENDIF
  ENDIF
  Wpisz "Godz GG:MM:SS", LEFT$(TIME$, 8)
  IF wpOk = 1 THEN
    IF CzasOk(wpis$) = 1 THEN
      TIME$ = wpis$
    ELSE
      Komunikat "Zly format godziny"
    ENDIF
  ENDIF
END SUB

FUNCTION Pusty(nm$)
  LOCAL f$, r
  r = 1
  CHDIR nm$
  f$ = DIR$("*", ALL)
  DO WHILE f$ <> ""
    IF LEFT$(f$, 1) <> "." THEN r = 0
    f$ = DIR$()
  LOOP
  CHDIR ".."
  Pusty = r
END FUNCTION

SUB DoKosza(nm$)
  LOCAL t$, i, o$, tt$
  o$ = Pelna$(nm$)
  t$ = nm$
  tt$ = "/KOSZ/" + t$
  i = 0
  DO WHILE MM.INFO(EXISTS FILE tt$) <> 0
    i = i + 1
    t$ = STR$(i) + "_" + nm$
    tt$ = "/KOSZ/" + t$
  LOOP
  RENAME nm$ AS tt$
  TrsAdd t$, o$, DATE$ + " " + TIME$
  RegMove o$, tt$
  TrsSave
  RegSave
END SUB

SUB Usun
  LOCAL nm$, tp
  IF n = 0 THEN EXIT SUB
  nm$ = MID$(fn$(cur), 2)
  tp = VAL(LEFT$(fn$(cur), 1))
  IF Chroniony(nm$) = 1 THEN
    Komunikat "Folder systemowy"
    EXIT SUB
  ENDIF
  IF tp = 1 THEN
    IF Pytaj("Usunac pusty folder?") = 1 THEN
      IF Pusty(nm$) = 1 THEN
        RMDIR nm$
        RegDel Pelna$(nm$)
        RegSave
      ELSE
        Komunikat "Folder niepusty"
      ENDIF
    ENDIF
  ELSE
    IF Pytaj("Przeniesc do kosza?") = 1 THEN DoKosza nm$
  ENDIF
  Lista
END SUB

SUB Zmien
  LOCAL nm$, tp
  IF n = 0 THEN EXIT SUB
  nm$ = MID$(fn$(cur), 2)
  tp = VAL(LEFT$(fn$(cur), 1))
  IF Chroniony(nm$) = 1 THEN
    Komunikat "Folder systemowy"
    EXIT SUB
  ENDIF
  Wpisz "Nowa nazwa:", nm$
  IF wpOk <> 1 THEN EXIT SUB
  IF wpis$ = "" OR wpis$ = nm$ THEN EXIT SUB
  IF Zly(wpis$) = 1 THEN
    Komunikat "Niedozwolony znak"
    EXIT SUB
  ENDIF
  IF MM.INFO(EXISTS FILE wpis$) <> 0 THEN
    Komunikat "Nazwa jest zajeta"
    EXIT SUB
  ENDIF
  RENAME nm$ AS wpis$
  RegMove Pelna$(nm$), Pelna$(wpis$)
  RegSave
  Lista
  Szukaj STR$(tp) + wpis$
END SUB

SUB NowyF
  IF WKoszu() = 1 THEN EXIT SUB
  Wpisz "Nazwa folderu:", ""
  IF wpOk <> 1 THEN EXIT SUB
  IF wpis$ = "" THEN EXIT SUB
  IF Zly(wpis$) = 1 THEN
    Komunikat "Niedozwolony znak"
    EXIT SUB
  ENDIF
  IF MM.INFO(EXISTS FILE wpis$) <> 0 THEN
    Komunikat "Nazwa jest zajeta"
    EXIT SUB
  ENDIF
  MKDIR wpis$
  Lista
  Szukaj "1" + wpis$
END SUB

SUB Przywroc
  LOCAL nm$, i, lp, o$, d$, b$, t$, src$
  IF n = 0 THEN EXIT SUB
  IF VAL(LEFT$(fn$(cur), 1)) = 1 THEN
    Komunikat "To jest folder"
    EXIT SUB
  ENDIF
  nm$ = MID$(fn$(cur), 2)
  src$ = "/KOSZ/" + nm$
  i = TrsFind(nm$)
  IF i >= 0 THEN
    o$ = tor$(i)
  ELSE
    o$ = "/" + nm$
  ENDIF
  lp = 0
  FOR i = 1 TO LEN(o$)
    IF MID$(o$, i, 1) = "/" THEN lp = i
  NEXT i
  d$ = LEFT$(o$, lp - 1)
  b$ = MID$(o$, lp + 1)
  IF d$ <> "" THEN
    IF MM.INFO(EXISTS DIR d$) = 0 THEN d$ = ""
  ENDIF
  t$ = d$ + "/" + b$
  IF MM.INFO(EXISTS FILE t$) <> 0 THEN t$ = d$ + "/r_" + b$
  RENAME src$ AS t$
  RegMove src$, t$
  TrsDel nm$
  RegSave
  Lista
  Komunikat "Przywrocono"
END SUB

SUB UsunTrwale
  LOCAL nm$
  IF n = 0 THEN EXIT SUB
  IF VAL(LEFT$(fn$(cur), 1)) = 1 THEN
    Komunikat "To jest folder"
    EXIT SUB
  ENDIF
  nm$ = MID$(fn$(cur), 2)
  IF Pytaj("Usunac trwale?") = 1 THEN
    KILL nm$
    TrsDel nm$
    RegDel "/KOSZ/" + nm$
    RegSave
    Lista
  ENDIF
END SUB

SUB OproznKosz
  LOCAL i, nm$
  IF Pytaj("Oproznic caly kosz?") = 1 THEN
    FOR i = 0 TO n - 1
      IF VAL(LEFT$(fn$(i), 1)) = 2 THEN
        nm$ = MID$(fn$(i), 2)
        KILL nm$
        RegDel "/KOSZ/" + nm$
      ENDIF
    NEXT i
    tc = 0
    TrsSave
    RegSave
    Lista
  ENDIF
END SUB

SUB IdzKosz
  CHDIR "/KOSZ"
  cur = 0
  ofs = 0
  Lista
END SUB

SUB IdzRoot
  DRIVE "A:"
  CHDIR "/"
  cur = 0
  ofs = 0
  Lista
END SUB

SUB Wstecz
  IF CwP$() <> "/" THEN
    CHDIR ".."
    cur = 0
    ofs = 0
    Lista
  ENDIF
END SUB

SUB UruchomSel
  LOCAL nm$
  IF n = 0 THEN EXIT SUB
  nm$ = MID$(fn$(cur), 2)
  IF VAL(LEFT$(fn$(cur), 1)) = 2 AND UCASE$(RIGHT$(nm$, 4)) = ".BAS" THEN
    IF Pytaj("Uruchomic program?") = 1 THEN
      IF regd = 1 THEN RegSave
      RUN nm$
    ENDIF
  ELSE
    Komunikat "To nie program .BAS"
  ENDIF
END SUB

SUB Podglad(nm$)
  LOCAL pg, i, k$, l$, more
  pg = 0
  DO
    BOX 0, 0, 160, 80, 1, cK, cW
    LINE 0, 10, 159, 10, 1, cK
    LINE 0, 69, 159, 69, 1, cK
    TEXT 3, 1, LEFT$(nm$, 17), "LT", 7, 1, cK, cW
    TEXT 157, 1, "str " + STR$(pg + 1), "RT", 7, 1, cK, cW
    more = 0
    OPEN nm$ FOR INPUT AS #1
    FOR i = 1 TO pg * 7
      IF EOF(#1) = 0 THEN LINE INPUT #1, l$
    NEXT i
    FOR i = 0 TO 6
      IF EOF(#1) = 0 THEN
        LINE INPUT #1, l$
        TEXT 2, 12 + i * 8, LEFT$(l$, 26), "LT", 7, 1, cK, cW
      ENDIF
    NEXT i
    IF EOF(#1) = 0 THEN more = 1
    CLOSE #1
    TEXT 3, 71, "S dalej W wstecz Q wyjdz", "LT", 7, 1, cK, cW
    k$ = LCASE$(Klawisz$())
    IF (k$ = "s" OR k$ = "d" OR k$ = CHR$(129) OR k$ = CHR$(131)) AND more = 1 THEN pg = pg + 1
    IF (k$ = "w" OR k$ = "a" OR k$ = CHR$(128) OR k$ = CHR$(130)) AND pg > 0 THEN pg = pg - 1
  LOOP UNTIL k$ = "q" OR k$ = CHR$(27) OR k$ = CHR$(13)
END SUB

SUB OtworzZa
  LOCAL nm$, tp, full$, kat$, f$, i, sel, k$, pof, id
  IF n = 0 THEN EXIT SUB
  nm$ = MID$(fn$(cur), 2)
  tp = VAL(LEFT$(fn$(cur), 1))
  IF tp = 1 THEN
    Komunikat "To jest folder"
    EXIT SUB
  ENDIF
  full$ = Pelna$(nm$)
  pn = 0
  pl$(pn) = "Podglad tekstu"
  pid(pn) = 1
  pn = pn + 1
  pl$(pn) = "Edytuj w konsoli"
  pid(pn) = 2
  pn = pn + 1
  IF UCASE$(RIGHT$(nm$, 4)) = ".BAS" THEN
    pl$(pn) = "Uruchom ten program"
    pid(pn) = 3
    pn = pn + 1
  ENDIF
  kat$ = CwP$()
  CHDIR "/"
  f$ = DIR$("*.bas", FILE)
  DO WHILE f$ <> "" AND pn < 15
    IF UCASE$(f$) <> "FM.BAS" AND LEN(f$) <= 38 THEN
      pl$(pn) = f$
      pid(pn) = 4
      pn = pn + 1
    ENDIF
    f$ = DIR$()
  LOOP
  CHDIR kat$
  sel = 0
  pof = 0
  DO
    IF sel < pof THEN pof = sel
    IF sel > pof + 4 THEN pof = sel - 4
    BOX 6, 2, 148, 76, 1, cK, cW
    TEXT 80, 4, "OTWORZ ZA POMOCA", "CT", 7, 1, cK, cW
    LINE 6, 12, 153, 12, 1, cK
    FOR i = 0 TO 4
      IF pof + i < pn THEN
        IF pof + i = sel THEN
          BOX 8, 14 + i * 10, 144, 10, 1, cK, cK
          TEXT 10, 15 + i * 10, LEFT$(pl$(pof + i), 22), "LT", 7, 1, cW, cK
        ELSE
          TEXT 10, 15 + i * 10, LEFT$(pl$(pof + i), 22), "LT", 7, 1, cK, cW
        ENDIF
      ENDIF
    NEXT i
    TEXT 10, 68, "Enter=wybierz Esc=wroc", "LT", 7, 1, cK, cW
    k$ = LCASE$(Klawisz$())
    IF k$ = "w" OR k$ = CHR$(128) THEN sel = sel - 1
    IF k$ = "s" OR k$ = CHR$(129) THEN sel = sel + 1
    IF sel < 0 THEN sel = 0
    IF sel > pn - 1 THEN sel = pn - 1
  LOOP UNTIL k$ = CHR$(13) OR k$ = CHR$(10) OR k$ = CHR$(27)
  IF k$ = CHR$(27) THEN EXIT SUB
  id = pid(sel)
  IF id = 1 THEN
    Podglad nm$
  ELSEIF id = 2 THEN
    IF regd = 1 THEN RegSave
    CLS
    PRINT "Wpisz: EDIT " + CHR$(34) + nm$ + CHR$(34)
    END
  ELSEIF id = 3 THEN
    IF regd = 1 THEN RegSave
    RUN nm$
  ELSE
    OPEN "/FM.ARG" FOR OUTPUT AS #1
    PRINT #1, full$
    CLOSE #1
    IF regd = 1 THEN RegSave
    f$ = "/" + pl$(sel)
    RUN f$
  ENDIF
END SUB

SUB Otworz
  LOCAL nm$, tp
  IF n = 0 THEN EXIT SUB
  nm$ = MID$(fn$(cur), 2)
  tp = VAL(LEFT$(fn$(cur), 1))
  IF tp = 1 THEN
    CHDIR nm$
    cur = 0
    ofs = 0
    Lista
  ELSEIF UCASE$(RIGHT$(nm$, 4)) = ".BAS" AND WKoszu() = 0 THEN
    UruchomSel
  ELSE
    OtworzZa
  ENDIF
END SUB

SUB MenuWiecej
  LOCAL k$
  BOX 14, 14, 132, 54, 1, cK, cW
  TEXT 18, 18, "1 Info o dysku", "LT", 7, 1, cK, cW
  TEXT 18, 28, "2 Data i czas", "LT", 7, 1, cK, cW
  TEXT 18, 38, "3 O programie", "LT", 7, 1, cK, cW
  TEXT 18, 48, "4 Zakoncz", "LT", 7, 1, cK, cW
  TEXT 18, 58, "Inny klawisz = wroc", "LT", 7, 1, cK, cW
  k$ = Klawisz$()
  IF k$ = "1" THEN DyskInfo
  IF k$ = "2" THEN DataCzas
  IF k$ = "3" THEN Komunikat "Menedzer plikow 1.1"
  IF k$ = "4" THEN koniec = 1
END SUB

SUB Menu
  LOCAL k$, tr
  tr = WKoszu()
  BOX 14, 1, 132, 78, 1, cK, cW
  IF tr = 0 THEN
    TEXT 18, 4, "1 Wlasciwosci", "LT", 7, 1, cK, cW
    TEXT 18, 12, "2 Otworz za pomoca", "LT", 7, 1, cK, cW
    TEXT 18, 20, "3 Zmien nazwe", "LT", 7, 1, cK, cW
    TEXT 18, 28, "4 Usun do kosza", "LT", 7, 1, cK, cW
    TEXT 18, 36, "5 Nowy folder", "LT", 7, 1, cK, cW
    TEXT 18, 44, "6 Kosz", "LT", 7, 1, cK, cW
    TEXT 18, 52, "7 Folder glowny A:", "LT", 7, 1, cK, cW
    TEXT 18, 60, "8 Wiecej...", "LT", 7, 1, cK, cW
    TEXT 18, 68, "9 Zakoncz", "LT", 7, 1, cK, cW
  ELSE
    TEXT 18, 4, "1 Wlasciwosci", "LT", 7, 1, cK, cW
    TEXT 18, 12, "2 Otworz za pomoca", "LT", 7, 1, cK, cW
    TEXT 18, 20, "3 Przywroc", "LT", 7, 1, cK, cW
    TEXT 18, 28, "4 Usun trwale", "LT", 7, 1, cK, cW
    TEXT 18, 36, "5 Oproznij kosz", "LT", 7, 1, cK, cW
    TEXT 18, 44, "6 Folder glowny A:", "LT", 7, 1, cK, cW
    TEXT 18, 52, "7 Wiecej...", "LT", 7, 1, cK, cW
    TEXT 18, 60, "8 Zakoncz", "LT", 7, 1, cK, cW
  ENDIF
  k$ = Klawisz$()
  IF tr = 0 THEN
    IF k$ = "1" THEN Wlasc
    IF k$ = "2" THEN OtworzZa
    IF k$ = "3" THEN Zmien
    IF k$ = "4" THEN Usun
    IF k$ = "5" THEN NowyF
    IF k$ = "6" THEN IdzKosz
    IF k$ = "7" THEN IdzRoot
    IF k$ = "8" THEN MenuWiecej
    IF k$ = "9" THEN koniec = 1
  ELSE
    IF k$ = "1" THEN Wlasc
    IF k$ = "2" THEN OtworzZa
    IF k$ = "3" THEN Przywroc
    IF k$ = "4" THEN UsunTrwale
    IF k$ = "5" THEN OproznKosz
    IF k$ = "6" THEN IdzRoot
    IF k$ = "7" THEN MenuWiecej
    IF k$ = "8" THEN koniec = 1
  ENDIF
END SUB

SUB Petla
  LOCAL k$, tr
  DO
    Rysuj
    k$ = LCASE$(Klawisz$())
    tr = WKoszu()
    IF k$ = "a" OR k$ = CHR$(130) THEN cur = cur - 1
    IF k$ = "d" OR k$ = CHR$(131) THEN cur = cur + 1
    IF k$ = "w" OR k$ = CHR$(128) THEN cur = cur - 4
    IF k$ = "s" OR k$ = CHR$(129) THEN cur = cur + 4
    IF cur > n - 1 THEN cur = n - 1
    IF cur < 0 THEN cur = 0
    IF k$ = CHR$(13) OR k$ = CHR$(10) THEN Otworz
    IF k$ = "m" THEN Menu
    IF k$ = "i" THEN Wlasc
    IF k$ = "o" THEN OtworzZa
    IF k$ = "h" OR k$ = "0" THEN IdzRoot
    IF k$ = "b" OR k$ = CHR$(8) OR k$ = CHR$(127) THEN Wstecz
    IF tr = 0 THEN
      IF k$ = "r" THEN Zmien
      IF k$ = "u" OR k$ = CHR$(133) THEN Usun
      IF k$ = "n" THEN NowyF
      IF k$ = "t" THEN IdzKosz
    ELSE
      IF k$ = "r" THEN Przywroc
      IF k$ = "u" OR k$ = CHR$(133) THEN UsunTrwale
      IF k$ = "e" THEN OproznKosz
    ENDIF
    IF k$ = "q" THEN koniec = 1
  LOOP UNTIL koniec = 1
END SUB

SUB Glowna
  cK = RGB(0, 0, 0)
  cW = RGB(255, 255, 255)
  cC = RGB(0, 170, 170)
  DRIVE "A:"
  CHDIR "/"
  IF MM.INFO(EXISTS DIR "/KOSZ") = 0 THEN MKDIR "/KOSZ"
  RegLoad
  TrsLoad
  BOX 0, 0, 160, 80, 1, cK, cW
  LINE 0, 10, 159, 10, 1, cK
  TEXT 80, 1, "MENEDZER PLIKOW", "CT", 7, 1, cK, cW
  Ikona 40, 30, 1, 0
  Ikona 72, 30, 0, 0
  Ikona 104, 30, 2, 0
  TEXT 80, 60, "wersja 1.1", "CT", 7, 1, cK, cW
  PAUSE 1500
  IF Pytaj("Ustawic date i czas?") = 1 THEN DataCzas
  cur = 0
  ofs = 0
  koniec = 0
  Lista
  Petla
  IF regd = 1 THEN RegSave
  CLS
  TEXT 80, 40, "Koniec pracy", "CM", 7, 1
END SUB