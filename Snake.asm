; ==============================================================================
; MASTER KEYPAD CONTROL PANEL (LOCKED TO YOUR PHYSICAL BOARD)
; ==============================================================================
BTN_UP:       EQU 20
BTN_DOWN:     EQU 19
BTN_LEFT:     EQU 27
BTN_RIGHT:    EQU 28
BTN_OK:       EQU 21

; ==============================================================================
; THE CLASSIC GAME DATA MAP (RAM)
; ==============================================================================
SNAKE_X:      EQU 0C000H   ; Snake Body X-Coordinate Array Map
SNAKE_Y:      EQU 0C100H   ; Snake Body Y-Coordinate Array Map

MENU_STATE:   EQU 8F00H
DIFF_STATE:   EQU 8F01H
SCORE_VAL:    EQU 8F02H
KEY:          EQU 8F04H
HEAD_PTR:     EQU 8F05H
TAIL_PTR:     EQU 8F06H
CURR_DIR:     EQU 8F07H
NEXT_DIR:     EQU 8F08H
DIFF_SET:     EQU 8F09H
ACT_APP:      EQU 8F0AH
SEED:         EQU 8F0BH

APP1_X:       EQU 8F0CH
APP1_Y:       EQU 8F0DH
APP2_X:       EQU 8F0EH
APP2_Y:       EQU 8F0FH
APP3_X:       EQU 8F10H
APP3_Y:       EQU 8F11H

; ==============================================================================
        ORG     8034H
        JMP     ISR65

        ORG     8100H
START:
        LXI     SP, 0F000H
        MVI     A, 00001101B
        SIM
        EI

        CALL    INIT_LCD
        CALL    DELAY_MENU

MAIN_MENU:
        CALL    CLEAR_LCD
        CALL    DELAY_MENU

        MVI     H, 00H
        MVI     L, 00H
        CALL    GOTO_XY
        LXI     H, MSG_WEL
        CALL    PRINT_STR

        MVI     A, 00H
        STA     MENU_STATE

MM_RENDER:
        MVI     H, 00H          ; Set X = 0
        MVI     L, 02H          ; Set Y = 2
        CALL    GOTO_XY
        LDA     MENU_STATE
        CPI     00H
        JZ      DRAW_PLAY_SEL
        LXI     H, MSG_PLY_UN
        JMP     PRINT_PLAY
DRAW_PLAY_SEL:
        LXI     H, MSG_PLY_SEL
PRINT_PLAY:
        CALL    PRINT_STR

        MVI     H, 00H          ; Set X = 0
        MVI     L, 03H          ; Set Y = 3
        CALL    GOTO_XY
        LDA     MENU_STATE
        CPI     01H
        JZ      DRAW_WAT_SEL
        LXI     H, MSG_WAT_UN
        JMP     PRINT_WAT
DRAW_WAT_SEL:
        LXI     H, MSG_WAT_SEL
PRINT_WAT:
        CALL    PRINT_STR

MM_INPUT:
        CALL    SCAN
        CPI     0FFH
        JZ      INC_SEED_MM
        
        MOV     B, A
MM_REL:
        CALL    SCAN
        CPI     0FFH
        JNZ     MM_REL
        MOV     A, B

        CPI     BTN_UP
        JZ      MM_TOGGLE
        CPI     BTN_DOWN
        JZ      MM_TOGGLE
        CPI     BTN_LEFT
        JZ      MM_TOGGLE
        CPI     BTN_RIGHT
        JZ      MM_TOGGLE
        CPI     BTN_OK
        JZ      MM_EXECUTE
        JMP     INC_SEED_MM

INC_SEED_MM:
        LDA     SEED
        INR     A
        STA     SEED
        JMP     MM_INPUT

MM_TOGGLE:
        LDA     MENU_STATE
        XRI     01H
        STA     MENU_STATE
        JMP     MM_RENDER

MM_EXECUTE:
        LDA     MENU_STATE
        CPI     01H
        JZ      WATCH_MODE

DIFF_MENU:
        CALL    CLEAR_LCD
        CALL    DELAY_MENU

        MVI     H, 00H
        MVI     L, 00H
        CALL    GOTO_XY
        LXI     H, MSG_SEL
        CALL    PRINT_STR

        MVI     A, 01H
        STA     DIFF_STATE

DIFF_RENDER:
        MVI     H, 00H          ; Set X = 0
        MVI     L, 01H          ; Set Y = 1
        CALL    GOTO_XY
        LDA     DIFF_STATE
        CPI     01H
        JZ      DRAW_EZY_SEL
        LXI     H, MSG_EZY_UN
        JMP     PRINT_EZY
DRAW_EZY_SEL:
        LXI     H, MSG_EZY_SEL
PRINT_EZY:
        CALL    PRINT_STR

        MVI     H, 00H          ; Set X = 0
        MVI     L, 02H          ; Set Y = 2
        CALL    GOTO_XY
        LDA     DIFF_STATE
        CPI     02H
        JZ      DRAW_MED_SEL
        LXI     H, MSG_MED_UN
        JMP     PRINT_MED
DRAW_MED_SEL:
        LXI     H, MSG_MED_SEL
PRINT_MED:
        CALL    PRINT_STR

        MVI     H, 00H          ; Set X = 0
        MVI     L, 03H          ; Set Y = 3
        CALL    GOTO_XY
        LDA     DIFF_STATE
        CPI     03H
        JZ      DRAW_HRD_SEL
        LXI     H, MSG_HRD_UN
        JMP     PRINT_HRD
DRAW_HRD_SEL:
        LXI     H, MSG_HRD_SEL
PRINT_HRD:
        CALL    PRINT_STR

DIFF_INPUT:
        CALL    SCAN
        CPI     0FFH
        JZ      INC_SEED_DF
        
        MOV     B, A
DF_REL:
        CALL    SCAN
        CPI     0FFH
        JNZ     DF_REL
        MOV     A, B
        
        CPI     BTN_UP
        JZ      DIFF_UP
        CPI     BTN_LEFT
        JZ      DIFF_UP
        CPI     BTN_DOWN
        JZ      DIFF_DOWN
        CPI     BTN_RIGHT
        JZ      DIFF_DOWN
        CPI     BTN_OK
        JZ      GAME_INIT
        JMP     INC_SEED_DF

INC_SEED_DF:        
        LDA     SEED
        INR     A
        STA     SEED
        JMP     DIFF_INPUT

DIFF_UP: 
        LDA     DIFF_STATE
        DCR     A
        CPI     00H
        JNZ     SAVE_DIFF_UP
        MVI     A, 03H
SAVE_DIFF_UP:
        STA     DIFF_STATE
        JMP     DIFF_RENDER

DIFF_DOWN: 
        LDA     DIFF_STATE
        INR     A
        CPI     04H
        JNZ     SAVE_DIFF_DN
        MVI     A, 01H
SAVE_DIFF_DN:
        STA     DIFF_STATE
        JMP     DIFF_RENDER

GAME_INIT:
        LDA     DIFF_STATE
        STA     DIFF_SET
        
        MVI     A, 00H
        STA     SCORE_VAL
        
        ; Clear ghost apples from memory
        MVI     A, 0FFH
        STA     APP1_X
        STA     APP2_X
        STA     APP3_X
        STA     NEXT_DIR
        
        MVI     A, 00H
        STA     HEAD_PTR
        STA     TAIL_PTR
        
        MVI     A, BTN_RIGHT
        STA     CURR_DIR

        ; Build the starting single "G" in the Data Map Array
        MVI     B, 0AH    ; X = 10
        MVI     C, 02H    ; Y = 2
        LXI     H, SNAKE_X
        MOV     M, B
        LXI     H, SNAKE_Y
        MOV     M, C

        CALL    CLEAR_LCD
        CALL    DELAY_MENU
        
        ; Draw Initial "G" on screen
        MVI     H, 0AH
        MVI     L, 02H
        CALL    GOTO_XY
        MVI     A, 47H    ; HEX for "G"
        CALL    PUT_CHAR

        CALL    SPAWN_APPLES

GAME_LOOP:
        LDA     NEXT_DIR
        CPI     0FFH
        JZ      UPDATE_SNAKE

        CPI     BTN_UP
        JZ      CHECK_UP
        CPI     BTN_DOWN
        JZ      CHECK_DOWN
        CPI     BTN_LEFT
        JZ      CHECK_LEFT
        CPI     BTN_RIGHT
        JZ      CHECK_RIGHT
        JMP     UPDATE_SNAKE

CHECK_UP:    
        MVI     A, 0FFH
        STA     NEXT_DIR
        LDA     CURR_DIR
        CPI     BTN_DOWN
        JZ      UPDATE_SNAKE
        MVI     A, BTN_UP
        STA     CURR_DIR
        JMP     UPDATE_SNAKE

CHECK_DOWN:  
        MVI     A, 0FFH
        STA     NEXT_DIR
        LDA     CURR_DIR
        CPI     BTN_UP
        JZ      UPDATE_SNAKE
        MVI     A, BTN_DOWN
        STA     CURR_DIR
        JMP     UPDATE_SNAKE

CHECK_LEFT:  
        MVI     A, 0FFH
        STA     NEXT_DIR
        LDA     CURR_DIR
        CPI     BTN_RIGHT
        JZ      UPDATE_SNAKE
        MVI     A, BTN_LEFT
        STA     CURR_DIR
        JMP     UPDATE_SNAKE

CHECK_RIGHT: 
        MVI     A, 0FFH
        STA     NEXT_DIR
        LDA     CURR_DIR
        CPI     BTN_LEFT
        JZ      UPDATE_SNAKE
        MVI     A, BTN_RIGHT
        STA     CURR_DIR
        JMP     UPDATE_SNAKE

UPDATE_SNAKE:
        LXI     H, SNAKE_X
        MVI     D, 00H
        LDA     HEAD_PTR
        MOV     E, A
        DAD     D
        MOV     B, M
        LXI     H, SNAKE_Y
        DAD     D
        MOV     C, M

        LDA     CURR_DIR
        CPI     BTN_UP
        JZ      DO_UP
        CPI     BTN_DOWN
        JZ      DO_DOWN
        CPI     BTN_LEFT
        JZ      DO_LEFT
        CPI     BTN_RIGHT
        JZ      DO_RIGHT
        JMP     CHK_BNDS

DO_UP:
        DCR     C
        JMP     CHK_BNDS
DO_DOWN:
        INR     C
        JMP     CHK_BNDS
DO_LEFT:
        DCR     B
        JMP     CHK_BNDS
DO_RIGHT:
        INR     B

CHK_BNDS:
        MOV     A, B
        CPI     0FFH
        JNZ     CHK_X_MAX
        MVI     B, 13H
        JMP     CHK_Y
CHK_X_MAX:
        CPI     14H
        JC      CHK_Y
        MVI     B, 00H

CHK_Y:
        MOV     A, C
        CPI     0FFH
        JNZ     CHK_Y_MAX
        MVI     C, 03H
        JMP     SELF_LOOP
CHK_Y_MAX:
        CPI     04H
        JC      SELF_LOOP
        MVI     C, 00H

SELF_LOOP:
        LDA     TAIL_PTR
        MOV     E, A
        LDA     HEAD_PTR
        MOV     D, A
SL_LOOP:
        MOV     A, E
        CMP     D
        JZ      SELF_DONE
        PUSH    H
        PUSH    D
        LXI     H, SNAKE_X
        MVI     D, 00H
        DAD     D
        MOV     A, M
        CMP     B
        JNZ     SELF_NEXT
        LXI     H, SNAKE_Y
        DAD     D
        MOV     A, M
        CMP     C
        JZ      GAME_OVER
SELF_NEXT:
        POP     D
        POP     H
        INR     E
        JMP     SL_LOOP
SELF_DONE:

        LDA     APP1_X
        CMP     B
        JNZ     CHK_APP2
        LDA     APP1_Y
        CMP     C
        JNZ     CHK_APP2
        MVI     A, 0FFH
        STA     APP1_X
        JMP     DO_EAT
CHK_APP2:
        LDA     APP2_X
        CMP     B
        JNZ     CHK_APP3
        LDA     APP2_Y
        CMP     C
        JNZ     CHK_APP3
        MVI     A, 0FFH
        STA     APP2_X
        JMP     DO_EAT
CHK_APP3:
        LDA     APP3_X
        CMP     B
        JNZ     NO_EAT
        LDA     APP3_Y
        CMP     C
        JNZ     NO_EAT
        MVI     A, 0FFH
        STA     APP3_X
        JMP     DO_EAT

NO_EAT:
        ; Normal movement: Erase the tail physically from LCD
        PUSH    B
        LDA     TAIL_PTR
        MOV     E, A
        MVI     D, 00H
        LXI     H, SNAKE_X
        DAD     D
        MOV     B, M      ; Get Tail X
        LXI     H, SNAKE_Y
        DAD     D
        MOV     C, M      ; Get Tail Y
        
        MOV     H, B      ; Set LCD X
        MOV     L, C      ; Set LCD Y
        CALL    GOTO_XY
        MVI     A, 20H    ; HEX for " " (Space / Erase)
        CALL    PUT_CHAR

        LDA     TAIL_PTR
        INR     A
        STA     TAIL_PTR
        POP     B
        JMP     MOVE_HEAD

DO_EAT:
        ; Apple Eaten: Skip the tail erase to organically grow by 1
        PUSH    B
        CALL    EAT_APPLE
        POP     B
        ; Falls completely through to MOVE_HEAD, adding +1 to length!

MOVE_HEAD:
        LDA     HEAD_PTR
        INR     A
        STA     HEAD_PTR
        MOV     E, A
        MVI     D, 00H
        LXI     H, SNAKE_X
        DAD     D
        MOV     M, B
        LXI     H, SNAKE_Y
        DAD     D
        MOV     M, C

        MOV     H, B      ; Set LCD X
        MOV     L, C      ; Set LCD Y
        CALL    GOTO_XY
        MVI     A, 47H    ; HEX for "G"
        CALL    PUT_CHAR

        ; Bulletproof Fix: Redraw Apples so the Snake never visually erases them
        CALL    REFRESH_APPLES

        CALL    DELAY_GAME
        JMP     GAME_LOOP

EAT_APPLE:
        LDA     SCORE_VAL
        ADI     01H
        DAA
        STA     SCORE_VAL
        LDA     ACT_APP
        DCR     A
        STA     ACT_APP
        JNZ     SKIP_SPAWN
        CALL    SPAWN_APPLES
SKIP_SPAWN:
        RET

SPAWN_APPLES:
        LDA     DIFF_SET
        STA     ACT_APP
        MOV     D, A
SPWN1:
        CALL    RAND_XY
        MOV     A, B
        STA     APP1_X
        MOV     A, C
        STA     APP1_Y
        MOV     H, B
        MOV     L, C
        CALL    GOTO_XY
        MVI     A, 30H    ; HEX for "0" (Apple)
        CALL    PUT_CHAR
        DCR     D
        JZ      SPWN_DONE
SPWN2:
        CALL    RAND_XY
        MOV     A, B
        STA     APP2_X
        MOV     A, C
        STA     APP2_Y
        MOV     H, B
        MOV     L, C
        CALL    GOTO_XY
        MVI     A, 30H    ; HEX for "0" (Apple)
        CALL    PUT_CHAR
        DCR     D
        JZ      SPWN_DONE
SPWN3:
        CALL    RAND_XY
        MOV     A, B
        STA     APP3_X
        MOV     A, C
        STA     APP3_Y
        MOV     H, B
        MOV     L, C
        CALL    GOTO_XY
        MVI     A, 30H    ; HEX for "0" (Apple)
        CALL    PUT_CHAR
SPWN_DONE:
        RET

REFRESH_APPLES:
        LDA     APP1_X
        CPI     0FFH
        JZ      CHK_R_APP2
        MOV     H, A
        LDA     APP1_Y
        MOV     L, A
        CALL    GOTO_XY
        MVI     A, 30H
        CALL    PUT_CHAR
CHK_R_APP2:
        LDA     APP2_X
        CPI     0FFH
        JZ      CHK_R_APP3
        MOV     H, A
        LDA     APP2_Y
        MOV     L, A
        CALL    GOTO_XY
        MVI     A, 30H
        CALL    PUT_CHAR
CHK_R_APP3:
        LDA     APP3_X
        CPI     0FFH
        JZ      DONE_R_APP
        MOV     H, A
        LDA     APP3_Y
        MOV     L, A
        CALL    GOTO_XY
        MVI     A, 30H
        CALL    PUT_CHAR
DONE_R_APP:
        RET

RAND_XY:
        ; Guaranteed Mathematical Scattering using Prime +37
        LDA     SEED
        ADI     25H       ; +37 (Prime Offset)
        STA     SEED
        MOV     E, A
MOD_X:
        CPI     14H
        JC      DONE_X
        SUI     14H
        JMP     MOD_X
DONE_X:
        MOV     B, A      ; B is Random X (0 to 19)

        LDA     SEED
        RRC
        RRC
        ANI     03H
        MOV     C, A      ; C is Random Y (0 to 3)
        RET

; ==============================================================================
; HYBRID GAME OVER BLINK (SOFTWARE ON + ROM DELAY OFF)
; ==============================================================================
GAME_OVER:
        MVI     E, 03H      ; EXACTLY 3 BLINKS
BLINK_LOOP:
        ; --- PHASE 1: SCORE ON ---
        MVI     D, 06H      ; Outer loop for ON Duration
BLINK_ON_OUTER:
        MVI     C, 0FFH     ; Inner loop for ON Duration
BLINK_ON_INNER:
        CALL    UPDATE_SCORE
        DCR     C
        JNZ     BLINK_ON_INNER
        DCR     D
        JNZ     BLINK_ON_OUTER

        ; --- PHASE 2: SCORE OFF ---
        MVI     A, 00H
        OUT     11H         ; Turn off multiplexer segments
        MVI     A, 0FFH
        OUT     12H         ; Turn off multiplexer pins

        ; Since the LEDs are OFF, we CAN safely use your RST 1 delay!
        CALL    DELAY_MENU  
        CALL    DELAY_MENU  ; Call twice for a nice, dramatic pause

        DCR     E
        JNZ     BLINK_LOOP
        JMP     MAIN_MENU
; ==============================================================================

WATCH_MODE:
        MVI     A, 00H
        STA     SCORE_VAL       ; ENSURE 00 SCORE IN WATCH MODE
        CALL    CLEAR_LCD
        CALL    DELAY_MENU
        
        MVI     H, 09H
        MVI     L, 01H
        CALL    GOTO_XY
        MVI     A, 30H
        CALL    PUT_CHAR
        
        MVI     D, 00H
WATCH_LOOP:
        CALL    SCAN
        CPI     0FFH
        JNZ     MAIN_MENU
        
        MOV     A, D
        SUI     05H
        JP      WM_POS
        ADI     14H
WM_POS:
        MOV     E, A
        MVI     B, 00H
        MOV     C, E
        LXI     H, W_PATH_X
        DAD     B
        MOV     A, M
        PUSH    PSW
        LXI     H, W_PATH_Y
        DAD     B
        MOV     L, M
        POP     PSW
        MOV     H, A
        CALL    GOTO_XY
        MVI     A, 20H    ; Erase Space
        CALL    PUT_CHAR

        MOV     A, D
        MOV     C, A
        MVI     B, 00H
        LXI     H, W_PATH_X
        DAD     B
        MOV     A, M
        PUSH    PSW
        LXI     H, W_PATH_Y
        DAD     B
        MOV     L, M
        POP     PSW
        MOV     H, A
        CALL    GOTO_XY
        MVI     A, 47H    ; Draw 'G'
        CALL    PUT_CHAR

        INR     D
        MOV     A, D
        CPI     14H
        JNZ     WM_SKIP
        MVI     D, 00H
WM_SKIP:
        CALL    DELAY_GAME
        JMP     WATCH_LOOP

ISR65:
        PUSH    PSW
        PUSH    D
        MVI     A, 00001111B
        OUT     00H
        CALL    DELAY_MENU
        MVI     A, 00000110B
        OUT     00H
        CALL    DELAY_MENU
        MVI     A, 00000000B
        OUT     00H
        CALL    DELAY_MENU
        MVI     A, 00001111B
        OUT     00H
        CALL    DELAY_MENU
        MVI     A, 00000110B
        OUT     00H
        CALL    DELAY_MENU
        MVI     A, 00000000B
        OUT     00H
        CALL    DELAY_MENU
        POP     D
        POP     PSW
        EI
        RET

SCAN:
        PUSH    H
        PUSH    B
        PUSH    D
        MVI     C, 06H
        MVI     E, 00H
        MVI     D, 00H
        MVI     A, 0FFH
        STA     KEY
SCAN1:  
        MOV     A, E
        ORI     0F0H
        OUT     12H
        MVI     B, 01H
WAIT1:  
        DCR     B
        JNZ     WAIT1
        IN      10H
        MVI     B, 08H
SHIFT_KEY:
        RAR
        JC      NEXT_KEY
        PUSH    PSW
        MOV     A, D
        STA     KEY
        POP     PSW
NEXT_KEY:
        INR     D
        DCR     B
        JNZ     SHIFT_KEY
        MVI     A, 00H
        INR     E
        DCR     C
        JNZ     SCAN1
        POP     D
        POP     B
        POP     H
        LDA     KEY
        RET

UPDATE_SCORE:
        PUSH    PSW
        PUSH    B
        PUSH    H
        LDA     SCORE_VAL
        ANI     0FH
        MOV     C, A
        MVI     B, 00H
        LXI     H, HEX_TABLE
        DAD     B
        MOV     A, M
        OUT     11H
        MVI     A, 03H
        ORI     0F0H
        OUT     12H
        CALL    FAST_DELAY

        LDA     SCORE_VAL
        RRC
        RRC
        RRC
        RRC
        ANI     0FH
        MOV     C, A
        MVI     B, 00H
        LXI     H, HEX_TABLE
        DAD     B
        MOV     A, M
        OUT     11H
        MVI     A, 02H
        ORI     0F0H
        OUT     12H
        CALL    FAST_DELAY

        MVI     A, 00H
        OUT     11H
        MVI     A, 0FFH
        OUT     12H
        POP     H
        POP     B
        POP     PSW
        RET

FAST_DELAY:
        MVI     B, 10H
FD_LOOP:
        DCR     B
        JNZ     FD_LOOP
        RET

DELAY_MENU:
        PUSH    D
        LXI     D, 0FF01H
        RST     1
        POP     D
        RET

DELAY_GAME:
        PUSH    PSW
        PUSH    B
        PUSH    D
        PUSH    H
        MVI     D, 40H
DG_LOOP:
        CALL    SCAN
        CPI     0FFH
        JZ      DG_NO_KEY
        CPI     BTN_UP
        JZ      DG_SAVE
        CPI     BTN_DOWN
        JZ      DG_SAVE
        CPI     BTN_LEFT
        JZ      DG_SAVE
        CPI     BTN_RIGHT
        JZ      DG_SAVE
        JMP     DG_NO_KEY
DG_SAVE:
        STA     NEXT_DIR
DG_NO_KEY:
        MVI     E, 0AH
SCORE_PUMP:
        CALL    UPDATE_SCORE
        DCR     E
        JNZ     SCORE_PUMP
        DCR     D
        JNZ     DG_LOOP
        POP     H
        POP     D
        POP     B
        POP     PSW
        RET

; ==============================================================================
; HARDWARE BARE-METAL LCD DRIVER
; ==============================================================================
INIT_LCD:
        CALL    LCD_READY
        MVI     A, 38H
        OUT     50H
        CALL    LCD_READY
        MVI     A, 0CH
        OUT     50H
        CALL    CLEAR_LCD
        RET

LCD_READY:
        PUSH    PSW
LR_WAIT:
        IN      52H
        ANI     80H
        JNZ     LR_WAIT
        POP     PSW
        RET

CLEAR_LCD:
        CALL    LCD_READY
        MVI     A, 01H
        OUT     50H
        RET

GOTO_XY:
        CALL    LCD_READY
        MOV     A, L
        CPI     00H
        JZ      ROW_0
        CPI     01H
        JZ      ROW_1
        CPI     02H
        JZ      ROW_2
        CPI     03H
        JZ      ROW_3
        RET
ROW_0:  MOV     A, H
        ADI     80H
        OUT     50H
        RET
ROW_1:  MOV     A, H
        ADI     0C0H
        OUT     50H
        RET
ROW_2:  MOV     A, H
        ADI     94H
        OUT     50H
        RET
ROW_3:  MOV     A, H
        ADI     0D4H
        OUT     50H
        RET

PUT_CHAR:
        CALL    LCD_READY
        OUT     51H
        RET

PRINT_STR:
        MOV     A, M
        CPI     00H
        JZ      PRINT_END
        CALL    PUT_CHAR
        INX     H
        JMP     PRINT_STR
PRINT_END:
        RET

; ==============================================================================
HEX_TABLE:    DB 3FH, 06H, 5BH, 4FH, 66H, 6DH, 7DH, 07H, 7FH, 6FH

W_PATH_X:     DB 06H,07H,08H,09H,0AH,0BH,0CH,0DH,0EH,0EH,0EH,0DH,0CH,0BH,0AH,09H,08H,07H,06H,06H
W_PATH_Y:     DB 01H,01H,01H,01H,01H,01H,01H,01H,01H,02H,03H,03H,03H,03H,03H,03H,03H,03H,03H,02H

MSG_WEL:      DB "WELCOME!", 00H
MSG_PLY_SEL:  DB ">PLAY<", 00H
MSG_PLY_UN:   DB " PLAY ", 00H
MSG_WAT_SEL:  DB ">WATCH<", 00H
MSG_WAT_UN:   DB " WATCH ", 00H
MSG_SEL:      DB "SELECT", 00H
MSG_EZY_SEL:  DB ">EASY<", 00H
MSG_EZY_UN:   DB " EASY ", 00H
MSG_MED_SEL:  DB ">MEDIUM<", 00H
MSG_MED_UN:   DB " MEDIUM ", 00H
MSG_HRD_SEL:  DB ">HARD<", 00H
MSG_HRD_UN:   DB " HARD ", 00H