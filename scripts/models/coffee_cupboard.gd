class_name CoffeeCupboard
extends RefCounted
## The cupboard for coffee: white laminate on chipboard, with a strip of teak along the edges of the top, and
## a dish cloth on one of its handles. The wall is at z = 0.

const TOP_AT := 0.86  ## The worktop, above the floor.
const LAMINATE := Color("8b8673")

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var w := 0.66
	var d := 0.42
	var paint := _ws._mat(Color("b5ab8d"), 0.5)
	var front := _ws._mat(Color("c4bb9f"), 0.5)
	var dark := _ws._mat(Color("201f1b"), 0.6)
	var steel := _ws._mat(Color("a4a6a6"), 0.25)
	var laminate := _ws._mat(LAMINATE, 0.4)
	var teak := _ws._mat(Color("7d5030"), 0.5)
	const UP := 0.085
	var high := TOP_AT - 0.034 - UP
	_ws._box(Vector3(w - 0.04, UP, d - 0.08), Vector3(0, UP * 0.5, (d - 0.08) * 0.5), dark, n, 0.0)
	_ws._box(Vector3(w, high, d - 0.032), Vector3(0, UP + high * 0.5, (d - 0.032) * 0.5), paint, n, 0.002)
	_ws._box(Vector3(w - 0.030, high - 0.030, 0.002), Vector3(0, UP + high * 0.5, d - 0.0320), dark, n, 0.0)
	_ws._quad(Vector2(w + 0.18, d + 0.20), Vector3(0, 0.0036, d * 0.5), _ws._blob, n).rotation.x = -PI * 0.5

	# The top, and a low splashback along the wall.
	_ws._box(Vector3(w + 0.012, 0.030, d + 0.014), Vector3(0, TOP_AT - 0.015, (d + 0.014) * 0.5), laminate, n, 0.001)
	_ws._box(Vector3(w + 0.020, 0.0275, 0.005), Vector3(0, TOP_AT - 0.0153, d + 0.0165), teak, n, 0.0012)
	for side in [-1.0, 1.0]:
		_ws._box(Vector3(0.005, 0.0275, d + 0.014), Vector3(side * (w + 0.016) * 0.5, TOP_AT - 0.0153, (d + 0.014) * 0.5), teak, n, 0.0012)
	_ws._box(Vector3(w + 0.012, 0.090, 0.012), Vector3(0, TOP_AT + 0.045, 0.006), laminate, n, 0.001)
	_ws._box(Vector3(w + 0.012, 0.006, 0.015), Vector3(0, TOP_AT + 0.093, 0.0075), teak, n, 0.0012)

	# Two doors on barrel hinges. The right one no longer shuts all the way.
	var wide := w * 0.5 - 0.0060
	for side in [-1.0, 1.0]:
		var hinge := Vector3(side * (w * 0.5 + 0.0020), 0, d - 0.0300)
		var door := Node3D.new()
		n.add_child(door)
		door.position = hinge
		door.rotation.y = 0.045 if side > 0.0 else 0.0
		_ws._mesh(Shapes.loft([[wide - 0.005, high - 0.011, 0.002, 0.0205], [wide, high - 0.006, 0.004, 0.0185], [wide, high - 0.006, 0.004, 0.0020]]), front,
			Vector3(-side * (wide * 0.5 + 0.0035), UP + high * 0.5, 0), door)
		for y in [0.17, 0.74]:
			for k in 3:
				_ws._cylinder(0.0045, 0.0150, Vector3(0, y + (k - 1) * 0.0160, 0.0040), steel, door, -1.0, 10)
			_ws._cylinder(0.0030, 0.0540, Vector3(0, y, 0.0040), steel, door, -1.0, 8)
		# The handle is a bow of steel on two feet.
		var bow := Vector3(-side * (wide - 0.085), 0.752, 0.0205)
		_ws._mesh(Shapes.tube([Vector3(-0.048, 0, 0), Vector3(-0.048, 0, 0.014), Vector3(-0.043, 0, 0.023), Vector3(-0.032, 0, 0.027), Vector3(0.032, 0, 0.027), Vector3(0.043, 0, 0.023),
			Vector3(0.048, 0, 0.014), Vector3(0.048, 0, 0)], 0.0045, 3, 8), steel, bow, door)
		for x in [-0.048, 0.048]:
			_ws._mesh(Shapes.lathe([[0.0085, 0.0], [0.0085, 0.0015], [0.0060, 0.0035], [0.0, 0.0035]], 14), steel, bow + Vector3(x, 0, 0), door).rotation.x = PI * 0.5
		if side < 0.0:
			_build_dish_cloth(bow + Vector3(-0.002, 0, 0.027), door)


## Checked cotton, folded over the bar of a handle at `at` and gathered there.
func _build_dish_cloth(at: Vector3, parent: Node3D) -> void:
	const COLS := 30
	# From behind the bar, over it, and down in front.
	var path := [Vector2(-0.0100, -0.135), Vector2(-0.0105, -0.070), Vector2(-0.0090, -0.012), Vector2(-0.0062, 0.0030), Vector2(0.0, 0.0066), Vector2(0.0062, 0.0030), Vector2(0.0095, -0.012)]
	for k in 17:
		path.append(Vector2(0.0110 + 0.0003 * k, -0.026 - k * 0.0145))
	var rows: Array[PackedVector3Array] = []
	for j in path.size():
		var row := PackedVector3Array()
		var hang := smoothstep(0.0, -0.20, path[j].y)
		for i in COLS + 1:
			var u := float(i) / COLS - 0.5
			var fold := (0.0010 + 0.0065 * hang) * sin(u * 19.0 + 0.8 + 0.9 * hang) + 0.0022 * hang * sin(u * 41.0)
			row.append(at + Vector3(u * lerpf(0.066, 0.138, pow(hang, 0.7)) - 0.006 * hang, path[j].y + 0.012 * hang * u, path[j].x + (fold if j > 4 else 0.0) + 0.004 * hang))
		rows.append(row)
	var cloth := Shapes.grid(rows, 0.2)
	# The checks are in the colours of the points, six to each square of the grid.
	var colors := PackedColorArray()
	for j in path.size() - 1:
		for i in COLS:
			var lines := int(i in [3, 4, 6, 23, 25, 26]) + int(j in [17, 18, 20, 3, 5])
			for v in 6:
				colors.append([Color("c9c5b4"), Color("5f7f94"), Color("35566e")][lines])
	cloth[Mesh.ARRAY_COLOR] = colors
	_ws._mesh(cloth, _ws._mat(Color.WHITE), Vector3.ZERO, parent)
