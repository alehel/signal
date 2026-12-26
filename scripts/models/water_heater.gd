class_name WaterHeater
extends RefCounted
## The tank for hot water, which stands in the corner: 200 litres in a blue jacket, from 1984. Its pipes
## and its cable come down the wall, which is at z = 0. It is made after a real one:
## reference/props/water_heater/README.md.

const OFF := 0.36  ## From the wall to the middle of the tank.
const RADIUS := 0.29
const FRONT := -0.42  ## Its front is turned this much towards the door.
const LID := 1.264  ## The middle of the lid,
const SHOULDER := Vector2(0.257, 1.258)  ## and where that begins to bend down: from the middle, and up.
const HOT := LID + 0.058  ## Where hot water leaves the neck.
const TOP := LID + 0.118  ## The valves on it.
const MIX := 0.056  ## How far to the right the mixing valve is.
const PIPE := 0.0075  ## All pipes are of 15 mm.
const GLAND := Vector3(0.042, 0.124, 0.296)  ## Where the cable goes in, from the middle of the tank.
const PX := 2800.0  ## The print on the tank, in pixels to the metre.
const SHEET := Vector2i(820, 568)
## The parts of that sheet.
const PARTS := {
	"badge": Rect2(0, 0, 700, 210),
	"plate": Rect2(0, 218, 560, 350),
	"tag": Rect2(708, 0, 104, 176),
	"note": Rect2(568, 218, 176, 124),
	"number": Rect2(568, 350, 168, 36),
}
const PRINT_RED := Color("b0392e")
const PRINT_BLUE := Color("2c4283")
const PRINT_PALE := Color("dcdcd0")

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(wall: Node3D) -> void:
	var tank := Node3D.new()
	wall.add_child(tank)
	tank.position.z = OFF
	tank.rotation.y = FRONT
	var prints := _ws._drawn(SHEET, _draw_sheet.bind(_ws), true, 2)
	_build_jacket(tank, prints)
	_build_cover(tank)
	_build_valves(wall)
	_build_pipes(wall, prints)
	_build_cable(wall, OFF)
	_ws._quad(Vector2(0.76, 0.76), Vector3(0, 0.0042, OFF), _ws._blob, wall).rotation.x = -PI * 0.5


## An enamelled jacket under a loose lid, on three low feet that screw in and out.
func _build_jacket(tank: Node3D, prints: Material) -> void:
	var blue := _ws._mat(Color("7397a5"), 0.3)
	var steel := _ws._mat(Color("b4b8ba"), 0.3)
	var dark := _ws._mat(Color("26282b"), 0.4)
	const R := RADIUS
	const SEGS := 56
	# The points just inside each end keep the shading of the bends out of the straight part.
	_ws._mesh(Shapes.turned([[0.0, 0.030], [R - 0.012, 0.030], [R - 0.003, 0.032], [R, 0.038], [R, 0.041], [R, 1.172], [R, 1.174], [R + 0.0022, 1.177], [R + 0.0022, 1.180], [R, 1.183], [R, 1.188]], SEGS), blue, Vector3.ZERO, tank)
	# The lid reaches down over the jacket, with a dark gap under its edge.
	_ws._mesh(Shapes.turned([[R - 0.001, 1.186], [R + 0.001, 1.191]], SEGS), dark, Vector3.ZERO, tank)
	var lid := [[R + 0.0005, 1.190], [R + 0.0035, 1.190], [R + 0.0045, 1.192], [R + 0.0045, 1.195], [R + 0.0045, 1.216], [R + 0.0045, 1.218]]
	for i in range(1, 8):
		var a := i / 7.0 * PI * 0.48
		lid.append([R - 0.0355 + 0.040 * cos(a), 1.218 + 0.040 * sin(a)])
	lid.append_array([[SHOULDER.x - 0.006, SHOULDER.y + 0.0002], [0.0, LID]])
	_ws._mesh(Shapes.turned(lid, SEGS), blue, Vector3.ZERO, tank)
	for i in 3:
		var side := Node3D.new()
		tank.add_child(side)
		side.rotation.y = i * TAU / 3.0 + 0.5
		_ws._cylinder(0.0065, 0.024, Vector3(0, 0.020, R - 0.045), steel, side, -1.0, 10)
		_ws._mesh(Shapes.turned([[0.023, 0.0], [0.023, 0.009], [0.019, 0.012], [0.0, 0.012]], 16), dark, Vector3(0, 0, R - 0.045), side)

	# What it says on the front follows the curve.
	_print("badge", Vector3(0, 0.880, 0), tank, prints)
	_print("note", Vector3(0.085, 0.455, 0.0012), tank, prints).rotation.z = -0.05
	# The plate, and a strip with its number, are riveted to the lid.
	_lay("plate", Vector2(0.030, 0.162), 0.0, tank, prints)
	_lay("number", Vector2(-0.100, 0.165), PI * 0.5, tank, prints)
	for x in [-0.0945, 0.0945]:
		for z in [-0.057, 0.057]:
			var at := Vector2(0.030 + x, 0.162 + z)
			_ws._mesh(Shapes.lathe([[0.0030, 0.0], [0.0022, 0.0012], [0.0, 0.0016]], 8), steel, Vector3(at.x, _top(at) + 0.0012, at.y), tank)


## A part of the sheet on the jacket. `at` is measured from the axis of the tank, and out from the enamel.
func _print(what: String, at: Vector3, parent: Node3D, prints: Material) -> Workshop.Part:
	var cut: Rect2 = PARTS[what]
	var d := cut.size / PX
	var bend := func(x: float, _y: float) -> float:
		var across := at.x + x * d.x * 0.5
		return sqrt(RADIUS * RADIUS - across * across) + 0.0014
	return _ws._mesh(Shapes.sheet(d, _ws._portion(cut, SHEET), bend, 10), prints, at, parent)


## A part of the sheet on the lid, with its middle at `at`, turned by `turn`.
func _lay(what: String, at: Vector2, turn: float, parent: Node3D, prints: Material) -> void:
	var cut: Rect2 = PARTS[what]
	var place := func(p: Vector2) -> Vector3:
		var to := at + ((p - Vector2(0.5, 0.5)) * cut.size / PX).rotated(turn)
		return Vector3(to.x, _top(to) + 0.0012, to.y)
	_ws._mesh(Shapes.printed(place, Vector2i(6, 4), _ws._portion(cut, SHEET)), prints, Vector3.ZERO, parent)


## How high the lid is there.
func _top(at: Vector2) -> float:
	return lerpf(LID, SHOULDER.y, at.length() / SHOULDER.x)


## The element and the thermostat are behind a blank cover low on the front. The cable goes in at its
## corner.
func _build_cover(tank: Node3D) -> void:
	var dark := _ws._mat(Color("26282b"), 0.4)
	var white := _ws._mat(Color("c9c5b8"), 0.4)
	const D := Vector2(0.118, 0.239)
	const Y := 0.250
	var bend := func(p: Vector3) -> Vector3:
		return Vector3(p.x, p.y, p.z + sqrt(RADIUS * RADIUS - p.x * p.x))
	_ws._mesh(Shapes.cushion(D + Vector2(0.005, 0.005), 0.012, [[0.0, 0.0010], [0.0, -0.002]], bend), dark, Vector3(0, Y, 0), tank)
	_ws._mesh(Shapes.cushion(D, 0.012, [[0.044, 0.0080], [0.005, 0.0080], [0.0012, 0.0074], [0.0, 0.0056], [0.0, 0.0]], bend), white, Vector3(0, Y, 0), tank)
	_ws._countersunk(Vector3(0, Y - D.y * 0.5 - 0.016, RADIUS), tank)
	var gland := Node3D.new()
	tank.add_child(gland)
	gland.position = GLAND
	gland.rotation.x = -0.35
	_ws._mesh(Shapes.turned([[0.0, -0.030], [0.0058, -0.030], [0.0095, -0.024], [0.0110, -0.012], [0.0110, -0.010]], 14), white, Vector3.ZERO, gland)
	_ws._mesh(Shapes.turned([[0.0110, -0.010], [0.0135, -0.010], [0.0135, 0.0], [0.0100, 0.0], [0.0100, 0.016], [0.0, 0.016]], 8, true), white, Vector3.ZERO, gland)


## All of it stands on one neck in the middle of the lid. Hot water leaves the neck to the back. Above
## that, the safety valve lies across it with a black knob at each end, and beside that is the
## valve that mixes cold water into the hot, with a blue one.
func _build_valves(wall: Node3D) -> void:
	var brass := _ws._mat(Color("9a8350"), 0.35)
	var dark := _ws._mat(Color("26282b"), 0.4)
	var blue := _ws._mat(Color("35669c"), 0.4)
	var n := Node3D.new()
	wall.add_child(n)
	n.position = Vector3(0, 0, OFF)
	_ws._mesh(Shapes.turned([[0.027, LID - 0.002], [0.027, LID + 0.003], [0.023, LID + 0.006], [0.018, LID + 0.006]], 20), dark, Vector3.ZERO, n)
	_ws._mesh(Shapes.turned([[0.0205, LID + 0.005], [0.0225, LID + 0.007], [0.0225, LID + 0.026], [0.0205, LID + 0.028], [0.016, LID + 0.028]], 6, true), brass, Vector3.ZERO, n)
	_ws._mesh(Shapes.turned([[0.0175, LID + 0.026], [0.0175, HOT + 0.022], [0.0160, HOT + 0.024], [0.0160, TOP]], 20), brass, Vector3.ZERO, n)
	_ws._rod(Vector3(0, HOT, 0), Vector3(0, HOT, -0.030), 0.0125, brass, n)
	_nut(Vector3(0, HOT, -0.030), Vector3.FORWARD, PIPE, 0.018, brass, n)
	# The safety valve, and its way out to the left.
	_ws._turned([[0.0, -0.034], [0.0215, -0.034], [0.0225, -0.032], [0.0225, 0.032], [0.0215, 0.034], [0.0, 0.034]], Vector3(0, TOP, 0), brass, n, 22)
	_ws._rod(Vector3(-0.015, TOP, 0), Vector3(-0.030, TOP, 0), 0.0125, brass, n)
	_nut(Vector3(-0.030, TOP, 0), Vector3.LEFT, PIPE, 0.017, brass, n)
	for turn in [0.0, PI]:
		var end := Node3D.new()
		n.add_child(end)
		end.position.y = TOP
		end.rotation.y = turn
		_ws._turned([[0.0165, 0.034], [0.0165, 0.066]], Vector3.ZERO, dark, end, 16)
		_star(0.066, 0.0225, 0.011, dark, end)
		_ws._turned([[0.0110, 0.0772], [0.0, 0.0772]], Vector3.ZERO, _ws._mat(Color("6c6a62"), 0.6), end, 12)
		_ws._turned([[0.0035, 0.0772], [0.0035, 0.0800], [0.0, 0.0800]], Vector3.ZERO, brass, end, 8)
	# The mixing valve. The cold comes from behind.
	_ws._rod(Vector3(0.015, TOP, -0.004), Vector3(MIX, TOP, -0.004), 0.0135, brass, n)
	_ws._turned([[0.0, -0.046], [0.0170, -0.046], [0.0185, -0.044], [0.0185, 0.024], [0.0175, 0.026], [0.0, 0.026]], Vector3(MIX, TOP, 0), brass, n, 20)
	_nut(Vector3(MIX, TOP, -0.046), Vector3.FORWARD, PIPE, 0.018, brass, n)
	var mixer := Node3D.new()
	n.add_child(mixer)
	mixer.position = Vector3(MIX, TOP, 0)
	_star(0.027, 0.0215, 0.012, blue, mixer)
	_ws._turned([[0.0165, 0.038], [0.0140, 0.066], [0.0125, 0.068], [0.0, 0.068]], Vector3.ZERO, blue, mixer, 18)


## The rim of a knob, with eight teeth to grip, from `z` and `deep` towards you.
func _star(z: float, r: float, deep: float, m: Material, parent: Node3D) -> void:
	_ws._mesh(Shapes.lobed([[r - 0.001, z], [r, z + 0.001], [r, z + deep - 0.001], [r - 0.001, z + deep]], 8, 0.24, 32), m, Vector3.ZERO, parent).rotation.x = PI * 0.5


## Hot water goes to the wall and up on the left. Cold comes down on the right, through a tap. What the
## safety valve lets out ends over a pan on the floor.
func _build_pipes(wall: Node3D, prints: Material) -> void:
	var copper := _ws._mat(Color("a8653f"), 0.3)
	var brass := _ws._mat(Color("a98a4a"), 0.3)
	var steel := _ws._mat(Color("b4b8ba"), 0.3)
	var plastic := _ws._mat(Color("c4c2b4"), 0.5)
	const X := 0.105     # of the two upright pipes, from the middle
	const TAP := 1.760
	const CLEAR := 0.030 # from the wall to the middle of a pipe
	_pipe([Vector3(0, HOT, OFF - 0.040), Vector3(0, HOT, CLEAR), Vector3(-X, HOT, CLEAR), Vector3(-X, Quarters.LOW, CLEAR)], 0.035, PIPE, copper, wall)
	_pipe([Vector3(MIX, TOP, OFF - 0.056), Vector3(MIX, TOP, 0.100), Vector3(X, TOP, CLEAR), Vector3(X, Quarters.LOW, CLEAR)], 0.040, PIPE, copper, wall)
	for x: float in [-X, X]:
		for y in [1.560, 2.050]:
			_clip(Vector3(x, y, CLEAR), PIPE, plastic, wall)
		_ws._mesh(Shapes.turned([[0.009, -0.006], [0.020, -0.005], [0.023, -0.002], [0.023, 0.0]], 18), plastic, Vector3(x, Quarters.LOW, CLEAR), wall)

	const SIDE := -0.365
	_pipe([Vector3(-0.036, TOP, OFF), Vector3(SIDE, TOP, OFF), Vector3(SIDE, TOP, CLEAR), Vector3(SIDE, 0.200, CLEAR), Vector3(SIDE, 0.150, 0.105), Vector3(SIDE, 0.105, 0.105)], 0.040, PIPE, copper, wall)
	for y in [1.200, 0.790, 0.380]:
		_clip(Vector3(SIDE, y, CLEAR), PIPE, plastic, wall)
	_ws._mesh(Shapes.turned([[0.0, 0.001], [0.070, 0.001], [0.074, 0.003], [0.088, 0.036], [0.0915, 0.038], [0.0915, 0.041], [0.088, 0.041], [0.085, 0.038], [0.0730, 0.008], [0.070, 0.006], [0.0, 0.006]], 28), steel, Vector3(SIDE, 0, 0.105), wall)
	_ws._mesh(Shapes.lathe([[0.0755, 0.013], [0.0, 0.013]], 28), _ws._mat(Color("59625f"), 0.3), Vector3(SIDE, 0, 0.105), wall)

	# The tap that shuts it all off. Its lever is in line with the pipe, so it is open.
	var tap := Vector3(X, TAP, CLEAR)
	_valve_body(tap, 0.0170, 0.024, PIPE, brass, wall)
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
	_ws._mesh(Shapes.tube([Vector3(0, -0.004, 0.0015), Vector3(0.008, 0.024, 0.0), Vector3(0.030, 0.048, -0.004), Vector3(0.046, 0.050, -0.007), Vector3(0.062, 0.050, -0.018), Vector3(0.050, 0.049, -0.029), Vector3(0.040, 0.049, -0.020), Vector3(0.036, 0.049, -0.009)], 0.0012, 4, 4), plastic, Vector3.ZERO, tag)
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
	var from := GLAND.rotated(Vector3.UP, FRONT) + Vector3(0, 0, off)
	_ws._mesh(Shapes.tube([from, from + Vector3(-0.005, -0.030, 0.011), from + Vector3(-0.014, -0.075, 0.030), Vector3(from.x - 0.050, 0.012, from.z + 0.050), Vector3(from.x - 0.135, 0.0055, from.z + 0.015), Vector3(-0.440, 0.0055, off + 0.02),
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
	var parts := {"badge": _draw_badge, "plate": _draw_plate, "tag": _draw_tag, "note": _draw_note, "number": _draw_number}
	for what: String in parts:
		var r: Rect2 = PARTS[what]
		c.draw_set_transform(r.position)
		parts[what].call(c, r.size, ws)
	c.draw_set_transform(Vector2.ZERO)


## The label of the maker, on the front: a red band over a blue one.
static func _draw_badge(c: Control, d: Vector2, ws: Workshop) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, d), PRINT_PALE)
	const LEFT := 226.0
	for x: Vector2 in [Vector2(10, LEFT - 10), Vector2(LEFT, d.x - 10)]:
		c.draw_rect(Rect2(x.x, 10, x.y - x.x, 62), PRINT_RED)
		c.draw_rect(Rect2(x.x, 142, x.y - x.x, 58), PRINT_BLUE)
	# A drop with a flame in it.
	var mid := Vector2(113, 105)
	var oval := PackedVector2Array()
	for i in 48:
		oval.append(mid + Vector2.from_angle(i * TAU / 48.0) * Vector2(94, 80))
	c.draw_colored_polygon(oval, PRINT_PALE)
	var drop := PackedVector2Array([mid + Vector2(0, -70)])
	for i in 17:
		var a := lerpf(-0.42, PI + 0.42, i / 16.0)
		drop.append(mid + Vector2(0, 22) + Vector2(cos(a), sin(a)) * 44.0)
	c.draw_colored_polygon(drop, PRINT_BLUE)
	var flame := PackedVector2Array()
	for p: Vector2 in [Vector2(3, -24), Vector2(17, 4), Vector2(23, 24), Vector2(14, 41), Vector2(0, 47), Vector2(-16, 41), Vector2(-21, 24), Vector2(-14, 7), Vector2(-6, 12)]:
		flame.append(mid + p)
	c.draw_colored_polygon(flame, PRINT_PALE)
	ws._write(c, "stainless", Vector2(LEFT + 16, 55), 42, PRINT_PALE)
	ws._write(c, "TORVANG", Vector2(LEFT + 14, 133), 74, PRINT_RED)
	ws._centred(c, "WATER HEATER  200 L", 183, d.x - LEFT - 20, 36, PRINT_PALE, LEFT + 5)


## The plate on the lid: a drawing of the tank with letters, what they stand for, and what it can take.
static func _draw_plate(c: Control, d: Vector2, ws: Workshop) -> void:
	var ink := Workshop.PRINT
	c.draw_rect(Rect2(Vector2.ZERO, d), PRINT_PALE)
	c.draw_rect(Rect2(9, 9, d.x - 18, d.y - 18), PRINT_BLUE)
	ws._centred(c, "TORVANG VARMEVERK", 44, d.x, 27, PRINT_PALE)
	for field: Rect2 in [Rect2(20, 60, 184, 204), Rect2(374, 60, 166, 204), Rect2(20, 276, 520, 54)]:
		c.draw_rect(field, PRINT_PALE)
	var names := [["B", "mixing valve"], ["K", "heating element"], ["L", "outlet"], ["S", "safety valve"], ["T", "thermostat"], ["U", "reset"], ["V", "leak hole"]]
	for i in names.size():
		ws._write(c, names[i][0], Vector2(30, 88 + i * 27), 17, ink)
		ws._write(c, names[i][1], Vector2(54, 88 + i * 27), 16, ink)
	var limits := [["WORKING PRESSURE", "10 BAR"], ["TEST PRESSURE", "20 BAR"], ["MAX. TEMPERATURE", "99 °C"]]
	for i in limits.size():
		ws._write(c, limits[i][0], Vector2(384, 86 + i * 62), 14, ink)
		ws._write(c, limits[i][1], Vector2(384, 110 + i * 62), 21, ink)
	ws._centred(c, "T 200 S    198 L    2KW/230V    1984", 311, 520, 23, ink, 20)

	# The tank, with its hatch open.
	c.draw_rect(Rect2(244, 92, 90, 152), PRINT_PALE, false, 3.0)
	c.draw_rect(Rect2(272, 74, 34, 11), PRINT_PALE)
	c.draw_line(Vector2(289, 84), Vector2(289, 92), PRINT_PALE, 5.0)
	c.draw_rect(Rect2(270, 112, 38, 78), PRINT_PALE, false, 2.0)
	c.draw_rect(Rect2(278, 206, 22, 8), PRINT_PALE)
	for x in [254, 312]:
		c.draw_rect(Rect2(x, 246, 12, 6), PRINT_PALE)
	var marks := {"U": [Vector2(224, 112), Vector2(289, 124)], "T": [Vector2(224, 148), Vector2(289, 146)], "S": [Vector2(224, 184), Vector2(280, 210)], "L": [Vector2(224, 220), Vector2(289, 216)],
		"B": [Vector2(354, 94), Vector2(300, 80)], "K": [Vector2(354, 160), Vector2(289, 174)], "V": [Vector2(354, 220), Vector2(289, 233)]}
	for letter: String in marks:
		var at: Vector2 = marks[letter][0]
		c.draw_line(at, marks[letter][1], PRINT_PALE, 2.0, true)
		c.draw_circle(marks[letter][1], 4.0, PRINT_PALE, true, -1.0, true)
		c.draw_circle(at, 13.0, PRINT_PALE, true, -1.0, true)
		ws._centred(c, letter, at.y + 6, 26, 17, ink, at.x - 13)


## Its number, stamped into a strip of metal.
static func _draw_number(c: Control, d: Vector2, ws: Workshop) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, d), Color("5d605f"))
	ws._centred(c, "431507", 27, d.x, 25, PRINT_PALE)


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
