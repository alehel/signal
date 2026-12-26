# The matrix printer

| | |
| --- | --- |
| **Our model** | `Printer` in [`scripts/models/printer.gd`](../../../scripts/models/printer.gd) |
| **In the viewer** | `printer`, `printer, printing`, `printer, page ready` and `printer, no power` |
| **Where it is** | On the filing cabinet in the control room: `_ready()` in [`scripts/station.gd`](../../../scripts/station.gd) |
| **What you do with it** | [`scripts/intro.gd`](../../../scripts/intro.gd): it prints the thread, and you tear off the page |
| **What it prints** | [`scripts/sheet.gd`](../../../scripts/sheet.gd) |
| **Its sounds** | `printer_*` in [`tools/sounds/station.gd`](../../../tools/sounds/station.gd), and `printer()` in [`scripts/synth.gd`](../../../scripts/synth.gd) |
| **The real one** | Epson LQ-570, for narrow paper. The LQ-1070 is the same for wide paper. |
| **Its time** | 1991. The game is set on 14 October 1994. |
| **Report from** | 26 December 2026 ([the original](research.html), which also compares it with the OKI Microline 390 and 391) |

A pale grey printer with 24 pins, which prints on narrow fan-folded paper. It has 8 buttons and 19 small lamps on a blue and white panel.

## Our model

Take these again after a change to the model:

```sh
godot --path . --windowed tools/viewer.tscn -- --report=printer
```

| | |
| --- | --- |
| ![From the front](front.png) From the front | ![From above](above.png) From above |
| ![From the right](from-the-right.png) From the right | ![From the left](from-the-left.png) From the left |
| ![The right side](right-side.png) The right side | ![The left side](left-side.png) The left side |
| ![The back](back.png) The back | ![Printing](printing.png) Printing |
| ![The page is ready](page-ready.png) The page is ready | ![The panel then](panel-page-ready.png) The panel then |
| ![The panel, idle](panel.png) The panel, idle | ![Without power](no-power.png) Without power |

The paper and the cables hang down here. In the game they go down behind the filing cabinet.

## What it does in the game

| State | When | Lamps that are lit |
| --- | --- | --- |
| `idle` | Until you print, and after you have torn off the page | OPERATE, Draft |
| `printing` | For 4.4 seconds after you press Print at the computer | OPERATE, Draft, DATA |
| `done` | Until you tear off the page | OPERATE, Draft, TEAR OFF |
| `off` | When the station loses its power for good, at the end | None |

- The page rises a line at a time. Click the printer to tear it off when it is done.
- The page is the only place that says how to tune the receiver: the converter takes off 1350.4 MHz, and it reads 70.0.
- The buttons, the levers, the knob and the doors can't be used.
- The panel is in English in every language, like the other equipment.
- When only the dish has lost its power, the printer still has its own.

### Where it differs from the real one

- The maker, Helion, and the model, Tracer 24, are made up. So are the badge, the serial number and the label at the back.
- It moves the page up for you to tear off as soon as it is done. The real one does that with switch 2-3 on, but waits three seconds first. The paper doesn't go back afterwards either.
- The letters are made of 5 × 7 dots, like on the computer's screen. 24 pins make finer ones.
- The cover can't be seen through, and there is no print head behind it.
- The colours in the code are darker than the real ones, or the lamps in the room would bleach them.
- Not made: the inside, the switches behind the small door, the underside, and the pictures beside the levers.

## How the real one works

This is what there is to build puzzles from. Only what is listed above is in the game.

### Lamps

| Lamp | Colour | Meaning |
| --- | --- | --- |
| OPERATE | Green | It is switched on |
| PAUSE | Orange | It isn't ready to print. It flickers when the print head is too hot; the printing goes on by itself once it has cooled. |
| DATA | Orange | There is something in the memory |
| MULTI-PART | Green | The lever is at 2 or more, for thick paper, and it prints slower. It blinks while you can adjust the paper with micro feed. |
| PAPER OUT | Red | There is no paper |
| BIN 1, BIN 2 | Green | That tray of an optional sheet feeder is chosen |
| TEAR OFF | Yellow | The paper has been moved to the edge where you tear it |
| CONDENSED | Green | Narrow letters are chosen |
| Ten fonts | Green | The one that is chosen: Draft, Courier, Roman, Sans Serif, Prestige, Script, Script C, Orator, Orator-S or OCR-B |

The user's guide says that PAUSE and DATA are orange, and another guide from Epson that they are yellow.

### Buttons

| Button | What it does |
| --- | --- |
| PAUSE | Stops the printing, and starts it again |
| LF/FF | A tap moves the paper one line. Held down, it goes to the next page. |
| LOAD/EJECT | Loads the paper, or backs it out to where it waits |
| Below TEAR OFF, without a name | Moves the paper to the edge where you tear it, and back. With sheet feeders, it chooses the tray. |
| CONDENSED | Narrow letters, on and off |
| FONT | Steps through the fonts |
| ALT and PAUSE | BUFFER CLEAR: empties the memory |
| ALT and LF/FF | MICRO FEED: moves the paper back by 1/180 inch |
| ALT and LOAD/EJECT | MICRO FEED: moves the paper forward by 1/180 inch |
| OPERATE | On and off |

While you switch it on:

- **LF/FF or LOAD/EJECT** held down gives a self-test, in letter quality or draft. It prints how the switches are set.
- **Both** held down gives a data dump: it prints everything it receives as hexadecimal numbers, with the characters beside them.

### Switches

There are 12, in two groups, behind the small door to the left of the panel. You turn them with something pointed. They only take effect when it is switched on again.

| Switch | On | Off |
| --- | --- | --- |
| 1-1 to 1-4 | The characters; see below | |
| 1-5 | Prints in one direction | Prints in both |
| 1-6 | Normal draft | Faster draft |
| 1-7 | No memory | 8 KB of memory |
| 1-8 | Skips an inch at each fold | Doesn't |
| 2-1, 2-2 | The length of the page; see below | |
| 2-3 | Moves the page up to be torn off by itself | Only with the button |
| 2-4 | Adds a new line at the end of each line | Doesn't |

| Characters | 1-1 | 1-2 | 1-3 | 1-4 |
| --- | --- | --- | --- | --- |
| PC 437 (United States) | On | On | On | On |
| PC 850 (Multilingual) | On | On | Off | On |
| PC 860 (Portugal) | On | Off | On | On |
| PC 863 (Canada-French) | On | Off | Off | On |
| **PC 865 (Norway)** | Off | On | On | On |

| Page | 2-1 | 2-2 |
| --- | --- | --- |
| 8.5 inches | Off | On |
| 11 inches | Off | Off |
| 11.7 inches (A4) | On | On |
| **12 inches**, like ours | On | Off |

### Paper

- Fan-folded paper from 101 to 254 mm wide. It can come in from the back, the front or below. Ours comes from the back.
- A lever on the right chooses between single sheets and the two ways of pulling fan-folded paper. In the wrong position, the roller turns but the paper stands still.
- The pile must be within a metre of the printer, and lie straight behind it.
- The knob on the right is only for paper that is stuck, with the power off.

### Beeps

| Beeps | Meaning |
| --- | --- |
| Three short ones | No paper |
| Five long ones | The print head can't move |

### Speed

210 letters a second in draft, 225 in the faster draft, and 70 in letter quality, all at 10 letters to the inch. A full line of 80 takes 0.38 seconds in draft. Ours prints one every 0.4.

### Places to write or hide something

- Behind the small door with the switches
- Behind the flap in front
- Under the smoked cover, by the ribbon
- The label at the back, and the underside
- The pile of paper on the floor

## How the real one looks

### Measures

The overall size is published. The rest is estimated from two photos taken at an angle, with an error of about 8%.

| Part | Size (mm) | From |
| --- | --- | --- |
| All of it, width × depth × height | 434 × 368 × 151 | User's guide |
| Weight | 6.1 kg | User's guide |
| Panel, width × height | 261 × 38 | Estimate |
| From the panel to the right edge | 12 | Estimate |
| Small door, width × height | 37 × 38 | Estimate |
| Flap in front, width | 268 | Estimate |

### Parts

- **Case:** the upper part juts out over a narrower base, and comes down to the ground towards the back.
- **Front:** it leans back a little. A rounded ridge runs along it, in three pieces. The one in the middle belongs to a flap, which folds down to feed single sheets.
- **Cover:** smoked plastic. The front slopes, and behind a step there is a grid of ribs. The back half is hinged and tips up.
- **Behind the cover:** a guide for single sheets, with two edge guides that slide. For fan-folded paper it lies flat, with the edge guides in the middle.
- **Beside that:** two cheeks with ribs, which rise towards the back.
- **Right side:** a round knob, sunk in. The lever for the kind of paper is beside the cover.
- **Left side:** a blue lever for the thickness of the paper, beside the cover. This is from photos of the LQ-570+.
- **Back**, seen from behind: the socket for the computer to the left, two screws for earth beside it, a label in the middle, and the mains to the right.

### Colours

Sampled from photos, so the light in them matters.

| Part | Colour | Photo |
| --- | --- | --- |
| Back | `#D5DBD8` | LQ-570, Recycled Goods |
| Front | `#B7B9B3` | LQ-570, Recycled Goods |
| Blue of the panel | `#BED5E3` | LQ-570, Recycled Goods |
| Frame round the buttons | `#41376D` | LQ-570+, TV Film Props |
| Lever on the left | `#7090CA` | LQ-570+, Wikimedia Commons |

## What we don't know

- Whether it was sold or used in Norway. It has a table for Norwegian characters, but we found no Norwegian advert, price or owner.
- How loud it is, and any recording of its sound
- What the underside looks like, and the left side of this exact model
- How the switches were set when it was sold in Norway

## Sources

The photos aren't ours, so they are only linked.

| Source | What is there | The exact model? |
| --- | --- | --- |
| [User's guide](https://files.support.epson.com/pdf/lq570_/lq570_u1.pdf), 1991 | Drawings of all parts on page 4 of the introduction, lamps and buttons on 3-2 to 3-5, switches on 3-6 to 3-12, faults in chapter 6, measures on 7-7 | Yes |
| [Service manual](https://archive.org/stream/printermanual-epson-lq-570-lq1070-service-manual/epsonlq-570lq1070servicemanual_djvu.txt), 1991 | The date and the beeps. It is scanned text, and hard to read in places. | Yes |
| [Recycled Goods](https://recycledgoods.com/epson-lq-570-dot-matrix-printer/) | Photos from the front at an angle, from the back, of the badge and of a self-test | Yes |
| [TV Film Props](https://www.tvfilmprops.co.uk/det/4681/Epson-LQ-570-Printer/) | Large photo at an angle, with the cover open and a panel you can read | Sister model LQ-570+, 1993 |
| [Wikimedia Commons](https://commons.wikimedia.org/wiki/File:Epson_LQ570+_with_CSF.JPG) | Photo from the left, by Corvair, CC BY-SA 4.0 | LQ-570+, with a sheet feeder |
| [Epson's product history](https://files.support.epson.com/pdf/general/prodhist.pdf), 2002 | When the other LQ models came out | No: it isn't on the list |
