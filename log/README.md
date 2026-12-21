# Lab log
Written by Claude during the work, failures included. Chapter numbers refer to the "Amstrad CPC CRTC Compendium" 1.11 (English) by Longshot.
The films are not in the repository (2 GB); pictures made from them are.
One set of files per job run on the real CPC 464: NNNN-name.job (the code), .res (bytes returned), .txt (time, state, bytes in hex).
Machine: Schneider CPC 464, BASIC 1.0, PARADOS 1.1 in ROM 7, LambdaSpeak AI card, CTM 644 colour monitor.

- 0001 job_id (2026-12-19): CRTC type 0. R12 readable (30), VSYNC 8 lines (count 51), no interrupts with R3=0 (0 of 6),
  R4 does not mirror R12, R31 = 0, &BE00 constantly 78. R16/R17 (light pen) read 17 AF. Gate Array number unknown.
- 0002 job_id: never ran. The upload arrived while PARADOS was reading the disc and hung it; runner and lab.py now keep clear of each other.
- 0003-0005 job_id: three in a row after one power cycle, 0004 and 0005 unattended. Same type 0 result; VSYNC count 51, 51, 50.
  R16/R17 read 13 AD in all three (17 AF before the power cycle): the light pen latch keeps whatever it caught at power-up.
- 0006 parity: frame period and VSYNC width for R8 x R6 x R5. (a) R8=31/33 (BORDER ON) keeps ALL interlace timing: compendium 19.2 (note)
  says the interlace bits are not considered then. (b) Parity frozen odd stays odd (extra line every frame): the formula in 19.8.1 is
  wrong as written. (c) R6=0 toggles the parity normally. (d) R6=R4+1 counts as "C4 reaches R6" when R5 > 0.
- 0007 parity2: with R6=R4+1, R5=0, R8=1 an odd start gives one 313-line frame, then even for good; an even start stays even (2 runs
  each). So this FORCES even parity in one frame, no detection. R6=C4 written in mid-line also counts. Reaching R6 twice in a
  frame changes nothing more (the bit is set from ParityFrame, not flipped). The compendium (19.5.2) says several methods exist, not this one.
- 0008 c9: microsecond sync verified (R7=C4 blocked at C0=0,1, works from 2; R9 equal->different at C0=63 moves C4 and C9).
  Idea REFUTED: R9 different->equal at C0=63 resets C9 AND moves C4 like any earlier write. Last line, R5=0: R9=0 or R4=39 landing at
  C0=1 gives an adjustment of 24 lines (C9 8..31 until it wraps); at C0=0 the last line is cancelled, C4 stays 38. R4 rewritten to
  C4 during the adjustment (C9 <= 7) starts the adjustment again (+8 lines); MAME does the same.
- 0009, 0010 skew1: no usable pictures (webcam fell off the USB hub after 3-5 s, films deleted); the CPC side ran normally.
- 0011 skew1: photos of setups 00-03 only (R6=25, R1=40), then the camera was lost. R8=10/20 delay the displayed window by 1/2
  characters, the data does not move (first character shown is the 2nd/3rd), R8=30 = all border. As documented, nothing new.
- 0012 skew2 (R6=0 conflict with each skew): ran on the CPC, NO photos (camera gone, USB error -71). Result unknown, repeat it.
- 0013 fast: time of the first interrupt, exact to 1 us (tools/intjob.py), 17 trials twice, both runs always equal, all as predicted.
  R2=0: one HSYNC per max(R0+1, R3l+1) us, rounded up to a multiple of R0+1 (R0=0/R3l=1: 2 us; 0/2: 3; 1/2: 4), and R52 counts every one.
  VSYNC started by R7=C4 on line 121, burst from line 122 C0=0: 2nd HSYNC ends at 122.3, interrupt at 122.4 when R52>=32; when
  R52<32 it is cleared there and the next interrupt comes 52 HSYNCs later (123.44). The parts (2 us HSYNC, reset on the 2nd HSYNC)
  are in the compendium; whether the combination is known has NOT been checked yet. Picture/monitor lock: unknown, needs the camera.
- onevs (built, not run yet): the same burst with a picture. Top: does the black after VSYNC end early? Middle: does the picture stay locked?
- Camera moved from the hub to a port on the PC: 897 frames in 30 s, no drop-out. All films since 0015 are complete.
- 0014 photo: title screen for a photo, no experiment. It left pen 4 set, so the labels of 0015 are invisible (fixed in visjob.py).
- 0015 onevs, film + 0015-onevs-left-border-over-time.png (left border, one strip per 1/3 s). Setups told apart by their order.
  Extra VSYNC at line 121: normal speed = 26 black lines; 27 us burst = about 12 black lines (26 minus the ~14 fast HSYNCs, as predicted);
  53 us burst = one or two black lines, hardly more than the same burst without a VSYNC. So the Gate Array's 26-HSYNC black CAN be cut to
  about one line, and to lengths in between. The picture stayed locked in all setups - also with the normal-speed extra VSYNC, so the
  lock is not a merit of the burst (the CTM 644 ignores a VSYNC that early in the frame).
  Top bursts: no visible difference, as the monitor shows nothing before about line 34 anyway (16.1). Not proof that they work.
- 0016 skew2, film + 0016-skew-R6-zoom.png. R6=0 on C4=C9=0 replaces every second byte by border with R8=00; with R8=10 or 20 the
  alternation is GONE and the picture is complete (only shifted by the skew), same with R1=64. R8=30 = all border. Not in the compendium
  at 18.3.2. Use so far: none, it gives what R6=25 gives.
- Prior art, quick look only (two web searches, compendium 16.1, 16.2.1): any HSYNC counts for V26 and black ends after the 26th
  are known; no mention found of shortening it. The PPI "fake VSYNC" (7.3) is another trick. No claim of novelty yet.
- 0017 flyback, film, -avg/-diff.png. Idea: end the 26-line black within 2 lines of the C-VSYNC start, so that the beam draws during the
  vertical flyback. REFUTED on the CTM 644: with the border white from line 1 to 34 and the black ended on line 3, 4, 5, 6 or 8 (averages of
  102 frames each) there is no line anywhere on the tube compared with the same timing without white. The monitor blanks its own flyback.
- 0018 hfly, film, -avg/-diff.png. Idea: HSYNC shortened to 6 us, bright border while the beam flies back to the left (C0=52-59), giving a
  haze over the line = shades beyond 27 colours. REFUTED on the CTM 644: white, red, blue in lines 130-229 differ from black by nothing
  above the noise (about 1 of 255 levels, no band edge). The monitor blanks the horizontal flyback as well.
- 0019 glass1, film, -avg.png. R6=0 with every line C4=C9=0, R1=64: R8 switches WITHIN the line, exact to one character, between picture
  (R8=10 or 20), half picture / half border bytes (00) and border (30). Window, three levels side by side, diagonal and a see-through
  ellipse all shown; nothing is drawn in RAM. Compendium 18.3.2 knows the alternation and that R6>0 cancels it; skew cancelling it and the
  use as a transparent layer are not mentioned there. Prior art elsewhere not checked yet.
- 0020 glass2 (tools/mkglass.py), film: 200x60 mode 0 picture doubled, full width, lake = the same lines read backwards with ripples, own
  address for each of 180 lines (R4=R9=0), see-through disc 120 lines high made only by two R8 writes per line. Moving it left/right = starting
  the line code earlier/later, up/down = entering it at another line; no screen RAM is written for the disc. Ran at the first try.
  Flaw: stray lines at some disc positions, where R12 and R13 fall on different sides of the line change.
- 0021 edges, film: the limits measured with the disc off. Both address writes in time up to position 8, one late 9-19, both late from 20
  (assumed: 9 and 20). So R12/R13 must land at C0=62 or earlier by my clock to count for the next line.
- 0022 glass2 with these limits: no stray lines in the pictures looked at; the worst-scoring frame is only the camera's shutter.
  glass-disc-clip.mp4 and glass-disc-photo.png are from this run. Remaining blemish: one character of border at the left edge (the skew
  delay) and a border line above and below.
- Prior art so far: four web searches, nothing about a see-through layer from R6=0 + skew; far from enough for a claim.
- 0023, 0025, 0026 beam (tools/mkbeam.py): UFO with a sweeping see-through light beam, its mirror image in a rippling lake, then a
  waving ribbon. First run on the real 464 right at once. Checksums of all displayed memory (3 x 2000 bytes) equal before and after:
  9a1c b941 dcf6. 0028: the same with music (own tune, AY player in the free time of the frame); checksums equal again.
- (0025: beam run for still photos, its result not collected. 0034, 0035: title screen for camera calibration.)
- 0024 controls: window C0 10-30. R8 window = layer; R6 window (1 -> 0 -> 1) with R8=#00 = the SAME picture, so a see-through zone by
  itself can be had by the R6 way that compendium 18.3.2 hints at; R6 window with R8=#10 = nothing: skew suppresses the conflict;
  R8 window with R6=1 = nothing: it needs the R6=0 conflict; R1=40 works too; R9=1: only every second line alternates.
- 0027 glass2 filmed again (camera brightness 48). Bright scenes flicker on film, see "camera".
- 0029 beam, 10 s, first sound test. 0030 title screen, 0031 beam 48 s with sound (MASTER, log/master/raw-beam.mkv, demo from 14.27 to
  61.90 s, no lost camera frames, picture steady), 0032 intro: title + three text pages (log/master/raw-intro.mkv, 26 s, starts near 9 s).
  Microphone recording compared with MAME's sound as spectrograms: same notes; the webcam's microphone loses the bass.
- Camera: ignores exposure_time_absolute in mode 1 and shortens the exposure in bright scenes (mode 2: black). Flicker repeats every 3
  camera frames; for the still title take the lightest of 3 neighbouring frames (RGB, not YUV). Beam and text pages need nothing.
- 0033 example (example/seethru.asm): all three levels in each line by 4 writes to R8. Picture right, but the CPC crashed at the end.
  0036: picture as wanted (full | half | solid | full), crash again after 12 s. MAME never crashes.
  Idea: the video fetches refresh the RAM, and 128 bytes shown on every line are not enough. First cure (256 bytes) FAILED: 0037, 0038.
- 0039-0042 refresh (tools/mkrefresh.py, an_refresh.py): 12 KB pattern, changed bytes counted after the show. 1 s, 3 s, 6 s: none.
  8 s: 18 bytes changed, all at low bytes 82/83, E8/E9 in odd pages: address bits 7 and 8 set -> RAM rows = address bits 1-8, a full
  refresh takes 512 bytes. (One counter, low byte 00, was itself wrong: 131, not in the page sums.)
  0043: all four quarters of 512 bytes fetched, 8 s: 0 changed. 0044: only two quarters, 8 s: CPC crashed. One run each.
- Prior art, more: CPCWiki knows "split border" (R8 forcing the border within a line); compendium 18.3.2 has the R6=0 alternation, its
  cancelling by R6>0 and zones by R6; 19.2.5 removes ONE border byte between lines by skew on CRTC 0. Not found: skew suppressing the
  whole alternation, R8 as a three-level layer. cpcwiki.eu and cpcrulez.fr refuse automated reading (403), so unread: CRTC page, WACCI part 1,
  "The mighty CRTC 6845". Say so in the README.
- 0045 example with the cure: full 12 s, ended normally.
- 0046 r6under30, film, -avg.png: the question left open in compendium 19.2.2 ("To be tested"). R8=#30 from line 132 to 172, C4=R6=10 at line 152.
  With R6=25 the picture returns at line 172; with R6=10 it does NOT, also not when R6 goes back to 25 at line 180. So BORDER R6 becomes
  active under BORDER ON as well, and R8=#00 does not cancel it (CRTC 0, one run, 4 s per setup).
- 0047, 0048: opening and demo filmed again with sound in a darker room.
- The disc image was run in MAME as a CPC 464: every menu entry runs and returns (without the effect, MAME does not know it).
- After the experiment, on the PC: seethru, controls, beam and r6under30 in ACE-DL (build 9 Dec 2026) and AMSpiriT Lite 1.16.0 (SDL), CRTC 0.
  Both have the R6=0 alternation and the R6 window. Neither has the skew cancelling it: window 00 is striped over the whole line, 02 shows a
  window where the real chip shows none. R8=#30 during the alternation: AMSpiriT border, ACE-DL no effect. r6under30: both like the real CPC.
  MAME 0.285 as a CPC 464: 00 only border, 01 and 02 no window, R8=#30 ignored; r6under30: the border stays, as on the real CPC.
- **CPC 2, another CPC 464 of LambdaMikel (2026-12-19), CRTC type 0.** Run from src/fieldrom.asm (TEST.ROM, no disc), filmed; pictures in log/cpc2.
  At first the card was not read reliably: random ROM numbers. Cleaning the expansion port cured that; the ROM's check
  of its own bytes says "all good". Type values: R12 30, VSYNC count 0032, interrupts 06/00, R4 00, R31 00; status port &BE00 reads FF (CPC 1: 78).
  Short example: full | half | solid | full, as on CPC 1. Controls: 00, 01, 04, 05 window, 02 and 03 no window, as on CPC 1.
  Later the same evening also the light beam (full 48 s, correct) and key 4 (jobs/type2.py, the version made for the CPC 664): test4-00 to 06, window in 00, 01,
  04, 05, none in 02 and 03, and 06 shows half, solid, half. The card's disc drive hung in this machine; the ROM worked. That was the card's firmware, not this CPC:
  a timing race in how it watched for writes, found and fixed on 2026-12-21 (since then CAT works there).
  So the skew effect is not a property of one single chip. Chip maker and Gate Array number of both machines still unknown.
- **CPC 3, another CPC 464 of LambdaMikel (2026-12-19), CRTC type 0.** The same ROM, now with the demo in it; pictures in log/cpc3. Card bytes all good.
  Type values as CPC 1 (status port 78). Short example and all six controls as on CPC 1 and 2. Light beam correct; it ran 22 s, then the CPC
  started anew (not known whether by hand); a second run lasted the full 48 s and returned to the menu. CPC 2 and 3 ran with BASIC 1.1; all these machines can be switched between BASIC 1.0 and 1.1,
  so the BASIC version says nothing about the age of the machine.
- **CPC 4, another CPC 464 of LambdaMikel (2026-12-19), CRTC type 0.** The same ROM; pictures in log/cpc4. Card bytes all good. Status port FF, as CPC 2.
  Short example, all six controls and the light beam as on CPC 1 and 3.
- **CPC 5, another CPC 464 of LambdaMikel, a later cost-reduced board (power and monitor sockets on the left), CRTC type 1, UM6845R (2026-12-19).**
  The same ROM; pictures in log/cpc5. Card bytes all good. Type values 00 0066 06 00 00 20 00 FF: R12 not readable, VSYNC always 16 lines, status port
  only bit 5, R31 reads FF. Short example: the whole screen border colour, as both emulators showed for type 1 before the test. Controls: 00, 04, 05 (R6=0 for
  the whole line): all border. 01 (R6=0 only in the window): solid border from the window's left edge to the end of the line, also after R6 is set back to 1;
  02, the same with R8=10: no difference to 01, so no skew. 03 (R6 not 0): plain picture. Light beam: the whole screen in the beam's changing colour.
  No alternation and no see-through layer anywhere. Every program returned to the menu.
  The same controls in the emulators set to type 1 (log/cpc5/controls-real-amspirit-acedl.png; rows: CPC 5, AMSpiriT Lite 1.16.0, ACE-DL 9 Dec 2026): AMSpiriT
  agrees with CPC 5 in all six, down to the short dashed line in 05. ACE-DL agrees in 01, 02 and 03; in 00, 04 and 05 its border also covers the lines below,
  where CPC 5 and AMSpiriT show the picture and the text again.
- **CPC 464 portable, another CPC 464 of LambdaMikel with a built-in LCD, CRTC type 1, UM6845R (2026-12-19).** The LCD stayed blue at first, so the tests were shown on the
  same CRT monitor as before. The same ROM; pictures in log/cpc464-lcd. Card bytes all good, type values as CPC 5. Key 4 (jobs/type2.py, the first time on type 1,
  run twice): 00, 04, 05, 06 all border, 05 with the short dashed line that CPC 5 also has; 01 and 02 solid border from the window's left edge to the end of the line;
  03 plain picture. Original controls (key 2): as CPC 5 in all six. Light beam: the whole screen in the beam's changing colour. The short example was not run.
  Later the LCD came back, and key 4 ran on it once more (lcd-00 to 06): the same result. It holds the one-line frames without a jump; only when one setup
  changes to the next it loses sync for a moment.
- **CPC 664 of LambdaMikel, CRTC type 2, MC6845 (2026-12-19).** Type values 00 0066 06 06 FF FF 00 00 (R3=0 still gives an HSYNC). Card bytes all good.
  The type 0 programs lose the picture on type 2 (seen in two emulators, so not run here): one-line frames need C9<>R9 on the last character of every HSYNC, and
  the short example's HSYNC runs over into C0=0 (compendium 12.4, 15.6). jobs/type2.py takes care of both; it is key 4 of the test ROM and runs on types 0, 1 and 2.
  Pictures in log/cpc664. 00, 04, 05: the alternation in the whole line, R8 makes no window. 01, 02: the R6 window is there with R8=00 and with R8=10 alike.
  03: plain picture. 06 (R8 10 00 30 00 10): the alternation everywhere, no levels. So type 2 has the alternation, as the compendium says, and R8 has no influence on it.
  test4-real-amspirit-acedl.png: AMSpiriT agrees in all seven. ACE-DL agrees in five; in 01 and 02 it shows no window where the real chip has one.
  The emulator pictures were made before the test.
