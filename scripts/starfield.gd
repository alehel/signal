class_name Starfield
extends Control
## The starfield, the glowing presence (the "core"), and the ripples and
## beams it sends out. Everything else steers it by setting the t* targets.

signal call_pulse  ## Emitted each time the core calls out in "calling" mode.

const SEA := Color("bff5e6")
const WARM := Color("ffb38a")
const STARS := 260

## Each star flies from z = 1 to 0.03, then starts over somewhere else.
## `trail` is how far it came this frame, when it's fast enough to streak.
const STAR_SHADER := """
shader_type canvas_item;
render_mode unshaded;
uniform highp float travel = 0.0;
uniform highp float trail = 0.0;
uniform highp float seed = 0.0;
uniform highp vec2 area = vec2(1280.0, 720.0);
uniform vec4 tint;

highp float hash(highp vec2 p) {
	highp vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

void vertex() {
	vec2 corner = VERTEX;
	highp float id = floor(UV.x) + seed;
	highp float way = hash(vec2(id, 7.0)) + travel / 0.97;
	highp float round_nr = mod(floor(way), 512.0);
	highp float z = 1.0 - 0.97 * fract(way);
	vec2 at = vec2(hash(vec2(id, round_nr + 20.0)), hash(vec2(id, round_nr + 600.0))) * 2.0 - 1.0;
	float m = max(area.x, area.y) * 0.55;
	vec2 pos = area * 0.5 + at / z * m;
	float a = (1.0 - z) * 0.9;
	if (trail > 0.0) {
		vec2 back = area * 0.5 + at / min(z + trail, 1.0) * m;
		vec2 along = pos - back;
		vec2 side = normalize(vec2(-along.y, along.x) + 1e-5) * (0.6 + a * 1.4);
		VERTEX = mix(back, pos, corner.x) + side * (corner.y - 0.5);
		COLOR = vec4(tint.rgb, a);
	} else {
		VERTEX = pos + (corner - 0.5) * (0.6 + a * 1.8);
		COLOR = vec4(tint.rgb, a * 0.8);
	}
}
"""

## Targets: position as a fraction of the screen, radius as a fraction of the
## short side, glow (brightness), warmth 0..1, and star speed.
var tx := 0.5
var ty := 0.45
var tr := 0.1
var tg := 0.55
var tw := 0.0
var target_speed := 0.02
var pulse := 0.0
## "hint" before the first tap, "invite" when it wants your touch,
## "calling" at the end, "" otherwise.
var mode := "hint"

var cx := 0.0
var cy := 0.0
var r := 0.0
var glow := 0.0
var warm := 0.0
var speed := 0.02

var _stars: ShaderMaterial
var _travel := 0.0  ## How far the stars have come towards you.
var _ripples: Array[Dictionary] = []
var _beams: Array[Dictionary] = []
var _t := 0.0
var _next_auto := 3.0
var _placed := false
var _glow_tex: GradientTexture2D
## Tables for the core's four wobbling rings.
var _circle := PackedVector2Array()
var _wave_sin: Array[PackedFloat32Array] = [[], [], [], []]
var _wave_cos: Array[PackedFloat32Array] = [[], [], [], []]


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_make_stars()
	for i in 4:
		for j in 73:
			var th := j / 72.0 * TAU
			_wave_sin[i].append(sin(th * (3 + i)))
			_wave_cos[i].append(cos(th * (3 + i)))
			if i == 0:
				_circle.append(Vector2(cos(th), sin(th)))
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.28, 1.0])
	grad.colors = PackedColorArray([Color(1, 1, 1, 0.5), Color(1, 1, 1, 0.16), Color(1, 1, 1, 0)])
	_glow_tex = GradientTexture2D.new()
	_glow_tex.gradient = grad
	_glow_tex.fill = GradientTexture2D.FILL_RADIAL
	_glow_tex.fill_from = Vector2(0.5, 0.5)
	_glow_tex.fill_to = Vector2(1.0, 0.5)
	_glow_tex.width = 256
	_glow_tex.height = 256


## All the stars are one mesh that the graphics card moves by itself.
func _make_stars() -> void:
	var points := PackedVector2Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	for i in STARS:
		for corner in 4:
			points.append(Vector2([0, 1, 1, 0][corner], [0, 0, 1, 1][corner]))
			uvs.append(Vector2(i + 0.5, 0.0))
		for k: int in [0, 1, 2, 0, 2, 3]:
			indices.append(i * 4 + k)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var sh := Shader.new()
	sh.code = STAR_SHADER
	_stars = ShaderMaterial.new()
	_stars.shader = sh
	_stars.set_shader_parameter("seed", randf() * 50.0)
	_stars.set_shader_parameter("tint", SEA)
	var field := MeshInstance2D.new()
	field.mesh = mesh
	field.material = _stars
	field.show_behind_parent = true
	add_child(field)
	# The shader puts the stars all over the screen, wherever the mesh is.
	RenderingServer.canvas_item_set_custom_rect(field.get_canvas_item(), true, Rect2(-1e5, -1e5, 2e5, 2e5))


func center() -> Vector2:
	return Vector2(cx, cy)


func set_mode(m: String, delay := 0.4) -> void:
	mode = m
	_next_auto = _t + delay


func ripple(at: Vector2, max_r: float, c := SEA, a := 0.6, life := 1.8, w := 1.5, r0 := 0.0) -> void:
	_ripples.append({"p": at, "max": max_r, "c": c, "a": a, "life": life, "w": w, "r0": r0, "t": 0.0})


func beam(from: Vector2, to: Vector2, c := SEA) -> void:
	_beams.append({"a": from, "b": to, "c": c, "t": 0.0})


func _process(delta: float) -> void:
	_t += delta
	position = Vector2.ZERO
	size = get_viewport_rect().size
	var w := size.x
	var h := size.y
	var mn := minf(w, h)
	if not _placed and w > 0.0:
		cx = w * tx
		cy = h * ty
		_placed = true

	speed += (target_speed - speed) * minf(1.0, delta * 1.4)
	_travel = fmod(_travel + speed * delta, 0.97 * 512.0)
	_stars.set_shader_parameter("travel", _travel)
	_stars.set_shader_parameter("trail", speed * delta if speed > 0.25 else 0.0)
	_stars.set_shader_parameter("area", size)

	if _t > _next_auto:
		match mode:
			"hint":
				ripple(center(), r * 5.0, SEA, 0.45, 2.4, 1.2, r)
				_next_auto = _t + 2.6
			"invite":
				ripple(Vector2(w, h) * 0.5, Vector2(w, h).length() * 0.6, WARM, 0.35, 3.0, 2.0, 20.0)
				_next_auto = _t + 2.4
			"calling":
				ripple(center(), Vector2(w, h).length(), SEA.lerp(WARM, warm), 0.3, 5.0, 1.4, r)
				call_pulse.emit()
				_next_auto = _t + 4.2
			_:
				_next_auto = _t + 1.0

	var k := minf(1.0, delta * 2.2)
	cx += (tx * w - cx) * k
	cy += (ty * h - cy) * k
	r += (tr * mn - r) * k
	glow += (tg - glow) * minf(1.0, delta * 3.0)
	warm += (tw - warm) * minf(1.0, delta * 0.8)
	pulse *= exp(-delta * 2.6)

	for i in range(_ripples.size() - 1, -1, -1):
		_ripples[i].t += delta
		if _ripples[i].t >= _ripples[i].life:
			_ripples.remove_at(i)
	for i in range(_beams.size() - 1, -1, -1):
		_beams[i].t += delta
		if _beams[i].t > 2.0:
			_beams.remove_at(i)
	queue_redraw()


func _draw() -> void:
	var col := SEA.lerp(WARM, warm)
	var gl := clampf(glow, 0.0, 1.2)
	var big_r := r * (1.0 + 0.05 * sin(_t * 1.9) + pulse * 0.3)
	var c := center()
	var gs := big_r * 3.4
	draw_texture_rect(_glow_tex, Rect2(c - Vector2(gs, gs), Vector2(gs, gs) * 2.0), false, Color(col, minf(gl, 1.0)))
	for i in 4:
		var pts := PackedVector2Array()
		var dir := -1.0 if i % 2 == 1 else 1.0
		pts.resize(73)
		# sin(a + b), with the part that never changes taken from the tables.
		var turn := _t * (0.8 + i * 0.35) * dir
		var amp := big_r * 0.055 * (1.0 + pulse * 4.0)
		var sa := cos(turn) * amp
		var ca := sin(turn) * amp
		var base := big_r * (0.42 + i * 0.19)
		var ws := _wave_sin[i]
		var wc := _wave_cos[i]
		for j in 73:
			pts[j] = c + _circle[j] * (base + ws[j] * sa + wc[j] * ca)
		draw_polyline(pts, Color(col, clampf((0.75 - i * 0.14) * gl, 0.0, 1.0)), 1.4, true)
	draw_circle(c, big_r * 0.2, Color(col, clampf(0.95 * gl, 0.0, 1.0)), true, -1.0, true)

	for rp in _ripples:
		var p: float = rp.t / rp.life
		var e := 1.0 - pow(1.0 - p, 3.0)
		var rad: float = rp.r0 + (rp.max - rp.r0) * e
		draw_arc(rp.p, rad, 0.0, TAU, 96, Color(rp.c, (1.0 - p) * rp.a), rp.w, true)
	for b in _beams:
		var t: float = b.t
		var a := t / 0.4 if t < 0.4 else 1.0 - (t - 0.4) / 1.6
		var from: Vector2 = b.a
		var to: Vector2 = b.b
		var bc: Color = b.c
		draw_polyline_colors(
			PackedVector2Array([from, (from + to) * 0.5, to]),
			PackedColorArray([Color(bc, 0.0), Color(bc, 0.7 * a), Color(bc, 0.0)]),
			2.0, true)
