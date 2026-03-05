ORG 0
    ; ---------------------------------------------------------------
    ; MiniSRC Phase 4 Verification Program
    ; Tests: arithmetic, logic, shift, rotate, multiply, divide,
    ;        branching, subroutine call/return, memory, and I/O
    ; ---------------------------------------------------------------

    ; -- Register Initialization --
    ldi R1, 0x2F            ; R1 = 0x2F (47)
    ldi R1, 5(R1)           ; R1 = 0x34 (52)
    ld  R2, 0x70            ; R2 = (0x70) = 0xBE
    ldi R2, -3(R2)          ; R2 = 0xBB (187)
    ld  R0, 4(R2)           ; R0 = (0xBF) = 0x73
    ldi R3, 5               ; R3 = 5
    ldi R4, 0x3C            ; R4 = 0x3C (60)

    ; -- Branch Testing --
    brmi R4, 3              ; R4 is positive → no branch
    ldi R4, 2(R4)           ; R4 = 0x3E (62)
    ld  R5, -2(R4)          ; R5 = (0x3C) → not pre-loaded, depends on mem
    nop
    brpl R2, 2              ; R2 = 0xBB (positive) → branch taken
    ldi R7, 9(R4)           ; skipped
    ldi R8, -2(R7)          ; skipped

; -- Arithmetic & Logic --
arith_tests:
    add R4, R1, R3          ; R4 = 52 + 5 = 57 = 0x39
    addi R5, R0, 0x0C       ; R5 = 0x73 + 0x0C = 0x7F
    neg R6, R5              ; R6 = -0x7F = 0xFFFFFF81
    not R7, R6              ; R7 = ~0xFFFFFF81 = 0x7E
    andi R8, R7, 0x1F       ; R8 = 0x7E & 0x1F = 0x1E
    ori  R9, R8, 0x40       ; R9 = 0x1E | 0x40 = 0x5E
    sub R10, R9, R3         ; R10 = 0x5E - 5 = 0x59
    and R11, R10, R0        ; R11 = 0x59 & 0x73 = 0x51
    or  R12, R3, R0         ; R12 = 5 | 0x73 = 0x77

    ; -- Shift & Rotate --
    shl R13, R11, R3        ; R13 = 0x51 << 5 = 0xA20
    shr R14, R13, R3        ; R14 = 0xA20 >> 5 = 0x51
    shra R15, R6, R3        ; R15 = 0xFFFFFF81 >>> 5 = 0xFFFFFFFC
    ror R1, R0, R3          ; R1 = ror(0x73, 5)
    rol R2, R0, R3          ; R2 = rol(0x73, 5)

    ; -- Memory Store/Load --
    st 0xBF, R10            ; mem[0xBF] = 0x59
    st 0x70(R0), R12        ; mem[0x70 + 0x73] = mem[0xE3] = 0x77

    ; -- Multiply & Divide --
    ldi R5, 11              ; R5 = 11
    ldi R6, 0x0D            ; R6 = 13
    mul R6, R5              ; HI:LO = 143 = 0x00:0x8F
    mfhi R7                 ; R7 = 0x00
    mflo R8                 ; R8 = 0x8F (143)
    div R6, R5              ; 13/11 → LO=1, HI=2
    mfhi R9                 ; R9 = 2  (remainder)
    mflo R10                ; R10 = 1 (quotient)

    ; -- Subroutine Setup --
    ldi R11, 3(R5)          ; R11 = 14
    ldi R12, -2(R6)         ; R12 = 11
    ldi R13, 0x2F0(R8)      ; R13 = 0x37F
    ldi R14, 7(R7)          ; R14 = 7

    ; -- I/O and Loop --
    in R5                   ; Read input port → R5
    st 0x1A0, R5            ; Store input for reload
    ldi R1, 0xD0            ; Loop start address
    ldi R3, 1               ; Decrement value
    ldi R6, 30              ; Loop iterations

display_loop:
    out R5                  ; Display R5 on seven-seg
    ldi R6, -1(R6)          ; Decrement counter
    brzr R6, 9              ; If zero → done
    addi R7, R0, 0x08       ; Delay counter

delay_inner:
    nop
    ldi R7, -1(R7)          ; Decrement delay
    brpl R7, -3             ; Repeat delay if R7 >= 0
    
    shr R5, R5, R3          ; Shift display right
    brpl R5, -9             ; Repeat if R5 > 0
    ld R5, 0x1A0            ; Reload saved input
    jr R1                   ; Jump back to loop

finish:
    nop
    ldi R5, 0x55            ; Final display pattern
    out R5                  ; Show 0x55
    halt                    ; Stop

; -- Subroutine --
sub_calc: ORG 0xD8
    add R8, R0, R15
    add R15, R11, R13       ; R15 = 14 + 0x37F = 0x38D
    sub R14, R12, R14       ; R14 = 11 - 7 = 4
    sub R15, R15, R14       ; R15 = 0x38D - 4 = 0x389
    jr R8                   ; Return

; -- Data Segment --
ORG 0x70
WORD 0xBE
ORG 0xBF
WORD 0x73
ORG 0xF8
WORD 0xFFFF