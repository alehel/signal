class_name Sheet
extends Control
## The paper you carry: what the station's printer has printed, on fan-folded pages.
## First the thread from the bulletin board. Then the glyphs, as you learn them: each is
## printed with an example that the signal sent, and beside it you pencil in what you
## think it means. Some of those guesses are crossed out later.
##
## A corner of it always shows. Raised, it takes the left of the view, so that you can
## hold it next to something: the star chart, or a question. It is raised for as long as
## Shift or the right mouse button is held down, or until you click the corner again.

const PAGE := Vector2(520, 660)
const MARGIN := 34.0          ## The strip with the holes, on both sides.
const PAPER := Color("dcdac8")
const BAR := Color("cbd3c4")
const INK := Color("23272b")
const PENCIL := Color("565861")
const ROW := 40.0
const SHOW_SEC := 4.0         ## How long a page you just tore off stays up.
const WRITE_SPEED := 9.0      ## Letters per second.

## What the printer shows beside each glyph: a line you have seen. "d3" is three dots.
const EXAMPLES := {
	"n0": ["n3", "plus", "n0", "eq", "n3"], "n1": ["d1"], "n2": ["d2"], "n3": ["d3"], "n4": ["d4"], "n5": ["d5"],
	"plus": ["n2", "plus", "n1", "eq", "n3"], "eq": ["n1", "plus", "n1", "eq", "n2"],
	"yes": ["n2", "plus", "n3", "eq", "n5", "yes"], "no": ["n2", "plus", "n2", "eq", "n5", "no"],
	"q": ["me", "plus", "q", "eq", "n2"], "me": ["me", "eq", "n1"], "you": ["me", "plus", "you", "eq", "n2"],
	"home": ["me", "home"], "them": ["home", "plus", "them", "eq", "n0"],
}
## Your notes. With two, the first is a guess that revise() crosses out.
const NOTES := {
	"n0": ["nothing"], "n1": ["one"], "n2": ["two"], "n3": ["three"], "n4": ["four"], "n5": ["five"],
	"plus": ["and"], "eq": ["makes"], "yes": ["true"], "no": ["false"], "q": ["who?"],
	"me": ["me = the signal"], "you": ["you = me!"], "home": ["planet?", "home"], "them": ["them??", "eaters"],
}

static var _holes: ArrayMesh  ## Kept, since drawing doesn't keep it.

## Whether you hold it up.
var is_open: bool:
	get:
		return pinned or _held or _shown > 0.0
var pinned := false    ## Raised by a click, until the next one.
## Whether the mouse can click on it. Not while it looks around the room.
var clickable := false:
	set(v):
		clickable = v
		for p: Page in _pages.values():
			p.mouse_filter = Control.MOUSE_FILTER_STOP if v else Control.MOUSE_FILTER_IGNORE

## Whether you have something else to hold up instead: a star chart, out under the sky.
var yields := false

var _pages := {}       ## "thread" and "glyphs", once you have them.
var _front := ""
var _rows: Array[String] = []
var _written := {}     ## Glyph -> letters of its note that are written.
var _revised := {}
var _held := false     ## The key or the button is down.
var _shown := 0.0      ## Seconds left of raising a new page by itself.
var is_known := false  ## You have held it up yourself, or don't need to any more.
var _hint: Label       ## Says how to raise it, until you have done it.
var _raise := 0.0      ## 0 lowered, 1 raised.
var _nudge := 0.0      ## Lifts the corner for a moment when something new is on it.


## One page. Drawn by the sheet.
class Page extends Control:
	var kind := ""


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint = hint("Hold Shift to look at your papers", 0)
	add_child(_hint)


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED:
		for p: Page in _pages.values():
			p.queue_redraw()


## A line of help at the bottom of the screen, `row` lines up. It is not shown yet.
static func hint(text: String, row: int) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", 17)
	l.add_theme_color_override("font_color", Token.INK)
	l.add_theme_color_override("font_outline_color", Color(0.01, 0.03, 0.03, 0.9))
	l.add_theme_constant_override("outline_size", 7)
	l.modulate.a = 0.0
	l.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	l.offset_top = -30.0 - row * 26.0
	l.offset_bottom = -4.0 - row * 26.0
	return l


## Whether the key or the button is down that holds up what you carry.
static func is_asked() -> bool:
	return Input.is_key_pressed(KEY_SHIFT) or Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)


func has_paper() -> bool:
	return not _pages.is_empty()


func _add(kind: String) -> void:
	if not _pages.has(kind):
		var p := Page.new()
		p.kind = kind
		p.size = PAGE
		p.tooltip_text = "Your papers (hold Shift)"
		p.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		p.draw.connect(_draw_page.bind(p))
		p.gui_input.connect(_on_page_input.bind(kind))
		p.position = Vector2(-PAGE.x, 2000)
		_pages[kind] = p
		add_child(p)
		clickable = clickable
	_to_front(kind)


func _to_front(kind: String) -> void:
	_front = kind
	move_child(_pages[kind], -1)


## The page torn off the printer at the start. `show_it` holds it up for a moment.
func give_thread(show_it := false) -> void:
	_add("thread")
	if show_it:
		_shown = SHOW_SEC


## Adds what the signal has taught. `known` is for a game that is resumed: those are old notes.
func add_glyphs(keys: Array, known := false) -> void:
	_add("glyphs")
	for k: String in keys:
		if not k in _rows:
			_rows.append(k)
			_written[k] = 999.0 if known else 0.0
		if known:
			_revised[k] = true
	if not known:
		_nudge = 1.0
	_pages.glyphs.queue_redraw()


## You know better now: crosses out the first guess, and writes the second.
func revise(k: String) -> void:
	if _revised.has(k) or not k in _rows:
		return
	_revised[k] = true
	_written[k] = 0.0
	_nudge = 1.0


func open_sheet() -> void:
	pinned = has_paper()
	if pinned:
		is_known = true


func close_sheet() -> void:
	pinned = false
	_shown = 0.0


func toggle() -> void:
	if pinned:
		close_sheet()
	else:
		open_sheet()


## Turns to the other page, if there is one.
func flip() -> void:
	for kind: String in _pages:
		if kind != _front:
			_to_front(kind)
			return


func _on_page_input(event: InputEvent, kind: String) -> void:
	var b := event as InputEventMouseButton
	if not b or not b.pressed or b.button_index != MOUSE_BUTTON_LEFT:
		return
	_pages[kind].accept_event()
	if is_open and kind != _front:
		_to_front(kind)
	else:
		toggle()


func _process(delta: float) -> void:
	if not has_paper():
		return
	_held = is_asked() and not yields
	_shown = maxf(0.0, _shown - delta)
	if _held:
		_shown = 0.0
		is_known = true
	_hint.modulate.a = move_toward(_hint.modulate.a, 0.0 if is_known or yields else 1.0, delta * 3.0)
	_raise = lerpf(_raise, 1.0 if is_open else 0.0, minf(1.0, delta * 9.0))
	_nudge = move_toward(_nudge, 0.0, delta * 0.45)
	var view := get_viewport_rect().size
	var side := (view.x - Glass.monitor_size(view).x) * 0.5
	var k := minf(1.0, (view.y - 24.0) / PAGE.y)
	# Lowered, its top right corner sticks out beside the monitor.
	var low := Vector2(clampf(side - 46.0, 44.0, 150.0) - PAGE.x * k, view.y - 150.0 - 70.0 * sin(_nudge * PI))
	var high := Vector2(maxf(14.0, view.x * 0.5 - 626.0), (view.y - PAGE.y * k) * 0.5)
	for kind: String in _pages:
		var p: Page = _pages[kind]
		var behind := 0.0 if kind == _front else 1.0
		p.scale = Vector2(k, k)
		p.position = low.lerp(high, _raise) + Vector2(20, -9) * behind
		p.rotation = lerpf(0.10, 0.0, _raise) + 0.012 * behind
	if _raise > 0.8 and _front == "glyphs":
		_write_notes(delta)


## You write one note at a time, the first time you look at the page.
func _write_notes(delta: float) -> void:
	for k in _rows:
		if _written[k] < _note(k).length():
			_written[k] += delta * WRITE_SPEED
			_pages.glyphs.queue_redraw()
			return


func _note(k: String) -> String:
	return tr(NOTES[k][-1] if _revised.has(k) else NOTES[k][0])


# --- drawing ---

func _draw_page(p: Page) -> void:
	draw_paper(p)
	if p.kind == "thread":
		draw_thread(p)
	else:
		_draw_glyphs(p)


static func draw_paper(c: CanvasItem) -> void:
	c.draw_rect(Rect2(Vector2(5, 7), PAGE), Color(0, 0, 0, 0.3))
	c.draw_rect(Rect2(Vector2.ZERO, PAGE), PAPER)
	for i in 8:
		c.draw_rect(Rect2(MARGIN, 10 + i * 2 * ROW, PAGE.x - 2 * MARGIN, ROW), BAR)
	if not _holes:
		var brush := Brush.new()
		for i in 27:
			for x: float in [MARGIN * 0.5, PAGE.x - MARGIN * 0.5]:
				brush.circle(Vector2(x, 18 + i * 24), 5.0, Color("4b4a42"), true)
		_holes = brush.mesh()
	c.draw_mesh(_holes, null)
	for x: float in [MARGIN, PAGE.x - MARGIN]:
		c.draw_dashed_line(Vector2(x, 0), Vector2(x, PAGE.y), Color("a5a290"), 1.0, 4.0)


## Also printed on the page that comes out of the printer in the room.
static func draw_thread(c: CanvasItem) -> void:
	var x := MARGIN + 14.0
	DotFont.write(c, "SKYWATCH BBS" + " ".repeat(26) + "14-OCT-94", Vector2(x, 24), 1.5, INK)
	DotFont.write(c, Console.TOPIC, Vector2(x, 46), 1.5, INK)
	var y := 78.0
	for post: Array in Console.POSTS:
		DotFont.write(c, "%s  %s" % [post[0], post[1]], Vector2(x, y), 1.5, Color(INK, 0.75))
		y += 18
		for line: String in post[2]:
			DotFont.write(c, line, Vector2(x + 27, y), 1.5, INK)
			y += 18
		y += 10
	y += 8
	c.draw_dashed_line(Vector2(x, y), Vector2(PAGE.x - x, y), INK, 1.5, 6.0)
	y += 16
	for line: String in Console.SETUP:
		DotFont.write(c, line, Vector2(x, y), 1.5, INK)
		y += 18


func _draw_glyphs(p: Page) -> void:
	var reached := true  # whether you have got this far down with the pencil
	for i in _rows.size():
		var k := _rows[i]
		var y := 10.0 + i * ROW
		Glyphs.draw(p, k, Vector2(MARGIN + 10, y + 3), 34.0, 1.0, INK)
		var x := MARGIN + 74.0
		for part: String in EXAMPLES[k]:
			if part[0] == "d":
				for n in int(part[1]):
					p.draw_circle(Vector2(x + 8 + n * 14, y + ROW * 0.5), 4.0, INK, true, -1.0, true)
			else:
				Glyphs.draw(p, part, Vector2(x, y + 8), 24.0, 1.0, Color(INK, 0.8))
				x += 25
		var at := Vector2(MARGIN + 248.0, y + 27)
		var first: String = NOTES[k][0]
		if _revised.has(k) and NOTES[k].size() > 1 and reached:
			var w := Station.scrawl(p, first, at, 15.0, PENCIL)
			p.draw_polyline(PackedVector2Array([at + Vector2(-4, -4), at + Vector2(w * 0.5, -8), at + Vector2(w + 2, -5)]), PENCIL, 2.0, true)
			at.x += w + 12
		Station.scrawl(p, _note(k), at, 15.0, PENCIL, int(minf(_written[k], 99.0)))
		reached = reached and _written[k] >= _note(k).length()
