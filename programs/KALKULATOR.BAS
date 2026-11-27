' KALKULATOR v1.0 - PicoMite MMBasic
' Odtworzono z rozmowy. Uwzgledniono osobna zmienna do potwierdzenia.
OPTION EXPLICIT
DIM a AS FLOAT
DIM b AS FLOAT
DIM wynik AS FLOAT
DIM wybor AS INTEGER
DIM potwierdzenie$ AS STRING

DO
  PRINT
  PRINT "=============================="
  PRINT " KALKULATOR v1.0"
  PRINT " PicoMite"
  PRINT "=============================="
  PRINT "1. Dodawanie (+)"
  PRINT "2. Odejmowanie (-)"
  PRINT "3. Mnozenie (*)"
  PRINT "4. Dzielenie (/)"
  PRINT "0. Wyjscie"
  INPUT "Wybierz dzialanie: ", wybor
  IF wybor = 0 THEN EXIT DO
  IF wybor < 1 OR wybor > 4 THEN
    PRINT "Nieprawidlowy wybor!"
    CONTINUE DO
  ENDIF

  INPUT "Podaj pierwsza liczbe: ", a
  INPUT "Podaj druga liczbe: ", b
  SELECT CASE wybor
    CASE 1
      wynik = a + b
    CASE 2
      wynik = a - b
    CASE 3
      wynik = a * b
    CASE 4
      IF b = 0 THEN
        PRINT "BLAD: Dzielenie przez zero!"
        PAUSE 2000
        CONTINUE DO
      ENDIF
      wynik = a / b
  END SELECT
  PRINT "WYNIK = "; wynik
  INPUT "Enter - kolejne dzialanie", potwierdzenie$
LOOP

PRINT "Koniec programu."
END
