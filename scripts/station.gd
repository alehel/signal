class_name Station
extends Node3D
## The control room of a radio observatory at night, some time in the 1990s:
## beige plastic, laminate, a corkboard, one tired fluorescent tube, and the
## dish outside the window. Built from plain meshes in code, like everything else.
##
## Used only by the intro. Units are metres; the desk faces +Z, towards you.

## The monitor's glass: centre and size. The camera ends up right in front of it.
const SCREEN_AT := Vector3(0.0, 1.03, 0.135)
const SCREEN_SIZE := Vector2(0.44, 0.33)

const OUTSIDE := 2  ## Render layer of the world beyond the window.

const BEIGE := Color("cfc4a4")
const BEIGE_DARK := Color("a89d80")
const LAMINATE := Color("8a6242")
const BLACK := Color("1b1c1e")

const GLASS := """
shader_type spatial;
render_mode unshaded;
uniform sampler2D tex : source_color, filter_linear;
uniform float fade = 0.0;  // 1: no scanlines or rim, ready to hand over to the game
void fragment() {
	vec2 c = UV * 2.0 - 1.0;
	vec3 col = texture(tex, UV).rgb;
	float sl = 0.86 + 0.14 * sin(UV.y * 150.0 * 6.2832);
	float rim = clamp(1.15 - 0.35 * dot(c, c), 0.0, 1.0);
	vec2 q = max(abs(c) - vec2(0.93, 0.91), 0.0) / vec2(0.07, 0.09);
	float corner = 1.0 - smoothstep(0.85, 1.0, length(q));
	ALBEDO = col * mix(sl * rim, 1.0, fade) * mix(corner, 1.0, fade);
}
"""

## What the monitor shows; set before adding to the tree.
var screen_texture: Texture2D
## The office chair. 0 faces the desk.
var chair: Node3D

var _glass: ShaderMaterial
var _tube: OmniLight3D
var _tube_mat: StandardMaterial3D
var _phone_mat: StandardMaterial3D
var _beacon_mat: StandardMaterial3D
var _leds: Array[Dictionary] = []
var _second_hand: Node3D
var _t := 0.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.seed = 1420
	_build_room()
	_build_outside()
	_build_desk()
	_build_monitor()
	_build_clutter()
	_build_chair()
	_build_furniture()
	_build_lights()


func set_glass_fade(v: float) -> void:
	_glass.set_shader_parameter("fade", v)


func _process(delta: float) -> void:
	_t += delta
	# The tube mostly behaves, with a stutter every few seconds.
	var c := fmod(_t, 7.3)
	var on := 0.35 if c < 0.06 or (c > 0.14 and c < 0.19) else 1.0
	_tube.light_energy = 0.75 * on
	_tube_mat.emission_energy_multiplier = 1.3 * on
	_phone_mat.emission_energy_multiplier = 2.5 if fmod(_t, 0.9) < 0.45 else 0.1
	_beacon_mat.emission_energy_multiplier = 3.0 if fmod(_t, 2.4) < 0.7 else 0.15
	for led in _leds:
		led.mat.emission_energy_multiplier = 1.8 if sin(_t * led.rate + led.phase) > -0.2 else 0.1
	_second_hand.rotation.z = -floorf(_t) * TAU / 60.0


# --- the room ---

func _build_room() -> void:
	var wall := _mat(Color("a9a88f"))
	var trim := _mat(Color("6d6552"))
	# The wall behind the desk, around a window 2.4 m wide.
	_box(Vector3(6.0, 1.36, 0.1), Vector3(0, 0.68, -0.8), wall)
	_box(Vector3(6.0, 0.4, 0.1), Vector3(0, 2.5, -0.8), wall)
	_box(Vector3(1.8, 0.94, 0.1), Vector3(-2.1, 1.83, -0.8), wall)
	_box(Vector3(1.8, 0.94, 0.1), Vector3(2.1, 1.83, -0.8), wall)
	for x in [-1.2, 0.0, 1.2]:
		_box(Vector3(0.05, 0.98, 0.14), Vector3(x, 1.83, -0.78), trim)
	_box(Vector3(2.5, 0.05, 0.2), Vector3(0, 1.36, -0.74), trim)
	_box(Vector3(2.5, 0.05, 0.14), Vector3(0, 2.3, -0.78), trim)
	# Venetian blinds, pulled most of the way up.
	for i in 5:
		_box(Vector3(2.36, 0.006, 0.05), Vector3(0, 2.26 - i * 0.022, -0.7), _mat(BEIGE))

	_box(Vector3(0.1, 2.7, 6.0), Vector3(-2.65, 1.35, 2.0), wall)
	_box(Vector3(0.1, 2.7, 6.0), Vector3(2.65, 1.35, 2.0), wall)
	_box(Vector3(6.0, 2.7, 0.1), Vector3(0, 1.35, 4.7), wall)
	_box(Vector3(6.0, 0.1, 6.0), Vector3(0, -0.05, 2.0), _mat(Color("4a5560")))
	for side in [-2.59, 2.59]:
		_box(Vector3(0.02, 0.1, 6.0), Vector3(side, 0.05, 2.0), trim)
	# Suspended ceiling.
	_box(Vector3(6.0, 0.1, 6.0), Vector3(0, 2.75, 2.0), _mat(Color("b9b7a8")))
	for i in 9:
		_box(Vector3(0.025, 0.012, 6.0), Vector3(-2.4 + i * 0.6, 2.696, 2.0), trim)
		_box(Vector3(6.0, 0.012, 0.025), Vector3(0, 2.696, -0.6 + i * 0.6), trim)


func _build_outside() -> void:
	var white := _mat(Color("c9d2d8"))
	var steel := _mat(Color("7d8890"))
	var dish := Node3D.new()
	add_child(dish)
	dish.position = Vector3(-3.6, 2.45, -13.0)
	dish.rotation = Vector3(deg_to_rad(52), deg_to_rad(28), 0)
	var bowl_mat := _mat(Color("c9d2d8"))
	bowl_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var bowl := MeshInstance3D.new()
	bowl.mesh = _bowl(1.45, 0.42)
	bowl.material_override = bowl_mat
	dish.add_child(bowl)
	var focus := Vector3(0, 1.25, 0)
	for i in 3:
		var a := i * TAU / 3.0
		_rod(Vector3(cos(a) * 1.3, 0.36, sin(a) * 1.3), focus, 0.025, steel, dish)
	_box(Vector3(0.2, 0.2, 0.2), focus, steel, dish)
	_beacon_mat = _glow(Color("ff3a2a"))
	_ball(0.06, focus + Vector3(0, 0.16, 0), _beacon_mat, dish)
	_rod(Vector3(-3.7, -2.0, -13.5), Vector3(-3.7, 2.0, -13.4), 0.32, white, self, 0.6)
	# A low ridge on the horizon.
	for i in 14:
		var h := _rng.randf_range(1.0, 2.6)
		var hill := _ball(1.0, Vector3(-21.0 + i * 3.2, -1.0, -30.0), _flat(Color("060c12")))
		hill.scale = Vector3(4.5, h, 1.0)
	_box(Vector3(80, 0.1, 40), Vector3(0, -1.6, -22), _flat(Color("070d10")))

	# Stars.
	var quad := QuadMesh.new()
	quad.size = Vector2(0.09, 0.09)
	var star_mat := _flat(Color.WHITE)
	star_mat.vertex_color_use_as_albedo = true
	quad.material = star_mat
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = quad
	mm.instance_count = 420
	for i in mm.instance_count:
		var s := _rng.randf_range(0.5, 1.5)
		var at := Vector3(_rng.randf_range(-26, 26), _rng.randf_range(0, 20), -40)
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * s), at))
		mm.set_instance_color(i, Color("cfe4ee") * _rng.randf_range(0.3, 1.0))
	var stars := MultiMeshInstance3D.new()
	stars.multimesh = mm
	add_child(stars)

	# Moonlight, for the dish only.
	for n in dish.get_children():
		n.layers = OUTSIDE
	var moon := DirectionalLight3D.new()
	moon.light_color = Color("a9c6e6")
	moon.light_energy = 0.75
	moon.light_cull_mask = OUTSIDE
	moon.rotation = Vector3(deg_to_rad(-35), deg_to_rad(50), 0)
	add_child(moon)


func _build_desk() -> void:
	var top := _mat(LAMINATE, 0.55)
	var metal := _mat(Color("5d5a50"))
	_box(Vector3(2.3, 0.04, 0.95), Vector3(0, 0.72, -0.2), top)
	_box(Vector3(2.3, 0.045, 0.012), Vector3(0, 0.72, 0.278), _mat(Color("3a2a1e")))
	for x in [-1.1, 1.1]:
		_box(Vector3(0.05, 0.7, 0.85), Vector3(x, 0.35, -0.2), metal)
	# Drawers on the right.
	_box(Vector3(0.42, 0.66, 0.8), Vector3(0.86, 0.36, -0.2), metal)
	for i in 3:
		_box(Vector3(0.38, 0.19, 0.02), Vector3(0.86, 0.14 + i * 0.21, 0.205), _mat(BEIGE_DARK))
		_box(Vector3(0.12, 0.015, 0.02), Vector3(0.86, 0.19 + i * 0.21, 0.22), _mat(BLACK, 0.4))


func _build_monitor() -> void:
	var beige := _mat(BEIGE, 0.6)
	var s := SCREEN_SIZE
	var at := SCREEN_AT
	var b := 0.05  # width of the frame round the glass
	var front := at.z + 0.025
	_box(Vector3(s.x + b * 2.0, b, 0.09), Vector3(at.x, at.y + (s.y + b) * 0.5, front - 0.045), beige)
	_box(Vector3(s.x + b * 2.0, b + 0.03, 0.09), Vector3(at.x, at.y - (s.y + b + 0.03) * 0.5, front - 0.045), beige)
	for d in [-1.0, 1.0]:
		_box(Vector3(b, s.y, 0.09), Vector3(at.x + d * (s.x + b) * 0.5, at.y, front - 0.045), beige)
	# The deep back of the tube, and the foot.
	_box(Vector3(s.x + 0.06, s.y + 0.08, 0.14), at + Vector3(0, -0.01, -0.11), beige)
	_box(Vector3(s.x - 0.08, s.y - 0.04, 0.22), at + Vector3(0, -0.02, -0.28), _mat(BEIGE_DARK))
	_cylinder(0.13, 0.05, Vector3(at.x, 0.765, 0.0), _mat(BEIGE_DARK))
	# Knobs and a power light under the glass.
	var strip := at.y - s.y * 0.5 - 0.042
	for i in 3:
		var knob := _cylinder(0.009, 0.012, Vector3(0.08 + i * 0.03, strip, front + 0.004), _mat(BEIGE_DARK))
		knob.rotation.x = PI * 0.5
	_box(Vector3(0.014, 0.007, 0.004), Vector3(0.19, strip, front + 0.002), _glow(Color("5cff7a")))
	_box(Vector3(0.06, 0.012, 0.003), Vector3(-0.17, strip, front + 0.001), _mat(Color("5b6a86")))

	var quad := QuadMesh.new()
	quad.size = s
	var sh := Shader.new()
	sh.code = GLASS
	_glass = ShaderMaterial.new()
	_glass.shader = sh
	_glass.set_shader_parameter("tex", screen_texture)
	var glass := MeshInstance3D.new()
	glass.mesh = quad
	glass.material_override = _glass
	glass.position = at
	add_child(glass)


func _build_clutter() -> void:
	var top := 0.74
	var beige := _mat(BEIGE, 0.6)
	# Keyboard.
	var kb := Node3D.new()
	add_child(kb)
	kb.position = Vector3(-0.02, top, 0.19)
	_box(Vector3(0.46, 0.025, 0.16), Vector3(0, 0.0125, 0), beige, kb)
	for row in 5:
		for col in 18:
			if col == 14:
				continue
			var key := _mat(BEIGE_DARK if col > 12 or col == 0 else Color("e2d9bf"))
			_box(Vector3(0.019, 0.012, 0.021), Vector3(-0.208 + col * 0.0245, 0.03, -0.055 + row * 0.027), key, kb)
	# Mouse on its mat.
	_box(Vector3(0.22, 0.005, 0.19), Vector3(0.4, top + 0.003, 0.17), _mat(Color("2c4a66")))
	_box(Vector3(0.055, 0.028, 0.095), Vector3(0.4, top + 0.018, 0.17), beige)

	# Tower PC with two floppy drives.
	var pc := Node3D.new()
	add_child(pc)
	pc.position = Vector3(0.62, top, -0.16)
	pc.rotation.y = deg_to_rad(-8)
	_box(Vector3(0.19, 0.42, 0.42), Vector3(0, 0.21, 0), beige, pc)
	for i in 2:
		_box(Vector3(0.15, 0.036, 0.006), Vector3(0, 0.37 - i * 0.05, 0.212), _mat(BEIGE_DARK), pc)
		_box(Vector3(0.1, 0.005, 0.004), Vector3(0, 0.37 - i * 0.05, 0.216), _mat(BLACK), pc)
	for i in 6:
		_box(Vector3(0.14, 0.005, 0.004), Vector3(0, 0.05 + i * 0.014, 0.211), _mat(BEIGE_DARK), pc)
	_led(Vector3(-0.05, 0.22, 0.213), Color("5cff7a"), 0.0, pc)
	_led(Vector3(-0.03, 0.22, 0.213), Color("ffa63d"), 11.0, pc)

	# The phone, its line lamp blinking: somebody is on speaker.
	var ph := Node3D.new()
	add_child(ph)
	ph.position = Vector3(-0.58, top, 0.08)
	ph.rotation.y = deg_to_rad(14)
	var grey := _mat(Color("4a4c50"), 0.6)
	_box(Vector3(0.2, 0.05, 0.22), Vector3(0, 0.025, 0), grey, ph)
	_box(Vector3(0.05, 0.035, 0.23), Vector3(-0.07, 0.075, 0), _mat(BLACK, 0.5), ph)
	for z in [-0.09, 0.09]:
		_box(Vector3(0.056, 0.045, 0.055), Vector3(-0.07, 0.065, z), _mat(BLACK, 0.5), ph)
	for i in 12:
		_box(Vector3(0.018, 0.008, 0.015), Vector3(0.0 + (i % 3) * 0.028, 0.054, -0.01 + floorf(i / 3.0) * 0.024),
			_mat(Color("d8d4c6")), ph)
	_phone_mat = _glow(Color("ff5a3c"))
	_box(Vector3(0.03, 0.012, 0.014), Vector3(0.028, 0.055, -0.07), _phone_mat, ph)

	# Mug, floppies, a pad, and fan-fold printout.
	var mug := _mat(Color("b5533c"), 0.4)
	_cylinder(0.038, 0.09, Vector3(-0.38, top + 0.045, 0.14), mug)
	_cylinder(0.033, 0.002, Vector3(-0.38, top + 0.091, 0.14), _mat(Color("20130c"), 0.2))
	_box(Vector3(0.012, 0.055, 0.035), Vector3(-0.335, top + 0.048, 0.14), mug)
	for i in 4:
		var f := _box(Vector3(0.09, 0.004, 0.09), Vector3(0.62, top + 0.004 + i * 0.005, 0.17),
			_mat([Color("23262b"), Color("2f5d8a"), Color("23262b"), Color("a23b32")][i]))
		f.rotation.y = i * 0.35
	var paper := _mat(Color("dcdccb"))
	for i in 4:
		var p := _box(Vector3(0.3, 0.006, 0.24), Vector3(-0.9, top + 0.004 + i * 0.006, 0.05), paper)
		p.rotation.y = 0.05 * i
	for i in 7:
		var line := _box(Vector3(0.28, 0.001, 0.012), Vector3(-0.9, top + 0.0265, -0.04 + i * 0.03), _mat(Color("a9c7a6")))
		line.rotation.y = 0.15
	# Sticky notes on the monitor's frame.
	var note := _box(Vector3(0.05, 0.05, 0.001), Vector3(-0.246, 1.13, 0.163), _mat(Color("e6d25a")))
	note.rotation.z = 0.08

	# Anglepoise lamp on the left.
	var dark := _mat(Color("26473f"), 0.5)
	_cylinder(0.08, 0.02, Vector3(-0.95, top + 0.01, -0.32), dark)
	_rod(Vector3(-0.95, top, -0.32), Vector3(-1.02, 1.08, -0.36), 0.008, dark)
	_rod(Vector3(-1.02, 1.08, -0.36), Vector3(-0.8, 1.3, -0.22), 0.008, dark)
	_rod(Vector3(-0.82, 1.32, -0.23), Vector3(-0.73, 1.2, -0.17), 0.03, dark, self, 0.075)
	_ball(0.032, Vector3(-0.735, 1.205, -0.172), _glow(Color("ffd9a0")))


func _build_chair() -> void:
	chair = Node3D.new()
	add_child(chair)
	chair.position = Vector3(0, 0, 0.98)
	var cloth := _mat(Color("5a3140"))
	var black := _mat(BLACK, 0.6)
	_box(Vector3(0.48, 0.08, 0.46), Vector3(0, 0.47, 0), cloth, chair)
	_box(Vector3(0.44, 0.42, 0.07), Vector3(0, 0.8, 0.25), cloth, chair)
	_box(Vector3(0.06, 0.3, 0.03), Vector3(0, 0.55, 0.29), black, chair)
	_rod(Vector3(0, 0.08, 0), Vector3(0, 0.44, 0), 0.03, black, chair)
	for i in 5:
		var a := i * TAU / 5.0
		var foot := Vector3(cos(a) * 0.28, 0.06, sin(a) * 0.28)
		_rod(Vector3(0, 0.1, 0), foot, 0.018, black, chair)
		_ball(0.03, Vector3(foot.x, 0.03, foot.z), black, chair)


func _build_furniture() -> void:
	# Receiver rack on the right: dials, tape reels and lamps.
	var rack := Node3D.new()
	add_child(rack)
	rack.position = Vector3(1.75, 0, -0.35)
	rack.rotation.y = deg_to_rad(-22)
	_box(Vector3(0.66, 2.0, 0.6), Vector3(0, 1.0, 0), _mat(Color("3d444a")), rack)
	var panel := _mat(Color("8d9490"), 0.5)
	for i in 5:
		_box(Vector3(0.58, 0.2, 0.02), Vector3(0, 0.32 + i * 0.23, 0.305), panel, rack)
		for j in 7:
			var hue: Color = [Color("5cff7a"), Color("ffa63d"), Color("ff5a3c")][_rng.randi() % 3]
			_led(Vector3(-0.24 + j * 0.045, 0.38 + i * 0.23, 0.318), hue, _rng.randf_range(1.0, 9.0), rack)
		for j in 3:
			var dial := _cylinder(0.025, 0.02, Vector3(0.12 + j * 0.07, 0.29 + i * 0.23, 0.325), _mat(BLACK, 0.5), rack)
			dial.rotation.x = PI * 0.5
	_box(Vector3(0.58, 0.4, 0.02), Vector3(0, 1.72, 0.305), _mat(Color("202327"), 0.5), rack)
	for x in [-0.14, 0.14]:
		for part in [[0.115, 0.316, Color("a9adb0")], [0.085, 0.327, Color("40261c")], [0.03, 0.336, Color("d8dadb")]]:
			var reel := _cylinder(part[0], 0.012, Vector3(x, 1.75, part[1]), _mat(part[2], 0.4), rack)
			reel.rotation.x = PI * 0.5

	# Filing cabinet with binders on the left.
	var cab := Node3D.new()
	add_child(cab)
	cab.position = Vector3(-1.85, 0, -0.4)
	cab.rotation.y = deg_to_rad(18)
	var olive := _mat(Color("77785f"), 0.6)
	_box(Vector3(0.6, 1.3, 0.6), Vector3(0, 0.65, 0), olive, cab)
	for i in 4:
		_box(Vector3(0.54, 0.28, 0.02), Vector3(0, 0.19 + i * 0.31, 0.305), _mat(Color("86876c"), 0.6), cab)
		_box(Vector3(0.14, 0.02, 0.025), Vector3(0, 0.25 + i * 0.31, 0.325), _mat(BLACK, 0.4), cab)
	var spines := [Color("8c2f2a"), Color("2c4a66"), Color("d0c9b0"), Color("2f5a45"), Color("2c4a66"), Color("b98a2e"), Color("8c2f2a")]
	for i in spines.size():
		_box(Vector3(0.062, 0.3, 0.24), Vector3(-0.22 + i * 0.068, 1.45, 0.05), _mat(spines[i]), cab)
		_box(Vector3(0.04, 0.09, 0.002), Vector3(-0.22 + i * 0.068, 1.5, 0.171), _mat(Color("e4e0d0")), cab)

	# Corkboard on the left wall, clock over the window's right edge.
	_box(Vector3(0.03, 0.9, 1.3), Vector3(-2.585, 1.6, 1.0), _mat(Color("5e4630")))
	_box(Vector3(0.03, 0.82, 1.22), Vector3(-2.578, 1.6, 1.0), _mat(Color("a87c4f")))
	for i in 9:
		var sheet := _box(Vector3(0.004, _rng.randf_range(0.14, 0.24), _rng.randf_range(0.12, 0.2)),
			Vector3(-2.558, 1.42 + (i % 3) * 0.2, 0.58 + floorf(i / 3.0) * 0.4),
			_mat([Color("dcdccb"), Color("b9cfd6"), Color("e6d25a")][_rng.randi() % 3]))
		sheet.rotation.x = _rng.randf_range(-0.15, 0.15)
	var clock := Node3D.new()
	add_child(clock)
	clock.position = Vector3(-1.62, 2.12, -0.73)
	for part in [[0.15, 0.0, BLACK], [0.135, 0.01, Color("e6e3d6")]]:
		var face := _cylinder(part[0], 0.03, Vector3(0, 0, part[1]), _mat(part[2], 0.5), clock)
		face.rotation.x = PI * 0.5
	# A little past three in the morning.
	_rod(Vector3(0, 0, 0.03), Vector3(0.07, -0.01, 0.03), 0.005, _mat(BLACK), clock)
	_rod(Vector3(0, 0, 0.032), Vector3(0.075, 0.075, 0.032), 0.004, _mat(BLACK), clock)
	_second_hand = Node3D.new()
	clock.add_child(_second_hand)
	_rod(Vector3(0, -0.02, 0.036), Vector3(0, 0.11, 0.036), 0.002, _mat(Color("b3261e")), _second_hand)


func _build_lights() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("050b14")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("7f93a0")
	env.ambient_light_energy = 0.22
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	# The fluorescent fitting, one tube lit, over the back of the room.
	_box(Vector3(0.3, 0.05, 1.25), Vector3(1.2, 2.67, 1.6), _mat(BEIGE))
	_tube_mat = _glow(Color("d8f0dc"))
	_box(Vector3(0.04, 0.03, 1.15), Vector3(1.26, 2.635, 1.6), _tube_mat)
	_tube = _omni(Vector3(1.2, 2.4, 1.6), Color("cfe6d2"), 0.75, 5.5)

	_omni(SCREEN_AT + Vector3(0, 0.05, 0.35), Color("c4ded2"), 0.24, 1.6)
	var lamp := SpotLight3D.new()
	lamp.position = Vector3(-0.73, 1.2, -0.17)
	lamp.light_color = Color("ffc27a")
	lamp.light_energy = 1.5
	lamp.spot_range = 1.8
	lamp.spot_angle = 55.0
	lamp.shadow_enabled = true
	add_child(lamp)
	lamp.look_at(Vector3(-0.5, 0.74, 0.0))
	_omni(Vector3(-0.7, 1.05, 0.0), Color("ffc27a"), 0.35, 1.6)
	for n in find_children("*", "Light3D", true, false):
		if not n is DirectionalLight3D:
			n.light_cull_mask = 1


# --- pieces ---

func _omni(at: Vector3, c: Color, energy: float, reach: float) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.position = at
	l.light_color = c
	l.light_energy = energy
	l.omni_range = reach
	add_child(l)
	return l


func _mat(c: Color, rough := 0.9) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	return m


func _flat(c: Color) -> StandardMaterial3D:
	var m := _mat(c)
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m


func _glow(c: Color) -> StandardMaterial3D:
	var m := _mat(c * 0.3)
	m.emission_enabled = true
	m.emission = c
	return m


func _led(at: Vector3, c: Color, rate: float, parent: Node3D) -> void:
	var m := _glow(c)
	_box(Vector3(0.012, 0.012, 0.006), at, m, parent)
	_leds.append({"mat": m, "rate": rate, "phase": _rng.randf() * TAU})


func _add(mesh: Mesh, at: Vector3, m: Material, parent: Node3D) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = m
	mi.position = at
	(parent if parent else self).add_child(mi)
	return mi


func _box(dims: Vector3, at: Vector3, m: Material, parent: Node3D = null) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = dims
	return _add(mesh, at, m, parent)


func _ball(r: float, at: Vector3, m: Material, parent: Node3D = null) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = r
	mesh.height = r * 2.0
	mesh.radial_segments = 24
	mesh.rings = 12
	return _add(mesh, at, m, parent)


func _cylinder(r: float, h: float, at: Vector3, m: Material, parent: Node3D = null) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = r
	mesh.bottom_radius = r
	mesh.height = h
	mesh.radial_segments = 28
	return _add(mesh, at, m, parent)


## A round bar from a to b, `r_a` thick, or tapering to `r_b` at b.
func _rod(a: Vector3, b: Vector3, r_a: float, m: Material, parent: Node3D = null, r_b := -1.0) -> MeshInstance3D:
	var mi := _cylinder(r_a, a.distance_to(b), (a + b) * 0.5, m, parent)
	(mi.mesh as CylinderMesh).top_radius = r_b if r_b >= 0.0 else r_a
	mi.quaternion = Quaternion(Vector3.UP, (b - a).normalized())
	return mi


## A shallow parabolic dish, opening upwards.
func _bowl(radius: float, depth: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings := 8
	var segs := 40
	var p := func(i: int, j: int) -> Vector3:
		var k := float(i) / rings
		var a := float(j) / segs * TAU
		return Vector3(cos(a) * radius * k, depth * k * k, sin(a) * radius * k)
	for i in rings:
		for j in segs:
			for v in [p.call(i, j), p.call(i + 1, j), p.call(i + 1, j + 1),
					p.call(i, j), p.call(i + 1, j + 1), p.call(i, j + 1)]:
				st.add_vertex(v)
	st.index()
	st.generate_normals()
	return st.commit()
