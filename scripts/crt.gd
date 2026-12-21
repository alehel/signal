class_name Crt
extends ColorRect
## The receiver's monitor: an old curved CRT. Drawn over the sky, the
## pictures and the line, but under the keys and buttons, so those stay crisp.
##
## `power` 1 is on, 0 is off: switching off squeezes the picture into a
## line, then a dot, the way old tubes did. `noise` is a burst of static.
##
## On phones it uses OVERLAY instead: the same scanlines, dark rim, static
## and switching off, drawn over the picture without reading the screen
## back. Reading the whole screen every frame is slow on phone GPUs and
## unreliable on some of their drivers. A computer that can't keep up is
## switched to it as well (see quality.gd).

const SHADER := """
shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear;
uniform float power = 1.0;
uniform float noise = 0.0;
uniform float curve = 0.035;
uniform float lines = 300.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec2 uv = SCREEN_UV;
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
		col.r = texture(screen_tex, q + vec2(split, 0.0)).r;
		col.g = texture(screen_tex, q).g;
		col.b = texture(screen_tex, q - vec2(split, 0.0)).b;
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
	COLOR = vec4(col, 1.0);
}
"""

## Drawn on top of the picture; never reads the screen.
const OVERLAY := """
shader_type canvas_item;
render_mode unshaded;

uniform float power = 1.0;
uniform float noise = 0.0;
uniform float lines = 300.0;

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
}
"""

var power := 1.0:
	set(v):
		power = v
		_mat.set_shader_parameter("power", v)
var noise := 0.0

var is_light := false  ## Using OVERLAY.
var _mat: ShaderMaterial


func _init() -> void:
	_mat = ShaderMaterial.new()
	material = _mat
	_use(OS.has_feature("mobile") or "--crt-overlay" in OS.get_cmdline_user_args())


func _use(light: bool) -> void:
	is_light = light
	var sh := Shader.new()
	sh.code = OVERLAY if light else SHADER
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
	size = get_viewport_rect().size
	noise = move_toward(noise, 0.0, delta * 1.2)
	_mat.set_shader_parameter("noise", noise)
	var lines := get_viewport_rect().size.y * 0.42
	_mat.set_shader_parameter("lines", lines)
