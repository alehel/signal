# The fuse box in the utility room

| | |
| --- | --- |
| **Our model** | `FuseBox` in [`scripts/models/fuse_box.gd`](../../../scripts/models/fuse_box.gd) |
| **In the viewer** | `fuse box` |
| **Where it is** | On the wall of the utility room, behind the garage: [`scripts/outhouse.gd`](../../../scripts/outhouse.gd). `fuse-box` in [`tools/shoot.gd`](../../../tools/shoot.gd) is a view of it. |
| **What you do with it** | You look at it. No part of it can be clicked. |
| **The real one** | No single product. A Norwegian steel cabinet, put together by an electrician, with **UZ 25 and UZ 63 porcelain fuse holders** (the Norwegian name for Diazed, sizes DII and DIII) and an **AEG B11HS1 meter** of 1968 |
| **Its time** | Late 1960s to 1970s, still in use on 14 October 1994 |
| **Report from** | 26 December 2026 |

How sure each fact is: **published** means that a maker, a museum or a shop states it. **Seller** means a private advertisement. **Measured** means scaled from a photo. **Inferred** is our conclusion, and **guess** is a guess.

Norwegians call these fuses UZ; elsewhere they are Diazed. The supply is most likely 230 V IT, which has three phases and no neutral, so both wires of a circuit are live and each has a fuse. The porcelain hides nearly all of the wiring.

## Our model

Take these again after a change to the model:

```sh
godot --path . --windowed tools/viewer.tscn -- --report=fuse_box
```

| | |
| --- | --- |
| ![From the front](front.png) From the front | ![From above](above.png) From above |
| ![From the left](from-the-left.png) From the left | ![From the right](from-the-right.png) From the right |
| ![The left side](left-side.png) The left side | ![The right side](right-side.png) The right side |
| ![The fuses](fuses.png) The fuses | ![The lower end](lower-end.png) The lower end |
| ![The blown one](blown.png) The first fuse of circuit 12 has blown | ![An empty socket](empty.png) The empty sockets of circuit 15 |
| ![The meter](meter.png) The meter | ![Its face](meter-face.png) Its face |
| ![The list](list.png) The list on the door | |

There is no picture from behind, as it hangs on a wall and has nothing there.

## What it does in the game

- It stands still, with its door open. No part of it can be clicked, it makes no sound, and the disc doesn't turn.
- Nothing in the station depends on it. When the power fails, it does so in [the cabinet at the dish](#the-puzzle-at-the-dish).
- **Each fuse has the number of its circuit** in the slot of its cover, so there are two or three with the same number. The rows are the groups on the list. `CIRCUITS` in the script has both.
- **The first fuse of circuit 12, the engine heater, has blown.** Its dot has come off (`BLOWN`), and on the list someone wrote "again!". The other one is whole.
- The rings at the bottom of the empty sockets of circuit 15 are red, for 10 A.
- There is a carton with spares: two of 10 A, one of them lying beside the carton, and one of 16 A.
- The meter stands at 48213.6 in all, and at 4374.0 over the limit. These numbers mean nothing.
- The list, the warning, the main fuses and the counters are in the language of the game.

### The circuits

| | Circuit | Fuses |
| --- | --- | --- |
| 1 | Lights indoors, fire alarm | 2 x 10 A |
| 2 | Lights outside, gate, mast | 2 x 10 A |
| 3 | Control room, sockets | 2 x 16 A |
| 4 | Desk and computer | 2 x 10 A |
| 5 | Receivers | 2 x 10 A |
| 6 | Bedroom, bathroom, archive | 2 x 10 A |
| 7 | Garage, stairs, roof | 2 x 10 A |
| 8 | Radiators, control room | 2 x 10 A |
| 9 | Radiators, other rooms | 2 x 16 A |
| 10 | Hot water | 2 x 16 A |
| 11 | Washing machine | 2 x 16 A |
| 12 | Engine heater, garage | 2 x 10 A |
| 13 | Dish 1, motors and heating | 3 x 16 A |
| 14 | Dish 2, motors and heating | 3 x 25 A |
| 15 | Not in use | two empty sockets |

The motors of the dishes use all three phases, and have three fuses each.

### The puzzle at the dish

This is about [`scripts/power.gd`](../../../scripts/power.gd) and [`scripts/models/power_cabinet.gd`](../../../scripts/models/power_cabinet.gd).

| Size | Real | At the dish (`COLORS`) | Our fuse box |
| --- | --- | --- | --- |
| 10 A | Red | Red `#A02C20`: right | Red, the same value: right |
| 16 A | Grey | Grey `#5C5A55`: right | Grey, the same value: right |
| 20 A | Blue | Blue `#2F5D9A`: right | Not used |
| 25 A | Yellow | Yellow `#C9A227`: right | Yellow, the same value: right |
| 63 A | Copper | Not used | Copper: right |

The two places agree with each other and with the real code. All four sizes also use the same cap and thread (E27, size DII), so four spares that look alike and three sockets that look alike is right. What differs:

- At the dish the whole window has the colour, with the number on it. The real colour is a dot of a few millimetres, and the number is printed on the side of the cartridge, inside the cap.
- **A real socket limits what fits.** A fuse that is too big won't go in. A smaller one will, and then blows. In the puzzle anything goes in anywhere, and the main lever drops if it is wrong.
- **A real empty socket shows a ring in the colour of its size.** That would give the answer away. Don't add rings there. The fuse box has them.

**Dish 2 has 25 A here because of the puzzle.** The loads on the cards there are 12, 9 and 17 A. If each of the three is between a pair of phases of its own, the most in one wire is about 25 A (worked out: √(12² + 17² + 12 × 17)), so a 25 A fuse just carries it. The 16 A that our list had for its motors would have been smaller than the 20 A fuse that comes after it. It also looked like an answer: there, the drives need 20 A, and 16 A is for the cooler.

### Where it differs from the real one

- **The arrangement is ours.** No photo of a Norwegian cabinet with these fuses and a meter was found.
- The list joins rooms that would often have had circuits of their own.
- The maker of the meter, CORVAL, is made up. It has no type on it.
- Its rating is 10 (60) A, not the AEG's 10(30) A, which is too small for main fuses of 63 A. It has 120 turns per kWh, not 240, and its limit is 8000 W, not 2500.
- "Overforbruk" and "Totalforbruk" are OVER LIMIT and TOTAL in English, and "Innstillet" is LIMIT, or INNSTILT.
- The dots are about 5 mm across, not 3, so that you can see their colours from the floor.
- The lettering on the porcelain, "60A 500V", isn't made, nor is the glass in front of the meter, but for its reflection.
- The covers are all of the smooth kind, and those of the main fuses have no slot.
- The main switch is a guess.

## Why this one

A fuse box isn't a product like a phone. The cabinet, the holders, the meter and the switch have different makers, and the meter belongs to the power company. So this report picks a real thing for each part.

| Part | Choice | Why |
| --- | --- | --- |
| Fuses | Diazed DII for the circuits, DIII for the main fuses | Still sold in Norway as UZ: [a 25 A one is listed as DII, 500 V, yellow](https://www.ahlsell.no/products/elektro/gr.-11---25-installasjonsmateriell/16---sikringsmateriell/sikringspatroner-og-tilbehor/d-sikring/1670576). Siemens publishes [drawings with measures](https://media.distrelec.com/Web/Downloads/_t/ds/diazed_eng_tds.pdf). |
| Holders | Separate white porcelain ones, with a ribbed or smooth cover | [Fourteen with a switch and spare fuses, from Asker](https://www.finn.no/recommerce/forsale/item/477609711), called UZ elements by the seller |
| Meter | AEG type B11HS1, 1968 | [Offered in Norway](https://www.finn.no/recommerce/forsale/item/478117511), with Norwegian print, 3 x 230 V and two rows of number wheels, as ours has |
| Cabinet | Pale grey sheet steel, on the wall, no make | No cabinet of the right age and size is documented well enough to name. See [What we don't know](#what-we-dont-know). |

### Rejected

- **Neozed (D01 and D02).** Smaller, and [from 1967](https://de.wikipedia.org/wiki/Schraubsicherung). It exists in Norway, but the old fuses offered there that we looked at are the larger kind.
- **Circuit breakers.** Possible in 1994, but not in a building that has kept its first fuse box, and there is nothing to unscrew.
- **[Black cabinets for 12 fuses](https://www.finn.no/recommerce/forsale/item/259679191)**, called 1950s by the seller, 320 × 360 × 130 mm. The best photos of a complete Norwegian cabinet with these fuses, but too old and small, and without a meter. Use them for the inside.
- **[NRK's grey cabinet from Tryvann](https://digitaltmuseum.org/021027867187/sikringsskap)**, 1990 to 1995. The museum calls it a fuse box, and it is from a radio station. **But the photos show rows of terminals for thin signal wires, and no fuses.** Good for the steel case, the door and the key only.
- **Landis & Gyr MM2600J.** [Its face](https://commons.wikimedia.org/wiki/File:Drehstromz%C3%A4hler_l%26g_hochkant.jpg) is the clearest photo we found, and it is rated 10(60) A like ours. But this one is from 1996, German, and for 230/400 V.
- **Landis & Gyr ML240.** The right age: Danes report [ones from 1987 and 1988](https://ing.dk/holdning/hvilken-elmaaler-har-du). No Norwegian one or data sheet was found.

## How the real one works

### The supply

Norway mostly has **230 V IT**: three phases with 230 V between any two, not connected to earth, and no neutral. Lamps and heaters go between two phases, and motors can use all three. [A report for the energy authority](https://publikasjoner.nve.no/eksternrapport/2019/eksternrapport2019_07.pdf) (2019, pages 12 and 13) says:

- It is the usual system. In 2012 about 18% of meters were on **TN**, the European 230/400 V system. The rest were on IT, or on the similar TT.
- TN has had strong support for 30 to 40 years, and new areas mostly get it. Old areas usually keep IT.
- The first fault to earth doesn't blow a fuse, and everything goes on working.

A lone station in the north could have had either, since its line may have been new. The old fuse box and "3 x 230 V" both point to IT. A lamp shop gives [about 130 V from each phase to earth](https://www.lunelamper.no/hva-betyr-ledning-fargene/). So both wires of a circuit can give a shock.

The print "230 V" is safe for an old meter. [One that the Oslo power company probably bought in 1911](https://digitaltmuseum.no/021027004254/strommaler) and the AEG of 1968 both have 3 x 230 V. [A smaller Norwegian one](https://www.finn.no/recommerce/forsale/item/475291941) has 220 V, so both were used.

Three main fuses of 63 A at 230 V are about 25 kW in all (inferred: √3 × 230 × 63).

### A fuse

It is in five parts, from the wall outwards:

1. **The holder**, porcelain, with a threaded metal shell. Siemens says the supply goes to the contact at the bottom, so that the shell is dead when the fuse is out.
2. **The gauge ring** at the bottom, *bunnskrue* in Norwegian, screwed in with an insulated key. Its hole lets in only a foot of the right size or smaller. Its colour is that of the fuse.
3. **The cover**, with a ring around the opening.
4. **The cartridge**, porcelain with metal ends. The thin wire is inside, in sand. The coloured dot is on the wide end.
5. **The cap**, with a window. It holds the cartridge by its wide end, and both come out together.

### The colours

| Size | Colour | Foot (mm) | Size of holder |
| --- | --- | --- | --- |
| 2 A | Pink | 6 | DII, E27 |
| 4 A | Brown | 6 | DII, E27 |
| 6 A | Green | 6 | DII, E27 |
| **10 A** | **Red** | 8 | DII, E27 |
| **16 A** | **Grey** | 10 | DII, E27 |
| **20 A** | **Blue** | 12 | DII, E27 |
| **25 A** | **Yellow** | 14 | DII, E27 |
| 35 A | Black | 16 | DIII, E33 |
| 50 A | White | 18 | DIII, E33 |
| **63 A** | **Copper** | 20 | DIII, E33 |

The colours from 10 to 63 A are from [a Norwegian lamp shop](https://www.lunelamper.no/farger-pa-skrusikringer-og-bunnplugg/), which says that the ring has the same ones. The whole list is in [German Wikipedia](https://de.wikipedia.org/wiki/Schraubsicherung), which gives the German standard and says that the colours came from postage stamps. The feet and threads are from Siemens. We saw 16, 20, 25, 35 and 50 A in [one photo](https://commons.wikimedia.org/wiki/File:DIAZED_fuses.jpg).

Two sources use other words. [DinSide](https://dinside.dagbladet.no/a/61874722) calls 16 A silver, and an electrician on [a forum](https://www.byggebolig.no/oppgraderinger-oppussing/ikke-hovedsikring-i-skapet-sporsmal-om-inntaksikring/msg883374) calls 63 A copper or gold. The lamp shop also has orange for 63 A. An older Norwegian cabinet can have [15 A instead of 16](https://byggebolig.no/el-installasjon-teknisk-installasjon/eldre-sikringsskap). We found no colour for that.

There were quick and slow ones. An old Norwegian pack says "5 SIKRINGER KVIKKE 10 A 500 V", and another "5 SIKRINGER TREGE FOR MOTORKRETSER 10 A 500 V" (slow, for motor circuits). That suits the motors of the dishes and the washing machine.

### States

| State | What you see |
| --- | --- |
| Working | The dot sits in the middle of the window |
| Blown | The wire has melted, and a second thin wire lets go of the dot. It drops into the window and leaves a hole. |
| Blown, but the dot stuck | It looks fine. [DinSide](https://dinside.dagbladet.no/a/61874722) warns of this. |
| Loose, or a bad contact | It gets hot, and the porcelain or the contacts get scorched. [A photo of a burnt one](https://www.lunelamper.no/wp-content/uploads/2019/10/IMG_20190921_120607786-1-1200x900.jpg) is linked but we haven't looked at it. |
| Overloaded | The cap is warm. It can carry a little too much [for a long time](https://www.elalliansen.no/aktuelt/derfor-er-skrusikringer-i-sikringsskapet-farlig). |
| One of the two is blown | The circuit is dead, but its other wire is still live (inferred) |

No lamp shows a blown fuse. It makes little sound: at most a click or a small bang (guess). The meter turns silently or with a faint hum (guess).

### Changing one

1. Find the number in the list on the door. The list may be out of date.
2. Turn off the main switch, if there is one, or at least what is on the circuit. Unscrewing under load [burns the contacts](https://www.lunelamper.no/farger-pa-skrusikringer-og-bunnplugg/).
3. Unscrew the cap to the left. The cartridge comes with it.
4. Pull the cartridge out, and put in one with the same colour.
5. Screw the cap in firmly.

You throw away the cartridge and keep the cap. At the dish, cap and fuse are one piece.

### The meter

The AEG has a disc that turns faster the more power is used. Its two rows of wheels don't show day and night. **Totalforbruk** is all the power used. **Overforbruk** counts only while more is used than the limit in the small window, here **2500 W**. [Store norske leksikon](https://snl.no/elektrisitetsm%C3%A5ler) describes meters with these two counters.

That was the H3 tariff. You agreed on a limit, and power above it [could cost five times as much](https://www.f-b.no/debatt/forbrukertips/penger-a-spare-bruk-strom-nar-andre-sover/o/5-59-192663). People had a dial in the kitchen, and turned off heaters when it passed a red mark. H3 dates [from the 1930s, and its successor H4 from the 1970s](https://www.ntnu.no/documents/7414984/1266492912/Presentasjon+-+Velaug+Amalie+Mook.pdf/6463db22-5c8e-4504-aee4-2c70423a15bb). H4 needs only the total. So in 1994 the upper row would be a leftover that nobody reads (inferred). This AEG has the label of a modern Aidon meter on it, which suggests that it stayed on the wall until the smart meters came (inferred).

We found nothing on day and night rates in Norway in 1994. They may have existed.

[An old meter from Landis & Gyr](https://www.finn.no/recommerce/forsale/item/480240259) says in Norwegian that it is for three phases "uten Nulleder", without a neutral.

**One turn of the disc is a fixed amount of energy.** With 240 turns per kWh, one turn in 15 seconds is 1000 W. With the 120 of ours, that would be 2000 W.

### Material for puzzles

- **Count the disc** to find how much is on. Turn off circuits, and see what each one takes.
- **Two fuses for one circuit**, and only one has blown. Or both look whole, but the dot of one is stuck.
- **Swap them:** a 10 A fuse fits a 16 A socket, never the other way.
- **The rings** at the bottom of empty sockets tell what belongs there, when the list is torn or wrong.
- **An earth fault:** the first one does nothing. A second, on another phase, blows fuses in two circuits that seem unrelated (inferred).
- **One phase gone:** a main fuse blows. What is on the other two phases works, and the rest is dead or dim (inferred).
- **Numbers:** the state of the meter, its serial number, its year, the limit, and the seal of the power company.
- **Places to hide something:** behind a cover, in an empty socket, in the box of spare fuses, or behind the list.

## How the real one looks

### Fuses

All in millimetres. From [Siemens' catalogue pages](https://media.distrelec.com/Web/Downloads/_t/ds/diazed_eng_tds.pdf) (printed pages 17 to 19). These are for modern Siemens parts, so old Norwegian ones may differ by some millimetres.

| Part | 25 A (DII, UZ 25) | 63 A (DIII, UZ 63) |
| --- | --- | --- |
| Cartridge, length × diameter | 49 × 22.5 | 49 × 28 |
| Cap, length × diameter | 42 × 33, 45.5 × 34 or 43 × 39 | 42 × 40, 45.5 × 43, 47 × 45 or 48 × 48 |
| Porcelain holder without its cover, width × height | 38.4 × 63 | 45.5 × 78 |
| Back of the holder to the front of the cap | 83 | 83 |
| Cover that hides it all (plastic), width × height | 43 × 74.7 | 51 × 90.5 |
| Moulded holder, width of one | 40 | 50 |

**A check on a Norwegian one:** in [a photo with a folding ruler](https://www.finn.no/recommerce/forsale/item/479434900?ci=2), porcelain covers for UZ 25 are about **42 × 73 mm**. Measured by eye on the screen, so ± 3 mm.

**Shape, from the photos:**

- **The cover** is a white, glazed porcelain box with rounded edges. One kind has a fine waffle pattern on the front, and slopes down at both ends. Another is smooth, with a slot at the bottom for a label.
- **The opening** is not in the middle, but nearer one end: on the smooth covers only a little, about 6 mm above the middle, away from the slot (measured from the photo with the ruler, ± 2 mm). A raised ring surrounds it, with a small bulge for the screw.
- **The cap** is round and glossy, with an edge like a doughnut, and stands well clear of the cover. Some have ribs or shallow grooves for the fingers. There are two or three tiny holes in the front, near the edge.
- **The window** is about a third of the cap across. Behind it is the silver end of the cartridge, and in its middle the dot. The dot is only about 3 mm (measured from a photo, ± 1 mm).
- **The holders stand in a row** close together, or with a few centimetres between them in the older cabinet. They are screwed to steel rails.

### Lettering on them

| Where | What it says |
| --- | --- |
| Cartridge | `16A 500V`, `25 A 500 V gL/gG`, `63/500gG`, with the mark of the maker and of a test house |
| Ring, 35 A | `35A 500V`, raised, in black |
| Main holder | `60A 500V`, raised in the porcelain, above it a type that the seller reads as Stv 50 |
| Box of five, IFÖ Electric | `5 ST.` and `10A gG / 500 V` |

The gG mark and the CE mark are later than our fuse box. Leave them out.

### The meter: AEG B11HS1

On its face, from the top:

```
EGA                       AEG
        Overforbruk
      4 3 7 4 0 , 7
Type B11HS1    Nr. 25 491 079
        Totalforbruk
      6 7 1 9 7 , 8
3×230 V    10(30) A     50 Hz
240 omdr./kWh
   (the slot with the disc)
1968      Innstillet [2500] W
```

The last digit of each row is in a red frame, after a comma. The last figure of the lower row is between two digits. Two small silver screws sit between the rows. A small arrow at each side of the slot shows which way the disc turns.

| Part | Size (mm) | From |
| --- | --- | --- |
| Whole meter, width × height | About 180 × 320 | Scaled from the photo, if it is 180 wide |
| Case without the terminal cover, height | About 260 | The same |
| Window, width × height | About 86 × 117 | The same |
| Depth | About 135 | Another make |

No measures are published for it. Others are of the same order: [120 to 190 × 310 to 370 × 100 to 140 mm](https://webshop.kluxen.de/dasd/pd/media/ad30cc38fce1aae22835bcd260c6383f/KMUR3SH6TEEKTU1KNHAKKQ26DC/868JPL0M6R1DA7645FH63K35LG/pdb_DSFerraris_Datenblatt.pdf) for disc meters in general (read in a search result), and [150 × 370 × 200 mm](https://digitaltmuseum.se/021026357565/elmatare-3fas-utan-nattledare) for an old Landis & Gyr for three phases. So allow ± 10%.

- **Case:** glossy black, a little wider at the bottom, with large rounded corners. Four round plugs surround the window.
- **Window:** deep and portrait, in the upper half and near the middle. The face is white.
- **Terminal cover:** separate, black, narrower than the case, and tapering downwards. Two slotted screws at the top.
- **Seal:** a wire and a lead seal through a screw. It isn't on this AEG, but it is on [the other Norwegian one](https://www.finn.no/recommerce/forsale/item/475291941), at the top of the terminal cover.

### The cabinet

- **Size:** ours is 700 × 950 × 160 mm. We found none of that size. Others are [320 × 360 × 130](https://www.finn.no/recommerce/forsale/item/259679191) (12 fuses), [360 × 550 × 205](https://digitaltmuseum.org/021027867187/sikringsskap) (NRK), and [415 × 762 × 200](https://byggebolig.no/elektro-belysning/bytte-gammelt-sikringskap-med-skrusikringer-til-nytt-skap-med-jordfeilautomater) (a modern one). Ours holds a meter and three rows, so the size is reasonable. The meter is 135 mm deep, and just fits behind the door.
- **Steel:** NRK's is folded sheet, with a frame around the door, rounded corners, and rows of round knock-outs for cables at the end. The door is flat, sits inside the frame, and has a small lock with a loose key that has a ring as its grip. There is a small earth bar inside.
- **In front of the fuses:** the 1950s one has a black steel plate with a round hole for each cap, and a small metal frame with a paper label below most of them. Without the plate you see porcelain on rails, and only stumps of wire.
- **A modern one from a Norwegian home**, [here](https://www.finn.no/recommerce/forsale/item/480084522), shows the usual order: cables through plastic glands at the top, meter, rows of fuses, main breaker, and the earth bar at the bottom.

### Wires

We couldn't find the rules of the time. This is what electricians and shops say:

| Wire | Colours | Source |
| --- | --- | --- |
| Three phases, old practice | Black, white, brown | [Forum, 2009](https://byggebolig.no/elektro-belysning/farger-pa-ledere-i-gammelt-it-nett) |
| Two wires to a circuit, older | Black and white | [Forum](https://byggebolig.no/elektro-belysning/fargekoding-av-el-kabler) |
| Two wires to a circuit, later | Black and blue | The same |
| Today | Brown and blue; black and grey for more phases | [Lamp shop](https://www.lunelamper.no/hva-betyr-ledning-fargene/), [Trainor](https://forum.trainor.no/t/faserekkefolge/723), which dates the marking rules to 2002 |
| 1950s house | Red and black, some covered in cloth | Forum, 2009 |
| Earth | Yellow and green, or in old ones green or yellow | [Electrician](https://www.installasjonspartner.no/inspirasjon/elektriker/fargekode-elkabler) |

For ours: **black, white and brown for the three phases, black and blue or black and white for the circuits, and yellow and green for earth.** Blue is a live phase here, not a neutral. Ours has these: black and white for a circuit, and brown for the third phase.

### Colours

Sampled from photos, so the light matters. The first two are averages of a small area. The rest are by eye, ± 15 in each channel or worse.

| Part | Colour | From |
| --- | --- | --- |
| Cabinet, door | `#C7C6C1` | NRK's, in a studio |
| Cabinet, side in the shade | `#969696` | The same |
| Porcelain, new and cool | `#DADAD6` | Holders from Asker |
| Porcelain, old and warm | `#DDD0B8` | Main holders |
| Meter, case | `#17181C` | AEG. It mirrors a blue sky, so a sample is useless. |
| Meter, face | `#E6E8E8` | AEG, corrected for the sky |

Our `#CDCEC5` for the cabinet is close to the real door. Our `#D6D1C0` for the porcelain lies between the two kinds, and the main fuses are a little warmer, `#D9CFBA`. The face of our meter is darker than the real one, `#D3D3CB`.

## Photos and drawings

We looked at all of these in a browser, unless it says otherwise. Advertisements can disappear.

| Link | What it shows | The exact thing? | Good for |
| --- | --- | --- | --- |
| [Holders from Asker](https://www.finn.no/recommerce/forsale/item/477609711) ([photo](https://images.finncdn.no/dynamic/960w/item/477609711/1143939a-5787-4a08-80c7-a2880cbd1e96)) | 12 small and 2 large holders with caps, a switch, the key for the rings, boxes | Yes, UZ | **The best one for the fuses**, from the front |
| [Covers for UZ 25](https://www.finn.no/recommerce/forsale/item/479434900?ci=2) | Four smooth ones with a ruler | Yes, UZ 25 | Measures, the ring and the screw |
| [Many parts from Steinkjer](https://www.finn.no/recommerce/forsale/item/442721226) ([photo](https://images.finncdn.no/dynamic/960w/item/442721226/fb4f9dfe-cb09-438c-9539-f7aa1c60568d)) | Covers, caps from behind, a holder without a cover | Yes | Threads, the parts taken apart |
| [Three main holders](https://www.finn.no/recommerce/forsale/item/479785611) ([photo](https://images.finncdn.no/dynamic/960w/item/479785611/8eca8360-962d-480a-9746-ece5af7007f8)) | Smooth, with caps in | 60 A; the seller says it fits 63 A | The main fuses, aged porcelain |
| [Black cabinet](https://www.finn.no/recommerce/forsale/item/259679191) and [its inside](https://www.finn.no/recommerce/forsale/item/259679191?ci=3) | With and without the front plate | An older cabinet | Holders on rails, the holes and labels |
| [NRK's cabinet, closed](https://ems.dimu.org/image/0331wxSiEofd?dimension=1200x1200) and [open](https://ems.dimu.org/image/0331wxSgorQR?dimension=1200x1200) | At an angle | Steel case only, no fuses | Door, frame, key, knock-outs |
| [AEG meter](https://www.finn.no/recommerce/forsale/item/478117511) ([photo](https://images.finncdn.no/dynamic/960w/item/478117511/0f411bf5-def3-40fc-b1b2-d29b012c0f90)) | From the front, all print readable. A second photo at an angle was only seen small. | **Yes** | The meter |
| [Sealed Norwegian meter](https://www.finn.no/recommerce/forsale/item/475291941) | One phase, 220 V, 300 turns per kWh, from Oslo; five photos, one looked at closely | Another | The seal, the terminals |
| [Meter in a clear case](https://www.finn.no/recommerce/forsale/item/481494964) | Two rows, disc, terminal cover; the seller thinks 1950s | Another | Another look with two rows |
| [Landis & Gyr MM2600J](https://commons.wikimedia.org/wiki/File:Drehstromz%C3%A4hler_l%26g_hochkant.jpg) | The face, sharp | Another, 1996 | The disc and the print |
| [Five cartridges](https://commons.wikimedia.org/wiki/File:DIAZED_fuses.jpg) | 50, 35, 25, 20 and 16 A | Yes, but modern | Shape and dots |
| [Cap and cartridge](https://commons.wikimedia.org/wiki/File:Smeltveiligheid.jpg) | Taken apart, 16 A | Yes | The cap from the side |
| [63 A dot and 35 A ring](https://www.lunelamper.no/farger-pa-skrusikringer-og-bunnplugg/) | Close up | Yes, but modern | The ring |
| [Siemens' drawings](https://media.distrelec.com/Web/Downloads/_t/ds/diazed_eng_tds.pdf) | Every part, with measures. We read the text and numbers, not the drawings. | Same system, later | Measures |

## What we don't know

- **The cabinet.** We found no photo of a Norwegian cabinet from the 1960s to the 1980s with UZ fuses *and* a meter, so the arrangement as a whole is put together from others. No maker is known.
- How old the holders from Asker, Steinkjer and Sauland are. The sellers don't say.
- The main switch. We found no old Norwegian one with a turning grip. The box from Asker has a small rocker in a cream-coloured case, with an unknown purpose. Ours is therefore a guess.
- Whether two fuses for each circuit was a rule, and since when. We have a consumer article and the logic of the supply, and no regulation.
- The rules for the colours of wires before 2002, and when earth became yellow and green
- Which order the meter, the main fuses and the switch were connected in, and who sealed what
- Measures, depth and sides of the AEG meter, and what EGA on its face means
- Whether the area had IT or TN, and which tariff an observatory would have had
- The colour of an old 15 A fuse
- What a fuse of this kind sounds like when it blows

## Sources

The most important ones. The rest are linked where they are used.

| Source | What is there | How good |
| --- | --- | --- |
| [Siemens, Diazed fuse systems](https://media.distrelec.com/Web/Downloads/_t/ds/diazed_eng_tds.pdf) | Measures, threads, sizes, which way to connect | The maker. Pages from about 2010. |
| [Lune Lamper, colours of screw-in fuses](https://www.lunelamper.no/farger-pa-skrusikringer-og-bunnplugg/) | Colours of fuses and rings in Norway | A Norwegian shop |
| [Wikipedia, Schraubsicherung](https://de.wikipedia.org/wiki/Schraubsicherung) | All colours, history, the dot | Cites the German standard |
| [Ahlsell, UZ 25 A](https://www.ahlsell.no/products/elektro/gr.-11---25-installasjonsmateriell/16---sikringsmateriell/sikringspatroner-og-tilbehor/d-sikring/1670576) | UZ is DII; yellow | Norwegian wholesaler |
| [Oslo Economics for NVE, 2019](https://publikasjoner.nve.no/eksternrapport/2019/eksternrapport2019_07.pdf) | IT, TT and TN in Norway | Official, and the best one on the supply |
| [DinSide](https://dinside.dagbladet.no/a/61874722) | Two fuses for each circuit, how to change them, the stuck dot | Consumer journalism |
| [ByggeBolig](https://byggebolig.no/elektro-belysning/farger-pa-ledere-i-gammelt-it-nett), [another thread](https://byggebolig.no/elektro-belysning/fargekoding-av-el-kabler) | Colours of old wires | A forum, partly electricians |
| [Fredriksstad Blad](https://www.f-b.no/debatt/forbrukertips/penger-a-spare-bruk-strom-nar-andre-sover/o/5-59-192663) | How the H3 tariff worked | A column in a newspaper |
| [Strømmåler, Oslo](https://digitaltmuseum.no/021027004254/strommaler) | 3 x 230 V early on | Museum |
| [Store norske leksikon](https://snl.no/elektrisitetsm%C3%A5ler) | Disc meters were the usual ones until 2019 | Encyclopedia |
