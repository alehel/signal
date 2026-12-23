class_name Entrance
extends RefCounted
## The entrance, which goes round the corner of the hall: the front door, the coat rail and the boots.
##
## Built with the station's own functions, as the other rooms are. What they share is in quarters.gd.

var _q: Quarters
var _st: Station
var _arm: Node3D          ## Of the closer,
var _shoe: Node3D         ## and what slides along the door at the end of it.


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


## An empty coat rail by the front door, with a shelf for hats above it, and boots under it on a mat.
func _build_coat_rail() -> void:
	var r: Rect2 = FloorPlan.ROOMS.entrance
	var rail := _st._on_wall(Vector3(r.position.x, 0, 1.0), PI * 0.5)
	_st._mesh(Shapes.halo(Vector2(0.99, 0.09), 0.03, 0.7), _st._blob, Vector3(0, 1.708, 0.0012), rail)
	# The board, with a wide bevel all round.
	var wood := _q._wood[2]
	_st._mesh(Shapes.loft([[0.972, 0.082, 0.004, 0.022], [0.978, 0.088, 0.005, 0.0212], [1.0, 0.110, 0.006, 0.013], [1.0, 0.110, 0.006, 0.0]], true, false), wood, Vector3(0, 1.72, 0), rail)
	for x: float in [-0.445, 0.445]:
		_st._screw(Vector3(x, 1.72, 0.022), 0.0055, rail)
	for i in 5:
		_build_coat_hook(Vector3((i - 2) * 0.19, 1.72, 0.022), rail)
	_build_hat_shelf(rail)
	_build_shoehorn(Vector3(0.38, 1.72, 0.022), rail)
	_build_boot_mat(rail)
	_build_boots(rail)


## A cast double hook: a long arm for hats and a short one for coats, both with a ball at the end.
func _build_coat_hook(at: Vector3, rail: Node3D) -> void:
	var iron := _st._mat(Color("70757a"), 0.4)
	_st._mesh(Shapes.loft([[0.021, 0.075, 0.0103, 0.0055], [0.026, 0.080, 0.0128, 0.0]], true, false), iron, at, rail)
	for y: float in [-0.029, 0.029]:
		_st._screw(at + Vector3(0, y, 0.0055), 0.0040, rail)
	# A boss, where both arms grow out of the plate.
	_st._mesh(Shapes.turned([[0.0095, 0.0], [0.0088, 0.006], [0.0070, 0.011], [0.0, 0.0125]], 10), iron, at + Vector3(0, 0, 0.004), rail).rotation.x = PI * 0.5
	var long := [Vector3(0, 0.002, 0.010), Vector3(0, 0.001, 0.034), Vector3(0, 0.013, 0.060), Vector3(0, 0.040, 0.076)]
	var short := [Vector3(0, -0.002, 0.010), Vector3(0, -0.018, 0.022), Vector3(0, -0.030, 0.034), Vector3(0, -0.027, 0.047), Vector3(0, -0.014, 0.052)]
	_st._mesh(Shapes.tube(long, 0.0052, 3, 7), iron, at, rail)
	_st._mesh(Shapes.tube(short, 0.0048, 2, 7), iron, at, rail)
	_st._ball(0.0098, at + long[-1] + Vector3(0, 0.005, 0.002), iron, rail, 10)
	_st._ball(0.0082, at + short[-1] + Vector3(0, 0.004, 0), iron, rail, 10)


## Bars to lay hats and gloves on, on two brackets.
func _build_hat_shelf(rail: Node3D) -> void:
	var iron := _st._mat(Color("70757a"), 0.4)
	for x: float in [-0.40, 0.40]:
		_st._mesh(Shapes.loft([[0.024, 0.118, 0.010, 0.005], [0.028, 0.122, 0.012, 0.004], [0.028, 0.122, 0.012, 0.0]], true, false), iron, Vector3(x, 1.862, 0), rail)
		for y: float in [1.818, 1.890]:
			_st._screw(Vector3(x, y, 0.005), 0.0045, rail)
		# The arm, which turns up at the front so that nothing rolls off, and the stay under it.
		_st._box(Vector3(0.010, 0.016, 0.232), Vector3(x, 1.905, 0.120), iron, rail, 0.002)
		_st._mesh(Shapes.tube([Vector3(x, 1.905, 0.232), Vector3(x, 1.912, 0.248), Vector3(x, 1.938, 0.256)], 0.0055, 3, 8), iron, Vector3.ZERO, rail)
		_st._mesh(Shapes.tube([Vector3(x, 1.838, 0.004), Vector3(x, 1.850, 0.050), Vector3(x, 1.878, 0.110), Vector3(x, 1.900, 0.165)], 0.0045, 3, 8), iron, Vector3.ZERO, rail)
	for bar: Vector2 in [Vector2(0.045, 1.919), Vector2(0.100, 1.919), Vector2(0.155, 1.919), Vector2(0.210, 1.919), Vector2(0.257, 1.943)]:
		_st._mesh(Shapes.tube([Vector3(-0.47, bar.y, bar.x), Vector3(0.47, bar.y, bar.x)], 0.0068, 1, 8), _q._steel, Vector3.ZERO, rail)
		for s: float in [-1.0, 1.0]:
			_st._ball(0.0092, Vector3(s * 0.470, bar.y, bar.x), iron, rail, 8)


## A long shoehorn of beech, on a loop of cord round the short arm of a hook.
func _build_shoehorn(hook: Vector3, rail: Node3D) -> void:
	var n := Node3D.new()
	rail.add_child(n)
	n.position = hook + Vector3(0, -0.034, 0.036)
	n.rotation = Vector3(0.055, 0.25, 0.02)
	var rows: Array[PackedVector3Array] = []
	# Going up: [y, half the width, half the thickness, how hollow it is]
	for q: Array in [[-0.500, 0.004, 0.0006, 0.0], [-0.499, 0.013, 0.0010, 0.003], [-0.492, 0.0195, 0.0014, 0.007], [-0.475, 0.0225, 0.0018, 0.010], [-0.440, 0.0225, 0.0020, 0.011],
		[-0.395, 0.0190, 0.0026, 0.009], [-0.350, 0.0140, 0.0036, 0.004], [-0.310, 0.0110, 0.0048, 0.0], [-0.220, 0.0100, 0.0052, 0.0], [-0.120, 0.0115, 0.0052, 0.0],
		[-0.078, 0.0125, 0.0050, 0.0], [-0.066, 0.0105, 0.0044, 0.0], [-0.061, 0.0060, 0.0030, 0.0], [-0.0600, 0.0004, 0.0004, 0.0]]:
		rows.append(Boots._flat_ring(Vector3(0, q[0], 0), q[1], q[2], -q[3]))
	_st._mesh(Boots._plain(Boots._skinned(rows, [])), _st._mat(Color("9a7146"), 0.5), Vector3.ZERO, n)
	var cord := _st._mat(Color("4a3524"))
	_st._mesh(Shapes.tube([Vector3(0, -0.076, -0.0065), Vector3(-0.004, -0.045, -0.004), Vector3(-0.007, -0.012, 0.0), Vector3(0, 0.0052, 0.0), Vector3(0.007, -0.012, 0.0), Vector3(0.004, -0.045, 0.004), Vector3(0, -0.076, 0.0065)], 0.0013, 4, 6),
		cord, Vector3.ZERO, n)
	for s: float in [-1.0, 1.0]:
		_st._mesh(Shapes.turned([[0.0034, 0.0], [0.0028, 0.0012], [0.0, 0.0014]], 10), cord, Vector3(0, -0.076, s * 0.0046), n).rotation.x = s * PI * 0.5


## A rubber mat for wet boots: ribs, and an edge that keeps the water in. There is dried mud between the ribs.
func _build_boot_mat(rail: Node3D) -> void:
	const SIZE := Vector2(0.95, 0.32)
	const RIBS := 48
	const ALONG := 5
	var rubber := Color("303231")
	var mud := Color("5b4d3a")
	var damp := FastNoiseLite.new()
	damp.seed = 7
	damp.frequency = 14.0
	var pitch := (SIZE.x - 0.022) / RIBS
	var rows: Array[PackedVector3Array] = []
	var colors := PackedColorArray()
	# Each rib is a floor, a slope, a top and a slope.
	var lines := []
	for i in RIBS:
		for q: Array in [[0.0, 0.003], [0.38, 0.003], [0.38, 0.003], [0.50, 0.0070], [0.50, 0.0070], [0.88, 0.0070], [0.88, 0.0070], [1.0, 0.003]]:
			lines.append(Vector2((i + q[0]) * pitch - (SIZE.x - 0.022) * 0.5, q[1]))
	for j in ALONG + 1:
		var z := lerpf(0.011 - SIZE.y * 0.5, SIZE.y * 0.5 - 0.011, float(j) / ALONG)
		var row := PackedVector3Array()
		for p: Vector2 in lines:
			row.append(Vector3(p.x, p.y, z))
			# Mostly where the rubber boots stand, and in front of them.
			var near := exp(-pow((p.x + 0.24) / 0.17, 2.0) - pow((z - 0.07) / 0.13, 2.0))
			var much := clampf(near * 1.1 + damp.get_noise_2d(p.x, z) * 0.75 - 0.35, 0.0, 0.8)
			colors.append(rubber.lerp(mud, much * (1.0 if p.y < 0.005 else 0.35)))
		rows.append(row)
	var at := Vector3(0, 0, 0.19)
	_st._mesh(Boots._skinned(rows, colors), _st._mat(Color.WHITE), at, rail)
	var rim := _st._mesh(Shapes.loft([[SIZE.x - 0.030, SIZE.y - 0.030, 0.008, 0.002], [SIZE.x - 0.022, SIZE.y - 0.022, 0.011, 0.0075], [SIZE.x - 0.014, SIZE.y - 0.014, 0.015, 0.0115],
		[SIZE.x - 0.005, SIZE.y - 0.005, 0.0195, 0.0115], [SIZE.x, SIZE.y, 0.022, 0.0085], [SIZE.x, SIZE.y, 0.022, 0.0]], false, false), _st._mat(rubber), at, rail)
	rim.rotation.x = -PI * 0.5
	# A few crumbs that fell out of the treads.
	for q: Array in [[-0.335, 0.337, 0.0040], [-0.300, 0.330, 0.0028], [-0.125, 0.318, 0.0045], [-0.110, 0.300, 0.0026], [-0.215, 0.335, 0.0030], [-0.392, 0.240, 0.0036]]:
		_st._ball(q[2], Vector3(q[0], 0.0080, q[1]), _st._mat(mud), rail, 6).scale = Vector3(1.0, 0.5, 0.75)


## Two pairs, as their owners stepped out of them.
func _build_boots(rail: Node3D) -> void:
	var boots := Boots.new(_st)
	for pair in 2:
		if pair == 0:
			boots.make_rubber()
		else:
			boots.make_leather()
		# Right boot, then left: they stand with their backs to the wall. [x, z, turn]
		var stand := [[-0.300, 0.046, -0.10], [-0.172, 0.040, 0.05]] if pair == 0 else [[0.170, 0.042, -0.06], [0.305, 0.050, 0.27]]
		for i in 2:
			var q: Array = stand[i]
			var side := i * 2.0 - 1.0
			var n := Node3D.new()
			rail.add_child(n)
			n.position = Vector3(q[0], 0.0070, q[1])
			n.rotation.y = q[2]
			boots.place(n, side)
			var under := _st._quad(Vector2(0.15, 0.36), Vector3(0, 0.0012, 0.142), _st._blob, n)
			under.rotation.x = -PI * 0.5
			if pair == 1:
				boots.lace(n, side, _lace_ends(side))


## Where the two ends of the laces hang, down the outer side and down the inner side of a boot.
func _lace_ends(side: float) -> Array:
	if side > 0.0:
		return [[Vector3(0.058, 0.110, 0.140), Vector3(0.066, 0.040, 0.150), Vector3(0.075, 0.004, 0.175), Vector3(0.068, 0.0025, 0.215), Vector3(0.084, 0.0025, 0.235)],
			[Vector3(-0.045, 0.112, 0.165), Vector3(-0.052, 0.050, 0.195), Vector3(-0.060, 0.004, 0.220), Vector3(-0.074, 0.0025, 0.250)]]
	return [[Vector3(-0.056, 0.110, 0.150), Vector3(-0.064, 0.045, 0.170), Vector3(-0.074, 0.004, 0.200), Vector3(-0.066, 0.0025, 0.240), Vector3(-0.080, 0.0025, 0.262)],
		[Vector3(0.030, 0.118, 0.172), Vector3(0.046, 0.085, 0.190), Vector3(0.053, 0.040, 0.215), Vector3(0.060, 0.004, 0.240), Vector3(0.066, 0.0025, 0.262)]]


# --- the front door ---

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
const PRINTS := Vector2i(640, 344)  ## The sheet for what hangs beside it, at 1600 pixels per metre.
const NOTICE := Rect2(4, 4, 384, 176)
const LIST := Rect2(396, 4, 240, 336)


## The way out. It is shut. It is heavier than the doors indoors, and closes against rubber.
## It opens outwards, so its hinges are on the other side.
func _build_front_door() -> void:
	var gap := FloorPlan.DOORWAY
	var d: Dictionary = FloorPlan.DOORS["front door"]
	_st.enter_room("front door", Quarters.ENTRANCE | Quarters.ROOF)
	var n := _st._on_wall(Vector3(d.x, 0, d.z), 0.0)
	var rubber := _st._mat(Color("17191a"))
	_st._box(Vector3(gap.x, 0.05, FloorPlan.WALL), Vector3(0, -0.025, 0), _st._mat(Color("4d4a42"), 0.6), n, 0.0)
	# The frame, with a step in it for the seal. It goes on below the floor, so that only three sides show.
	const UNDER := 0.1
	var inside := Vector2(gap.x - 0.048, gap.y - 0.024 + UNDER)
	var middle := Vector3(0, inside.y * 0.5 - UNDER, 0)
	_st._frame(inside, middle, PackedVector2Array([Vector2(-0.01, 0.0), Vector2(0.045, 0.0), Vector2(0.047, 0.002), Vector2(0.047, 0.009),
		Vector2(0.056, 0.0105), Vector2(0.058, 0.0125), Vector2(0.058, 0.025)]), _q._trim, n)
	_st._frame(inside, middle, PackedVector2Array([Vector2(0.0, -0.005), Vector2(0.037, -0.005), Vector2(0.041, -0.0035), Vector2(0.042, -0.0015), Vector2(0.041, 0.0)]), rubber, n)
	# The outer half of the doorway.
	for s in [-1.0, 1.0]:
		_st._box(Vector3(0.026, gap.y, 0.048), Vector3(s * (gap.x * 0.5 - 0.012), gap.y * 0.5, -0.032), _q._trim, n, 0.0)
	_st._box(Vector3(gap.x, 0.026, 0.048), Vector3(0, gap.y - 0.012, -0.032), _q._trim, n, 0.0)
	# The door hangs on the outer corner of its edge. What is on it is built as seen from the doorway.
	var hung := _st.add_door("front door")
	hung.position = Vector3(d.x, 0, d.z) + HINGE
	var leaf := Node3D.new()
	hung.add_child(leaf)
	leaf.position = -HINGE
	# What you see in the gaps around it.
	_st._box(Vector3(gap.x - 0.05, gap.y - 0.03, 0.014), Vector3(0, gap.y * 0.5 - 0.006, -0.010), rubber, leaf, 0.0)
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
	_st._mesh(Shapes.moulding(tread, gap.x - 0.002), _q._steel, Vector3.ZERO, n)
	_st.enter_room("entrance", Quarters.ENTRANCE)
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


## The side towards the road: the pane, with the light of the entrance in it, a handle and a sign.
func _build_outer_face(n: Node3D) -> void:
	var o := Node3D.new()
	n.add_child(o)
	o.position.z = -0.022
	o.rotation.y = PI
	var dark := _st._mat(Color("17191a"))
	var paint := _st._mat(Color("59686b"), 0.5)
	var upper := PANE.get_center()
	var lit := _st._flat(Color("5d6a55"))
	_st._quad(PANE.size, Vector3(upper.x, upper.y, 0.002), lit, o)
	for i in 8:
		_st._quad(Vector2(0.002, PANE.size.y), Vector3((i - 3.5) * 0.026, upper.y, 0.003), dark, o)
	for i in 23:
		_st._quad(Vector2(PANE.size.x, 0.002), Vector3(upper.x, upper.y + (i - 11) * 0.026, 0.003), dark, o)
	_st._frame(PANE.size, Vector3(upper.x, upper.y, 0), PackedVector2Array([Vector2(0.002, 0.0), Vector2(0.012, 0.001), Vector2(0.014, 0.006), Vector2(0.012, 0.018), Vector2(0.0, 0.020)]), paint, o)
	_st._box(Vector3(0.79, 0.19, 0.003), Vector3(0, 0.172, 0.0015), _q._steel, o, 0.001)
	# Seen from here, the hinges are on the right.
	_st._box(Vector3(0.050, 0.24, 0.005), Vector3(-0.352, BAR_Y + 0.02, 0.0025), _q._steel, o, 0.002)
	_st._mesh(Shapes.tube([Vector3(-0.352, BAR_Y - 0.06, 0.004), Vector3(-0.352, BAR_Y - 0.05, 0.045), Vector3(-0.352, BAR_Y + 0.09, 0.045), Vector3(-0.352, BAR_Y + 0.10, 0.004)], 0.009, 5, 8), _q._steel, Vector3.ZERO, o)
	for y in [0.25, 1.02, 1.80]:
		_st._cylinder(0.009, 0.10, Vector3(0.418, y, 0.004), _q._steel, o, -1.0, 10)


func _between(left: float, right: float, low: float, high: float) -> Rect2:
	return Rect2(left, low, right - left, high - low)


## The head of a screw that is sunk into what it holds, facing +Z.
func _countersunk(at: Vector3, parent: Node3D) -> void:
	var s := Node3D.new()
	parent.add_child(s)
	s.position = at
	_st._mesh(Shapes.lathe([[0.0052, 0.0], [0.0044, 0.0012], [0.0, 0.0014]], 10), _st._mat(Color("8d9294"), 0.25), Vector3.ZERO, s).rotation.x = PI * 0.5
	_st._box(Vector3(0.0070, 0.0016, 0.0006), Vector3(0, 0, 0.0015), _st._mat(Color("2a2d2f"), 0.25), s, 0.0).rotation.z = fmod(at.x * 37.0 + at.y * 53.0, PI)


## A bar across the door, between the case of the latch and one like it on the other side, and the
## lock above it. Push the bar down, and the latch lets go.
func _build_push_bar(n: Node3D, frame: Node3D) -> void:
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
	_st._mesh(Shapes.loft([[0.018, 0.072, 0.003, 0.036], [0.022, 0.076, 0.004, 0.032], [0.022, 0.076, 0.004, 0.0]], true, false), grey, Vector3(0.4375, BAR_Y + 0.028, 0.047), frame)
	for y in [-0.027, 0.027]:
		_countersunk(Vector3(0.4375, BAR_Y + 0.028 + y, 0.0832), frame)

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


## The closer: a cylinder of oil with a spring. The door opens away from it, so it can't hold on to the
## frame from the door: the arm would run into the head of the frame. It sits on the casing instead,
## and its arm goes under the head to a shoe that slides in a rail on the door. With the hinges on
## the left, the shoe moves from 37 cm to 8 cm from them as the door opens to a right angle.
func _build_closer(n: Node3D, leaf: Node3D) -> void:
	var grey := _st._mat(Color("83898a"), 0.5)
	var steel := _q._steel
	var dark := _st._mat(Color("17191a"))
	var c := Node3D.new()
	n.add_child(c)
	c.position = Vector3(-0.220, 2.086, 0.080)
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
	# The spindle, which reaches down past the frame, and the arm on the end of it.
	var spindle := SPINDLE
	_st._mesh(Shapes.turned([[0.0, -0.009], [0.0060, -0.009], [0.0070, -0.007], [0.0070, -0.004], [0.0085, -0.004], [0.0085, 0.036], [0.0140, 0.037], [0.0140, 0.058]], 16), steel, spindle, n)
	var rail := RAIL
	var arm := Node3D.new()
	n.add_child(arm)
	arm.position = spindle
	_arm = arm
	_shoe = Node3D.new()
	leaf.add_child(_shoe)
	_shoe.position = Vector3(0, ARM_Y, rail)
	_st._moving.append_array([_arm, _shoe])
	_st._mesh(Shapes.loft([[0.014, 0.007, 0.003, ARM + 0.009], [0.018, 0.008, 0.003, ARM + 0.004], [0.018, 0.008, 0.003, ARM - 0.010], [0.026, 0.009, 0.003, 0.012], [0.024, 0.009, 0.003, -0.014]]), steel, Vector3.ZERO, arm)
	_st._mesh(Shapes.turned([[0.0050, -0.012], [0.0050, 0.004], [0.0065, 0.004], [0.0060, 0.0065], [0.0, 0.0070]], 12), steel, Vector3.ZERO, _shoe)
	# The rail: a channel with a slot along its top, a cap on each end, and the shoe in it.
	const LEFT := -0.375
	const RIGHT := -0.015
	var middle := (LEFT + RIGHT) * 0.5
	var long := RIGHT - LEFT
	var y := ARM_Y - 0.018
	_st._box(Vector3(long, 0.018, 0.0085), Vector3(middle, y, FACE + 0.0040), grey, leaf, 0.001)
	_st._box(Vector3(long, 0.018, 0.0060), Vector3(middle, y, FACE + 0.0190), grey, leaf, 0.001)
	_st._box(Vector3(long, 0.012, 0.0085), Vector3(middle, y - 0.003, rail), dark, leaf, 0.0)
	_st._box(Vector3(0.034, 0.005, 0.0070), Vector3(0, y + 0.0045 - ARM_Y, 0), steel, _shoe, 0.001)
	for x: float in [LEFT, RIGHT]:
		_st._box(Vector3(0.008, 0.020, 0.0235), Vector3(x, y, FACE + 0.0115), dark, leaf, 0.0015)
	move_closer(0.0)


## Puts the arm of the closer where it is with the door that many radians open.
func move_closer(open: float) -> void:
	var from := Basis(Vector3.UP, -open) * (SPINDLE - HINGE)  # as seen from the door
	var out := from.z - (RAIL - HINGE.z)
	var along := sqrt(maxf(ARM * ARM - out * out, 0.0))
	_shoe.position.x = from.x + along + HINGE.x
	_arm.rotation.y = atan2(along, -out) + open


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
	Station.scrawl(c, "not the computer!", Vector2(left + 4, 292), 13.5, Station.RED_PEN)


## A mat to wipe your feet on: coir in a frame of aluminium, worn where people stand.
func _build_door_mat(n: Node3D) -> void:
	const SIZE := Vector2(0.90, 0.55)
	const RIM := 0.016
	_st._shadow(SIZE + Vector2(0.08, 0.08), Vector3(n.position.x, 0.002 - Station.TOP, n.position.z))
	var rim := Node3D.new()
	n.add_child(rim)
	rim.rotation.x = -PI * 0.5
	var inner := SIZE - Vector2(RIM, RIM) * 2.0
	_st._frame(inner, Vector3.ZERO, PackedVector2Array([Vector2(0.002, 0.0), Vector2(0.013, 0.0), Vector2(0.015, 0.0015), Vector2(0.015, 0.005), Vector2(0.004, RIM - 0.001), Vector2(0.0, RIM)]), _q._steel, rim)

	var coir := _st._grained(Color.WHITE, "speck", 5.0)
	coir.vertex_color_use_as_albedo = true
	coir.vertex_color_is_srgb = true
	# The pile stands a little above the frame, with a rounded edge and a stripe woven in along it.
	var half := inner * 0.5
	var steps := func(to: float, count: int) -> PackedFloat32Array:
		var places := PackedFloat32Array([0.0, 0.002, 0.006, 0.012, 0.040, 0.062])
		for i in range(1, count):
			places.append(lerpf(0.062, to * 2.0 - 0.062, float(i) / count))
		for i in 6:
			places.append(to * 2.0 - places[5 - i])
		return places
	var rows: Array[PackedVector3Array] = []
	for z: float in steps.call(half.y, 14):
		var row := PackedVector3Array()
		for x: float in steps.call(half.x, 24):
			var edge := minf(minf(x, inner.x - x), minf(z, inner.y - z))
			var round_off := 1.0 - minf(edge / 0.012, 1.0)
			row.append(Vector3(x - half.x, 0.019 - 0.008 * round_off * round_off, z - half.y))
		rows.append(row)
	var pile := Shapes.grid(rows, 0.5)
	var verts: PackedVector3Array = pile[Mesh.ARRAY_VERTEX]
	var colors := PackedColorArray()
	for i in verts.size():
		var first := i - i % 3
		var mid := (verts[first] + verts[first + 1] + verts[first + 2]) / 3.0
		var edge := minf(half.x - absf(mid.x), half.y - absf(mid.z))
		if edge > 0.040 and edge < 0.062:
			colors.append(Color("5a4c3a"))
			continue
		# Paler in the middle, where people stand.
		var worn := smoothstep(1.0, 0.1, Vector2(verts[i].x / 0.34, verts[i].z / 0.19).length())
		colors.append(Color("9c8762").lerp(Color("b5a684"), worn))
	pile[Mesh.ARRAY_COLOR] = colors
	_st._mesh(pile, coir, Vector3.ZERO, n)
