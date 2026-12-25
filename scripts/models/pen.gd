class_name Pen
extends RefCounted
## A ballpoint along +Y: a cheap one with its cap on, cap up, or one that clicks, button up.

enum {CAPPED, CLICK}

var _kind: int
var _color: Color
var _ws: Workshop


func _init(workshop: Workshop, kind: int, color: Color) -> void:
	_ws = workshop
	_kind = kind
	_color = color


func build(n: Node3D) -> void:
	if _kind == CAPPED:
		_build_capped(n)
	else:
		_build_click(n)


func _build_capped(n: Node3D) -> void:
	_ws._mesh(Shapes.turned([[0.0016, 0.0], [0.0040, 0.006], [0.0040, 0.110]], 6, true), _ws._mat(Color("c9c5b5"), 0.4), Vector3.ZERO, n)
	var cap := _ws._mat(_color, 0.4)
	_ws._mesh(Shapes.turned([[0.0046, 0.096], [0.0049, 0.0970], [0.0049, 0.1000], [0.0046, 0.1010], [0.0043, 0.1440], [0.0036, 0.1500], [0.0024, 0.1520], [0.0, 0.1525]], 14), cap, Vector3.ZERO, n)
	_ws._box(Vector3(0.0034, 0.0026, 0.0040), Vector3(0, 0.1470, 0.0055), cap, n, 0.0005)
	_ws._box(Vector3(0.0034, 0.0380, 0.0014), Vector3(0, 0.1295, 0.0071), cap, n, 0.0006)


func _build_click(n: Node3D) -> void:
	var barrel := _ws._mat(_color, 0.4)
	var steel := _ws._mat(Color("a4a6a6"), 0.25)
	_ws._mesh(Shapes.turned([[0.0008, 0.0], [0.0012, 0.003], [0.0030, 0.011]], 14), steel, Vector3.ZERO, n)
	_ws._mesh(Shapes.turned([[0.0034, 0.011], [0.0044, 0.022], [0.0047, 0.045], [0.0046, 0.072]], 16), barrel, Vector3.ZERO, n)
	_ws._mesh(Shapes.turned([[0.0050, 0.072], [0.0050, 0.0755]], 16), steel, Vector3.ZERO, n)
	_ws._mesh(Shapes.turned([[0.0046, 0.0755], [0.0046, 0.124], [0.0038, 0.1275], [0.0022, 0.1280]], 16), barrel, Vector3.ZERO, n)
	_ws._mesh(Shapes.turned([[0.0021, 0.127], [0.0021, 0.1360], [0.0016, 0.1370], [0.0, 0.1372]], 12), steel, Vector3.ZERO, n)
	_ws._box(Vector3(0.0036, 0.0020, 0.0040), Vector3(0, 0.1210, 0.0050), steel, n, 0.0004)
	_ws._box(Vector3(0.0036, 0.0400, 0.0010), Vector3(0, 0.1020, 0.0066), steel, n, 0.0004)
