; vislib.asm -- for jobs made by tools/visjob.py: shows each register setup for some seconds, with its number on screen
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

        ld hl,lab0 : call prtlab
        call sync
        ld hl,250 : ld (cnt),hl
        ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,121 : djnz $
fr0:
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,129 : djnz $
        nop
        ld bc,#7F10 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#BC03 : out (c),c
        ld bc,#BD86 : out (c),c
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,148 : djnz $
        nop
        nop
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+84 : out (c),c
        ld bc,#7F00+84 : out (c),c
        nop
        nop
        nop
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,26 : djnz $
        nop
        ld hl,(cnt) : dec hl : ld (cnt),hl : ld a,h : or l
        jp nz,fr0
        ld hl,lab1 : call prtlab
        call sync
        ld hl,250 : ld (cnt),hl
        ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,121 : djnz $
fr1:
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,129 : djnz $
        nop
        ld bc,#7F10 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#BC03 : out (c),c
        ld bc,#BD86 : out (c),c
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,148 : djnz $
        nop
        nop
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        nop
        nop
        nop
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,26 : djnz $
        nop
        ld hl,(cnt) : dec hl : ld (cnt),hl : ld a,h : or l
        jp nz,fr1
        ld hl,lab2 : call prtlab
        call sync
        ld hl,250 : ld (cnt),hl
        ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,121 : djnz $
fr2:
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,129 : djnz $
        nop
        ld bc,#7F10 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#BC03 : out (c),c
        ld bc,#BD8E : out (c),c
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,148 : djnz $
        nop
        nop
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+75 : out (c),c
        ld bc,#7F00+84 : out (c),c
        nop
        nop
        nop
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,26 : djnz $
        nop
        ld hl,(cnt) : dec hl : ld (cnt),hl : ld a,h : or l
        jp nz,fr2
        ld hl,lab3 : call prtlab
        call sync
        ld hl,250 : ld (cnt),hl
        ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,121 : djnz $
fr3:
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,129 : djnz $
        nop
        ld bc,#7F10 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#BC03 : out (c),c
        ld bc,#BD86 : out (c),c
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,148 : djnz $
        nop
        nop
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+76 : out (c),c
        ld bc,#7F00+84 : out (c),c
        nop
        nop
        nop
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,26 : djnz $
        nop
        ld hl,(cnt) : dec hl : ld (cnt),hl : ld a,h : or l
        jp nz,fr3
        ld hl,lab4 : call prtlab
        call sync
        ld hl,250 : ld (cnt),hl
        ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,0 : djnz $ : ld b,121 : djnz $
fr4:
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,129 : djnz $
        nop
        ld bc,#7F10 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#BC03 : out (c),c
        ld bc,#BD86 : out (c),c
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,148 : djnz $
        nop
        nop
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        ld b,12 : djnz $
        nop
        ld bc,#7F00+85 : out (c),c
        ld bc,#7F00+84 : out (c),c
        nop
        nop
        nop
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,26 : djnz $
        nop
        ld hl,(cnt) : dec hl : ld (cnt),hl : ld a,h : or l
        jp nz,fr4
        call normal : ei : ld hl,marker : ld bc,4 : ret
lab0: defb 25,15,1,31,1,5,48,48,32,82,51,61,54,32,98,108,97,99,107,32,32,32,32,32,32,32
lab1: defb 25,15,1,31,1,5,48,49,32,82,51,61,54,32,119,104,105,116,101,32,32,32,32,32,32,32
lab2: defb 25,15,1,31,1,5,48,50,32,82,51,61,49,52,32,119,104,105,116,101,32,32,32,32,32,32
lab3: defb 25,15,1,31,1,5,48,51,32,82,51,61,54,32,114,101,100,32,32,32,32,32,32,32,32,32
lab4: defb 25,15,1,31,1,5,48,52,32,82,51,61,54,32,98,108,117,101,32,32,32,32,32,32,32,32
inks:   defb 0,6,18,2,24,8,20,15,0,3,9,1,12,4,10,13
        align 256
bytes:  defb #C0,#0C,#CC,#30,#F0,#3C,#FC,#03
        save "../build/job_hfly.bin",#4000,$-#4000
