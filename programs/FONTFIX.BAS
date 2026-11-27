DIM al$(3)
DIM INTEGER i, pierwsza
DIM l$, f$, o$, q$, nf$
al$(0) = "LT"
al$(1) = "CT"
al$(2) = "CM"
al$(3) = "RT"
q$ = CHR$(34)
INPUT "Plik .bas: ", f$
INPUT "Czcionka 7 lub 8: ", nf$
IF nf$ <> "7" AND nf$ <> "8" THEN nf$ = "7"
IF MM.INFO(FILESIZE f$) < 1 THEN
  PRINT "Brak pliku"
  END
ENDIF
o$ = "f_" + f$
OPEN f$ FOR INPUT AS #1
OPEN o$ FOR OUTPUT AS #2
pierwsza = 1
DO WHILE NOT EOF(#1)
  LINE INPUT #1, l$
  IF pierwsza = 1 THEN
    pierwsza = 0
    IF UCASE$(LEFT$(l$, 4)) <> "FONT" THEN PRINT #2, "FONT " + nf$
  ENDIF
  FOR i = 0 TO 3
    l$ = Zam$(l$, q$ + al$(i) + q$ + ",1,", q$ + al$(i) + q$ + "," + nf$ + ",")
    l$ = Zam$(l$, q$ + al$(i) + q$ + ", 1,", q$ + al$(i) + q$ + ", " + nf$ + ",")
  NEXT i
  PRINT #2, l$
LOOP
CLOSE #1
CLOSE #2
PRINT "Gotowe: " + o$
END

FUNCTION Zam$(s$, a$, b$)
  LOCAL r$, p
  r$ = s$
  p = INSTR(r$, a$)
  DO WHILE p > 0
    r$ = LEFT$(r$, p - 1) + b$ + MID$(r$, p + LEN(a$))
    p = INSTR(r$, a$)
  LOOP
  Zam$ = r$
END FUNCTION
