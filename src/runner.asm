; runner.asm -- the RAM part of LAB.ROM, copied to #9000 (see labrom.asm)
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

        org RUNNER
        ld hl,cread : call find : ret nc
        ld hl,cwrite : call find : ret nc
        ld hl,cmsg : call find : ret nc
        ld a,#FF : rst #18 : defw cmsg+1  ; no "retry, ignore or cancel" questions
        ld b,25 : call wait              ; lets the keyboard scan see ESC
        ld b,4
try:    push bc : call getmb : pop bc
        jr z,lab
        djnz try
bye:    xor a : rst #18 : defw cmsg+1
        ret
lab:    call esc : jr nz,bye
        ld hl,thello : call puts
        call getst : jr nz,loop
        ld a,(ST+1) : dec a : jr nz,loop ; state 1 at power-up: that job hung the machine
        ld a,3 : call state
        ld hl,thung : call puts

loop:   ld b,250 : call wait             ; lab.py uploads in this gap: a disc change in mid-command hangs PARADOS
        jr nz,bye
        call getmb : jr nz,loop
        call getst : jp nz,loop
        ld a,(ST+1) : or a : jp nz,loop  ; nothing new
        ld a,1 : call state : jp nz,loop
        ld hl,trun : call puts
        ld a,(MB+8) : call hex
        ; load the job
        ld hl,JOB : ld de,#0100 : ld a,(MB+9) : ld b,a
        ld c,#C1
ld1:    push bc
        rst #18 : defw cread+1
        pop bc
        jr nc,ldbad
        call next
        djnz ld1
        call JOB
        ld (reslen),bc
        ; put the display back
        push hl
        di
        ld hl,crtc : ld bc,#BC00
cr1:    out (c),c : ld a,(hl) : inc hl : inc b : out (c),a : dec b
        inc c : ld a,c : cp 16 : jr nz,cr1
        ei
        call SCRRST : ld a,1 : call SETMODE
        pop hl
        ; save the result, 512 bytes at a time
        ld a,(MB+10) : ld d,a : ld e,0   ; first result track
        ld c,#C1
        ld a,(reslen+1) : inc a : srl a  ; (len + 511) / 512 for len a multiple of 256, else one more at most
        inc a : ld b,a
sv1:    push bc
        rst #18 : defw cwrite+1
        pop bc
        jr nc,ldbad
        call next
        djnz sv1
        ld hl,(reslen) : ld (ST+2),hl
        ld a,2 : call state
        ld hl,tdone : call puts
        ld a,(MB+8) : call hex
        jp loop
ldbad:  ld a,4 : call state
        ld hl,tbad : call puts
        jp loop

; next: HL + 512, next sector, next track after #C9
next:   inc h : inc h
        inc c : ld a,c : cp #CA : ret nz
        ld c,#C1 : inc d : ret
; find: HL -> command byte, then 3 bytes for its far address; carry = found
find:   push hl : call FINDCMD
        ex de,hl : pop hl : ret nc
        inc hl : ld (hl),e : inc hl : ld (hl),d : inc hl : ld (hl),c
        ret
; getmb: read the mailbox; Z = a lab disc
getmb:  ld hl,MB : ld de,0 : ld c,#C1
        rst #18 : defw cread+1
        jr nc,nz1
        ld hl,MB : ld de,magic : ld b,8
gm1:    ld a,(de) : cp (hl) : ret nz
        inc hl : inc de : djnz gm1
        ret
nz1:    or 1 : ret
; getst: read the status sector; Z = it belongs to the job in the mailbox
getst:  ld hl,ST : ld de,0 : ld c,#C2
        rst #18 : defw cread+1
        jr nc,nz1
        ld a,(MB+8) : ld hl,ST : cp (hl) : ret
; state: write the status sector with state A; Z = written
state:  ld (ST+1),a
        ld hl,ST : ld de,0 : ld c,#C2
        rst #18 : defw cwrite+1
        jr nc,nz1
        xor a : ret
esc:    ld a,66 : jp KMTEST               ; NZ = pressed
; wait B frames; NZ = ESC was pressed
wait:   push bc : call FLYBACK : halt : call esc : pop bc : ret nz : djnz wait : xor a : ret
puts:   ld a,(hl) : or a : ret z
        call CHROUT : inc hl : jr puts
hex:    push af : rrca : rrca : rrca : rrca : call hx1 : pop af
hx1:    and 15 : add #90 : daa : adc #40 : daa : jp CHROUT

cread:  defb #84, 0,0,0
cwrite: defb #85, 0,0,0
cmsg:   defb #81, 0,0,0
magic:  defb "CRTCLAB1"
reslen: defw 0
crtc:   defb 63,40,46,#8E,38,0,25,30,0,7,0,0,#30,0,0,0
thello: defb " CRTC LAB 1 - waiting for jobs. Hold ESC for BASIC.",13,10,0
thung:  defb " The last job hung the machine.",13,10,0
trun:   defb " Running job ",0
tdone:  defb " Finished job ",0
tbad:   defb " Disc error.",13,10,0
        assert $-RUNNER<=#800
        save "../build/runner.bin",RUNNER,$-RUNNER
