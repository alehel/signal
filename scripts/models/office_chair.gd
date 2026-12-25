class_name OfficeChair
extends RefCounted
## The office chair in the control room: cloth on a moulded shell, with arms, a lever for the height and castors.
## You sit down on it facing -Z.

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var cloth := _ws._mat(Color("6f4350"))
	var piping := _ws._mat(Color("4c2c37"))
	var shell := _ws._mat(Color("37383c"), 0.5)
	# The seat curves down at the front, under your knees, and is hollow in the middle.
	var seat := func(v: Vector3) -> Vector3:
		var k := maxf(0.0, (v.y - 0.06) / 0.175)
		var hollow := 0.009 * (1.0 - pow(v.x / 0.245, 2.0)) * (1.0 - pow(v.y / 0.235, 2.0)) * clampf(v.z / 0.04, 0.0, 1.0)
		return Vector3(v.x, v.y, v.z - 0.030 * k * k - hollow)
	var dims := Vector2(0.49, 0.47)
	_upholster(n, dims, 0.10, [[0.13, 0.046], [0.06, 0.044], [0.027, 0.037], [0.009, 0.024], [0.001, 0.010], [0.001, -0.006], [0.008, -0.018]],
		seat, 0.002, cloth, piping, Vector3(0, 0.48, 0), Vector3(-PI * 0.5, 0, 0))
	_ws._mesh(Shapes.cushion(dims, 0.10, [[0.02, -0.010], [0.006, -0.013], [0.004, -0.022], [0.016, -0.036], [0.05, -0.046], [0.11, -0.050]], seat),
		shell, Vector3(0, 0.48, 0), n).rotation.x = -PI * 0.5
	# The back narrows towards the top, wraps round you, and swells to support the spine.
	var back := func(v: Vector3) -> Vector3:
		var x := v.x * (0.95 - v.y * 0.32)
		return Vector3(x, v.y, v.z + 0.7 * x * x + 0.016 * exp(-pow((v.y + 0.07) / 0.09, 2.0)))
	dims = Vector2(0.44, 0.44)
	var lean := Vector3(-0.12, PI, 0)
	_upholster(n, dims, 0.11, [[0.12, 0.036], [0.055, 0.034], [0.024, 0.028], [0.008, 0.017], [0.001, 0.005], [0.001, -0.006], [0.008, -0.014]],
		back, -0.001, cloth, piping, Vector3(0, 0.83, 0.25), lean)
	_ws._mesh(Shapes.cushion(dims, 0.11, [[0.02, -0.008], [0.006, -0.010], [0.004, -0.017], [0.014, -0.028], [0.036, -0.034], [0.046, -0.034], [0.050, -0.031], [0.12, -0.031]], back),
		shell, Vector3(0, 0.83, 0.25), n).rotation = lean
	_build_frame(n, shell)
	_build_base(n, shell)


## A cushion with piping sewn round it at height `seam`.
func _upholster(n: Node3D, dims: Vector2, r: float, profile: Array, bend: Callable, seam: float, cloth: Material, piping: Material, at: Vector3, turn: Vector3) -> void:
	_ws._mesh(Shapes.cushion(dims, r, profile, bend), cloth, at, n).rotation = turn
	var cord := []
	for p in Shapes.rounded(dims, r):
		cord.append(bend.call(Vector3(p.x, p.y, seam)))
	cord.append(cord[0])
	_ws._mesh(Shapes.tube(cord, 0.0042, 1, 5), piping, at, n).rotation = turn


## What holds the seat, the back and the arms together.
func _build_frame(n: Node3D, shell: Material) -> void:
	var black := _ws._mat(Workshop.BLACK, 0.5)
	var chrome := _ws._mat(Color("a4a6a6"), 0.25)
	# The mechanism under the seat, a flat bar up to the back, and its rubber bellows.
	_ws._mesh(Shapes.loft([[0.13, 0.036, 0.008, 0.115], [0.15, 0.048, 0.010, 0.105], [0.15, 0.048, 0.010, -0.105], [0.13, 0.036, 0.008, -0.115]]), black, Vector3(0, 0.408, 0.01), n)
	var bar := _ws._mesh(Shapes.tube([Vector3(0, 0.408, 0.08), Vector3(0, 0.408, 0.20), Vector3(0, 0.428, 0.275), Vector3(0, 0.51, 0.310), Vector3(0, 0.66, 0.312), Vector3(0, 0.82, 0.306)],
		0.011, 5, 8), black, Vector3.ZERO, n)
	bar.scale.x = 2.4
	var folds := [[0.013, 0.0]]
	for i in 8:
		folds.append([0.0175, 0.006 + i * 0.018])
		folds.append([0.0138, 0.015 + i * 0.018])
	var boot := _ws._mesh(Shapes.lathe(folds, 14), shell, Vector3(0, 0.52, 0.310), n)
	boot.scale.x = 1.9
	boot.rotation.x = 0.01
	_ws._mesh(Shapes.loft([[0.060, 0.13, 0.012, 0.020], [0.070, 0.14, 0.014, 0.014], [0.090, 0.16, 0.016, -0.045]], true, false), shell, Vector3(0, 0.83, 0.302), n).rotation.x = 0.12
	_ws._mesh(Shapes.lathe([[0.010, 0.0], [0.010, 0.012], [0.021, 0.014], [0.023, 0.018], [0.022, 0.030], [0.018, 0.034], [0.0, 0.035]], 18), black, Vector3(0, 0.80, 0.312), n).rotation.x = PI * 0.5
	# The lever for the height on your right, and the knob for the springs in front.
	_ws._mesh(Shapes.tube([Vector3(0.06, 0.405, -0.05), Vector3(0.17, 0.405, -0.055), Vector3(0.225, 0.398, -0.06)], 0.0045, 4, 8), chrome, Vector3.ZERO, n)
	var paddle := _ws._mesh(Shapes.loft([[0.014, 0.008, 0.0035, 0.034], [0.026, 0.011, 0.005, 0.028], [0.024, 0.012, 0.005, -0.010], [0.012, 0.010, 0.004, -0.030]], true, true, true), shell, Vector3(0.247, 0.394, -0.062), n)
	paddle.rotation = Vector3(0.12, PI * 0.5 + 0.1, 0)
	_ws._mesh(Shapes.lathe([[0.012, 0.0], [0.012, 0.010], [0.024, 0.012], [0.026, 0.016], [0.026, 0.032], [0.022, 0.036], [0.0, 0.036]], 20), shell, Vector3(0, 0.405, -0.10), n).rotation.x = -PI * 0.5
	for x: float in [-1.0, 1.0]:
		var arm := _ws._mesh(Shapes.tube([Vector3(x * 0.10, 0.422, 0), Vector3(x * 0.22, 0.420, 0), Vector3(x * 0.278, 0.440, 0), Vector3(x * 0.300, 0.500, 0), Vector3(x * 0.302, 0.59, 0), Vector3(x * 0.300, 0.648, 0)],
			0.0095, 4, 8), black, Vector3(0, 0, 0.045), n)
		arm.scale.z = 2.3
		_ws._box(Vector3(0.040, 0.014, 0.19), Vector3(x * 0.3, 0.648, 0.03), black, n, 0.004)
		# The pad: soft, and rounded over at the front.
		var pad := []
		for p in [[0.128, 0.5, 0.45, 0.0], [0.126, 0.74, 0.70, 0.0], [0.118, 0.93, 0.92, 0.0], [0.100, 1.0, 1.0, 0.0], [-0.08, 1.0, 1.0, 0.0], [-0.115, 0.92, 0.88, -0.003], [-0.125, 0.76, 0.68, -0.006], [-0.128, 0.5, 0.42, -0.008]]:
			var h: float = 0.030 * p[2]
			pad.append([0.056 * p[1], h, h * 0.48, p[0], p[3]])
		_ws._mesh(Shapes.loft(pad, true, true, true), shell, Vector3(x * 0.3, 0.667, 0.03), n)


## A gas column in a telescopic cover, on five legs with twin wheels.
func _build_base(n: Node3D, shell: Material) -> void:
	var black := _ws._mat(Workshop.BLACK, 0.5)
	var tyre := _ws._mat(Color("37383b"), 0.5)
	_ws._cylinder(0.014, 0.10, Vector3(0, 0.36, 0), _ws._mat(Color("a4a6a6"), 0.25), n, -1.0, 16)
	_ws._mesh(Shapes.lathe([[0.036, 0.13], [0.036, 0.208], [0.0345, 0.211], [0.031, 0.211], [0.031, 0.274], [0.0295, 0.277], [0.026, 0.277], [0.026, 0.333], [0.0245, 0.336], [0.014, 0.336]], 20), shell, Vector3.ZERO, n)
	_ws._mesh(Shapes.lathe([[0.040, 0.080], [0.052, 0.086], [0.054, 0.120], [0.050, 0.134], [0.036, 0.141]], 20), black, Vector3.ZERO, n)
	for i in 5:
		var leg := Node3D.new()
		n.add_child(leg)
		leg.rotation.y = PI * 0.5 - i * TAU / 5.0
		_ws._mesh(Shapes.loft([[0.016, 0.012, 0.005, 0.306, 0.0765], [0.028, 0.021, 0.009, 0.301, 0.0770], [0.033, 0.025, 0.010, 0.280, 0.0790],
			[0.038, 0.033, 0.013, 0.15, 0.0965], [0.046, 0.040, 0.015, 0.04, 0.1080]], true, false, true), black, Vector3.ZERO, leg)
		var castor := Node3D.new()
		leg.add_child(castor)
		castor.position = Vector3(0, 0, 0.288)
		castor.rotation.y = [0.5, 2.2, -0.9, 3.4, 1.3][i]
		_ws._cylinder(0.007, 0.03, Vector3(0, 0.055, 0), _ws._mat(Color("a4a6a6"), 0.25), castor, -1.0, 10)
		for x: float in [-1.0, 1.0]:
			var wheel := _ws._mesh(Shapes.lathe([[0.022, 0.0], [0.0255, 0.003], [0.0255, 0.012], [0.021, 0.0155], [0.0165, 0.013], [0.0, 0.0145]], 14), tyre, Vector3(x * 0.004, 0.0255, 0.014), castor)
			wheel.rotation.z = -x * PI * 0.5
		# The hood between and over the wheels.
		var rows: Array[PackedVector3Array] = []
		for j in 9:
			var a := lerpf(-0.25, PI * 0.80, j / 8.0)
			var row := PackedVector3Array()
			for k: Vector2 in [Vector2(-0.0205, 0.0250), Vector2(-0.0185, 0.0285), Vector2(0.0185, 0.0285), Vector2(0.0205, 0.0250)]:
				row.append(Vector3(k.x, 0.0255 + sin(a) * k.y, 0.014 - cos(a) * k.y))
			rows.append(row)
		_ws._mesh(Shapes.grid(rows), black, Vector3.ZERO, castor)
