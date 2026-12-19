; job_parity.asm -- VSYNC start and end times over 12 frames for each register set in confs_parity.inc
; Technical information sourced from the "Amstrad CPC CRTC Compendium" by Longshot.
; Every edge of PPI port B bit 0 pushes a count n: time since the previous edge = 15 + 11 n + 6 (n / 256) us.
        org #4000
        di
        ld (oldsp),sp
        ld sp,OUTEND
        ld ix,confs
        ld a,NCONF
next:   ld (left),a
        ; R4..R9 from the table, then 8 frames to settle
        ld bc,#BC04
regs:   out (c),c
        ld a,(ix+0) : inc ix
        inc b : out (c),a : dec b
        inc c : ld a,c : cp 10 : jr nz,regs
        ld b,#F5
        ld e,8
settle: ld hl,0 : call hi : ld hl,0 : call lo
        dec e : jr nz,settle
        ld hl,0 : call hi                ; now just after a rising edge
        ld e,FRAMES
        ld hl,0
frame:
w0:     in a,(c) : rra : jr nc,g0        ; VSYNC high: wait for the end
        inc l : jr nz,w0
        inc h : ld a,#20 : cp h : jr nz,w0
g0:     push hl : ld hl,0
w1:     in a,(c) : rra : jr c,g1         ; low: wait for the next start
        inc l : jr nz,w1
        inc h : ld a,#20 : cp h : jr nz,w1
g1:     push hl : ld hl,0
        dec e : jp nz,frame              ; adds 4 us before the next sample
        ld a,(left) : dec a : jr nz,next
        ld sp,(oldsp)
        ; R4-R9 back to normal (the runner restores all of them again)
        ld bc,#BC04 : ld hl,norm
back:   out (c),c : ld a,(hl) : inc hl
        inc b : out (c),a : dec b
        inc c : ld a,c : cp 10 : jr nz,back
        ei
        ld hl,OUTBUF : ld bc,OUTEND-OUTBUF
        ret
; wait for VSYNC high / low with a timeout; these use SP, which points into the result buffer's unused end
hi:     in a,(c) : rra : ret c
        inc l : jr nz,hi
        inc h : ld a,#20 : cp h : jr nz,hi
        ret
lo:     in a,(c) : rra : ret nc
        inc l : jr nz,lo
        inc h : ld a,#20 : cp h : jr nz,lo
        ret
norm:   defb 38,0,25,30,0,7
left:   defb 0
oldsp:  defw 0
        include "confs_parity.inc"
        align 256
        defs 16                          ; room for the last calls' return address
OUTBUF:    defs NCONF*FRAMES*4
OUTEND:
        save "../build/job_parity.bin",#4000,OUTBUF-#4000
