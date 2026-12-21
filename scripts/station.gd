class_name Station
extends Node3D
## The control room of a radio observatory at night, some time in the 1990s:
## beige plastic, wood laminate, a corkboard, one working fluorescent tube, and
## green fields and mountains outside the window. Built in code, like everything else;
## the mesh recipes are in shapes.gd.
##
## Used only by the intro. Units are metres; the desk faces +Z, towards you.
## Everything that doesn't move is merged by material at the end of _ready(),
## which keeps hundreds of small parts cheap to draw on a phone.

## One piece of the room, until _merge() joins it with the others.
class Part extends Node3D:
	var arrays: Array
	var material: Material
	var layers := 1

## The monitor's glass: centre and size. The camera ends up right in front of it.
const SCREEN_AT := Vector3(0.0, 1.175, -0.2)
const SCREEN_SIZE := Vector2(0.44, 0.33)

const OUTSIDE := 2  ## Render layer of the world beyond the window.
const TOP := 0.74   ## Height of the desk.
const CASE_TOP := TOP + 0.124  ## Top of the computer, which the monitor stands on.

const PHONE_SHEET := Vector2i(392, 348)  ## Pixels in the sheet of lettering for the phone.
const DESK_SHEET := Vector2i(272, 376)  ## And for the cards and the tag on the desk.

## The keyboard follows a 1990s IBM Model M with the US (ANSI) layout of 101 keys.
const KEYBOARD_Z := 0.085  ## The middle of the keyboard, on the desk.
const KEY := 0.01905  ## From one key to the next.
const RIM_SLOPE := 0.092  ## The case is this much higher at the back, per metre.
const KEY_LEFT := -11.375 * KEY  ## Left edge of the Esc key. The keys span 22.75 widths.
const KEY_PX := 80  ## Pixels per key in the sheet of lettering.
const KEY_SHEET := Vector2i(1820, 560)
const KEY_WHITE := Color("e8e3d2")
const KEY_GREY := Color("aaa590")
const NAV := 15.375  ## Column where Insert, Home and so on start.
const PAD := 18.75   ## Column where the number pad starts.
const LOCK_PANEL := Rect2(PAD, 0, 4, 1)  ## Where the lock lights are, in key widths.
## Runs of keys: [column, row, grey, legends], measured in key widths.
## A legend may be [legend, width], or [legend, width, height] for the tall keys.
## Arrows are drawn, not typed: the font has none.
const KEYS := [
	[0, 0, true, ["Esc"]],
	[2, 0, false, ["F1", "F2", "F3", "F4"]],
	[6.5, 0, true, ["F5", "F6", "F7", "F8"]],
	[11, 0, false, ["F9", "F10", "F11", "F12"]],
	[0, 2, false, ["~\n`", "!\n1", "@\n2", "#\n3", "$\n4", "%\n5", "^\n6", "&\n7", "*\n8", "(\n9", ")\n0", "_\n-", "+\n="]],
	[13, 2, true, [["← Backspace", 2]]],
	[0, 3, true, [["Tab", 1.5]]],
	[1.5, 3, false, ["Q", "W", "E", "R", "T", "Y", "U", "I", "O", "P", "{\n[", "}\n]", ["|\n\\", 1.5]]],
	[0, 4, true, [["Caps Lock", 1.75]]],
	[1.75, 4, false, ["A", "S", "D", "F", "G", "H", "J", "K", "L", ":\n;", "\"\n'"]],
	[12.75, 4, true, [["↵ Enter", 2.25]]],
	[0, 5, true, [["⇧ Shift", 2.25]]],
	[2.25, 5, false, ["Z", "X", "C", "V", "B", "N", "M", "<\n,", ">\n.", "?\n/"]],
	[12.25, 5, true, [["⇧ Shift", 2.75]]],
	[0, 6, true, [["Ctrl", 1.5]]],
	[2.5, 6, true, [["Alt", 1.5]]],
	[4, 6, false, [["", 7]]],
	[11, 6, true, [["Alt", 1.5]]],
	[13.5, 6, true, [["Ctrl", 1.5]]],
	[NAV, 0, true, ["Print\nScreen", "Scroll\nLock", "Pause"]],
	[NAV, 2, true, ["Insert", "Home", "Page\nUp"]],
	[NAV, 3, true, ["Delete", "End", "Page\nDown"]],
	[NAV + 1, 5, true, ["↑"]],
	[NAV, 6, true, ["←", "↓", "→"]],
	[PAD, 2, true, ["Num\nLock", "/", "*", "-"]],
	[PAD, 3, false, ["7\nHome", "8\n↑", "9\nPgUp"]],
	[PAD, 4, false, ["4\n←", "5", "6\n→"]],
	[PAD, 5, false, ["1\nEnd", "2\n↓", "3\nPgDn"]],
	[PAD, 6, false, [["0\nIns", 2], ".\nDel"]],
	[PAD + 3, 3, true, [["+", 1, 2]]],
	[PAD + 3, 5, true, [["Enter", 1, 2]]],
]
## The openings the keys stand in, in key widths.
const WELLS: Array[Rect2] = [
	Rect2(0, 0, 1, 1), Rect2(2, 0, 4, 1), Rect2(6.5, 0, 4, 1), Rect2(11, 0, 4, 1), Rect2(NAV, 0, 3, 1),
	Rect2(0, 2, 15, 4), Rect2(0, 6, 1.5, 1), Rect2(2.5, 6, 10, 1), Rect2(13.5, 6, 1.5, 1),
	Rect2(NAV, 2, 3, 2), Rect2(NAV + 1, 5, 1, 1), Rect2(NAV, 6, 3, 1), Rect2(PAD, 2, 4, 5),
]

const BEIGE := Color("d3c8aa")
const BEIGE_DARK := Color("a99e82")
const BLACK := Color("1b1c1e")
const PAPER := Color("dcdac8")
const GREEN := Color("5cff7a")
const AMBER := Color("ffa63d")
const RED := Color("ff5a3c")

const CORNER_SHEET := Vector2i(1024, 720)  ## Pixels in the sheet for the cabinet, printer and shelf.
## Rough coastlines for the globe, as longitudes and latitudes in turn: North and South
## America, Africa, Eurasia, Australia, Antarctica, Greenland, then islands.
const COASTS := [
	[-168, 66, -156, 71, -128, 70, -110, 68, -95, 69, -82, 68, -85, 64, -94, 60, -92, 57, -82, 55, -79, 52, -78, 56, -76, 62, -66, 59, -60, 54, -56, 52,
		-65, 48, -61, 46, -70, 43, -74, 40, -76, 35, -81, 31, -80, 26, -83, 29, -90, 30, -97, 27, -97, 21, -94, 18, -90, 21, -87, 21, -88, 16, -83, 14, -83, 10,
		-78, 9, -82, 7, -87, 12, -95, 16, -105, 20, -112, 29, -110, 23, -116, 31, -121, 35, -124, 41, -124, 48, -132, 55, -145, 60, -153, 58, -162, 55, -157, 59, -166, 62],
	[-77, 8, -72, 12, -62, 10, -51, 4, -50, 0, -44, -2, -35, -6, -39, -13, -41, -22, -48, -27, -53, -33, -58, -35, -62, -39, -65, -43, -68, -50, -69, -55,
		-74, -52, -74, -44, -73, -37, -71, -30, -70, -18, -76, -14, -81, -5, -80, 1, -77, 4],
	[-6, 35, 10, 37, 11, 33, 20, 31, 25, 32, 33, 31, 35, 27, 39, 17, 43, 12, 51, 12, 47, 4, 40, -3, 40, -11, 35, -19, 33, -26, 27, -34, 18, -34, 15, -26,
		12, -17, 13, -7, 9, -1, 9, 4, 4, 6, -4, 5, -9, 5, -15, 11, -17, 15, -16, 22, -10, 30],
	[-9, 37, -9, 43, -2, 43, -1, 47, -4, 48, 2, 51, 8, 54, 9, 57, 11, 54, 20, 55, 24, 59, 30, 60, 22, 61, 25, 65, 22, 66, 17, 61, 16, 56, 12, 56, 10, 59,
		5, 60, 6, 63, 14, 68, 25, 71, 40, 67, 34, 65, 44, 66, 54, 68, 68, 69, 73, 72, 80, 73, 104, 77, 113, 74, 130, 71, 140, 73, 160, 70, 180, 69, 180, 65,
		178, 63, 163, 60, 162, 56, 157, 51, 156, 57, 160, 61, 155, 59, 142, 59, 136, 54, 141, 52, 135, 44, 129, 41, 129, 36, 126, 35, 125, 39, 121, 40, 118, 39,
		122, 37, 119, 35, 122, 30, 118, 24, 110, 21, 106, 19, 109, 13, 105, 9, 100, 13, 103, 2, 101, 3, 98, 9, 98, 16, 94, 16, 90, 22, 86, 20, 80, 15, 80, 10,
		77, 8, 74, 15, 72, 21, 66, 25, 57, 26, 50, 30, 52, 24, 56, 24, 59, 22, 54, 17, 44, 13, 39, 21, 35, 28, 35, 36, 28, 37, 26, 40, 41, 41, 37, 47, 31, 46,
		28, 42, 23, 40, 23, 37, 19, 42, 13, 45, 18, 40, 16, 38, 10, 44, 3, 43, -1, 38, -5, 36],
	[114, -22, 122, -18, 130, -12, 136, -12, 139, -17, 142, -11, 146, -19, 153, -26, 150, -37, 144, -39, 138, -35, 131, -32, 124, -34, 115, -34],
	[-180, -90, -180, -78, -150, -76, -100, -73, -62, -64, -60, -75, -25, -76, 0, -70, 50, -67, 100, -66, 140, -67, 170, -72, 180, -78, 180, -90],
	[-55, 82, -30, 83, -18, 78, -22, 70, -40, 65, -44, 60, -52, 65, -54, 70, -68, 76],
	[-80, 73, -68, 70, -62, 66, -66, 62, -74, 65, -88, 71], [-90, 81, -65, 82, -78, 76, -92, 77], [-118, 73, -104, 72, -106, 69, -117, 69],
	[49, -12, 50, -16, 47, -25, 44, -23, 44, -16], [-5, 50, 1, 51, 0, 53, -2, 56, -3, 58, -6, 57, -3, 54], [-10, 52, -6, 52, -6, 55, -9, 54],
	[-24, 65, -18, 63, -14, 65, -16, 66, -22, 66], [131, 32, 136, 34, 141, 36, 142, 40, 145, 43, 142, 45, 140, 41, 137, 37, 131, 34],
	[109, 1, 117, 7, 119, 5, 116, -3, 110, -3], [95, 5, 104, -2, 105, -6, 100, -1], [131, -1, 141, -3, 150, -10, 142, -9, 138, -7],
	[120, 18, 122, 17, 126, 7, 122, 11], [173, -35, 178, -38, 175, -41, 167, -46, 171, -42, 174, -39],
]

const GLASS := """
shader_type spatial;
render_mode unshaded;
uniform sampler2D tex : source_color, filter_linear;
uniform float fade = 0.0;  // 1: no scanlines, rim or reflections, ready to hand over to the game
void vertex() {
	vec2 c = UV * 2.0 - 1.0;
	VERTEX.z += 0.014 * (1.0 - c.x * c.x) * (1.0 - c.y * c.y);
}
void fragment() {
	vec2 c = UV * 2.0 - 1.0;
	vec3 col = texture(tex, UV).rgb;
	float sl = 0.86 + 0.14 * sin(UV.y * 150.0 * 6.2832);
	float rim = clamp(1.15 - 0.35 * dot(c, c), 0.0, 1.0);
	// The lit phosphor, and the ceiling tube and the lamp mirrored in the curved glass.
	vec3 glow = vec3(0.012, 0.03, 0.026) * rim;
	vec2 t = (c - vec2(0.52, -0.62 + 0.10 * c.x)) / vec2(0.30, 0.045);
	glow += vec3(0.10, 0.12, 0.11) * exp(-dot(t * t, t * t));
	vec2 l = (c - vec2(-0.80, -0.15)) / vec2(0.10, 0.22);
	glow += vec3(0.16, 0.10, 0.045) * exp(-dot(l, l));
	ALBEDO = col * mix(sl * rim, 1.0, fade) + glow * (1.0 - fade);
}
"""

## True once every shader has been compiled and the room can be shown.
var warm := false
## What the monitor shows; set before adding to the tree.
var screen_texture: Texture2D
## The office chair. 0 faces the desk.
var chair: Node3D

var _glass: ShaderMaterial
var _phone_mat: StandardMaterial3D
var _leds: Array[Dictionary] = []
var _reels: Array[Node3D] = []
var _needles: Array[Node3D] = []
var _second_hand: Node3D
var _parts: Array[Part] = []
var _moving: Array[Node3D] = []  ## Merged separately, so they can turn.
var _mats := {}
var _plain := {}  ## The materials in _mats, to look them up by.
var _grains := {}
var _papers: Array[Dictionary] = []
var _blob: StandardMaterial3D
var _t := 0.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.seed = 1420
	_grains = {
		"plaster": Shapes.grain(0.07, 0.035),
		"speck": Shapes.grain(0.2, 0.35, 2),
		"carpet": Shapes.grain(0.3, 0.5, 2),
		"wood": Shapes.grain(0.02, 0.3),
	}
	_blob = _flat(Color.WHITE)
	_blob.albedo_texture = Shapes.radial(Color(0, 0, 0, 0.62), Color(0, 0, 0, 0))
	_blob.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_build_room()
	_build_outside()
	_build_desk()
	_build_monitor()
	_build_keyboard()
	_build_pc()
	_build_phone()
	_build_clutter()
	_build_chair()
	_build_rack()
	_build_cabinet()
	_build_walls()
	_build_lights()
	_merge()
	_settle_papers()
	_warm_up()


## For computers that can't keep up: the same room without shadows.
func lighten() -> void:
	for l: Light3D in find_children("*", "Light3D", true, false):
		l.shadow_enabled = false


func set_glass_fade(v: float) -> void:
	_glass.set_shader_parameter("fade", v)


func _process(delta: float) -> void:
	_t += delta
	_phone_mat.emission_energy_multiplier = 1.1 if fmod(_t, 0.9) < 0.45 else 0.1
	for led in _leds:
		led.mat.emission_energy_multiplier = 1.0 if sin(_t * led.rate + led.phase) > -0.2 else 0.1
	for reel in _reels:
		reel.rotation.z -= delta * 1.1
	# The meters jump with the signal on the monitor: three beats, then a rest.
	var beat := fmod(_t, 3.2)
	var level := 0.15
	for i in 3:
		level = maxf(level, 1.0 - absf(beat - 0.4 - i * 0.55) / 0.3)
	for i in _needles.size():
		var aim := lerpf(0.8, -0.6, level * (1.0 - i * 0.25)) + sin(_t * (5.0 + i)) * 0.03
		_needles[i].rotation.z = lerpf(_needles[i].rotation.z, aim, minf(1.0, delta * 9.0))
	_second_hand.rotation.z = -floorf(_t) * TAU / 60.0


# --- the room ---

func _build_room() -> void:
	var wall := _grained(Color("b3b196"), "plaster", 5.0)
	# The wall behind the desk, around a window 2.4 m wide.
	_box(Vector3(6.0, 1.36, 0.1), Vector3(0, 0.68, -0.8), wall, null, 0.0)
	_box(Vector3(6.0, 0.4, 0.1), Vector3(0, 2.5, -0.8), wall, null, 0.0)
	_box(Vector3(1.8, 0.94, 0.1), Vector3(-2.1, 1.83, -0.8), wall, null, 0.0)
	_box(Vector3(1.8, 0.94, 0.1), Vector3(2.1, 1.83, -0.8), wall, null, 0.0)
	_box(Vector3(0.1, 2.7, 6.0), Vector3(-2.65, 1.35, 2.0), wall, null, 0.0)
	_box(Vector3(0.1, 2.7, 6.0), Vector3(2.65, 1.35, 2.0), wall, null, 0.0)
	_box(Vector3(6.0, 2.7, 0.1), Vector3(0, 1.35, 4.7), wall, null, 0.0)

	# Skirting: a board with a moulded top.
	var board := PackedVector2Array([Vector2(0.018, 0.0), Vector2(0.018, 0.07), Vector2(0.0145, 0.073)])
	board.append_array(Shapes.arc(Vector2(0.0145, 0.083), 0.007, -1.0, -2.0))
	board.append_array([Vector2(0.006, 0.089), Vector2(0.004, 0.094), Vector2(0.0, 0.096)])
	_along_walls(board, 0.0, _mat(Color("6b6250"), 0.6))

	# The panes and the water stain: coloured per vertex, and see-through.
	var film := _flat(Color.WHITE)
	film.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_build_window(film)
	_build_blinds()
	_build_trunking()
	_build_carpet()
	_build_ceiling(film)
	_build_radiator()


## Runs a moulding along the wall behind the desk and both side walls.
func _along_walls(profile: PackedVector2Array, y: float, m: Material) -> void:
	_mesh(Shapes.moulding(profile, 5.2), m, Vector3(0, y, -0.75))
	for side in [-1.0, 1.0]:
		_mesh(Shapes.moulding(profile, 5.4), m, Vector3(side * 2.6, y, 1.95)).rotation.y = -side * PI * 0.5


## Four mouldings with mitred corners around an opening, facing +Z. The profile's y runs
## from the opening outwards.
func _frame(opening: Vector2, at: Vector3, profile: PackedVector2Array, m: Material, parent: Node3D = null) -> void:
	for i in 4:
		var across := opening.x if i % 2 == 0 else opening.y
		var out := Vector2.from_angle((i + 1) * PI * 0.5)
		var bar := _mesh(Shapes.moulding(profile, across, Vector2.ONE), m,
			at + Vector3(out.x * opening.x, out.y * opening.y, 0) * 0.5, parent)
		bar.rotation.z = i * PI * 0.5


func _build_window(film: Material) -> void:
	var trim := _mat(Color("6b6250"), 0.6)
	var paint := _mat(Color("8b8370"), 0.5)
	var seal := _mat(Color("2b2a26"), 0.6)
	var steel := _mat(Color("b9b6a8"), 0.3)
	# The lining of the opening, and the post in the middle.
	for x in [-1.2, 1.2]:
		_box(Vector3(0.022, 0.96, 0.12), Vector3(x, 1.83, -0.795), trim)
	_box(Vector3(2.4, 0.022, 0.12), Vector3(0, 2.302, -0.795), trim)
	_box(Vector3(0.03, 0.94, 0.09), Vector3(0, 1.83, -0.808), trim, null, 0.005)

	# Moulded casing on the wall: a bead by the opening, a hollow, and a raised back band.
	var casing := PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.008, 0.0)])
	casing.append_array(Shapes.arc(Vector2(0.008, 0.006), 0.006, -1.0, 1.0, 5))
	casing.append_array([Vector2(0.01, 0.014), Vector2(0.011, 0.03), Vector2(0.015, 0.044), Vector2(0.021, 0.052)])
	casing.append_array(Shapes.arc(Vector2(0.021, 0.056), 0.004, 0.0, 1.0, 3))
	casing.append_array([Vector2(0.023, 0.062), Vector2(0.023, 0.072), Vector2(0.019, 0.076), Vector2(0.0, 0.076)])
	_mesh(Shapes.moulding(casing, 2.384, Vector2.ONE), trim, Vector3(0, 2.292, -0.75))
	for side in [-1.0, 1.0]:
		var jamb := _mesh(Shapes.moulding(casing, 0.912, Vector2(0, 1) if side < 0 else Vector2(1, 0)), trim,
			Vector3(side * 1.192, 1.836, -0.75))
		jamb.rotation.z = -side * PI * 0.5

	# The sill, with a rounded nose, on a small moulding.
	var sill := PackedVector2Array([Vector2(-0.12, -0.03), Vector2(0.112, -0.03)])
	sill.append_array(Shapes.arc(Vector2(0.112, -0.015), 0.015, -1.0, 1.0, 8))
	sill.append(Vector2(-0.12, 0.0))
	_mesh(Shapes.moulding(sill, 2.62), trim, Vector3(0, 1.38, -0.7))
	var apron := PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.013, 0.0), Vector2(0.017, 0.004), Vector2(0.017, 0.036), Vector2(0.013, 0.04)])
	apron.append_array(Shapes.arc(Vector2(0.033, 0.04), 0.02, 2.0, 1.0))
	apron.append(Vector2(0.033, 0.063))
	_mesh(Shapes.moulding(apron, 2.54), trim, Vector3(0, 1.288, -0.75))

	# Two sashes: a rubber seal in the gap around each, and a sloping bead that holds the glass.
	var glass := Vector2(1.1, 0.87)
	var sash := PackedVector2Array([Vector2(0.0, 0.0125), Vector2(0.0, 0.031), Vector2(-0.002, 0.033), Vector2(-0.03, 0.033)])
	var bead := PackedVector2Array([Vector2(-0.03, 0.0), Vector2(-0.016, 0.0), Vector2(-0.0045, 0.009), Vector2(-0.0045, 0.0105)])
	var gap := PackedVector2Array([Vector2(-0.007, 0.009), Vector2(-0.007, 0.014)])
	for side in [-1.0, 1.0]:
		var at := Vector3(side * 0.6, 1.83, -0.78)
		_frame(glass, at, sash, paint)
		_frame(glass, at, bead, _mat(Color("7c7564"), 0.5))
		_frame(glass, at, gap, seal)
		_frame(glass, at, PackedVector2Array([Vector2(-0.012, 0.032), Vector2(-0.012, 0.038)]), seal)
		# The glass: the room is reflected very faintly, more so towards one corner.
		var pane := _quad(glass, at + Vector3(0, 0, -0.022), film)
		var sheen := PackedColorArray()
		for v: Vector3 in pane.arrays[Mesh.ARRAY_VERTEX]:
			var k := 0.5 + v.x / glass.x * 0.6 + v.y / glass.y * 0.4
			sheen.append(Color(0.62, 0.7, 0.66, 0.012 + 0.06 * k * k))
		pane.arrays[Mesh.ARRAY_COLOR] = sheen
		# A handle on the inner side of each, turned down: shut.
		var handle := at + Vector3(side * -0.5665, -0.02, 0)
		_mesh(Shapes.loft([[0.018, 0.074, 0.008, 0.005], [0.02, 0.076, 0.009, 0.0035], [0.02, 0.076, 0.009, 0.0]], true, false), steel, handle)
		for y in [-0.029, 0.029]:
			_cylinder(0.0028, 0.002, handle + Vector3(0, y, 0.005), _mat(Color("8d8a7e"), 0.3), null, -1.0, 8).rotation.x = PI * 0.5
		_mesh(Shapes.lathe([[0.0085, 0.0], [0.0085, 0.012], [0.0075, 0.02], [0.004, 0.022], [0.0, 0.022]], 16), steel, handle + Vector3(0, 0.004, 0.005)).rotation.x = PI * 0.5
		_mesh(Shapes.loft([[0.0085, 0.074, 0.0035, 0.027, -0.034], [0.0115, 0.077, 0.005, 0.025, -0.034], [0.0115, 0.077, 0.005, 0.019, -0.034], [0.009, 0.0745, 0.0038, 0.017, -0.034]]), steel, handle)


## A Venetian blind, pulled most of the way up: the lowest slats lie stacked on the bottom rail.
func _build_blinds() -> void:
	var cream := _mat(BEIGE, 0.5)
	var shade := _mat(BEIGE_DARK, 0.5)
	var cord := _mat(PAPER)
	const Z := -0.727
	var rail := PackedVector2Array([Vector2(-0.024, -0.016), Vector2(0.02, -0.016), Vector2(0.024, -0.013), Vector2(0.024, 0.009),
		Vector2(0.02, 0.012), Vector2(0.018, 0.016), Vector2(-0.024, 0.016)])
	_mesh(Shapes.moulding(rail, 2.35), cream, Vector3(0, 2.274, Z))
	for x in [-1.172, 1.172]:
		_box(Vector3(0.01, 0.036, 0.051), Vector3(x, 2.274, Z), shade)

	# Each slat is thin sheet metal that arches a little from front to back.
	var slat := PackedVector2Array()
	for i in 5:
		var k := 1.0 - i * 0.5
		slat.append(Vector2(k * 0.0225, 0.0032 * (1.0 - k * k)))
	for i in 5:
		var k := i * 0.5 - 1.0
		slat.append(Vector2(k * 0.0225, 0.0032 * (1.0 - k * k) - 0.0011))
	slat.append(slat[0])
	var arrays := Shapes.moulding(slat, 2.34)
	var y := 2.246
	for i in 6:
		_mesh(arrays, cream, Vector3(0, y, Z)).rotation.x = 0.3
		y -= 0.0135
	for i in 12:
		_mesh(arrays, shade if i % 2 else cream, Vector3((i * 7 % 5 - 2) * 0.0008, y, Z)).rotation.x = 0.04
		y -= 0.0034
	_mesh(Shapes.loft([[0.05, 0.012, 0.005, -1.17], [0.05, 0.012, 0.005, 1.17]]), cream, Vector3(0, y - 0.005, Z)).rotation.y = PI * 0.5

	# Ladder cords hold the slats.
	for x in [-0.98, -0.34, 0.34, 0.98]:
		for z in [-0.0245, 0.0252]:
			_box(Vector3(0.0022, 2.258 - y, 0.0016), Vector3(x, (2.258 + y) * 0.5, Z + z), cord, null, 0.0)
		_box(Vector3(0.014, 0.007, 0.003), Vector3(x, y - 0.005, Z + 0.025), shade)

	# The wand that tilts the slats, on the left, and the pull cords on the right.
	_box(Vector3(0.012, 0.014, 0.012), Vector3(-1.09, 2.258, Z + 0.028), shade)
	_mesh(Shapes.tube([Vector3(-1.09, 2.262, Z + 0.034), Vector3(-1.09, 2.246, Z + 0.038), Vector3(-1.09, 2.232, Z + 0.036)], 0.0014, 3, 5), _mat(Color("b9b6a8"), 0.3))
	_rod(Vector3(-1.09, 2.236, Z + 0.036), Vector3(-1.086, 1.72, Z + 0.034), 0.0035, _mat(Color("c9c6b4"), 0.3))
	_rod(Vector3(-1.086, 1.735, Z + 0.034), Vector3(-1.0855, 1.69, Z + 0.034), 0.005, _mat(Color("c9c6b4"), 0.3), null, 0.0042)
	_box(Vector3(0.02, 0.008, 0.006), Vector3(1.08, 2.262, Z + 0.026), shade)
	for d in [-0.004, 0.004]:
		_mesh(Shapes.tube([Vector3(1.08 + d, 2.264, Z + 0.029), Vector3(1.083 + d * 1.4, 1.95, Z + 0.036), Vector3(1.08, 1.6, Z + 0.036)], 0.0014, 5, 5), cord)
	_mesh(Shapes.lathe([[0.004, 0.0], [0.0085, 0.002], [0.0088, 0.008], [0.006, 0.026], [0.0035, 0.036], [0.0, 0.037]], 14), cream, Vector3(1.08, 1.566, Z + 0.036))


## Plastic cable trunking behind the desk, painted over with the wall, with sockets in
## it. It ends behind the cabinet and the rack.
func _build_trunking() -> void:
	const Y := 0.9
	var body := _mat(Color("8f8e76"), 0.6)
	var seam := _mat(Color("5e5b4d"), 0.6)
	var middle := Vector3(-0.15, Y, -0.75)
	const LONG := 3.9
	var half := PackedVector2Array([Vector2(0.03, 0.03), Vector2(0.03, 0.033), Vector2(0.036, 0.033), Vector2(0.036, 0.046), Vector2(0.032, 0.05), Vector2(0.0, 0.05)])
	var lid := PackedVector2Array([Vector2(0.03, -0.03), Vector2(0.038, -0.03), Vector2(0.041, -0.027), Vector2(0.041, 0.027), Vector2(0.038, 0.03), Vector2(0.03, 0.03)])
	var profile := PackedVector2Array()
	for i in half.size():
		var q := half[half.size() - 1 - i]
		profile.append(Vector2(q.x, -q.y))
	profile.append_array(lid.slice(1))
	profile.append_array(half.slice(1))
	_mesh(Shapes.moulding(profile, LONG), body, middle)
	for side in [-1.0, 1.0]:
		_box(Vector3(0.006, 0.104, 0.044), middle + Vector3(side * LONG * 0.5, 0, 0.022), body, null, 0.002)
	for y in [-0.0315, 0.0315]:
		_mesh(Shapes.moulding(PackedVector2Array([Vector2(0.0306, y - 0.0015), Vector2(0.0306, y + 0.0015)]), LONG), seam, middle)

	for x in [-0.6585, -0.5815, 0.6215, 0.6985]:
		_socket(Vector3(x, Y, -0.709), self)
	# A single one low on the wall, for the power strip under the desk.
	_box(Vector3(0.082, 0.078, 0.008), Vector3(0.62, 0.32, -0.746), _mat(Color("a7a28a"), 0.5), null, 0.002)
	_socket(Vector3(0.62, 0.32, -0.746), self)
	# Two network outlets beside the desk sockets, one with its shutter pushed in.
	var net := Vector3(0.792, Y, -0.709)
	_box(Vector3(0.074, 0.07, 0.008), net + Vector3(0, 0, 0.003), _mat(Color("bdb89f"), 0.5), null, 0.0025)
	for x in [-0.016, 0.016]:
		_box(Vector3(0.022, 0.024, 0.003), net + Vector3(x, -0.004, 0.0075), _mat(Color("a7a28a"), 0.5))
		_box(Vector3(0.014, 0.011, 0.001), net + Vector3(x, -0.005, 0.0092), _mat(BLACK, 0.6), null, 0.0)
	_box(Vector3(0.05, 0.008, 0.0012), net + Vector3(0, 0.022, 0.0075), _mat(PAPER), null, 0.0)
	# Something is plugged in; its lead drops behind the desk.
	var plug := Vector3(0.6985, Y, -0.6985)
	_mesh(Shapes.lathe([[0.0165, 0.0], [0.0175, 0.003], [0.017, 0.012], [0.012, 0.018], [0.0, 0.019]], 20), _mat(BLACK, 0.4), plug).rotation.x = PI * 0.5
	_mesh(Shapes.tube([plug + Vector3(0, -0.01, 0.012), plug + Vector3(0.001, -0.03, 0.012), plug + Vector3(0.006, -0.09, 0.006), plug + Vector3(-0.004, -0.26, 0.004)], 0.0035, 5), _mat(BLACK, 0.6))


## A square plate with a round socket sunk into a collar, facing +Z.
func _socket(at: Vector3, parent: Node3D) -> void:
	var plate := _mat(Color("bdb89f"), 0.5)
	_box(Vector3(0.074, 0.07, 0.008), at + Vector3(0, 0, 0.003), plate, parent, 0.0025)
	_mesh(Shapes.lathe([[0.0235, 0.0], [0.0235, 0.003], [0.0225, 0.004], [0.0205, 0.004], [0.019, 0.0006]], 24), plate, at + Vector3(0, 0, 0.007), parent).rotation.x = PI * 0.5
	_mesh(Shapes.lathe([[0.0195, 0.0], [0.0, 0.0]], 24), _mat(Color("8f8b77"), 0.5), at + Vector3(0, 0, 0.0078), parent).rotation.x = PI * 0.5
	for x in [-0.0075, 0.0075]:
		_cylinder(0.0024, 0.001, at + Vector3(x, 0, 0.0083), _mat(BLACK, 0.6), parent, -1.0, 8).rotation.x = PI * 0.5
	for y in [-0.0165, 0.0165]:
		_box(Vector3(0.005, 0.005, 0.0024), at + Vector3(0, y, 0.0088), _mat(Color("a4a6a6"), 0.25), parent, 0.0)


## Carpet tiles, laid with the nap turned a quarter from one to the next.
func _build_carpet() -> void:
	_box(Vector3(5.4, 0.1, 5.6), Vector3(0, -0.0525, 1.95), _mat(Color("252b32")), null, 0.0)
	var naps := [_grained(Color("56616d"), "carpet", 3.4), _grained(Color("525d69"), "carpet", 3.4)]
	naps[0].uv1_scale.x = 2.0
	naps[1].uv1_scale.z = 2.0
	var tile := Shapes.tile(Vector2(0.4975, 0.4975), 0.002)
	for i in 11:
		for j in 11:
			_mesh(tile, naps[(i + j) % 2], Vector3(-2.5 + i * 0.5, 0, -0.5 + j * 0.5))


## A suspended ceiling: mineral-fibre tiles that hang a little below a metal grid.
func _build_ceiling(film: Material) -> void:
	var metal := _mat(Color("b3b0a0"), 0.5)
	_box(Vector3(6.0, 0.1, 6.0), Vector3(0, 2.763, 2.0), _mat(Color("4b4a42")), null, 0.0)
	# Whole tiles in the middle, cut ones along the walls.
	var xs := [-2.6, -2.1, -1.5, -0.9, -0.3, 0.3, 0.9, 1.5, 2.1, 2.6]
	var zs := [-0.75, -0.3, 0.3, 0.9, 1.5, 2.1, 2.7, 3.3, 3.9, 4.65]
	for x in xs.slice(1, -1):
		_box(Vector3(0.024, 0.004, 5.4), Vector3(x, 2.7118, 1.95), metal, null, 0.0)
	for z in zs.slice(1, -1):
		_box(Vector3(5.2, 0.004, 0.024), Vector3(0, 2.7115, z), metal, null, 0.0)
	var fibre := _grained(Color("c9c6b4"), "speck", 4.5)
	# Where the light fittings and the vent take the place of tiles.
	var taken := [Vector2i(2, 3), Vector2i(2, 4), Vector2i(6, 3), Vector2i(6, 4), Vector2i(3, 1)]
	for i in xs.size() - 1:
		for j in zs.size() - 1:
			if Vector2i(i, j) in taken:
				continue
			var size := Vector2(xs[i + 1] - xs[i], zs[j + 1] - zs[j])
			_mesh(Shapes.tile(size - Vector2(0.03, 0.03), 0.007), fibre,
				Vector3(xs[i] + size.x * 0.5, 2.702, zs[j] + size.y * 0.5)).rotation.x = PI
	# An angle runs round the walls to carry the edges.
	_along_walls(PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.002, 0.0), Vector2(0.002, 0.018), Vector2(0.02, 0.018), Vector2(0.02, 0.022)]), 2.688, metal)

	_light_fitting(Vector3(1.2, 2.712, 1.5), true)
	_light_fitting(Vector3(-1.2, 2.712, 1.5), false)
	_water_stain(Vector3(-0.72, 2.7008, 0.385), film)

	# Air vent: a pressed frame with slanting blades over a dark duct.
	var vent := Node3D.new()
	add_child(vent)
	vent.position = Vector3(-0.6, 2.712, 0.0)
	vent.rotation.x = PI * 0.5
	var pressed := PackedVector2Array([Vector2(-0.001, 0.0), Vector2(0.012, 0.0), Vector2(0.018, 0.006), Vector2(0.018, 0.012), Vector2(0.012, 0.05), Vector2(0.01, 0.054), Vector2(0.0, 0.054)])
	_frame(Vector2(0.46, 0.46), Vector3.ZERO, pressed, _mat(Color("bdbaaa"), 0.5), vent)
	_quad(Vector2(0.47, 0.47), Vector3(0, 0, 0.0025), _mat(Color("191a19")), vent)
	for i in 13:
		_box(Vector3(0.46, 0.03, 0.0016), Vector3(0, -0.21 + i * 0.035, 0.009), _mat(Color("9d9a8b"), 0.5), vent, 0.0).rotation.x = 0.42
	for x in [-0.115, 0.115]:
		_box(Vector3(0.004, 0.46, 0.004), Vector3(x, 0, 0.0165), _mat(Color("bdbaaa"), 0.5), vent, 0.0)
	for x in [-0.255, 0.255]:
		_cylinder(0.005, 0.002, Vector3(x, 0, 0.0165), _mat(Color("8d8a7e"), 0.3), vent, -1.0, 10).rotation.x = PI * 0.5

	# A smoke detector, and a sprinkler head.
	var white := _mat(Color("d5d3c6"), 0.5)
	var alarm := _mesh(Shapes.lathe([[0.056, 0.0], [0.056, 0.01], [0.053, 0.013], [0.05, 0.013], [0.05, 0.017], [0.053, 0.0175],
		[0.051, 0.028], [0.043, 0.036], [0.024, 0.039], [0.022, 0.0375], [0.02, 0.039], [0.0, 0.04]], 24), white, Vector3(0.6, 2.702, 0.0))
	alarm.rotation.x = PI
	_mesh(Shapes.lathe([[0.0505, 0.0], [0.0505, 0.005]], 32), _mat(Color("3a3a36"), 0.6), Vector3(0.6, 2.6895, 0.0)).rotation.x = PI
	_box(Vector3(0.006, 0.003, 0.006), Vector3(0.6, 2.6645, 0.034), _mat(Color("b3261e"), 0.3))
	var brass := _mat(Color("a08a52"), 0.3)
	var head := Vector3(-1.8, 2.702, 0.0)
	_mesh(Shapes.lathe([[0.036, 0.0], [0.034, 0.004], [0.016, 0.007], [0.009, 0.007], [0.009, 0.02], [0.0, 0.021]], 24), white, head).rotation.x = PI
	for x in [-0.009, 0.009]:
		_rod(head + Vector3(x, -0.018, 0), head + Vector3(x * 0.5, -0.045, 0), 0.0018, brass)
	_rod(head + Vector3(0, -0.02, 0), head + Vector3(0, -0.044, 0), 0.0022, _mat(Color("b3261e"), 0.3))
	_cylinder(0.014, 0.002, head + Vector3(0, -0.046, 0), brass, null, -1.0, 16)


## A fluorescent fitting: a steel tray with a shaped reflector, two tubes and a louvre.
## In the working one only a single tube still burns.
func _light_fitting(at: Vector3, works: bool) -> void:
	var enamel := _mat(Color("d5d3c6"), 0.5)
	var bright := _mat(Color("c3c4bb"), 0.4)
	var fit := Node3D.new()
	add_child(fit)
	fit.position = at
	fit.rotation.x = PI * 0.5  # x across, y along the tubes, z down
	var tray := PackedVector2Array([Vector2(0.012, 0.0), Vector2(0.066, 0.0), Vector2(0.07, 0.003), Vector2(0.07, 0.016), Vector2(0.066, 0.02),
		Vector2(0.02, 0.026), Vector2(0.014, 0.029), Vector2(0.0, 0.029)])
	_frame(Vector2(0.53, 1.142), Vector3.ZERO, tray, enamel, fit)
	_box(Vector3(0.578, 1.19, 0.014), Vector3(0, 0, 0.007), enamel, fit, 0.0)  # keeps the light in
	# The reflector curves up around each tube, with a ridge between them.
	var wings := PackedVector2Array()
	for i in 25:
		var x := i / 24.0 * 2.0 - 1.0
		wings.append(Vector2(0.008 + 0.042 * pow(absf(absf(x) * 2.0 - 1.0), 2.2), x * 0.265))
	_mesh(Shapes.moulding(wings, 1.142), bright, Vector3.ZERO, fit).rotation.z = PI * 0.5

	var glow: StandardMaterial3D
	if works:
		glow = _glow(Color("d8f0dc"))
		glow.emission_energy_multiplier = 1.4
	for side in [-1.0, 1.0]:
		var x: float = side * 0.1325
		var lit: bool = works and side < 0.0
		_cylinder(0.013, 1.06, Vector3(x, 0, 0.032), glow if lit else _mat(Color("a3a79e"), 0.3), fit, -1.0, 16)
		for end in [-1.0, 1.0]:
			if not lit:  # burnt dark at the ends
				_cylinder(0.0132, 0.05, Vector3(x, end * 0.505, 0.032), _mat(Color("55564f"), 0.3), fit, -1.0, 16)
			_cylinder(0.0137, 0.018, Vector3(x, end * 0.537, 0.032), _mat(Color("a4a6a6"), 0.25), fit, -1.0, 16)
			_box(Vector3(0.036, 0.022, 0.04), Vector3(x, end * 0.558, 0.028), enamel, fit)

	# The louvre: blades that are thickest at the bottom, and a spine.
	var blade := PackedVector2Array([Vector2(0.044, -0.0008), Vector2(0.066, -0.0035), Vector2(0.068, 0.0), Vector2(0.066, 0.0035), Vector2(0.044, 0.0008)])
	for i in 11:
		_mesh(Shapes.moulding(blade, 0.53), bright, Vector3(0, (i - 5) * 0.1035, 0), fit)
	for x in [-0.26, 0.0, 0.26]:
		_mesh(Shapes.moulding(blade, 1.142), bright, Vector3(x, 0, 0.0005), fit).rotation.z = PI * 0.5


## An old leak that spread from the edge of a tile: pale, with a tide line where it dried.
func _water_stain(at: Vector3, m: Material) -> void:
	const R := 0.15
	var stain := Shapes.lathe([[R, 0.0], [R * 0.93, 0.0], [R * 0.8, 0.0], [R * 0.55, 0.0], [0.0, 0.0]], 40)
	var verts: PackedVector3Array = stain[Mesh.ARRAY_VERTEX]
	var colors := PackedColorArray()
	for i in verts.size():
		var k := Vector2(verts[i].x, verts[i].z).length() / R
		var a := atan2(verts[i].z, verts[i].x)
		colors.append(Color(0.24, 0.18, 0.09, 0.0 if k > 0.98 else (0.3 if k > 0.9 else (0.11 if k > 0.6 else 0.15))))
		verts[i] *= 1.0 + 0.12 * sin(a * 2.0 + 0.6) + 0.06 * sin(a * 3.0) + 0.02 * sin(a * 7.0 + 1.0)
		verts[i].z = minf(verts[i].z, 0.055)  # it stops at the edge of the tile
	stain[Mesh.ARRAY_VERTEX] = verts
	stain[Mesh.ARRAY_COLOR] = colors
	_mesh(stain, m, at).rotation.x = PI


## A steel panel radiator under the window, with its valve and pipes.
func _build_radiator() -> void:
	var enamel := _mat(Color("b9b5a2"), 0.5)
	var shade := _mat(Color("8f8b7a"), 0.5)
	var chrome := _mat(Color("a4a6a6"), 0.25)
	var at := Vector3(-0.08, 0.33, -0.655)
	# Flutes are pressed into the panel, fading out towards the flat rim.
	var rows: Array[PackedVector3Array] = []
	for r in [[-0.21, -0.012, 0.0], [-0.206, -0.002, 0.0], [-0.178, 0.0, 0.0], [-0.16, 0.0, 1.0],
			[0.16, 0.0, 1.0], [0.178, 0.0, 0.0], [0.206, -0.002, 0.0], [0.21, -0.012, 0.0]]:
		var row := PackedVector3Array()
		for i in 18 * 4 + 1:
			var wave := 1.0 if i % 4 > 1 else 0.0
			row.append(Vector3(-0.48 + i / 72.0 * 0.96, float(r[1]) - 0.009 * wave * float(r[2]), r[0]))
		rows.append(row)
	_mesh(Shapes.grid(rows), enamel, at).rotation.x = PI * 0.5
	_box(Vector3(0.958, 0.41, 0.012), at + Vector3(0, 0, -0.056), shade)
	# Covers at the sides.
	for side in [-1.0, 1.0]:
		_box(Vector3(0.004, 0.4, 0.066), at + Vector3(side * 0.481, 0, -0.033), enamel, null, 0.0015)
	# Valve with a numbered head on the left, bleed screw on the right, pipes into the floor.
	for side in [-1.0, 1.0]:
		var x: float = at.x + side * 0.51
		_rod(Vector3(at.x + side * 0.48, 0.15, at.z - 0.03), Vector3(x, 0.15, at.z - 0.03), 0.009, chrome)
		_rod(Vector3(x, 0.0, at.z - 0.03), Vector3(x, 0.165, at.z - 0.03), 0.0075, enamel)
		_cylinder(0.013, 0.026, Vector3(x, 0.15, at.z - 0.03), chrome, null, -1.0, 6)
		_mesh(Shapes.lathe([[0.02, 0.0], [0.019, 0.004], [0.009, 0.006]], 16), enamel, Vector3(x, 0.0, at.z - 0.03))
	_mesh(Shapes.lathe([[0.012, 0.0], [0.017, 0.004], [0.019, 0.01], [0.019, 0.042], [0.016, 0.047], [0.0, 0.048]], 20), _mat(PAPER, 0.5), Vector3(at.x - 0.51, 0.165, at.z - 0.03))
	_cylinder(0.0194, 0.003, Vector3(at.x - 0.51, 0.18, at.z - 0.03), _mat(Color("4d4b44"), 0.6), null, -1.0, 20)
	_cylinder(0.006, 0.012, at + Vector3(0.49, 0.18, -0.03), chrome, null, -1.0, 6).rotation.z = PI * 0.5


## A cactus in a terracotta pot, on the window sill.
func _build_cactus() -> void:
	var at := Vector3(0.62, 1.38, -0.655)
	var clay := _mat(Color("a65a3a"))
	_mesh(Shapes.lathe([[0.04, 0.0], [0.05, 0.004], [0.053, 0.012], [0.051, 0.013], [0.048, 0.006], [0.0, 0.005]], 36), _mat(Color("8f4c31")), at)
	_mesh(Shapes.lathe([[0.03, 0.006], [0.031, 0.007], [0.0405, 0.051]], 36), clay, at)
	_mesh(Shapes.lathe([[0.0405, 0.0505], [0.0455, 0.051], [0.0465, 0.053], [0.0475, 0.068], [0.0465, 0.0705], [0.044, 0.0705], [0.0425, 0.069], [0.041, 0.058]], 36), _mat(Color("b06443")), at)
	_mesh(Shapes.lathe([[0.042, 0.061], [0.024, 0.0645], [0.0, 0.066]], 24), _mat(Color("3a2b20")), at)
	# Pebbles on the soil.
	var dice := RandomNumberGenerator.new()
	dice.seed = 9
	for i in 8:
		var a := i * 2.4
		var r := dice.randf_range(0.033, 0.0385)
		var stone := _ball(dice.randf_range(0.0022, 0.0038), at + Vector3(cos(a) * r, 0.0635, sin(a) * r),
			_mat([Color("8b8370"), Color("a99e82"), Color("6b6250")][i % 3]), null, 6)
		stone.scale.y = 0.7
	_ribbed(at + Vector3(-0.004, 0.06, -0.004), [[0.02, 0.0], [0.0265, 0.012], [0.0305, 0.034], [0.0315, 0.06], [0.0305, 0.086], [0.0265, 0.107], [0.0195, 0.122], [0.011, 0.13], [0.0, 0.131]], 11, 6, dice)
	_ribbed(at + Vector3(0.0265, 0.06, 0.012), [[0.007, 0.0], [0.0115, 0.006], [0.0135, 0.016], [0.0125, 0.026], [0.008, 0.034], [0.0, 0.037]], 8, 4, dice)
	# One flower, a little to the side of the crown.
	var bloom := at + Vector3(0.006, 0.187, 0.006)
	var out := Vector3(0.35, 1.0, 0.45).normalized()
	var side := out.cross(Vector3.RIGHT).normalized()
	for ring in [[11, 0.017, 0.75, Color("b0607a")], [8, 0.014, 0.35, Color("cc8a9a")]]:
		var petals := []
		for i in ring[0]:
			var way := side.rotated(out, i * TAU / ring[0] + ring[2])
			petals.append([bloom + way * 0.003, bloom + (way * ring[2] + out).normalized() * ring[1], 0.0034])
		_mesh(Shapes.spikes(petals), _mat(ring[3], 0.6))
	_ball(0.0028, bloom + out * 0.007, _mat(Color("d9b35a")), null, 8)


## The ribbed body of a cactus, from a list of [radius, height], with spines along the
## ribs. `detail` is the number of points round each rib.
func _ribbed(at: Vector3, profile: Array, ribs: int, detail: int, dice: RandomNumberGenerator) -> void:
	var rows: Array[PackedVector3Array] = []
	var steps := profile.size() * 2 - 1
	for j in steps:
		# Rounded off between the given points.
		var k := j / 2.0
		var i := mini(int(k), profile.size() - 2)
		var p := func(n: int) -> Vector2:
			var q: Array = profile[clampi(n, 0, profile.size() - 1)]
			return Vector2(q[0], q[1])
		var ring: Vector2 = (p.call(i) as Vector2).cubic_interpolate(p.call(i + 1), p.call(i - 1), p.call(i + 2), k - i)
		var row := PackedVector3Array()
		for s in ribs * detail + 1:
			var a := s * TAU / (ribs * detail)
			var r := maxf(ring.x, 0.0) * (0.8 + 0.2 * sqrt(absf(cos(a * ribs * 0.5))))
			row.append(Vector3(cos(a) * r, ring.y, sin(a) * r))
		rows.append(row)
	var body := Shapes.grid(rows)
	# Darker down in the grooves.
	var colors := PackedColorArray()
	for v: Vector3 in body[Mesh.ARRAY_VERTEX]:
		var crest := sqrt(absf(cos(atan2(v.z, v.x) * ribs * 0.5)))
		colors.append(Color("2f5236").lerp(Color("6f9a5c"), crest * 0.85))
	body[Mesh.ARRAY_COLOR] = colors
	_mesh(body, _mat(Color.WHITE, 0.6), at)

	var tufts := []
	var spines := []
	for rib in ribs:
		var a := rib * TAU / ribs
		for j in range(1, rows.size() - 1):
			if (j + rib) % 2:
				continue
			var spot := rows[j][rib * detail]
			var slope := rows[j + 1][rib * detail] - rows[j - 1][rib * detail]
			var out := slope.cross(Vector3(-sin(a), 0, cos(a))).normalized()
			if out.dot(Vector3(cos(a), 0.2, sin(a))) < 0.0:
				out = -out
			tufts.append([spot - out * 0.0004, spot + out * 0.0014, 0.0013])
			for s in 5:
				var lean := Vector3(-sin(a), 0, cos(a)) * cos(s * TAU / 5.0) + slope.normalized() * sin(s * TAU / 5.0)
				spines.append([spot, spot + (out + lean * dice.randf_range(0.7, 1.2)).normalized() * dice.randf_range(0.006, 0.0095), 0.00042])
	_mesh(Shapes.spikes(tufts), _mat(Color("d9d2b4")), at)
	_mesh(Shapes.spikes(spines), _mat(Color("cdbb8c")), at)


# --- beyond the window ---

## Height of the fields: gentle swells that rise towards the mountains.
func _field(x: float, z: float) -> float:
	var far := smoothstep(-15.0, -100.0, z)
	return -1.9 + far * 2.4 + sin(x * 0.09 + z * 0.06) * 0.55 * (0.4 + far) \
		+ sin(x * 0.21 - z * 0.13 + 2.0) * 0.25 + sin(x * 0.045 + 1.3) * 0.9 * far


func _build_outside() -> void:
	# Night sky: a little glow over the horizon, dark above.
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.5, 0.72, 0.86, 1.0])
	g.colors = PackedColorArray([Color("040914"), Color("071326"), Color("0f2740"), Color("23465a"), Color("2d5563")])
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill_to = Vector2(0, 1)
	gt.width = 8
	gt.height = 256
	var sky := _flat(Color.WHITE)
	sky.albedo_texture = gt
	_quad(Vector2(420, 90), Vector3(0, 41, -170), sky)

	# Stars, thicker along a faint Milky Way.
	var star := QuadMesh.new()
	star.size = Vector2(0.5, 0.5)
	var star_mat := _flat(Color.WHITE)
	star_mat.albedo_texture = Shapes.radial(Color.WHITE, Color(1, 1, 1, 0), 0.3)
	star_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	star.material = star_mat
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = star
	mm.instance_count = 1500
	for i in mm.instance_count:
		var at := Vector3(_rng.randf_range(-120, 120), _rng.randf_range(4, 80), -165)
		var bright := pow(_rng.randf(), 3.0)
		if i % 2:
			var along := _rng.randf_range(-90, 90)
			at = Vector3(along, 32.0 + along * 0.55 + _rng.randfn(0.0, 5.0), -165)
			bright *= 0.5
		var c := Color("bcd6ff").lerp(Color("ffe2c0"), _rng.randf()) * (0.22 + bright)
		c.a = smoothstep(4.0, 16.0, at.y)
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * (0.7 + bright * 1.3)), at))
		mm.set_instance_color(i, c)
	var stars := MultiMeshInstance3D.new()
	stars.multimesh = mm
	add_child(stars)

	# The moon, low over the mountains on the right.
	var halo := _flat(Color.WHITE)
	halo.albedo_texture = Shapes.radial(Color(0.6, 0.78, 0.9, 0.32), Color(0.3, 0.5, 0.65, 0), 0.35)
	halo.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var moon_at := Vector3(6.0, 16.5, -160)
	_quad(Vector2(34, 34), moon_at, halo)
	var face := _drawn(Vector2i(128, 128), _draw_moon, false)
	face.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_quad(Vector2(5.4, 5.4), moon_at + Vector3(0, 0, 1), face)

	# Green fields, their colour shifting a little from one to the next.
	var tint := FastNoiseLite.new()
	tint.seed = 3
	tint.frequency = 0.035
	var grass := _painted()
	_mesh(Shapes.terrain(Rect2(-85, -108, 170, 102), Vector2i(80, 48), _field, func(at: Vector3) -> Color:
		return Color("4c8a3c").lerp(Color("8aa84a"), clampf(0.4 + tint.get_noise_2d(at.x, at.z * 1.6) * 1.3, 0.0, 1.0))), grass).layers = OUTSIDE

	# Mountains: sharp ridges out of folded noise, grass at the foot, then rock, then snow.
	var n := FastNoiseLite.new()
	n.seed = 21
	n.frequency = 0.021
	n.fractal_type = FastNoiseLite.FRACTAL_RIDGED
	n.fractal_octaves = 5
	var peaks := func(x: float, z: float) -> float:
		var rise := smoothstep(-92.0, -132.0, z)
		return -0.6 + rise * (5.0 + n.get_noise_2d(x, z) * 6.5 + sin(x * 0.05 + 0.6) * 1.6)
	_mesh(Shapes.terrain(Rect2(-130, -146, 260, 54), Vector2i(200, 44), peaks, func(at: Vector3) -> Color:
		var rough := tint.get_noise_2d(at.x * 5.0, at.z * 5.0)
		var c := Color("4c7a3c").lerp(Color("6d7470"), smoothstep(1.5, 4.0, at.y + rough * 2.0))
		return c.lerp(Color("e8eef2"), smoothstep(7.0, 8.6, at.y + rough * 2.5))), grass).layers = OUTSIDE

	# Moonlight, for the landscape only.
	var moon := DirectionalLight3D.new()
	moon.light_color = Color("b4cdea")
	moon.light_energy = 0.75
	moon.light_cull_mask = OUTSIDE
	moon.rotation = Vector3(deg_to_rad(-28), deg_to_rad(62), 0)
	add_child(moon)


## Landscape: coloured per vertex and lit only by the moon.
func _painted() -> StandardMaterial3D:
	var m := _mat(Color.WHITE, 1.0).duplicate() as StandardMaterial3D
	m.metallic_specular = 0.0
	return m


# --- the desk and what is on it ---

func _build_desk() -> void:
	# 1.1 m deep: a tube monitor needs that much to stand at a comfortable distance.
	# The laminate lies in a band of dark plastic that goes round the edge.
	var laminate := _grained(Color("966844"), "wood", 1.0)
	laminate.albedo_texture = Shapes.laminate()
	laminate.roughness = 0.5
	laminate.uv1_scale = Vector3(1 / 2.4, 1 / 1.2, 1 / 1.2)
	laminate.uv1_offset = Vector3(0.5, 0.5, 0.6)
	var steel := _mat(Color("605d52"), 0.5)
	var fold := _mat(Color("716d60"), 0.5)
	var chrome := _mat(Color("a4a6a6"), 0.25)
	var edge := _mat(Color("38281c"), 0.6)
	var flat := Vector3(-PI * 0.5, 0, 0)
	_mesh(Shapes.loft([[2.293, 1.105, 0.0165, 0.0], [2.293, 1.105, 0.0165, -0.004]], true, false), laminate, Vector3(0, TOP, -0.119)).rotation = flat
	_mesh(Shapes.loft([[2.293, 1.105, 0.0165, -0.0006], [2.297, 1.109, 0.0185, -0.0006], [2.300, 1.112, 0.020, -0.0028], [2.300, 1.112, 0.020, -0.0365],
		[2.296, 1.108, 0.018, -0.0395]], false), edge, Vector3(0, TOP, -0.119)).rotation = flat

	# Steel under it: a panel at each end, between two posts on levelling feet.
	for x: float in [-1.1, 1.1]:
		for z: float in [-0.6, 0.35]:
			_box(Vector3(0.05, 0.673, 0.05), Vector3(x, 0.3635, z), steel, null, 0.009)
			_mesh(Shapes.lathe([[0.021, 0.0], [0.021, 0.006], [0.017, 0.011], [0.006, 0.012]], 14), _mat(BLACK, 0.5), Vector3(x, 0, z))
			_cylinder(0.006, 0.02, Vector3(x, 0.02, z), chrome, null, -1.0, 10)
		_box(Vector3(0.026, 0.60, 0.91), Vector3(x, 0.375, -0.125), steel)
		_box(Vector3(0.042, 0.05, 0.91), Vector3(x, 0.075, -0.125), fold, null, 0.005)
		_box(Vector3(0.042, 0.04, 0.91), Vector3(x, 0.679, -0.125), fold, null, 0.005)
	# The rail under the front, and the modesty panel with its folded lower edge.
	_box(Vector3(1.735, 0.04, 0.022), Vector3(-0.2125, 0.679, 0.352), fold)
	_box(Vector3(2.15, 0.35, 0.014), Vector3(0, 0.525, -0.555), steel, null, 0.002)
	_box(Vector3(2.15, 0.014, 0.03), Vector3(0, 0.352, -0.545), fold, null, 0.003)
	for x: float in [-0.72, 0.0, 0.52]:
		_box(Vector3(0.05, 0.32, 0.012), Vector3(x, 0.525, -0.546), fold, null, 0.004)
		for y: float in [0.40, 0.65]:
			_mesh(Shapes.lathe([[0.006, 0.0], [0.005, 0.002], [0.0, 0.0026]], 10), chrome, Vector3(x, y, -0.540)).rotation.x = PI * 0.5
	_build_pedestal(steel, fold, chrome)
	_build_grommet()
	_build_bin()
	_build_power_strip()
	# Nothing casts a shadow right at the floor, so the feet get a soft one of their own.
	for s in [[-1.1, 0.35, 0.16, 0.16], [0.86, -0.12, 0.62, 1.16], [-0.82, 0.1, 0.36, 0.36], [0.25, -0.45, 0.48, 0.18], [0.0, 0.98, 0.86, 0.86]]:
		_shadow(Vector2(s[2], s[3]), Vector3(s[0], 0.0024 - TOP, s[1]))


## The drawers: a steel case with the fronts set back a little inside it.
func _build_pedestal(steel: Material, fold: Material, chrome: Material) -> void:
	var putty := _mat(Color("b6ab8c"), 0.5)
	var pale := _mat(Color("c2b89a"), 0.5)
	var dark := _mat(Color("24231f"))
	var sheet := _drawn(DESK_SHEET, _draw_desk_sheet)
	_box(Vector3(0.36, 0.05, 0.88), Vector3(0.86, 0.025, -0.14), dark, null, 0.0)
	_box(Vector3(0.40, 0.64, 0.92), Vector3(0.86, 0.37, -0.13), dark, null, 0.0)
	for x: float in [-0.204, 0.204]:
		_box(Vector3(0.012, 0.65, 0.97), Vector3(0.86 + x, 0.37, -0.113), steel, null, 0.003)
	_box(Vector3(0.40, 0.012, 0.95), Vector3(0.86, 0.051, -0.105), steel, null, 0.003)
	_box(Vector3(0.40, 0.012, 0.95), Vector3(0.86, 0.689, -0.105), steel, null, 0.003)
	# A pressed panel in the side towards your knees.
	_box(Vector3(0.004, 0.53, 0.78), Vector3(0.6495, 0.37, -0.12), fold, null, 0.0015)
	var y := 0.6805
	for i in 3:
		var h: float = [0.148, 0.148, 0.312][i]
		y -= h * 0.5
		_mesh(Shapes.loft([[0.378, h - 0.010, 0.004, 0.0], [0.386, h - 0.002, 0.006, -0.006], [0.386, h - 0.002, 0.006, -0.024]], true, false),
			putty, Vector3(0.86, y, 0.367))
		var top := y + h * 0.5
		# A cup to pull it by, in a shallow pressing, and a card in a frame.
		_mesh(Shapes.loft([[0.128, 0.040, 0.010, 0.0012], [0.132, 0.044, 0.012, 0.0]], true, false), pale, Vector3(0.86, top - 0.093, 0.367))
		_mesh(_cup_pull(), _mat(Color("85867f"), 0.25), Vector3(0.86, top - 0.103, 0.368))
		_box(Vector3(0.076, 0.028, 0.004), Vector3(0.86, top - 0.036, 0.367), chrome, null, 0.0015)
		_card(Vector2(0.068, 0.020), Vector3(0.86, top - 0.036, 0.3702), 0.0, sheet, Rect2(0, i * 80, 272, 80))
		y -= h * 0.5 + 0.005
	# The lock, with its key left in.
	var lock := Vector3(1.012, 0.642, 0.367)
	_mesh(Shapes.lathe([[0.0125, 0.0], [0.0125, 0.002], [0.0105, 0.004], [0.008, 0.004], [0.008, 0.0032], [0.0, 0.0032]], 20), chrome, lock).rotation.x = PI * 0.5
	_box(Vector3(0.0022, 0.007, 0.012), lock + Vector3(0, 0, 0.009), chrome).rotation.z = 0.7
	_box(Vector3(0.0030, 0.019, 0.015), lock + Vector3(0, 0, 0.021), chrome, null, 0.0013).rotation.z = 0.7
	_card(Vector2(0.068, 0.034), Vector3(0.647, 0.60, 0.21), -PI * 0.5, sheet, Rect2(0, 240, 272, 136))


## Half a shell, open below.
func _cup_pull() -> Array:
	var rows: Array[PackedVector3Array] = []
	for j in 6:
		var a := j / 5.0 * PI * 0.55
		var row := PackedVector3Array()
		for i in 13:
			var k := sin((i / 6.0 - 1.0) * PI * 0.5)
			var bulge := pow(1.0 - pow(absf(k), 3.0), 0.5)
			row.append(Vector3(k * 0.053, cos(a) * 0.024 * bulge, sin(a) * 0.021 * bulge))
		rows.append(row)
	return Shapes.grid(rows)


## A card standing up, showing the part of a drawn sheet inside `cut`. It faces you, or
## to the side when turned by `yaw`.
func _card(dims: Vector2, at: Vector3, yaw: float, sheet: StandardMaterial3D, cut: Rect2) -> void:
	var stand := Node3D.new()
	add_child(stand)
	stand.position = at
	stand.rotation = Vector3(PI * 0.5, yaw, 0)
	_sticker(dims, Vector3.ZERO, sheet, cut, stand, DESK_SHEET)


## The hole in the desk behind the computer, where its cables go down.
func _build_grommet() -> void:
	var plastic := _mat(Color("2c231c"), 0.5)
	var at := Vector3(0.40, TOP, -0.50)
	_mesh(Shapes.lathe([[0.037, 0.0], [0.037, 0.0015], [0.0345, 0.0032], [0.030, 0.0032], [0.028, 0.0012]], 24), plastic, at)
	_mesh(Shapes.lathe([[0.029, 0.0011], [0.0, 0.0011]], 24), _mat(Color("0c0b0a")), at)
	# The lid covers all but a slot at the back.
	var lid := _mesh(Shapes.loft([[0.053, 0.036, 0.012, 0.0032], [0.055, 0.038, 0.013, 0.0014]], true, false), _mat(Color("3a3027"), 0.5), at + Vector3(0, 0, 0.0075))
	lid.rotation.x = -PI * 0.5
	for i in 2:
		_mesh(Shapes.tube([Vector3(0.10 + i * 0.05, 0.80, -0.55), Vector3(0.14 + i * 0.05, 0.775, -0.60), Vector3(0.25 + i * 0.03, TOP + 0.005, -0.605 + i * 0.02),
			Vector3(0.355 + i * 0.015, TOP + 0.006, -0.565 + i * 0.01), Vector3(0.394 + i * 0.012, TOP + 0.013, -0.527), Vector3(0.396 + i * 0.012, TOP - 0.01, -0.517)], 0.0036, 4, 5),
			_mat([BLACK, Color("8f8a7a")][i], 0.6))


## The cards on the three drawers, and below them the tag with the desk's number.
func _draw_desk_sheet(c: Control) -> void:
	var font := c.get_theme_default_font()
	var ink := Color("27345a")
	c.draw_rect(Rect2(Vector2.ZERO, c.size), PAPER)
	for i in 3:
		c.draw_string(font, Vector2(0, 56 + i * 80), ["FORMS", "TAPE LOGS", "SKY CHARTS"][i], HORIZONTAL_ALIGNMENT_CENTER, 272, 42, ink)
	c.draw_rect(Rect2(0, 240, 272, 136), Color("a9aba6"))
	c.draw_rect(Rect2(8, 248, 256, 120), Color("4b4f50"), false, 3.0)
	c.draw_string(font, Vector2(0, 288), "RADIO OBSERVATORY", HORIZONTAL_ALIGNMENT_CENTER, 272, 23, Color("33373a"))
	c.draw_string(font, Vector2(0, 340), "No. 0417", HORIZONTAL_ALIGNMENT_CENTER, 272, 42, Color("33373a"))


## A waste bin with a rolled rim, and paper that was thrown at it.
func _build_bin() -> void:
	var tin := _mat(Color("3a4148"), 0.5)
	var at := Vector3(-0.82, 0, 0.1)
	_mesh(Shapes.lathe([[0.096, 0.0], [0.1, 0.004], [0.1, 0.012], [0.098, 0.016], [0.1245, 0.225], [0.1275, 0.228], [0.130, 0.272]], 36), tin, at)
	_mesh(Shapes.lathe([[0.130, 0.271], [0.1335, 0.272], [0.1355, 0.2755], [0.1345, 0.280], [0.131, 0.282], [0.1270, 0.2795], [0.1262, 0.272]], 36), _mat(Color("525a62"), 0.4), at)
	_mesh(Shapes.lathe([[0.1272, 0.276], [0.095, 0.01], [0.0, 0.01]], 36), _mat(Color("2a2f35"), 0.6), at)
	for i in 5:
		var out := Vector3(cos(i * 2.4), 0, sin(i * 2.4)) * (0.045 if i < 4 else 0.01)
		_crumple(at + out + Vector3(_rng.randf_range(-0.01, 0.01), 0.215 + i * 0.013, _rng.randf_range(-0.01, 0.01)), 0.043, i)
	_crumple(Vector3(-0.58, 0.033, 0.34), 0.037, 5)


## Sockets on the floor for the computer, the monitor, the phone and the lamp. One is free.
func _build_power_strip() -> void:
	var white := _mat(Color("c9c0a6"), 0.5)
	var grey := _mat(BEIGE_DARK, 0.5)
	var black := _mat(BLACK, 0.5)
	var hole := _mat(Color("0c0b0a"))
	var strip := Node3D.new()
	add_child(strip)
	strip.position = Vector3(0.25, 0, -0.45)
	var flat := Vector3(-PI * 0.5, 0, 0)
	_mesh(Shapes.loft([[0.352, 0.052, 0.010, 0.038], [0.358, 0.058, 0.012, 0.035], [0.362, 0.062, 0.013, 0.016]], true, false), white, Vector3.ZERO, strip).rotation = flat
	_mesh(Shapes.loft([[0.358, 0.058, 0.012, 0.016], [0.358, 0.058, 0.012, 0.0]], false, false), grey, Vector3.ZERO, strip).rotation = flat
	# The switch, tipped to "on".
	_box(Vector3(0.024, 0.003, 0.034), Vector3(-0.152, 0.0385, 0), black, strip, 0.001)
	_box(Vector3(0.017, 0.008, 0.027), Vector3(-0.152, 0.040, 0), _mat(Color("a23b32"), 0.4), strip, 0.0015).rotation.x = 0.14
	for i in 5:
		var x := -0.105 + i * 0.058
		_mesh(Shapes.lathe([[0.0245, 0.037], [0.0235, 0.0402], [0.020, 0.0385]], 18), grey, Vector3(x, 0, 0), strip)
		_mesh(Shapes.lathe([[0.0205, 0.0386], [0.0, 0.0386]], 14), hole, Vector3(x, 0, 0), strip)
		if i == 2:
			continue
		_mesh(Shapes.lathe([[0.0185, 0.0385], [0.0185, 0.048], [0.0155, 0.052], [0.0145, 0.066], [0.0075, 0.074], [0.0055, 0.086]], 14), black, Vector3(x, 0, 0), strip)
		# The cables gather behind the strip and go up together to the hole in the desk.
		var o := Vector3((i % 3 - 1) * 0.0085, 0, (i / 3) * 0.0085)
		_mesh(Shapes.tube([Vector3(0.25 + x, 0.082, -0.45), Vector3(0.25 + x, 0.125, -0.455), Vector3(lerpf(0.25 + x, 0.36, 0.55), 0.185 + i * 0.006, -0.49),
			Vector3(0.36, 0.27, -0.525) + o, Vector3(0.375, 0.45, -0.525) + o, Vector3(0.395, 0.62, -0.515) + o, Vector3(0.40, 0.705, -0.50) + o], 0.004, 4, 5), _mat(BLACK, 0.6))
	for p: Vector3 in [Vector3(0.3605, 0.285, -0.521), Vector3(0.379, 0.50, -0.519)]:
		_mesh(Shapes.loft([[0.029, 0.021, 0.008, 0.003], [0.029, 0.021, 0.008, -0.003]]), _mat(Color("c9c0a6"), 0.5), p).rotation = flat
	# Its own cable, to the socket in the wall.
	_mesh(Shapes.tube([Vector3(0.428, 0.018, -0.45), Vector3(0.475, 0.012, -0.45), Vector3(0.545, 0.0065, -0.49), Vector3(0.53, 0.0065, -0.60),
		Vector3(0.59, 0.03, -0.69), Vector3(0.62, 0.17, -0.708), Vector3(0.62, 0.285, -0.712)], 0.0045, 5, 5), _mat(BLACK, 0.6))
	_mesh(Shapes.loft([[0.030, 0.034, 0.012, 0.0], [0.036, 0.042, 0.014, -0.005], [0.036, 0.042, 0.014, -0.028]], true, false), black, Vector3(0.62, 0.305, -0.71))


func _build_monitor() -> void:
	var beige := _mat(BEIGE, 0.55)
	var dark := _mat(BEIGE_DARK, 0.6)
	var s := SCREEN_SIZE
	var m := Node3D.new()
	add_child(m)
	m.position = SCREEN_AT
	var line := _mat(Color("6d6552"))
	var ink := Color("5c5747")
	# A square cabinet: a soft dish round the glass, a flat front with crisp edges
	# whose chin bows down, then straight back before it narrows round the tube.
	var low := -0.008  # the front reaches further below the glass than above it
	_mesh(Shapes.loft([
		[s.x - 0.004, s.y - 0.004, 0.008, -0.004],
		[s.x + 0.004, s.y + 0.004, 0.009, 0.010],
		[s.x + 0.014, s.y + 0.014, 0.011, 0.022],
		[s.x + 0.030, s.y + 0.030, 0.015, 0.032],
		[s.x + 0.046, s.y + 0.046, 0.018, 0.037],
	], false, false, true), beige, Vector3.ZERO, m)
	_mesh(Shapes.loft([
		[s.x + 0.046, s.y + 0.046, 0.018, 0.037, 0.0, 0.0],
		[0.564, 0.460, 0.005, 0.037, low, 0.014],
		[0.570, 0.466, 0.007, 0.033, low, 0.014],
		[0.570, 0.466, 0.007, -0.070, low, 0.014],
		[0.560, 0.456, 0.006, -0.072, low, 0.012],
		[0.560, 0.456, 0.006, -0.077, low, 0.012],
		[0.564, 0.460, 0.007, -0.079, low, 0.012],
		[0.550, 0.446, 0.010, -0.120, low, 0.0],
		[0.530, 0.420, 0.012, -0.290, low, 0.0],
		[0.400, 0.310, 0.014, -0.365, low, 0.0],
		[0.400, 0.310, 0.014, -0.420, low, 0.0],
	], false), beige, Vector3.ZERO, m)
	# The seam between the front and the back shell, then vents over the top.
	_mesh(Shapes.loft([[0.562, 0.458, 0.006, -0.072, low, 0.012], [0.562, 0.458, 0.006, -0.077, low, 0.012]], false, false), line, Vector3.ZERO, m)
	for i in 11:
		var z := -0.135 - i * 0.0125
		var top := low + 0.223 - (-0.120 - z) * 0.0765
		for x in [-0.118, 0.118]:
			_box(Vector3(0.2, 0.003, 0.005), Vector3(x, top, z), line, m)

	# The speakers: a pod on each side, set back and turned outwards, with a
	# perforated metal grille over the whole front.
	var holes := _drawn(Vector2i(64, 64), _draw_grille)
	var face := Vector2(0.093, 0.362)
	for side in [-1.0, 1.0]:
		var pod := Node3D.new()
		m.add_child(pod)
		pod.position = Vector3(side * 0.304, -0.012, 0.0)
		pod.rotation.y = side * 0.28
		_mesh(Shapes.loft([[face.x - 0.001, face.y - 0.001, 0.003, -0.002], [face.x, face.y, 0.003, 0.0], [0.097, 0.366, 0.004, 0.0],
			[0.100, 0.369, 0.005, -0.003], [0.100, 0.369, 0.005, -0.075], [0.080, 0.340, 0.010, -0.115]], false), beige, Vector3.ZERO, pod)
		var grille := _quad(face, Vector3(0, 0, -0.001), holes, pod)
		var uvs: PackedVector2Array = grille.arrays[Mesh.ARRAY_TEX_UV]
		for i in uvs.size():
			uvs[i] *= (face / 0.0066).round()  # the drawing is one 6.6 mm tile
		grille.arrays[Mesh.ARRAY_TEX_UV] = uvs

	# On the chin: maker's mark, mode lights, picture buttons and power.
	_box(Vector3(0.017, 0.017, 0.002), Vector3(-0.193, -0.210, 0.0375), _mat(Color("4d5a78"), 0.35), m, 0.0005)
	_text("H", Vector3(-0.193, -0.210, 0.0388), 0.015, Color("e4e2d4"), m)
	_text("HELION", Vector3(-0.148, -0.2085, 0.0376), 0.016, ink, m)
	for i in 6:
		_box(Vector3(0.0036, 0.0036, 0.002), Vector3(-0.158 + i * 0.0115, -0.224, 0.0372), _mat(BLACK), m, 0.0)
	for i in 3:
		_round_button(Vector3(-0.074 + i * 0.022, -0.224, 0.037), 0.0066, beige, line, m)
	var power := Vector3(0.134, -0.222, 0.037)
	_round_button(power, 0.0125, beige, line, m)
	var ring := []
	for i in 13:
		var a := lerpf(0.6, TAU - 0.6, i / 12.0)
		ring.append(power + Vector3(sin(a) * 0.0042, cos(a) * 0.0042, 0.0042))
	_mesh(Shapes.tube(ring, 0.0005, 1, 4), dark, Vector3.ZERO, m)
	_box(Vector3(0.001, 0.005, 0.001), power + Vector3(0, 0.0032, 0.0042), dark, m, 0.0)
	_box(Vector3(0.006, 0.004, 0.003), Vector3(0.164, -0.222, 0.0375), _glow(GREEN), m)

	# The tilt-and-swivel stand: a ball joint in a collar, on a low round foot.
	var foot := Vector3(0, CASE_TOP - SCREEN_AT.y, -0.12)
	_mesh(Shapes.lathe([[0.150, 0.0], [0.153, 0.008], [0.146, 0.014], [0.102, 0.023], [0.092, 0.029], [0.090, 0.040],
		[0.0, 0.042]], 48), beige, foot, m)
	_mesh(Shapes.lathe([[0.076, 0.040], [0.105, 0.056], [0.135, 0.090]], 48), dark, foot, m)
	_shadow(Vector2(0.42, 0.40), Vector3(0, CASE_TOP - TOP, SCREEN_AT.z - 0.13))

	# A sticky note with the bearing, stuck to the corner of the bezel.
	var note := _quad(Vector2(0.05, 0.05), Vector3(-0.262, 0.194, 0.0405), _drawn(Vector2i(128, 128), _draw_note), m)
	note.rotation = Vector3(-0.1, 0, 0.07)

	var glass_mesh := PlaneMesh.new()
	glass_mesh.orientation = PlaneMesh.FACE_Z
	glass_mesh.size = s
	glass_mesh.subdivide_width = 16
	glass_mesh.subdivide_depth = 12
	var sh := Shader.new()
	sh.code = GLASS
	_glass = ShaderMaterial.new()
	_glass.shader = sh
	_glass.set_shader_parameter("tex", screen_texture)
	_mesh(glass_mesh.get_mesh_arrays(), _glass, Vector3.ZERO, m)
	_mesh(Shapes.tube([Vector3(0.05, -0.05, -0.418), Vector3(0.09, -0.16, -0.45), Vector3(0.12, -0.36, -0.46), Vector3(0.14, -0.6, -0.49)], 0.006),
		_mat(BLACK, 0.6), Vector3.ZERO, m)


func _build_keyboard() -> void:
	var kb := Node3D.new()
	add_child(kb)
	var tilt := deg_to_rad(4)  # on its flip-out feet
	kb.position = Vector3(-0.015, TOP + 0.105 * sin(tilt), KEYBOARD_Z)
	kb.rotation.x = tilt
	var pebble := _mat(Color("a5a192"), 0.6)  # greyer than it will look under the warm lamp
	var line := _mat(Color("6d6552"))
	_shadow(Vector2(0.64, 0.33), Vector3(-0.015, 0, KEYBOARD_Z))

	# The top shell, as cross-sections from back to front: a rim that slopes down
	# towards you, round a sunken deck that curves with the rows of keys.
	var depths := [-0.105, -0.105, -0.103, -0.08, -0.061, -0.060, -0.045, -0.03, -0.015, 0.0, 0.015, 0.03, 0.045, 0.06, 0.075,
		0.0855, 0.087, 0.101, 0.104, 0.105, 0.105]
	var rows: Array[PackedVector3Array] = []
	for k in depths.size():
		var z: float = depths[k]
		var rim := _rim_height(z)
		var deck := _deck_height(z) if z > -0.0605 and z < 0.086 else rim
		if k == 0 or k == depths.size() - 1:
			rim = 0.006
			deck = rim
		elif absf(z) > 0.1045:
			rim -= 0.002
			deck = rim
		var row := PackedVector3Array()
		for side in [-1.0, 1.0]:
			var half := [Vector2(0.246, 0.006), Vector2(0.246, minf(rim, _rim_height(z) - 0.002)), Vector2(0.244, rim),
				Vector2(0.228, rim), Vector2(0.2272, maxf(deck, rim - 0.0006)), Vector2(0.2235, deck)]
			if side > 0.0:
				half.reverse()
			for q in half:
				row.append(Vector3(q.x * side, q.y, z))
		rows.append(row)
	_mesh(Shapes.grid(rows), pebble, Vector3.ZERO, kb)
	# The bottom shell, under a dark seam that runs all the way round.
	_box(Vector3(0.488, 0.003, 0.206), Vector3(0, 0.0055, 0), line, kb, 0.0)
	_box(Vector3(0.491, 0.005, 0.209), Vector3(0, 0.0025, 0), pebble, kb, 0.0015)
	for x in [-0.2, 0.2]:
		_box(Vector3(0.03, 0.016, 0.006), Vector3(x, -0.006, -0.092), pebble, kb, 0.001)

	# The dark openings, and the keys that stand in them.
	var well := _mat(Color("2c2921"))
	for r in WELLS:
		var gap := 0.0011
		var strip: Array[PackedVector3Array] = []
		for i in 7:
			var z := lerpf(_key_z(r.position.y) - gap, _key_z(r.end.y) + gap, i / 6.0)
			var y := _deck_height(z) + 0.0004
			strip.append(PackedVector3Array([Vector3(KEY_LEFT + r.position.x * KEY - gap, y, z), Vector3(KEY_LEFT + r.end.x * KEY + gap, y, z)]))
		_mesh(Shapes.grid(strip), well, Vector3.ZERO, kb)
	var sheet := _drawn(KEY_SHEET, _draw_key_sheet)
	sheet.roughness = 0.6
	var caps := {}  # keys of the same size share a shape
	for key in _keys():
		var r: Rect2 = key.rect
		if key.legend == "Caps Lock":
			# Its cap stops short, with a low step beside it so you don't hit it by mistake.
			_key(Rect2(r.position + Vector2(1.2, 0), Vector2(0.55, 1)), 0.0045, sheet, caps, kb)
			r.size.x = 1.35
		_key(r, 0.0095, sheet, caps, kb)

	# The panel of lock lights, level with the function keys.
	var panel := Node3D.new()
	kb.add_child(panel)
	var panel_z := _key_z(LOCK_PANEL.get_center().y)
	panel.position = Vector3(KEY_LEFT + LOCK_PANEL.get_center().x * KEY, _deck_height(panel_z) + 0.0007, panel_z)
	panel.rotation.x = _deck_tilt(panel_z)
	_box(Vector3(LOCK_PANEL.size.x * KEY + 0.002, 0.0022, KEY + 0.002), Vector3.ZERO, well, panel, 0.0006)
	_sticker(LOCK_PANEL.size * KEY, Vector3(0, 0.0013, 0), sheet, Rect2(LOCK_PANEL.position * KEY_PX, LOCK_PANEL.size * KEY_PX), panel, KEY_SHEET)
	for i in 3:
		_box(Vector3(0.0058, 0.0012, 0.0022), Vector3((i - 1.5) * 1.333 * KEY + 0.0065, 0.0014, 0.0058),
			_glow(GREEN) if i == 0 else _mat(Color("37402f"), 0.35), panel, 0.0004)

	# The maker's badge: a pale oval on the rim, with slanted lettering.
	var badge := Node3D.new()
	kb.add_child(badge)
	badge.position = Vector3(-0.190, _rim_height(-0.083), -0.083)
	badge.rotation.x = atan(RIM_SLOPE)
	_mesh(Shapes.lathe([[1.0, 0.0], [1.0, 0.0004], [0.0, 0.0004]], 32), line, Vector3.ZERO, badge).scale = Vector3(0.0185, 1, 0.0098)
	_mesh(Shapes.lathe([[1.0, 0.0], [0.97, 0.0009], [0.0, 0.001]], 32), _mat(Color("c9c6ba"), 0.4), Vector3.ZERO, badge).scale = Vector3(0.0178, 1, 0.0091)
	var slanted := FontVariation.new()
	slanted.base_font = ThemeDB.fallback_font
	slanted.variation_transform = Transform2D(Vector2(1, 0.28), Vector2(0, 1), Vector2.ZERO)
	var maker := _text("HELION", Vector3(0, 0.0014, 0), 0.0082, Color("3b5a94"), badge)
	maker.font = slanted
	maker.rotation.x = -PI * 0.5

	# The cord leaves the back, coils along the desk and goes behind the computer.
	var back := KEYBOARD_Z - 0.105
	var cord := _mat(Color("b5ae9a"), 0.6)
	var lead := Vector3(-0.262, TOP + 0.0105, -0.175)
	var tail := Vector3(-0.272, TOP + 0.0105, -0.40)
	_mesh(Shapes.lathe([[0.0055, 0.0], [0.0045, 0.012], [0.0, 0.012]], 12), cord, Vector3(-0.125, TOP + 0.032, back + 0.001)).rotation.x = -PI * 0.5
	_mesh(Shapes.tube([Vector3(-0.125, TOP + 0.032, back), Vector3(-0.129, TOP + 0.020, back - 0.030), Vector3(-0.175, TOP + 0.004, back - 0.055),
		Vector3(-0.235, TOP + 0.004, back - 0.075), lead], 0.0026), cord)
	_mesh(Shapes.tube(Shapes.coil(lead, tail, 24, 0.0075, 0.0), 0.0026, 2, 6), cord)
	_mesh(Shapes.tube([tail, Vector3(-0.27, TOP + 0.005, -0.46), Vector3(-0.2, TOP + 0.004, -0.56), Vector3(-0.1, TOP + 0.02, -0.6)], 0.0026), cord)

	# Mouse and mat.
	_box(Vector3(0.23, 0.005, 0.2), Vector3(0.42, TOP + 0.003, 0.16), _grained(Color("2c4a66"), "carpet", 5.0))
	var mouse := Node3D.new()
	add_child(mouse)
	mouse.position = Vector3(0.41, TOP + 0.006, 0.17)
	mouse.rotation.y = -0.15
	var shell := _mesh(Shapes.loft([[0.044, 0.088, 0.018, 0.034], [0.056, 0.100, 0.022, 0.027], [0.060, 0.106, 0.024, 0.012],
		[0.058, 0.104, 0.024, 0.0]]), _mat(BEIGE, 0.5), Vector3.ZERO, mouse)
	shell.rotation.x = -PI * 0.5
	_box(Vector3(0.0015, 0.002, 0.04), Vector3(0, 0.034, -0.026), _mat(Color("6d6552")), mouse)
	_box(Vector3(0.046, 0.002, 0.0015), Vector3(0, 0.034, -0.005), _mat(Color("6d6552")), mouse)
	_mesh(Shapes.tube([Vector3(0.41, 0.755, 0.12), Vector3(0.43, 0.75, 0.05), Vector3(0.36, 0.746, -0.02), Vector3(0.36, 0.745, -0.3),
		Vector3(0.2, 0.745, -0.61)], 0.003), _mat(BEIGE_DARK))
	_shadow(Vector2(0.11, 0.15), Vector3(0.41, 0.0065, 0.17))


## Height of the keyboard's rim, `z` in front of its middle.
func _rim_height(z: float) -> float:
	return 0.0325 - z * RIM_SLOPE


## Height of the hollow deck that the keys stand on.
func _deck_height(z: float) -> float:
	var k := (z - 0.0135) / 0.0735
	return _rim_height(z) - 0.0022 - 0.0045 * (1.0 - k * k)


## How far the deck leans towards you.
func _deck_tilt(z: float) -> float:
	return atan2(_deck_height(z - 0.001) - _deck_height(z + 0.001), 0.002)


## How far in front of the keyboard's middle a row of keys starts.
func _key_z(row: float) -> float:
	return -0.0520 + row * KEY


## Every key in KEYS by itself, with its place in key widths.
func _keys() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for run in KEYS:
		var x: float = run[0]
		for k in run[3]:
			var full: Array = k if k is Array else [k, 1]
			var dims := Vector2(full[1], full[2] if full.size() > 2 else 1)
			out.append({"rect": Rect2(Vector2(x, run[1]), dims), "grey": run[2], "legend": full[0]})
			x += dims.x
	return out


func _key(r: Rect2, height: float, sheet: Material, caps: Dictionary, kb: Node3D) -> void:
	var shape := [r.size, height]
	if not caps.has(shape):
		var base := r.size * KEY - Vector2(0.0009, 0.0009)
		var face := base - (Vector2(0.0050, 0.0044) if height > 0.006 else Vector2(0.0014, 0.0030))
		caps[shape] = Shapes.keycap(base, face, Vector2(0, -0.0012), height, -0.0008 if r.size.x > 6.0 else 0.0009)
	var arrays: Array = caps[shape].duplicate()
	var centre := r.get_center()
	var px := KEY_PX / KEY
	var to_sheet := Transform2D(Vector2(px / KEY_SHEET.x, 0), Vector2(0, px / KEY_SHEET.y), centre * KEY_PX / Vector2(KEY_SHEET))
	arrays[Mesh.ARRAY_TEX_UV] = to_sheet * (arrays[Mesh.ARRAY_TEX_UV] as PackedVector2Array)
	var z := _key_z(centre.y)
	_mesh(arrays, sheet, Vector3(KEY_LEFT + centre.x * KEY, _deck_height(z) + 0.0012, z), kb).rotation.x = _deck_tilt(z)


func _build_pc() -> void:
	# A flat desktop case, lying under the monitor. Its front is at z = 0.
	var beige := _mat(BEIGE, 0.55)
	var grey := _mat(Color("b9b4a2"), 0.55)
	var dark := _mat(BEIGE_DARK, 0.6)
	var line := _mat(Color("6d6552"))
	var black := _mat(BLACK)
	var pc := Node3D.new()
	add_child(pc)
	pc.position = Vector3(0, TOP, SCREEN_AT.z + 0.058)
	# The painted steel cover, and the moulded front that is a little larger.
	_box(Vector3(0.426, 0.114, 0.39), Vector3(0, 0.066, -0.215), _mat(Color("bdbcbe"), 0.45), pc, 0.003)
	_mesh(Shapes.loft([[0.432, 0.108, 0.004, 0.0, 0.0675], [0.440, 0.116, 0.006, -0.004, 0.0655], [0.440, 0.117, 0.006, -0.026, 0.0655],
		[0.432, 0.112, 0.005, -0.030, 0.0655]]), beige, Vector3.ZERO, pc)
	for x in [-0.19, 0.19]:
		for z in [-0.04, -0.38]:
			_cylinder(0.013, 0.010, Vector3(x, 0.005, z), black, pc)
	# The seam across the front, and the undercut that slants up to the right.
	_box(Vector3(0.163, 0.001, 0.001), Vector3(-0.1345, 0.0672, 0), line, pc, 0.0)
	_box(Vector3(0.355, 0.0011, 0.001), Vector3(0.036, 0.0245, 0), line, pc, 0.0).rotation.z = 0.032

	# Maker's mark and the model's name plate.
	_box(Vector3(0.012, 0.010, 0.0015), Vector3(-0.200, 0.1055, 0.0002), _mat(Color("4d5a78"), 0.35), pc, 0.0004)
	_text("H", Vector3(-0.200, 0.1055, 0.0013), 0.0095, Color("e4e2d4"), pc)
	_text("HELION", Vector3(-0.1765, 0.1055, 0.0004), 0.0085, Color("5c5747"), pc)
	_mesh(Shapes.loft([[0.0475, 0.0155, 0.002, 0.0006], [0.0475, 0.0155, 0.002, -0.001]]), line, Vector3(-0.130, 0.1055, 0), pc)
	_mesh(Shapes.loft([[0.0460, 0.0140, 0.0015, 0.0012], [0.0460, 0.0140, 0.0015, -0.001]]), beige, Vector3(-0.130, 0.1055, 0), pc)
	var slanted := FontVariation.new()
	slanted.base_font = ThemeDB.fallback_font
	slanted.variation_transform = Transform2D(Vector2(1, 0.28), Vector2(0, 1), Vector2.ZERO)
	_text("Meridian", Vector3(-0.1305, 0.1055, 0.0015), 0.0095, Color("3b4fae"), pc).font = slanted

	# The power switch and three lights, in a grey strip.
	_mesh(Shapes.loft([[0.084, 0.0195, 0.0095, 0.0008], [0.0855, 0.021, 0.0104, -0.001]]), grey, Vector3(-0.0925, 0.0815, 0), pc)
	_round_button(Vector3(-0.1225, 0.0815, 0.0008), 0.0080, beige, line, pc)
	_box(Vector3(0.0008, 0.004, 0.0006), Vector3(-0.1225, 0.0815, 0.0049), line, pc, 0.0)
	_led(Vector3(-0.103, 0.0815, 0.0005), GREEN, 0.0, pc)
	_led(Vector3(-0.0825, 0.0815, 0.0005), AMBER, 11.0, pc)
	_box(Vector3(0.009, 0.007, 0.005), Vector3(-0.062, 0.0815, 0.0005), _mat(Color("4a4a40"), 0.3), pc)

	# The floppy drive, behind a plate of its own with a scoop for your thumb.
	var fd := Vector3(0.0066, 0.0715, 0.0)
	_mesh(Shapes.loft([[0.1225, 0.0525, 0.004, 0.0006], [0.1225, 0.0525, 0.004, -0.001]]), line, fd, pc)
	_mesh(Shapes.loft([[0.1185, 0.0485, 0.004, 0.0030], [0.1210, 0.0510, 0.004, 0.0018], [0.1210, 0.0510, 0.004, 0.0]]), beige, fd, pc)
	_mesh(Shapes.loft([[0.054, 0.002, 0.0008, 0.0034, 0.0, 0.0155], [0.055, 0.002, 0.0008, 0.0028, 0.0, 0.0165]]), dark, fd + Vector3(0, -0.0015, 0), pc)
	_box(Vector3(0.094, 0.0075, 0.001), fd + Vector3(0, 0.0035, 0.0034), black, pc, 0.0)
	_box(Vector3(0.090, 0.0012, 0.001), fd + Vector3(0, 0.0015, 0.0038), _mat(Color("3d4a5c"), 0.4), pc, 0.0)
	_mesh(Shapes.loft([[0.0100, 0.004, 0.001, 0.0062, 0.0, 0.0035], [0.0112, 0.005, 0.001, 0.0028, 0.0, 0.004]]), grey, fd + Vector3(0.0425, -0.0095, 0), pc)
	_box(Vector3(0.004, 0.003, 0.001), fd + Vector3(-0.037, -0.013, 0.0032), _mat(Color("2c4a34"), 0.3), pc, 0.0)

	# The CD-ROM drive, with a blank bay below it.
	var cd := Vector3(0.143, 0.0955, 0.0)
	_box(Vector3(0.137, 0.039, 0.001), cd, line, pc, 0.0)
	_box(Vector3(0.134, 0.036, 0.003), cd, grey, pc, 0.001)
	_box(Vector3(0.1225, 0.0165, 0.001), cd + Vector3(-0.001, 0.0075, 0.0013), line, pc, 0.0)
	_box(Vector3(0.1205, 0.0145, 0.003), cd + Vector3(-0.001, 0.0075, 0.0013), grey, pc, 0.001)
	_cylinder(0.0026, 0.001, cd + Vector3(-0.0525, -0.0105, 0.0016), black, pc, -1.0, 12).rotation.x = PI * 0.5
	_box(Vector3(0.013, 0.0045, 0.004), cd + Vector3(-0.036, -0.0105, 0.001), dark, pc, 0.001)
	_box(Vector3(0.006, 0.0025, 0.001), cd + Vector3(-0.018, -0.0105, 0.0014), _mat(Color("4a3a1c"), 0.3), pc, 0.0)
	_text("COMPACT DISC", cd + Vector3(0.0135, -0.0105, 0.0017), 0.0052, Color("6d6552"), pc)
	_box(Vector3(0.0145, 0.005, 0.004), cd + Vector3(0.0495, -0.0105, 0.0014), beige, pc, 0.001)
	_box(Vector3(0.137, 0.040, 0.001), Vector3(0.143, 0.0535, 0), line, pc, 0.0)
	_box(Vector3(0.1355, 0.0385, 0.002), Vector3(0.143, 0.0535, 0), beige, pc, 0.0008)

	# Air slots, and the two stickers every computer came with.
	for i in 3:
		_box(Vector3(0.052, 0.0022, 0.001), Vector3(-0.176, 0.0325 + i * 0.0092, 0), black, pc, 0.0)
	_quad(Vector2(0.0445, 0.02), Vector3(-0.121, 0.0425, 0.0008), _drawn(Vector2i(285, 128), _draw_stickers), pc)
	_shadow(Vector2(0.60, 0.56), Vector3(0, 0, SCREEN_AT.z - 0.14))

	# Manuals, on the desk where there is room for them.
	var pile := Node3D.new()
	add_child(pile)
	pile.position = Vector3(0.64, TOP, -0.2)
	pile.rotation.y = deg_to_rad(-14)
	var books := [[Color("7a2d2a"), 0.035, 0.05], [Color("ddd6c0"), 0.022, -0.12], [Color("31536e"), 0.03, 0.09]]
	var y := 0.001
	for b in books:
		var pages := _box(Vector3(0.165, b[1] * 0.75, 0.225), Vector3(0.004, y + b[1] * 0.5, 0.0), _mat(PAPER), pile)
		pages.rotation.y = b[2]
		for e in [0.1, 0.9]:
			_box(Vector3(0.175, b[1] * 0.12, 0.235), Vector3(0, y + b[1] * e, 0.0), _mat(b[0], 0.5), pile).rotation.y = b[2]
		var spine := _box(Vector3(0.175, b[1] * 0.9, 0.008), Vector3(0, y + b[1] * 0.5, 0.0), _mat(b[0], 0.5), pile)
		spine.rotation.y = b[2]
		spine.position += Vector3(sin(b[2]), 0, cos(b[2])) * 0.114
		y += b[1]
	_shadow(Vector2(0.32, 0.38), Vector3(0.64, 0, -0.2))


func _build_phone() -> void:
	# A desk speakerphone. Its line lamp is blinking: somebody is on speaker.
	var ph := Node3D.new()
	add_child(ph)
	ph.position = Vector3(-0.52, TOP, -0.01)
	ph.rotation.y = deg_to_rad(16)
	var grey := _mat(Color("6a6d70"), 0.55)
	var dark := _mat(Color("3a3d41"), 0.55)
	var black := _mat(Color("26282b"), 0.4)
	var hole := _mat(Color("101113"))
	# Everything sits on the sloping case, whose top is at `y`.
	var deck := Node3D.new()
	ph.add_child(deck)
	deck.position.y = 0.010
	deck.rotation.x = 0.09
	var y := 0.040
	_mesh(Shapes.loft([[0.222, 0.211, 0.012, y], [0.232, 0.221, 0.016, y - 0.005], [0.236, 0.225, 0.017, 0.015], [0.231, 0.220, 0.015, 0.014],
		[0.231, 0.220, 0.015, 0.011]], true, false), grey, Vector3.ZERO, deck).rotation.x = -PI * 0.5
	_mesh(Shapes.loft([[0.236, 0.225, 0.017, 0.011], [0.234, 0.223, 0.017, 0.0]]), dark, Vector3.ZERO, deck).rotation.x = -PI * 0.5

	# The cradle: two raised beds with cups sunk in them, and the hook switch.
	var hx := -0.079
	for z in [-0.080, 0.080]:
		_mesh(Shapes.loft([[0.052, 0.046, 0.008, 0.008], [0.058, 0.052, 0.009, 0.004], [0.060, 0.054, 0.009, -0.001]]), grey,
			Vector3(hx, y, z), deck).rotation.x = -PI * 0.5
		_mesh(Shapes.lathe([[0.0235, 0.0], [0.0225, 0.001], [0.0, 0.0012]]), hole, Vector3(hx, y + 0.008, z), deck)
	_box(Vector3(0.012, 0.012, 0.008), Vector3(hx, y + 0.004, -0.046), _mat(Color("dcd8ca"), 0.5), deck, 0.002)
	# The handset: a squared-off grip that bends down to an earpiece and a mouthpiece.
	var half := [[0.040, 0.016, 0.007, 0.107, 0.066], [0.048, 0.026, 0.010, 0.103, 0.065], [0.052, 0.030, 0.011, 0.094, 0.066],
		[0.052, 0.030, 0.011, 0.070, 0.068], [0.047, 0.026, 0.010, 0.054, 0.075], [0.041, 0.022, 0.009, 0.036, 0.081], [0.038, 0.020, 0.009, 0.012, 0.083]]
	var back := half.map(func(q): return [q[0], q[1], q[2], -q[3], q[4]])
	back.reverse()
	_mesh(Shapes.loft(half + back, true, true, true), black, Vector3(hx, y - 0.036, 0), deck)
	for z in [-0.080, 0.080]:
		_mesh(Shapes.lathe([[0.019, 0.0], [0.0215, 0.003], [0.0225, 0.012]]), black, Vector3(hx, y + 0.008, z), deck)
	_box(Vector3(0.022, 0.001, 0.07), Vector3(hx, y + 0.0572, 0), dark, deck, 0.0)

	# The display, the maker's name, and the big message lamp.
	_box(Vector3(0.106, 0.007, 0.040), Vector3(0.008, y + 0.002, -0.082), black, deck, 0.002)
	_quad(Vector2(0.092, 0.027), Vector3(0.008, y + 0.0058, -0.084), _drawn(Vector2i(276, 81), _draw_lcd, false), deck).rotation.x = -PI * 0.5
	_phone_mat = _glow(RED)
	_box(Vector3(0.030, 0.008, 0.013), Vector3(0.086, y + 0.002, -0.092), _phone_mat, deck, 0.003)
	_text("MESSAGE", Vector3(0.086, y + 0.0006, -0.079), 0.0055, Color("d8d6cc"), deck).rotation.x = -PI * 0.5

	# All the lettering on the keys is on one sheet, drawn in _draw_phone_sheet().
	var sheet := _drawn(PHONE_SHEET, _draw_phone_sheet)
	var ivory := _mat(Color("dcd8ca"), 0.5)
	_box(Vector3(0.068, 0.002, 0.084), Vector3(0.0, y, -0.012), dark, deck, 0.001)
	for i in 12:
		var at := Vector3((i % 3 - 1) * 0.022, y + 0.004, -0.042 + (i / 3) * 0.020)
		_box(Vector3(0.0185, 0.009, 0.0155), at, ivory, deck, 0.0015)
		_sticker(Vector2(0.0155, 0.0125), at + Vector3(0, 0.0047, 0), sheet, Rect2((i % 3) * 96, (i / 3) * 78, 96, 78), deck)
	# One-touch keys, each with a lamp, beside a card with names on it.
	for i in 6:
		var z := -0.0485 + i * 0.0146
		_box(Vector3(0.013, 0.007, 0.0095), Vector3(0.049, y + 0.003, z), _mat(Color("a9aaa5"), 0.5), deck, 0.0015)
		_box(Vector3(0.0035, 0.003, 0.0035), Vector3(0.0605, y + 0.001, z), _phone_mat if i == 0 else _mat(Color("4a1c16"), 0.3), deck, 0.0008)
	_box(Vector3(0.043, 0.002, 0.090), Vector3(0.0865, y, -0.012), dark, deck, 0.0008)
	_sticker(Vector2(0.038, 0.0855), Vector3(0.0865, y + 0.0014, -0.012), sheet, Rect2(288, 0, 104, 234), deck)

	# Hold, mute, redial and speaker, which is lit.
	for i in 4:
		var at := Vector3(-0.020 + i * 0.034, y + 0.003, 0.047)
		_box(Vector3(0.029, 0.007, 0.0125), at, _mat(Color("a9aaa5"), 0.5), deck, 0.0015)
		_sticker(Vector2(0.026, 0.0095), at + Vector3(0, 0.0037, 0), sheet, Rect2(i * 98, 312, 98, 36), deck)
	_box(Vector3(0.012, 0.0025, 0.0028), Vector3(0.082, y + 0.0008, 0.0585), _glow(GREEN), deck, 0.0008)

	# The loudspeaker, its volume rocker, and the hole for the microphone.
	for i in 6:
		_box(Vector3(0.094, 0.0016, 0.0026), Vector3(0.013, y, 0.070 + i * 0.0056), hole, deck, 0.0)
	_box(Vector3(0.014, 0.006, 0.030), Vector3(0.088, y + 0.002, 0.084), _mat(Color("a9aaa5"), 0.5), deck, 0.002)
	for z in [0.076, 0.092]:
		_box(Vector3(0.006, 0.001, 0.0013), Vector3(0.088, y + 0.0052, z), black, deck, 0.0)
	_box(Vector3(0.0013, 0.001, 0.006), Vector3(0.088, y + 0.0052, 0.076), black, deck, 0.0)
	_cylinder(0.0016, 0.001, Vector3(0.104, y + 0.0002, 0.084), hole, deck, -1.0, 8)

	# The curly cord to the handset, and the line out of the back.
	_rod(Vector3(hx, 0.069, 0.104), Vector3(hx, 0.066, 0.122), 0.004, black, ph)
	var bend := Vector3(-0.135, 0.011, 0.122)
	_mesh(Shapes.tube(Shapes.coil(Vector3(hx, 0.066, 0.122), bend, 10, 0.007, 0.008)
		+ Shapes.coil(bend, Vector3(-0.128, 0.011, -0.06), 17, 0.007, 0.0), 0.0022, 2, 5), black, Vector3.ZERO, ph)
	_box(Vector3(0.014, 0.012, 0.008), Vector3(0.05, 0.022, -0.112), black, deck, 0.001)
	_mesh(Shapes.tube([Vector3(-0.505, TOP + 0.024, -0.13), Vector3(-0.44, TOP + 0.004, -0.19), Vector3(-0.42, TOP + 0.003, -0.35),
		Vector3(-0.47, TOP + 0.003, -0.52), Vector3(-0.48, TOP + 0.004, -0.67), Vector3(-0.48, TOP - 0.15, -0.69)], 0.002), dark)
	_shadow(Vector2(0.36, 0.34), Vector3(-0.52, 0, -0.01))


func _build_clutter() -> void:
	# Mug, with a coffee ring where it stood before.
	var mug := _mat(Color("a8452f"), 0.3)
	_mesh(Shapes.lathe([[0.034, 0.0], [0.038, 0.006], [0.039, 0.09], [0.0375, 0.093], [0.035, 0.09], [0.034, 0.078]]), mug, Vector3(-0.36, TOP, 0.17))
	_cylinder(0.0345, 0.002, Vector3(-0.36, TOP + 0.078, 0.17), _mat(Color("1d100a"), 0.15))
	_mesh(Shapes.tube([Vector3(-0.325, TOP + 0.075, 0.175), Vector3(-0.297, TOP + 0.07, 0.18), Vector3(-0.293, TOP + 0.04, 0.18), Vector3(-0.323, TOP + 0.022, 0.175)], 0.0055, 6, 8), mug)
	_shadow(Vector2(0.15, 0.15), Vector3(-0.36, 0, 0.17))
	var ring := []
	for i in 25:
		ring.append(Vector3(-0.29 + cos(i * TAU / 24) * 0.036, TOP, 0.235 + sin(i * TAU / 24) * 0.036))
	_mesh(Shapes.tube(ring, 0.0012, 1, 4), _mat(Color("4a2c18"), 0.4))

	# Floppies and a CD case by the PC.
	for i in 4:
		var f := Node3D.new()
		add_child(f)
		f.position = Vector3(0.66, TOP + 0.003 + i * 0.0045, 0.17)
		f.rotation.y = 0.2 + i * 0.4
		_box(Vector3(0.09, 0.0035, 0.094), Vector3.ZERO, _mat([Color("23262b"), Color("2f5d8a"), Color("23262b"), Color("a23b32")][i], 0.5), f)
		_box(Vector3(0.05, 0.004, 0.028), Vector3(0.005, 0.0003, -0.033), _mat(Color("b9bcbc"), 0.25), f)
		_box(Vector3(0.07, 0.004, 0.046), Vector3(0, 0.0003, 0.022), _mat(PAPER), f)
	_text("SKY 07\nBACKUP", Vector3(0.665, TOP + 0.0205, 0.186), 0.011, Color("26324a"), self).rotation = Vector3(-PI * 0.5, 1.4, 0)
	_shadow(Vector2(0.18, 0.18), Vector3(0.66, 0, 0.17))

	# Fan-fold printout with something circled in red, half under the lamp.
	for i in 5:
		_box(Vector3(0.3, 0.003, 0.24), Vector3(-0.92, TOP + 0.003 + i * 0.004, 0.04), _mat(PAPER)).rotation.y = 0.14 + 0.02 * i
	var sheet := _quad(Vector2(0.3, 0.24), Vector3(-0.92, TOP + 0.0225, 0.04), _drawn(Vector2i(480, 384), _draw_printout))
	sheet.rotation = Vector3(-PI * 0.5, 0.22, 0)
	_shadow(Vector2(0.46, 0.4), Vector3(-0.92, 0, 0.04))
	# Pen cup.
	_mesh(Shapes.lathe([[0.032, 0.0], [0.034, 0.1], [0.031, 0.1], [0.03, 0.01]]), _mat(Color("2b3b52"), 0.4), Vector3(-0.51, TOP, -0.3))
	for i in 6:
		var a := i * 1.1
		var base := Vector3(-0.51, TOP + 0.01, -0.3)
		_rod(base, base + Vector3(cos(a) * 0.035, 0.15 + (i % 3) * 0.012, sin(a) * 0.035), 0.0035,
			_mat([Color("d9a62c"), Color("23262b"), Color("a23b32"), Color("d9a62c"), Color("2f5d8a"), Color("d9d6c6")][i], 0.5))
	_shadow(Vector2(0.13, 0.13), Vector3(-0.51, 0, -0.3))
	# A pencil left on the desk, and a pocket calculator.
	_rod(Vector3(-0.62, TOP + 0.005, 0.255), Vector3(-0.47, TOP + 0.005, 0.24), 0.004, _mat(Color("d9a62c"), 0.5))
	var calc := Node3D.new()
	add_child(calc)
	calc.position = Vector3(0.93, TOP, 0.13)
	calc.rotation.y = -0.3
	_box(Vector3(0.08, 0.014, 0.14), Vector3(0, 0.007, 0), _mat(Color("30343a"), 0.5), calc)
	_box(Vector3(0.062, 0.003, 0.022), Vector3(0, 0.0145, -0.048), _mat(Color("8e9c86"), 0.25), calc)
	for i in 20:
		_box(Vector3(0.011, 0.005, 0.01), Vector3(-0.024 + (i % 4) * 0.016, 0.0155, -0.02 + (i / 4) * 0.018),
			_mat(Color("b9663a") if i % 4 == 3 else Color("9b9c98")), calc)
	_shadow(Vector2(0.14, 0.2), Vector3(0.93, 0, 0.13))

	# Anglepoise lamp: weighted base, two sprung arms, enamel shade.
	var enamel := _mat(Color("2a5548"), 0.35)
	var steel := _mat(Color("a4a6a6"), 0.25)
	_mesh(Shapes.lathe([[0.085, 0.0], [0.088, 0.012], [0.08, 0.02], [0.02, 0.026], [0.014, 0.05], [0.0, 0.05]]), enamel, Vector3(-0.95, TOP, -0.35))
	var elbow := Vector3(-1.04, 1.1, -0.38)
	var neck := Vector3(-0.8, 1.31, -0.24)
	for d in [-0.012, 0.012]:
		var o := Vector3(0, 0, d)
		_rod(Vector3(-0.95, TOP + 0.045, -0.35) + o, elbow + o, 0.005, enamel)
		_rod(elbow + o, neck + o, 0.005, enamel)
		_rod(Vector3(-0.965, TOP + 0.09, -0.35) + o * 1.8, Vector3(-1.0, 0.95, -0.365) + o * 1.8, 0.006, steel)
	for j in [elbow, neck]:
		var knob := _cylinder(0.014, 0.045, j, steel)
		knob.rotation.x = PI * 0.5
	var shade := _mesh(Shapes.lathe([[0.085, 0.0], [0.087, 0.004], [0.075, 0.045], [0.045, 0.09], [0.03, 0.105], [0.028, 0.14], [0.0, 0.145]]), enamel, Vector3(-0.735, 1.195, -0.17))
	shade.quaternion = Quaternion(Vector3.UP, (neck - Vector3(-0.735, 1.2, -0.17)).normalized())
	var liner := _mesh(Shapes.lathe([[0.03, 0.1], [0.072, 0.045], [0.084, 0.001]]), _glow(Color("ffcf90")), Vector3(-0.735, 1.195, -0.17))
	liner.quaternion = shade.quaternion
	(liner.material as StandardMaterial3D).emission_energy_multiplier = 0.55
	_ball(0.03, Vector3(-0.742, 1.212, -0.176), _glow(Color("fff0d0")))
	_mesh(Shapes.tube([Vector3(-0.97, TOP + 0.01, -0.42), Vector3(-1.0, TOP + 0.005, -0.52), Vector3(-0.8, TOP + 0.005, -0.62), Vector3(-0.7, 0.6, -0.69)], 0.004), _mat(BLACK))
	_shadow(Vector2(0.26, 0.26), Vector3(-0.95, 0, -0.35))
	_build_cactus()


func _build_chair() -> void:
	chair = Node3D.new()
	add_child(chair)
	_moving.append(chair)
	chair.position = Vector3(0, 0, 0.98)
	var cloth := _mat(Color("6f4350"))
	var piping := _mat(Color("4c2c37"))
	var shell := _mat(Color("37383c"), 0.5)
	# The seat curves down at the front, under your knees, and is hollow in the middle.
	var seat := func(v: Vector3) -> Vector3:
		var k := maxf(0.0, (v.y - 0.06) / 0.175)
		var hollow := 0.009 * (1.0 - pow(v.x / 0.245, 2.0)) * (1.0 - pow(v.y / 0.235, 2.0)) * clampf(v.z / 0.04, 0.0, 1.0)
		return Vector3(v.x, v.y, v.z - 0.030 * k * k - hollow)
	var dims := Vector2(0.49, 0.47)
	_upholster(dims, 0.10, [[0.13, 0.046], [0.06, 0.044], [0.027, 0.037], [0.009, 0.024], [0.001, 0.010], [0.001, -0.006], [0.008, -0.018]],
		seat, 0.002, cloth, piping, Vector3(0, 0.48, 0), Vector3(-PI * 0.5, 0, 0))
	_mesh(Shapes.cushion(dims, 0.10, [[0.02, -0.010], [0.006, -0.013], [0.004, -0.022], [0.016, -0.036], [0.05, -0.046], [0.11, -0.050]], seat),
		shell, Vector3(0, 0.48, 0), chair).rotation.x = -PI * 0.5
	# The back narrows towards the top, wraps round you, and swells to support the spine.
	var back := func(v: Vector3) -> Vector3:
		var x := v.x * (0.95 - v.y * 0.32)
		return Vector3(x, v.y, v.z + 0.7 * x * x + 0.016 * exp(-pow((v.y + 0.07) / 0.09, 2.0)))
	dims = Vector2(0.44, 0.44)
	var lean := Vector3(-0.12, PI, 0)
	_upholster(dims, 0.11, [[0.12, 0.036], [0.055, 0.034], [0.024, 0.028], [0.008, 0.017], [0.001, 0.005], [0.001, -0.006], [0.008, -0.014]],
		back, -0.001, cloth, piping, Vector3(0, 0.83, 0.25), lean)
	_mesh(Shapes.cushion(dims, 0.11, [[0.02, -0.008], [0.006, -0.010], [0.004, -0.017], [0.014, -0.028], [0.036, -0.034], [0.046, -0.034], [0.050, -0.031], [0.12, -0.031]], back),
		shell, Vector3(0, 0.83, 0.25), chair).rotation = lean
	_build_chair_frame(shell)
	_build_chair_base(shell)


## A cushion with piping sewn round it at height `seam`.
func _upholster(dims: Vector2, r: float, profile: Array, bend: Callable, seam: float, cloth: Material, piping: Material, at: Vector3, turn: Vector3) -> void:
	_mesh(Shapes.cushion(dims, r, profile, bend), cloth, at, chair).rotation = turn
	var cord := []
	for p in Shapes.rounded(dims, r):
		cord.append(bend.call(Vector3(p.x, p.y, seam)))
	cord.append(cord[0])
	_mesh(Shapes.tube(cord, 0.0042, 1, 5), piping, at, chair).rotation = turn


## What holds the seat, the back and the arms together.
func _build_chair_frame(shell: Material) -> void:
	var black := _mat(BLACK, 0.5)
	var chrome := _mat(Color("a4a6a6"), 0.25)
	# The mechanism under the seat, a flat bar up to the back, and its rubber bellows.
	_mesh(Shapes.loft([[0.13, 0.036, 0.008, 0.115], [0.15, 0.048, 0.010, 0.105], [0.15, 0.048, 0.010, -0.105], [0.13, 0.036, 0.008, -0.115]]), black, Vector3(0, 0.408, 0.01), chair)
	var bar := _mesh(Shapes.tube([Vector3(0, 0.408, 0.08), Vector3(0, 0.408, 0.20), Vector3(0, 0.428, 0.275), Vector3(0, 0.51, 0.310), Vector3(0, 0.66, 0.312), Vector3(0, 0.82, 0.306)],
		0.011, 5, 8), black, Vector3.ZERO, chair)
	bar.scale.x = 2.4
	var folds := [[0.013, 0.0]]
	for i in 8:
		folds.append([0.0175, 0.006 + i * 0.018])
		folds.append([0.0138, 0.015 + i * 0.018])
	var boot := _mesh(Shapes.lathe(folds, 14), shell, Vector3(0, 0.52, 0.310), chair)
	boot.scale.x = 1.9
	boot.rotation.x = 0.01
	_mesh(Shapes.loft([[0.060, 0.13, 0.012, 0.020], [0.070, 0.14, 0.014, 0.014], [0.090, 0.16, 0.016, -0.045]], true, false), shell, Vector3(0, 0.83, 0.302), chair).rotation.x = 0.12
	_mesh(Shapes.lathe([[0.010, 0.0], [0.010, 0.012], [0.021, 0.014], [0.023, 0.018], [0.022, 0.030], [0.018, 0.034], [0.0, 0.035]], 18), black, Vector3(0, 0.80, 0.312), chair).rotation.x = PI * 0.5
	# The lever for the height on your right, and the knob for the springs in front.
	_mesh(Shapes.tube([Vector3(0.06, 0.405, -0.05), Vector3(0.17, 0.405, -0.055), Vector3(0.225, 0.398, -0.06)], 0.0045, 4, 8), chrome, Vector3.ZERO, chair)
	var paddle := _mesh(Shapes.loft([[0.014, 0.008, 0.0035, 0.034], [0.026, 0.011, 0.005, 0.028], [0.024, 0.012, 0.005, -0.010], [0.012, 0.010, 0.004, -0.030]], true, true, true), shell, Vector3(0.247, 0.394, -0.062), chair)
	paddle.rotation = Vector3(0.12, PI * 0.5 + 0.1, 0)
	_mesh(Shapes.lathe([[0.012, 0.0], [0.012, 0.010], [0.024, 0.012], [0.026, 0.016], [0.026, 0.032], [0.022, 0.036], [0.0, 0.036]], 20), shell, Vector3(0, 0.405, -0.10), chair).rotation.x = -PI * 0.5
	for x: float in [-1.0, 1.0]:
		var arm := _mesh(Shapes.tube([Vector3(x * 0.10, 0.422, 0), Vector3(x * 0.22, 0.420, 0), Vector3(x * 0.278, 0.440, 0), Vector3(x * 0.300, 0.500, 0), Vector3(x * 0.302, 0.59, 0), Vector3(x * 0.300, 0.648, 0)],
			0.0095, 4, 8), black, Vector3(0, 0, 0.045), chair)
		arm.scale.z = 2.3
		_box(Vector3(0.040, 0.014, 0.19), Vector3(x * 0.3, 0.648, 0.03), black, chair, 0.004)
		# The pad: soft, and rounded over at the front.
		var pad := []
		for p in [[0.128, 0.5, 0.45, 0.0], [0.126, 0.74, 0.70, 0.0], [0.118, 0.93, 0.92, 0.0], [0.100, 1.0, 1.0, 0.0], [-0.08, 1.0, 1.0, 0.0], [-0.115, 0.92, 0.88, -0.003], [-0.125, 0.76, 0.68, -0.006], [-0.128, 0.5, 0.42, -0.008]]:
			var h: float = 0.030 * p[2]
			pad.append([0.056 * p[1], h, h * 0.48, p[0], p[3]])
		_mesh(Shapes.loft(pad, true, true, true), shell, Vector3(x * 0.3, 0.667, 0.03), chair)


## A gas column in a telescopic cover, on five legs with twin wheels.
func _build_chair_base(shell: Material) -> void:
	var black := _mat(BLACK, 0.5)
	var tyre := _mat(Color("37383b"), 0.5)
	_cylinder(0.014, 0.10, Vector3(0, 0.36, 0), _mat(Color("a4a6a6"), 0.25), chair, -1.0, 16)
	_mesh(Shapes.lathe([[0.036, 0.13], [0.036, 0.208], [0.0345, 0.211], [0.031, 0.211], [0.031, 0.274], [0.0295, 0.277], [0.026, 0.277], [0.026, 0.333], [0.0245, 0.336], [0.014, 0.336]], 20), shell, Vector3.ZERO, chair)
	_mesh(Shapes.lathe([[0.040, 0.080], [0.052, 0.086], [0.054, 0.120], [0.050, 0.134], [0.036, 0.141]], 20), black, Vector3.ZERO, chair)
	for i in 5:
		var leg := Node3D.new()
		chair.add_child(leg)
		leg.rotation.y = PI * 0.5 - i * TAU / 5.0
		_mesh(Shapes.loft([[0.016, 0.012, 0.005, 0.306, 0.0765], [0.028, 0.021, 0.009, 0.301, 0.0770], [0.033, 0.025, 0.010, 0.280, 0.0790],
			[0.038, 0.033, 0.013, 0.15, 0.0965], [0.046, 0.040, 0.015, 0.04, 0.1080]], true, false, true), black, Vector3.ZERO, leg)
		var castor := Node3D.new()
		leg.add_child(castor)
		castor.position = Vector3(0, 0, 0.288)
		castor.rotation.y = [0.5, 2.2, -0.9, 3.4, 1.3][i]
		_cylinder(0.007, 0.03, Vector3(0, 0.055, 0), _mat(Color("a4a6a6"), 0.25), castor, -1.0, 10)
		for x: float in [-1.0, 1.0]:
			var wheel := _mesh(Shapes.lathe([[0.022, 0.0], [0.0255, 0.003], [0.0255, 0.012], [0.021, 0.0155], [0.0165, 0.013], [0.0, 0.0145]], 14), tyre, Vector3(x * 0.004, 0.0255, 0.014), castor)
			wheel.rotation.z = -x * PI * 0.5
		# The hood between and over the wheels.
		var rows: Array[PackedVector3Array] = []
		for j in 9:
			var a := lerpf(-0.25, PI * 0.80, j / 8.0)
			var row := PackedVector3Array()
			for k: Vector2 in [Vector2(-0.0205, 0.0250), Vector2(-0.0185, 0.0285), Vector2(0.0185, 0.0285), Vector2(0.0205, 0.0250)]:
				row.append(Vector3(k.x, 0.0255 + sin(a) * k.y, 0.014 - cos(a) * k.y))
			rows.append(row)
		_mesh(Shapes.grid(rows), black, Vector3.ZERO, castor)


func _build_rack() -> void:
	# The receiver: tape deck, scope and meters, patch bay, filter panels.
	var rack := Node3D.new()
	add_child(rack)
	rack.position = Vector3(1.75, 0, -0.35)
	rack.rotation.y = deg_to_rad(-22)
	var steel := _mat(Color("424a51"), 0.5)
	var panel := _mat(Color("979e99"), 0.45)
	var black := _mat(BLACK, 0.4)
	var chrome := _mat(Color("b4b8ba"), 0.2)
	_box(Vector3(0.62, 1.96, 0.56), Vector3(0, 1.0, -0.01), _mat(Color("1f2326")), rack)
	for x in [-0.315, 0.315]:
		_box(Vector3(0.04, 2.02, 0.62), Vector3(x, 1.01, 0), steel, rack)
	for y in [0.05, 2.0]:
		_box(Vector3(0.66, 0.05, 0.62), Vector3(0, y, 0), steel, rack)
	var units := [[0.24, 0.26], [0.51, 0.24], [0.76, 0.22], [1.04, 0.3], [1.33, 0.24], [1.71, 0.46]]
	for un in units:
		var y: float = un[0]
		var h: float = un[1]
		_box(Vector3(0.58, h, 0.02), Vector3(0, y, 0.285), black if h > 0.4 else panel, rack)
		for x in [-0.275, 0.275]:
			for d in [-0.35, 0.35]:
				_cylinder(0.006, 0.006, Vector3(x, y + h * d, 0.296), chrome, rack).rotation.x = PI * 0.5
			if h < 0.4:
				_mesh(Shapes.tube([Vector3(x * 0.92, y - h * 0.3, 0.295), Vector3(x * 0.92, y - h * 0.28, 0.325), Vector3(x * 0.92, y + h * 0.28, 0.325),
					Vector3(x * 0.92, y + h * 0.3, 0.295)], 0.005, 4), chrome, Vector3.ZERO, rack)
	# Filter panels.
	for i in 3:
		var y: float = units[i][0]
		_text(["IF AMPLIFIER", "NOTCH FILTER", "LO SYNTHESIZER"][i], Vector3(-0.13, y + 0.08, 0.2965), 0.016, Color("2c3230"), rack)
		for j in 8:
			_led(Vector3(-0.2 + j * 0.03, y + 0.04, 0.297), [GREEN, GREEN, AMBER, RED][_rng.randi() % 4], _rng.randf_range(1.0, 7.0), rack)
			_rod(Vector3(-0.2 + j * 0.03, y - 0.005, 0.294), Vector3(-0.2 + j * 0.03, y - 0.005 + (0.014 if _rng.randf() < 0.5 else -0.014), 0.315), 0.0035, chrome, rack)
		for j in 3:
			_knob(Vector3(0.08 + j * 0.065, y - 0.02, 0.295), 0.022, rack)
	# Patch bay with its cords.
	var bay: float = units[4][0]
	for i in 24:
		_mesh(Shapes.lathe([[0.009, 0.0], [0.009, 0.003], [0.005, 0.004], [0.004, 0.0]], 10), chrome, Vector3(-0.21 + (i % 12) * 0.038, bay + 0.05 - (i / 12) * 0.07, 0.295), rack).rotation.x = PI * 0.5
	for c in [[0, 7, Color("a23b32")], [2, 17, Color("d9a62c")], [13, 9, Color("2f5d8a")], [15, 22, Color("23262b")], [5, 11, Color("4e7a4a")]]:
		var ends := []
		for i in [c[0], c[1]]:
			ends.append(Vector3(-0.21 + (i % 12) * 0.038, bay + 0.05 - (i / 12) * 0.07, 0.3))
		var out := Vector3(0, 0, 0.05)
		_mesh(Shapes.tube([ends[0], ends[0] + out, (ends[0] + ends[1]) * 0.5 + Vector3(0, -0.13, 0.055), ends[1] + out, ends[1]], 0.0045), _mat(c[2], 0.5), Vector3.ZERO, rack)
	# Scope and two needle meters.
	var sy: float = units[3][0]
	_mesh(Shapes.loft([[0.17, 0.17, 0.05, 0.0], [0.19, 0.19, 0.055, 0.018], [0.2, 0.2, 0.055, 0.014], [0.2, 0.2, 0.055, 0.0]], false, false), black, Vector3(-0.15, sy, 0.295), rack)
	var trace := _drawn(Vector2i(160, 160), _draw_scope)
	_unshade(trace)
	_quad(Vector2(0.18, 0.18), Vector3(-0.15, sy, 0.299), trace, rack)
	for i in 2:
		var at := Vector3(0.05 + i * 0.135, sy + 0.06, 0.297)
		_box(Vector3(0.12, 0.09, 0.012), at, black, rack)
		var dial := _drawn(Vector2i(160, 112), _draw_meter)
		dial.emission = Color("ffd9a0")
		dial.emission_energy_multiplier = 0.12
		_quad(Vector2(0.108, 0.078), at + Vector3(0, 0, 0.0065), dial, rack)
		var needle := Node3D.new()
		rack.add_child(needle)
		needle.position = at + Vector3(0, -0.03, 0.009)
		_rod(Vector3.ZERO, Vector3(0, 0.056, 0), 0.0012, _mat(Color("a01f18")), needle)
		needle.rotation.z = 0.8
		_needles.append(needle)
		_moving.append(needle)
		_knob(at + Vector3(-0.03, -0.115, -0.002), 0.02, rack)
		_knob(at + Vector3(0.03, -0.115, -0.002), 0.02, rack)
	# Tape deck: turning reels, tape path, heads and buttons.
	var ty: float = units[5][0]
	for x in [-0.135, 0.135]:
		var reel := Node3D.new()
		rack.add_child(reel)
		reel.position = Vector3(x, ty + 0.06, 0.3)
		_reels.append(reel)
		_moving.append(reel)
		var pack := 0.095 if x < 0 else 0.065
		_cylinder(pack, 0.012, Vector3(0, 0, 0.008), _mat(Color("3a231a"), 0.3), reel).rotation.x = PI * 0.5
		_mesh(Shapes.lathe([[0.112, 0.0], [0.116, 0.0015], [0.112, 0.003], [0.104, 0.003], [0.104, 0.0]], 40), chrome, Vector3(0, 0, 0.016), reel).rotation.x = PI * 0.5
		_cylinder(0.034, 0.005, Vector3(0, 0, 0.017), chrome, reel).rotation.x = PI * 0.5
		_cylinder(0.01, 0.014, Vector3(0, 0, 0.02), black, reel).rotation.x = PI * 0.5
		for i in 3:
			var a := i * TAU / 3.0
			_box(Vector3(0.026, 0.085, 0.003), Vector3(-sin(a), cos(a), 0) * 0.066 + Vector3(0, 0, 0.0175), chrome, reel).rotation.z = a
	_box(Vector3(0.12, 0.05, 0.03), Vector3(0, ty - 0.13, 0.305), chrome, rack)
	_mesh(Shapes.tube([Vector3(-0.23, ty + 0.05, 0.31), Vector3(-0.2, ty - 0.1, 0.312), Vector3(-0.06, ty - 0.12, 0.322), Vector3(0.06, ty - 0.12, 0.322),
		Vector3(0.2, ty - 0.1, 0.312), Vector3(0.2, ty + 0.05, 0.31)], 0.002, 5, 4), _mat(Color("5a3828"), 0.3), Vector3.ZERO, rack)
	for i in 5:
		_box(Vector3(0.032, 0.018, 0.012), Vector3(-0.08 + i * 0.04, ty - 0.195, 0.3), _mat(Color("a23b32") if i == 4 else Color("b9bcb4"), 0.4), rack)
	# Log books and a coil of cable on top.
	_box(Vector3(0.3, 0.05, 0.22), Vector3(-0.1, 2.05, 0.05), _mat(Color("2f5a45")), rack)
	_box(Vector3(0.28, 0.04, 0.2), Vector3(-0.09, 2.095, 0.05), _mat(Color("7a2d2a")), rack).rotation.y = 0.1


func _build_cabinet() -> void:
	# Filing cabinet with a dot-matrix printer on it, paper spilling out behind.
	var cab := Node3D.new()
	add_child(cab)
	cab.position = Vector3(-1.85, 0, -0.38)
	cab.rotation.y = deg_to_rad(18)
	# Everything drawn in this corner is on one sheet: labels, lettering, paper and map.
	var sheet := _drawn(CORNER_SHEET, _draw_corner_sheet)
	var olive := _mat(Color("7f8066"), 0.5)
	var shade := _mat(Color("67684f"), 0.6)
	var gap := _mat(Color("23241d"))
	var steel := _mat(Color("b4b8ba"), 0.25)
	# The carcass: a dark plinth set back, folded side panels, and a lid with a lip.
	_box(Vector3(0.55, 0.06, 0.53), Vector3(0, 0.03, -0.015), _mat(Color("3b3c32"), 0.6), cab, 0.002)
	_mesh(Shapes.loft([[0.572, 1.066, 0.003, 0.272], [0.580, 1.074, 0.006, 0.268], [0.580, 1.074, 0.006, -0.290]]), olive, Vector3(0, 0.593, 0), cab)
	_mesh(Shapes.loft([[0.578, 0.566, 0.008, 1.141, 0.009], [0.586, 0.574, 0.010, 1.138, 0.009], [0.586, 0.574, 0.010, 1.120, 0.009],
		[0.580, 0.568, 0.008, 1.118, 0.009]]), olive, Vector3.ZERO, cab).rotation.x = -PI * 0.5
	for x in [-0.2902, 0.2902]:
		_box(Vector3(0.0012, 1.05, 0.002), Vector3(x, 0.593, 0.238), shade, cab, 0.0)
	_box(Vector3(0.542, 1.052, 0.004), Vector3(0, 0.586, 0.2715), gap, cab, 0.0)
	for i in 4:
		_build_drawer(i, cab, sheet)

	# The lock works all four drawers. Its key has been in there for years.
	var lock := Node3D.new()
	cab.add_child(lock)
	lock.position = Vector3(0.222, 1.056, 0.2895)
	_mesh(Shapes.lathe([[0.0125, 0.0], [0.0125, 0.003], [0.0110, 0.0045], [0.0085, 0.0045], [0.0080, 0.0035], [0.0, 0.0035]], 20), steel, Vector3.ZERO, lock).rotation.x = PI * 0.5
	_box(Vector3(0.0022, 0.0085, 0.014), Vector3(0, 0, 0.010), steel, lock, 0.0005)
	_mesh(Shapes.lathe([[0.0, -0.0011], [0.0085, -0.0011], [0.0092, 0.0], [0.0085, 0.0011], [0.0, 0.0011]], 16), _mat(Color("a98a4a"), 0.3), Vector3(0, 0, 0.0235), lock).rotation.z = PI * 0.5
	var ring := []
	for i in 13:
		ring.append(Vector3(sin(i * TAU / 12.0) * 0.011, cos(i * TAU / 12.0) * 0.011 - 0.012, 0.0285))
	_mesh(Shapes.tube(ring, 0.0008, 2, 5), steel, Vector3.ZERO, lock)
	_box(Vector3(0.011, 0.030, 0.0025), Vector3(0.001, -0.038, 0.0285), _mat(Color("8c2f2a"), 0.5), lock, 0.001).rotation.z = 0.08

	# A postcard under a magnet, on the side towards the desk.
	var card := _cut(Vector2(0.125, 0.0875), Vector3(0.2912, 0.93, 0.09), sheet, Rect2(260, 592, 180, 126), cab)
	card.rotation = Vector3(0, PI * 0.5, 0.05)
	_mesh(Shapes.lathe([[0.012, 0.0], [0.012, 0.004], [0.010, 0.006], [0.0, 0.0065]], 18), _mat(Color("8c2f2a"), 0.4), Vector3(0.2915, 0.968, 0.088), cab).rotation.z = -PI * 0.5
	_cut(Vector2(0.050, 0.0183), Vector3(-0.222, 1.056, 0.2862), sheet, Rect2(460, 592, 120, 44), cab)

	_build_printer(cab, sheet)
	_build_shelf(sheet)


## A drawer front, pressed from sheet steel: a raised rim round a flat panel. The
## third one up was never pushed quite home.
func _build_drawer(i: int, cab: Node3D, sheet: StandardMaterial3D) -> void:
	var front := _mat(Color("8d8e73"), 0.5)
	var steel := _mat(Color("b4b8ba"), 0.25)
	var dull := _mat(Color("96999a"), 0.4)
	var d := Node3D.new()
	cab.add_child(d)
	d.position = Vector3(0, 0.190 + i * 0.2640, 0.036 if i == 2 else 0.0)
	_mesh(Shapes.loft([[0.494, 0.214, 0.007, 0.2835], [0.499, 0.219, 0.009, 0.2870], [0.525, 0.245, 0.007, 0.2870], [0.532, 0.252, 0.007, 0.2835],
		[0.532, 0.252, 0.007, 0.2660]]), front, Vector3.ZERO, d)
	if i == 2:
		_box(Vector3(0.500, 0.200, 0.05), Vector3(0, -0.012, 0.242), _mat(Color("67684f"), 0.6), d, 0.0)
		_box(Vector3(0.470, 0.030, 0.002), Vector3(0.004, 0.109, 0.2585), _mat(Color("c9ae78")), d, 0.0)

	# One plate carries both the card and the pull under it.
	_mesh(Shapes.loft([[0.114, 0.088, 0.007, 0.2862], [0.118, 0.092, 0.009, 0.2850], [0.118, 0.092, 0.009, 0.2830]]), dull, Vector3(0, 0.040, 0), d)
	_cut(Vector2(0.092, 0.0345), Vector3(0, 0.0600, 0.2872), sheet, Rect2(i * 160, 532, 160, 52), d)
	_mesh(Shapes.loft([[0.090, 0.0325, 0.002, 0.2872], [0.092, 0.0345, 0.003, 0.2890], [0.098, 0.0405, 0.005, 0.2890], [0.101, 0.0435, 0.006, 0.2860]], false, false),
		steel, Vector3(0, 0.0600, 0), d)
	# The pull is a pressed cup, open underneath for the fingers.
	var rows: Array[PackedVector3Array] = []
	for p: Vector2 in [Vector2(0.036, 0), Vector2(0.0345, 0.010), Vector2(0.0315, 0.0165), Vector2(0.0265, 0.0200), Vector2(0.0200, 0.0215), Vector2(0.0100, 0.0220), Vector2(0.0075, 0.0200)]:
		var row := PackedVector3Array()
		for k: float in [-1.0, -0.985, -0.95, -0.9, -0.85, -0.5, 0.0, 0.5, 0.85, 0.9, 0.95, 0.985, 1.0]:
			var deep := sqrt(maxf(0.0, 1.0 - pow(maxf(0.0, (absf(k) - 0.85) / 0.15), 2.0)))
			row.append(Vector3(k * 0.049, p.x - 0.004 * (1.0 - deep), 0.2858 + p.y * deep))
		rows.append(row)
	_mesh(Shapes.grid(rows), _mat(Color("a4a7a6"), 0.3), Vector3.ZERO, d)
	_box(Vector3(0.094, 0.024, 0.001), Vector3(0, 0.010, 0.2866), _mat(Color("2b2c28")), d, 0.0)
	# The thumb latch, in its slot.
	_box(Vector3(0.026, 0.017, 0.002), Vector3(0.082, 0.020, 0.2838), _mat(Color("2b2c28")), d, 0.0005)
	_box(Vector3(0.014, 0.012, 0.009), Vector3(0.079, 0.020, 0.2870), steel, d, 0.002)


## A wide 24-pin printer, fed with fan-folded paper by its tractors.
func _build_printer(cab: Node3D, sheet: StandardMaterial3D) -> void:
	var beige := _mat(BEIGE, 0.55)
	var lower := _mat(Color("c2b798"), 0.55)
	var trim := _mat(BEIGE_DARK, 0.6)
	var line := _mat(Color("4d483b"))
	var black := _mat(BLACK, 0.4)
	var smoke := _mat(Color("3b3730"), 0.25)
	var steel := _mat(Color("b4b8ba"), 0.25)
	var pr := Node3D.new()
	cab.add_child(pr)
	pr.position = Vector3(0, 1.141, 0.05)
	for x in [-0.21, 0.21]:
		for z in [-0.13, 0.13]:
			_cylinder(0.014, 0.008, Vector3(x, 0.004, z), _mat(BLACK), pr, -1.0, 14)
	# The lower case, a seam, and the upper case with its sloping front.
	_mesh(Shapes.loft([[0.500, 0.340, 0.018, 0.047], [0.500, 0.340, 0.018, 0.016], [0.488, 0.328, 0.016, 0.007]]), lower, Vector3.ZERO, pr).rotation.x = -PI * 0.5
	_mesh(Shapes.loft([[0.496, 0.336, 0.016, 0.050], [0.496, 0.336, 0.016, 0.046]], false, false), line, Vector3.ZERO, pr).rotation.x = -PI * 0.5
	_mesh(Shapes.loft([[0.478, 0.212, 0.012, 0.106, 0.050], [0.486, 0.222, 0.015, 0.103, 0.050], [0.498, 0.334, 0.018, 0.057, 0.002],
		[0.501, 0.341, 0.019, 0.053, 0.0], [0.501, 0.341, 0.019, 0.049, 0.0]]), beige, Vector3.ZERO, pr).rotation.x = -PI * 0.5

	# Under the smoked lid is the print head. The platen turns in the opening behind.
	_mesh(Shapes.loft([[0.420, 0.046, 0.010, 0.133, 0.012], [0.428, 0.060, 0.013, 0.130, 0.007], [0.436, 0.088, 0.014, 0.112, -0.002], [0.438, 0.092, 0.014, 0.105, -0.002]]),
		smoke, Vector3.ZERO, pr).rotation.x = -PI * 0.5
	_box(Vector3(0.060, 0.003, 0.006), Vector3(0, 0.1125, 0.046), black, pr, 0.001)
	_box(Vector3(0.440, 0.001, 0.090), Vector3(0, 0.1065, -0.095), _mat(Color("1d1e1c")), pr, 0.0)
	_mesh(Shapes.lathe([[0.0, -0.215], [0.020, -0.215], [0.020, 0.215], [0.0, 0.215]], 24), _mat(Color("2f302f"), 0.6), Vector3(0, 0.110, -0.078), pr).rotation.z = PI * 0.5
	for side in [-1.0, 1.0]:
		_box(Vector3(0.010, 0.030, 0.092), Vector3(side * 0.225, 0.116, -0.094), beige, pr, 0.003)
		# Bail arms, and the tractors with their flip-up covers and sprocket pins.
		_rod(Vector3(side * 0.196, 0.108, -0.074), Vector3(side * 0.196, 0.140, -0.050), 0.0022, steel, pr)
		_box(Vector3(0.036, 0.020, 0.052), Vector3(side * 0.158, 0.114, -0.122), trim, pr, 0.003)
		_box(Vector3(0.032, 0.005, 0.048), Vector3(side * 0.158, 0.1285, -0.122), beige, pr, 0.002)
	_rod(Vector3(-0.198, 0.140, -0.050), Vector3(0.198, 0.140, -0.050), 0.0024, steel, pr)
	for x in [-0.105, 0.0, 0.105]:
		_mesh(Shapes.lathe([[0.0, -0.009], [0.0055, -0.009], [0.0066, -0.007], [0.0066, 0.007], [0.0055, 0.009], [0.0, 0.009]], 14), black, Vector3(x, 0.140, -0.050), pr).rotation.z = PI * 0.5
	# The platen knob, ribbed for the fingers.
	var knob := Node3D.new()
	pr.add_child(knob)
	knob.position = Vector3(0.243, 0.098, -0.078)
	knob.rotation.z = -PI * 0.5
	_mesh(Shapes.lathe([[0.010, -0.004], [0.010, 0.006], [0.0185, 0.007], [0.0190, 0.009], [0.0190, 0.026], [0.0170, 0.029], [0.0110, 0.029], [0.0100, 0.027], [0.0, 0.027]], 24), black, Vector3.ZERO, knob)
	for i in 16:
		var rib := _box(Vector3(0.0022, 0.0165, 0.0030), Vector3(cos(i * TAU / 16.0), 0, sin(i * TAU / 16.0)) * 0.0192 + Vector3(0, 0.0175, 0), black, knob, 0.0)
		rib.rotation.y = -i * TAU / 16.0

	# The sloping front: maker's plate, and the control panel.
	var slope := Node3D.new()
	pr.add_child(slope)
	slope.position = Vector3(0, 0.080, 0.1130)
	slope.rotation.x = 0.4115
	_box(Vector3(0.128, 0.003, 0.0205), Vector3(-0.155, 0.0002, 0.022), trim, slope, 0.001)
	_cut(Vector2(0.124, 0.0175), Vector3(-0.155, 0.0027, 0.022), sheet, Rect2(0, 592, 248, 35), slope).rotation.x = -PI * 0.5
	_mesh(Shapes.loft([[0.186, 0.056, 0.005, 0.0012], [0.190, 0.060, 0.006, -0.001]]), trim, Vector3(0.126, 0, 0), slope).rotation.x = -PI * 0.5
	_cut(Vector2(0.178, 0.048), Vector3(0.126, 0.0024, 0), sheet, Rect2(656, 540, 356, 96), slope).rotation.x = -PI * 0.5
	for i in 3:
		_led(Vector3(0.064 + i * 0.026, 0.0024, -0.0100), GREEN if i < 2 else AMBER, 0.0 if i else 3.0, slope)
	for i in 4:
		_box(Vector3(0.024, 0.006, 0.0095), Vector3(0.0635 + i * 0.0415, 0.0035, 0.0055), _mat(Color("a9aaa5") if i else Color("8fa08a"), 0.5), slope, 0.0015)

	# On the right: slots for air, and the power switch by the front.
	for i in 9:
		_box(Vector3(0.0015, 0.020, 0.004), Vector3(0.2502, 0.031, -0.105 + i * 0.010), line, pr, 0.0)
	_box(Vector3(0.002, 0.022, 0.030), Vector3(0.2505, 0.031, 0.105), line, pr, 0.0005)
	_box(Vector3(0.006, 0.016, 0.012), Vector3(0.2510, 0.031, 0.0985), black, pr, 0.001).rotation.y = 0.16
	_box(Vector3(0.006, 0.016, 0.012), Vector3(0.2510, 0.031, 0.1105), black, pr, 0.001).rotation.y = -0.16
	# The printer cable leaves at the back and drops behind the cabinet.
	_box(Vector3(0.050, 0.016, 0.024), Vector3(0.150, 0.032, -0.180), _mat(Color("8f8a79"), 0.55), pr, 0.002)
	_mesh(Shapes.tube([Vector3(0.150, 0.032, -0.190), Vector3(0.170, 0.020, -0.225), Vector3(0.225, 0.006, -0.262), Vector3(0.265, 0.004, -0.300),
		Vector3(0.270, -0.030, -0.349), Vector3(0.262, -0.20, -0.350)], 0.0042), _mat(Color("8f8a79"), 0.55), Vector3.ZERO, pr)
	_build_fanfold(pr, sheet)


## The paper: up from the platen, over, and down onto the pile behind. It bends
## stiffly at each fold, where the perforations are.
func _build_fanfold(pr: Node3D, sheet: StandardMaterial3D) -> void:
	var sheets := [
		[Vector2(-0.0567, 0.110), Vector2(-0.0560, 0.180), Vector2(-0.0640, 0.225), Vector2(-0.0950, 0.262)],
		[Vector2(-0.0950, 0.262), Vector2(-0.1450, 0.262), Vector2(-0.2050, 0.215), Vector2(-0.2300, 0.105)],
		[Vector2(-0.2300, 0.105), Vector2(-0.2280, 0.070), Vector2(-0.2300, 0.035), Vector2(-0.1950, 0.016)]]
	var from := Rect2(656, 0, 360, 528)
	var v := 0.0
	for s in sheets:
		var path := PackedVector3Array()
		var length := 0.0
		for i in 11:
			var p: Vector2 = (s[0] as Vector2).bezier_interpolate(s[1], s[2], s[3], i / 10.0)
			path.append(Vector3(0, p.y, p.x))
			if i:
				length += path[i].distance_to(path[i - 1])
		var pixels := minf(length / 0.36 * from.size.x, from.size.y - v)
		# Read upwards on the first sheet, so the print is the right way up from the front.
		var cut := Rect2(from.position.x, from.end.y - v - pixels, from.size.x, pixels)
		_mesh(Shapes.ribbon(path, 0.36, Rect2(cut.position / Vector2(CORNER_SHEET), cut.size / Vector2(CORNER_SHEET))), sheet, Vector3.ZERO, pr)
		v += pixels
	var paper := _mat(PAPER)
	for i in 6:
		_box(Vector3(0.36, 0.0022, 0.130), Vector3([0.0, 0.002, -0.001, 0.001, -0.002, 0.0][i], 0.002 + i * 0.0028, -0.255), paper, pr, 0.0)


## The shelf above: lever-arch files, a bookend and a globe.
func _build_shelf(sheet: StandardMaterial3D) -> void:
	var top := 1.737
	_box(Vector3(0.95, 0.032, 0.258), Vector3(-2.0, top - 0.016, -0.6115), _grained(Color("7a5233"), "wood", 3.0), null, 0.002)
	_box(Vector3(0.95, 0.030, 0.004), Vector3(-2.0, top - 0.016, -0.4815), _mat(Color("80583a"), 0.5), null, 0.0015)
	# Pressed steel brackets, screwed to the wall and to the board.
	var metal := _mat(Color("8f8d80"), 0.5)
	var steel := _mat(Color("b4b8ba"), 0.25)
	for x in [-2.33, -1.67]:
		_box(Vector3(0.028, 0.175, 0.004), Vector3(x, top - 0.1195, -0.747), metal, null, 0.0012)
		_box(Vector3(0.028, 0.004, 0.220), Vector3(x, top - 0.034, -0.638), metal, null, 0.0012)
		_mesh(Shapes.tube([Vector3(x, top - 0.180, -0.745), Vector3(x, top - 0.150, -0.720), Vector3(x, top - 0.066, -0.590), Vector3(x, top - 0.036, -0.560)], 0.0055, 4, 8), metal)
		for y in [0.060, 0.192]:
			_mesh(Shapes.lathe([[0.006, 0.0], [0.005, 0.002], [0.0, 0.003]], 12), steel, Vector3(x, top - y, -0.745)).rotation.x = PI * 0.5

	var spines := [Color("8c2f2a"), Color("2c4a66"), Color("c4bda4"), Color("2f5a45"), Color("2c4a66"), Color("a8802f"), Color("8c2f2a"), Color("2b2e33")]
	var wide := [0.064, 0.064, 0.048, 0.064, 0.066, 0.050, 0.064, 0.064]
	var tall := [0.292, 0.292, 0.286, 0.292, 0.297, 0.288, 0.292, 0.284]
	var pushed := [0.0, -0.004, 0.003, -0.001, 0.0, -0.010, 0.002, -0.003]
	var x := -2.455
	for i in spines.size():
		var b := Node3D.new()
		add_child(b)
		# The last one leans on its neighbour, standing on its lower left edge.
		var lean := 0.13 if i == 7 else 0.0
		x += sin(lean) * tall[i]
		b.position = Vector3(x, top, -0.606 + pushed[i])
		b.rotation.z = lean
		_build_binder(Vector2(wide[i], tall[i]), spines[i], sheet, i, b)
		x += wide[i] + 0.0015

	# A steel bookend keeps the lot from sliding.
	x += 0.012
	var plate := _mat(Color("3e4248"), 0.5)
	_mesh(Shapes.loft([[0.092, 0.078, 0.014, 0.0008], [0.095, 0.081, 0.016, 0.0022], [0.109, 0.095, 0.022, 0.0022], [0.112, 0.098, 0.024, 0.0], [0.112, 0.098, 0.024, -0.0012]]), plate, Vector3(x, top + 0.049, -0.580)).rotation.y = PI * 0.5
	_box(Vector3(0.080, 0.002, 0.100), Vector3(x + 0.039, top + 0.001, -0.580), plate, null, 0.0008)
	_build_globe(Vector3(-1.655, top, -0.6), sheet)


## A lever-arch file standing with its lower left edge at the origin.
func _build_binder(dims: Vector2, c: Color, sheet: StandardMaterial3D, i: int, b: Node3D) -> void:
	var cloth := _mat(c, 0.6)
	var board := _mat(c.lightened(0.06), 0.5)
	var steel := _mat(Color("b4b8ba"), 0.25)
	var mid := Vector3(dims.x * 0.5, dims.y * 0.5, 0)
	# A rounded spine between two boards, and the pages behind it.
	_mesh(Shapes.loft([[dims.x - 0.018, dims.y - 0.008, 0.003, 0.1180], [dims.x - 0.010, dims.y - 0.005, 0.003, 0.1160], [dims.x - 0.006, dims.y - 0.004, 0.003, 0.1120],
		[dims.x - 0.006, dims.y - 0.004, 0.003, 0.0900]], true, false), cloth, mid, b)
	for side in [-1.0, 1.0]:
		_box(Vector3(0.0032, dims.y, 0.228), mid + Vector3(side * (dims.x * 0.5 - 0.0016), 0, -0.004), board, b, 0.0012)
		# Steel shoes, where the corners would wear.
		_box(Vector3(0.0042, 0.0045, 0.022), Vector3(mid.x + side * (dims.x * 0.5 - 0.0019), 0.0022, 0.1000), steel, b, 0.001)
	_box(Vector3(dims.x - 0.010, dims.y - 0.022, 0.190), mid + Vector3(0, -0.006, -0.018), _mat(PAPER), b, 0.0)
	# The card in its holder, and the ring to pull it out by.
	var card := Vector2(minf(0.044, dims.x - 0.018), 0.108)
	_box(Vector3(card.x + 0.004, card.y + 0.004, 0.0014), Vector3(mid.x, dims.y * 0.655, 0.1181), _mat(c.darkened(0.35), 0.4), b, 0.0004)
	_cut(card, Vector3(mid.x, dims.y * 0.655, 0.1198), sheet, Rect2(i * 80, 328, 80, 196), b)
	_mesh(Shapes.lathe([[0.0145, -0.001], [0.0140, 0.0015], [0.0120, 0.0022], [0.0100, 0.0012], [0.0098, 0.0004]], 24), steel, Vector3(mid.x, 0.062, 0.1180), b).rotation.x = PI * 0.5
	_mesh(Shapes.lathe([[0.0102, 0.0], [0.0, 0.0002]], 20), _mat(Color("15161a")), Vector3(mid.x, 0.062, 0.1186), b).rotation.x = PI * 0.5


## A desk globe on a turned wooden foot, tilted in a brass arm.
func _build_globe(foot: Vector3, sheet: StandardMaterial3D) -> void:
	var wood := _mat(Color("5a3d26"), 0.4)
	var brass := _mat(Color("a98a4a"), 0.3)
	_mesh(Shapes.lathe([[0.050, 0.0], [0.052, 0.002], [0.052, 0.007], [0.049, 0.010], [0.046, 0.011], [0.047, 0.014], [0.044, 0.018], [0.030, 0.022], [0.018, 0.027],
		[0.013, 0.033], [0.013, 0.036]], 32), wood, foot)
	_mesh(Shapes.lathe([[0.013, 0.036], [0.017, 0.037], [0.017, 0.040], [0.010, 0.044], [0.0, 0.046]], 24), brass, foot)
	var globe := Node3D.new()
	add_child(globe)
	globe.position = foot + Vector3(0, 0.126, 0)
	globe.rotation.z = deg_to_rad(-23.5)
	var ball := _ball(0.075, Vector3.ZERO, sheet, globe, 40)
	ball.rotation.y = 2.6
	_crop(ball, Rect2(0, 0, 640, 320))
	var arm := []
	for i in 17:
		var a := i / 16.0 * PI - PI * 0.5
		arm.append(Vector3(cos(a), sin(a), 0) * 0.0825)
	_mesh(Shapes.tube(arm, 0.0019, 2, 8), brass, Vector3.ZERO, globe).scale.z = 2.6
	for y in [-0.0785, 0.0785]:
		_cylinder(0.0032, 0.013, Vector3(0, y, 0), brass, globe, -1.0, 12)


## A label facing +Z that shows the part of the corner's sheet inside `cut` (pixels).
func _cut(dims: Vector2, at: Vector3, sheet: StandardMaterial3D, cut: Rect2, parent: Node3D) -> Part:
	var label := _quad(dims, at, sheet, parent)
	_crop(label, cut)
	return label


func _crop(part: Part, cut: Rect2) -> void:
	var uvs: PackedVector2Array = part.arrays[Mesh.ARRAY_TEX_UV]
	for i in uvs.size():
		uvs[i] = (cut.position + uvs[i] * cut.size) / Vector2(CORNER_SHEET)
	part.arrays[Mesh.ARRAY_TEX_UV] = uvs


## Everything drawn for the cabinet, the printer and the shelf.
func _draw_corner_sheet(c: Control) -> void:
	var font := c.get_theme_default_font()
	var ink := Color("35322a")
	var blue := Color("27345a")
	c.draw_rect(Rect2(Vector2.ZERO, c.size), PAPER)
	_draw_map(c, Rect2(0, 0, 640, 320))

	# Cards for the backs of the files.
	for i in 8:
		var at := Vector2(i * 80, 328)
		c.draw_rect(Rect2(at + Vector2(6, 8), Vector2(68, 34)), [Color("8c2f2a"), Color("2c4a66"), Color("6d6552")][[0, 1, 2, 2, 1, 2, 0, 2][i]])
		c.draw_string(font, at + Vector2(0, 32), "H.R.O.", HORIZONTAL_ALIGNMENT_CENTER, 80, 18, PAPER)
		c.draw_string(font, at + Vector2(0, 88), ["SKY", "CAL", "RFI", "LOG", "HI", "OPS", "SKY", "MISC"][i], HORIZONTAL_ALIGNMENT_CENTER, 80, 32, ink)
		for k in 3:
			c.draw_line(at + Vector2(10, 122 + k * 26), at + Vector2(70, 122 + k * 26), Color("a5a28f"), 1.5)
		c.draw_string(font, at + Vector2(0, 118), ["A - F", "Dish 1", "1992", "Night", "21 cm", "Rota", "G - M", ""][i], HORIZONTAL_ALIGNMENT_CENTER, 80, 18, blue)
		c.draw_string(font, at + Vector2(0, 144), ["1991", "Dish 2", "1993", "1994", "", "1994", "1992", "??"][i], HORIZONTAL_ALIGNMENT_CENTER, 80, 18, blue)

	# Cards for the drawers, the maker's plate and the inventory tag.
	for i in 4:
		c.draw_string(font, Vector2(i * 160, 568), ["1978-83", "1984-88", "1989-92", "1993-"][i], HORIZONTAL_ALIGNMENT_CENTER, 160, 32, ink)
	c.draw_rect(Rect2(0, 590, 252, 40), Color("3a3b3a"))
	c.draw_rect(Rect2(5, 597, 25, 25), Color("4d5a78"))
	_write(c, "H", Vector2(10, 617), 21, Color("e4e2d4"))
	_write(c, "HELION", Vector2(38, 618), 23, Color("e4e2d4"))
	_write(c, "Tracer 24", Vector2(142, 618), 21, Color("b8c4a8"))
	c.draw_rect(Rect2(460, 592, 120, 44), Color("b9bab2"))
	c.draw_rect(Rect2(463, 595, 114, 38), ink, false, 1.5)
	c.draw_string(font, Vector2(460, 610), "PROPERTY H.R.O.", HORIZONTAL_ALIGNMENT_CENTER, 120, 12, ink)
	c.draw_string(font, Vector2(460, 630), "00417", HORIZONTAL_ALIGNMENT_CENTER, 120, 18, ink)

	# The printer's control panel.
	c.draw_rect(Rect2(652, 536, 364, 104), Color("3a3b3a"))
	for i in 3:
		c.draw_string(font, Vector2(656 + 26 + i * 52, 552), ["POWER", "READY", "PAPER"][i], HORIZONTAL_ALIGNMENT_CENTER, 56, 13, PAPER)
	c.draw_string(font, Vector2(850, 566), "24 PIN", HORIZONTAL_ALIGNMENT_CENTER, 150, 18, Color("b8c4a8"))
	for i in 4:
		c.draw_string(font, Vector2(656 + 8 + i * 83, 624), ["ON LINE", "LINE", "PAGE", "FONT"][i], HORIZONTAL_ALIGNMENT_CENTER, 90, 15, PAPER)

	# The postcard: a dish on a hill, at dusk.
	c.draw_rect(Rect2(260, 592, 180, 126), Color("e2dfd0"))
	for i in 11:
		c.draw_rect(Rect2(267, 599 + i * 8, 166, 8), Color("34506e").lerp(Color("c9926a"), i / 10.0))
	c.draw_colored_polygon(PackedVector2Array([Vector2(267, 690), Vector2(310, 676), Vector2(370, 672), Vector2(433, 684), Vector2(433, 711), Vector2(267, 711)]), Color("3e4f3a"))
	c.draw_line(Vector2(352, 676), Vector2(352, 650), PAPER, 5.0)
	c.draw_set_transform(Vector2(352, 645), -0.6)
	c.draw_colored_polygon(PackedVector2Array([Vector2(-30, -8), Vector2(30, -8), Vector2(20, 6), Vector2(8, 11), Vector2(-8, 11), Vector2(-20, 6)]), PAPER)
	c.draw_line(Vector2(0, -8), Vector2(0, -26), PAPER, 2.0)
	c.draw_set_transform(Vector2.ZERO)

	# Listing paper, as on the desk: green bars, sprocket holes, and a fold.
	c.draw_rect(Rect2(652, 0, 372, 532), PAPER)
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for i in 22:
		var y := i * 24.0
		c.draw_rect(Rect2(676, y, 320, 12), Color("c3d6bd"))
		for x in [666.0, 1006.0]:
			for k in 2:
				c.draw_circle(Vector2(x, y + 6 + k * 12), 3.2, Color("77735f"), true, -1.0, true)
		for k in 2:
			var s := ""
			for n in 26:
				s += " 1 2  1 3 1"[rng.randi() % 11] + "  "
			_write(c, s, Vector2(684, y + 10 + k * 12), 10, Color("4a4f52"))
	for x in [676.0, 996.0]:
		c.draw_line(Vector2(x, 0), Vector2(x, 528), Color("b3af9b"), 1.0)


## The world in two tones, for the globe. Coasts are [longitude, latitude, ...].
func _draw_map(c: Control, r: Rect2) -> void:
	c.draw_rect(r, Color("6f8fa0"))
	var at := func(lon: float, lat: float) -> Vector2:
		return r.position + Vector2((lon + 180.0) / 360.0, (90.0 - lat) / 180.0) * r.size
	for i in 11:
		c.draw_line(at.call(i * 30 - 150, 90), at.call(i * 30 - 150, -90), Color("85a1ae"), 1.0)
	for i in 5:
		c.draw_line(at.call(-180, i * 30 - 60), at.call(180, i * 30 - 60), Color("85a1ae"), 1.0)
	for k in COASTS.size():
		var pts := PackedVector2Array()
		for i in range(0, COASTS[k].size(), 2):
			pts.append(at.call(COASTS[k][i], COASTS[k][i + 1]))
		# Cut the corners twice, for soft coasts. Antarctica has to meet the map's edge.
		for pass_ in (0 if k == 5 else 2):
			var soft := PackedVector2Array()
			for i in pts.size():
				var next := pts[(i + 1) % pts.size()]
				soft.append(pts[i].lerp(next, 0.25))
				soft.append(pts[i].lerp(next, 0.75))
			pts = soft
		c.draw_colored_polygon(pts, [Color("b9ad78"), Color("93a173"), Color("c2a06f"), Color("a9a77a"), Color("bb9468"), Color("d8d8cc"), Color("d8d8cc")][k] if k < 7 else Color("a9a77a"))
		pts.append(pts[0])
		c.draw_polyline(pts, Color("6b6a4c"), 1.2, true)


func _build_walls() -> void:
	# Corkboard on the left wall.
	_box(Vector3(0.03, 0.96, 1.36), Vector3(-2.585, 1.6, 1.0), _grained(Color("6b4e34"), "wood", 3.0))
	_box(Vector3(0.03, 0.88, 1.28), Vector3(-2.578, 1.6, 1.0), _grained(Color("b98a5a"), "speck", 4.0))
	var sheets := [_drawn(Vector2i(160, 200), _draw_memo), _drawn(Vector2i(200, 160), _draw_plot), _drawn(Vector2i(128, 128), _draw_note),
		_drawn(Vector2i(200, 220), _draw_calendar)]
	var pins := [[1.8, 0.55, 0.2, 0.25, 0], [1.42, 0.55, 0.25, 0.2, 1], [1.78, 0.86, 0.12, 0.12, 2], [1.5, 0.88, 0.2, 0.25, 0],
		[1.76, 1.17, 0.25, 0.2, 1], [1.42, 1.2, 0.12, 0.12, 2], [1.64, 1.47, 0.24, 0.27, 3], [1.36, 1.42, 0.12, 0.12, 2]]
	for p in pins:
		var q := _quad(Vector2(p[2], p[3]), Vector3(-2.559, p[0], p[1]), sheets[p[4]])
		q.rotation = Vector3(0, PI * 0.5, _rng.randf_range(-0.07, 0.07))
		_ball(0.008, Vector3(-2.553, p[0] + p[3] * 0.42, p[1]), _mat([Color("c23b2e"), Color("3767a8"), Color("d9a62c")][_rng.randi() % 3], 0.3), null, 10)

	# Star chart on the right wall; whiteboard beyond it.
	_quad(Vector2(0.9, 0.9), Vector3(2.595, 1.6, 0.75), _drawn(Vector2i(512, 512), _draw_chart)).rotation.y = -PI * 0.5
	_box(Vector3(0.02, 0.8, 1.2), Vector3(2.59, 1.6, 2.0), _mat(Color("b4b8ba"), 0.3))
	_quad(Vector2(1.14, 0.74), Vector3(2.578, 1.6, 2.0), _drawn(Vector2i(512, 332), _draw_board)).rotation.y = -PI * 0.5

	# Clock, high on the left of the window. A little past three in the morning.
	var clock := Node3D.new()
	add_child(clock)
	clock.position = Vector3(-1.62, 2.4, -0.745)
	_mesh(Shapes.lathe([[0.145, 0.0], [0.15, 0.02], [0.145, 0.034], [0.133, 0.034], [0.13, 0.022]], 40), _mat(BLACK, 0.4), Vector3.ZERO, clock).rotation.x = PI * 0.5
	var face := _drawn(Vector2i(256, 256), _draw_clock, false)
	face.albedo_color = Color("7f877c")  # unlit, so toned down to match the wall
	face.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_quad(Vector2(0.27, 0.27), Vector3(0, 0, 0.022), face, clock)
	_rod(Vector3(-0.012, 0.001, 0.026), Vector3(0.066, -0.008, 0.026), 0.0045, _mat(BLACK), clock)
	_rod(Vector3(-0.01, -0.01, 0.028), Vector3(0.068, 0.072, 0.028), 0.003, _mat(BLACK), clock)
	_second_hand = Node3D.new()
	clock.add_child(_second_hand)
	_moving.append(_second_hand)
	_rod(Vector3(0, -0.025, 0.031), Vector3(0, 0.108, 0.031), 0.0015, _mat(Color("b3261e")), _second_hand)

	# Light switch, and a notice.
	_box(Vector3(0.012, 0.12, 0.08), Vector3(2.594, 1.2, 2.9), _mat(BEIGE))
	_quad(Vector2(0.2, 0.14), Vector3(-1.42, 1.62, -0.748), _drawn(Vector2i(200, 140), _draw_sign))


func _build_lights() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("050b14")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("7f93a0")
	env.ambient_light_energy = 0.2
	# Haze over the far landscape; far too thin to show indoors.
	env.fog_enabled = true
	env.fog_light_color = Color("23465a")
	env.fog_density = 0.0045
	env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	# Only one light casts shadows: a second one makes the renderer draw most of
	# the room again. The tube's shape the whole room; phones get the lamp's,
	# which reach less far and are cheaper.
	var phone := OS.has_feature("mobile")
	var tube := _omni(Vector3(1.2, 2.5, 1.5), Color("d6e6d2"), 0.8, 6.0)
	if not phone:
		tube.shadow_enabled = true
		var view := get_viewport()
		view.positional_shadow_atlas_size = 4096
		view.set_positional_shadow_atlas_quadrant_subdiv(0, Viewport.SHADOW_ATLAS_QUADRANT_SUBDIV_1)
		view.set_positional_shadow_atlas_quadrant_subdiv(1, Viewport.SHADOW_ATLAS_QUADRANT_SUBDIV_1)
	tube.shadow_blur = 2.0
	tube.shadow_opacity = 0.65
	_omni(SCREEN_AT + Vector3(0, 0.0, 0.35), Color("c4ded2"), 0.22, 1.5)
	var lamp := SpotLight3D.new()
	lamp.position = Vector3(-0.735, 1.18, -0.165)
	lamp.light_color = Color("ffc27a")
	lamp.light_energy = 1.35
	lamp.spot_range = 1.8
	lamp.spot_angle = 58.0
	lamp.spot_angle_attenuation = 0.6
	lamp.shadow_enabled = phone
	lamp.shadow_blur = 1.5
	add_child(lamp)
	lamp.look_at(Vector3(-0.6, TOP, 0.0))
	_omni(Vector3(-0.7, 1.05, 0.0), Color("ffc27a"), 0.32, 1.6)
	for n in find_children("*", "Light3D", true, false):
		if not n is DirectionalLight3D:
			n.light_cull_mask = 1


# --- things drawn on paper, dials and the moon ---

## A material showing what `draw` paints, rendered once. `draw` gets the canvas.
func _drawn(px: Vector2i, draw: Callable, opaque := true) -> StandardMaterial3D:
	var view := SubViewport.new()
	view.size = px
	view.disable_3d = true
	view.transparent_bg = true
	view.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(view)
	var c := Control.new()
	c.size = px
	c.draw.connect(draw.bind(c))
	view.add_child(c)
	var m := _mat(Color.WHITE).duplicate() as StandardMaterial3D
	m.albedo_texture = view.get_texture()
	_papers.append({"view": view, "mat": m})
	if not opaque:
		_unshade(m)
	return m


func _write(c: Control, s: String, at: Vector2, fs: int, col: Color) -> void:
	c.draw_string(c.get_theme_default_font(), at, s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)


func _draw_note(c: Control) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color("e8d45c"))
	for i in 3:
		_write(c, ["RA 19 22", "+27 03", "again ??"][i], Vector2(12, 40 + i * 34), 24, Color("27345a"))


## The lettering for the phone: digits, a card of names, and the function keys.
func _draw_phone_sheet(c: Control) -> void:
	var font := c.get_theme_default_font()
	var ink := Color("2a2c30")
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color("dcd8ca"))
	var letters := ["", "ABC", "DEF", "GHI", "JKL", "MNO", "PRS", "TUV", "WXY", "", "OPER", ""]
	for i in 12:
		var at := Vector2((i % 3) * 96, (i / 3) * 78)
		var tall: bool = letters[i] == ""
		c.draw_string(font, at + Vector2(0, 58 if tall else 46), "123456789*0#"[i], HORIZONTAL_ALIGNMENT_CENTER, 96, 52 if tall else 46, ink)
		c.draw_string(font, at + Vector2(0, 70), letters[i], HORIZONTAL_ALIGNMENT_CENTER, 96, 20, ink)
	c.draw_rect(Rect2(288, 0, 104, 234), PAPER)
	var names := ["Control", "Dish 2", "Gate", "Weather", "Dr. Moe", "Home"]
	for i in names.size():
		_write(c, names[i], Vector2(296, 27 + i * 39), 22, Color("27345a"))
		c.draw_line(Vector2(292, 37 + i * 39), Vector2(388, 37 + i * 39), Color("a5a28f"), 1.5)
	c.draw_rect(Rect2(0, 312, 392, 36), Color("a9aaa5"))
	for i in 4:
		c.draw_string(font, Vector2(i * 98, 338), ["HOLD", "MUTE", "REDIAL", "SPKR"][i], HORIZONTAL_ALIGNMENT_CENTER, 98, 23, ink)


## The lettering for the keyboard, laid out like the keys themselves. The empty row
## under the function keys isn't used.
func _draw_key_sheet(c: Control) -> void:
	var ink := Color("2b2b2a")
	var arrows := "↑↓←→↵⇧"
	c.draw_rect(Rect2(Vector2.ZERO, c.size), KEY_GREY)
	for key in _keys():
		var r := Rect2(key.rect.position * KEY_PX, key.rect.size * KEY_PX)
		c.draw_rect(r, KEY_GREY if key.grey else KEY_WHITE)
		var at := r.position + Vector2(20, 3)
		var legend: String = key.legend
		if legend == "":
			continue
		var lines := legend.split("\n")
		var second := lines[1] if lines.size() > 1 else ""
		if legend == "Tab":
			_write(c, legend, at + Vector2(0, 40), 15, ink)
			for y in [25, 43]:
				var stop := 38 if y == 25 else 58
				_key_arrow(c, "←" if y == 25 else "→", at + Vector2(38, y), 20, ink)
				c.draw_line(at + Vector2(stop, y - 6), at + Vector2(stop, y + 6), ink, 2.0)
		elif legend.length() == 1 and legend in arrows:
			_key_arrow(c, legend, at + Vector2(10, 33), 22, ink)
		elif lines[0].length() == 1 and second.length() == 1 and not second in arrows:
			_write(c, lines[0], at + Vector2(0, 27), 23, ink)
			_write(c, second, at + Vector2(0, 53), 23, ink)
		elif lines[0].length() == 1:
			# The tail of the J reaches back past where the letter starts.
			_write(c, lines[0], at + Vector2(5 if legend == "J" else 0, 31), 29, ink)
			if second.length() == 1:
				_key_arrow(c, second, at + Vector2(1, 47), 13, ink)
			else:
				_write(c, second, at + Vector2(0, 53), 14, ink)
		elif legend[0] in arrows:
			_key_arrow(c, legend[0], at + Vector2(0, 33), 18, ink)
			_write(c, legend.substr(2), at + Vector2(24, 38), 15, ink)
		else:
			for i in lines.size():
				_write(c, lines[i], at + Vector2(0, (38 if second == "" else 29) + i * 17), 15, ink)
	# The lock lights: three labels on a darker strip.
	var panel := Rect2(LOCK_PANEL.position * KEY_PX, LOCK_PANEL.size * KEY_PX)
	c.draw_rect(panel, Color("8f8b79"))
	for i in 3:
		var x := panel.position.x + i * panel.size.x / 3.0
		_write(c, ["Num", "Caps", "Scroll"][i], Vector2(x + 14, 24), 17, ink)
		_write(c, "Lock", Vector2(x + 14, 42), 17, ink)
		if i > 0:
			c.draw_line(Vector2(x, 0), Vector2(x, KEY_PX), ink, 3.0)


## The arrows printed on keys, `size` long. `at` is the middle of the left end.
func _key_arrow(c: Control, kind: String, at: Vector2, size: float, ink: Color) -> void:
	var mid := at + Vector2(size * 0.5, 0)
	if kind == "⇧":
		var pts := PackedVector2Array()
		for p in [[0, -8], [8, 0], [4, 0], [4, 7], [-4, 7], [-4, 0], [-8, 0], [0, -8]]:
			pts.append(mid + Vector2(p[0], p[1]))
		c.draw_polyline(pts, ink, 1.8, true)
		return
	if kind == "↵":
		c.draw_line(at + Vector2(size - 1, 0), at + Vector2(size - 1, -9), ink, 2.0, true)
		kind = "←"
	var dir: Vector2 = {"↑": Vector2.UP, "↓": Vector2.DOWN, "←": Vector2.LEFT, "→": Vector2.RIGHT}[kind]
	var tip := mid + dir * size * 0.5
	var neck := tip - dir * size * 0.45
	var wing := dir.orthogonal() * size * 0.26
	c.draw_line(mid - dir * size * 0.5, neck, ink, 2.2, true)
	c.draw_colored_polygon(PackedVector2Array([tip, neck + wing, neck - wing]), ink)


func _draw_lcd(c: Control) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color("8fa07c"))
	var ink := Color("1d271a")
	_write(c, "CONTROL ROOM", Vector2(12, 34), 27, ink)
	_write(c, "LINE 1", Vector2(12, 68), 24, ink)
	c.draw_string(c.get_theme_default_font(), Vector2(0, 68), "02:47", HORIZONTAL_ALIGNMENT_RIGHT, c.size.x - 12, 24, ink)


## One tile of a speaker grille: staggered holes punched in painted metal.
func _draw_grille(c: Control) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color("c4bca4"))
	for at in [Vector2(16, 16), Vector2(48, 16), Vector2(0, 48), Vector2(32, 48), Vector2(64, 48)]:
		c.draw_circle(at, 10.5, Color("2b2923"), true, -1.0, true)


func _draw_printout(c: Control) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), PAPER)
	for i in 8:
		c.draw_rect(Rect2(30, i * 48, c.size.x - 60, 24), Color("c3d6bd"))
	for i in 18:
		for x in [14.0, c.size.x - 14.0]:
			c.draw_circle(Vector2(x, 12 + i * 21), 4.5, Color("8f8b78"))
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for row in 16:
		var s := ""
		for i in 22:
			s += " 1 2  1 3 1"[rng.randi() % 11] + " "
		if row == 7:
			s = " 1   2     3  7  M  R  M  7  3     1     1  2"
		_write(c, s, Vector2(44, 19 + row * 24), 17, Color("30353a"))
	c.draw_set_transform(Vector2(205, 180), 0.03, Vector2(1.0, 0.22))
	c.draw_arc(Vector2.ZERO, 108, 0.2, TAU + 0.5, 60, Color("c22a20"), 7.0, true)
	c.draw_set_transform(Vector2.ZERO)
	_write(c, "3 beats!", Vector2(325, 170), 30, Color("c22a20"))


func _draw_memo(c: Control) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), PAPER)
	_write(c, "NIGHT SHIFT", Vector2(14, 30), 20, Color("33363a"))
	for i in 11:
		c.draw_line(Vector2(14, 50 + i * 12), Vector2(146 - (i * 37) % 50, 50 + i * 12), Color(0.2, 0.22, 0.25, 0.65), 3.0)


func _draw_plot(c: Control) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color("cfdcda"))
	for i in 9:
		c.draw_line(Vector2(20 + i * 20, 15), Vector2(20 + i * 20, 140), Color(0.3, 0.5, 0.5, 0.35), 1.0)
		c.draw_line(Vector2(20, 15 + i * 15.6), Vector2(180, 15 + i * 15.6), Color(0.3, 0.5, 0.5, 0.35), 1.0)
	var pts := PackedVector2Array()
	for i in 81:
		pts.append(Vector2(20 + i * 2, 118 - 80 * exp(-pow((i - 46) / 5.0, 2)) + sin(i * 1.9) * 5))
	c.draw_polyline(pts, Color("2b3f7a"), 2.5, true)


func _draw_calendar(c: Control) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color("e6e3d6"))
	c.draw_rect(Rect2(0, 0, c.size.x, 44), Color("8c2f2a"))
	_write(c, "OCTOBER 1994", Vector2(16, 31), 22, Color("f0ece0"))
	for d in 31:
		var at := Vector2(12 + ((d + 6) % 7) * 26, 72 + ((d + 6) / 7) * 27)
		_write(c, str(d + 1), at, 15, Color("33363a"))
		if d < 13:
			c.draw_line(at + Vector2(-2, 2), at + Vector2(16, -13), Color(0.7, 0.15, 0.1, 0.7), 2.0)


func _draw_chart(c: Control) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color("16283f"))
	var mid := c.size * 0.5
	var ink := Color("a9c4d6")
	for i in range(1, 5):
		c.draw_arc(mid, i * 56.0, 0, TAU, 80, Color(ink, 0.4), 1.5, true)
	for i in 12:
		c.draw_line(mid, mid + Vector2.from_angle(i * TAU / 12) * 224, Color(ink, 0.25), 1.2, true)
	c.draw_arc(mid, 232, 0, TAU, 100, ink, 4.0, true)
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	for k in 9:
		var at := mid + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 180)
		for i in 5:
			var to := at + Vector2(rng.randf_range(-42, 42), rng.randf_range(-42, 42))
			if to.distance_to(mid) < 220:
				c.draw_line(at, to, Color(ink, 0.7), 1.5, true)
				at = to
			c.draw_circle(at, rng.randf_range(2.5, 5.0), Color("f2ecd2"))
	_write(c, "NORTHERN SKY", Vector2(14, 30), 22, ink)


func _draw_board(c: Control) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color("dfe3e0"))
	var blue := Color("2b4a9a")
	_write(c, "S/N = 14 dB ??", Vector2(30, 60), 36, blue)
	_write(c, "not satellite - checked", Vector2(30, 110), 26, Color("33363a"))
	_write(c, "drift = 0", Vector2(30, 155), 30, Color("b3261e"))
	_write(c, "1, 1, 2, ...", Vector2(300, 170), 34, blue)
	c.draw_line(Vector2(60, 290), Vector2(460, 290), blue, 3.0)
	c.draw_line(Vector2(60, 290), Vector2(60, 195), blue, 3.0)
	for i in 3:
		c.draw_polyline(PackedVector2Array([Vector2(130 + i * 70, 288), Vector2(142 + i * 70, 210), Vector2(154 + i * 70, 288)]), Color("b3261e"), 3.0, true)


func _draw_sign(c: Control) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color("e6e3d6"))
	c.draw_rect(Rect2(0, 0, c.size.x, 40), Color("a8322a"))
	_write(c, "QUIET ZONE", Vector2(30, 30), 24, Color("f0ece0"))
	for i in 3:
		_write(c, ["No radios", "No microwave", "Door stays shut"][i], Vector2(18, 68 + i * 27), 20, Color("33363a"))


func _draw_scope(c: Control) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color("04140c"))
	for i in 7:
		c.draw_line(Vector2(20 + i * 20, 10), Vector2(20 + i * 20, 150), Color(0.3, 0.9, 0.5, 0.16), 1.0)
		c.draw_line(Vector2(10, 20 + i * 20), Vector2(150, 20 + i * 20), Color(0.3, 0.9, 0.5, 0.16), 1.0)
	var pts := PackedVector2Array()
	for i in 71:
		pts.append(Vector2(10 + i * 2, 80 + sin(i * 0.36) * 42 * exp(-pow((i - 35) / 20.0, 2))))
	c.draw_polyline(pts, Color(0.3, 1.0, 0.5, 0.25), 7.0, true)
	c.draw_polyline(pts, Color("9dffb8"), 2.0, true)


func _draw_meter(c: Control) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color("eee3bf"))
	var o := Vector2(80, 98)
	c.draw_arc(o, 66, PI + 0.65, TAU - 0.95, 30, Color("33363a"), 2.5, true)
	c.draw_arc(o, 66, TAU - 0.95, TAU - 0.65, 12, Color("c22a20"), 6.0, true)
	for i in 9:
		var d := Vector2.from_angle(PI + 0.65 + i * (PI - 1.3) / 8.0)
		c.draw_line(o + d * 66, o + d * 76, Color("33363a"), 2.0, true)
	_write(c, "dB", Vector2(70, 72), 17, Color("33363a"))


func _draw_clock(c: Control) -> void:
	var o := c.size * 0.5
	c.draw_circle(o, 124, Color("e9e6d8"))
	for i in 60:
		var d := Vector2.from_angle(i * TAU / 60.0)
		c.draw_line(o + d * (104 if i % 5 == 0 else 112), o + d * 119, Color("2a2c2e"), 4.0 if i % 5 == 0 else 1.5, true)
	for h in range(1, 13):
		var at := o + Vector2.from_angle(h * TAU / 12.0 - PI * 0.5) * 84
		var w := c.get_theme_default_font().get_string_size(str(h), HORIZONTAL_ALIGNMENT_LEFT, -1, 28).x
		_write(c, str(h), at + Vector2(-w * 0.5, 10), 28, Color("2a2c2e"))


## The two stickers on the front of the computer, with a gap between them.
func _draw_stickers(c: Control) -> void:
	var font := c.get_theme_default_font()
	var blue := Color("2d5a86")
	c.draw_rect(Rect2(Vector2.ZERO, c.size), BEIGE)
	c.draw_rect(Rect2(0, 0, 134, 128), Color("b4bcc4"))
	c.draw_set_transform(Vector2(67, 52), -0.15, Vector2(1.0, 0.72))
	c.draw_arc(Vector2.ZERO, 50, 0.3, TAU - 0.2, 40, blue, 6.0, true)
	c.draw_set_transform(Vector2.ZERO)
	c.draw_string(font, Vector2(0, 68), "586", HORIZONTAL_ALIGNMENT_CENTER, 134, 42, blue)
	c.draw_string(font, Vector2(0, 118), "PROCESSOR", HORIZONTAL_ALIGNMENT_CENTER, 134, 18, blue)
	c.draw_rect(Rect2(151, 0, 134, 128), Color("d2d6d8"))
	c.draw_string(font, Vector2(151, 24), "Ready for", HORIZONTAL_ALIGNMENT_CENTER, 134, 18, BLACK)
	for i in 5:
		c.draw_rect(Rect2(170 + i * 20, 76 - i * 9, 15, 14 + i * 9), [Color("c23b2e"), Color("d9a62c"), Color("3f8f4f"), Color("2f5d8a"), Color("6a4a8a")][i])
	c.draw_string(font, Vector2(151, 116), "MULTIMEDIA", HORIZONTAL_ALIGNMENT_CENTER, 134, 18, BLACK)


func _draw_moon(c: Control) -> void:
	var o := c.size * 0.5
	c.draw_circle(o, 60, Color("e9efe6"), true, -1.0, true)
	for m in [[-18, -16, 20], [8, -24, 12], [20, 2, 15], [-24, 14, 11], [2, 24, 16], [28, -20, 7]]:
		c.draw_circle(o + Vector2(m[0], m[1]), m[2], Color(0.62, 0.7, 0.7, 0.4), true, -1.0, true)


# --- pieces ---

func _stain(c: Color) -> StandardMaterial3D:
	var m := _flat(Color.WHITE)
	m.albedo_texture = Shapes.radial(Color(c, c.a * 0.5), Color(c, 0), 0.8)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return m


func _decal(dims: Vector2, at: Vector3, rot: Vector3, m: Material) -> void:
	_quad(dims, at, m).rotation = rot


## A label lying flat, face up, showing the part of a drawn sheet inside `cut` (pixels).
func _sticker(dims: Vector2, at: Vector3, m: StandardMaterial3D, cut: Rect2, parent: Node3D, whole := PHONE_SHEET) -> void:
	var label := _quad(dims, at, m, parent)
	label.rotation.x = -PI * 0.5
	var uvs: PackedVector2Array = label.arrays[Mesh.ARRAY_TEX_UV]
	for i in uvs.size():
		uvs[i] = (cut.position + uvs[i] * cut.size) / Vector2(whole)
	label.arrays[Mesh.ARRAY_TEX_UV] = uvs


## A soft dark patch under something on the desk. `at.y` is above the desk top.
func _shadow(dims: Vector2, at: Vector3) -> void:
	_quad(dims, Vector3(at.x, TOP + 0.0012 + at.y, at.z), _blob).rotation.x = -PI * 0.5


func _crumple(at: Vector3, r: float, dice: int) -> void:
	var ball := _mesh(Shapes.crumple(r, PAPER.darkened([0.04, 0.14, 0.08][dice % 3]), dice), _mat(Color.WHITE), at)
	ball.rotation = Vector3(_rng.randf(), _rng.randf(), _rng.randf()) * TAU


func _knob(at: Vector3, r: float, parent: Node3D) -> void:
	_mesh(Shapes.lathe([[r * 1.25, 0.0], [r * 1.25, 0.003], [r, 0.004], [r * 0.9, 0.022], [r * 0.75, 0.025], [0.0, 0.025]], 20), _mat(BLACK, 0.4), at, parent).rotation.x = PI * 0.5
	var a := _rng.randf_range(-1.2, 1.2)
	_box(Vector3(0.003, r * 0.8, 0.002), at + Vector3(-sin(a) * r * 0.5, cos(a) * r * 0.5, 0.0255), _mat(Color("e4e2d4")), parent).rotation.z = a


## A push button in a dark ring, facing you.
func _round_button(at: Vector3, r: float, m: Material, gap: Material, parent: Node3D) -> void:
	_mesh(Shapes.lathe([[r * 1.15, 0.0], [r * 1.15, 0.0006], [0.0, 0.0006]], 24), gap, at, parent).rotation.x = PI * 0.5
	_mesh(Shapes.lathe([[r, 0.0], [r, 0.003], [r * 0.85, 0.004], [0.0, 0.004]], 24), m, at, parent).rotation.x = PI * 0.5


func _omni(at: Vector3, c: Color, energy: float, reach: float) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.position = at
	l.light_color = c
	l.light_energy = energy
	l.omni_range = reach
	add_child(l)
	return l


## Every distinct set of material features is another shader to compile, which
## holds up the first frame. So all plain surfaces carry vertex colours (used by
## the landscape) and emission (used by the lamps), whether they need them or not.
func _share(m: StandardMaterial3D) -> void:
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.emission_enabled = true


## A plain surface. The same colour and roughness always give the same material.
func _mat(c: Color, rough := 0.9) -> StandardMaterial3D:
	var key := "%s/%.2f" % [c.to_html(), rough]
	if not _mats.has(key):
		var m := StandardMaterial3D.new()
		m.albedo_color = c
		m.roughness = rough
		_share(m)
		_mats[key] = m
		_plain[m] = true
	return _mats[key]


## A surface with grain from _grains, laid on from all sides so nothing needs UVs.
func _grained(c: Color, kind: String, density: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.albedo_texture = _grains[kind]
	m.roughness = 0.92
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3.ONE * density
	return m


func _flat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	_unshade(m)
	return m


func _unshade(m: StandardMaterial3D) -> void:
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.disable_fog = true


func _glow(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c * 0.3
	_share(m)
	m.emission = c
	return m


func _led(at: Vector3, c: Color, rate: float, parent: Node3D) -> void:
	var m := _glow(c)
	_box(Vector3(0.009, 0.007, 0.005), at, m, parent)
	_leds.append({"mat": m, "rate": rate, "phase": _rng.randf() * PI * 0.5})


## Printed lettering, `h` metres tall.
func _text(s: String, at: Vector3, h: float, c: Color, parent: Node3D) -> Label3D:
	var l := Label3D.new()
	l.text = s
	l.font_size = 48
	l.pixel_size = h / 48.0
	l.outline_size = 0
	l.modulate = c
	l.shaded = true
	l.double_sided = false
	l.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	l.position = at
	parent.add_child(l)
	return l


func _mesh(arrays: Array, m: Material, at := Vector3.ZERO, parent: Node3D = null) -> Part:
	var part := Part.new()
	part.arrays = arrays
	part.material = m
	part.position = at
	(parent if parent else self).add_child(part)
	_parts.append(part)
	return part


func _box(dims: Vector3, at: Vector3, m: Material, parent: Node3D = null, bevel := -1.0) -> Part:
	return _mesh(Shapes.box(dims, bevel), m, at, parent)


func _quad(dims: Vector2, at: Vector3, m: Material, parent: Node3D = null) -> Part:
	var mesh := QuadMesh.new()
	mesh.size = dims
	return _mesh(mesh.get_mesh_arrays(), m, at, parent)


func _ball(r: float, at: Vector3, m: Material, parent: Node3D = null, segs := 20) -> Part:
	var mesh := SphereMesh.new()
	mesh.radius = r
	mesh.height = r * 2.0
	mesh.radial_segments = segs
	mesh.rings = maxi(3, segs / 2)
	return _mesh(mesh.get_mesh_arrays(), m, at, parent)


func _cylinder(r: float, h: float, at: Vector3, m: Material, parent: Node3D = null, r_top := -1.0, segs := 24) -> Part:
	var mesh := CylinderMesh.new()
	mesh.top_radius = r_top if r_top >= 0.0 else r
	mesh.bottom_radius = r
	mesh.height = h
	mesh.radial_segments = segs
	mesh.rings = 0
	return _mesh(mesh.get_mesh_arrays(), m, at, parent)


## A round bar from a to b, `r_a` thick, or tapering to `r_b` at b.
func _rod(a: Vector3, b: Vector3, r_a: float, m: Material, parent: Node3D = null, r_b := -1.0) -> Part:
	var bar := _cylinder(r_a, a.distance_to(b), (a + b) * 0.5, m, parent, r_b, 8)
	bar.quaternion = Quaternion(Vector3.UP, (b - a).normalized())
	return bar


## Joins all parts that share a kind of surface and layer into one mesh.
func _merge() -> void:
	var groups := {}
	for part in _parts:
		var root: Node3D = self
		for m in _moving:
			if m.is_ancestor_of(part):
				root = m
		var xf := part.transform
		var up := part.get_parent()
		while up != root:
			xf = (up as Node3D).transform * xf
			up = up.get_parent()
		# Plain surfaces that differ only in colour become one: the colour moves
		# from the material to the mesh.
		var material := part.material as StandardMaterial3D
		var color := Color.WHITE
		if material and _plain.has(material) and part.arrays[Mesh.ARRAY_COLOR] == null:
			color = material.albedo_color
			material = _mat(Color.WHITE, material.roughness)
		var key := [root, material if material else part.material, part.layers]
		if not groups.has(key):
			groups[key] = []
		groups[key].append([part.arrays, xf, color])
	for key in groups:
		var joined := MeshInstance3D.new()
		joined.mesh = Shapes.join(groups[key])
		joined.material_override = key[1]
		joined.layers = key[2]
		# A lamp redraws all its shadows whenever something that casts one moves.
		# The reels and needles never stop, and their shadows are too small to see.
		# The chair turns as you sit down, and its shadow is hardly in view.
		if key[0] != self:
			joined.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		key[0].add_child(joined)
	for part in _parts:
		part.queue_free()
	_parts.clear()


## Shaders are compiled the first time something is drawn with them, and the
## Compatibility renderer can't do that ahead of time. Drawing one new kind of
## material per frame spreads the work out, so the game never freezes for long.
func _warm_up() -> void:
	var kinds := {}
	var all := find_children("*", "GeometryInstance3D", true, false)
	for g: GeometryInstance3D in all:
		g.visible = false
		var m := g.material_override as StandardMaterial3D
		var kind := g.get_class()
		if m:
			kind = str([m.shading_mode, m.transparency, m.uv1_triplanar])
		elif g is MeshInstance3D:
			kind = "glass"
		if not kinds.has(kind):
			kinds[kind] = []
		kinds[kind].append(g)
	for kind in kinds:
		for g in kinds[kind]:
			g.visible = true
		await get_tree().process_frame
	await get_tree().process_frame
	warm = true


## Swaps the drawn papers for copies with mipmaps, so small print doesn't shimmer.
func _settle_papers() -> void:
	if DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	for p in _papers:
		var img: Image = p.view.get_texture().get_image()
		img.generate_mipmaps()
		p.mat.albedo_texture = ImageTexture.create_from_image(img)
		p.view.queue_free()
	_papers.clear()
