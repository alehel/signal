class_name CornerButton
extends Button
## Small button with a hand-drawn icon, a circling arrow: "listen again".

var _art: Control


static func make() -> CornerButton:
	var b := CornerButton.new()
	b.custom_minimum_size = Vector2(44, 44)
	b.size = Vector2(44, 44)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	# Clicking must not leave the button focused, or Space and Enter (which tap)
	# would press it again. Keyboard players have shortcuts instead.
	b.focus_mode = Control.FOCUS_ACCESSIBILITY
	var r := 22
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


func _draw_icon() -> void:
	var c := Token.DIM
	var o := (_art.size - Vector2(24, 24)) * 0.5
	var w := 1.8
	_art.draw_arc(o + Vector2(12, 12), 7.0, -PI * 0.25, PI * 1.6, 32, c, w, true)
	var tip := o + Vector2(12, 12) + Vector2(cos(-PI * 0.25), sin(-PI * 0.25)) * 7.0
	_art.draw_line(tip, tip + Vector2(0, -4.5), c, w, true)
	_art.draw_line(tip, tip + Vector2(-4.5, 0), c, w, true)
