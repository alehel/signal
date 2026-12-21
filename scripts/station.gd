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

	_build_mouse()


func _build_mouse() -> void:
	# The mat: cloth on a slab of dark rubber, so its edge shows two layers.
	var mat := Vector3(0.42, TOP, 0.16)
	_mesh(Shapes.loft([[0.2300, 0.200, 0.010, 0.0034], [0.2310, 0.201, 0.010, 0.0028], [0.2310, 0.201, 0.010, 0.0004]], true, false),
		_mat(Color("1f2226")), mat).rotation.x = -PI * 0.5
	_mesh(Shapes.loft([[0.2285, 0.1985, 0.0095, 0.0054], [0.2295, 0.1995, 0.010, 0.0048], [0.2295, 0.1995, 0.010, 0.0034]], true, false),
		_grained(Color("2c4a66"), "carpet", 5.0), mat).rotation.x = -PI * 0.5
	var mouse := Node3D.new()
	add_child(mouse)
	mouse.position = Vector3(0.41, TOP + 0.0056, 0.17)
	mouse.rotation.y = -0.15
	var beige := _mat(BEIGE, 0.5)
	var seam := _mat(Color("6d6552"))
	# The base is a shade darker, with a groove where the two halves of the shell meet.
	_mesh(Shapes.loft([[0.0585, 0.1045, 0.024, 0.0115], [0.0590, 0.105, 0.024, 0.0095], [0.0575, 0.1035, 0.024, 0.0]], false, false),
		_mat(BEIGE_DARK, 0.5), Vector3.ZERO, mouse).rotation.x = -PI * 0.5
	_mesh(Shapes.loft([[0.0575, 0.1035, 0.024, 0.0125], [0.0575, 0.1035, 0.024, 0.0105]], false, false), seam, Vector3.ZERO, mouse).rotation.x = -PI * 0.5
	_mesh(Shapes.loft([[0.0300, 0.070, 0.012, 0.0355, -0.003], [0.0420, 0.084, 0.017, 0.0348, -0.002], [0.0510, 0.094, 0.021, 0.0320, -0.001],
		[0.0565, 0.101, 0.0235, 0.0265], [0.0595, 0.105, 0.0245, 0.0190], [0.0600, 0.106, 0.0245, 0.0122]], true, true, true),
		beige, Vector3.ZERO, mouse).rotation.x = -PI * 0.5
	# The gaps around the buttons follow the shell down over its front and sides.
	_mesh(Shapes.tube([Vector3(0, 0.0353, -0.005), Vector3(0, 0.0353, -0.031), Vector3(0, 0.0345, -0.040), Vector3(0, 0.0318, -0.0460), Vector3(0, 0.0265, -0.0505),
		Vector3(0, 0.0190, -0.0525), Vector3(0, 0.0130, -0.0530)], 0.0007, 2, 4), seam, Vector3.ZERO, mouse)
	_mesh(Shapes.tube([Vector3(-0.0298, 0.0190, -0.005), Vector3(-0.0283, 0.0265, -0.005), Vector3(-0.0255, 0.0320, -0.005), Vector3(-0.0210, 0.0346, -0.005), Vector3(-0.0150, 0.0353, -0.005),
		Vector3(0.0150, 0.0353, -0.005), Vector3(0.0210, 0.0346, -0.005), Vector3(0.0255, 0.0320, -0.005), Vector3(0.0283, 0.0265, -0.005), Vector3(0.0298, 0.0190, -0.005)], 0.0007, 2, 4),
		seam, Vector3.ZERO, mouse)
	# The cord leaves through a ribbed sleeve, which keeps it from breaking.
	var sleeve := []
	for i in 5:
		sleeve.append_array([[0.0040 - i * 0.0003, i * 0.0032], [0.0040 - i * 0.0003, i * 0.0032 + 0.0022], [0.0030 - i * 0.0002, i * 0.0032 + 0.0024], [0.0030 - i * 0.0002, i * 0.0032 + 0.0032]])
	_mesh(Shapes.turned(sleeve, 12), _mat(BEIGE_DARK, 0.5), Vector3(0, 0.0115, -0.0515), mouse).rotation.x = -PI * 0.5
	var exit := mouse.transform * Vector3(0, 0.0115, -0.062)
	_mesh(Shapes.tube([exit, mouse.transform * Vector3(0, 0.0100, -0.075), Vector3(0.432, TOP + 0.0092, 0.075), Vector3(0.424, TOP + 0.0052, 0.035), Vector3(0.36, TOP + 0.003, -0.02),
		Vector3(0.36, TOP + 0.003, -0.3), Vector3(0.2, TOP + 0.003, -0.61)], 0.0026, 8, 8), _mat(BEIGE_DARK, 0.5))
	_shadow(Vector2(0.11, 0.15), Vector3(0.41, 0.0052, 0.17))
	_shadow(Vector2(0.27, 0.24), mat - Vector3(0, TOP, 0))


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
	# Everything printed or written on the small things is on one sheet.
	var sheet := _drawn(DESK_SHEET, _draw_desk_sheet)
	_build_mug(sheet)
	_build_printout(sheet)
	_build_manuals(sheet)
	_build_notebook(sheet)
	_build_floppies(sheet)
	_build_calculator(sheet)
	_build_pens()
	_build_lamp()
	# A cactus on the window sill.
	_mesh(Shapes.lathe([[0.03, 0.0], [0.042, 0.06], [0.046, 0.06], [0.046, 0.07], [0.036, 0.068]]), _mat(Color("a65a3a")), Vector3(0.62, 1.38, -0.66))
	_mesh(Shapes.lathe([[0.024, 0.06], [0.034, 0.09], [0.034, 0.14], [0.022, 0.175], [0.0, 0.185]], 10), _mat(Color("4e7a4a")), Vector3(0.62, 1.38, -0.66))


## Something of its own that stands along `up`, with its X axis turned towards `side`.
func _stand(at: Vector3, up: Vector3, side := Vector3.RIGHT) -> Node3D:
	var node := Node3D.new()
	add_child(node)
	var y := up.normalized()
	var x := (side - y * side.dot(y)).normalized()
	node.transform = Transform3D(Basis(x, y, x.cross(y)), at)
	return node


## The place of `cut` (pixels) on the sheet for the desk, as fractions.
func _desk_cut(cut: Rect2) -> Rect2:
	return Rect2(cut.position / Vector2(DESK_SHEET), cut.size / Vector2(DESK_SHEET))


func _build_mug(sheet: Material) -> void:
	var at := Vector3(-0.36, TOP, 0.17)
	var glaze := _mat(Color("a8452f"), 0.3)
	_mesh(Shapes.turned([[0.0300, 0.0030], [0.0305, 0.0], [0.0325, 0.0], [0.0330, 0.0030], [0.0360, 0.0050], [0.0382, 0.0085], [0.0390, 0.014],
		[0.0390, 0.0885], [0.0394, 0.0915], [0.0390, 0.0935], [0.0377, 0.0945], [0.0364, 0.0935], [0.0358, 0.0910], [0.0352, 0.0860], [0.0350, 0.070]], 36), glaze, at)
	# Unglazed clay where it stands on the desk.
	_mesh(Shapes.turned([[0.0328, 0.0002], [0.0332, 0.0030]], 32), _mat(Color("b08a6a")), at)
	# Coffee creeps up the wall a little, and is paler where it is thin.
	_mesh(Shapes.turned([[0.0352, 0.0790], [0.0344, 0.0781], [0.0330, 0.0778]], 36), _mat(Color("4a2712"), 0.25), at)
	_mesh(Shapes.turned([[0.0330, 0.0778], [0.0, 0.0778]], 36), _mat(Color("1d100a"), 0.25), at)
	# The handle is a flat strap that widens where it joins the body.
	var ear := Node3D.new()
	add_child(ear)
	ear.position = at
	ear.rotation.y = -0.14
	ear.scale = Vector3(1, 1, 1.6)
	_mesh(Shapes.tube([Vector3(0.0375, 0.0755, 0), Vector3(0.0480, 0.0775, 0), Vector3(0.0610, 0.0735, 0), Vector3(0.0680, 0.0600, 0), Vector3(0.0660, 0.0440, 0),
		Vector3(0.0560, 0.0300, 0), Vector3(0.0450, 0.0235, 0), Vector3(0.0370, 0.0215, 0)], 0.0044, 4, 10), glaze, Vector3.ZERO, ear)
	for end in [[0.0755, 0.12], [0.0215, 0.24]]:
		_mesh(Shapes.turned([[0.0086, -0.0010], [0.0066, 0.0012], [0.0054, 0.0040], [0.0047, 0.0080], [0.0043, 0.0130]], 12), glaze, Vector3(0.0375, end[0], 0), ear).rotation.z = -PI * 0.5 + end[1]
	# The observatory's badge, wrapped around the side.
	var wrap := func(p: Vector2) -> Vector3:
		var a := 1.12 - (p.x - 0.5) * 1.05
		return Vector3(cos(a) * 0.0393, 0.0705 - p.y * 0.041, sin(a) * 0.0393)
	_mesh(Shapes.printed(wrap, Vector2i(10, 10), _desk_cut(Rect2(590, 584, 170, 170)), true), sheet, at)
	_shadow(Vector2(0.15, 0.15), Vector3(-0.36, 0, 0.17))

	# The ring it left where it stood before: darkest at its rim, and not quite closed.
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var uvs := PackedVector2Array()
	var steps := 48
	for i in steps:
		for lane in 3:
			for c: Vector2i in [Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(0, 0), Vector2i(1, 1), Vector2i(1, 0)]:
				var a := (i + c.x) % steps * TAU / steps
				var thick := 1.0 + 0.45 * sin(a * 2.0 + 0.6) + 0.2 * sin(a * 5.0)
				var r: float = 0.0325 + [-0.0070, -0.0014, 0.0006, 0.0024][lane + c.y] * thick
				verts.append(Vector3(cos(a) * r, 0, sin(a) * r))
				normals.append(Vector3.UP)
				var strength := clampf(0.62 + 0.35 * sin(a + 2.2) + 0.15 * sin(a * 3.0), 0.12, 1.0)
				colors.append(Color(1, 1, 1, [0.0, 0.42, 0.85, 0.0][lane + c.y] * strength))
				uvs.append(Vector2(0.5, 0.5))
	var stain := []
	stain.resize(Mesh.ARRAY_MAX)
	stain[Mesh.ARRAY_VERTEX] = verts
	stain[Mesh.ARRAY_NORMAL] = normals
	stain[Mesh.ARRAY_COLOR] = colors
	stain[Mesh.ARRAY_TEX_UV] = uvs
	_mesh(stain, _blob, Vector3(-0.29, TOP + 0.0012, 0.235))


## Fan-fold paper with something circled in red, half under the lamp.
func _build_printout(sheet: Material) -> void:
	var stack := Node3D.new()
	add_child(stack)
	stack.position = Vector3(-0.92, TOP, 0.04)
	stack.rotation.y = 0.2
	# Toned down, since the lamp is right above it.
	var tones := [_mat(LAMP_PAPER), _mat(LAMP_PAPER.darkened(0.18))]
	for i in 9:
		var leaf := _box(Vector3(0.300, 0.0017, 0.240), Vector3([0.0, 0.0012, -0.0008][i % 3], 0.0010 + i * 0.0021, [0.0008, -0.0008][i % 2]), tones[i % 2], stack, 0.0007)
		leaf.rotation.y = [-0.05, -0.04, -0.032, -0.02, -0.022, -0.012, -0.004, 0.003, 0.0][i]
	# The top page has been pulled up and read, so it doesn't lie quite flat.
	var page := func(p: Vector2) -> Vector3:
		var lift := 0.0200 + 0.013 * pow(p.y, 3.0) * (0.45 + 0.55 * p.x) + 0.0016 * sin(p.y * 7.0)
		return Vector3((p.x - 0.5) * 0.3, lift, (p.y - 0.5) * 0.24)
	_mesh(Shapes.printed(page, Vector2i(4, 14), _desk_cut(Rect2(0, 0, 720, 576))), sheet, Vector3.ZERO, stack)
	var under := func(p: Vector2) -> Vector3:
		return page.call(Vector2(1.0 - p.x, p.y)) - Vector3(0, 0.0004, 0)
	_mesh(Shapes.printed(under, Vector2i(4, 14), Rect2()), tones[1], Vector3.ZERO, stack)
	_shadow(Vector2(0.46, 0.4), Vector3(-0.92, 0, 0.04))


## Two books with their spines towards you, and the computer's guide on top.
func _build_manuals(sheet: StandardMaterial3D) -> void:
	var pile := Node3D.new()
	add_child(pile)
	pile.position = Vector3(0.64, TOP, -0.2)
	pile.rotation.y = deg_to_rad(-14)
	var paper := _mat(DESK_PAPER)
	var gap := _mat(DESK_PAPER.darkened(0.3))
	var y := 0.0008
	# [colour, thickness, turn, height of the book, depth, place of the spine on the sheet]
	for b in [[BOOK_RED, 0.036, 0.05, 0.236, 0.172, Rect2(348, 750, 472, 58)], [BOOK_CREAM, 0.023, -0.09, 0.226, 0.162, Rect2(348, 818, 472, 34)]]:
		var book := Node3D.new()
		pile.add_child(book)
		book.position.y = y
		book.rotation.y = b[2]
		var cloth := _mat(b[0])
		var t: float = b[1]
		for v in [0.0014, t - 0.0014]:
			_box(Vector3(b[3], 0.0028, b[4]), Vector3(0, v, 0), cloth, book, 0.0008)
		# The pages stop short of the covers, and show as a bundle with fine lines in it.
		_box(Vector3(b[3] - 0.008, t - 0.0056, b[4] - 0.008), Vector3(0, t * 0.5, 0), paper, book, 0.0)
		for i in 4:
			_box(Vector3(b[3] - 0.0074, 0.0005, b[4] - 0.0074), Vector3(0, 0.0028 + (t - 0.0056) * (i + 1) / 5.0, 0), gap, book, 0.0)
		# A rounded spine, with the groove of the hinge behind it.
		_mesh(Shapes.loft([[t * 0.72, b[3], 0.001, 0.0040], [t * 0.90, b[3], 0.001, 0.0026], [t, b[3], 0.001, 0.0], [t, b[3], 0.001, -0.0060], [t * 0.9, b[3], 0.001, -0.0062]], true, true, true),
			cloth, Vector3(0, t * 0.5, b[4] * 0.5), book).rotation.z = PI * 0.5
		_box(Vector3(b[3] - 0.002, 0.0004, 0.0016), Vector3(0, t, b[4] * 0.5 - 0.0095), _mat((b[0] as Color).darkened(0.35)), book, 0.0)
		var face := Node3D.new()
		book.add_child(face)
		face.position = Vector3(0, t * 0.5, b[4] * 0.5 + 0.0045)
		face.rotation.x = PI * 0.5
		_sticker(Vector2(b[3] - 0.004, t * 0.68), Vector3.ZERO, sheet, b[5], face, DESK_SHEET)
		y += t + 0.0004
	# A strip of paper marks a page in the middle book.
	_box(Vector3(0.014, 0.0006, 0.05), Vector3(0.127, y - 0.012, -0.03), _mat(Color("b98a3c")), pile, 0.0).rotation = Vector3(0, PI * 0.5 - 0.09, 0.1)

	# The guide: a paperback, with its cover up. One corner has been bent by use.
	var guide := Node3D.new()
	pile.add_child(guide)
	guide.position.y = y
	guide.rotation.y = 0.10
	var d := Vector3(0.172, 0.021, 0.222)
	var blue := _mat(BOOK_BLUE)
	_box(Vector3(d.x, 0.0010, d.z), Vector3(0, 0.0005, 0), blue, guide, 0.0)
	_box(Vector3(d.x - 0.002, d.y - 0.0026, d.z - 0.0016), Vector3(0.0006, d.y * 0.5, 0), paper, guide, 0.0)
	for i in 5:
		_box(Vector3(d.x - 0.0016, 0.0005, d.z - 0.0010), Vector3(0.0006, 0.003 + i * 0.0036, 0), gap, guide, 0.0)
	_box(Vector3(0.0014, d.y, d.z), Vector3(-d.x * 0.5, d.y * 0.5, 0), blue, guide, 0.0004)
	var cover := func(p: Vector2) -> Vector3:
		var curl := maxf(0.0, p.x + p.y - 1.62)
		return Vector3((p.x - 0.5) * d.x, d.y + 0.0004 + curl * curl * 0.085 + 0.0012 * p.x * p.x, (p.y - 0.5) * d.z)
	_mesh(Shapes.printed(cover, Vector2i(10, 12), _desk_cut(Rect2(728, 0, 360, 464))), sheet, Vector3.ZERO, guide)
	var inside := func(p: Vector2) -> Vector3:
		return cover.call(Vector2(1.0 - p.x, p.y)) - Vector3(0, 0.0008, 0)
	_mesh(Shapes.printed(inside, Vector2i(10, 12), Rect2()), paper, Vector3.ZERO, guide)
	# Flags stuck to pages worth finding again.
	for i in 3:
		_box(Vector3(0.012, 0.0004, 0.008), Vector3(d.x * 0.5 + 0.003, d.y - 0.004 - i * 0.003, -0.07 + i * 0.021), _mat([Color("c9b154"), Color("b5604a"), Color("6f9a72")][i]), guide, 0.0)
	_shadow(Vector2(0.38, 0.33), Vector3(0.64, 0, -0.2))


## A wire-bound notebook, open at tonight's notes, with a pen on it.
func _build_notebook(sheet: Material) -> void:
	var book := Node3D.new()
	add_child(book)
	book.position = Vector3(0.925, TOP, -0.27)
	book.rotation.y = deg_to_rad(-20)
	_mesh(Shapes.loft([[0.150, 0.210, 0.006, 0.0014], [0.150, 0.210, 0.006, 0.0002]], true, false), _mat(Color("5b4a36")), Vector3.ZERO, book).rotation.x = -PI * 0.5
	for i in 3:
		_box(Vector3(0.145, 0.0014, 0.204), Vector3(0.0004 * i, 0.0024 + i * 0.0018, 0.0003 * (i % 2)), _mat(DESK_PAPER.darkened(0.12 * (i % 2))), book, 0.0004)
	var page := func(p: Vector2) -> Vector3:
		return Vector3((p.x - 0.5) * 0.145, 0.0074 + 0.003 * pow(maxf(p.x + p.y - 1.0, 0.0), 2.0), (p.y - 0.5) * 0.204)
	_mesh(Shapes.printed(page, Vector2i(6, 8), _desk_cut(Rect2(0, 584, 340, 470))), sheet, Vector3.ZERO, book)
	# The wire goes through holes along the top.
	var wire := _mat(Color("8e9090"), 0.25)
	for i in 17:
		var loop := []
		for k in 7:
			var a := k * TAU / 6.0
			loop.append(Vector3(sin(a * 0.5) * 0.0006, 0.0045 + sin(a) * 0.0058, cos(a) * 0.0062))
		_mesh(Shapes.tube(loop, 0.00055, 1, 4), wire, Vector3(-0.064 + i * 0.008, 0.0012, -0.1010), book)
	_shadow(Vector2(0.20, 0.27), Vector3(0.925, 0, -0.27))
	var from := book.transform * Vector3(0.085, 0.0115, 0.075)
	_clicker(_stand(from, book.transform * Vector3(0.028, 0.0125, -0.055) - from, Vector3.DOWN), _mat(Color("23262b"), 0.4))


## Floppy disks: three in a pile and one with its back up, which shows the hub.
func _build_floppies(sheet: StandardMaterial3D) -> void:
	var pile := Vector3(0.655, TOP, 0.045)
	var slate := Color("2b2e34")
	for i in 3:
		_floppy(pile + Vector3([0.004, -0.003, 0.0][i], 0.0004 + i * 0.0037, [0.002, -0.002, 0.0][i]), [0.42, -0.3, 0.12][i], [slate, Color("355a7c"), Color("8f3a32")][i], sheet, false)
	_floppy(pile + Vector3(0.115, 0.0004, 0.012), -0.5, slate, sheet, true)
	_shadow(Vector2(0.16, 0.16), Vector3(pile.x, 0, pile.z))
	_shadow(Vector2(0.14, 0.14), Vector3(pile.x + 0.115, 0, pile.z + 0.012))


## One 3.5-inch disk, 90 by 94 mm, with its shutter away from you.
func _floppy(at: Vector3, turn: float, c: Color, sheet: StandardMaterial3D, over: bool) -> void:
	var f := Node3D.new()
	add_child(f)
	f.position = at
	f.rotation.y = turn
	var shell := _mat(c, 0.5)
	var dark := _mat(c.darkened(0.45), 0.5)
	var steel := _mat(Color("a4a6a6"), 0.25)
	_mesh(Shapes.loft([[0.0888, 0.0928, 0.0022, 0.0033], [0.0900, 0.0940, 0.0026, 0.0027], [0.0900, 0.0940, 0.0026, 0.0006], [0.0888, 0.0928, 0.0022, 0.0]], true, false),
		shell, Vector3.ZERO, f).rotation.x = -PI * 0.5
	# The shutter slides in a shallow track, and has a window that lines up with the disk.
	_box(Vector3(0.062, 0.0004, 0.030), Vector3(0.004, 0.0033, -0.0318), dark, f, 0.0)
	_box(Vector3(0.049, 0.0040, 0.0300), Vector3(-0.002 if over else 0.002, 0.00175, -0.0322), steel, f, 0.0005)
	_box(Vector3(0.0105, 0.0004, 0.0215), Vector3(0.012, 0.0037, -0.0320), _mat(BLACK), f, 0.0)
	# The hole for write protection has its tab shut; the one opposite says it is high density.
	for x in [-0.0395, 0.0395]:
		_box(Vector3(0.0042, 0.0004, 0.0046), Vector3(x, 0.0033, 0.0405), _mat(BLACK), f, 0.0)
	_box(Vector3(0.0034, 0.0004, 0.0024), Vector3(-0.0395, 0.0036, 0.0412), dark, f, 0.0)
	if over:
		# The steel hub, with the hole and slot that the drive grips.
		_mesh(Shapes.turned([[0.0148, 0.0], [0.0148, 0.0004], [0.0134, 0.0004], [0.0134, 0.0001]], 28), dark, Vector3(0, 0.0032, 0.0040), f)
		_mesh(Shapes.turned([[0.0126, 0.0], [0.0122, 0.0006], [0.0, 0.0006]], 28), steel, Vector3(0, 0.0032, 0.0040), f)
		_box(Vector3(0.0040, 0.0004, 0.0040), Vector3(0, 0.0038, 0.0040), _mat(BLACK), f, 0.0)
		_box(Vector3(0.0060, 0.0004, 0.0026), Vector3(0.0055, 0.0038, 0.0085), _mat(BLACK), f, 0.0).rotation.y = -0.6
	else:
		_box(Vector3(0.0715, 0.0004, 0.0485), Vector3(0, 0.0033, 0.0205), dark, f, 0.0)
		_sticker(Vector2(0.070, 0.047), Vector3(0, 0.0038, 0.0205), sheet, Rect2(348, 584, 234, 158), f, DESK_SHEET)


func _build_calculator(sheet: StandardMaterial3D) -> void:
	var calc := Node3D.new()
	add_child(calc)
	calc.position = Vector3(0.93, TOP, 0.10)
	calc.rotation.y = -0.3
	var body := Node3D.new()
	calc.add_child(body)
	body.rotation.x = 0.035  # It stands on two feet at the back.
	body.position.y = 0.0032
	var black := _mat(BLACK, 0.4)
	_mesh(Shapes.loft([[0.0740, 0.1340, 0.0055, 0.0112], [0.0775, 0.1375, 0.0065, 0.0100], [0.0785, 0.1385, 0.0070, 0.0060], [0.0785, 0.1385, 0.0070, 0.0054]], true, false),
		_mat(Color("3a3f46"), 0.5), Vector3.ZERO, body).rotation.x = -PI * 0.5
	_mesh(Shapes.loft([[0.0778, 0.1378, 0.0070, 0.0054], [0.0760, 0.1360, 0.0070, 0.0004]], false, false), _mat(Color("23262a"), 0.5), Vector3.ZERO, body).rotation.x = -PI * 0.5
	for x in [-0.028, 0.028]:
		_cylinder(0.004, 0.004, Vector3(x, 0.0018, -0.056), black, calc, -1.0, 10)
	var y := 0.0112
	# A brushed plate with the maker's name, the solar cells, and the display under a lens.
	_box(Vector3(0.0685, 0.0006, 0.0425), Vector3(0, y, -0.0425), black, body, 0.0)
	_sticker(Vector2(0.0665, 0.0095), Vector3(0, y + 0.0008, -0.0575), sheet, Rect2(548, 962, 240, 34), body, DESK_SHEET)
	_box(Vector3(0.0660, 0.0016, 0.0240), Vector3(0, y + 0.0004, -0.0375), _mat(Color("16181a"), 0.25), body, 0.0)
	_sticker(Vector2(0.0600, 0.0175), Vector3(0, y + 0.0016, -0.0372), sheet, Rect2(548, 870, 240, 70), body, DESK_SHEET)
	for i in 20:
		var column := i % 4
		var row := i / 4
		var at := Vector3(-0.0246 + column * 0.0164, y + 0.0012, -0.0125 + row * 0.0162)
		_box(Vector3(0.0136, 0.0010, 0.0118), at - Vector3(0, 0.0010, 0), black, body, 0.0)
		var key := KEY_RUST if i == 0 else (KEY_SLATE if column == 3 else KEY_STONE)
		_box(Vector3(0.0126, 0.0040, 0.0108), at, _mat(key, 0.5), body, 0.0011)
		_sticker(Vector2(0.0102, 0.0084), at + Vector3(0, 0.0022, 0), sheet, Rect2(350 + column * 48, 872 + row * 40, 44, 36), body, DESK_SHEET)
	_shadow(Vector2(0.14, 0.2), Vector3(0.93, 0, 0.10))


## A cup with pens and pencils, a pencil left on the desk, an eraser and paper clips.
func _build_pens() -> void:
	var cup := Vector3(-0.51, TOP, -0.3)
	var navy := _mat(Color("2b3b52"), 0.4)
	_mesh(Shapes.turned([[0.0300, 0.0], [0.0318, 0.0008], [0.0325, 0.0030], [0.0338, 0.0940], [0.0346, 0.0955], [0.0348, 0.0975], [0.0340, 0.0992], [0.0326, 0.0994],
		[0.0316, 0.0982], [0.0312, 0.0950], [0.0298, 0.0040], [0.0, 0.0040]], 30), navy, cup)
	for v in [0.012, 0.086]:
		_mesh(Shapes.turned([[0.0325, v - 0.002], [0.0341, v - 0.0008], [0.0341, v + 0.0008], [0.0325, v + 0.002]], 30), _mat(Color("40536e"), 0.4), cup)
	_shadow(Vector2(0.13, 0.13), Vector3(cup.x, 0, cup.z))
	for i in 7:
		var a: float = [0.5, 1.45, 2.5, 3.4, 4.2, 5.0, 5.85][i]
		var out := Vector3(cos(a), 0, sin(a))
		var foot := cup + Vector3(0, 0.0055, 0) - out * 0.016
		var pen := _stand(foot, cup + Vector3(0, 0.0975, 0) + out * 0.0265 - foot, out.cross(Vector3.UP))
		match i:
			0: _pencil(pen, Color("c79a33"), 0.158, true)
			1: _stick_pen(pen, Color("8f3a32"))
			2: _clicker(pen, _mat(Color("23262b"), 0.4))
			3: _pencil(pen, Color("3d6650"), 0.176, false)
			4: _ruler(pen)
			5: _stick_pen(pen, Color("355a7c"))
			6: _pencil(pen, Color("c79a33"), 0.172, false)
	var from := Vector3(-0.625, TOP + 0.0034, 0.258)
	_pencil(_stand(from, Vector3(0.988, 0, -0.10), Vector3(0, 1, 0)), Color("c79a33"), 0.166, true)
	_quad(Vector2(0.18, 0.018), Vector3(-0.54, TOP + 0.0014, 0.250), _blob).rotation = Vector3(-PI * 0.5, 0.10, 0)

	# An eraser in its paper sleeve, worn round at one end.
	var rubber := Node3D.new()
	add_child(rubber)
	rubber.position = Vector3(-0.695, TOP, 0.222)
	rubber.rotation.y = 0.5
	_mesh(Shapes.loft([[0.0150, 0.0060, 0.0026, 0.0250], [0.0190, 0.0095, 0.0036, 0.0235], [0.0205, 0.0112, 0.0026, 0.0200], [0.0205, 0.0112, 0.0012, -0.0200], [0.0195, 0.0102, 0.0012, -0.0208]], true, true, true),
		_mat(Color("8c8a84")), Vector3(0, 0.0058, 0), rubber)
	for part in [[0.0216, 0.0195, -0.0072, Color("3a5673")], [0.0219, 0.0060, -0.0072, Color("85827a")]]:
		_box(Vector3(part[0], part[0] * 0.565, part[1] + 0.008), Vector3(0, 0.0062, part[2]), _mat(part[3], 0.6), rubber, 0.0006)
	_shadow(Vector2(0.045, 0.065), Vector3(-0.695, 0, 0.222))
	# Paper clips by the computer.
	var wire := []
	for p in [[-6, 2.2], [8, 2.2], [10.5, 0], [8, -2.2], [-10, -2.2], [-13.5, 0.9], [-10, 4], [10, 4], [14, 0.5], [10, -3.4], [-3, -3.4]]:
		wire.append(Vector3(p[0], 0, p[1]) * 0.00105)
	for clip in [[-0.352, -0.150, 0.5], [-0.372, -0.178, 1.9], [-0.336, -0.186, -0.5]]:
		_mesh(Shapes.tube(wire, 0.0006, 2, 5), _mat(Color("a4a6a6"), 0.25), Vector3(clip[0], TOP + 0.0014, clip[1])).rotation.y = clip[2]


## A wooden pencil along Y. `point` puts the sharpened end up, instead of the eraser.
func _pencil(p: Node3D, c: Color, length: float, point: bool) -> void:
	var one := Node3D.new()
	p.add_child(one)
	if not point:
		one.rotation.x = PI
		one.position.y = length
	var paint := _mat(c, 0.5)
	_mesh(Shapes.turned([[0.0039, 0.016], [0.0039, length - 0.0185]], 6, true), paint, Vector3.ZERO, one)
	# Sharpening cuts deeper into the flats than the corners, so the paint ends in a collar.
	_mesh(Shapes.turned([[0.0039, length - 0.0185], [0.0034, length - 0.0170]], 6, true), paint, Vector3.ZERO, one)
	_mesh(Shapes.turned([[0.0034, length - 0.0172], [0.0010, length - 0.0035]], 14), _mat(Color("c9a274")), Vector3.ZERO, one)
	_mesh(Shapes.turned([[0.0010, length - 0.0035], [0.0003, length]], 8), _mat(Color("2a2a2c"), 0.4), Vector3.ZERO, one)
	var band := [[0.0036, 0.0055]]
	for y in [0.0070, 0.0135]:
		band.append_array([[0.0040, y], [0.0040, y + 0.0007], [0.0037, y + 0.0011]])
	band.append([0.0040, 0.0168])
	_mesh(Shapes.turned(band, 12), _mat(Color("a4a6a6"), 0.25), Vector3.ZERO, one)
	_mesh(Shapes.turned([[0.0, 0.0], [0.0022, 0.0003], [0.0032, 0.0014], [0.0034, 0.0060]], 14), _mat(Color("b8766c")), Vector3.ZERO, one)


## A cheap ballpoint with its cap on, cap up.
func _stick_pen(p: Node3D, c: Color) -> void:
	_mesh(Shapes.turned([[0.0016, 0.0], [0.0040, 0.006], [0.0040, 0.110]], 6, true), _mat(Color("c9c5b5"), 0.4), Vector3.ZERO, p)
	var cap := _mat(c, 0.4)
	_mesh(Shapes.turned([[0.0046, 0.096], [0.0049, 0.0970], [0.0049, 0.1000], [0.0046, 0.1010], [0.0043, 0.1440], [0.0036, 0.1500], [0.0024, 0.1520], [0.0, 0.1525]], 14), cap, Vector3.ZERO, p)
	_box(Vector3(0.0034, 0.0026, 0.0040), Vector3(0, 0.1470, 0.0055), cap, p, 0.0005)
	_box(Vector3(0.0034, 0.0380, 0.0014), Vector3(0, 0.1295, 0.0071), cap, p, 0.0006)


## A retractable ballpoint, button up.
func _clicker(p: Node3D, barrel: Material) -> void:
	var steel := _mat(Color("a4a6a6"), 0.25)
	_mesh(Shapes.turned([[0.0008, 0.0], [0.0012, 0.003], [0.0030, 0.011]], 14), steel, Vector3.ZERO, p)
	_mesh(Shapes.turned([[0.0034, 0.011], [0.0044, 0.022], [0.0047, 0.045], [0.0046, 0.072]], 16), barrel, Vector3.ZERO, p)
	_mesh(Shapes.turned([[0.0050, 0.072], [0.0050, 0.0755]], 16), steel, Vector3.ZERO, p)
	_mesh(Shapes.turned([[0.0046, 0.0755], [0.0046, 0.124], [0.0038, 0.1275], [0.0022, 0.1280]], 16), barrel, Vector3.ZERO, p)
	_mesh(Shapes.turned([[0.0021, 0.127], [0.0021, 0.1360], [0.0016, 0.1370], [0.0, 0.1372]], 12), steel, Vector3.ZERO, p)
	_box(Vector3(0.0036, 0.0020, 0.0040), Vector3(0, 0.1210, 0.0050), steel, p, 0.0004)
	_box(Vector3(0.0036, 0.0400, 0.0010), Vector3(0, 0.1020, 0.0066), steel, p, 0.0004)


## A short steel rule.
func _ruler(p: Node3D) -> void:
	_box(Vector3(0.0190, 0.1650, 0.0009), Vector3(0, 0.0825, 0), _mat(Color("8e9090"), 0.4), p, 0.0002)
	for i in 15:
		var long := 0.0075 if i % 5 == 0 else 0.0045
		for side in [-1.0, 1.0]:
			_box(Vector3(long, 0.0006, 0.0002), Vector3(0.0092 - long * 0.5, 0.162 - i * 0.005, side * 0.0005), _mat(BLACK), p, 0.0)


## A spring-balanced lamp: a heavy base, two arms and an enamel shade.
func _build_lamp() -> void:
	var enamel := _mat(Color("2a5548"), 0.35)
	var shadow := _mat(Color("1d3f36"), 0.35)
	var steel := _mat(Color("a4a6a6"), 0.25)
	var base := Vector3(-0.95, TOP, -0.35)
	var foot := base + Vector3(0, 0.066, 0)
	var elbow := Vector3(-1.04, 1.1, -0.38)
	var neck := Vector3(-0.8, 1.31, -0.24)
	# Both arms bend in one plane; `side` points out of it, away from you.
	var side := (elbow - foot).cross(neck - elbow).normalized()
	_mesh(Shapes.turned([[0.0820, 0.0], [0.0820, 0.0030]], 36), _mat(BLACK), base)
	_mesh(Shapes.turned([[0.0830, 0.0026], [0.0866, 0.0034], [0.0880, 0.0056], [0.0880, 0.0130], [0.0870, 0.0165], [0.0838, 0.0195], [0.0780, 0.0214],
		[0.0600, 0.0238], [0.0360, 0.0262], [0.0260, 0.0285], [0.0215, 0.0320], [0.0200, 0.0370], [0.0196, 0.0410], [0.0184, 0.0425], [0.0, 0.0425]], 36), enamel, base)
	# A steel collar, which the whole lamp turns on, and the fork that holds the arm.
	_mesh(Shapes.turned([[0.0140, 0.0420], [0.0140, 0.0470], [0.0130, 0.0480], [0.0090, 0.0482], [0.0090, 0.0600]], 24), steel, base)
	_lamp_joint(foot + Vector3(0, 0.004, 0), Vector3.UP, side, shadow, steel, true)
	_lamp_arm(foot, elbow, side, enamel, steel, 0.030)
	_lamp_joint(elbow, neck - foot, side, shadow, steel, true)
	_lamp_arm(elbow, neck, side, enamel, steel, 0.034)

	# The shade. Its axis runs from the middle of its mouth to the end of the arm.
	var mouth := Vector3(-0.735, 1.195, -0.17)
	var shade := _stand(mouth, neck - mouth, side)
	var reach := mouth.distance_to(neck)
	_lamp_joint(neck, neck - mouth, side, shadow, steel, false)
	_mesh(Shapes.turned([[0.0862, 0.0], [0.0842, 0.012], [0.0796, 0.028], [0.0720, 0.045], [0.0610, 0.061], [0.0490, 0.0745], [0.0395, 0.0850], [0.0338, 0.0935], [0.0318, 0.1010],
		[0.0300, 0.1020], [0.0300, 0.1270], [0.0288, 0.1310], [0.0250, 0.1335], [0.0100, 0.1350], [0.0, 0.1350]], 36), enamel, Vector3.ZERO, shade)
	_mesh(Shapes.turned([[0.0300, 0.1005], [0.0326, 0.1012], [0.0326, 0.1034], [0.0300, 0.1042]], 36), shadow, Vector3.ZERO, shade)
	# The lip is rolled over a wire.
	var lip := []
	for i in 7:
		var a := i * TAU / 6.0
		lip.append([0.0866 + sin(a) * 0.0019, 0.0002 - cos(a) * 0.0019])
	_mesh(Shapes.turned(lip, 36), enamel, Vector3.ZERO, shade)
	_cylinder(0.0075, reach - 0.138, Vector3(0, (reach + 0.132) * 0.5, 0), steel, shade, -1.0, 16)
	for i in 14:
		var a := i * TAU / 14.0
		_box(Vector3(0.0028, 0.0150, 0.0010), Vector3(sin(a) * 0.0300, 0.1155, cos(a) * 0.0300), _mat(BLACK), shade, 0.0).rotation.y = a
	# A switch to turn, on top.
	_mesh(Shapes.turned([[0.0060, 0.0], [0.0060, 0.0020], [0.0044, 0.0022], [0.0040, 0.0100], [0.0032, 0.0108], [0.0, 0.0108]], 14), _mat(BLACK, 0.4), Vector3(-0.0175, 0.1340, 0.0), shade)

	var liner := _glow(Color("ffcf90"))
	liner.emission_energy_multiplier = 0.55
	_mesh(Shapes.turned([[0.0, 0.0900], [0.0300, 0.0900], [0.0372, 0.0845], [0.0468, 0.0738], [0.0590, 0.0600], [0.0702, 0.0440], [0.0780, 0.0274], [0.0828, 0.0114], [0.0852, 0.0002]], 36),
		liner, Vector3.ZERO, shade)
	# The bulb hangs from a brass cap in a black holder.
	var glass := []
	for i in 10:
		var a := i * 0.253
		glass.append([sin(a) * 0.0287, 0.0197 - cos(a) * 0.0287])
	glass.append_array([[0.0180, 0.0480], [0.0150, 0.0540], [0.0132, 0.0600]])
	_mesh(Shapes.turned(glass, 28), _glow(Color("fff0d0")), Vector3.ZERO, shade)
	var thread := []
	for i in 3:
		thread.append_array([[0.0122, 0.0595 + i * 0.0040], [0.0134, 0.0610 + i * 0.0040], [0.0134, 0.0618 + i * 0.0040]])
	_mesh(Shapes.turned(thread, 12), _mat(Color("a8894e"), 0.25), Vector3.ZERO, shade)
	_mesh(Shapes.turned([[0.0130, 0.0720], [0.0180, 0.0720], [0.0190, 0.0740], [0.0190, 0.0920]], 24), _mat(BLACK, 0.4), Vector3.ZERO, shade)

	# The flex follows the arms down, with slack at the joints, and goes off behind the desk.
	var black := _mat(BLACK, 0.6)
	var off := side * 0.017
	var cap: Vector3 = shade.transform * Vector3(0.016, 0.1330, -0.012)
	_mesh(Shapes.tube([cap, cap + Vector3(-0.012, 0.022, -0.012), neck + (elbow - neck) * 0.16 + off, elbow + (neck - elbow) * 0.22 + off, elbow + off * 1.2 + Vector3(-0.034, 0.004, -0.015),
		elbow + (foot - elbow) * 0.25 + off, foot + (elbow - foot) * 0.25 + off, base + Vector3(0.012, 0.040, -0.045), base + Vector3(0.006, 0.0140, -0.090), base + Vector3(-0.004, 0.0030, -0.118), Vector3(-0.98, TOP + 0.003, -0.52),
		Vector3(-0.8, TOP + 0.003, -0.62), Vector3(-0.7, 0.6, -0.69)], 0.0026, 5, 5), black)
	_shadow(Vector2(0.26, 0.26), Vector3(-0.95, 0, -0.35))


## One arm of the lamp: two square bars side by side, with a spring on either side of them.
func _lamp_arm(a: Vector3, b: Vector3, side: Vector3, enamel: Material, steel: Material, start: float) -> void:
	var arm := _stand(a, b - a, side)
	var length := a.distance_to(b)
	for z in [-0.0105, 0.0105]:
		_box(Vector3(0.0070, length - 0.026, 0.0070), Vector3(0, length * 0.5, z), enamel, arm, 0.0012)
	# The springs hang between two pins, by a straight end of wire.
	var from := start + 0.018
	var to := from + 0.125
	for y in [start, to + 0.030]:
		_cylinder(0.0019, 0.035, Vector3(0, y, 0), steel, arm, -1.0, 8).rotation.z = PI * 0.5
		_box(Vector3(0.0090, 0.0080, 0.0200), Vector3(0, y, 0), enamel, arm, 0.0010)
	var spring := Shapes.tube(Shapes.coil(Vector3.ZERO, Vector3(to - from, 0, 0), 20, 0.0044, 0.0), 0.0011, 1, 3)
	for x in [-0.0128, 0.0128]:
		_mesh(spring, steel, Vector3(x, from, 0), arm).rotation.z = PI * 0.5
		_rod(Vector3(x, start, 0), Vector3(x, from + 0.001, 0), 0.0010, steel, arm)
		_rod(Vector3(x, to - 0.001, 0), Vector3(x, to + 0.030, 0), 0.0010, steel, arm)


## The plates that hold two parts of the lamp together. `nut` adds a wing nut on your side.
func _lamp_joint(at: Vector3, up: Vector3, side: Vector3, plate: Material, steel: Material, nut: bool) -> void:
	var joint := _stand(at, up, side)
	for x in [-0.0052, 0.0052]:
		_mesh(Shapes.loft([[0.0352, 0.0442, 0.0131, 0.0010], [0.0362, 0.0452, 0.0136, 0.0003], [0.0362, 0.0452, 0.0136, -0.0010]]),
			plate, Vector3(x, 0, 0), joint).rotation.y = PI * 0.5
	for y in [-0.0130, 0.0130]:
		_mesh(Shapes.turned([[0.0, -0.0086], [0.0028, -0.0082], [0.0036, -0.0068], [0.0036, 0.0068], [0.0028, 0.0082], [0.0, 0.0086]], 10), steel, Vector3(0, y, 0), joint).rotation.z = PI * 0.5
	if not nut:
		return
	_mesh(Shapes.turned([[0.0062, 0.0060], [0.0062, 0.0072], [0.0050, 0.0074], [0.0040, 0.0140], [0.0022, 0.0142], [0.0022, 0.0170], [0.0, 0.0172]], 14), steel, Vector3.ZERO, joint).rotation.z = PI * 0.5
	for s in [-1.0, 1.0]:
		var wing := _mesh(Shapes.loft([[0.0110, 0.0075, 0.0030, 0.0009], [0.0110, 0.0075, 0.0030, -0.0009]]), steel, Vector3(-0.0135, s * 0.0040, s * 0.0058), joint)
		wing.rotation = Vector3(s * 0.6, PI * 0.5, 0.0)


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


const DESK_SHEET := Vector2i(1092, 1072)  ## Pixels in the sheet of print for the small things on the desk.
const DESK_PAPER := Color("b9b5a2")  ## Darker than PAPER, since the lamp is close.
const LAMP_PAPER := Color("868a8c")  ## Darker still, for the pages right under it.
const BOOK_RED := Color("6f2f2b")
const BOOK_CREAM := Color("b3ab92")
const BOOK_BLUE := Color("2d4d68")
const KEY_STONE := Color("a3a298")
const KEY_SLATE := Color("6d7278")
const KEY_RUST := Color("a5583a")


## Everything printed or written on the small things on the desk, side by side.
func _draw_desk_sheet(c: Control) -> void:
	var font := c.get_theme_default_font()
	var ink := Color("2a2c30")
	var pen := Color("27345a")
	c.draw_rect(Rect2(Vector2.ZERO, c.size), DESK_PAPER)
	_draw_printout(c)
	_draw_guide(c, Vector2(728, 0))
	_draw_notes(c, Vector2(0, 584))

	# The label of a floppy disk.
	var o := Vector2(348, 584)
	c.draw_rect(Rect2(o, Vector2(234, 158)), Color("c4c0ae"))
	c.draw_rect(Rect2(o, Vector2(234, 26)), Color("8f3a32"))
	_write(c, "HELION  2HD", o + Vector2(10, 20), 17, Color("d8d3c0"))
	for i in 4:
		c.draw_line(o + Vector2(10, 62 + i * 28), o + Vector2(224, 62 + i * 28), Color("85949c"), 1.5)
	_jot(c, "SKY 07", o + Vector2(16, 60), 33, pen)
	_jot(c, "BACKUP", o + Vector2(16, 90), 33, pen)
	_jot(c, "14 Oct", o + Vector2(126, 145), 24, pen)

	# The badge on the mug: a dish under the stars.
	o = Vector2(675, 669)
	c.draw_rect(Rect2(590, 584, 170, 170), Color("d3cbb3"))
	c.draw_arc(o, 76, 0, TAU, 48, pen, 4.0, true)
	c.draw_set_transform(o + Vector2(4, -6), -0.6)
	var bowl := PackedVector2Array()
	for i in 17:
		var a := i * PI / 16.0
		bowl.append(Vector2(cos(a) * 42, sin(a) * 25))
	c.draw_colored_polygon(bowl, pen)
	c.draw_line(Vector2(-26, 0), Vector2(0, -34), pen, 3.0, true)
	c.draw_line(Vector2(26, 0), Vector2(0, -34), pen, 3.0, true)
	c.draw_circle(Vector2(0, -35), 5, pen, true, -1.0, true)
	c.draw_set_transform(Vector2.ZERO)
	c.draw_colored_polygon(PackedVector2Array([o + Vector2(12, 10), o + Vector2(32, 44), o + Vector2(-8, 44)]), pen)
	c.draw_string(font, Vector2(590, 733), "H.R.O.", HORIZONTAL_ALIGNMENT_CENTER, 170, 22, pen)
	for p in [[-46, -24, 4], [-30, -48, 3], [44, 4, 3.5]]:
		c.draw_circle(o + Vector2(p[0], p[1]), p[2], Color("a8452f"), true, -1.0, true)

	# The spines of two books.
	c.draw_rect(Rect2(346, 748, 476, 62), BOOK_RED)
	var gold := Color("c0a263")
	for x in [366, 374, 792, 800]:
		c.draw_line(Vector2(x, 750), Vector2(x, 808), gold, 2.5)
	c.draw_string(font, Vector2(390, 791), "ATLAS OF RADIO SOURCES", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, gold)
	c.draw_string(font, Vector2(390, 790), "II", HORIZONTAL_ALIGNMENT_RIGHT, 388, 24, gold)
	c.draw_rect(Rect2(346, 814, 476, 42), BOOK_CREAM)
	c.draw_rect(Rect2(348, 814, 54, 42), Color("4c6b58"))
	c.draw_string(font, Vector2(348, 842), "H.R.O.", HORIZONTAL_ALIGNMENT_CENTER, 54, 17, BOOK_CREAM)
	_write(c, "RECEIVER HANDBOOK", Vector2(420, 845), 26, Color("3a4a40"))
	c.draw_string(font, Vector2(420, 844), "1991", HORIZONTAL_ALIGNMENT_RIGHT, 385, 21, Color("3a4a40"))

	# The keys, display, name and solar cells of the calculator.
	for i in 20:
		var column := i % 4
		var r := Rect2(348 + column * 48, 870 + i / 4 * 40, 48, 40)
		c.draw_rect(r, KEY_RUST if i == 0 else (KEY_SLATE if column == 3 else KEY_STONE))
		var sign: String = ["C", "√", "%", "÷", "7", "8", "9", "×", "4", "5", "6", "−", "1", "2", "3", "+", "0", ".", "±", "="][i]
		c.draw_string(font, r.position + Vector2(0, 31), sign, HORIZONTAL_ALIGNMENT_CENTER, 48, 31, Color("e2dfd2") if i == 0 or column == 3 else ink)
	c.draw_rect(Rect2(546, 868, 244, 76), Color("87937a"))
	_draw_digits(c, "1420.4057", Vector2(566, 882), Vector2(17, 23), Color("20281d"))
	c.draw_rect(Rect2(546, 960, 244, 38), BLACK)
	_write(c, "NUMERA", Vector2(552, 986), 21, Color("cfccbe"))
	c.draw_rect(Rect2(668, 965, 116, 28), Color("3a2a26"))
	for i in 3:
		c.draw_line(Vector2(697 + i * 29, 965), Vector2(697 + i * 29, 993), Color("6e5a4e"), 2.0)


## Handwriting: slanted, and not quite on the line.
func _jot(c: Control, s: String, at: Vector2, fs: int, col: Color, tilt := -0.03) -> void:
	c.draw_set_transform_matrix(Transform2D(Vector2(cos(tilt), sin(tilt)), Vector2(-0.22, 1.0), at))
	_write(c, s, Vector2.ZERO, fs, col)
	c.draw_set_transform_matrix(Transform2D.IDENTITY)


## Digits made of seven bars, as on a liquid crystal display.
func _draw_digits(c: Control, s: String, at: Vector2, size: Vector2, ink: Color) -> void:
	var bars := [[0, 0, 1, 0], [1, 0, 1, 1], [1, 1, 1, 2], [0, 2, 1, 2], [0, 1, 0, 2], [0, 0, 0, 1], [0, 1, 1, 1]]
	var lit := ["abcdef", "bc", "abged", "abgcd", "fgbc", "afgcd", "afgedc", "abc", "abcdefg", "abcfgd"]
	for ch in s:
		if ch == ".":
			c.draw_circle(at + Vector2(-4, size.y * 2.0), 2.6, ink, true, -1.0, true)
			continue
		for i in 7:
			if "abcdefg"[i] in lit[int(ch)]:
				var a := Vector2(bars[i][0], bars[i][1]) * size
				var b := Vector2(bars[i][2], bars[i][3]) * size
				var trim := (b - a).normalized() * 1.8
				c.draw_line(at + a + trim, at + b - trim, ink, 3.8)
		at.x += size.x + 9


## The cover of the computer's guide, rubbed pale along its edges.
func _draw_guide(c: Control, o: Vector2) -> void:
	var font := c.get_theme_default_font()
	var pale := Color("c4c3b4")
	c.draw_rect(Rect2(o, Vector2(364, 468)), BOOK_BLUE)
	c.draw_rect(Rect2(o + Vector2(0, 300), Vector2(364, 96)), Color("3d6482"))
	c.draw_rect(Rect2(o + Vector2(30, 34), Vector2(40, 40)), pale)
	c.draw_string(font, o + Vector2(30, 66), "H", HORIZONTAL_ALIGNMENT_CENTER, 40, 34, BOOK_BLUE)
	_write(c, "HELION", o + Vector2(82, 68), 40, pale)
	_write(c, "Meridian", o + Vector2(30, 150), 54, pale)
	_write(c, "Operator's Guide", o + Vector2(31, 196), 32, Color("9fb2bd"))
	# A line drawing of the machine it is about.
	for r in [[190, 222, 112, 82], [202, 233, 88, 58], [168, 316, 156, 34], [252, 324, 60, 10]]:
		c.draw_rect(Rect2(o + Vector2(r[0], r[1]), Vector2(r[2], r[3])), pale, false, 2.5)
	c.draw_line(o + Vector2(226, 304), o + Vector2(226, 316), pale, 2.5)
	c.draw_line(o + Vector2(266, 304), o + Vector2(266, 316), pale, 2.5)
	_write(c, "Release 3", o + Vector2(31, 434), 22, Color("9fb2bd"))
	# The observatory's own sticker.
	c.draw_rect(Rect2(o + Vector2(28, 322), Vector2(116, 52)), Color("c4c0ae"))
	c.draw_string(font, o + Vector2(28, 348), "H.R.O.", HORIZONTAL_ALIGNMENT_CENTER, 116, 25, Color("2a2c30"))
	c.draw_string(font, o + Vector2(28, 367), "CONTROL ROOM", HORIZONTAL_ALIGNMENT_CENTER, 116, 13, Color("2a2c30"))
	var worn := Color(0.62, 0.66, 0.66, 0.55)
	c.draw_line(o + Vector2(358, 0), o + Vector2(358, 464), worn, 2.0)
	c.draw_line(o + Vector2(0, 462), o + Vector2(360, 462), worn, 2.5)
	c.draw_line(o + Vector2(360, 396), o + Vector2(292, 464), worn, 2.0, true)
	c.draw_line(o + Vector2(12, 0), o + Vector2(12, 464), BOOK_BLUE.darkened(0.3), 2.0)


## A page of tonight's notes.
func _draw_notes(c: Control, o: Vector2) -> void:
	var pen := Color("27345a")
	c.draw_rect(Rect2(o, Vector2(344, 474)), Color("bcb8a6"))
	for i in 12:
		c.draw_line(o + Vector2(0, 72 + i * 34), o + Vector2(344, 72 + i * 34), Color("8fa3ab"), 1.5)
	c.draw_line(o + Vector2(52, 24), o + Vector2(52, 474), Color("b0847a"), 1.5)
	for i in 17:
		c.draw_circle(o + Vector2(20 + i * 18.76, 12), 4.5, Color("4b463b"), true, -1.0, true)
	var lines := ["Fri 14 Oct", "02:10  dish 2 on", "RA 19 22", "+27 03", "02:31  again!", "3 beats, rest", "3 beats, rest", "", "", "NOT from here", "ask Dr. Moe"]
	for i in lines.size():
		_jot(c, lines[i], o + Vector2(60 + (i * 7) % 5, 68 + i * 34), 29, pen, -0.02 + 0.006 * (i % 3))
	c.draw_line(o + Vector2(58, 213), o + Vector2(236, 210), pen, 2.5, true)
	c.draw_string(c.get_theme_default_font(), o + Vector2(0, 48), "H.R.O.", HORIZONTAL_ALIGNMENT_RIGHT, 324, 24, Color("55666e"))
	# A sketch of the signal.
	var trace := PackedVector2Array([o + Vector2(62, 330)])
	for x in [92, 116, 140, 226, 250, 274]:
		trace.append_array([o + Vector2(x - 5, 330), o + Vector2(x, 282), o + Vector2(x + 5, 330)])
	trace.append(o + Vector2(318, 329))
	c.draw_polyline(trace, Color("9c3027"), 3.0, true)


## A page of line printer paper: a column of numbers for each channel, blank where it
## is quiet. Fills the top left of the sheet for the desk.
func _draw_printout(c: Control) -> void:
	var page := Vector2(720, 576)
	var ink := Color("15181c")
	var font := c.get_theme_default_font()
	c.draw_rect(Rect2(Vector2.ZERO, page), LAMP_PAPER)
	for i in 6:
		c.draw_rect(Rect2(38, 24 + i * 96, page.x - 76, 48), Color("70817f"))
	# Holes for the tractor that feeds it, in a strip that tears off.
	for i in 24:
		for x in [18.0, page.x - 18.0]:
			c.draw_circle(Vector2(x, 12 + i * 24), 6.0, Color("35322a"), true, -1.0, true)
	for x in [36.0, page.x - 36.0]:
		c.draw_dashed_line(Vector2(x, 0), Vector2(x, page.y), Color("55513f"), 1.5, 5.0)
	for y in [1.0, page.y - 1.0]:
		c.draw_dashed_line(Vector2(0, y), Vector2(page.x, y), Color("55513f"), 2.0, 5.0)
	_write(c, "H.R.O.  DISH 2    1420.405 MHz    14 OCT 94    PAGE 7", Vector2(52, 19), 18, ink)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for row in 22:
		var y := 43 + row * 24
		c.draw_string(font, Vector2(46, y), "%02d:%02d" % [2, 20 + row], HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("3a3e3c"))
		for i in 24:
			var s := " 1 2  1 3 1  "[rng.randi() % 13]
			if row == 11:
				s = " 1  2   37MRM73    1  2  "[i]
			elif absi(row - 11) < 3 and i > 15:
				s = " "
			if s != " ":
				c.draw_string(font, Vector2(104 + i * 24, y), s, HORIZONTAL_ALIGNMENT_CENTER, 24, 21, ink)
	var red := Color("951c14")
	c.draw_set_transform(Vector2(392, 300), 0.03, Vector2(1.0, 0.2))
	c.draw_arc(Vector2.ZERO, 112, 0.2, TAU + 0.5, 60, red, 9.0, true)
	c.draw_set_transform(Vector2.ZERO)
	_jot(c, "3 beats!", Vector2(520, 292), 42, red, -0.08)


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
