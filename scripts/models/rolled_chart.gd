class_name RolledChart
extends RefCounted
## A rolled-up chart, pointing at you: blue inside and white outside. Its near end is at the origin.

var _r: float     ## How thick it is, from the middle,
var _long: float  ## and how long.
var _ws: Workshop


func _init(workshop: Workshop, r: float, long: float) -> void:
	_ws = workshop
	_r = r
	_long = long


func build(n: Node3D, at := Vector3.ZERO) -> void:
	_ws._mesh(Shapes.lathe([[_r, -_long], [_r, 0.0], [_r - 0.004, 0.0]], 18), _ws._mat(Color("d2cdb8")), at, n).rotation.x = PI * 0.5
	_ws._mesh(Shapes.lathe([[_r - 0.004, 0.0], [_r - 0.006, -0.05], [0.0, -0.05]], 18), _ws._mat(Color("22344c")), at, n).rotation.x = PI * 0.5
