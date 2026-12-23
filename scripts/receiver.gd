class_name Receiver
extends Control
## The telescope's readout along the bottom of the monitor: what the receiver
## is doing on the left, where it is pointing on the right. It never explains
## anything; it is just the instrument you are sitting at.

const FREQ := "1420.4058 MHZ"
const BEARING := "RA 19H 22M 41S   DEC +27° 03′"

## "scanning", "locked", "image", "lost", or "no power", when the dish has none.
var status := "scanning"
## How much of an incoming picture has arrived, 0..1.
var image_progress := 0.0
## The glyph keys share the bottom edge; the readout steps aside for them.
var keys: Control
var _t := 0.0
var _snr := 0.0
var _left := ""
var _right := ""
var _lamp := Token.INK
var _shown := []  ## What was last drawn.


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void:
	_t += delta
	var target := 0.6
	match status:
		"locked":
			target = 14.0
		"image":
			target = 22.0
		"lost", "no power":
			target = 0.0
	_snr += (target + sin(_t * 1.7) * 0.4 - _snr) * minf(1.0, delta * 1.5)
	position = Vector2.ZERO
	size = get_parent_area_size()
	modulate.a = 1.0 - keys.modulate.a if keys and keys.visible else 1.0
	_read()
	var now := [_left, _right, _lamp, size, _is_word_lit()]
	if now != _shown:
		_shown = now
		queue_redraw()


func _read() -> void:
	var lamp := Token.INK
	var text := ""
	match status:
		"scanning":
			text = "SCANNING"
			lamp = Token.DIM
			if fmod(_t, 1.2) < 0.6:
				lamp = Color(Token.DIM, 0.25)
		"locked":
			text = "LOCKED   " + FREQ
		"image":
			text = "RECEIVING IMAGE  %3d%%" % int(image_progress * 100.0)
			lamp = Token.WARM
		"lost":
			text = "CARRIER LOST"
			lamp = Token.THREAT if fmod(_t, 1.0) < 0.5 else Color(Token.THREAT, 0.2)
		"no power":
			text = "NO ANSWER FROM DISH 2"
			lamp = Token.THREAT if fmod(_t, 1.0) < 0.5 else Color(Token.THREAT, 0.2)
	_left = text
	_lamp = lamp
	_right = BEARING + "      SNR %4.1f DB" % maxf(_snr, 0.0)


## Whether the big words over the screen show, which blink.
func _is_word_lit() -> bool:
	return status == "no power" and fmod(_t, 1.4) < 1.0


func _draw() -> void:
	if _is_word_lit():
		const WORDS := "SIGNAL LOST"
		var dot := size.y / 90.0
		DotFont.write(self, WORDS, Vector2((size.x - DotFont.width(WORDS, dot) + dot) * 0.5, size.y * 0.42), dot, Token.THREAT)
	var font := get_theme_default_font()
	var fs := 12
	var y := size.y - 18.0
	var x := 30.0
	var c := Color(Token.INK, 0.5)
	draw_circle(Vector2(x, y - fs * 0.38), 3.0, _lamp, true, -1.0, true)
	draw_string(font, Vector2(x + 10.0, y), _left, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, c)
	var w := font.get_string_size(_right, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string(font, Vector2(size.x - 30.0 - w, y), _right, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, c)
