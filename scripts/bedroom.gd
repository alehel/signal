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
const PRINT := Vector2i(1060, 1772)  ## Pixels in the sheet for the radio and the books.
const CLOTH := Color("a3987c")       ## The runner.
const RUNNER := Vector2i(1120, 1440)  ## Pixels in the sheet for one half of it: 112 x 144 stitches of 10.
const MM := 1040.0 / 131.0           ## Pixels to a millimetre of the top of the radio, in two halves.
const SPINES := [108.0, 64.0, 82.0]   ## How high the back of each book is in the sheet, in pixels.
## The strokes of a pen for what is on the note: x and y of the points each goes through, where a letter
## is 1 high and y is 0 on the line. A 1 with a flag and a 7 with a bar, as they are written in Norway.
const PEN := {
	"N": [[0.02, 0.0, 0.03, 0.50, 0.05, 0.98], [0.05, 0.96, 0.24, 0.48, 0.46, 0.02], [0.46, 0.02, 0.48, 0.55, 0.52, 1.04]],
	"R": [[0.04, 0.98, 0.04, 0.50, 0.01, 0.0], [-0.04, 0.90, 0.20, 1.02, 0.42, 0.84, 0.30, 0.58, 0.05, 0.48], [0.14, 0.50, 0.30, 0.24, 0.52, -0.02]],
	"K": [[0.04, 1.0, 0.03, 0.50, 0.02, 0.0], [0.48, 0.98, 0.26, 0.68, 0.05, 0.44], [0.14, 0.54, 0.30, 0.26, 0.54, 0.0]],
	"P": [[0.05, 0.96, 0.04, 0.45, 0.01, -0.04], [-0.05, 0.88, 0.20, 1.03, 0.45, 0.82, 0.32, 0.54, 0.04, 0.44]],
	"0": [[0.30, 0.96, 0.08, 0.80, 0.03, 0.40, 0.20, 0.02, 0.42, 0.24, 0.45, 0.68, 0.32, 0.94, 0.20, 0.95]],
	"1": [[0.0, 0.66, 0.12, 0.80, 0.24, 1.0], [0.24, 1.0, 0.23, 0.50, 0.20, 0.0]],
	"2": [[0.03, 0.76, 0.16, 0.97, 0.38, 0.88, 0.36, 0.58, 0.18, 0.26, 0.0, 0.03], [0.0, 0.03, 0.22, 0.05, 0.50, 0.02]],
	"3": [[0.05, 0.88, 0.24, 1.0, 0.40, 0.80, 0.30, 0.60, 0.14, 0.53], [0.14, 0.53, 0.38, 0.48, 0.43, 0.22, 0.24, 0.0, 0.0, 0.10]],
	"4": [[0.20, 1.0, 0.10, 0.66, 0.0, 0.36], [0.0, 0.36, 0.24, 0.34, 0.52, 0.37], [0.36, 0.66, 0.34, 0.30, 0.31, -0.06]],
	"6": [[0.38, 0.99, 0.14, 0.72, 0.03, 0.30, 0.18, 0.0, 0.40, 0.14, 0.36, 0.42, 0.18, 0.46, 0.05, 0.28]],
	"7": [[0.0, 0.92, 0.22, 0.96, 0.48, 0.95], [0.48, 0.95, 0.30, 0.52, 0.16, -0.03], [0.12, 0.48, 0.28, 0.50, 0.46, 0.50]],
	"8": [[0.40, 0.84, 0.22, 0.99, 0.06, 0.80, 0.22, 0.54, 0.40, 0.26, 0.22, 0.0, 0.03, 0.20, 0.20, 0.50, 0.38, 0.74, 0.40, 0.88]],
	"9": [[0.40, 0.78, 0.24, 0.98, 0.04, 0.80, 0.12, 0.54, 0.32, 0.56, 0.42, 0.80], [0.42, 0.82, 0.38, 0.40, 0.24, -0.04]],
	",": [[0.09, 0.06, 0.07, -0.08, 0.0, -0.19]],
}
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
	_build_stations(Vector3(0.074, 0.8142, 0.292), n)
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


## The runner: a woven cloth with a border at each end and knotted tassels. The second half is the first
## turned round, so one drawing does for both.
func _build_runner(at: Vector3, n: Node3D) -> void:
	const HALF := Vector2(0.210, 0.270)
	var woven := _st._drawn(RUNNER, _draw_runner)
	var yarn := _st._mat(CLOTH.darkened(0.04))
	for turn in 2:
		var half := Node3D.new()
		n.add_child(half)
		half.position = at
		half.rotation.y = turn * PI
		var side := 1.0 - turn * 2.0
		# Flat under the radio, and not quite flat around it.
		var high := func(x: float, z: float) -> float:
			var u := x * side
			var v := z * side
			var loose := smoothstep(0.004, 0.055, maxf(absf(u) - 0.138, absf(v + 0.010) - 0.052))
			return 0.0023 + loose * (0.0012 + 0.0008 * sin(u * 47.0 + v * 26.0) + 0.0007 * sin(v * 61.0 - u * 19.0 + 1.0))
		var top := func(p: Vector2) -> Vector3:
			var x := (p.x - 1.0) * HALF.x
			var z := (p.y - 0.5) * HALF.y
			return Vector3(x, high.call(x, z), z)
		_st._mesh(Shapes.printed(top, Vector2i(24, 32), Rect2(0, 0, 1, 1)), woven, Vector3.ZERO, half)
		# Its edges, down to the wood.
		var end := func(p: Vector2) -> Vector3:
			var v: Vector3 = top.call(Vector2(0, p.x))
			return Vector3(v.x - 0.0004 * p.y, v.y * (1.0 - p.y), v.z)
		_st._mesh(Shapes.printed(end, Vector2i(32, 1), Rect2()), yarn, Vector3.ZERO, half)
		for s in [-1.0, 1.0]:
			var long := func(p: Vector2) -> Vector3:
				var v: Vector3 = top.call(Vector2(p.x if s > 0.0 else 1.0 - p.x, 0.5 + s * 0.5))
				return Vector3(v.x, v.y * (1.0 - p.y), v.z + s * 0.0004 * p.y)
			_st._mesh(Shapes.printed(long, Vector2i(24, 1), Rect2()), yarn, Vector3.ZERO, half)
		# The tassels: the ends of the threads, knotted together and fallen as they like.
		for i in 36:
			var z := (i - 17.5) * 0.0075
			var knot := Vector3(-HALF.x - 0.0032, 0.0021, z + 0.0005 * sin(i * 5.1 + turn))
			_st._rod(Vector3(-HALF.x + 0.0010, high.call(-HALF.x, z) - 0.0006, z), knot, 0.0011, yarn, half)
			_st._ball(0.0019, knot, yarn, half, 8)
			var lean := 0.22 * sin(i * 2.3 + turn * 1.7)
			for k in 4:
				var out := lean + (k - 1.5) * 0.15 + 0.05 * sin(i * 3.7 + k * 2.1)
				var far := 0.0165 + 0.0020 * sin(i * 1.9 + k * 4.3)
				var tip := knot + Vector3(-cos(out) * far, -0.0014, sin(out) * far)
				var bend := knot.lerp(tip, 0.5) + Vector3(0, -0.0004, 0.0012 * sin(i * 4.1 + k * 1.3))
				_st._mesh(Shapes.tube([knot, bend, tip], 0.0006, 2, 4), yarn, Vector3.ZERO, half)


## The radio: a Tandberg Portable 43, as it was made in Oslo in the seventies. A case of teak with slats
## in front, and everything you turn and press on the top, where the scale is too.
func _build_radio(at: Vector3, n: Node3D) -> void:
	const W := 0.270
	const D := 0.080
	const FOOT := 0.003
	const WOOD := 0.165  # where the case ends and the metal begins
	const TOP := 0.180
	var teak := _q._wood[2].duplicate() as StandardMaterial3D
	teak.albedo_color = Color("835a3a")
	var upright := _q._wood[1].duplicate() as StandardMaterial3D
	upright.albedo_color = Color("775033")
	var black := _st._mat(Color("17171a"), 0.45)
	var deep := _st._mat(Color("0d0c0b"))
	var metal := _st._mat(Color("b2b2ac"), 0.35)
	var steel := _st._mat(Color("b4b8ba"), 0.25)
	var rd := Node3D.new()
	n.add_child(rd)
	rd.position = at
	rd.rotation.y = 0.09
	_st._quad(Vector2(0.330, 0.140), Vector3(0, 0.0022, 0), _st._blob, rd).rotation.x = -PI * 0.5
	_st._box(Vector3(W - 0.012, 0.006, D - 0.012), Vector3(0, 0.003, 0), black, rd, 0.001)

	# The case, with the opening for the slats.
	var hole := Rect2(-0.124, 0.023, 0.248, 0.107)
	var mid := (FOOT + WOOD) * 0.5
	var h := WOOD - FOOT
	var low := hole.get_center().y - mid
	var f := D * 0.5
	_st._mesh(Shapes.loft([[hole.size.x, hole.size.y, 0.003, f - 0.0070, low], [hole.size.x, hole.size.y, 0.003, f - 0.0005, low], [hole.size.x + 0.001, hole.size.y + 0.001, 0.0035, f, low],
		[W - 0.006, h - 0.006, 0.002, f, 0.0], [W - 0.0018, h - 0.0018, 0.003, f - 0.0012, 0.0], [W, h, 0.0035, f - 0.0040, 0.0],
		[W, h, 0.0035, 0.0040 - f, 0.0], [W - 0.0018, h - 0.0018, 0.003, 0.0012 - f, 0.0], [W - 0.006, h - 0.006, 0.002, -f, 0.0]], false), teak, Vector3(0, mid, 0), rd)
	_st._quad(hole.size, Vector3(0, hole.get_center().y, f - 0.0068), deep, rd)
	for i in 40:
		_st._box(Vector3(0.0036, hole.size.y, 0.0050), Vector3((i - 19.5) * 0.0062, hole.get_center().y, f - 0.0040), upright, rd, 0.0005)
	_st._box(Vector3(0.0620, 0.0056, 0.0016), Vector3(0.0800, 0.1450, f + 0.0006), black, rd, 0.0005)
	_st._quad(Vector2(0.0612, 0.0050), Vector3(0.0800, 0.1450, f + 0.0016), _print, rd)
	_cut_to(Rect2(0, 582, 612, 50))

	# The top: brushed metal between two black ends, with the scale under glass in front.
	var high := TOP - WOOD
	_st._box(Vector3(W - 0.004, 0.002, D - 0.001), Vector3(0, WOOD, 0), deep, rd, 0.0)
	_st._box(Vector3(W - 0.006, high - 0.0006, D + 0.0010), Vector3(0, WOOD + high * 0.5 + 0.0003, 0), metal, rd, 0.0014)
	for s in [-1.0, 1.0]:
		_st._box(Vector3(0.0034, high + 0.0002, D + 0.0020), Vector3(s * (W * 0.5 - 0.0015), WOOD + high * 0.5 + 0.0005, 0), black, rd, 0.0012)
	const LONG := 0.262
	var glass := Rect2(-LONG * 0.5, -0.0035, LONG, 0.0360)
	var plate := Rect2(-LONG * 0.5, -0.0395, LONG, 0.0325)
	_st._box(Vector3(LONG, 0.0012, glass.size.y), Vector3(0, TOP + 0.0002, glass.get_center().y), black, rd, 0.0004)
	_st._box(Vector3(LONG, 0.0006, 0.0011), Vector3(0, TOP, -0.0056), deep, rd, 0.0)
	# Printed in two halves, a left and a right, so that the small letters are sharp.
	for part: Array in [[glass, 0.0010, 0.0, 290.0], [plate, 0.0002, 1246.0, 1510.0]]:
		var r: Rect2 = part[0]
		for i in 2:
			_st._quad(Vector2(LONG * 0.5, r.size.y), Vector3((i - 0.5) * LONG * 0.5, TOP + part[1], r.get_center().y), _print, rd).rotation.x = -PI * 0.5
			_cut_to(Rect2(0, part[2 + i], 1040, r.size.y * MM * 1000.0))
	# What it is tuned to.
	_st._box(Vector3(0.0022, 0.0004, 0.0036), Vector3(-0.0040, TOP + 0.0012, 0.0010), _st._mat(Color("b03a24"), 0.5), rd, 0.0)
	_st._box(Vector3(0.0014, 0.0004, 0.0200), Vector3(0.0120, TOP + 0.0012, 0.0180), _st._mat(Color("7c2c1e"), 0.5), rd, 0.0)

	# [x, z, where it points, if it has a mark]
	for k: Array in [[-0.1130, 0.0135, -1.6], [-0.0930, -0.0185, -1.3], [-0.0730, -0.0185, -1.1], [0.0800, -0.0185, INF], [0.1110, -0.0185, INF]]:
		_ribbed_knob(Vector3(k[0], TOP + 0.0004, k[1]), k[2], black, rd)
	for i in 7:
		var x := -0.0460 + i * 0.0150
		_st._box(Vector3(0.0138, 0.0008, 0.0138), Vector3(x, TOP + 0.0002, -0.0165), deep, rd, 0.0)
		var up := 0.0032 if i == 5 else 0.0078  # FM is pressed
		_st._mesh(Shapes.keycap(Vector2(0.0126, 0.0126), Vector2(0.0110, 0.0110), Vector2.ZERO, up, 0.0011), black, Vector3(x, TOP, -0.0165), rd)

	# The straps down its sides, and the handle that turns on them.
	for s in [-1.0, 1.0]:
		_st._box(Vector3(0.0016, 0.1620, 0.0130), Vector3(s * (W * 0.5 + 0.0006), 0.0810, 0), metal, rd, 0.0005)
	# Leaning back, clear of the knobs.
	var handle := Node3D.new()
	rd.add_child(handle)
	handle.position = Vector3(0, 0.1500, 0)
	handle.rotation.x = -0.85
	const REACH := 0.0620
	const BEND := 0.0130
	var side := W * 0.5 + 0.0026
	for s in [-1.0, 1.0]:
		var path: Array[Vector2] = [Vector2(side, 0.0)]
		for i in 7:
			var a := i / 6.0 * PI * 0.5
			path.append(Vector2(side - BEND + cos(a) * BEND, REACH - BEND + sin(a) * BEND))
		path.append(Vector2(0.095, REACH))
		for i in path.size() - 1:
			var a := path[i]
			var b := path[i + 1]
			var along := b - a
			_st._box(Vector3(0.0022, along.length() + 0.0006, 0.0130), Vector3(s * (a.x + b.x) * 0.5, (a.y + b.y) * 0.5, 0), metal, handle, 0.0004).rotation.z = -s * atan2(along.x, along.y)
		var pivot := Vector3(s * (side - 0.0011), 0, 0)
		for ring: Array in [[0.0065, 0.0022, metal], [0.0052, 0.0036, black], [0.0030, 0.0042, steel]]:
			_st._mesh(Shapes.turned([[ring[0], 0.0], [ring[0], ring[1] - 0.0004], [ring[0] - 0.0004, ring[1]], [0.0, ring[1]]], 20), ring[2], pivot, handle).rotation.z = -s * PI * 0.5
	_st._box(Vector3(0.2140, 0.0070, 0.0170), Vector3(0, REACH, 0), black, handle, 0.0018)
	for i in 5:
		_st._box(Vector3(0.2136, 0.0016, 0.0018), Vector3(0, REACH + 0.0038, (i - 2) * 0.0033), black, handle, 0.0005)

	# The sockets on the left side: a DIN plug for a tape recorder, a loudspeaker and an aerial.
	var out := -W * 0.5
	_st._box(Vector3(0.0012, 0.0370, 0.0260), Vector3(out - 0.0002, 0.0370, -0.0205), black, rd, 0.0004)
	for hole_at: Array in [[0.0470, -0.0170, 0.0058], [0.0350, -0.0170, 0.0022], [0.0250, -0.0270, 0.0032], [0.0250, -0.0150, 0.0018]]:
		var spot := Vector3(out - 0.0006, hole_at[0], hole_at[1])
		_st._mesh(Shapes.turned([[hole_at[2] + 0.0008, 0.0], [hole_at[2] + 0.0008, 0.0007], [hole_at[2], 0.0007], [hole_at[2], 0.0004]], 16), black, spot, rd).rotation.z = PI * 0.5
		_st._mesh(Shapes.turned([[hole_at[2], 0.0004], [0.0, 0.0004]], 16), deep, spot, rd).rotation.z = PI * 0.5

	# The aerial, pulled out.
	var from := Vector3(-0.1130, TOP, -0.0185)
	_st._mesh(Shapes.turned([[0.0078, 0.0], [0.0078, 0.0010], [0.0066, 0.0020], [0.0056, 0.0050], [0.0048, 0.0070], [0.0, 0.0070]], 20), steel, from, rd)
	var way := Vector3(-0.13, 1.0, -0.02).normalized()
	var reach := 0.004
	for part: Array in [[0.0030, 0.105], [0.0024, 0.095], [0.0018, 0.090], [0.0013, 0.080]]:
		_st._rod(from + way * reach, from + way * (reach + part[1]), part[0], steel, rd)
		reach += part[1]
	_st._rod(from + way * reach, from + way * (reach + 0.011), 0.0038, steel, rd)

	# The cable, from the back of it, over the edge of the chest and down.
	_st._box(Vector3(0.022, 0.014, 0.008), Vector3(0, 0.0340, -0.0430), black, rd, 0.002)
	_st._mesh(Shapes.tube([Vector3(0.0, 0.0340, -0.046), Vector3(-0.004, 0.0300, -0.066), Vector3(-0.030, 0.0065, -0.092), Vector3(-0.080, 0.0050, -0.120), Vector3(-0.125, 0.0045, -0.165), Vector3(-0.138, 0.0035, -0.190),
		Vector3(-0.141, 0.0010, -0.201), Vector3(-0.142, -0.008, -0.2075), Vector3(-0.142, -0.030, -0.2080), Vector3(-0.142, -0.400, -0.2080)], 0.0026, 4, 6), black, Vector3.ZERO, rd)


## A black knob with ribs all round and a metal face, standing up. `aim` is where its mark points, from
## straight back; the two for tuning go round and round, and have none.
func _ribbed_knob(at: Vector3, aim: float, black: Material, parent: Node3D) -> void:
	_st._mesh(Shapes.turned([[0.0040, 0.0], [0.0040, 0.0020], [0.0084, 0.0020], [0.0084, 0.0126], [0.0078, 0.0134], [0.0068, 0.0134], [0.0068, 0.0126]], 24), black, at, parent)
	for i in 28:
		var a := i * TAU / 28.0
		_st._box(Vector3(0.0009, 0.0098, 0.0012), at + Vector3(sin(a) * 0.0085, 0.0073, cos(a) * 0.0085), black, parent, 0.0).rotation.y = a
	_st._mesh(Shapes.turned([[0.0068, 0.0127], [0.0, 0.0129]], 24), _st._mat(Color("aba591"), 0.4), at, parent)
	if is_finite(aim):
		_st._box(Vector3(0.0014, 0.0010, 0.0046), at + Vector3(sin(aim) * 0.0046, 0.0130, -cos(aim) * 0.0046), black, parent, 0.0).rotation.y = -aim


## Where the stations are on FM, on a sheet from a squared pad that has been folded once.
func _build_stations(at: Vector3, n: Node3D) -> void:
	const SIZE := Vector2(0.084, 0.108)
	var note := Node3D.new()
	n.add_child(note)
	note.position = at
	note.rotation.y = 0.13
	_st._quad(SIZE + Vector2(0.014, 0.014), Vector3(0, 0.0004, 0), _st._blob, note).rotation.x = -PI * 0.5
	# It rises a little to the fold across the middle, and at the corner furthest away.
	var lift := func(x: float, y: float) -> float:
		return 0.0009 + 0.0022 * exp(-absf(y - 0.04) * 5.0) + 0.0045 * pow(maxf(0.0, (x + y) * 0.5 - 0.35) / 0.65, 2.0)
	_st._mesh(Shapes.sheet(SIZE, Rect2(0, 0, 1, 1), lift, 14), _st._drawn(Vector2i(504, 648), _draw_stations), Vector3.ZERO, note).rotation.x = -PI * 0.5


## Three books in a pile.
func _build_books(at: Vector3, n: Node3D) -> void:
	_st._quad(Vector2(0.27, 0.21), at + Vector3(0, 0.0010, 0), _st._blob, n).rotation.x = -PI * 0.5
	var y := 0.0
	# [size, turn, shift]
	for b: Array in [[Vector3(0.214, 0.041, 0.150), 0.10, Vector3.ZERO], [Vector3(0.190, 0.021, 0.128), -0.05, Vector3(0.004, 0, 0.012)], [Vector3(0.202, 0.027, 0.138), 0.04, Vector3(-0.004, 0, 0.0)]]:
		var i := int(y > 0.0) + int(y > 0.05)
		var book := Node3D.new()
		n.add_child(book)
		book.position = at + b[2] + Vector3(0, y, 0)
		book.rotation.y = b[1]
		_volume(BOOKS[i], b[0], Rect2(0, 660 + i * 114, 640, SPINES[i]), book)
		y += b[0].y + 0.0004
		if i == 2:
			_cover(b[0], book)


## A book lying down with its back towards you: boards that reach past the pages, and a round back with
## its title, which is the part of the print inside `cut`.
func _volume(c: Color, d: Vector3, cut: Rect2, book: Node3D) -> void:
	var cloth := _st._mat(c)
	for y in [0.0014, d.y - 0.0014]:
		_st._box(Vector3(d.x, 0.0028, d.z - 0.004), Vector3(0, y, -0.002), cloth, book, 0.0008)
	# The pages: hollow along the front edge, and round at the back where they are sewn in. Not all of
	# the sections were cut quite alike.
	var tall := d.y - 0.0056
	var level := func(k: float) -> float: return 0.0028 + tall * (1.0 - k)  # 0 at the top, 1 at the bottom
	var sewn := func(y: float) -> float:
		var k := y / d.y * 2.0 - 1.0
		return d.z * 0.5 - 0.0062 + 0.0075 * sqrt(1.0 - k * k * 0.92)
	var hollow := func(y: float) -> float:
		var k := (y - 0.0028) / tall * 2.0 - 1.0
		return -d.z * 0.5 + 0.0035 + 0.0045 * (1.0 - k * k)
	var uneven := func(y: float) -> float: return 0.00025 * sin(y * 2600.0) + 0.0002 * sin(y * 1100.0 + d.x * 90.0)
	var leaves := _st._portion(Rect2(0, 1010, 640, tall * 5600.0), PRINT)
	for s in [-1.0, 1.0]:
		var trimmed := func(p: Vector2) -> Vector3:
			var y: float = level.call(p.y)
			return Vector3(s * (d.x * 0.5 - 0.0040 + uneven.call(y)), y, lerpf(hollow.call(y), sewn.call(y), p.x if s < 0.0 else 1.0 - p.x))
		_st._mesh(Shapes.printed(trimmed, Vector2i(6, 14), leaves), _print, Vector3.ZERO, book)
		# The band at the end of the back, over the threads.
		var band := []
		for i in 7:
			var y: float = level.call(0.04 + 0.92 * i / 6.0)
			band.append(Vector3(s * (d.x * 0.5 - 0.0040), y, sewn.call(y) - 0.0002))
		_st._mesh(Shapes.tube(band, 0.0009, 1, 6), _st._mat(Color("8c4a35")), Vector3.ZERO, book)
	var front := func(p: Vector2) -> Vector3:
		var y: float = level.call(p.y)
		return Vector3((0.5 - p.x) * (d.x - 0.0080), y, hollow.call(y) + 0.5 * uneven.call(y))
	_st._mesh(Shapes.printed(front, Vector2i(1, 14), leaves), _print, Vector3.ZERO, book)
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


## Everything printed for the radio and the books. What is on the radio is equipment
## lettering, and isn't translated. Static, as the station draws it when this object is gone.
static func _draw_print(c: Control) -> void:
	var font := c.get_theme_default_font()
	var say := func(s: String, x: float, y: float, fs: int, col: Color) -> void:
		c.draw_string(font, Vector2(x - 150, y), s, HORIZONTAL_ALIGNMENT_CENTER, 300, fs, col)
	c.draw_rect(Rect2(Vector2.ZERO, c.size), CLOTH)

	_draw_radio(c)

	# The backs of the books, 640 x 108 each, and the front of the one on top.
	var gold := Color("b99a5a")
	for i in 3:
		var y := 660.0 + i * 114.0
		c.draw_rect(Rect2(0, y - 3, 645, 114), BOOKS[i])
		for x: float in [18, 30, 606, 618]:
			c.draw_line(Vector2(x, y), Vector2(x, y + 108), gold, 4.0)
		# Named as they are on the shelf at home, whatever language the game is in.
		var middle: float = y + SPINES[i] * 0.5
		c.draw_string(font, Vector2(50, middle + [11, 10, 11][i]), ["KRISTIN LAVRANSDATTER", "SULT", "PEER GYNT"][i], HORIZONTAL_ALIGNMENT_LEFT, 370, [28, 28, 32][i], gold)
		c.draw_string(font, Vector2(400, middle + 8), ["SIGRID UNDSET", "KNUT HAMSUN", "HENRIK IBSEN"][i], HORIZONTAL_ALIGNMENT_RIGHT, 192, 22, gold)
	c.draw_rect(Rect2(647, 657, 306, 486), BOOKS[2])
	c.draw_rect(Rect2(666, 676, 268, 448), gold, false, 3.0)
	c.draw_string(font, Vector2(670, 762), "PEER GYNT", HORIZONTAL_ALIGNMENT_CENTER, 260, 44, gold)
	c.draw_line(Vector2(760, 786), Vector2(840, 786), gold, 3.0)
	c.draw_string(font, Vector2(670, 818), "ET DRAMATISK DIGT", HORIZONTAL_ALIGNMENT_CENTER, 260, 20, gold)
	# A star over a mountain.
	var ridge := PackedVector2Array([Vector2(700, 1030), Vector2(765, 945), Vector2(790, 975), Vector2(825, 920), Vector2(900, 1030)])
	c.draw_colored_polygon(ridge, BOOKS[2].lerp(gold, 0.35))
	c.draw_polyline(ridge, gold, 4.0, true)
	c.draw_line(Vector2(700, 1030), Vector2(900, 1030), gold, 4.0)
	for a in 4:
		var ray := Vector2.from_angle(a * PI * 0.25) * (22.0 if a % 2 == 0 else 11.0)
		c.draw_line(Vector2(755, 900) - ray, Vector2(755, 900) + ray, gold, 3.0, true)
	c.draw_string(font, Vector2(680, 1090), "HENRIK IBSEN", HORIZONTAL_ALIGNMENT_CENTER, 240, 26, gold)

	# The edges of the pages: thin lines, darker between the sections that are sewn together.
	var rng := RandomNumberGenerator.new()
	rng.seed = 1867
	c.draw_rect(Rect2(0, 1004, 644, 236), Color("c0b594"))
	for i in 118:
		var y := 1005.0 + i * 2.0
		var shade := rng.randf_range(0.02, 0.24) + (0.24 if i % 9 == 0 else 0.0)
		c.draw_line(Vector2(0, y), Vector2(644, y), Color(0.30, 0.22, 0.11, shade), 1.0)
	for i in 420:  # single leaves that stand out a little, or lie a little deeper
		var from := Vector2(rng.randf_range(-100, 600), 1005.0 + rng.randi_range(0, 232))
		c.draw_line(from, Vector2(minf(from.x + rng.randf_range(60, 320), 644), from.y), Color(0.96, 0.90, 0.74, 0.30) if i % 2 else Color(0.28, 0.20, 0.10, 0.26), 1.0)


## The note with the stations: what NRK and P4 sent on in Tromsø, some ten kilometres away. P2 is from
## NRK's own list of February 1995. The others are from lists of 2001 to 2003, the oldest that were
## found, by NRK, P4 and Norkring, who ran the transmitters. Names and numbers, so nothing to translate.
static func _draw_stations(c: Control) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color("d6cfb8"))
	for i in range(1, 28):  # squares of 4 mm
		c.draw_line(Vector2(i * 24, 0), Vector2(i * 24, 648), Color(0.36, 0.46, 0.56, 0.26), 1.5)
		c.draw_line(Vector2(0, i * 24), Vector2(504, i * 24), Color(0.36, 0.46, 0.56, 0.26), 1.5)
	c.draw_rect(Rect2(0, 306, 504, 5), Color(0.25, 0.20, 0.12, 0.20))
	c.draw_rect(Rect2(0, 311, 504, 4), Color(1.0, 0.97, 0.88, 0.35))
	# [name, where it begins, the number, where that begins], each line as straight as it happened to be
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	for line: Array in [["NRK P1", Vector2(50, 122), "91,2", 322], ["NRK P2", Vector2(43, 244), "87,6", 333], ["NRK P3", Vector2(54, 392), "102,6", 312], ["P4", Vector2(47, 518), "104,0", 319]]:
		var slope := rng.randf_range(-0.055, -0.015)
		_pen(c, line[0], line[1], 58.0, slope, rng)
		_pen(c, line[2], Vector2(line[3], line[1].y + slope * (line[3] - line[1].x) + rng.randf_range(-5, 5)), 60.0, slope, rng)


## Writes with a ballpoint pen from `at`, the left end of the line: every letter is drawn afresh from
## the strokes in PEN, so that no two are the same.
static func _pen(c: Control, s: String, at: Vector2, tall: float, slope: float, rng: RandomNumberGenerator) -> void:
	var ink := Color("2a3a70")
	var x := at.x
	for letter in s:
		if letter == " ":
			x += tall * rng.randf_range(0.30, 0.42)
			continue
		var size := tall * rng.randf_range(0.90, 1.08)
		var lean := rng.randf_range(0.10, 0.24)
		var foot := at.y + slope * (x - at.x) + rng.randf_range(-2.5, 2.5)
		var right := 0.0
		for stroke: Array in PEN[letter]:
			var points: Array[Vector2] = []
			for k in stroke.size() / 2:
				var q := Vector2(stroke[k * 2], stroke[k * 2 + 1]) + Vector2(rng.randf_range(-0.028, 0.028), rng.randf_range(-0.028, 0.028))
				right = maxf(right, q.x)
				points.append(Vector2(x + (q.x + q.y * lean) * size, foot - q.y * size))
			# Round through the points. The pen presses hardest in the middle of a stroke.
			var last := points[0]
			var steps := (points.size() - 1) * 8
			for i in steps + 1:
				var k := mini(i / 8, points.size() - 2)
				var to := points[k].cubic_interpolate(points[k + 1], points[maxi(k - 1, 0)], points[mini(k + 2, points.size() - 1)], (i - k * 8) / 8.0)
				var wide := 3.4 + 1.5 * sin(PI * clampf(float(i) / steps, 0.08, 0.92))
				c.draw_line(last, to, ink, wide, true)
				c.draw_circle(to, wide * 0.5, ink, true, -1.0, true)
				last = to
		x += (right + rng.randf_range(0.14, 0.22)) * size


## One half of the runner, with its end to the left: eight-petalled stars between rows of teeth.
static func _draw_runner(c: Control) -> void:
	var red := Color("7a3b30")
	var green := Color("4a5a4a")
	var gold := Color("94753c")
	c.draw_rect(Rect2(Vector2.ZERO, c.size), CLOTH)
	var stitch := func(x: int, y: int, col: Color, wide := 1, tall := 1) -> void:
		c.draw_rect(Rect2(x * 10, y * 10, wide * 10, tall * 10), col)
	# Small diamonds in the cloth itself, hardly darker than the rest.
	var faint := CLOTH.darkened(0.13)
	for j in 18:
		for i in 9:
			var x := 45 + i * 8 + (j % 2) * 4
			for d: Vector2i in [Vector2i(0, -1), Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, 1)]:
				stitch.call(x + d.x, 4 + j * 8 + d.y, faint)
	# The border, from the end inwards.
	for stripe: Array in [[4, 2, red], [7, 1, gold], [38, 1, gold], [40, 2, red]]:
		stitch.call(stripe[0], 0, stripe[2], stripe[1], 144)
	for j in 144:
		var tooth := 1 + absi(j % 8 - 4)  # 1 to 5
		stitch.call(9, j, green, tooth - 1)
		stitch.call(37 - tooth + 1, j, green, tooth - 1)
	for star in 9:
		var mid := Vector2i(23, star * 16 + 8)
		var col := red if star % 2 == 0 else green
		for a in range(2, 8):
			for b in range(maxi(1, a - 4), mini(a - 1, 4) + 1):
				for sx in [-1, 1]:
					for sy in [-1, 1]:
						stitch.call(mid.x + sx * a, mid.y + sy * b, col)
						stitch.call(mid.x + sx * b, mid.y + sy * a, col)
		stitch.call(mid.x, mid.y, gold)
		# A cross between two stars; the one at the edge is cut by the hem.
		for d: Vector2i in [Vector2i(0, 0), Vector2i(0, -1), Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, 1)]:
			stitch.call(mid.x + d.x, mid.y + 8 + d.y, gold)
	# The hem along the sides, folded over and sewn down, and the last row at the end.
	for y in [0, 1410]:
		var seam := 32.0 if y == 0 else 1408.0
		c.draw_line(Vector2(0, seam), Vector2(1120, seam), Color(0.10, 0.07, 0.03, 0.30), 4.0)
		for i in 56:
			c.draw_line(Vector2(i * 20 + 4, seam - signf(seam - 700.0) * -7.0), Vector2(i * 20 + 14, seam - signf(seam - 700.0) * -7.0), CLOTH.lightened(0.25), 3.0)
	for i in 144:
		c.draw_line(Vector2(3, i * 10 + 1), Vector2(16, i * 10 + 8), CLOTH.darkened(0.28), 3.0)

	# The threads, over and under each other, each a little thicker or thinner than the next. It is kept
	# with the sheet, which is drawn after this returns.
	const CELL := 5
	const COUNT := 48
	var weave := Image.create(CELL * COUNT, CELL * COUNT, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1971
	var across := []
	var down := []
	for i in COUNT:
		across.append(rng.randf_range(-0.045, 0.045))
		down.append(rng.randf_range(-0.045, 0.045))
	for y in CELL * COUNT:
		for x in CELL * COUNT:
			var i := x / CELL
			var j := y / CELL
			var over := (i + j) % 2 == 0
			var k := absf(((y if over else x) % CELL) - 2.0) / 2.0  # 0 in the middle of the thread, 1 at its edge
			var light: float = 0.07 - 0.34 * k * k + (across[j] if over else down[i]) - (0.0 if over else 0.07)
			weave.set_pixel(x, y, Color(1.0, 0.92, 0.76, light) if light > 0.0 else Color(0.09, 0.06, 0.03, -light))
	var texture := ImageTexture.create_from_image(weave)
	c.set_meta("weave", texture)
	c.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	c.draw_texture_rect(texture, Rect2(Vector2.ZERO, c.size), true)


## The lettering of the radio, read off a real one. Places are in millimetres from the back left corner
## of each plate; both are drawn twice, once for each half.
static func _draw_radio(c: Control) -> void:
	var font := c.get_theme_default_font()
	var white := Color("c4c0b0")
	var glow := Color("a39878")  # the strips that the numbers are on
	var ink := Color("201d18")
	for half in 2:
		var from := Vector2(-131.0 * half, 0.0)
		# `side` is 0 to begin at the place, and 0.5 to have it in the middle.
		var say := func(s: String, x: float, y: float, fs: int, col: Color, origin: Vector2, side := 0.5) -> void:
			var wide := font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			c.draw_string(font, (origin + Vector2(x, y)) * MM + Vector2(-wide * side, fs * 0.36), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
		var bar := func(r: Rect2, col: Color, origin: Vector2) -> void:
			c.draw_rect(Rect2((origin + r.position) * MM, r.size * MM), col)
		var frame := func(r: Rect2, origin: Vector2) -> void:
			c.draw_rect(Rect2((origin + r.position) * MM, r.size * MM), white.darkened(0.15), false, 2.0)

		# The glass, 262 x 36.
		var o := from + Vector2(0, 290.0 * half / MM)
		c.draw_rect(Rect2(0, 290 * half, 1060, 288), Color("121113"))
		for r: Rect2 in [Rect2(1.5, 2.5, 29, 31), Rect2(31.5, 2.5, 199.5, 31), Rect2(232, 2.5, 28.5, 31)]:
			frame.call(r, o)
		say.call("VOLUME", 20, 5.6, 17, white, o)
		for y: float in [10.6, 15.0, 24.6]:
			bar.call(Rect2(31.5, y, 199.5, 0.2), white.darkened(0.15), o)
		# [name, unit, y, size of the numbers, what is written on it]
		for band: Array in [
			["FM", "MHz", 4.9, 23, {"88": 53.5, "90": 74.0, "92": 87.0, "94": 99.6, "96": 111.0, "98": 121.5, "100": 133.5, "102": 145.0, "104": 158.5, "106": 176.5, "108": 205.0}],
			["S", "MHz", 12.8, 19, {"6": 47.0, "7": 75.0, "8": 95.0, "10": 122.7, "12": 146.0, "14": 164.6, "16": 184.6, "18": 204.6}],
			["M", "kHz", 22.3, 19, {"550": 54.6, "600": 72.7, "700": 97.3, "800": 114.6, "1000": 138.0, "1200": 164.2, "1400": 186.0, "1600": 208.8}],
			["L", "kHz", 30.0, 19, {"160": 59.0, "180": 89.0, "200": 111.5, "220": 132.3, "240": 156.5, "260": 191.5}]]:
			bar.call(Rect2(39.5, band[2] - 1.45, 179.5, 2.9), glow, o)
			say.call(band[0], 35.5, band[2], 21, white, o)
			say.call(band[1], 225, band[2], 17, white, o)
			for number: String in band[4]:
				say.call(number, band[4][number], band[2], band[3], ink, o)
		for metres: Array in [["49m", 53.5], ["41m", 81.0], ["31m", 116.5], ["25m", 139.0], ["19m", 177.7], ["16m", 198.0]]:
			say.call(metres[0], metres[1], 12.9, 11, ink, o)
		# Fine tuning on short wave.
		say.call("ΔS", 35.5, 8.6, 13, white, o)
		for i in 11:
			say.call(str(absi(i - 5)), 51.0 + i * 15.86, 8.6, 13, white, o)
		var towns := {
			17.0: {"BEROMÜNST.": 44.6, "WIEN": 65.0, "VIGRA": 80.0, "BODØ": 91.5, "HILVERSUM": 104.0, "PARIS": 122.0, "HAMBURG": 134.5, "NORW.": 151.0, "MÜNCH.": 162.0, "STAVANG.": 174.5, "LUXEMB.": 189.0, "LANGENB.": 204.5},
			19.3: {"BUDAPEST": 48.5, "SUNDSV.": 67.5, "BBC 3": 82.0, "BBC 4": 93.5, "STOCKH.": 107.5, "NORWAY": 124.0, "GÖTEBORG": 138.5, "HÖRBY": 158.0, "BBC W": 173.0, "SKIVE": 188.0, "FREDRIKST.": 202.5},
			26.6: {"TROMSØ": 49.6, "ALLOUIS": 65.4, "SAAR": 81.5, "MOTALA": 92.5, "BBC 2": 110.0, "OSLO": 130.4, "LUXEMB.": 146.5, "KALUNDB.": 162.5, "LAHTI": 179.0, "BERLIN E.": 197.3}}
		for y: float in towns:
			for town: String in towns[y]:
				bar.call(Rect2(towns[y][town], y - 0.5, 1.6, 1.0), glow, o)
				say.call(town, towns[y][town] + 2.2, y, 13, white, o, 0.0)
		c.draw_set_transform((o + Vector2(246.2, 14.5)) * MM, 0.0, Vector2(1.45, 1.0))
		c.draw_string(font, Vector2(-100, 7), "TANDBERG", HORIZONTAL_ALIGNMENT_CENTER, 200, 21, white)
		c.draw_set_transform(Vector2.ZERO)
		say.call("PORTABLE 43", 246.2, 20.0, 17, white, o)

		# The metal behind it, 262 x 32.5.
		o = from + Vector2(0, (1246.0 + 264.0 * half) / MM)
		c.draw_rect(Rect2(0, 1243 + 264 * half, 1060, 261), Color("b2b2ac"))
		var rng := RandomNumberGenerator.new()
		rng.seed = 43 + half
		for i in 150:
			var y := 1245.0 + 264.0 * half + rng.randf() * 256.0
			var x := rng.randf_range(-300, 1000)
			c.draw_line(Vector2(x, y), Vector2(x + rng.randf_range(200, 700), y), Color("a5a59f") if i % 2 else Color("bbbbb5"), 1.0)
		for label: Array in [["FM-S ANT", 18.0], ["BASS", 38.0], ["TREBLE", 58.0], ["OFF", 85.0], ["L", 100.0], ["M", 115.0], ["ANT", 130.0], ["S", 145.0], ["FM", 160.0], ["AFC", 175.0], ["L-M-S", 211.0], ["FM-ΔS", 242.0]]:
			say.call(label[0], label[1], 7.0, 19, ink, o)
		say.call("OFF", 175, 10.0, 14, ink, o)
		say.call("PHONO", 152.5, 10.0, 14, ink, o)
		for s in [-1.0, 1.0]:
			bar.call(Rect2(152.5 + s * 6.4 - 1.5, 10.0, 3.0, 0.2), ink, o)

	# The badge on the front, 612 x 50.
	c.draw_rect(Rect2(0, 578, 640, 60), Color("121113"))
	c.draw_set_transform(Vector2(306, 607), 0.0, Vector2(1.75, 1.0))
	for bold in 2:
		c.draw_string(font, Vector2(-170 + bold, 14), "T A N D B E R G", HORIZONTAL_ALIGNMENT_CENTER, 340, 40, Color("c2c4c4"))
	c.draw_set_transform(Vector2.ZERO)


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
