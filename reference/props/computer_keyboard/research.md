# The computer's keyboard: research

| | |
| --- | --- |
| **Our model** | `ComputerKeyboard` in [`scripts/models/computer_keyboard.gd`](../../../scripts/models/computer_keyboard.gd) |
| **In the viewer** | `computer keyboard` |
| **Where it is** | On the desk in the control room, in front of the monitor, built in [`scripts/station.gd`](../../../scripts/station.gd) |
| **What you do with it** | Nothing directly: its keys don't move and its lamps don't change. The computer takes real key presses in `type()` in [`scripts/console.gd`](../../../scripts/console.gd). |
| **Its sound** | `computer/key` in [`tools/sounds/computer.gd`](../../../tools/sounds/computer.gd), a short soft tone of 0.03 seconds |
| **The real one now** | IBM Enhanced Keyboard, "Model M", part number 1391401: US English, 101 keys, as made in 1992–1994 |
| **The real one in Norway** | The same keyboard, part number 1391409: Norwegian, 102 keys |
| **Its time** | Both were announced for Europe on 2 April 1987. The game is set on 14 October 1994. |
| **Report from** | 26 December 2026 |

In short: our model is a good copy of a US keyboard. A station in Norway would have had the Norwegian one. It has an L-shaped Enter key, one more key, Æ, Ø and Å, and other signs on many keys.

How sure each fact is: **published** means that a source states it, **photo** means that I measured it in a photo, and **guess** means what it says.

## Why this one

- **It is what the script already says**, and the layout, the lamp panel and the badge match one exact version of it: see [Our model against the real one](#our-model-against-the-real-one).
- **It was sold here.** IBM's announcement of the PS/2 Model 60 for Europe, the Middle East and Africa lists [US English 1391401 and Norwegian 1391409](https://sharktastica.co.uk/resources/docs/pdf/IBM_ZG87-4005_PS2-60_1987_IBM.pdf) among its 15 keyboards. Both were [withdrawn from sale on 29 February 2000](https://sharktastica.co.uk/resources/docs/txt/IBM_ZG00-0190_PSG-Withdrawals_2000_IBM.txt), so either could be new or old in 1994.
- **A Norwegian one has turned up here.** A seller in Sandefjord [listed one with nine photos](https://www.finn.no/recommerce/forsale/item/445852347). It is the best source for the Norwegian version.

### Part numbers

| Part number | What | Fits 1994? |
| --- | --- | --- |
| [1391401](https://sharktastica.co.uk/kb?id=1391401) | US English, 101 keys, detachable coiled cord. Made by IBM in the US and Mexico, and by Lexmark | Yes. This is our model. |
| [1391409](https://sharktastica.co.uk/kb/1391409) | Norwegian, 102 keys, detachable coiled cord. Made by IBM in the UK. FRU numbers [1392007 and 07L9465](https://deskthority.net/wiki/IBM_Part_Numbers) | Yes. **The best choice for Norway.** |
| [71G4631](https://sharktastica.co.uk/kb?id=71G4631) | Norwegian, 102 keys, from late 1993. Rubber domes instead of springs, so it doesn't click, and a fixed coiled cord. Made by Lexmark | Yes, the cheaper and newer choice |
| [1395914](https://deskthority.net/wiki/IBM_Part_Numbers) | The smaller Model M2, Norwegian | Not checked. It is another shape. |

### Rejected

- **Tandberg TDV 5000 series.** [Made by Tandberg Data from 1989](https://deskthority.net/wiki/Tandberg_Data_TDV_5000_Series), with Norwegian keys, and some have 20 extra keys for the NOTIS office programs. It is the most Norwegian choice, and would suit a public institution. But it would mean a new model, and the first generation needs its own cord: an ordinary PS/2 cord can damage it. Worth keeping in mind if the user wants something more local than IBM.
- **The rubber-dome 71G4631.** I found no photos of it, and it has no click.

## Our model against the real one

Compared with a [1391401 made by Lexmark on 21 December 1993](https://www.clickykeyboards.com/product/1993-ibm-model-m-1391401-manufactured-for-ibm-by-lexmark-21-dec-93/), one [made by IBM on 26 March 1993](https://www.clickykeyboards.com/product/1993-ibm-model-m-1391401-made-by-ibm-26-mar-93/), and a [photo from straight above](https://deskthority.net/wiki/images/1/11/IBM_Model_M_1391406_--_top.jpg) of the UK version, 1391406, from 1996.

### What fits

- The size from above, 492 × 210 mm.
- Every key is where it should be, with the right width. The gaps between the blocks are within about 2 mm.
- Which keys are white and which are grey, also F5 to F8 and the white `|\` key.
- The lettering on top of the US keys, including the arrows on Tab, Shift, Enter and Backspace.
- Caps Lock with its low step.
- The curved rows, the sunken deck, and how wide the rim is on all four sides.
- The lamp panel: three grey fields in a dark frame, each with a small window at its lower left. The windows and their places are right. The lamps are [green](https://www.clickykeyboards.com/wp-content/uploads/2022/08/DSC09118.jpeg).
- Blue letters on a grey oval badge, with that lamp panel and a detachable cord. All three are right together for a 1391401 from 1992 to 1994.
- Where the badge sits, and where the cord comes out: about 115 mm to the left of the middle.

### What is wrong

| What | Ours | The real one | How sure |
| --- | --- | --- | --- |
| **Layout, for Norway** | US, 101 keys | Norwegian, 102 keys | Published, and seen in photos |
| Case, height at the back edge | 42 mm | About 35 mm | [Photo of the side](https://www.clickykeyboards.com/wp-content/uploads/2023/03/IMG_1253.jpeg), ± 3 mm |
| Case, height at the front edge | 23 mm | About 10 mm. The front is a thin lip. | The same photo, ± 2 mm |
| Badge, width × height | 35.6 × 18.2 mm, a true ellipse | About 27 × 18 mm, with short straight sides at the top and bottom | Photo, ± 2 mm |
| Name on the badge | Level, with slanted letters | The whole word climbs to the right, by about 30° | Photo |
| Feet, distance from the middle | 200 mm | About 223 mm, right in the corners | [Photo of the underside](https://deskthority.net/wiki/images/3/30/IBM_Model_M_1391406_--_bottom.jpg), ± 4 mm |
| Feet, width | 30 mm | About 20 mm | The same photo, ± 3 mm |
| Tilt on the feet | 4° | Probably 5–8° | Worked out: see [Measures](#measures) |
| Front of Print Screen and Pause | Blank | `SysRq` and `Break`, printed on the side that faces you | Photo |
| `Alt` on the US keys | Black | [Green](https://www.clickykeyboards.com/wp-content/uploads/2022/08/DSC09112.jpeg) | Photo, and [published](https://deskthority.net/wiki/IBM_Part_Numbers) |
| Second line on the number pad, such as `Home` | Black | Paler and greyer than the digit | Photo |
| Seam between the shells | A dark line all the way round, low down | On the back it runs [below the middle](https://deskthority.net/wiki/images/4/49/IBM_Model_M_1391406_--_cable_exit.jpg). The sides are almost one smooth face, and the seam is at their bottom edge. | Photo |
| Underside | A plain plate | See [The underside](#the-underside) | Photo |

The colours in our script are darker than the real ones, on purpose: a comment in it mentions the warm lamp.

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

The table is from the lettering on the keys and from general knowledge. The computer turns the lamps on and off, not the keyboard. Our model has Num Lock lit all the time, and the other two dark. That fits a computer that has started up, but it should be dark when the computer has no power.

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
| Recess for the cord | About 55 mm wide, its middle 115 mm to the left of the keyboard's middle, seen from the front | Photo, ± 5 mm |

The published heights would mean that the feet lift the back by 28 mm, which is a tilt of 7–8°. A foot is only about 29 mm long, and part of that stays inside the case, so I believe somewhat less: 5–8°.

### Layout and lettering of the US one

As in `KEYS` in our script. The only things missing are `SysRq` and `Break` on the front of two keys.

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

- **Outside the letter block**, one key differs: the lowest right one of the white keys on the number pad says `,` over `Del`, not `.` over `Del`.
- **The words stay in English:** `Esc`, `Ctrl`, `Alt`, `Insert`, `Delete`, `Home`, `End`, `Page Up`, `Page Down`, `Print Screen`, `Scroll Lock`, `Pause`, `Num Lock`, `Enter` on the number pad, and the three lamps.
- **No euro sign.** IBM's table has one on E, but says that it was added in 2000.
- **The keys to be white:** `<` is white, and the L-shaped Enter grey. On Enter, the narrow part at the left of the upper half is lower than the rest, like the step on Caps Lock.
- The widths above are the usual ones for this layout, checked by eye against the photos of 1391409 and 1391406.

### The badge and the lamp panel

| Version | Badge | Lamp panel | Cord |
| --- | --- | --- | --- |
| [1391401 before about 1992](https://deskthority.net/wiki/images/1/14/1391401.jpg) | Grey letters on a pale oval | Three grey fields in a dark frame | Coiled, detachable |
| [1391401 from about 1992](https://www.clickykeyboards.com/wp-content/uploads/2021/10/DSC02262-scaled.jpeg) (our model) | Blue letters on a grey oval | The same | Coiled, detachable |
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
| [US one from the front, Dec. 1993](https://www.clickykeyboards.com/wp-content/uploads/2021/10/DSC02262-scaled.jpeg) | Yes, 1391401 | The one that our model matches |
| [The side](https://www.clickykeyboards.com/wp-content/uploads/2023/03/IMG_1253.jpeg) | Yes, 1391401 | **The profile, which our model gets wrong** |
| [From below](https://www.clickykeyboards.com/wp-content/uploads/2023/03/IMG_1251.jpeg), [label](https://www.clickykeyboards.com/wp-content/uploads/2023/03/IMG_1252.jpeg) | Yes, 1391401 | The underside with grille and recess |
| [The left end, close up](https://www.clickykeyboards.com/wp-content/uploads/2016/02/blue-1391401-005.jpg) | Yes, 1391401 | Badge, Tab, Caps Lock, grain |
| [Opened, with the lamps](https://www.clickykeyboards.com/wp-content/uploads/2022/08/DSC09118.jpeg) | Yes, 1391401, Dec. 1994 | Green lamps, `SysRq` |

## Decisions for the user

### 1. US or Norwegian keys?

| | US, as now | Norwegian, always | Follows the language of the game |
| --- | --- | --- | --- |
| **True to the place** | Weak. It could be bought here, but was not the usual choice for people who write Norwegian. | Strong: IBM sold it here, and one has been photographed here | Strong in Norwegian only |
| **Our rule** that labels follow the language, but the computer stays in English | Fits | Fits: a keyboard says where it stands, not which language you play in | Treats a layout as a translation, which it isn't |
| **Work** | None | One new layout, an L-shaped key, small print on the front of keys | Both layouts, and a change when the language changes |
| **For the player** | Matches what US players have | An English player sees Æ, Ø and Å: a detail that says "Norway" | Closest to what each player has |

**I suggest Norwegian, always.**

What it means for typing in the catalogue in `scripts/console.gd`:

- **Nothing breaks.** `type()` uses the player's own keyboard. The prop is only for show, whichever layout it has.
- The catalogue takes only A to Z, and no star in `Charts.STARS` has another letter in its name. A to Z are in the same places on both layouts.
- `_type_name()` ignores Æ, Ø and Å. If a player presses one, nothing happens and there is no sound. If the keys are visible on the prop, should they at least click?
- The computer writes in English on a Norwegian keyboard. That is how it was: the words on the keys are English too.
- If a puzzle ever asks for a sign, such as `/`, `-` or `@`, the prop and the player's own keyboard may disagree on where it is.

### 2. Which look, if Norwegian?

The photographed one has a grey badge, and is from the late 1980s. Ours has a blue one, from 1992 or later. An older keyboard on the desk is quite likely, and it is the version we have proof of. I suggest that look, with the coiled cord that we already have. The name HELION would then be grey instead of blue. It should match the computer and the monitor, which another report covers.

### 3. What should work in the game?

- The Num Lock lamp could be dark until the computer has started, and when it has no power.
- The Caps Lock and Num Lock lamps could follow the player's own keys. This is only for show.
- Keys could move when the player types. This needs one node for each key that can move, and today the keys share meshes to keep them cheap.
- The sound could be a sharper click with a lower clack after it, instead of a tone.
- Turning the keyboard over to read the label would need the underside to be made. A made-up number there must not look like a clue.

### 4. Fix the profile?

The case is too thick, above all at the front: 23 mm against about 10. It shows when you stand up and look from the side. Lowering it moves the deck and the keys too.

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
