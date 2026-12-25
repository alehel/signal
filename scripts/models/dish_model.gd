class_name DishModel
extends RefCounted
## The big dish as somebody built it from a kit.

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var white := _ws._mat(Color("d5d3c6"), 0.5)
	var grey := _ws._mat(Color("7f867f"), 0.5)
	_ws._cylinder(0.060, 0.012, Vector3(0, 0.006, 0), _ws._mat(Color("5a3d26"), 0.4), n, 0.056, 28)
	_ws._cylinder(0.026, 0.085, Vector3(0, 0.054, 0), white, n, 0.016, 8)
	_ws._box(Vector3(0.050, 0.026, 0.030), Vector3(0, 0.104, 0), grey, n, 0.003)
	var head := Node3D.new()
	n.add_child(head)
	head.position = Vector3(0, 0.128, 0.006)
	head.rotation.x = 0.85
	_ws._mesh(Shapes.turned([[0.0, -0.004], [0.040, 0.004], [0.075, 0.024], [0.098, 0.046], [0.098, 0.049], [0.074, 0.028], [0.040, 0.008], [0.0, 0.0]], 36), white, Vector3.ZERO, head)
	for i in 3:
		var a := i * TAU / 3.0 + 0.4
		_ws._rod(Vector3(cos(a) * 0.082, 0.034, sin(a) * 0.082), Vector3(0, 0.098, 0), 0.0016, grey, head)
	_ws._cylinder(0.009, 0.014, Vector3(0, 0.098, 0), grey, head, -1.0, 14)
