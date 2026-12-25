class_name EstateCar
extends RefCounted
## Somebody's estate car. Its nose is at +Z.

const SIZE := 2.5  ## It is this many times as large as the numbers below.

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	n.scale = Vector3.ONE * SIZE
	var paint := _ws._mat(Color("8a4d45"))
	var glass := _ws._mat(Color("3a4c5a"))
	var black := _ws._mat(Color("2a2d2f"))
	# [width, height, corner, z, y of the middle]
	_ws._mesh(Shapes.loft([[0.6, 0.13, 0.04, 0.92, 0.2], [0.68, 0.2, 0.05, 0.86, 0.225], [0.7, 0.25, 0.05, 0.4, 0.245], [0.7, 0.27, 0.05, -0.84, 0.255], [0.64, 0.2, 0.05, -0.9, 0.24]]), paint, Vector3.ZERO, n)
	_ws._mesh(Shapes.loft([[0.62, 0.02, 0.009, 0.42, 0.37], [0.56, 0.2, 0.05, 0.12, 0.46], [0.56, 0.21, 0.05, -0.74, 0.465], [0.6, 0.02, 0.009, -0.87, 0.38]]), glass, Vector3.ZERO, n)
	_ws._box(Vector3(0.5, 0.025, 0.88), Vector3(0, 0.572, -0.32), paint, n, 0.01)
	for x in [-1.0, 1.0]:
		for z in [0.1, -0.2, -0.5, -0.78]:
			_ws._rod(Vector3(x * 0.335, 0.37, z + (0.2 if z > 0.0 else 0.0)), Vector3(x * 0.265, 0.565, z), 0.015, paint, n)
		_ws._rod(Vector3(x * 0.21, 0.61, 0.0), Vector3(x * 0.21, 0.61, -0.68), 0.01, black, n)
		_ws._box(Vector3(0.05, 0.04, 0.05), Vector3(x * 0.38, 0.4, 0.26), black, n, 0.0)
		_ws._box(Vector3(0.012, 0.025, 1.5), Vector3(x * 0.352, 0.22, 0.0), black, n, 0.0)
		for z in [0.56, -0.56]:
			for part in [[0.13, 0.1, 0.0, black], [0.075, 0.104, 0.0, _ws._mat(Color("a9b2b6"))]]:
				var wheel := _ws._cylinder(part[0], part[1], Vector3(x * 0.305, 0.13, z), part[3], n, -1.0, 14)
				wheel.rotation.z = PI * 0.5
		_ws._box(Vector3(0.14, 0.07, 0.08), Vector3(x * 0.22, 0.24, 0.91), _ws._mat(Color("dfe5e2")), n, 0.0)
		_ws._box(Vector3(0.08, 0.13, 0.02), Vector3(x * 0.27, 0.27, -0.9), _ws._mat(Color("8f2f28")), n, 0.0)
	_ws._box(Vector3(0.26, 0.06, 0.08), Vector3(0, 0.24, 0.92), black, n, 0.0)
	_ws._box(Vector3(0.7, 0.05, 0.05), Vector3(0, 0.155, 0.92), black, n, 0.01)
	_ws._box(Vector3(0.7, 0.05, 0.05), Vector3(0, 0.155, -0.91), black, n, 0.01)
	_ws._box(Vector3(0.2, 0.045, 0.05), Vector3(0, 0.155, 0.98), _ws._mat(Color("dcdac8")), n, 0.0)
