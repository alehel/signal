class_name Entrance
extends RefCounted
## The entrance, which goes round the corner of the hall: the front door, the coat rail and the boots.
##
## Built with the station's own functions, as the other rooms are. What they share is in quarters.gd.

var _q: Quarters
var _st: Station


func _init(quarters: Quarters) -> void:
	_q = quarters
	_st = quarters._st


func build() -> void:
	var r: Rect2 = FloorPlan.ROOMS.entrance
	var wall := _st._grained(Color("aeb09a"), "plaster", 5.0)
	var nook := FloorPlan.NOOK
	for part in [r, nook]:
		_q._slabs(part, _st._grained(Color("6d7168"), "speck", 2.2))
	# Six walls, since it goes round the corner of the hall.
	_q._wall_of(r, 0, Quarters.HEIGHT, wall)
	_q._wall_of(r, 1, Quarters.HEIGHT, wall)
	_q._wall_of(Rect2(r.position, Vector2(nook.position.x - r.position.x, r.size.y)), 2, Quarters.HEIGHT, wall, true, -1)
	_q._wall_of(nook, 1, Quarters.HEIGHT, wall, true, 1)
	_q._wall_of(nook, 2, Quarters.HEIGHT, wall)
	_q._wall_of(r.merge(nook), 3, Quarters.HEIGHT, wall)
	_q._batten("entrance light", Vector2(r.get_center().x, 2.4), 1.24, false, 0.66, 5.5)
	_st._build_switch("entrance light")
	_build_front_door()
	_q._build_bench(Vector3(r.position.x, 0, 3.0), PI * 0.5)
	_build_coat_rail()


## An empty coat rail by the front door, with boots under it on a mat.
func _build_coat_rail() -> void:
	var r: Rect2 = FloorPlan.ROOMS.entrance
	var rail := _st._on_wall(Vector3(r.position.x, 0, 1.0), PI * 0.5)
	_st._box(Vector3(1.0, 0.09, 0.02), Vector3(0, 1.72, 0.01), _q._wood[0], rail, 0.004)
	for i in 5:
		var x := (i - 2) * 0.21
		_st._mesh(Shapes.tube([Vector3(x, 1.73, 0.015), Vector3(x, 1.725, 0.06), Vector3(x, 1.75, 0.085)], 0.006, 4, 7), _q._steel, Vector3.ZERO, rail)
	_st._box(Vector3(0.95, 0.012, 0.32), Vector3(0, 0.006, 0.19), _st._mat(Color("2b2c2b")), rail, 0.004)
	for pair: Array in [[-0.30, Color("38432f")], [0.18, Color("4a3524")]]:
		for s in [-0.055, 0.055]:
			var leather := _st._mat(pair[1], 0.5)
			_st._mesh(Shapes.lathe([[0.044, 0.0], [0.046, 0.02], [0.042, 0.10], [0.050, 0.27], [0.044, 0.272], [0.036, 0.12], [0.0, 0.10]], 18), leather, Vector3(pair[0] + s, 0.012, 0.13), rail)
			_st._mesh(Shapes.loft([[0.062, 0.034, 0.016, 0.10, -0.020], [0.088, 0.062, 0.030, 0.06, -0.006], [0.092, 0.080, 0.036, 0.0, 0.003], [0.086, 0.080, 0.036, -0.06, 0.003]], true, true, true),
				leather, Vector3(pair[0] + s, 0.050, 0.20), rail)


# --- the front door ---

const LEAF := Rect2(-0.418, 0.026, 0.836, 1.992)  ## The door in its frame, seen from inside. Its middle is that of the doorway.
const FACE := 0.040      ## How far its surface is from the middle of the wall.
const PANE := Rect2(-0.13, 1.17, 0.26, 0.64)
const BOARDS := Rect2(-0.30, 0.33, 0.60, 0.57)
const BAR_Y := 1.04
const PRINTS := Vector2i(640, 344)  ## The sheet for what hangs beside it, at 1600 pixels per metre.
const NOTICE := Rect2(4, 4, 384, 176)
const LIST := Rect2(396, 4, 240, 336)


## The way out. It is shut. It is heavier than the doors indoors, and closes against rubber.
func _build_front_door() -> void:
	var gap := FloorPlan.DOORWAY
	var d := FloorPlan.FRONT_DOOR
	var n := _st._on_wall(Vector3(d.x, 0, d.z), 0.0)
	var rubber := _st._mat(Color("17191a"))
	_st._box(Vector3(gap.x, 0.05, FloorPlan.WALL), Vector3(0, -0.025, 0), _st._mat(Color("4d4a42"), 0.6), n, 0.0)
	# What you see in the gaps around the door.
	_st._box(Vector3(gap.x, gap.y, 0.02), Vector3(0, gap.y * 0.5, -0.02), rubber, n, 0.0)
	# The frame, with a step in it for the seal. It goes on below the floor, so that only three sides show.
	const UNDER := 0.1
	var inside := Vector2(gap.x - 0.048, gap.y - 0.024 + UNDER)
	var middle := Vector3(0, inside.y * 0.5 - UNDER, 0)
	_st._frame(inside, middle, PackedVector2Array([Vector2(-0.01, 0.0), Vector2(0.045, 0.0), Vector2(0.047, 0.002), Vector2(0.047, 0.009),
		Vector2(0.056, 0.0105), Vector2(0.058, 0.0125), Vector2(0.058, 0.025)]), _q._trim, n)
	_st._frame(inside, middle, PackedVector2Array([Vector2(0.0, -0.005), Vector2(0.037, -0.005), Vector2(0.041, -0.0035), Vector2(0.042, -0.0015), Vector2(0.041, 0.0)]), rubber, n)
	_build_leaf(n)
	_build_push_bar(n)
	_build_closer(n)
	for y in [0.36, 1.46, 1.80]:
		_build_hinge(Vector3(-0.424, y, 0.062), n)
	# The threshold: a ramp of aluminium, with grooves to stand on.
	var tread := PackedVector2Array([Vector2(0.112, 0.0), Vector2(0.112, 0.003)])
	for z: float in [0.094, 0.083, 0.072, 0.061]:
		var top := 0.003 + (0.112 - z) * 0.45
		tread.append_array([Vector2(z + 0.0045, minf(top - 0.002, 0.018)), Vector2(z + 0.003, minf(top, 0.018) - 0.0035), Vector2(z - 0.001, minf(top, 0.018) - 0.0035), Vector2(z - 0.002, minf(top + 0.001, 0.018))])
	tread.append_array([Vector2(0.050, 0.018), Vector2(-0.050, 0.018), Vector2(-0.050, 0.0)])
	_st._mesh(Shapes.moulding(tread, gap.x - 0.002), _q._steel, Vector3.ZERO, n)
	_st._exit_sign(_st._on_wall(Vector3(d.x, 0, FloorPlan.ROOMS.entrance.position.y), 0.0))
	_build_notices(_st._on_wall(Vector3(d.x + 0.675, 0, FloorPlan.ROOMS.entrance.position.y), 0.0))
	_build_door_mat(_st._on_wall(Vector3(d.x, 0, d.z + 0.45), 0.0))


## The door itself: a frame around boards at the bottom and a narrow pane at the top.
func _build_leaf(n: Node3D) -> void:
	var paint := _st._mat(Color("59686b"), 0.5)
	var dark := _st._mat(Color("17191a"))
	var mid := LEAF.get_center()
	const EDGE := 0.020
	var inner := LEAF.grow(-EDGE)
	_st._box(Vector3(LEAF.size.x - 0.002, LEAF.size.y - 0.002, 0.044), Vector3(mid.x, mid.y, 0.0), paint, n, 0.0)
	# A rounded edge all around.
	_st._frame(inner.size, Vector3(mid.x, mid.y, 0), PackedVector2Array([Vector2(FACE, 0.0), Vector2(FACE, EDGE - 0.005), Vector2(FACE - 0.0015, EDGE - 0.0018),
		Vector2(FACE - 0.005, EDGE), Vector2(0.0, EDGE)]), paint, n)
	# The surface, which leaves out the boards and the pane.
	var side := BOARDS.position.x
	for r: Rect2 in [Rect2(inner.position, Vector2(side - inner.position.x, inner.size.y)), Rect2(-side, inner.position.y, inner.end.x + side, inner.size.y),
			_between(side, -side, inner.position.y, BOARDS.position.y), _between(side, -side, BOARDS.end.y, PANE.position.y), _between(side, -side, PANE.end.y, inner.end.y),
			_between(side, PANE.position.x, PANE.position.y, PANE.end.y), _between(PANE.end.x, -side, PANE.position.y, PANE.end.y)]:
		_st._quad(r.size, Vector3(r.get_center().x, r.get_center().y, FACE), paint, n)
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
	_st._mesh(Shapes.moulding(boards, BOARDS.size.y), paint, Vector3(lower.x, lower.y, 0), n).rotation.z = PI * 0.5
	_st._frame(BOARDS.size, Vector3(lower.x, lower.y, 0), bead, paint, n)

	# The pane: glass with wire in it, and the night behind.
	var upper := PANE.get_center()
	var glass := _st._mat(Color.WHITE, 0.15)
	var sheet := Shapes.sheet(PANE.size, Rect2(0, 0, 1, 1), _st._level, 20)
	var sheen := PackedColorArray()
	for v: Vector3 in sheet[Mesh.ARRAY_VERTEX]:
		# A broad streak across it, of what little light there is in here.
		var streak := smoothstep(0.26, 0.0, absf(v.x * 0.9 + v.y - 0.08))
		sheen.append(Color("141d24").lerp(Color("3a4a50"), 0.15 + 0.3 * v.y / PANE.size.y + 0.55 * streak))
	sheet[Mesh.ARRAY_COLOR] = sheen
	_st._mesh(sheet, glass, Vector3(upper.x, upper.y, 0.0260), n)
	var wire := _st._mat(Color("465458"), 0.15)
	const MESH := 0.026
	for i in 8:
		_st._quad(Vector2(0.002, PANE.size.y), Vector3((i - 3.5) * MESH, upper.y, 0.0272), wire, n)
	for i in 23:
		_st._quad(Vector2(PANE.size.x, 0.002), Vector3(upper.x, upper.y + (i - 11) * MESH, 0.0272), wire, n)
	_st._frame(PANE.size - Vector2(0.034, 0.034), Vector3(upper.x, upper.y, 0), PackedVector2Array([Vector2(0.026, 0.0), Vector2(0.031, 0.001), Vector2(0.031, 0.006)]), dark, n)
	_st._frame(PANE.size, Vector3(upper.x, upper.y, 0), bead, paint, n)

	# The kick plate, with a screw in every corner and between.
	_st._box(Vector3(0.79, 0.19, 0.003), Vector3(0, 0.172, FACE + 0.0012), _q._steel, n, 0.001)
	var plate := Shapes.sheet(Vector2(0.786, 0.186), Rect2(0, 0, 1, 1), _st._level, 16)
	var dull := PackedColorArray()
	for v: Vector3 in plate[Mesh.ARRAY_VERTEX]:
		# Duller where the boots hit it.
		var hit := smoothstep(1.0, 0.0, Vector2((v.x - 0.08) / 0.34, (v.y + 0.03) / 0.09).length())
		dull.append(Color("a5aaac").lerp(Color("7d8385"), 0.75 * hit + 0.2 * (0.5 - v.y / 0.186)))
	plate[Mesh.ARRAY_COLOR] = dull
	_st._mesh(plate, _st._mat(Color.WHITE, 0.25), Vector3(0, 0.172, FACE + 0.0037), n)
	for x in [-0.38, -0.127, 0.127, 0.38]:
		for y in [0.090, 0.254]:
			_countersunk(Vector3(x, y, FACE + 0.0038), n)
	# The draught strip: a rail with rubber that reaches down to the threshold.
	_st._mesh(Shapes.moulding(PackedVector2Array([Vector2(FACE, 0.0), Vector2(FACE + 0.007, 0.0), Vector2(FACE + 0.009, 0.002), Vector2(FACE + 0.009, 0.020),
		Vector2(FACE + 0.005, 0.026), Vector2(FACE, 0.027)]), 0.812), _q._steel, Vector3(0, 0.036, 0), n)
	_st._box(Vector3(0.812, 0.022, 0.004), Vector3(0, 0.027, FACE + 0.0035), dark, n, 0.0)
	for x in [-0.36, -0.12, 0.12, 0.36]:
		_countersunk(Vector3(x, 0.048, FACE + 0.0092), n)


func _between(left: float, right: float, low: float, high: float) -> Rect2:
	return Rect2(left, low, right - left, high - low)


## The head of a screw that is sunk into what it holds, facing +Z.
func _countersunk(at: Vector3, parent: Node3D) -> void:
	var s := Node3D.new()
	parent.add_child(s)
	s.position = at
	_st._mesh(Shapes.lathe([[0.0052, 0.0], [0.0044, 0.0012], [0.0, 0.0014]], 10), _st._mat(Color("8d9294"), 0.25), Vector3.ZERO, s).rotation.x = PI * 0.5
	_st._box(Vector3(0.0070, 0.0016, 0.0006), Vector3(0, 0, 0.0015), _st._mat(Color("2a2d2f"), 0.25), s, 0.0).rotation.z = fmod(at.x * 37.0 + at.y * 53.0, PI)


## A bar across the door, between the case of the latch and one like it at the hinges, and the
## lock above it. Push the bar down, and the latch lets go.
func _build_push_bar(n: Node3D) -> void:
	var steel := _q._steel
	var grey := _st._mat(Color("83898a"), 0.5)
	var dark := _st._mat(Color("17191a"))
	const X := 0.352
	const REACH := 0.078  # from the door to the middle of the bar
	for s in [-1.0, 1.0]:
		var case := Node3D.new()
		n.add_child(case)
		case.position = Vector3(s * X, BAR_Y, FACE)
		_st._mesh(Shapes.loft([[0.052, 0.150, 0.010, 0.036], [0.057, 0.155, 0.012, 0.033], [0.058, 0.156, 0.012, 0.004], [0.064, 0.162, 0.014, 0.003], [0.064, 0.162, 0.014, 0.0]], true, false), grey, Vector3(0, 0.028, 0), case)
		for y in [-0.034, 0.090]:
			_countersunk(Vector3(0, y, 0.0362), case)
		# The slot that the arm moves in, and the arm.
		_st._box(Vector3(0.020, 0.074, 0.001), Vector3(0, 0.026, 0.0363), dark, case, 0.0)
		var arm := _st._mesh(Shapes.loft([[0.015, 0.030, 0.005, 0.066], [0.016, 0.034, 0.006, 0.062], [0.016, 0.026, 0.005, 0.0]], true, false), steel, Vector3(0, 0.032, 0.018), case)
		arm.rotation.x = 0.48
		# The end of the bar: a collar, then a cap.
		var end := _st._mesh(Shapes.turned([[0.0, 0.036], [0.010, 0.036], [0.0145, 0.033], [0.0165, 0.028], [0.0165, -0.020], [0.0150, -0.022], [0.0125, -0.022]], 18), steel, Vector3(0, 0.0, REACH), case)
		end.rotation.z = -s * PI * 0.5
	var bar := _st._mesh(Shapes.turned([[0.0125, -X + 0.02], [0.0125, X - 0.02]], 18), _st._mat(Color("8f2f28"), 0.5), Vector3(0, BAR_Y, FACE + REACH), n)
	bar.rotation.z = PI * 0.5
	# The latch goes into a keeper on the frame.
	_st._box(Vector3(0.066, 0.022, 0.014), Vector3(X + 0.046, BAR_Y + 0.028, FACE + 0.016), steel, n, 0.002)
	_st._mesh(Shapes.loft([[0.018, 0.072, 0.003, 0.036], [0.022, 0.076, 0.004, 0.032], [0.022, 0.076, 0.004, 0.0]], true, false), grey, Vector3(0.4375, BAR_Y + 0.028, 0.047), n)
	for y in [-0.027, 0.027]:
		_countersunk(Vector3(0.4375, BAR_Y + 0.028 + y, 0.0832), n)

	# The lock: a plate, the cylinder, and a piece to turn.
	var lock := Node3D.new()
	n.add_child(lock)
	lock.position = Vector3(X, 1.225, FACE)
	_st._mesh(Shapes.loft([[0.046, 0.086, 0.019, 0.007], [0.050, 0.090, 0.021, 0.005], [0.050, 0.090, 0.021, 0.0]], true, false), steel, Vector3.ZERO, lock)
	for y in [-0.033, 0.033]:
		_countersunk(Vector3(0, y, 0.0072), lock)
	_st._mesh(Shapes.turned([[0.0175, 0.0], [0.0175, 0.010], [0.0155, 0.013], [0.0, 0.013]], 24), steel, Vector3(0, 0, 0.006), lock).rotation.x = PI * 0.5
	var turn := Node3D.new()
	lock.add_child(turn)
	turn.position.z = 0.0185
	_st._mesh(Shapes.turned([[0.0075, 0.0], [0.0075, 0.010]], 14), steel, Vector3.ZERO, turn).rotation.x = PI * 0.5
	_st._mesh(Shapes.loft([[0.007, 0.031, 0.0025, 0.024], [0.010, 0.034, 0.0035, 0.022], [0.012, 0.034, 0.0045, 0.012], [0.010, 0.022, 0.004, 0.006]], true, true), steel, Vector3.ZERO, turn)


## A hinge of three knuckles on a pin, with its plate on the door.
func _build_hinge(at: Vector3, n: Node3D) -> void:
	var h := Node3D.new()
	n.add_child(h)
	h.position = at
	const R := 0.0100
	var pin := []
	for q: Array in [[0.0, -0.077], [0.0050, -0.076], [0.0080, -0.072], [0.0080, -0.068], [R, -0.067], [R, -0.024], [0.0070, -0.0235], [0.0070, -0.0215], [R, -0.021],
			[R, 0.021], [0.0070, 0.0215], [0.0070, 0.0235], [R, 0.024], [R, 0.067], [0.0080, 0.068], [0.0080, 0.072], [0.0050, 0.076], [0.0, 0.077]]:
		pin.append(q)
	_st._mesh(Shapes.turned(pin, 16), _q._steel, Vector3.ZERO, h)
	# The plate comes off the knuckles in the middle, and lies on the door.
	var lies := FACE - at.z
	_st._box(Vector3(0.010, 0.040, 0.020), Vector3(0.007, 0, lies * 0.5), _q._steel, h, 0.001)
	_st._mesh(Shapes.loft([[0.050, 0.130, 0.006, 0.0035], [0.052, 0.132, 0.007, 0.0025], [0.052, 0.132, 0.007, 0.0]], true, false), _q._steel, Vector3(0.036, 0, lies), h)
	for hole: Vector2 in [Vector2(0.028, 0.050), Vector2(0.046, 0.026), Vector2(0.046, -0.026), Vector2(0.028, -0.050)]:
		_countersunk(Vector3(hole.x, hole.y, lies + 0.0037), h)


## The closer: a cylinder of oil with a spring, whose arm holds on to the frame.
func _build_closer(n: Node3D) -> void:
	var grey := _st._mat(Color("83898a"), 0.5)
	var steel := _q._steel
	var dark := _st._mat(Color("17191a"))
	var c := Node3D.new()
	n.add_child(c)
	c.position = Vector3(-0.215, 1.930, FACE)
	_st._box(Vector3(0.262, 0.056, 0.005), Vector3(0, 0, 0.0025), grey, c, 0.0015)
	# The body, with a cap screwed on at each end.
	_st._mesh(Shapes.loft([[0.206, 0.040, 0.010, 0.050], [0.212, 0.046, 0.013, 0.047], [0.216, 0.050, 0.014, 0.038], [0.216, 0.050, 0.010, 0.004]], true, false), grey, Vector3.ZERO, c)
	for s in [-1.0, 1.0]:
		_st._mesh(Shapes.turned([[0.0185, 0.0], [0.0185, 0.010], [0.0165, 0.013], [0.0060, 0.013], [0.0060, 0.010], [0.0, 0.010]], 18), steel, Vector3(s * 0.106, 0, 0.027), c).rotation.z = -s * PI * 0.5
		_countersunk(Vector3(s * 0.123, 0.018, 0.0052), c)
		_countersunk(Vector3(s * 0.123, -0.018, 0.0052), c)
	# The two valves that set how fast it closes, and the maker's plate.
	for x in [0.058, 0.080]:
		_countersunk(Vector3(x, -0.004, 0.0503), c)
	_st._mesh(Shapes.sheet(Vector2(0.066, 0.016), _st._portion(Rect2(4, 200, 132, 32), PRINTS), _st._level, 1), _prints(), Vector3(-0.045, 0, 0.0508), c)
	# The spindle, and the two halves of the arm with a joint between them.
	var spindle := Vector3(0.0, 0.0, 0.027)
	_st._mesh(Shapes.turned([[0.0140, 0.024], [0.0140, 0.032], [0.0090, 0.033], [0.0090, 0.046], [0.0, 0.046]], 16), steel, spindle, c)
	var up := 0.039
	var elbow := Vector3(0.150, up, 0.195)
	var out := Vector3(elbow.x - spindle.x, 0, elbow.z - spindle.z)
	var half := Node3D.new()
	c.add_child(half)
	half.position = spindle + Vector3(0, up, 0)
	half.rotation.y = atan2(out.x, out.z)
	_st._mesh(Shapes.loft([[0.018, 0.007, 0.003, out.length() + 0.010], [0.020, 0.008, 0.003, out.length()], [0.026, 0.009, 0.003, 0.012], [0.024, 0.009, 0.003, -0.014]]), steel, Vector3.ZERO, half)
	var shoe := Vector3(0.275, 0.158, 0.062)
	_st._mesh(Shapes.turned([[0.0, -0.007], [0.0075, -0.007], [0.0075, 0.018], [0.0055, 0.020], [0.0, 0.020]], 12), steel, elbow, c)
	var from := elbow + Vector3(0, 0.012, 0)
	_st._rod(from, shoe, 0.0055, steel, c)
	_st._rod(from.lerp(shoe, 0.04), from.lerp(shoe, 0.46), 0.0085, steel, c)
	_st._rod(from.lerp(shoe, 0.46), from.lerp(shoe, 0.50), 0.0100, dark, c)
	# The shoe is screwed to the casing over the door.
	_st._box(Vector3(0.074, 0.034, 0.005), Vector3(shoe.x, shoe.y, 0.0425), steel, c, 0.0015)
	for y in [-0.0105, 0.0105]:
		_st._box(Vector3(0.022, 0.004, 0.026), Vector3(shoe.x, shoe.y + y, 0.055), steel, c, 0.001)
	_st._mesh(Shapes.turned([[0.0, -0.016], [0.0060, -0.016], [0.0060, 0.016], [0.0, 0.016]], 10), steel, shoe, c)
	for s in [-1.0, 1.0]:
		_countersunk(Vector3(shoe.x + s * 0.026, shoe.y, 0.0452), c)


## A sign, and a list for whoever goes home last.
func _build_notices(n: Node3D) -> void:
	_st._mesh(Shapes.loft([[0.240, 0.110, 0.007, 0.004], [0.243, 0.113, 0.008, 0.003], [0.243, 0.113, 0.008, 0.0]], true, false), _st._mat(Station.SIGN_WHITE, 0.5), Vector3(0, 1.62, 0), n)
	_st._mesh(Shapes.sheet(Vector2(0.236, 0.106), _st._portion(NOTICE.grow_individual(-4, -4, -4, -4), PRINTS), _st._level, 1), _prints(), Vector3(0, 1.62, 0.0052), n)
	for s in [-1.0, 1.0]:
		_countersunk(Vector3(s * 0.099, 1.62, 0.0054), n)
	# The list is taped up, and one corner has come loose.
	var curl := func(x: float, y: float) -> float:
		return 0.0015 + 0.020 * pow(maxf(0.0, (x - y) * 0.5 - 0.25) / 0.75, 2.0)
	var list := Vector3(-0.012, 1.40, 0.0)
	_st._mesh(Shapes.sheet(Vector2(0.150, 0.210), _st._portion(LIST, PRINTS), curl, 10), _prints(), list, n).rotation.z = 0.012
	for at: Vector3 in [Vector3(-0.070, 0.100, 0.72), Vector3(0.070, 0.101, -0.80), Vector3(-0.072, -0.100, -0.70)]:
		_st._box(Vector3(0.040, 0.017, 0.0008), list + Vector3(at.x, at.y, 0.0028), _st._mat(Color("b7ab84"), 0.5), n, 0.0).rotation.z = at.z


var _printed: StandardMaterial3D

func _prints() -> StandardMaterial3D:
	if not _printed:
		_printed = _st._drawn(PRINTS, _draw_prints.bind(_st))  # static, since the room outlives this object
	return _printed


static func _draw_prints(c: Control, st: Station) -> void:
	var ink := Station.PRINT
	var red := Color("a8322a")
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Station.SIGN_WHITE)
	c.draw_rect(NOTICE.grow(-13), red, false, 5.0)
	st._centred(c, "KEEP THIS", 79, NOTICE.size.x, 42, ink, NOTICE.position.x)
	st._centred(c, "DOOR SHUT", 125, NOTICE.size.x, 42, ink, NOTICE.position.x)
	st._centred(c, "R.R.O.", 152, NOTICE.size.x, 16, red, NOTICE.position.x)
	# The maker of the closer.
	c.draw_rect(Rect2(4, 200, 132, 32), Color("2b3134"))
	st._centred(c, "CORVAL  C3", 223, 132, 19, Color("b9bcb4"), 4)

	c.draw_rect(LIST, Station.PAPER)
	var left := LIST.position.x + 22
	st._centred(c, "LAST ONE OUT", 46, LIST.size.x, 26, ink, LIST.position.x)
	c.draw_line(Vector2(left, 60), Vector2(LIST.end.x - 22, 60), ink, 2.5)
	for i in 5:
		var y := 100 + i * 36
		c.draw_rect(Rect2(left, y - 17, 17, 17), ink, false, 2.0)
		st._write(c, ["Windows shut", "Coffee maker off", "Heaters down", "Lights off", "Door locked"][i], Vector2(left + 28, y), 20, ink)
	Station.scrawl(c, "not the computer!", Vector2(left + 4, 292), 17.0, Station.RED_PEN, 2.4)


## A mat to wipe your feet on: coir in a frame of aluminium, worn where people stand.
func _build_door_mat(n: Node3D) -> void:
	const SIZE := Vector2(0.90, 0.55)
	const RIM := 0.016
	const STEP := 0.014
	_st._shadow(SIZE + Vector2(0.08, 0.08), Vector3(n.position.x, 0.002 - Station.TOP, n.position.z))
	var rim := Node3D.new()
	n.add_child(rim)
	rim.rotation.x = -PI * 0.5
	var inner := SIZE - Vector2(RIM, RIM) * 2.0
	_st._frame(inner, Vector3.ZERO, PackedVector2Array([Vector2(0.002, 0.0), Vector2(0.013, 0.0), Vector2(0.015, 0.0015), Vector2(0.015, 0.005), Vector2(0.004, RIM - 0.001), Vector2(0.0, RIM)]), _q._steel, rim)

	var coir := _st._grained(Color.WHITE, "carpet", 6.0)
	coir.vertex_color_use_as_albedo = true
	coir.vertex_color_is_srgb = true
	var dice := RandomNumberGenerator.new()
	dice.seed = 1975
	# How worn it is: most where people step, a little towards the side of the lock.
	var worn := func(x: float, z: float) -> float:
		var uneven := 0.10 * sin(x * 23.0 + 1.0) * cos(z * 19.0) + 0.06 * sin(x * 51.0 + z * 37.0)
		return smoothstep(1.15, 0.2, Vector2((x - 0.04) / 0.38, (z + 0.02) / 0.24).length() + uneven)
	var shade := func(at: Vector3) -> Color:
		return Color("96784f").lerp(Color("d6bf92"), worn.call(at.x, at.z) * 0.8).darkened(dice.randf_range(0.0, 0.35))
	var across := int(inner.x / STEP)
	var down := int(inner.y / STEP)
	var rows: Array[PackedVector3Array] = []
	for j in down + 1:
		var row := PackedVector3Array()
		for i in across + 1:
			var x := (float(i) / across - 0.5) * inner.x
			var z := (float(j) / down - 0.5) * inner.y
			# Level along the edges, where the frame holds it.
			var loose := 0.0 if i in [0, across] or j in [0, down] else 0.002
			row.append(Vector3(x, 0.007 + loose + dice.randf_range(-loose, loose), z))
		rows.append(row)
	var pile := Shapes.grid(rows, 0.5)
	var tints := {}
	var colors := PackedColorArray()
	for v: Vector3 in pile[Mesh.ARRAY_VERTEX]:
		if not tints.has(v):
			tints[v] = (shade.call(v) as Color).darkened(0.2)
		colors.append(tints[v])
	pile[Mesh.ARRAY_COLOR] = colors
	_st._mesh(pile, coir, Vector3.ZERO, n)
	# Tufts that stick up from it, and are trodden flat where it is worn.
	var tufts := []
	for i in 3000:
		var at := Vector3(dice.randf_range(-0.5, 0.5) * (inner.x - 0.02), 0.007, dice.randf_range(-0.5, 0.5) * (inner.y - 0.02))
		var flat: float = worn.call(at.x, at.z)
		var lean := Vector2.from_angle(dice.randf() * TAU) * dice.randf_range(0.004, 0.009 + 0.006 * flat)
		tufts.append([at, at + Vector3(lean.x, 0.013 - 0.004 * flat, lean.y), 0.0026])
	var bristle := Shapes.spikes(tufts)
	var hues := PackedColorArray()
	for tuft: Array in tufts:
		var hue: Color = shade.call(tuft[0])
		for k in 9:
			hues.append(hue)
	bristle[Mesh.ARRAY_COLOR] = hues
	_st._mesh(bristle, coir, Vector3.ZERO, n)
