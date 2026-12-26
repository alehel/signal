# Signal

You are a radio astronomer on the night shift, some time in the 1990s. You are up on the roof, looking at the stars, when the phone rings below. You go down and answer: hobbyists on a bulletin board all hear the same thing, and you are the one with the big dish. You read what they know, work out where to look, and steer the dish until you have it. Something on your monitor is glowing. There are no instructions. Tap it, and it starts teaching you its language: first counting, then sums, then true and false, then "I" and "you".

When you can read it, it starts sending pictures. They show its home world, and then the swarm that ate it: "home + them = 0". They show the chain of stars the swarm has moved along, every world going dark, and the beacon left behind to warn whoever is next. Your world is at the end of that chain. The last thing it asks you is "your home + them = ?". You are too late: they are already there. The carrier drops, the monitor switches off, and from the roof you watch the world end.

Built with Godot 4.8 for computers: the desktop and the web (it uses the Compatibility renderer, which the web needs). It isn't made for phones or tablets. Everything is drawn and synthesised in code (most sounds ahead of time, see [The sounds](#the-sounds)), except for the handwriting, which is a font made from real handwriting, and the photos on the walls: those are real too, and `photos/CREDITS.md` says whose they are.

## Running it

Open the folder in Godot 4.8 and press Play, or:

```sh
godot --path .
```

Debug flags go after `--`:

| Flag | What it does |
| --- | --- |
| `--autoplay` | Plays the whole thing by itself, answering one question wrong on purpose to exercise the "explain again" path. Quits at the end. |
| `--fast` | Runs at 4× speed. |
| `--returning` | Starts as a returning visitor. (Otherwise the real save in `user://signal.cfg` decides this.) |
| `--chapter=N` | Starts at chapter N (0 to 8), as if resuming a save. Handy for testing a later chapter. Any chapter, including 0, skips the menu and the intro. |
| `--until=N` | Stops after chapter N. With `--chapter`, this plays just a part of the story. |
| `--shots=DIR` | Saves screenshots of key moments to `DIR`. Needs a real renderer, so it doesn't work with `--headless`. |
| `--lang=CODE` | Plays in this language, `en` or `nb`. Without it, `--autoplay` is in English. |
| `--crt-overlay` | Uses the cheap version of the CRT effect, drawn over the picture instead of reading the screen back. |

A full smoke test takes a few seconds, as `--fixed-fps` doesn't wait for real time:

```sh
godot --headless --fixed-fps 30 --path . -- --autoplay
```

To see how something in the station looks, before and after a change, take pictures of it. The places to take them from are `VIEWS` in `tools/shoot.gd`:

```sh
godot --path . --windowed --resolution 64x64 --fixed-fps 10 --disable-vsync --script tools/shoot.gd -- --out=shots --only=washer,basin
```

Two more tools go with the speed of the 3D rooms. The first times the views, the second checks that nothing goes missing from the picture because the station thought that it was out of sight:

```sh
godot --path . --windowed --resolution 64x64 --disable-vsync --script tools/bench.gd -- --size=1280x800
godot --path . --windowed --resolution 64x64 --disable-vsync --script tools/check_sight.gd -- --count=60 --seed=1 --out=shots
```

Run nothing else while you measure. `--size=3840x2160 --copies=2` is for a big screen, and `--quality=low` or `medium` for the choices in the settings.

## Building it

To make versions to pass on, install Godot's export templates (**Editor > Manage Export Templates**), and then:

```sh
mkdir -p build/mac build/windows build/linux
godot --headless --path . --export-release macOS
godot --headless --path . --export-release Windows
godot --headless --path . --export-release Linux
```

They end up in `build/`. On Linux, `tools/make_flatpak.sh` wraps the last one in a flatpak. The Mac and Windows versions aren't signed by a known developer, so both systems warn about them if they were downloaded.

## Looking at the models

There are no model files: everything in the station is built in code when the game starts. Things in `scripts/models/` can be looked at one at a time, without the station around them:

```sh
godot --path . --windowed tools/viewer.tscn
```

In the editor, open `tools/viewer.tscn` and press F6. Drag to turn it, hold Shift or use the right button to move it, and zoom with the wheel. **F** puts all of it in view. The panel also has three kinds of light, of which **room** is like the ceiling lights in the game, and says how many triangles and meshes the model has. To save a picture instead:

```sh
godot --path . --windowed tools/viewer.tscn -- --model=toilet --light=room --turn=30 --shot=toilet.png
```

Some models are made after a real thing, and have a report on it in [`reference/props/`](reference/props/README.md), with pictures of our model. After a change to one of those, take the pictures again:

```sh
godot --path . --windowed tools/viewer.tscn -- --report=telephone
```

A model gets a `Workshop` in `_init()`, and `build(n)` makes it on the node `n`, around its own origin: on the floor at y = 0, and with its back to a wall at z = 0 if it stands against one. The script of the room says where it goes. For a new one, add a line to `MODELS` in `tools/viewer.gd`. Most things haven't been moved to a script of their own yet, and are still built in the script of their room.

## Window and controls

The layout has a 1280×720 design size and stretches to fill the window. The game itself is played on the monitor's 4:3 screen, which is nearly as high as the window, with a little of the bezel above and below (`FILL` in `scripts/glass.gd` says how much). On a wider window you see the monitor's bezel beside it, and the wall behind. On a window narrower than 4:3 the screen is nearly as wide as the window instead. On desktop the game starts in fullscreen, unless you turned that off in the settings; the window is then three quarters of the screen. In the browser it starts in the page, because browsers only allow fullscreen after a key press or a click.

Everything can be played with a mouse. On a keyboard:

| Key | What it does |
| --- | --- |
| Space or Enter | Tap, the same as clicking the background. While a question is waiting, the first press moves onto the glyph keys. |
| Arrow keys or Tab | Move between the glyph keys. |
| Shift (hold) | Hold up your papers, or the star chart you carry when you are under the open sky. Holding the right mouse button does the same. During the story, the arrow keys then turn to the other page, and you can also click the corner of the paper to raise and lower it. |
| Esc | Pause and open the menu, or go back to the game. During the story, it lowers the paper first. |
| F11 or Alt+Enter | Toggle fullscreen. On a Mac, Alt+Enter or Ctrl+Cmd+F. This is Godot's own shortcut: change its keys under `ui_toggle_fullscreen` in the Input Map. |

## Slow computers

Under **Graphics** in the settings, you choose what to leave out (see [Settings](#settings)). The game starts with everything on, and never changes that by itself. The presets are in `scripts/quality.gd`.

To keep it fast, draw pictures with a `Brush` instead of many `draw_circle()` or antialiased `draw_line()` calls, because each of those is a draw call of its own. Put what doesn't move in `draw_still()` in `picture.gd`, and what does in `draw_live()`.

The renderer draws everything that a lamp with shadows could shine on once more for that lamp, even when it is off. So those lamps only shine on their own room and through doors that are open, and are hidden when they are off. A lamp also draws all of its shadows again when something moves that throws one. In the renderer, shadows are only thrown by what the camera shows; so that they don't depend on where you look, what throws them is on a layer of its own (`_give_shade()` in `scripts/station.gd`).

Another set of lamps takes other shaders, and to compile those stops the game for a moment. `_rehearse()` in `scripts/station.gd` does that while the station loads.

## The menu

The game opens on a menu over the night sky. The words come first, on black, and the stars come out once the station has been built behind them. The sky is already the game: starting only fades the menu away. A new player sees **Start**. Someone with a save sees **Continue** and **New game**, which wipes the save, so it has to be pressed twice. **Settings** is there as well, and on a computer **Quit**. The arrow keys and Enter work too.

The music starts with the menu. In a new game it goes on while you look at the stars, and fades out from the first time the phone rings (`MUSIC_SEC` in `scripts/intro.gd`). A new game that starts without the menu, from the pause menu or after the end, begins with the music too.

During the game, Esc pauses it and brings the menu up on top, with **Continue**, **New game** (once there is something to wipe), **Settings** and **Quit**. In the intro it also has **Skip intro**, but not while the dish has no power or a star is missing, nor at the end. The game and its sound effects wait while it is open; the music goes on. There are no buttons for any of this on the monitor: what is on it belongs to the computer. In a browser, Esc first frees the mouse or leaves fullscreen, and a second press opens the menu.

## Settings

Open them from the menu. The arrow keys select and change; so do clicks and drags.

| Setting | What it does |
| --- | --- |
| Master volume | The volume of everything. The two below are parts of it. |
| Music | The volume of the music in the menu, the drone and the swelling chord. |
| Effects | The volume of everything else: the phone, the bells, footsteps and so on. |
| Language | English or Norwegian. Automatic follows the system, and is English if there is no translation. It changes right away, also what is printed in the room. |
| Graphics | Opens a page with the lines below. |
| Resolution | The size of the window. In fullscreen, which always fills the screen, it is how finely the 3D room is drawn; text and glyphs stay sharp. To begin with it is that of the screen; a window is then three quarters of it. In a browser it only changes how finely the room is drawn. |
| Fullscreen | On or off. On to begin with. Only on a computer. |
| Quality | High, which it is to begin with, has everything, Medium less smoothing and grass, and Low no shadows, no smoothing and a simpler monitor as well. Changing one of the lines below makes it Custom. |
| Smoothing | Of the edges in the 3D room: off, 2× or 4×. |
| Shadows | Those of the lamps indoors, and the moonlight that falls in through the window when the lamps are off. |
| Grass | Dense, or a third of it. |
| Monitor effect | Full, or the cheap version of the CRT effect. |

**Picture credits** says who took the photos on the walls. Some of them may only be passed on with that credit, so keep it in the game.

The settings are kept in `user://settings.cfg`, apart from the save, so starting over doesn't touch them. Whether to start in fullscreen is also kept in `user://startup.cfg`, which Godot reads before it opens the window. `scripts/settings.gd` has the screen and the file; `_apply_setting()` in `main.gd` puts a change into effect.

## Languages

The English text in the code is the key, and `locale/nb.po` has the Norwegian for it. What isn't in that file stays in English. That is on purpose for the computer and what it prints, the equipment, and the star charts, since the people on the bulletin board use the names on the charts as clues.

Labels and buttons translate themselves. What is drawn in code goes through `tr()`: in the station, `_write()`, `_centred()` and `scrawl()` do that for you. The handwriting is a font, `fonts/hand.ttf`, traced from real handwriting. It has the characters in `HAND` in `scripts/station.gd`, with several versions of most of them.

To add a language, copy `locale/nb.po`, add the copy under Localization in the project settings, and add its code to `LANGUAGES` in `scripts/settings.gd` and to `locale()` there.

## Saving and starting over

Progress is saved at the start of each chapter. If you leave partway through, you come back to the start of the chapter you were in. Once you have restored the power at the dish, that is saved too. Someone who has finished gets a short "welcome back" instead of the whole story. It only counts as finished when the world has ended.

**New game** in the menu wipes the save and begins again from the roof. You have to press it twice so a stray tap can't undo your progress. At the very end, the "listen again" button does the same thing.

## The intro

A new game goes on from the sky in the menu. After a moment you lower your head, and it turns out that you are standing on the roof of the station, seen through your own eyes. Then you can walk around, and a phone starts to ring, faintly, somewhere below. The way down is behind you, to the right: a doorway with a red light. The phone is in the control room, and gets louder and clearer as you come closer. Walk over and click it to answer. You hold the receiver during the call, so you see its cord hanging from you to the phone, and you can only move as far as it reaches. A click goes on to the next line, and hangs up after the last. Dr. Moe says that the big dish has been mended, that it is yours to try out tonight, and what the hobbyists hear. Click the computer to sit down at it, and find the signal (see below). Then you lean into the monitor, while the room around it dims, and the game begins on that screen. The computer works without answering the phone, too: the modem takes the line, and the phone goes quiet. The room stays around the monitor during the game, a little dimmer, as a still that is only drawn again when the window changes. The lights you turned off stay off.

The big dish has been out of order, and has just been mended. That is why the phone rings: Dr. Moe tells you that it is running again, and that you can try it out tonight, since nothing is booked on it yet. The workmen drive home meanwhile: through the window you see the service van leave the dish and take the road to the coast. It sets off once you can see it from the control room, or at the latest when you are on the phone, sit down at the computer or go outside. The gates fall shut behind it. The way it takes is in `scripts/departure.gd`.

There are almost no instructions on screen: players are expected to know how to move around in a game. One line says how to look at your papers, from when you get the first one until you have done it. The only other help is a small dot in the middle of the view, which turns orange on something you can use from where you stand: the phone, the computer and its buttons, the printer, the coffee maker, the bed, a light, a door (the front door too), a drawer, or a star chart.

You can also make the bed: the first click puts the pillows in place, the second the duvet.

You use everything from where you stand, as long as it is within reach. The game never walks you to a set spot first. Clicking something further away is like clicking the floor there: you walk that way, but nothing is used.

The lights go on and off. Click the lamp on the desk or the one by the bed, or the switch by the door of each room for its ceiling light. The lights in the bathroom, the archive, the garage and the utility room are off at first. The fire exit signs are always lit.

The doors open and close with a click too. A door that meets you on its way waits until you step aside.

The door at the end of the hall leads to the stairs, and those go up to the roof. From there you see the whole sky and the land all the way round, and you can look almost straight up. The stairs have lamps of their own, a red one at the top so that you keep your night vision. As you leave the light, your eyes get used to the dark and you see the stars more clearly. If you haven't answered the phone, it goes on ringing meanwhile, further away.

| To | Mouse | Keyboard |
| --- | --- | --- |
| Walk | Point at the floor and click | W A S D, or the up and down arrows |
| Look around | Move it | Left and right arrows, Page Up and Page Down |
| Use the phone, computer, printer, coffee maker, bed, lights, doors, drawers, star charts, or the lock, the fuses and the levers outside | Point at it and click | Face it and press Space, Enter or E |
| Read the star chart you carry, on the roof or outside | Hold the right button | Hold Shift |

The game holds the mouse while you are in the room. Esc frees it for the menu. In a browser, you may need to click the room before you can look around, at first and after the menu.

**Skip intro**, in the menu that Esc opens, jumps to the monitor, where the game begins. The intro plays for new players and after starting over, not when you come back to a save.

The station is 3D, and its shaders compile while the menu is still on black, which takes a second or two. The stars wait for that.

Where you stand and look is `START`, `STARS` and `HORIZON` at the top of `scripts/intro.gd`. `HOLD_SEC`, `LOWER_SEC` and `FIRST_RING` there set the pace, and `ROOF_RING` how loud the phone is up there.

The lines are in `LINES` at the top of `scripts/intro.gd`. `REACH` there says how close you must be to use something, and `USABLE` and `SWITCHES` in `scripts/station.gd` say where the things you can use are. `LIGHTS` there lists the lights; `_switched()` and `_shine()` tie a light source or a glowing material to one of them.

### The rooms

| Room | What is in it |
| --- | --- |
| Control room | The desk with a copy of Doom on it, the computer, the phone, the receivers, and the hook for a star chart. At the back a worn sofa, a coffee maker that brews a pot when you switch it on, a bookcase, and a table with some rolls on it. |
| Hall | In the middle of the house, with doors to the control room, the bedroom, the bathroom, the archive, the entrance and the stairs. A bench and lockers. |
| Entrance | The front door, on the side of the road. It opens like the others, and you can go out whenever you like; see [The dish without power](#the-dish-without-power) for what is out there. An empty coat rail, boots and a bench. |
| Garage | The car, a cream four-wheel drive which you can look into but not open. The big door stays shut. The small red hatchback is parked outside, beside it. The timer for the engine heater is on the wall beside it. |
| Utility room | Behind the garage, under the top of the stairs: the fuse box, the tank for hot water, bags of grit and salt, and a shelf with the spare fuses for the dish. |
| Bedroom | The bed, which you left unmade. On the chest of drawers are a radio, some books, and a cassette player with headphones, which just lies there. |
| Bathroom | Toilet, basin, shower and washing machine. |
| Archive | Star charts: some on the walls, some rolled up in pigeonholes, and a cabinet with a drawer for each chart. Boxes of papers. |
| Outside | The road to the dishes, between a river and a fence. You only get there when the dish has lost its power. |
| Stairs | Eighteen steps up to the roof. |
| Roof | Where the game begins. Over the whole house, with the same outline. Nothing between you and the stars. |

The charts show the real stars from `scripts/stars.gd`. Together they cover the whole way round the sky, and they overlap. Some of the south never rises where the station is, but it is on the charts as well.

`scripts/floor_plan.gd` says where the rooms, the doors and the furniture are. Where you can walk follows from that, by way of Godot's navigation, so a new piece of furniture needs a line in `FURNITURE`. The roof lies over the rooms, so it has a navigation map of its own, and halfway up the stairs you go from one to the other. The outline of the roof is `EDGE` in `scripts/rooftop.gd`: change it when you move the outer walls. The bricks in `scripts/masonry.gd` are measured to fit the front, so look at its corners afterwards. The rooms themselves are built in `scripts/quarters.gd` and a file for each of the bigger ones, the back of the control room in `scripts/lounge.gd`, and the stairs and the roof in `scripts/rooftop.gd`. Only what can be in view from where you stand, through the open doors, is drawn (`in_sight()` in `scripts/floor_plan.gd`), and each room has its own render layer, so that its lamps don't shine through the walls.

### The star charts

The hook for the star chart in the control room is empty at first, with a note that says where the charts are. There are sixteen, which only have numbers. The people on the bulletin board name three stars, Vega, Deneb and Altair. **Catalogue** on the computer says which charts a star is on, and only chart 7 has all three. For any two of them there is also another chart, so you have to look up all three. The catalogue doesn't say where a star is, and it is left to you to compare the numbers.

Any chart can go on the hook, and nothing tells you that you have the wrong one. But those with two of the stars don't show the Swan, and only one of the Harp and the Arrow, so the place that the people describe can't be found on them.

Click the front of a drawer to open or close it, and click a chart to take it. You carry one at a time, rolled up, with its name on the outside. Click a hook, an open drawer or the top of the cabinet to put it there. If there is a chart already, the two change places. The signal can be found without a chart, by someone who knows where to point the dish.

Chart 1 goes around the pole, and charts 2 to 9 around that. Chart 10 has the Great Bear, and 11 has Cassiopeia. Charts 12 to 16 go all the way round the south: the signs of the zodiac, the Whale, the whole of Orion, and Sirius.

`scripts/charts.gd` has the part of the sky on each chart (`CHARTS`), the figures (`AROUND`, `FIGURES` and `WHOLE`; a chart shows those that are whole on it), which one is needed (`NEEDED`), where each is at first (`START`), and the stars in the catalogue (`STARS`). The catalogue works out the chart numbers from these, so they always match what is drawn.

### Reading a chart under the sky

Take a chart up to the roof, or out on the road, and hold Shift or the right mouse button: what holds up your papers indoors unrolls the chart there. You read it by a red light, so your eyes stay used to the dark. Your eyes then trace its figures in the sky, from star to star: thin, pale lines, a little clearer in the figure you look at. They stay for a few seconds after you lower the chart (`LINGER_SEC`). Only the figures on that chart are drawn, and nothing in the sky says what they are called: that is on the chart.

`scripts/tracing.gd` draws the lines, from the same figures as on the charts, and places them in the same sky as the stars, so they always match. How the chart is held is `OPEN_AT` and the constants around it in `scripts/charts.gd`.

## Finding the signal

At the computer you still look around with the mouse, and click what the dot points at. Look to the side and click, or press W, A, S or D, to get up again. (Not the keys in the catalogue: there you type with them.)

1. The computer starts up and dials a bulletin board. Three people each say where in the sky they hear something, from the area between three stars to one spot, and one of them what his receiver reads.
2. **Print** sends the thread to the printer on the filing cabinet. Get up and tear it off. Only the paper shows how that receiver is set up: a converter takes 1350.4 MHz off, and it reads 70.0, so the signal is at 1420.4.
3. Look up the three stars under **Catalogue**: type a name, or click it in the list. Fetch the chart that has them all, chart 7, from the archive, and hang it on the right wall. Hold the paper next to it: inside the triangle of the three stars, between the Harp and the Arrow, right by the Swan's beak. Read RA off the bottom edge and DEC off the side: about 19h 20m, +27. The dish starts out pointing at another place on the same chart, and the buttons steer it the way you would move on the chart, so left makes RA higher.
4. Under **Receiver**, set the frequency (click the arrows, or type the digits) and steer the dish (hold the buttons, or the arrow keys). A click moves it half a degree; held, it goes slowly at first and then faster. You see it turn outside the window, towards the place in the real sky that it is pointed at. Within about ten degrees there is something faint; within half a degree, the receiver locks on.

| To change | Look in `scripts/console.gd` |
| --- | --- |
| What people write, and the setup that is printed | `POSTS`, `SETUP` |
| Where the signal is, and its frequency | `TARGET`, `FREQ` (the readout during the game is in `receiver.gd`). The word at that place on the chart is `BEAK` in `scripts/charts.gd` |
| How far off you can still hear it | `strength()` |

Having found the signal is saved, so you don't have to do it again.

## The paper

What the printer has printed stays with you, with a corner of it always in view. A page you just tore off is held up for a moment; after that, hold Shift. Behind the thread there is a second page, which gets the glyphs of each chapter once you have learned them: the glyph, an example the signal sent, and your own note in pencil. You write a new note the first time you look at it. "home" and "them" start as guesses, and are crossed out when you know better. `EXAMPLES` and `NOTES` in `scripts/sheet.gd` have them; `main.sheet.revise("them")` in a chapter crosses out the guess.

## The chapters

| # | Chapter | What happens |
| --- | --- | --- |
| 0 | counting | Dots, then the glyph for that many dots. |
| 1 | adding | Sums, with the dots pouring into the answer. |
| 2 | truth | True and false sums. |
| 3 | zero | Dots taken away until none are left. |
| 4 | you | First the dish loses its power; see below. Then it says "I"; it is alone (I + nothing = 1); your tap becomes "you". |
| 5 | home | The first picture: its world. "home". |
| 6 | them | The swarm crosses the picture and the world's lights go out. home + them = 0. |
| 7 | path | Star after star going dark, and the beacon calling ahead. It asks which star was the last; see below. Your sun is at the end. |
| 8 | final | Your world. You do the sum; it answers "no", not yet. Then the swarm crosses your world too, and the answer is "yes". Carrier lost, screen off. You get up, and the world ends; see below. |

## The dish without power

At the start of chapter 4, the signal begins to say something new, and is cut off: SIGNAL LOST. The dish has no power. You lean back from the monitor, and have to go out there yourself, on foot. Get up from the computer, and leave by the front door. You walk faster outside than inside.

The road leads to the big dish. On the right a river keeps you from the mountains, and on the left there is a fence, with a gate across the road to the coast that you can't open. Another fence goes round the dishes. There are three things to solve:

1. **The gate** to the dishes has a lock with four wheels. Nothing there says where to find the code. Under **Mail** on the computer, Vance writes that it is now the radio channel you are always listening to. The radio in the bedroom is tuned to it, and the note beside it has the names and numbers: NRK P3 on 102,6, so the code is 1026. Click a wheel to turn it, and the red handle to try the code.
2. **The fuses** in the cabinet at the foot of the dish have blown, all three. One card says what hangs on each. Add that up, and take the smallest spare fuse that can carry it: 16 A, 10 A and 20 A. The 25 A one is left over. But the place for the spare fuses is empty. They are on a shelf in the utility room of the station, beside the fuse box: take the tray, carry it out to the dish, and click the empty place in the cabinet to put it there. Then click a fuse to take it, and a socket to put it in.
3. **The levers** have to go up in the right order, which follows from the rules on the other card: main, cooler, receiver, brake off, drives. If one is wrong, all of them drop. The main lever also drops if a fuse is missing or wrong, and red lamps show which ones for a moment.

Then the dish turns back to the signal. Sit down at the computer again, and the message goes on.

| To change | Look in |
| --- | --- |
| When it happens | `OUTAGE_AT` in `scripts/transmission.gd` |
| The river, the fences and the gates | `COURSE`, `fence()` and `ring()` in `scripts/grounds.gd`. Where you can walk follows from them, in `outline()` and `blocks()` |
| The code | `CODE` in `scripts/grounds.gd`. The e-mail is in `MAIL` in `scripts/console.gd`, and the note by the radio in `scripts/models/radio_note.gd` |
| What hangs on each fuse, and the spares | `LOADS` and `SPARES` in `scripts/power.gd` |
| Where the spare fuses are | `SHELF` in `scripts/power.gd` |
| The order of the levers | `ORDER` in `scripts/power.gd`. The rules on the card are in `_draw_sheet()` in `scripts/models/power_cabinet.gd` |

## The missing star

In chapter 7, the star next to yours goes dark, and the signal shows the glyph for what you don't know. You lean back from the monitor. The computer shows the chain with a gap in it, and **Send** under **Catalogue** sends the name of a star. The signal answers yes or no, in its own glyphs, and you can try as often as you like.

The star is Altair, and it is really gone from the sky. Read chart 7 on the roof, and the line that you trace through the Eagle stops on its way to a star that isn't there. If you look at that place, you think "That's not right.", once, and no more than that. The star is on the chart in your hand, with its name. Only chart 7 has the whole Eagle. Nothing in the game tells you to go up there.

Having sent it is saved, but the game goes on from the start of the chapter, as always.

| To change | Look in |
| --- | --- |
| Which star it is | `MISSING` in `scripts/console.gd`. It must be up, clear of the mountains, and part of a figure that is whole on some chart |
| When it happens | `_search()` in `scripts/transmission.gd` |
| How the line stops | `BROKEN_SEC` and `REACHED` in `scripts/tracing.gd` |
| What you think then | `THOUGHT` in `scripts/intro.gd` |

## The end

When the monitor has gone dark, you lean back from it and get up. The computer no longer does anything, but you can walk around the house as before, for as long as you like. Nothing tells you to go up to the roof.

Up there a hole has opened in the sky, where Altair was: dark, with a ragged edge and red teeth, as in the signal's pictures. It grows slowly until you come out on the roof, and then faster and faster. From then on it is about forty seconds until the end. It puts out the stars, the moon with its light and the houses in the valley.

A little ahead of it, the land is torn up. The ground breaks into plates that heave and tilt, with glowing cracks between them. Fire erupts on the plain and in the mountains: each one shoots up into the sky before it settles down. Trees burn and fall, and clods of earth are pulled up to the hole.

Twice, an eruption close to the house knocks you off your feet. The first one also puts out the lights that show from the road: the window of the control room, and the lamp over the front door. You lie on your side with ringing ears, nearly pass out, and get up again. The second time you get up facing the telescopes, wherever you looked before, just as they begin to fall, and you can't look away until all three are down. If you have gone back inside by then, you don't see them.

Then the house goes. The lamps go out, the roof cracks and tilts, the ground opens under it, and it all falls into the pit, slab by slab, with you on it. The small car parked outside tips over the edge and goes down with it. The house that breaks is a copy of the outside, cut into slabs beforehand, so that nothing has to be made at that moment. It ends with a crash. After a few seconds of black and silence, the title fades in, and then who made the game. After that you can listen again.

If you read a star chart up there, the lines you trace fade as the dark reaches their stars.

| To change | Look in |
| --- | --- |
| How fast it goes | `START`, `WAITING`, `CREEP`, `SWEEP_SEC` and `HASTE` in `scripts/nightfall.gd` |
| When you are knocked over, and when the telescopes and the house fall | `BLASTS_AT`, `DISHES_AT`, `HOUSE_AT` and `SINK_SEC` in `scripts/nightfall.gd` |
| How you fall and get up, and how long you have to watch the telescopes | `DOWN_SEC`, `LOW`, `THROWN` and `WATCH_SEC`, and `_stagger()`, in `scripts/intro.gd` |
| How the house breaks | `SLAB`, `HOLD_SEC`, `FIRST_SEC` and `FALL` in `scripts/wreck.gd`, and `PIT`, `PIT_SEC` and `PIT_FIRES` in `scripts/ruin.gd` |
| How high the fire reaches, and how high it shoots up at first | `TALL`, `FAR_TALL` and `JET` in `scripts/ruin.gd` |
| Where the two eruptions are, and how the telescopes fall | `BLASTS`, `FALL_SEC`, `FALL_EVERY` and `FALL_ORDER` in `scripts/ruin.gd` |
| How long the black lasts, and when the title comes | `OVER_SEC`, `TITLE_AT`, `BY_AT` and `TITLE_SEC` in `scripts/intro.gd` |
| How far the fire is ahead of the dark | `AHEAD` in `scripts/nightfall.gd` |
| How the ground is torn, and how many eruptions and clods there are | `PLATE`, `LIFT`, `TILT`, `FIRES`, `FAR_FIRES`, `SPARKS` and `CLODS` in `scripts/ruin.gd` |
| How much the view shakes | `SHAKE` in `scripts/intro.gd` |
| What you hear | `_sound()`, `RUMBLE_EVERY` and `RUMBLE` in `scripts/nightfall.gd`, and the recipes in `tools/sounds/ruin.gd` |
| How the dark looks | `DOME` and `RAGGED` in `scripts/night_sky.gd`, and the end of `LAND` in `scripts/skyline.gd` |
| What the signal says before it | `_final()` in `scripts/transmission.gd` |

## How it's put together

| File | Role |
| --- | --- |
| `scripts/glyphs.gd` | The alphabet. Stroke definitions on a 100×100 grid, plus each glyph's meaning and pitch. |
| `scripts/transmission.gd` | The story. One function per chapter, plus helpers such as `show_line()` and `ask()`. |
| `scripts/token.gd` | One word on the line: a glyph, counting dots, or a blank to fill. |
| `scripts/stage.gd` | Lays out the line of tokens in the middle of the screen. |
| `scripts/starfield.gd` | Stars, the glowing core, ripples and beams. |
| `scripts/picture.gd` | The pictures the signal sends, drawn in code and received line by line like slow-scan radio. |
| `scripts/crt.gd` | The monitor: scanlines, curved glass, static, and switching on and off. One shader over the screen, under the buttons. |
| `scripts/menu.gd` | The first screen: start, continue, new game, quit. Also the pause menu that Esc opens. |
| `scripts/settings.gd` | The settings screen, and the file they are kept in. |
| `locale/nb.po` | The Norwegian text. |
| `scripts/intro.gd` | The opening: the stars and the roof, walking around, the phone call, the first-person camera, and the handover to the game. |
| `scripts/glass.gd` | The part of the window that is the monitor's screen. The game is laid out inside it. |
| `scripts/room.gd` | The room around the monitor during the game, as a still, and how dim it is. |
| `scripts/station.gd` | The 1990s control room the intro takes place in, built from 3D meshes in code. |
| `scripts/quarters.gd` | The rooms around the control room: their walls, doors and lamps, and where things stand in the hall and the archive. |
| `scripts/bedroom.gd` | The bedroom: its walls, its lamps, and where things stand. The things are in `scripts/models/`. |
| `scripts/bathroom.gd` | The bathroom: its tiles, its lamp, and where things stand. The things are in `scripts/models/`. |
| `scripts/entrance.gd` | The entrance: its walls, its lamp, and where things stand. The things are in `scripts/models/`. |
| `scripts/outhouse.gd` | The garage and the utility room: their walls, their lamps, and where things stand. The things are in `scripts/models/`. |
| `scripts/lounge.gd` | The back of the control room: where the sofa, the coffee, the books and the photos are. The things are in `scripts/models/`. |
| `scripts/photos.gd` | The photos on the walls, how they are framed, what there is to read about them, and their credits. |
| `scripts/photo_view.gd` | A photo up close: click on one on a wall, and it fills the screen, with a few words about it. |
| `scripts/rooftop.gd` | The stairs at the end of the hall, and the roof. |
| `scripts/masonry.gd` | The outside of the house: brown brick, bands of concrete, and rings of bricks that stick out around the front door. The bricks themselves are pictures in `textures/`, made by `tools/make_bricks.gd`. |
| `scripts/lit_window.gd` | The window of the control room from outside. The room you see in it is a picture, `textures/control_room.webp`: take it again with `tools/make_window.gd` when the room has changed much. |
| `scripts/floor_plan.gd` | Where the rooms, doors and furniture are, where you can walk, and what a wall hides. |
| `scripts/charts.gd` | The star charts: where each one is, the one you carry, the drawers, and how they are drawn. |
| `scripts/tracing.gd` | The constellations you trace in the sky when you read a star chart outside. |
| `scripts/nightfall.gd` | The end of the world: how the dark spreads, and what goes with it. |
| `scripts/ruin.gd` | What it does to the land: the torn ground, the fire, and what falls and flies. |
| `scripts/wreck.gd` | How the house breaks and falls at the end. |
| `scripts/night_sky.gd` | The sky outside: the stars, the planets, the moon and the Milky Way, and where they are. |
| `scripts/wilds.gd` | The land close by: the heath, the road, the woods, and the shadows on them. |
| `scripts/grounds.gd` | The way to the big dish: the steps, the river, the fences, and the gate with the code of its lock. |
| `scripts/power.gd` | The power at the dish: what the fuses and the levers in the cabinet do, and where the spare fuses are. |
| `scripts/skyline.gd` | The fjord, the mountains and the lights beyond the plain. |
| `scripts/valley.gd` | What the land around the station looks like. Made by `tools/make_valley.py`; don't edit it by hand. |
| `scripts/stars.gd` | The stars, from Wikidata. Made by `tools/make_stars.py`; don't edit it by hand. |
| `scripts/workshop.gd` | What things are made with: the materials, the parts, the printed sheets, and the merging at the end. The station is a workshop too. |
| `scripts/models/` | Things with a script of their own: everything in the bathroom, the bedroom, the entrance, the hall, the archive, the garage with its car, and the utility room, at the back of the control room and on its walls, the doors, the switches and the exit signs, the window with its blinds, and the chair, the rack, the filing cabinet, the printer, the shelf above it, the radiators, the desk, the bin, the power strip, the computer, the phone and the small things on the desk. Outdoors, the dishes, the service van, the small car, the gates, the lock and the power cabinet. |
| `scripts/shapes.gd` | Mesh and texture recipes for the station and what is in it. |
| `scripts/brush.gd` | Gathers many small shapes into a single draw call. |
| `scripts/quality.gd` | The presets for the graphics, and what the rest of the game asks to know what to draw. |
| `scripts/receiver.gd` | The telescope readout along the bottom edge. |
| `scripts/synth.gd` | Plays the sounds, and fades the drone and the music of the menu. |
| `scripts/live_sounds.gd` | The recipes for the sounds that depend on what happens in the game, like footsteps. |
| `scripts/sound_renderer.gd` | Turns recipes into sound. |
| `sounds/` | The sounds and the music. Made by the scripts in `tools/sounds/`, see below; don't edit them by hand. |
| `scripts/keyboard.gd` | The row of glyph keys you answer with. |
| `scripts/console.gd` | The station's computer before the signal: the bulletin board, the receiver and the steering of the dish. |
| `scripts/sheet.gd` | The paper you carry: the printed thread, and the glyphs with your notes. |
| `scripts/dot_font.gd` | The letters of the computer and the printer, made of dots. |
| `scripts/main.gd` | Builds the screen, handles taps and keys, saves progress, shows the menu, starts the transmission. |
| `reference/props/` | Reports on the real things that some models are made after: how they look and work, for new models and puzzles. |
| `reference/signal.html` | The original browser prototype. |

## The valley and the night sky

The station is the Ravnmoen Radio Observatory (R.R.O.), on a plain above a fjord in the far north of Norway. The place is invented. `tools/make_valley.py` shapes it from a few lists: where the valleys and the fjord run, which peaks stand out, where people live, and where the roads go. No map data went into it. The tool then looks in every direction from the station and notes what is in sight, and `scripts/skyline.gd` lights that. To change the valley, change the lists and make it again. It takes under a minute, and draws a map too if you give it a name for one:

```sh
python3 tools/make_valley.py map.png
```

The sky is the real one for that far north and east, on 14 October 1994 at 22:07, the time on the clock. The sky and the far landscape go all the way round, though the window only shows a piece of them. The ground and the woods behind the station only show from the roof and from outside, so they are hidden everywhere else.

The land close by is in `scripts/wilds.gd`. The trees, bushes, grass and stones are modelled, and the trees further away than `LOD` are pictures of birches and simpler spruces. `TREES`, `SCRUB` and `TUFTS` there say how much grows. The shadows are drawn once on a map of the ground, as neither the moon nor the trees move, so a real shadow light isn't needed. The land is drawn at two fifths of its real size, so that the whole valley fits in the window, but the trees and the dishes on it are full size, to match the house.

| To change | Look in `scripts/night_sky.gd` |
| --- | --- |
| How far north and east the station is, and which way the window faces | `LATITUDE`, `LONGITUDE`, `FACING` |
| When it is. The clock and the calendar in the room are drawn separately, in `scripts/models/wall_clock.gd` and `scripts/models/corkboard.gd` | `WHEN` |
| How many stars you see, and how clear the Milky Way is | `FAINTEST`, `EXTINCTION`, `MILKY_WAY` |

The stars, the moon, the moonlight on the land and the dishes all follow from those. The terrace and the fjord are laid out for the way the window faces, so change `AHEAD` in `tools/make_valley.py` too if you change `FACING`.

The road from the station is in two parts: `_road_out()` in `scripts/station.gd` takes it to the edge of the plain, and `ROADS` in `tools/make_valley.py` goes on from there. If you move the place where they meet, move it in both.

- **Stars**: 9843 of them, from [Wikidata](https://www.wikidata.org/wiki/Wikidata:Licensing), with their real place, brightness and colour. The moonlight and the thick air near the horizon hide the faint ones.
- **Moon and planets**: worked out from their orbits. For this evening the moon is within a hundredth of a degree of NASA's Horizons, and the planets within a tenth. The moon has its real size, phase, tilt and wobble.
- **Not measured**: the Milky Way is in its real place, but its clouds are modelled, not taken from a photo. The thin clouds near the horizon are made up.

To make `scripts/stars.gd` again, which needs `curl` and a connection:

```sh
python3 tools/make_stars.py
```

Wikidata's data is in the public domain (CC0), so it doesn't have to be credited.

## The sounds

All sounds are made in code, in one of two ways:

- **Always the same**, like a key or a door: made ahead of time, as the `.ogg` files in `sounds/`.
- **Different with what happens in the game**, like footsteps, the coffee maker, the motor of the dish or the notes that count: made while you play, from the recipes in `scripts/live_sounds.gd`. Every step on the gravel is a new one.

Each folder in `sounds/` has a script with the same name in `tools/sounds/`, with a recipe for each of its files: `sounds/computer/key.ogg` is `"key"` in `tools/sounds/computer.gd`.

| Folder | What is in it |
| --- | --- |
| `computer` | The station's computer before the signal: keys, the modem, the receiver |
| `glyphs` | The voice of each glyph |
| `music` | The drone, the swell, and the music of the menu |
| `outdoors` | The wind, the gate and its lock, the power cabinet |
| `ruin` | The end of the world |
| `signal` | What happens on the monitor: right and wrong, your touch, the swarm |
| `station` | Inside the house: the phone, the printer, doors, drawers, lights |

After changing a recipe, make the files again. Without `--only` it makes all of them, except for the music of the menu, in a few seconds:

```sh
godot --headless --path . --script tools/sounds/make_sounds.gd -- --only=computer/key,ruin
```

It needs an `ffmpeg` with `libvorbis`, as the Vorbis encoder that `ffmpeg` has of its own smears out the clicks. Homebrew's `ffmpeg` doesn't have it, but `ffmpeg@6` does, and the tool finds that by itself. For one that is somewhere else, set `FFMPEG` to where it is. Files whose sound didn't change stay exactly the same.

`scripts/sound_renderer.gd` says how a recipe is written, and turns both kinds into sound. For a new sound, add a recipe, make the file, open the project in the editor once so that it is imported, and play it with `synth.play("computer/key", 0.05)`. The number is how loud, and that is set in the game, not in the file. One that loops also needs a line in `LOOPS` in `scripts/synth.gd`.

### The music of the menu

It is made only from the pitches of the glyphs, over the drone of the game. The notes are in `BELLS` and `PADS` in `tools/sounds/make_menu_music.gd`, and the instruments are the functions below them. After a change, make the file again, which needs `ffmpeg`:

```sh
godot --headless --path . --script tools/sounds/make_menu_music.gd -- --out=build/menu.wav
ffmpeg -i build/menu.wav -c:a vorbis -strict -2 -q:a 10 -f ogg - | ffmpeg -y -f ogg -i - -c copy -t 71.9 sounds/music/menu.ogg
```

It loops without a break in the drone. It fades in only the first time, as the game goes back to a place after that. The second `ffmpeg` cuts off the very end, which the encoder doesn't get quite right, and which would be heard as a tick in the join.

## Growing the language

1. **Add a glyph** in `glyphs.gd`: give it strokes in `strokes_for()`, then add it to `ORDER`, `MEANING` and `PITCH`, and to `EXAMPLES` and `NOTES` in `sheet.gd`.
2. **Teach it** in a new chapter in `transmission.gd`. Most chapters follow the same pattern. First, demonstrate a few times with `show_line()`; for example, `_sum(2, 2, 5)` followed by `append({"g": "no", "gap": true})` shows a false sum. Then check understanding with `ask(line, options, answer)`, which doesn't move on until the player gets it right. Finally, call `main.learn([...])` to print the new glyphs on the paper.
3. **Add the chapter** to `CHAPTERS` in `transmission.gd` (and to `LEARNS`, if it teaches glyphs), so it gets a save point.

A chapter can also show a picture: `await _receive("home")` paints one in, `picture.focus = "beacon"` keeps a place in it pulsing, and `picture.tween_param("front", 0.5, 3.0)` moves the swarm. Each scene in `picture.gd` lists the numbers it responds to.

A line is a list of small dictionaries: `{"g": "n3", "d": 3}` is the glyph for three with three dots under it; `{"slot": true}` is the blank the player fills. `ask(line, options, answer, "grim")` is a question whose right answer is bad news, so it isn't celebrated. `token.gd` lists the other keys.
