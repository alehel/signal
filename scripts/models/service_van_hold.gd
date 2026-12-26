class_name ServiceVanHold
extends RefCounted
## The inside of the van, which it is built with: see service_van.gd. You look into the hold through its doors, and into
## the cab through the windows only. x is to the left as you sit in it, y up, and z forward.

const FLOOR := 0.66
const WALL := 0.835                     ## The bulkhead between the cab and the hold.
const BENCH := Vector3(1.16, 0.42, 0.31)  ## The bench against that, with the spare fuses on it.
const LINING := Color("a9aca8")

var _ws: Workshop
var _van: ServiceVan
var _dark: Material
var _trim: Material
var _steel: Material
var _rubber: Material
var _rack: Material
var _front: Material


func _init(workshop: Workshop, van: ServiceVan) -> void:
	_ws = workshop
	_van = van


## Where the tray with the fuses lies, in the van: its back is down, and you read it from behind.
static func tray_at() -> Transform3D:
	return Transform3D(Basis(Vector3.LEFT, Vector3.BACK, Vector3.UP), Vector3(0, FLOOR + BENCH.y + 0.006, WALL - 0.175))


func build(n: Node3D) -> void:
	_dark = _ws._mat(Color("1d1f20"), 0.6)
	_trim = _ws._mat(Color("3b3f42"), 0.8)
	_steel = _ws._mat(Color("8d9294"), 0.4)
	_rubber = _ws._mat(Color("121314"), 0.9)
	_build_hold(n)
	_build_goods(n)
	_build_cab(n)


func _build_hold(n: Node3D) -> void:
	var wall := _ws._mat(Color.WHITE, 0.8)
	var white := _ws._mat(LINING, 0.8)
	var mat := _ws._mat(Color("35373a"), 0.95)
	var back := -2.18
	_ws._box(Vector3(1.56, 0.02, WALL - back), Vector3(0, FLOOR - 0.01, (WALL + back) * 0.5), mat, n, 0.0)
	_ws._box(Vector3(1.10, 0.24, 4.2), Vector3(0, 0.46, 0), _rubber, n, 0.0)  # what is under it
	_ws._box(Vector3(1.45, 0.01, WALL + 2.07), Vector3(0, ServiceVan.EAVE - 0.004, (WALL - 2.07) * 0.5), white, n, 0.0)
	for i in 5:
		_ws._box(Vector3(1.40, 0.022, 0.045), Vector3(0, ServiceVan.EAVE - 0.018, 0.45 - i * 0.55), white, n, 0.006)
	for right: float in [-1.0, 1.0]:
		var on := func(s: float, y: float) -> Vector3: return ServiceVan.side(s, y, right)
		_van.panel(on, ServiceVan.stops(-ServiceVan.FAR, ServiceVan.DOOR.position.x, 0.4), ServiceVan.stops(FLOOR, ServiceVan.EAVE, 0.12), [], -ServiceVan.THICK - 0.012, wall, LINING, n)
		_van.panel(on, ServiceVan.stops(ServiceVan.DOOR.position.x, WALL, 0.4), ServiceVan.stops(ServiceVan.DOOR.end.y, ServiceVan.EAVE, 0.05), [], -ServiceVan.THICK, wall, LINING, n)
		_van.panel(func(k: float, y: float) -> Vector3: return ServiceVan.bend(k, y, right, false), ServiceVan.stops(0.0, 1.0, 0.25), ServiceVan.stops(FLOOR, ServiceVan.EAVE, 0.15), [], -ServiceVan.THICK, wall, LINING, n)
		_van._sheet(on, Rect2(-2.02, 0.74, 1.48, 0.46), -ServiceVan.THICK - 0.020, n)
		for z: float in [-0.56, -1.25, -1.95]:  # the ribs
			_ws._box(Vector3(0.022, 0.60, 0.05), Vector3(right * 0.722, 1.50, z), white, n, 0.006).rotation.z = right * 0.13
		_ws._box(Vector3(0.36, 0.25, 0.86), Vector3(right * 0.60, FLOOR + 0.115, ServiceVan.AXLES[1]), white, n, 0.05)
		# The step in the door, and the edge of the floor over it.
		_ws._box(Vector3(0.24, 0.02, ServiceVan.DOOR.size.x), Vector3(right * 0.70, 0.45, ServiceVan.DOOR.get_center().x), _ws._mat(Color("6d6f6c"), 0.8), n, 0.0)
		_ws._box(Vector3(0.02, 0.20, ServiceVan.DOOR.size.x), Vector3(right * 0.59, 0.555, ServiceVan.DOOR.get_center().x), _ws._mat(Color("8b8d89"), 0.8), n, 0.0)
		_ws._box(Vector3(0.20, 0.022, ServiceVan.DOOR.size.x), Vector3(right * 0.68, FLOOR - 0.010, ServiceVan.DOOR.get_center().x), mat, n, 0.0)
		_ws._box(Vector3(0.016, 0.026, ServiceVan.DOOR.size.x), Vector3(right * 0.782, FLOOR - 0.010, ServiceVan.DOOR.get_center().x), _steel, n, 0.003)
	_van.panel(ServiceVan.tail, ServiceVan.stops(-1.0, 1.0, 0.4, [ServiceVan.HATCH_HOLE.position.x, ServiceVan.HATCH_HOLE.end.x]),
		ServiceVan.stops(FLOOR, ServiceVan.EAVE, 0.15, [ServiceVan.HATCH_HOLE.position.y, ServiceVan.HATCH_HOLE.end.y]), [ServiceVan.HATCH_HOLE], -ServiceVan.THICK, wall, LINING, n)
	# The bulkhead, with a small window.
	var grey := _ws._mat(Color("3c4146"), 0.7)
	for q: Array in [[Vector3(1.62, 0.70, 0.02), 1.00], [Vector3(1.44, 0.26, 0.02), 1.72]]:
		_ws._box(q[0], Vector3(0, q[1], WALL), grey, n, 0.0)
	for s: float in [-1.0, 1.0]:
		_ws._box(Vector3(0.34, 0.25, 0.02), Vector3(s * 0.60, 1.47, WALL), grey, n, 0.0)
		_ws._box(Vector3(0.022, 0.29, 0.036), Vector3(s * 0.43, 1.47, WALL), _rubber, n, 0.006)
	for y: float in [1.34, 1.60]:
		_ws._box(Vector3(0.88, 0.022, 0.036), Vector3(0, y, WALL), _rubber, n, 0.006)
	# Its lamp, in the ceiling.
	var glow := _ws._glow(Color("ffe6bd"))
	glow.emission_energy_multiplier = 0.25
	_ws._box(Vector3(0.10, 0.022, 0.17), Vector3(0, ServiceVan.EAVE - 0.018, 0.15), glow, n, 0.008)


## What it is fitted with, as such vans are: a steel rack along the left wall, a bench with drawers against the
## bulkhead, reels and hooks along the right wall, and nothing on the floor. Each thing has a place that holds it.
func _build_goods(n: Node3D) -> void:
	_rack = _ws._mat(Color("2f6b80"), 0.5)
	_front = _ws._mat(Color("aeb3b1"), 0.5)
	_build_bench(n)
	_build_rack(n)
	_build_reels(n)


## A steel plate with rows of holes, seen along z: `shape` is x and y.
func _punched(shape: PackedVector2Array, z: float, n: Node3D) -> void:
	const HALF := 0.0125
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var quad := func(a: Vector3, b: Vector3, c: Vector3, normal: Vector3) -> void:
		var all := [a, b, c] if (b - a).cross(c - a).dot(normal) < 0.0 else [a, c, b]
		for v: Vector3 in all:
			verts.append(v)
			normals.append(normal)
	var order := Geometry2D.triangulate_polygon(shape)
	for s: float in [-1.0, 1.0]:
		for i in range(0, order.size(), 3):
			var t := [0, 1, 2].map(func(k: int) -> Vector3: return Vector3(shape[order[i + k]].x, shape[order[i + k]].y, z + s * HALF))
			quad.call(t[0], t[1], t[2], Vector3(0, 0, s))
	var middle := Vector2.ZERO
	for q in shape:
		middle += q / shape.size()
	for i in shape.size():
		var a := shape[i]
		var b := shape[(i + 1) % shape.size()]
		var out := (b - a).orthogonal().normalized()
		if out.dot(a - middle) < 0.0:
			out = -out
		var normal := Vector3(out.x, out.y, 0)
		quad.call(Vector3(a.x, a.y, z - HALF), Vector3(b.x, b.y, z - HALF), Vector3(b.x, b.y, z + HALF), normal)
		quad.call(Vector3(a.x, a.y, z - HALF), Vector3(b.x, b.y, z + HALF), Vector3(a.x, a.y, z + HALF), normal)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	_ws._mesh(arrays, _rack, Vector3.ZERO, n)
	var inner := Geometry2D.offset_polygon(shape, -0.022)[0]
	for i in range(-20, 21):
		for k in range(12, 36):
			var at := Vector2(i * 0.05, k * 0.05)
			if Geometry2D.is_point_in_polygon(at, inner):
				_ws._box(Vector3(0.013, 0.013, HALF * 2.0 + 0.001), Vector3(at.x, at.y, z), _dark, n, 0.0)


## A shelf with a raised edge all round and a rubber mat, `d` wide and deep. It holds what stands on it.
func _shelf(at: Vector3, d: Vector2, n: Node3D, edge := 0.055) -> void:
	_ws._box(Vector3(d.x, 0.010, d.y), at - Vector3(0, 0.005, 0), _rack, n, 0.0)
	_ws._box(Vector3(d.x - 0.01, 0.004, d.y - 0.01), at + Vector3(0, 0.002, 0), _rubber, n, 0.0)
	for s: float in [-1.0, 1.0]:
		_ws._box(Vector3(0.010, edge + 0.010, d.y), at + Vector3(s * (d.x * 0.5 - 0.005), edge * 0.5 - 0.005, 0), _rack, n, 0.002)
		_ws._box(Vector3(d.x, edge + 0.010, 0.010), at + Vector3(0, edge * 0.5 - 0.005, s * (d.y * 0.5 - 0.005)), _rack, n, 0.002)


## The front of a drawer, `d` wide and high, that faces the way of `turn`.
func _drawer(at: Vector3, d: Vector2, turn: float, n: Node3D) -> void:
	var front := _ws._on(n, at, turn)
	_ws._box(Vector3(d.x - 0.006, d.y - 0.006, 0.016), Vector3.ZERO, _front, front, 0.003)
	_ws._box(Vector3(0.110, 0.034, 0.003), Vector3(0, 0.004, 0.008), _dark, front, 0.0)
	_ws._box(Vector3(0.100, 0.012, 0.016), Vector3(0, 0.016, 0.014), _trim, front, 0.003)
	_ws._box(Vector3(0.060, 0.016, 0.001), Vector3(-d.x * 0.5 + 0.045, d.y * 0.5 - 0.020, 0.0085), _ws._mat(Color("d8d6c8"), 0.8), front, 0.0)


## A row of open plastic boxes for small parts, along z. Their low side is to the right.
func _bins(at: Vector3, count: int, c: Color, n: Node3D) -> void:
	const WIDE := 0.115
	const DEEP := 0.19
	var plastic := _ws._mat(c, 0.5)
	for i in count:
		var p := at + Vector3(0, 0, (i - (count - 1) * 0.5) * (WIDE + 0.004))
		_ws._box(Vector3(DEEP, 0.050, WIDE), p + Vector3(0, 0.025, 0), _ws._mat([Color("6d7072"), Color("7b6a45"), Color("45484b")][(i * 2 + count) % 3], 0.6), n, 0.004)
		for s: float in [-1.0, 1.0]:
			_ws._box(Vector3(DEEP, 0.095, 0.004), p + Vector3(0, 0.0475, s * (WIDE * 0.5 - 0.002)), plastic, n, 0.0)
		_ws._box(Vector3(0.004, 0.095, WIDE), p + Vector3(DEEP * 0.5, 0.0475, 0), plastic, n, 0.0)
		_ws._box(Vector3(0.005, 0.062, WIDE), p + Vector3(-DEEP * 0.5, 0.031, 0), plastic, n, 0.0)
		_ws._box(Vector3(0.001, 0.022, 0.060), p + Vector3(-DEEP * 0.5 - 0.003, 0.040, 0), _ws._mat(Color("d8d6c8"), 0.8), n, 0.0)


func _build_bench(n: Node3D) -> void:
	var middle := Vector3(0, 0, WALL - 0.175)
	var w := BENCH.x
	var d := BENCH.z
	for s: float in [-1.0, 1.0]:
		var side := _ws._on(n, middle + Vector3(s * (w * 0.5 + 0.0125), 0, 0), PI * 0.5)
		_punched(PackedVector2Array([Vector2(-d * 0.5, FLOOR), Vector2(d * 0.5, FLOOR), Vector2(d * 0.5, FLOOR + BENCH.y + 0.04), Vector2(-d * 0.5, FLOOR + BENCH.y + 0.04)]), 0.0, side)
		_ws._box(Vector3(0.012, BENCH.y, d), middle + Vector3(s * 0.165, FLOOR + BENCH.y * 0.5, 0), _rack, n, 0.0)
		for i in 3:
			_drawer(middle + Vector3(s * (w * 0.25 + 0.0825), FLOOR + 0.095 + i * 0.125, -d * 0.5), Vector2(w * 0.5 - 0.170, 0.122), PI, n)
	_ws._box(Vector3(w, BENCH.y - 0.02, 0.010), middle + Vector3(0, FLOOR + BENCH.y * 0.5, d * 0.5 - 0.01), _rack, n, 0.0)
	_ws._box(Vector3(w, 0.030, d), middle + Vector3(0, FLOOR + 0.015, 0), _rack, n, 0.0)
	_shelf(middle + Vector3(0, FLOOR + BENCH.y, 0), Vector2(w, d), n, 0.035)
	# The tool box, in the gap that is made for it, with a bar in front.
	var red := _ws._mat(Color("7c2620"), 0.45)
	_ws._box(Vector3(0.285, 0.20, 0.27), middle + Vector3(0, FLOOR + 0.13, 0.0), red, n, 0.010)
	_ws._box(Vector3(0.295, 0.030, 0.28), middle + Vector3(0, FLOOR + 0.235, 0.0), red, n, 0.008)
	_ws._rod(middle + Vector3(-0.07, FLOOR + 0.285, 0), middle + Vector3(0.07, FLOOR + 0.285, 0), 0.009, _dark, n)
	for s: float in [-1.0, 1.0]:
		_ws._rod(middle + Vector3(s * 0.07, FLOOR + 0.25, 0), middle + Vector3(s * 0.07, FLOOR + 0.285, 0), 0.006, _steel, n)
		_ws._box(Vector3(0.030, 0.045, 0.010), middle + Vector3(s * 0.09, FLOOR + 0.215, -0.142), _steel, n, 0.002)
	_ws._box(Vector3(0.33, 0.028, 0.008), middle + Vector3(0, FLOOR + 0.105, -d * 0.5), _steel, n, 0.002)
	# Between the same hooks and springs as in the cabinet: the tray with the fuses.
	var place := tray_at()
	for s: float in [-1.0, 1.0]:
		_ws._box(Vector3(0.003, 0.034, 0.050), place * Vector3(s * 0.2305, 0, 0.015), _steel, n, 0.0)
		for x: float in [-0.11, 0.11]:
			_ws._box(Vector3(0.030, 0.030, 0.003), place * Vector3(x, s * 0.0655, 0.013), _steel, n, 0.0)
	# A torch, in two clips.
	var torch := middle + Vector3(0.45, FLOOR + BENCH.y + 0.034, 0)
	var yellow := _ws._mat(Color("a8841c"), 0.5)
	_ws._barrel(torch + Vector3(0, 0, -0.085), torch + Vector3(0, 0, 0.055), 0.019, yellow, n, 14)
	_ws._barrel(torch + Vector3(0, 0, 0.055), torch + Vector3(0, 0, 0.100), 0.028, _dark, n, 14)
	for z: float in [-0.055, 0.030]:
		_ws._box(Vector3(0.046, 0.026, 0.012), torch + Vector3(0, -0.017, z), _dark, n, 0.002)


func _build_rack(n: Node3D) -> void:
	const NEAR := 0.375  # its front is this far from the middle of the van, at the bottom,
	const TOP := 0.455   # and at the top,
	const BACK := 0.700
	const ENDS: Array[float] = [-2.02, -1.29, -0.56]
	var front := func(y: float) -> float: return remap(clampf(y, 1.10, 1.66), 1.10, 1.66, NEAR, TOP)
	for z in ENDS:
		_punched(PackedVector2Array([Vector2(NEAR, FLOOR), Vector2(BACK, FLOOR), Vector2(BACK, 1.66), Vector2(TOP, 1.66), Vector2(NEAR, 1.10)]), z, n)
	# The shelves go from plate to plate.
	var shelf := func(bay: int, y: float) -> Vector3:
		var near: float = front.call(y + 0.05)
		_shelf(Vector3((near + BACK) * 0.5, y, (ENDS[bay] + ENDS[bay + 1]) * 0.5), Vector2(BACK - near, 0.73 - 0.027), n)
		return Vector3(near, y, (ENDS[bay] + ENDS[bay + 1]) * 0.5)
	for bay in 2:
		var top: Vector3 = shelf.call(bay, 1.505)
		_bins(top + Vector3(0.115, 0.005, 0), 5, [Color("8c2f22"), Color("2b4f86")][bay], n)
		var low: Vector3 = shelf.call(bay, 0.930)
		if bay == 1:
			# Four drawers, and under them grey boxes that fill the shelf.
			for i in 2:
				for k in 2:
					_drawer(Vector3(front.call(1.215 + i * 0.13) + 0.002, 1.215 + i * 0.13, low.z + (k - 0.5) * 0.35), Vector2(0.35, 0.128), -PI * 0.5, n)
			_ws._box(Vector3(BACK - 0.44, 0.27, 0.70), Vector3((BACK + 0.44) * 0.5, 1.28, low.z), _rack, n, 0.0)
			_bins(low + Vector3(0.115, 0.005, 0), 5, Color("5d6467"), n)
			_bins(low + Vector3(0.115, 0.105, 0), 5, Color("5d6467"), n)
			continue
		# Cases for small parts, in a frame, and beside them boxes with spare units.
		var case := _ws._mat(Color("26313f"), 0.5)
		for i in 4:
			var at := low + Vector3(0.150, 0.046 + i * 0.076, 0.155)
			_ws._box(Vector3(0.27, 0.066, 0.355), at, case, n, 0.008)
			_ws._box(Vector3(0.014, 0.018, 0.120), at + Vector3(-0.142, 0, 0), _front, n, 0.004)
			for s: float in [-1.0, 1.0]:
				_ws._box(Vector3(0.008, 0.036, 0.040), at + Vector3(-0.138, 0.004, s * 0.115), _front, n, 0.002)
		var card := _ws._mat(Color("8a6d49"), 0.95)
		for q: Array in [[-0.115, 0.14, 0.17, 0.005], [-0.265, 0.13, 0.24, 0.005], [-0.115, 0.14, 0.12, 0.177]]:
			_ws._box(Vector3(0.24, q[2] - 0.004, q[1]), low + Vector3(0.140, q[3] + q[2] * 0.5, q[0]), card, n, 0.003)
			_ws._box(Vector3(0.001, 0.045, 0.080), low + Vector3(0.019, q[3] + q[2] * 0.55, q[0]), _ws._mat(Color("d8d6c8"), 0.8), n, 0.0)
		shelf.call(bay, 1.262)
		_bins(Vector3(front.call(1.31) + 0.115, 1.267, low.z), 5, Color("a5811f"), n)
	# On the end that you see from the doors: the fire extinguisher in its holder.
	var bottle := Vector3(0.545, 0.80, ENDS[2] + 0.085)
	var red := _ws._mat(Color("7c2620"), 0.45)
	_ws._mesh(Shapes.turned([[0.0, 0.0], [0.052, 0.004], [0.055, 0.02], [0.055, 0.28], [0.035, 0.32], [0.016, 0.33], [0.016, 0.36], [0.0, 0.36]], 20), red, bottle, n)
	_ws._box(Vector3(0.060, 0.30, 0.022), bottle + Vector3(0, 0.16, -0.062), _dark, n, 0.003)
	_ws._box(Vector3(0.090, 0.008, 0.120), bottle + Vector3(0, -0.005, -0.012), _dark, n, 0.002)
	for y: float in [0.07, 0.23]:
		_ws._mesh(Shapes.turned([[0.055, 0.0], [0.0575, 0.001], [0.0575, 0.017], [0.055, 0.018]], 20), _steel, bottle + Vector3(0, y, 0), n)
	_ws._box(Vector3(0.025, 0.035, 0.11), bottle + Vector3(0, 0.375, 0.02), _dark, n, 0.005)


func _build_reels(n: Node3D) -> void:
	# Cable, on reels that turn on a bar over the wheel.
	var bar := Vector3(-0.545, 1.10, 0)
	for z: float in [-1.90, -0.72]:
		_punched(PackedVector2Array([Vector2(-0.715, 0.93), Vector2(-0.715, 1.27), Vector2(-0.66, 1.27), Vector2(-0.505, 1.13), Vector2(-0.505, 1.05), Vector2(-0.63, 0.93)]), z, n)
	_ws._rod(bar + Vector3(0, 0, -1.93), bar + Vector3(0, 0, -0.69), 0.011, _steel, n)
	for q: Array in [[-1.70, 0.20, Color("1b1c1e")], [-1.42, 0.20, Color("7d8183")], [-1.16, 0.16, Color("8a5a1e")], [-0.93, 0.16, Color("2f5238")]]:
		var wide: float = q[1]
		var turns := []
		var rows := int(wide / 0.016)
		for i in rows:
			turns.append([0.112, -wide * 0.5 + (i + 0.1) * wide / rows])
			turns.append([0.119, -wide * 0.5 + (i + 0.5) * wide / rows])
		_ws._mesh(Shapes.turned(turns, 24), _ws._mat(q[2], 0.7), bar + Vector3(0, 0, q[0]), n).rotation.x = PI * 0.5
		for s: float in [-1.0, 1.0]:
			_ws._barrel(bar + Vector3(0, 0, q[0] + s * wide * 0.5 - 0.004), bar + Vector3(0, 0, q[0] + s * wide * 0.5 + 0.004), 0.150, _ws._mat(Color("7d6244"), 0.9), n, 24)
			_ws._barrel(bar + Vector3(0, 0, q[0] + s * (wide * 0.5 + 0.005) - 0.002), bar + Vector3(0, 0, q[0] + s * (wide * 0.5 + 0.005) + 0.002), 0.030, _steel, n, 12)
	# Over them a rail with hooks, and what hangs there: rope and leads, each in a coil.
	_ws._box(Vector3(0.012, 0.060, 1.34), Vector3(-0.692, 1.690, -1.27), _rack, n, 0.002)
	for q: Array in [[-1.78, Color("a8752f"), 0.011], [-1.45, Color("8c3a1c"), 0.007], [-1.12, Color("1b1c1e"), 0.008], [-0.80, Color("a5811f"), 0.007]]:
		var thick: float = q[2]
		var peg := Vector3(-0.690, 1.690, q[0])
		_ws._mesh(Shapes.tube([peg, peg + Vector3(0.075, -0.006, 0), peg + Vector3(0.088, 0.022, 0)], 0.005, 3, 6), _steel, Vector3.ZERO, n)
		var coil := PackedVector3Array()
		for i in 6 * 20 + 1:
			var a := i * TAU / 20.0
			var far := 1.0 + 0.05 * sin(i * 0.117)
			coil.append(peg + Vector3(0.018 + 0.046 * (0.5 + 0.5 * sin(i * 0.093)), -0.150 + cos(a) * 0.142 + (far - 1.0) * 0.25 * (1.0 - cos(a)), sin(a) * 0.098 * far))
		_ws._mesh(Shapes.tube(Array(coil), thick, 1, 5), _ws._mat(q[1], 0.8), Vector3.ZERO, n)


func _build_cab(n: Node3D) -> void:
	var cloth := _ws._mat(Color("55585a"), 0.95)
	_ws._box(Vector3(1.56, 0.02, 1.30), Vector3(0, 0.60, 1.45), _rubber, n, 0.0)
	for right: float in [-1.0, 1.0]:
		var on := func(s: float, y: float) -> Vector3: return ServiceVan.side(s, y, right)
		var hole := ServiceVan.CAB_HOLE
		_van.panel(on, ServiceVan.stops(WALL, ServiceVan.FAR, 0.3, [hole.position.x, hole.end.x]), ServiceVan.stops(0.60, ServiceVan.EAVE, 0.15, [hole.position.y, hole.end.y]), [hole], -ServiceVan.THICK, _ws._mat(Color.WHITE, 0.8), Color("3b3f42"), n)
	_ws._box(Vector3(1.42, 0.01, 0.72), Vector3(0, ServiceVan.EAVE + 0.02, 1.20), _ws._mat(Color("6d706c"), 0.9), n, 0.0)
	# Three seats. The driver's is on the left, and the other two are joined.
	for q: Array in [[0.50, 0.50], [-0.02, 0.38], [-0.50, 0.50]]:
		_ws._box(Vector3(q[1], 0.16, 0.50), Vector3(q[0], 0.90, 1.18), cloth, n, 0.05).rotation.x = -0.08
		_ws._box(Vector3(q[1], 0.60, 0.13), Vector3(q[0], 1.24, 0.94), cloth, n, 0.05).rotation.x = -0.10
		_ws._box(Vector3(q[1] - 0.04, 0.56, 0.02), Vector3(q[0], 1.24, 0.872), _dark, n, 0.008).rotation.x = -0.10
		_ws._box(Vector3(0.26, 0.16, 0.09), Vector3(q[0], 1.62, 0.905), _dark, n, 0.04)
		for s: float in [-0.06, 0.06]:
			_ws._rod(Vector3(q[0] + s, 1.50, 0.91), Vector3(q[0] + s, 1.58, 0.905), 0.006, _steel, n)
	_ws._box(Vector3(1.50, 0.24, 0.56), Vector3(0, 0.71, 1.14), _dark, n, 0.02)
	# The dashboard: a long shelf under the windscreen, and the instruments in front of the driver.
	_ws._mesh(Hatchback.skin([
		PackedVector3Array([Vector3(-0.77, 0.86, 1.98), Vector3(0, 0.86, 1.98), Vector3(0.77, 0.86, 1.98)]),
		PackedVector3Array([Vector3(-0.77, 1.02, 1.78), Vector3(0, 1.02, 1.78), Vector3(0.77, 1.02, 1.78)]),
		PackedVector3Array([Vector3(-0.77, 1.19, 1.74), Vector3(0, 1.19, 1.74), Vector3(0.77, 1.19, 1.74)]),
		PackedVector3Array([Vector3(-0.75, 1.235, 1.80), Vector3(0, 1.235, 1.80), Vector3(0.75, 1.235, 1.80)]),
		PackedVector3Array([Vector3(-0.72, 1.250, 2.03), Vector3(0, 1.250, 2.07), Vector3(0.72, 1.250, 2.03)])], Vector3(0, 0.9, 2.4), 0.8), _trim, Vector3.ZERO, n)
	_ws._box(Vector3(0.92, 0.10, 0.17), Vector3(0.27, 1.27, 1.80), _trim, n, 0.03)
	_ws._box(Vector3(0.40, 0.11, 0.01), Vector3(0.46, 1.22, 1.728), _rubber, n, 0.003)
	for x: float in [0.55, 0.37]:
		var dial := _ws._cylinder(0.046, 0.004, Vector3(x, 1.22, 1.722), _ws._mat(Color("26282a"), 0.4), n, -1.0, 24)
		dial.rotation.x = PI * 0.5
	for i in 3:
		_ws._box(Vector3(0.24, 0.050, 0.012), Vector3(0.06, 1.24 - i * 0.075, 1.733), _dark, n, 0.004)
	# The wheel, on its column.
	var wheel := _ws._on(n, Vector3(0.46, 1.17, 1.50))
	wheel.rotation.x = 0.95
	var rim := PackedVector3Array()
	for i in 37:
		rim.append(Vector3(cos(i * TAU / 36.0), 0, sin(i * TAU / 36.0)) * 0.20)
	_ws._mesh(Shapes.tube(Array(rim), 0.014, 1, 8), _dark, Vector3.ZERO, wheel)
	_ws._box(Vector3(0.20, 0.045, 0.12), Vector3(0, -0.02, 0.02), _trim, wheel, 0.02)
	for s: float in [-1.0, 1.0]:
		_ws._rod(Vector3(s * 0.07, -0.015, -0.01), Vector3(s * 0.19, 0, -0.05), 0.012, _trim, wheel)
	_ws._rod(Vector3(0.46, 1.14, 1.52), Vector3(0.46, 0.90, 1.88), 0.035, _dark, n)
	# The gear lever.
	_ws._rod(Vector3(0.16, 0.62, 1.55), Vector3(0.16, 0.98, 1.50), 0.008, _steel, n)
	_ws._ball(0.024, Vector3(0.16, 0.99, 1.50), _dark, n, 12)
	_ws._rod(Vector3(0, 1.70, 1.66), Vector3(0, 1.66, 1.60), 0.006, _dark, n)
	_ws._box(Vector3(0.22, 0.060, 0.02), Vector3(0, 1.655, 1.585), _dark, n, 0.008)
