class_name Notebook
extends RefCounted
## A wire-bound notebook, open at tonight's notes, with a pen on it.

const SHEET := Vector2i(344, 474)

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var sheet := _ws._drawn(SHEET, _draw_sheet.bind(_ws))
	_ws._mesh(Shapes.loft([[0.150, 0.210, 0.006, 0.0014], [0.150, 0.210, 0.006, 0.0002]], true, false), _ws._mat(Color("5b4a36")), Vector3.ZERO, n).rotation.x = -PI * 0.5
	for i in 3:
		_ws._box(Vector3(0.145, 0.0014, 0.204), Vector3(0.0004 * i, 0.0024 + i * 0.0018, 0.0003 * (i % 2)), _ws._mat(Workshop.DESK_PAPER.darkened(0.12 * (i % 2))), n, 0.0004)
	var page := func(p: Vector2) -> Vector3:
		return Vector3((p.x - 0.5) * 0.145, 0.0074 + 0.003 * pow(maxf(p.x + p.y - 1.0, 0.0), 2.0), (p.y - 0.5) * 0.204)
	_ws._mesh(Shapes.printed(page, Vector2i(6, 8), _ws._portion(Rect2(0, 0, 340, 470), SHEET)), sheet, Vector3.ZERO, n)
	# The wire goes through holes along the top.
	var wire := _ws._mat(Color("8e9090"), 0.25)
	for i in 17:
		var loop := []
		for k in 7:
			var a := k * TAU / 6.0
			loop.append(Vector3(sin(a * 0.5) * 0.0006, 0.0045 + sin(a) * 0.0058, cos(a) * 0.0062))
		_ws._mesh(Shapes.tube(loop, 0.00055, 1, 4), wire, Vector3(-0.064 + i * 0.008, 0.0012, -0.1010), n)
	_ws._quad(Vector2(0.20, 0.27), Vector3(0, 0.0012, 0), _ws._blob, n).rotation.x = -PI * 0.5
	var from := Vector3(0.085, 0.0115, 0.075)
	Pen.new(_ws, Pen.CLICK, Color("23262b")).build(_ws._stand(from, Vector3(0.028, 0.0125, -0.055) - from, Vector3.DOWN, n))


static func _draw_sheet(c: Control, ws: Workshop) -> void:
	var pen := Color("27345a")
	c.draw_rect(Rect2(Vector2.ZERO, Vector2(344, 474)), Color("bcb8a6"))
	for i in 12:
		c.draw_line(Vector2(0, 72 + i * 34), Vector2(344, 72 + i * 34), Color("8fa3ab"), 1.5)
	c.draw_line(Vector2(52, 24), Vector2(52, 474), Color("b0847a"), 1.5)
	for i in 17:
		c.draw_circle(Vector2(20 + i * 18.76, 12), 4.5, Color("4b463b"), true, -1.0, true)
	var lines := ["Tue 11 Oct", "19:30  survey", "field 7 ok", "20:30  M 31", "dish 2 slow", "in the cold", "", "", "", "new gears ??", "ask Dr. Moe"]
	for i in lines.size():
		_jot(c, ws, lines[i], Vector2(60 + (i * 7) % 5, 68 + i * 34), 29, pen, -0.02 + 0.006 * (i % 3))
	c.draw_string(c.get_theme_default_font(), Vector2(0, 48), "R.R.O.", HORIZONTAL_ALIGNMENT_RIGHT, 324, 24, Color("55666e"))
	# A sketch of the line of hydrogen.
	var trace := PackedVector2Array([Vector2(62, 330)])
	for x in [168]:
		trace.append_array([Vector2(x - 5, 330), Vector2(x, 282), Vector2(x + 5, 330)])
	trace.append(Vector2(318, 329))
	c.draw_polyline(trace, Color("9c3027"), 3.0, true)


## Handwriting: slanted, and not quite on the line.
static func _jot(c: Control, ws: Workshop, s: String, at: Vector2, fs: int, col: Color, tilt := -0.03) -> void:
	c.draw_set_transform_matrix(Transform2D(Vector2(cos(tilt), sin(tilt)), Vector2(-0.22, 1.0), at))
	ws._write(c, s, Vector2.ZERO, fs, col)
	c.draw_set_transform_matrix(Transform2D.IDENTITY)
