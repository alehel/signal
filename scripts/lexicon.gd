class_name Lexicon
extends PanelContainer
## The "decoded so far" sheet that slides up from the bottom: full width on a
## phone, a centred sheet on a wide screen.

const WIDE_MAX := 760.0

var is_open := false
var _grid: GridContainer
var _count: Label
var _sb: StyleBoxFlat
var _y := 0.0


func _ready() -> void:
	var sb := StyleBoxFlat.new()
	_sb = sb
	sb.bg_color = Color("081512")
	sb.border_color = Color("1d3832")
	sb.border_width_top = 1
	sb.corner_radius_top_left = 22
	sb.corner_radius_top_right = 22
	sb.content_margin_left = 20
	sb.content_margin_right = 20
	sb.content_margin_top = 22
	sb.content_margin_bottom = 28
	add_theme_stylebox_override("panel", sb)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 16)
	add_child(v)
	var head := HBoxContainer.new()
	v.add_child(head)
	var titles := VBoxContainer.new()
	titles.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(titles)
	var title := Label.new()
	title.text = "Decoded so far"
	title.add_theme_font_size_override("font_size", 26)
	title.add_theme_color_override("font_color", Token.INK)
	titles.add_child(title)
	_count = Label.new()
	_count.add_theme_font_size_override("font_size", 14)
	_count.add_theme_color_override("font_color", Token.DIM)
	titles.add_child(_count)
	var close := Button.new()
	close.text = "Close"
	close.custom_minimum_size = Vector2(88, 44)
	close.focus_mode = Control.FOCUS_ACCESSIBILITY  # Esc, L or Space close it from the keyboard
	close.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	close.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	for state in ["normal", "hover", "pressed"]:
		var b := StyleBoxFlat.new()
		b.bg_color = Color("0a1a17") if state == "normal" else Color("12302a")
		b.border_color = Color("1d3832")
		b.set_border_width_all(1)
		b.set_corner_radius_all(14)
		close.add_theme_stylebox_override(state, b)
	close.pressed.connect(close_sheet)
	head.add_child(close)

	_grid = GridContainer.new()
	_grid.add_theme_constant_override("h_separation", 10)
	_grid.add_theme_constant_override("v_separation", 10)
	v.add_child(_grid)
	refresh({})
	_y = get_viewport_rect().size.y + 10.0
	position.y = _y


func refresh(learned: Dictionary) -> void:
	for c in _grid.get_children():
		_grid.remove_child(c)
		c.queue_free()
	for k in Glyphs.ORDER:
		var known := learned.has(k)
		var cell := PanelContainer.new()
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color("0a1a17")
		sb.set_corner_radius_all(14)
		sb.content_margin_left = 8
		sb.content_margin_right = 12
		sb.content_margin_top = 8
		sb.content_margin_bottom = 8
		cell.add_theme_stylebox_override("panel", sb)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		cell.add_child(row)
		var icon := GlyphIcon.new()
		icon.key = k
		icon.custom_minimum_size = Vector2(40, 40)
		row.add_child(icon)
		var label := Label.new()
		label.text = Glyphs.MEANING[k] if known else "· · ·"
		label.add_theme_color_override("font_color", Token.INK)
		label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(label)
		if not known:
			cell.modulate.a = 0.35
		_grid.add_child(cell)
	_count.text = "%d of %d glyphs" % [learned.size(), Glyphs.ORDER.size()]


func open_sheet() -> void:
	is_open = true


func close_sheet() -> void:
	is_open = false


func _process(delta: float) -> void:
	var vp := get_viewport_rect().size
	# Laying out the sheet costs something, so it rests while it is put away.
	if not is_open and _y > vp.y:
		_y = vp.y + 10.0
		visible = false
		return
	visible = true
	var w := minf(vp.x, WIDE_MAX) if vp.x > vp.y else vp.x
	var bw := 1 if w < vp.x else 0  # side edges only show when it doesn't span the screen
	if _sb.border_width_left != bw:
		_sb.border_width_left = bw
		_sb.border_width_right = bw
	_grid.columns = 3 if w >= 720.0 else 2
	size = Vector2(w, 0.0)
	size = Vector2(w, get_combined_minimum_size().y)
	var target := vp.y - size.y if is_open else vp.y + 10.0
	_y += (target - _y) * minf(1.0, delta * 9.0)
	position = Vector2((vp.x - w) * 0.5, _y)
