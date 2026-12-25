class_name FrontDoor
extends RefCounted
## The way out. It is heavier than the doors indoors, and closes against rubber. It opens outwards, so its
## hinges are on the other side.
##
## The origin is on the floor in the middle of the doorway, and +Z leads in.

const LEAF := Rect2(-0.418, 0.026, 0.836, 1.992)  ## The door in its frame, seen from inside. Its middle is that of the doorway.
const HINGE := Vector3(-0.418, 0, -0.022)  ## What it turns around, from the middle of the doorway.
const FACE := 0.040      ## How far its surface is from the middle of the wall.
const PANE := Rect2(-0.13, 1.17, 0.26, 0.64)
const BOARDS := Rect2(-0.30, 0.33, 0.60, 0.57)
const BAR_Y := 1.04
const ARM := 0.230       ## Of the closer: how long it is,
const ARM_Y := 2.004     ## between the top of the rail and the head of the frame.
const SPINDLE := Vector3(-0.268, ARM_Y, 0.107)  ## what it turns around,
const RAIL := FACE + 0.012  ## and how far out the rail on the door is.
const PLATE := Vector2i(140, 40)  ## The sheet for the name on the closer, at 2000 pixels per metre.

var _arm: Node3D   ## Of the closer,
var _shoe: Node3D  ## and what slides along the door at the end of it.
var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


## The frame goes on `n`, and the door on `hung`, which is at HINGE and turns; see move_closer().
func build(n: Node3D, hung: Node3D) -> void:
	var gap := FloorPlan.DOORWAY
	var rubber := _ws._mat(Color("17191a"))
	_ws._box(Vector3(gap.x, 0.05, FloorPlan.WALL), Vector3(0, -0.025, 0), _ws._mat(Color("4d4a42"), 0.6), n, 0.0)
	# The frame, with a step in it for the seal. It goes on below the floor, so that only three sides show.
	const UNDER := 0.1
	var inside := Vector2(gap.x - 0.048, gap.y - 0.024 + UNDER)
	var middle := Vector3(0, inside.y * 0.5 - UNDER, 0)
	_ws._frame(inside, middle, PackedVector2Array([Vector2(-0.01, 0.0), Vector2(0.045, 0.0), Vector2(0.047, 0.002), Vector2(0.047, 0.009),
		Vector2(0.056, 0.0105), Vector2(0.058, 0.0125), Vector2(0.058, 0.025)]), _ws._mat(Quarters.TRIM, 0.6), n)
	_ws._frame(inside, middle, PackedVector2Array([Vector2(0.0, -0.005), Vector2(0.037, -0.005), Vector2(0.041, -0.0035), Vector2(0.042, -0.0015), Vector2(0.041, 0.0)]), rubber, n)
	# The outer half of the doorway.
	for s in [-1.0, 1.0]:
		_ws._box(Vector3(0.026, gap.y, 0.048), Vector3(s * (gap.x * 0.5 - 0.012), gap.y * 0.5, -0.032), _ws._mat(Quarters.TRIM, 0.6), n, 0.0)
	_ws._box(Vector3(gap.x, 0.026, 0.048), Vector3(0, gap.y - 0.012, -0.032), _ws._mat(Quarters.TRIM, 0.6), n, 0.0)
	# The door hangs on the outer corner of its edge. What is on it is built as seen from the doorway.
	var leaf := Node3D.new()
	hung.add_child(leaf)
	leaf.position = -HINGE
	# What you see in the gaps around it.
	_ws._box(Vector3(gap.x - 0.05, gap.y - 0.03, 0.014), Vector3(0, gap.y * 0.5 - 0.006, -0.010), rubber, leaf, 0.0)
	_build_leaf(leaf)
	_build_outer_face(leaf)
	_build_push_bar(leaf, n)
	_build_closer(n, leaf)
	# The threshold: a ramp of aluminium, with grooves to stand on.
	var tread := PackedVector2Array([Vector2(0.112, 0.0), Vector2(0.112, 0.003)])
	for z: float in [0.094, 0.083, 0.072, 0.061]:
		var top := 0.003 + (0.112 - z) * 0.45
		tread.append_array([Vector2(z + 0.0045, minf(top - 0.002, 0.018)), Vector2(z + 0.003, minf(top, 0.018) - 0.0035), Vector2(z - 0.001, minf(top, 0.018) - 0.0035), Vector2(z - 0.002, minf(top + 0.001, 0.018))])
	tread.append_array([Vector2(0.050, 0.018), Vector2(-0.050, 0.018), Vector2(-0.050, 0.0)])
	_ws._mesh(Shapes.moulding(tread, gap.x - 0.002), _ws._mat(Color("b4b8ba"), 0.25), Vector3.ZERO, n)


## The door itself: a frame around boards at the bottom and a narrow pane at the top.
func _build_leaf(n: Node3D) -> void:
	var paint := _ws._mat(Color("59686b"), 0.5)
	var dark := _ws._mat(Color("17191a"))
	var mid := LEAF.get_center()
	const EDGE := 0.020
	var inner := LEAF.grow(-EDGE)
	_ws._box(Vector3(LEAF.size.x - 0.002, LEAF.size.y - 0.002, 0.044), Vector3(mid.x, mid.y, 0.0), paint, n, 0.0)
	# A rounded edge all around.
	_ws._frame(inner.size, Vector3(mid.x, mid.y, 0), PackedVector2Array([Vector2(FACE, 0.0), Vector2(FACE, EDGE - 0.005), Vector2(FACE - 0.0015, EDGE - 0.0018),
		Vector2(FACE - 0.005, EDGE), Vector2(0.0, EDGE)]), paint, n)
	# The surface, which leaves out the boards and the pane.
	var side := BOARDS.position.x
	for r: Rect2 in [Rect2(inner.position, Vector2(side - inner.position.x, inner.size.y)), Rect2(-side, inner.position.y, inner.end.x + side, inner.size.y),
			_between(side, -side, inner.position.y, BOARDS.position.y), _between(side, -side, BOARDS.end.y, PANE.position.y), _between(side, -side, PANE.end.y, inner.end.y),
			_between(side, PANE.position.x, PANE.position.y, PANE.end.y), _between(PANE.end.x, -side, PANE.position.y, PANE.end.y)]:
		_ws._quad(r.size, Vector3(r.get_center().x, r.get_center().y, FACE), paint, n)
	var bead := PackedVector2Array([Vector2(0.022, -0.013), Vector2(0.034, -0.012), Vector2(0.041, -0.007), Vector2(0.046, 0.0), Vector2(0.047, 0.006),
		Vector2(0.045, 0.011), Vector2(FACE - 0.001, 0.0125)])

	# Five upright boards with grooves between them.
	var boards := PackedVector2Array()
	var wide := BOARDS.size.x / 5.0
	for i in 5:
		var x := (i - 2.5) * wide
		boards.append_array([Vector2(0.024, x), Vector2(0.030, x + 0.005), Vector2(0.030, x + wide - 0.005)])
	boards.append(Vector2(0.024, wide * 2.5))
	var lower := BOARDS.get_center()
	_ws._mesh(Shapes.moulding(boards, BOARDS.size.y), paint, Vector3(lower.x, lower.y, 0), n).rotation.z = PI * 0.5
	_ws._frame(BOARDS.size, Vector3(lower.x, lower.y, 0), bead, paint, n)

	# The pane: glass with wire in it, and the night behind.
	var upper := PANE.get_center()
	var glass := _ws._mat(Color.WHITE, 0.15)
	var sheet := Shapes.sheet(PANE.size, Rect2(0, 0, 1, 1), _ws._level, 20)
	var sheen := PackedColorArray()
	for v: Vector3 in sheet[Mesh.ARRAY_VERTEX]:
		# A broad streak across it, of what little light there is in here.
		var streak := smoothstep(0.26, 0.0, absf(v.x * 0.9 + v.y - 0.08))
		sheen.append(Color("141d24").lerp(Color("3a4a50"), 0.15 + 0.3 * v.y / PANE.size.y + 0.55 * streak))
	sheet[Mesh.ARRAY_COLOR] = sheen
	_ws._mesh(sheet, glass, Vector3(upper.x, upper.y, 0.0260), n)
	var wire := _ws._mat(Color("465458"), 0.15)
	const MESH := 0.026
	for i in 8:
		_ws._quad(Vector2(0.002, PANE.size.y), Vector3((i - 3.5) * MESH, upper.y, 0.0272), wire, n)
	for i in 23:
		_ws._quad(Vector2(PANE.size.x, 0.002), Vector3(upper.x, upper.y + (i - 11) * MESH, 0.0272), wire, n)
	_ws._frame(PANE.size - Vector2(0.034, 0.034), Vector3(upper.x, upper.y, 0), PackedVector2Array([Vector2(0.026, 0.0), Vector2(0.031, 0.001), Vector2(0.031, 0.006)]), dark, n)
	_ws._frame(PANE.size, Vector3(upper.x, upper.y, 0), bead, paint, n)

	# The kick plate, with a screw in every corner and between.
	_ws._box(Vector3(0.79, 0.19, 0.003), Vector3(0, 0.172, FACE + 0.0012), _ws._mat(Color("b4b8ba"), 0.25), n, 0.001)
	var plate := Shapes.sheet(Vector2(0.786, 0.186), Rect2(0, 0, 1, 1), _ws._level, 16)
	var dull := PackedColorArray()
	for v: Vector3 in plate[Mesh.ARRAY_VERTEX]:
		# Duller where the boots hit it.
		var hit := smoothstep(1.0, 0.0, Vector2((v.x - 0.08) / 0.34, (v.y + 0.03) / 0.09).length())
		dull.append(Color("a5aaac").lerp(Color("7d8385"), 0.75 * hit + 0.2 * (0.5 - v.y / 0.186)))
	plate[Mesh.ARRAY_COLOR] = dull
	_ws._mesh(plate, _ws._mat(Color.WHITE, 0.25), Vector3(0, 0.172, FACE + 0.0037), n)
	for x in [-0.38, -0.127, 0.127, 0.38]:
		for y in [0.090, 0.254]:
			_ws._countersunk(Vector3(x, y, FACE + 0.0038), n)
	# The draught strip: a rail with rubber that reaches down to the threshold.
	_ws._mesh(Shapes.moulding(PackedVector2Array([Vector2(FACE, 0.0), Vector2(FACE + 0.007, 0.0), Vector2(FACE + 0.009, 0.002), Vector2(FACE + 0.009, 0.020),
		Vector2(FACE + 0.005, 0.026), Vector2(FACE, 0.027)]), 0.812), _ws._mat(Color("b4b8ba"), 0.25), Vector3(0, 0.036, 0), n)
	_ws._box(Vector3(0.812, 0.022, 0.004), Vector3(0, 0.027, FACE + 0.0035), dark, n, 0.0)
	for x in [-0.36, -0.12, 0.12, 0.36]:
		_ws._countersunk(Vector3(x, 0.048, FACE + 0.0092), n)


## The side towards the road: the pane, with the light of the entrance in it, a handle and a sign.
func _build_outer_face(n: Node3D) -> void:
	var o := Node3D.new()
	n.add_child(o)
	o.position.z = -0.022
	o.rotation.y = PI
	var dark := _ws._mat(Color("17191a"))
	var paint := _ws._mat(Color("59686b"), 0.5)
	var upper := PANE.get_center()
	var lit := _ws._flat(Color("5d6a55"))
	_ws._quad(PANE.size, Vector3(upper.x, upper.y, 0.002), lit, o)
	for i in 8:
		_ws._quad(Vector2(0.002, PANE.size.y), Vector3((i - 3.5) * 0.026, upper.y, 0.003), dark, o)
	for i in 23:
		_ws._quad(Vector2(PANE.size.x, 0.002), Vector3(upper.x, upper.y + (i - 11) * 0.026, 0.003), dark, o)
	_ws._frame(PANE.size, Vector3(upper.x, upper.y, 0), PackedVector2Array([Vector2(0.002, 0.0), Vector2(0.012, 0.001), Vector2(0.014, 0.006), Vector2(0.012, 0.018), Vector2(0.0, 0.020)]), paint, o)
	_ws._box(Vector3(0.79, 0.19, 0.003), Vector3(0, 0.172, 0.0015), _ws._mat(Color("b4b8ba"), 0.25), o, 0.001)
	# Seen from here, the hinges are on the right.
	_ws._box(Vector3(0.050, 0.24, 0.005), Vector3(-0.352, BAR_Y + 0.02, 0.0025), _ws._mat(Color("b4b8ba"), 0.25), o, 0.002)
	_ws._mesh(Shapes.tube([Vector3(-0.352, BAR_Y - 0.06, 0.004), Vector3(-0.352, BAR_Y - 0.05, 0.045), Vector3(-0.352, BAR_Y + 0.09, 0.045), Vector3(-0.352, BAR_Y + 0.10, 0.004)], 0.009, 5, 8), _ws._mat(Color("b4b8ba"), 0.25), Vector3.ZERO, o)
	for y in [0.25, 1.02, 1.80]:
		_ws._cylinder(0.009, 0.10, Vector3(0.418, y, 0.004), _ws._mat(Color("b4b8ba"), 0.25), o, -1.0, 10)


func _between(left: float, right: float, low: float, high: float) -> Rect2:
	return Rect2(left, low, right - left, high - low)


## A bar across the door, between the case of the latch and one like it on the other side, and the
## lock above it. Push the bar down, and the latch lets go.
func _build_push_bar(n: Node3D, frame: Node3D) -> void:
	var steel := _ws._mat(Color("b4b8ba"), 0.25)
	var grey := _ws._mat(Color("83898a"), 0.5)
	var dark := _ws._mat(Color("17191a"))
	const X := 0.352
	const REACH := 0.078  # from the door to the middle of the bar
	for s in [-1.0, 1.0]:
		var case := Node3D.new()
		n.add_child(case)
		case.position = Vector3(s * X, BAR_Y, FACE)
		_ws._mesh(Shapes.loft([[0.052, 0.150, 0.010, 0.036], [0.057, 0.155, 0.012, 0.033], [0.058, 0.156, 0.012, 0.004], [0.064, 0.162, 0.014, 0.003], [0.064, 0.162, 0.014, 0.0]], true, false), grey, Vector3(0, 0.028, 0), case)
		for y in [-0.034, 0.090]:
			_ws._countersunk(Vector3(0, y, 0.0362), case)
		# The slot that the arm moves in, and the arm.
		_ws._box(Vector3(0.020, 0.074, 0.001), Vector3(0, 0.026, 0.0363), dark, case, 0.0)
		var arm := _ws._mesh(Shapes.loft([[0.015, 0.030, 0.005, 0.066], [0.016, 0.034, 0.006, 0.062], [0.016, 0.026, 0.005, 0.0]], true, false), steel, Vector3(0, 0.032, 0.018), case)
		arm.rotation.x = 0.48
		# The end of the bar: a collar, then a cap.
		var end := _ws._mesh(Shapes.turned([[0.0, 0.036], [0.010, 0.036], [0.0145, 0.033], [0.0165, 0.028], [0.0165, -0.020], [0.0150, -0.022], [0.0125, -0.022]], 18), steel, Vector3(0, 0.0, REACH), case)
		end.rotation.z = -s * PI * 0.5
	var bar := _ws._mesh(Shapes.turned([[0.0125, -X + 0.02], [0.0125, X - 0.02]], 18), _ws._mat(Color("8f2f28"), 0.5), Vector3(0, BAR_Y, FACE + REACH), n)
	bar.rotation.z = PI * 0.5
	# The latch goes into a keeper on the frame.
	_ws._box(Vector3(0.066, 0.022, 0.014), Vector3(X + 0.046, BAR_Y + 0.028, FACE + 0.016), steel, n, 0.002)
	_ws._mesh(Shapes.loft([[0.018, 0.072, 0.003, 0.036], [0.022, 0.076, 0.004, 0.032], [0.022, 0.076, 0.004, 0.0]], true, false), grey, Vector3(0.4375, BAR_Y + 0.028, 0.047), frame)
	for y in [-0.027, 0.027]:
		_ws._countersunk(Vector3(0.4375, BAR_Y + 0.028 + y, 0.0832), frame)

	# The lock: a plate, the cylinder, and a piece to turn.
	var lock := Node3D.new()
	n.add_child(lock)
	lock.position = Vector3(X, 1.225, FACE)
	_ws._mesh(Shapes.loft([[0.046, 0.086, 0.019, 0.007], [0.050, 0.090, 0.021, 0.005], [0.050, 0.090, 0.021, 0.0]], true, false), steel, Vector3.ZERO, lock)
	for y in [-0.033, 0.033]:
		_ws._countersunk(Vector3(0, y, 0.0072), lock)
	_ws._mesh(Shapes.turned([[0.0175, 0.0], [0.0175, 0.010], [0.0155, 0.013], [0.0, 0.013]], 24), steel, Vector3(0, 0, 0.006), lock).rotation.x = PI * 0.5
	var turn := Node3D.new()
	lock.add_child(turn)
	turn.position.z = 0.0185
	_ws._mesh(Shapes.turned([[0.0075, 0.0], [0.0075, 0.010]], 14), steel, Vector3.ZERO, turn).rotation.x = PI * 0.5
	_ws._mesh(Shapes.loft([[0.007, 0.031, 0.0025, 0.024], [0.010, 0.034, 0.0035, 0.022], [0.012, 0.034, 0.0045, 0.012], [0.010, 0.022, 0.004, 0.006]], true, true), steel, Vector3.ZERO, turn)


## The closer: a cylinder of oil with a spring. The door opens away from it, so it can't hold on to the
## frame from the door: the arm would run into the head of the frame. It sits on the casing instead,
## and its arm goes under the head to a shoe that slides in a rail on the door. With the hinges on
## the left, the shoe moves from 37 cm to 8 cm from them as the door opens to a right angle.
func _build_closer(n: Node3D, leaf: Node3D) -> void:
	var grey := _ws._mat(Color("83898a"), 0.5)
	var steel := _ws._mat(Color("b4b8ba"), 0.25)
	var dark := _ws._mat(Color("17191a"))
	var c := Node3D.new()
	n.add_child(c)
	c.position = Vector3(-0.220, 2.086, 0.080)
	_ws._box(Vector3(0.262, 0.056, 0.005), Vector3(0, 0, 0.0025), grey, c, 0.0015)
	# The body, with a cap screwed on at each end.
	_ws._mesh(Shapes.loft([[0.206, 0.040, 0.010, 0.050], [0.212, 0.046, 0.013, 0.047], [0.216, 0.050, 0.014, 0.038], [0.216, 0.050, 0.010, 0.004]], true, false), grey, Vector3.ZERO, c)
	for s in [-1.0, 1.0]:
		_ws._mesh(Shapes.turned([[0.0185, 0.0], [0.0185, 0.010], [0.0165, 0.013], [0.0060, 0.013], [0.0060, 0.010], [0.0, 0.010]], 18), steel, Vector3(s * 0.106, 0, 0.027), c).rotation.z = -s * PI * 0.5
		_ws._countersunk(Vector3(s * 0.123, 0.018, 0.0052), c)
		_ws._countersunk(Vector3(s * 0.123, -0.018, 0.0052), c)
	# The two valves that set how fast it closes, and the maker's plate.
	for x in [0.058, 0.080]:
		_ws._countersunk(Vector3(x, -0.004, 0.0503), c)
	_ws._mesh(Shapes.sheet(Vector2(0.066, 0.016), _ws._portion(Rect2(4, 4, 132, 32), PLATE), _ws._level, 1), _ws._drawn(PLATE, _draw_plate.bind(_ws)), Vector3(-0.045, 0, 0.0508), c)
	# The spindle, which reaches down past the frame, and the arm on the end of it.
	var spindle := SPINDLE
	_ws._mesh(Shapes.turned([[0.0, -0.009], [0.0060, -0.009], [0.0070, -0.007], [0.0070, -0.004], [0.0085, -0.004], [0.0085, 0.036], [0.0140, 0.037], [0.0140, 0.058]], 16), steel, spindle, n)
	var rail := RAIL
	var arm := Node3D.new()
	n.add_child(arm)
	arm.position = spindle
	_arm = arm
	_shoe = Node3D.new()
	leaf.add_child(_shoe)
	_shoe.position = Vector3(0, ARM_Y, rail)
	_ws._moving.append_array([_arm, _shoe])
	_ws._mesh(Shapes.loft([[0.014, 0.007, 0.003, ARM + 0.009], [0.018, 0.008, 0.003, ARM + 0.004], [0.018, 0.008, 0.003, ARM - 0.010], [0.026, 0.009, 0.003, 0.012], [0.024, 0.009, 0.003, -0.014]]), steel, Vector3.ZERO, arm)
	_ws._mesh(Shapes.turned([[0.0050, -0.012], [0.0050, 0.004], [0.0065, 0.004], [0.0060, 0.0065], [0.0, 0.0070]], 12), steel, Vector3.ZERO, _shoe)
	# The rail: a channel with a slot along its top, a cap on each end, and the shoe in it.
	const LEFT := -0.375
	const RIGHT := -0.015
	var middle := (LEFT + RIGHT) * 0.5
	var long := RIGHT - LEFT
	var y := ARM_Y - 0.018
	_ws._box(Vector3(long, 0.018, 0.0085), Vector3(middle, y, FACE + 0.0040), grey, leaf, 0.001)
	_ws._box(Vector3(long, 0.018, 0.0060), Vector3(middle, y, FACE + 0.0190), grey, leaf, 0.001)
	_ws._box(Vector3(long, 0.012, 0.0085), Vector3(middle, y - 0.003, rail), dark, leaf, 0.0)
	_ws._box(Vector3(0.034, 0.005, 0.0070), Vector3(0, y + 0.0045 - ARM_Y, 0), steel, _shoe, 0.001)
	for x: float in [LEFT, RIGHT]:
		_ws._box(Vector3(0.008, 0.020, 0.0235), Vector3(x, y, FACE + 0.0115), dark, leaf, 0.0015)
	move_closer(0.0)


## Puts the arm of the closer where it is with the door that many radians open.
func move_closer(open: float) -> void:
	var from := Basis(Vector3.UP, -open) * (SPINDLE - HINGE)  # as seen from the door
	var out := from.z - (RAIL - HINGE.z)
	var along := sqrt(maxf(ARM * ARM - out * out, 0.0))
	_shoe.position.x = from.x + along + HINGE.x
	_arm.rotation.y = atan2(along, -out) + open


## The maker of the closer. Static, as it is drawn again when the language changes.
static func _draw_plate(c: Control, ws: Workshop) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color("2b3134"))
	ws._centred(c, "CORVAL  C3", 27, 132, 19, Color("b9bcb4"), 4)
