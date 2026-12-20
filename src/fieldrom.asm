; fieldrom.asm -- CRTC LAB TEST ROM: shows the CRTC type at power-up and runs the example, the controls and the demo, without any disc.
; A background ROM for slot 1..6 of a CPC 464 (built by tools/mkfield.sh). The programs are packed (tools/pack.py), unpacked to #4000 and checked.
; Technical information sourced from the "Amstrad CPC CRTC Compendium" by Longshot.
KMTEST  equ #BB1E
CHROUT  equ #BB5A
SETPEN  equ #BB90
SCRRST  equ #BC02
SETMODE equ #BC0E
FLYBACK equ #BD19
ROMON   equ #B900
ROMBACK equ #B90C
JOB     equ #4000
RUNNER  equ #9000
        include "../build/fieldsums.inc"  ; for each program its length and its 16-bit sum; SPK = sum of all packed bytes
        org #C000
        defb 1, 1, 0, 0
        defw names
        jp init
names:  defb "CRTC TES","T"+#80, 0
init:   push de : push hl
        ld a,h : cp #A0 : jr c,ino
        ld hl,runcode : ld de,RUNNER : ld bc,runend-runcode : ldir
        call RUNNER
ino:    pop hl : pop de : scf : ret
PID:    incbin "../build/id.pk"
PEX:    incbin "../build/example.pk"
PCO:    incbin "../build/controls.pk"
PIN:    incbin "../build/intro.pk"
PBE:    incbin "../build/beam.pk"
PT2:    incbin "../build/type2.pk"
runcode:
        org RUNNER,$
        ld a,1 : call SETMODE
        ld hl,ttitle : call puts
        ; ten times: are the bytes from the card right?
        ld bc,#0A00
ck:     push bc
        ld hl,PID : ld de,runcode-PID : call sum
        ld de,SPK : or a : sbc hl,de
        pop bc : jr nz,ck1 : inc c
ck1:    djnz ck
        ld a,c : ld (good),a
        ld hl,tabid : call runprg : jr nz,menu
        ld de,keep : ldir                ; the job returns HL = result, BC = length
menu:   ld a,1 : call SETMODE
        ld hl,ttitle : call puts
        ld hl,tcard : call puts
        ld a,(good) : cp 10 : ld hl,tgood : jr z,m1
        ld a,3 : call SETPEN
        ld hl,tbad
m1:     call puts
        call kind : ld (type),a
        add a,a : ld e,a : ld d,0 : ld hl,tnames : add hl,de : ld e,(hl) : inc hl : ld d,(hl) : ex de,hl
        push hl : ld hl,ttype : call puts : pop hl : call puts
        ld hl,tval : call puts
        ld a,(keep+12) : call hex : call spc
        ld a,(keep+35) : call hex : ld a,(keep+34) : call hex : call spc
        ld a,(keep+36) : call hex : call spc
        ld a,(keep+37) : call hex : call spc
        ld a,(keep+32) : call hex : call spc
        ld a,(keep+33) : call hex : call spc
        ld a,(keep+4) : call hex : call spc
        ld a,(keep+31) : call hex
        ld hl,tmenu : call puts
        ld a,(type) : cp 2 : ld hl,twarn : call z,puts
key:    call FLYBACK : halt
        ld a,64 : call KMTEST : ld hl,tabex : jr nz,go
        ld a,65 : call KMTEST : ld hl,tabco : jr nz,go
        ld a,56 : call KMTEST : ld hl,tabt2 : jr nz,go
        ld a,57 : call KMTEST : jr nz,demo
        ld a,47 : call KMTEST : jr z,key
flush:  call #BB09 : jr c,flush          ; the keys pressed here must not end up in BASIC
        ld a,1 : jp SETMODE
demo:   ld hl,tabin : call runprg : jp nz,menu
        ld hl,tabbe
go:     call runprg : jp menu

; runprg: HL -> source, length, sum: unpack to #4000, check, call; Z = ran, with the job's HL and BC
runprg: ld e,(hl) : inc hl : ld d,(hl) : inc hl : push de
        ld e,(hl) : inc hl : ld d,(hl) : inc hl : ld (wlen),de
        ld e,(hl) : inc hl : ld d,(hl) : ld (want),de
        pop hl : ld de,JOB
        call ROMON : push af : call unpack : pop af : call ROMBACK
        ld de,(wlen) : ld hl,JOB : call sum
        ld de,(want) : or a : sbc hl,de : ret nz
        call JOB
        push hl : push bc
        di : ld hl,crtc : ld bc,#BC00
cr1:    out (c),c : ld a,(hl) : inc hl : inc b : out (c),a : dec b
        inc c : ld a,c : cp 16 : jr nz,cr1
        ei : call SCRRST : ld a,1 : call SETMODE
        pop bc : pop hl : xor a : ret
; unpack: HL -> DE, format: tools/pack.py
unpack: ld a,(hl) : inc hl : or a : ret z
        ld b,0 : jp m,upm
        ld c,a : ldir : jr unpack
upm:    bit 6,a : jr nz,upfar
        and 63 : add a,2 : ld c,a : push bc
        ld c,(hl) : inc hl : jr upcopy
upfar:  and 63 : add a,3 : ld c,a : push bc
        ld c,(hl) : inc hl : ld b,(hl) : inc hl
upcopy: ld (upsrc),hl
        ld h,d : ld l,e : scf : sbc hl,bc        ; from here - offset
        pop bc : ldir
        ld hl,(upsrc) : jr unpack
; sum: 16-bit sum of DE bytes at HL, read with the upper ROM on -> HL
sum:    call ROMON : push af
        ld bc,0
su1:    ld a,(hl) : add a,c : ld c,a : jr nc,su2 : inc b
su2:    inc hl : dec de : ld a,d : or e : jr nz,su1
        pop af : push bc : call ROMBACK : pop hl : ret
; kind: the five facts as bits -> type 0, 1, 2, 3 (= 3 or 4), 4 (= unclear)
kind:   ld b,0
        ld a,(keep+12) : cp #30 : jr nz,k1 : set 0,b                                  ; R12 can be read
        ld a,(keep+4) : cp #30 : jr nz,k1 : set 4,b                                   ; R4 mirrors R12
k1:     ld hl,(keep+34) : ld de,75 : or a : sbc hl,de : jr nc,k2 : set 1,b            ; short VSYNC
k2:     ld a,(keep+37) : cp 2 : jr nc,k3 : set 2,b                                    ; R3=0: no HSYNC
k3:     ld a,(keep+32) : and 32 : jr nz,k4 : ld a,(keep+33) : and 63 : cp 32 : jr nz,k4 : set 3,b   ; status port
k4:     ld a,b
        ld c,0 : cp %00111 : jr z,k5
        inc c  : cp %01100 : jr z,k5
        inc c  : or a : jr z,k5
        inc c  : and %10111 : cp %10011 : jr z,k5
        inc c
k5:     ld a,c : ret
puts:   ld a,(hl) : or a : ret z
        call CHROUT : inc hl : jr puts
spc:    ld a,32 : jp CHROUT
hex:    push af : rrca : rrca : rrca : rrca : call hx1 : pop af
hx1:    and 15 : add #90 : daa : adc #40 : daa : jp CHROUT

tabid:  defw PID,LID,SID
tabex:  defw PEX,LEX,SEX
tabco:  defw PCO,LCO,SCO
tabin:  defw PIN,LIN,SIN_
tabbe:  defw PBE,LBE,SBE
tabt2:  defw PT2,LT2,ST2
crtc:   defb 63,40,46,#8E,38,0,25,30,0,7,0,0,#30,0,#C0,0
tnames: defw tn0,tn1,tn2,tn3,tn4
tn0:    defb "0   HD6845S or UM6845",0
tn1:    defb "1   UM6845R",0
tn2:    defb "2   MC6845",0
tn3:    defb "3 or 4   Amstrad ASIC",0
tn4:    defb "?   unclear, please photograph",0
ttitle: defb 15,1,"CRTC LAB TEST ROM",13,10,"Claude & LambdaMikel 2026",13,10,10,0
tcard:  defb 15,2,"Bytes from the card: ",0
tgood:  defb "all good",13,10,10,0
tbad:   defb "ERRORS, bad contact?",13,10,10,0
ttype:  defb 15,1,"CRTC TYPE ",0
tval:   defb 13,10,10,15,2,"Values ",0
tmenu:  defb 13,10,10,10,15,1,"1      short example, 12 seconds",13,10
        defb "2      control tests, 35 seconds",13,10,"3      the demo: light beam",13,10,"4      for types 0 1 2, 40 seconds",13,10,"SPACE  go on to BASIC",13,10,0
twarn:  defb 13,10,15,3,"Type 2: please press 4.",13,10,"1 to 3 are for type 0 and may hang here.",0
good:   defb 0
type:   defb 0
want:   defw 0
wlen:   defw 0
upsrc:  defw 0
keep:   defs 38,0
        org $$
runend:
        assert $ <= #FFFF
        defs #10000-$,#FF
        save "../build/TEST.ROM",#C000,#4000
