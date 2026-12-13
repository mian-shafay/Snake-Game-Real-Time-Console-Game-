; ============================================================
; data.asm  -  Snake Game (P-01, Group 1)
; Member: Falak Humayun Janjua
; Role:   Data Storage, Arrays & File Handling
; All game arrays and variables, board setup and the high score file.
; Shared constants, macros and declarations: snake.inc
; ============================================================

INCLUDE snake.inc

.data
highScoreFile BYTE "highscore.txt",0
highScoreBuffer BYTE 12 DUP(0)
scoreText BYTE 11 DUP(0)
saveErrorLabel BYTE "High score could not be saved.",0
fileHandle DWORD ?
board      BYTE BOARD_SIZE DUP(EMPTY_COLOR)

; Key table searched with REPNE SCASB. Index = player * 4 + direction,
; so player = index SHR 2 and direction = index AND 3.
keyTable   BYTE VK_RIGHT, VK_LEFT, VK_UP, VK_DOWN   ; player 1
           BYTE 'D', 'A', 'W', 'S'                  ; player 2

; Per-player data: one element per player (index 0 = P1, 1 = P2)
playerCount BYTE 1
snakeX     BYTE MAX_PLAYERS * MAX_LEN DUP(0)        ; [player][segment]
snakeY     BYTE MAX_PLAYERS * MAX_LEN DUP(0)        ; [player][segment]
snakeLen   BYTE MAX_PLAYERS DUP(3)
dir        BYTE MAX_PLAYERS DUP(DIR_RIGHT)          ; direction last moved
nextDir    BYTE MAX_PLAYERS DUP(DIR_RIGHT)          ; direction for next move
tailX      BYTE MAX_PLAYERS DUP(?)
tailY      BYTE MAX_PLAYERS DUP(?)
crashed    BYTE MAX_PLAYERS DUP(0)
score      DWORD MAX_PLAYERS DUP(0)
headColor  BYTE P1_HEAD_COLOR, P2_HEAD_COLOR
bodyColor  BYTE P1_BODY_COLOR, P2_BODY_COLOR

obstacleX  BYTE 8 DUP(0)
obstacleY  BYTE 8 DUP(0)
obstacleLen BYTE 0
highScore  DWORD 0
bestScore  DWORD 0
scoreTextLen DWORD 0
level      DWORD 1
nextLevelScore DWORD 50
delayValue DWORD DELAY_START
foodX      BYTE ?
foodY      BYTE ?

.code

; ------------------------------------------------------------
; InitGame
; Clears the board colour map with REP STOSB, clears the
; obstacles and puts each snake at its start position.
; One player: P1 in the centre moving right.
; Two players: P1 on the left moving right, P2 on the right
; moving left, on different rows.
; Receives: playerCount (global variable)
; Returns:  board, snake arrays, dir, nextDir, crashed,
;           obstacleLen initialised
; ------------------------------------------------------------
InitGame PROC
    push eax
    push ebx
    push ecx
    push edx
    push edi

    cld
    mov edi, OFFSET board
    mov ecx, BOARD_SIZE
    mov al, EMPTY_COLOR
    rep stosb                     ; board[0..BOARD_SIZE-1] = EMPTY

    mov obstacleLen, 0
    mov crashed[0], 0
    mov crashed[1], 0

    cmp playerCount, 2
    je L120
    mov ebx, 0                    ; one player: centre, moving right
    mov dl, 40
    mov dh, START_Y
    mov al, DIR_RIGHT
    call SetStartSnake
    jmp L121
L120:
    mov ebx, 0                    ; P1: left side, moving right
    mov dl, 22
    mov dh, START_Y - 6
    mov al, DIR_RIGHT
    call SetStartSnake
    mov ebx, 1                    ; P2: right side, moving left
    mov dl, 57
    mov dh, START_Y + 6
    mov al, DIR_LEFT
    call SetStartSnake
L121:
    pop edi
    pop edx
    pop ecx
    pop ebx
    pop eax
    ret
InitGame ENDP

; ------------------------------------------------------------
; SetStartSnake
; Puts one snake of length 3 on a row. The head is at (DL, DH)
; and the body trails behind it, away from the direction it moves.
; Receives: EBX = player (0 or 1), DL = head X, DH = Y,
;           AL = start direction (DIR_RIGHT or DIR_LEFT)
; Returns:  snakeX, snakeY, snakeLen, dir, nextDir for that player
; ------------------------------------------------------------
SetStartSnake PROC
    push ecx
    push edx
    push edi

    mSnakeBase edi                ; EDI = player * MAX_LEN
    mov dir[ebx], al
    mov nextDir[ebx], al
    mov snakeLen[ebx], 3
    mov ecx, 3
L130:
    mov snakeX[edi], dl
    mov snakeY[edi], dh
    inc edi
    cmp al, DIR_RIGHT
    jne L131
    dec dl                        ; moving right: body to the left
    jmp L132
L131:
    inc dl                        ; moving left: body to the right
L132:
    loop L130

    pop edi
    pop edx
    pop ecx
    ret
SetStartSnake ENDP

; ------------------------------------------------------------
; LoadHighScore
; Reads the high score from highscore.txt (0 if the file is
; missing or empty).
; Receives: nothing
; Returns:  highScore set
; ------------------------------------------------------------
LoadHighScore PROC
    push eax
    push ecx
    push edx

    mov highScore, 0
    mov edx, OFFSET highScoreFile
    call OpenInputFile
    jc L39
    mov fileHandle, eax

    mov eax, fileHandle
    mov edx, OFFSET highScoreBuffer
    mov ecx, 11
    call ReadFromFile
    jc L40
    cmp eax, 0
    je L40
    mov highScoreBuffer[eax], 0
    mov edx, OFFSET highScoreBuffer
    call ParseDecimal32
    mov highScore, eax
    jmp L41
L40:
    mov highScore, 0
L41:
    mov eax, fileHandle
    call CloseFile
L39:
    pop edx
    pop ecx
    pop eax
    ret
LoadHighScore ENDP

; ------------------------------------------------------------
; SaveHighScore
; Takes the best score of this game (the higher of P1 and P2).
; If it beats highScore, writes it to highscore.txt and updates
; highScore. Shows an error message if saving fails.
; Receives: score, highScore (global variables)
; Returns:  bestScore set; highScore may change
; ------------------------------------------------------------
SaveHighScore PROC
    push eax
    push ecx
    push edx

    mov eax, score[0]
    cmp eax, score[4]
    jae L48
    mov eax, score[4]
L48:
    mov bestScore, eax
    cmp eax, highScore
    jbe L42
    call ConvertScoreToText

    mov edx, OFFSET highScoreFile
    call CreateOutputFile
    jc L43
    mov fileHandle, eax
    mov eax, fileHandle
    mov edx, OFFSET scoreText
    mov ecx, scoreTextLen
    call WriteToFile
    jc L44
    cmp eax, scoreTextLen
    jne L44
    mov eax, bestScore
    mov highScore, eax
    call DrawHUD
    jmp L45
L44:
    mov dl, 25
    mov dh, 16
    call Gotoxy
    mov edx, OFFSET saveErrorLabel
    call WriteString
L45:
    mov eax, fileHandle
    call CloseFile
    jmp L42
L43:
    mov dl, 25
    mov dh, 16
    call Gotoxy
    mov edx, OFFSET saveErrorLabel
    call WriteString
L42:
    pop edx
    pop ecx
    pop eax
    ret
SaveHighScore ENDP

; ------------------------------------------------------------
; ConvertScoreToText
; Converts an unsigned number to a decimal string using
; repeated division and the stack.
; Receives: EAX = number to convert
; Returns:  scoreText = digits (null-terminated), scoreTextLen = digit count
; ------------------------------------------------------------
ConvertScoreToText PROC
    push ebx
    push ecx
    push edx
    push edi

    mov ebx, 10
    mov ecx, 0
L46:
    mov edx, 0
    div ebx
    push edx
    inc ecx
    cmp eax, 0
    jne L46

    mov scoreTextLen, ecx
    mov edi, OFFSET scoreText
L47:
    pop eax
    add al, '0'
    mov [edi], al
    inc edi
    loop L47
    mov BYTE PTR [edi], 0

    pop edi
    pop edx
    pop ecx
    pop ebx
    ret
ConvertScoreToText ENDP

END
