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


## The way out. It is shut. Like the other doors, but with a bar to push.
func _build_front_door() -> void:
	var gap := FloorPlan.DOORWAY
	var d := FloorPlan.FRONT_DOOR
	var n := _st._on_wall(Vector3(d.x, 0, d.z), 0.0)
	for s in [-1.0, 1.0]:
		_st._box(Vector3(0.022, gap.y, FloorPlan.WALL + 0.02), Vector3(s * (gap.x * 0.5 - 0.010), gap.y * 0.5, 0), _q._trim, n, 0.0)
	_st._box(Vector3(gap.x, 0.022, FloorPlan.WALL + 0.02), Vector3(0, gap.y - 0.010, 0), _q._trim, n, 0.0)
	_st._box(Vector3(gap.x, 0.05, FloorPlan.WALL), Vector3(0, -0.025, 0), _st._mat(Color("4d4a42"), 0.6), n, 0.0)
	_st._box(Vector3(Quarters.PLATE.x, Quarters.PLATE.y, Quarters.THICK), Vector3(0, Quarters.PLATE.y * 0.5, 0), _st._mat(Color("59686b"), 0.5), n, 0.002)
	var face := Node3D.new()
	n.add_child(face)
	face.position.z = Quarters.THICK * 0.5 - 0.014
	_st._door_face(face, 0.0)
	for s in [-1.0, 1.0]:
		_st._box(Vector3(0.03, 0.09, 0.05), Vector3(s * 0.34, 1.04, Quarters.THICK * 0.5 + 0.025), _q._steel, n, 0.004)
	_st._rod(Vector3(-0.34, 1.04, 0.07), Vector3(0.34, 1.04, 0.07), 0.013, _st._mat(Color("a8322a"), 0.4), n)
	_st._exit_sign(_st._on_wall(Vector3(d.x, 0, FloorPlan.ROOMS.entrance.position.y), 0.0))
	# A mat to wipe your feet on.
	_st._box(Vector3(0.90, 0.014, 0.55), Vector3(0, 0.007, 0.45), _st._grained(Color("4a4438"), "carpet", 5.0), n, 0.004)
