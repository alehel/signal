class_name Wardrobe
extends RefCounted
## A wardrobe of stained pine, with panelled doors over a drawer. The right door has been left ajar.
## Its back is to the wall, at z = 0.

const W := 1.0   ## The wardrobe, without its mouldings.
const D := 0.53
const PANELS: Array[Vector2] = [Vector2(0.445, 0.800), Vector2(0.876, 1.722)]  ## Where the panels in it begin and end.

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var brass := _ws._mat(Color("a98a4a"), 0.3)
	var inside := _ws._mat(Color("2a1d14"), 0.9)
	var across := _ws._pine(n, Vector3.RIGHT)
	var up := _ws._pine(n, Vector3.UP)
	var back := _ws._pine(n, Vector3.BACK)  # its grain runs from the front to the back

	# The sides, of which only the left can be seen, and the frame round the doors and the drawer.
	var side := Node3D.new()
	n.add_child(side)
	side.position = Vector3(-W * 0.5, 0, 0.254)
	side.rotation.y = -PI * 0.5
	_panelled(0.507, Vector2(0.10, 1.88), PANELS, back, up, side, 0.0)
	_ws._box(Vector3(0.022, 1.78, 0.507), Vector3(W * 0.5 - 0.011, 0.99, 0.254), up, n, 0.0)
	for s in [-1.0, 1.0]:
		_ws._mesh(Shapes.loft([[0.041, 1.776, 0.0, D], [0.045, 1.78, 0.0, D - 0.002], [0.045, 1.78, 0.0, D - 0.0225]]), up, Vector3(s * 0.4775, 0.99, 0), n)
		_ws._box(Vector3(0.002, 1.50, 0.480), Vector3(s * 0.4755, 1.12, 0.260), inside, n, 0.0)
	for y: Vector2 in [Vector2(0.100, 0.126), Vector2(0.310, 0.340), Vector2(1.800, 1.880)]:
		_ws._box(Vector3(0.910, y.y - y.x, 0.022), Vector3(0, (y.x + y.y) * 0.5, D - 0.011), across, n, 0.002)
	_ws._box(Vector3(0.95, 1.77, 0.010), Vector3(0, 0.99, 0.012), inside, n, 0.0)
	_ws._box(Vector3(0.95, 0.002, 0.49), Vector3(0, 0.3645, 0.262), inside, n, 0.0)
	_ws._box(Vector3(0.95, 0.230, 0.002), Vector3(0, 0.220, D - 0.030), inside, n, 0.0)

	# A cornice, a moulding between the doors and the drawer, and one over the feet.
	_tier([[0.037, 1.960], [0.040, 1.957], [0.040, 1.941], [0.037, 1.938], [0.034, 1.938], [0.033, 1.931], [0.029, 1.923], [0.021, 1.916],
		[0.014, 1.908], [0.011, 1.898], [0.010, 1.891], [0.006, 1.891], [0.006, 1.881], [0.002, 1.877]], across, n)
	_tier([[0.002, 0.363], [0.007, 0.360], [0.012, 0.354], [0.013, 0.349], [0.012, 0.344], [0.006, 0.341], [0.006, 0.336], [0.002, 0.333]], across, n)
	_tier([[0.002, 0.122], [0.006, 0.117], [0.012, 0.113], [0.012, 0.096], [0.002, 0.096]], across, n)
	_foot_board(W + 0.020, Vector3(0, 0, D + 0.010), 0.0, across, n)
	for s in [-1.0, 1.0]:
		_foot_board(D + 0.009, Vector3(s * (W * 0.5 + 0.010), 0, (D + 0.009) * 0.5), s * PI * 0.5, back, n)

	for s in [-1.0, 1.0]:
		var leaf := Node3D.new()
		n.add_child(leaf)
		leaf.position = Vector3(s * 0.455, 0, D)
		leaf.rotation.y = 0.30 if s > 0.0 else 0.0
		var door := Node3D.new()
		leaf.add_child(door)
		door.position.x = -s * 0.2275
		_panelled(0.4505, Vector2(0.368, 1.797), PANELS, across, up, door)
		_build_knob(Vector3(-s * 0.419, 1.075, 0.0), leaf)
		# The knuckles of the hinges: three to each, with a ball at either end.
		for y: float in [0.50, 1.08, 1.66]:
			_ws._mesh(Shapes.turned([[0.0, -0.043], [0.004, -0.041], [0.004, -0.037], [0.0065, -0.035], [0.0065, -0.013], [0.0045, -0.012], [0.0065, -0.011],
				[0.0065, 0.011], [0.0045, 0.012], [0.0065, 0.013], [0.0065, 0.035], [0.004, 0.037], [0.004, 0.041], [0.0, 0.043]], 10), brass, Vector3(s * 0.4555, y, D + 0.003), n)
		if s > 0.0:
			# The strip that covers the gap, and the lock.
			_ws._mesh(Shapes.moulding(PackedVector2Array([Vector2(0.0, -0.011), Vector2(0.005, -0.010), Vector2(0.008, -0.005), Vector2(0.008, 0.005),
				Vector2(0.005, 0.010), Vector2(0.0, 0.011)]), 1.425), up, Vector3(-0.4555, 1.0825, 0.0005), leaf).rotation.z = PI * 0.5
			_build_key(Vector3(-0.419, 0.985, 0.0), leaf)

	# The drawer, which never goes in straight.
	var drawer := Node3D.new()
	n.add_child(drawer)
	drawer.position = Vector3(0, 0.218, D)
	drawer.rotation.y = -0.012
	_ws._mesh(Shapes.loft([[0.838, 0.112, 0.002, 0.004], [0.844, 0.118, 0.002, 0.001], [0.872, 0.146, 0.002, -0.004], [0.874, 0.148, 0.002, 0.000],
		[0.900, 0.174, 0.002, 0.000], [0.904, 0.178, 0.002, -0.002], [0.904, 0.178, 0.002, -0.022]]), across, Vector3(0, 0, 0.007), drawer)
	for x: float in [-0.25, 0.25]:
		_build_bail(Vector3(x, 0.008, 0.011), drawer)

	_hang_clothes(n)
	_ws._quad(Vector2(1.16, 0.72), Vector3(0, 0.0042, 0.30), _ws._blob, n).rotation.x = -PI * 0.5


## A frame with a raised panel in each of its openings, facing +Z. `tall` is where it begins and
## ends, and `openings` the same for each panel. Without a `bevel` the joints don't show, which on the
## side of the wardrobe caught the light as dotted lines.
func _panelled(wide: float, tall: Vector2, openings: Array[Vector2], across: Material, up: Material, parent: Node3D, bevel := 0.002) -> void:
	const STILE := 0.068
	const THICK := 0.022
	for s in [-1.0, 1.0]:
		_ws._box(Vector3(STILE, tall.y - tall.x, THICK), Vector3(s * (wide - STILE) * 0.5, (tall.x + tall.y) * 0.5, -THICK * 0.5), up, parent, bevel)
	var from := tall.x
	var w := wide - STILE * 2.0
	for o: Vector2 in openings + [Vector2(tall.y, 0.0)]:
		_ws._box(Vector3(w, o.x - from, THICK), Vector3(0, (from + o.x) * 0.5, -THICK * 0.5), across, parent, bevel)
		from = o.y
	for o in openings:
		var h := o.y - o.x
		var at := Vector3(0, (o.x + o.y) * 0.5, 0)
		# The panel slopes down to its edges from a flat field.
		_ws._mesh(Shapes.loft([[w - 0.100, h - 0.100, 0.001, -0.004], [w - 0.104, h - 0.104, 0.001, -0.007], [w - 0.030, h - 0.030, 0.001, -0.015],
			[w, h, 0.001, -0.015], [w, h, 0.001, -0.019]]), up, at, parent)
		# The moulding that holds it: mitred, and a little proud of the frame.
		_ws._mesh(Shapes.loft([[w - 0.030, h - 0.030, 0.0, -0.015], [w - 0.028, h - 0.028, 0.0, -0.007], [w - 0.020, h - 0.020, 0.0, -0.004], [w - 0.012, h - 0.012, 0.0, 0.002],
			[w - 0.005, h - 0.005, 0.0, 0.005], [w + 0.005, h + 0.005, 0.0, 0.005], [w + 0.010, h + 0.010, 0.0, -0.001]], false, false), _ws._mat(Color("70472d"), 0.5), at, parent)


## A moulding round the front and the sides of the wardrobe. `edges` lists how far it stands out and
## at what height, from the top down.
func _tier(edges: Array, m: Material, parent: Node3D) -> void:
	var rings := []
	for e: Array in edges:
		rings.append([W + e[0] * 2.0, D + e[0], 0.001, e[1], -(D + e[0]) * 0.5])
	_ws._mesh(Shapes.loft(rings), m, Vector3.ZERO, parent).rotation.x = -PI * 0.5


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
	_ws._mesh(Shapes.grid(rows), m, Vector3.ZERO, n).rotation.x = PI * 0.5


## A turned brass knob on its rose, facing +Z.
func _build_knob(at: Vector3, parent: Node3D) -> void:
	_ws._mesh(Shapes.turned([[0.017, 0.0], [0.017, 0.002], [0.014, 0.004], [0.007, 0.005], [0.006, 0.012], [0.008, 0.016], [0.0135, 0.020], [0.0155, 0.025],
		[0.0140, 0.030], [0.008, 0.0335], [0.0, 0.0345]], 18), _ws._mat(Color("a98a4a"), 0.3), at, parent).rotation.x = PI * 0.5


## An oval plate with a keyhole, and the key in it with a tassel on.
func _build_key(at: Vector3, parent: Node3D) -> void:
	var n := Node3D.new()
	parent.add_child(n)
	n.position = at
	var brass := _ws._mat(Color("a98a4a"), 0.3)
	var steel := _ws._mat(Color("8d8a7e"), 0.3)
	var wool := _ws._mat(Color("6e2c26"))
	_ws._mesh(Shapes.loft([[0.022, 0.050, 0.0109, 0.0030], [0.026, 0.054, 0.0129, 0.0018], [0.026, 0.054, 0.0129, 0.0]], true, false), brass, Vector3.ZERO, n)
	_ws._box(Vector3(0.0035, 0.016, 0.001), Vector3(0, -0.006, 0.0031), _ws._mat(Color("1d1510")), n, 0.0)
	for y in [-0.020, 0.020]:
		_ws._mesh(Shapes.lathe([[0.0022, 0.0], [0.0, 0.0012]], 8), steel, Vector3(0, y, 0.0030), n).rotation.x = PI * 0.5
	_ws._mesh(Shapes.turned([[0.0032, 0.0], [0.0032, 0.020], [0.0050, 0.021], [0.0050, 0.024], [0.0032, 0.025], [0.0028, 0.030]], 10), steel, Vector3(0, 0.002, 0.002), n).rotation.x = PI * 0.5
	var bow := []
	for i in 13:
		bow.append(Vector3(0, 0.002 + sin(i * TAU / 12.0) * 0.012, 0.041 - cos(i * TAU / 12.0) * 0.010))
	_ws._mesh(Shapes.tube(bow, 0.0022, 1, 6), steel, Vector3.ZERO, n)
	_ws._mesh(Shapes.tube([Vector3(0.002, -0.004, 0.046), Vector3(0.001, -0.020, 0.044), Vector3(0, -0.040, 0.040)], 0.0013, 3, 5), wool, Vector3.ZERO, n)
	_ws._mesh(Shapes.turned([[0.0075, -0.044], [0.0070, -0.030], [0.0045, -0.014], [0.0032, -0.011], [0.0052, -0.008], [0.0050, -0.002], [0.0, 0.0]], 10), wool, Vector3(0, -0.038, 0.040), n)


## A drop handle: two roses with a bent bar hanging between them.
func _build_bail(at: Vector3, parent: Node3D) -> void:
	var brass := _ws._mat(Color("a98a4a"), 0.3)
	for s in [-1.0, 1.0]:
		_ws._mesh(Shapes.turned([[0.0125, 0.0], [0.0125, 0.002], [0.0095, 0.004], [0.005, 0.005], [0.005, 0.012], [0.0065, 0.014], [0.005, 0.018], [0.0, 0.019]], 14), brass, at + Vector3(s * 0.040, 0, 0), parent).rotation.x = PI * 0.5
	_ws._mesh(Shapes.tube([Vector3(-0.034, 0, 0.012), Vector3(-0.044, -0.004, 0.013), Vector3(-0.043, -0.020, 0.013), Vector3(-0.026, -0.029, 0.012), Vector3(0, -0.027, 0.012),
		Vector3(0.026, -0.029, 0.012), Vector3(0.043, -0.020, 0.013), Vector3(0.044, -0.004, 0.013), Vector3(0.034, 0, 0.012)], 0.0030, 3, 6), brass, at, parent)


## What hangs behind the door that is ajar, on a rail, and what stands under it.
func _hang_clothes(n: Node3D) -> void:
	var steel := _ws._mat(Color("8d8a7e"), 0.3)
	const RAIL := Vector3(0, 1.735, 0.265)
	_ws._rod(RAIL + Vector3(-0.474, 0, 0), RAIL + Vector3(0.474, 0, 0), 0.011, steel, n)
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
		_ws._mesh(Shapes.loft(rings, true, true, true), _ws._mat(g[0]), Vector3.ZERO, one).rotation.x = -PI * 0.5
		_ws._mesh(Shapes.tube([Vector3(0, 1.640, 0), Vector3(0, 1.700, 0), Vector3(0, 1.722, 0.014), Vector3(0, 1.746, 0.012), Vector3(0, 1.750, -0.004), Vector3(0, 1.738, -0.015)], 0.0022, 2, 5), steel, Vector3.ZERO, one)
		x += g[1] + 0.022
	_ws._box(Vector3(0.20, 0.115, 0.32), Vector3(0.16, 0.424, 0.26), _ws._mat(Color("4a4438"), 0.9), n, 0.002)
	_ws._box(Vector3(0.206, 0.030, 0.326), Vector3(0.16, 0.468, 0.26), _ws._mat(Color("38332a"), 0.9), n, 0.002)
