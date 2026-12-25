class_name CoatRail
extends RefCounted
## An empty coat rail, with a shelf for hats above it and a shoehorn on one of its hooks. The wall is at
## z = 0, and the floor at y = 0.

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	_ws._mesh(Shapes.halo(Vector2(0.99, 0.09), 0.03, 0.7), _ws._blob, Vector3(0, 1.708, 0.0012), n)
	# The board, with a wide bevel all round.
	var wood := _ws._pine(n, Vector3.RIGHT)
	_ws._mesh(Shapes.loft([[0.972, 0.082, 0.004, 0.022], [0.978, 0.088, 0.005, 0.0212], [1.0, 0.110, 0.006, 0.013], [1.0, 0.110, 0.006, 0.0]], true, false), wood, Vector3(0, 1.72, 0), n)
	for x: float in [-0.445, 0.445]:
		_ws._screw(Vector3(x, 1.72, 0.022), 0.0055, n)
	for i in 5:
		_build_coat_hook(Vector3((i - 2) * 0.19, 1.72, 0.022), n)
	_build_hat_shelf(n)
	_build_shoehorn(Vector3(0.38, 1.72, 0.022), n)


## A cast double hook: a long arm for hats and a short one for coats, both with a ball at the end.
func _build_coat_hook(at: Vector3, rail: Node3D) -> void:
	var iron := _ws._mat(Color("70757a"), 0.4)
	_ws._mesh(Shapes.loft([[0.021, 0.075, 0.0103, 0.0055], [0.026, 0.080, 0.0128, 0.0]], true, false), iron, at, rail)
	for y: float in [-0.029, 0.029]:
		_ws._screw(at + Vector3(0, y, 0.0055), 0.0040, rail)
	# A boss, where both arms grow out of the plate.
	_ws._mesh(Shapes.turned([[0.0095, 0.0], [0.0088, 0.006], [0.0070, 0.011], [0.0, 0.0125]], 10), iron, at + Vector3(0, 0, 0.004), rail).rotation.x = PI * 0.5
	var long := [Vector3(0, 0.002, 0.010), Vector3(0, 0.001, 0.034), Vector3(0, 0.013, 0.060), Vector3(0, 0.040, 0.076)]
	var short := [Vector3(0, -0.002, 0.010), Vector3(0, -0.018, 0.022), Vector3(0, -0.030, 0.034), Vector3(0, -0.027, 0.047), Vector3(0, -0.014, 0.052)]
	_ws._mesh(Shapes.tube(long, 0.0052, 3, 7), iron, at, rail)
	_ws._mesh(Shapes.tube(short, 0.0048, 2, 7), iron, at, rail)
	_ws._ball(0.0098, at + long[-1] + Vector3(0, 0.005, 0.002), iron, rail, 10)
	_ws._ball(0.0082, at + short[-1] + Vector3(0, 0.004, 0), iron, rail, 10)


## Bars to lay hats and gloves on, on two brackets.
func _build_hat_shelf(rail: Node3D) -> void:
	var iron := _ws._mat(Color("70757a"), 0.4)
	for x: float in [-0.40, 0.40]:
		_ws._mesh(Shapes.loft([[0.024, 0.118, 0.010, 0.005], [0.028, 0.122, 0.012, 0.004], [0.028, 0.122, 0.012, 0.0]], true, false), iron, Vector3(x, 1.862, 0), rail)
		for y: float in [1.818, 1.890]:
			_ws._screw(Vector3(x, y, 0.005), 0.0045, rail)
		# The arm, which turns up at the front so that nothing rolls off, and the stay under it.
		_ws._box(Vector3(0.010, 0.016, 0.232), Vector3(x, 1.905, 0.120), iron, rail, 0.002)
		_ws._mesh(Shapes.tube([Vector3(x, 1.905, 0.232), Vector3(x, 1.912, 0.248), Vector3(x, 1.938, 0.256)], 0.0055, 3, 8), iron, Vector3.ZERO, rail)
		_ws._mesh(Shapes.tube([Vector3(x, 1.838, 0.004), Vector3(x, 1.850, 0.050), Vector3(x, 1.878, 0.110), Vector3(x, 1.900, 0.165)], 0.0045, 3, 8), iron, Vector3.ZERO, rail)
	for bar: Vector2 in [Vector2(0.045, 1.919), Vector2(0.100, 1.919), Vector2(0.155, 1.919), Vector2(0.210, 1.919), Vector2(0.257, 1.943)]:
		_ws._mesh(Shapes.tube([Vector3(-0.47, bar.y, bar.x), Vector3(0.47, bar.y, bar.x)], 0.0068, 1, 8), _ws._mat(Color("b4b8ba"), 0.25), Vector3.ZERO, rail)
		for s: float in [-1.0, 1.0]:
			_ws._ball(0.0092, Vector3(s * 0.470, bar.y, bar.x), iron, rail, 8)


## A long shoehorn of beech, on a loop of cord round the short arm of a hook.
func _build_shoehorn(hook: Vector3, rail: Node3D) -> void:
	var n := Node3D.new()
	rail.add_child(n)
	n.position = hook + Vector3(0, -0.034, 0.036)
	n.rotation = Vector3(0.055, 0.25, 0.02)
	var rows: Array[PackedVector3Array] = []
	# Going up: [y, half the width, half the thickness, how hollow it is]
	for q: Array in [[-0.500, 0.004, 0.0006, 0.0], [-0.499, 0.013, 0.0010, 0.003], [-0.492, 0.0195, 0.0014, 0.007], [-0.475, 0.0225, 0.0018, 0.010], [-0.440, 0.0225, 0.0020, 0.011],
		[-0.395, 0.0190, 0.0026, 0.009], [-0.350, 0.0140, 0.0036, 0.004], [-0.310, 0.0110, 0.0048, 0.0], [-0.220, 0.0100, 0.0052, 0.0], [-0.120, 0.0115, 0.0052, 0.0],
		[-0.078, 0.0125, 0.0050, 0.0], [-0.066, 0.0105, 0.0044, 0.0], [-0.061, 0.0060, 0.0030, 0.0], [-0.0600, 0.0004, 0.0004, 0.0]]:
		rows.append(Boots._flat_ring(Vector3(0, q[0], 0), q[1], q[2], -q[3]))
	_ws._mesh(Boots._plain(Boots._skinned(rows, [])), _ws._mat(Color("9a7146"), 0.5), Vector3.ZERO, n)
	var cord := _ws._mat(Color("4a3524"))
	_ws._mesh(Shapes.tube([Vector3(0, -0.076, -0.0065), Vector3(-0.004, -0.045, -0.004), Vector3(-0.007, -0.012, 0.0), Vector3(0, 0.0052, 0.0), Vector3(0.007, -0.012, 0.0), Vector3(0.004, -0.045, 0.004), Vector3(0, -0.076, 0.0065)], 0.0013, 4, 6),
		cord, Vector3.ZERO, n)
	for s: float in [-1.0, 1.0]:
		_ws._mesh(Shapes.turned([[0.0034, 0.0], [0.0028, 0.0012], [0.0, 0.0014]], 10), cord, Vector3(0, -0.076, s * 0.0046), n).rotation.x = s * PI * 0.5
