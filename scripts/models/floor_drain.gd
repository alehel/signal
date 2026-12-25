class_name FloorDrain
extends RefCounted
## A drain with a grating in a frame. There is no hole in the floor, so it stands a centimetre proud of it,
## and is painted dark inside.

const WIDE := 0.36

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var iron := _ws._mat(Color("5d625f"), 0.5)
	const EDGE := 0.030
	const HIGH := 0.010
	# The frame slopes down to the floor outside, and straight down into the hole.
	var ring := PackedVector2Array([Vector2(0.0, 0.0005), Vector2(-0.008, HIGH - 0.001), Vector2(-0.010, HIGH), Vector2(-EDGE + 0.002, HIGH), Vector2(-EDGE, HIGH - 0.002), Vector2(-EDGE, 0.0005)])
	for i in 4:
		var side := Node3D.new()
		n.add_child(side)
		side.rotation.y = i * PI * 0.5
		var bar := Shapes.moulding(ring, WIDE - EDGE * 2.0)
		# Its ends are cut at 45 degrees, so that the four meet in the corners.
		var verts: PackedVector3Array = bar[Mesh.ARRAY_VERTEX]
		for k in verts.size():
			verts[k].x += signf(verts[k].x) * (verts[k].z + EDGE)
		bar[Mesh.ARRAY_VERTEX] = verts
		_ws._mesh(bar, iron, Vector3(0, 0, WIDE * 0.5), side)
	# The sides of the shaft get a little light, and the bottom none.
	var inner := WIDE * 0.5 - EDGE
	var rows: Array[PackedVector3Array] = []
	var shades: Array[PackedColorArray] = []
	for z: float in [-1.0, -0.72, 0.72, 1.0]:
		var row := PackedVector3Array()
		var shade := PackedColorArray()
		for x: float in [-1.0, -0.72, 0.72, 1.0]:
			row.append(Vector3(x * inner, 0.0012, z * inner))
			shade.append(Color("0b0c0c") if absf(x) < 1.0 and absf(z) < 1.0 else Color("2b2e2c"))
		rows.append(row)
		shades.append(shade)
	_ws._mesh(Shapes.laid(rows, shades), _ws._mat(Color.WHITE, 0.9), Vector3.ZERO, n)
	# The grating: bars on edge, and two that tie them together lower down.
	const BARS := 9
	var step := (inner * 2.0 - 0.004) / BARS
	for i in BARS:
		_ws._box(Vector3(0.014, 0.0065, inner * 2.0 - 0.006), Vector3((i - (BARS - 1) * 0.5) * step, 0.0062, 0), iron, n, 0.0015)
	for z: float in [-0.5, 0.5]:
		_ws._box(Vector3(inner * 2.0 - 0.006, 0.003, 0.012), Vector3(0, 0.0045, z * inner), iron, n, 0.0)
