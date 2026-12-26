# The engine heater timer: research

| | |
| --- | --- |
| **Our model** | `EngineHeater` in [`scripts/models/engine_heater.gd`](../../../scripts/models/engine_heater.gd) |
| **In the viewer** | `engine heater` |
| **Where it is** | In the garage, on the wall with the big door, 2.45 m to the right of the middle: `build_garage()` in [`scripts/outhouse.gd`](../../../scripts/outhouse.gd). It has a fuse of its own, "Engine heater, garage", 10 A, in [`scripts/models/fuse_box.gd`](../../../scripts/models/fuse_box.gd). |
| **What you do with it** | Nothing yet |
| **The real timer** | Diehl timer for outdoors and damp rooms, with a day disc. Clas Ohlson sold it as number 32-677. Diehl's own name for it wasn't found. |
| **The real cable and inlet** | DEFA's, of the 1980s: a black cable with a big round three-pole connector, and an inlet with a hinged cap |
| **The real heater** | A plug heater of 550 W in the engine block. For this car: Calix M5T 194A |
| **Its time** | The timer is in catalogues from 1986–87 to 1994–95. The game is set on 14 October 1994. |
| **Report from** | 26 December 2026. Research only: the model hasn't been changed. |

An engine heater is an electric element in the cooling water of the engine. You plug the car into the wall, and a timer turns it on some time before you drive.

Our model is one box on the wall. The real thing would more likely have been four: a socket, a plug-in timer, a loose cable, and an inlet on the car.

## Why this one

**DEFA is right for the heater, the cable and the inlet, but not for the timer.**

- DEFA is Norwegian. It [launched its first engine heater in 1960](https://lokalhistoriewiki.no/wiki/DEFA_AS), and has had its head office at Nesbyen since 1967.
- In the early 1980s it launched a complete system for heating cars, [with a timer inside the car](https://lokalhistoriewiki.no/wiki/DEFA_AS). I found no timer for the wall by DEFA. That doesn't prove there was none.

**The Diehl timer is the best documented one from the right year.**

- It is in Clas Ohlson's catalogue for [August 1994 to August 1995, page 180](https://storage.googleapis.com/inderes-ir-pages-dev-assets/clasohlson/documents/Clas%20Ohlson%20katalog%201994-1995.pdf#page=92), for 326 Swedish kroner. The oldest one I found it in is [1986–87](https://storage.googleapis.com/inderes-ir-pages-dev-assets/clasohlson/documents/Clas%20Ohlson%20katalog%201986-1987.pdf#page=110).
- It is made for damp rooms, has a lid and an earthed socket, and is guaranteed to work down to −30 °C.
- It has our model's main parts: a dial for a day and one socket, in one upright box.
- Clas Ohlson had a shop at Torggata 2–6 in Oslo, and a Norwegian catalogue ([page 158 of the PDF](https://storage.googleapis.com/inderes-ir-pages-dev-assets/clasohlson/documents/Clas%20Ohlson%20katalog%201994-1995.pdf#page=158)).

**The weak point:** I only have the Swedish catalogue. The one from 1986–87 says that [some electrical goods couldn't be sold to Norway](https://storage.googleapis.com/inderes-ir-pages-dev-assets/clasohlson/documents/Clas%20Ohlson%20katalog%201986-1987.pdf#page=126). So it is likely that this timer could be had in Norway in 1994, but not proven. The catalogue doesn't mention engine heaters beside it either.

### The others

| Timer | For it | Against it |
| --- | --- | --- |
| [Theben AT-1](https://www.onninen.fi/en/theben-kopplingsur-mekanisk-at-1-bil-varmare-16a-ip20/p/AAI942) | Made for car heaters. **Starts exactly two hours before the time you set**, just as ours is described. | Sold in Finland today. No proof that it existed in 1994. IP20, so it must be inside another box. |
| [Grässlin V86/1 ST 2h](https://www.k-rauta.fi/tuote/kellokytkin-grasslin-v861-st-2h-m1-230v-mekaaninen-autolammitin/4010940015046) | Made for car heaters, on for two hours | The same, and it is only the works for a box |
| [ABB boxes, type CWA with CWB11–18](https://library.e.abb.com/public/850fdc6d93294f7dc1257b1a005bc154/2CMC812004B0002_A_en_Outlet_boxes_for_car_heater.pdf) | Real wall boxes for car heaters, with a knob for each socket. Drawings with measures. | Printed in 2004. For car parks, with two sockets. On for three hours, not two. The brochure lists parts for older types, but doesn't show them. |
| [An older box by Garo](https://www.byggahus.se/forum/threads/motorvarmaruttag.102091/) | On a garage wall in Sweden. A knob for how many hours it is until you drive. | Only described, in 2008, as an older model. No name, year or photo of it. |
| Other timers on [the same page of 1994](https://storage.googleapis.com/inderes-ir-pages-dev-assets/clasohlson/documents/Clas%20Ohlson%20katalog%201994-1995.pdf#page=92), by Theben and others | The right year | For indoors |

If the two hours matter more than the year, take the way the AT-1 works and put it in the Diehl's case.

## Our model against the real one

These are read from the code. I didn't take new pictures of the model.

**What fits**

- A dial that goes round once a day, with small parts round the edge to push, and one socket
- A 10 A limit: the Diehl takes 2200 W, which is 9.6 A at 230 V
- Its own 10 A fuse. A heater of 550 W uses 2.4 A.
- A cable that hangs in a coil when it isn't in use. It is about 5 m by my sum, and [5 m was sold in 1994](https://storage.googleapis.com/inderes-ir-pages-dev-assets/clasohlson/documents/Clas%20Ohlson%20katalog%201994-1995.pdf#page=57).

**What is wrong**

| Ours | The real one |
| --- | --- |
| The hours go up clockwise. | On the [AT-1](https://www.onninen.fi/en/theben-kopplingsur-mekanisk-at-1-bil-varmare-16a-ip20/p/AAI942) they go up **anticlockwise**, because the dial turns clockwise past a fixed mark. The Diehl's figures are too small to read. |
| 0 is at the mark, so the dial says midnight. | It should say about 22, like the clock on the wall at 22:07. |
| Three teeth are red, 4, 5 and 6. That is **three** hours, 04:00 to 07:00. | The comment in the code says two. |
| 24 teeth, one for each hour | 96, one for each quarter of an hour. Two hours are eight of them. |
| 146 × 266 mm | About 65 × 127 mm. Ours is twice as wide and high. |
| Dial on top, socket below | The other way round on the outdoor one. The indoor ones by Diehl are like ours. |
| No lid | A grey lid over the socket, and a clear one over the dial |
| Ivory, with a printed label "ENGINE HEATER 230 V 10 A" | Grey. No such label can be seen. |
| Fixed to the wall, with a pipe from the ceiling | It plugs into an ordinary socket, which could have that pipe. |
| An orange cable | Black with yellow lines, in the catalogue of 1994. I found no orange one from the time, but didn't look for one long. |
| A connector 28 to 34 mm wide | Bigger, perhaps 45 mm (a guess) |
| The other end of the cable has nowhere to go | An inlet at the front of the car |

## How the real one works

This is what there is to build puzzles from.

### The timer

The outdoor one has [the same data as number 32-469](https://storage.googleapis.com/inderes-ir-pages-dev-assets/clasohlson/documents/Clas%20Ohlson%20katalog%201994-1995.pdf#page=92), the indoor one:

- Runs on the mains, 230 V. Up to 2200 W.
- The shortest time on is 15 minutes. You can have several times a day, and they repeat every day.
- Its sister, 32-678, has a disc for a week. There the shortest time is two hours.

How you use it, as far as the photos show:

1. Turn the dial until the time is at the mark. On the indoor one, the mark is a small arrow at the left edge.
2. Push the parts round the edge for the time it should be on. In the photo of the indoor one, those are orange and the rest are black. That orange means on is my reading.
3. Plug the cable into the socket, and close the lids as far as they go.

- **It doesn't know when you will drive.** You work out the two hours yourself. For 07:00, push the eight parts from 05:00 to 07:00.
- **The AT-1 does it for you.** [Turn it clockwise to set the time, and anticlockwise to set when you drive](https://www.onninen.fi/en/theben-kopplingsur-mekanisk-at-1-bil-varmare-16a-ip20/p/AAI942). It comes on two hours before.
- **A slide on the left side** of the Diehl shows in [the photo from 1987](https://storage.googleapis.com/inderes-ir-pages-dev-assets/clasohlson/documents/Clas%20Ohlson%20katalog%201987-1988.pdf#page=110). What it does isn't said. A switch between "timer" and "always on" is my guess.
- **Lamps:** none that can be seen.
- **Sound:** nothing found. A faint hum from the motor and a click when it switches would be a guess.

### States

| Timer | Cable | Heater |
| --- | --- | --- |
| Off time | In the car | Cold |
| On time | In the car | Warms the engine |
| On time | On its hook | Nothing happens |
| No power | Either | Cold, and the timer has stopped |

**After a power cut it is wrong.** The catalogue lists models with a reserve that keeps them running without power, but says nothing of one here. So this timer should stop, and then go on, late by as long as the power was gone. This follows from how it works. No source says it.

That is the best thing here for a puzzle: *how far the dial is behind the clock on the wall is how long the power was gone.*

### How long it should be on

Calix has [a table for it](https://res.cloudinary.com/baywa-ag-p/raw/upload/f_auto/A3062379.pdf):

| Outside | −20 °C | −10 °C | −5 °C | 0 °C | +10 °C |
| --- | --- | --- | --- | --- | --- |
| Hours | 3 | **2** | 1.5 | 1 | 1 |

Two hours means about −10 °C, which is cold for the middle of October. It fits as a setting for the winter that nobody changes.

### The heater, in this car

The car is a [Mazda 323 1.3 from 1986](../hatchback/README.md). Mazda calls its engine [E3](../hatchback/research.html).

- Calix lists "323 -->1987 1.3 E3" for its [M5T 194A](https://res.cloudinary.com/baywa-ag-p/raw/upload/f_auto/A3062379.pdf): 550 W, 230 V. The sheet is from 2010. What was sold in 1986 may have had another number.
- It is **not** put in a hose. You drain the water, knock out a round steel plug in the engine block (a frost plug), and push the heater into the hole.
- The drawing for this engine shows four such holes in a row under the manifold. The heater goes in the **second one from the end with the belts**.
- Which way that side faces in this car isn't shown. If the belts are on the car's right and the manifold faces forward, the heater is behind the radiator, right of the middle. That is a guess.
- You can hear it: the sheet says a working heater [simmers faintly](https://res.cloudinary.com/baywa-ag-p/raw/upload/f_auto/A3062379.pdf).
- It can break if there is air, ice or dirt in the water, or too little of it. It also must not get power that goes on and off quickly.
- It must be earthed all the way, from the heater through the body of the car to the wall.

DEFA made the same kind. [A box of about 1982](https://www.finn.no/recommerce/forsale/item/453138308), sold as unused, holds heater number 117 for Japanese cars. A note in it is marked 0782, which I take for July 1982. No Mazda is in the part of its table that can be read, so DEFA's number for this car isn't known.

### The inlet on the car

No photo of one on a 323 was found, so this is from general instructions.

DEFA's own, in Norwegian, from [the photographed sheet](https://www.finn.no/recommerce/forsale/item/453138308?ci=2) (the seller says it is newer than the box) and [the handbook of 2009](https://www.defa.com/content/uploads/Documentation/Downloads/Technical-information/Electrical-preheating/Norwegian/Tekninsk-H%C3%A5ndbok-Motorvarmere-2009.pdf):

- Outside the cabin, where it is safe from spray and knocks
- Screwed to sheet metal, since its foot is also the earth. On a plastic bumper it needs an earth wire of its own.
- Tilted **down** towards its opening, by at least 5°, so that water runs out
- The cap hinged at the top or at a side, never at the bottom

The seller of the old box says its cable goes [through the grille, or another place that fits](https://www.finn.no/recommerce/forsale/item/453138308). A much later bracket by Calix [hangs under the number plate](https://calix.se/wp-content/uploads/2024/01/Mounting-bracket.pdf), with the cable through the grille.

**My proposal** (a guess): on a small steel bracket low in the black grille, on the **car's right**, about 0.28 m from the middle and 0.58 m up. The timer is on that side of the car. The cable to the engine is then short, and the painted body has no hole.

From the socket in our model to there is about 2.55 m in a straight line. So the cable of 2.5 m is too short, and the one of 5 m is right.

### For puzzles

- **The dial and the clock:** the difference is how long the power was gone, as above.
- **The time set:** the parts that are pushed say when somebody meant to drive, every day.
- **The cable:** on its hook, or in the car. Somebody meant to leave, or didn't.
- **The fuse:** "Engine heater, garage" can be taken out. Then the dial has stopped at the time it happened.
- **The engine:** a warm bonnet, or a faint simmering, when it should be cold
- **Places to hide something:** under the lid of the socket, behind the timer when it is unplugged, inside the cap of the inlet, and in the coil of cable

## How the real one looks

### Measures

The timer's own size isn't given. A Diehl on [the same page](https://storage.googleapis.com/inderes-ir-pages-dev-assets/clasohlson/documents/Clas%20Ohlson%20katalog%201994-1995.pdf#page=92), Secura night safe, is published as 125 × 65 × 72 mm. I scaled the photo by taking the round opening of the socket to be 40 mm, which gave nearly the same.

| Part | Size (mm) | From |
| --- | --- | --- |
| Timer, width × height | 65 × 127 | Photo of 1994, ±10% |
| Timer, depth without the plug | About 45 | Guess, from the photo of 1987 |
| Opening of the socket, across | 40 | Assumed, the scale for the rest |
| Dial with its dark edge, across | 55 | Photo of 1994, ±10% |
| Cable, length | 2500 or 5000 | [Published](https://storage.googleapis.com/inderes-ir-pages-dev-assets/clasohlson/documents/Clas%20Ohlson%20katalog%201994-1995.pdf#page=57) |
| Cable, across | About 9 | Guess |
| Old connector and inlet, across | About 45 | Guess, ±10 mm |
| Metal tube on the inlet's cable, across | A quarter of the inlet, so about 12 | Photo of the DEFA box, scaled from the guess above |
| Hole for a DEFA MiniPlug, which is newer | 24.5 | [Published, 2009](https://www.defa.com/content/uploads/Documentation/Downloads/Technical-information/Electrical-preheating/Norwegian/Tekninsk-H%C3%A5ndbok-Motorvarmere-2009.pdf) |
| Hole for a Calix inlet, new | 29 | [Published, 2017](https://calix.se/download/42/cable-kits/4096/mkms.pdf) |
| ABB box, width × height × depth | 201 × 309 × 215 | [Published, 2004](https://library.e.abb.com/public/850fdc6d93294f7dc1257b1a005bc154/2CMC812004B0002_A_en_Outlet_boxes_for_car_heater.pdf) |

### Parts

**The timer**, from the photos of 1987 and 1994

- **Body:** a flat upright box with soft corners. A seam runs round the side, halfway back.
- **Upper half:** the socket, round and black in a raised ring. A thick, stiff lid is hinged at the top edge, and swings up until it sticks straight out.
- **Lower half:** the dial, under a clear lid hinged just below the socket
- **Dial:** a dark disc with a ring of small pale figures, and a dark toothed edge. In the middle are a small white pointer and two curved grips.
- **Left side:** a small slide, with ribs below it
- **Back:** a round black plug with two pins, high up behind the socket

**The cable**, from the photo of 1994

- Black rubber, type RDO, with thin yellow lines along it
- An ordinary earthed plug at one end
- A big connector at the other, in two steps, the front one wider. The [drawing on the DEFA box](https://www.finn.no/recommerce/forsale/item/453138308) shows ribs along it.
- The loose connector has **three** holes inside a round rim, and a nose on the outside. 250 V, 16 A.

**The inlet**, from [the DEFA box](https://www.finn.no/recommerce/forsale/item/453138308?ci=4)

- A black cylinder with brass pins deep inside
- A round black cap on a hinge at the side
- A bright steel bracket with a rounded end and one screw hole
- About a metre of black ribbed tube, with a slim push-in connector for the heater

### Lettering

- **Indoor Diehl:** "DIEHL" at the left and a model name at the right, both small and black, between the dial and the socket. The name looks like "timer 2", but can't be read for certain.
- **Outdoor Diehl:** a short line in black at the right of the lid's front, and something down the left side. Neither can be read.
- **Figures on the dial:** too small to read. On the AT-1, every second hour is numbered, 2 to 24.
- **DEFA box:** DEFA in red, in a slanted red frame, and "motorvarmer" in heavy black letters

### Colours

Sampled from the scans and photos, so print, light and age affect them.

| Part | Colour |
| --- | --- |
| Outdoor timer, 1994 | `#7A7F7B` body, `#7E847F` lid. The page is dark, so it was probably lighter. |
| Outdoor timer, 1987 | `#C1CFDB` lid, which is blue from the background |
| Its dial | `#323429` |
| Indoor timer, 1994 | `#DADFD9` body, `#151817` dial |
| Parts pushed for on | `#A48052`, which mixes in the dark edge. Orange by eye. |
| Cable | `#161D1F`, with yellow lines |
| Loose connector | `#706962` |

A light grey, about `#A5AAA6`, is my guess for the outdoor timer between the two photos.

## Photos and drawings

Catalogue pages open slowly: they are files of about 100 MB. The page numbers are those of the PDF.

| What | The exact one? | Good for |
| --- | --- | --- |
| [Clas Ohlson 1994–95, page 92](https://storage.googleapis.com/inderes-ir-pages-dev-assets/clasohlson/documents/Clas%20Ohlson%20katalog%201994-1995.pdf#page=92), left, under the first row | Yes, 32-677 or 32-678 | The front with the lid up, proportions, the dial. The indoor sisters are above it. |
| [Clas Ohlson 1987–88, page 110](https://storage.googleapis.com/inderes-ir-pages-dev-assets/clasohlson/documents/Clas%20Ohlson%20katalog%201987-1988.pdf#page=110), in the orange frame | Yes | At an angle: the side, the slide, the plug, both lids. The best one for the shape. |
| [Clas Ohlson 1989–90, page 119](https://storage.googleapis.com/inderes-ir-pages-dev-assets/clasohlson/documents/Clas%20Ohlson%20katalog%201989-1990.pdf#page=119) | Listed, seen only small | Date and price |
| [Clas Ohlson 1994–95, page 57](https://storage.googleapis.com/inderes-ir-pages-dev-assets/clasohlson/documents/Clas%20Ohlson%20katalog%201994-1995.pdf#page=57), right | A cable for engine heaters, maker not given | The cable, and the connector from the front |
| [DEFA box on FINN](https://www.finn.no/recommerce/forsale/item/453138308), six photos | DEFA of about 1982, heater for other cars | The inlet, the cable, the heater, the logo, and how to fit it. Sold, so look soon. |
| [Calix M5T 194A](https://res.cloudinary.com/baywa-ag-p/raw/upload/f_auto/A3062379.pdf) | The heater for this engine, sheet of 2010 | Where in the block, how it is fitted, the heating times |
| [Calix MKMS](https://calix.se/download/42/cable-kits/4096/mkms.pdf) | A newer inlet | Drawings of an inlet on a bracket and in a bumper, and of all the parts under a bonnet |
| [DEFA handbook 2009, pages 45 and 46](https://www.defa.com/content/uploads/Documentation/Downloads/Technical-information/Electrical-preheating/Norwegian/Tekninsk-H%C3%A5ndbok-Motorvarmere-2009.pdf) | The newer MiniPlug | Which way the cap may face. Don't copy its shape: I couldn't date it to 1994. |
| [Theben AT-1](https://www.onninen.fi/en/theben-kopplingsur-mekanisk-at-1-bil-varmare-16a-ip20/p/AAI942) | Another timer, sold today | Which way the figures run |
| [ABB boxes, pages 12 and 13](https://library.e.abb.com/public/850fdc6d93294f7dc1257b1a005bc154/2CMC812004B0002_A_en_Outlet_boxes_for_car_heater.pdf) | Another kind, 2004 | A fixed box, if you want one, with measured drawings |

## Decisions for the user

1. **One box or several?** I suggest a socket for damp rooms where the pipe ends, with the grey Diehl plugged into it. Keeping one fixed box is also believable: Garo and ABB made such boxes. But I have no picture of one from 1994.
2. **What does the dial say?** Now it says midnight. It could follow the clock at 22:07, or be behind it on purpose, which would tell of a power cut. If it is behind without a reason, players may read it as a clue.
3. **When is it set for?** Now three hours, 04:00 to 07:00. Two hours would be 05:00 to 07:00. Nobody should be given a time that clashes with the story.
4. **Two hours by itself, or set by hand?** The AT-1 does it by itself but can't be dated. On the Diehl, somebody has pushed eight parts.
5. **Is the car plugged in?** Now the cable hangs on its hook. If it goes to the car, it crosses the floor by the big door, and the player must be able to pass.
6. **An inlet on the car:** this changes the hatchback, so its report and pictures must follow.
7. **What should work?** For example: open the lids, turn the dial, push the parts, plug the cable into the car, hear it tick and the engine simmer.
8. **The label "ENGINE HEATER":** the real one has none. It could be a strip of tape that somebody has written on.
9. **Black cable or orange?** Black is what I can show. Orange is easier to see in the garage.

## What we don't know

- Diehl's name for the outdoor timer, what the lettering on it says, and how deep it is
- What the slide on its side does, and how it sounds
- Whether it was in Clas Ohlson's Norwegian catalogue, or sold by others in Norway
- What it looks like from the back, from the right and with the lids shut
- Whether wall boxes for engine heaters were common in Norway in 1994, and which. I found none in Norwegian sources.
- Whether the AT-1 or something like it existed in 1994
- DEFA's number for a heater for this Mazda, and which way the heater's side of the engine faces
- Where the inlet really was on a 323. No photo was found, in this search or in [the one for the car](../hatchback/README.md).
- The size of the old connector and inlet, and when DEFA's smaller MiniPlug came

I couldn't use the Internet Archive for this. Old pages by Diehl, DEFA and Theben may be there.

## Sources

The photos and manuals belong to others, so they are only linked.

- **Clas Ohlson's catalogues**, all from [its page about its history](https://about.clasohlson.com/sv/om/historia): [1986–87](https://storage.googleapis.com/inderes-ir-pages-dev-assets/clasohlson/documents/Clas%20Ohlson%20katalog%201986-1987.pdf) (text only), [1987–88](https://storage.googleapis.com/inderes-ir-pages-dev-assets/clasohlson/documents/Clas%20Ohlson%20katalog%201987-1988.pdf), [1989–90](https://storage.googleapis.com/inderes-ir-pages-dev-assets/clasohlson/documents/Clas%20Ohlson%20katalog%201989-1990.pdf) and [1994–95](https://storage.googleapis.com/inderes-ir-pages-dev-assets/clasohlson/documents/Clas%20Ohlson%20katalog%201994-1995.pdf)
- **DEFA:** [local history wiki](https://lokalhistoriewiki.no/wiki/DEFA_AS), [the old box on FINN](https://www.finn.no/recommerce/forsale/item/453138308), and [the handbook of 2009](https://www.defa.com/content/uploads/Documentation/Downloads/Technical-information/Electrical-preheating/Norwegian/Tekninsk-H%C3%A5ndbok-Motorvarmere-2009.pdf)
- **Calix:** [M5T 194A](https://res.cloudinary.com/baywa-ag-p/raw/upload/f_auto/A3062379.pdf), [MKMS](https://calix.se/download/42/cable-kits/4096/mkms.pdf), and [the bracket](https://calix.se/wp-content/uploads/2024/01/Mounting-bracket.pdf)
- **Other timers:** [Theben AT-1](https://www.onninen.fi/en/theben-kopplingsur-mekanisk-at-1-bil-varmare-16a-ip20/p/AAI942), [Grässlin V86/1](https://www.k-rauta.fi/tuote/kellokytkin-grasslin-v861-st-2h-m1-230v-mekaaninen-autolammitin/4010940015046), [ABB](https://library.e.abb.com/public/850fdc6d93294f7dc1257b1a005bc154/2CMC812004B0002_A_en_Outlet_boxes_for_car_heater.pdf), and [a forum thread about Garo](https://www.byggahus.se/forum/threads/motorvarmaruttag.102091/)
