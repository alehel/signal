class_name Wilds
extends RefCounted
## The land around the station, as far as you can tell one tree from the next: the heath, the
## road over it, and the woods. Beyond it there is only the picture in skyline.gd.
##
## Everything that stands on the ground is modelled, down to the tufts of grass, and shaded as
## something round, so that the moon gives it a light side and a dark one. The ground itself has
## its small bumps from a shader. The shadows never move, so they are drawn once, on a map.
##
## Built with the station's own functions, like the rooms in quarters.gd. Places are where things
## really are, seen from above: x and z. The station lays its own things out differently; see
## _bend() there.

const NEAR := 3.0          ## The ground begins under the house,
const FAR := Station.FIELD_FAR  ## and ends here.
const MAP := 120.0         ## The maps reach this far to every side.
const RINGS := 110         ## Close enough together for the banks of the river.
const FRONT := 1.29        ## What is further than this to either side, in radians, can't be seen from the window.
const COLUMNS := Vector2i(150, 190)  ## Of the ground in front, and of the rest.
const LOD := 38.0          ## Trees closer than this have branches. The rest are pictures.
const TREES := 17000       ## How many are tried, for all the woods.
const GROWN := 2.2         ## The land is on a smaller scale than the house. Trees on that scale would look like bushes next to it, so they are this much taller.
const THINNED := 0.39      ## Bigger trees stand further apart: this share is left.
const SCRUB := 3600        ## The same for the bushes between them,
const TUFTS := 30000       ## and for the grass and heather,
const TUFTS_FAR := 66.0    ## which goes on as far as this. Further out it would be thinner than a pixel.
const REAR_SEEN := 62.0    ## The grass behind the station isn't drawn from further away than this: the middle of a group of it.
const SECTORS := 10        ## Whatever grows is in this many groups, so that only those in view are drawn.
const ROAD := 0.75         ## Half the width of the road.
const VERGE := 1.5         ## The map of the road tells how far you are from its edge, up to this.
const HOUSE_GAP := 0.25    ## Nothing grows closer to the walls than this.

const KINDS := 4           ## Shapes of bare tree: three birches, and a bush.
const SPRAYS := 4          ## Pictures of a branch with its twigs,
const SPRAY_SHEET := Vector2i(1024, 256)
const BIRCHES := 6         ## and of a whole birch.
const BIRCH_SHEET := Vector2i(1536, 256)

const GROUND := "shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled;
uniform sampler2D grain : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D patches : filter_linear_mipmap, repeat_disable;
uniform sampler2D trail : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D litter : filter_linear_mipmap, repeat_disable;
uniform sampler2D shade : filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec4 van = vec4(10000.0, 0.0, 1.0, 0.0);  // where it is, and the cosine and the sine of how far it is turned
uniform vec2 van_fall;      // how far its shadow falls
uniform float van_lit = 0.0;  // its lamps
varying vec3 at;
varying vec3 up;
void vertex() {
	at = VERTEX;
	up = NORMAL;
}
//NIGHT
vec3 tone(float r, float g, float b) {
	return pow(vec3(r, g, b), vec3(2.2));
}
// How high the bumps are here: tussocks, and the fibres on them.
float bumps(vec2 p) {
	vec3 a = texture(grain, p / 6.1).rgb;
	vec3 b = texture(grain, p.yx / 17.3 + 0.37).rgb;
	return a.g * 0.42 + a.r * 0.30 + b.g * 0.55 + b.b * 0.35;
}
// A place as the van sees it: how far to its left, and how far ahead.
vec2 from_van(vec2 p) {
	return vec2(p.x * van.z - p.y * van.w, p.x * van.w + p.y * van.z);
}
// The shadow of the van, and the dark under it. It is the only one that moves.
vec3 under_van(vec3 light, vec2 q) {
	const vec2 HALF = vec2(VAN_HALF);
	const vec3 DARK = vec3(0.07, 0.10, 0.15);
	vec2 fall = from_van(van_fall);
	fall += vec2(lessThan(abs(fall), vec2(0.001))) * 0.002;
	vec2 a = (q - HALF) / fall;
	vec2 b = (q + HALF) / fall;
	float inside = min(1.0, min(max(a.x, b.x), max(a.y, b.y))) - max(0.0, max(min(a.x, b.x), min(a.y, b.y)));
	light = mix(light, DARK, 0.4 * smoothstep(0.0, 0.25, inside * length(fall)));
	vec2 gap = abs(q) - HALF;
	return mix(light, DARK, 0.83 * smoothstep(0.15, -0.25, max(gap.x, gap.y)));
}
// What its lamps light up: two beams ahead of it, and a little red behind.
vec3 by_lamps(vec2 q) {
	float ahead = q.y - VAN_HALF.y;
	float wide = 0.45 + 0.26 * max(ahead, 0.0);
	float left = (q.x - 0.6) / wide;
	float right = (q.x + 0.6) / wide;
	float beam = (exp(-left * left) + exp(-right * right)) * smoothstep(0.3, 3.5, ahead) * smoothstep(26.0, 4.0, ahead);
	float back = -q.y - VAN_HALF.y;
	float red = exp(-q.x * q.x * 0.7) * smoothstep(-0.2, 0.5, back) * smoothstep(4.0, 0.3, back);
	return (vec3(1.0, 0.84, 0.58) * beam * 0.55 + vec3(0.5, 0.03, 0.02) * red * 0.5) * van_lit;
}
void fragment() {
	vec2 p = at.xz;
	vec2 map = p / (2.0 * MAP) + 0.5;
	vec3 fine = texture(grain, p / 2.3).rgb;
	vec3 grit = texture(grain, p / 0.9).rgb;
	vec3 wide = texture(grain, p / 47.0 + 0.2).rgb;
	vec2 kind = texture(patches, map).rg;
	float h = bumps(p);
	float edge = (texture(trail, map).r - 0.5) * 2.0 * VERGE + (fine.g - 0.5) * 0.20 + (h - 0.8) * 0.28;
	float gravel = smoothstep(-0.07, 0.07, edge);
	float comb = gravel * smoothstep(0.50, 0.64, edge + (fine.r - 0.5) * 0.3);  // grass between the wheels
	float soil = smoothstep(-0.5, 0.1, edge) * (1.0 - gravel);
	float leaves = clamp(texture(litter, map).r * 1.5 + (wide.g - 0.5) * 0.35, 0.0, 1.0);

	// Tussocks of faded grass, dark between them.
	float tip = smoothstep(0.45, 1.15, h + (fine.r - 0.5) * 0.5);
	vec3 grass = mix(tone(0.30, 0.30, 0.21), tone(0.66, 0.61, 0.42), tip);
	grass = mix(grass, mix(tone(0.25, 0.28, 0.20), tone(0.50, 0.53, 0.36), tip), smoothstep(0.42, 0.66, wide.b));
	// Heather, brown by now, with pale lichen between.
	vec3 heather = mix(tone(0.25, 0.22, 0.21), tone(0.50, 0.41, 0.38), tip);
	heather = mix(heather, tone(0.58, 0.60, 0.54), 0.5 * smoothstep(0.66, 0.78, fine.b + (wide.r - 0.5) * 0.5));
	// Bog: rust red moss, and black where it is wet.
	vec3 bog = mix(tone(0.22, 0.21, 0.18), tone(0.53, 0.44, 0.32), smoothstep(0.35, 1.0, h));
	// Under the trees: brown leaves and moss, with the last yellow ones on top.
	vec3 floor_ = mix(tone(0.27, 0.23, 0.20), tone(0.52, 0.43, 0.34), smoothstep(0.3, 0.75, fine.r * 0.6 + fine.g * 0.5));
	floor_ = mix(floor_, tone(0.27, 0.32, 0.18), smoothstep(0.52, 0.68, wide.g + (h - 0.8) * 0.4));
	floor_ = mix(floor_, tone(0.66, 0.55, 0.34), 0.6 * smoothstep(0.70, 0.80, fine.b));
	vec3 stones = mix(tone(0.44, 0.43, 0.40), tone(0.63, 0.61, 0.56), smoothstep(0.2, 0.85, grit.r * 0.7 + fine.b * 0.4));
	stones *= 1.0 - 0.35 * smoothstep(0.16, 0.0, abs(edge - 0.33)) * (0.6 + 0.8 * wide.r);  // where the wheels go

	vec3 c = mix(grass, heather, smoothstep(0.50, 0.60, kind.r + (h - 0.8) * 0.16));
	c = mix(c, bog, smoothstep(0.62, 0.72, kind.g + (h - 0.8) * 0.12));
	c = mix(c, floor_, smoothstep(0.25, 0.65, leaves + (h - 0.8) * 0.25));
	c = mix(c, tone(0.30, 0.27, 0.21), soil * 0.8);
	c = mix(c, stones, gravel);
	c = mix(c, grass * 0.9, comb * 0.85);
	c *= 0.72 + 0.56 * wide.r;
	vec3 light = texture(shade, map).rgb;
	vec2 q = from_van(p - van.xy);
	if (dot(q, q) < 900.0) {
		light = under_van(light, q);
		EMISSION = c * by_lamps(q);
	}
	ALBEDO = by_night(c) * max(light * 2.0, vec3(0.46, 0.48, 0.52)) * 2.1;

	float step_ = 0.05 + 0.0016 * length(VERTEX);
	float rough = mix(1.0, 0.25, gravel) * 0.34;
	vec2 slope = vec2(bumps(p + vec2(step_, 0.0)) - h, bumps(p + vec2(0.0, step_)) - h) / step_ * rough;
	NORMAL = normalize((VIEW_MATRIX * vec4(normalize(up - vec3(slope.x, 0.0, slope.y)), 0.0)).xyz);
	ROUGHNESS = 1.0;
}"

## In moonlight you see little colour, and most of it is blue.
const NIGHT := "vec3 by_night(vec3 c) {
	return mix(c, dot(c, vec3(0.30, 0.55, 0.15)) * vec3(0.84, 1.0, 1.12), 0.42);
}"

## What grows. A mesh can hold several KINDS, and each copy only shows its own: so that all copies
## are in one list, and can be drawn from the farthest to the nearest.
const PLANT := "shader_type spatial;
render_mode cull_disabled, vertex_lighting, diffuse_lambert, specular_disabled/*MORE*/;
uniform sampler2D tex : filter_linear_mipmap;
uniform float sway = 0.0;
uniform sampler2D shade : filter_linear_mipmap, repeat_disable;
uniform float in_shade = 0.0;  // how much the shadows on the ground also fall on this
uniform float gain = 2.0;
//NIGHT
void vertex() {
	if (abs(UV2.x - INSTANCE_CUSTOM.x) > 0.5) {
		VERTEX = vec3(0.0);
	}
	UV.x += INSTANCE_CUSTOM.z;
	//TURN
	COLOR.rgb *= mix(1.0, textureLod(shade, MODEL_MATRIX[3].xz / (2.0 * REACH) + 0.5, 1.0).g * 2.0, in_shade);
	float wind = sin(TIME * 0.9 + INSTANCE_CUSTOM.y * 6.3) + 0.5 * sin(TIME * 2.3 + INSTANCE_CUSTOM.y * 17.0);
	VERTEX.x += wind * sway * VERTEX.y * VERTEX.y;
}
void fragment() {
	ALBEDO = COLOR.rgb;
	ROUGHNESS = 1.0;
	//PICTURE
	ALBEDO = by_night(ALBEDO) * gain;
}"
## A picture that was drawn on nothing gets darker along its edges. Dividing by how much is there undoes that.
const PICTURE := "vec4 c = texture(tex, UV);
	ALPHA = min(1.0, c.a * 1.25);
	ALBEDO *= pow(c.rgb / max(c.a, 0.04), vec3(2.2));"

## It turns around its stem, to face you wherever you walk.
const TURN := "vec3 you = inverse(mat3(MODEL_MATRIX)) * (CAMERA_POSITION_WORLD - MODEL_MATRIX[3].xyz);
	vec2 ahead = normalize(you.xz);
	VERTEX.xz = vec2(VERTEX.x * ahead.y + VERTEX.z * ahead.x, VERTEX.z * ahead.y - VERTEX.x * ahead.x);"

var grain: ImageTexture    ## Three kinds of noise that repeat, also for the river.

var _st: Station
var _rng := RandomNumberGenerator.new()
var _heather := FastNoiseLite.new()
var _bog := FastNoiseLite.new()
var _glade := FastNoiseLite.new()
var _wooded: Image         ## Where trees are.
var _bare: Image           ## Where nothing grows, because of the road or a building.
var _trees: Array[Dictionary] = []  ## at (x and z), foot, tall, kind (or -1 for spruce), and tone.
var _scrub: Array[Dictionary] = []
var _tufts: Array[MultiMesh] = []
var _solid: ShaderMaterial
var _ground: ShaderMaterial
var _shaded: Array[ShaderMaterial] = []  ## What else needs the map of the shadows.


func _init(station: Station) -> void:
	_st = station
	_rng.seed = 8
	for n: Array in [[_heather, 3, 0.045], [_bog, 7, 0.03], [_glade, 12, 0.05]]:
		n[0].noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		n[0].seed = n[1]
		n[0].frequency = n[2]
		n[0].fractal_octaves = 3


func build() -> void:
	grain = _grain()
	_solid = _plant_material(false)
	_mark_bare()
	_place_trees()
	_mark_wooded()
	_place_scrub()
	_build_ground()
	_grow_trees()
	_grow_scrub()
	_grow_tufts()
	_st.draw_into(_ground, "shade", Vector2i(2048, 2048), _draw_shade, _shaded)


## For computers that can't keep up: a third of the grass.
func lighten() -> void:
	for mm in _tufts:
		mm.visible_instance_count = mm.instance_count / 3


# --- where things are ---

## The ground at a place.
func _foot(at: Vector2, up := 0.0) -> Vector3:
	return Vector3(at.x, _st.height_at(at) + up, at.y)


## Whether something in this direction can be seen from the window.
static func _is_front(at: Vector2) -> bool:
	return absf(atan2(at.x, -at.y)) < FRONT


func _somewhere(from: float, to: float) -> Vector2:
	return Vector2.from_angle(_rng.randf() * TAU) * sqrt(_rng.randf_range(from * from, to * to))


static func _pixel(at: Vector2, size: int) -> Vector2i:
	return Vector2i(((at / (2.0 * MAP) + Vector2(0.5, 0.5)) * size).clamp(Vector2.ZERO, Vector2.ONE * (size - 1)))


func _is_bare(at: Vector2) -> bool:
	return _bare.get_pixelv(_pixel(at, _bare.get_width())).r > 0.5


## Every piece of gravel road, as points at most a metre or so apart.
func _roads() -> Array[PackedVector2Array]:
	var to_dish := PackedVector2Array()
	for i in 41:
		to_dish.append(_st._road(0.5 + i / 80.0))
	return [_st._road_from_station(), to_dish]


## The gravel in front of the buildings: the middle, and how far it reaches.
func _lots() -> Array:
	return [[Station.LOT, Station.LOT_SIZE], [Station.DISH_AT + Vector2(3.0, 2.5), Vector2(11.0, 8.5)],
		[Departure.START, Vector2(4.5, 4.0)]]


func _mark_bare() -> void:
	const SIZE := 960
	const PX := SIZE / (2.0 * MAP)
	_bare = Image.create_empty(SIZE, SIZE, false, Image.FORMAT_L8)
	var blot := func(at: Vector2, half: Vector2) -> void:
		_bare.fill_rect(Rect2i(_pixel(at - half, SIZE), Vector2i(half * 2.0 * PX)), Color.WHITE)
	for road in _roads():
		for i in road.size() - 1:
			for k in 6:
				blot.call(road[i].lerp(road[i + 1], k / 6.0), Vector2.ONE * (ROAD + 0.02))
	for lot: Array in _lots():
		for i in 24:
			var k := (i + 0.5) / 24.0 * 2.0 - 1.0
			blot.call(lot[0] + Vector2(0, k * lot[1].y), Vector2(lot[1].x * sqrt(1.0 - k * k), lot[1].y / 8.0))
	for i in Station.DISHES.size():
		blot.call(Station.DISHES[i], Vector2.ONE * Station.SMALL[i] * 0.5)
	for wing in Rooftop.WINGS:
		blot.call(wing.get_center(), wing.size * 0.5 + Vector2.ONE * HOUSE_GAP)
	var steps := Grounds.LANDING.grow_side(SIDE_TOP, Grounds.STEP + 0.4)
	blot.call(steps.get_center(), steps.size * 0.5)
	blot.call(Power.AT, Vector2(1.0, 1.0))
	# The river, up to where its bank is dry.
	var river := Grounds.course()
	for i in river.size() - 1:
		for k in 4:
			blot.call(river[i].lerp(river[i + 1], k / 4.0), Vector2.ONE * 2.7)


## Trees where woods grow, apart from the clearing: birch, which has dropped its leaves by now,
## and spruce, planted in some places and seeded from there.
func _place_trees() -> void:
	for i in TREES:
		var at := _somewhere(17.0, FAR)
		var far := at.length()
		var spot := Station._unbend(at)
		var tall := GROWN * (_rng.randf_range(1.5, 2.7) + 0.9 * pow(_rng.randf(), 3.0))
		var edge := _st._from_clearing(spot)
		if not _is_front(at):
			# Nothing has been cleared there, but they don't stand right by the house either.
			edge = minf(edge, far - 24.0 - 5.0 * _glade.get_noise_2d(at.x * 1.6, at.y * 1.6))
		var thin := _glade.get_noise_2d(at.x, at.y)
		if edge < 0.0 or thin < -0.42 or _rng.randf() > (0.72 + thin) * THINNED or _is_bare(at) or not _st._is_wood(at.x, at.y):
			continue
		if edge < 6.0:
			tall *= _rng.randf_range(0.4, 0.85)  # young ones along the edge
		var foot := _foot(at, -0.04)
		# Those in front of the fjord have been cut, for the view.
		var line := spot.x / -spot.y
		if _is_front(at) and line > -0.34 and line < 0.55 and (foot.y + tall - Station.EYES) / far > -0.062:
			continue
		var planted := sin(at.x * 0.06 + 2.0) + sin(at.y * 0.1 + at.x * 0.03)
		var is_spruce := _rng.randf() < 0.07 + 0.75 * smoothstep(1.0, 1.7, planted)
		_trees.append({"at": at, "foot": foot, "tall": tall * (1.15 if is_spruce else 1.0), "kind": -1 if is_spruce else _rng.randi() % (KINDS - 1), "tone": _rng.randf()})
	for spot in Station.TREES:
		_trees.append({"at": spot, "foot": _foot(spot, -0.04), "tall": _rng.randf_range(2.3, 3.2) * GROWN, "kind": _rng.randi() % (KINDS - 1), "tone": _rng.randf()})


func _mark_wooded() -> void:
	_wooded = Image.create_empty(160, 160, false, Image.FORMAT_L8)
	for tree in _trees:
		_wooded.fill_rect(Rect2i(_pixel(tree.at, 160) - Vector2i.ONE, Vector2i.ONE * 3), Color.WHITE)


## Willow and dwarf birch, in the woods and along the edge of them.
func _place_scrub() -> void:
	for i in SCRUB:
		var at := _somewhere(15.0, 74.0)
		var edge := _st._from_clearing(Station._unbend(at))
		if not _is_front(at):
			edge = minf(edge, at.length() - 24.0)
		if _is_bare(at) or _rng.randf() > smoothstep(-7.0, 4.0, edge) * 0.8 + 0.035 or not _st._is_wood(at.x, at.y):
			continue
		_scrub.append({"at": at, "foot": _foot(at, -0.03), "tall": _rng.randf_range(0.35, 0.95), "kind": KINDS - 1, "tone": _rng.randf()})


# --- the ground ---

func _build_ground() -> void:
	var shader := Shader.new()
	shader.code = GROUND.replace("//NIGHT", NIGHT).replace("MAP", "%.1f" % MAP).replace("VAN_HALF.y", "%.3f" % (ServiceVan.SIZE.z * 0.5)) \
		.replace("VAN_HALF", "%.3f, %.3f" % [ServiceVan.SIZE.x * 0.5, ServiceVan.SIZE.z * 0.5]).replace("VERGE", "%.2f" % VERGE)
	var m := ShaderMaterial.new()
	m.shader = shader
	m.set_shader_parameter("grain", grain)
	m.set_shader_parameter("patches", _patches())
	_st.draw_into(m, "trail", Vector2i(1024, 1024), _draw_trail)
	_st.draw_into(m, "litter", Vector2i(512, 512), _draw_litter)
	_ground = m
	_st._mesh(_land(-FRONT, FRONT, COLUMNS.x), m).layers = Station.OUTSIDE
	_st._mesh(_land(FRONT, TAU - FRONT, COLUMNS.y), m, Vector3.ZERO, _st._rooms.roof).layers = Station.OUTSIDE


## The ground between two directions. Its cells look equally big near and far.
func _land(from: float, to: float, columns: int) -> Array:
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var indices := PackedInt32Array()
	for j in RINGS + 1:
		var far := 0.8 if j == 0 else NEAR * pow(FAR / NEAR, float(j - 1) / (RINGS - 1))  # up to the walls
		for i in columns + 1:
			var way := lerpf(from, to, float(i) / columns)
			var at := Vector2(sin(way), -cos(way)) * far
			var high := _st.height_at(at)
			verts.append(Vector3(at.x, high, at.y))
			normals.append(Vector3(high - _st.height_at(at + Vector2(0.6, 0)), 0.6, high - _st.height_at(at + Vector2(0, 0.6))).normalized())
			if i < columns and j < RINGS:
				var k := j * (columns + 1) + i
				indices.append_array(PackedInt32Array([k, k + columns + 1, k + 1, k + 1, k + columns + 1, k + columns + 2]))
	var out := []
	out.resize(Mesh.ARRAY_MAX)
	out[Mesh.ARRAY_VERTEX] = verts
	out[Mesh.ARRAY_NORMAL] = normals
	out[Mesh.ARRAY_INDEX] = indices
	return out


## Three kinds of noise that repeat: red is fibres, green is clumps, and blue is spots.
func _grain() -> ImageTexture:
	const SIZE := 512
	var layers: Array[PackedByteArray] = []
	for kind: Array in [[FastNoiseLite.TYPE_SIMPLEX, 0.055, 4], [FastNoiseLite.TYPE_CELLULAR, 0.045, 2], [FastNoiseLite.TYPE_SIMPLEX_SMOOTH, 0.03, 4]]:
		var n := FastNoiseLite.new()
		n.seed = layers.size() + 21
		n.noise_type = kind[0]
		n.frequency = kind[1]
		n.fractal_octaves = kind[2]
		var img := n.get_seamless_image(SIZE, SIZE, layers.size() == 1)
		img.convert(Image.FORMAT_L8)
		layers.append(img.get_data())
	var all := PackedByteArray()
	all.resize(SIZE * SIZE * 3)
	for i in SIZE * SIZE:
		all[i * 3] = layers[0][i]
		all[i * 3 + 1] = layers[1][i]
		all[i * 3 + 2] = layers[2][i]
	var img := Image.create_from_data(SIZE, SIZE, false, Image.FORMAT_RGB8, all)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


## Where there is heather (red) and bog (green).
func _patches() -> ImageTexture:
	const SIZE := 240
	var img := Image.create_empty(SIZE, SIZE, false, Image.FORMAT_RG8)
	for y in SIZE:
		for x in SIZE:
			var at := (Vector2(x + 0.5, y + 0.5) / SIZE - Vector2(0.5, 0.5)) * 2.0 * MAP
			img.set_pixel(x, y, Color(_heather.get_noise_2dv(at) * 0.5 + 0.5, _bog.get_noise_2dv(at) * 0.5 + 0.5, 0.0))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


func _on_map(at: Vector2, c: Control) -> Vector2:
	return (at / (2.0 * MAP) + Vector2(0.5, 0.5)) * c.size


func _patch(c: Control, outline: PackedVector2Array, color: Color) -> void:
	var pts := PackedVector2Array()
	for p in outline:
		pts.append(_on_map(p, c))
	c.draw_colored_polygon(pts, color)


## How far inside the edge of the gravel you are: grey is the edge itself, white VERGE inside it
## and black VERGE outside. Drawn from the outside in, one step at a time.
func _draw_trail(c: Control) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color.BLACK)
	var scale := c.size.x / (2.0 * MAP)
	var roads := _roads()
	const STEPS := 72
	for i in STEPS:
		var k := lerpf(-VERGE, ROAD, float(i) / STEPS)
		var grey := Color.WHITE * (0.5 + k / (2.0 * VERGE))
		grey.a = 1.0
		for road in roads:
			var pts := PackedVector2Array()
			for at in road:
				if k < 0.42 or at.distance_to(Station.LOT) > Station.LOT_SIZE.x + 1.0:  # nor on the lot
					pts.append(_on_map(at, c))
			var wide := (ROAD - k) * 2.0 * scale
			c.draw_polyline(pts, grey, wide)
			for at in pts:
				c.draw_circle(at, wide * 0.5, grey)
		if k < 0.42:  # no grass in the middle of these
			for lot: Array in _lots():
				var rim := PackedVector2Array()
				for n in 48:
					var a := n * TAU / 48.0
					rim.append(lot[0] + Vector2.from_angle(a) * (lot[1] + Vector2.ONE * (sin(a * 3.0 + 1.0) * 0.16 + sin(a * 7.0) * 0.07 - k)))
				_patch(c, rim, grey)


## Dead leaves lie around the trees that dropped them.
func _draw_litter(c: Control) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color.BLACK)
	var soft := Shapes.radial(Color.WHITE, Color(1, 1, 1, 0), 0.45)
	for tree in _trees + _scrub:
		var r: float = (tree.tall * 1.1 + 0.4) * c.size.x / (2.0 * MAP)
		c.draw_texture_rect(soft, Rect2(_on_map(tree.at, c) - Vector2(r, r), Vector2(r, r) * 2.0), false, Color(1, 1, 1, 0.42))


## What the light does: grey is as it is, darker is a shadow, and lighter is a lamp. Shadows fall
## away from the moon, and are long while it is low.
func _draw_shade(c: Control) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color(0.5, 0.5, 0.5))
	var scale := c.size.x / (2.0 * MAP)
	var moon := _st.sky.moon
	var away := -Vector2(moon.x, moon.z).normalized()
	var stretch := minf(5.0, 1.0 / tan(asin(moon.y)))
	var side := away.orthogonal()
	var soft := Shapes.radial(Color.WHITE, Color(1, 1, 1, 0), 0.5)
	var night := Color(0.07, 0.10, 0.15)
	for tree in _trees + _scrub:
		var at: Vector2 = tree.at
		var tall: float = tree.tall
		var is_spruce: bool = tree.kind < 0
		var long := tall * stretch
		# What touches the ground is darkest there.
		var r := (0.2 + tall * (0.24 if is_spruce else 0.12)) * scale
		c.draw_texture_rect(soft, Rect2(_on_map(at, c) - Vector2(r, r), Vector2(r, r) * 2.0), false, Color(night, 0.75))
		if at.length() > 90.0:
			continue
		var wide := tall * (0.20 if is_spruce else 0.17)
		if is_spruce:
			for k: float in [1.0, 0.6]:
				_patch(c, PackedVector2Array([at + side * wide * k, at + away * long, at - side * wide * k]), Color(night, 0.30))
			continue
		if tree.kind < KINDS - 1:
			c.draw_line(_on_map(at, c), _on_map(at + away * long * 0.7, c), Color(night, 0.5), maxf(1.0, tall * 0.035 * scale), true)
		c.draw_set_transform(_on_map(at + away * long * 0.62, c), away.angle())
		var size := Vector2(long * 0.46, wide * 1.35) * scale
		c.draw_texture_rect(soft, Rect2(-size, size * 2.0), false, Color(night, 0.42))
		c.draw_set_transform(Vector2.ZERO)

	# The station's own shadow, the dishes', and the shade under the small car. That of the van moves; see shade_van().
	for wing in Rooftop.WINGS:
		var fall := away * (Rooftop.HEIGHT + 3.0) * stretch
		var corners := PackedVector2Array([wing.position, Vector2(wing.end.x, wing.position.y), wing.end, Vector2(wing.position.x, wing.end.y)])
		for k: float in [0.9, 1.0]:
			var all := corners.duplicate()
			for corner in corners:
				all.append(corner + fall * k)
			_patch(c, Geometry2D.convex_hull(all).slice(1), Color(night, 0.4))
	for r: float in [0.8, 1.0, 1.15]:
		for i in Station.DISHES.size() + 1:
			var at: Vector2 = Station.DISHES[i - 1] if i else Station.DISH_AT
			var size: float = Station.SMALL[i - 1] if i else Station.DISH
			_patch(c, _st._oval(at + away * 0.65 * size * stretch, Vector2(0.65 * stretch, 0.7) * size * r, away.angle()), Color(night, 0.2))
	_shade_car(c, Grounds.SMALL_CAR, Grounds.SMALL_CAR_AT, Grounds.SMALL_CAR_TURN, away * 1.35 * stretch, night)


## Moves the shadow of the van, and the light of its lamps, to where it is. At INF there is none.
func shade_van(at: Vector2, turn: float, lit: float) -> void:
	var moon := _st.sky.moon
	if not at.is_finite():
		at = Vector2(10000.0, 0.0)
	_ground.set_shader_parameter("van", Vector4(at.x, at.y, cos(turn), sin(turn)))
	_ground.set_shader_parameter("van_fall", -Vector2(moon.x, moon.z).normalized() * ServiceVan.SIZE.y * minf(5.0, 1.0 / tan(asin(moon.y))))
	_ground.set_shader_parameter("van_lit", lit)


## The shadow of a car, which falls as far as `fall`, and the dark under it.
func _shade_car(c: Control, seen: Rect2, at: Vector2, turn: float, fall: Vector2, night: Color) -> void:
	var body := Grounds._turned(seen, at, turn)
	var shaded := body.duplicate()
	for corner in body:
		shaded.append(corner + fall)
	_patch(c, Geometry2D.convex_hull(shaded).slice(1), Color(night, 0.4))
	for grow: float in [0.15, -0.05, -0.25]:
		_patch(c, Grounds._turned(seen.grow(grow), at, turn), Color(night, 0.45))


# --- what grows on it ---

## A mesh in the making. The normals of a plant point out from its middle rather than from each
## leaf, so it is lit like the round thing that it is.
class Sprout:
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var uvs := PackedVector2Array()
	var kinds := PackedVector2Array()
	var kind := 0.0

	func point(at: Vector3, normal: Vector3, c: Color, uv := Vector2.ZERO) -> void:
		verts.append(at)
		normals.append(normal.normalized())
		colors.append(c.srgb_to_linear())
		uvs.append(uv)
		kinds.append(Vector2(kind, 0))

	func quad(corners: Array, out: Array, tones: Array, cut := Rect2()) -> void:
		var uv := [Vector2(cut.position.x, cut.end.y), cut.position, Vector2(cut.end.x, cut.position.y), cut.end]
		for i: int in [0, 1, 2, 0, 2, 3]:
			point(corners[i], out[i], tones[i], uv[i])

	## A stem through these points, given as [place, thickness, colour].
	func stem(rings: Array, sides := 5) -> void:
		for j in rings.size() - 1:
			for i in sides:
				var a := Vector3(cos(i * TAU / sides), 0, sin(i * TAU / sides))
				var b := Vector3(cos((i + 1) * TAU / sides), 0, sin((i + 1) * TAU / sides))
				var low: Array = rings[j]
				var top: Array = rings[j + 1]
				quad([low[0] + a * low[1], top[0] + a * top[1], top[0] + b * top[1], low[0] + b * low[1]], [a, a, b, b], [low[2], top[2], top[2], low[2]])

	func commit() -> ArrayMesh:
		var out := []
		out.resize(Mesh.ARRAY_MAX)
		out[Mesh.ARRAY_VERTEX] = verts
		out[Mesh.ARRAY_NORMAL] = normals
		out[Mesh.ARRAY_COLOR] = colors
		out[Mesh.ARRAY_TEX_UV] = uvs
		out[Mesh.ARRAY_TEX_UV2] = kinds
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, out)
		return mesh


func _plant_material(is_picture: bool) -> ShaderMaterial:
	var shader := Shader.new()
	shader.code = PLANT.replace("//NIGHT", NIGHT).replace("REACH", "%.1f" % MAP).replace("/*MORE*/", ", depth_draw_never, shadows_disabled" if is_picture else "").replace("//PICTURE", PICTURE if is_picture else "").replace("//TURN", TURN if is_picture else "")
	var m := ShaderMaterial.new()
	m.shader = shader
	return m


## Copies of a mesh. Each is [transform, colour, kind, wind, and how far to move the picture].
## They are divided by direction, and stay in order.
func _scatter(mesh: Mesh, spots: Array, m: Material, until := 0.0) -> Array[MultiMesh]:
	var front := roundi(SECTORS * FRONT * 2.0 / TAU)  # as many groups as fit in front of you
	var groups := []
	for i in SECTORS:
		groups.append([])
	for s: Array in spots:
		var at: Vector3 = s[0].origin
		var way := wrapf(atan2(at.x, -at.z), -FRONT, TAU - FRONT)
		var part := (way + FRONT) / (FRONT * 2.0) * front if way < FRONT else front + (way - FRONT) / (TAU - FRONT * 2.0) * (SECTORS - front)
		groups[mini(int(part), SECTORS - 1)].append(s)
	var made: Array[MultiMesh] = []
	for k in SECTORS:
		if groups[k].is_empty():
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = mesh
		mm.instance_count = groups[k].size()
		for i in mm.instance_count:
			var s: Array = groups[k][i]
			mm.set_instance_transform(i, s[0])
			mm.set_instance_color(i, (s[1] as Color).srgb_to_linear())
			mm.set_instance_custom_data(i, Color(s[2], s[3], s[4], 0.0))
		var all := MultiMeshInstance3D.new()
		all.multimesh = mm
		all.material_override = m
		all.layers = Station.OUTSIDE
		all.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if k >= front:
			all.visibility_range_end = until
		var parent: Node3D = _st if k < front else _st._rooms.roof
		parent.add_child(all)
		made.append(mm)
	return made


func _grow_trees() -> void:
	var twigs := _plant_material(true)
	twigs.set_shader_parameter("sway", 0.006)
	twigs.set_shader_parameter("gain", 2.4)
	twigs.render_priority = -1
	_st.draw_into(twigs, "tex", SPRAY_SHEET, _draw_sprays)
	var pictures := _plant_material(true)
	pictures.render_priority = -2
	pictures.set_shader_parameter("gain", 2.7)
	_st.draw_into(pictures, "tex", BIRCH_SHEET, _draw_birches)
	var trunks := []
	var crowns := Sprout.new()
	for kind in KINDS:
		var trunk := Sprout.new()
		_model_birch(trunk, crowns, kind)
		trunks.append(trunk)
	var picture := Sprout.new()
	for half: Array in [[-0.5, 0.0], [0.0, 0.5]]:
		var low := []
		for x: float in half:
			low.append(Vector3(x * 2.4, 0.25, 0.55))
		var corners := [Vector3(half[0], 0, 0), Vector3(half[0], 1, 0), Vector3(half[1], 1, 0), Vector3(half[1], 0, 0)]
		picture.quad(corners, [low[0], low[0] + Vector3(0, 0.9, 0), low[1] + Vector3(0, 0.9, 0), low[1]],
			[Color(0.45, 0.45, 0.45), Color(0.80, 0.80, 0.80), Color(0.80, 0.80, 0.80), Color(0.45, 0.45, 0.45)], Rect2((half[0] + 0.5) / BIRCHES, 0, 0.5 / BIRCHES, 1))
	var picture_mesh := picture.commit()

	# They are see-through, so those behind have to be drawn first.
	var all := _trees + _scrub
	all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.at.length_squared() > b.at.length_squared())
	var spruce := {true: [], false: []}
	var stems := []
	for kind in KINDS:
		stems.append([])
	var near := []
	var far := []
	for tree in all:
		var tall: float = tree.tall
		var is_near: bool = tree.at.length() < LOD
		var turn := Basis(Vector3.UP, _rng.randf() * TAU)
		if tree.kind < 0:
			var wide := tall * _rng.randf_range(0.75, 1.15)
			spruce[is_near].append([Transform3D(turn * Basis.from_scale(Vector3(wide, tall, wide)), tree.foot), Color("3d4a3b").lerp(Color("6a7355"), tree.tone), 0, 0, 0])
			continue
		var tone := Color.WHITE.darkened(tree.tone * 0.4).lerp(Color("e8c9a0"), 0.35 * _rng.randf())
		if is_near or tree.at in Station.TREES or tree.kind == KINDS - 1:
			var wide := tall * _rng.randf_range(0.8, 1.2)
			var lean := Basis(Vector3.RIGHT, _rng.randfn(0.0, 0.05))
			var spot := Transform3D(lean * turn * Basis.from_scale(Vector3(wide, tall, wide)), tree.foot)
			near.append([spot, tone, tree.kind, _rng.randf(), 0])
			stems[tree.kind].append([spot, tone, tree.kind, 0, 0])
		else:
			var face := Basis(Vector3.UP, atan2(-tree.at.x, -tree.at.y))
			var wide := tall * _rng.randf_range(0.75, 1.1) * (1.0 if _rng.randf() < 0.5 else -1.0)
			far.append([Transform3D(face * Basis.from_scale(Vector3(wide, tall, absf(wide))), tree.foot), tone, 0, 0, float(_rng.randi() % BIRCHES) / BIRCHES])
	_scatter(_model_spruce(17, 9), spruce[true], _solid)
	_scatter(_model_spruce(7, 5), spruce[false], _solid)
	for kind in KINDS - 1:
		_scatter(trunks[kind].commit(), stems[kind], _solid)
	_scatter(crowns.commit(), near, twigs)
	_scatter(picture_mesh, far, pictures)


## A birch one metre high, or a bush of the same twigs: the stems, and branches all round
## them. Each branch is a picture, turned its own way.
func _model_birch(trunks: Sprout, crowns: Sprout, kind: int) -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = 60 + kind
	trunks.kind = kind
	crowns.kind = kind
	var is_bush := kind == KINDS - 1
	var middle := Vector3(0, 0.25 if is_bush else 0.6, 0)
	var stems: int = 1 if is_bush else [1, 2, 3][kind]
	for s in stems:
		var way := dice.randf() * TAU + s * 2.4
		var out: Vector3 = Vector3(cos(way), 0, sin(way)) * (0.05 if s == 0 else 0.22)
		var tall := 1.0 if s == 0 else dice.randf_range(0.7, 0.9)
		var bend := dice.randf() * TAU
		var stem := func(k: float) -> Vector3:
			return Vector3(out.x * k + cos(bend + k * 4.0) * 0.018 * k, k, out.z * k + sin(bend + k * 3.0) * 0.018 * k) * tall
		if not is_bush:
			var rings := []
			for i in 7:
				var k := i / 6.0
				var bark := Color("d6dbd8").lerp(Color("6d6462"), smoothstep(0.45, 0.95, k))
				if i == 0:
					bark = Color("4b4642")
				elif i % 2 == 0:
					bark = bark.darkened(0.35)
				rings.append([stem.call(k * 0.96), lerpf(0.019, 0.003, pow(k, 0.8)) * (1.25 if i == 0 else 1.0), bark])
			trunks.stem(rings, 4)
		var branches: int = 9 if is_bush else [15, 10, 8][kind]
		for i in branches:
			var k := lerpf(0.24, 0.93, (i + dice.randf()) / branches)
			var turn := i * 2.4 + dice.randf_range(-0.5, 0.5)
			var from := Vector3(cos(turn) * 0.06, 0.0, sin(turn) * 0.06) if is_bush else stem.call(k) as Vector3
			var long := dice.randf_range(0.6, 1.0) if is_bush else (0.20 + 0.27 * sin(PI * pow(k, 0.8))) * dice.randf_range(0.8, 1.2) * tall
			var side := Vector3(cos(turn), 0, sin(turn))
			var rise := dice.randf_range(0.9, 2.2) if is_bush else dice.randf_range(0.7, 1.3) + k * 0.6
			var up := (side + Vector3.UP * rise).normalized()
			var cell := Rect2(float(dice.randi() % SPRAYS) / SPRAYS, 0, 1.0 / SPRAYS, 1)
			var flat := up.cross(side.cross(Vector3.UP)).normalized().rotated(up, dice.randf_range(0.3, 1.2) * (1.0 if i % 2 else -1.0))
			# One picture each: they are see-through, and every layer costs as much as the first.
			for across: Vector3 in [flat * long * 0.46]:
				var corners := [from - across, from - across + up * long, from + across + up * long, from + across]
				var tones := []
				var outs := []
				for corner: Vector3 in corners:
					outs.append(corner - middle + Vector3(0, 0.08, 0))
					# Darker in the middle of the crown, where less light gets.
					var open := smoothstep(0.05, 0.42, Vector2(corner.x, corner.z).length()) * 0.6 + corner.y * 0.4
					tones.append(Color.WHITE.darkened(0.5 * (1.0 - open)))
				crowns.quad(corners, outs, tones, cell)


## A spruce one metre high: boughs in rings around the stem, that hang a little at the tips.
func _model_spruce(tiers: int, most: int) -> ArrayMesh:
	var s := Sprout.new()
	var dice := RandomNumberGenerator.new()
	dice.seed = 5
	s.stem([[Vector3.ZERO, 0.02, Color(0.55, 0.45, 0.40)], [Vector3(0, 0.3, 0), 0.015, Color(0.35, 0.30, 0.28)]])
	for j in tiers:
		var k := (j + 0.5) / tiers
		var high := lerpf(0.13, 0.97, pow(k, 0.92))
		var boughs := most - int(k * 3.5)
		for i in boughs:
			var way := (i + 0.5 * (j % 2) + dice.randf_range(-0.22, 0.22)) * TAU / boughs
			var out := Vector3(cos(way), 0, sin(way))
			var across := out.cross(Vector3.UP)
			var long := (0.25 * pow(1.0 - k, 0.85) + 0.018) * dice.randf_range(0.78, 1.2)
			var root := Vector3(0, high + long * 0.10, 0)
			var tip := Vector3(0, high - long * dice.randf_range(0.28, 0.5), 0) + out * long
			var elbow := root.lerp(tip, 0.62) + Vector3(0, long * 0.06, 0)
			var wide := long * 2.4 / most
			var hang := Vector3(0, -long * 0.17, 0)
			var normal := out + Vector3(0, 0.55, 0)
			var dark := Color(0.30, 0.32, 0.34)
			var light := Color(1.0, 1.0, 0.94).darkened(dice.randf() * 0.25)
			var half := dark.lerp(light, 0.45)
			for side: float in [-1.0, 1.0]:
				var wing := elbow + across * wide * side + hang
				var turned := normal + across * side * 0.7
				s.point(root, Vector3.UP + out * 0.4, dark)
				s.point(elbow, normal, half)
				s.point(wing, turned, light)
				s.point(elbow, normal, half)
				s.point(tip, normal, light)
				s.point(wing, turned, light)
	for i in 3:
		var a := Vector3(cos(i * TAU / 3.0), 0, sin(i * TAU / 3.0))
		var b := Vector3(cos((i + 1) * TAU / 3.0), 0, sin((i + 1) * TAU / 3.0))
		s.point(a * 0.013 + Vector3(0, 0.9, 0), a, Color(0.6, 0.6, 0.6))
		s.point(b * 0.013 + Vector3(0, 0.9, 0), b, Color(0.6, 0.6, 0.6))
		s.point(Vector3(0, 1.0, 0), Vector3.UP, Color.WHITE)
	return s.commit()


## Juniper, stones, and the stumps of what was cut for the view.
func _grow_scrub() -> void:
	var knee_high := _plant_material(false)
	knee_high.set_shader_parameter("in_shade", 0.7)
	_shaded.append(knee_high)
	var juniper := Sprout.new()
	var dice := RandomNumberGenerator.new()
	dice.seed = 77
	for i in 26:
		var way := i * 2.4
		var out := Vector3(cos(way), 0, sin(way))
		var r := 0.36 * sqrt(i / 26.0)
		var from := out * r
		var tip := from + out * r * 0.7 + Vector3(0, lerpf(1.0, 0.42, r / 0.36) * dice.randf_range(0.75, 1.1), 0)
		var waist := from.lerp(tip, 0.45)
		for n in 4:
			var a := Vector3(cos(n * TAU / 4.0), 0, sin(n * TAU / 4.0))
			var b := Vector3(cos((n + 1) * TAU / 4.0), 0, sin((n + 1) * TAU / 4.0))
			var fat := dice.randf_range(0.07, 0.10)
			juniper.point(from, out + a, Color(0.28, 0.28, 0.30))
			juniper.point(waist + a * fat, out + a + Vector3(0, 0.3, 0), Color(0.7, 0.7, 0.7))
			juniper.point(waist + b * fat, out + b + Vector3(0, 0.3, 0), Color(0.7, 0.7, 0.7))
			juniper.point(waist + a * fat, out + a + Vector3(0, 0.3, 0), Color(0.7, 0.7, 0.7))
			juniper.point(tip, out * 0.6 + Vector3.UP, Color.WHITE)
			juniper.point(waist + b * fat, out + b + Vector3(0, 0.3, 0), Color(0.7, 0.7, 0.7))
	var stone := Sprout.new()
	var lump := func(ring: int, i: int) -> Vector3:
		var a := (i % 8) * TAU / 8.0
		var up := [0.0, 0.32, 0.62, 0.74][ring] as float
		var r := [1.0, 0.94, 0.58, 0.0][ring] as float
		var bump := 1.0 + 0.2 * sin(a * 2.0 + 1.0 + ring) + 0.13 * sin(a * 5.0 + ring * 2.0)
		return Vector3(cos(a) * r * bump, up + 0.08 * sin(a * 3.0), sin(a) * r * bump * 0.8)
	for ring in 3:
		for i in 8:
			var q := [lump.call(ring, i), lump.call(ring + 1, i), lump.call(ring + 1, i + 1), lump.call(ring, i + 1)]
			var normal: Vector3 = (q[0] + q[1] + q[2] + q[3]) * Vector3(1, 1.4, 1)
			var low := Color(0.42, 0.44, 0.36) if ring == 0 else Color(0.8, 0.8, 0.8)
			var tones := [low, Color(0.85, 0.86, 0.84), Color(0.85, 0.86, 0.84), low]
			stone.quad(q, [normal, normal, normal, normal], tones)
	var stump := Sprout.new()
	stump.stem([[Vector3.ZERO, 0.15, Color(0.3, 0.28, 0.27)], [Vector3(0, 0.12, 0), 0.10, Color(0.62, 0.60, 0.58)], [Vector3(0, 0.34, 0), 0.09, Color(0.7, 0.68, 0.66)]], 8)
	for i in 8:
		stump.point(Vector3(0, 0.34, 0), Vector3.UP, Color("b99c78"))
		for n in 2:
			var a := (i + n) * TAU / 8.0
			stump.point(Vector3(cos(a) * 0.09, 0.34, sin(a) * 0.09), Vector3.UP, Color("d8c3a0"))

	for kind: Array in [[juniper.commit(), 620, Vector2(0.28, 0.75), Color("4a5540"), Color("7a8362"), 0.012],
			[stone.commit(), 420, Vector2(0.10, 0.42), Color("7c807e"), Color("a9aca6"), 0.0], [stump.commit(), 300, Vector2(0.7, 1.2), Color("8d877f"), Color("b5ada3"), 0.0]]:
		var spots := []
		for i in kind[1]:
			var at := _somewhere(12.0, 96.0)
			if _is_bare(at) or kind[5] > 0.0 and _heather.get_noise_2dv(at) < -0.05:
				continue
			if kind[2].x == 0.7 and _st._from_clearing(Station._unbend(at)) > 3.0:
				continue
			var size := lerpf(kind[2].x, kind[2].y, pow(_rng.randf(), 2.0))
			var wide := size * _rng.randf_range(0.9, 1.4)
			spots.append([Transform3D(Basis(Vector3.UP, _rng.randf() * TAU) * Basis.from_scale(Vector3(wide, size, wide)), _foot(at, -0.05 * size)),
				(kind[3] as Color).lerp(kind[4], _rng.randf()), 0, _rng.randf(), 0])
		_scatter(kind[0], spots, knee_high)


## Grass and heather. There is more of it near you, and what is further away is bigger.
func _grow_tufts() -> void:
	var breeze := _plant_material(false)
	breeze.set_shader_parameter("sway", 0.03)
	breeze.set_shader_parameter("in_shade", 0.85)
	breeze.set_shader_parameter("gain", 2.7)
	_shaded.append(breeze)
	var grass := Sprout.new()
	var dice := RandomNumberGenerator.new()
	dice.seed = 31
	for i in 9:  # blades of grass, that hang over
		var way := i * 2.4
		var out := Vector3(cos(way), 0, sin(way))
		var across := out.cross(Vector3.UP) * 0.035
		var from := out * dice.randf_range(0.02, 0.22)
		var tall := dice.randf_range(0.6, 1.1)
		var knee := from + out * 0.16 + Vector3(0, tall * 0.7, 0)
		var tip := from + out * dice.randf_range(0.4, 0.65) + Vector3(0, tall, 0)
		var n := out * 0.25 + Vector3.UP
		grass.quad([from - across, knee, tip, from + across], [n, n, n, n], [Color(0.3, 0.3, 0.28), Color(0.8, 0.8, 0.8), Color.WHITE, Color(0.3, 0.3, 0.28)])
	var heather := Sprout.new()
	for i in 16:  # sprigs of heather, close together
		var way := i * 2.4
		var out := Vector3(cos(way), 0, sin(way))
		var r := 0.5 * sqrt(i / 16.0)
		var across := out.cross(Vector3.UP).rotated(Vector3.UP, dice.randf() * PI) * 0.10
		var from := out * r
		var tip := out * r * 1.35 + Vector3(0, (0.62 - r * 0.5) * dice.randf_range(0.7, 1.2), 0)
		var n := out * r + Vector3.UP
		heather.point(from - across, n, Color(0.32, 0.30, 0.30))
		heather.point(tip, n, Color.WHITE)
		heather.point(from + across, n, Color(0.32, 0.30, 0.30))

	var spots := {true: [], false: []}
	for i in TUFTS:
		var way := _rng.randf_range(-FRONT, TAU - FRONT)
		var far := lerpf(6.0, TUFTS_FAR, pow(_rng.randf(), 0.8))
		var at := Vector2(sin(way), -cos(way)) * far
		var is_wood := _wooded.get_pixelv(_pixel(at, _wooded.get_width())).r > 0.5
		if _is_bare(at) or is_wood and _rng.randf() < 0.45:
			continue
		var is_heather := _heather.get_noise_2dv(at) + _rng.randf_range(-0.1, 0.1) > 0.08
		var size := _rng.randf_range(0.10, 0.24) * (0.8 + far / 55.0) * (1.15 if is_heather else 1.0)
		var tone := Color("6b5650").lerp(Color("8f7a6c"), _rng.randf()) if is_heather else Color("7d7b57").lerp(Color("b3a679"), _rng.randf())
		if not is_heather and _bog.get_noise_2dv(at) > 0.2:
			tone = Color("85674e").lerp(Color("a98d66"), _rng.randf())
		if is_wood:  # blueberry, and grass that gets little light
			tone = tone.lerp(Color("5f5a48"), 0.7)
		var wide := size * _rng.randf_range(0.9, 1.5)
		spots[is_heather].append([Transform3D(Basis(Vector3.UP, _rng.randf() * TAU) * Basis.from_scale(Vector3(wide, size, wide)), _foot(at, -0.01)), tone, 0, _rng.randf(), 0])
	_tufts = _scatter(grass.commit(), spots[false], breeze, REAR_SEEN) + _scatter(heather.commit(), spots[true], breeze, REAR_SEEN)


# --- the pictures of trees ---

const BARK := Color("e2e6e4")
const TWIG := Color(0.74, 0.68, 0.67)
const LEAF := Color("d9b45a")


## Branches with their twigs, that grow from the middle of the lower edge.
func _draw_sprays(c: Control) -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = 17
	var w := c.size.x / SPRAYS
	for i in SPRAYS:
		var foot := Vector2((i + 0.5) * w, c.size.y)
		var bend := dice.randf_range(-0.22, 0.22)
		var last := foot
		for k in 14:
			var part := (k + 1) / 14.0
			var at := foot + Vector2(bend * sin(part * 2.6) * w * 0.4, -part * c.size.y * 0.9)
			c.draw_line(last, at, TWIG.lerp(BARK, 0.35 * (1.0 - part)), lerpf(4.5, 1.2, part), true)
			if k > 1:
				for side: float in [-1.0, 1.0]:
					var way := (at - last).normalized().rotated(side * dice.randf_range(0.45, 0.85))
					_draw_twig(c, at, way, w * lerpf(0.42, 0.16, absf(part - 0.35) * 1.5) * dice.randf_range(0.7, 1.05), 2, i % 2 == 0, dice)
			last = at


func _draw_twig(c: Control, from: Vector2, way: Vector2, long: float, level: int, leaves: bool, dice: RandomNumberGenerator) -> void:
	var last := from
	for i in 4:
		var at := last + way.rotated(dice.randf_range(-0.16, 0.16)) * long * 0.25
		c.draw_line(last, at, Color(TWIG.darkened(dice.randf() * 0.3), 0.95 if level == 2 else 0.8), 1.7 if level == 2 else 1.2, true)
		if level > 0:
			_draw_twig(c, at, way.rotated((1.0 if i % 2 else -1.0) * dice.randf_range(0.4, 0.9)), long * 0.42, level - 1, leaves, dice)
		elif leaves and dice.randf() < 0.10:
			c.draw_circle(at, dice.randf_range(1.8, 3.2), LEAF.darkened(dice.randf() * 0.4), true, -1.0, true)
		last = at


## A row of bare birches, for those far away: pale stems, a haze of twigs, and the last yellow leaves.
func _draw_birches(c: Control) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 41
	var w := c.size.x / BIRCHES
	for i in BIRCHES:
		var stems := 1 + i % 3
		for k in stems:
			var out := (k - (stems - 1) * 0.5) * 0.13 + rng.randf_range(-0.04, 0.04)
			_draw_birch(c, Vector2((i + 0.5) * w + out * 40.0, c.size.y), out, c.size.y * rng.randf_range(0.80, 0.97) * (1.0 - absf(out)), rng, i % 2 == 0)


## One stem that leans `out`, with branches that reach up and out from low on it to the top.
func _draw_birch(c: Control, foot: Vector2, out: float, tall: float, rng: RandomNumberGenerator, leaves: bool) -> void:
	var stem := func(k: float) -> Vector2: return foot + Vector2(out * k + sin(k * 5.0 + out * 40.0) * 0.012, -k) * tall
	for i in 26:
		var k := lerpf(0.2, 0.97, i / 25.0)
		var side := 1.0 if i % 2 else -1.0
		var from: Vector2 = stem.call(k)
		var reach := tall * (0.27 * sin(PI * pow(k, 0.8)) + 0.04) * rng.randf_range(0.5, 1.25)
		var way := Vector2(side * rng.randf_range(0.5, 0.8), -1.0).normalized()
		var tip := from + way * reach
		c.draw_line(from, tip, Color(TWIG, 0.95), 2.0, true)
		for n in 7:
			var at := from.lerp(tip, 0.25 + n * 0.12)
			var end := at + way.rotated(rng.randf_range(-0.9, 0.9)) * reach * rng.randf_range(0.22, 0.42)
			c.draw_line(at, end, Color(TWIG, 0.75), 1.3, true)
			# The finest twigs hang.
			c.draw_line(end, end + Vector2(rng.randf_range(-3, 3), rng.randf_range(4, 12)), Color(TWIG, 0.5), 1.1, true)
			if leaves and rng.randf() < 0.16:
				c.draw_circle(end, rng.randf_range(1.2, 2.4), LEAF, true, -1.0, true)
	for i in 20:
		var k := i / 20.0
		c.draw_line(stem.call(k), stem.call(k + 0.05), BARK.lerp(TWIG, k * k), lerpf(6.0, 1.2, k), true)
		if i % 3 == 1:
			c.draw_line(stem.call(k), stem.call(k) + Vector2(3, 0), Color("4a4644"), 1.6)
