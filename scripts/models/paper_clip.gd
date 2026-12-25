class_name PaperClip
extends RefCounted
## A paper clip, lying flat.

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var wire := []
	for p in [[-6, 2.2], [8, 2.2], [10.5, 0], [8, -2.2], [-10, -2.2], [-13.5, 0.9], [-10, 4], [10, 4], [14, 0.5], [10, -3.4], [-3, -3.4]]:
		wire.append(Vector3(p[0], 0, p[1]) * 0.00105)
	_ws._mesh(Shapes.tube(wire, 0.0006, 2, 5), _ws._mat(Color("a4a6a6"), 0.25), Vector3(0, 0.0014, 0), n)
