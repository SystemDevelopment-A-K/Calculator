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
    je  wait_key
    mvi B, 3
    mvi D, 0
    str B, D

    cmi A, 10
    jl  digit

    cmi A, 10
    je  op_add
    cmi A, 11
    je  op_sub
    cmi A, 12
    je  op_mul
    cmi A, 13
    je  op_div
    cmi A, 14
    je  btn_eq
    jmp btn_clr

released:
    cal read_key
    cmi A, 0xFF
    jne released
    jmp main

; ---- čítanie klávesnice ----
; výstup A: kód klávesy (riadok*4 + stĺpec), alebo 0xFF ak nič nie je stlačené
read_key:
    INN A, 1110b        ; aktívny riadok 1 (kľúče 0-3)
    ANI A, 0x0F         ; DB4-DB7 sú nedefinované
    CMI A, 0x0F
    JNE key_r1          ; nejaký stĺpec je 0 = stlačené
    INN A, 1101b        ; riadok 2 (kľúče 4-7)
    ANI A, 0x0F
    CMI A, 0x0F
    JNE key_r2
    INN A, 1011b        ; riadok 3 (kľúče 8-B)
    ANI A, 0x0F
    CMI A, 0x0F
    JNE key_r3
    INN A, 0111b        ; riadok 4 (kľúče C-F)
    ANI A, 0x0F
    CMI A, 0x0F
    JNE key_r4
    MVI A, 0xFF
    RET
key_r1: MVI C, 0
        JMP key_col
key_r2: MVI C, 4
        JMP key_col
key_r3: MVI C, 8
        JMP key_col
key_r4: MVI C, 12
key_col:                ; nájdi, ktorý bit stĺpcov je 0
    MVI D, 0
kc_loop:
    MOV B, A
    ANI B, 1
    JE  kc_found        ; bit = 0 -> toto je stlačený stĺpec
    SHR A, 1
    INC D
    JMP kc_loop
kc_found:
    ADD C, D            ; kód = základ riadku + stĺpec
    MOV A, C
    RET

; ---- číslica (A = 0..9) ----
digit:
    MOV D, A            ; D = číslica
    MVI B, 4
    LDR C, B            ; C = príznak "nové číslo"
    CMI C, 0
    JE  d_append
    MVI A, 0            ; začni nové číslo
    MVI B, 0
    STR B, A            ; zadávané = 0
    MVI B, 4
    STR B, A            ; príznak = 0
d_append:
    MVI B, 0
    LDR A, B            ; A = zadávané číslo
    CMI A, 26
    JGE d_ignore        ; *10 by preplnilo 255
    MOV B, A
    SHL A, 3            ; A = číslo*8
    SHL B, 1            ; B = číslo*2
    ADD A, B            ; A = číslo*10
    ADD A, D            ; + číslica
    JCY d_ignore        ; presiahlo 255 -> ignoruj
    MVI B, 0
    STR B, A
d_ignore:
    JMP released

; ---- operátory ----
op_add: MVI C, 1
        JMP set_op
op_sub: MVI C, 2
        JMP set_op
op_mul: MVI C, 3
        JMP set_op
op_div: MVI C, 4
set_op:
    MVI B, 0
    LDR A, B
    MVI B, 1
    STR B, A            ; [1] = prvý operand
    MVI B, 2
    STR B, C            ; [2] = operátor
    MVI A, 1
    MVI B, 4
    STR B, A            ; ďalšia číslica začne nové číslo
    JMP released

; ---- zmazanie ----
btn_clr:
    MVI A, 0
    MVI B, 0
    STR B, A
    MVI B, 1
    STR B, A
    MVI B, 2
    STR B, A
    MVI B, 3
    STR B, A
    MVI B, 4
    STR B, A
    JMP released

; ---- výpočet ----
btn_eq:
    MVI B, 2
    LDR C, B            ; C = operátor
    CMI C, 0
    JE  released        ; nič nezadané
    MVI B, 1
    LDR A, B            ; A = prvý operand
    MVI B, 0
    LDR D, B
    MOV B, D            ; B = druhý operand

    CMI C, 1
    JE  c_add
    CMI C, 2
    JE  c_sub
    CMI C, 3
    JE  c_mul
    JMP c_div
c_add:
    ADD A, B
    JCY calc_err        ; súčet > 255
    JMP calc_ok
c_sub:
    SUB A, B
    JCY calc_err        ; A < B
    JMP calc_ok
c_mul:
    MOV C, A            ; C = násobenec
    MVI A, 0            ; A = výsledok
    CMI B, 0
    JE  calc_ok
c_mul_l:
    ADD A, C
    JCY calc_err
    DEC B
    JNZ c_mul_l
    JMP calc_ok
c_div:
    CMI B, 0
    JE  calc_err        ; delenie nulou
    MVI D, 0            ; D = podiel
c_div_l:
    CMP A, B
    JL  c_div_e         ; A < B -> koniec
    SUB A, B
    INC D
    JMP c_div_l
c_div_e:
    MOV A, D
calc_ok:
    MVI B, 0
    STR B, A            ; výsledok sa zobrazí
    MVI A, 0
    MVI B, 2
    STR B, A            ; operátor = žiadny
    MVI A, 1
    MVI B, 4
    STR B, A            ; ďalšia číslica začne nové číslo
    JMP released
calc_err:
    MVI A, 0
    MVI B, 0
    STR B, A
    MVI B, 2
    STR B, A
    MVI B, 4
    STR B, A
    MVI A, 1
    MVI B, 3
    STR B, A            ; chyba = 1
    JMP released

; ---- zobrazenie ----
show:
    MVI B, 3
    LDR A, B
    CMI A, 0
    JNE show_err
    MVI B, 0
    LDR A, B            ; A = hodnota na zobrazenie
    MVI B, 0            ; B = stovky
s_h:
    CMI A, 100
    JL  s_h_end
    SBI A, 100
    INC B
    JMP s_h
s_h_end:
    MVI C, 0            ; C = desiatky
s_t:
    CMI A, 10
    JL  s_t_end
    SBI A, 10
    INC C
    JMP s_t
s_t_end:                ; A = jednotky
    MMR D, A
    OUT 0x60, D         ; jednotky (REG3)
    MMR D, C
    OUT 0x50, D         ; desiatky (REG2)
    MMR D, B
    OUT 0x30, D         ; stovky (REG1)
    RET
show_err:
    MVI A, 10           ; index 10 = pomlčka
    MMR D, A
    OUT 0x60, D
    OUT 0x50, D
    OUT 0x30, D
    RET

; tabuľka segmentov (spoločná anóda, 0 = svieti; index = číslica)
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
BYTE 0xBF   ; 10 = pomlčka