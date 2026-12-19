; evlib.asm -- start, sync and measure for the jobs made by tools/evjob.py (which puts the trials after this)
        org #4000
        di
        ld (oldsp),sp
        ld hl,OUTEND : ld (rp),hl
        jp istart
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


istart: ld bc,#7F8D : out (c),c          ; both ROMs off: #38 is RAM now
        ld hl,(#38) : ld (old38),hl : ld a,(#3A) : ld (old38+2),a
        ld a,#C3 : ld (#38),a : ld hl,isr : ld (#39),hl
        ld hl,sled : ld de,sled+1 : ld bc,SLEDLEN : ld (hl),0 : ldir
        ld a,#C3 : ld (sled+SLEDLEN),a : ld hl,noint : ld (sled+SLEDLEN+1),hl
        ld ix,OUTBUF
        ld hl,sled : call store
        jp trials
store:  ld (ix+0),l : ld (ix+1),h : inc ix : inc ix : ret
isr:    pop hl                           ; return address
got:    di
        call store
        call normal
        ld bc,#7F9D : out (c),c
        ld hl,(next) : jp (hl)
noint:  di : ld hl,0 : jr got
ifin:   ld hl,(old38) : ld (#38),hl : ld a,(old38+2) : ld (#3A),a
        exx : out (c),c : exx
        jp finish
old38:  defs 3
next:   defw 0
oldsp:  defw 0
rp:     defw 0
trials:
; control, R52=0 at line 80
        ld hl,nx0 : ld (next),hl
        ld hl,ei0 : call store
        call sync
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld bc,#7F9D
        out (c),c
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,252 : djnz $
        ei
ei0:
        jp sled
nx0:
; control, R52=0 at line 80
        ld hl,nx1 : ld (next),hl
        ld hl,ei1 : call store
        call sync
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld bc,#7F9D
        out (c),c
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,252 : djnz $
        ei
ei1:
        jp sled
nx1:
; control, R52=0 at line 100
        ld hl,nx2 : ld (next),hl
        ld hl,ei2 : call store
        call sync
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,63 : djnz $
        nop
        nop
        ld bc,#7F9D
        out (c),c
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,124 : djnz $
        ei
ei2:
        jp sled
nx2:
; control, R52=0 at line 100
        ld hl,nx3 : ld (next),hl
        ld hl,ei3 : call store
        call sync
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,63 : djnz $
        nop
        nop
        ld bc,#7F9D
        out (c),c
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,124 : djnz $
        ei
ei3:
        jp sled
nx3:
; burst R0=0 R3l=1
        ld hl,nx4 : ld (next),hl
        ld hl,ei4 : call store
        call sync
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,127 : djnz $
        nop
        ld bc,#7F9D
        out (c),c
        ld b,9 : djnz $
        nop
        ld bc,#BC03
        out (c),c
        ld bc,#BD81
        out (c),c
        nop
        ei
ei4:
        defs 6
        ld bc,#BC02
        out (c),c
        ld bc,#BD00
        out (c),c
        defs 30
        ld bc,#BC00
        out (c),c
        ld bc,#BD00
        out (c),c
        defs 293
        ld bc,#BD3F
        out (c),c
        defs 1
        ld bc,#BC02
        out (c),c
        ld bc,#BD2E
        out (c),c
        defs 1
        ld bc,#BC03
        out (c),c
        ld bc,#BD8E
        out (c),c
        jp sled
nx4:
; burst R0=0 R3l=1
        ld hl,nx5 : ld (next),hl
        ld hl,ei5 : call store
        call sync
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,127 : djnz $
        nop
        ld bc,#7F9D
        out (c),c
        ld b,9 : djnz $
        nop
        ld bc,#BC03
        out (c),c
        ld bc,#BD81
        out (c),c
        nop
        ei
ei5:
        defs 6
        ld bc,#BC02
        out (c),c
        ld bc,#BD00
        out (c),c
        defs 30
        ld bc,#BC00
        out (c),c
        ld bc,#BD00
        out (c),c
        defs 293
        ld bc,#BD3F
        out (c),c
        defs 1
        ld bc,#BC02
        out (c),c
        ld bc,#BD2E
        out (c),c
        defs 1
        ld bc,#BC03
        out (c),c
        ld bc,#BD8E
        out (c),c
        jp sled
nx5:
; burst R0=0 R3l=2
        ld hl,nx6 : ld (next),hl
        ld hl,ei6 : call store
        call sync
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,127 : djnz $
        nop
        ld bc,#7F9D
        out (c),c
        ld b,9 : djnz $
        nop
        ld bc,#BC03
        out (c),c
        ld bc,#BD82
        out (c),c
        nop
        ei
ei6:
        defs 6
        ld bc,#BC02
        out (c),c
        ld bc,#BD00
        out (c),c
        defs 30
        ld bc,#BC00
        out (c),c
        ld bc,#BD00
        out (c),c
        defs 293
        ld bc,#BD3F
        out (c),c
        defs 1
        ld bc,#BC02
        out (c),c
        ld bc,#BD2E
        out (c),c
        defs 1
        ld bc,#BC03
        out (c),c
        ld bc,#BD8E
        out (c),c
        jp sled
nx6:
; burst R0=0 R3l=2
        ld hl,nx7 : ld (next),hl
        ld hl,ei7 : call store
        call sync
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,127 : djnz $
        nop
        ld bc,#7F9D
        out (c),c
        ld b,9 : djnz $
        nop
        ld bc,#BC03
        out (c),c
        ld bc,#BD82
        out (c),c
        nop
        ei
ei7:
        defs 6
        ld bc,#BC02
        out (c),c
        ld bc,#BD00
        out (c),c
        defs 30
        ld bc,#BC00
        out (c),c
        ld bc,#BD00
        out (c),c
        defs 293
        ld bc,#BD3F
        out (c),c
        defs 1
        ld bc,#BC02
        out (c),c
        ld bc,#BD2E
        out (c),c
        defs 1
        ld bc,#BC03
        out (c),c
        ld bc,#BD8E
        out (c),c
        jp sled
nx7:
; burst R0=1 R3l=1
        ld hl,nx8 : ld (next),hl
        ld hl,ei8 : call store
        call sync
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,127 : djnz $
        nop
        ld bc,#7F9D
        out (c),c
        ld b,9 : djnz $
        nop
        ld bc,#BC03
        out (c),c
        ld bc,#BD81
        out (c),c
        nop
        ei
ei8:
        defs 6
        ld bc,#BC02
        out (c),c
        ld bc,#BD00
        out (c),c
        defs 30
        ld bc,#BC00
        out (c),c
        ld bc,#BD01
        out (c),c
        defs 293
        ld bc,#BD3F
        out (c),c
        defs 1
        ld bc,#BC02
        out (c),c
        ld bc,#BD2E
        out (c),c
        defs 1
        ld bc,#BC03
        out (c),c
        ld bc,#BD8E
        out (c),c
        jp sled
nx8:
; burst R0=1 R3l=1
        ld hl,nx9 : ld (next),hl
        ld hl,ei9 : call store
        call sync
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,127 : djnz $
        nop
        ld bc,#7F9D
        out (c),c
        ld b,9 : djnz $
        nop
        ld bc,#BC03
        out (c),c
        ld bc,#BD81
        out (c),c
        nop
        ei
ei9:
        defs 6
        ld bc,#BC02
        out (c),c
        ld bc,#BD00
        out (c),c
        defs 30
        ld bc,#BC00
        out (c),c
        ld bc,#BD01
        out (c),c
        defs 293
        ld bc,#BD3F
        out (c),c
        defs 1
        ld bc,#BC02
        out (c),c
        ld bc,#BD2E
        out (c),c
        defs 1
        ld bc,#BC03
        out (c),c
        ld bc,#BD8E
        out (c),c
        jp sled
nx9:
; burst R0=1 R3l=2
        ld hl,nx10 : ld (next),hl
        ld hl,ei10 : call store
        call sync
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,127 : djnz $
        nop
        ld bc,#7F9D
        out (c),c
        ld b,9 : djnz $
        nop
        ld bc,#BC03
        out (c),c
        ld bc,#BD82
        out (c),c
        nop
        ei
ei10:
        defs 6
        ld bc,#BC02
        out (c),c
        ld bc,#BD00
        out (c),c
        defs 30
        ld bc,#BC00
        out (c),c
        ld bc,#BD01
        out (c),c
        defs 293
        ld bc,#BD3F
        out (c),c
        defs 1
        ld bc,#BC02
        out (c),c
        ld bc,#BD2E
        out (c),c
        defs 1
        ld bc,#BC03
        out (c),c
        ld bc,#BD8E
        out (c),c
        jp sled
nx10:
; burst R0=1 R3l=2
        ld hl,nx11 : ld (next),hl
        ld hl,ei11 : call store
        call sync
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,127 : djnz $
        nop
        ld bc,#7F9D
        out (c),c
        ld b,9 : djnz $
        nop
        ld bc,#BC03
        out (c),c
        ld bc,#BD82
        out (c),c
        nop
        ei
ei11:
        defs 6
        ld bc,#BC02
        out (c),c
        ld bc,#BD00
        out (c),c
        defs 30
        ld bc,#BC00
        out (c),c
        ld bc,#BD01
        out (c),c
        defs 293
        ld bc,#BD3F
        out (c),c
        defs 1
        ld bc,#BC02
        out (c),c
        ld bc,#BD2E
        out (c),c
        defs 1
        ld bc,#BC03
        out (c),c
        ld bc,#BD8E
        out (c),c
        jp sled
nx11:
; burst R0=2 R3l=1
        ld hl,nx12 : ld (next),hl
        ld hl,ei12 : call store
        call sync
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,127 : djnz $
        nop
        ld bc,#7F9D
        out (c),c
        ld b,9 : djnz $
        nop
        ld bc,#BC03
        out (c),c
        ld bc,#BD81
        out (c),c
        nop
        ei
ei12:
        defs 6
        ld bc,#BC02
        out (c),c
        ld bc,#BD00
        out (c),c
        defs 30
        ld bc,#BC00
        out (c),c
        ld bc,#BD02
        out (c),c
        defs 293
        ld bc,#BD3F
        out (c),c
        defs 1
        ld bc,#BC02
        out (c),c
        ld bc,#BD2E
        out (c),c
        defs 1
        ld bc,#BC03
        out (c),c
        ld bc,#BD8E
        out (c),c
        jp sled
nx12:
; burst R0=2 R3l=1
        ld hl,nx13 : ld (next),hl
        ld hl,ei13 : call store
        call sync
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,127 : djnz $
        nop
        ld bc,#7F9D
        out (c),c
        ld b,9 : djnz $
        nop
        ld bc,#BC03
        out (c),c
        ld bc,#BD81
        out (c),c
        nop
        ei
ei13:
        defs 6
        ld bc,#BC02
        out (c),c
        ld bc,#BD00
        out (c),c
        defs 30
        ld bc,#BC00
        out (c),c
        ld bc,#BD02
        out (c),c
        defs 293
        ld bc,#BD3F
        out (c),c
        defs 1
        ld bc,#BC02
        out (c),c
        ld bc,#BD2E
        out (c),c
        defs 1
        ld bc,#BC03
        out (c),c
        ld bc,#BD8E
        out (c),c
        jp sled
nx13:
; burst R0=2 R3l=2
        ld hl,nx14 : ld (next),hl
        ld hl,ei14 : call store
        call sync
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,127 : djnz $
        nop
        ld bc,#7F9D
        out (c),c
        ld b,9 : djnz $
        nop
        ld bc,#BC03
        out (c),c
        ld bc,#BD82
        out (c),c
        nop
        ei
ei14:
        defs 6
        ld bc,#BC02
        out (c),c
        ld bc,#BD00
        out (c),c
        defs 30
        ld bc,#BC00
        out (c),c
        ld bc,#BD02
        out (c),c
        defs 293
        ld bc,#BD3F
        out (c),c
        defs 1
        ld bc,#BC02
        out (c),c
        ld bc,#BD2E
        out (c),c
        defs 1
        ld bc,#BC03
        out (c),c
        ld bc,#BD8E
        out (c),c
        jp sled
nx14:
; burst R0=2 R3l=2
        ld hl,nx15 : ld (next),hl
        ld hl,ei15 : call store
        call sync
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,127 : djnz $
        nop
        ld bc,#7F9D
        out (c),c
        ld b,9 : djnz $
        nop
        ld bc,#BC03
        out (c),c
        ld bc,#BD82
        out (c),c
        nop
        ei
ei15:
        defs 6
        ld bc,#BC02
        out (c),c
        ld bc,#BD00
        out (c),c
        defs 30
        ld bc,#BC00
        out (c),c
        ld bc,#BD02
        out (c),c
        defs 293
        ld bc,#BD3F
        out (c),c
        defs 1
        ld bc,#BC02
        out (c),c
        ld bc,#BD2E
        out (c),c
        defs 1
        ld bc,#BC03
        out (c),c
        ld bc,#BD8E
        out (c),c
        jp sled
nx15:
; burst R0=3 R3l=1
        ld hl,nx16 : ld (next),hl
        ld hl,ei16 : call store
        call sync
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,127 : djnz $
        nop
        ld bc,#7F9D
        out (c),c
        ld b,9 : djnz $
        nop
        ld bc,#BC03
        out (c),c
        ld bc,#BD81
        out (c),c
        nop
        ei
ei16:
        defs 6
        ld bc,#BC02
        out (c),c
        ld bc,#BD00
        out (c),c
        defs 30
        ld bc,#BC00
        out (c),c
        ld bc,#BD03
        out (c),c
        defs 293
        ld bc,#BD3F
        out (c),c
        defs 1
        ld bc,#BC02
        out (c),c
        ld bc,#BD2E
        out (c),c
        defs 1
        ld bc,#BC03
        out (c),c
        ld bc,#BD8E
        out (c),c
        jp sled
nx16:
; burst R0=3 R3l=1
        ld hl,nx17 : ld (next),hl
        ld hl,ei17 : call store
        call sync
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,127 : djnz $
        nop
        ld bc,#7F9D
        out (c),c
        ld b,9 : djnz $
        nop
        ld bc,#BC03
        out (c),c
        ld bc,#BD81
        out (c),c
        nop
        ei
ei17:
        defs 6
        ld bc,#BC02
        out (c),c
        ld bc,#BD00
        out (c),c
        defs 30
        ld bc,#BC00
        out (c),c
        ld bc,#BD03
        out (c),c
        defs 293
        ld bc,#BD3F
        out (c),c
        defs 1
        ld bc,#BC02
        out (c),c
        ld bc,#BD2E
        out (c),c
        defs 1
        ld bc,#BC03
        out (c),c
        ld bc,#BD8E
        out (c),c
        jp sled
nx17:
; burst R0=3 R3l=2
        ld hl,nx18 : ld (next),hl
        ld hl,ei18 : call store
        call sync
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,127 : djnz $
        nop
        ld bc,#7F9D
        out (c),c
        ld b,9 : djnz $
        nop
        ld bc,#BC03
        out (c),c
        ld bc,#BD82
        out (c),c
        nop
        ei
ei18:
        defs 6
        ld bc,#BC02
        out (c),c
        ld bc,#BD00
        out (c),c
        defs 30
        ld bc,#BC00
        out (c),c
        ld bc,#BD03
        out (c),c
        defs 293
        ld bc,#BD3F
        out (c),c
        defs 1
        ld bc,#BC02
        out (c),c
        ld bc,#BD2E
        out (c),c
        defs 1
        ld bc,#BC03
        out (c),c
        ld bc,#BD8E
        out (c),c
        jp sled
nx18:
; burst R0=3 R3l=2
        ld hl,nx19 : ld (next),hl
        ld hl,ei19 : call store
        call sync
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,127 : djnz $
        nop
        ld bc,#7F9D
        out (c),c
        ld b,9 : djnz $
        nop
        ld bc,#BC03
        out (c),c
        ld bc,#BD82
        out (c),c
        nop
        ei
ei19:
        defs 6
        ld bc,#BC02
        out (c),c
        ld bc,#BD00
        out (c),c
        defs 30
        ld bc,#BC00
        out (c),c
        ld bc,#BD03
        out (c),c
        defs 293
        ld bc,#BD3F
        out (c),c
        defs 1
        ld bc,#BC02
        out (c),c
        ld bc,#BD2E
        out (c),c
        defs 1
        ld bc,#BC03
        out (c),c
        ld bc,#BD8E
        out (c),c
        jp sled
nx19:
; burst R0=0 R3l=3
        ld hl,nx20 : ld (next),hl
        ld hl,ei20 : call store
        call sync
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,127 : djnz $
        nop
        ld bc,#7F9D
        out (c),c
        ld b,9 : djnz $
        nop
        ld bc,#BC03
        out (c),c
        ld bc,#BD83
        out (c),c
        nop
        ei
ei20:
        defs 6
        ld bc,#BC02
        out (c),c
        ld bc,#BD00
        out (c),c
        defs 30
        ld bc,#BC00
        out (c),c
        ld bc,#BD00
        out (c),c
        defs 293
        ld bc,#BD3F
        out (c),c
        defs 1
        ld bc,#BC02
        out (c),c
        ld bc,#BD2E
        out (c),c
        defs 1
        ld bc,#BC03
        out (c),c
        ld bc,#BD8E
        out (c),c
        jp sled
nx20:
; burst R0=0 R3l=3
        ld hl,nx21 : ld (next),hl
        ld hl,ei21 : call store
        call sync
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,127 : djnz $
        nop
        ld bc,#7F9D
        out (c),c
        ld b,9 : djnz $
        nop
        ld bc,#BC03
        out (c),c
        ld bc,#BD83
        out (c),c
        nop
        ei
ei21:
        defs 6
        ld bc,#BC02
        out (c),c
        ld bc,#BD00
        out (c),c
        defs 30
        ld bc,#BC00
        out (c),c
        ld bc,#BD00
        out (c),c
        defs 293
        ld bc,#BD3F
        out (c),c
        defs 1
        ld bc,#BC02
        out (c),c
        ld bc,#BD2E
        out (c),c
        defs 1
        ld bc,#BC03
        out (c),c
        ld bc,#BD8E
        out (c),c
        jp sled
nx21:
; R52 high, burst, no VSYNC
        ld hl,nx22 : ld (next),hl
        ld hl,ei22 : call store
        call sync
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld bc,#7F9D
        out (c),c
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,136 : djnz $
        nop
        nop
        nop
        ld bc,#BC03
        out (c),c
        ld bc,#BD81
        out (c),c
        nop
        ei
ei22:
        defs 6
        ld bc,#BC02
        out (c),c
        ld bc,#BD00
        out (c),c
        defs 30
        ld bc,#BC00
        out (c),c
        ld bc,#BD00
        out (c),c
        defs 293
        ld bc,#BD3F
        out (c),c
        defs 1
        ld bc,#BC02
        out (c),c
        ld bc,#BD2E
        out (c),c
        defs 1
        ld bc,#BC03
        out (c),c
        ld bc,#BD8E
        out (c),c
        jp sled
nx22:
; R52 high, burst, no VSYNC
        ld hl,nx23 : ld (next),hl
        ld hl,ei23 : call store
        call sync
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld bc,#7F9D
        out (c),c
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,136 : djnz $
        nop
        nop
        nop
        ld bc,#BC03
        out (c),c
        ld bc,#BD81
        out (c),c
        nop
        ei
ei23:
        defs 6
        ld bc,#BC02
        out (c),c
        ld bc,#BD00
        out (c),c
        defs 30
        ld bc,#BC00
        out (c),c
        ld bc,#BD00
        out (c),c
        defs 293
        ld bc,#BD3F
        out (c),c
        defs 1
        ld bc,#BC02
        out (c),c
        ld bc,#BD2E
        out (c),c
        defs 1
        ld bc,#BC03
        out (c),c
        ld bc,#BD8E
        out (c),c
        jp sled
nx23:
; R52 high, VSYNC, normal lines
        ld hl,nx24 : ld (next),hl
        ld hl,ei24 : call store
        call sync
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld bc,#7F9D
        out (c),c
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,140 : djnz $
        nop
        nop
        ei
ei24:
        defs 26
        ld bc,#BC07
        out (c),c
        ld bc,#BD06
        out (c),c
        defs 121
        ld bc,#BD1E
        out (c),c
        jp sled
nx24:
; R52 high, VSYNC, normal lines
        ld hl,nx25 : ld (next),hl
        ld hl,ei25 : call store
        call sync
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld bc,#7F9D
        out (c),c
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,140 : djnz $
        nop
        nop
        ei
ei25:
        defs 26
        ld bc,#BC07
        out (c),c
        ld bc,#BD06
        out (c),c
        defs 121
        ld bc,#BD1E
        out (c),c
        jp sled
nx25:
; R52 high, VSYNC, burst R0=0
        ld hl,nx26 : ld (next),hl
        ld hl,ei26 : call store
        call sync
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld bc,#7F9D
        out (c),c
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,136 : djnz $
        nop
        nop
        nop
        ld bc,#BC03
        out (c),c
        ld bc,#BD81
        out (c),c
        nop
        ei
ei26:
        defs 6
        ld bc,#BC02
        out (c),c
        ld bc,#BD00
        out (c),c
        defs 6
        ld bc,#BC07
        out (c),c
        ld bc,#BD06
        out (c),c
        defs 10
        ld bc,#BC00
        out (c),c
        ld bc,#BD00
        out (c),c
        defs 293
        ld bc,#BD3F
        out (c),c
        defs 1
        ld bc,#BC02
        out (c),c
        ld bc,#BD2E
        out (c),c
        defs 1
        ld bc,#BC03
        out (c),c
        ld bc,#BD8E
        out (c),c
        jp sled
nx26:
; R52 high, VSYNC, burst R0=0
        ld hl,nx27 : ld (next),hl
        ld hl,ei27 : call store
        call sync
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld bc,#7F9D
        out (c),c
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,136 : djnz $
        nop
        nop
        nop
        ld bc,#BC03
        out (c),c
        ld bc,#BD81
        out (c),c
        nop
        ei
ei27:
        defs 6
        ld bc,#BC02
        out (c),c
        ld bc,#BD00
        out (c),c
        defs 6
        ld bc,#BC07
        out (c),c
        ld bc,#BD06
        out (c),c
        defs 10
        ld bc,#BC00
        out (c),c
        ld bc,#BD00
        out (c),c
        defs 293
        ld bc,#BD3F
        out (c),c
        defs 1
        ld bc,#BC02
        out (c),c
        ld bc,#BD2E
        out (c),c
        defs 1
        ld bc,#BC03
        out (c),c
        ld bc,#BD8E
        out (c),c
        jp sled
nx27:
; R52 high, VSYNC, burst R0=1
        ld hl,nx28 : ld (next),hl
        ld hl,ei28 : call store
        call sync
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld bc,#7F9D
        out (c),c
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,136 : djnz $
        nop
        nop
        nop
        ld bc,#BC03
        out (c),c
        ld bc,#BD81
        out (c),c
        nop
        ei
ei28:
        defs 6
        ld bc,#BC02
        out (c),c
        ld bc,#BD00
        out (c),c
        defs 6
        ld bc,#BC07
        out (c),c
        ld bc,#BD06
        out (c),c
        defs 10
        ld bc,#BC00
        out (c),c
        ld bc,#BD01
        out (c),c
        defs 293
        ld bc,#BD3F
        out (c),c
        defs 1
        ld bc,#BC02
        out (c),c
        ld bc,#BD2E
        out (c),c
        defs 1
        ld bc,#BC03
        out (c),c
        ld bc,#BD8E
        out (c),c
        jp sled
nx28:
; R52 high, VSYNC, burst R0=1
        ld hl,nx29 : ld (next),hl
        ld hl,ei29 : call store
        call sync
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld bc,#7F9D
        out (c),c
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,136 : djnz $
        nop
        nop
        nop
        ld bc,#BC03
        out (c),c
        ld bc,#BD81
        out (c),c
        nop
        ei
ei29:
        defs 6
        ld bc,#BC02
        out (c),c
        ld bc,#BD00
        out (c),c
        defs 6
        ld bc,#BC07
        out (c),c
        ld bc,#BD06
        out (c),c
        defs 10
        ld bc,#BC00
        out (c),c
        ld bc,#BD01
        out (c),c
        defs 293
        ld bc,#BD3F
        out (c),c
        defs 1
        ld bc,#BC02
        out (c),c
        ld bc,#BD2E
        out (c),c
        defs 1
        ld bc,#BC03
        out (c),c
        ld bc,#BD8E
        out (c),c
        jp sled
nx29:
; R52 low, VSYNC, burst R0=0
        ld hl,nx30 : ld (next),hl
        ld hl,ei30 : call store
        call sync
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,127 : djnz $
        nop
        ld bc,#7F9D
        out (c),c
        ld b,9 : djnz $
        nop
        ld bc,#BC03
        out (c),c
        ld bc,#BD81
        out (c),c
        nop
        ei
ei30:
        defs 6
        ld bc,#BC02
        out (c),c
        ld bc,#BD00
        out (c),c
        defs 6
        ld bc,#BC07
        out (c),c
        ld bc,#BD06
        out (c),c
        defs 10
        ld bc,#BC00
        out (c),c
        ld bc,#BD00
        out (c),c
        defs 293
        ld bc,#BD3F
        out (c),c
        defs 1
        ld bc,#BC02
        out (c),c
        ld bc,#BD2E
        out (c),c
        defs 1
        ld bc,#BC03
        out (c),c
        ld bc,#BD8E
        out (c),c
        jp sled
nx30:
; R52 low, VSYNC, burst R0=0
        ld hl,nx31 : ld (next),hl
        ld hl,ei31 : call store
        call sync
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,127 : djnz $
        nop
        ld bc,#7F9D
        out (c),c
        ld b,9 : djnz $
        nop
        ld bc,#BC03
        out (c),c
        ld bc,#BD81
        out (c),c
        nop
        ei
ei31:
        defs 6
        ld bc,#BC02
        out (c),c
        ld bc,#BD00
        out (c),c
        defs 6
        ld bc,#BC07
        out (c),c
        ld bc,#BD06
        out (c),c
        defs 10
        ld bc,#BC00
        out (c),c
        ld bc,#BD00
        out (c),c
        defs 293
        ld bc,#BD3F
        out (c),c
        defs 1
        ld bc,#BC02
        out (c),c
        ld bc,#BD2E
        out (c),c
        defs 1
        ld bc,#BC03
        out (c),c
        ld bc,#BD8E
        out (c),c
        jp sled
nx31:
; R52 low, VSYNC, burst R0=1
        ld hl,nx32 : ld (next),hl
        ld hl,ei32 : call store
        call sync
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,127 : djnz $
        nop
        ld bc,#7F9D
        out (c),c
        ld b,9 : djnz $
        nop
        ld bc,#BC03
        out (c),c
        ld bc,#BD81
        out (c),c
        nop
        ei
ei32:
        defs 6
        ld bc,#BC02
        out (c),c
        ld bc,#BD00
        out (c),c
        defs 6
        ld bc,#BC07
        out (c),c
        ld bc,#BD06
        out (c),c
        defs 10
        ld bc,#BC00
        out (c),c
        ld bc,#BD01
        out (c),c
        defs 293
        ld bc,#BD3F
        out (c),c
        defs 1
        ld bc,#BC02
        out (c),c
        ld bc,#BD2E
        out (c),c
        defs 1
        ld bc,#BC03
        out (c),c
        ld bc,#BD8E
        out (c),c
        jp sled
nx32:
; R52 low, VSYNC, burst R0=1
        ld hl,nx33 : ld (next),hl
        ld hl,ei33 : call store
        call sync
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,0 : djnz $
        ld b,127 : djnz $
        nop
        ld bc,#7F9D
        out (c),c
        ld b,9 : djnz $
        nop
        ld bc,#BC03
        out (c),c
        ld bc,#BD81
        out (c),c
        nop
        ei
ei33:
        defs 6
        ld bc,#BC02
        out (c),c
        ld bc,#BD00
        out (c),c
        defs 6
        ld bc,#BC07
        out (c),c
        ld bc,#BD06
        out (c),c
        defs 10
        ld bc,#BC00
        out (c),c
        ld bc,#BD01
        out (c),c
        defs 293
        ld bc,#BD3F
        out (c),c
        defs 1
        ld bc,#BC02
        out (c),c
        ld bc,#BD2E
        out (c),c
        defs 1
        ld bc,#BC03
        out (c),c
        ld bc,#BD8E
        out (c),c
        jp sled
nx33:
        jp ifin
SLEDLEN equ 4480
OUTBUF: defs 138
OUTEND:
sled    equ OUTEND
        save "../build/job_fast.bin",#4000,OUTBUF-#4000
