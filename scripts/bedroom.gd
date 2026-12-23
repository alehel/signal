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
const PRINT := Vector2i(1060, 1240)  ## Pixels in the sheet for the radio, the books and the runner.
const CLOTH := Color("a3987c")       ## The runner, and what is behind the slats of the radio.
const BOOKS := [Color("4f5d38"), Color("70382f"), Color("2f465e")]

var _q: Quarters
var _st: Station
var _print: StandardMaterial3D  ## Shows PRINT.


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
## A chest of drawers, with a radio on it and a mirror over it. It stands a little out from the wall,
## as the skirting makes it, so the cable of the radio can go down behind.
func _build_drawers() -> void:
	var r: Rect2 = FloorPlan.ROOMS.bedroom
	var dark := _st._mat(Color("1d1510"))
	var brass := _st._mat(Color("a98a4a"), 0.3)
	var across := _q._wood[2]
	_print = _st._drawn(PRINT, _draw_print)
	var n := _st._on_wall(Vector3(r.end.x, 0, 9.575), -PI * 0.5)
	const FOOT := 0.135  # where the legs end
	const BACK := 0.022
	# Two sides, a bottom, and a top that reaches out past them, with rounded corners.
	for s in [-1.0, 1.0]:
		_st._box(Vector3(0.020, 0.790 - FOOT, 0.380 - BACK), Vector3(s * 0.440, (0.790 + FOOT) * 0.5, (0.380 + BACK) * 0.5), _q._wood[1], n, 0.002)
	_st._box(Vector3(0.862, 0.018, 0.378 - BACK), Vector3(0, FOOT + 0.009, (0.378 + BACK) * 0.5), across, n, 0.002)
	_st._mesh(Shapes.loft([[0.938, 0.400, 0.010, 0.0240], [0.946, 0.408, 0.013, 0.0225], [0.950, 0.412, 0.014, 0.0190], [0.950, 0.412, 0.014, 0.0080], [0.942, 0.404, 0.012, 0.0030], [0.924, 0.386, 0.010, 0.0]]),
		across, Vector3(0, 0.790, 0.214), n).rotation.x = -PI * 0.5
	# Turned legs that lean out a little, in brass shoes, under a frame that is set back.
	_st._box(Vector3(0.800, 0.030, 0.270), Vector3(0, FOOT - 0.014, 0.200), _st._mat(Color("38281c"), 0.6), n, 0.002)
	for x in [-1.0, 1.0]:
		for z in [-1.0, 1.0]:
			var leg := Node3D.new()
			n.add_child(leg)
			leg.position = Vector3(x * 0.368, FOOT, 0.200 + z * 0.115)
			leg.rotation = Vector3(-z * 0.09, 0, x * 0.09)
			_st._mesh(Shapes.turned([[0.0115, -0.112], [0.0190, -0.020], [0.0200, 0.0]], 16), _st._mat(Color("7d5030"), 0.5), Vector3.ZERO, leg)
			_st._mesh(Shapes.turned([[0.0, -0.1352], [0.0095, -0.1350], [0.0108, -0.1330], [0.0128, -0.1110], [0.0110, -0.1100]], 16), brass, Vector3.ZERO, leg)

	var top := 0.787
	for i in 4:
		var h: float = [0.132, 0.150, 0.165, 0.175][i]
		var y := top - h * 0.5
		# The second was left open a little.
		var out := 0.056 if i == 1 else 0.0
		_st._box(Vector3(0.860, h + 0.003, 0.330 if i != 1 else 0.150), Vector3(0, y, 0.195 if i != 1 else 0.105), dark, n, 0.0)
		var d := Node3D.new()
		n.add_child(d)
		d.position = Vector3(0, y, out)
		_st._mesh(Shapes.loft([[0.844, h - 0.010, 0.003, 0.3825], [0.852, h - 0.002, 0.004, 0.3800], [0.854, h, 0.004, 0.3770], [0.854, h, 0.004, 0.3640]]), across, Vector3.ZERO, d)
		for x in [-0.25, 0.25]:
			_pull(Vector3(x, 0, 0.3823), brass, d)
		if i == 1:
			_fill_drawer(h, d)
		if i == 0:
			# A plate round the keyhole. Nobody has seen the key for years.
			_st._mesh(Shapes.loft([[0.018, 0.030, 0.0088, 0.0018], [0.020, 0.032, 0.0098, 0.0]], true, false), brass, Vector3(0, 0.008, 0.3823), d)
			_st._turned([[0.0032, 0.0], [0.0, 0.0002]], Vector3(0, 0.0115, 0.3853), dark, d, 12)
			_st._box(Vector3(0.0032, 0.0100, 0.0010), Vector3(0, 0.0060, 0.3850), dark, d, 0.0)
		top -= h + 0.003

	_build_runner(Vector3(-0.215, 0.814, 0.222), n)
	_build_radio(Vector3(-0.215, 0.8165, 0.212), n)
	_build_books(Vector3(0.245, 0.8142, 0.215), n)
	_q._mirror(Vector2(0.50, 0.70), Vector3(0, 1.52, 0), n, _q._wood[2])
	_st._shadow(Vector2(0.56, 1.06), Vector3(r.end.x - 0.22, 0.003 - Station.TOP, 9.575))


## A turned brass knob on a plate.
func _pull(at: Vector3, m: Material, parent: Node3D) -> void:
	_st._mesh(Shapes.turned([[0.0185, 0.0], [0.0185, 0.0012], [0.0170, 0.0026], [0.0095, 0.0034], [0.0066, 0.0060], [0.0062, 0.0105], [0.0095, 0.0135], [0.0132, 0.0170],
		[0.0142, 0.0205], [0.0132, 0.0240], [0.0095, 0.0268], [0.0, 0.0280]], 20), m, at, parent).rotation.x = PI * 0.5


## What shows of a drawer that isn't shut: its sides of pale wood, and the clothes in it.
func _fill_drawer(h: float, d: Node3D) -> void:
	var birch := _st._mat(Color("a58a62"), 0.6)
	for s in [-1.0, 1.0]:
		_st._box(Vector3(0.012, h - 0.030, 0.200), Vector3(s * 0.412, -0.006, 0.266), birch, d, 0.001)
	_st._box(Vector3(0.812, h - 0.030, 0.010), Vector3(0, -0.006, 0.359), birch, d, 0.001)
	_st._box(Vector3(0.812, 0.006, 0.200), Vector3(0, -h * 0.5 + 0.018, 0.262), birch, d, 0.0)
	# Folded: [x, width, colour, how high it reaches]
	for c: Array in [[-0.265, 0.250, Color("56636b"), 0.040], [0.000, 0.246, Color("b3ab96"), 0.026], [0.262, 0.248, Color("6b3a33"), 0.044]]:
		for k in 2:
			var y: float = c[3] - k * 0.026
			_st._mesh(Shapes.loft([[c[1] - 0.020, 0.006, 0.003, 0.352], [c[1] - 0.004, 0.020, 0.010, 0.346], [c[1], 0.025, 0.012, 0.336], [c[1], 0.025, 0.012, 0.200]], true, false, true),
				_st._mat(c[2] if k == 0 else (c[2] as Color).darkened(0.10)), Vector3(c[0], y - 0.0125, -0.004 * k), d)


## A woven runner under the radio, with a border at both ends and a fringe.
func _build_runner(at: Vector3, n: Node3D) -> void:
	var cloth := _st._mat(CLOTH)
	var d := Vector2(0.420, 0.270)
	_st._box(Vector3(d.x, 0.0024, d.y), at + Vector3(0, 0.0012, 0), cloth, n, 0.0008)
	for s in [-1.0, 1.0]:
		var place := func(p: Vector2) -> Vector3:
			return at + Vector3(s * 0.176 + (p.x - 0.5) * 0.048, 0.0036, (p.y - 0.5) * (d.y - 0.001))
		_st._mesh(Shapes.printed(place, Vector2i(1, 1), _st._portion(Rect2(960, 660, 96, 540), PRINT)), _print, Vector3.ZERO, n)
		for i in 27:
			_st._box(Vector3(0.020, 0.0018, 0.0046), at + Vector3(s * (d.x * 0.5 + 0.009), 0.0010, (i - 13) * 0.0100), cloth, n, 0.0).rotation.y = 0.14 * sin(i * 2.3 + s)


## The radio: a table set of about 1970, in rosewood, with a Norwegian name.
func _build_radio(at: Vector3, n: Node3D) -> void:
	var rosewood := _q._wood[2].duplicate() as StandardMaterial3D
	rosewood.albedo_color = Color("613a27")
	var dark := _st._mat(Color("1d1510"))
	var brass := _st._mat(Color("a98a4a"), 0.3)
	var steel := _st._mat(Color("b4b8ba"), 0.25)
	var ivory := _st._mat(Color("c9c0a4"), 0.5)
	var rd := Node3D.new()
	n.add_child(rd)
	rd.position = at
	rd.rotation.y = 0.05
	_st._quad(Vector2(0.46, 0.20), Vector3(0, 0.0022, 0), _st._blob, rd).rotation.x = -PI * 0.5
	var foot := 0.007
	for x in [-0.165, 0.165]:
		for z in [-0.045, 0.045]:
			_st._mesh(Shapes.turned([[0.0085, 0.0], [0.0095, 0.002], [0.0095, foot + 0.001]], 14), dark, Vector3(x, 0, z), rd)
	# The case, and the front that is set back in it.
	const W := 0.400
	const H := 0.165
	var mid := foot + H * 0.5
	_st._mesh(Shapes.loft([[W - 0.022, H - 0.022, 0.008, 0.0500], [W - 0.022, H - 0.022, 0.008, 0.0655], [W - 0.019, H - 0.019, 0.009, 0.0675], [W - 0.006, H - 0.006, 0.015, 0.0675], [W - 0.0015, H - 0.0015, 0.017, 0.0655],
		[W, H, 0.018, 0.0620], [W, H, 0.018, -0.0640], [W - 0.004, H - 0.004, 0.017, -0.0670]], false), rosewood, Vector3(0, mid, 0), rd)
	var face := Node3D.new()  # z = 0 is the bottom of the recess
	rd.add_child(face)
	face.position = Vector3(0, mid, 0.0525)
	_st._box(Vector3(W - 0.021, H - 0.021, 0.004), Vector3(0, 0, -0.002), dark, face, 0.0)

	# The loudspeaker: cloth behind slats.
	var ls := Vector2(-0.1135, 0.0)
	_st._quad(Vector2(0.150, 0.142), Vector3(ls.x, ls.y, 0.0012), _print, face)
	_cut_to(Rect2(0, 1010, 300, 220))
	for i in 9:
		_st._box(Vector3(0.151, 0.0078, 0.0072), Vector3(ls.x, (i - 4) * 0.01590, 0.0074), rosewood, face, 0.0022)
	_st._box(Vector3(0.006, H - 0.022, 0.012), Vector3(-0.0355, 0, 0.0060), rosewood, face, 0.002)

	# The front to the right of it: the glass of the scale over a plate with the knobs and the keys.
	var x0 := 0.0780
	_st._box(Vector3(0.2210, 0.0755, 0.005), Vector3(x0, -0.0335, 0.0015), _st._mat(Color("8f866f"), 0.5), face, 0.0015)
	_st._quad(Vector2(0.2190, 0.0735), Vector3(x0, -0.0335, 0.0052), _print, face)
	_cut_to(Rect2(0, 304, 1040, 349))
	var scale := Vector2(0.2090, 0.0560)
	var sy := 0.0385
	_st._quad(scale, Vector3(x0, sy, 0.0030), _print, face)
	_cut_to(Rect2(0, 0, 1040, 279))
	_st._bezel(scale, 0.003, 0.0035, 0.0072, Vector3(x0, sy, 0), brass, face)
	_st._box(Vector3(0.0018, scale.y - 0.006, 0.0010), Vector3(x0 - 0.0015, sy, 0.0046), _st._mat(Color("b03a24"), 0.5), face, 0.0)

	for s in [-1.0, 1.0]:
		_dial_knob(Vector3(x0 + s * 0.0850, -0.0290, 0.0052), 0.9 if s > 0.0 else -1.9, brass, steel, face)
	_st._mesh(Shapes.loft([[0.1130, 0.0165, 0.002, 0.0062], [0.1130, 0.0165, 0.002, 0.0040]], true, false), dark, Vector3(x0, -0.0420, 0), face)
	for i in 5:
		var key := Vector3(x0 + (i - 2) * 0.0222, -0.0420, 0.0060 - (0.0055 if i == 4 else 0.0))  # FM is pressed
		_st._mesh(Shapes.loft([[0.0182, 0.0112, 0.0015, 0.0135], [0.0200, 0.0130, 0.0022, 0.0125], [0.0208, 0.0138, 0.0022, 0.0]], true, false), ivory, key, face)
		_st._quad(Vector2(0.0170, 0.0100), key + Vector3(0, 0, 0.0146), _print, face)
		_cut_to(Rect2(310 + i * 86, 1164, 85, 50))

	# The aerial, pulled out, in a hinge at the back, with the clip it lies in otherwise.
	var up := foot + H
	var hinge := Vector3(0.158, up, -0.045)
	_st._box(Vector3(0.026, 0.004, 0.018), hinge + Vector3(0, 0.0015, 0), steel, rd, 0.0015)
	for z in [-0.0062, 0.0062]:
		_st._box(Vector3(0.012, 0.015, 0.0028), hinge + Vector3(0, 0.0090, z), steel, rd, 0.001)
	_st._cylinder(0.0030, 0.018, hinge + Vector3(0, 0.0110, 0), brass, rd, -1.0, 10).rotation.x = PI * 0.5
	_st._box(Vector3(0.012, 0.003, 0.016), Vector3(-0.150, up + 0.001, -0.045), dark, rd, 0.001)
	for z in [-0.0062, 0.0062]:
		_st._box(Vector3(0.010, 0.009, 0.0030), Vector3(-0.150, up + 0.005, -0.045 + z), dark, rd, 0.001)
	var from := hinge + Vector3(0, 0.0110, 0)
	var way := Vector3(0.34, 1.0, -0.05).normalized()
	_st._rod(from, from + way * 0.020, 0.0046, steel, rd)
	var reach := 0.016
	for part: Array in [[0.0038, 0.100], [0.0031, 0.095], [0.0024, 0.090], [0.0017, 0.080]]:
		_st._rod(from + way * reach, from + way * (reach + part[1]), part[0], steel, rd)
		reach += part[1]
	_st._ball(0.0042, from + way * reach, steel, rd, 12)

	# The cable, over the back of the chest and down.
	_st._mesh(Shapes.tube([Vector3(-0.120, 0.030, -0.064), Vector3(-0.122, 0.022, -0.090), Vector3(-0.130, 0.0055, -0.120), Vector3(-0.142, 0.0050, -0.165), Vector3(-0.146, 0.0020, -0.194),
		Vector3(-0.147, -0.030, -0.201), Vector3(-0.147, -0.400, -0.201)], 0.0030, 4, 6), dark, Vector3.ZERO, rd)
	_st._box(Vector3(0.016, 0.012, 0.006), Vector3(-0.120, 0.030, -0.068), dark, rd, 0.001)


## A knob of dark bakelite in a metal ring, with a metal face, turned `aim` from straight up.
func _dial_knob(at: Vector3, aim: float, brass: Material, steel: Material, parent: Node3D) -> void:
	var bakelite := _st._mat(Color("2b2019"), 0.4)
	_st._mesh(Shapes.turned([[0.0205, 0.0], [0.0205, 0.0014], [0.0190, 0.0022], [0.0160, 0.0022]], 28), brass, at, parent).rotation.x = PI * 0.5
	_st._mesh(Shapes.turned([[0.0172, 0.001], [0.0172, 0.0120], [0.0166, 0.0142], [0.0150, 0.0152], [0.0128, 0.0152]], 28), bakelite, at, parent).rotation.x = PI * 0.5
	# Ribs to hold it by.
	for i in 20:
		var a := i * TAU / 20.0
		_st._box(Vector3(0.0018, 0.0026, 0.0110), at + Vector3(sin(a) * 0.0170, cos(a) * 0.0170, 0.0072), bakelite, parent, 0.0).rotation.z = -a
	_st._mesh(Shapes.turned([[0.0130, 0.0150], [0.0124, 0.0162], [0.0112, 0.0158], [0.0, 0.0150]], 28), steel, at, parent).rotation.x = PI * 0.5
	_st._box(Vector3(0.0020, 0.0060, 0.0010), at + Vector3(sin(aim), cos(aim), 0) * 0.0080 + Vector3(0, 0, 0.0162), bakelite, parent, 0.0).rotation.z = -aim


## Three books in a pile.
func _build_books(at: Vector3, n: Node3D) -> void:
	_st._quad(Vector2(0.27, 0.21), at + Vector3(0, 0.0010, 0), _st._blob, n).rotation.x = -PI * 0.5
	var y := 0.0
	# [size, turn, shift]
	for b: Array in [[Vector3(0.214, 0.031, 0.150), 0.10, Vector3.ZERO], [Vector3(0.190, 0.025, 0.128), -0.12, Vector3(0.004, 0, 0.006)], [Vector3(0.204, 0.037, 0.142), 0.04, Vector3(-0.004, 0, 0.0)]]:
		var i := int(y > 0.0) + int(y > 0.04)
		var book := Node3D.new()
		n.add_child(book)
		book.position = at + b[2] + Vector3(0, y, 0)
		book.rotation.y = b[1]
		_volume(BOOKS[i], b[0], Rect2(0, 660 + i * 114, 640, 108), book)
		y += b[0].y + 0.0004
		if i == 2:
			_cover(b[0], book)


## A book lying down with its back towards you: boards that reach past the pages, and a round back with
## its title, which is the part of the print inside `cut`.
func _volume(c: Color, d: Vector3, cut: Rect2, book: Node3D) -> void:
	var cloth := _st._mat(c)
	var paper := _st._mat(Color("bdb498"))
	var gap := _st._mat(Color("bdb498").darkened(0.3))
	for y in [0.0014, d.y - 0.0014]:
		_st._box(Vector3(d.x, 0.0028, d.z - 0.004), Vector3(0, y, -0.002), cloth, book, 0.0008)
	_st._box(Vector3(d.x - 0.008, d.y - 0.0056, d.z - 0.008), Vector3(0, d.y * 0.5, 0), paper, book, 0.0)
	for i in 4:
		_st._box(Vector3(d.x - 0.0074, 0.0006, d.z - 0.0074), Vector3(0, 0.0028 + (d.y - 0.0056) * (i + 1) / 5.0, 0), gap, book, 0.0)
	# The bands at the ends of the back, where the pages are sewn in.
	_st._box(Vector3(d.x - 0.0050, d.y - 0.0060, 0.004), Vector3(0, d.y * 0.5, d.z * 0.5 - 0.0035), _st._mat(Color("8c4a35")), book, 0.0)
	var back := func(p: Vector2, out: float) -> Vector3:
		var k := p.y * 2.0 - 1.0
		return Vector3((p.x - 0.5) * d.x, d.y * (0.5 - k * 0.5), d.z * 0.5 - 0.004 + out + 0.0075 * sqrt(1.0 - k * k * 0.92))
	_st._mesh(Shapes.printed(back.bind(0.0), Vector2i(1, 10), _st._portion(cut, PRINT)), _print, Vector3.ZERO, book)
	# The inside of it, seen at the ends.
	_st._mesh(Shapes.printed(func(p: Vector2) -> Vector3: return back.call(Vector2(1.0 - p.x, p.y), -0.0016), Vector2i(1, 10), Rect2()), cloth, Vector3.ZERO, book)
	_st._box(Vector3(d.x - 0.002, 0.0006, 0.0018), Vector3(0, d.y, d.z * 0.5 - 0.0110), _st._mat(c.darkened(0.35)), book, 0.0)


## The front of the book on top.
func _cover(d: Vector3, book: Node3D) -> void:
	# Its top is to the left, as it is the title on the back that you read.
	var place := func(p: Vector2) -> Vector3:
		return Vector3((p.y - 0.5) * (d.x - 0.004), d.y + 0.0010, d.z * 0.5 - 0.0150 - p.x * (d.z - 0.0170))
	_st._mesh(Shapes.printed(place, Vector2i(1, 1), _st._portion(Rect2(650, 660, 300, 480), PRINT)), _print, Vector3.ZERO, book)


## Makes the last thing that was built show just this part of the print (pixels).
func _cut_to(cut: Rect2) -> void:
	var part: Station.Part = _st._parts[-1]
	var uvs: PackedVector2Array = part.arrays[Mesh.ARRAY_TEX_UV]
	for i in uvs.size():
		uvs[i] = (cut.position + uvs[i] * cut.size) / Vector2(PRINT)
	part.arrays[Mesh.ARRAY_TEX_UV] = uvs


## Everything printed for the radio, the books and the runner. What is on the radio is equipment
## lettering, and isn't translated. Static, as the station draws it when this object is gone.
static func _draw_print(c: Control) -> void:
	var font := c.get_theme_default_font()
	var say := func(s: String, x: float, y: float, fs: int, col: Color) -> void:
		c.draw_string(font, Vector2(x - 150, y), s, HORIZONTAL_ALIGNMENT_CENTER, 300, fs, col)
	c.draw_rect(Rect2(Vector2.ZERO, c.size), CLOTH)

	# The scale, 1040 x 279: [name, unit, from, to, numbers, towns, height of its line]
	var cream := Color("cfc49c")
	var amber := Color("c98a4a")
	c.draw_rect(Rect2(0, 0, 1040, 290), Color("16120f"))
	for band: Array in [
		["FM", "MHz", 87.0, 105.0, [88, 90, 92, 94, 96, 98, 100, 102, 104], {}, 48],
		["SW", "m", 0.0, 7.0, [49, 41, 31, 25, 19, 16], {}, 98],
		["MW", "kHz", 520.0, 1620.0, [600, 700, 800, 900, 1000, 1200, 1400, 1600],
			{"Vigra": 625, "Stockholm": 828, "Bergen": 962, "København": 1165, "Stavanger": 1345, "Luxembourg": 1510}, 150],
		["LW", "kHz", 145.0, 285.0, [150, 170, 190, 210, 230, 250, 270], {"Tromsø": 155, "Luleå": 176, "Motala": 194, "Oslo": 219, "Kalundborg": 244, "Lahti": 267}, 226]]:
		var y: float = band[6]
		var spot := func(v: float) -> float: return remap(v, band[2], band[3], 86.0, 960.0)
		c.draw_line(Vector2(86, y), Vector2(960, y), cream, 2.0, true)
		say.call(band[0], 45, y + 9, 28, amber)
		say.call(band[1], 1000, y + 8, 20, amber)
		for i in band[4].size():
			var x: float = spot.call(i + 1.0 if band[0] == "SW" else float(band[4][i]))
			c.draw_line(Vector2(x, y - 7), Vector2(x, y + 7), cream, 3.0, true)
			say.call(str(band[4][i]), x, y - 11, 22, cream)
		for i in 45:
			var x := 96.0 + i * 19.2
			c.draw_line(Vector2(x, y), Vector2(x, y + 6), cream.darkened(0.3), 2.0, true)
		for town: String in band[5]:
			say.call(town, spot.call(float(band[5][town])), y + 29, 22, Color("b9b9a4"))
	# The light that falls on its glass.
	c.draw_colored_polygon(PackedVector2Array([Vector2(560, 0), Vector2(800, 0), Vector2(640, 290), Vector2(400, 290)]), Color(1, 0.95, 0.8, 0.05))
	c.draw_colored_polygon(PackedVector2Array([Vector2(840, 0), Vector2(890, 0), Vector2(730, 290), Vector2(680, 290)]), Color(1, 0.95, 0.8, 0.05))

	# The plate under it, 1040 x 349.
	var ink := Color("2d2519")
	c.draw_rect(Rect2(0, 296, 1040, 362), Color("9c927a"))
	c.draw_rect(Rect2(10, 314, 1020, 329), Color("5e563f"), false, 3.0)
	say.call("FJELLTONE", 520, 398, 50, ink)
	c.draw_line(Vector2(300, 414), Vector2(740, 414), Color("5e563f"), 3.0)
	say.call("VOLUME", 116, 622, 24, ink)
	say.call("TUNING", 924, 622, 24, ink)
	say.call("TRANSISTOR 4", 520, 622, 22, ink)

	# The cloth of the loudspeaker: threads over and under each other.
	c.draw_rect(Rect2(0, 1006, 304, 230), Color("6e6045"))
	for j in 37:
		for i in 50:
			var at := Vector2(i * 6, 1010 + j * 6)
			c.draw_rect(Rect2(at + Vector2(0, 1), Vector2(6, 4)) if (i + j) % 2 else Rect2(at + Vector2(1, 0), Vector2(4, 6)), Color("a8966c") if (i + j) % 2 else Color("94825b"))
	# The keys.
	c.draw_rect(Rect2(306, 1160, 440, 58), Color("c9c0a4"))
	for i in 5:
		say.call(["GRAM", "LW", "MW", "SW", "FM"][i], 352 + i * 86, 1199, 26, ink)

	# The backs of the books, 640 x 108 each, and the front of the one on top.
	var gold := Color("b99a5a")
	for i in 3:
		var y := 660.0 + i * 114.0
		c.draw_rect(Rect2(0, y - 3, 645, 114), BOOKS[i])
		for x: float in [18, 30, 606, 618]:
			c.draw_line(Vector2(x, y), Vector2(x, y + 108), gold, 4.0)
		var title: String = ["BIRDS OF THE NORTHERN COAST", "NIGHT FERRY", "THE LONG POLAR NIGHT"][i]
		c.draw_string(font, Vector2(50, y + 66), c.tr(title), HORIZONTAL_ALIGNMENT_LEFT, 410, [25, 36, 32][i], gold)
		c.draw_string(font, Vector2(470, y + 64), ["A. MYHRE", "K. SOLLI", "E. TVEIT"][i], HORIZONTAL_ALIGNMENT_RIGHT, 122, 24, gold)
	c.draw_rect(Rect2(647, 657, 306, 486), BOOKS[2])
	c.draw_rect(Rect2(666, 676, 268, 448), gold, false, 3.0)
	c.draw_multiline_string(font, Vector2(680, 750), c.tr("THE LONG POLAR NIGHT"), HORIZONTAL_ALIGNMENT_CENTER, 240, 34, -1, gold)
	# A star over a mountain.
	var ridge := PackedVector2Array([Vector2(700, 1030), Vector2(765, 945), Vector2(790, 975), Vector2(825, 920), Vector2(900, 1030)])
	c.draw_colored_polygon(ridge, BOOKS[2].lerp(gold, 0.35))
	c.draw_polyline(ridge, gold, 4.0, true)
	c.draw_line(Vector2(700, 1030), Vector2(900, 1030), gold, 4.0)
	for a in 4:
		var ray := Vector2.from_angle(a * PI * 0.25) * (22.0 if a % 2 == 0 else 11.0)
		c.draw_line(Vector2(755, 900) - ray, Vector2(755, 900) + ray, gold, 3.0, true)
	c.draw_string(font, Vector2(680, 1090), "E. TVEIT", HORIZONTAL_ALIGNMENT_CENTER, 240, 26, gold)

	# The border of the runner, 96 x 540: stepped diamonds between two stripes.
	c.draw_rect(Rect2(956, 656, 104, 548), CLOTH)
	for x: float in [962, 1044]:
		c.draw_rect(Rect2(x, 656, 10, 548), Color("7a3b30"))
	for i in 12:
		var mid := Vector2(1008, 660 + 22.5 + i * 45)
		for k in 4:
			c.draw_rect(Rect2(mid - Vector2(28 - k * 7, 5 + k * 5), Vector2(56 - k * 14, 10 + k * 10)), Color("7a3b30") if i % 2 else Color("4a5a4a"))
		c.draw_rect(Rect2(mid - Vector2(6, 5), Vector2(12, 10)), CLOTH)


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
