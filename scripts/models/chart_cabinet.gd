class_name ChartCabinet
extends RefCounted
## The cabinet for charts that lie flat: wide, shallow drawers, one for each chart. They are nodes of their
## own, and come out along z. The wall is at z = 0.

const SIZE := FloorPlan.CABINET.size
const STEP := 0.056  ## From one drawer to the next.
const LABEL := Vector2(302, 60)  ## The label of a drawer, in pixels: 4 in a row.
const SHEET := Vector2i(1208, 240)

var drawers: Array[Node3D] = []  ## From the top down.
var _top := 0.12 + Charts.CHARTS.size() * STEP  ## Under the board on top.
var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var paper := _ws._drawn(SHEET, _draw_sheet.bind(_ws))
	var w := SIZE.x
	var d := SIZE.y
	var paint := _ws._mat(Color("7d8a80"), 0.5)
	var front := _ws._mat(Color("8d998d"), 0.5)
	var dark := _ws._mat(Color("26302c"))
	_ws._box(Vector3(w - 0.06, 0.10, d - 0.08), Vector3(0, 0.05, d * 0.5 - 0.02), dark, n, 0.0)
	# A steel case, dark inside.
	for s in [-1.0, 1.0]:
		_ws._box(Vector3(0.014, _top - 0.09, d - 0.02), Vector3(s * (w * 0.5 - 0.007), (_top + 0.09) * 0.5, d * 0.5 - 0.01), paint, n, 0.003)
		_ws._box(Vector3(0.002, _top - 0.12, d - 0.04), Vector3(s * (w * 0.5 - 0.0155), (_top + 0.10) * 0.5, d * 0.5 - 0.01), dark, n, 0.0)
	_ws._box(Vector3(w - 0.03, 0.014, d - 0.022), Vector3(0, 0.107, d * 0.5 - 0.012), paint, n, 0.0)
	_ws._box(Vector3(w - 0.03, _top - 0.10, 0.01), Vector3(0, (_top + 0.10) * 0.5, 0.01), dark, n, 0.0)
	_ws._box(Vector3(w + 0.03, 0.028, d + 0.02), Vector3(0, _top + 0.014, (d + 0.02) * 0.5), _ws._pine(n, Vector3.RIGHT), n, 0.006)
	for i in Charts.CHARTS.size():
		var y := _height(i)
		var drawer := Node3D.new()
		n.add_child(drawer)
		_ws._moving.append(drawer)
		drawers.append(drawer)
		var z := d - 0.012
		_ws._box(Vector3(w - 0.036, STEP - 0.007, 0.018), Vector3(0, y, z), front, drawer, 0.003)
		var floor_y := y - STEP * 0.5 + 0.009
		_ws._box(Vector3(w - 0.05, 0.004, d - 0.04), Vector3(0, floor_y, d * 0.5 - 0.005), paint, drawer, 0.0)
		for s in [-1.0, 1.0]:
			_ws._box(Vector3(0.006, 0.034, d - 0.04), Vector3(s * (w * 0.5 - 0.027), floor_y + 0.017, d * 0.5 - 0.005), front, drawer, 0.0)
			_ws._mesh(_ws._cup_pull(), _ws._mat(Color("85867f"), 0.25), Vector3(s * 0.42, y - 0.012, z + 0.009), drawer)
		_ws._box(Vector3(0.196, 0.042, 0.004), Vector3(0, y, z + 0.010), _ws._mat(Color("b4b8ba"), 0.25), drawer, 0.0015)
		_ws._mesh(Shapes.sheet(Vector2(0.186, 0.0370), _ws._portion(Rect2(Vector2(i % 4, i / 4) * LABEL, LABEL), SHEET), _ws._level, 1),
			paper, Vector3(0, y, z + 0.0126), drawer)
	# Two weights to hold a chart down, and a magnifier.
	for p in [Vector3(-0.22, _top + 0.028, 0.16), Vector3(0.52, _top + 0.028, 0.92)]:
		_ws._mesh(Shapes.lathe([[0.026, 0.0], [0.028, 0.004], [0.028, 0.030], [0.024, 0.034], [0.008, 0.036], [0.008, 0.048], [0.0, 0.050]], 22), _ws._mat(Color("a08a52"), 0.3), p, n)
	var flat := Node3D.new()
	n.add_child(flat)
	flat.position = Vector3(-0.49, _top + 0.029, 0.60)
	flat.rotation.x = -PI * 0.5
	var ring := []
	for i in 25:
		ring.append(Vector3(cos(i * TAU / 24.0) * 0.042, sin(i * TAU / 24.0) * 0.042, 0.010))
	_ws._mesh(Shapes.tube(ring, 0.005, 1, 7), _ws._mat(Workshop.BLACK, 0.4), Vector3.ZERO, flat)
	_ws._rod(Vector3(0, -0.045, 0.009), Vector3(-0.005, -0.16, 0.009), 0.008, _ws._mat(Workshop.BLACK, 0.4), flat)
	_ws._quad(Vector2(w + 0.18, d + 0.18), Vector3(0, 0.0042, d * 0.5), _ws._blob, n).rotation.x = -PI * 0.5


## The middle of the front of a drawer: how high it is.
func _height(drawer: int) -> float:
	return _top - 0.004 - (drawer + 0.5) * STEP


## The front of a drawer, when it is shut.
func front_of(drawer: int) -> AABB:
	return AABB(Vector3(-SIZE.x * 0.5, _height(drawer) - STEP * 0.5, SIZE.y - 0.003), Vector3(SIZE.x, STEP, 0.003))


## Where the middle of a chart is, in a drawer
func inside(drawer: int) -> Vector3:
	return Vector3(0, _height(drawer) - STEP * 0.5 + 0.012, SIZE.y * 0.5 + 0.005)


## and on top, between the weights.
func on_top() -> Vector3:
	return Vector3(0.14, _top + 0.029, 0.57)


static func _draw_sheet(c: Control, ws: Workshop) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color("e0dcc8"))
	var ink := Color("2a2f33")
	for i in Charts.CHARTS.size():
		var at := Vector2(i % 4, i / 4) * LABEL
		ws._centred(c, Charts.title(i), at.y + 41, LABEL.x, 32, ink, at.x)
