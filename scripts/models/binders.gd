class_name Binders
extends RefCounted
## A row of lever-arch files with a bookend. n is at the lower left edge of the first one.

const SHEET := Vector2i(640, 200)

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var sheet := _ws._drawn(SHEET, _draw_sheet)
	var spines := [Color("8c2f2a"), Color("2c4a66"), Color("c4bda4"), Color("2f5a45"), Color("2c4a66"), Color("a8802f"), Color("8c2f2a"), Color("2b2e33")]
	var wide := [0.064, 0.064, 0.048, 0.064, 0.066, 0.050, 0.064, 0.064]
	var tall := [0.292, 0.292, 0.286, 0.292, 0.297, 0.288, 0.292, 0.284]
	var pushed := [0.0, -0.004, 0.003, -0.001, 0.0, -0.010, 0.002, -0.003]
	var x := 0.0
	for i in spines.size():
		var b := Node3D.new()
		n.add_child(b)
		# The last one leans on its neighbour, standing on its lower left edge.
		var lean := 0.13 if i == 7 else 0.0
		x += sin(lean) * tall[i]
		b.position = Vector3(x, 0, pushed[i])
		b.rotation.z = lean
		_build_binder(Vector2(wide[i], tall[i]), spines[i], sheet, i, b)
		x += wide[i] + 0.0015

	# A steel bookend keeps the lot from sliding.
	x += 0.012
	var plate := _ws._mat(Color("3e4248"), 0.5)
	_ws._mesh(Shapes.loft([[0.092, 0.078, 0.014, 0.0008], [0.095, 0.081, 0.016, 0.0022], [0.109, 0.095, 0.022, 0.0022], [0.112, 0.098, 0.024, 0.0], [0.112, 0.098, 0.024, -0.0012]]), plate, Vector3(x, 0.049, 0.026), n).rotation.y = PI * 0.5
	_ws._box(Vector3(0.080, 0.002, 0.100), Vector3(x + 0.039, 0.001, 0.026), plate, n, 0.0008)


## A lever-arch file standing with its lower left edge at the origin.
func _build_binder(dims: Vector2, c: Color, sheet: StandardMaterial3D, i: int, b: Node3D) -> void:
	var cloth := _ws._mat(c, 0.6)
	var board := _ws._mat(c.lightened(0.06), 0.5)
	var steel := _ws._mat(Color("b4b8ba"), 0.25)
	var mid := Vector3(dims.x * 0.5, dims.y * 0.5, 0)
	# A rounded spine between two boards, and the pages behind it.
	_ws._mesh(Shapes.loft([[dims.x - 0.018, dims.y - 0.008, 0.003, 0.1180], [dims.x - 0.010, dims.y - 0.005, 0.003, 0.1160], [dims.x - 0.006, dims.y - 0.004, 0.003, 0.1120],
		[dims.x - 0.006, dims.y - 0.004, 0.003, 0.0900]], true, false), cloth, mid, b)
	for side in [-1.0, 1.0]:
		_ws._box(Vector3(0.0032, dims.y, 0.228), mid + Vector3(side * (dims.x * 0.5 - 0.0016), 0, -0.004), board, b, 0.0012)
		# Steel shoes, where the corners would wear.
		_ws._box(Vector3(0.0042, 0.0045, 0.022), Vector3(mid.x + side * (dims.x * 0.5 - 0.0019), 0.0022, 0.1000), steel, b, 0.001)
	_ws._box(Vector3(dims.x - 0.010, dims.y - 0.022, 0.190), mid + Vector3(0, -0.006, -0.018), _ws._mat(Workshop.PAPER), b, 0.0)
	# The card in its holder, and the ring to pull it out by.
	var card := Vector2(minf(0.044, dims.x - 0.018), 0.108)
	_ws._box(Vector3(card.x + 0.004, card.y + 0.004, 0.0014), Vector3(mid.x, dims.y * 0.655, 0.1181), _ws._mat(c.darkened(0.35), 0.4), b, 0.0004)
	_ws._facing(card, Vector3(mid.x, dims.y * 0.655, 0.1198), sheet, Rect2(i * 80, 0, 80, 196), SHEET, b)
	_ws._mesh(Shapes.lathe([[0.0145, -0.001], [0.0140, 0.0015], [0.0120, 0.0022], [0.0100, 0.0012], [0.0098, 0.0004]], 24), steel, Vector3(mid.x, 0.062, 0.1180), b).rotation.x = PI * 0.5
	_ws._mesh(Shapes.lathe([[0.0102, 0.0], [0.0, 0.0002]], 20), _ws._mat(Color("15161a")), Vector3(mid.x, 0.062, 0.1186), b).rotation.x = PI * 0.5


## The cards for the backs of the files.
static func _draw_sheet(c: Control) -> void:
	var font := c.get_theme_default_font()
	var ink := Color("35322a")
	var blue := Color("27345a")
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Workshop.PAPER)
	for i in 8:
		var at := Vector2(i * 80, 0)
		c.draw_rect(Rect2(at + Vector2(6, 8), Vector2(68, 34)), [Color("8c2f2a"), Color("2c4a66"), Color("6d6552")][[0, 1, 2, 2, 1, 2, 0, 2][i]])
		c.draw_string(font, at + Vector2(0, 32), "R.R.O.", HORIZONTAL_ALIGNMENT_CENTER, 80, 18, Workshop.PAPER)
		c.draw_string(font, at + Vector2(0, 88), ["SKY", "CAL", "RFI", "LOG", "HI", "OPS", "SKY", "MISC"][i], HORIZONTAL_ALIGNMENT_CENTER, 80, 32, ink)
		for k in 3:
			c.draw_line(at + Vector2(10, 122 + k * 26), at + Vector2(70, 122 + k * 26), Color("a5a28f"), 1.5)
		c.draw_string(font, at + Vector2(0, 118), ["A - F", "Dish 1", "1992", "Night", "21 cm", "Rota", "G - M", ""][i], HORIZONTAL_ALIGNMENT_CENTER, 80, 18, blue)
		c.draw_string(font, at + Vector2(0, 144), ["1991", "Dish 2", "1993", "1994", "", "1994", "1992", "??"][i], HORIZONTAL_ALIGNMENT_CENTER, 80, 18, blue)
