class_name GlyphKeyboard
extends HBoxContainer
## The row of glyph keys the player answers with.

signal chosen(key: String)

var accepting := false
var _buttons := {}
var _tween: Tween


func _ready() -> void:
	alignment = BoxContainer.ALIGNMENT_CENTER
	add_theme_constant_override("separation", 10)
	set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	modulate.a = 0.0
	visible = false


func show_keys(keys: Array, labels := {}) -> void:
	for c in get_children():
		remove_child(c)
		c.queue_free()
	_buttons.clear()
	var sz := clampf((get_viewport_rect().size.x - 82.0) / 6.0, 48.0, 64.0)
	offset_left = 0.0
	offset_right = 0.0
	offset_top = -(sz + 32.0)
	offset_bottom = -32.0
	for k in keys:
		var b := Button.new()
		b.custom_minimum_size = Vector2(sz, sz)
		b.tooltip_text = labels.get(k, "")
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_style(b, false)
		var icon := GlyphIcon.new()
		icon.key = k
		b.add_child(icon)
		icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, int(sz * 0.16))
		b.pressed.connect(_press.bind(k))
		add_child(b)
		_buttons[k] = b
	visible = true
	accepting = true
	_fade(1.0)


func hide_keys() -> void:
	accepting = false
	_fade(0.0)


func set_busy(busy: bool) -> void:
	accepting = not busy
	_fade(0.45 if busy else 1.0)


func hint(k: String) -> void:
	if _buttons.has(k):
		_style(_buttons[k], true)


## Moves keyboard focus onto the first key, for players using the arrow keys.
## Returns false if no question is waiting or a key already has focus.
func focus_first() -> bool:
	if not (accepting and visible) or _buttons.is_empty():
		return false
	for b in _buttons.values():
		if b.has_focus():
			return false
	_buttons.values()[0].grab_focus()
	return true


## For the autoplay test mode.
func press(k: String) -> void:
	_press(k)


func _press(k: String) -> void:
	if not accepting:
		return
	accepting = false
	chosen.emit(k)


func _fade(a: float) -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "modulate:a", a, 0.4)
	if a == 0.0:
		_tween.tween_callback(func(): visible = false)


static func _box(bg: Color, border: Color, bw: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(18)
	sb.anti_aliasing = true
	return sb


static func _style(b: Button, hinted: bool) -> void:
	var border := Token.WARM if hinted else Color("1d3832")
	var bw := 2 if hinted else 1
	b.add_theme_stylebox_override("normal", _box(Color("0a1a17"), border, bw))
	b.add_theme_stylebox_override("hover", _box(Color("0e221e"), border, bw))
	b.add_theme_stylebox_override("pressed", _box(Color("12302a"), border, bw))
	# Keyboard focus is a pale ring just outside the key, so it can't be
	# mistaken for the warm border of a hint.
	var ring := _box(Color(0, 0, 0, 0), Color(Token.INK, 0.75), 2)
	ring.draw_center = false
	ring.set_expand_margin_all(4)
	ring.set_corner_radius_all(22)
	b.add_theme_stylebox_override("focus", ring)
