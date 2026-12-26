# The estate car by the big dish: research

| | |
| --- | --- |
| **Our model** | `EstateCar` in [`scripts/models/estate_car.gd`](../../../scripts/models/estate_car.gd) |
| **In the viewer** | `car` |
| **Where it is** | On the gravel by the big dish: `CAR_AT` and `CAR_TURN` in [`scripts/station.gd`](../../../scripts/station.gd). What you bump into is in `blocks()` in [`scripts/grounds.gd`](../../../scripts/grounds.gd) |
| **What you do with it** | Nothing. You see it from the window, and can walk right up to it |
| **The real one** | Volvo 240 GL estate, model year 1988, with the 2.3 litre petrol engine and a manual gearbox. It is also called the 245, which is what its chassis number starts with after the maker's code |
| **Its time** | First registered in the winter of 1987–88, so nearly seven years old on 14 October 1994 |
| **Report from** | 26 December 2026. Research only: nothing has been built from it |

How sure a number is: **published** is from Volvo or another named source, **drawing** and **photo** are measured by us, and **guess** is a guess. Left and right are as seen from the driver's seat. In our model the nose is at +Z, so +X is the car's left.

## In short

- **You can touch it.** The script treats it as something far away, but it stands inside the fence you walk through on the way to the power cabinet, 5 m from where you stand to work on that.
- **Build the outside well, and only hint at the inside.** The nose, the right side and the right rear corner matter most.
- **The size is nearly right, but the proportions are not.** The wheels are 15 cm too far apart, the tail is 24 cm too short, and the front wheels sit too far back under the bonnet.
- **The sticker on the number plate should be yellow and say 95.** The red one with 94 ran out in August 1994. The hatchback in the garage has the yellow one.

## Why this one

A Volvo 240 estate was only a suggestion. It holds up:

- **It was common.** The 240 was the best-selling car in Norway in [1977 and 1978](https://bestsellingcarsblog.com/1979/01/norway-1977-1978-volvo-240-and-ford-granada-most-popular/). Over [the whole of the 1980s](https://bestsellingcarsblog.com/1990/01/norway-1980-1989-vw-golf-and-ford-sierra-dominate/) it shared second place with the Ford Sierra, at 4.3% each, behind the VW Golf at 4.9%. These numbers are for saloons and estates together, and for all of Norway.
- **One lived in the far north.** A [Norwegian advert](https://www.finn.no/435615352) shows a white 240 GL estate, model year 1988, first registered on 10 November 1987. The seller says that it spent about 15 years on Svalbard, and otherwise mostly drove on unsalted roads in the north. Its plate starts with ZN, and [ZN is Svalbard](https://snl.no/norske_bilkjennetegn). When it was there, the advert doesn't say.
- **It is well documented:** 12 good photos of that car, 75 of [another Norwegian one of the same year](https://www.finn.no/270800356), and Volvo's own drawings and measures.
- **It suits our model**, which is already a long, square estate with an upright tail.

**Why 1988:** both photographed cars are from that year, and so are two of the brochures. The shape was the same for several years around it. The big exception is the tailgate, which got a larger window for 1990 ([Volvo's news for 1990](https://www.240.se/litteratur/tp31527.pdf), page 21).

**Why GL:** that is what the lettering on the northern car says. In the [British brochure for 1988](https://www.volvoclub.org.uk/pdf/brochures/Volvo1988.pdf) (page 5) it is the middle one of DL, GL and GLT. Equipment differed from country to country, and we found no Norwegian brochure.

**Early or late 1988:** Volvo changed details in the middle of the year, from [chassis number 809 000](https://www.240.se/litteratur/tp31317.pdf) on estates (page 1 of the book). The northern car is number 773 466, so it is an early one: silver wheels and the older steering wheel. Late ones have black wheels under full plastic covers.

### What we turned down

| Car | Why not |
| --- | --- |
| Ford Sierra estate | Just as common over the decade. It is rounder, so our model would have to change more, and we didn't look for a documented northern one |
| Subaru 1800 4WD estate | Four-wheel drive makes sense up there, and it was sold in Norway: [one from 1983](https://www.finn.no/413476587). We found no numbers and nothing from the north. **The best alternative** if the story needs a car that gets through snow |
| VW Passat, Opel, Toyota and Mazda estates | Not studied closely. The Mazda would also be too like the car in the garage |
| Volvo 740 estate | Newer and dearer. A better fit for a visitor from the south |
| Volvo 240 estate of 1990 or later | Has the larger rear window, and fewer years of wear |

The weak point is that **no source we found says which estates were common in Troms or Finnmark in 1994**.

## Where it stands, and how much is worth building

Worked out from the code, not measured in the running game.

| What | How it is |
| --- | --- |
| From the window | About 93 m away. It covers about 43 × 18 pixels at 1080p with a 50° view, and about twice that in the narrow view of 25° in front of the monitor |
| What you see from there | The nose and the right side. It is turned about 23° away from pointing at you |
| On foot | It is inside the fence, so you can walk round it. `BODY` keeps the middle of you 0.3 m from its box |
| From the power cabinet | 5 m to the middle of the car. You see its right side and its back |
| From the gate to the dishes | About 15 m. You see its nose and its right side |
| Light | The moon, the sky, and the lamp on the cabinet. That lamp reaches 5.5 m and hangs 4.9 m from the middle of the car, so it only just touches the right side |
| Room for it | The gravel is an oval that reaches 4.5 × 4 m from the middle, which is plenty |
| What you bump into | A box of 1.70 × 4.60 m. The real car is 1.71 × 4.79 m without its mirrors, so the box should grow to about 1.75 × 4.85 m |

**What is worth it:**

1. **Do:** the right outline and wheel positions, separate glass, grille, lamps, tailgate, bumpers, the strip along the sides, wheels that look like wheels, mirrors, wipers, plates front and back, and lettering.
2. **Do simply:** what shows through the glass. Two front seats with head restraints, the rear seat, the steering wheel, a plain dark dashboard, and perhaps the dog guard, which makes a good shape against the sky.
3. **Skip:** readable instruments, the engine, the underside, and doors that open, unless a puzzle needs them.

The hatchback and its inside take about 1,300 lines. This one doesn't need the inside half of that. A plainer version for the view from the window may help the speed, but that should be measured first.

When the world ends, [`ruin.gd`](../../../scripts/ruin.gd) moves "the car and so on" with the ground, using a shader that shows plain colours only. A plate or a lamp drawn as a picture has to be tested there. Lettering made with `Label3D` is lit out there by `Grounds.show_outside()`, which has to be called for it.

## Our model against the real one

Our numbers are those in the script times `SIZE`, 2.5.

| What | Ours | Real | Verdict |
| --- | --- | --- | --- |
| Length over the bumpers | 4.70 m (4.85 with the plate) | 4.78–4.79 m | Close |
| Width of the body | 1.75 m | 1.71 m | 4 cm too wide |
| Height of the roof | 1.46 m | 1.46 m | Right |
| Between the axles | 2.80 m | 2.64–2.65 m | **15 cm too long** |
| Front bumper to front axle | 0.96 m | About 0.95 m | Right |
| Rear axle to rear bumper | 0.94 m | About 1.18 m | **24 cm too short** |
| Between the wheels, front and rear | 1.53 m | 1.43 and 1.36 m | Too wide |
| Wheels, across | 0.65 m | About 0.62 m | Close |
| Bottom of the side windows | 0.90 m | About 0.98 m | Too low |
| Front axle to the foot of the windscreen | 0.35 m | About 0.55 m | Too far forward |

**What fits:** a long, square body, an upright tail, black bumpers, a dark strip along the sides, and tall lamps at the rear corners.

**What is wrong or missing:**

- The nose is a small dark box between two pale ones. The real one has a wide grille in a chrome frame with a slanting bar, big square lamps, and corner lamps that go round the side.
- The rear lamps are red all over. The real ones have four fields.
- The side strip is far too low, halfway down the doors. The real one runs just under the door handles, from the front lamps to the rear ones.
- The front plate has no text, and there is no rear plate.
- The long dark rails on the roof are not on any photographed car. Those have two short black fittings at the back edge of the roof, one on each side.
- The brownish red (`#8a4d45`) is not a Volvo colour that we found. See [Colours](#colours).
- Not there: doors, handles, wipers, a tailgate, lettering, an exhaust, and anything inside.
- The windows are solid, so you can't see through them.

## How the real one works

The manual behind most of this is [the American one for 1988](https://www.libble.de/volvo-240---1988/p/403316/). The page numbers are those of the website. A Norwegian car differs in places, above all in its lamps.

### Lamps

From the front, on each side: a square headlamp, and round the corner a lamp that is clear above and amber below. At the back of the estate, from the top: red, clear, amber, red. The American and Swedish manuals give the bulbs. Which bulb sits behind which field is our reading of the colours.

| Lamp | Where | When it is on |
| --- | --- | --- |
| Headlamps, one bulb each with two beams, [60/55 W](https://240.se/litteratur/tp2661.pdf) (page 19) | Front | Switch at the second step. Pull the left stalk to change beam |
| Position and daylight running lamp, 21/5 W | Clear part of the front corner | See below |
| Indicators, 21 W | Amber, front and rear | Left stalk. If a bulb has failed, the rest [flash faster](https://www.libble.de/volvo-240---1988/p/403316/?page=0014) |
| Side indicators, 5 W | Small and amber, on the front wings behind the wheel | With the others |
| Tail and brake lamps, 21/5 W | Red | With the lamps, and the brake pedal |
| Rear fog lamps, 21 W | Red | Only [with the headlamps on](https://www.libble.de/volvo-240---1988/p/403316/?page=0019) |
| Reversing lamps, 21 W | Clear, rear | In reverse |
| Plate lamps, two of 5 W | Above the rear plate | With the lamps |

**Daylight running lamps** are the interesting part. Volvo's [Swedish manual for 1981](https://240.se/litteratur/tp2054_2.pdf) (page 9) says that they come on by themselves with the ignition, front and rear, and can't be switched off. To drive without them you take out fuse 4. A book for the [1985 diesel](https://240.se/litteratur/tp2661.pdf) (page 6) lists them as fuse 5, "certain markets". So the number depends on the car, and we have none for 1988.

**Can they be left on?** The headlamps can't: they [go out with the ignition](https://www.libble.de/volvo-240---1988/p/403316/?page=0016). The parking lamps [work without the key](https://www.libble.de/volvo-240---1988/p/403316/?page=0015), so they can run the battery flat. A chime warns you when the driver's door opens with the parking lamps on or the key in the lock.

### Warning lamps

They all light up with the ignition as a test, before the engine starts ([page 10](https://www.libble.de/volvo-240---1988/p/403316/?page=0010)).

| Lamp | Colour |
| --- | --- |
| Charging, oil pressure, handbrake, brake failure | Red |
| Failed bulb: headlamp, tail lamp or brake lamp | Yellow |
| Shift up (manual gearbox) | Yellow |
| Main beam | Blue |

If the alternator stops charging, four of them light up together: charging, handbrake, brake failure and failed bulb. That is a good red herring.

### Other controls

- **Wipers:** right stalk. Single stroke, every seven seconds or so, slow, fast, and washer ([page 17](https://www.libble.de/volvo-240---1988/p/403316/?page=0017)). The switch for the rear wiper is at the end of the stalk, with a stroke about every fifteen seconds ([page 18](https://www.libble.de/volvo-240---1988/p/403316/?page=0018)).
- **Locks:** the British GL has central locking. The photos show a keyhole in the driver's door, one in the tailgate to the right of its handle, and a lock on the glovebox.
- **Fuses:** behind a cover in front of the left front door, on the [1985 car](https://240.se/litteratur/tp2661.pdf) (page 6). The headlamps have none.

### Power and faults

- It has 12 volts. The American car had a battery of [60 Ah](https://240.se/litteratur/DMP03-0288-140.pdf).
- The engine gives 114 hp, says the advert for the northern car. The tank holds 60 litres.
- The northern car shows where these age: heavy rust under the rear window and round the plate, some along the lower edge of the tailgate, a dent in the right front wing, rusty wheels, and a worn steering wheel.
- We found no source for how it sounds.

### Material for puzzles

- The number plate, and the number and colour of the sticker
- Lamps that show a state: the ignition is on, one bulb is out, the hazard lights flash
- The parking lamps have been left on, so the battery is flat. Or a jump start: the station's power fails while a 12 V battery stands five metres from the cabinet
- The distance, the clock, and a radio with a station tuned in
- A fuse. Car fuses look different from those in the power cabinet, which could confuse more than help
- **Places to hide something:** the locked glovebox, door pockets, the coin and cassette space in the console, under the seats, the lockable box under the load floor (on [American estates](https://240.se/litteratur/DMP03-0288-140.pdf)), the fuel flap, on top of a tyre, and under a wiper

## How the real one looks

### Measures

| What | Size (mm) | From |
| --- | --- | --- |
| Length | 4780 or 4790 | Published: [Volvo brochure, 1989](https://240.se/litteratur/MSPV3803.pdf), page 34, and [manual, 1985](https://240.se/litteratur/tp2661.pdf), page 15 |
| Width without mirrors | 1710 | Published, both |
| Height | 1460 | Published, both |
| Between the axles | 2640 or 2650 | Published, 1989 and 1985. The manual gives both, for different versions |
| Between the wheels, front and rear | 1430 and 1360 | Published, both |
| Ground to the edge of the load floor | 590 | Published, brochure |
| Load opening, width × height | 1160 × 780 | Published, manual |
| Load floor, length | 1130, or 1880 with the seat folded | Published, both |
| Load space, width × height | 1350 × 830 | Published, both |
| Tyres and rims | 185 R 14 on the estate in 1985, 185/70 R 14 in 1989. Rims 5½ × 14 | Published |
| Front bumper to front axle | 950 ± 30 | Drawing |
| Rear axle to rear bumper | 1180 ± 30 | Drawing |
| Tyre, across | 620 ± 20 | Drawing |
| Underside of the body between the wheels | 250 ± 20 above the ground | Drawing |
| Front bumper, lower and upper edge | 410 and 570 ± 20 above the ground | Drawing |

Don't use the American length of [190.7 in](https://240.se/litteratur/DMP03-0288-140.pdf) (4844 mm): that car had other bumpers.

The next ones are measured on the side view of a **1989 brochure car** (page 32), scaled by its wheels. Count on ± 4%, and more near the ends. "Behind" is measured from the middle of the front axle.

| Part | Size (mm) |
| --- | --- |
| Front edge of the bonnet, height | 800 |
| Foot of the windscreen | 550 behind, 960 high |
| Top of the windscreen | 1020 behind, 1380 high |
| Bottom of the side windows, height | 980 |
| Front door | 660 to 1580 behind |
| Rear door, at the strip | 1580 to 2400 behind |
| Rearmost side window, length at the bottom | 1240 |
| Black strip along the side | 30 high, its middle 810 above the ground |
| Dark band along the bottom begins at | 420 above the ground |
| Rear lamps | 310 high, from 620 to 930 above the ground |
| Back edge of the roof | 830 behind the rear axle |
| Foot of the tailgate | 1080 behind the rear axle, so it leans forward by about 250 |
| Fuel flap | 170 × 170, its middle 440 behind the rear axle and 710 above the ground, on the right side only |

And from the front, on the northern car, scaled by its number plate. These may be 10% off:

| Part | Size (mm) |
| --- | --- |
| Grille with its frame | 665 × 235 |
| Headlamp | 330 × 210 |
| Corner lamp, on the front and round the side | 80 and 135 wide, 200 high |

### Layout

- **Front:** the grille is black with upright bars, in a chrome frame. A silver bar crosses it from the lower left to the upper right, as you look at the car, with a square badge in the middle. Each headlamp has its own small wiper. The front plate is on the bumper, and covers most of its height.
- **Bonnet:** long and nearly flat, raised in the middle, with a line along each side that runs to the lamps. In front of the windscreen are two panels of slots.
- **Windscreen:** two black wipers. Each hinges at its end nearest the car's left, and lies towards the car's right.
- **Sides:** four doors. The strip runs from the front lamp nearly to the rear one. Door handles are black, set just above the strip. The window frames are black, and so are the mirrors. The rearmost side window is long, and slants at the back.
- **Behind the front wheel:** the maker's name in small letters and the amber side lamp, just under the strip. The lamp is always nearest the door.
- **Right side only:** the fuel flap, and on the 1989 car a small black grille above the end of the strip. The northern car has something dark in the same place.
- **Back:** a rear window with rounded corners and a thin bright frame, one wiper, the plate just under the window, a black handle under the plate and the keyhole to the right of it.
- **Bumpers:** black, thick and square, and wrapped far round the corners.
- **Exhaust:** at the back on the left. The northern car also has a tow bar in the middle.
- **Mudflaps** behind the wheels.
- **On the northern car, not standard:** a dog guard of steel mesh behind the rear seat, and a radio aerial on the right front wing.

### Lettering

| Where | What it says |
| --- | --- |
| Tailgate, lower left | `VOLVO` |
| Tailgate, lower right | `240 GL` |
| Front wings | `VOLVO` |
| Heater, on the northern car and the white one | `COOL` `TEMP` `WARM`, `MIN` `FLOOR` `MAX`, and a fan knob with `0` and steps |

The names must be made up in the game, as on the other models.

### Wheels

Early cars, such as the northern one: silver steel with six long slots near the edge and a raised centre with five bolts. Its hubcaps are gone. The British brochure gives the GL "CD wheel covers". From late 1988 the rims were [black, under a full plastic cover](https://www.240.se/litteratur/tp31317.pdf) (page 23). The 1989 brochure shows a cover with about 15 thin spokes. The white car has later alloy wheels: don't copy those.

**Studded tyres:** in Nordland, Troms and Finnmark they are now allowed [from 16 October](https://www.vegvesen.no/om-oss/presse/aktuelt/2025/10/nar-skal-du-skifte-til-vinterdekk/), or earlier if the roads need it. The game is set two days before that. We didn't find the date that applied in 1994. Summer tyres are safest, and a set of winter tyres in the back would be a nice touch: the northern car has just that.

### Number plates of 1994

| What | How it was |
| --- | --- |
| Pattern | Two letters and five figures, [since 1 April 1971](https://snl.no/norske_bilkjennetegn). They follow the car for life |
| Colours | Black on white for ordinary cars. Black on [green](https://en.wikipedia.org/wiki/Vehicle_registration_plates_of_Norway) for vans |
| Size | [520 × 110 mm](https://en.wikipedia.org/wiki/Vehicle_registration_plates_of_Norway). The source gives it for today's plate. That it was the same in 1994 is our assumption |
| Surface | [Reflective from 1982](https://olavsplates.com/norway17.html), so a plate from 1987 shines back at a lamp |
| Letters | The older typeface, with uneven widths. It was [replaced in 2002](https://en.wikipedia.org/wiki/Vehicle_registration_plates_of_Norway) |
| Not there yet | The blue field with a flag and N, which came [in 2006](https://no.wikipedia.org/wiki/Norske_bilskilt). **The plates on the northern car have it, so don't copy those.** [The front plate of the white car](https://images.finncdn.no/dynamic/default/2022/8/vertical-0/27/6/270/800/356_1815576315.jpg) is the older kind |

**Letters:** in [the list from 1971](https://olavsplates.com/norway_codelist_1971.html), Tromsø, with Svalbard, has ZE ZF ZH ZJ ZK ZL ZN. Vadsø has ZP ZR ZS, and Alta has ZT ZU ZV ZX. Some were later moved to new offices: today ZF and ZJ are Finnsnes, and ZX is Hammerfest ([list](https://snl.no/norske_bilkjennetegn)). The car in the garage has ZE. **ZH, ZK and ZL** were Tromsø then and are now.

**The sticker**, from [a collector's page](https://olavsplates.com/norway_validation_stickers.html):

- It was needed on both plates from May 1993. It is 20 × 50 mm, upright, and sits between the letters and the figures.
- The first was red with 94, and valid until August 1994. The next was **yellow with 95**, sent out in May or June 1994.
- So a car in order on 14 October 1994 has the yellow one. A red one means that something hasn't been paid.
- Wikipedia gives the cycle as red, blue and yellow [in English](https://en.wikipedia.org/wiki/Vehicle_registration_plates_of_Norway), and red, yellow and blue [in Norwegian](https://no.wikipedia.org/wiki/Norske_bilskilt). The Norwegian one agrees with the collector, who lists every year.
- We saw only photos of later stickers: a field of colour with the road authority's emblem, the year, and a white field with the car's number.

The report on the hatchback says that the colour for 1994 isn't known. This answers it.

**The green alternative:** Volvo's manual has a [column of its own for a Norwegian van version](https://240.se/litteratur/tp2661.pdf) of the estate (page 15), with the same outside measures and a payload of 695 kg. As a car that belongs to the observatory, a van with green plates is quite possible. The page doesn't say how it looked inside or whether it had rear side windows, and it is from 1985.

### Inside

Only what you could make out through the glass. The best photo is [this one](https://images.finncdn.no/dynamic/1600w/item/435615352/15baca8b-d735-4454-95e5-c326f70ed055).

- **Seats:** blue ribbed velour, with lighter middles. Head restraints in front, and dark blue doors with patterned cloth.
- **Dashboard:** black and square, with a hump over the instruments. From the left: clock or rev counter, speedometer, and a dial for fuel and temperature. Next to them blank covers, a radio and two square air vents, and the glovebox with a round lock on the right.
- **Console:** a shelf, then a row of switches with the red one for the hazard lights at the right, the heater, and an open tray.
- **Steering wheel:** large and black, with a wide padded middle and the horn buttons on the spokes. [From late 1988](https://www.240.se/litteratur/tp31317.pdf) it is 375 mm across, with the whole middle as the horn (page 22).
- **Between the seats:** a tall gear lever in a rubber boot, and the handbrake.
- The radios in both cars are modern. A cassette radio from the 1980s belongs there.

### Colours

Averages of 9 × 9 pixels in photos of the northern car, on a grey day with snow, so the light matters.

| Part | Colour |
| --- | --- |
| White paint | `#DEDFDF` bonnet, `#BCBCB6` side in shade |
| Bumpers | `#1F2328` to `#2B3035` |
| Dark band at the bottom of the doors | `#2E2D2A` to `#44413E` |
| Rear lamps, unlit | `#6C161A` red, `#934611` amber |
| Front corner, amber part | `#A4551C` in light, `#964027` in shade |
| Wheel, dirty | `#65615A` |
| Seat | `#415172` |
| Dashboard | `#666468` in light, `#332E2D` in shade |

Volvo's colours for the GL [in 1989](https://240.se/litteratur/MSPV3803.pdf) (page 35): white (189), red (601), and as metallics silver, silver grey, beige, red and light blue. The chart is for a market overseas, not for Norway, and we didn't sample it, since printed colours aren't reliable.

## Photos and drawings

They belong to others, so they are only linked. Adverts disappear, so look soon. All of the northern car are the exact model: early 1988, GL.

| Picture | What it is good for |
| --- | --- |
| [Northern car, front](https://images.finncdn.no/dynamic/1600w/item/435615352/9e754f60-b62e-4929-b5fc-64795a0d5747) | Grille, lamps, wipers. The plate is too new |
| [Front left](https://images.finncdn.no/dynamic/1600w/item/435615352/604e03a7-a426-4fc9-bf83-8bd0e548118e) | The shape |
| [Left side, straight on](https://images.finncdn.no/dynamic/1600w/item/435615352/7a4dbd64-b2c2-4af3-a1e6-a6868f36609d) | **The best for the outline** |
| [Back left](https://images.finncdn.no/dynamic/1600w/item/435615352/5e0600bf-45d3-4a37-a490-5123e3188ee7) | Tailgate and rust |
| [Back](https://images.finncdn.no/dynamic/1600w/item/435615352/b68eba75-a441-4283-92e7-b516594454b5) | Lamps, window, lettering |
| [Tailgate open](https://images.finncdn.no/dynamic/1600w/item/435615352/3d40a40f-7109-4308-b348-a645d6c352af) | Load space, dog guard, exhaust, tow bar |
| [Front right](https://images.finncdn.no/dynamic/1600w/item/435615352/7fecd61e-1abb-4768-b825-b9518bad42c4) | **The side you see in the game** |
| [Right front wheel](https://images.finncdn.no/dynamic/1600w/item/435615352/8c74eba5-7fea-4e89-84dd-3f312f06543b) | Wheel, side lamp, name, wear |
| [Windscreen and bonnet](https://images.finncdn.no/dynamic/1600w/item/435615352/162775e4-c2c3-4e3c-ad2a-516dbc6f6c26) | Wipers, slots, aerial |
| [Dashboard](https://images.finncdn.no/dynamic/1600w/item/435615352/15baca8b-d735-4454-95e5-c326f70ed055), [front seats](https://images.finncdn.no/dynamic/1600w/item/435615352/d82d1b99-5a4e-4baf-bfb6-a4185a0c2ad8), [right door](https://images.finncdn.no/dynamic/1600w/item/435615352/406f2bd7-adfc-48e2-a858-3735075db8f1) | The inside. Radio and loudspeakers are newer |
| [The white 1988 GL](https://www.finn.no/270800356), 75 photos | The same year, but rebuilt. Wheels, clear lamps front and rear, painted mirrors, engine, gear lever and radio are not original. Good for [the back straight on](https://images.finncdn.no/dynamic/default/2022/8/vertical-0/27/6/270/800/356_1876454667.jpg) and [the back left corner](https://images.finncdn.no/dynamic/default/2022/8/vertical-0/27/6/270/800/356_583637931.jpg) |
| [Volvo brochure, 1989](https://240.se/litteratur/MSPV3803.pdf) | Page 32: the front, right side and back straight on. Page 34: **drawing with measures**, from the side and above. A GL, but with the larger rear window |
| [British brochure, 1988](https://www.volvoclub.org.uk/pdf/brochures/Volvo1988.pdf) | Page 5: a DL estate of the right year with its tailgate open |

## Decisions for the user

1. **Is this the car?** A Volvo 240 GL estate of 1988 with a made-up name, or the Subaru for four-wheel drive?
2. **Whose is it?** That decides the plates: white and private, or green as the observatory's own van. It could also belong to Dr. Moe or to somebody who has disappeared.
3. **Which colour?** White is the best documented and shows best in the dark, but it also draws the eye from the window. A real Volvo red is closest to the car we have.
4. **How much of it?** We suggest a good outside and a simple inside, with nothing that opens.
5. **Should anything on it work?** We suggest nothing, or one thing you can see from outside, like a parking lamp that has been left on. Any light on it will be seen from the control room, and could look like a clue.
6. **The sticker:** yellow with 95 here, like the hatchback in the garage? Or an old red one on purpose?
7. **The number:** pick one that isn't a clue, and doesn't have 1026, the code for the gate, in it.
8. **Wear:** a clean car, or rust round the tailgate like the northern one?

Changing the model also means changing the box in `blocks()`, and looking at the shadow painted under it in [`wilds.gd`](../../../scripts/wilds.gd).

## What we don't know

- Which estates were common in northern Norway in 1994, in numbers
- What Volvo sold in Norway in 1988: equipment, colours and hubcaps. We found no Norwegian brochure
- Exact fuse numbers for a Norwegian 1988 car, and how its running lamps were wired. The Swedish books are from 1981 and 1985
- Whether a socket for an engine heater was fitted, and where. It was [an accessory](https://240.se/litteratur/DMP03-0288-140.pdf) in America, and none shows in the photos of the northern car
- How the 95 sticker looked in detail
- The exact size of the plate and its letters before 2002
- How the small black grille on the right side looks on a 1988 car
- The size of the smaller rear window of 1988. Only the later one is shown straight on by Volvo
- What it looks like from above and below in a photo
- How it sounds: the starter, the doors, the chime and the engine
- The rest of the American manual: the website stopped answering after page 19, and we didn't press it

## Sources

| Source | What is there | The exact model? |
| --- | --- | --- |
| [Advert, the northern car](https://www.finn.no/435615352) | 12 photos, history, first registration | Yes, 1988 GL estate, Norwegian |
| [Advert, the white car](https://www.finn.no/270800356) | 75 photos | Yes, but rebuilt |
| [Volvo brochure MS/PV 3803, 1989](https://240.se/litteratur/MSPV3803.pdf) | Views, measures, data, colours | GL estate, about two years newer |
| [British range brochure, 1988](https://www.volvoclub.org.uk/pdf/brochures/Volvo1988.pdf) | What DL, GL and GLT had | Right year, British |
| [American brochure, 1988](https://240.se/litteratur/DMP03-0288-140.pdf) | Measures and equipment | Right year, American |
| [American manual, 1988](https://www.libble.de/volvo-240---1988/p/403316/) | Controls and warning lamps. We read pages 1 and 9 to 19 | Right year, American |
| [Volvo, late 1988 changes](https://www.240.se/litteratur/tp31317.pdf) | Wheels, steering wheel, chassis numbers | Right year, later build. Swedish |
| [Volvo, news for 1990](https://www.240.se/litteratur/tp31527.pdf) | The larger rear window | Newer. Swedish |
| [Press kit, 1990](https://www.volvoclub.org.uk/press/pdf/presskits/1990MY-PressKit.pdf) | Says that the tailgate is the only outside change that year | Newer, American |
| [Manual for the diesel, 1985](https://240.se/litteratur/tp2661.pdf) | Measures, the Norwegian van, bulbs, fuses | Older, other engine. Swedish |
| [Manual, 1981](https://240.se/litteratur/tp2054_2.pdf) | Running lamps, bulbs | Older. Swedish |
| [Norwegian sales, 1980s](https://bestsellingcarsblog.com/1990/01/norway-1980-1989-vw-golf-and-ford-sierra-dominate/) and [1977–78](https://bestsellingcarsblog.com/1979/01/norway-1977-1978-volvo-240-and-ford-granada-most-popular/) | How common it was. The full tables need an account | All 240s |
| [Plate stickers](https://olavsplates.com/norway_validation_stickers.html), [letters of 1971](https://olavsplates.com/norway_codelist_1971.html) and [plate photos](https://olavsplates.com/norway17.html) | A collector's pages | |
| [Store norske leksikon](https://snl.no/norske_bilkjennetegn), Wikipedia in [English](https://en.wikipedia.org/wiki/Vehicle_registration_plates_of_Norway) and [Norwegian](https://no.wikipedia.org/wiki/Norske_bilskilt) | Plates | |
| [Statens vegvesen, 2025](https://www.vegvesen.no/om-oss/presse/aktuelt/2025/10/nar-skal-du-skifte-til-vinterdekk/) | Studded tyres, today's dates | |
