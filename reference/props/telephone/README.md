# The office phone

| | |
| --- | --- |
| **Our model** | `Telephone` in [`scripts/models/telephone.gd`](../../../scripts/models/telephone.gd) |
| **In the viewer** | `telephone`, `telephone, ringing` and `telephone, off the hook` |
| **Where it is** | On the desk in the control room: `_build_phone()` in [`scripts/station.gd`](../../../scripts/station.gd) |
| **What you do with it** | [`scripts/intro.gd`](../../../scripts/intro.gd): it rings, you answer, you hang up |
| **Its sounds** | `phone_*` in [`tools/sounds/station.gd`](../../../tools/sounds/station.gd), and `phone_voice()` in [`scripts/live_sounds.gd`](../../../scripts/live_sounds.gd) |
| **The real one** | Ericsson DBC 661, also sold as the Dialog 2661, for the MD110 office exchange |
| **Its time** | Early 1990s. The game is set on 14 October 1994. |
| **Report from** | 25 December 2026 ([the original](https://claude.ai/artifact/Ai2rgrSZgJSMd2cuMgZLg6)) |

A beige office phone with 38 keys, 19 small lamps and a display of four lines. It belongs to an office exchange, so it has an extension number and can do much more than a phone at home.

## Our model

Take these again after a change to the model:

```sh
godot --path . --windowed tools/viewer.tscn -- --report=telephone
```

| | |
| --- | --- |
| ![From the front](front.png) From the front | ![From above](above.png) From above |
| ![From the right](from-the-right.png) From the right | ![From the left](from-the-left.png) From the left |
| ![The right side](right-side.png) The right side | ![The back](back.png) The back |
| ![The keys](keys.png) The keys | ![Off the hook](off-the-hook.png) Off the hook |
| ![Idle](display-idle.png) Idle | ![Ringing](display-ringing.png) Ringing |
| ![During a call](display-call.png) During a call | |

## What it does in the game

| State | Display | Lamp beside Access 1 |
| --- | --- | --- |
| `idle` | Time, date, CONTROL ROOM 21, and the names of F1 to F4 | Off |
| `ringing` | Time, date, INCOMING CALL, LINE 1 | Flashes twice a second |
| `call` | Time, date, CONNECTED, LINE 1 | Steady |

- You can lift the handset and put it back. The cord follows you, and keeps you near the phone.
- The keys can't be pressed.
- The clock stands at 22:07, like the one on the wall.
- It has a backup battery, so the display and the lamp work without power in the station.
- Its extension is 21. The emergency list on the corkboard has 12 for the gate, 31 for power and 40 for Dr. Moe.
- The speed-dial keys say Control, Dish 2, Gate, Weather, Dr. Moe and Home. Six are free.
- The labels and the display follow the language of the game.

### Where it differs from the real one

- The maker, SAMBAND, and the model, SX 40, are made up.
- The colours in the code are darker than the real ones, or the lamp on the desk would bleach them.
- The text on the display during a call, and the names of F1 to F4, are our own. The sources only say what the idle display has where.
- The Norwegian labels are our own translation.
- The backup battery is our choice, not something the sources say.
- Not made: the tray (only its grip is there), the details of the underside, the grain of the plastic, and a display that tilts.

## How the real one works

This is what there is to build puzzles from. Only what is listed above is in the game.

### Lamps

| Lamp | Meaning |
| --- | --- |
| Off | The line is free, or the function is off |
| Steady | The line is in use, or the function is on |
| Flashing | Incoming call |
| Slow flash | Call on hold |
| Fast flash | The line is in use on another phone |

### Keys

Seven rows and six columns. A dot (•) is a small round lamp to the left of the key.

| Row | 1 | 2 | 3 | 4 | 5 | 6 |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | • Prog | F1 | F2 | F3 | F4 | Menu |
| 2 | • Dotted line for a label | 1 | 2 | 3 | • Speed dial | • Speed dial |
| 3 | • Access 2 | 4 | 5 | 6 | • Speed dial | • Speed dial |
| 4 | • Access 1 | 7 | 8 | 9 | • Speed dial | • Speed dial |
| 5 | • Mute | * | 0 | # | • Speed dial | • Speed dial |
| 6 | Volume slider | (slider) | | • Inquiry | • Speed dial | • Speed dial |
| 7 | • Speaker | Clear | | Transfer | • Speed dial | • Speed dial |

- **To use a speed dial**, press its key once.
- **To store one**, press Prog, then a free speed-dial key, whose lamp lights. Enter up to 20 digits, press the same key again, and then Prog. The guide online has lost the names of the first and the last key. Prog is taken from what the German manual says about it.

### Display

Four lines of 20 characters, dark on grey-green. When idle: the time at the top left, the date at the top right, the extension number on the third line, and the names of F1 to F4 on the last.

### Ringing

Ten tones to choose from, and three patterns: single, double, and interrupted fast. A switch on the right side has four levels of volume.

### Places to write or hide something

- The strips of paper above the twelve speed-dial keys
- The key with only a dotted line
- The small window under the handset, for the phone's own number
- The tray that slides out from under the front, with a lined paper list of phone numbers
- The label on the underside

## How the real one looks

### Measures

Only the overall size is published, and it is a museum's measurement of the sister model 2631. The rest is estimated from a drawing and a photo from the front, with an error of about 5%.

| Part | Size (mm) | From |
| --- | --- | --- |
| All of it, width × depth × height | 220 × 200 × 85 | Museum record, 2631 |
| Body without the overhang of the handset, depth | 195 | Estimate |
| Left section, with the handset, width | 75 | Estimate |
| Key panel, width | 132 | Estimate |
| Rail at the right edge, width | 12 | Estimate |
| Handset, length × width | 199 × 52 | Estimate |
| Upper section, with the display, depth | 70 | Estimate |
| Display window, width × height | 80 × 26 | Estimate, drawing of the 661 |
| Number keys, width × height | 13 × 10 | Estimate |
| Oval keys, width × height | 13 × 6.5 | Estimate |
| Between key rows, centre to centre | 16.5 | Estimate |
| Between number columns | 16.5 | Estimate |
| Between the two speed-dial columns | 25 | Estimate |
| Tray, width | 105 | Rough estimate |

### Parts

- **Body:** a low wedge with rounded corners, higher at the back. The display section and the key panel are separate faces, with a ridge between them.
- **Handset:** one chunky, angular piece with a clear bend. It lies on the left and reaches slightly past the back edge.
- **Under the handset:** the slots of the loudspeaker, which show on both sides, and the window for the phone's own number.
- **Display:** its angle can be adjusted, according to the manual.
- **Speed-dial keys:** each has a strip of white paper above it, inside a grid of thin red lines. Red lines also run between the number rows.
- **Front:** a grip for the tray. The microphone is at the edge, towards the right.
- **Underside:** four feet, a round slotted disc on the handset side, channels for the cords, screw holes and a blue label.
- **Cord:** thick and coiled, in the colour of the body. It leaves the base through a channel, and goes into the lower end of the handset.

### Colours

Sampled from photos, so the light in them matters. Resellers also list it in charcoal and white.

| Part | Prop house photo | Museum photo (warmer, perhaps aged) |
| --- | --- | --- |
| Body | `#DAD2C1` | `#E1C7AF` |
| Handset | `#C6BBA5` | `#DEC4A9` |
| Key panel | `#C9C5BA` | `#E2CCB4` |
| Oval keys | `#D0C8B6` | `#E0C6A5` |
| Number keys, with white digits | `#645A58` | `#876E5A` |
| Display, switched off | A blue reflection, ignore | `#9B9C8C` |

The small text, the logo and the grid are brick red, about `#B0483A` by eye. The plastic has a fine matt grain, clearest on the handset.

## What we don't know

- The year it came out. The prop house dates its phones to 1991, and the museum its 2631 to 1993. The drawing in the German manual shows a display with the date 25 May 1992.
- What the back edge and the left side look like straight on
- How high the front edge is, and what it weighs
- Whether it was used in Norway, and what the labels said there. The German one has translated labels.

## Sources

The photos aren't ours, so they are only linked.

| Source | What is there | The exact model? |
| --- | --- | --- |
| [German manual, page 6](https://www.manualslib.de/manual/241170/Ericsson-Md110.html?page=6#manual) | Drawing from the front, with numbered parts | Yes, 2661 |
| [German manual, page 7](https://www.manualslib.de/manual/241170/Ericsson-Md110.html?page=7#manual) | What the keys do | Yes, 2661 and 2662 |
| [US guide, page 1](https://www.manualslib.com/manual/23642/Ericsson-Mar06.html) | Small photo of a beige one in use | Yes, 661 |
| [US guide, page 7](https://www.manualslib.com/manual/23642/Ericsson-Mar06.html?page=7#manual) | Where the keys are, and their names | Yes, 661 |
| [US guide, page 12](https://www.manualslib.com/manual/23642/Ericsson-Mar06.html?page=12) | Lamps, ringing, speed dial | Yes, 661 |
| [Instituto Futuros, etbh120](https://acervo.institutofuturos.org.br/acervo-museologico/telefone-de-mesa-236/) | Photos from the front, the side and below, with the tray out; size and date | Sister model 2631: the same keys, but a display of two lines |
| [TV Film Props, photo](https://www.tvfilmprops.co.uk/userdata/PRODPIC-5065.jpg) ([listing](https://www.tvfilmprops.co.uk/det/5065/Ericsson-Desk-Phone-MD110/)) | Large photo at an angle; 1991 | Looks like a 661, listed only as MD110 |
| [MD110 system description](http://www.geocities.ws/md110ar/Files/md110.pdf) | The display is 4 × 20 | The system |
