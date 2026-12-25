class_name Eraser
extends RefCounted
## An eraser in its paper sleeve, worn round at one end.

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	_ws._mesh(Shapes.loft([[0.0150, 0.0060, 0.0026, 0.0250], [0.0190, 0.0095, 0.0036, 0.0235], [0.0205, 0.0112, 0.0026, 0.0200], [0.0205, 0.0112, 0.0012, -0.0200], [0.0195, 0.0102, 0.0012, -0.0208]], true, true, true),
		_ws._mat(Color("8c8a84")), Vector3(0, 0.0058, 0), n)
	for part in [[0.0216, 0.0195, -0.0072, Color("3a5673")], [0.0219, 0.0060, -0.0072, Color("85827a")]]:
		_ws._box(Vector3(part[0], part[0] * 0.565, part[1] + 0.008), Vector3(0, 0.0062, part[2]), _ws._mat(part[3], 0.6), n, 0.0006)
	_ws._quad(Vector2(0.045, 0.065), Vector3(0, 0.0012, 0), _ws._blob, n).rotation.x = -PI * 0.5
