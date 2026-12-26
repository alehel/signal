# The terrain car

| | |
| --- | --- |
| **Our model** | `TerrainCar` in [`scripts/models/terrain_car.gd`](../../../scripts/models/terrain_car.gd) |
| **In the viewer** | `terrain car` and `terrain car, open` |
| **Where it is** | In the garage, with its nose to the big door: `build_garage()` in [`scripts/outhouse.gd`](../../../scripts/outhouse.gd) |
| **What you do with it** | Nothing yet: you can walk round it and look in. Its four doors can be opened by the code |
| **The real one** | Isuzu Trooper, first generation, the long one with three doors, with a petrol engine and registered as a van. Ours is made after one that belonged to NRK, the Norwegian broadcaster |
| **Its time** | Probably built in 1984 and registered in January 1985, so nearly ten years old on 14 October 1994 |
| **Report from** | 26 December 2026 |

How sure a number is: **published** is from the museum, Isuzu or another named source, **photo** is measured by us, and **guess** is a guess. Left and right are as seen from the driver's seat. In our model the nose is at +Z, so +X is the car's left.

A square, simple Japanese four-wheel drive with two seats and a lot of room behind them.

## Our model

Take these again after a change to the model:

```sh
godot --path . --windowed tools/viewer.tscn -- --report=terrain_car
```

| | |
| --- | --- |
| ![From the front](front.png) From the front | ![The back](back.png) The back |
| ![From its left](from-the-left.png) From its left | ![From its right](from-the-right.png) From its right |
| ![The left side](left-side.png) The left side | ![The right side](right-side.png) The right side |
| ![From behind](from-behind.png) From behind | ![From above](above.png) From above |
| ![The nose](nose.png) The nose | ![The spare wheel](spare-wheel.png) The spare wheel |
| ![A wheel](wheel.png) A front wheel | ![The dashboard](dashboard.png) The dashboard |
| ![All doors open](doors-open.png) All doors open | ![The back, open](back-open.png) The back, open |

It has about 30,000 triangles in 21 meshes. The [estate car](../estate_car/README.md) has 17,000 in 4: each door that opens has meshes of its own.

## What it does in the game

- It stands still, shut and dark. No part of it can be clicked, and it makes no sound.
- You can walk round it and look in, but not through it: `FURNITURE` in [`scripts/floor_plan.gd`](../../../scripts/floor_plan.gd).
- The tyre marks and the oil in [`scripts/models/parking_bay.gd`](../../../scripts/models/parking_bay.gd) are placed after its wheels.
- `swing(door, part)` opens `left`, `right`, `back left` or `back right`, from 0 for shut to 1 for wide open. Nothing calls it but the viewer. The doors at the back need about 0.9 m behind the car, and there is 1.3 m.
- The number on the plates, **ZH 41786**, means nothing. ZH is one of the pairs of letters for Tromsø.
- The lettering is the same in every language.

**If it is ever moved outdoors:** the station hides what stands there by going through its own children, and takes a plain node for a part of the control room. The body is merged into the land, but the doors stay on the car's node, so they would be gone once you are outside. Build it under a node that belongs to the land, as the small car is in `_park()` in [`scripts/grounds.gd`](../../../scripts/grounds.gd).

### Where it differs from the real one

- The maker, Hokura, and the model, Strider, are made up. So are the mountains on the cover of the spare wheel, where the real one has a rider on a horse.
- It is a plain car: NRK's roof rack, ski box, mast, radio equipment, tall aerial and stickers are left out.
- The paint (`#bdb5a2`) is darker than the real cream, or the lamps in the game would bleach it.
- The short aerial by the windscreen is as on other Troopers.
- The mesh behind the seats and the green plates are what we think a van like this had. See [What we don't know](#what-we-dont-know).
- Not made: the engine, the pedals, the seat belts, and windows that open.

## The real one

### NRK's car

It is [NTM 30443 at Norsk Teknisk Museum](https://digitaltmuseum.no/021027988913/bil) in Oslo. The museum says:

- It is a petrol Isuzu Trooper, "1983-modell varebil" (a van of the 1983 model), registered CE 16553 in January 1985. That it was built in 1984 is assumed.
- NRK ordered two emergency radio cars in 1984 or 1985. This one was for NRK Østlandssendingen in Oslo. The other was for the Hedmark office in Elverum, which used it daily through the 1980s and 1990s.
- The idea was one for each district office, but no more were bought.
- In the 1990s this one went back to NRK's emergency office, which later rebuilt it completely. So **what is in it now isn't what was in it in 1985.**
- It carried a base station, a mobile phone, a tape recorder, a mixer, a radio microphone receiver, a spade, a first-aid case and more. The mast had its own [tubes and earth spikes](https://digitaltmuseum.no/021027902564/ror) and [ropes](https://digitaltmuseum.no/021027902419/tau).

So the car is from the 1980s, and not from the 1990s. It still fits 1994, as an old car.

### The Trooper

[Wikipedia](https://en.wikipedia.org/wiki/Isuzu_Trooper) says that it came in September 1981, that the one with five doors followed in 1983, that the headlamps became rectangular in 1987, and that this generation was made until 1991. It was also sold as the Isuzu Bighorn, Holden Jackaroo, Chevrolet Trooper and more.

It was made short and long. The museum's length of 438 cm is that of the long one.

## How it works

From the American brochures for [1985](http://www.auto-brochures.com/makes/isuzu/Isuzu_US%20Trooper_1985.pdf) and [1987](http://www.auto-brochures.com/makes/isuzu/Isuzu_US%20Trooper_1987.pdf). Cars for Norway may have been different.

- **Driving:** five gears. A second, shorter lever is for the four-wheel drive, and a lamp shows when it is on. The hubs in front lock by themselves.
- **Wheels:** each front wheel is sprung on its own. The rear axle hangs on leaf springs.
- **Instruments:** speed and engine speed in front of the driver. There are also gauges for the oil pressure and the temperature of the water, a lamp for low fuel, and a trip meter.
- **Doors at the back:** two, hinged at the sides. The left one takes two thirds of the width and carries the spare wheel. The right one takes a third.
- **The glovebox** has a lock.

## How it looks

### Measures

| What | Real | How sure | Our model |
| --- | --- | --- | --- |
| Length | 438 cm | published (registration card) | 438 cm, 448 with the spare wheel |
| Width | 165 cm | published (registration card) | 165 cm, 195 with the mirrors |
| Height | 178 cm in 1985, 182 cm in 1987 | published (USA) | 180 cm, 190 with the aerial |
| Between the axles | 265 cm | published (USA) | 265 cm |
| Between the front wheels | 138.5 cm | photo | 138.5 cm |
| Weight | 1400 kg | published (registration card) | |
| Engine | 1949 cc, petrol | published (registration card) | not made |
| From the front bumper to the front axle | 75.5 cm | photo | 75.5 cm |
| From the rear axle to the back | 97.5 cm | photo | 97.5 cm |
| Lower edge of the windows | 115 cm up | photo | 115 cm |
| Where the grey begins | 65.5 cm up | photo | 65.5 cm |

The museum gives the height as 232 cm, but that is with the mast. The heights in the photo rows come from a straight side view of [the same car in Japan](https://commons.wikimedia.org/wiki/File:Isuzu_Bighorn_(first_generation)_(side_view)_at_14th_Ibaraki_Vintage_Car_Show.jpg). That scale gave a length of 437 cm, against 438 on the card.

### Colours

Measured in photos, so only roughly right.

| Part | Real | Our model |
| --- | --- | --- |
| Paint | cream: `#f2e7d9` in a flash, `#c3b7a7` in the museum's light | `#bdb5a2` |
| Below the ledge | grey, `#636868` | `#4b5050` |
| Bumpers | `#444746` | `#222426` |
| Seats | tan vinyl, `#8e7361` | `#7b6150` |

### Details

- **Front:** round headlamps in a black panel, with the grille between them. Amber lamps go round the corners, with a clear one below. There are two slots under the panel.
- **Sides:** a ledge runs along the side and up over the wheels. Below it the car is grey. The long window at the back is two panes, with a post between them.
- **Wheels:** cream steel, with ten round holes and six nuts.
- **Inside:** a square dashboard with a hood over the instruments, and three small dials in the middle.

## What we don't know

- How this car looked before NRK rebuilt it, or what a Norwegian one had from the factory. We found no Norwegian brochure and no owner's manual.
- Whether it had green plates. [Vans with one row of seats have them](https://en.wikipedia.org/wiki/Vehicle_registration_plates_of_Norway), and the papers call it a van. The green we use, and the size of the plate at the back, are guesses.
- Whether it had a mesh behind the seats, and what that looked like.
- What each of the three small dials shows. The brochures name the gauges, but we haven't matched them to places.
- Where the flap for the fuel is, the details underneath and most measures inside. Ours are guesses, made to look like the photos.
- How it sounds, and which fuse is for what.

## Sources

**The car itself**

- [Norsk Teknisk Museum, NTM 30443](https://digitaltmuseum.no/021027988913/bil), with [the front](https://ems.dimu.org/image/0231xxKT3hmr) and [the front from its left](https://ems.dimu.org/image/069EJYBTuoW7M). The best source.
- Sander Toonen's photos on Flickr: [the front](https://www.flickr.com/photos/sandertoonen/54016526183/) and [the back](https://www.flickr.com/photos/sandertoonen/54016527423/), the only one we found of its back.
- Two photos taken in the museum and given to us, of the front from its left and of the left side. They aren't in the project.

**Others like it**

- Isuzu's American brochures for [1985](http://www.auto-brochures.com/makes/isuzu/Isuzu_US%20Trooper_1985.pdf) (page 2: the side, page 3: numbers) and [1987](http://www.auto-brochures.com/makes/isuzu/Isuzu_US%20Trooper_1987.pdf) (page 6: the inside, page 7: from above, page 8: underneath, page 10: numbers).
- A Japanese one, the Isuzu Bighorn, on Wikimedia Commons: [the front](https://commons.wikimedia.org/wiki/File:Isuzu_Bighorn_(first_generation)_(front_three-quarter_view)_at_14th_Ibaraki_Vintage_Car_Show.jpg), [the side](https://commons.wikimedia.org/wiki/File:Isuzu_Bighorn_(first_generation)_(side_view)_at_14th_Ibaraki_Vintage_Car_Show.jpg) and [the back](https://commons.wikimedia.org/wiki/File:Isuzu_Bighorn_(first_generation)_(rear_three-quarter_view)_at_14th_Ibaraki_Vintage_Car_Show.jpg).
- [Wikipedia on the Trooper](https://en.wikipedia.org/wiki/Isuzu_Trooper), for the years and the other names.

Curbside Classic, automobile-catalog.com and rccrawler.com may have more, but wouldn't let us read them.
