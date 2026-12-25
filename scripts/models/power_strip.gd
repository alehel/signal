class_name PowerStrip
extends RefCounted
## Sockets on the floor for the computer, the monitor, the phone and the lamp. One is free. The cables go up
## to the hole in the desk, and to the socket in the wall.

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var white := _ws._mat(Color("c9c0a6"), 0.5)
	var grey := _ws._mat(Workshop.BEIGE_DARK, 0.5)
	var black := _ws._mat(Workshop.BLACK, 0.5)
	var hole := _ws._mat(Color("0c0b0a"))
	var flat := Vector3(-PI * 0.5, 0, 0)
	_ws._mesh(Shapes.loft([[0.352, 0.052, 0.010, 0.038], [0.358, 0.058, 0.012, 0.035], [0.362, 0.062, 0.013, 0.016]], true, false), white, Vector3.ZERO, n).rotation = flat
	_ws._mesh(Shapes.loft([[0.358, 0.058, 0.012, 0.016], [0.358, 0.058, 0.012, 0.0]], false, false), grey, Vector3.ZERO, n).rotation = flat
	# The switch, tipped to "on".
	_ws._box(Vector3(0.024, 0.003, 0.034), Vector3(-0.152, 0.0385, 0), black, n, 0.001)
	_ws._box(Vector3(0.017, 0.008, 0.027), Vector3(-0.152, 0.040, 0), _ws._mat(Color("a23b32"), 0.4), n, 0.0015).rotation.x = 0.14
	for i in 5:
		var x := -0.105 + i * 0.058
		_ws._mesh(Shapes.lathe([[0.0245, 0.037], [0.0235, 0.0402], [0.020, 0.0385]], 18), grey, Vector3(x, 0, 0), n)
		_ws._mesh(Shapes.lathe([[0.0205, 0.0386], [0.0, 0.0386]], 14), hole, Vector3(x, 0, 0), n)
		if i == 2:
			continue
		_ws._mesh(Shapes.lathe([[0.0185, 0.0385], [0.0185, 0.048], [0.0155, 0.052], [0.0145, 0.066], [0.0075, 0.074], [0.0055, 0.086]], 14), black, Vector3(x, 0, 0), n)
		# The cables gather behind the strip and go up together to the hole in the desk.
		var o := Vector3((i % 3 - 1) * 0.0085, 0, (i / 3) * 0.0085)
		_ws._mesh(Shapes.tube([Vector3(x, 0.082, 0), Vector3(x, 0.125, -0.005), Vector3(lerpf(x, 0.11, 0.55), 0.185 + i * 0.006, -0.04),
			Vector3(0.11, 0.27, -0.075) + o, Vector3(0.125, 0.45, -0.075) + o, Vector3(0.145, 0.62, -0.065) + o, Vector3(0.15, 0.705, -0.05) + o], 0.004, 4, 5), _ws._mat(Workshop.BLACK, 0.6), Vector3.ZERO, n)
	for p: Vector3 in [Vector3(0.1105, 0.285, -0.071), Vector3(0.129, 0.50, -0.069)]:
		_ws._mesh(Shapes.loft([[0.029, 0.021, 0.008, 0.003], [0.029, 0.021, 0.008, -0.003]]), _ws._mat(Color("c9c0a6"), 0.5), p, n).rotation = flat
	# Its own cable, to the socket in the wall.
	_ws._mesh(Shapes.tube([Vector3(0.178, 0.018, 0), Vector3(0.225, 0.012, 0), Vector3(0.295, 0.0065, -0.04), Vector3(0.28, 0.0065, -0.15),
		Vector3(0.34, 0.03, -0.24), Vector3(0.37, 0.17, -0.258), Vector3(0.37, 0.285, -0.262)], 0.0045, 5, 5), _ws._mat(Workshop.BLACK, 0.6), Vector3.ZERO, n)
	_ws._mesh(Shapes.loft([[0.030, 0.034, 0.012, 0.0], [0.036, 0.042, 0.014, -0.005], [0.036, 0.042, 0.014, -0.028]], true, false), black, Vector3(0.37, 0.305, -0.26), n)
	_ws._quad(Vector2(0.48, 0.18), Vector3(0, 0.0036, 0), _ws._blob, n).rotation.x = -PI * 0.5
