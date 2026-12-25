class_name Whiteboard
extends RefCounted
## The whiteboard, with a tray for the pens and the eraser.

const SHEET := Vector2i(768, 504)

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var sheet := _ws._drawn(SHEET, _draw_sheet, true, 2)
	var metal := _ws._mat(Color("b4b8ba"), 0.3)
	var plastic := _ws._mat(Color("8b8e8f"), 0.5)
	_ws._mesh(Shapes.halo(Vector2(1.19, 0.79), 0.035), _ws._blob, Vector3(0, -0.014, 0.0012), n)
	_ws._mesh(Shapes.sheet(Vector2(1.164, 0.764), Rect2(0, 0, 1, 1), _ws._level, 1), sheet, Vector3(0, 0, 0.012), n)
	_ws._mesh(Shapes.loft([[1.156, 0.756, 0.0, 0.0125], [1.158, 0.758, 0.0, 0.018], [1.164, 0.764, 0.0, 0.020], [1.192, 0.792, 0.004, 0.020],
		[1.2, 0.8, 0.006, 0.016], [1.2, 0.8, 0.006, 0.0]], false, false), metal, Vector3.ZERO, n)
	for x in [-0.585, 0.585]:
		for y in [-0.385, 0.385]:
			_ws._box(Vector3(0.036, 0.036, 0.022), Vector3(x, y, 0.0115), plastic, n, 0.004)
			_ws._screw(Vector3(x, y, 0.0225), 0.004, n)
	# The tray, with a lip, four pens and the eraser.
	var y := -0.408
	_ws._box(Vector3(0.62, 0.004, 0.062), Vector3(0.1, y, 0.032), metal, n, 0.0015)
	_ws._box(Vector3(0.62, 0.014, 0.004), Vector3(0.1, y + 0.005, 0.063), metal, n, 0.0015)
	for x in [-0.211, 0.411]:
		_ws._box(Vector3(0.005, 0.016, 0.064), Vector3(x, y + 0.005, 0.033), plastic, n, 0.0015)
	var inks := [Color("2b4a9a"), Color("a8322a"), Color("2c2e31"), Color("2f6b45")]
	for i in 4:
		var x: float = -0.13 + i * 0.125 + (0.02 if i == 2 else 0.0)
		var at := Vector3(x, y + 0.010, 0.027 + (i % 2) * 0.016)
		var pen := Node3D.new()
		n.add_child(pen)
		pen.position = at
		pen.rotation = Vector3(0, [0.03, -0.06, 0.05, -0.02][i], PI * 0.5)
		_ws._mesh(Shapes.lathe([[0.0, -0.058], [0.0065, -0.057], [0.0078, -0.055], [0.0078, 0.022]], 12), _ws._mat(Color("d5d3c6"), 0.5), Vector3.ZERO, pen)
		_ws._mesh(Shapes.lathe([[0.0082, 0.022], [0.0085, 0.055], [0.0075, 0.060], [0.0, 0.0605]], 12), _ws._mat(inks[i], 0.5), Vector3.ZERO, pen)
		_ws._mesh(Shapes.lathe([[0.0080, -0.045], [0.0080, -0.030]], 12), _ws._mat(inks[i], 0.5), Vector3.ZERO, pen)
	_ws._box(Vector3(0.13, 0.014, 0.046), Vector3(0.335, y + 0.010, 0.032), _ws._mat(Color("55585a")), n, 0.002)
	_ws._box(Vector3(0.13, 0.022, 0.048), Vector3(0.335, y + 0.027, 0.032), _ws._mat(Color("2f4a66"), 0.5), n, 0.005)


## The part of the sky that the thread is about, on a plain grid. It has the same names at
## its edges as the receiver has for where the dish points, and nothing on it that you don't need.
static func _draw_sheet(c: Control) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color("dfe3e0"))
	var blue := Color("2b4a9a")
	var red := Color("b3261e")
	var black := Color("33363a")
	# What the eraser left behind.
	for i in 7:
		var y := 330.0 + i * 21
		c.draw_polyline(PackedVector2Array([Vector2(480 + i * 23 % 37, y), Vector2(570, y - 9), Vector2(650, y - 3), Vector2(735 - i * 31 % 43, y - 13)]), Color(0.25, 0.32, 0.45, 0.03), 30.0, true)
	Workshop.scrawl(c, "feed B 21.4", Vector2(500, 372), 28.0, Color(blue, 0.07))
	Workshop.scrawl(c, "ask site 2", Vector2(530, 430), 28.0, Color(black, 0.06))
	Workshop.scrawl(c, "S/N = 14 dB ??", Vector2(42, 84), 44.0, blue)
	c.draw_polyline(PackedVector2Array([Vector2(44, 103), Vector2(180, 99), Vector2(352, 101)]), blue, 4.0, true)
	Workshop.scrawl(c, "dish 2 slow - oil it", Vector2(42, 150), 28.0, black)
	c.draw_polyline(PackedVector2Array([Vector2(462, 138), Vector2(472, 150), Vector2(494, 118)]), Color("2f6b45"), 4.5, true)
	Workshop.scrawl(c, "drift = 0", Vector2(42, 210), 34.0, red)
	Workshop.scrawl(c, "10 min late", Vector2(470, 262), 32.0, blue)
	# How far the dish lags behind, against time.
	c.draw_polyline(PackedVector2Array([Vector2(66, 262), Vector2(63, 350), Vector2(65, 446), Vector2(240, 443), Vector2(450, 447)]), blue, 4.0, true)
	c.draw_polyline(PackedVector2Array([Vector2(438, 436), Vector2(452, 447), Vector2(437, 457)]), blue, 4.0, true)
	c.draw_polyline(PackedVector2Array([Vector2(56, 276), Vector2(66, 260), Vector2(77, 275)]), blue, 4.0, true)
	Workshop.scrawl(c, "t", Vector2(462, 458), 26.0, blue)
	var trace := PackedVector2Array([Vector2(70, 436)])
	for i in 12:
		trace.append(Vector2(96 + i * 28, 430 - pow(i / 11.0, 2.0) * 120 - (i * 5 % 3) * 3))
	c.draw_polyline(trace, red, 4.4, true)
	# The dish, and the waves arriving.
	var bowl := PackedVector2Array()
	for i in 13:
		var k := i / 6.0 - 1.0
		bowl.append(Vector2(590, 130) + Vector2(0.86, 0.5) * k * 52 + Vector2(0.5, -0.86) * k * k * 26)
	c.draw_polyline(bowl, black, 4.0, true)
	c.draw_polyline(PackedVector2Array([Vector2(576, 176), Vector2(589, 134), Vector2(606, 177), Vector2(572, 178)]), black, 3.6, true)
	c.draw_line(Vector2(590, 130), Vector2(611, 94), black, 3.0, true)
	for i in 3:
		c.draw_arc(Vector2(720, -14), 60 + i * 17, 1.75, 2.75, 12, red, 3.6, true)
