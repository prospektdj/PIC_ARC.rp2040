' ASTEROIDS PICO v2.0 - buffered LCD edition
' PicoMite RP2040 / ST7735S 160x80
' USB terminal: A D W SPACE P M X
' Requires firmware supporting FRAMEBUFFER CREATE
OPTION BASE 0
CONST BG=RGB(0,0,0)
CONST TXT=RGB(255,255,255)
CONST SHIP=RGB(0,255,255)
CONST ROCK=RGB(170,170,170)
CONST SHOT=RGB(255,255,0)
CONST GOOD=RGB(0,255,0)
CONST BAD=RGB(255,0,0)
DIM ax(8),ay(8),avx(8),avy(8),ar(8),alive(8)
DIM bx(4),by(4),bvx(4),bvy(4),bt(4)
DIM sx(9),sy(9)
DIM px,py,vx,vy,ang,score,best,lives,level
DIM mode,i,j,n,shield,reload,remain,stamp
DIM dx,dy,z,key$
RANDOMIZE TIMER
FOR i=0 TO 9
 sx(i)=INT(RND*160):sy(i)=12+INT(RND*68)
NEXT i
' Draw offscreen and copy completed frames to screen
FRAMEBUFFER CREATE
FRAMEBUFFER WRITE F
mode=0
DO
 SELECT CASE mode
  CASE 0: MenuScreen
  CASE 1: PlayGame
  CASE 2: EndScreen
 END SELECT
LOOP UNTIL mode=3
FRAMEBUFFER WRITE N
FRAMEBUFFER CLOSE
CLS BG
PRINT "Asteroids zakonczone."
END

SUB MenuScreen
 LOCAL pick,k$
 pick=1
 DrawMenu pick
 DO WHILE mode=0
  PAUSE 45
  k$=UCASE$(INKEY$)
  IF k$="W" OR k$="S" THEN
   pick=3-pick
   DrawMenu pick
  ENDIF
  IF k$="X" THEN mode=3:EXIT SUB
  IF k$=CHR$(13) OR k$=" " THEN
   IF pick=1 THEN
    NewGame
    mode=1
   ELSE
    mode=3
   ENDIF
   EXIT SUB
  ENDIF
 LOOP
END SUB

SUB DrawMenu pick
 CLS BG
 TEXT 18,5,"ASTEROIDS PICO",,,,SHIP
 LINE 10,20,150,20,1,ROCK
 IF pick=1 THEN
  TEXT 29,29,"> GRAJ <",,,,GOOD
  TEXT 29,44,"  WYJSCIE",,,,TXT
 ELSE
  TEXT 29,29,"  GRAJ",,,,TXT
  TEXT 29,44,"> WYJSCIE <",,,,BAD
 ENDIF
 TEXT 4,69,"W/S ENTER   X:EXIT",,,,ROCK
 FRAMEBUFFER COPY F,N
END SUB

SUB NewGame
 LOCAL a
 score=0:lives=3:level=1
 px=80:py=44:vx=0:vy=0:ang=-1.570796327
 shield=40:reload=0
 FOR a=0 TO 4:bt(a)=0:NEXT a
 CreateRocks
END SUB

SUB CreateRocks
 LOCAL a,maxrock
 FOR a=0 TO 8:alive(a)=0:NEXT a
 maxrock=3+MIN(level,4)
 FOR a=0 TO maxrock
  alive(a)=1
  ar(a)=4+INT(RND*3)
  ax(a)=INT(RND*160):ay(a)=13+INT(RND*65)
  IF ABS(ax(a)-px)<20 THEN ax(a)=ax(a)+60
  IF ax(a)>=160 THEN ax(a)=ax(a)-160
  avx(a)=(RND-0.5)*(0.8+level*0.08)
  avy(a)=(RND-0.5)*(0.8+level*0.08)
 NEXT a
END SUB

SUB PlayGame
 LOCAL k$,a,b,elapsed
 DO WHILE mode=1
  stamp=TIMER
  k$=UCASE$(INKEY$)
  SELECT CASE k$
   CASE "A":ang=ang-0.24
   CASE "D":ang=ang+0.24
   CASE "W"
    vx=vx+COS(ang)*0.30
    vy=vy+SIN(ang)*0.30
   CASE " ":Shoot
   CASE "P"
    PauseScreen
    IF mode<>1 THEN EXIT SUB
   CASE "M":mode=0:EXIT SUB
   CASE "X":mode=3:EXIT SUB
  END SELECT
  vx=vx*0.985:vy=vy*0.985
  IF vx>2 THEN vx=2
  IF vx< -2 THEN vx=-2
  IF vy>2 THEN vy=2
  IF vy< -2 THEN vy=-2
  px=px+vx:py=py+vy
  WrapX px
  WrapY py
  IF shield>0 THEN shield=shield-1
  IF reload>0 THEN reload=reload-1
  FOR a=0 TO 4
   IF bt(a)>0 THEN
    bx(a)=bx(a)+bvx(a)
    by(a)=by(a)+bvy(a)
    bt(a)=bt(a)-1
    IF bx(a)<1 OR bx(a)>158 OR by(a)<12 OR by(a)>78 THEN bt(a)=0
   ENDIF
  NEXT a
  remain=0
  FOR a=0 TO 8
   IF alive(a)=1 THEN
    ax(a)=ax(a)+avx(a):ay(a)=ay(a)+avy(a)
    WrapX ax(a)
    WrapY ay(a)
    FOR b=0 TO 4
     IF alive(a)=1 AND bt(b)>0 THEN
      dx=bx(b)-ax(a):dy=by(b)-ay(a)
      IF dx*dx+dy*dy<ar(a)*ar(a) THEN
       alive(a)=0:bt(b)=0
       score=score+10*level
       IF score>best THEN best=score
      ENDIF
     ENDIF
    NEXT b
    IF alive(a)=1 AND shield=0 THEN
     dx=px-ax(a):dy=py-ay(a)
     IF dx*dx+dy*dy<(ar(a)+4)*(ar(a)+4) THEN
      lives=lives-1
      px=80:py=44:vx=0:vy=0:shield=40
      IF lives<=0 THEN mode=2
     ENDIF
    ENDIF
    IF alive(a)=1 THEN remain=remain+1
   ENDIF
  NEXT a
  IF mode<>1 THEN EXIT SUB
  IF remain=0 THEN
   level=level+1:shield=30
   CreateRocks
  ENDIF
  DrawFrame
  elapsed=TIMER-stamp
  IF elapsed>=0 AND elapsed<55 THEN PAUSE 55-elapsed
 LOOP
END SUB

SUB DrawFrame
 LOCAL a
 CLS BG
 ' minimal background; stars only 10 pixels
 FOR a=0 TO 9
  PIXEL sx(a),sy(a),ROCK
 NEXT a
 FOR a=0 TO 8
  IF alive(a)=1 THEN
   CIRCLE ax(a),ay(a),ar(a),1,1,ROCK
  ENDIF
 NEXT a
 FOR a=0 TO 4
  IF bt(a)>0 THEN PIXEL bx(a),by(a),SHOT
 NEXT a
 IF shield MOD 4<2 THEN DrawShip
 LINE 0,10,159,10,1,ROCK
 TEXT 1,1,"S:"+STR$(score),,,,TXT
 TEXT 69,1,"L:"+STR$(lives),,,,GOOD
 TEXT 115,1,"LV:"+STR$(level),,,,SHOT
 FRAMEBUFFER COPY F,N
END SUB

SUB DrawShip
 LOCAL x1,y1,x2,y2,x3,y3
 x1=px+COS(ang)*6:y1=py+SIN(ang)*6
 x2=px+COS(ang+2.45)*5:y2=py+SIN(ang+2.45)*5
 x3=px+COS(ang-2.45)*5:y3=py+SIN(ang-2.45)*5
 TRIANGLE x1,y1,x2,y2,x3,y3,SHIP
END SUB

SUB Shoot
 LOCAL a
 IF reload>0 THEN EXIT SUB
 FOR a=0 TO 4
  IF bt(a)=0 THEN
   bx(a)=px+COS(ang)*6:by(a)=py+SIN(ang)*6
   bvx(a)=COS(ang)*3+vx:bvy(a)=SIN(ang)*3+vy
   bt(a)=24:reload=3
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

SUB PauseScreen
 LOCAL k$
 CLS BG
 TEXT 48,16,"PAUZA",,,,SHOT
 TEXT 8,38,"P: GRAJ",,,,TXT
 TEXT 8,53,"M: MENU X: EXIT",,,,TXT
 FRAMEBUFFER COPY F,N
 DO
  PAUSE 50
  k$=UCASE$(INKEY$)
  IF k$="M" THEN mode=0:EXIT SUB
  IF k$="X" THEN mode=3:EXIT SUB
 LOOP UNTIL k$="P"
END SUB

SUB EndScreen
 LOCAL k$
 CLS BG
 TEXT 30,8,"GAME OVER",,,,BAD
 TEXT 15,29,"WYNIK:"+STR$(score),,,,SHOT
 TEXT 15,43,"BEST:"+STR$(best),,,,GOOD
 TEXT 3,68,"ENTER:MENU X:EXIT",,,,TXT
 FRAMEBUFFER COPY F,N
 DO WHILE mode=2
  PAUSE 60
  k$=UCASE$(INKEY$)
  IF k$=CHR$(13) OR k$="M" THEN mode=0:EXIT SUB
  IF k$="X" THEN mode=3:EXIT SUB
 LOOP
END SUB
