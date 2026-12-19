; job_parity2.asm -- does R6=R4+1 force the parity? Interlace sync (R8=1), R4=38, R7=30, R9=7.
; Technical information sourced from the "Amstrad CPC CRTC Compendium" by Longshot.
; Per set: R6=25 for 8+k frames, then per frame R6=a right after VSYNC starts, R6=b right after it ends.
; 12 frames are recorded from the first changed frame on. Count n: 32 + 11 n + 6 (n / 256) us since the previous edge.
FRAMES  equ 12
        org #4000
        di
        ld (oldsp),sp
        ld sp,OUTEND
        ld ix,sets
        ld a,NSETS
next:   ld (left),a
        ld de,#0426 : call wreg
        ld d,5 : ld e,(ix+0) : call wreg
        ld de,#0619 : call wreg
        ld de,#071E : call wreg
        ld de,#0801 : call wreg
        ld de,#0907 : call wreg
        ld b,#F5
        ld a,(ix+1) : add 8 : ld e,a
settle: ld hl,0 : call hi : ld hl,0 : call lo
        dec e : jr nz,settle
        ld d,(ix+2) : ld a,(ix+3) : ld iyl,a
        ld hl,0 : call hi
        ld e,FRAMES
        ld b,#BC : ld a,6 : out (c),a : inc b : out (c),d : ld b,#F5
        ld hl,0
frame:
w0:     in a,(c) : rra : jr nc,g0
        inc l : jr nz,w0
        inc h : ld a,#20 : cp h : jr nz,w0
g0:     push hl
        ld b,#BC : ld a,6 : out (c),a : ld b,#BD : ld a,iyl : out (c),a : ld b,#F5    ; 18 us
        ld hl,0
w1:     in a,(c) : rra : jr c,g1
        inc l : jr nz,w1
        inc h : ld a,#20 : cp h : jr nz,w1
g1:     push hl
        ld b,#BC : ld a,6 : out (c),a : ld b,#BD : out (c),d : ld b,#F5               ; 16 us
        ld hl,0
        dec e : jp nz,frame
        ld bc,4 : add ix,bc
        ld a,(left) : dec a : jp nz,next
        ld sp,(oldsp)
        ld de,#0500 : call wreg
        ld de,#0619 : call wreg
        ld de,#0800 : call wreg
        ei
        ld hl,OUTBUF : ld bc,OUTEND-OUTBUF
        ret
wreg:   ld b,#BC : out (c),d : inc b : out (c),e : ret
hi:     in a,(c) : rra : ret c
        inc l : jr nz,hi
        inc h : ld a,#20 : cp h : jr nz,hi
        ret
lo:     in a,(c) : rra : ret nc
        inc l : jr nz,lo
        inc h : ld a,#20 : cp h : jr nz,lo
        ret
left:   defb 0
oldsp:  defw 0
sets:   ; R5, k, a, b
        defb 0,0,40,40, 0,1,40,40, 0,2,40,40, 0,3,40,40      ; frozen
        defb 0,0,39,39, 0,1,39,39, 0,2,39,39, 0,3,39,39      ; R4+1
        defb 4,0,39,39, 4,1,39,39                            ; R4+1 with adjustment lines
        defb 0,0,31,25, 0,1,31,25                            ; C4=R6 reached twice per frame
        defb 0,0,30,40, 0,1,30,40                            ; R6=C4 written in mid-line, otherwise out of reach
setsend:
NSETS   equ (setsend-sets)/4
        align 256
        defs 16
OUTBUF: defs NSETS*FRAMES*4
OUTEND:
        save "../build/job_parity2.bin",#4000,OUTBUF-#4000
