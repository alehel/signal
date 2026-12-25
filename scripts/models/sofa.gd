class_name Sofa
extends RefCounted
## A worn sofa, with a blanket thrown over it. It has been slept on more than sat on: the seats sag, and one
## arm has been patched. The wall is at z = 0.

const WIDE := 1.80

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var cloth := _ws._grained(Color("80603f"), "speck", 5.0)
	var under := _ws._grained(Color("634a31"), "speck", 5.0)
	var foot := _ws._mat(Color("38281c"), 0.6)
	var arm := WIDE * 0.5 - 0.09
	var inner := WIDE - 0.36
	for x in [-0.80, 0.80]:
		for z in [0.10, 0.76]:
			_ws._cylinder(0.018, 0.09, Vector3(x, 0.045, z), foot, n, 0.026, 14)
	_ws._box(Vector3(inner + 0.06, 0.21, 0.76), Vector3(0, 0.195, 0.43), under, n, 0.012)
	_ws._mesh(Shapes.loft([[WIDE - 0.20, 0.68, 0.07, 0.205], [WIDE - 0.17, 0.71, 0.085, 0.18], [WIDE - 0.17, 0.71, 0.085, 0.05], [WIDE - 0.20, 0.68, 0.07, 0.03]], true, true, true),
		cloth, Vector3(0, 0.455, 0), n)
	for side in [-1.0, 1.0]:
		_ws._mesh(Shapes.loft([[0.130, 0.460, 0.055, 0.862], [0.160, 0.490, 0.068, 0.856], [0.176, 0.506, 0.076, 0.838], [0.180, 0.510, 0.078, 0.80], [0.180, 0.510, 0.078, 0.05], [0.160, 0.490, 0.068, 0.03]], true, true, true),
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
	_ws._box(Vector3(0.088, 0.110, 0.003), Vector3.ZERO, _ws._grained(Color("5a6a72"), "speck", 6.0), patch, 0.001)
	var thread := _ws._mat(Color("d8c9a4"))
	for side in [-1.0, 1.0]:
		for i in 6:
			_ws._box(Vector3(0.010, 0.0018, 0.0012), Vector3(side * 0.043, -0.045 + i * 0.018, 0.0016), thread, patch, 0.0)
		for i in 5:
			_ws._box(Vector3(0.0018, 0.010, 0.0012), Vector3(-0.034 + i * 0.017, side * 0.054, 0.0016), thread, patch, 0.0)

	# A blanket thrown over the back, and a cushion in the corner.
	_build_blanket(Vector3(0.40, 0, 0), n)
	var plain := func(v: Vector3) -> Vector3: return v
	_cushion(Vector2(0.36, 0.36), 0.12, plain, _ws._grained(Color("3f5f63"), "speck", 5.0), Vector3(-0.53, 0.605, 0.375), Vector3(-0.34, 0.30, 0.16), n)
	_ws._book(Color("38506b"), Vector3(0.125, 0.020, 0.185), Vector3(0.10, 0.444, 0.66), 0.5, n)
	_ws._quad(Vector2(WIDE + 0.22, 1.10), Vector3(0, 0.0036, 0.44), _ws._blob, n).rotation.x = -PI * 0.5


## Something stuffed, `thick` in the middle, facing +Z.
func _cushion(dims: Vector2, thick: float, bend: Callable, m: Material, at: Vector3, turn: Vector3, parent: Node3D) -> void:
	var half := minf(dims.x, dims.y) * 0.5
	var profile := []
	for q in [[0.92, 1.0], [0.76, 0.995], [0.60, 0.985], [0.45, 0.965], [0.31, 0.925], [0.19, 0.86], [0.10, 0.76], [0.03, 0.62], [0.0, 0.46], [0.02, 0.24], [0.08, 0.08], [0.3, 0.0]]:
		profile.append([q[0] * half, q[1] * thick])
	_ws._mesh(Shapes.cushion(dims, 0.06, profile, bend), m, at, parent).rotation = turn


## Striped wool: from behind the back of the sofa, over it, and down on the cushion.
func _build_blanket(at: Vector3, n: Node3D) -> void:
	var path := [Vector2(0.018, 0.60), Vector2(0.018, 0.74), Vector2(0.030, 0.815), Vector2(0.075, 0.838), Vector2(0.150, 0.850), Vector2(0.215, 0.885), Vector2(0.285, 0.895),
		Vector2(0.345, 0.850), Vector2(0.372, 0.770), Vector2(0.382, 0.680), Vector2(0.385, 0.590), Vector2(0.390, 0.525)]
	const COLS := 26
	const ACROSS := 0.50
	var wool := [_ws._grained(Color("b9aa88"), "carpet", 5.0), _ws._grained(Color("8a3b2c"), "carpet", 5.0)]
	var point := func(i: int, j: int) -> Vector3:
		var u := float(i) / COLS - 0.5
		var hang := smoothstep(5.0, 11.0, j)
		var fold := (0.004 + 0.009 * hang) * sin(u * 34.0 + j * 0.12)
		var skew := 0.05 * hang * u + 0.035 * hang
		return at + Vector3(u * ACROSS + skew, path[j].y - 0.03 * hang * sin(u * 3.0 + 0.6), path[j].x + 0.006 + fold)
	# Each stripe is a piece of its own, along the whole length.
	for part: Array in [[0, 3, 0], [3, 6, 1], [6, 8, 0], [8, 9, 1], [9, 17, 0], [17, 18, 1], [18, 20, 0], [20, 23, 1], [23, 26, 0]]:
		var rows: Array[PackedVector3Array] = []
		for j in path.size():
			var row := PackedVector3Array()
			for i in range(part[0], part[1] + 1):
				row.append(point.call(i, j))
			rows.append(row)
		_ws._mesh(Shapes.grid(rows, 0.2), wool[part[2]], Vector3.ZERO, n)
	var yarn := _ws._mat(Color("b9aa88"))
	for i in COLS * 2:
		var end: Vector3 = (point.call(i / 2, path.size() - 1) as Vector3).lerp(point.call(i / 2 + 1, path.size() - 1), 0.5 * (i % 2) + 0.2)
		_ws._rod(end, end + Vector3(0.004 * sin(i * 2.3), -0.034, 0.003), 0.0016, yarn, n)
