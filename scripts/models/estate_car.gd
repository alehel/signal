class_name EstateCar
extends RefCounted
## Somebody's estate car, out by the big dish: a long, square Swedish one from 1988. What the real one is
## like is in reference/props/estate_car/README.md.
##
## It is seen from far away, or in the dark. So there is a simple inside behind the glass, and nothing opens.
## All of it is plain colours, lettering too: ruin.gd can't move pictures along with the ground.
##
## Its nose is at +Z, and the origin is on the ground in the middle of its length. The parts are placed as
## you see them from the driver's seat: x to the right, y up, and z backwards from the tip of the front bumper.

const LONG := 4.785
const AXLES: Array[float] = [0.955, 3.600]
const TRACKS: Array[float] = [1.430, 1.360]
const WHEEL := 0.305   ## The radius of a tyre with the car on it,
const ARCH := 0.365    ## and of the arch over it.
const SILL := 0.235
const BAND := 0.420    ## Below this it is black.
const BELT := 0.955    ## The lower edge of the windows.
const GLOSS := 0.5     ## Duller than on a new car, or the moon would shine in it like a lamp.
const RED := Color("86332a")
const BLACK := Color("24272a")
const RUBBER := Color("141517")
const CHROME := Color("a9adac")
const AMBER := Color("a4551c")
const RUST := Color("6f4422")
const CLOTH := Color("414e68")
const TRIM := Color("2b2d32")
const MAKER := "VARNO"
const MODEL := "COMBI GL"
const PLATE := "ZK 53897"
## Where the points are across the back, from -1 to 1, so that the roof and what is below it meet.
const ROUND: Array[float] = [-1.0, -0.95, -0.86, -0.6, 0.0, 0.6, 0.86, 0.95, 1.0]

## How far out the body is, by how far back,
const WIDE := [[0.200, 0.803], [0.50, 0.828], [0.955, 0.846], [1.60, 0.848], [2.50, 0.850], [3.60, 0.848], [4.20, 0.838], [4.70, 0.815]]
## how much less by how far below its upper edge, and by how far up.
const SHOULDER := [[0.0, 0.036], [0.012, 0.020], [0.05, 0.010], [0.15, 0.0], [1.0, 0.0]]
const TUCK := [[0.20, 0.045], [0.42, 0.014], [0.60, 0.0], [1.0, 0.0]]
## The height of that edge, and of the middle of the bonnet and the roof.
const EDGE := [[0.200, 0.792], [0.60, 0.842], [1.20, 0.910], [1.70, 0.950], [2.10, 0.955], [4.70, 0.955]]
const BONNET := [[0.16, 0.802], [0.40, 0.848], [0.80, 0.896], [1.20, 0.934], [1.45, 0.952]]
const ROOF := [[1.965, 1.395], [2.15, 1.426], [2.50, 1.445], [3.30, 1.460], [4.00, 1.452], [4.47, 1.432]]
const EAVE := [[2.05, 1.362], [2.40, 1.385], [3.60, 1.392], [4.45, 1.372]]
## The bumpers, by how far from the middle.
const NOSE := [[0.0, 0.0], [0.40, 0.008], [0.66, 0.034], [0.79, 0.075], [0.842, 0.140], [0.855, 0.25], [0.856, 0.46]]
const TAIL := [[0.0, 4.785], [0.40, 4.780], [0.66, 4.764], [0.79, 4.732], [0.842, 4.670], [0.855, 4.56], [0.856, 4.34]]

var _ws: Workshop
var _paint: Material
var _black: Material
var _rubber: Material
var _chrome: Material
var _amber: Material
var _pane: StandardMaterial3D


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(root: Node3D) -> void:
	_paint = _ws._mat(RED, GLOSS)
	_black = _ws._mat(BLACK, 0.6)
	_rubber = _ws._mat(RUBBER)
	_chrome = _ws._mat(CHROME, GLOSS)
	_amber = _ws._mat(AMBER, GLOSS)
	_pane = StandardMaterial3D.new()
	_pane.albedo_color = Color(0.10, 0.14, 0.15, 0.42)
	_pane.roughness = 0.1
	_ws._share(_pane)
	_pane.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var n := _ws._on(root, Vector3(0, 0, LONG * 0.5), PI)
	for s: float in [-1.0, 1.0]:
		_build_side(s, n)
		_build_windows(s, n)
		for i in 2:
			_build_wheel(Vector3(s * TRACKS[i] * 0.5, WHEEL, AXLES[i]), s, n)
	_build_top(n)
	_build_front(n)
	_build_back(n)
	_build_inside(n)


# --- the shape of the body ---

static func side_x(y: float, z: float) -> float:
	return Hatchback.at(WIDE, z) - Hatchback.at(SHOULDER, maxf(Hatchback.at(EDGE, z) - y, 0.0)) - Hatchback.at(TUCK, y)


## The same beside the windows, where it leans in.
static func window_x(y: float) -> float:
	return lerpf(0.796, 0.652, (y - BELT) / 0.42)


## A place on the front, above the bumper.
static func _face(x: float, y: float) -> Vector3:
	return Vector3(x, y, 0.140 + (y - 0.58) * 0.10 + 0.055 * pow(absf(x) / 0.80, 4.0))


## A place on the back, which leans forward.
static func _rear(x: float, y: float) -> Vector3:
	return Vector3(x, y, 4.720 - (y - 0.60) * 0.285 - 0.055 * pow(absf(x) / 0.80, 4.0))


## A place on the windscreen, from -1 to 1 across and 0 to 1 up.
static func _screen(k: float, up: float) -> Vector3:
	var low := Vector3(k * 0.742, 0.966 - 0.016 * k * k, 1.520 + 0.130 * k * k)
	var high := Vector3(k * 0.625, 1.395 - 0.033 * k * k, 1.965 + 0.085 * k * k)
	return low.lerp(high, up) + Vector3(0, 0.010, -0.010) * sin(up * PI)


static func _eave(s: float, z: float) -> Vector3:
	return Vector3(s * lerpf(0.625, 0.655, clampf((z - 2.05) / 0.3, 0.0, 1.0)), Hatchback.at(EAVE, z), z)


## The edge of the bonnet over the lamps, from -1 to 1 across.
static func _lip(t: float) -> Vector3:
	return _face(t * side_x(0.792, 0.2), 0.802 - 0.010 * t * t)


## A surface through rows of points, which faces away from `inside`.
func _skin(rows: Array[PackedVector3Array], m: Material, n: Node3D, inside := Vector3(0, 0.7, 2.4), crisp := 0.85) -> void:
	_ws._mesh(Hatchback.skin(rows, inside, crisp), m, Vector3.ZERO, n)


## The same between loops.
func _band(loops: Array, m: Material, n: Node3D, inside := Vector3(0, 0.7, 2.4)) -> void:
	_ws._mesh(Hatchback.band(loops, inside, 0.7), m, Vector3.ZERO, n)


## A gap between two panels, or a thin moulding: it is half sunk.
func _seam(points: Array, n: Node3D, r := 0.003, m: Material = null) -> void:
	_ws._mesh(Shapes.tube(points, r, 1, 4), m if m else _rubber, Vector3.ZERO, n)


## A block on the front or the back, or on a side. `from` gives a place on it for two numbers, and `out` is the way out of it.
func _block(from: Callable, r: Rect2, out: Vector3, m: Material, n: Node3D, across := 2) -> void:
	var edge: Array[Vector2] = []
	for i in across + 1:
		edge.append(Vector2(lerpf(r.position.x, r.end.x, float(i) / across), r.position.y))
	for i in across + 1:
		edge.append(Vector2(lerpf(r.end.x, r.position.x, float(i) / across), r.end.y))
	var near := PackedVector3Array()
	var far := PackedVector3Array()
	for q in edge:
		var p: Vector3 = from.call(q.x, q.y)
		near.append(p + out)
		far.append(p - out.normalized() * 0.006)
	var c := r.get_center()
	var inside: Vector3 = from.call(c.x, c.y) - out
	_ws._mesh(Hatchback.band([near, far], inside, 0.5), m, Vector3.ZERO, n)
	var rows: Array[PackedVector3Array] = [near.slice(0, across + 1), near.slice(across + 1)]
	rows[1].reverse()
	_ws._mesh(Hatchback.skin(rows, inside, 0.5), m, Vector3.ZERO, n)


## A bright frame on the front, inside `r`. Nothing is behind anything else by a hair here, or it would flicker from far away.
func _edge(r: Rect2, wide: float, out: Vector3, n: Node3D) -> void:
	for part: Rect2 in [Rect2(r.position, Vector2(r.size.x, wide)), Rect2(r.position.x, r.end.y - wide, r.size.x, wide),
			Rect2(r.position.x, r.position.y + wide, wide, r.size.y - wide * 2.0), Rect2(r.end.x - wide, r.position.y + wide, wide, r.size.y - wide * 2.0)]:
		_block(_face, part, out, _chrome, n)


## Lettering as thin shapes, with its middle at `at`. `h` is the height of a capital.
func _letters(s: String, at: Vector3, h: float, m: Material, n: Node3D, wide := 1.0) -> Node3D:
	var text := TextMesh.new()
	text.text = s
	text.font = ThemeDB.fallback_font
	text.font_size = 32
	text.pixel_size = h / (32 * 0.72)
	text.curve_step = 4.0
	text.depth = 0.0
	var part := _ws._mesh(text.get_mesh_arrays(), m, at, n)
	part.scale.x = wide
	return part


## Something of an even section that goes round the nose or the tail. `profile` is [how far out, height].
func _wrap(plan: Array, profile: Array, m: Material, n: Node3D) -> void:
	const STEPS := 26
	var rows: Array[PackedVector3Array] = []
	for q: Array in profile:
		rows.append(PackedVector3Array())
	for i in range(-1, STEPS + 2):
		var k := clampf(float(i) / STEPS, 0.0, 1.0) * 2.0 - 1.0
		var p := Hatchback._round_plan(plan, k)
		var dir := (Hatchback._round_plan(plan, k + 0.01) - Hatchback._round_plan(plan, k - 0.01)).normalized()
		var out := Vector2(dir.y, -dir.x)
		if out.dot(p - Vector2(0, 2.4)) < 0.0:
			out = -out
		for j in profile.size():
			# The ends are shut.
			var q := p + out * (float(profile[j][0]) if i >= 0 and i <= STEPS else -0.09)
			rows[j].append(Vector3(q.x, profile[j][1], q.y))
	_skin(rows, m, n, Vector3(0, 0.48, 2.4), 0.75)


# --- the outside ---

func _build_side(s: float, n: Node3D) -> void:
	# How far back it ends depends on how far up, as the back leans.
	var lean := func(y: float, z: float) -> float:
		return z if z < 4.2 else 4.2 + (z - 4.2) * (_rear(0.8, y).z - 4.2) / 0.5
	var on := func(z: float, y: float, out := 0.0) -> Vector3:
		return Vector3(s * (side_x(y, z) + out), y, lean.call(y, z))
	var low := func(z: float) -> float:
		for axle in AXLES:
			if absf(z - axle) <= ARCH + 0.0001:
				return WHEEL + sqrt(maxf(0.0, ARCH * ARCH - (z - axle) * (z - axle)))
		return SILL if z > AXLES[0] else 0.33
	var stops: Array[float] = [0.200, 0.30, 0.44, 0.588, 1.45, 1.70, 1.95, 2.40, 2.90, 3.233, 4.10, 4.30, 4.50, 4.70]
	for axle in AXLES:
		for i in 15:
			stops.append(axle - ARCH * cos(i * PI / 14.0))
	stops.sort()
	var rows: Array[PackedVector3Array] = []
	for j in 9:
		var row := PackedVector3Array()
		for z in stops:
			var from := maxf(low.call(z), BAND if z > AXLES[0] else 0.33)
			row.append(on.call(z, lerpf(from, Hatchback.at(EDGE, z), [0.0, 0.2, 0.4, 0.6, 0.76, 0.87, 0.95, 0.985, 1.0][j])))
		rows.append(row)
	_skin(rows, _paint, n)
	# Black along the bottom, between the wheels and behind them.
	for part: Array in [[1.301, 3.254], [3.946, 4.70]]:
		var strip: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array(), PackedVector3Array()]
		for i in 7:
			var z := lerpf(part[0], part[1], i / 6.0)
			for j in 3:
				var y: float = [BAND, 0.30, SILL][j]
				# Its ends follow the arches.
				var bend := sqrt(maxf(0.0, ARCH * ARCH - (y - WHEEL) * (y - WHEEL)))
				var end := AXLES[0] + bend if part[0] < 2.0 else AXLES[1] + bend
				var to := AXLES[1] - bend if part[0] < 2.0 else 4.68 - j * 0.09
				z = lerpf(end, to, i / 6.0)
				strip[j].append(on.call(z, y))
		_skin(strip, _black, n)
	# The lips of the arches, and black behind them.
	for axle in AXLES:
		var lip := PackedVector3Array()
		var back := PackedVector3Array()
		for i in 17:
			var a := (i - 1) * PI / 14.0
			var y := WHEEL + sin(a) * ARCH
			var z := axle - cos(a) * ARCH
			lip.append(on.call(z, maxf(y, 0.24), -0.003))
			back.append(Vector3(s * 0.50, maxf(y, 0.24), z))
		_seam(Array(lip), n, 0.009, _paint)
		var well: Array[PackedVector3Array] = [lip, back]
		_skin(well, _rubber, n, Vector3(s * 0.65, 1.5, axle), 0.5)
		_ws._box(Vector3(0.02, 0.50, 0.74), Vector3(s * 0.51, 0.45, axle), _rubber, n, 0.0)
		# The mudflap.
		_ws._box(Vector3(0.17, 0.22, 0.008), Vector3(s * 0.735, 0.235, axle + ARCH + 0.015), _rubber, n, 0.0).rotation.x = -0.12

	# The doors, as gaps. The rear one makes room for the wheel.
	for gap: Array in [[[1.612, 0.950], [1.615, 0.80], [1.618, 0.60], [1.620, BAND], [1.620, 0.27]], [[2.532, 0.955], [2.532, 0.80], [2.532, 0.60], [2.532, BAND], [2.532, 0.27]],
			[[3.372, 0.955], [3.366, 0.80], [3.350, 0.70], [3.318, 0.61], [3.262, 0.50]]]:
		_seam(gap.map(func(p: Array) -> Vector3: return on.call(p[0], p[1], 0.0)), n)
	# The strip along the side.
	for part: Array in [[0.345, 1.606], [1.624, 2.525], [2.539, 3.360], [3.374, 4.540]]:
		var strip: Array[PackedVector3Array] = []
		for q: Array in [[-0.016, -0.002], [-0.012, 0.011], [0.012, 0.011], [0.016, -0.002]]:
			var row := PackedVector3Array()
			for i in 7:
				var z := lerpf(part[0], part[1], clampf((i - 1) / 4.0, 0.0, 1.0))
				var out: float = q[1] if i > 0 and i < 6 else -0.002
				row.append(on.call(z, 0.782 + z * 0.0075 + q[0], out))
			strip.append(row)
		_skin(strip, _black, n, Vector3(0, 0.7, 2.4), 0.6)
	# The handles, and the lock of the front door.
	for z: float in [2.420, 3.262]:
		var at: Vector3 = on.call(z, 0.868)
		_ws._box(Vector3(0.014, 0.046, 0.152), at + Vector3(s * 0.003, 0, 0), _black, n, 0.004)
		_ws._box(Vector3(0.012, 0.020, 0.118), at + Vector3(s * 0.008, 0.004, 0), _chrome, n, 0.003)
	_ws._cylinder(0.012, 0.008, on.call(2.470, 0.735, 0.001), _chrome, n, -1.0, 8).rotation.z = PI * 0.5
	# The indicator on the wing is nearest the door, and the name in front of it.
	_ws._box(Vector3(0.010, 0.036, 0.062), on.call(1.540, 0.745, 0.003), _amber, n, 0.003)
	_letters(MAKER, on.call(1.395, 0.745, 0.004), 0.026, _chrome, n, 1.25).rotation.y = s * PI * 0.5
	if s > 0.0:
		# The flap over the fuel cap, and the grille above the strip.
		var flap := []
		for p: Array in [[-0.085, 0.07], [-0.07, 0.085], [0.07, 0.085], [0.085, 0.07], [0.085, -0.07], [0.07, -0.085], [-0.07, -0.085], [-0.085, -0.07], [-0.085, 0.07]]:
			flap.append(on.call(4.040 + p[0], 0.692 + p[1], -0.0010))
		_seam(flap, n, 0.0026)
		_ws._box(Vector3(0.012, 0.062, 0.155), on.call(4.440, 0.876, 0.0), _black, n, 0.003).rotation.y = 0.05
		# The aerial.
		var foot := Vector3(0.735, 0.925, 1.440)
		_ws._cylinder(0.014, 0.022, foot, _black, n, 0.009, 8)
		_ws._mesh(Shapes.tube([foot, foot + Vector3(-0.03, 0.78, 0.36)], 0.0024, 1, 3), _black, Vector3.ZERO, n)
	# The mirror.
	var shell := _ws._on(n, Vector3(s * 0.900, 1.005, 1.900), 0.0)
	_ws._mesh(Shapes.loft([[0.176, 0.104, 0.024, 0.030], [0.182, 0.110, 0.028, 0.018], [0.170, 0.096, 0.030, -0.030], [0.110, 0.060, 0.022, -0.055]]), _black, Vector3.ZERO, shell)
	_ws._box(Vector3(0.156, 0.084, 0.004), Vector3(0, 0, 0.030), _ws._mat(Color("6d7779"), GLOSS), shell, 0.0)
	_ws._box(Vector3(0.080, 0.050, 0.060), Vector3(s * 0.790, 0.985, 1.900), _black, n, 0.012)


## The three side windows in their black frame, and the body around them.
func _build_windows(s: float, n: Node3D) -> void:
	var on := func(z: float, y: float, sunk := 0.0) -> Vector3:
		return Vector3(s * (window_x(y) - sunk), y, z)
	var belt := func(z: float) -> Vector3:
		return Vector3(s * side_x(BELT, z), Hatchback.at(EDGE, z), z)
	const EACH := 8
	var foot := _tail_edge(s, BELT)
	var outer := Hatchback.line([_screen(s, 0.0), _screen(s, 1.0), _tail_edge(s, 1.372), foot, belt.call(1.55)], EACH, true)
	for i in EACH:
		outer[i] = _screen(s, float(i) / EACH)
		outer[EACH + i] = _eave(s, outer[EACH + i].z)
		outer[EACH * 3 + i] = belt.call(outer[EACH * 3 + i].z) if i else foot
	# The corners at the back of it are round.
	var frame := func(grow: float, sunk: float) -> PackedVector3Array:
		var low := 0.972 + grow
		var top := 1.352 - grow
		var loop := Hatchback.line([on.call(1.770 + grow * 1.8, low, sunk), on.call(2.085 + grow * 1.2, top, sunk), on.call(4.345 - grow, top, sunk), on.call(4.495 - grow, low, sunk), on.call(1.840 + grow * 1.8, low, sunk)], EACH, true)
		loop[EACH * 2] += Vector3(0, -0.016, -0.012)
		loop[EACH * 3] += Vector3(0, 0.014, -0.022)
		loop[EACH * 2 - 1].z = 4.345 - grow - 0.07
		loop[EACH * 3 + 1].z = 4.495 - grow - 0.09
		return loop
	var inner: PackedVector3Array = frame.call(0.0, 0.0)
	var middle := PackedVector3Array()
	for i in outer.size():
		middle.append(outer[i].lerp(inner[i], 0.55) + Vector3(s * 0.005, 0, 0))
	_band([outer, middle, inner], _ws._mat(RED), n)  # dull, or the moon shines along the post by the windscreen
	_band([inner, frame.call(0.012, -0.004), frame.call(0.030, 0.004), frame.call(0.032, 0.014)], _black, n)
	var within := PackedVector3Array()
	for p in outer:
		within.append(p + Vector3(s * -0.020, -0.010, 0.0))
	_band([frame.call(0.032, 0.016), within], _ws._mat(TRIM), n, Vector3(s * 3.0, 1.1, 2.6))
	var pane: Array[PackedVector3Array] = []
	for y: float in [0.990, 1.34]:
		var k := (y - 0.972) / 0.38
		pane.append(PackedVector3Array([on.call(lerpf(1.80, 2.10, k), y, 0.012), on.call(lerpf(4.49, 4.34, k), y, 0.012)]))
	_skin(pane, _pane, n)
	# The posts between them.
	for post: Array in [[2.462, 2.602, 2.462, 2.592], [3.255, 3.420, 3.165, 3.345]]:
		for q: Array in [[0.002, 1.0, _black], [0.030, -1.0, _ws._mat(TRIM)]]:
			var rows: Array[PackedVector3Array] = []
			for k: Array in [[0.0, q[0] + q[1] * 0.012], [0.05, q[0]], [0.95, q[0]], [1.0, q[0] + q[1] * 0.012]]:
				rows.append(PackedVector3Array([on.call(lerpf(post[0], post[1], k[0]), 0.985, k[1]), on.call(lerpf(post[2], post[3], k[0]), 1.340, k[1])]))
			_skin(rows, q[2], n, Vector3(0, 1.1, 2.4) if q[1] > 0.0 else Vector3(s * 3.0, 1.1, 2.4), 0.6)


## Where the side meets the back.
static func _tail_edge(s: float, y: float) -> Vector3:
	return _rear(s * (window_x(y) + 0.006 if y > BELT else side_x(y, 4.70)), y)


func _build_top(n: Node3D) -> void:
	# The bonnet, with a raised part in the middle that widens towards the windscreen.
	var rows: Array[PackedVector3Array] = []
	const ACROSS := [-1.0, -0.96, -0.9, -0.75, -0.62, -0.56, -0.44, -0.38, -0.2, 0.0, 0.2, 0.38, 0.44, 0.56, 0.62, 0.75, 0.9, 0.96, 1.0]
	for u: float in [0.0, 0.03, 0.18, 0.36, 0.54, 0.72, 0.88, 1.0]:
		var row := PackedVector3Array()
		for t: float in ACROSS:
			var z := lerpf(_lip(t).z, 1.390 + 0.16 * t * t, u)
			var y := lerpf(Hatchback.at(BONNET, z), Hatchback.at(EDGE, z), pow(absf(t), 3.0)) if u > 0.0 else _lip(t).y
			y += 0.011 * (1.0 - smoothstep(lerpf(0.40, 0.56, u), lerpf(0.46, 0.62, u), absf(t))) * smoothstep(0.0, 0.15, u)
			row.append(Vector3(t * side_x(Hatchback.at(EDGE, maxf(z, 0.2)), maxf(z, 0.2)), y, z))
		rows.append(row)
	_skin(rows, _paint, n, Vector3(0, 0.3, 2.0), 0.93)
	for s: int in [2, ACROSS.size() - 3]:
		_seam(range(8).map(func(j: int) -> Vector3: return rows[j][s] + Vector3(0, -0.001, 0)), n)
	_seam(Array(rows[-1].slice(2, -2)), n)
	# From there to the windscreen, with slots for the air.
	var cowl: Array[PackedVector3Array] = [rows[-1], PackedVector3Array()]
	for t: float in ACROSS:
		cowl[1].append(_screen(t, 0.0))
	_skin(cowl, _paint, n, Vector3(0, 0.3, 2.0))
	for s: float in [-1.0, 1.0]:
		for i in 9:
			var x := s * (0.20 + i * 0.026)
			_ws._box(Vector3(0.010, 0.003, 0.062), Vector3(x, 0.9625 - 0.012 * x * x, 1.462 + 0.22 * x * x), _rubber, n, 0.0).rotation.x = -0.09

	# The roof, folded down to its edges.
	var roof: Array[PackedVector3Array] = []
	for j in 10:
		var row := PackedVector3Array()
		for t: float in ROUND:
			var z := lerpf(_screen(t, 1.0).z - 0.008, _tail_edge(1.0, 1.372).z + 0.02 * (1.0 - t * t), j / 9.0)
			var edge := _eave(1.0, z)
			row.append(Vector3(t * edge.x, lerpf(Hatchback.at(ROOF, z), edge.y, pow(absf(t), 5.0)) if j else _screen(t, 1.0).y + 0.003, z))
		roof.append(row)
	_skin(roof, _paint, n, Vector3(0, 0.3, 2.4), 0.7)
	_skin([PackedVector3Array([Vector3(-0.63, 1.36, 2.04), Vector3(0.63, 1.36, 2.04)]), PackedVector3Array([Vector3(-0.64, 1.375, 4.42), Vector3(0.64, 1.375, 4.42)])] as Array[PackedVector3Array], _ws._mat(Color("8d8c86")), n, Vector3(0, 9, 3.0))
	for s: float in [-1.0, 1.0]:
		# The gutters, and the fittings at the back.
		_seam(range(7).map(func(i: int) -> Vector3: return _eave(s, lerpf(2.06, 4.44, i / 6.0)) + Vector3(s * 0.003, -0.004, 0)), n, 0.006, _black)
		_ws._box(Vector3(0.030, 0.018, 0.13), Vector3(s * 0.560, 1.424, 4.36), _black, n, 0.005)

	# The windscreen.
	var pane: Array[PackedVector3Array] = []
	for j in 4:
		pane.append(PackedVector3Array())
		for i in 11:
			pane[j].append(_screen(lerpf(-0.97, 0.97, i / 10.0), lerpf(0.03, 0.97, j / 3.0)) + Vector3(0, -0.005, 0.006))
	_skin(pane, _pane, n)
	var ring := func(edge: float, back := 0.0) -> PackedVector3Array:
		var out := PackedVector3Array()
		for c: Array in [[-1, 0, 1, 0], [1, 0, 1, 1], [1, 1, -1, 1], [-1, 1, -1, 0]]:
			for i in 6:
				var k := i / 6.0
				out.append(_screen(lerpf(c[0], c[2], k) * (1.0 - edge), clampf(lerpf(c[1], c[3], k), edge * 1.6, 1.0 - edge * 1.6)) + Vector3(0, 0, back))
		return out
	_band([ring.call(0.0), ring.call(0.045)], _black, n)
	_band([ring.call(0.0, 0.014), ring.call(0.045, 0.014)], _black, n, Vector3(0, 1.6, 0.6))
	# Both wipers turn at the end nearest the car's left, and lie towards its right.
	for x: float in [-0.52, 0.02]:
		var root := _screen(x / 0.742, 0.0) + Vector3(0, 0.004, -0.030)
		var tip := _screen((x + 0.34) / 0.735, 0.10) + Vector3(0, 0.016, -0.012)
		_ws._cylinder(0.015, 0.024, root, _black, n, 0.011, 8)
		_ws._mesh(Shapes.tube([root + Vector3(0, 0.012, 0), tip], 0.0070, 1, 4), _black, Vector3.ZERO, n)
		_seam(range(4).map(func(i: int) -> Vector3: return _screen((x + lerpf(0.10, 0.60, i / 3.0)) / 0.735, 0.085) + Vector3(0, 0.006, -0.006)), n, 0.0065, _black)


func _build_front(n: Node3D) -> void:
	const OUT := Vector3(0, 0, -1)
	var rows: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array(), PackedVector3Array()]
	for i in 13:
		var t := i / 12.0 * 2.0 - 1.0
		rows[0].append(_face(t * side_x(0.50, 0.2), 0.50))
		rows[1].append(_face(t * side_x(0.70, 0.2), 0.70))
		rows[2].append(_lip(t))
	_skin(rows, _paint, n)
	# The grille: upright bars in a bright frame, with a badge on them.
	_edge(Rect2(-0.345, 0.560, 0.690, 0.228), 0.014, OUT * 0.022, n)
	_block(_face, Rect2(-0.331, 0.573, 0.662, 0.202), OUT * 0.012, _rubber, n)
	for i in 23:
		_ws._box(Vector3(0.008, 0.200, 0.010), _face((i - 11) * 0.0285, 0.674) + OUT * 0.020, _black, n, 0.0).rotation.x = 0.10
	_edge(Rect2(-0.036, 0.638, 0.072, 0.072), 0.006, OUT * 0.036, n)
	_block(_face, Rect2(-0.030, 0.644, 0.060, 0.060), OUT * 0.034, _black, n)
	var glass := _ws._mat(Color("949d9d"), GLOSS)
	var deep := _ws._mat(Color("858e8e"), GLOSS)
	var bright := _ws._mat(Color("a2abaa"), GLOSS)
	for s: float in [-1.0, 1.0]:
		var span := func(a: float, b: float, y: float, high: float) -> Rect2:
			return Rect2(minf(s * a, s * b), y, b - a, high)
		_block(_face, span.call(0.349, 0.692, 0.566, 0.220), OUT * 0.012, _chrome, n)
		_block(_face, span.call(0.356, 0.685, 0.574, 0.204), OUT * 0.018, glass, n)
		# A round reflector behind ribbed glass.
		for part: Array in [[0.094, bright], [0.074, _ws._mat(Color("b2bab7"), GLOSS)], [0.020, glass]]:
			var place := func(q: Vector2) -> Vector3:
				return _face(s * 0.515 + (0.5 - q.x) * 2.0 * part[0], 0.676 + (0.5 - q.y) * 2.0 * part[0]) + OUT * (0.0200 - part[0] * 0.01)
			_ws._mesh(Shapes.printed(place, Vector2i(6, 6), Rect2(), true), part[1], Vector3.ZERO, n)
		for i in 13:
			_ws._box(Vector3(0.0022, 0.196, 0.002), _face(s * (0.374 + i * 0.0245), 0.676) + OUT * 0.0205, deep, n, 0.0).rotation.x = 0.10
		# Its own little wiper.
		_ws._mesh(Shapes.tube([_face(s * 0.40, 0.566) + OUT * 0.030, _face(s * 0.60, 0.584) + OUT * 0.030], 0.006, 1, 4), _black, Vector3.ZERO, n)
		# Round the corner: clear above, and amber below.
		for part: Array in [[0.676, 0.782, glass], [0.570, 0.674, _amber]]:
			var corner: Array[PackedVector3Array] = []
			for k: Array in [[part[0], -0.004], [part[0] + 0.002, 0.010], [part[1] - 0.002, 0.010], [part[1], -0.004]]:
				var row := PackedVector3Array()
				row.append(_face(s * 0.697, k[0]) + OUT * -0.004)
				row.append(_face(s * 0.698, k[0]) + OUT * k[1])
				row.append(_face(s * 0.770, k[0]) + OUT * k[1])
				row.append(Vector3(s * (side_x(k[0], 0.22) + k[1] * 0.6), k[0], 0.205))
				row.append(Vector3(s * (side_x(k[0], 0.28) + k[1]), k[0], 0.250))
				row.append(Vector3(s * (side_x(k[0], 0.33) + k[1]), k[0], 0.318))
				row.append(Vector3(s * (side_x(k[0], 0.33) - 0.004), k[0], 0.320))
				corner.append(row)
			_skin(corner, part[2], n, Vector3(0, 0.7, 2.4), 0.6)

	_wrap(NOSE, [[-0.090, 0.388], [-0.012, 0.392], [-0.002, 0.408], [0.0, 0.500], [-0.008, 0.522], [-0.024, 0.546], [-0.150, 0.560]], _black, n)
	_wrap(NOSE, [[-0.120, 0.250], [-0.075, 0.256], [-0.050, 0.400]], _paint, n)
	_ws._box(Vector3(0.500, 0.090, 0.024), Vector3(0, 0.462, -0.008), _ws._mat(Color("cfcfc6")), n, 0.0)
	_build_plate(Vector3(0, 0.462, -0.022), Vector3(0, PI, 0), n)


func _build_back(n: Node3D) -> void:
	const OUT := Vector3(0, 0, 1)
	var rows: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array(), PackedVector3Array()]
	for t in ROUND:
		for j in 3:
			var y: float = [0.50, 0.75, 0.925][j]
			rows[j].append(_rear(t * side_x(y, 4.70), y))
	_skin(rows, _paint, n)
	# Around the window, which has round corners.
	var ring := func(across: float, low: float, top: float, turn := 0.0, sunk := 0.0) -> PackedVector3Array:
		var out := PackedVector3Array()
		for c: Array in [[-1, 0, 1, 0], [1, 0, 1, 1], [1, 1, -1, 1], [-1, 1, -1, 0]]:
			for i in ROUND.size() - 1:
				var k := ROUND[i] * 0.5 + 0.5
				if across > 0.0 and i in [1, 7]:
					k = 0.055 if i == 1 else 0.945  # further from the corner, for a rounder one
				var a := lerpf(c[0], c[2], k)
				var b := lerpf(c[1], c[3], k)
				var p: Vector3
				if across == 0.0:
					var y := lerpf(low, top, b)
					p = _tail_edge(a, y) if absf(a) == 1.0 else _rear(a * absf(_tail_edge(1.0, y).x), y)
					if b == 1.0:
						p.y = lerpf(1.432, 1.372, pow(absf(a), 5.0))
						p = _rear(p.x, p.y)
						p.z = _tail_edge(1.0, 1.372).z + 0.02 * (1.0 - a * a)
				else:
					p = _rear(a * across * lerpf(1.0, 0.93, b), lerpf(low, top, b))
					if k == 0.0:
						p = _rear(p.x - signf(a) * turn, p.y + (turn if b == 0.0 else -turn))
				out.append(p - OUT * sunk)
		return out
	_band([ring.call(0.0, 0.925, 1.372), ring.call(0.590, 0.955, 1.378, 0.016)], _paint, n)
	var rim: PackedVector3Array = ring.call(0.590, 0.955, 1.378, 0.016)
	_band([rim, ring.call(0.570, 0.972, 1.361, 0.016, 0.004), ring.call(0.566, 0.976, 1.357, 0.016, 0.018)], _black, n)
	_seam(Array(rim) + [rim[0]], n, 0.006, _chrome)
	_band([ring.call(0.566, 0.976, 1.357, 0.016, 0.022), ring.call(0.0, 0.925, 1.372, 0.0, 0.022)], _ws._mat(TRIM), n, Vector3(0, 1.1, 6.0))
	var pane: Array[PackedVector3Array] = []
	for y: float in [0.970, 1.365]:
		pane.append(PackedVector3Array())
		for i in 5:
			pane[-1].append(_rear((i / 4.0 * 2.0 - 1.0) * lerpf(0.575, 0.535, (y - 0.97) / 0.395), y) - OUT * 0.014)
	_skin(pane, _pane, n)
	# The gap around the tailgate.
	var gap := []
	for y: float in [1.375, 1.20, 0.93, 0.75, 0.625]:
		gap.append(_rear(-0.640, y))
	for x: float in [-0.35, 0.0, 0.35]:
		gap.append(_rear(x, 0.622))
	for y: float in [0.625, 0.75, 0.93, 1.20, 1.375]:
		gap.append(_rear(0.640, y))
	_seam(gap, n)
	# The wiper, the handle and the lock.
	var root := _rear(0.0, 0.945) + OUT * 0.012
	_ws._box(Vector3(0.046, 0.030, 0.030), root, _black, n, 0.008)
	_ws._mesh(Shapes.tube([root + OUT * 0.012, _rear(-0.30, 0.990) + OUT * 0.016], 0.007, 1, 4), _black, Vector3.ZERO, n)
	_seam([_rear(-0.08, 0.982) + OUT * 0.008, _rear(-0.50, 0.992) + OUT * 0.008], n, 0.006, _black)
	_block(_rear, Rect2(-0.180, 0.714, 0.360, 0.030), OUT * 0.022, _black, n)
	_ws._cylinder(0.013, 0.010, _rear(0.225, 0.729), _chrome, n, -1.0, 8).rotation.x = PI * 0.5
	const LEAN := -0.277
	_build_plate(_rear(0.0, 0.832) + OUT * 0.008, Vector3(LEAN, 0, 0), n)
	_block(_rear, Rect2(-0.270, 0.892, 0.540, 0.016), OUT * 0.026, _black, n)
	_letters(MAKER, _rear(-0.505, 0.672) + OUT * 0.005, 0.034, _chrome, n, 1.25).rotation.x = LEAN
	_letters(MODEL, _rear(0.490, 0.672) + OUT * 0.005, 0.030, _chrome, n, 1.1).rotation.x = LEAN

	# The lamps go round the corner: red, clear, amber and red.
	var red := _ws._mat(Color("7a1b1c"), GLOSS)
	var clear := _ws._mat(Color("a7a5a0"), GLOSS)
	for s: float in [-1.0, 1.0]:
		for part: Array in [[0.618, 0.932, 0.004, _black], [0.840, 0.926, 0.013, red], [0.786, 0.837, 0.013, clear], [0.713, 0.783, 0.013, _amber], [0.624, 0.710, 0.013, red]]:
			var lamp: Array[PackedVector3Array] = []
			for k: Array in [[part[0], -0.003], [part[0] + 0.002, part[2]], [part[1] - 0.002, part[2]], [part[1], -0.003]]:
				var row := PackedVector3Array()
				var y: float = k[0]
				var end := _rear(0.8, y).z
				var x := side_x(y, 4.70)
				row.append(_rear(s * 0.656, y) - OUT * 0.004)
				row.append(_rear(s * 0.658, y) + OUT * k[1])
				row.append(_rear(s * 0.765, y) + OUT * k[1])
				row.append(Vector3(s * (x + k[1] * 0.6), y, end + k[1] * 0.3))
				row.append(Vector3(s * (x + 0.002 + k[1]), y, end - 0.045))
				row.append(Vector3(s * (side_x(y, 4.60) + k[1]), y, end - 0.108))
				row.append(Vector3(s * (side_x(y, 4.60) - 0.004), y, end - 0.110))
				lamp.append(row)
			_skin(lamp, part[3], n, Vector3(0, 0.7, 2.4), 0.6)

	_wrap(TAIL, [[-0.150, 0.436], [-0.012, 0.440], [-0.002, 0.456], [0.0, 0.545], [-0.008, 0.568], [-0.024, 0.592], [-0.150, 0.606]], _black, n)
	_ws._box(Vector3(1.46, 0.16, 0.10), Vector3(0, 0.38, 4.58), _rubber, n, 0.03)
	# The end of the exhaust, on the left.
	_ws._mesh(Shapes.turned([[0.020, 0.004], [0.022, 0.30], [0.026, 0.30], [0.026, 0.0], [0.020, 0.0]], 12), _ws._mat(Color("4b443d")), Vector3(-0.50, 0.275, 4.775), n).rotation.x = -PI * 0.5
	_build_rust(n)


## What rust has got hold of: it runs down from the window, and sits along the lower edge of the tailgate.
func _build_rust(n: Node3D) -> void:
	var white := _ws._mat(Color.WHITE, GLOSS)
	var dice := RandomNumberGenerator.new()
	dice.seed = 88
	# Drops with a solid head and a tail that fades into the paint. [x, y, how wide, how long, which way]
	var spots: Array[Array] = []
	for x: float in [-0.55, -0.51, -0.43, -0.32, -0.29, 0.31, 0.36, 0.47, 0.52, 0.55]:
		spots.append([x, 0.9515, dice.randf_range(0.030, 0.060), dice.randf_range(0.010, 0.018), -1.0])
		spots.append([x + 0.01, 0.9515, dice.randf_range(0.005, 0.013), dice.randf_range(0.030, 0.090), -1.0])
	for i in 14:
		spots.append([dice.randf_range(-0.61, 0.61), 0.624, dice.randf_range(0.014, 0.045), dice.randf_range(0.010, 0.026), 1.0])
	for x: float in [-0.262, 0.262]:
		spots.append([x, 0.790, 0.012, 0.070, -1.0])
	for spot in spots:
		var verts := PackedVector3Array()
		var colors := PackedColorArray()
		var wide: float = spot[2]
		var rim: Array[Vector2] = []
		for p: Vector2 in [Vector2(-1, 0), Vector2(-0.8, 0.45), Vector2(-0.25, 0.8), Vector2(0.1, 1.0), Vector2(0.4, 0.7), Vector2(0.85, 0.4), Vector2(1, 0)]:
			rim.append(Vector2(spot[0] + p.x * wide * dice.randf_range(0.8, 1.2), spot[1] + spot[4] * p.y * spot[3]))
		var middle := Vector2(spot[0], spot[1] + spot[4] * spot[3] * 0.12)
		for i in rim.size() - 1:
			var three := [middle, rim[i], rim[i + 1]] if spot[4] > 0.0 else [middle, rim[i + 1], rim[i]]
			for q: Vector2 in three:
				verts.append(_rear(q.x, q.y) + Vector3(0, 0, 0.0022))
				colors.append(RUST if q == middle else RED.lerp(RUST, 0.8 if absf(q.y - spot[1]) < 0.001 else 0.0))
		var normals := PackedVector3Array()
		normals.resize(verts.size())
		normals.fill(Vector3(0, 0.274, 0.962))
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = verts
		arrays[Mesh.ARRAY_NORMAL] = normals
		arrays[Mesh.ARRAY_COLOR] = colors
		_ws._mesh(arrays, white, Vector3.ZERO, n)


## White, for a private car. The sticker says that the tax has been paid: yellow with 95, from the summer of 1994.
func _build_plate(where: Vector3, turn: Vector3, n: Node3D) -> void:
	var p := _ws._on(n, where)
	p.rotation = turn
	var ink := _ws._mat(Color("17181a"))
	for s: float in [-1.0, 1.0]:
		_ws._box(Vector3(0.520, 0.004, 0.003), Vector3(0, s * 0.053, 0), ink, p, 0.0)
		_ws._box(Vector3(0.004, 0.102, 0.003), Vector3(s * 0.258, 0, 0), ink, p, 0.0)
	_ws._box(Vector3(0.512, 0.102, 0.003), Vector3(0, 0, 0.0006), _ws._mat(Color("cfcfc6")), p, 0.0)
	for i in PLATE.length():
		if PLATE[i] != " ":
			_letters(PLATE[i], Vector3(-0.213 + i * 0.0575 + (0.024 if i > 1 else 0.0) - (0.020 if i > 2 else 0.0), 0, 0.0028), 0.072, ink, p, 0.92)
	_ws._box(Vector3(0.022, 0.050, 0.001), Vector3(-0.094, 0, 0.0026), _ws._mat(Color("cfa62c")), p, 0.0)
	_letters("95", Vector3(-0.094, 0, 0.0036), 0.013, ink, p)


func _build_wheel(where: Vector3, s: float, n: Node3D) -> void:
	var w := _ws._on(n, where)
	w.rotation.z = -s * PI * 0.5
	var steel := _ws._mat(Color("6d6c66"), 0.6)
	# Y is outwards. The tyre bulges a little over the rim.
	_ws._mesh(Shapes.turned([[0.180, -0.08], [0.262, -0.092], [0.296, -0.074], [WHEEL, -0.045], [WHEEL, 0.045], [0.296, 0.074], [0.262, 0.092], [0.215, 0.090], [0.182, 0.074]], 26), _rubber, Vector3.ZERO, w)
	_ws._mesh(Shapes.turned([[0.155, 0.018], [0.176, 0.066], [0.188, 0.078], [0.184, 0.080], [0.172, 0.068], [0.156, 0.030], [0.122, 0.040], [0.108, 0.052], [0.090, 0.050], [0.076, 0.030], [0.040, 0.030], [0.036, 0.052], [0.0, 0.054]].slice(3), 24), steel, Vector3.ZERO, w)
	for i in 5:
		var a := (i + 0.25) * TAU / 5.0
		# Five long slots near the edge, and five bolts.
		var slot := _ws._on(w, Vector3(cos(a) * 0.139, 0.0385, sin(a) * 0.139), -a)
		slot.rotation.z = -0.28
		_ws._box(Vector3(0.032, 0.004, 0.084), Vector3.ZERO, _rubber, slot, 0.001)
		_ws._cylinder(0.009, 0.016, Vector3(cos(a + 0.63) * 0.057, 0.038, sin(a + 0.63) * 0.057), _ws._mat(Color("4d3a2c")), w, -1.0, 6)


# --- what you see through the glass ---

func _build_inside(n: Node3D) -> void:
	var trim := _ws._mat(TRIM)
	var cloth := _ws._mat(CLOTH)
	var dark := _ws._mat(CLOTH.darkened(0.35))
	# The floor and the doors. Under the floor and in front it is dark, should you see in past the wheels.
	_ws._box(Vector3(1.00, 0.26, 4.00), Vector3(0, 0.37, 2.50), _rubber, n, 0.0)
	_ws._box(Vector3(1.50, 0.16, 1.55), Vector3(0, 0.36, 2.275), _rubber, n, 0.0)
	_ws._box(Vector3(1.10, 0.34, 1.10), Vector3(0, 0.62, 0.90), _rubber, n, 0.0)
	_ws._box(Vector3(1.36, 0.06, 1.16), Vector3(0, 0.600, 4.06), trim, n, 0.0)
	for s: float in [-1.0, 1.0]:
		_ws._box(Vector3(0.03, 0.49, 1.46), Vector3(s * 0.760, 0.700, 2.48), dark, n, 0.0)
		_ws._box(Vector3(0.03, 0.27, 1.32), Vector3(s * 0.765, 0.820, 3.87), dark, n, 0.0)
		_ws._box(Vector3(0.27, 0.02, 0.84), Vector3(s * 0.640, 0.692, AXLES[1]), trim, n, 0.0)
	# The dashboard, with a hump over the instruments, and the wheel.
	_ws._mesh(Shapes.loft([[1.40, 0.26, 0.04, 1.62, 0.80], [1.46, 0.32, 0.04, 1.90, 0.82], [1.46, 0.22, 0.04, 2.00, 0.80]]), trim, Vector3.ZERO, n)
	_ws._box(Vector3(0.46, 0.05, 0.20), Vector3(-0.36, 0.995, 1.90), trim, n, 0.02)
	_ws._box(Vector3(0.22, 0.40, 0.70), Vector3(0, 0.60, 2.20), trim, n, 0.0)
	var wheel := _ws._stand(Vector3(-0.36, 0.905, 2.14), Vector3(0, 0.50, 0.86), Vector3.RIGHT, n)
	var hoop := []
	for i in 17:
		hoop.append(Vector3(cos(i * TAU / 16.0), 0, sin(i * TAU / 16.0)) * 0.190)
	_ws._mesh(Shapes.tube(hoop, 0.013, 1, 5), _black, Vector3.ZERO, wheel)
	_ws._box(Vector3(0.36, 0.022, 0.075), Vector3(0, -0.012, 0.01), _black, wheel, 0.0)
	_ws._mesh(Shapes.tube([Vector3(0, 0, 0), Vector3(0, -0.22, 0)], 0.03, 1, 6), _black, Vector3.ZERO, wheel)
	# The seats in front, each with a head restraint.
	for x: float in [-0.36, 0.36]:
		_ws._box(Vector3(0.50, 0.16, 0.50), Vector3(x, 0.560, 2.46), cloth, n, 0.045)
		var back := _ws._on(n, Vector3(x, 0.60, 2.72))
		back.rotation.x = 0.24
		_ws._box(Vector3(0.50, 0.56, 0.11), Vector3(0, 0.24, 0), cloth, back, 0.045)
		_ws._box(Vector3(0.26, 0.17, 0.08), Vector3(0, 0.62, -0.01), dark, back, 0.035)
		_ws._box(Vector3(0.12, 0.10, 0.02), Vector3(0, 0.52, 0), _black, back, 0.0)
	# The rear one, and the dog guard behind it.
	_ws._box(Vector3(1.34, 0.16, 0.40), Vector3(0, 0.560, 3.08), cloth, n, 0.045)
	var bench := _ws._on(n, Vector3(0, 0.60, 3.46))
	bench.rotation.x = 0.22
	_ws._box(Vector3(1.34, 0.38, 0.11), Vector3(0, 0.24, 0), cloth, bench, 0.045)
	const GUARD := Rect2(-0.60, 0.975, 1.20, 0.375)
	var at := func(p: Vector2) -> Vector3:
		return Vector3(p.x * lerpf(1.08, 1.0, (p.y - GUARD.position.y) / GUARD.size.y), p.y, 3.60)
	for i in 4:
		var c := [GUARD.position, Vector2(GUARD.end.x, GUARD.position.y), GUARD.end, Vector2(GUARD.position.x, GUARD.end.y)]
		_seam([at.call(c[i]), at.call(c[(i + 1) % 4])], n, 0.007, _black)
	for i in range(1, 16):
		var x := GUARD.position.x + i * 0.075
		_ws._mesh(Shapes.tube([at.call(Vector2(x, GUARD.position.y)), at.call(Vector2(x, GUARD.end.y))], 0.0022, 1, 3), _black, Vector3.ZERO, n)
	for i in range(1, 5):
		var y := GUARD.position.y + i * 0.075
		_ws._mesh(Shapes.tube([at.call(Vector2(GUARD.position.x, y)), at.call(Vector2(GUARD.end.x, y))], 0.0022, 1, 3), _black, Vector3.ZERO, n)
	# Winter tyres, for next week.
	for tyre: Array in [[Vector3(0.30, 0.715, 4.02), 0.0], [Vector3(0.27, 0.885, 4.05), 0.5]]:
		_ws._mesh(Shapes.turned([[0.180, -0.075], [0.265, -0.085], [0.300, -0.060], [0.300, 0.060], [0.265, 0.085], [0.180, 0.075], [0.180, -0.075]], 18), _rubber, tyre[0], n).rotation.y = tyre[1]
