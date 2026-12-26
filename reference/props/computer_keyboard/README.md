# The computer's keyboard

| | |
| --- | --- |
| **Our model** | `ComputerKeyboard` in [`scripts/models/computer_keyboard.gd`](../../../scripts/models/computer_keyboard.gd) |
| **In the viewer** | `computer keyboard` |
| **Where it is** | On the desk in the control room, in front of [the computer and its monitor](../desktop_computer/README.md): `_build_computer()` in [`scripts/station.gd`](../../../scripts/station.gd) |
| **What you do with it** | Nothing directly: its keys don't move. The computer takes real key presses in `type()` in [`scripts/console.gd`](../../../scripts/console.gd). |
| **Its sound** | `computer/key` in [`tools/sounds/computer.gd`](../../../tools/sounds/computer.gd), a short soft tone of 0.03 seconds |
| **The real one** | IBM Enhanced Keyboard, "Model M", part number 1391409: Norwegian, 102 keys, as made in the UK in the late 1980s |
| **Its time** | Announced for Europe on 2 April 1987. The game is set on 14 October 1994. |
| **Report from** | 26 December 2026 |

How sure each fact is: **published** means that a source states it, **photo** means that it was measured in a photo, and **guess** means what it says.

## Our model

Take these again after a change to the model:

```sh
godot --path . --windowed tools/viewer.tscn -- --report=computer_keyboard
```

| | |
| --- | --- |
| ![From the front](front.png) From the front | ![From above](above.png) From above |
| ![From the left](from-the-left.png) From the left | ![From the right](from-the-right.png) From the right |
| ![The right side](right-side.png) The right side | ![From behind](back.png) From behind |
| ![The left of the keys](letters-left.png) The left of the keys | ![The middle](letters-middle.png) The middle |
| ![The right, with the lock lamps](letters-right.png) The right, with the lock lamps | ![What is on the front of the keys](front-of-the-keys.png) What is on the front of the keys |
| ![The badge](badge.png) The badge | |

## What it does in the game

- It is only for show. It always has the Norwegian layout, whichever language you play in: a keyboard says where it stands. The words on it are English, as on the real one, and are never translated.
- Num Lock is lit while the computer is on, and dark before that: `computer_on` in [`scripts/station.gd`](../../../scripts/station.gd). The other two lamps are always dark.
- You type on your own keyboard. The catalogue takes only A to Z, which are in the same places on both layouts. Æ, Ø and Å do nothing, and make no sound. No star in `Charts.STARS` needs them.
- If a puzzle ever asks for a sign, such as `/`, `-` or `@`, this keyboard and the player's own may disagree on where it is.

### Where it differs from the real one

- The badge says HELION, like the ones on the computer and the monitor.
- The tilt on its feet is 6°, in the middle of what the real one probably has.
- The colours are darker than the real ones, on purpose, because of the warm lamp.
- The legends on the front of the keys are as dark as the others. Whether they are green on the real one isn't known.
- It is a little older than the computer, and nothing says so in the game.
- Not made: the underside, the clip and recess for the plug, and the grain.

## Why this one

- **Our first model was already one**, but the American one, 1391401.
- **It was sold here.** IBM's announcement of the PS/2 Model 60 for Europe, the Middle East and Africa lists [US English 1391401 and Norwegian 1391409](https://sharktastica.co.uk/resources/docs/pdf/IBM_ZG87-4005_PS2-60_1987_IBM.pdf) among its 15 keyboards. Both were [withdrawn from sale on 29 February 2000](https://sharktastica.co.uk/resources/docs/txt/IBM_ZG00-0190_PSG-Withdrawals_2000_IBM.txt), so either could be new or old in 1994.
- **A Norwegian one has turned up here.** A seller in Sandefjord [listed one with nine photos](https://www.finn.no/recommerce/forsale/item/445852347). It is the best source for the Norwegian version.

### Part numbers

| Part number | What | Fits 1994? |
| --- | --- | --- |
| [1391401](https://sharktastica.co.uk/kb?id=1391401) | US English, 101 keys, detachable coiled cord. Made by IBM in the US and Mexico, and by Lexmark | Yes. Our first model was this one. |
| [1391409](https://sharktastica.co.uk/kb/1391409) | Norwegian, 102 keys, detachable coiled cord. Made by IBM in the UK. FRU numbers [1392007 and 07L9465](https://deskthority.net/wiki/IBM_Part_Numbers) | Yes. **This is our model.** |
| [71G4631](https://sharktastica.co.uk/kb?id=71G4631) | Norwegian, 102 keys, from late 1993. Rubber domes instead of springs, so it doesn't click, and a fixed coiled cord. Made by Lexmark | Yes, the cheaper and newer choice |
| [1395914](https://deskthority.net/wiki/IBM_Part_Numbers) | The smaller Model M2, Norwegian | Not checked. It is another shape. |

### Rejected

- **Tandberg TDV 5000 series.** [Made by Tandberg Data from 1989](https://deskthority.net/wiki/Tandberg_Data_TDV_5000_Series), with Norwegian keys, and some have 20 extra keys for the NOTIS office programs. It is the most Norwegian choice, and would suit a public institution. But it would mean a new model, and the first generation needs its own cord: an ordinary PS/2 cord can damage it. Worth keeping in mind if the user wants something more local than IBM.
- **The rubber-dome 71G4631.** I found no photos of it, and it has no click.

## How the real one works

### Keys and sound

- Under each key is a coil spring that suddenly buckles sideways when you press. It tips a small hammer, which [strikes a plastic membrane and closes the contact](https://deskthority.net/wiki/IBM_buckling_spring). The click comes at the moment the key registers.
- It takes about [65–70 grams](https://deskthority.net/wiki/IBM_buckling_spring) to press a key, and IBM rated them for 25 million presses.
- The Norwegian seller calls the sound ["klikk-klakk"](https://www.finn.no/recommerce/forsale/item/445852347). I found no published loudness or pitch. Our sound is a soft tone, not a click.
- Holding a key repeats it: this is general knowledge about PCs, not from a source I opened.

### Lock lamps

| Lamp | Lit when |
| --- | --- |
| Num Lock | The number pad types digits. When off, its keys do what their second line says: Home, arrows, Ins, Del. |
| Caps Lock | Letters become capitals |
| Scroll Lock | A program decides. Most ignore it. |

The table is from the lettering on the keys and from general knowledge. The computer turns the lamps on and off, not the keyboard.

### Power and cord

- It gets 5 volts from the computer: [the label says +5V](https://www.clickykeyboards.com/wp-content/uploads/2021/10/DSC02268-scaled.jpeg). It has no switch or battery.
- The cord has a round 6-pin plug (PS/2) for the computer, and a [flat metal plug with two clips](https://www.clickykeyboards.com/wp-content/uploads/2021/10/DSC02272-scaled.jpeg) for the keyboard. It comes off without tools.
- IBM packed a [3 metre cord](https://sharktastica.co.uk/resources/docs/pdf/IBM_ZG87-4005_PS2-60_1987_IBM.pdf) with the PS/2 Model 60. Wikipedia gives [1.5 or 3 metres](https://en.wikipedia.org/wiki/Model_M_keyboard).

### How it fails

- The [traces in the membrane break or get dirty](https://deskthority.net/wiki/IBM_buckling_spring), so that some keys stop working.
- The plastic rivets on the inside break. A restorer [replaces all 56 with screws](https://www.clickykeyboards.com/product/1993-ibm-model-m-1391401-made-by-ibm-26-mar-93/).
- Spilt coffee: only [later ones have drain holes](https://deskthority.net/wiki/IBM_Enhanced_Keyboard).
- The cord is unplugged at either end, or one clip has snapped, as on [this one](https://www.clickykeyboards.com/product/1993-ibm-model-m-1391401-manufactured-for-ibm-by-lexmark-21-dec-93/).

### For puzzles

- **The caps come off.** Most have two parts: [a stem that stays, and a cap you can lift off and swap](https://sharktastica.co.uk/wiki/ibm-model-m). So caps can be swapped, missing, or hide a sign under them.
- **Worn or shiny keys** can give away a code. This is an idea, not from a source.
- **Three lamps** can show a number from 0 to 7, or a pattern.
- **The underside** has a label with a part number, a serial number, a date and the initials of three people. It also has a slotted grille with an empty space behind it: [few have a loudspeaker there](https://deskthority.net/wiki/IBM_Enhanced_Keyboard).
- **Under a folded foot**, and under the keyboard itself, there is room for a slip of paper.
- **The same key gives different signs** on the US and the Norwegian layout. A password with `/` or `-` in it comes out differently if the computer expects the other one.

## How the real one looks

### Measures

| Part | Size | How sure |
| --- | --- | --- |
| All of it, width × depth | 492 × 210 mm | [Published](https://deskthority.net/wiki/IBM_Enhanced_Keyboard) by collectors |
| Height, feet folded / out | 30 / 58 mm | Published, same page. It doesn't say where it was measured. |
| Weight | 2.0–2.5 kg; about 2.2 for the second generation | Published, same page |
| Case, back edge / front edge | 35 / 10 mm | Photo, ± 3 mm |
| Between keys, centre to centre | 19 mm | Photo, 1391406, ± 0.3 mm |
| Rim: back / front / sides | 42 / 19 / 18 mm | Photo, ± 2 mm |
| From the function keys to the digits, centre to centre | 38 mm, or two rows | Photo, ± 1 mm |
| Badge | 27 × 18 mm, its middle 55 mm from the left and 20 mm from the back | Photo, ± 2 mm |
| Lamp window | 5.5 × 2 mm | Photo, ± 0.5 mm |
| Label under it | 118 × 57 mm | Photo, 1391406, ± 4 mm |
| Foot, width × length | 20 × 29 mm | Photo, 1391406, ± 4 mm |
| Feet, from the middle of the keyboard | About 223 mm to each side, right in the corners | [Photo of the underside](https://deskthority.net/wiki/images/3/30/IBM_Model_M_1391406_--_bottom.jpg), ± 4 mm |
| Recess for the cord | About 55 mm wide, its middle 115 mm to the left of the keyboard's middle, seen from the front | Photo, ± 5 mm |

The published heights would mean that the feet lift the back by 28 mm, which is a tilt of 7–8°. A foot is only about 29 mm long, and part of that stays inside the case, so I believe somewhat less: 5–8°.

### Layout and lettering of the US one

As in `KEYS` in our script before it became Norwegian, in the commit "Research ten more props". It also has `SysRq` and `Break` on the front of two keys, and `Alt` is [green](https://www.clickykeyboards.com/wp-content/uploads/2022/08/DSC09112.jpeg). The table below has everything that changed.

### Layout and lettering of the Norwegian one

From [IBM's own table of layout 155, Norway](https://public.dhe.ibm.com/software/globalization/keyboards/KBD155.pdf), checked against [the photo from Sandefjord](https://images.finncdn.no/dynamic/1600w/item/445852347/482a9553-8db7-46f8-98ac-1c2997467d60). The two agree on every sign on top of the keys. "Front" is printed small on the side that faces you, and is typed with Alt Gr. In the photos you can see that there is something on the front of these keys, but I can only read `@`, `£` and `$`. The rest are from IBM's table.

**Changed keys in the letter block.** Keys that aren't listed are the same on both: Q to P, A to L, Z to M, `!1`, `%5`.

| Place | US | Norwegian, on top | Norwegian, front |
| --- | --- | --- | --- |
| Digit row, left of 1 | `~` over `` ` `` | `§` over `\|` | |
| 2 | `@` over `2` | `"` over `2` | `@` |
| 3 | `#` over `3` | `#` over `3` | `£` |
| 4 | `$` over `4` | `¤` over `4` | `$` |
| 6 | `^` over `6` | `&` over `6` | |
| 7 | `&` over `7` | `/` over `7` | `{` |
| 8 | `*` over `8` | `(` over `8` | `[` |
| 9 | `(` over `9` | `)` over `9` | `]` |
| 0 | `)` over `0` | `=` over `0` | `}` |
| Right of 0 | `_` over `-` | `?` over `+` | |
| Second right of 0 | `+` over `=` | `` ` `` over `\` | `´` |
| Backspace | `← Backspace` | `←` | |
| Tab | `Tab` and two arrows | Only the two arrows, one above the other | |
| Right of P | `{` over `[` | `Å` | |
| Second right of P | `}` over `]` | `^` over `¨` | `~` |
| Third right of P | `\|` over `\`, 1.5 wide | Gone: Enter is here | |
| Caps Lock | `Caps Lock` on one line | `Caps` over `Lock` | |
| Right of L | `:` over `;` | `Ø` | |
| Second right of L | `"` over `'` | `Æ` | |
| Third right of L | Gone: Enter is here | `*` over `'` | |
| Enter | `↵ Enter`, 2.25 wide, one row | `↵`, two rows high: 1.5 wide above and 1.25 below | |
| Left Shift | `⇧ Shift`, 2.25 wide | `⇧`, 1.25 wide | |
| Between left Shift and Z | Nothing | `>` over `<`, 1 wide. **This is the extra key.** | |
| Right of M | `<` over `,` | `;` over `,` | |
| Second right of M | `>` over `.` | `:` over `.` | |
| Third right of M | `?` over `/` | `_` over `-` | |
| Right Shift | `⇧ Shift` | `⇧` | |
| Right of the space bar | `Alt` | `Alt Gr` | |

- **On the number pad**, the second line, such as `Home`, is paler and greyer than the digit.
- **On the badge**, the whole name climbs to the right, by about 30°. The badge has short straight sides at the top and bottom.
- **The seam** between the shells runs [below the middle](https://deskthority.net/wiki/images/4/49/IBM_Model_M_1391406_--_cable_exit.jpg) of the back. The sides are almost one smooth face, with the seam at their bottom edge.
- **Outside the letter block**, one key differs: the lowest right one of the white keys on the number pad says `,` over `Del`, not `.` over `Del`.
- **The words stay in English:** `Esc`, `Ctrl`, `Alt`, `Insert`, `Delete`, `Home`, `End`, `Page Up`, `Page Down`, `Print Screen`, `Scroll Lock`, `Pause`, `Num Lock`, `Enter` on the number pad, and the three lamps.
- **No euro sign.** IBM's table has one on E, but says that it was added in 2000.
- **The keys to be white:** `<` is white, and the L-shaped Enter grey. On Enter, the narrow part at the left of the upper half is lower than the rest, like the step on Caps Lock.
- The widths above are the usual ones for this layout, checked by eye against the photos of 1391409 and 1391406.

### The badge and the lamp panel

| Version | Badge | Lamp panel | Cord |
| --- | --- | --- | --- |
| [1391401 before about 1992](https://deskthority.net/wiki/images/1/14/1391401.jpg) | Grey letters on a pale oval | Three grey fields in a dark frame | Coiled, detachable |
| [1391401 from about 1992](https://www.clickykeyboards.com/wp-content/uploads/2021/10/DSC02262-scaled.jpeg) (our first model) | Blue letters on a grey oval | The same | Coiled, detachable |
| [1391409 from the late 1980s](https://images.finncdn.no/dynamic/1600w/item/445852347/482a9553-8db7-46f8-98ac-1c2997467d60) | Grey letters on a pale oval, with a thin dark outline | The same | Coiled, detachable |
| [1391406 from 1996](https://deskthority.net/wiki/images/1/11/IBM_Model_M_1391406_--_top.jpg) | Blue letters on a grey oval | One pale field, with the windows above the words | Straight, fixed, at the far right |

I found no Norwegian one from 1992 to 1994. The UK factory changed its design [around 1994](https://deskthority.net/wiki/IBM_Enhanced_Keyboard), so one that new could have either look.

### The underside

From the photos of [a 1391401 from March 1993](https://www.clickykeyboards.com/wp-content/uploads/2023/03/IMG_1251.jpeg) and of the Norwegian one: [foot](https://images.finncdn.no/dynamic/1600w/item/445852347/136240e3-8aab-423c-ad8b-c4ab9348ea20), [other foot](https://images.finncdn.no/dynamic/1600w/item/445852347/6dc47a58-f0cc-4415-bb39-d3fda11f6dda), [cord](https://images.finncdn.no/dynamic/1600w/item/445852347/acf1da2d-3cb0-442b-a3c4-385f054a66e9).

- A large, slightly raised plate, in the colour of the case.
- Along the back: four round, deep screw holes. One of them is in the recess for the cord.
- In the back corners: two feet. Each folds towards the front, into a sloping hollow. They have one height. The end of the foot is rounded, with a groove across it.
- Beside each foot: a small raised square.
- In the front corners: two round, yellowish rubber feet, about 11 mm across.
- Along the front edge: four rectangular slots, where the shells hook together.
- Near one back corner: a loudspeaker grille with upright slots. Seen from below with the back edge up, it is at the left.
- In the middle: the label, in a shallow rectangle.

### The labels, word for word

| US, IBM, 1993 | US, Lexmark, 1993 | Norwegian, late 1980s |
| --- | --- | --- |
| `Part No 1391401` | `Part No. 1391401` | `139140?` in large digits |
| `Fru No 1392090` | `Fru No. 1392090` | `55-0850705` |
| `ID No 7764595` | `ID No. 8889321` | `15-11-198?` |
| `Date 26MAR93` | `Plt. No. F2` | A barcode |
| `Plt No L1-TM` `Model M` | `21-DEC-93` `Model M` | `MANUFACTURED IN UNITED KINGDOM`, underlined |
| `Made in the USA` | `Manufactured for IBM by Lexmark` | `© COPYRIGHT IBM CORPORATION` |
| `IBM`, two approval marks | `©Lexmark Int'l. Inc. 1984` | `BUILT` `TESTED` `INSPECTED` `**` |
| `© IBM Corp. 1984` | `+5V`, two approval marks, `MADE IN USA` | Handwritten initials or numbers under the three words |

[The Norwegian label](https://images.finncdn.no/dynamic/1600w/item/445852347/1bddeef1-66fd-461c-986a-b56c7b0a6bc5) is damaged. The last digit of the part number could be 3 or 9. 1391403 is the [German](https://sharktastica.co.uk/resources/docs/pdf/IBM_ZG87-4005_PS2-60_1987_IBM.pdf) one, and the keys are Norwegian, so I read it as 1391409. The last digit of the year is 8 or 9. `55` is the code of [IBM's factory in Greenock, Scotland](https://sharktastica.co.uk/wiki/ibm-model-m).

### Colours and materials

Sampled from [the Lexmark photo](https://www.clickykeyboards.com/wp-content/uploads/2021/10/DSC02262-scaled.jpeg), which is rather dark, and [the UK one in sunlight](https://deskthority.net/wiki/images/1/11/IBM_Model_M_1391406_--_top.jpg), which is very bright. The real values are in between.

| Part | Lexmark, 1993 | UK, 1996, in the sun |
| --- | --- | --- |
| Case | `#BFBBB8` | `#E9E8E3` |
| White keys | `#CACBC6` | `#FCF9F6` |
| Grey keys | `#A6A39E` | `#DDD8D2` to `#BEBAAF` |
| Lamp panel | `#8B8883`, frame `#3D3D41` | `#C4C4BC`, no frame |
| Lamp window, dark | `#575758` | Not measured |
| Badge | `#93918C`, with light blue letters | `#C8C6C1`, letters `#91A4BF` |

- IBM's name for the colour of the case is [Pearl White](https://sharktastica.co.uk/kb/1391409).
- The case is matt with a fine, leathery grain. The keys are smoother, and get shiny with wear.
- The lettering is [dyed into the plastic](https://sharktastica.co.uk/kb/1391409), so it doesn't wear off.
- The space bar on ones from the UK [often turns yellow](https://deskthority.net/wiki/IBM_Enhanced_Keyboard), because it is another plastic.
- The cord is a darker, greener grey than the case. The plug has IBM embossed on it.

## Photos and drawings

| Link | The exact model? | Good for |
| --- | --- | --- |
| [From above, at an angle](https://images.finncdn.no/dynamic/1600w/item/445852347/482a9553-8db7-46f8-98ac-1c2997467d60) | **Yes, 1391409** | The whole Norwegian layout, the badge and the cord |
| [From the right](https://images.finncdn.no/dynamic/1600w/item/445852347/2f6bab22-133a-4260-9ec8-c20bb1b9e9a4), [from the left](https://images.finncdn.no/dynamic/1600w/item/445852347/c2c54f3d-f15e-4b5e-9737-6362f373e650) | Yes, 1391409 | The shape of Enter; `@`, `£` and `$` on the front of the keys |
| [The label](https://images.finncdn.no/dynamic/1600w/item/445852347/1bddeef1-66fd-461c-986a-b56c7b0a6bc5) | Yes, 1391409 | The lettering |
| [The plug](https://images.finncdn.no/dynamic/1600w/item/445852347/3be25958-8167-445c-896c-455cd2ad69b9) | Yes, 1391409 | Ribs, and IBM on the plug |
| [IBM's layout 155](https://public.dhe.ibm.com/software/globalization/keyboards/KBD155.pdf) | The layout | Drawing with every sign |
| [UK one from straight above](https://deskthority.net/wiki/images/1/11/IBM_Model_M_1391406_--_top.jpg) | Sister, 1391406 | **Best for measures.** The same shapes of keys as the Norwegian one, but other signs, lamp panel and cord |
| [UK one from below](https://deskthority.net/wiki/images/3/30/IBM_Model_M_1391406_--_bottom.jpg), [foot folded](https://deskthority.net/wiki/images/9/9b/IBM_Model_M_1391406_--_foot%2C_lowered.jpg), [foot out](https://deskthority.net/wiki/images/b/b1/IBM_Model_M_1391406_--_foot%2C_raised.jpg) | Sister, 1391406 | Feet. No grille, and no recess for the cord |
| [US one from the front, Dec. 1993](https://www.clickykeyboards.com/wp-content/uploads/2021/10/DSC02262-scaled.jpeg) | Yes, 1391401 | The one that our first model matched |
| [The side](https://www.clickykeyboards.com/wp-content/uploads/2023/03/IMG_1253.jpeg) | Yes, 1391401 | **The profile** |
| [From below](https://www.clickykeyboards.com/wp-content/uploads/2023/03/IMG_1251.jpeg), [label](https://www.clickykeyboards.com/wp-content/uploads/2023/03/IMG_1252.jpeg) | Yes, 1391401 | The underside with grille and recess |
| [The left end, close up](https://www.clickykeyboards.com/wp-content/uploads/2016/02/blue-1391401-005.jpg) | Yes, 1391401 | Badge, Tab, Caps Lock, grain |
| [Opened, with the lamps](https://www.clickykeyboards.com/wp-content/uploads/2022/08/DSC09118.jpeg) | Yes, 1391401, Dec. 1994 | Green lamps, `SysRq` |

## What was decided

Before our model was built, on 26 December 2026: always the Norwegian layout, the look of the late 1980s with a grey badge, and the thinner profile. It is the version that has been photographed in Norway, and an older keyboard on the desk is quite likely.

Ideas that are left: Caps Lock and Num Lock lamps that follow the player's own keys, keys that move when you type (each needs a node of its own, while they now share a mesh), a sharper click with a clack after it, and an underside with a label. A made-up number there must not look like a clue.

## What we don't know

- What a Norwegian one from 1992 to 1994 looked like: which badge, which lamp panel, which cord
- Whether an observatory in Norway had this keyboard. I found only that it was sold here, and one that was for sale here in 2026.
- What colour the small signs on the front of the Norwegian keys are, and `Alt Gr`. They look dark in warm light. They may be green, like `Alt` on the US one.
- The height and the tilt from an official source. IBM's technical manuals for the PS/2 probably have them, but the scans were too large to open or no longer there.
- How far a key goes down, and how loud the click is
- The height of the keys above the case

## Sources

The photos aren't ours, so they are only linked. All were opened on 26 December 2026.

| Source | What is there |
| --- | --- |
| [IBM, layout 155, Norway](https://public.dhe.ibm.com/software/globalization/keyboards/KBD155.pdf) | Every sign on the Norwegian keys. Registered in 1991, revised in 2000 |
| [IBM, announcement ZG87-4005](https://sharktastica.co.uk/resources/docs/pdf/IBM_ZG87-4005_PS2-60_1987_IBM.pdf) | Part numbers for each country, the cord; 2 April 1987 |
| [IBM, withdrawal ZG00-0190](https://sharktastica.co.uk/resources/docs/txt/IBM_ZG00-0190_PSG-Withdrawals_2000_IBM.txt) | When they were taken off the market |
| [FINN, listing 445852347](https://www.finn.no/recommerce/forsale/item/445852347) | Nine photos of a Norwegian one. The listing is inactive, so the photos may disappear. |
| [Admiral Shark's Keyboards, 1391409](https://sharktastica.co.uk/kb/1391409), [1391401](https://sharktastica.co.uk/kb?id=1391401), [71G4631](https://sharktastica.co.uk/kb?id=71G4631) | Details of each part number |
| [Admiral Shark's Keyboards, Model M](https://sharktastica.co.uk/wiki/ibm-model-m) | Labels, caps, factories |
| [Deskthority, IBM Enhanced Keyboard](https://deskthority.net/wiki/IBM_Enhanced_Keyboard) | Size, weight, generations, photos |
| [Deskthority, IBM part numbers](https://deskthority.net/wiki/IBM_Part_Numbers) | The Nordic versions. I read only the first part of this long page. |
| [Deskthority, IBM buckling spring](https://deskthority.net/wiki/IBM_buckling_spring) | How the keys work and fail |
| [Deskthority, Tandberg TDV 5000](https://deskthority.net/wiki/Tandberg_Data_TDV_5000_Series) | The Norwegian alternative |
| ClickyKeyboards: [26 March 1993](https://www.clickykeyboards.com/product/1993-ibm-model-m-1391401-made-by-ibm-26-mar-93/), [21 December 1993](https://www.clickykeyboards.com/product/1993-ibm-model-m-1391401-manufactured-for-ibm-by-lexmark-21-dec-93/), [8 December 1994](https://www.clickykeyboards.com/product/1994-ibm-model-m-1391401-made-for-ibm-by-lexmark-08-dec-94-new/) | Photos of dated US ones, also opened and from below |
| [Wikipedia, Model M keyboard](https://en.wikipedia.org/wiki/Model_M_keyboard) | Lengths of the cord, history |
