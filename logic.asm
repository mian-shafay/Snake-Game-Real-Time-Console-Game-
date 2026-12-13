; ============================================================
; logic.asm  -  Snake Game (P-01, Group 1)
; Member: Muhammad Shafay
; Role:   Core Logic & Algorithms
; Snake movement, collisions, food placement, levels and obstacles.
; Shared constants, macros and declarations: snake.inc
; ============================================================

INCLUDE snake.inc

.code

; ------------------------------------------------------------
; MoveSnake
; Erases the tail cell, shifts every segment of one snake one place
; toward the tail, copies nextDir into dir, then moves the head one
; cell in that direction (1 column or 1 half-row).
; Receives: EBX = player (0 or 1); snakeX, snakeY, snakeLen, nextDir
; Returns:  tailX[EBX], tailY[EBX] = old tail position;
;           dir[EBX] updated; snake arrays updated
; ------------------------------------------------------------
MoveSnake PROC
    push eax
    push ecx
    push edx
    push esi
    push edi

    mSnakeBase edi                ; EDI = start of this player's row
    movzx ecx, snakeLen[ebx]
    dec ecx                       ; ECX = index of the tail
    mov dl, snakeX[edi + ecx]
    mov dh, snakeY[edi + ecx]
    mov tailX[ebx], dl
    mov tailY[ebx], dh
    call EraseCell                ; clear the old tail cell

L8:
    cmp ecx, 0
    je L9
    lea esi, [edi + ecx]          ; ESI = row + segment
    mov al, snakeX[esi - 1]
    mov snakeX[esi], al
    mov al, snakeY[esi - 1]
    mov snakeY[esi], al
    dec ecx
    jmp L8
L9:
    mov al, nextDir[ebx]
    mov dir[ebx], al
    cmp al, DIR_RIGHT
    jne L10
    inc snakeX[edi]
    jmp L14
L10:
    cmp al, DIR_LEFT
    jne L11
    dec snakeX[edi]
    jmp L14
L11:
    cmp al, DIR_UP
    jne L12
    dec snakeY[edi]
    jmp L14
L12:
    inc snakeY[edi]
L14:
    pop edi
    pop esi
    pop edx
    pop ecx
    pop eax
    ret
MoveSnake ENDP

; ------------------------------------------------------------
; CheckCollision
; Checks whether one snake's new head hit a wall, or a cell that
; is already taken in the board array (either snake's body or an
; obstacle). Empty and food cells are safe. Tails were erased by
; MoveSnake first, so a snake may follow a tail.
; Receives: EBX = player (0 or 1); snakeX, snakeY, board
; Returns:  crashed[EBX] = 1 and EAX = 1 on a collision,
;           otherwise EAX = 0
; ------------------------------------------------------------
CheckCollision PROC
    push edx
    push esi
    push edi

    mSnakeBase edi
    movzx eax, snakeX[edi]
    cmp eax, BOARD_LEFT
    jle L20
    cmp eax, BOARD_RIGHT
    jge L20
    movzx eax, snakeY[edi]
    cmp eax, PLAY_TOP_Y
    jl L20
    cmp eax, PLAY_BOTTOM_Y
    jg L20

    mov dl, snakeX[edi]
    mov dh, snakeY[edi]
    mBoardIndex esi               ; ESI = Y * BOARD_COLS + X
    mov al, board[esi]
    cmp al, EMPTY_COLOR
    je L22
    cmp al, FOOD_COLOR
    je L22
L20:
    mov crashed[ebx], 1
    mov eax, 1
    jmp L23
L22:
    mov eax, 0
L23:
    pop edi
    pop esi
    pop edx
    ret
CheckCollision ENDP

; ------------------------------------------------------------
; CheckHeadOn
; In two-player mode, if both new heads are on the same cell,
; both snakes crash (a draw). The board check cannot see this,
; because new heads are not drawn yet.
; Receives: playerCount, snakeX, snakeY (global variables)
; Returns:  crashed[0] and crashed[1] may be set to 1
; ------------------------------------------------------------
CheckHeadOn PROC
    push eax

    cmp playerCount, 2
    jne L150
    mov al, snakeX[0]
    cmp al, snakeX[MAX_LEN]       ; P2 head = row 1, column 0
    jne L150
    mov al, snakeY[0]
    cmp al, snakeY[MAX_LEN]
    jne L150
    mov crashed[0], 1
    mov crashed[1], 1
L150:
    pop eax
    ret
CheckHeadOn ENDP

; ------------------------------------------------------------
; RandomEmptyCell
; Picks random cells inside the board until it finds one that is
; empty in the board array (no snake, food or obstacle on it).
; Receives: board (global variable)
; Returns:  DL = X, DH = Y of an empty game cell
; ------------------------------------------------------------
RandomEmptyCell PROC
    push eax
    push esi

L140:
    mov eax, PLAY_WIDTH
    call RandomRange
    add eax, BOARD_LEFT + 1
    mov dl, al
    mov eax, PLAY_HEIGHT
    call RandomRange
    add eax, PLAY_TOP_Y
    mov dh, al
    mBoardIndex esi
    cmp board[esi], EMPTY_COLOR
    jne L140

    pop esi
    pop eax
    ret
RandomEmptyCell ENDP

; ------------------------------------------------------------
; PlaceFood
; Puts the food on a random empty cell and draws it.
; Receives: board (global variable)
; Returns:  foodX, foodY set and drawn
; ------------------------------------------------------------
PlaceFood PROC
    push edx

    call RandomEmptyCell
    mov foodX, dl
    mov foodY, dh
    call DrawFood

    pop edx
    ret
PlaceFood ENDP

; ------------------------------------------------------------
; CheckFood
; If this player's head is on the food, grows the snake by one at
; its old tail (only if that cell is still empty), adds 10 to the
; player's score, updates level/HUD and places new food.
; Receives: EBX = player (0 or 1); snakeX, snakeY, foodX, foodY,
;           tailX, tailY
; Returns:  snakeLen[EBX], score[EBX], level may change
; ------------------------------------------------------------
CheckFood PROC
    push eax
    push edx
    push esi
    push edi

    mSnakeBase edi
    mov al, snakeX[edi]
    cmp al, foodX
    jne L28
    mov al, snakeY[edi]
    cmp al, foodY
    jne L28

    cmp snakeLen[ebx], MAX_LEN
    jae L29
    mov dl, tailX[ebx]
    mov dh, tailY[ebx]
    mBoardIndex esi
    cmp board[esi], EMPTY_COLOR   ; the other snake may have moved in
    jne L29
    movzx eax, snakeLen[ebx]
    add eax, edi                  ; EAX = row + new last segment
    mov snakeX[eax], dl
    mov snakeY[eax], dh
    inc snakeLen[ebx]
    movzx eax, bodyColor[ebx]     ; MoveSnake erased this cell; the
    call DrawCell                 ; snake grew into it, so repaint it
L29:
    add score[ebx * 4], 10        ; scaled index: DWORD array
    call UpdateLevel
    call DrawHUD
    call PlaceFood
L28:
    pop edi
    pop esi
    pop edx
    pop eax
    ret
CheckFood ENDP

; ------------------------------------------------------------
; UpdateLevel
; Raises the level every 50 points of combined score, speeds the
; game up by lowering delayValue by DELAY_STEP (down to DELAY_MIN),
; and creates obstacles at level 3.
; Receives: score, nextLevelScore, level, delayValue
; Returns:  level, nextLevelScore, delayValue updated
; ------------------------------------------------------------
UpdateLevel PROC
    push eax

L30:
    mov eax, score[0]
    add eax, score[4]             ; combined score (P2 is 0 in one-player)
    cmp eax, nextLevelScore
    jb L31
    inc level
    add nextLevelScore, 50
    cmp level, 3
    jne L76
    call CreateObstacles
L76:
    cmp delayValue, DELAY_MIN + DELAY_STEP
    jb L38
    sub delayValue, DELAY_STEP
L38:
    jmp L30
L31:
    pop eax
    ret
UpdateLevel ENDP

; ------------------------------------------------------------
; CreateObstacles
; Creates eight obstacles on random empty cells (never on a snake,
; the food or another obstacle) and draws each one.
; Receives: board (global variable)
; Returns:  obstacleX, obstacleY, obstacleLen filled
; ------------------------------------------------------------
CreateObstacles PROC
    push eax
    push edx
    push esi

    mov obstacleLen, 0
L77:
    cmp obstacleLen, 8
    jae L82
    call RandomEmptyCell
    movzx esi, obstacleLen
    mov obstacleX[esi], dl
    mov obstacleY[esi], dh
    mov eax, OBSTACLE_COLOR
    call DrawCell                 ; stored in board, so the next one avoids it
    inc obstacleLen
    jmp L77
L82:
    pop esi
    pop edx
    pop eax
    ret
CreateObstacles ENDP

END
