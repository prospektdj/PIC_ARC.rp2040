DIM m$(79)
DIM nm$(32)
DIM mv$(8)
DIM INTEGER atk(32), sc(32), ty(32), dex(32), ev(32), evl(32)
DIM INTEGER pSp(2), pHp(2), pMx(2), pLv(2), pXp(2), trd(7), skr(7)
DIM INTEGER msp(9), mlv(9), mxp(9), mmx(9), mcnt
DIM INTEGER px, py, orbs, sk, pot, zl, kr, pcnt, koniec, mapa, pp, stn
DIM INTEGER trud, qn, qp, noc, ar, por
DIM INTEGER gsp, gel, gemx, gehp
RANDOMIZE TIMER
Init
Poczatek
Gra
CLS
TEXT 80,40,"Do zobaczenia!","CM"
END

SUB Init
  LOCAL i
  m$(0) = "####################"
  m$(1) = "#H.S...gggg......~~#"
  m$(2) = "#....K.gggg......~~#"
  m$(3) = "#..##..gggg..gg..A~#"
  m$(4) = "#..##.N......gg....#"
  m$(5) = "#gg......$##.......#"
  m$(6) = "#gg..ggg..##..ggg..#"
  m$(7) = "#.....ggg.....T.gg.#"
  m$(8) = "#.....ggg.........>#"
  m$(9) = "####################"
  m$(10) = "####################"
  m$(11) = "#<.....gggg..####..#"
  m$(12) = "#.....gggg..gg...S.#"
  m$(13) = "#..###.....gg..###.#"
  m$(14) = "#..###..gg.....###.#"
  m$(15) = "#.....gggg.......$.#"
  m$(16) = "#..gg..gggg...gg...#"
  m$(17) = "#..gg......###..T..#"
  m$(18) = "#H......gg.###....>#"
  m$(19) = "####################"
  m$(20) = "####################"
  m$(21) = "#<...LLLL....gggg..#"
  m$(22) = "#..S.LLLL....gggg..#"
  m$(23) = "#..gg.....LL....$..#"
  m$(24) = "#..gg.....LL.##....#"
  m$(25) = "#.........LL.##.gg.#"
  m$(26) = "#.gggg........gg..>#"
  m$(27) = "#.gggg..LLLL.......#"
  m$(28) = "#H.....gg...T..gg..#"
  m$(29) = "####################"
  m$(30) = "####################"
  m$(31) = "#<..ggg.....~~~....#"
  m$(32) = "#...ggg.....~~~..S.#"
  m$(33) = "#.##....ggg........#"
  m$(34) = "#.##..........gg...#"
  m$(35) = "#...ggg...####.....#"
  m$(36) = "#...ggg...####.gg..#"
  m$(37) = "#.........~~...$...#"
  m$(38) = "#H..gg....~~..T...>#"
  m$(39) = "####################"
  m$(40) = "####################"
  m$(41) = "#<..gg.....###.....#"
  m$(42) = "#...gg.....###..H..#"
  m$(43) = "#..###..gggg.......#"
  m$(44) = "#..###..gggg..gg...#"
  m$(45) = "#.......####....S..#"
  m$(46) = "#.gggg..####..$....#"
  m$(47) = "#.gggg........gggg>#"
  m$(48) = "#.........T........#"
  m$(49) = "####################"
  m$(50) = "####################"
  m$(51) = "#<..gggg....~~~....#"
  m$(52) = "#...gggg....~~~..H.#"
  m$(53) = "#.##....gg.........#"
  m$(54) = "#.##....gg...gggg..#"
  m$(55) = "#.....~~~....gggg..#"
  m$(56) = "#.gg..~~~.........>#"
  m$(57) = "#.gg.......###.$...#"
  m$(58) = "#S.........###..T..#"
  m$(59) = "####################"
  m$(60) = "####################"
  m$(61) = "#<..gggg.....~~....#"
  m$(62) = "#...gggg.....~~..H.#"
  m$(63) = "#.##...~~~..gggg...#"
  m$(64) = "#.##...~~~..gggg..>#"
  m$(65) = "#..gg..........###.#"
  m$(66) = "#..gg.S........###.#"
  m$(67) = "#.gggg~~..$.....gg.#"
  m$(68) = "#H.gggg~~......T...#"
  m$(69) = "####################"
  m$(70) = "####################"
  m$(71) = "#<..gggg.....###...#"
  m$(72) = "#...gggg.....###.H.#"
  m$(73) = "#..###.....~~~.....#"
  m$(74) = "#..###.....~~~.gg..#"
  m$(75) = "#.gg.........gg....#"
  m$(76) = "#.gg.S.........###.#"
  m$(77) = "#....gggg..$....gg.#"
  m$(78) = "#H...gggg........T.#"
  m$(79) = "####################"
  FOR i = 0 TO 32
    ev(i) = -1
  NEXT i
  mv$(0) = "Plomien"
  mv$(1) = "Strumien"
  mv$(2) = "Liscie"
  mv$(3) = "Glaz"
  mv$(4) = "Blyskawica"
  mv$(5) = "Mroz"
  mv$(6) = "Mrok"
  mv$(7) = "Jad"
  mv$(8) = "Burza"
  nm$(0) = "Ognik"  : atk(0) = 4 : ty(0) = 0 : sc(0) = RGB(255,110,0)
  nm$(1) = "Wodnik" : atk(1) = 3 : ty(1) = 1 : sc(1) = RGB(60,140,255)
  nm$(2) = "Listek" : atk(2) = 3 : ty(2) = 2 : sc(2) = RGB(0,220,60)
  nm$(3) = "Kamyk"  : atk(3) = 5 : ty(3) = 3 : sc(3) = RGB(170,170,170)
  nm$(4) = "Iskra"  : atk(4) = 4 : ty(4) = 4 : sc(4) = RGB(255,230,0)
  nm$(5) = "Plomyk" : atk(5) = 5 : ty(5) = 0 : sc(5) = RGB(255,60,60)
  nm$(6) = "Mchacz" : atk(6) = 2 : ty(6) = 2 : sc(6) = RGB(120,200,0)
  nm$(7) = "Fala"   : atk(7) = 4 : ty(7) = 1 : sc(7) = RGB(0,200,220)
  nm$(8) = "Sopelek" : atk(8) = 4 : ty(8) = 5 : sc(8) = RGB(150,220,255)
  nm$(9) = "Szron"   : atk(9) = 5 : ty(9) = 5 : sc(9) = RGB(200,240,255)
  nm$(10) = "Mrok"   : atk(10) = 5 : ty(10) = 6 : sc(10) = RGB(150,0,200)
  nm$(11) = "Widmo"  : atk(11) = 4 : ty(11) = 6 : sc(11) = RGB(100,100,160)
  nm$(12) = "Ognistar" : atk(12) = 6 : ty(12) = 0 : sc(12) = RGB(255,170,0)
  nm$(13) = "Wodnar"   : atk(13) = 5 : ty(13) = 1 : sc(13) = RGB(0,60,255)
  nm$(14) = "Lisciak"  : atk(14) = 5 : ty(14) = 2 : sc(14) = RGB(0,150,30)
  nm$(15) = "Glazar"   : atk(15) = 8 : ty(15) = 3 : sc(15) = RGB(220,220,220)
  nm$(16) = "Piorun"   : atk(16) = 6 : ty(16) = 4 : sc(16) = RGB(255,255,150)
  nm$(17) = "Lodowiec" : atk(17) = 7 : ty(17) = 5 : sc(17) = RGB(100,200,255)
  nm$(18) = "Cienior"  : atk(18) = 7 : ty(18) = 6 : sc(18) = RGB(200,0,255)
  nm$(19) = "Smok"     : atk(19) = 9 : ty(19) = 0 : sc(19) = RGB(255,80,0)
  nm$(20) = "Tytan"    : atk(20) = 10 : ty(20) = 3 : sc(20) = RGB(200,200,100)
  nm$(21) = "Bulgot"   : atk(21) = 4 : ty(21) = 7 : sc(21) = RGB(160,200,40)
  nm$(22) = "Grzyb"    : atk(22) = 3 : ty(22) = 7 : sc(22) = RGB(200,120,160)
  nm$(23) = "Zaba"     : atk(23) = 4 : ty(23) = 1 : sc(23) = RGB(60,180,120)
  nm$(24) = "Pijak"    : atk(24) = 5 : ty(24) = 6 : sc(24) = RGB(120,80,120)
  nm$(25) = "Toksyn"   : atk(25) = 7 : ty(25) = 7 : sc(25) = RGB(120,255,0)
  nm$(26) = "Muchomor" : atk(26) = 6 : ty(26) = 7 : sc(26) = RGB(255,80,160)
  nm$(27) = "Skorp"    : atk(27) = 5 : ty(27) = 8 : sc(27) = RGB(210,160,60)
  nm$(28) = "Kaktus"   : atk(28) = 4 : ty(28) = 2 : sc(28) = RGB(60,180,60)
  nm$(29) = "Waran"    : atk(29) = 5 : ty(29) = 8 : sc(29) = RGB(200,120,40)
  nm$(30) = "Mumia"    : atk(30) = 5 : ty(30) = 6 : sc(30) = RGB(230,230,200)
  nm$(31) = "Skorpion" : atk(31) = 8 : ty(31) = 8 : sc(31) = RGB(255,200,40)
  nm$(32) = "Faraon"   : atk(32) = 8 : ty(32) = 6 : sc(32) = RGB(240,220,120)
  ev(0) = 12 : evl(0) = 6
  ev(1) = 13 : evl(1) = 6
  ev(2) = 14 : evl(2) = 6
  ev(3) = 15 : evl(3) = 7
  ev(4) = 16 : evl(4) = 7
  ev(8) = 17 : evl(8) = 7
  ev(10) = 18 : evl(10) = 8
  ev(21) = 25 : evl(21) = 8
  ev(22) = 26 : evl(22) = 8
  ev(27) = 31 : evl(27) = 9
  ev(30) = 32 : evl(30) = 9
END SUB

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

SUB Ekran(l1$, l2$)
  CLS
  TEXT 80,25,l1$,"CM"
  TEXT 80,45,l2$,"CM"
  Czekaj
END SUB

SUB Msg(s$)
  BOX 0,48,160,18,1,RGB(black),RGB(black)
  TEXT 0,48,s$
  PAUSE 700
END SUB

FUNCTION LiczDex()
  LOCAL i, n
  n = 0
  FOR i = 0 TO 11
    n = n + dex(i)
  NEXT i
  LiczDex = n
END FUNCTION

FUNCTION LiczAll()
  LOCAL i, n
  n = LiczDex()
  FOR i = 21 TO 24
    n = n + dex(i)
  NEXT i
  FOR i = 27 TO 30
    n = n + dex(i)
  NEXT i
  LiczAll = n
END FUNCTION

FUNCTION LiczLeg()
  LiczLeg = dex(19) + dex(20)
END FUNCTION

FUNCTION Ewol(sp)
  Ewol = 0
  IF sp >= 12 THEN Ewol = 1
  IF sp >= 21 AND sp <= 24 THEN Ewol = 0
  IF sp >= 27 AND sp <= 30 THEN Ewol = 0
END FUNCTION

FUNCTION Aktywny()
  LOCAL i, r
  r = -1
  FOR i = pcnt - 1 TO 0 STEP -1
    IF pHp(i) > 0 THEN r = i
  NEXT i
  Aktywny = r
END FUNCTION

FUNCTION MaxLv()
  LOCAL i, r
  r = 0
  FOR i = 0 TO pcnt - 1
    IF pLv(i) > r THEN r = pLv(i)
  NEXT i
  MaxLv = r
END FUNCTION

FUNCTION Adv(x, y)
  LOCAL r
  r = 0
  IF x = 0 AND y = 2 THEN r = 1
  IF x = 2 AND y = 1 THEN r = 1
  IF x = 1 AND y = 0 THEN r = 1
  IF x = 1 AND y = 3 THEN r = 1
  IF x = 4 AND y = 1 THEN r = 1
  IF x = 3 AND y = 4 THEN r = 1
  IF x = 5 AND y = 2 THEN r = 1
  IF x = 0 AND y = 5 THEN r = 1
  IF x = 3 AND y = 5 THEN r = 1
  IF x = 6 AND y = 4 THEN r = 1
  IF x = 5 AND y = 6 THEN r = 1
  IF x = 7 AND y = 2 THEN r = 1
  IF x = 3 AND y = 7 THEN r = 1
  IF x = 0 AND y = 7 THEN r = 1
  IF x = 8 AND y = 4 THEN r = 1
  IF x = 8 AND y = 0 THEN r = 1
  IF x = 1 AND y = 8 THEN r = 1
  IF x = 2 AND y = 8 THEN r = 1
  Adv = r
END FUNCTION

FUNCTION Efekt(x, y)
  Efekt = Adv(x, y) - Adv(y, x)
END FUNCTION

FUNCTION Obrazenia(sa, la, sd)
  LOCAL d, e
  d = INT((atk(sa) + la) / 2) + INT(RND * 3) + 1
  e = Efekt(ty(sa), ty(sd))
  IF e = 1 THEN d = INT(d * 3 / 2)
  IF e = -1 THEN d = INT(d * 2 / 3)
  IF d < 1 THEN d = 1
  Obrazenia = d
END FUNCTION

SUB Zapisz
  LOCAL i
  OPEN "poke3.sav" FOR OUTPUT AS #1
  PRINT #1, px
  PRINT #1, py
  PRINT #1, mapa
  PRINT #1, orbs
  PRINT #1, sk
  PRINT #1, pot
  PRINT #1, zl
  PRINT #1, kr
  PRINT #1, trud
  PRINT #1, qn
  PRINT #1, qp
  PRINT #1, pcnt
  FOR i = 0 TO 2
    PRINT #1, pSp(i)
    PRINT #1, pHp(i)
    PRINT #1, pMx(i)
    PRINT #1, pLv(i)
    PRINT #1, pXp(i)
  NEXT i
  FOR i = 0 TO 32
    PRINT #1, dex(i)
  NEXT i
  FOR i = 0 TO 7
    PRINT #1, trd(i)
  NEXT i
  FOR i = 0 TO 7
    PRINT #1, skr(i)
  NEXT i
  PRINT #1, mcnt
  FOR i = 0 TO 9
    PRINT #1, msp(i)
    PRINT #1, mlv(i)
    PRINT #1, mxp(i)
    PRINT #1, mmx(i)
  NEXT i
  CLOSE #1
END SUB

FUNCTION Wczytaj()
  LOCAL i, f$, dxm, tm
  Wczytaj = 0
  f$ = "poke3.sav"
  dxm = 32
  tm = 7
  IF MM.INFO(FILESIZE f$) < 1 THEN
    f$ = "poke2.sav"
    dxm = 26
    tm = 6
    IF MM.INFO(FILESIZE f$) < 1 THEN
      f$ = "poke.sav"
      dxm = 20
      tm = 5
      IF MM.INFO(FILESIZE f$) < 1 THEN EXIT FUNCTION
    ENDIF
  ENDIF
  OPEN f$ FOR INPUT AS #1
  INPUT #1, px
  INPUT #1, py
  INPUT #1, mapa
  INPUT #1, orbs
  INPUT #1, sk
  INPUT #1, pot
  INPUT #1, zl
  INPUT #1, kr
  INPUT #1, trud
  INPUT #1, qn
  INPUT #1, qp
  INPUT #1, pcnt
  FOR i = 0 TO 2
    INPUT #1, pSp(i)
    INPUT #1, pHp(i)
    INPUT #1, pMx(i)
    INPUT #1, pLv(i)
    INPUT #1, pXp(i)
  NEXT i
  FOR i = 0 TO dxm
    INPUT #1, dex(i)
  NEXT i
  FOR i = 0 TO tm
    INPUT #1, trd(i)
  NEXT i
  FOR i = 0 TO tm
    INPUT #1, skr(i)
  NEXT i
  INPUT #1, mcnt
  FOR i = 0 TO 9
    INPUT #1, msp(i)
    INPUT #1, mlv(i)
    INPUT #1, mxp(i)
    INPUT #1, mmx(i)
  NEXT i
  CLOSE #1
  Wczytaj = 1
END FUNCTION

SUB Poczatek
  LOCAL k$, s
  CLS
  TEXT 80,6,"POKE","CT",1,3,RGB(yellow),RGB(black)
  TEXT 4,40,"1 Nowa gra"
  TEXT 4,52,"2 Wczytaj gre"
  DO
    k$ = Klawisz$()
  LOOP UNTIL k$ = "1" OR k$ = "2"
  koniec = 0
  IF k$ = "2" THEN
    IF Wczytaj() = 1 THEN EXIT SUB
    Ekran "Brak zapisu", "Nowa gra"
  ENDIF
  CLS
  TEXT 4,4,"Poziom trudnosci:"
  TEXT 4,20,"1 Latwy"
  TEXT 4,30,"2 Normalny"
  TEXT 4,40,"3 Trudny"
  DO
    k$ = Klawisz$()
  LOOP UNTIL k$ >= "1" AND k$ <= "3"
  trud = VAL(k$) - 1
  CLS
  TEXT 4,4,"Wybierz potworka:"
  TEXT 4,20,"1 " + nm$(0)
  TEXT 4,30,"2 " + nm$(1)
  TEXT 4,40,"3 " + nm$(2)
  DO
    k$ = Klawisz$()
  LOOP UNTIL k$ >= "1" AND k$ <= "3"
  s = VAL(k$) - 1
  pSp(0) = s : pLv(0) = 3 : pMx(0) = 17 : pHp(0) = 17 : pXp(0) = 0
  pcnt = 1 : orbs = 5 : sk = 0 : pot = 1 : zl = 15 : kr = 0 : mcnt = 0 : dex(s) = 1
  qn = 0 : qp = 0
  px = 2 : py = 2 : mapa = 0
END SUB

SUB Kafel(x, y)
  LOCAL t$, c, r, g, b
  t$ = MID$(m$(mapa * 10 + y), x + 1, 1)
  IF mapa = 0 THEN
    c = RGB(150,110,60)
    IF t$ = "#" THEN c = RGB(0,90,0)
    IF t$ = "g" THEN c = RGB(60,230,60)
    IF t$ = "~" THEN c = RGB(0,80,255)
  ELSEIF mapa = 1 THEN
    c = RGB(70,60,50)
    IF t$ = "#" THEN c = RGB(100,100,100)
    IF t$ = "g" THEN c = RGB(150,80,200)
  ELSEIF mapa = 2 THEN
    c = RGB(90,40,30)
    IF t$ = "#" THEN c = RGB(50,25,25)
    IF t$ = "g" THEN c = RGB(120,160,0)
    IF t$ = "L" THEN c = RGB(255,40,0)
  ELSEIF mapa = 3 THEN
    c = RGB(180,210,230)
    IF t$ = "#" THEN c = RGB(100,140,180)
    IF t$ = "g" THEN c = RGB(240,250,255)
    IF t$ = "~" THEN c = RGB(0,80,200)
  ELSEIF mapa = 4 THEN
    c = RGB(60,50,70)
    IF t$ = "#" THEN c = RGB(30,30,40)
    IF t$ = "g" THEN c = RGB(110,0,150)
  ELSEIF mapa = 5 THEN
    c = RGB(220,220,255)
    IF t$ = "#" THEN c = RGB(150,150,200)
    IF t$ = "g" THEN c = RGB(255,215,100)
    IF t$ = "~" THEN c = RGB(20,20,90)
  ELSEIF mapa = 6 THEN
    c = RGB(90,80,40)
    IF t$ = "#" THEN c = RGB(30,70,30)
    IF t$ = "g" THEN c = RGB(130,170,60)
    IF t$ = "~" THEN c = RGB(40,90,70)
  ELSE
    c = RGB(200,160,80)
    IF t$ = "#" THEN c = RGB(150,100,40)
    IF t$ = "g" THEN c = RGB(150,170,60)
    IF t$ = "~" THEN c = RGB(0,150,200)
  ENDIF
  IF t$ = "H" THEN c = RGB(255,255,255)
  IF t$ = "S" THEN c = RGB(255,128,0)
  IF t$ = "N" THEN c = RGB(255,150,200)
  IF t$ = "K" THEN c = RGB(180,0,60)
  IF t$ = "A" THEN c = RGB(0,150,150)
  IF t$ = "T" AND trd(mapa) = 0 THEN c = RGB(255,0,255)
  IF t$ = "$" AND skr(mapa) = 0 THEN c = RGB(255,200,0)
  IF t$ = ">" OR t$ = "<" THEN c = RGB(0,255,255)
  IF noc = 1 THEN
    r = INT(c / 65536) MOD 256
    g = INT(c / 256) MOD 256
    b = c MOD 256
    c = RGB(INT(r * 0.55), INT(g * 0.55), INT(b * 0.75))
  ENDIF
  BOX x*8, y*8, 8, 8, 1, c, c
END SUB

SUB Gracz
  BOX px*8+1, py*8+1, 6, 6, 1, RGB(255,255,0), RGB(255,255,0)
END SUB

SUB RysujMape
  LOCAL x, y
  CLS
  FOR y = 0 TO 9
    FOR x = 0 TO 19
      Kafel x, y
    NEXT x
  NEXT y
  Gracz
END SUB

SUB Spawn(ch$, dx)
  LOCAL r, i
  FOR r = 0 TO 9
    i = INSTR(m$(mapa * 10 + r), ch$)
    IF i > 0 THEN
      px = i - 1 + dx
      py = r
    ENDIF
  NEXT r
END SUB

SUB Pasek(y, hp, mx)
  LOCAL h, w
  h = hp
  IF h < 0 THEN h = 0
  w = INT(100 * h / mx)
  BOX 0,y,104,6,1,RGB(white),RGB(black)
  IF w > 0 THEN BOX 2,y+1,w,4,1,RGB(0,255,0),RGB(0,255,0)
END SUB

SUB Stan(sp, el, ehp, emx, a)
  TEXT 0,0,nm$(sp) + " L" + STR$(el) + "      ","LT",1,1,sc(sp),RGB(black)
  TEXT 74,0,"K" + STR$(orbs) + "+" + STR$(sk) + " M" + STR$(pot) + " S" + STR$(pp) + " "
  Pasek 10, ehp, emx
  CIRCLE 151,14,7,1,1,sc(sp),sc(sp)
  TEXT 0,24,nm$(pSp(a)) + " L" + STR$(pLv(a)) + " " + STR$(pHp(a)) + "/" + STR$(pMx(a)) + "   ","LT",1,1,sc(pSp(a)),RGB(black)
  Pasek 34, pHp(a), pMx(a)
  CIRCLE 151,36,7,1,1,sc(pSp(a)),sc(pSp(a))
END SUB

SUB Lecz0
  LOCAL i
  FOR i = 0 TO pcnt - 1
    pHp(i) = pMx(i)
  NEXT i
END SUB

SUB Zlap(sp, el)
  dex(sp) = 1
  IF qn = 0 THEN qp = qp + 1
  IF pcnt < 3 THEN
    pSp(pcnt) = sp : pLv(pcnt) = el : pMx(pcnt) = 8 + el * 3
    pHp(pcnt) = pMx(pcnt) : pXp(pcnt) = 0
    pcnt = pcnt + 1
    Msg "Zlapany!"
  ELSEIF mcnt < 10 THEN
    msp(mcnt) = sp : mlv(mcnt) = el : mxp(mcnt) = 0 : mmx(mcnt) = 8 + el * 3
    mcnt = mcnt + 1
    Msg "Zlapany! Do magazynu"
  ELSE
    Msg "Magazyn pelny!"
  ENDIF
END SUB

SUB Nagroda(a)
  LOCAL s, ns
  zl = zl + 2 + gel
  pXp(a) = pXp(a) + 1
  IF pXp(a) >= pLv(a) THEN
    pLv(a) = pLv(a) + 1
    pMx(a) = pMx(a) + 3
    pHp(a) = pMx(a)
    pXp(a) = 0
    Msg "Awans! L" + STR$(pLv(a))
    s = pSp(a)
    IF ev(s) >= 0 AND pLv(a) >= evl(s) THEN
      ns = ev(s)
      Msg nm$(s) + " ewoluuje!"
      pSp(a) = ns
      dex(ns) = 1
      pMx(a) = pMx(a) + 5
      pHp(a) = pMx(a)
      Msg "Teraz: " + nm$(ns)
    ENDIF
  ENDIF
  IF RND < 0.3 THEN
    orbs = orbs + 1
    Msg "Znaleziona kula!"
  ENDIF
END SUB

SUB Wrog(a, trn)
  LOCAL bm
  bm = mapa
  IF bm > 5 THEN bm = 5
  gel = pLv(a) + INT(RND * 3) - 1 + bm
  IF gel < 1 THEN gel = 1
  IF mapa = 0 THEN gsp = INT(RND * 5)
  IF mapa = 1 THEN gsp = 3 + INT(RND * 5)
  IF mapa = 2 THEN gsp = 4 + INT(RND * 4)
  IF mapa = 3 THEN gsp = 7 + INT(RND * 3)
  IF mapa = 4 THEN gsp = 9 + INT(RND * 3)
  IF mapa = 5 THEN
    gsp = 5 + INT(RND * 7)
    IF RND < 0.1 THEN gsp = 19 + INT(RND * 2)
  ENDIF
  IF mapa = 6 THEN gsp = 21 + INT(RND * 4)
  IF mapa = 7 THEN gsp = 27 + INT(RND * 4)
  IF trn = 0 AND noc = 1 AND mapa <= 3 AND RND < 0.15 THEN gsp = 10 + INT(RND * 2)
  IF trn = 1 AND mapa >= 2 THEN gsp = 12 + INT(RND * (3 + bm))
  IF trn = 1 AND mapa = 6 THEN
    gsp = 12 + INT(RND * 7)
    IF RND < 0.5 THEN gsp = 25 + INT(RND * 2)
  ENDIF
  IF trn = 1 AND mapa = 7 THEN
    gsp = 12 + INT(RND * 7)
    IF RND < 0.5 THEN gsp = 31 + INT(RND * 2)
  ENDIF
  IF ar > 0 THEN
    gsp = 12 + INT(RND * 7)
    gel = pLv(a) + ar - 1 + INT(RND * 2)
    IF gel < 1 THEN gel = 1
  ENDIF
  gemx = 8 + gel * 3
  IF Ewol(gsp) = 1 THEN gemx = gemx + 5
  IF gsp = 19 OR gsp = 20 THEN gemx = gemx + 10
  gemx = INT(gemx * (0.9 + 0.1 * trud))
  gehp = gemx
END SUB

SUB Dodatek(a)
  LOCAL t
  t = ty(pSp(a))
  IF RND < 0.25 THEN
    IF t = 0 THEN
      gehp = gehp - 3
      Msg "Podpalenie! -3"
    ELSEIF t = 3 THEN
      gehp = gehp - 3
      Msg "Odlamek! -3"
    ELSEIF t = 6 THEN
      gehp = gehp - 4
      Msg "Cien tnie! -4"
    ELSEIF t = 7 THEN
      gehp = gehp - 3
      Msg "Trucizna! -3"
    ELSEIF t = 8 THEN
      gehp = gehp - 3
      Msg "Burza piaskowa! -3"
    ELSEIF t = 1 THEN
      pHp(a) = pHp(a) + 3
      IF pHp(a) > pMx(a) THEN pHp(a) = pMx(a)
      Msg "Odnowa! +3 HP"
    ELSEIF t = 2 THEN
      pHp(a) = pHp(a) + 4
      IF pHp(a) > pMx(a) THEN pHp(a) = pMx(a)
      Msg "Wysysanie! +4 HP"
    ELSEIF t = 4 THEN
      stn = 1
      Msg "Porazenie!"
    ELSEIF t = 5 THEN
      stn = 1
      Msg "Zamrozenie!"
    ENDIF
  ENDIF
END SUB

SUB Bitwa(trn)
  LOCAL a, k$, dmg, kon, tura, p, e, n, i, j, ei, ne, bon
  a = Aktywny()
  ei = 0
  ne = 1
  pp = 3
  stn = 0
  IF trn = 1 THEN
    ne = 2
    IF mapa >= 2 THEN ne = 3
    IF mapa >= 5 THEN ne = 4
    IF ar > 0 THEN ne = 1
  ENDIF
  Wrog a, trn
  kon = 0
  CLS
  IF trn = 1 THEN
    Msg "Trener: " + nm$(gsp) + "!"
  ELSEIF gsp = 19 OR gsp = 20 THEN
    Msg "LEGENDA: " + nm$(gsp) + "!"
  ELSE
    Msg "Dziki " + nm$(gsp) + "!"
  ENDIF
  DO WHILE kon = 0
    Stan gsp, gel, gehp, gemx, a
    TEXT 0,70,"1At 2Ku 3Uc 4Zm 5Mi 6Sp 7S"
    k$ = Klawisz$()
    tura = 0
    IF k$ = "1" THEN
      e = Efekt(ty(pSp(a)), ty(gsp))
      dmg = Obrazenia(pSp(a), pLv(a), gsp)
      gehp = gehp - dmg
      Msg nm$(pSp(a)) + " bije za " + STR$(dmg)
      IF e = 1 THEN Msg "Super skuteczne!"
      IF e = -1 THEN Msg "Slabe trafienie"
      Dodatek a
      tura = 1
    ELSEIF k$ = "2" OR k$ = "7" THEN
      IF trn = 1 THEN
        Msg "To cudzy potworek!"
      ELSEIF k$ = "2" AND orbs < 1 THEN
        Msg "Brak kul!"
      ELSEIF k$ = "7" AND sk < 1 THEN
        Msg "Brak super kul!"
      ELSE
        bon = 0
        IF k$ = "2" THEN
          orbs = orbs - 1
        ELSE
          sk = sk - 1
          bon = 25
        ENDIF
        tura = 1
        p = 85 - 70 * gehp / gemx + bon
        IF gsp = 19 OR gsp = 20 THEN p = p - 30
        IF RND * 100 < p THEN
          Zlap gsp, gel
          kon = 1
        ELSE
          Msg "Uciekl z kuli!"
        ENDIF
      ENDIF
    ELSEIF k$ = "3" THEN
      IF trn = 1 THEN
        Msg "Nie mozna uciec!"
      ELSEIF RND < 0.6 THEN
        Msg "Uciekles!"
        kon = 1
      ELSE
        Msg "Nie udalo sie!"
        tura = 1
      ENDIF
    ELSEIF k$ = "4" THEN
      n = a
      FOR i = 1 TO pcnt - 1
        j = (a + i) MOD pcnt
        IF pHp(j) > 0 AND n = a THEN n = j
      NEXT i
      IF n = a THEN
        Msg "Brak zmiennika!"
      ELSE
        a = n
        Msg "Naprzod " + nm$(pSp(a)) + "!"
        tura = 1
      ENDIF
    ELSEIF k$ = "5" THEN
      IF pot < 1 THEN
        Msg "Brak mikstur!"
      ELSEIF pHp(a) >= pMx(a) THEN
        Msg "Zdrowie pelne"
      ELSE
        pot = pot - 1
        pHp(a) = pHp(a) + 25 + pLv(a)
        IF pHp(a) > pMx(a) THEN pHp(a) = pMx(a)
        Msg "Wyleczono"
        tura = 1
      ENDIF
    ELSEIF k$ = "6" THEN
      IF pp < 1 THEN
        Msg "Brak punktow!"
      ELSE
        pp = pp - 1
        e = Efekt(ty(pSp(a)), ty(gsp))
        dmg = 2 * Obrazenia(pSp(a), pLv(a), gsp)
        gehp = gehp - dmg
        Msg mv$(ty(pSp(a))) + "! za " + STR$(dmg)
        IF e = 1 THEN Msg "Super skuteczne!"
        IF e = -1 THEN Msg "Slabe trafienie"
        Dodatek a
        tura = 1
      ENDIF
    ENDIF
    IF kon = 0 AND gehp <= 0 THEN
      Msg nm$(gsp) + " pokonany!"
      Nagroda a
      IF trn = 0 AND qn = 1 THEN qp = qp + 1
      IF trn = 1 AND ei < ne - 1 THEN
        ei = ei + 1
        Wrog a, trn
        tura = 0
        stn = 0
        Msg "Trener: " + nm$(gsp) + "!"
      ELSE
        kon = 1
        IF trn = 1 AND ar = 0 THEN
          trd(mapa) = 1
          zl = zl + 20 + 10 * mapa
          Msg "Wygrana z trenerem!"
        ENDIF
      ENDIF
    ENDIF
    IF kon = 0 AND tura = 1 THEN
      IF stn = 1 THEN
        stn = 0
        Msg nm$(gsp) + " traci ture"
      ELSE
        e = Efekt(ty(gsp), ty(pSp(a)))
        dmg = Obrazenia(gsp, gel, pSp(a))
        dmg = INT(dmg * (0.75 + 0.25 * trud))
        IF dmg < 1 THEN dmg = 1
        pHp(a) = pHp(a) - dmg
        Msg nm$(gsp) + " bije za " + STR$(dmg)
        IF e = 1 THEN Msg "Super skuteczne!"
        IF e = -1 THEN Msg "Slabe trafienie"
        IF pHp(a) <= 0 THEN
          pHp(a) = 0
          Msg nm$(pSp(a)) + " zemdlal!"
          a = Aktywny()
          IF a < 0 THEN
            Ekran "Przegrana!", "Tracisz pol zlota"
            Lecz0
            zl = INT(zl / 2)
            mapa = 0 : px = 2 : py = 2
            por = 1
            kon = 1
          ENDIF
        ENDIF
      ENDIF
    ENDIF
  LOOP
END SUB

SUB Magazyn
  LOCAL k$, mi, i, sl, t
  mi = 0
  DO
    CLS
    FOR i = 0 TO pcnt - 1
      TEXT 0,i*10,STR$(i + 1) + " " + nm$(pSp(i)) + " L" + STR$(pLv(i)),"LT",1,1,sc(pSp(i)),RGB(black)
    NEXT i
    TEXT 0,32,"Magazyn " + STR$(mcnt) + "/10"
    IF mcnt > 0 THEN
      TEXT 0,42,STR$(mi + 1) + "/" + STR$(mcnt) + " " + nm$(msp(mi)) + " L" + STR$(mlv(mi)) + "   ","LT",1,1,sc(msp(mi)),RGB(black)
    ELSE
      TEXT 0,42,"(pusty)"
    ENDIF
    TEXT 0,58,"AD lista 1-3 wymien"
    TEXT 0,68,"S odloz ost. X wyjdz"
    k$ = LCASE$(Klawisz$())
    IF k$ = "s" THEN
      IF pcnt > 1 AND mcnt < 10 THEN
        msp(mcnt) = pSp(pcnt - 1)
        mlv(mcnt) = pLv(pcnt - 1)
        mxp(mcnt) = pXp(pcnt - 1)
        mmx(mcnt) = pMx(pcnt - 1)
        mcnt = mcnt + 1
        pcnt = pcnt - 1
      ENDIF
    ENDIF
    IF mcnt > 0 THEN
      IF k$ = "a" THEN mi = mi - 1
      IF k$ = "d" THEN mi = mi + 1
      IF mi < 0 THEN mi = mcnt - 1
      IF mi > mcnt - 1 THEN mi = 0
      IF k$ >= "1" AND k$ <= "3" THEN
        sl = VAL(k$) - 1
        IF sl < pcnt THEN
          t = pSp(sl) : pSp(sl) = msp(mi) : msp(mi) = t
          t = pLv(sl) : pLv(sl) = mlv(mi) : mlv(mi) = t
          t = pXp(sl) : pXp(sl) = mxp(mi) : mxp(mi) = t
          t = pMx(sl) : pMx(sl) = mmx(mi) : mmx(mi) = t
          pHp(sl) = pMx(sl)
        ELSEIF sl = pcnt AND pcnt < 3 THEN
          pSp(pcnt) = msp(mi)
          pLv(pcnt) = mlv(mi)
          pXp(pcnt) = mxp(mi)
          pMx(pcnt) = mmx(mi)
          pHp(pcnt) = pMx(pcnt)
          pcnt = pcnt + 1
          FOR i = mi TO mcnt - 2
            msp(i) = msp(i + 1)
            mlv(i) = mlv(i + 1)
            mxp(i) = mxp(i + 1)
            mmx(i) = mmx(i + 1)
          NEXT i
          mcnt = mcnt - 1
          IF mi > mcnt - 1 THEN mi = 0
        ENDIF
      ENDIF
    ENDIF
  LOOP UNTIL k$ = "x"
END SUB

SUB Lecznica
  LOCAL k$
  Lecz0
  Zapisz
  CLS
  TEXT 80,15,"Lecznica","CM"
  TEXT 80,30,"Zdrowi! Gra zapisana","CM"
  TEXT 80,50,"1 Magazyn  2 Dalej","CM"
  DO
    k$ = Klawisz$()
  LOOP UNTIL k$ = "1" OR k$ = "2"
  IF k$ = "1" THEN
    Magazyn
    Zapisz
  ENDIF
END SUB

SUB Zadanie
  LOCAL zg, i, l1$, l2$, nag
  zg = 0
  IF qn = 0 AND qp >= 2 THEN zg = 1
  IF qn = 1 AND qp >= 6 THEN zg = 1
  IF qn = 2 AND trd(0) + trd(1) + trd(2) >= 2 THEN zg = 1
  IF qn = 3 AND MaxLv() >= 10 THEN zg = 1
  IF qn = 4 AND LiczDex() >= 8 THEN zg = 1
  IF qn = 5 AND trd(0) + trd(1) + trd(2) + trd(3) + trd(4) >= 4 THEN zg = 1
  IF qn = 6 AND MaxLv() >= 15 THEN zg = 1
  IF qn = 7 AND LiczLeg() >= 1 THEN zg = 1
  IF qn = 8 AND LiczAll() >= 16 THEN zg = 1
  IF qn = 9 AND LiczAll() >= 20 THEN zg = 1
  IF qn >= 10 THEN
    Ekran "Opiekun", "Dzieki za wszystko!"
  ELSEIF zg = 1 THEN
    nag = 30 + 20 * qn
    zl = zl + nag
    sk = sk + 1
    Ekran "Zadanie wykonane!", "+" + STR$(nag) + " zl +1 super kula"
    qn = qn + 1
    qp = 0
  ELSE
    IF qn = 0 THEN
      l1$ = "Zlap 2 potworki"
      l2$ = "Postep: " + STR$(qp) + "/2"
    ELSEIF qn = 1 THEN
      l1$ = "Wygraj 6 walk z dzikimi"
      l2$ = "Postep: " + STR$(qp) + "/6"
    ELSEIF qn = 2 THEN
      l1$ = "Pokonaj 2 trenerow"
      l2$ = "Postep: " + STR$(trd(0) + trd(1) + trd(2)) + "/2"
    ELSEIF qn = 3 THEN
      l1$ = "Potworek na poziom 10"
      l2$ = "Najwyzszy: L" + STR$(MaxLv())
    ELSEIF qn = 4 THEN
      l1$ = "Zlap 8 gatunkow"
      l2$ = "Postep: " + STR$(LiczDex()) + "/8"
    ELSEIF qn = 5 THEN
      l1$ = "Pokonaj 4 trenerow"
      l2$ = "Postep: " + STR$(trd(0) + trd(1) + trd(2) + trd(3) + trd(4)) + "/4"
    ELSEIF qn = 6 THEN
      l1$ = "Potworek na poziom 15"
      l2$ = "Najwyzszy: L" + STR$(MaxLv())
    ELSEIF qn = 7 THEN
      l1$ = "Zlap legendarnego"
      l2$ = "Legendy: " + STR$(LiczLeg()) + "/1"
    ELSEIF qn = 8 THEN
      l1$ = "Zlap 16 gatunkow"
      l2$ = "Postep: " + STR$(LiczAll()) + "/16"
    ELSE
      l1$ = "Zlap wszystkie 20"
      l2$ = "Postep: " + STR$(LiczAll()) + "/20"
    ENDIF
    CLS
    TEXT 80,12,"ZADANIE " + STR$(qn + 1) + "/10","CM"
    TEXT 80,32,l1$,"CM"
    TEXT 80,48,l2$,"CM"
    Czekaj
  ENDIF
END SUB

SUB Moneta
  LOCAL k$, r
  CLS
  TEXT 80,25,"Stawka 5 zl","CM"
  TEXT 80,45,"1 Orzel  2 Reszka","CM"
  DO
    k$ = Klawisz$()
  LOOP UNTIL k$ = "1" OR k$ = "2"
  zl = zl - 5
  r = VAL(k$)
  IF RND < 0.45 THEN
    zl = zl + 10
    IF r = 1 THEN
      Ekran "Wypadl orzel", "Wygrana! +5 zl"
    ELSE
      Ekran "Wypadla reszka", "Wygrana! +5 zl"
    ENDIF
  ELSE
    IF r = 1 THEN
      Ekran "Wypadla reszka", "Przegrana -5 zl"
    ELSE
      Ekran "Wypadl orzel", "Przegrana -5 zl"
    ENDIF
  ENDIF
END SUB

SUB Kostka
  LOCAL k$, r
  CLS
  TEXT 80,25,"Stawka 5 zl","CM"
  TEXT 80,45,"Wybierz liczbe 1-6","CM"
  DO
    k$ = Klawisz$()
  LOOP UNTIL k$ >= "1" AND k$ <= "6"
  zl = zl - 5
  r = INT(RND * 6) + 1
  IF r = VAL(k$) THEN
    zl = zl + 30
    Ekran "Wypadlo " + STR$(r), "Trafiles! +25 zl"
  ELSE
    Ekran "Wypadlo " + STR$(r), "Pudlo -5 zl"
  ENDIF
END SUB

SUB Kasyno
  LOCAL k$
  DO
    CLS
    TEXT 0,0,"KASYNO  Zl:" + STR$(zl) + "   "
    TEXT 0,14,"1 Moneta  stawka 5"
    TEXT 0,24,"  trafisz: +5 zl"
    TEXT 0,38,"2 Kostka  stawka 5"
    TEXT 0,48,"  trafisz: +25 zl"
    TEXT 0,62,"3 Wyjscie"
    k$ = Klawisz$()
    IF k$ = "1" OR k$ = "2" THEN
      IF zl < 5 THEN
        Msg "Za malo zlota!"
      ELSEIF k$ = "1" THEN
        Moneta
      ELSE
        Kostka
      ENDIF
    ENDIF
  LOOP UNTIL k$ = "3"
END SUB

SUB Arena
  LOCAL k$, r, ok
  CLS
  TEXT 80,12,"ARENA  5 rund","CM"
  TEXT 80,28,"Oplata 20 zl","CM"
  TEXT 80,48,"1 Wchodze  2 Nie","CM"
  DO
    k$ = Klawisz$()
  LOOP UNTIL k$ = "1" OR k$ = "2"
  IF k$ = "2" THEN EXIT SUB
  IF zl < 20 THEN
    Ekran "Za malo zlota!", "Potrzeba 20 zl"
    EXIT SUB
  ENDIF
  zl = zl - 20
  por = 0
  ok = 1
  FOR r = 1 TO 5
    IF ok = 1 THEN
      ar = r
      Ekran "Runda " + STR$(r) + "/5", "Do boju!"
      Bitwa 1
      IF por = 1 THEN
        ok = 0
      ELSE
        zl = zl + 15 * r
      ENDIF
    ENDIF
  NEXT r
  ar = 0
  IF ok = 1 THEN
    zl = zl + 100
    sk = sk + 3
    Ekran "MISTRZ ARENY!", "+100 zl +3 super kule"
  ELSE
    Ekran "Koniec turnieju", "Sprobuj ponownie"
  ENDIF
END SUB

SUB Wyjscie
  LOCAL k$
  CLS
  TEXT 80,12,"Wyjsc z gry?","CM"
  TEXT 80,32,"1 Zapisz i wyjdz","CM"
  TEXT 80,44,"2 Wyjdz bez zapisu","CM"
  TEXT 80,56,"3 Wroc do gry","CM"
  DO
    k$ = Klawisz$()
  LOOP UNTIL k$ >= "1" AND k$ <= "3"
  IF k$ = "1" THEN
    Zapisz
    koniec = 1
  ELSEIF k$ = "2" THEN
    koniec = 1
  ENDIF
END SUB

SUB Sklep
  LOCAL k$
  DO
    CLS
    TEXT 0,0,"SKLEP  Zl:" + STR$(zl) + "   "
    TEXT 0,10,"1 Kula         5zl"
    TEXT 0,20,"2 Mikstura     8zl"
    TEXT 0,30,"3 Super kula  15zl"
    TEXT 0,40,"4 Zapisz gre"
    TEXT 0,50,"5 Wyjdz z gry"
    TEXT 0,60,"6 Opusc sklep"
    TEXT 0,70,"K" + STR$(orbs) + " S" + STR$(sk) + " M" + STR$(pot)
    k$ = Klawisz$()
    IF k$ = "1" AND zl >= 5 THEN
      zl = zl - 5
      orbs = orbs + 1
    ENDIF
    IF k$ = "2" AND zl >= 8 THEN
      zl = zl - 8
      pot = pot + 1
    ENDIF
    IF k$ = "3" AND zl >= 15 THEN
      zl = zl - 15
      sk = sk + 1
    ENDIF
    IF k$ = "4" THEN
      Zapisz
      Msg "Zapisano gre"
    ENDIF
    IF k$ = "5" THEN Wyjscie
  LOOP UNTIL k$ = "6" OR koniec = 1
END SUB

SUB SzybkaMiks
  LOCAL i, d
  d = -1
  FOR i = pcnt - 1 TO 0 STEP -1
    IF pHp(i) < pMx(i) THEN d = i
  NEXT i
  IF pot < 1 THEN
    Msg "Brak mikstur!"
  ELSEIF d < 0 THEN
    Msg "Wszyscy zdrowi"
  ELSE
    pot = pot - 1
    pHp(d) = pHp(d) + 25 + pLv(d)
    IF pHp(d) > pMx(d) THEN pHp(d) = pMx(d)
    Msg nm$(pSp(d)) + " wyleczony"
  ENDIF
END SUB

SUB Stat
  LOCAL i, s, xx, yy, pora$, tr$
  CLS
  FOR i = 0 TO pcnt - 1
    TEXT 0,i*10,nm$(pSp(i)) + " L" + STR$(pLv(i)) + " " + STR$(pHp(i)) + "/" + STR$(pMx(i)),"LT",1,1,sc(pSp(i)),RGB(black)
  NEXT i
  TEXT 0,30,"K" + STR$(orbs) + " S" + STR$(sk) + " M" + STR$(pot) + " Zl:" + STR$(zl) + " D:" + STR$(LiczAll()) + "/20"
  FOR i = 0 TO 19
    s = i
    IF i >= 12 THEN s = i + 9
    IF i >= 16 THEN s = i + 11
    xx = (i MOD 4) * 40
    yy = 38 + INT(i / 4) * 8
    IF dex(s) = 1 THEN
      TEXT xx,yy,nm$(s),"LT",1,1,sc(s),RGB(black)
    ELSE
      TEXT xx,yy,"???"
    ENDIF
  NEXT i
  Czekaj
  IF noc = 1 THEN
    pora$ = "Noc"
  ELSE
    pora$ = "Dzien"
  ENDIF
  IF trud = 0 THEN tr$ = "Latwy"
  IF trud = 1 THEN tr$ = "Normalny"
  IF trud = 2 THEN tr$ = "Trudny"
  CLS
  TEXT 0,0,"Trenerzy: " + STR$(trd(0) + trd(1) + trd(2) + trd(3) + trd(4) + trd(5) + trd(6) + trd(7)) + "/8"
  TEXT 0,12,"Legendy: " + STR$(LiczLeg()) + "/2"
  TEXT 0,24,"Kroki: " + STR$(kr)
  TEXT 0,36,"Pora: " + pora$
  TEXT 0,48,"Trudnosc: " + tr$
  TEXT 0,66,"Klawisz..."
  Czekaj
  RysujMape
END SUB

SUB Gra
  LOCAL k$, nx, ny, t$, kw, nn, fin
  noc = INT(kr / 120) MOD 2
  fin = 0
  IF LiczDex() = 12 AND trd(5) = 1 THEN fin = 1
  RysujMape
  DO
    k$ = LCASE$(INKEY$)
    nx = px : ny = py
    IF k$ = "w" OR k$ = CHR$(128) THEN ny = py - 1
    IF k$ = "s" OR k$ = CHR$(129) THEN ny = py + 1
    IF k$ = "a" OR k$ = CHR$(130) THEN nx = px - 1
    IF k$ = "d" OR k$ = CHR$(131) THEN nx = px + 1
    IF k$ = "q" THEN koniec = 1
    IF k$ = "i" THEN Stat
    IF k$ = "p" THEN
      SzybkaMiks
      RysujMape
    ENDIF
    IF k$ = "z" THEN
      Zapisz
      Msg "Zapisano gre"
      RysujMape
    ENDIF
    IF nx <> px OR ny <> py THEN
      t$ = MID$(m$(mapa * 10 + ny), nx + 1, 1)
      IF t$ = ">" AND (mapa = 5 OR mapa = 6) AND trd(mapa) = 0 THEN
        Msg "Brama zamknieta!"
        RysujMape
      ELSEIF t$ <> "#" AND t$ <> "~" AND t$ <> "L" THEN
        Kafel px, py
        px = nx : py = ny
        kr = kr + 1
        Gracz
        IF t$ = ">" THEN
          mapa = mapa + 1
          Spawn "<", 1
          RysujMape
        ELSEIF t$ = "<" THEN
          mapa = mapa - 1
          Spawn ">", -1
          RysujMape
        ELSEIF t$ = "g" AND RND < 0.25 + 0.1 * noc THEN
          Bitwa 0
          RysujMape
        ELSEIF t$ = "H" THEN
          Lecznica
          RysujMape
        ELSEIF t$ = "S" THEN
          Sklep
          IF koniec = 0 THEN RysujMape
        ELSEIF t$ = "K" THEN
          Kasyno
          RysujMape
        ELSEIF t$ = "A" THEN
          Arena
          RysujMape
        ELSEIF t$ = "N" THEN
          Zadanie
          RysujMape
        ELSEIF t$ = "$" AND skr(mapa) = 0 THEN
          skr(mapa) = 1
          kw = 25 + 10 * mapa
          zl = zl + kw
          pot = pot + 1
          Ekran "Skrzynia!", "+" + STR$(kw) + " zl +1 mikstura"
          RysujMape
        ELSEIF t$ = "T" AND trd(mapa) = 0 THEN
          Ekran "Trener wyzywa!", "Walka!"
          Bitwa 1
          RysujMape
        ENDIF
        nn = INT(kr / 120) MOD 2
        IF nn <> noc AND koniec = 0 THEN
          noc = nn
          IF noc = 1 THEN
            Ekran "Zapada noc", "Wiecej cieni w trawie"
          ELSE
            Ekran "Wschodzi slonce", "Nowy dzien"
          ENDIF
          RysujMape
        ENDIF
        IF fin = 0 AND LiczDex() = 12 AND trd(5) = 1 THEN
          fin = 1
          Ekran "GRATULACJE!", "Mistrz! Graj dalej"
          RysujMape
        ENDIF
      ENDIF
    ENDIF
    PAUSE 40
  LOOP UNTIL koniec = 1
END SUB