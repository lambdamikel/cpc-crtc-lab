; evlib.asm -- start, sync and measure for the jobs made by tools/evjob.py (which puts the trials after this)
; Technical information sourced from the "Amstrad CPC CRTC Compendium" by Longshot.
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
