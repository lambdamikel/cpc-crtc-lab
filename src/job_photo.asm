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

cnt:    defw 9000                        ; 3 minutes
main:   ei
        xor a : call #BC0E
        ld hl,inks : xor a
mi:     push af : push hl : ld b,(hl) : ld c,b : call #BC32 : pop hl : pop af
        inc hl : inc a : cp 16 : jr nz,mi
        ld bc,0 : call #BC38
        ld hl,txt
tx:     ld a,(hl) : inc hl : cp 255 : jr z,txe
        push hl : call #BB5A : pop hl : jr tx
txe:    ld b,25
mw:     push bc : call #BD19 : halt : pop bc : djnz mw
        di
        call sync
frame:  ld hl,lines
line:   defs 28
        ld b,#7F : ld c,(hl) : inc hl : xor a
        out (c),a : out (c),c : ld a,#10 : out (c),a : out (c),c
        defs 5
        ld a,(hl) : or a : jp nz,line
        defs 44
        ld hl,(cnt) : dec hl : ld (cnt),hl : ld a,h : or l
        jp nz,frame
        call normal : ei : ld hl,done : ld bc,4 : ret
done:   defb "done"
inks:   defb 0,26,24,20,17,6,18,2,15,8,9,1,12,4,10,13
txt:    defb 15,2,31,3,10,67,32,82,32,84,32,67,32,32,76,32,65,32,66
        defb 15,1,31,2,12,83,99,104,110,101,105,100,101,114,32,32,67,80,67,32,52,54,52
        defb 15,3,31,5,14,67,82,84,67,32,116,121,112,101,32,48
        defb 15,4,31,1,16,67,108,97,117,100,101,32,38,32,76,97,109,98,100,97,77,105,107,101,108
        defb 255
lines:  defb 84,84,84,84,84,84,84,84,84,84,84,84,84,84,84,84
        defb 84,84,84,84,84,84,84,84,84,84,84,84,84,84,84,84
        defb 84,84,84,84,84,84,84,84,92,92,92,92,76,76,76,78
        defb 78,71,78,78,76,76,76,92,92,92,92,84,92,92,94,94
        defb 78,74,74,67,67,75,67,67,74,74,78,94,94,92,92,84
        defb 86,86,86,86,82,82,82,90,90,89,90,90,82,82,82,86
        defb 86,86,86,84,68,68,85,85,87,83,83,91,91,75,91,91
        defb 83,83,87,85,85,68,68,84,68,68,88,88,93,77,77,79
        defb 79,75,79,79,77,77,93,88,88,68,68,84,84,84,84,84
        defb 84,84,84,84,84,84,84,84,84,84,84,84,84,84,84,84
        defb 84,84,84,84,84,84,84,84,84,84,84,84,84,84,84,84
        defb 84,84,84,84,84,84,84,84,84,84,84,84,84,84,84,84
        defb 84,84,84,84,84,84,84,84,84,84,84,84,84,84,84,84
        defb 84,84,84,84,68,68,88,88,93,77,77,79,79,75,79,79
        defb 77,77,93,88,88,68,68,68,68,85,85,87,83,83,91,91
        defb 75,91,91,83,83,87,85,85,68,68,86,86,86,86,82,82
        defb 82,90,90,89,90,90,82,82,82,86,86,86,86,92,92,94
        defb 94,78,74,74,67,67,75,67,67,74,74,78,94,94,92,92
        defb 92,92,92,92,76,76,76,78,78,71,78,78,76,76,76,92
        defb 92,92,92,84,84,84,84
        defb 0
        save "../build/job_photo.bin",#4000,$-#4000
