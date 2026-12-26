class_name OfficeChair
extends RefCounted
## The office chair in the control room, in cloth with arms like hooks, and levers under the seat with markers that
## you can tell apart by touch. It is made after a real one: reference/props/office_chair/README.md has its
## measures, how it works, and pictures of this model.
## You sit down on it facing -Z.

const SEAT := 0.468     ## Where the cushion of the seat is widest. The middle of its top is at 0.50.
const LEAN := -0.13
const WARM := Color("524e4f")  ## The paint on the frame.

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var black := _ws._mat(Workshop.BLACK, 0.5)
	# The seat is a little wider in front, and rolls down there, under your knees. It is hollow in the middle.
	var seat_wide := func(y: float) -> float:
		return lerpf(0.222, 0.236, clampf((y + 0.225) / 0.45, 0.0, 1.0))
	var seat_bend := func(v: Vector3) -> Vector3:
		var k := maxf(0.0, (v.y - 0.05) / 0.175)
		var hollow := 0.008 * maxf(0.0, 1.0 - pow(v.x / 0.22, 2.0)) * maxf(0.0, 1.0 - pow(v.y / 0.21, 2.0)) * clampf(v.z / 0.03, 0.0, 1.0)
		return Vector3(v.x, v.y, v.z - 0.034 * k * k - hollow)
	_upholster(0.225, seat_wide, Vector2(0.075, 0.075), 0.62, 0.040, 0.024, seat_bend, _ws._on(n, Vector3(0, SEAT, 0))).rotation.x = -PI * 0.5
	# The black pan shows as a thin edge under the cloth.
	_ws._mesh(Shapes.cushion(Vector2(0.425, 0.415), 0.06, [[0.0, -0.016], [0.0, -0.029], [0.012, -0.034]], seat_bend),
		black, Vector3(0, SEAT, 0), n).rotation.x = -PI * 0.5

	# The back is widest low down and nearly straight at the top. It bends round you, and swells to support the spine.
	var back_wide := func(y: float) -> float:
		if y > -0.11:
			return lerpf(0.207, 0.152, pow((y + 0.11) / 0.345, 1.7))
		return lerpf(0.207, 0.150, pow((-0.11 - y) / 0.125, 2.0))
	var back_bend := func(v: Vector3) -> Vector3:
		return Vector3(v.x, v.y, v.z + 0.45 * v.x * v.x + 0.018 * exp(-pow((v.y + 0.08) / 0.10, 2.0)))
	_upholster(0.235, back_wide, Vector2(0.050, 0.030), 0.58, 0.030, 0.026, back_bend, _ws._on(n, Vector3(0, 0.755, 0.250))).rotation = Vector3(LEAN, PI, 0)
	_build_back_bar(n)
	_build_mechanism(n)
	for side: float in [-1.0, 1.0]:
		_build_arm(n, side)
	_build_base(n)


## A cushion covered in cloth, with a seam along each side. It faces +Z, and is `half` as long in both directions of Y.
## `wide` gives half of its width, before the corners are cut by `corners` (at -Y and at +Y). The seams are `seam` of that
## from the middle. It is `front` and `rear` thick from where it is widest. `bend` moves each point. Returns `n`.
func _upholster(half: float, wide: Callable, corners: Vector2, seam: float, front: float, rear: float, bend: Callable, n: Node3D) -> Node3D:
	const ENDS := [0.0, 0.003, 0.011, 0.024, 0.045, 0.075]  # how far in from each end there is a ring
	const ROUND := 0.028
	const GROOVE := 0.0055
	var along := []
	for d: float in ENDS:
		along.append(-half + d)
	for i in range(1, 6):
		along.append(lerpf(-half + ENDS[-1], half - ENDS[-1], i / 6.0))
	for i in ENDS.size():
		along.append(half - ENDS[-1 - i])
	var rings: Array[PackedVector3Array] = []
	var threads := [[], []]
	for y: float in along:
		var d := half - absf(y)
		var full: float = wide.call(y)
		var r: float = corners.x if y < 0.0 else corners.y
		var w := full - (r - sqrt(r * r - pow(r - d, 2.0)) if d < r else 0.0)
		var thick := maxf(0.12, sqrt(1.0 - pow(1.0 - d / ROUND, 2.0))) if d < ROUND else 1.0
		var s := full * seam
		var turn := minf(ROUND, (w - s - 0.008) * 0.95)
		# Half of the outline, from the side to the middle: how far out, and how thick there.
		var outline := []
		for i in 4:
			var a := i * PI / 6.0
			outline.append(Vector2(w - turn * (1.0 - cos(a)), sin(a)))
		for q: Array in [[s + 0.007, 0.0], [s, GROOVE], [s - 0.007, 0.0], [s * 0.5, 0.0], [0.0, 0.0]]:
			outline.append(Vector2(q[0], 1.0 - q[1] / front))
		var ring := PackedVector3Array()
		var last := outline.size() - 1
		for i in last * 2 + 1:
			var o: Vector2 = outline[i if i <= last else last * 2 - i]
			ring.append(bend.call(Vector3(o.x if i <= last else -o.x, y, o.y * front * thick)))
		for i in last * 2 + 1:
			var o: Vector2 = outline[i if i <= last else last * 2 - i]
			ring.append(bend.call(Vector3(-o.x if i <= last else o.x, y, -(o.y if o.x > s + 0.01 else 1.0) * rear * thick)))
		rings.append(ring)
		for k in 2:
			threads[k].append(bend.call(Vector3([-s, s][k], y, (front - GROOVE) * thick)))
	_ws._mesh(Shapes.hull(rings), _ws._mat(Color("6f4350")), Vector3.ZERO, n)
	for k in 2:
		# The seam goes on round the edge, and in under it.
		for q: Array in [[0.003, 0.45], [0.011, 0.79]]:
			threads[k].append(bend.call(Vector3([-1.0, 1.0][k] * wide.call(half) * seam, half - q[0], -q[1] * rear)))
	for thread: Array in threads:  # its bottom is darker
		_ws._mesh(Shapes.tube(thread, 0.0016, 1, 4), _ws._mat(Color("3c2029")), Vector3.ZERO, n)
	return n


## A flat bar with a slot, from the mechanism to a sleeve that holds the back in the middle.
func _build_back_bar(n: Node3D) -> void:
	var shell := _ws._mat(Color("2b2c2f"), 0.5)
	var bar := [Vector3(0, 0.402, 0.10), Vector3(0, 0.392, 0.20), Vector3(0, 0.402, 0.262), Vector3(0, 0.445, 0.300), Vector3(0, 0.52, 0.312), Vector3(0, 0.60, 0.322)]
	_ws._mesh(Shapes.swept(bar, 4, 12, _section.bind(0.0145, 0.0045, 0.4)), _ws._mat(WARM, 0.5), Vector3.ZERO, n)
	_ws._mesh(Shapes.swept(bar.slice(2), 4, 8, _section.bind(0.0032, 0.0050, 0.4)), _ws._mat(Color("0c0c0d"), 0.5), Vector3.ZERO, n)
	var sleeve := func(along: float, round_: float) -> Vector2:
		if along == 0.0:
			return Vector2.ZERO
		return _section(along, round_, lerpf(0.026, 0.030, along), 0.016, 0.45)
	_ws._mesh(Shapes.swept([Vector3(0, 0.5195, 0.312), Vector3(0, 0.520, 0.312), Vector3(0, 0.60, 0.322), Vector3(0, 0.700, 0.334), Vector3(0, 0.752, 0.330), Vector3(0, 0.776, 0.300), Vector3(0, 0.780, 0.255)],
		4, 16, sleeve), shell, Vector3.ZERO, n)
	# The knob for the height of the back, on the side towards you.
	_ws._mesh(Shapes.lathe([[0.008, 0.0], [0.008, 0.008], [0.015, 0.010], [0.0165, 0.014], [0.0155, 0.024], [0.011, 0.027], [0.0, 0.0275]], 16), shell, Vector3(0, 0.545, 0.300), n).rotation.x = -PI * 0.5


## What the seat rocks on, with the levers and the knob for the springs.
func _build_mechanism(n: Node3D) -> void:
	var black := _ws._mat(Workshop.BLACK, 0.5)
	var warm := _ws._mat(WARM, 0.5)
	_ws._mesh(Shapes.loft([[0.080, 0.044, 0.006, 0.125, -0.004], [0.104, 0.052, 0.008, 0.110], [0.104, 0.050, 0.008, -0.060, 0.002]]), warm, Vector3(0, 0.408, 0), n)
	# A smooth cover over its front end.
	_ws._mesh(Shapes.loft([[0.128, 0.052, 0.012, -0.045], [0.132, 0.054, 0.014, -0.050], [0.132, 0.052, 0.018, -0.130, 0.001], [0.128, 0.042, 0.018, -0.146, 0.003], [0.118, 0.024, 0.011, -0.154, 0.005]], true, true, true),
		black, Vector3(0, 0.404, 0), n)
	# The knob for how hard it is to lean back points down, and its end is red.
	_ws._mesh(Shapes.lobed([[0.019, 0.0], [0.0215, 0.005], [0.0205, 0.031], [0.015, 0.035], [0.013, 0.048]], 8, 0.10, 32), black, Vector3(0, 0.334, -0.085), n)
	_ws._mesh(Shapes.lathe([[0.0, -0.005], [0.014, -0.004], [0.0175, 0.0], [0.0175, 0.002]], 16), _ws._mat(Color("b5392c"), 0.5), Vector3(0, 0.334, -0.085), n)

	# On your left, two flat levers: the depth of the seat in front, and its height behind.
	for i in 2:
		var lever := Node3D.new()
		n.add_child(lever)
		lever.position = Vector3(-0.050, 0.4200, [-0.098, -0.050][i])
		lever.rotation = Vector3(0, -PI * 0.5, -0.03)
		_ws._mesh(Shapes.loft([[0.008, 0.005, 0.0024, 0.2350], [0.020, 0.009, 0.0040, 0.2310], [0.027, 0.011, 0.0045, 0.2240], [0.030, 0.012, 0.0045, 0.2150],
			[0.029, 0.012, 0.0045, 0.1500], [0.022, 0.009, 0.0040, 0.1100], [0.020, 0.008, 0.0036, 0.0]], true, false, true), black, Vector3.ZERO, lever)
		if i == 0:
			_ws._box(Vector3(0.0130, 0.0030, 0.0045), Vector3(0, 0.0068, 0.2170), _ws._mat(Color("c9b85a"), 0.5), lever, 0.0010)
		else:
			_marker(Vector3(0, 0.0055, 0.2170), Color("9a6684"), lever)
	# On your right, a round one that locks the chair as it leans.
	var rod := Node3D.new()
	n.add_child(rod)
	rod.position = Vector3(0.050, 0.4120, -0.040)
	rod.rotation = Vector3(-0.03, PI * 0.5, 0)
	_ws._barrel(Vector3.ZERO, Vector3(0, 0, 0.150), 0.0050, black, rod, 10)
	_ws._mesh(Shapes.loft([[0.018, 0.014, 0.0065, 0.2200], [0.024, 0.017, 0.0080, 0.2150], [0.023, 0.016, 0.0075, 0.1900], [0.013, 0.012, 0.0055, 0.1400], [0.010, 0.010, 0.0045, 0.1350]], true, true, true), black, Vector3.ZERO, rod)
	_marker(Vector3(0, 0.0070, 0.2080), Color("4f9a78"), rod)


## A small raised disc on a lever, to feel for.
func _marker(at: Vector3, c: Color, lever: Node3D) -> void:
	_ws._mesh(Shapes.lathe([[0.0048, 0.0], [0.0048, 0.0022], [0.0036, 0.0030], [0.0, 0.0030]], 14), _ws._mat(c, 0.5), at, lever)


## One arm: a steel tube from under the seat, and a piece of soft plastic on it that bends back like a hook.
func _build_arm(n: Node3D, side: float) -> void:
	var black := _ws._mat(Workshop.BLACK, 0.5)
	var soft := _ws._mat(Color("2b2c2f"), 0.5)
	_ws._mesh(Shapes.tube([Vector3(side * 0.045, 0.402, 0.035), Vector3(side * 0.19, 0.402, 0.035), Vector3(side * 0.255, 0.418, 0.035), Vector3(side * 0.278, 0.470, 0.035), Vector3(side * 0.280, 0.540, 0.035)],
		0.0115, 5, 10), black, Vector3.ZERO, n)
	var hook := func(along: float, round_: float) -> Vector2:
		if along == 0.0 or along == 1.0:
			return Vector2.ZERO
		# From upright and deep to flat and wide, and thinner towards the end.
		var bent := smoothstep(0.40, 0.68, along)
		var end := sqrt(clampf((1.0 - along) / 0.08, 0.0, 1.0))
		return _section(along, round_, lerpf(0.0185, 0.0230, bent) * lerpf(0.72, 1.0, end), lerpf(0.0210, lerpf(0.0115, 0.0065, clampf((along - 0.68) / 0.32, 0.0, 1.0)), bent), 0.55)
	_ws._mesh(Shapes.swept([Vector3(side * 0.280, 0.4745, 0.035), Vector3(side * 0.280, 0.4755, 0.035), Vector3(side * 0.280, 0.560, 0.032), Vector3(side * 0.280, 0.655, 0.030), Vector3(side * 0.280, 0.698, 0.050),
		Vector3(side * 0.280, 0.708, 0.105), Vector3(side * 0.280, 0.709, 0.180), Vector3(side * 0.280, 0.7065, 0.250), Vector3(side * 0.280, 0.7060, 0.262)], 3, 16, hook), soft, Vector3.ZERO, n)
	_ws._mesh(Shapes.lathe([[0.006, 0.0], [0.006, 0.004], [0.011, 0.005], [0.012, 0.009], [0.010, 0.013], [0.0, 0.0135]], 14), black, Vector3(side * 0.262, 0.512, 0.034), n).rotation.z = side * PI * 0.5


## For Shapes.swept(): a rounded rectangle, or an ellipse if `square` is 1.
func _section(_along: float, round_: float, wide: float, thick: float, square: float) -> Vector2:
	var way := Vector2.from_angle(-round_ * TAU)
	return Vector2(signf(way.x) * pow(absf(way.x), square) * wide, signf(way.y) * pow(absf(way.y), square) * thick)


## A gas column in two plain tubes, on five legs with a plastic support for your feet at the end, over twin wheels.
func _build_base(n: Node3D) -> void:
	var black := _ws._mat(Workshop.BLACK, 0.5)
	var warm := _ws._mat(WARM, 0.5)
	var ribbed := _ws._mat(Color("2b2c2f"), 0.5)
	var tyre := _ws._mat(Color("37383b"), 0.5)
	_ws._mesh(Shapes.lathe([[0.0, 0.066], [0.022, 0.066], [0.0235, 0.068], [0.0235, 0.235]], 20), warm, Vector3.ZERO, n)
	_ws._mesh(Shapes.lathe([[0.0, 0.235], [0.0245, 0.235], [0.0250, 0.237], [0.0250, 0.388]], 20), black, Vector3.ZERO, n)
	_ws._mesh(Shapes.lathe([[0.030, 0.082], [0.040, 0.086], [0.041, 0.118], [0.036, 0.126], [0.0235, 0.129]], 20), warm, Vector3.ZERO, n)
	for i in 5:
		var leg := Node3D.new()
		n.add_child(leg)
		leg.rotation.y = PI * 0.5 - i * TAU / 5.0
		_ws._mesh(Shapes.loft([[0.036, 0.022, 0.007, 0.235, 0.0855], [0.046, 0.034, 0.010, 0.030, 0.1060]], false, false), warm, Vector3.ZERO, leg)
		_ws._mesh(Shapes.loft([[0.018, 0.008, 0.0038, 0.3300, 0.0755], [0.032, 0.015, 0.0065, 0.3240, 0.0765], [0.041, 0.019, 0.0080, 0.3120, 0.0780], [0.045, 0.021, 0.0085, 0.2960, 0.0800],
			[0.042, 0.025, 0.0085, 0.2300, 0.0862], [0.040, 0.026, 0.0085, 0.2150, 0.0878]], true, true, true), ribbed, Vector3.ZERO, leg)
		# The ridges that your feet rest on.
		for k in 7:
			var z := 0.236 + k * 0.0115
			_ws._box(Vector3(0.026, 0.0024, 0.0045), Vector3(0, lerpf(0.0982, 0.0902, k / 6.0), z), ribbed, leg, 0.0)
		var castor := Node3D.new()
		leg.add_child(castor)
		castor.position = Vector3(0, 0, 0.300)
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
