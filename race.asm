; ========================================
; PIXEL RACE CAR CHAMPIONSHIP
; ========================================

org 100h

section .text
    jmp start

; ========================================
; CONSTANTS
; ========================================
SCREEN_W        equ 320
SCREEN_H        equ 200
VIDEO_SEG       equ 0xA000

; Road layout
ROAD_L          equ 95
ROAD_R          equ 225
ROAD_W          equ 130
EDGE_W          equ 6
LANE_W          equ 43
LANE1_X         equ 117
LANE2_X         equ 160
LANE3_X         equ 203

; Colors
C_BLACK         equ 0
C_WHITE         equ 15
C_GRAY          equ 7
C_DGRAY         equ 8
C_RED           equ 40
C_GREEN         equ 42
C_DGREEN        equ 43
C_BLUE          equ 44
C_LBLUE         equ 45
C_YELLOW        equ 46
C_ORANGE        equ 47
C_CYAN          equ 48
C_PURPLE        equ 49
C_GRASS         equ 50
C_ROAD          equ 51
C_EDGE          equ 52
C_TREE          equ 53
C_TREED         equ 54
C_BROWN         equ 55
C_CARB          equ 56
C_CARS          equ 57

; ========================================
; DATA
; ========================================
section .data

; Player
car_x           dw 160
car_y           dw 150
prev_car_x      dw 160
score           dw 0
high_score      dw 0
fuel            dw 100
distance        dw 0
lives           db 3
gameover        db 0

; Enemies
e1_x            dw 117
e1_y            dw -30
e1_prev_y       dw -30
e1_on           db 0
e1_col          db 0

e2_x            dw 160
e2_y            dw -30
e2_prev_y       dw -30
e2_on           db 0
e2_col          db 1

e3_x            dw 203
e3_y            dw -30
e3_prev_y       dw -30
e3_on           db 0
e3_col          db 2

; Pickups
fuel_x          dw 160
fuel_y          dw -20
fuel_prev_y     dw -20
fuel_on         db 0

coin_x          dw 117
coin_y          dw -20
coin_prev_y     dw -20
coin_on         db 0

; State
ticks           dw 0
frames          db 0
scroll          db 0
spawnt          db 0
invuln          db 0
difficulty      db 1
spawndelay      db 70

; Input
inp_left        db 0
inp_right       db 0

; Random
rseed           dw 0

; Strings
s_title1        db '####################################', 0
s_title2        db '#   PIXEL RACE CAR CHAMPIONSHIP   #', 0
s_title3        db '#      === ARCADE EDITION ===      #', 0
s_title4        db '####################################', 0
s_ctrl1         db 'CONTROLS:', 0
s_ctrl2         db 'Arrow Keys / A,D  -  Move Car', 0
s_ctrl3         db 'ESC               -  Quit Game', 0
s_goal          db 'Avoid cars, collect fuel and coins!', 0
s_press         db '>>> Press any key to START <<<', 0
s_over1         db '========== GAME OVER ==========', 0
s_score         db 'SCORE: ', 0
s_best          db 'BEST:  ', 0
s_dist          db 'DIST:  ', 0
s_meters        db ' m', 0
s_again         db 'Play Again? (Y/N)', 0
s_newhigh       db '*** NEW HIGH SCORE! ***', 0

; ========================================
; MAIN
; ========================================
section .text

start:
    mov ax, cs
    mov ds, ax
    
    xor ah, ah
    int 0x1A
    mov [rseed], dx
    
    call show_intro
    
restart:
    call init_game
    call set_mode13
    call set_palette
    call draw_static_bg     ; Draw background ONCE
    
mainloop:
    call vsync
    
    ; Update scroll for road lines
    inc byte [scroll]
    
    ; Update game state FIRST (moves objects)
    call get_input
    call update_game
    
    ; Then redraw everything in correct order
    ; 1. Redraw road lines (animates the road) - ONLY in road area
    call draw_road_lines
    
    ; 2. Draw moving objects (they erase their old position first)
    call draw_pickups
    call draw_enemies
    call draw_car
    
    ; 3. Draw HUD on top of everything
    call draw_hud
    
    cmp byte [gameover], 1
    je done
    
    jmp mainloop

done:
    call set_textmode
    call show_gameover
    cmp al, 1
    je restart
    
    mov ax, 0x4C00
    int 0x21

; ========================================
; VIDEO
; ========================================
set_mode13:
    mov ax, 0x0013
    int 0x10
    ret

set_textmode:
    mov ax, 0x0003
    int 0x10
    ret

vsync:
    push ax
    push dx
    mov dx, 0x03DA
.w1:
    in al, dx
    test al, 8
    jnz .w1
.w2:
    in al, dx
    test al, 8
    jz .w2
    pop dx
    pop ax
    ret

set_palette:
    mov dx, 0x03C8
    
    ; C_RED (40)
    mov al, C_RED
    out dx, al
    inc dx
    mov al, 63
    out dx, al
    mov al, 15
    out dx, al
    mov al, 15
    out dx, al
    dec dx
    
    ; C_GREEN (42)
    mov al, C_GREEN
    out dx, al
    inc dx
    mov al, 15
    out dx, al
    mov al, 63
    out dx, al
    mov al, 15
    out dx, al
    dec dx
    
    ; C_DGREEN (43)
    mov al, C_DGREEN
    out dx, al
    inc dx
    mov al, 10
    out dx, al
    mov al, 45
    out dx, al
    mov al, 10
    out dx, al
    dec dx
    
    ; C_BLUE (44)
    mov al, C_BLUE
    out dx, al
    inc dx
    mov al, 20
    out dx, al
    mov al, 20
    out dx, al
    mov al, 63
    out dx, al
    dec dx
    
    ; C_LBLUE (45)
    mov al, C_LBLUE
    out dx, al
    inc dx
    mov al, 45
    out dx, al
    mov al, 55
    out dx, al
    mov al, 63
    out dx, al
    dec dx
    
    ; C_YELLOW (46)
    mov al, C_YELLOW
    out dx, al
    inc dx
    mov al, 63
    out dx, al
    mov al, 63
    out dx, al
    mov al, 0
    out dx, al
    dec dx
    
    ; C_ORANGE (47)
    mov al, C_ORANGE
    out dx, al
    inc dx
    mov al, 63
    out dx, al
    mov al, 40
    out dx, al
    mov al, 0
    out dx, al
    dec dx
    
    ; C_CYAN (48)
    mov al, C_CYAN
    out dx, al
    inc dx
    mov al, 0
    out dx, al
    mov al, 60
    out dx, al
    mov al, 60
    out dx, al
    dec dx
    
    ; C_PURPLE (49)
    mov al, C_PURPLE
    out dx, al
    inc dx
    mov al, 50
    out dx, al
    mov al, 15
    out dx, al
    mov al, 55
    out dx, al
    dec dx
    
    ; C_GRASS (50)
    mov al, C_GRASS
    out dx, al
    inc dx
    mov al, 25
    out dx, al
    mov al, 48
    out dx, al
    mov al, 18
    out dx, al
    dec dx
    
    ; C_ROAD (51)
    mov al, C_ROAD
    out dx, al
    inc dx
    mov al, 30
    out dx, al
    mov al, 30
    out dx, al
    mov al, 32
    out dx, al
    dec dx
    
    ; C_EDGE (52)
    mov al, C_EDGE
    out dx, al
    inc dx
    mov al, 63
    out dx, al
    mov al, 45
    out dx, al
    mov al, 0
    out dx, al
    dec dx
    
    ; C_TREE (53)
    mov al, C_TREE
    out dx, al
    inc dx
    mov al, 12
    out dx, al
    mov al, 50
    out dx, al
    mov al, 12
    out dx, al
    dec dx
    
    ; C_TREED (54)
    mov al, C_TREED
    out dx, al
    inc dx
    mov al, 8
    out dx, al
    mov al, 38
    out dx, al
    mov al, 8
    out dx, al
    dec dx
    
    ; C_BROWN (55)
    mov al, C_BROWN
    out dx, al
    inc dx
    mov al, 38
    out dx, al
    mov al, 28
    out dx, al
    mov al, 12
    out dx, al
    dec dx
    
    ; C_CARB (56) - yellow car body
    mov al, C_CARB
    out dx, al
    inc dx
    mov al, 63
    out dx, al
    mov al, 58
    out dx, al
    mov al, 5
    out dx, al
    dec dx
    
    ; C_CARS (57) - red stripe
    mov al, C_CARS
    out dx, al
    inc dx
    mov al, 60
    out dx, al
    mov al, 18
    out dx, al
    mov al, 10
    out dx, al
    dec dx
    
    ret

; ========================================
; STATIC BACKGROUND (drawn once)
; ========================================
draw_static_bg:
    push es
    mov ax, VIDEO_SEG
    mov es, ax
    
    ; Fill entire screen with grass first
    xor di, di
    mov cx, 64000
    mov al, C_GRASS
    rep stosb
    
    ; Draw sky ONLY at top on left side (rows 0-50, before road)
    xor bx, bx
.sky_left_loop:
    cmp bx, 50
    jge .sky_left_done
    
    mov ax, bx
    mov cx, SCREEN_W
    mul cx
    mov di, ax
    
    ; Sky from x=0 to before road edge
    mov cx, ROAD_L - EDGE_W
    mov al, C_LBLUE
    rep stosb
    
    inc bx
    jmp .sky_left_loop
.sky_left_done:
    
    ; Draw sky ONLY at top on right side (rows 0-50, after road)
    xor bx, bx
.sky_right_loop:
    cmp bx, 50
    jge .sky_right_done
    
    mov ax, bx
    mov cx, SCREEN_W
    mul cx
    mov di, ax
    add di, ROAD_R + EDGE_W
    
    ; Sky from after road edge to screen edge
    mov cx, SCREEN_W - (ROAD_R + EDGE_W)
    mov al, C_LBLUE
    rep stosb
    
    inc bx
    jmp .sky_right_loop
.sky_right_done:
    
    ; Draw a few small clouds in the sky areas (top only)
    mov ax, 35
    mov bx, 15
    call draw_cloud
    
    mov ax, 60
    mov bx, 28
    call draw_cloud
    
    mov ax, 265
    mov bx, 20
    call draw_cloud
    
    mov ax, 285
    mov bx, 35
    call draw_cloud
    
    ; Draw a few small mountains on the grass (in sky area)
    mov ax, 30
    mov bx, 35
    mov cx, 25
    call draw_small_mountain
    
    mov ax, 270
    mov bx, 32
    mov cx, 22
    call draw_small_mountain
    
    ; Draw road surface (FULL HEIGHT - top to bottom)
    xor bx, bx
.roadloop:
    cmp bx, SCREEN_H
    jge .roadend
    
    ; Calculate row start
    mov ax, bx
    mov cx, SCREEN_W
    mul cx
    mov di, ax
    
    ; Left edge
    add di, ROAD_L - EDGE_W
    mov cx, EDGE_W
    mov al, C_EDGE
    rep stosb
    
    ; Road
    mov cx, ROAD_W
    mov al, C_ROAD
    rep stosb
    
    ; Right edge
    mov cx, EDGE_W
    mov al, C_EDGE
    rep stosb
    
    inc bx
    jmp .roadloop
.roadend:
    
    ; Draw trees on grass areas (sides of road)
    mov ax, 20
    mov bx, 80
    call draw_tree
    mov ax, 50
    mov bx, 120
    call draw_tree
    mov ax, 30
    mov bx, 165
    call draw_tree
    
    mov ax, 255
    mov bx, 85
    call draw_tree
    mov ax, 280
    mov bx, 130
    call draw_tree
    mov ax, 265
    mov bx, 175
    call draw_tree
    
    pop es
    ret

draw_small_mountain:
    ; ax = left x, bx = top y, cx = width
    ; Draw a small triangular mountain
    pusha
    
    mov dx, 0           ; Row counter
.sm_row:
    cmp dx, cx
    jge .sm_done
    
    ; Check bounds
    cmp bx, SCREEN_H
    jge .sm_done
    
    ; Draw horizontal line
    push ax
    push bx
    push cx
    push dx
    add ax, dx          ; x + row
    mov cx, 1
    mov si, C_GRAY
    push dx
    mov dx, 1
    call fillbox
    pop dx
    pop dx
    pop cx
    pop bx
    pop ax
    
    inc bx
    inc dx
    jmp .sm_row
    
.sm_done:
    popa
    ret

draw_cloud:
    ; ax = center x, bx = center y
    ; Draw oval-ish cloud shape
    push ax
    push bx
    
    ; Main body
    sub ax, 12
    sub bx, 3
    mov cx, 24
    mov dx, 6
    mov si, C_WHITE
    call fillbox
    
    pop bx
    pop ax
    
    ; Left puff
    push ax
    push bx
    sub ax, 8
    sub bx, 5
    mov cx, 8
    mov dx, 8
    mov si, C_WHITE
    call fillbox
    pop bx
    pop ax
    
    ; Right puff
    push ax
    push bx
    add ax, 6
    sub bx, 4
    mov cx, 8
    mov dx, 7
    mov si, C_WHITE
    call fillbox
    pop bx
    pop ax
    
    ; Center puff
    push ax
    push bx
    sub bx, 6
    mov cx, 10
    mov dx, 8
    mov si, C_WHITE
    call fillbox
    pop bx
    pop ax
    
    ret
    ; ax = center x, bx = center y
    ; Draw oval-ish cloud shape
    push ax
    push bx
    
    ; Main body
    sub ax, 12
    sub bx, 3
    mov cx, 24
    mov dx, 6
    mov si, C_WHITE
    call fillbox
    
    pop bx
    pop ax
    
    ; Left puff
    push ax
    push bx
    sub ax, 8
    sub bx, 5
    mov cx, 8
    mov dx, 8
    mov si, C_WHITE
    call fillbox
    pop bx
    pop ax
    
    ; Right puff
    push ax
    push bx
    add ax, 6
    sub bx, 4
    mov cx, 8
    mov dx, 7
    mov si, C_WHITE
    call fillbox
    pop bx
    pop ax
    
    ; Center puff
    push ax
    push bx
    sub bx, 6
    mov cx, 10
    mov dx, 8
    mov si, C_WHITE
    call fillbox
    pop bx
    pop ax
    
    ret

draw_tree:
    ; ax=x, bx=y
    pusha
    
    ; Trunk
    push ax
    push bx
    add ax, 6
    add bx, 22
    mov cx, 5
    mov dx, 10
    mov si, C_BROWN
    call fillbox
    pop bx
    pop ax
    
    ; Foliage layers
    push ax
    push bx
    add bx, 10
    mov cx, 18
    mov dx, 14
    mov si, C_TREE
    call fillbox
    pop bx
    pop ax
    
    push ax
    push bx
    add ax, 3
    mov cx, 12
    mov dx, 12
    mov si, C_TREE
    call fillbox
    pop bx
    pop ax
    
    push ax
    push bx
    add ax, 5
    sub bx, 6
    mov cx, 8
    mov dx, 10
    mov si, C_TREED
    call fillbox
    pop bx
    pop ax
    
    popa
    ret

; ========================================
; ROAD LINES (redrawn each frame)
; ========================================
draw_road_lines:
    push es
    mov ax, VIDEO_SEG
    mov es, ax
    
    mov cl, [scroll]
    xor bx, bx              ; START AT ROW 0 (road goes to top now)
    
.lineloop:
    cmp bx, SCREEN_H
    jge .linedone
    
    ; Calculate offset for this row
    mov ax, bx
    push cx
    mov cx, SCREEN_W
    mul cx
    pop cx
    mov di, ax
    
    ; Check if we should draw dash at this row
    mov al, cl
    add al, bl
    and al, 0x1F
    cmp al, 14
    jge .skipline
    
    ; DRAW mode - draw white dashes
    ; Left lane line
    push di
    add di, ROAD_L + LANE_W
    push cx
    mov cx, 4
    mov al, C_WHITE
    rep stosb
    pop cx
    pop di
    
    ; Right lane line
    push di
    add di, ROAD_L + LANE_W + LANE_W
    push cx
    mov cx, 4
    mov al, C_WHITE
    rep stosb
    pop cx
    pop di
    
    jmp .nextrow
    
.skipline:
    ; CLEAR mode - draw road color over old dashes
    ; Left lane marker area
    push di
    add di, ROAD_L + LANE_W
    push cx
    mov cx, 4
    mov al, C_ROAD
    rep stosb
    pop cx
    pop di
    
    ; Right lane marker area
    push di
    add di, ROAD_L + LANE_W + LANE_W
    push cx
    mov cx, 4
    mov al, C_ROAD
    rep stosb
    pop cx
    pop di
    
.nextrow:
    inc bx
    jmp .lineloop
    
.linedone:
    pop es
    ret

; ========================================
; PLAYER CAR
; ========================================
draw_car:
    ; Only erase if car moved
    mov ax, [car_x]
    mov bx, [prev_car_x]
    cmp ax, bx
    je .nodifferase
    
    ; Erase old car position
    mov ax, [prev_car_x]
    mov bx, [car_y]
    call erase_car
    
.nodifferase:
    ; Update previous position
    mov ax, [car_x]
    mov [prev_car_x], ax
    
    ; Check invincibility flash
    cmp byte [invuln], 0
    je .dodraw
    mov al, [frames]
    and al, 3
    cmp al, 0
    jne .dodraw
    jmp .skipdraw           ; Use near jump for far label
    
.dodraw:
    mov ax, [car_x]
    mov bx, [car_y]
    
    ; Shadow
    push ax
    push bx
    sub ax, 5
    add bx, 2
    mov cx, 14
    mov dx, 24
    mov si, C_DGRAY
    call fillbox
    pop bx
    pop ax
    
    ; Main body
    push ax
    push bx
    sub ax, 7
    mov cx, 14
    mov dx, 24
    mov si, C_CARB
    call fillbox
    pop bx
    pop ax
    
    ; Red stripe
    push ax
    push bx
    sub ax, 2
    mov cx, 4
    mov dx, 24
    mov si, C_CARS
    call fillbox
    pop bx
    pop ax
    
    ; Windshield
    push ax
    push bx
    sub ax, 4
    add bx, 5
    mov cx, 8
    mov dx, 5
    mov si, C_LBLUE
    call fillbox
    pop bx
    pop ax
    
    ; Front
    push ax
    push bx
    sub ax, 5
    mov cx, 10
    mov dx, 3
    mov si, C_WHITE
    call fillbox
    pop bx
    pop ax
    
    ; Wheels
    push ax
    push bx
    sub ax, 9
    add bx, 2
    mov cx, 4
    mov dx, 6
    mov si, C_BLACK
    call fillbox
    pop bx
    pop ax
    
    push ax
    push bx
    add ax, 5
    add bx, 2
    mov cx, 4
    mov dx, 6
    mov si, C_BLACK
    call fillbox
    pop bx
    pop ax
    
    push ax
    push bx
    sub ax, 9
    add bx, 16
    mov cx, 4
    mov dx, 6
    mov si, C_BLACK
    call fillbox
    pop bx
    pop ax
    
    push ax
    push bx
    add ax, 5
    add bx, 16
    mov cx, 4
    mov dx, 6
    mov si, C_BLACK
    call fillbox
    pop bx
    pop ax
    
.skipdraw:
    ret

erase_car:
    ; Erase by drawing road color (smaller, more precise area)
    push ax
    push bx
    sub ax, 12
    sub bx, 2
    mov cx, 24
    mov dx, 28
    mov si, C_ROAD
    call fillbox
    pop bx
    pop ax
    ret

; ========================================
; ENEMIES
; ========================================
draw_enemies:
    ; Enemy 1
    cmp byte [e1_on], 0
    je .noe1
    
    ; Erase old position if it was on screen
    mov bx, [e1_prev_y]
    cmp bx, 0                   ; Road now starts at row 0
    jl .skip_erase1
    cmp bx, 200
    jge .skip_erase1
    mov ax, [e1_x]
    call erase_enemy
.skip_erase1:
    
    ; Draw at new position
    mov ax, [e1_x]
    mov bx, [e1_y]
    mov cl, [e1_col]
    call draw_enemy
.noe1:
    
    ; Enemy 2
    cmp byte [e2_on], 0
    je .noe2
    
    ; Erase old position if it was on screen
    mov bx, [e2_prev_y]
    cmp bx, 0
    jl .skip_erase2
    cmp bx, 200
    jge .skip_erase2
    mov ax, [e2_x]
    call erase_enemy
.skip_erase2:
    
    ; Draw at new position
    mov ax, [e2_x]
    mov bx, [e2_y]
    mov cl, [e2_col]
    call draw_enemy
.noe2:
    
    ; Enemy 3
    cmp byte [e3_on], 0
    je .noe3
    
    ; Erase old position if it was on screen
    mov bx, [e3_prev_y]
    cmp bx, 0
    jl .skip_erase3
    cmp bx, 200
    jge .skip_erase3
    mov ax, [e3_x]
    call erase_enemy
.skip_erase3:
    
    ; Draw at new position
    mov ax, [e3_x]
    mov bx, [e3_y]
    mov cl, [e3_col]
    call draw_enemy
.noe3:
    ret

draw_enemy:
    ; ax=x, bx=y, cl=color type
    push cx
    
    ; Select color
    cmp cl, 0
    jne .nc0
    mov si, C_RED
    jmp .drawebody
.nc0:
    cmp cl, 1
    jne .nc1
    mov si, C_BLUE
    jmp .drawebody
.nc1:
    cmp cl, 2
    jne .nc2
    mov si, C_PURPLE
    jmp .drawebody
.nc2:
    mov si, C_CYAN
    
.drawebody:
    push si
    
    ; Body
    push ax
    push bx
    sub ax, 6
    mov cx, 12
    mov dx, 20
    mov si, [esp+4]
    call fillbox
    pop bx
    pop ax
    
    ; Windshield
    push ax
    push bx
    sub ax, 3
    add bx, 12
    mov cx, 6
    mov dx, 4
    mov si, C_DGRAY
    call fillbox
    pop bx
    pop ax
    
    ; Wheels
    push ax
    push bx
    sub ax, 8
    add bx, 2
    mov cx, 3
    mov dx, 5
    mov si, C_BLACK
    call fillbox
    pop bx
    pop ax
    
    push ax
    push bx
    add ax, 5
    add bx, 2
    mov cx, 3
    mov dx, 5
    mov si, C_BLACK
    call fillbox
    pop bx
    pop ax
    
    push ax
    push bx
    sub ax, 8
    add bx, 13
    mov cx, 3
    mov dx, 5
    mov si, C_BLACK
    call fillbox
    pop bx
    pop ax
    
    push ax
    push bx
    add ax, 5
    add bx, 13
    mov cx, 3
    mov dx, 5
    mov si, C_BLACK
    call fillbox
    pop bx
    pop ax
    
    pop si
    pop cx
    ret

erase_enemy:
    ; ax=x, bx=y - always erase
    push ax
    push bx
    sub ax, 10
    sub bx, 2
    mov cx, 22
    mov dx, 24
    mov si, C_ROAD
    call fillbox
    pop bx
    pop ax
    ret

; ========================================
; PICKUPS
; ========================================
draw_pickups:
    ; Fuel
    cmp byte [fuel_on], 0
    je .nofuel
    
    ; Erase old position if it was on screen
    mov bx, [fuel_prev_y]
    cmp bx, 0                   ; Road starts at row 0
    jl .skip_fuel_erase
    cmp bx, 200
    jge .skip_fuel_erase
    mov ax, [fuel_x]
    push ax
    push bx
    sub ax, 5
    sub bx, 6
    mov cx, 12
    mov dx, 14
    mov si, C_ROAD
    call fillbox
    pop bx
    pop ax
.skip_fuel_erase:
    
    ; Draw at new position
    mov ax, [fuel_x]
    mov bx, [fuel_y]
    
    ; Can body
    push ax
    push bx
    sub ax, 4
    sub bx, 5
    mov cx, 8
    mov dx, 12
    mov si, C_GREEN
    call fillbox
    pop bx
    pop ax
    
    ; Highlight
    push ax
    push bx
    sub ax, 2
    sub bx, 3
    mov cx, 2
    mov dx, 8
    mov si, C_LBLUE
    call fillbox
    pop bx
    pop ax
    
.nofuel:
    
    ; Coin
    cmp byte [coin_on], 0
    je .nocoin
    
    ; Erase old position if it was on screen
    mov bx, [coin_prev_y]
    cmp bx, 0                   ; Road starts at row 0
    jl .skip_coin_erase
    cmp bx, 200
    jge .skip_coin_erase
    mov ax, [coin_x]
    push ax
    push bx
    sub ax, 5
    sub bx, 5
    mov cx, 12
    mov dx, 12
    mov si, C_ROAD
    call fillbox
    pop bx
    pop ax
.skip_coin_erase:
    
    ; Draw at new position
    mov ax, [coin_x]
    mov bx, [coin_y]
    
    push ax
    push bx
    sub ax, 4
    sub bx, 4
    mov cx, 8
    mov dx, 8
    mov si, C_YELLOW
    call fillbox
    pop bx
    pop ax
    
    push ax
    push bx
    sub ax, 1
    sub bx, 2
    mov cx, 2
    mov dx, 4
    mov si, C_ORANGE
    call fillbox
    pop bx
    pop ax
    
.nocoin:
    ret

; ========================================
; HUD
; ========================================
draw_hud:
    ; Score background
    mov ax, 5
    mov bx, 5
    mov cx, 75
    mov dx, 14
    mov si, C_BLACK
    call fillbox
    
    ; Score border
    mov ax, 4
    mov bx, 4
    mov cx, 77
    mov dx, 1
    mov si, C_WHITE
    call fillbox
    mov ax, 4
    mov bx, 19
    mov cx, 77
    mov dx, 1
    mov si, C_WHITE
    call fillbox
    mov ax, 4
    mov bx, 4
    mov cx, 1
    mov dx, 16
    mov si, C_WHITE
    call fillbox
    mov ax, 80
    mov bx, 4
    mov cx, 1
    mov dx, 16
    mov si, C_WHITE
    call fillbox
    
    ; Draw "SCORE:" text pixel by pixel (S)
    call draw_score_text
    
    ; Fuel bar background
    mov ax, 235
    mov bx, 5
    mov cx, 80
    mov dx, 12
    mov si, C_DGRAY
    call fillbox
    
    ; Fuel bar fill
    mov ax, [fuel]
    cmp ax, 0
    jle .nofuelbar
    cmp ax, 80
    jbe .fuelok
    mov ax, 80
.fuelok:
    mov cx, ax
    mov ax, 235
    mov bx, 5
    mov dx, 12
    
    ; Color based on level
    mov si, C_GREEN
    cmp word [fuel], 30
    ja .fuelcol
    mov si, C_YELLOW
    cmp word [fuel], 15
    ja .fuelcol
    mov si, C_RED
.fuelcol:
    call fillbox
.nofuelbar:
    
    ; Fuel label
    mov ax, 235
    mov bx, 5
    mov cx, 4
    mov dx, 12
    mov si, C_WHITE
    call fillbox
    
    ; Lives (hearts)
    mov ax, 5
    mov bx, 25
    xor cx, cx
.heartloop:
    cmp cl, [lives]
    jge .heartdone
    
    push ax
    push bx
    push cx
    mov cx, 10
    mov dx, 10
    mov si, C_RED
    call fillbox
    pop cx
    pop bx
    pop ax
    
    ; Heart highlight
    push ax
    push bx
    push cx
    add ax, 2
    add bx, 2
    mov cx, 3
    mov dx, 3
    mov si, C_WHITE
    call fillbox
    pop cx
    pop bx
    pop ax
    
    add ax, 14
    inc cl
    jmp .heartloop
.heartdone:
    
    ; Distance display
    mov ax, 235
    mov bx, 22
    mov cx, 80
    mov dx, 14
    mov si, C_WHITE
    call fillbox
    
    mov ax, 237
    mov bx, 24
    mov cx, 76
    mov dx, 10
    mov si, C_BLACK
    call fillbox
    
    ret

draw_score_text:
    ; Simple score indicator - just colored blocks to show score level
    mov ax, [score]
    shr ax, 4               ; Divide by 16
    cmp ax, 65
    jbe .scoreok
    mov ax, 65
.scoreok:
    cmp ax, 0
    je .noscore
    mov cx, ax
    mov ax, 8
    mov bx, 8
    mov dx, 8
    mov si, C_YELLOW
    call fillbox
.noscore:
    ret

; ========================================
; FILLBOX - ax=x, bx=y, cx=w, dx=h, si=col
; ========================================
fillbox:
    pusha
    push es
    
    mov di, VIDEO_SEG
    mov es, di
    
    ; Basic checks
    cmp cx, 0
    jle .exit
    cmp dx, 0
    jle .exit
    
    ; Clamp negative X
    cmp ax, 0
    jge .xok
    add cx, ax
    xor ax, ax
.xok:
    
    ; Clamp negative Y - adjust height and y position
    cmp bx, 0
    jge .yok
    add dx, bx      ; Reduce height by negative amount
    xor bx, bx      ; Start at y=0
.yok:
    
    ; Check if completely off screen horizontally
    cmp ax, SCREEN_W  
    jge .exit
    
    ; Clamp width to screen
    mov di, ax
    add di, cx
    cmp di, SCREEN_W
    jle .wok
    mov cx, SCREEN_W
    sub cx, ax
.wok:
    
    ; Final width/height check
    cmp cx, 0
    jle .exit
    cmp dx, 0
    jle .exit
    
.rowloop:
    ; Stop if we've reached bottom of screen
    cmp bx, SCREEN_H
    jge .exit
    
    ; Stop if no more rows to draw
    cmp dx, 0
    jle .exit
    
    ; Calculate offset = y*320+x
    push dx
    push ax
    mov ax, bx
    mov di, SCREEN_W
    imul di
    mov di, ax
    pop ax
    add di, ax
    pop dx
    
    ; Draw row
    push ax
    push cx
    mov ax, si
    rep stosb
    pop cx
    pop ax
    
    inc bx
    dec dx
    jmp .rowloop
    
.exit:
    pop es
    popa
    ret

; ========================================
; INPUT
; ========================================
get_input:
    mov byte [inp_left], 0
    mov byte [inp_right], 0
    
    mov ah, 1
    int 0x16
    jz .nokey
    
    mov ah, 0
    int 0x16
    
    cmp al, 27
    je quit_now
    
    cmp ah, 0x4B
    jne .notleft
    mov byte [inp_left], 1
    jmp .nokey
.notleft:
    cmp ah, 0x4D
    jne .notright
    mov byte [inp_right], 1
    jmp .nokey
.notright:
    cmp al, 'a'
    je .setleft
    cmp al, 'A'
    jne .nota
.setleft:
    mov byte [inp_left], 1
    jmp .nokey
.nota:
    cmp al, 'd'
    je .setright
    cmp al, 'D'
    jne .nokey
.setright:
    mov byte [inp_right], 1
    
.nokey:
    ret

quit_now:
    call set_textmode
    mov ax, 0x4C00
    int 0x21

; ========================================
; GAME UPDATE
; ========================================
update_game:
    inc word [ticks]
    inc byte [frames]
    
    ; Move player (smooth - every frame)
    call move_player
    
    ; Update enemies
    call update_enemies
    
    ; Update pickups
    call update_pickups
    
    ; Check collisions
    call check_collisions
    
    ; Check pickups
    call check_pickup_collect
    
    ; Invulnerability timer
    cmp byte [invuln], 0
    je .noinv
    dec byte [invuln]
.noinv:
    
    ; Distance and score
    mov ax, [ticks]
    and ax, 0x0F
    jnz .nodist
    inc word [distance]
    inc word [score]
.nodist:
    
    ; Fuel consumption
    mov ax, [ticks]
    and ax, 0x7F
    jnz .nofueluse
    cmp word [fuel], 0
    je .nofueluse
    dec word [fuel]
.nofueluse:
    
    ; Game over check
    cmp byte [lives], 0
    jbe .setover
    cmp word [fuel], 0
    ja .notover
.setover:
    mov byte [gameover], 1
.notover:
    ret

move_player:
    cmp byte [inp_left], 1
    jne .chkright
    mov ax, [car_x]
    cmp ax, ROAD_L + 12
    jbe .nomove
    sub word [car_x], 3         ; Smooth 3-pixel movement
    jmp .nomove
.chkright:
    cmp byte [inp_right], 1
    jne .nomove
    mov ax, [car_x]
    cmp ax, ROAD_R - 12
    jge .nomove
    add word [car_x], 3         ; Smooth 3-pixel movement
.nomove:
    ret

update_enemies:
    ; Move enemies every frame for smooth movement
    
    ; Enemy 1
    cmp byte [e1_on], 1
    jne .spawne1
    
    ; Save old position
    mov ax, [e1_y]
    mov [e1_prev_y], ax
    
    ; Move to new position
    add word [e1_y], 3
    cmp word [e1_y], 230
    jl .e1ok
    mov byte [e1_on], 0
    add word [score], 10
    jmp .doe2
.e1ok:
    jmp .doe2
    
.spawne1:
    inc byte [spawnt]
    mov al, [spawnt]
    cmp al, [spawndelay]
    jb .doe2
    mov byte [spawnt], 0
    call spawn_e1
    
.doe2:
    cmp byte [e2_on], 1
    jne .spawne2
    
    ; Save old position
    mov ax, [e2_y]
    mov [e2_prev_y], ax
    
    ; Move to new position
    add word [e2_y], 3
    cmp word [e2_y], 230
    jl .e2ok
    mov byte [e2_on], 0
    add word [score], 10
    jmp .doe3
.e2ok:
    jmp .doe3
    
.spawne2:
    mov ax, [ticks]
    and ax, 0x3F
    cmp ax, 25
    jne .doe3
    cmp byte [e1_on], 1
    jne .doe3
    call spawn_e2
    
.doe3:
    cmp byte [e3_on], 1
    jne .spawne3
    
    ; Save old position
    mov ax, [e3_y]
    mov [e3_prev_y], ax
    
    ; Move to new position
    add word [e3_y], 3
    cmp word [e3_y], 230
    jl .e3ok
    mov byte [e3_on], 0
    add word [score], 10
    jmp .enemydone
.e3ok:
    jmp .enemydone
    
.spawne3:
    cmp byte [difficulty], 2
    jb .enemydone
    mov ax, [ticks]
    and ax, 0x7F
    cmp ax, 50
    jne .enemydone
    call spawn_e3
    
.enemydone:
    ; Difficulty increase
    mov ax, [ticks]
    and ax, 0x3FF
    jnz .nodiff
    cmp byte [difficulty], 5
    jae .nodiff
    inc byte [difficulty]
    cmp byte [spawndelay], 35
    jbe .nodiff
    sub byte [spawndelay], 7
.nodiff:
    ret

spawn_e1:
    call random
    and ax, 3
    cmp al, 0
    jne .ne1l0
    mov word [e1_x], LANE1_X
    jmp .e1y
.ne1l0:
    cmp al, 1
    jne .ne1l1
    mov word [e1_x], LANE2_X
    jmp .e1y
.ne1l1:
    mov word [e1_x], LANE3_X
.e1y:
    mov word [e1_y], -25
    mov word [e1_prev_y], -25
    mov byte [e1_on], 1
    call random
    and al, 3
    mov [e1_col], al
    ret

spawn_e2:
    call random
    and ax, 3
    cmp al, 0
    jne .ne2l0
    mov word [e2_x], LANE1_X
    jmp .e2y
.ne2l0:
    cmp al, 1
    jne .ne2l1
    mov word [e2_x], LANE2_X
    jmp .e2y
.ne2l1:
    mov word [e2_x], LANE3_X
.e2y:
    mov word [e2_y], -25
    mov word [e2_prev_y], -25
    mov byte [e2_on], 1
    call random
    and al, 3
    mov [e2_col], al
    ret

spawn_e3:
    call random
    and ax, 3
    cmp al, 0
    jne .ne3l0
    mov word [e3_x], LANE1_X
    jmp .e3y
.ne3l0:
    cmp al, 1
    jne .ne3l1
    mov word [e3_x], LANE2_X
    jmp .e3y
.ne3l1:
    mov word [e3_x], LANE3_X
.e3y:
    mov word [e3_y], -25
    mov word [e3_prev_y], -25
    mov byte [e3_on], 1
    call random
    and al, 3
    mov [e3_col], al
    ret

update_pickups:
    ; Fuel
    cmp byte [fuel_on], 1
    jne .spawnfuel
    
    ; Save old position
    mov ax, [fuel_y]
    mov [fuel_prev_y], ax
    
    ; Move to new position
    add word [fuel_y], 3
    cmp word [fuel_y], 230
    jl .docoin
    mov byte [fuel_on], 0
    jmp .docoin
    
.spawnfuel:
    mov ax, [ticks]
    and ax, 0xFF
    cmp ax, 120
    jne .docoin
    call spawn_fuel
    
.docoin:
    cmp byte [coin_on], 1
    jne .spawncoin
    
    ; Save old position
    mov ax, [coin_y]
    mov [coin_prev_y], ax
    
    ; Move to new position
    add word [coin_y], 3
    cmp word [coin_y], 230
    jl .pickdone
    mov byte [coin_on], 0
    jmp .pickdone
    
.spawncoin:
    mov ax, [ticks]
    and ax, 0x3F
    cmp ax, 20
    jne .pickdone
    call spawn_coin
    
.pickdone:
    ret

spawn_fuel:
    call random
    and ax, 3
    cmp al, 0
    jne .nfl0
    mov word [fuel_x], LANE1_X
    jmp .fy
.nfl0:
    cmp al, 1
    jne .nfl1
    mov word [fuel_x], LANE2_X
    jmp .fy
.nfl1:
    mov word [fuel_x], LANE3_X
.fy:
    mov word [fuel_y], -15
    mov word [fuel_prev_y], -15
    mov byte [fuel_on], 1
    ret

spawn_coin:
    call random
    and ax, 3
    cmp al, 0
    jne .ncl0
    mov word [coin_x], LANE1_X
    jmp .cy
.ncl0:
    cmp al, 1
    jne .ncl1
    mov word [coin_x], LANE2_X
    jmp .cy
.ncl1:
    mov word [coin_x], LANE3_X
.cy:
    mov word [coin_y], -15
    mov word [coin_prev_y], -15
    mov byte [coin_on], 1
    ret

check_collisions:
    cmp byte [invuln], 0
    je .do_check
    jmp .nocoll
    
.do_check:
    ; Enemy 1
    cmp byte [e1_on], 0
    je .chk2
    mov ax, [e1_x]
    mov bx, [e1_y]
    call test_hit
    cmp al, 1
    jne .chk2
    call player_hit
    mov byte [e1_on], 0
    mov ax, [e1_x]
    mov bx, [e1_y]
    call erase_enemy
    
.chk2:
    cmp byte [e2_on], 0
    je .chk3
    mov ax, [e2_x]
    mov bx, [e2_y]
    call test_hit
    cmp al, 1
    jne .chk3
    call player_hit
    mov byte [e2_on], 0
    mov ax, [e2_x]
    mov bx, [e2_y]
    call erase_enemy
    
.chk3:
    cmp byte [e3_on], 0
    je .nocoll
    mov ax, [e3_x]
    mov bx, [e3_y]
    call test_hit
    cmp al, 1
    jne .nocoll
    call player_hit
    mov byte [e3_on], 0
    mov ax, [e3_x]
    mov bx, [e3_y]
    call erase_enemy
    
.nocoll:
    ret

test_hit:
    push cx
    push dx
    mov cx, [car_x]
    mov dx, [car_y]
    sub ax, cx
    cmp ax, -14
    jl .miss
    cmp ax, 14
    jg .miss
    sub bx, dx
    cmp bx, -26
    jl .miss
    cmp bx, 26
    jg .miss
    mov al, 1
    pop dx
    pop cx
    ret
.miss:
    xor al, al
    pop dx
    pop cx
    ret

player_hit:
    dec byte [lives]
    mov byte [invuln], 50
    sub word [fuel], 15
    cmp word [fuel], 0
    jge .fok
    mov word [fuel], 0
.fok:
    ret

check_pickup_collect:
    ; Fuel
    cmp byte [fuel_on], 0
    je .chkcoin
    mov ax, [fuel_x]
    mov bx, [fuel_y]
    call test_hit
    cmp al, 1
    jne .chkcoin
    mov byte [fuel_on], 0
    add word [fuel], 35
    add word [score], 25
    cmp word [fuel], 100
    jbe .chkcoin
    mov word [fuel], 100
    
.chkcoin:
    cmp byte [coin_on], 0
    je .pickdone2
    mov ax, [coin_x]
    mov bx, [coin_y]
    call test_hit
    cmp al, 1
    jne .pickdone2
    mov byte [coin_on], 0
    add word [score], 15
    
.pickdone2:
    ret

random:
    push dx
    mov ah, 0
    int 0x1A
    add [rseed], dx
    mov ax, [rseed]
    xor ax, dx
    ror ax, 1
    add ax, 0x1234
    mov [rseed], ax
    pop dx
    ret

; ========================================
; INTRO SCREEN
; ========================================
show_intro:
    call set_textmode
    
    ; Blue background
    mov ah, 0x06
    xor al, al
    mov bh, 0x1F
    xor cx, cx
    mov dh, 24
    mov dl, 79
    int 0x10
    
    ; Title
    mov dh, 4
    mov dl, 22
    call setcur
    mov si, s_title1
    mov bl, 0x1E
    call prtcol
    
    mov dh, 5
    mov dl, 22
    call setcur
    mov si, s_title2
    mov bl, 0x1F
    call prtcol
    
    mov dh, 6
    mov dl, 22
    call setcur
    mov si, s_title3
    mov bl, 0x1B
    call prtcol
    
    mov dh, 7
    mov dl, 22
    call setcur
    mov si, s_title4
    mov bl, 0x1E
    call prtcol
    
    ; Controls
    mov dh, 10
    mov dl, 32
    call setcur
    mov si, s_ctrl1
    mov bl, 0x1F
    call prtcol
    
    mov dh, 12
    mov dl, 22
    call setcur
    mov si, s_ctrl2
    mov bl, 0x1B
    call prtcol
    
    mov dh, 13
    mov dl, 22
    call setcur
    mov si, s_ctrl3
    call prtcol
    
    ; Goal
    mov dh, 16
    mov dl, 20
    call setcur
    mov si, s_goal
    mov bl, 0x1E
    call prtcol
    
    ; Press key
    mov dh, 20
    mov dl, 23
    call setcur
    mov si, s_press
    mov bl, 0x1C
    call prtcol
    
    mov ah, 0
    int 0x16
    ret

; ========================================
; GAME OVER SCREEN
; ========================================
show_gameover:
    ; Update high score
    mov ax, [score]
    cmp ax, [high_score]
    jbe .nonewhigh
    mov [high_score], ax
    mov byte [frames], 1        ; Flag new high
    jmp .showgo
.nonewhigh:
    mov byte [frames], 0
    
.showgo:
    call set_textmode
    
    ; Red background
    mov ah, 0x06
    xor al, al
    mov bh, 0x4F
    xor cx, cx
    mov dh, 24
    mov dl, 79
    int 0x10
    
    ; Game over
    mov dh, 5
    mov dl, 24
    call setcur
    mov si, s_over1
    mov bl, 0x4E
    call prtcol
    
    ; New high score?
    cmp byte [frames], 1
    jne .nonewmsg
    mov dh, 7
    mov dl, 28
    call setcur
    mov si, s_newhigh
    mov bl, 0x4E
    call prtcol
.nonewmsg:
    
    ; Score
    mov dh, 10
    mov dl, 30
    call setcur
    mov si, s_score
    mov bl, 0x4F
    call prtcol
    mov ax, [score]
    call prtnum
    
    ; Best
    mov dh, 12
    mov dl, 30
    call setcur
    mov si, s_best
    mov bl, 0x4B
    call prtcol
    mov ax, [high_score]
    call prtnum
    
    ; Distance
    mov dh, 14
    mov dl, 30
    call setcur
    mov si, s_dist
    mov bl, 0x4F
    call prtcol
    mov ax, [distance]
    call prtnum
    mov si, s_meters
    call prtcol
    
    ; Play again
    mov dh, 18
    mov dl, 30
    call setcur
    mov si, s_again
    mov bl, 0x4E
    call prtcol
    
.waitkey:
    mov ah, 0
    int 0x16
    cmp al, 'y'
    je .yes
    cmp al, 'Y'
    je .yes
    cmp al, 'n'
    je .no
    cmp al, 'N'
    je .no
    cmp al, 27
    je .no
    jmp .waitkey
.yes:
    mov al, 1
    ret
.no:
    xor al, al
    ret

; ========================================
; INIT
; ========================================
init_game:
    mov word [car_x], 160
    mov word [car_y], 150
    mov word [prev_car_x], 160
    mov word [score], 0
    mov word [distance], 0
    mov word [fuel], 100
    mov byte [lives], 3
    mov byte [gameover], 0
    mov word [ticks], 0
    mov byte [frames], 0
    mov byte [scroll], 0
    mov byte [spawnt], 0
    mov byte [invuln], 0
    mov byte [difficulty], 1
    mov byte [spawndelay], 70
    mov byte [e1_on], 0
    mov word [e1_prev_y], -30
    mov byte [e2_on], 0
    mov word [e2_prev_y], -30
    mov byte [e3_on], 0
    mov word [e3_prev_y], -30
    mov byte [fuel_on], 0
    mov word [fuel_prev_y], -20
    mov byte [coin_on], 0
    mov word [coin_prev_y], -20
    ret

; ========================================
; TEXT UTILS
; ========================================
setcur:
    mov ah, 0x02
    mov bh, 0
    int 0x10
    ret

prtcol:
    pusha
.loop:
    lodsb
    cmp al, 0
    je .done
    mov ah, 0x09
    mov bh, 0
    mov cx, 1
    int 0x10
    mov ah, 0x03
    int 0x10
    inc dl
    mov ah, 0x02
    int 0x10
    jmp .loop
.done:
    popa
    ret

prtnum:
    pusha
    mov bx, 10
    xor cx, cx
.div:
    xor dx, dx
    div bx
    push dx
    inc cx
    test ax, ax
    jnz .div
.prt:
    pop dx
    add dl, '0'
    mov ah, 0x0E
    mov al, dl
    int 0x10
    loop .prt
    popa
    ret