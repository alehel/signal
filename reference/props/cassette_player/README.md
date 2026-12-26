# The cassette player in the bedroom

| | |
| --- | --- |
| **Our model** | `CassettePlayer` in [`scripts/models/cassette_player.gd`](../../../scripts/models/cassette_player.gd) |
| **In the viewer** | `cassette player`, and `cassette player, turned over` |
| **Where it is** | On the chest of drawers in the bedroom, by the books: [`scripts/bedroom.gd`](../../../scripts/bedroom.gd) |
| **What you do with it** | Nothing: it just lies there |
| **The real one** | Sony Walkman WM-EX102, with the headphones MDR-013 |
| **Its time** | 1994. The game is set on 14 October 1994. |
| **Report from** | 26 December 2026 |

A small black player for cassettes, with light headphones on a steel band. It was among Sony's simplest, but it had extra bass and a mechanism made to keep the sound steady while you walk.

It was chosen because it was cheap, is from the right year, and is well documented. That it was *popular* is likely, but no sales figures were found. The WM-EX110 and WM-EX112 are much like it, but Walkman Central dates both to 1995.

## Our model

Take these again after a change to the model:

```sh
godot --path . --windowed tools/viewer.tscn -- --report=cassette_player
```

| | |
| --- | --- |
| ![From the front](front.png) From the front | ![From behind](back.png) From behind |
| ![From the left](from-the-left.png) From the left | ![From the right](from-the-right.png) From the right |
| ![The right side](right-side.png) The right side | ![From above](above.png) From above |
| ![The lid](lid.png) The lid | ![The keys](keys.png) The keys |
| ![The controls at the top end](controls.png) The controls at the top end | ![The lower end](lower-end.png) The lower end |
| ![The headphones](headphones.png) The headphones | ![Turned over](turned-over.png) Turned over |

Left and right are as you see them with the lid towards you and the maker's name at the top.

## What it does in the game

- It lies still. No part of it can be clicked, and it makes no sound.
- The headphones are plugged in, and there is a tape in it.
- It must not cover the note by the radio, which a puzzle needs.
- The lettering is in English in every language, like on the other equipment. None of it means anything.

### Where it differs from the real one

| On the real one | On ours |
| --- | --- |
| SONY | ONKAI |
| WALKMAN | STROLLER |
| WM-EX102 | KS-20 STEREO. Not 102, which is part of a frequency on the note by the radio. |
| MEGA BASS | SUPER BASS |
| AVLS | LIMITER |

- The text on the back is made up. Only that the model number is there is known.
- The directions of the arrows on the keys are a guess: they can't be read in the photos.
- The hollows round the bass switch and the keys are simpler.
- The cord is laid out to look right, not measured.
- The headphones have no model number on the arms.
- Not made: anything that opens or moves, the inside, and the batteries.

## How the real one works

This is what there is to build puzzles from. Only what is listed above is in the game.

### Controls

| Part | What it does |
| --- | --- |
| Long key | Play |
| The two keys under it | Wind back and forward |
| Key by itself | Stop |
| MEGA BASS | ON or OFF |
| AVLS | OFF, 1 or 2: keeps the sound under about 95 or 85 dB. It weakens the extra bass, and may distort it. |
| Volume | A wheel in the top end |
| Tape selector | NORM, or CrO₂/METAL |
| OPEN | A hollow to lift the lid by |

- It can't record, and has no radio and no lamp.
- The advert says that it stops by itself at the end of the tape.
- It probably plays one side only, so that you turn the cassette for the other. Walkman Central says so of the similar WM-EX110.

### Power

- Two AA batteries (R6), or 3 V through the socket in the lower end, from an adaptor or a car cord sold separately. Plugging one in cuts out the batteries.
- Alkaline batteries last 8 hours, and ordinary ones 4.

### How it fails

- With weak batteries the tape may run with no sound.
- If you wind the cord round it, a key can stay pressed and drain the batteries.
- The manual warns against tapes over 90 minutes.
- The head has to be cleaned with alcohol.
- The speed is adjusted through a hole in the back.

### Places to hide something

On the cassette's label, in the place for the batteries, and behind the belt clip. The serial number is inside the lid.

## How the real one looks

### Measures

| What | Size |
| --- | --- |
| Width × height × depth, with what sticks out | 88 × 111.5 × 35.9 mm in the service manual, 93.9 × 111.6 × 35.9 mm in the American owner's manual |
| Width of the body | About 87 mm, and 91 with the keys (from a photo) |
| Depth of the body without the clip | About 30 mm (± 2, an estimate) |
| Weight with batteries | 185 g |
| Foam pads | About 58 mm across |
| Headphones | About 170 mm high and 120 mm wide at rest |
| Cord | About 1 m, say sellers |

The pads and the headphones are scaled from a photo of a sealed pack (± 10%).

### Parts

- **Lid:** hinged on the left, with four grooves along the hinge. Maker at the top right, a tilted oval window under it, the bass switch at the lower left, and the names at the lower right.
- **Right side:** the long play key by the lid, the two winding keys under it, and stop nearer the top.
- **Top end, from the hinge:** headphones with a green ring, AVLS, volume and tape selector.
- **Lower end:** DC IN 3V, and OPEN.
- **Back:** a belt clip that slides off, the lid for the batteries by the hinge, and the hole for the speed.
- **Headphones:** a thin steel band in two long black arms, with "MDR-013" moulded in them and a small window that shows the band. Glossy oval caps with the maker's name and a slit, and pads of foam. A cord from each cup, joined in a short tube, and an L-shaped plug of 3.5 mm with green rings.

### Which headphones came with it

It depended on where it was sold, says the service manual:

| Sold in | Headphones |
| --- | --- |
| The USA and continental Europe | MDR-013, on a band |
| The United Kingdom | MDR-E741, for the ears |
| Other export models (marked E) | MDR-E741V, for the ears |

Norway isn't named. We assume that it got the ones for continental Europe. A box with a "Fontopia" sticker shows the ones for the ears.

### Colours

The German advert lists black, red and blue, and its picture also shows a green one. Ours is black, with orange over the bass switch and dark brown-grey foam.

## What we don't know

- What it cost in Norway in 1994, and how many were sold
- Which headphones Norwegian boxes had
- The text on the back, and the arrows on the keys
- How long the cord is
- What the keys sound like
- Radiomuseum seems to date it to 1992, with a question mark. That was only seen in search results. Both manuals and the advert point to 1994.

## Sources

The photos belong to others, so they are only linked.

- [Walkman.land](https://walkman.land/sony/wm-ex102): data and photos of the exact model, such as [the front](https://img.walkman.land/sony/wm-ex102/wm-ex102_1.jpg), [the box](https://img.walkman.land/sony/wm-ex102/box/wm-ex102_box1.jpg) and [the German advert from 1994](https://img.walkman.land/sony/wm-ex102/adv/Sony%201994%20scan%20DE.jpg)
- [Owner's manual](https://www.manualslib.com/manual/712245/Sony-Walkman-Wm-Ex102.html), 1994: how to use it, and what can go wrong
- [Service manual](https://www.manualslib.com/manual/4361080/Sony-Wm-Ex102.html), February 1994: measures, parts, and the headphones for each market
- Walkman Central on the [WM-EX110](https://walkmancentral.com/products/wm-ex110) and the [WM-EX112](https://walkmancentral.com/products/wm-ex112)
- [A sealed American pack](https://www.ebay.com/p/1103934873), with the MDR-013
- The MDR-013 [on eBay](https://www.ebay.com/itm/117364414856) and [at Urban Outfitters](https://www.urbanoutfitters.com/shop/sony-mdr-013-on-ear-headphones). [Another pair sold under that name](https://www.ebay.com/itm/298321776313) folds and is all plastic, so it may be mislabelled.
- [Retrospekt](https://retrospekt.com/products/sony-walkman-wm-ex102-portable-cassette-player-1), which sells restored ones
