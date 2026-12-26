# The small car

| | |
| --- | --- |
| **Our model** | `Hatchback` in [`scripts/models/hatchback.gd`](../../../scripts/models/hatchback.gd), and its inside, `HatchbackCabin`, in [`scripts/models/hatchback_cabin.gd`](../../../scripts/models/hatchback_cabin.gd) |
| **In the viewer** | `hatchback` |
| **Where it is** | Outside, on the gravel beside the big door of the garage, with its back to the station: `SMALL_CAR_AT` and `_park()` in [`scripts/grounds.gd`](../../../scripts/grounds.gd) |
| **What you do with it** | Nothing yet: once you are let out, you can walk up to it and look in. At the end the ground swallows it |
| **The real one** | Mazda 323 1.3 LX with three doors, from before the facelift in 1987. Mazda's code for it is BF. |
| **Its time** | 1986. The game is set on 14 October 1994. |
| **Report from** | 26 December 2026 ([the original](research.html), which also has drawings of the dashboard) |

A small red Japanese car, eight years old in the game: cheap, dependable and common in Norway. The [service van](../service_van/README.md) by the big dish and the [terrain car](../terrain_car/README.md) in the garage are others.

## Our model

Take these again after a change to the model:

```sh
godot --path . --windowed tools/viewer.tscn -- --report=hatchback
```

| | |
| --- | --- |
| ![From the front](front.png) From the front | ![The back](back.png) The back |
| ![From its left](from-the-left.png) From its left | ![From its right](from-the-right.png) From its right |
| ![The left side](left-side.png) The left side | ![The right side](right-side.png) The right side |
| ![From above](above.png) From above | ![The nose](nose.png) The nose |
| ![The dashboard](dashboard.png) The dashboard | ![The instruments](instruments.png) The instruments |
| ![The seats](seats.png) The seats | |

Left and right are as you see them from the driver's seat, here and in the code.

## What it does in the game

- It stands still. No part of it can be clicked, and it makes no sound.
- You can't walk through it: `blocks()` in [`scripts/grounds.gd`](../../../scripts/grounds.gd). Its shadow, in [`scripts/wilds.gd`](../../../scripts/wilds.gd), goes by the same numbers.
- It stands clear of the way out of the garage, where the [terrain car](../terrain_car/README.md) is.
- When the house falls into the ground, the car goes too. It tips over the edge of the pit, tail first, in one piece: `_swallow()` in [`scripts/ruin.gd`](../../../scripts/ruin.gd). So its plates and dashboard can be pictures, unlike those of the other cars.
- It is merged by itself, so that it is only drawn when it is in view.
- The ignition is off, so the needles lie flat to the left, and the clock and the warning lamps are dark.
- The lettering is in English in every language, like on the other equipment.

These numbers can be read on it. None of them means anything:

| Where | What it says |
| --- | --- |
| Number plates | ZE 48317. ZE is one of the pairs of letters for Tromsø. |
| Total distance | 148 263 km |
| Trip counter | 071 6 |

### Where it differs from the real one

- The maker, Sorano, and the model, Kite, are made up. So are the plate and the distances.
- The clock is dark. Whether the real one goes dark without the ignition isn't known.
- The dashboard is dark grey, as it looks through the windscreen of the photographed car. The brochures show blue-grey and cream.
- The far right of the dashboard is a guess, and so are the pedals and the pattern on the gear knob.
- The sticker on the plate is yellow with 95, as it should be in October 1994: the red one with 94 [ran out in August](https://olavsplates.com/norway_validation_stickers.html). What else was printed on it isn't known.
- The last figure of the trip counter isn't red.
- The paint and the lamps are darker in the code than in the photos, or the lamps in the room would bleach them.
- The front plate has no holder, and there is no socket for an engine heater: no photo of one on this car was found.
- Not made: the engine, the boot under the shelf, the underside, the levers beside the driver's seat, the ceiling lamp, and anything that opens.

## How the real one works

This is what there is to build puzzles from. Only what is listed above is in the game.

### Instruments

- Speedometer to 220 km/h. Zero points left, and 220 straight down. The car itself did 153.
- Total distance with six figures, and a trip counter with four, the last of them red. The knob at the lower left resets the trip.
- Fuel, E to F, and water temperature, C to H. There is no rev counter.
- Warning lamps: charging, oil pressure, indicators, hazard lights, handbrake or low brake fluid, main beam, rear fog lamp and rear window heater. Only the place of the first is certain.

### Controls

| Part | What it does |
| --- | --- |
| Left stalk | Twist the end for OFF, side lamps or headlamps. Up and down for the indicators. |
| Right stalk | Wipers: OFF, INT, I, II, and washer |
| Knob on the left | Rear wiper: ON, OFF, and push to wash |
| Two round buttons under it | Rear fog lamp, and rear window heater |
| Orange triangle on the right | Hazard lights |
| Clock | HOUR, MIN and RESET |
| Heater, on the left | Where the air goes, and under it how warm it is |
| Heater, on the right | Fresh air or the same again, and under it the fan: OFF, 1, 2, 3, 4 |

### Power and lamps

- It has 12 volts and a 50 Ah battery.
- It doesn't warn you if you leave the lamps on, and then the battery runs flat.
- Lift the door handle, and the keyhole lights up for 15 seconds. When the door is shut, a lamp by the ignition lock does the same. This is from the 1987 brochure.
- Norwegian cars have had to use lamps in daylight since 1988.
- The fuses in [the original report](research.html) are from an American car of 1988, so they may differ.

### Places to hide something

Glovebox with a lock, ashtray, coin tray, sun visors, door pockets, under the seats, the open tray for a radio, the tool box in the side of the boot, and under the spare wheel.

## How the real one looks

### Measures

| What | Size |
| --- | --- |
| Length × width × height | 3990 × 1645 × 1390 mm |
| Over both mirrors | 1840 mm |
| Between the axles | 2400 mm |
| Between the wheels, front and rear | 1390 and 1415 mm |
| Front bumper to front axle | 800 mm |
| Tyres and rims | 155 SR 13 on 4½J × 13 steel |
| Steering wheel | About 360 mm across |
| Instruments | 305 × 120 mm |

Most are published. The mirrors are measured on the brochure's small outline (± 20 mm), and the last two rows on a photo (± 10%). The original has many more.

### Parts

- **Front:** black grille with four gaps, and the maker's name on the car's left. Amber corners beside the lamps, and the indicators in the bumper.
- **Bumpers:** black, with a thin chrome strip.
- **Sides:** chrome round the windows, chrome door handles, and a black strip with a chrome line. The fuel flap is on the left only.
- **Back:** lamps red over amber. Model on the left, maker on the right, and the lock between them. One wiper. The exhaust is on the right.
- **Wheels:** silver steel with about 12 slots, four nuts and a black cap.
- **Seats:** small black and off-white check, with smooth black vinyl on the sides and the back.
- **Rust:** in the rear wheel arches, and at the corners of the rear bumper.

### Colours

Sampled from photos, so the light affects them.

| Part | Colour |
| --- | --- |
| Paint | `#D52F22` in even light, `#B9261D` darker |
| Bumper | `#282823` |
| Wheel | `#979793` |
| Tail lamp | `#871E20` red, `#8F431D` amber |
| Seat | `#B8B9B4` cloth on average, `#121314` vinyl |
| Door trim | `#323535` |
| Figures and needles | `#ECBA55` and `#BF8421` |

## What we don't know

- What the dashboard of the exact car looks like up close. Ours is after a GLX of 1985 and an LX of 1987.
- The order of the warning lamps, apart from the first
- The right end of the dashboard, the pedals and the underside
- Which equipment cars sold in Norway had. The photographed one was first registered there in 2000.
- Where the socket for an engine heater would be
- How it sounds

## Sources

The photos belong to others, so they are only linked, in [the original report](research.html). These are the most useful:

- [Mazda 323 brochure](https://autocatalogarchive.com/wp-content/uploads/2022/03/Mazda-323-1985-NL.pdf), Dutch, 1985: the dashboard on pages 6 and 7, and the outline and data on 18
- [Mazda 323 brochure](https://autocatalogarchive.com/wp-content/uploads/2023/06/Mazda-323-1987-NL.pdf), Dutch, 1987: an LX dashboard on page 9
- [Norwegian advert](https://www.finn.no/mobility/item/318312519) for the exact car: red, 1986, three doors
