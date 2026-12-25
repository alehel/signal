class_name Suitcase
extends RefCounted
## A suitcase of pressed fibre with leather corners, and a folded blanket beside it, to lie on top of a
## wardrobe.

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var fibre := _ws._mat(Color("525444"), 0.6)
	var leather := _ws._mat(Color("5a3a24"), 0.6)
	var brass := _ws._mat(Color("a98a4a"), 0.3)
	var case := Node3D.new()
	n.add_child(case)
	case.position.x = -0.17
	case.rotation.y = 0.07
	const SIZE := Vector3(0.58, 0.170, 0.38)
	const ROUND := 0.035
	const SEAM := 0.112
	var flat := Vector3(-PI * 0.5, 0, 0)
	_ws._mesh(Shapes.loft([[SIZE.x - 0.018, SIZE.z - 0.018, ROUND - 0.009, SIZE.y], [SIZE.x - 0.005, SIZE.z - 0.005, ROUND - 0.002, SIZE.y - 0.003], [SIZE.x, SIZE.z, ROUND, SIZE.y - 0.009],
		[SIZE.x, SIZE.z, ROUND, 0.009], [SIZE.x - 0.018, SIZE.z - 0.018, ROUND - 0.009, 0.0]]), fibre, Vector3.ZERO, case).rotation = flat
	# The rims of the lid and the case, with the dark gap between them.
	for y: float in [SEAM - 0.006, SEAM + 0.006]:
		_ws._mesh(Shapes.loft([[SIZE.x + 0.001, SIZE.z + 0.001, ROUND, y + 0.005], [SIZE.x + 0.005, SIZE.z + 0.005, ROUND + 0.002, y + 0.003], [SIZE.x + 0.005, SIZE.z + 0.005, ROUND + 0.002, y - 0.003],
			[SIZE.x + 0.001, SIZE.z + 0.001, ROUND, y - 0.005]], false, false), leather, Vector3.ZERO, case).rotation = flat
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
				_ws._mesh(Shapes.grid(rows), leather, Vector3(0, SIZE.y * 0.5, 0), case).rotation.x = PI if over else 0.0
	# Two catches, a lock in the middle, and the handle hanging down.
	var front := SIZE.z * 0.5 + 0.0025
	for s in [-1.0, 1.0]:
		var x: float = s * 0.185
		_ws._box(Vector3(0.034, 0.030, 0.003), Vector3(x, SEAM - 0.020, front), brass, case, 0.001)
		_ws._box(Vector3(0.022, 0.036, 0.005), Vector3(x, SEAM + 0.001, front + 0.004), brass, case, 0.002)
		_ws._box(Vector3(0.026, 0.014, 0.003), Vector3(x, SEAM + 0.021, front), brass, case, 0.001)
		_ws._box(Vector3(0.020, 0.024, 0.008), Vector3(s * 0.066, SEAM - 0.024, front), brass, case, 0.002)
	_ws._box(Vector3(0.028, 0.034, 0.003), Vector3(0, SEAM - 0.002, front + 0.001), brass, case, 0.001)
	_ws._mesh(Shapes.tube([Vector3(-0.066, SEAM - 0.024, front + 0.004), Vector3(-0.064, SEAM - 0.030, front + 0.016), Vector3(-0.042, SEAM - 0.046, front + 0.026), Vector3(0, SEAM - 0.050, front + 0.028),
		Vector3(0.042, SEAM - 0.046, front + 0.026), Vector3(0.064, SEAM - 0.030, front + 0.016), Vector3(0.066, SEAM - 0.024, front + 0.004)], 0.0070, 4, 8), leather, Vector3.ZERO, case)

	# The blanket: each layer is where it lies, how it is turned, how thick it is and how big.
	var wool := _ws._mat(Color("7d7058"))
	for q: Array in [[Vector3(0.322, 0.000, -0.010), -0.05, 0.032, Vector2(0.285, 0.350)], [Vector3(0.328, 0.031, -0.003), -0.02, 0.029, Vector2(0.278, 0.352)],
			[Vector3(0.319, 0.059, -0.013), -0.09, 0.031, Vector2(0.282, 0.340)], [Vector3(0.326, 0.089, -0.007), -0.04, 0.028, Vector2(0.274, 0.344)]]:
		var thick: float = q[2]
		# The top one lies loosest.
		var loose := 0.005 if q[0].y > 0.08 else 0.002
		var sag := func(v: Vector3) -> Vector3:
			return v + Vector3(0, 0, loose * (sin(v.x * 23.0 + v.y * 11.0) - cos(v.y * 14.0)) * v.z / thick)
		_ws._mesh(Shapes.cushion(q[3], 0.022, [[0.100, thick], [0.040, thick], [0.012, thick * 0.97], [0.004, thick * 0.86], [0.0, thick * 0.66], [0.0, thick * 0.36], [0.004, thick * 0.14], [0.012, thick * 0.03], [0.040, 0.0]], sag),
			wool, q[0], n).rotation = Vector3(-PI * 0.5, 0, q[1])
