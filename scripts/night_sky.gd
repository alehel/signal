class_name NightSky
extends Node3D
## The sky over the station, as it really was that evening from that far north and east. All of it: the window
## shows only a piece, but it goes all the way round and overhead.
##
## Nothing in it is placed by hand. The stars come from a catalogue (stars.gd); the sun, the moon
## and the planets are worked out from their orbits. Compared with NASA's Horizons for this
## evening, the moon is within a hundredth of a degree and the planets within a tenth. Change LATITUDE, LONGITUDE, FACING or
## WHEN, and everything follows, the moonlight and the dishes outside too.

const LATITUDE := 69.6    ## Degrees north. The valley is invented, but it lies in the far north of Norway.
const LONGITUDE := 19.2   ## Degrees east.
const FACING := 200.0     ## The direction you look in, straight out of the window. 180 is south.
const WHEN := {"year": 1994, "month": 10, "day": 14, "hour": 21, "minute": 7, "second": 0}  ## Universal time. The clock on the wall is an hour ahead.

const RADIUS := 400.0     ## Beyond the mountains, and nearer than the camera's limit.
const FAINTEST := 6.0     ## The faintest stars you can see with the moon up. Without it, some 6.5.
const EXTINCTION := 0.22  ## Magnitudes that the air takes from a star overhead. Low down it takes many times that.
const RAGGED := 7.0       ## How uneven the edge of the dark is, in degrees.
const MILKY_WAY := 0.35   ## How much of the Milky Way the moonlight leaves.

const EARTH_KM := 6378.14
const MOON_KM := 1737.4

## Orbits for 1800 to 2050, by E. M. Standish of JPL: half the long axis (in distances to the sun),
## eccentricity, tilt, mean longitude, longitudes of the perihelion and of the node; and then how
## much each changes in a century.
const ORBITS := {
	"Mercury": [0.38709927, 0.20563593, 7.00497902, 252.25032350, 77.45779628, 48.33076593, 0.00000037, 0.00001906, -0.00594749, 149472.67411175, 0.16047689, -0.12534081],
	"Venus": [0.72333566, 0.00677672, 3.39467605, 181.97909950, 131.60246718, 76.67984255, 0.00000390, -0.00004107, -0.00078890, 58517.81538729, 0.00268329, -0.27769418],
	"Earth": [1.00000261, 0.01671123, -0.00001531, 100.46457166, 102.93768193, 0.0, 0.00000562, -0.00004392, -0.01294668, 35999.37244981, 0.32327364, 0.0],
	"Mars": [1.52371034, 0.09339410, 1.84969142, -4.55343205, -23.94362959, 49.55953891, 0.00001847, 0.00007882, -0.00813131, 19140.30268499, 0.44441088, -0.29257343],
	"Jupiter": [5.20288700, 0.04838624, 1.30439695, 34.39644051, 14.72847983, 100.47390909, -0.00011607, -0.00013253, -0.00183714, 3034.74612775, 0.21252668, 0.20469106],
	"Saturn": [9.53667594, 0.05386179, 2.48599187, 49.95424423, 92.59887831, 113.66242448, -0.00125060, -0.00050991, 0.00193609, 1222.49362201, -0.41897216, -0.28867794],
}
## Colour (B-V), magnitude at a distance of 1 from both the sun and you, and how much it fades
## with the angle it is lit from, that angle squared, and cubed.
const PLANETS := {"Mercury": [0.9, -0.42, 0.038, -0.000273, 0.000002], "Venus": [0.8, -4.40, 0.0009, 0.000239, -0.00000065],
	"Mars": [1.4, -1.52, 0.016, 0.0, 0.0], "Jupiter": [0.8, -9.40, 0.005, 0.0, 0.0], "Saturn": [1.0, -9.2, 0.044, 0.0, 0.0]}

## The moon's motion, by J. Meeus: [size in millionths of a degree, and how many times the moon's
## elongation, the sun's anomaly, the moon's anomaly and its distance from the node go into it].
const MOON_LONGITUDE := [[6288774, 0, 0, 1, 0], [1274027, 2, 0, -1, 0], [658314, 2, 0, 0, 0], [213618, 0, 0, 2, 0], [-185116, 0, 1, 0, 0],
	[-114332, 0, 0, 0, 2], [58793, 2, 0, -2, 0], [57066, 2, -1, -1, 0], [53322, 2, 0, 1, 0], [45758, 2, -1, 0, 0], [-40923, 0, 1, -1, 0],
	[-34720, 1, 0, 0, 0], [-30383, 0, 1, 1, 0], [15327, 2, 0, 0, -2], [-12528, 0, 0, 1, 2], [10980, 0, 0, 1, -2], [10675, 4, 0, -1, 0],
	[10034, 0, 0, 3, 0], [8548, 4, 0, -2, 0], [-7888, 2, 1, -1, 0], [-6766, 2, 1, 0, 0], [-5163, 1, 0, -1, 0], [4987, 1, 1, 0, 0],
	[4036, 2, -1, 1, 0], [3994, 2, 0, 2, 0], [3861, 4, 0, 0, 0], [3665, 2, 0, -3, 0]]
const MOON_LATITUDE := [[5128122, 0, 0, 0, 1], [280602, 0, 0, 1, 1], [277693, 0, 0, 1, -1], [173237, 2, 0, 0, -1], [55413, 2, 0, -1, 1],
	[46271, 2, 0, -1, -1], [32573, 2, 0, 0, 1], [17198, 0, 0, 2, 1], [9266, 2, 0, 1, -1], [8822, 0, 0, 2, -1], [8216, 2, -1, 0, -1],
	[4324, 2, 0, -2, -1], [4200, 2, 0, 1, 1]]
const MOON_DISTANCE := [[-20905.355, 0, 0, 1, 0], [-3699.111, 2, 0, -1, 0], [-2955.968, 2, 0, 0, 0], [-569.925, 0, 0, 2, 0], [48.888, 0, 1, 0, 0],
	[246.158, 2, 0, -2, 0], [-152.138, 2, -1, -1, 0], [-170.733, 2, 0, 1, 0], [-204.586, 2, -1, 0, 0], [-129.620, 0, 1, -1, 0],
	[108.743, 1, 0, 0, 0], [104.755, 0, 1, 1, 0]]

## The seas of the moon, as the longitude and latitude of points along their shores.
const SEAS := [
	# In the west, one sweep: Imbrium, the Ocean of Storms, Humorum and Nubium.
	[-33, 45, -22, 49, -10, 49, 1, 45, 5, 38, 3, 30, -2, 23, -9, 17, -10, 12, -5, 9, -4, 3, -12, 0, -14, -5, -9, -10, -6, -16, -8, -23, -14, -29,
		-24, -29, -29, -22, -33, -20, -34, -28, -40, -31, -46, -26, -45, -19, -41, -14, -50, -11, -58, -8, -62, 0, -67, 10, -69, 22, -69, 34, -65, 43,
		-57, 51, -48, 51, -43, 45, -38, 41, -35, 41],
	# In the east: Serenity, Tranquility, Fertility and Nectar.
	[7, 34, 13, 38, 21, 38, 28, 35, 31, 27, 29, 20, 36, 19, 43, 15, 45, 9, 43, 4, 50, 5, 56, 1, 59, -5, 58, -13, 54, -20, 49, -16, 45, -8, 40, -4, 37, -8,
		40, -14, 38, -20, 32, -20, 28, -15, 30, -9, 33, -5, 27, -2, 20, 1, 17, 6, 18, 12, 17, 17, 10, 18, 6, 22, 5, 28],
	[50, 17, 53, 22, 59, 24, 66, 22, 69, 17, 66, 12, 59, 10, 53, 12],  # Crises
	[-45, 58, -22, 61, 5, 61, 28, 59, 38, 54, 28, 53, 5, 56, -20, 55, -42, 53],  # Cold
	[-1, 14, 3, 17, 8, 14, 7, 10, 2, 9],  # Vapours
]

## The background: darker overhead, with a glow along the horizon and around the moon, and the
## Milky Way. Its shape follows what is known of it: brightest towards the centre in Sagittarius,
## with clouds of stars in Scutum and Cygnus, and split by the dark Great Rift between them.
const DOME := "shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
uniform vec3 moon;
uniform float moonlight;
uniform float milky;
uniform mat3 to_galaxy;
uniform vec3 nest;            // where the dark comes from,
uniform float eaten = -1.0;   // and how far it reaches from there, in degrees; see eat()
varying vec3 way;
void vertex() {
	way = VERTEX;
}
float hash(vec3 p) {
	p = fract(p * 0.3183099 + 0.1);
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}
float noise(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(hash(i), hash(i + vec3(1, 0, 0)), f.x), mix(hash(i + vec3(0, 1, 0)), hash(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(hash(i + vec3(0, 0, 1)), hash(i + vec3(1, 0, 1)), f.x), mix(hash(i + vec3(0, 1, 1)), hash(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}
float bump(float l, float b, float at_l, float at_b, float wide, float high) {
	float x = abs(mod(l - at_l + 180.0, 360.0) - 180.0) / wide;
	float y = (b - at_b) / high;
	return exp(-x * x - y * y);
}
void fragment() {
	vec3 d = normalize(way);
	float up = degrees(asin(clamp(d.y, -1.0, 1.0)));
	vec3 c = vec3(0.0);
	// How far inside the dark this is, in degrees, before its edge is made ragged.
	float deep = eaten > 0.0 ? eaten - degrees(acos(clamp(dot(d, nest), -1.0, 1.0))) : -1000.0;
	if (deep < RAGGED + 1.0) {  // further in, none of the sky is left to draw
		// Colours as they are on the screen; see the last line.
		c = mix(vec3(0.176, 0.333, 0.388), vec3(0.137, 0.275, 0.353), smoothstep(-2.0, 2.5, up));
		c = mix(c, vec3(0.070, 0.165, 0.262), smoothstep(2.0, 8.0, up));
		c = mix(c, vec3(0.040, 0.095, 0.178), smoothstep(6.0, 18.0, up));
		c = mix(c, vec3(0.028, 0.060, 0.125), smoothstep(14.0, 50.0, up));
		vec3 g = to_galaxy * d;
		float b = degrees(asin(clamp(g.z, -1.0, 1.0)));
		float l = degrees(atan(g.y, g.x));
		float band = (0.42 + 0.30 * cos(radians(l))) * exp(-pow(abs(b) / 7.5, 1.4));
		band += 0.55 * bump(l, b, 2.0, -4.0, 14.0, 6.0) + 0.45 * bump(l, b, 27.0, -3.0, 6.0, 3.5) + 0.40 * bump(l, b, 74.0, 1.0, 14.0, 5.0)
			+ 0.12 * bump(l, b, 112.0, -1.0, 14.0, 5.0) + 0.35 * bump(l, b, 288.0, -1.0, 16.0, 4.0);
		float rift = max(bump(l, b, 28.0, 4.0, 26.0, 3.2), max(bump(l, b, 62.0, 2.2, 16.0, 2.2), 0.8 * bump(l, b, 82.0, 0.5, 6.0, 2.5)));
		if (band * milky > 0.0005) {  // the noise is slow, and most of the sky is away from the band
			float cloudy = noise(g * 9.0) * 0.5 + noise(g * 21.0) * 0.3 + noise(g * 47.0) * 0.2;
			band *= (0.45 + 1.1 * cloudy) * (1.0 - 0.75 * rift);
		}
		c += vec3(0.30, 0.33, 0.38) * band * milky * smoothstep(1.0, 22.0, up);
		float off = degrees(acos(clamp(dot(d, moon), -1.0, 1.0)));
		c += vec3(0.55, 0.74, 0.90) * moonlight * (0.30 * exp(-off / 0.9) + 0.13 * exp(-off / 4.0) + 0.07 * exp(-off / 16.0));
	}
	if (deep > -RAGGED - 3.0) {
		// A tide of dark with a ragged edge, full of red teeth: as in the signal's pictures (picture.gd).
		float inside = deep;
		if (deep < 30.0) {  // the noise is slow, and further in it makes no difference
			// Bent first, or the noise would show that it is made of squares.
			vec3 bent = d + 0.16 * vec3(noise(d * 5.0 + 3.0), noise(d.yzx * 5.0 + 11.0), noise(d.zxy * 5.0 + 19.0));
			inside += (noise(bent * 7.0 + TIME * 0.06) - 0.5) * RAGGED * 1.4 + (noise(bent * 23.0 - TIME * 0.10) - 0.5) * RAGGED * 0.6;
		}
		c = mix(c, vec3(0.010, 0.004, 0.006), smoothstep(-0.8, 1.0, inside));
		vec3 p = d * 85.0;
		float who = hash(floor(p) + 3.0);
		vec3 off_by = (fract(who * vec3(37.0, 91.0, 153.0)) - 0.5) * 0.5;
		float tooth = smoothstep(0.24, 0.08, length(fract(p) - 0.5 - off_by)) * step(0.72, who);
		float near = smoothstep(0.0, 0.8, inside) * (0.95 * exp(-max(inside, 0.0) / 3.5) + 0.05);
		c += vec3(1.0, 0.30, 0.25) * tooth * near * (0.65 + 0.35 * sin(TIME * 2.0 + who * 90.0));
		c += vec3(0.34, 0.07, 0.06) * exp(-inside * inside / 1.1) * 0.55;
	}
	c += (hash(vec3(FRAGCOORD.xy, 1.0)) - 0.5) / 200.0;  // or the gradient shows steps
	ALBEDO = OUTPUT_IS_SRGB ? c : pow(max(c, 0.0), vec3(2.2));
}"

## Leaves out the part of the moon that the sun doesn't reach, with a soft edge.
const PHASE := "shader_type canvas_item;
uniform vec3 sun;
void fragment() {
	vec2 at = (SCREEN_UV * 2.0 - 1.0) / 0.94 * vec2(1.0, -1.0);
	vec3 up = vec3(at, sqrt(max(0.0, 1.0 - dot(at, at))));
	COLOR.a *= mix(0.025, 1.0, smoothstep(-0.09, 0.09, dot(up, sun)));
}"

## Where the moon is, as a direction in the room: right, up and towards you.
var moon: Vector3
## How much of its face is lit, 0 to 1.
var moon_lit: float
## How wide it is, in degrees.
var moon_width: float
## The same for the sun, which is below the horizon, and for each of the planets.
var sun: Vector3
var planets := {}

var _dome: ShaderMaterial
var _moon_face: StandardMaterial3D
var _doomed: Array[Vector2] = []  ## The stars that the dark hasn't reached: how far it has to come, and which it is. The nearest is last.
var _shown: MultiMesh
var _ways := PackedVector3Array()  ## Where each star in it is.
var _stars: StandardMaterial3D
var _century: float
var _to_room: Basis   ## From the equator and equinox of the date to the room.
var _star_way: Basis  ## The same, from those of 2000, which star catalogues use.
var _moon_axes: Basis ## The moon's own axes: towards the earth, east and north.
var _sun_at_moon: Vector3


func _init() -> void:
	_set_time()
	_find_planets()
	_find_moon()


## Where a place in the sky is, seen from the station: right ascension in hours and declination
## in degrees, for 2000.0.
func place(ra: float, dec: float) -> Vector3:
	return _lifted(_star_way * _polar(ra * 15.0, dec))


## Its compass direction, in degrees from north through east.
static func compass(way: Vector3) -> float:
	return fposmod(FACING + rad_to_deg(atan2(way.x, -way.z)), 360.0)


static func height(way: Vector3) -> float:
	return rad_to_deg(asin(clampf(way.y, -1.0, 1.0)))


# --- where things are ---

static func _polar(lon: float, lat: float) -> Vector3:
	var a := deg_to_rad(lon)
	var b := deg_to_rad(lat)
	return Vector3(cos(b) * cos(a), cos(b) * sin(a), sin(b))


func _set_time() -> void:
	var days := Time.get_unix_time_from_datetime_dict(WHEN) / 86400.0 + 2440587.5 - 2451545.0
	_century = (days + 60.0 / 86400.0) / 36525.0  # the orbits go by a steadier clock, a minute ahead then
	var star_time := deg_to_rad(fposmod(280.46061837 + 360.98564736629 * days + LONGITUDE, 360.0))
	var lat := deg_to_rad(LATITUDE)
	var face := deg_to_rad(FACING)
	# Rows: what of a direction goes south (along the equator), west and to the pole.
	var south := Vector3(cos(star_time), sin(star_time), 0.0)
	var west := Vector3(sin(star_time), -cos(star_time), 0.0)
	var pole := Vector3(0, 0, 1)
	var up := pole * sin(lat) + south * cos(lat)
	var north := pole * cos(lat) - south * sin(lat)
	_to_room = Basis(-west * cos(face) - north * sin(face), up, -(north * cos(face) - west * sin(face))).transposed()
	# The axis of the earth has turned a little since the date the catalogues are for, or not yet.
	var zeta := deg_to_rad(0.6406161 * _century)
	var z := deg_to_rad(0.6406161 * _century)
	var theta := deg_to_rad(0.5567530 * _century)
	_star_way = _to_room * Basis(Vector3(0, 0, 1), z) * Basis(Vector3(0, 1, 0), -theta) * Basis(Vector3(0, 0, 1), zeta)


func _tilt() -> float:
	return deg_to_rad(23.4392911 - 0.0130042 * _century)


## The air lifts everything a little, by half a degree at the horizon.
static func _lifted(way: Vector3) -> Vector3:
	way = way.normalized()
	var up := height(way)
	if up < -1.0 or up > 89.0:
		return way
	var lift := deg_to_rad(1.02 / tan(deg_to_rad(up + 10.3 / (up + 5.11))) / 60.0)
	var flat := Vector3(way.x, 0, way.z).normalized()
	return flat * cos(deg_to_rad(up) + lift) + Vector3.UP * sin(deg_to_rad(up) + lift)


## Where a planet is from the sun, on the ecliptic of 2000, `days` ago.
func _orbit(planet: String, days := 0.0) -> Vector3:
	var t := _century - days / 36525.0
	var o: Array = ORBITS[planet]
	var e: float = o[1] + o[7] * t
	var node := deg_to_rad(o[5] + o[11] * t)
	var low := deg_to_rad(o[4] + o[10] * t)
	var mean := deg_to_rad(fposmod(o[3] + o[9] * t, 360.0)) - low
	var turn := mean
	for i in 8:
		turn -= (turn - e * sin(turn) - mean) / (1.0 - e * cos(turn))
	var a: float = o[0] + o[6] * t
	var flat := Vector3(a * (cos(turn) - e), a * sqrt(1.0 - e * e) * sin(turn), 0)
	return Basis(Vector3(0, 0, 1), node) * Basis(Vector3(1, 0, 0), deg_to_rad(o[2] + o[8] * t)) * Basis(Vector3(0, 0, 1), low - node) * flat


func _find_planets() -> void:
	var to_equator := Basis(Vector3(1, 0, 0), deg_to_rad(23.4392911))
	var earth := _orbit("Earth")
	sun = (_star_way * (to_equator * -earth)).normalized()
	for planet: String in PLANETS:
		var from_sun := _orbit(planet)
		for i in 2:  # you see it where it was when the light left
			from_sun = _orbit(planet, (from_sun - earth).length() * 0.0057755)
		var from_us := from_sun - earth
		var kind: Array = PLANETS[planet]
		var phase := rad_to_deg(from_sun.angle_to(from_us))
		planets[planet] = {"way": _lifted(_star_way * (to_equator * from_us)), "color": kind[0],
			"magnitude": kind[1] + 5.0 * log(from_sun.length() * from_us.length()) / log(10.0) + phase * (kind[2] + phase * (kind[3] + phase * kind[4]))}


func _find_moon() -> void:
	var t := _century
	var angles := [297.8501921 + 445267.1114034 * t, 357.5291092 + 35999.0502909 * t, 134.9633964 + 477198.8675055 * t, 93.2720950 + 483202.0175233 * t]
	var mean := 218.3164477 + 481267.88123421 * t
	var sums := [0.0, 0.0, 385000.56]
	for k in 3:
		for term: Array in [MOON_LONGITUDE, MOON_LATITUDE, MOON_DISTANCE][k]:
			var a := 0.0
			for i in 4:
				a += term[i + 1] * angles[i]
			a = deg_to_rad(fposmod(a, 360.0))
			sums[k] += term[0] * (cos(a) if k == 2 else sin(a) * 1e-6)
	var to_room := _to_room * Basis(Vector3(1, 0, 0), _tilt())
	# From here and not from the middle of the earth, which moves it by up to a degree.
	var from_us: Vector3 = to_room * _polar(fposmod(mean + sums[0], 360.0), sums[1]) * sums[2] - Vector3.UP * EARTH_KM
	moon = _lifted(from_us)
	moon_width = 2.0 * rad_to_deg(asin(MOON_KM / from_us.length()))
	_sun_at_moon = (sun * 149597870.7 - from_us).normalized()
	moon_lit = (1.0 + _sun_at_moon.dot(-from_us.normalized())) * 0.5
	# It keeps the same side towards us, but not quite: its axis leans, and it speeds up and slows down.
	var node: float = mean - angles[3]
	var axis := _polar(node + 90.0, 90.0 - 1.5424)
	var along := _polar(node, 0.0)
	var f := deg_to_rad(fposmod(angles[3], 360.0))
	var near := -(along * cos(f) + axis.cross(along) * sin(f))
	_moon_axes = to_room * Basis(near, axis.cross(near), axis)


# --- what you see ---

func _ready() -> void:
	_build_dome()
	_build_stars()


## You can't get closer to the sky by walking.
func _process(_delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera:
		global_position = camera.global_position


## How well your eyes are used to the dark, 0 to 1. Away from the lamps you see more.
func adapt(k: float) -> void:
	_stars.albedo_color.a = lerpf(1.0, 2.4, k)
	_dome.set_shader_parameter("milky", MILKY_WAY * lerpf(1.0, 1.7, k))


func _build_dome() -> void:
	var ball := SphereMesh.new()
	ball.radius = RADIUS + 20.0
	ball.height = ball.radius * 2.0
	ball.radial_segments = 48
	ball.rings = 24
	var shader := Shader.new()
	shader.code = DOME.replace("RAGGED", "%.1f" % RAGGED)
	var m := ShaderMaterial.new()
	m.shader = shader
	# The axes of the galaxy for 2000: towards its centre, the way it turns, and its north pole.
	var galaxy := Basis(Vector3(-0.0548756, -0.8734371, -0.4838350), Vector3(0.4941094, -0.4448296, 0.7469822), Vector3(-0.8676661, -0.1980764, 0.4559838))
	m.set_shader_parameter("to_galaxy", (_star_way * galaxy).transposed())
	m.set_shader_parameter("moon", moon)
	m.set_shader_parameter("moonlight", _moonlight())
	m.set_shader_parameter("milky", MILKY_WAY)
	m.render_priority = Material.RENDER_PRIORITY_MAX  # last of all that is solid, so that nothing is drawn over it
	_dome = m
	_show(ball, m)


func _moonlight() -> float:
	return moon_lit * smoothstep(-1.0, 6.0, height(moon))


func _show(mesh: Mesh, m: Material) -> void:
	var it := MeshInstance3D.new()
	it.mesh = mesh
	it.material_override = m
	it.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(it)


func _build_stars() -> void:
	var data := Marshalls.base64_to_raw(Stars.DATA)
	var spots: Array[Transform3D] = []
	var colors := PackedColorArray()
	for i in Stars.COUNT:
		var k := i * 6
		_add_star(_lifted(_star_way * _polar(data.decode_u16(k) * 360.0 / 65536.0, data.decode_u16(k + 2) * 180.0 / 65535.0 - 90.0)),
			data[k + 4] / 25.0 - 2.0, data[k + 5] / 80.0 - 0.5, spots, colors)
	for planet: Dictionary in planets.values():
		_add_star(planet.way, planet.magnitude, planet.color, spots, colors)
	var dot := QuadMesh.new()
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.disable_fog = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_texture = Shapes.radial(Color.WHITE, Color(1, 1, 1, 0), 0.3)
	dot.material = m
	_stars = m
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = dot
	mm.instance_count = spots.size()
	for i in spots.size():
		mm.set_instance_transform(i, spots[i])
		mm.set_instance_color(i, colors[i])
		_ways.append(spots[i].origin / RADIUS)
	_shown = mm
	var stars := MultiMeshInstance3D.new()
	stars.multimesh = mm
	add_child(stars)


## Puts out the star at `way`, and any that are too close to it to tell apart. Returns how many.
func lose(way: Vector3) -> int:
	var gone := 0
	for i in _ways.size():
		if _ways[i].angle_to(way) < deg_to_rad(0.1):
			_shown.set_instance_color(i, Color(0, 0, 0, 0))
			gone += 1
	return gone


## The end: the dark has spread `front` degrees from `nest`, and puts out all that it reaches.
## Returns how much of the moon is left, 0 to 1.
func eat(nest: Vector3, front: float) -> float:
	if _doomed.is_empty():
		# The edge is ragged, so some go out a little before it is there.
		var dice := RandomNumberGenerator.new()
		dice.seed = 11
		for i in _ways.size():
			_doomed.append(Vector2(rad_to_deg(_ways[i].angle_to(nest)) - dice.randf_range(0.2, 0.9) * RAGGED, i))
		_doomed.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x > b.x)
		_doomed.push_front(Vector2(INF, -1))  # so that it is never empty again
	while _doomed[-1].x < front:
		_shown.set_instance_color(int(_doomed.pop_back().y), Color(0, 0, 0, 0))
	# The moon turns red first.
	var gap := rad_to_deg(moon.angle_to(nest)) - front
	var left := smoothstep(0.0, RAGGED * 0.6, gap)
	_moon_face.albedo_color = Color(Color("8a2418").lerp(Color.WHITE, smoothstep(RAGGED * 0.4, RAGGED * 2.2, gap)), left)
	_dome.set_shader_parameter("nest", nest)
	_dome.set_shader_parameter("eaten", front)
	_dome.set_shader_parameter("moonlight", _moonlight() * smoothstep(0.0, RAGGED * 2.2, gap))
	return left


## Brighter stars are drawn both larger and clearer. The air dims and the moon outshines them.
func _add_star(way: Vector3, magnitude: float, color: float, spots: Array[Transform3D], colors: PackedColorArray) -> void:
	var up := height(way)
	if up < -1.0:
		return
	var from_moon := rad_to_deg(way.angle_to(moon))
	if from_moon < moon_width * 0.5:
		return
	var air := 1.0 / (sin(deg_to_rad(maxf(up, 0.0))) + 0.50572 * pow(maxf(up, 0.0) + 6.07995, -1.6364))
	magnitude += EXTINCTION * (air - 1.0) + 1.6 * moon_lit * exp(-from_moon / 10.0) * smoothstep(-1.0, 6.0, height(moon))
	if magnitude > FAINTEST:
		return
	var k := (FAINTEST - magnitude) / FAINTEST
	var wide := deg_to_rad(0.15 + 0.36 * pow(k, 1.6)) * RADIUS
	spots.append(Transform3D(_facing(way).scaled(Vector3.ONE * wide), way * RADIUS))
	var c := _star_color(color)
	c.a = clampf(0.12 + 1.7 * k, 0.0, 1.0)
	colors.append(c)


## Axes for something flat at `way` that faces you, with its top up.
static func _facing(way: Vector3) -> Basis:
	var right := way.cross(Vector3.UP).normalized() if absf(way.y) < 0.9999 else Vector3.RIGHT
	return Basis(right, right.cross(way), -way)


## From blue-white to orange, a bit paler than the light really is, as eyes see little colour at night.
static func _star_color(b_v: float) -> Color:
	var heat := 4600.0 * (1.0 / (0.92 * b_v + 1.7) + 1.0 / (0.92 * b_v + 0.62)) / 100.0
	var c := Color.WHITE
	if heat > 66.0:
		c = Color(clampf(1.2929 * pow(heat - 60.0, -0.1332), 0.0, 1.0), clampf(1.1299 * pow(heat - 60.0, -0.0755), 0.0, 1.0), 1.0)
	else:
		c = Color(1.0, clampf(0.3901 * log(heat) - 0.6318, 0.0, 1.0), clampf(0.5432 * log(heat - 10.0) - 1.1963, 0.0, 1.0))
	return c.lerp(Color.WHITE, 0.35)


## Hangs up the moon, with its face as drawn by draw_moon(). It is as wide as it really is.
func hang_moon(face: StandardMaterial3D) -> void:
	_moon_face = face
	var disc := QuadMesh.new()
	disc.size = Vector2.ONE * 2.0 * RADIUS * tan(deg_to_rad(moon_width * 0.5)) / 0.94
	var it := MeshInstance3D.new()
	it.mesh = disc
	it.material_override = face
	it.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	it.transform = Transform3D(_facing(moon), moon * (RADIUS - 5.0))
	add_child(it)


## Where a place on the moon is on its face, in radii from the middle, as it stands in the sky.
func _on_moon(lon: float, lat: float) -> Vector2:
	var at := _moon_axes * _polar(lon, lat)
	var view := _facing(moon)
	return Vector2(at.dot(view.x), -at.dot(view.y))


## The outline of a sea, with its corners cut off twice, so that it curves.
func _shore(sea: Array, r: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(0, sea.size(), 2):
		pts.append(_on_moon(sea[i], sea[i + 1]) * r)
	for turn in 2:
		var cut := PackedVector2Array()
		for i in pts.size():
			var to := pts[(i + 1) % pts.size()]
			cut.append(pts[i].lerp(to, 0.25))
			cut.append(pts[i].lerp(to, 0.75))
		pts = cut
	return pts


## Its face: 14 October 1994 was five days before the full moon, so some of it is in the dark.
func draw_moon(c: Control) -> void:
	var o := c.size * 0.5
	var r := o.x * 0.94
	c.draw_set_transform(o)
	if not c.material:
		var view := _facing(moon)
		var shader := Shader.new()
		shader.code = PHASE
		var phase := ShaderMaterial.new()
		phase.shader = shader
		phase.set_shader_parameter("sun", Vector3(_sun_at_moon.dot(view.x), _sun_at_moon.dot(view.y), _sun_at_moon.dot(view.z)))
		c.material = phase
	o = Vector2.ZERO
	c.draw_circle(o, r, Color("f3f1e2"), true, -1.0, true)
	# The seas. Thin coats of paint, each a little smaller, give them soft edges.
	for sea: Array in SEAS:
		var shore := _shore(sea, r)
		for i in 8:
			for part in Geometry2D.offset_polygon(shore, r * (0.028 - i * 0.008), Geometry2D.JOIN_ROUND):
				if part.size() > 2:
					c.draw_colored_polygon(part, Color(0.40, 0.46, 0.51, 0.085))
	# Where they are darkest: longitude, latitude and size.
	for m in [[29, 9, 0.17], [20, 20, 0.10], [59, 17, 0.09], [-15, 38, 0.17], [-52, 12, 0.22], [-19, -20, 0.13], [-39, -24, 0.09], [51, -5, 0.10]]:
		for i in 8:
			c.draw_circle(_on_moon(m[0], m[1]) * r, m[2] * r * (1.0 - i * 0.11), Color(0.34, 0.41, 0.47, 0.035), true, -1.0, true)
	# Bright young craters. Tycho has long rays; the others lie in a pale patch.
	var tycho := _on_moon(-11, -43) * r
	for i in 11:
		var a := i * TAU / 11.0 + sin(i * 5.0) * 0.2
		c.draw_line(tycho, tycho + Vector2.from_angle(a) * r * (0.24 + 0.1 * sin(i * 3.0)), Color(1, 1, 0.96, 0.22), r * 0.03, true)
	for m in [[-20, 10, 0.13], [-38, 8, 0.08], [-47, 24, 0.07]]:
		for i in 6:
			c.draw_circle(_on_moon(m[0], m[1]) * r, m[2] * r * (1.0 - i * 0.15), Color(0.95, 0.94, 0.88, 0.10), true, -1.0, true)
	for m in [[-11, -43, 0.045], [-20, 10, 0.034], [-38, 8, 0.018], [-47, 24, 0.022]]:
		c.draw_circle(_on_moon(m[0], m[1]) * r, m[2] * r, Color(1, 1, 0.97, 0.75), true, -1.0, true)
	# The edge turns away from you.
	for i in 14:
		var ring := PackedVector2Array()
		var shade := PackedColorArray()
		for k in 65:
			var a := k * TAU / 64.0
			ring.append(o + Vector2.from_angle(a) * r * (0.995 - i * 0.021))
			shade.append(Color(0.2, 0.28, 0.4, 0.16 * (1.0 - i / 14.0)))
		c.draw_polyline_colors(ring, shade, r * 0.024, true)
