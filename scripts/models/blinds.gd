class_name Blinds
extends RefCounted
## A Venetian blind, pulled all the way up, so that you can see the sky: the slats lie stacked on the
## bottom rail. n is at the top, in the middle, on the wall.

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var cream := _ws._mat(Workshop.BEIGE, 0.5)
	var shade := _ws._mat(Workshop.BEIGE_DARK, 0.5)
	var cord := _ws._mat(Workshop.PAPER)
	const OUT := 0.023  # from the wall
	var rail := PackedVector2Array([Vector2(-0.024, -0.016), Vector2(0.02, -0.016), Vector2(0.024, -0.013), Vector2(0.024, 0.009),
		Vector2(0.02, 0.012), Vector2(0.018, 0.016), Vector2(-0.024, 0.016)])
	_ws._mesh(Shapes.moulding(rail, 2.35), cream, Vector3(0, -0.016, OUT), n)
	for x in [-1.172, 1.172]:
		_ws._box(Vector3(0.01, 0.036, 0.051), Vector3(x, -0.016, OUT), shade, n)

	# Each slat is thin sheet metal that arches a little from front to back.
	var slat := PackedVector2Array()
	for i in 5:
		var k := 1.0 - i * 0.5
		slat.append(Vector2(k * 0.0225, 0.0032 * (1.0 - k * k)))
	for i in 5:
		var k := i * 0.5 - 1.0
		slat.append(Vector2(k * 0.0225, 0.0032 * (1.0 - k * k) - 0.0011))
	slat.append(slat[0])
	var arrays := Shapes.moulding(slat, 2.34)
	var y := -0.044
	for i in 18:
		_ws._mesh(arrays, shade if i % 2 else cream, Vector3((i * 7 % 5 - 2) * 0.0008, y, OUT), n).rotation.x = 0.04
		y -= 0.0018
	_ws._mesh(Shapes.loft([[0.05, 0.012, 0.005, -1.17], [0.05, 0.012, 0.005, 1.17]]), cream, Vector3(0, y - 0.005, OUT), n).rotation.y = PI * 0.5

	# Ladder cords hold the slats.
	for x in [-0.98, -0.34, 0.34, 0.98]:
		for z in [-0.0245, 0.0252]:
			_ws._box(Vector3(0.0022, -0.032 - y, 0.0016), Vector3(x, (y - 0.032) * 0.5, OUT + z), cord, n, 0.0)
		_ws._box(Vector3(0.014, 0.007, 0.003), Vector3(x, y - 0.005, OUT + 0.025), shade, n)

	# The wand that tilts the slats, on the left, and the pull cords on the right.
	_ws._box(Vector3(0.012, 0.014, 0.012), Vector3(-1.09, -0.032, OUT + 0.028), shade, n)
	_ws._mesh(Shapes.tube([Vector3(-1.09, -0.028, OUT + 0.034), Vector3(-1.09, -0.044, OUT + 0.038), Vector3(-1.09, -0.058, OUT + 0.036)], 0.0014, 3, 5), _ws._mat(Color("b9b6a8"), 0.3), Vector3.ZERO, n)
	_ws._rod(Vector3(-1.09, -0.054, OUT + 0.036), Vector3(-1.086, -0.57, OUT + 0.034), 0.0035, _ws._mat(Color("c9c6b4"), 0.3), n)
	_ws._rod(Vector3(-1.086, -0.555, OUT + 0.034), Vector3(-1.0855, -0.60, OUT + 0.034), 0.005, _ws._mat(Color("c9c6b4"), 0.3), n, 0.0042)
	_ws._box(Vector3(0.02, 0.008, 0.006), Vector3(1.08, -0.028, OUT + 0.026), shade, n)
	for d in [-0.004, 0.004]:
		_ws._mesh(Shapes.tube([Vector3(1.08 + d, -0.026, OUT + 0.029), Vector3(1.083 + d * 1.4, -0.34, OUT + 0.036), Vector3(1.08, -0.69, OUT + 0.036)], 0.0014, 5, 5), cord, Vector3.ZERO, n)
	_ws._mesh(Shapes.lathe([[0.004, 0.0], [0.0085, 0.002], [0.0088, 0.008], [0.006, 0.026], [0.0035, 0.036], [0.0, 0.037]], 14), cream, Vector3(1.08, -0.724, OUT + 0.036), n)
