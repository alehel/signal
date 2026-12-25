class_name Grounds
extends RefCounted
## The way from the front door to the big dish, for when you have to go there: the steps, the road
## between a fence and a river, and the gate to the dishes, which has a lock with a code.
##
## The fence is on the left of the road, and there is one around the dishes. On the right, the river
## keeps you from the mountains. So you can't get lost, or see the edge of the land from close by.
## What is at the end of the road is in power.gd, and the land itself in wilds.gd.
##
## Places are where things really are, seen from above: x and z.

## The river, from the woods behind the station down to the fjord.
const COURSE: Array[Vector2] = [Vector2(62, 62), Vector2(45, 34), Vector2(32, 14), Vector2(23.5, -4), Vector2(18.5, -19), Vector2(11, -33), Vector2(1, -44),
	Vector2(-7.5, -57), Vector2(-10.5, -72), Vector2(-7, -88), Vector2(-2.5, -101), Vector2(-2, -122)]
const PIECES := 8          ## Pieces between two points of that.
const HALF := 1.2          ## From the middle of the river to where its bed starts to rise,
const BANK := 4.8          ## and to where the bank is as high as the land.
const DEEP := 0.5
const LOW := 0.5           ## How far the water is below the land next to it, at least.
const REACH := 4.6         ## How close to the middle of it you can walk, but for BODY in floor_plan.gd.

const LANDING := Rect2(3.2, -2.05, 1.9, 1.2)  ## In front of the door, as high as the floor.
const STEP := 0.3          ## One more step leads down from there.
const BESIDE := 1.75       ## From the middle of the road to the fence.
const FARM_GATE := 0.28    ## How far along the road to the coast its gate is. That one stays shut.
const GATE := 0.9          ## The same for the gate to the dishes, on the road that leads there.
const GATE_HALF := 1.95
const GATE_FAR := 1.75     ## How far that one opens, in radians.
const SWING_SEC := 2.6
const CODE := [1, 0, 2, 6]  ## NRK P3 is on 102,6 there. An e-mail hints at it (Console.MAIL). The radio in the bedroom (models/radio.gd) is on that channel, and the note by it has the number.
const DISH_ROOM := 5.5     ## From the middle of the big dish to the edge of its foot.
const LOCK_SHEET := Vector2i(640, 256)
const SIGN := Rect2(0, 0, 640, 256)

const WATER := "shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D grain : filter_linear_mipmap, repeat_enable;
uniform vec3 moon;
uniform float light = 1.0;
varying vec3 at;
void vertex() {
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	// UV is metres across and along. The water runs down along it, faster in the middle.
	float middle = 1.0 - smoothstep(0.3, 2.8, abs(UV.x));
	vec2 p = UV * vec2(0.34, 0.13);
	vec3 a = texture(grain, p + vec2(0.0, -TIME * 0.085)).rgb;
	vec3 b = texture(grain, p * 2.3 + vec2(0.31, -TIME * 0.17)).rgb;
	vec3 c = texture(grain, UV * vec2(0.9, 0.5) + vec2(0.0, -TIME * 0.42)).rgb;
	vec2 wave = (a.rg - 0.5) * 0.55 + (b.gr - 0.5) * 0.35 + (c.rb - 0.5) * 0.16;
	vec3 n = normalize(vec3(wave.x, 1.6, wave.y));
	vec3 eye = normalize(CAMERA_POSITION_WORLD - at);
	float slant = pow(1.0 - clamp(dot(n, eye), 0.0, 1.0), 4.0);
	vec3 color = mix(vec3(0.004, 0.011, 0.016), vec3(0.045, 0.105, 0.150), slant);
	// The moon in the ripples, and white water where it runs over stones.
	float glint = pow(max(dot(reflect(-eye, n), moon), 0.0), 60.0);
	color += vec3(0.62, 0.74, 0.86) * glint * 0.8;
	float foam = smoothstep(0.62, 0.80, c.g * 0.5 + b.r * 0.5 + (a.b - 0.5) * 0.7) * (0.35 + 0.65 * middle);
	color = mix(color, vec3(0.16, 0.22, 0.27), foam * 0.55);
	ALBEDO = color * light;
}"

const CELLS := 260         ## The land around the station, in metres.
static var _channel := PackedFloat32Array()  ## For each of those: how far it is from the middle of the river,
static var _surface := PackedFloat32Array()  ## and how high the water is there.

var gate_open := false
var water: ShaderMaterial
var dials := [0, 0, 0, 0]

var _st: Station
var _root: Node3D        ## What moves, or changes.
var _gate: Node3D
var _part := 0.0         ## How far that has opened, 0 to 1.
var _digits: Array[Label3D] = []
var _dial_at: Array[Vector3] = []
var _bolt_at := Vector3.ZERO
var _lamp: StandardMaterial3D


func _init(station: Station) -> void:
	_st = station


# --- the river ---

## Points along the middle of the river, from its start.
static func course() -> PackedVector2Array:
	var points := PackedVector2Array()
	var last := COURSE.size() - 1
	for i in last:
		for k in PIECES:
			points.append(COURSE[i].cubic_interpolate(COURSE[i + 1], COURSE[maxi(i - 1, 0)], COURSE[mini(i + 2, last)], float(k) / PIECES))
	points.append(COURSE[last])
	return points


## The same, moved sideways: more than 0 is towards the road.
static func _along(off: float) -> PackedVector2Array:
	var path := course()
	var moved := PackedVector2Array()
	for i in path.size():
		var way := (path[mini(i + 1, path.size() - 1)] - path[maxi(i - 1, 0)]).normalized()
		moved.append(path[i] + Vector2(way.y, -way.x) * off)
	return moved


## Works out the shape of the river bed. `land` gives the height of the land without it. Water only
## runs down, so it is never higher than it was further up.
static func dig(land: Callable) -> void:
	if _channel:
		return
	_channel.resize(CELLS * CELLS)
	_channel.fill(INF)
	_surface.resize(CELLS * CELLS)
	var path := course()
	var levels := _levels(land)
	for i in path.size() - 1:
		var a := path[i]
		var b := path[i + 1]
		var from := Vector2i((a.min(b) - Vector2.ONE * (BANK + 2.0)).floor()) + Vector2i.ONE * (CELLS / 2)
		var to := Vector2i((a.max(b) + Vector2.ONE * (BANK + 2.0)).ceil()) + Vector2i.ONE * (CELLS / 2)
		for z in range(maxi(from.y, 0), mini(to.y, CELLS - 1) + 1):
			for x in range(maxi(from.x, 0), mini(to.x, CELLS - 1) + 1):
				var at := Vector2(x - CELLS / 2, z - CELLS / 2)
				var near := Geometry2D.get_closest_point_to_segment(at, a, b)
				var cell := z * CELLS + x
				if at.distance_to(near) < _channel[cell]:
					_channel[cell] = at.distance_to(near)
					_surface[cell] = lerpf(levels[i], levels[i + 1], a.distance_to(near) / a.distance_to(b))


static func _levels(land: Callable) -> PackedFloat32Array:
	var path := course()
	var left := _along(4.0)
	var right := _along(-4.0)
	var levels := PackedFloat32Array()
	var least := INF
	for i in path.size():
		least = minf(least - 0.002, minf(land.call(path[i]), minf(land.call(left[i]), land.call(right[i]))) - LOW)
		levels.append(least)
	return levels


## The height of a place that is `land` high without the river.
static func carve(at: Vector2, land: float) -> float:
	var p := at + Vector2.ONE * (CELLS / 2)
	var cell := Vector2i(p.floor())
	if cell.x < 0 or cell.y < 0 or cell.x >= CELLS - 1 or cell.y >= CELLS - 1:
		return land
	var k := cell.y * CELLS + cell.x
	if _channel[k] > BANK + 1.5:  # INF as well
		return land
	var u := p.x - cell.x
	var v := p.y - cell.y
	var far := lerpf(lerpf(_channel[k], minf(_channel[k + 1], 9.0), u), lerpf(minf(_channel[k + CELLS], 9.0), minf(_channel[k + CELLS + 1], 9.0), u), v)
	if far >= BANK:
		return land
	return lerpf(_surface[k] - DEEP, land, smoothstep(HALF, BANK, far))


# --- where you can walk ---

static func _left_of(road: Callable, k: float, off := BESIDE) -> Vector2:
	var way: Vector2 = (road.call(k + 0.01) - road.call(k - 0.01)).normalized()
	return road.call(k) + Vector2(way.y, -way.x) * off


## The fence on the left, from the wall of the station to the gate of the dishes. The road to the
## coast goes through it, at the farm gate: that is between farm_posts().
static func fence() -> PackedVector2Array:
	var line := PackedVector2Array([Vector2(2.75, -0.95), Vector2(3.0, -9.0), Vector2(3.55, -17.0)])
	for i in 10:
		line.append(_left_of(Station._road, i * 0.05))
	for i in range(1, 6):
		line.append(_left_of(Station._road_out, i * FARM_GATE / 5.0))
	line.append(farm_posts()[1])
	for i in 5:
		line.append(_left_of(Station._road, lerpf(0.74, GATE, i / 4.0), lerpf(BESIDE, GATE_HALF, i / 4.0)))
	return line


static func farm_posts() -> PackedVector2Array:
	return [_left_of(Station._road_out, FARM_GATE), _left_of(Station._road_out, FARM_GATE, -BESIDE)]


## The two posts of the gate to the dishes: the left one, with the hinges, and the one with the lock.
static func gate_posts() -> PackedVector2Array:
	return [_left_of(Station._road, GATE, GATE_HALF), _left_of(Station._road, GATE, -GATE_HALF)]


## The fence around the dishes: from the lock to the river, and from the hinges round to the river.
static func ring() -> Array[PackedVector2Array]:
	var posts := gate_posts()
	return [PackedVector2Array([posts[1], Vector2(-20.5, -78.4), Vector2(-14.9, -78.6)]),
		PackedVector2Array([posts[0], Vector2(-34, -79.6), Vector2(-39.5, -84), Vector2(-43.5, -92), Vector2(-43, -102), Vector2(-37, -108.5), Vector2(-28, -109.5),
			Vector2(-20, -106), Vector2(-13, -103.4), Vector2(-6.9, -103)])]


## From the corner of the station to the river.
static func side_fence() -> PackedVector2Array:
	return [Vector2(12.6, -0.95), Vector2(18.4, -1.6)]


## All of it: from the station to the fence behind the dishes.
static func outline() -> PackedVector2Array:
	var all := fence()
	all.append_array(ring()[1].slice(1))
	var bank := _along(REACH)
	bank.reverse()
	for p in bank:
		if p.y > -103.0 and p.y < -1.6:
			all.append(p)
	var side := side_fence()
	side.reverse()
	all.append_array(side)
	all.append_array([Vector2(12.6, -0.85), Vector2(2.75, -0.85)])
	return all


## What is in the way out there. The gate is, too, open or shut.
static func blocks(is_open: bool) -> Array[PackedVector2Array]:
	var all: Array[PackedVector2Array] = []
	var line := ring()[0]
	for i in line.size() - 1:
		all.append(_bar(line[i], line[i + 1]))
	var posts := gate_posts()
	all.append(_bar(posts[0], _gate_end(GATE_FAR if is_open else 0.0)))
	var foot := PackedVector2Array()
	for i in 24:
		foot.append(Station.DISH_AT + Vector2.from_angle(i * TAU / 24.0) * (DISH_ROOM - FloorPlan.BODY))
	all.append(foot)
	all.append(_turned(Rect2(-0.85, -2.3, 1.7, 4.6), Station.CAR_AT, Station.CAR_TURN))
	all.append(_turned(Rect2(-Power.SIZE.x * 0.5 - 0.1, -Power.SIZE.z, Power.SIZE.x + 0.2, Power.SIZE.z), Power.AT, 0.0))
	# The doors of the cabinet, when they are open.
	for s: float in [-1.0, 1.0]:
		var hinge := Power.AT + Vector2(s * Power.SIZE.x * 0.5, 0)
		all.append(_bar(hinge, hinge + Vector2(-s * cos(Power.OPEN), sin(Power.OPEN)) * Power.SIZE.x * 0.5))
	# The rails on both sides of the steps.
	for x in [LANDING.position.x, LANDING.end.x]:
		all.append(_bar(Vector2(x, LANDING.end.y), Vector2(x, LANDING.position.y - STEP)))
	return all


static func _bar(a: Vector2, b: Vector2) -> PackedVector2Array:
	var side := (b - a).normalized().orthogonal() * 0.03
	return [a + side, b + side, b - side, a - side]


static func _turned(r: Rect2, at: Vector2, turn: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for corner: Vector2 in [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]:
		out.append(at + corner.rotated(-turn))
	return out


## Where the free end of the gate is when it is that far open. It swings away from you.
static func _gate_end(open: float) -> Vector2:
	var posts := gate_posts()
	return posts[0] + (posts[1] - posts[0]).rotated(-open)


## How high you stand at a place outside: on the steps, or on the ground. Your eyes come down evenly,
## from a little before the first step to a little after the last, and not with a jolt.
func floor_at(at: Vector2) -> float:
	var past := LANDING.position.y - at.y
	if at.x > LANDING.position.x and at.x < LANDING.end.x and past < STEP * 2.0 + 0.25:
		return Station.DOORSTEP * smoothstep(-0.4, STEP * 2.0 + 0.25, past)
	return _st.height_at(at)


# --- building it ---

func build() -> void:
	_root = Node3D.new()
	_st.add_child(_root)
	_build_water()
	_build_steps()
	_build_fences()
	_build_gate()


func nodes() -> Array[Node3D]:
	return [_root]


func _foot(at: Vector2, up := 0.0) -> Vector3:
	return Vector3(at.x, _st.height_at(at) + up, at.y)


func _build_water() -> void:
	var levels := _levels(_st.land_at)
	const ACROSS := [-4.2, -2.6, -1.3, 0.0, 1.3, 2.6, 4.2]
	var lines: Array[PackedVector2Array] = []
	for off: float in ACROSS:
		lines.append(_along(off))
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	var path := lines[3]
	var gone := 0.0
	for i in path.size():
		if i > 0:
			gone += path[i].distance_to(path[i - 1])
		for k in ACROSS.size():
			verts.append(Vector3(lines[k][i].x, levels[i], lines[k][i].y))
			normals.append(Vector3.UP)
			uvs.append(Vector2(ACROSS[k], gone))
			if i > 0 and k > 0:
				var n := i * ACROSS.size() + k
				var m := n - ACROSS.size()
				indices.append_array([m - 1, m, n, m - 1, n, n - 1])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = indices
	var shader := Shader.new()
	shader.code = WATER
	var m := ShaderMaterial.new()
	m.shader = shader
	m.set_shader_parameter("grain", _st.wilds.grain)
	m.set_shader_parameter("moon", _st.sky.moon)
	water = m
	_st._mesh(arrays, m)
	# Stones along the edge of it, and some in the middle.
	var dice := RandomNumberGenerator.new()
	dice.seed = 23
	for i in 150:
		var at := dice.randi_range(18, path.size() - 2)
		var off := dice.randf_range(1.7, 3.3) * (1.0 if dice.randf() < 0.5 else -1.0) if i % 5 else dice.randf_range(-1.2, 1.2)
		var side := path[at + 1] - path[at]
		var p := path[at] + side * dice.randf() + Vector2(side.y, -side.x).normalized() * off
		var r := dice.randf_range(0.14, 0.42)
		var stone := _st._ball(r, Vector3(p.x, maxf(_st.height_at(p), levels[at] - r * 0.35), p.y), _st._mat([Color("6f7678"), Color("858b8a"), Color("5b6365")][i % 3]), null, 7)
		stone.scale = Vector3(1.0, dice.randf_range(0.45, 0.7), dice.randf_range(0.7, 1.2))
		stone.rotation = Vector3(dice.randf_range(-0.2, 0.2), dice.randf() * TAU, 0)


## Concrete steps with a rail on each side, and a lamp over the door.
func _build_steps() -> void:
	var stone := _st._mat(Color("8b8c86"))
	var steel := _st._mat(Color("8f999d"), 0.5)
	var r := LANDING
	var low := Station.DOORSTEP - 0.3
	_st._box(Vector3(r.size.x, -low, r.size.y), Vector3(r.get_center().x, low * 0.5 - 0.004, r.get_center().y), stone, null, 0.012)
	_st._box(Vector3(r.size.x, -low - 0.175, STEP), Vector3(r.get_center().x, (low - 0.175) * 0.5, r.position.y - STEP * 0.5), stone, null, 0.012)
	for x in [r.position.x + 0.04, r.end.x - 0.04]:
		var top := Vector3(x, 0.92, r.end.y - 0.06)
		var edge := Vector3(x, 0.92, r.position.y + 0.04)
		var end := Vector3(x, 0.92 - 0.30, r.position.y - STEP - 0.12)
		_st._mesh(Shapes.tube([top, edge, end], 0.021, 1, 8), steel)
		_st._mesh(Shapes.tube([top - Vector3(0, 0.44, 0), edge - Vector3(0, 0.44, 0), end - Vector3(0, 0.44, 0)], 0.014, 1, 6), steel)
		for post: Vector3 in [top, edge, end]:
			_st._rod(Vector3(x, Station.DOORSTEP - 0.1 if post == end else -0.02, post.z), post, 0.019, steel)


## Posts and three rails along a line, from its first point to its last.
func _rails(line: PackedVector2Array, wood: Material) -> void:
	const APART := 2.3
	const HIGH := 1.25
	var last := Vector3.INF
	for i in line.size() - 1:
		var long := line[i].distance_to(line[i + 1])
		var count := maxi(1, roundi(long / APART))
		for k in count + (1 if i == line.size() - 2 else 0):
			var post := _foot(line[i].lerp(line[i + 1], float(k) / count))
			var turn := -(line[i + 1] - line[i]).angle()
			_st._box(Vector3(0.10, HIGH + 0.35, 0.10), post + Vector3(0, HIGH * 0.5 - 0.175, 0), wood, null, 0.0).rotation.y = turn
			if last.is_finite():
				for y in [0.38, 0.76, 1.12]:
					_plank(last + Vector3(0, y, 0), post + Vector3(0, y, 0), wood)
			last = post


func _plank(a: Vector3, b: Vector3, wood: Material) -> void:
	var it := _st._box(Vector3(0.035, 0.12, a.distance_to(b) + 0.06), (a + b) * 0.5, wood, null, 0.0)
	it.basis = Basis.looking_at(b - a)


## Steel posts with wire mesh between them.
func _mesh_fence(line: PackedVector2Array) -> void:
	const APART := 2.6
	const HIGH := 1.9
	var steel := _st._mat(Color("8f999d"), 0.6)
	var wire := _st._mat(Color("66717a"), 0.6)
	var last := Vector3.INF
	for i in line.size() - 1:
		var count := maxi(1, roundi(line[i].distance_to(line[i + 1]) / APART))
		for k in count + (1 if i == line.size() - 2 else 0):
			var post := _foot(line[i].lerp(line[i + 1], float(k) / count))
			_st._rod(post - Vector3(0, 0.25, 0), post + Vector3(0, HIGH + 0.05, 0), 0.034, steel)
			if last.is_finite():
				_wires(last, post, HIGH, wire, null)
			last = post


## Wire from one post to the next: thick ones along, and thin ones up.
func _wires(a: Vector3, b: Vector3, high: float, wire: Material, parent: Node3D) -> void:
	for y: float in [0.10, 0.46, 0.82, 1.18, 1.54, high]:
		if y <= high:
			_thread(a + Vector3(0, y, 0), b + Vector3(0, y, 0), 0.007, wire, parent)
	var count := roundi(a.distance_to(b) / 0.18)
	for i in range(1, count):
		var foot := a.lerp(b, float(i) / count)
		_thread(foot + Vector3(0, 0.10, 0), foot + Vector3(0, high, 0), 0.0035, wire, parent)


## A wire with only three sides.
func _thread(a: Vector3, b: Vector3, r: float, m: Material, parent: Node3D) -> void:
	var it := _st._cylinder(r, a.distance_to(b), (a + b) * 0.5, m, parent, -1.0, 3)
	it.quaternion = Quaternion(Vector3.UP, (b - a).normalized())


func _build_fences() -> void:
	var wood := _st._mat(Color("8b8574"))
	var line := fence()
	var farm := farm_posts()
	var cut := line.find(farm[0])
	_rails(line.slice(0, cut + 1), wood)
	_rails(line.slice(cut + 1), wood)
	_rails(side_fence(), wood)
	for part in ring():
		_mesh_fence(part)
	# The farm gate: bars between two heavy posts, and a chain.
	var steel := _st._mat(Color("8f999d"), 0.6)
	for p in farm:
		_st._box(Vector3(0.18, 1.9, 0.18), _foot(p, 0.55), wood, null, 0.01)
	var a := _foot(farm[0]).lerp(_foot(farm[1]), 0.05)
	var b := _foot(farm[0]).lerp(_foot(farm[1]), 0.95)
	for y in [0.25, 0.48, 0.71, 0.94, 1.2]:
		_st._rod(a + Vector3(0, y, 0), b + Vector3(0, y, 0), 0.022, steel)
	for k in [0.0, 0.5, 1.0]:
		var foot := a.lerp(b, k)
		_st._rod(foot + Vector3(0, 0.25, 0), foot + Vector3(0, 1.2, 0), 0.022, steel)
	_st._rod(a + Vector3(0, 0.25, 0), b + Vector3(0, 1.2, 0), 0.015, steel)
	_st._mesh(Shapes.tube([b + Vector3(-0.1, 0.94, 0.02), b + Vector3(0.0, 0.80, 0.06), _foot(farm[1], 0.95) + Vector3(0, 0, 0.10)], 0.014, 3, 6), _st._mat(Color("4a4f52"), 0.5))


## Two posts, the gate between them, a sign on it, and the lock on the post on the right.
func _build_gate() -> void:
	var steel := _st._mat(Color("8f999d"), 0.6)
	var wire := _st._mat(Color("66717a"), 0.6)
	var grey := _st._mat(Color("59686b"), 0.5)
	var dark := _st._mat(Color("17191a"))
	var posts := gate_posts()
	for p in posts:
		_st._box(Vector3(0.13, 2.5, 0.13), _foot(p, 0.85), steel, null, 0.008)
	var a := _foot(posts[0])
	var b := _foot(posts[1])
	var turn := -(posts[1] - posts[0]).angle()

	_gate = Node3D.new()
	_root.add_child(_gate)
	_st._moving.append(_gate)
	_gate.position = a
	_gate.rotation.y = turn
	var long := posts[0].distance_to(posts[1])
	var from := Vector3(0.12, 0.0, 0)
	var to := Vector3(long - 0.12, b.y - a.y, 0)
	for y in [0.14, 1.0, 1.86]:
		_st._rod(from + Vector3(0, y, 0), to + Vector3(0, y, 0), 0.024, steel, _gate)
	for k in [0.0, 0.5, 1.0]:
		var foot := from.lerp(to, k)
		_st._rod(foot + Vector3(0, 0.14, 0), foot + Vector3(0, 1.86, 0), 0.024, steel, _gate)
	_wires(from, to, 1.82, wire, _gate)
	var prints := _st._drawn(LOCK_SHEET, _draw_lock_sheet)
	var plate := from.lerp(to, 0.5) + Vector3(0, 1.36, 0.032)
	_st._box(Vector3(0.94, 0.39, 0.006), plate, steel, _gate, 0.002)
	_st._mesh(Shapes.sheet(Vector2(0.92, 0.368), _st._portion(SIGN, LOCK_SHEET), _st._level, 1), prints, plate + Vector3(0, 0, 0.0036), _gate)

	# The lock: a box on its own plate, turned to you, with four wheels and a handle.
	var box := Node3D.new()
	_root.add_child(box)
	box.position = b + Vector3(0, 1.30, 0) + Vector3(0.0, 0.0, 0.075).rotated(Vector3.UP, turn)
	box.rotation.y = turn
	_st._box(Vector3(0.46, 0.27, 0.07), Vector3(0.0, 0, 0.035), grey, box, 0.008)
	_st._box(Vector3(0.50, 0.03, 0.12), Vector3(0.0, 0.155, 0.055), grey, box, 0.004)  # a small roof
	_st._box(Vector3(0.345, 0.115, 0.006), Vector3(-0.02, 0.035, 0.071), dark, box, 0.002)
	for i in 4:
		var x := -0.02 + (i - 1.5) * 0.083
		var wheel := _st._cylinder(0.047, 0.066, Vector3(x, 0.035, 0.042), _st._mat(Color("c9c3ae"), 0.4), box, -1.0, 20)
		wheel.rotation.z = PI * 0.5
		var digit := _st._text("0", Vector3(x, 0.035, 0.0905), 0.075, Color("1c1f20"), box)
		digit.layers = Station.OUTSIDE
		_digits.append(digit)
		_dial_at.append(box.transform * Vector3(x, 0.035, 0.06))
	_st._cylinder(0.024, 0.03, Vector3(0.0, -0.078, 0.08), steel, box).rotation.x = PI * 0.5
	_st._box(Vector3(0.17, 0.032, 0.018), Vector3(0.0, -0.078, 0.102), _st._mat(Color("8f2f28"), 0.5), box, 0.006)
	_bolt_at = box.transform * Vector3(0.0, -0.078, 0.09)
	_lamp = _st._glow(Station.RED)
	_st._ball(0.012, Vector3(0.195, 0.075, 0.075), _lamp, box, 10)
	# A lamp under the roof, so that you can read the wheels.
	lamp(_st, box.transform * Vector3(0.0, 0.20, 0.42), 0.55, 2.6)


## A small warm light out there.
static func lamp(st: Station, at: Vector3, energy: float, reach: float) -> void:
	var light := st._omni(at, Color("ffe2b0"), energy, reach)
	light.light_cull_mask = Station.OUTSIDE
	light.light_specular = 0.2


func _draw_lock_sheet(c: Control) -> void:
	var ink := Station.PRINT
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Station.SIGN_WHITE)
	c.draw_rect(SIGN.grow(-9), Color("a8322a"), false, 7.0)
	_st._centred(c, "DISHES 1, 2 AND 3", 82, SIGN.size.x, 48, ink)
	_st._centred(c, "They move without warning", 140, SIGN.size.x, 33, ink)
	_st._centred(c, "Keep the gate shut", 188, SIGN.size.x, 33, ink)
	_st._centred(c, "R.R.O.", 228, SIGN.size.x, 20, Color("a8322a"))


# --- using it ---

func things() -> Array:
	return [] if gate_open else ["wheel 0", "wheel 1", "wheel 2", "wheel 3", "gate bolt"]


func has(thing: String) -> bool:
	return thing.begins_with("wheel ") or thing == "gate bolt"


## Where --autoplay stands to use the lock.
func stop() -> Vector2:
	return Vector2(_bolt_at.x, _bolt_at.z + 0.85)


func box(thing: String) -> AABB:
	if thing == "gate bolt":
		return AABB(_bolt_at, Vector3.ZERO).grow(0.045).expand(_bolt_at + Vector3(0.09, 0, 0)).expand(_bolt_at - Vector3(0.09, 0, 0))
	return AABB(_dial_at[int(thing[-1])], Vector3.ZERO).grow(0.040)


## Turns a wheel to its next number, or tries the handle. Returns whether that opened the gate.
func use(thing: String) -> bool:
	if thing == "gate bolt":
		if dials != CODE:
			return false
		gate_open = true
		_lamp.albedo_color = Color("5fe87c") * 0.3
		_lamp.emission = Color("5fe87c")
		return true
	var i := int(thing[-1])
	dials[i] = (dials[i] + 1) % 10
	_digits[i].text = str(dials[i])
	return false


## Moves the gate that is on its way.
func swing(delta: float) -> void:
	var to := float(gate_open)
	if _part == to:
		return
	_part = move_toward(_part, to, delta / SWING_SEC)
	_st.plan.is_gate_open = _part > 0.8  # or you would walk through it
	var posts := gate_posts()
	_gate.rotation.y = -(posts[1] - posts[0]).angle() + smoothstep(0.0, 1.0, _part) * GATE_FAR
