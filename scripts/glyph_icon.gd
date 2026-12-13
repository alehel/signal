class_name GlyphIcon
extends Control
## A fully written glyph that fits its rect. Used on keys and in the lexicon.

var key := "":
	set(v):
		key = v
		queue_redraw()
var color := Token.INK:
	set(v):
		color = v
		queue_redraw()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


func _draw() -> void:
	var s := minf(size.x, size.y)
	Glyphs.draw(self, key, (size - Vector2(s, s)) * 0.5, s, 1.0, color)
