# The washing machine in the bathroom

| | |
| --- | --- |
| **Our model** | `Washer` in [`scripts/models/washer.gd`](../../../scripts/models/washer.gd) |
| **In the viewer** | `washing machine` |
| **Where it is** | In the bathroom, against the left wall: [`scripts/bathroom.gd`](../../../scripts/bathroom.gd). Its fuse, 16 A, is on the list in [`scripts/models/fuse_box.gd`](../../../scripts/models/fuse_box.gd). |
| **What you do with it** | Nothing. It is only looked at. |
| **The real one** | Miele W 723 Hydromatic, a 5 kg front loader made in West Germany |
| **Its time** | New in Norway in the spring of 1988. The game is set on 14 October 1994, so it would be about six years old. |
| **Report from** | 26 December 2026 |

"p." means a page of the [English manual for the W 723](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=1). Its page numbers are the same in the scan and in print.

## Our model

A white front loader with a big round door. The first piece of its panel is the drawer for the powder, and the second has six buttons, a lamp and three dials.

Take these again after a change to the model:

```sh
godot --path . --windowed tools/viewer.tscn -- --report=washer
```

| | |
| --- | --- |
| ![From the front](front.png) From the front | ![From behind](back.png) From behind |
| ![From the left](from-the-left.png) From the left | ![From the right](from-the-right.png) From the right |
| ![The left side](left-side.png) The left side | ![The right side](right-side.png) The right side |
| ![From above](above.png) From above | ![The door](door.png) The door |
| ![The panel](panel.png) The panel | ![The buttons and the lamp](buttons.png) The buttons and the lamp |
| ![The dials](dials.png) The dials | |

## What it does in the game

- It stands still. No part of it can be clicked, and it makes no sound.
- **It has finished:** the big dial and the ring stand at Finish, all six buttons are out, the lamp is off, and the drum is empty. The spin dial is at 800. None of it is a clue.
- The door is shut.
- The words on the panel and the box of washing powder follow the language of the game, with the Norwegian in [`locale/nb.po`](../../../locale/nb.po). The names VESTRA, Perle and SNØLIN don't.
- On top are a box of washing powder, a scoop, and three coins that were found in the filter. On the wall behind it are the tap and the socket, and beside it is the pipe for the waste.

### The Norwegian panel

The real words [can't be read](#lettering) in the newspapers, so these are our own translation:

| English | Norwegian |
| --- | --- |
| Door, Water plus, Rinse hold, Short wash, With pre-wash, Gentle action | Dør, Vann pluss, Skyllestopp, Kort vask, Med forvask, Ekstra skånsom |
| PROGRAMME SELECTION | PROGRAMVALG |
| COTTONS, MINIMUM IRON, DELICATES, WOOLLENS | BOMULL, STRYKELETT, FINVASK, ULL |
| Starch, Spin, Drain, Finish, cold | Stiving, Sentrifuge, Tømming, Slutt, kald |
| PROGRAMME SEQUENCE | PROGRAMFORLØP |
| Pre-wash, Main wash, Rinses, Final spin | Forvask, Hovedvask, Skylling, Sentrifugering |
| SPIN SPEED SELECTOR | SENTRIFUGEHASTIGHET |

### Where it differs from the real one

- The maker, Vestra, and the model, Perle, are made up. The name has no number that could be taken for a spin speed or a clue.
- The spin dial goes from 1200, as in Norway in 1988, down to 600 in seven steps. The one in the English manual has eight, from 1400.
- The panel is 110 to 115 mm high, not 120, and the lid 30 mm, as the published heights say, not 37 as in the drawing.
- Two short pieces of the hinge can just be seen at the right edge of the ring. On the real one, no hinge shows when the door is shut. How it looks there isn't known.
- The Door button is dark grey, the unlit lamp dark red, the ring around the middle dial dark grey, and the other dials nearly as light as the panel. The photos are in black and white, so the colours are a guess.
- The hollow in the drawer has a thin edge under it. On the real one it is open at the bottom.
- The reflections in the ring of the door are painted on, after the photo, and don't follow you.
- The tap is our own. The hose for the waste should be ribbed, and end in a hook that turns. Ours is smooth.
- The back is a plain sheet, as nobody sees it, and there is no rating plate.
- Not made: anything that opens, turns or lights up, and what is behind the flap, the door and the drawer.

## Why this one

- **It was nearly our machine already.** Our first model was a made-up one, the Vestra VM 850, with four buttons, two dials and symbols instead of words. The W 723 has a drawer at the left of the panel, then a row of buttons with one lamp over it, then round dials, and a big round door with a wide ring ([p. 3](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=3)).
- **The whole manual survives**, 38 pages, with drawings of the drawer, the filter, the door release and the transport lock, and a page of measures ([p. 37](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=37)).
- **It was sold in Norway, also in the north.** Miele advertised it by name in March and April 1988, in [Nordlandsposten](https://www.nb.no/items/065dbdaca7cc4766da9c6f5712d24b62?page=10) in Bodø (17 March, p. 11) and [Helgeland Arbeiderblad](https://www.nb.no/items/cb02b304b3425cd58464e5dccf1a1084?page=5) (13 April, p. 6), among others. The National Library finds "Miele W 723" in [52 newspaper issues](https://www.nb.no/search?q=%22Miele%20W%20723%22&mediatype=aviser).
- **There is a photo of it.** The advertisement shows it straight from the front ([Gjengangeren, 14 March 1988, p. 7](https://www.nb.no/items/25cebeb45fd2d18e456074d46e3ec8e1?page=6), and [the machine alone](https://www.nb.no/services/image/resolver/URN:NBN:no-nb_digavis_gjengangeren_null_null_19880314_138_62_1-1_007_null/600,5100,1700,2100/900,/0/native.jpg)). It is in black and white.
- **It behaves well for puzzles.** The door is locked by electricity, and there is a hidden ring that opens it by hand in a power cut ([p. 25](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=25)).

**The year.** The advertisement calls it new, and part of a whole new series ([Gjengangeren, 14 March 1988](https://www.nb.no/items/25cebeb45fd2d18e456074d46e3ec8e1?page=6)). A shop still called it new on [13 October 1988](https://www.nb.no/items/0353f71f9ae9aa45c2c51879144ceba0?page=25). So it came to Norway in 1988, or shortly before. The last issue the library finds before October 1994 is from March 1989. That search only finds the exact words, so it doesn't show when the sale ended. The English manual is probably later: the back page has the print code "3390" ([p. 38](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=38)), which I read as week 33 of 1990. That is a guess.

**The price.** 8,470 kroner at a shop in August 1988, with 1200 rpm ([Østlandets Blad, 9 August 1988, p. 24](https://www.nb.no/items/853a1132e8db8fba1b7515136de62b19?page=23)). That was dear: in the same list, an Elto 512 cost 2,870 and an AEG 539 4,990.

**Mind the version.** The Norwegian machine of 1988 had 1200 rpm. The manual used in this report is for Britain, Ireland and Australia, and says 1400. The buttons, lamp, dials, door and flap are laid out the same in the advertisement and the manual. The figures around the dials can't be read in the newspaper.

### Against the best of the others

The two rivals are from the same newspapers.

| | Miele W 723 | AEG Lavamat 539 | Bosch V 623 |
| --- | --- | --- | --- |
| Sold in Norway | Yes, from 1988 | Yes, [1988](https://www.nb.no/items/853a1132e8db8fba1b7515136de62b19?page=23) to [1991](https://www.nb.no/items/d2968f0db6c418d059529b63080a582d?page=4) at least | Yes, [1988](https://www.nb.no/items/0353f71f9ae9aa45c2c51879144ceba0?page=25) |
| Price | 8,470 kr | 4,990 kr, both years | 5,490 kr |
| Photos | A [large one from the front](https://www.nb.no/services/image/resolver/URN:NBN:no-nb_digavis_gjengangeren_null_null_19880314_138_62_1-1_007_null/600,5100,1700,2100/900,/0/native.jpg), and a [sharper one of the panel](https://www.nb.no/services/image/resolver/URN:NBN:no-nb_digavis_hadeland_null_null_19881013_71_198_1-1_026_null/260,3270,780,190/1560,/0/native.jpg). Black and white. | A [small one](https://www.nb.no/items/d2968f0db6c418d059529b63080a582d?page=4) and a [line drawing](https://www.nb.no/items/b181e2cf54fbc4eda7d68b675cc63870?page=11) | A small drawing |
| Manual | All 38 pages | None I could open | None found |
| Drawer | Left | Right | Left |
| Buttons | Six | A few, to the right of the dials. One is ½ load. | A row, too small to count |
| Lamp | One, over the buttons | Not seen | Not seen |
| Dials | Three, at the right | Two, at the left | Two, at the right |
| Spin | 1200 rpm | 850 rpm | Not given |

**The W 723 stays.** It is the only one with all four: proof of sale, a date, a good photo and a manual. The AEG was nearer to our first model in some ways: 850 rpm, a ½ button and a heat dial without steps. It was also cheaper, and so more likely in a staff bathroom. But its panel is the other way round, and without a manual there is little to build from.

### What I turned down

| Machine | Why not |
| --- | --- |
| [Zanussi W802](https://www.manualslib.com/manual/661039/Zanussi-W802.html?page=5) | 850 rpm, and a chart of programmes on the drawer handle. But it also dries, and its manual names an EU directive from 1989, so it is newer than 1988. |
| [Zanussi FC800](https://www.manualslib.com/manual/3346006/Zanussi-Fc800.html?page=12) | Dial, buttons and pilot lamp as on our first model. But it has an outer door over the drum door, and no date. |
| [Miele W 765](https://www.manualslib.com/manual/353774/Miele-W-765-Washing-Machine.html?page=4) | A 49-page manual, but for North America, in °F. From a range that [came in 1982](https://automaticwasher.org/threads/miele-top-electronic-w716.82069). |
| Miele W 716 | The only close sister with a usable [photo from the front](https://cdn.automaticwasher.org/attachments/250/250920-74ff983055f78aadb73c0391175ba817.jpg?hash=kYBT0qdDlx). No full manual found. Used below for its looks. |
| [AEG Lavamat Bella Deluxe](https://automaticwasher.org/threads/my-newly-restored-1989-aeg-lavamat-bella-deluxe-washer.87942) | From 1989, 850 rpm, with many photos. But the one shown is Danish, the photos are tiny without an account, and its drawer is at the right. |
| [Asea Cylinda 12000](https://automaticwasher.org/threads/asea-cylinda-12000.35428/) | From 1988, but it has an outer door over the round one, and no proof of sale in Norway |
| Electrolux, Elto and Philips | Sold here too ([price list from 1988](https://www.nb.no/items/853a1132e8db8fba1b7515136de62b19?page=23)), but I found no manual from the time that could be opened. The old front loaders on finn.no were newer, or gone. |

Nothing here clashes with the story. Our fuse of 16 A fits the [German version](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=32), and the drain hose hooked into a standpipe is one of the four ways [the manual allows](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=36). It also warns of [coins, screws and nails](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=5) in the filter.

## How the real one works

This is what there is to build puzzles from. None of it works in our model. It follows the English manual, so spin speeds above 1200 rpm may not fit the Norwegian machine.

### Buttons

From left to right, with the English lettering ([p. 3](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=3), [p. 13](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=13)). They stay in when pressed. Pressing Door lets all the others out.

| Button | What it does |
| --- | --- |
| Door | Opens the door. It is darker than the others, in the drawing and in the [photo](https://www.nb.no/services/image/resolver/URN:NBN:no-nb_digavis_hadeland_null_null_19881013_71_198_1-1_026_null/260,3270,780,190/1560,/0/native.jpg). |
| Water plus | More water: for the wash and the rinses with cottons, and for the wash with minimum iron |
| Rinse hold | Stops with the washing lying in the last rinse water, and doesn't spin |
| Short wash | Shorter, for cottons and minimum iron |
| With pre-wash | Adds a pre-wash. Not for woollens. |
| Gentle action | Halves the movement of the drum. Not for woollens. |

There is no button for on and off, and none for half a load. The big dial turns it on.

### The big dial: PROGRAMME SELECTION

It turns both ways ([p. 12](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=12)). Clockwise from the top, as read from the small print in the [drawing](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=3):

| Group | Positions | Most washing | Spin, at most |
| --- | --- | --- | --- |
| Finish | (at the top) | | |
| COTTONS | 95, 80, 70, 60, 50, 40, 30 | 5 kg | 1400 rpm |
| MINIMUM IRON | 60, 50, 40, 30 | 2 kg | 800 rpm |
| DELICATES | 60, 40, 30, cold | 1 kg, or curtains up to a third of the drum | 800 rpm |
| WOOLLENS | 40, 30, cold | 1 kg | 900 rpm |
| Starch | | 5 kg | 1400 rpm |
| Spin | | | 1400 rpm |
| Drain | | | |
| 0 | | | |

The scan is small, so the figures 80 and 70 and the temperatures of Delicates may be misread. The loads are from [p. 14](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=14), and the speeds from [p. 16](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=16) and [p. 17](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=17). The table on page 14 lists only some of the temperatures, and mentions a "Delicates button" that isn't on the panel.

- **0** pauses. The machine remembers how far it had come, and goes on when you turn back to the programme.
- **Finish** ends or cancels. You must turn to Finish before you choose another programme.
- Turning from one programme straight to another during a wash can ruin it.

### The ring: PROGRAMME SEQUENCE

It creeps round by itself, and shows how far the wash has come ([p. 12](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=12)). Clockwise from the top: **Finish, Pre-wash, Main wash, Rinses, Rinse hold, Final spin**. The drawing calls it "Programme selector", and the text "Programme sequence indicator". Page 7 also says to start normal washing "at Main wash". Whether you can turn it by hand is therefore unclear.

### The small dial: SPIN SPEED SELECTOR

1400, 1200, 1100, 1000, 900, 800, 700, and a lowest one that looks like 600 or 400 in the scan. It turns both ways. One collector gives the W 723 as [1300 rpm, in steps of 100](https://automaticwasher.org/threads/miele-top-electronic-w716.82069), and the Norwegian one of 1988 had [1200 rpm](https://www.nb.no/items/853a1132e8db8fba1b7515136de62b19?page=23). So versions differed. Ours stops at 1200.

### The lamp

One lamp, "In operation" ([p. 12](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=12)). Its colour isn't given.

| Lamp | Meaning |
| --- | --- |
| Lit | A programme is running |
| Off | It is finished, or it is standing at Rinse hold with the drum full of water |

So a dark lamp doesn't prove that the drum is empty.

### What happens in a wash

| Stage | Cottons | Minimum iron | Delicates | Woollens |
| --- | --- | --- | --- | --- |
| Pre-wash | If chosen | If chosen | If chosen | No |
| Main wash | Yes | Yes | Yes | Yes. The drum stands still while it heats. |
| Cooled before draining | Topped up with water | Topped up, then cooled in steps | Cooled in steps | No |
| Rinses | 4, with spins between | 3 | 3 | 3 |
| Last spin | Rises in steps to 800, then up to 1400 | Rises in steps to 800 | Rises in steps to 800 | Up to 900 |
| Shaken loose at the end | Yes | Yes | Yes | No |

From [p. 16](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=16) and [p. 17](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=17). A main wash takes about 15 litres of water, or 25 for delicates and woollens ([p. 9](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=9)). A whole wash at 95 °C takes 75 litres and 2.0 kWh ([p. 37](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=37)). No length is given for it. A collector quotes the same water and power for a sister, the W 698, with [1 hour 59 minutes](https://automaticwasher.org/threads/miele-hydromatic-w698.27446/latest).

### The door and its lock

- **To open it**, press Door. The lock only lets go if the machine has power and is switched on, the water is pumped out, and the drum stands still ([p. 8](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=8)).
- **To close it**, push it firmly. If it isn't shut properly, no water comes in ([p. 23](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=23)).
- **In a power cut** ([p. 25](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=25)): turn the big dial to Finish. Open the flap at the bottom left with the plastic tool that came with it, or the handle of a spoon. Drain the water. Then pull down the **ring** at the upper right behind the flap, and the door opens.
- **The rating plate** is on the inside of the door, above the glass ([p. 28](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=28)). You can only read it with the door open.

### The drawer

Three compartments ([p. 9](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=9)), marked with a washtub and a sign:

| Sign | Where | For |
| --- | --- | --- |
| I | Back left | Pre-wash, and starch |
| II, wider | Back right | Main wash |
| A flower | Front left, under a flap, with a MAX mark | Fabric conditioner, taken in the last rinse |

- Beside the flower is a small dial for how hard the water is. The strip across the drawer has three round windows.
- A little water always stays behind in the flower compartment. A lot of water there means its siphon is blocked ([p. 11](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=11)).
- Pull the drawer out until it stops, press the **red knob**, and it comes all the way out ([p. 19](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=19)). That leaves a deep, hidden hole.
- **A child lock:** move a screw on the underside, and the drawer only opens when you push up a catch in its grip ([p. 27](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=27)).

### Other hidden things

- **A tiny switch under the edge of the panel**, marked +. Push it with a narrow screwdriver, and cottons are rinsed in more water ([p. 27](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=27)).
- **The filter** ([p. 20](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=20), [p. 21](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=21)): behind the flap, a short hose with a plug hangs at the right. Put a dish of at least 1.5 litres under it, and pull the plug. Fold down a small flap, turn the round lid anticlockwise, and pull out the filter. Behind it is the wing of the pump, which must turn freely. This is where coins, screws and keys end up.
- **The folds of the door seal** ([p. 18](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=18)): the manual tells you to feel in them for buttons and the like.
- **The transport lock** ([p. 30](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=30)): two bars and a plate at the back that hold the drum. You keep them, and close the holes with plastic caps.

### Hoses and power

| | |
| --- | --- |
| Water in | One hose, cold water only, 1.5 m long, 3/8" with a 3/4" nut. A filter at each end ([p. 22](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=22), [p. 34](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=34)). |
| Water pressure | 1 to 10 bar. The tap must give 5 litres in 15 seconds. |
| Water out | Ribbed hose, 1.5 m, 30 mm thick, with a hook at the end that turns ([p. 36](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=36)). Into a sink, a standpipe, a drain pipe or a drain in the floor. |
| How high it pumps | 1.0 m. Ours goes up to about 0.72 m, so it is right. |
| Cable | 2 m, in the British version ([p. 32](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=32)) |
| Power | 3.2 kW at 240 V in Britain, 2.7 kW at 220 V in Ireland ([p. 37](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=37)). The German one is for 220 V and 16 A. |

If the power goes, everything stops, and the door stays locked. The manual doesn't say if the wash goes on when the power comes back.

### Sounds

I found no recording of a W 723, and the manual doesn't describe its sounds. This is put together from owners of other Mieles of the time, and from what the manual says happens. Treat it as a guide.

| Phase | What there is to hear | From |
| --- | --- | --- |
| Pressing a button, turning the dial | Clicks | Guess |
| Filling | Hiss of the valve, water running through the drawer | Guess |
| Washing | The drum turns one way, stops, and turns back. On the W 698: [6 s at 55 rpm, 6 s at 40 rpm, 3 s still](https://automaticwasher.org/threads/miele-hydromatic-w698.27446/latest), then the other way. With gentle action, 6 s moving and 9 s still. | Collector, sister |
| Washing, the motor | A slight [whirring or whine](https://automaticwasher.org/threads/tale-of-two-mieles-revisited.16298) with a brush motor. Nearly silent, with a hum, with the older kind. The W 723 has a new, more finely controlled motor, says the [advertisement](https://www.nb.no/items/25cebeb45fd2d18e456074d46e3ec8e1?page=6), but not which kind. | Owners, other models |
| All the time | The timer: [ticking like a clock, with a clunk as it steps on](https://automaticwasher.org/threads/miele-mechanical-timer-not-advancing.84667/) | Owners, W 1070. The W 723 is partly electronic, so it may be quieter. |
| Heating wool | Almost nothing, as the drum stands still | Follows from [p. 17](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=17) |
| Draining | Hum of the pump, water in the pipe, a rattle or gurgle as it sucks air | Guess |
| Before a spin | A few faster turns to spread the washing | [An owner](https://automaticwasher.org/threads/miele-mechanical-timer-not-advancing.84667/), W 1070 |
| Spinning | The motor rises in steps. At full speed a brush motor is [like a jet](https://automaticwasher.org/threads/tale-of-two-mieles-revisited.16298). | Owners, other models |
| Finished | It stops, and the lamp goes out. No buzzer is mentioned. | [p. 12](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=12) |

### Faults

What the owner can put right, from [p. 23](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=23) to [p. 26](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=26):

| What you see | Why |
| --- | --- |
| No water comes in | The plug is out, the door isn't quite shut, or the tap is closed |
| It fills slowly, or powder is left in the drawer | A blocked filter in the hose or the valve |
| The water stays in | A kink in the drain hose, or a blocked filter or pump |
| It doesn't spin properly | The washing lies in a lump, so it cuts out the fast spin |
| It walks or shakes | A foot is out of line, or the floor is springy |
| Foam in the last rinse | Soft water, or too much powder |
| Brown spots on the washing | Manganese in the water |
| It may crack or burst | Frost. It must not stand in a room that can freeze ([p. 5](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=5)). |

Older machines get other faults too. All of these are from owners of sisters:

- The [timer races through the whole programme](https://automaticwasher.org/threads/miele-sensor-electronic-w784.89914) without washing (W 784, put right with a new timer). A stuck pressure switch was also suspected.
- The [timer ticks, but doesn't step on](https://automaticwasher.org/threads/miele-mechanical-timer-not-advancing.84667/) (W 1070).
- [Worn bearings](https://automaticwasher.org/threads/miele-hydromatic-w698.27446/latest) in the drum, which roar in the spin.
- [Worn brushes](https://automaticwasher.org/threads/tale-of-two-mieles-revisited.16298) in the motor, on models that have them.

### For puzzles

- **What stage was it at when the power went?** The ring stays where it was, and the drum may be full.
- **The locked door:** something is seen through the glass. You need either power and an empty drum, or a spoon, a dish and the ring behind the flap. It is a chain of steps that the real manual has.
- **A dark lamp with water behind the glass:** Rinse hold is pressed in. Let the button out, and it spins. Or turn to Drain.
- **The state of the panel:** six buttons in or out, 22 or so positions on the big dial, six on the ring, and eight on the small dial
- **Washing labels:** a garment's tub, figure and bar tell which programme and temperature belong to it. The new signs with a bar came in 1986 ([p. 7](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=7)).
- **Places to hide something:** the filter, the folds of the seal, the hole behind the drawer, the compartment under the flap with the flower, the inside of the door, and the holes for the transport lock
- **Codes:** the type and serial number on the plate inside the door
- **The strongest one** may be the power cut: the door is locked when the station has no power, and the ring behind the flap is the way in. As the game gives no hints, you must be able to find the ring by looking, or in a manual that lies somewhere.
- **Mind the room:** an open door needs about 32 cm of floor in front of the machine. If the filter can be opened, the coins from it could lie there instead of on top.

## How the real one looks

### Measures

"Published" is from [p. 37](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=37). "Drawing" is scaled from the line drawing on [p. 3](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=3) with the width of 595 mm as the ruler, and may be about 5% off, or 10% for the small parts. The drawing is not a technical one, but the [photo](https://www.nb.no/services/image/resolver/URN:NBN:no-nb_digavis_gjengangeren_null_null_19880314_138_62_1-1_007_null/600,5100,1700,2100/900,/0/native.jpg) agrees with it. Measured the same way, it gives about 366 for the ring of the door, 457 from the lower edge to the middle of the door, and 143 × 102 for the flap.

| Part | Size (mm) | From |
| --- | --- | --- |
| Height | 850, and the feet give +10 or -5 | Published |
| Height without the lid | 820 | Published |
| Width | 595 | Published |
| Depth | 600 | Published |
| Depth with the door open | 920 | Published |
| Weight | About 99 kg | Published |
| Depth without the lid, for building in | 570 | Published drawing, [p. 31](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=31) |
| Lid, height at the front | 37 | Drawing (published heights leave 30 for it) |
| Panel, height | 120 | Drawing |
| Drawer, width | 217 | Drawing |
| Grip of the drawer, width | 97 | Drawing |
| Lamp, from the left side | 303 | Drawing |
| Row of six buttons, width | 99 | Drawing |
| One button, width × height | 12 × 24 | Drawing |
| Big dial, across | 50 to 57 | Two drawings |
| Ring, across | 52 | Drawing |
| Small dial, across | 20 to 25 | Two drawings |
| Middles of the three dials, from the left side | 413, 506 and 566 | Drawing |
| Ring of the door, across | 370 | Drawing |
| Glass, across | 257 | Drawing |
| Middle of the door, over the floor | 460 | Drawing |
| Flap for the filter, width × height | 145 × 105 | Drawing |
| Flap, from the left side and from the lower edge | 28 and 28 | Drawing |

### Parts

- **Lid:** a flat slab with a straight front edge, and a thin dark gap under it.
- **Panel:** two pieces with a narrow gap between them: the front of the drawer, and the plate with the controls. Both are as high as the panel, and flush.
- **Drawer:** plain, with the name of the maker at the upper left, over the grip ([p. 9](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=9)). The grip is a wide, low lip at the lower edge, which you reach under.
- **Buttons:** upright ovals, close together, with the name over each in small letters.
- **Big dial:** round, with a thick bar across it to hold, and a line on the bar. Thin lines on the panel frame each group of temperatures.
- **Ring:** a dark ring around a pale, plain middle, with a mark on the ring.
- **Small dial:** the same shape as the big one.
- **Door:** a wide, smooth ring with a bowl of glass. No grip, no screws and no hinge show when it is shut. A [sister, the W 715](https://www.ebay.de/itm/267120845487), opens to the right, so the hinge is at the right. Inside, the opening has a wide rim with the catch at the left ([p. 18](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=18)).
- **Flap:** a flat plate with rounded corners, flush in the front. It opens to the left.
- **No kickplate:** the front goes down to a dark gap over the feet.
- **Feet:** four short screw feet with locknuts, far back in the shade.
- **Back:** a round pressing in the middle, two holes with caps, the inlet at the top corner marked "max. 10 bar" ([p. 22](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=22)).

### Lettering

As in the English manual: `Door`, `Water plus`, `Rinse hold`, `Short wash`, `With pre-wash`, `Gentle action`, `PROGRAMME SELECTION`, `COTTONS`, `MINIMUM IRON`, `DELICATES`, `WOOLLENS`, `Starch`, `Spin`, `Drain`, `0`, `Finish`, `PROGRAMME SEQUENCE`, `Pre-wash`, `Main wash`, `Rinses`, `Final spin`, `SPIN SPEED SELECTOR`. Beside the names of the groups are small tubs. On this machine they show how high the water stands, not a washing label ([p. 12](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=12)).

The plate inside the door: `Miele MADE IN GERMANY`, `Typ`, `Nr.`, `V~`, `50 Hz`, `Heizung W`, `Nennaufn. W`, `A` beside the sign for a fuse, and up the left edge `Füllgew. kg` and `Schleud. U/min` ([p. 28](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=28)).

The Norwegian panel had **only Norwegian names**, and the advertisement makes a point of it: no codes to look up, so you hardly need the manual ([Gjengangeren, 14 March 1988](https://www.nb.no/items/25cebeb45fd2d18e456074d46e3ec8e1?page=6)). The words themselves are too small to read in the newspapers I could open, so [ours](#the-norwegian-panel) are our own translation.

### Colours

The manual is in black and white. The photos of the W 723 are too. The only colour photo I could use is of the sister W 716, small and in warm light.

| Part | W 716, sampled | What it probably is |
| --- | --- | --- |
| Front | `#B2A696` and `#A79E8D` | White enamel in yellow light |
| Panel | `#1C170B` | Black or very dark brown |
| Flap | `#B3A483` | Cream plastic, yellower than the front |
| Ring of the door | `#877C68` | Polished chrome, so it mirrors the room |

A collector says the dark panel is rare, and that the W 716 also came [white on white and grey on grey](https://automaticwasher.org/threads/miele-top-electronic-w716.82069). The W 723 in the [photo](https://www.nb.no/services/image/resolver/URN:NBN:no-nb_digavis_gjengangeren_null_null_19880314_138_62_1-1_007_null/600,5100,1700,2100/900,/0/native.jpg) has a panel as light as the front, a bright, mirroring ring around the door, and dark glass. So a white machine with a white panel is the safe choice. The series also came in a new colour, "Platin" ([the advertisement](https://www.nb.no/items/25cebeb45fd2d18e456074d46e3ec8e1?page=6)), but not if the W 723 did. The finish is enamel. The flap that has yellowed more than the steel is a good sign of age.

## Photos and drawings

| What | The exact model? | Good for |
| --- | --- | --- |
| [The machine from the front](https://www.nb.no/services/image/resolver/URN:NBN:no-nb_digavis_gjengangeren_null_null_19880314_138_62_1-1_007_null/600,5100,1700,2100/900,/0/native.jpg), from [Gjengangeren, 14 March 1988, p. 7](https://www.nb.no/items/25cebeb45fd2d18e456074d46e3ec8e1?page=6) | Yes | The best photo: proportions, door, flap, light. Black and white. |
| [The panel](https://www.nb.no/services/image/resolver/URN:NBN:no-nb_digavis_hadeland_null_null_19881013_71_198_1-1_026_null/260,3270,780,190/1560,/0/native.jpg), from [Hadeland, 13 October 1988, p. 26](https://www.nb.no/items/0353f71f9ae9aa45c2c51879144ceba0?page=25) | Yes | Buttons, dials, lamp, grip of the drawer. The words can't be read. |
| [Panel, front, hoses and tap](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=3) | Yes | The best drawing: layout, lettering, proportions |
| [The drawer, open](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=9), [and without the hand](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=10) | Yes | Compartments, windows, grip |
| [Conditioner compartment](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=11) | Yes | The cup, the siphon, the MAX mark |
| [The door opening and seal](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=18) | Yes | Rim, catch, folds of the seal |
| [Drawer taken out](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=19) | Yes | Red knob, underside, siphon |
| [Flap, plug and hose](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=20) | Yes | Behind the flap |
| [Filter and pump](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=21) | Yes | Lid, wing, small flap |
| [Tap, hose and inlet](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=22) | Yes | The tap in parts, and the upper corner of the back |
| [The ring that opens the door](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=25) | Yes | Where it is, and how it is pulled |
| [Under the panel, and the child lock](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=27) | Yes | The panel at an angle, the lower edge |
| [Rating plate](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=28) | Yes | Lettering |
| [Transport lock](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=29), [and how it comes out](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=30) | Yes | The back |
| [At an angle, and measures for building in](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=31) | Yes | The side, the lid, the gap at the floor |
| [W 716 from the front](https://cdn.automaticwasher.org/attachments/250/250920-74ff983055f78aadb73c0391175ba817.jpg?hash=kYBT0qdDlx) | Sister: five buttons in a column, two big dials, a black panel | Chrome, glass, flap, light. Only 150 × 200 pixels. |
| [W 716, page from the German manual](https://cdn.automaticwasher.org/attachments/250/250991-93cb9502310fa94d04038e768a275816.jpg?hash=tC9JOkKlGa) | Sister | Shows that the cabinet is the same. Too small to read. |
| [W 715 with its door open](https://www.ebay.de/itm/267120845487) | Sister, newer | The way the door opens. An ended sale, so it may disappear. |

## What we don't know

- The words on the Norwegian panel, and the figures on its spin dial
- When it was first made, and when Norway stopped selling it
- What else differs between the Norwegian machine of 1988 and the one in the English manual
- What it looks like in colour: the photos are in black and white. None of them has a caption, but they stand beside the name W 723, and match the drawing in its manual.
- What it sounds like, and what kind of motor it has
- The colour of the lamp and of the Door button
- If the ring can be turned by hand, and how its mark looks close up
- The lowest spin speed, and some of the temperatures on the dial
- How long a wash takes
- How far the buttons move, and how far the dials stick out
- The back as a whole, and the hinge
- Whether it goes on by itself after a power cut

## Sources

The photos and drawings aren't ours, so they are only linked.

| Source | What is there | The exact model? |
| --- | --- | --- |
| [Miele W 723 Hydromatic, operating instructions](https://www.manualslib.com/manual/4233901/Miele-Hydromatic-W-723.html?page=1) | Nearly everything above. For Britain, Ireland and Australia. I read all pages but 33. | Yes |
| [Gjengangeren, 14 March 1988, p. 7](https://www.nb.no/items/25cebeb45fd2d18e456074d46e3ec8e1?page=6), and the same advertisement in [Nordlandsposten](https://www.nb.no/items/065dbdaca7cc4766da9c6f5712d24b62?page=10) and [Helgeland Arbeiderblad](https://www.nb.no/items/cb02b304b3425cd58464e5dccf1a1084?page=5) | That it was new and sold here, its photo, the Norwegian panel | Yes |
| [Østlandets Blad, 9 August 1988, p. 24](https://www.nb.no/items/853a1132e8db8fba1b7515136de62b19?page=23) | Price and spin speed, also for the AEG 539 | Yes |
| [Hadeland, 13 October 1988, p. 26](https://www.nb.no/items/0353f71f9ae9aa45c2c51879144ceba0?page=25) | Photo with a clear panel, and the Bosch V 623 | Yes |
| [Ringerikes Blad, 27 June 1991, p. 5](https://www.nb.no/items/d2968f0db6c418d059529b63080a582d?page=4), [Lindesnes, 25 April 1990, p. 12](https://www.nb.no/items/b181e2cf54fbc4eda7d68b675cc63870?page=11) | The AEG Lavamat 539 | No |
| [Thread on the W 716](https://automaticwasher.org/threads/miele-top-electronic-w716.82069) | Years, colours of the panel, spin speed of the W 723, photos | Sister |
| [Thread on the W 698](https://automaticwasher.org/threads/miele-hydromatic-w698.27446/latest) | Rhythm of the drum, length of a wash, bearings | Sister, in a catalogue from 1990 |
| [Thread on a stuck timer](https://automaticwasher.org/threads/miele-mechanical-timer-not-advancing.84667/), [and its second page](https://automaticwasher.org/threads/miele-mechanical-timer-not-advancing.84667/page-2) | Sounds and faults of the timer. Two collectors disagree on whether the W 723 is older or newer than the W 765. The one who says newer calls it one of the first Hydromatics, which fits the manual. | W 1070, with a word on the W 723 |
| [Thread on the W 784](https://automaticwasher.org/threads/miele-sensor-electronic-w784.89914) | The timer that races | Older sister |
| [Thread on two Mieles](https://automaticwasher.org/threads/tale-of-two-mieles-revisited.16298) | Sounds of the motors | Other models, W 1065 and 1918 |
| [Sale of a W 715](https://www.ebay.de/itm/267120845487) | Photo with the door open | Sister |
| [Lokalhistoriewiki on Miele](https://lokalhistoriewiki.no/wiki/Miele) | Miele in Norway | The company |
| [Miele W 765 manual](https://www.manualslib.com/manual/353774/Miele-W-765-Washing-Machine.html?page=4), [Zanussi W802](https://www.manualslib.com/manual/661039/Zanussi-W802.html?page=5), [Zanussi FC800](https://www.manualslib.com/manual/3346006/Zanussi-Fc800.html?page=12) | Machines I turned down | No |
