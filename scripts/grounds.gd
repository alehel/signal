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
const RIFFLES := 36.0      ## From one place where it is quick to the next.
const REACH := 4.6         ## How close to the middle of it you can walk, but for BODY in floor_plan.gd.

const LANDING := Rect2(3.2, -2.05, 1.9, 1.2)  ## In front of the door, as high as the floor.
const STEP := 0.3          ## One more step leads down from there.
const BESIDE := 1.75       ## From the middle of the road to the fence.
const FARM_GATE := 0.28    ## How far along the road to the coast its gate is. You can't open that one.
const GATE := 0.9          ## The same for the gate to the dishes, on the road that leads there.
const GATE_HALF := 1.95
const GATE_FAR := 1.75     ## How far that one opens, in radians.
const FARM_FAR := 1.6      ## And the farm gate, for the van.
const SWING_SEC := 2.6
const CODE := [1, 0, 2, 6]  ## NRK P3 is on 102,6 there. An e-mail hints at it (Console.MAIL). The radio in the bedroom (models/radio.gd) is on that channel, and the note by it has the number.
const SMALL_CAR := Rect2(-0.845, -2.015, 1.69, 4.03)  ## The same of the small one, which stands
const SMALL_CAR_AT := Vector2(13.3, -4.6)  ## beside the way out of the garage,
const SMALL_CAR_TURN := PI + 0.10          ## with its back to the station.
const DISH_ROOM := 5.5     ## From the middle of the big dish to the edge of its foot.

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
	float riffle = COLOR.r;  // where it is quick and broken; between those it is smooth
	wave *= mix(0.55, 1.5, riffle);
	vec3 n = normalize(vec3(wave.x, 1.6, wave.y));
	vec3 eye = normalize(CAMERA_POSITION_WORLD - at);
	float slant = pow(1.0 - clamp(dot(n, eye), 0.0, 1.0), 4.0);
	vec3 color = mix(vec3(0.004, 0.011, 0.016), vec3(0.045, 0.105, 0.150), slant);
	// Over the edge of the bed you see the stones in it.
	float shallow = exp(-COLOR.g * 4.2) * (1.0 - slant);
	float bed = texture(grain, UV * 1.1 + wave * 0.05).g;
	color = mix(color, mix(vec3(0.008, 0.010, 0.010), vec3(0.040, 0.045, 0.043), bed), shallow * 0.7);
	// The moon in the ripples, and white water where it runs over stones.
	float glint = pow(max(dot(reflect(-eye, n), moon), 0.0), 60.0);
	color += vec3(0.62, 0.74, 0.86) * glint * 0.8;
	float foam = smoothstep(0.78 - 0.22 * riffle, 0.92 - 0.14 * riffle, c.g * 0.5 + b.r * 0.5 + (a.b - 0.5) * 0.7) * (0.15 + 0.85 * riffle) * (0.35 + 0.65 * middle);
	color = mix(color, vec3(0.16, 0.22, 0.27), foam * 0.55);
	ALBEDO = color * light;
}"

## Sawn wood that has turned grey. UV is metres along it and across, and COLOR.a how high above the ground:
## it has cracks and knots, lichen, and it is dark and green at the foot.
const TIMBER := "shader_type spatial;
render_mode diffuse_lambert;
uniform sampler2D grain : filter_linear_mipmap_anisotropic, repeat_enable;
varying vec2 at;
varying float high;
void vertex() {
	at = UV;
	high = COLOR.a * 2.4 - 0.6;
}
void fragment() {
	vec3 fibre = texture(grain, vec2(at.x * 0.13, at.y * 3.1)).rgb;
	vec3 patchy = texture(grain, at * vec2(0.35, 0.9) + 0.4).rgb;
	vec3 c = pow(COLOR.rgb, vec3(2.2)) * (0.55 + 0.9 * fibre.r);
	c *= 1.0 - 0.55 * smoothstep(0.60, 0.72, fibre.b);
	float cell = floor(at.x / 0.7);
	vec2 who = fract(sin(vec2(cell * 12.99, cell * 78.23)) * 43758.5);
	vec2 knot = vec2(at.x - (cell + 0.2 + 0.6 * who.x) * 0.7, at.y - (who.y - 0.5) * 0.07);
	c *= mix(0.35, 1.0, smoothstep(0.008, 0.016, length(knot * vec2(0.6, 1.0))));
	c = mix(c, vec3(0.20, 0.23, 0.17), 0.6 * smoothstep(0.56, 0.66, patchy.b));
	c = mix(c, vec3(0.035, 0.045, 0.025), 0.8 * smoothstep(0.30, 0.0, high + (patchy.r - 0.5) * 0.3));
	ALBEDO = c;
	ROUGHNESS = 0.95;
}"

const CELLS := 260         ## The land around the station, in metres.
static var _channel := PackedFloat32Array()  ## For each of those: how far it is from the middle of the river,
static var _surface := PackedFloat32Array()  ## and how high the water is there.

var gate_open := false   ## Whether you have opened the one to the dishes.
var water: ShaderMaterial
var dials := [0, 0, 0, 0]
var small_car: Node3D

var _st: Station
var _dice := RandomNumberGenerator.new()
var _root: Node3D        ## What moves, or changes.
var _gate: Node3D
var _part := 0.0         ## How far that has opened, 0 to 1.
var _farm: Node3D        ## The gate across the road to the coast,
var _farm_part := 0.0    ## and the same for that.
var _propped := [false, false]  ## Whether each of them stands open for the van; see departure.gd.
var _lock: GateLock
var _lock_at: Node3D     ## Where that is.


func _init(station: Station) -> void:
	_st = station
	_dice.seed = 23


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


## How far along it each of those points is.
static func lengths(path: PackedVector2Array) -> PackedFloat32Array:
	var all := PackedFloat32Array([0.0])
	for i in path.size() - 1:
		all.append(all[i] + path[i].distance_to(path[i + 1]))
	return all


## Whether the river is quick and shallow that far along it, 0 to 1. That comes every six widths or so.
static func riffle(gone: float) -> float:
	return pow(0.5 + 0.5 * sin(gone / RIFFLES * TAU), 3.0)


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
	far += 0.30 * sin(at.x * 0.9 + at.y * 0.6) + 0.10 * sin(at.x * 2.1 - at.y * 1.7)  # so that the edge isn't even
	if far >= BANK:
		return land
	return lerpf(_surface[k] - DEEP, land, smoothstep(HALF, BANK, far))


## How far a place that is `high` lies above the water next to it: 1 is a metre, or no water near.
static func above_water(at: Vector2, high: float) -> float:
	var cell := Vector2i(at.round()) + Vector2i.ONE * (CELLS / 2)
	if cell.x < 0 or cell.y < 0 or cell.x >= CELLS or cell.y >= CELLS or _channel[cell.y * CELLS + cell.x] > BANK + 1.0:
		return 1.0
	return clampf(high - _surface[cell.y * CELLS + cell.x], 0.0, 1.0)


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
	all.append(_turned(SMALL_CAR, SMALL_CAR_AT, SMALL_CAR_TURN))
	all.append(_turned(Rect2(-PowerCabinet.SIZE.x * 0.5 - 0.1, -PowerCabinet.SIZE.z, PowerCabinet.SIZE.x + 0.2, PowerCabinet.SIZE.z), Power.AT, 0.0))
	# The steps up to the door of the big dish.
	all.append(_turned(Rect2(-0.9, 0.0, 1.8, 6.4), Station.DISH_AT, atan2(RadioTelescope.WAY_IN.x, RadioTelescope.WAY_IN.z)))
	# The doors of the cabinet, when they are open.
	for s: float in [-1.0, 1.0]:
		var hinge := Power.AT + Vector2(s * PowerCabinet.SIZE.x * 0.5, 0)
		all.append(_bar(hinge, hinge + Vector2(-s * cos(Power.OPEN), sin(Power.OPEN)) * PowerCabinet.SIZE.x * 0.5))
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
	_park()


func nodes() -> Array[Node3D]:
	return [_root]


func _foot(at: Vector2, up := 0.0) -> Vector3:
	return Vector3(at.x, _st.height_at(at) + up, at.y)


## The small car, on ground that falls a little. It is merged by itself, so that it is only drawn when it is in view, and
## so that it can fall in one piece: see ruin.gd.
func _park() -> void:
	var at := SMALL_CAR_AT
	var x := Vector2(1.2, 0)
	var z := Vector2(0, 1.2)
	var up := Vector3(_st.height_at(at - x) - _st.height_at(at + x), 2.4, _st.height_at(at - z) - _st.height_at(at + z))
	small_car = _st._stand(_foot(at), up, Basis(Vector3.UP, SMALL_CAR_TURN).x, _root)
	_st._moving.append(small_car)
	Hatchback.new(_st).build(small_car, false)


func _build_water() -> void:
	var levels := _levels(_st.land_at)
	const ACROSS := [-4.2, -3.4, -3.0, -2.6, -1.3, 0.0, 1.3, 2.6, 3.0, 3.4, 4.2]
	var lines: Array[PackedVector2Array] = []
	for off: float in ACROSS:
		lines.append(_along(off))
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	var colors := PackedColorArray()  # how quick the water is, and how deep
	var path := course()
	var gone := lengths(path)
	for i in path.size():
		for k in ACROSS.size():
			verts.append(Vector3(lines[k][i].x, levels[i], lines[k][i].y))
			normals.append(Vector3.UP)
			uvs.append(Vector2(ACROSS[k], gone[i]))
			colors.append(Color(riffle(gone[i]), clampf((levels[i] - _st.height_at(lines[k][i])) / 0.6, 0.0, 1.0), 0))
			if i > 0 and k > 0:
				var n := i * ACROSS.size() + k
				var m := n - ACROSS.size()
				indices.append_array([m - 1, m, n, m - 1, n, n - 1])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = indices
	var shader := Shader.new()
	shader.code = WATER
	var m := ShaderMaterial.new()
	m.shader = shader
	m.set_shader_parameter("grain", _st.wilds.grain)
	m.set_shader_parameter("moon", _st.sky.moon)
	water = m
	_st._mesh(arrays, m)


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


## Posts and three rails along a line, from its first point to its last. It has stood for a while: the wood
## has gone grey, and the posts lean a little.
func _rails(line: PackedVector2Array, wood: Material) -> void:
	const APART := 2.3
	const HIGH := 1.25
	var nail := _st._mat(Color("4a3a30"))
	var last := []
	for i in line.size() - 1:
		var way := (line[i + 1] - line[i]).normalized()
		var count := maxi(1, roundi(line[i].distance_to(line[i + 1]) / APART))
		for k in count + (1 if i == line.size() - 2 else 0):
			var is_end := i == 0 and k == 0 or k == count
			var post := _foot(line[i].lerp(line[i + 1], float(k) / count))
			var up := Vector3(_dice.randfn(0.0, 0.018), 1.0, _dice.randfn(0.0, 0.018)) if not is_end else Vector3.UP
			var along := Vector3(way.x, 0, way.y)
			var road := Vector3(-way.y, 0, way.x)  # the side of it that the rails are on
			_timber(post - up * 0.35, post + up * (HIGH + _dice.randf_range(-0.04, 0.04)), Vector2(0.10, 0.10), along, post.y, wood)
			var marks := []
			for y: float in [0.38, 0.76, 1.12]:
				marks.append(post + up * (y + _dice.randf_range(-0.012, 0.012)) + road * 0.0625)
				for s: float in [-0.03, 0.03]:
					_st._box(Vector3(0.009, 0.009, 0.006), marks[-1] + Vector3(0, s, 0) + road * 0.014, nail, null, 0.0).rotation.y = atan2(road.x, road.z)
			if last:
				for y in 3:
					var a: Vector3 = last[y]
					var b: Vector3 = marks[y]
					var gap := (b - a).normalized() * 0.003
					if y == 0 and _dice.randf() < 0.08:
						b.y -= 0.06  # it has come loose
					_timber(a + gap, b - gap, Vector2(0.12, 0.025), Vector3.UP, (last[0].y + marks[0].y) * 0.5 - 0.38, wood)
			last = marks


## A sawn piece of wood from a to b. `size` is along `side`, and across that. `low` is where the ground is.
func _timber(a: Vector3, b: Vector3, size: Vector2, side: Vector3, low: float, m: Material) -> void:
	var long := a.distance_to(b)
	var z := (b - a).normalized()
	var x := (side - z * side.dot(z)).normalized()
	var arrays := Shapes.box(Vector3(size.x, size.y, long), 0.004)
	var uvs := PackedVector2Array()
	var colors := PackedColorArray()
	var shift := _dice.randf() * 90.0
	var c := Color("77766c").lerp(Color("948f80"), _dice.randf())
	for v: Vector3 in arrays[Mesh.ARRAY_VERTEX]:
		uvs.append(Vector2(v.z + shift, v.x + v.y))
		c.a = clampf((lerpf(a.y, b.y, v.z / long + 0.5) - low + 0.6) / 2.4, 0.0, 1.0)
		colors.append(c)
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_COLOR] = colors
	_st._mesh(arrays, m, (a + b) * 0.5).basis = Basis(x, z.cross(x), z)


## Steel posts with caps, in collars of concrete, and chain link between them. The corners have struts.
func _mesh_fence(line: PackedVector2Array, link: Material) -> void:
	const APART := 2.6
	const HIGH := 1.9
	var steel := _st._mat(Color("8f999d"), 0.6)
	var wire := _st._mat(Color("66717a"), 0.6)
	var stone := _st._mat(Color("8b8c86"))
	var last := Vector3.INF
	for i in line.size() - 1:
		var count := maxi(1, roundi(line[i].distance_to(line[i + 1]) / APART))
		for k in count + (1 if i == line.size() - 2 else 0):
			var post := _foot(line[i].lerp(line[i + 1], float(k) / count))
			_st._rod(post - Vector3(0, 0.25, 0), post + Vector3(0, HIGH + 0.05, 0), 0.030, steel)
			_st._cylinder(0.036, 0.03, post + Vector3(0, HIGH + 0.06, 0), steel, null, 0.02, 8)
			_st._cylinder(0.11, 0.26, post - Vector3(0, 0.07, 0), stone, null, 0.10, 10)
			if last.is_finite():
				WireGate.wires(_st, last, post, HIGH, wire, link, null)
				if k == 1 or count == 1:  # a strut from each corner
					_st._rod(last + Vector3(0, HIGH * 0.85, 0), last.lerp(post, 0.55) + Vector3(0, 0.05, 0), 0.018, steel)
			last = post


func _build_fences() -> void:
	var wood := ShaderMaterial.new()
	wood.shader = Shader.new()
	wood.shader.code = TIMBER
	wood.set_shader_parameter("grain", _st.wilds.grain)
	var line := fence()
	var farm := farm_posts()
	var cut := line.find(farm[0])
	_rails(line.slice(0, cut + 1), wood)
	_rails(line.slice(cut + 1), wood)
	_rails(side_fence(), wood)
	_build_poles()
	var link := WireGate.link()
	for part in ring():
		_mesh_fence(part, link)
	# Two heavy posts for the farm gate.
	for p in farm:
		_timber(_foot(p, -0.4), _foot(p, 1.5), Vector2(0.18, 0.18), Vector3.RIGHT, _foot(p).y, wood)
	var from := _foot(farm[0])
	_farm = _st._on(_root, from, -(farm[1] - farm[0]).angle())
	_st._moving.append(_farm)
	FarmGate.new(_st).build(_farm, farm[0].distance_to(farm[1]), _foot(farm[1]).y - from.y)


## Red poles along the road, for whoever has to clear the snow.
func _build_poles() -> void:
	const APART := 20.0
	var red := _st._mat(Color("a8322a"), 0.6)
	var pale := _st._mat(Color("cfd2cc"), 0.6)
	for i in 5:
		var k := 0.06 + i * APART / 100.0
		var foot := _foot(_left_of(Station._road, k, -1.5))
		if above_water(Vector2(foot.x, foot.z), foot.y) < 0.4:
			continue
		var up := Vector3(_dice.randfn(0.0, 0.035), 1.0, _dice.randfn(0.0, 0.035)).normalized()
		_st._rod(foot - up * 0.2, foot + up * 2.0, 0.013, red)
		_st._rod(foot + up * 1.72, foot + up * 1.82, 0.0145, pale)


## Two posts, the gate between them, and the lock on the post on the right.
func _build_gate() -> void:
	var steel := _st._mat(Color("8f999d"), 0.6)
	var posts := gate_posts()
	for p in posts:
		_st._box(Vector3(0.13, 2.5, 0.13), _foot(p, 0.85), steel, null, 0.008)
	var a := _foot(posts[0])
	var b := _foot(posts[1])
	var turn := -(posts[1] - posts[0]).angle()
	_gate = _st._on(_root, a, turn)
	_st._moving.append(_gate)
	WireGate.new(_st).build(_gate, posts[0].distance_to(posts[1]), b.y - a.y)
	_lock_at = _st._on(_root, b + Vector3(0, 1.30, 0) + Vector3(0.0, 0.0, 0.075).rotated(Vector3.UP, turn), turn)
	_lock = GateLock.new(_st)
	_lock.build(_lock_at)
	show_outside(_lock_at)
	# A lamp under its roof, so that you can read the wheels.
	lamp(_st, _lock_at.transform * Vector3(0.0, 0.20, 0.42), 0.55, 2.6)


## Lets the moon and the lamps out there light the letters on something. The rest of it follows from
## Station._build_outside().
static func show_outside(n: Node3D) -> void:
	for label: Label3D in n.find_children("*", "Label3D", true, false):
		label.layers = Station.OUTSIDE


## A small warm light out there.
static func lamp(st: Station, at: Vector3, energy: float, reach: float) -> void:
	var light := st._omni(at, Color("ffe2b0"), energy, reach)
	light.light_cull_mask = Station.OUTSIDE
	light.light_specular = 0.2


# --- using it ---

func things() -> Array:
	return [] if gate_open else ["wheel 0", "wheel 1", "wheel 2", "wheel 3", "gate bolt"]


func has(thing: String) -> bool:
	return thing.begins_with("wheel ") or thing == "gate bolt"


## Where --autoplay stands to use the lock.
func stop() -> Vector2:
	var bolt := _lock_at.transform * GateLock.BOLT
	return Vector2(bolt.x, bolt.z + 0.85)


func box(thing: String) -> AABB:
	if thing == "gate bolt":
		var bolt := _lock_at.transform * GateLock.BOLT
		return AABB(bolt, Vector3.ZERO).grow(0.045).expand(bolt + Vector3(0.09, 0, 0)).expand(bolt - Vector3(0.09, 0, 0))
	return AABB(_lock_at.transform * GateLock.wheel_at(int(thing[-1])), Vector3.ZERO).grow(0.040)


## Turns a wheel to its next number, or tries the handle. Returns whether that opened the gate.
func use(thing: String) -> bool:
	if thing == "gate bolt":
		if dials != CODE:
			return false
		gate_open = true
		_lock.unlock()
		return true
	var i := int(thing[-1])
	dials[i] = (dials[i] + 1) % 10
	_lock.turn(i, dials[i])
	return false


## Lets the gate to the dishes and the farm gate stand open for the van, or fall shut. If the van isn't on its way,
## that happens at once. You can't get through either: the lock is not open, and the van is gone before you are there.
func prop_open(gate: bool, farm: bool) -> void:
	_propped = [gate, farm]
	if _st.departure.state != "driving":
		swing(INF)


## Moves the gates that are on their way.
func swing(delta: float) -> void:
	var farm := float(_propped[1])
	if _farm_part != farm:
		_farm_part = move_toward(_farm_part, farm, delta / SWING_SEC)
		var ends := farm_posts()
		_farm.rotation.y = -(ends[1] - ends[0]).angle() + smoothstep(0.0, 1.0, _farm_part) * FARM_FAR
	var to := float(gate_open or _propped[0])
	if _part == to:
		return
	_part = move_toward(_part, to, delta / SWING_SEC)
	_st.plan.is_gate_open = gate_open and _part > 0.8  # or you would walk through it
	var posts := gate_posts()
	_gate.rotation.y = -(posts[1] - posts[0]).angle() + smoothstep(0.0, 1.0, _part) * GATE_FAR
