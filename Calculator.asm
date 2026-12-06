; Author: Alex Káčerík
; Version: 1.0.2
; Description: Assembly calculator with a 4x4 keyboard and three 7-segment displays: add, subtract, multiply, divide (0-255).

; štruktúra vnútornej pamäte:
; [0]=zadávané číslo 
; [1]=prvý operand 
; [2]=operátor 
; [3]=chyba 
; [4]=príznak "nové číslo"

init:
    mvi A, 0
    mvi B, 0
    str B, A
    mvi B, 1
    str B, A
    mvi B, 2
    str B, A
    mvi B, 3
    str B, A
    mvi B, 4
    str B, A

main:
    cal show

wait_key:
    cal read_key
    cmi A, 0xFF
    je wait_key
    mvi B, 3
    mvi D, 0
    str B, D

    cmi A, 10
    jl  digit

    cmi A, 10
    je  operation_addition
    cmi A, 11
    je  operation_subtraction
    cmi A, 12
    je  operation_multiplication
    cmi A, 13
    je  operation_division
    cmi A, 14
    je  button_equals

    jmp button_clear

released:
    cal read_key
    cmi A, 0xFF
    jne released
    jmp main

read_key:
    inn A, 1110b
    ani A, 0x0F
    cmi A, 0x0F
    jne key_row_1
    inn A, 1101b
    ani A, 0x0F
    cmi A, 0x0F
    jne key_row_2
    inn A, 1011b
    ani A, 0x0F
    cmi A, 0x0F
    jne key_row_3
    inn A, 0111b
    ani A, 0x0F
    cmi A, 0x0F
    jne key_row_4
    mvi A, 0xFF
    ret

key_row_1:
    mvi C, 0
    jmp key_column

key_row_2:
    mvi C, 4
    jmp key_column

key_row_3:
    mvi C, 8
    jmp key_column

key_row_4:
    mvi C, 12

key_column:
    mvi D, 0

key_column_loop:
    mov B, A
    ani B, 1
    je key_column_found
    shr A, 1
    inc D
    jmp key_column_loop

key_column_found:
    add C, D
    mov A, C
    ret

digit:
    mov D, A
    mvi B, 4
    ldr C, B
    cmi C, 0
    JE  digit_append
    mvi A, 0
    mvi B, 0
    str B, A
    mvi B, 4
    str B, A

digit_append:
    mvi B, 0
    ldr A, B
    cmi A, 26
    jge digit_ignore
    mov B, A
    shl A, 3
    shl B, 1
    add A, B
    add A, D
    jcy digit_ignore
    mvi B, 0
    str B, A

digit_ignore:
    jmp released

operation_addition:
    mvi C, 1
    jmp set_operation

operation_subtraction:
    mvi C, 2
    jmp set_operation

operation_multiplication: 
    mvi C, 3
    jmp set_operation

operation_division: 
    mvi C, 4

set_operation:
    mvi B, 0
    ldr A, B
    mvi B, 1
    str B, A
    mvi B, 2
    str B, C
    mvi A, 1
    mvi B, 4
    str B, A
    jmp released

button_clear:
    mvi A, 0
    mvi B, 0
    str B, A
    mvi B, 1
    str B, A
    mvi B, 2
    str B, A
    mvi B, 3
    str B, A
    mvi B, 4
    str B, A
    jmp released

button_equals:
    mvi B, 2
    ldr C, B
    cmi C, 0
    je  released

    mvi B, 1
    ldr A, B

    mvi B, 0
    ldr D, B
    mov B, D

    cmi C, 1
    je  calculate_addition
    cmi C, 2
    je  calculate_subtraction
    cmi C, 3
    je  calculate_multiplication

    jmp calculate_division

calculate_addition:
    add A, B
    jcy calculation_error
    jmp calculation_success

calculate_subtraction:
    SUB A, B
    jcy calculation_error
    jmp calculation_success

calculate_multiplication:
    mov C, A
    mvi A, 0
    cmi B, 0
    je calculation_success

calculate_multiplication_l:
    add A, C
    jcy calculation_error
    dec B
    jnz calculate_multiplication_l
    jmp calculation_success

calculate_division:
    cmi B, 0
    je calculation_error
    mvi D, 0

calculate_division_l:
    cmp A, B
    jl  calculate_division_exit
    sub A, B
    inc D
    jmp calculate_division_l

calculate_division_exit:
    mov A, D

calculation_success:
    mvi B, 0
    str B, A
    mvi A, 0
    mvi B, 2
    str B, A
    mvi A, 1
    mvi B, 4
    str B, A
    jmp released

calculation_error:
    mvi A, 0
    mvi B, 0
    str B, A
    mvi B, 2
    str B, A
    mvi B, 4
    str B, A
    mvi A, 1
    mvi B, 3
    str B, A
    jmp released

show:
    mvi B, 3
    ldr A, B
    cmi A, 0
    jne show_error
    mvi B, 0
    ldr A, B
    mvi B, 0

show_hundred:
    cmi A, 100
    jl  show_hundred_end
    sbi A, 100
    inc B
    jmp show_hundred

show_hundred_end:
    mvi C, 0

show_tens:
    cmi A, 10
    jl  show_tens_end
    sbi A, 10
    inc C
    jmp show_tens

show_tens_end:
    mmr D, A
    out 0x60, D
    mmr D, C
    out 0x50, D
    mmr D, B
    out 0x30, D
    ret

show_error:
    mvi A, 10
    mmr D, A
    out 0x60, D
    out 0x50, D
    out 0x30, D
    ret

; tabuľka segmentov
; index = číslica
BYTE 0xC0   ; 0
BYTE 0xF9   ; 1
BYTE 0xA4   ; 2
BYTE 0xB0   ; 3
BYTE 0x99   ; 4
BYTE 0x92   ; 5
BYTE 0x82   ; 6
BYTE 0xF8   ; 7
BYTE 0x80   ; 8
BYTE 0x90   ; 9
BYTE 0xBF   ; 10 = pomlčka (pre chybový stav)