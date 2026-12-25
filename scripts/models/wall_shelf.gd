class_name WallShelf
extends RefCounted
## A wooden shelf on two steel brackets. Its top is at n, against the wall.

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	_ws._box(Vector3(0.95, 0.032, 0.258), Vector3(0, -0.016, 0.1375), _ws._grained(Color("7a5233"), "wood", 3.0), n, 0.002)
	_ws._box(Vector3(0.95, 0.030, 0.004), Vector3(0, -0.016, 0.2675), _ws._mat(Color("80583a"), 0.5), n, 0.0015)
	# Pressed steel brackets, screwed to the wall and to the board.
	var metal := _ws._mat(Color("8f8d80"), 0.5)
	var steel := _ws._mat(Color("b4b8ba"), 0.25)
	for x in [-0.33, 0.33]:
		_ws._box(Vector3(0.028, 0.175, 0.004), Vector3(x, -0.1195, 0.002), metal, n, 0.0012)
		_ws._box(Vector3(0.028, 0.004, 0.220), Vector3(x, -0.034, 0.111), metal, n, 0.0012)
		_ws._mesh(Shapes.tube([Vector3(x, -0.180, 0.004), Vector3(x, -0.150, 0.029), Vector3(x, -0.066, 0.159), Vector3(x, -0.036, 0.189)], 0.0055, 4, 8), metal, Vector3.ZERO, n)
		for y in [0.060, 0.192]:
			_ws._mesh(Shapes.lathe([[0.006, 0.0], [0.005, 0.002], [0.0, 0.003]], 12), steel, Vector3(x, -y, 0.004), n).rotation.x = PI * 0.5
