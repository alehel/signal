class_name Bag
extends RefCounted
## A full plastic bag that lies flat, with its name on the top and a seam at both ends.

## What it says, its colour, and that of the print.
const GRIT := ["GRIT", Color("9a8b6c"), Color("4a3f2c")]
const SALT := ["SALT", Color("d3d5d0"), Color("2f5f94")]

var _kind: Array
var _ws: Workshop


func _init(workshop: Workshop, kind: Array) -> void:
	_ws = workshop
	_kind = kind


func build(n: Node3D) -> void:
	var sag := func(v: Vector3) -> Vector3:
		var edge := smoothstep(0.20, 0.31, absf(v.y))
		return Vector3(v.x * (1.0 - 0.05 * edge), v.y, 0.055 + (v.z - 0.055) * (1.0 - 0.55 * edge) + 0.003 * sin(v.x * 31.0 + v.y * 23.0) * float(v.z > 0.08))
	_ws._mesh(Shapes.cushion(Vector2(0.44, 0.62), 0.06, [[0.10, 0.118], [0.05, 0.116], [0.02, 0.104], [0.004, 0.082], [0.0, 0.058], [0.006, 0.030], [0.03, 0.006], [0.06, 0.0]], sag),
		_ws._mat(_kind[1], 0.55), Vector3.ZERO, n).rotation.x = -PI * 0.5
	var top := Node3D.new()
	n.add_child(top)
	top.position.y = 0.1225
	top.rotation = Vector3(-PI * 0.5, PI, 0)
	_ws._text(_kind[0], Vector3(0, 0.05, 0), 0.13, _kind[2], top)
	_ws._text("25 KG", Vector3(0, -0.06, 0), 0.055, _kind[2], top)
	# The seam that closes it.
	for s in [-1.0, 1.0]:
		_ws._box(Vector3(0.38, 0.010, 0.022), Vector3(0, 0.055, s * 0.312), _ws._mat(_kind[2], 0.6), n, 0.002)
