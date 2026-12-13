; ============================================================
; main.asm  -  Snake Game (P-01, Group 1)
; Member: Wahaj Hussain
; Role:   Team Lead & Integration
; Program entry, the main game loop and the mode menu.
; Shared constants, macros and declarations: snake.inc
; ============================================================

INCLUDE snake.inc

.code

; ------------------------------------------------------------
; main
; Program entry. Loads the high score, shows the mode menu, then
; runs the game loop: read input, move, check collisions, draw,
; check food, delay. After Game Over, R restarts the same mode,
; M goes back to the menu and Esc exits.
; Receives: nothing
; Returns:  nothing (exits to the operating system)
; ------------------------------------------------------------
main PROC
    call Randomize
    call LoadHighScore
L1:
    call ModeMenu
L4:
    mov score[0], 0
    mov score[4], 0
    mov level, 1
    mov nextLevelScore, 50
    mov delayValue, DELAY_START
    call InitGame
    call Clrscr
    call DrawBorder
    call DrawHUD
    mEachPlayer DrawSnake
    call PlaceFood                ; after the snakes, so food avoids them
L5:
    call ReadInput
    mEachPlayer MoveSnake
    mEachPlayer CheckCollision
    call CheckHeadOn
    mov al, crashed[0]
    or al, crashed[1]
    jnz L19
    mEachPlayer DrawSnakeStep
    mEachPlayer CheckFood
    mov eax, delayValue
    call Delay
    jmp L5
L19:
    call SaveHighScore
    call GameOverScreen
    cmp eax, 1
    je L4
    cmp eax, 2
    je L1
    exit
main ENDP

; ------------------------------------------------------------
; ModeMenu
; Shows the start menu and waits for 1 (one player) or
; 2 (two players).
; Receives: nothing
; Returns:  playerCount = 1 or 2
; ------------------------------------------------------------
ModeMenu PROC
    push eax
    push edx

    call Clrscr
    mov eax, TEXT_COLOR
    call SetTextColor
    mShowMsg titleLabel, 35, 8
    mShowMsg menu1Label, 20, 11
    mShowMsg menu2Label, 20, 12
    mShowMsg menuPrompt, 20, 14
L100:
    call ReadChar
    cmp al, '1'
    je L101
    cmp al, '2'
    jne L100
    mov playerCount, 2
    jmp L102
L101:
    mov playerCount, 1
L102:
    mov eax, NORMAL_COLOR
    call SetTextColor

    pop edx
    pop eax
    ret
ModeMenu ENDP

END main
