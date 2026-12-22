class_name CornerButton
extends Button
## Small square button with a hand-drawn icon: "lexicon", "sound", "fullscreen", "again", "restart", "skip", "settings".

var kind := "sound"
## Sound: muted.
var crossed := false:
	set(v):
		crossed = v
		if _art:
			_art.queue_redraw()
## Fullscreen: the corners point inward (leave fullscreen).
var inward := false:
	set(v):
		inward = v
		if _art:
			_art.queue_redraw()
var badge: Label
var _art: Control


static func make(k: String, is_round := false) -> CornerButton:
	var b := CornerButton.new()
	b.kind = k
	b.custom_minimum_size = Vector2(44, 44)
	b.size = Vector2(44, 44)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	# Clicking must not leave the button focused, or Space and Enter (which tap)
	# would press it again. Keyboard players have shortcuts instead.
	b.focus_mode = Control.FOCUS_ACCESSIBILITY
	var r := 22 if is_round else 14
	for state in ["normal", "hover", "pressed"]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.04, 0.1, 0.09, 0.75 if state == "normal" else 0.95)
		sb.border_color = Color("1d3832")
		sb.set_border_width_all(1)
		sb.set_corner_radius_all(r)
		sb.anti_aliasing = true
		b.add_theme_stylebox_override(state, sb)
	var f := StyleBoxFlat.new()
	f.draw_center = false
	f.border_color = Token.WARM
	f.set_border_width_all(2)
	f.set_corner_radius_all(r)
	b.add_theme_stylebox_override("focus", f)
	return b


func _ready() -> void:
	_art = Control.new()
	_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_art)
	_art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_art.draw.connect(_draw_icon)
	if kind == "lexicon":
		badge = Label.new()
		badge.add_theme_font_size_override("font_size", 12)
		badge.add_theme_color_override("font_color", Color("2a1408"))
		var sb := StyleBoxFlat.new()
		sb.bg_color = Token.WARM
		sb.set_corner_radius_all(10)
		sb.content_margin_left = 6
		sb.content_margin_right = 6
		badge.add_theme_stylebox_override("normal", sb)
		badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		badge.position = Vector2(30, -8)
		badge.custom_minimum_size = Vector2(20, 20)
		add_child(badge)


func pop() -> void:
	pivot_offset = size * 0.5
	var t := create_tween()
	t.tween_property(self, "scale", Vector2(1.18, 1.18), 0.18)
	t.tween_property(self, "scale", Vector2.ONE, 0.3)


func _draw_icon() -> void:
	var c := Token.DIM if kind == "again" else Token.INK
	var o := (_art.size - Vector2(24, 24)) * 0.5
	var w := 1.8
	match kind:
		"lexicon":
			_art.draw_line(o + Vector2(6, 4), o + Vector2(6, 20), c, w, true)
			_art.draw_circle(o + Vector2(6, 4), 1.6, c, true, -1.0, true)
			for y in [7.0, 12.0, 17.0]:
				_art.draw_line(o + Vector2(10, y), o + Vector2(19 if y < 17.0 else 15, y), c, w, true)
		"sound":
			_art.draw_polyline(PackedVector2Array([o + Vector2(4, 9), o + Vector2(8, 9), o + Vector2(13, 5),
				o + Vector2(13, 19), o + Vector2(8, 15), o + Vector2(4, 15), o + Vector2(4, 9)]), c, w, true)
			if crossed:
				_art.draw_line(o + Vector2(16, 9), o + Vector2(21, 15), c, w, true)
				_art.draw_line(o + Vector2(21, 9), o + Vector2(16, 15), c, w, true)
			else:
				_art.draw_arc(o + Vector2(13, 12), 4.5, -PI * 0.3, PI * 0.3, 12, c, w, true)
				_art.draw_arc(o + Vector2(13, 12), 8.0, -PI * 0.33, PI * 0.33, 16, c, w, true)
		"fullscreen":
			var arm := 5.5
			for corner in [Vector2(4, 4), Vector2(20, 4), Vector2(20, 20), Vector2(4, 20)]:
				var d := Vector2(signf(12.0 - corner.x), signf(12.0 - corner.y))  # towards the middle
				var v: Vector2 = o + corner + (d * arm if inward else Vector2.ZERO)
				var s := -1.0 if inward else 1.0
				_art.draw_polyline(PackedVector2Array([v + Vector2(d.x * arm * s, 0), v,
					v + Vector2(0, d.y * arm * s)]), c, w, true)
		"restart":
			# Back to the start: a bar and an arrow pointing at it.
			_art.draw_line(o + Vector2(6, 6), o + Vector2(6, 18), c, w, true)
			_art.draw_polyline(PackedVector2Array([o + Vector2(18, 6), o + Vector2(10, 12),
				o + Vector2(18, 18), o + Vector2(18, 6)]), c, w, true)
		"settings":
			# A gear.
			var mid := o + Vector2(12, 12)
			_art.draw_arc(mid, 6.2, 0.0, TAU, 32, c, w, true)
			_art.draw_arc(mid, 2.2, 0.0, TAU, 16, c, w, true)
			for i in 8:
				var out := Vector2.from_angle(i * TAU / 8.0)
				_art.draw_line(mid + out * 6.2, mid + out * 9.2, c, 2.6, true)
		"skip":
			for x in [5.0, 11.0]:
				_art.draw_polyline(PackedVector2Array([o + Vector2(x, 6), o + Vector2(x + 6, 12), o + Vector2(x, 18)]), c, w, true)
			_art.draw_line(o + Vector2(20, 6), o + Vector2(20, 18), c, w, true)
		"again":
			_art.draw_arc(o + Vector2(12, 12), 7.0, -PI * 0.25, PI * 1.6, 32, c, w, true)
			var tip := o + Vector2(12, 12) + Vector2(cos(-PI * 0.25), sin(-PI * 0.25)) * 7.0
			_art.draw_line(tip, tip + Vector2(0, -4.5), c, w, true)
			_art.draw_line(tip, tip + Vector2(-4.5, 0), c, w, true)
