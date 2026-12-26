class_name TerrainCar
extends RefCounted
## A Japanese four-wheel drive from 1985, long and with three doors, registered as a van: two seats, and room
## for things behind them. What the real one is like is in reference/props/terrain_car/README.md.
##
## The two doors in front and the two at the back are parts of their own, which swing() opens. All of it is
## plain colours, lettering too: ruin.gd can't move pictures along with the ground.
##
## Its nose is at +Z, and the origin is on the ground in the middle of its length. The parts are placed as
## you see them from the driver's seat: x to the right, y up, and z backwards from the tip of the front bumper.

const LONG := 4.38
const AXLES: Array[float] = [0.755, 3.405]
const TRACK := 1.385
const WHEEL := 0.345   ## The radius of a tyre with the car on it.
const BAND := 0.655    ## Below this it is grey,
const SILL := 0.430    ## down to here.
const BELT := 1.150    ## The lower edge of the windows,
const EAVE := 1.668    ## and where the roof begins.
const DOOR := [1.345, 2.405]  ## From the hinges of a front door to its lock.
const SPLIT := 0.22    ## Where the doors at the back meet: the left one is twice as wide.
const GLOSS := 0.5     ## Duller than on a new car, or the moon would shine in it like a lamp.
const PAINT := Color("bdb5a2")
const GREY := Color("4b5050")
const BLACK := Color("222426")
const RUBBER := Color("141517")
const RIM := Color("b5b1a4")
const CHROME := Color("a0a4a3")
const AMBER := Color("b0641a")
const SEAT := Color("7b6150")
const TRIM := Color("4a3d33")
const MAKER := "HOKURA"
const MODEL := "STRIDER"
const PLATE := ["ZH", "41786"]

## How wide each door can open, in radians.
const OPEN := {"left": 1.15, "right": 1.15, "back left": 1.75, "back right": 1.75}

## The edge of the arches, and of the flares around them, by how far behind the axle.
const ARCHES := [
	[[-0.450, 0.440], [-0.392, 0.622], [-0.345, 0.755], [-0.263, 0.808], [0.0, 0.815], [0.254, 0.808], [0.312, 0.751], [0.395, 0.599], [0.480, 0.400]],
	[[-0.425, 0.400], [-0.364, 0.599], [-0.282, 0.735], [-0.188, 0.788], [0.05, 0.795], [0.300, 0.788], [0.352, 0.735], [0.400, 0.599], [0.440, 0.400]]]
const FLARES := [
	[[-0.520, 0.700], [-0.416, 0.834], [-0.345, 0.900], [-0.275, 0.923], [0.277, 0.923], [0.336, 0.875], [0.418, 0.720], [0.460, 0.693]],
	[[-0.425, 0.693], [-0.385, 0.720], [-0.317, 0.850], [-0.260, 0.888], [0.350, 0.888], [0.410, 0.845], [0.470, 0.716], [0.510, 0.693]]]
## The heights of the line along the side, of the edge above it, and of the middle of the bonnet and the roof.
const CREASE := [[0.14, 0.955], [0.60, 1.000], [1.30, 1.026], [4.25, 1.026]]
const EDGE := [[0.14, 0.972], [0.375, 1.030], [0.61, 1.075], [0.845, 1.112], [1.08, 1.140], [1.30, BELT], [4.25, BELT]]
const BONNET := [[0.10, 0.978], [0.375, 1.052], [0.61, 1.097], [0.845, 1.137], [1.08, 1.170], [1.26, 1.190]]
const ROOF := [[1.70, 1.700], [1.80, 1.738], [2.00, 1.772], [2.50, 1.793], [3.30, 1.800], [3.90, 1.786], [4.04, 1.766], [4.09, 1.735]]
## How much further in it is towards the ends.
const ENDS := [[0.14, 0.036], [0.30, 0.012], [0.60, 0.0], [3.70, 0.0], [4.10, 0.008], [4.25, 0.022]]
const TAIL := [[0.42, 4.222], [0.62, 4.242], [1.00, 4.247], [BELT, 4.236], [1.67, 4.056]]
## Where the points are across the front, the back and the roof, from -1 to 1.
const ROUND: Array[float] = [-1.0, -0.985, -0.95, -0.88, -0.74, -0.5, -0.25, 0.0, 0.25, 0.5, 0.74, 0.88, 0.95, 0.985, 1.0]
const INSIDE := Vector3(0, 0.8, 2.4)

var doors := {}  ## The four in OPEN, each turning about its hinges.

var _ws: Workshop
var _paint: Material
var _grey: Material
var _black: Material
var _rubber: Material
var _chrome: Material
var _amber: Material
var _trim: Material
var _seat: Material
var _pane: StandardMaterial3D


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(root: Node3D) -> void:
	_paint = _ws._mat(PAINT, GLOSS)
	_grey = _ws._mat(GREY, 0.6)
	_black = _ws._mat(BLACK, 0.6)
	_rubber = _ws._mat(RUBBER)
	_chrome = _ws._mat(CHROME, GLOSS)
	_amber = _ws._mat(AMBER, GLOSS)
	_trim = _ws._mat(TRIM)
	_seat = _ws._mat(SEAT, 0.6)
	_pane = StandardMaterial3D.new()
	_pane.albedo_color = Color(0.09, 0.11, 0.11, 0.45)
	_pane.roughness = 0.1
	_ws._share(_pane)
	_pane.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var n := _ws._on(root, Vector3(0, 0, LONG * 0.5), PI)
	for s: float in [-1.0, 1.0]:
		_build_side(s, n)
		_build_quarter(s, n)
		_build_door(s, _hang("left" if s < 0.0 else "right", Vector3(s * 0.770, 0, DOOR[0]), n))
		for axle in AXLES:
			_build_wheel(Vector3(s * TRACK * 0.5, WHEEL, axle), s, n)
	_build_top(n)
	_build_front(n)
	_build_back(n)
	_build_gate(-1.0, _hang("back left", Vector3(-0.665, 0, 4.235), n))
	_build_gate(1.0, _hang("back right", Vector3(0.665, 0, 4.235), n))
	_build_inside(n)
	_build_underside(n)


## Opens one of the doors in OPEN, from 0 for shut to 1.
func swing(door: String, part: float) -> void:
	var way := 1.0 if door in ["right", "back right"] else -1.0
	(doors[door] as Node3D).rotation.y = way * OPEN[door] * part


## A door that turns about `hinge`. What is built on what this returns is placed as on the rest of the car.
func _hang(door: String, hinge: Vector3, n: Node3D) -> Node3D:
	var leaf := _ws._on(n, hinge)
	_ws._moving.append(leaf)
	doors[door] = leaf
	return _ws._on(leaf, -hinge)


# --- the shape of the body ---

## How high the flare is, or the ledge between the flares.
static func ledge(z: float) -> float:
	var i := 0 if z < 2.0 else 1
	return Hatchback.at(FLARES[i], z - AXLES[i])


## How low the body goes: to the edge of an arch, or not at all.
static func arch(z: float) -> float:
	for i in 2:
		var d := z - AXLES[i]
		if d >= ARCHES[i][0][0] and d <= ARCHES[i][-1][0]:
			return Hatchback.at(ARCHES[i], d)
	return 0.0


## How far from an axle the edge of its arch is at a height, in front of it (-1) or behind it (1).
static func _arch_end(i: int, y: float, way: float) -> float:
	var d := 0.0
	while d < 0.5 and Hatchback.at(ARCHES[i], way * d) > y:
		d += 0.004
	return AXLES[i] + way * d


## Beside the windows, where it leans in.
static func window_x(y: float) -> float:
	return lerpf(0.757, 0.675, (y - BELT) / (EAVE - BELT))


## The same below them.
static func side_x(y: float, z: float) -> float:
	var up := y - ledge(z)
	var x := 0.0
	if up < 0.004:
		x = Hatchback.at([[-0.30, 0.788], [-0.12, 0.806], [-0.045, 0.812], [-0.030, 0.821], [-0.004, 0.824], [0.004, 0.818]], up)
	else:
		x = Hatchback.at([[0.004, 0.818], [0.022, 0.801], [0.06, 0.800], [0.30, 0.797]], up)
	var over := y - Hatchback.at(CREASE, z)
	if over > -0.004:
		x = minf(x, Hatchback.at([[-0.004, 0.797], [0.006, 0.789], [0.10, 0.776], [0.124, 0.768]], over))
	return x - Hatchback.at(ENDS, z)


## A place on the back, which leans forward from the windows up.
static func _rear(x: float, y: float) -> Vector3:
	return Vector3(x, y, Hatchback.at(TAIL, y) - 0.045 * pow(absf(x) / 0.80, 4.0))


## Half as wide as the opening for the doors there.
static func _gap(y: float) -> float:
	return 0.665 if y <= BELT else lerpf(0.665, 0.610, (y - BELT) / 0.505)


## A place on the front, over the bumper.
static func _face(x: float, y: float) -> Vector3:
	return Vector3(x, y, 0.110 + 0.030 * pow(absf(x) / 0.80, 4.0) + (0.95 - y) * -0.02)


## A place on the windscreen, from -1 to 1 across and 0 to 1 up.
static func _screen(k: float, up: float) -> Vector3:
	var low := Vector3(k * 0.722, 1.196 - 0.030 * k * k, 1.290 + 0.070 * k * k)
	var high := Vector3(k * 0.655, 1.694 - 0.026 * k * k, 1.700 + 0.065 * k * k)
	return low.lerp(high, up) + Vector3(0, 0.008, -0.010) * sin(up * PI)


## The edge of the bonnet over the lamps, from -1 to 1 across.
static func _lip(t: float) -> Vector3:
	var at := _face(t * 0.732, 0.960)
	return Vector3(at.x, lerpf(0.966, 0.962, t * t), at.z - 0.006)


## How far up along the front edge of the door's window frame, from 0 to 1.
static func _post(s: float, up: float) -> Vector3:
	var y := lerpf(BELT, EAVE, up)
	return Vector3(s * window_x(y), y, lerpf(DOOR[0] + 0.012, 1.745, up))


func _skin(rows: Array[PackedVector3Array], m: Material, n: Node3D, inside := INSIDE, crisp := 0.85) -> void:
	_ws._mesh(Hatchback.skin(rows, inside, crisp), m, Vector3.ZERO, n)


func _band(loops: Array, m: Material, n: Node3D, inside := INSIDE, crisp := 0.7) -> void:
	_ws._mesh(Hatchback.band(loops, inside, crisp), m, Vector3.ZERO, n)


## A gap between two panels, or a thin moulding: it is half sunk.
func _seam(points: Array, n: Node3D, r := 0.003, m: Material = null) -> void:
	_ws._mesh(Shapes.tube(points, r, 1, 4), m if m else _rubber, Vector3.ZERO, n)


## A block on the front or the back, or on a side. `from` gives a place on it for two numbers, and `out` is the way out of it.
func _block(from: Callable, r: Rect2, out: Vector3, m: Material, n: Node3D, across := 2) -> void:
	var low := PackedVector3Array()
	var high := PackedVector3Array()
	for i in across + 1:
		var x := lerpf(r.position.x, r.end.x, float(i) / across)
		low.append(from.call(x, r.position.y) + out)
		high.append(from.call(x, r.end.y) + out)
	var near := high.duplicate()
	near.reverse()
	near = low + near
	var far := PackedVector3Array()
	for p in near:
		far.append(p - out - out.normalized() * 0.006)
	var c := r.get_center()
	var inside: Vector3 = from.call(c.x, c.y) - out
	_band([near, far], m, n, inside, 0.5)
	_skin([low, high] as Array[PackedVector3Array], m, n, inside, 0.5)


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


# --- the sides ---

## Where the points of a panel are from front to back, with those of the arches among them.
static func _stops(from: float, to: float) -> Array[float]:
	var out: Array[float] = [from, to]
	for i in 2:
		for list: Array in [ARCHES[i], FLARES[i]]:
			for q: Array in list:
				out.append(AXLES[i] + q[0])
		for k in range(-7, 8):
			out.append(AXLES[i] + k * 0.055)
	for z: float in [0.18, 0.24, 1.7, 2.05, 2.6, 2.8, 4.0, 4.1, 4.18]:
		out.append(z)
	out = out.filter(func(z: float) -> bool: return z >= from and z <= to)
	out.sort()
	var clear: Array[float] = []
	for z in out:
		if clear.is_empty() or z - clear[-1] > 0.006 or z == to:
			clear.append(z)
	return clear


## Behind the rear wheel, how far back it goes depends on how far up, to meet the back.
static func _lean(y: float, z: float) -> float:
	return z if z < 4.0 else lerpf(4.0, _rear(0.775, y).z, (z - 4.0) / 0.235)


## Part of the painted side. Above the ledge there are rows at the line along it, too.
func _panel(s: float, from: float, to: float, n: Node3D) -> void:
	var rows: Array[PackedVector3Array] = []
	for j in 12:
		rows.append(PackedVector3Array())
	for z in _stops(from, to):
		var f := ledge(z)
		var c := Hatchback.at(CREASE, z)
		var e := Hatchback.at(EDGE, z)
		var low := maxf(arch(z), BAND)
		var up := [low, lerpf(low, f, 0.5), f - 0.004, f + 0.004, f + 0.022, lerpf(f + 0.022, c, 0.5), c - 0.005, c + 0.006, lerpf(c, e, 0.6), e - 0.004, e, e]
		for j in 12:
			var y: float = up[j]
			var x := side_x(y, z)
			if j == 11 and z > 1.33:
				x = window_x(BELT) - 0.002
			rows[j].append(Vector3(s * x, y, _lean(y, z)))
	_skin(rows, _paint, n)


## Part of the grey along the bottom. Its ends are given for each height, as they may follow an arch.
func _strip(s: float, from: Callable, to: Callable, low: float, n: Node3D) -> void:
	var rows: Array[PackedVector3Array] = []
	for j in 5:
		var y := lerpf(BAND, low, j / 4.0)
		var row := PackedVector3Array()
		for i in 7:
			var z := lerpf(from.call(y), to.call(y), i / 6.0)
			row.append(Vector3(s * (0.812 - 0.030 * j / 4.0 - Hatchback.at(ENDS, z)), y, _lean(y, z)))
		rows.append(row)
	_skin(rows, _grey, n)


func _build_side(s: float, n: Node3D) -> void:
	_panel(s, 0.145, DOOR[0] - 0.007, n)
	_panel(s, DOOR[1] + 0.007, 4.235, n)
	var at := func(z: float) -> Callable: return func(_y: float) -> float: return z
	var by := func(i: int, way: float) -> Callable: return func(y: float) -> float: return _arch_end(i, y, way)
	_strip(s, at.call(0.146), by.call(0, -1.0), 0.470, n)
	_strip(s, by.call(0, 1.0), at.call(DOOR[0] - 0.007), SILL, n)
	_strip(s, at.call(DOOR[1] + 0.007), by.call(1, -1.0), SILL, n)
	_strip(s, by.call(1, 1.0), at.call(4.235), 0.450, n)
	# The sill, and what is behind the gaps around the door.
	_ws._box(Vector3(0.10, 0.072, 1.80), Vector3(s * 0.738, 0.394, 2.095), _black, n, 0.008)
	for z: float in [DOOR[0] - 0.030, DOOR[1] + 0.030]:
		_ws._box(Vector3(0.085, 0.72, 0.056), Vector3(s * 0.714, 0.790, z), _black, n, 0.0)
	# The wells of the wheels.
	for i in 2:
		var lip := PackedVector3Array()
		var back := PackedVector3Array()
		var edge: Array[Vector3] = []
		var begin: float = ARCHES[i][0][0]
		for k in 29:
			var d := lerpf(begin, ARCHES[i][-1][0], k / 28.0)
			var y := Hatchback.at(ARCHES[i], d)
			var z := AXLES[i] + d
			var x := side_x(y, z) - 0.004 if y > BAND else 0.808 - 0.030 * (BAND - y) / (BAND - SILL) - Hatchback.at(ENDS, z)
			lip.append(Vector3(s * x, y, z))
			back.append(Vector3(s * 0.46, y, z))
			if y > BAND:
				edge.append(lip[-1])
		_seam(edge, n, 0.006, _paint)
		_skin([lip, back] as Array[PackedVector3Array], _rubber, n, Vector3(s * 0.62, 1.6, AXLES[i]), 0.5)
		_ws._box(Vector3(0.02, 0.52, 0.90), Vector3(s * 0.47, 0.60, AXLES[i]), _rubber, n, 0.0)
	# The indicator on the wing.
	_ws._box(Vector3(0.018, 0.046, 0.088), Vector3(s * 0.800, 0.890, 1.225), _black, n, 0.004)
	_ws._box(Vector3(0.018, 0.036, 0.078), Vector3(s * 0.804, 0.890, 1.225), _amber, n, 0.005)
	if s < 0.0:
		# The aerial, along the post by the windscreen.
		var foot := _screen(-1.0, 0.12) + Vector3(-0.012, 0.0, 0.0)
		_seam([foot, _screen(-1.0, 0.95) + Vector3(-0.010, 0.004, -0.006), _screen(-1.0, 0.95) + Vector3(-0.012, 0.25, 0.19)], n, 0.0028, _black)
		for up: float in [0.14, 0.62]:
			_ws._box(Vector3(0.018, 0.020, 0.020), _screen(-1.0, up) + Vector3(-0.006, 0, 0), _black, n, 0.004)
	else:
		# The flap over the fuel cap.
		var flap := []
		for p: Array in [[-0.075, 0.065], [-0.065, 0.075], [0.065, 0.075], [0.075, 0.065], [0.075, -0.065], [0.065, -0.075], [-0.065, -0.075], [-0.075, -0.065], [-0.075, 0.065]]:
			flap.append(Vector3(side_x(0.920 + p[1], 3.96), 0.920 + p[1], 3.96 + p[0]))
		_seam(flap, n, 0.0026)


## A loop of straight lines in the plane of the windows, through places given as [z, y].
static func _loop(s: float, corners: Array, sunk := 0.0) -> PackedVector3Array:
	return Hatchback.line(corners.map(func(p: Array) -> Vector3: return Vector3(s * (window_x(p[1]) - sunk), p[1], p[0])), 6, true)


## A window with black rubber round it, in a loop of four places.
func _glaze(s: float, corners: Array, n: Node3D) -> void:
	var c := Vector2.ZERO
	for p: Array in corners:
		c += Vector2(p[0], p[1]) / corners.size()
	var closer := func(by: float) -> Array:
		return corners.map(func(p: Array) -> Array: return [p[0] - signf(p[0] - c.x) * by * (1.0 if absf(p[0] - c.x) > 0.1 else 0.0), p[1] - signf(p[1] - c.y) * by])
	_band([_loop(s, corners), _loop(s, closer.call(0.006), -0.005), _loop(s, closer.call(0.022), -0.003), _loop(s, closer.call(0.026), 0.012)], _black, n)
	_band([_loop(s, closer.call(0.026), 0.014), _loop(s, closer.call(-0.010), 0.028)], _trim, n, Vector3(s * 3.0, 1.4, c.x))
	var glass := _loop(s, closer.call(0.018), 0.008)
	_skin([PackedVector3Array([glass[0], glass[18]]), PackedVector3Array([glass[6], glass[12]])] as Array[PackedVector3Array], _pane, n)


## The body beside and behind the doors, up to the roof, and the long window.
func _build_quarter(s: float, n: Node3D) -> void:
	var from: float = DOOR[1] - 0.024
	var corner := func(y: float) -> float: return _rear(window_x(y), y).z
	const WINDOW := [[2.600, 1.158], [2.600, 1.650], [3.955, 1.650], [4.090, 1.158]]
	var outer := Hatchback.line([Vector3(from, BELT, 0), Vector3(from, EAVE, 0), Vector3(corner.call(EAVE), EAVE, 0), Vector3(corner.call(BELT), BELT, 0)], 6, true)
	for i in outer.size():
		var y := outer[i].y
		outer[i] = Vector3(s * window_x(y), y, corner.call(y) if i >= 12 and i <= 18 else outer[i].x)
	_band([outer, _loop(s, WINDOW)], _paint, n)
	_glaze(s, WINDOW, n)
	var within := _loop(s, [[from, BELT], [from, EAVE], [corner.call(EAVE), EAVE], [corner.call(BELT), BELT]], 0.034)
	_band([_loop(s, WINDOW, 0.030), within], _trim, n, Vector3(s * 3.0, 1.4, 3.2))
	# The post between its two panes, which slide, and the catch.
	for q: Array in [[-0.002, _black], [0.016, _trim]]:
		var post: Array[PackedVector3Array] = []
		for z: float in [3.288, 3.312]:
			post.append(PackedVector3Array([Vector3(s * (window_x(1.18) - q[0]), 1.18, z), Vector3(s * (window_x(1.63) - q[0]), 1.63, z)]))
		_skin(post, q[1], n, INSIDE if q[1] == _black else Vector3(s * 3.0, 1.4, 3.3))
	_ws._box(Vector3(0.016, 0.055, 0.022), Vector3(s * (window_x(1.32) + 0.004), 1.320, 2.655), _black, n, 0.004)
	# The two hollows in the post behind the door.
	var deep := _ws._mat(PAINT.darkened(0.28), GLOSS)
	for y: float in [1.283, 1.527]:
		var hollow: Array[PackedVector3Array] = []
		for z: float in [2.520, 2.562]:
			hollow.append(PackedVector3Array([Vector3(s * (window_x(y - 0.112) + 0.0015), y - 0.112, z), Vector3(s * (window_x(y + 0.112) + 0.0015), y + 0.112, z)]))
		_skin(hollow, deep, n)
		_seam([hollow[0][0], hollow[0][1], hollow[1][1], hollow[1][0], hollow[0][0]], n, 0.0035, _paint)
	_letters("4WD", Vector3(s * (window_x(1.19) + 0.003), 1.190, 2.450), 0.026, _black, n, 1.2).rotation = Vector3(0, s * PI * 0.5, 0)
	# The post in front of the door.
	var rows: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array(), PackedVector3Array()]
	for i in 9:
		var a := _screen(s, i / 8.0)
		var b := _post(s, i / 8.0) + Vector3(0, 0, -0.005)
		rows[0].append(a)
		rows[1].append(a.lerp(b, 0.5) + Vector3(s * 0.006, 0, 0))
		rows[2].append(b)
	_skin(rows, _ws._mat(PAINT), n)  # dull, or the moon shines along it
	for row in rows:
		for i in 9:
			row[i] += Vector3(s * -0.022, 0, 0.004)
	_skin(rows, _trim, n, Vector3(s * 3.0, 1.4, 0.8))


func _build_door(s: float, n: Node3D) -> void:
	_panel(s, DOOR[0], DOOR[1], n)
	_strip(s, func(_y: float) -> float: return DOOR[0], func(_y: float) -> float: return DOOR[1], SILL, n)
	# Its edges, and the lining.
	var rim := PackedVector3Array()
	var inner := PackedVector3Array()
	const UP := [SILL, 0.55, BAND, 0.690, 0.715, 0.85, 1.021, 1.032, 1.10, BELT]
	for z: float in DOOR:
		for i in UP.size():
			var y: float = UP[i] if z == DOOR[0] else UP[-1 - i]
			rim.append(Vector3(s * (side_x(y, z) if y > 0.65 else 0.812 - 0.030 * (BAND - y) / (BAND - SILL)), y, z))
			inner.append(Vector3(s * 0.736, y, z))
	_band([rim, inner], _paint, n, Vector3(s * 0.77, 0.79, 1.875))
	_ws._box(Vector3(0.024, BELT - SILL, DOOR[1] - DOOR[0]), Vector3(s * 0.729, (BELT + SILL) * 0.5, 1.875), _seat, n, 0.0)
	_ws._box(Vector3(0.012, 0.24, 0.94), Vector3(s * 0.713, 0.590, 1.875), _trim, n, 0.004)
	_ws._box(Vector3(0.050, 0.040, 0.30), Vector3(s * 0.700, 0.900, 1.985), _trim, n, 0.012)
	_ws._box(Vector3(0.014, 0.036, 0.085), Vector3(s * 0.712, 1.040, 1.720), _black, n, 0.004)
	_ws._mesh(Shapes.tube([Vector3(s * 0.712, 0.800, 1.640), Vector3(s * 0.690, 0.800, 1.640), Vector3(s * 0.686, 0.735, 1.700)], 0.008, 1, 5), _black, Vector3.ZERO, n)
	# The frame round the window, with the small pane in front.
	const WINDOW := [[1.448, 1.168], [1.775, 1.636], [2.336, 1.636], [2.336, 1.168]]
	var top: float = DOOR[1] - 0.030
	var outer := _loop(s, [[DOOR[0] + 0.012, BELT], [1.745, EAVE - 0.008], [top, EAVE - 0.008], [top, BELT]])
	_band([outer, _loop(s, WINDOW)], _paint, n)
	_band([outer, _loop(s, [[DOOR[0] + 0.012, BELT], [1.745, EAVE - 0.008], [top, EAVE - 0.008], [top, BELT]], 0.030)], _paint, n, Vector3(s * 0.70, 1.4, 1.95))
	_band([_loop(s, WINDOW, 0.029), _loop(s, [[DOOR[0] + 0.012, BELT], [1.745, EAVE - 0.008], [top, EAVE - 0.008], [top, BELT]], 0.030)], _trim, n, Vector3(s * 3.0, 1.4, 1.95))
	_glaze(s, WINDOW, n)
	_ws._rod(Vector3(s * (window_x(1.17) + 0.001), 1.170, 1.742), Vector3(s * (window_x(1.60) + 0.001), 1.600, 1.752), 0.011, _black, n)
	# The handle and the lock.
	_ws._box(Vector3(0.022, 0.044, 0.130), Vector3(s * 0.797, 1.046, 2.258), _black, n, 0.007)
	_ws._cylinder(0.016, 0.010, Vector3(s * 0.801, 0.928, 2.300), _chrome, n, -1.0, 10).rotation.z = PI * 0.5
	# The mirror.
	_ws._box(Vector3(0.060, 0.065, 0.075), Vector3(s * 0.802, 1.095, 1.760), _black, n, 0.012)
	_ws._mesh(Shapes.tube([Vector3(s * 0.825, 1.100, 1.760), Vector3(s * 0.875, 1.125, 1.755), Vector3(s * 0.885, 1.170, 1.755)], 0.014, 2, 6), _black, Vector3.ZERO, n)
	var shell := _ws._on(n, Vector3(s * 0.898, 1.255, 1.760))
	_ws._mesh(Shapes.loft([[0.146, 0.196, 0.026, 0.026], [0.152, 0.202, 0.030, 0.014], [0.146, 0.196, 0.034, -0.022], [0.104, 0.150, 0.034, -0.044]]), _black, Vector3.ZERO, shell)
	_ws._box(Vector3(0.128, 0.178, 0.003), Vector3(0, 0, 0.0265), _ws._mat(Color("6d7779"), GLOSS), shell, 0.0)


# --- the top ---

func _build_top(n: Node3D) -> void:
	# The wings run up beside the bonnet, which has a raised part in the middle.
	const ACROSS := [-1.0, -0.955, -0.95, -0.85, -0.70, -0.60, -0.55, -0.40, -0.2, 0.0, 0.2, 0.40, 0.55, 0.60, 0.70, 0.85, 0.95, 0.955, 1.0]
	var rows: Array[PackedVector3Array] = []
	for u: float in [0.0, 0.02, 0.06, 0.15, 0.28, 0.42, 0.56, 0.70, 0.84, 1.0]:
		var row := PackedVector3Array()
		for t: float in ACROSS:
			var tip := _lip(t)
			var z := lerpf(tip.z, 1.235 + 0.075 * t * t, u)
			var side := maxf(z, 0.145)
			var x := t * side_x(Hatchback.at(EDGE, side), side)
			var y := lerpf(Hatchback.at(BONNET, z), Hatchback.at(EDGE, side), pow(absf(t), 9.0)) if u > 0.0 else tip.y
			var raised := lerpf(0.66, 0.50, u)
			y += 0.012 * (1.0 - smoothstep(raised - 0.01, raised + 0.03, absf(t))) * smoothstep(0.02, 0.20, u)
			row.append(Vector3(x, y, z))
		rows.append(row)
	_skin(rows, _paint, n, Vector3(0, 0.3, 2.0), 0.93)
	for i: int in [2, ACROSS.size() - 3]:
		_seam(range(1, 10).map(func(j: int) -> Vector3: return rows[j][i] + Vector3(0, -0.001, 0)), n)
	_seam(Array(rows[-1].slice(2, -2)), n)
	var cowl: Array[PackedVector3Array] = [rows[-1], PackedVector3Array()]
	for t: float in ACROSS:
		cowl[1].append(_screen(t, 0.0))
	_skin(cowl, _paint, n, Vector3(0, 0.3, 2.0))
	for s: float in [-1.0, 1.0]:
		for i in 11:
			var x := s * (0.075 + i * 0.024)
			_ws._box(Vector3(0.011, 0.006, 0.016), Vector3(x, 1.2015 - 0.02 * x * x, 1.222 + 0.05 * x * x), _rubber, n, 0.0)

	# The roof. It has broad ribs along it, and hangs a little out over the sides.
	var roof: Array[PackedVector3Array] = []
	const ALONG := [0.0, 0.03, 0.10, 0.22, 0.40, 0.60, 0.80, 0.92, 0.975, 1.0]
	const RIBS := [-1.0, -0.99, -0.97, -0.93, -0.86, -0.74, -0.70, -0.44, -0.40, -0.16, -0.12, 0.12, 0.16, 0.40, 0.44, 0.70, 0.74, 0.86, 0.93, 0.97, 0.99, 1.0]
	for j in ALONG.size():
		var u: float = ALONG[j]
		var row := PackedVector3Array()
		for i in RIBS.size():
			var t: float = RIBS[i]
			var front := _screen(t, 1.0)
			var z := lerpf(front.z - 0.010, 4.090 - 0.030 * pow(absf(t), 4.0), u)
			var round := pow(maxf(0.0, 1.0 - pow(absf(t), 8.0)), 0.55)
			var y := lerpf(EAVE + 0.006, Hatchback.at(ROOF, z), round) if j else front.y + 0.004
			if i in [6, 7, 10, 11, 14, 15]:
				y += 0.008 * smoothstep(0.05, 0.18, u) * (1.0 - smoothstep(0.88, 0.96, u))
			row.append(Vector3(t * lerpf(0.660, 0.686, clampf(u / 0.10, 0.0, 1.0)), y, z))
		roof.append(row)
	var end := PackedVector3Array()
	for p in roof[-1]:
		end.append(Vector3(p.x * 0.985, EAVE - 0.002, p.z - 0.020))
	roof.append(end)
	_skin(roof, _paint, n, Vector3(0, 0.3, 2.4), 0.7)
	_skin([PackedVector3Array([Vector3(-0.66, 1.655, 1.76), Vector3(0.66, 1.655, 1.76)]), PackedVector3Array([Vector3(-0.66, 1.655, 4.03), Vector3(0.66, 1.655, 4.03)])] as Array[PackedVector3Array], _ws._mat(Color("8d8778")), n, Vector3(0, 9, 3.0))
	for s: float in [-1.0, 1.0]:
		_seam(range(8).map(func(i: int) -> Vector3: return Vector3(s * 0.686, EAVE + 0.004, lerpf(1.80, 4.05, i / 7.0))), n, 0.006, _paint)

	# The windscreen, in black rubber.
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
				out.append(_screen(lerpf(c[0], c[2], k) * (1.0 - edge), clampf(lerpf(c[1], c[3], k), edge * 1.5, 1.0 - edge * 1.5)) + Vector3(0, 0, back))
		return out
	_band([ring.call(0.0), ring.call(0.045)], _black, n)
	_band([ring.call(0.0, 0.014), ring.call(0.045, 0.014)], _black, n, Vector3(0, 1.8, 0.3))
	# Both wipers turn at the end nearest the car's left, and lie towards its right.
	for x: float in [-0.56, -0.02]:
		var root := _screen(x / 0.722, 0.0) + Vector3(0, 0.004, -0.030)
		var tip := _screen((x + 0.32) / 0.715, 0.09) + Vector3(0, 0.016, -0.012)
		_ws._cylinder(0.016, 0.026, root, _black, n, 0.011, 8)
		_ws._mesh(Shapes.tube([root + Vector3(0, 0.012, 0), tip], 0.0070, 1, 4), _black, Vector3.ZERO, n)
		_seam(range(4).map(func(i: int) -> Vector3: return _screen((x + lerpf(0.08, 0.54, i / 3.0)) / 0.715, 0.075) + Vector3(0, 0.006, -0.006)), n, 0.0065, _black)


# --- the front ---

func _build_front(n: Node3D) -> void:
	const OUT := Vector3(0, 0, -1)
	var rows: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array(), PackedVector3Array(), PackedVector3Array()]
	for t in ROUND:
		for j in 3:
			var y: float = [0.560, 0.720, 0.950][j]
			rows[j].append(_face(t * side_x(maxf(y, 0.72), 0.145), y))
		rows[3].append(_lip(t))
	_skin(rows, _paint, n)
	# The black panel with the grille in it. The maker's name is on the right of that, as you look at it.
	_block(_face, Rect2(-0.664, 0.722, 1.328, 0.226), OUT * 0.008, _black, n, 6)
	_block(_face, Rect2(-0.402, 0.752, 0.804, 0.166), OUT * 0.010, _rubber, n, 4)
	for i in 25:
		_ws._box(Vector3(0.013, 0.170, 0.018), _face((i - 12) * 0.0322, 0.835) + OUT * 0.012, _black, n, 0.0)
	_letters(MAKER, _face(-0.300, 0.770) + OUT * 0.023, 0.020, _chrome, n, 1.3).rotation.y = PI
	var glass := _ws._mat(Color("949d9d"), GLOSS)
	var bright := _ws._mat(Color("b2bab7"), GLOSS)
	for s: float in [-1.0, 1.0]:
		# A round lamp in a black ring.
		var lamp := _ws._stand(_face(s * 0.523, 0.836) + OUT * 0.006, OUT, Vector3.RIGHT, n)
		_ws._mesh(Shapes.turned([[0.106, 0.0], [0.104, 0.012], [0.094, 0.012], [0.088, 0.002]], 28), _black, Vector3.ZERO, lamp)
		_ws._mesh(Shapes.turned([[0.090, 0.002], [0.084, 0.007], [0.050, 0.013], [0.026, 0.015]], 28), glass, Vector3.ZERO, lamp)
		_ws._mesh(Shapes.turned([[0.027, 0.0148], [0.0, 0.0158]], 16), bright, Vector3.ZERO, lamp)
		for i in 9:
			var x := (i - 4) * 0.018
			var h := sqrt(0.080 * 0.080 - x * x)
			_ws._box(Vector3(0.0022, 0.0022, h * 2.0), Vector3(x, 0.0155 - x * x * 1.3 - 0.001, 0), bright, lamp, 0.0)
		_ws._box(Vector3(0.012, 0.150, 0.006), _face(s * 0.644, 0.836) + OUT * 0.008, _rubber, n, 0.0)
		# Round the corner: amber above, and clear below. On the side it is all amber.
		for part: Array in [[0.716, 0.954, 0.004, _black, 0.0], [0.808, 0.948, 0.014, _amber, 0.004], [0.722, 0.805, 0.014, glass, 0.004]]:
			var corner: Array[PackedVector3Array] = []
			for k: Array in [[part[0], -0.004], [part[0] + 0.002, part[2]], [part[1] - 0.002, part[2]], [part[1], -0.004]]:
				var row := PackedVector3Array()
				var y: float = k[0]
				var o: float = k[1]
				var sx := side_x(0.86, 0.17)
				row.append(_face(s * (0.668 + part[4]), y) + OUT * -0.004)
				row.append(_face(s * (0.669 + part[4]), y) + OUT * o)
				row.append(_face(s * 0.745, y) + OUT * o)
				row.append(Vector3(s * (sx - 0.004 + o * 0.7), y, 0.150 - o * 0.6))
				row.append(Vector3(s * (sx + o), y, 0.172))
				if part[3] != glass:
					row.append(Vector3(s * (side_x(0.86, 0.22) + o), y, 0.226 - part[4]))
					row.append(Vector3(s * (side_x(0.86, 0.22) - 0.004), y, 0.228 - part[4]))
				else:
					row.append(Vector3(s * (sx + o), y, 0.174))
					row.append(Vector3(s * (sx - 0.004), y, 0.176))
				corner.append(row)
			_skin(corner, part[3], n, INSIDE, 0.6)
		_block(func(z: float, y: float) -> Vector3: return Vector3(s * side_x(0.86, z), y, z), Rect2(0.178, 0.722, 0.043, 0.083), Vector3(s * 0.014, 0, 0), _amber, n)
		# The slots under it.
		_block(_face, Rect2(-0.395 if s < 0.0 else 0.040, 0.632, 0.355, 0.046), OUT * 0.001, _rubber, n)
	# The bumper: a flat bar, with a cap at each end.
	_ws._mesh(Shapes.loft([[1.54, 0.120, 0.004, 0.085], [1.54, 0.150, 0.010, 0.070], [1.54, 0.150, 0.010, 0.018], [1.54, 0.130, 0.008, 0.008]]), _black, Vector3(0, 0.550, 0), n)
	_ws._box(Vector3(1.50, 0.006, 0.004), Vector3(0, 0.512, 0.006), _rubber, n, 0.0)
	for s: float in [-1.0, 1.0]:
		_ws._box(Vector3(0.115, 0.166, 0.245), Vector3(s * 0.780, 0.550, 0.1245), _black, n, 0.022)
	_build_plate(Vector3(0, 0.550, 0.002), false, PI, n)


# --- the back ---

func _build_back(n: Node3D) -> void:
	# Between the sides and the doors, from the bumper to the roof.
	for s: float in [-1.0, 1.0]:
		var rows: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array(), PackedVector3Array(), PackedVector3Array()]
		for y: float in [0.45, 0.60, BAND, 0.70, 0.90, 1.021, 1.032, BELT, 1.151, 1.40, EAVE]:
			var x := window_x(y) if y > BELT else side_x(y, 4.235) if y > 0.65 else side_x(BAND, 4.235)
			var gap := _gap(y) + 0.005
			rows[0].append(Vector3(s * x, y, _rear(minf(x, 0.775), y).z))
			rows[1].append(_rear(s * lerpf(gap, x, 0.5), y))
			rows[2].append(_rear(s * gap, y))
			rows[3].append(_rear(s * gap, y) + Vector3(0, 0, -0.050))
		_skin(rows, _paint, n)
		# The lamps go round the corner: amber, red and clear.
		for part: Array in [[0.728, 1.038, 0.004, _black], [0.938, 1.031, 0.013, _amber], [0.782, 0.935, 0.013, _ws._mat(Color("74191b"), GLOSS)], [0.735, 0.779, 0.013, _ws._mat(Color("a7a5a0"), GLOSS)]]:
			var lamp: Array[PackedVector3Array] = []
			for k: Array in [[part[0], -0.003], [part[0] + 0.002, part[2]], [part[1] - 0.002, part[2]], [part[1], -0.003]]:
				var y: float = k[0]
				var o: float = k[1]
				var x := side_x(0.86, 4.235)
				var z := _rear(0.775, y).z
				var row := PackedVector3Array()
				row.append(_rear(s * 0.676, y) + Vector3(0, 0, -0.004))
				row.append(_rear(s * 0.678, y) + Vector3(0, 0, o))
				row.append(_rear(s * (x - 0.022), y) + Vector3(0, 0, o))
				row.append(Vector3(s * (x + o * 0.7), y, z + o * 0.3))
				row.append(Vector3(s * (x + 0.003 + o), y, z - 0.030))
				row.append(Vector3(s * (side_x(0.86, 4.17) + o), y, z - 0.062))
				row.append(Vector3(s * (side_x(0.86, 4.17) - 0.004), y, z - 0.064))
				lamp.append(row)
			_skin(lamp, part[3], n, INSIDE, 0.6)
	# Under the doors, and over them.
	for part: Array in [[0.450, 0.637], [1.660, EAVE]]:
		var rows: Array[PackedVector3Array] = []
		for q: Array in [[part[0], 0.0], [part[1], 0.0], [part[1], -0.060]] if part[0] < 1.0 else [[part[1], 0.0], [part[0], 0.0], [part[0], -0.060]]:
			var row := PackedVector3Array()
			for t: float in [-1.0, -0.6, 0.0, 0.6, 1.0]:
				row.append(_rear(t * (_gap(q[0]) + 0.006), q[0]) + Vector3(0, 0, q[1]))
			rows.append(row)
		_skin(rows, _paint, n, Vector3(0, part[0] - 0.4 if part[0] < 1.0 else 2.2, 3.4), 0.7)
	# The bumper.
	_ws._mesh(Shapes.loft([[1.40, 0.130, 0.008, 4.380], [1.40, 0.150, 0.010, 4.368], [1.40, 0.150, 0.010, 4.262], [1.40, 0.120, 0.004, 4.252]]), _black, Vector3(0, 0.540, 0), n)
	for s: float in [-1.0, 1.0]:
		_ws._box(Vector3(0.175, 0.166, 0.300), Vector3(s * 0.742, 0.540, 4.229), _black, n, 0.022)


## One of the doors at the back. The left one is twice as wide, and carries the spare wheel.
func _build_gate(hs: float, n: Node3D) -> void:
	const OUT := Vector3(0, 0, 1)
	# Across it: 0 at the hinges, and 1 where the two meet.
	var at := func(k: float, y: float, o := 0.0) -> Vector3:
		return _rear(lerpf(hs * _gap(y), SPLIT + hs * 0.003, k), y) + OUT * o
	var rows: Array[PackedVector3Array] = []
	const UP := [[0.645, 0.002], [0.690, 0.006], [0.698, 0.0], [0.85, 0.0], [1.021, 0.0], [1.032, -0.004], [BELT, -0.004]]
	for q: Array in UP:
		var row := PackedVector3Array()
		for i in 7:
			row.append(at.call(i / 6.0, q[0], q[1]))
		rows.append(row)
	_skin(rows, _paint, n)
	# The window, in a wide black frame.
	var loop := func(edge: float, o: float) -> PackedVector3Array:
		var corners: Array[Vector3] = []
		for c: Array in [[0.0, 1.0, BELT], [0.0, -1.0, 1.655], [1.0, -1.0, 1.655], [1.0, 1.0, BELT]]:
			var y: float = c[2] + c[1] * edge
			var p: Vector3 = at.call(c[0], y, o)
			corners.append(_rear(p.x + (edge if c[0] == 1.0 else -edge) * hs, y) + OUT * o)
		var out := Hatchback.line(corners, 6, true)
		for i in out.size():  # it bends along with the back
			out[i].z = _rear(out[i].x, out[i].y).z + o
		return out
	_band([loop.call(0.0, -0.004), loop.call(0.006, 0.006), loop.call(0.036, 0.004), loop.call(0.040, -0.012)], _black, n)
	_band([loop.call(0.0, -0.004), loop.call(0.0, -0.034)], _paint, n, _rear(lerpf(hs * 0.64, SPLIT, 0.5), 1.4))
	_band([loop.call(0.040, -0.014), loop.call(0.0, -0.034)], _trim, n, Vector3(0, 1.4, 6.0))
	var glass: PackedVector3Array = loop.call(0.036, -0.006)
	var pane: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array()]
	for i in 7:
		pane[0].append(glass[(24 - i) % 24])
		pane[1].append(glass[6 + i])
	_skin(pane, _pane, n)
	# Its edges and lining.
	var rim := PackedVector3Array()
	var inner := PackedVector3Array()
	for i in UP.size() * 2:
		var q: Array = UP[i] if i < UP.size() else UP[UP.size() * 2 - 1 - i]
		var p: Vector3 = at.call(0.0 if i < UP.size() else 1.0, q[0], q[1])
		rim.append(p)
		inner.append(Vector3(p.x, p.y, 4.185))
	var middle := lerpf(hs * 0.665, SPLIT, 0.5)
	_band([rim, inner], _paint, n, Vector3(middle, 0.9, 4.21))
	var wide := absf(hs * 0.665 - SPLIT)
	_ws._box(Vector3(wide, BELT - 0.645, 0.020), Vector3(middle, (BELT + 0.645) * 0.5, 4.180), _seat, n, 0.0)
	for y: float in [0.690, 1.090]:
		_ws._box(Vector3(0.050, 0.060, 0.014), at.call(0.0, y, 0.006) + Vector3(-hs * 0.012, 0, 0), _paint, n, 0.004)
		_ws._cylinder(0.009, 0.066, at.call(0.0, y, 0.014), _paint, n, -1.0, 8)
	if hs > 0.0:
		# The number, with a lamp over it, and the name of the car.
		_ws._box(Vector3(0.150, 0.034, 0.044), _rear(0.440, 0.992) + OUT * 0.018, _black, n, 0.008)
		_build_plate(_rear(0.440, 0.860) + OUT * 0.006, true, 0.0, n)
		_letters(MODEL, _rear(0.440, 0.725) + OUT * 0.004, 0.026, _black, n, 1.2)
		return
	_ws._box(Vector3(0.105, 0.042, 0.026), _rear(SPLIT - 0.068, 1.070) + OUT * 0.008, _black, n, 0.007)
	_ws._cylinder(0.014, 0.010, _rear(SPLIT - 0.060, 0.930) + OUT * 0.002, _chrome, n, -1.0, 10).rotation.x = PI * 0.5
	# The spare wheel, in a cover with the name on it.
	var spare := _ws._stand(Vector3(-0.130, 1.010, 4.262), OUT, Vector3.RIGHT, n)
	_ws._mesh(Shapes.turned([[0.200, 0.0], [0.330, 0.012], [0.352, 0.040], [0.358, 0.100], [0.350, 0.165], [0.334, 0.192], [0.310, 0.202], [0.0, 0.206]], 36), _ws._mat(Color("1d1e20"), 0.7), Vector3.ZERO, spare)
	_ws._cylinder(0.10, 0.05, Vector3(-0.130, 1.010, 4.250), _black, n, -1.0, 12).rotation.x = PI * 0.5
	var white := _ws._mat(Color("a9a698"), 0.7)
	_ws._mesh(Shapes.turned([[0.205, 0.2045], [0.0, 0.2085]], 36), white, Vector3.ZERO, spare)
	var face := _ws._on(n, Vector3(-0.130, 1.010, 4.262 + 0.2095))
	for word: Array in [[MAKER, 1.0], [MODEL, -1.0]]:
		var s: String = word[0]
		for i in s.length():
			var a: float = (i - (s.length() - 1) * 0.5) * 0.245
			var turned := Vector3(sin(a), cos(a) * word[1], 0) * 0.258
			_letters(s[i], turned + Vector3(0, 0, -0.0015), 0.054, white, face, 1.05).rotation.z = -a * word[1]
	# On it, mountains.
	var dark := _ws._mat(Color("1d1e20"), 0.7)
	for peak: Array in [[-0.055, 0.105, 0.105], [0.065, 0.060, 0.090]]:
		var hill: Array[PackedVector3Array] = [PackedVector3Array([Vector3(peak[0], peak[1], 0.001), Vector3(peak[0] + 0.001, peak[1], 0.001)]),
			PackedVector3Array([Vector3(peak[0] - peak[2], -0.075, 0.002), Vector3(peak[0] + peak[2], -0.075, 0.002)])]
		_skin(hill, dark, face, Vector3(0, 0, -1))


## Green, for a van with one row of seats. The one at the back is in two lines. The sticker says that the tax has
## been paid: yellow with 95, from the summer of 1994.
func _build_plate(where: Vector3, square: bool, turn: float, n: Node3D) -> void:
	var p := _ws._on(n, where, turn)
	var ink := _ws._mat(Color("17181a"))
	var size := Vector2(0.280, 0.200) if square else Vector2(0.520, 0.110)
	_ws._box(Vector3(size.x, size.y, 0.006), Vector3.ZERO, ink, p, 0.0)
	_ws._box(Vector3(size.x - 0.008, size.y - 0.008, 0.003), Vector3(0, 0, 0.0030), _ws._mat(Color("4f7d52")), p, 0.0)
	const H := 0.070
	var put := func(s: String, x: float, y: float, step: float) -> void:
		for i in s.length():
			_letters(s[i], Vector3(x + i * step, y, 0.0055), H, ink, p, 0.92)
	if square:
		put.call(PLATE[0], -0.095, 0.047, 0.062)
		put.call(PLATE[1], -0.104, -0.047, 0.052)
	else:
		put.call(PLATE[0], -0.213, 0.0, 0.0575)
		put.call(PLATE[1], -0.054, 0.0, 0.0575)
	var at := Vector3(0.060, 0.047, 0.0050) if square else Vector3(-0.108, 0, 0.0050)
	_ws._box(Vector3(0.022, 0.050, 0.001), at, _ws._mat(Color("cfa62c")), p, 0.0)
	_letters("95", at + Vector3(0, 0, 0.0010), 0.013, ink, p)


# --- the wheels, and what is under the car ---

func _build_wheel(where: Vector3, s: float, n: Node3D) -> void:
	var w := _ws._on(n, where)
	w.rotation.z = -s * PI * 0.5
	var steel := _ws._mat(RIM, 0.6)
	# Y is outwards. The tyre has blocks round its edge.
	_ws._mesh(Shapes.turned([[0.200, -0.095], [0.290, -0.112], [0.330, -0.100], [WHEEL, -0.070], [WHEEL, 0.070], [0.330, 0.100], [0.290, 0.112], [0.240, 0.110], [0.206, 0.092]], 30), _rubber, Vector3.ZERO, w)
	for i in 30:
		var a := (i + 0.5) * TAU / 30.0
		for side: float in [-1.0, 1.0]:
			var lug := _ws._on(w, Vector3(cos(a) * 0.336, side * 0.082, sin(a) * 0.336), -a)
			_ws._box(Vector3(0.020, 0.046, 0.044), Vector3.ZERO, _rubber, lug, 0.0)
	_ws._mesh(Shapes.turned([[0.209, 0.096], [0.205, 0.100], [0.196, 0.088], [0.186, 0.040], [0.172, 0.010], [0.150, 0.004], [0.100, 0.016], [0.078, 0.018], [0.0, 0.018]], 30), steel, Vector3.ZERO, w)
	# Ten round holes, six nuts and a hub that sticks out.
	for i in 10:
		var a := i * TAU / 10.0
		_ws._cylinder(0.021, 0.010, Vector3(cos(a) * 0.140, 0.0075, sin(a) * 0.140), _rubber, w, -1.0, 14)
	for i in 6:
		var a := (i + 0.5) * TAU / 6.0
		_ws._cylinder(0.011, 0.030, Vector3(cos(a) * 0.070, 0.030, sin(a) * 0.070), _chrome, w, 0.009, 6)
	_ws._mesh(Shapes.turned([[0.050, 0.018], [0.050, 0.060], [0.043, 0.066], [0.043, 0.092], [0.036, 0.098], [0.0, 0.098]], 16), _black, Vector3.ZERO, w)


func _build_underside(n: Node3D) -> void:
	_ws._box(Vector3(1.40, 0.06, 1.75), Vector3(0, 0.420, 2.10), _rubber, n, 0.0)
	_ws._box(Vector3(0.92, 0.06, 3.95), Vector3(0, 0.500, 2.20), _rubber, n, 0.0)
	_ws._box(Vector3(1.40, 0.06, 0.40), Vector3(0, 0.520, 4.02), _rubber, n, 0.0)
	for s: float in [-1.0, 1.0]:
		_ws._box(Vector3(0.07, 0.12, 4.00), Vector3(s * 0.40, 0.440, 2.20), _black, n, 0.0)
		# The leaf springs, and the arms in front.
		_seam([Vector3(s * 0.50, 0.42, 2.78), Vector3(s * 0.50, 0.29, 3.40), Vector3(s * 0.50, 0.42, 4.05)], n, 0.024, _black)
		_ws._rod(Vector3(s * 0.32, 0.31, 0.72), Vector3(s * 0.60, 0.28, 0.76), 0.022, _black, n)
	_ws._rod(Vector3(-0.62, WHEEL, AXLES[1]), Vector3(0.62, WHEEL, AXLES[1]), 0.042, _black, n)
	_ws._ball(0.115, Vector3(0.05, WHEEL, AXLES[1]), _black, n, 10)
	# The plate that protects the engine.
	var guard: Array[PackedVector3Array] = []
	for q: Array in [[0.470, 0.150], [0.360, 0.260], [0.300, 0.50], [0.310, 0.95]]:
		guard.append(PackedVector3Array([Vector3(-0.34, q[0], q[1]), Vector3(0.34, q[0], q[1])]))
	_skin(guard, _grey, n, Vector3(0, 0.9, 0.9), 0.5)
	# The end of the exhaust, on the left.
	_ws._mesh(Shapes.turned([[0.020, 0.004], [0.022, 0.40], [0.026, 0.40], [0.026, 0.0], [0.020, 0.0]], 12), _ws._mat(Color("4b443d")), Vector3(-0.50, 0.420, 4.360), n).rotation.x = -PI * 0.5


# --- the inside ---

func _build_inside(n: Node3D) -> void:
	var mat := _ws._mat(Color("26231f"))
	_ws._box(Vector3(1.42, 0.03, 1.62), Vector3(0, 0.465, 1.98), mat, n, 0.0)
	_ws._box(Vector3(1.36, 0.03, 1.44), Vector3(0, 0.625, 3.475), mat, n, 0.0)
	_ws._box(Vector3(1.36, 0.17, 0.03), Vector3(0, 0.555, 2.760), mat, n, 0.0)
	_ws._box(Vector3(1.40, 0.66, 0.04), Vector3(0, 0.790, 1.235), _rubber, n, 0.0)
	for s: float in [-1.0, 1.0]:
		# The lining behind the doors, and the boxes over the wheels.
		_ws._box(Vector3(0.024, 0.32, 1.76), Vector3(s * 0.715, 0.995, 3.310), _seat, n, 0.0)
		for z: Array in [[2.430, 2.985], [3.825, 4.190]]:
			_ws._box(Vector3(0.024, 0.21, z[1] - z[0]), Vector3(s * 0.715, 0.730, (z[0] + z[1]) * 0.5), _seat, n, 0.0)
		_ws._box(Vector3(0.20, 0.24, 0.86), Vector3(s * 0.610, 0.740, AXLES[1]), mat, n, 0.02)
	# The dashboard: square, with a hood over the instruments and three dials in the middle.
	_ws._box(Vector3(1.42, 0.20, 0.34), Vector3(0, 1.040, 1.470), _black, n, 0.02)
	_ws._box(Vector3(1.40, 0.16, 0.22), Vector3(0, 0.890, 1.440), _black, n, 0.02)
	_ws._box(Vector3(0.46, 0.115, 0.17), Vector3(-0.350, 1.165, 1.560), _black, n, 0.018)
	var dial := _ws._mat(Color("0c0d0e"), 0.6)
	var ink := _ws._mat(Color("b9b5a6"))
	var needle := _ws._mat(Color("a3461f"))
	var dials := [[-0.460, 1.160, 0.047], [-0.240, 1.160, 0.047], [-0.055, 1.070, 0.024], [0.010, 1.070, 0.024], [0.075, 1.070, 0.024]]
	_ws._box(Vector3(0.20, 0.070, 0.012), Vector3(0.010, 1.070, 1.642), mat, n, 0.004)
	for d: Array in dials:
		var z := 1.6485 if d[2] < 0.03 else 1.6465
		var disc := _ws._stand(Vector3(d[0], d[1], z), Vector3(0, 0, 1), Vector3.RIGHT, n)
		_ws._mesh(Shapes.turned([[d[2], 0.0], [d[2] * 0.96, 0.003], [d[2] * 0.90, 0.001], [0.0, 0.001]], 24), dial, Vector3.ZERO, disc)
		for i in 9:
			var a := (i / 8.0 - 0.5) * 4.2
			var mark := _ws._on(disc, Vector3(sin(a), 0.0, -cos(a)) * d[2] * 0.76 + Vector3(0, 0.0014, 0), -a)
			_ws._box(Vector3(d[2] * 0.045, 0.0006, d[2] * 0.18), Vector3.ZERO, ink, mark, 0.0)
		var hand := _ws._on(disc, Vector3(0, 0.0022, 0), 2.1)
		_ws._box(Vector3(d[2] * 0.05, 0.0008, d[2] * 0.72), Vector3(0, 0, -d[2] * 0.30), needle, hand, 0.0)
	for x: float in [-0.150, 0.170, 0.640, -0.640]:
		for i in 4:
			_ws._box(Vector3(0.058, 0.006, 0.004), Vector3(x, 1.050 + i * 0.016, 1.642), mat, n, 0.0)
	# The heater, the radio, and the glovebox with its lock.
	_ws._box(Vector3(0.24, 0.050, 0.010), Vector3(0.010, 0.985, 1.642), mat, n, 0.003)
	for y: float in [0.976, 0.994]:
		_ws._box(Vector3(0.170, 0.003, 0.003), Vector3(-0.010, y, 1.648), ink, n, 0.0)
		_ws._box(Vector3(0.010, 0.012, 0.012), Vector3(-0.040 if y < 0.98 else 0.030, y, 1.651), _black, n, 0.002)
	_ws._box(Vector3(0.180, 0.052, 0.016), Vector3(0.010, 0.905, 1.552), dial, n, 0.003)
	_ws._box(Vector3(0.095, 0.014, 0.002), Vector3(0.010, 0.912, 1.561), mat, n, 0.0)
	for x: float in [-0.062, 0.082]:
		_ws._cylinder(0.011, 0.012, Vector3(x, 0.905, 1.564), _black, n, -1.0, 12).rotation.x = PI * 0.5
	_ws._box(Vector3(0.40, 0.115, 0.006), Vector3(0.430, 0.985, 1.642), _black, n, 0.003)
	_ws._cylinder(0.009, 0.008, Vector3(0.430, 1.020, 1.647), _chrome, n, -1.0, 10).rotation.x = PI * 0.5
	# The steering wheel, with three spokes.
	var wheel := _ws._stand(Vector3(-0.350, 1.030, 1.815), Vector3(0, 0.46, 0.89), Vector3.RIGHT, n)
	_ws._mesh(Shapes.tube(range(25).map(func(i: int) -> Vector3: return Vector3(cos(i * TAU / 24.0), 0, sin(i * TAU / 24.0)) * 0.192), 0.0135, 1, 7), _black, Vector3.ZERO, wheel)
	_ws._box(Vector3(0.150, 0.030, 0.100), Vector3(0, -0.012, 0.0), _black, wheel, 0.012)
	for a: float in [0.0, PI, PI * 0.5]:
		var spoke := _ws._on(wheel, Vector3(cos(a), 0, sin(a)) * 0.120 + Vector3(0, -0.010, 0), -a)
		_ws._box(Vector3(0.150, 0.012, 0.040), Vector3.ZERO, _black, spoke, 0.004)
	_ws._mesh(Shapes.tube([Vector3.ZERO, Vector3(0, -0.20, 0)], 0.030, 1, 8), _black, Vector3.ZERO, wheel)
	for s: float in [-1.0, 1.0]:
		_ws._mesh(Shapes.tube([Vector3(0, -0.075, 0), Vector3(s * 0.150, -0.070, -0.015)], 0.007, 1, 5), _black, Vector3.ZERO, wheel)
	# The two levers: the gears, and the four-wheel drive beside it.
	_ws._box(Vector3(0.22, 0.10, 0.62), Vector3(0, 0.530, 1.900), _trim, n, 0.02)
	for lever: Array in [[-0.030, 1.790, 0.300, 0.024], [0.055, 1.900, 0.190, 0.019]]:
		var foot := Vector3(lever[0], 0.575, lever[1])
		var top := foot + Vector3(0, lever[2], 0.080)
		_ws._cylinder(0.050, 0.070, foot + Vector3(0, 0.035, 0.008), _black, n, 0.016, 12)
		_ws._rod(foot, top, 0.007, _chrome, n)
		_ws._ball(lever[3], top, _black, n, 12)
	_ws._rod(Vector3(0.0, 0.590, 2.180), Vector3(0.0, 0.660, 1.990), 0.012, _black, n)
	# The seats.
	for x: float in [-0.350, 0.350]:
		_ws._box(Vector3(0.44, 0.10, 0.44), Vector3(x, 0.530, 2.130), _black, n, 0.0)
		_ws._box(Vector3(0.52, 0.16, 0.52), Vector3(x, 0.655, 2.130), _seat, n, 0.050)
		var back := _ws._on(n, Vector3(x, 0.690, 2.400))
		back.rotation.x = 0.22
		_ws._box(Vector3(0.52, 0.60, 0.13), Vector3(0, 0.27, 0), _seat, back, 0.050)
		for q: float in [0.10, 0.24, 0.38]:
			_ws._box(Vector3(0.36, 0.006, 0.006), Vector3(0, q, -0.0650), _trim, back, 0.0)
		_ws._box(Vector3(0.30, 0.18, 0.10), Vector3(0, 0.670, -0.005), _seat, back, 0.040)
		_ws._box(Vector3(0.10, 0.05, 0.02), Vector3(0, 0.575, 0), _black, back, 0.0)
	# The mesh behind them, which a van has to have.
	const GUARD := Rect2(-0.62, 0.70, 1.24, 0.90)
	var at := func(x: float, y: float) -> Vector3:
		return Vector3(x * lerpf(1.12, 1.0, (y - GUARD.position.y) / GUARD.size.y), y, 2.790)
	var a := GUARD.position
	var b := GUARD.end
	_seam([at.call(a.x, a.y), at.call(b.x, a.y), at.call(b.x, b.y), at.call(a.x, b.y), at.call(a.x, a.y)], n, 0.010, _black)
	for i in range(1, 16):
		var x := a.x + i * GUARD.size.x / 16.0
		_seam([at.call(x, a.y), at.call(x, b.y)], n, 0.0022, _black)
	for i in range(1, 12):
		var y := a.y + i * GUARD.size.y / 12.0
		_seam([at.call(a.x, y), at.call(b.x, y)], n, 0.0022, _black)
	# The mirror in the middle, and the sun visors.
	_ws._box(Vector3(0.200, 0.055, 0.020), Vector3(0, 1.560, 1.800), _black, n, 0.008)
	_ws._rod(Vector3(0, 1.580, 1.795), Vector3(0, 1.655, 1.775), 0.006, _black, n)
	for x: float in [-0.340, 0.340]:
		_ws._box(Vector3(0.420, 0.014, 0.140), Vector3(x, 1.632, 1.870), _ws._mat(Color("8d8778")), n, 0.006)
