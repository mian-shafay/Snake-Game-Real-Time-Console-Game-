; ============================================================
; snake.inc  -  Snake Game 
; Shared include for every .asm file of the project.
; Used to declarations of constants, macros, EXTERNDEF declarations of shared data  
; Holds the constants, macros, EXTERNDEF declarations of shared
; data and PROTO declarations of every procedure, so each module
; can use what the other modules define.
; ============================================================

IFNDEF SNAKE_INC
SNAKE_INC EQU 1

INCLUDE Irvine32.inc

BOARD_LEFT  EQU 5
BOARD_RIGHT EQU 74
BOARD_TOP   EQU 4
BOARD_BOTTOM EQU 23

; Half-block grid. Every console character cell (about 8x16 pixels)
; holds two game cells stacked on top of each other, so one game cell
; is about 8x8 pixels: a small square. Game X = console column.
; Game Y counts half-rows: console row = Y / 2.
; The playable area is inside the border:
;   X from BOARD_LEFT + 1 to BOARD_RIGHT - 1
;   Y from PLAY_TOP_Y to PLAY_BOTTOM_Y
PLAY_TOP_Y    EQU (BOARD_TOP + 1) * 2
PLAY_BOTTOM_Y EQU BOARD_BOTTOM * 2 - 1
PLAY_WIDTH    EQU BOARD_RIGHT - BOARD_LEFT - 1
PLAY_HEIGHT   EQU PLAY_BOTTOM_Y - PLAY_TOP_Y + 1
START_Y       EQU (PLAY_TOP_Y + PLAY_BOTTOM_Y) / 2

; Colour map of the board, one byte per game cell (row-major).
; Every cell drawn with DrawCell is stored here, so the board array
; always says what is on a cell: empty, food, obstacle or a snake.
BOARD_COLS    EQU 80
BOARD_ROWS    EQU 50
BOARD_SIZE    EQU BOARD_COLS * BOARD_ROWS

; Directions. Opposite directions are pairs (0,1) and (2,3), so the
; opposite of a direction is always (direction XOR 1).
DIR_RIGHT EQU 0
DIR_LEFT  EQU 1
DIR_UP    EQU 2
DIR_DOWN  EQU 3

; Snakes. snakeX / snakeY are 2D arrays [player][segment]:
; element (p, i) is at index p * MAX_LEN + i.
MAX_LEN     EQU 200
MAX_PLAYERS EQU 2
KEY_COUNT   EQU 8                ; entries in keyTable

; A console cell is drawn with HALF_BLOCK: its top half uses the
; text colour (top game cell) and its bottom half uses the background
; colour (bottom game cell). Attribute = foreground + background * 16.
HALF_BLOCK     EQU 0DFh          ; ASCII 223, upper half block
; Colours of a single game cell (0-15).
EMPTY_COLOR    EQU 0             ; black
P1_HEAD_COLOR  EQU 0Eh           ; yellow
P1_BODY_COLOR  EQU 0Ah           ; light green
P2_HEAD_COLOR  EQU 0Dh           ; light magenta
P2_BODY_COLOR  EQU 0Bh           ; light cyan
FOOD_COLOR     EQU 0Ch           ; light red
OBSTACLE_COLOR EQU 07h           ; light gray
NORMAL_COLOR   EQU 07h           ; white text on black
TEXT_COLOR     EQU 0Fh           ; bright white text

; Game speed: delay (ms) per frame. Each new level subtracts
; DELAY_STEP until DELAY_MIN is reached (75, 60, 45, 30).
; Steps are 15 ms because Windows Sleep works in about 15 ms ticks.
DELAY_START EQU 75
DELAY_STEP  EQU 15
DELAY_MIN   EQU 30

; Result codes for ShowResult
RESULT_P1_WINS EQU 0
RESULT_P2_WINS EQU 1
RESULT_DRAW    EQU 2

mGotoXY MACRO x, y
    mov dl, x
    mov dh, y
    call Gotoxy
ENDM

mShowMsg MACRO label, x, y
    mGotoXY x, y
    mov edx, OFFSET label
    call WriteString
ENDM

; mSnakeBase: reg = EBX * MAX_LEN, the start of player EBX's row
; in the 2D arrays snakeX / snakeY. reg must be a 32-bit register
; other than EBX.
mSnakeBase MACRO reg
    mov reg, ebx
    imul reg, reg, MAX_LEN
ENDM

; mBoardIndex: reg = DH * BOARD_COLS + DL, the index of game cell
; (X = DL, Y = DH) in the 2D board array. reg must be a 32-bit
; register other than EDX. EDX is not changed.
mBoardIndex MACRO reg
    movzx reg, dh
    imul reg, reg, BOARD_COLS
    push edx
    and edx, 0FFh
    add reg, edx
    pop edx
ENDM

; mEachPlayer: calls procName once for every player in the game,
; with EBX = 0, then EBX = 1 in two-player mode. EBX is preserved.
mEachPlayer MACRO procName
    LOCAL nextPlayer
    push ebx
    mov ebx, 0
nextPlayer:
    call procName
    inc ebx
    cmp bl, playerCount
    jb nextPlayer
    pop ebx
ENDM

; ------------------------------------------------------------
; Shared data. EXTERNDEF makes a variable PUBLIC in the file that
; defines it and EXTERN in every other file that uses it.
; ------------------------------------------------------------

; Text labels (defined in ui.asm)
EXTERNDEF titleLabel:BYTE
EXTERNDEF menu1Label:BYTE
EXTERNDEF menu2Label:BYTE
EXTERNDEF menuPrompt:BYTE
EXTERNDEF scoreLabel:BYTE
EXTERNDEF levelLabel:BYTE
EXTERNDEF highLabel:BYTE
EXTERNDEF p1Label:BYTE
EXTERNDEF p2Label:BYTE
EXTERNDEF shortHighLabel:BYTE
EXTERNDEF controlsLabel:BYTE
EXTERNDEF pauseLabel:BYTE
EXTERNDEF gameOverLabel:BYTE
EXTERNDEF finalScoreLabel:BYTE
EXTERNDEF p1ScoreLabel:BYTE
EXTERNDEF p2ScoreLabel:BYTE
EXTERNDEF p1WinsLabel:BYTE
EXTERNDEF p2WinsLabel:BYTE
EXTERNDEF drawLabel:BYTE
EXTERNDEF resultText:DWORD
EXTERNDEF resultColor:BYTE
EXTERNDEF restartLabel:BYTE

; Game data, arrays and file data (defined in data.asm)
EXTERNDEF highScoreFile:BYTE
EXTERNDEF highScoreBuffer:BYTE
EXTERNDEF scoreText:BYTE
EXTERNDEF saveErrorLabel:BYTE
EXTERNDEF fileHandle:DWORD
EXTERNDEF board:BYTE
EXTERNDEF keyTable:BYTE
EXTERNDEF playerCount:BYTE
EXTERNDEF snakeX:BYTE
EXTERNDEF snakeY:BYTE
EXTERNDEF snakeLen:BYTE
EXTERNDEF dir:BYTE
EXTERNDEF nextDir:BYTE
EXTERNDEF tailX:BYTE
EXTERNDEF tailY:BYTE
EXTERNDEF crashed:BYTE
EXTERNDEF score:DWORD
EXTERNDEF headColor:BYTE
EXTERNDEF bodyColor:BYTE
EXTERNDEF obstacleX:BYTE
EXTERNDEF obstacleY:BYTE
EXTERNDEF obstacleLen:BYTE
EXTERNDEF highScore:DWORD
EXTERNDEF bestScore:DWORD
EXTERNDEF scoreTextLen:DWORD
EXTERNDEF level:DWORD
EXTERNDEF nextLevelScore:DWORD
EXTERNDEF delayValue:DWORD
EXTERNDEF foodX:BYTE
EXTERNDEF foodY:BYTE

; ------------------------------------------------------------
; Procedure prototypes. Procedures are PUBLIC by default; a PROTO
; lets any file CALL a procedure written in another file.
; ------------------------------------------------------------

; main.asm
ModeMenu PROTO

; logic.asm
MoveSnake PROTO
CheckCollision PROTO
CheckHeadOn PROTO
RandomEmptyCell PROTO
PlaceFood PROTO
CheckFood PROTO
UpdateLevel PROTO
CreateObstacles PROTO

; ui.asm
ReadInput PROTO
HandleKey PROTO
PauseGame PROTO
DrawBorder PROTO
DrawHUD PROTO
DrawCell PROTO
EraseCell PROTO
DrawSnake PROTO
DrawSnakeStep PROTO
DrawFood PROTO
DrawObstacles PROTO
ShowResult PROTO
GameOverScreen PROTO

; data.asm
InitGame PROTO
SetStartSnake PROTO
LoadHighScore PROTO
SaveHighScore PROTO
ConvertScoreToText PROTO

; debug.asm
RunSelfTests PROTO
DebugDumpState PROTO
ReportTest PROTO

ENDIF
