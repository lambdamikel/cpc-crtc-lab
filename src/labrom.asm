; labrom.asm -- CRTC LAB: a background ROM that runs test jobs from the disc in the card's drive.
; At the ROM walk it looks for a lab disc; without one (or with ESC held) the CPC starts as usual.
; Disc (40 tracks, sectors #C1-#C9): track 0 #C1 mailbox  "CRTCLAB1", job number, sector count, first result track
;                                    track 0 #C2 status   job number, state, result length (w)
;                                    track 1..  job code, loaded at #4000 and called there
;                                    then the result; the job returns HL = address, BC = length
; state: 0 new, 1 started, 2 done, 3 found started at power-up = the job hung
KMTEST  equ #BB1E
CHROUT  equ #BB5A
SETMODE equ #BC0E
SCRRST  equ #BC02
FLYBACK equ #BD19
FINDCMD equ #BCD4
RUNNER  equ #9000
MB      equ #9800                       ; mailbox sector
ST      equ #9A00                       ; status sector
JOB     equ #4000

        org #C000
        defb 1, 1, 0, 0
        defw names
        jp init
names:  defb "CRTC LA","B"+#80, 0

init:   push de : push hl
        ld a,h : cp #A0 : jr c,ino       ; not enough free memory below HIMEM
        ld hl,runcode : ld de,RUNNER : ld bc,runend-runcode : ldir
        call RUNNER
ino:    pop hl : pop de
        scf : ret

runcode:  incbin "../build/runner.bin"
runend:
        defs #4000-($-#C000),#FF
        save "../build/LAB.ROM",#C000,#4000
