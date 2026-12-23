class_name Photos
extends RefCounted
## The photos on the walls: real ones, from photos/. All had been taken by the night of the game.
##
## They may be passed on freely, but those from Kitt Peak only with their credit. credits() is
## shown in the settings, so a new photo needs a line in ALL, and one in photos/CREDITS.md.

const PX := 800.0        ## Pixels per metre of a print, before the density.
const MARGIN := 0.022    ## The white around a photo, in metres.
const CAPTION := 0.034   ## And the strip under it with the words.

## Each photo: the file, what it says on the print, whom to credit, and what you read when you look
## at it up close (see photo_view.gd). For that there is a bigger one of the same name in photos/large.
const ALL := {
	"jupiter": {"file": preload("res://photos/jupiter.jpg"), "title": "JUPITER", "by": "Voyager 1, 1979", "credit": "NASA/JPL",
		"about": "The brown oval at the top right is the Great Red Spot, a storm wider than the Earth that has been raging for well over a century. The pale ovals below it are storms as well.\n\nThere is no ground under these clouds. Jupiter is mostly hydrogen and helium, like the Sun, and weighs more than three hundred times as much as the Earth."},
	"mars": {"file": preload("res://photos/mars.jpg"), "title": "MARS", "by": "Viking, 1980", "credit": "NASA/USGS",
		"about": "The scar across the middle is Valles Marineris, a system of canyons about 4000 kilometres long and in places more than 7 kilometres deep. The Grand Canyon is about a tenth as long.\n\nThe dark spots at the left edge are volcanoes, far higher than any mountain on Earth. No camera saw all of this at once: it was put together from 102 pictures taken by the Viking orbiters."},
	"earthrise": {"file": preload("res://photos/earthrise.jpg"), "title": "EARTHRISE", "by": "Apollo 8, 1968", "credit": "NASA/Bill Anders",
		"about": "On Christmas Eve 1968, the three men on board Apollo 8 were the first people to see the Earth come up over the Moon. They had come to photograph the Moon, and had to hurry to find a colour film.\n\nIf you stood on the Moon, you would never see this: there, the Earth stays in about the same place in the sky. It rose because the spacecraft was flying around the Moon."},
	"saturn": {"file": preload("res://photos/saturn.jpg"), "title": "SATURN", "by": "Voyager 2, 1981", "credit": "NASA/JPL",
		"about": "Voyager 2 took this from 21 million kilometres away, three weeks before it flew past. The bright dots at the left are the moons Tethys, Dione and Rhea, and the small black dot on the planet is the shadow of Tethys.\n\nThe rings are countless pieces of ice, from grains to blocks as big as houses. They are wide enough to fill most of the way from the Earth to the Moon, but in most places less than a hundred metres thick."},
	"orion": {"file": preload("res://photos/orion.jpg"), "title": "THE ORION NEBULA", "by": "Kitt Peak, 1973", "credit": KITT_PEAK,
		"about": "On a clear winter night you can see this without a telescope, as a faint smudge below Orion's belt. It is a cloud of gas and dust, and new stars are being born in it. The hottest of them, hidden in the bright middle, make the gas glow.\n\nIt is about 1300 light-years away. The light in this photo set out around the year 700, before the Viking Age."},
	"m83": {"file": preload("res://photos/m83.jpg"), "title": "SPIRAL GALAXY M83", "by": "Kitt Peak, 1973", "credit": KITT_PEAK,
		"about": "A galaxy of billions of stars, about 15 million light-years away. Hot young stars make the arms blue, and the pink specks along them are clouds like the Orion Nebula, where more stars are being born.\n\nStars explode unusually often there: six supernovae have been seen in it since 1923. In our own galaxy, nobody has seen one since 1604."},
	"m27": {"file": preload("res://photos/m27.jpg"), "title": "THE DUMBBELL NEBULA", "by": "Kitt Peak, 1973", "credit": KITT_PEAK,
		"about": "This is what a star like the Sun leaves behind. When it ran out of fuel, it threw off its outer layers, and they have been drifting apart for thousands of years. What is left of the star still makes them glow.\n\nCharles Messier found it in 1764, the first of its kind that anyone had seen. In about five billion years, our own Sun may look like this."},
	"crescent": {"file": preload("res://photos/crescent.jpg"), "title": "CRESCENT SATURN", "by": "Voyager 1, 1980", "credit": "NASA/JPL",
		"about": "Saturn never looks like this from the Earth. We are much closer to the Sun than Saturn is, so we always see the side that is lit. Voyager 1 took this looking back, four days after it had flown past.\n\nThe planet's shadow falls across the rings behind it and cuts them off in the dark."},
	"earth": {"file": preload("res://photos/earth.jpg"), "title": "THE BLUE MARBLE", "by": "Apollo 17, 1972", "credit": "NASA",
		"about": "The crew of Apollo 17 took this on their way to the Moon, from about 29,000 kilometres away. The Sun was behind them, so the whole disc was lit. You can see Africa, Arabia, and Antarctica under the clouds at the bottom.\n\nOn the original, the south is at the top. There is no up or down in space, so it was turned around to look the way we are used to."},
}
const KITT_PEAK := "Bill Schoening/NOIRLab/NSF/AURA, CC BY 4.0"


## Hangs a framed print, `wide` metres across, with its middle at `n`.
static func hang(st: Station, which: String, wide: float, frame: Material, n: Node3D) -> void:
	var px: Vector2 = ALL[which].file.get_size()
	var pic := Vector2(1.0, px.y / px.x) * (wide - 2.0 * MARGIN)
	var dims := pic + Vector2(2.0 * MARGIN, 2.0 * MARGIN + CAPTION)
	var sheet := Vector2i((dims * PX).round())
	note(st, which, n.transform, dims)
	var draw := func(c: Control) -> void:
		c.draw_rect(Rect2(Vector2.ZERO, c.size), Color("e6e3d8"))
		paint(c, which, Rect2(Vector2(MARGIN, MARGIN) * PX, pic * PX))
		var y := (MARGIN + pic.y + CAPTION) * PX
		st._write(c, ALL[which].title, Vector2(MARGIN * PX, y), 15, Color("33363a"))
		c.draw_string(c.get_theme_default_font(), Vector2(MARGIN * PX, y), ALL[which].by, HORIZONTAL_ALIGNMENT_RIGHT, pic.x * PX, 12, Color("6a6d6e"))
	st._mesh(Shapes.halo(dims + Vector2(0.03, 0.03), 0.03, 0.7), st._blob, Vector3(0, -0.01, 0.0012), n)
	st._mesh(Shapes.sheet(dims, Rect2(0, 0, 1, 1), st._level, 1), st._drawn(sheet, draw, true, 2), Vector3(0, 0, 0.006), n)
	st._frame(dims, Vector3.ZERO, PackedVector2Array([Vector2(0.006, -0.004), Vector2(0.018, -0.002), Vector2(0.021, 0.004), Vector2(0.019, 0.016), Vector2(0.0, 0.018)]), frame, n)


## Remembers where a photo is, so that you can click on it.
static func note(st: Station, which: String, at: Transform3D, dims: Vector2) -> void:
	st.photos[which] = at * AABB(Vector3(-dims.x * 0.5, -dims.y * 0.5, 0.0), Vector3(dims.x, dims.y, 0.02))


## Only the photo, filling `r`.
static func paint(c: Control, which: String, r: Rect2) -> void:
	c.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	c.draw_texture_rect(ALL[which].file, r, false)


## Whom to thank, a line for each photo.
static func credits() -> String:
	var lines := PackedStringArray()
	for photo: Dictionary in ALL.values():
		lines.append("%s (%s): %s" % [TranslationServer.translate(photo.title), photo.by, photo.credit])
	lines.append(TranslationServer.translate("The photos have been cropped and made smaller.") + "  CC BY 4.0: creativecommons.org/licenses/by/4.0")
	return "\n".join(lines)
