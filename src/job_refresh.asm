; SEETHRU -- three levels of one layer within every line, steered by CRTC register 8 alone.   Amstrad / Schneider CPC, CRTC TYPE 0
; by Claude & LambdaMikel, 2026.  MIT licence.   Assemble with RASM;  MEMORY &3FFF : LOAD"SEETHRU.BIN" : CALL &4000
; Technical information sourced from the "Amstrad CPC CRTC Compendium" by Longshot.
;
; 222 lines, each one a CRTC frame of a single line (R4=R9=0), so C4=C9=0 on every one of them; R6=0; R1=64 > R0, so C0=R1 never comes.
;   R8=#10 (or #20): the whole picture      R8=#00: picture byte, border byte, picture byte ...      R8=#30: border only
        org #4000
        ei
        ld b,25 : call wait
        di
        ld hl,#5000 : ld de,#5001 : ld bc,#17FF : ld (hl),#FF : ldir
        inc hl : inc de : ld bc,#17FF : ld (hl),0 : ldir
        ld bc,#7F8C : out (c),c          ; ROMs off, mode 0
        ld hl,(#38) : ld (old38),hl
        ld hl,#C9FB : ld (#38),hl        ; interrupt routine: EI : RET
        ld hl,#C000 : ld a,#C0           ; the picture: 128 bytes of colour bars, four times, written before the show
bars:   ld (hl),a : inc l : ld (hl),a : inc l : ld (hl),a : inc l : ld (hl),a : inc hl
        ld d,a : ld a,l : rrca : rrca : and 31 : ld e,a : ld d,0 : push hl : ld hl,cols : add hl,de : ld a,(hl) : pop hl
        bit 1,h : jr z,bars
        ld bc,#7F0F : ld hl,inks+15      ; our own colours, past the firmware; it puts its own back later
ink:    ld a,(hl) : dec hl : out (c),c : out (c),a : dec c : jp p,ink
        ld hl,regs : call crtc
        ld b,#F5                         ; wait for the start of the second VSYNC from here
v0:     in a,(c) : rra : jr c,v0
v1:     in a,(c) : rra : jr nc,v1
v2:     in a,(c) : rra : jr c,v2
v3:     in a,(c) : rra : jr nc,v3
        ld bc,#7F9C : out (c),c          ; R52=0: the next interrupt comes 52 lines after the VSYNC
frame:  ei : halt
        di                               ; exact from here on
        defs 3
        ld hl,#0010                      ; H = half, L = full picture
        defs 2
        ld b,74 : djnz $
        defs 2
        ld bc,#BC0C : out (c),c : ld bc,#BD30 : out (c),c
        defs 6
        ld bc,#BC0D : out (c),c : ld bc,#BD00 : out (c),c
        ld b,6 : djnz $
        nop
        ld bc,#BC04 : out (c),c : ld bc,#BD00 : out (c),c                            ; from the next line on: frames of one line
        ld bc,#BC09 : out (c),c : ld bc,#BD00 : out (c),c
        ld bc,#BC08 : out (c),c : ld bc,#BD30 : out (c),c                            ; R8 stays selected
        ld bc,#7F10 : out (c),c : ld bc,#7F4A : out (c),c                            ; colour of the layer = border colour: yellow
        ld bc,#BD10 : out (c),c
        ld de,222*256+#30                ; D = lines, E = solid
        defs 13
; ---------------------------------------------------------------- this is all of it: 64 microseconds, one line
line:   out (c),h                        ; R8=#00: every second byte is border
        defs 8
        out (c),e                        ; R8=#30: border
        defs 8
        out (c),l                        ; R8=#10: picture
        defs 32
        dec d : jp nz,line
; ----------------------------------------------------------------
        ; The video fetches also refresh the RAM, one row per address bits 1-8. Lines that all show the same 128 bytes leave the rest
        ; without refresh: measured, the first bytes change after 8 seconds, and a real CPC crashes (emulators do not).
        ; So the invisible rest of the picture fetches another quarter of 512 bytes in every frame.
        ld bc,#BC0D : out (c),c
        ld a,(left) : rrca : rrca : and #40 : ld b,#BD : out (c),a
        ld b,10 : djnz $
        nop
        ld bc,#BC04 : out (c),c : ld bc,#BD15 : out (c),c                            ; the rest of the 312 lines: 22 rows of 4 lines
        ld bc,#BC09 : out (c),c : ld bc,#BD03 : out (c),c
        defs 2
        ld bc,#BC08 : out (c),c : ld bc,#BD30 : out (c),c                            ; nothing but border there
        ld bc,#7F10 : out (c),c : ld bc,#7F54 : out (c),c
        ld bc,#7F9C : out (c),c
        ld hl,(left) : dec hl : ld (left),hl : ld a,h : or l : jp nz,frame
        ld hl,rsl : ld de,rsl+1 : ld bc,303 : ld (hl),0 : ldir
        ld hl,#5000
ck:     ld a,h : cp #68 : ld a,#FF : jr c,ck1 : xor a
ck1:    cp (hl) : jr z,ck2
        ex de,hl : ld h,rsl/256 : ld l,e : call bump : ld a,d : sub #50 : ld l,a : ld h,rsl/256+1 : call bump : ex de,hl
ck2:    inc hl : ld a,h : cp #80 : jr nz,ck
        ld hl,(old38) : ld (#38),hl
        ld hl,normal : call crtc
        exx : out (c),c : exx            ; the firmware's mode and ROMs
        ei : ld b,25 : call wait
        ld hl,rsl : ld bc,305 : ret
bump:   inc (hl) : ret nz : dec (hl) : ret
wait:   push bc : call #BD19 : halt : pop bc : djnz wait : ret
crtc:   ld bc,#BC00
cr1:    out (c),c : ld a,(hl) : inc hl : inc b : out (c),a : dec b
        inc c : ld a,c : cp 14 : jr nz,cr1
        ret
regs:   defb 63,64,51,#8E,21,0,0,7,0,3,0,0,#30,0
normal: defb 63,40,46,#8E,38,0,25,30,0,7,0,0,#30,0
cols:   defb #C0,#0C,#CC,#30,#F0,#3C,#FC,#03,#C3,#0F,#CF,#33,#F3,#3F,#FF,#C0,#0C,#CC,#30,#F0,#3C,#FC,#03,#C3,#0F,#CF,#33,#F3,#3F,#FF,#C0,#0C
left:   defw 400                         ; 12 seconds
old38:  defw 0
inks:   defb #54,#44,#58,#56,#5C,#46,#5D,#55,#4C,#57,#52,#5F,#4D,#53,#5E,#40
        align 256
outbuf:
rsl:    defs 304,0
        defb 40
outend:
        save "../build/job_refresh.bin",#4000,$-#4000
