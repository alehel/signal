class_name Radiator
extends RefCounted
## A panel radiator with its pipes coming up from the floor. n is on the floor, by the wall.

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var enamel := _ws._mat(Color("b9b5a2"), 0.5)
	var shade := _ws._mat(Color("8f8b7a"), 0.5)
	var chrome := _ws._mat(Color("a4a6a6"), 0.25)
	var at := Vector3(0, 0.33, 0.095)
	# Flutes are pressed into the panel, fading out towards the flat rim.
	var rows: Array[PackedVector3Array] = []
	for r in [[-0.21, -0.012, 0.0], [-0.206, -0.002, 0.0], [-0.178, 0.0, 0.0], [-0.16, 0.0, 1.0],
			[0.16, 0.0, 1.0], [0.178, 0.0, 0.0], [0.206, -0.002, 0.0], [0.21, -0.012, 0.0]]:
		var row := PackedVector3Array()
		for i in 18 * 4 + 1:
			var wave := 1.0 if i % 4 > 1 else 0.0
			row.append(Vector3(-0.48 + i / 72.0 * 0.96, float(r[1]) - 0.009 * wave * float(r[2]), r[0]))
		rows.append(row)
	_ws._mesh(Shapes.grid(rows), enamel, at, n).rotation.x = PI * 0.5
	_ws._box(Vector3(0.958, 0.41, 0.012), at + Vector3(0, 0, -0.056), shade, n)
	# Covers at the sides.
	for side in [-1.0, 1.0]:
		_ws._box(Vector3(0.004, 0.4, 0.066), at + Vector3(side * 0.481, 0, -0.033), enamel, n, 0.0015)
	# Valve with a numbered head on the left, bleed screw on the right, pipes into the floor.
	for side in [-1.0, 1.0]:
		var x: float = at.x + side * 0.51
		_ws._rod(Vector3(at.x + side * 0.48, 0.15, at.z - 0.03), Vector3(x, 0.15, at.z - 0.03), 0.009, chrome, n)
		_ws._rod(Vector3(x, 0.0, at.z - 0.03), Vector3(x, 0.165, at.z - 0.03), 0.0075, enamel, n)
		_ws._cylinder(0.013, 0.026, Vector3(x, 0.15, at.z - 0.03), chrome, n, -1.0, 6)
		_ws._mesh(Shapes.lathe([[0.02, 0.0], [0.019, 0.004], [0.009, 0.006]], 16), enamel, Vector3(x, 0.0, at.z - 0.03), n)
	_ws._mesh(Shapes.lathe([[0.012, 0.0], [0.017, 0.004], [0.019, 0.01], [0.019, 0.042], [0.016, 0.047], [0.0, 0.048]], 20), _ws._mat(Workshop.PAPER, 0.5), Vector3(at.x - 0.51, 0.165, at.z - 0.03), n)
	_ws._cylinder(0.0194, 0.003, Vector3(at.x - 0.51, 0.18, at.z - 0.03), _ws._mat(Color("4d4b44"), 0.6), n, -1.0, 20)
	_ws._cylinder(0.006, 0.012, at + Vector3(0.49, 0.18, -0.03), chrome, n, -1.0, 6).rotation.z = PI * 0.5
