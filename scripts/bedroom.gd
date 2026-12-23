class_name Bedroom
extends RefCounted
## The bedroom: the wardrobe, the chest of drawers with the radio, and the curtains. The bed and the
## night stand are in station.gd.
##
## Built with the station's own functions, as the other rooms are. What they share is in quarters.gd.

const W := 1.0   ## The wardrobe, without its mouldings.
const D := 0.53
const PANELS: Array[Vector2] = [Vector2(0.445, 0.800), Vector2(0.876, 1.722)]  ## Where the panels in it begin and end.
const ROD := Vector2(2.12, 0.085)  ## The curtain rod: how high, and how far from the wall.
const ROD_R := 0.011

var _q: Quarters
var _st: Station


func _init(quarters: Quarters) -> void:
	_q = quarters
	_st = quarters._st


func build() -> void:
	var r: Rect2 = FloorPlan.ROOMS.bedroom
	_q._shell("bedroom", _st._grained(Color("b5ab90"), "plaster", 5.0), _st._grained(Color("5d5a50"), "carpet", 3.4))
	_q._batten("bedroom light", Vector2(-0.9, 8.85), 1.24, false, 0.70, 5.0)
	_st._build_switch("bedroom light")
	_st._build_bed()
	_st._build_night_stand()
	Photos.hang(_st, "orion", 0.52, _q._wood[1], _st._on_wall(Vector3(r.position.x, 1.62, 9.70), PI * 0.5))
	# What the lamp by the bed throws back off the walls. Without it, the pillows lose
	# their colour as they are turned away from the lamp.
	var bounce := _st._omni(Vector3(-1.4, 1.3, 8.6), Color("ffbe80"), 0.36, 2.8)
	bounce.omni_attenuation = 0.5
	bounce.light_specular = 0.0
	_st._switched("bed lamp", bounce)

	_build_wardrobe()
	_build_drawers()
	_build_window()


## At the foot of the bed: stained pine, with panelled doors over a drawer. The right door has
## been left ajar, and there is an old suitcase on top.
func _build_wardrobe() -> void:
	var r: Rect2 = FloorPlan.ROOMS.bedroom
	var n := _st._on_wall(Vector3(r.position.x, 0, 7.80), PI * 0.5)
	var brass := _st._mat(Color("a98a4a"), 0.3)
	var inside := _st._mat(Color("2a1d14"), 0.9)
	# It stands turned, so the grain of what runs across the front goes along z.
	var across := _q._wood[2]
	var up := _q._wood[1]

	# The sides, of which only the left can be seen, and the frame round the doors and the drawer.
	var side := Node3D.new()
	n.add_child(side)
	side.position = Vector3(-W * 0.5, 0, 0.254)
	side.rotation.y = -PI * 0.5
	_panelled(0.507, Vector2(0.10, 1.88), PANELS, _q._wood[0], side, 0.0)
	_st._box(Vector3(0.022, 1.78, 0.507), Vector3(W * 0.5 - 0.011, 0.99, 0.254), up, n, 0.0)
	for s in [-1.0, 1.0]:
		_st._mesh(Shapes.loft([[0.041, 1.776, 0.0, D], [0.045, 1.78, 0.0, D - 0.002], [0.045, 1.78, 0.0, D - 0.0225]]), up, Vector3(s * 0.4775, 0.99, 0), n)
		_st._box(Vector3(0.002, 1.50, 0.480), Vector3(s * 0.4755, 1.12, 0.260), inside, n, 0.0)
	for y: Vector2 in [Vector2(0.100, 0.126), Vector2(0.310, 0.340), Vector2(1.800, 1.880)]:
		_st._box(Vector3(0.910, y.y - y.x, 0.022), Vector3(0, (y.x + y.y) * 0.5, D - 0.011), across, n, 0.002)
	_st._box(Vector3(0.95, 1.77, 0.010), Vector3(0, 0.99, 0.012), inside, n, 0.0)
	_st._box(Vector3(0.95, 0.002, 0.49), Vector3(0, 0.3645, 0.262), inside, n, 0.0)
	_st._box(Vector3(0.95, 0.230, 0.002), Vector3(0, 0.220, D - 0.030), inside, n, 0.0)

	# A cornice, a moulding between the doors and the drawer, and one over the feet.
	_tier([[0.037, 1.960], [0.040, 1.957], [0.040, 1.941], [0.037, 1.938], [0.034, 1.938], [0.033, 1.931], [0.029, 1.923], [0.021, 1.916],
		[0.014, 1.908], [0.011, 1.898], [0.010, 1.891], [0.006, 1.891], [0.006, 1.881], [0.002, 1.877]], n)
	_tier([[0.002, 0.363], [0.007, 0.360], [0.012, 0.354], [0.013, 0.349], [0.012, 0.344], [0.006, 0.341], [0.006, 0.336], [0.002, 0.333]], n)
	_tier([[0.002, 0.122], [0.006, 0.117], [0.012, 0.113], [0.012, 0.096], [0.002, 0.096]], n)
	_foot_board(W + 0.020, Vector3(0, 0, D + 0.010), 0.0, across, n)
	for s in [-1.0, 1.0]:
		_foot_board(D + 0.009, Vector3(s * (W * 0.5 + 0.010), 0, (D + 0.009) * 0.5), s * PI * 0.5, _q._wood[0], n)

	for s in [-1.0, 1.0]:
		var leaf := Node3D.new()
		n.add_child(leaf)
		leaf.position = Vector3(s * 0.455, 0, D)
		leaf.rotation.y = 0.30 if s > 0.0 else 0.0
		var door := Node3D.new()
		leaf.add_child(door)
		door.position.x = -s * 0.2275
		_panelled(0.4505, Vector2(0.368, 1.797), PANELS, across, door)
		_build_knob(Vector3(-s * 0.419, 1.075, 0.0), leaf)
		# The knuckles of the hinges: three to each, with a ball at either end.
		for y: float in [0.50, 1.08, 1.66]:
			_st._mesh(Shapes.turned([[0.0, -0.043], [0.004, -0.041], [0.004, -0.037], [0.0065, -0.035], [0.0065, -0.013], [0.0045, -0.012], [0.0065, -0.011],
				[0.0065, 0.011], [0.0045, 0.012], [0.0065, 0.013], [0.0065, 0.035], [0.004, 0.037], [0.004, 0.041], [0.0, 0.043]], 10), brass, Vector3(s * 0.4555, y, D + 0.003), n)
		if s > 0.0:
			# The strip that covers the gap, and the lock.
			_st._mesh(Shapes.moulding(PackedVector2Array([Vector2(0.0, -0.011), Vector2(0.005, -0.010), Vector2(0.008, -0.005), Vector2(0.008, 0.005),
				Vector2(0.005, 0.010), Vector2(0.0, 0.011)]), 1.425), up, Vector3(-0.4555, 1.0825, 0.0005), leaf).rotation.z = PI * 0.5
			_build_key(Vector3(-0.419, 0.985, 0.0), leaf)

	# The drawer, which never goes in straight.
	var drawer := Node3D.new()
	n.add_child(drawer)
	drawer.position = Vector3(0, 0.218, D)
	drawer.rotation.y = -0.012
	_st._mesh(Shapes.loft([[0.838, 0.112, 0.002, 0.004], [0.844, 0.118, 0.002, 0.001], [0.872, 0.146, 0.002, -0.004], [0.874, 0.148, 0.002, 0.000],
		[0.900, 0.174, 0.002, 0.000], [0.904, 0.178, 0.002, -0.002], [0.904, 0.178, 0.002, -0.022]]), across, Vector3(0, 0, 0.007), drawer)
	for x: float in [-0.25, 0.25]:
		_build_bail(Vector3(x, 0.008, 0.011), drawer)

	_hang_clothes(n)
	_build_suitcase(n)
	_st._shadow(Vector2(0.72, 1.16), Vector3(r.position.x + 0.30, 0.003 - Station.TOP, 7.80))


## A frame with a raised panel in each of its openings, facing +Z. `tall` is where it begins and
## ends, and `openings` the same for each panel. Without a `bevel` the joints don't show, which on the
## side of the wardrobe caught the light as dotted lines.
func _panelled(wide: float, tall: Vector2, openings: Array[Vector2], across: Material, parent: Node3D, bevel := 0.002) -> void:
	const STILE := 0.068
	const THICK := 0.022
	var up := _q._wood[1]
	for s in [-1.0, 1.0]:
		_st._box(Vector3(STILE, tall.y - tall.x, THICK), Vector3(s * (wide - STILE) * 0.5, (tall.x + tall.y) * 0.5, -THICK * 0.5), up, parent, bevel)
	var from := tall.x
	var w := wide - STILE * 2.0
	for o: Vector2 in openings + [Vector2(tall.y, 0.0)]:
		_st._box(Vector3(w, o.x - from, THICK), Vector3(0, (from + o.x) * 0.5, -THICK * 0.5), across, parent, bevel)
		from = o.y
	for o in openings:
		var h := o.y - o.x
		var at := Vector3(0, (o.x + o.y) * 0.5, 0)
		# The panel slopes down to its edges from a flat field.
		_st._mesh(Shapes.loft([[w - 0.100, h - 0.100, 0.001, -0.004], [w - 0.104, h - 0.104, 0.001, -0.007], [w - 0.030, h - 0.030, 0.001, -0.015],
			[w, h, 0.001, -0.015], [w, h, 0.001, -0.019]]), up, at, parent)
		# The moulding that holds it: mitred, and a little proud of the frame.
		_st._mesh(Shapes.loft([[w - 0.030, h - 0.030, 0.0, -0.015], [w - 0.028, h - 0.028, 0.0, -0.007], [w - 0.020, h - 0.020, 0.0, -0.004], [w - 0.012, h - 0.012, 0.0, 0.002],
			[w - 0.005, h - 0.005, 0.0, 0.005], [w + 0.005, h + 0.005, 0.0, 0.005], [w + 0.010, h + 0.010, 0.0, -0.001]], false, false), _st._mat(Color("70472d"), 0.5), at, parent)


## A moulding round the front and the sides of the wardrobe. `edges` lists how far it stands out and
## at what height, from the top down.
func _tier(edges: Array, parent: Node3D) -> void:
	var rings := []
	for e: Array in edges:
		rings.append([W + e[0] * 2.0, D + e[0], 0.001, e[1], -(D + e[0]) * 0.5])
	_st._mesh(Shapes.loft(rings), _q._wood[2], Vector3.ZERO, parent).rotation.x = -PI * 0.5


## The board under the wardrobe, cut out in a curve so that a foot is left at each end.
func _foot_board(long: float, at: Vector3, turn: float, m: Material, parent: Node3D) -> void:
	var n := Node3D.new()
	parent.add_child(n)
	n.position = at
	n.rotation.y = turn
	var rows: Array[PackedVector3Array] = [[], [], []]
	# From the outer end of a foot to where the curve is level: how far in, and how high.
	var cut := [Vector2(0.0, 0.0), Vector2(0.085, 0.0), Vector2(0.090, 0.012), Vector2(0.100, 0.024), Vector2(0.114, 0.031), Vector2(0.124, 0.034), Vector2(0.128, 0.044), Vector2(0.140, 0.053), Vector2(0.160, 0.058)]
	for s in [-1.0, 1.0]:
		for i in cut.size():
			var c: Vector2 = cut[i if s < 0.0 else cut.size() - 1 - i]
			var x: float = s * (long * 0.5 - c.x)
			# Lying on its back, as a grid faces up.
			rows[0].append(Vector3(x, 0.0, -0.100))
			rows[1].append(Vector3(x, 0.0, -c.y))
			rows[2].append(Vector3(x, -0.022, -c.y))
	_st._mesh(Shapes.grid(rows), m, Vector3.ZERO, n).rotation.x = PI * 0.5


## A turned brass knob on its rose, facing +Z.
func _build_knob(at: Vector3, parent: Node3D) -> void:
	_st._mesh(Shapes.turned([[0.017, 0.0], [0.017, 0.002], [0.014, 0.004], [0.007, 0.005], [0.006, 0.012], [0.008, 0.016], [0.0135, 0.020], [0.0155, 0.025],
		[0.0140, 0.030], [0.008, 0.0335], [0.0, 0.0345]], 18), _st._mat(Color("a98a4a"), 0.3), at, parent).rotation.x = PI * 0.5


## An oval plate with a keyhole, and the key in it with a tassel on.
func _build_key(at: Vector3, parent: Node3D) -> void:
	var n := Node3D.new()
	parent.add_child(n)
	n.position = at
	var brass := _st._mat(Color("a98a4a"), 0.3)
	var steel := _st._mat(Color("8d8a7e"), 0.3)
	var wool := _st._mat(Color("6e2c26"))
	_st._mesh(Shapes.loft([[0.022, 0.050, 0.0109, 0.0030], [0.026, 0.054, 0.0129, 0.0018], [0.026, 0.054, 0.0129, 0.0]], true, false), brass, Vector3.ZERO, n)
	_st._box(Vector3(0.0035, 0.016, 0.001), Vector3(0, -0.006, 0.0031), _st._mat(Color("1d1510")), n, 0.0)
	for y in [-0.020, 0.020]:
		_st._mesh(Shapes.lathe([[0.0022, 0.0], [0.0, 0.0012]], 8), steel, Vector3(0, y, 0.0030), n).rotation.x = PI * 0.5
	_st._mesh(Shapes.turned([[0.0032, 0.0], [0.0032, 0.020], [0.0050, 0.021], [0.0050, 0.024], [0.0032, 0.025], [0.0028, 0.030]], 10), steel, Vector3(0, 0.002, 0.002), n).rotation.x = PI * 0.5
	var bow := []
	for i in 13:
		bow.append(Vector3(0, 0.002 + sin(i * TAU / 12.0) * 0.012, 0.041 - cos(i * TAU / 12.0) * 0.010))
	_st._mesh(Shapes.tube(bow, 0.0022, 1, 6), steel, Vector3.ZERO, n)
	_st._mesh(Shapes.tube([Vector3(0.002, -0.004, 0.046), Vector3(0.001, -0.020, 0.044), Vector3(0, -0.040, 0.040)], 0.0013, 3, 5), wool, Vector3.ZERO, n)
	_st._mesh(Shapes.turned([[0.0075, -0.044], [0.0070, -0.030], [0.0045, -0.014], [0.0032, -0.011], [0.0052, -0.008], [0.0050, -0.002], [0.0, 0.0]], 10), wool, Vector3(0, -0.038, 0.040), n)


## A drop handle: two roses with a bent bar hanging between them.
func _build_bail(at: Vector3, parent: Node3D) -> void:
	var brass := _st._mat(Color("a98a4a"), 0.3)
	for s in [-1.0, 1.0]:
		_st._mesh(Shapes.turned([[0.0125, 0.0], [0.0125, 0.002], [0.0095, 0.004], [0.005, 0.005], [0.005, 0.012], [0.0065, 0.014], [0.005, 0.018], [0.0, 0.019]], 14), brass, at + Vector3(s * 0.040, 0, 0), parent).rotation.x = PI * 0.5
	_st._mesh(Shapes.tube([Vector3(-0.034, 0, 0.012), Vector3(-0.044, -0.004, 0.013), Vector3(-0.043, -0.020, 0.013), Vector3(-0.026, -0.029, 0.012), Vector3(0, -0.027, 0.012),
		Vector3(0.026, -0.029, 0.012), Vector3(0.043, -0.020, 0.013), Vector3(0.044, -0.004, 0.013), Vector3(0.034, 0, 0.012)], 0.0030, 3, 6), brass, at, parent)


## What hangs behind the door that is ajar, on a rail, and what stands under it.
func _hang_clothes(n: Node3D) -> void:
	var steel := _st._mat(Color("8d8a7e"), 0.3)
	const RAIL := Vector3(0, 1.735, 0.265)
	_st._rod(RAIL + Vector3(-0.474, 0, 0), RAIL + Vector3(0.474, 0, 0), 0.011, steel, n)
	# In dark colours, as the lamps are not shaded by the wardrobe all the way in there.
	# Each is its colour, how thick it is, how wide over the shoulders, and where it ends.
	var x := -0.10
	for g: Array in [[Color("3d2219"), 0.060, 0.40, 1.02], [Color("5c5646"), 0.036, 0.38, 0.92], [Color("1f2830"), 0.052, 0.41, 0.96], [Color("2f3322"), 0.075, 0.43, 0.66], [Color("231d18"), 0.085, 0.44, 0.58]]:
		var one := Node3D.new()
		n.add_child(one)
		one.position = Vector3(x + g[1] * 0.5, 0, RAIL.z)
		one.rotation.y = 0.05 * sin(x * 31.0)
		var rings := []
		# Round the neck, over the shoulders and down, a little fuller at the bottom.
		for q: Array in [[0.45, 0.20, 1.652], [0.62, 0.27, 1.646], [0.70, 0.52, 1.628], [0.80, 0.84, 1.592], [0.90, 0.98, 1.555], [1.0, 1.0, 1.500], [0.85, 0.97, 1.30], [1.0, 1.0, g[3] + 0.02], [0.94, 0.99, g[3]]]:
			rings.append([g[1] * q[0], g[2] * q[1], g[1] * q[0] * 0.42, q[2]])
		_st._mesh(Shapes.loft(rings, true, true, true), _st._mat(g[0]), Vector3.ZERO, one).rotation.x = -PI * 0.5
		_st._mesh(Shapes.tube([Vector3(0, 1.640, 0), Vector3(0, 1.700, 0), Vector3(0, 1.722, 0.014), Vector3(0, 1.746, 0.012), Vector3(0, 1.750, -0.004), Vector3(0, 1.738, -0.015)], 0.0022, 2, 5), steel, Vector3.ZERO, one)
		x += g[1] + 0.022
	_st._box(Vector3(0.20, 0.115, 0.32), Vector3(0.16, 0.424, 0.26), _st._mat(Color("4a4438"), 0.9), n, 0.002)
	_st._box(Vector3(0.206, 0.030, 0.326), Vector3(0.16, 0.468, 0.26), _st._mat(Color("38332a"), 0.9), n, 0.002)


## On top: a suitcase of pressed fibre with leather corners, and a folded blanket.
func _build_suitcase(parent: Node3D) -> void:
	var fibre := _st._mat(Color("525444"), 0.6)
	var leather := _st._mat(Color("5a3a24"), 0.6)
	var brass := _st._mat(Color("a98a4a"), 0.3)
	var n := Node3D.new()
	parent.add_child(n)
	n.position = Vector3(-0.17, 1.960, 0.300)
	n.rotation.y = 0.07
	const SIZE := Vector3(0.58, 0.170, 0.38)
	const ROUND := 0.035
	const SEAM := 0.112
	var flat := Vector3(-PI * 0.5, 0, 0)
	_st._mesh(Shapes.loft([[SIZE.x - 0.018, SIZE.z - 0.018, ROUND - 0.009, SIZE.y], [SIZE.x - 0.005, SIZE.z - 0.005, ROUND - 0.002, SIZE.y - 0.003], [SIZE.x, SIZE.z, ROUND, SIZE.y - 0.009],
		[SIZE.x, SIZE.z, ROUND, 0.009], [SIZE.x - 0.018, SIZE.z - 0.018, ROUND - 0.009, 0.0]]), fibre, Vector3.ZERO, n).rotation = flat
	# The rims of the lid and the case, with the dark gap between them.
	for y: float in [SEAM - 0.006, SEAM + 0.006]:
		_st._mesh(Shapes.loft([[SIZE.x + 0.001, SIZE.z + 0.001, ROUND, y + 0.005], [SIZE.x + 0.005, SIZE.z + 0.005, ROUND + 0.002, y + 0.003], [SIZE.x + 0.005, SIZE.z + 0.005, ROUND + 0.002, y - 0.003],
			[SIZE.x + 0.001, SIZE.z + 0.001, ROUND, y - 0.005]], false, false), leather, Vector3.ZERO, n).rotation = flat
	# A cap over each of the eight corners. Those underneath are the same, turned over.
	for over in [false, true]:
		for sx in [-1.0, 1.0]:
			for sz in [-1.0, 1.0]:
				var rows: Array[PackedVector3Array] = []
				for q: Vector2 in [Vector2(-0.030, 0.0015), Vector2(-0.010, 0.0015), Vector2(-0.0015, -0.002), Vector2(0.0022, -0.009), Vector2(0.0022, -0.040), Vector2(0.0, -0.042)]:
					var row := PackedVector3Array()
					for i in 9:
						# Past the round of the corner at both ends, along the straight sides.
						var turn := clampf((i - 1) / 6.0, 0.0, 1.0) * PI * 0.5
						var run := Vector2(0.0, -0.020) if i == 0 else Vector2(-0.020, 0.0) if i == 8 else Vector2.ZERO
						var p := (Vector2.from_angle(turn) * (ROUND + q.x) + run + Vector2(SIZE.x, SIZE.z) * 0.5 - Vector2(ROUND, ROUND)) * Vector2(sx, sz)
						row.append(Vector3(p.x, SIZE.y * 0.5 + q.y, p.y))
					rows.append(row)
				_st._mesh(Shapes.grid(rows), leather, Vector3(0, SIZE.y * 0.5, 0), n).rotation.x = PI if over else 0.0
	# Two catches, a lock in the middle, and the handle hanging down.
	var front := SIZE.z * 0.5 + 0.0025
	for s in [-1.0, 1.0]:
		var x: float = s * 0.185
		_st._box(Vector3(0.034, 0.030, 0.003), Vector3(x, SEAM - 0.020, front), brass, n, 0.001)
		_st._box(Vector3(0.022, 0.036, 0.005), Vector3(x, SEAM + 0.001, front + 0.004), brass, n, 0.002)
		_st._box(Vector3(0.026, 0.014, 0.003), Vector3(x, SEAM + 0.021, front), brass, n, 0.001)
		_st._box(Vector3(0.020, 0.024, 0.008), Vector3(s * 0.066, SEAM - 0.024, front), brass, n, 0.002)
	_st._box(Vector3(0.028, 0.034, 0.003), Vector3(0, SEAM - 0.002, front + 0.001), brass, n, 0.001)
	_st._mesh(Shapes.tube([Vector3(-0.066, SEAM - 0.024, front + 0.004), Vector3(-0.064, SEAM - 0.030, front + 0.016), Vector3(-0.042, SEAM - 0.046, front + 0.026), Vector3(0, SEAM - 0.050, front + 0.028),
		Vector3(0.042, SEAM - 0.046, front + 0.026), Vector3(0.064, SEAM - 0.030, front + 0.016), Vector3(0.066, SEAM - 0.024, front + 0.004)], 0.0070, 4, 8), leather, Vector3.ZERO, n)

	# The blanket: each layer is where it lies, how it is turned, how thick it is and how big.
	var wool := _st._mat(Color("7d7058"))
	for q: Array in [[Vector3(0.322, 1.960, 0.290), -0.05, 0.032, Vector2(0.285, 0.350)], [Vector3(0.328, 1.991, 0.297), -0.02, 0.029, Vector2(0.278, 0.352)],
			[Vector3(0.319, 2.019, 0.287), -0.09, 0.031, Vector2(0.282, 0.340)], [Vector3(0.326, 2.049, 0.293), -0.04, 0.028, Vector2(0.274, 0.344)]]:
		var thick: float = q[2]
		# The top one lies loosest.
		var loose := 0.005 if q[0].y > 2.04 else 0.002
		var sag := func(v: Vector3) -> Vector3:
			return v + Vector3(0, 0, loose * (sin(v.x * 23.0 + v.y * 11.0) - cos(v.y * 14.0)) * v.z / thick)
		_st._mesh(Shapes.cushion(q[3], 0.022, [[0.100, thick], [0.040, thick], [0.012, thick * 0.97], [0.004, thick * 0.86], [0.0, thick * 0.66], [0.0, thick * 0.36], [0.004, thick * 0.14], [0.012, thick * 0.03], [0.040, 0.0]], sag),
			wool, q[0], parent).rotation = Vector3(-PI * 0.5, 0, q[1])


## A chest of drawers, with a radio on it and a mirror over it.
func _build_drawers() -> void:
	var r: Rect2 = FloorPlan.ROOMS.bedroom
	var dark := _st._mat(Color("38281c"), 0.6)
	var brass := _st._mat(Color("a98a4a"), 0.3)
	var n := _st._on_wall(Vector3(r.end.x, 0, 9.575), -PI * 0.5)
	_st._box(Vector3(0.86, 0.07, 0.36), Vector3(0, 0.035, 0.19), dark, n, 0.0)
	_st._box(Vector3(0.90, 0.72, 0.38), Vector3(0, 0.43, 0.19), _q._wood[2], n, 0.004)
	_st._box(Vector3(0.95, 0.024, 0.42), Vector3(0, 0.802, 0.21), _q._wood[2], n, 0.006)
	for i in 4:
		var y := 0.17 + i * 0.176
		_st._box(Vector3(0.865, 0.172, 0.003), Vector3(0, y, 0.3805), dark, n, 0.0)
		_st._box(Vector3(0.850, 0.162, 0.016), Vector3(0, y, 0.388), _q._wood[2], n, 0.004)
		for x in [-0.25, 0.25]:
			_st._ball(0.012, Vector3(x, y, 0.405), brass, n, 12)
	_st._box(Vector3(0.30, 0.17, 0.085), Vector3(-0.22, 0.90, 0.17), _st._mat(Color("4a2f22"), 0.5), n, 0.012)
	_st._box(Vector3(0.16, 0.13, 0.002), Vector3(-0.27, 0.90, 0.2130), _st._mat(Color("b59f72")), n, 0.0)
	for i in 9:
		_st._box(Vector3(0.155, 0.004, 0.003), Vector3(-0.27, 0.846 + i * 0.0135, 0.2140), dark, n, 0.0)
	for y in [0.87, 0.93]:
		_st._cylinder(0.016, 0.014, Vector3(-0.125, y, 0.218), brass, n, -1.0, 16).rotation.x = PI * 0.5
	_st._rod(Vector3(-0.10, 0.98, 0.15), Vector3(0.02, 1.28, 0.13), 0.002, _q._steel, n)
	var y := 0.814
	for b: Array in [[Color("5b6b3c"), 0.030, 0.1], [Color("7a3d33"), 0.024, -0.12], [Color("38506b"), 0.036, 0.04]]:
		y = _st._book(b[0], Vector3(0.20, b[1], 0.145), Vector3(0.24, y, 0.20), b[2], n)
	_q._mirror(Vector2(0.50, 0.70), Vector3(0, 1.52, 0), n, _q._wood[2])
	_st._shadow(Vector2(0.56, 1.06), Vector3(r.end.x - 0.22, 0.003 - Station.TOP, 9.575))


## The curtains are drawn: at this hour there is nothing to see but the dark.
func _build_window() -> void:
	var r: Rect2 = FloorPlan.ROOMS.bedroom
	var brass := _st._mat(Color("a98a4a"), 0.3)
	var n := _st._on_wall(Vector3(-0.62, 0, r.end.y), PI)
	# What shows of the window past their edges: the casing, and the dark between.
	_st._box(Vector3(1.32, 1.26, 0.004), Vector3(0, 1.43, 0.003), _st._mat(Color("14181b"), 0.3), n, 0.0)
	var casing := PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.012, 0.0), Vector2(0.016, 0.004), Vector2(0.016, 0.012), Vector2(0.012, 0.018),
		Vector2(0.015, 0.046), Vector2(0.022, 0.054), Vector2(0.024, 0.060), Vector2(0.024, 0.072), Vector2(0.020, 0.076), Vector2(0.0, 0.076)])
	_st._mesh(Shapes.moulding(casing, 1.31, Vector2.ONE), _q._trim, Vector3(0, 2.000, 0), n)
	for s in [-1.0, 1.0]:
		_st._mesh(Shapes.moulding(casing, 1.20, Vector2(0, 1) if s < 0.0 else Vector2(1, 0)), _q._trim, Vector3(s * 0.655, 1.40, 0), n).rotation.z = -s * PI * 0.5
	var sill := PackedVector2Array([Vector2(0.0, -0.028), Vector2(0.112, -0.028)])
	sill.append_array(Shapes.arc(Vector2(0.116, -0.014), 0.014, -1.0, 1.0, 6))
	sill.append(Vector2(0.0, 0.0))
	_st._mesh(Shapes.moulding(sill, 1.478), _q._trim, Vector3(0, 0.800, 0), n)
	var apron := PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.013, 0.0), Vector2(0.017, 0.004), Vector2(0.017, 0.036), Vector2(0.013, 0.040)])
	apron.append_array(Shapes.arc(Vector2(0.033, 0.040), 0.020, 2.0, 1.0))
	apron.append(Vector2(0.0, 0.060))
	_st._mesh(Shapes.moulding(apron, 1.42), _q._trim, Vector3(0, 0.712, 0), n)

	_st._mesh(Shapes.turned([[ROD_R, -0.75], [ROD_R, 0.75]], 14), brass, Vector3(0, ROD.x, ROD.y), n).rotation.z = PI * 0.5
	for s in [-1.0, 1.0]:
		_st._mesh(Shapes.turned([[0.0135, 0.0], [0.0150, 0.002], [0.0150, 0.006], [0.0090, 0.009], [0.0085, 0.012], [0.0150, 0.017], [0.0195, 0.025], [0.0200, 0.031],
			[0.0170, 0.039], [0.0095, 0.046], [0.0065, 0.049], [0.0060, 0.053], [0.0, 0.055]], 18), brass, Vector3(s * 0.748, ROD.x, ROD.y), n).rotation.z = -s * PI * 0.5
		# A bracket: a rose on the wall, an arm, and the cup that the rod lies in.
		var at := Vector3(s * 0.728, ROD.x - 0.020, 0)
		_st._mesh(Shapes.turned([[0.022, 0.0], [0.022, 0.003], [0.018, 0.006], [0.010, 0.008], [0.007, 0.014], [0.006, 0.030], [0.006, ROD.y]], 14), brass, at, n).rotation.x = PI * 0.5
		var cup := []
		for i in 9:
			var a := lerpf(-1.15, 1.15, i / 8.0) * PI * 0.5
			cup.append(Vector3(at.x, ROD.x - cos(a) * 0.0145, ROD.y + sin(a) * 0.0145))
		_st._mesh(Shapes.tube(cup, 0.0040, 1, 6), brass, Vector3.ZERO, n)

	# Dark at the bottom of the folds, where little light gets in.
	var cloth := _st._grained(Color.WHITE, "speck", 8.0)
	cloth.vertex_color_use_as_albedo = true
	cloth.vertex_color_is_srgb = true
	# They overlap in the middle: the one on the right hangs in front.
	_hang_curtain(-1.0, cloth, n)
	_hang_curtain(1.0, cloth, n)


## One of the two curtains, on its rings: gathered into pleats at the top, from which the folds fall
## and spread, no two alike. `s` is the side it is on.
func _hang_curtain(s: float, m: Material, parent: Node3D) -> void:
	const PLEATS := 7
	const STEPS := 16  # points across each fold
	const OUTER := 0.705
	const INNER := -0.050
	const TOP := 2.090
	const FOOT := 0.816
	var brass := _st._mat(Color("a98a4a"), 0.3)
	var gap := (OUTER - INNER) / PLEATS
	var place := func(i: int, y: float) -> Vector3:
		var down := TOP - y
		var k := down / (TOP - FOOT)
		var fall := smoothstep(0.10, 0.60, down)
		# From the middle of a pleat. The points stand closest there, where the stitches are.
		var q := float(i % STEPS) / STEPS - 0.5
		var p := lerpf(q * (0.34 + 0.66 * pow(q * 2.0, 2.0)), q, fall)
		var f := i / STEPS + p + 0.5
		var t := f * 1.7 + s * 4.0
		# Each pleat is three fingers of cloth, stitched together 8 cm down and spread at the top.
		var nip := smoothstep(0.0, 0.075, down) * (1.0 - smoothstep(0.085, 0.22, down))
		var pinched := 0.025 * exp(-pow(p / 0.165, 4.0)) * (0.66 + 0.34 * cos(p * TAU / 0.105)) * (1.0 - 0.25 * nip)
		# Below that they open into one round fold.
		var crest := pow(0.5 + 0.5 * cos(p * TAU), lerpf(3.2, 1.15, smoothstep(0.09, 0.50, down)))
		var deep := lerpf(0.034, 0.054 * (1.0 + 0.42 * k * sin(t * 1.9 + 0.7)), fall)
		var z := ROD.y - 0.012 + lerpf(pinched - 0.010, deep * (crest - 0.42), smoothstep(0.080, 0.17, down))
		z += 0.007 * k * sin(t * 2.6 + k * 3.0) + 0.003 * k * sin(f * 11.0 + k * 5.0)
		var x := OUTER - (f - p * 0.42 * nip * (1.0 - smoothstep(0.14, 0.42, absf(p)))) * gap
		# The folds bulge over their sides, and wander as they come down.
		x -= 0.0055 * fall * sin(p * TAU * 2.0) + 0.022 * k * k * sin(t * 1.3 + k * 1.5) * sin(PI * f / PLEATS)
		# In the middle one passes in front of the other.
		var over := smoothstep(0.17, 0.03, x)
		z = lerpf(z, z + 0.020, over) if s < 0.0 else lerpf(z, 0.052 + (z - ROD.y) * 0.25, over)
		# The outer edge goes back to the wall, and the other is turned in.
		z = lerpf(0.030, z, smoothstep(0.0, 0.30, f))
		if i == PLEATS * STEPS:
			z -= 0.012
		return Vector3(x * s, z, -y)
	# Pieces from the top down: the last height of each, how many rows it has and its colour. There is
	# a woven border over the hem, which is folded double.
	var y := TOP
	for piece: Array in [[2.005, 5, 0], [1.80, 6, 0], [1.10, 6, 0], [1.028, 1, 0], [1.018, 1, 1], [1.006, 1, 0], [0.980, 1, 1], [0.968, 1, 0], [0.958, 1, 1], [0.895, 1, 0], [FOOT, 2, 2]]:
		var rows: Array[PackedVector3Array] = []
		if piece[2] == 2:
			rows.append(PackedVector3Array(range(PLEATS * STEPS + 1).map(func(i: int) -> Vector3: return place.call(i, y))))
		for j in piece[1] + 1:
			var row := PackedVector3Array()
			for i in PLEATS * STEPS + 1:
				var v: Vector3 = place.call(i, lerpf(y, piece[0], float(j) / piece[1]))
				if piece[2] == 2:
					v.y += 0.003
					v.z += 0.003 * sin(i * 0.13 + s) * j / piece[1]
				row.append(v)
			rows.append(row)
		if piece[2] == 2:
			# The fold under the hem, seen from low down.
			var under := PackedVector3Array()
			for v in rows[-1]:
				under.append(v + Vector3(0, -0.008, -0.001))
			rows.append(under)
		var part := Shapes.grid(rows, 0.2)
		var colors := PackedColorArray()
		var base := Color("a87f4c") if piece[2] == 1 else Color("7a4539")
		for v: Vector3 in part[Mesh.ARRAY_VERTEX]:
			colors.append(base.darkened(0.55 * (1.0 - smoothstep(0.045, 0.100, v.y)) * smoothstep(TOP + 0.02, TOP - 0.15, -v.z)))
		part[Mesh.ARRAY_COLOR] = colors
		# Made lying down, as a grid faces up.
		_st._mesh(part, m, Vector3.ZERO, parent).rotation.x = PI * 0.5
		y = piece[0]
	# A ring to each pleat, with the hook that the cloth hangs from.
	for i in PLEATS:
		var at: Vector3 = place.call(i * STEPS + STEPS / 2, TOP - 0.01)
		var ring := []
		for k in 13:
			ring.append(Vector3(0.0015 * sin(k * TAU / 12.0), cos(k * TAU / 12.0) * 0.0185, sin(k * TAU / 12.0) * 0.0185))
		_st._mesh(Shapes.tube(ring, 0.0022, 1, 6), brass, Vector3(at.x, ROD.x - 0.0055, ROD.y), parent).rotation.y = 0.25 * sin(i * 2.3 + s)
		_st._rod(Vector3(at.x, ROD.x - 0.024, ROD.y), Vector3(at.x, TOP - 0.020, at.y - 0.004), 0.0018, brass, parent)


## Cloth that hangs in folds.
static func curtain(wide: float, tall: float, at: Vector3, folds: float, m: Material, parent: Node3D, st: Station) -> void:
	var wave := PackedVector2Array()
	var count := int(folds * 10.0)
	for i in count + 1:
		var k := float(i) / count
		wave.append(Vector2(0.024 * sin(k * folds * TAU) + 0.008 * sin(k * folds * 2.3 + 1.0), (k - 0.5) * wide))
	# Down one side and up the other, so that it can be seen from both.
	for i in range(count, -1, -1):
		wave.append(wave[i] - Vector2(0.004, 0.0))
	st._mesh(Shapes.moulding(wave, tall), m, at, parent).rotation.z = PI * 0.5
