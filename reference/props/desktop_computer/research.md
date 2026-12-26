# The computer and its monitor: research

| | |
| --- | --- |
| **Our models** | `DesktopComputer` in [`scripts/models/desktop_computer.gd`](../../../scripts/models/desktop_computer.gd) and `Monitor` in [`scripts/models/monitor.gd`](../../../scripts/models/monitor.gd) |
| **In the viewer** | `computer` and `monitor` |
| **Where they are** | On the desk in the control room, the monitor on top of the computer: `_build_monitor()` and `SCREEN_AT` in [`scripts/station.gd`](../../../scripts/station.gd) |
| **What you do with them** | You sit down and the rest of the game is on the screen: [`scripts/intro.gd`](../../../scripts/intro.gd), [`scripts/glass.gd`](../../../scripts/glass.gd), [`scripts/crt.gd`](../../../scripts/crt.gd) and [`scripts/console.gd`](../../../scripts/console.gd) |
| **Their sounds** | `start`, `boot_line`, `key` and others in [`tools/sounds/computer.gd`](../../../tools/sounds/computer.gd) |
| **The real computer** | IBM PS/ValuePoint 466DX2/D, type 6384, 1993 |
| **The real monitor** | Sony Multiscan 17sf, CPD-17SF1, manual dated 1994 |
| **The real speakers** | Neither has any beside the screen. A loose pair such as the Yamaha YST-M10, on sale by March 1994 |
| **The game is set** | 14 October 1994 |
| **Report from** | 26 December 2026. Research only: nothing in the game was changed. |

How measures are marked: **published** is from the maker's papers, **photo** is measured from a photo, and **guess** is a guess.

## Why these two

**The computer.** The ValuePoint is a plain office PC from a maker that sold everywhere. It has the same build as ours: a flat case with the floppy drive in the middle and two wide bays at the right.

- IBM's [maintenance manual][hmm] of 1993 covers this type, with beeps, error numbers, password, jumpers and drawings.
- There are photos of the front, back, top, underside and labels of real ones.
- The label on the back of [one of them][w53-label] has an N in a circle, the mark of Nemko, which approved electrical goods in Norway. That shows it was approved for sale there, not that it was sold.
- The [parts list][hmm] has a CD-ROM drive and a Sound Blaster 16 card, so it could be a "multimedia" PC like ours.

**The monitor.** The 17sf was a good 17-inch monitor for someone who looks at pictures all day.

- The full [user manual][sony-manual] is readable, and so are parts of the [service manual][sony-service], which lists a European version.
- An [owner's review][review] from August 1995 mentions the warranty Norwegian law gives, and a dealer 60 km away. So it was sold in Norway by then. That it was there by October 1994 is likely, not shown.
- It is light enough, at 19 kg, for a case to carry. We found no paper that says this case may carry it.

An IBM computer with a Sony monitor is our own pairing. Both use the ordinary 15-pin video plug.

**Rejected:**

| | Why not |
| --- | --- |
| [IBM 9527 "17P"][ibm17] | IBM's own 17-inch monitor would match best. But it weighs 26 kg, IBM warns against standing it on the computer, and we found little about its controls |
| [IBM 9525 "15P"][ibm15] | Light enough, but its picture is only 280 × 210 mm. Ours is 440 × 330 mm |
| Nokia Multigraph 447X | Nordic, and a 17-inch, but we found no manual or usable photos. The version with speakers is from [July 1996][nokia] |
| [HP Vectra 486U][vectra] | Looks much like ours, but we found fewer papers |
| IBM ValuePoint P60/D | The Pentium in the same series, so it fits our "586" sticker. We found no photos of it. It is the one to use if the sticker must be true |

## Our model against the real ones

### The computer

| | Ours | The real one |
| --- | --- | --- |
| Size | About 440 wide, 410 deep, 124 mm high with feet | [404 × 420 × 147 mm][hmm] in the manual, [405 × 421.5 × 144.3 mm][announce] in the announcement of the first 6384. Published |
| Processor | "586 PROCESSOR" sticker | A 486 at 66 MHz. A 586 is a Pentium, or a rival's answer to it |
| Memory | 16 MB in the start-up text | [Up to 64 MB][hmm]. 16 MB fits |
| Front | Nearly flat, slanting undercut | The left third stands out, and slopes back to the drives |
| Power button | Round | White and rectangular, at the far lower right |
| Lamps | Green for power, amber for the disk | Two small dark windows. **We don't know their colours** |
| Key lock | None | Round lock, left of the lamps |
| CD-ROM drive | Yes | An option. The photos show blank covers |
| Air slots | In the front | None seen in the front. Upright slots in the left side |
| Back | **Nothing made** | Fan, mains, six sockets, five card slots and a label |

What fits: the flat case, the order of the drives, the plate with the model's name, the oval shape as a maker's badge, stickers on the front, and a monitor on top.

### The monitor

| | Ours | The real one |
| --- | --- | --- |
| Glass you can see | 440 × 330 mm, 21.7 inches across | At most [328 × 242 mm, 16 inches][sony-specs]. Published |
| Cabinet | About 506 wide, 466 high, 460 mm deep | [406 × 426.5 × 451 mm][sony-specs] with the foot. Published |
| Speakers | One fixed on each side, about 0.64 m over all | None |
| Buttons | Three round ones, six mode lights, round power button | Four oval ones with a lamp each, four arrows, a reset pinhole, large oval power button |
| Lamps | One green, always lit | Green for power, and orange for power saving |
| Glass | Curved both ways, rounded corners | A Trinitron. Straight from top to bottom in the photos, curved sideways, with nearly square corners |
| Pattern in the picture | Lines across | Fine upright stripes, and thin wires across that steady them |
| Foot | Round, with a ball joint | Flat plate with sloping edges |
| Back | **Nothing made** but one black cable | Fixed grey cable, mains socket, label, large SONY, vents |

**The biggest error is the size.** Our glass is about a third too large each way for a 17-inch monitor. Its 550 mm diagonal is large even for one sold as 21 inches, because the size on the box was more than you could see.

**Speakers on the sides** of a monitor, as tall as the screen, were not found on any monitor from 1994. Loose ones were common enough to be compared in magazines. [One column][tidbits] from March 1994 recommends the Yamaha YST-M10, which is powered and shielded. [Its photos][yamaha] show tall, narrow, pale boxes with a full cloth or mesh front, close to our pods.

### If the monitor changes shape

The game is played on this glass, so there are three different changes:

| Change | What follows |
| --- | --- |
| **Smaller, still 4:3** | The game's own layout stays. `Glass` and `Console` only use the ratio, and `Room.distance()` moves the camera closer |
| **Another ratio** | Everything is laid out again: `Glass.monitor_size()`, the space for sheets beside it, and the 640 × 480 of `Console`. Avoid it |
| **Flatter glass, squarer corners** | `Crt.CORNER` and the curve in the shaders. `intro.gd` also uses `CORNER` for its dimming |

Keep 4:3. The Sony's largest picture is 1.355 to 1, but its [standard picture][sony-specs] is 300 × 225 mm, which is exactly 4:3.

A smaller monitor also means going through these again:

- `Monitor.GLASS_AT`, `Station.SCREEN_AT`, the two boxes you point at, the cable and the sticky note.
- The view of the dish over the monitor, from `SEAT`. The real pair would stand 0.57 m high (147 + 426.5 mm), against about 0.69 m for our box around them, so the view gets better.
- **The speakers beside the game.** The Sony has about 39 mm of plastic on each side of the picture, against our 33 mm round a larger glass. The screen fills 92 % of the window's height, so a 16:9 window has room for about 74 mm beside a Sony-sized glass, and 16:10 (Steam Deck) about 50 mm. That leaves about 35 and 11 mm of speaker to see, if it stands right beside the cabinet. Ours now leaves about 66 mm in 16:9. This is worked out in the plane of the glass, so try it before deciding.

## How the real ones work

This is what there is to build puzzles from. Only what is in "In the game now" is there today.

### In the game now

- The computer is off until you first sit down. Then it beeps, writes ten lines of start-up text, ends on `NO CARRIER`, and calls the BBS.
- Its lamps and the monitor's lamp are lit even before that.
- No button on either can be pressed.
- The picture opens from a dot to a line to a full picture in 0.9 seconds, and closes the other way in 1.1.

### The computer's controls

| Control | What it does |
| --- | --- |
| Power button | On and off |
| Key lock | [Locks the cover][hmm] with a bolt. The parts list has the lock and its bolt. We did not find that it locks the keyboard |
| Floppy drive | Slot, lamp while in use, button to eject |
| Voltage switch on the back | Slides between [100 to 125 and 200 to 240 volts][announce]. [Wrong setting][hmm] is one of the first faults the manual tells you to check |

### Starting up

From [the manual][hmm], when the power comes on:

1. A small symbol shows at the upper right of the screen. Pressing F1 while it is there opens the settings.
2. The memory is counted at the upper left.
3. An error number is written under the count if something is wrong.
4. The computer beeps, and looks for a system on the floppy, then on the hard disk.
5. If it finds none, a picture asks for a disk in drive A and F1.

It can take up to 90 seconds. Ours takes about four, and lists parts one by one, which the manual does not describe.

A ValuePoint 466DX2 in [a sales listing][ebay] says `Starting PC DOS...` next. [Its settings page][ebay-setup] is black and blue on pale grey, with blue bars at the top and bottom. It lists the processor, memory, video, disks and mouse.

### Beeps

| Beeps | What the manual checks first |
| --- | --- |
| One, during the start | Normal |
| None, but it works | System board |
| One long, two short | System board |
| Three short | Memory |
| Without a stop | System board |
| Short, again and again | Keyboard, perhaps a key held down |

With a Sound Blaster fitted, this model's [beeps come through that card][hmm]. So with the speakers turned off, you would miss them.

### Error numbers

| Number | Meaning, or what to check |
| --- | --- |
| 161 | Settings, or the clock's battery |
| 162 | Settings have changed, or the floppy drive |
| 163 | Date and time not set, or the battery |
| 164, 201 | Memory |
| 3xx | Keyboard |
| 604, 662 | Wrong kind of floppy drive |
| 86xx | Mouse |
| 24xx | Video or display |
| I9990301 | Hard disk |
| I9990305 | Nothing to start from |

All are from [the manual][hmm]. Enter on an error opens the settings.

### Password and settings

- A [password at power-on][hmm] can have up to seven letters and digits. It is asked for at every start.
- If it is forgotten, you open the case and move a small jumper on the board: J9 on one version of the board, J15 on the other.
- The settings hold the date, time, drives, the order it starts from, and the addresses of the serial and printer ports. What you can change is in square brackets.
- They are kept by a battery, so a dead one loses the date.

### The monitor's controls

There is no menu on the screen. From the manual's pages on [controls][sony-controls]:

| Control | What it does |
| --- | --- |
| The arrows alone | Brightness and contrast. **Sources disagree on which way is which:** the [review][review] has contrast sideways and brightness up and down, but the symbols on [the later model][sf2-controls] look the other way round |
| CENTER | Moves the picture |
| SIZE | Its width and height |
| GEOM | Straightens bent sides, and turns the picture |
| COLOR | 9300 K, 5000 K, or between. It starts at 9300 K, the bluer one |
| RESET | A pinhole. A short press resets this picture mode, two seconds resets everything |
| Power | On and off |

A chosen button's lamp lights, and goes out after 20 seconds or when you press it again. The orange lamp flashes when a setting can go no further. The monitor remembers settings for each kind of picture, ten of the user's own and six from the factory.

### The monitor's lamps

| Green | Orange | State | Back to a picture in |
| --- | --- | --- | --- |
| On | Off | Picture | |
| On | On | Resting, about 10 % power | About 3 seconds |
| Off | On | Nearly off, about 6 % power | About 10 seconds |
| Off | Off | Off, or no mains | |
| Flashes | Flashes | The monitor is broken | |

From the manual on [power saving][sony-specs] and [faults][sony-faults]. **A monitor switched on with the computer off, or its cable loose, ends up with only the orange lamp lit.**

### Switching the monitor on and off

- When it comes on, a coil takes stray magnetism off the tube for [about five seconds][sony-setup]. An [IBM manual for other monitors][ibm-displays] explains how: a strong field that dies away to nothing.
- That field is strong enough near the front to [harm tapes and disks][sony-setup]. Our floppies are on the same desk.
- Doing it again only works well after [at least 20 minutes][sony-faults].
- IBM's computer manual calls [patterns, crackling, clicks and a hum][hmm] normal for the first two or three seconds of a display.
- After switching off, the Sony manual says to [wait 30 seconds][sony-setup] before pulling the mains plug, so static can drain.
- **What this monitor's picture does as it goes off was not found.** Our line and dot are drama until somebody finds a video. Nor does any source say the picture grows from a dot when it comes on.

### Faults that show

- Uneven colours: magnetism. Switch off and on.
- A wavy picture: [fans, laser printers or another monitor][sony-faults] close by.
- Thin lines across: normal. They are the wires inside.
- Unplugged from the computer but switched on, an IBM display shows an [even pale picture with a black edge][hmm] when its controls are turned up. The Sony goes to sleep instead.

### For puzzles

- Which lamps are lit tells you if the mains, the computer or the cable is at fault.
- A password, on paper somewhere, or a case to open with a key to reach the jumper.
- A dead battery, and a computer that thinks it is another date.
- A picture turned black, blue or crooked with the monitor's own buttons, that you must bring back.
- Serial ports A and B on the back: the modem in one, the receiver or dish in the other.
- Beeps as a code. They come through the speakers.
- A floppy left in the drive. This one [goes on to the hard disk][hmm] by itself, where most computers stopped.
- Places for a note: under the monitor's foot, on the label on the back, behind a blank cover, inside the case.

Any number you show, on a label or an error, must not clash with the gate code or the radio channel.

## How the real ones look

### The computer

The front, from [an angle][x70-angle], [the left half][x70-left] and [the right half][w53-front]:

- The left part is flat and plain, and stands out from the rest. It slopes back at its right edge.
- High on it is an oval badge with `IBM` in blue stripes and `PS/ValuePoint` below, both tilted upwards.
- On one, a round `intel inside` sticker is low on the left. On another there is none.
- To the right, set back: the floppy drive in the middle, and a blank cover for a wide drive.
- A shelf with a grainy top runs below them, and under it, further out, is the second blank cover.
- Along the bottom is a strip in fields, divided by small upright ribs. From the left: `466DX2/D` in pale violet-blue, empty fields, the key lock with an open padlock beside it, the two lamps, and the power button.
- Over the lamps are the symbols for a disk (a cylinder) and for power (a line in a circle).

| Part | Size | How we know |
| --- | --- | --- |
| Case | 404 × 420 × 147 mm, 9.7 kg | [Published][hmm] |
| The left part | 110 mm wide, and 25 mm of slope | Photo, about 5 % |
| Badge | 36 × 25 mm | Photo, about 10 % |
| Opening for the floppy | 94 to 98 × 22 mm | Two photos |
| Blank covers | 143 to 146 × 41 mm | Two photos |
| Bottom strip | 20 mm high | Photo, about 8 % |
| Power button | 21 × 12 mm | Photo, about 8 % |
| Key lock | 15 mm across | Photo, about 10 % |
| Lamps | 6 × 3 mm, 15 mm apart | Photo, about 15 % |

The [widths come from a photo from the front][ebay-front], scaled to the published width, and the rest from [another][w53-front], scaled to a drive cover of 146 mm.

**The back**, seen [from behind][w53-back] and in [another photo][ebay-back]. Bare metal, with the painted cover round the edge. From left to right:

- The power supply: a round fan grille, then two mains sockets and a red voltage switch. One is for the computer's own cable, the other is an outlet for a monitor. We don't know if the button switches the outlet. The Sony's cable would need the right plug for it.
- A large white label, with the maker, `Machine Type 6384`, `Model Number W53`, approval marks and a bar code.
- Card slots lying flat: four in one opening, and one more.
- Along the bottom, each with a symbol: keyboard (round), mouse (round), serial A and B (9 pins), printer (25 pins), monitor (15 pins).

**The sides, top and underside.** The left side has upright vents. The [top][ebay-top] is one plain, grainy sheet, bent down over the sides. The [underside][ebay-under] is bare grey metal with four round feet. We found no photo of the right side. The [parts drawing][hmm] on printed page 72 shows it plain.

**Colours, judged by eye.** Warm off-white for the case, about `#DDD8CC`. The front is slightly greyer, and the floppy drive yellows more than what is round it. The name is a pale violet-blue, about `#8C90C0`.

### The monitor

From [the front][sf1-front] and the [manual][sony-manual]:

- `Trinitron` at the upper left of the frame, `Multiscan 17sf` at the upper right, and `SONY` in the middle below the glass. The lettering is dark grey.
- The controls are on a sunken strip, low and right of the middle. In order: `RESET`, `COLOR`, `GEOM`, `SIZE`, `CENTER`, the four arrows in a cross, the `POWER SAVING` lamp, the power lamp, and the power button. The order is read from [the next model][sf2-controls].
- The top edge is slightly curved.

| Part | Size | How we know |
| --- | --- | --- |
| Whole monitor | 406 × 426.5 × 451 mm, 19 kg | [Published][sony-specs] |
| Largest picture | 328 × 242 mm | [Published][sony-specs] |
| Standard picture | 300 × 225 mm | [Published][sony-specs] |
| Distance between stripes | 0.25 mm | [Published][sony-specs] |
| Turns and tilts | 90° sideways and 20° up and down, by the manual | [Published][sony-specs]. It doesn't say how these are split between the two ways |
| Plastic round the glass | 40 to 50 mm | [The review][review]. 39 mm at the sides follows from the published sizes |
| Middle of the glass above the base | About 260 mm | Guess, from the frame's width |

**The back** is only shown for [the next model, the 17sf II][sf2-back], which has the same published size: a large raised `SONY`, a label with approval marks, vents above and on the sides, a mains socket at the lower left, and a fixed grey cable with a thick lump near its 15-pin plug.

**Colours and surface, judged by eye.** Warm grey, about `#D8D6C8`, with a [fine leathery grain][sf2-corner]. It is greyer than the computer, and need not match it.

## Photos and drawings

| Link | What it shows | The exact model? |
| --- | --- | --- |
| [Computer at an angle][x70-angle] | The whole front, top and left | Yes, 6384-X70, 466DX2/D |
| [Left half of the front][x70-left] | Badge, slope, sticker, name. The best for shape | Yes |
| [Right half of the front][w53-front] | Lock, lamps, button, covers. The best for measures | Yes, 6384-W53 |
| [Its left side][w53-angle] | Side vents | Yes |
| [Name plate][w53-name] and [label][w53-label] | Lettering and marks | Yes |
| [Back][w53-back] | Every socket and slot | Yes |
| [In use, from the front][ebay-front] | Whole width, with a newer monitor on top | 6384 "466DX2". The listing doesn't say /D |
| [Top][ebay-top], [underside][ebay-under], [back][ebay-back] | Top seam, feet, sockets | Same listing |
| [Settings page][ebay-setup] | Layout and colours | Same listing |
| [Maintenance manual][hmm], printed p. 19 and 72 | Drawings of parts and the case taken apart | The 6384 series |
| [Monitor from the front][sf1-front] | All of the front | Yes, 17sf |
| [Service manual's cover][sony-service-png] | Drawing at an angle. The link may only open from the [page it belongs to][sony-service] | Yes |
| [At an angle][sf2-angle], [controls][sf2-controls], [corner][sf2-corner], [back][sf2-back] | Shape, buttons, grain, glass, back | The next model, 17sf II, made June 1996 |
| [Speakers][yamaha] | Front and back of a pair | Yes, Yamaha YST-M10 |

A [film about this computer][film] exists. We only opened its first seconds. It may have the sounds and lamp colours that are missing here.

## Decisions for the user

1. **Size of the glass.** Keep our large one as a made-up 21-inch monitor, or shrink it to a true 17-inch at 4:3? Suggested: shrink it, after trying how the speakers look beside the game. If it stays, it is too big and heavy to belong on this case.
2. **Speakers.** Loose ones beside the monitor, or fixed as now? Suggested: loose. They look nearly the same when you play.
3. **586 or 486.** Change the sticker to a 486, or keep a rare and dear Pentium? Suggested: 486. It suits the 16 MB and an observatory's budget.
4. **CD-ROM drive.** Keep it? Suggested: yes, it was an option.
5. **The glass.** Upright stripes and flat from top to bottom like a Trinitron, or the lines and curve of now? This changes how the whole game looks. Suggested: keep the look of the game, and only make the corners a little squarer.
6. **Lamps.** Should the monitor show orange until the computer is on? Suggested: yes. It is true, cheap, and explains why the screen is dark.
7. **What should work?** The least is the two power buttons. More is the monitor's buttons, the key lock, floppies and a password.
8. **Start-up.** Keep our ten lines, or add a memory count and one beep at the end of the test? Our text tells the player that the dish and receiver are there, so suggested: keep it, and add the count.
9. **The dot and line** when the screen goes on and off. Keep as drama? Suggested: yes.
10. **Backs.** Make them only if you can see them, or if a puzzle uses the sockets.

## What we don't know

- The colours of the computer's lamps, and what the fan, disk and power button sound like.
- The sound of the monitor coming on, and what its picture does as it goes off.
- The right side of the computer, and the back of the exact monitor.
- Whether the monitor was in Norwegian shops by October 1994, and any Norwegian sale of the computer.
- How the monitor's brightness and contrast arrows are laid out.
- What the case can carry.
- The size of the Yamaha speakers, and whether they were sold in Norway.
- Which video chip it has. [One owner][x86] says S3, while [a settings page][ebay-setup] and [another listing][w53] say ET4000. There were two versions of the board.
- Where the first 6384 had its power switch. [The announcement][announce] can be read as the back, but the photos show a button in front.
- The exact colours. All were judged by eye from photos in different light.

## Sources

**The computer**

- [IBM PS/ValuePoint maintenance manual, S61G-1423-01, 1993][hmm]
- [IBM's announcement of the 6384, October 1992][announce]
- [Size and weight in IBM's service notes][ibm-size]
- Sales listings with photos: [6384-W53][w53], [6384-X70][x70] and [a working 466DX2][ebay]
- [An owner's page about the 466DX2/D][x86]
- [Board of the 6384/D][board]
- [Wikipedia on the series][wiki]

**The monitor**

- [Sony manual for the 15sf and 17sf, 1994][sony-manual]
- [Sony service manual, the open preview pages][sony-service]
- [Review by an owner, August 1995, in French][review]
- [Sales listing for the 17sf II][sf2]
- [IBM manual on how displays are repaired, 1993][ibm-displays]

**Others considered, and the speakers**

- [IBM 9527][ibm17], [IBM 9525][ibm15], [HP Vectra 486U][vectra], [Nokia's 1996 monitors][nokia]
- [TidBITS on speakers, March 1994][tidbits], and [a listing for the YST-M10][yamaha]

[hmm]: https://sharktastica.co.uk/resources/docs/pdf/IBM_S61G-1423-01_PSValuePoint-638X-HMM_1993_kev009.pdf
[announce]: https://sharktastica.co.uk/resources/docs/txt/IBM_ZG92-0348_PSVP-6384-Announce_1992_IBM.txt
[ibm-size]: https://infania.net/misc/pcpartnerinfo/ctstips/7256.html
[w53]: https://recycledgoods.com/ibm-6384-w53-466dx2-d-desktop/
[w53-angle]: https://cdn11.bigcommerce.com/s-a1x7hg2jgk/images/stencil/1280x1280/products/19401/332598/IBM-6384-W53-466DX2D-Desktop_109039__38212.1786200095.jpg
[w53-front]: https://cdn11.bigcommerce.com/s-a1x7hg2jgk/images/stencil/1280x1280/products/19401/332593/IBM-6384-W53-466DX2D-Desktop_109043__46590.1786200096.jpg
[w53-name]: https://cdn11.bigcommerce.com/s-a1x7hg2jgk/images/stencil/1280x1280/products/19401/332592/IBM-6384-W53-466DX2D-Desktop_109042__73993.1786200096.jpg
[w53-label]: https://cdn11.bigcommerce.com/s-a1x7hg2jgk/images/stencil/1280x1280/products/19401/332591/IBM-6384-W53-466DX2D-Desktop_109041__04065.1786200096.jpg
[w53-back]: https://cdn11.bigcommerce.com/s-a1x7hg2jgk/images/stencil/1280x1280/products/19401/332590/IBM-6384-W53-466DX2D-Desktop_109040__73296.1786200095.jpg
[x70]: https://recycledgoods.com/ibm-6384-x70-486-ps-2-valuepoint-466dx2-d/
[x70-angle]: https://cdn11.bigcommerce.com/s-a1x7hg2jgk/images/stencil/1280x1280/products/30818/387674/IBM-6384-X70-486-PS2-Valuepoint-466DX2D_164080__31688.1786245135.jpg
[x70-left]: https://cdn11.bigcommerce.com/s-a1x7hg2jgk/images/stencil/1280x1280/products/30818/387670/IBM-6384-X70-486-PS2-Valuepoint-466DX2D_164081__24883.1786245135.jpg
[ebay]: https://www.ebay.com/itm/158151253238
[ebay-front]: https://i.ebayimg.com/images/g/~E0AAeSwglJqcRpH/s-l1600.webp
[ebay-setup]: https://i.ebayimg.com/images/g/E3kAAeSwDhxqcRpG/s-l1600.webp
[ebay-top]: https://i.ebayimg.com/images/g/K38AAeSwhQNqcRpJ/s-l1600.webp
[ebay-under]: https://i.ebayimg.com/images/g/RJMAAeSw1bNqcRpK/s-l1600.webp
[ebay-back]: https://i.ebayimg.com/images/g/AKUAAeSw9rhqcRpL/s-l1600.webp
[x86]: https://thex86generation.art.blog/2018/02/06/ibm-psvaluepoint-486-dx2/
[board]: https://theretroweb.com/motherboards/2958
[wiki]: https://en.wikipedia.org/wiki/IBM_PS/ValuePoint
[film]: https://www.youtube.com/watch?v=aTpEsHB3Qx0
[sony-manual]: https://www.manualsdir.com/manuals/629488/sony-cpd-15sf1-cpd-17sf1.html
[sony-setup]: https://www.manualsdir.com/manuals/629488/sony-cpd-15sf1-cpd-17sf1.html?page=3
[sony-controls]: https://www.manualsdir.com/manuals/629488/sony-cpd-15sf1-cpd-17sf1.html?page=5
[sony-specs]: https://www.manualsdir.com/manuals/629488/sony-cpd-15sf1-cpd-17sf1.html?page=7
[sony-faults]: https://www.manualsdir.com/manuals/629488/sony-cpd-15sf1-cpd-17sf1.html?page=8
[sony-service]: https://elektrotanya.com/sony-cpd17sf1.pdf/download.html
[sony-service-png]: https://elektrotanya.com/PREVIEWS/94576954/23432455/sony/sony-cpd17sf1.pdf_1.png
[review]: http://obligement.online.fr/articles/sony_trinitron_17sf.php
[sf1-front]: http://obligement2.free.fr/gfx2/trinitron_multiscan_17sf.jpg
[sf2]: https://recycledgoods.com/sony-cpd-17sf2-17-crt-svga-monitor/
[sf2-angle]: https://cdn11.bigcommerce.com/s-a1x7hg2jgk/images/stencil/1280x1280/products/34097/403542/Sony-CPD-17SF2-17-CRT-SVGA-Monitor_179933__68368.1786256169.jpg
[sf2-controls]: https://cdn11.bigcommerce.com/s-a1x7hg2jgk/images/stencil/1280x1280/products/34097/403537/Sony-CPD-17SF2-17-CRT-SVGA-Monitor_179934__62467.1786256170.jpg
[sf2-corner]: https://cdn11.bigcommerce.com/s-a1x7hg2jgk/images/stencil/1280x1280/products/34097/403538/Sony-CPD-17SF2-17-CRT-SVGA-Monitor_179935__88506.1786256170.jpg
[sf2-back]: https://cdn11.bigcommerce.com/s-a1x7hg2jgk/images/stencil/1280x1280/products/34097/403539/Sony-CPD-17SF2-17-CRT-SVGA-Monitor_179936__93119.1786256170.jpg
[ibm-displays]: https://archive.org/download/ps-2-displays-maintenance-manual/PS2%20Displays%20Maintenance%20Manual.pdf
[ibm17]: https://infania.net/misc/pcpartnerinfo/ctstips/e1ca.html
[ibm15]: https://infania.net/misc/pcpartnerinfo/ctstips/ae7e.html
[nokia]: https://www.telecompaper.com/news/nokia-launches-new-multigraph-monitor--86212
[vectra]: https://hpmuseum.net/display_item.php?hw=962
[tidbits]: https://tidbits.com/1994/03/07/speaker-notes/
[yamaha]: https://www.ebay.com/itm/254987864702
