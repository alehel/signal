class_name Pencil
extends RefCounted
## A wooden pencil along +Y, with its sharpened end up, or else its eraser.

var _color: Color
var _length: float
var _is_point_up: bool
var _ws: Workshop


func _init(workshop: Workshop, color: Color, length: float, is_point_up: bool) -> void:
	_ws = workshop
	_color = color
	_length = length
	_is_point_up = is_point_up


func build(n: Node3D) -> void:
	var one := Node3D.new()
	n.add_child(one)
	if not _is_point_up:
		one.rotation.x = PI
		one.position.y = _length
	var paint := _ws._mat(_color, 0.5)
	_ws._mesh(Shapes.turned([[0.0039, 0.016], [0.0039, _length - 0.0185]], 6, true), paint, Vector3.ZERO, one)
	# Sharpening cuts deeper into the flats than the corners, so the paint ends in a collar.
	_ws._mesh(Shapes.turned([[0.0039, _length - 0.0185], [0.0034, _length - 0.0170]], 6, true), paint, Vector3.ZERO, one)
	_ws._mesh(Shapes.turned([[0.0034, _length - 0.0172], [0.0010, _length - 0.0035]], 14), _ws._mat(Color("c9a274")), Vector3.ZERO, one)
	_ws._mesh(Shapes.turned([[0.0010, _length - 0.0035], [0.0003, _length]], 8), _ws._mat(Color("2a2a2c"), 0.4), Vector3.ZERO, one)
	var band := [[0.0036, 0.0055]]
	for y in [0.0070, 0.0135]:
		band.append_array([[0.0040, y], [0.0040, y + 0.0007], [0.0037, y + 0.0011]])
	band.append([0.0040, 0.0168])
	_ws._mesh(Shapes.turned(band, 12), _ws._mat(Color("a4a6a6"), 0.25), Vector3.ZERO, one)
	_ws._mesh(Shapes.turned([[0.0, 0.0], [0.0022, 0.0003], [0.0032, 0.0014], [0.0034, 0.0060]], 14), _ws._mat(Color("b8766c")), Vector3.ZERO, one)
