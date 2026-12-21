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

const SKY := 280.0  ## How far away the sky is.
const DISH_AT := Vector2(-29.5, -76.0)  ## The big radio telescope, seen from above: x and z.
const HUT_AT := Vector2(-24.0, -69.0)
const HUT_TURN := -0.1
const HUT_SHEET := Vector2i(256, 256)
const POND := Vector2(5.5, -84.0)
const TREES: Array[Vector2] = [Vector2(-15, -70), Vector2(-39, -64), Vector2(9.5, -72), Vector2(-55, -78), Vector2(24, -76),
	Vector2(-4.5, -80), Vector2(-17, -86), Vector2(-20, -92), Vector2(-46, -92), Vector2(15, -62)]
const FIELD_ROWS: Array[float] = [24.0, 35.0, 46.0, 59.0, 74.0, 91.0, 116.0]  ## Distances of the edges between fields.
const FIELD_NEAR := 12.0
const FIELD_FAR := 118.0
const FIELD_LINES := Vector2(-0.92, 1.7)  ## The sheet of fields starts at this x per metre of distance, and is this wide.
const FIELD_SHEET := Vector2i(2048, 512)
const SLOPE_SHEET := Vector2i(2048, 256)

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
		"plaster": Shapes.grain(0.05, 0.07),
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
	var wall := _grained(Color("b3b196"), "plaster", 1.6)
	var trim := _mat(Color("6b6250"), 0.6)
	# The wall behind the desk, around a window 2.4 m wide.
	_box(Vector3(6.0, 1.36, 0.1), Vector3(0, 0.68, -0.8), wall, null, 0.0)
	_box(Vector3(6.0, 0.4, 0.1), Vector3(0, 2.5, -0.8), wall, null, 0.0)
	_box(Vector3(1.8, 0.94, 0.1), Vector3(-2.1, 1.83, -0.8), wall, null, 0.0)
	_box(Vector3(1.8, 0.94, 0.1), Vector3(2.1, 1.83, -0.8), wall, null, 0.0)
	_box(Vector3(0.1, 2.7, 6.0), Vector3(-2.65, 1.35, 2.0), wall, null, 0.0)
	_box(Vector3(0.1, 2.7, 6.0), Vector3(2.65, 1.35, 2.0), wall, null, 0.0)
	_box(Vector3(6.0, 2.7, 0.1), Vector3(0, 1.35, 4.7), wall, null, 0.0)

	# Window: frame, sashes, sill, latch, and blinds pulled most of the way up.
	for x in [-1.22, 0.0, 1.22]:
		_box(Vector3(0.055, 0.98, 0.13), Vector3(x, 1.83, -0.785), trim)
	for x in [-0.6, 0.6]:
		for d in [-0.565, 0.565]:
			_box(Vector3(0.03, 0.92, 0.04), Vector3(x + d, 1.83, -0.81), _mat(Color("8b8370"), 0.5))
		for y in [1.38, 2.28]:
			_box(Vector3(1.15, 0.03, 0.04), Vector3(x, y, -0.81), _mat(Color("8b8370"), 0.5))
	_box(Vector3(0.03, 0.07, 0.03), Vector3(-0.045, 1.8, -0.775), _mat(Color("b9b6a8"), 0.3))
	_box(Vector3(2.6, 0.035, 0.24), Vector3(0, 1.362, -0.7), trim)
	_box(Vector3(2.6, 0.07, 0.03), Vector3(0, 1.315, -0.735), trim)
	_box(Vector3(2.56, 0.07, 0.05), Vector3(0, 2.32, -0.73), trim)
	_box(Vector3(2.4, 0.035, 0.05), Vector3(0, 2.275, -0.71), _mat(BEIGE))
	for i in 9:
		var slat := _box(Vector3(2.36, 0.003, 0.045), Vector3(0, 2.25 - i * 0.012, -0.71), _mat(BEIGE))
		slat.rotation.x = 0.25
	_box(Vector3(2.36, 0.014, 0.045), Vector3(0, 2.135, -0.71), _mat(BEIGE))
	_mesh(Shapes.tube([Vector3(1.08, 2.27, -0.68), Vector3(1.085, 1.9, -0.675), Vector3(1.08, 1.58, -0.675)], 0.003), _mat(PAPER))
	_cylinder(0.009, 0.035, Vector3(1.08, 1.565, -0.675), _mat(BEIGE))

	# Carpet tiles, baseboards, and the suspended ceiling.
	_box(Vector3(6.0, 0.1, 6.0), Vector3(0, -0.05, 2.0), _grained(Color("56616d"), "carpet", 2.4))
	var seam := _mat(Color("39424c"))
	for i in 11:
		_box(Vector3(0.006, 0.002, 6.0), Vector3(-2.5 + i * 0.5, 0.001, 2.0), seam)
		_box(Vector3(6.0, 0.002, 0.006), Vector3(0, 0.001, -0.5 + i * 0.5), seam)
	for side in [-2.59, 2.59]:
		_box(Vector3(0.02, 0.1, 6.0), Vector3(side, 0.05, 2.0), trim)
	_box(Vector3(5.2, 0.1, 0.02), Vector3(0, 0.05, -0.74), trim)
	_box(Vector3(6.0, 0.1, 6.0), Vector3(0, 2.76, 2.0), _grained(Color("c9c6b4"), "speck", 2.2))
	var rail := _mat(Color("a8a596"), 0.5)
	for i in 9:
		_box(Vector3(0.024, 0.016, 6.0), Vector3(-2.4 + i * 0.6, 2.704, 2.0), rail)
		_box(Vector3(6.0, 0.016, 0.024), Vector3(0, 2.704, -0.6 + i * 0.6), rail)
	# A water stain, and an air vent.
	_decal(Vector2(0.42, 0.36), Vector3(-0.85, 2.708, 0.95), Vector3(PI * 0.5, 0, 0),
		_stain(Color(0.36, 0.25, 0.1, 0.4)))
	_box(Vector3(0.5, 0.012, 0.5), Vector3(-0.3, 2.7, -0.0), rail)
	for i in 8:
		_box(Vector3(0.44, 0.008, 0.022), Vector3(-0.3, 2.692, -0.2 + i * 0.056), _mat(Color("4d4b44")))

	# Fluorescent fittings with louvres. Only one still works.
	var tube_mat := _glow(Color("d8f0dc"))
	tube_mat.emission_energy_multiplier = 1.4
	for fit in [[Vector3(1.2, 2.67, 1.5), tube_mat], [Vector3(-1.2, 2.67, 1.5), _mat(Color("8f938c"), 0.3)]]:
		var at: Vector3 = fit[0]
		_box(Vector3(0.58, 0.03, 1.2), at + Vector3(0, 0.03, 0), _mat(Color("d5d3c6"), 0.5))
		for x in [-0.28, 0.28]:
			_box(Vector3(0.02, 0.07, 1.2), at + Vector3(x, 0, 0), _mat(Color("d5d3c6"), 0.5))
		for x in [-0.12, 0.12]:
			var tube := _cylinder(0.018, 1.12, at + Vector3(x, -0.005, 0), fit[1])
			tube.rotation.x = PI * 0.5
		for i in 9:
			_box(Vector3(0.54, 0.035, 0.004), at + Vector3(0, -0.025, -0.52 + i * 0.13), _mat(Color("d5d3c6"), 0.4))

	# Radiator under the window, and a wall socket.
	for i in 16:
		_box(Vector3(0.05, 0.42, 0.07), Vector3(-0.45 + i * 0.06, 0.34, -0.68), _mat(Color("b9b5a2"), 0.5), null, 0.015)
	_box(Vector3(0.08, 0.12, 0.012), Vector3(0.62, 0.32, -0.745), _mat(BEIGE))


# --- beyond the window ---
# A valley at roughly 2 : 5, so that a big dish fits in the window at a short distance. From
# where you walk you can't see the ground closer than some 33 m: the sill is in the way.

## Height of the fields: gentle swells that rise towards the hills.
func _field(x: float, z: float) -> float:
	var far := smoothstep(28.0, 112.0, -z)
	return -2.9 + far * 3.6 + sin(x * 0.09 + z * 0.06) * 0.42 * (0.5 + far * 0.6) \
		+ sin(x * 0.17 - z * 0.13 + 2.0) * 0.2 + sin(x * 0.045 + 1.3) * 0.5 * far


func _build_outside() -> void:
	_build_sky()
	_build_mountains()
	_build_fields()
	var first := _parts.size()
	_build_dish(DISH_AT, 4.6, true)
	_build_dish(Vector2(-11.5, -99), 3.0, false)
	_build_dish(Vector2(-66, -108), 2.6, false)
	_build_yard()
	for i in range(first, _parts.size()):
		_parts[i].layers = OUTSIDE

	# Moonlight, for the landscape only.
	var moon := DirectionalLight3D.new()
	moon.light_color = Color("b4cdea")
	moon.light_energy = 0.95
	moon.light_cull_mask = OUTSIDE
	moon.rotation = Vector3(deg_to_rad(-28), deg_to_rad(68), 0)
	add_child(moon)


func _build_sky() -> void:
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
	_quad(Vector2(1160, 160), Vector3(0, 70, -SKY), sky)

	var moon_at := Vector3(10.6, 27.3, 8 - SKY)

	# Stars, thicker along the Milky Way. Most are faint, and a few stand out.
	var star := QuadMesh.new()
	star.size = Vector2(0.9, 0.9)
	var star_mat := _flat(Color.WHITE)
	star_mat.albedo_texture = Shapes.radial(Color.WHITE, Color(1, 1, 1, 0), 0.3)
	star_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	star.material = star_mat
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = star
	mm.instance_count = 2100
	var dust := RandomNumberGenerator.new()
	dust.seed = 8
	for i in mm.instance_count:
		# The first 1500 use the room's own random numbers, which the rest of the room follows on from.
		var rng := _rng if i < 1500 else dust
		var at := Vector3(rng.randf_range(-210, 210), rng.randf_range(7, 140), 5 - SKY)
		var bright := pow(rng.randf(), 4.0)
		if i % 2 or i >= 1500:
			var along := rng.randf_range(-160, 160)
			at = _milky_way(along, rng.randfn(0.0, 9.0 if i < 1500 else 5.0))
			bright *= 0.4 if i < 1500 else 0.15
		var c := Color("a4c6ff").lerp(Color("ffe0ba"), rng.randf()) * (0.34 + bright)
		c.a = smoothstep(6.0, 34.0, at.y) * smoothstep(6.0, 16.0, Vector2(at.x - moon_at.x, at.y - moon_at.y).length())
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * (0.62 + bright * 1.5)), at))
		mm.set_instance_color(i, c)
	var stars := MultiMeshInstance3D.new()
	stars.multimesh = mm
	add_child(stars)

	# The moon, low over the mountains on the right.
	var face := _drawn(Vector2i(256, 256), _draw_moon, false)
	face.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	face.render_priority = 1
	_quad(Vector2(10, 10), moon_at, face)

	# Everything soft in the sky is made of the same blurred spot: the Milky Way, the
	# moon's halo, thin clouds, and the haze between the hills and the mountains.
	var soft := _flat(Color.WHITE)
	soft.albedo_texture = Shapes.radial(Color.WHITE, Color(1, 1, 1, 0), 0.4)
	soft.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	for i in 46:
		var size := dust.randf_range(14, 34)
		_soft(soft, Vector2(size * 1.7, size), _milky_way(-150 + i * 6.6, dust.randfn(0.0, 3.5)),
			Color(0.42, 0.52, 0.72, dust.randf_range(0.03, 0.085)), 0.5)
	for h in [[150, 0.1], [62, 0.13], [27, 0.2]]:
		_soft(soft, Vector2(h[0], h[0]), moon_at - Vector3(0, 0, 1), Color(0.55, 0.74, 0.9, h[1]))
	# [x, y, length, how many wisps]
	for bank in [[34, 23.5, 50, 9], [-14, 31.5, 36, 6], [-120, 30, 70, 11], [-196, 23, 60, 8], [96, 33, 70, 9], [-60, 20.5, 40, 6]]:
		for i in int(bank[3]):
			var k := dust.randf_range(-0.5, 0.5)
			var at := Vector3(bank[0] + k * bank[2], bank[1] + k * 1.5 + dust.randfn(0.0, 0.7), 11 - SKY + i * 0.02)
			var lit := exp(-absf(at.x - moon_at.x) / 38.0)
			_soft(soft, Vector2(bank[2] * dust.randf_range(0.3, 0.75), dust.randf_range(0.9, 2.4)), at,
				Color(0.3, 0.42, 0.52, 0.16).lerp(Color(0.72, 0.82, 0.88, 0.26), lit))
	for i in 12:
		_soft(soft, Vector2(120, 13), Vector3(-190 + i * 34, 3.5 + sin(i * 2.1), -165), Color(0.24, 0.42, 0.5, 0.2))


## A place in the sky along the Milky Way, `off` to the side of its middle.
func _milky_way(along: float, off: float) -> Vector3:
	return Vector3(along - off * 0.5, 56.0 + along * 0.55 + off, 4 - SKY)


func _soft(m: Material, dims: Vector2, at: Vector3, c: Color, turn := 0.0) -> void:
	var spot := _quad(dims, at, m)
	spot.rotation.z = turn
	_paint(spot, c)


func _paint(part: Part, c: Color) -> void:
	var colors := PackedColorArray()
	colors.resize((part.arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size())
	colors.fill(c)
	part.arrays[Mesh.ARRAY_COLOR] = colors


## Columns for Shapes.terrain: close together where the window shows them, then a few wide ones.
func _fan(count: int, left := -0.92, right := 0.78) -> PackedFloat32Array:
	var lines := PackedFloat32Array([-2.4, -1.5, -1.1])
	for i in count + 1:
		lines.append(lerpf(left, right, float(i) / count))
	lines.append_array(PackedFloat32Array([1.0, 1.4, 2.4]))
	return lines


func _build_mountains() -> void:
	# What the slopes look like is drawn on a sheet. Across, it follows the line of sight; from
	# bottom to top it goes from woods to rock to snow, and each corner of the mesh says how far
	# up that scale it is (in the alpha of its colour). So the edges of the snow and the gullies
	# in the rock are as fine as the sheet, not as coarse as the mesh.
	var land := _drawn(SLOPE_SHEET, _draw_slopes)
	land.metallic_specular = 0.0
	land.uv1_scale = Vector3(1.2, 1, 1)
	var rough := FastNoiseLite.new()
	rough.seed = 3
	rough.frequency = 0.09
	# Sharp ridges out of folded noise: woods at the foot, then rock, then snow where it can lie.
	var n := FastNoiseLite.new()
	n.seed = 21
	n.frequency = 0.0115
	n.fractal_type = FastNoiseLite.FRACTAL_RIDGED
	n.fractal_octaves = 5
	n.fractal_gain = 0.58
	n.domain_warp_enabled = true
	n.domain_warp_amplitude = 14.0
	n.domain_warp_frequency = 0.02
	var peaks := func(x: float, z: float) -> float:
		var rise := smoothstep(168.0, 226.0, -z)
		return -1.0 + rise * (13.5 + n.get_noise_2d(x, z) * 11.0 + sin(x * 0.03 + 0.7) * 2.6)
	var depths := PackedFloat32Array()
	for i in 40:
		depths.append(lerpf(250.0, 174.0, i / 39.0))
	_slopes(Shapes.terrain(_fan(300), depths, peaks, func(at: Vector3, up: Vector3) -> Color:
		var k := rough.get_noise_3dv(at)
		var snow := (at.y - 17.0) * 0.1 + (up.y - 0.66) * 1.2 + k * 0.6
		var scale := lerpf(0.1, clampf(0.6 + snow * 0.35, 0.24, 0.96), smoothstep(4.0, 8.0, at.y + k * 6.0))
		# Darker still on the side away from the moon, so that every ridge shows through the haze.
		return Color(Color.WHITE.darkened(0.28 * (1.0 - smoothstep(0.2, 0.65, up.dot(Vector3(0.88, 0.3, 0.36))))), scale)),
		land)

	# Wooded hills in front of them.
	var hills := func(x: float, z: float) -> float:
		var d := -z
		return -1.5 + smoothstep(98.0, 136.0, d) * (5.2 + rough.get_noise_1d(x * 0.32) * 4.2 + rough.get_noise_1d(x * 0.9 + 50.0) * 1.2) \
			- smoothstep(138.0, 150.0, d) * 3.0
	depths.clear()
	for i in 12:
		depths.append(lerpf(150.0, 98.0, i / 11.0))
	_slopes(Shapes.terrain(_fan(110), depths, hills, func(at: Vector3, _up: Vector3) -> Color:
		return Color(Color("a8b8a8").lerp(Color.WHITE, smoothstep(-0.1, 0.2, rough.get_noise_2d(at.x * 0.5, at.z * 0.5))), 0.01 + (150.0 + at.z) * 0.0034)),
		land)
	_plant_pines(hills)


## Adds a slope whose colours hold in their alpha where on the sheet of slopes they are.
func _slopes(arrays: Array, m: Material) -> void:
	var colors: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	for i in uvs.size():
		uvs[i].y = 1.0 - colors[i].a
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	_mesh(arrays, m).layers = OUTSIDE


func _plant_pines(hills: Callable) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var spots: Array[Transform3D] = []
	# Woods on the hills, thickest along the top, where they stand out against the haze.
	for i in 380:
		var d := rng.randf_range(126, 139) if i % 5 < 3 else rng.randf_range(104, 128)
		var x := d * (rng.randf_range(-0.9, 0.62))
		if sin(x * 0.11) + sin(x * 0.043 + 1.0) < -0.5:
			continue
		_plant(spots, Vector3(x, hills.call(x, -d) - 0.1, -d), rng.randf_range(1.7, 3.3), rng)
	# Small clumps down in the valley: [x, z, how many, how far apart]
	for clump in [[-44, -86, 13, 3.6], [-47, -66, 5, 1.8], [17, -92, 11, 3.4], [-4, -108, 14, 5.0], [-74, -92, 12, 4.0], [34, -84, 9, 3.0], [-24, -106, 12, 5.0]]:
		for i in int(clump[2]):
			var x: float = clump[0] + rng.randfn(0.0, clump[3])
			var z: float = clump[1] + rng.randfn(0.0, clump[3] * 0.4)
			_plant(spots, Vector3(x, _field(x, z) - 0.1, z), rng.randf_range(1.8, 3.4), rng)
	var tiers := []
	for t in [[0.27, 0.06, 0.52, Color(0.6, 0.6, 0.6)], [0.21, 0.32, 0.76, Color(0.8, 0.8, 0.8)], [0.14, 0.58, 1.0, Color.WHITE]]:
		tiers.append([Shapes.crisp(Shapes.lathe([[t[0], t[1]], [0.0, t[2]]], 6)), Transform3D.IDENTITY, t[3]])
	_scatter(Shapes.join(tiers), spots, Color("2f5a3a"), Color("4a7446"), rng)


func _plant(spots: Array[Transform3D], at: Vector3, h: float, rng: RandomNumberGenerator) -> void:
	var wide := h * rng.randf_range(0.8, 1.15)
	spots.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU) * Basis.from_scale(Vector3(wide, h, wide)), at))


## Many copies of one mesh, each its own shade between two colours.
func _scatter(mesh: Mesh, spots: Array[Transform3D], from: Color, to: Color, rng: RandomNumberGenerator) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh
	mm.instance_count = spots.size()
	for i in spots.size():
		mm.set_instance_transform(i, spots[i])
		mm.set_instance_color(i, from.lerp(to, rng.randf()))
	var all := MultiMeshInstance3D.new()
	all.multimesh = mm
	all.material_override = _painted()
	all.layers = OUTSIDE
	add_child(all)


## Landscape: coloured per vertex and lit only by the moon.
func _painted() -> StandardMaterial3D:
	var m := _mat(Color.WHITE, 1.0).duplicate() as StandardMaterial3D
	m.metallic_specular = 0.0
	return m


## Where the edge between two rows of fields runs: its distance at `x`.
func _field_edge(row: int, x: float) -> float:
	return FIELD_ROWS[row] + 2.4 * sin(x * 0.06 + row * 2.0) + x * 0.05


## A point in the patchwork: `i` counts fields across and `t` goes from the near to the far edge.
func _in_field(row: int, i: float, t: float) -> Vector2:
	var x := -8.0 + (i - 4.0) * 21.0 + row * 9.0 + t * 7.0 + 3.0 * sin(floorf(i) * 4.0 + row)
	return Vector2(x, -lerpf(_field_edge(row, x), _field_edge(row + 1, x), t))


func _on_ground(at: Vector2, up := 0.0) -> Vector3:
	return Vector3(at.x, _field(at.x, at.y) + up, at.y)


func _build_fields() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	# Every field has a hedge, a dry-stone wall or nothing on its near and left sides.
	var bushes: Array[Transform3D] = []
	var stone := _mat(Color.WHITE)
	var walls_from := _parts.size()
	for row in FIELD_ROWS.size() - 1:
		for i in 8:
			for side in 2:
				var kind := rng.randf()
				var line := PackedVector2Array()
				for k in 13:
					line.append(_in_field(row, i + k / 12.0 * 0.999, 0.0) if side else _in_field(row, i, k / 12.0))
				if row == 0 or kind > 0.68:
					continue
				if kind > 0.45:
					if Array(line).all(_is_free):
						_wall(line, stone, rng)
					continue
				for k in 12:
					var way := line[k + 1] - line[k]
					var steps := ceili(way.length() / 1.25)
					for s in steps:
						var at := line[k] + way * (s + rng.randf() * 0.5) / steps
						var tall := rng.randf_range(0.36, 0.52) * (1.5 if rng.randf() < 0.08 else 1.0)
						if absf(at.x / at.y - 0.15) < 0.68 and _is_free(at):
							var turn := -way.angle() + PI * (rng.randi() % 2) + rng.randf_range(-0.2, 0.2)
							bushes.append(Transform3D(Basis(Vector3.UP, turn) * Basis.from_scale(Vector3(rng.randf_range(0.85, 1.15), tall, 0.42)), _on_ground(at, tall * 0.6)))
	for i in range(walls_from, _parts.size()):
		_parts[i].layers = OUTSIDE
	# Broad trees: a few round crowns on a trunk.
	var trunk := _mat(Color("4a4238"))
	for tree in TREES:
		var foot := _on_ground(tree)
		var h := rng.randf_range(2.2, 3.1)
		_rod(foot, foot + Vector3(0, h * 0.6, 0), 0.12, trunk, null, 0.07).layers = OUTSIDE
		for k in 5:
			var a := k * TAU / 4.0 + rng.randf()
			var out := 0.0 if k == 4 else 0.27 * h
			var r := h * rng.randf_range(0.24, 0.31)
			bushes.append(Transform3D(Basis(Vector3.UP, a * 3.0) * Basis.from_scale(Vector3(r, r * 0.85, r)), foot + Vector3(cos(a) * out, h * (0.8 if k == 4 else rng.randf_range(0.52, 0.66)), sin(a) * out)))
	_scatter(_leaves(), bushes, Color("3c6a3c"), Color("5f8a48"), rng)

	# The ground. What grows there is drawn on a sheet that is laid out like the grid,
	# so the drawing is as sharp far away as it is nearby.
	var sheet := _drawn(FIELD_SHEET, _draw_fields)
	sheet.metallic_specular = 0.0
	sheet.uv1_scale = Vector3(1.0 / FIELD_LINES.y, 1, 1)
	sheet.uv1_offset = Vector3(-FIELD_LINES.x / FIELD_LINES.y, 0, 0)
	var depths := PackedFloat32Array()
	for j in 31:
		depths.append(1.0 / lerpf(1.0 / FIELD_FAR, 1.0 / FIELD_NEAR, pow(j / 30.0, 1.0 / 0.6)))
	var tint := FastNoiseLite.new()
	tint.seed = 3
	tint.frequency = 0.05
	_mesh(Shapes.terrain(_fan(90), depths, _field, func(at: Vector3, _up: Vector3) -> Color:
		return Color.WHITE.darkened(clampf(0.12 - tint.get_noise_2d(at.x, at.z * 1.6) * 0.45, 0.0, 0.4))), sheet).layers = OUTSIDE


## Whether nothing stands in the way of a hedge or wall here: the road, the pond or a telescope.
func _is_free(at: Vector2) -> bool:
	if ((at - POND - Vector2(0, 2)) / Vector2(11, 8)).length() < 1.0 or at.distance_to(DISH_AT) < 11.5:
		return false
	for i in 25:
		if at.distance_to(_road(i / 24.0)) < 1.7:
			return false
	return true


## A lump of leaves about 2 across: a ball with bumps, darker underneath.
func _leaves() -> ArrayMesh:
	var ball := SphereMesh.new()
	ball.radius = 1.0
	ball.height = 2.0
	ball.radial_segments = 8
	ball.rings = 3
	var arrays := ball.get_mesh_arrays()
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var shades := PackedColorArray()
	for i in verts.size():
		var v := verts[i]
		var bump := sin(v.x * 5.0 + v.y * 3.0) * sin(v.z * 6.0 + 1.0) + 0.6 * sin(v.y * 7.0 + v.x * 4.0 + v.z * 3.0)
		verts[i] = v * (1.0 + 0.13 * bump)
		normals[i] = (v + Vector3(sin(v.y * 9.0 + v.z * 5.0), 0.0, cos(v.x * 8.0)) * 0.3).normalized()
		shades.append(Color.WHITE.darkened(clampf(0.28 - v.y * 0.35 - bump * 0.14, 0.0, 0.7)))
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = shades
	return Shapes.join([[Shapes.crisp(arrays), Transform3D.IDENTITY, Color.WHITE]])


## A dry-stone wall: uneven, and patched together from stones of different greys.
func _wall(line: PackedVector2Array, m: Material, rng: RandomNumberGenerator) -> void:
	var rows: Array[PackedVector3Array] = []
	for k in line.size() * 3 - 2:
		var a := line[k / 3]
		var b := line[mini(k / 3 + 1, line.size() - 1)]
		var along := (line[-1] - line[0]).normalized()
		var side := Vector3(-along.y, 0, along.x)
		var spot := a.lerp(b, k % 3 / 3.0)
		var at := _on_ground(spot, -0.05)
		var top := at + Vector3(0, rng.randf_range(0.3, 0.42) if _is_free(spot) else -0.3, 0)
		rows.append(PackedVector3Array([at - side * 0.17, at.lerp(top, 0.55) - side * 0.14, top - side * 0.1,
			top + side * 0.1, at.lerp(top, 0.55) + side * 0.14, at + side * 0.17]))
	var arrays := Shapes.grid(rows)
	var tones := PackedColorArray()
	for i in (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 6:
		var c := Color("858a80").darkened(rng.randf_range(0.0, 0.4))
		tones.append_array(PackedColorArray([c, c, c, c, c, c]))
	arrays[Mesh.ARRAY_COLOR] = tones
	_mesh(arrays, m)


## A radio telescope with a dish of radius `r`. They all aim at the same spot in the sky.
## `fine` is for the big one near you: smoother, with a full frame, a railing and a lamp.
func _build_dish(at: Vector2, r: float, fine: bool) -> void:
	var white := _mat(Color("e6eaea"))
	var grey := _mat(Color("a9b2b6"))
	var dark := _mat(Color("6d787e"))
	var segs := 48 if fine else 24
	# Everything below is for a dish of radius 1.
	var tower := Node3D.new()
	add_child(tower)
	tower.position = _on_ground(at, -0.05)
	tower.rotation.y = 0.95
	tower.scale = Vector3.ONE * r
	_mesh(Shapes.lathe([[0.46, -0.1], [0.46, 0.05], [0.43, 0.07], [0.0, 0.07]], segs), dark, Vector3.ZERO, tower)
	_mesh(Shapes.lathe([[0.3, 0.07], [0.3, 0.1], [0.21, 0.22], [0.18, 0.58], [0.25, 0.62], [0.25, 0.67], [0.0, 0.67]], segs), white, Vector3.ZERO, tower)
	# Two arms carry the axle that the dish tips on.
	for x in [-0.2, 0.2]:
		_box(Vector3(0.05, 0.1, 0.34), Vector3(x, 0.71, 0), grey, tower, 0.01)
		for z in [-0.15, 0.15]:
			_rod(Vector3(x, 0.72, z), Vector3(x, 1.1, 0), 0.032, white, tower)
		var hub := _cylinder(0.075, 0.09, Vector3(x, 1.1, 0), grey, tower, -1.0, 16)
		hub.rotation.z = PI * 0.5
	var head := Node3D.new()
	tower.add_child(head)
	head.position = Vector3(0, 1.1, 0)
	head.rotation.x = deg_to_rad(50)
	var axle := _cylinder(0.04, 0.44, Vector3.ZERO, dark, head, -1.0, 10)
	axle.rotation.z = PI * 0.5
	_mesh(Shapes.lathe([[0.0, -0.06], [0.15, -0.06], [0.24, 0.1], [0.24, 0.16]], 20), grey, Vector3.ZERO, head)
	for x in [-0.09, 0.09]:
		_box(Vector3(0.05, 0.34, 0.07), Vector3(x, -0.2, -0.04), grey, head, 0.01)
	_box(Vector3(0.28, 0.13, 0.16), Vector3(0, -0.4, -0.04), dark, head, 0.02)

	# The bowl: panels in slightly different whites, with dark seams between the rings of them.
	var base := 0.16
	var curve := func(k: float) -> float: return base + k * k * 0.29
	var rings := [1.0, 0.8, 0.79, 0.58, 0.57, 0.34, 0.33, 0.12, 0.0]
	var bowl := Shapes.lathe(rings.map(func(k: float) -> Array: return [k, curve.call(k)]), segs)
	var tones := PackedColorArray()
	for k in rings.size() - 1:
		for i in segs:
			var c := Color("9aa3a6") if k % 2 else Color("f2f4f2").darkened(0.045 * ((i / 2 + k / 2) % 2) + 0.03 * ((i * 7 + k * 5) % 3) * 0.5)
			c = c.darkened(0.1 + 0.1 * cos(i * TAU / segs - 2.2))  # a little rounder than the moon alone makes it
			for v in 6:
				tones.append(c)
	bowl[Mesh.ARRAY_COLOR] = tones
	_mesh(bowl, _mat(Color.WHITE), Vector3.ZERO, head)
	_mesh(Shapes.lathe([[0.2, base - 0.01], [0.5, curve.call(0.5) - 0.03], [0.78, curve.call(0.78) - 0.03], [1.0, curve.call(1.0) - 0.03],
		[1.012, curve.call(1.0) - 0.025], [1.012, curve.call(1.0) + 0.004], [1.0, curve.call(1.0)]], segs), grey, Vector3.ZERO, head)
	# Behind it, a frame of ribs and rings.
	var ribs := 16 if fine else 8
	var spoke := func(i: int, k: float, y: float) -> Vector3:
		return Vector3(cos(i * TAU / ribs) * k, y, sin(i * TAU / ribs) * k)
	for i in ribs:
		var knee: Vector3 = spoke.call(i, 0.58, curve.call(0.58) - 0.19)
		_rod(spoke.call(i, 0.2, base - 0.12), knee, 0.011, white, head)
		_rod(knee, spoke.call(i, 0.95, curve.call(0.95) - 0.04), 0.011, white, head)
		if fine:
			_rod(knee, spoke.call(i, 0.58, curve.call(0.58) - 0.03), 0.009, white, head)
			_rod(knee, spoke.call(i + 1, 0.58, curve.call(0.58) - 0.19), 0.009, white, head)
	# Four legs hold the receiver where the bowl focuses.
	for i in 4:
		var a := (i + 0.5) * PI * 0.5
		_rod(Vector3(cos(a) * 0.6, curve.call(0.6), sin(a) * 0.6), Vector3(cos(a) * 0.06, 0.96, sin(a) * 0.06), 0.017, white, head)
	_cylinder(0.075, 0.12, Vector3(0, 0.98, 0), white, head, -1.0, 14)
	_mesh(Shapes.lathe([[0.0, 0.86], [0.05, 0.86], [0.1, 0.92]], 14), grey, Vector3.ZERO, head)
	_mesh(Shapes.lathe([[0.05, 0.16], [0.09, 0.2], [0.06, 0.36], [0.0, 0.36]], 14), grey, Vector3.ZERO, head)
	if fine:
		# The red lamp that warns aircraft, on top of the receiver. It blinks slowly.
		var red := _glow(RED)
		_ball(0.028, Vector3(0, 1.07, 0), red, head, 10)
		_leds.append({"mat": red, "rate": 1.6, "phase": 0.0})
		# A door and a small light window in the tower, and a railing round the platform.
		for d in [[0.07, 0.23, 0.13, 0.235], [0.05, 0.05, 0.47, 0.19]]:
			var side := Vector3(-0.42, 0, 0.9).normalized()
			_box(Vector3(d[0] * 1.3, d[1], 0.06), side * (d[3] - 0.005) + Vector3(0, d[2] + d[1] * 0.35, 0), dark, tower, 0.0).rotation.y = atan2(side.x, side.z)
		for i in 12:
			var p := Vector3(cos(i * TAU / 12) * 0.25, 0.67, sin(i * TAU / 12) * 0.25)
			var q := Vector3(cos((i + 1) * TAU / 12) * 0.25, 0.76, sin((i + 1) * TAU / 12) * 0.25)
			_rod(p, Vector3(p.x, 0.76, p.z), 0.006, white, tower)
			_rod(Vector3(p.x, 0.76, p.z), q, 0.006, white, tower)


## What stands around the big dish: the control building, a car, and a fence along the road.
func _build_yard() -> void:
	_build_hut()
	_build_car(Vector2(-27.3, -68.2), 0.62)
	var wood := _mat(Color("8b8574"))
	var last := Vector3.ZERO
	for i in 34:
		var k := i / 33.0
		var post := _on_ground(_road(k) + Vector2(-1.5, 0.4))
		_box(Vector3(0.09, 0.95, 0.09), post + Vector3(0, 0.3, 0), wood, null, 0.0)
		if i > 0:
			for y in [0.35, 0.62]:
				_rod(last + Vector3(0, y, 0), post + Vector3(0, y, 0), 0.022, wood)
		last = post


## The building the big dish is run from: painted boards on a course of blocks, under a
## pitched metal roof. The front faces you and the moon lights the gable on the right.
func _build_hut() -> void:
	var hut := Node3D.new()
	add_child(hut)
	hut.position = _on_ground(HUT_AT)
	hut.rotation.y = HUT_TURN
	var concrete := _mat(Color("8b8f89"))
	var trim := _mat(Color("d9dbd0"))
	var seam := _mat(Color("6f776f"))
	var metal := _mat(Color("a9b2b6"))
	var dark := _mat(Color("454f54"))
	var glow := _drawn(HUT_SHEET, _draw_hut_sheet, false)

	# Walls: blocks below and boards above, with a dark core that shows in the gaps. The top
	# board is in the shade of the roof.
	_box(Vector3(3.4, 0.8, 2.4), Vector3(0, -0.2, 0), concrete, hut, 0.02)
	_box(Vector3(3.14, 1.35, 2.14), Vector3(0, 0.875, 0), seam, hut, 0.0)
	for i in 9:
		var low := i < 2
		var tone := (Color("b3b6ab") if low else Color("dde1cf")).darkened(0.25 if i == 8 else [0.0, 0.06, 0.02, 0.09][i % 4])
		_box(Vector3(3.22 if low else 3.2, 0.128, 2.22 if low else 2.2), Vector3(0, 0.27 + i * 0.15, 0), _mat(tone), hut, 0.0)
	for x in [-1.6, 1.6]:
		for z in [-1.1, 1.1]:
			_box(Vector3(0.1, 1.35, 0.1), Vector3(x, 0.875, z), trim, hut, 0.0)
	for x in [-1.6, 1.6]:
		_gable(x, _mat(Color("d5dac8")), hut)
	for i in 3:
		_box(Vector3(0.02, 0.02, 1.62 - i * 0.54), Vector3(1.6, 1.7 + i * 0.15, 0), seam, hut, 0.0)
	_box(Vector3(0.05, 0.24, 0.3), Vector3(1.61, 1.79, 0), dark, hut, 0.0)
	for i in 3:
		_box(Vector3(0.05, 0.03, 0.28), Vector3(1.64, 1.72 + i * 0.07, 0), metal, hut, 0.0)

	# The roof: ribbed sheets, with boards under the edges, a gutter and a downpipe.
	for side in [1.0, -1.0]:
		var slope := Node3D.new()
		hut.add_child(slope)
		slope.position = Vector3(0, 1.82, side * 0.67)
		slope.rotation.x = side * 0.5133
		_box(Vector3(3.66, 0.05, 1.54), Vector3.ZERO, _mat(Color("55635f")), slope, 0.0)
		for i in 13:
			_box(Vector3(0.035, 0.035, 1.54), Vector3(-1.8 + i * 0.3, 0.04, 0), _mat(Color("6a7975")), slope, 0.0)
		for x in [-1.81, 1.81]:
			_box(Vector3(0.05, 0.13, 1.56), Vector3(x, -0.035, 0), trim, slope, 0.0)
	_box(Vector3(3.7, 0.05, 0.2), Vector3(0, 2.215, 0), _mat(Color("6a7975")), hut, 0.015)
	_box(Vector3(3.62, 0.1, 0.03), Vector3(0, 1.42, 1.3), trim, hut, 0.0)
	_rod(Vector3(-1.84, 1.44, 1.36), Vector3(1.84, 1.44, 1.36), 0.045, dark, hut)
	_mesh(Shapes.tube([Vector3(1.66, 1.42, 1.36), Vector3(1.66, 1.3, 1.3), Vector3(1.66, 1.2, 1.18), Vector3(1.66, 0.7, 1.18), Vector3(1.66, 0.16, 1.18), Vector3(1.7, 0.08, 1.28)], 0.032, 2, 5), dark, Vector3.ZERO, hut)

	# The lit window, and a dark one in the gable with the sky in it.
	_window(Vector2(1.16, 0.62), Vector3(-0.72, 0.98, 1.11), 0.0, Rect2(2, 2, 252, 140), 3, glow, hut)
	_window(Vector2(0.62, 0.52), Vector3(1.61, 1.03, -0.1), PI * 0.5, Rect2(30, 152, 84, 80), 2, glow, hut)

	# The door, up two steps, with a lamp over it.
	_box(Vector3(0.62, 1.12, 0.1), Vector3(0.75, 0.76, 1.11), trim, hut, 0.0)
	_box(Vector3(0.5, 1.02, 0.1), Vector3(0.75, 0.73, 1.16), _mat(Color("4a6a72")), hut, 0.0)
	_box(Vector3(0.36, 0.3, 0.05), Vector3(0.75, 0.42, 1.235), _mat(Color("5a7c84")), hut, 0.0)
	_pane(Vector2(0.24, 0.34), Vector3(0.75, 0.97, 1.265), Rect2(130, 152, 48, 66), glow, hut)
	_box(Vector3(0.09, 0.03, 0.04), Vector3(0.93, 0.7, 1.26), metal, hut, 0.0)
	_box(Vector3(0.9, 0.6, 0.55), Vector3(0.75, -0.1, 1.4), concrete, hut, 0.015)
	_box(Vector3(0.9, 0.5, 0.3), Vector3(0.75, -0.15, 1.8), _mat(Color("7d827c")), hut, 0.015)
	_box(Vector3(0.7, 0.012, 0.3), Vector3(0.75, 0.205, 1.42), dark, hut, 0.0)
	for z in [1.2, 1.64, 1.92]:
		_rod(Vector3(1.17, 0.0, z), Vector3(1.17, 0.68 if z < 1.7 else 0.55, z), 0.017, metal, hut)
	_rod(Vector3(1.17, 0.68, 1.16), Vector3(1.17, 0.68, 1.64), 0.02, metal, hut)
	_rod(Vector3(1.17, 0.68, 1.64), Vector3(1.17, 0.54, 1.95), 0.02, metal, hut)
	_box(Vector3(0.26, 0.05, 0.22), Vector3(0.75, 1.4, 1.2), dark, hut, 0.0)
	_pane(Vector2(0.18, 0.07), Vector3(0.75, 1.345, 1.26), Rect2(192, 152, 40, 20), glow, hut)

	# By the gable: a cooling unit for the receivers, and the electricity cabinet.
	_box(Vector3(0.34, 0.5, 0.62), Vector3(1.86, 0.4, -0.62), _mat(Color("c3c8c4")), hut, 0.02)
	_mesh(Shapes.lathe([[0.2, 0.0], [0.2, 0.09], [0.16, 0.09], [0.16, 0.05], [0.05, 0.05], [0.05, 0.1], [0.0, 0.1]], 16), dark, Vector3(1.86, 0.4, -0.32), hut).rotation.x = PI * 0.5
	for y in [0.24, 0.32, 0.4, 0.48, 0.56]:
		_box(Vector3(0.05, 0.025, 0.5), Vector3(2.05, y, -0.62), dark, hut, 0.0)
	_box(Vector3(0.36, 0.5, 0.5), Vector3(1.86, -0.05, 0.66), concrete, hut, 0.0)
	_box(Vector3(0.28, 0.62, 0.42), Vector3(1.86, 0.5, 0.66), _mat(Color("7f8f7d")), hut, 0.015)
	_box(Vector3(0.33, 0.03, 0.47), Vector3(1.86, 0.825, 0.66), _mat(Color("93a390")), hut, 0.0)
	_box(Vector3(0.12, 0.1, 0.05), Vector3(1.86, 0.63, 0.9), _mat(Color("d2b13c")), hut, 0.0)
	_box(Vector3(0.05, 0.54, 0.02), Vector3(2.02, 0.5, 0.66), dark, hut, 0.0)
	_rod(Vector3(1.74, 0.8, 0.83), Vector3(1.74, 1.4, 0.83), 0.02, dark, hut)

	# On the roof: a vent, and a mast with a wind gauge and a whip aerial.
	_cylinder(0.09, 0.4, Vector3(-0.95, 2.3, -0.12), metal, hut, -1.0, 12)
	_mesh(Shapes.lathe([[0.17, 0.0], [0.17, 0.03], [0.0, 0.12]], 12), dark, Vector3(-0.95, 2.5, -0.12), hut)
	_rod(Vector3(1.35, 1.9, -0.3), Vector3(1.35, 3.3, -0.3), 0.024, metal, hut)
	_rod(Vector3(1.35, 3.3, -0.3), Vector3(1.35, 4.0, -0.3), 0.012, metal, hut, 0.006)
	_rod(Vector3(1.12, 3.1, -0.3), Vector3(1.58, 3.1, -0.3), 0.014, metal, hut)
	for x in [1.12, 1.58]:
		_ball(0.05, Vector3(x, 3.16, -0.3), dark, hut, 6)
	_rod(Vector3(1.35, 2.75, -0.3), Vector3(0.7, 2.2, -0.05), 0.007, metal, hut)

	# A cable tray on short legs, round to the front of the tower.
	var route: Array[Vector2] = [HUT_AT + Vector2(-1.5, -0.5), Vector2(-26.7, -70.3), Vector2(-27.8, -71.2), Vector2(-28.4, -72.6), Vector2(-28.8, -74.2)]
	for i in route.size():
		var at := _on_ground(route[i], 0.62)
		_box(Vector3(0.08, 0.9, 0.08), at - Vector3(0, 0.45, 0), metal, null, 0.0)
		if i > 0:
			var last := _on_ground(route[i - 1], 0.62)
			_rod(last, at, 0.075, metal)
			_rod(last + Vector3(0, 0.09, 0), at + Vector3(0, 0.09, 0), 0.05, dark)


## The triangle of wall under the end of the roof.
func _gable(x: float, m: Material, parent: Node3D) -> void:
	var side := signf(x)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(x, 1.55, 1.1 * side), Vector3(x, 2.17, 0), Vector3(x, 1.55, -1.1 * side)])
	arrays[Mesh.ARRAY_NORMAL] = PackedVector3Array([Vector3(side, 0, 0), Vector3(side, 0, 0), Vector3(side, 0, 0)])
	_mesh(arrays, m, Vector3.ZERO, parent)


## An upright picture: the part of the hut's sheet inside `cut` (pixels).
func _pane(dims: Vector2, at: Vector3, cut: Rect2, m: Material, parent: Node3D) -> void:
	var pane := _quad(dims, at, m, parent)
	var uvs: PackedVector2Array = pane.arrays[Mesh.ARRAY_TEX_UV]
	for i in uvs.size():
		uvs[i] = (cut.position + uvs[i] * cut.size) / Vector2(HUT_SHEET)
	pane.arrays[Mesh.ARRAY_TEX_UV] = uvs


## Seen from some 70 m away, things closer together than about 5 cm would flicker. So the
## glass, frames and doors of the hut stand well clear of the walls.
func _window(dims: Vector2, at: Vector3, turn: float, cut: Rect2, lights: int, m: Material, parent: Node3D) -> void:
	var frame := Node3D.new()
	parent.add_child(frame)
	frame.position = at
	frame.rotation.y = turn
	var trim := _mat(Color("d9dbd0"))
	_pane(dims, Vector3(0, 0, 0.06), cut, m, frame)
	for y in [-0.5, 0.5]:
		_box(Vector3(dims.x + 0.14, 0.06, 0.14), Vector3(0, y * (dims.y + 0.06), 0.06), trim, frame, 0.0)
	for i in lights + 1:
		var edge := i == 0 or i == lights
		_box(Vector3(0.06 if edge else 0.035, dims.y, 0.14 if edge else 0.1), Vector3((float(i) / lights - 0.5) * (dims.x + (0.06 if edge else 0.0)), 0, 0.06), trim, frame, 0.0)
	_box(Vector3(dims.x + 0.22, 0.035, 0.2), Vector3(0, -dims.y * 0.5 - 0.07, 0.08), trim, frame, 0.0)


## What is seen in the hut's windows: the lit control room, the night sky in the dark glass,
## a frosted pane, and the lamp.
func _draw_hut_sheet(c: Control) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color("f2b566"))
	for i in 14:
		c.draw_rect(Rect2(0, 134 - i * 10, 256, 10), Color("d99a50").lerp(Color("ffd48c"), i / 13.0))
	c.draw_rect(Rect2(84, 26, 90, 5), Color("fff3cf"))
	# Racks with little lamps, someone's chart on the wall, and a desk with a screen and a lamp.
	for x in [8, 48]:
		c.draw_rect(Rect2(x, 40, 36, 104), Color("6b4a2c"))
		for i in 6:
			c.draw_rect(Rect2(x + 4, 46 + i * 15, 28, 11), Color("86603a"))
			c.draw_rect(Rect2(x + 7 + i * 7 % 18, 50 + i * 15, 4, 3), Color("ffe9a8"))
	c.draw_rect(Rect2(112, 46, 38, 30), Color("fbe3b4"))
	c.draw_polyline(PackedVector2Array([Vector2(116, 68), Vector2(126, 66), Vector2(131, 52), Vector2(136, 67), Vector2(146, 66)]), Color("8a5c34"), 2.0)
	c.draw_rect(Rect2(100, 112, 156, 32), Color("7a5532"))
	c.draw_rect(Rect2(116, 84, 38, 29), Color("5b4028"))
	c.draw_rect(Rect2(120, 88, 30, 20), Color("a9c79a"))
	c.draw_line(Vector2(206, 112), Vector2(214, 82), Color("5b4028"), 4.0)
	c.draw_line(Vector2(214, 82), Vector2(196, 74), Color("5b4028"), 4.0)
	c.draw_colored_polygon(PackedVector2Array([Vector2(200, 66), Vector2(182, 84), Vector2(206, 88)]), Color("5b4028"))
	c.draw_colored_polygon(PackedVector2Array([Vector2(184, 85), Vector2(204, 88), Vector2(214, 112), Vector2(170, 112)]), Color(1, 0.95, 0.78, 0.5))
	# The blind, pulled down a third.
	for i in 5:
		c.draw_rect(Rect2(0, i * 6, 256, 4), Color("c98f4c"))
	# Dark glass: the sky, hills, and a smear of moon.
	for i in 11:
		c.draw_rect(Rect2(0, 146 + i * 10, 120, 10), Color("4d6b80").lerp(Color("1c2f3d"), i / 10.0))
	c.draw_colored_polygon(PackedVector2Array([Vector2(0, 256), Vector2(0, 222), Vector2(34, 208), Vector2(66, 220), Vector2(94, 204), Vector2(120, 214), Vector2(120, 256)]), Color("172630"))
	for i in 4:
		c.draw_circle(Vector2(84, 176), 15 - i * 3, Color(0.8, 0.88, 0.92, 0.22), true, -1.0, true)
	c.draw_colored_polygon(PackedVector2Array([Vector2(14, 256), Vector2(40, 146), Vector2(54, 146), Vector2(28, 256)]), Color(0.7, 0.8, 0.88, 0.14))
	c.draw_rect(Rect2(124, 146, 60, 80), Color("d9a05a"))
	c.draw_rect(Rect2(124, 186, 60, 40), Color("b98346"))
	c.draw_rect(Rect2(186, 146, 52, 32), Color("ffdf9e"))


## Somebody's estate car. `turn` 0 has its nose towards you.
func _build_car(at: Vector2, turn: float) -> void:
	var car := Node3D.new()
	add_child(car)
	car.position = _on_ground(at)
	car.rotation.y = turn
	var paint := _mat(Color("8a4d45"))
	var glass := _mat(Color("3a4c5a"))
	var black := _mat(Color("2a2d2f"))
	# [width, height, corner, z, y of the middle]
	_mesh(Shapes.loft([[0.6, 0.13, 0.04, 0.92, 0.2], [0.68, 0.2, 0.05, 0.86, 0.225], [0.7, 0.25, 0.05, 0.4, 0.245], [0.7, 0.27, 0.05, -0.84, 0.255], [0.64, 0.2, 0.05, -0.9, 0.24]]), paint, Vector3.ZERO, car)
	_mesh(Shapes.loft([[0.62, 0.02, 0.009, 0.42, 0.37], [0.56, 0.2, 0.05, 0.12, 0.46], [0.56, 0.21, 0.05, -0.74, 0.465], [0.6, 0.02, 0.009, -0.87, 0.38]]), glass, Vector3.ZERO, car)
	_box(Vector3(0.5, 0.025, 0.88), Vector3(0, 0.572, -0.32), paint, car, 0.01)
	for x in [-1.0, 1.0]:
		for z in [0.1, -0.2, -0.5, -0.78]:
			_rod(Vector3(x * 0.335, 0.37, z + (0.2 if z > 0.0 else 0.0)), Vector3(x * 0.265, 0.565, z), 0.015, paint, car)
		_rod(Vector3(x * 0.21, 0.61, 0.0), Vector3(x * 0.21, 0.61, -0.68), 0.01, black, car)
		_box(Vector3(0.05, 0.04, 0.05), Vector3(x * 0.38, 0.4, 0.26), black, car, 0.0)
		_box(Vector3(0.012, 0.025, 1.5), Vector3(x * 0.352, 0.22, 0.0), black, car, 0.0)
		for z in [0.56, -0.56]:
			for part in [[0.13, 0.1, 0.0, black], [0.075, 0.104, 0.0, _mat(Color("a9b2b6"))]]:
				var wheel := _cylinder(part[0], part[1], Vector3(x * 0.305, 0.13, z), part[3], car, -1.0, 14)
				wheel.rotation.z = PI * 0.5
		_box(Vector3(0.14, 0.07, 0.08), Vector3(x * 0.22, 0.24, 0.91), _mat(Color("dfe5e2")), car, 0.0)
		_box(Vector3(0.08, 0.13, 0.02), Vector3(x * 0.27, 0.27, -0.9), _mat(Color("8f2f28")), car, 0.0)
	_box(Vector3(0.26, 0.06, 0.08), Vector3(0, 0.24, 0.92), black, car, 0.0)
	_box(Vector3(0.7, 0.05, 0.05), Vector3(0, 0.155, 0.92), black, car, 0.01)
	_box(Vector3(0.7, 0.05, 0.05), Vector3(0, 0.155, -0.91), black, car, 0.01)
	_box(Vector3(0.2, 0.045, 0.05), Vector3(0, 0.155, 0.98), _mat(Color("dcdac8")), car, 0.0)


## The gravel road, from below the window to the dish: k runs from 0 to 1.
func _road(k: float) -> Vector2:
	return Vector2(6, -24).bezier_interpolate(Vector2(2, -44), Vector2(-34, -44), DISH_AT + Vector2(2, 5), k)


## Where a place on the ground is on the sheet of fields, in pixels.
func _on_sheet(at: Vector2) -> Vector2:
	var k := (1.0 / maxf(-at.y, 1.0) - 1.0 / FIELD_FAR) / (1.0 / FIELD_NEAR - 1.0 / FIELD_FAR)
	return Vector2((at.x / -at.y - FIELD_LINES.x) / FIELD_LINES.y, pow(clampf(k, 0.0, 1.0), 0.6)) * Vector2(FIELD_SHEET)


## An outline on the ground, given as [right, towards you] from the middle of the hut.
func _by_hut(corners: Array) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for p in corners:
		pts.append(HUT_AT + Vector2(p[0], p[1]).rotated(-HUT_TURN))
	return pts


func _patch(c: Control, outline: PackedVector2Array, color: Color) -> void:
	var pts := PackedVector2Array()
	for p in outline:
		pts.append(_on_sheet(p))
	if not Geometry2D.triangulate_polygon(pts).is_empty():
		c.draw_colored_polygon(pts, color)


func _oval(at: Vector2, size: Vector2, turn := 0.0) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 20:
		pts.append(at + (Vector2.from_angle(i * TAU / 20.0) * size).rotated(turn))
	return pts


## Meadows, crops, mown strips, the road, a pond, and the shadows of what stands there.
func _draw_fields(c: Control) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 31
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color("4f8540"))
	var tones := [Color("4c8a3c"), Color("639447"), Color("3d7539"), Color("83a24c"), Color("55883f"), Color("9aa25a"), Color("457f41")]
	for row in FIELD_ROWS.size() - 1:
		for i in 8:
			var tone: Color = tones[(i * 3 + row * 5) % tones.size()]
			var lanes := 18
			var mown := rng.randf() < 0.6
			for lane in lanes:
				var strip := PackedVector2Array()
				for k in 7:
					strip.append(_in_field(row, i + lane / float(lanes) * 0.999, k / 6.0))
				for k in 7:
					strip.append(_in_field(row, i + (lane + 1) / float(lanes) * 0.999, 1.0 - k / 6.0))
				_patch(c, strip, tone.darkened(0.13 if mown and lane % 2 else rng.randf() * 0.03))
	# Tufts and bare patches.
	for i in 1600:
		var at := Vector2(rng.randf(), pow(rng.randf(), 1.3)) * c.size
		var w := rng.randf_range(3, 16) * (0.4 + at.y / c.size.y)
		c.draw_line(at, at + Vector2(w, 0), Color(0.12, 0.25, 0.1, 0.16) if i % 3 else Color(0.8, 0.85, 0.5, 0.13), rng.randf_range(1, 2.5))
	# The road, with grass between the wheel tracks.
	for lane in [[1.5, Color("6f8250")], [1.15, Color("a8a48e")], [0.3, Color("7f8a62")]]:
		var left := PackedVector2Array()
		var right := PackedVector2Array()
		for i in 41:
			var p := _road(i / 40.0)
			var side: Vector2 = (_road(i / 40.0 + 0.01) - p).orthogonal().normalized() * lane[0] * 0.5
			left.append(p - side)
			right.append(p + side)
		right.reverse()
		_patch(c, left + right, lane[1])
	_patch(c, _oval(DISH_AT + Vector2(2.5, 0.8), Vector2(6.5, 4.0)), Color("a19e88"))
	# The pond, catching the moon.
	_patch(c, _oval(POND, Vector2(9.5, 4.6), 0.1), Color("5f7a4a"))
	_patch(c, _oval(POND, Vector2(9, 4.2), 0.1), Color("41647c"))
	_patch(c, _oval(POND + Vector2(-0.5, -0.8), Vector2(7, 2.6), 0.1), Color("6f9ab0"))
	for i in 9:
		_patch(c, _oval(POND + Vector2(-0.8 + rng.randfn(0.0, 0.35), -3.2 + i * 0.75), Vector2(1.5 - absf(i - 4) * 0.2, 0.16)), Color("ffffff"))
	# Shadows fall to the left, away from the moon.
	for tree in TREES:
		_patch(c, _oval(tree + Vector2(-1.9, -0.7), Vector2(2.8, 0.9), 0.38), Color(0.05, 0.14, 0.1, 0.5))
	_patch(c, _oval(DISH_AT + Vector2(-7, -2.6), Vector2(7.5, 2.8), 0.38), Color(0.05, 0.14, 0.1, 0.45))
	# The building: gravel in front, its shadow, and warm light from the window.
	_patch(c, _oval(HUT_AT + Vector2(-0.8, 1.6), Vector2(4.6, 2.5)), Color("9a9782"))
	_patch(c, _oval(Vector2(-27.4, -68.2), Vector2(2.2, 2.0)), Color("9a9782"))
	_patch(c, _oval(HUT_AT + Vector2(-2.0, -1.0), Vector2(3.4, 1.4), 0.38), Color(0.05, 0.14, 0.1, 0.5))
	for i in 3:
		_patch(c, _by_hut([[-1.8 - i * 0.08, -1.3], [1.8 + i * 0.35, -1.3], [1.8 + i * 0.35, 1.25 + i * 0.12], [-1.8 - i * 0.08, 1.25 + i * 0.12]]), Color(0.05, 0.1, 0.1, 0.28))
	for i in 5:
		var k := i / 4.0
		_patch(c, _by_hut([[-1.35, 1.1], [-0.1, 1.1], [0.35 - k * 0.4, 3.9 - k * 1.5], [-1.8 + k * 0.4, 3.9 - k * 1.5]]), Color(1.0, 0.66, 0.3, 0.2))
	_patch(c, _oval(Vector2(-27.45, -68.3), Vector2(1.15, 0.85), 0.5), Color(0.04, 0.08, 0.08, 0.55))


## Woods at the bottom, then rock with gullies and ledges, then snow that reaches down between
## ribs of bare rock. It repeats from side to side.
func _draw_slopes(c: Control) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 17
	var size := c.size
	c.draw_rect(Rect2(Vector2.ZERO, size), Color("51606a"))
	c.draw_rect(Rect2(0, size.y * 0.8, size.x, size.y * 0.2), Color("2b4e35"))
	# Marks across the slope: [how many, highest and lowest start, longest, widest, colour]
	for mark in [[700, 0.36, 0.8, 0.09, 16, Color(0.16, 0.21, 0.26, 0.3)], [700, 0.3, 0.76, 0.07, 13, Color(0.62, 0.69, 0.73, 0.28)],
			[420, 0.72, 0.8, -0.06, 14, Color("2b4e35")], [260, 0.85, 1.0, -0.05, 10, Color("345a3b")], [260, 0.85, 1.0, -0.05, 9, Color("234430")]]:
		for i in int(mark[0]):
			_streak(c, Vector2(rng.randf(), rng.randf_range(mark[1], mark[2])) * size, mark[3] * size.y * rng.randf_range(0.3, 1.0),
				mark[4] * rng.randf_range(0.3, 1.0), rng.randf_range(-26, 26), mark[5])
	# The snow thins out downwards: patches of old snow first, then the whole cover.
	var snow := Color("eef4f8")
	c.draw_rect(Rect2(0, 0, size.x, size.y * 0.36), snow)
	for i in 900:
		var down := pow(rng.randf(), 2.0)
		_streak(c, Vector2(rng.randf() * size.x, size.y * (0.355 + down * 0.16)), size.y * rng.randf_range(0.02, 0.07), rng.randf_range(4, 22) * (1.0 - down * 0.6),
			rng.randf_range(-24, 24), Color(snow, 1.0 - down * 0.45))
	# Bare rock and blue hollows in it, fewer towards the top.
	for i in 620:
		var top := 0.4 - 0.34 * pow(rng.randf(), 1.7)
		var rock := Color("7c8b95").lerp(Color("b4c2cd"), rng.randf() * 0.6 + (0.4 - top))
		_streak(c, Vector2(rng.randf() * size.x, size.y * top), size.y * rng.randf_range(-0.07, 0.05), rng.randf_range(3, 16), rng.randf_range(-26, 26), rock)


## A long thin wedge from `at`, `length` pixels down (or up, if negative) to a point.
func _streak(c: Control, at: Vector2, length: float, width: float, lean: float, color: Color) -> void:
	for x in [at.x, at.x - c.size.x]:
		if x > -50.0:
			var from := Vector2(x, at.y)
			c.draw_primitive(PackedVector2Array([from - Vector2(width * 0.5, 0), from + Vector2(width * 0.5, 0), from + Vector2(lean, length)]),
				PackedColorArray([color, color, color]), PackedVector2Array())


# --- the desk and what is on it ---

func _build_desk() -> void:
	# 1.1 m deep: a tube monitor needs that much to stand at a comfortable distance.
	var top := _grained(Color("9a6a42"), "wood", 1.0)
	top.roughness = 0.45
	top.uv1_scale = Vector3(0.7, 9.0, 9.0)
	var metal := _mat(Color("605d52"), 0.5)
	_box(Vector3(2.3, 0.04, 1.1), Vector3(0, 0.72, -0.125), top)
	_box(Vector3(2.3, 0.045, 0.014), Vector3(0, 0.72, 0.43), _mat(Color("38281c"), 0.6))
	for x in [-1.1, 1.1]:
		_box(Vector3(0.05, 0.7, 1.0), Vector3(x, 0.35, -0.125), metal)
	_box(Vector3(2.15, 0.35, 0.02), Vector3(0, 0.52, -0.55), metal)
	_box(Vector3(0.42, 0.66, 0.95), Vector3(0.86, 0.36, -0.125), metal)
	for i in 3:
		_box(Vector3(0.39, 0.2, 0.025), Vector3(0.86, 0.14 + i * 0.215, 0.355), _mat(Color("b6ab8c"), 0.5))
		_box(Vector3(0.13, 0.012, 0.022), Vector3(0.86, 0.2 + i * 0.215, 0.376), _mat(Color("a4a6a6"), 0.25))
	_cylinder(0.011, 0.01, Vector3(0.99, 0.62, 0.37), _mat(Color("a4a6a6"), 0.25)).rotation.x = PI * 0.5
	# Under it: a bin with crumpled paper, a power strip, and cables.
	_mesh(Shapes.lathe([[0.1, 0.0], [0.135, 0.28], [0.13, 0.28], [0.095, 0.02]]), _mat(Color("3a4148"), 0.6), Vector3(-0.82, 0, 0.1))
	for i in 5:
		_crumple(Vector3(-0.82 + _rng.randf_range(-0.05, 0.05), 0.24 + i * 0.015, 0.1 + _rng.randf_range(-0.05, 0.05)), 0.04)
	_crumple(Vector3(-0.58, 0.035, 0.34), 0.035)
	_box(Vector3(0.36, 0.04, 0.06), Vector3(0.25, 0.02, -0.45), _mat(BEIGE))
	for i in 5:
		var x := 0.12 + i * 0.065
		_mesh(Shapes.tube([Vector3(x, 0.05, -0.45), Vector3(x + 0.02, 0.25, -0.5), Vector3(x * 0.6 - 0.1, 0.12 + i * 0.04, -0.42),
			Vector3(x * 1.5 - 0.1, 0.72, -0.6)], 0.006), _mat(BLACK, 0.6))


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
	# A cactus on the window sill.
	_mesh(Shapes.lathe([[0.03, 0.0], [0.042, 0.06], [0.046, 0.06], [0.046, 0.07], [0.036, 0.068]]), _mat(Color("a65a3a")), Vector3(0.62, 1.38, -0.66))
	_mesh(Shapes.lathe([[0.024, 0.06], [0.034, 0.09], [0.034, 0.14], [0.022, 0.175], [0.0, 0.185]], 10), _mat(Color("4e7a4a")), Vector3(0.62, 1.38, -0.66))


func _build_chair() -> void:
	chair = Node3D.new()
	add_child(chair)
	_moving.append(chair)
	chair.position = Vector3(0, 0, 0.98)
	var cloth := _mat(Color("6b3a4a"), 0.95)
	var black := _mat(BLACK, 0.5)
	var seat := _mesh(Shapes.loft([[0.42, 0.40, 0.09, 0.045], [0.47, 0.45, 0.10, 0.03], [0.49, 0.47, 0.10, 0.0], [0.47, 0.45, 0.10, -0.035]]), cloth, Vector3(0, 0.48, 0), chair)
	seat.rotation.x = -PI * 0.5
	_mesh(Shapes.loft([[0.36, 0.36, 0.09, 0.04], [0.42, 0.42, 0.10, 0.028], [0.44, 0.44, 0.10, 0.0], [0.42, 0.42, 0.10, -0.02]]), cloth, Vector3(0, 0.83, 0.25), chair).rotation.x = 0.12
	_mesh(Shapes.loft([[0.40, 0.40, 0.10, 0.0], [0.38, 0.38, 0.10, -0.02]]), black, Vector3(0, 0.83, 0.275), chair).rotation.x = 0.12
	_mesh(Shapes.tube([Vector3(0, 0.42, 0.05), Vector3(0, 0.43, 0.25), Vector3(0, 0.55, 0.32), Vector3(0, 0.8, 0.3)], 0.022, 6, 8), black, Vector3.ZERO, chair)
	for x in [-1.0, 1.0]:
		_mesh(Shapes.tube([Vector3(x * 0.2, 0.43, 0.05), Vector3(x * 0.29, 0.46, 0.05), Vector3(x * 0.3, 0.64, 0.06)], 0.013, 6, 8), black, Vector3.ZERO, chair)
		_box(Vector3(0.055, 0.03, 0.25), Vector3(x * 0.3, 0.66, 0.03), black, chair, 0.012)
	_cylinder(0.026, 0.3, Vector3(0, 0.28, 0), _mat(Color("a4a6a6"), 0.25), chair)
	_cylinder(0.04, 0.12, Vector3(0, 0.15, 0), black, chair)
	for i in 5:
		var a := i * TAU / 5.0
		var foot := Vector3(cos(a) * 0.29, 0.075, sin(a) * 0.29)
		_rod(Vector3(0, 0.12, 0), foot, 0.022, black, chair, 0.014)
		var wheel := _cylinder(0.028, 0.035, Vector3(foot.x, 0.028, foot.z), black, chair)
		wheel.rotation = Vector3(0, a, PI * 0.5)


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
	# Filing cabinet with a dot-matrix printer on it, paper spilling out.
	var cab := Node3D.new()
	add_child(cab)
	cab.position = Vector3(-1.85, 0, -0.38)
	cab.rotation.y = deg_to_rad(18)
	var olive := _mat(Color("7f8066"), 0.5)
	_box(Vector3(0.58, 1.12, 0.58), Vector3(0, 0.58, -0.01), olive, cab)
	for i in 4:
		var y := 0.17 + i * 0.27
		_box(Vector3(0.54, 0.255, 0.025), Vector3(0, y, 0.285), _mat(Color("8d8e73"), 0.5), cab)
		_mesh(Shapes.tube([Vector3(-0.06, y + 0.05, 0.295), Vector3(-0.055, y + 0.05, 0.322), Vector3(0.055, y + 0.05, 0.322), Vector3(0.06, y + 0.05, 0.295)], 0.006, 4), _mat(Color("b4b8ba"), 0.25), Vector3.ZERO, cab)
		_box(Vector3(0.09, 0.035, 0.004), Vector3(0, y + 0.092, 0.298), _mat(PAPER), cab)
		_text(["1978-83", "1984-88", "1989-92", "1993-"][i], Vector3(0, y + 0.092, 0.3008), 0.017, Color("35322a"), cab)
	_cylinder(0.01, 0.008, Vector3(0.23, 1.07, 0.3), _mat(Color("b4b8ba"), 0.25), cab).rotation.x = PI * 0.5
	var pr := Node3D.new()
	cab.add_child(pr)
	pr.position = Vector3(0, 1.145, 0)
	_mesh(Shapes.loft([[0.48, 0.10, 0.012, 0.17], [0.5, 0.12, 0.016, 0.16], [0.5, 0.12, 0.016, -0.16], [0.48, 0.10, 0.016, -0.17]]), _mat(BEIGE, 0.55), Vector3(0, 0.065, 0), pr)
	_box(Vector3(0.42, 0.012, 0.09), Vector3(0, 0.127, -0.03), _mat(Color("3a3b3a"), 0.3), pr)
	_box(Vector3(0.42, 0.03, 0.03), Vector3(0, 0.14, 0.05), _mat(BEIGE_DARK, 0.5), pr)
	_cylinder(0.02, 0.03, Vector3(0.262, 0.09, -0.03), _mat(BLACK), pr).rotation.z = PI * 0.5
	for i in 3:
		_box(Vector3(0.024, 0.006, 0.014), Vector3(0.12 + i * 0.035, 0.128, 0.13), _mat(BEIGE_DARK), pr)
		_led(Vector3(0.12 + i * 0.035, 0.128, 0.112), GREEN if i < 2 else AMBER, 0.0 if i else 3.0, pr)
	var feed := _mat(PAPER)
	var last := Vector3(0, 0.13, -0.02)
	for p in [Vector3(0, 0.2, -0.03), Vector3(0, 0.255, -0.07), Vector3(0, 0.265, -0.13), Vector3(0, 0.22, -0.2), Vector3(0, 0.1, -0.23)]:
		var strip := _box(Vector3(0.33, 0.002, last.distance_to(p) * 1.08), (last + p) * 0.5, feed, pr, 0.0)
		strip.basis = Basis.looking_at(p - last, Vector3(0, 0.2, 1))
		last = p

	# A shelf above it: binders, a radio, a globe.
	_box(Vector3(0.95, 0.03, 0.26), Vector3(-2.0, 1.72, -0.61), _grained(Color("7a5233"), "wood", 3.0))
	for x in [-2.35, -1.65]:
		_box(Vector3(0.02, 0.12, 0.2), Vector3(x, 1.65, -0.64), _mat(Color("605d52")))
	var spines := [Color("8c2f2a"), Color("2c4a66"), Color("d0c9b0"), Color("2f5a45"), Color("2c4a66"), Color("b98a2e"), Color("8c2f2a"), Color("23262b")]
	for i in spines.size():
		var x := -2.42 + i * 0.066
		var lean := -0.16 if i == 7 else 0.0
		var b := Node3D.new()
		add_child(b)
		b.position = Vector3(x + (0.025 if i == 7 else 0.0), 1.735, -0.6)
		b.rotation.z = -lean
		_box(Vector3(0.06, 0.29, 0.22), Vector3(0, 0.145, 0), _mat(spines[i], 0.5), b)
		_box(Vector3(0.042, 0.1, 0.002), Vector3(0, 0.19, 0.1105), _mat(PAPER), b)
		_mesh(Shapes.lathe([[0.012, 0.0], [0.012, 0.002], [0.008, 0.002]], 14), _mat(Color("b4b8ba"), 0.2), Vector3(0, 0.06, 0.11), b).rotation.x = PI * 0.5
		_text(["SKY", "CAL", "RFI", "LOG", "HI", "OPS", "SKY", "MISC"][i], Vector3(0, 0.19, 0.1125), 0.018, Color("35322a"), b)
	_mesh(Shapes.lathe([[0.05, 0.0], [0.045, 0.012], [0.01, 0.02], [0.008, 0.05]]), _mat(Color("5a3d26"), 0.4), Vector3(-1.68, 1.735, -0.6))
	_ball(0.075, Vector3(-1.68, 1.86, -0.6), _grained(Color("6f8fa0"), "plaster", 5.0))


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
	var r := o.x * 0.94
	c.draw_circle(o, r, Color("f3f1e2"), true, -1.0, true)
	# The seas, where they really are: x and y from the middle, and size, in radii.
	# Rings of thin paint give them soft edges.
	for m in [[-0.3, -0.45, 0.31], [0.2, -0.38, 0.2], [0.38, -0.1, 0.23], [0.72, -0.27, 0.11], [0.62, 0.14, 0.15],
			[0.42, 0.27, 0.1], [-0.62, -0.18, 0.25], [-0.56, 0.12, 0.22], [-0.2, 0.32, 0.2], [-0.52, 0.42, 0.11],
			[-0.12, -0.05, 0.13], [-0.35, 0.1, 0.17], [0.0, -0.75, 0.09], [-0.25, -0.74, 0.08]]:
		for i in 9:
			c.draw_circle(o + Vector2(m[0], m[1]) * r, m[2] * r * (1.25 - i * 0.09), Color(0.42, 0.48, 0.53, 0.07), true, -1.0, true)
	# Bright young craters, one with rays.
	var tycho := o + Vector2(-0.12, 0.68) * r
	for i in 11:
		var a := i * TAU / 11.0 + sin(i * 5.0) * 0.2
		c.draw_line(tycho, tycho + Vector2.from_angle(a) * r * (0.24 + 0.1 * sin(i * 3.0)), Color(1, 1, 0.96, 0.22), r * 0.03, true)
	for m in [[-0.12, 0.68, 0.055], [-0.33, -0.14, 0.05], [-0.62, -0.38, 0.035]]:
		c.draw_circle(o + Vector2(m[0], m[1]) * r, m[2] * r, Color(1, 1, 0.97, 0.75), true, -1.0, true)
	# The edge turns away from you, most of all on the lower left.
	for i in 14:
		var ring := PackedVector2Array()
		var shade := PackedColorArray()
		for k in 65:
			var a := k * TAU / 64.0
			ring.append(o + Vector2.from_angle(a) * r * (0.995 - i * 0.021))
			shade.append(Color(0.2, 0.28, 0.4, (0.13 + 0.17 * maxf(0.0, cos(a - 2.5))) * (1.0 - i / 14.0)))
		c.draw_polyline_colors(ring, shade, r * 0.024, true)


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


func _crumple(at: Vector3, r: float) -> void:
	var ball := _ball(r, at, _mat(PAPER), null, 6)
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
