class_name Basin
extends RefCounted
## The basin on its foot, with its tap, the plumbing behind it, a soap and a comb. The wall is at z = 0,
## and it faces +Z.

const WASTE := Vector3(0, 0.7215, 0.245)

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	_build_bowl(n)
	_build_pedestal(n)
	_build_tap(n)
	_ws._quad(Vector2(0.40, 0.36), Vector3(0, 0.0042, 0.19), _ws._blob, n).rotation.x = -PI * 0.5


## The bowl, in one piece: up the outside, over the rim, across the ledge and down to the waste.
func _build_bowl(n: Node3D) -> void:
	var china := _ws._mat(Color("dfe0d8"), 0.2)
	var dark := _ws._mat(Color("23292a"), 0.4)
	const AROUND := 84
	var rings: Array[PackedVector3Array] = []
	# Width, back, front, where it is widest, how square the back is, and height.
	for s: Array in [
			[0.186, 0.100, 0.284, 0.18, 3.0, 0.664], [0.190, 0.098, 0.286, 0.18, 3.0, 0.667], [0.194, 0.095, 0.288, 0.18, 3.0, 0.684],
			[0.225, 0.074, 0.303, 0.18, 3.0, 0.696], [0.305, 0.032, 0.337, 0.18, 3.6, 0.722], [0.390, 0.008, 0.374, 0.18, 4.6, 0.757],
			[0.448, 0.003, 0.399, 0.18, 6.0, 0.793], [0.476, 0.002, 0.411, 0.18, 7.0, 0.818], [0.487, 0.002, 0.417, 0.18, 7.0, 0.832],
			[0.490, 0.002, 0.419, 0.18, 7.0, 0.843], [0.486, 0.004, 0.417, 0.18, 7.0, 0.851], [0.477, 0.008, 0.412, 0.18, 7.0, 0.8548],
			[0.467, 0.013, 0.407, 0.18, 7.0, 0.8545], [0.459, 0.017, 0.403, 0.18, 7.0, 0.8515]]:
		rings.append(Shapes.plan(s, AROUND))
	# The ledge, with a hollow for soap on either side of the tap.
	var edge := rings[-1]
	var mouth := Shapes.plan([0.410, 0.128, 0.381, 0.235, 2.6, 0.8495], AROUND)
	for k in range(1, 12):
		var ring := PackedVector3Array()
		for i in AROUND:
			var p := edge[i].lerp(mouth[i], k / 11.0)
			var off := Vector2((absf(p.x) - 0.155) / 0.053, (p.z - 0.073) / 0.032).abs()
			p.y -= 0.013 * (1.0 - smoothstep(0.55, 1.0, pow(pow(off.x, 3.0) + pow(off.y, 3.0), 1.0 / 3.0)))
			ring.append(p)
		rings.append(ring)
	# How much of the mouth is left at each height, on the way down to the waste.
	for s: Array in [[0.985, 0.8475], [0.968, 0.842], [0.950, 0.830], [0.925, 0.810], [0.885, 0.788], [0.82, 0.767], [0.72, 0.749], [0.58, 0.736], [0.42, 0.728], [0.26, 0.7235], [0.12, 0.720]]:
		var ring := PackedVector3Array()
		for p in mouth:
			ring.append(Vector3(p.x * s[0], s[1], WASTE.z + (p.z - WASTE.z) * s[0]))
		rings.append(ring)
	_ws._mesh(Shapes.hull(rings), china, Vector3.ZERO, n)

	# The waste, which the knob behind the tap opens and shuts.
	_ws._chrome(Shapes.turned([[0.033, 0.0], [0.032, 0.0025], [0.028, 0.0035], [0.025, 0.002], [0.024, -0.001]], 28), WASTE, n)
	_ws._mesh(Shapes.turned([[0.0245, 0.0], [0.0, 0.0005]], 24), dark, WASTE + Vector3(0, 0.0004, 0), n)
	_ws._chrome(Shapes.turned([[0.010, 0.0], [0.0205, 0.0035], [0.0205, 0.0055], [0.017, 0.0072], [0.0, 0.0085]], 28), WASTE, n)
	# The overflow, high up under the tap.
	var hole := Node3D.new()
	n.add_child(hole)
	hole.position = Vector3(0, 0.815, 0.1385)
	hole.rotation.x = -0.36
	# From the inside of the slot out over its lip.
	_ws._chrome(Shapes.loft([[0.030, 0.0065, 0.0032, 0.0], [0.030, 0.0065, 0.0032, 0.0022], [0.0325, 0.0090, 0.0045, 0.0032], [0.0380, 0.0145, 0.0072, 0.0032], [0.0405, 0.0170, 0.0085, 0.0020], [0.0405, 0.0170, 0.0085, -0.005]], false, false), Vector3.ZERO, hole)
	_ws._mesh(Shapes.loft([[0.031, 0.0075, 0.0037, 0.0004], [0.031, 0.0075, 0.0037, -0.002]]), dark, Vector3.ZERO, hole)

	# The soap, worn hollow, and a comb across the other hollow.
	var bar: Array[PackedVector3Array] = []
	for s: Array in [[0.056, 0.0], [0.068, 0.003], [0.073, 0.009], [0.070, 0.015], [0.062, 0.0185], [0.048, 0.0195], [0.026, 0.0188], [0.006, 0.0186]]:
		var w: float = s[0]
		var ring := PackedVector3Array()
		for i in 28:
			var a := Vector2.from_angle(i * TAU / 28)
			var p := Vector2(signf(a.x) * pow(absf(a.x), 0.75) * w * 0.5, signf(a.y) * pow(absf(a.y), 0.80) * w * 0.32)
			ring.append(Vector3(p.x, s[1] - 3.0 * p.x * p.x, p.y))
		bar.append(ring)
	_ws._mesh(Shapes.hull(bar), _ws._mat(Color("b3bd95"), 0.4), Vector3(0.156, 0.8385, 0.074), n).rotation.y = 0.16
	var comb := Node3D.new()
	n.add_child(comb)
	comb.position = Vector3(-0.158, 0.8535, 0.074)
	comb.rotation.y = 0.13
	var horn := _ws._mat(Color("3a2a22"), 0.3)
	_ws._box(Vector3(0.128, 0.0036, 0.009), Vector3(0, 0, -0.009), horn, comb, 0.0014)
	for x in [-0.0625, 0.0625]:
		_ws._box(Vector3(0.004, 0.0032, 0.024), Vector3(x, 0, 0.002), horn, comb, 0.001)
	for i in 17:
		_ws._box(Vector3(0.0038, 0.0026, 0.020), Vector3((i - 8) * 0.0069, 0, 0.003), horn, comb, 0.0)


## The foot under the bowl, and the plumbing in the gap behind it.
func _build_pedestal(n: Node3D) -> void:
	var china := _ws._mat(Color("dfe0d8"), 0.2)
	var white := _ws._mat(Color("d5d3c6"), 0.4)
	var dark := _ws._mat(Color("23292a"), 0.4)
	var rings: Array[PackedVector3Array] = []
	for s: Array in [
			[0.204, 0.100, 0.302, 0.19, 3.4, 0.0], [0.206, 0.099, 0.303, 0.19, 3.4, 0.022], [0.200, 0.101, 0.299, 0.19, 3.4, 0.032], [0.184, 0.104, 0.286, 0.19, 3.4, 0.046],
			[0.164, 0.106, 0.268, 0.19, 3.4, 0.090], [0.150, 0.108, 0.255, 0.18, 3.4, 0.180], [0.144, 0.108, 0.250, 0.18, 3.4, 0.320], [0.148, 0.106, 0.253, 0.18, 3.2, 0.460],
			[0.162, 0.103, 0.264, 0.18, 3.1, 0.570], [0.182, 0.099, 0.281, 0.18, 3.0, 0.636], [0.190, 0.098, 0.286, 0.18, 3.0, 0.654], [0.187, 0.100, 0.284, 0.18, 3.0, 0.6595], [0.170, 0.108, 0.274, 0.18, 3.0, 0.6605]]:
		rings.append(Shapes.plan(s, 36))
	_ws._mesh(Shapes.hull(rings, [1]), china, Vector3.ZERO, n)
	# The joint: the bowl rests on it, with a dark line between.
	_ws._mesh(Shapes.hull([Shapes.plan([0.180, 0.104, 0.279, 0.18, 3.0, 0.658], 40), Shapes.plan([0.180, 0.104, 0.279, 0.18, 3.0, 0.667], 40)]), dark, Vector3.ZERO, n)

	# A bottle trap, and its pipe into the wall.
	_ws._mesh(Shapes.turned([[0.0, 0.470], [0.022, 0.471], [0.026, 0.478], [0.027, 0.494], [0.0245, 0.496], [0.0245, 0.560], [0.028, 0.562], [0.028, 0.580], [0.017, 0.583], [0.015, 0.584], [0.015, 0.735]], 24),
		white, Vector3(0, 0, 0.058), n)
	_ws._chrome(Shapes.rounded_bar(Vector3(0, 0.540, 0.030), Vector3(0, 0.540, 0.002), 0.016, 16), Vector3.ZERO, n)
	# Cold and hot: out of the wall, through a stop valve and up to the tap.
	for s in [-1.0, 1.0]:
		var valve := Vector3(s * 0.118, 0.545, 0.046)
		_ws._chrome(Shapes.turned([[0.026, 0.0], [0.025, 0.004], [0.012, 0.009], [0.0085, 0.010], [0.0085, 0.040]], 14), Vector3(valve.x, valve.y, 0.001), n, Basis(Vector3.RIGHT, PI * 0.5))
		_ws._chrome(Shapes.turned([[0.0, -0.016], [0.0105, -0.015], [0.0115, -0.008], [0.0115, 0.010], [0.0135, 0.011], [0.0135, 0.022], [0.0115, 0.024], [0.006, 0.025]], 6, true), valve, n)
		_ws._chrome(Shapes.rounded_bar(valve, valve + Vector3(0, 0, 0.024), 0.007, 12), Vector3.ZERO, n)
		_ws._chrome(Shapes.lobed([[0.012, 0.0], [0.0150, 0.002], [0.0150, 0.010], [0.0125, 0.012]], 5, 0.14, 20), valve + Vector3(0, 0, 0.022), n, Basis(Vector3.RIGHT, PI * 0.5))
		_ws._chrome(Shapes.tube([valve + Vector3(0, 0.020, 0), valve + Vector3(0, 0.080, 0), valve + Vector3(-s * 0.012, 0.150, 0.004), valve + Vector3(-s * 0.040, 0.225, 0.014)], 0.005, 3, 8), Vector3.ZERO, n)


## A mixer with a handle each for hot and cold.
func _build_tap(n: Node3D) -> void:
	var at := Vector3(0, 0.8495, 0.066)
	var plinth: Array[PackedVector3Array] = []
	for s: Array in [[0.0, 0.0], [0.0, 0.008], [0.0015, 0.011], [0.005, 0.013], [0.012, 0.0138]]:
		plinth.append(Shapes.plan([0.158 - s[0] * 2.0, -0.025 + s[0], 0.025 - s[0], 0.0, 2.8, s[1], 2.8], 36))
	_ws._chrome(Shapes.hull(plinth), at, n)
	_ws._mesh(Shapes.hull([Shapes.plan([0.154, -0.023, 0.023, 0.0, 2.8, -0.002, 2.8], 40), Shapes.plan([0.154, -0.023, 0.023, 0.0, 2.8, 0.001, 2.8], 40)]), _ws._mat(Color("23292a"), 0.4), at, n)
	# The spout swings on the post in the middle.
	_ws._chrome(Shapes.turned([[0.021, 0.013], [0.0185, 0.018], [0.0175, 0.036], [0.0190, 0.038], [0.0190, 0.045], [0.0165, 0.0465], [0.0150, 0.056], [0.0120, 0.062], [0.011, 0.064]], 28), at, n)
	var spout := [Vector3(0, 0.056, 0), Vector3(0, 0.082, 0.004), Vector3(0, 0.102, 0.026), Vector3(0, 0.104, 0.058), Vector3(0, 0.090, 0.086), Vector3(0, 0.066, 0.099)]
	_ws._chrome(Shapes.tube(spout, 0.0105, 4, 14), at, n)
	var down := Basis(Vector3.RIGHT, PI - 0.45)
	var tip: Vector3 = at + spout[-1]
	_ws._chrome(Shapes.turned([[0.0105, -0.004], [0.0132, -0.003], [0.0132, 0.010], [0.0120, 0.0115], [0.0100, 0.0115], [0.0095, 0.009]], 24), tip, n, down)
	_ws._mesh(Shapes.turned([[0.0098, 0.0095], [0.0, 0.0095]], 18), _ws._mat(Color("4d5556"), 0.4), tip, n).basis = down
	for s in [-1.0, 1.0]:
		var stem := at + Vector3(s * 0.053, 0.0, 0)
		_ws._chrome(Shapes.turned([[0.0195, 0.0125], [0.0190, 0.018], [0.0155, 0.026], [0.0115, 0.030], [0.0115, 0.034]], 18), stem, n)
		_ws._chrome(Shapes.lobed([[0.0140, 0.032], [0.0200, 0.035], [0.0215, 0.040], [0.0205, 0.056], [0.0180, 0.0600], [0.0115, 0.0612]], 6, 0.09, 36), stem, n, Basis(Vector3.UP, s * 0.3))
		_ws._mesh(Shapes.turned([[0.0098, 0.0600], [0.0094, 0.0622], [0.0, 0.0632]], 20), _ws._mat(Color("a13a2e") if s < 0.0 else Color("35618c"), 0.3), stem, n)
	# The knob that works the plug.
	_ws._chrome(Shapes.rounded_bar(at + Vector3(0, 0.010, -0.0205), at + Vector3(0, 0.072, -0.0205), 0.0024, 8), Vector3.ZERO, n)
	_ws._chrome(Shapes.turned([[0.0024, 0.070], [0.0055, 0.074], [0.0065, 0.079], [0.0050, 0.084], [0.0, 0.0855]], 14), at + Vector3(0, 0, -0.0205), n)
