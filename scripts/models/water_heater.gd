class_name WaterHeater
extends RefCounted
## The tank for hot water, which stands in the corner on four feet: 200 litres. Its pipes and its cable come
## down the wall, which is at z = 0.

const OFF := 0.36  ## From the wall to the middle of the tank.
const RADIUS := 0.29
const PX := 2800.0  ## The print on the tank, in pixels to the metre.
const SHEET := Vector2i(876, 518)
## The parts of that sheet.
const PARTS := {
	"badge": Rect2(0, 0, 476, 140),
	"plate": Rect2(0, 148, 364, 238),
	"tag": Rect2(372, 148, 104, 176),
	"note": Rect2(0, 394, 176, 124),
	"dial": Rect2(484, 0, 392, 504),
}

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(wall: Node3D) -> void:
	var tank := Node3D.new()
	wall.add_child(tank)
	tank.position.z = OFF
	var prints := _ws._drawn(SHEET, _draw_sheet.bind(_ws), true, 2)
	_build_jacket(tank, prints)
	_build_cover(tank, prints)
	_build_pipes(wall, OFF, prints)
	_build_cable(wall, OFF)
	_ws._quad(Vector2(0.76, 0.76), Vector3(0, 0.0042, OFF), _ws._blob, wall).rotation.x = -PI * 0.5


## An enamelled jacket between a loose lid and a ring at the bottom, on feet that screw in and out.
func _build_jacket(tank: Node3D, prints: Material) -> void:
	var white := _ws._mat(Color("cfcfc4"), 0.3)
	var grey := _ws._mat(Color("868a83"), 0.4)
	var dark := _ws._mat(Color("26282b"), 0.4)
	var steel := _ws._mat(Color("b4b8ba"), 0.3)
	const R := RADIUS
	const SEGS := 56
	# The points just inside each end keep the shading of the bends out of the straight part.
	_ws._mesh(Shapes.turned([[0.0, 0.088], [R - 0.012, 0.088], [R - 0.003, 0.091], [R + 0.003, 0.098], [R + 0.003, 0.100], [R + 0.003, 0.140], [R + 0.003, 0.142], [R + 0.0005, 0.145], [R - 0.004, 0.145]], SEGS), grey, Vector3.ZERO, tank)
	_ws._mesh(Shapes.turned([[R - 0.005, 0.143], [R - 0.005, 1.300]], SEGS), dark, Vector3.ZERO, tank)
	_ws._mesh(Shapes.turned([[R - 0.005, 0.1485], [R - 0.001, 0.1495], [R, 0.152], [R, 0.155], [R, 1.262]], SEGS), white, Vector3.ZERO, tank)
	# The lid reaches down over the jacket, with a dark gap under its edge.
	_ws._mesh(Shapes.turned([[R - 0.001, 1.262], [R + 0.001, 1.268]], SEGS), dark, Vector3.ZERO, tank)
	var lid := [[R + 0.0005, 1.268], [R + 0.0045, 1.268], [R + 0.0060, 1.270], [R + 0.0060, 1.275], [R + 0.0035, 1.278], [R + 0.0035, 1.280], [R + 0.0035, 1.306], [R + 0.0035, 1.308]]
	for i in range(1, 6):
		var a := i / 5.0 * PI * 0.42
		lid.append([R + 0.0035 - 0.020 * (1.0 - cos(a)), 1.308 + 0.020 * sin(a)])
	lid.append_array([[0.225, 1.341], [0.160, 1.351], [0.156, 1.355], [0.150, 1.356], [0.080, 1.359], [0.0, 1.360]])
	_ws._mesh(Shapes.turned(lid, SEGS), white, Vector3.ZERO, tank)
	for i in 4:
		var side := Node3D.new()
		tank.add_child(side)
		side.rotation.y = -0.42 + (i + 0.5) * PI * 0.5
		_ws._screw(Vector3(0, 1.293, R + 0.0030), 0.0055, side)
		# A foot: a bracket under the bottom, a thread with a nut, and a shoe.
		_ws._box(Vector3(0.050, 0.012, 0.060), Vector3(0, 0.083, R - 0.050), grey, side, 0.003)
		_ws._cylinder(0.0065, 0.060, Vector3(0, 0.050, R - 0.050), steel, side, -1.0, 10)
		_ws._mesh(Shapes.turned([[0.0125, 0.064], [0.0125, 0.076]], 6, true), steel, Vector3(0, 0, R - 0.050), side)
		_ws._mesh(Shapes.lathe([[0.0125, 0.063], [0.0, 0.063]], 6), steel, Vector3(0, 0, R - 0.050), side)
		_ws._mesh(Shapes.turned([[0.024, 0.0], [0.024, 0.010], [0.020, 0.015], [0.014, 0.017], [0.012, 0.028], [0.0, 0.028]], 18), dark, Vector3(0, 0, R - 0.050), side)
	# Where the sheet closes: one edge is folded over the other.
	var fold := Node3D.new()
	tank.add_child(fold)
	fold.rotation.y = 0.42
	_ws._box(Vector3(0.003, 1.112, 0.004), Vector3(-0.0100, 0.705, R - 0.0010), dark, fold, 0.0)
	_ws._box(Vector3(0.017, 1.112, 0.007), Vector3(0.0, 0.705, R - 0.0005), white, fold, 0.002)
	# What it says follows the curve.
	var front := Node3D.new()
	tank.add_child(front)
	front.rotation.y = -0.42
	_print("badge", Vector3(0, 1.120, 0), front, prints)
	_print("plate", Vector3(0, 0.690, 0), front, prints)
	_print("note", Vector3(0.112, 0.632, 0.0012), front, prints).rotation.z = -0.05
	for x in [-0.058, 0.058]:
		for y in [-0.035, 0.035]:
			var rivet := _ws._mesh(Shapes.lathe([[0.0032, 0.0], [0.0024, 0.0014], [0.0, 0.0018]], 10), steel, Vector3(x, 0.690 + y, sqrt(R * R - x * x) + 0.0014), front)
			rivet.rotation.x = PI * 0.5


## A part of the sheet on the jacket. `at` is measured from the axis of the tank, and out from the enamel.
func _print(what: String, at: Vector3, parent: Node3D, prints: Material) -> Workshop.Part:
	var cut: Rect2 = PARTS[what]
	var d := cut.size / PX
	var bend := func(x: float, _y: float) -> float:
		var across := at.x + x * d.x * 0.5
		return sqrt(RADIUS * RADIUS - across * across) + 0.0014
	return _ws._mesh(Shapes.sheet(d, _ws._portion(cut, SHEET), bend, 8), prints, at, parent)


## The element and the thermostat are behind a cover low on the front, held by four screws.
func _build_cover(tank: Node3D, prints: Material) -> void:
	var white := _ws._mat(Color("cfcfc4"), 0.3)
	var dark := _ws._mat(Color("26282b"), 0.4)
	var lid := _ws._mat(Color("4a5052"), 0.4)
	var n := Node3D.new()
	tank.add_child(n)
	n.rotation.y = -0.42
	n.position.y = 0.385
	_ws._mesh(Shapes.loft([[0.208, 0.258, 0.018, 0.302], [0.214, 0.264, 0.021, 0.3005], [0.216, 0.266, 0.022, 0.297], [0.216, 0.266, 0.022, 0.258]], true, false), white, Vector3.ZERO, n)
	_ws._mesh(Shapes.loft([[0.203, 0.253, 0.016, 0.3032], [0.203, 0.253, 0.016, 0.300]], true, false), dark, Vector3.ZERO, n)
	_ws._mesh(Shapes.loft([[0.188, 0.238, 0.011, 0.3180], [0.194, 0.244, 0.014, 0.3168], [0.196, 0.246, 0.015, 0.3135], [0.196, 0.246, 0.015, 0.302]], true, false), lid, Vector3.ZERO, n)
	for x in [-0.083, 0.083]:
		for y in [-0.108, 0.108]:
			_ws._turned([[0.0085, 0.0], [0.0085, 0.0008], [0.0, 0.0008]], Vector3(x, y, 0.3180), dark, n, 16)
			_ws._screw(Vector3(x, y, 0.3186), 0.0062, n)
	var cut: Rect2 = PARTS.dial
	_ws._facing(cut.size / PX, Vector3(0, 0, 0.3192), prints, cut, SHEET, n)
	_ws._knob(Vector3(0, 0.0275, 0.3192), 0.020, n, 0.85)
	# The lamp is on while it heats.
	var lamp := Vector3(-0.042, -0.032, 0.3192)
	_ws._turned([[0.0092, 0.0], [0.0092, 0.0025], [0.0080, 0.0035], [0.0066, 0.0035]], lamp, dark, n, 18)
	_ws._turned([[0.0068, 0.0025], [0.0058, 0.0050], [0.0034, 0.0066], [0.0, 0.0072]], lamp, _ws._glow(Color("d8452c")), n, 16)
	# The gland that the cable goes in through, on the underside.
	var gland := _ws._mesh(Shapes.turned([[0.0135, 0.0], [0.0135, 0.008]], 6, true), dark, Vector3(0, -0.141, 0.284), n)
	gland.rotation.y = 0.2
	_ws._mesh(Shapes.turned([[0.0, -0.022], [0.0058, -0.022], [0.0085, -0.016], [0.0115, -0.004], [0.0115, 0.0]], 16), dark, Vector3(0, -0.141, 0.284), n)


## Cold water comes down on the left, through a tap and the valve that lets go of the pressure. Hot
## water goes up on the right, mixed with some of the cold.
func _build_pipes(wall: Node3D, off: float, prints: Material) -> void:
	var copper := _ws._mat(Color("a8653f"), 0.3)
	var brass := _ws._mat(Color("a98a4a"), 0.3)
	var steel := _ws._mat(Color("b4b8ba"), 0.3)
	var dark := _ws._mat(Color("26282b"), 0.4)
	var plastic := _ws._mat(Color("c4c2b4"), 0.5)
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
		_ws._mesh(Shapes.turned([[0.024, 0.0], [0.024, 0.003], [0.019, 0.006], [0.014, 0.007]], 20), dark, Vector3(x, LID - 0.002, off), wall)
		_nut(Vector3(x, LID + 0.006, off), Vector3.UP, R, 0.022, brass, wall)
		_clip(Vector3(x, 2.050, CLEAR), R, plastic, wall)
		_ws._mesh(Shapes.turned([[0.013, -0.006], [0.024, -0.005], [0.027, -0.002], [0.027, 0.0]], 20), plastic, Vector3(x, Quarters.LOW, CLEAR), wall)

	# Across from the cold to the hot.
	_ws._rod(Vector3(-X, TEE, off), Vector3(X, TEE, off), R, copper, wall)
	_valve_body(Vector3(-X, TEE, off), 0.0155, 0.024, R, brass, wall)
	_nut(Vector3(-X + 0.012, TEE, off), Vector3.RIGHT, R, 0.018, brass, wall)
	# The mixing valve, with its knob.
	var mixer := Vector3(X, TEE, off)
	_valve_body(mixer, 0.0215, 0.030, R, brass, wall)
	_nut(mixer + Vector3(-0.020, 0, 0), Vector3.LEFT, R, 0.018, brass, wall)
	_ws._turned([[0.017, 0.012], [0.017, 0.030], [0.013, 0.032], [0.013, 0.036]], mixer, brass, wall, 18)
	_wheel(mixer + Vector3(0, 0, 0.034), 0.024, 0.026, 12, dark, wall)
	_ws._box(Vector3(0.003, 0.0040, 0.0012), mixer + Vector3(0.0089, 0.0145, 0.0602), _ws._mat(Workshop.SIGN_WHITE, 0.5), wall, 0.0).rotation.z = -0.55

	# The safety valve. The pipe from its side ends over a pan on the floor.
	var safe := Vector3(-X, SAFE, off)
	_valve_body(safe, 0.0185, 0.030, R, brass, wall)
	_ws._turned([[0.015, 0.012], [0.015, 0.032], [0.011, 0.035], [0.011, 0.038]], safe, brass, wall, 18)
	_wheel(safe + Vector3(0, 0, 0.036), 0.0195, 0.022, 10, _ws._mat(Color("96302a"), 0.4), wall)
	const SIDE := -0.365
	_pipe([safe, Vector3(SIDE, SAFE, off), Vector3(SIDE, SAFE, CLEAR), Vector3(SIDE, 0.200, CLEAR), Vector3(SIDE, 0.150, 0.105), Vector3(SIDE, 0.105, 0.105)], 0.040, THIN, copper, wall)
	_nut(safe + Vector3(-0.018, 0, 0), Vector3.LEFT, THIN, 0.017, brass, wall)
	for y in [1.420, 0.920, 0.380]:
		_clip(Vector3(SIDE, y, CLEAR), THIN, plastic, wall)
	_ws._mesh(Shapes.turned([[0.0, 0.001], [0.070, 0.001], [0.074, 0.003], [0.088, 0.036], [0.0915, 0.038], [0.0915, 0.041], [0.088, 0.041], [0.085, 0.038], [0.0730, 0.008], [0.070, 0.006], [0.0, 0.006]], 28), steel, Vector3(SIDE, 0, 0.105), wall)
	_ws._mesh(Shapes.lathe([[0.0755, 0.013], [0.0, 0.013]], 28), _ws._mat(Color("59625f"), 0.3), Vector3(SIDE, 0, 0.105), wall)

	# The tap that shuts it all off. Its lever is in line with the pipe, so it is open.
	var tap := Vector3(-X, TAP, off)
	_valve_body(tap, 0.0195, 0.026, R, brass, wall)
	_ws._turned([[0.0105, 0.012], [0.0105, 0.028], [0.007, 0.030], [0.007, 0.036]], tap, brass, wall, 14)
	var lever := Node3D.new()
	wall.add_child(lever)
	lever.position = tap + Vector3(0, 0, 0.0345)
	lever.rotation.z = 0.06
	_ws._box(Vector3(0.017, 0.030, 0.003), Vector3(0, -0.006, 0), steel, lever, 0.001)
	_ws._mesh(Shapes.loft([[0.012, 0.062, 0.005, 0.0050], [0.016, 0.066, 0.007, 0.0030], [0.016, 0.066, 0.007, -0.0030], [0.012, 0.062, 0.005, -0.0050]]), _ws._mat(Color("35566b"), 0.4), Vector3(0, -0.050, 0.0005), lever)
	_ws._turned([[0.0065, 0.0], [0.0065, 0.0045], [0.0055, 0.0055], [0.0, 0.0055]], Vector3(0, 0, 0.0012), steel, lever, 6)
	# And a tag on a string that says so.
	var cut: Rect2 = PARTS.tag
	var tag := Node3D.new()
	wall.add_child(tag)
	tag.position = tap + Vector3(-0.052, -0.004, 0.018)
	tag.rotation = Vector3(0.0, -0.35, 0.07)
	_ws._mesh(Shapes.tube([Vector3(0, -0.004, 0.0015), Vector3(0.008, 0.024, -0.008), Vector3(0.030, 0.052, -0.020), Vector3(0.046, 0.054, -0.0220), Vector3(0.059, 0.053, -0.035), Vector3(0.046, 0.052, -0.048), Vector3(0.033, 0.051, -0.035)], 0.0014, 4, 4), plastic, Vector3.ZERO, tag)
	_ws._box(Vector3(cut.size.x, cut.size.y, 0) / PX + Vector3(0, 0, 0.0014), Vector3(0, -0.0315, 0), _ws._mat(Workshop.SIGN_WHITE, 0.5), tag, 0.0)
	_ws._facing(cut.size / PX, Vector3(0, -0.0315, 0.0017), prints, cut, SHEET, tag)


## The cable goes over the floor and up the wall, to a socket that has a cable of its own from above.
func _build_cable(wall: Node3D, off: float) -> void:
	var grey := _ws._mat(Color("8d8f89"), 0.5)
	var plastic := _ws._mat(Color("c4c2b4"), 0.5)
	var box := _ws._mat(Color("bdb89f"), 0.5)
	const X := -0.52
	const Y := 0.90
	const R := 0.0045
	# Where the gland is, at the front of the tank.
	var from := Vector3(sin(-0.42) * 0.284, 0.224, off + cos(-0.42) * 0.284)
	_ws._mesh(Shapes.tube([from + Vector3(0, 0.004, 0), from + Vector3(-0.006, -0.030, 0.010), Vector3(from.x - 0.024, 0.120, from.z + 0.030), Vector3(from.x - 0.055, 0.040, from.z + 0.026), Vector3(from.x - 0.135, 0.0055, from.z - 0.045), Vector3(-0.440, 0.0055, off + 0.02),
		Vector3(X + 0.012, 0.007, 0.130), Vector3(X, 0.045, 0.022), Vector3(X, 0.140, 0.0055), Vector3(X, 0.450, 0.0055), Vector3(X, Y - 0.165, 0.0060), Vector3(X, Y - 0.105, 0.030), Vector3(X, Y - 0.068, 0.050), Vector3(X, Y - 0.030, 0.055)], R, 6, 6), grey, Vector3.ZERO, wall)
	for y in [0.180, 0.450, 0.720]:
		_cable_clip(Vector3(X, y, 0), R, plastic, wall)
	_ws._mesh(Shapes.loft([[0.080, 0.080, 0.007, 0.034], [0.084, 0.084, 0.009, 0.031], [0.084, 0.084, 0.009, 0.0]], true, false), box, Vector3(X, Y, 0), wall)
	_ws._socket(Vector3(X, Y, 0.034), wall)
	# The plug, with its cable out of the bottom.
	var plug := Vector3(X, Y, 0.043)
	_ws._turned([[0.0180, 0.0], [0.0180, 0.004], [0.0195, 0.006], [0.0195, 0.020], [0.0170, 0.026], [0.0110, 0.028], [0.0, 0.0285]], plug, grey, wall, 22)
	_ws._mesh(Shapes.turned([[0.0058, -0.040], [0.0072, -0.036], [0.0090, -0.014], [0.0090, 0.0]], 12), grey, plug + Vector3(0, 0, 0.012), wall)
	# Up to the ceiling, and from there to the fuses.
	_ws._rod(Vector3(X, Y + 0.036, 0.0055), Vector3(X, Quarters.LOW, 0.0055), R, plastic, wall)
	_ws._mesh(Shapes.turned([[0.0095, 0.0], [0.0095, 0.006], [0.0070, 0.010], [0.0045, 0.011]], 12), box, Vector3(X, Y + 0.041, 0.0110), wall)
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
	_ws._mesh(Shapes.tube(path, r, 1, 10), m, Vector3.ZERO, parent)


## The six-sided nut that presses a pipe tight, and the end of what it is screwed on. It points `out` along the pipe.
func _nut(at: Vector3, out: Vector3, r: float, long: float, m: Material, parent: Node3D) -> void:
	var n := Node3D.new()
	parent.add_child(n)
	n.position = at
	n.basis = Basis(Vector3.RIGHT, PI) if out == Vector3.DOWN else Basis(Quaternion(Vector3.UP, out))
	_ws._mesh(Shapes.lathe([[r * 1.33, -0.010], [r * 1.33, 0.003]], 14), m, Vector3.ZERO, n)
	_ws._mesh(Shapes.turned([[r * 1.35, 0.002], [r * 1.65, 0.002], [r * 1.78, 0.004], [r * 1.78, long - 0.004], [r * 1.60, long], [r, long]], 6, true), m, Vector3.ZERO, n)


## The brass body of a valve on an upright pipe, `half` as high each way from the middle, with a nut at both ends.
func _valve_body(at: Vector3, r: float, half: float, pipe: float, m: Material, parent: Node3D) -> void:
	var ends := pipe * 1.35
	_ws._mesh(Shapes.turned([[ends, -half], [ends, -half * 0.72], [r - 0.001, -half * 0.55], [r, -half * 0.45], [r, half * 0.45], [r - 0.001, half * 0.55], [ends, half * 0.72], [ends, half]], 20), m, at, parent)
	_nut(at + Vector3(0, half - 0.004, 0), Vector3.UP, pipe, 0.018, m, parent)
	_nut(at - Vector3(0, half - 0.004, 0), Vector3.DOWN, pipe, 0.018, m, parent)


## A plastic knob that faces you, with grips around it.
func _wheel(at: Vector3, r: float, deep: float, grips: int, m: Material, parent: Node3D) -> void:
	_ws._turned([[r * 0.80, 0.0], [r * 0.90, 0.002], [r * 0.90, deep - 0.003], [r * 0.80, deep], [r * 0.62, deep], [r * 0.55, deep - 0.002], [0.0, deep - 0.002]], at, m, parent, 20)
	for i in grips:
		var a := i * TAU / grips
		var grip := _ws._box(Vector3(r * 0.24, r * 0.24, deep - 0.005), at + Vector3(sin(a), cos(a), 0) * r * 0.88 + Vector3(0, 0, deep * 0.5), m, parent, 0.0015)
		grip.rotation.z = -a


## Holds an upright pipe to the wall.
func _clip(at: Vector3, r: float, m: Material, parent: Node3D) -> void:
	_ws._mesh(Shapes.turned([[r, -0.008], [r + 0.0035, -0.008], [r + 0.0035, 0.008], [r, 0.008]], 16), m, at, parent)
	_ws._box(Vector3(0.012, 0.014, at.z - r), Vector3(at.x, at.y, (at.z - r) * 0.5), m, parent, 0.001)
	_ws._box(Vector3(r * 2.0 + 0.010, 0.022, 0.004), Vector3(at.x, at.y, 0.002), m, parent, 0.001)


## A clip for a cable, with the nail beside it.
func _cable_clip(at: Vector3, r: float, m: Material, parent: Node3D) -> void:
	_ws._box(Vector3(r * 2.0 + 0.005, 0.009, r * 2.0 + 0.004), at + Vector3(0, 0, r + 0.0015), m, parent, 0.002)
	_ws._box(Vector3(0.008, 0.009, 0.007), at + Vector3(r + 0.0055, 0, 0.0035), m, parent, 0.0015)
	_ws._turned([[0.0024, 0.0], [0.0020, 0.001], [0.0, 0.0012]], at + Vector3(r + 0.0060, 0, 0.007), _ws._mat(Color("b4b8ba"), 0.3), parent, 8)


## These are static, since they are drawn again when the language changes, and nothing keeps this object.
static func _draw_sheet(c: Control, ws: Workshop) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Workshop.SIGN_WHITE)
	var parts := {"badge": _draw_badge, "plate": _draw_plate, "tag": _draw_tag, "note": _draw_note, "dial": _draw_dial}
	for what: String in parts:
		var r: Rect2 = PARTS[what]
		c.draw_set_transform(r.position)
		parts[what].call(c, r.size, ws)
	c.draw_set_transform(Vector2.ZERO)


## The name of the maker, across the top of the tank.
static func _draw_badge(c: Control, d: Vector2, ws: Workshop) -> void:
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
	ws._write(c, "TORVANG", Vector2(116, 74), 54, pale)
	ws._write(c, "WATER HEATER  200 L", Vector2(118, 112), 27, pale)


## The rating plate: stamped into thin metal.
static func _draw_plate(c: Control, d: Vector2, ws: Workshop) -> void:
	var ink := Workshop.PRINT
	c.draw_rect(Rect2(Vector2.ZERO, d), Color("b3b5ae"))
	c.draw_rect(Rect2(3, 3, d.x - 6, d.y - 6), Color(ink, 0.6), false, 2.0)
	ws._centred(c, "TORVANG VARMEVERK", 34, d.x, 22, ink)
	var rows := [["TYPE", "T 200 S", "NO.", "84-31507"], ["VOLUME", "200 L", "MAX", "9 BAR"], ["VOLTAGE", "230 V ~", "POWER", "1950 W"], ["TEMP.", "40-80 °C", "WEIGHT", "62 KG"]]
	for i in rows.size():
		var y := 48.0 + i * 36.0
		c.draw_line(Vector2(20, y), Vector2(d.x - 20, y), Color(ink, 0.6), 2.0)
		for k in 4:
			ws._write(c, rows[i][k], Vector2([24, 96, 196, 266][k], y + 25), 13 if k % 2 == 0 else 18, ink)
	c.draw_line(Vector2(20, 192), Vector2(d.x - 20, 192), Color(ink, 0.6), 2.0)
	ws._centred(c, "MADE IN NORWAY  1984", 215, d.x, 15, ink)


## Around the knob of the thermostat, and what to do before you take the cover off.
static func _draw_dial(c: Control, d: Vector2, ws: Workshop) -> void:
	var ink := Workshop.PRINT
	c.draw_rect(Rect2(Vector2.ZERO, d), Color("c2c2b6"))
	c.draw_rect(Rect2(5, 5, d.x - 10, d.y - 10), ink, false, 2.5)
	# Under the middle of the knob, which is 27.5 mm above that of the cover.
	var mid := Vector2(d.x * 0.5, d.y * 0.5 - 0.0275 * PX)
	c.draw_arc(mid, 88, -PI * 0.5 - 2.1, -PI * 0.5 + 2.1, 48, ink, 3.0, true)
	for i in 9:
		var out := Vector2.UP.rotated(lerpf(-2.1, 2.1, i / 8.0))
		c.draw_line(mid + out * 88, mid + out * (104 if i % 2 == 0 else 97), ink, 3.5, true)
		if i % 2 == 0:
			ws._centred(c, str(40 + i * 5), mid.y + out.y * 124 + 8, 60, 23, ink, mid.x + out.x * 126 - 30)
	ws._write(c, "°C", mid + Vector2(-13, 122), 23, ink)
	ws._write(c, "HEATING", Vector2(116, 350), 22, ink)
	c.draw_rect(Rect2(18, 380, d.x - 36, 106), Color("96302a"))
	ws._centred(c, "SWITCH OFF THE POWER", 424, d.x - 52, 25, Color("dcdcd0"), 26)
	ws._centred(c, "BEFORE YOU OPEN THIS", 460, d.x - 52, 25, Color("dcdcd0"), 26)


## Hangs on the tap.
static func _draw_tag(c: Control, d: Vector2, ws: Workshop) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, d), Color("c9a94e"))
	c.draw_circle(Vector2(d.x * 0.5, 14), 6, Workshop.BLACK, true, -1.0, true)
	c.draw_rect(Rect2(6, 28, d.x - 12, d.y - 34), Workshop.BLACK, false, 2.5)
	var lines := ws.tr("STOP\nTAP\nTANK").split("\n")
	for i in lines.size():
		c.draw_string(c.get_theme_default_font(), Vector2(0, 74 + i * 32), lines[i], HORIZONTAL_ALIGNMENT_CENTER, d.x, 18, Workshop.BLACK)


## Somebody keeps track of when the element was changed.
static func _draw_note(c: Control, d: Vector2, _workshop: Workshop) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, d), Color("d5cda4"))
	Workshop.scrawl(c, "new element", Vector2(12, 50), 15.0, Workshop.PEN)
	Workshop.scrawl(c, "12/91", Vector2(40, 94), 20.0, Workshop.PEN)
