class_name FilingCabinet
extends RefCounted
## A filing cabinet with four drawers. The third one up was never pushed quite home, and a postcard hangs
## on the side.

const HEIGHT := 1.141
const SHEET := Vector2i(640, 188)

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var sheet := _ws._drawn(SHEET, _draw_sheet)
	var olive := _ws._mat(Color("7f8066"), 0.5)
	var shade := _ws._mat(Color("67684f"), 0.6)
	var gap := _ws._mat(Color("23241d"))
	var steel := _ws._mat(Color("b4b8ba"), 0.25)
	# The carcass: a dark plinth set back, folded side panels, and a lid with a lip.
	_ws._box(Vector3(0.55, 0.06, 0.53), Vector3(0, 0.03, -0.015), _ws._mat(Color("3b3c32"), 0.6), n, 0.002)
	_ws._mesh(Shapes.loft([[0.572, 1.066, 0.003, 0.272], [0.580, 1.074, 0.006, 0.268], [0.580, 1.074, 0.006, -0.290]]), olive, Vector3(0, 0.593, 0), n)
	_ws._mesh(Shapes.loft([[0.578, 0.566, 0.008, 1.141, 0.009], [0.586, 0.574, 0.010, 1.138, 0.009], [0.586, 0.574, 0.010, 1.120, 0.009],
		[0.580, 0.568, 0.008, 1.118, 0.009]]), olive, Vector3.ZERO, n).rotation.x = -PI * 0.5
	for x in [-0.2902, 0.2902]:
		_ws._box(Vector3(0.0012, 1.05, 0.002), Vector3(x, 0.593, 0.238), shade, n, 0.0)
	_ws._box(Vector3(0.542, 1.052, 0.004), Vector3(0, 0.586, 0.2715), gap, n, 0.0)
	for i in 4:
		_build_drawer(i, n, sheet)

	# The lock works all four drawers. Its key has been in there for years.
	var lock := Node3D.new()
	n.add_child(lock)
	lock.position = Vector3(0.222, 1.056, 0.2895)
	_ws._mesh(Shapes.lathe([[0.0125, 0.0], [0.0125, 0.003], [0.0110, 0.0045], [0.0085, 0.0045], [0.0080, 0.0035], [0.0, 0.0035]], 20), steel, Vector3.ZERO, lock).rotation.x = PI * 0.5
	_ws._box(Vector3(0.0022, 0.0085, 0.014), Vector3(0, 0, 0.010), steel, lock, 0.0005)
	_ws._mesh(Shapes.lathe([[0.0, -0.0011], [0.0085, -0.0011], [0.0092, 0.0], [0.0085, 0.0011], [0.0, 0.0011]], 16), _ws._mat(Color("a98a4a"), 0.3), Vector3(0, 0, 0.0235), lock).rotation.z = PI * 0.5
	var ring := []
	for i in 13:
		ring.append(Vector3(sin(i * TAU / 12.0) * 0.011, cos(i * TAU / 12.0) * 0.011 - 0.012, 0.0285))
	_ws._mesh(Shapes.tube(ring, 0.0008, 2, 5), steel, Vector3.ZERO, lock)
	_ws._box(Vector3(0.011, 0.030, 0.0025), Vector3(0.001, -0.038, 0.0285), _ws._mat(Color("8c2f2a"), 0.5), lock, 0.001).rotation.z = 0.08

	# A postcard under a magnet, on the side towards the desk.
	var card := _ws._on(n, Vector3(0.2912, 0.93, 0.09))
	card.rotation = Vector3(0, PI * 0.5, 0.05)
	_ws._facing(Vector2(0.125, 0.0875), Vector3.ZERO, sheet, Rect2(260, 60, 180, 126), SHEET, card)
	_ws._mesh(Shapes.lathe([[0.012, 0.0], [0.012, 0.004], [0.010, 0.006], [0.0, 0.0065]], 18), _ws._mat(Color("8c2f2a"), 0.4), Vector3(0.2915, 0.968, 0.088), n).rotation.z = -PI * 0.5
	_ws._facing(Vector2(0.050, 0.0183), Vector3(-0.222, 1.056, 0.2862), sheet, Rect2(460, 60, 120, 44), SHEET, n)


## A drawer front, pressed from sheet steel: a raised rim round a flat panel. The
## third one up was never pushed quite home.
func _build_drawer(i: int, n: Node3D, sheet: StandardMaterial3D) -> void:
	var front := _ws._mat(Color("8d8e73"), 0.5)
	var steel := _ws._mat(Color("b4b8ba"), 0.25)
	var dull := _ws._mat(Color("96999a"), 0.4)
	var d := Node3D.new()
	n.add_child(d)
	d.position = Vector3(0, 0.190 + i * 0.2640, 0.036 if i == 2 else 0.0)
	_ws._mesh(Shapes.loft([[0.494, 0.214, 0.007, 0.2835], [0.499, 0.219, 0.009, 0.2870], [0.525, 0.245, 0.007, 0.2870], [0.532, 0.252, 0.007, 0.2835],
		[0.532, 0.252, 0.007, 0.2660]]), front, Vector3.ZERO, d)
	if i == 2:
		_ws._box(Vector3(0.500, 0.200, 0.05), Vector3(0, -0.012, 0.242), _ws._mat(Color("67684f"), 0.6), d, 0.0)
		_ws._box(Vector3(0.470, 0.030, 0.002), Vector3(0.004, 0.109, 0.2585), _ws._mat(Color("c9ae78")), d, 0.0)

	# One plate carries both the card and the pull under it.
	_ws._mesh(Shapes.loft([[0.114, 0.088, 0.007, 0.2862], [0.118, 0.092, 0.009, 0.2850], [0.118, 0.092, 0.009, 0.2830]]), dull, Vector3(0, 0.040, 0), d)
	_ws._facing(Vector2(0.092, 0.0345), Vector3(0, 0.0600, 0.2872), sheet, Rect2(i * 160, 0, 160, 52), SHEET, d)
	_ws._mesh(Shapes.loft([[0.090, 0.0325, 0.002, 0.2872], [0.092, 0.0345, 0.003, 0.2890], [0.098, 0.0405, 0.005, 0.2890], [0.101, 0.0435, 0.006, 0.2860]], false, false),
		steel, Vector3(0, 0.0600, 0), d)
	# The pull is a pressed cup, open underneath for the fingers.
	var rows: Array[PackedVector3Array] = []
	for p: Vector2 in [Vector2(0.036, 0), Vector2(0.0345, 0.010), Vector2(0.0315, 0.0165), Vector2(0.0265, 0.0200), Vector2(0.0200, 0.0215), Vector2(0.0100, 0.0220), Vector2(0.0075, 0.0200)]:
		var row := PackedVector3Array()
		for k: float in [-1.0, -0.985, -0.95, -0.9, -0.85, -0.5, 0.0, 0.5, 0.85, 0.9, 0.95, 0.985, 1.0]:
			var deep := sqrt(maxf(0.0, 1.0 - pow(maxf(0.0, (absf(k) - 0.85) / 0.15), 2.0)))
			row.append(Vector3(k * 0.049, p.x - 0.004 * (1.0 - deep), 0.2858 + p.y * deep))
		rows.append(row)
	_ws._mesh(Shapes.grid(rows), _ws._mat(Color("a4a7a6"), 0.3), Vector3.ZERO, d)
	_ws._box(Vector3(0.094, 0.024, 0.001), Vector3(0, 0.010, 0.2866), _ws._mat(Color("2b2c28")), d, 0.0)
	# The thumb latch, in its slot.
	_ws._box(Vector3(0.026, 0.017, 0.002), Vector3(0.082, 0.020, 0.2838), _ws._mat(Color("2b2c28")), d, 0.0005)
	_ws._box(Vector3(0.014, 0.012, 0.009), Vector3(0.079, 0.020, 0.2870), steel, d, 0.002)


## The cards for the drawers, a postcard and the inventory tag.
static func _draw_sheet(c: Control) -> void:
	var font := c.get_theme_default_font()
	var ink := Color("35322a")
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Workshop.PAPER)
	for i in 4:
		c.draw_string(font, Vector2(i * 160, 36), ["1978-83", "1984-88", "1989-92", "1993-"][i], HORIZONTAL_ALIGNMENT_CENTER, 160, 32, ink)
	c.draw_rect(Rect2(460, 60, 120, 44), Color("b9bab2"))
	c.draw_rect(Rect2(463, 63, 114, 38), ink, false, 1.5)
	c.draw_string(font, Vector2(460, 78), "PROPERTY R.R.O.", HORIZONTAL_ALIGNMENT_CENTER, 120, 12, ink)
	c.draw_string(font, Vector2(460, 98), "00417", HORIZONTAL_ALIGNMENT_CENTER, 120, 18, ink)

	# The postcard: a dish on a hill, at dusk.
	c.draw_rect(Rect2(260, 60, 180, 126), Color("e2dfd0"))
	for i in 11:
		c.draw_rect(Rect2(267, 67 + i * 8, 166, 8), Color("34506e").lerp(Color("c9926a"), i / 10.0))
	c.draw_colored_polygon(PackedVector2Array([Vector2(267, 158), Vector2(310, 144), Vector2(370, 140), Vector2(433, 152), Vector2(433, 179), Vector2(267, 179)]), Color("3e4f3a"))
	c.draw_line(Vector2(352, 144), Vector2(352, 118), Workshop.PAPER, 5.0)
	c.draw_set_transform(Vector2(352, 113), -0.6)
	c.draw_colored_polygon(PackedVector2Array([Vector2(-30, -8), Vector2(30, -8), Vector2(20, 6), Vector2(8, 11), Vector2(-8, 11), Vector2(-20, 6)]), Workshop.PAPER)
	c.draw_line(Vector2(0, -8), Vector2(0, -26), Workshop.PAPER, 2.0)
	c.draw_set_transform(Vector2.ZERO)
