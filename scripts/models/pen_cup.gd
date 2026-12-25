class_name PenCup
extends RefCounted
## A cup with pens, pencils and a steel rule in it.

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var navy := _ws._mat(Color("2b3b52"), 0.4)
	_ws._mesh(Shapes.turned([[0.0300, 0.0], [0.0318, 0.0008], [0.0325, 0.0030], [0.0338, 0.0940], [0.0346, 0.0955], [0.0348, 0.0975], [0.0340, 0.0992], [0.0326, 0.0994],
		[0.0316, 0.0982], [0.0312, 0.0950], [0.0298, 0.0040], [0.0, 0.0040]], 30), navy, Vector3.ZERO, n)
	for v in [0.012, 0.086]:
		_ws._mesh(Shapes.turned([[0.0325, v - 0.002], [0.0341, v - 0.0008], [0.0341, v + 0.0008], [0.0325, v + 0.002]], 30), _ws._mat(Color("40536e"), 0.4), Vector3.ZERO, n)
	_ws._quad(Vector2(0.13, 0.13), Vector3(0, 0.0012, 0), _ws._blob, n).rotation.x = -PI * 0.5
	for i in 7:
		var a: float = [0.5, 1.45, 2.5, 3.4, 4.2, 5.0, 5.85][i]
		var out := Vector3(cos(a), 0, sin(a))
		var foot := Vector3(0, 0.0055, 0) - out * 0.016
		var pen := _ws._stand(foot, Vector3(0, 0.0975, 0) + out * 0.0265 - foot, out.cross(Vector3.UP), n)
		match i:
			0: Pencil.new(_ws, Color("c79a33"), 0.158, true).build(pen)
			1: Pen.new(_ws, Pen.CAPPED, Color("8f3a32")).build(pen)
			2: Pen.new(_ws, Pen.CLICK, Color("23262b")).build(pen)
			3: Pencil.new(_ws, Color("3d6650"), 0.176, false).build(pen)
			4: _build_ruler(pen)
			5: Pen.new(_ws, Pen.CAPPED, Color("355a7c")).build(pen)
			6: Pencil.new(_ws, Color("c79a33"), 0.172, false).build(pen)


## A short steel rule.
func _build_ruler(n: Node3D) -> void:
	_ws._box(Vector3(0.0190, 0.1650, 0.0009), Vector3(0, 0.0825, 0), _ws._mat(Color("8e9090"), 0.4), n, 0.0002)
	for i in 15:
		var long := 0.0075 if i % 5 == 0 else 0.0045
		for side in [-1.0, 1.0]:
			_ws._box(Vector3(long, 0.0006, 0.0002), Vector3(0.0092 - long * 0.5, 0.162 - i * 0.005, side * 0.0005), _ws._mat(Workshop.BLACK), n, 0.0)
