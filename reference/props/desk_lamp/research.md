# Research: the desk lamp

| | |
| --- | --- |
| **Our model** | `DeskLamp` in [`scripts/models/desk_lamp.gd`](../../../scripts/models/desk_lamp.gd) |
| **In the viewer** | `desk lamp` |
| **Where it is** | At the left end of the desk in the control room: `_build_clutter()` in [`scripts/station.gd`](../../../scripts/station.gd). Its light is made in the same file. |
| **What you do with it** | Click the shade or the foot, and it goes on or off. It is one of `LIGHTS` in `scripts/station.gd`. |
| **Its sound** | `desk_lamp` in [`tools/sounds/station.gd`](../../../tools/sounds/station.gd): a small knob to turn |
| **The real one** | Luxo L-1 by Jac. Jacobsen A/S, Oslo: the version with a stepped shade and a slotted neck, on Luxo's round table base |
| **Its time** | A museum dates a lamp like this to about 1970–1990. The L-1 itself was made from 1937 or 1938 and was still sold in 1994. |
| **Report from** | 26 December 2026 |

A sprung lamp in grey-beige enamel, with a metre of arm. It is Norwegian, and it was everywhere in offices. Ours is already close in kind, but it is too small, and it has the shade of a much older or a newer L-1.

## Why this one

**The L-1 holds up.** The suggestion was unverified, so this is what speaks for it:

- **It was made in Norway, and still sold in 1994.** The Norwegian museum of technology gives [production in Oslo from 1937 to 2000, the whole time](https://digitaltmuseum.no/011024238981/lampe). The Norwegian encyclopedia says it [started in 1938 as the Luxo 1001, and was later renamed L-1](https://snl.no/Jac_Jacobsen).
- **It was an ordinary office lamp.** Nordiska museet in Stockholm took one in because it is [very common in offices and at desks at home](https://digitaltmuseum.se/021026602796/skrivbordslampa). It was used in the museum itself.
- **Norwegian science had them.** One for sale in Trondheim has two red property labels from [the botanical institute of Norges lærerhøgskole](https://www.finn.no/recommerce/forsale/item/443644959?ci=3). That college [had the name from 1922 to 1984](https://www.ntnu.no/ntnus-historie/rektorer), so the label is from before 1984. An observatory is the same sort of place.
- **It was still well regarded.** It got a [Norwegian design prize for classics in 1993](https://snl.no/Jac_Jacobsen), the year before the game.
- **Ours already has its parts:** arms of paired bars, a pair of springs on each arm, a round foot, a metal shade and a switch on the head.

### Which version

The arm hardly changed, but the shade did. This is put together from photos and catalogues, since no source lists the versions.

| Shade | Seen on | Fits 1994? |
| --- | --- | --- |
| Smooth bell, **no slots** | [Nasjonalmuseet's lamp, dated 1938](https://nasjonalmuseet.no/en/collection/object/OK-1993-0052); the [patent drawing filed in 1954](https://patentimages.storage.googleapis.com/b8/f8/73/cf1b004feaf5ba/US2787434.pdf) | Only as a very old lamp |
| **Stepped: a tall neck with slots, a rounded shoulder, a wide bowl** | [Nordiska museet's, about 1970–1990](https://digitaltmuseum.se/021026602796/skrivbordslampa); used ones all over Norway ([Trondheim](https://www.finn.no/recommerce/forsale/item/443644959), [Vikhammer](https://www.finn.no/recommerce/forsale/item/446670764), [Tananger](https://www.finn.no/recommerce/forsale/item/479066828), [a chrome one](https://www.finn.no/recommerce/forsale/item/455200773)) | **Yes, the best dated. Chosen.** |
| Smooth bell **with slots** | Catalogues from [2005](https://res.cloudinary.com/iwh/image/upload/q_auto,g_center/assets/1/26/Documents/Luxo/classic_task_light_datasheet.pdf) and [about 2006](https://www.crealux.se/arkiv/Crealux_Bordslampor_2006.pdf). A seller dates one sold as an L-2 to [1957–1960](https://www.finn.no/recommerce/forsale/item/469344521), without proof. | Possible. We can't show that it was sold in 1994. |

"About 1970–1990" is the museum's own estimate ("troligen"). A seller dates one with a slotted neck and a wide bowl to [1947–1957](https://www.finn.no/recommerce/forsale/item/302845131), so the shape may be older. That doesn't matter for an old lamp still in use.

### Rejected

| Lamp | Why not |
| --- | --- |
| Anglepoise 1227 (1935) and its two-step foot (1938) | The ancestor, but with [three springs and a stepped base](https://designmuseum.org/design/anglepoise). Jacobsen held [the rights outside the Commonwealth](https://www.bolius.dk/arkitektlampen-hvor-blev-den-af-38469), so a Norwegian office would have the Luxo. |
| Anglepoise 75, 90 and Apex 90 | The right years ([1973 and 1985](https://www.anglepoise.com/eu/about-us/product-timeline/) for the last two), but British, and we found nothing that ties them to Norway. |
| Luxo L-1P | The nearest rival: the same arm with a plain cone, [208 mm wide, for 75 W](https://www.crealux.se/arkiv/Crealux_Bordslampor_2006.pdf). [Common in Norway too](https://www.finn.no/recommerce/forsale/item/439507921), but we found no dated one. |
| Luxo FL-24 | A new office lamp then, [1991–1999](https://digitaltmuseum.no/0210615059138/fl-24-luxo-bordlampe), but plastic and aluminium, and a different thing from ours. |
| Ledu, a Swedish lookalike | Found only as [an undated plastic one](https://storiavintage.com/lighting/swedish-waso-ledu-architect-desk-lamp/). |
| IKEA Tertial | [Came in 1998](https://www.ikea.com/se/en/p/tertial-work-lamp-white-70355455/). Too late. |

## Our model against the real one

Our measures are worked out from the script.

| Part | Ours | The real one | |
| --- | --- | --- | --- |
| Kind of lamp | Foot, two arms, shade | The same | Fits |
| Springs | Two on each arm, one on either side | The same | Fits |
| Bars | Two square ones on each arm, 21 mm apart | Upper arm: two, about 40 mm apart. Lower arm: **three**, one alone and a pair | Wrong on the lower arm |
| Length of the arms | 309 + 348 mm between joints | About 440 + 470 mm | **About 30% too short** |
| Foot | Ø 176 × 42 mm | Ø 215 × 65 mm | **Too small** |
| Mouth of the shade | Ø 173 mm | Ø 170 mm | Fits |
| Height of the shade | 135 mm | About 185–190 mm | Too low |
| Shape of the shade | Smooth bell, short neck | Tall neck, shoulder, wide bowl | **Wrong version** |
| Slots in the neck | 14, 15 mm high | Probably 16–20, about 28 mm high | Too short |
| Joints | Oval plates with two bolts | Folded steel frames with three points each. They keep the shade level. | Wrong |
| Wing nuts | At the foot and the elbow | None seen. Hexagon nuts, and one round knob or cap at the elbow | Wrong |
| Springs, where | In the middle of each arm, parallel to it | Slanting, from a horn on the frame to a pin on the bar, in the end of the arm nearest the foot | Wrong |
| Flex | Outside, along the arms | Inside the bars. It shows as a loop at the shade and one at the elbow, and comes out at the foot. | Wrong |
| Flex, colour | Black | Cream or white on the stepped ones | Wrong |
| Switch | A black knob on top, off centre | On top in the middle, or on the side of the neck | Close |
| Colour | Dark green | Grey-beige, cream or white. [A bright green one](https://nasjonalmuseet.no/en/collection/object/OK-1993-0052) exists from 1938. | Not seen |
| Inside of the shade | Light grey-beige | White or pale grey | Fits |
| Lettering | None | Pressed into the bottom frame | Missing |

## How the real one works

### Moving it

- **It stays where you leave it.** Each arm is a parallelogram: two bars held by frames at both ends. The springs [balance the weight completely](https://patents.google.com/patent/US2787434A/en), so it moves easily and then rests.
- **The shade keeps its angle** when you move the arms. That is what the parallelograms are for.
- **What turns:** the whole lamp on a pin in the foot, both arms up and down, and the shade about two axes at right angles.
- **The shade can't go all the way round.** A pin [stops it before a full turn](https://patents.google.com/patent/US2787434A/en), which saves the wires.
- **One screw** at the shade sets how stiffly it turns, about both axes. It takes a screwdriver.
- **The foot is separate.** The lamp has a steel pin that drops into a hole in the foot or in a table clamp. [This photo](https://images.auctionet.com/thumbs/large_item_2553223_d2a9a5cf6e.jpg) shows them apart. The clamp came with it in the 2006 catalogue, and [the foot was an extra](https://www.crealux.se/arkiv/Crealux_Bordslampor_2006.pdf).

### Switch, bulb and power

- **Two states:** on and off. No dimmer and no lamp that shows it.
- **The switch sits on the shade** and differs from lamp to lamp:
  - a small pale button or stem [on top in the middle](https://digitaltmuseum.se/021026602796/skrivbordslampa), on the museum's. A seller calls the one on top a [twist switch](https://www.finn.no/recommerce/forsale/item/479066828).
  - a white key to turn [on the side of the neck](https://www.finn.no/recommerce/forsale/item/443644959?ci=8), on the one from Trondheim
- **The bulb** is an ordinary one with an E27 screw, [60 W at most](https://www.crealux.se/arkiv/Crealux_Bordslampor_2006.pdf), 720 lumens in the catalogue of about 2006. A [2005 sheet](https://res.cloudinary.com/iwh/image/upload/q_auto,g_center/assets/1/26/Documents/Luxo/classic_task_light_datasheet.pdf) also says 60 W. We have no rating from before 1994.
- **Power** comes from the wall. The museum's has [an earthed plug](https://digitaltmuseum.se/021026602796/skrivbordslampa). Nothing in it can work without mains power.
- **Sound:** we found no recording. A short click with a slight ring of thin metal is a guess, and it is what the game has.

### How it fails

- **The switch wears out or goes missing.** One was sold with [the switch gone and a home-made one on the flex](https://www.finn.no/recommerce/forsale/item/446670764). That leaves [an empty hole in the shade](https://www.finn.no/recommerce/forsale/item/446670764?ci=6).
- **The shade droops** when the screw is loose. This follows from the patent.
- **The enamel chips** at the rim and the edges, the steel pin loses its paint, and the flex [yellows and gets dirty](https://www.finn.no/recommerce/forsale/item/446670764?ci=2).
- A blown bulb, a loose bulb and a pulled plug all look the same: nothing happens when you press.

### For puzzles

- **Property labels.** The Trondheim lamp has [one on the frame](https://www.finn.no/recommerce/forsale/item/443644959?ci=3) and [one on the clamp](https://www.finn.no/recommerce/forsale/item/443644959?ci=4): red with black print, and a cream box for a number. The number on the frame seems to end in "10", but a bar covers part of it. Two parts with their own numbers can be made to match, or not.
- **What it points at.** The shade stays where it is left, so it can point to a place on the desk or the wall. Someone set it that way.
- **Places to write or hide something:** inside the rim, where the maker's label goes; under the foot; the slots; and the hole in the foot under the pin.
- **Light through the slots** throws a ring of stripes on the wall and the ceiling.
- **It is only a light,** with no memory, code or settings.

## How the real one looks

### Measures

The estimates are ours, from [Nordiska museet's photo](https://ems.dimu.org/image/032yhz3fdMyw?dimension=1200x1200), scaled by its 170 mm shade. The lamp stands at a slight angle, so they may be off by 5–10%, and by 20% for the smallest parts.

| Part | Size (mm) | From |
| --- | --- | --- |
| Height with the arms straight up | 1070 | Published, [Nordiska museet](https://digitaltmuseum.se/021026602796/skrivbordslampa) |
| Mouth of the shade | Ø 170 | Published, the same |
| Table clamp, height | 130 | Published, the same |
| Arm length | 1040 | Published, [catalogue of about 2006](https://www.crealux.se/arkiv/Crealux_Bordslampor_2006.pdf). A shop has [about 1000](https://www.scandinavianobjects.com/somaterial/luxo_l1/luxo-l1-desk-lamp-jac-jacobsen.html). |
| Foot, Ø × height | 215 × 65 | Published for the foot [sold today](https://www.manufactum.com/luxo-l-1-floor-to-table-lamp-a219931/). An auction measured [Ø 210](https://www.rekomoauctions.se/sv-SE/inventories/979). |
| Foot, weight | 5.7 kg | Published, [the foot sold today](https://www.manufactum.com/luxo-l-1-floor-to-table-lamp-a219931/) |
| Lower arm, between joints | 440 | Estimate |
| Upper arm, between joints | 470 | Estimate |
| Between the bars of the upper arm | 40 | Estimate |
| Bars, width | 8–9 | Estimate |
| Shade, height without the switch | 185–190 | Estimate |
| Neck: height, Ø at the top, Ø at the slots | 90, 50, 60 | Estimate |
| Shoulder: height, Ø | 30, 95 | Estimate |
| Bowl, height | 65 | Estimate |
| Slots, height × width | 28 × 3 | Estimate |
| Slots, centre to centre | 10–12 | Estimate |
| Upper springs, length with hooks | 200 | Estimate |
| Lower springs, length with hooks | 160 or more | Estimate, seen at an angle |
| Springs, Ø | 11 | Estimate |
| Upper pin of the upper springs, from the elbow | 215 | Estimate |
| Button on top, Ø × height | 6 × 15 | Rough estimate |

For comparison, the later smooth shade is [160 mm wide and 170 mm high](https://www.crealux.se/arkiv/Crealux_Bordslampor_2006.pdf), or [155 × 170](https://www.scandinavianobjects.com/somaterial/luxo_l1/images/3.jpg) in another drawing.

### Parts, from the bottom

- **Foot:** a low, wide dome with an upright edge, and a short cone in the middle with the hole for the pin. The one sold today is [cast iron and powder-coated steel](https://www.manufactum.com/luxo-l-1-floor-to-table-lamp-a219931/). [Close-up of a dented one](https://rekomo.media.skeleton.bbys.io/979-itemimages/979d_med.jpeg).
- **Collar:** a pale ring between the foot and the frame.
- **Bottom frame:** folded sheet steel, with a black or bare steel pin below, a horn that sticks out and up for the lower springs, and the maker's mark on its side. The flex comes out at the back through a small grommet.
- **Lower arm:** one bar at the back and a pair in front, with a crosswise pin for the springs.
- **Elbow:** a V-shaped steel plate on each side, with hexagon nuts, and a horn for the upper springs. On one side is a round part about 25 mm wide: [a shiny domed cap](https://www.finn.no/recommerce/forsale/item/479066828?ci=8) or [a black knurled knob](https://a.1stdibscdn.com/midcentury-luxo-l-1-articulated-chrome-desk-task-lamp-circa-1960s-for-sale-picture-8/f_12802/f_422169121731011193530/Vintage_midcentury_LUXO_Pixar_articulating_lamp_desk_chrome_laboratory_circa_1960_1970_8_master.jpg).
- **Upper arm:** two bars. The springs run from the horn at the elbow to a pin through the lower bar.
- **Springs:** bright steel, wound tight, with hooked ends on slotted screws or pins. [Close-up](https://www.finn.no/recommerce/forsale/item/443644959?ci=4).
- **Top frame:** a V like the one at the elbow. The [stem of the shade](https://www.finn.no/recommerce/forsale/item/443644959?ci=6) goes into it, through a black block with a bent spring around it.
- **Shade:** a tall, slightly tapered neck with a rounded top, slots in its lower half, a rounded shoulder and a wide bowl with a rolled rim. The stem and the flex go into the neck on the same side. In the US sheet of 2005, all shades are [spun aluminium](https://res.cloudinary.com/iwh/image/upload/q_auto,g_center/assets/1/26/Documents/Luxo/classic_task_light_datasheet.pdf). The museum says ["plåt"](https://digitaltmuseum.se/021026602796/skrivbordslampa), sheet metal.
- **Inside:** a black lampholder deep in the neck, so that only the end of the bulb is down in the bowl. [Seen from below](https://www.finn.no/recommerce/forsale/item/479066828?ci=10).
- **Plug:** round and white, with two pins.

### Lettering

| Where | What it says | Seen on |
| --- | --- | --- |
| Bottom frame, pressed in | `LUXO` in a diamond, `LAMP` in a cut-off diamond below it, and `L-1` under that | [Vikhammer](https://www.finn.no/recommerce/forsale/item/446670764?ci=2), [Tananger](https://www.finn.no/recommerce/forsale/item/479066828?ci=6). The museum's says the [same words](https://digitaltmuseum.se/021026602796/skrivbordslampa). |
| Bottom frame, on others | `LUXO` in a rounded box, with the line of the X running up over the O | [A chrome one, undated](https://a.1stdibscdn.com/midcentury-luxo-l-1-articulated-chrome-desk-task-lamp-circa-1960s-for-sale-picture-3/f_12802/f_422169121731011193795/Vintage_midcentury_LUXO_L_1_designed_by_Jac_Jacobsen_Norway_Pixar_articulating_lamp_desk_chrome_laboratory_circa_1960_1970_3_master.jpg) |
| Top frame, pressed in | `U.S.Pat.No.2787434` | [Trondheim](https://www.finn.no/recommerce/forsale/item/443644959?ci=6) |
| Middle joint | `PATENT PENDING` | [Tananger](https://www.finn.no/recommerce/forsale/item/479066828), from the seller's text |
| Property label | `BOTANISK INSTITUTT` / `NORGES LÆRERHØGSKOLE` | [Trondheim](https://www.finn.no/recommerce/forsale/item/443644959?ci=4) |
| Early lamps | `Luxo 1001 Patent Typ 95439`, and a plate: `JAC.JACOBSEN A/S OSLO TLF 335280` | [Museum of technology](https://digitaltmuseum.no/011024238981/lampe) |
| Label inside a later shade | `LUXO`, `TYPE L-1`, `Max 60W E27 IAA`, `0.5m`, and approval marks with CE and a crossed-out bin | [Auction photo](https://images.auctionet.com/thumbs/large_item_2553223_cd038dedda.jpg). On the smooth shade only, so **don't copy it** for 1994. |

### Colours

Sampled from the museum's photo, which is dimly lit. The real paint is lighter.

| Part | Value |
| --- | --- |
| Shade: neck, shoulder, dark side of the bowl | `#827B68`, `#837C68`, `#76715B` |
| Shade, light side of the bowl | `#A19A86` |
| Bottom frame | `#8D8673` |
| Clamp, in shadow | `#6D6859` |

Judging by eye, the used Norwegian ones run from cream to warm light grey. The paint is smooth and half glossy. Springs, nuts and pins are bare steel, and the flex is cream.

## Photos and drawings

| Link | The exact model? | Good for |
| --- | --- | --- |
| [Nordiska museet, large photo](https://ems.dimu.org/image/032yhz3fdMyw?dimension=1200x1200) | **Yes**, on a clamp | Proportions, shade, colour. The main reference. |
| [Trondheim, 8 photos](https://www.finn.no/recommerce/forsale/item/443644959) | Yes, with a side switch | Close-ups of frames, springs, stem, labels, clamp, and the shade [inside](https://www.finn.no/recommerce/forsale/item/443644959?ci=7) and [out](https://www.finn.no/recommerce/forsale/item/443644959?ci=8) |
| [Vikhammer, 7 photos](https://www.finn.no/recommerce/forsale/item/446670764) | Yes, switch missing | [The mark](https://www.finn.no/recommerce/forsale/item/446670764?ci=2), [the slots](https://www.finn.no/recommerce/forsale/item/446670764?ci=6), [side view](https://www.finn.no/recommerce/forsale/item/446670764?ci=5) |
| [Tananger, 10 photos](https://www.finn.no/recommerce/forsale/item/479066828) | Yes | Lit, [from below](https://www.finn.no/recommerce/forsale/item/479066828?ci=10), [the elbow](https://www.finn.no/recommerce/forsale/item/479066828?ci=8), [the shade](https://www.finn.no/recommerce/forsale/item/479066828?ci=9) |
| [Cream one on a foot, 5 photos](https://www.rekomoauctions.se/sv-SE/inventories/979) | Later smooth shade | **The foot** and how the lamp sits on it; [from above](https://rekomo.media.skeleton.bbys.io/979-itemimages/979e_med.jpeg) |
| [Chrome one on a foot, 7 photos](https://auctionet.com/sv/2553223-luxo-bordslampa-type-l-1) | Later smooth shade | [All of it](https://images.auctionet.com/thumbs/large_item_2553223_2de196b9d8.jpg), [foot and flex](https://images.auctionet.com/thumbs/large_item_2553223_49b0e1b294.jpg), taken apart |
| [Chrome one, 11 photos](https://www.1stdibs.com/furniture/lighting/table-lamps/midcentury-luxo-l-1-articulated-chrome-desk-task-lamp-circa-1960s/id-f_42216912/) | Same arm, other shade and a flatter foot | The sharpest close-ups of the bottom frame and the elbow |
| [Drawing with a foot](https://www.scandinavianobjects.com/somaterial/luxo_l1/images/3.jpg) | Later smooth shade | Front and side, with measures |
| [Patent, page 1](https://patentimages.storage.googleapis.com/b8/f8/73/cf1b004feaf5ba/US2787434.pdf) | Same arm, early shade | How the bars, frames, springs and shade joint go together |
| [Nasjonalmuseet, 1938](https://ms01.nasjonalmuseet.no/iip/?iiif=/tif/163942.tif/full/1600,/0/default.jpg) and [museum of technology](https://ems.dimu.org/image/042sA3duEY1K?dimension=1200x1200) | Early version | What to avoid; the early switch on the side |

Beware of [this brown lamp](https://www.1stdibs.com/furniture/lighting/table-lamps/1970s-jac-jacobsen-l-1-architects-task-lamp-luxo-norway/id-f_47098122): it is sold as an L-1 of the 1970s, but has round plastic joints and a square foot, like no L-1 above.

## Decisions for the user

1. **The stepped shade?** It is the best dated and the most typical in Norway, but it changes the outline of the lamp. The smooth bell we have is the more famous shape. Recommended: stepped.
2. **The colour.** Dark green isn't seen on any L-1 we found. Grey-beige is right, but the phone is beige too. Recommended: grey-beige, or keep green as an older lamp, repainted.
3. **Full size?** The real arm is about 40% longer than ours. The boxes to click, the light and the look of the desk are all set for the small one. It can be folded, so that the shade stays where it is now.
4. **Foot or clamp?** Both are real. The foot is what we have, and it hides nothing. All the stepped ones we found have a clamp, or have lost it.
5. **Which switch?** On top in the middle, or a key on the side of the neck. The sound we have is of a knob to turn, so the key fits it best.
6. **What should work?** On and off is all the real one does. Moving the arm or the shade by hand would be the natural next step, and is a lot more work.
7. **A property label?** It fits an observatory well. Its number must not look like a code, unless it is one.
8. **The name.** Following our rules, the mark should be a made-up maker in a diamond, not Luxo.

Nothing here clashes with the story. The lamp needs mains power, so it should go out in a power cut.

## What we don't know

- When the shade changed, and which shades were in the catalogue in 1994. We found no Luxo catalogue from before 2005.
- Whether the foot looked the same before 1994. All our measures of it are from newer ones, and we found no photo of a stepped L-1 on a foot.
- What the label inside the shade said then. The one in Tananger has [small print at the rim](https://www.finn.no/recommerce/forsale/item/479066828?ci=10) that can't be read.
- What the underside of the foot looks like, and the length of the flex. The US sheet says [at least 6 feet](https://res.cloudinary.com/iwh/image/upload/q_auto,g_center/assets/1/26/Documents/Luxo/classic_task_light_datasheet.pdf), about 1.8 m.
- How many slots there are all the way round, and how the switch sounds
- Whether an observatory in Norway had one
- How many were made: [over 25 million](https://snl.no/Jac_Jacobsen) sold, or [88 million units](https://digitaltmuseum.no/011024238981/lampe) according to a marketing manager. Sources also differ between 1937 and 1938 for the design.

## Sources

The photos aren't ours, so they are only linked. Sale pages may disappear.

| Source | What is there | How good |
| --- | --- | --- |
| [Nordiska museet, NM.0332281+](https://digitaltmuseum.se/021026602796/skrivbordslampa) | The chosen version: date, measures, mark, use in offices | Museum; the date is an estimate |
| [Norsk Teknisk Museum, NTM 27802](https://digitaltmuseum.no/011024238981/lampe) | Years of production, early lettering | Museum |
| [Nasjonalmuseet, OK-1993-0052](https://nasjonalmuseet.no/en/collection/object/OK-1993-0052) | The first version, 1938 | Museum |
| [Store norske leksikon](https://snl.no/Jac_Jacobsen) | History, names, prizes | Encyclopedia |
| [US patent 2,787,434](https://patents.google.com/patent/US2787434A/en), filed 1954 | How the arm and the shade joint work | First-hand |
| [Luxo US sheet, 2005](https://res.cloudinary.com/iwh/image/upload/q_auto,g_center/assets/1/26/Documents/Luxo/classic_task_light_datasheet.pdf) | Materials, bulb, measures | First-hand, but later and for the US |
| [Luxo catalogue at Crealux, about 2006](https://www.crealux.se/arkiv/Crealux_Bordslampor_2006.pdf), pages 26–29 | L-1 and L-1P: measures, bulb, colours, accessories | First-hand, but later |
| [Manufactum](https://www.manufactum.com/luxo-l-1-floor-to-table-lamp-a219931/) | Measures and weight of the foot | Shop, today |
| FINN: [Trondheim](https://www.finn.no/recommerce/forsale/item/443644959), [Vikhammer](https://www.finn.no/recommerce/forsale/item/446670764), [Tananger](https://www.finn.no/recommerce/forsale/item/479066828) | Photos of the chosen version in Norway | Good photos; the sellers' dates are guesses |
| [Bolius](https://www.bolius.dk/arkitektlampen-hvor-blev-den-af-38469), [Design Museum](https://designmuseum.org/design/anglepoise), [Anglepoise](https://www.anglepoise.com/eu/about-us/product-timeline/) | The Anglepoise, and the rights | Second-hand on Luxo |
| [NTNU](https://www.ntnu.no/ntnus-historie/rektorer) | When the college on the label had that name | First-hand |
