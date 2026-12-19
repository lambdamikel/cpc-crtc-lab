; evlib.asm -- start, sync and measure for the jobs made by tools/evjob.py (which puts the trials after this)
        org #4000
        di
        ld (oldsp),sp
        ld hl,OUTEND : ld (rp),hl
        jp trials
finish: ld sp,(oldsp)
        call normal
        ei
        ld hl,OUTBUF : ld bc,OUTEND-OUTBUF
        ret
; normal: the standard 312 line frame, all registers
normal: ld hl,crtab : ld bc,#BC00
nr1:    out (c),c : ld a,(hl) : inc hl : inc b : out (c),a : dec b
        inc c : ld a,c : cp 14 : jr nz,nr1
        ret
crtab:  defb 63,40,46,#8E,38,0,25,30,0,7,0,0,#30,0
; sync: standard frame, then returns with the next instruction starting at time 0 (VSYNC start), exact to 1 us.
; Reads PPI port B once per frame, 1 us earlier each time, until the read comes before the VSYNC edge.
sync:   call normal
        ld b,#F5
        ld d,4                           ; let the frame settle
sy0:    in a,(c) : rra : jr c,sy0
sy1:    in a,(c) : rra : jr nc,sy1
        dec d : jr nz,sy0
sy2:    ld b,#F5                         ; 2
        in a,(c)                         ; 4
        rra                              ; 1
        jr nc,sy3                        ; 2 (3 when taken)
        ld de,2850                       ; 3   2+4+1+2+3 + (7*2850-1) + 3 + 3 = 19967
sy4:    dec de : ld a,d : or e : jr nz,sy4 ; 7 each, 6 the last time
        nop : nop : nop                  ; 3
        jr sy2                           ; 3
sy3:    ; the read (4th us of IN) was 1 us before the edge: now at edge - 1 + 1 (the read itself) + 1 + 3 = edge + 4
        ld de,2849                       ; 3   wait 19968 - 4 - 3 (ret) = 19961 = 3 + 7 * 2849 - 1 + 16
sy5:    dec de : ld a,d : or e : jr nz,sy5
        defs 16                          ; 16 nops
        ret                              ; 3
; measure: counts until VSYNC starts (n1), ends (n2) and starts again (n3), pushed below the last result
measure: ld (svsp),sp : ld sp,(rp)
        ld b,#F5
        ld hl,0
m1:     in a,(c) : rra : jr c,m1x
        inc l : jr nz,m1
        inc h : ld a,#20 : cp h : jr nz,m1
m1x:    push hl : ld hl,0
m2:     in a,(c) : rra : jr nc,m2x
        inc l : jr nz,m2
        inc h : ld a,#20 : cp h : jr nz,m2
m2x:    push hl : ld hl,0
m3:     in a,(c) : rra : jr c,m3x
        inc l : jr nz,m3
        inc h : ld a,#20 : cp h : jr nz,m3
m3x:    push hl
        ld (rp),sp : ld sp,(svsp)
        ret
oldsp:  defw 0
svsp:   defw 0
rp:     defw 0
trials:

; control
        call sync
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,29 : djnz $
                nop
                nop
                nop
        call measure
; control2
        call sync
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,29 : djnz $
                nop
                nop
                nop
        call measure
; cal R7=C4 at 0
        call sync
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,123 : djnz $
                nop
                ld bc,#BC07 : out (c),c
                ld bc,#BD04 : out (c),c
                ld b,15 : djnz $
                nop
        call measure
; cal R7=C4 at 1
        call sync
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,123 : djnz $
                nop
                nop
                ld bc,#BC07 : out (c),c
                ld bc,#BD04 : out (c),c
                ld b,15 : djnz $
        call measure
; cal R7=C4 at 2
        call sync
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,123 : djnz $
                nop
                nop
                nop
                ld bc,#BC07 : out (c),c
                ld bc,#BD04 : out (c),c
                ld b,14 : djnz $
                nop
                nop
                nop
        call measure
; cal R7=C4 at 3
        call sync
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,124 : djnz $
                ld bc,#BC07 : out (c),c
                ld bc,#BD04 : out (c),c
                ld b,14 : djnz $
                nop
                nop
        call measure
; cal R7=C4 at 4
        call sync
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,124 : djnz $
                nop
                ld bc,#BC07 : out (c),c
                ld bc,#BD04 : out (c),c
                ld b,14 : djnz $
                nop
        call measure
; R9=3 on C9=3 at 60
        call sync
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,186 : djnz $
                nop
                nop
                ld bc,#BC09 : out (c),c
                ld bc,#BD03 : out (c),c
                ld b,20 : djnz $
                ld bc,#BD07 : out (c),c
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,73 : djnz $
                nop
                nop
                nop
        call measure
; R9=3 on C9=3 at 61
        call sync
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,186 : djnz $
                nop
                nop
                nop
                ld bc,#BC09 : out (c),c
                ld bc,#BD03 : out (c),c
                ld b,19 : djnz $
                nop
                nop
                nop
                ld bc,#BD07 : out (c),c
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,73 : djnz $
                nop
                nop
                nop
        call measure
; R9=3 on C9=3 at 62
        call sync
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,187 : djnz $
                ld bc,#BC09 : out (c),c
                ld bc,#BD03 : out (c),c
                ld b,19 : djnz $
                nop
                nop
                ld bc,#BD07 : out (c),c
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,73 : djnz $
                nop
                nop
                nop
        call measure
; R9=3 on C9=3 at 63
        call sync
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,187 : djnz $
                nop
                ld bc,#BC09 : out (c),c
                ld bc,#BD03 : out (c),c
                ld b,19 : djnz $
                nop
                ld bc,#BD07 : out (c),c
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,73 : djnz $
                nop
                nop
                nop
        call measure
; R9=3 on C9=3 at 64
        call sync
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,187 : djnz $
                nop
                nop
                ld bc,#BC09 : out (c),c
                ld bc,#BD03 : out (c),c
                ld b,19 : djnz $
                ld bc,#BD07 : out (c),c
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,73 : djnz $
                nop
                nop
                nop
        call measure
; R9=3 on C9=3 at 65
        call sync
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,187 : djnz $
                nop
                nop
                nop
                ld bc,#BC09 : out (c),c
                ld bc,#BD03 : out (c),c
                ld b,18 : djnz $
                nop
                nop
                nop
                ld bc,#BD07 : out (c),c
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,73 : djnz $
                nop
                nop
                nop
        call measure
; R9=3 on C9=3 at 66
        call sync
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,188 : djnz $
                ld bc,#BC09 : out (c),c
                ld bc,#BD03 : out (c),c
                ld b,18 : djnz $
                nop
                nop
                ld bc,#BD07 : out (c),c
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,73 : djnz $
                nop
                nop
                nop
        call measure
; R9=3 on C9=3 at 67
        call sync
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,188 : djnz $
                nop
                ld bc,#BC09 : out (c),c
                ld bc,#BD03 : out (c),c
                ld b,18 : djnz $
                nop
                ld bc,#BD07 : out (c),c
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,73 : djnz $
                nop
                nop
                nop
        call measure
; R9=3 on C9=3 at 68
        call sync
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,188 : djnz $
                nop
                nop
                ld bc,#BC09 : out (c),c
                ld bc,#BD03 : out (c),c
                ld b,18 : djnz $
                ld bc,#BD07 : out (c),c
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,73 : djnz $
                nop
                nop
                nop
        call measure
; R9=9 on C9=7 at 60
        call sync
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,250 : djnz $
                nop
                nop
                ld bc,#BC09 : out (c),c
                ld bc,#BD09 : out (c),c
                ld b,52 : djnz $
                ld bc,#BD07 : out (c),c
                ld b,0 : djnz $
                ld b,234 : djnz $
        call measure
; R9=9 on C9=7 at 61
        call sync
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,250 : djnz $
                nop
                nop
                nop
                ld bc,#BC09 : out (c),c
                ld bc,#BD09 : out (c),c
                ld b,51 : djnz $
                nop
                nop
                nop
                ld bc,#BD07 : out (c),c
                ld b,0 : djnz $
                ld b,234 : djnz $
        call measure
; R9=9 on C9=7 at 62
        call sync
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,251 : djnz $
                ld bc,#BC09 : out (c),c
                ld bc,#BD09 : out (c),c
                ld b,51 : djnz $
                nop
                nop
                ld bc,#BD07 : out (c),c
                ld b,0 : djnz $
                ld b,234 : djnz $
        call measure
; R9=9 on C9=7 at 63
        call sync
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,251 : djnz $
                nop
                ld bc,#BC09 : out (c),c
                ld bc,#BD09 : out (c),c
                ld b,51 : djnz $
                nop
                ld bc,#BD07 : out (c),c
                ld b,0 : djnz $
                ld b,234 : djnz $
        call measure
; R9=9 on C9=7 at 64
        call sync
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,251 : djnz $
                nop
                nop
                ld bc,#BC09 : out (c),c
                ld bc,#BD09 : out (c),c
                ld b,51 : djnz $
                ld bc,#BD07 : out (c),c
                ld b,0 : djnz $
                ld b,234 : djnz $
        call measure
; R9=9 on C9=7 at 65
        call sync
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,251 : djnz $
                nop
                nop
                nop
                ld bc,#BC09 : out (c),c
                ld bc,#BD09 : out (c),c
                ld b,50 : djnz $
                nop
                nop
                nop
                ld bc,#BD07 : out (c),c
                ld b,0 : djnz $
                ld b,234 : djnz $
        call measure
; R9=9 on C9=7 at 66
        call sync
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,252 : djnz $
                ld bc,#BC09 : out (c),c
                ld bc,#BD09 : out (c),c
                ld b,50 : djnz $
                nop
                nop
                ld bc,#BD07 : out (c),c
                ld b,0 : djnz $
                ld b,234 : djnz $
        call measure
; R9=9 on C9=7 at 67
        call sync
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,252 : djnz $
                nop
                ld bc,#BC09 : out (c),c
                ld bc,#BD09 : out (c),c
                ld b,50 : djnz $
                nop
                ld bc,#BD07 : out (c),c
                ld b,0 : djnz $
                ld b,234 : djnz $
        call measure
; R9=9 on C9=7 at 68
        call sync
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,252 : djnz $
                nop
                nop
                ld bc,#BC09 : out (c),c
                ld bc,#BD09 : out (c),c
                ld b,50 : djnz $
                ld bc,#BD07 : out (c),c
                ld b,0 : djnz $
                ld b,234 : djnz $
        call measure
; last line R9=0 at 0
        call sync
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,107 : djnz $
                nop
                nop
                nop
                ld bc,#BC09 : out (c),c
                ld bc,#BD00 : out (c),c
                ld b,37 : djnz $
                nop
                nop
                ld bc,#BD07 : out (c),c
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,135 : djnz $
        call measure
; last line R9=0 at 1
        call sync
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,108 : djnz $
                ld bc,#BC09 : out (c),c
                ld bc,#BD00 : out (c),c
                ld b,37 : djnz $
                nop
                ld bc,#BD07 : out (c),c
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,135 : djnz $
        call measure
; last line R9=0 at 2
        call sync
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,108 : djnz $
                nop
                ld bc,#BC09 : out (c),c
                ld bc,#BD00 : out (c),c
                ld b,37 : djnz $
                ld bc,#BD07 : out (c),c
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,135 : djnz $
        call measure
; last line R9=0 at 3
        call sync
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,108 : djnz $
                nop
                nop
                ld bc,#BC09 : out (c),c
                ld bc,#BD00 : out (c),c
                ld b,36 : djnz $
                nop
                nop
                nop
                ld bc,#BD07 : out (c),c
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,135 : djnz $
        call measure
; last line R9=0 at 4
        call sync
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,108 : djnz $
                nop
                nop
                nop
                ld bc,#BC09 : out (c),c
                ld bc,#BD00 : out (c),c
                ld b,36 : djnz $
                nop
                nop
                ld bc,#BD07 : out (c),c
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,135 : djnz $
        call measure
; last line R4=39 at 0
        call sync
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,107 : djnz $
                nop
                nop
                nop
                ld bc,#BC04 : out (c),c
                ld bc,#BD27 : out (c),c
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,244 : djnz $
                nop
                nop
                ld bc,#BD26 : out (c),c
                ld b,151 : djnz $
                nop
                nop
                nop
        call measure
; last line R4=39 at 1
        call sync
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,108 : djnz $
                ld bc,#BC04 : out (c),c
                ld bc,#BD27 : out (c),c
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,244 : djnz $
                nop
                ld bc,#BD26 : out (c),c
                ld b,151 : djnz $
                nop
                nop
                nop
        call measure
; last line R4=39 at 2
        call sync
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,108 : djnz $
                nop
                ld bc,#BC04 : out (c),c
                ld bc,#BD27 : out (c),c
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,244 : djnz $
                ld bc,#BD26 : out (c),c
                ld b,151 : djnz $
                nop
                nop
                nop
        call measure
; last line R4=39 at 3
        call sync
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,108 : djnz $
                nop
                nop
                ld bc,#BC04 : out (c),c
                ld bc,#BD27 : out (c),c
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,243 : djnz $
                nop
                nop
                nop
                ld bc,#BD26 : out (c),c
                ld b,151 : djnz $
                nop
                nop
                nop
        call measure
; last line R4=39 at 4
        call sync
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,108 : djnz $
                nop
                nop
                nop
                ld bc,#BC04 : out (c),c
                ld bc,#BD27 : out (c),c
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,243 : djnz $
                nop
                nop
                ld bc,#BD26 : out (c),c
                ld b,151 : djnz $
                nop
                nop
                nop
        call measure
; R5=16
        call sync
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,193 : djnz $
                ld bc,#BC05 : out (c),c
                ld bc,#BD10 : out (c),c
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,156 : djnz $
                nop
                nop
                nop
                ld bc,#BD00 : out (c),c
                ld b,154 : djnz $
                nop
        call measure
; R5=16, R4=39 in line 74
        call sync
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,193 : djnz $
                ld bc,#BC05 : out (c),c
                ld bc,#BD10 : out (c),c
                ld b,217 : djnz $
                nop
                nop
                nop
                ld bc,#BC04 : out (c),c
                ld bc,#BD27 : out (c),c
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,189 : djnz $
                nop
                nop
                nop
                ld bc,#BC05 : out (c),c
                ld bc,#BD00 : out (c),c
                ld b,12 : djnz $
                nop
                ld bc,#BC04 : out (c),c
                ld bc,#BD26 : out (c),c
                ld b,138 : djnz $
                nop
        call measure
; R5=16, R4=39 in line 78
        call sync
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,193 : djnz $
                ld bc,#BC05 : out (c),c
                ld bc,#BD10 : out (c),c
                ld b,0 : djnz $
                ld b,25 : djnz $
                nop
                nop
                ld bc,#BC04 : out (c),c
                ld bc,#BD27 : out (c),c
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,125 : djnz $
                nop
                nop
                nop
                ld bc,#BC05 : out (c),c
                ld bc,#BD00 : out (c),c
                ld b,12 : djnz $
                nop
                ld bc,#BC04 : out (c),c
                ld bc,#BD26 : out (c),c
                ld b,138 : djnz $
                nop
        call measure
; R5=16, R4=39 in line 81
        call sync
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,193 : djnz $
                ld bc,#BC05 : out (c),c
                ld bc,#BD10 : out (c),c
                ld b,0 : djnz $
                ld b,73 : djnz $
                nop
                nop
                ld bc,#BC04 : out (c),c
                ld bc,#BD27 : out (c),c
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,77 : djnz $
                nop
                nop
                nop
                ld bc,#BC05 : out (c),c
                ld bc,#BD00 : out (c),c
                ld b,12 : djnz $
                nop
                ld bc,#BC04 : out (c),c
                ld bc,#BD26 : out (c),c
                ld b,138 : djnz $
                nop
        call measure
; R5=16, R4=39 in line 85
        call sync
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,193 : djnz $
                ld bc,#BC05 : out (c),c
                ld bc,#BD10 : out (c),c
                ld b,0 : djnz $
                ld b,137 : djnz $
                nop
                nop
                ld bc,#BC04 : out (c),c
                ld bc,#BD27 : out (c),c
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,0 : djnz $
                ld b,13 : djnz $
                nop
                nop
                nop
                ld bc,#BC05 : out (c),c
                ld bc,#BD00 : out (c),c
                ld b,12 : djnz $
                nop
                ld bc,#BC04 : out (c),c
                ld bc,#BD26 : out (c),c
                ld b,138 : djnz $
                nop
        call measure
        jp finish
        align 256
        defs 16
OUTBUF: defs 240
OUTEND:
        save "../build/job_c9.bin",#4000,OUTBUF-#4000
