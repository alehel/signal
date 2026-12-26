class_name Ruin
extends Node3D
## What the end of the world does to the land: it breaks into plates that heave and tilt, with fire in the
## cracks between them. Fire erupts all over, trees burn and fall, the telescopes topple, and clods of earth
## are torn loose and pulled up to the hole in the sky. At last the ground opens under the house (see wreck.gd).
##
## It runs a little ahead of the dark; nightfall.gd says how far that has come. The ground, and all that
## stands on it, gets new shaders for this, made from its own. That happens when you get up from the
## monitor for the last time, so that the rest of the game doesn't pay for it.

const PLATE := 12.0       ## Metres from the middle of one plate of ground to the next, more or less.
const LIFT := 4.0         ## How far apart the plates come, in metres,
const TILT := 0.42        ## and how steep they get.
const SPREAD := 16.0      ## The ground is torn bit by bit over this many degrees.
const FIRES := 58         ## Eruptions on the plain,
const FAR_FIRES := 34     ## and in the mountains beyond it.
const SPARKS := 16        ## Glowing stones that each of those on the plain throws up.
const CLODS := 640
const TALL := [8.0, 21.0]      ## Metres that the flames reach once they have settled down.
const FAR_TALL := [14.0, 34.0]
const JET := 2.9              ## At first they shoot up into the sky, this many times as high.
const FAR_AWAY := 228.0   ## Just in front of the picture in skyline.gd.
const APART := 9.0        ## No two eruptions are closer than this.
const CLEAR := 19.0       ## Nor closer to the middle of the house.
const FALL_SEC := 3.4     ## How long a telescope takes to fall over,
const FALL_EVERY := 0.75   ## and how long after one the next begins.
const FALL_ORDER := [1, 2, 0]  ## The big one is the last.
## The two eruptions close by that knock you over: x and z, and how high they reach.
const BLASTS := [[Vector2(17.0, -10.0), 25.0], [Vector2(0.5, 19.5), 28.0]]
const PIT := 30.0         ## How far down the ground goes under the house at the end,
const PIT_SEC := 1.9      ## in how long,
const TIP := 1.15         ## The car beside it tips this far over on its way down, in radians, at most.
const PIT_FIRES := 9      ## and how many fires there are in it.
const EYES := Vector3(3.0, 5.2, 2.0)  ## On the roof, about. How far the dark has to come is seen from there.
const HOUSE := Rect2(-3.0, -2.0, 16.0, 14.0)  ## The ground holds here, since the house does.
const SHEET := 1024
const MOST := 12.0        ## The heights on that map go from minus half of this to half of it.

const FIRE := Color(1.0, 0.42, 0.13)

## For every shader below that has to know how torn the land is somewhere.
const TORN := "
uniform sampler2D plates : filter_linear, repeat_disable;
uniform vec3 nest;
uniform float front = -1000.0;  // in degrees from there
uniform float heat = 0.0;       // whether anything burns
uniform float gulp = 0.0;       // how far the pit under the house has opened, 0 to 1
float past(vec3 w) {
	return front - degrees(acos(clamp(dot(normalize(w - EYES), nest), -1.0, 1.0)));
}
float torn(vec3 w) {
	vec2 gap = max(vec2(0.0), abs(w.xz - HOUSE.xy) - HOUSE.zw);
	return smoothstep(0.0, SPREAD, past(w)) * smoothstep(4.0, 13.0, length(gap));
}
float heave(vec2 p) {
	return (textureLod(plates, p / REACH + 0.5, 0.0).r - 0.5) * MOST;
}
float sink(vec2 p) {
	vec2 gap = max(vec2(0.0), abs(p - HOUSE.xy) - HOUSE.zw);
	return gulp <= 0.0 ? 0.0 : -PIT * gulp * smoothstep(9.0, 1.0, length(gap) + 1.4 * sin(p.x * 0.7) * sin(p.y * 0.9));
}
"

## The plates, seen from above. Red is how high they come, and green how far it is to the nearest crack.
const PLATES := "shader_type canvas_item;
render_mode blend_disabled;
vec2 dice(vec2 p) {
	return fract(sin(vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3)))) * 43758.5453);
}
void fragment() {
	vec2 p = (UV - 0.5) * REACH / PLATE;
	p += 0.10 * sin(p.yx * 5.0 + 1.0) + 0.05 * sin(p.yx * 13.0);  // no straight edges
	vec2 home = floor(p);
	vec2 own = vec2(0.0);
	vec2 mid = vec2(0.0);
	float best = 100.0;
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 cell = home + vec2(float(x), float(y));
			vec2 at = cell + 0.1 + 0.8 * dice(cell);
			float d = dot(at - p, at - p);
			if (d < best) {
				best = d;
				own = cell;
				mid = at;
			}
		}
	}
	float edge = 10.0;
	for (int y = -2; y <= 2; y++) {
		for (int x = -2; x <= 2; x++) {
			vec2 cell = own + vec2(float(x), float(y));
			vec2 at = cell + 0.1 + 0.8 * dice(cell);
			if (dot(at - mid, at - mid) > 0.0001) {
				edge = min(edge, dot(0.5 * (mid + at) - p, normalize(at - mid)));
			}
		}
	}
	vec2 who = dice(own + 40.0);
	vec2 lean = (dice(own + 80.0) - 0.5) * 2.0 * TILT;
	float high = (who.x - 0.5) * LIFT + dot(lean, p - mid) * PLATE;
	COLOR = vec4(0.5 + high / MOST, edge * PLATE / 4.0, 0.0, 1.0);
}"

## Added to the ground in wilds.gd, at the end of its vertex() and of its fragment().
const GROUND_VERTEX := "
	float is_torn = torn(VERTEX);
	if (is_torn > 0.0) {
		vec2 g = vec2(heave(VERTEX.xz + vec2(0.7, 0.0)) - heave(VERTEX.xz - vec2(0.7, 0.0)), heave(VERTEX.xz + vec2(0.0, 0.7)) - heave(VERTEX.xz - vec2(0.0, 0.7))) / 1.4;
		up = normalize(up - vec3(g.x, 0.0, g.y) * is_torn);
		VERTEX.y += heave(VERTEX.xz) * is_torn;
	}
	VERTEX.y += sink(at.xz);
	moved = VERTEX;
"
const GROUND_FRAGMENT := "
	float gone = past(at);
	if (gone > 0.0) {
		float open = torn(at);
		float away = texture(plates, at.xz / REACH + 0.5).g * 4.0 + (fine.r - 0.5) * 0.7 + (wide.g - 0.5) * 0.6;
		float broad = 0.10 + 0.62 * open;
		float blur = 0.12 + 0.015 * length(VERTEX);
		float glow = 0.75 + 0.25 * sin(TIME * 1.3 + wide.r * 30.0);
		float crack = smoothstep(broad + blur, broad - blur, away) * open;
		// Where one plate has come up past the next you see into the ground: earth and rock, that glow further down.
		float up_by = moved.y - at.y;
		float deep = smoothstep(1.6, -2.6, up_by + (fine.g - 0.5) * 1.6);
		vec3 side = normalize(cross(dFdx(moved), dFdy(moved)));
		float steep = smoothstep(0.45, 0.80, 1.0 - abs(side.y)) * open;
		float layers = texture(grain, vec2((moved.x + moved.z) * 0.05, moved.y * 0.33)).r * 0.6 + texture(grain, vec2((moved.x - moved.z) * 0.13, moved.y * 0.16)).g * 0.6;
		ALBEDO = mix(ALBEDO * mix(1.0, 0.32, open), vec3(0.055, 0.040, 0.030) * (0.3 + 1.7 * layers), steep);
		vec3 molten = mix(vec3(0.70, 0.055, 0.008), vec3(1.7, 0.60, 0.11), smoothstep(0.35, 0.75, grit.r * 0.5 + fine.b * 0.6) * glow);
		molten *= mix(crack * mix(0.65, 1.0, deep), deep * deep * smoothstep(0.75, 0.35, layers), steep);
		EMISSION = (molten + vec3(0.22, 0.032, 0.005) * exp(-max(away - broad, 0.0) / 0.9) * open * glow * mix(0.3, 1.0, deep)) * heat;
		float down = at.y - moved.y;
		if (gulp > 0.0 && down > 4.0) {
			// The pit: rock, and all that burns below.
			ALBEDO = vec3(0.045, 0.034, 0.028) * (0.3 + 1.7 * layers);
			EMISSION = mix(vec3(0.16, 0.018, 0.002), vec3(1.5, 0.42, 0.06), smoothstep(0.35, 0.8, layers)) * smoothstep(5.0, PIT, down) * heat;
		}
	}
"

## The same for the plants. Some of the trees burn, and some of them fall. The grass goes with them.
const PLANT_VERTEX := "
	vec3 foot = MODEL_MATRIX[3].xyz;
	float is_torn = torn(foot);
	burning = vec3(0.0);
	VERTEX.y += sink(foot.xz) / length(MODEL_MATRIX[1].xyz);
	if (is_torn > 0.0) {
		float who = fract(sin(dot(foot.xz, vec2(12.99, 78.23))) * 43758.55);
		float high = length(MODEL_MATRIX[1].xyz);
		float lean = smoothstep(0.15, 1.0, is_torn) * (who < 0.5 ? 1.45 : 0.35) * (who * 40.0 - floor(who * 40.0) < 0.5 ? -1.0 : 1.0);
		VERTEX -= blown * smoothstep(0.15, 1.0, is_torn);  // what has fallen lies still
		VERTEX.xy = vec2(VERTEX.x * cos(lean) + VERTEX.y * sin(lean), VERTEX.y * cos(lean) - VERTEX.x * sin(lean));
		VERTEX.y += heave(foot.xz) * is_torn / high;
		float lit = smoothstep(0.1, 0.5, is_torn) * smoothstep(75.0, 25.0, past(foot)) * step(0.35, fract(who * 7.0));
		burning = vec3(lit, who, is_torn);
	}
"
const PLANT_FRAGMENT := "
	if (burning.z > 0.0) {
		float lick = 0.65 + 0.35 * sin(TIME * 2.6 + burning.y * 60.0 + UV.y * 5.0);
		ALBEDO *= mix(1.0, 0.35, burning.z);
		EMISSION = vec3(0.95, 0.22, 0.03) * burning.x * lick * heat;
	}
"

## For fences, stones, the van and so on: as they are, but they go up and down with the ground.
const THING := "shader_type spatial;
render_mode cull_back, diffuse_lambert;
uniform float rough = 0.9;
//TORN
void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float is_torn = torn(w);
	if (is_torn > 0.0 || gulp > 0.0) {
		VERTEX += inverse(mat3(MODEL_MATRIX)) * vec3(0.0, heave(w.xz) * is_torn + sink(w.xz), 0.0);
	}
}
void fragment() {
	ALBEDO = COLOR.rgb;  // as they are: that is how they were drawn before
	ROUGHNESS = rough;
}"

## The eruptions: smoke, a glow and flames, on flat pictures that turn to you. The fire shoots up into the
## sky, JET times as high as it is later, hangs there, and settles down. INSTANCE_CUSTOM is when it
## began, a number that differs from one to the next, which of the three it is, and how high it reaches.
const FLAMES := "shader_type spatial;
render_mode unshaded, blend_premul_alpha, cull_disabled, depth_draw_never, fog_disabled, shadows_disabled;
uniform sampler2D grain : filter_linear_mipmap, repeat_enable;
uniform float now = 0.0;
uniform float heat = 0.0;
varying flat vec4 what;
varying flat float age;
varying flat float jet;  // how much it still shoots up, 1 to 0
void vertex() {
	what = INSTANCE_CUSTOM;
	age = now - what.x;
	jet = 1.0 - smoothstep(0.8, 3.8, age);
	if (what.x <= 0.0 || age <= 0.0 || heat <= 0.0) {
		VERTEX = vec3(0.0);
	} else {
		float burst = JET * (1.0 - exp(-age * 3.2)) * jet;
		float tall = what.w * (burst + 0.75 * smoothstep(0.0, 2.0, age) + 0.08 * sin(age * 1.7 + what.y * 50.0)) * mix(0.3, 1.0, heat);
		vec2 size = vec2(0.42 * what.w + 0.18 * min(tall, 1.8 * what.w), tall);
		if (what.z == 1.0) {
			size = vec2(2.6, 1.9) * min(tall, 1.9 * what.w);
		} else if (what.z == 2.0) {
			size = what.w * vec2(1.7, 3.4) * smoothstep(0.0, 7.0, age);
		}
		vec2 ahead = normalize(CAMERA_POSITION_WORLD.xz - MODEL_MATRIX[3].xz);
		float low = what.z == 1.0 ? VERTEX.y - 0.42 : VERTEX.y;
		VERTEX = vec3(VERTEX.x * size.x * ahead.y, low * size.y, -VERTEX.x * size.x * ahead.x);
	}
}
void fragment() {
	vec2 at = vec2(UV.x * 2.0 - 1.0, 1.0 - UV.y);
	if (what.z == 1.0) {
		// A glow around it.
		float far = length(vec2(at.x, at.y * 2.0 - 1.0));
		float k = max(0.0, 1.0 - far);
		ALBEDO = vec3(0.50, 0.105, 0.018) * k * k * heat * smoothstep(0.0, 0.6, age);
		ALPHA = 0.0;
	} else if (what.z == 2.0) {
		// Smoke, lit from below.
		vec2 q = vec2(at.x * 0.10 + what.y * 7.0, at.y * 0.20 - age * 0.022);
		float n = texture(grain, q).b * 0.62 + texture(grain, q * 2.3 + 0.4).b * 0.38;
		float wide = 0.30 + 0.60 * at.y;
		float thick = smoothstep(0.0, 0.5, 1.0 - abs(at.x + (n - 0.5) * 0.7) / wide) * smoothstep(0.36, 0.66, n) * smoothstep(1.0, 0.45, at.y) * smoothstep(0.0, 0.1, at.y);
		thick *= 0.72 * heat;
		ALBEDO = mix(vec3(0.20, 0.040, 0.010), vec3(0.008, 0.005, 0.005), smoothstep(0.05, 0.6, at.y + (0.5 - n) * 0.4)) * thick;
		ALPHA = thick;
	} else {
		vec2 q = vec2(at.x * 0.11 + what.y * 7.0, at.y * (0.24 + 0.20 * jet) - age * 0.30 - 0.7 * (1.0 - exp(-age * 1.6)));
		float n = texture(grain, q).b * 0.60 + texture(grain, vec2(q.x * 2.4 + 0.3, q.y * 1.9 - age * 0.16)).r * 0.40;
		float bent = at.x + (texture(grain, vec2(what.y * 3.0, at.y * 0.16 - age * 0.13)).b - 0.5) * (1.5 - 0.9 * jet) * at.y;
		float wide = 0.62 * (1.0 - at.y * 0.45) * smoothstep(-0.10, 0.12, at.y);
		float f = (1.0 - abs(bent) / wide) * 0.75 + (n - 0.5) * 2.1 - at.y * at.y * 0.75 + 0.12 + 0.35 * jet;
		float a = smoothstep(0.0, 0.35, f) * smoothstep(1.0, 0.8, at.y) * smoothstep(1.0, 0.8, abs(at.x));
		vec3 c = mix(vec3(0.55, 0.035, 0.004), vec3(1.0, 0.26, 0.025), smoothstep(0.05, 0.45, f));
		c = mix(c, vec3(1.0, 0.72, 0.26), smoothstep(0.45, 1.05, f));
		ALBEDO = c * a * heat;
		ALPHA = a * 0.55 * heat;
	}
}"

## What flies. INSTANCE_CUSTOM as above: 0 is a glowing stone, that comes down again and is thrown up once
## more. 1 is a clod of earth, that doesn't come down. The last number is its size.
const FLYING := "shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled;
uniform float now = 0.0;
uniform float heat = 0.0;
uniform float light = 1.0;
uniform vec3 nest;
varying vec3 color;
mat3 turned(vec3 axis, float a) {
	float s = sin(a);
	float c = cos(a);
	vec3 t = axis * (1.0 - c);
	return mat3(t.x * axis + vec3(c, s * axis.z, -s * axis.y), t.y * axis + vec3(-s * axis.z, c, s * axis.x), t.z * axis + vec3(s * axis.y, -s * axis.x, c));
}
void vertex() {
	float age = now - INSTANCE_CUSTOM.x;
	vec3 who = fract(INSTANCE_CUSTOM.y * vec3(17.13, 71.7, 253.1));
	vec3 off = vec3(0.0);
	float size = INSTANCE_CUSTOM.w;
	if (INSTANCE_CUSTOM.x <= 0.0 || age <= 0.0) {
		size = 0.0;
	}
	mat3 turn = turned(normalize(who - 0.5 + vec3(0.01, 0.0, 0.0)), age * (1.0 + 3.0 * who.y));
	vec3 n = turn * NORMAL;
	if (INSTANCE_CUSTOM.z == 0.0) {
		float last = 3.2 + 2.4 * who.x;
		float round_ = floor(age / last);
		float t = age - round_ * last;
		float strong = round_ < 1.0 ? 1.45 : 0.62;
		vec3 v = vec3(cos(who.y * 6.283) * (2.0 + 7.0 * who.z), 13.0 + 13.0 * who.x, sin(who.y * 6.283) * (2.0 + 7.0 * who.z)) * strong;
		off = v * t - vec3(0.0, 5.6 * t * t, 0.0);
		size *= step(-2.0, off.y) * smoothstep(last, last - 0.5, t) * heat;
		color = mix(vec3(1.0, 0.50, 0.12), vec3(0.55, 0.05, 0.01), smoothstep(0.3, 3.0, t));
	} else {
		float eager = 0.6 + 0.8 * who.x;
		float t = age * eager;
		off = vec3(0.0, 0.26 * t * t, 0.0) + nest * (0.022 * t * t * t);
		off += vec3(sin(age * 0.7 + who.y * 6.0), 0.0, cos(age * 0.6 + who.z * 6.0)) * 0.12 * t;
		size *= smoothstep(0.0, 0.8, age) * smoothstep(260.0, 150.0, length(off));
		vec3 earth = mix(vec3(0.060, 0.050, 0.045), vec3(0.115, 0.100, 0.080), who.z);
		color = earth * vec3(0.55, 0.75, 1.0) * (0.25 + 0.75 * max(0.0, n.y)) * (0.15 + 0.85 * light);
		color += vec3(0.80, 0.19, 0.03) * (0.12 + 0.88 * max(0.0, 0.25 - n.y)) * heat * (0.25 + 0.75 * exp(-off.y / 30.0)) * 0.8;
	}
	VERTEX = off + turn * VERTEX * size;
}
void fragment() {
	ALBEDO = color;
}"

## How much the ground shakes under you, from 0 to 1.
var shake := 0.0

var _st: Station
var _synth: Synth
var _nest: Vector3
var _dice := RandomNumberGenerator.new()
var _torn: Array[ShaderMaterial] = []  ## All that has TORN in it.
## What sits on something out there and can't be torn with it: the digits of the lock, the cards in the
## cabinet, small lamps. Each with how far the dark has to come to get to it.
var _loose: Array[Array] = []
var _flames: ShaderMaterial
var _flying: ShaderMaterial
var _fire: MultiMesh
var _stones: MultiMesh
var _now := 0.0           ## Seconds since it began.
## What is still to come, the nearest last: how far the dark has to be, in degrees; where; which copies in
## the lists above are its own; and how loud.
var _sites: Array[Dictionary] = []
var _clods: Array[Vector2] = []  ## The same for the clods: how far, and which copy.
var _towers: Array[Dictionary] = []  ## The telescopes, in the order that they fall: the tower, when it began to, and which way.
var _held := {}           ## Eruptions that wait for something else than the dark, by name.
var _wreck: Wreck
var _sunk := -1.0         ## Seconds since the house began to fall, or less than 0,
var _you := Vector2.ZERO  ## and where you were then.
var _car: Transform3D     ## Where the small car stood.
var _burning := 0.0       ## How many of the eruptions there have been, 0 to 1.
var _count := 0
var _next_boom := 0.0
var _next_roar := 0.0


func _init(station: Station, synth: Synth, nest: Vector3) -> void:
	_st = station
	_synth = synth
	_nest = nest
	_dice.seed = 1994


func _ready() -> void:
	var plates := _draw_plates()
	_tear(plates)
	_car = _st.grounds.small_car.transform
	_place_fires()
	_place_stones()
	for i: int in FALL_ORDER:
		_towers.append({"node": _st.dishes[i], "name": "dish%d" % i, "began": -1.0, "way": 1.0 if i == 1 else -1.0, "foot": _st.dishes[i].position})
	# With the rest of what is up there, so that it is hidden from the same places: it would wall up the window.
	_wreck = Wreck.new(_st)
	_st._rooms.roof.add_child(_wreck)


## Fewer stones, clods and trails of smoke, for slower computers.
func thin_out(on: bool) -> void:
	_stones.visible_instance_count = _stones.instance_count / 2 if on else -1


## How far the dark has to come to get to a place, in degrees.
func _angle(at: Vector3) -> float:
	return rad_to_deg((at - EYES).angle_to(_nest))


# --- getting ready ---

static func _filled(code: String) -> String:
	var middle := HOUSE.get_center()
	var half := HOUSE.size * 0.5
	return code.replace("//TORN", TORN).replace("EYES", "vec3(%.2f, %.2f, %.2f)" % [EYES.x, EYES.y, EYES.z]) \
		.replace("HOUSE.xy", "vec2(%.2f, %.2f)" % [middle.x, middle.y]).replace("HOUSE.zw", "vec2(%.2f, %.2f)" % [half.x, half.y]) \
		.replace("REACH", "%.1f" % (2.0 * Wilds.MAP)).replace("SPREAD", "%.1f" % SPREAD).replace("MOST", "%.1f" % MOST) \
		.replace("PLATE", "%.1f" % PLATE).replace("TILT", "%.2f" % TILT).replace("LIFT", "%.1f" % LIFT).replace("PIT", "%.1f" % PIT).replace("JET", "%.2f" % JET)


static func _material(code: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = _filled(code)
	return m


func _draw_plates() -> Texture2D:
	var view := SubViewport.new()
	view.size = Vector2i(SHEET, SHEET)
	view.disable_3d = true
	view.transparent_bg = true
	view.render_target_update_mode = SubViewport.UPDATE_ONCE
	var sheet := ColorRect.new()
	sheet.size = view.size
	sheet.material = _material(PLATES)
	view.add_child(sheet)
	add_child(view)
	return view.get_texture()


## Gives the ground and what stands on it shaders that can be torn.
func _tear(plates: Texture2D) -> void:
	var known := {}
	for part: GeometryInstance3D in _st.find_children("*", "GeometryInstance3D", true, false):
		if part.layers != Station.OUTSIDE or _st.dishes.any(func(d: Node3D) -> bool: return d.is_ancestor_of(part)):
			continue
		if _st.grounds.small_car.is_ancestor_of(part):  # the ground holds there until the pit opens; see _swallow()
			continue
		var old := part.material_override
		if known.has(old):
			part.material_override = known[old]
			continue
		var new: ShaderMaterial = null
		var plain := old as StandardMaterial3D
		if plain and not plain.albedo_texture and plain.albedo_color == Color.WHITE and not plain.transparency:
			new = _material(THING)
			new.set_shader_parameter("rough", plain.roughness)
		elif plain and not plain.albedo_texture and plain.transparency:  # the windows of the van
			new = _material(THING.replace("ALBEDO = COLOR.rgb;  // as they are: that is how they were drawn before", "ALBEDO = tint.rgb;\n	ALPHA = tint.a;").replace("//TORN", "uniform vec4 tint : source_color;\n//TORN"))
			new.set_shader_parameter("rough", plain.roughness)
			new.set_shader_parameter("tint", plain.albedo_color)
		elif old is ShaderMaterial:
			new = old
			new.shader = _torn_shader(old.shader.code)
		if new:
			new.set_shader_parameter("plates", plates)
			new.set_shader_parameter("nest", _nest)
			_torn.append(new)
			part.material_override = new
			known[old] = new
		else:
			_loose.append([_angle((part.global_transform * part.get_aabb()).get_center()), part])


static func _torn_shader(code: String) -> Shader:
	# The river and the fences: up and down, whichever way they are turned.
	var vertex := "	vec3 where = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX += inverse(mat3(MODEL_MATRIX)) * vec3(0.0, heave(where.xz) * torn(where) + sink(where.xz), 0.0);\n"
	var fragment := ""
	var more := ""
	if code.contains("sampler2D litter"):
		vertex = GROUND_VERTEX
		fragment = GROUND_FRAGMENT
		more = "varying vec3 moved;\n"
	elif code.contains("INSTANCE_CUSTOM"):
		vertex = PLANT_VERTEX
		fragment = PLANT_FRAGMENT
		more = "varying flat vec3 burning;\n"
	var begin := code.find("void vertex()")
	var split := code.find("\n}", begin) + 1
	var last := code.rfind("}")
	assert(begin > 0 and split < last)
	var shader := Shader.new()
	shader.code = code.left(begin) + _filled(TORN) + more + code.substr(begin, split - begin) + _filled(vertex) + code.substr(split, last - split) + _filled(fragment) + "}"
	return shader


func _show(mm: MultiMesh, m: Material) -> void:
	var all := MultiMeshInstance3D.new()
	all.multimesh = mm
	all.material_override = m
	all.layers = Station.OUTSIDE
	all.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	all.custom_aabb = AABB(Vector3.ONE * -400.0, Vector3.ONE * 800.0)  # the shader moves them
	add_child(all)


static func _copies(mesh: Mesh, count: int) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = mesh
	mm.instance_count = count
	return mm


## A place on the plain, `from` to `to` metres from the house.
func _somewhere(from: float, to: float) -> Vector3:
	var at := HOUSE.get_center() + Vector2.from_angle(_dice.randf() * TAU) * sqrt(_dice.randf_range(from * from, to * to))
	return Vector3(at.x, _st.height_at(at), at.y)


func _place_fires() -> void:
	for i in 2000:
		if _sites.size() == FIRES:
			break
		var at := _somewhere(CLEAR, 105.0)
		if _sites.all(func(s: Dictionary) -> bool: return s.at.distance_to(at) > APART):
			_sites.append({"at": at - Vector3(0, 0.8, 0), "from": _angle(at) + _dice.randf_range(0.0, 7.0), "tall": _dice.randf_range(TALL[0], TALL[1])})
	for i in FAR_FIRES:
		var way := Vector2.from_angle((i + _dice.randf()) * TAU / FAR_FIRES)
		var up := deg_to_rad(_dice.randf_range(-1.5, 0.6 * _st.skyline.top(Vector3(way.x, 0, way.y))))
		var at := EYES + Vector3(way.x, tan(up), way.y) * FAR_AWAY
		_sites.append({"at": at, "from": _angle(at) + _dice.randf_range(0.0, 8.0), "tall": _dice.randf_range(FAR_TALL[0], FAR_TALL[1])})
	for i in BLASTS.size():
		_hold("blast%d" % i, _st._on_ground(BLASTS[i][0], -0.8), BLASTS[i][1])
	for i in _st.dishes.size():
		_hold("dish%d" % i, _st.dishes[i].position, 24.0 if i == 0 else 16.0)
	for i in PIT_FIRES:
		var at := HOUSE.get_center() + Vector2.from_angle(i * TAU / PIT_FIRES) * _dice.randf_range(6.0, 12.0)
		_hold("pit%d" % i, Vector3(at.x, -PIT, at.y), _dice.randf_range(4.5, 7.0))  # low, or you wouldn't see that you fall
	# They are see-through, so those behind come first.
	_sites.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.at.distance_squared_to(EYES) > b.at.distance_squared_to(EYES))
	var flat := QuadMesh.new()
	flat.center_offset = Vector3(0, 0.5, 0)
	_fire = _copies(flat, _sites.size() * 3)
	for i in _sites.size():
		_sites[i].first = i * 3
		for k in 3:
			_fire.set_instance_transform(i * 3 + k, Transform3D(Basis(), _sites[i].at))
			_fire.set_instance_custom_data(i * 3 + k, Color(0, 0, 0, 0))
	_flames = _material(FLAMES)
	_flames.render_priority = 2
	_flames.set_shader_parameter("grain", _st.wilds.grain)
	_show(_fire, _flames)


func _hold(what: String, at: Vector3, tall: float) -> void:
	_sites.append({"name": what, "at": at, "from": INF, "tall": tall})


func _place_stones() -> void:
	# Clods and stones take turns, so that half of the list has some of both.
	var spots := []
	for site in _sites:
		site.stones = []
		if site.at.distance_to(EYES) < FAR_AWAY * 0.7:
			for k in SPARKS * 5 if site.get("name", "").begins_with("blast") else SPARKS:
				spots.append(site)
	for i in CLODS:
		var at := _somewhere(16.0, 100.0)
		spots.append({"at": at, "from": _angle(at) + _dice.randf_range(3.0, 24.0)})
	for i in range(spots.size() - 1, 0, -1):
		var k := _dice.randi() % (i + 1)
		var other: Dictionary = spots[i]
		spots[i] = spots[k]
		spots[k] = other
	_stones = _copies(_clod(), spots.size())
	for i in spots.size():
		_stones.set_instance_transform(i, Transform3D(Basis(), spots[i].at))
		_stones.set_instance_custom_data(i, Color(0, 0, 0, 0))
		if spots[i].has("stones"):
			spots[i].stones.append(i)
		else:
			_clods.append(Vector2(spots[i].from, i))
	_flying = _material(FLYING)
	_flying.set_shader_parameter("nest", _nest)
	_show(_stones, _flying)
	for site in _sites:
		if site.has("name"):
			_held[site.name] = site
	_sites = _sites.filter(func(s: Dictionary) -> bool: return not s.has("name"))
	_count = _sites.size()
	_sites.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.from > b.from)
	_clods.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x > b.x)


## A lump with flat sides, about a metre wide.
func _clod() -> ArrayMesh:
	var ball := SphereMesh.new()
	ball.radial_segments = 6
	ball.rings = 3
	var from := ball.get_mesh_arrays()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	for i: int in from[Mesh.ARRAY_INDEX]:
		var p: Vector3 = from[Mesh.ARRAY_VERTEX][i]
		st.add_vertex(p * (1.0 + 0.22 * sin(p.x * 9.0 + 1.0) * cos(p.z * 7.0 + p.y * 5.0)) * Vector3(1.15, 0.8, 0.95))
	st.generate_normals()
	return st.commit()


# --- the end ---

## The dark has come `front` degrees, `now` seconds after you came out.
func run(delta: float, now: float, front: float) -> void:
	_now = now
	while _sites and _sites[-1].from < front:
		_erupt(_sites.pop_back())
	while _clods and _clods[-1].x < front:
		_stones.set_instance_custom_data(int(_clods.pop_back().y), Color(maxf(now, 0.01), _dice.randf(), 1.0, _dice.randf_range(0.35, 1.3) if _dice.randf() < 0.85 else _dice.randf_range(1.8, 3.4)))
	for tower in _towers:
		_topple(tower)
	# It would be left in the air when what it sits on is torn away. By its layers: other code may show it again.
	for i in range(_loose.size() - 1, -1, -1):
		if _loose[i][0] < front:
			_loose[i][1].layers = 0
			_loose.remove_at(i)
	_burning = move_toward(_burning, 1.0 - float(_sites.size()) / _count, delta * 0.3)
	_st.blaze = minf(1.0, _burning * 2.2) * (0.90 + 0.10 * sin(now * 2.1) * sin(now * 1.3))
	for m in _torn:
		m.set_shader_parameter("front", front)
		m.set_shader_parameter("heat", 1.0)
	for m: ShaderMaterial in [_flames, _flying]:
		m.set_shader_parameter("now", now)
		m.set_shader_parameter("heat", 1.0)
	_flying.set_shader_parameter("light", _st.daylight)
	shake = maxf(shake * exp(-delta * 1.3), 0.24 * _burning)
	_next_boom -= delta
	_next_roar -= delta
	if _burning > 0.0 and _next_roar <= 0.0:
		_next_roar = 1.9
		_synth.roar(0.28 * sqrt(_burning))
	if _sunk >= 0.0:
		_break(delta)


func _erupt(site: Dictionary) -> void:
	var far: float = site.at.distance_to(EYES)
	var born := maxf(_now, 0.01)
	var who := _dice.randf()
	for k in 3:  # smoke, then the glow, then the flames
		_fire.set_instance_custom_data(site.first + k, Color(born, who, [2.0, 1.0, 0.0][k], site.tall))
	for i: int in site.stones:
		_stones.set_instance_custom_data(i, Color(born, _dice.randf(), 0.0, _dice.randf_range(0.08, 0.28)))
	var near := clampf(30.0 / far, 0.12, 1.0)
	shake = minf(1.0, shake + near * 0.9)
	if _next_boom <= 0.0:
		_next_boom = 0.3
		_synth.boom(lerpf(0.12, 0.62, near), _dice.randi() % 2 + (0 if near > 0.5 else 2))


## One of BLASTS goes off. Returns where.
func blast(which: int) -> Vector3:
	var site: Dictionary = _held["blast%d" % which]
	_erupt(site)
	if which == 0:
		_wreck.cut_power()
	shake = 1.0
	_synth.crash(1.0)
	return site.at


## The telescopes begin to fall.
func topple() -> void:
	for i in _towers.size():
		_towers[i].began = _now + i * FALL_EVERY


## The house begins to fall, with you at `you`: x and z. `is_out` is whether you are on top of it or outside.
func collapse(you: Vector2, is_out: bool) -> void:
	_sunk = 0.0
	if is_out:
		_wreck.empty()
	_you = you
	shake = 1.0
	_synth.crash(0.85)
	_synth.groan(0.55)


func _break(delta: float) -> void:
	var before := _sunk
	_sunk += delta
	_wreck.run(_sunk, _you)
	var gulp := smoothstep(0.0, 1.0, (_sunk - 0.3) / PIT_SEC)
	for m in _torn:
		m.set_shader_parameter("gulp", gulp)
	_swallow(gulp)
	shake = maxf(shake, lerpf(0.55, 1.0, minf(1.0, _sunk / Wreck.HOLD_SEC)))
	for i in PIT_FIRES:
		var at := 0.4 + i * 0.28
		if before < at and _sunk >= at:
			_erupt(_held["pit%d" % i])


## The small car goes down with the ground, but stiffly: it tips over the edge, the end nearest the house first.
func _swallow(gulp: float) -> void:
	var nose := _sink(_car * Vector3(0, 0, Hatchback.LONG * 0.3), gulp)
	var tail := _sink(_car * Vector3(0, 0, -Hatchback.LONG * 0.3), gulp)
	var tip := clampf(atan2(tail - nose, Hatchback.LONG * 0.6), -TIP, TIP)
	var down := maxf(_sink(_car.origin, gulp), (nose + tail) * 0.5)  # on its wheels, or on its belly over the edge
	_st.grounds.small_car.transform = Transform3D(_car.basis * Basis(Vector3.RIGHT, tip), _car.origin + Vector3(0, down, 0))


## How far the pit has taken the ground down somewhere: the same as sink() in TORN.
static func _sink(at: Vector3, gulp: float) -> float:
	var p := Vector2(at.x, at.z)
	var gap := p.distance_to(p.clamp(HOUSE.position, HOUSE.end)) + 1.4 * sin(p.x * 0.7) * sin(p.y * 0.9)
	return -PIT * gulp * (1.0 - smoothstep(1.0, 9.0, gap))


## A telescope goes over sideways, slowly at first, and sinks into the ground.
func _topple(tower: Dictionary) -> void:
	if tower.began < 0.0 or tower.began > _now:
		return
	if not tower.has("groaned"):
		tower.groaned = true
		_synth.groan(0.42)
	var t: float = (_now - tower.began) / FALL_SEC
	if t > 1.3:
		return
	if t >= 1.0 and not tower.has("landed"):
		tower.landed = true
		_erupt(_held[tower.name])
		shake = 1.0
		_synth.crash([0.5, 0.6, 0.9][_towers.find(tower)])
	var over := minf(1.0, t)
	over = over * over * over + (0.05 * sin((t - 1.0) / 0.3 * PI) * -1.0 if t > 1.0 else 0.0)
	var node: Node3D = tower.node
	node.rotation.z = tower.way * 1.28 * over
	node.rotation.x = 0.25 * over
	node.position = tower.foot - Vector3(0, 0.16 * node.scale.y * over, 0)
