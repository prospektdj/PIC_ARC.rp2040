' ASTEROIDS PICO v4.0 - Waveshare RP2040-LCD-0.96
' PicoMite MMBasic 7 / ST7735S 160x80
' Keys: A D W SPACE H P M X (USB terminal)
' Menu: W/S, ENTER, H=help. All graphics buffered.
OPTION BASE 0
CONST BG=RGB(0,0,0)
CONST WHITE=RGB(255,255,255)
CONST CYAN=RGB(0,255,255)
CONST GREY=RGB(150,150,150)
CONST YELLOW=RGB(255,255,0)
CONST GREEN=RGB(0,255,0)
CONST RED=RGB(255,40,40)
CONST ORANGE=RGB(255,130,20)
CONST PURPLE=RGB(220,80,255)
CONST MAXR=11
CONST MAXB=4
CONST MAXP=7
CONST GOLD=RGB(255,190,35)
DIM ax(MAXR),ay(MAXR),avx(MAXR),avy(MAXR),asz(MAXR)
DIM bx(MAXB),by(MAXB),bvx(MAXB),bvy(MAXB),bt(MAXB)
DIM ex(MAXP),ey(MAXP),evx(MAXP),evy(MAXP),et(MAXP)
DIM sx(9),sy(9)
DIM px,py,vx,vy,ang,score,best,lives,level
DIM mode,difficulty,menuPick,shield,reload,remain
DIM ufoX,ufoY,ufoVX,ufoWait,ufoLive,ufoShot
DIM ux,uy,uvx,uvy,ut
DIM i,j,k,dx,dy,rr,stamp,elapsed,key$,fr
DIM bonusX,bonusY,bonusType,bonusT,rapidT,warpWait,rockHits
RANDOMIZE TIMER
FOR i=0 TO 9
 sx(i)=INT(RND*160):sy(i)=12+INT(RND*68)
NEXT i
FRAMEBUFFER CREATE
FRAMEBUFFER WRITE F
mode=0:difficulty=2:best=0
DO
 SELECT CASE mode
  CASE 0: MainMenu
  CASE 1: GameLoop
  CASE 2: GameOverScreen
  CASE 4: HelpScreen
 END SELECT
LOOP UNTIL mode=3
FRAMEBUFFER WRITE N
FRAMEBUFFER CLOSE
CLS BG
PRINT "Asteroids Pico v4.0 - koniec."
END

SUB MainMenu
 LOCAL pick,k$,d$
 pick=1
 DO WHILE mode=0
  CLS BG
  TEXT 18,2,"ASTEROIDS PICO",,,,CYAN
  LINE 7,16,153,16,1,GREY
  IF pick=1 THEN
   TEXT 22,20,"> START",,,,GREEN
  ELSE
   TEXT 22,20,"  START",,,,WHITE
  ENDIF
  IF difficulty=1 THEN d$="LATWY"
  IF difficulty=2 THEN d$="NORMAL"
  IF difficulty=3 THEN d$="TRUDNY"
  IF pick=2 THEN
   TEXT 22,33,"> TRYB: "+d$,,,,YELLOW
  ELSE
   TEXT 22,33,"  TRYB: "+d$,,,,WHITE
  ENDIF
  IF pick=3 THEN
   TEXT 22,46,"> POMOC",,,,GREEN
  ELSE
   TEXT 22,46,"  POMOC",,,,WHITE
  ENDIF
  IF pick=4 THEN
   TEXT 22,59,"> WYJSCIE",,,,RED
  ELSE
   TEXT 22,59,"  WYJSCIE",,,,WHITE
  ENDIF
  FRAMEBUFFER COPY F,N
  DO
   PAUSE 35
   k$=UCASE$(INKEY$)
  LOOP UNTIL k$<>"" OR mode<>0
  SELECT CASE k$
   CASE "W":pick=pick-1:IF pick<1 THEN pick=4
   CASE "S":pick=pick+1:IF pick>4 THEN pick=1
   CASE "X":mode=3
   CASE "H":mode=4
   CASE CHR$(13)," "
    SELECT CASE pick
     CASE 1:NewGame:mode=1
     CASE 2:difficulty=difficulty+1:IF difficulty>3 THEN difficulty=1
     CASE 3:mode=4
     CASE 4:mode=3
    END SELECT
  END SELECT
 LOOP
END SUB

SUB HelpScreen
 LOCAL k$
 CLS BG
 TEXT 13,2,"STEROWANIE",,,,CYAN
 LINE 3,15,156,15,1,GREY
 TEXT 3,19,"A/D: OBROT W: GAZ",,,,WHITE
 TEXT 3,30,"SPACJA: STRZAL",,,,YELLOW
 TEXT 3,41,"P: PAUZA  M: MENU",,,,WHITE
 TEXT 3,52,"X: WYJSCIE",,,,RED
 TEXT 3,67,"ENTER: POWROT",,,,GREEN
 FRAMEBUFFER COPY F,N
 DO
  PAUSE 45
  k$=UCASE$(INKEY$)
 LOOP UNTIL k$=CHR$(13) OR k$="M" OR k$="X"
 IF k$="X" THEN mode=3 ELSE mode=0
END SUB

SUB NewGame
 LOCAL a
 score=0:lives=4-difficulty+1:level=1
 px=80:py=45:vx=0:vy=0:ang=-1.570796327
 shield=45:reload=0:fr=0
 bonusT=0:rapidT=0:warpWait=0:rockHits=0
 FOR a=0 TO MAXB:bt(a)=0:NEXT a
 FOR a=0 TO MAXP:et(a)=0:NEXT a
 ufoLive=0:ut=0:ufoWait=250
 SpawnWave
END SUB

SUB SpawnWave
 LOCAL a,n
 FOR a=0 TO MAXR:asz(a)=0:NEXT a
 n=2+level+difficulty
 IF n>5 THEN n=5
 FOR a=0 TO n-1
  asz(a)=3
  PlaceRock a
 NEXT a
 shield=35
 ufoWait=220
END SUB

SUB PlaceRock a
 ax(a)=INT(RND*160):ay(a)=15+INT(RND*60)
 IF ABS(ax(a)-px)<35 AND ABS(ay(a)-py)<25 THEN
  ax(a)=ax(a)+75
  IF ax(a)>159 THEN ax(a)=ax(a)-160
 ENDIF
 avx(a)=(RND-0.5)*(0.7+level*0.12+difficulty*0.16)
 avy(a)=(RND-0.5)*(0.7+level*0.12+difficulty*0.16)
END SUB

SUB GameLoop
 LOCAL k$,a,b,rad
 DO WHILE mode=1
  stamp=TIMER
  k$=UCASE$(INKEY$)
  SELECT CASE k$
   CASE "A":ang=ang-0.25
   CASE "D":ang=ang+0.25
   CASE "W":vx=vx+COS(ang)*0.32:vy=vy+SIN(ang)*0.32
   CASE " ":Shoot
   CASE "H":WarpShip
   CASE "P":PauseGame:IF mode<>1 THEN EXIT SUB
   CASE "M":mode=0:EXIT SUB
   CASE "X":mode=3:EXIT SUB
  END SELECT
  fr=fr+1
  IF rapidT>0 THEN rapidT=rapidT-1
  IF warpWait>0 THEN warpWait=warpWait-1
  IF reload>0 THEN reload=reload-1
  IF shield>0 THEN shield=shield-1
  vx=vx*0.985:vy=vy*0.985
  IF vx>2.4 THEN vx=2.4
  IF vx< -2.4 THEN vx=-2.4
  IF vy>2.4 THEN vy=2.4
  IF vy< -2.4 THEN vy=-2.4
  px=px+vx:py=py+vy
  WrapX px:WrapY py
  FOR a=0 TO MAXB
   IF bt(a)>0 THEN
    bx(a)=bx(a)+bvx(a):by(a)=by(a)+bvy(a)
    bt(a)=bt(a)-1
    IF bx(a)<1 OR bx(a)>158 OR by(a)<12 OR by(a)>78 THEN bt(a)=0
   ENDIF
  NEXT a
  FOR a=0 TO MAXP
   IF et(a)>0 THEN
    ex(a)=ex(a)+evx(a):ey(a)=ey(a)+evy(a)
    et(a)=et(a)-1
   ENDIF
  NEXT a
  remain=0
  FOR a=0 TO MAXR
   IF asz(a)>0 THEN
    ax(a)=ax(a)+avx(a):ay(a)=ay(a)+avy(a)
    WrapX ax(a):WrapY ay(a)
    rad=asz(a)*2+1
    FOR b=0 TO MAXB
     IF asz(a)>0 AND bt(b)>0 THEN
      dx=bx(b)-ax(a):dy=by(b)-ay(a)
      IF dx*dx+dy*dy<rad*rad THEN
       bt(b)=0:score=score+40-10*asz(a)
       IF score>best THEN best=score
       Explode ax(a),ay(a),2
       rockHits=rockHits+1
       IF rockHits MOD 5=0 THEN SpawnBonus ax(a),ay(a)
       SplitRock a
      ENDIF
     ENDIF
    NEXT b
    IF asz(a)>0 AND shield=0 THEN
     dx=px-ax(a):dy=py-ay(a)
     IF dx*dx+dy*dy<(rad+3)*(rad+3) THEN HitShip
    ENDIF
    IF asz(a)>0 THEN remain=remain+1
   ENDIF
  NEXT a
  IF mode<>1 THEN EXIT SUB
  UpdateUFO
  IF mode<>1 THEN EXIT SUB
  UpdateBonus
  IF remain=0 AND ufoLive=0 THEN
   level=level+1
   SpawnWave
  ENDIF
  RenderGame
  elapsed=TIMER-stamp
  IF elapsed>=0 AND elapsed<85 THEN PAUSE 85-elapsed
 LOOP
END SUB

SUB SplitRock a
 LOCAL sz,b,c
 sz=asz(a)
 IF sz<=1 THEN
  asz(a)=0
  EXIT SUB
 ENDIF
 asz(a)=sz-1
 avx(a)=avx(a)-0.45:avy(a)=avy(a)+0.35
 FOR b=0 TO MAXR
  IF asz(b)=0 THEN
   asz(b)=sz-1:ax(b)=ax(a):ay(b)=ay(a)
   avx(b)=-avx(a)+0.22:avy(b)=-avy(a)-0.22
   EXIT SUB
  ENDIF
 NEXT b
END SUB

SUB Explode x,y,count
 LOCAL n,p
 FOR n=1 TO count
  FOR p=0 TO MAXP
   IF et(p)=0 THEN
    ex(p)=x:ey(p)=y
    evx(p)=(RND-0.5)*3:evy(p)=(RND-0.5)*3
    et(p)=6+INT(RND*8)
    EXIT FOR
   ENDIF
  NEXT p
 NEXT n
END SUB

SUB HitShip
 lives=lives-1
 Explode px,py,4
 px=80:py=45:vx=0:vy=0:shield=55
 IF lives<=0 THEN mode=2
END SUB

SUB UpdateUFO
 LOCAL a,dx1,dy1
 IF ufoLive=0 THEN
  ufoWait=ufoWait-1
  IF ufoWait<=0 AND level>=2 THEN
   ufoLive=1:ufoX=0:ufoY=23+INT(RND*40)
   ufoVX=0.65+difficulty*0.17:ufoShot=45
  ENDIF
 ELSE
  ufoX=ufoX+ufoVX
  IF ufoX>165 THEN
   ufoLive=0:ufoWait=180
  ELSE
   FOR a=0 TO MAXB
    IF bt(a)>0 THEN
     dx1=bx(a)-ufoX:dy1=by(a)-ufoY
     IF dx1*dx1+dy1*dy1<36 THEN
      bt(a)=0:ufoLive=0:ufoWait=180
      score=score+100:IF score>best THEN best=score
      Explode ufoX,ufoY,4
      EXIT FOR
     ENDIF
    ENDIF
   NEXT a
   IF ufoLive=1 THEN
    ufoShot=ufoShot-1
    IF ufoShot<=0 AND ut=0 THEN
     ut=65:ux=ufoX:uy=ufoY
     dx1=px-ufoX:dy1=py-ufoY
     IF ABS(dx1)+ABS(dy1)<1 THEN dx1=1
     uvx=dx1/(ABS(dx1)+ABS(dy1))*1.5
     uvy=dy1/(ABS(dx1)+ABS(dy1))*1.5
     ufoShot=65
    ENDIF
   ENDIF
  ENDIF
 ENDIF
 IF ut>0 THEN
  ut=ut-1:ux=ux+uvx:uy=uy+uvy
  IF ux<0 OR ux>159 OR uy<12 OR uy>79 THEN ut=0
  IF ut>0 AND shield=0 THEN
   dx1=ux-px:dy1=uy-py
   IF dx1*dx1+dy1*dy1<20 THEN
    ut=0:HitShip
   ENDIF
  ENDIF
 ENDIF
END SUB

SUB RenderGame
 LOCAL a,r,xx,yy
 ' All graphics go only to RAM framebuffer F.
 ' Clip primitives so none reach beyond physical LCD edges.
 FRAMEBUFFER WRITE F
 CLS BG
 FOR a=0 TO MAXR
  IF asz(a)>0 THEN
   r=asz(a)*2+1
   xx=INT(ax(a)):yy=INT(ay(a))
   IF xx>=r AND xx<=159-r AND yy>=12+r AND yy<=79-r THEN
    CIRCLE xx,yy,r,1,1,GREY
   ENDIF
  ENDIF
 NEXT a
 FOR a=0 TO MAXB
  IF bt(a)>0 THEN
   xx=INT(bx(a)):yy=INT(by(a))
   IF xx>=0 AND xx<=159 AND yy>=12 AND yy<=79 THEN PIXEL xx,yy,YELLOW
  ENDIF
 NEXT a
 FOR a=0 TO MAXP
  IF et(a)>0 THEN
   xx=INT(ex(a)):yy=INT(ey(a))
   IF xx>=0 AND xx<=159 AND yy>=12 AND yy<=79 THEN PIXEL xx,yy,ORANGE
  ENDIF
 NEXT a
 IF ufoLive=1 THEN
  xx=INT(ufoX):yy=INT(ufoY)
  IF xx>=6 AND xx<=153 AND yy>=15 AND yy<=76 THEN
   LINE xx-5,yy,xx+5,yy,1,PURPLE
   LINE xx-3,yy-2,xx+3,yy-2,1,PURPLE
  ENDIF
 ENDIF
 IF ut>0 THEN
  xx=INT(ux):yy=INT(uy)
  IF xx>=1 AND xx<=158 AND yy>=13 AND yy<=78 THEN CIRCLE xx,yy,1,1,1,RED
 ENDIF
 IF bonusT>0 THEN
  xx=INT(bonusX):yy=INT(bonusY)
  IF xx>=5 AND xx<=154 AND yy>=17 AND yy<=74 THEN
   CIRCLE xx,yy,4,1,1,GOLD
   LINE xx-2,yy,xx+2,yy,1,GOLD
   LINE xx,yy-2,xx,yy+2,1,GOLD
  ENDIF
 ENDIF
 IF shield MOD 4<2 THEN DrawShip
 LINE 0,10,159,10,1,GREY
 TEXT 1,1,"S:"+STR$(score),,,,WHITE
 TEXT 72,1,"L:"+STR$(lives),,,,GREEN
 TEXT 113,1,"LV:"+STR$(level),,,,YELLOW
 IF rapidT>0 THEN TEXT 145,1,"R",,,,GOLD
 ' Synchronous copy: never start another copy before finishing.
 FRAMEBUFFER COPY F,N
END SUB

SUB DrawShip
 LOCAL x1,y1,x2,y2,x3,y3
 x1=INT(px+COS(ang)*6):y1=INT(py+SIN(ang)*6)
 x2=INT(px+COS(ang+2.45)*5):y2=INT(py+SIN(ang+2.45)*5)
 x3=INT(px+COS(ang-2.45)*5):y3=INT(py+SIN(ang-2.45)*5)
 IF x1<0 OR x1>159 OR y1<12 OR y1>79 THEN EXIT SUB
 IF x2<0 OR x2>159 OR y2<12 OR y2>79 THEN EXIT SUB
 IF x3<0 OR x3>159 OR y3<12 OR y3>79 THEN EXIT SUB
 TRIANGLE x1,y1,x2,y2,x3,y3,CYAN
END SUB

SUB Shoot
 LOCAL a
 IF reload>0 THEN EXIT SUB
 FOR a=0 TO MAXB
  IF bt(a)=0 THEN
   bx(a)=px+COS(ang)*6:by(a)=py+SIN(ang)*6
   bvx(a)=COS(ang)*3.2+vx:bvy(a)=SIN(ang)*3.2+vy
   bt(a)=24
   IF rapidT>0 THEN reload=1 ELSE reload=3
   EXIT SUB
  ENDIF
 NEXT a
END SUB

SUB WrapX x
 IF x<0 THEN x=x+160
 IF x>=160 THEN x=x-160
END SUB

SUB WrapY y
 IF y<12 THEN y=y+68
 IF y>=80 THEN y=y-68
END SUB

SUB SpawnBonus x,y
 ' One timed pickup at a time; stay inside safe drawing area.
 IF bonusT>0 THEN EXIT SUB
 bonusX=x:bonusY=y
 IF bonusX<6 THEN bonusX=6
 IF bonusX>153 THEN bonusX=153
 IF bonusY<18 THEN bonusY=18
 IF bonusY>73 THEN bonusY=73
 bonusType=1+INT(RND*3)
 bonusT=150
END SUB

SUB UpdateBonus
 LOCAL ddx,ddy
 IF bonusT<=0 THEN EXIT SUB
 bonusT=bonusT-1
 ddx=px-bonusX:ddy=py-bonusY
 IF ddx*ddx+ddy*ddy<90 THEN
  SELECT CASE bonusType
   CASE 1
    shield=150
   CASE 2
    rapidT=190
   CASE 3
    IF lives<5 THEN lives=lives+1
  END SELECT
  score=score+25
  IF score>best THEN best=score
  Explode bonusX,bonusY,3
  bonusT=0
 ENDIF
END SUB

SUB WarpShip
 ' Hyperspace escape, available once per 90 simulation frames.
 IF warpWait>0 THEN EXIT SUB
 px=12+INT(RND*136)
 py=20+INT(RND*49)
 vx=0:vy=0
 shield=35
 warpWait=90
 Explode px,py,3
END SUB

SUB PauseGame
 LOCAL k$
 CLS BG
 TEXT 50,14,"PAUZA",,,,YELLOW
 TEXT 7,34,"P: WZNOW",,,,WHITE
 TEXT 7,49,"M: MENU  X: EXIT",,,,WHITE
 FRAMEBUFFER COPY F,N
 DO
  PAUSE 40
  k$=UCASE$(INKEY$)
  IF k$="M" THEN mode=0:EXIT SUB
  IF k$="X" THEN mode=3:EXIT SUB
 LOOP UNTIL k$="P"
END SUB

SUB GameOverScreen
 LOCAL k$
 CLS BG
 TEXT 35,7,"GAME OVER",,,,RED
 TEXT 13,27,"PUNKTY: "+STR$(score),,,,YELLOW
 TEXT 13,41,"REKORD: "+STR$(best),,,,GREEN
 TEXT 3,67,"ENTER:MENU X:EXIT",,,,WHITE
 FRAMEBUFFER COPY F,N
 DO WHILE mode=2
  PAUSE 50
  k$=UCASE$(INKEY$)
  IF k$=CHR$(13) OR k$="M" THEN mode=0:EXIT SUB
  IF k$="X" THEN mode=3:EXIT SUB
 LOOP
END SUB
