; job_intro.asm -- made by tools/mkintro.py: opening of the demo video (title, three text pages)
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

cnt:    defw 300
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
        call normal : ei
        ld a,1 : call #BC0E
        ld hl,tinks : xor a
ti:     push af : push hl : ld b,(hl) : ld c,b : call #BC32 : pop hl : pop af
        inc hl : inc a : cp 4 : jr nz,ti
        ld hl,pages : ld b,3
pg:     push bc : push hl : call #BB6C : pop hl            ; clear the window
ty:     push hl : call beat : pop hl
        ld b,2
ty1:    ld a,(hl) : inc hl : cp 255 : jr z,tyend
        push bc : push hl : call chr : pop hl : pop bc : djnz ty1
        jr ty
tyend:  push hl : ld b,225
hold:   push bc : call beat : pop bc : djnz hold
        pop hl : pop bc : djnz pg
        di : call quiet : ei
        ld hl,done : ld bc,4 : ret
; chr: print A; control codes 15 and 31 take their parameters along at once
chr:    cp 15 : jr z,chr1 : cp 31 : jr z,chr2 : jp #BB5A
chr1:   ld b,2 : jr chrn
chr2:   ld b,3
chrn:   pop de : pop hl                  ; return address, text pointer (after the code)
        push bc : push hl : push de : call #BB5A : pop de : pop hl : pop bc : dec b
chrm:   ld a,(hl) : inc hl : push bc : push hl : push de : call #BB5A : pop de : pop hl : pop bc : djnz chrm
        push hl : push de : ret
; beat: wait for the next picture, play
beat:   call #BD19 : di : ld hl,tick : inc (hl) : call music : ei : halt : ret
tick:   defb 0
tinks:  defb 0,26,24,20
music:  ld hl,mcnt : inc (hl) : ld a,(hl) : cp 7 : jr nz,mu3
        ld (hl),0 : ld hl,mstep : ld a,(hl) : inc a : and 127 : ld (hl),a
        ld e,a : ld d,0 : ld hl,lead : add hl,de : ld a,(hl) : or a : jr z,mu1
        ld (lnote),a : ld a,14 : ld (lvol),a
mu1:    ld a,e : and 7 : ld c,a : ld b,0 : ld hl,bpat : add hl,bc : ld a,(hl) : or a : jp m,mu2
        ld (boff),a : ld a,14 : ld (bvol),a
mu2:    ld a,e : rrca : rrca : rrca : and 15 : ld e,a : ld hl,chords : add hl,de
        ld a,(hl) : and 127 : ld (croot),a
        ld a,(hl) : rlca : and 1 : add a,3 : ld (third),a
mu3:    ld a,(tick) : and 3 : jr nz,mu5
        ld hl,lvol : ld a,(hl) : cp 8 : jr c,mu4 : dec (hl)
mu4:    inc hl : ld a,(hl) : or a : jr z,mu5 : dec (hl)
mu5:    ld a,(tick) : rrca : and 3 : ld e,a : ld d,0 : ld hl,arp : add hl,de
        ld a,(croot) : add a,(hl) : add a,24 : call period
        xor a : call ay : inc a : ld e,d : call ay
        ld hl,boff : ld a,(croot) : add a,(hl) : call period
        ld a,2 : call ay : inc a : ld e,d : call ay
        ld a,(lnote) : call period
        ld a,(tick) : rrca : rrca : and 1 : add a,e : ld e,a                         ; a little vibrato
        ld a,4 : call ay : inc a : ld e,d : call ay
        ld a,(mcnt) : cp 2 : ld e,#38 : jr nc,mu6 : ld a,(mstep) : and 3 : cp 2 : jr nz,mu6 : ld e,#28
mu6:    ld a,7 : call ay
        ld a,(mcnt) : srl a : neg : add a,10 : ld e,a : ld a,8 : call ay
        ld a,(bvol) : ld e,a : ld a,9 : call ay
        ld a,(lvol) : ld e,a : ld a,10
; ay: E to sound register A; A stays
ay:     ld b,#F4 : out (c),a : ld bc,#F6C0 : out (c),c : ld c,0 : out (c),c
        ld b,#F4 : out (c),e : ld bc,#F680 : out (c),c : ld c,0 : out (c),c
        ret
period: add a,a : ld e,a : ld d,0 : ld hl,notes : add hl,de : ld e,(hl) : inc hl : ld d,(hl) : ret
quiet:  ld e,0 : ld a,8 : call ay : inc a : call ay : inc a : call ay : ld e,#3F : ld a,7 : jr ay
mcnt:   defb 6
mstep:  defb 127
lnote:  defb 33
lvol:   defb 0
bvol:   defb 0                           ; must follow lvol
boff:   defb 0
croot:  defb 9
arp:    defb 0
third:  defb 3,7,12
bpat:   defb 0,255,12,0,255,0,7,12
lead:   defs 128,0
chords: defb 9,133,128,135,9,133,2,132,133,135,9,9,133,135,128,132
notes:  defw 956,902,851,804,758,716,676,638,602,568,536,506,478,451,426,402,379,358,338,319,301,284,268,253,239,225,213,201,190,179,169,159,150,142,134,127,119,113,106,100,95,89,84,80,75,71,67,63,60,56,53,50,47,45,42,40,38,36,34,32,30,28
pages:
        defb 15,2,31,15,4,84,72,69,32,81,85,69,83,84,73,79,78,15,1,31,2,8,84,104
        defb 101,32,67,82,84,67,32,105,115,32,116,104,101,32,118,105,100,101,111,32,99,104,105,112
        defb 32,111,102,32,116,104,101,32,67,80,67,46,15,1,31,2,10,80,101,111,112,108,101,32
        defb 104,97,118,101,32,101,120,112,108,111,114,101,100,32,105,116,32,102,111,114,32,52,48,32
        defb 121,101,97,114,115,46,15,3,31,2,14,83,111,109,101,32,115,97,121,32,97,110,32,65
        defb 73,32,99,111,117,108,100,32,110,101,118,101,114,32,102,105,110,100,15,3,31,2,16,97
        defb 32,110,101,119,32,116,114,105,99,107,32,105,110,32,105,116,46,32,73,115,32,116,104,97
        defb 116,32,116,114,117,101,63,255
        defb 15,2,31,14,3,84,72,69,32,69,88,80,69,82,73,77,69,78,84,15,1,31,2,6
        defb 67,108,97,117,100,101,44,32,97,110,32,65,73,44,32,119,111,114,107,115,32,111,110,32
        defb 116,104,105,115,32,114,101,97,108,32,67,80,67,58,15,3,31,3,9,49,15,1,31,6
        defb 9,105,116,32,119,114,105,116,101,115,32,90,56,48,32,99,111,100,101,32,102,111,114,32
        defb 116,104,101,32,67,82,84,67,15,3,31,3,11,50,15,1,31,6,11,97,32,85,83,66
        defb 32,99,97,98,108,101,32,115,101,110,100,115,32,105,116,32,116,111,32,116,104,101,32,67
        defb 80,67,15,3,31,3,13,51,15,1,31,6,13,116,104,101,32,67,80,67,32,114,117,110
        defb 115,32,105,116,32,111,110,32,116,104,101,32,114,101,97,108,32,99,104,105,112,15,3,31
        defb 3,15,52,15,1,31,6,15,97,32,108,105,118,101,32,85,83,66,32,99,97,109,101,114
        defb 97,32,102,105,108,109,115,32,116,104,101,32,115,99,114,101,101,110,15,3,31,3,17,53
        defb 15,1,31,6,17,67,108,97,117,100,101,32,108,111,111,107,115,44,32,109,101,97,115,117
        defb 114,101,115,44,32,114,101,116,114,105,101,115,15,2,31,2,21,84,104,105,115,32,118,105
        defb 100,101,111,32,119,97,115,32,102,105,108,109,101,100,32,98,121,32,116,104,97,116,32,99
        defb 97,109,101,114,97,46,255
        defb 15,2,31,15,4,87,72,65,84,32,73,84,32,70,79,85,78,68,15,1,31,2,8,65
        defb 32,115,101,101,45,116,104,114,111,117,103,104,32,108,97,121,101,114,32,102,114,111,109,32
        defb 116,104,101,32,67,82,84,67,44,15,1,31,2,10,115,116,101,101,114,101,100,32,98,121
        defb 32,114,101,103,105,115,116,101,114,32,56,32,105,110,32,101,118,101,114,121,32,108,105,110
        defb 101,46,15,1,31,2,12,87,101,32,107,110,111,119,32,111,102,32,110,111,32,101,97,114
        defb 108,105,101,114,32,101,120,97,109,112,108,101,46,15,3,31,2,16,78,111,116,104,105,110
        defb 103,32,105,115,32,100,114,97,119,110,32,105,110,116,111,32,116,104,101,32,112,105,99,116
        defb 117,114,101,46,15,3,31,2,18,87,97,116,99,104,32,116,104,101,32,108,105,103,104,116
        defb 32,98,101,97,109,46,46,46,255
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
        save "../build/job_intro.bin",#4000,$-#4000
