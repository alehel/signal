class_name Station
extends Node3D
## The control room of a radio observatory at night, some time in the 1990s:
## beige plastic, wood laminate, a corkboard, one working fluorescent tube, and
## green fields and mountains outside the window. Built in code, like everything else;
## the mesh recipes are in shapes.gd.
##
## Used only by the intro. Units are metres; the desk faces +Z, towards you.
## Everything that doesn't move is merged by material at the end of _ready(),
## which keeps hundreds of small parts cheap to draw.

## One piece of the room, until _merge() joins it with the others.
class Part extends Node3D:
	var arrays: Array
	var material: Material
	var layers := 1

## The monitor's glass: centre and size. The camera ends up right in front of it.
const SCREEN_AT := Vector3(0.0, 1.175, -0.2)
const SCREEN_SIZE := Vector2(0.44, 0.33)

## What the player can use, as boxes to click on. The first is the thing itself.
const USABLE := {
	"phone": [AABB(Vector3(-0.66, 0.74, -0.15), Vector3(0.28, 0.11, 0.28))],
	"bed": [AABB(Vector3(-2.58, 0.25, 2.64), Vector3(0.92, 0.50, 1.98))],
	"computer": [AABB(Vector3(-0.29, 0.74, -0.65), Vector3(0.58, 0.69, 0.52)), AABB(Vector3(-0.24, 0.74, -0.13), Vector3(0.48, 0.05, 0.32))],
	"ceiling light": [AABB(SWITCH_AT - Vector3(0.04, 0.06, 0.02), Vector3(0.08, 0.12, 0.02))],
	"desk lamp": [AABB(Vector3(-0.86, 1.15, -0.30), Vector3(0.22, 0.18, 0.23)), AABB(Vector3(-1.06, 0.74, -0.44), Vector3(0.20, 0.38, 0.18))],
	"bed lamp": [AABB(Vector3(-1.59, 0.56, 4.37), Vector3(0.23, 0.33, 0.23))],
	"door": [AABB(Vector3(DOOR_X - DOOR.x * 0.5, 0.0, 4.63), Vector3(DOOR.x, DOOR.y, 0.10))],
	"printer": [AABB(Vector3(-2.12, 1.12, -0.56), Vector3(0.58, 0.40, 0.46))],
}
## Those of them that turn a light on and off. The ceiling light has a switch by the door.
const LIGHTS := ["ceiling light", "desk lamp", "bed lamp"]
const DOOR_X := 0.7        ## The middle of the door in the wall behind you.
const DOOR := Vector2(0.90, 2.05)
const DOORWAY := 4.7       ## The middle of the wall that the door is in: z.
const SWITCH_AT := Vector3(DOOR_X + 0.71, 1.2, 4.65)
const DOOR_SEC := 0.8      ## For the door to swing open. It takes twice as long to close.

## The stairs behind the door go straight on and up, into a small stairhouse on the roof.
const ROOF := 3.24         ## Height of the roof you walk on: eighteen steps up.
const STEPS := 18
const TREAD := 0.26
const FIRST_STEP := 5.85   ## Where the first step rises: z.
const EXIT := 11.2         ## The way out onto the roof: the outside of the stairhouse, as z.
const EXIT_HIGH := 2.0
const WELL := Vector2(0.15, 1.25)      ## The walls of the stairs: x.
const STAIRHOUSE := Rect2(0.03, 6.995, 1.34, 4.205)  ## What stands on the roof over them: x and z.
const ROOF_EDGE := Rect2(-3.0, -0.85, 6.0, 15.35)    ## The outside of the parapet.
const PARAPET := Vector2(0.2, 0.95)    ## How thick and high it is.

const STRIKE_SEC := 1.2    ## From the click of the switch to a steady ceiling light.
const NIGHT_AMBIENT := 0.07  ## What is left of the light from everywhere when all of them are off.

## Where the bed stands on the floor: x and z.
const BED := Rect2(-2.58, 2.64, 0.92, 1.98)
const NIGHT_STAND := Rect2(-1.61, 4.28, 0.42, 0.34)
## The cushion on the floor: part of the bed until it is picked up.
const CUSHION := AABB(Vector3(-1.70, 0.0, 3.84), Vector3(0.42, 0.12, 0.42))
const PILLOW_LANDS := [0.6, 0.8, 1.0]  ## When each pillow is in its place, as parts of the time it takes to do them all.
const PILLOW_TAKES := 0.6
const QUILT_FOOT := -0.915  ## Where the quilt starts, from the middle of the bed.
const QUILT_HEAD := 0.36   ## And where it ends when the bed is made.

const OUTSIDE := 2  ## Render layer of the world beyond the window.
const STAIRS := 8  ## Render layer of the stairs, which only their own lamps light.
const ONTOP := 16  ## Render layer of the roof, which the moon lights.
const OVERHEAD := 4  ## Render layer of the ceiling, which the tube doesn't light directly.
const TOP := 0.74   ## Height of the desk.
const CASE_TOP := TOP + 0.124  ## Top of the computer, which the monitor stands on.

const CORD_JACK := Vector3(-0.642, TOP + 0.016, -0.032)  ## Where the cord to the handset leaves the phone.
const CORD_TURNS := 64
const CORD_REST := Vector3(-0.166, 0.002, 0.213)  ## What the cord bends towards as the handset leaves the phone or lands. These are in the phone's space.
const HANDSET_AT := Vector3(-0.079, 0.080, 0.0)  ## The middle of the handset on the phone.
const HANDSET_END := Vector3(-0.079, 0.066, 0.122)  ## Where the cord goes into it.
const EAR := Vector3(-0.24, -0.16, 0.0)  ## Where that end is while you hold it, seen from your eyes: at your left side, always out of view.
const PHONE_SHEET := Vector2i(392, 348)  ## Pixels in the sheet of lettering for the phone.
const DRAWER_SHEET := Vector2i(272, 376)  ## And for the cards and the tag on the desk.

## The keyboard follows a 1990s IBM Model M with the US (ANSI) layout of 101 keys.
const KEYBOARD_Z := 0.085  ## The middle of the keyboard, on the desk.
const KEY := 0.01905  ## From one key to the next.
const RIM_SLOPE := 0.092  ## The case is this much higher at the back, per metre.
const KEY_LEFT := -11.375 * KEY  ## Left edge of the Esc key. The keys span 22.75 widths.
const KEY_PX := 80  ## Pixels per key in the sheet of lettering.
const KEY_SHEET := Vector2i(1820, 560)
const KEY_WHITE := Color("e8e3d2")
const KEY_GREY := Color("aaa590")
const NAV := 15.375  ## Column where Insert, Home and so on start.
const PAD := 18.75   ## Column where the number pad starts.
const LOCK_PANEL := Rect2(PAD, 0, 4, 1)  ## Where the lock lights are, in key widths.
## Runs of keys: [column, row, grey, legends], measured in key widths.
## A legend may be [legend, width], or [legend, width, height] for the tall keys.
## Arrows are drawn, not typed: the font has none.
const KEYS := [
	[0, 0, true, ["Esc"]],
	[2, 0, false, ["F1", "F2", "F3", "F4"]],
	[6.5, 0, true, ["F5", "F6", "F7", "F8"]],
	[11, 0, false, ["F9", "F10", "F11", "F12"]],
	[0, 2, false, ["~\n`", "!\n1", "@\n2", "#\n3", "$\n4", "%\n5", "^\n6", "&\n7", "*\n8", "(\n9", ")\n0", "_\n-", "+\n="]],
	[13, 2, true, [["← Backspace", 2]]],
	[0, 3, true, [["Tab", 1.5]]],
	[1.5, 3, false, ["Q", "W", "E", "R", "T", "Y", "U", "I", "O", "P", "{\n[", "}\n]", ["|\n\\", 1.5]]],
	[0, 4, true, [["Caps Lock", 1.75]]],
	[1.75, 4, false, ["A", "S", "D", "F", "G", "H", "J", "K", "L", ":\n;", "\"\n'"]],
	[12.75, 4, true, [["↵ Enter", 2.25]]],
	[0, 5, true, [["⇧ Shift", 2.25]]],
	[2.25, 5, false, ["Z", "X", "C", "V", "B", "N", "M", "<\n,", ">\n.", "?\n/"]],
	[12.25, 5, true, [["⇧ Shift", 2.75]]],
	[0, 6, true, [["Ctrl", 1.5]]],
	[2.5, 6, true, [["Alt", 1.5]]],
	[4, 6, false, [["", 7]]],
	[11, 6, true, [["Alt", 1.5]]],
	[13.5, 6, true, [["Ctrl", 1.5]]],
	[NAV, 0, true, ["Print\nScreen", "Scroll\nLock", "Pause"]],
	[NAV, 2, true, ["Insert", "Home", "Page\nUp"]],
	[NAV, 3, true, ["Delete", "End", "Page\nDown"]],
	[NAV + 1, 5, true, ["↑"]],
	[NAV, 6, true, ["←", "↓", "→"]],
	[PAD, 2, true, ["Num\nLock", "/", "*", "-"]],
	[PAD, 3, false, ["7\nHome", "8\n↑", "9\nPgUp"]],
	[PAD, 4, false, ["4\n←", "5", "6\n→"]],
	[PAD, 5, false, ["1\nEnd", "2\n↓", "3\nPgDn"]],
	[PAD, 6, false, [["0\nIns", 2], ".\nDel"]],
	[PAD + 3, 3, true, [["+", 1, 2]]],
	[PAD + 3, 5, true, [["Enter", 1, 2]]],
]
## The openings the keys stand in, in key widths.
const WELLS: Array[Rect2] = [
	Rect2(0, 0, 1, 1), Rect2(2, 0, 4, 1), Rect2(6.5, 0, 4, 1), Rect2(11, 0, 4, 1), Rect2(NAV, 0, 3, 1),
	Rect2(0, 2, 15, 4), Rect2(0, 6, 1.5, 1), Rect2(2.5, 6, 10, 1), Rect2(13.5, 6, 1.5, 1),
	Rect2(NAV, 2, 3, 2), Rect2(NAV + 1, 5, 1, 1), Rect2(NAV, 6, 3, 1), Rect2(PAD, 2, 4, 5),
]

const BEIGE := Color("d3c8aa")
const BEIGE_DARK := Color("a99e82")
const BLACK := Color("1b1c1e")
const PAPER := Color("dcdac8")
const GREEN := Color("5cff7a")
const AMBER := Color("ffa63d")
const RED := Color("ff5a3c")

const PAGE_OUT := 0.37    ## How far the printed page comes out of the printer.
const PAGE_EDGE := 0.014  ## And how far the paper sticks out when there is nothing on it.
const CORNER_SHEET := Vector2i(1024, 720)  ## Pixels in the sheet for the cabinet, printer and shelf.
## Rough coastlines for the globe, as longitudes and latitudes in turn: North and South
## America, Africa, Eurasia, Australia, Antarctica, Greenland, then islands.
const COASTS := [
	[-168, 66, -156, 71, -128, 70, -110, 68, -95, 69, -82, 68, -85, 64, -94, 60, -92, 57, -82, 55, -79, 52, -78, 56, -76, 62, -66, 59, -60, 54, -56, 52,
		-65, 48, -61, 46, -70, 43, -74, 40, -76, 35, -81, 31, -80, 26, -83, 29, -90, 30, -97, 27, -97, 21, -94, 18, -90, 21, -87, 21, -88, 16, -83, 14, -83, 10,
		-78, 9, -82, 7, -87, 12, -95, 16, -105, 20, -112, 29, -110, 23, -116, 31, -121, 35, -124, 41, -124, 48, -132, 55, -145, 60, -153, 58, -162, 55, -157, 59, -166, 62],
	[-77, 8, -72, 12, -62, 10, -51, 4, -50, 0, -44, -2, -35, -6, -39, -13, -41, -22, -48, -27, -53, -33, -58, -35, -62, -39, -65, -43, -68, -50, -69, -55,
		-74, -52, -74, -44, -73, -37, -71, -30, -70, -18, -76, -14, -81, -5, -80, 1, -77, 4],
	[-6, 35, 10, 37, 11, 33, 20, 31, 25, 32, 33, 31, 35, 27, 39, 17, 43, 12, 51, 12, 47, 4, 40, -3, 40, -11, 35, -19, 33, -26, 27, -34, 18, -34, 15, -26,
		12, -17, 13, -7, 9, -1, 9, 4, 4, 6, -4, 5, -9, 5, -15, 11, -17, 15, -16, 22, -10, 30],
	[-9, 37, -9, 43, -2, 43, -1, 47, -4, 48, 2, 51, 8, 54, 9, 57, 11, 54, 20, 55, 24, 59, 30, 60, 22, 61, 25, 65, 22, 66, 17, 61, 16, 56, 12, 56, 10, 59,
		5, 60, 6, 63, 14, 68, 25, 71, 40, 67, 34, 65, 44, 66, 54, 68, 68, 69, 73, 72, 80, 73, 104, 77, 113, 74, 130, 71, 140, 73, 160, 70, 180, 69, 180, 65,
		178, 63, 163, 60, 162, 56, 157, 51, 156, 57, 160, 61, 155, 59, 142, 59, 136, 54, 141, 52, 135, 44, 129, 41, 129, 36, 126, 35, 125, 39, 121, 40, 118, 39,
		122, 37, 119, 35, 122, 30, 118, 24, 110, 21, 106, 19, 109, 13, 105, 9, 100, 13, 103, 2, 101, 3, 98, 9, 98, 16, 94, 16, 90, 22, 86, 20, 80, 15, 80, 10,
		77, 8, 74, 15, 72, 21, 66, 25, 57, 26, 50, 30, 52, 24, 56, 24, 59, 22, 54, 17, 44, 13, 39, 21, 35, 28, 35, 36, 28, 37, 26, 40, 41, 41, 37, 47, 31, 46,
		28, 42, 23, 40, 23, 37, 19, 42, 13, 45, 18, 40, 16, 38, 10, 44, 3, 43, -1, 38, -5, 36],
	[114, -22, 122, -18, 130, -12, 136, -12, 139, -17, 142, -11, 146, -19, 153, -26, 150, -37, 144, -39, 138, -35, 131, -32, 124, -34, 115, -34],
	[-180, -90, -180, -78, -150, -76, -100, -73, -62, -64, -60, -75, -25, -76, 0, -70, 50, -67, 100, -66, 140, -67, 170, -72, 180, -78, 180, -90],
	[-55, 82, -30, 83, -18, 78, -22, 70, -40, 65, -44, 60, -52, 65, -54, 70, -68, 76],
	[-80, 73, -68, 70, -62, 66, -66, 62, -74, 65, -88, 71], [-90, 81, -65, 82, -78, 76, -92, 77], [-118, 73, -104, 72, -106, 69, -117, 69],
	[49, -12, 50, -16, 47, -25, 44, -23, 44, -16], [-5, 50, 1, 51, 0, 53, -2, 56, -3, 58, -6, 57, -3, 54], [-10, 52, -6, 52, -6, 55, -9, 54],
	[-24, 65, -18, 63, -14, 65, -16, 66, -22, 66], [131, 32, 136, 34, 141, 36, 142, 40, 145, 43, 142, 45, 140, 41, 137, 37, 131, 34],
	[109, 1, 117, 7, 119, 5, 116, -3, 110, -3], [95, 5, 104, -2, 105, -6, 100, -1], [131, -1, 141, -3, 150, -10, 142, -9, 138, -7],
	[120, 18, 122, 17, 126, 7, 122, 11], [173, -35, 178, -38, 175, -41, 167, -46, 171, -42, 174, -39],
]

const SKY := 280.0  ## How far away the clouds are. The stars are further out; see night_sky.gd.
const DISH_AT := Vector2(-29.5, -76.0)  ## The big radio telescope, seen from above: x and z.
const DISHES: Array[Vector2] = [Vector2(-11.5, -99), Vector2(-66, -108)]  ## The two small ones.
const HUT_AT := Vector2(-24.0, -69.0)
const HUT_TURN := -0.1
const HUT_SHEET := Vector2i(256, 256)
const EYES := 1.64  ## As in intro.gd: from this height the outside is drawn as it really looks.
const SCALE := 0.4  ## Outside, a real metre is this long, so that a dish as big as a house fits in the window.
const TREES: Array[Vector2] = [Vector2(-15, -70), Vector2(-39, -64), Vector2(-6, -62), Vector2(-55, -78), Vector2(2, -48),
	Vector2(-7.5, -80), Vector2(-17, -86), Vector2(-20, -92), Vector2(-46, -92), Vector2(13, -47)]  ## Birches that were left standing in the clearing.
const FIELD_NEAR := 12.0
const FIELD_FAR := 118.0  ## Beyond this there is only the picture in skyline.gd.
const FIELD_LINES := Vector2(-0.92, 1.7)  ## The sheet for the ground starts at this x per metre of distance, and is this wide.
const FIELD_SHEET := Vector2i(2048, 512)
const FLAT := Vector2(-0.92, 0.78)  ## Between these x per metre of distance the ground lies straight ahead. Beyond them it curves around you; see _bend().
const SIDE := 1.0                   ## How much further it goes on, to either side: enough for the view from the far corners of the room.
const BEHIND := Vector2(3.45, 3.01)  ## And from there, how far to the left and right until the two sides meet behind the station. Only seen from the roof.
const BIRCHES := 6  ## How many different ones are drawn.
const BIRCH_SHEET := Vector2i(1536, 256)


const GLASS := """
shader_type spatial;
render_mode unshaded;
uniform sampler2D tex : source_color, filter_linear;
uniform float tube = 1.0;  // how bright the ceiling light is
uniform float lamp = 1.0;  // and the lamp on the desk
uniform float fade = 0.0;  // 1: no scanlines, rim or reflections, ready to hand over to the game
void vertex() {
	vec2 c = UV * 2.0 - 1.0;
	VERTEX.z += 0.014 * (1.0 - c.x * c.x) * (1.0 - c.y * c.y);
}
void fragment() {
	vec2 c = UV * 2.0 - 1.0;
	vec3 col = texture(tex, UV).rgb;
	float sl = 0.86 + 0.14 * sin(UV.y * 150.0 * 6.2832);
	float rim = clamp(1.15 - 0.35 * dot(c, c), 0.0, 1.0);
	// The lit phosphor, and the ceiling tube and the lamp mirrored in the curved glass.
	vec3 glow = vec3(0.012, 0.03, 0.026) * rim;
	vec2 t = (c - vec2(0.52, -0.62 + 0.10 * c.x)) / vec2(0.30, 0.045);
	glow += tube * vec3(0.10, 0.12, 0.11) * exp(-dot(t * t, t * t));
	vec2 l = (c - vec2(-0.80, -0.15)) / vec2(0.10, 0.22);
	glow += lamp * vec3(0.16, 0.10, 0.045) * exp(-dot(l, l));
	ALBEDO = col * mix(sl * rim, 1.0, fade) + glow * (1.0 - fade);
}
"""

## The inside of a ceiling fitting, lit by its tube: a point light can't stand in for a long
## tube this close. It adds up the light from the whole tube, as far as the louvre lets it
## through, and mirrors the tube in the metal. Everything is in room space.
const FITTING_SHADER := """
shader_type spatial;
uniform vec3 paint : source_color;
uniform float gloss = 0.1;  // how clearly the tube is mirrored
uniform vec3 tube_at;       // the middle of the tube, which runs along Z
uniform vec3 middle;        // the middle of the fitting, at the height of the ceiling
uniform float level = 0.0;  // how bright the tube is
uniform float reach;        // half the length of the tube
uniform float cell;         // from one blade to the next
uniform float blade_top;    // how far up the louvre goes
uniform float depth;        // how far up the fitting goes
const vec3 TINT = vec3(0.90, 1.0, 0.90);
varying vec3 at;
varying vec3 facing;
void vertex() {
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	facing = normalize(mat3(MODEL_MATRIX) * NORMAL);
}
void fragment() {
	vec3 n = normalize(facing);
	float up = at.y - middle.y;
	float inside = smoothstep(-0.004, 0.012, up);
	// Which cell of the louvre this is in, stepping off the face of the blade.
	vec3 p = at + n * 0.006;
	float mid = (floor((p.z - middle.z) / cell) + 0.5) * cell + middle.z;
	float side = sign(p.x - middle.x);
	float below = max(blade_top - up, 0.0) / max(tube_at.y - at.y, 0.001);
	// The part of the tube that is seen from here, as distances along it. Further down in
	// the louvre, the blades on both sides hide more of it.
	vec2 seen = vec2(-reach, reach) + tube_at.z - at.z;
	vec2 span = seen;
	if (below > 0.0) {
		vec2 gate = (mid + vec2(-0.5, 0.5) * cell - p.z) / below;
		span = vec2(max(seen.x, gate.x), min(seen.y, gate.y));
	}
	// And only what is in front of the surface.
	vec2 to = tube_at.xy - at.xy;
	float facing_it = dot(n.xy, to);
	if (abs(n.z) > 0.001) {
		float edge = -facing_it / n.z;
		span = n.z > 0.0 ? vec2(max(span.x, edge), span.y) : vec2(span.x, min(span.y, edge));
	} else if (facing_it < 0.0) {
		span = vec2(0.0);
	}
	span.y = max(span.x, span.y);
	// The light from that part of a glowing line, exactly.
	float r2 = dot(to, to) + 0.0001;
	float r = sqrt(r2);
	vec2 d2 = r2 + span * span;
	vec2 even = span / (2.0 * r2 * d2) + atan(span / r) / (2.0 * r2 * r);
	vec2 slant = -0.5 / d2;
	float direct = r * (facing_it * (even.y - even.x) + n.z * (slant.y - slant.x)) * 0.034;
	// The spine keeps it from the other side.
	direct *= mix(1.0, smoothstep(-0.01, 0.01, (p.x + to.x * below - middle.x) * side), step(0.001, below));
	// What the white inside throws around, less of it away from the tube.
	float away = abs(at.x - tube_at.x);
	float fill = inside * mix(0.60, 0.19, smoothstep(0.04, 0.34, away)) * (0.7 + 0.3 * smoothstep(0.0, depth, up));
	// The tube mirrored in the metal, softly: how close the mirrored view passes it.
	vec3 eye = normalize(at - CAMERA_POSITION_WORLD);
	vec3 ray = reflect(eye, n);
	vec2 off = tube_at.xy - at.xy;
	vec2 way = ray.xy / max(length(ray.xy), 0.001);
	float miss = abs(off.x * way.y - off.y * way.x) / 0.022;
	float mirrored = exp(-miss * miss) * step(0.0, dot(off, way)) * step(0.0, side * (tube_at.x - middle.x)) * inside;
	ALBEDO = paint * mix(1.0, 0.42, smoothstep(0.0, depth, up));
	ROUGHNESS = 0.6;
	SPECULAR = 0.2;
	// Rolled off at the top, so that the tube itself still stands out against the white.
	vec3 lit = paint * (direct + fill) * 1.7 + gloss * mirrored;
	EMISSION = TINT * level * 0.9 * (1.0 - exp(-lit / 0.9));
}
"""

## The curly cord while you hold the handset: a coil along a curve from `jack` to
## `hand`, pulled towards `bend`. UV is how far along the cord a point is and the angle round the coil;
## UV2.x is the angle round the wire.
const CORD_SHADER := """
shader_type spatial;
uniform vec3 jack;
uniform vec3 hand;
uniform vec3 bend;
uniform float turns;
const float COIL = 0.007;
const float WIRE = 0.0022;
void vertex() {
	float k = UV.x;
	vec3 at = mix(mix(jack, bend, k), mix(bend, hand, k), k);
	vec3 along = 2.0 * mix(bend - jack, hand - bend, k);
	vec3 dir = normalize(along);
	vec3 side = normalize(vec3(jack.z - hand.z, 0.0, hand.x - jack.x));
	vec3 up = cross(side, dir);
	vec3 out_dir = side * cos(UV.y) + up * sin(UV.y);
	float r = COIL * smoothstep(0.0, 0.03, k);
	vec3 wire = normalize(along / (turns * TAU) + (up * cos(UV.y) - side * sin(UV.y)) * r);
	NORMAL = out_dir * cos(UV2.x) + cross(wire, out_dir) * sin(UV2.x);
	VERTEX = at + out_dir * r + NORMAL * WIRE;
}
void fragment() {
	ALBEDO = vec3(0.020, 0.022, 0.025);
	ROUGHNESS = 0.4;
}
"""

const RACK_W := 0.56     ## Width of the panels in the rack.
const RACK_FACE := 0.295 ## How far forward they are.
const RACK_PX := 1800.0  ## Pixels per metre in the sheet of lettering for the rack.
const RACK_SHEET := Vector2i(1008, 3050)
const RACK_LIT := Vector2i(640, 872)  ## The sheet of things that glow.
const RACK_EXTRAS := 1.599  ## Where the odds and ends start on the sheet, in metres.
## Units in the rack: the height of the middle, how tall it is, how far down the
## sheet its lettering is (or -1), and its colour. Blank panels fill the gaps.
const RACK := {
	"top": [1.9510, 0.032, -1.0, Color("4a5156")],
	"exhaust": [1.8965, 0.067, -1.0, Color("4a5156")],
	"daq": [1.7255, 0.265, 0.0, Color("aeac9d")],
	"drives": [1.5210, 0.134, 0.265, Color("aeac9d")],
	"patch": [1.3240, 0.250, 0.399, Color("979e99")],
	"scope": [1.0440, 0.300, 0.649, Color("88939a")],
	"filler": [0.8640, 0.050, -1.0, Color("4a5156")],
	"synth": [0.7210, 0.225, 0.949, Color("979e99")],
	"notch": [0.4980, 0.210, 1.174, Color("a5a18c")],
	"amp": [0.2805, 0.215, 1.384, Color("979e99")],
	"vent": [0.1390, 0.058, -1.0, Color("4a5156")],
}
const RAIL_STEP := 0.0889   ## Two units of rail.
const DAQ_KEYS := Vector2(0.076, 0.078)  ## The top left key of the keypad. All these are from the middle.
const DAQ_LAMPS := 0.186   ## The column of lamps beside it.
const DAQ_CARDS := -0.068  ## The middle of the row of plug-in cards.
const CARD_STEP := 0.056
const DRIVE_SIZE := Vector2(0.148, 0.084)
const DRIVES := [-0.140, 0.022]
const DRIVE_Y := -0.010
const SCSI_X := 0.125  ## The socket on the drives for the cable from the card.
const DRIVE := Color("303336")
const JACK_ROWS := [0.068, 0.002]
const SCOPE_KNOBS := -0.191
const SYNTH_KEYS := -0.203
const NOTCH_LEFT := -0.172
const NOTCH_STEP := 0.1
const AMP_LEVELS := [6, 8, 4, 7]  ## Lamps lit on each channel of the amplifier.
const LAMPS := {"green": "5fe87c", "amber": "ffb04a", "red": "ff5a3c", "off": "1c3322"}

## True once every shader has been compiled and the room can be shown.
var warm := false
## The office chair. 0 faces the desk.
var chair: Node3D

var _glass: ShaderMaterial
var _fitting_mats: Array[ShaderMaterial] = []  ## The insides of the ceiling light that works.
## How far the bed has been made: 0 slept in, 1 with the pillows in place, 2 with the quilt too.
var bed_made := 0
var _bed: Node3D
var _pillows: Array[Dictionary] = []  ## Each with its shape, where it goes `from` and `to`, and the point it passes `over`.
var _cloths: Array[MeshInstance3D] = []  ## The sheets and the quilt.

## What the phone is doing: "ringing", "call" (you are holding the handset) or "idle".
var phone := "ringing":
	set(v):
		phone = v

## How strongly the signal beats right now, 0 to 1. The meters on the rack follow it.
var beat := 0.0

var _dish: Node3D       ## The tower of the big dish, which turns, and
var _dish_head: Node3D  ## the part that tips.
var _beyond: Node3D     ## The stairs, the roof, and the land that only shows from there. Hidden while the door is shut.
var _door: Node3D
var _door_part := 0.0   ## 0 shut, 1 open.
var _door_goal := 0.0
## How much your eyes are used to the dark outside, 0 to 1, whatever is lit in the room.
var outdoors := 0.0
var _seen_outdoors := 0.0
var _birch: StandardMaterial3D
var _printout: Node3D   ## The page that comes out of the printer.
var _phone_mat: StandardMaterial3D
var _handset: Node3D
var _lift := 0.0           ## 0 with the handset on the phone, 1 with it at your ear.
var _rest_cord: Node3D     ## The cord while the handset is on the phone.
var _cord: MeshInstance3D  ## The cord while you hold the handset.
var _cord_mat: ShaderMaterial
var _rang := -10.0  ## When it last rang.
var _leds: Array[Dictionary] = []
## Each of LIGHTS: whether it is `on`, how bright it is now (`level`), when it was last
## `flipped`, its `lights` with their full energy, and the things that glow (see _shine()).
var _lights := {}
var _rocker: Node3D
var _env: Environment
var _heights := Marshalls.base64_to_raw(Valley.GROUND)
var _woods := Marshalls.base64_to_raw(Valley.WOODS)
var sky := NightSky.new()  ## What is up there, and where.
var _moon: DirectionalLight3D
var _needles: Array[Node3D] = []
var _second_hand: Node3D
var _parts: Array[Part] = []
var _moving: Array[Node3D] = []  ## Merged separately, so they can turn.
var _mats := {}
var _plain := {}  ## The materials in _mats, to look them up by.
var _grains := {}
var _papers: Array[Dictionary] = []
var _blob: StandardMaterial3D
var _crease_noise := FastNoiseLite.new()  ## For rumpled cloth.
var _t := 0.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.seed = 1420
	_grains = {
		"plaster": Shapes.grain(0.07, 0.035),
		"speck": Shapes.grain(0.2, 0.35, 2),
		"carpet": Shapes.grain(0.3, 0.5, 2),
		"wood": Shapes.grain(0.02, 0.3),
	}
	for light in LIGHTS:
		_lights[light] = {"on": true, "level": 1.0, "flipped": -10.0, "lights": [], "glows": []}
	_blob = _flat(Color.WHITE)
	_blob.albedo_texture = Shapes.radial(Color(0, 0, 0, 0.62), Color(0, 0, 0, 0))
	_blob.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_beyond = Node3D.new()
	add_child(_beyond)
	_beyond.visible = false
	_moving.append(_beyond)
	_build_room()
	_build_outside()
	_build_desk()
	_build_monitor()
	_build_keyboard()
	_build_pc()
	_build_phone()
	_build_clutter()
	_build_chair()
	_build_rack()
	_build_cabinet()
	_build_bed()
	_build_night_stand()
	_build_walls()
	_build_stairs()
	_build_roof()
	_build_lights()
	_build_stair_lights()
	_merge()
	_settle_papers()
	_warm_up()


## For computers that can't keep up: the same room without shadows.
func lighten() -> void:
	for l: Light3D in find_children("*", "Light3D", true, false):
		l.shadow_enabled = false


## Turns one of LIGHTS on or off. Returns whether it is on now.
func flip(light: String) -> bool:
	var l: Dictionary = _lights[light]
	l.on = not l.on
	l.flipped = _t
	if light == "ceiling light":
		_rocker.rotation.x = 0.09 if l.on else -0.09
	return l.on


## How bright the ceiling light is, `t` seconds after it is switched on. The tube tries once
## before it catches: one dim flash, dark again, and then on. No faster: flicker can
## trigger seizures.
static func strike(t: float) -> float:
	if t < 0.6:
		return 0.45 if t > 0.15 and t < 0.24 else 0.0
	return lerpf(0.65, 1.0, smoothstep(0.6, STRIKE_SEC, t))


## Brings the lights to where they were switched. They are dimmed to nothing and not
## hidden, since other sets of lights need other shaders, and compiling those would freeze
## the game for a moment.
func _dim(delta: float) -> void:
	var changed := false
	for light in LIGHTS:
		var l: Dictionary = _lights[light]
		var level: float = move_toward(l.level, float(l.on), delta * 12.0)
		if light == "ceiling light" and l.on:
			level = strike(_t - l.flipped)
		if level == l.level:
			continue
		l.level = level
		changed = true
		for source: Array in l.lights:
			source[0].light_energy = source[1] * level
		for g: Dictionary in l.glows:
			g.mat.emission_energy_multiplier = g.energy * level
			g.mat.albedo_color = (g.off as Color).lerp(g.on, level)
	if not changed and outdoors == _seen_outdoors:
		return
	_seen_outdoors = outdoors
	sky.adapt(outdoors)
	var tube: float = _lights["ceiling light"].level
	var lamp: float = _lights["desk lamp"].level
	_glass.set_shader_parameter("tube", tube)
	for m in _fitting_mats:
		m.set_shader_parameter("level", tube)
	_glass.set_shader_parameter("lamp", lamp)
	var lit: float = tube * 0.7 + lamp * 0.15 + _lights["bed lamp"].level * 0.15
	lit *= 1.0 - outdoors
	_env.ambient_light_energy = lerpf(NIGHT_AMBIENT, 0.2, lit)
	# The landscape gets that light too. More moon makes up for it, as if your eyes adapt.
	_moon.light_energy = lerpf(1.2, 0.95, lit)


## Makes a glowing material go on and off with one of LIGHTS. `off` is its colour then.
func _shine(light: String, m: StandardMaterial3D, off: Color) -> StandardMaterial3D:
	_lights[light].glows.append({"mat": m, "energy": m.emission_energy_multiplier, "on": m.albedo_color, "off": off})
	return m


## Moves the next things on the bed towards their place: first the pillows, then the
## quilt. `part` goes from 0 to 1, when they are there.
func make_bed(part: float) -> void:
	if part >= 1.0:
		bed_made = mini(bed_made + 1, 2)
		part = 0.0
	_move_bed(part)


func _move_bed(part := 0.0) -> void:
	var pillows := clampf(bed_made + part, 0.0, 1.0)
	var quilt := clampf(bed_made + part - 1.0, 0.0, 1.0)
	for i in _pillows.size():
		# One after the other.
		var p := _pillows[i]
		var k := smoothstep(PILLOW_LANDS[i] - PILLOW_TAKES, PILLOW_LANDS[i], pillows)
		var from: Transform3D = p.from
		var to: Transform3D = p.to
		var at := from.origin.lerp(p.over, k).lerp((p.over as Vector3).lerp(to.origin, k), k)
		p.mesh.transform = Transform3D(Basis(from.basis.get_rotation_quaternion().slerp(to.basis.get_rotation_quaternion(), k)), at)
		p.mesh.set_blend_shape_value(0, k)
	for cloth in _cloths:
		cloth.set_blend_shape_value(0, smoothstep(0.0, 1.0, quilt))


## The phone's lamps go with one ring.
func ring() -> void:
	_rang = _t


## At your ear the handset is out of view, and only its cord is seen, going from the phone to you.
func _show_handset() -> void:
	_handset.visible = _lift < 1.0
	_rest_cord.visible = _lift == 0.0
	_cord.visible = _lift > 0.0
	# No shadow on the way: the lamps would redraw all of theirs in every frame.
	for part: GeometryInstance3D in _handset.find_children("*", "GeometryInstance3D", true, false):
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if _lift == 0.0 \
			else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Puts the handset on its way from the phone (0) to your ear (1). `eyes` is where you
## look from: your end of the cord follows you.
func hold_handset(eyes: Transform3D, lift: float) -> void:
	if lift != _lift:
		_lift = lift
		_show_handset()
	if lift == 0.0:
		_handset.transform = Transform3D.IDENTITY
		return
	var ph := (_handset.get_parent() as Node3D).transform
	# At your ear it is upright, with its back to the left and the mouthpiece a little forward.
	var down := Vector3(0.0, -0.94, -0.34)
	var held := eyes.basis * Basis(Vector3.LEFT.cross(down), Vector3.LEFT, down)
	var from := ph * HANDSET_AT
	var to := eyes * EAR + held * (HANDSET_AT - HANDSET_END)
	# Straight up off the phone first, and then to you.
	var over := from + Vector3(0.0, 0.3, 0.05)
	var turned := Basis(ph.basis.get_rotation_quaternion().slerp(held.get_rotation_quaternion(), smoothstep(0.1, 1.0, lift)))
	var at := from.lerp(over, lift).lerp(over.lerp(to, lift), lift)
	var placed := Transform3D(turned, at - turned * HANDSET_AT)
	_handset.transform = ph.affine_inverse() * placed
	var hand := placed * HANDSET_END
	# In your hand, the cord leaves the phone nearly flat and then rises to you.
	var bend := Vector3((CORD_JACK.x + hand.x) * 0.5, CORD_JACK.y + 0.10, (CORD_JACK.z + hand.z) * 0.5)
	_cord_mat.set_shader_parameter("hand", hand)
	_cord_mat.set_shader_parameter("bend", (ph * CORD_REST).lerp(bend, smoothstep(0.0, 0.5, lift)))


## What the monitor shows.
func show_on_screen(picture: Texture2D) -> void:
	_glass.set_shader_parameter("tex", picture)


## Turns the big dish to a place in the sky: right ascension in hours, declination in degrees.
func aim_dish(at: Vector2) -> void:
	_aim(_dish, _dish_head, at)


## Turns a telescope to a place in the sky: right ascension in hours and declination.
func _aim(tower: Node3D, head: Node3D, at: Vector2) -> void:
	var way := sky.place(at.x, at.y)
	tower.rotation.y = atan2(way.x, way.z)
	head.rotation.x = minf(acos(way.y), deg_to_rad(86.0))  # it can't look into the ground


## The page with the thread, `part` of the way out of the printer. At 0 only the blank edge
## of the paper shows, ready for what comes next.
func feed(part: float) -> void:
	_printout.position.y = lerpf(PAGE_EDGE - PAGE_OUT, 0.0, minf(part, 1.0))


## Opens the door to the stairs, or lets it fall shut.
func open_door(open: bool) -> void:
	_door_goal = float(open)
	if open:
		_beyond.visible = true


## Whether it is open, or on its way there.
func is_door_open() -> bool:
	return _door_goal > 0.0


## Whether it is open far enough to walk through.
func is_passable() -> bool:
	return is_door_open() and _door_part > 0.7


## Moves the door. `away` is whether you are on the other side of it. Returns true once, when
## it falls shut.
func tend_door(delta: float, away: bool) -> bool:
	var before := _door_part
	_door_part = move_toward(_door_part, _door_goal, delta / (DOOR_SEC if _door_goal else DOOR_SEC * 2.0))
	if _door_part != before:
		_door.rotation.y = -1.6 * smoothstep(0.0, 1.0, _door_part)
	_beyond.visible = away or _door_part > 0.0
	return _door_part == 0.0 and before > 0.0


## You have sat down for good: the phone is quiet and on its hook, and the monitor
## no longer shows anything by itself.
func leave_be() -> void:
	phone = "idle"
	outdoors = 0.0
	open_door(false)
	tend_door(INF, false)
	hold_handset(Transform3D.IDENTITY, 0.0)
	show_on_screen(null)


func set_glass_fade(v: float) -> void:
	_glass.set_shader_parameter("fade", v)


func _process(delta: float) -> void:
	_t += delta
	_dim(delta)
	# Its lamps flicker with each ring, and blink slowly during a call.
	var lit := fmod(_t, 0.9) < 0.45 if phone == "call" else phone == "ringing" and _t - _rang < 1.1 and fmod(_t - _rang, 0.18) < 0.11
	_phone_mat.emission_energy_multiplier = 1.4 if lit else 0.1
	for led in _leds:
		led.mat.emission_energy_multiplier = 1.0 if sin(_t * led.rate + led.phase) > -0.2 else 0.1
	# The meters jump with the signal.
	var level := maxf(0.15, beat)
	for i in _needles.size():
		var aim := lerpf(0.8, -0.6, level * (1.0 - i * 0.25)) + sin(_t * (5.0 + i)) * 0.03
		_needles[i].rotation.z = lerpf(_needles[i].rotation.z, aim, minf(1.0, delta * 9.0))
	_second_hand.rotation.z = -floorf(_t) * TAU / 60.0


# --- the room ---

func _build_room() -> void:
	var wall := _grained(Color("b3b196"), "plaster", 5.0)
	# The wall behind the desk, around a window 2.4 m wide.
	_box(Vector3(6.0, 1.36, 0.1), Vector3(0, 0.68, -0.8), wall, null, 0.0)
	_box(Vector3(6.0, 0.4, 0.1), Vector3(0, 2.5, -0.8), wall, null, 0.0)
	_box(Vector3(1.8, 0.94, 0.1), Vector3(-2.1, 1.83, -0.8), wall, null, 0.0)
	_box(Vector3(1.8, 0.94, 0.1), Vector3(2.1, 1.83, -0.8), wall, null, 0.0)
	_box(Vector3(0.1, 2.7, 6.0), Vector3(-2.65, 1.35, 2.0), wall, null, 0.0)
	_box(Vector3(0.1, 2.7, 6.0), Vector3(2.65, 1.35, 2.0), wall, null, 0.0)
	# The wall behind you, around the door. Its frame is 2 cm thick.
	var hole := DOOR + Vector2(0.04, 0.02)
	var side := DOOR_X - hole.x * 0.5 + 3.0
	_box(Vector3(side, 2.7, 0.1), Vector3(-3.0 + side * 0.5, 1.35, DOORWAY), wall, null, 0.0)
	side = 3.0 - DOOR_X - hole.x * 0.5
	_box(Vector3(side, 2.7, 0.1), Vector3(3.0 - side * 0.5, 1.35, DOORWAY), wall, null, 0.0)
	_box(Vector3(hole.x, 2.7 - hole.y, 0.1), Vector3(DOOR_X, (2.7 + hole.y) * 0.5, DOORWAY), wall, null, 0.0)

	_along_walls(_skirting(), 0.0, _mat(Color("6b6250"), 0.6))

	# The panes and the water stain: coloured per vertex, and see-through.
	var film := _flat(Color.WHITE)
	film.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_build_window(film)
	_build_blinds()
	_build_trunking()
	_build_carpet()
	var first := _parts.size()
	_build_ceiling(film)
	for i in range(first, _parts.size()):
		_parts[i].layers = OVERHEAD
	_build_radiator()


## Skirting: a board with a moulded top.
func _skirting() -> PackedVector2Array:
	var board := PackedVector2Array([Vector2(0.018, 0.0), Vector2(0.018, 0.07), Vector2(0.0145, 0.073)])
	board.append_array(Shapes.arc(Vector2(0.0145, 0.083), 0.007, -1.0, -2.0))
	board.append_array([Vector2(0.006, 0.089), Vector2(0.004, 0.094), Vector2(0.0, 0.096)])
	return board


## Runs a moulding along the wall behind the desk and both side walls.
func _along_walls(profile: PackedVector2Array, y: float, m: Material) -> void:
	_mesh(Shapes.moulding(profile, 5.2), m, Vector3(0, y, -0.75))
	for side in [-1.0, 1.0]:
		_mesh(Shapes.moulding(profile, 5.4), m, Vector3(side * 2.6, y, 1.95)).rotation.y = -side * PI * 0.5


## Four mouldings with mitred corners around an opening, facing +Z. The profile's y runs
## from the opening outwards.
func _frame(opening: Vector2, at: Vector3, profile: PackedVector2Array, m: Material, parent: Node3D = null) -> void:
	for i in 4:
		var across := opening.x if i % 2 == 0 else opening.y
		var out := Vector2.from_angle((i + 1) * PI * 0.5)
		var bar := _mesh(Shapes.moulding(profile, across, Vector2.ONE), m,
			at + Vector3(out.x * opening.x, out.y * opening.y, 0) * 0.5, parent)
		bar.rotation.z = i * PI * 0.5


func _build_window(film: Material) -> void:
	var trim := _mat(Color("6b6250"), 0.6)
	var paint := _mat(Color("8b8370"), 0.5)
	var seal := _mat(Color("2b2a26"), 0.6)
	var steel := _mat(Color("b9b6a8"), 0.3)
	# The lining of the opening, and the post in the middle.
	for x in [-1.2, 1.2]:
		_box(Vector3(0.022, 0.96, 0.12), Vector3(x, 1.83, -0.795), trim)
	_box(Vector3(2.4, 0.022, 0.12), Vector3(0, 2.302, -0.795), trim)
	_box(Vector3(0.03, 0.94, 0.09), Vector3(0, 1.83, -0.808), trim, null, 0.005)

	# Moulded casing on the wall: a bead by the opening, a hollow, and a raised back band.
	var casing := PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.008, 0.0)])
	casing.append_array(Shapes.arc(Vector2(0.008, 0.006), 0.006, -1.0, 1.0, 5))
	casing.append_array([Vector2(0.01, 0.014), Vector2(0.011, 0.03), Vector2(0.015, 0.044), Vector2(0.021, 0.052)])
	casing.append_array(Shapes.arc(Vector2(0.021, 0.056), 0.004, 0.0, 1.0, 3))
	casing.append_array([Vector2(0.023, 0.062), Vector2(0.023, 0.072), Vector2(0.019, 0.076), Vector2(0.0, 0.076)])
	_mesh(Shapes.moulding(casing, 2.384, Vector2.ONE), trim, Vector3(0, 2.292, -0.75))
	for side in [-1.0, 1.0]:
		var jamb := _mesh(Shapes.moulding(casing, 0.912, Vector2(0, 1) if side < 0 else Vector2(1, 0)), trim,
			Vector3(side * 1.192, 1.836, -0.75))
		jamb.rotation.z = -side * PI * 0.5

	# The sill, with a rounded nose, on a small moulding.
	var sill := PackedVector2Array([Vector2(-0.12, -0.03), Vector2(0.112, -0.03)])
	sill.append_array(Shapes.arc(Vector2(0.112, -0.015), 0.015, -1.0, 1.0, 8))
	sill.append(Vector2(-0.12, 0.0))
	_mesh(Shapes.moulding(sill, 2.62), trim, Vector3(0, 1.38, -0.7))
	var apron := PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.013, 0.0), Vector2(0.017, 0.004), Vector2(0.017, 0.036), Vector2(0.013, 0.04)])
	apron.append_array(Shapes.arc(Vector2(0.033, 0.04), 0.02, 2.0, 1.0))
	apron.append(Vector2(0.033, 0.063))
	_mesh(Shapes.moulding(apron, 2.54), trim, Vector3(0, 1.288, -0.75))

	# Two sashes: a rubber seal in the gap around each, and a sloping bead that holds the glass.
	var glass := Vector2(1.1, 0.87)
	var sash := PackedVector2Array([Vector2(0.0, 0.0125), Vector2(0.0, 0.031), Vector2(-0.002, 0.033), Vector2(-0.03, 0.033)])
	var bead := PackedVector2Array([Vector2(-0.03, 0.0), Vector2(-0.016, 0.0), Vector2(-0.0045, 0.009), Vector2(-0.0045, 0.0105)])
	var gap := PackedVector2Array([Vector2(-0.007, 0.009), Vector2(-0.007, 0.014)])
	for side in [-1.0, 1.0]:
		var at := Vector3(side * 0.6, 1.83, -0.78)
		_frame(glass, at, sash, paint)
		_frame(glass, at, bead, _mat(Color("7c7564"), 0.5))
		_frame(glass, at, gap, seal)
		_frame(glass, at, PackedVector2Array([Vector2(-0.012, 0.032), Vector2(-0.012, 0.038)]), seal)
		# The glass: the room is reflected very faintly, more so towards one corner.
		var pane := _quad(glass, at + Vector3(0, 0, -0.022), film)
		var sheen := PackedColorArray()
		for v: Vector3 in pane.arrays[Mesh.ARRAY_VERTEX]:
			var k := 0.5 + v.x / glass.x * 0.6 + v.y / glass.y * 0.4
			sheen.append(Color(0.62, 0.7, 0.66, 0.012 + 0.06 * k * k))
		pane.arrays[Mesh.ARRAY_COLOR] = sheen
		# A handle on the inner side of each, turned down: shut.
		var handle := at + Vector3(side * -0.5665, -0.02, 0)
		_mesh(Shapes.loft([[0.018, 0.074, 0.008, 0.005], [0.02, 0.076, 0.009, 0.0035], [0.02, 0.076, 0.009, 0.0]], true, false), steel, handle)
		for y in [-0.029, 0.029]:
			_cylinder(0.0028, 0.002, handle + Vector3(0, y, 0.005), _mat(Color("8d8a7e"), 0.3), null, -1.0, 8).rotation.x = PI * 0.5
		_mesh(Shapes.lathe([[0.0085, 0.0], [0.0085, 0.012], [0.0075, 0.02], [0.004, 0.022], [0.0, 0.022]], 16), steel, handle + Vector3(0, 0.004, 0.005)).rotation.x = PI * 0.5
		_mesh(Shapes.loft([[0.0085, 0.074, 0.0035, 0.027, -0.034], [0.0115, 0.077, 0.005, 0.025, -0.034], [0.0115, 0.077, 0.005, 0.019, -0.034], [0.009, 0.0745, 0.0038, 0.017, -0.034]]), steel, handle)


## A Venetian blind, pulled all the way up, so that you can see the sky: the slats lie stacked on the bottom rail.
func _build_blinds() -> void:
	var cream := _mat(BEIGE, 0.5)
	var shade := _mat(BEIGE_DARK, 0.5)
	var cord := _mat(PAPER)
	const Z := -0.727
	var rail := PackedVector2Array([Vector2(-0.024, -0.016), Vector2(0.02, -0.016), Vector2(0.024, -0.013), Vector2(0.024, 0.009),
		Vector2(0.02, 0.012), Vector2(0.018, 0.016), Vector2(-0.024, 0.016)])
	_mesh(Shapes.moulding(rail, 2.35), cream, Vector3(0, 2.274, Z))
	for x in [-1.172, 1.172]:
		_box(Vector3(0.01, 0.036, 0.051), Vector3(x, 2.274, Z), shade)

	# Each slat is thin sheet metal that arches a little from front to back.
	var slat := PackedVector2Array()
	for i in 5:
		var k := 1.0 - i * 0.5
		slat.append(Vector2(k * 0.0225, 0.0032 * (1.0 - k * k)))
	for i in 5:
		var k := i * 0.5 - 1.0
		slat.append(Vector2(k * 0.0225, 0.0032 * (1.0 - k * k) - 0.0011))
	slat.append(slat[0])
	var arrays := Shapes.moulding(slat, 2.34)
	var y := 2.246
	for i in 18:
		_mesh(arrays, shade if i % 2 else cream, Vector3((i * 7 % 5 - 2) * 0.0008, y, Z)).rotation.x = 0.04
		y -= 0.0018
	_mesh(Shapes.loft([[0.05, 0.012, 0.005, -1.17], [0.05, 0.012, 0.005, 1.17]]), cream, Vector3(0, y - 0.005, Z)).rotation.y = PI * 0.5

	# Ladder cords hold the slats.
	for x in [-0.98, -0.34, 0.34, 0.98]:
		for z in [-0.0245, 0.0252]:
			_box(Vector3(0.0022, 2.258 - y, 0.0016), Vector3(x, (2.258 + y) * 0.5, Z + z), cord, null, 0.0)
		_box(Vector3(0.014, 0.007, 0.003), Vector3(x, y - 0.005, Z + 0.025), shade)

	# The wand that tilts the slats, on the left, and the pull cords on the right.
	_box(Vector3(0.012, 0.014, 0.012), Vector3(-1.09, 2.258, Z + 0.028), shade)
	_mesh(Shapes.tube([Vector3(-1.09, 2.262, Z + 0.034), Vector3(-1.09, 2.246, Z + 0.038), Vector3(-1.09, 2.232, Z + 0.036)], 0.0014, 3, 5), _mat(Color("b9b6a8"), 0.3))
	_rod(Vector3(-1.09, 2.236, Z + 0.036), Vector3(-1.086, 1.72, Z + 0.034), 0.0035, _mat(Color("c9c6b4"), 0.3))
	_rod(Vector3(-1.086, 1.735, Z + 0.034), Vector3(-1.0855, 1.69, Z + 0.034), 0.005, _mat(Color("c9c6b4"), 0.3), null, 0.0042)
	_box(Vector3(0.02, 0.008, 0.006), Vector3(1.08, 2.262, Z + 0.026), shade)
	for d in [-0.004, 0.004]:
		_mesh(Shapes.tube([Vector3(1.08 + d, 2.264, Z + 0.029), Vector3(1.083 + d * 1.4, 1.95, Z + 0.036), Vector3(1.08, 1.6, Z + 0.036)], 0.0014, 5, 5), cord)
	_mesh(Shapes.lathe([[0.004, 0.0], [0.0085, 0.002], [0.0088, 0.008], [0.006, 0.026], [0.0035, 0.036], [0.0, 0.037]], 14), cream, Vector3(1.08, 1.566, Z + 0.036))


## Plastic cable trunking behind the desk, painted over with the wall, with sockets in
## it. It ends behind the cabinet and the rack.
func _build_trunking() -> void:
	const Y := 0.9
	var body := _mat(Color("8f8e76"), 0.6)
	var seam := _mat(Color("5e5b4d"), 0.6)
	var middle := Vector3(-0.15, Y, -0.75)
	const LONG := 3.9
	var half := PackedVector2Array([Vector2(0.03, 0.03), Vector2(0.03, 0.033), Vector2(0.036, 0.033), Vector2(0.036, 0.046), Vector2(0.032, 0.05), Vector2(0.0, 0.05)])
	var lid := PackedVector2Array([Vector2(0.03, -0.03), Vector2(0.038, -0.03), Vector2(0.041, -0.027), Vector2(0.041, 0.027), Vector2(0.038, 0.03), Vector2(0.03, 0.03)])
	var profile := PackedVector2Array()
	for i in half.size():
		var q := half[half.size() - 1 - i]
		profile.append(Vector2(q.x, -q.y))
	profile.append_array(lid.slice(1))
	profile.append_array(half.slice(1))
	_mesh(Shapes.moulding(profile, LONG), body, middle)
	for side in [-1.0, 1.0]:
		_box(Vector3(0.006, 0.104, 0.044), middle + Vector3(side * LONG * 0.5, 0, 0.022), body, null, 0.002)
	for y in [-0.0315, 0.0315]:
		_mesh(Shapes.moulding(PackedVector2Array([Vector2(0.0306, y - 0.0015), Vector2(0.0306, y + 0.0015)]), LONG), seam, middle)

	for x in [-0.6585, -0.5815, 0.6215, 0.6985]:
		_socket(Vector3(x, Y, -0.709), self)
	# A single one low on the wall, for the power strip under the desk.
	_box(Vector3(0.082, 0.078, 0.008), Vector3(0.62, 0.32, -0.746), _mat(Color("a7a28a"), 0.5), null, 0.002)
	_socket(Vector3(0.62, 0.32, -0.746), self)
	# Two network outlets beside the desk sockets, one with its shutter pushed in.
	var net := Vector3(0.792, Y, -0.709)
	_box(Vector3(0.074, 0.07, 0.008), net + Vector3(0, 0, 0.003), _mat(Color("bdb89f"), 0.5), null, 0.0025)
	for x in [-0.016, 0.016]:
		_box(Vector3(0.022, 0.024, 0.003), net + Vector3(x, -0.004, 0.0075), _mat(Color("a7a28a"), 0.5))
		_box(Vector3(0.014, 0.011, 0.001), net + Vector3(x, -0.005, 0.0092), _mat(BLACK, 0.6), null, 0.0)
	_box(Vector3(0.05, 0.008, 0.0012), net + Vector3(0, 0.022, 0.0075), _mat(PAPER), null, 0.0)
	# Something is plugged in; its lead drops behind the desk.
	var plug := Vector3(0.6985, Y, -0.6985)
	_mesh(Shapes.lathe([[0.0165, 0.0], [0.0175, 0.003], [0.017, 0.012], [0.012, 0.018], [0.0, 0.019]], 20), _mat(BLACK, 0.4), plug).rotation.x = PI * 0.5
	_mesh(Shapes.tube([plug + Vector3(0, -0.01, 0.012), plug + Vector3(0.001, -0.03, 0.012), plug + Vector3(0.006, -0.09, 0.006), plug + Vector3(-0.004, -0.26, 0.004)], 0.0035, 5), _mat(BLACK, 0.6))


## A square plate with a round socket sunk into a collar, facing +Z.
func _socket(at: Vector3, parent: Node3D) -> void:
	var plate := _mat(Color("bdb89f"), 0.5)
	_box(Vector3(0.074, 0.07, 0.008), at + Vector3(0, 0, 0.003), plate, parent, 0.0025)
	_mesh(Shapes.lathe([[0.0235, 0.0], [0.0235, 0.003], [0.0225, 0.004], [0.0205, 0.004], [0.019, 0.0006]], 24), plate, at + Vector3(0, 0, 0.007), parent).rotation.x = PI * 0.5
	_mesh(Shapes.lathe([[0.0195, 0.0], [0.0, 0.0]], 24), _mat(Color("8f8b77"), 0.5), at + Vector3(0, 0, 0.0078), parent).rotation.x = PI * 0.5
	for x in [-0.0075, 0.0075]:
		_cylinder(0.0024, 0.001, at + Vector3(x, 0, 0.0083), _mat(BLACK, 0.6), parent, -1.0, 8).rotation.x = PI * 0.5
	for y in [-0.0165, 0.0165]:
		_box(Vector3(0.005, 0.005, 0.0024), at + Vector3(0, y, 0.0088), _mat(Color("a4a6a6"), 0.25), parent, 0.0)


## Carpet tiles, laid with the nap turned a quarter from one to the next.
func _build_carpet() -> void:
	_box(Vector3(5.4, 0.1, 5.6), Vector3(0, -0.0525, 1.95), _mat(Color("252b32")), null, 0.0)
	var naps := [_grained(Color("56616d"), "carpet", 3.4), _grained(Color("525d69"), "carpet", 3.4)]
	naps[0].uv1_scale.x = 2.0
	naps[1].uv1_scale.z = 2.0
	var tile := Shapes.tile(Vector2(0.4975, 0.4975), 0.002)
	for i in 11:
		for j in 11:
			_mesh(tile, naps[(i + j) % 2], Vector3(-2.5 + i * 0.5, 0, -0.5 + j * 0.5))


## A suspended ceiling: mineral-fibre tiles that hang a little below a metal grid.
func _build_ceiling(film: Material) -> void:
	var metal := _mat(Color("b3b0a0"), 0.5)
	# The dark above the tiles, with openings for the light fittings.
	for r: Rect2 in [Rect2(-3.0, -1.0, 6.0, 1.9), Rect2(-3.0, 2.1, 6.0, 2.9), Rect2(-3.0, 0.9, 1.5, 1.2), Rect2(-0.9, 0.9, 1.8, 1.2), Rect2(1.5, 0.9, 1.5, 1.2)]:
		var mid := r.get_center()
		_box(Vector3(r.size.x, 0.1, r.size.y), Vector3(mid.x, 2.763, mid.y), _mat(Color("4b4a42")), null, 0.0)
	# Whole tiles in the middle, cut ones along the walls.
	var xs := [-2.6, -2.1, -1.5, -0.9, -0.3, 0.3, 0.9, 1.5, 2.1, 2.6]
	var zs := [-0.75, -0.3, 0.3, 0.9, 1.5, 2.1, 2.7, 3.3, 3.9, 4.65]
	for x in xs.slice(1, -1):
		_box(Vector3(0.024, 0.004, 5.4), Vector3(x, 2.7118, 1.95), metal, null, 0.0)
	for z in zs.slice(1, -1):
		# The one at 1.5 stops at the light fittings.
		for run in ([[-2.6, -1.5], [-0.9, 0.9], [1.5, 2.6]] if z == 1.5 else [[-2.6, 2.6]]):
			_box(Vector3(run[1] - run[0], 0.004, 0.024), Vector3((run[0] + run[1]) * 0.5, 2.7115, z), metal, null, 0.0)
	var fibre := _grained(Color("c9c6b4"), "speck", 4.5)
	# Where the light fittings and the vent take the place of tiles.
	var taken := [Vector2i(2, 3), Vector2i(2, 4), Vector2i(6, 3), Vector2i(6, 4), Vector2i(3, 1)]
	for i in xs.size() - 1:
		for j in zs.size() - 1:
			if Vector2i(i, j) in taken:
				continue
			var size := Vector2(xs[i + 1] - xs[i], zs[j + 1] - zs[j])
			_mesh(Shapes.tile(size - Vector2(0.03, 0.03), 0.007), fibre,
				Vector3(xs[i] + size.x * 0.5, 2.702, zs[j] + size.y * 0.5)).rotation.x = PI
	# An angle runs round the walls to carry the edges.
	_along_walls(PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.002, 0.0), Vector2(0.002, 0.018), Vector2(0.02, 0.018), Vector2(0.02, 0.022)]), 2.688, metal)

	_light_fitting(Vector3(1.2, 2.712, 1.5), true)
	_light_fitting(Vector3(-1.2, 2.712, 1.5), false)
	_water_stain(Vector3(-0.72, 2.7008, 0.385), film)

	# Air vent: a pressed frame with slanting blades over a dark duct.
	var vent := Node3D.new()
	add_child(vent)
	vent.position = Vector3(-0.6, 2.712, 0.0)
	vent.rotation.x = PI * 0.5
	var pressed := PackedVector2Array([Vector2(-0.001, 0.0), Vector2(0.012, 0.0), Vector2(0.018, 0.006), Vector2(0.018, 0.012), Vector2(0.012, 0.05), Vector2(0.01, 0.054), Vector2(0.0, 0.054)])
	_frame(Vector2(0.46, 0.46), Vector3.ZERO, pressed, _mat(Color("bdbaaa"), 0.5), vent)
	_quad(Vector2(0.47, 0.47), Vector3(0, 0, 0.0025), _mat(Color("191a19")), vent)
	for i in 13:
		_box(Vector3(0.46, 0.03, 0.0016), Vector3(0, -0.21 + i * 0.035, 0.009), _mat(Color("9d9a8b"), 0.5), vent, 0.0).rotation.x = 0.42
	for x in [-0.115, 0.115]:
		_box(Vector3(0.004, 0.46, 0.004), Vector3(x, 0, 0.0165), _mat(Color("bdbaaa"), 0.5), vent, 0.0)
	for x in [-0.255, 0.255]:
		_cylinder(0.005, 0.002, Vector3(x, 0, 0.0165), _mat(Color("8d8a7e"), 0.3), vent, -1.0, 10).rotation.x = PI * 0.5

	# A smoke detector, and a sprinkler head.
	var white := _mat(Color("d5d3c6"), 0.5)
	var alarm := _mesh(Shapes.lathe([[0.056, 0.0], [0.056, 0.01], [0.053, 0.013], [0.05, 0.013], [0.05, 0.017], [0.053, 0.0175],
		[0.051, 0.028], [0.043, 0.036], [0.024, 0.039], [0.022, 0.0375], [0.02, 0.039], [0.0, 0.04]], 24), white, Vector3(0.6, 2.702, 0.0))
	alarm.rotation.x = PI
	_mesh(Shapes.lathe([[0.0505, 0.0], [0.0505, 0.005]], 32), _mat(Color("3a3a36"), 0.6), Vector3(0.6, 2.6895, 0.0)).rotation.x = PI
	_box(Vector3(0.006, 0.003, 0.006), Vector3(0.6, 2.6645, 0.034), _mat(Color("b3261e"), 0.3))
	var brass := _mat(Color("a08a52"), 0.3)
	var head := Vector3(-1.8, 2.702, 0.0)
	_mesh(Shapes.lathe([[0.036, 0.0], [0.034, 0.004], [0.016, 0.007], [0.009, 0.007], [0.009, 0.02], [0.0, 0.021]], 24), white, head).rotation.x = PI
	for x in [-0.009, 0.009]:
		_rod(head + Vector3(x, -0.018, 0), head + Vector3(x * 0.5, -0.045, 0), 0.0018, brass)
	_rod(head + Vector3(0, -0.02, 0), head + Vector3(0, -0.044, 0), 0.0022, _mat(Color("b3261e"), 0.3))
	_cylinder(0.014, 0.002, head + Vector3(0, -0.046, 0), brass, null, -1.0, 16)


## A fluorescent fitting, set into the ceiling in place of two tiles: a white tray with a
## trough over each of two tubes, and an aluminium louvre flush with the tiles.
## In the working one only a single tube still burns.
func _light_fitting(at: Vector3, works: bool) -> void:
	const INSIDE := Vector2(0.54, 1.14)
	const DEEP := 0.115
	const BLADE := 0.045  # how tall the louvre is
	const CELLS := 8
	const TUBE_X := 0.135
	const TUBE_Z := -0.082
	const TUBE_LONG := 1.06
	var fit := Node3D.new()
	add_child(fit)
	fit.position = at
	fit.rotation.x = PI * 0.5  # x across, y along the tubes, z down

	var shader := Shader.new()
	shader.code = FITTING_SHADER
	var coats: Array[ShaderMaterial] = []
	for coat in [[Color("dcdbd0"), 0.06], [Color("c6c8c4"), 0.42]]:
		var m := ShaderMaterial.new()
		m.shader = shader
		m.set_shader_parameter("paint", coat[0])
		m.set_shader_parameter("gloss", coat[1])
		m.set_shader_parameter("middle", at)
		m.set_shader_parameter("tube_at", at + Vector3(-TUBE_X, -TUBE_Z, 0))
		m.set_shader_parameter("level", 1.0 if works else 0.0)
		m.set_shader_parameter("reach", TUBE_LONG * 0.5)
		m.set_shader_parameter("cell", INSIDE.y / CELLS)
		m.set_shader_parameter("blade_top", BLADE)
		m.set_shader_parameter("depth", DEEP)
		coats.append(m)
	if works:
		_fitting_mats = coats
	var enamel := coats[0]
	var metal := coats[1]

	# The sides, and the narrow rim that shows between the louvre and the grid.
	_frame(INSIDE, Vector3.ZERO, PackedVector2Array([Vector2(-DEEP, 0.0), Vector2(0.003, 0.0), Vector2(0.006, 0.003),
		Vector2(0.006, 0.014), Vector2(0.002, 0.017)]), enamel, fit)
	# A trough over each tube, with a ridge between them.
	var troughs := PackedVector2Array()
	for i in 49:
		var x := i / 48.0 * 2.0 - 1.0
		troughs.append(Vector2(-DEEP + 0.055 * pow(absf(absf(x) * 2.0 - 1.0), 2.2), x * INSIDE.x * 0.5))
	_mesh(Shapes.moulding(troughs, INSIDE.y), enamel, Vector3.ZERO, fit).rotation.z = PI * 0.5

	var dead := _mat(Color("b9bdb4"), 0.3)
	var glow := dead
	if works:
		glow = _glow(Color("e4f7e6"))
		glow.emission_energy_multiplier = 1.4
		_shine("ceiling light", glow, Color("a3a79e"))
	for side in [-1.0, 1.0]:
		var x: float = side * TUBE_X
		var lit: bool = works and side < 0.0
		_cylinder(0.013, TUBE_LONG, Vector3(x, 0, TUBE_Z), glow if lit else dead, fit, -1.0, 20)
		for end in [-1.0, 1.0]:
			if not lit:  # burnt dark at the ends
				_cylinder(0.0132, 0.05, Vector3(x, end * 0.505, TUBE_Z), _mat(Color("55564f"), 0.3), fit, -1.0, 20)
			_cylinder(0.0137, 0.018, Vector3(x, end * 0.537, TUBE_Z), _mat(Color("a4a6a6"), 0.25), fit, -1.0, 20)
			_box(Vector3(0.036, 0.022, 0.05), Vector3(x, end * 0.558, TUBE_Z), enamel, fit)

	# The louvre: blades that taper towards the bottom, and a spine.
	var blade := PackedVector2Array([Vector2(-BLADE, -0.005), Vector2(-0.028, -0.0034), Vector2(-0.012, -0.0022), Vector2(0.002, -0.0016),
		Vector2(0.002, 0.0016), Vector2(-0.012, 0.0022), Vector2(-0.028, 0.0034), Vector2(-BLADE, 0.005)])
	for i in range(1, CELLS):
		_mesh(Shapes.moulding(blade, INSIDE.x), metal, Vector3(0, (float(i) / CELLS - 0.5) * INSIDE.y, 0), fit)
	_mesh(Shapes.moulding(blade, INSIDE.y), metal, Vector3(0, 0, 0.0005), fit).rotation.z = PI * 0.5


## An old leak that spread from the edge of a tile: pale, with a tide line where it dried.
func _water_stain(at: Vector3, m: Material) -> void:
	const R := 0.15
	var stain := Shapes.lathe([[R, 0.0], [R * 0.93, 0.0], [R * 0.8, 0.0], [R * 0.55, 0.0], [0.0, 0.0]], 40)
	var verts: PackedVector3Array = stain[Mesh.ARRAY_VERTEX]
	var colors := PackedColorArray()
	for i in verts.size():
		var k := Vector2(verts[i].x, verts[i].z).length() / R
		var a := atan2(verts[i].z, verts[i].x)
		colors.append(Color(0.24, 0.18, 0.09, 0.0 if k > 0.98 else (0.3 if k > 0.9 else (0.11 if k > 0.6 else 0.15))))
		verts[i] *= 1.0 + 0.12 * sin(a * 2.0 + 0.6) + 0.06 * sin(a * 3.0) + 0.02 * sin(a * 7.0 + 1.0)
		verts[i].z = minf(verts[i].z, 0.055)  # it stops at the edge of the tile
	stain[Mesh.ARRAY_VERTEX] = verts
	stain[Mesh.ARRAY_COLOR] = colors
	_mesh(stain, m, at).rotation.x = PI


## A steel panel radiator under the window, with its valve and pipes.
func _build_radiator() -> void:
	var enamel := _mat(Color("b9b5a2"), 0.5)
	var shade := _mat(Color("8f8b7a"), 0.5)
	var chrome := _mat(Color("a4a6a6"), 0.25)
	var at := Vector3(-0.08, 0.33, -0.655)
	# Flutes are pressed into the panel, fading out towards the flat rim.
	var rows: Array[PackedVector3Array] = []
	for r in [[-0.21, -0.012, 0.0], [-0.206, -0.002, 0.0], [-0.178, 0.0, 0.0], [-0.16, 0.0, 1.0],
			[0.16, 0.0, 1.0], [0.178, 0.0, 0.0], [0.206, -0.002, 0.0], [0.21, -0.012, 0.0]]:
		var row := PackedVector3Array()
		for i in 18 * 4 + 1:
			var wave := 1.0 if i % 4 > 1 else 0.0
			row.append(Vector3(-0.48 + i / 72.0 * 0.96, float(r[1]) - 0.009 * wave * float(r[2]), r[0]))
		rows.append(row)
	_mesh(Shapes.grid(rows), enamel, at).rotation.x = PI * 0.5
	_box(Vector3(0.958, 0.41, 0.012), at + Vector3(0, 0, -0.056), shade)
	# Covers at the sides.
	for side in [-1.0, 1.0]:
		_box(Vector3(0.004, 0.4, 0.066), at + Vector3(side * 0.481, 0, -0.033), enamel, null, 0.0015)
	# Valve with a numbered head on the left, bleed screw on the right, pipes into the floor.
	for side in [-1.0, 1.0]:
		var x: float = at.x + side * 0.51
		_rod(Vector3(at.x + side * 0.48, 0.15, at.z - 0.03), Vector3(x, 0.15, at.z - 0.03), 0.009, chrome)
		_rod(Vector3(x, 0.0, at.z - 0.03), Vector3(x, 0.165, at.z - 0.03), 0.0075, enamel)
		_cylinder(0.013, 0.026, Vector3(x, 0.15, at.z - 0.03), chrome, null, -1.0, 6)
		_mesh(Shapes.lathe([[0.02, 0.0], [0.019, 0.004], [0.009, 0.006]], 16), enamel, Vector3(x, 0.0, at.z - 0.03))
	_mesh(Shapes.lathe([[0.012, 0.0], [0.017, 0.004], [0.019, 0.01], [0.019, 0.042], [0.016, 0.047], [0.0, 0.048]], 20), _mat(PAPER, 0.5), Vector3(at.x - 0.51, 0.165, at.z - 0.03))
	_cylinder(0.0194, 0.003, Vector3(at.x - 0.51, 0.18, at.z - 0.03), _mat(Color("4d4b44"), 0.6), null, -1.0, 20)
	_cylinder(0.006, 0.012, at + Vector3(0.49, 0.18, -0.03), chrome, null, -1.0, 6).rotation.z = PI * 0.5


## A cactus in a terracotta pot, on the window sill.
func _build_cactus() -> void:
	var at := Vector3(0.62, 1.38, -0.655)
	var clay := _mat(Color("a65a3a"))
	_mesh(Shapes.lathe([[0.04, 0.0], [0.05, 0.004], [0.053, 0.012], [0.051, 0.013], [0.048, 0.006], [0.0, 0.005]], 36), _mat(Color("8f4c31")), at)
	_mesh(Shapes.lathe([[0.03, 0.006], [0.031, 0.007], [0.0405, 0.051]], 36), clay, at)
	_mesh(Shapes.lathe([[0.0405, 0.0505], [0.0455, 0.051], [0.0465, 0.053], [0.0475, 0.068], [0.0465, 0.0705], [0.044, 0.0705], [0.0425, 0.069], [0.041, 0.058]], 36), _mat(Color("b06443")), at)
	_mesh(Shapes.lathe([[0.042, 0.061], [0.024, 0.0645], [0.0, 0.066]], 24), _mat(Color("3a2b20")), at)
	# Pebbles on the soil.
	var dice := RandomNumberGenerator.new()
	dice.seed = 9
	for i in 8:
		var a := i * 2.4
		var r := dice.randf_range(0.033, 0.0385)
		var stone := _ball(dice.randf_range(0.0022, 0.0038), at + Vector3(cos(a) * r, 0.0635, sin(a) * r),
			_mat([Color("8b8370"), Color("a99e82"), Color("6b6250")][i % 3]), null, 6)
		stone.scale.y = 0.7
	_ribbed(at + Vector3(-0.004, 0.06, -0.004), [[0.02, 0.0], [0.0265, 0.012], [0.0305, 0.034], [0.0315, 0.06], [0.0305, 0.086], [0.0265, 0.107], [0.0195, 0.122], [0.011, 0.13], [0.0, 0.131]], 11, 6, dice)
	_ribbed(at + Vector3(0.0265, 0.06, 0.012), [[0.007, 0.0], [0.0115, 0.006], [0.0135, 0.016], [0.0125, 0.026], [0.008, 0.034], [0.0, 0.037]], 8, 4, dice)
	# One flower, a little to the side of the crown.
	var bloom := at + Vector3(0.006, 0.187, 0.006)
	var out := Vector3(0.35, 1.0, 0.45).normalized()
	var side := out.cross(Vector3.RIGHT).normalized()
	for ring in [[11, 0.017, 0.75, Color("b0607a")], [8, 0.014, 0.35, Color("cc8a9a")]]:
		var petals := []
		for i in ring[0]:
			var way := side.rotated(out, i * TAU / ring[0] + ring[2])
			petals.append([bloom + way * 0.003, bloom + (way * ring[2] + out).normalized() * ring[1], 0.0034])
		_mesh(Shapes.spikes(petals), _mat(ring[3], 0.6))
	_ball(0.0028, bloom + out * 0.007, _mat(Color("d9b35a")), null, 8)


## The ribbed body of a cactus, from a list of [radius, height], with spines along the
## ribs. `detail` is the number of points round each rib.
func _ribbed(at: Vector3, profile: Array, ribs: int, detail: int, dice: RandomNumberGenerator) -> void:
	var rows: Array[PackedVector3Array] = []
	var steps := profile.size() * 2 - 1
	for j in steps:
		# Rounded off between the given points.
		var k := j / 2.0
		var i := mini(int(k), profile.size() - 2)
		var p := func(n: int) -> Vector2:
			var q: Array = profile[clampi(n, 0, profile.size() - 1)]
			return Vector2(q[0], q[1])
		var ring: Vector2 = (p.call(i) as Vector2).cubic_interpolate(p.call(i + 1), p.call(i - 1), p.call(i + 2), k - i)
		var row := PackedVector3Array()
		for s in ribs * detail + 1:
			var a := s * TAU / (ribs * detail)
			var r := maxf(ring.x, 0.0) * (0.8 + 0.2 * sqrt(absf(cos(a * ribs * 0.5))))
			row.append(Vector3(cos(a) * r, ring.y, sin(a) * r))
		rows.append(row)
	var body := Shapes.grid(rows)
	# Darker down in the grooves.
	var colors := PackedColorArray()
	for v: Vector3 in body[Mesh.ARRAY_VERTEX]:
		var crest := sqrt(absf(cos(atan2(v.z, v.x) * ribs * 0.5)))
		colors.append(Color("2f5236").lerp(Color("6f9a5c"), crest * 0.85))
	body[Mesh.ARRAY_COLOR] = colors
	_mesh(body, _mat(Color.WHITE, 0.6), at)

	var tufts := []
	var spines := []
	for rib in ribs:
		var a := rib * TAU / ribs
		for j in range(1, rows.size() - 1):
			if (j + rib) % 2:
				continue
			var spot := rows[j][rib * detail]
			var slope := rows[j + 1][rib * detail] - rows[j - 1][rib * detail]
			var out := slope.cross(Vector3(-sin(a), 0, cos(a))).normalized()
			if out.dot(Vector3(cos(a), 0.2, sin(a))) < 0.0:
				out = -out
			tufts.append([spot - out * 0.0004, spot + out * 0.0014, 0.0013])
			for s in 5:
				var lean := Vector3(-sin(a), 0, cos(a)) * cos(s * TAU / 5.0) + slope.normalized() * sin(s * TAU / 5.0)
				spines.append([spot, spot + (out + lean * dice.randf_range(0.7, 1.2)).normalized() * dice.randf_range(0.006, 0.0095), 0.00042])
	_mesh(Shapes.spikes(tufts), _mat(Color("d9d2b4")), at)
	_mesh(Shapes.spikes(spines), _mat(Color("cdbb8c")), at)


# --- beyond the window ---
# Ravnmoen, a plain above a fjord, on a scale of 2 : 5. The place is invented: tools/make_valley.py
# shapes it, and the view beyond it.

## Height of the ground.
func _field(x: float, z: float) -> float:
	var at := _bend(Vector3(x, 0, z))
	return EYES - Valley.EYES * SCALE + _ground_at(Skyline.on_map(at.x, at.z)) * SCALE \
		+ sin(x * 0.17 - z * 0.13 + 2.0) * 0.10 + sin(x * 0.31 + z * 0.23) * 0.06


## The height of a place at full size, in metres above the ground at the station. Smooth between the points.
func _ground_at(at: Vector2) -> float:
	var x := clampf(at.x / Valley.SPACE + Valley.GRID, 1.0, Valley.GRID * 2 - 1.0)
	var y := clampf(-at.y / Valley.SPACE + Valley.GRID, 1.0, Valley.GRID * 2 - 1.0)
	var i := roundi(x)
	var j := roundi(y)
	var u := x - i
	var v := y - j
	var across := [0.5 * (0.5 - u) * (0.5 - u), 0.75 - u * u, 0.5 * (0.5 + u) * (0.5 + u)]
	var down := [0.5 * (0.5 - v) * (0.5 - v), 0.75 - v * v, 0.5 * (0.5 + v) * (0.5 + v)]
	var sum := 0.0
	for k in 3:
		var row := (clampi(j + k - 1, 0, Valley.GRID * 2) * (Valley.GRID * 2 + 1) + i - 1) * 2
		sum += down[k] * (across[0] * _heights.decode_s16(row) + across[1] * _heights.decode_s16(row + 2) + across[2] * _heights.decode_s16(row + 4))
	return sum * 0.01


## Whether woods grow in a place.
func _is_wood(x: float, z: float) -> bool:
	var at := Skyline.on_map(x, z) / Valley.SPACE
	var i := clampi(roundi(at.x) + Valley.GRID, 0, Valley.GRID * 2)
	var j := clampi(roundi(-at.y) + Valley.GRID, 0, Valley.GRID * 2)
	return _woods[j * (Valley.GRID * 2 + 1) + i] > 0


## How far a place is outside the clearing, or less than 0 for inside it.
func _from_clearing(at: Vector2) -> float:
	var gap := INF
	# [from, to, how far it reaches to either side]
	for part in [[Vector2(2, -18), Vector2(-12, -52), 19.0], [Vector2(-12, -52), DISH_AT, 14.0], [DISH_AT, DISHES[0], 8.0], [DISH_AT, DISHES[1], 8.0], [DISHES[0], DISHES[0], 11.0], [DISHES[1], DISHES[1], 10.0]]:
		gap = minf(gap, at.distance_to(Geometry2D.get_closest_point_to_segment(at, part[0], part[1])) - part[2])
	return gap + 2.2 * sin(at.x * 0.23 + 1.0) + 1.8 * sin(at.y * 0.31 + at.x * 0.1)


func _build_outside() -> void:
	_build_sky()
	add_child(Skyline.new(sky))
	_build_ground()
	_plant_woods()
	_plant_behind()
	var first := _parts.size()
	_build_dish(DISH_AT, 4.6, true)
	_build_dish(DISHES[0], 3.0, false)
	_build_dish(DISHES[1], 2.6, false)
	_build_yard()
	for i in range(first, _parts.size()):
		_parts[i].layers = OUTSIDE

	# Moonlight, for the landscape only.
	var moon := DirectionalLight3D.new()
	_moon = moon
	moon.light_color = Color("b4cdea")
	moon.light_energy = 0.95
	moon.light_cull_mask = OUTSIDE | ONTOP
	moon.basis = Basis.looking_at(-sky.moon)
	add_child(moon)
	# The moon is on the far side of everything you see, so what faces you gets its light from the
	# rest of the sky.
	var rest := DirectionalLight3D.new()
	rest.light_color = Color("8fb0d8")
	rest.light_energy = 0.42
	rest.light_cull_mask = OUTSIDE | ONTOP
	rest.basis = Basis.looking_at(Vector3(0.45, -0.75, -0.6))
	add_child(rest)


func _build_sky() -> void:
	# The stars, the planets, the moon and the Milky Way.
	add_child(sky)
	var face := _drawn(Vector2i(96, 96), sky.draw_moon, false)
	face.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	face.render_priority = 1
	sky.hang_moon(face)
	_rng.state = 648950743191014450  # the rest of the room follows on from here

	# Thin clouds, made of blurred spots.
	var soft := _flat(Color.WHITE)
	soft.albedo_texture = Shapes.radial(Color.WHITE, Color(1, 1, 1, 0), 0.4)
	soft.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var dust := RandomNumberGenerator.new()
	dust.state = -7679215858106198982
	var moon_x := sky.moon.x / -sky.moon.z * SKY
	# [x, y, length, how many wisps]
	for bank in [[34, 23.5, 50, 9], [-14, 31.5, 36, 6], [-120, 30, 70, 11], [-196, 23, 60, 8], [96, 33, 70, 9], [-60, 20.5, 40, 6]]:
		for i in int(bank[3]):
			var k := dust.randf_range(-0.5, 0.5)
			var at := Vector3(bank[0] + k * bank[2], bank[1] + 11.0 + k * 1.5 + dust.randfn(0.0, 0.7), 11 - SKY + i * 0.02)
			var lit := exp(-absf(at.x - moon_x) / 38.0)
			_soft(soft, Vector2(bank[2] * dust.randf_range(0.3, 0.75), dust.randf_range(0.9, 2.4)), at,
				Color(0.3, 0.42, 0.52, 0.16).lerp(Color(0.72, 0.82, 0.88, 0.26), lit))
	var more := RandomNumberGenerator.new()
	more.seed = 14
	for bank in [[-330, 27, 70, 9], [-430, 21, 60, 8], [-500, 33, 60, 7], [270, 24, 60, 8], [370, 31, 70, 9], [460, 22, 50, 6]]:
		for i in int(bank[3]):
			var at := Vector3(bank[0] + more.randf_range(-0.5, 0.5) * bank[2], bank[1] + 11.0 + more.randfn(0.0, 0.8), 11 - SKY + i * 0.02)
			_soft(soft, Vector2(bank[2] * more.randf_range(0.3, 0.75), more.randf_range(0.9, 2.4)), at, Color(0.3, 0.42, 0.52, 0.16))


func _soft(m: Material, dims: Vector2, at: Vector3, c: Color, turn := 0.0) -> void:
	var spot := _quad(dims, _bend(at), m)
	spot.rotation = Vector3(0, -_bend_turn(at), turn)
	_paint(spot, c)


func _paint(part: Part, c: Color) -> void:
	var colors := PackedColorArray()
	colors.resize((part.arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size())
	colors.fill(c)
	part.arrays[Mesh.ARRAY_COLOR] = colors


## Everything outside is laid out as if the valley went straight on to both sides. Walking to
## the side of the room shows you a lot of that, at a steep angle. So beyond FLAT it is bent
## around the room, and what is there stays as far away as it is ahead.
static func _bend(at: Vector3) -> Vector3:
	var turn := _bend_turn(at)
	if turn == 0.0:
		return at
	var edge := FLAT.x if turn < 0.0 else FLAT.y
	var way := atan(edge) + turn
	var far := -at.z * sqrt(1.0 + edge * edge)
	return Vector3(sin(way) * far, at.y, -cos(way) * far)


## How far around that turns something, in radians: 0 for what is ahead.
static func _bend_turn(at: Vector3) -> float:
	if at.z > -1.0:
		return 0.0
	var line := at.x / -at.z
	var edge := clampf(line, FLAT.x, FLAT.y)
	return (line - edge) / (1.0 + edge * edge)


## Bends a mesh made by Shapes.terrain.
func _bent(arrays: Array) -> Array:
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	for i in verts.size():
		normals[i] = normals[i].rotated(Vector3.UP, -_bend_turn(verts[i]))
		verts[i] = _bend(verts[i])
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	return arrays


func _columns(from: float, to: float, count: int) -> PackedFloat32Array:
	var lines := PackedFloat32Array()
	for i in count + 1:
		lines.append(lerpf(from, to, float(i) / count))
	return lines


## Trees where woods grow, apart from the clearing: birch, which has dropped its leaves by now,
## with some planted spruce.
func _plant_woods() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 8
	var spruce: Array[Transform3D] = []
	var birch: Array[Vector4] = []
	for i in 5200:
		var d := sqrt(rng.randf_range(30.0 * 30.0, FIELD_FAR * FIELD_FAR))
		var spot := Vector2(d * rng.randf_range(FLAT.x - SIDE, FLAT.y + SIDE), -d)
		var tall := rng.randf_range(1.7, 3.2)
		var planted := sin(spot.x * 0.06 + 2.0) + sin(spot.y * 0.1 + spot.x * 0.03) > 1.55
		var edge := _from_clearing(spot)
		if edge < 0.0:
			continue
		if edge < 5.0:
			tall *= 0.65  # young ones along the edge
		var foot := _bend(_on_ground(spot, -0.1))
		if not _is_wood(foot.x, foot.z):
			continue
		# Those in front of the fjord have been cut, for the view.
		var line := spot.x / d
		if line > -0.34 and line < 0.55 and (foot.y + tall - EYES) / Vector2(foot.x, foot.z).length() > -0.062:
			continue
		if planted:
			_plant(spruce, foot, tall * 1.1, rng)
		else:
			birch.append(Vector4(foot.x, foot.y, foot.z, tall))
	for tree in TREES:
		var at := _on_ground(tree, -0.1)
		birch.append(Vector4(at.x, at.y, at.z, rng.randf_range(2.3, 3.2)))
	_grow(spruce, birch, rng, self)


## The same behind the station, where nothing has been cleared.
func _plant_behind() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	var spruce: Array[Transform3D] = []
	var birch: Array[Vector4] = []
	for i in 9000:
		var d := sqrt(rng.randf_range(26.0 * 26.0, FIELD_FAR * FIELD_FAR))
		var k := rng.randf_range(-BEHIND.x, BEHIND.y)
		var spot := Vector2(d * (k + (FLAT.x - SIDE if k < 0.0 else FLAT.y + SIDE)), -d)
		var tall := rng.randf_range(1.7, 3.2)
		var foot := _bend(_on_ground(spot, -0.1))
		if not _is_wood(foot.x, foot.z):
			continue
		if sin(foot.x * 0.06 + 2.0) + sin(foot.z * 0.1 + foot.x * 0.03) > 1.35:
			_plant(spruce, foot, tall * 1.1, rng)
		else:
			birch.append(Vector4(foot.x, foot.y, foot.z, tall))
	_grow(spruce, birch, rng, _beyond)


func _grow(spruce: Array[Transform3D], birch: Array[Vector4], rng: RandomNumberGenerator, parent: Node3D) -> void:
	var tiers := []
	for t in [[0.27, 0.06, 0.52, Color(0.6, 0.6, 0.6)], [0.21, 0.32, 0.76, Color(0.8, 0.8, 0.8)], [0.14, 0.58, 1.0, Color.WHITE]]:
		tiers.append([Shapes.crisp(Shapes.lathe([[t[0], t[1]], [0.0, t[2]]], 6)), Transform3D.IDENTITY, t[3]])
	_scatter(Shapes.join(tiers), spruce, Color("2c4f3a"), Color("41664a"), rng, parent)
	_plant_birches(birch, rng, parent)


## Birches, each given as its place and height. From here they are flat pictures that face the
## room, as their twigs are far thinner than a pixel.
func _plant_birches(trees: Array[Vector4], rng: RandomNumberGenerator, parent: Node3D) -> void:
	if not _birch:
		_birch = _drawn(BIRCH_SHEET, _draw_birches, false)
		_birch.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_birch.vertex_color_use_as_albedo = true
		_birch.vertex_color_is_srgb = true
		_birch.disable_fog = false
	# They are see-through, so those behind have to be drawn first.
	trees.sort_custom(func(a: Vector4, b: Vector4) -> bool: return a.x * a.x + a.z * a.z > b.x * b.x + b.z * b.z)
	var all := []
	for tree in trees:
		var at := Vector3(tree.x, tree.y, tree.z)
		var face := Basis(Vector3.UP, atan2(-at.x, -at.z))
		var quad := QuadMesh.new()
		quad.size = Vector2(tree.w * 0.9, tree.w)
		var arrays := quad.get_mesh_arrays()
		var kind := rng.randi() % BIRCHES
		var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
		var flip := rng.randf() < 0.5
		for i in uvs.size():
			uvs[i].x = (kind + (1.0 - uvs[i].x if flip else uvs[i].x)) / BIRCHES
		arrays[Mesh.ARRAY_TEX_UV] = uvs
		all.append([arrays, Transform3D(face, at + Vector3(0, tree.w * 0.5, 0)), Color.WHITE.darkened(rng.randf_range(0.0, 0.35))])
	var woods := MeshInstance3D.new()
	woods.mesh = Shapes.join(all)
	woods.material_override = _birch
	woods.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	woods.layers = OUTSIDE
	parent.add_child(woods)


## A row of bare birches in moonlight: pale stems, a haze of twigs, and the last yellow leaves.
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
		var reach := tall * (0.27 * sin(PI * pow(k, 0.8)) + 0.04) * rng.randf_range(0.7, 1.15)
		var way := Vector2(side * rng.randf_range(0.5, 0.8), -1.0).normalized()
		var tip := from + way * reach
		c.draw_line(from, tip, Color(0.33, 0.34, 0.37, 0.95), 2.0, true)
		for n in 7:
			var at := from.lerp(tip, 0.25 + n * 0.12)
			var end := at + way.rotated(rng.randf_range(-0.9, 0.9)) * reach * rng.randf_range(0.22, 0.42)
			c.draw_line(at, end, Color(0.30, 0.29, 0.32, 0.75), 1.3, true)
			# The finest twigs hang.
			c.draw_line(end, end + Vector2(rng.randf_range(-3, 3), rng.randf_range(4, 12)), Color(0.30, 0.28, 0.31, 0.5), 1.1, true)
			if leaves and rng.randf() < 0.16:
				c.draw_circle(end, rng.randf_range(1.2, 2.4), Color("8f8248"), true, -1.0, true)
	for i in 20:
		var k := i / 20.0
		c.draw_line(stem.call(k), stem.call(k + 0.05), Color("8796a0").lerp(Color("50535b"), k * k), lerpf(6.0, 1.2, k), true)
		if i % 3 == 1:
			c.draw_line(stem.call(k), stem.call(k) + Vector2(3, 0), Color("2f3238"), 1.6)


func _plant(spots: Array[Transform3D], at: Vector3, h: float, rng: RandomNumberGenerator) -> void:
	var wide := h * rng.randf_range(0.8, 1.15)
	spots.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU) * Basis.from_scale(Vector3(wide, h, wide)), at))


## Many copies of one mesh, each its own shade between two colours.
func _scatter(mesh: Mesh, spots: Array[Transform3D], from: Color, to: Color, rng: RandomNumberGenerator, parent: Node3D) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh
	mm.instance_count = spots.size()
	for i in spots.size():
		mm.set_instance_transform(i, spots[i])
		mm.set_instance_color(i, from.lerp(to, rng.randf()))
	var all := MultiMeshInstance3D.new()
	all.multimesh = mm
	all.material_override = _painted()
	all.layers = OUTSIDE
	parent.add_child(all)


## Landscape: coloured per vertex and lit only by the moon.
func _painted() -> StandardMaterial3D:
	var m := _mat(Color.WHITE, 1.0).duplicate() as StandardMaterial3D
	m.metallic_specular = 0.0
	return m


func _on_ground(at: Vector2, up := 0.0) -> Vector3:
	return Vector3(at.x, _field(at.x, at.y) + up, at.y)


## The ground nearby. What grows there is drawn on a sheet that follows the lines of sight, so the
## drawing is as sharp far away as it is nearby. There is one for what lies ahead, and one for
## each side. From the roof you also see what is behind the station and right below it.
func _build_ground() -> void:
	var depths := PackedFloat32Array()
	for j in 45:
		depths.append(1.0 / lerpf(1.0 / FIELD_FAR, 1.0 / FIELD_NEAR, pow(j / 44.0, 1.0 / 0.6)))
	var tint := FastNoiseLite.new()
	tint.seed = 3
	tint.frequency = 0.05
	var paint := func(at: Vector3, _up: Vector3) -> Color:
		var c := Color.WHITE.darkened(clampf(0.12 - tint.get_noise_2d(at.x, at.z * 1.6) * 0.45, 0.0, 0.4))
		return c.lerp(Color(0.40, 0.40, 0.44), 0.8 * smoothstep(-2.0, 4.0, _from_clearing(Vector2(at.x, at.z))))  # dead leaves under the trees
	var close := PackedFloat32Array([FIELD_NEAR + 0.5, 11.0, 9.5, 8.0, 6.5, 5.0, 3.0, 1.01])
	var left := FLAT.x - SIDE - BEHIND.x
	var right := FLAT.y + SIDE + BEHIND.y
	for part in [[FIELD_LINES, 80, FIELD_SHEET, _draw_clearing], [Vector2(FLAT.x - SIDE, SIDE), 36, FIELD_SHEET / Vector2i(2, 1), _draw_heath.bind(33)],
			[Vector2(FLAT.y, SIDE), 36, FIELD_SHEET / Vector2i(2, 1), _draw_heath.bind(34)],
			[Vector2(left, BEHIND.x), 80, FIELD_SHEET, _draw_heath.bind(35), _beyond], [Vector2(FLAT.y + SIDE, BEHIND.y), 80, FIELD_SHEET, _draw_heath.bind(36), _beyond],
			[Vector2(left, right - left), 160, FIELD_SHEET, _draw_heath.bind(37), _beyond, close]]:
		var lines: Vector2 = part[0]
		var sheet := _drawn(part[2], part[3])
		sheet.metallic_specular = 0.0
		sheet.texture_repeat = false
		sheet.uv1_scale = Vector3(1.0 / lines.y, 1, 1)
		sheet.uv1_offset = Vector3(-lines.x / lines.y, 0, 0)
		var far: PackedFloat32Array = part[5] if part.size() > 5 else depths
		var height := _field if part.size() < 6 else func(x: float, z: float) -> float: return _field(x, z) - 0.03  # just under the edge of the others
		_mesh(_bent(Shapes.terrain(_columns(lines.x, lines.x + lines.y, part[1]), far, height, paint)), sheet,
			Vector3.ZERO, part[4] if part.size() > 4 else self).layers = OUTSIDE


## A radio telescope with a dish of radius `r`. They all aim at the same spot in the sky.
## `fine` is for the big one near you: smoother, with a full frame, a railing and a lamp.
func _build_dish(at: Vector2, r: float, fine: bool) -> void:
	var white := _mat(Color("e6eaea"))
	var grey := _mat(Color("a9b2b6"))
	var dark := _mat(Color("6d787e"))
	var segs := 48 if fine else 24
	# Everything below is for a dish of radius 1.
	var tower := Node3D.new()
	add_child(tower)
	tower.position = _on_ground(at, -0.05)
	tower.scale = Vector3.ONE * r
	_mesh(Shapes.lathe([[0.46, -0.1], [0.46, 0.05], [0.43, 0.07], [0.0, 0.07]], segs), dark, Vector3.ZERO, tower)
	_mesh(Shapes.lathe([[0.3, 0.07], [0.3, 0.1], [0.21, 0.22], [0.18, 0.58], [0.25, 0.62], [0.25, 0.67], [0.0, 0.67]], segs), white, Vector3.ZERO, tower)
	# Two arms carry the axle that the dish tips on.
	for x in [-0.2, 0.2]:
		_box(Vector3(0.05, 0.1, 0.34), Vector3(x, 0.71, 0), grey, tower, 0.01)
		for z in [-0.15, 0.15]:
			_rod(Vector3(x, 0.72, z), Vector3(x, 1.1, 0), 0.032, white, tower)
		var hub := _cylinder(0.075, 0.09, Vector3(x, 1.1, 0), grey, tower, -1.0, 16)
		hub.rotation.z = PI * 0.5
	var head := Node3D.new()
	tower.add_child(head)
	head.position = Vector3(0, 1.1, 0)
	_aim(tower, head, Console.TARGET)
	var axle := _cylinder(0.04, 0.44, Vector3.ZERO, dark, head, -1.0, 10)
	axle.rotation.z = PI * 0.5
	_mesh(Shapes.lathe([[0.0, -0.06], [0.15, -0.06], [0.24, 0.1], [0.24, 0.16]], 20), grey, Vector3.ZERO, head)
	for x in [-0.09, 0.09]:
		_box(Vector3(0.05, 0.34, 0.07), Vector3(x, -0.2, -0.04), grey, head, 0.01)
	_box(Vector3(0.28, 0.13, 0.16), Vector3(0, -0.4, -0.04), dark, head, 0.02)

	# The bowl: panels in slightly different whites, with dark seams between the rings of them.
	var base := 0.16
	var curve := func(k: float) -> float: return base + k * k * 0.29
	var rings := [1.0, 0.8, 0.79, 0.58, 0.57, 0.34, 0.33, 0.12, 0.0]
	var bowl := Shapes.lathe(rings.map(func(k: float) -> Array: return [k, curve.call(k)]), segs)
	var tones := PackedColorArray()
	for k in rings.size() - 1:
		for i in segs:
			var c := Color("9aa3a6") if k % 2 else Color("f2f4f2").darkened(0.045 * ((i / 2 + k / 2) % 2) + 0.03 * ((i * 7 + k * 5) % 3) * 0.5)
			c = c.darkened(0.1 + 0.1 * cos(i * TAU / segs - 2.2))  # a little rounder than the moon alone makes it
			for v in 6:
				tones.append(c)
	bowl[Mesh.ARRAY_COLOR] = tones
	_mesh(bowl, _mat(Color.WHITE), Vector3.ZERO, head)
	_mesh(Shapes.lathe([[0.2, base - 0.01], [0.5, curve.call(0.5) - 0.03], [0.78, curve.call(0.78) - 0.03], [1.0, curve.call(1.0) - 0.03],
		[1.012, curve.call(1.0) - 0.025], [1.012, curve.call(1.0) + 0.004], [1.0, curve.call(1.0)]], segs), grey, Vector3.ZERO, head)
	# Behind it, a frame of ribs and rings.
	var ribs := 16 if fine else 8
	var spoke := func(i: int, k: float, y: float) -> Vector3:
		return Vector3(cos(i * TAU / ribs) * k, y, sin(i * TAU / ribs) * k)
	for i in ribs:
		var knee: Vector3 = spoke.call(i, 0.58, curve.call(0.58) - 0.19)
		_rod(spoke.call(i, 0.2, base - 0.12), knee, 0.011, white, head)
		_rod(knee, spoke.call(i, 0.95, curve.call(0.95) - 0.04), 0.011, white, head)
		if fine:
			_rod(knee, spoke.call(i, 0.58, curve.call(0.58) - 0.03), 0.009, white, head)
			_rod(knee, spoke.call(i + 1, 0.58, curve.call(0.58) - 0.19), 0.009, white, head)
	# Four legs hold the receiver where the bowl focuses.
	for i in 4:
		var a := (i + 0.5) * PI * 0.5
		_rod(Vector3(cos(a) * 0.6, curve.call(0.6), sin(a) * 0.6), Vector3(cos(a) * 0.06, 0.96, sin(a) * 0.06), 0.017, white, head)
	_cylinder(0.075, 0.12, Vector3(0, 0.98, 0), white, head, -1.0, 14)
	_mesh(Shapes.lathe([[0.0, 0.86], [0.05, 0.86], [0.1, 0.92]], 14), grey, Vector3.ZERO, head)
	_mesh(Shapes.lathe([[0.05, 0.16], [0.09, 0.2], [0.06, 0.36], [0.0, 0.36]], 14), grey, Vector3.ZERO, head)
	if fine:
		_dish = tower
		_dish_head = head
		_moving.append_array([tower, head])
		# The red lamp that warns aircraft, on top of the receiver. It blinks slowly.
		var red := _glow(RED)
		_ball(0.028, Vector3(0, 1.07, 0), red, head, 10)
		_leds.append({"mat": red, "rate": 1.6, "phase": 0.0})
		# A door and a small light window in the tower, and a railing round the platform.
		for d in [[0.07, 0.23, 0.13, 0.235], [0.05, 0.05, 0.47, 0.19]]:
			var side := Vector3(-0.42, 0, 0.9).normalized()
			_box(Vector3(d[0] * 1.3, d[1], 0.06), side * (d[3] - 0.005) + Vector3(0, d[2] + d[1] * 0.35, 0), dark, tower, 0.0).rotation.y = atan2(side.x, side.z)
		for i in 12:
			var p := Vector3(cos(i * TAU / 12) * 0.25, 0.67, sin(i * TAU / 12) * 0.25)
			var q := Vector3(cos((i + 1) * TAU / 12) * 0.25, 0.76, sin((i + 1) * TAU / 12) * 0.25)
			_rod(p, Vector3(p.x, 0.76, p.z), 0.006, white, tower)
			_rod(Vector3(p.x, 0.76, p.z), q, 0.006, white, tower)


## What stands around the big dish: the control building, a car, and a fence along the road.
func _build_yard() -> void:
	_build_hut()
	_build_car(Vector2(-27.3, -68.2), 0.62)
	var wood := _mat(Color("8b8574"))
	var last := Vector3.ZERO
	for i in 34:
		var k := i / 33.0
		var post := _on_ground(_road(k) + Vector2(-1.5, 0.4))
		_box(Vector3(0.09, 0.95, 0.09), post + Vector3(0, 0.3, 0), wood, null, 0.0)
		if i > 0:
			for y in [0.35, 0.62]:
				_rod(last + Vector3(0, y, 0), post + Vector3(0, y, 0), 0.022, wood)
		last = post


## The building the big dish is run from: painted boards on a course of blocks, under a
## pitched metal roof. The front faces you and the moon lights the gable on the right.
func _build_hut() -> void:
	var hut := Node3D.new()
	add_child(hut)
	hut.position = _on_ground(HUT_AT)
	hut.rotation.y = HUT_TURN
	var concrete := _mat(Color("8b8f89"))
	var trim := _mat(Color("d9dbd0"))
	var seam := _mat(Color("6f776f"))
	var metal := _mat(Color("a9b2b6"))
	var dark := _mat(Color("454f54"))
	var glow := _drawn(HUT_SHEET, _draw_hut_sheet, false)

	# Walls: blocks below and boards above, with a dark core that shows in the gaps. The top
	# board is in the shade of the roof.
	_box(Vector3(3.4, 0.8, 2.4), Vector3(0, -0.2, 0), concrete, hut, 0.02)
	_box(Vector3(3.14, 1.35, 2.14), Vector3(0, 0.875, 0), seam, hut, 0.0)
	for i in 9:
		var low := i < 2
		var tone := (Color("b3b6ab") if low else Color("dde1cf")).darkened(0.25 if i == 8 else [0.0, 0.06, 0.02, 0.09][i % 4])
		_box(Vector3(3.22 if low else 3.2, 0.128, 2.22 if low else 2.2), Vector3(0, 0.27 + i * 0.15, 0), _mat(tone), hut, 0.0)
	for x in [-1.6, 1.6]:
		for z in [-1.1, 1.1]:
			_box(Vector3(0.1, 1.35, 0.1), Vector3(x, 0.875, z), trim, hut, 0.0)
	for x in [-1.6, 1.6]:
		_gable(x, _mat(Color("d5dac8")), hut)
	for i in 3:
		_box(Vector3(0.02, 0.02, 1.62 - i * 0.54), Vector3(1.6, 1.7 + i * 0.15, 0), seam, hut, 0.0)
	_box(Vector3(0.05, 0.24, 0.3), Vector3(1.61, 1.79, 0), dark, hut, 0.0)
	for i in 3:
		_box(Vector3(0.05, 0.03, 0.28), Vector3(1.64, 1.72 + i * 0.07, 0), metal, hut, 0.0)

	# The roof: ribbed sheets, with boards under the edges, a gutter and a downpipe.
	for side in [1.0, -1.0]:
		var slope := Node3D.new()
		hut.add_child(slope)
		slope.position = Vector3(0, 1.82, side * 0.67)
		slope.rotation.x = side * 0.5133
		_box(Vector3(3.66, 0.05, 1.54), Vector3.ZERO, _mat(Color("55635f")), slope, 0.0)
		for i in 13:
			_box(Vector3(0.035, 0.035, 1.54), Vector3(-1.8 + i * 0.3, 0.04, 0), _mat(Color("6a7975")), slope, 0.0)
		for x in [-1.81, 1.81]:
			_box(Vector3(0.05, 0.13, 1.56), Vector3(x, -0.035, 0), trim, slope, 0.0)
	_box(Vector3(3.7, 0.05, 0.2), Vector3(0, 2.215, 0), _mat(Color("6a7975")), hut, 0.015)
	_box(Vector3(3.62, 0.1, 0.03), Vector3(0, 1.42, 1.3), trim, hut, 0.0)
	_rod(Vector3(-1.84, 1.44, 1.36), Vector3(1.84, 1.44, 1.36), 0.045, dark, hut)
	_mesh(Shapes.tube([Vector3(1.66, 1.42, 1.36), Vector3(1.66, 1.3, 1.3), Vector3(1.66, 1.2, 1.18), Vector3(1.66, 0.7, 1.18), Vector3(1.66, 0.16, 1.18), Vector3(1.7, 0.08, 1.28)], 0.032, 2, 5), dark, Vector3.ZERO, hut)

	# The lit window, and a dark one in the gable with the sky in it.
	_window(Vector2(1.16, 0.62), Vector3(-0.72, 0.98, 1.11), 0.0, Rect2(2, 2, 252, 140), 3, glow, hut)
	_window(Vector2(0.62, 0.52), Vector3(1.61, 1.03, -0.1), PI * 0.5, Rect2(30, 152, 84, 80), 2, glow, hut)

	# The door, up two steps, with a lamp over it.
	_box(Vector3(0.62, 1.12, 0.1), Vector3(0.75, 0.76, 1.11), trim, hut, 0.0)
	_box(Vector3(0.5, 1.02, 0.1), Vector3(0.75, 0.73, 1.16), _mat(Color("4a6a72")), hut, 0.0)
	_box(Vector3(0.36, 0.3, 0.05), Vector3(0.75, 0.42, 1.235), _mat(Color("5a7c84")), hut, 0.0)
	_pane(Vector2(0.24, 0.34), Vector3(0.75, 0.97, 1.265), Rect2(130, 152, 48, 66), glow, hut)
	_box(Vector3(0.09, 0.03, 0.04), Vector3(0.93, 0.7, 1.26), metal, hut, 0.0)
	_box(Vector3(0.9, 0.6, 0.55), Vector3(0.75, -0.1, 1.4), concrete, hut, 0.015)
	_box(Vector3(0.9, 0.5, 0.3), Vector3(0.75, -0.15, 1.8), _mat(Color("7d827c")), hut, 0.015)
	_box(Vector3(0.7, 0.012, 0.3), Vector3(0.75, 0.205, 1.42), dark, hut, 0.0)
	for z in [1.2, 1.64, 1.92]:
		_rod(Vector3(1.17, 0.0, z), Vector3(1.17, 0.68 if z < 1.7 else 0.55, z), 0.017, metal, hut)
	_rod(Vector3(1.17, 0.68, 1.16), Vector3(1.17, 0.68, 1.64), 0.02, metal, hut)
	_rod(Vector3(1.17, 0.68, 1.64), Vector3(1.17, 0.54, 1.95), 0.02, metal, hut)
	_box(Vector3(0.26, 0.05, 0.22), Vector3(0.75, 1.4, 1.2), dark, hut, 0.0)
	_pane(Vector2(0.18, 0.07), Vector3(0.75, 1.345, 1.26), Rect2(192, 152, 40, 20), glow, hut)

	# By the gable: a cooling unit for the receivers, and the electricity cabinet.
	_box(Vector3(0.34, 0.5, 0.62), Vector3(1.86, 0.4, -0.62), _mat(Color("c3c8c4")), hut, 0.02)
	_mesh(Shapes.lathe([[0.2, 0.0], [0.2, 0.09], [0.16, 0.09], [0.16, 0.05], [0.05, 0.05], [0.05, 0.1], [0.0, 0.1]], 16), dark, Vector3(1.86, 0.4, -0.32), hut).rotation.x = PI * 0.5
	for y in [0.24, 0.32, 0.4, 0.48, 0.56]:
		_box(Vector3(0.05, 0.025, 0.5), Vector3(2.05, y, -0.62), dark, hut, 0.0)
	_box(Vector3(0.36, 0.5, 0.5), Vector3(1.86, -0.05, 0.66), concrete, hut, 0.0)
	_box(Vector3(0.28, 0.62, 0.42), Vector3(1.86, 0.5, 0.66), _mat(Color("7f8f7d")), hut, 0.015)
	_box(Vector3(0.33, 0.03, 0.47), Vector3(1.86, 0.825, 0.66), _mat(Color("93a390")), hut, 0.0)
	_box(Vector3(0.12, 0.1, 0.05), Vector3(1.86, 0.63, 0.9), _mat(Color("d2b13c")), hut, 0.0)
	_box(Vector3(0.05, 0.54, 0.02), Vector3(2.02, 0.5, 0.66), dark, hut, 0.0)
	_rod(Vector3(1.74, 0.8, 0.83), Vector3(1.74, 1.4, 0.83), 0.02, dark, hut)

	# On the roof: a vent, and a mast with a wind gauge and a whip aerial.
	_cylinder(0.09, 0.4, Vector3(-0.95, 2.3, -0.12), metal, hut, -1.0, 12)
	_mesh(Shapes.lathe([[0.17, 0.0], [0.17, 0.03], [0.0, 0.12]], 12), dark, Vector3(-0.95, 2.5, -0.12), hut)
	_rod(Vector3(1.35, 1.9, -0.3), Vector3(1.35, 3.3, -0.3), 0.024, metal, hut)
	_rod(Vector3(1.35, 3.3, -0.3), Vector3(1.35, 4.0, -0.3), 0.012, metal, hut, 0.006)
	_rod(Vector3(1.12, 3.1, -0.3), Vector3(1.58, 3.1, -0.3), 0.014, metal, hut)
	for x in [1.12, 1.58]:
		_ball(0.05, Vector3(x, 3.16, -0.3), dark, hut, 6)
	_rod(Vector3(1.35, 2.75, -0.3), Vector3(0.7, 2.2, -0.05), 0.007, metal, hut)

	# A cable tray on short legs, round to the front of the tower.
	var route: Array[Vector2] = [HUT_AT + Vector2(-1.5, -0.5), Vector2(-26.7, -70.3), Vector2(-27.8, -71.2), Vector2(-28.4, -72.6), Vector2(-28.8, -74.2)]
	for i in route.size():
		var at := _on_ground(route[i], 0.62)
		_box(Vector3(0.08, 0.9, 0.08), at - Vector3(0, 0.45, 0), metal, null, 0.0)
		if i > 0:
			var last := _on_ground(route[i - 1], 0.62)
			_rod(last, at, 0.075, metal)
			_rod(last + Vector3(0, 0.09, 0), at + Vector3(0, 0.09, 0), 0.05, dark)


## The triangle of wall under the end of the roof.
func _gable(x: float, m: Material, parent: Node3D) -> void:
	var side := signf(x)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(x, 1.55, 1.1 * side), Vector3(x, 2.17, 0), Vector3(x, 1.55, -1.1 * side)])
	arrays[Mesh.ARRAY_NORMAL] = PackedVector3Array([Vector3(side, 0, 0), Vector3(side, 0, 0), Vector3(side, 0, 0)])
	_mesh(arrays, m, Vector3.ZERO, parent)


## An upright picture: the part of the hut's sheet inside `cut` (pixels).
func _pane(dims: Vector2, at: Vector3, cut: Rect2, m: Material, parent: Node3D) -> void:
	var pane := _quad(dims, at, m, parent)
	var uvs: PackedVector2Array = pane.arrays[Mesh.ARRAY_TEX_UV]
	for i in uvs.size():
		uvs[i] = (cut.position + uvs[i] * cut.size) / Vector2(HUT_SHEET)
	pane.arrays[Mesh.ARRAY_TEX_UV] = uvs


## Seen from some 70 m away, things closer together than about 5 cm would flicker. So the
## glass, frames and doors of the hut stand well clear of the walls.
func _window(dims: Vector2, at: Vector3, turn: float, cut: Rect2, lights: int, m: Material, parent: Node3D) -> void:
	var frame := Node3D.new()
	parent.add_child(frame)
	frame.position = at
	frame.rotation.y = turn
	var trim := _mat(Color("d9dbd0"))
	_pane(dims, Vector3(0, 0, 0.06), cut, m, frame)
	for y in [-0.5, 0.5]:
		_box(Vector3(dims.x + 0.14, 0.06, 0.14), Vector3(0, y * (dims.y + 0.06), 0.06), trim, frame, 0.0)
	for i in lights + 1:
		var edge := i == 0 or i == lights
		_box(Vector3(0.06 if edge else 0.035, dims.y, 0.14 if edge else 0.1), Vector3((float(i) / lights - 0.5) * (dims.x + (0.06 if edge else 0.0)), 0, 0.06), trim, frame, 0.0)
	_box(Vector3(dims.x + 0.22, 0.035, 0.2), Vector3(0, -dims.y * 0.5 - 0.07, 0.08), trim, frame, 0.0)


## What is seen in the hut's windows: the lit control room, the night sky in the dark glass,
## a frosted pane, and the lamp.
func _draw_hut_sheet(c: Control) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color("f2b566"))
	for i in 14:
		c.draw_rect(Rect2(0, 134 - i * 10, 256, 10), Color("d99a50").lerp(Color("ffd48c"), i / 13.0))
	c.draw_rect(Rect2(84, 26, 90, 5), Color("fff3cf"))
	# Racks with little lamps, someone's chart on the wall, and a desk with a screen and a lamp.
	for x in [8, 48]:
		c.draw_rect(Rect2(x, 40, 36, 104), Color("6b4a2c"))
		for i in 6:
			c.draw_rect(Rect2(x + 4, 46 + i * 15, 28, 11), Color("86603a"))
			c.draw_rect(Rect2(x + 7 + i * 7 % 18, 50 + i * 15, 4, 3), Color("ffe9a8"))
	c.draw_rect(Rect2(112, 46, 38, 30), Color("fbe3b4"))
	c.draw_polyline(PackedVector2Array([Vector2(116, 68), Vector2(126, 66), Vector2(131, 52), Vector2(136, 67), Vector2(146, 66)]), Color("8a5c34"), 2.0)
	c.draw_rect(Rect2(100, 112, 156, 32), Color("7a5532"))
	c.draw_rect(Rect2(116, 84, 38, 29), Color("5b4028"))
	c.draw_rect(Rect2(120, 88, 30, 20), Color("a9c79a"))
	c.draw_line(Vector2(206, 112), Vector2(214, 82), Color("5b4028"), 4.0)
	c.draw_line(Vector2(214, 82), Vector2(196, 74), Color("5b4028"), 4.0)
	c.draw_colored_polygon(PackedVector2Array([Vector2(200, 66), Vector2(182, 84), Vector2(206, 88)]), Color("5b4028"))
	c.draw_colored_polygon(PackedVector2Array([Vector2(184, 85), Vector2(204, 88), Vector2(214, 112), Vector2(170, 112)]), Color(1, 0.95, 0.78, 0.5))
	# The blind, pulled down a third.
	for i in 5:
		c.draw_rect(Rect2(0, i * 6, 256, 4), Color("c98f4c"))
	# Dark glass: the sky, hills, and a smear of moon.
	for i in 11:
		c.draw_rect(Rect2(0, 146 + i * 10, 120, 10), Color("4d6b80").lerp(Color("1c2f3d"), i / 10.0))
	c.draw_colored_polygon(PackedVector2Array([Vector2(0, 256), Vector2(0, 222), Vector2(34, 208), Vector2(66, 220), Vector2(94, 204), Vector2(120, 214), Vector2(120, 256)]), Color("172630"))
	for i in 4:
		c.draw_circle(Vector2(84, 176), 15 - i * 3, Color(0.8, 0.88, 0.92, 0.22), true, -1.0, true)
	c.draw_colored_polygon(PackedVector2Array([Vector2(14, 256), Vector2(40, 146), Vector2(54, 146), Vector2(28, 256)]), Color(0.7, 0.8, 0.88, 0.14))
	c.draw_rect(Rect2(124, 146, 60, 80), Color("d9a05a"))
	c.draw_rect(Rect2(124, 186, 60, 40), Color("b98346"))
	c.draw_rect(Rect2(186, 146, 52, 32), Color("ffdf9e"))


## Somebody's estate car. `turn` 0 has its nose towards you.
func _build_car(at: Vector2, turn: float) -> void:
	var car := Node3D.new()
	add_child(car)
	car.position = _on_ground(at)
	car.rotation.y = turn
	var paint := _mat(Color("8a4d45"))
	var glass := _mat(Color("3a4c5a"))
	var black := _mat(Color("2a2d2f"))
	# [width, height, corner, z, y of the middle]
	_mesh(Shapes.loft([[0.6, 0.13, 0.04, 0.92, 0.2], [0.68, 0.2, 0.05, 0.86, 0.225], [0.7, 0.25, 0.05, 0.4, 0.245], [0.7, 0.27, 0.05, -0.84, 0.255], [0.64, 0.2, 0.05, -0.9, 0.24]]), paint, Vector3.ZERO, car)
	_mesh(Shapes.loft([[0.62, 0.02, 0.009, 0.42, 0.37], [0.56, 0.2, 0.05, 0.12, 0.46], [0.56, 0.21, 0.05, -0.74, 0.465], [0.6, 0.02, 0.009, -0.87, 0.38]]), glass, Vector3.ZERO, car)
	_box(Vector3(0.5, 0.025, 0.88), Vector3(0, 0.572, -0.32), paint, car, 0.01)
	for x in [-1.0, 1.0]:
		for z in [0.1, -0.2, -0.5, -0.78]:
			_rod(Vector3(x * 0.335, 0.37, z + (0.2 if z > 0.0 else 0.0)), Vector3(x * 0.265, 0.565, z), 0.015, paint, car)
		_rod(Vector3(x * 0.21, 0.61, 0.0), Vector3(x * 0.21, 0.61, -0.68), 0.01, black, car)
		_box(Vector3(0.05, 0.04, 0.05), Vector3(x * 0.38, 0.4, 0.26), black, car, 0.0)
		_box(Vector3(0.012, 0.025, 1.5), Vector3(x * 0.352, 0.22, 0.0), black, car, 0.0)
		for z in [0.56, -0.56]:
			for part in [[0.13, 0.1, 0.0, black], [0.075, 0.104, 0.0, _mat(Color("a9b2b6"))]]:
				var wheel := _cylinder(part[0], part[1], Vector3(x * 0.305, 0.13, z), part[3], car, -1.0, 14)
				wheel.rotation.z = PI * 0.5
		_box(Vector3(0.14, 0.07, 0.08), Vector3(x * 0.22, 0.24, 0.91), _mat(Color("dfe5e2")), car, 0.0)
		_box(Vector3(0.08, 0.13, 0.02), Vector3(x * 0.27, 0.27, -0.9), _mat(Color("8f2f28")), car, 0.0)
	_box(Vector3(0.26, 0.06, 0.08), Vector3(0, 0.24, 0.92), black, car, 0.0)
	_box(Vector3(0.7, 0.05, 0.05), Vector3(0, 0.155, 0.92), black, car, 0.01)
	_box(Vector3(0.7, 0.05, 0.05), Vector3(0, 0.155, -0.91), black, car, 0.01)
	_box(Vector3(0.2, 0.045, 0.05), Vector3(0, 0.155, 0.98), _mat(Color("dcdac8")), car, 0.0)


## The gravel road, from below the window to the dish: k runs from 0 to 1.
func _road(k: float) -> Vector2:
	return Vector2(6, -24).bezier_interpolate(Vector2(2, -44), Vector2(-34, -44), DISH_AT + Vector2(2, 5), k)


## Where a place on the ground is on the sheet for the ground, in pixels.
func _on_sheet(at: Vector2, lines := FIELD_LINES, size := FIELD_SHEET) -> Vector2:
	var k := (1.0 / maxf(-at.y, 1.0) - 1.0 / FIELD_FAR) / (1.0 / FIELD_NEAR - 1.0 / FIELD_FAR)
	return Vector2((at.x / -at.y - lines.x) / lines.y, pow(clampf(k, 0.0, 1.0), 0.6)) * Vector2(size)


## An outline on the ground, given as [right, towards you] from the middle of the hut.
func _by_hut(corners: Array) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for p in corners:
		pts.append(HUT_AT + Vector2(p[0], p[1]).rotated(-HUT_TURN))
	return pts


func _patch(c: Control, outline: PackedVector2Array, color: Color, lines := FIELD_LINES) -> void:
	var pts := PackedVector2Array()
	for p in outline:
		pts.append(_on_sheet(p, lines, Vector2i(c.size)))
	if pts.is_empty() or Array(pts).all(func(p: Vector2) -> bool: return p.x < 0.0) or Array(pts).all(func(p: Vector2) -> bool: return p.x > c.size.x):
		return
	if not Geometry2D.triangulate_polygon(pts).is_empty():
		c.draw_colored_polygon(pts, color)


func _oval(at: Vector2, size: Vector2, turn := 0.0) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 20:
		pts.append(at + (Vector2.from_angle(i * TAU / 20.0) * size).rotated(turn))
	return pts


## Heath in October: faded grass, brown heather, and wetter spots where it is rust red or pale.
func _draw_heath(c: Control, which: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = which
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color("77744c"))
	var tones := [Color("8f8656"), Color("6a6546"), Color("a39662"), Color("7a5f45"), Color("5f6245"), Color("8a6f4a")]
	for i in 420:
		var at := Vector2(rng.randf(), pow(rng.randf(), 1.2)) * c.size
		var size := Vector2(rng.randf_range(30, 150), rng.randf_range(4, 13)) * (0.35 + 1.2 * at.y / c.size.y)
		var tone: Color = tones[rng.randi() % tones.size()]
		for k in 3:
			c.draw_colored_polygon(_oval(at, size * (1.0 - k * 0.22)), Color(tone, 0.13))
	for i in 1800:
		var at := Vector2(rng.randf(), pow(rng.randf(), 1.3)) * c.size
		var w := rng.randf_range(3, 16) * (0.4 + at.y / c.size.y)
		c.draw_line(at, at + Vector2(w, 0), Color(0.20, 0.18, 0.12, 0.20) if i % 3 else Color(0.90, 0.84, 0.62, 0.16), rng.randf_range(1, 2.5))


## The clearing: heath, the road, and the shadows of what stands there.
func _draw_clearing(c: Control) -> void:
	_draw_heath(c, 31)
	# The road, with grass between the wheel tracks.
	for lane in [[1.5, Color("6f8250")], [1.15, Color("a8a48e")], [0.3, Color("7f8a62")]]:
		var left := PackedVector2Array()
		var right := PackedVector2Array()
		for i in 41:
			var p := _road(i / 40.0)
			var side: Vector2 = (_road(i / 40.0 + 0.01) - p).orthogonal().normalized() * lane[0] * 0.5
			left.append(p - side)
			right.append(p + side)
		right.reverse()
		_patch(c, left + right, lane[1])
	_patch(c, _oval(DISH_AT + Vector2(2.5, 0.8), Vector2(6.5, 4.0)), Color("a19e88"))
	# Shadows fall away from the moon, and are long while it is low.
	var away := -Vector2(sky.moon.x, sky.moon.z).normalized()
	var stretch := 1.0 / tan(asin(sky.moon.y))
	for tree in TREES:
		_patch(c, _oval(tree + away * 1.4 * stretch, Vector2(1.4 * stretch, 0.35), away.angle()), Color(0.10, 0.11, 0.12, 0.18))
	_patch(c, _oval(DISH_AT + away * 3.0 * stretch, Vector2(3.0 * stretch, 3.2), away.angle()), Color(0.07, 0.10, 0.11, 0.3))
	# The building: gravel in front, its shadow, and warm light from the window.
	_patch(c, _oval(HUT_AT + Vector2(-0.8, 1.6), Vector2(4.6, 2.5)), Color("9a9782"))
	_patch(c, _oval(Vector2(-27.4, -68.2), Vector2(2.2, 2.0)), Color("9a9782"))
	_patch(c, _oval(HUT_AT + away * 0.9 * stretch, Vector2(1.0 * stretch, 2.2), away.angle()), Color(0.05, 0.14, 0.1, 0.5))
	for i in 3:
		_patch(c, _by_hut([[-1.8 - i * 0.08, -1.3], [1.8 + i * 0.35, -1.3], [1.8 + i * 0.35, 1.25 + i * 0.12], [-1.8 - i * 0.08, 1.25 + i * 0.12]]), Color(0.05, 0.1, 0.1, 0.28))
	for i in 5:
		var k := i / 4.0
		_patch(c, _by_hut([[-1.35, 1.1], [-0.1, 1.1], [0.35 - k * 0.4, 3.9 - k * 1.5], [-1.8 + k * 0.4, 3.9 - k * 1.5]]), Color(1.0, 0.66, 0.3, 0.2))
	_patch(c, _oval(Vector2(-27.45, -68.3), Vector2(1.15, 0.85), 0.5), Color(0.04, 0.08, 0.08, 0.55))


# --- the desk and what is on it ---

func _build_desk() -> void:
	# 1.1 m deep: a tube monitor needs that much to stand at a comfortable distance.
	# The laminate lies in a band of dark plastic that goes round the edge.
	var laminate := _grained(Color("966844"), "wood", 1.0)
	laminate.albedo_texture = Shapes.laminate()
	laminate.roughness = 0.5
	laminate.uv1_scale = Vector3(1 / 2.4, 1 / 1.2, 1 / 1.2)
	laminate.uv1_offset = Vector3(0.5, 0.5, 0.6)
	var steel := _mat(Color("605d52"), 0.5)
	var fold := _mat(Color("716d60"), 0.5)
	var chrome := _mat(Color("a4a6a6"), 0.25)
	var edge := _mat(Color("38281c"), 0.6)
	var flat := Vector3(-PI * 0.5, 0, 0)
	_mesh(Shapes.loft([[2.293, 1.105, 0.0165, 0.0], [2.293, 1.105, 0.0165, -0.004]], true, false), laminate, Vector3(0, TOP, -0.119)).rotation = flat
	_mesh(Shapes.loft([[2.293, 1.105, 0.0165, -0.0006], [2.297, 1.109, 0.0185, -0.0006], [2.300, 1.112, 0.020, -0.0028], [2.300, 1.112, 0.020, -0.0365],
		[2.296, 1.108, 0.018, -0.0395]], false), edge, Vector3(0, TOP, -0.119)).rotation = flat

	# Steel under it: a panel at each end, between two posts on levelling feet.
	for x: float in [-1.1, 1.1]:
		for z: float in [-0.6, 0.35]:
			_box(Vector3(0.05, 0.673, 0.05), Vector3(x, 0.3635, z), steel, null, 0.009)
			_mesh(Shapes.lathe([[0.021, 0.0], [0.021, 0.006], [0.017, 0.011], [0.006, 0.012]], 14), _mat(BLACK, 0.5), Vector3(x, 0, z))
			_cylinder(0.006, 0.02, Vector3(x, 0.02, z), chrome, null, -1.0, 10)
		_box(Vector3(0.026, 0.60, 0.91), Vector3(x, 0.375, -0.125), steel)
		_box(Vector3(0.042, 0.05, 0.91), Vector3(x, 0.075, -0.125), fold, null, 0.005)
		_box(Vector3(0.042, 0.04, 0.91), Vector3(x, 0.679, -0.125), fold, null, 0.005)
	# The rail under the front, and the modesty panel with its folded lower edge.
	_box(Vector3(1.735, 0.04, 0.022), Vector3(-0.2125, 0.679, 0.352), fold)
	_box(Vector3(2.15, 0.35, 0.014), Vector3(0, 0.525, -0.555), steel, null, 0.002)
	_box(Vector3(2.15, 0.014, 0.03), Vector3(0, 0.352, -0.545), fold, null, 0.003)
	for x: float in [-0.72, 0.0, 0.52]:
		_box(Vector3(0.05, 0.32, 0.012), Vector3(x, 0.525, -0.546), fold, null, 0.004)
		for y: float in [0.40, 0.65]:
			_mesh(Shapes.lathe([[0.006, 0.0], [0.005, 0.002], [0.0, 0.0026]], 10), chrome, Vector3(x, y, -0.540)).rotation.x = PI * 0.5
	_build_pedestal(steel, fold, chrome)
	_build_grommet()
	_build_bin()
	_build_power_strip()
	# Nothing casts a shadow right at the floor, so the feet get a soft one of their own.
	for s in [[-1.1, 0.35, 0.16, 0.16], [0.86, -0.12, 0.62, 1.16], [-0.82, 0.1, 0.36, 0.36], [0.25, -0.45, 0.48, 0.18], [0.0, 0.98, 0.86, 0.86]]:
		_shadow(Vector2(s[2], s[3]), Vector3(s[0], 0.0024 - TOP, s[1]))


## The drawers: a steel case with the fronts set back a little inside it.
func _build_pedestal(steel: Material, fold: Material, chrome: Material) -> void:
	var putty := _mat(Color("b6ab8c"), 0.5)
	var pale := _mat(Color("c2b89a"), 0.5)
	var dark := _mat(Color("24231f"))
	var sheet := _drawn(DRAWER_SHEET, _draw_drawer_sheet)
	_box(Vector3(0.36, 0.05, 0.88), Vector3(0.86, 0.025, -0.14), dark, null, 0.0)
	_box(Vector3(0.40, 0.64, 0.92), Vector3(0.86, 0.37, -0.13), dark, null, 0.0)
	for x: float in [-0.204, 0.204]:
		_box(Vector3(0.012, 0.65, 0.97), Vector3(0.86 + x, 0.37, -0.113), steel, null, 0.003)
	_box(Vector3(0.40, 0.012, 0.95), Vector3(0.86, 0.051, -0.105), steel, null, 0.003)
	_box(Vector3(0.40, 0.012, 0.95), Vector3(0.86, 0.689, -0.105), steel, null, 0.003)
	# A pressed panel in the side towards your knees.
	_box(Vector3(0.004, 0.53, 0.78), Vector3(0.6495, 0.37, -0.12), fold, null, 0.0015)
	var y := 0.6805
	for i in 3:
		var h: float = [0.148, 0.148, 0.312][i]
		y -= h * 0.5
		_mesh(Shapes.loft([[0.378, h - 0.010, 0.004, 0.0], [0.386, h - 0.002, 0.006, -0.006], [0.386, h - 0.002, 0.006, -0.024]], true, false),
			putty, Vector3(0.86, y, 0.367))
		var top := y + h * 0.5
		# A cup to pull it by, in a shallow pressing, and a card in a frame.
		_mesh(Shapes.loft([[0.128, 0.040, 0.010, 0.0012], [0.132, 0.044, 0.012, 0.0]], true, false), pale, Vector3(0.86, top - 0.093, 0.367))
		_mesh(_cup_pull(), _mat(Color("85867f"), 0.25), Vector3(0.86, top - 0.103, 0.368))
		_box(Vector3(0.076, 0.028, 0.004), Vector3(0.86, top - 0.036, 0.367), chrome, null, 0.0015)
		_card(Vector2(0.068, 0.020), Vector3(0.86, top - 0.036, 0.3702), 0.0, sheet, Rect2(0, i * 80, 272, 80))
		y -= h * 0.5 + 0.005
	# The lock, with its key left in.
	var lock := Vector3(1.012, 0.642, 0.367)
	_mesh(Shapes.lathe([[0.0125, 0.0], [0.0125, 0.002], [0.0105, 0.004], [0.008, 0.004], [0.008, 0.0032], [0.0, 0.0032]], 20), chrome, lock).rotation.x = PI * 0.5
	_box(Vector3(0.0022, 0.007, 0.012), lock + Vector3(0, 0, 0.009), chrome).rotation.z = 0.7
	_box(Vector3(0.0030, 0.019, 0.015), lock + Vector3(0, 0, 0.021), chrome, null, 0.0013).rotation.z = 0.7
	_card(Vector2(0.068, 0.034), Vector3(0.647, 0.60, 0.21), -PI * 0.5, sheet, Rect2(0, 240, 272, 136))


## Half a shell, open below.
func _cup_pull() -> Array:
	var rows: Array[PackedVector3Array] = []
	for j in 6:
		var a := j / 5.0 * PI * 0.55
		var row := PackedVector3Array()
		for i in 13:
			var k := sin((i / 6.0 - 1.0) * PI * 0.5)
			var bulge := pow(1.0 - pow(absf(k), 3.0), 0.5)
			row.append(Vector3(k * 0.053, cos(a) * 0.024 * bulge, sin(a) * 0.021 * bulge))
		rows.append(row)
	return Shapes.grid(rows)


## A card standing up, showing the part of a drawn sheet inside `cut`. It faces you, or
## to the side when turned by `yaw`.
func _card(dims: Vector2, at: Vector3, yaw: float, sheet: StandardMaterial3D, cut: Rect2) -> void:
	var stand := Node3D.new()
	add_child(stand)
	stand.position = at
	stand.rotation = Vector3(PI * 0.5, yaw, 0)
	_sticker(dims, Vector3.ZERO, sheet, cut, stand, DRAWER_SHEET)


## The hole in the desk behind the computer, where its cables go down.
func _build_grommet() -> void:
	var plastic := _mat(Color("2c231c"), 0.5)
	var at := Vector3(0.40, TOP, -0.50)
	_mesh(Shapes.lathe([[0.037, 0.0], [0.037, 0.0015], [0.0345, 0.0032], [0.030, 0.0032], [0.028, 0.0012]], 24), plastic, at)
	_mesh(Shapes.lathe([[0.029, 0.0011], [0.0, 0.0011]], 24), _mat(Color("0c0b0a")), at)
	# The lid covers all but a slot at the back.
	var lid := _mesh(Shapes.loft([[0.053, 0.036, 0.012, 0.0032], [0.055, 0.038, 0.013, 0.0014]], true, false), _mat(Color("3a3027"), 0.5), at + Vector3(0, 0, 0.0075))
	lid.rotation.x = -PI * 0.5
	for i in 2:
		_mesh(Shapes.tube([Vector3(0.10 + i * 0.05, 0.80, -0.55), Vector3(0.14 + i * 0.05, 0.775, -0.60), Vector3(0.25 + i * 0.03, TOP + 0.005, -0.605 + i * 0.02),
			Vector3(0.355 + i * 0.015, TOP + 0.006, -0.565 + i * 0.01), Vector3(0.394 + i * 0.012, TOP + 0.013, -0.527), Vector3(0.396 + i * 0.012, TOP - 0.01, -0.517)], 0.0036, 4, 5),
			_mat([BLACK, Color("8f8a7a")][i], 0.6))


## The cards on the three drawers, and below them the tag with the desk's number.
func _draw_drawer_sheet(c: Control) -> void:
	var font := c.get_theme_default_font()
	var ink := Color("27345a")
	c.draw_rect(Rect2(Vector2.ZERO, c.size), PAPER)
	for i in 3:
		c.draw_string(font, Vector2(0, 56 + i * 80), ["FORMS", "TAPE LOGS", "SKY CHARTS"][i], HORIZONTAL_ALIGNMENT_CENTER, 272, 42, ink)
	c.draw_rect(Rect2(0, 240, 272, 136), Color("a9aba6"))
	c.draw_rect(Rect2(8, 248, 256, 120), Color("4b4f50"), false, 3.0)
	c.draw_string(font, Vector2(0, 288), "R.R.O. PROPERTY", HORIZONTAL_ALIGNMENT_CENTER, 272, 23, Color("33373a"))
	c.draw_string(font, Vector2(0, 340), "No. 0417", HORIZONTAL_ALIGNMENT_CENTER, 272, 42, Color("33373a"))


## A waste bin with a rolled rim, and paper that was thrown at it.
func _build_bin() -> void:
	var tin := _mat(Color("3a4148"), 0.5)
	var at := Vector3(-0.82, 0, 0.1)
	_mesh(Shapes.lathe([[0.096, 0.0], [0.1, 0.004], [0.1, 0.012], [0.098, 0.016], [0.1245, 0.225], [0.1275, 0.228], [0.130, 0.272]], 36), tin, at)
	_mesh(Shapes.lathe([[0.130, 0.271], [0.1335, 0.272], [0.1355, 0.2755], [0.1345, 0.280], [0.131, 0.282], [0.1270, 0.2795], [0.1262, 0.272]], 36), _mat(Color("525a62"), 0.4), at)
	_mesh(Shapes.lathe([[0.1272, 0.276], [0.095, 0.01], [0.0, 0.01]], 36), _mat(Color("2a2f35"), 0.6), at)
	for i in 5:
		var out := Vector3(cos(i * 2.4), 0, sin(i * 2.4)) * (0.045 if i < 4 else 0.01)
		_crumple(at + out + Vector3(_rng.randf_range(-0.01, 0.01), 0.215 + i * 0.013, _rng.randf_range(-0.01, 0.01)), 0.043, i)
	_crumple(Vector3(-0.58, 0.033, 0.34), 0.037, 5)


## Sockets on the floor for the computer, the monitor, the phone and the lamp. One is free.
func _build_power_strip() -> void:
	var white := _mat(Color("c9c0a6"), 0.5)
	var grey := _mat(BEIGE_DARK, 0.5)
	var black := _mat(BLACK, 0.5)
	var hole := _mat(Color("0c0b0a"))
	var strip := Node3D.new()
	add_child(strip)
	strip.position = Vector3(0.25, 0, -0.45)
	var flat := Vector3(-PI * 0.5, 0, 0)
	_mesh(Shapes.loft([[0.352, 0.052, 0.010, 0.038], [0.358, 0.058, 0.012, 0.035], [0.362, 0.062, 0.013, 0.016]], true, false), white, Vector3.ZERO, strip).rotation = flat
	_mesh(Shapes.loft([[0.358, 0.058, 0.012, 0.016], [0.358, 0.058, 0.012, 0.0]], false, false), grey, Vector3.ZERO, strip).rotation = flat
	# The switch, tipped to "on".
	_box(Vector3(0.024, 0.003, 0.034), Vector3(-0.152, 0.0385, 0), black, strip, 0.001)
	_box(Vector3(0.017, 0.008, 0.027), Vector3(-0.152, 0.040, 0), _mat(Color("a23b32"), 0.4), strip, 0.0015).rotation.x = 0.14
	for i in 5:
		var x := -0.105 + i * 0.058
		_mesh(Shapes.lathe([[0.0245, 0.037], [0.0235, 0.0402], [0.020, 0.0385]], 18), grey, Vector3(x, 0, 0), strip)
		_mesh(Shapes.lathe([[0.0205, 0.0386], [0.0, 0.0386]], 14), hole, Vector3(x, 0, 0), strip)
		if i == 2:
			continue
		_mesh(Shapes.lathe([[0.0185, 0.0385], [0.0185, 0.048], [0.0155, 0.052], [0.0145, 0.066], [0.0075, 0.074], [0.0055, 0.086]], 14), black, Vector3(x, 0, 0), strip)
		# The cables gather behind the strip and go up together to the hole in the desk.
		var o := Vector3((i % 3 - 1) * 0.0085, 0, (i / 3) * 0.0085)
		_mesh(Shapes.tube([Vector3(0.25 + x, 0.082, -0.45), Vector3(0.25 + x, 0.125, -0.455), Vector3(lerpf(0.25 + x, 0.36, 0.55), 0.185 + i * 0.006, -0.49),
			Vector3(0.36, 0.27, -0.525) + o, Vector3(0.375, 0.45, -0.525) + o, Vector3(0.395, 0.62, -0.515) + o, Vector3(0.40, 0.705, -0.50) + o], 0.004, 4, 5), _mat(BLACK, 0.6))
	for p: Vector3 in [Vector3(0.3605, 0.285, -0.521), Vector3(0.379, 0.50, -0.519)]:
		_mesh(Shapes.loft([[0.029, 0.021, 0.008, 0.003], [0.029, 0.021, 0.008, -0.003]]), _mat(Color("c9c0a6"), 0.5), p).rotation = flat
	# Its own cable, to the socket in the wall.
	_mesh(Shapes.tube([Vector3(0.428, 0.018, -0.45), Vector3(0.475, 0.012, -0.45), Vector3(0.545, 0.0065, -0.49), Vector3(0.53, 0.0065, -0.60),
		Vector3(0.59, 0.03, -0.69), Vector3(0.62, 0.17, -0.708), Vector3(0.62, 0.285, -0.712)], 0.0045, 5, 5), _mat(BLACK, 0.6))
	_mesh(Shapes.loft([[0.030, 0.034, 0.012, 0.0], [0.036, 0.042, 0.014, -0.005], [0.036, 0.042, 0.014, -0.028]], true, false), black, Vector3(0.62, 0.305, -0.71))


func _build_monitor() -> void:
	var beige := _mat(BEIGE, 0.55)
	var dark := _mat(BEIGE_DARK, 0.6)
	var s := SCREEN_SIZE
	var m := Node3D.new()
	add_child(m)
	m.position = SCREEN_AT
	var line := _mat(Color("6d6552"))
	var ink := Color("5c5747")
	# A square cabinet: a soft dish round the glass, a flat front with crisp edges
	# whose chin bows down, narrow at the sides so that the speakers show beside the
	# glass during the game (see room.gd), then straight back before it narrows round the tube.
	var low := -0.008  # the front reaches further below the glass than above it
	_mesh(Shapes.loft([
		[s.x - 0.004, s.y - 0.004, 0.008, -0.004],
		[s.x + 0.004, s.y + 0.004, 0.009, 0.010],
		[s.x + 0.014, s.y + 0.014, 0.011, 0.022],
		[s.x + 0.030, s.y + 0.030, 0.015, 0.032],
		[s.x + 0.046, s.y + 0.046, 0.018, 0.037],
	], false, false, true), beige, Vector3.ZERO, m)
	_mesh(Shapes.loft([
		[s.x + 0.046, s.y + 0.046, 0.018, 0.037, 0.0, 0.0],
		[0.500, 0.460, 0.005, 0.037, low, 0.014],
		[0.506, 0.466, 0.007, 0.033, low, 0.014],
		[0.506, 0.466, 0.007, -0.070, low, 0.014],
		[0.496, 0.456, 0.006, -0.072, low, 0.012],
		[0.496, 0.456, 0.006, -0.077, low, 0.012],
		[0.500, 0.460, 0.007, -0.079, low, 0.012],
		[0.486, 0.446, 0.010, -0.120, low, 0.0],
		[0.470, 0.420, 0.012, -0.290, low, 0.0],
		[0.400, 0.310, 0.014, -0.365, low, 0.0],
		[0.400, 0.310, 0.014, -0.420, low, 0.0],
	], false), beige, Vector3.ZERO, m)
	# The seam between the front and the back shell, then vents over the top.
	_mesh(Shapes.loft([[0.498, 0.458, 0.006, -0.072, low, 0.012], [0.498, 0.458, 0.006, -0.077, low, 0.012]], false, false), line, Vector3.ZERO, m)
	for i in 11:
		var z := -0.135 - i * 0.0125
		var top := low + 0.223 - (-0.120 - z) * 0.0765
		for x in [-0.118, 0.118]:
			_box(Vector3(0.2, 0.003, 0.005), Vector3(x, top, z), line, m)

	# The speakers: a pod on each side, set back and turned outwards, with a
	# perforated metal grille over the whole front.
	var holes := _drawn(Vector2i(64, 64), _draw_grille)
	var face := Vector2(0.093, 0.362)
	for side in [-1.0, 1.0]:
		var pod := Node3D.new()
		m.add_child(pod)
		pod.position = Vector3(side * 0.272, -0.012, 0.0)
		pod.rotation.y = side * 0.28
		_mesh(Shapes.loft([[face.x - 0.001, face.y - 0.001, 0.003, -0.002], [face.x, face.y, 0.003, 0.0], [0.097, 0.366, 0.004, 0.0],
			[0.100, 0.369, 0.005, -0.003], [0.100, 0.369, 0.005, -0.075], [0.080, 0.340, 0.010, -0.115]], false), beige, Vector3.ZERO, pod)
		var grille := _quad(face, Vector3(0, 0, -0.001), holes, pod)
		var uvs: PackedVector2Array = grille.arrays[Mesh.ARRAY_TEX_UV]
		for i in uvs.size():
			uvs[i] *= (face / 0.0066).round()  # the drawing is one 6.6 mm tile
		grille.arrays[Mesh.ARRAY_TEX_UV] = uvs

	# On the chin: maker's mark, mode lights, picture buttons and power.
	_box(Vector3(0.017, 0.017, 0.002), Vector3(-0.193, -0.210, 0.0375), _mat(Color("4d5a78"), 0.35), m, 0.0005)
	_text("H", Vector3(-0.193, -0.210, 0.0388), 0.015, Color("e4e2d4"), m)
	_text("HELION", Vector3(-0.148, -0.2085, 0.0376), 0.016, ink, m)
	for i in 6:
		_box(Vector3(0.0036, 0.0036, 0.002), Vector3(-0.158 + i * 0.0115, -0.224, 0.0372), _mat(BLACK), m, 0.0)
	for i in 3:
		_round_button(Vector3(-0.074 + i * 0.022, -0.224, 0.037), 0.0066, beige, line, m)
	var power := Vector3(0.134, -0.222, 0.037)
	_round_button(power, 0.0125, beige, line, m)
	var ring := []
	for i in 13:
		var a := lerpf(0.6, TAU - 0.6, i / 12.0)
		ring.append(power + Vector3(sin(a) * 0.0042, cos(a) * 0.0042, 0.0042))
	_mesh(Shapes.tube(ring, 0.0005, 1, 4), dark, Vector3.ZERO, m)
	_box(Vector3(0.001, 0.005, 0.001), power + Vector3(0, 0.0032, 0.0042), dark, m, 0.0)
	_box(Vector3(0.006, 0.004, 0.003), Vector3(0.164, -0.222, 0.0375), _glow(GREEN), m)

	# The tilt-and-swivel stand: a ball joint in a collar, on a low round foot.
	var foot := Vector3(0, CASE_TOP - SCREEN_AT.y, -0.12)
	_mesh(Shapes.lathe([[0.150, 0.0], [0.153, 0.008], [0.146, 0.014], [0.102, 0.023], [0.092, 0.029], [0.090, 0.040],
		[0.0, 0.042]], 48), beige, foot, m)
	_mesh(Shapes.lathe([[0.076, 0.040], [0.105, 0.056], [0.135, 0.090]], 48), dark, foot, m)
	_shadow(Vector2(0.42, 0.40), Vector3(0, CASE_TOP - TOP, SCREEN_AT.z - 0.13))

	# A sticky note with the bearing, stuck to the corner of the bezel.
	var note := _quad(Vector2(0.05, 0.05), Vector3(-0.230, 0.194, 0.0405), _drawn(Vector2i(128, 128), _draw_note), m)
	note.rotation = Vector3(-0.1, 0, 0.07)

	var glass_mesh := PlaneMesh.new()
	glass_mesh.orientation = PlaneMesh.FACE_Z
	glass_mesh.size = s
	glass_mesh.subdivide_width = 16
	glass_mesh.subdivide_depth = 12
	var sh := Shader.new()
	sh.code = GLASS
	_glass = ShaderMaterial.new()
	_glass.shader = sh
	_mesh(glass_mesh.get_mesh_arrays(), _glass, Vector3.ZERO, m)
	_mesh(Shapes.tube([Vector3(0.05, -0.05, -0.418), Vector3(0.09, -0.16, -0.45), Vector3(0.12, -0.36, -0.46), Vector3(0.14, -0.6, -0.49)], 0.006),
		_mat(BLACK, 0.6), Vector3.ZERO, m)


func _build_keyboard() -> void:
	var kb := Node3D.new()
	add_child(kb)
	var tilt := deg_to_rad(4)  # on its flip-out feet
	kb.position = Vector3(-0.015, TOP + 0.105 * sin(tilt), KEYBOARD_Z)
	kb.rotation.x = tilt
	var pebble := _mat(Color("a5a192"), 0.6)  # greyer than it will look under the warm lamp
	var line := _mat(Color("6d6552"))
	_shadow(Vector2(0.64, 0.33), Vector3(-0.015, 0, KEYBOARD_Z))

	# The top shell, as cross-sections from back to front: a rim that slopes down
	# towards you, round a sunken deck that curves with the rows of keys.
	var depths := [-0.105, -0.105, -0.103, -0.08, -0.061, -0.060, -0.045, -0.03, -0.015, 0.0, 0.015, 0.03, 0.045, 0.06, 0.075,
		0.0855, 0.087, 0.101, 0.104, 0.105, 0.105]
	var rows: Array[PackedVector3Array] = []
	for k in depths.size():
		var z: float = depths[k]
		var rim := _rim_height(z)
		var deck := _deck_height(z) if z > -0.0605 and z < 0.086 else rim
		if k == 0 or k == depths.size() - 1:
			rim = 0.006
			deck = rim
		elif absf(z) > 0.1045:
			rim -= 0.002
			deck = rim
		var row := PackedVector3Array()
		for side in [-1.0, 1.0]:
			var half := [Vector2(0.246, 0.006), Vector2(0.246, minf(rim, _rim_height(z) - 0.002)), Vector2(0.244, rim),
				Vector2(0.228, rim), Vector2(0.2272, maxf(deck, rim - 0.0006)), Vector2(0.2235, deck)]
			if side > 0.0:
				half.reverse()
			for q in half:
				row.append(Vector3(q.x * side, q.y, z))
		rows.append(row)
	_mesh(Shapes.grid(rows), pebble, Vector3.ZERO, kb)
	# The bottom shell, under a dark seam that runs all the way round.
	_box(Vector3(0.488, 0.003, 0.206), Vector3(0, 0.0055, 0), line, kb, 0.0)
	_box(Vector3(0.491, 0.005, 0.209), Vector3(0, 0.0025, 0), pebble, kb, 0.0015)
	for x in [-0.2, 0.2]:
		_box(Vector3(0.03, 0.016, 0.006), Vector3(x, -0.006, -0.092), pebble, kb, 0.001)

	# The dark openings, and the keys that stand in them.
	var well := _mat(Color("2c2921"))
	for r in WELLS:
		var gap := 0.0011
		var strip: Array[PackedVector3Array] = []
		for i in 7:
			var z := lerpf(_key_z(r.position.y) - gap, _key_z(r.end.y) + gap, i / 6.0)
			var y := _deck_height(z) + 0.0004
			strip.append(PackedVector3Array([Vector3(KEY_LEFT + r.position.x * KEY - gap, y, z), Vector3(KEY_LEFT + r.end.x * KEY + gap, y, z)]))
		_mesh(Shapes.grid(strip), well, Vector3.ZERO, kb)
	var sheet := _drawn(KEY_SHEET, _draw_key_sheet)
	sheet.roughness = 0.6
	var caps := {}  # keys of the same size share a shape
	for key in _keys():
		var r: Rect2 = key.rect
		if key.legend == "Caps Lock":
			# Its cap stops short, with a low step beside it so you don't hit it by mistake.
			_key(Rect2(r.position + Vector2(1.2, 0), Vector2(0.55, 1)), 0.0045, sheet, caps, kb)
			r.size.x = 1.35
		_key(r, 0.0095, sheet, caps, kb)

	# The panel of lock lights, level with the function keys.
	var panel := Node3D.new()
	kb.add_child(panel)
	var panel_z := _key_z(LOCK_PANEL.get_center().y)
	panel.position = Vector3(KEY_LEFT + LOCK_PANEL.get_center().x * KEY, _deck_height(panel_z) + 0.0007, panel_z)
	panel.rotation.x = _deck_tilt(panel_z)
	_box(Vector3(LOCK_PANEL.size.x * KEY + 0.002, 0.0022, KEY + 0.002), Vector3.ZERO, well, panel, 0.0006)
	_sticker(LOCK_PANEL.size * KEY, Vector3(0, 0.0013, 0), sheet, Rect2(LOCK_PANEL.position * KEY_PX, LOCK_PANEL.size * KEY_PX), panel, KEY_SHEET)
	for i in 3:
		_box(Vector3(0.0058, 0.0012, 0.0022), Vector3((i - 1.5) * 1.333 * KEY + 0.0065, 0.0014, 0.0058),
			_glow(GREEN) if i == 0 else _mat(Color("37402f"), 0.35), panel, 0.0004)

	# The maker's badge: a pale oval on the rim, with slanted lettering.
	var badge := Node3D.new()
	kb.add_child(badge)
	badge.position = Vector3(-0.190, _rim_height(-0.083), -0.083)
	badge.rotation.x = atan(RIM_SLOPE)
	_mesh(Shapes.lathe([[1.0, 0.0], [1.0, 0.0004], [0.0, 0.0004]], 32), line, Vector3.ZERO, badge).scale = Vector3(0.0185, 1, 0.0098)
	_mesh(Shapes.lathe([[1.0, 0.0], [0.97, 0.0009], [0.0, 0.001]], 32), _mat(Color("c9c6ba"), 0.4), Vector3.ZERO, badge).scale = Vector3(0.0178, 1, 0.0091)
	var slanted := FontVariation.new()
	slanted.base_font = ThemeDB.fallback_font
	slanted.variation_transform = Transform2D(Vector2(1, 0.28), Vector2(0, 1), Vector2.ZERO)
	var maker := _text("HELION", Vector3(0, 0.0014, 0), 0.0082, Color("3b5a94"), badge)
	maker.font = slanted
	maker.rotation.x = -PI * 0.5

	# The cord leaves the back, coils along the desk and goes behind the computer.
	var back := KEYBOARD_Z - 0.105
	var cord := _mat(Color("b5ae9a"), 0.6)
	var lead := Vector3(-0.262, TOP + 0.0105, -0.175)
	var tail := Vector3(-0.272, TOP + 0.0105, -0.40)
	_mesh(Shapes.lathe([[0.0055, 0.0], [0.0045, 0.012], [0.0, 0.012]], 12), cord, Vector3(-0.125, TOP + 0.032, back + 0.001)).rotation.x = -PI * 0.5
	_mesh(Shapes.tube([Vector3(-0.125, TOP + 0.032, back), Vector3(-0.129, TOP + 0.020, back - 0.030), Vector3(-0.175, TOP + 0.004, back - 0.055),
		Vector3(-0.235, TOP + 0.004, back - 0.075), lead], 0.0026), cord)
	_mesh(Shapes.tube(Shapes.coil(lead, tail, 24, 0.0075, 0.0), 0.0026, 2, 6), cord)
	_mesh(Shapes.tube([tail, Vector3(-0.27, TOP + 0.005, -0.46), Vector3(-0.2, TOP + 0.004, -0.56), Vector3(-0.1, TOP + 0.02, -0.6)], 0.0026), cord)

	_build_mouse()


func _build_mouse() -> void:
	# The mat: cloth on a slab of dark rubber, so its edge shows two layers.
	var mat := Vector3(0.42, TOP, 0.16)
	_mesh(Shapes.loft([[0.2300, 0.200, 0.010, 0.0034], [0.2310, 0.201, 0.010, 0.0028], [0.2310, 0.201, 0.010, 0.0004]], true, false),
		_mat(Color("1f2226")), mat).rotation.x = -PI * 0.5
	_mesh(Shapes.loft([[0.2285, 0.1985, 0.0095, 0.0054], [0.2295, 0.1995, 0.010, 0.0048], [0.2295, 0.1995, 0.010, 0.0034]], true, false),
		_grained(Color("2c4a66"), "carpet", 5.0), mat).rotation.x = -PI * 0.5
	var mouse := Node3D.new()
	add_child(mouse)
	mouse.position = Vector3(0.41, TOP + 0.0056, 0.17)
	mouse.rotation.y = -0.15
	var beige := _mat(BEIGE, 0.5)
	var seam := _mat(Color("6d6552"))
	# The base is a shade darker, with a groove where the two halves of the shell meet.
	_mesh(Shapes.loft([[0.0585, 0.1045, 0.024, 0.0115], [0.0590, 0.105, 0.024, 0.0095], [0.0575, 0.1035, 0.024, 0.0]], false, false),
		_mat(BEIGE_DARK, 0.5), Vector3.ZERO, mouse).rotation.x = -PI * 0.5
	_mesh(Shapes.loft([[0.0575, 0.1035, 0.024, 0.0125], [0.0575, 0.1035, 0.024, 0.0105]], false, false), seam, Vector3.ZERO, mouse).rotation.x = -PI * 0.5
	_mesh(Shapes.loft([[0.0300, 0.070, 0.012, 0.0355, -0.003], [0.0420, 0.084, 0.017, 0.0348, -0.002], [0.0510, 0.094, 0.021, 0.0320, -0.001],
		[0.0565, 0.101, 0.0235, 0.0265], [0.0595, 0.105, 0.0245, 0.0190], [0.0600, 0.106, 0.0245, 0.0122]], true, true, true),
		beige, Vector3.ZERO, mouse).rotation.x = -PI * 0.5
	# The gaps around the buttons follow the shell down over its front and sides.
	_mesh(Shapes.tube([Vector3(0, 0.0353, -0.005), Vector3(0, 0.0353, -0.031), Vector3(0, 0.0345, -0.040), Vector3(0, 0.0318, -0.0460), Vector3(0, 0.0265, -0.0505),
		Vector3(0, 0.0190, -0.0525), Vector3(0, 0.0130, -0.0530)], 0.0007, 2, 4), seam, Vector3.ZERO, mouse)
	_mesh(Shapes.tube([Vector3(-0.0298, 0.0190, -0.005), Vector3(-0.0283, 0.0265, -0.005), Vector3(-0.0255, 0.0320, -0.005), Vector3(-0.0210, 0.0346, -0.005), Vector3(-0.0150, 0.0353, -0.005),
		Vector3(0.0150, 0.0353, -0.005), Vector3(0.0210, 0.0346, -0.005), Vector3(0.0255, 0.0320, -0.005), Vector3(0.0283, 0.0265, -0.005), Vector3(0.0298, 0.0190, -0.005)], 0.0007, 2, 4),
		seam, Vector3.ZERO, mouse)
	# The cord leaves through a ribbed sleeve, which keeps it from breaking.
	var sleeve := []
	for i in 5:
		sleeve.append_array([[0.0040 - i * 0.0003, i * 0.0032], [0.0040 - i * 0.0003, i * 0.0032 + 0.0022], [0.0030 - i * 0.0002, i * 0.0032 + 0.0024], [0.0030 - i * 0.0002, i * 0.0032 + 0.0032]])
	_mesh(Shapes.turned(sleeve, 12), _mat(BEIGE_DARK, 0.5), Vector3(0, 0.0115, -0.0515), mouse).rotation.x = -PI * 0.5
	var exit := mouse.transform * Vector3(0, 0.0115, -0.062)
	_mesh(Shapes.tube([exit, mouse.transform * Vector3(0, 0.0100, -0.075), Vector3(0.432, TOP + 0.0092, 0.075), Vector3(0.424, TOP + 0.0052, 0.035), Vector3(0.36, TOP + 0.003, -0.02),
		Vector3(0.36, TOP + 0.003, -0.3), Vector3(0.2, TOP + 0.003, -0.61)], 0.0026, 8, 8), _mat(BEIGE_DARK, 0.5))
	_shadow(Vector2(0.11, 0.15), Vector3(0.41, 0.0052, 0.17))
	_shadow(Vector2(0.27, 0.24), mat - Vector3(0, TOP, 0))


## Height of the keyboard's rim, `z` in front of its middle.
func _rim_height(z: float) -> float:
	return 0.0325 - z * RIM_SLOPE


## Height of the hollow deck that the keys stand on.
func _deck_height(z: float) -> float:
	var k := (z - 0.0135) / 0.0735
	return _rim_height(z) - 0.0022 - 0.0045 * (1.0 - k * k)


## How far the deck leans towards you.
func _deck_tilt(z: float) -> float:
	return atan2(_deck_height(z - 0.001) - _deck_height(z + 0.001), 0.002)


## How far in front of the keyboard's middle a row of keys starts.
func _key_z(row: float) -> float:
	return -0.0520 + row * KEY


## Every key in KEYS by itself, with its place in key widths.
func _keys() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for run in KEYS:
		var x: float = run[0]
		for k in run[3]:
			var full: Array = k if k is Array else [k, 1]
			var dims := Vector2(full[1], full[2] if full.size() > 2 else 1)
			out.append({"rect": Rect2(Vector2(x, run[1]), dims), "grey": run[2], "legend": full[0]})
			x += dims.x
	return out


func _key(r: Rect2, height: float, sheet: Material, caps: Dictionary, kb: Node3D) -> void:
	var shape := [r.size, height]
	if not caps.has(shape):
		var base := r.size * KEY - Vector2(0.0009, 0.0009)
		var face := base - (Vector2(0.0050, 0.0044) if height > 0.006 else Vector2(0.0014, 0.0030))
		caps[shape] = Shapes.keycap(base, face, Vector2(0, -0.0012), height, -0.0008 if r.size.x > 6.0 else 0.0009)
	var arrays: Array = caps[shape].duplicate()
	var centre := r.get_center()
	var px := KEY_PX / KEY
	var to_sheet := Transform2D(Vector2(px / KEY_SHEET.x, 0), Vector2(0, px / KEY_SHEET.y), centre * KEY_PX / Vector2(KEY_SHEET))
	arrays[Mesh.ARRAY_TEX_UV] = to_sheet * (arrays[Mesh.ARRAY_TEX_UV] as PackedVector2Array)
	var z := _key_z(centre.y)
	_mesh(arrays, sheet, Vector3(KEY_LEFT + centre.x * KEY, _deck_height(z) + 0.0012, z), kb).rotation.x = _deck_tilt(z)


func _build_pc() -> void:
	# A flat desktop case, lying under the monitor. Its front is at z = 0.
	var beige := _mat(BEIGE, 0.55)
	var grey := _mat(Color("b9b4a2"), 0.55)
	var dark := _mat(BEIGE_DARK, 0.6)
	var line := _mat(Color("6d6552"))
	var black := _mat(BLACK)
	var pc := Node3D.new()
	add_child(pc)
	pc.position = Vector3(0, TOP, SCREEN_AT.z + 0.058)
	# The painted steel cover, and the moulded front that is a little larger.
	_box(Vector3(0.426, 0.114, 0.39), Vector3(0, 0.066, -0.215), _mat(Color("bdbcbe"), 0.45), pc, 0.003)
	_mesh(Shapes.loft([[0.432, 0.108, 0.004, 0.0, 0.0675], [0.440, 0.116, 0.006, -0.004, 0.0655], [0.440, 0.117, 0.006, -0.026, 0.0655],
		[0.432, 0.112, 0.005, -0.030, 0.0655]]), beige, Vector3.ZERO, pc)
	for x in [-0.19, 0.19]:
		for z in [-0.04, -0.38]:
			_cylinder(0.013, 0.010, Vector3(x, 0.005, z), black, pc)
	# The seam across the front, and the undercut that slants up to the right.
	_box(Vector3(0.163, 0.001, 0.001), Vector3(-0.1345, 0.0672, 0), line, pc, 0.0)
	_box(Vector3(0.355, 0.0011, 0.001), Vector3(0.036, 0.0245, 0), line, pc, 0.0).rotation.z = 0.032

	# Maker's mark and the model's name plate.
	_box(Vector3(0.012, 0.010, 0.0015), Vector3(-0.200, 0.1055, 0.0002), _mat(Color("4d5a78"), 0.35), pc, 0.0004)
	_text("H", Vector3(-0.200, 0.1055, 0.0013), 0.0095, Color("e4e2d4"), pc)
	_text("HELION", Vector3(-0.1765, 0.1055, 0.0004), 0.0085, Color("5c5747"), pc)
	_mesh(Shapes.loft([[0.0475, 0.0155, 0.002, 0.0006], [0.0475, 0.0155, 0.002, -0.001]]), line, Vector3(-0.130, 0.1055, 0), pc)
	_mesh(Shapes.loft([[0.0460, 0.0140, 0.0015, 0.0012], [0.0460, 0.0140, 0.0015, -0.001]]), beige, Vector3(-0.130, 0.1055, 0), pc)
	var slanted := FontVariation.new()
	slanted.base_font = ThemeDB.fallback_font
	slanted.variation_transform = Transform2D(Vector2(1, 0.28), Vector2(0, 1), Vector2.ZERO)
	_text("Meridian", Vector3(-0.1305, 0.1055, 0.0015), 0.0095, Color("3b4fae"), pc).font = slanted

	# The power switch and three lights, in a grey strip.
	_mesh(Shapes.loft([[0.084, 0.0195, 0.0095, 0.0008], [0.0855, 0.021, 0.0104, -0.001]]), grey, Vector3(-0.0925, 0.0815, 0), pc)
	_round_button(Vector3(-0.1225, 0.0815, 0.0008), 0.0080, beige, line, pc)
	_box(Vector3(0.0008, 0.004, 0.0006), Vector3(-0.1225, 0.0815, 0.0049), line, pc, 0.0)
	_led(Vector3(-0.103, 0.0815, 0.0005), GREEN, 0.0, pc)
	_led(Vector3(-0.0825, 0.0815, 0.0005), AMBER, 11.0, pc)
	_box(Vector3(0.009, 0.007, 0.005), Vector3(-0.062, 0.0815, 0.0005), _mat(Color("4a4a40"), 0.3), pc)

	# The floppy drive, behind a plate of its own with a scoop for your thumb.
	var fd := Vector3(0.0066, 0.0715, 0.0)
	_mesh(Shapes.loft([[0.1225, 0.0525, 0.004, 0.0006], [0.1225, 0.0525, 0.004, -0.001]]), line, fd, pc)
	_mesh(Shapes.loft([[0.1185, 0.0485, 0.004, 0.0030], [0.1210, 0.0510, 0.004, 0.0018], [0.1210, 0.0510, 0.004, 0.0]]), beige, fd, pc)
	_mesh(Shapes.loft([[0.054, 0.002, 0.0008, 0.0034, 0.0, 0.0155], [0.055, 0.002, 0.0008, 0.0028, 0.0, 0.0165]]), dark, fd + Vector3(0, -0.0015, 0), pc)
	_box(Vector3(0.094, 0.0075, 0.001), fd + Vector3(0, 0.0035, 0.0034), black, pc, 0.0)
	_box(Vector3(0.090, 0.0012, 0.001), fd + Vector3(0, 0.0015, 0.0038), _mat(Color("3d4a5c"), 0.4), pc, 0.0)
	_mesh(Shapes.loft([[0.0100, 0.004, 0.001, 0.0062, 0.0, 0.0035], [0.0112, 0.005, 0.001, 0.0028, 0.0, 0.004]]), grey, fd + Vector3(0.0425, -0.0095, 0), pc)
	_box(Vector3(0.004, 0.003, 0.001), fd + Vector3(-0.037, -0.013, 0.0032), _mat(Color("2c4a34"), 0.3), pc, 0.0)

	# The CD-ROM drive, with a blank bay below it.
	var cd := Vector3(0.143, 0.0955, 0.0)
	_box(Vector3(0.137, 0.039, 0.001), cd, line, pc, 0.0)
	_box(Vector3(0.134, 0.036, 0.003), cd, grey, pc, 0.001)
	_box(Vector3(0.1225, 0.0165, 0.001), cd + Vector3(-0.001, 0.0075, 0.0013), line, pc, 0.0)
	_box(Vector3(0.1205, 0.0145, 0.003), cd + Vector3(-0.001, 0.0075, 0.0013), grey, pc, 0.001)
	_cylinder(0.0026, 0.001, cd + Vector3(-0.0525, -0.0105, 0.0016), black, pc, -1.0, 12).rotation.x = PI * 0.5
	_box(Vector3(0.013, 0.0045, 0.004), cd + Vector3(-0.036, -0.0105, 0.001), dark, pc, 0.001)
	_box(Vector3(0.006, 0.0025, 0.001), cd + Vector3(-0.018, -0.0105, 0.0014), _mat(Color("4a3a1c"), 0.3), pc, 0.0)
	_text("COMPACT DISC", cd + Vector3(0.0135, -0.0105, 0.0017), 0.0052, Color("6d6552"), pc)
	_box(Vector3(0.0145, 0.005, 0.004), cd + Vector3(0.0495, -0.0105, 0.0014), beige, pc, 0.001)
	_box(Vector3(0.137, 0.040, 0.001), Vector3(0.143, 0.0535, 0), line, pc, 0.0)
	_box(Vector3(0.1355, 0.0385, 0.002), Vector3(0.143, 0.0535, 0), beige, pc, 0.0008)

	# Air slots, and the two stickers every computer came with.
	for i in 3:
		_box(Vector3(0.052, 0.0022, 0.001), Vector3(-0.176, 0.0325 + i * 0.0092, 0), black, pc, 0.0)
	_quad(Vector2(0.0445, 0.02), Vector3(-0.121, 0.0425, 0.0008), _drawn(Vector2i(285, 128), _draw_stickers), pc)
	_shadow(Vector2(0.60, 0.56), Vector3(0, 0, SCREEN_AT.z - 0.14))


func _build_phone() -> void:
	# A desk speakerphone. The lamps are lit by _process(), going by `phone`.
	var ph := Node3D.new()
	add_child(ph)
	ph.position = Vector3(-0.52, TOP, -0.01)
	ph.rotation.y = deg_to_rad(16)
	var grey := _mat(Color("6a6d70"), 0.55)
	var dark := _mat(Color("3a3d41"), 0.55)
	var black := _mat(Color("26282b"), 0.4)
	var hole := _mat(Color("101113"))
	# Everything sits on the sloping case, whose top is at `y`.
	var deck := Node3D.new()
	ph.add_child(deck)
	deck.position.y = 0.010
	deck.rotation.x = 0.09
	var y := 0.040
	_mesh(Shapes.loft([[0.222, 0.211, 0.012, y], [0.232, 0.221, 0.016, y - 0.005], [0.236, 0.225, 0.017, 0.015], [0.231, 0.220, 0.015, 0.014],
		[0.231, 0.220, 0.015, 0.011]], true, false), grey, Vector3.ZERO, deck).rotation.x = -PI * 0.5
	_mesh(Shapes.loft([[0.236, 0.225, 0.017, 0.011], [0.234, 0.223, 0.017, 0.0]]), dark, Vector3.ZERO, deck).rotation.x = -PI * 0.5

	# The cradle: two raised beds with cups sunk in them, and the hook switch.
	var hx := HANDSET_AT.x
	for z in [-0.080, 0.080]:
		_mesh(Shapes.loft([[0.052, 0.046, 0.008, 0.008], [0.058, 0.052, 0.009, 0.004], [0.060, 0.054, 0.009, -0.001]]), grey,
			Vector3(hx, y, z), deck).rotation.x = -PI * 0.5
		_mesh(Shapes.lathe([[0.0235, 0.0], [0.0225, 0.001], [0.0, 0.0012]]), hole, Vector3(hx, y + 0.008, z), deck)
	_box(Vector3(0.012, 0.012, 0.008), Vector3(hx, y + 0.004, -0.046), _mat(Color("dcd8ca"), 0.5), deck, 0.002)
	# What you lift is merged by itself, so it can move. `raised` is level with the deck.
	_handset = Node3D.new()
	ph.add_child(_handset)
	_moving.append(_handset)
	_rest_cord = Node3D.new()
	ph.add_child(_rest_cord)
	_moving.append(_rest_cord)
	var raised := Node3D.new()
	_handset.add_child(raised)
	raised.transform = deck.transform
	# The handset: a squared-off grip that bends down to an earpiece and a mouthpiece.
	var half := [[0.040, 0.016, 0.007, 0.107, 0.066], [0.048, 0.026, 0.010, 0.103, 0.065], [0.052, 0.030, 0.011, 0.094, 0.066],
		[0.052, 0.030, 0.011, 0.070, 0.068], [0.047, 0.026, 0.010, 0.054, 0.075], [0.041, 0.022, 0.009, 0.036, 0.081], [0.038, 0.020, 0.009, 0.012, 0.083]]
	var back := half.map(func(q): return [q[0], q[1], q[2], -q[3], q[4]])
	back.reverse()
	_mesh(Shapes.loft(half + back, true, true, true), black, Vector3(hx, y - 0.036, 0), raised)
	for z in [-0.080, 0.080]:
		_mesh(Shapes.lathe([[0.019, 0.0], [0.0215, 0.003], [0.0225, 0.012]]), black, Vector3(hx, y + 0.008, z), raised)
	_box(Vector3(0.022, 0.001, 0.07), Vector3(hx, y + 0.0572, 0), dark, raised, 0.0)

	# The display, the maker's name, and the big message lamp.
	_box(Vector3(0.106, 0.007, 0.040), Vector3(0.008, y + 0.002, -0.082), black, deck, 0.002)
	_quad(Vector2(0.092, 0.027), Vector3(0.008, y + 0.0058, -0.084), _drawn(Vector2i(276, 81), _draw_lcd, false), deck).rotation.x = -PI * 0.5
	_phone_mat = _glow(RED)
	_box(Vector3(0.030, 0.008, 0.013), Vector3(0.086, y + 0.002, -0.092), _phone_mat, deck, 0.003)
	_text("MESSAGE", Vector3(0.086, y + 0.0006, -0.079), 0.0055, Color("d8d6cc"), deck).rotation.x = -PI * 0.5

	# All the lettering on the keys is on one sheet, drawn in _draw_phone_sheet().
	var sheet := _drawn(PHONE_SHEET, _draw_phone_sheet)
	var ivory := _mat(Color("dcd8ca"), 0.5)
	_box(Vector3(0.068, 0.002, 0.084), Vector3(0.0, y, -0.012), dark, deck, 0.001)
	for i in 12:
		var at := Vector3((i % 3 - 1) * 0.022, y + 0.004, -0.042 + (i / 3) * 0.020)
		_box(Vector3(0.0185, 0.009, 0.0155), at, ivory, deck, 0.0015)
		_sticker(Vector2(0.0155, 0.0125), at + Vector3(0, 0.0047, 0), sheet, Rect2((i % 3) * 96, (i / 3) * 78, 96, 78), deck)
	# One-touch keys, each with a lamp, beside a card with names on it.
	for i in 6:
		var z := -0.0485 + i * 0.0146
		_box(Vector3(0.013, 0.007, 0.0095), Vector3(0.049, y + 0.003, z), _mat(Color("a9aaa5"), 0.5), deck, 0.0015)
		_box(Vector3(0.0035, 0.003, 0.0035), Vector3(0.0605, y + 0.001, z), _phone_mat if i == 0 else _mat(Color("4a1c16"), 0.3), deck, 0.0008)
	_box(Vector3(0.043, 0.002, 0.090), Vector3(0.0865, y, -0.012), dark, deck, 0.0008)
	_sticker(Vector2(0.038, 0.0855), Vector3(0.0865, y + 0.0014, -0.012), sheet, Rect2(288, 0, 104, 234), deck)

	# Hold, mute, redial and speaker, which has a lamp. It is off: you use the handset.
	for i in 4:
		var at := Vector3(-0.020 + i * 0.034, y + 0.003, 0.047)
		_box(Vector3(0.029, 0.007, 0.0125), at, _mat(Color("a9aaa5"), 0.5), deck, 0.0015)
		_sticker(Vector2(0.026, 0.0095), at + Vector3(0, 0.0037, 0), sheet, Rect2(i * 98, 312, 98, 36), deck)
	_box(Vector3(0.012, 0.0025, 0.0028), Vector3(0.082, y + 0.0008, 0.0585), _mat(GREEN.darkened(0.75), 0.4), deck, 0.0008)

	# The loudspeaker, its volume rocker, and the hole for the microphone.
	for i in 6:
		_box(Vector3(0.094, 0.0016, 0.0026), Vector3(0.013, y, 0.070 + i * 0.0056), hole, deck, 0.0)
	_box(Vector3(0.014, 0.006, 0.030), Vector3(0.088, y + 0.002, 0.084), _mat(Color("a9aaa5"), 0.5), deck, 0.002)
	for z in [0.076, 0.092]:
		_box(Vector3(0.006, 0.001, 0.0013), Vector3(0.088, y + 0.0052, z), black, deck, 0.0)
	_box(Vector3(0.0013, 0.001, 0.006), Vector3(0.088, y + 0.0052, 0.076), black, deck, 0.0)
	_cylinder(0.0016, 0.001, Vector3(0.104, y + 0.0002, 0.084), hole, deck, -1.0, 8)

	# The curly cord to the handset, and the line out of the back.
	_rod(Vector3(hx, 0.069, 0.104), HANDSET_END, 0.004, black, _handset)
	var bend := Vector3(-0.135, 0.011, 0.122)
	_mesh(Shapes.tube(Shapes.coil(HANDSET_END, bend, 10, 0.007, 0.008)
		+ Shapes.coil(bend, Vector3(-0.128, 0.011, -0.06), 17, 0.007, 0.0), 0.0022, 2, 5), black, Vector3.ZERO, _rest_cord)
	_build_cord()
	_box(Vector3(0.014, 0.012, 0.008), Vector3(0.05, 0.022, -0.112), black, deck, 0.001)
	_mesh(Shapes.tube([Vector3(-0.505, TOP + 0.024, -0.13), Vector3(-0.44, TOP + 0.004, -0.19), Vector3(-0.42, TOP + 0.003, -0.35),
		Vector3(-0.47, TOP + 0.003, -0.52), Vector3(-0.48, TOP + 0.004, -0.67), Vector3(-0.48, TOP - 0.15, -0.69)], 0.002), dark)
	_shadow(Vector2(0.36, 0.34), Vector3(-0.52, 0, -0.01))


## The cord while you hold the handset. CORD_SHADER bends it, as you move about with it.
func _build_cord() -> void:
	var steps := CORD_TURNS * 10
	var sides := 5
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var along := PackedVector2Array()
	var around := PackedVector2Array()
	var indices := PackedInt32Array()
	for i in steps + 1:
		for s in sides:
			verts.append(CORD_JACK)
			normals.append(Vector3.UP)
			along.append(Vector2(float(i) / steps, i * TAU / 10.0))
			around.append(Vector2(s * TAU / sides, 0))
			if i < steps:
				var a := i * sides + s
				var b := i * sides + (s + 1) % sides
				indices.append_array([a, a + sides, b, b, a + sides, b + sides])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TEX_UV] = along
	arrays[Mesh.ARRAY_TEX_UV2] = around
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var shader := Shader.new()
	shader.code = CORD_SHADER
	_cord_mat = ShaderMaterial.new()
	_cord_mat.shader = shader
	_cord_mat.set_shader_parameter("jack", CORD_JACK)
	_cord_mat.set_shader_parameter("hand", CORD_JACK + Vector3(0, 0.7, 0.9))
	_cord_mat.set_shader_parameter("bend", CORD_JACK + Vector3(0, 0.1, 0.45))
	_cord_mat.set_shader_parameter("turns", float(CORD_TURNS))
	_cord = MeshInstance3D.new()
	_cord.mesh = mesh
	_cord.material_override = _cord_mat
	_cord.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_cord.custom_aabb = AABB(Vector3(-3, 0, -1), Vector3(6, 3, 6))  # wherever it is bent to
	add_child(_cord)


func _build_clutter() -> void:
	# Everything printed or written on the small things is on one sheet.
	var sheet := _drawn(DESK_SHEET, _draw_desk_sheet)
	_build_mug(sheet)
	_build_printout(sheet)
	_build_manuals(sheet)
	_build_notebook(sheet)
	_build_floppies(sheet)
	_build_calculator(sheet)
	_build_pens()
	_build_lamp()
	_build_cactus()


## Something of its own that stands along `up`, with its X axis turned towards `side`.
func _stand(at: Vector3, up: Vector3, side := Vector3.RIGHT) -> Node3D:
	var node := Node3D.new()
	add_child(node)
	var y := up.normalized()
	var x := (side - y * side.dot(y)).normalized()
	node.transform = Transform3D(Basis(x, y, x.cross(y)), at)
	return node


## The place of `cut` (pixels) on the sheet for the desk, as fractions.
func _desk_cut(cut: Rect2) -> Rect2:
	return Rect2(cut.position / Vector2(DESK_SHEET), cut.size / Vector2(DESK_SHEET))


func _build_mug(sheet: Material) -> void:
	var at := Vector3(-0.36, TOP, 0.17)
	var glaze := _mat(Color("a8452f"), 0.3)
	_mesh(Shapes.turned([[0.0300, 0.0030], [0.0305, 0.0], [0.0325, 0.0], [0.0330, 0.0030], [0.0360, 0.0050], [0.0382, 0.0085], [0.0390, 0.014],
		[0.0390, 0.0885], [0.0394, 0.0915], [0.0390, 0.0935], [0.0377, 0.0945], [0.0364, 0.0935], [0.0358, 0.0910], [0.0352, 0.0860], [0.0350, 0.070]], 36), glaze, at)
	# Unglazed clay where it stands on the desk.
	_mesh(Shapes.turned([[0.0328, 0.0002], [0.0332, 0.0030]], 32), _mat(Color("b08a6a")), at)
	# Coffee creeps up the wall a little, and is paler where it is thin.
	_mesh(Shapes.turned([[0.0352, 0.0790], [0.0344, 0.0781], [0.0330, 0.0778]], 36), _mat(Color("4a2712"), 0.25), at)
	_mesh(Shapes.turned([[0.0330, 0.0778], [0.0, 0.0778]], 36), _mat(Color("1d100a"), 0.25), at)
	# The handle is a flat strap that widens where it joins the body.
	var ear := Node3D.new()
	add_child(ear)
	ear.position = at
	ear.rotation.y = -0.14
	ear.scale = Vector3(1, 1, 1.6)
	_mesh(Shapes.tube([Vector3(0.0375, 0.0755, 0), Vector3(0.0480, 0.0775, 0), Vector3(0.0610, 0.0735, 0), Vector3(0.0680, 0.0600, 0), Vector3(0.0660, 0.0440, 0),
		Vector3(0.0560, 0.0300, 0), Vector3(0.0450, 0.0235, 0), Vector3(0.0370, 0.0215, 0)], 0.0044, 4, 10), glaze, Vector3.ZERO, ear)
	for end in [[0.0755, 0.12], [0.0215, 0.24]]:
		_mesh(Shapes.turned([[0.0086, -0.0010], [0.0066, 0.0012], [0.0054, 0.0040], [0.0047, 0.0080], [0.0043, 0.0130]], 12), glaze, Vector3(0.0375, end[0], 0), ear).rotation.z = -PI * 0.5 + end[1]
	# The observatory's badge, wrapped around the side.
	var wrap := func(p: Vector2) -> Vector3:
		var a := 1.12 - (p.x - 0.5) * 1.05
		return Vector3(cos(a) * 0.0393, 0.0705 - p.y * 0.041, sin(a) * 0.0393)
	_mesh(Shapes.printed(wrap, Vector2i(10, 10), _desk_cut(Rect2(590, 584, 170, 170)), true), sheet, at)
	_shadow(Vector2(0.15, 0.15), Vector3(-0.36, 0, 0.17))

	# The ring it left where it stood before: darkest at its rim, and not quite closed.
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var uvs := PackedVector2Array()
	var steps := 48
	for i in steps:
		for lane in 3:
			for c: Vector2i in [Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(0, 0), Vector2i(1, 1), Vector2i(1, 0)]:
				var a := (i + c.x) % steps * TAU / steps
				var thick := 1.0 + 0.45 * sin(a * 2.0 + 0.6) + 0.2 * sin(a * 5.0)
				var r: float = 0.0325 + [-0.0070, -0.0014, 0.0006, 0.0024][lane + c.y] * thick
				verts.append(Vector3(cos(a) * r, 0, sin(a) * r))
				normals.append(Vector3.UP)
				var strength := clampf(0.62 + 0.35 * sin(a + 2.2) + 0.15 * sin(a * 3.0), 0.12, 1.0)
				colors.append(Color(1, 1, 1, [0.0, 0.42, 0.85, 0.0][lane + c.y] * strength))
				uvs.append(Vector2(0.5, 0.5))
	var stain := []
	stain.resize(Mesh.ARRAY_MAX)
	stain[Mesh.ARRAY_VERTEX] = verts
	stain[Mesh.ARRAY_NORMAL] = normals
	stain[Mesh.ARRAY_COLOR] = colors
	stain[Mesh.ARRAY_TEX_UV] = uvs
	_mesh(stain, _blob, Vector3(-0.29, TOP + 0.0012, 0.235))


## Fan-fold paper with something circled in red, half under the lamp.
func _build_printout(sheet: Material) -> void:
	var stack := Node3D.new()
	add_child(stack)
	stack.position = Vector3(-0.92, TOP, 0.04)
	stack.rotation.y = 0.2
	# Toned down, since the lamp is right above it.
	var tones := [_mat(LAMP_PAPER), _mat(LAMP_PAPER.darkened(0.18))]
	for i in 9:
		var leaf := _box(Vector3(0.300, 0.0017, 0.240), Vector3([0.0, 0.0012, -0.0008][i % 3], 0.0010 + i * 0.0021, [0.0008, -0.0008][i % 2]), tones[i % 2], stack, 0.0007)
		leaf.rotation.y = [-0.05, -0.04, -0.032, -0.02, -0.022, -0.012, -0.004, 0.003, 0.0][i]
	# The top page has been pulled up and read, so it doesn't lie quite flat.
	var page := func(p: Vector2) -> Vector3:
		var lift := 0.0200 + 0.013 * pow(p.y, 3.0) * (0.45 + 0.55 * p.x) + 0.0016 * sin(p.y * 7.0)
		return Vector3((p.x - 0.5) * 0.3, lift, (p.y - 0.5) * 0.24)
	_mesh(Shapes.printed(page, Vector2i(4, 14), _desk_cut(Rect2(0, 0, 720, 576))), sheet, Vector3.ZERO, stack)
	var under := func(p: Vector2) -> Vector3:
		return page.call(Vector2(1.0 - p.x, p.y)) - Vector3(0, 0.0004, 0)
	_mesh(Shapes.printed(under, Vector2i(4, 14), Rect2()), tones[1], Vector3.ZERO, stack)
	_shadow(Vector2(0.46, 0.4), Vector3(-0.92, 0, 0.04))


## Two books with their spines towards you, and the computer's guide on top.
func _build_manuals(sheet: StandardMaterial3D) -> void:
	var pile := Node3D.new()
	add_child(pile)
	pile.position = Vector3(0.64, TOP, -0.2)
	pile.rotation.y = deg_to_rad(-14)
	var paper := _mat(DESK_PAPER)
	var gap := _mat(DESK_PAPER.darkened(0.3))
	var y := 0.0008
	# [colour, thickness, turn, height of the book, depth, place of the spine on the sheet]
	for b in [[BOOK_RED, 0.036, 0.05, 0.236, 0.172, Rect2(348, 750, 472, 58)], [BOOK_CREAM, 0.023, -0.09, 0.226, 0.162, Rect2(348, 818, 472, 34)]]:
		var book := Node3D.new()
		pile.add_child(book)
		book.position.y = y
		book.rotation.y = b[2]
		var cloth := _mat(b[0])
		var t: float = b[1]
		for v in [0.0014, t - 0.0014]:
			_box(Vector3(b[3], 0.0028, b[4]), Vector3(0, v, 0), cloth, book, 0.0008)
		# The pages stop short of the covers, and show as a bundle with fine lines in it.
		_box(Vector3(b[3] - 0.008, t - 0.0056, b[4] - 0.008), Vector3(0, t * 0.5, 0), paper, book, 0.0)
		for i in 4:
			_box(Vector3(b[3] - 0.0074, 0.0005, b[4] - 0.0074), Vector3(0, 0.0028 + (t - 0.0056) * (i + 1) / 5.0, 0), gap, book, 0.0)
		# A rounded spine, with the groove of the hinge behind it.
		_mesh(Shapes.loft([[t * 0.72, b[3], 0.001, 0.0040], [t * 0.90, b[3], 0.001, 0.0026], [t, b[3], 0.001, 0.0], [t, b[3], 0.001, -0.0060], [t * 0.9, b[3], 0.001, -0.0062]], true, true, true),
			cloth, Vector3(0, t * 0.5, b[4] * 0.5), book).rotation.z = PI * 0.5
		_box(Vector3(b[3] - 0.002, 0.0004, 0.0016), Vector3(0, t, b[4] * 0.5 - 0.0095), _mat((b[0] as Color).darkened(0.35)), book, 0.0)
		var face := Node3D.new()
		book.add_child(face)
		face.position = Vector3(0, t * 0.5, b[4] * 0.5 + 0.0045)
		face.rotation.x = PI * 0.5
		_sticker(Vector2(b[3] - 0.004, t * 0.68), Vector3.ZERO, sheet, b[5], face, DESK_SHEET)
		y += t + 0.0004
	# A strip of paper marks a page in the middle book.
	_box(Vector3(0.014, 0.0006, 0.05), Vector3(0.127, y - 0.012, -0.03), _mat(Color("b98a3c")), pile, 0.0).rotation = Vector3(0, PI * 0.5 - 0.09, 0.1)

	# The guide: a paperback, with its cover up. One corner has been bent by use.
	var guide := Node3D.new()
	pile.add_child(guide)
	guide.position.y = y
	guide.rotation.y = 0.10
	var d := Vector3(0.172, 0.021, 0.222)
	var blue := _mat(BOOK_BLUE)
	_box(Vector3(d.x, 0.0010, d.z), Vector3(0, 0.0005, 0), blue, guide, 0.0)
	_box(Vector3(d.x - 0.002, d.y - 0.0026, d.z - 0.0016), Vector3(0.0006, d.y * 0.5, 0), paper, guide, 0.0)
	for i in 5:
		_box(Vector3(d.x - 0.0016, 0.0005, d.z - 0.0010), Vector3(0.0006, 0.003 + i * 0.0036, 0), gap, guide, 0.0)
	_box(Vector3(0.0014, d.y, d.z), Vector3(-d.x * 0.5, d.y * 0.5, 0), blue, guide, 0.0004)
	var cover := func(p: Vector2) -> Vector3:
		var curl := maxf(0.0, p.x + p.y - 1.62)
		return Vector3((p.x - 0.5) * d.x, d.y + 0.0004 + curl * curl * 0.085 + 0.0012 * p.x * p.x, (p.y - 0.5) * d.z)
	_mesh(Shapes.printed(cover, Vector2i(10, 12), _desk_cut(Rect2(728, 0, 360, 464))), sheet, Vector3.ZERO, guide)
	var inside := func(p: Vector2) -> Vector3:
		return cover.call(Vector2(1.0 - p.x, p.y)) - Vector3(0, 0.0008, 0)
	_mesh(Shapes.printed(inside, Vector2i(10, 12), Rect2()), paper, Vector3.ZERO, guide)
	# Flags stuck to pages worth finding again.
	for i in 3:
		_box(Vector3(0.012, 0.0004, 0.008), Vector3(d.x * 0.5 + 0.003, d.y - 0.004 - i * 0.003, -0.07 + i * 0.021), _mat([Color("c9b154"), Color("b5604a"), Color("6f9a72")][i]), guide, 0.0)
	_shadow(Vector2(0.38, 0.33), Vector3(0.64, 0, -0.2))


## A wire-bound notebook, open at tonight's notes, with a pen on it.
func _build_notebook(sheet: Material) -> void:
	var book := Node3D.new()
	add_child(book)
	book.position = Vector3(0.925, TOP, -0.27)
	book.rotation.y = deg_to_rad(-20)
	_mesh(Shapes.loft([[0.150, 0.210, 0.006, 0.0014], [0.150, 0.210, 0.006, 0.0002]], true, false), _mat(Color("5b4a36")), Vector3.ZERO, book).rotation.x = -PI * 0.5
	for i in 3:
		_box(Vector3(0.145, 0.0014, 0.204), Vector3(0.0004 * i, 0.0024 + i * 0.0018, 0.0003 * (i % 2)), _mat(DESK_PAPER.darkened(0.12 * (i % 2))), book, 0.0004)
	var page := func(p: Vector2) -> Vector3:
		return Vector3((p.x - 0.5) * 0.145, 0.0074 + 0.003 * pow(maxf(p.x + p.y - 1.0, 0.0), 2.0), (p.y - 0.5) * 0.204)
	_mesh(Shapes.printed(page, Vector2i(6, 8), _desk_cut(Rect2(0, 584, 340, 470))), sheet, Vector3.ZERO, book)
	# The wire goes through holes along the top.
	var wire := _mat(Color("8e9090"), 0.25)
	for i in 17:
		var loop := []
		for k in 7:
			var a := k * TAU / 6.0
			loop.append(Vector3(sin(a * 0.5) * 0.0006, 0.0045 + sin(a) * 0.0058, cos(a) * 0.0062))
		_mesh(Shapes.tube(loop, 0.00055, 1, 4), wire, Vector3(-0.064 + i * 0.008, 0.0012, -0.1010), book)
	_shadow(Vector2(0.20, 0.27), Vector3(0.925, 0, -0.27))
	var from := book.transform * Vector3(0.085, 0.0115, 0.075)
	_clicker(_stand(from, book.transform * Vector3(0.028, 0.0125, -0.055) - from, Vector3.DOWN), _mat(Color("23262b"), 0.4))


## Floppy disks: three in a pile and one with its back up, which shows the hub.
func _build_floppies(sheet: StandardMaterial3D) -> void:
	var pile := Vector3(0.655, TOP, 0.045)
	var slate := Color("2b2e34")
	for i in 3:
		_floppy(pile + Vector3([0.004, -0.003, 0.0][i], 0.0004 + i * 0.0037, [0.002, -0.002, 0.0][i]), [0.42, -0.3, 0.12][i], [slate, Color("355a7c"), Color("8f3a32")][i], sheet, false)
	_floppy(pile + Vector3(0.115, 0.0004, 0.012), -0.5, slate, sheet, true)
	_shadow(Vector2(0.16, 0.16), Vector3(pile.x, 0, pile.z))
	_shadow(Vector2(0.14, 0.14), Vector3(pile.x + 0.115, 0, pile.z + 0.012))


## One 3.5-inch disk, 90 by 94 mm, with its shutter away from you.
func _floppy(at: Vector3, turn: float, c: Color, sheet: StandardMaterial3D, over: bool) -> void:
	var f := Node3D.new()
	add_child(f)
	f.position = at
	f.rotation.y = turn
	var shell := _mat(c, 0.5)
	var dark := _mat(c.darkened(0.45), 0.5)
	var steel := _mat(Color("a4a6a6"), 0.25)
	_mesh(Shapes.loft([[0.0888, 0.0928, 0.0022, 0.0033], [0.0900, 0.0940, 0.0026, 0.0027], [0.0900, 0.0940, 0.0026, 0.0006], [0.0888, 0.0928, 0.0022, 0.0]], true, false),
		shell, Vector3.ZERO, f).rotation.x = -PI * 0.5
	# The shutter slides in a shallow track, and has a window that lines up with the disk.
	_box(Vector3(0.062, 0.0004, 0.030), Vector3(0.004, 0.0033, -0.0318), dark, f, 0.0)
	_box(Vector3(0.049, 0.0040, 0.0300), Vector3(-0.002 if over else 0.002, 0.00175, -0.0322), steel, f, 0.0005)
	_box(Vector3(0.0105, 0.0004, 0.0215), Vector3(0.012, 0.0037, -0.0320), _mat(BLACK), f, 0.0)
	# The hole for write protection has its tab shut; the one opposite says it is high density.
	for x in [-0.0395, 0.0395]:
		_box(Vector3(0.0042, 0.0004, 0.0046), Vector3(x, 0.0033, 0.0405), _mat(BLACK), f, 0.0)
	_box(Vector3(0.0034, 0.0004, 0.0024), Vector3(-0.0395, 0.0036, 0.0412), dark, f, 0.0)
	if over:
		# The steel hub, with the hole and slot that the drive grips.
		_mesh(Shapes.turned([[0.0148, 0.0], [0.0148, 0.0004], [0.0134, 0.0004], [0.0134, 0.0001]], 28), dark, Vector3(0, 0.0032, 0.0040), f)
		_mesh(Shapes.turned([[0.0126, 0.0], [0.0122, 0.0006], [0.0, 0.0006]], 28), steel, Vector3(0, 0.0032, 0.0040), f)
		_box(Vector3(0.0040, 0.0004, 0.0040), Vector3(0, 0.0038, 0.0040), _mat(BLACK), f, 0.0)
		_box(Vector3(0.0060, 0.0004, 0.0026), Vector3(0.0055, 0.0038, 0.0085), _mat(BLACK), f, 0.0).rotation.y = -0.6
	else:
		_box(Vector3(0.0715, 0.0004, 0.0485), Vector3(0, 0.0033, 0.0205), dark, f, 0.0)
		_sticker(Vector2(0.070, 0.047), Vector3(0, 0.0038, 0.0205), sheet, Rect2(348, 584, 234, 158), f, DESK_SHEET)


func _build_calculator(sheet: StandardMaterial3D) -> void:
	var calc := Node3D.new()
	add_child(calc)
	calc.position = Vector3(0.93, TOP, 0.10)
	calc.rotation.y = -0.3
	var body := Node3D.new()
	calc.add_child(body)
	body.rotation.x = 0.035  # It stands on two feet at the back.
	body.position.y = 0.0032
	var black := _mat(BLACK, 0.4)
	_mesh(Shapes.loft([[0.0740, 0.1340, 0.0055, 0.0112], [0.0775, 0.1375, 0.0065, 0.0100], [0.0785, 0.1385, 0.0070, 0.0060], [0.0785, 0.1385, 0.0070, 0.0054]], true, false),
		_mat(Color("3a3f46"), 0.5), Vector3.ZERO, body).rotation.x = -PI * 0.5
	_mesh(Shapes.loft([[0.0778, 0.1378, 0.0070, 0.0054], [0.0760, 0.1360, 0.0070, 0.0004]], false, false), _mat(Color("23262a"), 0.5), Vector3.ZERO, body).rotation.x = -PI * 0.5
	for x in [-0.028, 0.028]:
		_cylinder(0.004, 0.004, Vector3(x, 0.0018, -0.056), black, calc, -1.0, 10)
	var y := 0.0112
	# A brushed plate with the maker's name, the solar cells, and the display under a lens.
	_box(Vector3(0.0685, 0.0006, 0.0425), Vector3(0, y, -0.0425), black, body, 0.0)
	_sticker(Vector2(0.0665, 0.0095), Vector3(0, y + 0.0008, -0.0575), sheet, Rect2(548, 962, 240, 34), body, DESK_SHEET)
	_box(Vector3(0.0660, 0.0016, 0.0240), Vector3(0, y + 0.0004, -0.0375), _mat(Color("16181a"), 0.25), body, 0.0)
	_sticker(Vector2(0.0600, 0.0175), Vector3(0, y + 0.0016, -0.0372), sheet, Rect2(548, 870, 240, 70), body, DESK_SHEET)
	for i in 20:
		var column := i % 4
		var row := i / 4
		var at := Vector3(-0.0246 + column * 0.0164, y + 0.0012, -0.0125 + row * 0.0162)
		_box(Vector3(0.0136, 0.0010, 0.0118), at - Vector3(0, 0.0010, 0), black, body, 0.0)
		var key := KEY_RUST if i == 0 else (KEY_SLATE if column == 3 else KEY_STONE)
		_box(Vector3(0.0126, 0.0040, 0.0108), at, _mat(key, 0.5), body, 0.0011)
		_sticker(Vector2(0.0102, 0.0084), at + Vector3(0, 0.0022, 0), sheet, Rect2(350 + column * 48, 872 + row * 40, 44, 36), body, DESK_SHEET)
	_shadow(Vector2(0.14, 0.2), Vector3(0.93, 0, 0.10))


## A cup with pens and pencils, a pencil left on the desk, an eraser and paper clips.
func _build_pens() -> void:
	var cup := Vector3(-0.51, TOP, -0.3)
	var navy := _mat(Color("2b3b52"), 0.4)
	_mesh(Shapes.turned([[0.0300, 0.0], [0.0318, 0.0008], [0.0325, 0.0030], [0.0338, 0.0940], [0.0346, 0.0955], [0.0348, 0.0975], [0.0340, 0.0992], [0.0326, 0.0994],
		[0.0316, 0.0982], [0.0312, 0.0950], [0.0298, 0.0040], [0.0, 0.0040]], 30), navy, cup)
	for v in [0.012, 0.086]:
		_mesh(Shapes.turned([[0.0325, v - 0.002], [0.0341, v - 0.0008], [0.0341, v + 0.0008], [0.0325, v + 0.002]], 30), _mat(Color("40536e"), 0.4), cup)
	_shadow(Vector2(0.13, 0.13), Vector3(cup.x, 0, cup.z))
	for i in 7:
		var a: float = [0.5, 1.45, 2.5, 3.4, 4.2, 5.0, 5.85][i]
		var out := Vector3(cos(a), 0, sin(a))
		var foot := cup + Vector3(0, 0.0055, 0) - out * 0.016
		var pen := _stand(foot, cup + Vector3(0, 0.0975, 0) + out * 0.0265 - foot, out.cross(Vector3.UP))
		match i:
			0: _pencil(pen, Color("c79a33"), 0.158, true)
			1: _stick_pen(pen, Color("8f3a32"))
			2: _clicker(pen, _mat(Color("23262b"), 0.4))
			3: _pencil(pen, Color("3d6650"), 0.176, false)
			4: _ruler(pen)
			5: _stick_pen(pen, Color("355a7c"))
			6: _pencil(pen, Color("c79a33"), 0.172, false)
	var from := Vector3(-0.625, TOP + 0.0034, 0.258)
	_pencil(_stand(from, Vector3(0.988, 0, -0.10), Vector3(0, 1, 0)), Color("c79a33"), 0.166, true)
	_quad(Vector2(0.18, 0.018), Vector3(-0.54, TOP + 0.0014, 0.250), _blob).rotation = Vector3(-PI * 0.5, 0.10, 0)

	# An eraser in its paper sleeve, worn round at one end.
	var rubber := Node3D.new()
	add_child(rubber)
	rubber.position = Vector3(-0.695, TOP, 0.222)
	rubber.rotation.y = 0.5
	_mesh(Shapes.loft([[0.0150, 0.0060, 0.0026, 0.0250], [0.0190, 0.0095, 0.0036, 0.0235], [0.0205, 0.0112, 0.0026, 0.0200], [0.0205, 0.0112, 0.0012, -0.0200], [0.0195, 0.0102, 0.0012, -0.0208]], true, true, true),
		_mat(Color("8c8a84")), Vector3(0, 0.0058, 0), rubber)
	for part in [[0.0216, 0.0195, -0.0072, Color("3a5673")], [0.0219, 0.0060, -0.0072, Color("85827a")]]:
		_box(Vector3(part[0], part[0] * 0.565, part[1] + 0.008), Vector3(0, 0.0062, part[2]), _mat(part[3], 0.6), rubber, 0.0006)
	_shadow(Vector2(0.045, 0.065), Vector3(-0.695, 0, 0.222))
	# Paper clips by the computer.
	var wire := []
	for p in [[-6, 2.2], [8, 2.2], [10.5, 0], [8, -2.2], [-10, -2.2], [-13.5, 0.9], [-10, 4], [10, 4], [14, 0.5], [10, -3.4], [-3, -3.4]]:
		wire.append(Vector3(p[0], 0, p[1]) * 0.00105)
	for clip in [[-0.352, -0.150, 0.5], [-0.372, -0.178, 1.9], [-0.336, -0.186, -0.5]]:
		_mesh(Shapes.tube(wire, 0.0006, 2, 5), _mat(Color("a4a6a6"), 0.25), Vector3(clip[0], TOP + 0.0014, clip[1])).rotation.y = clip[2]


## A wooden pencil along Y. `point` puts the sharpened end up, instead of the eraser.
func _pencil(p: Node3D, c: Color, length: float, point: bool) -> void:
	var one := Node3D.new()
	p.add_child(one)
	if not point:
		one.rotation.x = PI
		one.position.y = length
	var paint := _mat(c, 0.5)
	_mesh(Shapes.turned([[0.0039, 0.016], [0.0039, length - 0.0185]], 6, true), paint, Vector3.ZERO, one)
	# Sharpening cuts deeper into the flats than the corners, so the paint ends in a collar.
	_mesh(Shapes.turned([[0.0039, length - 0.0185], [0.0034, length - 0.0170]], 6, true), paint, Vector3.ZERO, one)
	_mesh(Shapes.turned([[0.0034, length - 0.0172], [0.0010, length - 0.0035]], 14), _mat(Color("c9a274")), Vector3.ZERO, one)
	_mesh(Shapes.turned([[0.0010, length - 0.0035], [0.0003, length]], 8), _mat(Color("2a2a2c"), 0.4), Vector3.ZERO, one)
	var band := [[0.0036, 0.0055]]
	for y in [0.0070, 0.0135]:
		band.append_array([[0.0040, y], [0.0040, y + 0.0007], [0.0037, y + 0.0011]])
	band.append([0.0040, 0.0168])
	_mesh(Shapes.turned(band, 12), _mat(Color("a4a6a6"), 0.25), Vector3.ZERO, one)
	_mesh(Shapes.turned([[0.0, 0.0], [0.0022, 0.0003], [0.0032, 0.0014], [0.0034, 0.0060]], 14), _mat(Color("b8766c")), Vector3.ZERO, one)


## A cheap ballpoint with its cap on, cap up.
func _stick_pen(p: Node3D, c: Color) -> void:
	_mesh(Shapes.turned([[0.0016, 0.0], [0.0040, 0.006], [0.0040, 0.110]], 6, true), _mat(Color("c9c5b5"), 0.4), Vector3.ZERO, p)
	var cap := _mat(c, 0.4)
	_mesh(Shapes.turned([[0.0046, 0.096], [0.0049, 0.0970], [0.0049, 0.1000], [0.0046, 0.1010], [0.0043, 0.1440], [0.0036, 0.1500], [0.0024, 0.1520], [0.0, 0.1525]], 14), cap, Vector3.ZERO, p)
	_box(Vector3(0.0034, 0.0026, 0.0040), Vector3(0, 0.1470, 0.0055), cap, p, 0.0005)
	_box(Vector3(0.0034, 0.0380, 0.0014), Vector3(0, 0.1295, 0.0071), cap, p, 0.0006)


## A retractable ballpoint, button up.
func _clicker(p: Node3D, barrel: Material) -> void:
	var steel := _mat(Color("a4a6a6"), 0.25)
	_mesh(Shapes.turned([[0.0008, 0.0], [0.0012, 0.003], [0.0030, 0.011]], 14), steel, Vector3.ZERO, p)
	_mesh(Shapes.turned([[0.0034, 0.011], [0.0044, 0.022], [0.0047, 0.045], [0.0046, 0.072]], 16), barrel, Vector3.ZERO, p)
	_mesh(Shapes.turned([[0.0050, 0.072], [0.0050, 0.0755]], 16), steel, Vector3.ZERO, p)
	_mesh(Shapes.turned([[0.0046, 0.0755], [0.0046, 0.124], [0.0038, 0.1275], [0.0022, 0.1280]], 16), barrel, Vector3.ZERO, p)
	_mesh(Shapes.turned([[0.0021, 0.127], [0.0021, 0.1360], [0.0016, 0.1370], [0.0, 0.1372]], 12), steel, Vector3.ZERO, p)
	_box(Vector3(0.0036, 0.0020, 0.0040), Vector3(0, 0.1210, 0.0050), steel, p, 0.0004)
	_box(Vector3(0.0036, 0.0400, 0.0010), Vector3(0, 0.1020, 0.0066), steel, p, 0.0004)


## A short steel rule.
func _ruler(p: Node3D) -> void:
	_box(Vector3(0.0190, 0.1650, 0.0009), Vector3(0, 0.0825, 0), _mat(Color("8e9090"), 0.4), p, 0.0002)
	for i in 15:
		var long := 0.0075 if i % 5 == 0 else 0.0045
		for side in [-1.0, 1.0]:
			_box(Vector3(long, 0.0006, 0.0002), Vector3(0.0092 - long * 0.5, 0.162 - i * 0.005, side * 0.0005), _mat(BLACK), p, 0.0)


## A spring-balanced lamp: a heavy base, two arms and an enamel shade.
func _build_lamp() -> void:
	var enamel := _mat(Color("2a5548"), 0.35)
	var shadow := _mat(Color("1d3f36"), 0.35)
	var steel := _mat(Color("a4a6a6"), 0.25)
	var base := Vector3(-0.95, TOP, -0.35)
	var foot := base + Vector3(0, 0.066, 0)
	var elbow := Vector3(-1.04, 1.1, -0.38)
	var neck := Vector3(-0.8, 1.31, -0.24)
	# Both arms bend in one plane; `side` points out of it, away from you.
	var side := (elbow - foot).cross(neck - elbow).normalized()
	_mesh(Shapes.turned([[0.0820, 0.0], [0.0820, 0.0030]], 36), _mat(BLACK), base)
	_mesh(Shapes.turned([[0.0830, 0.0026], [0.0866, 0.0034], [0.0880, 0.0056], [0.0880, 0.0130], [0.0870, 0.0165], [0.0838, 0.0195], [0.0780, 0.0214],
		[0.0600, 0.0238], [0.0360, 0.0262], [0.0260, 0.0285], [0.0215, 0.0320], [0.0200, 0.0370], [0.0196, 0.0410], [0.0184, 0.0425], [0.0, 0.0425]], 36), enamel, base)
	# A steel collar, which the whole lamp turns on, and the fork that holds the arm.
	_mesh(Shapes.turned([[0.0140, 0.0420], [0.0140, 0.0470], [0.0130, 0.0480], [0.0090, 0.0482], [0.0090, 0.0600]], 24), steel, base)
	_lamp_joint(foot + Vector3(0, 0.004, 0), Vector3.UP, side, shadow, steel, true)
	_lamp_arm(foot, elbow, side, enamel, steel, 0.030)
	_lamp_joint(elbow, neck - foot, side, shadow, steel, true)
	_lamp_arm(elbow, neck, side, enamel, steel, 0.034)

	# The shade. Its axis runs from the middle of its mouth to the end of the arm.
	var mouth := Vector3(-0.735, 1.195, -0.17)
	var shade := _stand(mouth, neck - mouth, side)
	var reach := mouth.distance_to(neck)
	_lamp_joint(neck, neck - mouth, side, shadow, steel, false)
	_mesh(Shapes.turned([[0.0862, 0.0], [0.0842, 0.012], [0.0796, 0.028], [0.0720, 0.045], [0.0610, 0.061], [0.0490, 0.0745], [0.0395, 0.0850], [0.0338, 0.0935], [0.0318, 0.1010],
		[0.0300, 0.1020], [0.0300, 0.1270], [0.0288, 0.1310], [0.0250, 0.1335], [0.0100, 0.1350], [0.0, 0.1350]], 36), enamel, Vector3.ZERO, shade)
	_mesh(Shapes.turned([[0.0300, 0.1005], [0.0326, 0.1012], [0.0326, 0.1034], [0.0300, 0.1042]], 36), shadow, Vector3.ZERO, shade)
	# The lip is rolled over a wire.
	var lip := []
	for i in 7:
		var a := i * TAU / 6.0
		lip.append([0.0866 + sin(a) * 0.0019, 0.0002 - cos(a) * 0.0019])
	_mesh(Shapes.turned(lip, 36), enamel, Vector3.ZERO, shade)
	_cylinder(0.0075, reach - 0.138, Vector3(0, (reach + 0.132) * 0.5, 0), steel, shade, -1.0, 16)
	for i in 14:
		var a := i * TAU / 14.0
		_box(Vector3(0.0028, 0.0150, 0.0010), Vector3(sin(a) * 0.0300, 0.1155, cos(a) * 0.0300), _mat(BLACK), shade, 0.0).rotation.y = a
	# A switch to turn, on top.
	_mesh(Shapes.turned([[0.0060, 0.0], [0.0060, 0.0020], [0.0044, 0.0022], [0.0040, 0.0100], [0.0032, 0.0108], [0.0, 0.0108]], 14), _mat(BLACK, 0.4), Vector3(-0.0175, 0.1340, 0.0), shade)

	var liner := _glow(Color("ffcf90"))
	liner.emission_energy_multiplier = 0.55
	_shine("desk lamp", liner, Color("b8b4a6"))
	_mesh(Shapes.turned([[0.0, 0.0900], [0.0300, 0.0900], [0.0372, 0.0845], [0.0468, 0.0738], [0.0590, 0.0600], [0.0702, 0.0440], [0.0780, 0.0274], [0.0828, 0.0114], [0.0852, 0.0002]], 36),
		liner, Vector3.ZERO, shade)
	# The bulb hangs from a brass cap in a black holder.
	var glass := []
	for i in 10:
		var a := i * 0.253
		glass.append([sin(a) * 0.0287, 0.0197 - cos(a) * 0.0287])
	glass.append_array([[0.0180, 0.0480], [0.0150, 0.0540], [0.0132, 0.0600]])
	_mesh(Shapes.turned(glass, 28), _shine("desk lamp", _glow(Color("fff0d0")), Color("d6d3c8")), Vector3.ZERO, shade)
	var thread := []
	for i in 3:
		thread.append_array([[0.0122, 0.0595 + i * 0.0040], [0.0134, 0.0610 + i * 0.0040], [0.0134, 0.0618 + i * 0.0040]])
	_mesh(Shapes.turned(thread, 12), _mat(Color("a8894e"), 0.25), Vector3.ZERO, shade)
	_mesh(Shapes.turned([[0.0130, 0.0720], [0.0180, 0.0720], [0.0190, 0.0740], [0.0190, 0.0920]], 24), _mat(BLACK, 0.4), Vector3.ZERO, shade)

	# The flex follows the arms down, with slack at the joints, and goes off behind the desk.
	var black := _mat(BLACK, 0.6)
	var off := side * 0.017
	var cap: Vector3 = shade.transform * Vector3(0.016, 0.1330, -0.012)
	_mesh(Shapes.tube([cap, cap + Vector3(-0.012, 0.022, -0.012), neck + (elbow - neck) * 0.16 + off, elbow + (neck - elbow) * 0.22 + off, elbow + off * 1.2 + Vector3(-0.034, 0.004, -0.015),
		elbow + (foot - elbow) * 0.25 + off, foot + (elbow - foot) * 0.25 + off, base + Vector3(0.012, 0.040, -0.045), base + Vector3(0.006, 0.0140, -0.090), base + Vector3(-0.004, 0.0030, -0.118), Vector3(-0.98, TOP + 0.003, -0.52),
		Vector3(-0.8, TOP + 0.003, -0.62), Vector3(-0.7, 0.6, -0.69)], 0.0026, 5, 5), black)
	_shadow(Vector2(0.26, 0.26), Vector3(-0.95, 0, -0.35))


## One arm of the lamp: two square bars side by side, with a spring on either side of them.
func _lamp_arm(a: Vector3, b: Vector3, side: Vector3, enamel: Material, steel: Material, start: float) -> void:
	var arm := _stand(a, b - a, side)
	var length := a.distance_to(b)
	for z in [-0.0105, 0.0105]:
		_box(Vector3(0.0070, length - 0.026, 0.0070), Vector3(0, length * 0.5, z), enamel, arm, 0.0012)
	# The springs hang between two pins, by a straight end of wire.
	var from := start + 0.018
	var to := from + 0.125
	for y in [start, to + 0.030]:
		_cylinder(0.0019, 0.035, Vector3(0, y, 0), steel, arm, -1.0, 8).rotation.z = PI * 0.5
		_box(Vector3(0.0090, 0.0080, 0.0200), Vector3(0, y, 0), enamel, arm, 0.0010)
	var spring := Shapes.tube(Shapes.coil(Vector3.ZERO, Vector3(to - from, 0, 0), 20, 0.0044, 0.0), 0.0011, 1, 3)
	for x in [-0.0128, 0.0128]:
		_mesh(spring, steel, Vector3(x, from, 0), arm).rotation.z = PI * 0.5
		_rod(Vector3(x, start, 0), Vector3(x, from + 0.001, 0), 0.0010, steel, arm)
		_rod(Vector3(x, to - 0.001, 0), Vector3(x, to + 0.030, 0), 0.0010, steel, arm)


## The plates that hold two parts of the lamp together. `nut` adds a wing nut on your side.
func _lamp_joint(at: Vector3, up: Vector3, side: Vector3, plate: Material, steel: Material, nut: bool) -> void:
	var joint := _stand(at, up, side)
	for x in [-0.0052, 0.0052]:
		_mesh(Shapes.loft([[0.0352, 0.0442, 0.0131, 0.0010], [0.0362, 0.0452, 0.0136, 0.0003], [0.0362, 0.0452, 0.0136, -0.0010]]),
			plate, Vector3(x, 0, 0), joint).rotation.y = PI * 0.5
	for y in [-0.0130, 0.0130]:
		_mesh(Shapes.turned([[0.0, -0.0086], [0.0028, -0.0082], [0.0036, -0.0068], [0.0036, 0.0068], [0.0028, 0.0082], [0.0, 0.0086]], 10), steel, Vector3(0, y, 0), joint).rotation.z = PI * 0.5
	if not nut:
		return
	_mesh(Shapes.turned([[0.0062, 0.0060], [0.0062, 0.0072], [0.0050, 0.0074], [0.0040, 0.0140], [0.0022, 0.0142], [0.0022, 0.0170], [0.0, 0.0172]], 14), steel, Vector3.ZERO, joint).rotation.z = PI * 0.5
	for s in [-1.0, 1.0]:
		var wing := _mesh(Shapes.loft([[0.0110, 0.0075, 0.0030, 0.0009], [0.0110, 0.0075, 0.0030, -0.0009]]), steel, Vector3(-0.0135, s * 0.0040, s * 0.0058), joint)
		wing.rotation = Vector3(s * 0.6, PI * 0.5, 0.0)


func _build_chair() -> void:
	chair = Node3D.new()
	add_child(chair)
	_moving.append(chair)
	chair.position = Vector3(0, 0, 0.98)
	var cloth := _mat(Color("6f4350"))
	var piping := _mat(Color("4c2c37"))
	var shell := _mat(Color("37383c"), 0.5)
	# The seat curves down at the front, under your knees, and is hollow in the middle.
	var seat := func(v: Vector3) -> Vector3:
		var k := maxf(0.0, (v.y - 0.06) / 0.175)
		var hollow := 0.009 * (1.0 - pow(v.x / 0.245, 2.0)) * (1.0 - pow(v.y / 0.235, 2.0)) * clampf(v.z / 0.04, 0.0, 1.0)
		return Vector3(v.x, v.y, v.z - 0.030 * k * k - hollow)
	var dims := Vector2(0.49, 0.47)
	_upholster(dims, 0.10, [[0.13, 0.046], [0.06, 0.044], [0.027, 0.037], [0.009, 0.024], [0.001, 0.010], [0.001, -0.006], [0.008, -0.018]],
		seat, 0.002, cloth, piping, Vector3(0, 0.48, 0), Vector3(-PI * 0.5, 0, 0))
	_mesh(Shapes.cushion(dims, 0.10, [[0.02, -0.010], [0.006, -0.013], [0.004, -0.022], [0.016, -0.036], [0.05, -0.046], [0.11, -0.050]], seat),
		shell, Vector3(0, 0.48, 0), chair).rotation.x = -PI * 0.5
	# The back narrows towards the top, wraps round you, and swells to support the spine.
	var back := func(v: Vector3) -> Vector3:
		var x := v.x * (0.95 - v.y * 0.32)
		return Vector3(x, v.y, v.z + 0.7 * x * x + 0.016 * exp(-pow((v.y + 0.07) / 0.09, 2.0)))
	dims = Vector2(0.44, 0.44)
	var lean := Vector3(-0.12, PI, 0)
	_upholster(dims, 0.11, [[0.12, 0.036], [0.055, 0.034], [0.024, 0.028], [0.008, 0.017], [0.001, 0.005], [0.001, -0.006], [0.008, -0.014]],
		back, -0.001, cloth, piping, Vector3(0, 0.83, 0.25), lean)
	_mesh(Shapes.cushion(dims, 0.11, [[0.02, -0.008], [0.006, -0.010], [0.004, -0.017], [0.014, -0.028], [0.036, -0.034], [0.046, -0.034], [0.050, -0.031], [0.12, -0.031]], back),
		shell, Vector3(0, 0.83, 0.25), chair).rotation = lean
	_build_chair_frame(shell)
	_build_chair_base(shell)


## A cushion with piping sewn round it at height `seam`.
func _upholster(dims: Vector2, r: float, profile: Array, bend: Callable, seam: float, cloth: Material, piping: Material, at: Vector3, turn: Vector3) -> void:
	_mesh(Shapes.cushion(dims, r, profile, bend), cloth, at, chair).rotation = turn
	var cord := []
	for p in Shapes.rounded(dims, r):
		cord.append(bend.call(Vector3(p.x, p.y, seam)))
	cord.append(cord[0])
	_mesh(Shapes.tube(cord, 0.0042, 1, 5), piping, at, chair).rotation = turn


## What holds the seat, the back and the arms together.
func _build_chair_frame(shell: Material) -> void:
	var black := _mat(BLACK, 0.5)
	var chrome := _mat(Color("a4a6a6"), 0.25)
	# The mechanism under the seat, a flat bar up to the back, and its rubber bellows.
	_mesh(Shapes.loft([[0.13, 0.036, 0.008, 0.115], [0.15, 0.048, 0.010, 0.105], [0.15, 0.048, 0.010, -0.105], [0.13, 0.036, 0.008, -0.115]]), black, Vector3(0, 0.408, 0.01), chair)
	var bar := _mesh(Shapes.tube([Vector3(0, 0.408, 0.08), Vector3(0, 0.408, 0.20), Vector3(0, 0.428, 0.275), Vector3(0, 0.51, 0.310), Vector3(0, 0.66, 0.312), Vector3(0, 0.82, 0.306)],
		0.011, 5, 8), black, Vector3.ZERO, chair)
	bar.scale.x = 2.4
	var folds := [[0.013, 0.0]]
	for i in 8:
		folds.append([0.0175, 0.006 + i * 0.018])
		folds.append([0.0138, 0.015 + i * 0.018])
	var boot := _mesh(Shapes.lathe(folds, 14), shell, Vector3(0, 0.52, 0.310), chair)
	boot.scale.x = 1.9
	boot.rotation.x = 0.01
	_mesh(Shapes.loft([[0.060, 0.13, 0.012, 0.020], [0.070, 0.14, 0.014, 0.014], [0.090, 0.16, 0.016, -0.045]], true, false), shell, Vector3(0, 0.83, 0.302), chair).rotation.x = 0.12
	_mesh(Shapes.lathe([[0.010, 0.0], [0.010, 0.012], [0.021, 0.014], [0.023, 0.018], [0.022, 0.030], [0.018, 0.034], [0.0, 0.035]], 18), black, Vector3(0, 0.80, 0.312), chair).rotation.x = PI * 0.5
	# The lever for the height on your right, and the knob for the springs in front.
	_mesh(Shapes.tube([Vector3(0.06, 0.405, -0.05), Vector3(0.17, 0.405, -0.055), Vector3(0.225, 0.398, -0.06)], 0.0045, 4, 8), chrome, Vector3.ZERO, chair)
	var paddle := _mesh(Shapes.loft([[0.014, 0.008, 0.0035, 0.034], [0.026, 0.011, 0.005, 0.028], [0.024, 0.012, 0.005, -0.010], [0.012, 0.010, 0.004, -0.030]], true, true, true), shell, Vector3(0.247, 0.394, -0.062), chair)
	paddle.rotation = Vector3(0.12, PI * 0.5 + 0.1, 0)
	_mesh(Shapes.lathe([[0.012, 0.0], [0.012, 0.010], [0.024, 0.012], [0.026, 0.016], [0.026, 0.032], [0.022, 0.036], [0.0, 0.036]], 20), shell, Vector3(0, 0.405, -0.10), chair).rotation.x = -PI * 0.5
	for x: float in [-1.0, 1.0]:
		var arm := _mesh(Shapes.tube([Vector3(x * 0.10, 0.422, 0), Vector3(x * 0.22, 0.420, 0), Vector3(x * 0.278, 0.440, 0), Vector3(x * 0.300, 0.500, 0), Vector3(x * 0.302, 0.59, 0), Vector3(x * 0.300, 0.648, 0)],
			0.0095, 4, 8), black, Vector3(0, 0, 0.045), chair)
		arm.scale.z = 2.3
		_box(Vector3(0.040, 0.014, 0.19), Vector3(x * 0.3, 0.648, 0.03), black, chair, 0.004)
		# The pad: soft, and rounded over at the front.
		var pad := []
		for p in [[0.128, 0.5, 0.45, 0.0], [0.126, 0.74, 0.70, 0.0], [0.118, 0.93, 0.92, 0.0], [0.100, 1.0, 1.0, 0.0], [-0.08, 1.0, 1.0, 0.0], [-0.115, 0.92, 0.88, -0.003], [-0.125, 0.76, 0.68, -0.006], [-0.128, 0.5, 0.42, -0.008]]:
			var h: float = 0.030 * p[2]
			pad.append([0.056 * p[1], h, h * 0.48, p[0], p[3]])
		_mesh(Shapes.loft(pad, true, true, true), shell, Vector3(x * 0.3, 0.667, 0.03), chair)


## A gas column in a telescopic cover, on five legs with twin wheels.
func _build_chair_base(shell: Material) -> void:
	var black := _mat(BLACK, 0.5)
	var tyre := _mat(Color("37383b"), 0.5)
	_cylinder(0.014, 0.10, Vector3(0, 0.36, 0), _mat(Color("a4a6a6"), 0.25), chair, -1.0, 16)
	_mesh(Shapes.lathe([[0.036, 0.13], [0.036, 0.208], [0.0345, 0.211], [0.031, 0.211], [0.031, 0.274], [0.0295, 0.277], [0.026, 0.277], [0.026, 0.333], [0.0245, 0.336], [0.014, 0.336]], 20), shell, Vector3.ZERO, chair)
	_mesh(Shapes.lathe([[0.040, 0.080], [0.052, 0.086], [0.054, 0.120], [0.050, 0.134], [0.036, 0.141]], 20), black, Vector3.ZERO, chair)
	for i in 5:
		var leg := Node3D.new()
		chair.add_child(leg)
		leg.rotation.y = PI * 0.5 - i * TAU / 5.0
		_mesh(Shapes.loft([[0.016, 0.012, 0.005, 0.306, 0.0765], [0.028, 0.021, 0.009, 0.301, 0.0770], [0.033, 0.025, 0.010, 0.280, 0.0790],
			[0.038, 0.033, 0.013, 0.15, 0.0965], [0.046, 0.040, 0.015, 0.04, 0.1080]], true, false, true), black, Vector3.ZERO, leg)
		var castor := Node3D.new()
		leg.add_child(castor)
		castor.position = Vector3(0, 0, 0.288)
		castor.rotation.y = [0.5, 2.2, -0.9, 3.4, 1.3][i]
		_cylinder(0.007, 0.03, Vector3(0, 0.055, 0), _mat(Color("a4a6a6"), 0.25), castor, -1.0, 10)
		for x: float in [-1.0, 1.0]:
			var wheel := _mesh(Shapes.lathe([[0.022, 0.0], [0.0255, 0.003], [0.0255, 0.012], [0.021, 0.0155], [0.0165, 0.013], [0.0, 0.0145]], 14), tyre, Vector3(x * 0.004, 0.0255, 0.014), castor)
			wheel.rotation.z = -x * PI * 0.5
		# The hood between and over the wheels.
		var rows: Array[PackedVector3Array] = []
		for j in 9:
			var a := lerpf(-0.25, PI * 0.80, j / 8.0)
			var row := PackedVector3Array()
			for k: Vector2 in [Vector2(-0.0205, 0.0250), Vector2(-0.0185, 0.0285), Vector2(0.0185, 0.0285), Vector2(0.0205, 0.0250)]:
				row.append(Vector3(k.x, 0.0255 + sin(a) * k.y, 0.014 - cos(a) * k.y))
			rows.append(row)
		_mesh(Shapes.grid(rows), black, Vector3.ZERO, castor)


func _build_rack() -> void:
	# The receiver: data acquisition unit, tape drives, patch bay, scope and meters, and three filter panels.
	var rack := Node3D.new()
	add_child(rack)
	rack.position = Vector3(1.75, 0, -0.35)
	rack.rotation.y = deg_to_rad(-22)
	# Everything printed is on one sheet. What glows (the scope, dials, digits and
	# small lamps) is on another, which isn't shaded.
	var sheet := _drawn(RACK_SHEET, _draw_rack_sheet)
	sheet.roughness = 0.5
	var lit := _drawn(RACK_LIT, _draw_rack_lit, false)
	_rack_cabinet(rack, sheet)
	for unit: String in RACK:
		var u := Node3D.new()
		rack.add_child(u)
		u.position = Vector3(0, RACK[unit][0], RACK_FACE)
		_rack_panel(u, RACK[unit][1], RACK[unit][3])
		if RACK[unit][2] >= 0.0:
			_facing(Vector2(RACK_W - 0.006, RACK[unit][1] - 0.006), Vector3(0, 0, 0.001), sheet, _rack_cut(unit), RACK_SHEET, u)
			for x in [-0.246, 0.246]:
				_rack_handle(x, RACK[unit][1] * 0.33, u)
		match unit:
			"daq": _rack_daq(u, lit)
			"drives": _rack_drives(u, sheet, lit)
			"patch": _rack_patch(u)
			"scope": _rack_scope(u, lit)
			"synth": _rack_synth(u, lit)
			"notch": _rack_notch(u, lit)
			"amp": _rack_amp(u, lit)
	# Louvres in the blank panels at the top and bottom.
	for unit in ["exhaust", "vent"]:
		for i in 4:
			for x in [-0.125, 0.125]:
				var y: float = RACK[unit][0] - 0.0195 + i * 0.012
				_box(Vector3(0.21, 0.0055, 0.005), Vector3(x, y, RACK_FACE + 0.001), _mat(Color("4a5156"), 0.5), rack, 0.002)
				_box(Vector3(0.206, 0.003, 0.001), Vector3(x, y - 0.0042, RACK_FACE + 0.0005), _mat(Color("101113")), rack, 0.0)
	# A coax cable joins the amplifier to the notch filter.
	var from := Vector3(0.18, RACK.amp[0] - 0.055, RACK_FACE + 0.034)
	var to := Vector3(0.18, RACK.notch[0] - 0.045, RACK_FACE + 0.034)
	_mesh(Shapes.tube([from, from + Vector3(0, 0, 0.012), from + Vector3(0.012, 0.016, 0.030), (from + to) * 0.5 + Vector3(0.026, -0.006, 0.036),
		to + Vector3(0.010, -0.018, 0.030), to + Vector3(0, 0, 0.012), to], 0.0032, 5), _mat(Color("26282b"), 0.4), Vector3.ZERO, rack)
	# A thicker one joins the acquisition unit to the drives.
	var card := Vector3(2.5 * CARD_STEP, RACK.daq[0] + DAQ_CARDS - 0.018, RACK_FACE + 0.022)
	var drives := Vector3(SCSI_X, RACK.drives[0] + 0.008, RACK_FACE + 0.022)
	_mesh(Shapes.tube([card, card + Vector3(0, 0, 0.010), card + Vector3(0, -0.016, 0.026), (card + drives) * 0.5 + Vector3(0.004, 0, 0.034),
		drives + Vector3(0, 0.016, 0.026), drives + Vector3(0, 0, 0.010), drives], 0.0042, 5), _mat(Color("26282b"), 0.4), Vector3.ZERO, rack)
	_rack_top(rack, sheet)


## The case: rounded posts, side panels with louvres, rails full of holes, and castors.
func _rack_cabinet(rack: Node3D, sheet: Material) -> void:
	var steel := _mat(Color("424a51"), 0.5)
	var side := _mat(Color("394046"), 0.5)
	var dark := _mat(Color("2b3035"), 0.5)
	var hole := _mat(Color("101113"))
	_box(Vector3(0.61, 1.9, 0.54), Vector3(0, 1.03, 0), _mat(Color("17191b")), rack, 0.0)
	for x in [-1.0, 1.0]:
		for z in [-0.293, 0.293]:
			_mesh(Shapes.loft([[0.034, 0.034, 0.008, 1.98], [0.034, 0.034, 0.008, 0.1]], false, false), steel, Vector3(x * 0.319, 0, z), rack).rotation.x = -PI * 0.5
		# The side lifts off: a seam all round, two latches, and louvres high and low.
		_box(Vector3(0.012, 1.86, 0.55), Vector3(x * 0.318, 1.04, 0), hole, rack, 0.0)
		_box(Vector3(0.014, 1.84, 0.53), Vector3(x * 0.323, 1.04, 0), side, rack, 0.003)
		for z in [-0.12, 0.12]:
			for i in 16:
				var louvre := _box(Vector3(0.007, 0.012, 0.19), Vector3(x * 0.3305, (1.6 if i < 8 else 0.18) + (i % 8) * 0.024, z), steel, rack, 0.002)
				louvre.rotation.z = x * 0.35
				_box(Vector3(0.001, 0.006, 0.186), Vector3(x * 0.3304, (1.59 if i < 8 else 0.17) + (i % 8) * 0.024, z), hole, rack, 0.0)
		for z in [-0.2, 0.2]:
			_box(Vector3(0.004, 0.05, 0.022), Vector3(x * 0.331, 1.04, z), dark, rack, 0.0015)
			_box(Vector3(0.004, 0.022, 0.012), Vector3(x * 0.3335, 1.035, z), _mat(Color("b4b8ba"), 0.3), rack, 0.0015)
		# The rail the panels are screwed to, two units at a time.
		for i in 21:
			_facing(Vector2(0.024, RAIL_STEP), Vector3(x * 0.2915, 0.105 + (i + 0.5) * RAIL_STEP, RACK_FACE - 0.013), sheet, Rect2(0, RACK_EXTRAS * RACK_PX, 0.024 * RACK_PX, RAIL_STEP * RACK_PX), RACK_SHEET, rack)
	# The top and the plinth, with a groove where they meet the posts.
	for y in [[1.973, 2.025], [0.05, 0.102]]:
		_mesh(Shapes.loft([[0.660, 0.610, 0.010, y[1]], [0.670, 0.620, 0.013, y[1] - 0.004], [0.673, 0.623, 0.014, y[1] - 0.009], [0.673, 0.623, 0.014, y[0] + 0.004],
			[0.669, 0.619, 0.013, y[0]]]), steel, Vector3.ZERO, rack).rotation.x = -PI * 0.5
	_facing(Vector2(0.17, 0.022), Vector3(-0.21, 1.999, 0.3135), sheet, Rect2(0.13 * RACK_PX, RACK_EXTRAS * RACK_PX, 0.17 * RACK_PX, 0.022 * RACK_PX), RACK_SHEET, rack)
	_facing(Vector2(0.045, 0.022), Vector3(0.235, RACK.filler[0], RACK_FACE + 0.001), sheet, Rect2(0.32 * RACK_PX, RACK_EXTRAS * RACK_PX, 0.045 * RACK_PX, 0.022 * RACK_PX), RACK_SHEET, rack)
	for x in [-0.27, 0.27]:
		for z in [-0.24, 0.24]:
			_box(Vector3(0.05, 0.006, 0.05), Vector3(x, 0.048, z), _mat(Color("b4b8ba"), 0.3), rack, 0.001)
			for k in [-0.0135, 0.0135]:
				_box(Vector3(0.003, 0.03, 0.026), Vector3(x + k, 0.034, z - 0.004), _mat(Color("b4b8ba"), 0.3), rack, 0.001)
			_mesh(Shapes.lathe([[0.0, -0.01], [0.019, -0.01], [0.022, -0.007], [0.022, 0.007], [0.019, 0.01], [0.0, 0.01]], 14), _mat(BLACK, 0.4), Vector3(x, 0.022, z - 0.008), rack).rotation.z = PI * 0.5


## A blank panel, its face at z = 0, held by a screw in each corner.
func _rack_panel(u: Node3D, h: float, c: Color) -> void:
	_box(Vector3(RACK_W, h, 0.012), Vector3(0, 0, -0.006), _mat(c, 0.5), u, 0.0025)
	for x in [-0.269, 0.269]:
		for y in ([-h * 0.5 + 0.022, h * 0.5 - 0.022] if h > 0.07 else [0.0]):
			_rack_screw(Vector3(x, y, 0.001), u)


## A slotted screw in a cup washer.
func _rack_screw(at: Vector3, parent: Node3D) -> void:
	_turned([[0.0072, 0.0], [0.0064, 0.002], [0.0046, 0.001], [0.0042, 0.0028], [0.0, 0.0036]], at, _mat(Color("b4b8ba"), 0.3), parent, 10)
	_box(Vector3(0.0011, 0.0076, 0.0004), at + Vector3(0, 0, 0.0036), _mat(Color("101113")), parent, 0.0).rotation.z = at.x * 40.0 + at.y * 25.0


## A bar to pull a unit out by, on two round mounts.
func _rack_handle(x: float, reach: float, u: Node3D) -> void:
	var chrome := _mat(Color("b4b8ba"), 0.3)
	var points := []
	for s in [-1.0, 1.0]:
		_turned([[0.0098, 0.0], [0.0098, 0.0025], [0.0065, 0.004]], Vector3(x, s * reach, 0.001), chrome, u, 12)
		var bend := [Vector3(x, s * reach, 0.002), Vector3(x, s * reach, 0.024), Vector3(x, s * (reach - 0.0025), 0.0315), Vector3(x, s * (reach - 0.010), 0.034)]
		if s > 0.0:
			bend.reverse()
		points.append_array(bend)
	_mesh(Shapes.tube(points, 0.0048, 2, 7), chrome, Vector3.ZERO, u)


## The computer that samples the signal: a display, a keypad, and a row of cards.
func _rack_daq(u: Node3D, lit: Material) -> void:
	var black := _mat(BLACK, 0.4)
	var hole := _mat(Color("101113"))
	var key := _mat(Color("cfcdbf"), 0.5)
	_facing(Vector2(0.242, 0.0605), Vector3(-0.098, 0.060, 0.002), lit, Rect2(0, 712, 640, 160), RACK_LIT, u)
	_bezel(Vector2(0.240, 0.0585), 0.004, 0.007, 0.007, Vector3(-0.098, 0.060, 0.001), black, u)
	# Five keys whose meaning is shown above them on the display.
	for i in 5:
		var at := Vector3(-0.194 + i * 0.048, 0.010, 0.001)
		_box(Vector3(0.030, 0.012, 0.002), at, hole, u, 0.0)
		_box(Vector3(0.0275, 0.0095, 0.007), at + Vector3(0, 0, 0.003), _mat(Color("8b9396"), 0.5), u, 0.002)
	for i in 12:
		var at := Vector3(DAQ_KEYS.x + (i % 4) * 0.026, DAQ_KEYS.y - (i / 4) * 0.025, 0.001)
		_box(Vector3(0.0205, 0.0165, 0.002), at, hole, u, 0.0)
		_box(Vector3(0.018, 0.014, 0.007), at + Vector3(0, 0, 0.003), _mat(Color("8b9396"), 0.5) if i in [3, 11] else key, u, 0.002)
	for i in 3:
		_led(Vector3(DAQ_LAMPS, DAQ_KEYS.y - i * 0.025, 0.002), [GREEN, RED, AMBER][i], [0.0, 0.0, 2.1][i], u)
	# The cards slide into a cage. Each has a lever at both ends to pull it out by.
	_bezel(Vector2(CARD_STEP * 8.0, 0.106), 0.002, 0.004, 0.005, Vector3(0, DAQ_CARDS, 0.001), _mat(Color("6f7475"), 0.3), u)
	for i in 8:
		var x := (i - 3.5) * CARD_STEP
		for y in [-0.0465, 0.0465]:
			_box(Vector3(0.030, 0.007, 0.007), Vector3(x + 0.006, DAQ_CARDS + y, 0.004), black, u, 0.002)
			_turned([[0.0036, 0.0], [0.0034, 0.003], [0.0, 0.0034]], Vector3(x - 0.0195, DAQ_CARDS + y, 0.001), _mat(Color("b4b8ba"), 0.3), u, 10)
		if i == 7:
			continue  # an empty slot, with a blank plate over it
		_led(Vector3(x, DAQ_CARDS + 0.014, 0.002), AMBER if i == 6 else GREEN, [0.0, 4.3, 4.9, 5.6, 6.1, 0.0, 9.0][i], u)
		if i in [1, 2, 3, 4, 5]:  # to look at a signal; it comes in at the back
			_connector(Vector3(x, DAQ_CARDS - 0.012, 0.001), u, false)
		elif i == 0:
			_box(Vector3(0.008, 0.008, 0.005), Vector3(x, DAQ_CARDS - 0.012, 0.002), _mat(Color("9a3a30"), 0.5), u, 0.001)
		else:
			_scsi_socket(Vector3(x, DAQ_CARDS - 0.018, 0.001), u)


## Two drives for 8 mm cartridges. The left one is recording, and the right one
## has pushed its cartridge out.
func _rack_drives(u: Node3D, sheet: Material, lit: Material) -> void:
	var black := _mat(BLACK, 0.4)
	var charcoal := _mat(DRIVE, 0.5)
	var hole := _mat(Color("08090a"))
	for i in 2:
		var o := Vector3(DRIVES[i], DRIVE_Y, 0.001)
		_mesh(Shapes.loft([[DRIVE_SIZE.x - 0.002, DRIVE_SIZE.y - 0.002, 0.003, 0.010], [DRIVE_SIZE.x, DRIVE_SIZE.y, 0.004, 0.008], [DRIVE_SIZE.x, DRIVE_SIZE.y, 0.004, 0.0]], true, false), charcoal, o, u)
		var face := DRIVE_SIZE - Vector2(0.006, 0.006)
		_facing(face, o + Vector3(0, 0, 0.0104), sheet, _area(_band("drives"), Vector2(o.x, o.y), face), RACK_SHEET, u)
		# The door in the slot tips inwards when a cartridge is pushed at it.
		var slot := o + Vector3(0, 0.017, 0.0106)
		_box(Vector3(0.108, 0.023, 0.0006), slot, hole, u, 0.0)
		_bezel(Vector2(0.106, 0.021), 0.002, 0.003, 0.003, slot, black, u)
		if i == 0:
			_box(Vector3(0.104, 0.018, 0.0016), slot + Vector3(0, -0.0008, 0.0008), _mat(Color("3a3d40"), 0.4), u, 0.0006)
		else:
			_box(Vector3(0.095, 0.015, 0.030), slot + Vector3(0, -0.001, 0.0145), _mat(Color("5b5f63"), 0.5), u, 0.0015)
			_box(Vector3(0.072, 0.0095, 0.0006), slot + Vector3(0, -0.001, 0.0297), _mat(PAPER), u, 0.0)
			_box(Vector3(0.072, 0.0018, 0.0004), slot + Vector3(0, 0.0022, 0.0301), _mat(Color("a23b32")), u, 0.0)
		_facing(Vector2(0.0465, 0.0149), o + Vector3(-0.038, -0.017, 0.0110), lit, Rect2(400 + i * 116, 300, 112, 36), RACK_LIT, u)
		_bezel(Vector2(0.0455, 0.0139), 0.001, 0.002, 0.002, o + Vector3(-0.038, -0.017, 0.0104), black, u)
		if i == 0:
			_led(o + Vector3(0.006, -0.017, 0.0115), GREEN, 0.0, u)
			_led(o + Vector3(0.024, -0.017, 0.0115), AMBER, 7.3, u)
		else:
			_led_off(o + Vector3(0.006, -0.017, 0.0115), GREEN, u)
			_led_off(o + Vector3(0.024, -0.017, 0.0115), AMBER, u)
		_box(Vector3(0.020, 0.010, 0.006), o + Vector3(0.052, -0.017, 0.0120), _mat(Color("8b9396"), 0.5), u, 0.002)
	_scsi_socket(Vector3(SCSI_X, 0.008, 0.001), u)
	# The mains switch for both.
	var at := Vector3(0.165, 0.008, 0.001)
	_bezel(Vector2(0.017, 0.028), 0.002, 0.003, 0.004, at, black, u)
	for s in [-1.0, 1.0]:
		_box(Vector3(0.0165, 0.0145, 0.007), at + Vector3(0, s * 0.0065, 0.002), black, u, 0.0015).rotation.x = s * 0.25
	_lamp(Vector3(0.205, 0.008, 0.001), 0.0038, "green", lit, u)


func _rack_patch(u: Node3D) -> void:
	# Two strips of jacks, and cords hanging between some of them: amplifier to mixer,
	# oscillator to mixer, detector to scope, reference to clock, and filter to converter.
	var chrome := _mat(Color("b4b8ba"), 0.3)
	for y in JACK_ROWS:
		_box(Vector3(0.436, 0.026, 0.005), Vector3(0, y, 0.0025), _mat(BLACK, 0.4), u, 0.0015)
	for i in 24:
		_turned([[0.0092, 0.0], [0.0092, 0.0025], [0.0075, 0.0035], [0.0046, 0.0035], [0.0042, 0.0005]], _jack(i), chrome, u, 10)
		_turned([[0.0046, 0.0004], [0.0, 0.0004]], _jack(i), _mat(Color("101113")), u, 8)
	var cords := [[0, 5, "a23b32", 0.105], [2, 16, "d9a62c", 0.10], [13, 20, "2f5d8a", 0.095], [14, 23, "23262b", 0.13], [7, 10, "4e7a4a", 0.085]]
	for n in cords.size():
		var color := _mat(Color(cords[n][2]), 0.5)
		var points := []
		var ends := [_jack(cords[n][0]), _jack(cords[n][1])]
		for e: Vector3 in ends:
			_turned([[0.0066, 0.002], [0.0070, 0.003], [0.0070, 0.021], [0.0060, 0.023], [0.0044, 0.0235], [0.0040, 0.034], [0.0030, 0.036]], e, color, u, 10)
			_turned([[0.0073, 0.0065], [0.0073, 0.0085]], e, chrome, u, 12)
		# Each hangs in its own plane, so that they pass in front of each other.
		var front := 0.047 + n * 0.0085
		var start: Vector3 = ends[0] + Vector3(0, 0, 0.034)
		var end: Vector3 = ends[1] + Vector3(0, 0, 0.034)
		points.append(start)
		for k in [0.03, 0.12, 0.3, 0.5, 0.7, 0.88, 0.97]:
			var p: Vector3 = start.lerp(end, k)
			p.y -= cords[n][3] * (1.0 - pow(absf(2.0 * k - 1.0), 2.6))
			p.z = front
			points.append(p)
		points.append(end)
		_mesh(Shapes.tube(points, 0.0036, 3, 6), color, Vector3.ZERO, u)


func _jack(i: int) -> Vector3:
	return Vector3(-0.198 + (i % 12) * 0.036, JACK_ROWS[i / 12], 0.005)


func _rack_scope(u: Node3D, lit: Material) -> void:
	var black := _mat(BLACK, 0.4)
	# A deep hood around the tube keeps the ceiling lights off it.
	var tube := Vector3(-0.122, 0.036, 0.001)
	_mesh(Shapes.loft([[0.160, 0.160, 0.030, 0.001], [0.172, 0.172, 0.032, 0.026], [0.176, 0.176, 0.034, 0.028], [0.184, 0.184, 0.034, 0.026], [0.190, 0.190, 0.030, 0.006], [0.198, 0.198, 0.016, 0.004],
		[0.198, 0.198, 0.016, 0.0]], false, false), black, tube, u)
	_facing(Vector2(0.166, 0.166), tube + Vector3(0, 0, 0.002), lit, Rect2(0, 0, 400, 400), RACK_LIT, u)
	for x in [-0.091, 0.091]:
		for y in [-0.091, 0.091]:
			_turned([[0.0032, 0.0], [0.0028, 0.0012], [0.0, 0.0014]], tube + Vector3(x, y, 0.004), _mat(Color("b4b8ba"), 0.3), u, 10)
	for i in 4:
		_knob(Vector3(SCOPE_KNOBS + i * 0.046, -0.105, 0.001), 0.0095, u, [-0.6, 0.3, 0.0, 0.9][i])
	for i in 2:
		_rack_meter(Vector3([0.044, 0.158][i], 0.085, 0.001), Rect2(400, i * 150, 220, 148), u, lit)
		_knob(Vector3([0.044, 0.158][i], -0.025, 0.001), 0.017, u, [-1.575, 0.0][i])  # 2 V and 50 us, as on the screen
	_toggle(Vector3(0.020, -0.108, 0.001), true, false, u)
	_lamp(Vector3(0.053, -0.108, 0.001), 0.0038, "amber", lit, u)
	for x in [0.100, 0.145, 0.190]:
		_connector(Vector3(x, -0.108, 0.001), u, false)


## A needle meter. The needle hangs from a pivot behind the cover at the bottom.
func _rack_meter(at: Vector3, face: Rect2, u: Node3D, lit: Material) -> void:
	var black := _mat(BLACK, 0.4)
	_facing(Vector2(0.092, 0.062), at + Vector3(0, 0.004, 0.002), lit, face, RACK_LIT, u)
	_mesh(Shapes.loft([[0.090, 0.066, 0.004, 0.001], [0.091, 0.067, 0.005, 0.011], [0.097, 0.073, 0.008, 0.012], [0.104, 0.080, 0.010, 0.009], [0.104, 0.080, 0.010, 0.0]], false, false),
		black, at + Vector3(0, 0.002, 0), u)
	_mesh(Shapes.loft([[0.092, 0.017, 0.002, 0.0105], [0.093, 0.019, 0.003, 0.009], [0.093, 0.019, 0.003, 0.0]], true, false), black, at + Vector3(0, -0.0245, 0.001), u)
	_turned([[0.0042, 0.0], [0.0036, 0.0012], [0.0, 0.0014]], at + Vector3(0, -0.0245, 0.0115), _mat(Color("6f7475"), 0.3), u, 12)
	_box(Vector3(0.006, 0.0009, 0.0004), at + Vector3(0, -0.0245, 0.0130), _mat(Color("101113")), u, 0.0).rotation.z = 0.5
	var needle := Node3D.new()
	u.add_child(needle)
	needle.position = at + Vector3(0, -0.028, 0.0065)
	_rod(Vector3.ZERO, Vector3(0, 0.051, 0), 0.0011, _mat(Color("a01f18")), needle, 0.0005)
	needle.rotation.z = 0.8
	_needles.append(needle)
	_moving.append(needle)


func _rack_synth(u: Node3D, lit: Material) -> void:
	# The local oscillator: the frequency in red digits, and a big tuning wheel.
	var black := _mat(BLACK, 0.4)
	var chrome := _mat(Color("b4b8ba"), 0.3)
	_facing(Vector2(0.206, 0.054), Vector3(-0.112, 0.034, 0.002), lit, Rect2(0, 400, 458, 120), RACK_LIT, u)
	_bezel(Vector2(0.204, 0.052), 0.005, 0.007, 0.009, Vector3(-0.112, 0.034, 0.001), black, u)
	for i in 6:
		var at := Vector3(SYNTH_KEYS + i * 0.031, -0.046, 0.001)
		_box(Vector3(0.024, 0.018, 0.002), at, _mat(Color("101113")), u, 0.0)
		_box(Vector3(0.0215, 0.0155, 0.009), at + Vector3(0, 0, 0.003), _mat(Color("cfcdbf") if i != 3 else Color("8b9396"), 0.5), u, 0.0025)
	_led(Vector3(SYNTH_KEYS, -0.022, 0.002), GREEN, 0.0, u)
	_led_off(Vector3(SYNTH_KEYS + 0.062, -0.022, 0.002), AMBER, u)
	# The wheel is spun with a finger in the dimple.
	var wheel := Vector3(0.074, 0.004, 0.001)
	_turned([[0.037, 0.0], [0.037, 0.003], [0.034, 0.004], [0.034, 0.017], [0.032, 0.020], [0.029, 0.021]], wheel, black, u, 36)
	_turned([[0.029, 0.0208], [0.0285, 0.0215], [0.0, 0.0215]], wheel, chrome, u, 36)
	_turned([[0.0072, 0.0], [0.0062, 0.0006], [0.005, 0.0001], [0.0, 0.0]], wheel + Vector3(-0.012, 0.013, 0.0217), _mat(Color("6f7475"), 0.3), u, 14)
	for i in 18:
		var a := i * TAU / 18.0
		_box(Vector3(0.0022, 0.0022, 0.012), wheel + Vector3(cos(a) * 0.0341, sin(a) * 0.0341, 0.0105), _mat(Color("2c2e31"), 0.4), u, 0.0).rotation.z = a
	for y in [0.045, -0.040]:
		_connector(Vector3(0.180, y, 0.001), u, false)


func _rack_notch(u: Node3D, lit: Material) -> void:
	# Three notches for interference, each with a stepped switch and a guarded toggle.
	# The middle one is out, as the hydrogen line is at 70 MHz here.
	for i in 3:
		var x := NOTCH_LEFT + i * NOTCH_STEP
		_pointer(Vector3(x, 0.014, 0.001), [-0.7, 0.0, 1.4][i], u)
		_toggle(Vector3(x, -0.066, 0.001), i != 1, true, u)
		_lamp(Vector3(x + 0.030, -0.066, 0.001), 0.0038, "off" if i == 1 else "green", lit, u)
	_led_off(Vector3(0.180, 0.004, 0.002), RED, u)
	_connector(Vector3(0.180, 0.050, 0.001), u, false)
	_connector(Vector3(0.180, -0.045, 0.001), u, true)


func _rack_amp(u: Node3D, lit: Material) -> void:
	# The amplifier: a bar of lamps for each channel, whose last one flickers.
	var black := _mat(BLACK, 0.4)
	_facing(Vector2(0.166, 0.081), Vector3(-0.120, 0.014, 0.002), lit, Rect2(0, 520, 396, 192), RACK_LIT, u)
	_bezel(Vector2(0.164, 0.079), 0.005, 0.006, 0.007, Vector3(-0.120, 0.014, 0.001), black, u)
	for i in 4:
		_led(Vector3(-0.203 + (43.0 + AMP_LEVELS[i] * 27.0 + 11.0) / 396.0 * 0.166, 0.014 + 0.0405 - (28.0 + i * 45.0) / 192.0 * 0.081, 0.0012),
			AMBER if AMP_LEVELS[i] > 7 else GREEN, [2.3, 5.9, 3.7, 6.7][i], u)
		_knob(Vector3(0.016 + (i % 2) * 0.068, 0.040 - (i / 2) * 0.072, 0.001), 0.0145, u, [-0.4, 0.8, 0.2, -1.1][i])
	# The mains switch, a fuse, and the way out to the notch filter.
	_bezel(Vector2(0.017, 0.028), 0.002, 0.003, 0.004, Vector3(0.166, 0.044, 0.001), black, u)
	for s in [-1.0, 1.0]:
		_box(Vector3(0.0165, 0.0145, 0.007), Vector3(0.166, 0.044 + s * 0.0065, 0.003), _mat(Color("8f3128"), 0.4), u, 0.0015).rotation.x = s * 0.25
	_turned([[0.0085, 0.0], [0.0085, 0.002], [0.0065, 0.003], [0.006, 0.013], [0.005, 0.014], [0.0, 0.014]], Vector3(0.203, 0.044, 0.001), black, u, 16)
	_box(Vector3(0.009, 0.0014, 0.0006), Vector3(0.203, 0.044, 0.0152), _mat(Color("6f7475"), 0.3), u, 0.0)
	_connector(Vector3(0.180, -0.055, 0.001), u, true)


## Left on top of the rack: two log books, a loose folder, and a coil of cable.
func _rack_top(rack: Node3D, sheet: Material) -> void:
	var page := _mat(PAPER)
	var y := 2.025
	for i in 2:
		var book := Node3D.new()
		rack.add_child(book)
		var thick: float = [0.052, 0.040][i]
		book.position = Vector3([-0.120, -0.105][i], y + thick * 0.5, 0.13)
		book.rotation.y = [0.03, -0.09][i]
		y += thick
		var cover := _mat([Color("2f5a45"), Color("7a2d2a")][i], 0.5)
		var worn := _mat([Color("3c6b54"), Color("8b3a35")][i], 0.5)
		# Boards, a rounded spine towards the room, and pages set in from the edges.
		for s in [-1.0, 1.0]:
			_box(Vector3(0.30, 0.003, 0.215), Vector3(0, s * (thick * 0.5 - 0.0015), 0), cover, book, 0.001)
			_box(Vector3(0.298, 0.0022, 0.003), Vector3(0, s * (thick * 0.5 - 0.004), 0.1115), worn, book, 0.0005)
		_box(Vector3(0.288, thick - 0.007, 0.20), Vector3(0, 0, -0.004), page, book, 0.0)
		_mesh(Shapes.loft([[0.296, thick - 0.012, 0.006, 0.0065], [0.300, thick - 0.004, 0.008, 0.003], [0.300, thick - 0.0005, 0.004, 0.0]], true, false), cover, Vector3(0, 0, 0.106), book)
		for x in [-0.125, -0.060, 0.125]:
			_box(Vector3(0.004, thick - 0.008, 0.001), Vector3(x, 0, 0.1125), worn, book, 0.0004)
		_facing(Vector2(0.13, 0.024), Vector3(0.032, 0, 0.1136), sheet, Rect2(0.13 * RACK_PX, (RACK_EXTRAS + 0.026 + i * 0.028) * RACK_PX, 0.13 * RACK_PX, 0.024 * RACK_PX), RACK_SHEET, book)
	# A carton of spares, with the coil leaning on it, tied in two places.
	_box(Vector3(0.150, 0.110, 0.120), Vector3(0.175, 2.080, 0.028), _mat(Color("8d7354")), rack, 0.002)
	_box(Vector3(0.040, 0.0006, 0.121), Vector3(0.175, 2.1352, 0.028), _mat(Color("b09a6e"), 0.5), rack, 0.0)
	_box(Vector3(0.040, 0.030, 0.0006), Vector3(0.175, 2.1202, 0.0884), _mat(Color("b09a6e"), 0.5), rack, 0.0)
	var coil := Node3D.new()
	rack.add_child(coil)
	coil.position = Vector3(0.155, 2.107, 0.127)
	coil.rotation = Vector3(0.95, 0.0, 0.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	var points := []
	for i in 5 * 20 + 1:
		var a := i * TAU / 20.0
		var r := 0.088 + sin(i * 0.36) * 0.005 + rng.randf_range(-0.0004, 0.0004)
		points.append(Vector3(cos(a) * r, -0.013 + i / 100.0 * 0.026 + sin(i * 0.27) * 0.004, sin(a) * r))
	points.append_array([Vector3(0.092, 0.013, 0.026), Vector3(0.101, 0.012, 0.050), Vector3(0.114, 0.008, 0.068)])
	_mesh(Shapes.tube(points, 0.0040, 1, 6), _mat(Color("2c2e31"), 0.4), Vector3.ZERO, coil)
	for a in [0.9, 3.8]:
		var tie := _box(Vector3(0.026, 0.040, 0.011), Vector3(cos(a) * 0.088, 0, sin(a) * 0.088), _mat(Color("d8d4c4"), 0.5), coil, 0.005)
		tie.rotation.y = -a


# --- small parts for the rack ---

## A turned part that faces you: a list of [radius, height above the panel].
func _turned(profile: Array, at: Vector3, m: Material, parent: Node3D, segs := 16) -> void:
	_mesh(Shapes.lathe(profile, segs), m, at, parent).rotation.x = PI * 0.5


## A raised frame around a window `dims` wide.
func _bezel(dims: Vector2, r: float, border: float, height: float, at: Vector3, m: Material, parent: Node3D) -> void:
	var full := dims + Vector2(border, border) * 2.0
	_mesh(Shapes.loft([[dims.x, dims.y, r, 0.0005], [dims.x + 0.001, dims.y + 0.001, r, height], [full.x - 0.002, full.y - 0.002, r + border, height], [full.x, full.y, r + border, height - 0.0015],
		[full.x, full.y, r + border, 0.0]], false, false), m, at, parent)


## An upright label, showing the part of a drawn sheet inside `cut` (pixels).
func _facing(dims: Vector2, at: Vector3, m: Material, cut: Rect2, whole: Vector2i, parent: Node3D) -> void:
	var label := _quad(dims, at, m, parent)
	var uvs: PackedVector2Array = label.arrays[Mesh.ARRAY_TEX_UV]
	for i in uvs.size():
		uvs[i] = (cut.position + uvs[i] * cut.size) / Vector2(whole)
	label.arrays[Mesh.ARRAY_TEX_UV] = uvs


## The part of the printed sheet with the lettering for a unit.
func _rack_cut(unit: String) -> Rect2:
	return Rect2(0, RACK[unit][2] * RACK_PX, RACK_W * RACK_PX, RACK[unit][1] * RACK_PX).grow(-0.0025 * RACK_PX)


## A small round lamp that doesn't blink. It takes its colour from a spot on the
## glowing sheet, so that all of them are drawn together.
func _lamp(at: Vector3, r: float, kind: String, lit: Material, parent: Node3D) -> void:
	_turned([[r * 1.6, 0.0], [r * 1.5, r * 0.5], [r, r * 0.6]], at, _mat(Color("b4b8ba"), 0.3), parent, 14)
	var dome := Shapes.lathe([[r, 0.0], [r * 0.95, r * 0.7], [r * 0.6, r * 1.15], [0.0, r * 1.3]], 12)
	var uvs := PackedVector2Array()
	uvs.resize((dome[Mesh.ARRAY_VERTEX] as PackedVector3Array).size())
	uvs.fill((Vector2(480, 410) + Vector2(LAMPS.keys().find(kind) * 30, 0) + Vector2(10, 10)) / Vector2(RACK_LIT))
	dome[Mesh.ARRAY_TEX_UV] = uvs
	_mesh(dome, lit, at, parent).rotation.x = PI * 0.5


## A lever switch, up or down. Fingers can't knock one between guards.
func _toggle(at: Vector3, up: bool, guarded: bool, parent: Node3D) -> void:
	var chrome := _mat(Color("b4b8ba"), 0.3)
	var tip := at + Vector3(0, 0.0085 if up else -0.0085, 0.023)
	_turned([[0.0070, 0.0], [0.0070, 0.0025], [0.0052, 0.0030], [0.0048, 0.0065], [0.0030, 0.0070]], at, chrome, parent, 12)
	_rod(at + Vector3(0, 0, 0.005), tip, 0.0018, chrome, parent, 0.0030)
	_ball(0.0031, tip, chrome, parent, 8)
	if guarded:
		for x in [-0.0125, 0.0125]:
			_box(Vector3(0.0022, 0.032, 0.022), at + Vector3(x, 0, 0.011), _mat(Color("8f3128"), 0.5), parent, 0.001)


## A coaxial socket, with or without a plug on it.
func _connector(at: Vector3, parent: Node3D, plugged: bool) -> void:
	var chrome := _mat(Color("b4b8ba"), 0.3)
	_turned([[0.0105, 0.0], [0.0105, 0.0020], [0.0075, 0.0025], [0.0062, 0.0025], [0.0062, 0.0130], [0.0050, 0.0135], [0.0048, 0.0040]], at, chrome, parent, 12)
	if plugged:
		_turned([[0.0078, 0.005], [0.0082, 0.006], [0.0082, 0.016], [0.0062, 0.018], [0.0058, 0.028], [0.0046, 0.029]], at, chrome, parent, 12)
		_turned([[0.0048, 0.027], [0.0044, 0.037], [0.0032, 0.040]], at, _mat(Color("26282b"), 0.4), parent, 12)
	else:
		_turned([[0.0050, 0.0042], [0.0022, 0.0042]], at, _mat(Color("d8d4c4"), 0.5), parent, 12)
		_turned([[0.0016, 0.004], [0.0012, 0.0105], [0.0, 0.0105]], at, _mat(Color("a9853f"), 0.3), parent, 8)
		for x in [-0.0068, 0.0068]:
			_box(Vector3(0.0022, 0.0022, 0.0022), at + Vector3(x, 0, 0.0095), chrome, parent, 0.0)


## A wide socket with the plug of a thick cable in it.
func _scsi_socket(at: Vector3, parent: Node3D) -> void:
	_box(Vector3(0.018, 0.040, 0.006), at + Vector3(0, 0, 0.002), _mat(Color("6f7475"), 0.3), parent, 0.002)
	_box(Vector3(0.013, 0.034, 0.018), at + Vector3(0, 0, 0.012), _mat(BLACK, 0.4), parent, 0.003)


## A bar-shaped knob for a switch with steps, turned `aim` from straight up.
func _pointer(at: Vector3, aim: float, parent: Node3D) -> void:
	var black := _mat(BLACK, 0.4)
	_turned([[0.0165, 0.0], [0.0165, 0.003], [0.0145, 0.005], [0.0, 0.005]], at, black, parent, 24)
	var bar := Node3D.new()
	parent.add_child(bar)
	bar.position = at
	bar.rotation.z = -aim
	_mesh(Shapes.loft([[0.0075, 0.034, 0.0030, 0.019], [0.0100, 0.037, 0.0040, 0.0175], [0.0125, 0.039, 0.0050, 0.004]], true, false), black, Vector3(0, 0.0015, 0), bar)
	_box(Vector3(0.0018, 0.013, 0.0006), Vector3(0, 0.0115, 0.0193), _mat(Color("e4e2d4")), bar, 0.0)


func _build_cabinet() -> void:
	# Filing cabinet with a dot-matrix printer on it, paper spilling out behind.
	var cab := Node3D.new()
	add_child(cab)
	cab.position = Vector3(-1.85, 0, -0.38)
	cab.rotation.y = deg_to_rad(18)
	# Everything drawn in this corner is on one sheet: labels, lettering, paper and map.
	var sheet := _drawn(CORNER_SHEET, _draw_corner_sheet)
	var olive := _mat(Color("7f8066"), 0.5)
	var shade := _mat(Color("67684f"), 0.6)
	var gap := _mat(Color("23241d"))
	var steel := _mat(Color("b4b8ba"), 0.25)
	# The carcass: a dark plinth set back, folded side panels, and a lid with a lip.
	_box(Vector3(0.55, 0.06, 0.53), Vector3(0, 0.03, -0.015), _mat(Color("3b3c32"), 0.6), cab, 0.002)
	_mesh(Shapes.loft([[0.572, 1.066, 0.003, 0.272], [0.580, 1.074, 0.006, 0.268], [0.580, 1.074, 0.006, -0.290]]), olive, Vector3(0, 0.593, 0), cab)
	_mesh(Shapes.loft([[0.578, 0.566, 0.008, 1.141, 0.009], [0.586, 0.574, 0.010, 1.138, 0.009], [0.586, 0.574, 0.010, 1.120, 0.009],
		[0.580, 0.568, 0.008, 1.118, 0.009]]), olive, Vector3.ZERO, cab).rotation.x = -PI * 0.5
	for x in [-0.2902, 0.2902]:
		_box(Vector3(0.0012, 1.05, 0.002), Vector3(x, 0.593, 0.238), shade, cab, 0.0)
	_box(Vector3(0.542, 1.052, 0.004), Vector3(0, 0.586, 0.2715), gap, cab, 0.0)
	for i in 4:
		_build_drawer(i, cab, sheet)

	# The lock works all four drawers. Its key has been in there for years.
	var lock := Node3D.new()
	cab.add_child(lock)
	lock.position = Vector3(0.222, 1.056, 0.2895)
	_mesh(Shapes.lathe([[0.0125, 0.0], [0.0125, 0.003], [0.0110, 0.0045], [0.0085, 0.0045], [0.0080, 0.0035], [0.0, 0.0035]], 20), steel, Vector3.ZERO, lock).rotation.x = PI * 0.5
	_box(Vector3(0.0022, 0.0085, 0.014), Vector3(0, 0, 0.010), steel, lock, 0.0005)
	_mesh(Shapes.lathe([[0.0, -0.0011], [0.0085, -0.0011], [0.0092, 0.0], [0.0085, 0.0011], [0.0, 0.0011]], 16), _mat(Color("a98a4a"), 0.3), Vector3(0, 0, 0.0235), lock).rotation.z = PI * 0.5
	var ring := []
	for i in 13:
		ring.append(Vector3(sin(i * TAU / 12.0) * 0.011, cos(i * TAU / 12.0) * 0.011 - 0.012, 0.0285))
	_mesh(Shapes.tube(ring, 0.0008, 2, 5), steel, Vector3.ZERO, lock)
	_box(Vector3(0.011, 0.030, 0.0025), Vector3(0.001, -0.038, 0.0285), _mat(Color("8c2f2a"), 0.5), lock, 0.001).rotation.z = 0.08

	# A postcard under a magnet, on the side towards the desk.
	var card := _cut(Vector2(0.125, 0.0875), Vector3(0.2912, 0.93, 0.09), sheet, Rect2(260, 592, 180, 126), cab)
	card.rotation = Vector3(0, PI * 0.5, 0.05)
	_mesh(Shapes.lathe([[0.012, 0.0], [0.012, 0.004], [0.010, 0.006], [0.0, 0.0065]], 18), _mat(Color("8c2f2a"), 0.4), Vector3(0.2915, 0.968, 0.088), cab).rotation.z = -PI * 0.5
	_cut(Vector2(0.050, 0.0183), Vector3(-0.222, 1.056, 0.2862), sheet, Rect2(460, 592, 120, 44), cab)

	_build_printer(cab, sheet)
	_build_shelf(sheet)


## A drawer front, pressed from sheet steel: a raised rim round a flat panel. The
## third one up was never pushed quite home.
func _build_drawer(i: int, cab: Node3D, sheet: StandardMaterial3D) -> void:
	var front := _mat(Color("8d8e73"), 0.5)
	var steel := _mat(Color("b4b8ba"), 0.25)
	var dull := _mat(Color("96999a"), 0.4)
	var d := Node3D.new()
	cab.add_child(d)
	d.position = Vector3(0, 0.190 + i * 0.2640, 0.036 if i == 2 else 0.0)
	_mesh(Shapes.loft([[0.494, 0.214, 0.007, 0.2835], [0.499, 0.219, 0.009, 0.2870], [0.525, 0.245, 0.007, 0.2870], [0.532, 0.252, 0.007, 0.2835],
		[0.532, 0.252, 0.007, 0.2660]]), front, Vector3.ZERO, d)
	if i == 2:
		_box(Vector3(0.500, 0.200, 0.05), Vector3(0, -0.012, 0.242), _mat(Color("67684f"), 0.6), d, 0.0)
		_box(Vector3(0.470, 0.030, 0.002), Vector3(0.004, 0.109, 0.2585), _mat(Color("c9ae78")), d, 0.0)

	# One plate carries both the card and the pull under it.
	_mesh(Shapes.loft([[0.114, 0.088, 0.007, 0.2862], [0.118, 0.092, 0.009, 0.2850], [0.118, 0.092, 0.009, 0.2830]]), dull, Vector3(0, 0.040, 0), d)
	_cut(Vector2(0.092, 0.0345), Vector3(0, 0.0600, 0.2872), sheet, Rect2(i * 160, 532, 160, 52), d)
	_mesh(Shapes.loft([[0.090, 0.0325, 0.002, 0.2872], [0.092, 0.0345, 0.003, 0.2890], [0.098, 0.0405, 0.005, 0.2890], [0.101, 0.0435, 0.006, 0.2860]], false, false),
		steel, Vector3(0, 0.0600, 0), d)
	# The pull is a pressed cup, open underneath for the fingers.
	var rows: Array[PackedVector3Array] = []
	for p: Vector2 in [Vector2(0.036, 0), Vector2(0.0345, 0.010), Vector2(0.0315, 0.0165), Vector2(0.0265, 0.0200), Vector2(0.0200, 0.0215), Vector2(0.0100, 0.0220), Vector2(0.0075, 0.0200)]:
		var row := PackedVector3Array()
		for k: float in [-1.0, -0.985, -0.95, -0.9, -0.85, -0.5, 0.0, 0.5, 0.85, 0.9, 0.95, 0.985, 1.0]:
			var deep := sqrt(maxf(0.0, 1.0 - pow(maxf(0.0, (absf(k) - 0.85) / 0.15), 2.0)))
			row.append(Vector3(k * 0.049, p.x - 0.004 * (1.0 - deep), 0.2858 + p.y * deep))
		rows.append(row)
	_mesh(Shapes.grid(rows), _mat(Color("a4a7a6"), 0.3), Vector3.ZERO, d)
	_box(Vector3(0.094, 0.024, 0.001), Vector3(0, 0.010, 0.2866), _mat(Color("2b2c28")), d, 0.0)
	# The thumb latch, in its slot.
	_box(Vector3(0.026, 0.017, 0.002), Vector3(0.082, 0.020, 0.2838), _mat(Color("2b2c28")), d, 0.0005)
	_box(Vector3(0.014, 0.012, 0.009), Vector3(0.079, 0.020, 0.2870), steel, d, 0.002)


## A wide 24-pin printer, fed with fan-folded paper by its tractors.
func _build_printer(cab: Node3D, sheet: StandardMaterial3D) -> void:
	var beige := _mat(BEIGE, 0.55)
	var lower := _mat(Color("c2b798"), 0.55)
	var trim := _mat(BEIGE_DARK, 0.6)
	var line := _mat(Color("4d483b"))
	var black := _mat(BLACK, 0.4)
	var smoke := _mat(Color("3b3730"), 0.25)
	var steel := _mat(Color("b4b8ba"), 0.25)
	var pr := Node3D.new()
	cab.add_child(pr)
	pr.position = Vector3(0, 1.141, 0.05)
	for x in [-0.21, 0.21]:
		for z in [-0.13, 0.13]:
			_cylinder(0.014, 0.008, Vector3(x, 0.004, z), _mat(BLACK), pr, -1.0, 14)
	# The lower case, a seam, and the upper case with its sloping front.
	_mesh(Shapes.loft([[0.500, 0.340, 0.018, 0.047], [0.500, 0.340, 0.018, 0.016], [0.488, 0.328, 0.016, 0.007]]), lower, Vector3.ZERO, pr).rotation.x = -PI * 0.5
	_mesh(Shapes.loft([[0.496, 0.336, 0.016, 0.050], [0.496, 0.336, 0.016, 0.046]], false, false), line, Vector3.ZERO, pr).rotation.x = -PI * 0.5
	_mesh(Shapes.loft([[0.478, 0.212, 0.012, 0.106, 0.050], [0.486, 0.222, 0.015, 0.103, 0.050], [0.498, 0.334, 0.018, 0.057, 0.002],
		[0.501, 0.341, 0.019, 0.053, 0.0], [0.501, 0.341, 0.019, 0.049, 0.0]]), beige, Vector3.ZERO, pr).rotation.x = -PI * 0.5

	# Under the smoked lid is the print head. The platen turns in the opening behind.
	_mesh(Shapes.loft([[0.420, 0.046, 0.010, 0.133, 0.012], [0.428, 0.060, 0.013, 0.130, 0.007], [0.436, 0.088, 0.014, 0.112, -0.002], [0.438, 0.092, 0.014, 0.105, -0.002]]),
		smoke, Vector3.ZERO, pr).rotation.x = -PI * 0.5
	_box(Vector3(0.060, 0.003, 0.006), Vector3(0, 0.1125, 0.046), black, pr, 0.001)
	_box(Vector3(0.440, 0.001, 0.090), Vector3(0, 0.1065, -0.095), _mat(Color("1d1e1c")), pr, 0.0)
	_mesh(Shapes.lathe([[0.0, -0.215], [0.020, -0.215], [0.020, 0.215], [0.0, 0.215]], 24), _mat(Color("2f302f"), 0.6), Vector3(0, 0.110, -0.078), pr).rotation.z = PI * 0.5
	for side in [-1.0, 1.0]:
		_box(Vector3(0.010, 0.030, 0.092), Vector3(side * 0.225, 0.116, -0.094), beige, pr, 0.003)
		# Bail arms, and the tractors with their flip-up covers and sprocket pins.
		_rod(Vector3(side * 0.196, 0.108, -0.074), Vector3(side * 0.196, 0.140, -0.050), 0.0022, steel, pr)
		_box(Vector3(0.036, 0.020, 0.052), Vector3(side * 0.158, 0.114, -0.122), trim, pr, 0.003)
		_box(Vector3(0.032, 0.005, 0.048), Vector3(side * 0.158, 0.1285, -0.122), beige, pr, 0.002)
	_rod(Vector3(-0.198, 0.140, -0.050), Vector3(0.198, 0.140, -0.050), 0.0024, steel, pr)
	for x in [-0.105, 0.0, 0.105]:
		_mesh(Shapes.lathe([[0.0, -0.009], [0.0055, -0.009], [0.0066, -0.007], [0.0066, 0.007], [0.0055, 0.009], [0.0, 0.009]], 14), black, Vector3(x, 0.140, -0.050), pr).rotation.z = PI * 0.5
	# The platen knob, ribbed for the fingers.
	var knob := Node3D.new()
	pr.add_child(knob)
	knob.position = Vector3(0.243, 0.098, -0.078)
	knob.rotation.z = -PI * 0.5
	_mesh(Shapes.lathe([[0.010, -0.004], [0.010, 0.006], [0.0185, 0.007], [0.0190, 0.009], [0.0190, 0.026], [0.0170, 0.029], [0.0110, 0.029], [0.0100, 0.027], [0.0, 0.027]], 24), black, Vector3.ZERO, knob)
	for i in 16:
		var rib := _box(Vector3(0.0022, 0.0165, 0.0030), Vector3(cos(i * TAU / 16.0), 0, sin(i * TAU / 16.0)) * 0.0192 + Vector3(0, 0.0175, 0), black, knob, 0.0)
		rib.rotation.y = -i * TAU / 16.0

	# The sloping front: maker's plate, and the control panel.
	var slope := Node3D.new()
	pr.add_child(slope)
	slope.position = Vector3(0, 0.080, 0.1130)
	slope.rotation.x = 0.4115
	_box(Vector3(0.128, 0.003, 0.0205), Vector3(-0.155, 0.0002, 0.022), trim, slope, 0.001)
	_cut(Vector2(0.124, 0.0175), Vector3(-0.155, 0.0027, 0.022), sheet, Rect2(0, 592, 248, 35), slope).rotation.x = -PI * 0.5
	_mesh(Shapes.loft([[0.186, 0.056, 0.005, 0.0012], [0.190, 0.060, 0.006, -0.001]]), trim, Vector3(0.126, 0, 0), slope).rotation.x = -PI * 0.5
	_cut(Vector2(0.178, 0.048), Vector3(0.126, 0.0024, 0), sheet, Rect2(656, 540, 356, 96), slope).rotation.x = -PI * 0.5
	for i in 3:
		_led(Vector3(0.064 + i * 0.026, 0.0024, -0.0100), GREEN if i < 2 else AMBER, 0.0 if i else 3.0, slope)
	for i in 4:
		_box(Vector3(0.024, 0.006, 0.0095), Vector3(0.0635 + i * 0.0415, 0.0035, 0.0055), _mat(Color("a9aaa5") if i else Color("8fa08a"), 0.5), slope, 0.0015)

	# On the right: slots for air, and the power switch by the front.
	for i in 9:
		_box(Vector3(0.0015, 0.020, 0.004), Vector3(0.2502, 0.031, -0.105 + i * 0.010), line, pr, 0.0)
	_box(Vector3(0.002, 0.022, 0.030), Vector3(0.2505, 0.031, 0.105), line, pr, 0.0005)
	_box(Vector3(0.006, 0.016, 0.012), Vector3(0.2510, 0.031, 0.0985), black, pr, 0.001).rotation.y = 0.16
	_box(Vector3(0.006, 0.016, 0.012), Vector3(0.2510, 0.031, 0.1105), black, pr, 0.001).rotation.y = -0.16
	# The printer cable leaves at the back and drops behind the cabinet.
	_box(Vector3(0.050, 0.016, 0.024), Vector3(0.150, 0.032, -0.180), _mat(Color("8f8a79"), 0.55), pr, 0.002)
	_mesh(Shapes.tube([Vector3(0.150, 0.032, -0.190), Vector3(0.170, 0.020, -0.225), Vector3(0.225, 0.006, -0.262), Vector3(0.265, 0.004, -0.300),
		Vector3(0.270, -0.030, -0.349), Vector3(0.262, -0.20, -0.350)], 0.0042), _mat(Color("8f8a79"), 0.55), Vector3.ZERO, pr)
	_build_fanfold(pr, sheet)
	# The end of that paper, with the thread on it. It rises out of the slot; see feed().
	_printout = Node3D.new()
	pr.add_child(_printout)
	_moving.append(_printout)
	var page := _drawn(Vector2i(Sheet.PAGE), func(c: Control) -> void:
		Sheet.draw_paper(c)
		Sheet.draw_thread(c))
	# The last of it, which is blank, stays inside: there is a shelf above.
	var dims := Vector2(0.36, 0.36 * Sheet.PAGE.y / Sheet.PAGE.x)
	_mesh(Shapes.sheet(dims, Rect2(0, 0, 1, 1), func(_x: float, y: float) -> float: return -0.025 * maxf(y, 0.0) * y), page,
		Vector3(0, 0.110 + PAGE_OUT - dims.y * 0.5, -0.0567), _printout)
	feed(0.0)


## The blank paper: up from the pile behind, over the tractors and down to the platen. What
## has been printed comes out in front of that; see _printout.
func _build_fanfold(pr: Node3D, sheet: StandardMaterial3D) -> void:
	var sheets := [
		[Vector2(-0.0850, 0.1310), Vector2(-0.1300, 0.1330), Vector2(-0.1950, 0.1550), Vector2(-0.2300, 0.1050)],
		[Vector2(-0.2300, 0.1050), Vector2(-0.2280, 0.070), Vector2(-0.2300, 0.035), Vector2(-0.1950, 0.016)]]
	var from := Rect2(656, 0, 360, 528)
	var v := 0.0
	for s in sheets:
		var path := PackedVector3Array()
		var length := 0.0
		for i in 11:
			var p: Vector2 = (s[0] as Vector2).bezier_interpolate(s[1], s[2], s[3], i / 10.0)
			path.append(Vector3(0, p.y, p.x))
			if i:
				length += path[i].distance_to(path[i - 1])
		var pixels := minf(length / 0.36 * from.size.x, from.size.y - v)
		var cut := Rect2(from.position.x, from.end.y - v - pixels, from.size.x, pixels)
		_mesh(Shapes.ribbon(path, 0.36, Rect2(cut.position / Vector2(CORNER_SHEET), cut.size / Vector2(CORNER_SHEET))), sheet, Vector3.ZERO, pr)
		v += pixels
	var paper := _mat(PAPER)
	for i in 6:
		_box(Vector3(0.36, 0.0022, 0.130), Vector3([0.0, 0.002, -0.001, 0.001, -0.002, 0.0][i], 0.002 + i * 0.0028, -0.255), paper, pr, 0.0)


## The shelf above: lever-arch files, a bookend and a globe.
func _build_shelf(sheet: StandardMaterial3D) -> void:
	var top := 1.737
	_box(Vector3(0.95, 0.032, 0.258), Vector3(-2.0, top - 0.016, -0.6115), _grained(Color("7a5233"), "wood", 3.0), null, 0.002)
	_box(Vector3(0.95, 0.030, 0.004), Vector3(-2.0, top - 0.016, -0.4815), _mat(Color("80583a"), 0.5), null, 0.0015)
	# Pressed steel brackets, screwed to the wall and to the board.
	var metal := _mat(Color("8f8d80"), 0.5)
	var steel := _mat(Color("b4b8ba"), 0.25)
	for x in [-2.33, -1.67]:
		_box(Vector3(0.028, 0.175, 0.004), Vector3(x, top - 0.1195, -0.747), metal, null, 0.0012)
		_box(Vector3(0.028, 0.004, 0.220), Vector3(x, top - 0.034, -0.638), metal, null, 0.0012)
		_mesh(Shapes.tube([Vector3(x, top - 0.180, -0.745), Vector3(x, top - 0.150, -0.720), Vector3(x, top - 0.066, -0.590), Vector3(x, top - 0.036, -0.560)], 0.0055, 4, 8), metal)
		for y in [0.060, 0.192]:
			_mesh(Shapes.lathe([[0.006, 0.0], [0.005, 0.002], [0.0, 0.003]], 12), steel, Vector3(x, top - y, -0.745)).rotation.x = PI * 0.5

	var spines := [Color("8c2f2a"), Color("2c4a66"), Color("c4bda4"), Color("2f5a45"), Color("2c4a66"), Color("a8802f"), Color("8c2f2a"), Color("2b2e33")]
	var wide := [0.064, 0.064, 0.048, 0.064, 0.066, 0.050, 0.064, 0.064]
	var tall := [0.292, 0.292, 0.286, 0.292, 0.297, 0.288, 0.292, 0.284]
	var pushed := [0.0, -0.004, 0.003, -0.001, 0.0, -0.010, 0.002, -0.003]
	var x := -2.455
	for i in spines.size():
		var b := Node3D.new()
		add_child(b)
		# The last one leans on its neighbour, standing on its lower left edge.
		var lean := 0.13 if i == 7 else 0.0
		x += sin(lean) * tall[i]
		b.position = Vector3(x, top, -0.606 + pushed[i])
		b.rotation.z = lean
		_build_binder(Vector2(wide[i], tall[i]), spines[i], sheet, i, b)
		x += wide[i] + 0.0015

	# A steel bookend keeps the lot from sliding.
	x += 0.012
	var plate := _mat(Color("3e4248"), 0.5)
	_mesh(Shapes.loft([[0.092, 0.078, 0.014, 0.0008], [0.095, 0.081, 0.016, 0.0022], [0.109, 0.095, 0.022, 0.0022], [0.112, 0.098, 0.024, 0.0], [0.112, 0.098, 0.024, -0.0012]]), plate, Vector3(x, top + 0.049, -0.580)).rotation.y = PI * 0.5
	_box(Vector3(0.080, 0.002, 0.100), Vector3(x + 0.039, top + 0.001, -0.580), plate, null, 0.0008)
	_build_globe(Vector3(-1.655, top, -0.6), sheet)


## A lever-arch file standing with its lower left edge at the origin.
func _build_binder(dims: Vector2, c: Color, sheet: StandardMaterial3D, i: int, b: Node3D) -> void:
	var cloth := _mat(c, 0.6)
	var board := _mat(c.lightened(0.06), 0.5)
	var steel := _mat(Color("b4b8ba"), 0.25)
	var mid := Vector3(dims.x * 0.5, dims.y * 0.5, 0)
	# A rounded spine between two boards, and the pages behind it.
	_mesh(Shapes.loft([[dims.x - 0.018, dims.y - 0.008, 0.003, 0.1180], [dims.x - 0.010, dims.y - 0.005, 0.003, 0.1160], [dims.x - 0.006, dims.y - 0.004, 0.003, 0.1120],
		[dims.x - 0.006, dims.y - 0.004, 0.003, 0.0900]], true, false), cloth, mid, b)
	for side in [-1.0, 1.0]:
		_box(Vector3(0.0032, dims.y, 0.228), mid + Vector3(side * (dims.x * 0.5 - 0.0016), 0, -0.004), board, b, 0.0012)
		# Steel shoes, where the corners would wear.
		_box(Vector3(0.0042, 0.0045, 0.022), Vector3(mid.x + side * (dims.x * 0.5 - 0.0019), 0.0022, 0.1000), steel, b, 0.001)
	_box(Vector3(dims.x - 0.010, dims.y - 0.022, 0.190), mid + Vector3(0, -0.006, -0.018), _mat(PAPER), b, 0.0)
	# The card in its holder, and the ring to pull it out by.
	var card := Vector2(minf(0.044, dims.x - 0.018), 0.108)
	_box(Vector3(card.x + 0.004, card.y + 0.004, 0.0014), Vector3(mid.x, dims.y * 0.655, 0.1181), _mat(c.darkened(0.35), 0.4), b, 0.0004)
	_cut(card, Vector3(mid.x, dims.y * 0.655, 0.1198), sheet, Rect2(i * 80, 328, 80, 196), b)
	_mesh(Shapes.lathe([[0.0145, -0.001], [0.0140, 0.0015], [0.0120, 0.0022], [0.0100, 0.0012], [0.0098, 0.0004]], 24), steel, Vector3(mid.x, 0.062, 0.1180), b).rotation.x = PI * 0.5
	_mesh(Shapes.lathe([[0.0102, 0.0], [0.0, 0.0002]], 20), _mat(Color("15161a")), Vector3(mid.x, 0.062, 0.1186), b).rotation.x = PI * 0.5


## A desk globe on a turned wooden foot, tilted in a brass arm.
func _build_globe(foot: Vector3, sheet: StandardMaterial3D) -> void:
	var wood := _mat(Color("5a3d26"), 0.4)
	var brass := _mat(Color("a98a4a"), 0.3)
	_mesh(Shapes.lathe([[0.050, 0.0], [0.052, 0.002], [0.052, 0.007], [0.049, 0.010], [0.046, 0.011], [0.047, 0.014], [0.044, 0.018], [0.030, 0.022], [0.018, 0.027],
		[0.013, 0.033], [0.013, 0.036]], 32), wood, foot)
	_mesh(Shapes.lathe([[0.013, 0.036], [0.017, 0.037], [0.017, 0.040], [0.010, 0.044], [0.0, 0.046]], 24), brass, foot)
	var globe := Node3D.new()
	add_child(globe)
	globe.position = foot + Vector3(0, 0.126, 0)
	globe.rotation.z = deg_to_rad(-23.5)
	var ball := _ball(0.075, Vector3.ZERO, sheet, globe, 40)
	ball.rotation.y = 2.6
	_crop(ball, Rect2(0, 0, 640, 320))
	var arm := []
	for i in 17:
		var a := i / 16.0 * PI - PI * 0.5
		arm.append(Vector3(cos(a), sin(a), 0) * 0.0825)
	_mesh(Shapes.tube(arm, 0.0019, 2, 8), brass, Vector3.ZERO, globe).scale.z = 2.6
	for y in [-0.0785, 0.0785]:
		_cylinder(0.0032, 0.013, Vector3(0, y, 0), brass, globe, -1.0, 12)


## A label facing +Z that shows the part of the corner's sheet inside `cut` (pixels).
func _cut(dims: Vector2, at: Vector3, sheet: StandardMaterial3D, cut: Rect2, parent: Node3D) -> Part:
	var label := _quad(dims, at, sheet, parent)
	_crop(label, cut)
	return label


func _crop(part: Part, cut: Rect2) -> void:
	var uvs: PackedVector2Array = part.arrays[Mesh.ARRAY_TEX_UV]
	for i in uvs.size():
		uvs[i] = (cut.position + uvs[i] * cut.size) / Vector2(CORNER_SHEET)
	part.arrays[Mesh.ARRAY_TEX_UV] = uvs


## Everything drawn for the cabinet, the printer and the shelf.
func _draw_corner_sheet(c: Control) -> void:
	var font := c.get_theme_default_font()
	var ink := Color("35322a")
	var blue := Color("27345a")
	c.draw_rect(Rect2(Vector2.ZERO, c.size), PAPER)
	_draw_map(c, Rect2(0, 0, 640, 320))

	# Cards for the backs of the files.
	for i in 8:
		var at := Vector2(i * 80, 328)
		c.draw_rect(Rect2(at + Vector2(6, 8), Vector2(68, 34)), [Color("8c2f2a"), Color("2c4a66"), Color("6d6552")][[0, 1, 2, 2, 1, 2, 0, 2][i]])
		c.draw_string(font, at + Vector2(0, 32), "R.R.O.", HORIZONTAL_ALIGNMENT_CENTER, 80, 18, PAPER)
		c.draw_string(font, at + Vector2(0, 88), ["SKY", "CAL", "RFI", "LOG", "HI", "OPS", "SKY", "MISC"][i], HORIZONTAL_ALIGNMENT_CENTER, 80, 32, ink)
		for k in 3:
			c.draw_line(at + Vector2(10, 122 + k * 26), at + Vector2(70, 122 + k * 26), Color("a5a28f"), 1.5)
		c.draw_string(font, at + Vector2(0, 118), ["A - F", "Dish 1", "1992", "Night", "21 cm", "Rota", "G - M", ""][i], HORIZONTAL_ALIGNMENT_CENTER, 80, 18, blue)
		c.draw_string(font, at + Vector2(0, 144), ["1991", "Dish 2", "1993", "1994", "", "1994", "1992", "??"][i], HORIZONTAL_ALIGNMENT_CENTER, 80, 18, blue)

	# Cards for the drawers, the maker's plate and the inventory tag.
	for i in 4:
		c.draw_string(font, Vector2(i * 160, 568), ["1978-83", "1984-88", "1989-92", "1993-"][i], HORIZONTAL_ALIGNMENT_CENTER, 160, 32, ink)
	c.draw_rect(Rect2(0, 590, 252, 40), Color("3a3b3a"))
	c.draw_rect(Rect2(5, 597, 25, 25), Color("4d5a78"))
	_write(c, "H", Vector2(10, 617), 21, Color("e4e2d4"))
	_write(c, "HELION", Vector2(38, 618), 23, Color("e4e2d4"))
	_write(c, "Tracer 24", Vector2(142, 618), 21, Color("b8c4a8"))
	c.draw_rect(Rect2(460, 592, 120, 44), Color("b9bab2"))
	c.draw_rect(Rect2(463, 595, 114, 38), ink, false, 1.5)
	c.draw_string(font, Vector2(460, 610), "PROPERTY R.R.O.", HORIZONTAL_ALIGNMENT_CENTER, 120, 12, ink)
	c.draw_string(font, Vector2(460, 630), "00417", HORIZONTAL_ALIGNMENT_CENTER, 120, 18, ink)

	# The printer's control panel.
	c.draw_rect(Rect2(652, 536, 364, 104), Color("3a3b3a"))
	for i in 3:
		c.draw_string(font, Vector2(656 + 26 + i * 52, 552), ["POWER", "READY", "PAPER"][i], HORIZONTAL_ALIGNMENT_CENTER, 56, 13, PAPER)
	c.draw_string(font, Vector2(850, 566), "24 PIN", HORIZONTAL_ALIGNMENT_CENTER, 150, 18, Color("b8c4a8"))
	for i in 4:
		c.draw_string(font, Vector2(656 + 8 + i * 83, 624), ["ON LINE", "LINE", "PAGE", "FONT"][i], HORIZONTAL_ALIGNMENT_CENTER, 90, 15, PAPER)

	# The postcard: a dish on a hill, at dusk.
	c.draw_rect(Rect2(260, 592, 180, 126), Color("e2dfd0"))
	for i in 11:
		c.draw_rect(Rect2(267, 599 + i * 8, 166, 8), Color("34506e").lerp(Color("c9926a"), i / 10.0))
	c.draw_colored_polygon(PackedVector2Array([Vector2(267, 690), Vector2(310, 676), Vector2(370, 672), Vector2(433, 684), Vector2(433, 711), Vector2(267, 711)]), Color("3e4f3a"))
	c.draw_line(Vector2(352, 676), Vector2(352, 650), PAPER, 5.0)
	c.draw_set_transform(Vector2(352, 645), -0.6)
	c.draw_colored_polygon(PackedVector2Array([Vector2(-30, -8), Vector2(30, -8), Vector2(20, 6), Vector2(8, 11), Vector2(-8, 11), Vector2(-20, 6)]), PAPER)
	c.draw_line(Vector2(0, -8), Vector2(0, -26), PAPER, 2.0)
	c.draw_set_transform(Vector2.ZERO)

	# Listing paper with nothing on it yet: green bars and sprocket holes.
	c.draw_rect(Rect2(652, 0, 372, 532), PAPER)
	for i in 22:
		var y := i * 24.0
		c.draw_rect(Rect2(676, y, 320, 12), Color("c3d6bd"))
		for x in [666.0, 1006.0]:
			for k in 2:
				c.draw_circle(Vector2(x, y + 6 + k * 12), 3.2, Color("77735f"), true, -1.0, true)
	for x in [676.0, 996.0]:
		c.draw_line(Vector2(x, 0), Vector2(x, 528), Color("b3af9b"), 1.0)


## The world in two tones, for the globe. Coasts are [longitude, latitude, ...].
func _draw_map(c: Control, r: Rect2) -> void:
	c.draw_rect(r, Color("6f8fa0"))
	var at := func(lon: float, lat: float) -> Vector2:
		return r.position + Vector2((lon + 180.0) / 360.0, (90.0 - lat) / 180.0) * r.size
	for i in 11:
		c.draw_line(at.call(i * 30 - 150, 90), at.call(i * 30 - 150, -90), Color("85a1ae"), 1.0)
	for i in 5:
		c.draw_line(at.call(-180, i * 30 - 60), at.call(180, i * 30 - 60), Color("85a1ae"), 1.0)
	for k in COASTS.size():
		var pts := PackedVector2Array()
		for i in range(0, COASTS[k].size(), 2):
			pts.append(at.call(COASTS[k][i], COASTS[k][i + 1]))
		# Cut the corners twice, for soft coasts. Antarctica has to meet the map's edge.
		for pass_ in (0 if k == 5 else 2):
			var soft := PackedVector2Array()
			for i in pts.size():
				var next := pts[(i + 1) % pts.size()]
				soft.append(pts[i].lerp(next, 0.25))
				soft.append(pts[i].lerp(next, 0.75))
			pts = soft
		c.draw_colored_polygon(pts, [Color("b9ad78"), Color("93a173"), Color("c2a06f"), Color("a9a77a"), Color("bb9468"), Color("d8d8cc"), Color("d8d8cc")][k] if k < 7 else Color("a9a77a"))
		pts.append(pts[0])
		c.draw_polyline(pts, Color("6b6a4c"), 1.2, true)


func _build_walls() -> void:
	# Each group is built facing +Z with the wall at z = 0, and then turned.
	_build_corkboard(_on_wall(Vector3(-2.6, 1.6, 1.0), PI * 0.5))
	var prints := _drawn(RIGHT_SHEET, _draw_right_sheet, true, 2)  # sharp enough to read the chart
	_build_star_chart(_on_wall(Vector3(2.6, 1.6, 0.75), -PI * 0.5), prints)
	_build_whiteboard(_on_wall(Vector3(2.6, 1.6, 2.0), -PI * 0.5), prints)
	_build_extinguisher(_on_wall(Vector3(2.6, 1.08, -0.18), -PI * 0.5), prints)
	var signs := _drawn(BACK_SHEET, _draw_back_sheet)
	_build_clock(_on_wall(Vector3(-1.62, 2.4, -0.75), 0.0), signs)

	# The notice: an enamelled plate held by four screws.
	var notice := _on_wall(Vector3(-1.385, 1.615, -0.75), 0.0)
	var plate := _mat(SIGN_WHITE)
	_mesh(Shapes.halo(Vector2(0.196, 0.166), 0.012, 0.7), _blob, Vector3(0.002, -0.005, 0.0012), notice)
	_mesh(Shapes.loft([[0.197, 0.167, 0.0085, 0.0045], [0.2, 0.17, 0.01, 0.003], [0.2, 0.17, 0.01, 0.0]], true, false), plate, Vector3.ZERO, notice)
	_mesh(Shapes.sheet(Vector2(0.188, 0.158), _portion(SIGN, BACK_SHEET), _level, 1), signs, Vector3(0, 0, 0.0055), notice)
	for x in [-0.091, 0.091]:
		for y in [-0.076, 0.076]:
			_screw(Vector3(x, y, 0.0055), 0.0034, notice)

	_build_door(_on_wall(Vector3(DOOR_X, 0, 4.65), PI))

	# The switch for the ceiling light, by the handle of the door: a plate with a rocker in a recess.
	var sw := _on_wall(SWITCH_AT, PI)
	_mesh(Shapes.loft([[0.074, 0.114, 0.007, 0.009], [0.08, 0.12, 0.009, 0.006], [0.08, 0.12, 0.009, 0.0]], true, false), _mat(BEIGE, 0.5), Vector3.ZERO, sw)
	_box(Vector3(0.034, 0.058, 0.002), Vector3(0, 0, 0.0088), _mat(Color("6d654f")), sw, 0.0)
	_rocker = Node3D.new()
	sw.add_child(_rocker)
	_moving.append(_rocker)
	_rocker.position.z = 0.0105
	_rocker.rotation.x = 0.09
	_box(Vector3(0.03, 0.054, 0.007), Vector3.ZERO, _mat(Color("e0d8c0"), 0.4), _rocker, 0.002)
	for y in [-0.045, 0.045]:
		_screw(Vector3(0, y, 0.009), 0.0032, sw)


## For the long nights: a steel bed in the corner, its head to the wall.
## Somebody got up in a hurry: the phone rang. The pillows and the quilt are built as
## they were left, and can move to their place; see make_bed().
func _build_bed() -> void:
	var bed := Node3D.new()
	_bed = bed
	add_child(bed)
	bed.position = Vector3(BED.get_center().x, 0, BED.get_center().y)
	_crease_noise.seed = 7
	_crease_noise.frequency = 1.0
	_crease_noise.fractal_type = FastNoiseLite.FRACTAL_NONE
	var w := BED.size.x * 0.5
	var l := BED.size.y * 0.5
	var enamel := _mat(Color("8d9288"), 0.4)
	var sheet := _mat(Color("c9c6b8"))
	var flat := Vector3(-PI * 0.5, 0, 0)
	# A bent tube at each end, with bars, on rubber feet. The head is taller.
	for end in [-1.0, 1.0]:
		var top := 0.70 if end < 0.0 else 0.92
		var z: float = end * (l - 0.018)
		var x := w - 0.018
		_mesh(Shapes.tube([Vector3(-x, 0.02, z), Vector3(-x, top * 0.5, z), Vector3(-x, top - 0.09, z), Vector3(-x + 0.026, top - 0.026, z), Vector3(-x + 0.09, top, z),
			Vector3(0, top, z), Vector3(x - 0.09, top, z), Vector3(x - 0.026, top - 0.026, z), Vector3(x, top - 0.09, z), Vector3(x, top * 0.5, z), Vector3(x, 0.02, z)], 0.016, 5, 10), enamel, Vector3.ZERO, bed)
		_rod(Vector3(-x, 0.30, z), Vector3(x, 0.30, z), 0.011, enamel, bed)
		for i in 5:
			var at := (i - 2) * 0.145
			_rod(Vector3(at, 0.30, z), Vector3(at, top, z), 0.007, enamel, bed)
		for side in [-1.0, 1.0]:
			_cylinder(0.021, 0.035, Vector3(side * x, 0.0175, z), _mat(BLACK), bed, -1.0, 12)
	for side in [-1.0, 1.0]:
		_box(Vector3(0.022, 0.045, l * 2.0 - 0.05), Vector3(side * (w - 0.022), 0.285, 0), enamel, bed, 0.004)
	# The mattress, in its sheet.
	var level := func(v: Vector3) -> Vector3: return v
	_mesh(Shapes.cushion(Vector2(w * 2.0 - 0.06, l * 2.0 - 0.08), 0.06, [[0.05, 0.16], [0.02, 0.153], [0.005, 0.135], [0.0, 0.11], [0.0, 0.05], [0.005, 0.02], [0.03, 0.0]], level),
		sheet, Vector3(0, 0.30, 0), bed).rotation = flat
	var rust := _mat(Color("a8604a"))
	var white := _mat(Color("e2dac6"))
	var mustard := _grained(Color("c08a35"), "speck", 5.0)
	# The pillows as they were left, with the cushion on the floor, and shaken out,
	# leaning on the head of the bed. In between they are lifted over each other.
	_pillow(Vector2(0.66, 0.42), rust, [0.22, Vector3(-0.07, 0.605, l - 0.085), Vector3(-2.50, 0.0, 0.10)],
		[0.08, Vector3(-0.01, 0.640, l - 0.075), Vector3(-2.62, 0.0, 0.0)], Vector3(0.0, 0.10, -0.02))
	_pillow(Vector2(0.62, 0.40), white, [0.62, Vector3(0.05, 0.480, l - 0.315), Vector3(-1.72, 0.0, -0.20)],
		[0.08, Vector3(0.01, 0.600, l - 0.205), Vector3(-2.36, 0.0, 0.0)], Vector3(0.0, 0.26, -0.14))
	_pillow(Vector2(0.33, 0.33), mustard, [0.22, Vector3(w + 0.17, 0.012, 0.42), Vector3(-1.50, 0.05, 0.5)],
		[0.12, Vector3(0.0, 0.590, l - 0.345), Vector3(-2.25, 0.0, 0.0)], Vector3(0.24, 0.62, -0.10))
	# The creased sheet, and a plump tartan quilt thrown back from it, showing its lining.
	# Then smoothed out, with its end folded down neatly. The lining stays in view all
	# the way, so that nothing seems to change colour.
	var tartan := _grained(Color.WHITE, "speck", 1.0 / 0.24)
	tartan.albedo_texture = _tartan()
	var foot := func(_u): return QUILT_FOOT
	var low := func(_u): return -0.45
	var high := func(_u): return l - 0.10
	_cloth(_drape(w, low, high, "sheet"), _drape(w, low, high, "smooth sheet"), sheet)
	_cloth(_drape(w, foot, _quilt_edge, "quilt"), _drape(w, foot, func(_u): return QUILT_HEAD, "smooth quilt"), tartan)
	_cloth(_turned_back(w, false), _turned_back(w, true), _mat(Color("c9a77c")))
	_move_bed()
	_shadow(Vector2(w * 2.0 + 0.30, l * 2.0 + 0.30), Vector3(bed.position.x, 0.0024 - TOP, bed.position.z))


## A pillow, a little lumpy, with a dent in the middle where a head has been.
## `left` and `placed` are how deep that is, where the pillow is and how it is turned,
## before and after. On the way it rises by about half of `lift`.
func _pillow(dims: Vector2, m: Material, left: Array, placed: Array, lift: Vector3) -> void:
	var bend := func(v: Vector3, dent: float) -> Vector3:
		var in_dent := exp(-pow(v.x / 0.13, 2.0) - pow(v.y / 0.10, 2.0))
		return Vector3(v.x, v.y, v.z * (1.0 - dent * in_dent) + 0.006 * sin(v.x * 21.0 + v.y * 9.0) + 0.004 * sin(v.x * 47.0 - v.y * 30.0) * smoothstep(0.03, 0.08, v.z))
	var half := minf(dims.x, dims.y) * 0.5
	var profile := []
	for q in [[0.92, 0.114], [0.78, 0.113], [0.64, 0.111], [0.50, 0.107], [0.36, 0.098], [0.24, 0.084], [0.13, 0.066], [0.04, 0.046], [0.0, 0.032], [0.06, 0.014], [0.3, 0.0]]:
		profile.append([q[0] * half, q[1]])
	var from := Transform3D(Basis.from_euler(left[2]), left[1])
	var to := Transform3D(Basis.from_euler(placed[2]), placed[1])
	var mesh := _morph(Shapes.cushion(dims, 0.07, profile, bend.bind(left[0])), Shapes.cushion(dims, 0.07, profile, bend.bind(placed[0])), m)
	_pillows.append({"mesh": mesh, "from": from, "to": to, "over": (from.origin + to.origin) * 0.5 + lift})


## A piece of cloth on the bed, as it was left and in its place.
func _cloth(left: Array, placed: Array, m: Material) -> void:
	_cloths.append(_morph(left, placed, m))


## Something on the bed that can change from one shape to another, made of the same points.
func _morph(from: Array, to: Array, m: Material) -> MeshInstance3D:
	var before := []
	before.resize(Mesh.ARRAY_MAX)
	var after := []
	after.resize(3)  # points, normals and tangents
	for i in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL]:
		before[i] = from[i]
		after[i] = to[i]
	var mesh := ArrayMesh.new()
	mesh.blend_shape_mode = Mesh.BLEND_SHAPE_MODE_NORMALIZED
	mesh.add_blend_shape("placed")
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, before, [after])
	var shown := MeshInstance3D.new()
	shown.mesh = mesh
	shown.material_override = m
	_bed.add_child(shown)
	return shown


## One repeat of a red tartan: broad bands both ways, and thin lines over them.
static func _tartan() -> ImageTexture:
	var px := 128
	var img := Image.create_empty(px, px, false, Image.FORMAT_RGB8)
	var bands := func(i: int) -> Color:
		if absi(i - 32) < 2 or absi(i - 96) < 2:
			return Color("d9b56a")
		return Color("2f4238") if i < 20 or i >= 108 else Color("9a3f30")
	for y in px:
		for x in px:
			# Threads of the two directions alternate, which mixes their colours.
			img.set_pixel(x, y, (bands.call(x) as Color).lerp(bands.call(y), 0.42 if (x + y) % 4 < 2 else 0.58))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


## Where the quilt ends, along the bed: it is pulled down on the side you get out.
## `u` goes from 0 at the wall to 1 at the hem on the open side, here and below.
static func _quilt_edge(u: float) -> float:
	return 0.40 - 0.52 * smoothstep(0.1, 0.8, u) + 0.025 * sin(u * 11.0)


## Creases, from 0 to 1: rounded ridges with soft hollows between them.
func _creases(at: Vector2, size: float) -> float:
	var n := _crease_noise.get_noise_2dv(at / size)
	return exp(-n * n * 14.0)


## How far the top of the quilt is above the sheet when it is smooth. It is stitched into channels.
func _smooth_height(z: float) -> float:
	return smoothstep(QUILT_FOOT, QUILT_FOOT + 0.10, z) * 0.036 * (0.62 + 0.38 * sqrt(absf(sin((z - QUILT_FOOT) * PI / 0.2))))


## The same as it was left.
func _quilt_height(u: float, z: float) -> float:
	# It is bunched up near where it was thrown back.
	var bunched := smoothstep(0.45, 0.0, _quilt_edge(u) - z)
	return _smooth_height(z) + smoothstep(QUILT_FOOT, QUILT_FOOT + 0.10, z) * (0.012 + 0.030 * bunched) * _creases(Vector2(u * 0.9 + z * 0.5, z * 0.8 - u * 0.2), 0.42)


## The line cloth follows across the bed: from the wall, over the mattress, and down.
func _across(w: float) -> Array[Vector2]:
	var line: Array[Vector2] = [Vector2(-w + 0.022, 0.38), Vector2(-w + 0.026, 0.44), Vector2(-w + 0.055, 0.466)]
	for i in 33:
		line.append(Vector2(lerpf(-w + 0.08, w - 0.075, i / 32.0), 0.468))
	line.append_array([Vector2(w - 0.055, 0.466), Vector2(w - 0.028, 0.452), Vector2(w - 0.016, 0.425), Vector2(w - 0.010, 0.395),
		Vector2(w - 0.006, 0.36), Vector2(w - 0.002, 0.32), Vector2(w + 0.002, 0.285), Vector2(w + 0.004, 0.25)])
	return line


## A point of cloth that is `up` above the line at `q`, or outside it where it hangs.
func _lie(q: Vector2, z: float, up: float) -> Vector3:
	var side := clampf((0.47 - q.y) / 0.05, 0.0, 1.0)
	var hang := clampf((0.45 - q.y) / 0.2, 0.0, 1.0) if q.x > 0.0 else 0.0
	var fold := sin(z * 19.0) + 0.6 * sin(z * 31.0 + 1.3)
	return Vector3(q.x + (up * 0.7 * side if q.x > 0.0 else 0.0) + fold * 0.007 * hang, q.y + up * (1.0 - side) + 0.012 * hang * sin(z * 4.0), z)


## Cloth lying over the bed and hanging down its open side. `from` and `to` give where it
## starts and ends along the bed for each `u`. `kind` is "sheet" or "quilt", either of them
## "smooth". A quilt also hangs down over the foot of the mattress.
func _drape(w: float, from: Callable, to: Callable, kind: String) -> Array:
	var line := _across(w)
	var rows: Array[PackedVector3Array] = []
	var count := 64
	if kind.ends_with("quilt"):
		for down: Vector2 in [Vector2(-0.957, 0.17), Vector2(-0.957, 0.11), Vector2(-0.957, 0.05), Vector2(-0.950, 0.016), Vector2(-0.935, 0.003)]:
			var end := PackedVector3Array()
			for q in line:
				var at := _lie(q, down.x, 0.0)
				end.append(Vector3(at.x, minf(at.y, 0.468 - down.y), at.z))
			rows.append(end)
	for j in count + 1:
		var row := PackedVector3Array()
		for i in line.size():
			var u := i / (line.size() - 1.0)
			var z: float = lerpf(from.call(u), to.call(u), float(j) / count)
			var up := 0.0
			match kind:
				"sheet": up = 0.013 * _creases(Vector2(line[i].x * 0.5 + z * 0.8, z * 0.25 - line[i].x * 0.9), 0.26)
				"smooth sheet": up = 0.001
				"quilt": up = _quilt_height(u, z)
				"smooth quilt": up = _smooth_height(z)
			row.append(_lie(line[i], z, up))
		rows.append(row)
	return Shapes.grid(rows, 0.1)


## The end of the quilt, rolled over at its edge and lying back on top of itself.
## When that is `neat`, it is a straight band at the end of the smooth quilt, thick enough
## that the stitching below doesn't show through.
func _turned_back(w: float, neat: bool) -> Array:
	var line := _across(w)
	var rows: Array[PackedVector3Array] = []
	for j in 31:
		var row := PackedVector3Array()
		for i in line.size():
			var u := i / (line.size() - 1.0)
			var edge := QUILT_HEAD if neat else _quilt_edge(u)
			var high := (_smooth_height(edge) if neat else _quilt_height(u, edge)) + 0.034
			if j <= 10:
				# Round the edge, from the sheet up to the top.
				var a := j / 10.0 * PI
				row.append(_lie(line[i], edge + sin(a) * 0.032, high * 0.5 * (1.0 - cos(a))))
			else:
				var k := (j - 10) / 20.0
				var z := edge - k * (0.15 if neat else 0.13 + 0.17 * smoothstep(0.1, 0.8, u) + 0.02 * sin(u * 17.0))
				var above := lerpf(0.034, 0.024, k)
				if not neat:
					above += 0.016 * _creases(Vector2(u * 0.9, z * 0.7 + u * 0.7), 0.30) * sin(k * PI)
				# The last bit bends down to the quilt.
				row.append(_lie(line[i], z, (_smooth_height(edge) if neat else _quilt_height(u, z)) + above * sqrt(maxf(0.0, 1.0 - pow(k, 8.0)))))
		rows.append(row)
	return Shapes.grid(rows, 0.1)


## Beside the bed: a night stand with a lamp that is on, a clock, a book and a mug, and
## a rug to put your feet on.
func _build_night_stand() -> void:
	var n := _on_wall(Vector3(NIGHT_STAND.get_center().x, 0, NIGHT_STAND.end.y), PI)
	var w := NIGHT_STAND.size.x
	var d := NIGHT_STAND.size.y
	var wood := _mat(Color("7d5030"), 0.5)
	var dark := _mat(Color("38281c"), 0.6)
	var brass := _mat(Color("a98a4a"), 0.3)
	var top := 0.56
	_box(Vector3(w, 0.022, d), Vector3(0, top - 0.011, d * 0.5), wood, n, 0.005)
	for x in [-1.0, 1.0]:
		_box(Vector3(0.018, 0.36, d - 0.03), Vector3(x * (w * 0.5 - 0.022), 0.36, d * 0.5), wood, n, 0.002)
		for z in [0.045, d - 0.045]:
			_cylinder(0.011, 0.18, Vector3(x * (w * 0.5 - 0.035), 0.09, z), wood, n, 0.018, 12)
	_box(Vector3(w - 0.05, 0.36, 0.010), Vector3(0, 0.36, 0.022), dark, n, 0.0)
	_box(Vector3(w - 0.05, 0.016, d - 0.035), Vector3(0, 0.188, d * 0.5), wood, n, 0.002)
	_box(Vector3(w - 0.05, 0.016, d - 0.035), Vector3(0, 0.400, d * 0.5), wood, n, 0.002)
	# The drawer, over an open shelf with a few books lying on it.
	_box(Vector3(w - 0.068, 0.124, 0.018), Vector3(0, 0.474, d - 0.022), wood, n, 0.004)
	_ball(0.012, Vector3(0, 0.474, d - 0.002), brass, n, 12)
	var y := 0.196
	for b: Array in [[Color("2c4a66"), 0.034, 0.06], [Color("8c2f2a"), 0.026, -0.10], [Color("a8802f"), 0.030, 0.03]]:
		y = _book(b[0], Vector3(0.20, b[1], 0.145), Vector3(-0.02, y, d * 0.5 + 0.02), b[2], n)

	# The lamp: a glazed foot, a brass neck, and a cloth shade glowing from inside.
	var lamp := Vector3(0.075, top, 0.13)
	_mesh(Shapes.lathe([[0.050, 0.0], [0.052, 0.006], [0.046, 0.012], [0.058, 0.040], [0.062, 0.068], [0.052, 0.100], [0.028, 0.126], [0.016, 0.136], [0.0, 0.137]], 28), _mat(Color("4f7a74"), 0.3), lamp, n)
	_cylinder(0.006, 0.07, lamp + Vector3(0, 0.165, 0), brass, n, -1.0, 10)
	var shade := _glow(Color("ffb765"))
	shade.albedo_color = Color("c99a62")
	shade.emission_energy_multiplier = 0.72
	_shine("bed lamp", shade, shade.albedo_color)
	_mesh(Shapes.lathe([[0.112, 0.175], [0.074, 0.325], [0.071, 0.325], [0.109, 0.175], [0.112, 0.175]], 32), shade, lamp, n)
	for ring in [[0.1125, 0.175], [0.0745, 0.323]]:
		_mesh(Shapes.lathe([[ring[0] - 0.004, ring[1] - 0.002], [ring[0] + 0.001, ring[1] - 0.002], [ring[0] + 0.001, ring[1] + 0.005], [ring[0] - 0.004, ring[1] + 0.005]], 32), _mat(Color("8a5f38")), lamp, n)
	var bulb := _shine("bed lamp", _glow(Color("ffe2b0")), Color("d6d3c8"))
	_ball(0.026, lamp + Vector3(0, 0.225, 0), bulb, n, 14)
	_switched("bed lamp", _omni(n.transform * (lamp + Vector3(0.0, 0.30, 0.10)), Color("ffb468"), 0.75, 2.6))

	# A clock radio that agrees with the clock on the wall, a book face down, and a mug.
	var radio := Node3D.new()
	n.add_child(radio)
	radio.position = Vector3(-0.095, top, 0.10)
	radio.rotation.y = -0.18
	_box(Vector3(0.150, 0.052, 0.085), Vector3(0, 0.028, 0), _mat(Color("2b2622"), 0.5), radio, 0.006)
	_box(Vector3(0.090, 0.032, 0.002), Vector3(-0.018, 0.028, 0.0425), _mat(Color("140907"), 0.3), radio, 0.0)
	_text("3:07", Vector3(-0.018, 0.028, 0.0440), 0.030, Color("ff5a3c"), radio).shaded = false
	_book(Color("5d3a52"), Vector3(0.115, 0.022, 0.170), Vector3(-0.115, top, 0.245), 0.25, n)
	_mesh(Shapes.lathe([[0.0, 0.004], [0.030, 0.0], [0.034, 0.004], [0.036, 0.082], [0.034, 0.084], [0.032, 0.082], [0.031, 0.066], [0.0, 0.066]], 24), _mat(Color("d8c9a4"), 0.4), Vector3(0.10, top, 0.275), n)
	_mesh(Shapes.tube([Vector3(0.134, top + 0.066, 0.275), Vector3(0.158, top + 0.060, 0.275), Vector3(0.160, top + 0.034, 0.275), Vector3(0.134, top + 0.022, 0.275)], 0.0048, 5, 7), _mat(Color("d8c9a4"), 0.4), Vector3.ZERO, n)
	_shadow(Vector2(w + 0.16, d + 0.16), Vector3(n.position.x, 0.0024 - TOP, n.position.z - d * 0.5))

	# The rug: woven in bands, with a fringe at both ends.
	var rug := Node3D.new()
	add_child(rug)
	rug.position = Vector3(-1.22, 0, 3.30)
	rug.rotation.y = 0.05
	var red := _grained(Color("8f4334"), "carpet", 3.4)
	var cream := _grained(Color("cdb98c"), "carpet", 3.4)
	var green := _grained(Color("46584a"), "carpet", 3.4)
	var z := -0.62
	for band: Array in [[red, 0.14], [cream, 0.03], [green, 0.10], [cream, 0.03], [red, 0.64], [cream, 0.03], [green, 0.10], [cream, 0.03], [red, 0.14]]:
		_box(Vector3(0.74, 0.010, band[1]), Vector3(0, 0.005, z + band[1] * 0.5), band[0], rug, 0.0)
		z += band[1]
	var thread := _mat(Color("cdb98c"))
	for i in 38:
		for end in [-1.0, 1.0]:
			_box(Vector3(0.007, 0.004, 0.045), Vector3(-0.36 + i * 0.01946, 0.003, end * 0.640), thread, rug, 0.0).rotation.y = 0.16 * sin(i * 2.1 + end)


## A closed book lying down: covers, spine and pages. Returns the height of its top.
func _book(c: Color, dims: Vector3, at: Vector3, turn: float, parent: Node3D) -> float:
	var b := Node3D.new()
	parent.add_child(b)
	b.position = at
	b.rotation.y = turn
	var cover := _mat(c, 0.6)
	for y in [0.0015, dims.y - 0.0015]:
		_box(Vector3(dims.x, 0.003, dims.z), Vector3(0, y, 0), cover, b, 0.0)
	_box(Vector3(dims.x, dims.y, 0.004), Vector3(0, dims.y * 0.5, dims.z * 0.5), cover, b, 0.0015)
	_box(Vector3(dims.x - 0.008, dims.y - 0.006, dims.z - 0.006), Vector3(0, dims.y * 0.5, 0), _mat(Color("d9d2bb")), b, 0.0)
	return at.y + dims.y


## The way in, behind you: a painted door in a wooden frame, with a sign over it,
## and the skirting on either side.
func _build_door(n: Node3D) -> void:
	var trim := _mat(Color("6b6250"), 0.6)
	var steel := _mat(Color("b4b8ba"), 0.25)
	var d := DOOR
	for x in [-1.0, 1.0]:
		_box(Vector3(0.075, d.y + 0.075, 0.030), Vector3(x * (d.x + 0.075) * 0.5, (d.y + 0.075) * 0.5, 0.015), trim, n, 0.006)
	_box(Vector3(d.x, 0.075, 0.030), Vector3(0, d.y + 0.0375, 0.015), trim, n, 0.006)
	# The frame goes through the wall, with a stop that the door closes against, and a threshold.
	var first := _parts.size()
	for x in [-1.0, 1.0]:
		_box(Vector3(0.02, d.y + 0.02, 0.116), Vector3(x * (d.x + 0.02) * 0.5, (d.y + 0.02) * 0.5, -0.056), trim, n, 0.0)
		_box(Vector3(0.016, d.y, 0.014), Vector3(x * (d.x - 0.016) * 0.5, d.y * 0.5, -0.002), trim, n, 0.002)
	_box(Vector3(d.x, 0.02, 0.116), Vector3(0, d.y + 0.01, -0.056), trim, n, 0.0)
	_box(Vector3(d.x, 0.016, 0.014), Vector3(0, d.y - 0.008, -0.002), trim, n, 0.002)
	_box(Vector3(d.x, 0.012, 0.112), Vector3(0, 0.004, -0.054), steel, n, 0.003)
	# The door hangs from its hinges on the far side, and opens away from you.
	_door = Node3D.new()
	n.add_child(_door)
	_moving.append(_door)
	_door.position = Vector3(d.x * 0.5 - 0.003, 0, -0.052)
	_build_leaf(_door)
	for i in range(first, _parts.size()):
		_parts[i].layers = 1 | STAIRS
	# The fire exit sign, always lit from inside, and what it casts on the wall and the floor.
	var sign_at := Vector3(0, d.y + 0.205, 0.0)
	_box(Vector3(0.40, 0.17, 0.040), sign_at + Vector3(0, 0, 0.020), _mat(Color("d5d3c6"), 0.5), n, 0.005)
	_mesh(Shapes.sheet(Vector2(0.38, 0.15), Rect2(0, 0, 1, 1), _level, 1), _drawn(EXIT_SHEET, _draw_exit_sign, false), sign_at + Vector3(0, 0, 0.0405), n)
	_omni(n.transform * (sign_at + Vector3(0, -0.10, 0.30)), Color("5fe0a0"), 0.08, 2.2)
	# Skirting from the frame to each corner of the room, which is 5.2 m wide.
	var edge := d.x * 0.5 + 0.075
	for x: Vector2 in [Vector2(n.position.x - 2.6, -edge), Vector2(edge, n.position.x + 2.6)]:
		_mesh(Shapes.moulding(_skirting(), x.y - x.x), trim, Vector3((x.x + x.y) * 0.5, 0, 0), n)


## The door itself. It reaches to the left from its hinges at x = 0, and is 4 cm thick.
func _build_leaf(n: Node3D, color := Color("59686b")) -> void:
	var paint := _mat(color, 0.5)
	var groove := _mat(color.darkened(0.33), 0.6)
	var steel := _mat(Color("b4b8ba"), 0.25)
	var mid := -DOOR.x * 0.5 + 0.003
	_box(Vector3(DOOR.x - 0.010, DOOR.y - 0.018, 0.04), Vector3(mid, DOOR.y * 0.5 + 0.004, 0.022), paint, n, 0.002)
	for side in [-1.0, 1.0]:
		var face := Node3D.new()
		n.add_child(face)
		face.position = Vector3(mid, 0, 0.022 + side * 0.02)
		face.rotation.y = 0.0 if side > 0.0 else PI
		for y in [0.62, 1.50]:
			var h := 0.72 if y < 1.0 else 0.80
			_box(Vector3(0.64, h, 0.002), Vector3(0, y, 0.0002), groove, face, 0.0)
			_box(Vector3(0.625, h - 0.015, 0.004), Vector3(0, y, 0.0005), paint, face, 0.0015)
		_box(Vector3(0.80, 0.17, 0.002), Vector3(0, 0.105, 0.0010), steel, face, 0.0008)
		# The handle: a plate with a lever and a keyhole.
		var hand := Vector3(-0.395 * side, 1.03, 0.0)
		_box(Vector3(0.042, 0.20, 0.006), hand + Vector3(0, -0.02, 0.003), steel, face, 0.002)
		_rod(hand + Vector3(0, 0.02, 0.0), hand + Vector3(0, 0.02, 0.050), 0.009, steel, face)
		_rod(hand + Vector3(-0.006 * side, 0.02, 0.046), hand + Vector3(0.115 * side, 0.02, 0.046), 0.0085, steel, face)
		_box(Vector3(0.006, 0.016, 0.001), hand + Vector3(0, -0.07, 0.0064), _mat(BLACK), face, 0.0)
	for y in [0.25, 1.02, 1.80]:
		_cylinder(0.008, 0.09, Vector3(0.0, y, -0.004), steel, n, -1.0, 10)


## Something flat against a wall: +Z leads away from the wall, and y is up.
func _on_wall(at: Vector3, turn: float) -> Node3D:
	var n := Node3D.new()
	add_child(n)
	n.position = at
	n.rotation.y = turn
	return n


func _level(_x: float, _y: float) -> float:
	return 0.0


## A piece of a drawn sheet, from pixels to texture coordinates.
func _portion(r: Rect2, whole: Vector2i) -> Rect2:
	return Rect2(r.position / Vector2(whole), r.size / Vector2(whole))


func _screw(at: Vector3, r: float, parent: Node3D) -> void:
	_mesh(Shapes.lathe([[r, 0.0], [r * 0.85, r * 0.35], [0.0, r * 0.5]], 10), _mat(Color("b4b8ba"), 0.3), at, parent).rotation.x = PI * 0.5
	var slot := _box(Vector3(r * 1.5, r * 0.3, r * 0.2), at + Vector3(0, 0, r * 0.45), _mat(Color("4d4b44")), parent, 0.0)
	slot.rotation.z = at.x * 41.0 + at.y * 67.0  # no two alike


func _build_corkboard(board: Node3D) -> void:
	var size := Vector2(1.36, 0.96)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1994
	_mesh(Shapes.halo(size - Vector2(0.01, 0.01), 0.035), _blob, Vector3(0, -0.012, 0.0012), board)
	_box(Vector3(1.29, 0.89, 0.016), Vector3(0, 0, 0.009), _grained(Color("b98a5a"), "speck", 9.0), board, 0.0)
	# The frame: moulded, and mitred at the corners.
	var wood := _mat(Color("7d5a3a"), 0.5)
	_mesh(Shapes.loft([[1.288, 0.888, 0.0, 0.017], [1.288, 0.888, 0.0, 0.024], [1.294, 0.894, 0.0, 0.026]], false, false), _mat(Color("4f3823"), 0.5), Vector3.ZERO, board)
	_mesh(Shapes.loft([[1.294, 0.894, 0.0, 0.026], [1.302, 0.902, 0.0, 0.0315], [1.318, 0.918, 0.0, 0.034], [1.338, 0.938, 0.0, 0.034],
		[1.352, 0.952, 0.0, 0.031], [1.36, 0.96, 0.0, 0.025], [1.36, 0.96, 0.0, 0.0]], false, false), wood, Vector3.ZERO, board)
	for x in [-1.0, 1.0]:
		for y in [-1.0, 1.0]:
			_box(Vector3(0.044, 0.0009, 0.0008), Vector3(x * 0.663, y * 0.463, 0.0341), _mat(Color("3b2918")), board, 0.0).rotation.z = x * y * PI * 0.25
	# Darker and lighter crumbs in the cork.
	var tones := [Color("7c5530"), Color("8d6337"), Color("cda272")]
	for i in 120:
		var at := Vector3(rng.randf_range(-0.635, 0.635), rng.randf_range(-0.435, 0.435), 0.0174)
		_quad(Vector2(rng.randf_range(0.003, 0.008), rng.randf_range(0.002, 0.005)), at, _mat(tones[i % 3]), board).rotation.z = rng.randf() * PI

	# All the papers come from one drawn sheet. Only the right third shows from the door.
	var sheet := _drawn(PAPER_SHEET, _draw_paper_sheet)
	var red := Color("b8392d")
	var blue := Color("3767a8")
	var yellow := Color("d0a02c")
	var white := Color("dcdac8")
	for p in [
		# [which, width, x, y, tilt, curl, pin]
		["rota", 0.21, 0.455, 0.215, -0.025, 0.013, red],
		["spectrum", 0.268, 0.452, -0.12, 0.03, 0.011, yellow],
		["horn", 0.076, 0.555, -0.335, -0.06, 0.012, null],
		["postcard", 0.15, 0.40, -0.345, -0.05, 0.006, blue],
		["schedule", 0.21, 0.185, 0.2, 0.02, 0.016, blue],
		["photo", 0.152, 0.165, -0.055, -0.045, 0.006, white],
		["again", 0.076, 0.235, -0.215, 0.07, 0.014, null],
		["sky", 0.225, -0.09, 0.265, 0.035, 0.010, red],
		["people", 0.13, -0.06, 0.06, -0.03, 0.005, yellow],
		["calendar", 0.24, -0.40, 0.165, 0.0, 0.008, red],
		["coffee", 0.076, -0.06, -0.085, -0.05, 0.013, null],
		["strip", 0.37, -0.27, -0.27, 0.02, 0.009, blue],
	]:
		var cut: Rect2 = PAPERS[p[0]]
		var dims: Vector2 = cut.size * (p[1] / cut.size.x)
		var paper := Node3D.new()
		board.add_child(paper)
		paper.position = Vector3(p[2], p[3], 0.0185)
		paper.rotation.z = p[4]
		var curl: float = p[5]
		var lean := rng.randf_range(-0.5, 0.5)
		# Held at the top: the bottom comes forward, its corners most of all.
		var lift := func(x: float, y: float) -> float:
			var t := (1.0 - y) * 0.5
			return curl * (t * t * (0.35 + 0.65 * x * x) * (1.0 + lean * x) + 0.12 * absf(x * x * x))
		_mesh(Shapes.halo(dims - Vector2(0.006, 0.006), 0.012 + curl * 0.6, 0.75), _blob, Vector3(0.002, -0.004 - curl * 0.5, 0), paper)
		_mesh(Shapes.sheet(dims, _portion(cut, PAPER_SHEET), lift), sheet, Vector3(0, 0, 0.0016), paper)
		if p[6] == null:
			continue  # sticky notes need no pin
		var places := {"strip": [-0.45, 0.45], "people": [0.36], "spectrum": [0.33]}  # clear of the lettering
		for x in places.get(p[0], [0.0]):
			_push_pin(Vector3(x * dims.x + rng.randf_range(-0.004, 0.004), dims.y * 0.5 - 0.011, 0.0014), p[6], paper, rng)
	# Two spare pins, stuck in where there is room.
	for at in [Vector3(0.61, 0.395, 0.017), Vector3(0.592, 0.402, 0.017)]:
		_push_pin(at, white, board, rng)


func _push_pin(at: Vector3, c: Color, parent: Node3D, rng: RandomNumberGenerator) -> void:
	var pin := _mesh(Shapes.lathe([[0.0056, 0.0], [0.0060, 0.0016], [0.0034, 0.0030], [0.0030, 0.0085], [0.0052, 0.0102], [0.0050, 0.0122], [0.0, 0.0130]], 9),
		_mat(c, 0.3), at, parent)
	pin.rotation = Vector3(PI * 0.5 + rng.randf_range(-0.12, 0.2), 0, rng.randf_range(-0.15, 0.15))


func _build_star_chart(n: Node3D, prints: Material) -> void:
	# A poster between two wooden rails, on a string.
	var wood := _mat(Color("6b4a2e"), 0.5)
	_mesh(Shapes.halo(Vector2(0.89, 0.99), 0.03, 0.8), _blob, Vector3(0, -0.012, 0.0012), n)
	var hang := func(x: float, y: float) -> float:
		return 0.006 * (1.0 - y * y) + 0.002 * x * x
	_mesh(Shapes.sheet(Vector2(0.9, 1.0), _portion(CHART, RIGHT_SHEET), hang), prints, Vector3(0, 0, 0.006), n)
	for y in [-0.5, 0.5]:
		_mesh(Shapes.loft([[0.93, 0.022, 0.004, 0.017], [0.936, 0.028, 0.006, 0.013], [0.936, 0.028, 0.006, 0.001]], true, false), wood, Vector3(0, y, 0), n)
	for x in [-1.0, 1.0]:
		_rod(Vector3(x * 0.3, 0.513, 0.008), Vector3(0, 0.6, 0.008), 0.0012, _mat(PAPER), n)
	_screw(Vector3(0, 0.6, 0.008), 0.005, n)


func _build_whiteboard(n: Node3D, prints: Material) -> void:
	var metal := _mat(Color("b4b8ba"), 0.3)
	var plastic := _mat(Color("8b8e8f"), 0.5)
	_mesh(Shapes.halo(Vector2(1.19, 0.79), 0.035), _blob, Vector3(0, -0.014, 0.0012), n)
	_mesh(Shapes.sheet(Vector2(1.164, 0.764), _portion(BOARD, RIGHT_SHEET), _level, 1), prints, Vector3(0, 0, 0.012), n)
	_mesh(Shapes.loft([[1.156, 0.756, 0.0, 0.0125], [1.158, 0.758, 0.0, 0.018], [1.164, 0.764, 0.0, 0.020], [1.192, 0.792, 0.004, 0.020],
		[1.2, 0.8, 0.006, 0.016], [1.2, 0.8, 0.006, 0.0]], false, false), metal, Vector3.ZERO, n)
	for x in [-0.585, 0.585]:
		for y in [-0.385, 0.385]:
			_box(Vector3(0.036, 0.036, 0.022), Vector3(x, y, 0.0115), plastic, n, 0.004)
			_screw(Vector3(x, y, 0.0225), 0.004, n)
	# The tray, with a lip, four pens and the eraser.
	var y := -0.408
	_box(Vector3(0.62, 0.004, 0.062), Vector3(0.1, y, 0.032), metal, n, 0.0015)
	_box(Vector3(0.62, 0.014, 0.004), Vector3(0.1, y + 0.005, 0.063), metal, n, 0.0015)
	for x in [-0.211, 0.411]:
		_box(Vector3(0.005, 0.016, 0.064), Vector3(x, y + 0.005, 0.033), plastic, n, 0.0015)
	var inks := [Color("2b4a9a"), Color("a8322a"), Color("2c2e31"), Color("2f6b45")]
	for i in 4:
		var x: float = -0.13 + i * 0.125 + (0.02 if i == 2 else 0.0)
		var at := Vector3(x, y + 0.010, 0.027 + (i % 2) * 0.016)
		var pen := Node3D.new()
		n.add_child(pen)
		pen.position = at
		pen.rotation = Vector3(0, [0.03, -0.06, 0.05, -0.02][i], PI * 0.5)
		_mesh(Shapes.lathe([[0.0, -0.058], [0.0065, -0.057], [0.0078, -0.055], [0.0078, 0.022]], 12), _mat(Color("d5d3c6"), 0.5), Vector3.ZERO, pen)
		_mesh(Shapes.lathe([[0.0082, 0.022], [0.0085, 0.055], [0.0075, 0.060], [0.0, 0.0605]], 12), _mat(inks[i], 0.5), Vector3.ZERO, pen)
		_mesh(Shapes.lathe([[0.0080, -0.045], [0.0080, -0.030]], 12), _mat(inks[i], 0.5), Vector3.ZERO, pen)
	_box(Vector3(0.13, 0.014, 0.046), Vector3(0.335, y + 0.010, 0.032), _mat(Color("55585a")), n, 0.002)
	_box(Vector3(0.13, 0.022, 0.048), Vector3(0.335, y + 0.027, 0.032), _mat(Color("2f4a66"), 0.5), n, 0.005)


func _build_clock(clock: Node3D, signs: Material) -> void:
	_mesh(Shapes.halo(Vector2(0.17, 0.17), 0.075, 0.6), _blob, Vector3(-0.006, -0.018, 0.0012), clock)
	var rim := _mat(Color("2b2d2f"), 0.4)
	_mesh(Shapes.lathe([[0.139, 0.0], [0.147, 0.003], [0.1505, 0.010], [0.1510, 0.018], [0.1495, 0.026], [0.1455, 0.0325], [0.1405, 0.0360],
		[0.1365, 0.0365], [0.1335, 0.0345], [0.1322, 0.0300], [0.1320, 0.0150]], 56), rim, Vector3.ZERO, clock).rotation.x = PI * 0.5
	_mesh(Shapes.lathe([[0.1320, 0.0180], [0.1308, 0.0192], [0.1290, 0.0170]], 56), _mat(Color("8f938c"), 0.3), Vector3.ZERO, clock).rotation.x = PI * 0.5
	_mesh(Shapes.disc(0.1315, _portion(CLOCK_FACE, BACK_SHEET), 56), signs, Vector3(0, 0, 0.0165), clock)
	# Seven minutes past ten in the evening. The signal is up at that hour in October; see Console.POSTS.
	var ink := _mat(Color("202224"), 0.4)
	_clock_hand([[0.0052, 0.072], [0.0100, 0.062], [0.0088, 0.0], [0.0100, -0.022]], 7.0 / 60.0 + 10.0, 12.0, 0.0205, ink, clock)
	_clock_hand([[0.0030, 0.108], [0.0066, 0.098], [0.0060, 0.0], [0.0076, -0.026]], 7.0, 60.0, 0.0235, ink, clock)
	_mesh(Shapes.lathe([[0.0085, 0.0165], [0.0085, 0.0250], [0.0, 0.0250]], 20), ink, Vector3.ZERO, clock).rotation.x = PI * 0.5
	_second_hand = Node3D.new()
	clock.add_child(_second_hand)
	_moving.append(_second_hand)
	var red := _mat(Color("a92f25"), 0.4)
	_clock_hand([[0.0012, 0.114], [0.0018, 0.0], [0.0024, -0.012], [0.0056, -0.018], [0.0056, -0.036]], 0.0, 60.0, 0.0270, red, _second_hand)
	_mesh(Shapes.lathe([[0.0056, 0.0255], [0.0056, 0.0285], [0.0044, 0.0295], [0.0, 0.0298]], 20), red, Vector3.ZERO, _second_hand).rotation.x = PI * 0.5


## A flat hand from a list of [width, distance from the centre], tip first, pointing
## at `value` on a dial that has `of` steps.
func _clock_hand(shape: Array, value: float, of: float, z: float, m: Material, parent: Node3D) -> void:
	var a := value / of * TAU
	var along := Vector3(sin(a), cos(a), 0)
	var hand := _mesh(Shapes.loft(shape.map(func(s): return [s[0], 0.0012, 0.0004, s[1]])), m, Vector3(0, 0, z), parent)
	hand.basis = Basis(Vector3.BACK.cross(along), Vector3.BACK, along)


func _build_extinguisher(n: Node3D, prints: Material) -> void:
	# A dry powder extinguisher on its bracket, under a sign.
	var red := _mat(Color("862a20"), 0.3)
	var black := _mat(Color("26282b"), 0.4)
	var metal := _mat(Color("b4b8ba"), 0.3)
	var r := 0.064
	var z := 0.082
	# The bottle is turned a little, with its label towards the door.
	var bottle := Node3D.new()
	n.add_child(bottle)
	bottle.position.z = z
	bottle.rotation.y = 0.55
	_mesh(Shapes.halo(Vector2(0.09, 0.44), 0.05, 0.8), _blob, Vector3(0.0, -0.02, 0.0012), n)
	_box(Vector3(0.04, 0.30, 0.006), Vector3(0, 0.0, 0.004), black, n)
	_box(Vector3(0.040, 0.022, z), Vector3(0, -0.101, z * 0.5), black, n)
	_mesh(Shapes.lathe([[0.0, -0.232], [0.058, -0.232], [0.0625, -0.226], [0.0625, -0.200], [r, -0.198]], 32), black, Vector3.ZERO, bottle)
	_mesh(Shapes.lathe([[r, -0.200], [r, 0.150]], 32), red, Vector3.ZERO, bottle)
	var shoulder := [[0.019, 0.216], [0.020, 0.210], [0.030, 0.206], [0.044, 0.197], [0.055, 0.184], [0.0615, 0.168], [r, 0.151], [r, 0.150]]
	_mesh(Shapes.loft(shoulder.map(func(q): return [q[0] * 1.98, q[0] * 1.98, q[0] * 0.94, q[1]]), false, false, true), red, Vector3.ZERO, bottle).rotation.x = -PI * 0.5
	# The strap that holds it, with a buckle.
	_mesh(Shapes.lathe([[r, -0.111], [r + 0.0022, -0.110], [r + 0.0022, -0.092], [r, -0.091]], 28), black, Vector3.ZERO, bottle)
	_box(Vector3(0.020, 0.024, 0.003), Vector3(-0.030, -0.101, 0.0595), metal, bottle).rotation.y = -0.46
	# The printed label follows the curve.
	var bend := func(x: float, _y: float) -> float:
		return sqrt(1.0 - x * x * 0.64) * (r + 0.0012)
	_mesh(Shapes.sheet(Vector2(r * 1.6, 0.150), _portion(FIRE_LABEL, RIGHT_SHEET), bend, 10), prints, Vector3(0, 0.045, 0.0), bottle)
	# Valve, pressure gauge, carrying handle and lever.
	_mesh(Shapes.lathe([[0.017, 0.212], [0.017, 0.222], [0.0135, 0.224], [0.0135, 0.246], [0.0, 0.247]], 20), metal, Vector3.ZERO, bottle)
	_box(Vector3(0.026, 0.024, 0.040), Vector3(0, 0.236, 0.0), metal, bottle, 0.004)
	_mesh(Shapes.lathe([[0.0125, 0.0], [0.0130, 0.006], [0.0115, 0.008], [0.0, 0.008]], 20), metal, Vector3(0, 0.236, 0.019), bottle).rotation.x = PI * 0.5
	_mesh(Shapes.lathe([[0.0100, 0.0084], [0.0, 0.0085]], 16), _mat(SIGN_WHITE), Vector3(0, 0.236, 0.019), bottle).rotation.x = PI * 0.5
	_box(Vector3(0.0014, 0.008, 0.0008), Vector3(0.0015, 0.2385, 0.0282), _mat(Color("2f6b45")), bottle, 0.0).rotation.z = -0.4
	var grip := [[0.017, 0.004, 0.0015, 0.050], [0.020, 0.006, 0.002, 0.044], [0.020, 0.006, 0.002, -0.030], [0.017, 0.005, 0.002, -0.036]]
	var handle := _mesh(Shapes.loft(grip), black, Vector3(-0.040, 0.244, 0.0), bottle)
	handle.rotation = Vector3(0.10, -PI * 0.5, 0)
	var lever := _mesh(Shapes.loft(grip), red, Vector3(-0.036, 0.270, 0.0), bottle)
	lever.rotation = Vector3(-0.22, -PI * 0.5, 0)
	_box(Vector3(0.012, 0.030, 0.016), Vector3(0.004, 0.256, 0.0), black, bottle, 0.002)
	_mesh(Shapes.tube([Vector3(0.012, 0.257, 0.010), Vector3(0.022, 0.248, 0.013), Vector3(0.014, 0.238, 0.013), Vector3(0.006, 0.247, 0.012), Vector3(0.012, 0.257, 0.010)], 0.0012, 4, 5),
		_mat(Color("d0a02c"), 0.4), Vector3.ZERO, bottle)
	# The hose, clipped to the side.
	_mesh(Shapes.tube([Vector3(0.010, 0.236, 0.0), Vector3(0.050, 0.232, 0.006), Vector3(0.083, 0.185, 0.012), Vector3(0.081, 0.08, 0.010), Vector3(0.077, -0.04, 0.008)], 0.0075, 5, 10),
		black, Vector3.ZERO, bottle)
	_mesh(Shapes.lathe([[0.0, -0.110], [0.0125, -0.110], [0.0120, -0.090], [0.0090, -0.060], [0.0095, -0.036], [0.0, -0.034]], 16), black, Vector3(0.077, 0, 0.008), bottle)
	_box(Vector3(0.020, 0.012, 0.022), Vector3(0.069, -0.02, 0.006), metal, bottle, 0.002)
	# The sign.
	_mesh(Shapes.halo(Vector2(0.146, 0.196), 0.012, 0.7), _blob, Vector3(0.002, 0.475, 0.0012), n)
	_box(Vector3(0.15, 0.2, 0.003), Vector3(0, 0.48, 0.0015), _mat(SIGN_WHITE), n, 0.001)
	_mesh(Shapes.sheet(Vector2(0.144, 0.194), _portion(FIRE_SIGN, RIGHT_SHEET), _level, 1), prints, Vector3(0, 0.48, 0.0042), n)


func _build_lights() -> void:
	var env := Environment.new()
	_env = env
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("050b14")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("7f93a0")
	env.ambient_light_energy = 0.2
	# Haze over the far landscape; far too thin to show indoors.
	env.fog_enabled = true
	env.fog_light_color = Color("23465a")
	env.fog_density = 0.0045
	env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	# Only one light casts shadows: a second one makes the renderer draw most of
	# the room again. The tube's shape the whole room.
	var tube := _omni(Vector3(1.2, 2.5, 1.5), Color("d6e6d2"), 0.8, 6.0)
	tube.shadow_enabled = true
	var view := get_viewport()
	_switched("ceiling light", tube)
	# The fittings are set into the ceiling, so it only gets what the room throws back up.
	var upward := _omni(Vector3(0.7, 0.6, 1.8), Color("d6dfce"), 0.8, 5.0)
	upward.omni_attenuation = 0.5
	upward.light_specular = 0.0
	_switched("ceiling light", upward)
	view.positional_shadow_atlas_size = 4096
	view.set_positional_shadow_atlas_quadrant_subdiv(0, Viewport.SHADOW_ATLAS_QUADRANT_SUBDIV_1)
	view.set_positional_shadow_atlas_quadrant_subdiv(1, Viewport.SHADOW_ATLAS_QUADRANT_SUBDIV_1)
	tube.shadow_blur = 2.0
	tube.shadow_opacity = 0.65
	_omni(SCREEN_AT + Vector3(0, 0.0, 0.35), Color("c4ded2"), 0.22, 1.5)
	var lamp := SpotLight3D.new()
	lamp.position = Vector3(-0.735, 1.18, -0.165)
	lamp.light_color = Color("ffc27a")
	lamp.light_energy = 1.35
	lamp.spot_range = 1.8
	lamp.spot_angle = 58.0
	lamp.spot_angle_attenuation = 0.6
	add_child(lamp)
	lamp.look_at(Vector3(-0.6, TOP, 0.0))
	_switched("desk lamp", lamp)
	_switched("desk lamp", _omni(Vector3(-0.7, 1.05, 0.0), Color("ffc27a"), 0.32, 1.6))
	# What the lamp by the bed throws back off the walls. Without it, the pillows lose
	# their colour as they are turned away from the lamp.
	var bounce := _omni(Vector3(-1.4, 1.3, 2.4), Color("ffbe80"), 0.36, 2.8)
	bounce.omni_attenuation = 0.5
	bounce.light_specular = 0.0
	_switched("bed lamp", bounce)
	for n in find_children("*", "Light3D", true, false):
		if not n is DirectionalLight3D:
			n.light_cull_mask = 1 | OVERHEAD
	tube.light_cull_mask = 1
	upward.light_cull_mask = OVERHEAD


## Makes a light go on and off with one of LIGHTS.
func _switched(light: String, source: Light3D) -> void:
	_lights[light].lights.append([source, source.light_energy])


# --- the stairs and the roof ---

## Height of the stairs at `z`, as a slope: what you walk on.
static func climb(z: float) -> float:
	return clampf((z - FIRST_STEP) / TREAD + 0.5, 0.0, STEPS) * ROOF / STEPS


## Height of the ceiling over them. It rises along with the steps.
static func _stair_ceiling(z: float) -> float:
	return minf(2.55 + maxf(0.0, z - 6.2) * ROOF / STEPS / TREAD, ROOF + 2.26)


## A flat piece with these four corners, in order, seen from the side that `out` points to.
func _facet(a: Vector3, b: Vector3, c: Vector3, d: Vector3, out: Vector3, m: Material) -> void:
	var normal := (c - a).cross(b - a).normalized()
	var verts := PackedVector3Array([a, b, c, a, c, d])
	if normal.dot(out) < 0.0:
		normal = -normal
		verts = PackedVector3Array([a, c, b, a, d, c])
	var normals := PackedVector3Array()
	normals.resize(6)
	normals.fill(normal)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	_mesh(arrays, m, Vector3.ZERO, _beyond)


## A concrete staircase between painted walls: dark up to the height of your chest, as in
## any public building, and light above.
func _build_stairs() -> void:
	var first := _parts.size()
	var n := _beyond
	var concrete := _grained(Color("8b8c86"), "speck", 3.0)
	var nose := _mat(Color("2c2e30"), 0.7)
	var dado := _mat(Color("6c7f74"), 0.45)
	var cream := _mat(Color("c4bfa6"), 0.8)
	var line := _mat(Color("4c5c53"), 0.5)
	var steel := _mat(Color("b4b8ba"), 0.3)
	var wide := WELL.y - WELL.x
	var mid := (WELL.x + WELL.y) * 0.5
	_box(Vector3(wide, 0.1, FIRST_STEP + 0.05 - DOORWAY - 0.055), Vector3(mid, -0.05, (FIRST_STEP + 0.05 + DOORWAY + 0.055) * 0.5), concrete, n, 0.0)
	var rise := ROOF / STEPS
	for i in STEPS:
		var z := FIRST_STEP + i * TREAD
		var deep := TREAD + 0.03 if i < STEPS - 1 else EXIT - z
		_box(Vector3(wide, rise, deep), Vector3(mid, (i + 0.5) * rise, z + deep * 0.5), concrete, n, 0.004)
		_box(Vector3(wide, 0.032, 0.036), Vector3(mid, (i + 1) * rise - 0.0145, z + 0.0155), nose, n, 0.003)

	# The side walls, in pieces between the places where the floor or the ceiling bends.
	var bends := [DOORWAY + 0.05, FIRST_STEP - TREAD * 0.5, 6.2, FIRST_STEP + (STEPS - 0.5) * TREAD, 6.2 + (ROOF - 0.29) * TREAD / rise, EXIT - 0.1]
	for x in [WELL.x, WELL.y]:
		var out := Vector3(1.0 if x == WELL.x else -1.0, 0, 0)
		for i in bends.size() - 1:
			var a: float = bends[i]
			var b: float = bends[i + 1]
			var band := func(low: Callable, high: Callable, m: Material) -> void:
				_facet(Vector3(x, low.call(a), a), Vector3(x, high.call(a), a), Vector3(x, high.call(b), b), Vector3(x, low.call(b), b), out, m)
			band.call(func(z: float) -> float: return climb(z) - 0.3, func(z: float) -> float: return climb(z) + 1.16, dado)
			band.call(func(z: float) -> float: return climb(z) + 1.16, func(z: float) -> float: return climb(z) + 1.185, line)
			band.call(func(z: float) -> float: return climb(z) + 1.185, _stair_ceiling, cream)
	for i in bends.size() - 1:
		var a: float = bends[i]
		var b: float = bends[i + 1]
		_facet(Vector3(WELL.x, _stair_ceiling(a), a), Vector3(WELL.y, _stair_ceiling(a), a), Vector3(WELL.y, _stair_ceiling(b), b), Vector3(WELL.x, _stair_ceiling(b), b), Vector3.DOWN, cream)
	# The back of the wall that the door is in.
	var z := DOORWAY + 0.055
	var from := DOOR_X - DOOR.x * 0.5
	var to := DOOR_X + DOOR.x * 0.5
	for r: Rect2 in [Rect2(WELL.x, 0, from - WELL.x, 2.55), Rect2(to, 0, WELL.y - to, 2.55), Rect2(from, DOOR.y, DOOR.x, 2.55 - DOOR.y)]:
		_facet(Vector3(r.position.x, r.position.y, z), Vector3(r.end.x, r.position.y, z), Vector3(r.end.x, r.end.y, z), Vector3(r.position.x, r.end.y, z), Vector3.BACK, cream)

	# And the inside of the one with the way out. The moon doesn't light this side.
	z = EXIT - 0.102
	for r: Rect2 in [Rect2(WELL.x, 0, from - WELL.x, 2.3), Rect2(to, 0, WELL.y - to, 2.3), Rect2(from, EXIT_HIGH, DOOR.x, 2.3 - EXIT_HIGH)]:
		_facet(Vector3(r.position.x, ROOF + r.position.y, z), Vector3(r.end.x, ROOF + r.position.y, z), Vector3(r.end.x, ROOF + r.end.y, z), Vector3(r.position.x, ROOF + r.end.y, z), Vector3.FORWARD, cream)

	# A handrail on your right as you go up. The door rests against the wall in front of it.
	var rail := WELL.x + 0.075
	var low := Vector3(rail, climb(FIRST_STEP) + 0.92, FIRST_STEP)
	var top := FIRST_STEP + (STEPS - 0.5) * TREAD
	var high := Vector3(rail, climb(top) + 0.92, top)
	_mesh(Shapes.tube([low + Vector3(-0.07, 0, -0.03), low + Vector3(-0.01, 0, -0.03), low, high, high + Vector3(0, 0.0, 0.42), high + Vector3(-0.07, 0, 0.45)], 0.019, 3, 10), steel, Vector3.ZERO, n)
	for i in 5:
		var at := low.lerp(high, (i + 0.4) / 4.8)
		_rod(at, at + Vector3(0, -0.06, 0), 0.007, steel, n)
		_rod(at + Vector3(0, -0.06, 0), at + Vector3(-0.075, -0.06, 0), 0.007, steel, n)

	# The door that leads down and out, on the landing. It is shut.
	var down := Node3D.new()
	n.add_child(down)
	down.position = Vector3(WELL.y, 0, 5.31)
	down.rotation.y = -PI * 0.5
	var grey := _mat(Color("7a8386"), 0.5)
	for side in [-1.0, 1.0]:
		_box(Vector3(0.06, 2.06, 0.03), Vector3(side * 0.43, 1.03, 0.012), line, down, 0.004)
	_box(Vector3(0.92, 0.06, 0.03), Vector3(0, 2.05, 0.012), line, down, 0.004)
	_box(Vector3(0.79, 2.0, 0.02), Vector3(0, 1.01, 0.004), grey, down, 0.002)
	for side in [-1.0, 1.0]:
		_box(Vector3(0.03, 0.09, 0.05), Vector3(side * 0.31, 1.0, 0.035), steel, down, 0.004)
	_rod(Vector3(-0.31, 1.0, 0.06), Vector3(0.31, 1.0, 0.06), 0.013, _mat(Color("a8322a"), 0.4), down)

	# The lamps: a plain one below, and a red one above, so that you keep your night vision.
	for lamp in [[Vector3(mid, 2.55, 5.3), Color("ffe2b0"), 1.3], [Vector3(mid, ROOF + 2.26, 10.75), RED, 0.8]]:
		var at: Vector3 = lamp[0]
		_cylinder(0.10, 0.03, at + Vector3(0, -0.015, 0), nose, n)
		var glass := _glow(lamp[1])
		glass.emission_energy_multiplier = lamp[2]
		_ball(0.075, at + Vector3(0, -0.035, 0), glass, n).scale.y = 0.7
	# The door to the roof stands open against the wall.
	var leaf := Node3D.new()
	n.add_child(leaf)
	leaf.position = Vector3(WELL.y - 0.062, ROOF, EXIT - 0.12)
	leaf.rotation.y = -PI * 0.5
	leaf.scale = Vector3(1.0, 0.965, 1.0)
	_build_leaf(leaf, Color("7a8386"))
	for i in range(first, _parts.size()):
		_parts[i].layers = STAIRS


## The roof: felt, a parapet all round, and the stairhouse, with nothing between you and the sky.
func _build_roof() -> void:
	var first := _parts.size()
	var n := _beyond
	var render := _grained(Color("a3a496"), "plaster", 3.0)
	var zinc := _mat(Color("8d979c"), 0.85)
	var wood := _grained(Color("8a7d68"), "wood", 3.0)
	var dark := _mat(Color("34383a"), 0.7)
	var edge := ROOF_EDGE
	var house := STAIRHOUSE

	# Strips of felt, laid across, with a gap for the stairs.
	var felts := [_grained(Color("5d6367"), "speck", 2.2), _grained(Color("555b5f"), "speck", 2.2)]
	var z := edge.position.y
	var strip := 0
	while z < edge.end.y - 0.01:
		var to := minf(z + 1.0, edge.end.y)
		var runs := [[edge.position.x, edge.end.x, z, to]]
		if to > house.position.y and z < house.end.y:
			runs = [[edge.position.x, house.position.x, z, to], [house.end.x, edge.end.x, z, to],
				[house.position.x, house.end.x, z, minf(to, house.position.y)], [house.position.x, house.end.x, maxf(z, house.end.y), to]]
		for run in runs:
			if run[3] - run[2] > 0.001:
				_facet(Vector3(run[0], ROOF, run[2]), Vector3(run[1], ROOF, run[2]), Vector3(run[1], ROOF, run[3]), Vector3(run[0], ROOF, run[3]), Vector3.UP, felts[strip % 2])
				if run[2] == z:
					_box(Vector3(run[1] - run[0], 0.006, 0.05), Vector3((run[0] + run[1]) * 0.5, ROOF + 0.002, z), dark, n, 0.0)
		z = to
		strip += 1

	# The parapet, under a metal cap.
	var thick := PARAPET.x
	var tall := PARAPET.y
	var mid := edge.get_center()
	for side in [-1.0, 1.0]:
		var x: float = mid.x + side * (edge.size.x - thick) * 0.5
		_box(Vector3(thick, tall + 0.4, edge.size.y), Vector3(x, ROOF + tall * 0.5 - 0.2, mid.y), render, n, 0.0)
		_box(Vector3(thick + 0.08, 0.035, edge.size.y + 0.08), Vector3(x, ROOF + tall + 0.012, mid.y), zinc, n, 0.006)
		var at: float = mid.y + side * (edge.size.y - thick) * 0.5
		_box(Vector3(edge.size.x - thick * 2.0, tall + 0.4, thick), Vector3(mid.x, ROOF + tall * 0.5 - 0.2, at), render, n, 0.0)
		_box(Vector3(edge.size.x - thick * 2.0 - 0.08, 0.035, thick + 0.08), Vector3(mid.x, ROOF + tall + 0.012, at), zinc, n, 0.006)

	# The stairhouse: a wedge that rises with the stairs.
	var flat := 6.2 + (ROOF - 0.29) * TREAD * STEPS / ROOF
	var peak := ROOF + 2.4
	var a := house.position
	var b := house.end
	for x in [a.x, b.x]:
		var out := Vector3(-1.0 if x == a.x else 1.0, 0, 0)
		_facet(Vector3(x, ROOF, a.y), Vector3(x, ROOF, flat), Vector3(x, peak, flat), Vector3(x, ROOF, a.y), out, render)
		_facet(Vector3(x, ROOF, flat), Vector3(x, ROOF, b.y), Vector3(x, peak, b.y), Vector3(x, peak, flat), out, render)
	for part in [[a.y - 0.05, ROOF - 0.01, flat, peak + 0.025], [flat, peak + 0.025, b.y + 0.12, peak + 0.025]]:
		_facet(Vector3(a.x - 0.05, part[1], part[0]), Vector3(b.x + 0.05, part[1], part[0]), Vector3(b.x + 0.05, part[3], part[2]), Vector3(a.x - 0.05, part[3], part[2]), Vector3.UP, zinc)
		for x in [a.x - 0.05, b.x + 0.05]:
			var from := Vector3(x, part[1] - 0.02, part[0])
			var to := Vector3(x, part[3] - 0.02, part[2])
			var bar := _box(Vector3(0.03, 0.09, from.distance_to(to)), (from + to) * 0.5, zinc, n, 0.004)
			bar.rotation.x = -atan2(to.y - from.y, to.z - from.z)
	_box(Vector3(b.x - a.x + 0.13, 0.09, 0.03), Vector3((a.x + b.x) * 0.5, peak + 0.005, b.y + 0.12), zinc, n, 0.004)
	_facet(Vector3(a.x - 0.05, peak - 0.03, b.y), Vector3(b.x + 0.05, peak - 0.03, b.y), Vector3(b.x + 0.05, peak - 0.03, b.y + 0.12), Vector3(a.x - 0.05, peak - 0.03, b.y + 0.12), Vector3.DOWN, zinc)
	# Its front, around the way out. The frame shows from inside as well.
	var left := DOOR_X - DOOR.x * 0.5
	var right := DOOR_X + DOOR.x * 0.5
	for r: Rect2 in [Rect2(a.x, 0, left - a.x, 2.4), Rect2(right, 0, b.x - right, 2.4), Rect2(left, EXIT_HIGH, DOOR.x, 2.4 - EXIT_HIGH)]:
		_box(Vector3(r.size.x, r.size.y, 0.1), Vector3(r.get_center().x, ROOF + r.get_center().y, EXIT - 0.05), render, n, 0.0)
	var front := _parts.size()
	for x in [left + 0.02, right - 0.02]:
		_box(Vector3(0.04, EXIT_HIGH, 0.13), Vector3(x, ROOF + EXIT_HIGH * 0.5, EXIT - 0.05), dark, n, 0.004)
	_box(Vector3(DOOR.x, 0.04, 0.13), Vector3(DOOR_X, ROOF + EXIT_HIGH - 0.02, EXIT - 0.05), dark, n, 0.004)
	_box(Vector3(DOOR.x, 0.03, 0.16), Vector3(DOOR_X, ROOF + 0.005, EXIT - 0.05), zinc, n, 0.004)
	var after := _parts.size()

	# Duckboards in front of it, to keep your feet dry.
	for x in [0.25, 0.7, 1.15]:
		_box(Vector3(0.05, 0.03, 2.2), Vector3(x, ROOF + 0.015, EXIT + 1.2), wood, n, 0.0)
	for i in 20:
		_box(Vector3(1.1, 0.02, 0.085), Vector3(0.7, ROOF + 0.04, EXIT + 0.15 + i * 0.111), wood, n, 0.003)
	# Vents where the stairhouse begins, and a mast that measures the wind, in the corner.
	for vent in [[0.35, 0.5, 0.07], [0.95, 0.72, 0.09]]:
		var at := Vector3(vent[0], ROOF, 6.6)
		_cylinder(vent[2] * 1.5, 0.04, at + Vector3(0, 0.02, 0), dark, n)
		_cylinder(vent[2], vent[1], at + Vector3(0, vent[1] * 0.5, 0), zinc, n)
		_mesh(Shapes.lathe([[vent[2] * 1.7, 0.0], [vent[2] * 1.7, 0.03], [0.0, 0.11]], 20), zinc, at + Vector3(0, vent[1] + 0.04, 0), n)
		_cylinder(vent[2] * 0.6, 0.06, at + Vector3(0, vent[1] + 0.02, 0), dark, n)
	var mast := Vector3(edge.position.x + 0.26, ROOF, edge.end.y - 0.26)
	_rod(mast, mast + Vector3(0, 3.0, 0), 0.022, zinc, n, 0.014)
	_rod(mast + Vector3(-0.3, 2.7, 0), mast + Vector3(0.3, 2.7, 0), 0.009, zinc, n)
	_box(Vector3(0.18, 0.09, 0.006), mast + Vector3(0.36, 2.78, 0), dark, n, 0.0)
	for i in 3:
		var arm := Vector3(cos(i * TAU / 3.0), 0, sin(i * TAU / 3.0)) * 0.1
		_rod(mast + Vector3(-0.3, 2.82, 0), mast + Vector3(-0.3, 2.82, 0) + arm, 0.004, zinc, n)
		_ball(0.03, mast + Vector3(-0.3, 2.82, 0) + arm, dark, n, 10)
	_rod(mast + Vector3(-0.3, 2.7, 0), mast + Vector3(-0.3, 2.83, 0), 0.006, zinc, n)
	for i in range(first, _parts.size()):
		_parts[i].layers = ONTOP | STAIRS if i >= front and i < after else ONTOP


## Lamps that only light the stairs, and what the red one throws out onto the roof.
func _build_stair_lights() -> void:
	for lamp in [[Vector3(DOOR_X, 2.2, 5.35), Color("ffe2b0"), 0.75, 5.0, STAIRS], [Vector3(DOOR_X, ROOF + 1.9, 10.6), Color("ff6a4a"), 0.55, 4.0, STAIRS],
			[Vector3(DOOR_X, ROOF + 1.5, EXIT + 0.35), Color("ff6a4a"), 0.22, 2.6, ONTOP]]:
		var l := _omni(lamp[0], lamp[1], lamp[2], lamp[3])
		l.light_cull_mask = lamp[4]
		l.light_specular = 0.2


# --- things drawn on paper, dials and the moon ---

## A material showing what `draw` paints, rendered once. `draw` gets the canvas.
## `density` is how many pixels there are to each of those that `draw` counts in.
func _drawn(px: Vector2i, draw: Callable, opaque := true, density := 1) -> StandardMaterial3D:
	var view := SubViewport.new()
	view.size = px * density
	view.disable_3d = true
	view.transparent_bg = true
	view.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(view)
	var c := Control.new()
	c.size = px
	c.scale = Vector2.ONE * density
	c.draw.connect(draw.bind(c))
	view.add_child(c)
	var m := _mat(Color.WHITE).duplicate() as StandardMaterial3D
	m.albedo_texture = view.get_texture()
	_papers.append({"view": view, "mat": m})
	if not opaque:
		_unshade(m)
	return m


func _write(c: Control, s: String, at: Vector2, fs: int, col: Color) -> void:
	c.draw_string(c.get_theme_default_font(), at, s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)


func _draw_note(c: Control) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color("e8d45c"))
	for i in 3:
		_write(c, ["horn B", "fixed!", "(again)"][i], Vector2(12, 40 + i * 34), 24, Color("27345a"))


## The lettering for the phone: digits, a card of names, and the function keys.
func _draw_phone_sheet(c: Control) -> void:
	var font := c.get_theme_default_font()
	var ink := Color("2a2c30")
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color("dcd8ca"))
	var letters := ["", "ABC", "DEF", "GHI", "JKL", "MNO", "PRS", "TUV", "WXY", "", "OPER", ""]
	for i in 12:
		var at := Vector2((i % 3) * 96, (i / 3) * 78)
		var tall: bool = letters[i] == ""
		c.draw_string(font, at + Vector2(0, 58 if tall else 46), "123456789*0#"[i], HORIZONTAL_ALIGNMENT_CENTER, 96, 52 if tall else 46, ink)
		c.draw_string(font, at + Vector2(0, 70), letters[i], HORIZONTAL_ALIGNMENT_CENTER, 96, 20, ink)
	c.draw_rect(Rect2(288, 0, 104, 234), PAPER)
	var names := ["Control", "Dish 2", "Gate", "Weather", "Dr. Moe", "Home"]
	for i in names.size():
		_write(c, names[i], Vector2(296, 27 + i * 39), 22, Color("27345a"))
		c.draw_line(Vector2(292, 37 + i * 39), Vector2(388, 37 + i * 39), Color("a5a28f"), 1.5)
	c.draw_rect(Rect2(0, 312, 392, 36), Color("a9aaa5"))
	for i in 4:
		c.draw_string(font, Vector2(i * 98, 338), ["HOLD", "MUTE", "REDIAL", "SPKR"][i], HORIZONTAL_ALIGNMENT_CENTER, 98, 23, ink)


## The lettering for the keyboard, laid out like the keys themselves. The empty row
## under the function keys isn't used.
func _draw_key_sheet(c: Control) -> void:
	var ink := Color("2b2b2a")
	var arrows := "↑↓←→↵⇧"
	c.draw_rect(Rect2(Vector2.ZERO, c.size), KEY_GREY)
	for key in _keys():
		var r := Rect2(key.rect.position * KEY_PX, key.rect.size * KEY_PX)
		c.draw_rect(r, KEY_GREY if key.grey else KEY_WHITE)
		var at := r.position + Vector2(20, 3)
		var legend: String = key.legend
		if legend == "":
			continue
		var lines := legend.split("\n")
		var second := lines[1] if lines.size() > 1 else ""
		if legend == "Tab":
			_write(c, legend, at + Vector2(0, 40), 15, ink)
			for y in [25, 43]:
				var stop := 38 if y == 25 else 58
				_key_arrow(c, "←" if y == 25 else "→", at + Vector2(38, y), 20, ink)
				c.draw_line(at + Vector2(stop, y - 6), at + Vector2(stop, y + 6), ink, 2.0)
		elif legend.length() == 1 and legend in arrows:
			_key_arrow(c, legend, at + Vector2(10, 33), 22, ink)
		elif lines[0].length() == 1 and second.length() == 1 and not second in arrows:
			_write(c, lines[0], at + Vector2(0, 27), 23, ink)
			_write(c, second, at + Vector2(0, 53), 23, ink)
		elif lines[0].length() == 1:
			# The tail of the J reaches back past where the letter starts.
			_write(c, lines[0], at + Vector2(5 if legend == "J" else 0, 31), 29, ink)
			if second.length() == 1:
				_key_arrow(c, second, at + Vector2(1, 47), 13, ink)
			else:
				_write(c, second, at + Vector2(0, 53), 14, ink)
		elif legend[0] in arrows:
			_key_arrow(c, legend[0], at + Vector2(0, 33), 18, ink)
			_write(c, legend.substr(2), at + Vector2(24, 38), 15, ink)
		else:
			for i in lines.size():
				_write(c, lines[i], at + Vector2(0, (38 if second == "" else 29) + i * 17), 15, ink)
	# The lock lights: three labels on a darker strip.
	var panel := Rect2(LOCK_PANEL.position * KEY_PX, LOCK_PANEL.size * KEY_PX)
	c.draw_rect(panel, Color("8f8b79"))
	for i in 3:
		var x := panel.position.x + i * panel.size.x / 3.0
		_write(c, ["Num", "Caps", "Scroll"][i], Vector2(x + 14, 24), 17, ink)
		_write(c, "Lock", Vector2(x + 14, 42), 17, ink)
		if i > 0:
			c.draw_line(Vector2(x, 0), Vector2(x, KEY_PX), ink, 3.0)


## The arrows printed on keys, `size` long. `at` is the middle of the left end.
func _key_arrow(c: Control, kind: String, at: Vector2, size: float, ink: Color) -> void:
	var mid := at + Vector2(size * 0.5, 0)
	if kind == "⇧":
		var pts := PackedVector2Array()
		for p in [[0, -8], [8, 0], [4, 0], [4, 7], [-4, 7], [-4, 0], [-8, 0], [0, -8]]:
			pts.append(mid + Vector2(p[0], p[1]))
		c.draw_polyline(pts, ink, 1.8, true)
		return
	if kind == "↵":
		c.draw_line(at + Vector2(size - 1, 0), at + Vector2(size - 1, -9), ink, 2.0, true)
		kind = "←"
	var dir: Vector2 = {"↑": Vector2.UP, "↓": Vector2.DOWN, "←": Vector2.LEFT, "→": Vector2.RIGHT}[kind]
	var tip := mid + dir * size * 0.5
	var neck := tip - dir * size * 0.45
	var wing := dir.orthogonal() * size * 0.26
	c.draw_line(mid - dir * size * 0.5, neck, ink, 2.2, true)
	c.draw_colored_polygon(PackedVector2Array([tip, neck + wing, neck - wing]), ink)


func _draw_lcd(c: Control) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color("8fa07c"))
	var ink := Color("1d271a")
	_write(c, "CONTROL ROOM", Vector2(12, 34), 27, ink)
	_write(c, "LINE 1", Vector2(12, 68), 24, ink)
	c.draw_string(c.get_theme_default_font(), Vector2(0, 68), "22:07", HORIZONTAL_ALIGNMENT_RIGHT, c.size.x - 12, 24, ink)


## One tile of a speaker grille: staggered holes punched in painted metal.
func _draw_grille(c: Control) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color("c4bca4"))
	for at in [Vector2(16, 16), Vector2(48, 16), Vector2(0, 48), Vector2(32, 48), Vector2(64, 48)]:
		c.draw_circle(at, 10.5, Color("2b2923"), true, -1.0, true)


const DESK_SHEET := Vector2i(1092, 1072)  ## Pixels in the sheet of print for the small things on the desk.
const DESK_PAPER := Color("b9b5a2")  ## Darker than PAPER, since the lamp is close.
const LAMP_PAPER := Color("868a8c")  ## Darker still, for the pages right under it.
const BOOK_RED := Color("6f2f2b")
const BOOK_CREAM := Color("b3ab92")
const BOOK_BLUE := Color("2d4d68")
const KEY_STONE := Color("a3a298")
const KEY_SLATE := Color("6d7278")
const KEY_RUST := Color("a5583a")


## Everything printed or written on the small things on the desk, side by side.
func _draw_desk_sheet(c: Control) -> void:
	var font := c.get_theme_default_font()
	var ink := Color("2a2c30")
	var pen := Color("27345a")
	c.draw_rect(Rect2(Vector2.ZERO, c.size), DESK_PAPER)
	_draw_printout(c)
	_draw_guide(c, Vector2(728, 0))
	_draw_notes(c, Vector2(0, 584))

	# The label of a floppy disk.
	var o := Vector2(348, 584)
	c.draw_rect(Rect2(o, Vector2(234, 158)), Color("c4c0ae"))
	c.draw_rect(Rect2(o, Vector2(234, 26)), Color("8f3a32"))
	_write(c, "HELION  2HD", o + Vector2(10, 20), 17, Color("d8d3c0"))
	for i in 4:
		c.draw_line(o + Vector2(10, 62 + i * 28), o + Vector2(224, 62 + i * 28), Color("85949c"), 1.5)
	_jot(c, "SKY 07", o + Vector2(16, 60), 33, pen)
	_jot(c, "BACKUP", o + Vector2(16, 90), 33, pen)
	_jot(c, "14 Oct", o + Vector2(126, 145), 24, pen)

	# The badge on the mug: a dish under the stars.
	o = Vector2(675, 669)
	c.draw_rect(Rect2(590, 584, 170, 170), Color("d3cbb3"))
	c.draw_arc(o, 76, 0, TAU, 48, pen, 4.0, true)
	c.draw_set_transform(o + Vector2(4, -6), -0.6)
	var bowl := PackedVector2Array()
	for i in 17:
		var a := i * PI / 16.0
		bowl.append(Vector2(cos(a) * 42, sin(a) * 25))
	c.draw_colored_polygon(bowl, pen)
	c.draw_line(Vector2(-26, 0), Vector2(0, -34), pen, 3.0, true)
	c.draw_line(Vector2(26, 0), Vector2(0, -34), pen, 3.0, true)
	c.draw_circle(Vector2(0, -35), 5, pen, true, -1.0, true)
	c.draw_set_transform(Vector2.ZERO)
	c.draw_colored_polygon(PackedVector2Array([o + Vector2(12, 10), o + Vector2(32, 44), o + Vector2(-8, 44)]), pen)
	c.draw_string(font, Vector2(590, 733), "R.R.O.", HORIZONTAL_ALIGNMENT_CENTER, 170, 22, pen)
	for p in [[-46, -24, 4], [-30, -48, 3], [44, 4, 3.5]]:
		c.draw_circle(o + Vector2(p[0], p[1]), p[2], Color("a8452f"), true, -1.0, true)

	# The spines of two books.
	c.draw_rect(Rect2(346, 748, 476, 62), BOOK_RED)
	var gold := Color("c0a263")
	for x in [366, 374, 792, 800]:
		c.draw_line(Vector2(x, 750), Vector2(x, 808), gold, 2.5)
	c.draw_string(font, Vector2(390, 791), "ATLAS OF RADIO SOURCES", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, gold)
	c.draw_string(font, Vector2(390, 790), "II", HORIZONTAL_ALIGNMENT_RIGHT, 388, 24, gold)
	c.draw_rect(Rect2(346, 814, 476, 42), BOOK_CREAM)
	c.draw_rect(Rect2(348, 814, 54, 42), Color("4c6b58"))
	c.draw_string(font, Vector2(348, 842), "R.R.O.", HORIZONTAL_ALIGNMENT_CENTER, 54, 17, BOOK_CREAM)
	_write(c, "RECEIVER HANDBOOK", Vector2(420, 845), 26, Color("3a4a40"))
	c.draw_string(font, Vector2(420, 844), "1991", HORIZONTAL_ALIGNMENT_RIGHT, 385, 21, Color("3a4a40"))

	# The keys, display, name and solar cells of the calculator.
	for i in 20:
		var column := i % 4
		var r := Rect2(348 + column * 48, 870 + i / 4 * 40, 48, 40)
		c.draw_rect(r, KEY_RUST if i == 0 else (KEY_SLATE if column == 3 else KEY_STONE))
		var sign: String = ["C", "√", "%", "÷", "7", "8", "9", "×", "4", "5", "6", "−", "1", "2", "3", "+", "0", ".", "±", "="][i]
		c.draw_string(font, r.position + Vector2(0, 31), sign, HORIZONTAL_ALIGNMENT_CENTER, 48, 31, Color("e2dfd2") if i == 0 or column == 3 else ink)
	c.draw_rect(Rect2(546, 868, 244, 76), Color("87937a"))
	_draw_digits(c, "1420.4057", Vector2(566, 882), Vector2(17, 23), Color("20281d"))
	c.draw_rect(Rect2(546, 960, 244, 38), BLACK)
	_write(c, "NUMERA", Vector2(552, 986), 21, Color("cfccbe"))
	c.draw_rect(Rect2(668, 965, 116, 28), Color("3a2a26"))
	for i in 3:
		c.draw_line(Vector2(697 + i * 29, 965), Vector2(697 + i * 29, 993), Color("6e5a4e"), 2.0)


## Handwriting: slanted, and not quite on the line.
func _jot(c: Control, s: String, at: Vector2, fs: int, col: Color, tilt := -0.03) -> void:
	c.draw_set_transform_matrix(Transform2D(Vector2(cos(tilt), sin(tilt)), Vector2(-0.22, 1.0), at))
	_write(c, s, Vector2.ZERO, fs, col)
	c.draw_set_transform_matrix(Transform2D.IDENTITY)


## Digits made of seven bars, as on a liquid crystal display.
func _draw_digits(c: Control, s: String, at: Vector2, size: Vector2, ink: Color) -> void:
	var bars := [[0, 0, 1, 0], [1, 0, 1, 1], [1, 1, 1, 2], [0, 2, 1, 2], [0, 1, 0, 2], [0, 0, 0, 1], [0, 1, 1, 1]]
	var lit := ["abcdef", "bc", "abged", "abgcd", "fgbc", "afgcd", "afgedc", "abc", "abcdefg", "abcfgd"]
	for ch in s:
		if ch == ".":
			c.draw_circle(at + Vector2(-4, size.y * 2.0), 2.6, ink, true, -1.0, true)
			continue
		for i in 7:
			if "abcdefg"[i] in lit[int(ch)]:
				var a := Vector2(bars[i][0], bars[i][1]) * size
				var b := Vector2(bars[i][2], bars[i][3]) * size
				var trim := (b - a).normalized() * 1.8
				c.draw_line(at + a + trim, at + b - trim, ink, 3.8)
		at.x += size.x + 9


## The cover of the computer's guide, rubbed pale along its edges.
func _draw_guide(c: Control, o: Vector2) -> void:
	var font := c.get_theme_default_font()
	var pale := Color("c4c3b4")
	c.draw_rect(Rect2(o, Vector2(364, 468)), BOOK_BLUE)
	c.draw_rect(Rect2(o + Vector2(0, 300), Vector2(364, 96)), Color("3d6482"))
	c.draw_rect(Rect2(o + Vector2(30, 34), Vector2(40, 40)), pale)
	c.draw_string(font, o + Vector2(30, 66), "H", HORIZONTAL_ALIGNMENT_CENTER, 40, 34, BOOK_BLUE)
	_write(c, "HELION", o + Vector2(82, 68), 40, pale)
	_write(c, "Meridian", o + Vector2(30, 150), 54, pale)
	_write(c, "Operator's Guide", o + Vector2(31, 196), 32, Color("9fb2bd"))
	# A line drawing of the machine it is about.
	for r in [[190, 222, 112, 82], [202, 233, 88, 58], [168, 316, 156, 34], [252, 324, 60, 10]]:
		c.draw_rect(Rect2(o + Vector2(r[0], r[1]), Vector2(r[2], r[3])), pale, false, 2.5)
	c.draw_line(o + Vector2(226, 304), o + Vector2(226, 316), pale, 2.5)
	c.draw_line(o + Vector2(266, 304), o + Vector2(266, 316), pale, 2.5)
	_write(c, "Release 3", o + Vector2(31, 434), 22, Color("9fb2bd"))
	# The observatory's own sticker.
	c.draw_rect(Rect2(o + Vector2(28, 322), Vector2(116, 52)), Color("c4c0ae"))
	c.draw_string(font, o + Vector2(28, 348), "R.R.O.", HORIZONTAL_ALIGNMENT_CENTER, 116, 25, Color("2a2c30"))
	c.draw_string(font, o + Vector2(28, 367), "CONTROL ROOM", HORIZONTAL_ALIGNMENT_CENTER, 116, 13, Color("2a2c30"))
	var worn := Color(0.62, 0.66, 0.66, 0.55)
	c.draw_line(o + Vector2(358, 0), o + Vector2(358, 464), worn, 2.0)
	c.draw_line(o + Vector2(0, 462), o + Vector2(360, 462), worn, 2.5)
	c.draw_line(o + Vector2(360, 396), o + Vector2(292, 464), worn, 2.0, true)
	c.draw_line(o + Vector2(12, 0), o + Vector2(12, 464), BOOK_BLUE.darkened(0.3), 2.0)


## A page of tonight's notes.
func _draw_notes(c: Control, o: Vector2) -> void:
	var pen := Color("27345a")
	c.draw_rect(Rect2(o, Vector2(344, 474)), Color("bcb8a6"))
	for i in 12:
		c.draw_line(o + Vector2(0, 72 + i * 34), o + Vector2(344, 72 + i * 34), Color("8fa3ab"), 1.5)
	c.draw_line(o + Vector2(52, 24), o + Vector2(52, 474), Color("b0847a"), 1.5)
	for i in 17:
		c.draw_circle(o + Vector2(20 + i * 18.76, 12), 4.5, Color("4b463b"), true, -1.0, true)
	var lines := ["Fri 14 Oct", "19:30  survey", "field 7 ok", "20:30  M 31", "dish 2 slow", "in the cold", "", "", "", "new gears ??", "ask Dr. Moe"]
	for i in lines.size():
		_jot(c, lines[i], o + Vector2(60 + (i * 7) % 5, 68 + i * 34), 29, pen, -0.02 + 0.006 * (i % 3))
	c.draw_string(c.get_theme_default_font(), o + Vector2(0, 48), "R.R.O.", HORIZONTAL_ALIGNMENT_RIGHT, 324, 24, Color("55666e"))
	# A sketch of the line of hydrogen.
	var trace := PackedVector2Array([o + Vector2(62, 330)])
	for x in [168]:
		trace.append_array([o + Vector2(x - 5, 330), o + Vector2(x, 282), o + Vector2(x + 5, 330)])
	trace.append(o + Vector2(318, 329))
	c.draw_polyline(trace, Color("9c3027"), 3.0, true)


## A page of line printer paper: a column of numbers for each channel, blank where it
## is quiet. Fills the top left of the sheet for the desk.
func _draw_printout(c: Control) -> void:
	var page := Vector2(720, 576)
	var ink := Color("15181c")
	var font := c.get_theme_default_font()
	c.draw_rect(Rect2(Vector2.ZERO, page), LAMP_PAPER)
	for i in 6:
		c.draw_rect(Rect2(38, 24 + i * 96, page.x - 76, 48), Color("70817f"))
	# Holes for the tractor that feeds it, in a strip that tears off.
	for i in 24:
		for x in [18.0, page.x - 18.0]:
			c.draw_circle(Vector2(x, 12 + i * 24), 6.0, Color("35322a"), true, -1.0, true)
	for x in [36.0, page.x - 36.0]:
		c.draw_dashed_line(Vector2(x, 0), Vector2(x, page.y), Color("55513f"), 1.5, 5.0)
	for y in [1.0, page.y - 1.0]:
		c.draw_dashed_line(Vector2(0, y), Vector2(page.x, y), Color("55513f"), 2.0, 5.0)
	_write(c, "R.R.O.  DISH 2    1420.405 MHz    14 OCT 94    PAGE 7", Vector2(52, 19), 18, ink)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for row in 22:
		var y := 43 + row * 24
		c.draw_string(font, Vector2(46, y), "%02d:%02d" % [21, 20 + row], HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("3a3e3c"))
		for i in 24:
			var s := " 1 2  1 3 1  "[rng.randi() % 13]
			if s != " ":
				c.draw_string(font, Vector2(104 + i * 24, y), s, HORIZONTAL_ALIGNMENT_CENTER, 24, 21, ink)


## Everything pinned to the corkboard is on one sheet, in pixels.
const PAPER_SHEET := Vector2i(1024, 640)
const PAPERS := {
	"rota": Rect2(0, 0, 240, 320),
	"schedule": Rect2(244, 0, 240, 320),
	"calendar": Rect2(488, 0, 270, 405),
	"sky": Rect2(762, 0, 262, 230),
	"photo": Rect2(762, 234, 174, 120),
	"postcard": Rect2(762, 358, 174, 120),
	"spectrum": Rect2(0, 324, 310, 230),
	"strip": Rect2(0, 558, 412, 80),
	"again": Rect2(314, 324, 88, 88),
	"horn": Rect2(314, 416, 88, 88),
	"coffee": Rect2(406, 416, 88, 88),
	"people": Rect2(498, 410, 146, 88),
}
const PEN := Color("27345a")
const RED_PEN := Color("b3261e")
const PRINT := Color("33363a")


func _draw_paper_sheet(c: Control) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), PAPER)
	var drawers := {
		"rota": _draw_rota, "schedule": _draw_schedule, "calendar": _draw_calendar, "sky": _draw_sky_map, "photo": _draw_dish,
		"postcard": _draw_postcard, "spectrum": _draw_spectrum, "strip": _draw_strip, "people": _draw_people,
	}
	for kind in drawers:
		var r: Rect2 = PAPERS[kind]
		c.draw_set_transform(r.position)
		drawers[kind].call(c, r.size)
	c.draw_set_transform(Vector2.ZERO)
	for note in [["again", Color("e0cc5a"), ["dish 2", "slow in", "the cold"], 13.0], ["horn", Color("e2a9a0"), ["horn B", "loose!", "tell Moe"], 13.0],
		["coffee", Color("a9cbb0"), ["buy", "coffee", "(real)"], 13.0]]:
		var r: Rect2 = PAPERS[note[0]]
		c.draw_rect(r, note[1])
		c.draw_rect(Rect2(r.position, Vector2(r.size.x, 14)), Color(0, 0, 0, 0.05))  # the glued strip lies flat
		for i in 3:
			scrawl(c, note[2][i], r.position + Vector2(8, 32 + i * 22), note[3], PEN, 2.0)


func _centred(c: Control, s: String, y: float, w: float, fs: int, col: Color, x := 0.0) -> void:
	c.draw_string(c.get_theme_default_font(), Vector2(x, y), s, HORIZONTAL_ALIGNMENT_CENTER, w, fs, col)


func _draw_rota(c: Control, d: Vector2) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, d), PAPER)
	_centred(c, "NIGHT SHIFT", 36, d.x, 27, PRINT)
	_centred(c, "R.R.O.  10 - 16 October", 58, d.x, 15, PRINT)
	var line := Color(PRINT, 0.75)
	var rows := ["Mon", "Moe", "Tue", "Lind", "Wed", "Okoro", "Thu", "Vance", "Fri", "Lind", "Sat", "Moe", "Sun", "Okoro"]
	c.draw_rect(Rect2(18, 70, 60, 224), Color("c5cdc6"))
	for i in 8:
		c.draw_line(Vector2(18, 70 + i * 32), Vector2(222, 70 + i * 32), line, 1.6)
	for x in [18, 78, 222]:
		c.draw_line(Vector2(x, 70), Vector2(x, 294), line, 1.6)
	for i in 7:
		_write(c, rows[i * 2], Vector2(26, 93 + i * 32), 19, PRINT)
		scrawl(c, rows[i * 2 + 1], Vector2(92, 94 + i * 32), 16.0, PEN, 2.2)
	# Tonight.
	var ring := PackedVector2Array()
	for i in 34:
		var a := 0.4 + i * TAU / 30.0
		ring.append(Vector2(122 + cos(a) * (52 + i * 0.12), 214 + sin(a) * (17 + i * 0.05)))
	c.draw_polyline(ring, RED_PEN, 2.4, true)


func _draw_schedule(c: Control, d: Vector2) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, d), Color("d5d6ca"))
	c.draw_rect(Rect2(0, 0, d.x, 40), Color("41586b"))
	_write(c, "OBSERVING", Vector2(12, 28), 22, Color("dfe3dc"))
	_write(c, "14/15", Vector2(180, 28), 18, Color("dfe3dc"))
	var plan := ["18:00", "Cas A", "18:45", "W51", "19:30", "HI survey 7", "20:30", "M31 map", "22:15", "SKY 07", "01:00", "3C 48", "05:30", "Stow dish"]
	for i in 7:
		var y := 66 + i * 28
		if i % 2 == 0:
			c.draw_rect(Rect2(8, y - 19, d.x - 16, 27), Color("c6cdc6"))
		_write(c, plan[i * 2], Vector2(16, y), 17, PRINT)
		_write(c, plan[i * 2 + 1], Vector2(82, y), 17, PRINT)
	c.draw_line(Vector2(79, 230), Vector2(160, 226), RED_PEN, 2.4, true)
	scrawl(c, "stay on it!", Vector2(100, 282), 17.0, RED_PEN, 2.4)
	c.draw_polyline(PackedVector2Array([Vector2(90, 280), Vector2(70, 268), Vector2(66, 246)]), RED_PEN, 2.2, true)
	_write(c, "Wind limit 45 km/h", Vector2(16, 308), 13, Color(PRINT, 0.8))


func _draw_calendar(c: Control, d: Vector2) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, d), PAPER)
	# The picture for the month: hills at dusk.
	var bands := [Color("5e7488"), Color("879293"), Color("b59f86"), Color("c9a578")]
	for i in 4:
		c.draw_rect(Rect2(10, 10 + i * 32, d.x - 20, 33), bands[i])
	c.draw_circle(Vector2(188, 104), 13, Color("e6d3a4"), true, -1.0, true)
	for hill in [[118.0, 16.0, 0.035, 0.6, Color("6d7a80")], [136.0, 10.0, 0.05, 2.1, Color("4c5f58")], [150.0, 6.0, 0.03, 4.0, Color("35473c")]]:
		var pts := PackedVector2Array()
		for i in 26:
			var x: float = 10 + i * (d.x - 20) / 25.0
			pts.append(Vector2(x, hill[0] - hill[1] * (sin(x * hill[2] + hill[3]) + 0.5 * sin(x * hill[2] * 2.7))))
		pts.append(Vector2(d.x - 10, 166))
		pts.append(Vector2(10, 166))
		c.draw_colored_polygon(pts, hill[4])
	# The wire it is bound with.
	for i in 16:
		c.draw_rect(Rect2(14 + i * 16, 172, 7, 10), Color("6f7173"))
	_write(c, "OCTOBER", Vector2(14, 210), 25, Color("8c2f2a"))
	_write(c, "1994", Vector2(200, 210), 25, Color("8c2f2a"))
	for i in 7:
		_centred(c, "SMTWTFS"[i], 232, 34, 15, Color("7a7467"), 16 + i * 34)
	c.draw_line(Vector2(14, 238), Vector2(d.x - 14, 238), Color("7a7467"), 1.5)
	# The first was a Saturday.
	for day in 31:
		var at := Vector2(16 + ((day + 6) % 7) * 34, 260 + ((day + 6) / 7) * 26)
		_centred(c, str(day + 1), at.y, 34, 18, Color("8c2f2a") if (day + 6) % 7 == 0 else PRINT, at.x)
		if day < 13:
			c.draw_line(at + Vector2(5, 2), at + Vector2(28 + day % 3, -15 + day % 2), Color(RED_PEN, 0.8), 2.4, true)
			c.draw_line(at + Vector2(6, -14 + day % 2), at + Vector2(28, 1 + day % 3), Color(RED_PEN, 0.8), 2.4, true)


## The part of the sky the signal comes from, cut out of an atlas.
func _draw_sky_map(c: Control, d: Vector2) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, d), Color("d5d6cb"))
	var frame := Rect2(12, 12, d.x - 24, d.y - 40)
	c.draw_rect(frame, Color("e3e3d6"))
	var pole := Vector2(131, -183)
	var turn := PI * 0.5 + 19.5 * TAU / 24.0  # the target is in the middle
	for i in 6:
		var arc := PackedVector2Array()
		for k in 40:
			var at := _sky_at(16.5 + k * 0.15, 10.0 + i * 10.0, pole, 4.6, turn)
			if frame.has_point(at):
				arc.append(at)
		if arc.size() > 1:
			c.draw_polyline(arc, Color("8fa6ab"), 1.2, true)
	for h in 6:
		var a := _sky_at(17.0 + h, 62.0, pole, 4.6, turn)
		var b := _sky_at(17.0 + h, 4.0, pole, 4.6, turn)
		var line := Geometry2D.intersect_polyline_with_polygon(PackedVector2Array([a, b]), PackedVector2Array([frame.position,
			Vector2(frame.end.x, frame.position.y), frame.end, Vector2(frame.position.x, frame.end.y)]))
		for piece in line:
			c.draw_polyline(piece, Color("8fa6ab"), 1.2, true)
	_draw_stars(c, frame.grow(-4), pole, 4.6, turn, Color("55708a"), Color("23262b"), 14)
	c.draw_rect(frame, PRINT, false, 1.6)
	_write(c, "SURVEY FIELD 7", Vector2(14, d.y - 10), 15, PRINT)


## A photo of the dish on a summer day.
func _draw_dish(c: Control, d: Vector2) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, d), PAPER)
	var pic := Rect2(6, 6, d.x - 12, d.y - 12)
	for i in 6:
		c.draw_rect(Rect2(pic.position + Vector2(0, i * 13), Vector2(pic.size.x, 14)), Color("6f97ad").lerp(Color("b8c6c0"), i / 5.0))
	c.draw_colored_polygon(PackedVector2Array([Vector2(6, 78), Vector2(38, 64), Vector2(62, 73), Vector2(104, 60), Vector2(140, 72), Vector2(168, 65), Vector2(168, 92), Vector2(6, 92)]), Color("7c8f95"))
	c.draw_rect(Rect2(6, 84, pic.size.x, d.y - 90), Color("6c8455"))
	c.draw_colored_polygon(PackedVector2Array([Vector2(6, 104), Vector2(80, 92), Vector2(100, 92), Vector2(60, 114), Vector2(6, 114)]), Color("a89f83"))
	# Tower, yoke and dish, tipped up towards the left.
	var shade := Color("8d948f")
	var light := Color("dfe2da")
	c.draw_colored_polygon(PackedVector2Array([Vector2(84, 98), Vector2(90, 58), Vector2(104, 58), Vector2(110, 98)]), light)
	c.draw_colored_polygon(PackedVector2Array([Vector2(99, 98), Vector2(98, 58), Vector2(104, 58), Vector2(110, 98)]), shade)
	c.draw_rect(Rect2(114, 86, 26, 12), Color("cfc8b2"))
	c.draw_rect(Rect2(114, 83, 26, 4), Color("7a4a3a"))
	var pivot := Vector2(97, 55)
	var tip := Vector2(-0.55, -0.835)
	var side := Vector2(0.835, -0.55)
	var bowl := PackedVector2Array()
	var rim := PackedVector2Array()
	for i in 21:
		var k := i / 10.0 - 1.0
		bowl.append(pivot + side * k * 42 + tip * (k * k * 17))
	for i in 21:
		var a := i / 20.0 * PI
		rim.append(pivot + side * cos(a) * 42 + tip * (17 + sin(a) * 9))
	c.draw_colored_polygon(bowl + rim, shade)
	var inner := PackedVector2Array()
	for i in 40:
		var a := i / 40.0 * TAU
		inner.append(pivot + side * cos(a) * 42 + tip * (17 + sin(a) * 9))
	c.draw_colored_polygon(inner, light)
	var focus := pivot + tip * 46
	for k in [-0.9, 0.0, 0.9]:
		c.draw_line(pivot + side * k * 40 + tip * (17 - 6 * (1 - absf(k))), focus, Color("5c6366"), 1.8, true)
	c.draw_circle(focus, 3.6, Color("5c6366"), true, -1.0, true)


func _draw_postcard(c: Control, d: Vector2) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, d), PAPER)
	c.draw_rect(Rect2(5, 5, d.x - 10, d.y - 10), Color("7fa3ad"))
	c.draw_rect(Rect2(5, 60, d.x - 10, d.y - 65), Color("41707c"))
	c.draw_colored_polygon(PackedVector2Array([Vector2(5, 62), Vector2(5, 34), Vector2(26, 26), Vector2(48, 46), Vector2(70, 62)]), Color("66786f"))
	c.draw_colored_polygon(PackedVector2Array([Vector2(169, 74), Vector2(169, 30), Vector2(150, 22), Vector2(128, 44), Vector2(100, 74)]), Color("54685c"))
	# A lighthouse on the rocks.
	c.draw_colored_polygon(PackedVector2Array([Vector2(128, 34), Vector2(131, 8), Vector2(141, 8), Vector2(144, 34)]), Color("e2ddcf"))
	c.draw_rect(Rect2(130, 16, 12, 7), Color("a8463a"))
	for i in 4:
		c.draw_line(Vector2(18 + i * 26, 78 + (i % 2) * 7), Vector2(34 + i * 26, 78 + (i % 2) * 7), Color("8fb0b3"), 1.6)
	scrawl(c, "wish you were here", Vector2(14, 106), 12.0, Color("e8e4d2"), 1.8)


func _draw_spectrum(c: Control, d: Vector2) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, d), Color("d3dcd6"))
	var box := Rect2(42, 34, d.x - 72, d.y - 78)
	c.draw_rect(box, Color("dfe5dd"))
	for i in 11:
		var x := box.position.x + i * box.size.x / 10.0
		c.draw_line(Vector2(x, box.position.y), Vector2(x, box.end.y + (6 if i % 5 == 0 else 3)), Color("8fa9a7") if i % 5 else Color("5f7c7c"), 1.2)
	for i in 6:
		var y := box.position.y + i * box.size.y / 5.0
		c.draw_line(Vector2(box.position.x - 4, y), Vector2(box.end.x, y), Color("8fa9a7"), 1.2)
		_write(c, str(50 - i * 10), Vector2(18, y + 5), 13, PRINT)
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	var pts := PackedVector2Array()
	for i in 127:
		var peak := exp(-pow((i - 72) / 4.2, 2)) + 0.14 * exp(-pow((i - 58) / 9.0, 2))
		pts.append(Vector2(box.position.x + i * box.size.x / 126.0, box.end.y - 16 - 104 * peak + rng.randf_range(-5, 5)))
	c.draw_polyline(pts, Color("2b3f7a"), 2.2, true)
	c.draw_rect(box, PRINT, false, 1.8)
	_write(c, "H I LINE   13 OCT 94", Vector2(42, 24), 16, PRINT)
	_write(c, "dB", Vector2(12, 24), 14, PRINT)
	for i in 3:
		_centred(c, ["1420.0", "1420.4", "1420.8"][i], box.end.y + 20, 60, 13, PRINT, box.position.x - 30 + i * box.size.x * 0.5)
	_centred(c, "MHz", d.y - 8, d.x + 26, 14, PRINT)
	scrawl(c, "14 dB!", Vector2(208, 66), 17.0, RED_PEN, 2.4)
	c.draw_line(Vector2(204, 62), Vector2(191, 64), RED_PEN, 2.2, true)


## A length of chart recorder paper, with a star passing through the beam.
func _draw_strip(c: Control, d: Vector2) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, d), Color("dad5c0"))
	for i in 27:
		c.draw_line(Vector2(8 + i * 15.2, 10), Vector2(8 + i * 15.2, d.y - 10), Color(Color("b9907f"), 0.5), 1.0)
		c.draw_circle(Vector2(8 + i * 15.2, 4.5), 1.8, Color("8f8b78"))
		c.draw_circle(Vector2(8 + i * 15.2, d.y - 4.5), 1.8, Color("8f8b78"))
	for i in 5:
		c.draw_line(Vector2(0, 12 + i * 14), Vector2(d.x, 12 + i * 14), Color(Color("b9907f"), 0.5), 1.0)
	var pts := PackedVector2Array()
	for i in 199:
		var x := i * d.x / 198.0
		var up := 0.0
		for at in [188]:
			up = maxf(up, exp(-pow((x - at) / 26.0, 2)))
		pts.append(Vector2(x, 60 + sin(i * 2.3) * 1.6 + sin(i * 0.9) - up * 42))
	c.draw_polyline(pts, Color("2a4f8f"), 2.0, true)
	scrawl(c, "?", Vector2(350, 48), 26.0, RED_PEN, 2.8)


func _draw_people(c: Control, d: Vector2) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, d), Color("dcd7c0"))
	c.draw_line(Vector2(0, 22), Vector2(d.x, 22), RED_PEN, 1.4)
	_write(c, "EMERGENCY", Vector2(8, 17), 13, PRINT)
	for i in 3:
		c.draw_line(Vector2(0, 42 + i * 20), Vector2(d.x, 42 + i * 20), Color("8fa6b4"), 1.0)
		_write(c, ["Gate", "Power", "Dr. Moe"][i], Vector2(8, 38 + i * 20), 14, PEN)
		_write(c, ["12", "31", "40"][i], Vector2(118, 38 + i * 20), 14, PEN)


## Letters as strokes of a pen, so that notes look written by hand. Each pair of digits
## is a point, x (0-4) and y (0 top, 3 top of small letters, 7 baseline, 9 below it).
## A point given twice makes a sharp corner, and "/" lifts the pen.
const STROKES := {
	"a": "43 13 05 17 36 43 43 47", "b": "00 07 07 04 23 45 27 06", "c": "43 23 05 27 46", "d": "44 13 05 17 36 40 40 47",
	"e": "06 44 33 23 04 06 17 46", "f": "40 21 24 27/04 44", "g": "43 13 05 16 35 43 43 48 29 08", "h": "00 07 07 04 23 44 47",
	"i": "04 07/01 01", "k": "00 07/33 05 05 37", "l": "00 06 17", "m": "03 07 07 04 13 24 27 27 24 33 44 47",
	"n": "03 07 07 04 23 44 47", "o": "23 05 27 45 23", "p": "03 09/04 23 45 27 06", "r": "03 07 07 05 23 33", "s": "33 13 04 35 36 17 06",
	"t": "10 15 27 37/03 33", "u": "03 05 17 36 43 43 47", "v": "03 27 27 43", "w": "03 17 17 24 24 37 37 43", "x": "03 37/33 07",
	"y": "03 25 25/43 19", "z": "03 43 43 07 07 47",
	"B": "00 07/00 21 32 13 03/03 34 46 27 07", "L": "00 07 07 37", "M": "07 00 00 24 24 40 40 47", "N": "07 00 00 47 47 40", "O": "20 04 27 44 20",
	"S": "41 20 01 13 34 46 27 06", "V": "00 27 27 40", "T": "00 40/20 27",
	"0": "20 03 27 44 20", "1": "02 20 20 27", "2": "02 10 31 33 07 07 47", "3": "01 20 32 13 13 35 27 06", "4": "30 05 05 45/33 38",
	"7": "00 40 40 17", "9": "42 20 02 24 42 42 37", "+": "14 44 44/22 26", "-": "14 44", "=": "03 43/05 45", "/": "08 40",
	"?": "01 20 42 24 25/27 27", "!": "10 05/07 07", ",": "17 08", ".": "07 07", "(": "20 04 28", ")": "00 24 08", ":": "14 14/17 17",
}


## Writes `s` by hand from `at` on the baseline; `h` is the height of a capital.
## Only the first `count` letters, if that is given. Returns how wide it all is.
static func scrawl(c: CanvasItem, s: String, at: Vector2, h: float, col: Color, w: float, count := 999) -> float:
	var rng := RandomNumberGenerator.new()
	rng.seed = s.hash()
	var k := h / 7.0
	var x := at.x
	var n := 0
	for ch in s:
		n += 1
		if not STROKES.has(ch):
			x += k * 3.2
			continue
		var o := Vector2(x, at.y + rng.randf_range(-0.25, 0.25) * k)
		var size := rng.randf_range(0.94, 1.06) * k
		var widest := 0
		for stroke in (STROKES[ch] as String).split("/" if ch != "/" else "|"):
			var pts := PackedVector2Array()
			for p in stroke.split(" "):
				var q := Vector2(int(p[0]), int(p[1]) - 7)
				widest = maxi(widest, int(p[0]))
				pts.append(o + Vector2(q.x * 0.86 - q.y * 0.13, q.y) * size)  # leaning forward
			var line := PackedVector2Array()
			for i in pts.size() - 1:
				for t in 5:
					line.append(pts[i].cubic_interpolate(pts[i + 1], pts[maxi(i - 1, 0)], pts[mini(i + 2, pts.size() - 1)], t / 5.0))
			line.append(pts[-1])
			if n > count:
				continue
			if pts[0] != pts[-1] or pts.size() > 2:
				c.draw_polyline(line, col, w, true)
			for end in [line[0], line[-1]]:
				c.draw_circle(end, w * 0.5, col, true, -1.0, true)
		x += (widest * 0.86 + 1.7) * k
	return x - at.x - 1.7 * k


## The prints on the right wall: the whiteboard, the star chart and the fire signs.
const RIGHT_SHEET := Vector2i(768, 1180)
const BOARD := Rect2(0, 0, 768, 504)
const CHART := Rect2(0, 508, 604, 671)
const FIRE_SIGN := Rect2(608, 508, 156, 210)
const FIRE_LABEL := Rect2(608, 722, 156, 229)
## The figures that the star chart on the wall shows, as lines through stars: right ascension
## in hours, declination. The people on the bulletin board go by these; see Console.POSTS.
const FIGURES := {
	"THE SWAN": [[20.69, 45.3, 20.37, 40.3, 19.94, 35.1, 19.51, 28.0], [21.22, 30.2, 20.77, 34.0, 20.37, 40.3, 19.75, 45.1, 19.28, 53.4]],
	"THE HARP": [[18.62, 38.8, 18.75, 37.6, 18.83, 33.4, 18.98, 32.7, 18.90, 36.9, 18.75, 37.6]],
	"THE EAGLE": [[19.77, 10.6, 19.85, 8.9, 19.92, 6.4], [19.09, 13.9, 19.85, 8.9, 19.42, 3.1, 19.10, -4.9], [19.42, 3.1, 20.19, -0.8]],
	"THE ARROW": [[19.67, 18.0, 19.79, 18.5, 19.98, 19.5], [19.68, 17.5, 19.79, 18.5]],
}
## Others nearby, which are only on the small map on the corkboard.
const MORE_FIGURES := [
	[21.31, 62.6, 21.48, 70.6, 23.66, 77.6, 22.83, 66.2, 22.18, 58.2, 21.31, 62.6],  # Cepheus
	[17.94, 51.5, 17.51, 52.3, 17.54, 55.2, 17.89, 56.9, 17.94, 51.5], [17.89, 56.9, 19.21, 67.7, 17.15, 65.7, 16.40, 61.5],  # Draco
	[16.71, 38.9, 16.69, 31.6, 17.00, 30.9, 17.25, 36.8, 16.71, 38.9],  # Hercules
	[23.08, 15.2, 21.74, 9.9],  # Pegasus
]
## What is written on the chart, and where the middle of it goes: right ascension and declination.
const CHART_WORDS := {
	"THE SWAN": [20.55, 52.0], "THE HARP": [18.0, 33.5], "THE ARROW": [20.68, 18.0], "THE EAGLE": [18.4, 2.0],
	"beak": [19.88, 26.6], "SUMMER": [21.3, 25.0], "TRIANGLE": [21.3, 22.0],
}
## The brightest: right ascension, declination, and where the name goes beside the star.
const BRIGHT := {"Vega": [18.62, 38.8, -34, -7], "Deneb": [20.69, 45.3, -20, -9], "Altair": [19.85, 8.9, 9, 5]}


func _draw_right_sheet(c: Control) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color("16283f"))
	c.draw_rect(BOARD.grow(3), Color("dfe3e0"))
	c.draw_rect(Rect2(607, 506, 161, 446), SIGN_WHITE)
	for part in [[BOARD, _draw_board], [CHART, _draw_chart], [FIRE_SIGN, _draw_fire_sign], [FIRE_LABEL, _draw_fire_label]]:
		c.draw_set_transform(part[0].position)
		part[1].call(c, part[0].size)
	c.draw_set_transform(Vector2.ZERO)


## Where a star falls on a map with the pole at `pole`, east to the left as in the sky.
func _sky_at(ra: float, dec: float, pole: Vector2, per_degree: float, turn: float) -> Vector2:
	return pole + Vector2.from_angle(turn - ra * TAU / 24.0) * (90.0 - dec) * per_degree


## The figures and bright stars that fall inside `frame`.
func _draw_stars(c: Control, frame: Rect2, pole: Vector2, per_degree: float, turn: float, line: Color, star: Color, fs: int) -> void:
	var figures := MORE_FIGURES.duplicate()
	for figure_name: String in FIGURES:
		figures.append_array(FIGURES[figure_name])
	for figure: Array in figures:
		var last := Vector2.INF
		for i in range(0, figure.size(), 2):
			var at := _sky_at(figure[i], figure[i + 1], pole, per_degree, turn)
			if not frame.has_point(at):
				last = Vector2.INF
				continue
			if last != Vector2.INF:
				c.draw_line(last, at, line, 1.6, true)
			c.draw_circle(at, 2.0 + 0.4 * (i % 3), star, true, -1.0, true)
			last = at
	for star_name in BRIGHT:
		var b: Array = BRIGHT[star_name]
		var at := _sky_at(b[0], b[1], pole, per_degree, turn)
		if frame.has_point(at):
			c.draw_circle(at, 4.2, star, true, -1.0, true)
			_write(c, star_name, at + Vector2(b[2], b[3]), fs, line.lerp(star, 0.4))


## The part of the sky that the thread is about, on a plain grid. It has the same names at
## its edges as the receiver has for where the dish points, and nothing on it that you don't need.
func _draw_chart(c: Control, d: Vector2) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, d), Color("16283f"))
	var ink := Color("9db8ca")
	var star := Color("ece6cd")
	var warm := Color("e0b878")
	var box := Rect2(74, 26, 502, 502)
	c.draw_rect(box, Color("1b3250"))
	var at := func(ra: float, dec: float) -> Vector2:
		return box.position + Vector2((22.0 - ra) / 5.0, (60.0 - dec) / 67.0) * box.size
	for h in range(17, 23):
		var x: float = at.call(h, 0.0).x
		c.draw_line(Vector2(x, box.position.y), Vector2(x, box.end.y + 7), Color(ink, 0.4), 1.4, true)
		_centred(c, "%dh" % h, box.end.y + 28, 60, 22, star, x - 30)
	for dec in range(0, 61, 10):
		var y: float = at.call(17.0, dec).y
		c.draw_line(Vector2(box.position.x - 7, y), Vector2(box.end.x, y), Color(ink, 0.4), 1.4, true)
		c.draw_string(c.get_theme_default_font(), Vector2(10, y + 8), "+%d" % dec if dec else "0", HORIZONTAL_ALIGNMENT_RIGHT, 54, 22, star)
	c.draw_rect(box, ink, false, 2.0)
	_centred(c, "RA", box.end.y + 52, box.size.x, 22, warm, box.position.x)
	c.draw_string(c.get_theme_default_font(), Vector2(10, at.call(17.0, 35.0).y + 8), "DEC", HORIZONTAL_ALIGNMENT_RIGHT, 54, 22, warm)

	var corners: Array[Vector2] = []
	for star_name: String in ["Vega", "Deneb", "Altair"]:
		corners.append(at.call(BRIGHT[star_name][0], BRIGHT[star_name][1]))
	for i in 3:
		c.draw_dashed_line(corners[i], corners[(i + 1) % 3], Color(warm, 0.75), 1.8, 8.0)
	for figure_name: String in FIGURES:
		for figure: Array in FIGURES[figure_name]:
			var pts := PackedVector2Array()
			for i in range(0, figure.size(), 2):
				pts.append(at.call(figure[i], figure[i + 1]))
			c.draw_polyline(pts, ink, 2.4, true)
			for p in pts:
				c.draw_circle(p, 3.6, star, true, -1.0, true)
	for i in 3:
		c.draw_circle(corners[i], 6.5, star, true, -1.0, true)
	_write(c, "Vega", corners[0] + Vector2(11, -6), 19, star)
	_write(c, "Deneb", corners[1] + Vector2(-66, -6), 19, star)
	_write(c, "Altair", corners[2] + Vector2(-62, 10), 19, star)
	for word: String in CHART_WORDS:
		var p: Vector2 = at.call(CHART_WORDS[word][0], CHART_WORDS[word][1])
		_centred(c, word, p.y + 7, 160, 19, warm if word in ["SUMMER", "TRIANGLE"] else ink, p.x - 80)

	c.draw_line(Vector2(12, 594), Vector2(d.x - 12, 594), Color(ink, 0.7), 1.4)
	_write(c, "THE SUMMER SKY", Vector2(28, 632), 30, star)
	_write(c, "R.R.O.   Epoch 2000.0   East is to the left", Vector2(29, 653), 14, ink)


func _draw_board(c: Control, d: Vector2) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, d), Color("dfe3e0"))
	var blue := Color("2b4a9a")
	var red := Color("b3261e")
	var black := Color("33363a")
	# What the eraser left behind.
	for i in 7:
		var y := 330.0 + i * 21
		c.draw_polyline(PackedVector2Array([Vector2(480 + i * 23 % 37, y), Vector2(570, y - 9), Vector2(650, y - 3), Vector2(735 - i * 31 % 43, y - 13)]), Color(0.25, 0.32, 0.45, 0.03), 30.0, true)
	scrawl(c, "feed B 21.4", Vector2(500, 372), 28.0, Color(blue, 0.07), 4.0)
	scrawl(c, "ask site 2", Vector2(530, 430), 28.0, Color(black, 0.06), 4.0)
	scrawl(c, "S/N = 14 dB ??", Vector2(42, 84), 44.0, blue, 5.0)
	c.draw_polyline(PackedVector2Array([Vector2(44, 103), Vector2(180, 99), Vector2(352, 101)]), blue, 4.0, true)
	scrawl(c, "dish 2 slow - oil it", Vector2(42, 150), 28.0, black, 3.6)
	c.draw_polyline(PackedVector2Array([Vector2(462, 138), Vector2(472, 150), Vector2(494, 118)]), Color("2f6b45"), 4.5, true)
	scrawl(c, "drift = 0", Vector2(42, 210), 34.0, red, 4.4)
	scrawl(c, "10 min late", Vector2(470, 262), 32.0, blue, 4.6)
	# How far the dish lags behind, against time.
	c.draw_polyline(PackedVector2Array([Vector2(66, 262), Vector2(63, 350), Vector2(65, 446), Vector2(240, 443), Vector2(450, 447)]), blue, 4.0, true)
	c.draw_polyline(PackedVector2Array([Vector2(438, 436), Vector2(452, 447), Vector2(437, 457)]), blue, 4.0, true)
	c.draw_polyline(PackedVector2Array([Vector2(56, 276), Vector2(66, 260), Vector2(77, 275)]), blue, 4.0, true)
	scrawl(c, "t", Vector2(462, 458), 26.0, blue, 3.6)
	var trace := PackedVector2Array([Vector2(70, 436)])
	for i in 12:
		trace.append(Vector2(96 + i * 28, 430 - pow(i / 11.0, 2.0) * 120 - (i * 5 % 3) * 3))
	c.draw_polyline(trace, red, 4.4, true)
	# The dish, and the waves arriving.
	var bowl := PackedVector2Array()
	for i in 13:
		var k := i / 6.0 - 1.0
		bowl.append(Vector2(590, 130) + Vector2(0.86, 0.5) * k * 52 + Vector2(0.5, -0.86) * k * k * 26)
	c.draw_polyline(bowl, black, 4.0, true)
	c.draw_polyline(PackedVector2Array([Vector2(576, 176), Vector2(589, 134), Vector2(606, 177), Vector2(572, 178)]), black, 3.6, true)
	c.draw_line(Vector2(590, 130), Vector2(611, 94), black, 3.0, true)
	for i in 3:
		c.draw_arc(Vector2(720, -14), 60 + i * 17, 1.75, 2.75, 12, red, 3.6, true)


func _draw_fire_sign(c: Control, d: Vector2) -> void:
	var red := Color("a8322a")
	c.draw_rect(Rect2(Vector2.ZERO, d), red)
	c.draw_rect(Rect2(6, 6, d.x - 12, d.y - 12), SIGN_WHITE, false, 2.5)
	# A little extinguisher with flames beside it.
	c.draw_rect(Rect2(50, 58, 34, 76), SIGN_WHITE)
	c.draw_circle(Vector2(67, 58), 17, SIGN_WHITE, true, -1.0, true)
	c.draw_rect(Rect2(61, 32, 12, 12), SIGN_WHITE)
	c.draw_line(Vector2(46, 28), Vector2(76, 34), SIGN_WHITE, 6.0, true)
	c.draw_polyline(PackedVector2Array([Vector2(66, 38), Vector2(40, 42), Vector2(33, 60), Vector2(34, 96)]), SIGN_WHITE, 5.0, true)
	c.draw_colored_polygon(PackedVector2Array([Vector2(112, 134), Vector2(97, 118), Vector2(100, 98), Vector2(110, 104), Vector2(114, 76), Vector2(126, 100),
		Vector2(131, 94), Vector2(133, 116), Vector2(125, 132)]), SIGN_WHITE)
	_centred(c, "FIRE", 168, d.x, 32, SIGN_WHITE)
	_centred(c, "EXTINGUISHER", 192, d.x, 17, SIGN_WHITE)


func _draw_fire_label(c: Control, d: Vector2) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, d), Color("dcd8ca"))
	c.draw_rect(Rect2(0, 0, d.x, 52), Color("2f5d8a"))
	_centred(c, "POWDER", 36, d.x, 30, Color("e4e2d6"))
	for i in 3:
		c.draw_circle(Vector2(30, 80 + i * 36), 13, Color("a8322a"), true, -1.0, true)
		_centred(c, str(i + 1), 86 + i * 36, 26, 18, Color("e4e2d6"), 17)
		_write(c, ["Pull pin", "Aim low", "Squeeze"][i], Vector2(52, 86 + i * 36), 21, PRINT)
	c.draw_rect(Rect2(0, 176, d.x, 53), Color("c5c0ae"))
	_centred(c, "A  B  C", 200, d.x, 22, PRINT)
	_centred(c, "R.R.O.  06/94", 220, d.x, 14, PRINT)


const EXIT_SHEET := Vector2i(760, 300)


## A person running out through a doorway, and an arrow down at the door below. They are
## white on green, and green where they are in the white doorway.
func _draw_exit_sign(c: Control) -> void:
	var green := Color("00864f")
	var white := Color("f1f7ee")
	c.draw_rect(Rect2(Vector2.ZERO, c.size), green)
	var doorway := Rect2(232, 32, 150, 236)
	c.draw_rect(doorway, white)
	var body: Array[PackedVector2Array] = [_oval(Vector2(281, 72), Vector2(21, 21))]
	# The trunk, the arms and the legs: how thick they are, and their joints.
	for limb: Array in [
		[21.0, Vector2(259, 116), Vector2(232, 166)],
		[9.5, Vector2(262, 108), Vector2(296, 142), Vector2(332, 124)],
		[9.5, Vector2(254, 106), Vector2(204, 102), Vector2(180, 142)],
		[13.0, Vector2(238, 172), Vector2(290, 194), Vector2(280, 254)],
		[13.0, Vector2(228, 172), Vector2(202, 226), Vector2(136, 232)],
	]:
		body.append_array(Geometry2D.offset_polyline(PackedVector2Array(limb.slice(1)), limb[0], Geometry2D.JOIN_ROUND, Geometry2D.END_ROUND))
	var opening := PackedVector2Array([doorway.position, Vector2(doorway.end.x, doorway.position.y), doorway.end, Vector2(doorway.position.x, doorway.end.y)])
	for part in body:
		c.draw_colored_polygon(part, white)
	for part in body:
		for inside in Geometry2D.intersect_polygons(part, opening):
			c.draw_colored_polygon(inside, green)
	c.draw_rect(Rect2(545, 48, 50, 120), white)
	c.draw_colored_polygon(PackedVector2Array([Vector2(480, 146), Vector2(570, 252), Vector2(660, 146)]), white)


## The notice and the face of the clock share a sheet.
const BACK_SHEET := Vector2i(764, 340)
const SIGN := Rect2(0, 0, 400, 336)
const CLOCK_FACE := Rect2(424, 0, 340, 340)
const SIGN_WHITE := Color("dcd8c8")


func _draw_back_sheet(c: Control) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), SIGN_WHITE)
	_draw_sign(c, SIGN.size)
	c.draw_set_transform(CLOCK_FACE.position)
	_draw_clock(c, CLOCK_FACE.size)
	c.draw_set_transform(Vector2.ZERO)


func _draw_sign(c: Control, d: Vector2) -> void:
	var red := Color("a8322a")
	c.draw_rect(Rect2(4, 4, d.x - 8, d.y - 8), red, false, 7.0)
	c.draw_rect(Rect2(4, 4, d.x - 8, 84), red)
	_centred(c, "QUIET ZONE", 66, d.x, 52, Color("f0ece0"))
	for i in 3:
		_write(c, ["No radios", "No microwave", "Door stays shut"][i], Vector2(28, 136 + i * 52), 37, PRINT)
	# No transmitting: a mast sending waves, struck through.
	var at := Vector2(337, 150)
	c.draw_line(at + Vector2(0, -12), at + Vector2(0, 28), PRINT, 5.0, true)
	c.draw_circle(at + Vector2(0, -12), 5.5, PRINT, true, -1.0, true)
	for r in [14, 24]:
		c.draw_arc(at + Vector2(0, -12), r, -0.7, 0.7, 12, PRINT, 4.0, true)
		c.draw_arc(at + Vector2(0, -12), r, PI - 0.7, PI + 0.7, 12, PRINT, 4.0, true)
	c.draw_arc(at, 38, 0, TAU, 48, red, 8.0, true)
	c.draw_line(at + Vector2(-27, -27), at + Vector2(27, 27), red, 7.0, true)
	c.draw_line(Vector2(28, 266), Vector2(d.x - 28, 266), Color(PRINT, 0.5), 2.0)
	_centred(c, "R.R.O.  RECEIVERS IN USE", 300, d.x, 20, PRINT)


## Everything printed on the rack. Each unit has a band across the sheet, where
## places are given in metres from the middle of the unit, just as for its parts.
func _draw_rack_sheet(c: Control) -> void:
	var ink := Color("23292a")
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color("9da19f"))
	for unit: String in RACK:
		if RACK[unit][2] >= 0.0:
			c.draw_rect(Rect2(0, RACK[unit][2] * RACK_PX, c.size.x, RACK[unit][1] * RACK_PX), RACK[unit][3])

	_draw_rack_recorder(c, ink)

	# The patch bay: a number under each jack, and a strip of paper over it.
	var o := _band("patch")
	_print(c, o, "SIGNAL PATCH", Vector2(-0.158, 0.106), 0.0095, ink)
	_print(c, o, "50 OHM   KEEP CORDS SHORT", Vector2(0.130, 0.106), 0.0062, ink)
	for row in 2:
		var y: float = JACK_ROWS[row]
		c.draw_rect(_area(o, Vector2(0, y + 0.0205), Vector2(0.436, 0.012)), PAPER)
		for i in 12:
			var x := -0.198 + i * 0.036
			_print(c, o, str(row * 12 + i + 1), Vector2(x, y - 0.0185), 0.0068, ink)
			_print(c, o, [["LNA A", "LNA B", "LO", "NOISE", "CAL", "MIX A", "MIX B", "NOTCH", "IF 1", "IF 2", "ADC 1", "ADC 2"],
				["TEST", "DET 1", "10 MHz", "DET 2", "A LO", "B LO", "ADC 3", "ADC 4", "SCOPE", "AUX", "SPKR", "CLOCK"]][row][i], Vector2(x, y + 0.0205), 0.0076, Color("27345a"))
			if i:
				_rule(c, o, Vector2(x - 0.018, y + 0.0145), Vector2(x - 0.018, y + 0.0265), Color("a5a28f"))
	_draw_rack_controls(c, ink)

	# Odds and ends: two units of rail, the name plate, an inventory tag, and spines for the log books.
	var y := RACK_EXTRAS * RACK_PX
	c.draw_rect(Rect2(0, y, 0.024 * RACK_PX, RAIL_STEP * RACK_PX), Color("5a636a"))
	for i in 6:
		var at := Vector2(0.012 * RACK_PX, y + (i + 0.5) * RAIL_STEP * RACK_PX / 6.0)
		c.draw_rect(Rect2(at - Vector2(8, 8), Vector2(16, 16)), Color("353c42"))
		c.draw_rect(Rect2(at - Vector2(7, 7), Vector2(14, 14)), Color("0d0e0f"))
	o = Vector2((0.13 + 0.085) * RACK_PX, y + 0.011 * RACK_PX)
	c.draw_rect(_area(o, Vector2.ZERO, Vector2(0.17, 0.022)), Color("23282c"))
	c.draw_rect(_area(o, Vector2.ZERO, Vector2(0.166, 0.018)), Color("8b9396"), false, 1.5)
	_print(c, o, "21 cm LINE RECEIVER", Vector2(0, 0), 0.0125, Color("d8dad4"))
	o = Vector2((0.32 + 0.0225) * RACK_PX, y + 0.011 * RACK_PX)
	c.draw_rect(_area(o, Vector2.ZERO, Vector2(0.045, 0.022)), Color("dcdac8"))
	_print(c, o, "R.R.O.", Vector2(0, 0.004), 0.0095, Color("35322a"))
	_print(c, o, "No. 0231", Vector2(0, -0.0055), 0.0068, Color("35322a"))
	for i in 2:
		o = Vector2((0.13 + 0.065) * RACK_PX, y + (0.026 + 0.012 + i * 0.028) * RACK_PX)
		c.draw_rect(_area(o, Vector2.ZERO, Vector2(0.134, 0.026)), PAPER)
		_print(c, o, ["R.R.O.  SKY LOG  1994", "R.R.O.  RECEIVER"][i], Vector2.ZERO, 0.012, Color("35322a"))


## The lettering on the data acquisition unit, its cards, and the tape drives.
func _draw_rack_recorder(c: Control, ink: Color) -> void:
	var o := _band("daq")
	_print(c, o, "DATA ACQUISITION", Vector2(-0.152, 0.117), 0.0105, ink)
	_print(c, o, "KESTREL 2400", Vector2(0.180, 0.117), 0.0075, ink)
	_rule(c, o, Vector2(-0.222, 0.104), Vector2(0.222, 0.104), ink)
	for i in 12:
		_print(c, o, ["7", "8", "9", "RUN", "4", "5", "6", "0", "1", "2", "3", "ENTER"][i],
			DAQ_KEYS + Vector2((i % 4) * 0.026, -(i / 4) * 0.025 - 0.0122), 0.0058, ink)
	for i in 3:
		_print(c, o, ["LOCK", "REC", "DISK"][i], Vector2(DAQ_LAMPS + 0.019, DAQ_KEYS.y - i * 0.025), 0.0066, ink)
	c.draw_rect(_area(o, Vector2(0, DAQ_CARDS), Vector2(CARD_STEP * 8.0 + 0.002, 0.108)), Color("141618"))
	for i in 8:
		var x := (i - 3.5) * CARD_STEP
		c.draw_rect(_area(o, Vector2(x, DAQ_CARDS), Vector2(CARD_STEP - 0.0016, 0.104)), Color("bfc2bd") if i < 7 else Color("a4a8a5"))
		_print(c, o, ["CPU", "A/D 1", "A/D 2", "A/D 3", "A/D 4", "CLOCK", "SCSI", ""][i], Vector2(x, DAQ_CARDS + 0.031), 0.0082, ink)
		_print(c, o, ["RESET", "MON", "MON", "MON", "MON", "MON", "", ""][i], Vector2(x, DAQ_CARDS - 0.031), 0.0062, ink)

	o = _band("drives")
	_print(c, o, "8 mm DATA CARTRIDGE", Vector2(-0.142, 0.0505), 0.0085, ink)
	_print(c, o, "MAGNAR 8500", Vector2(0.050, 0.0505), 0.0075, ink)
	_print(c, o, "SCSI", Vector2(SCSI_X, -0.020), 0.0066, ink)
	_print(c, o, "POWER", Vector2(0.165, -0.020), 0.0066, ink)
	for i in 2:
		var at := Vector2(DRIVES[i], DRIVE_Y)
		c.draw_rect(_area(o, at, DRIVE_SIZE), DRIVE)
		var pale := Color("b9bcb8")
		_print(c, o, "MAGNAR", at + Vector2(-0.053, 0.0345), 0.0062, pale)
		_print(c, o, "5.0 GB", at + Vector2(0.055, 0.0345), 0.0058, pale)
		_print(c, o, "DRIVE %d" % (i + 1), at + Vector2(-0.038, -0.0325), 0.0062, pale)
		for k in 3:
			_print(c, o, ["READY", "WRITE", "UNLOAD"][k], at + Vector2([0.006, 0.026, 0.052][k], -0.0325), 0.0052, pale)


## The lettering around the knobs and switches of the four units below the patch bay.
func _draw_rack_controls(c: Control, ink: Color) -> void:
	var o := _band("scope")
	for i in 4:
		_print(c, o, ["INTEN", "FOCUS", "X POS", "Y POS"][i], Vector2(SCOPE_KNOBS + i * 0.046, -0.1265), 0.0066, ink)
	for i in 2:
		var x: float = [0.044, 0.158][i]
		_scale(c, o, Vector2(x, -0.025), 0.0255, 9, [["5", "2", "1", ".5", ".2", ".1", "50", "20", "10"], ["1ms", ".5", ".2", ".1", "50", "20", "10", "5", "2"]][i], ink)
		_print(c, o, ["VOLTS/DIV", "TIME/DIV"][i], Vector2(x, -0.0565), 0.0075, ink)
		_print(c, o, ["SIGNAL", "NOISE"][i], Vector2(x, 0.136), 0.0075, ink)
	_rule(c, o, Vector2(-0.002, -0.074), Vector2(0.212, -0.074), ink)
	_rule(c, o, Vector2(0.101, -0.066), Vector2(0.101, 0.010), ink)
	_print(c, o, "POWER", Vector2(0.036, -0.0885), 0.0066, ink)
	for i in 3:
		_print(c, o, ["AUX 1", "AUX 2", "TRIG"][i], Vector2(0.100 + i * 0.045, -0.0885), 0.0066, ink)

	o = _band("synth")
	_print(c, o, "LO SYNTHESIZER", Vector2(-0.152, 0.089), 0.0105, ink)
	_print(c, o, "KESTREL 860", Vector2(0.060, 0.089), 0.0075, ink)
	_rule(c, o, Vector2(-0.222, 0.075), Vector2(0.222, 0.075), ink)
	for i in 6:
		_print(c, o, ["10M", "1M", "100k", "10k", "1k", "100"][i], Vector2(SYNTH_KEYS + i * 0.031, -0.0645), 0.0068, ink)
	_print(c, o, "LOCK", Vector2(SYNTH_KEYS + 0.022, -0.022), 0.0066, ink)
	_print(c, o, "SWEEP", Vector2(SYNTH_KEYS + 0.088, -0.022), 0.0066, ink)
	_rule(c, o, Vector2(SYNTH_KEYS - 0.013, -0.075), Vector2(SYNTH_KEYS + 0.168, -0.075), ink)
	_print(c, o, "STEP  Hz", Vector2(SYNTH_KEYS + 0.078, -0.084), 0.0068, ink)
	for i in 40:
		var d := Vector2.from_angle(i * TAU / 40.0)
		_rule(c, o, Vector2(0.074, 0.004) + d * 0.0395, Vector2(0.074, 0.004) + d * (0.0465 if i % 5 == 0 else 0.043), ink)
	_print(c, o, "TUNE", Vector2(0.074, -0.056), 0.0085, ink)
	_print(c, o, "LO MON", Vector2(0.180, 0.025), 0.0068, ink)
	_print(c, o, "REF MON", Vector2(0.180, -0.060), 0.0068, ink)

	o = _band("notch")
	_print(c, o, "NOTCH FILTER", Vector2(-0.160, 0.084), 0.0105, ink)
	_print(c, o, "KESTREL 312", Vector2(0.090, 0.084), 0.0075, ink)
	_rule(c, o, Vector2(-0.222, 0.071), Vector2(0.222, 0.071), ink)
	for i in 3:
		var x := NOTCH_LEFT + i * NOTCH_STEP
		_scale(c, o, Vector2(x, 0.014), 0.026, 7, [["55", "57", "59", "61", "63", "65", "67"], ["64", "66", "68", "70", "72", "74", "76"],
			["73", "75", "77", "79", "81", "83", "85"]][i], ink)
		_print(c, o, "NOTCH %d  MHz" % (i + 1), Vector2(x, -0.029), 0.0072, ink)
		_print(c, o, "IN", Vector2(x - 0.0285, -0.058), 0.0066, ink)
		_print(c, o, "OUT", Vector2(x - 0.0285, -0.074), 0.0066, ink)
		_rule(c, o, Vector2(x + NOTCH_STEP * 0.5, -0.085), Vector2(x + NOTCH_STEP * 0.5, 0.060), ink)
	_print(c, o, "MON", Vector2(0.180, 0.030), 0.0068, ink)
	_print(c, o, "OVLD", Vector2(0.180, -0.009), 0.0066, ink)
	_print(c, o, "IN", Vector2(0.180, -0.066), 0.0068, ink)

	o = _band("amp")
	_print(c, o, "IF AMPLIFIER", Vector2(-0.162, 0.086), 0.0105, ink)
	_print(c, o, "KESTREL 104", Vector2(0.050, 0.086), 0.0075, ink)
	_rule(c, o, Vector2(-0.222, 0.073), Vector2(0.222, 0.073), ink)
	_print(c, o, "-30      -20      -10       0      +3 dB", Vector2(-0.110, -0.040), 0.0066, ink)
	for i in 4:
		var at := Vector2(0.016 + (i % 2) * 0.068, 0.040 - (i / 2) * 0.072)
		_scale(c, o, at, 0.0215, 11, [], ink)
		_print(c, o, "GAIN " + "ABCD"[i], at + Vector2(0, -0.0275), 0.0070, ink)
	c.draw_rect(_area(o, Vector2(0.050, 0.001), Vector2(0.136, 0.142)), ink, false, 1.5)
	_print(c, o, "MAINS", Vector2(0.166, 0.020), 0.0066, ink)
	_print(c, o, "2 A", Vector2(0.203, 0.020), 0.0066, ink)
	_print(c, o, "IF OUT", Vector2(0.180, -0.078), 0.0068, ink)
	_print(c, o, "70 MHz   100 dB", Vector2(-0.120, -0.062), 0.0075, ink)
	_print(c, o, "CALIBRATED  12 SEP 94", Vector2(-0.120, -0.078), 0.0060, Color("27345a"))


## The middle of a unit's band on the sheet, in pixels.
func _band(unit: String) -> Vector2:
	return Vector2(RACK_W * 0.5, RACK[unit][2] + RACK[unit][1] * 0.5) * RACK_PX


func _area(o: Vector2, at: Vector2, dims: Vector2) -> Rect2:
	return Rect2(o + Vector2(at.x - dims.x * 0.5, -at.y - dims.y * 0.5) * RACK_PX, dims * RACK_PX)


## Lettering centred on a point. `size` is the height of the font, in metres.
func _print(c: Control, o: Vector2, s: String, at: Vector2, size: float, col: Color) -> void:
	var fs := roundi(size * RACK_PX)
	var font := c.get_theme_default_font()
	var w := font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	c.draw_string(font, (o + Vector2(at.x, -at.y) * RACK_PX + Vector2(-w * 0.5, fs * 0.36)).round(), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)


func _rule(c: Control, o: Vector2, a: Vector2, b: Vector2, col: Color) -> void:
	c.draw_line(o + Vector2(a.x, -a.y) * RACK_PX, o + Vector2(b.x, -b.y) * RACK_PX, col, 1.6, true)


## Marks around a knob from lower left to lower right, with a value at each.
func _scale(c: Control, o: Vector2, at: Vector2, r: float, count: int, values: Array, col: Color) -> void:
	for i in count:
		var a := lerpf(-2.1, 2.1, i / (count - 1.0))
		var d := Vector2(sin(a), cos(a))
		_rule(c, o, at + d * r * 0.93, at + d * (r * 1.06 + 0.001), col)
		if values:
			_print(c, o, values[i], at + d * (r + 0.0075), 0.0062, col)


## Everything on the rack that glows. The colours are toned down, as the room is dim.
func _draw_rack_lit(c: Control) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color("0b0c0d"))
	_draw_scope(c)
	_draw_meter(c, Vector2(400, 0), "dB")
	_draw_meter(c, Vector2(400, 150), "K")
	_draw_daq(c, Vector2(0, 712))
	for i in 2:
		c.draw_rect(Rect2(400 + i * 116, 300, 112, 36), Color("0a1f16"))
		_write(c, ["WR 3.1 GB", "EJECTED"][i], Vector2(408 + i * 116, 325), 19, Color("6fe0a0"))
	for i in LAMPS.size():
		c.draw_rect(Rect2(480 + i * 30, 410, 20, 20), Color(LAMPS.values()[i]))
	# The local oscillator: 70 MHz below where the receiver was tuned last, in seven-segment digits.
	c.draw_rect(Rect2(0, 400, 458, 120), Color("170808"))
	var x := 24.0
	for i in 9:
		if "1230.0000"[i] == ".":
			c.draw_circle(Vector2(x - 6, 488), 4.5, Color("ff4a34"))
			x += 8.0
			continue
		_draw_digit(c, Vector2(x, 430), int("1230.0000"[i]))
		x += 44.0
	_write(c, "MHz", Vector2(396, 490), 24, Color("c04030"))
	# Twelve lamps for each channel of the amplifier; the last one lit is a real lamp.
	for i in 4:
		var y := 28.0 + i * 45.0
		_write(c, "ABCD"[i], Vector2(14, 520 + y + 7), 20, Color("8a8d88"))
		for k in 12:
			var col := Color("4fd86a") if k < 8 else (Color("e8973a") if k < 10 else Color("e8513a"))
			c.draw_rect(Rect2(43 + k * 27, 520 + y - 9, 22, 18), col if k < AMP_LEVELS[i] else col * Color(0.17, 0.17, 0.17))


func _draw_digit(c: Control, at: Vector2, n: int) -> void:
	# Which of the bars are lit: top, two on the right, bottom, two on the left, middle.
	var on: String = ["1111110", "0110000", "1101101", "1111001", "0110011", "1011011", "1011111", "1110000", "1111111", "1111011"][n]
	var corners := [Vector2(0, 0), Vector2(26, 0), Vector2(26, 29), Vector2(26, 58), Vector2(0, 58), Vector2(0, 29)]
	for i in 7:
		var a: Vector2 = corners[i] if i < 6 else corners[5]
		var b: Vector2 = corners[(i + 1) % 6] if i < 6 else corners[2]
		var inset := (b - a).normalized() * 3.5
		var lean := func(p: Vector2) -> Vector2: return at + p + Vector2((58 - p.y) * 0.12, 0)
		c.draw_line(lean.call(a + inset), lean.call(b - inset), Color("ff4a34") if on[i] == "1" else Color("35100c"), 5.5, true)


func _draw_scope(c: Control) -> void:
	# The tube is a little darker towards its edge.
	c.draw_rect(Rect2(0, 0, 400, 400), Color("03100a"))
	for i in 8:
		c.draw_circle(Vector2(200, 200), 235 - i * 22, Color("03100a").lerp(Color("072519"), (i + 1) / 8.0))
	var grid := Color(0.35, 0.8, 0.5, 0.28)
	for i in 9:
		c.draw_line(Vector2(40 + i * 40, 40), Vector2(40 + i * 40, 360), grid, 1.5)
		c.draw_line(Vector2(40, 40 + i * 40), Vector2(360, 40 + i * 40), grid, 1.5)
	for i in 41:
		c.draw_line(Vector2(40 + i * 8, 195), Vector2(40 + i * 8, 205), grid, 1.5)
		c.draw_line(Vector2(195, 40 + i * 8), Vector2(205, 40 + i * 8), grid, 1.5)
	var pts := PackedVector2Array()
	for i in 161:
		pts.append(Vector2(40 + i * 2, 200 + sin(i * 0.16) * 105 * exp(-pow((i - 80) / 45.0, 2))))
	c.draw_polyline(pts, Color(0.3, 1.0, 0.5, 0.12), 22.0, true)
	c.draw_polyline(pts, Color(0.3, 1.0, 0.5, 0.25), 11.0, true)
	c.draw_polyline(pts, Color("9dffb8"), 4.0, true)
	_write(c, "2 V   50 us", Vector2(46, 30), 17, Color(0.5, 0.95, 0.65, 0.7))
	# A soft reflection of the room in the glass.
	c.draw_colored_polygon(PackedVector2Array([Vector2(30, 60), Vector2(130, 20), Vector2(170, 20), Vector2(30, 110)]), Color(0.8, 0.95, 0.9, 0.05))


func _draw_meter(c: Control, at: Vector2, unit: String) -> void:
	var ink := Color("2b2a26")
	c.draw_rect(Rect2(at, Vector2(220, 148)), Color("aca081"))
	c.draw_rect(Rect2(at + Vector2(10, 8), Vector2(200, 132)), Color("b9ad8c"))
	# The marks are centred on the pivot of the needle.
	var o := at + Vector2(110, 150)
	c.draw_arc(o, 104, PI * 0.5 + PI - 0.78, PI * 1.5 + 0.35, 30, ink, 2.0, true)
	c.draw_arc(o, 104, PI * 1.5 + 0.35, PI * 1.5 + 0.78, 12, Color("a8281e"), 6.0, true)
	var font := c.get_theme_default_font()
	for i in 21:
		var a := lerpf(-0.78, 0.78, i / 20.0)
		var d := Vector2(sin(a), -cos(a))
		c.draw_line(o + d * 104, o + d * (117 if i % 4 == 0 else 111), ink if a < 0.36 else Color("a8281e"), 2.0, true)
		if i % 4 == 0:
			c.draw_string(font, o + d * 126 + Vector2(-20, 5), str(i / 4 * 10), HORIZONTAL_ALIGNMENT_CENTER, 40, 14, ink)
	c.draw_string(font, at + Vector2(0, 92), unit, HORIZONTAL_ALIGNMENT_CENTER, 220, 21, ink)
	c.draw_colored_polygon(PackedVector2Array([at + Vector2(12, 60), at + Vector2(70, 8), at + Vector2(105, 8), at + Vector2(12, 92)]), Color(1, 1, 1, 0.09))


## The display of the data acquisition unit: the scan being recorded, and its spectrum.
func _draw_daq(c: Control, at: Vector2) -> void:
	var glow := Color("62d8c4")
	var dim := Color("2f7a70")
	c.draw_rect(Rect2(at, Vector2(640, 160)), Color("04110f"))
	_write(c, "SCAN 0127", at + Vector2(24, 40), 27, glow)
	_write(c, "RECORDING", at + Vector2(24, 76), 27, glow)
	_write(c, "1024 CH   INT 10 s", at + Vector2(24, 106), 18, dim)
	# The hydrogen line stands out of the noise.
	var rng := RandomNumberGenerator.new()
	rng.seed = 1024
	for i in 48:
		var h := 14.0 + rng.randf() * 12.0 + 66.0 * exp(-pow((i - 27) / 2.6, 2))
		c.draw_rect(Rect2(at + Vector2(280 + i * 7, 112 - h), Vector2(5, h)), glow)
	c.draw_line(at + Vector2(276, 115), at + Vector2(618, 115), dim, 2.0)
	for i in 5:
		c.draw_string(c.get_theme_default_font(), at + Vector2(2 + i * 127, 146), ["SCAN", "SPECT", "GAIN", "TAPE", "STOP"][i], HORIZONTAL_ALIGNMENT_CENTER, 128, 17, dim)


func _draw_clock(c: Control, d: Vector2) -> void:
	var o := d * 0.5
	var ink := Color("2a2c2e")
	c.draw_circle(o, 170, Color("dfdccd"))
	c.draw_arc(o, 163, 0, TAU, 90, Color("c3c0b0"), 8.0, true)  # the shade under the rim
	for i in 60:
		var dir := Vector2.from_angle(i * TAU / 60.0)
		c.draw_line(o + dir * (137 if i % 5 == 0 else 146), o + dir * 154, ink, 6.0 if i % 5 == 0 else 2.2, true)
	var font := c.get_theme_default_font()
	for h in range(1, 13):
		var at := o + Vector2.from_angle(h * TAU / 12.0 - PI * 0.5) * 113
		var w := font.get_string_size(str(h), HORIZONTAL_ALIGNMENT_LEFT, -1, 40).x
		_write(c, str(h), at + Vector2(-w * 0.5, 14), 40, ink)
	_centred(c, "CORVAL", o.y + 56, d.x, 15, ink)
	_centred(c, "QUARTZ", o.y + 73, d.x, 12, Color(ink, 0.8))
	# A reflection in the glass.
	c.draw_colored_polygon(PackedVector2Array([o + Vector2(-118, 62), o + Vector2(-130, 26), o + Vector2(26, -130), o + Vector2(62, -118)]), Color(1, 1, 1, 0.10))


## The two stickers on the front of the computer, with a gap between them.
func _draw_stickers(c: Control) -> void:
	var font := c.get_theme_default_font()
	var blue := Color("2d5a86")
	c.draw_rect(Rect2(Vector2.ZERO, c.size), BEIGE)
	c.draw_rect(Rect2(0, 0, 134, 128), Color("b4bcc4"))
	c.draw_set_transform(Vector2(67, 52), -0.15, Vector2(1.0, 0.72))
	c.draw_arc(Vector2.ZERO, 50, 0.3, TAU - 0.2, 40, blue, 6.0, true)
	c.draw_set_transform(Vector2.ZERO)
	c.draw_string(font, Vector2(0, 68), "586", HORIZONTAL_ALIGNMENT_CENTER, 134, 42, blue)
	c.draw_string(font, Vector2(0, 118), "PROCESSOR", HORIZONTAL_ALIGNMENT_CENTER, 134, 18, blue)
	c.draw_rect(Rect2(151, 0, 134, 128), Color("d2d6d8"))
	c.draw_string(font, Vector2(151, 24), "Ready for", HORIZONTAL_ALIGNMENT_CENTER, 134, 18, BLACK)
	for i in 5:
		c.draw_rect(Rect2(170 + i * 20, 76 - i * 9, 15, 14 + i * 9), [Color("c23b2e"), Color("d9a62c"), Color("3f8f4f"), Color("2f5d8a"), Color("6a4a8a")][i])
	c.draw_string(font, Vector2(151, 116), "MULTIMEDIA", HORIZONTAL_ALIGNMENT_CENTER, 134, 18, BLACK)


# --- pieces ---

## A label lying flat, face up, showing the part of a drawn sheet inside `cut` (pixels).
func _sticker(dims: Vector2, at: Vector3, m: StandardMaterial3D, cut: Rect2, parent: Node3D, whole := PHONE_SHEET) -> void:
	var label := _quad(dims, at, m, parent)
	label.rotation.x = -PI * 0.5
	var uvs: PackedVector2Array = label.arrays[Mesh.ARRAY_TEX_UV]
	for i in uvs.size():
		uvs[i] = (cut.position + uvs[i] * cut.size) / Vector2(whole)
	label.arrays[Mesh.ARRAY_TEX_UV] = uvs


## A soft dark patch under something on the desk. `at.y` is above the desk top.
func _shadow(dims: Vector2, at: Vector3) -> void:
	_quad(dims, Vector3(at.x, TOP + 0.0012 + at.y, at.z), _blob).rotation.x = -PI * 0.5


func _crumple(at: Vector3, r: float, dice: int) -> void:
	var ball := _mesh(Shapes.crumple(r, PAPER.darkened([0.04, 0.14, 0.08][dice % 3]), dice), _mat(Color.WHITE), at)
	ball.rotation = Vector3(_rng.randf(), _rng.randf(), _rng.randf()) * TAU


## A round knob on a skirt, turned `aim` from straight up.
func _knob(at: Vector3, r: float, parent: Node3D, aim := 0.0) -> void:
	var black := _mat(BLACK, 0.4)
	_turned([[r * 1.35, 0.0], [r * 1.35, 0.0018], [r, 0.0045], [r * 0.93, r * 0.9 + 0.004], [r * 0.82, r + 0.005]], at, black, parent, 22)
	_turned([[r * 0.82, r + 0.005], [0.0, r + 0.0051]], at, _mat(Color("8c9192"), 0.3), parent, 22)
	var out := Vector3(sin(aim), cos(aim), 0)
	_box(Vector3(0.0018, r * 0.62, 0.0008), at + out * r * 0.42 + Vector3(0, 0, r + 0.0052), _mat(Color("2c2e31"), 0.4), parent, 0.0).rotation.z = -aim
	_box(Vector3(0.0018, r * 0.30, 0.0010), at + out * r * 1.18 + Vector3(0, 0, 0.0035), _mat(Color("e4e2d4")), parent, 0.0).rotation.z = -aim


## A push button in a dark ring, facing you.
func _round_button(at: Vector3, r: float, m: Material, gap: Material, parent: Node3D) -> void:
	_mesh(Shapes.lathe([[r * 1.15, 0.0], [r * 1.15, 0.0006], [0.0, 0.0006]], 24), gap, at, parent).rotation.x = PI * 0.5
	_mesh(Shapes.lathe([[r, 0.0], [r, 0.003], [r * 0.85, 0.004], [0.0, 0.004]], 24), m, at, parent).rotation.x = PI * 0.5


func _omni(at: Vector3, c: Color, energy: float, reach: float) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.position = at
	l.light_color = c
	l.light_energy = energy
	l.omni_range = reach
	add_child(l)
	return l


## Every distinct set of material features is another shader to compile, which
## holds up the first frame. So all plain surfaces carry vertex colours (used by
## the landscape) and emission (used by the lamps), whether they need them or not.
func _share(m: StandardMaterial3D) -> void:
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.emission_enabled = true


## A plain surface. The same colour and roughness always give the same material.
func _mat(c: Color, rough := 0.9) -> StandardMaterial3D:
	var key := "%s/%.2f" % [c.to_html(), rough]
	if not _mats.has(key):
		var m := StandardMaterial3D.new()
		m.albedo_color = c
		m.roughness = rough
		_share(m)
		_mats[key] = m
		_plain[m] = true
	return _mats[key]


## A surface with grain from _grains, laid on from all sides so nothing needs UVs.
func _grained(c: Color, kind: String, density: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.albedo_texture = _grains[kind]
	m.roughness = 0.92
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3.ONE * density
	return m


func _flat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	_unshade(m)
	return m


func _unshade(m: StandardMaterial3D) -> void:
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.disable_fog = true


func _glow(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c * 0.3
	_share(m)
	m.emission = c
	return m


func _led(at: Vector3, c: Color, rate: float, parent: Node3D) -> void:
	var m := _glow(c)
	_box(Vector3(0.009, 0.007, 0.005), at, m, parent)
	_leds.append({"mat": m, "rate": rate, "phase": _rng.randf() * PI * 0.5})


## The same kind of light, not lit.
func _led_off(at: Vector3, c: Color, parent: Node3D) -> void:
	_box(Vector3(0.009, 0.007, 0.005), at, _mat(c.darkened(0.75), 0.4), parent)


## Printed lettering, `h` metres tall.
func _text(s: String, at: Vector3, h: float, c: Color, parent: Node3D) -> Label3D:
	var l := Label3D.new()
	l.text = s
	l.font_size = 48
	l.pixel_size = h / 48.0
	l.outline_size = 0
	l.modulate = c
	l.shaded = true
	l.double_sided = false
	l.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	l.position = at
	parent.add_child(l)
	return l


func _mesh(arrays: Array, m: Material, at := Vector3.ZERO, parent: Node3D = null) -> Part:
	var part := Part.new()
	part.arrays = arrays
	part.material = m
	part.position = at
	(parent if parent else self).add_child(part)
	_parts.append(part)
	return part


func _box(dims: Vector3, at: Vector3, m: Material, parent: Node3D = null, bevel := -1.0) -> Part:
	return _mesh(Shapes.box(dims, bevel), m, at, parent)


func _quad(dims: Vector2, at: Vector3, m: Material, parent: Node3D = null) -> Part:
	var mesh := QuadMesh.new()
	mesh.size = dims
	return _mesh(mesh.get_mesh_arrays(), m, at, parent)


func _ball(r: float, at: Vector3, m: Material, parent: Node3D = null, segs := 20) -> Part:
	var mesh := SphereMesh.new()
	mesh.radius = r
	mesh.height = r * 2.0
	mesh.radial_segments = segs
	mesh.rings = maxi(3, segs / 2)
	return _mesh(mesh.get_mesh_arrays(), m, at, parent)


func _cylinder(r: float, h: float, at: Vector3, m: Material, parent: Node3D = null, r_top := -1.0, segs := 24) -> Part:
	var mesh := CylinderMesh.new()
	mesh.top_radius = r_top if r_top >= 0.0 else r
	mesh.bottom_radius = r
	mesh.height = h
	mesh.radial_segments = segs
	mesh.rings = 0
	return _mesh(mesh.get_mesh_arrays(), m, at, parent)


## A round bar from a to b, `r_a` thick, or tapering to `r_b` at b.
func _rod(a: Vector3, b: Vector3, r_a: float, m: Material, parent: Node3D = null, r_b := -1.0) -> Part:
	var bar := _cylinder(r_a, a.distance_to(b), (a + b) * 0.5, m, parent, r_b, 8)
	bar.quaternion = Quaternion(Vector3.UP, (b - a).normalized())
	return bar


## Joins all parts that share a kind of surface and layer into one mesh.
func _merge() -> void:
	var groups := {}
	for part in _parts:
		var root: Node3D = self
		for m in _moving:
			if m.is_ancestor_of(part):
				root = m
		var xf := part.transform
		var up := part.get_parent()
		while up != root:
			xf = (up as Node3D).transform * xf
			up = up.get_parent()
		# Plain surfaces that differ only in colour become one: the colour moves
		# from the material to the mesh.
		var material := part.material as StandardMaterial3D
		var color := Color.WHITE
		if material and _plain.has(material) and part.arrays[Mesh.ARRAY_COLOR] == null:
			color = material.albedo_color
			material = _mat(Color.WHITE, material.roughness)
		var key := [root, material if material else part.material, part.layers]
		if not groups.has(key):
			groups[key] = []
		groups[key].append([part.arrays, xf, color])
	for key in groups:
		var joined := MeshInstance3D.new()
		joined.mesh = Shapes.join(groups[key])
		joined.material_override = key[1]
		joined.layers = key[2]
		# A lamp redraws all its shadows whenever something that casts one moves.
		# The needles never stop, and their shadows are too small to see.
		# The chair turns as you sit down, and its shadow is hardly in view.
		if not key[0] in [self, _handset, _rest_cord, _dish, _dish_head]:
			joined.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		key[0].add_child(joined)
	for part in _parts:
		part.queue_free()
	_parts.clear()


## Shaders are compiled the first time something is drawn with them, and the
## Compatibility renderer can't do that ahead of time. Drawing one new kind of
## material per frame spreads the work out, so the game never freezes for long.
func _warm_up() -> void:
	var kinds := {}
	var all := find_children("*", "GeometryInstance3D", true, false)
	for g: GeometryInstance3D in all:
		g.visible = false
		var m := g.material_override as StandardMaterial3D
		var kind := g.get_class()
		if m:
			kind = str([m.shading_mode, m.transparency, m.uv1_triplanar])
		elif g == _cord:
			kind = "cord"
		elif g.material_override is ShaderMaterial and g.layers == OVERHEAD:
			kind = "fitting"
		elif g is MeshInstance3D:
			kind = "glass"
		if not kinds.has(kind):
			kinds[kind] = []
		kinds[kind].append(g)
	for kind in kinds:
		for g in kinds[kind]:
			g.visible = true
		await get_tree().process_frame
	await get_tree().process_frame
	_show_handset()
	warm = true


## Swaps the drawn papers for copies with mipmaps, so small print doesn't shimmer.
func _settle_papers() -> void:
	if DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	for p in _papers:
		var img: Image = p.view.get_texture().get_image()
		img.generate_mipmaps()
		p.mat.albedo_texture = ImageTexture.create_from_image(img)
		p.view.queue_free()
	_papers.clear()
