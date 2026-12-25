class_name CoffeeFilters
extends RefCounted
## A box of paper filters, torn open along the top.

const SHEET := Vector2i(386, 344)
const PRINT := Rect2(4, 4, 378, 336)  ## What is printed, 4 pixels to a millimetre or so.

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var sheet := _ws._drawn(SHEET, _draw_sheet.bind(_ws))
	sheet.roughness = 0.5
	const W := 0.126
	const H := 0.112
	const D := 0.040
	var card := _ws._mat(Color("a08c68"))
	var brown := _ws._mat(Color("9a7448"))
	for side in [-1.0, 1.0]:
		_ws._box(Vector3(W, H, 0.0016), Vector3(0, H * 0.5, side * (D - 0.0016) * 0.5), card, n, 0.0)
		_ws._box(Vector3(0.0016, H, D), Vector3(side * (W - 0.0016) * 0.5, H * 0.5, 0), card, n, 0.0)
	_ws._facing(Vector2(W - 0.0006, H - 0.0006), Vector3(0, H * 0.5, D * 0.5 + 0.0006), sheet, PRINT, SHEET, n)
	_ws._box(Vector3(W - 0.004, 0.002, D - 0.004), Vector3(0, H - 0.020, 0), _ws._mat(Color("2c241a")), n, 0.0)
	# The lid stands up at the back, creased where it was folded.
	_ws._box(Vector3(W - 0.002, 0.030, 0.0014), Vector3(0, H + 0.0140, -D * 0.5 - 0.0040), _ws._mat(Color("c0b698")), n, 0.0).rotation.x = -0.30
	# Flat cones: straight up at the sides and round at the top, one pulled up further than the rest.
	for i in 5:
		var up: float = [0.004, 0.006, 0.014, 0.005, 0.002][i]
		var rows: Array[PackedVector3Array] = []
		for j in 2:
			var row := PackedVector3Array()
			for k in 11:
				var u := k / 5.0 - 1.0
				row.append(Vector3(u * (0.056 if j == 1 else 0.050), (H + up - 0.010 * u * u) if j == 1 else H - 0.022, -0.012 + i * 0.0062 + 0.0008 * sin(u * 5.0 + i)))
			rows.append(row)
		var leaf := Shapes.grid(rows, 0.2)
		_ws._mesh(_facing_front(leaf), brown if i % 2 else _ws._mat(Color("8d6a41")), Vector3.ZERO, n)
	_ws._quad(Vector2(0.20, 0.09), Vector3(0, 0.0010, 0), _ws._blob, n).rotation.x = -PI * 0.5


## Turns a sheet from a grid so that it is seen from the front, whichever way it was wound.
func _facing_front(sheet: Array) -> Array:
	var normals: PackedVector3Array = sheet[Mesh.ARRAY_NORMAL]
	if normals[0].z > 0.0:
		return sheet
	var verts: PackedVector3Array = sheet[Mesh.ARRAY_VERTEX]
	verts.reverse()
	for i in normals.size():
		normals[i] = -normals[i]
	normals.reverse()
	sheet[Mesh.ARRAY_VERTEX] = verts
	sheet[Mesh.ARRAY_NORMAL] = normals
	return sheet


static func _draw_sheet(c: Control, ws: Workshop) -> void:
	var d := PRINT.size
	c.draw_set_transform(PRINT.position)
	var cream := Color("cfc3a0")
	var orange := Color("b2622c")
	var brown := Color("4b2c1a")
	c.draw_rect(Rect2(Vector2.ZERO, d), cream)
	# Bands that bend, as there were on everything then.
	for i in 3:
		var c_: Color = [brown, orange, Color("c9963f")][i]
		var r := 250.0 - i * 26.0
		c.draw_arc(Vector2(d.x, d.y), r, PI, PI * 1.5, 40, c_, 26.0, true)
	c.draw_colored_polygon(PackedVector2Array([Vector2(208, 206), Vector2(238, 190), Vector2(288, 184), Vector2(338, 190), Vector2(366, 206), Vector2(318, 314), Vector2(258, 314)]), Color("9a7448"))
	c.draw_polyline(PackedVector2Array([Vector2(208, 206), Vector2(238, 218), Vector2(288, 223), Vector2(338, 218), Vector2(366, 206)]), brown, 3.0, true)
	c.draw_line(Vector2(268, 302), Vector2(310, 302), brown, 3.0)
	ws._write(c, "COFFEE FILTERS", Vector2(18, 44), 33, brown)
	ws._write(c, "Unbleached", Vector2(18, 72), 22, brown)
	ws._write(c, "1 x 4", Vector2(18, 276), 34, brown)
	ws._write(c, "40 pcs", Vector2(18, 312), 28, brown)
