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

const DOWNWIND := Vector2(0.94, 0.342)  ## Where the wind goes: to the right as you look out of the window. On the map it comes from the south-east, down the valley, and goes out along the fjord.
const NEAR := 3.0          ## The ground begins under the house,
const FAR := Station.FIELD_FAR  ## and ends here.
const MAP := 120.0         ## The maps reach this far to every side.
const RINGS := 110         ## Close enough together for the banks of the river.
const FRONT := 1.29        ## What is further than this to either side, in radians, can't be seen from the window.
const COLUMNS := Vector2i(150, 190)  ## Of the ground in front, and of the rest.
const LOD := 38.0          ## Trees closer to the house than this are modelled,
const LOD_ROAD := 14.0     ## and so are those this close to a road, since you walk there. The rest are pictures.
const TREES := 17000       ## How many are tried, for all the woods.
const GROWN := 2.2         ## The land is on a smaller scale than the house. Trees on that scale would look like bushes next to it, so they are this much taller.
const THINNED := 0.39      ## Bigger trees stand further apart: this share of the spruces is left,
const SEEDED := 0.17       ## and this share of the birches, but others stand around each of them.
const SCRUB := 5200        ## The same for the bushes between them,
const TUFTS := 30000       ## and for the grass and heather,
const MORE_TUFTS := 7000   ## And around the house, besides.
const TUFTS_FAR := 66.0    ## which goes on as far as this. Further out it would be thinner than a pixel.
const REAR_SEEN := 62.0    ## The grass behind the station isn't drawn from further away than this: the middle of a group of it.
const STONES := 900         ## On the heath, tried,
const STONE_GROUPS := 26   ## and most of them in this many groups.
const COBBLES := 420       ## Along the edges of the river,
const BOULDERS := 150      ## and in it; about a third of these are left.
const SECTORS := 10        ## Whatever grows is in this many groups, so that only those in view are drawn.
const ROAD := 0.75         ## Half the width of the road.
const VERGE := 1.5         ## The map of the road tells how far you are from its edge, up to this.
const HOUSE_GAP := 0.25    ## Nothing grows closer to the walls than this.

## How the wind moves each sort of thing. It is given to every copy, in INSTANCE_CUSTOM.y.
enum { STILL, BIRCH, SPRUCE, BUSH, GRASS, HEATHER, JUNIPER }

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
// How high the bumps are here: the small ones, that you see the slope of, and with the wide ones.
float small_bumps(vec2 p) {
	vec3 a = texture(grain, p / 6.1).rgb;
	return a.g * 0.42 + a.r * 0.30;
}
vec2 along(vec2 p, vec2 way) {
	return vec2(dot(p, way), dot(p, vec2(-way.y, way.x)));
}
// Dead grass lies the way the wind has combed it, and bends around the tussocks.
float strands(vec2 p, float which) {
	vec2 q = p + (texture(grain, p / 5.3).rb - 0.5) * 0.3;
	return mix(texture(grain, along(q, vec2(0.97, 0.24)) / vec2(1.9, 0.24)).r,
		texture(grain, along(q, vec2(0.72, 0.69)) / vec2(1.7, 0.21) + 0.3).r, smoothstep(0.4, 0.6, which));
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
	float low = small_bumps(p);
	vec3 broad = texture(grain, p.yx / 17.3 + 0.37).rgb;
	float h = low + broad.g * 0.55 + broad.b * 0.35;
	float edge = (texture(trail, map).r - 0.5) * 2.0 * VERGE + (wide.g - 0.5) * 0.25 + (fine.r - 0.5) * 0.10;
	float gravel = smoothstep(-0.12, 0.12, edge);
	float comb = gravel * smoothstep(0.50, 0.64, edge + (fine.r - 0.5) * 0.3);  // grass between the wheels
	float soil = smoothstep(-0.25, 0.05, edge) * (1.0 - gravel);
	float leaves = clamp(texture(litter, map).r * 1.5 + (wide.g - 0.5) * 0.35, 0.0, 1.0);

	// Faded grass, that covers everything. It is only a little darker between the tussocks.
	float tip = clamp(0.10 + 0.85 * strands(p, wide.g) + 0.18 * (h - 0.8), 0.0, 1.0);
	vec3 grass = mix(tone(0.36, 0.33, 0.24), tone(0.56, 0.51, 0.37), tip);
	grass = mix(grass, mix(tone(0.31, 0.31, 0.22), tone(0.47, 0.46, 0.33), tip), 0.6 * smoothstep(0.42, 0.66, wide.b));
	// Crowberry and heather, with a little pale lichen between.
	vec3 heather = mix(tone(0.20, 0.21, 0.17), tone(0.38, 0.33, 0.29), clamp(fine.r * 0.7 + grit.b * 0.4, 0.0, 1.0));
	heather = mix(heather, tone(0.46, 0.47, 0.41), 0.25 * smoothstep(0.70, 0.85, grit.b + (wide.r - 0.5) * 0.5));
	// Moor grass where it is wet, tawny by now.
	vec3 bog = mix(tone(0.33, 0.27, 0.20), tone(0.52, 0.42, 0.29), tip);
	// Under the trees: brown leaves and moss, with the last yellow ones on top.
	vec3 floor_ = mix(tone(0.27, 0.23, 0.20), tone(0.47, 0.39, 0.31), smoothstep(0.3, 0.75, fine.r * 0.6 + fine.g * 0.5));
	floor_ = mix(floor_, tone(0.27, 0.30, 0.19), 0.8 * smoothstep(0.52, 0.68, wide.g + (h - 0.8) * 0.4));
	floor_ = mix(floor_, tone(0.50, 0.40, 0.25), 0.5 * smoothstep(0.62, 0.72, texture(grain, p / 0.8).g));
	// Gravel, packed and damp where the wheels go, with a few bigger stones beside that.
	float wheel = smoothstep(0.17, 0.05, abs(edge - 0.33));
	vec3 stones = mix(tone(0.33, 0.32, 0.30), tone(0.50, 0.49, 0.46), mix(texture(grain, p / 0.35).g, 0.45, wheel * 0.7));
	stones = mix(stones, tone(0.56, 0.55, 0.52), 0.5 * (1.0 - wheel) * smoothstep(0.72, 0.85, texture(grain, p.yx / 1.1).g));
	stones *= 1.0 - 0.18 * wheel;

	vec3 c = mix(grass, heather, smoothstep(0.50, 0.60, kind.r + (h - 0.8) * 0.16));
	c = mix(c, bog, smoothstep(0.62, 0.72, kind.g + (h - 0.8) * 0.12));
	c = mix(c, floor_, smoothstep(0.25, 0.65, leaves + (h - 0.8) * 0.25));
	c = mix(c, tone(0.30, 0.27, 0.21), soil * 0.4);
	c = mix(c, stones, gravel);
	c = mix(c, grass * 0.9, comb * 0.85);
	// Gravel along the river, dark where it is wet. COLOR.r is metres above the water.
	c = mix(c, stones * 0.6, 1.0 - smoothstep(0.10, 0.28, COLOR.r + (h - 0.8) * 0.15));
	c *= mix(0.5, 1.0, smoothstep(0.02, 0.09, COLOR.r));
	c *= 0.85 + 0.30 * wide.r;
	vec3 light = texture(shade, map).rgb;
	vec2 q = from_van(p - van.xy);
	if (dot(q, q) < 900.0) {
		light = under_van(light, q);
		EMISSION = c * by_lamps(q);
	}
	ALBEDO = by_night(c) * max(light * 2.0, vec3(0.46, 0.48, 0.52)) * 2.1;

	float step_ = 0.05 + 0.0016 * length(VERTEX);
	float rough = mix(1.0, 0.5, gravel) * 0.17;
	vec2 slope = vec2(small_bumps(p + vec2(step_, 0.0)) - low, small_bumps(p + vec2(0.0, step_)) - low) / step_ * rough;
	NORMAL = normalize((VIEW_MATRIX * vec4(normalize(up - vec3(slope.x, 0.0, slope.y)), 0.0)).xyz);
	ROUGHNESS = 1.0;
}"

## In moonlight you see little colour, and most of it is blue.
const NIGHT := "vec3 by_night(vec3 c) {
	return mix(c, dot(c, vec3(0.30, 0.55, 0.15)) * vec3(0.84, 1.0, 1.12), 0.42);
}"

## A wind of 6 m/s, a moderate breeze. Gusts of 3 to 16 seconds cross the land a little faster than that,
## so one tree after another bends, and between them it nearly calms down. A tree leans away from the
## wind, and sways around that at a rate of its own: about once a second for a birch of five metres, which goes
## a few centimetres at the top. Bare birches catch little wind but are slender, and spruces hardly move but for
## their boughs. Everything in one tree shares the same curve, from its foot, so that it stays in one piece.
const WIND := "const vec2 DOWNWIND = vec2(EAST, SOUTH);
uniform float now = 0.0;      // in seconds, as the wind goes
uniform float breeze = 1.0;   // 1 is 6 m/s
uniform float flutter = 0.0;  // for the pictures of twigs: how much they tremble at the tips
// For each sort: how far it bends for its height, how much of that it sways, how often times its height, and how far its limbs go.
const vec4 SORTS[7] = { vec4(0.0),
	vec4(0.006, 0.70, 4.5, 0.005),
	vec4(0.0022, 0.35, 6.0, 0.0018),
	vec4(0.020, 0.60, 1.1, 0.020),
	vec4(0.100, 0.35, 0.5, 0.020),
	vec4(0.040, 0.40, 0.6, 0.012),
	vec4(0.012, 0.40, 1.2, 0.008) };
// How hard it blows here and now: 1 is the mean. The same as gust() below.
float gust(vec2 p, bool is_low, float t) {
	float d = dot(p, DOWNWIND) - 7.0 * t;
	float s = dot(p, vec2(-DOWNWIND.y, DOWNWIND.x));
	float g = 0.50 * sin(d * 0.056 + s * 0.031 + 1.3 * sin(s * 0.045 + t * 0.05))
		+ 0.32 * sin(d * 0.131 - s * 0.083 + 1.7) + 0.22 * sin(d * 0.287 + s * 0.19 + 4.1);
	if (is_low) {
		g += 0.25 * sin(d * 1.1 + s * 0.7);
	}
	return max(0.0, 1.0 + 0.8 * g) * breeze;
}
// How far it moves a point of a plant, in metres in the world.
vec3 blow(vec3 v, float loose, float tip, mat4 m, int sort, float t) {
	vec4 how = SORTS[sort];
	float tall = length(m[1].xyz);
	vec2 p = m[3].xz;
	float u = gust(p, sort >= 4, t);
	vec4 r = fract(sin(dot(p, vec2(12.99, 78.23))) * vec4(437.585, 225.781, 196.423, 334.127)) * 6.283;
	float w = 6.283 * min(how.z / tall, 3.2);
	// Two tones close together each way, so that it swells and fades and never repeats.
	float along = 0.6 * sin(w * 0.94 * t + r.x) + 0.4 * sin(w * 1.07 * t + r.y);
	float aside = 0.6 * sin(w * 1.02 * t + r.z) + 0.4 * sin(w * 0.89 * t + r.w);
	float h = max(v.y, 0.0);
	float curve = h * h * (1.5 - 0.5 * min(h, 1.5));
	vec2 side = vec2(-DOWNWIND.y, DOWNWIND.x);
	vec2 level = (DOWNWIND * (u * u + how.y * u * along) + side * 0.8 * how.y * u * aside) * how.x * tall * curve;
	vec3 to = vec3(level.x, -0.6 * dot(level, level) / max(h * tall, 0.05), level.y);
	// Each limb also moves on its own, from where it is attached, and a small one more often.
	float amount = fract(loose) / 0.9;
	if (amount > 0.01) {
		float limb = floor(loose);
		float own = limb * 2.4 + r.x;
		float often = min(w * (1.9 + 1.5 * fract(limb * 0.618)), 25.0);
		float a = sin(often * t + own);
		float b = sin(often * 0.83 * t + own * 1.7);
		a += flutter * tip * 0.3 * sin(28.0 * t + own * 3.0 + dot(v, vec3(40.0)));
		vec2 out_ = DOWNWIND * a * 0.8 + side * b * 0.5;
		// The boughs of a spruce go up and down. Twigs go every way.
		to += (sort == 2 ? vec3(out_.x * 0.3, a, out_.y * 0.3) : vec3(out_.x, b * 0.45, out_.y)) * how.w * tall * amount * u;
	}
	return to;
}"

## What grows. How each point moves in the wind is in UV2.y: its limb, and after the point how loose it is.
const PLANT := "shader_type spatial;
render_mode cull_disabled, vertex_lighting, diffuse_lambert, specular_disabled/*MORE*/;
uniform sampler2D tex : filter_linear_mipmap;
uniform sampler2D shade : filter_linear_mipmap, repeat_disable;
uniform float in_shade = 0.0;  // how much the shadows on the ground also fall on this
uniform float gain = 2.0;
//NIGHT
//WIND
//KNOWS
void vertex() {
	UV.x += INSTANCE_CUSTOM.x;
	//TURN
	//VERTEX
	COLOR.rgb *= mix(1.0, textureLod(shade, MODEL_MATRIX[3].xz / (2.0 * REACH) + 0.5, 1.0).g * 2.0, in_shade);
	vec3 blown = vec3(0.0);
	int sort = int(INSTANCE_CUSTOM.y + 0.5);
	if (sort > 0) {
		// Back from the world to the plant, which is turned and scaled but never skewed.
		blown = blow(VERTEX, UV2.y, 1.0 - UV.y, MODEL_MATRIX, sort, now) * mat3(MODEL_MATRIX)
			/ vec3(dot(MODEL_MATRIX[0].xyz, MODEL_MATRIX[0].xyz), dot(MODEL_MATRIX[1].xyz, MODEL_MATRIX[1].xyz), dot(MODEL_MATRIX[2].xyz, MODEL_MATRIX[2].xyz));
		VERTEX += blown;
	}
}
void fragment() {
	ALBEDO = COLOR.rgb;
	ROUGHNESS = 1.0;
	//LOOK
	ALBEDO = by_night(ALBEDO) * gain;
}"
## A picture that was drawn on nothing gets darker along its edges. Dividing by how much is there undoes that.
const PICTURE := "vec4 c = texture(tex, UV);
	ALPHA = min(1.0, c.a * 1.25);
	ALBEDO *= pow(c.rgb / max(c.a, 0.04), vec3(2.2));"

## It turns around its stem, to face you wherever you walk, and the light on it turns along.
const TURN := "vec3 you = inverse(mat3(MODEL_MATRIX)) * (CAMERA_POSITION_WORLD - MODEL_MATRIX[3].xyz);
	vec2 ahead = normalize(you.xz);
	VERTEX.xz = vec2(VERTEX.x * ahead.y + VERTEX.z * ahead.x, VERTEX.z * ahead.y - VERTEX.x * ahead.x);
	NORMAL.xz = vec2(NORMAL.x * ahead.y + NORMAL.z * ahead.x, NORMAL.z * ahead.y - NORMAL.x * ahead.x);"

var grain: ImageTexture    ## Three kinds of noise that repeat, also for the river.

var _st: Station
var _rng := RandomNumberGenerator.new()
var _heather := FastNoiseLite.new()
var _bog := FastNoiseLite.new()
var _glade := FastNoiseLite.new()
var _wooded: Image         ## Where trees are.
var _bare: Image           ## Where nothing grows, because of the road or a building.
var _close: Image          ## Where you can get to, or nearly.
var _trees: Array[Dictionary] = []  ## at (x and z), foot, tall, kind (as in trees.gd, or -1 for spruce), and tone.
var _scrub: Array[Dictionary] = []
var _stones: Array[Dictionary] = []  ## at, and half: how long they are to each side.
var _tufts: Array[MultiMesh] = []
var _ground: ShaderMaterial
var _now := 0.0            ## How long the wind has blown, in seconds.
var _windy: Array[ShaderMaterial] = []   ## All that moves in it.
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
	_mark_bare()
	_place_trees()
	_mark_wooded()
	_place_scrub()
	_place_stones()
	_build_ground()
	_grow_trees()
	_grow_stones()
	_grow_stumps()
	_grow_heath()
	_st.draw_into(_ground, "shade", Vector2i(2048, 2048), _draw_shade, _shaded)


## A third of the grass, for slower computers.
func thin_out(on: bool) -> void:
	for mm in _tufts:
		mm.visible_instance_count = mm.instance_count / 3 if on else -1


# --- the wind ---

func tick(delta: float) -> void:
	_now += delta
	for m in _windy:
		m.set_shader_parameter("now", _now)


## How hard it blows somewhere right now: 1 is the mean, 6 m/s. The same as in WIND, so that what you
## hear is the gust you see.
func gust(at: Vector2) -> float:
	var d := at.dot(DOWNWIND) - 7.0 * _now
	var s := at.dot(Vector2(-DOWNWIND.y, DOWNWIND.x))
	var g := 0.50 * sin(d * 0.056 + s * 0.031 + 1.3 * sin(s * 0.045 + _now * 0.05)) \
		+ 0.32 * sin(d * 0.131 - s * 0.083 + 1.7) + 0.22 * sin(d * 0.287 + s * 0.19 + 4.1)
	return maxf(0.0, 1.0 + 0.8 * g)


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
			blot.call(river[i].lerp(river[i + 1], k / 4.0), Vector2.ONE * 3.2)


## Trees where woods grow, apart from the clearing: birch, which has dropped its leaves by now, and
## spruce, planted in some places and seeded from there. Birches stand in groups, where one has seeded others or
## several have grown from an old stump. Most are thin and young, and a few are tall.
func _place_trees() -> void:
	for i in TREES:
		var at := _somewhere(17.0, FAR)
		var thin := _glade.get_noise_2dv(at)
		var planted := sin(at.x * 0.06 + 2.0) + sin(at.y * 0.1 + at.x * 0.03)
		var stand := smoothstep(1.0, 1.7, planted)
		if _rng.randf() < 0.03 + 0.79 * stand:
			if thin > -0.42 and _rng.randf() < (0.72 + thin) * THINNED:
				# Those that were planted are as old as each other.
				_plant(at, GROWN * lerpf(_rng.randf_range(1.2, 3.6), 2.9 * _rng.randf_range(0.86, 1.12), stand), -1)
			continue
		if _rng.randf() > smoothstep(-0.35, 0.25, thin) * SEEDED:
			continue
		var tall := GROWN * (0.9 + 3.0 * pow(_rng.randf(), 1.6))
		_plant(at, tall, _rng.randi() % Trees.BIRCHES.size())
		for k in _rng.randi() % 4:
			_plant(at + Vector2.from_angle(_rng.randf() * TAU) * _rng.randf_range(0.6, 2.6), tall * _rng.randf_range(0.5, 0.92), _rng.randi() % Trees.BIRCHES.size())
	for spot in Station.TREES:
		_trees.append({"at": spot, "foot": _foot(spot, -0.04), "tall": _rng.randf_range(2.3, 3.2) * GROWN, "kind": _rng.randi() % Trees.BIRCHES.size(), "tone": _rng.randf()})


## A tree, unless it would stand where it can't.
func _plant(at: Vector2, tall: float, kind: int) -> void:
	var far := at.length()
	if far < 17.0 or far > FAR:
		return
	var edge := _st._from_clearing(Station._unbend(at))
	if not _is_front(at):
		# Nothing has been cleared there, but they don't stand right by the house either.
		edge = minf(edge, far - 24.0 - 5.0 * _glade.get_noise_2d(at.x * 1.6, at.y * 1.6))
	if edge < 0.0 or _is_bare(at) or not _st._is_wood(at.x, at.y):
		return
	if edge < 6.0:
		tall *= _rng.randf_range(0.4, 0.85)  # young ones along the edge
	if not _hides_fjord(at, tall):
		_trees.append({"at": at, "foot": _foot(at, -0.04), "tall": tall, "kind": kind, "tone": _rng.randf()})


## Whatever grows in front of the fjord has been cut, for the view.
func _hides_fjord(at: Vector2, tall: float) -> bool:
	var spot := Station._unbend(at)
	var line := spot.x / -spot.y
	return _is_front(at) and line > -0.34 and line < 0.55 and (_st.height_at(at) + tall - Station.EYES) / at.length() > -0.062


func _mark_wooded() -> void:
	_wooded = Image.create_empty(160, 160, false, Image.FORMAT_L8)
	for tree in _trees:
		_wooded.fill_rect(Rect2i(_pixel(tree.at, 160) - Vector2i.ONE, Vector2i.ONE * 3), Color.WHITE)


## Willow and dwarf birch, in thickets in the woods and along the edge of them. Most are low, but
## some of the willows are taller than you.
func _place_scrub() -> void:
	for i in SCRUB:
		var at := _somewhere(15.0, 74.0)
		var edge := _st._from_clearing(Station._unbend(at))
		if not _is_front(at):
			edge = minf(edge, at.length() - 24.0)
		if _is_bare(at) or _rng.randf() > smoothstep(-7.0, 4.0, edge) * 0.8 + 0.035 or not _st._is_wood(at.x, at.y):
			continue
		if _heather.get_noise_2dv(at * 2.0) < _rng.randf_range(-0.05, 0.2):
			continue
		var tall := _rng.randf_range(1.2, 2.2) if edge > 0.0 and _rng.randf() < 0.22 else _rng.randf_range(0.35, 0.8)
		if tall > 1.0 and _hides_fjord(at, tall):
			continue
		_scrub.append({"at": at, "foot": _foot(at, -0.03), "tall": tall, "kind": Trees.BIRCHES.size() + _rng.randi() % Trees.BUSHES, "tone": _rng.randf()})


## Whether you see a tree from so close that it has to be modelled.
func _is_near(at: Vector2, roads: Array[PackedVector2Array]) -> bool:
	return at.length() < LOD or roads.any(func(road: PackedVector2Array) -> bool:
		for i in range(0, road.size(), 2):
			if at.distance_squared_to(road[i]) < LOD_ROAD * LOD_ROAD:
				return true
		return false)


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
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	for j in RINGS + 1:
		var far := 0.8 if j == 0 else NEAR * pow(FAR / NEAR, float(j - 1) / (RINGS - 1))  # up to the walls
		for i in columns + 1:
			var way := lerpf(from, to, float(i) / columns)
			var at := Vector2(sin(way), -cos(way)) * far
			var high := _st.height_at(at)
			verts.append(Vector3(at.x, high, at.y))
			colors.append(Color(Grounds.above_water(at, high), 0, 0))
			normals.append(Vector3(high - _st.height_at(at + Vector2(0.6, 0)), 0.6, high - _st.height_at(at + Vector2(0, 0.6))).normalized())
			if i < columns and j < RINGS:
				var k := j * (columns + 1) + i
				indices.append_array(PackedInt32Array([k, k + columns + 1, k + 1, k + 1, k + columns + 1, k + columns + 2]))
	var out := []
	out.resize(Mesh.ARRAY_MAX)
	out[Mesh.ARRAY_VERTEX] = verts
	out[Mesh.ARRAY_NORMAL] = normals
	out[Mesh.ARRAY_COLOR] = colors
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
	const FLAT := 0.18
	for i in STEPS:
		var k := lerpf(-VERGE, ROAD, float(i) / STEPS)
		var grey := Color.WHITE * (0.5 + k / (2.0 * VERGE))
		grey.a = 1.0
		for road in roads:
			var pts := PackedVector2Array()
			for at in road:
				if k < FLAT or at.distance_to(Station.LOT) > Station.LOT_SIZE.x + 1.0:  # nor on the lot
					pts.append(_on_map(at, c))
			var wide := (ROAD - k) * 2.0 * scale
			c.draw_polyline(pts, grey, wide)
			for at in pts:
				c.draw_circle(at, wide * 0.5, grey)
		if k < FLAT:  # no wheel tracks or grass in the middle of these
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
		if not Trees.is_bush(tree.kind):
			c.draw_line(_on_map(at, c), _on_map(at + away * long * 0.7, c), Color(night, 0.5), maxf(1.0, tall * 0.035 * scale), true)
		c.draw_set_transform(_on_map(at + away * long * 0.62, c), away.angle())
		var size := Vector2(long * 0.46, wide * 1.35) * scale
		c.draw_texture_rect(soft, Rect2(-size, size * 2.0), false, Color(night, 0.42))
		c.draw_set_transform(Vector2.ZERO)

	for s in _stones:
		if s.half > 0.16:
			for spot: Array in [[Vector2.ZERO, 1.35, 0.75], [away * s.half * 0.9, 1.2, 0.5]]:
				var r: float = s.half * spot[1] * scale
				c.draw_texture_rect(soft, Rect2(_on_map(s.at + spot[0], c) - Vector2(r, r), Vector2(r, r) * 2.0), false, Color(night, spot[2]))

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
	var moves := PackedVector2Array()
	var loose := 0.0  ## How the next points move in the wind; see loose() in trees.gd.

	func point(at: Vector3, normal: Vector3, c: Color, uv := Vector2.ZERO) -> void:
		verts.append(at)
		normals.append(normal.normalized())
		colors.append(c.srgb_to_linear())
		uvs.append(uv)
		moves.append(Vector2(0, loose))

	func quad(corners: Array, out: Array, tones: Array, cut := Rect2(), moving := []) -> void:
		var uv := [Vector2(cut.position.x, cut.end.y), cut.position, Vector2(cut.end.x, cut.position.y), cut.end]
		for i: int in [0, 1, 2, 0, 2, 3]:
			if moving:
				loose = moving[i]
			point(corners[i], out[i], tones[i], uv[i])
		if moving:
			loose = 0.0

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
		out[Mesh.ARRAY_TEX_UV2] = moves
		# Triangles share the corners that are the same, which saves half of the work or more.
		var st := SurfaceTool.new()
		st.create_from_arrays(out)
		st.index()
		var mesh := st.commit()
		return mesh


## `look` gives the colour of a point, `at_vertex` gets it ready, and `knows` is what those two need.
func _plant_material(look := "", more := "", at_vertex := "", knows := "") -> ShaderMaterial:
	var shader := Shader.new()
	shader.code = PLANT.replace("//NIGHT", NIGHT).replace("//WIND", WIND.replace("EAST", "%.3f" % DOWNWIND.x).replace("SOUTH", "%.3f" % DOWNWIND.y)).replace("REACH", "%.1f" % MAP).replace("/*MORE*/", more) \
		.replace("//VERTEX", at_vertex).replace("//KNOWS", knows).replace("//LOOK", look)
	var m := ShaderMaterial.new()
	m.shader = shader
	_windy.append(m)
	return m


## Copies of a mesh. Each is [transform, colour, how the wind moves it, and how far to move the picture].
## Stones have two more; see KNOWS in rocks.gd.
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
			mm.set_instance_custom_data(i, Color(s[3], s[2], s[4] if s.size() > 4 else 0.0, s[5] if s.size() > 5 else 0.0))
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
	const SEE_THROUGH := ", depth_draw_never, shadows_disabled"
	var twigs := _plant_material(PICTURE + Trees.SPRAY_LOOK, SEE_THROUGH)
	twigs.set_shader_parameter("gain", 2.4)
	twigs.set_shader_parameter("flutter", 1.0)
	twigs.render_priority = -1
	_st.draw_into(twigs, "tex", Trees.SPRAY_SHEET, Trees.draw_sprays)
	var pictures := _plant_material(PICTURE + "\n	ALPHA *= smoothstep(0.0, 0.03, 1.0 - UV.y);  // no hard edge where it meets the ground", SEE_THROUGH, TURN)
	pictures.set_shader_parameter("gain", 2.7)
	pictures.render_priority = -2
	_st.draw_into(pictures, "tex", Trees.PICTURE_SHEET, Trees.draw_birches)
	var bark := _plant_material(Trees.BARK_LOOK, "", Trees.BARK_VERTEX, Trees.BARK_KNOWS)
	bark.set_shader_parameter("grain", grain)
	var needles := _plant_material(Trees.NEEDLE_LOOK)
	needles.set_shader_parameter("gain", 2.3)
	_st.draw_into(needles, "tex", Trees.BOUGH_SHEET, Trees.draw_boughs)

	var picture := Sprout.new()
	for half: Array in [[-0.5, 0.0], [0.0, 0.5]]:
		var low := []
		for x: float in half:
			low.append(Vector3(x * 2.4, 0.25, 0.55))
		var corners := [Vector3(half[0], 0, 0), Vector3(half[0], 1, 0), Vector3(half[1], 1, 0), Vector3(half[1], 0, 0)]
		var tone := Color(0.85, 0.85, 0.85)
		picture.quad(corners, [low[0], low[0] + Vector3(0, 0.9, 0), low[1] + Vector3(0, 0.9, 0), low[1]],
			[tone, tone, tone, tone], Rect2((half[0] + 0.5) / Trees.PICTURES, 0, 0.5 / Trees.PICTURES, 1))

	# The twigs are see-through, so those behind have to be drawn first.
	var all := _trees + _scrub
	all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.at.length_squared() > b.at.length_squared())
	var spruce := {}
	for is_near: bool in Trees.SPRUCES:
		spruce[is_near] = []
		for shape: int in Trees.SPRUCES[is_near]:
			spruce[is_near].append([])
	var near := []
	for kind in Trees.kinds():
		near.append([])
	var far := []
	var roads := _roads()
	for tree in all:
		var tall: float = tree.tall
		var is_near := _is_near(tree.at, roads)
		var is_bush := Trees.is_bush(tree.kind)
		var lean := Basis(Vector3.RIGHT.rotated(Vector3.UP, _rng.randf() * TAU), _rng.randfn(0.0, 0.02 if tree.kind < 0 else 0.045))
		var turn := lean * Basis(Vector3.UP, _rng.randf() * TAU)
		if tree.kind < 0:
			var wide := tall * _rng.randf_range(0.72, 1.12)
			var shapes: Array = spruce[is_near]
			shapes[_rng.randi() % shapes.size()].append([Transform3D(turn * Basis.from_scale(Vector3(wide, tall, wide)), tree.foot), Color("4c5e4e").lerp(Color("74856a"), tree.tone), SPRUCE, 0])
			continue
		var tone := Color.WHITE.darkened(tree.tone * 0.35).lerp(Color("e8c9a0"), 0.35 * _rng.randf())
		if is_near or tree.at in Station.TREES or is_bush:
			var wide := tall * (_rng.randf_range(1.0, 1.5) if is_bush else _rng.randf_range(0.85, 1.15))
			near[tree.kind].append([Transform3D(turn * Basis.from_scale(Vector3(wide, tall, wide)), tree.foot), tone * 1.2 if is_bush else tone, BUSH if is_bush else BIRCH, 0])
		else:
			var face := Basis(Vector3.UP, atan2(-tree.at.x, -tree.at.y))
			var wide := tall * Trees.PICTURE_WIDE * _rng.randf_range(0.85, 1.15) * (1.0 if _rng.randf() < 0.5 else -1.0)
			far.append([Transform3D(face * Basis.from_scale(Vector3(wide, tall, absf(wide)) / Trees.PICTURE_FILL), tree.foot), tone, BIRCH, float(_rng.randi() % Trees.PICTURES) / Trees.PICTURES])
	for is_near: bool in spruce:
		for shape: int in Trees.SPRUCES[is_near]:
			_scatter(Trees.spruce(shape, is_near), spruce[is_near][shape], needles)
	for kind in Trees.kinds():
		var bones := Trees.skeleton(kind)
		_scatter(Trees.wood(bones), near[kind], bark)
		_scatter(Trees.crown(bones, Trees.is_bush(kind)), near[kind], twigs)
	_scatter(picture.commit(), far, pictures)


## Most stones are small, and lie in groups with a few big ones. Those that you could walk into are small.
func _place_stones() -> void:
	var walk := Grounds.outline()
	var groups: Array[Vector2] = []
	for i in STONE_GROUPS:
		groups.append(_somewhere(12.0, 80.0))
	for i in STONES:
		var at := _somewhere(8.0, 96.0)
		if i % 5 < 3:
			at = groups[i % STONE_GROUPS] + Vector2(_rng.randfn(), _rng.randfn()) * 2.5
		var half := minf(0.08 * pow(1.0 - _rng.randf(), -1.0 / 2.2), 0.9)
		_drop(at, half, walk)
		if half > 0.4:  # what has split off it, or was left with it
			for k in _rng.randi_range(3, 8):
				_drop(at + Vector2.from_angle(_rng.randf() * TAU) * half * _rng.randf_range(0.9, 2.2), half * _rng.randf_range(0.08, 0.3), walk)


## Puts a stone down, this long to each side, unless something is there.
func _drop(at: Vector2, half: float, walk: PackedVector2Array) -> void:
	if at.length() < 6.0 or at.length() > 100.0 or _is_bare(at):
		return
	if half > 0.24 and Geometry2D.is_point_in_polygon(at, walk):
		half = _rng.randf_range(0.10, 0.24)
	if half > 0.3 and (_is_bare(at + Vector2(half, 0)) or _is_bare(at - Vector2(half, 0)) or _is_bare(at + Vector2(0, half)) or _is_bare(at - Vector2(0, half))):
		return
	_stones.append({"at": at, "half": half})


## The stones on the heath, and those in the river, which stand up out of the water.
func _grow_stones() -> void:
	var rock := _plant_material(Rocks.LOOK, "", Rocks.AT_VERTEX, Rocks.KNOWS)
	# The bumps on them need light for each pixel.
	rock.shader.code = rock.shader.code.replace("vertex_lighting, ", "").replace("cull_disabled", "cull_back")
	rock.set_shader_parameter("grain", grain)
	rock.set_shader_parameter("in_shade", 0.2)  # they stand in their own shadow
	rock.set_shader_parameter("gain", 4.0)
	_shaded.append(rock)
	var spots := {}
	for shape: Array in Rocks.SMALL + Rocks.MIDDLE + Rocks.LARGE + Rocks.RIVER:
		spots[shape] = []
	var put := func(shapes: Array, at: Vector3, half: float, line: float, is_wet: float) -> void:
		var turn := Basis(Vector3.RIGHT.rotated(Vector3.UP, _rng.randf() * TAU), _rng.randf_range(0.0, 0.2)) * Basis(Vector3.UP, _rng.randf() * TAU)
		spots[shapes[_rng.randi() % shapes.size()]].append([Transform3D(turn.scaled(Vector3.ONE * half), at), Color("dcdcd8").lerp(Color.WHITE, _rng.randf()), STILL, 0, line, is_wet])
	for s in _stones:
		var half: float = s.half
		var up := half * 0.6 * (1.0 - 2.0 * (_rng.randf_range(0.22, 0.42) + (0.1 if half > 0.4 else 0.0)))  # the rest is in the ground
		put.call(Rocks.SMALL if half < 0.14 else Rocks.MIDDLE if half < 0.4 else Rocks.LARGE, _foot(s.at, up), half, -up, 0.0)

	var path := Grounds.course()
	var levels := Grounds._levels(_st.land_at)
	var gone := Grounds.lengths(path)
	for i in COBBLES + BOULDERS:
		var is_big := i >= COBBLES
		var k := _rng.randi_range(18, path.size() - 2)
		var part := _rng.randf()
		# The big ones are mostly where the river is quick.
		if is_big and _rng.randf() > 0.12 + Grounds.riffle(lerpf(gone[k], gone[k + 1], part)):
			continue
		var side := path[k + 1] - path[k]
		var off := _rng.randf_range(-2.6, 2.6) if is_big else _rng.randf_range(2.3, 3.5) * (1.0 if _rng.randf() < 0.5 else -1.0)
		var at := path[k] + side * part + Vector2(side.y, -side.x).normalized() * off
		var half := _rng.randf_range(0.20, 0.50) if is_big else _rng.randf_range(0.05, 0.17)
		var level := lerpf(levels[k], levels[k + 1], part)
		var line := maxf(_st.height_at(at), level)
		var high := half * Rocks.height(Rocks.COBBLE)
		var y := line + high * (_rng.randf_range(0.2, 0.9) - 1.0)
		put.call(Rocks.RIVER if is_big else Rocks.SMALL.slice(0, 1), Vector3(at.x, y, at.y), half, level - y, 1.0)
	for shape: Array in spots:
		_scatter(Rocks.stone(shape), spots[shape], rock)


## Where the view has been cleared: a few stumps together, here and there.
func _grow_stumps() -> void:
	var m := _plant_material(Rocks.STUMP_LOOK, "", Rocks.AT_VERTEX, Rocks.KNOWS)
	m.set_shader_parameter("grain", grain)
	m.set_shader_parameter("in_shade", 0.5)
	m.set_shader_parameter("gain", 5.0)
	_shaded.append(m)
	var spots := []
	for which in Rocks.STUMPS:
		spots.append([])
	for i in 70:
		var middle := _somewhere(12.0, 80.0)
		for k in _rng.randi_range(2, 5):
			var at := middle + Vector2(_rng.randfn(), _rng.randfn()) * 1.6
			if at.length() < 10.0 or _is_bare(at) or _st._from_clearing(Station._unbend(at)) > 3.0 \
					or _stones.any(func(s: Dictionary) -> bool: return s.at.distance_to(at) < s.half + 0.3):
				continue
			var size := _rng.randf_range(0.8, 1.5)
			spots[_rng.randi() % Rocks.STUMPS].append([Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * size), _foot(at)),
				Color("d8d4cc").lerp(Color.WHITE, _rng.randf()), STILL, 0])
	for which in Rocks.STUMPS:
		_scatter(Rocks.stump(which), spots[which], m)


## Grass, heather, crowberry and juniper. There is more of it where you walk, and what is far away is
## bigger and simpler.
func _grow_heath() -> void:
	var low := _plant_material(Trees.NEEDLE_LOOK)
	low.set_shader_parameter("in_shade", 0.85)
	low.set_shader_parameter("gain", 2.7)
	_shaded.append(low)
	_st.draw_into(low, "tex", Heath.SHEET, Heath.draw)
	_mark_close()
	var spots := {true: {true: [], false: []}, false: {true: [], false: []}}  # by whether it is close, and whether it is heather
	for i in TUFTS + MORE_TUFTS:
		var way := _rng.randf_range(-FRONT, TAU - FRONT)
		var far := lerpf(6.0, TUFTS_FAR, pow(_rng.randf(), 0.8))
		var at := _somewhere(5.0, 24.0) if i < MORE_TUFTS else Vector2(sin(way), -cos(way)) * far
		var is_wood := _wooded.get_pixelv(_pixel(at, _wooded.get_width())).r > 0.5
		if _is_bare(at) or is_wood and _rng.randf() < 0.45 or Grounds.above_water(at, _st.height_at(at)) < 0.22:
			continue
		var is_close := _is_close(at)
		_tuft(spots, at, _heather.get_noise_2dv(at) + _rng.randf_range(-0.1, 0.1) > 0.08, is_wood, 1.0 if is_close else 0.8 + at.length() / 55.0)
	# It is thickest around the trees, where nothing treads on it, and hides where they come out of the ground.
	for tree in _trees:
		if tree.at.length() < TUFTS_FAR:
			for i in 4:
				var at: Vector2 = tree.at + Vector2.from_angle((i + _rng.randf()) * TAU / 4.0) * tree.tall * _rng.randf_range(0.02, 0.06)
				if not _is_bare(at):
					_tuft(spots, at, _rng.randf() < 0.4, true, 1.15 if _is_close(at) else 0.9 + at.length() / 55.0)
	_grow_verge(spots)
	var knees := {true: [Vector2(0.22, 0.50), Vector2(0.55, 0.72), 0.45], false: [Vector2(0.14, 0.65), Vector2(0.50, 0.88), 0.42]}
	for is_close: bool in spots:
		for is_heather: bool in spots[is_close]:
			var all: Array = spots[is_close][is_heather]
			for i in range(all.size() - 1, 0, -1):  # so that thin_out() takes some of it away everywhere
				var k := _rng.randi_range(0, i)
				var other: Array = all[i]
				all[i] = all[k]
				all[k] = other
			var row := 1 if is_heather else 0
			_tufts.append_array(_scatter(Heath.tuft(row, knees[is_heather][0], knees[is_heather][1], knees[is_heather][2]) if is_close else Heath.far_tuft(row), all, low, REAR_SEEN))

	var junipers := []
	for i in 620:
		var at := _somewhere(12.0, 96.0)
		if _is_bare(at) or _heather.get_noise_2dv(at) < -0.05 or Grounds.above_water(at, _st.height_at(at)) < 0.4:
			continue
		var size := lerpf(0.25, 0.75, pow(_rng.randf(), 2.0))
		var wide := size * _rng.randf_range(1.7, 2.8)
		junipers.append([Transform3D(Basis(Vector3.UP, _rng.randf() * TAU) * Basis.from_scale(Vector3(wide, size, wide)), _foot(at, -0.03)),
			Color("4a5540").lerp(Color("74805e"), _rng.randf()), JUNIPER, 0])
	_scatter(Heath.juniper(), junipers, low)


func _tuft(spots: Dictionary, at: Vector2, is_heather: bool, is_wood: bool, bigger: float) -> void:
	var is_close := _is_close(at)
	var cell := _rng.randi() % Heath.FINE
	var size := _rng.randf_range(0.11, 0.25)
	var wide := _rng.randf_range(0.40, 0.68)
	var tone := Color("8c8562").lerp(Color("b8a67c"), _rng.randf())
	if is_heather:
		wide = _rng.randf_range(0.45, 0.75)
		if _rng.randf() < 0.55:
			cell = Heath.HEATHER + _rng.randi() % Heath.CROWBERRY
			size = _rng.randf_range(0.07, 0.14)
			tone = Color("4a5442").lerp(Color("6a7258"), _rng.randf())
		else:
			cell = _rng.randi() % Heath.HEATHER
			size = _rng.randf_range(0.13, 0.26)
			tone = Color("5a4a42").lerp(Color("7c675a"), _rng.randf())
	elif _bog.get_noise_2dv(at) > 0.2 or _rng.randf() < 0.1:
		cell = Heath.FINE + _rng.randi() % Heath.MOOR
		size *= 1.2
		tone = Color("a07a50").lerp(Color("c6a878"), _rng.randf())
	if is_wood:  # blueberry, and grass that gets little light
		tone = tone.lerp(Color("5c5044"), 0.6)
	size *= bigger
	wide *= bigger if is_close else bigger * 1.3
	# The wind has combed it.
	var lay := Basis(Vector3(DOWNWIND.y, 0, -DOWNWIND.x), _rng.randf_range(0.05, 0.12) if is_heather else _rng.randf_range(0.10, 0.35))
	spots[is_close][is_heather].append([Transform3D(lay * Basis(Vector3.UP, _rng.randf() * TAU) * Basis.from_scale(Vector3(wide, size, wide)), _foot(at, -0.01)),
		tone, HEATHER if is_heather else GRASS, float(cell) / Heath.CELLS])


## Grass along both sides of the roads, and shorter between the wheels. Here and there a dead
## willowherb stands in it.
func _grow_verge(spots: Dictionary) -> void:
	var roads := _roads()
	for road in roads:
		var other := roads[1] if road == roads[0] else roads[0]
		for i in road.size() - 1:
			var long := road[i].distance_to(road[i + 1])
			var side := (road[i + 1] - road[i]).normalized().orthogonal()
			for n in roundi(long * 20.0):
				var is_middle := n % 4 == 0
				var off := _rng.randfn(0.0, 0.09) if is_middle else (ROAD + _rng.randf_range(-0.03, 0.5)) * (1.0 if n % 2 else -1.0)
				var at := road[i].lerp(road[i + 1], _rng.randf()) + side * off
				if _is_on_lot(at) or at.y > -2.0 or Grounds.above_water(at, _st.height_at(at)) < 0.25:
					continue
				if Array(other).any(func(p: Vector2) -> bool: return p.distance_squared_to(at) < ROAD * ROAD):
					continue  # where one leaves the other
				var size := _rng.randf_range(0.025, 0.06) if is_middle else _rng.randf_range(0.09, 0.20)
				var wide := _rng.randf_range(0.20, 0.34) if is_middle else _rng.randf_range(0.28, 0.50)
				var cell := _rng.randi() % Heath.FINE
				var tone := Color("8c8562").lerp(Color("b0a078"), _rng.randf())
				if not is_middle and absf(off) > ROAD + 0.3 and _rng.randf() < 0.035:
					cell = Heath.WILLOWHERB
					size = _rng.randf_range(0.6, 0.85)
					wide = 0.4
					tone = Color("a89078")
				spots[true][false].append([Transform3D(Basis(Vector3.UP, _rng.randf() * TAU) * Basis.from_scale(Vector3(wide, size, wide)), _foot(at, -0.01)), tone, GRASS, float(cell) / Heath.CELLS])


func _is_on_lot(at: Vector2) -> bool:
	return _lots().any(func(lot: Array) -> bool: return ((at - lot[0]) / (lot[1] + Vector2.ONE * 0.1)).length_squared() < 1.0)


## Where you can come close to the grass.
func _mark_close() -> void:
	_close = Image.create_empty(240, 240, false, Image.FORMAT_L8)
	for road in _roads():
		for at in road:
			_close.fill_rect(Rect2i(_pixel(at, 240) - Vector2i.ONE * 6, Vector2i.ONE * 13), Color.WHITE)


func _is_close(at: Vector2) -> bool:
	return at.length() < 20.0 or _close.get_pixelv(_pixel(at, 240)).r > 0.5
