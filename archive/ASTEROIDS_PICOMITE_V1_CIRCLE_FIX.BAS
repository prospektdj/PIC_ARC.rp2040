' ASTEROIDS PICO v1.0 - MMBasic / ST7735S 160x80
' Sterowanie przez terminal USB: A D W SPACE P M X
OPTION BASE 0
DIM ax(9), ay(9), avx(9), avy(9), ar(9), alive(9)
DIM bx(5), by(5), bvx(5), bvy(5), blife(5)
DIM sx(19), sy(19)
DIM px, py, vx, vy, ang, score, best, lives, level
DIM mode, i, j, k, n, remain, shield, reload, frame
DIM dx, dy, tx, ty, ux, uy, c, r, tick, key$
CONST PI2 = 6.283185307
CONST CYAN1 = RGB(80,220,255)
CONST WHITE1 = RGB(240,240,240)
CONST GRAY1 = RGB(110,130,160)
CONST GOLD1 = RGB(255,200,60)
CONST RED1 = RGB(255,70,70)
CONST GREEN1 = RGB(90,255,120)
RANDOMIZE TIMER
FOR i=0 TO 19
 sx(i)=INT(RND*160)
 sy(i)=INT(RND*80)
NEXT i
best=0
mode=0
DO
 SELECT CASE mode
 CASE 0
   MainMenu
 CASE 1
   PlayGame
 CASE 2
   GameOverScreen
 END SELECT
LOOP UNTIL mode=3
CLS RGB(BLACK)
PRINT "Asteroids zakonczone."
END

SUB MainMenu
 LOCAL opt, waitkey$
 opt=1
 DO
  CLS RGB(2,5,18)
  DrawStars
  TEXT 20,5,"ASTEROIDS PICO",,,,CYAN1
  LINE 15,19,145,19,1,GRAY1
  IF opt=1 THEN
    TEXT 28,29,"> START <",,,,GREEN1
    TEXT 28,44,"  WYJSCIE",,,,WHITE1
  ELSE
    TEXT 28,29,"  START",,,,WHITE1
    TEXT 28,44,"> WYJSCIE <",,,,RED1
  ENDIF
  TEXT 6,69,"W/S wybor  ENTER",,,,GRAY1
  PAUSE 90
  waitkey$=UCASE$(INKEY$)
  IF waitkey$="W" OR waitkey$="S" THEN opt=3-opt
  IF waitkey$="X" THEN mode=3:EXIT SUB
  IF waitkey$=CHR$(13) OR waitkey$=" " THEN
    IF opt=1 THEN
      InitGame
      mode=1
    ELSE
      mode=3
    ENDIF
    EXIT SUB
  ENDIF
 LOOP
END SUB

SUB InitGame
 LOCAL h
 score=0:lives=3:level=1
 px=80:py=40:vx=0:vy=0:ang=-PI2/4
 shield=45:reload=0:frame=0
 FOR h=0 TO 5:blife(h)=0:NEXT h
 SpawnLevel
END SUB

SUB SpawnLevel
 LOCAL h
 FOR h=0 TO 9
   alive(h)=0
 NEXT h
 FOR h=0 TO 3+MIN(level,5)
   alive(h)=1
   ar(h)=5+INT(RND*3)
   ax(h)=RND*160:ay(h)=RND*80
   IF ABS(ax(h)-px)<22 AND ABS(ay(h)-py)<18 THEN ax(h)=ax(h)+75
   avx(h)=(RND-0.5)*(0.6+level*0.09)
   avy(h)=(RND-0.5)*(0.6+level*0.09)
 NEXT h
END SUB

SUB PlayGame
 LOCAL key$, h, q, hits, now
 DO WHILE mode=1
   now=TIMER
   key$=UCASE$(INKEY$)
   SELECT CASE key$
    CASE "A":ang=ang-0.26
    CASE "D":ang=ang+0.26
    CASE "W"
      vx=vx+COS(ang)*0.55
      vy=vy+SIN(ang)*0.55
    CASE " ":FireBullet
    CASE "P":PauseGame
    CASE "M":mode=0:EXIT SUB
    CASE "X":mode=3:EXIT SUB
   END SELECT
   vx=vx*0.989:vy=vy*0.989
   IF vx>2.4 THEN vx=2.4
   IF vx< -2.4 THEN vx=-2.4
   IF vy>2.4 THEN vy=2.4
   IF vy< -2.4 THEN vy=-2.4
   px=px+vx:py=py+vy
   WrapPosition px,py
   IF shield>0 THEN shield=shield-1
   IF reload>0 THEN reload=reload-1
   FOR h=0 TO 5
     IF blife(h)>0 THEN
       bx(h)=bx(h)+bvx(h):by(h)=by(h)+bvy(h)
       blife(h)=blife(h)-1
       IF bx(h)<0 OR bx(h)>159 OR by(h)<0 OR by(h)>79 THEN blife(h)=0
     ENDIF
   NEXT h
   remain=0
   FOR h=0 TO 9
     IF alive(h)=1 THEN
       remain=remain+1
       ax(h)=ax(h)+avx(h):ay(h)=ay(h)+avy(h)
       WrapPosition ax(h),ay(h)
       FOR q=0 TO 5
         IF blife(q)>0 AND alive(h)=1 THEN
           dx=bx(q)-ax(h):dy=by(q)-ay(h)
           IF dx*dx+dy*dy < ar(h)*ar(h) THEN
             alive(h)=0:blife(q)=0
             score=score+10*level
             IF score>best THEN best=score
           ENDIF
         ENDIF
       NEXT q
       IF alive(h)=1 AND shield=0 THEN
         dx=px-ax(h):dy=py-ay(h)
         IF dx*dx+dy*dy < (ar(h)+3)*(ar(h)+3) THEN
           lives=lives-1
           px=80:py=40:vx=0:vy=0:shield=45
           IF lives<=0 THEN mode=2
         ENDIF
       ENDIF
     ENDIF
   NEXT h
   CLS RGB(2,5,18)
   DrawStars
   FOR h=0 TO 9
     IF alive(h)=1 THEN
       CIRCLE ax(h),ay(h),ar(h),1,1,GRAY1
       LINE ax(h)-2,ay(h),ax(h)+2,ay(h)+2,1,GRAY1
     ENDIF
   NEXT h
   FOR h=0 TO 5
     IF blife(h)>0 THEN CIRCLE bx(h),by(h),1,1,1,GOLD1,GOLD1
   NEXT h
   IF shield MOD 4<2 THEN DrawShip
   LINE 0,10,159,10,1,GRAY1
   TEXT 2,1,"S:"+STR$(score),,,,WHITE1
   TEXT 69,1,"L:"+STR$(lives),,,,GREEN1
   TEXT 115,1,"LV:"+STR$(level),,,,GOLD1
   IF mode=2 THEN EXIT SUB
   IF remain=0 THEN
     level=level+1
     shield=30
     SpawnLevel
   ENDIF
   frame=frame+1
   IF TIMER-now<45 THEN PAUSE 45-(TIMER-now)
 LOOP
END SUB

SUB FireBullet
 LOCAL h
 IF reload>0 THEN EXIT SUB
 FOR h=0 TO 5
   IF blife(h)=0 THEN
     bx(h)=px+COS(ang)*5
     by(h)=py+SIN(ang)*5
     bvx(h)=COS(ang)*3.6+vx
     bvy(h)=SIN(ang)*3.6+vy
     blife(h)=28
     reload=4
     EXIT SUB
   ENDIF
 NEXT h
END SUB

SUB DrawShip
 LOCAL x1,y1,x2,y2,x3,y3
 x1=px+COS(ang)*6:y1=py+SIN(ang)*6
 x2=px+COS(ang+2.45)*5:y2=py+SIN(ang+2.45)*5
 x3=px+COS(ang-2.45)*5:y3=py+SIN(ang-2.45)*5
 TRIANGLE x1,y1,x2,y2,x3,y3,CYAN1
END SUB

SUB DrawStars
 LOCAL h
 FOR h=0 TO 19
   PIXEL sx(h),sy(h),RGB(35,55,85)
 NEXT h
END SUB

SUB WrapPosition(x,y)
 IF x<0 THEN x=x+160
 IF x>=160 THEN x=x-160
 IF y<12 THEN y=y+68
 IF y>=80 THEN y=y-68
END SUB

SUB PauseGame
 LOCAL k$
 CLS RGB(2,5,18)
 TEXT 43,20,"PAUZA",,,,GOLD1
 TEXT 9,42,"P-wznow M-menu",,,,WHITE1
 DO
  PAUSE 50
  k$=UCASE$(INKEY$)
  IF k$="M" THEN mode=0:EXIT SUB
  IF k$="X" THEN mode=3:EXIT SUB
 LOOP UNTIL k$="P"
END SUB

SUB GameOverScreen
 LOCAL k$
 CLS RGB(2,5,18)
 TEXT 33,9,"GAME OVER",,,,RED1
 TEXT 20,28,"WYNIK:"+STR$(score),,,,GOLD1
 TEXT 20,42,"REKORD:"+STR$(best),,,,GREEN1
 TEXT 5,64,"ENTER-menu X-exit",,,,WHITE1
 DO
  PAUSE 70
  k$=UCASE$(INKEY$)
  IF k$=CHR$(13) OR k$="M" THEN mode=0:EXIT SUB
  IF k$="X" THEN mode=3:EXIT SUB
 LOOP
END SUB
