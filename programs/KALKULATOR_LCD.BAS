' KALKULATOR LCD v1.1
' Waveshare RP2040-LCD-0.96
' PicoMite MMBasic
' Odtworzono z rozmowy.
OPTION EXPLICIT
DIM a AS FLOAT
DIM b AS FLOAT
DIM wynik AS FLOAT
DIM wybor AS INTEGER
DIM opis$ AS STRING
DIM komunikat$ AS STRING

DO
  CLS RGB(5, 10, 25)
  TEXT 8, 5, "Pico CALC v1.1",,,,RGB(0,255,255)
  LINE 5, 20, 155, 20, 1, RGB(0,150,255)
  TEXT 8, 28, "1:+ 2:- 3:*"
  TEXT 8, 43, "4:/ 0:EXIT"
  PRINT
  PRINT "KALKULATOR LCD"
  PRINT "1 + 2 - 3 * 4 /"
  PRINT "0 - Wyjscie"
  INPUT "Dzialanie: ", wybor
  IF wybor = 0 THEN EXIT DO
  IF wybor >= 1 AND wybor <= 4 THEN
    INPUT "Liczba A: ", a
    INPUT "Liczba B: ", b
    komunikat$ = ""
    SELECT CASE wybor
      CASE 1
        wynik = a + b
        opis$ = "+"
      CASE 2
        wynik = a - b
        opis$ = "-"
      CASE 3
        wynik = a * b
        opis$ = "*"
      CASE 4
        opis$ = "/"
        IF b = 0 THEN
          komunikat$ = "DIV BY ZERO!"
        ELSE
          wynik = a / b
        ENDIF
    END SELECT
    CLS RGB(5, 10, 25)
    TEXT 8, 5, "WYNIK",,,,RGB(0,255,255)
    LINE 5, 20, 155, 20, 1, RGB(0,150,255)
    IF komunikat$ = "" THEN
      PRINT "Wynik = "; wynik
      TEXT 8, 30, LEFT$(STR$(wynik), 19),,,,RGB(0,255,0)
    ELSE
      PRINT komunikat$
      TEXT 8, 30, komunikat$,,,,RGB(255,80,80)
    ENDIF
    TEXT 8, 62, "PicoMite BASIC"
    PAUSE 3000
  ELSE
    PRINT "Nieprawidlowy wybor!"
    PAUSE 1000
  ENDIF
LOOP

CLS RGB(BLACK)
PRINT "Koniec programu"
END
