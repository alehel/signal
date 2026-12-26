class_name Hatchback
extends RefCounted
## The car outside the garage: a small Japanese one with three doors, from 1986. What the real one is like is in
## reference/props/hatchback/README.md. The inside is in hatchback_cabin.gd.
##
## Its nose is at +Z, and the origin is on the ground in the middle of its length. The parts are placed as
## you see them from the driver's seat: x to the right, y up, and z backwards from the tip of the front bumper.

const LONG := 3.990
const AXLES: Array[float] = [0.800, 3.200]
const TRACKS: Array[float] = [1.390, 1.415]
const WHEEL := 0.284   ## The radius of a tyre with the car on it,
const ARCH := 0.335    ## and of the arch over it.
const SILL := 0.225
const RED := Color("a3231c")
const BLACK := Color("26272a")
const RUBBER := Color("141516")
const CHROME := Color("a9adac")
const AMBER := Color("b0601c")
const NAME := "sorano"

## The lettering is on one sheet, in pixels.
const SHEET := Vector2i(1060, 900)
const PLATE := Rect2(0, 0, 1040, 220)
const CLUSTER := Rect2(0, 224, 762, 300)
const LAMP := Rect2(770, 224, 286, 146)
const LOGO := Rect2(770, 374, 286, 62)
const HEATER := Rect2(0, 528, 530, 138)
const CLOCK := Rect2(534, 528, 275, 105)
const LEFT_STALK := Rect2(0, 670, 260, 60)
const RIGHT_STALK := Rect2(264, 670, 260, 60)
const LEFT_PANEL := Rect2(534, 640, 130, 240)
const RIGHT_PANEL := Rect2(668, 640, 130, 240)
const GEARS := Rect2(802, 640, 80, 80)

## How far out the body is, by how far back,
const WIDE := [[0.160, 0.745], [0.30, 0.782], [0.55, 0.808], [0.80, 0.817], [1.10, 0.812], [1.60, 0.812], [2.50, 0.814], [3.20, 0.818], [3.50, 0.806], [3.70, 0.784], [3.86, 0.752]]
## how much less by how far below its upper edge, and by how far up.
const SHOULDER := [[0.0, 0.062], [0.015, 0.044], [0.04, 0.030], [0.085, 0.019], [0.11, 0.013], [0.20, 0.004], [0.35, 0.0], [1.0, 0.0]]
const TUCK := [[0.20, 0.060], [0.30, 0.030], [0.42, 0.008], [0.55, 0.0], [1.0, 0.0]]
## The height of that edge, and of the middle of the bonnet and the roof.
const EDGE := [[0.160, 0.706], [0.30, 0.738], [0.60, 0.795], [1.16, 0.893], [1.35, 0.905], [2.60, 0.905], [3.50, 0.910], [3.86, 0.912]]
const BONNET := [[0.09, 0.728], [0.13, 0.752], [0.25, 0.785], [0.60, 0.862], [1.00, 0.932], [1.25, 0.968]]
const ROOF := [[1.80, 1.345], [1.95, 1.371], [2.10, 1.384], [2.60, 1.390], [3.00, 1.383], [3.17, 1.374]]
## How far back the bumpers are, by how far from the middle.
const NOSE := [[0.0, 0.0], [0.30, 0.012], [0.60, 0.050], [0.72, 0.082], [0.79, 0.150], [0.815, 0.27], [0.822, 0.47]]
const TAIL := [[0.0, 3.990], [0.30, 3.983], [0.60, 3.958], [0.72, 3.930], [0.79, 3.865], [0.815, 3.74], [0.822, 3.55]]

var _ws: Workshop
var _paint: Material
var _black: Material
var _rubber: Material
var _chrome: Material
var _amber: Material
var _sheet: StandardMaterial3D
var _pane: StandardMaterial3D


func _init(workshop: Workshop) -> void:
	_ws = workshop


## `is_shaded` puts a soft shadow on a flat floor under it. Outdoors the ground has its own; see wilds.gd.
func build(root: Node3D, is_shaded := true) -> void:
	_paint = _ws._mat(RED, 0.3)
	_black = _ws._mat(BLACK, 0.6)
	_rubber = _ws._mat(RUBBER, 0.9)
	_chrome = _ws._mat(CHROME, 0.2)
	_amber = _ws._mat(AMBER, 0.3)
	_sheet = _ws._drawn(SHEET, _draw_sheet.bind(_ws))
	_sheet.roughness = 0.4
	var n := _ws._on(root, Vector3(0, 0, LONG * 0.5), PI)
	for s: float in [-1.0, 1.0]:
		_build_side(s, n)
		_build_window(s, n)
		for i in 2:
			_build_wheel(Vector3(s * TRACKS[i] * 0.5, WHEEL, AXLES[i]), s, n)
	_build_top(n)
	_build_tailgate(n)
	_build_front(n)
	_build_back(n)
	_build_glass(n)
	_build_underside(n)
	HatchbackCabin.new(_ws, _sheet).build(n)
	if is_shaded:
		_ws._quad(Vector2(2.15, 4.5), Vector3(0, 0.0075, LONG * 0.5), _ws._blob, n).rotation.x = -PI * 0.5


# --- the shape of the body ---

## Looks up a value in a list of [where, value], with a smooth curve through them.
static func at(list: Array, x: float) -> float:
	var last := list.size() - 1
	if x <= list[0][0]:
		return list[0][1]
	for i in last:
		if x <= list[i + 1][0]:
			var a: Array = list[maxi(i - 1, 0)]
			var b: Array = list[i]
			var c: Array = list[i + 1]
			var d: Array = list[mini(i + 2, last)]
			var wide: float = c[0] - b[0]
			var k: float = (x - b[0]) / wide
			var slope: float = (c[1] - b[1]) / wide
			# No steeper than the steps on either side, so that it never swings past them.
			var into := _bend((b[1] - a[1]) / maxf(b[0] - a[0], 0.0001), slope) if i > 0 else slope
			var out := _bend(slope, (d[1] - c[1]) / maxf(d[0] - c[0], 0.0001)) if i < last - 1 else slope
			var k2 := k * k
			var k3 := k2 * k
			return b[1] * (2.0 * k3 - 3.0 * k2 + 1.0) + c[1] * (3.0 * k2 - 2.0 * k3) + wide * (into * (k3 - 2.0 * k2 + k) + out * (k3 - k2))
	return list[last][1]


static func _bend(a: float, b: float) -> float:
	return 0.0 if a * b <= 0.0 else 2.0 * a * b / (a + b)


## How far out the side is at a height.
static func side_x(y: float, z: float) -> float:
	return at(WIDE, z) - at(SHOULDER, maxf(at(EDGE, z) - y, 0.0)) - at(TUCK, y)


## The same beside the windows, where it leans in.
static func window_x(y: float) -> float:
	var k := (y - 0.905) / 0.42
	return lerpf(0.748, 0.560, k) + 0.012 * sin(clampf(k, 0.0, 1.0) * PI)


## A surface through rows of points, shaded like Shapes.grid(), which faces away from `inside`.
static func skin(rows: Array[PackedVector3Array], inside: Vector3, crisp := 0.85) -> Array:
	# The grid is meant to face up, so it is tilted while that is worked out.
	var tilt := Basis(Vector3(1, 2, 3).normalized(), 1.0)
	var tilted: Array[PackedVector3Array] = []
	for row in rows:
		var r := PackedVector3Array()
		for p in row:
			r.append(tilt * p)
		tilted.append(r)
	var out := Shapes.grid(tilted, crisp)
	var verts: PackedVector3Array = out[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = out[Mesh.ARRAY_NORMAL]
	var away := 0.0
	for i in verts.size():
		verts[i] = tilt.inverse() * verts[i]
		normals[i] = tilt.inverse() * normals[i]
		away += normals[i].dot((verts[i] - inside).normalized())
	if away < 0.0:
		for i in normals.size():
			normals[i] = -normals[i]
		if out[Mesh.ARRAY_INDEX] != null:
			var order: PackedInt32Array = out[Mesh.ARRAY_INDEX]
			order.reverse()
			out[Mesh.ARRAY_INDEX] = order
		else:
			verts.reverse()
			normals.reverse()
	out[Mesh.ARRAY_VERTEX] = verts
	out[Mesh.ARRAY_NORMAL] = normals
	return out


## The same between two or more loops with as many points each.
static func band(loops: Array, inside: Vector3, crisp := 0.85) -> Array:
	var rows: Array[PackedVector3Array] = []
	for loop: PackedVector3Array in loops:
		var row := loop.duplicate()
		row.append(loop[0])
		rows.append(row)
	return skin(rows, inside, crisp)


## Points along straight lines between corners.
static func line(corners: Array, steps: int, closed := false) -> PackedVector3Array:
	var out := PackedVector3Array()
	for i in corners.size() - (0 if closed else 1):
		for k in steps:
			out.append((corners[i] as Vector3).lerp(corners[(i + 1) % corners.size()], float(k) / steps))
	if not closed:
		out.append(corners[-1])
	return out


## A gap between two panels, or a thin moulding: it is half sunk.
func _seam(points: PackedVector3Array, n: Node3D, r := 0.0028, m: Material = null) -> void:
	_ws._mesh(Shapes.tube(Array(points), r, 1, 5), m if m else _rubber, Vector3.ZERO, n)


## Something of an even section that goes round the nose or the tail. `profile` is [how far out, height].
func _wrap(plan: Array, profile: Array, from: float, to: float, m: Material, n: Node3D, steps := 56) -> void:
	var rows: Array[PackedVector3Array] = []
	for q: Array in profile:
		rows.append(PackedVector3Array())
	for i in steps + 1:
		var k := lerpf(from, to, float(i) / steps)
		var p := _round_plan(plan, k)
		var dir := (_round_plan(plan, k + 0.004) - _round_plan(plan, k - 0.004)).normalized()
		var out := Vector2(dir.y, -dir.x)
		if out.dot(p - Vector2(0, 2.0)) < 0.0:
			out = -out
		for j in profile.size():
			var q := p + out * float(profile[j][0])
			rows[j].append(Vector3(q.x, profile[j][1], q.y))
	_ws._mesh(skin(rows, Vector3(0, 0.45, 2.0), 0.8), m, Vector3.ZERO, n)


## A place on the plan of a bumper: 0 is the middle of the car, and -1 and 1 are its ends.
static func _round_plan(plan: Array, k: float) -> Vector2:
	# Evenly along the list of points, which are close together at the corners.
	var i := clampf(absf(k), 0.0, 1.0) * (plan.size() - 1)
	var a := mini(int(i), plan.size() - 2)
	var pts: Array[Vector2] = []
	for j in [maxi(a - 1, 0), a, a + 1, mini(a + 2, plan.size() - 1)]:
		pts.append(Vector2(plan[j][0], plan[j][1]))
	if a == 0:
		pts[0] = Vector2(-plan[1][0], plan[1][1])
	var p := pts[1].cubic_interpolate(pts[2], pts[0], pts[3], i - a)
	return Vector2(p.x * (1.0 if k >= 0.0 else -1.0), p.y)


# --- the outside ---

func _build_side(s: float, n: Node3D) -> void:
	var inside := Vector3(0, 0.6, 2.0)
	var stops: Array[float] = []
	for i in 47:
		stops.append(lerpf(0.160, 3.860, i / 46.0))
	for axle in AXLES:
		stops = stops.filter(func(z: float) -> bool: return absf(z - axle) > ARCH + 0.012)
		stops.append_array([axle - ARCH - 0.003, axle + ARCH + 0.003])
		for i in 25:
			stops.append(axle - ARCH * cos(i * PI / 24.0))
	stops.sort()
	var rows: Array[PackedVector3Array] = []
	for j in 19:
		var row := PackedVector3Array()
		for z in stops:
			var low := SILL if z > AXLES[0] and z < AXLES[1] else 0.32
			for axle in AXLES:
				if absf(z - axle) <= ARCH + 0.0001:
					low = WHEEL + sqrt(maxf(0.0, ARCH * ARCH - (z - axle) * (z - axle)))
			var top := at(EDGE, z)
			var k := j / 18.0
			var y := lerpf(low, top, 1.0 - pow(1.0 - k, 1.5))
			row.append(Vector3(s * side_x(y, z), y, z))
		rows.append(row)
	_ws._mesh(skin(rows, inside), _paint, Vector3.ZERO, n)

	var on := func(y: float, z: float, out := 0.0) -> Vector3:
		return Vector3(s * (side_x(y, z) + out), y, z)
	# The lips of the arches, and black behind them.
	for axle in AXLES:
		var lip := PackedVector3Array()
		var back := PackedVector3Array()
		for i in 29:
			var a := (i - 2) * PI / 24.0
			var y := WHEEL + sin(a) * ARCH
			var z := axle - cos(a) * ARCH
			lip.append(on.call(maxf(y, 0.23), z, -0.004))
			back.append(Vector3(s * 0.52, y, z))
		_seam(lip, n, 0.011, _paint)
		var well: Array[PackedVector3Array] = [lip, back]
		var tub := skin(well, Vector3(s * 0.65, 1.5, axle), 0.5)
		_ws._mesh(tub, _rubber, Vector3.ZERO, n)
		_ws._box(Vector3(0.02, 0.50, 0.70), Vector3(s * 0.51, 0.41, axle), _rubber, n, 0.0)
		# The mudflap.
		_ws._box(Vector3(0.15, 0.20, 0.008), Vector3(s * 0.715, 0.225, axle + ARCH + 0.012), _black, n, 0.002)

	# The door and the bonnet, as gaps.
	for z: float in [1.267, 2.520]:
		var gap := PackedVector3Array()
		for i in 25:
			gap.append(on.call(lerpf(0.262, 0.905, i / 24.0), z, -0.0012))
		_seam(gap, n)
	var under := PackedVector3Array()
	for i in 17:
		under.append(on.call(0.262, lerpf(1.267, 2.520, i / 16.0), -0.0012))
	_seam(under, n)
	# The strip along the side, with a bright line in it.
	for part: Array in [[1.150, 1.258], [1.276, 2.511], [2.529, 2.852]]:
		for layer: Array in [[[[0.479, -0.002], [0.481, 0.010], [0.509, 0.010], [0.512, -0.002]], _black], [[[0.4975, 0.0095], [0.499, 0.0120], [0.503, 0.0120], [0.5045, 0.0095]], _chrome]]:
			var strip: Array[PackedVector3Array] = []
			for q: Array in layer[0]:
				var row := PackedVector3Array()
				for i in 13:
					row.append(on.call(q[0], lerpf(part[0], part[1], i / 12.0), q[1]))
				strip.append(row)
			_ws._mesh(skin(strip, inside, 0.6), layer[1], Vector3.ZERO, n)
		for z: float in part:
			_ws._box(Vector3(0.010, 0.031, 0.002), on.call(0.4955, z, 0.005), _black, n, 0.0)

	# The handle, in a hollow, and the lock behind it.
	var handle: Vector3 = on.call(0.770, 2.385)
	_ws._box(Vector3(0.004, 0.046, 0.150), handle + Vector3(s * 0.001, -0.004, 0), _rubber, n, 0.001)
	_ws._box(Vector3(0.016, 0.026, 0.146), handle + Vector3(s * 0.010, 0.008, 0), _chrome, n, 0.005)
	_ws._cylinder(0.012, 0.008, on.call(0.770, 2.483, 0.002), _chrome, n, -1.0, 16).rotation.z = PI * 0.5
	_ws._box(Vector3(0.001, 0.009, 0.002), on.call(0.770, 2.483, 0.0066), _rubber, n, 0.0)
	# The indicator on the wing.
	_ws._box(Vector3(0.006, 0.050, 0.086), on.call(0.717, 1.172, 0.001), _black, n, 0.002)
	_ws._box(Vector3(0.010, 0.040, 0.076), on.call(0.717, 1.172, 0.004), _amber, n, 0.004)
	# The flap over the fuel cap is on the left.
	if s < 0.0:
		var flap := PackedVector3Array()
		for p in Shapes.rounded(Vector2(0.145, 0.120), 0.016, 5, 3):
			flap.append(on.call(0.770 + p.y, 3.433 + p.x, -0.0012))
		flap.append(flap[0])
		_seam(flap, n, 0.0024)
	# The mirror.
	var foot := Vector3(s * 0.728, 0.935, 1.475)
	_ws._mesh(Shapes.loft([[0.05, 0.045, 0.015, 0.0], [0.045, 0.040, 0.015, 0.075]]), _black, foot, n).rotation.y = s * PI * 0.5
	var shell := _ws._on(n, Vector3(s * 0.838, 0.955, 1.470), 0.0)
	_ws._mesh(Shapes.loft([[0.150, 0.092, 0.020, 0.040], [0.158, 0.100, 0.026, 0.030], [0.156, 0.098, 0.030, -0.010], [0.120, 0.074, 0.030, -0.045], [0.060, 0.036, 0.016, -0.058]], true, true, true), _black, Vector3.ZERO, shell)
	_ws._mesh(Shapes.loft([[0.134, 0.078, 0.014, 0.0405], [0.134, 0.078, 0.014, 0.0400]]), _ws._mat(Color("6d7779"), 0.1), Vector3.ZERO, shell)


## The two side windows, and the body around them.
func _build_window(s: float, n: Node3D) -> void:
	var on := func(z: float, y: float, sunk := 0.0) -> Vector3:
		return Vector3(s * (window_x(y) - sunk), y, z)
	var belt := func(z: float) -> Vector3:
		return Vector3(s * side_x(at(EDGE, z), z), at(EDGE, z), z)
	var outer := line([Vector3(s * 0.690, 0.915, 1.300), Vector3(s * 0.545, 1.318, 1.870), Vector3(s * 0.545, 1.347, 2.300), Vector3(s * 0.545, 1.347, 2.700),
		Vector3(s * 0.525, 1.328, 3.190), belt.call(3.860), belt.call(3.400), belt.call(2.600), belt.call(1.900), belt.call(1.350)], 8, true)
	# It has to meet the glass, the roof and the side, which are all bent a little.
	for i in 9:
		outer[i] = screen(s, i / 8.0)
		outer[32 + i] = hatch(s, i / 8.0)
	for i in range(9, 32):
		outer[i] = _eave(s, outer[i].z)
	for i in range(40, 73):
		outer[i] = belt.call(outer[i].z)
	var inner := line([on.call(1.400, 0.930), on.call(1.905, 1.286), on.call(2.300, 1.312), on.call(2.700, 1.314),
		on.call(2.985, 1.300), on.call(3.430, 0.934), on.call(3.200, 0.932), on.call(2.600, 0.930), on.call(1.900, 0.930), on.call(1.480, 0.930)], 8, true)
	var middle := PackedVector3Array()
	var sunk := PackedVector3Array()
	var rim := PackedVector3Array()
	var center := Vector3(s * 0.64, 1.10, 2.45)
	for i in outer.size():
		middle.append(outer[i].lerp(inner[i], 0.5) + Vector3(s * 0.006, 0.0, 0.0))
		var to := (center - inner[i])
		to.x = 0.0
		var p := inner[i] + to.normalized() * 0.020
		rim.append(Vector3(s * (window_x(p.y) - 0.002), p.y, p.z))
		sunk.append(Vector3(s * (window_x(p.y) - 0.022), p.y, p.z))
	var inside := Vector3(0, 0.8, 2.3)
	_ws._mesh(band([outer, middle, inner], inside, 0.7), _paint, Vector3.ZERO, n)
	_ws._mesh(band([inner, rim, sunk], inside, 0.7), _black, Vector3.ZERO, n)
	_seam(inner + PackedVector3Array([inner[0]]), n, 0.0055, _chrome)
	# The post between the windows, in black.
	var post: Array[PackedVector3Array] = []
	for z: Array in [[2.468, 0.012], [2.470, -0.002], [2.516, -0.002], [2.518, 0.004], [2.522, 0.004], [2.524, -0.002], [2.578, -0.002], [2.580, 0.012]]:
		var row := PackedVector3Array()
		for i in 9:
			row.append(on.call(z[0], lerpf(0.928, 1.316, i / 8.0), z[1]))
		post.append(row)
	_ws._mesh(skin(post, inside, 0.7), _black, Vector3.ZERO, n)
	_ws._mesh(_glazed(sunk, s), _glass(), Vector3.ZERO, n)
	# What it is like from within.
	var lining: Array = []
	for loop: PackedVector3Array in [outer, sunk]:
		var row := PackedVector3Array()
		for p in loop:
			row.append(Vector3(p.x - s * 0.022, p.y - (0.012 if p.y > 1.2 else 0.0), p.z))
		lining.append(row)
	_ws._mesh(band(lining, Vector3(s * 3.0, 1.0, 2.4), 0.6), _ws._mat(HatchbackCabin.TRIM, 0.8), Vector3.ZERO, n)


## The glass inside a loop on the side: strips from its lower edge to its upper one.
func _glazed(loop: PackedVector3Array, s: float) -> Array:
	var rows: Array[PackedVector3Array] = []
	for j in 7:
		var row := PackedVector3Array()
		for i in 41:
			# The first 40 points go over the top from front to back, and the others return below.
			var top := loop[i]
			var low := loop[(80 - i) % 80]
			row.append(low.lerp(top, j / 6.0))
		rows.append(row)
	for i in 41:
		for j in 7:
			var p := rows[j][i]
			rows[j][i] = Vector3(s * (window_x(p.y) - 0.020), p.y, p.z)
	return skin(rows, Vector3(0, 0.8, 2.3), 0.5)


func _glass() -> StandardMaterial3D:
	if _pane == null:
		_pane = StandardMaterial3D.new()
		_pane.albedo_color = Color(0.13, 0.17, 0.17, 0.34)
		_pane.roughness = 0.08
		_ws._share(_pane)
		_pane.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return _pane

## A place on the windscreen, from -1 to 1 across and 0 to 1 up.
static func screen(k: float, up: float) -> Vector3:
	var low := Vector3(k * 0.690, 0.952 - 0.037 * k * k, 1.195 + 0.105 * k * k)
	var high := Vector3(k * 0.545, 1.345 - 0.027 * k * k, 1.805 + 0.065 * k * k)
	return low.lerp(high, up) + Vector3(0, 0.014, -0.010) * sin(up * PI)


## The same on the window at the back, where 0 is at the top.
static func hatch(k: float, down: float) -> Vector3:
	var high := Vector3(k * 0.525, 1.374 - 0.046 * k * k, 3.170 + 0.020 * k * k)
	var low := Vector3(k * 0.690, 0.940 - 0.028 * k * k, 3.905 - 0.045 * pow(absf(k), 2.6))
	return high.lerp(low, down) + Vector3(0, 0.022, 0.014) * sin(down * PI)


func _build_top(n: Node3D) -> void:
	# The bonnet, with a flat part that widens towards the windscreen.
	var inside := Vector3(0, 0.3, 2.0)
	var rows: Array[PackedVector3Array] = []
	const ACROSS := 40
	for j in 29:
		var u := j / 28.0
		var row := PackedVector3Array()
		for i in ACROSS + 1:
			var t := i / float(ACROSS) * 2.0 - 1.0
			var z := lerpf(_lip(t).z, 1.135 + 0.10 * t * t, pow(u, 1.35))
			var x := t * side_x(at(EDGE, maxf(z, 0.16)), maxf(z, 0.16))
			var y := lerpf(at(BONNET, z), at(EDGE, z), pow(absf(t), 2.8))
			var crease := lerpf(0.36, 0.52, u)
			y += 0.007 * (1.0 - smoothstep(crease - 0.012, crease + 0.022, absf(x))) * smoothstep(0.0, 0.2, u)
			row.append(Vector3(x, y, z))
		rows.append(row)
	_ws._mesh(skin(rows, inside, 0.93), _paint, Vector3.ZERO, n)
	for s: float in [-1.0, 1.0]:
		var gap := PackedVector3Array()
		for j in 29:
			var i := 38 if s > 0.0 else 2
			gap.append(rows[j][i] + Vector3(0, -0.0012, 0))
		_seam(gap, n)
	_seam(rows[-1], n, 0.004)
	# The vents below the windscreen.
	var cowl: Array[PackedVector3Array] = []
	for k: float in [0.0, 0.3, 1.0]:
		var row := PackedVector3Array()
		for i in ACROSS + 1:
			var t := i / float(ACROSS) * 2.0 - 1.0
			row.append(rows[-1][i].lerp(screen(t, 0.0), k) + Vector3(0, -0.016 if k == 0.3 else -0.004, 0))
		cowl.append(row)
	_ws._mesh(skin(cowl, inside, 0.7), _black, Vector3.ZERO, n)
	for s: float in [-1.0, 1.0]:
		for i in 26:
			var x := s * (0.12 + i * 0.0165)
			var t := x / 0.69
			_ws._box(Vector3(0.005, 0.003, 0.045), Vector3(x, 0.949 - 0.020 * t * t, 1.166 + 0.10 * t * t), _rubber, n, 0.0).rotation.x = -0.05

	# The roof. It is folded down a little to meet the frames around the glass.
	var roof: Array[PackedVector3Array] = []
	for j in 21:
		var u := j / 20.0
		var row := PackedVector3Array()
		for i in 33:
			var t := i / 32.0 * 2.0 - 1.0
			var front := screen(t, 1.0)
			var back := hatch(t, 0.0)
			var z := lerpf(front.z, back.z, u)
			var edge := _eave(1.0, z)
			row.append(Vector3(t * edge.x, lerpf(at(ROOF, z), edge.y, pow(absf(t), 3.2)), z))
		roof.append(row)
	_ws._mesh(skin(roof, inside, 0.6), _paint, Vector3.ZERO, n)
	# From within it is lined with pale vinyl.
	var lining: Array[PackedVector3Array] = []
	for row in roof:
		var low := PackedVector3Array()
		for p in row:
			low.append(p + Vector3(0, -0.030, 0))
		lining.append(low)
	_ws._mesh(skin(lining, Vector3(0, 9, 2.4), 0.6), _ws._mat(HatchbackCabin.LINING, 0.9), Vector3.ZERO, n)
	# The aerial is pushed down into the post by the driver.
	_ws._cylinder(0.011, 0.010, Vector3(-0.548, 1.336, 1.925), _black, n, 0.007, 14)


## The front edge of the bonnet, from -1 to 1 across.
static func _lip(t: float) -> Vector3:
	var z := 0.095 + 0.065 * pow(absf(t), 2.6)
	return Vector3(t * side_x(at(EDGE, 0.16), 0.16), lerpf(at(BONNET, z), at(EDGE, z), pow(absf(t), 2.8)), z)


## The edge of the roof on one side.
static func _eave(s: float, z: float) -> Vector3:
	return Vector3(s * at([[1.87, 0.545], [2.70, 0.545], [3.19, 0.525]], z), at([[1.87, 1.318], [2.30, 1.347], [2.70, 1.347], [3.19, 1.328]], z), z)


## The windscreen and the wipers.
func _build_glass(n: Node3D) -> void:
	var inside := Vector3(0, 0.8, 2.3)
	var pane: Array[PackedVector3Array] = []
	for j in 9:
		var row := PackedVector3Array()
		for i in 25:
			row.append(screen(lerpf(-0.965, 0.965, i / 24.0), lerpf(0.035, 0.965, j / 8.0)))
		pane.append(row)
	_ws._mesh(skin(pane, inside, 0.5), _glass(), Vector3.ZERO, n)
	var ring := func(edge: float) -> PackedVector3Array:
		var out := PackedVector3Array()
		for c: Array in [[-1, 0, 1, 0], [1, 0, 1, 1], [1, 1, -1, 1], [-1, 1, -1, 0]]:
			for i in 12:
				var k := i / 12.0
				out.append(screen(lerpf(c[0], c[2], k) * (1.0 - edge), clampf(lerpf(c[1], c[3], k), edge, 1.0 - edge)))
		return out
	var outer: PackedVector3Array = ring.call(0.0)
	_ws._mesh(band([outer, ring.call(0.05)], inside, 0.6), _black, Vector3.ZERO, n)
	_ws._mesh(band([outer, ring.call(0.05)], Vector3(0, 1.6, 0.6), 0.6), _black, Vector3(0, -0.004, 0.004), n)
	_seam(outer + PackedVector3Array([outer[0]]), n, 0.0065, _chrome)
	# Both wipers lie to the same side.
	for x: float in [-0.36, 0.17]:
		var root := screen(x / 0.69, 0.0) + Vector3(0, -0.006, -0.030)
		var elbow := screen((x + 0.27) / 0.66, 0.055) + Vector3(0, 0.018, -0.008)
		_ws._cylinder(0.014, 0.024, root, _black, n, 0.011, 14)
		_ws._rod(root + Vector3(0, 0.012, 0), elbow, 0.0065, _black, n, 0.0045)
		var blade := PackedVector3Array()
		var arm := PackedVector3Array()
		for i in 9:
			var bx := x + lerpf(0.02, 0.45, i / 8.0)
			blade.append(screen(bx / 0.68, 0.042) + Vector3(0, 0.005, -0.003))
			arm.append(screen(bx / 0.68, 0.042) + Vector3(0, 0.008 + 0.010 * sin(i / 8.0 * PI), -0.006))
		_seam(blade, n, 0.0035)
		_seam(arm, n, 0.0035, _black)
	# The mirror hangs from the roof.
	var stalk := Vector3(0, 1.338, 1.90)
	_ws._rod(stalk, stalk + Vector3(0, -0.065, 0.030), 0.007, _black, n)
	var mirror := _ws._on(n, stalk + Vector3(0, -0.085, 0.042), -0.25)
	_ws._mesh(Shapes.loft([[0.222, 0.056, 0.020, 0.010], [0.228, 0.062, 0.024, 0.004], [0.210, 0.046, 0.020, -0.014]]), _black, Vector3.ZERO, mirror)
	_ws._mesh(Shapes.loft([[0.212, 0.046, 0.016, 0.0106], [0.212, 0.046, 0.016, 0.0100]]), _ws._mat(Color("7b8586"), 0.1), Vector3.ZERO, mirror)


func _build_tailgate(n: Node3D) -> void:
	var inside := Vector3(0, 0.6, 2.4)
	var ring := func(across: float, top: float, low: float) -> PackedVector3Array:
		var out := PackedVector3Array()
		for c: Array in [[-1, 0, 1, 0], [1, 0, 1, 1], [1, 1, -1, 1], [-1, 1, -1, 0]]:
			for i in 14:
				var k := i / 14.0
				out.append(hatch(lerpf(c[0], c[2], k) * (1.0 - across), lerpf(top, 1.0 - low, lerpf(c[1], c[3], k))))
		return out
	var outer: PackedVector3Array = ring.call(0.0, 0.0, 0.0)
	var frame: PackedVector3Array = ring.call(0.085, 0.045, 0.065)
	var rim: PackedVector3Array = ring.call(0.115, 0.065, 0.085)
	_ws._mesh(band([outer, frame], inside, 0.6), _paint, Vector3.ZERO, n)
	_ws._mesh(band([frame, rim], inside, 0.6), _black, Vector3(0, -0.0005, 0), n)
	_seam(frame + PackedVector3Array([frame[0]]), n, 0.0060, _chrome)
	_ws._mesh(band([outer, rim], Vector3(0, 2.4, 4.6), 0.6), _ws._mat(HatchbackCabin.TRIM, 0.8), Vector3(0, -0.020, -0.012), n)
	var pane: Array[PackedVector3Array] = []
	for j in 9:
		var row := PackedVector3Array()
		for i in 21:
			row.append(hatch(lerpf(-0.90, 0.90, i / 20.0), lerpf(0.06, 0.92, j / 8.0)))
		pane.append(row)
	_ws._mesh(skin(pane, inside, 0.5), _glass(), Vector3.ZERO, n)
	# The wires that heat it.
	var wire := _ws._mat(Color("5b4a38"), 0.6)
	for j in 11:
		var wires := PackedVector3Array()
		for i in 13:
			wires.append(hatch(lerpf(-0.80, 0.80, i / 12.0), lerpf(0.14, 0.84, j / 10.0)) + Vector3(0, -0.002, -0.001))
		_seam(wires, n, 0.0007, wire)
	# The gap around it, along the roof and down the posts.
	var gap := PackedVector3Array()
	for p: Array in [[-0.97, 1.0], [-0.965, 0.75], [-0.96, 0.5], [-0.955, 0.25], [-0.95, 0.02]]:
		gap.append(hatch(p[0], p[1]))
	for i in range(1, 10):
		gap.append(hatch(lerpf(-0.95, 0.95, i / 10.0), 0.015))
	for p: Array in [[0.95, 0.02], [0.955, 0.25], [0.96, 0.5], [0.965, 0.75], [0.97, 1.0]]:
		gap.append(hatch(p[0], p[1]))
	_seam(gap, n, 0.0028)

	# Below the window, down to the bumper.
	var rows: Array[PackedVector3Array] = []
	for y: float in [0.0, 0.905, 0.885, 0.84, 0.78, 0.70, 0.62, 0.56, 0.50]:
		var row := PackedVector3Array()
		for i in 33:
			var t := i / 32.0 * 2.0 - 1.0
			row.append(hatch(t, 1.0) if y == 0.0 else _rear(t * side_x(y, 3.86), y))
		rows.append(row)
	_ws._mesh(skin(rows, inside, 0.8), _paint, Vector3.ZERO, n)
	# The wiper, the lock and the badges.
	var root := hatch(0.0, 0.955) + Vector3(0, 0.012, 0.006)
	_ws._cylinder(0.018, 0.026, root, _black, n, 0.013, 16)
	var tip := hatch(0.62, 0.84) + Vector3(0, 0.014, 0.008)
	_ws._rod(root + Vector3(0, 0.014, 0), tip, 0.0065, _black, n, 0.004)
	var blade := PackedVector3Array()
	for i in 9:
		blade.append(hatch(lerpf(0.10, 0.80, i / 8.0), lerpf(0.905, 0.80, i / 8.0)) + Vector3(0, 0.006, 0.003))
	_seam(blade, n, 0.004)
	_ws._mesh(Shapes.turned([[0.013, 0.0], [0.013, 0.004], [0.010, 0.006], [0.0, 0.006]], 18), _chrome, _rear(0.0, 0.850), n).rotation.x = PI * 0.5
	for badge: Array in [["KITE 1.3 LX", -0.505, 0.024], [NAME, 0.525, 0.034]]:
		var label := _ws._text(badge[0], _rear(badge[1], 0.862) + Vector3(0, 0, 0.005), badge[2], Color("d4d6d2"), n)
		label.rotation = Vector3(-0.14, badge[1] * 0.32, 0)


## A place on the back, below the window.
static func _rear(x: float, y: float) -> Vector3:
	var out: float = at([[0.50, 3.952], [0.56, 3.952], [0.70, 3.950], [0.80, 3.945], [0.885, 3.932], [0.905, 3.920]], y)
	return Vector3(x, y, out - 0.088 * pow(absf(x) / 0.752, 2.8))


## A place on the front, between the bumper and the bonnet.
static func _face(x: float, y: float) -> Vector3:
	return Vector3(x, y, 0.074 + (y - 0.56) * 0.14 + 0.070 * pow(absf(x) / 0.745, 2.8))


## A patch on the front or the back, with `cut` of the sheet on it or none.
func _patch(from: Callable, r: Rect2, out: float, m: Material, n: Node3D, cut := Rect2(), cells := Vector2i(10, 4)) -> void:
	var front := (from.call(0.0, 0.7) as Vector3).z < 2.0
	var place := func(q: Vector2) -> Vector3:
		# It is seen from outside, where left and right change places at the front.
		var x := lerpf(r.end.x, r.position.x, q.x) if front else lerpf(r.position.x, r.end.x, q.x)
		return (from.call(x, lerpf(r.end.y, r.position.y, q.y)) as Vector3) + Vector3(0, 0, -out if front else out)
	_ws._mesh(Shapes.printed(place, cells, _ws._portion(cut, SHEET)), m, Vector3.ZERO, n)


## The same, with sides to it, so that it stands out.
func _block(from: Callable, r: Rect2, out: float, m: Material, n: Node3D) -> void:
	_patch(from, r, out, m, n)
	var front := (from.call(0.0, 0.7) as Vector3).z < 2.0
	var way := -1.0 if front else 1.0
	var edge := line([Vector3(r.position.x, r.position.y, 0), Vector3(r.end.x, r.position.y, 0), Vector3(r.end.x, r.end.y, 0), Vector3(r.position.x, r.end.y, 0)], 6, true)
	var near := PackedVector3Array()
	var far := PackedVector3Array()
	for p in edge:
		var q: Vector3 = from.call(p.x, p.y)
		near.append(q + Vector3(0, 0, way * out))
		far.append(q - Vector3(0, 0, way * 0.004))
	var c := r.get_center()
	_ws._mesh(band([near, far], from.call(c.x, c.y), 0.5), m, Vector3.ZERO, n)


func _build_front(n: Node3D) -> void:
	var inside := Vector3(0, 0.6, 2.0)
	var rows: Array[PackedVector3Array] = []
	for j in 7:
		var row := PackedVector3Array()
		for i in 41:
			var t := i / 40.0 * 2.0 - 1.0
			var y := lerpf(0.500, 1.0, j / 6.0) if j < 1 else lerpf(0.52, _lip(t).y, (j - 1) / 5.0)
			row.append(_lip(t) if j == 6 else _face(t * side_x(y, 0.16), y))
		rows.append(row)
	_ws._mesh(skin(rows, inside, 0.8), _paint, Vector3.ZERO, n)

	# A dark opening right across, with the grille and the lamps in it.
	_patch(_face, Rect2(-0.738, 0.555, 1.476, 0.153), 0.0012, _rubber, n, Rect2(), Vector2i(36, 3))
	for i in 5:
		_block(_face, Rect2(-0.368, 0.560 + i * 0.0325, 0.736, 0.0145), 0.012, _black, n)
	_block(_face, Rect2(-0.372, 0.558, 0.012, 0.147), 0.013, _black, n)
	_block(_face, Rect2(0.360, 0.558, 0.012, 0.147), 0.013, _black, n)
	_patch(_face, Rect2(-0.325, 0.608, 0.150, 0.0325), 0.0145, _sheet, n, LOGO)
	var clear := _ws._mat(Color("9aa3a3"), 0.12)
	for s: float in [-1.0, 1.0]:
		var span := func(a: float, b: float) -> Rect2:
			return Rect2(minf(s * a, s * b), 0.562, b - a, 0.143)
		_block(_face, span.call(0.379, 0.662), 0.013, _chrome, n)
		_patch(_face, Rect2(minf(s * 0.383, s * 0.658), 0.566, 0.275, 0.135), 0.0142, _sheet, n, LAMP)
		_block(_face, span.call(0.667, 0.735), 0.012, clear, n)
		for i in 9:
			_patch(_face, Rect2(s * (0.673 + i * 0.007) - 0.0006, 0.566, 0.0012, 0.135), 0.0127, _black, n, Rect2(), Vector2i(1, 2))
		# Round the corner it is amber.
		var corner: Array[PackedVector3Array] = []
		for y: float in [0.562, 0.564, 0.63, 0.690, 0.692]:
			var row := PackedVector3Array()
			var out := -0.004 if y in [0.562, 0.692] else 0.007
			row.append(_face(s * 0.735, y) + Vector3(0, 0, -0.012))
			row.append(_face(s * 0.746, y) + Vector3(0, 0, -0.004))
			for i in 6:
				var z := lerpf(0.166, 0.238, i / 5.0)
				row.append(Vector3(s * (side_x(y, z) + out), y, z))
			row.append(Vector3(s * (side_x(y, 0.240) - 0.004), y, 0.240))
			corner.append(row)
		_ws._mesh(skin(corner, inside, 0.6), _amber, Vector3.ZERO, n)

	# The bumper, with a bright line, and below it the apron.
	_wrap(NOSE, [[-0.050, 0.385], [-0.012, 0.392], [-0.002, 0.408], [0.0, 0.455], [-0.004, 0.500], [-0.014, 0.520], [-0.040, 0.532], [-0.090, 0.534]], -1.0, 1.0, _black, n)
	_wrap(NOSE, [[-0.002, 0.484], [0.0025, 0.4865], [0.0025, 0.4925], [-0.003, 0.495]], -1.0, 1.0, _chrome, n)
	_wrap(NOSE, [[-0.100, 0.240], [-0.075, 0.243], [-0.062, 0.258], [-0.036, 0.330], [-0.028, 0.392]], -1.0, 1.0, _paint, n)
	var bumper := func(x: float, y: float) -> Vector3:
		return Vector3(x, y, at(NOSE, absf(x)) + (0.0 if y > 0.40 else 0.030 + (0.39 - y) * 0.25))
	for s: float in [-1.0, 1.0]:
		_block(bumper, Rect2(minf(s * 0.525, s * 0.705), 0.416, 0.180, 0.052), 0.0020, _rubber, n)
		_block(bumper, Rect2(minf(s * 0.532, s * 0.698), 0.421, 0.166, 0.042), 0.0065, _amber, n)
		_patch(bumper, Rect2(minf(s * 0.420, s * 0.655), 0.298, 0.235, 0.036), 0.0030, _rubber, n)
		# The nozzles that wash the lamps.
		_ws._box(Vector3(0.048, 0.022, 0.034), Vector3(s * 0.50, 0.541, 0.062), _black, n, 0.007)
	_build_plate(Vector3(0, 0.420, -0.010), PI, n)


func _build_back(n: Node3D) -> void:
	_wrap(TAIL, [[-0.050, 0.400], [-0.014, 0.406], [-0.002, 0.422], [0.0, 0.480], [-0.003, 0.538], [-0.014, 0.556], [-0.040, 0.564], [-0.085, 0.566]], -1.0, 1.0, _black, n)
	_wrap(TAIL, [[-0.002, 0.519], [0.0025, 0.5215], [0.0025, 0.5275], [-0.003, 0.530]], -1.0, 1.0, _chrome, n)
	_wrap(TAIL, [[-0.120, 0.256], [-0.085, 0.260], [-0.060, 0.290], [-0.034, 0.406]], -1.0, 1.0, _paint, n)
	var red := _ws._mat(Color("7c1a18"), 0.2)
	var clear := _ws._mat(Color("a7a197"), 0.2)
	for s: float in [-1.0, 1.0]:
		var wide := func(a: float, b: float, y: float, high: float) -> Rect2:
			return Rect2(minf(s * a, s * b), y, b - a, high)
		_block(_rear, wide.call(0.372, 0.728, 0.622, 0.196), 0.010, _black, n)
		_block(_rear, wide.call(0.382, 0.722, 0.722, 0.086), 0.020, red, n)
		_block(_rear, wide.call(0.474, 0.722, 0.632, 0.082), 0.020, _amber, n)
		_block(_rear, wide.call(0.382, 0.468, 0.632, 0.082), 0.020, clear, n)
		# They go round the corner.
		for part: Array in [[0.622, 0.818, 0.004, 3.785, _black], [0.722, 0.808, 0.011, 3.795, red], [0.632, 0.714, 0.011, 3.795, _amber]]:
			var rows: Array[PackedVector3Array] = []
			for k: Array in [[part[0], -0.003], [part[0] + 0.001, part[2]], [part[1] - 0.001, part[2]], [part[1], -0.003]]:
				var row := PackedVector3Array()
				row.append(_rear(s * 0.722, k[0]) + Vector3(0, 0, k[1] + 0.009))
				row.append(_rear(s * 0.742, k[0]) + Vector3(s * 0.004, 0, k[1] + 0.003))
				for i in 5:
					var z := lerpf(3.855, part[3], i / 4.0)
					row.append(Vector3(s * (side_x(k[0], z) + k[1]), k[0], z))
				row.append(Vector3(s * (side_x(k[0], part[3]) - 0.004), k[0], part[3] - 0.001))
				rows.append(row)
			_ws._mesh(skin(rows, Vector3(0, 0.7, 2.0), 0.6), part[4], Vector3.ZERO, n)
		# The lamps for the plate stand on the bumper.
		_ws._box(Vector3(0.060, 0.026, 0.040), Vector3(s * 0.130, 0.576, 3.955), _black, n, 0.006)
	_build_plate(Vector3(0, 0.700, 3.956), 0.0, n)
	# The end of the exhaust, on the right.
	_ws._mesh(Shapes.turned([[0.012, 0.004], [0.017, 0.006], [0.017, 0.180], [0.019, 0.182], [0.019, 0.0], [0.017, -0.001], [0.0165, 0.004]], 20), _ws._mat(Color("4b443d"), 0.7), Vector3(0.44, 0.235, 3.955), n).rotation.x = -PI * 0.5
	# What rust has got hold of.
	var rust := _ws._mat(Color("5e3420"), 0.95)
	var dice := RandomNumberGenerator.new()
	dice.seed = 86
	for s: float in [-1.0, 1.0]:
		for i in 11:
			var a := dice.randf_range(0.10, 0.75) * PI
			var r := ARCH + dice.randf_range(0.010, 0.026)
			var y := WHEEL + sin(a) * r
			var z := AXLES[1] - cos(a) * r
			var big := dice.randf_range(0.003, 0.009)
			var spot := _ws._mesh(Shapes.turned([[big, 0.0], [big * 0.7, 0.0012], [0.0, 0.0016]], 9), rust, Vector3(s * (side_x(y, z) - 0.0004), y, z), n)
			spot.rotation.z = -s * PI * 0.5


func _build_plate(where: Vector3, turn: float, n: Node3D) -> void:
	var p := _ws._on(n, where, turn)
	_ws._mesh(Shapes.loft([[0.520, 0.110, 0.008, 0.002], [0.520, 0.110, 0.008, 0.0]]), _ws._mat(Color("b9bab2"), 0.4), Vector3.ZERO, p)
	_ws._facing(Vector2(0.514, 0.104), Vector3(0, 0, 0.0026), _sheet, PLATE.grow_individual(-6, -6, -6, -6), SHEET, p)
	for x: float in [-0.150, 0.150]:
		_ws._screw(Vector3(x, 0.040, 0.0026), 0.005, p)


func _build_wheel(where: Vector3, s: float, n: Node3D) -> void:
	var w := _ws._on(n, where)
	w.rotation.z = -s * PI * 0.5
	var steel := _ws._mat(Color("858781"), 0.45)
	var dull := _ws._mat(Color("6f716c"), 0.6)
	# Y is outwards. The tyre bulges a little over the rim.
	_ws._mesh(Shapes.turned([[0.175, -0.066], [0.200, -0.077], [0.245, -0.078], [0.270, -0.068], [0.281, -0.052], [WHEEL, -0.030], [WHEEL, 0.030], [0.281, 0.052], [0.270, 0.068], [0.245, 0.078], [0.200, 0.077], [0.178, 0.066]], 48), _rubber, Vector3.ZERO, w)
	for y: float in [-0.036, -0.012, 0.012, 0.036]:
		_ws._mesh(Shapes.turned([[WHEEL + 0.0002, y - 0.003], [WHEEL + 0.0004, y], [WHEEL + 0.0002, y + 0.003]], 48), _ws._mat(Color("090a0a")), Vector3.ZERO, w)
	_ws._mesh(Shapes.turned([[0.150, -0.02], [0.160, 0.040], [0.171, 0.056], [0.178, 0.064], [0.180, 0.069], [0.176, 0.071], [0.170, 0.066], [0.163, 0.052], [0.158, 0.036], [0.152, 0.024], [0.140, 0.022], [0.120, 0.030], [0.104, 0.036], [0.090, 0.034], [0.080, 0.026], [0.060, 0.024], [0.045, 0.030], [0.036, 0.040], [0.0, 0.040]].filter(func(p: Array) -> bool: return p[1] > 0.0), 48), steel, Vector3.ZERO, w)
	for i in 12:
		var a := i * TAU / 12.0
		var hole := _ws._on(w, Vector3(cos(a) * 0.131, 0.0262, sin(a) * 0.131), -a)
		hole.rotation.z = 0.36
		var slot := _ws._mesh(Shapes.loft([[0.030, 0.040, 0.011, 0.0016], [0.034, 0.044, 0.013, 0.0]]), dull, Vector3.ZERO, hole)
		slot.rotation.x = -PI * 0.5
		var dark := _ws._mesh(Shapes.loft([[0.026, 0.036, 0.010, 0.0024], [0.028, 0.038, 0.011, 0.0010]]), _rubber, Vector3.ZERO, hole)
		dark.rotation.x = -PI * 0.5
	for i in 4:
		var a := (i + 0.5) * TAU / 4.0
		_ws._cylinder(0.0105, 0.020, Vector3(cos(a) * 0.057, 0.034, sin(a) * 0.057), _chrome, w, 0.009, 6)
	_ws._mesh(Shapes.turned([[0.030, 0.038], [0.029, 0.050], [0.025, 0.054], [0.0, 0.055]], 24), _black, Vector3.ZERO, w)
	_ws._cylinder(0.12, 0.05, Vector3(0, -0.03, 0), _rubber, w, -1.0, 20)


func _build_underside(n: Node3D) -> void:
	_ws._box(Vector3(1.50, 0.05, 1.66), Vector3(0, 0.235, 2.0), _rubber, n, 0.01)
	_ws._box(Vector3(1.00, 0.16, 0.92), Vector3(0, 0.300, 0.66), _rubber, n, 0.03)
	_ws._box(Vector3(1.00, 0.10, 1.06), Vector3(0, 0.300, 3.33), _rubber, n, 0.03)
	for axle in AXLES:
		_ws._rod(Vector3(-0.62, WHEEL, axle), Vector3(0.62, WHEEL, axle), 0.018, _rubber, n)
	# The engine compartment is dark, should you see into it past the wheels.
	_ws._box(Vector3(1.00, 0.36, 0.95), Vector3(0, 0.52, 0.72), _rubber, n, 0.03)


# --- the lettering ---

static func _draw_sheet(c: Control, _workshop: Workshop) -> void:
	var font := c.get_theme_default_font()
	var put := func(s: String, where: Vector2, size: int, col: Color) -> void:
		var wide := font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		c.draw_string(font, where + Vector2(-wide * 0.5, size * 0.36), s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)
	c.draw_rect(Rect2(Vector2.ZERO, SHEET), Color("191b1b"))
	# The number plate. The sticker says that the tax has been paid: yellow with 95, from the summer of 1994.
	c.draw_rect(PLATE, Color("cfcfc6"))
	c.draw_rect(PLATE.grow(-10), Color("17181a"), false, 5.0)
	const LETTERS := "ZE48317"
	for i in LETTERS.length():
		c.draw_set_transform(Vector2(100 + i * 118 + (85 if i > 1 else 0), 110), 0.0, Vector2(0.92, 1.0))
		put.call(LETTERS[i], Vector2.ZERO, 196, Color("17181a"))
	c.draw_set_transform(Vector2.ZERO)
	c.draw_rect(Rect2(286, 80, 46, 60), Color("cfa62c"))
	put.call("95", Vector2(309, 110), 30, Color("17181a"))

	HatchbackCabin.draw(c, put)
	# A lamp: a reflector behind ribbed glass.
	c.draw_rect(LAMP, Color("8e9796"))
	for i in 12:
		c.draw_rect(LAMP.grow_individual(-34 - i * 7, -18 - i * 4, -34 - i * 7, -18 - i * 4), Color("8e9796").lerp(Color("c3cac6"), i / 11.0))
	for i in 48:
		var at_x := LAMP.position.x + i * 6.0
		c.draw_rect(Rect2(at_x, LAMP.position.y, 2, LAMP.size.y), Color(0.10, 0.13, 0.13, 0.30))
		c.draw_rect(Rect2(at_x + 2, LAMP.position.y, 1, LAMP.size.y), Color(1, 1, 1, 0.22))
	for i in 5:
		c.draw_rect(Rect2(LAMP.position.x, LAMP.position.y + 24 + i * 25, LAMP.size.x, 1.5), Color(0.10, 0.13, 0.13, 0.28))
	c.draw_rect(LOGO, BLACK)
	c.draw_set_transform(LOGO.get_center(), 0.0, Vector2(1.35, 1.0))
	put.call(NAME, Vector2(0, -4), 58, Color("d4d6d2"))
	c.draw_set_transform(Vector2.ZERO)
