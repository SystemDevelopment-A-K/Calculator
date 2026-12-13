; Author: Alex Káčerík
; Version: 1.0.6
; Description: Assembly calculator with a 4x4 keyboard and three 7-segment displays: add, subtract, multiply, divide (0-255).

; Štruktúra vnútornej pamäte:
; [0]: zadávané číslo
; [1]: prvý operand
; [2]: operátor
; [3]: chyba (ak nejaká v programe nastala)
; [4]: flag pre nové číslo

; Tabuľka segmentov
; index: číslica
BYTE 0xC0 ; 0
BYTE 0xF9 ; 1
BYTE 0xA4 ; 2
BYTE 0xB0 ; 3
BYTE 0x99 ; 4
BYTE 0x92 ; 5
BYTE 0x82 ; 6
BYTE 0xF8 ; 7
BYTE 0x80 ; 8
BYTE 0x90 ; 9
BYTE 0xBF ; 10 = pomlčka (je špeciálna pre chybový stav)

nastavPociatocnyStav:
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

hlavnyCyklus:
    cal zobrazitVystup

cakajKlavesu:
    cal citajKlavesu
    cmi A, 0xFF
    je cakajKlavesu

    mvi B, 3
    mvi D, 0
    str B, D

    cmi A, 10
    jl spracujCislo

    cmi A, 10
    je operaciaScitavania
    cmi A, 11
    je operaciaOdcitavania
    cmi A, 12
    je operaciaNasobenia
    cmi A, 13
    je operaciaDelenia
    cmi A, 14
    je vyhodnotVysledok

    jmp vynulujVsetko

cakajUvolnenieKlavesy:
    cal citajKlavesu
    cmi A, 0xFF
    jne cakajUvolnenieKlavesy
    jmp hlavnyCyklus

citajKlavesu:
    inn A, 1110b
    ani A, 0x0F
    cmi A, 0x0F
    jne prvyRiadok

    inn A, 1101b
    ani A, 0x0F
    cmi A, 0x0F
    jne druhyRiadok

    inn A, 1011b
    ani A, 0x0F
    cmi A, 0x0F
    jne tretiRiadok

    inn A, 0111b
    ani A, 0x0F
    cmi A, 0x0F
    jne stvrtyRiadok

    mvi A, 0xFF
    ret

prvyRiadok:
    mvi C, 0
    jmp najdiStlpec

druhyRiadok:
    mvi C, 4
    jmp najdiStlpec

tretiRiadok:
    mvi C, 8
    jmp najdiStlpec

stvrtyRiadok:
    mvi C, 12

najdiStlpec:
    mvi D, 0

sluckaHladaniaStlpca:
    mov B, A
    ani B, 1
    je stlpecNajdeny
    shr A, 1
    inc D
    jmp sluckaHladaniaStlpca

stlpecNajdeny:
    add C, D
    mov A, C
    ret

spracujCislo:
    mov D, A

    mvi B, 4
    ldr C, B

    cmi C, 0
    je pridajCislicu

    mvi A, 0

    mvi B, 0
    str B, A
    mvi B, 4
    str B, A

pridajCislicu:
    mvi B, 0
    ldr A, B
    cmi A, 26
    jge vynechajCislicu

    mov B, A

    shl A, 3
    shl B, 1
    add A, B
    add A, D
    jcy vynechajCislicu

    mvi B, 0
    str B, A

vynechajCislicu:
    jmp cakajUvolnenieKlavesy

operaciaScitavania:
    mvi C, 1
    jmp ulozOperaciu

operaciaOdcitavania:
    mvi C, 2
    jmp ulozOperaciu

operaciaNasobenia:
    mvi C, 3
    jmp ulozOperaciu

operaciaDelenia:
    mvi C, 4

ulozOperaciu:
    mvi B, 0
    ldr A, B

    mvi B, 1
    str B, A

    mvi B, 2
    str B, C

    mvi A, 1
    mvi B, 4
    str B, A
    jmp cakajUvolnenieKlavesy

vynulujVsetko:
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
    jmp cakajUvolnenieKlavesy

vyhodnotVysledok:
    mvi B, 2
    ldr C, B
    cmi C, 0
    je cakajUvolnenieKlavesy

    mvi B, 1
    ldr A, B

    mvi B, 0
    ldr D, B
    mov B, D

    cmi C, 1
    je pocitajScitanie
    cmi C, 2
    je pocitajOdcitanie
    cmi C, 3
    je pocitajNasobanie

    jmp pocitajDelenie

pocitajScitanie:
    add A, B
    jcy chybnyVypocet
    jmp uspesnyVypocet

pocitajOdcitanie:
    sub A, B
    jcy chybnyVypocet
    jmp uspesnyVypocet

pocitajNasobanie:
    mov C, A
    mvi A, 0
    cmi B, 0
    je uspesnyVypocet

sluckaNasobenia:
    add A, C
    jcy chybnyVypocet
    dec B
    jnz sluckaNasobenia
    jmp uspesnyVypocet

pocitajDelenie:
    cmi B, 0
    je chybnyVypocet
    mvi D, 0

sluckaDelenia:
    cmp A, B
    jl ukonciDelenie
    sub A, B
    inc D
    jmp sluckaDelenia

ukonciDelenie:
    mov A, D

uspesnyVypocet:
    mvi B, 0
    str B, A

    mvi A, 0
    mvi B, 2
    str B, A

    mvi A, 1
    mvi B, 4
    str B, A
    jmp cakajUvolnenieKlavesy

chybnyVypocet:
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
    jmp cakajUvolnenieKlavesy

zobrazitVystup:
    mvi B, 3
    ldr A, B
    cmi A, 0
    jne zobrazChybu

    mvi B, 0
    ldr A, B
    mvi B, 0

stovky:
    cmi A, 100
    jl desiatky
    sbi A, 100
    inc B
    jmp stovky

desiatky:
    mvi C, 0

sluckaDesiatky:
    cmi A, 10
    jl zapisSegmenty
    sbi A, 10
    inc C
    jmp sluckaDesiatky

zapisSegmenty:
    mmr D, A
    out 0x60, D
    mmr D, C
    out 0x50, D
    mmr D, B
    out 0x30, D
    ret

zobrazChybu:
    mvi A, 10
    mmr D, A
    out 0x60, D
    out 0x50, D
    out 0x30, D
    ret