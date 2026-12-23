class_name Outhouse
extends RefCounted
## The garage and the utility room behind it: the big door, the fuse box, the tank for hot water, and
## the bags of grit and salt.
##
## Built with the station's own functions, as the other rooms are. What they share is in quarters.gd.

const FUSE_SHEET := Vector2i(1100, 600)  ## Pixels in the sheet with all the print for the fuse box, 2 to a millimetre.
const FUSE_LIST := Rect2(0, 0, 420, 594)
const FUSE_NUMBER := Vector2(99, 44)     ## One number in a strip. They are drawn six to a line.
const FUSE_MAINS := Rect2(836, 176, 264, 44)
const METER_FACE := Rect2(430, 230, 360, 340)
const SWITCH_FACE := Rect2(800, 230, 170, 200)
const FUSE_WARNING := Rect2(800, 440, 300, 120)
const FUSE_STEP := 0.0495                ## From one fuse to the next.
const BLOWN := 18                        ## Its dot has come off. Counted from 0, as they are below.
## What each fuse is for, and how many amperes it takes. Those without a number are not in use.
const CIRCUITS := [
	["Not in use", 0], ["Hall, lights", 10], ["Control room, lights", 10], ["Control room, sockets", 16], ["Desk and computer", 10], ["Receivers", 10],
	["Bedroom", 10], ["Bathroom", 10], ["Archive", 10], ["Entrance and stairs", 10], ["Garage and utility room", 10], ["Lights outside", 10],
	["Not in use", 0], ["Hot water", 16], ["Radiators, control room", 10], ["Radiators, hall", 10], ["Radiators, bedroom", 10], ["Washing machine", 16],
	["Engine heater, garage", 10], ["Dish 1, motors", 16], ["Dish 1, heating", 10], ["Dish 2, motors", 16], ["Dish 2, heating", 10], ["Fire alarm", 10],
	["Not in use", 0], ["Roof, sockets", 10], ["Weather mast", 10], ["Gate", 10],
]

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
	_build_fuse_box(Vector3(10.6, 1.46, r.end.y))
	_build_tank(Vector3(12.04, 0, 6.79))
	# Bags of grit and of salt, on two piles.
	for i in 4:
		_bag("GRIT", "25 KG", Color("9a8b6c"), Color("4a3f2c"), Vector3(8.75, i * 0.115, 6.79 + 0.015 * sin(i * 2.3)), 0.03 * sin(i * 1.7))
	for i in 3:
		_bag("SALT", "25 KG", Color("d3d5d0"), Color("2f5f94"), Vector3(9.23, i * 0.115, 6.79 + 0.015 * sin(i * 1.9 + 1.0)), 0.04 * sin(i * 2.9 + 0.6))
	_st._shadow(Vector2(1.14, 0.86), Vector3(8.99, 0.003 - Station.TOP, 6.79))


## A steel cabinet with its door open. In it are two rows of twelve screw-in fuses and a short one, the
## main fuses and the main switch, the bar where all the earth wires meet, and the meter.
func _build_fuse_box(at: Vector3) -> void:
	var n := _st._on_wall(at, PI)
	var paint := _st._mat(Color("cdcec5"), 0.35)
	var inside := _st._mat(Color("4d514e"), 0.6)
	var black := _st._mat(Station.BLACK, 0.5)
	var prints := _st._drawn(FUSE_SHEET, Outhouse._draw_fuse_sheet.bind(_st), true, 2)  # sharp enough to read the list
	const W := 0.70
	const H := 0.95
	const D := 0.16
	# The case, and the wide rim that is folded in around the opening, with a step in it.
	_st._mesh(Shapes.loft([[W - 0.012, H - 0.012, 0.004, 0.012], [W - 0.012, H - 0.012, 0.004, D - 0.018], [W - 0.074, H - 0.074, 0.004, D - 0.018]], true, false),
		inside, Vector3.ZERO, n)
	_st._mesh(Shapes.loft([[W - 0.074, H - 0.074, 0.004, D - 0.018], [W - 0.074, H - 0.074, 0.004, D - 0.004], [W - 0.070, H - 0.070, 0.005, D - 0.002],
		[W - 0.026, H - 0.026, 0.005, D - 0.002], [W - 0.022, H - 0.022, 0.005, D + 0.001], [W - 0.006, H - 0.006, 0.006, D + 0.001],
		[W, H, 0.006, D - 0.002], [W, H, 0.006, 0.0]], false, false), paint, Vector3.ZERO, n)
	for x in [-1.0, 1.0]:
		for y in [-0.40, 0.0, 0.40]:
			_st._screw(Vector3(x * (W * 0.5 - 0.024), y, D - 0.002), 0.0035, n)

	# The fuses, on rails.
	for row in 3:
		var y: float = [0.285, 0.100, -0.085][row]
		var count := 12 if row < 2 else 4
		for dy in [-0.026, 0.026]:
			_st._box(Vector3(0.66, 0.014, 0.006), Vector3(0, y + dy, 0.036), _q._steel, n, 0.0)
		for i in count:
			var x := (i - 5.5) * FUSE_STEP - 0.008
			_fuse(Vector3(x, y, 0.040), row * 12 + i, n)
		var mid := (count * 0.5 - 6.0) * FUSE_STEP - 0.008
		_st._box(Vector3(count * FUSE_STEP, 0.024, 0.014), Vector3(mid, y - 0.0575, 0.070), paint, n, 0.002)
		for half in ceili(count / 6.0):
			var many := mini(count - half * 6, 6)
			_print(Vector2(many * FUSE_STEP - 0.001 * half, 0.020), Vector3((half * 6 + many * 0.5 - 6.0) * FUSE_STEP - 0.008, y - 0.0575, 0.0782),
				Rect2(430, (row * 2 + half) * FUSE_NUMBER.y, many * FUSE_NUMBER.x, FUSE_NUMBER.y), prints, n)
	for i in 3:
		_fuse(Vector3(-0.073 + i * 0.062, -0.085, 0.040), -1, n)
	_st._box(Vector3(0.186, 0.024, 0.014), Vector3(-0.011, -0.1545, 0.070), paint, n, 0.002)
	_print(Vector2(0.184, 0.020), Vector3(-0.011, -0.1545, 0.0782), FUSE_MAINS, prints, n)

	# The main switch, turned to on.
	var turn := Vector3(0.182, -0.090, 0.0)
	_st._mesh(Shapes.loft([[0.092, 0.110, 0.008, 0.092], [0.100, 0.118, 0.011, 0.088], [0.102, 0.120, 0.011, 0.040]], true, false), _st._mat(Color("c9c3ae"), 0.35), turn, n)
	_print(Vector2(0.085, 0.100), turn + Vector3(0, 0, 0.0932), SWITCH_FACE, prints, n)
	_st._turned([[0.027, 0.093], [0.027, 0.098], [0.024, 0.101], [0.0, 0.101]], turn, black, n, 28)
	_st._mesh(Shapes.loft([[0.009, 0.044, 0.004, 0.121], [0.012, 0.048, 0.005, 0.118], [0.015, 0.050, 0.006, 0.100]], true, false), black, turn, n)
	_st._box(Vector3(0.003, 0.012, 0.0015), turn + Vector3(0, 0.014, 0.1215), _st._mat(Color("dedacb"), 0.35), n, 0.0)

	_build_meter(Vector3(-0.200, -0.3045, 0.0), prints, n)
	_wire_fuse_box(n)
	_build_spare_fuses(Vector3(0.0, -0.463, 0.075), n)

	# Its door, open towards the bags. It is a shallow tray, with a list of the circuits taped to it.
	var leaf := Node3D.new()
	n.add_child(leaf)
	leaf.position = Vector3(W * 0.5 + 0.003, 0, D + 0.002)
	leaf.rotation.y = -deg_to_rad(14.0)
	_st._mesh(Shapes.loft([[W - 0.034, H - 0.034, 0.004, -0.016], [W - 0.032, H - 0.032, 0.004, -0.002], [W - 0.028, H - 0.028, 0.004, 0.0],
		[W - 0.004, H - 0.004, 0.005, 0.0], [W, H, 0.006, -0.002], [W, H, 0.006, -0.020]]), paint, Vector3(W * 0.5 + 0.003, 0, 0), leaf)
	for y in [-0.34, 0.34]:
		_st._cylinder(0.0055, 0.060, Vector3(0, y, 0.002), _q._steel, leaf, -1.0, 10)
	var lock := Vector3(W - 0.030, 0, 0)
	_st._turned([[0.013, -0.016], [0.013, -0.006], [0.011, -0.004], [0.0, -0.004]], lock, _q._steel, leaf, 16)
	_st._box(Vector3(0.050, 0.014, 0.003), lock + Vector3(0.008, 0, 0.0), _q._steel, leaf, 0.001)
	_st._screw(lock + Vector3(0, 0, 0.0015), 0.004, leaf)
	var card := Vector3(0.30, 0.095, -0.0148)
	_print(Vector2(0.210, 0.297), card, FUSE_LIST, prints, leaf)
	for x in [-1.0, 1.0]:
		for y in [-1.0, 1.0]:
			_st._box(Vector3(0.040, 0.014, 0.0006), card + Vector3(x * 0.101, y * 0.1445, 0.0011), _st._mat(Color("c3b98f"), 0.5), leaf, 0.0).rotation.z = x * y * -0.7 + y * 0.06
	_print(Vector2(0.150, 0.060), Vector3(0.30, -0.150, -0.0148), FUSE_WARNING, prints, leaf)

	# The cables of the circuits go up through the ceiling, and the one from the road comes up from the floor.
	var sheath := _st._mat(Color("c4c2b4"), 0.6)
	var top := Quarters.LOW - at.y
	for i in 7:
		var x := (i - 3) * 0.038
		_st._rod(Vector3(x, H * 0.5 - 0.09, 0.022), Vector3(x, top, 0.022), 0.0075, sheath, n)
		_st._cylinder(0.0125, 0.014, Vector3(x, H * 0.5 + 0.007, 0.022), black, n, -1.0, 6)
		_st._cylinder(0.0105, 0.016, Vector3(x, H * 0.5 - 0.013, 0.023), black, n, -1.0, 8)
	_st._box(Vector3(0.275, 0.018, 0.004), Vector3(0, H * 0.5 + 0.14, 0.032), _q._steel, n, 0.001)
	for x in [-0.131, 0.131]:
		_st._box(Vector3(0.012, 0.018, 0.030), Vector3(x, H * 0.5 + 0.14, 0.015), _q._steel, n, 0.001)
		_st._screw(Vector3(x, H * 0.5 + 0.14, 0.034), 0.004, n)
	_st._rod(Vector3(0.22, -at.y, 0.030), Vector3(0.22, -H * 0.5, 0.030), 0.014, _st._mat(Color("35383a"), 0.6), n)
	_st._cylinder(0.022, 0.018, Vector3(0.22, -H * 0.5 - 0.009, 0.030), black, n, -1.0, 6)
	for y in [-0.65, -1.05]:
		_st._box(Vector3(0.036, 0.016, 0.047), Vector3(0.22, y, 0.0235), _q._steel, n, 0.003)
		for s in [-1.0, 1.0]:
			_st._box(Vector3(0.020, 0.016, 0.003), Vector3(0.22 + s * 0.026, y, 0.0015), _q._steel, n, 0.001)
			_st._screw(Vector3(0.22 + s * 0.028, y, 0.003), 0.0035, n)


## A part of the sheet of print for the fuse box.
func _print(dims: Vector2, at: Vector3, cut: Rect2, prints: Material, parent: Node3D) -> void:
	_st._mesh(Shapes.sheet(dims, _st._portion(cut, FUSE_SHEET), _st._level, 1), prints, at, parent)


## A screw-in fuse, number `i` of CIRCUITS, or one of the main fuses if that is negative: a porcelain base,
## and a cap with a window. The dot behind the window drops off when the fuse blows. Its colour is that of
## the size: red for 10 A, grey for 16 A, copper for 63 A.
func _fuse(at: Vector3, i: int, parent: Node3D) -> void:
	var china := _st._mat(Color("d6d1c0") if i >= 0 else Color("d3d3cb"), 0.35)
	var brown := _st._mat(Color("49321f"), 0.4)
	var d := Vector2(0.0475, 0.088) if i >= 0 else Vector2(0.060, 0.112)
	var k := 1.0 if i >= 0 else 1.28
	var screw := Vector3(-d.x * 0.5 + 0.0085, d.y * 0.5 - 0.0125, 0.0452)
	_round([[0.0031, 0.0008], [0.0, 0.0008]], at + screw, Color("1d1916"), parent, 8)
	var is_empty: bool = i >= 0 and CIRCUITS[i][1] == 0
	# From the back over the rounded edge to the front, and then to the middle, or to the hole of the socket.
	var rows: Array[PackedVector3Array] = []
	var edge := Shapes.rounded(d, 0.007, 3, 2 if is_empty else 0)
	edge.append(edge[0])
	for step: Array in [[0.0, 0.0], [0.0, 0.0415], [0.0025, 0.045]]:
		var ring := PackedVector3Array()
		for p in edge:
			ring.append(Vector3(p.x - signf(p.x) * step[0], step[1], -p.y + signf(p.y) * step[0]))
		rows.append(ring)
	var middle := PackedVector3Array()
	for p in edge:
		var out := p.normalized() * (0.0188 if is_empty else 0.0)
		middle.append(Vector3(out.x, 0.045, -out.y))
	rows.append(middle)
	_st._mesh(Shapes.grid(rows), china, at, parent).rotation.x = PI * 0.5
	if is_empty:
		_st._mesh(Shapes.turned([[0.0205, 0.0440], [0.0192, 0.0495], [0.0168, 0.0495], [0.0156, 0.0460]], 20), china, at, parent).rotation.x = PI * 0.5
		# You see down into the thread, with the contact at the bottom.
		var thread := [[0.0162, 0.0470]]
		for t in 3:
			thread.append([0.0140, 0.0440 - t * 0.011])
			thread.append([0.0160, 0.0385 - t * 0.011])
		_st._mesh(Shapes.turned(thread + [[0.0140, 0.012], [0.0, 0.012]], 20), brown, at, parent).rotation.x = PI * 0.5
		_st._turned([[0.0070, 0.014], [0.0, 0.015]], at, _st._mat(Color("5c4729"), 0.3), parent, 12)
		return
	var cap := at + Vector3(0, -0.003, 0.0452)
	var shape := [[0.0186, 0.0], [0.0212, 0.0165], [0.0190, 0.0200], [0.0130, 0.0212], [0.0118, 0.0170]]
	_round(shape.map(func(p: Array) -> Array: return [p[0] * k, p[1] * k]), cap, Color("dedbd0"), parent, 22)
	_round([[0.0120 * k, 0.0166 * k], [0.0, 0.0166 * k]], cap, Color("7d6656"), parent, 20)
	_round([[0.0101 * k, 0.0177 * k], [0.0, 0.0178 * k]], cap, Color("ab9a88"), parent, 20)
	var dot := Color("a8522f") if i < 0 else Color("a02c20") if CIRCUITS[i][1] == 10 else Color("5c5a55")
	if i == BLOWN:
		# It lies at the bottom of the window, and has left a dark hole.
		_round([[0.0032, 0.0188], [0.0, 0.0188]], cap, Color("1d1916"), parent, 10)
		_round([[0.0032, 0.0], [0.0032, 0.0010], [0.0, 0.0012]], cap + Vector3(0.0025, -0.0064, 0.0180), dot, parent, 10)
		return
	_round([[0.0034 * k, 0.0177 * k], [0.0034 * k, 0.0188 * k], [0.0, 0.0191 * k]], cap, dot, parent, 10)


## Something round that faces you, with the shine of porcelain.
func _round(profile: Array, at: Vector3, c: Color, parent: Node3D, segs: int) -> void:
	_st._mesh(Shapes.turned(profile, segs), _st._mat(c, 0.35), at, parent).rotation.x = PI * 0.5


## The meter: a case with a deep glass front, over the block where the cables go in. The power company has sealed it.
func _build_meter(at: Vector3, prints: Material, n: Node3D) -> void:
	var grey := _st._mat(Color("6c706c"), 0.5)
	var black := _st._mat(Color("3a3e40"), 0.4)
	_st._box(Vector3(0.200, 0.238, 0.016), at + Vector3(0, 0, 0.044), grey, n, 0.003)
	var face := at + Vector3(0, 0.030, 0)
	_st._mesh(Shapes.loft([[0.150, 0.142, 0.006, 0.086], [0.152, 0.144, 0.006, 0.105], [0.156, 0.148, 0.008, 0.109], [0.168, 0.160, 0.013, 0.109],
		[0.174, 0.166, 0.015, 0.105], [0.178, 0.170, 0.015, 0.052]], false, false), black, face, n)
	_print(Vector2(0.151, 0.143), face + Vector3(0, 0, 0.087), METER_FACE, prints, n)
	# The edge of the disc, in its slot, with the red mark that you count.
	_st._cylinder(0.044, 0.0024, face + Vector3(0, -0.018, 0.052), _q._steel, n, -1.0, 28)
	_st._box(Vector3(0.007, 0.0030, 0.002), face + Vector3(0.012, -0.018, 0.0942), _st._mat(Color("a02c20"), 0.35), n, 0.0)
	_st._mesh(Shapes.loft([[0.170, 0.040, 0.004, 0.088], [0.176, 0.046, 0.006, 0.084], [0.176, 0.046, 0.006, 0.052]], true, false), black, at + Vector3(0, -0.086, 0), n)
	for x in [-0.070, 0.070]:
		_st._screw(at + Vector3(x, -0.086, 0.088), 0.0050, n)
	var seal := at + Vector3(0.050, -0.086, 0.091)
	_st._mesh(Shapes.tube([seal + Vector3(0.020, 0.0, 0.0), seal + Vector3(0.010, -0.010, 0.002), seal + Vector3(0.0, -0.013, 0.001)], 0.0010, 3, 4), _q._steel, Vector3.ZERO, n)
	_st._turned([[0.0055, -0.002], [0.0055, 0.002], [0.0045, 0.003], [0.0, 0.003]], seal + Vector3(-0.002, -0.013, 0.0), _st._mat(Color("8c9192"), 0.5), n, 12)


func _wire(points: Array, r: float, c: Color, parent: Node3D, steps := 4) -> void:
	_st._mesh(Shapes.tube(points, r, steps, 6 if r > 0.0030 else 4), _st._mat(c, 0.5), Vector3.ZERO, parent)


## Earth is yellow and green: a green stripe along a yellow wire.
func _earth_wire(points: Array, parent: Node3D, steps := 4) -> void:
	_wire(points, 0.0021, Color("b79f2b"), parent, steps)
	_wire(points.map(func(p: Vector3) -> Vector3: return p + Vector3(-0.0010, 0.0006, 0.0010)), 0.0014, Color("3f6e35"), parent, steps)


## The wiring that shows: between the rows, down the right side, and below them.
func _wire_fuse_box(n: Node3D) -> void:
	const BLUE := Color("2f6f96")
	const DARK := Color("232527")
	const BROWN := Color("5a3a2a")
	const PALE := Color("b9b6a8")
	# The bar at the top, where the earth wires are screwed down.
	var brass := _st._mat(Color("a98a4a"), 0.3)
	_st._box(Vector3(0.330, 0.046, 0.004), Vector3(-0.01, 0.385, 0.060), _q._steel, n, 0.001)
	_st._box(Vector3(0.250, 0.014, 0.014), Vector3(-0.01, 0.385, 0.074), brass, n, 0.0015)
	for x in [-1.0, 1.0]:
		_st._box(Vector3(0.022, 0.034, 0.024), Vector3(-0.01 + x * 0.136, 0.385, 0.072), _st._mat(Color("8d9089"), 0.5), n, 0.002)
		_st._box(Vector3(0.012, 0.030, 0.050), Vector3(-0.01 + x * 0.140, 0.385, 0.035), _q._steel, n, 0.001)
	for i in 12:
		var x := -0.01 + (i - 5.5) * 0.0195
		_st._screw(Vector3(x, 0.385, 0.081), 0.0045, n)
		if i in [2, 5, 9]:
			continue
		var out := (i * 7 / 12 - 3) * 0.038 + 0.004  # the cable it goes out in
		_earth_wire([Vector3(x, 0.380, 0.074), Vector3(x, 0.364, 0.075), Vector3(lerpf(x, out, 0.4), 0.349, 0.058), Vector3(out, 0.354, 0.034), Vector3(out, 0.390, 0.024)], n, 2)
	# One that is longer than it needs to be hangs down over the fuses.
	_earth_wire([Vector3(-0.0783, 0.380, 0.076), Vector3(-0.083, 0.355, 0.108), Vector3(-0.075, 0.290, 0.122), Vector3(-0.030, 0.205, 0.122), Vector3(0.035, 0.178, 0.120),
		Vector3(0.090, 0.215, 0.122), Vector3(0.098, 0.300, 0.122), Vector3(0.080, 0.360, 0.106), Vector3(0.0583, 0.380, 0.076)], n, 5)
	# A bundle behind each gap, and a short wire to it from every fuse.
	for gap in 2:
		var y: float = [0.180, -0.004][gap]
		for i in 5:
			var dy := (i - 2) * 0.0065
			var c: Color = [DARK, BLUE, DARK, BLUE, BROWN][i]
			var z := 0.052 + 0.004 * (i % 2)
			var x := 0.312 - i * 0.0045
			var path := [Vector3(-0.296 + i * 0.010, y + 0.065, 0.050), Vector3(-0.292 + i * 0.010, y + 0.022, z), Vector3(-0.262 + i * 0.010, y + dy, z),
				Vector3(-0.090, y + dy - 0.005 * sin(i * 2.1), z), Vector3(0.110, y + dy + 0.004 * cos(i * 1.7), z), Vector3(0.280, y + dy, z)]
			if gap == 0:
				# Up, and out through the cables.
				var out := (2 - i) * 0.038 - 0.003
				path += [Vector3(x, y + 0.035, z - 0.008), Vector3(x, 0.310, 0.042), Vector3(0.280 - i * 0.006, 0.352 - i * 0.003, 0.040), Vector3(out + 0.05, 0.356 - i * 0.003, 0.034), Vector3(out, 0.390, 0.022)]
			else:
				# Down, and round to the main switch.
				path += [Vector3(x, y - 0.035, z - 0.004), Vector3(x, -0.140, z), Vector3(0.285 - i * 0.004, -0.186 - i * 0.005, z), Vector3(0.232 - i * 0.012, -0.188 - i * 0.006, z), Vector3(0.216 - i * 0.012, -0.145, z)]
			_wire(path, 0.0024, c, n, 3)
		for i in 12:
			var x := (i - 5.5) * FUSE_STEP - 0.008
			_wire([Vector3(x + 0.004, y + 0.065, 0.062), Vector3(x + 0.006, y + 0.022, 0.064), Vector3(x + 0.020, y + 0.004, 0.056)], 0.0019, [DARK, BROWN][i % 2], n, 2)
			if gap == 0 or i < 4:
				_wire([Vector3(x - 0.010, y - 0.045, 0.062), Vector3(x - 0.008, y - 0.020, 0.066), Vector3(x + 0.006, y - 0.004, 0.058)], 0.0019, BLUE, n, 2)
	# Two that run down the side to the main switch.
	for i in 2:
		_wire([Vector3(0.112, 0.390, 0.024), Vector3(0.135, 0.353, 0.040), Vector3(0.230, 0.350 - i * 0.007, 0.064), Vector3(0.292 + i * 0.005, 0.330 - i * 0.004, 0.088), Vector3(0.298 + i * 0.007, 0.140, 0.098), Vector3(0.299 + i * 0.007, -0.06, 0.096), Vector3(0.290 + i * 0.010, -0.185, 0.086),
			Vector3(0.235 + i * 0.012, -0.215 - i * 0.012, 0.074), Vector3(0.200 + i * 0.010, -0.150, 0.066)], 0.0026, [BLUE, BROWN][i], n)
	# The thick ones from the main fuses, by way of the switch, to the cable that comes in below.
	for i in 3:
		var x := -0.073 + i * 0.062
		_wire([Vector3(x, -0.139, 0.060), Vector3(x + 0.002, -0.185, 0.064), Vector3(x + 0.035 - i * 0.008, -0.262 - i * 0.006, 0.076), Vector3(0.105 + i * 0.012, -0.312, 0.078 - i * 0.012),
			Vector3(0.185 + i * 0.013, -0.375, 0.060 - i * 0.010), Vector3(0.211 + i * 0.009, -0.468, 0.034)], 0.0050, [PALE, BROWN, DARK][i], n, 5)
		_wire([Vector3(0.155 + i * 0.027, -0.145, 0.066), Vector3(0.157 + i * 0.026, -0.195, 0.072), Vector3(0.185 + i * 0.022, -0.290, 0.062), Vector3(0.205 + i * 0.014, -0.380, 0.044), Vector3(0.214 + i * 0.006, -0.468, 0.030)],
			0.0040, [DARK, BLUE, BROWN][i], n)
	_st._cylinder(0.020, 0.014, Vector3(0.22, -0.460, 0.032), _st._mat(Station.BLACK, 0.5), n, -1.0, 14)
	# Black from the meter up to the main fuses, and the main earth, in a clamp.
	for i in 2:
		_wire([Vector3(-0.112, -0.392 - i * 0.012, 0.062), Vector3(-0.075, -0.398 - i * 0.012, 0.066), Vector3(-0.052 + i * 0.012, -0.340, 0.066), Vector3(-0.060 + i * 0.012, -0.230, 0.056), Vector3(-0.058 + i * 0.040, -0.139, 0.052)], 0.0036, DARK, n)
	var clamp := Vector3(0.070, -0.360, 0.040)
	_st._box(Vector3(0.046, 0.020, 0.030), clamp, _st._mat(Color("8d9089"), 0.5), n, 0.002)
	_st._box(Vector3(0.036, 0.013, 0.012), clamp + Vector3(0, 0, 0.018), brass, n, 0.0015)
	for s in [-1.0, 1.0]:
		_st._screw(clamp + Vector3(s * 0.009, 0, 0.024), 0.0045, n)
	_earth_wire([Vector3(0.082, -0.370, 0.058), Vector3(0.090, -0.405, 0.062), Vector3(0.150, -0.425, 0.054), Vector3(0.200, -0.450, 0.050), Vector3(0.214, -0.468, 0.044)], n)
	_earth_wire([Vector3(0.060, -0.350, 0.058), Vector3(0.050, -0.300, 0.066), Vector3(0.090, -0.225, 0.052), Vector3(0.112, -0.10, 0.034), Vector3(0.114, 0.05, 0.030)], n)


## Spare fuses, in a small carton on the bottom of the case. Someone took one out.
func _build_spare_fuses(at: Vector3, n: Node3D) -> void:
	var card := _st._mat(Color("8f7a57"), 0.9)
	var china := _st._mat(Color("dedbd0"), 0.35)
	var ends := _st._mat(Color("a98a4a"), 0.3)
	var cartridge := func(place: Transform3D, dot: Color) -> void:
		var spare := Node3D.new()
		n.add_child(spare)
		spare.transform = place
		# The narrow end only fits where the fuse is not too big.
		_st._mesh(Shapes.turned([[0.0, 0.0], [0.0050, 0.0], [0.0050, 0.007]], 12), ends, Vector3.ZERO, spare)
		_st._mesh(Shapes.turned([[0.0055, 0.007], [0.0060, 0.013], [0.0105, 0.017], [0.0105, 0.043]], 14), china, Vector3.ZERO, spare)
		_st._mesh(Shapes.turned([[0.0108, 0.043], [0.0108, 0.048], [0.0, 0.049]], 14), ends, Vector3.ZERO, spare)
		_st._mesh(Shapes.turned([[0.0028, 0.049], [0.0028, 0.0502], [0.0, 0.0503]], 8), _st._mat(dot, 0.35), Vector3.ZERO, spare)
	for s in [-1.0, 1.0]:
		_st._box(Vector3(0.076, 0.036, 0.002), at + Vector3(0, 0.018, s * 0.013), card, n, 0.0)
		_st._box(Vector3(0.002, 0.036, 0.028), at + Vector3(s * 0.038, 0.018, 0), card, n, 0.0)
	for i in 2:
		cartridge.call(Transform3D(Basis(Vector3.BACK, 0.05 - i * 0.12), at + Vector3(-0.024 + i * 0.024, 0.002, 0)), [Color("a02c20"), Color("5c5a55")][i])
	cartridge.call(Transform3D(Basis(Vector3.UP, 0.5) * Basis(Vector3.BACK, -PI * 0.5), at + Vector3(0.052, 0.0110, 0.030)), Color("a02c20"))


## All the print in the fuse box, drawn 2 pixels to a millimetre. Static, since it is drawn again when
## the language changes, and this object is gone by then.
static func _draw_fuse_sheet(c: Control, st: Station) -> void:
	var ink := Color("2b2d2f")
	var font := c.get_theme_default_font()
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Station.PAPER)
	# The list of circuits: typed, but for what had to be added.
	var w := FUSE_LIST.size.x
	st._centred(c, "FUSE BOX", 34, w, 22, ink)
	st._centred(c, "R.R.O.  230 V", 52, w, 12, ink)
	for i in CIRCUITS.size():
		var y := 80.0 + i * 17.0 + (i / 12) * 8.0
		if i % 12 == 0:
			c.draw_line(Vector2(24, y - 15), Vector2(w - 24, y - 15), ink, 1.5)
		c.draw_string(font, Vector2(24, y), str(i + 1), HORIZONTAL_ALIGNMENT_RIGHT, 26, 13, ink)
		st._write(c, CIRCUITS[i][0], Vector2(66, y), 13, ink if CIRCUITS[i][1] else Color(ink, 0.6))
		if CIRCUITS[i][1]:
			c.draw_string(font, Vector2(w - 90, y), "%d A" % CIRCUITS[i][1], HORIZONTAL_ALIGNMENT_RIGHT, 60, 13, ink)
		if i == BLOWN:
			Station.scrawl(c, "again!", Vector2(262, y + 1), 15.0, Color("a8322a"), 2.0)
	# Their numbers.
	for i in CIRCUITS.size():
		var at := Vector2(430 + (i % 6) * FUSE_NUMBER.x, (i / 6) * FUSE_NUMBER.y)
		if i % 6 > 0:
			c.draw_line(at + Vector2(0, 5), at + Vector2(0, 39), Color(ink, 0.45), 2.0)
		c.draw_string(font, at + Vector2(0, 32), str(i + 1), HORIZONTAL_ALIGNMENT_CENTER, FUSE_NUMBER.x, 28, ink)
	st._centred(c, "MAIN FUSES  63 A", FUSE_MAINS.position.y + 30, FUSE_MAINS.size.x, 22, ink, FUSE_MAINS.position.x)
	_draw_meter_face(c, METER_FACE.position)
	# The main switch: on when the grip points up.
	var o := SWITCH_FACE.get_center()
	c.draw_rect(SWITCH_FACE, Color("c9c3ae"))
	c.draw_string(font, o + Vector2(-30, -65), "1", HORIZONTAL_ALIGNMENT_CENTER, 60, 28, ink)
	c.draw_string(font, o + Vector2(50, 10), "0", HORIZONTAL_ALIGNMENT_CENTER, 60 - 26, 28, Color("a02c20"))
	c.draw_string(font, o + Vector2(-85, 88), "63 A  500 V", HORIZONTAL_ALIGNMENT_CENTER, 170, 15, ink)
	# The warning.
	var r := FUSE_WARNING
	c.draw_rect(r, Color("c9a832"))
	c.draw_rect(r.grow(-6), ink, false, 2.5)
	var tip := r.position + Vector2(50, 26)
	c.draw_colored_polygon(PackedVector2Array([tip, tip + Vector2(34, 62), tip + Vector2(-34, 62)]), ink)
	c.draw_colored_polygon(PackedVector2Array([tip + Vector2(0, 10), tip + Vector2(25, 56), tip + Vector2(-25, 56)]), Color("c9a832"))
	c.draw_colored_polygon(PackedVector2Array([tip + Vector2(3, 19), tip + Vector2(-8, 40), tip + Vector2(0, 40), tip + Vector2(-3, 54), tip + Vector2(8, 34), tip + Vector2(0, 34)]), ink)
	st._centred(c, "Main switch off", r.position.y + 52, 196, 18, ink, r.position.x + 94)
	st._centred(c, "before you change a fuse", r.position.y + 78, 196, 14, ink, r.position.x + 94)


## Two rows of number wheels, for day and night, over the slot with the disc.
static func _draw_meter_face(c: Control, at: Vector2) -> void:
	var ink := Color("2b2d2f")
	var font := c.get_theme_default_font()
	c.draw_rect(Rect2(at, METER_FACE.size), Color("b9b7a9"))
	for row in 2:
		var o := at + Vector2(116, 36 + row * 58)
		c.draw_rect(Rect2(o, Vector2(188, 42)), Station.BLACK)
		for i in 6:
			var wheel := Rect2(o + Vector2(5 + i * 30, 5), Vector2(27, 32))
			c.draw_rect(wheel, Color("8c2a20") if i == 5 else Color("3a3d3f"))
			c.draw_string(font, wheel.position + Vector2(0, 25), ["482136", "319074"][row][i], HORIZONTAL_ALIGNMENT_CENTER, 27, 25, Color("dedbd0"))
		c.draw_string(font, o + Vector2(-60, 30), ["DAY", "NIGHT"][row], HORIZONTAL_ALIGNMENT_RIGHT, 50, 14, ink)
		c.draw_string(font, o + Vector2(194, 30), "kWh", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, ink)
	# The slot is 18 mm below the middle.
	c.draw_rect(Rect2(at + Vector2(60, 198), Vector2(240, 28)), Station.BLACK)
	for i in 21:
		c.draw_line(at + Vector2(80 + i * 10, 194), at + Vector2(80 + i * 10, 186 if i % 5 else 180), ink, 2.0)
	c.draw_string(font, at + Vector2(0, 262), "CORVAL", HORIZONTAL_ALIGNMENT_CENTER, 360, 24, ink)
	c.draw_string(font, at + Vector2(0, 284), "3 x 230 V   10 (60) A   50 Hz", HORIZONTAL_ALIGNMENT_CENTER, 360, 15, ink)
	c.draw_string(font, at + Vector2(0, 304), "120 r / kWh     No. 730 418", HORIZONTAL_ALIGNMENT_CENTER, 360, 15, ink)
	# A reflection in the glass.
	c.draw_colored_polygon(PackedVector2Array([at + Vector2(0, 250), at + Vector2(210, 0), at + Vector2(300, 0), at + Vector2(0, 340)]), Color(1, 1, 1, 0.10))


const TANK_R := 0.29
const TANK_PX := 2800.0  ## The print on the tank, in pixels to the metre.
const TANK_SHEET := Vector2i(876, 518)
## The parts of that sheet.
const TANK_PRINT := {
	"badge": Rect2(0, 0, 476, 140),
	"plate": Rect2(0, 148, 364, 238),
	"tag": Rect2(372, 148, 104, 176),
	"note": Rect2(0, 394, 176, 124),
	"dial": Rect2(484, 0, 392, 504),
}


## The tank for hot water, which stands in the corner on four feet: 200 litres. The pipes come down
## the wall on the right as you come in, and all parts are placed as seen from there.
func _build_tank(at: Vector3) -> void:
	var r: Rect2 = FloorPlan.ROOMS.utility
	var wall := _st._on_wall(Vector3(r.end.x, 0, at.z), -PI * 0.5)
	var off := r.end.x - at.x  # from the wall to the middle of the tank
	var tank := Node3D.new()
	wall.add_child(tank)
	tank.position.z = off
	var prints := _st._drawn(TANK_SHEET, _draw_tank_sheet.bind(_st), true, 2)
	_build_tank_jacket(tank, prints)
	_build_tank_cover(tank, prints)
	_build_tank_pipes(wall, off, prints)
	_build_tank_cable(wall, off)
	_st._shadow(Vector2(0.76, 0.76), Vector3(at.x, 0.003 - Station.TOP, at.z))


## An enamelled jacket between a loose lid and a ring at the bottom, on feet that screw in and out.
func _build_tank_jacket(tank: Node3D, prints: Material) -> void:
	var white := _st._mat(Color("cfcfc4"), 0.3)
	var grey := _st._mat(Color("868a83"), 0.4)
	var dark := _st._mat(Color("26282b"), 0.4)
	var steel := _st._mat(Color("b4b8ba"), 0.3)
	const R := TANK_R
	const SEGS := 56
	# The points just inside each end keep the shading of the bends out of the straight part.
	_st._mesh(Shapes.turned([[0.0, 0.088], [R - 0.012, 0.088], [R - 0.003, 0.091], [R + 0.003, 0.098], [R + 0.003, 0.100], [R + 0.003, 0.140], [R + 0.003, 0.142], [R + 0.0005, 0.145], [R - 0.004, 0.145]], SEGS), grey, Vector3.ZERO, tank)
	_st._mesh(Shapes.turned([[R - 0.005, 0.143], [R - 0.005, 1.300]], SEGS), dark, Vector3.ZERO, tank)
	_st._mesh(Shapes.turned([[R - 0.005, 0.1485], [R - 0.001, 0.1495], [R, 0.152], [R, 0.155], [R, 1.262]], SEGS), white, Vector3.ZERO, tank)
	# The lid reaches down over the jacket, with a dark gap under its edge.
	_st._mesh(Shapes.turned([[R - 0.001, 1.262], [R + 0.001, 1.268]], SEGS), dark, Vector3.ZERO, tank)
	var lid := [[R + 0.0005, 1.268], [R + 0.0045, 1.268], [R + 0.0060, 1.270], [R + 0.0060, 1.275], [R + 0.0035, 1.278], [R + 0.0035, 1.280], [R + 0.0035, 1.306], [R + 0.0035, 1.308]]
	for i in range(1, 6):
		var a := i / 5.0 * PI * 0.42
		lid.append([R + 0.0035 - 0.020 * (1.0 - cos(a)), 1.308 + 0.020 * sin(a)])
	lid.append_array([[0.225, 1.341], [0.160, 1.351], [0.156, 1.355], [0.150, 1.356], [0.080, 1.359], [0.0, 1.360]])
	_st._mesh(Shapes.turned(lid, SEGS), white, Vector3.ZERO, tank)
	for i in 4:
		var side := Node3D.new()
		tank.add_child(side)
		side.rotation.y = -0.42 + (i + 0.5) * PI * 0.5
		_st._screw(Vector3(0, 1.293, R + 0.0030), 0.0055, side)
		# A foot: a bracket under the bottom, a thread with a nut, and a shoe.
		_st._box(Vector3(0.050, 0.012, 0.060), Vector3(0, 0.083, R - 0.050), grey, side, 0.003)
		_st._cylinder(0.0065, 0.060, Vector3(0, 0.050, R - 0.050), steel, side, -1.0, 10)
		_st._mesh(Shapes.turned([[0.0125, 0.064], [0.0125, 0.076]], 6, true), steel, Vector3(0, 0, R - 0.050), side)
		_st._mesh(Shapes.lathe([[0.0125, 0.063], [0.0, 0.063]], 6), steel, Vector3(0, 0, R - 0.050), side)
		_st._mesh(Shapes.turned([[0.024, 0.0], [0.024, 0.010], [0.020, 0.015], [0.014, 0.017], [0.012, 0.028], [0.0, 0.028]], 18), dark, Vector3(0, 0, R - 0.050), side)
	# Where the sheet closes: one edge is folded over the other.
	var fold := Node3D.new()
	tank.add_child(fold)
	fold.rotation.y = 0.42
	_st._box(Vector3(0.003, 1.112, 0.004), Vector3(-0.0100, 0.705, R - 0.0010), dark, fold, 0.0)
	_st._box(Vector3(0.017, 1.112, 0.007), Vector3(0.0, 0.705, R - 0.0005), white, fold, 0.002)
	# What it says follows the curve.
	var front := Node3D.new()
	tank.add_child(front)
	front.rotation.y = -0.42
	_tank_print("badge", Vector3(0, 1.120, 0), front, prints)
	_tank_print("plate", Vector3(0, 0.690, 0), front, prints)
	_tank_print("note", Vector3(0.112, 0.632, 0.0012), front, prints).rotation.z = -0.05
	for x in [-0.058, 0.058]:
		for y in [-0.035, 0.035]:
			var rivet := _st._mesh(Shapes.lathe([[0.0032, 0.0], [0.0024, 0.0014], [0.0, 0.0018]], 10), steel, Vector3(x, 0.690 + y, sqrt(R * R - x * x) + 0.0014), front)
			rivet.rotation.x = PI * 0.5


## A part of the sheet on the jacket. `at` is measured from the axis of the tank, and out from the enamel.
func _tank_print(what: String, at: Vector3, parent: Node3D, prints: Material) -> Station.Part:
	var cut: Rect2 = TANK_PRINT[what]
	var d := cut.size / TANK_PX
	var bend := func(x: float, _y: float) -> float:
		var across := at.x + x * d.x * 0.5
		return sqrt(TANK_R * TANK_R - across * across) + 0.0014
	return _st._mesh(Shapes.sheet(d, _st._portion(cut, TANK_SHEET), bend, 8), prints, at, parent)


## The element and the thermostat are behind a cover low on the front, held by four screws.
func _build_tank_cover(tank: Node3D, prints: Material) -> void:
	var white := _st._mat(Color("cfcfc4"), 0.3)
	var dark := _st._mat(Color("26282b"), 0.4)
	var lid := _st._mat(Color("4a5052"), 0.4)
	var n := Node3D.new()
	tank.add_child(n)
	n.rotation.y = -0.42
	n.position.y = 0.385
	_st._mesh(Shapes.loft([[0.208, 0.258, 0.018, 0.302], [0.214, 0.264, 0.021, 0.3005], [0.216, 0.266, 0.022, 0.297], [0.216, 0.266, 0.022, 0.258]], true, false), white, Vector3.ZERO, n)
	_st._mesh(Shapes.loft([[0.203, 0.253, 0.016, 0.3032], [0.203, 0.253, 0.016, 0.300]], true, false), dark, Vector3.ZERO, n)
	_st._mesh(Shapes.loft([[0.188, 0.238, 0.011, 0.3180], [0.194, 0.244, 0.014, 0.3168], [0.196, 0.246, 0.015, 0.3135], [0.196, 0.246, 0.015, 0.302]], true, false), lid, Vector3.ZERO, n)
	for x in [-0.083, 0.083]:
		for y in [-0.108, 0.108]:
			_st._turned([[0.0085, 0.0], [0.0085, 0.0008], [0.0, 0.0008]], Vector3(x, y, 0.3180), dark, n, 16)
			_st._screw(Vector3(x, y, 0.3186), 0.0062, n)
	var cut: Rect2 = TANK_PRINT.dial
	_st._facing(cut.size / TANK_PX, Vector3(0, 0, 0.3192), prints, cut, TANK_SHEET, n)
	_st._knob(Vector3(0, 0.0275, 0.3192), 0.020, n, 0.85)
	# The lamp is on while it heats.
	var lamp := Vector3(-0.042, -0.032, 0.3192)
	_st._turned([[0.0092, 0.0], [0.0092, 0.0025], [0.0080, 0.0035], [0.0066, 0.0035]], lamp, dark, n, 18)
	_st._turned([[0.0068, 0.0025], [0.0058, 0.0050], [0.0034, 0.0066], [0.0, 0.0072]], lamp, _st._glow(Color("d8452c")), n, 16)
	# The gland that the cable goes in through, on the underside.
	var gland := _st._mesh(Shapes.turned([[0.0135, 0.0], [0.0135, 0.008]], 6, true), dark, Vector3(0, -0.141, 0.284), n)
	gland.rotation.y = 0.2
	_st._mesh(Shapes.turned([[0.0, -0.022], [0.0058, -0.022], [0.0085, -0.016], [0.0115, -0.004], [0.0115, 0.0]], 16), dark, Vector3(0, -0.141, 0.284), n)


## Cold water comes down on the left, through a tap and the valve that lets go of the pressure. Hot
## water goes up on the right, mixed with some of the cold.
func _build_tank_pipes(wall: Node3D, off: float, prints: Material) -> void:
	var copper := _st._mat(Color("a8653f"), 0.3)
	var brass := _st._mat(Color("a98a4a"), 0.3)
	var steel := _st._mat(Color("b4b8ba"), 0.3)
	var dark := _st._mat(Color("26282b"), 0.4)
	var plastic := _st._mat(Color("c4c2b4"), 0.5)
	const X := 0.105     # of the two pipes, from the middle
	const R := 0.011     # 22 mm
	const THIN := 0.0075 # 15 mm
	const TEE := 1.480   # how high the cold goes across to the hot
	const SAFE := 1.615
	const TAP := 1.760
	const BACK := 1.900  # and where the pipes go back to the wall
	const LID := 1.356
	const CLEAR := 0.030 # from the wall to the middle of a pipe
	for x: float in [-X, X]:
		_pipe([Vector3(x, LID, off), Vector3(x, BACK, off), Vector3(x, BACK, CLEAR), Vector3(x, Quarters.LOW, CLEAR)], 0.045, R, copper, wall)
		_st._mesh(Shapes.turned([[0.024, 0.0], [0.024, 0.003], [0.019, 0.006], [0.014, 0.007]], 20), dark, Vector3(x, LID - 0.002, off), wall)
		_nut(Vector3(x, LID + 0.006, off), Vector3.UP, R, 0.022, brass, wall)
		_clip(Vector3(x, 2.050, CLEAR), R, plastic, wall)
		_st._mesh(Shapes.turned([[0.013, -0.006], [0.024, -0.005], [0.027, -0.002], [0.027, 0.0]], 20), plastic, Vector3(x, Quarters.LOW, CLEAR), wall)

	# Across from the cold to the hot.
	_st._rod(Vector3(-X, TEE, off), Vector3(X, TEE, off), R, copper, wall)
	_valve_body(Vector3(-X, TEE, off), 0.0155, 0.024, R, brass, wall)
	_nut(Vector3(-X + 0.012, TEE, off), Vector3.RIGHT, R, 0.018, brass, wall)
	# The mixing valve, with its knob.
	var mixer := Vector3(X, TEE, off)
	_valve_body(mixer, 0.0215, 0.030, R, brass, wall)
	_nut(mixer + Vector3(-0.020, 0, 0), Vector3.LEFT, R, 0.018, brass, wall)
	_st._turned([[0.017, 0.012], [0.017, 0.030], [0.013, 0.032], [0.013, 0.036]], mixer, brass, wall, 18)
	_wheel(mixer + Vector3(0, 0, 0.034), 0.024, 0.026, 12, dark, wall)
	_st._box(Vector3(0.003, 0.0040, 0.0012), mixer + Vector3(0.0089, 0.0145, 0.0602), _st._mat(Station.SIGN_WHITE, 0.5), wall, 0.0).rotation.z = -0.55

	# The safety valve. The pipe from its side ends over a pan on the floor.
	var safe := Vector3(-X, SAFE, off)
	_valve_body(safe, 0.0185, 0.030, R, brass, wall)
	_st._turned([[0.015, 0.012], [0.015, 0.032], [0.011, 0.035], [0.011, 0.038]], safe, brass, wall, 18)
	_wheel(safe + Vector3(0, 0, 0.036), 0.0195, 0.022, 10, _st._mat(Color("96302a"), 0.4), wall)
	const SIDE := -0.365
	_pipe([safe, Vector3(SIDE, SAFE, off), Vector3(SIDE, SAFE, CLEAR), Vector3(SIDE, 0.200, CLEAR), Vector3(SIDE, 0.150, 0.105), Vector3(SIDE, 0.105, 0.105)], 0.040, THIN, copper, wall)
	_nut(safe + Vector3(-0.018, 0, 0), Vector3.LEFT, THIN, 0.017, brass, wall)
	for y in [1.420, 0.920, 0.380]:
		_clip(Vector3(SIDE, y, CLEAR), THIN, plastic, wall)
	_st._mesh(Shapes.turned([[0.0, 0.001], [0.070, 0.001], [0.074, 0.003], [0.088, 0.036], [0.0915, 0.038], [0.0915, 0.041], [0.088, 0.041], [0.085, 0.038], [0.0730, 0.008], [0.070, 0.006], [0.0, 0.006]], 28), steel, Vector3(SIDE, 0, 0.105), wall)
	_st._mesh(Shapes.lathe([[0.0755, 0.013], [0.0, 0.013]], 28), _st._mat(Color("59625f"), 0.3), Vector3(SIDE, 0, 0.105), wall)

	# The tap that shuts it all off. Its lever is in line with the pipe, so it is open.
	var tap := Vector3(-X, TAP, off)
	_valve_body(tap, 0.0195, 0.026, R, brass, wall)
	_st._turned([[0.0105, 0.012], [0.0105, 0.028], [0.007, 0.030], [0.007, 0.036]], tap, brass, wall, 14)
	var lever := Node3D.new()
	wall.add_child(lever)
	lever.position = tap + Vector3(0, 0, 0.0345)
	lever.rotation.z = 0.06
	_st._box(Vector3(0.017, 0.030, 0.003), Vector3(0, -0.006, 0), steel, lever, 0.001)
	_st._mesh(Shapes.loft([[0.012, 0.062, 0.005, 0.0050], [0.016, 0.066, 0.007, 0.0030], [0.016, 0.066, 0.007, -0.0030], [0.012, 0.062, 0.005, -0.0050]]), _st._mat(Color("35566b"), 0.4), Vector3(0, -0.050, 0.0005), lever)
	_st._turned([[0.0065, 0.0], [0.0065, 0.0045], [0.0055, 0.0055], [0.0, 0.0055]], Vector3(0, 0, 0.0012), steel, lever, 6)
	# And a tag on a string that says so.
	var cut: Rect2 = TANK_PRINT.tag
	var tag := Node3D.new()
	wall.add_child(tag)
	tag.position = tap + Vector3(-0.052, -0.004, 0.018)
	tag.rotation = Vector3(0.0, -0.35, 0.07)
	_st._mesh(Shapes.tube([Vector3(0, -0.004, 0.0015), Vector3(0.008, 0.024, -0.008), Vector3(0.030, 0.052, -0.020), Vector3(0.046, 0.054, -0.0220), Vector3(0.059, 0.053, -0.035), Vector3(0.046, 0.052, -0.048), Vector3(0.033, 0.051, -0.035)], 0.0014, 4, 4), plastic, Vector3.ZERO, tag)
	_st._box(Vector3(cut.size.x, cut.size.y, 0) / TANK_PX + Vector3(0, 0, 0.0014), Vector3(0, -0.0315, 0), _st._mat(Station.SIGN_WHITE, 0.5), tag, 0.0)
	_st._facing(cut.size / TANK_PX, Vector3(0, -0.0315, 0.0017), prints, cut, TANK_SHEET, tag)


## The cable goes over the floor and up the wall, to a socket that has a cable of its own from above.
func _build_tank_cable(wall: Node3D, off: float) -> void:
	var grey := _st._mat(Color("8d8f89"), 0.5)
	var plastic := _st._mat(Color("c4c2b4"), 0.5)
	var box := _st._mat(Color("bdb89f"), 0.5)
	const X := -0.52
	const Y := 0.90
	const R := 0.0045
	# Where the gland is, at the front of the tank.
	var from := Vector3(sin(-0.42) * 0.284, 0.224, off + cos(-0.42) * 0.284)
	_st._mesh(Shapes.tube([from + Vector3(0, 0.004, 0), from + Vector3(-0.006, -0.030, 0.010), Vector3(from.x - 0.024, 0.120, from.z + 0.030), Vector3(from.x - 0.055, 0.040, from.z + 0.026), Vector3(from.x - 0.135, 0.0055, from.z - 0.045), Vector3(-0.440, 0.0055, off + 0.02),
		Vector3(X + 0.012, 0.007, 0.130), Vector3(X, 0.045, 0.022), Vector3(X, 0.140, 0.0055), Vector3(X, 0.450, 0.0055), Vector3(X, Y - 0.165, 0.0060), Vector3(X, Y - 0.105, 0.030), Vector3(X, Y - 0.068, 0.050), Vector3(X, Y - 0.030, 0.055)], R, 6, 6), grey, Vector3.ZERO, wall)
	for y in [0.180, 0.450, 0.720]:
		_cable_clip(Vector3(X, y, 0), R, plastic, wall)
	_st._mesh(Shapes.loft([[0.080, 0.080, 0.007, 0.034], [0.084, 0.084, 0.009, 0.031], [0.084, 0.084, 0.009, 0.0]], true, false), box, Vector3(X, Y, 0), wall)
	_st._socket(Vector3(X, Y, 0.034), wall)
	# The plug, with its cable out of the bottom.
	var plug := Vector3(X, Y, 0.043)
	_st._turned([[0.0180, 0.0], [0.0180, 0.004], [0.0195, 0.006], [0.0195, 0.020], [0.0170, 0.026], [0.0110, 0.028], [0.0, 0.0285]], plug, grey, wall, 22)
	_st._mesh(Shapes.turned([[0.0058, -0.040], [0.0072, -0.036], [0.0090, -0.014], [0.0090, 0.0]], 12), grey, plug + Vector3(0, 0, 0.012), wall)
	# Up to the ceiling, and from there to the fuses.
	_st._rod(Vector3(X, Y + 0.036, 0.0055), Vector3(X, Quarters.LOW, 0.0055), R, plastic, wall)
	_st._mesh(Shapes.turned([[0.0095, 0.0], [0.0095, 0.006], [0.0070, 0.010], [0.0045, 0.011]], 12), box, Vector3(X, Y + 0.041, 0.0110), wall)
	for i in 4:
		_cable_clip(Vector3(X, 1.100 + i * 0.320, 0), R, plastic, wall)


## A pipe through `points`, bent at each of them but the ends. `bend` is how far from the corner it starts to.
func _pipe(points: Array, bend: float, r: float, m: Material, parent: Node3D) -> void:
	var path := [points[0]]
	for i in range(1, points.size() - 1):
		var corner: Vector3 = points[i]
		var a := corner.move_toward(points[i - 1], minf(bend, corner.distance_to(points[i - 1]) * 0.49))
		var b := corner.move_toward(points[i + 1], minf(bend, corner.distance_to(points[i + 1]) * 0.49))
		for k in 7:
			path.append(a.lerp(corner, k / 6.0).lerp(corner.lerp(b, k / 6.0), k / 6.0))
	path.append(points[-1])
	_st._mesh(Shapes.tube(path, r, 1, 10), m, Vector3.ZERO, parent)


## The six-sided nut that presses a pipe tight, and the end of what it is screwed on. It points `out` along the pipe.
func _nut(at: Vector3, out: Vector3, r: float, long: float, m: Material, parent: Node3D) -> void:
	var n := Node3D.new()
	parent.add_child(n)
	n.position = at
	n.basis = Basis(Vector3.RIGHT, PI) if out == Vector3.DOWN else Basis(Quaternion(Vector3.UP, out))
	_st._mesh(Shapes.lathe([[r * 1.33, -0.010], [r * 1.33, 0.003]], 14), m, Vector3.ZERO, n)
	_st._mesh(Shapes.turned([[r * 1.35, 0.002], [r * 1.65, 0.002], [r * 1.78, 0.004], [r * 1.78, long - 0.004], [r * 1.60, long], [r, long]], 6, true), m, Vector3.ZERO, n)


## The brass body of a valve on an upright pipe, `half` as high each way from the middle, with a nut at both ends.
func _valve_body(at: Vector3, r: float, half: float, pipe: float, m: Material, parent: Node3D) -> void:
	var ends := pipe * 1.35
	_st._mesh(Shapes.turned([[ends, -half], [ends, -half * 0.72], [r - 0.001, -half * 0.55], [r, -half * 0.45], [r, half * 0.45], [r - 0.001, half * 0.55], [ends, half * 0.72], [ends, half]], 20), m, at, parent)
	_nut(at + Vector3(0, half - 0.004, 0), Vector3.UP, pipe, 0.018, m, parent)
	_nut(at - Vector3(0, half - 0.004, 0), Vector3.DOWN, pipe, 0.018, m, parent)


## A plastic knob that faces you, with grips around it.
func _wheel(at: Vector3, r: float, deep: float, grips: int, m: Material, parent: Node3D) -> void:
	_st._turned([[r * 0.80, 0.0], [r * 0.90, 0.002], [r * 0.90, deep - 0.003], [r * 0.80, deep], [r * 0.62, deep], [r * 0.55, deep - 0.002], [0.0, deep - 0.002]], at, m, parent, 20)
	for i in grips:
		var a := i * TAU / grips
		var grip := _st._box(Vector3(r * 0.24, r * 0.24, deep - 0.005), at + Vector3(sin(a), cos(a), 0) * r * 0.88 + Vector3(0, 0, deep * 0.5), m, parent, 0.0015)
		grip.rotation.z = -a


## Holds an upright pipe to the wall.
func _clip(at: Vector3, r: float, m: Material, parent: Node3D) -> void:
	_st._mesh(Shapes.turned([[r, -0.008], [r + 0.0035, -0.008], [r + 0.0035, 0.008], [r, 0.008]], 16), m, at, parent)
	_st._box(Vector3(0.012, 0.014, at.z - r), Vector3(at.x, at.y, (at.z - r) * 0.5), m, parent, 0.001)
	_st._box(Vector3(r * 2.0 + 0.010, 0.022, 0.004), Vector3(at.x, at.y, 0.002), m, parent, 0.001)


## A clip for a cable, with the nail beside it.
func _cable_clip(at: Vector3, r: float, m: Material, parent: Node3D) -> void:
	_st._box(Vector3(r * 2.0 + 0.005, 0.009, r * 2.0 + 0.004), at + Vector3(0, 0, r + 0.0015), m, parent, 0.002)
	_st._box(Vector3(0.008, 0.009, 0.007), at + Vector3(r + 0.0055, 0, 0.0035), m, parent, 0.0015)
	_st._turned([[0.0024, 0.0], [0.0020, 0.001], [0.0, 0.0012]], at + Vector3(r + 0.0060, 0, 0.007), _st._mat(Color("b4b8ba"), 0.3), parent, 8)


## These are static, since they are drawn again when the language changes, and nothing keeps this object.
static func _draw_tank_sheet(c: Control, st: Station) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Station.SIGN_WHITE)
	var parts := {"badge": _draw_tank_badge, "plate": _draw_tank_plate, "tag": _draw_tank_tag, "note": _draw_tank_note, "dial": _draw_tank_dial}
	for what: String in parts:
		var r: Rect2 = TANK_PRINT[what]
		c.draw_set_transform(r.position)
		parts[what].call(c, r.size, st)
	c.draw_set_transform(Vector2.ZERO)


## The name of the maker, across the top of the tank.
static func _draw_tank_badge(c: Control, d: Vector2, st: Station) -> void:
	var pale := Color("dcdcd0")
	c.draw_rect(Rect2(Vector2.ZERO, d), Color("35566b"))
	c.draw_rect(Rect2(6, 6, d.x - 12, d.y - 12), pale, false, 2.5)
	# A drop with a flame in it.
	var drop := PackedVector2Array([Vector2(66, 24)])
	for i in 17:
		var a := lerpf(-0.42, PI + 0.42, i / 16.0)
		drop.append(Vector2(66, 82) + Vector2(cos(a), sin(a)) * 31.0)
	c.draw_colored_polygon(drop, pale)
	c.draw_colored_polygon(PackedVector2Array([Vector2(68, 56), Vector2(78, 76), Vector2(82, 90), Vector2(76, 102), Vector2(66, 106), Vector2(55, 102), Vector2(51, 90), Vector2(56, 78), Vector2(62, 82)]), Color("b0442e"))
	st._write(c, "TORVANG", Vector2(116, 74), 54, pale)
	st._write(c, "WATER HEATER  200 L", Vector2(118, 112), 27, pale)


## The rating plate: stamped into thin metal.
static func _draw_tank_plate(c: Control, d: Vector2, st: Station) -> void:
	var ink := Station.PRINT
	c.draw_rect(Rect2(Vector2.ZERO, d), Color("b3b5ae"))
	c.draw_rect(Rect2(3, 3, d.x - 6, d.y - 6), Color(ink, 0.6), false, 2.0)
	st._centred(c, "TORVANG VARMEVERK", 34, d.x, 22, ink)
	var rows := [["TYPE", "T 200 S", "NO.", "84-31507"], ["VOLUME", "200 L", "MAX", "9 BAR"], ["VOLTAGE", "230 V ~", "POWER", "1950 W"], ["TEMP.", "40-80 °C", "WEIGHT", "62 KG"]]
	for i in rows.size():
		var y := 48.0 + i * 36.0
		c.draw_line(Vector2(20, y), Vector2(d.x - 20, y), Color(ink, 0.6), 2.0)
		for k in 4:
			st._write(c, rows[i][k], Vector2([24, 96, 196, 266][k], y + 25), 13 if k % 2 == 0 else 18, ink)
	c.draw_line(Vector2(20, 192), Vector2(d.x - 20, 192), Color(ink, 0.6), 2.0)
	st._centred(c, "MADE IN NORWAY  1984", 215, d.x, 15, ink)


## Around the knob of the thermostat, and what to do before you take the cover off.
static func _draw_tank_dial(c: Control, d: Vector2, st: Station) -> void:
	var ink := Station.PRINT
	c.draw_rect(Rect2(Vector2.ZERO, d), Color("c2c2b6"))
	c.draw_rect(Rect2(5, 5, d.x - 10, d.y - 10), ink, false, 2.5)
	# Under the middle of the knob, which is 27.5 mm above that of the cover.
	var mid := Vector2(d.x * 0.5, d.y * 0.5 - 0.0275 * TANK_PX)
	c.draw_arc(mid, 88, -PI * 0.5 - 2.1, -PI * 0.5 + 2.1, 48, ink, 3.0, true)
	for i in 9:
		var out := Vector2.UP.rotated(lerpf(-2.1, 2.1, i / 8.0))
		c.draw_line(mid + out * 88, mid + out * (104 if i % 2 == 0 else 97), ink, 3.5, true)
		if i % 2 == 0:
			st._centred(c, str(40 + i * 5), mid.y + out.y * 124 + 8, 60, 23, ink, mid.x + out.x * 126 - 30)
	st._write(c, "°C", mid + Vector2(-13, 122), 23, ink)
	st._write(c, "HEATING", Vector2(116, 350), 22, ink)
	c.draw_rect(Rect2(18, 380, d.x - 36, 106), Color("96302a"))
	st._centred(c, "SWITCH OFF THE POWER", 424, d.x - 52, 25, Color("dcdcd0"), 26)
	st._centred(c, "BEFORE YOU OPEN THIS", 460, d.x - 52, 25, Color("dcdcd0"), 26)


## Hangs on the tap.
static func _draw_tank_tag(c: Control, d: Vector2, st: Station) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, d), Color("c9a94e"))
	c.draw_circle(Vector2(d.x * 0.5, 14), 6, Station.BLACK, true, -1.0, true)
	c.draw_rect(Rect2(6, 28, d.x - 12, d.y - 34), Station.BLACK, false, 2.5)
	var lines := st.tr("STOP\nTAP\nTANK").split("\n")
	for i in lines.size():
		c.draw_string(c.get_theme_default_font(), Vector2(0, 74 + i * 32), lines[i], HORIZONTAL_ALIGNMENT_CENTER, d.x, 18, Station.BLACK)


## Somebody keeps track of when the element was changed.
static func _draw_tank_note(c: Control, d: Vector2, _station: Station) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, d), Color("d5cda4"))
	Station.scrawl(c, "new element", Vector2(14, 50), 20, Station.PEN, 2.6)
	Station.scrawl(c, "12/91", Vector2(40, 96), 24, Station.PEN, 2.6)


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
