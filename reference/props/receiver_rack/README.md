# The receiver rack

| | |
| --- | --- |
| **Our model** | `ReceiverRack` in [`scripts/models/receiver_rack.gd`](../../../scripts/models/receiver_rack.gd) |
| **In the viewer** | `receiver rack` |
| **Where it is** | In the control room, beside the desk, turned a little: `_rack` in [`scripts/station.gd`](../../../scripts/station.gd) |
| **What you do with it** | Nothing. The needles of the two meters on the IF amplifier follow the signal: `_rack.sway()`. |
| **The real one** | No single one. The closest real rack is the receiver racks at Jodrell Bank, England. A real unit was chosen for each position, below. |
| **Its time** | Units from 1976 to the early 1990s. The game is set on 14 October 1994. |
| **Report from** | 26 December 2026 |

An observatory's receiver rack was a mix: bought instruments, bought modules, and panels made in its own workshop. So this report has a section for each unit.

How sure each thing is:

- **Published**: from a manual, catalogue or data sheet that was opened.
- **Photo**: seen in, or measured from, a photo. Measures from photos may be 10 % off, unless another figure is given.
- **Guess**: our own reasoning. No source says it.

## Our model

Take these again after a change to the model:

```sh
godot --path . --windowed tools/viewer.tscn -- --report=receiver_rack
```

| | |
| --- | --- |
| ![From the front](front.png) From the front | ![From behind](back.png) From behind |
| ![From the left](from-the-left.png) From the left | ![From the right](from-the-right.png) From the right |
| ![The left side](left-side.png) The left side | ![The right side](right-side.png) The right side |
| ![From above](above.png) From above | ![The computer and the tape drives](computer-and-tapes.png) The computer and the tape drives |
| ![The patch bay](patch-bay.png) The patch bay | ![The scope](scope.png) The scope |
| ![The IF amplifier](if-amplifier.png) The IF amplifier | ![The synthesizer](synthesizer.png) The synthesizer |
| ![The notch filter](notch-filter.png) The notch filter | |

The cabinet is 601 mm wide, 623 deep and 2025 high, and has 42 units. `UNITS` in the script says what is in each. From the top:

| Units | What | Made after |
| --- | --- | --- |
| 1-2 | Louvres | |
| 3-6 | Data acquisition, KESTREL 2400 | HP E1301A |
| 7-9 | Two MAGNAR tape drives on an open shelf, with two cartridges on top | Exabyte EXB-8500 |
| 10 | Open | |
| 11-12 | Patch bay | Trompeter JSI-24W |
| 13-14 | Blank plate behind the cords | |
| 15-17 | Oscilloscope | Tektronix R5110, with a 5A18N at the left, a blank, and a 5B10N |
| 18-21 | IF amplifier, home-made | The one at Jodrell Bank |
| 22 | Open. The amplifier's cords go in here. | |
| 23-26 | LO synthesizer, KESTREL 860 | HP 8663A |
| 27 | Open. The synthesizer's cord goes in here. | |
| 28-29 | Notch filter, three KESTREL 312 | K&L 3TNF-50/100 |
| 30-31 | Open | |
| 32-38 | Blank plates, one with an inventory tag | |
| 39-42 | Louvres | |

## What it does in the game

- No part of it can be clicked, and it makes no sound.
- **The two needles on the IF amplifier follow the signal**, the upper one more than the lower: `sway()`, which [`scripts/station.gd`](../../../scripts/station.gd) calls with how strongly it beats. Without a signal they rest near the left, and tremble.
- The left tape drive is writing: green flashes about once a second, amber faster. The right one is empty, so its lamps are dark. They stop when the station loses its power for good.
- Everything else is painted. The displays look the same whatever the console does. They go dark, meters and small lamps too, when the station loses its power for good: `go_dark()`.

**What is on it, and the puzzle.** 1350.4 and 70.0 are the numbers of Tobias, the hobbyist, in `SETUP` in [`scripts/console.gd`](../../../scripts/console.gd). The player adds them to find the line at 1420.4.

- **The synthesizer always shows 1230.0**, which is 70 below 1300.0, where the console starts. It must not follow the console: it would show 1350.4 once the player finds the signal, and give the answer away. So it is wrong as soon as someone tunes.
- **70 MHz stands in two places**, as it did before this report: on the amplifier, and in the middle of the second notch filter. Don't add more.
- **The second notch is out.** It is set to 70, and would remove the line.
- **The computer and the scope show only noise**, because there is no hydrogen line at 1300. The scope is at half a second to a square, where beats 3.2 seconds apart could be seen, but it doesn't show them.
- The computer says that it is recording scan 0127 also when dish 2 doesn't answer.

### Where it differs from the real ones

| Unit | Ours | The real one |
| --- | --- | --- |
| All | Makers and models are made up | |
| Data acquisition | Bars of noise in the second line, one for each character. Whether a real one could draw them isn't known. | Text |
| Data acquisition | Short words on the keys, and some keys without any | Longer ones |
| Tape drives | MAGNAR on the front | No lettering in the photo |
| Tape drives | Green is the upper lamp | Not known |
| Patch bay | Both strips of names outside the rows. No plastic, caps or chains. | The place of the strips is a guess |
| Oscilloscope | A steady line right across the screen | At this speed, a dot that crosses in five seconds |
| Oscilloscope | A cord straight from DET 1 on the patch bay | |
| IF amplifier | Labels where the photo can't be read. Fewer sockets. One place was never filled: at Jodrell Bank there were two. | See [the IF amplifier](#7-if-amplifier) |
| Synthesizer | Frequency in MHz with four decimals, larger digits, and several keys without lettering | Up to 11 digits |
| Synthesizer | As deep as fits in the cabinet | 642 mm: it would stick out at the back |
| Notch filter | Each has a range of its own: 55-67, 64-76 and 73-85 | 50 to 100 on every one. That would print 70 three times. |
| Notch filter | A switch for IN and OUT, and a lamp | None. Think of them as added by the observatory. |

The filter that keeps 1280.4 MHz out isn't in our rack either: see [the chain](#is-the-chain-realistic).

## The units at a glance

1 U is 44.45 mm. A 19-inch panel is 482.6 mm wide.

| Position in our rack | The real unit | Real height |
| --- | --- | --- |
| Data acquisition | HP E1301A, HP 75000 Series B | 4 U (177 mm) |
| Two tape drives | Two Exabyte EXB-8500 on a shelf | 3 U (guess; the drive is 82.5 mm) |
| Patch bay | Trompeter JSI-24W | 2 U (88.9 mm) |
| Oscilloscope | Tektronix R5110 | 3 U (132 mm) |
| Meters, not used in ours | Two HP 435B power meters on a shelf | 4 U (guess; the meter is 155 mm) |
| LO synthesizer | HP 8663A | 4 U (178 mm) |
| Notch filter | Three K&L 3TNF-50/100 on a panel | 2 U (guess; the filter is 71 mm) |
| IF amplifier | The home-made one at Jodrell Bank | About 4 U (photo, ± 1 U) |
| IF amplifier, not used in ours | MITEQ RAU-70/75 | 2 U from a photo, 1 U in a later data sheet |
| **Together, as in ours** | | **22 U, 0.98 m** |

The MITEQ and the power meters were researched too, and what was found about them is below. The home-made amplifier has meters of its own.

## Why these

### The whole rack: Jodrell Bank

[Jodrell Bank's page about its observing room](https://www.jb.man.ac.uk/tour/observingroom.html) describes nearly the same rack as ours:

- Frequency synthesizers in the rack give the local oscillator to receivers up in the telescope.
- The telescope sends back an intermediate frequency (IF) on cables.
- The rack sets the IF band with plug-in filters, and the level with attenuators.
- The result is digitised, stored on disk, and moved to **Exabyte tapes**.

It also has [a photo of the racks](https://www.jb.man.ac.uk/tour/images/racks.jpg). The page was last updated in 2008. The photo has no date.

### Other observatories

| Place | What it had | Why it isn't the model |
| --- | --- | --- |
| Onsala, Sweden | A Mark III terminal for VLBI from September 1979: four racks with an IF distributor, 14 converters, a formatter and two big tape recorders ([Rogers 1980](https://ntrs.nasa.gov/api/citations/19800020324/downloads/19800020324.pdf), table 4) | Wide open-reel tape, not 8 mm. The IF inputs start at 96 MHz, so it can't take 70. |
| Effelsberg, Germany | An IF usually at 150 MHz ([paper](https://arxiv.org/pdf/astro-ph/0609485)) | Another IF. No photo of the rack found. |
| Green Bank (NRAO), USA | A 1.3-1.8 GHz receiver system, in the observatory's report EDIR 245 | Only the title was seen, in a search: the site didn't answer. Nothing here rests on it, but it is the best lead for more. |
| Ny-Ålesund, Norway | A 20 m telescope, [established in 1993](https://kartverket.no/om-kartverket/geodetic-earth-observatory/information-about-the-observatory) | It measures the Earth, not the 21 cm line. Its equipment in 1994 wasn't found. |

### The units that were rejected

| Position | Rejected | Why |
| --- | --- | --- |
| Data acquisition | HP 3852A | No source found for its front and its measures |
| Oscilloscope | Tektronix 2465B in a rack | Rack height not found, and a small screen |
| Synthesizer | HP 8662A | Stops at 1280 MHz, so it can't give 1350.4 |
| IF amplifier | The IF distributor of the Mark III | Starts at 96 MHz |
| IF amplifier | MITEQ RAU-70/75 | It is for satellite stations and has no meters. The home-made one at Jodrell Bank suits an observatory better, though only part of it can be read in the photo: see [the IF amplifier](#7-if-amplifier). |
| Meters | HP 435B | Not needed with that amplifier |

No source was found for a sale of any of these units in Norway. HP, Tektronix and Exabyte were large exporters (guess), so it is likely but not shown.

## Is the chain realistic?

**Yes, with two remarks.**

The sum is right: 1420.4058 − 1350.4 = 70.0058, which shows as 70.0.

- **70 MHz was a normal IF.** MITEQ sold [amplifiers for exactly 70 ± 20 MHz](https://www.nardamiteq.com/docs/D-108.PDF), and [an American army course](https://armycommunications.tpub.com/SS0031/Learning-Event-33-Demodulator-97.htm) has a 70 MHz signal come through a patch panel into 70 MHz amplifiers.
- **Someone has done just this.** [A 10 m radio telescope](https://arxiv.org/pdf/1706.03259) puts the hydrogen line at 70 MHz. That paper is from 2017, and converts in two steps.
- **Remark 1: a filter is missing.** With 1350.4 taken off, 1280.4 MHz also lands on 70. A real set needs a filter before the converter to keep it out (our reasoning). Tobias's drawing has none.
- **Remark 2: hobbyists more often did it another way.** [The SETI League's converter](https://setileague.org/hardware/conv1420.htm), shown in 1997, takes off 1276 MHz and lands on 144, where radio amateurs already had receivers.

No source was found for an oscillator at exactly 1350.4 MHz in the 1990s. It is a neat number, picked to land on 70.

**Whose chain is it?** 1350.4 and 70.0 belong to Tobias, the hobbyist in `SETUP` in [`scripts/console.gd`](../../../scripts/console.gd). The station's own console tunes straight from 1000.0 to 1800.0. But the station's rack is also built for 70: see [what it does in the game](#what-it-does-in-the-game).

## How the real ones work

This is what there is to build puzzles from. In the game only the needles and the lamps on one tape drive do anything.

### 1. Data acquisition: HP E1301A

A frame for plug-in cards, with a computer in it. Which instruments it is depends on the cards. The manual opened is for its sister, the [E1301B](https://auto.manualsonline.com/manuals/mfg/agilent_technologies/e1301b.html?p=21).

| State | Display |
| --- | --- |
| Just started | `Select an instrument._`, and below it the instruments it has, such as `SYSTEM VOLTMTR SWITCH DIG_I/O` ([photo](https://accusrc.com/uploads/images/prod_e1301a.jpg)) |
| An instrument chosen | Its menu. The keys f1 to f5 sit under the five choices. |
| More than five choices | An arrow at the right. **More** shows the rest. |
| Working | `busy` |
| Something wrong | The error on the top line |

- **Select Instr** goes back to the first menu, **Prev Menu** one step up.
- **Reset Instr** and **Clear Instr** are green. Under remote control, Reset is the only key that does anything to an instrument.
- **Recall Prev** and **Recall Next** bring back earlier commands. Whoever sat here last leaves a trail.
- **Run, Pause, Cont** and **Stop** are for a program in BASIC.
- A battery keeps memory. It runs on 115 to 230 V, and makes less than 48 dBA.
- It is slow to sample unless the right card is in it, and nothing says it can write to tape itself. A computer did that (guess).

### 2. Tape: Exabyte EXB-8500

From [the manual of December 1993](https://archive.org/download/manualsonline-id-e437e007-1b86-42fa-be86-3bd1993e5632/e437e007-1b86-42fa-be86-3bd1993e5632.pdf). It stores 5 GB on a 112 m tape, at 500 kB a second, so a tape lasts at least 2.8 hours. One button and two lamps are all there is:

| State | Green | Amber |
| --- | --- | --- |
| Testing itself, about a minute after power on | On | On |
| Test passed, no tape | Off | Off |
| Ready, tape in | On | Off |
| Reading or writing | Slow flash, about once a second | Irregular, as data moves |
| Searching or winding back | Fast flash, nearly four a second | |
| Broken, or can't unload | | Fast flash |

- **To load:** press the button, wait for the door, put the tape in with the label up, and close the door by hand.
- **To unload:** press the button. It finishes writing first, then the door opens. That takes a while.
- **After an error:** press once and amber flashes. Press again and the tape comes out, but **what wasn't written is lost**.
- **Write protection:** a small switch on the back edge of the cartridge. Red showing means protected.
- **Cleaning:** every 30 hours, with a special cartridge that has a form for the dates on its label. A used-up one is pushed out again.
- An ordinary Hi-8 video tape is thrown out.
- It has no volume names, no counter and no text. What is on a tape is only on its handwritten label.

### 3. Patch bay: Trompeter JSI-24W

From [Trompeter's catalogue](https://www.cinch.com/media/catalogs/products/rf-microwave/accessories/tools/ca-Trompeter-Catalog.pdf). It is a plain plate with holes for connectors, and has no lamps and no power. What is joined to what is only where the cords go, and what the paper strip says.

- The names are on a card behind a clear strip. It can be pulled out, changed, or put back wrong.
- Unused sockets can have caps on chains, or a resistor that ends the line.
- A cord in the wrong hole breaks the chain silently.

### 4. Oscilloscope: Tektronix R5110

From [the manual](https://archive.org/stream/tektronix_5110/5110_djvu.txt) and TekWiki on the [5110](https://w140.com/tekwiki/wiki/5110), the [5A18N](https://w140.com/tekwiki/wiki/5A18N) and the [5B10N](https://w140.com/tekwiki/wiki/5B10N). Made from 1976 to 1991. It reaches only 2 MHz, so it shows what comes *after* the detector, never 70 MHz itself.

- **Pull POWER** to start it. **INTENSITY** and **FOCUS** set the trace. Pushing **BEAM FINDER** brings a lost trace back into view.
- **The loop under the power knob** is a test signal: 400 mV, at twice the frequency of the mains.
- **The three slots** hold two amplifiers and a time base. Ours has a 5A18N, with two channels, a blank, and a 5B10N at the right.
- **VOLTS/DIV** from 1 mV to 5 V, **SECONDS/DIV** from 1 µs to 5 s. The chosen value is lit on the dial. The red knob in the middle must click into CAL, or the scale is wrong.
- **CHOP** and **ALT** choose how two channels share the beam. **SINGL SWP** draws once and waits.
- The green trace fades fast. At 0.5 seconds a division it is a dot that crosses the screen in five seconds.

**0.5 s a division, as on ours, would show a signal every 3.2 seconds:** one round of three beats fills 6.4 divisions.

### 5. Meters: HP 435B

From [the manual](https://www.manualslib.com/manual/3408600/Hp-435b.html?page=9). It shows how strong a signal is, measured by a separate sensor on a cable.

- **RANGE** turns in steps, and the needle means something else in each.
- **ZERO** sets the needle with no signal.
- **POWER REF OUTPUT** gives exactly 1 mW at 50 MHz, to check the meter with. **CAL ADJ** is turned with a screwdriver.
- With the battery option it runs for up to 16 hours without mains, and the lamp stays dark then. A needle in the middle means the battery is charged, at zero that it is flat.

### 6. LO synthesizer: HP 8663A

From [the manual, 1989 with changes from 1991](https://www.atecorp.com/getmedia/b65d452b-9ef4-4113-9507-28cc6d05d1be/agilent-8663a_manual_1.pdf). It makes any frequency from 100 kHz to 2560 MHz, in steps of 0.4 Hz at 1350 MHz.

- **To set it:** FREQUENCY, digits, unit. For example FREQUENCY, 1, 3, 5, 0, ., 4, MHz.
- **The knob** and the arrows change it in steps.
- **Nine memories:** STORE and a digit, RECALL and a digit. **SEQ** steps through them, and the last one can be shown.
- **STANDBY isn't off.** The crystal oven stays warm, and it comes back with its last settings.
- **The STATUS lamp** blinks when something is wrong, for up to an hour after a cold start while the oven warms. Holding STATUS shows a two-digit code to the right of the frequency. The code for a cold oven is 12.
- Other codes are for a missing reference, a frequency out of range, a memory error, or a loop that has lost its lock.
- **An information card pulls out** under it, with the codes and special functions.
- **It can lie on purpose:** a special function adds an offset to the display, and another turns the display off.
- It takes 10 MHz from outside as its reference. The jacks 10 MHz and CLOCK on our patch bay fit that.
- It has a fan at the back, and uses up to 450 VA: the hottest unit here.

### 7. IF amplifier

**MITEQ RAU-70/75.** From [MITEQ's data sheet](https://www.nardamiteq.com/docs/D-108.PDF) and [photos of an older one](https://www.ebay.com/itm/200948949941). It was made for satellite stations. It has two equal amplifiers. One works while the other waits.

| Control | Choices |
| --- | --- |
| UNIT A, UNIT B | ON LINE or STANDBY |
| MODE, left | LOCAL or REMOTE. In remote, the other keys are dead. |
| MODE, right | AUTO or MANUAL. In auto it changes over by itself when one fails. |

- Alarm lamps for unit A, unit B, supply A, supply B and the system.
- The change takes up to 0.15 seconds, with a mechanical switch, so there would be a click (guess).
- Each amplifier has its own power supply and switch.

**The one at Jodrell Bank** is home-made, about 4 U (photo, ± 1 U), and labelled `DUAL CHANNEL I.F. AMPLIFIER`. It has an input at the left, a needle meter for each channel in the middle, sockets marked for a detector at the right, and thin lines on the panel that draw the path of the signal. Ours is made after it.

### 8. Notch filter: K&L 3TNF-50/100

From [the maker's data sheet](https://smithsinterconnect.com/getattachment/926e9339-b1b8-4306-9554-44d6e23f38cb/Tunable_Bandreject_Filter_Specs.pdf) of 2018, where it is called 3NF. It removes a narrow piece of the band, to get rid of a disturbing transmitter.

- One knob from 50 to 100 MHz, and a dial. No steps, no lamps, no power.
- It takes away 50 dB where it is set, and 3 to 6 MHz around that is weakened.
- **Set to 70 it removes the hydrogen line, and nothing on the front says so.** You would only see a flat scope and low meters.
- To take it out, you move the cords. Our IN/OUT switches and lamps would be the observatory's own work.

### Sounds and power

- **Sounds:** steady fans (the 8663A has one at the back), relays, and the tape drive when it loads and winds. No recordings or levels were found, except for the E1301A above.
- **A power cut:** everything goes dark, apart from a 435B with a battery. Afterwards the tape drives test themselves for a minute, the 8663A asks for up to an hour of warming, and the E1301A stands at `Select an instrument`. All three show that the power has been away.

### Ideas for puzzles

None of these is in the game.

- Something wrong in the chain that is found by following cords: a cord in the wrong hole, or the wrong strip in the patch bay.
- A notch set on the line.
- A frequency in one of nine memories.
- A two-digit code, with the card that explains it under the unit.
- A tape that comes out only when it has finished writing, or gives up its last data.
- A write-protected tape.
- Amplifier A dead, with B waiting, in remote mode, so the key does nothing.

## How the real ones look

Colours are samples from photos in unknown light. They may be far off, and most are darker than the eye sees them.

### 1. HP E1301A

| Part | Size | From |
| --- | --- | --- |
| Body, W × H × D | 426 × 177 × 510 mm, 7.8 kg. 189 high with feet. | [Published](https://accusrc.com/uploads/datasheets/HP%20E1301A%20Datasheet.pdf) |
| Dark strip with the display | About 350 × 77 mm | Photo |
| Display window | About 236 × 46 mm | Photo |
| Keys | About 12 mm wide, 18 mm apart | Photo |

- **Dark strip, top left:** `HEWLETT PACKARD`, `HP 75000 SERIES B`, and `VXI` at the right.
- **Under the display:** `Select Instr` (dark), `f1` to `f5`, `More` with an arrow, `Prev Menu`.
- **Right of the display:** a group `EDIT` with `Clr→End`, `Recall Prev`, `Delete`, `Recall Next` and four arrows, and a group `BASIC` with `Run`, `Pause`, `Cont`, `Stop`.
- **Below:** a full keyboard in four rows, with `Tab`, `CTRL`, `Shift` (blue lettering), `Back Space`, `Caps Lock`, `ESC` and a dark `Return`. A short space bar below. `Clear Instr` and `Reset Instr` in green at the right.
- **Bottom left:** a square `Power` button.
- **Right:** a tall panel for a floppy drive, blank in the photo.
- **Back:** the cards, HP-IB, RS-232, and `Trigger In` and `Pacer Out`.
- **Colours:** panel `#a9a7a0`, strip `#403f37`, green keys near `#40512c`, floppy panel `#978b7c`. The characters are blue-green on black.

### 2. Exabyte EXB-8500

| Part | Size | From |
| --- | --- | --- |
| Drive, W × H × D | 146.0 × 82.5 × 203.2 mm, 1.2 kg | Published in the manual |
| Window | About 70 × 23 mm | Photo, ± 15 % |

- A pale front with a large flat door. A clear window sits a little above its middle, and shows the tape.
- Below the door, at the left: a square button without text, and right of it **two tiny lamps, one above the other**. No lettering at all on [this one](https://www.sqsonline.co.uk/wp-content/uploads/2022/03/EXB-8500.jpg).
- Which lamp is on top wasn't found in a source that could be opened.
- **Colours:** front `#94918a`, door `#8a857b`, window `#40424b`. It yellows: [an external one](https://recycledgoods.com/exabyte-exb-8500st-5-gb-5-25-scsi-8mm-full-height-tape-drive/) is quite cream.
- The photographed drive has a label with the date 94 03 07, so this version was made in March 1994.

### 3. Trompeter JSI-24W

| Part | Size | From |
| --- | --- | --- |
| Panel | 19 in × 88.9 mm (2 U) | Published |
| Holes | 24 in two rows, 36.3 mm apart. Rows 25.4 mm apart. | Published |
| Strip for names | 14.7 or 22.1 mm × 422 mm | Published |

Light grey aluminium, FED-STD-595 colour 26307. The cards are white behind clear plastic.

### 4. Tektronix R5110

| Part | Size | From |
| --- | --- | --- |
| All of it | 19.0 in wide, 132 mm high, 20.4 in (518 mm) deep, 10.5 kg | Published |
| Squares on the screen | 8 high × 10 wide, 12.7 mm each: 102 × 127 mm | Published |
| Screen part, at the left | About 220 mm wide | Photo |
| Each plug-in | About 67 mm wide | Photo |

The best view is [this front](http://www.kleines-roehrenmuseum.de/R5103N%20(3).jpg). The museum calls it an R5103N of 1973, but its screen part says `5110 OSCILLOSCOPE`. Its left plug-ins are two 5A21N, not our 5A18N.

- **From the left:** a thick pale frame around the screen, a narrow column of controls, then three plug-ins in a row.
- **The column, from the top:** `5110 OSCILLOSCOPE`, the maker's old mark, `BEAM FINDER INTENSITY`, `FOCUS`, `EXT INTENSITY INPUT`, `POWER` with `PULL ON`, and `CALIBRATOR 400mV 4mA 2×f line` with a metal loop.
- **[5A18N](https://w140.com/tekwiki/images/9/92/Tek_5a18n_front.jpg):** two sockets at the left, two big dark dials `CH 1 VOLTS/DIV` and `CH 2 VOLTS/DIV` with red `CAL` knobs, `POSITION` twice, `DISPLAY ON`, and cream buttons `AC`, `GND`, `CH 1`, `CH 2`, `ADD`, `CH 2 INVERT`.
- **[5B10N](https://w140.com/tekwiki/images/3/35/Tek_5B10N_front_1.jpg):** a clear dial `SECONDS/DIV OR VOLTS/DIV (EXT)`, `POSITION`, `CHOP`, `SWP MAG`, a pale green field `TRIGGERING` with `LEVEL` and `EXT INPUT`, and cream buttons `LEFT`, `RIGHT`, `LINE`, `EXT.`, `AUTO TRIG`, `AC COUPL`, `+ SLOPE`, `SINGL SWP`, `RESET`.
- **Colours:** frame `#7b776c`, panel `#8f8385` in a warm light, screen when dark `#6f8884`, trace `#a9d9cd`, red knobs `#723b43`. The cabinet is blue.

### 5. HP 435B

- 155 mm high × 130 wide × 279 deep, 2.7 kg (published).
- The top half is the meter: a white dial, scales in `mW-µW` and `dBm`, and a dark arc between them.
- A dark band across the middle: `HEWLETT-PACKARD` and `435B POWER METER`.
- Below, on a light panel: `ZERO`, `CAL FACTOR %`, a large `RANGE` knob in the middle, `LINE`, `POWER REF OUTPUT` with a socket, `CAL ADJ`. [Photo](https://www.ebay.com/itm/254112317639).

### 6. HP 8663A

| Part | Size | From |
| --- | --- | --- |
| Body, W × H × D | 425 × 178 × 642 mm, 33.8 kg | Published |

Our cabinet is 623 mm deep, so **a real one would stick out**, before any plugs.

- **A dark strip at the top** with **red digits** ([photo with it on](https://www.ebay.com/itm/285717932321)): `FREQUENCY`, with up to 11 digits, `MODULATION` with two small displays, and `AMPLITUDE`. The strip says `8663A SYNTHESIZED SIGNAL GENERATOR`.
- **Left:** `SWEEP`, with `START FREQ`, `STOP FREQ` and `SPAN FREQ` in dark keys, steps, times, modes and five markers. `LINE ON/STANDBY` is bottom left.
- **Middle:** the blue shift key, `STATUS`, a row of small lamps, and `MODULATION`. Then a column of dark keys under `FUNCTION`: `FREQUENCY`, `MOD FREQ`, `ΦM`, `AM`, `FM`, `AMPLITUDE`.
- **Right of that:** `STORE`, `RECALL`, `SEQ`, the digits, and the units `GHz +dBm`, `MHz −dBm`, `kHz mV`, `Hz µV`.
- **Right:** `INCREMENT` with two arrows, `RESOLUTION`, and a large round `KNOB`.
- **Far right, in a column:** `AM IN`, `FM IN`, `ΦM IN` and `RF OUTPUT`.
- **Colours:** panel `#9fa7ae` in a cold light. Keys beige, some nearly black.

### 7. IF amplifier

**The one at Jodrell Bank**, from [the photo of the racks](https://www.jb.man.ac.uk/tour/images/racks.jpg), scaled by taking the panel as 482.6 mm. It is seen at an angle, behind cords, so places may be 15 % off:

| Part | Where, and how large |
| --- | --- |
| Panel | Pale silver-grey, with a bright handle about 95 mm high near each end |
| Title | `DUAL CHANNEL I.F. AMPLIFIER`, underlined, in the middle at the top. A red lamp to the left of it. |
| Meters | One above the other, left of the middle, about 72 × 58 mm: a white scale over a black lower part |
| Beside each meter | A place for a plug-in with a slider in a slot. The two in the upper row are filled. The two in the lower row are open holes. |
| Sockets | `INPUT` in a column at the left, `OUTPUT` and `DETECTOR` in two at the right |
| Between the channels | A thin line with small symbols, which draws the way of the signal |

**MITEQ RAU-70/75:**

- 19 in wide, 508 mm deep, 6.8 kg (published).
- **Two heights:** 1.75 in (1 U) in the data sheet, a late version. The unit in the photo measures 86 mm, so 2 U.
- A light grey panel with a black edge, two black handles, and four **pale blue** square keys at the left, each with a lamp above and below: `ON LINE` / `STANDBY` for `UNIT A` and `UNIT B`, then a box `MODE` with `LOCAL` / `REMOTE` and `AUTO` / `MANUAL`.
- In the middle, a box `ALARMS`: `UNIT A`, `PSA`, `SYSTEM`, `UNIT B`, `PSB`.
- At the right, `REDUNDANT AMPLIFIER MODEL RAU-70/75` in a frame, and two black switches `POWER`, `PSA` and `PSB`, lit green.
- With it on, `ON LINE` and the power switches are green, `STANDBY`, `LOCAL` and `MANUAL` yellow ([photo](https://i.ebayimg.com/images/g/wnsAAOxyXTRR-olO/s-l1600.webp)). The alarm lamps are dark, so their colour isn't known.
- The owner has stuck a black label strip on it: `IF DOWNLINK 261/11 -1`. A good detail.
- **Colours:** panel `#bcbcbc`, keys `#6d92a9`.

### 8. K&L 3TNF-50/100

- 137.2 mm wide × 71.1 high × 167.6 deep (published. Which side is which is from the photo.) Three side by side are 412 mm, which fits a 19-inch rack.
- A black box. At the left of the front, a ribbed black knob, and above it an arched white dial from 50 to 100. At the right the maker's plate, and `BANDREJECT FILTER` in thin white letters.
- Two N sockets on the side of the box, not on the front.
- On top a white label: `SALISBURY, MD USA`, `3TNF-50/100-N/N`, `S/N 154`.

### The cabinet

No make was found for the cabinet. What can be used:

- 482.6 mm panels in 1 U steps. A cabinet about 600 mm wide would do (guess), and ours is 601.
- At Jodrell Bank ([racks](https://www.jb.man.ac.uk/tour/images/racks.jpg), [room](https://www.jb.man.ac.uk/tour/images/lobs1.jpg)): low racks in a row, with smooth blue-grey frames, pale blue, white and grey panels, empty gaps, instruments stacked on top, and **black cords with blue plugs**, not cords in many colours. Paper notes, tags and hand-cut labels are everywhere, and one unit has a large black `3` on it.
- 22 U of equipment in our 42 U leaves 20 U, which are blank plates and gaps.
- The holes in the rails are 6.35, 22.2 and 38.1 mm up in each unit, and 465 mm apart across. This is the usual standard, from memory: no source was opened for it.

## Photos and drawings

All of these were opened, except where it says otherwise.

| Link | The exact model? | Good for |
| --- | --- | --- |
| [Jodrell Bank, the racks](https://www.jb.man.ac.uk/tour/images/racks.jpg) | A real receiver rack, no date | **The look of the whole thing**, the cords, the home-made IF amplifier |
| [Jodrell Bank, the room](https://www.jb.man.ac.uk/tour/images/lobs1.jpg) | As above | How racks stand in a room |
| [E1301A, front](https://accusrc.com/uploads/images/prod_e1301a.jpg) | Yes | All lettering, the display on, the flanges |
| [EXB-8500, at an angle](https://www.sqsonline.co.uk/wp-content/uploads/2022/03/EXB-8500.jpg) | Yes, March 1994 | The front and the top |
| [EXB-8500ST, three views](https://recycledgoods.com/exabyte-exb-8500st-5-gb-5-25-scsi-8mm-full-height-tape-drive/) | The drive in a box of its own | The open door, the back |
| [EXB-8500 manual](https://archive.org/download/manualsonline-id-e437e007-1b86-42fa-be86-3bd1993e5632/e437e007-1b86-42fa-be86-3bd1993e5632.pdf) | Yes | Drawings of the front and of loading |
| [Trompeter catalogue](https://www.cinch.com/media/catalogs/products/rf-microwave/accessories/tools/ca-Trompeter-Catalog.pdf), pages 51 to 57 | Yes, a later edition | The panel, strips, caps |
| [Rack scope, front](http://www.kleines-roehrenmuseum.de/R5103N%20(3).jpg) | The screen part, yes. Other plug-ins at the left. | The layout, the trace |
| [Rack scope, opened, from above](http://www.kleines-roehrenmuseum.de/R5103N%20(1).jpg) | As above | The depth, the inside |
| [5110 for the bench](https://w140.com/tekwiki/images/a/a7/Tek_5110.jpg) | The same parts, stacked | Two traces, close lettering |
| [5A18N](https://w140.com/tekwiki/images/9/92/Tek_5a18n_front.jpg), [5B10N](https://w140.com/tekwiki/images/3/35/Tek_5B10N_front_1.jpg) | Yes | The plug-ins, straight on |
| [HP 435B](https://www.ebay.com/itm/254112317639) | Yes | The front, at an angle |
| [HP 8663A, on](https://www.ebay.com/itm/285717932321) | Yes | The colour of the digits |
| [HP 8663A, off](https://bmisurplus.com/products/hp-synthesized-signal-generator-8663a-opt-002/) | Yes, with rack handles | The side, the handles |
| [HP 8663A manual](https://www.atecorp.com/getmedia/b65d452b-9ef4-4113-9507-28cc6d05d1be/agilent-8663a_manual_1.pdf), PDF pages 61 to 63 | Yes | A drawing of the front, with every key named |
| [RAU-70/75, 12 photos](https://www.ebay.com/itm/200948949941) | Yes, an older one than the data sheet | The front on and off, the inside |
| [K&L 3TNF-50/100](https://auctions.yahoo.co.jp/jp/auction/k1227285951) | Yes | The front and the top. The page is closed to visitors from Europe: only small copies in an image search were seen. |

Sales pages disappear. No photo was found of the Trompeter panel in use, or of the backs of the 435B and the K&L.

## What we don't know

- **Whether the photo of Jodrell Bank is from the 1990s.** The page and the screens in the room suggest it, but nothing dates it.
- **When the MITEQ, the K&L filter, the E1301A and the 435B were first sold.** No source opened gives a year. The files that were opened for the first two are from 2000 or later. Both could be too new.
- **Whether any observatory used these exact models.** Only synthesizers, plug-in filters and Exabyte tapes *as kinds* are shown, at Jodrell Bank.
- Whether any of them was sold in Norway.
- The make of the cabinet.
- Which of the tape drive's lamps is on top, and what a real shelf for two drives looked like.
- The colour of the MITEQ's alarm lamps, and what its manual says about each.
- What a rack like this sounded like.
- How a real one was wired at 70 MHz for the 21 cm line in 1994. NRAO's report EDIR 245 is the best place to look, when its site answers.
- True colours. Every sample is from a photo in unknown light.

## Sources

**Observatories and the chain**

- [Jodrell Bank, the Lovell observing room](https://www.jb.man.ac.uk/tour/observingroom.html)
- [Rogers, the Mark III VLBI terminal, 1980](https://ntrs.nasa.gov/api/citations/19800020324/downloads/19800020324.pdf)
- [A paper on Effelsberg's equipment](https://arxiv.org/pdf/astro-ph/0609485)
- [A 10 m telescope with the line at 70 MHz, 2017](https://arxiv.org/pdf/1706.03259)
- [SETI League, converter for 1420 MHz](https://setileague.org/hardware/conv1420.htm)
- [American army course on a 70 MHz demodulator](https://armycommunications.tpub.com/SS0031/Learning-Event-33-Demodulator-97.htm)
- [Kartverket, the observatory in Ny-Ålesund](https://kartverket.no/om-kartverket/geodetic-earth-observatory/information-about-the-observatory)

**The units**

- HP E1301A: [catalogue page](https://accusrc.com/uploads/datasheets/HP%20E1301A%20Datasheet.pdf), [manual of the E1301B](https://auto.manualsonline.com/manuals/mfg/agilent_technologies/e1301b.html?p=21), [sales page](https://accusrc.com/product-HP-Agilent-E1301A-10065)
- Exabyte EXB-8500: [manual, December 1993](https://archive.org/download/manualsonline-id-e437e007-1b86-42fa-be86-3bd1993e5632/e437e007-1b86-42fa-be86-3bd1993e5632.pdf), [sales page](https://www.sqsonline.co.uk/product/exb-8500-exabyte-5gb-8mm-tape-drive/)
- Trompeter: [catalogue](https://www.cinch.com/media/catalogs/products/rf-microwave/accessories/tools/ca-Trompeter-Catalog.pdf)
- Tektronix: [5110 manual](https://archive.org/stream/tektronix_5110/5110_djvu.txt), TekWiki on the [5110](https://w140.com/tekwiki/wiki/5110), [5A18N](https://w140.com/tekwiki/wiki/5A18N) and [5B10N](https://w140.com/tekwiki/wiki/5B10N), [Kleines Röhrenmuseum](http://www.kleines-roehrenmuseum.de/oszillograf.htm)
- HP 435B: [manual](https://www.manualslib.com/manual/3408600/Hp-435b.html?page=9)
- HP 8663A: [manual](https://www.atecorp.com/getmedia/b65d452b-9ef4-4113-9507-28cc6d05d1be/agilent-8663a_manual_1.pdf)
- MITEQ RAU-70/75: [data sheet D-108](https://www.nardamiteq.com/docs/D-108.PDF), [sales page](https://www.ebay.com/itm/200948949941)
- K&L: [data sheet](https://smithsinterconnect.com/getattachment/926e9339-b1b8-4306-9554-44d6e23f38cb/Tunable_Bandreject_Filter_Specs.pdf)
