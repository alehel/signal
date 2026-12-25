class_name LightSwitch
extends RefCounted
## A switch for a ceiling light: a plate with a rocker in a recess.

var _rocker: Node3D
var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	_ws._mesh(Shapes.loft([[0.074, 0.114, 0.007, 0.009], [0.08, 0.12, 0.009, 0.006], [0.08, 0.12, 0.009, 0.0]], true, false), _ws._mat(Workshop.BEIGE, 0.5), Vector3.ZERO, n)
	_ws._box(Vector3(0.034, 0.058, 0.002), Vector3(0, 0, 0.0088), _ws._mat(Color("6d654f")), n, 0.0)
	_rocker = Node3D.new()
	n.add_child(_rocker)
	_ws._moving.append(_rocker)
	_rocker.position.z = 0.0105
	press(false)
	_ws._box(Vector3(0.03, 0.054, 0.007), Vector3.ZERO, _ws._mat(Color("e0d8c0"), 0.4), _rocker, 0.002)
	for y in [-0.045, 0.045]:
		_ws._screw(Vector3(0, y, 0.009), 0.0032, n)


func press(on: bool) -> void:
	_rocker.rotation.x = 0.09 if on else -0.09
