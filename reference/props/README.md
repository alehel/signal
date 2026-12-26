# Reports on period props

What the real things were like that our models are made after: how they look, how they work, and what isn't known. Look here before you change one of these models, or design a puzzle around one.

| Report | Our model | The real one |
| --- | --- | --- |
| [Office phone](telephone/README.md) | `scripts/models/telephone.gd` | Ericsson DBC 661, early 1990s |
| [Matrix printer](printer/README.md) | `scripts/models/printer.gd` | Epson LQ-570, 1991 |
| [Small car](hatchback/README.md) | `scripts/models/hatchback.gd` | Mazda 323 1.3 LX, 1986 |
| [Cassette player](cassette_player/README.md) | `scripts/models/cassette_player.gd` | Sony Walkman WM-EX102, 1994 |
| [Coffee maker](coffee_maker/README.md) | `scripts/models/coffee_maker.gd` | Moccamaster KB 741, 1970s to today |
| [Radio](radio/README.md) | `scripts/models/radio.gd` | Tandberg Portable 43, 1975 |
| [Office chair](office_chair/README.md) | `scripts/models/office_chair.gd` | HÅG Credo 3000, 1992 |
| [Desk lamp](desk_lamp/README.md) | `scripts/models/desk_lamp.gd` | Luxo L-1 with the stepped shade, about 1970–1990 |
| [Computer and monitor](desktop_computer/README.md) | `scripts/models/desktop_computer.gd`, `scripts/models/monitor.gd`, `scripts/models/computer_speaker.gd` | IBM PS/ValuePoint 466DX2/D, 1993, with a Sony Multiscan 17sf and Yamaha YST-M10 speakers, 1994 |
| [Computer keyboard](computer_keyboard/README.md) | `scripts/models/computer_keyboard.gd` | IBM Model M 1391409, Norwegian, late 1980s |
| [Receiver rack](receiver_rack/README.md) | `scripts/models/receiver_rack.gd` | The racks at Jodrell Bank, with units by HP, Tektronix, Exabyte, Trompeter and K&L, 1976 to the early 1990s |
| [Fuse box](fuse_box/README.md) | `scripts/models/fuse_box.gd` | Norwegian steel cabinet with UZ (Diazed) porcelain fuses and an AEG B11HS1 meter, 1968 |
| [Hot water tank](water_heater/README.md) | `scripts/models/water_heater.gd` | OSO 16R 200, 1980s to 1991 |
| [Washing machine](washer/README.md) | `scripts/models/washer.gd` | Miele W 723 Hydromatic, 1988 |
| [Engine heater timer](engine_heater/README.md) | `scripts/models/engine_heater.gd` | Diehl day timer for damp rooms, Clas Ohlson 32-677, 1986–1995, with a cable of 1994 |
| [Estate car](estate_car/README.md) | `scripts/models/estate_car.gd` | Volvo 240 GL estate, 1988 |
| [Terrain car](terrain_car/README.md) | `scripts/models/terrain_car.gd` | Isuzu Trooper, long with three doors, 1985 |

There are two steps, which can be done in separate conversations: [research](#researching-a-prop), which ends in a report, and [building](#building-from-a-report), which ends in a model with its report here. "Research a fax machine for the game" or "build the prop from this report" is enough to ask for either.

## Researching a prop

The aim is to know everything about the real thing that a model and its puzzles could need, with enough photos to build it in 3D. Search hard, in every nook and cranny: one good source is not enough.

**Choose the thing.** If only a kind is given ("a fax machine"), find an exact make and model that a radio observatory in Norway could have had on 14 October 1994, and that is well documented. Say why that one. If the model is given, check that it fits, and say so if it doesn't.

**Look in many places:**

- Manuals for users, installers and repairs, brochures, and descriptions of the system it belongs to
- Museums, collectors, prop houses, and old and new sales listings, which often show the back and the underside
- Forums, old web pages and the Internet Archive, videos, patents, and approval records
- Other languages, Norwegian, Swedish and German above all, and the other names it was sold under
- Sister models, where the exact one isn't shown. Say what differs.

**Find out:**

| About | What |
| --- | --- |
| What it is | Maker, model, other names, years, what it was used for and with, whether it was used in Norway |
| Photos and drawings | The front, the back, both sides, above, below, at an angle, close up, opened, and in use. For each: a link, whether it is the exact model, and what it is good for |
| Measures | All of it, and every part you can see. Scale from photos and drawings what isn't published |
| Layout | Every key, lamp, socket and label: where it is, and exactly what it says |
| Parts | Shapes, seams, what moves and how far, cords and plugs |
| Colours and materials | Values sampled from photos, gloss, grain, how it ages |
| How it works | What each control does, every state it can be in, what lamps and displays show then, what it sounds like, what powers it, and how it fails |
| For puzzles | Codes, orders, settings and memories, and places to write or hide something |

**Be honest about it:**

- Open the sources, and link each fact to where it is from. Don't fill gaps from memory.
- Say what is published, what is measured from a photo, and what is a guess, and how far off it may be.
- Where sources disagree, give both.
- List what you couldn't find.
- Link to photos and manuals instead of copying them.

Follow the parts of [the phone's report](telephone/README.md) about the real thing: how it works, how it looks, what we don't know, and the sources.

## Building from a report

1. **Read** the report, and look at its photos yourself. Look at our current model, if there is one, and find everything in the game that uses it.
2. **Ask** what only the user can decide, before you build. How much of it should work in the game is always one of them. Also ask if the report clashes with the story or a puzzle.
3. **Build** the model in `scripts/models/`, or replace the current one, with its look and what it does based on the report. Unless the user says otherwise:
   - The maker and the name are made up, like Helion and SAMBAND.
   - Labels and displays follow the language of the game, with the Norwegian in `locale/nb.po`. The computer, what it prints and the equipment stay in English.
   - Times and dates fit the evening of 14 October 1994, and the clock on the wall.
   - What the current model does in the game goes on working.
   - Names and numbers on it don't give away a puzzle, or clash with one.
4. **Look** at it in the viewer and where it stands in the game, in both languages, next to the photos of the real one. Then run the smoke test in the main README.
5. **Store the report** in a folder here with the name of the model's script, as its `README.md`. Arrange it like [the phone's](telephone/README.md):
   - The table at the top: the script of our model, its names in the viewer, where it is in the game, and what the real one is.
   - **Our model:** the pictures, and the command that takes them.
   - **What it does in the game**, and where it differs from the real one.
   - **How the real one works:** the material for puzzles.
   - **How the real one looks:** measures, parts and colours.
   - **What we don't know**, and **Sources**.
6. **Take its pictures.** Add them to `REPORTS` in `tools/viewer.gd`: from the front, above, both sides and the back, and one of each state it can be in. Then run the viewer with `--report=NAME`, and look at them.
7. **Point to it:** add a line to the table at the top of this page, and name the report in the comment at the top of the model's script.
