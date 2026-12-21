class_name Token
extends Control
## One word on the line: a glyph, a cluster of counting dots, or both.
## Built from a small dictionary, e.g. {"g": "n3", "d": 3} or {"slot": true}.
##
## Keys: g (glyph), d (dot count), slot (the blank to fill), gap (extra space
## before it), big (dots only, glyph-sized), pre (glyph hidden until reveal()),
## warm (drawn in the warm colour), threat (drawn in red), count/empty (used by Transmission.show_line).

const INK := Color("d9f6ec")
const WARM := Color("ffb38a")
const DIM := Color("4f7068")
const THREAT := Color("ff5f57")
const PATTERN := {1: [4], 2: [0, 8], 3: [0, 4, 8], 4: [0, 2, 6, 8], 5: [0, 2, 4, 6, 8]}

var key := ""
var is_slot := false
var gap := false
var big := false
var dot_count := -1
var s := 64.0

var _progress := 0.0
var _progress_target := 0.0
var _alpha := 0.0
var _alpha_target := 0.0
var _color := INK
var _color_target := INK
var _pre := false
var _dot_on: Array[bool] = []
var _dot_a: Array[float] = []
var _dot_hot: Array[float] = []
var _dots_fade := 1.0
var _dots_gone := false
var _zero := false
var _ping := 9.0
var _shake := 9.0
var _reach := false
var _time := 0.0


func setup(t: Dictionary) -> Token:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	is_slot = t.get("slot", false)
	key = "q" if is_slot else String(t.get("g", ""))
	gap = t.get("gap", false)
	big = t.get("big", false)
	_pre = t.get("pre", false)
	var d = t.get("d", null)
	if d != null:
		dot_count = int(d)
	_zero = dot_count == 0
	for i in _pattern().size():
		_dot_on.append(false)
		_dot_a.append(0.0)
		_dot_hot.append(0.0)
	if is_slot:
		_color = DIM
	elif t.get("warm", false):
		_color = WARM
	elif t.get("threat", false):
		_color = THREAT
	_color_target = _color
	return self


func _pattern() -> Array:
	return PATTERN.get(dot_count, [])


# --- what the line can ask a token to do ---

func appear() -> void:
	_alpha_target = 1.0
	if not _pre:
		_progress_target = 1.0


func fade_out() -> void:
	_alpha_target = 0.0


func reveal() -> void:
	_pre = false
	_progress = 0.0
	_progress_target = 1.0


func set_glyph(k: String) -> void:
	key = k
	is_slot = false
	_reach = false
	_progress = 0.0
	_progress_target = 1.0
	if _color_target == DIM:
		_color = INK
		_color_target = INK


func reset_slot() -> void:
	key = "q"
	is_slot = true
	_progress = 0.0
	_progress_target = 1.0
	_color = DIM
	_color_target = DIM


func tint(c: Color) -> void:
	_color_target = c


func set_reach(on: bool) -> void:
	_reach = on


func ping() -> void:
	_ping = 0.0


func shake() -> void:
	_shake = 0.0


func dots_total() -> int:
	return _dot_on.size()


func set_dot(i: int, on: bool) -> void:
	if i >= 0 and i < _dot_on.size():
		_dot_on[i] = on


func all_dots_on() -> void:
	for i in _dot_on.size():
		_dot_on[i] = true


func lit_dots() -> Array[int]:
	var out: Array[int] = []
	for i in _dot_on.size():
		if _dot_on[i]:
			out.append(i)
	return out


func heat(i: int) -> void:
	if i >= 0 and i < _dot_hot.size():
		_dot_hot[i] = 1.0


func fade_dots() -> void:
	_dots_gone = true


func make_zero() -> void:
	_zero = true


func glyph_center() -> Vector2:
	return global_position + Vector2(_gx() + s * 0.5, s * 0.5)


func layout_width() -> float:
	return s * (1.35 if gap else 1.0)


func layout_height() -> float:
	if big or dot_count < 0:
		return s
	return s + s * 0.62 + 10.0


# --- animation + drawing ---

func _gx() -> float:
	return s * 0.35 if gap else 0.0


static func _ease(x: float) -> float:
	return 1.0 - pow(1.0 - clampf(x, 0.0, 1.0), 3.0)


func _process(delta: float) -> void:
	_time += delta
	_progress = move_toward(_progress, _progress_target, delta / 0.9)
	_alpha = move_toward(_alpha, _alpha_target, delta / 0.6)
	_color = _color.lerp(_color_target, minf(1.0, delta * 4.0))
	for i in _dot_a.size():
		_dot_a[i] = move_toward(_dot_a[i], 1.0 if _dot_on[i] else 0.0, delta / 0.3)
		_dot_hot[i] = maxf(0.0, _dot_hot[i] - delta / 0.38)
	_dots_fade = move_toward(_dots_fade, 0.0 if _dots_gone else 1.0, delta / 1.2)
	_ping += delta
	_shake += delta
	queue_redraw()


func _draw() -> void:
	if _alpha <= 0.001:
		return
	var ox := 0.0
	if _shake < 0.45:
		ox = sin(_shake * 55.0) * 7.0 * (1.0 - _shake / 0.45)
	var base := Vector2(_gx() + ox, (1.0 - _ease(_alpha)) * 10.0)
	var a := _alpha

	if key != "" and not big:
		var sc := 1.0
		var ga := a
		if _ping < 0.6:
			sc += 0.18 * sin(PI * _ping / 0.6)
		if is_slot:
			ga *= 0.675 + 0.325 * cos(_time * TAU / 1.8)
		if _reach:
			var r := 0.5 - 0.5 * cos(_time * TAU / 2.4)
			sc += 0.35 * r
			ga *= 1.0 - 0.4 * r
		var half := Vector2(s, s) * 0.5
		draw_set_transform(base + half, 0.0, Vector2(sc, sc))
		Glyphs.draw(self, key, -half, s, _ease(_progress), Color(_color, ga))
		draw_set_transform(Vector2.ZERO)

	if dot_count >= 0:
		var box := s if big else s * 0.62
		var org := base + (Vector2.ZERO if big else Vector2((s - box) * 0.5, s + 10.0))
		var fa := a * _dots_fade
		if _zero:
			var c := org + Vector2(box, box) * 0.5
			for k in 18:
				var a0 := k * TAU / 18.0
				draw_arc(c, box * 0.5, a0, a0 + TAU / 36.0, 6, Color(DIM, fa), 1.5, true)
		var cell := box / 3.0
		var pat := _pattern()
		for i in pat.size():
			var da: float = _dot_a[i]
			if da <= 0.001:
				continue
			var idx: int = pat[i]
			var p := org + Vector2((idx % 3 + 0.5) * cell, (floorf(idx / 3.0) + 0.5) * cell)
			var h: float = _dot_hot[i]
			var r := cell * 0.31 * (0.3 + 0.7 * da) * (1.0 + 0.25 * h)
			var col := INK.lerp(WARM, h)
			draw_circle(p, r * 2.0, Color(col, 0.16 * da * fa), true, -1.0, true)
			draw_circle(p, r, Color(col, da * fa), true, -1.0, true)
