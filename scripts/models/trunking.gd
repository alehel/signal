class_name Trunking
extends RefCounted
## Plastic cable trunking behind the desk, painted over with the wall, with sockets in it. n is in the middle
## of it, on the wall.

const LONG := 3.9

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var body := _ws._mat(Color("8f8e76"), 0.6)
	var seam := _ws._mat(Color("5e5b4d"), 0.6)
	var half := PackedVector2Array([Vector2(0.03, 0.03), Vector2(0.03, 0.033), Vector2(0.036, 0.033), Vector2(0.036, 0.046), Vector2(0.032, 0.05), Vector2(0.0, 0.05)])
	var lid := PackedVector2Array([Vector2(0.03, -0.03), Vector2(0.038, -0.03), Vector2(0.041, -0.027), Vector2(0.041, 0.027), Vector2(0.038, 0.03), Vector2(0.03, 0.03)])
	var profile := PackedVector2Array()
	for i in half.size():
		var q := half[half.size() - 1 - i]
		profile.append(Vector2(q.x, -q.y))
	profile.append_array(lid.slice(1))
	profile.append_array(half.slice(1))
	_ws._mesh(Shapes.moulding(profile, LONG), body, Vector3.ZERO, n)
	for side in [-1.0, 1.0]:
		_ws._box(Vector3(0.006, 0.104, 0.044), Vector3(side * LONG * 0.5, 0, 0.022), body, n, 0.002)
	for y in [-0.0315, 0.0315]:
		_ws._mesh(Shapes.moulding(PackedVector2Array([Vector2(0.0306, y - 0.0015), Vector2(0.0306, y + 0.0015)]), LONG), seam, Vector3.ZERO, n)

	for x in [-0.5085, -0.4315, 0.7715, 0.8485]:
		_ws._socket(Vector3(x, 0, 0.041), n)
	# Two network outlets beside the desk sockets, one with its shutter pushed in.
	var net := Vector3(0.942, 0, 0.041)
	_ws._box(Vector3(0.074, 0.07, 0.008), net + Vector3(0, 0, 0.003), _ws._mat(Color("bdb89f"), 0.5), n, 0.0025)
	for x in [-0.016, 0.016]:
		_ws._box(Vector3(0.022, 0.024, 0.003), net + Vector3(x, -0.004, 0.0075), _ws._mat(Color("a7a28a"), 0.5), n)
		_ws._box(Vector3(0.014, 0.011, 0.001), net + Vector3(x, -0.005, 0.0092), _ws._mat(Workshop.BLACK, 0.6), n, 0.0)
	_ws._box(Vector3(0.05, 0.008, 0.0012), net + Vector3(0, 0.022, 0.0075), _ws._mat(Workshop.PAPER), n, 0.0)
	# Something is plugged in; its lead drops behind the desk.
	var plug := Vector3(0.8485, 0, 0.0515)
	_ws._mesh(Shapes.lathe([[0.0165, 0.0], [0.0175, 0.003], [0.017, 0.012], [0.012, 0.018], [0.0, 0.019]], 20), _ws._mat(Workshop.BLACK, 0.4), plug, n).rotation.x = PI * 0.5
	_ws._mesh(Shapes.tube([plug + Vector3(0, -0.01, 0.012), plug + Vector3(0.001, -0.03, 0.012), plug + Vector3(0.006, -0.09, 0.006), plug + Vector3(-0.004, -0.26, 0.004)], 0.0035, 5), _ws._mat(Workshop.BLACK, 0.6), Vector3.ZERO, n)
