class_name Crt
extends ColorRect
## The receiver's monitor: an old curved CRT. Drawn over the sky, the
## pictures and the line, but under the keys and buttons, so those stay crisp.
##
## `power` 1 is on, 0 is off: switching off squeezes the picture into a
## line, then a dot, the way old tubes did. `noise` is a burst of static.
##
## A computer that can't keep up is switched to OVERLAY instead (see quality.gd):
## the same scanlines, dark rim, static and switching off, drawn over the picture
## without reading the whole screen back every frame, which is slow.

## The glass has rounded corners. Outside them is the room (see room.gd).
const CORNER := 0.026  ## Their radius, as a part of the height.
const ROOM := """
uniform sampler2D room : filter_linear;
uniform float room_light = 0.0;
uniform vec2 px = vec2(960.0, 720.0);
uniform float corner = 0.0;

vec4 rounded(vec4 c, vec2 uv, vec2 at) {
	vec2 d = max(abs(uv - 0.5) * px - px * 0.5 + corner, 0.0);
	float outside = corner > 0.0 ? smoothstep(-0.7, 0.7, length(d) - corner) : 0.0;
	return mix(c, vec4(texture(room, at).rgb * room_light, 1.0), outside);
}
"""

const SHADER := """
shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear;
uniform vec4 area = vec4(0.0, 0.0, 1.0, 1.0);  // the part of the window that is the monitor
uniform float power = 1.0;
uniform float noise = 0.0;
uniform float curve = 0.035;
uniform float lines = 300.0;
ROOM
float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

vec3 picture(vec2 q) {
	return texture(screen_tex, area.xy + clamp(q, 0.0, 1.0) * area.zw).rgb;
}

void fragment() {
	vec2 uv = UV;
	// Curved glass.
	vec2 c = uv * 2.0 - 1.0;
	c *= 1.0 + curve * dot(c.yx, c.yx);
	uv = c * 0.5 + 0.5;

	// Switching off: first squeeze to a line, then shrink the line to a dot.
	float sy = clamp((power - 0.45) / 0.55, 0.004, 1.0);
	float sx = clamp(power / 0.45, 0.0, 1.0);
	vec2 q = (uv - 0.5) / vec2(max(sx, 0.002), sy) + 0.5;

	// Static: rolling bands that shove whole rows sideways.
	if (noise > 0.0) {
		float band = step(0.5, hash(vec2(floor(q.y * 40.0), floor(TIME * 18.0))));
		q.x += (hash(vec2(q.y, TIME)) - 0.5) * 0.04 * noise * band;
	}

	vec3 col = vec3(0.0);
	if (q.x >= 0.0 && q.x <= 1.0 && q.y >= 0.0 && q.y <= 1.0) {
		float split = 0.0007 + 0.004 * noise;
		col.r = picture(q + vec2(split, 0.0)).r;
		col.g = picture(q).g;
		col.b = picture(q - vec2(split, 0.0)).b;
		col += (hash(q * 512.0 + TIME) - 0.5) * (0.03 + 0.35 * noise);
		// The beam gets brighter as it is squeezed.
		col *= 1.0 + (1.0 - sy) * 2.5 + (1.0 - sx) * 3.0;
	}
	// Scanlines and a soft slow roll.
	float sl = 0.84 + 0.16 * sin(uv.y * lines * 6.2832);
	float roll = 0.97 + 0.03 * sin(uv.y * 3.0 - TIME * 1.3);
	col *= sl * roll;
	// Darker towards the rim, black outside the glass.
	vec2 v = uv * (1.0 - uv);
	col *= clamp(pow(v.x * v.y * 18.0, 0.22), 0.0, 1.0);
	if (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0) {
		col = vec3(0.0);
	}
	COLOR = rounded(vec4(col, 1.0), UV, SCREEN_UV);
}
"""

## Drawn on top of the picture; never reads the screen.
const OVERLAY := """
shader_type canvas_item;
render_mode unshaded;

uniform float power = 1.0;
uniform float noise = 0.0;
uniform float lines = 300.0;
ROOM
float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec2 uv = UV;
	float sy = clamp((power - 0.45) / 0.55, 0.004, 1.0);
	float sx = clamp(power / 0.45, 0.0, 1.0);
	vec2 d = abs(uv - 0.5) * 2.0;
	if (d.x > sx || d.y > sy) {
		COLOR = vec4(0.0, 0.0, 0.0, 1.0);
	} else if (sy < 0.999) {
		// Squeezed to a line or a dot: a bright beam, fading at its ends.
		float k = (1.0 - sy) * (1.0 - d.x * 0.6);
		COLOR = vec4(0.85, 1.0, 0.95, clamp(k * 1.3, 0.0, 0.95));
	} else {
		float sl = 0.84 + 0.16 * sin(uv.y * lines * 6.2832);
		float roll = 0.97 + 0.03 * sin(uv.y * 3.0 - TIME * 1.3);
		vec2 v = uv * (1.0 - uv);
		float vig = clamp(pow(v.x * v.y * 18.0, 0.22), 0.0, 1.0);
		float dark = 1.0 - sl * roll * vig;
		COLOR = vec4(0.0, 0.0, 0.0, clamp(dark, 0.0, 1.0));
		if (noise > 0.0) {
			float band = step(0.5, hash(vec2(floor(uv.y * 40.0), floor(TIME * 18.0))));
			float speck = hash(uv * 512.0 + TIME) * noise * (0.15 + 0.35 * band);
			COLOR = vec4(vec3(step(0.5, hash(uv * 300.0 - TIME))), clamp(dark + speck, 0.0, 1.0));
			COLOR.rgb *= step(0.001, speck);
		}
	}
	COLOR = rounded(COLOR, UV, SCREEN_UV);
}
"""

var power := 1.0:
	set(v):
		power = v
		_mat.set_shader_parameter("power", v)
var noise := 0.0
var room: Room  ## What is around the monitor, once there is something.

var is_light := false  ## Using OVERLAY.
var _mat: ShaderMaterial


func _init() -> void:
	_mat = ShaderMaterial.new()
	material = _mat
	_use("--crt-overlay" in OS.get_cmdline_user_args())


func _use(light: bool) -> void:
	is_light = light
	var sh := Shader.new()
	sh.code = (OVERLAY if light else SHADER).replace("ROOM", ROOM)
	_mat.shader = sh


## Changes to the cheap version for good, behind a burst of static.
func lighten() -> void:
	if not is_light:
		_use(true)
		glitch(0.5)


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## A burst of static that dies away.
func glitch(amount := 1.0) -> void:
	noise = maxf(noise, amount)


func switch_on(sec := 0.9) -> void:
	power = 0.0
	create_tween().tween_property(self, "power", 1.0, sec).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)


func switch_off(sec := 1.1) -> void:
	create_tween().tween_property(self, "power", 0.0, sec).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)


func _process(delta: float) -> void:
	position = Vector2.ZERO
	size = get_parent_area_size()
	noise = move_toward(noise, 0.0, delta * 1.2)
	_mat.set_shader_parameter("noise", noise)
	var glass := get_parent() as Glass
	var view := get_viewport_rect().size
	_mat.set_shader_parameter("area", Vector4(glass.position.x / view.x, glass.position.y / view.y, size.x / view.x, size.y / view.y))
	_mat.set_shader_parameter("px", size)
	_mat.set_shader_parameter("corner", 0.0 if glass.whole else size.y * CORNER)
	if room:
		_mat.set_shader_parameter("room", room.texture())
		_mat.set_shader_parameter("room_light", room.light)
	var lines := get_parent_area_size().y * 0.42
	_mat.set_shader_parameter("lines", lines)
