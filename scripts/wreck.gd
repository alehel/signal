class_name Wreck
extends Node3D
## The house at the very end: its roof cracks under your feet, and then it falls into the ground slab by slab,
## the ones furthest from you first.
##
## All that you see of the house from the roof is cut into small triangles beforehand, and every triangle
## belongs to a slab. Until it breaks it looks just like the house did, so it takes the place of that when you get
## up from the monitor. Then nothing has to be made, or compiled, at the moment it falls.

const SLAB := 1.7          ## Metres from the middle of one slab to the next, more or less.
const FINE := 0.6          ## No side of a triangle is longer than this.
const THICK := 0.28        ## Of the roof.
const RIM_IN := 0.01       ## How far in from the edge of the roof the sides of its slabs stay.
const HOLD_SEC := 1.7      ## How long the slab that you stand on holds,
const FIRST_SEC := 0.4     ## and the ones furthest away.
const FALL := 3.7          ## How fast it all falls: metres after one second. A bit slower than it really would.

const BROKEN := "shader_type spatial;
render_mode cull_disabled, diffuse_lambert;
uniform float rough = 0.95;
uniform bool is_rough = false;
uniform float specular = 0.5;
uniform vec4 paint : source_color = vec4(1.0);
uniform sampler2D bumps : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D grain : source_color, filter_linear_mipmap, repeat_enable, hint_default_white;
uniform vec3 density = vec3(1.0);
uniform vec3 offset = vec3(0.0);
uniform float since = -1.0;  // seconds since it began to break
uniform vec2 you;            // where you stand
uniform vec3 shine : source_color = vec3(0.0);  // what it gives off by itself, while the house has power
uniform bool only_shines = false;               // and whether that is all there is to see of it: a lit window
uniform float power = 1.0;
uniform bool is_window = false;
SEE_IN
varying vec3 was;
varying vec3 facing;
varying mat3 turning;
mat3 turned(vec3 axis, float a) {
	float s = sin(a);
	float c = cos(a);
	vec3 t = axis * (1.0 - c);
	return mat3(t.x * axis + vec3(c, s * axis.z, -s * axis.y), t.y * axis + vec3(-s * axis.z, c, s * axis.x), t.z * axis + vec3(s * axis.y, -s * axis.x, c));
}
void vertex() {
	was = VERTEX;
	facing = NORMAL;
	turning = mat3(1.0);
	if (since > 0.0) {
		vec3 middle = vec3(UV2.x, UV.x, UV2.y);
		vec3 who = fract(UV.y * vec3(1.0, 37.7, 91.3));
		float far = distance(middle.xz, you);
		float other = smoothstep(1.0, 3.0, far);  // yours falls straight down, with you on it
		float start = mix(HOLD, FIRST, smoothstep(0.0, 10.0, far)) + (who.x - 0.5) * 0.7 * other;
		float strain = smoothstep(0.0, start, since);
		float t = max(0.0, since - start);
		vec3 axis = normalize(vec3(who.y - 0.5, 0.15 * (who.x - 0.5), who.z - 0.5) + vec3(0.001, 0.0, 0.0));
		mat3 turn = turned(axis, strain * 0.13 * (0.3 + who.x) * mix(0.4, 1.0, other) + t * mix(0.25, 0.5 + 1.3 * who.y, other));
		vec3 off = vec3(0.0, -0.26 * who.z * strain - FALL * t * t * mix(1.0, 0.8 + 0.5 * who.x, other), 0.0);
		off.xz += (who.zy - 0.5) * 1.6 * t * other;
		VERTEX = middle + turn * (VERTEX - middle) + off;
		NORMAL = turn * NORMAL;
		turning = turn;
	}
}
void fragment() {
	vec3 a = abs(facing);
	vec3 on = (was * density + offset) * vec3(1.0, -1.0, 1.0);  // as in the materials of the house
	vec2 at = a.y > a.x && a.y > a.z ? on.xz : a.x > a.z ? on.zy : on.xy;
	ALBEDO = paint.rgb * COLOR.rgb * texture(grain, at).rgb;  // as they are: the house is drawn that way too
	if (is_window) {
		vec3 way = normalize(transpose(turning) * ((INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz - INV_VIEW_MATRIX[3].xyz));
		ALBEDO = vec3(0.0);
		EMISSION = see_in(was, way) * power + on_glass(was, way);
	} else if (only_shines) {
		ALBEDO *= 0.3 * (1.0 - power);  // dark glass, once the light behind it is out
	}
	// The same sides as in the materials of the house: the picture goes along x or z, and down.
	vec3 bump = texture(bumps, at).xyz * 2.0 - 1.0;
	vec3 along = a.x > a.z && a.x > a.y ? vec3(0.0, 0.0, 1.0) : vec3(1.0, 0.0, 0.0);
	if (is_rough && a.y < 0.5) {
		vec3 n = normalize(facing * sqrt(max(0.0, 1.0 - dot(bump.xy, bump.xy))) + along * bump.x + vec3(0.0, bump.y, 0.0));
		NORMAL = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(turning * n, 0.0)).xyz);
	}
	if (!is_window) {
		EMISSION = shine * power;
	}
	ROUGHNESS = rough;
	SPECULAR = specular;
}"

static var _slabs := {}  ## Those that have been asked for, by their cell.

var _st: Station
var _parts: Array[ShaderMaterial] = []
var _is_empty := false


func _init(station: Station) -> void:
	_st = station


func _ready() -> void:
	var shader := Shader.new()
	shader.code = BROKEN.replace("SEE_IN", LitWindow.see_in()).replace("HOLD", "%.2f" % HOLD_SEC).replace("FIRST", "%.2f" % FIRST_SEC).replace("FALL", "%.2f" % FALL)
	for part: Node in _st._rooms.roof.get_children():
		var whole := part as MeshInstance3D
		if not whole or not whole.layers & Quarters.ROOF or not whole.mesh is ArrayMesh:
			continue
		var old := whole.material_override as StandardMaterial3D
		var pane := whole.material_override as ShaderMaterial
		if not old and not pane in _st.panes:
			continue
		var m := ShaderMaterial.new()
		m.shader = shader
		if pane:
			m.set_shader_parameter("is_window", true)
			m.set_shader_parameter("room", pane.get_shader_parameter("room"))
			m.set_shader_parameter("level", pane.get_shader_parameter("level"))
			_st.panes.append(m)
			old = _st._flat(Color.BLACK)
		m.set_shader_parameter("paint", old.albedo_color)
		m.set_shader_parameter("rough", old.roughness)
		m.set_shader_parameter("specular", old.metallic_specular)
		# The windows towards the road, and the lamp over the door.
		if old.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED:
			m.set_shader_parameter("shine", old.albedo_color)
			m.set_shader_parameter("only_shines", true)
		else:
			m.set_shader_parameter("shine", old.emission * old.emission_energy_multiplier)
		if old.albedo_texture:
			m.set_shader_parameter("grain", old.albedo_texture)
			m.set_shader_parameter("density", old.uv1_scale)
			m.set_shader_parameter("is_rough", old.normal_enabled)
			m.set_shader_parameter("bumps", old.normal_texture)
			m.set_shader_parameter("offset", old.uv1_offset)
		var pieces := MeshInstance3D.new()
		pieces.mesh = _cut(whole)
		pieces.material_override = m
		pieces.layers = whole.layers
		pieces.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		pieces.custom_aabb = AABB(Vector3(-20, -80, -20), Vector3(50, 100, 50))
		add_child(pieces)
		whole.visible = false
		_parts.append(m)


## `since` seconds after it began to break, with you at `you`: x and z.
func run(since: float, you: Vector2) -> void:
	for m in _parts:
		m.set_shader_parameter("since", since)
		m.set_shader_parameter("you", you)
	# What there is of the rooms goes down with it, unless you are in there.
	for room: String in _st._rooms:
		if _is_empty and room != "roof":
			_st._rooms[room].position.y = -fallen(since + HOLD_SEC - FIRST_SEC)


## The lights that you see from the road go out: the windows, and the lamp over the door.
func cut_power() -> void:
	for m in _parts:
		m.set_shader_parameter("power", 0.0)
	_st.door_lamp.light_energy = 0.0


## Takes away all that is indoors, since you fall right through it. Not by hiding it: the station does that
## itself, room by room, and would show it again. The sky stays: it is drawn like the rooms are.
func empty() -> void:
	_is_empty = true
	for part: GeometryInstance3D in _st.find_children("*", "GeometryInstance3D", true, false):
		if part.layers & (Station.OUTSIDE | Quarters.ROOF) or _st.is_sky(part):
			continue
		part.layers = 0


## How far you have fallen by then, in metres.
static func fallen(since: float) -> float:
	var t := maxf(0.0, since - HOLD_SEC)
	return FALL * t * t


static func _dice(cell: Vector3i, more: int) -> float:
	return float(hash(Vector4i(cell.x, cell.y, cell.z, more)) % 10007) / 10007.0


## The slab that a place belongs to: its middle, and a number that differs from one to the next.
static func _slab(at: Vector3) -> Array:
	var home := Vector3i(floori(at.x / SLAB), floori((at.y - 2.9) / 2.3), floori(at.z / SLAB))
	var best := INF
	var found := []
	for x in range(-1, 2):
		for z in range(-1, 2):
			var cell := home + Vector3i(x, 0, z)
			if not _slabs.has(cell):
				var middle := Vector2(cell.x + 0.15 + 0.7 * _dice(cell, 1), cell.z + 0.15 + 0.7 * _dice(cell, 2)) * SLAB
				_slabs[cell] = [Vector3(middle.x, 2.9 + cell.y * 2.3 + (0.3 if cell.y == 0 else 1.1), middle.y), _dice(cell, 3), cell]
			var slab: Array = _slabs[cell]
			var far := Vector2(slab[0].x - at.x, slab[0].z - at.z).length_squared()
			if far < best:
				best = far
				found = slab
	return found


static func _cut(whole: MeshInstance3D) -> ArrayMesh:
	var from := whole.mesh.surface_get_arrays(0)
	var verts: PackedVector3Array = from[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = from[Mesh.ARRAY_NORMAL]
	var colors := PackedColorArray()
	if from[Mesh.ARRAY_COLOR] != null:
		colors = from[Mesh.ARRAY_COLOR]
	var order := PackedInt32Array()
	if from[Mesh.ARRAY_INDEX] != null:
		order = from[Mesh.ARRAY_INDEX]
	else:
		order = PackedInt32Array(range(verts.size()))
	var is_felt: bool = whole.material_override is StandardMaterial3D and whole.material_override.albedo_texture != null and whole.mesh.get_aabb().size.y < 0.01

	# Halve the longest side of each triangle until all are short.
	var todo := []
	for i in range(0, order.size(), 3):
		todo.append([verts[order[i]], verts[order[i + 1]], verts[order[i + 2]], [colors[order[i]], colors[order[i + 1]], colors[order[i + 2]]] if colors else [Color.WHITE, Color.WHITE, Color.WHITE], normals[order[i]], normals[order[i + 1]], normals[order[i + 2]]])
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rims := {}
	var edge := whole.mesh.get_aabb()
	while todo:
		var t: Array = todo.pop_back()
		var sides := [t[0].distance_squared_to(t[1]), t[1].distance_squared_to(t[2]), t[2].distance_squared_to(t[0])]
		var k := sides.find(sides.max())
		if sides[k] > FINE * FINE:
			var a: Vector3 = t[k]
			var b: Vector3 = t[(k + 1) % 3]
			var c: Vector3 = t[(k + 2) % 3]
			var mid := (a + b) * 0.5
			# Each corner keeps the way it faces: a rounded edge is lit as one.
			var facing: Vector3 = (t[4 + k] + t[4 + (k + 1) % 3]).normalized()
			var one: Color = t[3][k]
			var other: Color = t[3][(k + 1) % 3]
			var third: Color = t[3][(k + 2) % 3]
			var tone := one.lerp(other, 0.5)
			todo.append([a, mid, c, [one, tone, third], t[4 + k], facing, t[4 + (k + 2) % 3]])
			todo.append([mid, b, c, [tone, other, third], facing, t[4 + (k + 1) % 3], t[4 + (k + 2) % 3]])
			continue
		var slab := _slab((t[0] + t[1] + t[2]) / 3.0)
		for i in 3:
			_point(st, t[i], t[4 + i], t[3][i], slab)
		if is_felt:
			# The underside, and a rim wherever the next triangle belongs to another slab.
			for i: int in [0, 2, 1]:
				_point(st, t[i] - Vector3(0, THICK, 0), Vector3.DOWN, Color(0.53, 0.53, 0.53), slab)
			for i in 3:
				var a: Vector3 = t[i]
				var b: Vector3 = t[(i + 1) % 3]
				var key := [slab[2], ((a + b) * 200.0).round()]
				if rims.has(key):
					rims.erase(key)
				else:
					rims[key] = [a, b, slab]
	for rim: Array in rims.values():
		var down := Vector3(0, -THICK, 0)
		var out: Vector3 = (rim[1] - rim[0]).cross(Vector3.UP).normalized()
		for p: Vector3 in [rim[0], rim[1], rim[1] + down, rim[0], rim[1] + down, rim[0] + down]:
			# Just inside the edge of the roof, or the ones along a wall would show through it.
			var at := Vector3(clampf(p.x, edge.position.x + RIM_IN, edge.end.x - RIM_IN), p.y, clampf(p.z, edge.position.z + RIM_IN, edge.end.z - RIM_IN))
			_point(st, at, out, Color(0.7, 0.7, 0.7), rim[2])
	return st.commit()


static func _point(st: SurfaceTool, at: Vector3, normal: Vector3, c: Color, slab: Array) -> void:
	st.set_normal(normal)
	st.set_color(c)
	st.set_uv(Vector2(slab[0].y, slab[1]))
	st.set_uv2(Vector2(slab[0].x, slab[0].z))
	st.add_vertex(at)
