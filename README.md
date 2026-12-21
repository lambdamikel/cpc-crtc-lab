# CRTC LAB

**Can an AI find something new in a chip that people have explored for 40 years?**

[![The demo, filmed from the CPC's monitor](images/beam.gif)](https://www.youtube.com/watch?v=T3083oK_3bw)

*A real Schneider CPC 464 with a CRTC type 0, filmed by the webcam that was used for the experiment. The light beam and its mirror image are
not drawn. They are the border, let through by two writes to CRTC register 8 in every line. Click the picture for the
[video with sound on YouTube](https://www.youtube.com/watch?v=T3083oK_3bw)* (also as a file in the [release](https://github.com/lambdamikel/cpc-crtc-lab/releases/latest)).

On a CPC forum somebody claimed that an AI can never come up with a new CRTC trick, because it cannot discover or invent anything. LambdaMikel
disagreed, and set up an experiment: a real CPC, a cable to send programs into it, a camera on its monitor, and an AI (Claude) that writes
the programs, looks at the result and decides what to try next. This repository holds the result, the complete log including the failures, and
everything needed to repeat it.

**The result in one paragraph.** On a CRTC type 0, with R6=0 and every line its own one-line CRTC frame (C4=C9=0), the chip shows picture and
border alternately, every 0.5 µs. That is documented. What we did not find documented is that the *display skew* bits of R8 switch this
alternation off completely, and that R8 can do so within a line, exact to one character. One register then gives three levels of a layer in the
border colour: nothing (R8=#10 or #20), half (#00), solid (#30). The result is a see-through layer of almost any shape that costs two OUTs
per line and does not touch the picture in RAM.

**Checked on seven CPCs.** The effect is there on all four CPC 464s with a CRTC type 0 that we could test. It is not there on type 1 (two CPCs) and not on
type 2 (one CPC), see [Other CPCs and CRTC types](#other-cpcs-and-crtc-types). A forum reader found the same on type 4 and on another type 1.
So this is a trick for type 0 only. What the CPC community said: [Reactions from the CPC community](#reactions-from-the-cpc-community).

**What we claim, and what we don't.** We know of no earlier example. That is not proof that there is none: see [How new is it?](#how-new-is-it)
If you know one, please open an issue, and it will be named here.

Contents: [The setup](#the-setup) · [The trick](#the-trick) · [Other CPCs and CRTC types](#other-cpcs-and-crtc-types) · [How new is it?](#how-new-is-it) ·
[Compendium: open points, gaps and errors](#the-compendium-open-points-gaps-and-errors) · [What emulators show](#what-emulators-show) ·
[What failed](#what-failed) · [Try it](#try-it) · [Limits](#limits) · [Credits](#credits)

---

## The setup

| | |
|---|---|
| ![The lab with the title screen](images/setup-1.jpg) | ![The lab with the glass disc demo](images/setup-2.jpg) |

1. Claude writes a Z80 test program on the PC, and checks in MAME that it ends properly.
2. The program goes over USB into the [LambdaSpeak AI card](https://github.com/lambdamikel/lambdaspeak4), as a disc in the card's floppy drive.
3. A small ROM in the CPC ([src/labrom.asm](src/labrom.asm), [src/runner.asm](src/runner.asm)) starts by itself at power-on, finds the program,
   runs it and writes results back to the same disc. Claude reads them over USB. No typing, no emulator in the loop.
4. A USB webcam films the monitor. Scripts cut the film into the single test setups, average the frames and subtract them from each other
   ([tools/film.sh](tools/film.sh), [tools/cmpfilm.py](tools/cmpfilm.py)).
5. Claude looks at the pictures and numbers, and decides what to do next.

Machine: Schneider CPC 464, BASIC 1.0, PARADOS 1.1, colour monitor CTM 644. CRTC **type 0** was measured, not assumed (job 1: R12 readable,
programmable VSYNC length, no HSYNC with R3=0, no status register). The Gate Array's number is unknown.

**Who did what.** LambdaMikel had the question, built the card, set up machine and camera, switched the CPC off and on after crashes, and
gave no CRTC ideas. A boot ROM instead of typing, a more impressive demo, music and the text pages of the video were LambdaMikel's suggestions.
The test ideas, the programs, the measurements, their evaluation and this text are Claude's. The log was written during the work:
[log/README.md](log/README.md), 48 runs on one day.

---

## The trick

### The state you need

| Register | Value | Why |
|---|---|---|
| R4, R9 | 0, 0 | every line is a complete CRTC frame, so C4=C9=0 on each of them (line-to-line rupture) |
| R6 | 0 | C4=R6 on every line: the conflict |
| R0 | 63 | normal line length |
| R1 | 64 | C0=R1 never comes, so the picture fills the whole line. R1=40 works as well (job 24) |
| R12, R13 | any | a new address for each line, if you like. They must be written by C0=62 to count for the next line (job 21) |

Above and below the band, the rest of the 312 lines is an ordinary frame that contains the VSYNC.

### What R8 does in this state

P = picture byte, B = border byte, 0.5 µs each; one CRTC character is two of them.

```
C0              |  n  | n+1 | n+2 | n+3 |
R8 = #10, #20   | P P | P P | P P | P P |    full picture (later by the skew of 1 or 2 characters)
R8 = #00        | P B | P B | P B | P B |    half picture, half border: the see-through level
R8 = #30        | B B | B B | B B | B B |    border
```

A write to R8 takes effect within the line, exact to one character. `OUT (C),r` takes 4 µs, so the edges of the layer can be anywhere, but two
edges in the same line have to be at least 4 characters apart.

This is all of it, 64 µs, one line. Register 8 is already selected, B=#BD, H=#00, E=#30, L=#10:

```z80
line:   out (c),h          ; R8=#00: every second byte is border
        defs 8
        out (c),e          ; R8=#30: border
        defs 8
        out (c),l          ; R8=#10: picture
        defs 32
        dec d : jp nz,line
```

And this is what it looks like on the real machine: picture, half, solid, picture.

![Three levels in every line](images/example.png)

*(The layer is bright yellow; the camera overexposes it to white.)* The complete program is [example/seethru.asm](example/seethru.asm), 85 lines.

### The controls

The obvious question is which part of this is really needed. Job 24 compared the same window (C0 10 to 30) made in different ways:

![Control experiments](images/controls.jpg)

| Setup | Result |
|---|---|
| 00: R6=0, R8 = #10, #00, #10 | the see-through window |
| 01: R8=#00 all the time, R6 = 1, 0, 1 | **the same window.** This is the way that the compendium hints at (18.3.2) |
| 02: R8=#10 all the time, R6 = 1, 0, 1 | nothing: with skew on, R6=0 has no effect |
| 03: R6=1, R8 = #10, #00, #10 | nothing: without the conflict, R8 has nothing to switch |
| 04: as 00, but R1=40 | the window |
| 05: as 00, but R9=1 | only every second line alternates, because C9=0 on every second line only |

So a see-through zone as such can also be had with R6. What the R8 way adds is the third level, and that all three come from one selected
register: no reselecting between the edges, hence closer edges and simpler line code.

### Why does skew cancel it?

We don't know. A simple model would be that the delayed display signal is sampled once per character, so a change in the middle of a character
gets lost. But the border byte between two lines with R1>R0 reportedly does *not* vanish with skew, it grows to a whole character (CPCWiki;
compendium 19.2.4 describes it similarly), and the simple model cannot give both. A look at the decapped chip might.

### What the demo does with it

[tools/mkbeam.py](tools/mkbeam.py) generates the demo of the film. 224 lines, each with its own address. 254 small line routines, one for every
possible pair of edges, are reached by `RET` from a table with one entry per line: `[routine][R12/R13 of the next line]`. Changing the shape
means changing table entries, in the free time of the frame; so do the lake's ripples. A three-voice tune fits in there as well.

No byte of the picture is written while the show runs. This was measured: the program returns checksums of all displayed memory (3 × 2000 bytes)
from before and after, and they were equal every time. (The line routines live in RAM that is never displayed.)

### A trap: the RAM forgets

The short example first crashed the real CPC after some seconds, and never in the emulator. The reason: the video fetches also refresh the
dynamic RAM, and lines that all show the same 128 bytes leave most of it without. Jobs 39 to 44 measured it with a 12 KB test pattern: no changes after
1, 3 and 6 seconds; after 8 seconds 18 changed bytes, all at addresses with bits 7 and 8 set. A first cure that fetched 256 different bytes
per frame was not enough (the CPC crashed again); with all 512 bytes (address bits 1 to 8) nothing changed any more. So if you repeat a line
over the whole screen, let the rest of the frame fetch something else.

---

## Other CPCs and CRTC types

The first version of this page had one machine behind it. On the same evening LambdaMikel put six more on the bench, one after the other, with
the same monitor and the same camera. The programs came from a ROM this time ([rom/TEST.ROM](rom/TEST.ROM)), which also determines the CRTC type.

| Machine | CRTC | R6=0 alternation (known) | R8 switches it off (the trick) |
|---|---|---|---|
| Four CPC 464 | type 0 | yes | **yes, on all four** |
| Two CPC 464, one with the later cost-reduced board, one rebuilt as a portable | type 1, UM6845R | no, solid border | no, on both |
| CPC 664 | type 2, MC6845 | yes | **no** |
| CPCs of TheRewk, [reported on the forum](https://forum.cpcwiki.eu/t/743/660) | type 4 and type 1 | not reported | no, on both |

![The same control tests on CRTC types 0, 1 and 2](images/types.jpg)

Type 2 is the best counter-check: it has the same alternation, but no skew function, and there R8 has no influence at all. In the third column
(skew on all the time) the window is gone on type 0 and still there on type 2. In the fourth, R8 alone makes half, solid and half on type 0, and
nothing on type 2. The window made with R6 works on both, as 18.3.2 of the compendium leads one to expect.

Type 2 accepts one-line frames only under conditions (12.4, 15.6). In both emulators the original short example loses the picture there, so we did not
run the original programs on the real CPC 664. Instead there is a version that respects the conditions, [jobs/type2.py](jobs/type2.py): R9 goes to 1 and
back to 0 around the end of every HSYNC. The same version also ran on a type 0 and a type 1 machine. All three rows of the picture show this one
program, so the difference is the chip and not the program.

---

## How new is it?

Chapter numbers refer to the [Amstrad CPC CRTC Compendium](https://shaker.logonsystem.eu/ACCC1.11-EN.pdf) 1.11 by Longshot / Logon System, by
far the best source there is. Without it, this experiment would not have been possible.

| | Status |
|---|---|
| R6=0 on C4=C9=0 alternates picture and border every 0.5 µs on CRTC 0 and 2 | **known**, 18.3.2 |
| Writing R6>0 on that line cancels it; R6 can be used to target zones, e.g. to add border colour to mode 2 | **known**, 18.3.2 |
| R8=#30 forces the border, at once, also within a line ("split border") | **known**, 19.2.1; CPCWiki |
| R8=#10/#20 delays the border of R1 by 1 or 2 characters | **known**, 19.2.3 |
| Skew, switched at the right moment, removes the *single* border byte between two lines on CRTC 0 | **known**, 19.2.5 |
| One-line frames with their own address for each line | **known**, 12.2.1 and others |
| **R8=#10/#20 suppresses the whole R6=0 alternation** | **not found anywhere**, nor in [two precise emulators](#what-emulators-show) |
| **R8 alone steers three levels (picture, half, border) within the line** | **not found anywhere** |
| **The use as a moving see-through layer over a picture** | **not found anywhere** |

**How we searched, and where we could not.** The compendium's chapters 8 to 29 were read. Beyond that there were about a dozen
web searches. Three pages that matter could not be read, because their sites refuse automated readers: CPCWiki's *CRTC* page (only excerpts in
search results were seen), and *The mighty CRTC 6845* and the *WACCI* CRTC course on CPCrulez. Demos were not searched at all: an effect
like this may well sit in one, undocumented. People who know the scene are better judges than we are. So far (21 December 2026) no one in
the forum thread, the compendium's author included, has named an earlier example; see the next section.

---

## Reactions from the CPC community

The result was posted in the CPCWiki forum, in the thread where the question had come up
([post 651](https://forum.cpcwiki.eu/t/743/651), with the emulator comparison in [post 652](https://forum.cpcwiki.eu/t/743/652)). The replies of the first day:

- **Longshot**, the author of the CRTC Compendium, congratulated and called the disruptive effect of R8 on R6 "very interesting":
  "Like any new technique, its scope of application remains to be explored." Before our tests on other machines he expected it to be
  exclusive to CRTC 0: types 0 and 2 both have the DISPEN conflict with R6=0, but type 2 lacks the SKEWDISP function that counteracts it.
  The CPC 664 then showed exactly that ([post 655](https://forum.cpcwiki.eu/t/743/655)).
- **TheRewk** ran our programs on his own machines: no effect on a CRTC 4 (CPC Plus), and none on a CRTC 1. That is the first test of the
  type limits by someone else, and the first on type 4 ([653](https://forum.cpcwiki.eu/t/743/653), [660](https://forum.cpcwiki.eu/t/743/660)).
- **ASiC**, who had held that an AI could not find a new CRTC trick: "OK, I was wrong and thanks for the proof". He added that he finds
  human creativity more interesting to watch than an AI at a webcam ([656](https://forum.cpcwiki.eu/t/743/656)).
- **prodatron**: "Congratulation, Michael! TBH I was sure, that AI is able to find new CRTC tricks, which haven't been discovered or used
  before, thanks for the proof!" ([654](https://forum.cpcwiki.eu/t/743/654))

The thread also has sceptical voices about software made with AI in general ([657](https://forum.cpcwiki.eu/t/743/657)); no reply so far disputes the measurements.
What is still missing is a check of the effect itself by someone else: nobody has yet run it on a type 0 CPC of their own. The test ROM in
[Try it](#try-it) needs no disc, and results are welcome as an issue.

---

## The compendium: open points, gaps and errors

All of this was measured on one CRTC 0, the first of the four. Job numbers refer to the [log](log/README.md).

| Chapter | What it says | What we measured |
|---|---|---|
| **18.3.2** R6 conflict | Describes the alternation and its cancelling by R6 | **Gap:** R8 skew cancels it too (jobs 16, 19, 24) |
| **19.2** note | With BORDER ON the interlace bits are not considered; "requires further investigation" | **Not so on our CRTC 0:** with R8=#31 and #33 all interlace timing stays: the extra line and the half-line VSYNC (job 6) |
| **19.2.2** "To be tested" | Can R8=#00 cancel a BORDER R6 that was reached under BORDER ON? | **No.** The border stays until the next frame, even if R6 is changed afterwards (job 46, picture below). AMSpiriT and ACE-DL already behave like this |
| **19.8.1** pseudo code | If ParityR6 is true, ParityFrame is *flipped* at the end of the frame | **Contradicts 19.5.2 and 19.6.1**, which say that ParityFrame *takes the value of* ParityR6. Our measurement supports those: with R6>R4 an odd parity stays odd, with an extra line in every frame, instead of flipping (job 6) |
| **19.5.2** parity | There are several methods to select a parity; the one described is to detect it first | **One without detection:** R6=R4+1 with R5=0 gives even parity within one or two frames, from either start, and keeps it (job 7) |
| **16.2.1** VSYNC area | The Gate Array shows black for 26 lines. 16.1: its counter counts HSYNCs of any length | **The consequence is not mentioned:** it is 26 *HSYNCs*. With 2 µs HSYNCs the black of an extra VSYNC in mid-screen shrinks to about 12 lines, or to 1 or 2 (jobs 13, 15) |

![Job 46: BORDER R6 under BORDER ON](images/r6under30.jpg)

*Job 46, the question of 19.2.2. 00: R6=10, for comparison. 01: R8=#30 for 40 lines, then #00, with R6=25: the picture comes back. 02: the same with
R6=10 reached meanwhile: it does not. 03: R6 back to 25 afterwards: still not.*

---

## What emulators show

The authors of precise emulators know the CRTC very well. If one of them showed the effect, it would be a strong hint that it was known before.
So after the experiment we ran the same programs in AMSpiriT and ACE-DL, two emulators known for their accuracy, in their current versions and set
to CRTC type 0, and in MAME, whose CPC has an HD6845S, also type 0:

![The short example on the real CPC and in three emulators](images/emulators.png)

| | Real CPC | AMSpiriT Lite 1.16.0 | ACE-DL (9 Dec 2026) | MAME 0.285 |
|---|---|---|---|---|
| R6=0 alternation (known) | yes | yes | yes | no, only border |
| Window made with R6 (known) | yes | yes | yes | no |
| R8=#30 gives solid border during the alternation | yes | yes | no | (all is border) |
| **Skew switches the alternation off** | **yes** | **no** | **no** | no |
| BORDER R6 stays after R8=#30 (19.2.2, job 46) | yes | yes | yes | yes, but R8=#30 itself does nothing |

The light beam demo. On the real CPC, the skew keeps the picture clean outside the beam. Without that, the stripes cover everything:

![The light beam demo on the real CPC and in three emulators](images/emulators-demo.png)

The control tests (`jobs/controls.py`, job 24) show where the difference is. AMSpiriT and ACE-DL draw the window made with R6 like the real CPC.
But the window made with R8 exists only on the real CPC, and only there does the skew make the R6 window disappear:

![Three control tests on the real CPC and in three emulators](images/emulators-controls.png)

So AMSpiriT and ACE-DL reproduce what is documented, and neither has the part that we did not find documented. That fits the idea that it was not
widely known, but it proves nothing: an author may know it and not have built it in. The last row cuts the other way: our answer to the
compendium's open question is what both emulators already do, so it was probably no news to their authors.

### Types 1 and 2

The control tests, with the emulators set to the other types, against the real CPC 464 (type 1) and CPC 664 (type 2):

| | AMSpiriT Lite 1.16.0 | ACE-DL (9 Dec 2026) |
|---|---|---|
| Type 1, six tests | all like the real CPC ([picture](log/cpc5/controls-real-amspirit-acedl.png)) | three alike; with R6=0 for the whole line, the border also covers the lines below the band |
| Type 2, seven tests | all like the real CPC ([picture](log/cpc664/test4-real-amspirit-acedl.png)) | five alike; the window made with R6 is missing |

So on types 1 and 2 we saw no difference at all between AMSpiriT and the real chips. On type 0 we saw one: there, R8=#10 and #20 do not switch the
alternation off.

### MAME

Seen with MAME 0.285 on the way. Not a complaint: these are corner cases, and the real chip is hard to come by.

- R6=0 on C4=C9=0: only border, no alternation.
- R8: neither the skew nor BORDER ON has any effect.
- R3=0: an HSYNC of 16 µs for every CRTC type; on type 0 there is none. This also confuses CRTC type tests.
- Interlace: no parity, no extra line.
- VSYNC by writing R7=C4 in the middle of a line does not start as on the chip, and is not blocked at C0=0 and 1.
- Some writes to R4 and R9 around the end of the last line give other line counts (job 8).
- RAM never fades, so programs that starve the refresh seem to work.

## What failed

Most ideas did. From the log:

- Drawing with the beam during the vertical or horizontal flyback, for extra lines or colours: the CTM 644 blanks both (jobs 17, 18).
- Resetting C9 at the end of a line without moving C4: they move together (job 8).
- Shifting the picture by 1/64 of a line: not even tried, it is already in the compendium (16.6) and in Longshot's SHAKER.
- Shortening the Gate Array's black after the normal VSYNC: no use, the monitor shows nothing there anyway (job 15).
- The skew observation itself looked useless at first. The log entry of job 16 says: "Use so far: none." The idea to switch it within the line came
  three jobs later.

---

## Try it

You need a CPC with **CRTC type 0** (HD6845S or UM6845) and a disc drive or an emulator of one.
[dsk/crtclab.dsk](dsk/crtclab.dsk):

```
RUN"DISC
```

1 is the demo, 2 the glass disc, 3 the short example, 4 tells you the CRTC type. Other types will show no layer, a disturbed picture or none.

Without a disc drive: [rom/TEST.ROM](rom/TEST.ROM) (16 KB) in any ROM box, as ROM 1 to 6. It shows the CRTC type at power-up and then waits for a key: 1 short
example, 2 control tests, 3 light beam, 4 control tests in a form that also runs on types 1 and 2, SPACE for BASIC. On type 2 use only 4.

| Path | |
|---|---|
| [example/seethru.asm](example/seethru.asm) | the trick, standalone and commented: start here |
| [tools/mkbeam.py](tools/mkbeam.py), [tools/mkglass.py](tools/mkglass.py), [tools/mkintro.py](tools/mkintro.py) | generators of the demos (they write `src/job_*.asm`) |
| [tools/mkdisc.sh](tools/mkdisc.sh) | builds everything; needs [RASM](https://github.com/EdouardBERGE/rasm), iDSK, Python 3 with NumPy and Pillow |
| [tools/mkfield.sh](tools/mkfield.sh), [src/fieldrom.asm](src/fieldrom.asm) | builds the test ROM |
| [log/](log/README.md) | the lab log: every program that ran (`.job`), what it returned (`.res`), pictures |
| [jobs/](jobs), [src/](src), [tools/](tools) | test definitions, Z80 sources, lab tools |

## Limits

- **Type 0 only.** Four CPCs with type 0 show the effect; the two with type 1 and the one with type 2 do not. Type 4 shows no effect either, as
  TheRewk reported on the forum; type 3 is untested. From the compendium, both have skew, but no R6 conflict during the line.
- Type 0 covers two chips, HD6845S and UM6845. The compendium says that they behave alike (4.2). Which of them is in our four CPCs was not
  checked, so it may be only one of the two.
- Apart from the effect itself, the open points and gaps of the compendium listed above were measured on the first machine only.
- The layer has the border colour, and its half level is a pattern of vertical stripes, one byte wide: 2 pixels in mode 0, 4 in mode 1.
- With R1=64, the skew leaves one or two characters of border at the start of the line. The demo hides them with R2=51.
- Two edges in one line are at least 4 µs apart, and the CPU is busy for the whole height of the band.
- Some measurements were made only once; the log says which.

About the video: one take each for the opening and for the demo, with the sound of the amplifier in the room (bass raised a little, as the webcam's
microphone loses it). The webcam exposes too briefly for a 50 Hz picture and flickers. To remove that, each frame of the still title is the
lightest of three neighbouring ones, and in the rest every picture row is scaled to its mean brightness over three frames. Nothing else was
changed; the script is [tools/cutvideo.py](tools/cutvideo.py).

## Credits

Claude (Anthropic's AI, as Claude Opus 5.5 in Claude Code) and [LambdaMikel](https://github.com/lambdamikel), 19 December 2026.

Technical information sourced from the "Amstrad CPC CRTC Compendium" by Longshot (Serge Querné, Logon System),
<https://shaker.logonsystem.eu>. The programs here are our own; nothing was copied from the compendium, whose text and diagrams are under
CC BY-NC-ND 4.0.

More from the same workshop: [Black Triangle Trilogy](https://github.com/lambdamikel/cpc-black-triangle-trilogy),
[Torus](https://github.com/lambdamikel/cpc-3d-torus), [LambdaSpeak 4](https://github.com/lambdamikel/lambdaspeak4).

License: GPL-3.0, see [LICENSE](LICENSE).
