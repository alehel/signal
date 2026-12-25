class_name Toilet
extends RefCounted
## The toilet, with the brush beside it. It stands against a wall, which is at z = 0, and faces +Z.

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var china := _ws._mat(Color("dfe0d8"), 0.2)
	var chrome := _ws._mat(Color("a4a6a6"), 0.2)
	var white := _ws._mat(Color("d5d3c6"), 0.4)
	var black := _ws._mat(Color("26282b"), 0.4)
	var gap := _ws._mat(Color("3a3d3a"))
	_ws._quad(Vector2(0.54, 0.88), Vector3(0, 0.0042, 0.40), _ws._blob, n).rotation.x = -PI * 0.5

	# The body is one piece, from the foot to the shelf that the cistern stands on.
	# Each ring is [half the width, back, where it is widest, front, y, how square the back is].
	var body: Array[PackedVector3Array] = []
	var rings := [[0.119, 0.050, 0.27, 0.512, 0.003, 2.8], [0.121, 0.048, 0.27, 0.514, 0.010, 2.8], [0.119, 0.050, 0.27, 0.512, 0.020, 2.8], [0.111, 0.056, 0.27, 0.502, 0.034, 2.8],
		[0.102, 0.062, 0.27, 0.490, 0.060, 2.8], [0.096, 0.066, 0.28, 0.482, 0.100, 2.8], [0.095, 0.066, 0.28, 0.482, 0.150, 2.8], [0.101, 0.062, 0.29, 0.494, 0.200, 2.9],
		[0.116, 0.054, 0.31, 0.522, 0.245, 3.1], [0.137, 0.042, 0.34, 0.563, 0.285, 3.4], [0.158, 0.030, 0.38, 0.608, 0.322, 3.7], [0.173, 0.022, 0.41, 0.642, 0.354, 4.0],
		[0.180, 0.018, 0.42, 0.657, 0.376, 4.2], [0.181, 0.017, 0.42, 0.660, 0.388, 4.2], [0.179, 0.019, 0.42, 0.658, 0.395, 4.2], [0.174, 0.024, 0.42, 0.653, 0.399, 4.2], [0.165, 0.033, 0.42, 0.644, 0.400, 4.2]]
	for k in rings.size() * 2 - 1:
		# Half way between two of them is another, on a curve through them all.
		var q: Array = rings[k / 2]
		if k % 2:
			q = range(6).map(func(i: int) -> float:
				return cubic_interpolate(rings[k / 2][i], rings[k / 2 + 1][i], rings[maxi(k / 2 - 1, 0)][i], rings[mini(k / 2 + 2, rings.size() - 1)][i], 0.5))
		body.append(_egg(q[0], q[1], q[2], q[3], q[4], q[5]))
	_ws._mesh(_skin(body), china, Vector3.ZERO, n)
	# A bead of sealant along the floor.
	_ws._mesh(_skin([_egg(0.125, 0.044, 0.27, 0.518, 0.0), _egg(0.123, 0.046, 0.27, 0.516, 0.004), _egg(0.117, 0.052, 0.27, 0.510, 0.006)]), _ws._mat(Color("9a9b92"), 0.4), Vector3.ZERO, n)
	# The screws in the foot, under caps.
	for s in [-1.0, 1.0]:
		var cap := _ws._mesh(Shapes.turned([[0.0125, -0.006], [0.0125, 0.003], [0.0100, 0.007], [0.0050, 0.009], [0.0, 0.0095]], 16), white, Vector3(s * 0.108, 0.041, 0.275), n)
		cap.rotation.z = -s * 1.05

	# The seat and the lid rest on small buffers, with shadow in between.
	var ring := func(inset: float, y: float) -> PackedVector3Array:
		return _egg(0.185 - inset, 0.222 + inset, 0.42, 0.665 - inset, y, 3.2)
	_ws._mesh(_skin([ring.call(0.016, 0.400), ring.call(0.016, 0.432)]), gap, Vector3.ZERO, n)
	_ws._mesh(_skin([ring.call(0.010, 0.4065), ring.call(0.004, 0.4070), ring.call(0.001, 0.4095), ring.call(0.0, 0.4130), ring.call(0.001, 0.4180), ring.call(0.004, 0.4215), ring.call(0.010, 0.4230)]),
		white, Vector3.ZERO, n)
	_ws._mesh(_skin([ring.call(0.008, 0.4280), ring.call(0.003, 0.4285), ring.call(0.001, 0.4300), ring.call(0.0, 0.4340), ring.call(0.001, 0.4395), ring.call(0.004, 0.4440), ring.call(0.010, 0.4470),
		ring.call(0.020, 0.4487), ring.call(0.050, 0.4510), ring.call(0.100, 0.4530)]), white, Vector3.ZERO, n)
	for at: Vector2 in [Vector2(0.098, 0.585), Vector2(0.160, 0.350)]:
		for s in [-1.0, 1.0]:
			_ws._cylinder(0.010, 0.030, Vector3(s * at.x, 0.4148, at.y), black, n, -1.0, 12)
	# Two hinges: a cap over the bolt, and a barrel that the seat and the lid turn on.
	for s in [-1.0, 1.0]:
		_ws._mesh(Shapes.turned([[0.0175, 0.0], [0.0175, 0.006], [0.0155, 0.009], [0.0100, 0.010], [0.0100, 0.026], [0.0, 0.027]], 20), white, Vector3(s * 0.082, 0.399, 0.206), n)
		_ws._mesh(Shapes.turned([[0.0, -0.029], [0.0085, -0.029], [0.0105, -0.027], [0.0105, 0.027], [0.0085, 0.029], [0.0, 0.029]], 16), white, Vector3(s * 0.082, 0.430, 0.207), n).rotation.z = PI * 0.5
		_ws._box(Vector3(0.017, 0.010, 0.034), Vector3(s * 0.0985, 0.434, 0.224), white, n, 0.003)
		_ws._box(Vector3(0.017, 0.010, 0.034), Vector3(s * 0.0655, 0.418, 0.224), white, n, 0.003)

	_build_cistern(n, china, chrome, black, gap)

	# A brush in its pot, in the corner by the wall.
	var pot := Vector3(0.355, 0, 0.115)
	var green := _ws._mat(Color("4f7a74"), 0.3)
	_ws._quad(Vector2(0.20, 0.20), pot + Vector3(0, 0.0052, 0), _ws._blob, n).rotation.x = -PI * 0.5
	_ws._mesh(Shapes.turned([[0.050, 0.0], [0.053, 0.003], [0.053, 0.010], [0.046, 0.016], [0.049, 0.110], [0.051, 0.113], [0.050, 0.117], [0.047, 0.117], [0.045, 0.090], [0.0, 0.090]], 28), green, pot, n)
	var brush := Node3D.new()
	n.add_child(brush)
	brush.position = pot + Vector3(0, 0.090, 0)
	brush.rotation = Vector3(0.05, 0, -0.07)
	_ws._mesh(Shapes.turned([[0.040, 0.0], [0.040, 0.018], [0.036, 0.024], [0.014, 0.029], [0.0075, 0.038], [0.0065, 0.120], [0.0070, 0.160], [0.0105, 0.190], [0.0115, 0.250], [0.0095, 0.268], [0.0, 0.273]], 18), white, Vector3.ZERO, brush)


## The cistern, with its loose lid, the knob you pull and the water that comes to it.
func _build_cistern(n: Node3D, china: Material, chrome: Material, black: Material, gap: Material) -> void:
	# Lofts face you, so these are laid on their backs: the sections run up, and their y is towards the wall.
	var stack := func(sections: Array, m: Material) -> void:
		_ws._mesh(Shapes.loft(sections, true, true, true), m, Vector3.ZERO, n).rotation.x = -PI * 0.5
	stack.call([[0.280, 0.100, 0.026, 0.408, -0.080], [0.280, 0.100, 0.026, 0.398, -0.080]], gap)
	stack.call([[0.374, 0.168, 0.034, 0.762, -0.094], [0.378, 0.170, 0.035, 0.752, -0.095], [0.376, 0.169, 0.035, 0.700, -0.0945], [0.360, 0.160, 0.036, 0.520, -0.090], [0.350, 0.154, 0.037, 0.450, -0.087],
		[0.344, 0.151, 0.037, 0.424, -0.0855], [0.337, 0.146, 0.035, 0.411, -0.083], [0.327, 0.138, 0.032, 0.405, -0.081], [0.312, 0.124, 0.028, 0.403, -0.080]], china)
	stack.call([[0.362, 0.156, 0.030, 0.768, -0.094], [0.362, 0.156, 0.030, 0.758, -0.094]], gap)
	stack.call([[0.240, 0.080, 0.020, 0.8045, -0.098], [0.340, 0.140, 0.030, 0.8030, -0.098], [0.372, 0.166, 0.034, 0.8010, -0.098], [0.385, 0.177, 0.036, 0.7975, -0.098], [0.392, 0.184, 0.038, 0.7920, -0.098], [0.395, 0.187, 0.039, 0.7850, -0.098],
		[0.395, 0.187, 0.039, 0.7740, -0.098], [0.393, 0.185, 0.038, 0.7690, -0.098], [0.386, 0.178, 0.036, 0.7665, -0.098], [0.350, 0.150, 0.030, 0.7660, -0.098]], china)
	_ws._text("MARNOR", Vector3(0, 0.722, 0.1812), 0.013, Color("6f8088"), n).rotation.x = -0.05

	# You pull the knob up.
	var knob := Vector3(0, 0.8040, 0.098)
	_ws._mesh(Shapes.turned([[0.0290, 0.0], [0.0285, 0.003], [0.0250, 0.005], [0.0200, 0.0055]], 28), chrome, knob, n)
	_ws._mesh(Shapes.turned([[0.0235, 0.0052], [0.0225, 0.0075], [0.0130, 0.0080], [0.0, 0.0080]], 24), black, knob, n)
	_ws._mesh(Shapes.turned([[0.0095, 0.004], [0.0095, 0.013], [0.0140, 0.016], [0.0185, 0.019], [0.0195, 0.022], [0.0195, 0.027], [0.0180, 0.030], [0.0140, 0.0315], [0.0125, 0.0305], [0.0, 0.0300]], 28), chrome, knob, n)

	# The water: a stop valve on the wall, and a thin pipe up to the side of the cistern.
	var tap := Vector3(-0.262, 0.330, 0.0)
	var facing := func(profile: Array, z: float, m: Material, segs := 20, flats := false) -> void:
		_ws._mesh(Shapes.turned(profile, segs, flats), m, tap + Vector3(0, 0, z), n).rotation.x = PI * 0.5
	facing.call([[0.027, 0.001], [0.026, 0.004], [0.018, 0.010], [0.011, 0.012], [0.0105, 0.030], [0.014, 0.031], [0.014, 0.060], [0.012, 0.062], [0.007, 0.063], [0.007, 0.070], [0.0, 0.070]], 0.0, chrome)
	facing.call([[0.0, 0.066], [0.0150, 0.066], [0.0170, 0.069], [0.0170, 0.080], [0.0150, 0.083], [0.0110, 0.0835]], 0.0, black, 12, true)
	facing.call([[0.0110, 0.0835], [0.0100, 0.0850], [0.0, 0.0855]], 0.0, chrome)
	var pipe := tap + Vector3(0, 0, 0.046)
	var inlet := Vector3(-0.181, 0.690, 0.075)
	_ws._mesh(Shapes.turned([[0.0090, 0.0], [0.0090, 0.018], [0.0125, 0.019], [0.0125, 0.032], [0.0105, 0.034], [0.0, 0.034]], 6, true), chrome, pipe, n)
	_ws._mesh(Shapes.tube([pipe + Vector3(0, 0.03, 0), Vector3(-0.262, 0.46, 0.048), Vector3(-0.260, 0.62, 0.068), Vector3(-0.249, 0.674, 0.074), Vector3(-0.222, 0.690, 0.075), inlet], 0.0055, 5, 10), chrome, Vector3.ZERO, n)
	_ws._mesh(Shapes.turned([[0.0160, -0.006], [0.0160, 0.004], [0.0125, 0.005], [0.0125, 0.019], [0.0105, 0.021], [0.0, 0.021]], 6, true), chrome, inlet, n).rotation.z = PI * 0.5

	# The next roll of paper stands ready.
	ToiletPaper.new(_ws).add_roll(Vector3(0.126, 0.8040 + 0.0495, 0.096), n)


## An egg-shaped outline at the height `y`: rounded in front, and squarer at the back the higher
## `square` is. `w` is half its width, which it has at `middle`.
static func _egg(w: float, back: float, middle: float, front: float, y: float, square := 2.8) -> PackedVector3Array:
	const POINTS := 64
	var pts := PackedVector3Array()
	for i in POINTS:
		var d := Vector2.from_angle((i + 0.5) * TAU / POINTS)
		if d.y < 0.0:
			d = d.sign() * Vector2(pow(absf(d.x), 2.0 / square), pow(absf(d.y), 2.0 / square))
		pts.append(Vector3(d.x * w, y, middle + d.y * (front - middle if d.y > 0.0 else middle - back)))
	return pts


## One smooth surface through rings of points, from the lowest to the highest, with a lid on top.
static func _skin(rings: Array) -> Array:
	var st := Shapes._begin()
	st.set_smooth_group(0)
	var count: int = rings[0].size()
	for i in count:
		var j := (i + 1) % count
		for k in rings.size() - 1:
			for v: Vector3 in [rings[k][i], rings[k][j], rings[k + 1][i], rings[k][j], rings[k + 1][j], rings[k + 1][i]]:
				st.add_vertex(v)
	var top: PackedVector3Array = rings[-1]
	for i in range(1, count - 1):
		for v: Vector3 in [top[0], top[i], top[i + 1]]:
			st.add_vertex(v)
	st.generate_normals()
	return st.commit_to_arrays()
