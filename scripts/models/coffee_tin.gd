class_name CoffeeTin
extends RefCounted
## A tin of coffee, with a printed sleeve and a lid that is pressed into its rim.

const SHEET := Vector2i(636, 448)
const PRINT := Rect2(4, 4, 628, 440)  ## What is printed, 4 pixels to a millimetre or so.

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var sheet := _ws._drawn(SHEET, _draw_sheet.bind(_ws))
	sheet.roughness = 0.5
	var steel := _ws._mat(Color("a4a6a6"), 0.25)
	_ws._mesh(Shapes.turned([[0.0490, 0.0], [0.0512, 0.0008], [0.0512, 0.0030], [0.0496, 0.0042]], 36), steel, Vector3.ZERO, n)
	_ws._mesh(Shapes.turned([[0.0496, 0.1330], [0.0514, 0.1342], [0.0514, 0.1366], [0.0500, 0.1378], [0.0480, 0.1370], [0.0470, 0.1350]], 36), steel, Vector3.ZERO, n)
	# The sleeve shows the same picture on both sides, with its seam to the right.
	for half in 2:
		_ws._mesh(Shapes.printed(Shapes.around([[0.0500, 0.0], [0.0500, 0.2]], 1.36 + half * PI, PI, 0.0040, 0.1332), Vector2i(18, 1), _ws._portion(PRINT, SHEET)), sheet, Vector3.ZERO, n)
	_ws._mesh(Shapes.turned([[0.0472, 0.1345], [0.0472, 0.1420], [0.0460, 0.1432], [0.0425, 0.1432], [0.0412, 0.1410], [0.0, 0.1410]], 32), steel, Vector3.ZERO, n)
	_ws._quad(Vector2(0.17, 0.17), Vector3(0, 0.0010, 0), _ws._blob, n).rotation.x = -PI * 0.5


static func _draw_sheet(c: Control, ws: Workshop) -> void:
	var d := PRINT.size
	c.draw_set_transform(PRINT.position)
	var red := Color("8a2f26")
	var gold := Color("c9a860")
	var brown := Color("3a1c12")
	c.draw_rect(Rect2(Vector2.ZERO, d), red)
	for y in [0.0, d.y - 58.0]:
		c.draw_rect(Rect2(0, y, d.x, 58), brown)
		c.draw_rect(Rect2(0, y + (50.0 if y == 0.0 else 0.0), d.x, 8), gold)
		for i in 16:
			var x := (i + 0.5) * d.x / 16.0
			c.draw_colored_polygon(PackedVector2Array([Vector2(x - 11, y + 29), Vector2(x, y + 16), Vector2(x + 11, y + 29), Vector2(x, y + 42)]), gold)
	# An oval field with a steaming cup, over the word.
	for ring: Array in [[1.0, gold], [0.955, brown], [0.925, Color("d6c79c")]]:
		c.draw_set_transform(PRINT.position + d * 0.5, 0.0, Vector2(1.42, 1.0) * ring[0])
		c.draw_circle(Vector2.ZERO, 146, ring[1], true, -1.0, true)
	c.draw_set_transform(PRINT.position)
	var mid := d.x * 0.5
	c.draw_colored_polygon(PackedVector2Array([Vector2(mid - 40, 152), Vector2(mid + 40, 152), Vector2(mid + 34, 182), Vector2(mid + 20, 196), Vector2(mid - 20, 196), Vector2(mid - 34, 182)]), red)
	c.draw_arc(Vector2(mid + 40, 168), 13, -PI * 0.5, PI * 0.5, 12, red, 7.0, true)
	c.draw_rect(Rect2(mid - 54, 200, 108, 7), red)
	for x in [-20, 0, 20]:
		c.draw_polyline(PackedVector2Array([Vector2(mid + x, 142), Vector2(mid + x - 6, 132), Vector2(mid + x + 6, 118), Vector2(mid + x, 106)]), brown, 5.0, true)
	ws._centred(c, "COFFEE", 270, d.x, 70, brown)
	ws._centred(c, "FILTER GROUND  500 g", 306, d.x, 23, brown)
