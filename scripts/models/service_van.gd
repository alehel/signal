class_name ServiceVan
extends RefCounted
## The van that the dishes are looked after from: a white one of 1992 with four-wheel drive, and mud all over it. What
## the real one is like is in reference/props/service_van/README.md. The inside is in service_van_hold.gd.
##
## Its nose is at +Z and its left side at +X, and the origin is on the ground in the middle of its length. It has a
## sliding door on each side, which you can open and shut.
##
## A place on its body is given as (s, y). On the sides, s is how far forward it is; in front and behind, it goes
## from -1 to 1 across.

const SIZE := Vector3(1.69, 1.98, 4.69)  ## Without the rack and the mirrors.
const AXLES: Array[float] = [1.375, -1.215]
const WHEEL := 0.34
const ARCH := 0.405
const SILL := 0.376
const EAVE := 1.83
const CORNER := 0.10
const FAR := 2.13                        ## How far forward and back the sides go, before they turn.
const DOOR := Rect2(-0.485, SILL, 1.291, 1.389)  ## The opening of a sliding door,
const SLIDE := 1.08                      ## how far back the door goes,
const OUT := 0.058                       ## and how far out.
const DOOR_SEC := 0.9
const DOORS := {"van door left": 1.0, "van door right": -1.0}
const THICK := 0.045                     ## From the paint to the lining.

const PAINT := Color("c6c8c4")
const MUD := Color("5e4c38")
const WET := Color("3a2d20")
const BLACK := Color("232527")
const NAME := "MORIKA"
const MODEL := "HAULER"

## Half its width, and the front and the back of it, by how far up.
enum { WIDE, FRONT, BACK }
const OUTLINES := [
	[[0.376, 0.812], [0.55, 0.836], [0.80, 0.845], [1.05, 0.840], [1.25, 0.822], [1.55, 0.785], [1.83, 0.738]],
	[[0.376, 2.250], [0.83, 2.280], [1.03, 2.245], [1.29, 2.060], [1.83, 1.570]],
	[[0.376, -2.250], [0.72, -2.275], [1.25, -2.240], [1.70, -2.140], [1.83, -2.090]]]

## The holes for the windows, and the windows in them.
const CAB_HOLE := Rect2(0.93, 1.27, 1.14, 0.51)
const CAB_PANE: Array[Vector2] = [Vector2(2.045, 1.300), Vector2(2.045, 1.755), Vector2(0.965, 1.755), Vector2(0.985, 1.430), Vector2(1.120, 1.330)]
const DOOR_HOLE := Rect2(-0.435, 1.24, 1.20, 0.52)
const SCREEN_HOLE := Rect2(-1.0, 1.27, 2.0, 0.52)
const HATCH_HOLE := Rect2(-0.97, 1.25, 1.94, 0.52)

var is_open := {"van door left": false, "van door right": false}
var body: Node3D                 ## All of it. It drives off at the start of the game: see departure.gd.
var lights: Node3D               ## The glow of the lamps in front and behind, for when it drives.
var lamp: OmniLight3D            ## In the ceiling of the hold. It is on while a door is open.

static var _known: Array[Dictionary] = [{}, {}, {}]

var _ws: Workshop
var _root: Node3D
var _leaves := {}                ## The doors, by name,
var _parts := {"van door left": 0.0, "van door right": 0.0}  ## and how far open they are, 0 to 1.
var _noise := FastNoiseLite.new()
var _body: Material              ## White, as the colours of what is dirty are in the mesh.
var _matt: Material
var _black: Material
var _rubber: Material
var _steel: Material
var _pane: StandardMaterial3D
var _glare: StandardMaterial3D


func _init(workshop: Workshop) -> void:
	_ws = workshop
	_noise.seed = 1994
	_noise.frequency = 1.0


func build(n: Node3D) -> void:
	_root = Node3D.new()  # n may be hidden with the rest of the land, and this by itself
	n.add_child(_root)
	n = _root
	body = _root
	_ws._moving.append(_root)
	_body = _ws._mat(Color.WHITE, 0.45)
	_matt = _ws._mat(Color.WHITE, 0.9)
	_black = _ws._mat(BLACK, 0.7)
	_rubber = _ws._mat(Color("121314"), 0.9)
	_steel = _ws._mat(Color("8d9294"), 0.4)
	_pane = StandardMaterial3D.new()
	_pane.albedo_color = Color(0.10, 0.13, 0.13, 0.42)
	_pane.roughness = 0.1
	_ws._share(_pane)
	_pane.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	for s: float in [-1.0, 1.0]:
		_build_side(s, n)
		for z in AXLES:
			_build_wheel(Vector3(s * 0.735, WHEEL, z), s, n)
	for door: String in DOORS:
		_build_door(door, n)
	_build_front(n)
	_build_back(n)
	_build_roof(n)
	_build_load(n)
	ServiceVanHold.new(_ws, self).build(n)
	_build_lights(n)
	lamp = _ws._omni(Vector3(0, 1.72, 0.15), Color("ffe6bd"), 0.6, 2.8, n)
	lamp.light_specular = 0.2
	lamp.shadow_enabled = true  # or it would shine through the floor
	run(0.0)


func nodes() -> Array[Node3D]:
	return [_root.get_parent()]


## Where the tray with the spare fuses lies, in the world.
func tray_at() -> Transform3D:
	return _root.global_transform * ServiceVanHold.tray_at()


# --- using it ---

func things() -> Array:
	return DOORS.keys()


func has(thing: String) -> bool:
	return DOORS.has(thing)


## Where --autoplay stands to use a door.
func stop(door: String) -> Vector2:
	var at := _root.global_transform * Vector3(DOORS[door] * 1.30, 0, 0.10)
	return Vector2(at.x, at.z)


## Opens or shuts a door. Returns whether it opens.
func use(door: String) -> bool:
	is_open[door] = not is_open[door]
	return is_open[door]


## Whether a place outside, seen from above, is by a door that is open.
func lets_in(at: Vector2) -> bool:
	var here := _root.global_transform.affine_inverse() * Vector3(at.x, _root.global_position.y, at.y)
	return _parts["van door left" if here.x > 0.0 else "van door right"] > 0.7


## Slices of a door, as boxes along the axes don't fit something that stands at an angle.
func boxes(door: String) -> Array:
	var all := []
	const SLICES := 9
	for i: int in [4, 3, 5, 2, 6, 1, 7, 0, 8]:
		var wide := DOOR.size.x / SLICES
		var place := _root.global_transform * (_leaves[door] as Node3D).transform
		var x: float = DOORS[door] * 0.82
		var box := AABB(place * Vector3(x, 0.45, DOOR.position.x + wide * i), Vector3.ZERO)
		for y: float in [0.45, 1.70]:
			for k in 2:
				box = box.expand(place * Vector3(x, y, DOOR.position.x + wide * (i + k)))
		all.append(box)
	return all


func run(delta: float) -> void:
	for door: String in _parts:
		var to := float(is_open[door])
		if _parts[door] == to and delta > 0.0:
			continue
		_parts[door] = move_toward(_parts[door], to, delta / DOOR_SEC)
		var k: float = _parts[door]
		# First out, and then back.
		_leaves[door].position = Vector3(DOORS[door] * OUT * smoothstep(0.0, 0.18, k), 0, -SLIDE * smoothstep(0.06, 1.0, k))
	lamp.visible = _parts.values().any(func(k: float) -> bool: return k > 0.05)


# --- the shape of the body ---

## One of OUTLINES at a height. It is asked for the same heights over and over.
static func _at(which: int, y: float) -> float:
	if not _known[which].has(y):
		_known[which][y] = Hatchback.at(OUTLINES[which], y)
	return _known[which][y]


static func side(s: float, y: float, right: float) -> Vector3:
	# The ends lean in, and what is near them follows.
	var z := s
	if s > 0.9:
		z = remap(s, 0.9, FAR, 0.9, _at(FRONT, y) - CORNER)
	elif s < -1.7:
		z = remap(s, -1.7, -FAR, -1.7, _at(BACK, y) + CORNER)
	return Vector3(right * _at(WIDE, y), y, z)


static func nose(s: float, y: float) -> Vector3:
	return Vector3(s * (_at(WIDE, y) - CORNER), y, _at(FRONT, y) - 0.03 * s * s)


static func tail(s: float, y: float) -> Vector3:
	return Vector3(s * (_at(WIDE, y) - CORNER), y, _at(BACK, y))


## Round a corner: k is 0 at the side, and 1 in front or behind.
static func bend(k: float, y: float, right: float, in_front: bool) -> Vector3:
	var a := side(FAR if in_front else -FAR, y, right)
	var b := nose(right, y) if in_front else tail(right, y)
	return Vector3(lerpf(b.x, a.x, cos(k * PI * 0.5)), y, lerpf(a.z, b.z, sin(k * PI * 0.5)))


## Which way the body faces at a place.
static func _facing(place: Callable, s: float, y: float) -> Vector3:
	var along: Vector3 = place.call(s + 0.004, y) - place.call(s - 0.004, y)
	var up: Vector3 = place.call(s, y + 0.004) - place.call(s, y - 0.004)
	var normal := along.cross(up).normalized()
	return normal if normal.dot(place.call(s, y) - Vector3(0, 1, 0)) > 0.0 else -normal


## A place that is `out` from the paint.
static func off(place: Callable, s: float, y: float, out: float) -> Vector3:
	return place.call(s, y) + _facing(place, s, y) * out


# --- the mud ---

func _speck(p: Vector3, often: float) -> float:
	return _noise.get_noise_3dv(p * often)


## How much of it there is at a place, 0 to 1. The wheels throw it up behind them, and the back gets the most.
func mud(p: Vector3) -> float:
	var rough := _speck(p, 2.2) * 0.30 + _speck(p + Vector3(9, 0, 0), 7.0) * 0.20
	var most := smoothstep(1.02, 0.42, p.y + rough) * 0.95
	for axle in AXLES:
		var behind := axle - p.z
		if behind > 0.0:
			var tall := 1.30 - 0.45 * behind
			most = maxf(most, smoothstep(0.10, 0.45, behind) * smoothstep(1.35, 0.6, behind) * smoothstep(tall, tall - 0.62, p.y + rough) * 0.95)
	if p.z < -2.0:
		most = maxf(most, 0.85 * smoothstep(1.85, 0.85, p.y + rough * 0.8))
	# Drops of it further up.
	most = maxf(most, smoothstep(0.26, 0.50, _speck(p, 9.0)) * smoothstep(1.55, 0.80, p.y) * 0.6)
	# And a thin grey film.
	return clampf(maxf(most, 0.07 + 0.06 * rough), 0.0, 1.0)


func dirty(c: Color, k: float) -> Color:
	return c.lerp(MUD, minf(k * 1.1, 0.96)).lerp(WET, smoothstep(0.78, 1.0, k) * 0.45)


## Gives a mesh a colour with mud on it, or with only a part of the mud.
func _soil(arrays: Array, c: Color, part := 1.0) -> Array:
	var colors := PackedColorArray()
	for p: Vector3 in arrays[Mesh.ARRAY_VERTEX]:
		colors.append(dirty(c, mud(p) * part))
	arrays[Mesh.ARRAY_COLOR] = colors
	return arrays


# --- pieces of the body ---

## Numbers from a to b, no more than `step` apart, and with all of `also` among them.
static func stops(a: float, b: float, step: float, also: Array = []) -> Array[float]:
	var marks: Array[float] = [a, b]
	for m: float in also:
		if m > a + 0.001 and m < b - 0.001:
			marks.append(m)
	marks.sort()
	var out: Array[float] = [a]
	for i in marks.size() - 1:
		var count := ceili((marks[i + 1] - marks[i]) / step - 0.001)
		for k in count:
			out.append(lerpf(marks[i], marks[i + 1], (k + 1.0) / count))
	return out


## A piece of the body, with holes in it. `out` is how far it is from the paint; if that is less than 0, it is the
## lining, and faces the other way. `low` may say how far down it goes at each s.
func panel(place: Callable, along: Array[float], up: Array[float], holes: Array, out: float, m: Material, c: Color, parent: Node3D, low := Callable()) -> void:
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	var way := 1.0 if out >= 0.0 else -1.0
	for y0 in up:
		for s in along:
			var y := y0
			if low.is_valid():
				y = remap(y0, up[0], up[-1], low.call(s), up[-1])
			var normal := _facing(place, s, y)
			var p: Vector3 = place.call(s, y) + normal * out
			verts.append(p)
			normals.append(normal * way)
			colors.append(dirty(c, mud(p)) if out >= 0.0 else c)
	var wide := along.size()
	for j in up.size() - 1:
		for i in wide - 1:
			var middle := Vector2((along[i] + along[i + 1]) * 0.5, (up[j] + up[j + 1]) * 0.5)
			if holes.any(func(h: Rect2) -> bool: return h.has_point(middle)):
				continue
			var a := j * wide + i
			var q := [a, a + 1, a + wide + 1, a, a + wide + 1, a + wide]
			if (verts[a + 1] - verts[a]).cross(verts[a + wide] - verts[a]).dot(normals[a]) > 0.0:
				q.reverse()
			indices.append_array(q)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = indices
	_ws._mesh(arrays, m, Vector3.ZERO, parent)


static func rounded(corners: PackedVector2Array, r: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in corners.size():
		var p := corners[i]
		var back := p.direction_to(corners[i - 1])
		var on := p.direction_to(corners[(i + 1) % corners.size()])
		var cut := r / tan(absf(back.angle_to(on)) * 0.5)  # how far from the corner it begins
		for k in 6:
			out.append((p + back * cut).lerp(p, k / 5.0).lerp(p.lerp(p + on * cut, k / 5.0), k / 5.0))
	return out


static func corners(r: Rect2) -> PackedVector2Array:
	return [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]


## Where the outline of something is, seen from its middle, in some directions.
static func outline(shape: PackedVector2Array, middle: Vector2, ways: Array[float]) -> PackedVector2Array:
	var out := PackedVector2Array()
	for a in ways:
		var to := middle + Vector2.from_angle(a) * 9.0
		for i in shape.size():
			var hit: Variant = Geometry2D.segment_intersects_segment(middle, to, shape[i], shape[(i + 1) % shape.size()])
			if hit != null:
				out.append(hit)
				break
	return out


## Directions all the way round, among them those to the corners of `hole` and all of `also`.
static func ways_round(hole: Rect2, middle: Vector2, also := PackedVector2Array()) -> Array[float]:
	var ways: Array[float] = []
	for i in 32:
		ways.append(i * TAU / 32.0 - PI + 0.013)
	for c in corners(hole) + also:
		ways.append((c - middle).angle())
	ways.sort()
	# None that are nearly the same, but the corners of the hole have to stay.
	var fixed := Array(corners(hole)).map(func(c: Vector2) -> float: return (c - middle).angle())
	var out: Array[float] = []
	for a in ways:
		if out and a - out[-1] < 0.006:
			if a in fixed:
				out[-1] = a
			continue
		out.append(a)
	return out


## A band between outlines on the body. Each of `loops` is an outline and how far out it is.
func _bands(place: Callable, loops: Array, m: Material, parent: Node3D, faces_in := false, c := Color(-1, 0, 0)) -> void:
	var rows := []
	var middle := Vector3.ZERO
	for loop: Array in loops:
		var row := PackedVector3Array()
		for p: Vector2 in loop[0]:
			row.append(off(place, p.x, p.y, loop[1]))
		rows.append(row)
	for p: Vector3 in rows[0]:
		middle += p / rows[0].size()
	var away := (middle - Vector3(0, 1.0, 0)).normalized()
	var arrays := Hatchback.band(rows, middle + away * (3.0 if faces_in else -3.0), 0.6)
	_ws._mesh(_soil(arrays, c) if c.r >= 0.0 else arrays, m, Vector3.ZERO, parent)


## Fills an outline.
func _fill(place: Callable, loop: PackedVector2Array, out: float, m: Material, parent: Node3D, c := Color(-1, 0, 0), rings: Array = [1.0, 0.75, 0.5, 0.25, 0.01]) -> void:
	var middle := Vector2.ZERO
	for p in loop:
		middle += p / loop.size()
	var loops := []
	for k: float in rings:
		var ring := PackedVector2Array()
		for p in loop:
			ring.append(middle + (p - middle) * k)
		loops.append([ring, out])
	_bands(place, loops, m, parent, false, c)


## A window: what is left of its hole, a rubber frame, the glass, and the lining round it.
func window(place: Callable, hole: Rect2, pane: PackedVector2Array, parent: Node3D, lining: Material, rim := 0.020) -> void:
	var middle := hole.get_center()
	var ways := ways_round(hole, middle, pane)
	var edge := outline(corners(hole), middle, ways)
	var frame := outline(pane, middle, ways)
	var glass := outline(Geometry2D.offset_polygon(pane, -rim)[0], middle, ways)
	_bands(place, [[edge, 0.0], [frame, 0.0]], _body, parent, false, PAINT)
	_bands(place, [[frame, -0.002], [frame, 0.006], [glass, 0.007], [glass, 0.001]], _rubber, parent)
	_fill(place, glass, 0.002, _pane, parent)
	_bands(place, [[glass, 0.001], [glass, -THICK]], _rubber, parent, true)
	_bands(place, [[glass, -THICK], [edge, -THICK]], lining, parent, true)


## A strap that is pulled tight over something, through these points. `buckle` is the piece of it that the ratchet is on.
func strap(points: Array[Vector3], n: Node3D, m: Material, buckle := -1, wide := 0.028) -> void:
	var around := (points[-1] - points[0]).normalized()
	var across := around.cross(Vector3.UP).normalized()
	for i in points.size() - 1:
		var along := points[i + 1] - points[i]
		var turn := Basis(across, along.normalized().cross(across), along.normalized())
		_ws._box(Vector3(wide, 0.003, along.length() + 0.003), (points[i] + points[i + 1]) * 0.5, m, n, 0.0).basis = turn
		if i == buckle:
			_ws._box(Vector3(wide + 0.014, 0.018, 0.062), (points[i] + points[i + 1]) * 0.5, _steel, n, 0.004).basis = turn


## Something flat with round corners on the body, `out` from the paint.
func patch(place: Callable, r: Rect2, round_: float, out: float, m: Material, parent: Node3D, c := Color(-1, 0, 0)) -> void:
	var shape := rounded(corners(r), round_)
	var loop := PackedVector2Array()
	for i in shape.size():
		var on := shape[(i + 1) % shape.size()]
		var steps := maxi(1, ceili(shape[i].distance_to(on) / 0.25))  # so that it bends with the body
		for k in steps:
			loop.append(shape[i].lerp(on, k / float(steps)))
	_bands(place, [[loop, -0.004], [loop, out]], m, parent, false, c)
	_fill(place, loop, out, m, parent, c, [1.0, 0.01] if minf(r.size.x, r.size.y) < 0.03 else [1.0, 0.5, 0.01])


## A lamp that goes round a corner.
func _wrapped(place: Callable, r: Rect2, c: Color, n: Node3D, out := 0.012) -> void:
	var rows: Array[PackedVector3Array] = []
	for q: Array in [[r.position.y, 0.0], [r.position.y + 0.004, out], [r.end.y - 0.004, out], [r.end.y, 0.0]]:
		var row := PackedVector3Array([off(place, r.position.x, q[0], 0.0)])
		for s in stops(r.position.x + 0.01, r.end.x - 0.01, 0.09):
			row.append(off(place, s, q[0], q[1]))
		row.append(off(place, r.end.x, q[0], 0.0))
		rows.append(row)
	_ws._mesh(_soil(Hatchback.skin(rows, Vector3(0, r.get_center().y, 0), 0.6), c, 0.4), _ws._mat(Color.WHITE, 0.25), Vector3.ZERO, n)


func _line(points: PackedVector3Array, m: Material, n: Node3D, r := 0.0035) -> void:
	_ws._mesh(Shapes.tube(Array(points), r, 1, 5), m, Vector3.ZERO, n)


## A gap between two panels, through some places on the body.
func _seam(place: Callable, through: Array, n: Node3D, bends := false) -> void:
	var points := PackedVector3Array()
	for i in through.size() - 1:
		for k in 8:
			var at := (through[i] as Vector2).lerp(through[i + 1], k / 8.0)
			if bends:
				at = (through[i] as Vector2).cubic_interpolate(through[i + 1], through[maxi(i - 1, 0)], through[mini(i + 2, through.size() - 1)], k / 8.0)
			points.append(place.call(at.x, at.y))
	points.append(place.call(through[-1].x, through[-1].y))
	_line(points, _rubber, n)


## A strip along the side: black, and as dirty as the rest.
func _strip(place: Callable, from: float, to: float, y: float, tall: float, out: float, n: Node3D) -> void:
	var rows: Array[PackedVector3Array] = []
	for q: Array in [[0.0, 0.0], [0.004, out], [tall - 0.004, out], [tall, 0.0]]:
		var row := PackedVector3Array()
		for s in stops(from, to, 0.05):
			row.append(off(place, s, y + q[0], q[1]))
		rows.append(row)
	_ws._mesh(_soil(Hatchback.skin(rows, Vector3(0, y, 0), 0.6), BLACK), _matt, Vector3.ZERO, n)


# --- its four sides ---

func _build_side(right: float, n: Node3D) -> void:
	var on := func(s: float, y: float) -> Vector3: return side(s, y, right)
	const BELT := 0.80
	# Below: round the wheels, and none where the door is.
	var arches: Array[float] = []
	for z in AXLES:
		for i in 17:
			arches.append(z - ARCH * cos(i * PI / 16.0))
	var low := func(s: float) -> float:
		var y := SILL
		for z in AXLES:
			if absf(s - z) <= ARCH + 0.0001:
				y = maxf(y, WHEEL + sqrt(maxf(0.0, ARCH * ARCH - (s - z) * (s - z))))
		return y
	var below := stops(SILL, BELT, 0.036)
	panel(on, stops(DOOR.end.x, FAR, 0.045, arches), below, [], 0.0, _body, PAINT, n, low)
	panel(on, stops(-FAR, DOOR.position.x, 0.045, arches), below, [], 0.0, _body, PAINT, n, low)
	# Above, with the opening of the door, a window, and a pressed panel at the back.
	var pressed := Rect2(-1.93, 1.27, 1.375, 0.50)
	var edges := [DOOR.position.x, DOOR.end.x, CAB_HOLE.position.x, CAB_HOLE.end.x, pressed.position.x, pressed.end.x]
	var above := stops(BELT, EAVE, 0.075, [DOOR.end.y, CAB_HOLE.position.y, CAB_HOLE.end.y, pressed.position.y, pressed.end.y])
	panel(on, stops(-FAR, FAR, 0.09, edges), above, [DOOR, CAB_HOLE, pressed], 0.0, _body, PAINT, n)
	for in_front: bool in [true, false]:
		var turn := func(k: float, y: float) -> Vector3: return bend(k, y, right, in_front)
		panel(turn, stops(0.0, 1.0, 0.17), stops(SILL, EAVE, 0.06), [], 0.0, _body, PAINT, n)
	var middle := pressed.get_center()
	var ways := ways_round(pressed, middle, rounded(corners(pressed.grow(-0.012)), 0.07))
	var outer := outline(rounded(corners(pressed.grow(-0.012)), 0.07), middle, ways)
	var inner := outline(rounded(corners(pressed.grow(-0.030)), 0.06), middle, ways)
	_bands(on, [[outline(corners(pressed), middle, ways), 0.0], [outer, 0.0], [inner, -0.010]], _body, n, false, PAINT)
	_fill(on, inner, -0.010, _body, n, PAINT)
	window(on, CAB_HOLE, rounded(CAB_PANE, 0.05), n, _ws._mat(Color("3b3f42"), 0.8))
	# The frame of the opening, with a rubber seal that the door shuts against.
	var frame := _rect_loop(DOOR)
	_bands(on, [[frame, 0.0], [frame, -0.052], [_rect_loop(DOOR.grow(-0.014)), -0.054], [_rect_loop(DOOR.grow(-0.016)), -0.090]], _rubber, n, true)
	# The arches.
	for z in AXLES:
		var lip := PackedVector3Array()
		var back := PackedVector3Array()
		var flare: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array(), PackedVector3Array()]
		for i in 25:
			var a := lerpf(0.09, PI - 0.09, i / 24.0)
			var p: Vector3 = on.call(z - cos(a) * ARCH, WHEEL + sin(a) * ARCH)
			lip.append(p)
			back.append(Vector3(right * 0.50, p.y, p.z))
			for q: Array in [[0, -0.004, -0.006], [1, 0.004, 0.012], [2, 0.050, 0.002]]:
				var r: float = ARCH + q[1]
				flare[q[0]].append(off(on, z - cos(a) * r, WHEEL + sin(a) * r, q[2]))
		var tub: Array[PackedVector3Array] = [lip, back]
		_ws._mesh(Hatchback.skin(tub, Vector3(right * 0.65, 1.5, z), 0.5), _rubber, Vector3.ZERO, n)
		_ws._mesh(_soil(Hatchback.skin(flare, Vector3(0, 0.6, z), 0.6), BLACK), _matt, Vector3.ZERO, n)
		_ws._box(Vector3(0.02, 0.46, 0.80), Vector3(right * 0.50, 0.50, z), _rubber, n, 0.0)
		_ws._box(Vector3(0.20, 0.24, 0.010), Vector3(right * 0.725, 0.27, z - ARCH - 0.012), _rubber, n, 0.002)
	for part: Array in [[1.835, 2.12], [DOOR.end.x + 0.006, 0.925], [-0.765, DOOR.position.x - 0.006], [-2.12, -1.675]]:
		_strip(on, part[0], part[1], 0.695, 0.046, 0.010, n)
	# The door in front ends at the arch of the wheel.
	_seam(on, [Vector2(1.10, 0.76), Vector2(1.00, 0.87), Vector2(0.945, 1.00), Vector2(0.918, 1.24), Vector2(0.898, 1.50), Vector2(0.890, 1.70), Vector2(0.915, 1.775), Vector2(0.99, 1.80), Vector2(1.09, 1.80), Vector2(2.09, 1.80)], n, true)
	_seam(on, [Vector2(2.075, 1.26), Vector2(2.055, 0.85), Vector2(2.055, 0.40)], n)
	_handle(on.call(1.05, 1.15), right, false, n)
	# The rail that the sliding door runs on.
	patch(on, Rect2(-1.79, 0.972, 1.30, 0.040), 0.004, 0.007, _black, n)
	patch(on, Rect2(-1.78, 0.985, 1.28, 0.014), 0.003, 0.008, _rubber, n)
	# The air outlet by the rear corner.
	patch(on, Rect2(-2.05, 1.25, 0.075, 0.54), 0.03, 0.006, _black, n)
	for i in 6:
		patch(on, Rect2(-2.042, 1.32 + i * 0.022, 0.058, 0.010), 0.002, 0.008, _rubber, n)
	if right > 0.0:
		var flap := Rect2(-2.10, 0.755, 0.185, 0.185)
		var loop := rounded(corners(flap), 0.02)
		loop.append(loop[0])
		_seam(on, Array(loop), n)
	# The mirror, on two arms.
	var foot: Vector3 = on.call(2.05, 1.30)
	var mirror := foot + Vector3(right * 0.150, 0.11, 0.04)
	for y: float in [0.0, 0.16]:
		_ws._rod(on.call(2.05, 1.29 + y), mirror + Vector3(-right * 0.02, y - 0.09, 0), 0.010, _black, n)
	_ws._box(Vector3(0.150, 0.230, 0.055), mirror, _black, n, 0.022)
	_ws._box(Vector3(0.126, 0.204, 0.002), mirror + Vector3(0, 0, -0.0285), _ws._mat(Color("2b3438"), 0.1), n, 0.0)
	# The step below the front door.
	_ws._box(Vector3(0.16, 0.025, 0.30), Vector3(right * 0.76, 0.40, 1.93), _black, n, 0.006)


## The outline of an opening, with points along its edges.
static func _rect_loop(r: Rect2) -> PackedVector2Array:
	var out := PackedVector2Array()
	var c := corners(r)
	for i in 4:
		for k in 10:
			out.append(c[i].lerp(c[(i + 1) % 4], k / 10.0))
	return out


func _build_door(door: String, n: Node3D) -> void:
	var right: float = DOORS[door]
	var on := func(s: float, y: float) -> Vector3: return side(s, y, right)
	var leaf := _ws._on(n, Vector3.ZERO)
	_ws._moving.append(leaf)
	_leaves[door] = leaf
	var r := DOOR.grow(-0.005)
	panel(on, stops(r.position.x, r.end.x, 0.050, [DOOR_HOLE.position.x, DOOR_HOLE.end.x]), stops(r.position.y, 0.95, 0.040) + stops(0.95, r.end.y, 0.08, [DOOR_HOLE.position.y, DOOR_HOLE.end.y]).slice(1),
		[DOOR_HOLE], 0.0, _body, PAINT, leaf)
	var lining := _ws._mat(Color.WHITE, 0.8)
	var inside := Color("a9aca8")
	panel(on, stops(r.position.x, r.end.x, 0.3, [DOOR_HOLE.position.x, DOOR_HOLE.end.x]), stops(r.position.y, r.end.y, 0.12, [DOOR_HOLE.position.y, DOOR_HOLE.end.y]), [DOOR_HOLE], -THICK, lining, inside, leaf)
	var edge := _rect_loop(r)
	_bands(on, [[edge, 0.0], [edge, -THICK]], _ws._mat(PAINT.darkened(0.3), 0.6), leaf)
	window(on, DOOR_HOLE, rounded(corners(DOOR_HOLE.grow(-0.018)), 0.06), leaf, _ws._mat(inside, 0.8))
	# Its window is in two parts, of which one slides.
	_line([off(on, 0.165, 1.275, 0.004), off(on, 0.165, 1.50, 0.004), off(on, 0.165, 1.725, 0.004)], _black, leaf, 0.010)
	_strip(on, r.position.x, r.end.x, 0.695, 0.046, 0.010, leaf)
	_handle(on.call(0.64, 1.06), right, true, leaf)
	# Plywood on the inside, and the arm that reaches the rail.
	_sheet(on, Rect2(-0.42, 0.72, 1.16, 0.44), -THICK - 0.008, leaf)
	_ws._box(Vector3(0.05, 0.030, 0.10), Vector3(right * 0.832, 0.992, DOOR.position.x + 0.03), _black, leaf, 0.004)
	# What it says.
	letters("4WD", off(on, -0.23, 0.85, 0.004), 0.075, Color("2c3f63"), right, leaf)


## A sheet of plywood on the lining.
func _sheet(place: Callable, r: Rect2, out: float, parent: Node3D) -> void:
	panel(place, stops(r.position.x, r.end.x, 0.3), stops(r.position.y, r.end.y, 0.15), [], out, _ws._mat(Color.WHITE, 0.85), Color("7f6044"), parent)


## Lettering `h` metres tall on a side, or facing +Z. It is cut out rather than printed, so that it sinks with the
## rest of the van: see Ruin._tear().
func letters(s: String, at: Vector3, h: float, c: Color, right: float, parent: Node3D) -> Node3D:
	var text := TextMesh.new()
	text.text = s
	text.font_size = 48
	text.pixel_size = h / 48.0
	text.depth = 0.0
	text.curve_step = 3.0
	var part := _ws._mesh(text.surface_get_arrays(0), _ws._mat(c, 0.5), at, parent)
	if right != 0.0:
		part.rotation_order = EULER_ORDER_YXZ
		part.rotation = Vector3(-0.05, right * PI * 0.5, 0)
	return part


func _handle(at: Vector3, right: float, is_upright: bool, n: Node3D) -> void:
	var turn := func(d: Vector3) -> Vector3: return Vector3(d.x, d.z, d.y) if is_upright else d
	_ws._box(turn.call(Vector3(0.012, 0.062, 0.175)), at, _rubber, n, 0.004)
	_ws._box(turn.call(Vector3(0.036, 0.026, 0.155)), at + Vector3(right * 0.008, 0, 0), _black, n, 0.007)


func _build_front(n: Node3D) -> void:
	var on := nose
	panel(on, stops(-1.0, 1.0, 0.09), stops(SILL, EAVE, 0.06, [SCREEN_HOLE.position.y, SCREEN_HOLE.end.y]), [SCREEN_HOLE], 0.0, _body, PAINT, n)
	window(on, SCREEN_HOLE, rounded(corners(SCREEN_HOLE.grow_individual(-0.012, -0.02, -0.012, -0.02)), 0.07), n, _ws._mat(Color("3b3f42"), 0.8), 0.026)
	# Below it a black band, with the name, the grille and the lamps.
	patch(on, Rect2(-1.0, 0.828, 2.0, 0.205), 0.006, 0.005, _matt, n, BLACK)
	for i in 8:
		_line([off(on, -0.54, 0.940 + i * 0.0115, 0.006), off(on, 0.0, 0.940 + i * 0.0115, 0.006), off(on, 0.54, 0.940 + i * 0.0115, 0.006)], _black, n, 0.003)
	for y: float in [0.852, 0.884, 0.914]:
		patch(on, Rect2(-0.54, y - 0.010, 1.08, 0.020), 0.003, 0.007, _rubber, n)
	var name_ := letters(NAME, off(on, 0.0, 0.980, 0.013), 0.062, Color("d9dad4"), 0.0, n)
	name_.rotation.x = -0.12
	var glass := _ws._mat(Color("9fa9a9"), 0.1)
	for s: float in [-1.0, 1.0]:
		var place := func(k: float, y: float) -> Vector3: return nose(s * k, y)
		patch(place, Rect2(0.62, 0.842, 0.31, 0.178), 0.02, 0.010, _steel, n)
		patch(place, Rect2(0.635, 0.852, 0.28, 0.158), 0.018, 0.016, glass, n)
		for i in 5:  # the ribs of the glass
			_line([off(place, 0.68 + i * 0.047, 0.862, 0.016), off(place, 0.68 + i * 0.047, 1.0, 0.016)], _steel, n, 0.0016)
		# The lamp round the corner: clear over amber.
		var corner := func(k: float, y: float) -> Vector3: return bend(k, y, s, true) if k > 0.0 else side(FAR + k * 0.15, y, s)
		_wrapped(corner, Rect2(-0.62, 0.835, 1.58, 0.092), Color("9a4f18"), n)
		_wrapped(corner, Rect2(-0.62, 0.931, 1.58, 0.092), Color("9fa9a9"), n)
		# A lamp to work by, on the bumper.
		var at := Vector3(s * 0.40, 0.905, 2.335)
		_ws._mesh(Shapes.turned([[0.0, -0.055], [0.045, -0.045], [0.080, -0.005], [0.084, 0.010], [0.076, 0.014]], 20), _black, at, n).rotation.x = PI * 0.5
		_ws._mesh(Shapes.turned([[0.077, 0.010], [0.050, 0.018], [0.0, 0.021]], 20), glass, at, n).rotation.x = PI * 0.5
		_ws._rod(at + Vector3(0, -0.10, -0.03), at + Vector3(0, -0.05, -0.02), 0.010, _black, n)
		# Its wiper.
		_ws._rod(off(on, s * 0.40 + 0.38, 1.262, 0.012), off(on, s * 0.42 - 0.34, 1.335, 0.024), 0.008, _rubber, n)
		_ws._cylinder(0.018, 0.030, off(on, s * 0.40 + 0.38, 1.255, 0.010), _rubber, n, -1.0, 10)
	var badge := letters("4WD", off(on, 0.84, 1.095, 0.004), 0.045, Color("2c3f63"), 0.0, n)
	badge.rotation.x = -0.45
	_bumper(1.0, [[0.05, 0.448], [0.010, 0.462], [0.012, 0.600], [0.0, 0.640], [0.0, 0.800], [0.016, 0.826], [0.10, 0.834]], n)
	for y: float in [0.575, 0.610, 0.645]:
		_line([Vector3(-0.46, y, 2.329), Vector3(0, y, 2.347), Vector3(0.46, y, 2.329)], _rubber, n, 0.012)
	_plate(Vector3(0, 0.515, 2.353), 0.0, n)


func _build_back(n: Node3D) -> void:
	var on := tail
	panel(on, stops(-1.0, 1.0, 0.07), stops(SILL, EAVE, 0.045, [HATCH_HOLE.position.y, HATCH_HOLE.end.y]), [HATCH_HOLE], 0.0, _body, PAINT, n)
	window(on, HATCH_HOLE, rounded(corners(HATCH_HOLE.grow_individual(-0.02, -0.02, -0.02, -0.02)), 0.07), n, _ws._mat(Color("a9aca8"), 0.8), 0.024)
	_seam(on, [Vector2(-0.985, 0.70), Vector2(-0.985, 1.80), Vector2(0.985, 1.80), Vector2(0.985, 0.70), Vector2(-0.985, 0.70)], n)
	for s: float in [-1.0, 1.0]:
		# The lamps go round the corner: red, amber and clear.
		var place := func(k: float, y: float) -> Vector3: return bend(k, y, s, false) if k <= 1.0 else tail(s * (1.0 - (k - 1.0) * 0.15), y)
		_wrapped(place, Rect2(0.10, 0.750, 1.72, 0.435), BLACK, n, 0.006)
		for part: Array in [[0.760, 0.100, Color("a7a197")], [0.866, 0.100, Color("7c1a18")], [0.972, 0.090, Color("9a4f18")], [1.068, 0.105, Color("7c1a18")]]:
			_wrapped(place, Rect2(0.16, part[0], 1.60, part[1]), part[2], n, 0.015)
	# The bar over the plate, with the name.
	patch(on, Rect2(-0.38, 1.035, 0.76, 0.050), 0.012, 0.022, _black, n)
	var name_ := letters(NAME, off(on, 0.0, 1.060, 0.0235), 0.034, Color("c9cac4"), 0.0, n)
	name_.rotation.y = PI
	for word: Array in [[MODEL, 1.080, 0.046], ["4WD", 1.015, 0.046]]:
		var badge := letters(word[0], off(on, -0.66, word[1], 0.004), word[2], Color("2c3f63"), 0.0, n)
		badge.rotation.y = PI
	_ws._rod(off(on, 0.10, 1.215, 0.018), off(on, -0.52, 1.36, 0.022), 0.008, _rubber, n)
	_ws._cylinder(0.020, 0.04, off(on, 0.10, 1.215, 0.004), _black, n, -1.0, 12)
	_bumper(-1.0, [[0.04, 0.418], [0.008, 0.430], [0.0, 0.450], [0.0, 0.630], [0.014, 0.655], [0.10, 0.665]], n)
	# The step in the middle of it.
	_ws._box(Vector3(0.78, 0.012, 0.085), Vector3(0, 0.667, -2.290), _rubber, n, 0.003)
	_plate(Vector3(0, 0.930, -2.275), PI, n)
	# A tow bar.
	_ws._box(Vector3(0.05, 0.05, 0.22), Vector3(0, 0.40, -2.34), _black, n, 0.006)
	_ws._cylinder(0.012, 0.07, Vector3(0, 0.44, -2.43), _steel, n, -1.0, 12)
	_ws._ball(0.026, Vector3(0, 0.485, -2.43), _steel, n, 14)
	_ws._rod(Vector3(-0.50, 0.33, -1.70), Vector3(-0.50, 0.33, -2.30), 0.026, _rubber, n)


## It goes round both corners. `profile` is [how far in, how far up].
func _bumper(way: float, profile: Array, n: Node3D) -> void:
	var path := [[-0.856, 1.86], [-0.868, 2.14], [-0.840, 2.262], [-0.715, 2.322], [0.0, 2.350], [0.715, 2.322], [0.840, 2.262], [0.868, 2.14], [0.856, 1.86]]
	var rows: Array[PackedVector3Array] = []
	for q: Array in profile:
		var row := PackedVector3Array()
		for i in path.size() - 1:
			for k in 6:
				var x := lerpf(path[i][0], path[i + 1][0], k / 6.0)
				var z := lerpf(path[i][1], path[i + 1][1], k / 6.0)
				row.append(Vector3(x - signf(x) * q[0] * smoothstep(0.62, 0.84, absf(x)), q[1], way * (z - q[0] * smoothstep(0.86, 0.80, absf(x)))))
		row.append(Vector3(path[-1][0] - q[0], q[1], way * path[-1][1]))
		rows.append(row)
	_ws._mesh(_soil(Hatchback.skin(rows, Vector3(0, 0.55, way), 0.75), BLACK), _matt, Vector3.ZERO, n)


## Green, as on every van without seats in the back.
func _plate(at: Vector3, turn: float, n: Node3D) -> void:
	var p := _ws._on(n, at, turn)
	_ws._box(Vector3(0.520, 0.110, 0.006), Vector3.ZERO, _ws._mat(Color("1d5b52"), 0.4), p, 0.0)
	letters("ZE 20946", Vector3(0, 0, 0.0045), 0.100, Color("101112"), 0.0, p)
	# Mud that has run over it.
	for q: Array in [[-0.17, -0.047, 0.15, 0.014], [0.05, -0.049, 0.24, 0.010]]:
		_ws._mesh(Shapes.loft([[q[2], q[3], q[3] * 0.48, 0.0052], [q[2] * 0.9, q[3] * 0.8, q[3] * 0.38, 0.0062]]), _ws._mat(MUD, 0.95), Vector3(q[0], q[1], 0), p)


func _build_wheel(at: Vector3, s: float, n: Node3D) -> void:
	var w := _ws._on(n, at)
	w.rotation.z = -s * PI * 0.5
	var place := w.transform
	var tyre := Shapes.turned([[0.200, -0.082], [0.270, -0.098], [0.322, -0.084], [WHEEL, -0.060], [WHEEL, 0.060], [0.322, 0.084], [0.270, 0.098], [0.208, 0.086]], 36)
	_ws._mesh(_muddy(tyre, Color("151617"), 0.55, place), _matt, Vector3.ZERO, w)
	var rim := Shapes.turned([[0.210, 0.086], [0.200, 0.088], [0.190, 0.046], [0.166, 0.032], [0.120, 0.050], [0.090, 0.044], [0.070, 0.046], [0.064, 0.092 if at.z > 0.0 else 0.060], [0.050, 0.100 if at.z > 0.0 else 0.066], [0.0, 0.101 if at.z > 0.0 else 0.067]], 36)
	_ws._mesh(_muddy(rim, Color("9a9d9b"), 0.45, place), _matt, Vector3.ZERO, w)
	for i in 6:
		var a := i * TAU / 6.0
		_ws._box(Vector3(0.036, 0.006, 0.050), Vector3(cos(a) * 0.148, 0.043, sin(a) * 0.148), _rubber, w, 0.0).rotation = Vector3(0, -a, 0.35)
		_ws._cylinder(0.012, 0.026, Vector3(cos(a + 0.52) * 0.082, 0.052, sin(a + 0.52) * 0.082), _steel, w, -1.0, 6)
	for i in 28:  # the tread
		var a := i * TAU / 28.0
		for x: float in [-0.052, 0.052]:
			_ws._box(Vector3(0.010, 0.050, 0.040), Vector3(cos(a) * WHEEL, x, sin(a) * WHEEL), _rubber, w, 0.0).rotation.y = -a


## As _soil(), but with the same amount all round.
func _muddy(arrays: Array, c: Color, much: float, at: Transform3D) -> Array:
	var colors := PackedColorArray()
	for p: Vector3 in arrays[Mesh.ARRAY_VERTEX]:
		colors.append(dirty(c, clampf(much + _speck(at * p, 6.0) * 0.9, 0.0, 1.0)))
	arrays[Mesh.ARRAY_COLOR] = colors
	return arrays


## What you see of its lamps from far away, when they are lit. Each only shows from the side that it shines to.
func _build_lights(n: Node3D) -> void:
	lights = _ws._on(n, Vector3.ZERO)
	_ws._moving.append(lights)
	_glare = _ws._flat(Color.WHITE)
	_glare.albedo_texture = Shapes.radial(Color.WHITE, Color(1, 1, 1, 0), 0.25)
	_glare.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	for s: float in [-1.0, 1.0]:
		for q: Array in [[Vector3(s * 0.60, 0.93, 2.42), 1.9, Color("fff0cc")], [Vector3(s * 0.70, 0.92, -2.46), 1.3, Color("ff2a1c")]]:
			var glow := _ws._quad(Vector2.ONE * q[1], q[0], _glare, lights)
			if q[0].z < 0.0:
				glow.rotation.y = PI
			var colors := PackedColorArray()
			colors.resize((glow.arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size())
			colors.fill(q[2])
			glow.arrays[Mesh.ARRAY_COLOR] = colors
	lights.visible = false


## How bright they are, 0 to 1.
func dim(lit: float) -> void:
	_glare.albedo_color.a = lit


# --- the roof, and what is on it ---

func _build_roof(n: Node3D) -> void:
	var edge := PackedVector3Array()
	for right: float in [1.0, -1.0]:
		var there: Array[Vector3] = []
		for i in 8:
			there.append(tail(right * i / 8.0, EAVE))
		for i in 5:
			there.append(bend(1.0 - i / 4.0, EAVE, right, false))
		for s in stops(-FAR, FAR, 0.2).slice(1, -1):
			there.append(side(s, EAVE, right))
		for i in 5:
			there.append(bend(i / 4.0, EAVE, right, true))
		for i in range(7, 0, -1):
			there.append(nose(right * i / 8.0, EAVE))
		if right < 0.0:
			there.reverse()
			there.insert(0, nose(0.0, EAVE))
			there.pop_back()
		edge.append_array(there)
	var loops := [edge]
	for q: Array in [[0.985, 0.030], [0.955, 0.056], [0.89, 0.080], [0.75, 0.104], [0.50, 0.128], [0.25, 0.144], [0.01, 0.150]]:
		var row := PackedVector3Array()
		for p in edge:
			row.append(Vector3(p.x * q[0], EAVE + q[1], -0.26 + (p.z + 0.26) * (1.0 - (1.0 - q[0]) * (0.5 if q[0] > 0.8 else 1.0))))
		loops.append(row)
	_ws._mesh(_soil(Hatchback.band(loops, Vector3(0, 1.0, 0), 0.8), PAINT), _body, Vector3.ZERO, n)
	# The gutter.
	var gutter := edge.duplicate()
	gutter.append(edge[0])
	_line(gutter, _black, n, 0.009)


func _build_load(n: Node3D) -> void:
	# A rack: two rails on feet that hold on to the gutter, with bars across.
	const TOP := 2.085
	for s: float in [-1.0, 1.0]:
		_ws._rod(Vector3(s * 0.66, TOP, 0.98), Vector3(s * 0.66, TOP, -1.97), 0.014, _steel, n)
		for z: float in [0.93, -0.02, -0.97, -1.92]:
			_ws._rod(Vector3(s * 0.735, EAVE + 0.005, z), Vector3(s * 0.66, TOP, z), 0.013, _black, n)
	for i in 6:
		_ws._rod(Vector3(-0.66, TOP, 0.93 - i * 0.57), Vector3(0.66, TOP, 0.93 - i * 0.57), 0.014, _steel, n)
	# A ladder, in two parts that slide.
	var alu := _ws._mat(Color("a3a8a8"), 0.35)
	for k in 2:
		var y := TOP + 0.045 + k * 0.062
		var wide := 0.20 - k * 0.028
		var z := -0.55 + k * 0.10
		for s: float in [-1.0, 1.0]:
			_ws._box(Vector3(0.024, 0.056, 3.20), Vector3(-0.36 + s * wide, y, z), alu, n, 0.004)
		for i in 11:
			_ws._rod(Vector3(-0.36 - wide, y, z - 1.45 + i * 0.29), Vector3(-0.36 + wide, y, z - 1.45 + i * 0.29), 0.013, alu, n)
	# Both are tied to the bars.
	for z: float in [0.36, -1.35]:
		strap([Vector3(-0.60, TOP, z), Vector3(-0.575, TOP + 0.075, z), Vector3(-0.545, TOP + 0.137, z), Vector3(-0.175, TOP + 0.137, z), Vector3(-0.145, TOP + 0.075, z), Vector3(-0.12, TOP, z)], n, _rubber, 1)
		var over: Array[Vector3] = [Vector3(0.52 - 0.075, TOP, z)]
		for i in 9:
			over.append(Vector3(0.52 - cos(i * PI / 8.0) * 0.068, TOP + 0.080 + sin(i * PI / 8.0) * 0.068, z))
		over.append(Vector3(0.52 + 0.075, TOP, z))
		strap(over, n, _rubber)
	# A tube for long things, with a lid at each end.
	_ws._barrel(Vector3(0.52, TOP + 0.080, 0.58), Vector3(0.52, TOP + 0.080, -1.82), 0.065, _ws._mat(Color("6c7173"), 0.6), n, 20)
	for z: float in [0.58, -1.82]:
		_ws._barrel(Vector3(0.52, TOP + 0.080, z - 0.025), Vector3(0.52, TOP + 0.080, z + 0.025), 0.070, _black, n, 20)
	# The amber lamp that turns, on a foot. It is off.
	var beacon := Vector3(0, 1.955, 1.10)
	_ws._mesh(Shapes.turned([[0.092, -0.03], [0.092, 0.040], [0.080, 0.050], [0.070, 0.050]], 24), _black, beacon, n)
	_ws._mesh(Shapes.turned([[0.074, 0.048], [0.072, 0.135], [0.060, 0.158], [0.030, 0.170], [0.0, 0.172]], 24), _ws._mat(Color("b8641a"), 0.15), beacon, n)
	# The aerial of its radio.
	_ws._cylinder(0.018, 0.04, Vector3(-0.55, 1.915, 1.05), _black, n, 0.012, 12)
	_ws._rod(Vector3(-0.55, 1.92, 1.05), Vector3(-0.55, 2.75, 0.91), 0.0035, _black, n, 0.002)
	# Whose it is.
	for right: float in [-1.0, 1.0]:
		var on := func(s: float, y: float) -> Vector3: return side(s, y, right)
		letters("R.R.O.", off(on, -1.24, 1.52, 0.002), 0.25, Color("2c3f63"), right, n).rotation.x = -0.13
