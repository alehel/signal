# The radio in the bedroom

| | |
| --- | --- |
| **Our model** | `Radio` in [`scripts/models/radio.gd`](../../../scripts/models/radio.gd) |
| **In the viewer** | `radio`, and beside it `note by the radio` |
| **Where it is** | On the chest of drawers in the bedroom: [`scripts/bedroom.gd`](../../../scripts/bedroom.gd) |
| **What you do with it** | You look at it: it is a clue to the code of the gate |
| **The real one** | Tandberg Portable 43, also written TP 43. Tandbergs Radiofabrikk A/S, Oslo |
| **Its time** | 1975 according to a historical society and a parts shop. Sellers say about 1970–1972. The game is set on 14 October 1994. |
| **Report from** | 26 December 2026 |

A portable radio in a teak or walnut case, with slats front and back, and all its controls on the top. It has FM, short, medium and long wave, and runs from the mains or six batteries. It was made and sold in Norway, and would be about 19 years old in the game.

## Our model

Take these again after a change to the model:

```sh
godot --path . --windowed tools/viewer.tscn -- --report=radio
```

| | |
| --- | --- |
| ![From the front](front.png) From the front | ![From behind](back.png) From behind |
| ![From the left](from-the-left.png) From the left | ![From the right](from-the-right.png) From the right |
| ![The left side](left-side.png) The left side | ![The right side](right-side.png) The right side |
| ![From above](above.png) From above | ![The scale](scale.png) The scale |
| ![The buttons and markers](buttons.png) The buttons and markers | ![The sockets](sockets.png) The sockets |

## What it does in the game

- It stands still. No part of it can be clicked, and it makes no sound.
- **It is tuned to NRK P3 on 102,6.** That is the code of the gate, 1026: `CODE` in [`scripts/grounds.gd`](../../../scripts/grounds.gd). An e-mail says that the code is the channel you always listen to (`MAIL` in [`scripts/console.gd`](../../../scripts/console.gd)). The radio shows which station that is, and the [note beside it](../../../scripts/models/radio_note.gd) gives its exact number.
- FM is pressed, so the short pointer is the one that counts. `FM_AT` in the script says where it is.
- The long pointer, `LMS_AT`, is for the other three bands. It is well to the left, so that the two don't look like one, and means nothing.
- The markers are pushed aside by the first button, and mark nothing.
- The lettering is the same in every language, like on the other equipment.

### How well can the scale be read?

| | At 102–104 MHz | From |
| --- | --- | --- |
| From 102 to 104 | 13.5 mm | Our model; radio A gives the same, ±10% |
| 0.1 MHz | 0.7 mm | Worked out |
| The pointer covers | About 0.4 MHz | 2.5–3 mm, measured from a photo |
| 102.6 would be | 4 mm to the right of the middle of "102", just past the last digit | Worked out |
| What a person could read | About 102½, give or take 0.3 | Our judgement |

- There are no lines between the numbers, only a plain strip.
- The scale isn't even: 88 to 90 takes about 20 mm, 96 to 98 about 10, and 106 to 108 about 28.
- An old radio can also show wrong. The dial [has to be adjusted at both ends](https://tandbergista.home.blog/tandberg-tp-43-transistor-radio/) to match what it receives.

It is enough to choose between the stations on the note, though. 102.6 and P4's 104.0 would be about 9 mm apart, and the other two are far to the left. That is how the puzzle works: the radio says which one, and the note says exactly where. 

### Was P3 there in October 1994?

| Claim | What we found |
| --- | --- |
| P3 was on the air | Yes, from [2 October 1993](https://www.nrk.no/kultur/xl/p3-er-30-ar-1.16572828) |
| It reached most of the country | [96% by NRK's own figure](https://www.medietilsynet.no/globalassets/publikasjoner/allmennkringkastingsrapporter/allmennkringkastingsrapporten1996.pdf), for 1996 (page 40). No figure for 1994 was found. |
| It could be heard in Tromsø in October 1994 | Likely, but not proved. |
| It was on 102.6 there | [NRK's list for Troms](https://www.nrk.no/troms/sender--og-frekvensoversikt-for-troms-fylke.-1.201704), published in February 2001 and updated in 2003, has P3 on 102.6 from Tromsø 1. So does [a list from 2017](https://eudigitradio.blogspot.com/2017/09/6th-and-final-stage-of-analogue-fm.html), just before FM was switched off. Nothing older was found. |
| It was called NRK P3 | Both names were used. The channel presented itself as [NRK Petre](https://en.wikipedia.org/wiki/NRK_P3), its first logo. A [report on 1996](https://www.medietilsynet.no/globalassets/publikasjoner/allmennkringkastingsrapporter/allmennkringkastingsrapporten1996.pdf) writes both P3 and Petre. "NRK P3" in someone's handwriting is fine. |

On the note, P1 and P2 are from different transmitters. NRK's list has two in the town with P1: "Tromsø" with P1 on 91.2 and P2 on 98.4, and "Tromsø 1" with P1 on 92.2, P2 on 87.6 and P3 on 102.6. Ours has 91,2 and 87,6. You could hear both, so it isn't wrong.

### Where it differs from the real one

- The maker, Vardal, is made up, and the model is only PORTABLE, without a number that could look like a clue.
- The strips behind the numbers are lighter than on the real one with its lamp off, so that they can be read in the bedroom.
- The wood is darker than in the photos.
- The small sockets and the symbols beside them are only printed.
- Not made: the underside with the lid for the batteries, the light in the scale, and anything that moves.

## How the real one works

This is what there is to build puzzles from. **Tandberg's own manual wasn't found.** Rows marked TP 41 are from [a detailed page on the model before it](https://www.electronics-notes.com/articles/history/radio-receivers/tandberg-tp41-radio-receiver.php), which has the same controls with the same names. They probably hold for the 43 too.

### Controls

| Control | What it does | From |
| --- | --- | --- |
| VOLUME | Turn for volume. **Press it to light the scale**; it is dark otherwise. | TP 41 |
| BASS, TREBLE | Tone | TP 41 |
| ON-OFF | The main switch | TP 41 |
| L, M, S, FM | Choose the band | TP 41 |
| S and FM together | PHONO: it plays what is plugged into the DIN socket | TP 41; PHONO is printed on the 43 |
| ANT | Uses an outside aerial on long and medium wave | TP 41 |
| AFC OFF | AFC holds a station on FM. It is on, and goes **off when pressed**. | TP 41 |
| L-M-S | Tunes long, medium and short wave, and moves the long pointer | TP 41, and photos |
| FM-ΔS | Tunes FM, and moves the short pointer. On short wave it is fine tuning, read off the ΔS scale. | TP 41 |
| Sliding markers | You push them along a groove to mark favourite stations | TP 41, and photos. Radio B has at least three by the first button. |

### States

| State | What you see |
| --- | --- |
| Off, or on with batteries or mains | Nothing tells them apart but the ON-OFF button. No lamp for it was seen. Whether the button is down or up when on isn't known. |
| VOLUME pressed | The scale is lit |
| A band chosen | Its button is lower than the others, as in [this photo](https://tandbergista.home.blog/wp-content/uploads/2025/07/tb-tp-43.jpg) |
| On another band | Both pointers stay where they are. So **the FM pointer tells what FM was last tuned to**, even when the radio is off. |

### Reception

| Band | Published for the TP 43 | Printed on it |
| --- | --- | --- |
| FM | [87.5–108 MHz](http://nrhf.no/Tandberg/TR%20Radio/T'TP43.html) | 88–108 |
| S, short wave | 5.8–18.5 MHz | 6–18 |
| M, medium wave | 518–1600 kHz | 550–1600 |
| L, long wave | 160–268 kHz | 160–260 |

The one for the USA has a [fishery band instead of long wave](http://nrhf.no/Tandberg/TR%20Radio/T'TP43.html).

### Power

- **Mains or batteries.** The mains supply is built in. The rating label on radio A says 230 V~, 50 Hz; the [historical society](http://nrhf.no/Tandberg/TR%20Radio/T'TP43.html) says 220 V.
- **Six batteries of 1.5 V**, size D according to both sellers. So a real one goes on playing in a power cut, if there are any in it.
- The mains lead comes off. The inlet is oval, with two pins.
- The label says to disconnect it from the mains when it isn't in use.

### Sounds

Nothing was found that describes them, and no recording was heard. That there is hiss between stations on FM, whistles on medium wave, and a clunk from the buttons are guesses from radios in general.

### Faults

| Fault | From |
| --- | --- |
| The tuning goes stiff, as the grease dries | [TP 41](http://www.electronics-notes.com/articles/history/radio-receivers/tandberg-tp41-circuit-block-diagram-maintenance.php) |
| The holder of the cord for FM tuning breaks or slips off. Then the knob would turn and the pointer stay (the last part is our conclusion). | TP 41, same page |
| A part that feeds the first stages fails, and leaves a white residue | TP 41, same page |
| The output transistors fail | TP 41, same page. Later 43s [have a chip instead](https://tandbergista.home.blog/tandberg-tp-43-transistor-radio/). |
| The tip of the aerial breaks off, the battery lid is lost, and a knob is replaced with one that doesn't match | Radio B, which has all three |

### For puzzles

- The markers can point at frequencies, without a word. They stay where someone left them.
- Four stations on four bands, or an order in which to press the band buttons
- The scale is dark until you hold VOLUME down
- Town names as clues. TROMSØ, BODØ, OSLO, VIGRA, STAVANG. and FREDRIKST. are Norwegian, and TROMSØ stands at the low end of long wave.
- AFC OFF works the other way round: pressed is off
- PHONO needs two buttons at once
- **Places to hide or write something:** the battery compartment, which has a sliding lid; the serial number label; the space under the handle

## How the real one looks

### Measures

| Part | Size (mm) | From |
| --- | --- | --- |
| Width × height × depth | 270 × 185 × 80 | Published for the [TP 41](https://www.lydshop.no/huldra-3---tandberg/solvsuper-10/tb41-42-3-1). [Another page](https://www.electronics-notes.com/articles/history/radio-receivers/tandberg-tp41-radio-receiver.php) has 279 × 181 × 83, without knobs and handle. |
| The 43 itself | 175 × 180 × 80 | [An auction](https://www.barnebys.com/auctions/lot/tandberg-portable-tp-43-transistorradio-3huu5m9itmm). The first figure can't be right: the photos show it is about one and a half times as wide as high. The [historical society](http://nrhf.no/Tandberg/TR%20Radio/T'TP43.html) has the same 175, as centimetres. |
| Loudspeaker, oval | 220 × 90 | [Published](http://nrhf.no/Tandberg/TR%20Radio/T'TP43.html) |
| Weight | 2.16 kg | Radio A on a scale, no sign of batteries. The auction says 3 kg. |
| Aerial, pulled out | 740, in 6 parts | [A spare part](https://www.lydshop.no/huldra-3---tandberg/solvsuper-10/tb41-42-3-1) listed with the TP 41 |
| Metal top, seen from the front | 12–13 | Photos of A's back and B's front, ±15%. Ours is 15. |
| Buttons, centre to centre | 15 | Photo of radio A, ±10%. Ours is the same. |
| Top of a button | 12–13 square | Same |
| Pointers, width | 2.5–3 | Same |

The photos were scaled by taking the radio as 270 mm wide. Our own 270 × 180 × 80 is as good as the sources get.

Ours has the aerial pulled out about 390 mm, so a little over half.

### The top

From behind, a strip of brushed metal, a groove with the markers, and then the glass. There is a metal edge in front of the glass. From left to right on the metal: aerial, BASS, TREBLE, seven buttons, L-M-S, FM-ΔS. The glass has three frames: VOLUME with its knob, the scales, and the name.

### The lettering

Read off **radio A** ([ad 454612681](https://www.finn.no/454612681)) and **radio B** ([ad 458567104](https://www.finn.no/458567104)). Ours says the same, but for the names.

| Where | It says |
| --- | --- |
| Metal, black on silver | FM-S ANT · BASS · TREBLE · ON-OFF · L · M · ANT · S · FM · AFC, with OFF below · L-M-S · FM-ΔS |
| Below S and FM | PHONO, with a thin line from each end that turns up towards the letter |
| FM, MHz | 88 90 92 94 96 98 100 102 104 106 108 |
| ΔS | 5 4 3 2 1 0 1 2 3 4 5, evenly spaced |
| S, MHz | 6 7 8 10 12 14 16 18, and small: 49m 41m 31m 25m 19m 16m. A light bar above marks how wide each of those bands is. |
| M, upper names | BEROMÜNST. · WIEN · VIGRA · BODØ · HILVERSUM · PARIS · HAMBURG · NORW. · MÜNCH. · STAVANG. · LUXEMB. · LANGENB. |
| M, lower names | BUDAPEST · SUNDSV. · BBC 3 · BBC 4 · STOCKH. · NORWAY · HILVERSUM · HØRBY · BBC WS · SKIVE · FREDRIKST. |
| M, kHz | 550 600 700 800 1000 1200 1400 1600 |
| L, names | TROMSØ · ALLOUIS · SAAR · MOTALA · BBC 2 · OSLO · LUXEMB. · KALUNDB. · LAHTI · BERLIN E. |
| L, kHz | 160 180 200 220 240 260 |
| Right of the scales | TANDBERG, wide letters, and PORTABLE 43 below, narrow |
| Badge in front | TANDBERG, raised silver letters on ribbed black |

**The underside**, raised in black plastic: TANDBERGS RADIOFABRIKK A/S OSLO NORWAY MODEL TP 43, and MADE IN NORWAY at the end. On the battery lid: 6 STK 1,5 VOLTS, FJERN UTLADEDE BATTERIER, REMOVE EXHAUSTED BATTERIES, and OPEN ←→ CLOSED. A label: THIS EQUIPMENT SHOULD BE DISCONNECTED FROM THE MAINS WHEN NOT IN USE. 230 V~ 50 Hz, with a square in a square. Then the letters D, S and N in rings. The serial number is on a paper label: 7534081 on radio A.

### Parts

- **Case:** wood veneer, sold in teak and walnut. The front and the back are separate shells that meet at the sides. Behind each strap is the joint.
- **Slats:** about 40 in front (39 gaps counted in a photo, ±1), and as many at the back
- **Knobs:** black, finely ribbed, with a pale metal face. Volume, bass and treble have a black line as a pointer; the two for tuning have none.
- **Handle:** a flat metal strap with a ribbed black grip. It turns on a black-ringed screw high on each side.
- **Sockets:** on the left side, behind the strap and low down. From the top: a round DIN socket with a tape symbol, a loudspeaker socket with a loudspeaker symbol, then FM with three square holes in a column, AM with an aerial symbol and an earth symbol, and a larger round hole. What the round hole is for isn't known.
- **Underside:** four small feet, the lid across the middle, and the label

### Colours

Sampled from photos in different light, so only rough. The metal takes colour from the room.

| Part | Value | Photo | Ours |
| --- | --- | --- | --- |
| Wood, light | `#BB8A66` | Radio B, front | `#835A3A` |
| Wood, darker | `#A3755C` | Radio B, front, low | `#775033`, the slats |
| Brushed metal | `#AC9B8C`, warm light | Radio A, top | `#B2B2AC` |
| Glass, black | `#272927` | Radio A, top | `#121113` |
| Strip behind the numbers, unlit | `#6E6253` | Radio A, top | `#94896F` |
| Face of a knob, dirty | `#A99887` | Radio A, top | `#ABA591` |
| Grip | `#0F110E` | Radio A, top | `#17171A` |

The strips on ours are lighter than the real ones when the lamp is off. The pointers are a clear red; the sample hit the edge of one, so there is no good value.

**Ageing:** dirt and rust-brown stains collect in the groove and around the knobs, the metal gets dull spots, and the veneer loses its finish in patches near the top edge.

## Photos and drawings

All are the exact model. The ads may disappear, and the pictures with them.

| Photo | Good for |
| --- | --- |
| [Radio A, right half of the top](https://images.finncdn.no/dynamic/1600w/item/454612681/7794d7c3-b199-4d1c-b69d-2fef362bb608) (upside down) | **The best one of the scale**, and of both pointers |
| [Radio A, left half of the top](https://images.finncdn.no/dynamic/1600w/item/454612681/8e70dbd3-d32b-419c-9bce-5fbedd47151c) | The scale, knobs, aerial and markers. A sticker covers ON-OFF. |
| [Radio A, all of the top](https://images.finncdn.no/dynamic/1600w/item/454612681/b530b073-b415-472d-94fe-5f402fc0a2e7) | Layout and proportions |
| [Radio B, all of the top](https://images.finncdn.no/dynamic/1600w/item/458567104/901d61b0-0b65-441f-9bd6-c2c366c3907a) | **All lettering, ON-OFF too**, and three markers. The volume knob isn't the original. |
| [Radio B, close up of the top left](https://images.finncdn.no/dynamic/1600w/item/458567104/0af74075-ee1f-492e-8521-778ae3caa45e) | ON-OFF, the markers, the aerial pushed in, and how the numbers lie above the strip |
| [Radio B, front](https://images.finncdn.no/dynamic/1600w/item/458567104/6e1d0422-f212-40b5-b1fb-13b0b2b2f387) | Slats, badge, wood |
| [Radio A, back](https://images.finncdn.no/dynamic/1600w/item/454612681/484e23e1-6064-430b-a421-8630e39005f1) | Slats and mains inlet |
| [Another one, the inlet close up](https://images.finncdn.no/dynamic/960w/2024/10/vertical-0/19/7/376/298/467_82da3551-21ed-4e93-99fc-1a0dbe0b7860.jpg) | Its shape and pins |
| [Radio B, left side](https://images.finncdn.no/dynamic/1600w/item/458567104/99124a7d-d310-40ad-872b-6bc41c2cf0e1) and [right side](https://images.finncdn.no/dynamic/1600w/item/458567104/da1b8588-4b36-45c8-b390-b5b4f1ca0097) | Straps, handle, sockets |
| [Radio A, sockets close up](https://images.finncdn.no/dynamic/1600w/item/454612681/f513aeb7-7c57-4076-a0a4-1fcdb7759e5f) | Their order and symbols |
| [Radio A, underside](https://images.finncdn.no/dynamic/1600w/item/454612681/03df515f-0511-4f82-b6c5-12d3f789ecdd) and [close up](https://images.finncdn.no/dynamic/1600w/item/454612681/21a9ec88-1260-4a1f-adef-20ee156d80d2) | Lid, lettering, label |
| [Another one, batteries open](https://images.finncdn.no/dynamic/960w/2024/10/vertical-0/19/7/376/298/467_bef2d8ed-7511-40d9-98e8-bddabc4158cc.jpg) | The compartment, its springs and contacts |
| [A clean one at an angle](https://tandbergista.home.blog/wp-content/uploads/2025/07/tb-tp-43.jpg) | The overall look, and buttons at two heights |
| [Without its front](https://tandbergista.home.blog/wp-content/uploads/2025/07/img_4078-s.jpg) | The loudspeaker, and how the case comes apart |
| [In use, aerial out](https://tandbergista.home.blog/wp-content/uploads/2025/07/img_4169-s.jpg) | The right side |

The [collector's page](https://tandbergista.home.blog/tandberg-tp-43-transistor-radio/) also has the circuit diagram. No drawing with measures was found.

## What we don't know

- **The year.** 1975 from two sources that share so much text that one may be copied from the other. About 1970–1972 from two sellers. As the TP 41 came in 1970 and the 43 took over from it, 1975 is more likely.
- What Tandberg's own manual says about it
- Whether P3 had reached Tromsø by October 1994, and on which frequency
- Whether ON-OFF is down or up when it is on, and how it sounds
- What colour the light in the scale is. A [4 V lamp](https://www.lydshop.no/huldra-3---tandberg/solvsuper-10/tb41-42-3-1) is listed as a spare part for this family.
- How many markers it came with. At least three are on radio B.
- How wide it is, from a source that measured a 43. All rests on the TP 41.
- What Radiomuseum says. It has two pages on this model, but they refused to load, so nothing here is from there.

## Sources

The photos aren't ours, so they are only linked.

| Source | What is there | The exact model? |
| --- | --- | --- |
| [Norsk Radiohistorisk Forening](http://nrhf.no/Tandberg/TR%20Radio/T'TP43.html) | Year, bands, power, loudspeaker, price new (1295 kroner), and the US version | Yes |
| [Ad 454612681](https://www.finn.no/454612681), radio A | Many photos, weight, years | Yes, but the text is a seller's |
| [Ad 458567104](https://www.finn.no/458567104), radio B | Many photos, power, years | Yes, same |
| [Ad 376298467](https://www.finn.no/376298467) | Photos of the inlet and the batteries | Yes |
| [Tandbergista](https://tandbergista.home.blog/tandberg-tp-43-transistor-radio/) | Two versions, the insides, a restoration, photos | Yes |
| [Lydshop](https://www.lydshop.no/huldra-3---tandberg/solvsuper-10/tb41-42-3-1) | Year and price of the TP 41, Modell 42 and TP 43, sizes, spare parts | All three |
| [Electronics Notes](https://www.electronics-notes.com/articles/history/radio-receivers/tandberg-tp41-radio-receiver.php) | **What every control does**, sockets, size | Sister model TP 41 |
| [Electronics Notes, maintenance](http://www.electronics-notes.com/articles/history/radio-receivers/tandberg-tp41-circuit-block-diagram-maintenance.php) | Faults, taking it apart | Sister model TP 41 |
| [Barnebys](https://www.barnebys.com/auctions/lot/tandberg-portable-tp-43-transistorradio-3huu5m9itmm) | Size and weight, not reliable | Yes |
| [NRK, 30 years of P3](https://www.nrk.no/kultur/xl/p3-er-30-ar-1.16572828) | The first day | |
| [NRK, transmitters in Troms](https://www.nrk.no/troms/sender--og-frekvensoversikt-for-troms-fylke.-1.201704) | Frequencies, 2001–2003 | |
| [FM switch-off, 2017](https://eudigitradio.blogspot.com/2017/09/6th-and-final-stage-of-analogue-fm.html) | The last frequencies in Tromsø | |
| [Report on public broadcasting in 1996](https://www.medietilsynet.no/globalassets/publikasjoner/allmennkringkastingsrapporter/allmennkringkastingsrapporten1996.pdf) | P3's coverage, and both its names | |
| [Wikipedia, NRK P3](https://en.wikipedia.org/wiki/NRK_P3) | The first name and logo | |
