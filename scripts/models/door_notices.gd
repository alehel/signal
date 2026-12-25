class_name DoorNotices
extends RefCounted
## What hangs beside the front door: a sign, and a list for whoever goes home last. The wall is at z = 0,
## and the floor at y = 0.

const PRINTS := Vector2i(640, 344)  ## The sheet for both, at 1600 pixels per metre.
const NOTICE := Rect2(4, 4, 384, 176)
const LIST := Rect2(396, 4, 240, 336)

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var prints := _ws._drawn(PRINTS, _draw_sheet.bind(_ws))
	_ws._mesh(Shapes.loft([[0.240, 0.110, 0.007, 0.004], [0.243, 0.113, 0.008, 0.003], [0.243, 0.113, 0.008, 0.0]], true, false), _ws._mat(Workshop.SIGN_WHITE, 0.5), Vector3(0, 1.62, 0), n)
	_ws._mesh(Shapes.sheet(Vector2(0.236, 0.106), _ws._portion(NOTICE.grow_individual(-4, -4, -4, -4), PRINTS), _ws._level, 1), prints, Vector3(0, 1.62, 0.0052), n)
	for s in [-1.0, 1.0]:
		_ws._countersunk(Vector3(s * 0.099, 1.62, 0.0054), n)
	# The list is taped up, and one corner has come loose.
	var curl := func(x: float, y: float) -> float:
		return 0.0015 + 0.020 * pow(maxf(0.0, (x - y) * 0.5 - 0.25) / 0.75, 2.0)
	var list := Vector3(-0.012, 1.40, 0.0)
	_ws._mesh(Shapes.sheet(Vector2(0.150, 0.210), _ws._portion(LIST, PRINTS), curl, 10), prints, list, n).rotation.z = 0.012
	for at: Vector3 in [Vector3(-0.070, 0.100, 0.72), Vector3(0.070, 0.101, -0.80), Vector3(-0.072, -0.100, -0.70)]:
		_ws._box(Vector3(0.040, 0.017, 0.0008), list + Vector3(at.x, at.y, 0.0028), _ws._mat(Color("b7ab84"), 0.5), n, 0.0).rotation.z = at.z


## Static, as it is drawn again when the language changes.
static func _draw_sheet(c: Control, ws: Workshop) -> void:
	var ink := Workshop.PRINT
	var red := Color("a8322a")
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Workshop.SIGN_WHITE)
	c.draw_rect(NOTICE.grow(-13), red, false, 5.0)
	ws._centred(c, "KEEP THIS", 79, NOTICE.size.x, 42, ink, NOTICE.position.x)
	ws._centred(c, "DOOR SHUT", 125, NOTICE.size.x, 42, ink, NOTICE.position.x)
	ws._centred(c, "R.R.O.", 152, NOTICE.size.x, 16, red, NOTICE.position.x)

	c.draw_rect(LIST, Workshop.PAPER)
	var left := LIST.position.x + 22
	ws._centred(c, "LAST ONE OUT", 46, LIST.size.x, 26, ink, LIST.position.x)
	c.draw_line(Vector2(left, 60), Vector2(LIST.end.x - 22, 60), ink, 2.5)
	for i in 5:
		var y := 100 + i * 36
		c.draw_rect(Rect2(left, y - 17, 17, 17), ink, false, 2.0)
		ws._write(c, ["Windows shut", "Coffee maker off", "Heaters down", "Lights off", "Door locked"][i], Vector2(left + 28, y), 20, ink)
	Workshop.scrawl(c, "not the computer!", Vector2(left + 4, 292), 13.5, Workshop.RED_PEN)
