class_name Outhouse
extends RefCounted
## The garage and the utility room behind it: the big door, the fuse box, the tank for hot water, and
## the bags of grit and salt.
##
## Built with the station's own functions, as the other rooms are. What they share is in quarters.gd.

var _q: Quarters
var _st: Station


func _init(quarters: Quarters) -> void:
	_q = quarters
	_st = quarters._st


## It is empty, but for what the car left on the floor. The big door, on the side of the road, is shut.
func build_garage() -> void:
	var r: Rect2 = FloorPlan.ROOMS.garage
	_q._shell("garage", _st._grained(Color("a5a598"), "plaster", 3.0), _st._grained(Color("77776f"), "speck", 1.6), false)
	_q._batten("garage light", r.get_center(), 1.54, true, 0.95, 8.0)
	_st._build_switch("garage light")
	_st._exit_sign(_st._on_wall(Vector3(r.position.x, 0, FloorPlan.DOORS["garage door"].z), PI * 0.5))
	_build_garage_door()
	_build_garage_floor()


# --- the big door ---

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
const ZINC := Color("868c8c")
const DARK := Color("1f2221")
const PRINTS := Vector2i(512, 384)  ## All the print in the garage, and where on it things are.
const DIAL := Rect2(0, 0, 256, 256)
const MAKER := Rect2(256, 0, 256, 88)
const WARNING := Rect2(256, 88, 256, 84)
const HEATER := Rect2(256, 172, 256, 84)


## Four steel sections that roll up under the ceiling on two rails, with a spring over them that carries the weight.
func _build_garage_door() -> void:
	var r: Rect2 = FloorPlan.ROOMS.garage
	var n := _st._on_wall(Vector3(r.get_center().x, 0, r.position.y), 0.0)
	var prints := _st._drawn(PRINTS, func(c: Control) -> void: _draw_garage_prints(c))  # which keeps this object until it is drawn
	var paint := _st._mat(PAINT, 0.5)
	var zinc := _st._mat(ZINC, 0.5)
	var dark := _st._mat(DARK, 0.5)
	# What shows in the joints and at the sides: the rubber that keeps out the wind.
	_st._box(Vector3(WIDE + 0.19, TALL + 0.03, 0.012), Vector3(0, (TALL + 0.03) * 0.5, 0.006), dark, n, 0.0)
	for i in 4:
		_build_section(i, n)
	_build_window(Vector3(-1.113, SECTION * 2.5, 0), n)
	_build_window(Vector3(1.113, SECTION * 2.5, 0), n)
	# The seal along the bottom, in its strip of aluminium.
	var lip := PackedVector2Array([Vector2(0.012, 0.002), Vector2(0.050, 0.002)])
	lip.append_array(Shapes.arc(Vector2(0.050, 0.014), 0.012, -1.0, 1.0, 6))
	lip.append(Vector2(0.012, 0.030))
	_st._mesh(Shapes.moulding(lip, WIDE), dark, Vector3.ZERO, n)
	_st._box(Vector3(WIDE, 0.022, 0.006), Vector3(0, 0.036, 0.058), zinc, n, 0.002)
	var foot := _st._mesh(Shapes.halo(Vector2(WIDE, 0.10), 0.10, 0.9), _st._blob, Vector3(0, 0.0042, 0.03), n)
	foot.rotation.x = -PI * 0.5
	for x in STILES:
		var side := signf(x) if absf(x) > 1.0 else 0.0
		for i in 3:
			_build_hinge(Vector3(x, (i + 1) * SECTION, 0), side, n)
	for s: float in [-1.0, 1.0]:
		_build_rail(s, n)
	_build_spring(n)
	_build_lock(n)
	_st._mesh(Shapes.sheet(Vector2(0.16, 0.055), _st._portion(MAKER, PRINTS), _st._level, 1), prints, Vector3(0, SECTION * 3.5, 0.0355), n)
	_st._mesh(Shapes.sheet(Vector2(0.19, 0.0625), _st._portion(WARNING, PRINTS), _st._level, 1), prints, Vector3(-1.113, SECTION * 3.5, 0.0355), n)
	_build_heater(Vector3(2.45, 1.42, 0), prints, n)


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
	_st._mesh(plate, _st._mat(Color.WHITE, 0.5), at, n)
	for x in STILES:
		var wide := 0.076 if absf(x) > 1.0 else 0.064
		_st._box(Vector3(wide, SECTION - 0.010, FACE - 0.012), at + Vector3(x, SECTION * 0.5, FACE * 0.5 + 0.006), _st._mat(PAINT.darkened(0.06), 0.5), n, 0.003)


## A small window in a rubber frame. Outside it is night: a little light in the sky, and none on the ground.
func _build_window(at: Vector3, n: Node3D) -> void:
	_st._mesh(Shapes.loft([[0.472, 0.202, 0.040, 0.048], [0.478, 0.208, 0.043, 0.061], [0.486, 0.216, 0.047, 0.064], [0.520, 0.250, 0.064, 0.064],
		[0.530, 0.260, 0.069, 0.060], [0.530, 0.260, 0.069, 0.030]], false, false), _st._mat(DARK, 0.5), at, n)
	var pane := Shapes.loft([[0.474, 0.204, 0.040, 0.049]], true, false)
	var colors := PackedColorArray()
	for v: Vector3 in pane[Mesh.ARRAY_VERTEX]:
		colors.append(Color("0a0d11").lerp(Color("24313f"), clampf(v.y / 0.204 + 0.5, 0.0, 1.0)))
	pane[Mesh.ARRAY_COLOR] = colors
	_st._mesh(pane, _st._mat(Color.WHITE, 0.25), at, n)


## A hinge over the joint between two sections. At the ends of the door (`side` is -1 or 1) it carries a roller too.
func _build_hinge(at: Vector3, side: float, n: Node3D) -> void:
	var zinc := _st._mat(ZINC.darkened(0.12), 0.5)
	var h := Node3D.new()
	n.add_child(h)
	h.position = at + Vector3(0, 0, FACE)
	for s: float in [-1.0, 1.0]:
		_st._box(Vector3(0.050, 0.058, 0.004), Vector3(0, s * 0.036, 0.002), zinc, h, 0.0)
		for x in [-0.014, 0.014]:
			_bolt(Vector3(x, s * 0.050, 0.004), 0.0075, h)
	_barrel(Vector3(-0.030, 0, 0.007), Vector3(0.030, 0, 0.007), 0.008, zinc, h)
	if side != 0.0:
		_build_roller(at.y, side, RAIL_Z, n)


## A roller on its stem, in a sleeve that is bolted to the end of the door. `z` is how far out it runs.
func _build_roller(y: float, side: float, z: float, n: Node3D) -> void:
	var zinc := _st._mat(ZINC, 0.5)
	for x in [1.640, 1.684]:
		_st._box(Vector3(0.004, 0.026, z - FACE + 0.010), Vector3(side * x, y, (FACE + z + 0.010) * 0.5), zinc, n, 0.0)
	_barrel(Vector3(side * 1.632, y, z), Vector3(side * 1.692, y, z), 0.0085, zinc, n)
	_barrel(Vector3(side * 1.692, y, z), Vector3(side * RAIL_X, y, z), 0.005, _q._steel, n)
	_barrel(Vector3(side * (RAIL_X - 0.007), y, z), Vector3(side * (RAIL_X + 0.007), y, z), 0.021, _st._mat(Color("c4c2b4"), 0.5), n, 18)


## A rail on one side of the door: up the wall, round a curve and in under the ceiling, with what holds it up.
func _build_rail(side: float, n: Node3D) -> void:
	var zinc := _st._mat(ZINC, 0.5)
	var high := BEND_AT + BEND
	# A channel that is open towards the door, with its lips turned in. The points are how far
	# out from the middle of the door, and how far out from the middle of the rail.
	var channel := PackedVector2Array([Vector2(1.752, -0.017), Vector2(1.752, -0.026), Vector2(1.784, -0.026), Vector2(1.784, 0.026), Vector2(1.752, 0.026), Vector2(1.752, 0.017),
		Vector2(1.755, 0.017), Vector2(1.755, 0.023), Vector2(1.781, 0.023), Vector2(1.781, -0.023), Vector2(1.755, -0.023), Vector2(1.755, -0.017), Vector2(1.752, -0.017)])
	var path := PackedVector2Array([Vector2(RAIL_Z, 0.02)])
	for i in 9:
		path.append(Vector2(RAIL_Z + BEND, BEND_AT) + Vector2.from_angle(PI - i * PI / 16.0) * BEND)
	path.append(Vector2(RAIL_END, high))
	_st._mesh(_swept(channel, path, side), zinc, Vector3.ZERO, n)
	# The bottom roller and the top one, which is already in the curve.
	_build_roller(0.10, side, RAIL_Z, n)
	_build_roller(2.12, side, RAIL_Z + BEND - sqrt(BEND * BEND - 0.10 * 0.10), n)
	for y in [0.10, 2.12]:
		_st._box(Vector3(0.056, 0.080, 0.004), Vector3(side * 1.662, y, FACE + 0.002), zinc, n, 0.0)
		for k: float in [-1.0, 1.0]:
			_bolt(Vector3(side * 1.662, y + k * 0.028, FACE + 0.004), 0.0065, n)
	# Perforated angle iron holds it to the wall.
	_st._box(Vector3(0.048, high, 0.004), Vector3(side * 1.812, high * 0.5, 0.002), zinc, n, 0.0)
	_st._box(Vector3(0.004, 2.10, 0.080), Vector3(side * 1.788, 1.05, 0.042), zinc, n, 0.0)
	_slots(Vector3(side * 1.814, 0.06, 0.0052), Vector3(side * 1.814, high - 0.06, 0.0052), Vector3.BACK, n)
	for y in [0.21, 0.81, 1.41, 2.01]:
		_bolt(Vector3(side * 1.814, y, 0.004), 0.011, n)
	# And the same hangs it from the ceiling, twice.
	for z: float in [1.20, RAIL_END - 0.06]:
		_st._box(Vector3(0.004, Quarters.HEIGHT - high + 0.03, 0.040), Vector3(side * 1.788, (Quarters.HEIGHT + high - 0.03) * 0.5, z), zinc, n, 0.0)
		_st._box(Vector3(0.036, Quarters.HEIGHT - high - 0.03, 0.004), Vector3(side * 1.806, (Quarters.HEIGHT + high + 0.03) * 0.5, z - 0.018), zinc, n, 0.0)
		_st._box(Vector3(0.090, 0.004, 0.044), Vector3(side * 1.820, Quarters.HEIGHT - 0.002, z), zinc, n, 0.0)
		_slots(Vector3(side * 1.7855, high + 0.05, z + 0.002), Vector3(side * 1.7855, Quarters.HEIGHT - 0.03, z + 0.002), Vector3.LEFT * side, n)
		_slots(Vector3(side * 1.8085, high + 0.05, z - 0.0155), Vector3(side * 1.8085, Quarters.HEIGHT - 0.03, z - 0.0155), Vector3.BACK, n)
	# A brace, so that it doesn't sway, and a stop at the end.
	var brace := _st._box(Vector3(0.004, 0.030, 0.475), Vector3(side * 1.793, (Quarters.HEIGHT + high) * 0.5, RAIL_END - 0.285), zinc, n, 0.0)
	brace.rotation.x = atan2(Quarters.HEIGHT - high, 0.43)
	_barrel(Vector3(side * 1.740, high, RAIL_END - 0.02), Vector3(side * 1.796, high, RAIL_END - 0.02), 0.008, _q._steel, n)
	# The cable that lifts the door, from the drum over it down to the bottom roller.
	_barrel(Vector3(side * 1.722, 0.10, 0.066), Vector3(side * 1.722, SHAFT.y, 0.066), 0.0028, _st._mat(Color("5a5f60"), 0.5), n, 6)
	_barrel(Vector3(side * 1.714, 0.10, RAIL_Z), Vector3(side * 1.730, 0.10, RAIL_Z), 0.022, zinc, n)
	# The end of the shaft, on a plate that stands out from the wall.
	_st._box(Vector3(0.004, 0.190, 0.165), Vector3(side * 1.794, 2.375, 0.0825), zinc, n, 0.0)
	_st._box(Vector3(0.046, 0.190, 0.004), Vector3(side * 1.813, 2.375, 0.004), zinc, n, 0.0)
	_barrel(Vector3(side * 1.780, SHAFT.y, SHAFT.z), Vector3(side * 1.802, SHAFT.y, SHAFT.z), 0.026, _st._mat(DARK, 0.5), n, 16)
	# The drum, with a groove for each turn of the cable.
	var drum := [[0.0, 0.0], [0.030, 0.0], [0.034, 0.004], [0.034, 0.012], [0.044, 0.014]]
	for k in 3:
		drum.append([0.048, 0.018 + k * 0.009])
		drum.append([0.044, 0.0225 + k * 0.009])
	drum.append_array([[0.053, 0.044], [0.053, 0.048], [0.0, 0.048]])
	var turned := _st._mesh(Shapes.turned(drum, 14), _st._mat(Color("9a9d9b"), 0.5), Vector3(side * 1.698, SHAFT.y, SHAFT.z), n)
	turned.rotation.z = -side * PI * 0.5


## The two springs on the shaft over the door. They are wound up when it is down.
func _build_spring(n: Node3D) -> void:
	var zinc := _st._mat(ZINC, 0.5)
	_barrel(SHAFT - Vector3(1.835, 0, 0), SHAFT + Vector3(1.835, 0, 0), 0.0127, _q._steel, n, 12)
	# The bracket in the middle, on a plank that is bolted to the wall.
	_st._box(Vector3(0.150, 0.230, 0.030), Vector3(0, 2.365, 0.015), _st._mat(Color("6f5a40"), 0.5), n, 0.004)
	_st._box(Vector3(0.070, 0.180, 0.004), Vector3(0, 2.365, 0.032), zinc, n, 0.001)
	_st._box(Vector3(0.005, 0.110, 0.115), Vector3(0, 2.375, 0.090), zinc, n, 0.001)
	for y in [2.295, 2.435]:
		_bolt(Vector3(0.020, y, 0.034), 0.010, n)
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
		var spring := _st._mesh(Shapes.turned(coils, 7), _st._mat(Color("4c5152"), 0.5), from, n)
		spring.rotation.z = -s * PI * 0.5
		# The cones that hold its ends. The outer one is what they turn to wind it.
		var plug := _st._mesh(Shapes.turned([[0.0, -0.036], [0.038, -0.036], [0.038, -0.028], [0.031, -0.024], [0.029, 0.0]], 16), _st._mat(Color("9a9d9b"), 0.5), from, n)
		plug.rotation.z = -s * PI * 0.5
		var cone := _st._mesh(Shapes.turned([[0.029, 0.0], [0.035, 0.004], [0.035, 0.016], [0.026, 0.024], [0.026, 0.052], [0.023, 0.056], [0.0, 0.056]], 16),
			_st._mat(Color("8c2f2a"), 0.5), from + Vector3(s * LONG, 0, 0), n)
		cone.rotation.z = -s * PI * 0.5
		for a: float in [0.6, 0.6 + PI * 0.5, 0.6 + PI]:
			var out := Vector3(0, sin(a), cos(a))
			var hub := from + Vector3(s * (LONG + 0.038), 0, 0)
			_barrel(hub + out * 0.020, hub + out * 0.036, 0.006, _q._steel, n, 6)
		# The stripe that was painted straight along it. It shows how many turns it has been wound.
		var stripe := []
		for i in 5 * 9 + 1:
			var a := i * TAU / 9.0
			stripe.append(from + Vector3(s * (0.01 + (LONG - 0.02) * i / 45.0), sin(a) * 0.0315, cos(a) * 0.0315))
		_st._mesh(Shapes.tube(stripe, 0.0042, 1, 3), _st._mat(Color("b5a04a"), 0.5), Vector3.ZERO, n)


## The lock in the middle: a handle that draws a bolt out of the rail on either side. Under it are the handle
## to lift with, and the rope to pull the door down by.
func _build_lock(n: Node3D) -> void:
	var zinc := _st._mat(ZINC, 0.5)
	var black := _st._mat(Color("2a2c2d"), 0.5)
	const Y := SECTION * 1.5
	const ROD := 0.080
	_st._mesh(Shapes.loft([[0.112, 0.112, 0.010, 0.066], [0.118, 0.118, 0.013, 0.063], [0.118, 0.118, 0.013, 0.034]]), zinc, Vector3(0, Y, 0), n)
	for x in [-0.044, 0.044]:
		for y in [-0.044, 0.044]:
			_bolt(Vector3(x, Y + y, 0.066), 0.0055, n)
	_st._turned([[0.036, 0.066], [0.036, 0.074], [0.034, 0.076], [0.0, 0.076]], Vector3(0, Y, 0), _q._steel, n, 24)
	_st._turned([[0.015, 0.076], [0.013, 0.082], [0.011, 0.112], [0.0, 0.112]], Vector3(0, Y, 0), black, n, 16)
	var grip := _st._mesh(Shapes.turned([[0.0, -0.062], [0.008, -0.060], [0.0115, -0.052], [0.0105, -0.025], [0.0125, 0.0], [0.0105, 0.025], [0.0115, 0.052], [0.008, 0.060], [0.0, 0.062]], 14),
		black, Vector3(0, Y, 0.118), n)
	grip.rotation.z = 0.06
	for s: float in [-1.0, 1.0]:
		# The rod is pinned to the edge of the disc, so one is a little higher than the other.
		var y := Y + s * 0.024
		_barrel(Vector3(s * 0.004, y, ROD), Vector3(s * 1.60, y, ROD), 0.005, _q._steel, n, 8)
		_st._turned([[0.008, 0.074], [0.008, 0.087], [0.006, 0.089], [0.0, 0.089]], Vector3(s * 0.004, y, 0), zinc, n, 10)
		_st._box(Vector3(0.024, 0.030, ROD + 0.010 - FACE), Vector3(s * 0.567, y, (FACE + ROD + 0.010) * 0.5), zinc, n, 0.003)
		_st._box(Vector3(0.076, 0.062, 0.004), Vector3(s * 1.658, y, FACE + 0.002), zinc, n, 0.0)
		_st._box(Vector3(0.050, 0.030, ROD + 0.013 - FACE), Vector3(s * 1.660, y, (FACE + ROD + 0.013) * 0.5), zinc, n, 0.004)
		for k: float in [-1.0, 1.0]:
			_bolt(Vector3(s * 1.658, y + k * 0.023, FACE + 0.004), 0.0055, n)
		_barrel(Vector3(s * 1.60, y, ROD), Vector3(s * 1.783, y, ROD), 0.0075, _q._steel, n, 10)
	# The handle on the bottom section.
	var low := SECTION * 0.5
	for x in [-0.075, 0.075]:
		_st._box(Vector3(0.036, 0.030, 0.006), Vector3(x, low, 0.037), black, n, 0.002)
	_st._mesh(Shapes.tube([Vector3(-0.075, low, 0.038), Vector3(-0.070, low, 0.066), Vector3(-0.045, low, 0.080), Vector3(0.045, low, 0.080), Vector3(0.070, low, 0.066), Vector3(0.075, low, 0.038)],
		0.0075, 3, 8), black, Vector3.ZERO, n)
	# The rope is tied to it, and hangs over a hook.
	var hemp := _st._mat(Color("a08c62"), 0.9)
	var hook := Vector3(0.330, SECTION * 2.0 - 0.036, 0.052)
	_st._box(Vector3(0.022, 0.044, 0.004), hook + Vector3(0, 0, 0.002), zinc, n, 0.0015)
	_st._mesh(Shapes.tube([hook + Vector3(0, -0.006, 0.0), hook + Vector3(0, -0.012, 0.024), hook + Vector3(0, -0.008, 0.044), hook + Vector3(0, 0.014, 0.052)], 0.0035, 3, 6), zinc, Vector3.ZERO, n)
	var over := hook + Vector3(0, 0.002, 0.028)
	_st._mesh(Shapes.tube([Vector3(0.052, low - 0.004, 0.092), Vector3(0.075, low - 0.075, 0.088), Vector3(0.150, low - 0.115, 0.075), Vector3(0.225, low + 0.02, 0.080), Vector3(0.290, 0.70, 0.095),
		over + Vector3(-0.012, -0.03, 0.006), over + Vector3(0, 0.002, 0), over + Vector3(0.010, -0.03, 0.010), Vector3(0.345, 0.93, 0.098), Vector3(0.344, 0.76, 0.100)], 0.0048, 4, 6), hemp, Vector3.ZERO, n)
	for k in 3:
		_st._mesh(Shapes.lathe([[0.0085, -0.004], [0.0125, 0.0], [0.0085, 0.004]], 12), hemp, Vector3(0.044 + k * 0.007, low, 0.080), n).rotation.z = PI * 0.5
	_st._mesh(Shapes.turned([[0.0, -0.042], [0.013, -0.041], [0.0165, -0.034], [0.0135, 0.0], [0.0165, 0.034], [0.013, 0.041], [0.0, 0.042]], 14), _st._mat(Color("7a5636"), 0.5), Vector3(0.344, 0.725, 0.100), n).rotation.z = 0.05
	_st._ball(0.0095, Vector3(0.344, 0.676, 0.100), hemp, n, 8)


# --- on the wall beside it ---

## The timer for the heater in the engine, which goes on two hours before you drive off, and its cable.
func _build_heater(at: Vector3, prints: Material, n: Node3D) -> void:
	var ivory := _st._mat(Color("b9b6a4"), 0.5)
	var dark := _st._mat(DARK, 0.5)
	var b := Node3D.new()
	n.add_child(b)
	b.position = at
	_st._mesh(Shapes.halo(Vector2(0.12, 0.25), 0.03, 0.7), _st._blob, Vector3(0.0, -0.010, 0.0012), b)
	# The back, a seam, and the cover.
	_st._mesh(Shapes.loft([[0.146, 0.266, 0.010, 0.026], [0.146, 0.266, 0.010, 0.0]]), ivory, Vector3.ZERO, b)
	_st._mesh(Shapes.loft([[0.140, 0.260, 0.008, 0.030], [0.140, 0.260, 0.008, 0.024]]), dark, Vector3.ZERO, b)
	_st._mesh(Shapes.loft([[0.132, 0.252, 0.010, 0.068], [0.142, 0.262, 0.014, 0.063], [0.146, 0.266, 0.012, 0.050], [0.146, 0.266, 0.012, 0.029]]), ivory, Vector3.ZERO, b)
	# The dial goes round once a day, past a mark at the top, in a collar with teeth to push in.
	var dial := Vector3(0, 0.058, 0.068)
	_st._turned([[0.054, 0.0], [0.054, 0.003], [0.051, 0.005], [0.049, 0.005], [0.049, 0.001]], dial, dark, b, 28)
	for i in 24:
		var a := i * TAU / 24.0
		var is_on := i in [4, 5, 6]
		_st._box(Vector3(0.008, 0.007, 0.007), dial + Vector3(sin(a), cos(a), 0) * (0.0435 if is_on else 0.0455) + Vector3(0, 0, 0.004), _st._mat(Color("8c2f2a"), 0.5) if is_on else _st._mat(Color("8a8877"), 0.5), b, 0.0).rotation.z = -a
	_st._mesh(Shapes.disc(0.0405, _st._portion(DIAL, PRINTS), 32), prints, dial + Vector3(0, 0, 0.0062), b)
	_st._turned([[0.012, 0.006], [0.011, 0.013], [0.009, 0.015], [0.0, 0.015]], dial, ivory, b, 16)
	_st._box(Vector3(0.005, 0.009, 0.002), dial + Vector3(0, 0.0605, 0.0008), _st._mat(Color("8c2f2a"), 0.5), b, 0.0)
	_st._mesh(Shapes.sheet(Vector2(0.108, 0.0354), _st._portion(HEATER, PRINTS), _st._level, 1), prints, Vector3(0, -0.026, 0.0692), b)
	# The outlet, under a lid that is held up by the plug in it.
	var outlet := Vector3(0, -0.084, 0.068)
	_st._turned([[0.031, 0.0], [0.031, 0.004], [0.029, 0.006], [0.025, 0.006], [0.0245, 0.001], [0.0, 0.001]], outlet, dark, b, 18)
	_st._turned([[0.0, 0.0], [0.0215, 0.001], [0.0215, 0.016], [0.017, 0.024], [0.011, 0.036], [0.0095, 0.040], [0.0, 0.040]], outlet, dark, b, 14)
	for y in [0.118, -0.121]:
		_bolt(Vector3(0.056, y, 0.0665), 0.0045, b)
		_bolt(Vector3(-0.056, y, 0.0665), 0.0045, b)
	# Its supply comes down from the ceiling in a pipe.
	var up := Quarters.HEIGHT - at.y
	_barrel(Vector3(0, 0.150, 0.014), Vector3(0, up, 0.014), 0.009, ivory, b, 10)
	_barrel(Vector3(0, 0.130, 0.014), Vector3(0, 0.156, 0.014), 0.0135, dark, b, 10)
	for y: float in [0.36, 0.72, up - 0.06]:
		_st._box(Vector3(0.032, 0.016, 0.025), Vector3(0, y, 0.0125), ivory, b, 0.003)
	# The cable hangs in a coil on a hook under it.
	var orange := _st._mat(Color("9c5226"), 0.5)
	var hook := Vector3(0.0, -0.235, 0.0)
	_st._box(Vector3(0.030, 0.060, 0.004), hook + Vector3(0, 0, 0.002), dark, b, 0.0015)
	_st._mesh(Shapes.tube([hook + Vector3(0, -0.010, 0.002), hook + Vector3(0, -0.014, 0.040), hook + Vector3(0, -0.006, 0.070), hook + Vector3(0, 0.020, 0.076)], 0.006, 3, 6), dark, Vector3.ZERO, b)
	_coil(hook + Vector3(0, -0.006, 0.036), Vector2(0.105, 0.36), 5, 0.0052, 0.042, orange, b)
	_st._mesh(Shapes.tube([outlet + Vector3(0, 0, 0.038), outlet + Vector3(0.002, -0.006, 0.056), outlet + Vector3(0.034, -0.050, 0.060), outlet + Vector3(0.088, -0.150, 0.010), outlet + Vector3(0.104, -0.270, -0.030), outlet + Vector3(0.095, -0.400, -0.034), outlet + Vector3(0.050, -0.485, -0.034)],
		0.0052, 4, 6), orange, Vector3.ZERO, b)
	var plug := hook + Vector3(-0.060, -0.430, 0.040)
	_st._mesh(Shapes.tube([hook + Vector3(-0.030, -0.030, 0.026), hook + Vector3(-0.100, -0.180, 0.036), hook + Vector3(-0.090, -0.300, 0.050), plug + Vector3(0.002, 0.050, 0.004), plug], 0.0052, 4, 6), orange, Vector3.ZERO, b)
	_st._mesh(Shapes.turned([[0.0, -0.062], [0.013, -0.062], [0.014, -0.058], [0.014, -0.030], [0.017, -0.028], [0.017, -0.020], [0.012, -0.014], [0.008, 0.010], [0.0, 0.011]], 16), dark, plug, b).rotation.z = 0.05


## Turns of cable that hang from a point: `size` is how far they reach to the side and down.
func _coil(at: Vector3, size: Vector2, turns: int, thick: float, deep: float, m: Material, parent: Node3D) -> void:
	const STEPS := 17
	var path := []
	for i in turns * STEPS + 1:
		var a := i * TAU / STEPS
		var k := float(i) / (turns * STEPS)
		# No two turns are as long. They hang from the same place, and spread on the way down.
		var long := size.y * (1.0 - 0.10 * (0.5 + 0.5 * sin(k * turns * 2.4)))
		var down := 0.5 - 0.5 * cos(a)
		path.append(at + Vector3(sin(a) * size.x * pow(down, 0.25) * (1.0 - 0.12 * sin(k * turns * 3.1)) if down > 0.0 else 0.0, -down * long + thick,
			(k - 0.5) * deep + 0.004 * sin(k * turns * 5.0)))
	_st._mesh(Shapes.tube(path, thick, 1, 6), m, Vector3.ZERO, parent)


# --- small parts ---

## The head of a bolt with six sides, on a surface that faces you.
func _bolt(at: Vector3, r: float, parent: Node3D) -> void:
	_st._mesh(Shapes.turned([[r, 0.0], [r * 0.9, r * 0.7], [0.0, r * 0.7]], 6, true), _st._mat(Color("b4b8ba"), 0.5), at, parent).basis = Basis(Vector3.RIGHT, PI * 0.5) * Basis(Vector3.UP, at.y * 47.0 + at.x * 31.0)


## A round bar with flat ends and smooth sides.
func _barrel(a: Vector3, b: Vector3, r: float, m: Material, parent: Node3D, segs := 8) -> void:
	_st._cylinder(r, a.distance_to(b), (a + b) * 0.5, m, parent, -1.0, segs).quaternion = Quaternion(Vector3.UP, (b - a).normalized())


## The holes in perforated angle iron, from a up to b. They are only dark, and lie just in front of it.
func _slots(a: Vector3, b: Vector3, facing: Vector3, parent: Node3D) -> void:
	var count := maxi(1, int(a.distance_to(b) / 0.09))
	for i in count + 1:
		_st._quad(Vector2(0.011, 0.026), a.lerp(b, float(i) / count), _st._mat(Color("353939"), 0.5), parent).rotation.y = atan2(facing.x, facing.z)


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


func _draw_garage_prints(c: Control) -> void:
	var ink := Station.PRINT
	c.draw_rect(Rect2(Vector2.ZERO, PRINTS), Color("cfccbc"))
	# The dial: a day, with the night dark.
	var mid := DIAL.get_center()
	c.draw_arc(mid, 84, PI * 0.5, PI * 1.5, 40, Color("a9a898"), 72.0)
	var font := c.get_theme_default_font()
	for i in 24:
		var out := Vector2.UP.rotated(i * TAU / 24.0)
		c.draw_line(mid + out * 122, mid + out * (100 if i % 3 == 0 else 110), ink, 4.0, true)
		if i % 3 == 0:
			c.draw_string(font, mid + out * 78 + Vector2(-20, 10), str(i), HORIZONTAL_ALIGNMENT_CENTER, 40, 28, ink)
	# The plate of the maker.
	c.draw_rect(MAKER, Color("26343f"))
	c.draw_rect(MAKER.grow(-5), Color("a9aca6"), false, 2.0)
	var o := MAKER.position
	_st._centred(c, "CORVAL PORT", o.y + 37, MAKER.size.x, 27, Color("c9cbc4"), o.x)
	_st._centred(c, "340 x 220   No. 4471   1985", o.y + 66, MAKER.size.x, 15, Color("a9aca6"), o.x)
	# The warning about the spring.
	o = WARNING.position
	c.draw_rect(WARNING, Color("b0912f"))
	c.draw_rect(WARNING.grow(-4), ink, false, 3.0)
	c.draw_colored_polygon(PackedVector2Array([o + Vector2(42, 16), o + Vector2(70, 66), o + Vector2(14, 66)]), ink)
	c.draw_rect(Rect2(o + Vector2(39.5, 32), Vector2(5, 17)), Color("b0912f"))
	c.draw_rect(Rect2(o + Vector2(39.5, 53), Vector2(5, 5)), Color("b0912f"))
	_st._centred(c, "SPRING UNDER TENSION", o.y + 38, 168, 13, ink, o.x + 76)
	_st._centred(c, "Do not loosen", o.y + 60, 168, 14, ink, o.x + 76)
	o = HEATER.position
	c.draw_rect(HEATER, Color("35566b"))
	_st._centred(c, "ENGINE HEATER", o.y + 38, HEATER.size.x, 25, Color("dcd8c8"), o.x)
	_st._centred(c, "230 V  10 A", o.y + 66, HEATER.size.x, 20, Color("dcd8c8"), o.x)


# --- its floor ---

## Where the car stands, with its nose to the door: between yellow lines, over a drain, and it leaks a little oil.
## What lies on the floor is in layers, 1.5 mm apart: the joints, the paint, the dirt.
func _build_garage_floor() -> void:
	var r: Rect2 = FloorPlan.ROOMS.garage
	var drain := Vector2(r.get_center().x, r.position.y + 4.0)
	const HOLE := 0.36
	const FRONT := 1.15  ## Where its wheels stand,
	const BACK := 3.70
	const TRACK := 0.72  ## and how far they are from the middle.
	# The floor was cast in four fields, which slope to the drain. The joints are filled with tar.
	var tar := _st._mat(Color("353836"), 0.9)
	for x: Array in [[r.position.x, drain.x - HOLE * 0.5], [drain.x + HOLE * 0.5, r.end.x]]:
		_st._box(Vector3(x[1] - x[0], 0.001, 0.018), Vector3((x[0] + x[1]) * 0.5, 0.0010, drain.y), tar, null, 0.0)
	for z: Array in [[r.position.y, drain.y - HOLE * 0.5], [drain.y + HOLE * 0.5, r.end.y]]:
		_st._box(Vector3(0.018, 0.001, z[1] - z[0]), Vector3(drain.x, 0.0010, (z[0] + z[1]) * 0.5), tar, null, 0.0)
	_build_drain(Vector3(drain.x, 0, drain.y), HOLE)

	# The lines, with a gap where a joint goes through.
	for s: float in [-1.0, 1.0]:
		_paint_line(Rect2(drain.x + s * 1.32 - 0.05, 0.05, 0.10, drain.y - 0.07), [0.05, 0.16, 0.55 + s * 0.12])
		_paint_line(Rect2(drain.x + s * 1.32 - 0.05, drain.y + 0.02, 0.10, 1.33), [0.80 + s * 0.08])
	# Now and then it is backed in too far, over the line at the end.
	_paint_line(Rect2(drain.x - 1.27, drain.y + 1.25, 1.25, 0.10), [0.43])
	_paint_line(Rect2(drain.x + 0.02, drain.y + 1.25, 1.25, 0.10), [0.55])

	# It is backed in from the door, never quite along the same line.
	for s: float in [-1.0, 1.0]:
		for k: Array in [[0.0, 0.10, BACK, 0.42], [0.075, -0.16, BACK - 0.12, 0.26]]:
			_tyre_mark(drain.x + s * TRACK + k[0], k[1], r.position.y + 0.06, k[2], k[3])
		for z: float in [FRONT, BACK]:
			_tyre_mark(drain.x + s * TRACK, 0.0, z - 0.20, z + 0.20, 0.55)
	# The oil: a wide old stain, darker where it still drips, and drops around it.
	var under := Vector2(drain.x - 0.13, FRONT + 0.32)
	_stain(under, Vector2(0.36, 0.27), 0.55, 1)
	_stain(under + Vector2(0.03, -0.02), Vector2(0.21, 0.16), 0.80, 2)
	_stain(under + Vector2(0.05, 0.0), Vector2(0.115, 0.085), 1.0, 3)
	_stain(under + Vector2(0.44, 0.21), Vector2(0.13, 0.10), 0.75, 4, 28)
	_stain(under + Vector2(0.45, 0.20), Vector2(0.06, 0.045), 1.0, 8, 20)
	var dice := RandomNumberGenerator.new()
	dice.seed = 5
	for i in 16:
		var big := 0.007 + 0.017 * pow(dice.randf(), 2.0)
		var out := Vector2.from_angle(dice.randf() * TAU) * (0.20 + 0.42 * dice.randf())
		_stain(under + out * Vector2(1.2, 0.9), Vector2(big, big), 1.0, 20 + i, 12)
	for i in 7:  # and one on the way out, each time
		_stain(Vector2(under.x + 0.05 + 0.03 * sin(i * 2.1), under.y - 0.42 - i * 0.21), Vector2(0.016, 0.018) * (1.0 - i * 0.07), 0.95, 50 + i, 12)


## A drain with a grating in a frame. There is no hole in the floor, so it stands a centimetre proud of it, and is painted dark inside.
func _build_drain(at: Vector3, wide: float) -> void:
	var iron := _st._mat(Color("5d625f"), 0.5)
	var d := Node3D.new()
	_st._here.add_child(d)
	d.position = at
	const EDGE := 0.030
	const HIGH := 0.010
	# The frame slopes down to the floor outside, and straight down into the hole.
	var ring := PackedVector2Array([Vector2(0.0, 0.0005), Vector2(-0.008, HIGH - 0.001), Vector2(-0.010, HIGH), Vector2(-EDGE + 0.002, HIGH), Vector2(-EDGE, HIGH - 0.002), Vector2(-EDGE, 0.0005)])
	for i in 4:
		var side := Node3D.new()
		d.add_child(side)
		side.rotation.y = i * PI * 0.5
		var bar := Shapes.moulding(ring, wide - EDGE * 2.0)
		# Its ends are cut at 45 degrees, so that the four meet in the corners.
		var verts: PackedVector3Array = bar[Mesh.ARRAY_VERTEX]
		for k in verts.size():
			verts[k].x += signf(verts[k].x) * (verts[k].z + EDGE)
		bar[Mesh.ARRAY_VERTEX] = verts
		_st._mesh(bar, iron, Vector3(0, 0, wide * 0.5), side)
	# The sides of the shaft get a little light, and the bottom none.
	var inner := wide * 0.5 - EDGE
	var rows: Array[PackedVector3Array] = []
	var shades: Array[PackedColorArray] = []
	for z: float in [-1.0, -0.72, 0.72, 1.0]:
		var row := PackedVector3Array()
		var shade := PackedColorArray()
		for x: float in [-1.0, -0.72, 0.72, 1.0]:
			row.append(Vector3(x * inner, 0.0012, z * inner))
			shade.append(Color("0b0c0c") if absf(x) < 1.0 and absf(z) < 1.0 else Color("2b2e2c"))
		rows.append(row)
		shades.append(shade)
	_st._mesh(_laid(rows, shades), _st._mat(Color.WHITE, 0.9), Vector3.ZERO, d)
	# The grating: bars on edge, and two that tie them together lower down.
	const BARS := 9
	var step := (inner * 2.0 - 0.004) / BARS
	for i in BARS:
		_st._box(Vector3(0.014, 0.0065, inner * 2.0 - 0.006), Vector3((i - (BARS - 1) * 0.5) * step, 0.0062, 0), iron, d, 0.0015)
	for z: float in [-0.5, 0.5]:
		_st._box(Vector3(inner * 2.0 - 0.006, 0.003, 0.012), Vector3(0, 0.0045, z * inner), iron, d, 0.0)


## A line of yellow road paint, which has flaked off in places. `bare` are the places where wheels
## have turned on it: how far along the line, as a fraction.
func _paint_line(r: Rect2, bare: Array) -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = int(r.position.x * 100.0) + int(r.position.y * 10.0)
	var wear := FastNoiseLite.new()
	wear.seed = 7
	wear.frequency = 2.2
	# Worked out as if it ran along x, from 0, with its middle at y = 0.
	var is_across := r.size.x > r.size.y
	var long := maxf(r.size.x, r.size.y)
	var half := minf(r.size.x, r.size.y) * 0.5
	var chips: Array[PackedVector2Array] = []
	for i in int(long * 11.0):  # small ones, mostly along the edges
		var y := dice.randf_range(-half, half) if i % 4 == 0 else half * (1.0 if i % 2 else -1.0) * dice.randf_range(0.85, 1.05)
		var big := 0.004 + 0.012 * pow(dice.randf(), 2.0)
		chips.append(_chip(Vector2(dice.randf() * long, y), Vector2(big * dice.randf_range(1.0, 2.0), big), 8, dice))
	for k: float in bare:
		# The large ones run into each other, and in from the edge.
		var from := half * (1.0 if dice.randf() < 0.5 else -1.0)
		for i in 5:
			var big := dice.randf_range(0.010, 0.030)
			chips.append(_chip(Vector2(k * long + dice.randfn(0.0, 0.05), from * dice.randf_range(0.1, 1.1)), Vector2(big * dice.randf_range(1.2, 2.6), big), 17, dice, 0.45))
		for i in 12:
			var big := dice.randf_range(0.003, 0.010)
			chips.append(_chip(Vector2(k * long + dice.randfn(0.0, 0.14), dice.randf_range(-half, half)), Vector2(big * 1.4, big), 8, dice))

	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var edge := func(x: float, side: float) -> Vector2:
		return Vector2(x, side * half + 0.0045 * wear.get_noise_2d(x * 9.0 + r.position.x * 7.0, side * 50.0 + r.position.y))
	var tiles := ceili(long / 0.16)
	for t in tiles:
		var tile := PackedVector2Array()
		for i in 5:
			tile.append(edge.call((t + i * 0.25) / tiles * long, -1.0))
		for i in 5:
			tile.append(edge.call((t + 1.0 - i * 0.25) / tiles * long, 1.0))
		var pieces: Array[PackedVector2Array] = [tile]
		# How faded it is changes evenly from one end of the tile to the other, so its triangles don't show.
		var fade: Array[float] = []
		for i in 2:
			fade.append(clampf(wear.get_noise_2d((t + i) * 0.16, r.position.x * 5.0 + r.position.y) * 1.8 + 0.35, 0.0, 1.0))
		for chip in chips:
			var left: Array[PackedVector2Array] = []
			for piece in pieces:
				left.append_array(_without(piece, chip))
			pieces = left
		for piece in pieces:
			for i in Geometry2D.triangulate_polygon(piece):
				var p := piece[i]
				var at := r.position + (Vector2(p.x, half + p.y) if is_across else Vector2(half - p.y, p.x))
				verts.append(Vector3(at.x, 0.0030, at.y))
				normals.append(Vector3.UP)
				colors.append(Color("98854d").lerp(Color("6e674f"), lerpf(fade[0], fade[1], p.x / long * tiles - t)))
	# All of it has to face up.
	for i in range(0, verts.size(), 3):
		if (verts[i + 1] - verts[i]).cross(verts[i + 2] - verts[i]).y > 0.0:
			var v := verts[i + 1]
			verts[i + 1] = verts[i + 2]
			verts[i + 2] = v
			var c := colors[i + 1]
			colors[i + 1] = colors[i + 2]
			colors[i + 2] = c
	var out := []
	out.resize(Mesh.ARRAY_MAX)
	out[Mesh.ARRAY_VERTEX] = verts
	out[Mesh.ARRAY_NORMAL] = normals
	out[Mesh.ARRAY_COLOR] = colors
	_st._mesh(out, _st._mat(Color.WHITE, 0.9))


## The outline of a flake of paint: many sides, no two alike.
func _chip(at: Vector2, size: Vector2, sides: int, dice: RandomNumberGenerator, ragged := 0.28) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var turn := dice.randf_range(-0.5, 0.5)
	for i in sides:
		var a := (i + dice.randf_range(-0.3, 0.3)) * TAU / sides
		pts.append(at + (Vector2.from_angle(a) * size * dice.randf_range(1.0 - ragged, 1.12)).rotated(turn))
	return pts


## What is left of a piece when `chip` has come off. Where that would leave a hole, it is cut in two through the hole.
func _without(piece: PackedVector2Array, chip: PackedVector2Array) -> Array[PackedVector2Array]:
	var left := Geometry2D.clip_polygons(piece, chip)
	if not left.any(func(p: PackedVector2Array) -> bool: return Geometry2D.is_polygon_clockwise(p)):
		return left
	var x := 0.0
	for p in chip:
		x += p.x / chip.size()
	left.clear()
	for s: float in [-1.0, 1.0]:
		var side := PackedVector2Array([Vector2(x, -1), Vector2(x + s * 10.0, -1), Vector2(x + s * 10.0, 1), Vector2(x, 1)])
		for part in Geometry2D.intersect_polygons(piece, side):
			left.append_array(Geometry2D.clip_polygons(part, chip))
	return left


## Rubber on the floor, from z = `a` to `b`. A tyre presses hardest along its edges. It comes in `off` to one side.
func _tyre_mark(x: float, off: float, a: float, b: float, strength: float) -> void:
	var wear := FastNoiseLite.new()
	wear.seed = int(x * 100.0)
	wear.frequency = 0.9
	var rows: Array[PackedVector3Array] = []
	var shades: Array[PackedColorArray] = []
	var steps := int((b - a) / 0.40) + 5
	for j in steps + 1:
		var k := float(j) / steps
		var z := lerpf(a, b, k)
		var mid := x + off * pow(1.0 - k, 2.0)
		var here := strength * clampf(0.75 + wear.get_noise_1d(z) * 1.3, 0.15, 1.0) * minf(1.0, minf(j, steps - j) / 2.0)
		var row := PackedVector3Array()
		var shade := PackedColorArray()
		for q: Array in [[-0.092, 0.0], [-0.076, 1.0], [-0.050, 0.9], [-0.036, 0.35], [0.036, 0.35], [0.050, 0.9], [0.076, 1.0], [0.092, 0.0]]:
			row.append(Vector3(mid + q[0], 0.0046, z))
			shade.append(Color(1, 1, 1, q[1] * here))
		rows.append(row)
		shades.append(shade)
	_st._mesh(_laid(rows, shades), _st._blob)


## A stain with an uneven edge, `size` from its middle to each side. It gets darker inwards.
func _stain(at: Vector2, size: Vector2, strength: float, dice: int, segs := 30) -> void:
	var n := FastNoiseLite.new()
	n.seed = dice
	n.frequency = 0.55
	n.fractal_octaves = 4 if segs > 12 else 1
	var rows: Array[PackedVector3Array] = []
	var shades: Array[PackedColorArray] = []
	for ring: Array in [[0.0, 1.0], [0.60, 0.92], [0.93, 0.62], [1.0, 0.0]] if segs > 12 else [[0.0, 1.0], [0.75, 1.0], [1.0, 0.0]]:
		var row := PackedVector3Array()
		var shade := PackedColorArray()
		for i in segs + 1:
			var out := Vector2.from_angle(-(i % segs) * TAU / segs)
			var reach := 1.0 + (0.62 if segs > 12 else 0.22) * n.get_noise_2dv(out * 1.6)
			var p: Vector2 = at + out * size * ring[0] * lerpf(1.0, reach, ring[0])
			row.append(Vector3(p.x, 0.0046, p.y))
			shade.append(Color(1, 1, 1, ring[1] * strength))
		rows.append(row)
		shades.append(shade)
	_st._mesh(_laid(rows, shades), _st._blob)


## Something that lies on the floor, given as rows of points with their colours: the rows go towards +z, and the points in them towards +x.
func _laid(rows: Array[PackedVector3Array], shades: Array[PackedColorArray]) -> Array:
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	var w := rows[0].size()
	for j in rows.size():
		verts.append_array(rows[j])
		colors.append_array(shades[j])
		for i in w:
			normals.append(Vector3.UP)
			uvs.append(Vector2(0.5, 0.5))  # the darkest place on _blob
			if j < rows.size() - 1 and i < w - 1:
				var k := j * w + i
				indices.append_array(PackedInt32Array([k, k + 1, k + w, k + 1, k + w + 1, k + w]))
	var out := Shapes._flat_arrays(verts, normals, uvs, indices)
	out[Mesh.ARRAY_COLOR] = colors
	return out


# --- the utility room ---

## Under the top of the stairs, behind the garage: the fuse box, the tank for hot water, and what
## goes on the ice outside.
func build_utility() -> void:
	var r: Rect2 = FloorPlan.ROOMS.utility
	_q._shell("utility", _st._grained(Color("b0ae9c"), "plaster", 4.0), _st._grained(Color("77776f"), "speck", 1.6), false, Quarters.LOW)
	_q._batten("utility light", Vector2(10.5, r.get_center().y), 0.64, true, 0.55, 4.0, Quarters.LOW)
	_st._build_switch("utility light")
	_build_fuse_box(Vector3(10.6, 1.50, r.end.y))
	_build_tank(Vector3(12.04, 0, 6.79))
	# Bags of grit and of salt, on two piles.
	for i in 4:
		_bag("GRIT", "25 KG", Color("9a8b6c"), Color("4a3f2c"), Vector3(8.75, i * 0.115, 6.79 + 0.015 * sin(i * 2.3)), 0.03 * sin(i * 1.7))
	for i in 3:
		_bag("SALT", "25 KG", Color("d3d5d0"), Color("2f5f94"), Vector3(9.23, i * 0.115, 6.79 + 0.015 * sin(i * 1.9 + 1.0)), 0.04 * sin(i * 2.9 + 0.6))
	_st._shadow(Vector2(1.14, 0.86), Vector3(8.99, 0.003 - Station.TOP, 6.79))


## A steel cabinet with its door open: the main switch, two rows of fuses, the meter, and a list of what is on them.
func _build_fuse_box(at: Vector3) -> void:
	var n := _st._on_wall(at, PI)
	var paint := _st._mat(Color("a7aaa2"), 0.5)
	var inside := _st._mat(Color("c9c8bc"), 0.6)
	var black := _st._mat(Station.BLACK, 0.5)
	const W := 0.56
	const H := 0.76
	const D := 0.12
	_st._box(Vector3(W, H, 0.01), Vector3(0, 0, 0.005), paint, n, 0.0)
	for s in [-1.0, 1.0]:
		_st._box(Vector3(0.012, H, D), Vector3(s * (W - 0.012) * 0.5, 0, D * 0.5), paint, n, 0.002)
		_st._box(Vector3(W, 0.012, D), Vector3(0, s * (H - 0.012) * 0.5, D * 0.5), paint, n, 0.002)
	_st._box(Vector3(W - 0.03, H - 0.03, 0.01), Vector3(0, 0, 0.055), inside, n, 0.0)
	# The meter, with its numbers and the disc that turns.
	_st._box(Vector3(0.17, 0.19, 0.045), Vector3(-0.15, 0.24, 0.078), black, n, 0.008)
	_st._box(Vector3(0.13, 0.034, 0.002), Vector3(-0.15, 0.285, 0.1015), _st._mat(Station.PAPER), n, 0.0)
	_st._text("48213 kWh", Vector3(-0.15, 0.285, 0.1030), 0.020, Color("22262a"), n)
	_st._box(Vector3(0.11, 0.010, 0.002), Vector3(-0.15, 0.225, 0.1015), _q._steel, n, 0.0)
	# The main switch.
	_st._box(Vector3(0.12, 0.13, 0.03), Vector3(0.10, 0.25, 0.072), black, n, 0.004)
	_st._box(Vector3(0.032, 0.060, 0.026), Vector3(0.10, 0.262, 0.094), _st._mat(Color("a8322a"), 0.4), n, 0.004)
	# The fuses, one of them blown.
	for row in 2:
		var y := 0.04 - row * 0.20
		_st._box(Vector3(0.50, 0.012, 0.006), Vector3(0, y, 0.063), _q._steel, n, 0.0)
		for i in 9:
			var x := (i - 4) * 0.053
			var is_down := row == 1 and i == 6
			_st._box(Vector3(0.049, 0.095, 0.036), Vector3(x, y, 0.078), _st._mat(Color("dedcd0"), 0.4), n, 0.002)
			_st._box(Vector3(0.018, 0.030, 0.020), Vector3(x, y + (-0.012 if is_down else 0.010), 0.102), black, n, 0.002)
			_st._box(Vector3(0.036, 0.014, 0.001), Vector3(x, y - 0.066, 0.0605), _st._mat(Station.PAPER), n, 0.0)
	_st._box(Vector3(0.44, 0.070, 0.001), Vector3(0, -0.31, 0.0605), _st._mat(Station.PAPER), n, 0.0)
	_st._text("10 A  LIGHTS   16 A  SOCKETS\n16 A  HOT WATER   25 A  DISH", Vector3(0, -0.31, 0.0625), 0.021, Color("2b2d2f"), n)
	# Its door, open against the wall.
	var leaf := Node3D.new()
	n.add_child(leaf)
	leaf.position = Vector3(-W * 0.5, 0, D)
	leaf.rotation.y = -deg_to_rad(158.0)
	_st._box(Vector3(W, H, 0.012), Vector3(W * 0.5, 0, 0.006), paint, leaf, 0.002)
	# The cables go up through the ceiling.
	for i in 5:
		var x := (i - 2) * 0.05
		_st._rod(Vector3(x, H * 0.5, 0.03), Vector3(x, Quarters.LOW - at.y, 0.03), 0.009, _st._mat(Color("c4c2b4"), 0.6), n)


## The tank for hot water, which stands in the corner on three feet: 200 litres.
func _build_tank(at: Vector3) -> void:
	var n := _st._on_wall(at, PI)
	var white := _st._mat(Color("d9d9d0"), 0.35)
	var copper := _st._mat(Color("b06a42"), 0.3)
	var brass := _st._mat(Color("a98a4a"), 0.3)
	_st._mesh(Shapes.lathe([[0.0, 0.10], [0.275, 0.10], [0.290, 0.115], [0.290, 1.48], [0.275, 1.52], [0.16, 1.55], [0.0, 1.555]], 40), white, Vector3.ZERO, n)
	for y in [0.13, 1.47]:
		_st._mesh(Shapes.lathe([[0.290, y - 0.012], [0.294, y - 0.008], [0.294, y + 0.008], [0.290, y + 0.012]], 40), _q._steel, Vector3.ZERO, n)
	for i in 3:
		var a := i * TAU / 3.0 + 0.5
		_st._cylinder(0.018, 0.11, Vector3(cos(a) * 0.22, 0.055, sin(a) * 0.22), _st._mat(Station.BLACK, 0.6), n)
	# What it says, and the cover of the thermostat. They face you as you come in.
	var front := Node3D.new()
	n.add_child(front)
	front.rotation.y = PI * 0.28
	_st._box(Vector3(0.15, 0.21, 0.05), Vector3(0, 0.40, 0.285), _st._mat(Color("3a3f42"), 0.5), front, 0.008)
	_st._cylinder(0.022, 0.014, Vector3(0, 0.44, 0.315), white, front, -1.0, 18).rotation.x = PI * 0.5
	_st._ball(0.006, Vector3(0, 0.35, 0.311), _st._glow(Color("ff5a3c")), front, 8)
	_st._box(Vector3(0.18, 0.11, 0.006), Vector3(0, 1.18, 0.2895), _st._mat(Color("35566b"), 0.5), front, 0.001)
	_st._text("200 L", Vector3(0, 1.195, 0.2935), 0.046, Color("e4e2d8"), front)
	_st._text("75 C  1.95 kW", Vector3(0, 1.150, 0.2935), 0.020, Color("e4e2d8"), front)
	# Hot out and cold in, with a valve that lets go of the pressure.
	for x in [-0.09, 0.09]:
		_st._rod(Vector3(x, 1.52, 0), Vector3(x, Quarters.LOW, 0), 0.011, copper, n)
		_st._cylinder(0.018, 0.035, Vector3(x, 1.575, 0), brass, n, -1.0, 12)
	_st._cylinder(0.022, 0.05, Vector3(0.09, 1.72, 0), brass, n, -1.0, 14)
	_st._cylinder(0.020, 0.03, Vector3(0.09, 1.72, 0.036), _st._mat(Color("a8322a"), 0.4), n, -1.0, 14).rotation.x = PI * 0.5
	_st._shadow(Vector2(0.76, 0.76), Vector3(at.x, 0.003 - Station.TOP, at.z))


## A full plastic bag that lies flat, with its name on the top and on the end towards the door.
func _bag(what: String, weight: String, c: Color, ink: Color, at: Vector3, turn: float) -> void:
	var n := Node3D.new()
	_st._here.add_child(n)
	n.position = at
	n.rotation.y = turn
	var sag := func(v: Vector3) -> Vector3:
		var edge := smoothstep(0.20, 0.31, absf(v.y))
		return Vector3(v.x * (1.0 - 0.05 * edge), v.y, 0.055 + (v.z - 0.055) * (1.0 - 0.55 * edge) + 0.003 * sin(v.x * 31.0 + v.y * 23.0) * float(v.z > 0.08))
	_st._mesh(Shapes.cushion(Vector2(0.44, 0.62), 0.06, [[0.10, 0.118], [0.05, 0.116], [0.02, 0.104], [0.004, 0.082], [0.0, 0.058], [0.006, 0.030], [0.03, 0.006], [0.06, 0.0]], sag),
		_st._mat(c, 0.55), Vector3.ZERO, n).rotation.x = -PI * 0.5
	var top := Node3D.new()
	n.add_child(top)
	top.position.y = 0.1225
	top.rotation = Vector3(-PI * 0.5, PI, 0)
	_st._text(what, Vector3(0, 0.05, 0), 0.13, ink, top)
	_st._text(weight, Vector3(0, -0.06, 0), 0.055, ink, top)
	# The seam that closes it.
	for s in [-1.0, 1.0]:
		_st._box(Vector3(0.38, 0.010, 0.022), Vector3(0, 0.055, s * 0.312), _st._mat(ink, 0.6), n, 0.002)
