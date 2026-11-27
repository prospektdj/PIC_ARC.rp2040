' DOOM PICO v0.1 - PSEUDO 3D FPS
' Waveshare RP2040-LCD-0.96 Rev 2.0
' PicoMite MMBasic 7.000057 - LCD 160 x 80
' Requires preconfigured LCD panel and terminal USB
' Rendering: synchronous FRAMEBUFFER COPY F,N
'
OPTION EXPLICIT
OPTION BASE 1

CONST SW = 160
CONST SH = 80
CONST VH = 64
CONST PI2 = 6.283185307
CONST FOV = 1.05
CONST RAYS = 32
CONST STEP3D = 0.25
CONST FAR3D = 12

DIM maze$(12)
DIM dist(32) AS FLOAT
DIM px AS FLOAT, py AS FLOAT, pa AS FLOAT
DIM nx AS FLOAT, ny AS FLOAT
DIM ang AS FLOAT, dx AS FLOAT, dy AS FLOAT
DIM rx AS FLOAT, ry AS FLOAT, dd AS FLOAT
DIM correctD AS FLOAT, wallH AS INTEGER
DIM wallTop AS INTEGER, wallBottom AS INTEGER
DIM i AS INTEGER, j AS INTEGER, x AS INTEGER
DIM c AS INTEGER, quit AS INTEGER, playing AS INTEGER
DIM lives AS INTEGER, ammo AS INTEGER, score AS INTEGER
DIM kills AS INTEGER, shotFlash AS INTEGER, invuln AS INTEGER
DIM enemyX(3) AS FLOAT, enemyY(3) AS FLOAT
DIM enemyAlive(3) AS INTEGER
DIM ex AS FLOAT, ey AS FLOAT, front AS FLOAT, side AS FLOAT
DIM screenX AS INTEGER, enemyH AS INTEGER, enemyW AS INTEGER
DIM enemyD AS FLOAT, k$ AS STRING, gameState AS INTEGER
DIM hit AS INTEGER, aim AS FLOAT, best AS FLOAT, target AS INTEGER
DIM wallC AS INTEGER, clock AS INTEGER
DIM frameNum AS INTEGER

maze$(1)  = "111111111111"
maze$(2)  = "100000000001"
maze$(3)  = "101100010001"
maze$(4)  = "100000010001"
maze$(5)  = "100011000001"
maze$(6)  = "100000000101"
maze$(7)  = "101000100001"
maze$(8)  = "100000000001"
maze$(9)  = "100010001001"
maze$(10) = "100000000001"
maze$(11) = "100000000001"
maze$(12) = "111111111111"

FRAMEBUFFER CREATE
FRAMEBUFFER WRITE F
gameState = 0
quit = 0

DO WHILE quit = 0
  IF gameState = 0 THEN
    CLS RGB(BLACK)
    TEXT 19, 6, "DOOM PICO 0.1",,,, RGB(CYAN)
    LINE 9, 22, 150, 22, 1, RGB(BLUE)
    TEXT 13, 29, "1 - START",,,, RGB(GREEN)
    TEXT 13, 43, "2 - HELP",,,, RGB(WHITE)
    TEXT 13, 57, "0 - EXIT",,,, RGB(WHITE)
    FRAMEBUFFER COPY F,N
    DO
      k$ = UCASE$(INKEY$)
      IF k$ = "1" THEN
        InitGame
        gameState = 1
        EXIT DO
      ENDIF
      IF k$ = "2" THEN
        gameState = 2
        EXIT DO
      ENDIF
      IF k$ = "0" OR k$ = "X" THEN
        quit = 1
        EXIT DO
      ENDIF
      PAUSE 25
    LOOP
  ENDIF

  IF gameState = 2 THEN
    CLS RGB(BLACK)
    TEXT 4, 2, "CONTROLS",,,,RGB(CYAN)
    TEXT 4, 16, "A/D TURN  W/S MOVE",,,,RGB(WHITE)
    TEXT 4, 28, "SPACE FIRE P PAUSE",,,,RGB(WHITE)
    TEXT 4, 40, "Q MAP M MENU X EXIT",,,,RGB(WHITE)
    TEXT 4, 57, "ANY KEY TO BACK",,,,RGB(GREEN)
    FRAMEBUFFER COPY F,N
    DO
      k$ = INKEY$
      IF k$ <> "" THEN EXIT DO
      PAUSE 25
    LOOP
    gameState = 0
  ENDIF

  IF gameState = 1 THEN
    clock = TIMER
    DO WHILE gameState = 1
      k$ = UCASE$(INKEY$)
      IF k$ = "A" THEN pa = pa - 0.18
      IF k$ = "D" THEN pa = pa + 0.18
      IF pa < 0 THEN pa = pa + PI2
      IF pa >= PI2 THEN pa = pa - PI2

      IF k$ = "W" OR k$ = "S" THEN
        nx = px + COS(pa) * 0.25
        ny = py + SIN(pa) * 0.25
        IF k$ = "S" THEN
          nx = px - COS(pa) * 0.20
          ny = py - SIN(pa) * 0.20
        ENDIF
        IF IsWall(nx,py) = 0 THEN px = nx
        IF IsWall(px,ny) = 0 THEN py = ny
      ENDIF

      IF k$ = " " AND ammo > 0 THEN
        ammo = ammo - 1
        shotFlash = 3
        Shoot
      ENDIF
      IF k$ = "P" THEN
        PauseGame
      ENDIF
      IF k$ = "Q" THEN
        ShowMap
      ENDIF
      IF k$ = "M" THEN
        gameState = 0
        EXIT DO
      ENDIF
      IF k$ = "X" THEN
        quit = 1
        gameState = 0
        EXIT DO
      ENDIF

      IF gameState <> 1 THEN EXIT DO
      frameNum = frameNum + 1
      IF frameNum MOD 8 = 0 THEN UpdateEnemies
      RenderGame
      IF shotFlash > 0 THEN shotFlash = shotFlash - 1
      IF invuln > 0 THEN invuln = invuln - 1
      IF gameState <> 1 THEN EXIT DO

      IF kills = 3 THEN
        CLS RGB(BLACK)
        TEXT 12, 9, "LEVEL COMPLETE!",,,,RGB(GREEN)
        TEXT 12, 29, "SCORE:" + STR$(score),,,,RGB(WHITE)
        TEXT 12, 55, "PRESS ANY KEY",,,,RGB(CYAN)
        FRAMEBUFFER COPY F,N
        WaitKey
        gameState = 0
        EXIT DO
      ENDIF
      IF lives <= 0 THEN
        CLS RGB(BLACK)
        TEXT 30, 9, "GAME OVER",,,,RGB(RED)
        TEXT 12, 29, "SCORE:" + STR$(score),,,,RGB(WHITE)
        TEXT 12, 55, "PRESS ANY KEY",,,,RGB(CYAN)
        FRAMEBUFFER COPY F,N
        WaitKey
        gameState = 0
        EXIT DO
      ENDIF
      ' Limit frame rate without increasing display traffic
      IF TIMER - clock < 100 THEN PAUSE 100 - (TIMER - clock)
      clock = TIMER
    LOOP
  ENDIF
LOOP

FRAMEBUFFER WRITE N
FRAMEBUFFER CLOSE
CLS RGB(BLACK)
PRINT "DOOM PICO: exited normally"
END

SUB InitGame
  px = 1.5
  py = 1.5
  pa = 0.0
  lives = 3
  ammo = 30
  score = 0
  kills = 0
  invuln = 0
  shotFlash = 0
  frameNum = 0
  enemyX(1) = 5.5: enemyY(1) = 2.5
  enemyX(2) = 8.5: enemyY(2) = 5.5
  enemyX(3) = 7.5: enemyY(3) = 9.5
  FOR j = 1 TO 3
    enemyAlive(j) = 1
  NEXT j
END SUB

FUNCTION IsWall(xx, yy)
  IF xx < 0 OR yy < 0 OR xx >= 12 OR yy >= 12 THEN
    IsWall = 1
  ELSE
    IsWall = VAL(MID$(maze$(INT(yy)+1),INT(xx)+1,1))
  ENDIF
END FUNCTION

SUB RenderGame
  FRAMEBUFFER WRITE F
  CLS RGB(BLACK)
  BOX 0,0,SW,32,0,RGB(30,45,75),RGB(30,45,75)
  BOX 0,32,SW,32,0,RGB(52,46,40),RGB(52,46,40)

  FOR i = 1 TO RAYS
    ang = pa + ((i - 0.5) / RAYS - 0.5) * FOV
    dx = COS(ang)
    dy = SIN(ang)
    dd = STEP3D
    DO WHILE dd < FAR3D
      rx = px + dx * dd
      ry = py + dy * dd
      IF IsWall(rx,ry) <> 0 THEN EXIT DO
      dd = dd + STEP3D
    LOOP
    correctD = dd * COS(ang - pa)
    IF correctD < 0.2 THEN correctD = 0.2
    dist(i) = correctD
    wallH = INT(56 / correctD)
    IF wallH > VH THEN wallH = VH
    wallTop = INT((VH-wallH)/2)
    wallBottom = wallTop + wallH
    IF wallBottom > VH-1 THEN wallBottom = VH-1
    IF correctD < 2 THEN
      wallC = RGB(160,170,190)
    ELSEIF correctD < 4 THEN
      wallC = RGB(110,125,155)
    ELSEIF correctD < 7 THEN
      wallC = RGB(75,90,120)
    ELSE
      wallC = RGB(45,60,85)
    ENDIF
    BOX (i-1)*5,wallTop,5,wallBottom-wallTop+1,0,wallC,wallC
  NEXT i

  ' Sprites: depth test against the wall column
  FOR j = 1 TO 3
    IF enemyAlive(j) THEN
      ex = enemyX(j) - px
      ey = enemyY(j) - py
      front = ex * COS(pa) + ey * SIN(pa)
      side = -ex * SIN(pa) + ey * COS(pa)
      IF front > 0.3 THEN
        screenX = INT(80 + (side/front)*130)
        enemyD = SQR(ex*ex + ey*ey)
        enemyH = INT(40/front)
        IF enemyH > 42 THEN enemyH = 42
        IF enemyH < 4 THEN enemyH = 4
        enemyW = INT(enemyH/2)
        IF screenX >= enemyW AND screenX < 160-enemyW THEN
          i = INT(screenX/5)+1
          IF i >= 1 AND i <= RAYS THEN
            IF enemyD < dist(i) - 0.15 THEN
              BOX screenX-enemyW/2,32-enemyH/2,enemyW,enemyH,1,RGB(RED),RGB(140,30,30)
              IF enemyH >= 10 THEN
                LINE screenX-2,30,screenX+2,30,1,RGB(YELLOW)
              ENDIF
            ENDIF
          ENDIF
        ENDIF
      ENDIF
    ENDIF
  NEXT j

  ' Weapon overlay
  BOX 68,51,24,13,1,RGB(WHITE),RGB(50,55,65)
  BOX 75,46,10,12,1,RGB(WHITE),RGB(95,105,115)
  IF shotFlash > 0 THEN
    LINE 80,45,80,35,1,RGB(YELLOW)
    LINE 75,40,85,40,1,RGB(YELLOW)
  ENDIF
  LINE 77,32,83,32,1,RGB(GREEN)
  LINE 80,29,80,35,1,RGB(GREEN)

  ' 16px HUD
  BOX 0,64,160,16,0,RGB(10,10,15),RGB(10,10,15)
  TEXT 2,66,"HP" + STR$(lives),,,,RGB(GREEN)
  TEXT 48,66,"AM" + STR$(ammo),,,,RGB(YELLOW)
  TEXT 98,66,"S" + STR$(score),,,,RGB(CYAN)
  FRAMEBUFFER COPY F,N
END SUB

SUB ShowMap
  LOCAL rowN AS INTEGER, colN AS INTEGER
  LOCAL tileC AS INTEGER
  CLS RGB(BLACK)
  TEXT 4,2,"MAP (KEY BACK)",,,,RGB(CYAN)
  FOR rowN = 1 TO 12
    FOR colN = 1 TO 12
      IF MID$(maze$(rowN),colN,1) = "1" THEN
        tileC = RGB(85,115,170)
      ELSE
        tileC = RGB(20,25,35)
      ENDIF
      BOX 51+colN*4,12+rowN*4,4,4,0,tileC,tileC
    NEXT colN
  NEXT rowN
  BOX 51+(INT(px)+1)*4,12+(INT(py)+1)*4,4,4,0,RGB(GREEN),RGB(GREEN)
  FRAMEBUFFER COPY F,N
  WaitKey
END SUB

SUB UpdateEnemies
  LOCAL n AS INTEGER, mx AS FLOAT, my AS FLOAT
  LOCAL vx AS FLOAT, vy AS FLOAT, d AS FLOAT
  FOR n = 1 TO 3
    IF enemyAlive(n) THEN
      vx = px - enemyX(n)
      vy = py - enemyY(n)
      d = SQR(vx*vx+vy*vy)
      IF d < 0.55 THEN
        IF invuln = 0 THEN
          lives = lives - 1
          invuln = 24
        ENDIF
      ELSEIF d < 6 AND d > 0.001 THEN
        mx = enemyX(n) + (vx/d) * 0.12
        my = enemyY(n) + (vy/d) * 0.12
        IF IsWall(mx,enemyY(n)) = 0 THEN enemyX(n) = mx
        IF IsWall(enemyX(n),my) = 0 THEN enemyY(n) = my
      ENDIF
    ENDIF
  NEXT n
END SUB

SUB Shoot
  LOCAL jj AS INTEGER, eXv AS FLOAT, eYv AS FLOAT
  LOCAL fwd AS FLOAT, sid AS FLOAT, aimBest AS FLOAT
  LOCAL candidate AS INTEGER, d AS FLOAT
  aimBest = 100
  candidate = 0
  FOR jj = 1 TO 3
    IF enemyAlive(jj) THEN
      eXv = enemyX(jj) - px
      eYv = enemyY(jj) - py
      fwd = eXv * COS(pa) + eYv * SIN(pa)
      sid = ABS(-eXv * SIN(pa) + eYv * COS(pa))
      d = SQR(eXv*eXv + eYv*eYv)
      IF fwd > 0 AND sid < fwd * 0.12 AND d < aimBest THEN
        aimBest = d
        candidate = jj
      ENDIF
    ENDIF
  NEXT jj
  IF candidate = 0 THEN EXIT SUB
  ' Trace bullet to the enemy to reject shots through walls
  d = STEP3D
  DO WHILE d < aimBest
    IF IsWall(px+COS(pa)*d,py+SIN(pa)*d) THEN EXIT SUB
    d = d + STEP3D
  LOOP
  enemyAlive(candidate) = 0
  score = score + 100
  kills = kills + 1
END SUB

SUB PauseGame
  CLS RGB(BLACK)
  TEXT 41,22,"PAUSED",,,,RGB(YELLOW)
  TEXT 14,45,"P RESUME M MENU",,,,RGB(WHITE)
  FRAMEBUFFER COPY F,N
  DO
    k$ = UCASE$(INKEY$)
    IF k$ = "P" THEN EXIT DO
    IF k$ = "M" THEN gameState = 0: EXIT DO
    IF k$ = "X" THEN gameState = 0: quit = 1: EXIT DO
    PAUSE 30
  LOOP
END SUB

SUB WaitKey
  LOCAL kk$ AS STRING
  DO
    kk$ = INKEY$
    IF kk$ <> "" THEN EXIT DO
    PAUSE 30
  LOOP
END SUB
