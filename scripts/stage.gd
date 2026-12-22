class_name Stage
extends Control
## The line of glyphs in the middle of the screen. Lays its tokens out
## centred, sized to fit, and fades or shakes the line as a whole.

var tokens: Array[Token] = []
var _alpha := 1.0
var _alpha_target := 1.0
var _shake := 9.0


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Replaces the line with new, still-hidden tokens.
func build(ts: Array) -> void:
	clear_now()
	for t in ts:
		_spawn(t)
	_layout()


## Adds a token to the end of the line and shows it.
func append(t: Dictionary) -> Token:
	var e := _spawn(t)
	_layout()
	e.appear()
	return e


## A token outside the line, centred on `pos` (screen coordinates).
func float_at(t: Dictionary, pos: Vector2, size_px: float) -> Token:
	var e := Token.new().setup(t)
	e.s = size_px
	e.position = pos - Vector2(size_px, size_px) * 0.5
	add_child(e)
	e.appear()
	return e


## Fades out the last token, then takes it off the line.
func drop_last() -> void:
	var e: Token = tokens.pop_back()
	e.fade_out()
	_layout()
	get_tree().create_timer(0.7, false).timeout.connect(e.queue_free)


func fade_out() -> void:
	_alpha_target = 0.0


func clear_now() -> void:
	for e in tokens:
		remove_child(e)
		e.queue_free()
	tokens.clear()
	_alpha = 1.0
	_alpha_target = 1.0


func shake() -> void:
	_shake = 0.0


func is_empty() -> bool:
	return tokens.is_empty()


func _spawn(t: Dictionary) -> Token:
	var e := Token.new().setup(t)
	add_child(e)
	tokens.append(e)
	return e


func _layout() -> void:
	if tokens.is_empty():
		return
	var w := size.x
	var h := size.y
	var n := tokens.size()
	var gaps := 0
	for e in tokens:
		if e.gap:
			gaps += 1
	var s := clampf((w - 32.0 - (n - 1) * 6.0) / (n + gaps * 0.35), 30.0, minf(96.0, minf(w, h) * 0.17))
	var total := -6.0
	var tallest := 0.0
	for e in tokens:
		e.s = s
		total += e.layout_width() + 6.0
		tallest = maxf(tallest, e.layout_height())
	var x := (w - total) * 0.5
	# A wide screen is short, and the core takes a bigger share of its height,
	# so the line sits a little lower there.
	var top := h * (0.6 if w > h else 0.56) - tallest * 0.5
	for e in tokens:
		e.position = Vector2(x, top)
		e.size = Vector2(e.layout_width(), e.layout_height())
		x += e.layout_width() + 6.0


func _process(delta: float) -> void:
	_alpha = move_toward(_alpha, _alpha_target, delta / 0.5)
	_shake += delta
	modulate.a = _alpha
	size = get_viewport_rect().size
	var ox := 0.0
	if _shake < 0.45:
		ox = sin(_shake * 50.0) * 7.0 * (1.0 - _shake / 0.45)
	position = Vector2(ox, 0.0)
	_layout()
