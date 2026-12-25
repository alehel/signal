class_name TwinWindow
extends RefCounted
## The window behind the desk: two sashes with a post between them, a moulded casing and a sill. n is in the
## middle of the opening, on the face of the wall.

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var trim := _ws._mat(Color("6b6250"), 0.6)
	var paint := _ws._mat(Color("8b8370"), 0.5)
	var seal := _ws._mat(Color("2b2a26"), 0.6)
	var steel := _ws._mat(Color("b9b6a8"), 0.3)
	# The lining of the opening, and the post in the middle.
	for x in [-1.2, 1.2]:
		_ws._box(Vector3(0.022, 0.96, 0.12), Vector3(x, 0, -0.045), trim, n)
	_ws._box(Vector3(2.4, 0.022, 0.12), Vector3(0, 0.472, -0.045), trim, n)
	_ws._box(Vector3(0.03, 0.94, 0.09), Vector3(0, 0, -0.058), trim, n, 0.005)

	# Moulded casing on the wall: a bead by the opening, a hollow, and a raised back band.
	var casing := PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.008, 0.0)])
	casing.append_array(Shapes.arc(Vector2(0.008, 0.006), 0.006, -1.0, 1.0, 5))
	casing.append_array([Vector2(0.01, 0.014), Vector2(0.011, 0.03), Vector2(0.015, 0.044), Vector2(0.021, 0.052)])
	casing.append_array(Shapes.arc(Vector2(0.021, 0.056), 0.004, 0.0, 1.0, 3))
	casing.append_array([Vector2(0.023, 0.062), Vector2(0.023, 0.072), Vector2(0.019, 0.076), Vector2(0.0, 0.076)])
	_ws._mesh(Shapes.moulding(casing, 2.384, Vector2.ONE), trim, Vector3(0, 0.462, 0), n)
	for side in [-1.0, 1.0]:
		var jamb := _ws._mesh(Shapes.moulding(casing, 0.912, Vector2(0, 1) if side < 0 else Vector2(1, 0)), trim,
			Vector3(side * 1.192, 0.006, 0), n)
		jamb.rotation.z = -side * PI * 0.5

	# The sill, with a rounded nose, on a small moulding.
	var sill := PackedVector2Array([Vector2(-0.12, -0.03), Vector2(0.112, -0.03)])
	sill.append_array(Shapes.arc(Vector2(0.112, -0.015), 0.015, -1.0, 1.0, 8))
	sill.append(Vector2(-0.12, 0.0))
	_ws._mesh(Shapes.moulding(sill, 2.62), trim, Vector3(0, -0.45, 0.05), n)
	var apron := PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.013, 0.0), Vector2(0.017, 0.004), Vector2(0.017, 0.036), Vector2(0.013, 0.04)])
	apron.append_array(Shapes.arc(Vector2(0.033, 0.04), 0.02, 2.0, 1.0))
	apron.append(Vector2(0.033, 0.063))
	_ws._mesh(Shapes.moulding(apron, 2.54), trim, Vector3(0, -0.542, 0), n)

	# The panes are coloured per vertex, and see-through.
	var film := _ws._flat(Color.WHITE)
	film.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	# Two sashes: a rubber seal in the gap around each, and a sloping bead that holds the glass.
	var glass := Vector2(1.1, 0.87)
	var sash := PackedVector2Array([Vector2(0.0, 0.0125), Vector2(0.0, 0.031), Vector2(-0.002, 0.033), Vector2(-0.03, 0.033)])
	var bead := PackedVector2Array([Vector2(-0.03, 0.0), Vector2(-0.016, 0.0), Vector2(-0.0045, 0.009), Vector2(-0.0045, 0.0105)])
	var gap := PackedVector2Array([Vector2(-0.007, 0.009), Vector2(-0.007, 0.014)])
	for side in [-1.0, 1.0]:
		var at := Vector3(side * 0.6, 0, -0.03)
		_ws._frame(glass, at, sash, paint, n)
		_ws._frame(glass, at, bead, _ws._mat(Color("7c7564"), 0.5), n)
		_ws._frame(glass, at, gap, seal, n)
		_ws._frame(glass, at, PackedVector2Array([Vector2(-0.012, 0.032), Vector2(-0.012, 0.038)]), seal, n)
		# The glass: the room is reflected very faintly, more so towards one corner.
		var pane := _ws._quad(glass, at + Vector3(0, 0, -0.022), film, n)
		var sheen := PackedColorArray()
		for v: Vector3 in pane.arrays[Mesh.ARRAY_VERTEX]:
			var k := 0.5 + v.x / glass.x * 0.6 + v.y / glass.y * 0.4
			sheen.append(Color(0.62, 0.7, 0.66, 0.012 + 0.06 * k * k))
		pane.arrays[Mesh.ARRAY_COLOR] = sheen
		# A handle on the inner side of each, turned down: shut.
		var handle := at + Vector3(side * -0.5665, -0.02, 0)
		_ws._mesh(Shapes.loft([[0.018, 0.074, 0.008, 0.005], [0.02, 0.076, 0.009, 0.0035], [0.02, 0.076, 0.009, 0.0]], true, false), steel, handle, n)
		for y in [-0.029, 0.029]:
			_ws._cylinder(0.0028, 0.002, handle + Vector3(0, y, 0.005), _ws._mat(Color("8d8a7e"), 0.3), n, -1.0, 8).rotation.x = PI * 0.5
		_ws._mesh(Shapes.lathe([[0.0085, 0.0], [0.0085, 0.012], [0.0075, 0.02], [0.004, 0.022], [0.0, 0.022]], 16), steel, handle + Vector3(0, 0.004, 0.005), n).rotation.x = PI * 0.5
		_ws._mesh(Shapes.loft([[0.0085, 0.074, 0.0035, 0.027, -0.034], [0.0115, 0.077, 0.005, 0.025, -0.034], [0.0115, 0.077, 0.005, 0.019, -0.034], [0.009, 0.0745, 0.0038, 0.017, -0.034]]), steel, handle, n)
