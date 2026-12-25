class_name FireExtinguisher
extends RefCounted
## A dry powder extinguisher on its bracket, under a sign. n is at the middle of the bottle, on the wall.

const SHEET := Vector2i(328, 236)
const SIGN := Rect2(4, 4, 156, 210)
const LABEL := Rect2(168, 4, 156, 229)

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var sheet := _ws._drawn(SHEET, _draw_sheet.bind(_ws), true, 2)
	var red := _ws._mat(Color("862a20"), 0.3)
	var black := _ws._mat(Color("26282b"), 0.4)
	var metal := _ws._mat(Color("b4b8ba"), 0.3)
	var r := 0.064
	var z := 0.082
	# The bottle is turned a little, with its label towards the door.
	var bottle := Node3D.new()
	n.add_child(bottle)
	bottle.position.z = z
	bottle.rotation.y = 0.55
	_ws._mesh(Shapes.halo(Vector2(0.09, 0.44), 0.05, 0.8), _ws._blob, Vector3(0.0, -0.02, 0.0012), n)
	_ws._box(Vector3(0.04, 0.30, 0.006), Vector3(0, 0.0, 0.004), black, n)
	_ws._box(Vector3(0.040, 0.022, z), Vector3(0, -0.101, z * 0.5), black, n)
	_ws._mesh(Shapes.lathe([[0.0, -0.232], [0.058, -0.232], [0.0625, -0.226], [0.0625, -0.200], [r, -0.198]], 32), black, Vector3.ZERO, bottle)
	_ws._mesh(Shapes.lathe([[r, -0.200], [r, 0.150]], 32), red, Vector3.ZERO, bottle)
	var shoulder := [[0.019, 0.216], [0.020, 0.210], [0.030, 0.206], [0.044, 0.197], [0.055, 0.184], [0.0615, 0.168], [r, 0.151], [r, 0.150]]
	_ws._mesh(Shapes.loft(shoulder.map(func(q): return [q[0] * 1.98, q[0] * 1.98, q[0] * 0.94, q[1]]), false, false, true), red, Vector3.ZERO, bottle).rotation.x = -PI * 0.5
	# The strap that holds it, with a buckle.
	_ws._mesh(Shapes.lathe([[r, -0.111], [r + 0.0022, -0.110], [r + 0.0022, -0.092], [r, -0.091]], 28), black, Vector3.ZERO, bottle)
	_ws._box(Vector3(0.020, 0.024, 0.003), Vector3(-0.030, -0.101, 0.0595), metal, bottle).rotation.y = -0.46
	# The printed label follows the curve.
	var bend := func(x: float, _y: float) -> float:
		return sqrt(1.0 - x * x * 0.64) * (r + 0.0012)
	_ws._mesh(Shapes.sheet(Vector2(r * 1.6, 0.150), _ws._portion(LABEL, SHEET), bend, 10), sheet, Vector3(0, 0.045, 0.0), bottle)
	# Valve, pressure gauge, carrying handle and lever.
	_ws._mesh(Shapes.lathe([[0.017, 0.212], [0.017, 0.222], [0.0135, 0.224], [0.0135, 0.246], [0.0, 0.247]], 20), metal, Vector3.ZERO, bottle)
	_ws._box(Vector3(0.026, 0.024, 0.040), Vector3(0, 0.236, 0.0), metal, bottle, 0.004)
	_ws._mesh(Shapes.lathe([[0.0125, 0.0], [0.0130, 0.006], [0.0115, 0.008], [0.0, 0.008]], 20), metal, Vector3(0, 0.236, 0.019), bottle).rotation.x = PI * 0.5
	_ws._mesh(Shapes.lathe([[0.0100, 0.0084], [0.0, 0.0085]], 16), _ws._mat(Workshop.SIGN_WHITE), Vector3(0, 0.236, 0.019), bottle).rotation.x = PI * 0.5
	_ws._box(Vector3(0.0014, 0.008, 0.0008), Vector3(0.0015, 0.2385, 0.0282), _ws._mat(Color("2f6b45")), bottle, 0.0).rotation.z = -0.4
	var grip := [[0.017, 0.004, 0.0015, 0.050], [0.020, 0.006, 0.002, 0.044], [0.020, 0.006, 0.002, -0.030], [0.017, 0.005, 0.002, -0.036]]
	var handle := _ws._mesh(Shapes.loft(grip), black, Vector3(-0.040, 0.244, 0.0), bottle)
	handle.rotation = Vector3(0.10, -PI * 0.5, 0)
	var lever := _ws._mesh(Shapes.loft(grip), red, Vector3(-0.036, 0.270, 0.0), bottle)
	lever.rotation = Vector3(-0.22, -PI * 0.5, 0)
	_ws._box(Vector3(0.012, 0.030, 0.016), Vector3(0.004, 0.256, 0.0), black, bottle, 0.002)
	_ws._mesh(Shapes.tube([Vector3(0.012, 0.257, 0.010), Vector3(0.022, 0.248, 0.013), Vector3(0.014, 0.238, 0.013), Vector3(0.006, 0.247, 0.012), Vector3(0.012, 0.257, 0.010)], 0.0012, 4, 5),
		_ws._mat(Color("d0a02c"), 0.4), Vector3.ZERO, bottle)
	# The hose, clipped to the side.
	_ws._mesh(Shapes.tube([Vector3(0.010, 0.236, 0.0), Vector3(0.050, 0.232, 0.006), Vector3(0.083, 0.185, 0.012), Vector3(0.081, 0.08, 0.010), Vector3(0.077, -0.04, 0.008)], 0.0075, 5, 10),
		black, Vector3.ZERO, bottle)
	_ws._mesh(Shapes.lathe([[0.0, -0.110], [0.0125, -0.110], [0.0120, -0.090], [0.0090, -0.060], [0.0095, -0.036], [0.0, -0.034]], 16), black, Vector3(0.077, 0, 0.008), bottle)
	_ws._box(Vector3(0.020, 0.012, 0.022), Vector3(0.069, -0.02, 0.006), metal, bottle, 0.002)
	# The sign.
	_ws._mesh(Shapes.halo(Vector2(0.146, 0.196), 0.012, 0.7), _ws._blob, Vector3(0.002, 0.475, 0.0012), n)
	_ws._box(Vector3(0.15, 0.2, 0.003), Vector3(0, 0.48, 0.0015), _ws._mat(Workshop.SIGN_WHITE), n, 0.001)
	_ws._mesh(Shapes.sheet(Vector2(0.144, 0.194), _ws._portion(SIGN, SHEET), _ws._level, 1), sheet, Vector3(0, 0.48, 0.0042), n)


static func _draw_sheet(c: Control, ws: Workshop) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Workshop.SIGN_WHITE)
	c.draw_set_transform(SIGN.position)
	_draw_sign(c, ws, SIGN.size)
	c.draw_set_transform(LABEL.position)
	_draw_label(c, ws, LABEL.size)
	c.draw_set_transform(Vector2.ZERO)


static func _draw_sign(c: Control, ws: Workshop, d: Vector2) -> void:
	var red := Color("a8322a")
	c.draw_rect(Rect2(Vector2.ZERO, d), red)
	c.draw_rect(Rect2(6, 6, d.x - 12, d.y - 12), Workshop.SIGN_WHITE, false, 2.5)
	# A little extinguisher with flames beside it.
	c.draw_rect(Rect2(50, 58, 34, 76), Workshop.SIGN_WHITE)
	c.draw_circle(Vector2(67, 58), 17, Workshop.SIGN_WHITE, true, -1.0, true)
	c.draw_rect(Rect2(61, 32, 12, 12), Workshop.SIGN_WHITE)
	c.draw_line(Vector2(46, 28), Vector2(76, 34), Workshop.SIGN_WHITE, 6.0, true)
	c.draw_polyline(PackedVector2Array([Vector2(66, 38), Vector2(40, 42), Vector2(33, 60), Vector2(34, 96)]), Workshop.SIGN_WHITE, 5.0, true)
	c.draw_colored_polygon(PackedVector2Array([Vector2(112, 134), Vector2(97, 118), Vector2(100, 98), Vector2(110, 104), Vector2(114, 76), Vector2(126, 100),
		Vector2(131, 94), Vector2(133, 116), Vector2(125, 132)]), Workshop.SIGN_WHITE)
	ws._centred(c, "FIRE", 168, d.x, 32, Workshop.SIGN_WHITE)
	ws._centred(c, "EXTINGUISHER", 192, d.x, 17, Workshop.SIGN_WHITE)


static func _draw_label(c: Control, ws: Workshop, d: Vector2) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, d), Color("dcd8ca"))
	c.draw_rect(Rect2(0, 0, d.x, 52), Color("2f5d8a"))
	ws._centred(c, "POWDER", 36, d.x, 30, Color("e4e2d6"))
	for i in 3:
		c.draw_circle(Vector2(30, 80 + i * 36), 13, Color("a8322a"), true, -1.0, true)
		ws._centred(c, str(i + 1), 86 + i * 36, 26, 18, Color("e4e2d6"), 17)
		ws._write(c, ["Pull pin", "Aim low", "Squeeze"][i], Vector2(52, 86 + i * 36), 21, Workshop.PRINT)
	c.draw_rect(Rect2(0, 176, d.x, 53), Color("c5c0ae"))
	ws._centred(c, "A  B  C", 200, d.x, 22, Workshop.PRINT)
	ws._centred(c, "R.R.O.  06/94", 220, d.x, 14, Workshop.PRINT)
