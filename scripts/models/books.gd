class_name Books
extends RefCounted
## Three books in a pile, with their backs towards you.

const SHEET := Vector2i(960, 583)  ## Pixels in the sheet with what is printed on them.
const SPINES := [108.0, 64.0, 82.0]   ## How high the back of each book is in the sheet, in pixels.
const COVERS := [Color("4f5d38"), Color("70382f"), Color("2f465e")]

var _ws: Workshop
var _print: StandardMaterial3D  ## Shows SHEET.


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	_print = _ws._drawn(SHEET, _draw_sheet)
	_ws._quad(Vector2(0.27, 0.21), Vector3(0, 0.0010, 0), _ws._blob, n).rotation.x = -PI * 0.5
	var y := 0.0
	# [size, turn, shift]
	for b: Array in [[Vector3(0.214, 0.041, 0.150), 0.10, Vector3.ZERO], [Vector3(0.190, 0.021, 0.128), -0.05, Vector3(0.004, 0, 0.012)], [Vector3(0.202, 0.027, 0.138), 0.04, Vector3(-0.004, 0, 0.0)]]:
		var i := int(y > 0.0) + int(y > 0.05)
		var book := Node3D.new()
		n.add_child(book)
		book.position = b[2] + Vector3(0, y, 0)
		book.rotation.y = b[1]
		_volume(COVERS[i], b[0], Rect2(0, 3 + i * 114, 640, SPINES[i]), book)
		y += b[0].y + 0.0004
		if i == 2:
			_cover(b[0], book)


## A book lying down with its back towards you: boards that reach past the pages, and a round back with
## its title, which is the part of the print inside `cut`.
func _volume(c: Color, d: Vector3, cut: Rect2, book: Node3D) -> void:
	var cloth := _ws._mat(c)
	for y in [0.0014, d.y - 0.0014]:
		_ws._box(Vector3(d.x, 0.0028, d.z - 0.004), Vector3(0, y, -0.002), cloth, book, 0.0008)
	# The pages: hollow along the front edge, and round at the back where they are sewn in. Not all of
	# the sections were cut quite alike.
	var tall := d.y - 0.0056
	var level := func(k: float) -> float: return 0.0028 + tall * (1.0 - k)  # 0 at the top, 1 at the bottom
	var sewn := func(y: float) -> float:
		var k := y / d.y * 2.0 - 1.0
		return d.z * 0.5 - 0.0062 + 0.0075 * sqrt(1.0 - k * k * 0.92)
	var hollow := func(y: float) -> float:
		var k := (y - 0.0028) / tall * 2.0 - 1.0
		return -d.z * 0.5 + 0.0035 + 0.0045 * (1.0 - k * k)
	var uneven := func(y: float) -> float: return 0.00025 * sin(y * 2600.0) + 0.0002 * sin(y * 1100.0 + d.x * 90.0)
	var leaves := _ws._portion(Rect2(0, 353, 640, tall * 5600.0), SHEET)
	for s in [-1.0, 1.0]:
		var trimmed := func(p: Vector2) -> Vector3:
			var y: float = level.call(p.y)
			return Vector3(s * (d.x * 0.5 - 0.0040 + uneven.call(y)), y, lerpf(hollow.call(y), sewn.call(y), p.x if s < 0.0 else 1.0 - p.x))
		_ws._mesh(Shapes.printed(trimmed, Vector2i(6, 14), leaves), _print, Vector3.ZERO, book)
		# The band at the end of the back, over the threads.
		var band := []
		for i in 7:
			var y: float = level.call(0.04 + 0.92 * i / 6.0)
			band.append(Vector3(s * (d.x * 0.5 - 0.0040), y, sewn.call(y) - 0.0002))
		_ws._mesh(Shapes.tube(band, 0.0009, 1, 6), _ws._mat(Color("8c4a35")), Vector3.ZERO, book)
	var front := func(p: Vector2) -> Vector3:
		var y: float = level.call(p.y)
		return Vector3((0.5 - p.x) * (d.x - 0.0080), y, hollow.call(y) + 0.5 * uneven.call(y))
	_ws._mesh(Shapes.printed(front, Vector2i(1, 14), leaves), _print, Vector3.ZERO, book)
	var back := func(p: Vector2, out: float) -> Vector3:
		var k := p.y * 2.0 - 1.0
		return Vector3((p.x - 0.5) * d.x, d.y * (0.5 - k * 0.5), d.z * 0.5 - 0.004 + out + 0.0075 * sqrt(1.0 - k * k * 0.92))
	_ws._mesh(Shapes.printed(back.bind(0.0), Vector2i(1, 10), _ws._portion(cut, SHEET)), _print, Vector3.ZERO, book)
	# The inside of it, seen at the ends.
	_ws._mesh(Shapes.printed(func(p: Vector2) -> Vector3: return back.call(Vector2(1.0 - p.x, p.y), -0.0016), Vector2i(1, 10), Rect2()), cloth, Vector3.ZERO, book)
	_ws._box(Vector3(d.x - 0.002, 0.0006, 0.0018), Vector3(0, d.y, d.z * 0.5 - 0.0110), _ws._mat(c.darkened(0.35)), book, 0.0)


## The front of the book on top.
func _cover(d: Vector3, book: Node3D) -> void:
	# Its top is to the left, as it is the title on the back that you read.
	var place := func(p: Vector2) -> Vector3:
		return Vector3((p.y - 0.5) * (d.x - 0.004), d.y + 0.0010, d.z * 0.5 - 0.0150 - p.x * (d.z - 0.0170))
	_ws._mesh(Shapes.printed(place, Vector2i(1, 1), _ws._portion(Rect2(650, 3, 300, 480), SHEET)), _print, Vector3.ZERO, book)


## The backs, the front of the one on top, and the edges of the pages. Static, as it is drawn when this
## object is gone.
static func _draw_sheet(c: Control) -> void:
	var font := c.get_theme_default_font()
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color("a3987c"))
	# The backs of the books, 640 x 108 each, and the front of the one on top.
	var gold := Color("b99a5a")
	for i in 3:
		var y := 3.0 + i * 114.0
		c.draw_rect(Rect2(0, y - 3, 645, 114), COVERS[i])
		for x: float in [18, 30, 606, 618]:
			c.draw_line(Vector2(x, y), Vector2(x, y + 108), gold, 4.0)
		# Named as they are on the shelf at home, whatever language the game is in.
		var middle: float = y + SPINES[i] * 0.5
		c.draw_string(font, Vector2(50, middle + [11, 10, 11][i]), ["KRISTIN LAVRANSDATTER", "SULT", "PEER GYNT"][i], HORIZONTAL_ALIGNMENT_LEFT, 370, [28, 28, 32][i], gold)
		c.draw_string(font, Vector2(400, middle + 8), ["SIGRID UNDSET", "KNUT HAMSUN", "HENRIK IBSEN"][i], HORIZONTAL_ALIGNMENT_RIGHT, 192, 22, gold)
	c.draw_rect(Rect2(647, 0, 306, 486), COVERS[2])
	c.draw_rect(Rect2(666, 19, 268, 448), gold, false, 3.0)
	c.draw_string(font, Vector2(670, 105), "PEER GYNT", HORIZONTAL_ALIGNMENT_CENTER, 260, 44, gold)
	c.draw_line(Vector2(760, 129), Vector2(840, 129), gold, 3.0)
	c.draw_string(font, Vector2(670, 161), "ET DRAMATISK DIGT", HORIZONTAL_ALIGNMENT_CENTER, 260, 20, gold)
	# A star over a mountain.
	var ridge := PackedVector2Array([Vector2(700, 373), Vector2(765, 288), Vector2(790, 318), Vector2(825, 263), Vector2(900, 373)])
	c.draw_colored_polygon(ridge, COVERS[2].lerp(gold, 0.35))
	c.draw_polyline(ridge, gold, 4.0, true)
	c.draw_line(Vector2(700, 373), Vector2(900, 373), gold, 4.0)
	for a in 4:
		var ray := Vector2.from_angle(a * PI * 0.25) * (22.0 if a % 2 == 0 else 11.0)
		c.draw_line(Vector2(755, 243) - ray, Vector2(755, 243) + ray, gold, 3.0, true)
	c.draw_string(font, Vector2(680, 433), "HENRIK IBSEN", HORIZONTAL_ALIGNMENT_CENTER, 240, 26, gold)

	# The edges of the pages: thin lines, darker between the sections that are sewn together.
	var rng := RandomNumberGenerator.new()
	rng.seed = 1867
	c.draw_rect(Rect2(0, 347, 644, 236), Color("c0b594"))
	for i in 118:
		var y := 348.0 + i * 2.0
		var shade := rng.randf_range(0.02, 0.24) + (0.24 if i % 9 == 0 else 0.0)
		c.draw_line(Vector2(0, y), Vector2(644, y), Color(0.30, 0.22, 0.11, shade), 1.0)
	for i in 420:  # single leaves that stand out a little, or lie a little deeper
		var from := Vector2(rng.randf_range(-100, 600), 348.0 + rng.randi_range(0, 232))
		c.draw_line(from, Vector2(minf(from.x + rng.randf_range(60, 320), 644), from.y), Color(0.96, 0.90, 0.74, 0.30) if i % 2 else Color(0.28, 0.20, 0.10, 0.26), 1.0)
