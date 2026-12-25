class_name ExitSign
extends RefCounted
## The fire exit sign, always lit from inside. n is at its middle, on the wall. It can be
## built in more than one place, and has the same face in all of them.

const SHEET := Vector2i(760, 300)

var face: StandardMaterial3D
var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	if not face:
		face = _ws._drawn(SHEET, _draw_sheet.bind(_ws), false)
	_ws._box(Vector3(0.40, 0.17, 0.040), Vector3(0, 0, 0.020), _ws._mat(Color("d5d3c6"), 0.5), n, 0.005)
	_ws._mesh(Shapes.sheet(Vector2(0.38, 0.15), Rect2(0, 0, 1, 1), _ws._level, 1), face, Vector3(0, 0, 0.0405), n)


## A person running out through a doorway, and an arrow down at the door below. They are
## white on green, and green where they are in the white doorway.
static func _draw_sheet(c: Control, ws: Workshop) -> void:
	var green := Color("00864f")
	var white := Color("f1f7ee")
	c.draw_rect(Rect2(Vector2.ZERO, c.size), green)
	var doorway := Rect2(232, 32, 150, 236)
	c.draw_rect(doorway, white)
	var body: Array[PackedVector2Array] = [ws._oval(Vector2(281, 72), Vector2(21, 21))]
	# The trunk, the arms and the legs: how thick they are, and their joints.
	for limb: Array in [
		[21.0, Vector2(259, 116), Vector2(232, 166)],
		[9.5, Vector2(262, 108), Vector2(296, 142), Vector2(332, 124)],
		[9.5, Vector2(254, 106), Vector2(204, 102), Vector2(180, 142)],
		[13.0, Vector2(238, 172), Vector2(290, 194), Vector2(280, 254)],
		[13.0, Vector2(228, 172), Vector2(202, 226), Vector2(136, 232)],
	]:
		body.append_array(Geometry2D.offset_polyline(PackedVector2Array(limb.slice(1)), limb[0], Geometry2D.JOIN_ROUND, Geometry2D.END_ROUND))
	var opening := PackedVector2Array([doorway.position, Vector2(doorway.end.x, doorway.position.y), doorway.end, Vector2(doorway.position.x, doorway.end.y)])
	for part in body:
		c.draw_colored_polygon(part, white)
	for part in body:
		for inside in Geometry2D.intersect_polygons(part, opening):
			c.draw_colored_polygon(inside, green)
	c.draw_rect(Rect2(545, 48, 50, 120), white)
	c.draw_colored_polygon(PackedVector2Array([Vector2(480, 146), Vector2(570, 252), Vector2(660, 146)]), white)
