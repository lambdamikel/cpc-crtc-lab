; crtcid.asm -- four CRTC type tests (Compendium 1.11, ch. 21 and 28); called from CRTCID.BAS, fills RES
; Technical information sourced from the "Amstrad CPC CRTC Compendium" by Longshot.
        org #8000
        di
        push ix : push iy
        ; --- 1. read registers: R14/R15 get known values, then 0..31 are read at &BF00
        ld de,#0E15 : call wreg
        ld de,#0FAA : call wreg
        ld de,#0C30 : call wreg          ; same value MODE 1 uses
        ld hl,REGS : ld e,0
rdreg:   ld b,#BC : out (c),e
        ld b,#BF : in a,(c)
        ld (hl),a : inc hl
        inc e : ld a,e : cp 32 : jr nz,rdreg
        ld de,#0E00 : call wreg
        ld de,#0F00 : call wreg
        ; --- 2. status port &BE00 for about 1.5 frames: which bits are ever 0, ever 1
        ld hl,#FF00                      ; h = and, l = or
        ld de,2000
st:     ld b,#BE : in a,(c)
        ld c,a
        or l : ld l,a
        ld a,c : and h : ld h,a
        dec de : ld a,d : or e : jr nz,st
        ld a,h : ld (STAND),a
        ld a,l : ld (STOR),a
        ; --- 3. VSYNC length with R3=#8E (PPI port B bit 0), 10 us per count
        ld de,#038E : call wreg
        ld b,#F5
        call vlow : call vhigh : call vlow : call vhigh
        ld hl,0
vl:     in a,(c) : rra : inc hl : jr c,vl
        ld (VSLEN),hl
        ; --- 4. interrupts during one frame, R3 normal, then HSYNC width 0
        ld bc,#7F8D : out (c),c          ; both ROMs off, mode 1
        ld hl,(#38) : ld (sav),hl
        ld a,(#3A) : ld (sav+2),a
        ld a,#C3 : ld (#38),a
        ld hl,isr : ld (#39),hl
        call count : ld (INORM),a
        ld de,#0380 : call wreg
        call count : ld (IZERO),a
        ld de,#038E : call wreg
        ld hl,(sav) : ld (#38),hl
        ld a,(sav+2) : ld (#3A),a
        exx : out (c),c : exx            ; the firmware keeps its Gate Array setting in BC'
        pop iy : pop ix
        ei
        ret

; wreg: CRTC register d = e
wreg:   ld b,#BC : out (c),d : inc b : out (c),e : ret
; wait for VSYNC low / high, with a timeout (a missing VSYNC must not hang the machine)
vlow:   ld hl,0
vlow1:  in a,(c) : rra : ret nc : dec hl : ld a,h : or l : jr nz,vlow1 : ret
vhigh:  ld hl,0
vhigh1: in a,(c) : rra : ret c : dec hl : ld a,h : or l : jr nz,vhigh1 : ret
; count interrupts for 20 ms
count:  ei : nop : di                    ; take a pending one first
        xor a : ld (ICNT),a
        ei
        ld de,2850                       ; 7 us per turn
cl:     dec de : ld a,d : or e : jr nz,cl
        di
        ld a,(ICNT) : ret
isr:    push af : ld a,(ICNT) : inc a : ld (ICNT),a : pop af : ei : ret
sav:    defs 3
ICNT:   defb 0

        org #8200
REGS:   defs 32                          ; 8200 registers 0..31 as read
STAND:  defb 0                           ; 8220
STOR:   defb 0                           ; 8221
VSLEN:  defw 0                           ; 8222
INORM:  defb 0                           ; 8224
IZERO:  defb 0                           ; 8225
