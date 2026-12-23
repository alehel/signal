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
