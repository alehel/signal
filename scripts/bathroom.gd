class_name Bathroom
extends RefCounted
## The bathroom: the toilet, the basin, the shower and the washing machine.
##
## Built with the station's own functions, as the other rooms are. What they share is in quarters.gd.

var _q: Quarters
var _st: Station


func _init(quarters: Quarters) -> void:
	_q = quarters
	_st = quarters._st


func build() -> void:
	var r: Rect2 = FloorPlan.ROOMS.bathroom
	var tiles := _st._grained(Color("c9cfc6"), "tiles", 1.0)
	tiles.roughness = 0.35
	tiles.uv1_scale = Vector3.ONE / 1.2
	var slabs := _st._grained(Color("6f8a88"), "tiles", 1.0)
	slabs.roughness = 0.45
	slabs.uv1_scale = Vector3.ONE / 0.8
	_q._shell("bathroom", tiles, slabs, false)
	_q._batten("bathroom light", Vector2(r.get_center().x, 8.9), 0.64, true, 0.62, 4.0)
	_st._build_switch("bathroom light")
	_build_toilet()
	_build_basin()
	_build_shower()
	_build_washer()


## The toilet, and the paper on the wall beside it.
func _build_toilet() -> void:
	var r: Rect2 = FloorPlan.ROOMS.bathroom
	var china := _st._mat(Color("dfe0d8"), 0.2)
	var chrome := _st._mat(Color("a4a6a6"), 0.2)
	var white := _st._mat(Color("d5d3c6"), 0.4)
	var black := _st._mat(Color("26282b"), 0.4)
	var gap := _st._mat(Color("3a3d3a"))
	var n := _st._on_wall(Vector3(0.75, 0, r.end.y), PI)
	_st._shadow(Vector2(0.54, 0.88), Vector3(0.75, 0.003 - Station.TOP, r.end.y - 0.40))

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
	_st._mesh(_skin(body), china, Vector3.ZERO, n)
	# A bead of sealant along the floor.
	_st._mesh(_skin([_egg(0.125, 0.044, 0.27, 0.518, 0.0), _egg(0.123, 0.046, 0.27, 0.516, 0.004), _egg(0.117, 0.052, 0.27, 0.510, 0.006)]), _st._mat(Color("9a9b92"), 0.4), Vector3.ZERO, n)
	# The screws in the foot, under caps.
	for s in [-1.0, 1.0]:
		var cap := _st._mesh(Shapes.turned([[0.0125, -0.006], [0.0125, 0.003], [0.0100, 0.007], [0.0050, 0.009], [0.0, 0.0095]], 16), white, Vector3(s * 0.108, 0.041, 0.275), n)
		cap.rotation.z = -s * 1.05

	# The seat and the lid rest on small buffers, with shadow in between.
	var ring := func(inset: float, y: float) -> PackedVector3Array:
		return _egg(0.185 - inset, 0.222 + inset, 0.42, 0.665 - inset, y, 3.2)
	_st._mesh(_skin([ring.call(0.016, 0.400), ring.call(0.016, 0.432)]), gap, Vector3.ZERO, n)
	_st._mesh(_skin([ring.call(0.010, 0.4065), ring.call(0.004, 0.4070), ring.call(0.001, 0.4095), ring.call(0.0, 0.4130), ring.call(0.001, 0.4180), ring.call(0.004, 0.4215), ring.call(0.010, 0.4230)]),
		white, Vector3.ZERO, n)
	_st._mesh(_skin([ring.call(0.008, 0.4280), ring.call(0.003, 0.4285), ring.call(0.001, 0.4300), ring.call(0.0, 0.4340), ring.call(0.001, 0.4395), ring.call(0.004, 0.4440), ring.call(0.010, 0.4470),
		ring.call(0.020, 0.4487), ring.call(0.050, 0.4510), ring.call(0.100, 0.4530)]), white, Vector3.ZERO, n)
	for at: Vector2 in [Vector2(0.098, 0.585), Vector2(0.160, 0.350)]:
		for s in [-1.0, 1.0]:
			_st._cylinder(0.010, 0.030, Vector3(s * at.x, 0.4148, at.y), black, n, -1.0, 12)
	# Two hinges: a cap over the bolt, and a barrel that the seat and the lid turn on.
	for s in [-1.0, 1.0]:
		_st._mesh(Shapes.turned([[0.0175, 0.0], [0.0175, 0.006], [0.0155, 0.009], [0.0100, 0.010], [0.0100, 0.026], [0.0, 0.027]], 20), white, Vector3(s * 0.082, 0.399, 0.206), n)
		_st._mesh(Shapes.turned([[0.0, -0.029], [0.0085, -0.029], [0.0105, -0.027], [0.0105, 0.027], [0.0085, 0.029], [0.0, 0.029]], 16), white, Vector3(s * 0.082, 0.430, 0.207), n).rotation.z = PI * 0.5
		_st._box(Vector3(0.017, 0.010, 0.034), Vector3(s * 0.0985, 0.434, 0.224), white, n, 0.003)
		_st._box(Vector3(0.017, 0.010, 0.034), Vector3(s * 0.0655, 0.418, 0.224), white, n, 0.003)

	_build_cistern(n, china, chrome, black, gap)

	# A brush in its pot, in the corner by the wall.
	var pot := Vector3(0.355, 0, 0.115)
	var green := _st._mat(Color("4f7a74"), 0.3)
	_st._shadow(Vector2(0.20, 0.20), Vector3(0.75 - pot.x, 0.004 - Station.TOP, r.end.y - pot.z))
	_st._mesh(Shapes.turned([[0.050, 0.0], [0.053, 0.003], [0.053, 0.010], [0.046, 0.016], [0.049, 0.110], [0.051, 0.113], [0.050, 0.117], [0.047, 0.117], [0.045, 0.090], [0.0, 0.090]], 28), green, pot, n)
	var brush := Node3D.new()
	n.add_child(brush)
	brush.position = pot + Vector3(0, 0.090, 0)
	brush.rotation = Vector3(0.05, 0, -0.07)
	_st._mesh(Shapes.turned([[0.040, 0.0], [0.040, 0.018], [0.036, 0.024], [0.014, 0.029], [0.0075, 0.038], [0.0065, 0.120], [0.0070, 0.160], [0.0105, 0.190], [0.0115, 0.250], [0.0095, 0.268], [0.0, 0.273]], 18), white, Vector3.ZERO, brush)

	_build_paper(_st._on_wall(Vector3(r.position.x, 0.72, 10.15), PI * 0.5), chrome)


## The cistern, with its loose lid, the knob you pull and the water that comes to it.
func _build_cistern(n: Node3D, china: Material, chrome: Material, black: Material, gap: Material) -> void:
	# Lofts face you, so these are laid on their backs: the sections run up, and their y is towards the wall.
	var stack := func(sections: Array, m: Material) -> void:
		_st._mesh(Shapes.loft(sections, true, true, true), m, Vector3.ZERO, n).rotation.x = -PI * 0.5
	stack.call([[0.280, 0.100, 0.026, 0.408, -0.080], [0.280, 0.100, 0.026, 0.398, -0.080]], gap)
	stack.call([[0.374, 0.168, 0.034, 0.762, -0.094], [0.378, 0.170, 0.035, 0.752, -0.095], [0.376, 0.169, 0.035, 0.700, -0.0945], [0.360, 0.160, 0.036, 0.520, -0.090], [0.350, 0.154, 0.037, 0.450, -0.087],
		[0.344, 0.151, 0.037, 0.424, -0.0855], [0.337, 0.146, 0.035, 0.411, -0.083], [0.327, 0.138, 0.032, 0.405, -0.081], [0.312, 0.124, 0.028, 0.403, -0.080]], china)
	stack.call([[0.362, 0.156, 0.030, 0.768, -0.094], [0.362, 0.156, 0.030, 0.758, -0.094]], gap)
	stack.call([[0.240, 0.080, 0.020, 0.8045, -0.098], [0.340, 0.140, 0.030, 0.8030, -0.098], [0.372, 0.166, 0.034, 0.8010, -0.098], [0.385, 0.177, 0.036, 0.7975, -0.098], [0.392, 0.184, 0.038, 0.7920, -0.098], [0.395, 0.187, 0.039, 0.7850, -0.098],
		[0.395, 0.187, 0.039, 0.7740, -0.098], [0.393, 0.185, 0.038, 0.7690, -0.098], [0.386, 0.178, 0.036, 0.7665, -0.098], [0.350, 0.150, 0.030, 0.7660, -0.098]], china)
	_st._text("MARNOR", Vector3(0, 0.722, 0.1812), 0.013, Color("6f8088"), n).rotation.x = -0.05

	# You pull the knob up.
	var knob := Vector3(0, 0.8040, 0.098)
	_st._mesh(Shapes.turned([[0.0290, 0.0], [0.0285, 0.003], [0.0250, 0.005], [0.0200, 0.0055]], 28), chrome, knob, n)
	_st._mesh(Shapes.turned([[0.0235, 0.0052], [0.0225, 0.0075], [0.0130, 0.0080], [0.0, 0.0080]], 24), black, knob, n)
	_st._mesh(Shapes.turned([[0.0095, 0.004], [0.0095, 0.013], [0.0140, 0.016], [0.0185, 0.019], [0.0195, 0.022], [0.0195, 0.027], [0.0180, 0.030], [0.0140, 0.0315], [0.0125, 0.0305], [0.0, 0.0300]], 28), chrome, knob, n)

	# The water: a stop valve on the wall, and a thin pipe up to the side of the cistern.
	var tap := Vector3(-0.262, 0.330, 0.0)
	var facing := func(profile: Array, z: float, m: Material, segs := 20, flats := false) -> void:
		_st._mesh(Shapes.turned(profile, segs, flats), m, tap + Vector3(0, 0, z), n).rotation.x = PI * 0.5
	facing.call([[0.027, 0.001], [0.026, 0.004], [0.018, 0.010], [0.011, 0.012], [0.0105, 0.030], [0.014, 0.031], [0.014, 0.060], [0.012, 0.062], [0.007, 0.063], [0.007, 0.070], [0.0, 0.070]], 0.0, chrome)
	facing.call([[0.0, 0.066], [0.0150, 0.066], [0.0170, 0.069], [0.0170, 0.080], [0.0150, 0.083], [0.0110, 0.0835]], 0.0, black, 12, true)
	facing.call([[0.0110, 0.0835], [0.0100, 0.0850], [0.0, 0.0855]], 0.0, chrome)
	var pipe := tap + Vector3(0, 0, 0.046)
	var inlet := Vector3(-0.181, 0.690, 0.075)
	_st._mesh(Shapes.turned([[0.0090, 0.0], [0.0090, 0.018], [0.0125, 0.019], [0.0125, 0.032], [0.0105, 0.034], [0.0, 0.034]], 6, true), chrome, pipe, n)
	_st._mesh(Shapes.tube([pipe + Vector3(0, 0.03, 0), Vector3(-0.262, 0.46, 0.048), Vector3(-0.260, 0.62, 0.068), Vector3(-0.249, 0.674, 0.074), Vector3(-0.222, 0.690, 0.075), inlet], 0.0055, 5, 10), chrome, Vector3.ZERO, n)
	_st._mesh(Shapes.turned([[0.0160, -0.006], [0.0160, 0.004], [0.0125, 0.005], [0.0125, 0.019], [0.0105, 0.021], [0.0, 0.021]], 6, true), chrome, inlet, n).rotation.z = PI * 0.5

	# The next roll of paper stands ready.
	_roll(Vector3(0.126, 0.8040 + 0.0495, 0.096), n)


## The paper on its holder: an arm from the wall, and a lid that lies on the roll.
func _build_paper(n: Node3D, chrome: Material) -> void:
	const Z := 0.066  # from the wall to the middle of the roll
	_st._mesh(Shapes.loft([[0.130, 0.066, 0.010, 0.0045], [0.134, 0.070, 0.012, 0.003], [0.134, 0.070, 0.012, 0.0]]), chrome, Vector3(0, 0.030, 0), n)
	for x in [-0.053, 0.053]:
		_st._screw(Vector3(x, 0.050, 0.0045), 0.0045, n)
	# The arm comes round the end that is nearest the corner. The other is open, for a new roll.
	_st._mesh(Shapes.tube([Vector3(-0.0635, 0.020, 0.002), Vector3(-0.0635, 0.019, 0.022), Vector3(-0.0635, 0.008, Z - 0.012), Vector3(-0.058, 0.0, Z), Vector3(0.0, 0.0, Z), Vector3(0.060, 0.0, Z)], 0.0045, 6, 10),
		chrome, Vector3.ZERO, n)
	_st._ball(0.0075, Vector3(0.060, 0.0, Z), chrome, n, 14)
	# The roll hangs from the arm by the inside of its core.
	var paper := Node3D.new()
	n.add_child(paper)
	paper.position = Vector3(0, -0.0135, Z)
	var roll := Node3D.new()
	paper.add_child(roll)
	roll.rotation.z = PI * 0.5
	_roll(Vector3.ZERO, roll)
	_loose_sheet(paper)

	# The lid: a bent plate with a rolled edge, on a hinge at the wall.
	var arc := func(radius: float, from: float, to: float) -> PackedVector2Array:
		return Shapes.arc(Vector2.ZERO, radius, from, to, 14)
	var plate: PackedVector2Array = arc.call(0.0555, 0.42, 1.72)
	plate.append_array(arc.call(0.0540, 1.72, 0.42))
	plate.append(plate[0])
	# With a hair of a miter its ends stay open. The beads cover them.
	_st._mesh(Shapes.moulding(plate, 0.116, Vector2(0.001, 0.001)), chrome, Vector3.ZERO, paper)
	for s in [-1.0, 1.0]:
		var edge := []
		for p: Vector2 in arc.call(0.0548, 0.42, 1.72):
			edge.append(Vector3(s * 0.058, p.y, p.x))
		_st._mesh(Shapes.tube(edge, 0.0016, 1, 6), chrome, Vector3.ZERO, paper)
	var lip := Vector2.from_angle(0.42 * PI * 0.5) * 0.0555
	_st._rod(Vector3(-0.059, lip.y, lip.x), Vector3(0.059, lip.y, lip.x), 0.0028, chrome, paper)
	_st._rod(Vector3(-0.0585, 0.012, 0.0135), Vector3(0.0585, 0.012, 0.0135), 0.0042, chrome, n)
	for x in [-0.040, 0.040]:
		_st._box(Vector3(0.012, 0.012, 0.014), Vector3(x, 0.012, 0.0085), chrome, n, 0.002)


## A roll of toilet paper, standing on its end, around `at`. You see its layers and its core.
func _roll(at: Vector3, parent: Node3D) -> void:
	const H := 0.0495
	const R := 0.0505
	const CORE := 0.0215
	var paper := _st._mat(Color("e4e2d8"))
	var shade := _st._mat(Color("d3d0c4"))
	_st._mesh(Shapes.turned([[R - 0.0015, -H], [R, -H + 0.0015], [R, H - 0.0015], [R - 0.0015, H]], 40), paper, at, parent)
	for s in [-1.0, 1.0]:
		var end := Node3D.new()
		parent.add_child(end)
		end.position = at
		end.rotation.x = 0.0 if s > 0.0 else PI
		# The layers bulge a little, and lie closer in some places than in others.
		var layers := [R - 0.0015, 0.0465, 0.0440, 0.0400, 0.0375, 0.0330, 0.0300, 0.0255, CORE]
		for i in layers.size() - 1:
			var y0 := H + 0.0012 * sin(float(i) / (layers.size() - 1) * PI)
			var y1 := H + 0.0012 * sin(float(i + 1) / (layers.size() - 1) * PI)
			_st._mesh(Shapes.lathe([[layers[i], y0], [layers[i + 1], y1]], 40), shade if i % 2 else paper, Vector3.ZERO, end)
		_st._mesh(Shapes.turned([[CORE, H], [CORE - 0.0016, H], [CORE - 0.0016, 0.0]], 24), _st._mat(Color("8f7355")), Vector3.ZERO, end)


## What hangs from the roll: a sheet with a curl in it, and a ragged edge where the last one was torn off.
func _loose_sheet(paper: Node3D) -> void:
	const W := 0.098
	const TEETH := 14
	var path := PackedVector3Array()
	for i in 9:
		path.append(Vector3(0, sin(1.2 - i * 0.15), cos(1.2 - i * 0.15)) * 0.0516)
	for p: Vector2 in [Vector2(0.0510, -0.020), Vector2(0.0492, -0.040), Vector2(0.0470, -0.060), Vector2(0.0455, -0.080), Vector2(0.0458, -0.098), Vector2(0.0485, -0.114), Vector2(0.0535, -0.128)]:
		path.append(Vector3(0, p.y, p.x))
	var m := _st._mat(Color("e4e2d8"))
	_st._mesh(Shapes.ribbon(path, W, Rect2(0, 0, 1, 1)), m, Vector3.ZERO, paper)
	var down := (path[-1] - path[-2]).normalized()
	var out := Vector3.RIGHT.cross(-down).normalized()
	var st := Shapes._begin()
	for i in TEETH:
		var a := path[-1] + Vector3.RIGHT * W * (float(i) / TEETH - 0.5)
		var b := a + Vector3.RIGHT * W / TEETH
		var tip: Vector3 = (a + b) * 0.5 + down * [0.0042, 0.0030, 0.0050, 0.0036, 0.0026][i % 5]
		for face: Vector3 in [out, -out]:
			Shapes._tri(st, a, b, tip, face, face, face)
	_st._mesh(st.commit_to_arrays(), m, Vector3.ZERO, paper)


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


## The basin, its tap, a mirror with a shelf under it, and a towel on a rail.
func _build_basin() -> void:
	var r: Rect2 = FloorPlan.ROOMS.bathroom
	var china := _st._mat(Color("dfe0d8"), 0.2)
	var chrome := _st._mat(Color("a4a6a6"), 0.2)
	var white := _st._mat(Color("d5d3c6"), 0.4)
	var n := _st._on_wall(Vector3(r.end.x, 0, 8.325), -PI * 0.5)
	_st._mesh(Shapes.turned([[0.075, 0.0], [0.066, 0.05], [0.060, 0.40], [0.085, 0.70]], 28), china, Vector3(0, 0, 0.17), n)
	var bowl := _st._mesh(Shapes.turned([[0.07, 0.68], [0.15, 0.72], [0.225, 0.80], [0.243, 0.845], [0.240, 0.855], [0.226, 0.855], [0.205, 0.82], [0.13, 0.755], [0.02, 0.745], [0.0, 0.745]], 40), china, Vector3(0, 0, 0.215), n)
	bowl.scale.z = 0.84
	_st._box(Vector3(0.40, 0.06, 0.09), Vector3(0, 0.825, 0.045), china, n, 0.014)
	_st._cylinder(0.018, 0.002, Vector3(0, 0.748, 0.215), chrome, n, -1.0, 18)
	_st._cylinder(0.020, 0.07, Vector3(0, 0.888, 0.055), chrome, n, 0.017, 18)
	_st._mesh(Shapes.tube([Vector3(0, 0.905, 0.055), Vector3(0, 0.930, 0.09), Vector3(0, 0.928, 0.15), Vector3(0, 0.905, 0.165)], 0.010, 5, 10), chrome, Vector3.ZERO, n)
	_st._rod(Vector3(0, 0.925, 0.05), Vector3(0, 0.960, 0.012), 0.006, chrome, n)
	_st._box(Vector3(0.075, 0.022, 0.05), Vector3(0.16, 0.866, 0.05), _st._mat(Color("b9c7a4"), 0.4), n, 0.008)
	_q._mirror(Vector2(0.44, 0.58), Vector3(0, 1.56, 0), n, chrome)
	_st._box(Vector3(0.46, 0.012, 0.11), Vector3(0, 1.18, 0.06), white, n, 0.003)
	_st._mesh(Shapes.lathe([[0.032, 0.0], [0.035, 0.09], [0.032, 0.09], [0.030, 0.008], [0.0, 0.008]], 20), _st._mat(Color("4f7a74"), 0.3), Vector3(-0.14, 1.186, 0.06), n)
	for brush: Array in [[Color("b8463a"), 0.35], [Color("3a6a9a"), -0.25]]:
		_st._rod(Vector3(-0.14, 1.20, 0.06), Vector3(-0.14 + brush[1] * 0.12, 1.36, 0.052), 0.004, _st._mat(brush[0], 0.4), n)
	_st._mesh(Shapes.lathe([[0.022, 0.0], [0.024, 0.09], [0.012, 0.105], [0.012, 0.125], [0.0, 0.126]], 18), _st._mat(Color("3e5f46"), 0.3), Vector3(0.13, 1.186, 0.055), n)

	# A towel on a rail next to it.
	var rail := _st._on_wall(Vector3(r.end.x, 0, 7.72), -PI * 0.5)
	_st._rod(Vector3(-0.24, 1.20, 0.06), Vector3(0.24, 1.20, 0.06), 0.008, chrome, rail)
	for s in [-1.0, 1.0]:
		_st._rod(Vector3(s * 0.235, 1.20, 0.0), Vector3(s * 0.235, 1.20, 0.06), 0.007, chrome, rail)
	var towel := PackedVector2Array([Vector2(0.074, -0.56), Vector2(0.076, -0.05), Vector2(0.072, 0.006), Vector2(0.060, 0.014), Vector2(0.048, 0.006), Vector2(0.044, -0.42)])
	_st._mesh(Shapes.moulding(towel, 0.34), _st._grained(Color("b7764f"), "carpet", 5.0), Vector3(0, 1.20, 0), rail)


## The shower, in the corner behind a curtain that is pulled half aside.
func _build_shower() -> void:
	var r: Rect2 = FloorPlan.ROOMS.bathroom
	var china := _st._mat(Color("dfe0d8"), 0.2)
	var chrome := _st._mat(Color("a4a6a6"), 0.2)
	var white := _st._mat(Color("d5d3c6"), 0.4)
	var tray := Vector3(1.675, 0, 10.425)
	_st._box(Vector3(0.85, 0.10, 0.85), tray + Vector3(0, 0.05, 0), china, null, 0.012)
	_st._box(Vector3(0.75, 0.002, 0.75), tray + Vector3(0, 0.1005, 0), _st._mat(Color("b9bbb2"), 0.3), null, 0.0)
	_st._cylinder(0.035, 0.003, tray + Vector3(0, 0.103, 0), chrome, null, -1.0, 20)
	var post := Vector3(1.25, 2.02, 10.00)
	_st._rod(post, Vector3(r.end.x, 2.02, 10.00), 0.010, chrome)
	_st._rod(post, Vector3(1.25, 2.02, r.end.y), 0.010, chrome)
	_st._ball(0.014, post, chrome, null, 10)
	var cloth := _st._mat(Color("a9bdb4"), 0.5)
	Bedroom.curtain(0.44, 1.84, Vector3(1.88, 1.09, 10.00), 8.0, cloth, _st._here, _st)
	var side := Node3D.new()
	_st._here.add_child(side)
	side.position = Vector3(1.25, 1.09, 10.425)
	side.rotation.y = -PI * 0.5
	Bedroom.curtain(0.83, 1.84, Vector3.ZERO, 9.0, cloth, side, _st)
	var n := _st._on_wall(Vector3(1.72, 0, r.end.y), PI)
	_st._rod(Vector3(0, 1.12, 0.035), Vector3(0, 1.95, 0.035), 0.008, chrome, n)
	_st._rod(Vector3(0, 1.94, 0.035), Vector3(0, 1.97, 0.14), 0.008, chrome, n)
	_st._mesh(Shapes.lathe([[0.012, 0.0], [0.020, 0.012], [0.050, 0.030], [0.050, 0.040], [0.0, 0.040]], 24), chrome, Vector3(0, 1.98, 0.15), n).rotation.x = PI * 0.78
	_st._cylinder(0.022, 0.24, Vector3(0, 1.10, 0.045), chrome, n, -1.0, 18).rotation.z = PI * 0.5
	for s in [-1.0, 1.0]:
		_st._cylinder(0.026, 0.04, Vector3(s * 0.135, 1.10, 0.045), white, n, -1.0, 18).rotation.z = PI * 0.5
	_st._box(Vector3(0.62, 0.014, 0.42), Vector3(1.05, 0.007, 9.70), _st._grained(Color("b7a68a"), "carpet", 5.0), null, 0.005)


## A washing machine, with a round door.
func _build_washer() -> void:
	var r: Rect2 = FloorPlan.ROOMS.bathroom
	var chrome := _st._mat(Color("a4a6a6"), 0.2)
	var white := _st._mat(Color("d5d3c6"), 0.4)
	var n := _st._on_wall(Vector3(r.position.x, 0, 8.57), PI * 0.5)
	_st._box(Vector3(0.595, 0.84, 0.58), Vector3(0, 0.43, 0.30), white, n, 0.010)
	_st._box(Vector3(0.56, 0.09, 0.004), Vector3(0, 0.785, 0.591), _st._mat(Color("b9bbb2"), 0.4), n, 0.001)
	_st._box(Vector3(0.17, 0.055, 0.006), Vector3(-0.18, 0.785, 0.594), white, n, 0.002)
	for x in [0.10, 0.20]:
		_st._cylinder(0.024, 0.020, Vector3(x, 0.785, 0.602), chrome, n, -1.0, 18).rotation.x = PI * 0.5
	_st._mesh(Shapes.lathe([[0.175, 0.0], [0.172, 0.018], [0.140, 0.024], [0.132, 0.010], [0.0, 0.016]], 32), chrome, Vector3(0, 0.45, 0.590), n).rotation.x = PI * 0.5
	_st._mesh(Shapes.lathe([[0.130, 0.0], [0.09, 0.012], [0.0, 0.016]], 28), _st._mat(Color("20282c"), 0.15), Vector3(0, 0.45, 0.602), n).rotation.x = PI * 0.5
	_st._shadow(Vector2(0.76, 0.76), Vector3(r.position.x + 0.31, 0.003 - Station.TOP, 8.57))
