class_name ChartSpot
extends RefCounted
## Where the star chart belongs. It is empty: the wall has kept its colour behind it, and
## there is a note.

const SHEET := Vector2i(300, 228)

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var sheet := _ws._drawn(SHEET, _draw_sheet, true, 2)
	_ws._quad(Vector2(0.9, 1.0), Vector3(0, 0, 0.0008), _ws._mat(Color("c4c1a6")), n)
	var curl := func(_x: float, y: float) -> float:
		return 0.0015 + 0.006 * pow(0.5 - y * 0.5, 2.0)
	var note := _ws._mesh(Shapes.sheet(Vector2(0.21, 0.16), Rect2(0, 0, 1, 1), curl), sheet, Vector3(0.02, 0.10, 0), n)
	note.rotation.z = 0.05


static func _draw_sheet(c: Control) -> void:
	var d := c.size
	c.draw_rect(Rect2(Vector2.ZERO, d), Color("e0cc5a"))
	c.draw_rect(Rect2(0, 0, d.x, 26), Color(0, 0, 0, 0.05))
	for i in 4:
		Workshop.scrawl(c, ["charts are in", "the archive", "catalogue has", "the numbers"][i], Vector2(24, 70 + i * 44), 24.0, Workshop.PEN)
