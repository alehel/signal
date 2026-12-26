class_name EstateCar
extends RefCounted
## Somebody's estate car, from the early eighties: long, square, and red under the dirt. Its nose is at +Z.
##
## Everything is in metres. The gaps between the doors and the rubber around the windows are strips of
## the body in another colour, since what lies on top of something flickers from far away.

const PAINT := Color("7f3a33")
const MUD := Color("4c443b")
const BLACK := Color("1c1e1f")
const PLASTIC := Color("3a3d3e")
const GLASS := Color("26323a")
const HUBS := [-1.19, 1.45]     ## The axles: their z,
const HUB := 0.325              ## and how high they are.
const ARCH := 0.385             ## The radius of the hole around a wheel.
const GAPS := [-0.946, -0.126, 0.784]  ## At the edges of the doors.

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var skin := _ws._mat(Color.WHITE, 0.35)
	_build_body(n, skin)
	_build_windows(n, skin)
	_build_wheels(n)
	var paint := _ws._mat(PAINT, 0.35)
	var black := _ws._mat(BLACK)
	var grey := _ws._mat(Color("8b9296"), 0.35)
	var lens := _ws._mat(Color("a3aeb1"), 0.35)
	var amber := _ws._mat(Color("a8641f"), 0.35)
	var red := _ws._mat(Color("7a1f1a"), 0.35)
	var plate := _ws._mat(Color("c9c8bb"))
	for b: Array in [[Vector3(1.24, 0.50, 4.2), Vector3(0, 0.45, 0), black],  # what you see behind the wheels
			[Vector3(1.58, 0.545, 0.05), Vector3(0, 0.515, 2.165), paint], [Vector3(1.58, 0.68, 0.05), Vector3(0, 0.59, -2.295), paint],
			[Vector3(1.10, 0.05, 0.03), Vector3(0, 1.415, -2.195), paint],
			[Vector3(1.50, 0.17, 0.012), Vector3(0, 0.665, 2.193), black], [Vector3(0.50, 0.11, 0.01), Vector3(0, 0.46, 2.336), plate],
			[Vector3(0.50, 0.11, 0.01), Vector3(0, 0.76, -2.326), plate], [Vector3(1.60, 0.015, 0.02), Vector3(0, 0.545, 2.31), grey]]:
		_ws._box(b[0], b[1], b[2], n, 0.0)
	for i in 9:  # the grille
		_ws._box(Vector3(0.008, 0.13, 0.012), Vector3((i - 4) * 0.05, 0.665, 2.202), grey, n, 0.0)
	_ws._box(Vector3(1.66, 0.13, 0.16), Vector3(0, 0.47, 2.25), black, n, 0.025)
	_ws._box(Vector3(1.68, 0.14, 0.16), Vector3(0, 0.47, -2.36), black, n, 0.025)
	for x: float in [-1.0, 1.0]:
		_ws._box(Vector3(0.33, 0.14, 0.02), Vector3(x * 0.42, 0.665, 2.20), lens, n, 0.006)
		_ws._box(Vector3(0.13, 0.14, 0.02), Vector3(x * 0.665, 0.665, 2.20), amber, n, 0.006)
		_ws._box(Vector3(0.14, 0.17, 0.03), Vector3(x * 0.72, 0.635, -2.325), red, n, 0.006)
		_ws._box(Vector3(0.14, 0.05, 0.03), Vector3(x * 0.72, 0.75, -2.325), lens, n, 0.0)
		_ws._box(Vector3(0.14, 0.09, 0.03), Vector3(x * 0.72, 0.825, -2.325), amber, n, 0.0)
		# The mirrors, the handles, mud flaps, the rack on the roof, and the wipers.
		_ws._box(Vector3(0.09, 0.11, 0.07), Vector3(x * 0.90, 1.00, 0.62), black, n, 0.018)
		_ws._rod(Vector3(x * 0.80, 0.95, 0.62), Vector3(x * 0.88, 0.98, 0.62), 0.014, black, n)
		for z: float in [0.0, -0.82]:
			_ws._box(Vector3(0.012, 0.035, 0.13), Vector3(x * 0.846, 0.85, z), black, n, 0.0)
		for z: float in HUBS:
			_ws._box(Vector3(0.20, 0.24, 0.012), Vector3(x * 0.74, 0.25, z - 0.37), black, n, 0.0)
		_ws._rod(Vector3(x * 0.54, 1.485, -0.25), Vector3(x * 0.54, 1.485, -2.0), 0.012, grey, n)
		for z: float in [-0.25, -1.1, -2.0]:
			_ws._rod(Vector3(x * 0.54, 1.40, z), Vector3(x * 0.54, 1.485, z), 0.012, grey, n)
		_ws._rod(Vector3(x * 0.36 - 0.25, 0.975, 0.89), Vector3(x * 0.36 + 0.12, 1.00, 0.875), 0.007, black, n)


## How far down the side of the car goes: over a wheel it ends higher.
static func _low(z: float) -> float:
	for hub: float in HUBS:
		if absf(z - hub) <= ARCH:
			return HUB + sqrt(ARCH * ARCH - (z - hub) * (z - hub))
	return 0.20


## The outline of the body across the car: from one sill over the top to the other.
static func _section(z: float) -> PackedVector3Array:
	var top := lerpf(0.93, 0.79, clampf((z - 0.87) / 1.32, 0.0, 1.0))
	var w := 0.855 - 0.05 * smoothstep(1.6, 2.19, z) - 0.04 * smoothstep(-1.9, -2.31, z)
	var trim := minf(0.765, top - 0.06)
	var low := _low(z)
	var half := [Vector2(w - 0.05, 0.20), Vector2(w - 0.02, 0.30), Vector2(w - 0.004, 0.40), Vector2(w, trim), Vector2(w, trim + 0.025),
		Vector2(w - 0.022, top - 0.012), Vector2(w - 0.05, top), Vector2(w - 0.14, top + 0.012), Vector2(0, top + 0.022)]
	if low > 0.30:
		for k in 5:
			if low > half[k].y - 0.002:
				half[k] = Vector2(w + 0.012, low + k * 0.002)  # the lip of the arch
	var out := PackedVector3Array()
	for i in 17:
		var p: Vector2 = half[mini(i, 16 - i)]
		out.append(Vector3(p.x * (-1.0 if i < 8 else 1.0), p.y, z))
	return out


func _build_body(n: Node3D, skin: Material) -> void:
	var at := [-2.31, -2.25, -1.9, -0.3, 0.3, 1.02, 1.9, 2.05, 2.13, 2.19]
	for hub: float in HUBS:
		at.append_array([hub - ARCH - 0.002, hub + ARCH + 0.002])
		for i in 11:
			at.append(hub + cos(PI * i / 10.0) * ARCH * 0.9999)
	for z: float in GAPS:
		at.append_array([z, z + 0.012])
	at.sort()
	var rows: Array[PackedVector3Array] = []
	for z: float in at:
		rows.append(_section(z))
	_ws._mesh(Shapes.tinted(Shapes.grid(rows), 16, func(j: int, i: int, p: Vector3) -> Color:
		var k := mini(i, 15 - i)
		if at[j] in GAPS and k in [1, 2, 4, 5] or k == 0 or k == 3:
			return BLACK
		return PLASTIC if k == 1 else PAINT.lerp(MUD, 0.55 * smoothstep(0.72, 0.38, p.y))), skin, Vector3.ZERO, n)


func _build_windows(n: Node3D, skin: Material) -> void:
	var side := [Vector2(0.80, 0.92), Vector2(0.79, 0.945), Vector2(0.785, 0.96), Vector2(0.665, 1.325), Vector2(0.66, 1.34),
		Vector2(0.635, 1.385), Vector2(0.50, 1.425), Vector2(0.0, 1.45)]
	# Where the posts are, [z below, z at the roof], from the windscreen back, and what is between each and
	# the next: paint, rubber, a black post, or glass.
	var posts := [[0.87, 0.37], [0.80, 0.30], [0.785, 0.285], [-0.085, -0.085], [-0.10, -0.10], [-0.18, -0.18], [-0.195, -0.195], [-0.82, -0.82],
		[-0.835, -0.835], [-0.935, -0.935], [-0.95, -0.95], [-2.11, -2.05], [-2.125, -2.065], [-2.28, -2.19]]
	const KINDS := "PRGRBRGRPRGRP"
	var tones := {"P": PAINT, "R": BLACK, "B": BLACK, "G": GLASS}
	var rows: Array[PackedVector3Array] = []
	for s: Array in posts:
		var row := PackedVector3Array()
		for i in 15:
			var p: Vector2 = side[mini(i, 14 - i)]
			row.append(Vector3(p.x * (-1.0 if i < 7 else 1.0), p.y, lerpf(s[0], s[1], clampf((p.y - 0.93) / 0.455, 0.0, 1.0))))
		rows.append(row)
	rows.reverse()
	_ws._mesh(Shapes.tinted(Shapes.grid(rows), 14, func(j: int, i: int, _p: Vector3) -> Color:
		var kind := KINDS[KINDS.length() - 1 - j]
		var k := mini(i, 13 - i)
		if k == 0 or k > 3 or kind == "P":
			return PAINT
		return tones[kind] if k == 2 else BLACK), skin, Vector3.ZERO, n)
	_pane(0.935, 0.875, 0.375, [0.0, 0.025, 0.25, 0.5, 0.75, 0.975, 1.0], [0.0, 0.04, 0.96, 1.0], [BLACK, GLASS, GLASS], n, skin)
	_pane(0.93, -2.29, -2.195, [0.0, 0.09, 0.105, 0.895, 0.91, 1.0], [0.0, 0.05, 0.08, 0.88, 0.91, 1.0], [PAINT, BLACK, GLASS], n, skin)


## The windscreen, or the window at the back: from `low` up to the roof, and across at these parts of
## its width and height. `tones` go from its edge inwards.
func _pane(low: float, z_low: float, z_top: float, us: Array, vs: Array, tones: Array, n: Node3D, skin: Material) -> void:
	var rows: Array[PackedVector3Array] = []
	for v: float in vs:
		var row := PackedVector3Array()
		for u: float in us:
			var x := u * 2.0 - 1.0
			row.append(Vector3(x * lerpf(0.785, 0.64, v), lerpf(low, 1.385, v) + 0.06 * v * (1.0 - pow(x, 4.0)), lerpf(z_low, z_top, v)))
		rows.append(row)
	var is_front := z_low > 0.0
	if is_front:
		rows.reverse()  # so that it faces out
	_ws._mesh(Shapes.tinted(Shapes.grid(rows), us.size() - 1, func(j: int, i: int, _p: Vector3) -> Color:
		return tones[mini(mini(i, us.size() - 2 - i), mini(j, vs.size() - 2 - j))]), skin, Vector3.ZERO, n)


func _build_wheels(n: Node3D) -> void:
	var rubber := _ws._mat(Color("17191a"))
	var steel := _ws._mat(Color("7d8589"), 0.35)
	for x: float in [-1.0, 1.0]:
		for z: float in HUBS:
			var w := _ws._on(n, Vector3(x * 0.70, HUB - 0.012, z))  # sunk a little into the gravel
			w.rotation.z = -x * PI * 0.5
			_ws._mesh(Shapes.turned([[0.20, -0.0925], [0.29, -0.0925], [0.325, -0.07], [0.325, 0.07], [0.29, 0.0925], [0.205, 0.0925], [0.19, 0.06]], 24), rubber, Vector3.ZERO, w)
			_ws._mesh(Shapes.turned([[0.19, 0.06], [0.175, 0.055], [0.15, 0.03], [0.085, 0.045], [0.07, 0.07], [0.0, 0.075]], 24), steel, Vector3.ZERO, w)
			for i in 8:
				var a := i * TAU / 8.0
				_ws._box(Vector3(0.018, 0.006, 0.034), Vector3(cos(a) * 0.125, 0.038, sin(a) * 0.125), rubber, w, 0.0).rotation.y = -a
