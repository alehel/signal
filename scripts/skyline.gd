class_name Skyline
extends Node3D
## Everything beyond the plain: the fjord, the woods, the mountains, the roads, and lights in the houses.
## valley.gd holds what the place looks like from here, all the way round; this lights it like
## the evening in night_sky.gd. It is so far off that it follows you around, as the sky does.

const RADIUS := 250.0
const SNOW_LINE := 420.0  ## Metres above the sea. Patches of the first snow lie lower, and above it all is white.

const LAND := "shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, depth_draw_always;
uniform sampler2D picture : filter_linear, repeat_enable;
uniform sampler2D dice : filter_linear, repeat_enable;
uniform vec3 moon;  // east, north, up
uniform float low;
uniform float high;
uniform float tall;
uniform float eye;
uniform float facing;
uniform vec2 downwind;  // on the map: east, north
uniform vec3 nest;           // The dark at the end, as in night_sky.gd,
uniform float eaten = -1.0;
uniform float light = 1.0;   // what it has left of the light,
uniform float burnt = -1.0;  // how far the fire has come, which goes ahead of it,
uniform float heat = 0.0;    // and how much of that is left.
varying vec3 way;
void vertex() {
	way = VERTEX;
}
// Random numbers and smooth noise, four of each, looked up instead of worked out: this fills much
// of the view, so it has to be cheap.
vec4 hashes(vec2 p) {
	return texelFetch(dice, ivec2(mod(floor(p), 256.0)), 0);
}
vec4 noises(vec2 p) {
	vec2 i = floor(p);
	vec2 f = p - i;
	return textureLod(dice, (i + f * f * (3.0 - 2.0 * f) + 0.5) / 256.0, 0.0);
}
float noise(vec2 p) {
	return noises(p).r;
}
// Noise whose grains keep their real size: `size` in degrees shrinks with the distance.
vec4 grains(vec2 p, float size) {
	float level = log2(max(size, 0.01));
	float a = exp2(floor(level));
	return mix(noises(p / a), noises(p / (a * 2.0) + 17.0), fract(level));
}
// A wood: rows of trees, the nearest in front. `firs` is how many of them are spruce. Gives how light
// it is, a number that differs from tree to tree, and how much of it is spruce.
vec3 row_of_trees(vec2 p, float firs) {
	vec4 twigs = noises(p * vec2(15.0, 6.0));  // longer than they are wide
	vec3 sum = vec3(0.0);
	float left = 1.0;
	for (float k = -2.0; k <= 0.0; k++) {
		float row = floor(p.y) + k;
		float x = p.x * (0.87 + 0.26 * fract(row * 0.618)) + row * 7.31;
		vec4 tree = hashes(vec2(x, row));
		float fir = step(1.0 - firs, tree.a);
		float y = (p.y - row - 0.9 * tree.g) / (1.2 + 1.2 * tree.b);
		if (y <= 0.0 || y >= 1.0) {
			continue;
		}
		float away = abs(fract(x) - 0.5 + (tree.r - 0.5) * 0.4);
		float wide = mix(1.25 * sqrt(y) * (1.0 - y), 0.40 * (1.0 - y), fir) * (0.6 + 0.8 * tree.g);
		float grain = k < -1.5 ? twigs.r : k < -0.5 ? twigs.g : twigs.b;
		float there = smoothstep(wide, wide * mix(0.1, 0.6, fir), away + (grain - 0.5) * mix(0.45, 0.25, fir)) * smoothstep(0.0, 0.4, y) * mix(0.75, 1.0, fir);
		float stem = (1.0 - fir) * smoothstep(0.05, 0.02, away) * smoothstep(0.0, 0.2, y) * smoothstep(0.7, 0.3, y) * 0.7 * step(0.5, tree.b);
		sum += left * max(there, stem) * vec3(mix(0.14 + 0.30 * y + 0.28 * grain, 0.60, stem), tree.r, fir);
		left *= 1.0 - max(there, stem);
	}
	return sum + left * vec3(0.08 + 0.12 * twigs.a, 0.5, firs);
}
vec3 trees(vec2 p, float size, float firs) {
	float level = log2(size);
	float a = exp2(floor(level));
	float k = smoothstep(0.35, 0.65, fract(level));
	vec3 one = k < 1.0 ? row_of_trees(p / (a * vec2(0.55, 0.42)), firs) : vec3(0.0);
	vec3 two = k > 0.0 ? row_of_trees(p / (a * vec2(1.10, 0.84)) + 17.0, firs) : vec3(0.0);
	return mix(one, two, k);
}
// Ribs and gullies, which run down the slope whichever way it leans: `s` metres from one to the next.
vec4 gullies(vec2 at, float height, float s, float turned) {
	vec2 a = vec2(at.y, height * 0.22) / s;
	vec2 b = vec2(at.x + 900.0, height * 0.22) / s;
	return mix(noises(b), noises(a), turned);
}
float ridge(float turn) {
	float x = turn * float(textureSize(picture, 0).x) - 0.5;
	ivec2 at = ivec2(int(floor(x)), int(tall) * 2);
	int wide = textureSize(picture, 0).x;
	vec2 a = texelFetch(picture, ivec2((at.x + wide) % wide, at.y), 0).rg;
	vec2 b = texelFetch(picture, ivec2((at.x + 1) % wide, at.y), 0).rg;
	return mix(low, high, mix(dot(a, vec2(65280.0, 255.0)), dot(b, vec2(65280.0, 255.0)), fract(x)) / 65535.0);
}
void fragment() {
	float turn = fract((degrees(atan(way.x, -way.z)) + facing) / 360.0);
	float up = degrees(atan(way.y, length(way.xz)));
	float top = ridge(turn);
	float soft = max(fwidth(up), 0.005);
	ALPHA = clamp((top - up) / soft + 0.5, 0.0, 1.0);
	if (ALPHA <= 0.0) {
		discard;
	}
	float row = clamp((high - up) / (high - low) * tall, 0.5, tall - 0.5);
	float all = tall * 2.0 + 1.0;
	vec4 what = textureLod(picture, vec2(turn, row / all), 0.0);
	vec4 kind = textureLod(picture, vec2(turn, (row + tall) / all), 0.0);
	float far = 100.0 * pow(600.0, what.r);
	vec3 lean = vec3(what.gb * 255.0 / 126.0 - 1.0, 0.0);
	lean.z = sqrt(max(0.05, 1.0 - dot(lean.xy, lean.xy)));
	float height = eye + far * tan(radians(up)) + far * far * 6.8e-8;
	vec2 q0 = vec2(turn * 360.0, up);
	vec2 look = vec2(sin(turn * 6.28318), cos(turn * 6.28318));
	float torn = fwidth(far);  // metres to the next pixel, which is far across a ridge
	vec3 hazy = vec3(0.120, 0.235, 0.315);
	float haze = 1.0 - exp(-far / 14000.0);
	float wet = smoothstep(0.35, 0.65, kind.b);
	vec3 c = vec3(0.0);
	if (wet < 1.0) {
		vec2 at = far * look;  // in metres
		vec4 broad = noises((at + height * 1.3) / 300.0);
		// Ribs and gullies, large and small. Snow and scree lie in the gullies, and the ribs are bare.
		float turned = smoothstep(0.3, 0.7, lean.x * lean.x / (dot(lean.xy, lean.xy) + 0.001));
		vec2 bent = at + (broad.rg - 0.5) * 130.0;
		vec4 big = mix(vec4(0.5), gullies(bent, height, 85.0, turned), smoothstep(80.0, 30.0, torn));
		vec4 less = mix(vec4(0.5), gullies(bent + 400.0, height, 30.0, turned), smoothstep(28.0, 10.0, torn));
		vec4 small = grains(vec2(q0.x * 1.3 + q0.y * 0.7, q0.y * 1.1 - q0.x * 0.7) + 9.0, 700.0 / far);
		float steep = smoothstep(0.12, 0.42, 1.0 - lean.z);
		float gully = big.r * 0.6 + less.r * 0.4;
		float rough = gully * 0.6 + small.r * 0.4;
		lean.xy += ((big.gb - 0.5) * 0.45 + (less.gb - 0.5) * 0.30) * (0.35 + 0.65 * steep);
		lean = normalize(lean);

		// Heath, browner low down, then stones, then snow.
		float high_up = smoothstep(300.0, 600.0, height);
		c = mix(vec3(0.185, 0.165, 0.140), vec3(0.235, 0.240, 0.250), max(high_up, kind.g * 0.7));
		c *= 0.55 + 0.9 * rough;
		float lies = (height - SNOW) / 330.0 + (gully - 0.5) * (1.6 + 2.6 * steep) + (small.g - 0.5) * 0.7 - steep * 0.55 + (broad.b - 0.5) * 0.5;
		float snow = 0.93 * smoothstep(-0.25, 0.75, lies);
		c = mix(c, vec3(0.80, 0.86, 0.92), snow);

		// Woods, thinner towards the tree line, and none where avalanches run.
		float edge = kind.r + (gully - 0.5) * 0.9 * smoothstep(90.0, 300.0, height) + (small.b - 0.5) * 0.5;
		edge = smoothstep(0.30, 0.70, edge);
		if (edge > 0.0) {
			float stand = broad.a * 0.65 + big.a * 0.35;
			float firs = 0.85 * smoothstep(0.46, 0.62, stand) * smoothstep(260.0, 110.0, height);
			float size = clamp(460.0 / far, 0.05, 0.85);
			float seen = smoothstep(3.0, 7.0, size / soft);  // how many pixels tall a tree is
			vec3 tree = vec3(0.34 + 0.22 * (small.a - 0.5), 0.5, firs);
			if (seen > 0.0) {
				tree = mix(tree, trees(q0, size, firs), seen);
			}
			vec3 wood = mix(vec3(0.060, 0.062, 0.068), vec3(0.330, 0.300, 0.290), tree.x * (0.8 + 0.4 * tree.y));
			wood = mix(wood, mix(vec3(0.030, 0.045, 0.042), vec3(0.110, 0.150, 0.125), tree.x), tree.z);
			wood *= 0.75 + 0.5 * broad.g;
			c = mix(c, wood, edge * (1.0 - 0.6 * snow));
			lean = mix(lean, normalize(lean + vec3(0.0, 0.0, 0.5)), edge);  // crowns are round
		}
		// The moon lights the slopes that lean towards it, and the sky what lies open to it.
		float lit = max(0.0, dot(lean, moon));
		c *= vec3(0.36, 0.45, 0.58) * (0.35 + 0.65 * lean.z) * (0.75 + 0.5 * gully) + vec3(0.72, 0.84, 0.98) * lit * 1.5;
		c = mix(c, hazy, 0.16 + 0.68 * haze);
	}
	if (wet > 0.0) {
		// The fjord. The waves lean 7 degrees or so in this wind, so what it mirrors is smeared upwards:
		// some sky even below the mountains. Gusts roughen it in patches, that go with the wind.
		float below = max(-up, 0.05);
		float off = mod(turn * 360.0 - degrees(atan(moon.x, moon.y)) + 540.0, 360.0) - 180.0;
		float out_ = min(eye / tan(radians(below)), 9000.0);
		vec2 on = look * out_ - downwind * 6.0 * TIME;
		float gust = noise(vec2(dot(on, downwind) / 700.0, dot(on, vec2(-downwind.y, downwind.x)) / 190.0));
		vec2 q = vec2(turn * 360.0 * 1.57, below * 30.0);
		float ripple = noise(q + vec2(TIME * 0.10, TIME * 0.35)) * 0.6 + noise(q * vec2(2.7, 2.1) - vec2(TIME * 0.22, 0.0)) * 0.4;
		float sky = 1.0 - smoothstep(-6.0, 15.0, top - below - (ripple - 0.5) * 9.0);
		vec3 water = mix(vec3(0.045, 0.090, 0.130), vec3(0.140, 0.255, 0.335), sky);
		water *= 0.70 + 0.25 * ripple + 0.40 * (1.0 - gust);
		float wide = 9.7 * (moon.z + sin(radians(below)));
		float path = exp(-off * off / (wide * wide));
		water += vec3(0.74, 0.82, 0.86) * path * (0.10 + 0.95 * smoothstep(0.60 - 0.12 * path - 0.08 * gust, 0.76, ripple));
		water = mix(water, hazy, 0.08 + 0.45 * haze);
		c = mix(c, water, wet);
	}
	if (eaten > 0.0) {
		float from = degrees(acos(clamp(dot(normalize(way), nest), -1.0, 1.0)));
		c *= light * (1.0 - 0.96 * smoothstep(-9.0, 5.0, eaten - from + (noise(q0 * 0.6) - 0.5) * 8.0));
		float gone = burnt - from + (noise(q0 * 1.1 + 5.0) - 0.5) * 9.0;
		if (gone > 0.0 && heat > 0.0) {
			// Cracks that glow, and woods on fire, here and there.
			float bent = noise(q0 * 0.8 + 40.0) * 1.2;
			float where = smoothstep(0.40, 0.70, noise(q0 * vec2(0.23, 0.55) + 11.0) * 0.7 + noise(q0 * vec2(0.9, 1.6) + 7.0) * 0.3);
			float line = abs(noise(q0 * vec2(0.55, 0.8) + bent) - 0.5);
			float crack = (smoothstep(0.022, 0.0, line) + 0.30 * smoothstep(0.12, 0.0, line)) * where;
			float flame = where * smoothstep(0.50, 0.80, noise(q0 * vec2(3.0, 4.0) + 2.0) * 0.5 + noise(q0 * vec2(8.0, 6.0) - vec2(0.0, TIME * 0.9)) * 0.5);
			c += (vec3(0.90, 0.27, 0.05) * crack + vec3(1.0, 0.45, 0.10) * flame + vec3(0.17, 0.030, 0.008) * where) * smoothstep(0.0, 9.0, gone) * heat * (1.0 - 0.75 * smoothstep(0.35, 0.65, kind.b));
		}
	}
	ALBEDO = OUTPUT_IS_SRGB ? c : pow(max(c, 0.0), vec3(2.2));
}"

var _sky: NightSky
var _land: ShaderMaterial
var _roads: StandardMaterial3D
var _houses: MultiMesh
var _lit: Array[Vector2] = []  ## The houses that still have light: how far the dark has to come, and which it is. The nearest is last.
var _tops := PackedFloat32Array()  ## How high the land comes, in degrees, all the way round from north.


func _init(sky: NightSky) -> void:
	_sky = sky


func _ready() -> void:
	var image := Image.new()
	image.load_png_from_buffer(Marshalls.base64_to_raw(Valley.PICTURE))
	for x in image.get_width():
		var c := image.get_pixel(x, Valley.TALL * 2)
		_tops.append(lerpf(Valley.LOW, Valley.HIGH, (c.r8 * 256 + c.g8) / 65535.0))
	var shader := Shader.new()
	shader.code = LAND.replace("SNOW", "%.1f" % SNOW_LINE)
	var m := ShaderMaterial.new()
	m.shader = shader
	_land = m
	m.render_priority = -4  # before the stars, which it hides, and the trees in wilds.gd
	m.set_shader_parameter("picture", ImageTexture.create_from_image(image))
	m.set_shader_parameter("dice", _dice())
	m.set_shader_parameter("moon", _to_map(_sky.moon))
	m.set_shader_parameter("low", Valley.LOW)
	m.set_shader_parameter("high", Valley.HIGH)
	m.set_shader_parameter("tall", float(Valley.TALL))
	m.set_shader_parameter("eye", Valley.EYE)
	m.set_shader_parameter("facing", NightSky.FACING)
	var wind := _to_map(Vector3(Wilds.DOWNWIND.x, 0, Wilds.DOWNWIND.y))
	m.set_shader_parameter("downwind", Vector2(wind.x, wind.y))
	var ring := CylinderMesh.new()
	ring.top_radius = RADIUS
	ring.bottom_radius = RADIUS
	ring.cap_top = false
	ring.cap_bottom = false
	ring.radial_segments = 96
	ring.rings = 0
	# As VERTEX is what the shader looks along, the ring has to be moved in the mesh itself.
	var arrays := ring.get_mesh_arrays()
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	for i in verts.size():
		verts[i].y = RADIUS * tan(deg_to_rad((Valley.HIGH if verts[i].y > 0.0 else Valley.LOW)))
	arrays[Mesh.ARRAY_VERTEX] = verts
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var land := MeshInstance3D.new()
	land.mesh = mesh
	land.material_override = m
	land.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(land)
	_lay_roads()
	_light_houses()


## Random numbers, four to a pixel.
static func _dice() -> ImageTexture:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var bytes := PackedByteArray()
	bytes.resize(256 * 256 * 4)
	for i in 256 * 256:
		bytes.encode_u32(i * 4, rng.randi())
	return ImageTexture.create_from_image(Image.create_from_data(256, 256, false, Image.FORMAT_RGBA8, bytes))


func _process(_delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera:
		global_position = camera.global_position


## Whether a direction leads to the sky, and not to the land.
func is_clear(way: Vector3) -> bool:
	return NightSky.height(way) > top(way)


## How high the land comes in a direction, in degrees.
func top(way: Vector3) -> float:
	return _tops[int(NightSky.compass(way) / 360.0 * _tops.size()) % _tops.size()]


## The end: the fire has come `front` degrees, and `heat` is how much of it is left; see ruin.gd.
func burn(front: float, heat: float) -> void:
	_land.set_shader_parameter("burnt", front)
	_land.set_shader_parameter("heat", heat)


## The end: the dark has spread `front` degrees from `nest`, and only `light` is left of the moonlight.
## Returns how many houses it has put out now.
func eat(nest: Vector3, front: float, light: float) -> int:
	if _lit.is_empty():
		for i in _houses.instance_count:
			_lit.append(Vector2(rad_to_deg(_houses.get_instance_transform(i).origin.angle_to(nest)), i))
		_lit.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x > b.x)
		_lit.push_front(Vector2(INF, -1))  # so that it is never empty again
	_land.set_shader_parameter("nest", nest)
	_land.set_shader_parameter("eaten", front)
	_land.set_shader_parameter("light", light)
	_roads.albedo_color.a = light * _thin(front)
	var gone := 0
	while _lit[-1].x < front:
		_houses.set_instance_color(int(_lit.pop_back().y), Color(0, 0, 0, 0))
		gone += 1
	return gone


## How much is left of what the dark doesn't reach bit by bit: the roads, and the clouds.
static func _thin(front: float) -> float:
	return 1.0 - smoothstep(14.0, 42.0, front)


## A direction in the room as one on the map: east, north and up.
static func _to_map(way: Vector3) -> Vector3:
	var turn := deg_to_rad(NightSky.FACING)
	return Vector3(way.x * cos(turn) - way.z * sin(turn), -way.x * sin(turn) - way.z * cos(turn), way.y)


## Where on the map a place near the station is, in metres to the east and north.
static func on_map(x: float, z: float) -> Vector2:
	var at := _to_map(Vector3(x, 0, z)) / Station.SCALE
	return Vector2(at.x, at.y)


## The roads, pale in the moonlight. Seen from here they are flat strips, so thin that far away they
## fade instead of getting narrower than a pixel or so.
func _lay_roads() -> void:
	const WIDE := 7.0      # Metres, with the verges.
	const THIN := 0.055    # Degrees.
	var data := Marshalls.base64_to_raw(Valley.ROADS)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var last := []
	var before := Vector2.INF
	for i in data.size() / 6:
		var far := float(data.decode_u16(i * 6 + 4))
		if far == 0.0:
			last = []
			before = Vector2.INF
			continue
		var at := Vector2(data.decode_u16(i * 6) * 0.01, data.decode_s16(i * 6 + 2) * 0.001)  # degrees around and up
		if not before.is_finite():
			before = at
			continue
		# How wide it looks: all of it where it leads away from you, and hardly anything where it runs across.
		var along := (at - before) / Vector2(1.0, maxf(0.004, tan(deg_to_rad(-at.y))))
		var lean := absf(along.normalized().y)
		var wide := rad_to_deg(WIDE / far) * lerpf(maxf(0.004, tan(deg_to_rad(-at.y))), 1.0, lean)
		var side := (at - before).orthogonal().normalized() * maxf(wide, THIN) * 0.5
		var haze := 0.16 + 0.68 * (1.0 - exp(-far / 14000.0))  # as in LAND
		var c := Color(0.36, 0.42, 0.45).lerp(Color(0.120, 0.235, 0.315), haze)
		# Trees along it hide some of it, and all the more where you see it from the side.
		c.a = clampf(wide / THIN, 0.2, 0.8) * (0.72 + 0.28 * sin(i * 0.9) * sin(i * 0.37 + 1.0))
		if not last or i + 2 >= data.size() / 6 or data.decode_u16((i + 1) * 6 + 4) == 0:
			c.a = 0.0
		var edge := [_toward(at - side), _toward(at + side), c]
		if last:
			for corner: Array in [last, edge]:
				st.set_color(corner[2])
				st.add_vertex(corner[0])
			st.set_color(edge[2])
			st.add_vertex(edge[1])
			st.set_color(last[2])
			st.add_vertex(last[0])
			st.set_color(edge[2])
			st.add_vertex(edge[1])
			st.set_color(last[2])
			st.add_vertex(last[1])
		last = edge
		before = at
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.disable_fog = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.render_priority = -3
	_roads = m
	var roads := MeshInstance3D.new()
	roads.mesh = st.commit()
	roads.material_override = m
	roads.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(roads)


## A place just in front of the land, from degrees around on the map and up.
static func _toward(at: Vector2) -> Vector3:
	var turn := deg_to_rad(at.x - NightSky.FACING)
	var up := deg_to_rad(at.y)
	return Vector3(sin(turn) * cos(up), sin(up), -cos(turn) * cos(up)) * (RADIUS - 7.0)


func _light_houses() -> void:
	var data := Marshalls.base64_to_raw(Valley.LIGHTS)
	var dot := QuadMesh.new()
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.disable_fog = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_texture = Shapes.radial(Color.WHITE, Color(1, 1, 1, 0), 0.3)
	m.render_priority = -3
	dot.material = m
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = dot
	mm.instance_count = data.size() / 6
	var tint := RandomNumberGenerator.new()
	tint.seed = 4
	for i in mm.instance_count:
		var turn := deg_to_rad(data.decode_u16(i * 6) * 0.01 - NightSky.FACING)
		var up := deg_to_rad(data.decode_s16(i * 6 + 2) * 0.001)
		var far := float(data.decode_u16(i * 6 + 4))
		var way := Vector3(sin(turn) * cos(up), sin(up), -cos(turn) * cos(up))
		var wide := deg_to_rad(clampf(330.0 / far, 0.13, 0.30)) * RADIUS
		mm.set_instance_transform(i, Transform3D(NightSky._facing(way).scaled(Vector3.ONE * wide), way * (RADIUS - 6.0)))
		mm.set_instance_color(i, Color("ffb45e").lerp(Color("ffe2b0"), tint.randf()) * Color(1, 1, 1, clampf(1.15 - far / 9000.0, 0.35, 0.95)))
	_houses = mm
	var lights := MultiMeshInstance3D.new()
	lights.multimesh = mm
	add_child(lights)
