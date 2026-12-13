; ============================================================
; debug.asm  -  Snake Game (P-01, Group 1)
; Member: Faseeh Ur Rahman
; Role:   Testing, Debugging & Report
; Self tests and a debug state display. Not called by the game.
; Shared constants, macros and declarations: snake.inc
; ============================================================

INCLUDE snake.inc

; How to use (for testing only, the game never calls these):
;   - Self tests: add "call RunSelfTests" as the first line of main
;     (before "call Randomize"), build and run. Every test prints
;     PASS or FAIL, then a summary. Press a key to start the game.
;     Remove the line again before handing in.
;   - Live state: add "call DebugDumpState" just after the label L5
;     in main. It prints P1's head, length, direction, level and
;     delay on console row 0 every frame.

.data
dbgHeader    BYTE "--- Snake self tests ---",0
dbgPass      BYTE "  PASS  ",0
dbgFail      BYTE "  FAIL  ",0
dbgSummary   BYTE "Tests passed: ",0
dbgOf        BYTE " of ",0
dbgPressKey  BYTE "Press any key to start the game...",0
dbgHeadLabel BYTE "P1 head ",0
dbgLenLabel  BYTE "  len ",0
dbgDirLabel  BYTE "  dir ",0
dbgLvlLabel  BYTE "  level ",0
dbgDelayLabel BYTE "  delay ",0
dbgPad       BYTE "      ",0

test1Name  BYTE "T1  ConvertScoreToText: 1230 gives text 1230",0
test2Name  BYTE "T2  ConvertScoreToText: 0 gives text 0",0
test3Name  BYTE "T3  HandleKey: reverse key (Left while moving Right) ignored",0
test4Name  BYTE "T4  HandleKey: Up while moving Right is accepted",0
test5Name  BYTE "T5  HandleKey: W A S D ignored in one-player mode",0
test6Name  BYTE "T6  CheckCollision: start position is safe",0
test7Name  BYTE "T7  CheckCollision: head on left wall crashes",0
test8Name  BYTE "T8  CheckCollision: head on obstacle crashes",0
test9Name  BYTE "T9  CheckCollision: head on food is safe",0
test10Name BYTE "T10 UpdateLevel: 50 points gives level 2, faster delay",0
test11Name BYTE "T11 CheckHeadOn: both heads on one cell crash both",0

expText1   BYTE "1230",0
testsRun    DWORD 0
testsPassed DWORD 0

.code

; ------------------------------------------------------------
; ReportTest
; Prints one test result line (PASS or FAIL, then the test name)
; and counts it.
; Receives: EDX = OFFSET of the test name,
;           EAX = 1 if the test passed, 0 if it failed
; Returns:  testsRun, testsPassed updated
; ------------------------------------------------------------
ReportTest PROC
    push eax
    push edx

    inc testsRun
    cmp eax, 1
    jne L200
    inc testsPassed
    mov edx, OFFSET dbgPass
    jmp L201
L200:
    mov edx, OFFSET dbgFail
L201:
    call WriteString
    pop edx                       ; EDX = test name again
    call WriteString
    call Crlf

    pop eax
    ret
ReportTest ENDP

; ------------------------------------------------------------
; RunSelfTests
; Runs automatic tests on the core procedures of the other
; modules and prints PASS / FAIL for each, then a summary.
; Only changes game data that main sets again before every game
; (ModeMenu, InitGame and the score/level reset in main), and
; never touches highScore or the high score file.
; Receives: nothing
; Returns:  nothing (all registers preserved)
; ------------------------------------------------------------
RunSelfTests PROC
    pushad

    call Clrscr
    mov testsRun, 0
    mov testsPassed, 0
    mov edx, OFFSET dbgHeader
    call WriteString
    call Crlf
    call Crlf

    ; T1: 1230 -> "1230", length 4 (compare with REPE CMPSB)
    mov eax, 1230
    call ConvertScoreToText
    mov eax, 0
    cmp scoreTextLen, 4
    jne T1done
    cld
    mov esi, OFFSET scoreText
    mov edi, OFFSET expText1
    mov ecx, 5                    ; 4 digits + null
    repe cmpsb
    jne T1done
    mov eax, 1
T1done:
    mov edx, OFFSET test1Name
    call ReportTest

    ; T2: 0 -> "0", length 1
    mov eax, 0
    call ConvertScoreToText
    mov eax, 0
    cmp scoreTextLen, 1
    jne T2done
    cmp scoreText[0], '0'
    jne T2done
    cmp scoreText[1], 0
    jne T2done
    mov eax, 1
T2done:
    mov edx, OFFSET test2Name
    call ReportTest

    ; T3: moving right, Left key must be ignored
    mov playerCount, 1
    mov dir[0], DIR_RIGHT
    mov nextDir[0], DIR_RIGHT
    push VK_LEFT
    call HandleKey
    mov eax, 0
    cmp nextDir[0], DIR_RIGHT
    jne T3done
    mov eax, 1
T3done:
    mov edx, OFFSET test3Name
    call ReportTest

    ; T4: moving right, Up key is accepted
    push VK_UP
    call HandleKey
    mov eax, 0
    cmp nextDir[0], DIR_UP
    jne T4done
    mov eax, 1
T4done:
    mov edx, OFFSET test4Name
    call ReportTest

    ; T5: one-player mode, W must not change either player
    mov nextDir[0], DIR_RIGHT
    mov nextDir[1], DIR_LEFT
    push 'W'
    call HandleKey
    mov eax, 0
    cmp nextDir[0], DIR_RIGHT
    jne T5done
    cmp nextDir[1], DIR_LEFT
    jne T5done
    mov eax, 1
T5done:
    mov edx, OFFSET test5Name
    call ReportTest

    ; T6: after InitGame the P1 head is on an empty cell
    mov playerCount, 1
    call InitGame
    mov ebx, 0
    call CheckCollision           ; EAX = 0 means no collision
    cmp eax, 0
    mov eax, 0
    jne T6done
    cmp crashed[0], 0
    jne T6done
    mov eax, 1
T6done:
    mov edx, OFFSET test6Name
    call ReportTest

    ; T7: head on the left wall column crashes
    mov snakeX[0], BOARD_LEFT
    mov ebx, 0
    call CheckCollision           ; EAX = 1 means collision
    cmp crashed[0], 1
    je T7done
    mov eax, 0
T7done:
    mov edx, OFFSET test7Name
    call ReportTest

    ; T8: head on an obstacle cell crashes
    call InitGame                 ; head back at (40, START_Y)
    mov board[START_Y * BOARD_COLS + 40], OBSTACLE_COLOR
    mov ebx, 0
    call CheckCollision
    cmp crashed[0], 1
    je T8done
    mov eax, 0
T8done:
    mov edx, OFFSET test8Name
    call ReportTest

    ; T9: head on a food cell is safe
    call InitGame
    mov board[START_Y * BOARD_COLS + 40], FOOD_COLOR
    mov ebx, 0
    call CheckCollision
    cmp eax, 0
    mov eax, 0
    jne T9done
    mov eax, 1
T9done:
    mov edx, OFFSET test9Name
    call ReportTest

    ; T10: 50 points at level 1 -> level 2, delay - DELAY_STEP
    mov score[0], 50
    mov score[4], 0
    mov level, 1
    mov nextLevelScore, 50
    mov delayValue, DELAY_START
    call UpdateLevel
    mov eax, 0
    cmp level, 2
    jne T10done
    cmp nextLevelScore, 100
    jne T10done
    cmp delayValue, DELAY_START - DELAY_STEP
    jne T10done
    mov eax, 1
T10done:
    mov edx, OFFSET test10Name
    call ReportTest

    ; T11: two players, both heads on the same cell -> both crash
    mov playerCount, 2
    call InitGame
    mov al, snakeX[0]
    mov snakeX[MAX_LEN], al       ; put P2's head on P1's head
    mov al, snakeY[0]
    mov snakeY[MAX_LEN], al
    call CheckHeadOn
    mov eax, 0
    cmp crashed[0], 1
    jne T11done
    cmp crashed[1], 1
    jne T11done
    mov eax, 1
T11done:
    mov edx, OFFSET test11Name
    call ReportTest

    ; Leave the data as a fresh game would have it
    mov score[0], 0
    mov score[4], 0
    mov level, 1
    mov nextLevelScore, 50
    mov delayValue, DELAY_START
    mov playerCount, 1
    call InitGame

    ; Summary
    call Crlf
    mov edx, OFFSET dbgSummary
    call WriteString
    mov eax, testsPassed
    call WriteDec
    mov edx, OFFSET dbgOf
    call WriteString
    mov eax, testsRun
    call WriteDec
    call Crlf
    call Crlf
    mov edx, OFFSET dbgPressKey
    call WriteString
    call ReadChar

    popad
    ret
RunSelfTests ENDP

; ------------------------------------------------------------
; DebugDumpState
; Prints player 1's head position, length and direction, the
; level and the frame delay on console row 0 (above the HUD).
; Call it once per frame while debugging.
; Receives: snakeX, snakeY, snakeLen, dir, level, delayValue
; Returns:  nothing (all registers preserved)
; ------------------------------------------------------------
DebugDumpState PROC
    pushad

    mov eax, NORMAL_COLOR
    call SetTextColor
    mGotoXY 0, 0
    mov edx, OFFSET dbgHeadLabel
    call WriteString
    movzx eax, snakeX[0]
    call WriteDec
    mov al, ','
    call WriteChar
    movzx eax, snakeY[0]
    call WriteDec
    mov edx, OFFSET dbgLenLabel
    call WriteString
    movzx eax, snakeLen[0]
    call WriteDec
    mov edx, OFFSET dbgDirLabel
    call WriteString
    movzx eax, dir[0]
    call WriteDec
    mov edx, OFFSET dbgLvlLabel
    call WriteString
    mov eax, level
    call WriteDec
    mov edx, OFFSET dbgDelayLabel
    call WriteString
    mov eax, delayValue
    call WriteDec
    mov edx, OFFSET dbgPad        ; clear digits left from a longer value
    call WriteString

    popad
    ret
DebugDumpState ENDP

END
