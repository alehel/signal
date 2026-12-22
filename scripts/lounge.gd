class_name Lounge
extends RefCounted
## The back of the control room, where the night shift waits: a worn sofa, a corner for coffee,
## a bookcase, and what hangs on the walls there. The table for charts is in quarters.gd.
##
## Built with the station's own functions, as the other rooms are. What stands on the floor needs a
## line in FURNITURE in floor_plan.gd.

const SOFA_AT := 2.90      ## The middle of it along the left wall, as z on the map.
const SOFA_WIDE := 1.80
const COFFEE_AT := 4.24    ## The cupboard with the coffee machine, on the same wall.
const BOOKS_AT := 3.20     ## The bookcase, on the right wall.
const BOOKS_SIZE := Vector3(0.90, 1.72, 0.29)

const PRINTS := Vector2i(720, 660)  ## The sheet with all that hangs on the walls:
const POSTER := Rect2(0, 0, 720, 412)
const PHOTO := Rect2(0, 416, 348, 240)
const TRAILS := Rect2(360, 416, 348, 240)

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

	var prints := _st._drawn(PRINTS, _draw_prints, true, 2)
	var black := _st._mat(Color("26282b"), 0.4)
	_hang(Vector2(1.20, 0.687), POSTER, prints, black, _st._on_wall(Vector3(left, 1.62, SOFA_AT), PI * 0.5))
	var wood := _st._mat(Color("7d5a3a"), 0.5)
	_hang(Vector2(0.52, 0.359), PHOTO, prints, wood, _st._on_wall(Vector3(1.64, 1.60, back), PI))
	_hang(Vector2(0.52, 0.359), TRAILS, prints, wood, _st._on_wall(Vector3(0.96, 1.60, back), PI))


## A print in a narrow frame.
func _hang(dims: Vector2, cut: Rect2, prints: Material, frame: Material, n: Node3D) -> void:
	_st._mesh(Shapes.halo(dims + Vector2(0.03, 0.03), 0.03, 0.7), _st._blob, Vector3(0, -0.01, 0.0012), n)
	_st._mesh(Shapes.sheet(dims, _st._portion(cut, PRINTS), _st._level, 1), prints, Vector3(0, 0, 0.006), n)
	_st._frame(dims, Vector3.ZERO, PackedVector2Array([Vector2(0.006, -0.004), Vector2(0.018, -0.002), Vector2(0.021, 0.004), Vector2(0.019, 0.016), Vector2(0.0, 0.018)]), frame, n)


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

func _build_coffee(n: Node3D) -> void:
	var paint := _st._mat(Color("c2b89a"), 0.5)
	var door := _st._mat(Color("cbc2a6"), 0.45)
	var dark := _st._mat(Color("2a2b28"), 0.6)
	var steel := _st._mat(Color("a4a6a6"), 0.25)
	const W := 0.66
	const D := 0.42
	const HIGH := 0.86
	_st._box(Vector3(W - 0.04, 0.08, D - 0.06), Vector3(0, 0.04, D * 0.5 - 0.02), dark, n, 0.0)
	_st._box(Vector3(W, HIGH - 0.11, D - 0.03), Vector3(0, 0.08 + (HIGH - 0.11) * 0.5, (D - 0.03) * 0.5), paint, n, 0.003)
	_st._box(Vector3(W - 0.012, HIGH - 0.122, 0.002), Vector3(0, 0.08 + (HIGH - 0.11) * 0.5, D - 0.0295), dark, n, 0.0)
	for side in [-1.0, 1.0]:
		_st._box(Vector3(W * 0.5 - 0.010, HIGH - 0.126, 0.018), Vector3(side * W * 0.25, 0.08 + (HIGH - 0.11) * 0.5, D - 0.019), door, n, 0.003)
		_st._rod(Vector3(side * 0.035, 0.60, D + 0.014), Vector3(side * 0.035, 0.70, D + 0.014), 0.005, steel, n)
		for y in [0.61, 0.69]:
			_st._rod(Vector3(side * 0.035, y, D - 0.010), Vector3(side * 0.035, y, D + 0.014), 0.004, steel, n)
	_st._box(Vector3(W + 0.02, 0.03, D + 0.02), Vector3(0, HIGH - 0.015, (D + 0.02) * 0.5), _st._mat(Color("6d6a60"), 0.4), n, 0.005)
	_st._shadow(Vector2(D + 0.20, W + 0.18), Vector3(FloorPlan.ROOMS.control.position.x + D * 0.5, 0.0024 - Station.TOP, COFFEE_AT))

	# The machine: a tank at the back, a filter above and a hot plate below.
	var m := Node3D.new()
	n.add_child(m)
	m.position = Vector3(0.15, HIGH, 0.17)
	m.rotation.y = -0.08
	var case := _st._mat(Station.BLACK, 0.4)
	var chrome := _st._mat(Color("8c9192"), 0.3)
	_st._mesh(Shapes.loft([[0.195, 0.25, 0.030, 0.038, -0.015], [0.205, 0.26, 0.034, 0.032, -0.015], [0.205, 0.26, 0.034, 0.0, -0.015]]), case, Vector3.ZERO, m).rotation.x = -PI * 0.5
	_st._box(Vector3(0.200, 0.32, 0.085), Vector3(0, 0.18, -0.065), case, m, 0.014)
	_st._mesh(Shapes.loft([[0.190, 0.235, 0.030, 0.365, -0.005], [0.205, 0.250, 0.036, 0.355, -0.005], [0.205, 0.250, 0.036, 0.285, -0.005], [0.190, 0.235, 0.030, 0.278, -0.005]]), case, Vector3.ZERO, m).rotation.x = -PI * 0.5
	_st._mesh(Shapes.lathe([[0.040, 0.222], [0.066, 0.280]], 28), case, Vector3(0, 0, 0.045), m)
	_st._mesh(Shapes.lathe([[0.0, 0.221], [0.040, 0.222]], 28), case, Vector3(0, 0, 0.045), m)
	_st._cylinder(0.070, 0.004, Vector3(0, 0.040, 0.045), chrome, m, -1.0, 32)
	_st._box(Vector3(0.020, 0.010, 0.004), Vector3(0.060, 0.020, 0.1455), _st._mat(Color("a23b32"), 0.4), m, 0.001)
	_st._led(Vector3(0.036, 0.020, 0.1445), Station.RED, 0.0, m)
	# The jug, not quite empty.
	var jug := Vector3(0, 0.042, 0.045)
	_st._mesh(Shapes.turned([[0.0, 0.0], [0.052, 0.0], [0.062, 0.010], [0.066, 0.034], [0.0655, 0.052]], 32), _st._mat(Color("1c100a"), 0.15), jug, m)
	_st._mesh(Shapes.turned([[0.0655, 0.052], [0.064, 0.080], [0.056, 0.115], [0.050, 0.135]], 32), _st._mat(Color("5d6260"), 0.12), jug, m)
	_st._mesh(Shapes.lathe([[0.051, 0.132], [0.053, 0.134], [0.053, 0.146], [0.046, 0.152], [0.0, 0.154]], 28), case, jug, m)
	_st._mesh(Shapes.tube([jug + Vector3(0.015, 0.140, 0.050), jug + Vector3(0.025, 0.142, 0.090), jug + Vector3(0.028, 0.110, 0.102), jug + Vector3(0.025, 0.055, 0.092), jug + Vector3(0.018, 0.040, 0.064)], 0.0068, 5, 8), case, Vector3.ZERO, m)

	# Its cable, to a socket on the wall.
	_st._socket(Vector3(-0.10, 1.06, 0.0), n)
	_st._mesh(Shapes.lathe([[0.0165, 0.0], [0.0175, 0.003], [0.017, 0.012], [0.012, 0.018], [0.0, 0.019]], 20), case, Vector3(-0.10, 1.06, 0.010), n).rotation.x = PI * 0.5
	_st._mesh(Shapes.tube([Vector3(-0.10, 1.05, 0.024), Vector3(-0.10, 1.00, 0.030), Vector3(-0.08, 0.90, 0.026), Vector3(-0.02, HIGH + 0.005, 0.040), Vector3(0.06, HIGH + 0.005, 0.055)], 0.0035, 5), _st._mat(Station.BLACK, 0.6), Vector3.ZERO, n)

	# Mugs, the tin, and a jar of sugar with a spoon beside it.
	for mug: Array in [[Vector3(-0.09, HIGH, 0.31), Color("a8463a"), 0.7], [Vector3(-0.20, HIGH, 0.33), Color("d8c9a4"), -0.4], [Vector3(-0.165, HIGH, 0.215), Color("4a6b7c"), 2.4]]:
		var one := Node3D.new()
		n.add_child(one)
		one.position = mug[0]
		one.rotation.y = mug[2]
		var glaze := _st._mat(mug[1], 0.4)
		_st._mesh(Shapes.lathe([[0.0, 0.004], [0.031, 0.0], [0.036, 0.004], [0.038, 0.086], [0.036, 0.088], [0.034, 0.086], [0.033, 0.010], [0.0, 0.008]], 24), glaze, Vector3.ZERO, one)
		_st._mesh(Shapes.tube([Vector3(0.035, 0.070, 0), Vector3(0.060, 0.066, 0), Vector3(0.062, 0.036, 0), Vector3(0.036, 0.022, 0)], 0.0048, 5, 7), glaze, Vector3.ZERO, one)
	var tin := Vector3(-0.265, HIGH, 0.10)
	_st._cylinder(0.050, 0.15, tin + Vector3(0, 0.075, 0), _st._mat(Color("7a2d2a"), 0.35), n, -1.0, 28)
	_st._cylinder(0.0504, 0.055, tin + Vector3(0, 0.080, 0), _st._mat(Color("d9c48e"), 0.4), n, -1.0, 28)
	_st._cylinder(0.0525, 0.014, tin + Vector3(0, 0.154, 0), steel, n, -1.0, 28)
	_st._text("COFFEE", tin + Vector3(0, 0.080, 0.0508), 0.020, Color("4a2418"), n)
	var jar := Vector3(-0.145, HIGH, 0.095)
	_st._cylinder(0.034, 0.075, jar + Vector3(0, 0.0375, 0), _st._mat(Color("e4e2d8"), 0.3), n, -1.0, 24)
	_st._cylinder(0.036, 0.016, jar + Vector3(0, 0.083, 0), _st._mat(Color("2f5a45"), 0.4), n, -1.0, 24)
	_st._rod(Vector3(0.035, HIGH + 0.004, 0.385), Vector3(0.135, HIGH + 0.004, 0.372), 0.0028, steel, n)
	_st._ball(0.012, Vector3(0.148, HIGH + 0.005, 0.370), steel, n, 12).scale = Vector3(1.4, 0.35, 0.9)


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


# --- what hangs on the walls ---

func _draw_prints(c: Control) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color("16202c"))
	_draw_poster(c, POSTER.size)
	c.draw_set_transform(PHOTO.position, 0.0, Vector2(2, 2))
	_st._draw_dish(c, PHOTO.size * 0.5)
	c.draw_set_transform(TRAILS.position)
	_draw_trails(c, TRAILS.size)
	c.draw_set_transform(Vector2.ZERO)


## The whole sky in hydrogen, as the station mapped it: an oval with the Milky Way along the middle.
func _draw_poster(c: Control, d: Vector2) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, d), Color("16202c"))
	var tones := [Color("121a3a"), Color("243a78"), Color("2f7a8c"), Color("6fae7a"), Color("dcc05e"), Color("d9742f"), Color("f1e2c4")]
	var noise := FastNoiseLite.new()
	noise.seed = 21
	noise.frequency = 0.011
	noise.fractal_octaves = 4
	var middle := Vector2(d.x * 0.5, 190)
	var half := Vector2(326, 158)
	const CELL := 3.0
	for j in ceili(half.y * 2.0 / CELL):
		var y := -half.y + (j + 0.5) * CELL
		var reach := half.x * sqrt(maxf(0.0, 1.0 - pow(y / half.y, 2.0)))
		var cells := ceili(reach * 2.0 / CELL)
		for i in cells:
			var x := -reach + (i + 0.5) * reach * 2.0 / cells
			var bent := y + 9.0 * sin(x * 0.011) + noise.get_noise_2d(x * 1.7, y * 1.7 + 500.0) * 26.0
			var wide := 15.0 + 11.0 * exp(-pow(x / 120.0, 2.0))
			var glow := 0.80 * exp(-absf(bent) / wide) + 0.30 * exp(-absf(bent) / 62.0) + 0.24 * noise.get_noise_2d(x * 2.2, y * 1.2)
			var step := clampf(glow, 0.0, 0.999) * (tones.size() - 1)
			var tone: Color = (tones[int(step)] as Color).lerp(tones[int(step) + 1], snappedf(fposmod(step, 1.0), 0.5))
			c.draw_rect(Rect2(middle + Vector2(x - reach / cells, y - CELL * 0.5), Vector2(reach * 2.0 / cells + 0.4, CELL + 0.4)), tone)
	# The grid.
	var line := Color(1, 1, 1, 0.16)
	for k in [-1.0, -0.667, -0.333, 0.0, 0.333, 0.667, 1.0]:
		var arc := PackedVector2Array()
		for i in 41:
			var a := (i / 40.0 - 0.5) * PI
			arc.append(middle + Vector2(cos(a) * half.x * k, sin(a) * half.y))
		c.draw_polyline(arc, Color("c8d2d8") if absf(k) == 1.0 else line, 2.6 if absf(k) == 1.0 else 1.2, true)
	for k in [-0.72, -0.38, 0.0, 0.38, 0.72]:
		var reach := half.x * sqrt(1.0 - k * k)
		c.draw_line(middle + Vector2(-reach, k * half.y), middle + Vector2(reach, k * half.y), line, 1.2, true)
	_st._centred(c, "THE SKY AT 21 CENTIMETRES", 380, d.x, 25, Color("e6e2d2"))
	_st._centred(c, "R.R.O.  HI SURVEYS 1 - 6", 402, d.x, 14, Color("9fb0b8"))


## A photo that was exposed for hours: the stars draw circles around the pole.
func _draw_trails(c: Control, d: Vector2) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, d), Station.PAPER)
	var pic := Rect2(12, 12, d.x - 24, d.y - 24)
	for i in 8:
		c.draw_rect(Rect2(pic.position + Vector2(0, i * pic.size.y / 8.0), Vector2(pic.size.x, pic.size.y / 8.0 + 0.5)), Color("0d1a30").lerp(Color("2c4a62"), i / 7.0))
	var dice := RandomNumberGenerator.new()
	dice.seed = 90
	var pole := Vector2(206, 74)
	for i in 95:
		var r := 5.0 + i * 2.6
		var from := dice.randf() * TAU
		var tone := Color("dfe6ea").lerp([Color("e8c79a"), Color("9fc0e6")][i % 2], dice.randf() * 0.7)
		var last := Vector2.INF
		for k in 25:
			var at := pole + Vector2.from_angle(from + k * 0.050) * r
			if last.is_finite() and pic.has_point(at) and pic.has_point(last):
				c.draw_line(last, at, Color(tone, dice.randf_range(0.65, 0.75)), 1.3, true)
			last = at
	c.draw_colored_polygon(PackedVector2Array([Vector2(12, 190), Vector2(58, 160), Vector2(92, 176), Vector2(150, 140), Vector2(204, 178), Vector2(262, 164), Vector2(d.x - 12, 184), Vector2(d.x - 12, d.y - 12), Vector2(12, d.y - 12)]), Color("0a1118"))
	c.draw_rect(Rect2(66, 193, 34, 13), Color("131c22"))
	c.draw_rect(Rect2(74, 197, 6, 5), Color("ffcf7a"))
