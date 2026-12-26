# The hot water tank: research

| | |
| --- | --- |
| **Our model** | `WaterHeater` in [`scripts/models/water_heater.gd`](../../../scripts/models/water_heater.gd) |
| **In the viewer** | `water heater`. The fuse box beside it is `fuse box`. |
| **Where it is** | In the corner of the utility room, behind the garage and under the stairs: `build_utility()` in [`scripts/outhouse.gd`](../../../scripts/outhouse.gd) |
| **What you do with it** | Nothing. It can't be clicked, and nothing else in the game refers to it. |
| **The real one** | OSO 16R 200, made in Hokksund: 198 litres, 2 kW, stainless steel in a blue jacket. Its sister with a sleeved element is the 16RH 200. |
| **Its time** | The 16 series from 1968 into the 1990s. The best photos are of a 16R 200 from 1991, and a 16RH 200 from 1982 is known. The game is set on 14 October 1994. |
| **Report from** | 26 December 2026. Research only: nothing is built from it yet. |

Norway's usual hot water tank was a tall blue cylinder with a small hatch low on the front. Behind the hatch are a black thermostat, a red reset button and the end of the element. One brass valve on top mixes hot and cold.

How sure each thing is:

- **Published:** the maker, a museum or a trade paper says so.
- **Read:** it can be read off a photo.
- **Forum:** somebody on a Norwegian building forum says so about their own tank.
- **Estimate** or **guess:** ours.

## Why this one

- **It is the right thing.** The plate of a real one says `TYPE: 16R 200`, `VOLUM: 198 L`, `EFF: 2KW/230V`, `ÅR: 1991` ([photo](https://images.finncdn.no/dynamic/1280w/item/445869645/2d0e096e-aef6-4a69-a789-36676c5ae0a4)). That is ours almost line by line.
- **It is Norwegian and common.** OSO had made a million tanks by 1985 ([Wikipedia](https://no.wikipedia.org/wiki/OSO_Hotwater)). The museum says about 200,000 of the 16 R were made from 1968 to 1976 ([Norsk Teknisk Museum](https://digitaltmuseum.no/011024223520/varmtvannsbereder)).
- **It is well documented:** a museum's cut-open tank, photos of the opened hatch from 1980, 1986 and 1996, a wiring diagram, and parts lists that go back to 1968.
- **The year on ours can stay.** Forum users have 200-litre OSO tanks from [1982](https://byggebolig.no/el-varmtvannsbereder/varmtvannstank-som-gradvis-har-blitt-mindre-effektiv/10), [1983 and 1985](https://byggebolig.no/el-varmtvannsbereder/gammel-varmtvannsbereder-forventet-forbruk). One from 1984 exactly wasn't found. The nearest are two years before and one year after.

### The others

| Maker | For | Against |
| --- | --- | --- |
| **Høiax**, Fredrikstad | Norwegian, founded in 1927, and among the first with stainless steel, in the early 1970s ([Høiax](https://www.hoiax.no/en/about-hoiax/about-hoiax)) | No photo, plate or manual of one from the 1980s was found |
| **CTC** | In use in Norway: a green Hovenette from 1972 ([forum](https://byggebolig.no/rorfag-teknisk-installasjon/reparerer-gammel-vvbereder)). One forum user counts it among [three Norwegian makers](https://byggebolig.no/bad-vatrom-og-rorlegger/varmvannstank-produktanbefaling-onskes/msg64808), with OSO and Høiax. | Too old, and no 200-litre one from the 1980s was found. That it was made in Norway is only the forum's word. |
| **OSO 12 S** | The best museum record, with measures ([Norsk Teknisk Museum](https://digitaltmuseum.no/011024223516/varmtvannsbereder)) | From the 1960s: a domed top, a plinth and 166 litres |
| **OSO RS 200** | Sharp photos of its plate and hatch | The white successor. The one with photos is from April 1996, after the game. |

So OSO is confirmed as the best choice for documentation. It isn't proof that Høiax was rarer.

## Our model against the real one

### What fits

- **Size.** Ours is 580 mm across, and its jacket is 1,270 mm high. OSO's later 200-litre tanks are 580 × 1,220 mm (RX 200) and 580 × 1,255 mm (S 200).
- **The shape:** a straight jacket, a loose lid with a rounded edge, and a hatch low on the front.
- **Pipes at the top**, a mixing valve and a safety valve.
- **The tap comes before the safety valve**, so it can't shut the tank off from it.
- **A plug in a socket** is possible for the time. See [Electrical connection](#electrical-connection).
- **An element changed after seven years** (`new element 12/91`). Elements and thermostats were changed while the tank lived on: one element from a 1982 OSO was replaced and had run for 12 years ([forum](https://byggebolig.no/el-varmtvannsbereder/oso-bereder-termostattrobbel-1-2-3-bryter-mangler)).

### What is wrong

| Ours | The real one | Weight |
| --- | --- | --- |
| **`1950 W`** | `2KW`. The 1,950 W rating came after a rule of 2010 that tanks of 2,000 W or more must be wired in permanently ([VVSforum](https://www.vvsforum.no/-hva-er-rett-og-hva-er-galt-ved-tilkobling-av-varmtvannsberedere-til-stroemnettet.6486243-568595.html)). It is an anachronism in 1984. | High |
| **A white jacket** | Blue on every OSO found from the 1960s to 1991. White came after it ([forum](https://byggebolig.no/bad-vatrom-og-rorlegger/varmvannstank-produktanbefaling-onskes/msg64808)). A tank from 1990 sold as HOTWATER is white ([photo](https://byggeboligblobstorage.blob.core.windows.net/imageoriginals/49bc849107df43e7899b7eedb99625cf.jpg)), so the change overlapped. | High |
| **A thermostat knob and a dial on the cover** | The cover is blank. The thermostat is a small screw behind it, with a scale from 55 to 85. | High |
| **A red lamp for heating** | None on any OSO found | High |
| **`40-80 °C`** as the tank's temperature | 55 to 85. The 45 to 80 in the parts list is for the mixing valve. | Medium |
| **`MAX 9 BAR`** | The tank: working pressure 10 bar, test pressure 20. 9 bar is when the safety valve opens. | Medium |
| **Two pipes through the lid**, 210 mm apart, and separate valves | One neck in the middle of the lid, with one brass valve on it that both pipes go to | Medium |
| **A red knob on the safety valve** | Black ones, two on one valve. On the 1991 tank it is the mixing valve that has a red cap, and on the older one a blue. | Medium |
| **Pipes of 22 mm** | 15 mm is standard on the parts list, but it also has a 22 mm valve | Low |
| **Feet that lift it 85 mm** | Almost on the floor. The drawing on the plate shows two low feet, and a later manual has three screws with 0 to 40 mm of travel. | Medium |
| **A small, stamped plate** | A large blue and white one with instructions, a drawing with letters, and faults with their remedies. The type is in a box at the bottom. | Medium |
| **`62 KG`** | Unknown for the 16R 200. Later ones weigh 39 kg (S 200) and 45 kg (RX 200). Ours is probably too heavy. | Low |
| **A pan of about 0.6 litres** under the overflow | It should run to a drain. See [Safety valve](#safety-valve-and-expansion). | A choice |

## How the real one works

### Heat

| | |
| --- | --- |
| **Element** | 2 kW at 230 V. 8.7 A by our own sum, and about 26 Ω ([forum](https://byggebolig.no/el-varmtvannsbereder/varmtvannstank-som-gradvis-har-blitt-mindre-effektiv)) |
| **Two in one** | Many are split in two unequal parts that a switch joins. A tank from 1985 was measured at about 800, 1,200 and 2,000 W on 1, 2 and 3 ([forum](https://byggebolig.no/el-varmtvannsbereder/gammel-varmtvannsbereder-forventet-forbruk)). For a 16RH 150, somebody guessed 650, 1,350 and 2,000 W ([forum](https://byggebolig.no/el-varmtvannsbereder/oso-bereder-3-trinns-effektbryter)). |
| **Sleeve or not** | The H in 16RH seems to stand for a sleeve ("hylse"). A ceramic element sits dry in a steel tube, and can be pulled out without draining the tank ([forum](https://byggebolig.no/el-varmtvannsbereder/oso-16rh-150-varmtvannsbereder-hvordan-fa-ut-defekt-varmeelement)). OSO lists sleeves with a round flange for 1977 to 1990 ([parts, 2014](https://vannkantenstavanger.no/documents/protokoll/Drift%20og%20vedlikehold/FDV/R%C3%B8ranlegg/Fellesanlegg/16%20801%2050%2012%20OSO%20varmeelement%20reservedeler-utstyr.pdf)). |
| **From cold to hot** | About 8 hours from 5 to 75 °C with 2 kW, and 20 hours with 800 W. Our own sum, without heat loss. |

### The switch

`0`, `1`, `2`, `3`: off, the small part, the large part, both. It sets how fast it heats, not how hot. It can sit in one of two places:

- **On the wall**, away from the tank. The 1980 diagram says so: `REG. BRYTER ULIKE ELEM. - PÅ VEGG` ([photo](https://byggeboligblobstorage.blob.core.windows.net/imageoriginals/73e4126fe6dcc44db8aae18fc66b3e0b0f7bc1fc.jpg)). Its owner has it on the kitchen wall.
- **Behind the hatch**, at the top ([photo](https://byggeboligblobstorage.blob.core.windows.net/imageoriginals/a30d23367f9f4b5da5249eea96353605.jpg)).

The plate from 1991 still says `Bryter på 3` when there is too little hot water.

### Thermostat and reset

A black unit from Therm-O-Disc is clamped to the bare tank. From the top down:

1. **The safety cut-out**, with a round red button that says RESET. It breaks the circuit if the tank gets too hot, and stays off until somebody presses it. One owner says 98 °C ([forum](https://byggebolig.no/bad-vatrom-og-rorlegger/bytte-varmtvannsbereder/?all=)).
2. **The thermostat**, with a brass screw that points at a blue and silver scale: `85`, `75`, `65`, `55`, and `59T`. It turns the opposite way to what you'd think: 85 is on the left.

The plate says it is set to about 75 °C when new. A forum user says it clicks when you turn it past the temperature of the water ([forum](https://byggebolig.no/bad-vatrom-og-rorlegger/varmvannstank-produktanbefaling-onskes/msg64808)).

So there are two temperatures: in the tank about 75 °C, set by the screw, and at the taps about 55 °C, set by the mixing valve.

### Mixing valve

It lets some cold water into the hot on its way out. The standard one from 1980 on is called UX, goes from 45 to 80 °C, and comes for pipes of 15 or 22 mm ([parts, 2014](https://vannkantenstavanger.no/documents/protokoll/Drift%20og%20vedlikehold/FDV/R%C3%B8ranlegg/Fellesanlegg/16%20801%2050%2012%20OSO%20varmeelement%20reservedeler-utstyr.pdf)). On the plate it is letter B:

- Anticlockwise opens it, and clockwise closes it.
- Closed all the way, it also shuts off the water to the tank. It is the stop tap too.
- A later plate counts turns: open about 4 for 40 °C, 2.5 for 50 °C and 1.5 for 60 °C ([RS 200, 1996](https://byggeboligblobstorage.blob.core.windows.net/imageoriginals/cd2a8c738c0c47ada201a0fa0502046c.jpg)).

### Safety valve and expansion

It opens at 9 bar. OSO lists one kind for 1969 to 1980 and another for 1980 to 2008. Turn a knob until it lifts, and water runs out.

**Where it sits.** On the 1991 tank it is at the bottom of the front, with a black knob on each side and the outlet pointing down. On an older tank marked SUPER '80 the black knobs are on the valve at the top.

**It drips while the tank heats**, if the pipe in has a reducing valve or a non-return valve, since the water has nowhere else to go. The plate says that this is normal, and warns in bold that the outlet must not be plugged: `OBS! Løpet L må ikke plugges! Sprengning kan da skje!`

**Our pan is too small for that.** 198 litres from 5 to 75 °C grow by about 5 litres (our sum, from the usual densities of water). The pan holds about 0.6. A later manual wants a pipe of at least 18 mm that falls all the way to a drain ([OSO Super, 2010](https://www.tempevvs.no/sites/default/files/Montasjeanvisning_OSO_Super_Series_Norge2011_2.pdf)). There is a drain in the garage next door, but none in the utility room.

### Electrical connection

**Both a plug and fixed wiring fit the time.**

| | Evidence |
| --- | --- |
| **Plug** | The 1991 tank has a grey flex with a moulded plug, and its plate says `Tordenvær: Ta ut støpsel eller sikringer`: in a thunderstorm, pull the plug or the fuses. An OSO from 1994 stood on an ordinary socket ([forum](https://byggebolig.no/el-varmtvannsbereder/oso-bereder-termostattrobbel-1-2-3-bryter-mangler)). OSO sells a 3 m flex with a plug for the 16 series. |
| **Fixed** | The 1980 diagram has it wired to a switch on the wall, by an electrician |
| **The rule** | Fixed wiring was only required from 2010, for 2,000 W and more, and from 2014 over 1,500 W ([VVSforum](https://www.vvsforum.no/-hva-er-rett-og-hva-er-galt-ved-tilkobling-av-varmtvannsberedere-til-stroemnettet.6486243-568595.html)) |

The regulations of the 1980s and of 1991 were not found. That the plug was allowed then is taken from the tanks, and from the rule coming later.

**The plug is the weak point.** Many hours of 8.7 A can overheat it. An inspector says he finds 10 to 15 bad plugs a year ([forum](https://www.byggebolig.no/el-varmtvannsbereder/stopsel-og-bryter-pabudt)). Another user found scorched contacts ([forum](https://byggebolig.no/el-installasjon-teknisk-installasjon/varmgang-i-stikkontakt-til-varmtvannsbereder/10)).

### The fuse box

**Yes, the circuit fits.** Fuse 14 in [`scripts/models/fuse_box.gd`](../../../scripts/models/fuse_box.gd) is `Hot water`, 16 A, with nothing else on it.

| | Current at 230 V | Share of 16 A |
| --- | --- | --- |
| 1,950 W, as ours says | 8.5 A | 53% |
| 2,000 W, as the real one | 8.7 A | 54% |
| The most that 16 A gives, 3,680 W | 16 A | 100% |

- A 10 A fuse would also hold, with 2,300 W, but only just. 16 A is the better choice, and the socket is for 16 A.
- The spare fuses in the box include one of 16 A.
- **One thing doesn't fit the network.** The meter says `3 x 230 V`, without a neutral. In Norwegian boxes with screw fuses, each circuit had two of them, one for each wire ([forum](https://byggebolig.no/el-installasjon-teknisk-installasjon/skiftet-sikring-men-ingen-strom-vanlig-at-en-kurs)). Ours has one. This goes for the whole box, not only for the tank, and it is only one forum user's word.

### Faults

From the plate of 1991, and the forum threads above:

| What you notice | Why | What to do |
| --- | --- | --- |
| Too little hot water | The switch is on 1 or 2, the thermostat is low, or a tap drips | Set it to 3, turn up T, stop the drip |
| No hot water | A fuse, or the cut-out has tripped | Check the fuses. Press U, then turn T down about 5° |
| It trips again and again | The thermostat no longer switches off | Change it |
| Never quite hot | Half of the element is dead, lime on it, or a bad thermostat | Measure it |
| The safety valve drips | Normal with a reducing valve, otherwise dirt in it | Flush it |
| Water from the hole at the bottom, V | The gasket of the element, or a coupling | Tighten or change it |
| Earth fault | Damp in the element | Dry it or change it |
| Rumbling | It boils: set too high, or the thermostat is broken | Turn it down |
| A hot or brown plug | A bad contact | Have it wired in |

**Dangerous:** power on while the tank is empty, and a plugged outlet.

### Sounds

Only the click of the thermostat, and [rumbling or gurgling when it boils](https://byggebolig.no/rorfag-teknisk-installasjon/buldrer-i-varmtvannsbereder), are from sources. No recording was found. A faint hiss while it heats, ticking in the pipes and drops in the pan are guesses.

### For puzzles

- **The plate is a key.** Its drawing has the letters B, K, L, S, T, U and V, and the text beside it only uses the letters.
- **An order that matters.** To drain it: power off, open S until it runs, close B, open a hot tap higher up. To fill it: water before power.
- **A setting that means something:** the switch on 0 to 3, the screw at 55, 65, 75 or 85, or the number of turns on the mixing valve.
- **Time.** A tank takes 8 hours to heat, and stays warm long after. A cold or lukewarm one tells when the power went.
- **Two faults that look the same:** a fuse, or the red button behind the hatch.
- **The meter** in the fuse box turns faster while it heats.
- **Hiding places:** behind the hatch, in the yellow wool around it, on top of the lid, behind the tank, and under the pan.
- **Writing:** the box with the type and the year, a paper diagram, a number on a strip on the lid, and dates by pen.

## How the real one looks

### Measures

No measures of the 16R 200 itself were found. Those marked with a photo come from [the 1991 one](https://images.finncdn.no/dynamic/1280w/item/445869645/75215d19-15a9-408e-bc5c-2a0c43498fbf), which is seen from above at an angle. They are scaled from a width of 580 mm.

| Part | Size (mm) | From |
| --- | --- | --- |
| Diameter | 580 | Published for RX 200 ([2004](https://hoyland.no/~terhoy/dokumenter/Villavarme.pdf)) and S 200 ([2010](https://www.tempevvs.no/sites/default/files/Montasjeanvisning_OSO_Super_Series_Norge2011_2.pdf)) |
| Height, without feet | 1,220 or 1,255 | Published, RX 200 and S 200. The 16R 200 is probably within 50 mm. |
| Feet | 0 to 40, 3 screws | Published, S 200 |
| Hatch cover, width × height | 118 × 239 | Published for the RS series. The photo gives about the same width. |
| Bottom of the cover, over the floor | 130 | Photo, ± 40 |
| Label, width × height | 250 × 75 | Photo, ± 15% |
| Middle of the label, over the floor | 700 | Photo, ± 80 |
| Edge of the lid, height | 70 | Photo, ± 20 |
| Mixing valve, length with its cap | 130 | Photo, ± 25 |
| Top of that valve, over the lid | 100 | Photo, ± 25 |
| Safety valve with knobs, width | 85 | Photo, ± 20 |
| Element, length | 450 | Published |
| Flex | 3,000 | Published |

### Parts

- **Jacket:** glossy enamelled steel around yellow mineral wool, with a tank of bare stainless steel inside. [The museum's cut-open one](https://ems.dimu.org/image/042sA3QtdrEo?dimension=1200x1200) shows how thick the wool is, and the curved pipe that lets in the cold water near the bottom.
- **Lid:** a shallow cap, nearly flat on top, with a rounded shoulder. It overlaps the jacket with a thin dark line and a small bead below it.
- **Hatch:** an upright, blank, off-white plastic cover. The sheet around the opening is pressed in a little, with a screw under it.
- **Flex:** on the 1991 tank it comes out at the back, about halfway up. On the older one it leaves the hatch at the bottom right, through a white plastic gland.
- **Wires behind the hatch:** violet inside, and brown, blue and yellow-green from the flex. In 1980 the inner wires were black with a woven cover, and the cable had black, red and white.
- **Element:** a brass ring of about 50 mm with three white ceramic posts, often with rust and green or white deposits.
- **Top valve, 1991:** a brass cylinder that lies across a neck in the middle of the lid, with a red cap at one end.
- **Top valve, older:** a brass block with two black star knobs and one blue. The hot pipe leaves the neck below it.
- **Pipes on the older one:** painted white, with the paint flaking at the joints.

### Lettering

**The label, 1991:** white, with a red band over a blue one, and the maker's sign in a white oval at the left.

> OSO | VARMTVANN | – gir velvære

**The label, older:** the same layout.

> OSO | rustfri | vann-varmer | SUPER '80

**The plate, 1991:** dark blue, with rounded white fields. Its headings are:

> Bruksanvisning
> BRUKSANVISNING | EL-BEREDER | FEIL/RETTES VED

The small fields at the bottom:

| Left | Middle, printed in dots | Right |
| --- | --- | --- |
| Sikkerhetsventil-løp L skal renne | TYPE: 16R 200 | MAX. DRIFTSTRYKK 1.0 MPa/10 BAR |
| | VOLUM: 198 L | PRØVETRYKK 2.0 MPa/20 BAR |
| | EFF:2KW/230V ÅR:1991 | MAX. DRIFTSTEMPERATUR 99˚C |
| | | PRODUSENT: OSO A/S, 3300 HOKKSUND, NORWAY |

Above them are round marks with N, S and FI, and a triangle with a drop in it. The letters on its drawing:

| Letter | What | Letter | What |
| --- | --- | --- | --- |
| B | Mixing valve | S | The two knobs of the safety valve |
| K | Element | L | Its outlet |
| T | Thermostat | V | A hole at the bottom, where a leak shows |
| U | Reset button | Kv, Vv | Cold in, hot out |

Where the plate sits on the tank can't be seen. In 1996 it was on the lid. An older one has an embossed number, 625193, on a strip on its lid, so a number is right for ours, but not in our form `84-31507`.

**The diagram, 1980:** blue print on paper, stained brown.

> OSO 16RH og 18R | 230 V - 1 FAS - ~ | REG. BRYTER ULIKE ELEM.

### Colours

Sampled from photos, so the light in them matters.

| Part | Studio photo, 12 S | Flash or daylight |
| --- | --- | --- |
| Jacket | `#547B8C` to `#6B9AAE` | `#79A1C1` (12 S), `#7AA5C1` (older 16 series), `#82B1DE` (1991, strong light) |
| Hatch cover | | `#D8D3CA` |
| Red on the label | | `#FB1822` |
| Blue on the label | | `#0E3BD8` |
| Cap of the mixing valve | | `#B4515C` |
| Brass, dull | | `#9D9074` |
| Reset button | | `#AA5A53` |

Start from the studio photo. The plate is about `#161C4E` in shadow. Dust gathers on the lid, the edges of the hatch rust, and the jacket gets scratches down to a pale undercoat.

## Photos and drawings

| Link | The exact model? | Good for |
| --- | --- | --- |
| [Blue tank with its cover on](https://images.finncdn.no/dynamic/1280w/item/445869645/75215d19-15a9-408e-bc5c-2a0c43498fbf) ([listing](https://www.finn.no/recommerce/forsale/item/445869645)) | **Yes**, 16R 200, 1991 | Everything outside: the label, both valves, the flex and plug |
| [Its plate](https://images.finncdn.no/dynamic/1280w/item/445869645/2d0e096e-aef6-4a69-a789-36676c5ae0a4) | **Yes** | All the lettering, straight on |
| [Blue tank with SUPER '80](https://byggeboligblobstorage.blob.core.windows.net/imageoriginals/9a14ab6f1e9b415ab21fe8cbd2548364.jpg) ([thread](https://byggebolig.no/rorfag-teknisk-installasjon/hvordan-tomme-oso-varmtvannsbereder)) | Near: type and size unknown, it may be taller | The nearest to 1984: the label, the pipes, how it stands |
| [Its open hatch](https://byggeboligblobstorage.blob.core.windows.net/imageoriginals/a30d23367f9f4b5da5249eea96353605.jpg) | Near | The best of the inside: switch, reset, scale, element |
| [Its valve](https://byggeboligblobstorage.blob.core.windows.net/imageoriginals/9efde9406b3240f89e544f5a5ac453e6.jpg) | Near | The black and blue knobs, and the number on the lid |
| [Open hatch, 1980](https://byggeboligblobstorage.blob.core.windows.net/imageoriginals/9d4eae935ec61df3278d531d5590a3ab432cea8a.jpg) ([thread](https://byggebolig.no/el-varmtvannsbereder/oso-bereder-3-trinns-effektbryter)) | Sister, 16RH 150 | Old wires, fixed cable |
| [Its diagram](https://byggeboligblobstorage.blob.core.windows.net/imageoriginals/73e4126fe6dcc44db8aae18fc66b3e0b0f7bc1fc.jpg) | Sister | Lettering, and the switch on the wall |
| [Its switch](https://byggeboligblobstorage.blob.core.windows.net/imageoriginals/392dba568d025a681cbbbe135099e533676671f0.jpg) | Sister | 0, 1, 2 and 3 around the shaft |
| [Element and thermostat, 1986](https://byggeboligblobstorage.blob.core.windows.net/imageoriginals/48208f4d0806b9210acbd718ead822fe4c802ceb.jpg) ([thread](https://byggebolig.no/rorfag-teknisk-installasjon/bytte-element-kolbe-pa-oso-16-rb-120-eller-ny-bereder)) | Sister, 16 RB 120, for a kitchen cupboard; the photo is turned on its side | Close up, with rust |
| [Cut-open tank](https://ems.dimu.org/image/042sA3QtdrEo?dimension=1200x1200) ([record](https://digitaltmuseum.no/011024223520/varmtvannsbereder)) | Sister, 16 R, 150 l | Tank, wool, and pipes inside |
| [Older tank](https://ems.dimu.org/image/012sA3QtdrAT?dimension=1200x1200) and [with its plate](https://ems.dimu.org/image/032sA3QtdrEj?dimension=1200x1200) ([record](https://digitaltmuseum.no/011024223516/varmtvannsbereder)) | No, 12 S, 1960s | The colour, in studio light |
| [Lid and plate, 1996](https://byggeboligblobstorage.blob.core.windows.net/imageoriginals/cd2a8c738c0c47ada201a0fa0502046c.jpg) and [open hatch](https://byggeboligblobstorage.blob.core.windows.net/imageoriginals/7dbe299196274b3094e3cba978d90f0a.jpg) | No, RS 200 | The mixing valve from above, plate in two languages |

Not found: the back, the underside, and the whole tank straight from the front.

## Decisions for the user

1. **How old?** Keep 1984, and mix the older details (a label like SUPER '80, black and blue knobs). Or make it 1991, with the best photos. In that case the note `new element 12/91` has to go. We suggest 1984.
2. **Blue or white?** Blue is right for 1984, and the biggest change to the look of the room.
3. **1950 W to 2 kW?** We suggest it. The fuse is right for both.
4. **The knob and the lamp on the cover.** The real one has neither. Taking them away removes the only light on it, and the only thing to turn. Behind a hatch that opens, there would be a switch, a red button and a screw instead.
5. **What should work?** For example: open the hatch, press reset, turn the switch, pull the plug, or nothing.
6. **Plug or fixed?** We suggest to keep the plug. Fixed wiring with a 0-1-2-3 switch on the wall is just as right, and gives something to turn that doesn't need the hatch.
7. **The pan.** Keep it as a makeshift, or run the pipe to a drain.
8. **The fuse box:** one fuse for each circuit, or two? It would change how many fit in its rows, and any puzzle that counts them.
9. **The lamp when the power goes.** It is always lit now, and nothing in the model's script turns it off. If it stays, check it against the ending, when the station loses its power.

There is no clash with the story or with a puzzle today, since nothing uses the tank.

## What we don't know

- The height, weight and price of a 16R 200, and how much a tank from exactly 1984 differed
- When OSO went from blue to white, and from valves on top to one at the bottom
- Whether the SUPER '80 tank is 200 litres, and from which year. Its label only suggests about 1980.
- What the regulations of the 1980s said about plugs and fixed wiring
- What Høiax and CTC sold in 1984, and how many
- What the back and the underside look like, and where the plate sat
- What it sounds like
- The temperature at which the cut-out trips, other than one owner's 98 °C
- Whether two fuses for each circuit was the rule everywhere on 230 V

## Sources

The photos aren't ours, so they are only linked, in the table above. The listing on FINN will disappear one day.

| Source | What is there | How good |
| --- | --- | --- |
| [Plate of a 16R 200, 1991](https://images.finncdn.no/dynamic/1280w/item/445869645/2d0e096e-aef6-4a69-a789-36676c5ae0a4) | Data, use, faults, warnings | The maker, on the thing itself |
| [OSO parts, 2014](https://vannkantenstavanger.no/documents/protokoll/Drift%20og%20vedlikehold/FDV/R%C3%B8ranlegg/Fellesanlegg/16%20801%2050%2012%20OSO%20varmeelement%20reservedeler-utstyr.pdf) and [2016](https://www.tempevvs.no/sites/default/files/fdv_ff693842-18d7-4f45-a6ee-40bcd7e7b741.pdf) | Valves, elements, thermostats and covers since 1968, with years | The maker |
| [OSO Super manual, 2010](https://www.tempevvs.no/sites/default/files/Montasjeanvisning_OSO_Super_Series_Norge2011_2.pdf) | Measures, drain, faults | The maker, but later tanks |
| [OSO Villavarme, 2004](https://hoyland.no/~terhoy/dokumenter/Villavarme.pdf) | Measures of the RX 200 | The maker, but a later tank |
| [Norsk Teknisk Museum, 16 R](https://digitaltmuseum.no/011024223520/varmtvannsbereder) and [12 S](https://digitaltmuseum.no/011024223516/varmtvannsbereder) | Years, numbers made, measures of the 12 S | Museum |
| [Oslo byleksikon](https://oslobyleksikon.no/side/Oslo_Sveisebedrift) and [Wikipedia](https://no.wikipedia.org/wiki/OSO_Hotwater) | History: founded in 1932, moved to Hokksund in 1964 | Reference works |
| [Høiax](https://www.hoiax.no/en/about-hoiax/about-hoiax) | Its own history | The maker |
| [VVSforum, 2020](https://www.vvsforum.no/-hva-er-rett-og-hva-er-galt-ved-tilkobling-av-varmtvannsberedere-til-stroemnettet.6486243-568595.html) | The rules of 2010 and 2014, and why 1,950 W | Trade paper |
| ByggeBolig, linked where used | Owners' tanks, faults and photos | Forum: one person's word each |
| [How much 10 and 16 A give](https://byggebolig.no/elektro-belysning/belastning-pa-stromkurs) | 2,300 and 3,680 W | Forum, and simple arithmetic |
