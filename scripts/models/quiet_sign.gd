class_name QuietSign
extends RefCounted
## The notice by the window: an enamelled plate held by four screws.

const SHEET := Vector2i(400, 336)

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var sheet := _ws._drawn(SHEET, _draw_sheet.bind(_ws))
	var plate := _ws._mat(Workshop.SIGN_WHITE)
	_ws._mesh(Shapes.halo(Vector2(0.196, 0.166), 0.012, 0.7), _ws._blob, Vector3(0.002, -0.005, 0.0012), n)
	_ws._mesh(Shapes.loft([[0.197, 0.167, 0.0085, 0.0045], [0.2, 0.17, 0.01, 0.003], [0.2, 0.17, 0.01, 0.0]], true, false), plate, Vector3.ZERO, n)
	_ws._mesh(Shapes.sheet(Vector2(0.188, 0.158), Rect2(0, 0, 1, 1), _ws._level, 1), sheet, Vector3(0, 0, 0.0055), n)
	for x in [-0.091, 0.091]:
		for y in [-0.076, 0.076]:
			_ws._screw(Vector3(x, y, 0.0055), 0.0034, n)


static func _draw_sheet(c: Control, ws: Workshop) -> void:
	var d := c.size
	c.draw_rect(Rect2(Vector2.ZERO, d), Workshop.SIGN_WHITE)
	var red := Color("a8322a")
	c.draw_rect(Rect2(4, 4, d.x - 8, d.y - 8), red, false, 7.0)
	c.draw_rect(Rect2(4, 4, d.x - 8, 84), red)
	ws._centred(c, "QUIET ZONE", 66, d.x, 52, Color("f0ece0"))
	for i in 3:
		ws._write(c, ["No radios", "No microwave", "Door stays shut"][i], Vector2(28, 136 + i * 52), 37, Workshop.PRINT)
	# No transmitting: a mast sending waves, struck through.
	var at := Vector2(337, 150)
	c.draw_line(at + Vector2(0, -12), at + Vector2(0, 28), Workshop.PRINT, 5.0, true)
	c.draw_circle(at + Vector2(0, -12), 5.5, Workshop.PRINT, true, -1.0, true)
	for r in [14, 24]:
		c.draw_arc(at + Vector2(0, -12), r, -0.7, 0.7, 12, Workshop.PRINT, 4.0, true)
		c.draw_arc(at + Vector2(0, -12), r, PI - 0.7, PI + 0.7, 12, Workshop.PRINT, 4.0, true)
	c.draw_arc(at, 38, 0, TAU, 48, red, 8.0, true)
	c.draw_line(at + Vector2(-27, -27), at + Vector2(27, 27), red, 7.0, true)
	c.draw_line(Vector2(28, 266), Vector2(d.x - 28, 266), Color(Workshop.PRINT, 0.5), 2.0)
	ws._centred(c, "R.R.O.  RECEIVERS IN USE", 300, d.x, 20, Workshop.PRINT)
