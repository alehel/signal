class_name Lounge
extends RefCounted
## The back of the control room, where the night shift waits: a worn sofa, a corner for coffee,
## a bookcase, and photos on the walls. The table for charts is in quarters.gd.
##
## Built with the station's own functions, as the other rooms are. What stands on the floor needs a
## line in FURNITURE in floor_plan.gd.

const SOFA_AT := 2.90      ## The middle of it along the left wall, as z on the map.
const SOFA_WIDE := 1.80
const COFFEE_AT := 4.24    ## The cupboard with the coffee machine, on the same wall.
const BOOKS_AT := 3.20     ## The bookcase, on the right wall.
const BOOKS_SIZE := Vector3(0.90, 1.72, 0.29)

var _st: Station


func _init(station: Station) -> void:
	_st = station


func build() -> void:
	var left: float = FloorPlan.ROOMS.control.position.x
	var right: float = FloorPlan.ROOMS.control.end.x
	var back: float = FloorPlan.ROOMS.control.end.y
	_build_sofa(_st._on_wall(Vector3(left, 0, SOFA_AT), PI * 0.5))
	_build_coffee(_st._on_wall(Vector3(left, 0, COFFEE_AT), PI * 0.5))
	_build_bookcase(_st._on_wall(Vector3(right, 0, BOOKS_AT), -PI * 0.5))
	var radiator := _st._on_wall(Vector3(-0.03, 0, back), PI)
	radiator.scale.x = 0.85
	_st._build_radiator(radiator)

	Photos.hang(_st, "jupiter", 1.20, _st._mat(Color("26282b"), 0.4), _st._on_wall(Vector3(left, 1.62, SOFA_AT), PI * 0.5))
	var wood := _st._mat(Color("7d5a3a"), 0.5)
	Photos.hang(_st, "m83", 0.54, wood, _st._on_wall(Vector3(1.64, 1.60, back), PI))
	Photos.hang(_st, "m27", 0.54, wood, _st._on_wall(Vector3(0.96, 1.60, back), PI))


# --- the sofa ---

## It has been slept on more than sat on: the seats sag, and one arm has been patched.
func _build_sofa(n: Node3D) -> void:
	var cloth := _st._grained(Color("80603f"), "speck", 5.0)
	var under := _st._grained(Color("634a31"), "speck", 5.0)
	var foot := _st._mat(Color("38281c"), 0.6)
	var arm := SOFA_WIDE * 0.5 - 0.09
	var inner := SOFA_WIDE - 0.36
	for x in [-0.80, 0.80]:
		for z in [0.10, 0.76]:
			_st._cylinder(0.018, 0.09, Vector3(x, 0.045, z), foot, n, 0.026, 14)
	_st._box(Vector3(inner + 0.06, 0.21, 0.76), Vector3(0, 0.195, 0.43), under, n, 0.012)
	_st._mesh(Shapes.loft([[SOFA_WIDE - 0.20, 0.68, 0.07, 0.205], [SOFA_WIDE - 0.17, 0.71, 0.085, 0.18], [SOFA_WIDE - 0.17, 0.71, 0.085, 0.05], [SOFA_WIDE - 0.20, 0.68, 0.07, 0.03]], true, true, true),
		cloth, Vector3(0, 0.455, 0), n)
	for side in [-1.0, 1.0]:
		_st._mesh(Shapes.loft([[0.130, 0.460, 0.055, 0.862], [0.160, 0.490, 0.068, 0.856], [0.176, 0.506, 0.076, 0.838], [0.180, 0.510, 0.078, 0.80], [0.180, 0.510, 0.078, 0.05], [0.160, 0.490, 0.068, 0.03]], true, true, true),
			cloth, Vector3(side * arm, 0.345, 0), n)

	# Two seats and two cushions for your back. The one by the lamp side is where everybody sits.
	for i in 2:
		var x := (i - 0.5) * inner * 0.5
		var worn: float = [0.040, 0.022][i]
		var sag := func(v: Vector3) -> Vector3:
			var up := smoothstep(0.03, 0.12, v.z)
			var hollow := exp(-pow(v.x / 0.21, 2.0) - pow((v.y - 0.02) / 0.19, 2.0))
			return Vector3(v.x, v.y, v.z - up * worn * hollow + up * (0.004 * sin(v.x * 27.0 + v.y * 11.0 + i) + 0.003 * sin(v.x * 13.0 - v.y * 31.0)))
		_cushion(Vector2(inner * 0.5 - 0.006, 0.66), 0.155, sag, cloth, Vector3(x, 0.295, 0.515), Vector3(-PI * 0.5, 0, 0), n)
		var slump := func(v: Vector3) -> Vector3:
			var up := smoothstep(0.03, 0.12, v.z)
			return Vector3(v.x, v.y - 0.014 * up * (1.0 - pow(v.x / 0.36, 2.0)), v.z - up * 0.7 * worn * exp(-pow(v.x / 0.20, 2.0) - pow((v.y - 0.06) / 0.13, 2.0)) + up * 0.004 * sin(v.x * 23.0 - v.y * 17.0 + i * 2.0))
		_cushion(Vector2(inner * 0.5 - 0.010, 0.44), 0.150, slump, cloth, Vector3(x, 0.655, 0.185), Vector3(-0.16, 0, [0.012, -0.018][i]), n)

	# The patch, on the front of an arm, with its stitches.
	var patch := Node3D.new()
	n.add_child(patch)
	patch.position = Vector3(-arm, 0.39, 0.8625)
	patch.rotation.z = 0.09
	_st._box(Vector3(0.088, 0.110, 0.003), Vector3.ZERO, _st._grained(Color("5a6a72"), "speck", 6.0), patch, 0.001)
	var thread := _st._mat(Color("d8c9a4"))
	for side in [-1.0, 1.0]:
		for i in 6:
			_st._box(Vector3(0.010, 0.0018, 0.0012), Vector3(side * 0.043, -0.045 + i * 0.018, 0.0016), thread, patch, 0.0)
		for i in 5:
			_st._box(Vector3(0.0018, 0.010, 0.0012), Vector3(-0.034 + i * 0.017, side * 0.054, 0.0016), thread, patch, 0.0)

	# A blanket thrown over the back, and a cushion in the corner.
	_build_blanket(Vector3(0.40, 0, 0), n)
	var plain := func(v: Vector3) -> Vector3: return v
	_cushion(Vector2(0.36, 0.36), 0.12, plain, _st._grained(Color("3f5f63"), "speck", 5.0), Vector3(-0.53, 0.605, 0.375), Vector3(-0.34, 0.30, 0.16), n)
	_st._book(Color("38506b"), Vector3(0.125, 0.020, 0.185), Vector3(0.10, 0.444, 0.66), 0.5, n)
	_st._shadow(Vector2(1.10, SOFA_WIDE + 0.22), Vector3(FloorPlan.ROOMS.control.position.x + 0.44, 0.0024 - Station.TOP, SOFA_AT))


## Something stuffed, `thick` in the middle, facing +Z.
func _cushion(dims: Vector2, thick: float, bend: Callable, m: Material, at: Vector3, turn: Vector3, parent: Node3D) -> void:
	var half := minf(dims.x, dims.y) * 0.5
	var profile := []
	for q in [[0.92, 1.0], [0.76, 0.995], [0.60, 0.985], [0.45, 0.965], [0.31, 0.925], [0.19, 0.86], [0.10, 0.76], [0.03, 0.62], [0.0, 0.46], [0.02, 0.24], [0.08, 0.08], [0.3, 0.0]]:
		profile.append([q[0] * half, q[1] * thick])
	_st._mesh(Shapes.cushion(dims, 0.06, profile, bend), m, at, parent).rotation = turn


## Striped wool: from behind the back of the sofa, over it, and down on the cushion.
func _build_blanket(at: Vector3, n: Node3D) -> void:
	var path := [Vector2(0.018, 0.60), Vector2(0.018, 0.74), Vector2(0.030, 0.815), Vector2(0.075, 0.838), Vector2(0.150, 0.850), Vector2(0.215, 0.885), Vector2(0.285, 0.895),
		Vector2(0.345, 0.850), Vector2(0.372, 0.770), Vector2(0.382, 0.680), Vector2(0.385, 0.590), Vector2(0.390, 0.525)]
	const COLS := 26
	const WIDE := 0.50
	var wool := [_st._grained(Color("b9aa88"), "carpet", 5.0), _st._grained(Color("8a3b2c"), "carpet", 5.0)]
	var point := func(i: int, j: int) -> Vector3:
		var u := float(i) / COLS - 0.5
		var hang := smoothstep(5.0, 11.0, j)
		var fold := (0.004 + 0.009 * hang) * sin(u * 34.0 + j * 0.12)
		var skew := 0.05 * hang * u + 0.035 * hang
		return at + Vector3(u * WIDE + skew, path[j].y - 0.03 * hang * sin(u * 3.0 + 0.6), path[j].x + 0.006 + fold)
	# Each stripe is a piece of its own, along the whole length.
	for part: Array in [[0, 3, 0], [3, 6, 1], [6, 8, 0], [8, 9, 1], [9, 17, 0], [17, 18, 1], [18, 20, 0], [20, 23, 1], [23, 26, 0]]:
		var rows: Array[PackedVector3Array] = []
		for j in path.size():
			var row := PackedVector3Array()
			for i in range(part[0], part[1] + 1):
				row.append(point.call(i, j))
			rows.append(row)
		_st._mesh(Shapes.grid(rows, 0.2), wool[part[2]], Vector3.ZERO, n)
	var yarn := _st._mat(Color("b9aa88"))
	for i in COLS * 2:
		var end: Vector3 = (point.call(i / 2, path.size() - 1) as Vector3).lerp(point.call(i / 2 + 1, path.size() - 1), 0.5 * (i % 2) + 0.2)
		_st._rod(end, end + Vector3(0.004 * sin(i * 2.3), -0.034, 0.003), 0.0016, yarn, n)


# --- coffee ---

const TOP_AT := 0.86                      ## The worktop, above the floor.
const LAMINATE := Color("8b8673")
const COFFEE_SHEET := Vector2i(1024, 704) ## All that is printed on the things there, 4 pixels to a millimetre or so.
const JUG := [[0.0520, 0.003], [0.0580, 0.014], [0.0605, 0.030], [0.0606, 0.048], [0.0600, 0.062], [0.0580, 0.080], [0.0535, 0.099], [0.0470, 0.118]]
const JUG_FULL := 0.062                   ## How high the coffee stands in it.


func _build_coffee(n: Node3D) -> void:
	const W := 0.66
	const D := 0.42
	_build_cupboard(W, D, n)
	var sheet := _st._drawn(COFFEE_SHEET, _draw_coffee_sheet.bind(_st))  # static, as this object is gone by the time it is drawn
	sheet.roughness = 0.5
	_build_brewer(Vector3(0.165, TOP_AT, 0.165), sheet, n)

	# Its cable, to a socket on the wall.
	var black := _st._mat(Station.BLACK, 0.4)
	_st._socket(Vector3(-0.10, 1.06, 0.0), n)
	_st._mesh(Shapes.lathe([[0.0165, 0.0], [0.0175, 0.003], [0.017, 0.012], [0.012, 0.018], [0.0, 0.019]], 20), black, Vector3(-0.10, 1.06, 0.010), n).rotation.x = PI * 0.5
	_st._mesh(Shapes.tube([Vector3(-0.10, 1.05, 0.024), Vector3(-0.096, 1.02, 0.028), Vector3(-0.070, 0.95, 0.028), Vector3(-0.040, 0.885, 0.030), Vector3(-0.005, TOP_AT + 0.004, 0.040),
		Vector3(0.035, TOP_AT + 0.004, 0.052), Vector3(0.060, TOP_AT + 0.014, 0.090)], 0.0035, 5), _st._mat(Station.BLACK, 0.6), Vector3.ZERO, n)

	_build_coffee_tin(Vector3(-0.272, TOP_AT, 0.090), sheet, n)
	_build_filters(Vector3(-0.157, TOP_AT, 0.046), sheet, n)
	_build_sugar(Vector3(-0.158, TOP_AT, 0.150), sheet, n)

	# Three mugs, no two alike. One was left with a mouthful in it.
	_mug(Vector3(-0.274, TOP_AT, 0.228), 2.5, Color("9c7a44"), 0.0, n)
	for band: Array in [[0.0640, 0.0720], [0.0520, 0.0560]]:
		_st._mesh(Shapes.turned([[0.0390, band[0]], [0.0393, band[0] + 0.0004], [0.0393, band[1] - 0.0004], [0.0390, band[1]]], 32), _st._mat(Color("4b2c1a"), 0.4), Vector3(-0.274, TOP_AT, 0.228), n)
	var night := Vector3(-0.168, TOP_AT, 0.290)
	_mug(night, -0.35, Color("d2cdbb"), 0.0, n)
	_st._mesh(Shapes.printed(_around([[0.0393, 0.0], [0.0393, 0.1]], 1.42, 1.10, 0.0290, 0.0720), Vector2i(10, 10), _coffee_cut(COFFEE_PRINTS.badge), true), sheet, night, n)
	_mug(Vector3(-0.040, TOP_AT, 0.340), 0.5, Color("3f6478"), 0.046, n)
	_stain(Vector3(-0.262, TOP_AT + 0.0016, 0.350), n)

	# A spoon that has been used, on a saucer.
	var dish := Vector3(0.100, TOP_AT, 0.352)
	var china := _st._mat(Color("d2cdbb"), 0.4)
	_st._mesh(Shapes.turned([[0.030, 0.0], [0.034, 0.002], [0.056, 0.0105], [0.0585, 0.0120], [0.0585, 0.0132], [0.0570, 0.0136], [0.0540, 0.0124], [0.0330, 0.0056], [0.0250, 0.0050], [0.0235, 0.0040], [0.0, 0.0040]], 36), china, dish, n)
	_st._mesh(Shapes.turned([[0.0552, 0.01325], [0.0530, 0.01235]], 36), _st._mat(Color("3f6478"), 0.4), dish + Vector3(0, 0.0003, 0), n)
	_spoon(dish + Vector3(-0.006, 0.0090, 0.002), 0.42, n)


## The place of `cut` (pixels) on the sheet, as fractions.
func _coffee_cut(cut: Rect2) -> Rect2:
	return Rect2(cut.position / Vector2(COFFEE_SHEET), cut.size / Vector2(COFFEE_SHEET))


## Something of a rounded shape that stands up: a loft whose sections go from the top down, with
## their depth for a height, and how high they are for a z.
func _standing(sections: Array, m: Material, at: Vector3, parent: Node3D, bottom := false, soft := false) -> void:
	_st._mesh(Shapes.loft(sections, true, bottom, soft), m, at, parent).rotation.x = -PI * 0.5


## For Shapes.printed: around something turned, whose `profile` is [radius, y] going up. The middle
## of the print is at the angle `mid`, where a quarter of a turn is straight ahead, and is `span` wide.
func _around(profile: Array, mid: float, span: float, low: float, high: float) -> Callable:
	return func(p: Vector2) -> Vector3:
		var a := mid - (p.x - 0.5) * span
		var y := lerpf(high, low, p.y)
		var r: float = profile[-1][0]
		for k in range(profile.size() - 1, 0, -1):
			if y <= profile[k][1]:
				r = remap(y, profile[k - 1][1], profile[k][1], profile[k - 1][0], profile[k][0])
		return Vector3(cos(a) * r, y, sin(a) * r)


## The shade under something on the worktop.
func _grounded(dims: Vector2, at: Vector3, n: Node3D) -> void:
	_st._quad(dims, Vector3(at.x, TOP_AT + 0.0010, at.z), _st._blob, n).rotation.x = -PI * 0.5


## White laminate on chipboard, with a strip of teak along the edges of the top.
func _build_cupboard(w: float, d: float, n: Node3D) -> void:
	var paint := _st._mat(Color("b5ab8d"), 0.5)
	var front := _st._mat(Color("c4bb9f"), 0.5)
	var dark := _st._mat(Color("201f1b"), 0.6)
	var steel := _st._mat(Color("a4a6a6"), 0.25)
	var laminate := _st._mat(LAMINATE, 0.4)
	var teak := _st._mat(Color("7d5030"), 0.5)
	const UP := 0.085
	var high := TOP_AT - 0.034 - UP
	_st._box(Vector3(w - 0.04, UP, d - 0.08), Vector3(0, UP * 0.5, (d - 0.08) * 0.5), dark, n, 0.0)
	_st._box(Vector3(w, high, d - 0.032), Vector3(0, UP + high * 0.5, (d - 0.032) * 0.5), paint, n, 0.002)
	_st._box(Vector3(w - 0.030, high - 0.030, 0.002), Vector3(0, UP + high * 0.5, d - 0.0320), dark, n, 0.0)
	_st._shadow(Vector2(d + 0.20, w + 0.18), Vector3(FloorPlan.ROOMS.control.position.x + d * 0.5, 0.0024 - Station.TOP, COFFEE_AT))

	# The top, and a low splashback along the wall.
	_st._box(Vector3(w + 0.012, 0.030, d + 0.014), Vector3(0, TOP_AT - 0.015, (d + 0.014) * 0.5), laminate, n, 0.001)
	_st._box(Vector3(w + 0.020, 0.0275, 0.005), Vector3(0, TOP_AT - 0.0153, d + 0.0165), teak, n, 0.0012)
	for side in [-1.0, 1.0]:
		_st._box(Vector3(0.005, 0.0275, d + 0.014), Vector3(side * (w + 0.016) * 0.5, TOP_AT - 0.0153, (d + 0.014) * 0.5), teak, n, 0.0012)
	_st._box(Vector3(w + 0.012, 0.090, 0.012), Vector3(0, TOP_AT + 0.045, 0.006), laminate, n, 0.001)
	_st._box(Vector3(w + 0.012, 0.006, 0.015), Vector3(0, TOP_AT + 0.093, 0.0075), teak, n, 0.0012)

	# Two doors on barrel hinges. The right one no longer shuts all the way.
	var wide := w * 0.5 - 0.0060
	for side in [-1.0, 1.0]:
		var hinge := Vector3(side * (w * 0.5 + 0.0020), 0, d - 0.0300)
		var door := Node3D.new()
		n.add_child(door)
		door.position = hinge
		door.rotation.y = 0.045 if side > 0.0 else 0.0
		_st._mesh(Shapes.loft([[wide - 0.005, high - 0.011, 0.002, 0.0205], [wide, high - 0.006, 0.004, 0.0185], [wide, high - 0.006, 0.004, 0.0020]]), front,
			Vector3(-side * (wide * 0.5 + 0.0035), UP + high * 0.5, 0), door)
		for y in [0.17, 0.74]:
			for k in 3:
				_st._cylinder(0.0045, 0.0150, Vector3(0, y + (k - 1) * 0.0160, 0.0040), steel, door, -1.0, 10)
			_st._cylinder(0.0030, 0.0540, Vector3(0, y, 0.0040), steel, door, -1.0, 8)
		# The handle is a bow of steel on two feet.
		var bow := Vector3(-side * (wide - 0.085), 0.752, 0.0205)
		_st._mesh(Shapes.tube([Vector3(-0.048, 0, 0), Vector3(-0.048, 0, 0.014), Vector3(-0.043, 0, 0.023), Vector3(-0.032, 0, 0.027), Vector3(0.032, 0, 0.027), Vector3(0.043, 0, 0.023),
			Vector3(0.048, 0, 0.014), Vector3(0.048, 0, 0)], 0.0045, 3, 8), steel, bow, door)
		for x in [-0.048, 0.048]:
			_st._mesh(Shapes.lathe([[0.0085, 0.0], [0.0085, 0.0015], [0.0060, 0.0035], [0.0, 0.0035]], 14), steel, bow + Vector3(x, 0, 0), door).rotation.x = PI * 0.5
		if side < 0.0:
			_build_dish_cloth(bow + Vector3(-0.002, 0, 0.027), door)


## Checked cotton, folded over the bar of a handle at `at` and gathered there.
func _build_dish_cloth(at: Vector3, parent: Node3D) -> void:
	const COLS := 30
	# From behind the bar, over it, and down in front.
	var path := [Vector2(-0.0100, -0.135), Vector2(-0.0105, -0.070), Vector2(-0.0090, -0.012), Vector2(-0.0062, 0.0030), Vector2(0.0, 0.0066), Vector2(0.0062, 0.0030), Vector2(0.0095, -0.012)]
	for k in 17:
		path.append(Vector2(0.0110 + 0.0003 * k, -0.026 - k * 0.0145))
	var rows: Array[PackedVector3Array] = []
	for j in path.size():
		var row := PackedVector3Array()
		var hang := smoothstep(0.0, -0.20, path[j].y)
		for i in COLS + 1:
			var u := float(i) / COLS - 0.5
			var fold := (0.0010 + 0.0065 * hang) * sin(u * 19.0 + 0.8 + 0.9 * hang) + 0.0022 * hang * sin(u * 41.0)
			row.append(at + Vector3(u * lerpf(0.066, 0.138, pow(hang, 0.7)) - 0.006 * hang, path[j].y + 0.012 * hang * u, path[j].x + (fold if j > 4 else 0.0) + 0.004 * hang))
		rows.append(row)
	var cloth := Shapes.grid(rows, 0.2)
	# The checks are in the colours of the points, six to each square of the grid.
	var colors := PackedColorArray()
	for j in path.size() - 1:
		for i in COLS:
			var lines := int(i in [3, 4, 6, 23, 25, 26]) + int(j in [17, 18, 20, 3, 5])
			for v in 6:
				colors.append([Color("c9c5b4"), Color("5f7f94"), Color("35566e")][lines])
	cloth[Mesh.ARRAY_COLOR] = colors
	_st._mesh(cloth, _st._mat(Color.WHITE), Vector3.ZERO, parent)


## A filter machine of the kind that every workplace had: a tower of aluminium with the water on
## top, a loose holder for the filter, and a jug that is kept warm.
func _build_brewer(at: Vector3, sheet: StandardMaterial3D, n: Node3D) -> void:
	var m := Node3D.new()
	n.add_child(m)
	m.position = at
	m.rotation.y = 0.05
	var metal := _st._mat(Color("b4b2a6"), 0.4)
	var black := _st._mat(Color("26282b"), 0.4)
	var gap := _st._mat(Color("101113"))
	var steel := _st._mat(Color("a4a6a6"), 0.25)
	const TOWER := -0.085  # the middle of the tower, and that of the jug
	const POT := 0.060
	_grounded(Vector2(0.40, 0.27), at, n)
	# The base, on a black foot, with a seam round it.
	_standing([[0.273, 0.153, 0.028, 0.006], [0.273, 0.153, 0.028, 0.0]], gap, Vector3.ZERO, m)
	_standing([[0.281, 0.161, 0.028, 0.0370], [0.286, 0.166, 0.031, 0.0358], [0.289, 0.169, 0.033, 0.0325], [0.289, 0.169, 0.033, 0.0125]], metal, Vector3.ZERO, m)
	_standing([[0.289, 0.169, 0.033, 0.0105], [0.287, 0.167, 0.032, 0.0040]], black, Vector3.ZERO, m, true)
	_standing([[0.284, 0.164, 0.030, 0.0126], [0.284, 0.164, 0.030, 0.0100]], gap, Vector3.ZERO, m)
	# The hot plate, sunk in a ring.
	_st._mesh(Shapes.turned([[0.0655, 0.0368], [0.0650, 0.0400], [0.0630, 0.0408], [0.0610, 0.0400], [0.0605, 0.0385]], 36), steel, Vector3(POT, 0, 0), m)
	_st._mesh(Shapes.turned([[0.0605, 0.0385], [0.0585, 0.0410], [0.0, 0.0415]], 36), black, Vector3(POT, 0, 0), m)

	# The tower, and the shelf at its top with a ring for the filter holder.
	_standing([[0.098, 0.122, 0.022, 0.2190], [0.098, 0.122, 0.022, 0.0370]], metal, Vector3(TOWER, 0, 0), m)
	_standing([[0.101, 0.125, 0.0235, 0.0400], [0.101, 0.125, 0.0235, 0.0365]], gap, Vector3(TOWER, 0, 0), m)
	_st._box(Vector3(0.080, 0.013, 0.066), Vector3(-0.006, 0.2115, 0), metal, m, 0.002)
	_st._mesh(Shapes.turned([[0.0380, 0.2050], [0.0510, 0.2050], [0.0530, 0.2070], [0.0530, 0.2160], [0.0510, 0.2180], [0.0380, 0.2180]], 36), metal, Vector3(POT, 0, 0), m)

	# The tank is smoked plastic, so the water shows as a darker part. There isn't much left.
	const WATER := 0.252
	var tank := [[0.1060, 0.1300, 0.0250, 0.3380], [0.1022, 0.1262, 0.0238, WATER], [0.1010, 0.1250, 0.0235, 0.2250]]
	_standing([[0.095, 0.119, 0.020, 0.2260], [0.095, 0.119, 0.020, 0.2180]], gap, Vector3(TOWER, 0, 0), m)
	_standing(tank.slice(0, 2), _st._mat(Color("7f918f"), 0.25), Vector3(TOWER, 0, 0), m)
	_standing(tank.slice(1), _st._mat(Color("425a60"), 0.25), Vector3(TOWER, 0, 0), m, true)
	_standing([[0.1027, 0.1267, 0.0240, WATER + 0.0012], [0.1027, 0.1267, 0.0240, WATER - 0.0012]], _st._mat(Color("a9bab6"), 0.25), Vector3(TOWER, 0, 0), m, true)
	# The print follows the front, which leans out a little.
	var lean := atan2(0.0019, 0.086)
	var scale_ := _st._mesh(Shapes.sheet(Vector2(0.0190, 0.0920), _coffee_cut(COFFEE_PRINTS.scale), _st._level, 1), sheet, Vector3(TOWER, 0.2830, 0.0650), m)
	scale_.rotation.x = lean
	_standing([[0.0980, 0.1220, 0.0230, 0.3530], [0.1080, 0.1320, 0.0260, 0.3510], [0.1110, 0.1350, 0.0275, 0.3475], [0.1110, 0.1350, 0.0275, 0.3390]], black, Vector3(TOWER, 0, 0), m, true)
	_standing([[0.0380, 0.0080, 0.0030, 0.3600], [0.0420, 0.0120, 0.0040, 0.3580], [0.0440, 0.0160, 0.0050, 0.3525]], black, Vector3(TOWER, 0, 0.040), m)

	# The hot water goes up through the lid, over, and down on the coffee.
	_st._mesh(Shapes.lathe([[0.0150, 0.3525], [0.0140, 0.3570], [0.0095, 0.3590], [0.0060, 0.3590]], 18), black, Vector3(TOWER, 0, -0.006), m)
	_st._mesh(Shapes.tube([Vector3(TOWER, 0.350, -0.006), Vector3(TOWER, 0.366, -0.006), Vector3(TOWER + 0.008, 0.381, -0.005), Vector3(TOWER + 0.026, 0.387, -0.004), Vector3(0.0, 0.387, -0.002),
		Vector3(POT - 0.024, 0.387, 0), Vector3(POT - 0.007, 0.381, 0), Vector3(POT, 0.366, 0), Vector3(POT, 0.324, 0)], 0.0065, 3, 10), steel, Vector3.ZERO, m)
	_st._mesh(Shapes.turned([[0.0, 0.3000], [0.0170, 0.3000], [0.0190, 0.3020], [0.0190, 0.3070], [0.0110, 0.3130], [0.0095, 0.3260], [0.0060, 0.3265]], 20), black, Vector3(POT, 0, 0), m)

	# The holder, with a brown filter in it and what is left of the last pot.
	_st._mesh(Shapes.turned([[0.0060, 0.1930], [0.0085, 0.1930], [0.0100, 0.2040], [0.0340, 0.2070], [0.0385, 0.2190], [0.0590, 0.2880], [0.0625, 0.2900], [0.0630, 0.2920], [0.0630, 0.2975], [0.0615, 0.2995],
		[0.0590, 0.2990], [0.0560, 0.2860]], 36), black, Vector3(POT, 0, 0), m)
	_st._mesh(Shapes.turned([[0.0578, 0.2960], [0.0592, 0.3075], [0.0584, 0.3078], [0.0540, 0.2850], [0.0440, 0.2560]], 32), _st._mat(Color("9a7448")), Vector3(POT, 0, 0), m)
	_st._mesh(Shapes.turned([[0.0490, 0.2730], [0.0455, 0.2665], [0.0300, 0.2600], [0.0, 0.2570]], 32), _st._mat(Color("2a1a10")), Vector3(POT, 0, 0), m)
	_st._mesh(Shapes.loft([[0.0150, 0.0100, 0.0045, 0.1270, 0.2835], [0.0200, 0.0150, 0.0060, 0.1240, 0.2835], [0.0230, 0.0170, 0.0070, 0.1080, 0.2835], [0.0200, 0.0150, 0.0060, 0.0800, 0.2830], [0.0240, 0.0170, 0.0060, 0.0540, 0.2820]], true, false, true),
		black, Vector3(POT, 0, 0), m).rotation.y = 0.75

	# The maker's name, and the switch, which is on.
	_st._mesh(Shapes.loft([[0.0620, 0.0150, 0.0020, 0.0625], [0.0630, 0.0160, 0.0024, 0.0620], [0.0630, 0.0160, 0.0024, 0.0600]], true, false), black, Vector3(TOWER, 0.1880, 0), m)
	_st._facing(Vector2(0.0600, 0.0130), Vector3(TOWER, 0.1880, 0.0628), sheet, COFFEE_PRINTS.brand, COFFEE_SHEET, m)
	var plate := Vector3(TOWER, 0.0850, 0.0610)
	_st._mesh(Shapes.loft([[0.0260, 0.0500, 0.0030, 0.0026], [0.0280, 0.0520, 0.0040, 0.0020], [0.0280, 0.0520, 0.0040, -0.0010]], true, false), black, plate, m)
	_st._box(Vector3(0.0165, 0.0250, 0.0010), plate + Vector3(0, -0.0080, 0.0026), gap, m, 0.0)
	_st._box(Vector3(0.0145, 0.0225, 0.0070), plate + Vector3(0, -0.0080, 0.0030), _st._mat(Color("3a3d41"), 0.4), m, 0.0012).rotation.x = 0.16
	_st._box(Vector3(0.0022, 0.0060, 0.0006), plate + Vector3(0, -0.0030, 0.0072), _st._mat(Color("dcd8ca"), 0.5), m, 0.0).rotation.x = 0.16
	_st._led(plate + Vector3(0, 0.0150, 0.0030), Station.RED, 0.0, m)
	_build_jug(Vector3(POT, 0.0415, 0), m)


## There is no transparency: the glass above the coffee is only its far side, seen from within, so
## that you look in at the coffee. What shows that there is a near side is the light on it.
func _build_jug(at: Vector3, m: Node3D) -> void:
	var black := _st._mat(Color("26282b"), 0.4)
	var white := _st._mat(Color("d4d1c4"), 0.5)
	var jug := Node3D.new()
	m.add_child(jug)
	jug.position = at
	var low := JUG.filter(func(q: Array) -> bool: return q[1] <= JUG_FULL)
	var above := JUG.filter(func(q: Array) -> bool: return q[1] >= JUG_FULL)
	above.reverse()
	_st._mesh(Shapes.turned([[0.0, 0.0], [0.0460, 0.0], [0.0520, 0.003]], 36), _st._mat(Color("4c5450"), 0.25), Vector3.ZERO, jug)
	_st._mesh(Shapes.turned(low, 40), _st._mat(Color("1d100a"), 0.25), Vector3.ZERO, jug)
	_st._mesh(Shapes.turned([[0.0600, JUG_FULL], [0.0575, JUG_FULL - 0.0008]], 40), _st._mat(Color("6a3a1a"), 0.25), Vector3.ZERO, jug)
	_st._mesh(Shapes.turned([[0.0575, JUG_FULL - 0.0008], [0.0, JUG_FULL - 0.0008]], 40), _st._mat(Color("1d100a"), 0.25), Vector3.ZERO, jug)
	_st._mesh(Shapes.turned(above, 40), _st._mat(Color("5b6a62"), 0.25), Vector3.ZERO, jug)
	# The light on the near side: a tall window of it, and a thin line where the glass turns away.
	var shine := _st._mat(Color("b9c6bd"), 0.25)
	for streak: Array in [[2.02, 0.17, 0.0690, 0.1060], [1.82, 0.05, 0.0690, 0.1060], [0.62, 0.05, 0.0670, 0.1100]]:
		_st._mesh(Shapes.printed(_around(_outside(0.0006), streak[0], streak[1], streak[2], streak[3]), Vector2i(2, 5), Rect2()), shine, Vector3.ZERO, jug)
	_st._mesh(Shapes.printed(_around(_outside(0.0006), 2.02, 0.15, 0.0150, 0.0540), Vector2i(2, 5), Rect2()), _st._mat(Color("4a3a30"), 0.25), Vector3.ZERO, jug)
	# Marks for two, four, six and eight cups.
	for i in 4:
		var y := 0.0230 + i * 0.0190
		_st._mesh(Shapes.printed(_around(_outside(0.0008), 1.36, 0.22, y - 0.0009, y + 0.0009), Vector2i(4, 1), Rect2()), white, Vector3.ZERO, jug)
		if i < 3:
			_st._mesh(Shapes.printed(_around(_outside(0.0008), 1.41, 0.12, y + 0.0086, y + 0.0104), Vector2i(3, 1), Rect2()), white, Vector3.ZERO, jug)
	# The collar, with the lid and the spout, and the handle that is clamped to it.
	_st._mesh(Shapes.turned([[0.0465, 0.1150], [0.0490, 0.1160], [0.0490, 0.1280], [0.0475, 0.1295], [0.0460, 0.1295], [0.0460, 0.1320], [0.0440, 0.1360], [0.0280, 0.1405], [0.0130, 0.1415],
		[0.0115, 0.1400], [0.0100, 0.1370], [0.0, 0.1365]], 36), black, Vector3.ZERO, jug)
	_st._mesh(Shapes.turned([[0.0494, 0.1190], [0.0497, 0.1195], [0.0497, 0.1225], [0.0494, 0.1230]], 36), _st._mat(Color("a4a6a6"), 0.25), Vector3.ZERO, jug)
	_st._mesh(Shapes.loft([[0.0120, 0.0030, 0.0014, 0.0680, 0.1300], [0.0200, 0.0070, 0.0030, 0.0600, 0.1275], [0.0340, 0.0110, 0.0050, 0.0430, 0.1240]], true, false, true), black, Vector3.ZERO, jug).rotation.y = -PI * 0.5
	var ear := Node3D.new()
	jug.add_child(ear)
	ear.rotation.y = -0.50
	ear.scale.z = 1.75
	_st._mesh(Shapes.tube([Vector3(0.0440, 0.1230, 0), Vector3(0.0640, 0.1255, 0), Vector3(0.0840, 0.1220, 0), Vector3(0.0950, 0.1080, 0), Vector3(0.0960, 0.0850, 0), Vector3(0.0920, 0.0600, 0), Vector3(0.0850, 0.0400, 0)], 0.0062, 4, 10), black, Vector3.ZERO, ear)
	_st._ball(0.0062, Vector3(0.0850, 0.0400, 0), black, ear, 10)


## The profile of the jug, `by` further out.
func _outside(by: float) -> Array:
	return JUG.map(func(q: Array) -> Array: return [q[0] + by, q[1]])


## A mug like the one on the desk, with coffee as deep as `left`, and a line where it stood before.
func _mug(at: Vector3, turn: float, c: Color, left: float, n: Node3D) -> void:
	var one := Node3D.new()
	n.add_child(one)
	one.position = at
	one.rotation.y = turn
	var glaze := _st._mat(c, 0.4)
	_st._mesh(Shapes.turned([[0.0325, 0.0], [0.0330, 0.0030], [0.0360, 0.0050], [0.0382, 0.0085], [0.0390, 0.014], [0.0390, 0.0885], [0.0394, 0.0915], [0.0390, 0.0935], [0.0377, 0.0945],
		[0.0364, 0.0935], [0.0358, 0.0910], [0.0352, 0.0860], [0.0350, 0.0100], [0.0310, 0.0060], [0.0, 0.0055]], 32), glaze, Vector3.ZERO, one)
	_st._mesh(Shapes.turned([[0.0328, 0.0002], [0.0332, 0.0030]], 28), _st._mat(Color("b08a6a")), Vector3.ZERO, one)
	if left > 0.0:
		_st._mesh(Shapes.turned([[0.0351, left + 0.0012], [0.0343, left + 0.0003], [0.0330, left]], 32), _st._mat(Color("4a2712"), 0.25), Vector3.ZERO, one)
		_st._mesh(Shapes.turned([[0.0330, left], [0.0, left]], 32), _st._mat(Color("1d100a"), 0.25), Vector3.ZERO, one)
		_st._mesh(Shapes.turned([[0.0349, 0.0720], [0.0347, 0.0700]], 32), _st._mat(Color("4a2712"), 0.4), Vector3.ZERO, one)
	var ear := Node3D.new()
	one.add_child(ear)
	ear.scale.z = 1.6
	_st._mesh(Shapes.tube([Vector3(0.0375, 0.0755, 0), Vector3(0.0480, 0.0775, 0), Vector3(0.0610, 0.0735, 0), Vector3(0.0680, 0.0600, 0), Vector3(0.0660, 0.0440, 0),
		Vector3(0.0560, 0.0300, 0), Vector3(0.0450, 0.0235, 0), Vector3(0.0370, 0.0215, 0)], 0.0044, 3, 8), glaze, Vector3.ZERO, ear)
	for end: Array in [[0.0755, 0.12], [0.0215, 0.24]]:
		_st._mesh(Shapes.turned([[0.0086, -0.0010], [0.0066, 0.0012], [0.0054, 0.0040], [0.0043, 0.0110]], 10), glaze, Vector3(0.0375, end[0], 0), ear).rotation.z = -PI * 0.5 + end[1]
	_grounded(Vector2(0.135, 0.135), at, n)


## The ring that a mug left: a thin line of dried coffee, broken in two places and darkest in one.
## It lies flat and is the same all the way across, or it would look like a dent.
func _stain(at: Vector3, n: Node3D) -> void:
	const STEPS := 64
	var verts := PackedVector3Array()
	var colors := PackedColorArray()
	# How wide it is from one step to the next, down to nothing at the gaps.
	var wide := func(i: int) -> float:
		var a := i % STEPS * TAU / STEPS
		var gap := minf(absf(angle_difference(a, 0.9)) - 0.30, absf(angle_difference(a, 3.9)) - 0.12)
		return clampf(gap * 8.0, 0.0, 1.0) * (0.0024 + 0.0006 * sin(a * 3.0 + 1.0))
	for i in STEPS:
		if wide.call(i) + wide.call(i + 1) == 0.0:
			continue
		var tone := Color("6b4a2c").lerp(Color("452a16"), exp(-pow(angle_difference(i * TAU / STEPS, 2.3) / 0.5, 2.0)))
		for c: Vector2i in [Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(0, 0), Vector2i(1, 1), Vector2i(1, 0)]:
			var a := (i + c.x) * TAU / STEPS
			var r: float = 0.0325 + (c.y - 0.5) * wide.call(i + c.x)
			verts.append(Vector3(cos(a) * r, 0, sin(a) * r))
			colors.append(tone)
	var normals := PackedVector3Array()
	normals.resize(verts.size())
	normals.fill(Vector3.UP)
	var ring := []
	ring.resize(Mesh.ARRAY_MAX)
	ring[Mesh.ARRAY_VERTEX] = verts
	ring[Mesh.ARRAY_NORMAL] = normals
	ring[Mesh.ARRAY_COLOR] = colors
	_st._mesh(ring, _st._mat(Color.WHITE, 0.4), at, n)


## A teaspoon, resting with its bowl at `at` and its handle on the rim of the saucer.
func _spoon(at: Vector3, turn: float, n: Node3D) -> void:
	var steel := _st._mat(Color("a4a6a6"), 0.25)
	var s := Node3D.new()
	n.add_child(s)
	s.position = at
	s.rotation.y = turn
	# The bowl is hollow, as far as the light can tell, and pointed towards the tip.
	var rows: Array[PackedVector3Array] = []
	for j in 9:
		var v := j / 4.0 - 1.0
		var half := 0.0150 * sqrt(maxf(0.0, 1.0 - v * v)) * (1.0 + 0.12 * v)
		var row := PackedVector3Array()
		for i in 7:
			var u := i / 3.0 - 1.0
			row.append(Vector3(v * 0.0220, 0.0040 - 0.0080 * (1.0 - u * u) * (1.0 - v * v), u * half))
		rows.append(row)
	_st._mesh(Shapes.grid(rows, 0.2), steel, Vector3.ZERO, s)
	_st._mesh(Shapes.turned([[0.0070, 0.0], [0.0, 0.0002]], 16), _st._mat(Color("4a2712"), 0.25), Vector3(0.0010, -0.0022, 0), s).scale = Vector3(1.4, 1.0, 1.0)
	# The handle narrows at the neck, widens to its end, and rises over the rim.
	rows = []
	for q: Array in [[0.0200, 0.0032, 0.0030], [0.0270, 0.0042, 0.0022], [0.0400, 0.0060, 0.0022], [0.0600, 0.0082, 0.0028], [0.0800, 0.0098, 0.0040], [0.0960, 0.0106, 0.0050], [0.1020, 0.0107, 0.0042], [0.1045, 0.0106, 0.0018]]:
		var row := PackedVector3Array()
		for side in [[-1.0, -0.0010], [-0.6, 0.0004], [0.0, 0.0008], [0.6, 0.0004], [1.0, -0.0010]]:
			row.append(Vector3(q[0], q[1] + side[1], side[0] * q[2]))
		rows.append(row)
	_st._mesh(Shapes.grid(rows, 0.2), steel, Vector3.ZERO, s)


## A tin with a printed sleeve and a lid that is pressed into its rim.
func _build_coffee_tin(at: Vector3, sheet: Material, n: Node3D) -> void:
	var steel := _st._mat(Color("a4a6a6"), 0.25)
	_st._mesh(Shapes.turned([[0.0490, 0.0], [0.0512, 0.0008], [0.0512, 0.0030], [0.0496, 0.0042]], 36), steel, at, n)
	_st._mesh(Shapes.turned([[0.0496, 0.1330], [0.0514, 0.1342], [0.0514, 0.1366], [0.0500, 0.1378], [0.0480, 0.1370], [0.0470, 0.1350]], 36), steel, at, n)
	# The sleeve shows the same picture on both sides, with its seam to the right.
	for half in 2:
		_st._mesh(Shapes.printed(_around([[0.0500, 0.0], [0.0500, 0.2]], 1.36 + half * PI, PI, 0.0040, 0.1332), Vector2i(18, 1), _coffee_cut(COFFEE_PRINTS.tin)), sheet, at, n)
	_st._mesh(Shapes.turned([[0.0472, 0.1345], [0.0472, 0.1420], [0.0460, 0.1432], [0.0425, 0.1432], [0.0412, 0.1410], [0.0, 0.1410]], 32), steel, at, n)
	_grounded(Vector2(0.17, 0.17), at, n)


## A box of paper filters, torn open along the top.
func _build_filters(at: Vector3, sheet: Material, n: Node3D) -> void:
	var b := Node3D.new()
	n.add_child(b)
	b.position = at
	b.rotation.y = 0.03
	const W := 0.126
	const H := 0.112
	const D := 0.040
	var card := _st._mat(Color("a08c68"))
	var brown := _st._mat(Color("9a7448"))
	for side in [-1.0, 1.0]:
		_st._box(Vector3(W, H, 0.0016), Vector3(0, H * 0.5, side * (D - 0.0016) * 0.5), card, b, 0.0)
		_st._box(Vector3(0.0016, H, D), Vector3(side * (W - 0.0016) * 0.5, H * 0.5, 0), card, b, 0.0)
	_st._facing(Vector2(W - 0.0006, H - 0.0006), Vector3(0, H * 0.5, D * 0.5 + 0.0006), sheet, COFFEE_PRINTS.filters, COFFEE_SHEET, b)
	_st._box(Vector3(W - 0.004, 0.002, D - 0.004), Vector3(0, H - 0.020, 0), _st._mat(Color("2c241a")), b, 0.0)
	# The lid stands up at the back, creased where it was folded.
	_st._box(Vector3(W - 0.002, 0.030, 0.0014), Vector3(0, H + 0.0140, -D * 0.5 - 0.0040), _st._mat(Color("c0b698")), b, 0.0).rotation.x = -0.30
	# Flat cones: straight up at the sides and round at the top, one pulled up further than the rest.
	for i in 5:
		var up: float = [0.004, 0.006, 0.014, 0.005, 0.002][i]
		var rows: Array[PackedVector3Array] = []
		for j in 2:
			var row := PackedVector3Array()
			for k in 11:
				var u := k / 5.0 - 1.0
				row.append(Vector3(u * (0.056 if j == 1 else 0.050), (H + up - 0.010 * u * u) if j == 1 else H - 0.022, -0.012 + i * 0.0062 + 0.0008 * sin(u * 5.0 + i)))
			rows.append(row)
		var leaf := Shapes.grid(rows, 0.2)
		_st._mesh(_facing_front(leaf), brown if i % 2 else _st._mat(Color("8d6a41")), Vector3.ZERO, b)
	_grounded(Vector2(0.20, 0.09), at, n)


## Turns a sheet from a grid so that it is seen from the front, whichever way it was wound.
func _facing_front(sheet: Array) -> Array:
	var normals: PackedVector3Array = sheet[Mesh.ARRAY_NORMAL]
	if normals[0].z > 0.0:
		return sheet
	var verts: PackedVector3Array = sheet[Mesh.ARRAY_VERTEX]
	verts.reverse()
	for i in normals.size():
		normals[i] = -normals[i]
	normals.reverse()
	sheet[Mesh.ARRAY_VERTEX] = verts
	sheet[Mesh.ARRAY_NORMAL] = normals
	return sheet


## Lumps of sugar in a flat box, with the lid folded back and a few already gone.
func _build_sugar(at: Vector3, sheet: Material, n: Node3D) -> void:
	var b := Node3D.new()
	n.add_child(b)
	b.position = at
	b.rotation.y = -0.10
	const W := 0.104
	const H := 0.040
	const D := 0.068
	var card := _st._mat(Color("33567c"), 0.6)
	var inside := _st._mat(Color("9c9684"))
	var lump := _st._mat(Color("d6d3c6"), 0.6)
	_st._box(Vector3(W - 0.002, 0.002, D - 0.002), Vector3(0, 0.0012, 0), inside, b, 0.0)
	for side in [-1.0, 1.0]:
		_st._box(Vector3(W, H, 0.0014), Vector3(0, H * 0.5, side * (D * 0.5 - 0.0007)), card, b, 0.0)
		_st._box(Vector3(W - 0.0030, H - 0.0006, 0.0008), Vector3(0, H * 0.5, side * (D * 0.5 - 0.0020)), inside, b, 0.0)
		_st._box(Vector3(0.0014, H, D), Vector3(side * (W * 0.5 - 0.0007), H * 0.5, 0), card, b, 0.0)
	_st._facing(Vector2(W - 0.0004, H - 0.0004), Vector3(0, H * 0.5, D * 0.5 + 0.0006), sheet, COFFEE_PRINTS.sugar, COFFEE_SHEET, b)
	_st._box(Vector3(W - 0.001, 0.0012, 0.046), Vector3(0, H + 0.0215, -D * 0.5 - 0.0070), _st._mat(Color("8a6f4b")), b, 0.0).rotation.x = 1.30
	for i in 5:
		for j in 3:
			var gone: bool = [i, j] in [[3, 2], [4, 2], [4, 1]]
			_st._box(Vector3(0.0180, 0.0115, 0.0195), Vector3(-0.0395 + i * 0.0196, 0.0200 if gone else 0.0318, -0.0212 + j * 0.0212), lump, b, 0.0014).rotation.y = 0.05 * sin(i * 5.0 + j * 3.0)
	_grounded(Vector2(0.16, 0.12), at, n)


# --- what is printed there ---

const COFFEE_PRINTS := {
	"tin": Rect2(0, 0, 628, 440),
	"filters": Rect2(640, 0, 378, 336),
	"sugar": Rect2(0, 452, 416, 160),
	"badge": Rect2(430, 452, 176, 176),
	"scale": Rect2(620, 452, 76, 246),
	"brand": Rect2(710, 452, 300, 65),
}


static func _draw_coffee_sheet(c: Control, st: Station) -> void:
	for part: Array in [["tin", _draw_tin], ["filters", _draw_filters], ["sugar", _draw_sugar], ["badge", _draw_badge], ["scale", _draw_scale], ["brand", _draw_brand]]:
		var r: Rect2 = COFFEE_PRINTS[part[0]]
		c.draw_set_transform(r.position)
		(part[1] as Callable).call(c, r.size, st)
	c.draw_set_transform(Vector2.ZERO)


static func _draw_tin(c: Control, d: Vector2, st: Station) -> void:
	var red := Color("8a2f26")
	var gold := Color("c9a860")
	var brown := Color("3a1c12")
	c.draw_rect(Rect2(Vector2.ZERO, d), red)
	for y in [0.0, d.y - 58.0]:
		c.draw_rect(Rect2(0, y, d.x, 58), brown)
		c.draw_rect(Rect2(0, y + (50.0 if y == 0.0 else 0.0), d.x, 8), gold)
		for i in 16:
			var x := (i + 0.5) * d.x / 16.0
			c.draw_colored_polygon(PackedVector2Array([Vector2(x - 11, y + 29), Vector2(x, y + 16), Vector2(x + 11, y + 29), Vector2(x, y + 42)]), gold)
	# An oval field with a steaming cup, over the word.
	for ring: Array in [[1.0, gold], [0.955, brown], [0.925, Color("d6c79c")]]:
		c.draw_set_transform(COFFEE_PRINTS.tin.position + d * 0.5, 0.0, Vector2(1.42, 1.0) * ring[0])
		c.draw_circle(Vector2.ZERO, 146, ring[1], true, -1.0, true)
	c.draw_set_transform(COFFEE_PRINTS.tin.position)
	var mid := d.x * 0.5
	c.draw_colored_polygon(PackedVector2Array([Vector2(mid - 40, 152), Vector2(mid + 40, 152), Vector2(mid + 34, 182), Vector2(mid + 20, 196), Vector2(mid - 20, 196), Vector2(mid - 34, 182)]), red)
	c.draw_arc(Vector2(mid + 40, 168), 13, -PI * 0.5, PI * 0.5, 12, red, 7.0, true)
	c.draw_rect(Rect2(mid - 54, 200, 108, 7), red)
	for x in [-20, 0, 20]:
		c.draw_polyline(PackedVector2Array([Vector2(mid + x, 142), Vector2(mid + x - 6, 132), Vector2(mid + x + 6, 118), Vector2(mid + x, 106)]), brown, 5.0, true)
	st._centred(c, "COFFEE", 270, d.x, 70, brown)
	st._centred(c, "FILTER GROUND  500 g", 306, d.x, 23, brown)


static func _draw_filters(c: Control, d: Vector2, st: Station) -> void:
	var cream := Color("cfc3a0")
	var orange := Color("b2622c")
	var brown := Color("4b2c1a")
	c.draw_rect(Rect2(Vector2.ZERO, d), cream)
	# Bands that bend, as there were on everything then.
	for i in 3:
		var c_: Color = [brown, orange, Color("c9963f")][i]
		var r := 250.0 - i * 26.0
		c.draw_arc(Vector2(d.x, d.y), r, PI, PI * 1.5, 40, c_, 26.0, true)
	c.draw_colored_polygon(PackedVector2Array([Vector2(208, 206), Vector2(238, 190), Vector2(288, 184), Vector2(338, 190), Vector2(366, 206), Vector2(318, 314), Vector2(258, 314)]), Color("9a7448"))
	c.draw_polyline(PackedVector2Array([Vector2(208, 206), Vector2(238, 218), Vector2(288, 223), Vector2(338, 218), Vector2(366, 206)]), brown, 3.0, true)
	c.draw_line(Vector2(268, 302), Vector2(310, 302), brown, 3.0)
	st._write(c, "COFFEE FILTERS", Vector2(18, 44), 33, brown)
	st._write(c, "Unbleached", Vector2(18, 72), 22, brown)
	st._write(c, "1 x 4", Vector2(18, 276), 34, brown)
	st._write(c, "40 pcs", Vector2(18, 312), 28, brown)


static func _draw_sugar(c: Control, d: Vector2, st: Station) -> void:
	var blue := Color("33567c")
	var white := Color("d6d3c6")
	c.draw_rect(Rect2(Vector2.ZERO, d), blue)
	c.draw_rect(Rect2(10, 10, d.x - 20, d.y - 20), white, false, 5.0)
	st._centred(c, "SUGAR", 84, d.x, 62, white)
	st._centred(c, "IN LUMPS  500 g", 126, d.x, 28, white)


## The moon over the mast, for those who are up at night.
static func _draw_badge(c: Control, d: Vector2, st: Station) -> void:
	var blue := Color("2c4560")
	var pale := Color("d6cfae")
	c.draw_rect(Rect2(Vector2.ZERO, d), blue)
	c.draw_circle(Vector2(88, 66), 34, pale, true, -1.0, true)
	c.draw_circle(Vector2(102, 57), 30, blue, true, -1.0, true)
	for s: Vector2 in [Vector2(118, 46), Vector2(134, 74), Vector2(44, 48), Vector2(104, 78)]:
		c.draw_circle(s, 3.5, pale, true, -1.0, true)
	st._centred(c, "NIGHT SHIFT", 126, d.x, 22, pale)
	c.draw_arc(d * 0.5, 82, 0, TAU, 48, pale, 4.0, true)


## Cups on the tank, from its foot to its rim.
static func _draw_scale(c: Control, d: Vector2, st: Station) -> void:
	var white := Color("d4d1c4")
	c.draw_rect(Rect2(Vector2.ZERO, d), Color("26282b"))
	for i in 9:
		var y := d.y - 26.0 - i * 24.0
		var whole := i % 2 == 0
		c.draw_rect(Rect2(8, y - 2.5, 26 if whole else 15, 5), white)
		if whole:
			st._centred(c, str(2 + i), y + 9, 36, 25, white, 37)


static func _draw_brand(c: Control, d: Vector2, _station: Station) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, d), Color("26282b"))
	c.draw_rect(Rect2(14, 16, 8, 33), Color("b2622c"))
	c.draw_string(c.get_theme_default_font(), Vector2(34, 48), "NORTRAKT", HORIZONTAL_ALIGNMENT_LEFT, -1, 42, Color("d4d1c4"))


# --- books ---

func _build_bookcase(n: Node3D) -> void:
	var w := BOOKS_SIZE.x
	var h := BOOKS_SIZE.y
	var d := BOOKS_SIZE.z
	var wood := _st._mat(Color("7d5030"), 0.5)
	var dark := _st._mat(Color("4a3322"), 0.7)
	const SHELVES := [0.09, 0.45, 0.79, 1.11, 1.41]
	_st._box(Vector3(w - 0.03, 0.08, d - 0.03), Vector3(0, 0.04, (d - 0.03) * 0.5), dark, n, 0.0)
	_st._box(Vector3(w - 0.02, h - 0.02, 0.008), Vector3(0, h * 0.5, 0.005), dark, n, 0.0)
	for side in [-1.0, 1.0]:
		_st._box(Vector3(0.022, h, d), Vector3(side * (w - 0.022) * 0.5, h * 0.5, d * 0.5), wood, n, 0.002)
	_st._box(Vector3(w + 0.02, 0.024, d + 0.012), Vector3(0, h + 0.012, (d + 0.012) * 0.5), wood, n, 0.004)
	for y: float in SHELVES:
		_st._box(Vector3(w - 0.044, 0.020, d - 0.012), Vector3(0, y - 0.010, (d - 0.012) * 0.5), wood, n, 0.002)
	_st._shadow(Vector2(d + 0.18, w + 0.18), Vector3(FloorPlan.ROOMS.control.end.x - d * 0.5, 0.0024 - Station.TOP, BOOKS_AT))

	# Each shelf is filled from one side up to a point, and then something else stands there.
	var dice := RandomNumberGenerator.new()
	dice.seed = 1951
	var left := -w * 0.5 + 0.026
	var fill := [0.80, 0.60, 0.83, 0.50, 0.66]
	for k in SHELVES.size():
		var x := left
		var room_: float = (SHELVES[k + 1] if k < SHELVES.size() - 1 else h) - SHELVES[k] - 0.05
		var series := 0
		var c := Color.WHITE
		var tall := 0.0
		var thick := 0.0
		while true:
			if series == 0:
				# Now and then several volumes of the same work.
				series = dice.randi_range(3, 6) if dice.randf() < 0.22 else 1
				c = [Color("5f3430"), Color("34475a"), Color("9a927c"), Color("38503f"), Color("75603a"), Color("44474c"), Color("6b5a48"), Color("7f5138"), Color("4a5a50")][dice.randi() % 9]
				tall = minf(dice.randf_range(0.19, 0.29), room_)
				thick = dice.randf_range(0.018, 0.046)
			series -= 1
			if x + thick > left + fill[k]:
				break
			_volume(Vector3(thick, tall, tall * 0.70), c, Vector3(x + thick * 0.5, SHELVES[k], 0.245 + dice.randf_range(-0.012, 0.004)), 0.0, n)
			x += thick + 0.001
		if fill[k] < 0.80:
			# The last one leans on the others.
			_volume(Vector3(0.026, 0.225, 0.16), Color("8c2f2a"), Vector3(x + 0.052, SHELVES[k] + 0.001, 0.24), 0.20, n)

	# Reels of tape in their boxes, a pile that lies flat, and a model of the dish on top.
	for i in 5:
		var box := _st._mat([Color("4d5a60"), Color("8f8465"), Color("4d5a60"), Color("6b3a34"), Color("8f8465")][i], 0.7)
		var at := Vector3(0.315 + 0.004 * (i % 2), 0.45 + 0.011 + i * 0.0225, 0.150)
		_st._box(Vector3(0.180, 0.021, 0.185), at, box, n, 0.002)
		_st._box(Vector3(0.090, 0.012, 0.001), at + Vector3(-0.02, 0, 0.0930), _st._mat(Station.PAPER), n, 0.0)
	var y := 1.11
	for b: Array in [[Color("5b6b3c"), 0.036, 0.06], [Color("b3ab92"), 0.028, -0.08], [Color("2d4d68"), 0.032, 0.03], [Color("7a3d33"), 0.022, 0.16]]:
		y = _st._book(b[0], Vector3(0.215, b[1], 0.155), Vector3(0.295, y, 0.165), b[2], n)
	_build_model(Vector3(0.20, h + 0.024, 0.150), n)
	for i in 3:
		_st._box(Vector3(0.23, 0.014, 0.30), Vector3(-0.24, h + 0.031 + i * 0.0145, 0.148), _st._mat([Color("8b8e8f"), Station.PAPER, Color("6d7a78")][i], 0.8), n, 0.001).rotation.y = [0.03, -0.05, 0.08][i]


## A book standing up, its spine at `at` and towards you. `lean` is to the left.
func _volume(dims: Vector3, c: Color, at: Vector3, lean: float, parent: Node3D) -> void:
	var b := Node3D.new()
	parent.add_child(b)
	b.position = at
	b.rotation.z = lean
	var cover := _st._mat(c, 0.6)
	for side in [-1.0, 1.0]:
		_st._box(Vector3(0.0025, dims.y, dims.z), Vector3(side * (dims.x * 0.5 - 0.00125), dims.y * 0.5, -dims.z * 0.5), cover, b, 0.0)
	_st._box(Vector3(dims.x, dims.y, 0.005), Vector3(0, dims.y * 0.5, -0.0025), cover, b, 0.0018)
	_st._box(Vector3(dims.x - 0.005, dims.y - 0.008, dims.z - 0.010), Vector3(0, dims.y * 0.5, -dims.z * 0.5), _st._mat(Color("d9d2bb")), b, 0.0)
	# Bands of gilt, and a field for the title.
	var gilt := _st._mat(Color("94835a") if c.get_luminance() < 0.35 else c.darkened(0.45), 0.5)
	for k in [0.12, 0.60, 0.86]:
		_st._box(Vector3(dims.x - 0.004, 0.0022, 0.0006), Vector3(0, dims.y * k, 0.0002), gilt, b, 0.0)
	_st._box(Vector3(dims.x * 0.34, dims.y * 0.11, 0.0006), Vector3(0, dims.y * 0.73, 0.0002), gilt, b, 0.0)


## The big dish as somebody built it from a kit.
func _build_model(at: Vector3, n: Node3D) -> void:
	var white := _st._mat(Color("d5d3c6"), 0.5)
	var grey := _st._mat(Color("7f867f"), 0.5)
	var m := Node3D.new()
	n.add_child(m)
	m.position = at
	m.rotation.y = 0.5
	_st._cylinder(0.060, 0.012, Vector3(0, 0.006, 0), _st._mat(Color("5a3d26"), 0.4), m, 0.056, 28)
	_st._cylinder(0.026, 0.085, Vector3(0, 0.054, 0), white, m, 0.016, 8)
	_st._box(Vector3(0.050, 0.026, 0.030), Vector3(0, 0.104, 0), grey, m, 0.003)
	var head := Node3D.new()
	m.add_child(head)
	head.position = Vector3(0, 0.128, 0.006)
	head.rotation.x = 0.85
	_st._mesh(Shapes.turned([[0.0, -0.004], [0.040, 0.004], [0.075, 0.024], [0.098, 0.046], [0.098, 0.049], [0.074, 0.028], [0.040, 0.008], [0.0, 0.0]], 36), white, Vector3.ZERO, head)
	for i in 3:
		var a := i * TAU / 3.0 + 0.4
		_st._rod(Vector3(cos(a) * 0.082, 0.034, sin(a) * 0.082), Vector3(0, 0.098, 0), 0.0016, grey, head)
	_st._cylinder(0.009, 0.014, Vector3(0, 0.098, 0), grey, head, -1.0, 14)
