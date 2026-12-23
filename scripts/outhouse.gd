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
