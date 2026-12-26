class_name GarageDoor
extends RefCounted
## The big door of the garage: four steel sections that roll up under the ceiling on two rails, with a
## spring over them that carries the weight. The wall is at z = 0.

const WIDE := 3.4    ## The big door,
const TALL := 2.2
const SECTION := TALL / 4.0  ## and each of its four sections.
const FACE := 0.056  ## How far the stiles of the door stand out from the wall.
const STILES: Array[float] = [-1.66, -0.567, 0.567, 1.66]  ## Which the hinges are on.
const RAIL_X := 1.768  ## The middle of the rails the rollers run in,
const RAIL_Z := 0.085  ## and how far out from the wall they are.
const BEND := 0.28     ## The radius of their curve,
const BEND_AT := 2.02  ## and the height at which it begins.
const RAIL_END := 2.40
const SHAFT := Vector3(0, 2.385, 0.115)
const PAINT := Color("a3a89f")
const OUTSIDE_PAINT := Color("454d45")
const ZINC := Color("868c8c")
const DARK := Color("1f2221")
const SHEET := Vector2i(256, 172)
const MAKER := Rect2(0, 0, 256, 88)
const WARNING := Rect2(0, 88, 256, 84)

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var prints := _ws._drawn(SHEET, _draw_sheet.bind(_ws))
	var paint := _ws._mat(PAINT, 0.5)
	var zinc := _ws._mat(ZINC, 0.5)
	var dark := _ws._mat(DARK, 0.5)
	# What shows in the joints and at the sides: the rubber that keeps out the wind.
	_ws._box(Vector3(WIDE + 0.19, TALL + 0.03, 0.012), Vector3(0, (TALL + 0.03) * 0.5, 0.006), dark, n, 0.0)
	for i in 4:
		_build_section(i, n)
	_build_window(Vector3(-1.113, SECTION * 2.5, 0), n)
	_build_window(Vector3(1.113, SECTION * 2.5, 0), n)
	# The seal along the bottom, in its strip of aluminium.
	var lip := PackedVector2Array([Vector2(0.012, 0.002), Vector2(0.050, 0.002)])
	lip.append_array(Shapes.arc(Vector2(0.050, 0.014), 0.012, -1.0, 1.0, 6))
	lip.append(Vector2(0.012, 0.030))
	_ws._mesh(Shapes.moulding(lip, WIDE), dark, Vector3.ZERO, n)
	_ws._box(Vector3(WIDE, 0.022, 0.006), Vector3(0, 0.036, 0.058), zinc, n, 0.002)
	var foot := _ws._mesh(Shapes.halo(Vector2(WIDE, 0.10), 0.10, 0.9), _ws._blob, Vector3(0, 0.0042, 0.03), n)
	foot.rotation.x = -PI * 0.5
	for x in STILES:
		var side := signf(x) if absf(x) > 1.0 else 0.0
		for i in 3:
			_build_hinge(Vector3(x, (i + 1) * SECTION, 0), side, n)
	for s: float in [-1.0, 1.0]:
		_build_rail(s, n)
	_build_spring(n)
	_build_lock(n)
	_ws._mesh(Shapes.sheet(Vector2(0.16, 0.055), _ws._portion(MAKER, SHEET), _ws._level, 1), prints, Vector3(0, SECTION * 3.5, 0.0355), n)
	_ws._mesh(Shapes.sheet(Vector2(0.19, 0.0625), _ws._portion(WARNING, SHEET), _ws._level, 1), prints, Vector3(-1.113, SECTION * 3.5, 0.0355), n)


## Its outside, on the other face of the wall: the same sections and windows, in a paint that has had many winters.
func build_outside(n: Node3D) -> void:
	var dark := _ws._mat(DARK, 0.5)
	var steel := _ws._mat(Color("5f5d55"), 0.6)
	_ws._box(Vector3(WIDE + 0.04, TALL + 0.02, 0.006), Vector3(0, (TALL + 0.02) * 0.5, 0.003), dark, n, 0.0)
	for i in 4:
		_build_skin(i, n)
	for x in [-1.113, 1.113]:
		_build_window(Vector3(x, SECTION * 2.5, -0.022), n, 0.7)  # dusty, or the moon would glare in it
	for s: float in [-1.0, 1.0]:
		_ws._box(Vector3(0.09, 2.29, 0.05), Vector3(s * 1.745, 1.145, 0.025), steel, n, 0.004)
		_ws._box(Vector3(0.02, TALL, 0.034), Vector3(s * 1.692, TALL * 0.5, 0.017), dark, n, 0.0)  # rubber
	_ws._box(Vector3(3.58, 0.09, 0.05), Vector3(0, 2.245, 0.025), steel, n, 0.004)
	_ws._box(Vector3(WIDE, 0.028, 0.030), Vector3(0, 0.014, 0.015), dark, n, 0.004)
	# The handle, which turns the bolts, on a plate with a lock.
	var chrome := _ws._mat(Color("9a9e9e"), 0.3)
	var at := Vector3(0, SECTION * 1.5, 0.024)
	_ws._box(Vector3(0.075, 0.13, 0.006), at + Vector3(0, 0, 0.003), chrome, n, 0.002)
	_ws._barrel(at, at + Vector3(0, 0, 0.045), 0.010, chrome, n, 12)
	_ws._box(Vector3(0.125, 0.022, 0.016), at + Vector3(0, 0, 0.050), chrome, n, 0.006)
	_ws._barrel(at + Vector3(0, -0.043, 0), at + Vector3(0, -0.043, 0.010), 0.011, dark, n, 12)


## The outside of a section, with its two broad ribs. It is a net, for the dirt: splashed up from the ground, washed
## down from the joints, and rust along the bottom.
func _build_skin(i: int, n: Node3D) -> void:
	const COLUMNS := 28
	const SKIN: Array[Vector2] = [Vector2(0.004, 0.006), Vector2(0.020, 0.010), Vector2(0.020, 0.075), Vector2(0.012, 0.087), Vector2(0.012, 0.155),
		Vector2(0.024, 0.171), Vector2(0.024, 0.229), Vector2(0.012, 0.245)]
	var profile := SKIN.duplicate()
	for k in range(SKIN.size() - 1, -1, -1):
		profile.append(Vector2(SKIN[k].x, SECTION - SKIN[k].y))
	var dirt := FastNoiseLite.new()
	dirt.seed = 4
	dirt.frequency = 1.0
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	for k in profile.size() - 1:
		var step: Vector2 = profile[k + 1] - profile[k]
		for end in 2:
			var p: Vector2 = profile[k + end]
			var y := i * SECTION + p.y
			for c in COLUMNS + 1:
				var x := (float(c) / COLUMNS - 0.5) * (WIDE - 0.004)
				var streak := 0.5 + 0.5 * dirt.get_noise_2d(x * 5.0, i * 9.0)
				var grime := 0.08 + 0.60 * exp(-y / (0.14 + 0.40 * streak)) + 0.75 * streak * streak * exp(-(SECTION - p.y) / 0.22)
				grime += 0.45 * dirt.get_noise_2d(x * 1.4 + 40.0, y * 1.8) + (0.16 if p.x < 0.015 else 0.0)
				var tone := OUTSIDE_PAINT.lerp(Color("23231d"), clampf(grime, 0.0, 0.85))
				tone = tone.lerp(Color("5a3a22"), clampf(1.4 * dirt.get_noise_2d(x * 7.0, 80.0) + 0.1, 0.0, 0.8) * exp(-y / 0.14))
				verts.append(Vector3(x, y, p.x))
				normals.append(Vector3(0, -step.x, step.y).normalized())
				colors.append(tone)
				if end == 1 and c > 0:
					var v := verts.size() - 1
					indices.append_array([v - COLUMNS - 2, v, v - COLUMNS - 1, v - COLUMNS - 2, v - 1, v])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = indices
	_ws._mesh(arrays, _ws._mat(Color.WHITE, 0.7), Vector3.ZERO, n)


## One section: pressed from a sheet, with a fold along its edges and two broad ribs. The ribs stand 12 mm out.
func _build_section(i: int, n: Node3D) -> void:
	var at := Vector3(0, i * SECTION, 0)
	var half := PackedVector2Array([Vector2(0.006, 0.004), Vector2(0.048, 0.004), Vector2(0.052, 0.008), Vector2(0.052, 0.070), Vector2(0.034, 0.084),
		Vector2(0.034, 0.158), Vector2(0.046, 0.172), Vector2(0.046, 0.228), Vector2(0.034, 0.242)])
	var profile := half.duplicate()
	for k in range(half.size() - 1, -1, -1):
		profile.append(Vector2(half[k].x, SECTION - half[k].y))
	var plate := Shapes.moulding(profile, WIDE - 0.004)
	# A little darker down between the ribs, where less light gets in.
	var colors := PackedColorArray()
	for v: Vector3 in plate[Mesh.ARRAY_VERTEX]:
		colors.append(PAINT.darkened(remap(v.z, 0.052, 0.034, 0.0, 0.16) if v.z > 0.03 else 0.6))
	plate[Mesh.ARRAY_COLOR] = colors
	_ws._mesh(plate, _ws._mat(Color.WHITE, 0.5), at, n)
	for x in STILES:
		var wide := 0.076 if absf(x) > 1.0 else 0.064
		_ws._box(Vector3(wide, SECTION - 0.010, FACE - 0.012), at + Vector3(x, SECTION * 0.5, FACE * 0.5 + 0.006), _ws._mat(PAINT.darkened(0.06), 0.5), n, 0.003)


## A small window in a rubber frame. Outside it is night: a little light in the sky, and none on the ground.
func _build_window(at: Vector3, n: Node3D, rough := 0.25) -> void:
	_ws._mesh(Shapes.loft([[0.472, 0.202, 0.040, 0.048], [0.478, 0.208, 0.043, 0.061], [0.486, 0.216, 0.047, 0.064], [0.520, 0.250, 0.064, 0.064],
		[0.530, 0.260, 0.069, 0.060], [0.530, 0.260, 0.069, 0.030]], false, false), _ws._mat(DARK, 0.5), at, n)
	var pane := Shapes.loft([[0.474, 0.204, 0.040, 0.049]], true, false)
	var colors := PackedColorArray()
	for v: Vector3 in pane[Mesh.ARRAY_VERTEX]:
		colors.append(Color("0a0d11").lerp(Color("24313f"), clampf(v.y / 0.204 + 0.5, 0.0, 1.0)))
	pane[Mesh.ARRAY_COLOR] = colors
	_ws._mesh(pane, _ws._mat(Color.WHITE, rough), at, n)


## A hinge over the joint between two sections. At the ends of the door (`side` is -1 or 1) it carries a roller too.
func _build_hinge(at: Vector3, side: float, n: Node3D) -> void:
	var zinc := _ws._mat(ZINC.darkened(0.12), 0.5)
	var h := Node3D.new()
	n.add_child(h)
	h.position = at + Vector3(0, 0, FACE)
	for s: float in [-1.0, 1.0]:
		_ws._box(Vector3(0.050, 0.058, 0.004), Vector3(0, s * 0.036, 0.002), zinc, h, 0.0)
		for x in [-0.014, 0.014]:
			_ws._bolt(Vector3(x, s * 0.050, 0.004), 0.0075, h)
	_ws._barrel(Vector3(-0.030, 0, 0.007), Vector3(0.030, 0, 0.007), 0.008, zinc, h)
	if side != 0.0:
		_build_roller(at.y, side, RAIL_Z, n)


## A roller on its stem, in a sleeve that is bolted to the end of the door. `z` is how far out it runs.
func _build_roller(y: float, side: float, z: float, n: Node3D) -> void:
	var zinc := _ws._mat(ZINC, 0.5)
	for x in [1.640, 1.684]:
		_ws._box(Vector3(0.004, 0.026, z - FACE + 0.010), Vector3(side * x, y, (FACE + z + 0.010) * 0.5), zinc, n, 0.0)
	_ws._barrel(Vector3(side * 1.632, y, z), Vector3(side * 1.692, y, z), 0.0085, zinc, n)
	_ws._barrel(Vector3(side * 1.692, y, z), Vector3(side * RAIL_X, y, z), 0.005, _ws._mat(Color("b4b8ba"), 0.25), n)
	_ws._barrel(Vector3(side * (RAIL_X - 0.007), y, z), Vector3(side * (RAIL_X + 0.007), y, z), 0.021, _ws._mat(Color("c4c2b4"), 0.5), n, 18)


## A rail on one side of the door: up the wall, round a curve and in under the ceiling, with what holds it up.
func _build_rail(side: float, n: Node3D) -> void:
	var zinc := _ws._mat(ZINC, 0.5)
	var high := BEND_AT + BEND
	# A channel that is open towards the door, with its lips turned in. The points are how far
	# out from the middle of the door, and how far out from the middle of the rail.
	var channel := PackedVector2Array([Vector2(1.752, -0.017), Vector2(1.752, -0.026), Vector2(1.784, -0.026), Vector2(1.784, 0.026), Vector2(1.752, 0.026), Vector2(1.752, 0.017),
		Vector2(1.755, 0.017), Vector2(1.755, 0.023), Vector2(1.781, 0.023), Vector2(1.781, -0.023), Vector2(1.755, -0.023), Vector2(1.755, -0.017), Vector2(1.752, -0.017)])
	var path := PackedVector2Array([Vector2(RAIL_Z, 0.02)])
	for i in 9:
		path.append(Vector2(RAIL_Z + BEND, BEND_AT) + Vector2.from_angle(PI - i * PI / 16.0) * BEND)
	path.append(Vector2(RAIL_END, high))
	_ws._mesh(_swept(channel, path, side), zinc, Vector3.ZERO, n)
	# The bottom roller and the top one, which is already in the curve.
	_build_roller(0.10, side, RAIL_Z, n)
	_build_roller(2.12, side, RAIL_Z + BEND - sqrt(BEND * BEND - 0.10 * 0.10), n)
	for y in [0.10, 2.12]:
		_ws._box(Vector3(0.056, 0.080, 0.004), Vector3(side * 1.662, y, FACE + 0.002), zinc, n, 0.0)
		for k: float in [-1.0, 1.0]:
			_ws._bolt(Vector3(side * 1.662, y + k * 0.028, FACE + 0.004), 0.0065, n)
	# Perforated angle iron holds it to the wall.
	_ws._box(Vector3(0.048, high, 0.004), Vector3(side * 1.812, high * 0.5, 0.002), zinc, n, 0.0)
	_ws._box(Vector3(0.004, 2.10, 0.080), Vector3(side * 1.788, 1.05, 0.042), zinc, n, 0.0)
	_slots(Vector3(side * 1.814, 0.06, 0.0052), Vector3(side * 1.814, high - 0.06, 0.0052), Vector3.BACK, n)
	for y in [0.21, 0.81, 1.41, 2.01]:
		_ws._bolt(Vector3(side * 1.814, y, 0.004), 0.011, n)
	# And the same hangs it from the ceiling, twice.
	for z: float in [1.20, RAIL_END - 0.06]:
		_ws._box(Vector3(0.004, Quarters.HEIGHT - high + 0.03, 0.040), Vector3(side * 1.788, (Quarters.HEIGHT + high - 0.03) * 0.5, z), zinc, n, 0.0)
		_ws._box(Vector3(0.036, Quarters.HEIGHT - high - 0.03, 0.004), Vector3(side * 1.806, (Quarters.HEIGHT + high + 0.03) * 0.5, z - 0.018), zinc, n, 0.0)
		_ws._box(Vector3(0.090, 0.004, 0.044), Vector3(side * 1.820, Quarters.HEIGHT - 0.002, z), zinc, n, 0.0)
		_slots(Vector3(side * 1.7855, high + 0.05, z + 0.002), Vector3(side * 1.7855, Quarters.HEIGHT - 0.03, z + 0.002), Vector3.LEFT * side, n)
		_slots(Vector3(side * 1.8085, high + 0.05, z - 0.0155), Vector3(side * 1.8085, Quarters.HEIGHT - 0.03, z - 0.0155), Vector3.BACK, n)
	# A brace, so that it doesn't sway, and a stop at the end.
	var brace := _ws._box(Vector3(0.004, 0.030, 0.475), Vector3(side * 1.793, (Quarters.HEIGHT + high) * 0.5, RAIL_END - 0.285), zinc, n, 0.0)
	brace.rotation.x = atan2(Quarters.HEIGHT - high, 0.43)
	_ws._barrel(Vector3(side * 1.740, high, RAIL_END - 0.02), Vector3(side * 1.796, high, RAIL_END - 0.02), 0.008, _ws._mat(Color("b4b8ba"), 0.25), n)
	# The cable that lifts the door, from the drum over it down to the bottom roller.
	_ws._barrel(Vector3(side * 1.722, 0.10, 0.066), Vector3(side * 1.722, SHAFT.y, 0.066), 0.0028, _ws._mat(Color("5a5f60"), 0.5), n, 6)
	_ws._barrel(Vector3(side * 1.714, 0.10, RAIL_Z), Vector3(side * 1.730, 0.10, RAIL_Z), 0.022, zinc, n)
	# The end of the shaft, on a plate that stands out from the wall.
	_ws._box(Vector3(0.004, 0.190, 0.165), Vector3(side * 1.794, 2.375, 0.0825), zinc, n, 0.0)
	_ws._box(Vector3(0.046, 0.190, 0.004), Vector3(side * 1.813, 2.375, 0.004), zinc, n, 0.0)
	_ws._barrel(Vector3(side * 1.780, SHAFT.y, SHAFT.z), Vector3(side * 1.802, SHAFT.y, SHAFT.z), 0.026, _ws._mat(DARK, 0.5), n, 16)
	# The drum, with a groove for each turn of the cable.
	var drum := [[0.0, 0.0], [0.030, 0.0], [0.034, 0.004], [0.034, 0.012], [0.044, 0.014]]
	for k in 3:
		drum.append([0.048, 0.018 + k * 0.009])
		drum.append([0.044, 0.0225 + k * 0.009])
	drum.append_array([[0.053, 0.044], [0.053, 0.048], [0.0, 0.048]])
	var turned := _ws._mesh(Shapes.turned(drum, 14), _ws._mat(Color("9a9d9b"), 0.5), Vector3(side * 1.698, SHAFT.y, SHAFT.z), n)
	turned.rotation.z = -side * PI * 0.5


## The two springs on the shaft over the door. They are wound up when it is down.
func _build_spring(n: Node3D) -> void:
	var zinc := _ws._mat(ZINC, 0.5)
	_ws._barrel(SHAFT - Vector3(1.835, 0, 0), SHAFT + Vector3(1.835, 0, 0), 0.0127, _ws._mat(Color("b4b8ba"), 0.25), n, 12)
	# The bracket in the middle, on a plank that is bolted to the wall.
	_ws._box(Vector3(0.150, 0.230, 0.030), Vector3(0, 2.365, 0.015), _ws._mat(Color("6f5a40"), 0.5), n, 0.004)
	_ws._box(Vector3(0.070, 0.180, 0.004), Vector3(0, 2.365, 0.032), zinc, n, 0.001)
	_ws._box(Vector3(0.005, 0.110, 0.115), Vector3(0, 2.375, 0.090), zinc, n, 0.001)
	for y in [2.295, 2.435]:
		_ws._bolt(Vector3(0.020, y, 0.034), 0.010, n)
	const LONG := 0.80
	const PITCH := 0.020  # more than twice what it is, or it would shimmer
	for s: float in [-1.0, 1.0]:
		var coils := []
		var turns := int(LONG / PITCH)
		for i in turns:
			coils.append([0.0290, i * PITCH])
			coils.append([0.0335, (i + 0.5) * PITCH])
		coils.append([0.0290, LONG])
		var from := SHAFT + Vector3(s * 0.040, 0, 0)
		var spring := _ws._mesh(Shapes.turned(coils, 7), _ws._mat(Color("4c5152"), 0.5), from, n)
		spring.rotation.z = -s * PI * 0.5
		# The cones that hold its ends. The outer one is what they turn to wind it.
		var plug := _ws._mesh(Shapes.turned([[0.0, -0.036], [0.038, -0.036], [0.038, -0.028], [0.031, -0.024], [0.029, 0.0]], 16), _ws._mat(Color("9a9d9b"), 0.5), from, n)
		plug.rotation.z = -s * PI * 0.5
		var cone := _ws._mesh(Shapes.turned([[0.029, 0.0], [0.035, 0.004], [0.035, 0.016], [0.026, 0.024], [0.026, 0.052], [0.023, 0.056], [0.0, 0.056]], 16),
			_ws._mat(Color("8c2f2a"), 0.5), from + Vector3(s * LONG, 0, 0), n)
		cone.rotation.z = -s * PI * 0.5
		for a: float in [0.6, 0.6 + PI * 0.5, 0.6 + PI]:
			var out := Vector3(0, sin(a), cos(a))
			var hub := from + Vector3(s * (LONG + 0.038), 0, 0)
			_ws._barrel(hub + out * 0.020, hub + out * 0.036, 0.006, _ws._mat(Color("b4b8ba"), 0.25), n, 6)
		# The stripe that was painted straight along it. It shows how many turns it has been wound.
		var stripe := []
		for i in 5 * 9 + 1:
			var a := i * TAU / 9.0
			stripe.append(from + Vector3(s * (0.01 + (LONG - 0.02) * i / 45.0), sin(a) * 0.0315, cos(a) * 0.0315))
		_ws._mesh(Shapes.tube(stripe, 0.0042, 1, 3), _ws._mat(Color("b5a04a"), 0.5), Vector3.ZERO, n)


## The lock in the middle: a handle that draws a bolt out of the rail on either side. Under it are the handle
## to lift with, and the rope to pull the door down by.
func _build_lock(n: Node3D) -> void:
	var zinc := _ws._mat(ZINC, 0.5)
	var black := _ws._mat(Color("2a2c2d"), 0.5)
	const Y := SECTION * 1.5
	const ROD := 0.080
	_ws._mesh(Shapes.loft([[0.112, 0.112, 0.010, 0.066], [0.118, 0.118, 0.013, 0.063], [0.118, 0.118, 0.013, 0.034]]), zinc, Vector3(0, Y, 0), n)
	for x in [-0.044, 0.044]:
		for y in [-0.044, 0.044]:
			_ws._bolt(Vector3(x, Y + y, 0.066), 0.0055, n)
	_ws._turned([[0.036, 0.066], [0.036, 0.074], [0.034, 0.076], [0.0, 0.076]], Vector3(0, Y, 0), _ws._mat(Color("b4b8ba"), 0.25), n, 24)
	_ws._turned([[0.015, 0.076], [0.013, 0.082], [0.011, 0.112], [0.0, 0.112]], Vector3(0, Y, 0), black, n, 16)
	var grip := _ws._mesh(Shapes.turned([[0.0, -0.062], [0.008, -0.060], [0.0115, -0.052], [0.0105, -0.025], [0.0125, 0.0], [0.0105, 0.025], [0.0115, 0.052], [0.008, 0.060], [0.0, 0.062]], 14),
		black, Vector3(0, Y, 0.118), n)
	grip.rotation.z = 0.06
	for s: float in [-1.0, 1.0]:
		# The rod is pinned to the edge of the disc, so one is a little higher than the other.
		var y := Y + s * 0.024
		_ws._barrel(Vector3(s * 0.004, y, ROD), Vector3(s * 1.60, y, ROD), 0.005, _ws._mat(Color("b4b8ba"), 0.25), n, 8)
		_ws._turned([[0.008, 0.074], [0.008, 0.087], [0.006, 0.089], [0.0, 0.089]], Vector3(s * 0.004, y, 0), zinc, n, 10)
		_ws._box(Vector3(0.024, 0.030, ROD + 0.010 - FACE), Vector3(s * 0.567, y, (FACE + ROD + 0.010) * 0.5), zinc, n, 0.003)
		_ws._box(Vector3(0.076, 0.062, 0.004), Vector3(s * 1.658, y, FACE + 0.002), zinc, n, 0.0)
		_ws._box(Vector3(0.050, 0.030, ROD + 0.013 - FACE), Vector3(s * 1.660, y, (FACE + ROD + 0.013) * 0.5), zinc, n, 0.004)
		for k: float in [-1.0, 1.0]:
			_ws._bolt(Vector3(s * 1.658, y + k * 0.023, FACE + 0.004), 0.0055, n)
		_ws._barrel(Vector3(s * 1.60, y, ROD), Vector3(s * 1.783, y, ROD), 0.0075, _ws._mat(Color("b4b8ba"), 0.25), n, 10)
	# The handle on the bottom section.
	var low := SECTION * 0.5
	for x in [-0.075, 0.075]:
		_ws._box(Vector3(0.036, 0.030, 0.006), Vector3(x, low, 0.037), black, n, 0.002)
	_ws._mesh(Shapes.tube([Vector3(-0.075, low, 0.038), Vector3(-0.070, low, 0.066), Vector3(-0.045, low, 0.080), Vector3(0.045, low, 0.080), Vector3(0.070, low, 0.066), Vector3(0.075, low, 0.038)],
		0.0075, 3, 8), black, Vector3.ZERO, n)
	# The rope is tied to it, and hangs over a hook.
	var hemp := _ws._mat(Color("a08c62"), 0.9)
	var hook := Vector3(0.330, SECTION * 2.0 - 0.036, 0.052)
	_ws._box(Vector3(0.022, 0.044, 0.004), hook + Vector3(0, 0, 0.002), zinc, n, 0.0015)
	_ws._mesh(Shapes.tube([hook + Vector3(0, -0.006, 0.0), hook + Vector3(0, -0.012, 0.024), hook + Vector3(0, -0.008, 0.044), hook + Vector3(0, 0.014, 0.052)], 0.0035, 3, 6), zinc, Vector3.ZERO, n)
	var over := hook + Vector3(0, 0.002, 0.028)
	_ws._mesh(Shapes.tube([Vector3(0.052, low - 0.004, 0.092), Vector3(0.075, low - 0.075, 0.088), Vector3(0.150, low - 0.115, 0.075), Vector3(0.225, low + 0.02, 0.080), Vector3(0.290, 0.70, 0.095),
		over + Vector3(-0.012, -0.03, 0.006), over + Vector3(0, 0.002, 0), over + Vector3(0.010, -0.03, 0.010), Vector3(0.345, 0.93, 0.098), Vector3(0.344, 0.76, 0.100)], 0.0048, 4, 6), hemp, Vector3.ZERO, n)
	for k in 3:
		_ws._mesh(Shapes.lathe([[0.0085, -0.004], [0.0125, 0.0], [0.0085, 0.004]], 12), hemp, Vector3(0.044 + k * 0.007, low, 0.080), n).rotation.z = PI * 0.5
	_ws._mesh(Shapes.turned([[0.0, -0.042], [0.013, -0.041], [0.0165, -0.034], [0.0135, 0.0], [0.0165, 0.034], [0.013, 0.041], [0.0, 0.042]], 14), _ws._mat(Color("7a5636"), 0.5), Vector3(0.344, 0.725, 0.100), n).rotation.z = 0.05
	_ws._ball(0.0095, Vector3(0.344, 0.676, 0.100), hemp, n, 8)


## The holes in perforated angle iron, from a up to b. They are only dark, and lie just in front of it.
func _slots(a: Vector3, b: Vector3, facing: Vector3, parent: Node3D) -> void:
	var count := maxi(1, int(a.distance_to(b) / 0.09))
	for i in count + 1:
		_ws._quad(Vector2(0.011, 0.026), a.lerp(b, float(i) / count), _ws._mat(Color("353939"), 0.5), parent).rotation.y = atan2(facing.x, facing.z)


## A bar with the cross-section `profile` that follows a path: x is how far to the `side`, and y how far to the left of the
## path, which is given as (z, y).
func _swept(profile: PackedVector2Array, path: PackedVector2Array, side: float) -> Array:
	var ups := PackedVector2Array()
	for i in path.size():
		var a := (path[i] - path[maxi(i - 1, 0)]).normalized()
		var b := (path[mini(i + 1, path.size() - 1)] - path[i]).normalized()
		ups.append((a + b).normalized().orthogonal())
	var to := func(across: Vector2, i: int) -> Vector3:
		return Vector3(side * across.x, ups[i].y * across.y, ups[i].x * across.y)
	var st := Shapes._begin()
	for i in path.size() - 1:
		for k in profile.size() - 1:
			var p := profile[k]
			var q := profile[k + 1]
			var out := (q - p).normalized().orthogonal()
			var here := Vector3(0, path[i].y, path[i].x)
			var there := Vector3(0, path[i + 1].y, path[i + 1].x)
			var n0: Vector3 = to.call(out, i)
			var n1: Vector3 = to.call(out, i + 1)
			Shapes._quad(st, here + to.call(p, i), here + to.call(q, i), there + to.call(q, i + 1), there + to.call(p, i + 1), n0, n0, n1, n1)
	return st.commit_to_arrays()


static func _draw_sheet(c: Control, ws: Workshop) -> void:
	var ink := Workshop.PRINT
	# The plate of the maker.
	c.draw_rect(MAKER, Color("26343f"))
	c.draw_rect(MAKER.grow(-5), Color("a9aca6"), false, 2.0)
	var o := MAKER.position
	ws._centred(c, "CORVAL PORT", o.y + 37, MAKER.size.x, 27, Color("c9cbc4"), o.x)
	ws._centred(c, "340 x 220   No. 4471   1985", o.y + 66, MAKER.size.x, 15, Color("a9aca6"), o.x)
	# The warning about the spring.
	o = WARNING.position
	c.draw_rect(WARNING, Color("b0912f"))
	c.draw_rect(WARNING.grow(-4), ink, false, 3.0)
	c.draw_colored_polygon(PackedVector2Array([o + Vector2(42, 16), o + Vector2(70, 66), o + Vector2(14, 66)]), ink)
	c.draw_rect(Rect2(o + Vector2(39.5, 32), Vector2(5, 17)), Color("b0912f"))
	c.draw_rect(Rect2(o + Vector2(39.5, 53), Vector2(5, 5)), Color("b0912f"))
	ws._centred(c, "SPRING UNDER TENSION", o.y + 38, 168, 13, ink, o.x + 76)
	ws._centred(c, "Do not loosen", o.y + 60, 168, 14, ink, o.x + 76)
