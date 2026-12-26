# The coffee maker

| | |
| --- | --- |
| **Our model** | `CoffeeMaker` in [`scripts/models/coffee_maker.gd`](../../../scripts/models/coffee_maker.gd) |
| **In the viewer** | `coffee maker`, `coffee maker, brewing` and `coffee maker, done` |
| **Where it is** | On the cupboard at the back of the control room: [`scripts/lounge.gd`](../../../scripts/lounge.gd) |
| **What you do with it** | [`scripts/intro.gd`](../../../scripts/intro.gd): you switch it on, and it brews |
| **Its sounds** | `switch_coffee_maker_*` in [`tools/sounds/station.gd`](../../../tools/sounds/station.gd), and `coffee()` in [`scripts/live_sounds.gd`](../../../scripts/live_sounds.gd) |
| **The real one** | Technivorm Moccamaster KB 741, in brushed aluminium |
| **Its time** | From the 1970s, and still made. The game is set on 14 October 1994. |
| **Report from** | 26 December 2026 |

A Dutch filter machine for ten cups: a tower with the water on top, a flat arm that the hot water runs out through, a black filter holder, and a glass jug on a hot plate.

**Why this one:** hardly any coffee maker is as common in Norway. The importer says about 2.5 million have been sold here since 1969 ([kaffe.no](https://kaffe.no/moccamaster-suveren-posisjon-i-fire-tiar/)); another article says over 2 million ([kitchn.no](https://www.kitchn.no/kampanje/diverse/moccamaster/nordmenns-favoritt-kaffetrakter-i-50-ar/)). Norsk Folkemuseum has one that was a wedding gift in Oslo in 1998, and it has changed so little that one from 1994 should look much the same.

## Our model

Take these again after a change to the model:

```sh
godot --path . --windowed tools/viewer.tscn -- --report=coffee_maker
```

| | |
| --- | --- |
| ![From the front](front.png) From the front | ![From above](above.png) From above |
| ![From the right](from-the-right.png) From the right | ![From the left](from-the-left.png) From the left |
| ![The right side](right-side.png) The right side | ![The left side](left-side.png) The left side |
| ![The back](back.png) The back | ![The switches](switches.png) The switches |
| ![The filter](filter.png) The filter | ![Brewing](brewing.png) Brewing |
| ![Done](done.png) Done | |

## What it does in the game

| State | Lamp in the switch | What you see |
| --- | --- | --- |
| Off | Dark | A litre of water in the tank, dry coffee in the filter, an empty jug |
| Heating, 4 seconds | Lit | Nothing yet |
| Brewing, 90 seconds | Lit | Water comes out of the arm in bursts, the tank empties, and the jug fills |
| Done | Lit until you switch it off | An empty tank and a full jug |

- Click it to switch it on or off. If you switch it off halfway, it stops there, and goes on when you switch it on again.
- It bubbles while it brews, and spits towards the end. You hear it in the control room, and faintly in the hall and the entrance.
- It brews one pot. You can't fill it again, or take the jug.
- If it was on when you sat down at the computer for the game, it is done when you get up.
- It goes on when the dish has no power, as the house still does. In the blackout at the end its lamp goes dark.
- It has no part in any puzzle.

### Where it differs from the real one

- The maker, NORTRAKT, the name, Brewline, and its mark are made up.
- It takes a minute and a half instead of five or six.
- The second switch, the slide on the filter holder and the CALC lamp don't do anything.
- The seal that says APPROVED ("GODKJENT") is our own. The real seal, from Kaffetilberedningssenteret (KTS), is on the older machine at Hordamuseet. We haven't seen it on a KB 741.
- The holder goes straight from cone to cylinder, without the arched joint of the real one, and the jug has no print.
- The filter has no lid. The one at Norsk Folkemuseum is photographed without it too.

## How the real one works

This is what there is to build puzzles from. Only what is listed above is in the game. Most of it is from [the manual](https://www.seattlecoffeegear.com/cdn/shop/files/technivorm-moccamaster-user-manual.pdf) of a later American version.

1. The switch turns on the boiler in the tower. The water rises through the pipe in the tank and out through the arm, which has nine holes.
2. It brews at 196–205 °F (91–96 °C). A pot takes 4–6 minutes.
3. A float in the bottom of the tank cuts the boiler when the water is gone. The hot plate stays on until you switch it off. Switching off by itself after 100 minutes is a later addition.

| Control | What it does |
| --- | --- |
| Switch marked ON, with a red lamp | The whole machine |
| Second switch, with two symbols | How warm the hot plate is. It keeps the coffee at 175–185 °F (79–85 °C). |
| Slide on the filter holder | ○ open, for 6–10 cups; ◐ half open, for 2–5; ⊗ closed |
| Red lamp marked CALC | Probably that it is time to remove lime. A Finnish shop sells a red ["lime indicator lens"](https://www.huoltopalvelu.com/Home-appliance-spare-parts/Moccamaster/Varaosat-ja-tarvikkeet); the label is partly hidden in the museum's photo. |

### How it fails

- **The slide is closed:** the filter overflows.
- **Lime:** it has to be removed every 100 pots, or every three months.
- **Frost:** water left in it can break it.
- **The fuse on the boiler:** it blows at 260 °C (167 °C in older ones), and the thermostat works at 145 °C, according to the same shop.

### Places to write or hide something

- The tank, under its loose lid
- The filter holder, which lifts off
- Under the jug, on the hot plate
- The hollow ends of the base
- The label with the type and the maker

## How the real one looks

### Measures

| Part | Size (mm) | From |
| --- | --- | --- |
| All of it, width × depth × height | 330 × 170 × 360 | Shops today. Others say 320 × 170 × 360, and an ad for an old KB 741.64/B 325 × 170 × 355. |
| Tower, width × depth | 89 × 108 | Photo |
| Tank, width at the bottom and the top | 109 and 125 | Photo |
| Tank, depth at the bottom and the top | 138 and 158 | Photo |
| Lid of the tank, width × depth | 127 × 161 | Photo |
| Filter holder, across the top | 138 | Photo |
| Jug, across | 123 | Photo |
| Steel band of the jug, across | 95 | Photo |
| Hot plate, width × depth | 123 × 111 | Photo |
| Arm, width | 27–29 | Photo |
| Base, length without and with its ends | 294 and 326 | Photo |
| Bottom plate | 287 × 120 | Published, as a spare part |

"Photo" is scaled from those at Roastmasters, at about 0.42 mm to a pixel. Expect them to be off by a few per cent, and more for depths. The heights of the parts in our model were scaled by eye.

It holds 1.25 litres and weighs about 3 kg. Today's uses 1520 W. The boiler is 1200 W at 230 V.

### Parts

- **Base:** a bent sheet of aluminium between two hollow black ends. The switches are to the left on the front.
- **Tower:** a square tube with rounded corners. Its sides are ribbed.
- **Tank:** clear plastic, wider at the top, with marks at 1/1, 3/4 and 1/2 litre. A white pipe with a black collar stands in the middle.
- **Filter holder:** black, with a handle. It hangs in a ring on a bracket from the tower.
- **Jug:** glass, with a steel band and a black handle. A tube in the lid leads the coffee to the bottom, so that it mixes.
- **Cord:** black, out of the left end, with an earthed plug.

### Colours

By eye, from photos: bare brushed aluminium, black plastic, and a tank whose bottom has turned yellow with age. Ours are darker than the real ones, and the sheen is painted on, as nothing in the station reflects.

### Its relatives

- **KBG 741:** the filter holder stops dripping when you take the jug.
- **KBT 741:** a thermal jug. This and the KBG are from [Coffee Chronicler](https://coffeechronicler.com), which we only read in search results.
- **Type 70:** an older one in brown plastic, 1160 W. Hordamuseet has one.

## What we don't know

- **When the KB 741 came.** The maker's American site says [1976](https://us.moccamaster.com/pages/heritage), and a shop has [1974 for the KBG 741](https://www.kjokkenutstyr.net/moccamaster-sin-historie/).
- **When Moccamaster came to Norway.** 1969, 1971 and 1974 are all given.
- Exactly which versions were sold here in 1994, and what was different. The importer says that only the switches have moved, and that the automatic drip stop came that year.
- Whether offices and observatories used it. We only found homes.
- What the back and the underside look like straight on
- How long the cord is, and what it sounds like in a recording. Our sound is made from descriptions of how it works.

## Sources

The photos aren't ours, so they are only linked.

| Source | What is there | The exact model? |
| --- | --- | --- |
| [Norsk Folkemuseum, NF.2009-0238](https://digitaltmuseum.no/011023245432/kaffetrakter) ([photo](https://ems.dimu.org/image/03Uzs15mwd?dimension=1200x1200)) | From the front, with switches, marks, plug and cord; its history | The museum doesn't give a number, but it looks like it. From 1998 |
| [Roastmasters](https://www.roastmasters.com/kb741.html) | [Front](https://www.roastmasters.com/images/kb/kbfullview.jpg), [at an angle](https://www.roastmasters.com/images/kb/kbangle.jpg), [filter](https://www.roastmasters.com/images/kb/kbbasket.jpg), [tank](https://www.roastmasters.com/images/kb/kbreservoir.jpg), [jug](https://www.roastmasters.com/images/kb/kbcarafe.jpg), [base](https://www.roastmasters.com/images/kb/kblower.jpg) | Yes, later and American |
| Roastmasters | [From above](https://www.roastmasters.com/images/kb/kbg741topview.jpg), [the holes in the arm](https://www.roastmasters.com/images/kb/kbgsprayhead.jpg) | KBG 741 |
| [Manual](https://www.seattlecoffeegear.com/cdn/shop/files/technivorm-moccamaster-user-manual.pdf) | Drawing with the parts on page 6; how to use it | KB 741 AO, later and American |
| [Ad on FINN](https://www.finn.no/recommerce/forsale/item/451478305) | A used one; its size | KB 741.64/B |
| [Hordamuseet, HOM13434](https://digitaltmuseum.no/021027885042/kaffitraktar) | The KTS seal | Type 70 |
| [Finnish spare parts](https://www.huoltopalvelu.com/Home-appliance-spare-parts/Moccamaster/Varaosat-ja-tarvikkeet) | Boiler, fuses, bottom plate | Several |
| [kaffe.no](https://kaffe.no/moccamaster-suveren-posisjon-i-fire-tiar/), [kitchn.no](https://www.kitchn.no/kampanje/diverse/moccamaster/nordmenns-favoritt-kaffetrakter-i-50-ar/), [kjokkenutstyr.net](https://www.kjokkenutstyr.net/moccamaster-sin-historie/) | Its history in Norway. The first two are from sellers or paid for by them | Moccamaster |
| [Moccamaster USA](https://us.moccamaster.com/pages/heritage), [Wikipedia](https://en.wikipedia.org/wiki/Technivorm) | The history of the maker | Moccamaster |
