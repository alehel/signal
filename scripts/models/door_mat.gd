class_name DoorMat
extends RefCounted
## A mat to wipe your feet on: coir in a frame of aluminium, worn where people stand. It lies around its
## origin.

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	const SIZE := Vector2(0.90, 0.55)
	const RIM := 0.016
	_ws._quad(SIZE + Vector2(0.08, 0.08), Vector3(0, 0.0032, 0), _ws._blob, n).rotation.x = -PI * 0.5
	var rim := Node3D.new()
	n.add_child(rim)
	rim.rotation.x = -PI * 0.5
	var inner := SIZE - Vector2(RIM, RIM) * 2.0
	_ws._frame(inner, Vector3.ZERO, PackedVector2Array([Vector2(0.002, 0.0), Vector2(0.013, 0.0), Vector2(0.015, 0.0015), Vector2(0.015, 0.005), Vector2(0.004, RIM - 0.001), Vector2(0.0, RIM)]), _ws._mat(Color("b4b8ba"), 0.25), rim)

	var coir := _ws._grained(Color.WHITE, "speck", 5.0)
	coir.vertex_color_use_as_albedo = true
	coir.vertex_color_is_srgb = true
	# The pile stands a little above the frame, with a rounded edge and a stripe woven in along it.
	var half := inner * 0.5
	var steps := func(to: float, count: int) -> PackedFloat32Array:
		var places := PackedFloat32Array([0.0, 0.002, 0.006, 0.012, 0.040, 0.062])
		for i in range(1, count):
			places.append(lerpf(0.062, to * 2.0 - 0.062, float(i) / count))
		for i in 6:
			places.append(to * 2.0 - places[5 - i])
		return places
	var rows: Array[PackedVector3Array] = []
	for z: float in steps.call(half.y, 14):
		var row := PackedVector3Array()
		for x: float in steps.call(half.x, 24):
			var edge := minf(minf(x, inner.x - x), minf(z, inner.y - z))
			var round_off := 1.0 - minf(edge / 0.012, 1.0)
			row.append(Vector3(x - half.x, 0.019 - 0.008 * round_off * round_off, z - half.y))
		rows.append(row)
	var pile := Shapes.grid(rows, 0.5)
	var verts: PackedVector3Array = pile[Mesh.ARRAY_VERTEX]
	var colors := PackedColorArray()
	for i in verts.size():
		var first := i - i % 3
		var mid := (verts[first] + verts[first + 1] + verts[first + 2]) / 3.0
		var edge := minf(half.x - absf(mid.x), half.y - absf(mid.z))
		if edge > 0.040 and edge < 0.062:
			colors.append(Color("5a4c3a"))
			continue
		# Paler in the middle, where people stand.
		var worn := smoothstep(1.0, 0.1, Vector2(verts[i].x / 0.34, verts[i].z / 0.19).length())
		colors.append(Color("9c8762").lerp(Color("b5a684"), worn))
	pile[Mesh.ARRAY_COLOR] = colors
	_ws._mesh(pile, coir, Vector3.ZERO, n)
