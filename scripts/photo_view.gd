class_name PhotoView
extends Control
## A photo from the wall, looked at up close: it fills the screen, with a few words about it.
##
## It is as high as the screen, against the right edge, and fades into black under the words on the
## left, so that they don't cover what there is to see. In a window that is too narrow for that, the
## words lie over the bottom. What they say is in ALL in photos.gd.

const FADE_SEC := 0.16      ## Between the room and black, and then between black and the photo.
const EDGE := 48.0          ## From the words to the edge of the screen.
const COLUMN := 440.0       ## The least room for the words on the left, with their edges.
const WIDEST := 640.0       ## The longest a line gets.
const DARK := Color(0, 0, 0, 0.72)  ## What lies between a photo and words over it.
const CLEAR := Color(0, 0, 0, 0)

var which := ""             ## Its name in Photos.ALL.

var _photo: Texture2D
var _shown: Rect2           ## Where the photo is.
var _is_beside := false     ## Whether the words are on the left, and not at the bottom.
var _words: VBoxContainer
var _cover: ColorRect       ## Black over all of it. The room must not show through the photo.


func _init(name_: String) -> void:
	which = name_
	var about: Dictionary = Photos.ALL[which]
	_photo = load("res://photos/large/%s.jpg" % which)  # big, so it is only in memory while you look
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_words = VBoxContainer.new()
	_words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_words.add_theme_constant_override("separation", 8)
	add_child(_words)
	_write(about.title, 32, Token.INK)
	_write(about.by, 17, Token.WARM)
	_write(about.about, 19, Token.INK)
	var gap := Control.new()
	gap.custom_minimum_size.y = 6.0
	_words.add_child(gap)
	_write(tr("Photo: %s") % about.credit, 13, Color(Token.INK, 0.6))
	_write("Click to go back", 14, Color(Token.INK, 0.6))


func _write(text: String, px: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", px)
	l.add_theme_color_override("font_color", color)
	_words.add_child(l)
	return l


func _ready() -> void:
	_cover = ColorRect.new()
	_cover.color = Color.BLACK
	_cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_cover)
	_words.visible = false
	modulate.a = 0.0
	var fade := create_tween()
	fade.tween_property(self, "modulate:a", 1.0, FADE_SEC)
	fade.tween_callback(_words.show)
	fade.tween_property(_cover, "modulate:a", 0.0, FADE_SEC)
	_layout()


func _process(_delta: float) -> void:
	_layout()


## Goes away.
func close() -> void:
	var fade := create_tween()
	fade.tween_property(_cover, "modulate:a", 1.0, FADE_SEC)
	fade.tween_callback(_words.hide)
	fade.tween_property(self, "modulate:a", 0.0, FADE_SEC)
	fade.tween_callback(queue_free)


func _layout() -> void:
	var view := get_viewport_rect().size
	position = Vector2.ZERO
	size = view
	_cover.size = view
	var px := _photo.get_size()
	_is_beside = view.x > view.y * 1.25
	if _is_beside:
		var whole := px * (view.y / px.y)
		_shown = Rect2(Vector2(view.x - whole.x, 0.0), whole)
	else:
		var cover := px * maxf(view.x / px.x, view.y / px.y)
		_shown = Rect2((view - cover) * 0.5, cover)
	_words.size.x = minf(WIDEST, (maxf(COLUMN, _shown.position.x) if _is_beside else view.x) - 2.0 * EDGE)
	_words.size.y = _words.get_combined_minimum_size().y
	_words.position = Vector2(EDGE, (view.y - _words.size.y) * 0.5 if _is_beside else view.y - _words.size.y - EDGE * 0.7)
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color.BLACK)
	if not _words.visible:
		return  # it is all black still, or again
	draw_texture_rect(_photo, _shown, false)
	if _is_beside:
		if _shown.position.x > 0.0:
			_shade(Rect2(_shown.position, Vector2(_shown.size.x * 0.12, _shown.size.y)), Color.BLACK, CLEAR, true)
		if _shown.position.x < COLUMN:
			var end := COLUMN - EDGE
			draw_rect(Rect2(0, 0, end, size.y), DARK)
			_shade(Rect2(end, 0, 150.0, size.y), DARK, CLEAR, true)
	else:
		var top := _words.position.y - 90.0
		_shade(Rect2(0, top, size.x, 120.0), CLEAR, DARK, false)
		draw_rect(Rect2(0, top + 120.0, size.x, size.y - top - 120.0), DARK)


func _shade(r: Rect2, from: Color, to: Color, is_sideways: bool) -> void:
	draw_polygon([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)],
		[from, to, to, from] if is_sideways else [from, from, to, to])
