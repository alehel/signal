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
uniform vec3 moon;  // east, north, up
uniform float low;
uniform float high;
uniform float tall;
uniform float eye;
uniform float facing;
varying vec3 way;
void vertex() {
	way = VERTEX;
}
float hash(vec2 p) {
	p = fract(p * vec2(0.1031, 0.1130));
	p += dot(p, p.yx + 33.33);
	return fract((p.x + p.y) * p.x * 7.13);
}
float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
// Noise whose grains keep their real size: `size` in degrees shrinks with the distance.
float grain(vec2 p, float size) {
	float level = log2(max(size, 0.01));
	float a = exp2(floor(level));
	return mix(noise(p / a), noise(p / (a * 2.0) + 17.0), fract(level));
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
	vec2 p = vec2(turn * 360.0, up * 1.6);

	// The ground: heath and bog, then stones, then snow where it can lie.
	float rough = grain(p, 5000.0 / far) * 0.6 + grain(p * 1.7 + 5.0, 2200.0 / far) * 0.4;
	vec3 c = mix(vec3(0.30, 0.29, 0.20), vec3(0.34, 0.36, 0.38), clamp(kind.g + smoothstep(350.0, 650.0, height), 0.0, 1.0));
	c *= 0.72 + 0.5 * rough;
	float snow = smoothstep(-90.0, 130.0, height - SNOW + (rough - 0.5) * 420.0 - (0.93 - lean.z) * 700.0);
	c = mix(c, vec3(0.86, 0.92, 0.98), snow);
	// Bare birch woods with some spruce: dark, with pale stems.
	float crowns = grain(p * vec2(1.0, 0.6), 300.0 / far) * 0.65 + grain(p * vec2(1.0, 1.5) + 3.0, 1500.0 / far) * 0.35;
	float stems = noise(p * vec2(9.0, 2.6) + 9.0) * smoothstep(400.0, 1100.0, far) * smoothstep(6000.0, 2500.0, far);
	vec3 wood = mix(vec3(0.150, 0.150, 0.145), vec3(0.270, 0.250, 0.235), crowns) + 0.09 * smoothstep(0.62, 0.95, stems);
	wood = mix(wood, vec3(0.075, 0.130, 0.105), smoothstep(0.66, 0.80, grain(p * vec2(1.0, 1.8) + 31.0, 1900.0 / far)) * smoothstep(300.0, 120.0, height));
	c = mix(c, wood, kind.r * (1.0 - 0.75 * snow));

	// The moon lights the slopes that lean towards it, and the sky what lies open to it.
	float lit = max(0.0, dot(lean, moon));
	c *= vec3(0.33, 0.44, 0.60) * (0.35 + 0.65 * lean.z) + vec3(0.72, 0.84, 0.98) * lit * 1.5;

	// The fjord mirrors the mountains and the sky between them, and breaks the moon into glints.
	float below = max(-up, 0.05);
	vec2 q = vec2(turn * 360.0 * 1.57, below * 30.0);
	float ripple = noise(q + vec2(TIME * 0.10, TIME * 0.35)) * 0.6 + noise(q * vec2(2.7, 2.1) - vec2(TIME * 0.22, 0.0)) * 0.4;
	vec3 water = mix(vec3(0.060, 0.115, 0.165), vec3(0.135, 0.245, 0.325), smoothstep(top - 1.5, top + 2.5, below + 1.4 + ripple * 2.2));
	water *= 0.86 + 0.28 * ripple;
	float off = mod(turn * 360.0 - degrees(atan(moon.x, moon.y)) + 540.0, 360.0) - 180.0;
	float wide = 1.7 + 0.45 * below;
	float path = exp(-off * off / (wide * wide));
	water += vec3(0.74, 0.82, 0.86) * path * (0.10 + 0.95 * smoothstep(0.56 - 0.10 * path, 0.74, ripple));

	// Haze.
	float haze = 1.0 - exp(-far / 9000.0);
	c = mix(c, vec3(0.120, 0.235, 0.315), 0.22 + 0.62 * haze);
	water = mix(water, vec3(0.120, 0.235, 0.315), 0.10 + 0.5 * haze);
	c = mix(c, water, smoothstep(0.35, 0.65, kind.b));
	ALBEDO = OUTPUT_IS_SRGB ? c : pow(max(c, 0.0), vec3(2.2));
}"

var _sky: NightSky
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
	m.render_priority = -1  # before the stars, which it hides
	m.set_shader_parameter("picture", ImageTexture.create_from_image(image))
	m.set_shader_parameter("moon", _to_map(_sky.moon))
	m.set_shader_parameter("low", Valley.LOW)
	m.set_shader_parameter("high", Valley.HIGH)
	m.set_shader_parameter("tall", float(Valley.TALL))
	m.set_shader_parameter("eye", Valley.EYE)
	m.set_shader_parameter("facing", NightSky.FACING)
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


func _process(_delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera:
		global_position = camera.global_position


## Whether a direction leads to the sky, and not to the land.
func is_clear(way: Vector3) -> bool:
	return NightSky.height(way) > _tops[int(NightSky.compass(way) / 360.0 * _tops.size()) % _tops.size()]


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
		var haze := 0.22 + 0.62 * (1.0 - exp(-far / 9000.0))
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
	var lights := MultiMeshInstance3D.new()
	lights.multimesh = mm
	add_child(lights)
