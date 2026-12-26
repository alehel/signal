# The service van

| | |
| --- | --- |
| **Our model** | `ServiceVan` in [`scripts/models/service_van.gd`](../../../scripts/models/service_van.gd), and its inside, `ServiceVanHold`, in [`scripts/models/service_van_hold.gd`](../../../scripts/models/service_van_hold.gd) |
| **In the viewer** | `van`, and `van, door open` |
| **Where it is** | On the gravel by the big dish: `VAN_AT` in [`scripts/station.gd`](../../../scripts/station.gd) |
| **What you do with it** | Slide its doors open, and take the spare fuses for the power cabinet |
| **The real one** | Toyota HiAce 4WD, long panel van with a 2.4 diesel. This generation came in 1989. |
| **Its time** | Ours has the front of 1992. The game is set on 14 October 1994. |
| **Report from** | 26 December 2026 ([the original](research.html), which also has drawings of the side and the dashboard, and says which photos show what) |

The best-selling van in Norway for 30 years. With four-wheel drive it can use a gravel road in winter. No source was found for what a Norwegian observatory drove.

## Our model

Take these again after a change to the model:

```sh
godot --path . --windowed tools/viewer.tscn -- --report=service_van
```

| | |
| --- | --- |
| ![From the front](front.png) From the front | ![The back](back.png) The back |
| ![From its left](from-the-left.png) From its left | ![From its right](from-the-right.png) From its right |
| ![The left side](left-side.png) The left side | ![The right side](right-side.png) The right side |
| ![From above](above.png) From above | ![The nose](nose.png) The nose |
| ![A door open](door-open.png) A door open | ![The spare fuses](fuses.png) The spare fuses |
| ![The left wall](hold.png) The rack on the left wall | ![The right wall](load.png) The reels and hooks on the right wall |
| ![The cab](cab.png) The cab | |

Left and right are as you see them from the driver's seat, here and in the code.

## What it does in the game

- At the start of a new game it drives away from the dish, with its lamps lit, and you can see it from the control room: [`scripts/departure.gd`](../../../scripts/departure.gd). Its wheels don't turn, as you are never close. It is gone until the dish loses its power, and then stands there again.
- You get to it when the dish has lost its power: see "The dish without power" in the [main README](../../../README.md#the-dish-without-power).
- Click a sliding door to open or shut it. Each side has one. A lamp in the ceiling is on while a door is open.
- The tray with the four spare fuses lies on the bench against the bulkhead. You can see it through the windows, but only take it through a door that is open on your side.
- You carry the tray to the cabinet, and click the empty place in it. With the tray in your hands, you can't take or put in a fuse. What you do with the fuses is in [`scripts/power.gd`](../../../scripts/power.gd).
- You can't walk through the van: `blocks()` in [`scripts/grounds.gd`](../../../scripts/grounds.gd). An open door does not get in your way.
- The sounds of the doors are `van_open` and `van_shut` in [`tools/sounds/outdoors.gd`](../../../tools/sounds/outdoors.gd).
- At the end of the game it moves with the ground, windows too: [`scripts/ruin.gd`](../../../scripts/ruin.gd).
- The lettering is the same in every language, like on the other equipment.

The number on the plates, ZE 20946, means nothing.

### Where it differs from the real one

- The maker, Morika, and the model, Hauler, are made up. So is the plate.
- There are windows in both sliding doors. The real one of 1992 had one in the right door only, but later ones had both.
- The rack is higher than the loose bars on the real ones. The ladder on it is like that of a Swedish telephone van. The tube, the beacon and the aerial are guesses.
- The fittings in the load space are after photos of other vans, see [below](#what-the-load-space-is-fitted-with). What is in them is a guess at what the dishes would need.
- The dashboard is simple: the instruments have no figures.
- Not made: the engine, the underside, the pedals, and front doors or a tailgate that open.

## How the real one works

This is what there is to build puzzles from. Only what is listed above is in the game.

| Part | What it says or does |
| --- | --- |
| Speed | 0 to 160 km/h. Small amber 1 to 4 for the gears. Six digits for the total, and a trip counter |
| Fuel and water | F to E, and H to C with red at H |
| Clock | Green-blue digits. Buttons marked H, M and :00, which sets it to the full hour |
| Fan | OFF, LO, I, II, HI |
| Heater | Sliders: inside or outside air, blue to red, and five pictures for where the air goes |
| Switches | Hazard (red), rear fog lamp, rear window, two seat heaters with HI and LO, 4WD, and a wheel to dim the lights |
| Gear knob | 1 3 5 over 2 4 R |

- **Engine:** 2.4 litre diesel with 77 hp, under the seats. The middle seat tips up.
- **Four-wheel drive:** the van of 1992 has a switch for it. Sources disagree on whether others had it on all the time. It also has a low range.
- **Fuses:** in the middle of the dashboard. Among them are 5 STOP (15 A), 10 HAZ-HORN (15 A), 11 RADIO-CIG (15 A), 12 DEFOG (15 A) and 15 WIPER (20 A).
- **Number plate:** green with black letters, for vans with one row of seats, which pay less tax.

### Ideas for puzzles

- The clock or the distance could disagree with something else, such as a logbook.
- There is room to hide something under the middle seat, or behind the plywood.
- Its battery could power something at the dish, or be flat.

## How the real one looks

### Measures

| What | Size |
| --- | --- |
| Length × width × height | 4690 × 1690 × 1980 mm |
| Between the axles | 2590 mm |
| Front of the van to the front axle | 970 mm |
| Wheel with tyre, and rim | 680 and about 420 mm across |
| Sliding door | 1290 mm wide |
| Window in the sliding door | 1160 × 530 mm, from 1260 mm above the ground |
| Rail for the door | 1300 mm long, 990 mm above the ground |
| Front bumper | 445 to 825 mm above the ground |
| Lower edge of the body | 375 mm above the ground |

The first two rows are published, for a Japanese van. The rest are measured on a photo (± 50 mm).

### Parts

- **Front:** a dark ribbed band with the maker's name in white letters, and slots below it. Square lamps, with clear and amber glass round the corner. From August 1993 it has a round emblem instead of the name.
- **Wipers:** two, both lying towards the same side.
- **Sides:** a sliding door on each, with an upright handle in a hollow. Behind it is a pressed panel, and a curved black air vent. The fuel flap is on the left.
- **Back:** one big tailgate with a wide window and one wiper. Tall lamps: red, amber and clear. There is a step in the bumper.
- **Wheels:** silver steel with six slots and six nuts. The hub of the front wheel sticks out.
- **Cab:** three seats in grey cloth with black headrests, and a wheel with two spokes set low. Right behind them is a dark grey steel bulkhead with a small window.
- **Load space:** white painted steel, a dark mat, bare plywood on the lower half of the walls, and a white box over each rear wheel.
- **Fittings:** see [below](#what-the-load-space-is-fitted-with).
- **Rust:** under the rear window, along the wheel arches, and below the doors.

### What the load space is fitted with

From photos of used fittings for the HiAce and similar vans in Norway, and of new ones for telephone and electrical work. Most are newer than 1994, and the adverts don't say how old they are.

- **Racks:** steel or aluminium, bolted along the wall and standing over the wheel box. The end plates have rows of holes, for hooks and tools, and often lean back at the top.
- **Shelves:** a raised edge in front and a rubber mat, so that nothing slides off. Some have dividers.
- **Drawers:** in blocks of three to six, with sunk handles. Some units stand right inside a sliding door, or across the van.
- **Small parts:** rows of open plastic boxes, or flat cases with a handle that click into a frame.
- **Cable:** on reels on a bar. Leads and rope hang in coils on hooks.
- **The floor:** kept clear, to walk on and for large things.
- **Colours:** bare metal, light grey, green or blue, with grey or red drawers.

In ours, a rack is on the left wall, reels and hooks are on the right wall, and a bench with drawers stands against the bulkhead, in reach of both doors.

### Colours

Sampled from photos, so the light affects them.

| Part | Colour |
| --- | --- |
| Paint | `#F2F3F5` in a hall, `#CCD2E3` in the shade |
| Bumpers and grille | `#21262F` |
| Indicators | `#BF7110` |
| Number plate | `#0C5459` to `#076C6F` |
| Dashboard | `#374555`, which is too blue |
| Seats | `#B4B6BD` in strong light |
| Plywood | `#AA8467` |
| Bulkhead | `#47566D`, which is too blue |

## What we don't know

- Which vehicles a Norwegian observatory had, and in which colour
- The measures of the European one
- How the four-wheel drive and the low range are worked on the Norwegian ones
- What the radio of the time looked like, and how the van sounds
- Whether a van like this had a beacon on the roof

## Sources

The photos belong to others, so they are only linked, in [the original report](research.html). These are the most useful:

- [Norwegian advert](https://www.finn.no/mobility/item/292165427) for a van of 1992: the front, the load space and the dashboard
- [Norwegian advert](https://www.finn.no/mobility/item/424124702) for a van of 1995: the left side, which the measures are from
- [Data](https://specs.cars-directory.net/toyota/hiace/2.8D_long_super_GL_30517.html) for a Japanese long van with four-wheel drive
- [TV 2](https://www.tv2.no/a/4179006) on how common it was in Norway
- Norwegian adverts for fittings: [blue shelves and drawers inside the sliding door](https://www.finn.no/456359333), [green racks and cases for small parts](https://www.finn.no/452177526), and [grey racks with end plates](https://www.finn.no/449408876)
- [Commercial Van Interiors](https://www.commercialvan.com/): vans for telephone work, with cable on reels and coils on hooks
- [Tekniska museet](https://digitaltmuseum.se/021026360596/personbil): a Swedish telephone van with its equipment
