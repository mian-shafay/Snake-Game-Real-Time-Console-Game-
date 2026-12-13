; ============================================================
; ui.asm  -  Snake Game (P-01, Group 1)
; Member: Hussain Awan
; Role:   Input / Output & User Interface
; Keyboard input, all drawing, the HUD, pause and game over screens.
; Shared constants, macros and declarations: snake.inc
; ============================================================

INCLUDE snake.inc

.data
titleLabel BYTE "S N A K E",0
menu1Label BYTE "1 - One player  (arrow keys)",0
menu2Label BYTE "2 - Two players (P1 arrows, P2 W A S D)",0
menuPrompt BYTE "Press 1 or 2",0
scoreLabel BYTE "Score: ",0
levelLabel BYTE "Level: ",0
highLabel  BYTE "High Score: ",0
p1Label    BYTE "P1: ",0
p2Label    BYTE "P2: ",0
shortHighLabel BYTE "High: ",0
controlsLabel BYTE "P1 arrows   P2 W A S D   P pause",0
pauseLabel BYTE "PAUSED - press any key",0
gameOverLabel BYTE "GAME OVER",0
finalScoreLabel BYTE "Score: ",0
p1ScoreLabel BYTE "P1 score: ",0
p2ScoreLabel BYTE "P2 score: ",0
p1WinsLabel BYTE "PLAYER 1 WINS!",0
p2WinsLabel BYTE "PLAYER 2 WINS!",0
drawLabel   BYTE "DRAW!",0
resultText  DWORD OFFSET p1WinsLabel, OFFSET p2WinsLabel, OFFSET drawLabel
resultColor BYTE P1_HEAD_COLOR, P2_HEAD_COLOR, TEXT_COLOR
restartLabel BYTE "R restart / M menu / Esc exit",0

.code

; ------------------------------------------------------------
; ReadInput
; ReadKey returns only one key per call, so this calls it in a
; loop until no key is waiting (ZF = 1). That way keys pressed
; by both players in the same frame are all handled. P pauses;
; every other key goes to HandleKey.
; Receives: nothing
; Returns:  nextDir may change, for either player
; ------------------------------------------------------------
ReadInput PROC
    push eax
    push ebx                      ; ReadKey changes EBX (key flags)
    push edx
L15:
    call ReadKey
    jz L16                        ; ZF = 1: no more keys waiting

    cmp al, 'p'
    je L36
    cmp al, 'P'
    jne L37
L36:
    call PauseGame
    jmp L15
L37:
    push edx                      ; parameter: DL = virtual key code
    call HandleKey
    jmp L15
L16:
    pop edx
    pop ebx
    pop eax
    ret
ReadInput ENDP

; ------------------------------------------------------------
; HandleKey
; Looks the key up in keyTable with REPNE SCASB. The position found
; gives player = index SHR 2 and direction = index AND 3. The turn
; is ignored if it is the opposite (direction XOR 1) of the way the
; snake last moved, so two quick turns can never reverse it.
; Uses a stack frame: the key code is passed on the stack.
; Receives: [EBP + 8] = virtual key code (low byte)
; Returns:  nextDir[player] may change (removes its parameter
;           with RET 4)
; ------------------------------------------------------------
HandleKey PROC
    push ebp
    mov ebp, esp
    push eax
    push ebx
    push ecx
    push edi

    mov al, [ebp + 8]             ; AL = key to search for
    mov edi, OFFSET keyTable
    mov ecx, KEY_COUNT
    cld
    repne scasb
    jne L170                      ; not one of the 8 game keys

    sub edi, OFFSET keyTable + 1  ; EDI = index of the key found
    mov ebx, edi
    shr ebx, 2                    ; EBX = player (index / 4)
    cmp bl, playerCount
    jae L170                      ; WASD in one-player mode
    and edi, 3                    ; EDI = direction (index MOD 4)

    mov eax, edi
    xor al, 1                     ; AL = opposite direction
    cmp al, dir[ebx]
    je L170                       ; would reverse into the neck
    mov eax, edi
    mov nextDir[ebx], al
L170:
    pop edi
    pop ecx
    pop ebx
    pop eax
    pop ebp
    ret 4
HandleKey ENDP

; ------------------------------------------------------------
; PauseGame
; Shows the pause message, waits for any key, then redraws
; the whole screen.
; Receives: nothing
; Returns:  nothing
; ------------------------------------------------------------
PauseGame PROC
    push eax
    push edx

    mShowMsg pauseLabel, 30, 12
    call ReadChar
    call Clrscr
    call DrawBorder
    call DrawHUD
    call DrawFood
    call DrawObstacles
    mEachPlayer DrawSnake

    pop edx
    pop eax
    ret
PauseGame ENDP

; ------------------------------------------------------------
; DrawBorder
; Draws the board border with '+', '-' and '|' using Gotoxy
; and SetTextColor.
; Receives: BOARD_LEFT/RIGHT/TOP/BOTTOM constants
; Returns:  nothing
; ------------------------------------------------------------
DrawBorder PROC
    push eax
    push ebx
    push ecx
    push edx

    mov eax, 0Ah
    call SetTextColor

    mGotoXY BOARD_LEFT, BOARD_TOP
    mov al, '+'
    call WriteChar
    mov ebx, BOARD_LEFT + 1
    mov ecx, BOARD_RIGHT - BOARD_LEFT - 1
L1:
    mov dh, BOARD_TOP
    mov dl, bl
    call Gotoxy
    mov al, '-'
    call WriteChar
    inc ebx
    loop L1
    mGotoXY BOARD_RIGHT, BOARD_TOP
    mov al, '+'
    call WriteChar

    mGotoXY BOARD_LEFT, BOARD_BOTTOM
    mov al, '+'
    call WriteChar
    mov ebx, BOARD_LEFT + 1
    mov ecx, BOARD_RIGHT - BOARD_LEFT - 1
L2:
    mov dh, BOARD_BOTTOM
    mov dl, bl
    call Gotoxy
    mov al, '-'
    call WriteChar
    inc ebx
    loop L2
    mGotoXY BOARD_RIGHT, BOARD_BOTTOM
    mov al, '+'
    call WriteChar

    mov ebx, BOARD_TOP + 1
    mov ecx, BOARD_BOTTOM - BOARD_TOP - 1
L3:
    mov dh, bl
    mov dl, BOARD_LEFT
    call Gotoxy
    mov al, '|'
    call WriteChar
    mov dh, bl
    mov dl, BOARD_RIGHT
    call Gotoxy
    mov al, '|'
    call WriteChar
    inc ebx
    loop L3

    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
DrawBorder ENDP

; ------------------------------------------------------------
; DrawHUD
; One player: prints score, level and high score on row 1.
; Two players: prints P1 and P2 scores in their snake colours,
; level and high score on row 1, and the controls on row 2.
; Receives: playerCount, score, level, highScore (global variables)
; Returns:  nothing
; ------------------------------------------------------------
DrawHUD PROC
    push eax
    push edx

    cmp playerCount, 2
    je L110

    mov eax, TEXT_COLOR
    call SetTextColor
    mShowMsg scoreLabel, 5, 1
    mov eax, score[0]
    call WriteDec
    mShowMsg levelLabel, 25, 1
    mov eax, level
    call WriteDec
    mShowMsg highLabel, 45, 1
    mov eax, highScore
    call WriteDec
    jmp L111

L110:
    mov eax, P1_HEAD_COLOR
    call SetTextColor
    mShowMsg p1Label, 5, 1
    mov eax, score[0]
    call WriteDec
    mov eax, P2_HEAD_COLOR
    call SetTextColor
    mShowMsg p2Label, 18, 1
    mov eax, score[4]
    call WriteDec
    mov eax, TEXT_COLOR
    call SetTextColor
    mShowMsg levelLabel, 31, 1
    mov eax, level
    call WriteDec
    mShowMsg shortHighLabel, 45, 1
    mov eax, highScore
    call WriteDec
    mov eax, NORMAL_COLOR
    call SetTextColor
    mShowMsg controlsLabel, 5, 2
L111:
    mov eax, NORMAL_COLOR
    call SetTextColor

    pop edx
    pop eax
    ret
DrawHUD ENDP

; ------------------------------------------------------------
; DrawCell
; Sets the colour of one game cell in the board array, then redraws
; the console character that holds it. That character holds two game
; cells (Y even = top half, Y odd = bottom half), so it is printed
; as HALF_BLOCK with text colour = top cell, background = bottom cell.
; Receives: DL = game X (column), DH = game Y (half-row),
;           AL = colour of the cell (0-15)
; Returns:  nothing (all registers preserved)
; ------------------------------------------------------------
DrawCell PROC
    push eax
    push ebx
    push edx
    push esi

    mBoardIndex esi               ; board[Y * BOARD_COLS + X] = colour
    mov board[esi], al

    ; ESI = index of the top cell of this console character
    movzx ebx, dl                 ; EBX = X
    movzx esi, dh
    and esi, 0FFFFFFFEh           ; round Y down to an even number
    imul esi, esi, BOARD_COLS
    add esi, ebx

    movzx eax, board[esi + BOARD_COLS]  ; bottom cell = background
    shl eax, 4
    or al, board[esi]                   ; top cell = foreground
    call SetTextColor

    shr dh, 1                     ; console row = Y / 2
    call Gotoxy
    mov al, HALF_BLOCK
    call WriteChar
    mov eax, NORMAL_COLOR
    call SetTextColor

    pop esi
    pop edx
    pop ebx
    pop eax
    ret
DrawCell ENDP

; ------------------------------------------------------------
; EraseCell
; Clears one game cell (sets it to EMPTY_COLOR and redraws it).
; Receives: DL = game X (column), DH = game Y (half-row)
; Returns:  nothing (all registers preserved)
; ------------------------------------------------------------
EraseCell PROC
    push eax

    mov eax, EMPTY_COLOR
    call DrawCell

    pop eax
    ret
EraseCell ENDP

; ------------------------------------------------------------
; DrawSnake
; Draws every segment of one snake. Segment 0 (the head) uses the
; player's head colour, all others the player's body colour.
; Receives: EBX = player (0 or 1); snakeX, snakeY, snakeLen
; Returns:  nothing
; ------------------------------------------------------------
DrawSnake PROC
    push eax
    push ecx
    push edx
    push esi
    push edi

    mSnakeBase edi                ; EDI = start of this player's row
    movzx ecx, snakeLen[ebx]
    mov esi, 0
L5:
    mov dl, snakeX[edi + esi]     ; base-index addressing: [row + column]
    mov dh, snakeY[edi + esi]
    movzx eax, bodyColor[ebx]
    cmp esi, 0
    jne L6
    movzx eax, headColor[ebx]
L6:
    call DrawCell
    inc esi
    loop L5

    pop edi
    pop esi
    pop edx
    pop ecx
    pop eax
    ret
DrawSnake ENDP

; ------------------------------------------------------------
; DrawSnakeStep
; Redraws only what changed after one move: the new head and
; the old head (now segment 1, repainted as body). MoveSnake
; already erased the old tail. Drawing 2 cells instead of the
; whole snake keeps every frame the same length, so the speed
; set by delayValue does not slow down as the snake grows.
; Receives: EBX = player (0 or 1); snakeX, snakeY
; Returns:  nothing
; ------------------------------------------------------------
DrawSnakeStep PROC
    push eax
    push edx
    push edi

    mSnakeBase edi
    mov dl, snakeX[edi + 1]
    mov dh, snakeY[edi + 1]
    movzx eax, bodyColor[ebx]
    call DrawCell
    mov dl, snakeX[edi]
    mov dh, snakeY[edi]
    movzx eax, headColor[ebx]
    call DrawCell

    pop edi
    pop edx
    pop eax
    ret
DrawSnakeStep ENDP

; ------------------------------------------------------------
; DrawFood
; Draws the food cell at (foodX, foodY).
; Receives: foodX, foodY (global variables)
; Returns:  nothing
; ------------------------------------------------------------
DrawFood PROC
    push eax
    push edx

    mov dl, foodX
    mov dh, foodY
    mov eax, FOOD_COLOR
    call DrawCell

    pop edx
    pop eax
    ret
DrawFood ENDP

; ------------------------------------------------------------
; DrawObstacles
; Draws every obstacle as a gray square.
; Receives: obstacleX, obstacleY, obstacleLen (global variables)
; Returns:  nothing
; ------------------------------------------------------------
DrawObstacles PROC
    push eax
    push ecx
    push edx
    push esi

    movzx ecx, obstacleLen
    cmp ecx, 0
    je L85
    mov esi, 0
L86:
    mov dl, obstacleX[esi]
    mov dh, obstacleY[esi]
    mov eax, OBSTACLE_COLOR
    call DrawCell
    inc esi
    loop L86
L85:
    pop esi
    pop edx
    pop ecx
    pop eax
    ret
DrawObstacles ENDP

; ------------------------------------------------------------
; ShowResult
; Prints who won, in the winner's colour. Uses a stack frame:
; the result code is passed on the stack.
; Receives: [EBP + 8] = result code (RESULT_P1_WINS,
;           RESULT_P2_WINS or RESULT_DRAW)
; Returns:  nothing (removes its parameter with RET 4)
; ------------------------------------------------------------
ShowResult PROC
    push ebp
    mov ebp, esp
    push eax
    push edx
    push esi

    mov esi, [ebp + 8]            ; ESI = result code
    movzx eax, resultColor[esi]
    call SetTextColor
    mGotoXY 30, 15
    mov edx, resultText[esi * 4]  ; scaled index: table of OFFSETs
    call WriteString
    mov eax, NORMAL_COLOR
    call SetTextColor

    pop esi
    pop edx
    pop eax
    pop ebp
    ret 4
ShowResult ENDP

; ------------------------------------------------------------
; GameOverScreen
; Clears the screen and shows Game Over with the final score.
; In two-player mode shows both scores and the winner: the snake
; that did not crash wins; if both crashed it is a draw.
; Waits for R (restart), M (menu) or Esc (exit).
; Receives: playerCount, score, crashed (global variables)
; Returns:  EAX = 1 to restart, 2 for the menu, 0 to exit
; ------------------------------------------------------------
GameOverScreen PROC
    push edx
    call Clrscr

    mov eax, TEXT_COLOR
    call SetTextColor
    mShowMsg gameOverLabel, 30, 10
    cmp playerCount, 2
    je L160
    mShowMsg finalScoreLabel, 30, 12
    mov eax, score[0]
    call WriteDec
    jmp L163

L160:
    mShowMsg p1ScoreLabel, 30, 12
    mov eax, score[0]
    call WriteDec
    mShowMsg p2ScoreLabel, 30, 13
    mov eax, score[4]
    call WriteDec

    mov al, crashed[0]
    and al, crashed[1]
    jz L161
    push RESULT_DRAW              ; both crashed
    jmp L162
L161:
    cmp crashed[0], 1
    jne L164
    push RESULT_P2_WINS           ; only P1 crashed
    jmp L162
L164:
    push RESULT_P1_WINS           ; only P2 crashed
L162:
    call ShowResult

L163:
    mov eax, NORMAL_COLOR
    call SetTextColor
    mShowMsg restartLabel, 25, 17
L32:
    call ReadChar
    cmp al, 'r'
    je L33
    cmp al, 'R'
    je L33
    cmp al, 'm'
    je L36
    cmp al, 'M'
    je L36
    cmp al, 27
    je L34
    jmp L32
L33:
    mov eax, 1
    jmp L35
L36:
    mov eax, 2
    jmp L35
L34:
    mov eax, 0
L35:
    pop edx
    ret
GameOverScreen ENDP

END
