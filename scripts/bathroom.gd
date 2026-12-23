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
	var n := _st._on_wall(Vector3(0.75, 0, r.end.y), PI)
	var oval := func(profile: Array, at: Vector3, m: Material) -> void:
		_st._mesh(Shapes.turned(profile, 36), m, at, n).scale = Vector3(1.0, 1.0, 1.28)
	oval.call([[0.115, 0.0], [0.110, 0.03], [0.092, 0.12], [0.098, 0.20], [0.140, 0.30], [0.172, 0.365], [0.176, 0.39], [0.168, 0.40], [0.0, 0.40]], Vector3(0, 0, 0.43), china)
	oval.call([[0.180, 0.0], [0.184, 0.008], [0.182, 0.018], [0.0, 0.021]], Vector3(0, 0.402, 0.43), white)
	oval.call([[0.182, 0.0], [0.185, 0.008], [0.178, 0.020], [0.10, 0.026], [0.0, 0.027]], Vector3(0, 0.425, 0.43), white)
	_st._box(Vector3(0.20, 0.40, 0.26), Vector3(0, 0.20, 0.15), china, n, 0.03)
	_st._box(Vector3(0.38, 0.34, 0.17), Vector3(0, 0.60, 0.095), china, n, 0.022)
	_st._box(Vector3(0.40, 0.035, 0.19), Vector3(0, 0.785, 0.10), china, n, 0.010)
	_st._cylinder(0.022, 0.010, Vector3(0, 0.806, 0.10), chrome, n, -1.0, 20)
	_st._shadow(Vector2(0.54, 0.88), Vector3(0.75, 0.003 - Station.TOP, r.end.y - 0.40))

	# The paper, on the wall beside it.
	var holder := _st._on_wall(Vector3(r.position.x, 0.72, 10.15), PI * 0.5)
	_st._rod(Vector3(-0.07, 0.03, 0.0), Vector3(-0.07, 0.03, 0.062), 0.005, chrome, holder)
	_st._rod(Vector3(-0.07, 0.03, 0.060), Vector3(0.065, 0.03, 0.060), 0.005, chrome, holder)
	_st._cylinder(0.050, 0.10, Vector3(0, 0.0, 0.060), _st._mat(Color("e4e2d8")), holder, -1.0, 24).rotation.z = PI * 0.5
	_st._box(Vector3(0.10, 0.12, 0.001), Vector3(0, -0.06, 0.110), _st._mat(Color("e4e2d8")), holder, 0.0)


## The basin, its tap, a mirror with a shelf under it, and a towel on a rail.
func _build_basin() -> void:
	var r: Rect2 = FloorPlan.ROOMS.bathroom
	var n := _st._on_wall(Vector3(r.end.x, 0, 8.325), -PI * 0.5)
	var prints := _st._drawn(BASIN_SHEET, _draw_basin_sheet.bind(_st), true, 2)
	prints.roughness = 0.4
	_build_bowl(n)
	_build_pedestal(n)
	_build_tap(n)
	_build_bevelled_mirror(Vector2(0.44, 0.58), Vector3(0, 1.57, 0), n)
	_build_shelf(n, prints)
	_build_towel(_st._on_wall(Vector3(r.end.x, 0, 7.72), -PI * 0.5))
	_st._shadow(Vector2(0.36, 0.40), Vector3(r.end.x - 0.19, 0.003 - Station.TOP, 8.325))


## The bowl, in one piece: up the outside, over the rim, across the ledge and down to the waste.
func _build_bowl(n: Node3D) -> void:
	var china := _st._mat(Color("dfe0d8"), 0.2)
	var dark := _st._mat(Color("23292a"), 0.4)
	const AROUND := 84
	var rings: Array[PackedVector3Array] = []
	# Width, back, front, where it is widest, how square the back is, and height.
	for s: Array in [
			[0.186, 0.100, 0.284, 0.18, 3.0, 0.664], [0.190, 0.098, 0.286, 0.18, 3.0, 0.667], [0.194, 0.095, 0.288, 0.18, 3.0, 0.684],
			[0.225, 0.074, 0.303, 0.18, 3.0, 0.696], [0.305, 0.032, 0.337, 0.18, 3.6, 0.722], [0.390, 0.008, 0.374, 0.18, 4.6, 0.757],
			[0.448, 0.003, 0.399, 0.18, 6.0, 0.793], [0.476, 0.002, 0.411, 0.18, 7.0, 0.818], [0.487, 0.002, 0.417, 0.18, 7.0, 0.832],
			[0.490, 0.002, 0.419, 0.18, 7.0, 0.843], [0.486, 0.004, 0.417, 0.18, 7.0, 0.851], [0.477, 0.008, 0.412, 0.18, 7.0, 0.8548],
			[0.467, 0.013, 0.407, 0.18, 7.0, 0.8545], [0.459, 0.017, 0.403, 0.18, 7.0, 0.8515]]:
		rings.append(_plan(s, AROUND))
	# The ledge, with a hollow for soap on either side of the tap.
	var edge := rings[-1]
	var mouth := _plan([0.410, 0.128, 0.381, 0.235, 2.6, 0.8495], AROUND)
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
	_st._mesh(_hull(rings), china, Vector3.ZERO, n)

	# The waste, which the knob behind the tap opens and shuts.
	_chrome(Shapes.turned([[0.033, 0.0], [0.032, 0.0025], [0.028, 0.0035], [0.025, 0.002], [0.024, -0.001]], 28), WASTE, n)
	_st._mesh(Shapes.turned([[0.0245, 0.0], [0.0, 0.0005]], 24), dark, WASTE + Vector3(0, 0.0004, 0), n)
	_chrome(Shapes.turned([[0.010, 0.0], [0.0205, 0.0035], [0.0205, 0.0055], [0.017, 0.0072], [0.0, 0.0085]], 28), WASTE, n)
	# The overflow, high up under the tap.
	var hole := Node3D.new()
	n.add_child(hole)
	hole.position = Vector3(0, 0.815, 0.1385)
	hole.rotation.x = -0.36
	# From the inside of the slot out over its lip.
	_chrome(Shapes.loft([[0.030, 0.0065, 0.0032, 0.0], [0.030, 0.0065, 0.0032, 0.0022], [0.0325, 0.0090, 0.0045, 0.0032], [0.0380, 0.0145, 0.0072, 0.0032], [0.0405, 0.0170, 0.0085, 0.0020], [0.0405, 0.0170, 0.0085, -0.005]], false, false), Vector3.ZERO, hole)
	_st._mesh(Shapes.loft([[0.031, 0.0075, 0.0037, 0.0004], [0.031, 0.0075, 0.0037, -0.002]]), dark, Vector3.ZERO, hole)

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
	_st._mesh(_hull(bar), _st._mat(Color("b3bd95"), 0.4), Vector3(0.156, 0.8385, 0.074), n).rotation.y = 0.16
	var comb := Node3D.new()
	n.add_child(comb)
	comb.position = Vector3(-0.158, 0.8535, 0.074)
	comb.rotation.y = 0.13
	var horn := _st._mat(Color("3a2a22"), 0.3)
	_st._box(Vector3(0.128, 0.0036, 0.009), Vector3(0, 0, -0.009), horn, comb, 0.0014)
	for x in [-0.0625, 0.0625]:
		_st._box(Vector3(0.004, 0.0032, 0.024), Vector3(x, 0, 0.002), horn, comb, 0.001)
	for i in 17:
		_st._box(Vector3(0.0038, 0.0026, 0.020), Vector3((i - 8) * 0.0069, 0, 0.003), horn, comb, 0.0)


## The foot under the bowl, and the plumbing in the gap behind it.
func _build_pedestal(n: Node3D) -> void:
	var china := _st._mat(Color("dfe0d8"), 0.2)
	var white := _st._mat(Color("d5d3c6"), 0.4)
	var dark := _st._mat(Color("23292a"), 0.4)
	var rings: Array[PackedVector3Array] = []
	for s: Array in [
			[0.204, 0.100, 0.302, 0.19, 3.4, 0.0], [0.206, 0.099, 0.303, 0.19, 3.4, 0.022], [0.200, 0.101, 0.299, 0.19, 3.4, 0.032], [0.184, 0.104, 0.286, 0.19, 3.4, 0.046],
			[0.164, 0.106, 0.268, 0.19, 3.4, 0.090], [0.150, 0.108, 0.255, 0.18, 3.4, 0.180], [0.144, 0.108, 0.250, 0.18, 3.4, 0.320], [0.148, 0.106, 0.253, 0.18, 3.2, 0.460],
			[0.162, 0.103, 0.264, 0.18, 3.1, 0.570], [0.182, 0.099, 0.281, 0.18, 3.0, 0.636], [0.190, 0.098, 0.286, 0.18, 3.0, 0.654], [0.187, 0.100, 0.284, 0.18, 3.0, 0.6595], [0.170, 0.108, 0.274, 0.18, 3.0, 0.6605]]:
		rings.append(_plan(s, 36))
	_st._mesh(_hull(rings, [1]), china, Vector3.ZERO, n)
	# The joint: the bowl rests on it, with a dark line between.
	_st._mesh(_hull([_plan([0.180, 0.104, 0.279, 0.18, 3.0, 0.658], 40), _plan([0.180, 0.104, 0.279, 0.18, 3.0, 0.667], 40)]), dark, Vector3.ZERO, n)

	# A bottle trap, and its pipe into the wall.
	_st._mesh(Shapes.turned([[0.0, 0.470], [0.022, 0.471], [0.026, 0.478], [0.027, 0.494], [0.0245, 0.496], [0.0245, 0.560], [0.028, 0.562], [0.028, 0.580], [0.017, 0.583], [0.015, 0.584], [0.015, 0.735]], 24),
		white, Vector3(0, 0, 0.058), n)
	_chrome(_rounded_bar(Vector3(0, 0.540, 0.030), Vector3(0, 0.540, 0.002), 0.016, 16), Vector3.ZERO, n)
	# Cold and hot: out of the wall, through a stop valve and up to the tap.
	for s in [-1.0, 1.0]:
		var valve := Vector3(s * 0.118, 0.545, 0.046)
		_chrome(Shapes.turned([[0.026, 0.0], [0.025, 0.004], [0.012, 0.009], [0.0085, 0.010], [0.0085, 0.040]], 14), Vector3(valve.x, valve.y, 0.001), n, Basis(Vector3.RIGHT, PI * 0.5))
		_chrome(Shapes.turned([[0.0, -0.016], [0.0105, -0.015], [0.0115, -0.008], [0.0115, 0.010], [0.0135, 0.011], [0.0135, 0.022], [0.0115, 0.024], [0.006, 0.025]], 6, true), valve, n)
		_chrome(_rounded_bar(valve, valve + Vector3(0, 0, 0.024), 0.007, 12), Vector3.ZERO, n)
		_chrome(_lobed([[0.012, 0.0], [0.0150, 0.002], [0.0150, 0.010], [0.0125, 0.012]], 5, 0.14, 20), valve + Vector3(0, 0, 0.022), n, Basis(Vector3.RIGHT, PI * 0.5))
		_chrome(Shapes.tube([valve + Vector3(0, 0.020, 0), valve + Vector3(0, 0.080, 0), valve + Vector3(-s * 0.012, 0.150, 0.004), valve + Vector3(-s * 0.040, 0.225, 0.014)], 0.005, 3, 8), Vector3.ZERO, n)


## A mixer with a handle each for hot and cold.
func _build_tap(n: Node3D) -> void:
	var at := Vector3(0, 0.8495, 0.066)
	var plinth: Array[PackedVector3Array] = []
	for s: Array in [[0.0, 0.0], [0.0, 0.008], [0.0015, 0.011], [0.005, 0.013], [0.012, 0.0138]]:
		plinth.append(_plan([0.158 - s[0] * 2.0, -0.025 + s[0], 0.025 - s[0], 0.0, 2.8, s[1], 2.8], 36))
	_chrome(_hull(plinth), at, n)
	_st._mesh(_hull([_plan([0.154, -0.023, 0.023, 0.0, 2.8, -0.002, 2.8], 40), _plan([0.154, -0.023, 0.023, 0.0, 2.8, 0.001, 2.8], 40)]), _st._mat(Color("23292a"), 0.4), at, n)
	# The spout swings on the post in the middle.
	_chrome(Shapes.turned([[0.021, 0.013], [0.0185, 0.018], [0.0175, 0.036], [0.0190, 0.038], [0.0190, 0.045], [0.0165, 0.0465], [0.0150, 0.056], [0.0120, 0.062], [0.011, 0.064]], 28), at, n)
	var spout := [Vector3(0, 0.056, 0), Vector3(0, 0.082, 0.004), Vector3(0, 0.102, 0.026), Vector3(0, 0.104, 0.058), Vector3(0, 0.090, 0.086), Vector3(0, 0.066, 0.099)]
	_chrome(Shapes.tube(spout, 0.0105, 4, 14), at, n)
	var down := Basis(Vector3.RIGHT, PI - 0.45)
	var tip: Vector3 = at + spout[-1]
	_chrome(Shapes.turned([[0.0105, -0.004], [0.0132, -0.003], [0.0132, 0.010], [0.0120, 0.0115], [0.0100, 0.0115], [0.0095, 0.009]], 24), tip, n, down)
	_st._mesh(Shapes.turned([[0.0098, 0.0095], [0.0, 0.0095]], 18), _st._mat(Color("4d5556"), 0.4), tip, n).basis = down
	for s in [-1.0, 1.0]:
		var stem := at + Vector3(s * 0.053, 0.0, 0)
		_chrome(Shapes.turned([[0.0195, 0.0125], [0.0190, 0.018], [0.0155, 0.026], [0.0115, 0.030], [0.0115, 0.034]], 18), stem, n)
		_chrome(_lobed([[0.0140, 0.032], [0.0200, 0.035], [0.0215, 0.040], [0.0205, 0.056], [0.0180, 0.0600], [0.0115, 0.0612]], 6, 0.09, 36), stem, n, Basis(Vector3.UP, s * 0.3))
		_st._mesh(Shapes.turned([[0.0098, 0.0600], [0.0094, 0.0622], [0.0, 0.0632]], 20), _st._mat(Color("a13a2e") if s < 0.0 else Color("35618c"), 0.3), stem, n)
	# The knob that works the plug.
	_chrome(_rounded_bar(at + Vector3(0, 0.010, -0.0205), at + Vector3(0, 0.072, -0.0205), 0.0024, 8), Vector3.ZERO, n)
	_chrome(Shapes.turned([[0.0024, 0.070], [0.0055, 0.074], [0.0065, 0.079], [0.0050, 0.084], [0.0, 0.0855]], 14), at + Vector3(0, 0, -0.0205), n)


## Clear glass with a ground edge, held off the wall by four clips. There is nothing to see in it but
## the light in the room, as in the mirror in the bedroom.
func _build_bevelled_mirror(dims: Vector2, at: Vector3, n: Node3D) -> void:
	const BEVEL := 0.018
	_st._mesh(Shapes.halo(dims - Vector2(0.01, 0.01), 0.022, 0.8), _st._blob, at + Vector3(0.0, -0.007, 0.0012), n)
	var white := _st._mat(Color.WHITE, 0.2)
	var tone := func(x: float, y: float) -> Color:
		var k := 0.5 + 0.5 * (x / dims.x + y / dims.y)
		var c := Color("596763").lerp(Color("a3b0aa"), k)
		# Two streaks across, a wide one and a narrow one.
		var d := x * 0.8 + y * 0.6
		var streak := (1.0 - smoothstep(0.045, 0.075, absf(d - 0.035))) + 0.7 * (1.0 - smoothstep(0.004, 0.030, absf(d + 0.095)))
		return c.lerp(Color("c3cec8"), 0.24 * streak)
	var inner := dims * 0.5 - Vector2(BEVEL, BEVEL)
	# The points stand in lines along the streaks, so that these have smooth edges.
	var slant := 0.75
	var reach := inner.x + inner.y * slant
	var st := Shapes._begin()
	for j in 6:
		for i in 34:
			var p := []
			for k: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1)]:
				var y := lerpf(inner.y, -inner.y, (j + k.y) / 6.0)
				p.append(Vector3(clampf(lerpf(-reach, reach, (i + k.x) / 34.0) - y * slant, -inner.x, inner.x), y, 0.0100))
			for k: int in [0, 1, 2, 0, 2, 3]:
				st.set_color(tone.call(p[k].x, p[k].y))
				st.set_normal(Vector3.BACK)
				st.add_vertex(p[k])
	# The bevel shows another part of the room on each side.
	for i in 4:
		var a: Vector2 = [Vector2(-1, 1), Vector2(1, 1), Vector2(1, -1), Vector2(-1, -1)][i]
		var b: Vector2 = [Vector2(1, 1), Vector2(1, -1), Vector2(-1, -1), Vector2(-1, 1)][i]
		var out := Vector3(a.x + b.x, a.y + b.y, 0) * 0.5
		var face := (Vector3.BACK * 3.0 + out).normalized()
		var p := [a * inner, b * inner, b * dims * 0.5, a * dims * 0.5]
		st.set_color([Color("c9d3cd"), Color("8d9b96"), Color("66746f"), Color("aab6b0")][i])
		var on := func(k: int, z: float) -> Vector3: return Vector3(p[k].x, p[k].y, z)
		Shapes._quad(st, on.call(0, 0.0100), on.call(1, 0.0100), on.call(2, 0.0075), on.call(3, 0.0075), face, face, face, face)
		st.set_color(Color("4c6a60"))
		Shapes._quad(st, on.call(3, 0.0075), on.call(2, 0.0075), on.call(2, 0.0035), on.call(3, 0.0035), out, out, out, out)
	_st._mesh(st.commit_to_arrays(), white, at, n)
	for x in [-1.0, 1.0]:
		for y in [-1.0, 1.0]:
			var clip := at + Vector3(x * 0.135, y * dims.y * 0.5, 0)
			_chrome(Shapes.box(Vector3(0.020, 0.005, 0.0145), 0.0015), clip + Vector3(0, y * 0.0030, 0.0074), n)
			_chrome(Shapes.loft([[0.016, 0.013, 0.004, 0.0142], [0.020, 0.017, 0.005, 0.0130], [0.020, 0.017, 0.005, 0.0110]]), clip + Vector3(0, -y * 0.0030, 0), n)


## White glass on two chromed brackets, with a rail so that nothing slides off.
func _build_shelf(n: Node3D, prints: Material) -> void:
	const TOP := 1.186
	const HALF := 0.24
	_st._mesh(Shapes.loft([[HALF * 2.0, 0.112, 0.014, 0.0080], [HALF * 2.0, 0.112, 0.014, 0.0070], [HALF * 2.0 - 0.003, 0.109, 0.013, 0.0]]),
		_st._mat(Color("d3d8d0"), 0.2), Vector3(0, TOP - 0.008, 0.064), n).rotation.x = -PI * 0.5
	for x in [-0.165, 0.165]:
		_chrome(Shapes.turned([[0.017, 0.0], [0.0165, 0.004], [0.011, 0.007], [0.0075, 0.009], [0.0070, 0.016]], 22), Vector3(x, TOP - 0.020, 0.001), n, Basis(Vector3.RIGHT, PI * 0.5))
		_chrome(Shapes.loft([[0.012, 0.007, 0.003, 0.108], [0.014, 0.010, 0.004, 0.104], [0.014, 0.013, 0.005, 0.010]]), Vector3(x, TOP - 0.0155, 0), n)
	for x in [-0.222, 0.0, 0.222]:
		_chrome(Shapes.turned([[0.0065, 0.0], [0.0060, 0.003], [0.0036, 0.004], [0.0036, 0.018]], 12), Vector3(x, TOP, 0.111), n)
	_chrome(_rounded_bar(Vector3(-0.230, TOP + 0.020, 0.111), Vector3(0.230, TOP + 0.020, 0.111), 0.0040, 10), Vector3.ZERO, n)

	# A tumbler with two toothbrushes.
	var cup := Vector3(-0.170, TOP, 0.058)
	_st._mesh(Shapes.turned([[0.0, 0.002], [0.026, 0.002], [0.0275, 0.0], [0.0290, 0.002], [0.0297, 0.014], [0.0288, 0.0155], [0.0289, 0.0175], [0.0300, 0.019], [0.0334, 0.086], [0.0345, 0.0880], [0.0346, 0.0905], [0.0335, 0.0920], [0.0322, 0.0905], [0.0285, 0.010], [0.0, 0.009]], 24),
		_st._mat(Color("4f7a74"), 0.3), cup, n)
	_toothbrush(cup + Vector3(0.012, 0.011, 0.006), cup + Vector3(-0.041, 0.186, -0.010), 0.5, Color("a8463a"), n)
	_toothbrush(cup + Vector3(-0.014, 0.011, 0.004), cup + Vector3(0.040, 0.183, 0.002), -0.6, Color("3c6592"), n)

	# Toothpaste, rolled up from the end.
	var tube := Node3D.new()
	n.add_child(tube)
	tube.position = Vector3(-0.034, TOP, 0.066)
	tube.rotation.y = -0.09
	var skin := func(u: float, a: float, more: float) -> Vector3:
		var flat := smoothstep(0.0, 1.0, u)
		var tall := lerpf(0.0165, 0.0032, flat) - 0.0022 * sin(u * PI) * sin(u * 7.0)
		var wide := lerpf(0.0165, 0.0245, flat)
		return Vector3(0.044 - u * 0.104, tall + sin(a) * (tall + more), cos(a) * (wide + more))
	var rings: Array[PackedVector3Array] = []
	for k in 11:
		var ring := PackedVector3Array()
		for i in 22:
			ring.append(skin.call(1.0 - k / 10.0, i * TAU / 22, 0.0))
		rings.append(ring)
	var cream := _st._mat(Color("d9d8cc"), 0.4)
	_st._mesh(_hull(rings), cream, Vector3.ZERO, tube)
	_st._mesh(Shapes.printed(func(p: Vector2) -> Vector3: return skin.call(0.94 - p.x * 0.92, PI * (0.90 - 0.80 * p.y), 0.0006), Vector2i(10, 9), _st._portion(PASTE, BASIN_SHEET)), prints, Vector3.ZERO, tube)
	_st._mesh(_rounded_bar(Vector3(-0.064, 0.0052, -0.0245), Vector3(-0.064, 0.0052, 0.0245), 0.0052, 12), cream, Vector3.ZERO, tube)
	var out := Basis(Vector3.BACK, -PI * 0.5)
	_st._mesh(Shapes.turned([[0.0165, 0.0], [0.0160, 0.002], [0.0070, 0.008], [0.0070, 0.010]], 24), cream, Vector3(0.044, 0.0165, 0), tube).basis = out
	_st._mesh(_lobed([[0.0110, 0.009], [0.0112, 0.010], [0.0095, 0.024], [0.0080, 0.0255]], 14, 0.05, 42), _st._mat(Color("3f7a6a"), 0.4), Vector3(0.044, 0.0165, 0), tube).basis = out

	# Shaving foam.
	var can := Vector3(0.090, TOP, 0.055)
	_st._mesh(Shapes.turned([[0.0, 0.002], [0.0215, 0.002], [0.0235, 0.0], [0.0252, 0.002], [0.0245, 0.004], [0.0245, 0.112], [0.0252, 0.114], [0.0240, 0.117], [0.0200, 0.120]], 26), _st._mat(Color("b4b8ba"), 0.3), can, n)
	_st._mesh(Shapes.printed(func(p: Vector2) -> Vector3:
		var a := (0.5 - p.x) * TAU * 0.96
		return Vector3(-sin(a) * 0.0250, 0.110 - p.y * 0.104, cos(a) * 0.0250), Vector2i(26, 1), _st._portion(FOAM, BASIN_SHEET)), prints, can, n).rotation.y = -0.10
	_st._mesh(Shapes.turned([[0.0225, 0.1165], [0.0225, 0.139], [0.0215, 0.1425], [0.0185, 0.1445], [0.0, 0.145]], 26), _st._mat(Color("a33b30"), 0.3), can, n)

	# Shampoo in a flat bottle.
	var bottle := Node3D.new()
	n.add_child(bottle)
	bottle.position = Vector3(0.166, TOP, 0.052)
	bottle.rotation.y = -0.22
	var glass := _st._mat(Color("3e5f46"), 0.3)
	# Lofted lying down, from the top to the bottom.
	_st._mesh(Shapes.loft([[0.019, 0.019, 0.0095, 0.112], [0.024, 0.021, 0.0104, 0.107], [0.042, 0.027, 0.012, 0.099], [0.052, 0.031, 0.013, 0.088], [0.054, 0.032, 0.013, 0.078], [0.054, 0.032, 0.013, 0.006], [0.051, 0.029, 0.012, 0.001], [0.048, 0.026, 0.010, 0.0]], true, true, true),
		glass, Vector3.ZERO, bottle).rotation.x = -PI * 0.5
	_st._mesh(Shapes.sheet(Vector2(0.026, 0.056), _st._portion(SHAMPOO, BASIN_SHEET), _st._level, 1), prints, Vector3(0, 0.045, 0.0168), bottle)
	_st._mesh(_lobed([[0.0115, 0.111], [0.0118, 0.112], [0.0112, 0.128], [0.0100, 0.1295]], 14, 0.04, 42), _st._mat(Color("d5d3c6"), 0.4), Vector3.ZERO, bottle)


## A toothbrush that stands on `foot` with its head at `tip`, turned by `spin` around itself.
func _toothbrush(foot: Vector3, tip: Vector3, spin: float, c: Color, n: Node3D) -> void:
	var brush := Node3D.new()
	n.add_child(brush)
	brush.position = foot
	brush.quaternion = Quaternion(Vector3.UP, (tip - foot).normalized()) * Quaternion(Vector3.UP, spin)
	var plastic := _st._mat(c, 0.3)
	var rings: Array[PackedVector3Array] = []
	# Width, thickness and height.
	for s: Array in [[0.007, 0.004, 0.0], [0.011, 0.0055, 0.004], [0.012, 0.006, 0.050], [0.0125, 0.007, 0.090], [0.0085, 0.006, 0.112], [0.0055, 0.0048, 0.130], [0.0055, 0.0046, 0.146], [0.0105, 0.0050, 0.153], [0.0115, 0.0050, 0.160], [0.0110, 0.0050, 0.178], [0.0060, 0.0040, 0.183]]:
		rings.append(_plan([s[0], -s[1] * 0.5, s[1] * 0.5, 0.0, 2.6, s[2], 2.6], 12))
	_st._mesh(_hull(rings), plastic, Vector3.ZERO, brush)
	for i in 5:
		for side in [-1.0, 1.0]:
			_st._box(Vector3(0.0042, 0.0042, 0.0095), Vector3(side * 0.0027, 0.1555 + i * 0.0053, 0.0070), _st._mat(Color("dcdacd") if i != 2 else c.lerp(Color("dcdacd"), 0.45), 0.4), brush, 0.0)


## A towel, folded double and hung over a rail, a little unevenly.
func _build_towel(rail: Node3D) -> void:
	const RAIL := Vector3(0, 1.20, 0.066)
	_chrome(_rounded_bar(RAIL + Vector3(-0.236, 0, 0), RAIL + Vector3(0.236, 0, 0), 0.0085, 16), Vector3.ZERO, rail)
	for s in [-1.0, 1.0]:
		_chrome(Shapes.turned([[0.024, 0.0], [0.0235, 0.005], [0.019, 0.008], [0.011, 0.011], [0.0095, 0.016], [0.0095, 0.052], [0.0135, 0.056]], 18), Vector3(s * 0.236, RAIL.y, 0.001), rail, Basis(Vector3.RIGHT, PI * 0.5))
		_chrome(Shapes.turned([[0.0, -0.0155], [0.010, -0.0150], [0.0140, -0.011], [0.0150, -0.006], [0.0150, 0.006], [0.0140, 0.011], [0.010, 0.0150], [0.0, 0.0155]], 18), RAIL + Vector3(s * 0.236, 0, 0), rail, Basis(Vector3.BACK, PI * 0.5))
	_st._mesh(Shapes.halo(Vector2(0.29, 0.46), 0.05, 0.5), _st._blob, Vector3(-0.005, 0.95, 0.0012), rail)

	var plain := Color("b7764f")
	var pale := Color("d8c39a")
	var deep := Color("7c4632")
	# From the hem in front, over the rail, to the hem behind: how far down as a part of the
	# length, the thickness, and the colour from there on. The woven bands are thinner than the pile.
	var rows := [[1.0, 0.55, plain], [0.996, 0.95, plain], [0.985, 1.05, plain], [0.966, 1.0, plain], [0.962, 0.90, plain], [0.956, 1.0, plain], [0.93, 1.0, plain], [0.895, 1.0, plain],
		[0.892, 0.88, deep], [0.876, 0.88, plain], [0.873, 1.0, plain], [0.857, 1.0, plain], [0.854, 0.88, pale], [0.820, 0.88, pale], [0.786, 0.88, plain], [0.783, 1.0, plain], [0.767, 1.0, plain], [0.764, 0.88, deep], [0.748, 0.88, plain], [0.745, 1.0, plain]]
	for f in [0.66, 0.55, 0.44, 0.33, 0.22, 0.11, 0.03]:
		rows.append([f, 1.0, plain])
	var over := rows.size()  # the bend over the rail
	for i in 7:
		rows.append([i / 6.0, 1.0, plain])
	for f in [0.05, 0.25, 0.50, 0.75, 0.95, 0.995]:
		rows.append([f, 1.0, plain])
	rows.append([1.0, 0.55, plain])

	const THICK := 0.0060  # half of it
	const BEND := 0.0190  # from the middle of the rail to the middle of the cloth
	const ACROSS := 24
	var rings: Array[PackedVector3Array] = []
	var tints: Array[Color] = []
	for k in rows.size():
		var f: float = rows[k][0]
		var thick: float = THICK * rows[k][1]
		var front := k < over
		var back := k > over + 6
		var ring := PackedVector3Array()
		# Along the front, round the fold at one side, back along the inside, and past the two
		# loose edges at the other.
		var way := []
		for i in ACROSS + 1:
			way.append(Vector2(1.0 - i * 2.0 / ACROSS, 1.0))
		way.append_array([Vector2(-1.012, 0.75), Vector2(-1.008, 0.35), Vector2(-0.985, 0.0), Vector2(-1.008, -0.35), Vector2(-1.012, -0.75)])
		for i in ACROSS + 1:
			way.append(Vector2(-1.0 + i * 2.0 / ACROSS, -1.0))
		way.append_array([Vector2(1.018, -0.8), Vector2(1.030, -0.3), Vector2(1.030, 0.3), Vector2(1.018, 0.8)])
		way.reverse()
		for q: Vector2 in way:
			var down := f if front or back else 0.0
			# Gathered a little on the rail, and a little askew below it.
			var x := q.x * 0.168 * (1.0 - 0.035 * down) - 0.006 * down * (1.0 if front else -1.0)
			var fold := (sin(q.x * 7.4 + 0.9 + down * 0.4) + 0.35 * sin(q.x * 12.5 + 0.4 - down * 0.7)) * 0.0105 * smoothstep(0.0, 0.85, down)
			fold += 0.0012 * sin(q.x * 15.0) * (1.0 - down)
			var off := q.y * thick + fold
			if front:
				var drop := f * (0.555 + 0.014 * q.x + 0.004 * sin(q.x * 5.0))
				ring.append(RAIL + Vector3(x, -drop, BEND + off + 0.004 * down))
			elif back:
				ring.append(RAIL + Vector3(x, -f * (0.44 - 0.010 * q.x), -BEND - q.y * thick - fold * 0.7))
			else:
				ring.append(RAIL + Vector3(x, 0, 0) + Vector3(0, sin(f * PI), cos(f * PI)) * (BEND + off))
		rings.append(ring)
		tints.append(rows[k][2])
	var cloth := _st._grained(Color.WHITE, "carpet", 5.0)
	cloth.vertex_color_use_as_albedo = true
	cloth.vertex_color_is_srgb = true
	_st._mesh(_hull(rings, [], tints), cloth, Vector3.ZERO, rail)


const WASTE := Vector3(0, 0.7215, 0.245)

const BASIN_SHEET := Vector2i(1060, 440)
const PASTE := Rect2(0, 0, 420, 210)
const FOAM := Rect2(430, 0, 620, 430)
const SHAMPOO := Rect2(0, 220, 104, 218)


## The print on the things on the shelf. It is static, since this object is gone by the time it is drawn.
static func _draw_basin_sheet(c: Control, st: Station) -> void:
	var paper := Color("d9d8cc")
	var ink := Color("2d3a44")
	var green := Color("3f7a6a")
	c.draw_rect(PASTE, paper)
	c.draw_rect(Rect2(0, 62, 420, 86), green)
	c.draw_rect(Rect2(0, 154, 420, 7), Color("a33b30"))
	st._centred(c, "MINTA", 126, 270, 62, paper, 90)
	st._centred(c, "TOOTHPASTE WITH FLUORIDE", 184, 330, 20, ink, 60)
	# All around the can, with its front in the middle.
	var o := FOAM.position
	c.draw_rect(FOAM, Color("2f4a63"))
	c.draw_rect(Rect2(o + Vector2(0, 26), Vector2(620, 12)), paper)
	c.draw_rect(Rect2(o + Vector2(0, 330), Vector2(620, 62)), Color("a33b30"))
	c.draw_rect(Rect2(o + Vector2(0, 398), Vector2(620, 8)), paper)
	st._centred(c, "BARTO", o.y + 140, 200, 60, paper, o.x + 210)
	st._centred(c, "SHAVING FOAM", o.y + 186, 200, 23, paper, o.x + 210)
	c.draw_line(o + Vector2(250, 206), o + Vector2(370, 206), paper, 4.0)
	st._centred(c, "MENTHOL", o.y + 240, 200, 20, Color("9fb8b0"), o.x + 210)
	st._centred(c, "200 ml", o.y + 372, 200, 28, paper, o.x + 210)
	for i in 9:  # the small print on the back
		c.draw_rect(Rect2(o + Vector2(20, 90 + i * 20), Vector2([120, 104, 114, 90, 118, 110, 60, 112, 80][i], 6)), Color("9aa8ac"))
	o = SHAMPOO.position
	c.draw_rect(SHAMPOO, paper)
	c.draw_rect(Rect2(o + Vector2(7, 7), SHAMPOO.size - Vector2(14, 14)), Color("3e5f46"), false, 3.0)
	for i in 3:  # a spruce
		var y := o.y + 26 + i * 18
		var w := 15.0 + i * 8.0
		c.draw_colored_polygon(PackedVector2Array([Vector2(o.x + 52, y), Vector2(o.x + 52 + w, y + 30), Vector2(o.x + 52 - w, y + 30)]), Color("3e5f46"))
	c.draw_rect(Rect2(o + Vector2(48, 92), Vector2(8, 12)), Color("6b4a33"))
	st._centred(c, "GRANA", o.y + 138, 104, 25, Color("3e5f46"), o.x)
	st._centred(c, "SHAMPOO", o.y + 162, 104, 16, ink, o.x)
	st._centred(c, "250 ml", o.y + 198, 104, 15, ink, o.x)


## The outline of a basin, seen from above: rounded in front and squarer behind. `s` is its width,
## where its back and its front are, where it is widest, how square the back is (2 is an ellipse),
## its height, and how square the front is if it isn't nearly an ellipse. The points are evenly spaced.
static func _plan(s: Array, count: int) -> PackedVector3Array:
	const FINE := 720
	var fine := PackedVector2Array()
	var length := PackedFloat32Array([0.0])
	for i in FINE + 1:
		var a := Vector2.from_angle((0.25 + float(i) / FINE) * TAU)
		var e: float = 2.0 / (s[4] if a.y < 0.0 else (s[6] if s.size() > 6 else 2.2))
		var deep: float = s[3] - s[1] if a.y < 0.0 else s[2] - s[3]
		fine.append(Vector2(signf(a.x) * pow(absf(a.x), e) * s[0] * 0.5, s[3] + signf(a.y) * pow(absf(a.y), e) * deep))
		if i > 0:
			length.append(length[-1] + fine[i].distance_to(fine[i - 1]))
	var ring := PackedVector3Array()
	var k := 0
	for i in count:
		var want := length[-1] * i / count
		while length[k + 1] < want:
			k += 1
		var p := fine[k].lerp(fine[k + 1], inverse_lerp(length[k], length[k + 1], want))
		ring.append(Vector3(p.x, s[5], p.y))
	return ring


## A closed surface through rings with the same number of points, which run from X to Z as seen
## from the first to the last going up. It is shaded as one curved surface, but for an edge at
## the rings in `crisp`. `tints` colours each stretch, from its ring to the next.
static func _hull(rings: Array[PackedVector3Array], crisp: Array[int] = [], tints: Array[Color] = []) -> Array:
	var st := Shapes._begin()
	var group := 0
	st.set_smooth_group(group)
	for k in rings.size() - 1:
		if k in crisp:
			group += 1
			st.set_smooth_group(group)
		if tints:
			st.set_color(tints[k])
		var count := rings[k].size()
		for i in count:
			var j := (i + 1) % count
			for v: Vector3 in [rings[k][i], rings[k][j], rings[k + 1][i], rings[k][j], rings[k + 1][j], rings[k + 1][i]]:
				st.add_vertex(v)
	for end in [0, rings.size() - 1]:
		if tints:
			st.set_color(tints[end])
		st.set_smooth_group(100 + end)
		var ring := rings[end]
		# In strips across, since the end of a cloth is long and bent.
		var count := ring.size()
		for i in count / 2 - 1:
			var a := ring[i]
			var b := ring[i + 1]
			var c := ring[count - 1 - i]
			var d := ring[count - 2 - i]
			for v: Vector3 in ([a, c, b, b, c, d] if end == 0 else [a, b, c, b, d, c]):
				st.add_vertex(v)
	st.generate_normals()
	return st.commit_to_arrays()


## A knob with `lobes` to grip it by, from a list of [radius, y] going up.
static func _lobed(profile: Array, lobes: int, depth: float, count: int) -> Array:
	var rings: Array[PackedVector3Array] = []
	for s: Array in profile:
		var ring := PackedVector3Array()
		for i in count:
			var a := i * TAU / count
			var r: float = s[0] * (1.0 - depth * (0.5 - 0.5 * cos(a * lobes)))
			ring.append(Vector3(cos(a) * r, s[1], sin(a) * r))
		rings.append(ring)
	return _hull(rings)


## A round bar from a to b, with flat ends.
static func _rounded_bar(a: Vector3, b: Vector3, r: float, sides: int) -> Array:
	var h := a.distance_to(b)
	var bar := Shapes.turned([[0.0, 0.0], [r * 0.85, 0.0], [r, r * 0.15], [r, h - r * 0.15], [r * 0.85, h], [0.0, h]], sides)
	var turn := Transform3D(Basis(Quaternion(Vector3.UP, (b - a).normalized())), a)
	bar[Mesh.ARRAY_VERTEX] = turn * (bar[Mesh.ARRAY_VERTEX] as PackedVector3Array)
	bar[Mesh.ARRAY_NORMAL] = Transform3D(turn.basis, Vector3.ZERO) * (bar[Mesh.ARRAY_NORMAL] as PackedVector3Array)
	return bar


## Something chromed on the wall of `n`. Nothing in the station reflects, so each point gets the
## brightness of what it would show to someone standing in front: the lamp, the tiles or the floor.
func _chrome(arrays: Array, at: Vector3, n: Node3D, turn := Basis.IDENTITY) -> Station.Part:
	var eye := Vector3(0.0, 0.5, 1.0).normalized()
	var shine := PackedColorArray()
	for v: Vector3 in arrays[Mesh.ARRAY_NORMAL]:
		var up := (turn * v).normalized()
		var to := up * up.dot(eye) * 2.0 - eye
		var k := to.y + 0.25 * to.x
		var c := Color("4b5655").lerp(Color("8f9897"), smoothstep(-0.55, -0.05, k))
		shine.append(c.lerp(Color("cdd2cf"), smoothstep(0.25, 0.75, k)))
	arrays[Mesh.ARRAY_COLOR] = shine
	var part := _st._mesh(arrays, _st._mat(Color.WHITE, 0.2), at, n)
	part.basis = turn
	return part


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
