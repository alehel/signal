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


## Ribbed sections that roll up under the ceiling on two rails.
func _build_garage_door() -> void:
	var r: Rect2 = FloorPlan.ROOMS.garage
	const WIDE := 3.4
	const TALL := 2.2
	var at := r.get_center().x
	var n := _st._on_wall(Vector3(at, 0, r.position.y), 0.0)
	var sheet := _st._mat(Color("a9aea6"), 0.5)
	var seam := _st._mat(Color("4a4f4c"), 0.7)
	_st._box(Vector3(WIDE, TALL, 0.02), Vector3(0, TALL * 0.5, 0.01), seam, n, 0.0)
	for i in 4:
		var y := (i + 0.5) * TALL / 4.0
		_st._box(Vector3(WIDE - 0.02, TALL / 4.0 - 0.014, 0.03), Vector3(0, y, 0.025), sheet, n, 0.004)
		for k in 3:
			_st._box(Vector3(WIDE - 0.10, 0.012, 0.006), Vector3(0, y + (k - 1) * 0.14, 0.041), sheet, n, 0.002)
	_st._box(Vector3(WIDE, 0.035, 0.05), Vector3(0, 0.0175, 0.03), _st._mat(Station.BLACK, 0.8), n, 0.004)
	_st._box(Vector3(0.24, 0.03, 0.03), Vector3(0, 0.62, 0.065), _q._steel, n, 0.006)
	for s in [-1.0, 1.0]:
		var x: float = s * (WIDE * 0.5 + 0.035)
		_st._box(Vector3(0.07, TALL + 0.05, 0.07), Vector3(x, (TALL + 0.05) * 0.5, 0.035), _q._steel, n, 0.004)
		_st._mesh(Shapes.tube([Vector3(x, TALL - 0.05, 0.09), Vector3(x, TALL + 0.06, 0.12), Vector3(x, TALL + 0.12, 0.24), Vector3(x, TALL + 0.12, 2.3)], 0.018, 4, 8), _q._steel, Vector3.ZERO, n)
		_st._rod(Vector3(x, TALL + 0.12, 2.28), Vector3(x, Quarters.HEIGHT, 2.28), 0.008, _q._steel, n)
	_st._box(Vector3(WIDE + 0.14, 0.09, 0.07), Vector3(0, TALL + 0.045, 0.035), _q._steel, n, 0.004)


## Where the car stands: a stain of oil, and a drain.
func _build_garage_floor() -> void:
	var r: Rect2 = FloorPlan.ROOMS.garage
	var at := r.get_center().x
	var seam := _st._mat(Color("4a4f4c"), 0.7)
	for spot: Array in [[Vector2(-0.10, 2.3), Vector2(0.75, 0.55)], [Vector2(0.22, 2.75), Vector2(0.36, 0.30)], [Vector2(-0.30, 3.05), Vector2(0.22, 0.20)]]:
		_st._shadow(spot[1], Vector3(at + spot[0].x, 0.003 - Station.TOP, r.position.y + spot[0].y))
	_st._box(Vector3(0.30, 0.006, 0.30), Vector3(at, 0.003, r.position.y + 4.0), _q._steel, null, 0.002)
	for i in 7:
		_st._box(Vector3(0.24, 0.002, 0.016), Vector3(at, 0.0065, r.position.y + 3.895 + i * 0.035), seam, null, 0.0)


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
