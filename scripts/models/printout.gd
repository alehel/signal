class_name Printout
extends RefCounted
## A pile of fan-fold paper from the line printer, with the top page pulled up and read.

const SHEET := Vector2i(720, 576)
const PAPER := Color("868a8c")  ## Toned down, since the lamp on the desk is right above it.

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var sheet := _ws._drawn(SHEET, _draw_sheet.bind(_ws))
	var tones := [_ws._mat(PAPER), _ws._mat(PAPER.darkened(0.18))]
	for i in 9:
		var leaf := _ws._box(Vector3(0.300, 0.0017, 0.240), Vector3([0.0, 0.0012, -0.0008][i % 3], 0.0010 + i * 0.0021, [0.0008, -0.0008][i % 2]), tones[i % 2], n, 0.0007)
		leaf.rotation.y = [-0.05, -0.04, -0.032, -0.02, -0.022, -0.012, -0.004, 0.003, 0.0][i]
	# The top page has been pulled up and read, so it doesn't lie quite flat.
	var page := func(p: Vector2) -> Vector3:
		var lift := 0.0200 + 0.013 * pow(p.y, 3.0) * (0.45 + 0.55 * p.x) + 0.0016 * sin(p.y * 7.0)
		return Vector3((p.x - 0.5) * 0.3, lift, (p.y - 0.5) * 0.24)
	_ws._mesh(Shapes.printed(page, Vector2i(4, 14), Rect2(0, 0, 1, 1)), sheet, Vector3.ZERO, n)
	var under := func(p: Vector2) -> Vector3:
		return page.call(Vector2(1.0 - p.x, p.y)) - Vector3(0, 0.0004, 0)
	_ws._mesh(Shapes.printed(under, Vector2i(4, 14), Rect2()), tones[1], Vector3.ZERO, n)
	_ws._quad(Vector2(0.46, 0.4), Vector3(0, 0.0012, 0), _ws._blob, n).rotation.x = -PI * 0.5


## A column of numbers for each channel, blank where it is quiet.
static func _draw_sheet(c: Control, ws: Workshop) -> void:
	var page := Vector2(SHEET)
	var ink := Color("15181c")
	var font := c.get_theme_default_font()
	c.draw_rect(Rect2(Vector2.ZERO, page), PAPER)
	for i in 6:
		c.draw_rect(Rect2(38, 24 + i * 96, page.x - 76, 48), Color("70817f"))
	# Holes for the tractor that feeds it, in a strip that tears off.
	for i in 24:
		for x in [18.0, page.x - 18.0]:
			c.draw_circle(Vector2(x, 12 + i * 24), 6.0, Color("35322a"), true, -1.0, true)
	for x in [36.0, page.x - 36.0]:
		c.draw_dashed_line(Vector2(x, 0), Vector2(x, page.y), Color("55513f"), 1.5, 5.0)
	for y in [1.0, page.y - 1.0]:
		c.draw_dashed_line(Vector2(0, y), Vector2(page.x, y), Color("55513f"), 2.0, 5.0)
	ws._write(c, "R.R.O.  DISH 2    1420.405 MHz    14 OCT 94    PAGE 7", Vector2(52, 19), 18, ink)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for row in 22:
		var y := 43 + row * 24
		c.draw_string(font, Vector2(46, y), "%02d:%02d" % [21, 20 + row], HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("3a3e3c"))
		for i in 24:
			var s := " 1 2  1 3 1  "[rng.randi() % 13]
			if s != " ":
				c.draw_string(font, Vector2(104 + i * 24, y), s, HORIZONTAL_ALIGNMENT_CENTER, 24, 21, ink)
