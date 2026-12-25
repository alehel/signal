class_name BathMat
extends RefCounted
## A tufted mat with a woven border, and a corner that has curled up. It lies around its origin.

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var cotton := _ws._mat(Color("a3937a"))
	var size := Vector2(0.62, 0.42)
	var curl := func(p: Vector2) -> float:
		return 0.030 * pow(clampf(1.0 - p.distance_to(Vector2(-0.31, 0.21)) / 0.17, 0.0, 1.0), 1.6)
	# Under the tufts it is lower, so that it never shows between them. Lying flat, Y of the shape is away from you, towards the tray.
	var lie := func(v: Vector3) -> Vector3: return Vector3(v.x, v.y, v.z + curl.call(Vector2(v.x, -v.y)))
	_ws._mesh(Shapes.cushion(size, 0.045, [[0.15, 0.002], [0.10, 0.002], [0.055, 0.002], [0.042, 0.0055], [0.010, 0.0055], [0.004, 0.0065], [0.001, 0.0050], [0.0, 0.0030], [0.002, 0.0005]], lie), cotton, Vector3.ZERO, n).rotation.x = -PI * 0.5
	var dice := RandomNumberGenerator.new()
	dice.seed = 5
	var half := size * 0.5 - Vector2(0.040, 0.040)
	var cells := Vector2i(44, 28)
	var rows: Array[PackedVector3Array] = []
	for j in cells.y + 1:
		var row := PackedVector3Array()
		var y := (j * 2.0 / cells.y - 1.0) * half.y
		# Rounded corners.
		var deep := maxf(absf(y) - half.y + 0.03, 0.0)
		var reach := half.x - 0.03 + sqrt(0.03 * 0.03 - deep * deep)
		for i in cells.x + 1:
			var x := (i * 2.0 / cells.x - 1.0) * reach
			var rim := i == 0 or j == 0 or i == cells.x or j == cells.y
			# Cords of tufts, lying side by side.
			var p := Vector2(x, y)
			var high := 0.004
			if not rim:
				p += Vector2(dice.randf_range(-1, 1), dice.randf_range(-1, 1)) * 0.0022
				high = (0.0190 if i % 2 else 0.0160) if j % 2 else 0.0095
				high += dice.randf_range(-1, 1) * 0.0013
			row.append(Vector3(p.x, high + curl.call(p), p.y))
		rows.append(row)
	var field := Shapes.grid(rows, 0.9)
	var colors := PackedColorArray()
	for v: Vector3 in field[Mesh.ARRAY_VERTEX]:
		# Darker down between the tufts.
		var high: float = v.y - curl.call(Vector2(v.x, v.z))
		colors.append(Color("7d7060").lerp(Color("c0b091"), smoothstep(0.006, 0.020, high)))
	field[Mesh.ARRAY_COLOR] = colors
	_ws._mesh(field, _ws._mat(Color.WHITE), Vector3.ZERO, n)
