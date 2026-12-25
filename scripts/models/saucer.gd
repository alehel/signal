class_name Saucer
extends RefCounted
## A saucer, with a spoon on it that has been used.

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var china := _ws._mat(Color("d2cdbb"), 0.4)
	_ws._mesh(Shapes.turned([[0.030, 0.0], [0.034, 0.002], [0.056, 0.0105], [0.0585, 0.0120], [0.0585, 0.0132], [0.0570, 0.0136], [0.0540, 0.0124], [0.0330, 0.0056], [0.0250, 0.0050], [0.0235, 0.0040], [0.0, 0.0040]], 36), china, Vector3.ZERO, n)
	_ws._mesh(Shapes.turned([[0.0552, 0.01325], [0.0530, 0.01235]], 36), _ws._mat(Color("3f6478"), 0.4), Vector3(0, 0.0003, 0), n)
	_spoon(Vector3(-0.006, 0.0090, 0.002), 0.42, n)


## A teaspoon, resting with its bowl at `at` and its handle on the rim of the saucer.
func _spoon(at: Vector3, turn: float, n: Node3D) -> void:
	var steel := _ws._mat(Color("a4a6a6"), 0.25)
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
	_ws._mesh(Shapes.grid(rows, 0.2), steel, Vector3.ZERO, s)
	_ws._mesh(Shapes.turned([[0.0070, 0.0], [0.0, 0.0002]], 16), _ws._mat(Color("4a2712"), 0.25), Vector3(0.0010, -0.0022, 0), s).scale = Vector3(1.4, 1.0, 1.0)
	# The handle narrows at the neck, widens to its end, and rises over the rim.
	rows = []
	for q: Array in [[0.0200, 0.0032, 0.0030], [0.0270, 0.0042, 0.0022], [0.0400, 0.0060, 0.0022], [0.0600, 0.0082, 0.0028], [0.0800, 0.0098, 0.0040], [0.0960, 0.0106, 0.0050], [0.1020, 0.0107, 0.0042], [0.1045, 0.0106, 0.0018]]:
		var row := PackedVector3Array()
		for side in [[-1.0, -0.0010], [-0.6, 0.0004], [0.0, 0.0008], [0.6, 0.0004], [1.0, -0.0010]]:
			row.append(Vector3(q[0], q[1] + side[1], side[0] * q[2]))
		rows.append(row)
	_ws._mesh(Shapes.grid(rows, 0.2), steel, Vector3.ZERO, s)
