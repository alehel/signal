class_name WireGate
extends RefCounted
## The gate to the dishes: steel bars with wire mesh between them, and a sign. n is at the foot of the post
## with the hinges, on the ground. The gate goes along +X from there, and swings with n.

const SHEET := Vector2i(640, 256)

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


## `long` is from post to post, and `rise` how much higher the ground is at the other one.
func build(n: Node3D, long: float, rise: float) -> void:
	var steel := _ws._mat(Color("8f999d"), 0.6)
	var wire := _ws._mat(Color("66717a"), 0.6)
	var from := Vector3(0.12, 0.0, 0)
	var to := Vector3(long - 0.12, rise, 0)
	for y in [0.14, 1.0, 1.86]:
		_ws._rod(from + Vector3(0, y, 0), to + Vector3(0, y, 0), 0.024, steel, n)
	for k in [0.0, 0.5, 1.0]:
		var foot := from.lerp(to, k)
		_ws._rod(foot + Vector3(0, 0.14, 0), foot + Vector3(0, 1.86, 0), 0.024, steel, n)
	wires(_ws, from, to, 1.82, wire, n)
	var prints := _ws._drawn(SHEET, _draw_sheet.bind(_ws))
	var plate := from.lerp(to, 0.5) + Vector3(0, 1.36, 0.032)
	_ws._box(Vector3(0.94, 0.39, 0.006), plate, steel, n, 0.002)
	_ws._mesh(Shapes.sheet(Vector2(0.92, 0.368), Rect2(0, 0, 1, 1), _ws._level, 1), prints, plate + Vector3(0, 0, 0.0036), n)


## Wire from one post to the next: thick ones along, and thin ones up. The fence has the same.
static func wires(ws: Workshop, a: Vector3, b: Vector3, high: float, wire: Material, parent: Node3D) -> void:
	for y: float in [0.10, 0.46, 0.82, 1.18, 1.54, high]:
		if y <= high:
			_thread(ws, a + Vector3(0, y, 0), b + Vector3(0, y, 0), 0.007, wire, parent)
	var count := roundi(a.distance_to(b) / 0.18)
	for i in range(1, count):
		var foot := a.lerp(b, float(i) / count)
		_thread(ws, foot + Vector3(0, 0.10, 0), foot + Vector3(0, high, 0), 0.0035, wire, parent)


## A wire with only three sides.
static func _thread(ws: Workshop, a: Vector3, b: Vector3, r: float, m: Material, parent: Node3D) -> void:
	var it := ws._cylinder(r, a.distance_to(b), (a + b) * 0.5, m, parent, -1.0, 3)
	it.quaternion = Quaternion(Vector3.UP, (b - a).normalized())


static func _draw_sheet(c: Control, ws: Workshop) -> void:
	var ink := Workshop.PRINT
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Workshop.SIGN_WHITE)
	c.draw_rect(Rect2(Vector2.ZERO, c.size).grow(-9), Color("a8322a"), false, 7.0)
	ws._centred(c, "DISHES 1, 2 AND 3", 82, SHEET.x, 48, ink)
	ws._centred(c, "They move without warning", 140, SHEET.x, 33, ink)
	ws._centred(c, "Keep the gate shut", 188, SHEET.x, 33, ink)
	ws._centred(c, "R.R.O.", 228, SHEET.x, 20, Color("a8322a"))
