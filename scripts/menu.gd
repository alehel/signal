class_name Menu
extends Control
## The first screen: the title and what you can do, on black, as if you were already
## standing in the dark room. Starting turns on its light (see intro.gd). Somebody with
## a save can continue it, or start again from the beginning.

signal chosen(what: String)  ## "new" or "continue".
signal settings_asked

const UNPICKED := 0.5  ## How bright the lines are that aren't selected.
const ARM_SEC := 3.0  ## How long "New game" waits to be pressed again.

## Whether there is a save; set before adding to the tree.
var has_save := false

var _words: Control  ## Everything but the black.
var _title: Label
var _rows: VBoxContainer
var _new: Button
var _armed := 0.0
var _done := false


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var dark := ColorRect.new()
	dark.color = Color.BLACK
	dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dark)
	dark.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_words = Control.new()
	_words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_words.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_words)

	_title = Label.new()
	_title.text = "Signal"
	_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var spaced := FontVariation.new()
	spaced.base_font = get_theme_default_font()
	spaced.spacing_glyph = 14
	_title.add_theme_font_override("font", spaced)
	_title.add_theme_font_size_override("font_size", 72)
	_title.add_theme_color_override("font_color", Token.INK)
	_words.add_child(_title)

	_rows = VBoxContainer.new()
	_rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rows.add_theme_constant_override("separation", 2)
	_words.add_child(_rows)
	if has_save:
		_add("Continue", _choose.bind("continue"))
		_new = _add("New game", _ask_new)
	else:
		_add("Start", _choose.bind("new"))
	_add("Settings", settings_asked.emit)
	if OS.has_feature("pc"):
		_add("Quit", func(): get_tree().quit())
	(_rows.get_child(0) as Button).grab_focus()

	_words.modulate.a = 0.0
	create_tween().tween_property(_words, "modulate:a", 1.0, 0.8).set_delay(0.2)


## Presses the first button, for --autoplay.
func press_first() -> void:
	(_rows.get_child(0) as Button).pressed.emit()


func _add(label: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = label
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	b.custom_minimum_size.y = 46  # room for a finger
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_size_override("font_size", 26)
	# Just the words. The selected line is the bright one, whether the mouse or the
	# keyboard chose it. Only a mouse that moves can: one that happens to lie where
	# a line appears must not change what Enter does.
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color", "font_disabled_color"]:
		b.add_theme_color_override(state, Token.INK)
	for state in ["normal", "hover", "pressed", "focus", "disabled"]:
		b.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	b.modulate.a = UNPICKED
	b.focus_entered.connect(func(): b.modulate.a = 1.0)
	b.focus_exited.connect(func(): b.modulate.a = UNPICKED)
	b.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseMotion and not b.disabled:
			b.grab_focus())
	b.pressed.connect(action)
	_rows.add_child(b)
	return b


func _choose(what: String) -> void:
	if _done:
		return
	_done = true
	for b: Button in _rows.get_children():
		b.disabled = true
	chosen.emit(what)


## A new game wipes the save, so the first press only asks.
func _ask_new() -> void:
	if _armed > 0.0:
		_choose("new")
		return
	_armed = ARM_SEC
	_new.text = "Erase progress? Press again"


func _process(delta: float) -> void:
	if _armed > 0.0 and not _done:
		_armed -= delta
		if _armed <= 0.0:
			_new.text = "New game"
	_layout()


## Leaves only the black.
func hide_words(sec: float) -> void:
	var fade := create_tween()
	fade.tween_property(_words, "modulate:a", 0.0, sec)
	await fade.finished


static func left_edge(view: Vector2) -> float:
	return maxf(36.0, view.x * 0.09)


## Everything starts from one line down the left side.
func _layout() -> void:
	var view := get_viewport_rect().size
	position = Vector2.ZERO
	size = view
	var left := left_edge(view)
	_title.size = Vector2(view.x - left, 100.0)
	_title.position = Vector2(left - 4.0, view.y * 0.36 - 50.0)  # big letters have a wider margin of their own
	_rows.size = _rows.get_combined_minimum_size()
	_rows.position = Vector2(left, view.y * 0.36 + 74.0)
