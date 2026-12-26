class_name LitWindow
extends RefCounted
## The window of the control room as you see it from outside. The room behind it isn't drawn: there is one picture
## of it, taken from the window by tools/make_window.gd. Every point of the glass looks up where the line from your
## eyes meets the walls, so that the room has depth, and moves as you walk past.

const FROM := Vector3(0, 1.83, -0.55)  ## Where the picture is taken from, looking straight in,
const LENS := 126.0                    ## and how much of the room it takes in, in degrees.
const HIGH := 2.71                     ## The ceiling.
const PANE := Vector2(1.14, 0.92)
const AT := Vector2(0.6, 1.83)         ## The middle of a pane: to both sides, and up.

## wreck.gd uses this too, for when the window breaks.
const SEE_IN := "
uniform sampler2D room : source_color, filter_linear_mipmap, repeat_disable;
uniform float level = 1.0;  // how much light is on in there
// What you see from `eye` at the place `on` in the glass.
vec3 see_in(vec3 on, vec3 way) {
	const vec3 LOW = LOWEST;
	const vec3 TOP = HIGHEST;
	const vec3 FROM = STOOD;
	way.z = max(way.z, 0.001);
	vec3 to = (mix(LOW, TOP, step(0.0, way)) - on) / (way + vec3(equal(way, vec3(0.0))) * 1e-5);
	vec3 seen = on + way * min(to.x, min(to.y, to.z)) - FROM;
	seen.z = max(seen.z, 0.02);
	vec2 at = vec2(-seen.x / ASPECT, -seen.y) / (seen.z * SPREAD) * 0.5 + 0.5;
	vec3 light = texture(room, at).rgb * vec3(1.55, 1.24, 0.86);
	// The blind, pulled up, with its slats on top of each other, and the cactus on the sill.
	vec3 near = on + way * 0.10 / way.z;
	float slat = 0.55 + 0.45 * smoothstep(0.2, 0.8, fract(near.y * 90.0));
	light = mix(light, vec3(0.15, 0.125, 0.075) * slat, smoothstep(2.155, 2.16, near.y));
	vec2 plant = near.xy - vec2(0.62, 1.38);
	float body = length(vec2(plant.x, plant.y - clamp(plant.y, 0.09, 0.175))) - 0.026;
	vec2 pot = abs(plant - vec2(0.0, 0.03)) - vec2(0.036 + 0.12 * (plant.y - 0.03), 0.035);
	light = mix(light, vec3(0.045, 0.070, 0.030), 1.0 - smoothstep(-0.002, 0.003, min(body, max(pot.x, pot.y))));
	return light * level;
}
// The glass itself: the night sky in it, more of it at a slant, and the dust along the edges.
vec3 on_glass(vec3 on, vec3 way) {
	float slant = pow(1.0 - clamp(way.z, 0.0, 1.0), 3.0);
	vec2 edge = vec2(0.57, 0.46) - abs(vec2(abs(on.x) - 0.6, on.y - 1.83));
	float dust = exp(-min(edge.x, edge.y) / 0.035);
	return mix(vec3(0.008, 0.016, 0.028), vec3(0.03, 0.06, 0.10), smoothstep(1.4, 2.3, on.y)) * (0.35 + 2.0 * slant) + vec3(0.02, 0.022, 0.022) * dust;
}
"
const GLASS := "shader_type spatial;
render_mode unshaded, fog_disabled;
SEE_IN
varying vec3 on;
void vertex() {
	on = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	vec3 way = normalize(on - INV_VIEW_MATRIX[3].xyz);
	ALBEDO = see_in(on, way) + on_glass(on, way);
}"


static func see_in() -> String:
	var r: Rect2 = FloorPlan.ROOMS.control
	var aspect := 2048.0 / 1400.0
	return SEE_IN.replace("LOWEST", "vec3(%f, 0.0, %f)" % [r.position.x, r.position.y]).replace("HIGHEST", "vec3(%f, %f, %f)" % [r.end.x, HIGH, r.end.y]) \
		.replace("STOOD", "vec3(%f, %f, %f)" % [FROM.x, FROM.y, FROM.z]).replace("ASPECT", "%f" % aspect).replace("SPREAD", "%f" % tan(deg_to_rad(LENS * 0.5)))


## Puts the two panes on the wall that `f` is on.
static func build(st: Station, f: Node3D) -> void:
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = GLASS.replace("SEE_IN", see_in())
	m.set_shader_parameter("room", load("res://textures/control_room.webp"))
	m.set_shader_parameter("level", 1.0)
	st.panes.append(m)
	for s in [-1.0, 1.0]:
		st._quad(PANE, Vector3(s * AT.x, AT.y, 0.008), m, f)
