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
	# Each group is built facing +Z with the wall at z = 0, and then turned.
	_build_corkboard(_on_wall(Vector3(-2.6, 1.6, 1.0), PI * 0.5))
	var prints := _drawn(RIGHT_SHEET, _draw_right_sheet)
	_build_star_chart(_on_wall(Vector3(2.6, 1.6, 0.75), -PI * 0.5), prints)
	_build_whiteboard(_on_wall(Vector3(2.6, 1.6, 2.0), -PI * 0.5), prints)
	_build_extinguisher(_on_wall(Vector3(2.6, 1.08, -0.18), -PI * 0.5), prints)
	var signs := _drawn(BACK_SHEET, _draw_back_sheet)
	_build_clock(_on_wall(Vector3(-1.62, 2.4, -0.75), 0.0), signs)

	# The notice: an enamelled plate held by four screws.
	var notice := _on_wall(Vector3(-1.385, 1.615, -0.75), 0.0)
	var plate := _mat(SIGN_WHITE)
	_mesh(Shapes.halo(Vector2(0.196, 0.166), 0.012, 0.7), _blob, Vector3(0.002, -0.005, 0.0012), notice)
	_mesh(Shapes.loft([[0.197, 0.167, 0.0085, 0.0045], [0.2, 0.17, 0.01, 0.003], [0.2, 0.17, 0.01, 0.0]], true, false), plate, Vector3.ZERO, notice)
	_mesh(Shapes.sheet(Vector2(0.188, 0.158), _cut(SIGN, BACK_SHEET), _level, 1), signs, Vector3(0, 0, 0.0055), notice)
	for x in [-0.091, 0.091]:
		for y in [-0.076, 0.076]:
			_screw(Vector3(x, y, 0.0055), 0.0034, notice)

	# Light switch: a plate with a rocker in a recess.
	var sw := _on_wall(Vector3(2.6, 1.2, 2.9), -PI * 0.5)
	_mesh(Shapes.loft([[0.074, 0.114, 0.007, 0.009], [0.08, 0.12, 0.009, 0.006], [0.08, 0.12, 0.009, 0.0]], true, false), _mat(BEIGE, 0.5), Vector3.ZERO, sw)
	_box(Vector3(0.034, 0.058, 0.002), Vector3(0, 0, 0.0088), _mat(Color("6d654f")), sw, 0.0)
	var rocker := _box(Vector3(0.03, 0.054, 0.007), Vector3(0, 0, 0.0105), _mat(Color("e0d8c0"), 0.4), sw, 0.002)
	rocker.rotation.x = 0.09
	for y in [-0.045, 0.045]:
		_screw(Vector3(0, y, 0.009), 0.0032, sw)


## Something flat against a wall: +Z leads away from the wall, and y is up.
func _on_wall(at: Vector3, turn: float) -> Node3D:
	var n := Node3D.new()
	add_child(n)
	n.position = at
	n.rotation.y = turn
	return n


func _level(_x: float, _y: float) -> float:
	return 0.0


## A piece of a drawn sheet, from pixels to texture coordinates.
func _cut(r: Rect2, whole: Vector2i) -> Rect2:
	return Rect2(r.position / Vector2(whole), r.size / Vector2(whole))


func _screw(at: Vector3, r: float, parent: Node3D) -> void:
	_mesh(Shapes.lathe([[r, 0.0], [r * 0.85, r * 0.35], [0.0, r * 0.5]], 10), _mat(Color("b4b8ba"), 0.3), at, parent).rotation.x = PI * 0.5
	var slot := _box(Vector3(r * 1.5, r * 0.3, r * 0.2), at + Vector3(0, 0, r * 0.45), _mat(Color("4d4b44")), parent, 0.0)
	slot.rotation.z = at.x * 41.0 + at.y * 67.0  # no two alike


func _build_corkboard(board: Node3D) -> void:
	var size := Vector2(1.36, 0.96)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1994
	_mesh(Shapes.halo(size - Vector2(0.01, 0.01), 0.035), _blob, Vector3(0, -0.012, 0.0012), board)
	_box(Vector3(1.29, 0.89, 0.016), Vector3(0, 0, 0.009), _grained(Color("b98a5a"), "speck", 9.0), board, 0.0)
	# The frame: moulded, and mitred at the corners.
	var wood := _mat(Color("7d5a3a"), 0.5)
	_mesh(Shapes.loft([[1.288, 0.888, 0.0, 0.017], [1.288, 0.888, 0.0, 0.024], [1.294, 0.894, 0.0, 0.026]], false, false), _mat(Color("4f3823"), 0.5), Vector3.ZERO, board)
	_mesh(Shapes.loft([[1.294, 0.894, 0.0, 0.026], [1.302, 0.902, 0.0, 0.0315], [1.318, 0.918, 0.0, 0.034], [1.338, 0.938, 0.0, 0.034],
		[1.352, 0.952, 0.0, 0.031], [1.36, 0.96, 0.0, 0.025], [1.36, 0.96, 0.0, 0.0]], false, false), wood, Vector3.ZERO, board)
	for x in [-1.0, 1.0]:
		for y in [-1.0, 1.0]:
			_box(Vector3(0.044, 0.0009, 0.0008), Vector3(x * 0.663, y * 0.463, 0.0341), _mat(Color("3b2918")), board, 0.0).rotation.z = x * y * PI * 0.25
	# Darker and lighter crumbs in the cork.
	var tones := [Color("7c5530"), Color("8d6337"), Color("cda272")]
	for i in 120:
		var at := Vector3(rng.randf_range(-0.635, 0.635), rng.randf_range(-0.435, 0.435), 0.0174)
		_quad(Vector2(rng.randf_range(0.003, 0.008), rng.randf_range(0.002, 0.005)), at, _mat(tones[i % 3]), board).rotation.z = rng.randf() * PI

	# All the papers come from one drawn sheet. Only the right third shows from the door.
	var sheet := _drawn(PAPER_SHEET, _draw_paper_sheet)
	var red := Color("b8392d")
	var blue := Color("3767a8")
	var yellow := Color("d0a02c")
	var white := Color("dcdac8")
	for p in [
		# [which, width, x, y, tilt, curl, pin]
		["rota", 0.21, 0.455, 0.215, -0.025, 0.013, red],
		["spectrum", 0.268, 0.452, -0.12, 0.03, 0.011, yellow],
		["horn", 0.076, 0.555, -0.335, -0.06, 0.012, null],
		["postcard", 0.15, 0.40, -0.345, -0.05, 0.006, blue],
		["schedule", 0.21, 0.185, 0.2, 0.02, 0.016, blue],
		["photo", 0.152, 0.165, -0.055, -0.045, 0.006, white],
		["again", 0.076, 0.235, -0.215, 0.07, 0.014, null],
		["sky", 0.225, -0.09, 0.265, 0.035, 0.010, red],
		["people", 0.13, -0.06, 0.06, -0.03, 0.005, yellow],
		["calendar", 0.24, -0.40, 0.165, 0.0, 0.008, red],
		["coffee", 0.076, -0.06, -0.085, -0.05, 0.013, null],
		["strip", 0.37, -0.27, -0.27, 0.02, 0.009, blue],
	]:
		var cut: Rect2 = PAPERS[p[0]]
		var dims: Vector2 = cut.size * (p[1] / cut.size.x)
		var paper := Node3D.new()
		board.add_child(paper)
		paper.position = Vector3(p[2], p[3], 0.0185)
		paper.rotation.z = p[4]
		var curl: float = p[5]
		var lean := rng.randf_range(-0.5, 0.5)
		# Held at the top: the bottom comes forward, its corners most of all.
		var lift := func(x: float, y: float) -> float:
			var t := (1.0 - y) * 0.5
			return curl * (t * t * (0.35 + 0.65 * x * x) * (1.0 + lean * x) + 0.12 * absf(x * x * x))
		_mesh(Shapes.halo(dims - Vector2(0.006, 0.006), 0.012 + curl * 0.6, 0.75), _blob, Vector3(0.002, -0.004 - curl * 0.5, 0), paper)
		_mesh(Shapes.sheet(dims, _cut(cut, PAPER_SHEET), lift), sheet, Vector3(0, 0, 0.0016), paper)
		if p[6] == null:
			continue  # sticky notes need no pin
		var places := {"strip": [-0.45, 0.45], "people": [0.36], "spectrum": [0.33]}  # clear of the lettering
		for x in places.get(p[0], [0.0]):
			_push_pin(Vector3(x * dims.x + rng.randf_range(-0.004, 0.004), dims.y * 0.5 - 0.011, 0.0014), p[6], paper, rng)
	# Two spare pins, stuck in where there is room.
	for at in [Vector3(0.61, 0.395, 0.017), Vector3(0.592, 0.402, 0.017)]:
		_push_pin(at, white, board, rng)


func _push_pin(at: Vector3, c: Color, parent: Node3D, rng: RandomNumberGenerator) -> void:
	var pin := _mesh(Shapes.lathe([[0.0056, 0.0], [0.0060, 0.0016], [0.0034, 0.0030], [0.0030, 0.0085], [0.0052, 0.0102], [0.0050, 0.0122], [0.0, 0.0130]], 9),
		_mat(c, 0.3), at, parent)
	pin.rotation = Vector3(PI * 0.5 + rng.randf_range(-0.12, 0.2), 0, rng.randf_range(-0.15, 0.15))


func _build_star_chart(n: Node3D, prints: Material) -> void:
	# A poster between two wooden rails, on a string.
	var wood := _mat(Color("6b4a2e"), 0.5)
	_mesh(Shapes.halo(Vector2(0.89, 0.99), 0.03, 0.8), _blob, Vector3(0, -0.012, 0.0012), n)
	var hang := func(x: float, y: float) -> float:
		return 0.006 * (1.0 - y * y) + 0.002 * x * x
	_mesh(Shapes.sheet(Vector2(0.9, 1.0), _cut(CHART, RIGHT_SHEET), hang), prints, Vector3(0, 0, 0.006), n)
	for y in [-0.5, 0.5]:
		_mesh(Shapes.loft([[0.93, 0.022, 0.004, 0.017], [0.936, 0.028, 0.006, 0.013], [0.936, 0.028, 0.006, 0.001]], true, false), wood, Vector3(0, y, 0), n)
	for x in [-1.0, 1.0]:
		_rod(Vector3(x * 0.3, 0.513, 0.008), Vector3(0, 0.6, 0.008), 0.0012, _mat(PAPER), n)
	_screw(Vector3(0, 0.6, 0.008), 0.005, n)


func _build_whiteboard(n: Node3D, prints: Material) -> void:
	var metal := _mat(Color("b4b8ba"), 0.3)
	var plastic := _mat(Color("8b8e8f"), 0.5)
	_mesh(Shapes.halo(Vector2(1.19, 0.79), 0.035), _blob, Vector3(0, -0.014, 0.0012), n)
	_mesh(Shapes.sheet(Vector2(1.164, 0.764), _cut(BOARD, RIGHT_SHEET), _level, 1), prints, Vector3(0, 0, 0.012), n)
	_mesh(Shapes.loft([[1.156, 0.756, 0.0, 0.0125], [1.158, 0.758, 0.0, 0.018], [1.164, 0.764, 0.0, 0.020], [1.192, 0.792, 0.004, 0.020],
		[1.2, 0.8, 0.006, 0.016], [1.2, 0.8, 0.006, 0.0]], false, false), metal, Vector3.ZERO, n)
	for x in [-0.585, 0.585]:
		for y in [-0.385, 0.385]:
			_box(Vector3(0.036, 0.036, 0.022), Vector3(x, y, 0.0115), plastic, n, 0.004)
			_screw(Vector3(x, y, 0.0225), 0.004, n)
	# The tray, with a lip, four pens and the eraser.
	var y := -0.408
	_box(Vector3(0.62, 0.004, 0.062), Vector3(0.1, y, 0.032), metal, n, 0.0015)
	_box(Vector3(0.62, 0.014, 0.004), Vector3(0.1, y + 0.005, 0.063), metal, n, 0.0015)
	for x in [-0.211, 0.411]:
		_box(Vector3(0.005, 0.016, 0.064), Vector3(x, y + 0.005, 0.033), plastic, n, 0.0015)
	var inks := [Color("2b4a9a"), Color("a8322a"), Color("2c2e31"), Color("2f6b45")]
	for i in 4:
		var x: float = -0.13 + i * 0.125 + (0.02 if i == 2 else 0.0)
		var at := Vector3(x, y + 0.010, 0.027 + (i % 2) * 0.016)
		var pen := Node3D.new()
		n.add_child(pen)
		pen.position = at
		pen.rotation = Vector3(0, [0.03, -0.06, 0.05, -0.02][i], PI * 0.5)
		_mesh(Shapes.lathe([[0.0, -0.058], [0.0065, -0.057], [0.0078, -0.055], [0.0078, 0.022]], 12), _mat(Color("d5d3c6"), 0.5), Vector3.ZERO, pen)
		_mesh(Shapes.lathe([[0.0082, 0.022], [0.0085, 0.055], [0.0075, 0.060], [0.0, 0.0605]], 12), _mat(inks[i], 0.5), Vector3.ZERO, pen)
		_mesh(Shapes.lathe([[0.0080, -0.045], [0.0080, -0.030]], 12), _mat(inks[i], 0.5), Vector3.ZERO, pen)
	_box(Vector3(0.13, 0.014, 0.046), Vector3(0.335, y + 0.010, 0.032), _mat(Color("55585a")), n, 0.002)
	_box(Vector3(0.13, 0.022, 0.048), Vector3(0.335, y + 0.027, 0.032), _mat(Color("2f4a66"), 0.5), n, 0.005)


func _build_clock(clock: Node3D, signs: Material) -> void:
	_mesh(Shapes.halo(Vector2(0.17, 0.17), 0.075, 0.6), _blob, Vector3(-0.006, -0.018, 0.0012), clock)
	var rim := _mat(Color("2b2d2f"), 0.4)
	_mesh(Shapes.lathe([[0.139, 0.0], [0.147, 0.003], [0.1505, 0.010], [0.1510, 0.018], [0.1495, 0.026], [0.1455, 0.0325], [0.1405, 0.0360],
		[0.1365, 0.0365], [0.1335, 0.0345], [0.1322, 0.0300], [0.1320, 0.0150]], 56), rim, Vector3.ZERO, clock).rotation.x = PI * 0.5
	_mesh(Shapes.lathe([[0.1320, 0.0180], [0.1308, 0.0192], [0.1290, 0.0170]], 56), _mat(Color("8f938c"), 0.3), Vector3.ZERO, clock).rotation.x = PI * 0.5
	_mesh(Shapes.disc(0.1315, _cut(CLOCK_FACE, BACK_SHEET), 56), signs, Vector3(0, 0, 0.0165), clock)
	# Seven minutes past three in the morning.
	var ink := _mat(Color("202224"), 0.4)
	_clock_hand([[0.0052, 0.072], [0.0100, 0.062], [0.0088, 0.0], [0.0100, -0.022]], 7.0 / 60.0 + 3.0, 12.0, 0.0205, ink, clock)
	_clock_hand([[0.0030, 0.108], [0.0066, 0.098], [0.0060, 0.0], [0.0076, -0.026]], 7.0, 60.0, 0.0235, ink, clock)
	_mesh(Shapes.lathe([[0.0085, 0.0165], [0.0085, 0.0250], [0.0, 0.0250]], 20), ink, Vector3.ZERO, clock).rotation.x = PI * 0.5
	_second_hand = Node3D.new()
	clock.add_child(_second_hand)
	_moving.append(_second_hand)
	var red := _mat(Color("a92f25"), 0.4)
	_clock_hand([[0.0012, 0.114], [0.0018, 0.0], [0.0024, -0.012], [0.0056, -0.018], [0.0056, -0.036]], 0.0, 60.0, 0.0270, red, _second_hand)
	_mesh(Shapes.lathe([[0.0056, 0.0255], [0.0056, 0.0285], [0.0044, 0.0295], [0.0, 0.0298]], 20), red, Vector3.ZERO, _second_hand).rotation.x = PI * 0.5


## A flat hand from a list of [width, distance from the centre], tip first, pointing
## at `value` on a dial that has `of` steps.
func _clock_hand(shape: Array, value: float, of: float, z: float, m: Material, parent: Node3D) -> void:
	var a := value / of * TAU
	var along := Vector3(sin(a), cos(a), 0)
	var hand := _mesh(Shapes.loft(shape.map(func(s): return [s[0], 0.0012, 0.0004, s[1]])), m, Vector3(0, 0, z), parent)
	hand.basis = Basis(Vector3.BACK.cross(along), Vector3.BACK, along)


func _build_extinguisher(n: Node3D, prints: Material) -> void:
	# A dry powder extinguisher on its bracket, under a sign.
	var red := _mat(Color("862a20"), 0.3)
	var black := _mat(Color("26282b"), 0.4)
	var metal := _mat(Color("b4b8ba"), 0.3)
	var r := 0.064
	var z := 0.082
	# The bottle is turned a little, with its label towards the door.
	var bottle := Node3D.new()
	n.add_child(bottle)
	bottle.position.z = z
	bottle.rotation.y = 0.55
	_mesh(Shapes.halo(Vector2(0.09, 0.44), 0.05, 0.8), _blob, Vector3(0.0, -0.02, 0.0012), n)
	_box(Vector3(0.04, 0.30, 0.006), Vector3(0, 0.0, 0.004), black, n)
	_box(Vector3(0.040, 0.022, z), Vector3(0, -0.101, z * 0.5), black, n)
	_mesh(Shapes.lathe([[0.0, -0.232], [0.058, -0.232], [0.0625, -0.226], [0.0625, -0.200], [r, -0.198]], 32), black, Vector3.ZERO, bottle)
	_mesh(Shapes.lathe([[r, -0.200], [r, 0.150]], 32), red, Vector3.ZERO, bottle)
	var shoulder := [[0.019, 0.216], [0.020, 0.210], [0.030, 0.206], [0.044, 0.197], [0.055, 0.184], [0.0615, 0.168], [r, 0.151], [r, 0.150]]
	_mesh(Shapes.loft(shoulder.map(func(q): return [q[0] * 1.98, q[0] * 1.98, q[0] * 0.94, q[1]]), false, false, true), red, Vector3.ZERO, bottle).rotation.x = -PI * 0.5
	# The strap that holds it, with a buckle.
	_mesh(Shapes.lathe([[r, -0.111], [r + 0.0022, -0.110], [r + 0.0022, -0.092], [r, -0.091]], 28), black, Vector3.ZERO, bottle)
	_box(Vector3(0.020, 0.024, 0.003), Vector3(-0.030, -0.101, 0.0595), metal, bottle).rotation.y = -0.46
	# The printed label follows the curve.
	var bend := func(x: float, _y: float) -> float:
		return sqrt(1.0 - x * x * 0.64) * (r + 0.0012)
	_mesh(Shapes.sheet(Vector2(r * 1.6, 0.150), _cut(FIRE_LABEL, RIGHT_SHEET), bend, 10), prints, Vector3(0, 0.045, 0.0), bottle)
	# Valve, pressure gauge, carrying handle and lever.
	_mesh(Shapes.lathe([[0.017, 0.212], [0.017, 0.222], [0.0135, 0.224], [0.0135, 0.246], [0.0, 0.247]], 20), metal, Vector3.ZERO, bottle)
	_box(Vector3(0.026, 0.024, 0.040), Vector3(0, 0.236, 0.0), metal, bottle, 0.004)
	_mesh(Shapes.lathe([[0.0125, 0.0], [0.0130, 0.006], [0.0115, 0.008], [0.0, 0.008]], 20), metal, Vector3(0, 0.236, 0.019), bottle).rotation.x = PI * 0.5
	_mesh(Shapes.lathe([[0.0100, 0.0084], [0.0, 0.0085]], 16), _mat(SIGN_WHITE), Vector3(0, 0.236, 0.019), bottle).rotation.x = PI * 0.5
	_box(Vector3(0.0014, 0.008, 0.0008), Vector3(0.0015, 0.2385, 0.0282), _mat(Color("2f6b45")), bottle, 0.0).rotation.z = -0.4
	var grip := [[0.017, 0.004, 0.0015, 0.050], [0.020, 0.006, 0.002, 0.044], [0.020, 0.006, 0.002, -0.030], [0.017, 0.005, 0.002, -0.036]]
	var handle := _mesh(Shapes.loft(grip), black, Vector3(-0.040, 0.244, 0.0), bottle)
	handle.rotation = Vector3(0.10, -PI * 0.5, 0)
	var lever := _mesh(Shapes.loft(grip), red, Vector3(-0.036, 0.270, 0.0), bottle)
	lever.rotation = Vector3(-0.22, -PI * 0.5, 0)
	_box(Vector3(0.012, 0.030, 0.016), Vector3(0.004, 0.256, 0.0), black, bottle, 0.002)
	_mesh(Shapes.tube([Vector3(0.012, 0.257, 0.010), Vector3(0.022, 0.248, 0.013), Vector3(0.014, 0.238, 0.013), Vector3(0.006, 0.247, 0.012), Vector3(0.012, 0.257, 0.010)], 0.0012, 4, 5),
		_mat(Color("d0a02c"), 0.4), Vector3.ZERO, bottle)
	# The hose, clipped to the side.
	_mesh(Shapes.tube([Vector3(0.010, 0.236, 0.0), Vector3(0.050, 0.232, 0.006), Vector3(0.083, 0.185, 0.012), Vector3(0.081, 0.08, 0.010), Vector3(0.077, -0.04, 0.008)], 0.0075, 5, 10),
		black, Vector3.ZERO, bottle)
	_mesh(Shapes.lathe([[0.0, -0.110], [0.0125, -0.110], [0.0120, -0.090], [0.0090, -0.060], [0.0095, -0.036], [0.0, -0.034]], 16), black, Vector3(0.077, 0, 0.008), bottle)
	_box(Vector3(0.020, 0.012, 0.022), Vector3(0.069, -0.02, 0.006), metal, bottle, 0.002)
	# The sign.
	_mesh(Shapes.halo(Vector2(0.146, 0.196), 0.012, 0.7), _blob, Vector3(0.002, 0.475, 0.0012), n)
	_box(Vector3(0.15, 0.2, 0.003), Vector3(0, 0.48, 0.0015), _mat(SIGN_WHITE), n, 0.001)
	_mesh(Shapes.sheet(Vector2(0.144, 0.194), _cut(FIRE_SIGN, RIGHT_SHEET), _level, 1), prints, Vector3(0, 0.48, 0.0042), n)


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


## Everything pinned to the corkboard is on one sheet, in pixels.
const PAPER_SHEET := Vector2i(1024, 640)
const PAPERS := {
	"rota": Rect2(0, 0, 240, 320),
	"schedule": Rect2(244, 0, 240, 320),
	"calendar": Rect2(488, 0, 270, 405),
	"sky": Rect2(762, 0, 262, 230),
	"photo": Rect2(762, 234, 174, 120),
	"postcard": Rect2(762, 358, 174, 120),
	"spectrum": Rect2(0, 324, 310, 230),
	"strip": Rect2(0, 558, 412, 80),
	"again": Rect2(314, 324, 88, 88),
	"horn": Rect2(314, 416, 88, 88),
	"coffee": Rect2(406, 416, 88, 88),
	"people": Rect2(498, 410, 146, 88),
}
const PEN := Color("27345a")
const RED_PEN := Color("b3261e")
const PRINT := Color("33363a")


func _draw_paper_sheet(c: Control) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), PAPER)
	var drawers := {
		"rota": _draw_rota, "schedule": _draw_schedule, "calendar": _draw_calendar, "sky": _draw_sky_map, "photo": _draw_dish,
		"postcard": _draw_postcard, "spectrum": _draw_spectrum, "strip": _draw_strip, "people": _draw_people,
	}
	for kind in drawers:
		var r: Rect2 = PAPERS[kind]
		c.draw_set_transform(r.position)
		drawers[kind].call(c, r.size)
	c.draw_set_transform(Vector2.ZERO)
	for note in [["again", Color("e0cc5a"), ["19 22", "+27 03", "again ??"], 13.0], ["horn", Color("e2a9a0"), ["horn B", "loose!", "tell Moe"], 13.0],
		["coffee", Color("a9cbb0"), ["buy", "coffee", "(real)"], 13.0]]:
		var r: Rect2 = PAPERS[note[0]]
		c.draw_rect(r, note[1])
		c.draw_rect(Rect2(r.position, Vector2(r.size.x, 14)), Color(0, 0, 0, 0.05))  # the glued strip lies flat
		for i in 3:
			_scrawl(c, note[2][i], r.position + Vector2(8, 32 + i * 22), note[3], PEN, 2.0)


func _centred(c: Control, s: String, y: float, w: float, fs: int, col: Color, x := 0.0) -> void:
	c.draw_string(c.get_theme_default_font(), Vector2(x, y), s, HORIZONTAL_ALIGNMENT_CENTER, w, fs, col)


func _draw_rota(c: Control, d: Vector2) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, d), PAPER)
	_centred(c, "NIGHT SHIFT", 36, d.x, 27, PRINT)
	_centred(c, "H.R.O.  10 - 16 October", 58, d.x, 15, PRINT)
	var line := Color(PRINT, 0.75)
	var rows := ["Mon", "Moe", "Tue", "Lind", "Wed", "Okoro", "Thu", "Vance", "Fri", "Lind", "Sat", "Moe", "Sun", "Okoro"]
	c.draw_rect(Rect2(18, 70, 60, 224), Color("c5cdc6"))
	for i in 8:
		c.draw_line(Vector2(18, 70 + i * 32), Vector2(222, 70 + i * 32), line, 1.6)
	for x in [18, 78, 222]:
		c.draw_line(Vector2(x, 70), Vector2(x, 294), line, 1.6)
	for i in 7:
		_write(c, rows[i * 2], Vector2(26, 93 + i * 32), 19, PRINT)
		_scrawl(c, rows[i * 2 + 1], Vector2(92, 94 + i * 32), 16.0, PEN, 2.2)
	# Tonight.
	var ring := PackedVector2Array()
	for i in 34:
		var a := 0.4 + i * TAU / 30.0
		ring.append(Vector2(122 + cos(a) * (52 + i * 0.12), 182 + sin(a) * (17 + i * 0.05)))
	c.draw_polyline(ring, RED_PEN, 2.4, true)


func _draw_schedule(c: Control, d: Vector2) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, d), Color("d5d6ca"))
	c.draw_rect(Rect2(0, 0, d.x, 40), Color("41586b"))
	_write(c, "OBSERVING", Vector2(12, 28), 22, Color("dfe3dc"))
	_write(c, "13/14", Vector2(180, 28), 18, Color("dfe3dc"))
	var plan := ["20:00", "Cas A", "21:15", "W51", "22:30", "HI survey 7", "00:30", "M31 map", "02:00", "SKY 07", "04:00", "3C 48", "05:30", "Stow dish"]
	for i in 7:
		var y := 66 + i * 28
		if i % 2 == 0:
			c.draw_rect(Rect2(8, y - 19, d.x - 16, 27), Color("c6cdc6"))
		_write(c, plan[i * 2], Vector2(16, y), 17, PRINT)
		_write(c, plan[i * 2 + 1], Vector2(82, y), 17, PRINT)
	c.draw_line(Vector2(79, 230), Vector2(160, 226), RED_PEN, 2.4, true)
	_scrawl(c, "stay on it!", Vector2(100, 282), 17.0, RED_PEN, 2.4)
	c.draw_polyline(PackedVector2Array([Vector2(90, 280), Vector2(70, 268), Vector2(66, 246)]), RED_PEN, 2.2, true)
	_write(c, "Wind limit 45 km/h", Vector2(16, 308), 13, Color(PRINT, 0.8))


func _draw_calendar(c: Control, d: Vector2) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, d), PAPER)
	# The picture for the month: hills at dusk.
	var bands := [Color("5e7488"), Color("879293"), Color("b59f86"), Color("c9a578")]
	for i in 4:
		c.draw_rect(Rect2(10, 10 + i * 32, d.x - 20, 33), bands[i])
	c.draw_circle(Vector2(188, 104), 13, Color("e6d3a4"), true, -1.0, true)
	for hill in [[118.0, 16.0, 0.035, 0.6, Color("6d7a80")], [136.0, 10.0, 0.05, 2.1, Color("4c5f58")], [150.0, 6.0, 0.03, 4.0, Color("35473c")]]:
		var pts := PackedVector2Array()
		for i in 26:
			var x: float = 10 + i * (d.x - 20) / 25.0
			pts.append(Vector2(x, hill[0] - hill[1] * (sin(x * hill[2] + hill[3]) + 0.5 * sin(x * hill[2] * 2.7))))
		pts.append(Vector2(d.x - 10, 166))
		pts.append(Vector2(10, 166))
		c.draw_colored_polygon(pts, hill[4])
	# The wire it is bound with.
	for i in 16:
		c.draw_rect(Rect2(14 + i * 16, 172, 7, 10), Color("6f7173"))
	_write(c, "OCTOBER", Vector2(14, 210), 25, Color("8c2f2a"))
	_write(c, "1994", Vector2(200, 210), 25, Color("8c2f2a"))
	for i in 7:
		_centred(c, "SMTWTFS"[i], 232, 34, 15, Color("7a7467"), 16 + i * 34)
	c.draw_line(Vector2(14, 238), Vector2(d.x - 14, 238), Color("7a7467"), 1.5)
	# The first was a Saturday.
	for day in 31:
		var at := Vector2(16 + ((day + 6) % 7) * 34, 260 + ((day + 6) / 7) * 26)
		_centred(c, str(day + 1), at.y, 34, 18, Color("8c2f2a") if (day + 6) % 7 == 0 else PRINT, at.x)
		if day < 13:
			c.draw_line(at + Vector2(5, 2), at + Vector2(28 + day % 3, -15 + day % 2), Color(RED_PEN, 0.8), 2.4, true)
			c.draw_line(at + Vector2(6, -14 + day % 2), at + Vector2(28, 1 + day % 3), Color(RED_PEN, 0.8), 2.4, true)


## The part of the sky the signal comes from, cut out of an atlas.
func _draw_sky_map(c: Control, d: Vector2) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, d), Color("d5d6cb"))
	var frame := Rect2(12, 12, d.x - 24, d.y - 40)
	c.draw_rect(frame, Color("e3e3d6"))
	var pole := Vector2(131, -183)
	var turn := PI * 0.5 + 19.5 * TAU / 24.0  # the target is in the middle
	for i in 6:
		var arc := PackedVector2Array()
		for k in 40:
			var at := _sky_at(16.5 + k * 0.15, 10.0 + i * 10.0, pole, 4.6, turn)
			if frame.has_point(at):
				arc.append(at)
		if arc.size() > 1:
			c.draw_polyline(arc, Color("8fa6ab"), 1.2, true)
	for h in 6:
		var a := _sky_at(17.0 + h, 62.0, pole, 4.6, turn)
		var b := _sky_at(17.0 + h, 4.0, pole, 4.6, turn)
		var line := Geometry2D.intersect_polyline_with_polygon(PackedVector2Array([a, b]), PackedVector2Array([frame.position,
			Vector2(frame.end.x, frame.position.y), frame.end, Vector2(frame.position.x, frame.end.y)]))
		for piece in line:
			c.draw_polyline(piece, Color("8fa6ab"), 1.2, true)
	_draw_stars(c, frame.grow(-4), pole, 4.6, turn, Color("55708a"), Color("23262b"), 14)
	c.draw_rect(frame, PRINT, false, 1.6)
	_write(c, "CYGNUS - LYRA", Vector2(14, d.y - 10), 15, PRINT)
	var target := _sky_at(19.37, 27.05, pole, 4.6, turn)
	c.draw_arc(target, 13, 0.3, TAU + 0.6, 24, RED_PEN, 2.6, true)
	_scrawl(c, "here", target + Vector2(20, 14), 15.0, RED_PEN, 2.2)


## A photo of the dish on a summer day.
func _draw_dish(c: Control, d: Vector2) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, d), PAPER)
	var pic := Rect2(6, 6, d.x - 12, d.y - 12)
	for i in 6:
		c.draw_rect(Rect2(pic.position + Vector2(0, i * 13), Vector2(pic.size.x, 14)), Color("6f97ad").lerp(Color("b8c6c0"), i / 5.0))
	c.draw_colored_polygon(PackedVector2Array([Vector2(6, 78), Vector2(38, 64), Vector2(62, 73), Vector2(104, 60), Vector2(140, 72), Vector2(168, 65), Vector2(168, 92), Vector2(6, 92)]), Color("7c8f95"))
	c.draw_rect(Rect2(6, 84, pic.size.x, d.y - 90), Color("6c8455"))
	c.draw_colored_polygon(PackedVector2Array([Vector2(6, 104), Vector2(80, 92), Vector2(100, 92), Vector2(60, 114), Vector2(6, 114)]), Color("a89f83"))
	# Tower, yoke and dish, tipped up towards the left.
	var shade := Color("8d948f")
	var light := Color("dfe2da")
	c.draw_colored_polygon(PackedVector2Array([Vector2(84, 98), Vector2(90, 58), Vector2(104, 58), Vector2(110, 98)]), light)
	c.draw_colored_polygon(PackedVector2Array([Vector2(99, 98), Vector2(98, 58), Vector2(104, 58), Vector2(110, 98)]), shade)
	c.draw_rect(Rect2(114, 86, 26, 12), Color("cfc8b2"))
	c.draw_rect(Rect2(114, 83, 26, 4), Color("7a4a3a"))
	var pivot := Vector2(97, 55)
	var tip := Vector2(-0.55, -0.835)
	var side := Vector2(0.835, -0.55)
	var bowl := PackedVector2Array()
	var rim := PackedVector2Array()
	for i in 21:
		var k := i / 10.0 - 1.0
		bowl.append(pivot + side * k * 42 + tip * (k * k * 17))
	for i in 21:
		var a := i / 20.0 * PI
		rim.append(pivot + side * cos(a) * 42 + tip * (17 + sin(a) * 9))
	c.draw_colored_polygon(bowl + rim, shade)
	var inner := PackedVector2Array()
	for i in 40:
		var a := i / 40.0 * TAU
		inner.append(pivot + side * cos(a) * 42 + tip * (17 + sin(a) * 9))
	c.draw_colored_polygon(inner, light)
	var focus := pivot + tip * 46
	for k in [-0.9, 0.0, 0.9]:
		c.draw_line(pivot + side * k * 40 + tip * (17 - 6 * (1 - absf(k))), focus, Color("5c6366"), 1.8, true)
	c.draw_circle(focus, 3.6, Color("5c6366"), true, -1.0, true)


func _draw_postcard(c: Control, d: Vector2) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, d), PAPER)
	c.draw_rect(Rect2(5, 5, d.x - 10, d.y - 10), Color("7fa3ad"))
	c.draw_rect(Rect2(5, 60, d.x - 10, d.y - 65), Color("41707c"))
	c.draw_colored_polygon(PackedVector2Array([Vector2(5, 62), Vector2(5, 34), Vector2(26, 26), Vector2(48, 46), Vector2(70, 62)]), Color("66786f"))
	c.draw_colored_polygon(PackedVector2Array([Vector2(169, 74), Vector2(169, 30), Vector2(150, 22), Vector2(128, 44), Vector2(100, 74)]), Color("54685c"))
	# A lighthouse on the rocks.
	c.draw_colored_polygon(PackedVector2Array([Vector2(128, 34), Vector2(131, 8), Vector2(141, 8), Vector2(144, 34)]), Color("e2ddcf"))
	c.draw_rect(Rect2(130, 16, 12, 7), Color("a8463a"))
	for i in 4:
		c.draw_line(Vector2(18 + i * 26, 78 + (i % 2) * 7), Vector2(34 + i * 26, 78 + (i % 2) * 7), Color("8fb0b3"), 1.6)
	_scrawl(c, "wish you were here", Vector2(14, 106), 12.0, Color("e8e4d2"), 1.8)


func _draw_spectrum(c: Control, d: Vector2) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, d), Color("d3dcd6"))
	var box := Rect2(42, 34, d.x - 72, d.y - 78)
	c.draw_rect(box, Color("dfe5dd"))
	for i in 11:
		var x := box.position.x + i * box.size.x / 10.0
		c.draw_line(Vector2(x, box.position.y), Vector2(x, box.end.y + (6 if i % 5 == 0 else 3)), Color("8fa9a7") if i % 5 else Color("5f7c7c"), 1.2)
	for i in 6:
		var y := box.position.y + i * box.size.y / 5.0
		c.draw_line(Vector2(box.position.x - 4, y), Vector2(box.end.x, y), Color("8fa9a7"), 1.2)
		_write(c, str(50 - i * 10), Vector2(18, y + 5), 13, PRINT)
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	var pts := PackedVector2Array()
	for i in 127:
		var peak := exp(-pow((i - 72) / 4.2, 2)) + 0.14 * exp(-pow((i - 58) / 9.0, 2))
		pts.append(Vector2(box.position.x + i * box.size.x / 126.0, box.end.y - 16 - 104 * peak + rng.randf_range(-5, 5)))
	c.draw_polyline(pts, Color("2b3f7a"), 2.2, true)
	c.draw_rect(box, PRINT, false, 1.8)
	_write(c, "H I LINE   13 OCT 94", Vector2(42, 24), 16, PRINT)
	_write(c, "dB", Vector2(12, 24), 14, PRINT)
	for i in 3:
		_centred(c, ["1420.0", "1420.4", "1420.8"][i], box.end.y + 20, 60, 13, PRINT, box.position.x - 30 + i * box.size.x * 0.5)
	_centred(c, "MHz", d.y - 8, d.x + 26, 14, PRINT)
	_scrawl(c, "14 dB!", Vector2(208, 66), 17.0, RED_PEN, 2.4)
	c.draw_line(Vector2(204, 62), Vector2(191, 64), RED_PEN, 2.2, true)


## A length of chart recorder paper: one pulse, one pulse, two pulses, three.
func _draw_strip(c: Control, d: Vector2) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, d), Color("dad5c0"))
	for i in 27:
		c.draw_line(Vector2(8 + i * 15.2, 10), Vector2(8 + i * 15.2, d.y - 10), Color(Color("b9907f"), 0.5), 1.0)
		c.draw_circle(Vector2(8 + i * 15.2, 4.5), 1.8, Color("8f8b78"))
		c.draw_circle(Vector2(8 + i * 15.2, d.y - 4.5), 1.8, Color("8f8b78"))
	for i in 5:
		c.draw_line(Vector2(0, 12 + i * 14), Vector2(d.x, 12 + i * 14), Color(Color("b9907f"), 0.5), 1.0)
	var pts := PackedVector2Array()
	for i in 199:
		var x := i * d.x / 198.0
		var up := 0.0
		for at in [52, 120, 188, 204, 272, 288, 304]:
			up = maxf(up, exp(-pow((x - at) / 3.4, 2)))
		pts.append(Vector2(x, 60 + sin(i * 2.3) * 1.6 + sin(i * 0.9) - up * 42))
	c.draw_polyline(pts, Color("2a4f8f"), 2.0, true)
	_scrawl(c, "?", Vector2(350, 48), 26.0, RED_PEN, 2.8)


func _draw_people(c: Control, d: Vector2) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, d), Color("dcd7c0"))
	c.draw_line(Vector2(0, 22), Vector2(d.x, 22), RED_PEN, 1.4)
	_write(c, "EMERGENCY", Vector2(8, 17), 13, PRINT)
	for i in 3:
		c.draw_line(Vector2(0, 42 + i * 20), Vector2(d.x, 42 + i * 20), Color("8fa6b4"), 1.0)
		_write(c, ["Gate", "Power", "Dr. Moe"][i], Vector2(8, 38 + i * 20), 14, PEN)
		_write(c, ["12", "31", "40"][i], Vector2(118, 38 + i * 20), 14, PEN)


## Letters as strokes of a pen, so that notes look written by hand. Each pair of digits
## is a point, x (0-4) and y (0 top, 3 top of small letters, 7 baseline, 9 below it).
## A point given twice makes a sharp corner, and "/" lifts the pen.
const STROKES := {
	"a": "43 13 05 17 36 43 43 47", "b": "00 07 07 04 23 45 27 06", "c": "43 23 05 27 46", "d": "44 13 05 17 36 40 40 47",
	"e": "06 44 33 23 04 06 17 46", "f": "40 21 24 27/04 44", "g": "43 13 05 16 35 43 43 48 29 08", "h": "00 07 07 04 23 44 47",
	"i": "04 07/01 01", "k": "00 07/33 05 05 37", "l": "00 06 17", "m": "03 07 07 04 13 24 27 27 24 33 44 47",
	"n": "03 07 07 04 23 44 47", "o": "23 05 27 45 23", "p": "03 09/04 23 45 27 06", "r": "03 07 07 05 23 33", "s": "33 13 04 35 36 17 06",
	"t": "10 15 27 37/03 33", "u": "03 05 17 36 43 43 47", "v": "03 27 27 43", "w": "03 17 17 24 24 37 37 43", "x": "03 37/33 07",
	"y": "03 25 25/43 19", "z": "03 43 43 07 07 47",
	"B": "00 07/00 21 32 13 03/03 34 46 27 07", "L": "00 07 07 37", "M": "07 00 00 24 24 40 40 47", "N": "07 00 00 47 47 40", "O": "20 04 27 44 20",
	"S": "41 20 01 13 34 46 27 06", "V": "00 27 27 40", "T": "00 40/20 27",
	"0": "20 03 27 44 20", "1": "02 20 20 27", "2": "02 10 31 33 07 07 47", "3": "01 20 32 13 13 35 27 06", "4": "30 05 05 45/33 38",
	"7": "00 40 40 17", "9": "42 20 02 24 42 42 37", "+": "14 44 44/22 26", "-": "14 44", "=": "03 43/05 45", "/": "08 40",
	"?": "01 20 42 24 25/27 27", "!": "10 05/07 07", ",": "17 08", ".": "07 07", "(": "20 04 28", ")": "00 24 08", ":": "14 14/17 17",
}


## Writes `s` by hand from `at` on the baseline; `h` is the height of a capital.
func _scrawl(c: Control, s: String, at: Vector2, h: float, col: Color, w: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = s.hash()
	var k := h / 7.0
	var x := at.x
	for ch in s:
		if not STROKES.has(ch):
			x += k * 3.2
			continue
		var o := Vector2(x, at.y + rng.randf_range(-0.25, 0.25) * k)
		var size := rng.randf_range(0.94, 1.06) * k
		var widest := 0
		for stroke in (STROKES[ch] as String).split("/" if ch != "/" else "|"):
			var pts := PackedVector2Array()
			for p in stroke.split(" "):
				var q := Vector2(int(p[0]), int(p[1]) - 7)
				widest = maxi(widest, int(p[0]))
				pts.append(o + Vector2(q.x * 0.86 - q.y * 0.13, q.y) * size)  # leaning forward
			var line := PackedVector2Array()
			for i in pts.size() - 1:
				for t in 5:
					line.append(pts[i].cubic_interpolate(pts[i + 1], pts[maxi(i - 1, 0)], pts[mini(i + 2, pts.size() - 1)], t / 5.0))
			line.append(pts[-1])
			if pts[0] != pts[-1] or pts.size() > 2:
				c.draw_polyline(line, col, w, true)
			for end in [line[0], line[-1]]:
				c.draw_circle(end, w * 0.5, col, true, -1.0, true)
		x += (widest * 0.86 + 1.7) * k


## The prints on the right wall: the whiteboard, the star chart and the fire signs.
const RIGHT_SHEET := Vector2i(768, 1180)
const BOARD := Rect2(0, 0, 768, 504)
const CHART := Rect2(0, 508, 604, 671)
const FIRE_SIGN := Rect2(608, 508, 156, 210)
const FIRE_LABEL := Rect2(608, 722, 156, 229)
## Figures in the northern sky, as lines through stars: right ascension in hours, declination.
const FIGURES := [
	[11.06, 61.8, 11.03, 56.4, 11.90, 53.7, 12.26, 57.0, 11.06, 61.8], [12.26, 57.0, 12.90, 56.0, 13.40, 54.9, 13.79, 49.3],  # Ursa Major
	[2.53, 89.3, 17.54, 86.6, 16.77, 82.0, 15.73, 77.8, 14.85, 74.2, 15.35, 71.8, 16.29, 75.8, 15.73, 77.8],  # Ursa Minor
	[0.15, 59.1, 0.68, 56.5, 0.95, 60.7, 1.43, 60.2, 1.91, 63.7],  # Cassiopeia
	[21.31, 62.6, 21.48, 70.6, 23.66, 77.6, 22.83, 66.2, 22.18, 58.2, 21.31, 62.6],  # Cepheus
	[20.69, 45.3, 20.37, 40.3, 19.94, 35.1, 19.51, 28.0], [21.22, 30.2, 20.77, 34.0, 20.37, 40.3, 19.75, 45.1, 19.28, 53.4],  # Cygnus
	[18.62, 38.8, 18.75, 37.6, 18.83, 33.4, 18.98, 32.7, 18.90, 36.9, 18.75, 37.6],  # Lyra
	[19.77, 10.6, 19.85, 8.9, 19.92, 6.4], [19.09, 13.9, 19.85, 8.9, 19.42, 3.1, 19.10, -4.9], [19.42, 3.1, 20.19, -0.8],  # Aquila
	[17.94, 51.5, 17.51, 52.3, 17.54, 55.2, 17.89, 56.9, 17.94, 51.5], [17.89, 56.9, 19.21, 67.7, 17.15, 65.7, 16.40, 61.5, 15.42, 59.0, 14.07, 64.4, 12.56, 69.8, 11.52, 69.3],  # Draco
	[16.71, 38.9, 16.69, 31.6, 17.00, 30.9, 17.25, 36.8, 16.71, 38.9],  # Hercules
	[13.91, 18.4, 14.26, 19.2, 14.75, 27.1, 15.26, 33.3, 15.03, 40.4, 14.53, 38.3, 14.53, 30.4, 14.26, 19.2],  # Bootes
	[9.76, 23.8, 9.88, 26.0, 10.28, 23.4, 10.33, 19.8, 10.12, 16.8, 10.14, 12.0, 11.24, 15.4, 11.82, 14.6, 11.24, 20.5, 10.33, 19.8], [11.24, 20.5, 11.24, 15.4],  # Leo
	[6.38, 22.5, 6.73, 25.1, 7.58, 31.9, 7.76, 28.0, 7.34, 22.0, 7.07, 20.6, 6.63, 16.4],  # Gemini
	[5.28, 46.0, 5.99, 44.9, 5.99, 37.2, 5.44, 28.6, 4.95, 33.2, 5.28, 46.0],  # Auriga
	[5.44, 28.6, 4.48, 19.2, 4.33, 15.6, 4.60, 16.5, 5.63, 21.1], [4.33, 15.6, 4.01, 12.5],  # Taurus
	[5.92, 7.4, 5.42, 6.3, 5.53, -0.3, 5.24, -8.2, 5.80, -9.7, 5.68, -1.9, 5.92, 7.4], [5.53, -0.3, 5.60, -1.2, 5.68, -1.9],  # Orion
	[3.08, 53.5, 3.41, 49.9, 3.72, 47.8, 3.96, 40.0, 3.90, 31.9], [3.41, 49.9, 3.14, 41.0],  # Perseus
	[2.07, 42.3, 1.16, 35.6, 0.66, 30.9, 0.14, 29.1, 23.06, 28.1, 23.08, 15.2, 0.22, 15.2, 0.14, 29.1], [23.08, 15.2, 21.74, 9.9],  # Andromeda, Pegasus
	[7.65, 5.2, 7.45, 8.3],  # Canis Minor
]
## The brightest: right ascension, declination, and where the name goes beside the star.
const BRIGHT := {
	"Vega": [18.62, 38.8, -34, -7], "Deneb": [20.69, 45.3, -20, -9], "Altair": [19.85, 8.9, 9, 5], "Arcturus": [14.26, 19.2, 10, 8],
	"Capella": [5.28, 46.0, 8, -6], "Polaris": [2.53, 89.3, 9, 2], "Regulus": [10.14, 12.0, -50, 14], "Pollux": [7.76, 28.0, 8, 8],
	"Aldebaran": [4.60, 16.5, 8, 14], "Betelgeuse": [5.92, 7.4, -20, 20], "Rigel": [5.24, -8.2, -10, -9], "Procyon": [7.65, 5.2, 8, 8],
}


func _draw_right_sheet(c: Control) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color("16283f"))
	c.draw_rect(BOARD.grow(3), Color("dfe3e0"))
	c.draw_rect(Rect2(607, 506, 161, 446), SIGN_WHITE)
	for part in [[BOARD, _draw_board], [CHART, _draw_chart], [FIRE_SIGN, _draw_fire_sign], [FIRE_LABEL, _draw_fire_label]]:
		c.draw_set_transform(part[0].position)
		part[1].call(c, part[0].size)
	c.draw_set_transform(Vector2.ZERO)


## Where a star falls on a map with the pole at `pole`, east to the left as in the sky.
func _sky_at(ra: float, dec: float, pole: Vector2, per_degree: float, turn: float) -> Vector2:
	return pole + Vector2.from_angle(turn - ra * TAU / 24.0) * (90.0 - dec) * per_degree


## The figures and bright stars that fall inside `frame`.
func _draw_stars(c: Control, frame: Rect2, pole: Vector2, per_degree: float, turn: float, line: Color, star: Color, fs: int) -> void:
	for figure: Array in FIGURES:
		var last := Vector2.INF
		for i in range(0, figure.size(), 2):
			var at := _sky_at(figure[i], figure[i + 1], pole, per_degree, turn)
			if not frame.has_point(at):
				last = Vector2.INF
				continue
			if last != Vector2.INF:
				c.draw_line(last, at, line, 1.6, true)
			c.draw_circle(at, 2.0 + 0.4 * (i % 3), star, true, -1.0, true)
			last = at
	for star_name in BRIGHT:
		var b: Array = BRIGHT[star_name]
		var at := _sky_at(b[0], b[1], pole, per_degree, turn)
		if frame.has_point(at):
			c.draw_circle(at, 4.2, star, true, -1.0, true)
			_write(c, star_name, at + Vector2(b[2], b[3]), fs, line.lerp(star, 0.4))


func _draw_chart(c: Control, d: Vector2) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, d), Color("16283f"))
	var ink := Color("9db8ca")
	var star := Color("ece6cd")
	c.draw_rect(Rect2(12, 12, d.x - 24, d.y - 24), Color(ink, 0.7), false, 1.6)
	var mid := Vector2(d.x * 0.5, 300)
	var per_degree := 2.42  # down to 15 degrees south at the rim
	var rim := 105 * per_degree
	c.draw_circle(mid, rim, Color("1b3250"), true, -1.0, true)
	for dec in [60, 30, 0]:
		c.draw_arc(mid, (90 - dec) * per_degree, 0, TAU, 90, Color(ink, 0.55 if dec == 0 else 0.35), 1.4, true)
	for h in 24:
		var dir := Vector2.from_angle(-PI * 0.5 - h * TAU / 24.0)
		c.draw_line(mid + dir * (rim if h % 2 else 30 * per_degree), mid + dir * (rim + 5), Color(ink, 0.35), 1.2, true)
		if h % 2 == 0:
			_centred(c, "%dh" % h, mid.y + dir.y * (rim + 17) + 5, 40, 14, ink, mid.x + dir.x * (rim + 17) - 20)
	for r in [rim, rim + 5]:
		c.draw_arc(mid, r, 0, TAU, 120, ink, 1.8, true)
	# The Milky Way, as a faint band.
	var band := PackedVector2Array()
	for p in [[6.0, 0.0], [5.8, 28.0], [4.2, 48.0], [2.4, 60.0], [0.3, 62.0], [22.0, 56.0], [20.6, 41.0], [19.5, 22.0], [18.9, 0.0], [18.6, -12.0]]:
		band.append(_sky_at(p[0], p[1], mid, per_degree, -PI * 0.5))
	for w in [34.0, 20.0]:
		c.draw_polyline(band, Color(ink, 0.07), w, true)
	_draw_stars(c, Rect2(Vector2.ZERO, d), mid, per_degree, -PI * 0.5, Color(ink, 0.8), star, 12)
	for dec in [60, 30, 0]:
		_write(c, "+%d" % dec if dec else "0", mid + Vector2(3, -(90 - dec) * per_degree - 3), 11, ink)
	c.draw_arc(_sky_at(19.37, 27.05, mid, per_degree, -PI * 0.5), 9, 0.4, TAU + 0.8, 20, Color("cf5244"), 2.2, true)
	# Title and the scale of magnitudes.
	c.draw_line(Vector2(12, 594), Vector2(d.x - 12, 594), Color(ink, 0.7), 1.4)
	_write(c, "THE NORTHERN SKY", Vector2(28, 628), 28, star)
	_write(c, "H.R.O.   Epoch 1950.0   Polar projection", Vector2(29, 648), 13, ink)
	_write(c, "Magnitude", Vector2(400, 616), 13, ink)
	for i in 5:
		c.draw_circle(Vector2(410 + i * 40, 630), 5.4 - i * 0.95, star, true, -1.0, true)
		_centred(c, str(i), 650, 20, 13, ink, 400 + i * 40)


func _draw_board(c: Control, d: Vector2) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, d), Color("dfe3e0"))
	var blue := Color("2b4a9a")
	var red := Color("b3261e")
	var black := Color("33363a")
	# What the eraser left behind.
	for i in 7:
		var y := 330.0 + i * 21
		c.draw_polyline(PackedVector2Array([Vector2(480 + i * 23 % 37, y), Vector2(570, y - 9), Vector2(650, y - 3), Vector2(735 - i * 31 % 43, y - 13)]), Color(0.25, 0.32, 0.45, 0.03), 30.0, true)
	_scrawl(c, "feed B 21.4", Vector2(500, 372), 28.0, Color(blue, 0.07), 4.0)
	_scrawl(c, "ask site 2", Vector2(530, 430), 28.0, Color(black, 0.06), 4.0)
	_scrawl(c, "S/N = 14 dB ??", Vector2(42, 84), 44.0, blue, 5.0)
	c.draw_polyline(PackedVector2Array([Vector2(44, 103), Vector2(180, 99), Vector2(352, 101)]), blue, 4.0, true)
	_scrawl(c, "not satellite - checked", Vector2(42, 150), 28.0, black, 3.6)
	c.draw_polyline(PackedVector2Array([Vector2(462, 138), Vector2(472, 150), Vector2(494, 118)]), Color("2f6b45"), 4.5, true)
	_scrawl(c, "drift = 0", Vector2(42, 210), 34.0, red, 4.4)
	_scrawl(c, "1, 1, 2, ...", Vector2(484, 262), 50.0, blue, 5.6)
	# The pulses against time.
	c.draw_polyline(PackedVector2Array([Vector2(66, 262), Vector2(63, 350), Vector2(65, 446), Vector2(240, 443), Vector2(450, 447)]), blue, 4.0, true)
	c.draw_polyline(PackedVector2Array([Vector2(438, 436), Vector2(452, 447), Vector2(437, 457)]), blue, 4.0, true)
	c.draw_polyline(PackedVector2Array([Vector2(56, 276), Vector2(66, 260), Vector2(77, 275)]), blue, 4.0, true)
	_scrawl(c, "t", Vector2(462, 458), 26.0, blue, 3.6)
	var trace := PackedVector2Array([Vector2(70, 436)])
	for i in 3:
		var x := 142.0 + i * 98
		for p in [[-26, 434], [-14, 428], [-5, 318 + i * 7], [1, 308 - i * 5], [7, 322], [17, 430], [30, 436]]:
			trace.append(Vector2(x + p[0], p[1]))
	trace.append(Vector2(424, 434))
	c.draw_polyline(trace, red, 4.4, true)
	c.draw_polyline(PackedVector2Array([Vector2(146, 286), Vector2(192, 281), Vector2(238, 286)]), black, 3.0, true)
	c.draw_line(Vector2(146, 278), Vector2(146, 295), black, 3.0, true)
	c.draw_line(Vector2(238, 278), Vector2(238, 295), black, 3.0, true)
	_scrawl(c, "0.7 s", Vector2(162, 270), 22.0, black, 3.0)
	# The dish, and the waves arriving.
	var bowl := PackedVector2Array()
	for i in 13:
		var k := i / 6.0 - 1.0
		bowl.append(Vector2(590, 130) + Vector2(0.86, 0.5) * k * 52 + Vector2(0.5, -0.86) * k * k * 26)
	c.draw_polyline(bowl, black, 4.0, true)
	c.draw_polyline(PackedVector2Array([Vector2(576, 176), Vector2(589, 134), Vector2(606, 177), Vector2(572, 178)]), black, 3.6, true)
	c.draw_line(Vector2(590, 130), Vector2(611, 94), black, 3.0, true)
	for i in 3:
		c.draw_arc(Vector2(720, -14), 60 + i * 17, 1.75, 2.75, 12, red, 3.6, true)


func _draw_fire_sign(c: Control, d: Vector2) -> void:
	var red := Color("a8322a")
	c.draw_rect(Rect2(Vector2.ZERO, d), red)
	c.draw_rect(Rect2(6, 6, d.x - 12, d.y - 12), SIGN_WHITE, false, 2.5)
	# A little extinguisher with flames beside it.
	c.draw_rect(Rect2(50, 58, 34, 76), SIGN_WHITE)
	c.draw_circle(Vector2(67, 58), 17, SIGN_WHITE, true, -1.0, true)
	c.draw_rect(Rect2(61, 32, 12, 12), SIGN_WHITE)
	c.draw_line(Vector2(46, 28), Vector2(76, 34), SIGN_WHITE, 6.0, true)
	c.draw_polyline(PackedVector2Array([Vector2(66, 38), Vector2(40, 42), Vector2(33, 60), Vector2(34, 96)]), SIGN_WHITE, 5.0, true)
	c.draw_colored_polygon(PackedVector2Array([Vector2(112, 134), Vector2(97, 118), Vector2(100, 98), Vector2(110, 104), Vector2(114, 76), Vector2(126, 100),
		Vector2(131, 94), Vector2(133, 116), Vector2(125, 132)]), SIGN_WHITE)
	_centred(c, "FIRE", 168, d.x, 32, SIGN_WHITE)
	_centred(c, "EXTINGUISHER", 192, d.x, 17, SIGN_WHITE)


func _draw_fire_label(c: Control, d: Vector2) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, d), Color("dcd8ca"))
	c.draw_rect(Rect2(0, 0, d.x, 52), Color("2f5d8a"))
	_centred(c, "POWDER", 36, d.x, 30, Color("e4e2d6"))
	for i in 3:
		c.draw_circle(Vector2(30, 80 + i * 36), 13, Color("a8322a"), true, -1.0, true)
		_centred(c, str(i + 1), 86 + i * 36, 26, 18, Color("e4e2d6"), 17)
		_write(c, ["Pull pin", "Aim low", "Squeeze"][i], Vector2(52, 86 + i * 36), 21, PRINT)
	c.draw_rect(Rect2(0, 176, d.x, 53), Color("c5c0ae"))
	_centred(c, "A  B  C", 200, d.x, 22, PRINT)
	_centred(c, "H.R.O.  06/94", 220, d.x, 14, PRINT)


## The notice and the face of the clock share a sheet.
const BACK_SHEET := Vector2i(764, 340)
const SIGN := Rect2(0, 0, 400, 336)
const CLOCK_FACE := Rect2(424, 0, 340, 340)
const SIGN_WHITE := Color("dcd8c8")


func _draw_back_sheet(c: Control) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), SIGN_WHITE)
	_draw_sign(c, SIGN.size)
	c.draw_set_transform(CLOCK_FACE.position)
	_draw_clock(c, CLOCK_FACE.size)
	c.draw_set_transform(Vector2.ZERO)


func _draw_sign(c: Control, d: Vector2) -> void:
	var red := Color("a8322a")
	c.draw_rect(Rect2(4, 4, d.x - 8, d.y - 8), red, false, 7.0)
	c.draw_rect(Rect2(4, 4, d.x - 8, 84), red)
	_centred(c, "QUIET ZONE", 66, d.x, 52, Color("f0ece0"))
	for i in 3:
		_write(c, ["No radios", "No microwave", "Door stays shut"][i], Vector2(28, 136 + i * 52), 37, PRINT)
	# No transmitting: a mast sending waves, struck through.
	var at := Vector2(337, 150)
	c.draw_line(at + Vector2(0, -12), at + Vector2(0, 28), PRINT, 5.0, true)
	c.draw_circle(at + Vector2(0, -12), 5.5, PRINT, true, -1.0, true)
	for r in [14, 24]:
		c.draw_arc(at + Vector2(0, -12), r, -0.7, 0.7, 12, PRINT, 4.0, true)
		c.draw_arc(at + Vector2(0, -12), r, PI - 0.7, PI + 0.7, 12, PRINT, 4.0, true)
	c.draw_arc(at, 38, 0, TAU, 48, red, 8.0, true)
	c.draw_line(at + Vector2(-27, -27), at + Vector2(27, 27), red, 7.0, true)
	c.draw_line(Vector2(28, 266), Vector2(d.x - 28, 266), Color(PRINT, 0.5), 2.0)
	_centred(c, "H.R.O.  RECEIVERS IN USE", 300, d.x, 20, PRINT)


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


func _draw_clock(c: Control, d: Vector2) -> void:
	var o := d * 0.5
	var ink := Color("2a2c2e")
	c.draw_circle(o, 170, Color("dfdccd"))
	c.draw_arc(o, 163, 0, TAU, 90, Color("c3c0b0"), 8.0, true)  # the shade under the rim
	for i in 60:
		var dir := Vector2.from_angle(i * TAU / 60.0)
		c.draw_line(o + dir * (137 if i % 5 == 0 else 146), o + dir * 154, ink, 6.0 if i % 5 == 0 else 2.2, true)
	var font := c.get_theme_default_font()
	for h in range(1, 13):
		var at := o + Vector2.from_angle(h * TAU / 12.0 - PI * 0.5) * 113
		var w := font.get_string_size(str(h), HORIZONTAL_ALIGNMENT_LEFT, -1, 40).x
		_write(c, str(h), at + Vector2(-w * 0.5, 14), 40, ink)
	_centred(c, "CORVAL", o.y + 56, d.x, 15, ink)
	_centred(c, "QUARTZ", o.y + 73, d.x, 12, Color(ink, 0.8))
	# A reflection in the glass.
	c.draw_colored_polygon(PackedVector2Array([o + Vector2(-118, 62), o + Vector2(-130, 26), o + Vector2(26, -130), o + Vector2(62, -118)]), Color(1, 1, 1, 0.10))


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
