; vislib.asm -- for jobs made by tools/visjob.py: shows each register setup for some seconds, with its number on screen
; Technical information sourced from the "Amstrad CPC CRTC Compendium" by Longshot.
        org #4000
        di
        jp main
; sync and normal are the same routines as in evlib.asm
normal: ld hl,crtab : ld bc,#BC00
nr1:    out (c),c : ld a,(hl) : inc hl : inc b : out (c),a : dec b
        inc c : ld a,c : cp 14 : jr nz,nr1
        ret
crtab:  defb 63,40,46,#8E,38,0,25,30,0,7,0,0,#30,0
sync:   call normal
        ld b,#F5
        ld d,4
sy0:    in a,(c) : rra : jr c,sy0
sy1:    in a,(c) : rra : jr nc,sy1
        dec d : jr nz,sy0
sy2:    ld b,#F5
        in a,(c)
        rra
        jr nc,sy3
        ld de,2850
sy4:    dec de : ld a,d : or e : jr nz,sy4
        nop : nop : nop
        jr sy2
sy3:    ld de,2849
sy5:    dec de : ld a,d : or e : jr nz,sy5
        defs 16
        ret
; label: print the string at HL with the firmware, interrupts on for that time only
prtlab: push hl : call normal : pop hl
        ei
        ld a,(hl) : inc hl
lb1:    push af : push hl : ld a,(hl) : call #BB5A : pop hl : pop af
        inc hl : dec a : jr nz,lb1
        di : ret
cnt:    defw 0
marker: defb "done"
main:   ei
        xor a : call #BC0E               ; mode 0
        ld hl,inks : xor a
mi:     push af : push hl : ld b,(hl) : ld c,b : call #BC32 : pop hl : pop af
        inc hl : inc a : cp 16 : jr nz,mi
        ld b,13 : ld c,b : call #BC38    ; border grey
        ; rows 0 and 1, all 8 lines: one colour per byte, 8 bytes repeating
        ld hl,#C000 : ld c,8
pa0:    push hl : ld b,80 : ld de,bytes
pa1:    ld a,(de) : ld (hl),a : inc hl : inc e : ld a,e : and 7 : ld e,a : djnz pa1
        pop hl : ld a,h : add 8 : ld h,a : dec c : jr nz,pa0
        ld b,50
mw:     push bc : call #BD19 : halt : pop bc : djnz mw
        di
