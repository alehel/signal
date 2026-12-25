class_name Mug
extends RefCounted
## A mug: a brown one with two bands, a white one for those on the night shift, a blue one that was left with a
## mouthful in it, or a red one with the badge of the observatory, nearly full. Its ear is towards +X.

enum {BANDED, NIGHT, BLUE, BADGE}

const SHEET := Vector2i(184, 184)
const PRINT := Rect2(4, 4, 176, 176)  ## What is printed, 4 pixels to a millimetre or so.

var _kind: int
var _ws: Workshop


func _init(workshop: Workshop, kind: int) -> void:
	_ws = workshop
	_kind = kind


func build(n: Node3D) -> void:
	var glaze := _ws._mat([Color("9c7a44"), Color("d2cdbb"), Color("3f6478"), Color("a8452f")][_kind], 0.3 if _kind == BADGE else 0.4)
	var left: float = [0.0, 0.0, 0.046, 0.0778][_kind]  # how deep the coffee is
	_ws._mesh(Shapes.turned([[0.0325, 0.0], [0.0330, 0.0030], [0.0360, 0.0050], [0.0382, 0.0085], [0.0390, 0.014], [0.0390, 0.0885], [0.0394, 0.0915], [0.0390, 0.0935], [0.0377, 0.0945],
		[0.0364, 0.0935], [0.0358, 0.0910], [0.0352, 0.0860], [0.0350, 0.0100], [0.0310, 0.0060], [0.0, 0.0055]], 36), glaze, Vector3.ZERO, n)
	_ws._mesh(Shapes.turned([[0.0328, 0.0002], [0.0332, 0.0030]], 28), _ws._mat(Color("b08a6a")), Vector3.ZERO, n)
	if left > 0.0:
		_ws._mesh(Shapes.turned([[0.0351, left + 0.0012], [0.0343, left + 0.0003], [0.0330, left]], 32), _ws._mat(Color("4a2712"), 0.25), Vector3.ZERO, n)
		_ws._mesh(Shapes.turned([[0.0330, left], [0.0, left]], 32), _ws._mat(Color("1d100a"), 0.25), Vector3.ZERO, n)
	if _kind == BLUE:  # a line where it stood before
		_ws._mesh(Shapes.turned([[0.0349, 0.0720], [0.0347, 0.0700]], 32), _ws._mat(Color("4a2712"), 0.4), Vector3.ZERO, n)
	var ear := Node3D.new()
	n.add_child(ear)
	ear.scale.z = 1.6
	_ws._mesh(Shapes.tube([Vector3(0.0375, 0.0755, 0), Vector3(0.0480, 0.0775, 0), Vector3(0.0610, 0.0735, 0), Vector3(0.0680, 0.0600, 0), Vector3(0.0660, 0.0440, 0),
		Vector3(0.0560, 0.0300, 0), Vector3(0.0450, 0.0235, 0), Vector3(0.0370, 0.0215, 0)], 0.0044, 4, 10), glaze, Vector3.ZERO, ear)
	for end: Array in [[0.0755, 0.12], [0.0215, 0.24]]:
		_ws._mesh(Shapes.turned([[0.0086, -0.0010], [0.0066, 0.0012], [0.0054, 0.0040], [0.0047, 0.0080], [0.0043, 0.0130]], 12), glaze, Vector3(0.0375, end[0], 0), ear).rotation.z = -PI * 0.5 + end[1]
	_ws._quad(Vector2.ONE * (0.15 if _kind == BADGE else 0.135), Vector3(0, 0.0012, 0), _ws._blob, n).rotation.x = -PI * 0.5
	if _kind == BANDED:
		for band: Array in [[0.0640, 0.0720], [0.0520, 0.0560]]:
			_ws._mesh(Shapes.turned([[0.0390, band[0]], [0.0393, band[0] + 0.0004], [0.0393, band[1] - 0.0004], [0.0390, band[1]]], 32), _ws._mat(Color("4b2c1a"), 0.4), Vector3.ZERO, n)
	elif _kind == NIGHT:
		var sheet := _ws._drawn(SHEET, _draw_sheet.bind(_ws))
		sheet.roughness = 0.5
		_ws._mesh(Shapes.printed(Shapes.around([[0.0393, 0.0], [0.0393, 0.1]], 1.07, 1.10, 0.0290, 0.0720), Vector2i(10, 10), _ws._portion(PRINT, SHEET), true), sheet, Vector3.ZERO, n)
	elif _kind == BADGE:
		var sheet := _ws._drawn(SHEET, _draw_badge.bind(_ws))
		_ws._mesh(Shapes.printed(Shapes.around([[0.0393, 0.0], [0.0393, 0.1]], 0.98, 1.05, 0.0295, 0.0705), Vector2i(10, 10), _ws._portion(Rect2(PRINT.position, Vector2(170, 170)), SHEET), true), sheet, Vector3.ZERO, n)


## The moon over the mast, for those who are up at night.
static func _draw_sheet(c: Control, ws: Workshop) -> void:
	var d := PRINT.size
	c.draw_set_transform(PRINT.position)
	var blue := Color("2c4560")
	var pale := Color("d6cfae")
	c.draw_rect(Rect2(Vector2.ZERO, d), blue)
	c.draw_circle(Vector2(88, 66), 34, pale, true, -1.0, true)
	c.draw_circle(Vector2(102, 57), 30, blue, true, -1.0, true)
	for s: Vector2 in [Vector2(118, 46), Vector2(134, 74), Vector2(44, 48), Vector2(104, 78)]:
		c.draw_circle(s, 3.5, pale, true, -1.0, true)
	ws._centred(c, "NIGHT SHIFT", 126, d.x, 22, pale)
	c.draw_arc(d * 0.5, 82, 0, TAU, 48, pale, 4.0, true)


## A dish under the stars.
static func _draw_badge(c: Control, _workshop: Workshop) -> void:
	var o := PRINT.position + Vector2(85, 85)
	c.draw_rect(Rect2(PRINT.position, Vector2(170, 170)), Color("d3cbb3"))
	c.draw_arc(o, 76, 0, TAU, 48, Workshop.PEN, 4.0, true)
	c.draw_set_transform(o + Vector2(4, -6), -0.6)
	var bowl := PackedVector2Array()
	for i in 17:
		var a := i * PI / 16.0
		bowl.append(Vector2(cos(a) * 42, sin(a) * 25))
	c.draw_colored_polygon(bowl, Workshop.PEN)
	c.draw_line(Vector2(-26, 0), Vector2(0, -34), Workshop.PEN, 3.0, true)
	c.draw_line(Vector2(26, 0), Vector2(0, -34), Workshop.PEN, 3.0, true)
	c.draw_circle(Vector2(0, -35), 5, Workshop.PEN, true, -1.0, true)
	c.draw_set_transform(Vector2.ZERO)
	c.draw_colored_polygon(PackedVector2Array([o + Vector2(12, 10), o + Vector2(32, 44), o + Vector2(-8, 44)]), Workshop.PEN)
	c.draw_string(c.get_theme_default_font(), PRINT.position + Vector2(0, 149), "R.R.O.", HORIZONTAL_ALIGNMENT_CENTER, 170, 22, Workshop.PEN)
	for p in [[-46, -24, 4], [-30, -48, 3], [44, 4, 3.5]]:
		c.draw_circle(o + Vector2(p[0], p[1]), p[2], Color("a8452f"), true, -1.0, true)
