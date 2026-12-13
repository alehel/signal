class_name Starfield
extends Control
## The starfield, the glowing presence (the "core"), and the ripples and
## beams it sends out. Everything else steers it by setting the t* targets.

signal call_pulse  ## Emitted each time the core calls out in "calling" mode.

const SEA := Color("bff5e6")
const WARM := Color("ffb38a")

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

var _stars: Array[Dictionary] = []
var _ripples: Array[Dictionary] = []
var _beams: Array[Dictionary] = []
var _t := 0.0
var _next_auto := 3.0
var _placed := false
var _glow_tex: GradientTexture2D


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i in 260:
		_stars.append(_new_star(randf()))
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


func _new_star(z: float) -> Dictionary:
	return {"x": randf_range(-1, 1), "y": randf_range(-1, 1), "z": z, "pz": z}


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
	for st in _stars:
		st.pz = st.z
		st.z -= speed * delta
		if st.z <= 0.03:
			st.merge(_new_star(1.0), true)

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
	var w := size.x
	var h := size.y
	var m := maxf(w, h) * 0.55
	var streak := speed > 0.25

	for st in _stars:
		var z: float = st.z
		var sx: float = w * 0.5 + st.x / z * m
		var sy: float = h * 0.5 + st.y / z * m
		if sx < -20 or sx > w + 20 or sy < -20 or sy > h + 20:
			continue
		var a := (1.0 - z) * 0.9
		if streak:
			var pz: float = maxf(st.pz, z)
			var px: float = w * 0.5 + st.x / pz * m
			var py: float = h * 0.5 + st.y / pz * m
			draw_line(Vector2(px, py), Vector2(sx, sy), Color(SEA, a), 0.6 + a * 1.4)
		else:
			var d := 0.6 + a * 1.8
			draw_rect(Rect2(sx - d * 0.5, sy - d * 0.5, d, d), Color(SEA, a * 0.8))

	var col := SEA.lerp(WARM, warm)
	var gl := clampf(glow, 0.0, 1.2)
	var big_r := r * (1.0 + 0.05 * sin(_t * 1.9) + pulse * 0.3)
	var c := center()
	var gs := big_r * 3.4
	draw_texture_rect(_glow_tex, Rect2(c - Vector2(gs, gs), Vector2(gs, gs) * 2.0), false, Color(col, minf(gl, 1.0)))
	for i in 4:
		var pts := PackedVector2Array()
		var dir := -1.0 if i % 2 == 1 else 1.0
		for j in 73:
			var th := j / 72.0 * TAU
			var rr := big_r * (0.42 + i * 0.19) + sin(th * (3 + i) + _t * (0.8 + i * 0.35) * dir) * big_r * 0.055 * (1.0 + pulse * 4.0)
			pts.append(c + Vector2(cos(th), sin(th)) * rr)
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
