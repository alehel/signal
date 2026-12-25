class_name Manuals
extends RefCounted
## Two books with their spines towards you, and the computer's guide on top.

const SHEET := Vector2i(476, 580)  ## The cover of the guide, and below it the spines of the two books.
const BOOK_RED := Color("6f2f2b")
const BOOK_CREAM := Color("b3ab92")
const BOOK_BLUE := Color("2d4d68")

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var sheet := _ws._drawn(SHEET, _draw_sheet.bind(_ws))
	var paper := _ws._mat(Workshop.DESK_PAPER)
	var gap := _ws._mat(Workshop.DESK_PAPER.darkened(0.3))
	var y := 0.0008
	# [colour, thickness, turn, height of the book, depth, place of the spine on the sheet]
	for b in [[BOOK_RED, 0.036, 0.05, 0.236, 0.172, Rect2(2, 474, 472, 58)], [BOOK_CREAM, 0.023, -0.09, 0.226, 0.162, Rect2(2, 542, 472, 34)]]:
		var book := Node3D.new()
		n.add_child(book)
		book.position.y = y
		book.rotation.y = b[2]
		var cloth := _ws._mat(b[0])
		var t: float = b[1]
		for v in [0.0014, t - 0.0014]:
			_ws._box(Vector3(b[3], 0.0028, b[4]), Vector3(0, v, 0), cloth, book, 0.0008)
		# The pages stop short of the covers, and show as a bundle with fine lines in it.
		_ws._box(Vector3(b[3] - 0.008, t - 0.0056, b[4] - 0.008), Vector3(0, t * 0.5, 0), paper, book, 0.0)
		for i in 4:
			_ws._box(Vector3(b[3] - 0.0074, 0.0005, b[4] - 0.0074), Vector3(0, 0.0028 + (t - 0.0056) * (i + 1) / 5.0, 0), gap, book, 0.0)
		# A rounded spine, with the groove of the hinge behind it.
		_ws._mesh(Shapes.loft([[t * 0.72, b[3], 0.001, 0.0040], [t * 0.90, b[3], 0.001, 0.0026], [t, b[3], 0.001, 0.0], [t, b[3], 0.001, -0.0060], [t * 0.9, b[3], 0.001, -0.0062]], true, true, true),
			cloth, Vector3(0, t * 0.5, b[4] * 0.5), book).rotation.z = PI * 0.5
		_ws._box(Vector3(b[3] - 0.002, 0.0004, 0.0016), Vector3(0, t, b[4] * 0.5 - 0.0095), _ws._mat((b[0] as Color).darkened(0.35)), book, 0.0)
		var face := Node3D.new()
		book.add_child(face)
		face.position = Vector3(0, t * 0.5, b[4] * 0.5 + 0.0045)
		face.rotation.x = PI * 0.5
		_ws._sticker(Vector2(b[3] - 0.004, t * 0.68), Vector3.ZERO, sheet, b[5], face, SHEET)
		y += t + 0.0004
	# A strip of paper marks a page in the middle book.
	_ws._box(Vector3(0.014, 0.0006, 0.05), Vector3(0.127, y - 0.012, -0.03), _ws._mat(Color("b98a3c")), n, 0.0).rotation = Vector3(0, PI * 0.5 - 0.09, 0.1)

	# The guide: a paperback, with its cover up. One corner has been bent by use.
	var guide := Node3D.new()
	n.add_child(guide)
	guide.position.y = y
	guide.rotation.y = 0.10
	var d := Vector3(0.172, 0.021, 0.222)
	var blue := _ws._mat(BOOK_BLUE)
	_ws._box(Vector3(d.x, 0.0010, d.z), Vector3(0, 0.0005, 0), blue, guide, 0.0)
	_ws._box(Vector3(d.x - 0.002, d.y - 0.0026, d.z - 0.0016), Vector3(0.0006, d.y * 0.5, 0), paper, guide, 0.0)
	for i in 5:
		_ws._box(Vector3(d.x - 0.0016, 0.0005, d.z - 0.0010), Vector3(0.0006, 0.003 + i * 0.0036, 0), gap, guide, 0.0)
	_ws._box(Vector3(0.0014, d.y, d.z), Vector3(-d.x * 0.5, d.y * 0.5, 0), blue, guide, 0.0004)
	var cover := func(p: Vector2) -> Vector3:
		var curl := maxf(0.0, p.x + p.y - 1.62)
		return Vector3((p.x - 0.5) * d.x, d.y + 0.0004 + curl * curl * 0.085 + 0.0012 * p.x * p.x, (p.y - 0.5) * d.z)
	_ws._mesh(Shapes.printed(cover, Vector2i(10, 12), _ws._portion(Rect2(0, 0, 360, 464), SHEET)), sheet, Vector3.ZERO, guide)
	var inside := func(p: Vector2) -> Vector3:
		return cover.call(Vector2(1.0 - p.x, p.y)) - Vector3(0, 0.0008, 0)
	_ws._mesh(Shapes.printed(inside, Vector2i(10, 12), Rect2()), paper, Vector3.ZERO, guide)
	# Flags stuck to pages worth finding again.
	for i in 3:
		_ws._box(Vector3(0.012, 0.0004, 0.008), Vector3(d.x * 0.5 + 0.003, d.y - 0.004 - i * 0.003, -0.07 + i * 0.021), _ws._mat([Color("c9b154"), Color("b5604a"), Color("6f9a72")][i]), guide, 0.0)
	_ws._quad(Vector2(0.38, 0.33), Vector3(0, 0.0012, 0), _ws._blob, n).rotation.x = -PI * 0.5


static func _draw_sheet(c: Control, ws: Workshop) -> void:
	var font := c.get_theme_default_font()
	_draw_guide(c, ws)
	c.draw_rect(Rect2(0, 472, 476, 62), BOOK_RED)
	var gold := Color("c0a263")
	for x in [20, 28, 446, 454]:
		c.draw_line(Vector2(x, 474), Vector2(x, 532), gold, 2.5)
	c.draw_string(font, Vector2(44, 515), "ATLAS OF RADIO SOURCES", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, gold)
	c.draw_string(font, Vector2(44, 514), "II", HORIZONTAL_ALIGNMENT_RIGHT, 388, 24, gold)
	c.draw_rect(Rect2(0, 538, 476, 42), BOOK_CREAM)
	c.draw_rect(Rect2(2, 538, 54, 42), Color("4c6b58"))
	c.draw_string(font, Vector2(2, 566), "R.R.O.", HORIZONTAL_ALIGNMENT_CENTER, 54, 17, BOOK_CREAM)
	ws._write(c, "RECEIVER HANDBOOK", Vector2(74, 569), 26, Color("3a4a40"))
	c.draw_string(font, Vector2(74, 568), "1991", HORIZONTAL_ALIGNMENT_RIGHT, 385, 21, Color("3a4a40"))


## The cover of the computer's guide, rubbed pale along its edges.
static func _draw_guide(c: Control, ws: Workshop) -> void:
	var font := c.get_theme_default_font()
	var pale := Color("c4c3b4")
	c.draw_rect(Rect2(Vector2.ZERO, Vector2(364, 468)), BOOK_BLUE)
	c.draw_rect(Rect2(Vector2(0, 300), Vector2(364, 96)), Color("3d6482"))
	c.draw_rect(Rect2(Vector2(30, 34), Vector2(40, 40)), pale)
	c.draw_string(font, Vector2(30, 66), "H", HORIZONTAL_ALIGNMENT_CENTER, 40, 34, BOOK_BLUE)
	ws._write(c, "HELION", Vector2(82, 68), 40, pale)
	ws._write(c, "Meridian", Vector2(30, 150), 54, pale)
	ws._write(c, "Operator's Guide", Vector2(31, 196), 32, Color("9fb2bd"))
	# A line drawing of the machine it is about.
	for r in [[190, 222, 112, 82], [202, 233, 88, 58], [168, 316, 156, 34], [252, 324, 60, 10]]:
		c.draw_rect(Rect2(Vector2(r[0], r[1]), Vector2(r[2], r[3])), pale, false, 2.5)
	c.draw_line(Vector2(226, 304), Vector2(226, 316), pale, 2.5)
	c.draw_line(Vector2(266, 304), Vector2(266, 316), pale, 2.5)
	ws._write(c, "Release 3", Vector2(31, 434), 22, Color("9fb2bd"))
	# The observatory's own sticker.
	c.draw_rect(Rect2(Vector2(28, 322), Vector2(116, 52)), Color("c4c0ae"))
	c.draw_string(font, Vector2(28, 348), "R.R.O.", HORIZONTAL_ALIGNMENT_CENTER, 116, 25, Color("2a2c30"))
	c.draw_string(font, Vector2(28, 367), "CONTROL ROOM", HORIZONTAL_ALIGNMENT_CENTER, 116, 13, Color("2a2c30"))
	var worn := Color(0.62, 0.66, 0.66, 0.55)
	c.draw_line(Vector2(358, 0), Vector2(358, 464), worn, 2.0)
	c.draw_line(Vector2(0, 462), Vector2(360, 462), worn, 2.5)
	c.draw_line(Vector2(360, 396), Vector2(292, 464), worn, 2.0, true)
	c.draw_line(Vector2(12, 0), Vector2(12, 464), BOOK_BLUE.darkened(0.3), 2.0)
