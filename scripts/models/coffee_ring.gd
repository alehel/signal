class_name CoffeeRing
extends RefCounted
## The dry ring that a mug left: a thin line of dried coffee, broken in two places and darkest in one. It lies flat
## and is the same all the way across, or it would look like a dent.

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	const STEPS := 64
	var verts := PackedVector3Array()
	var colors := PackedColorArray()
	# How wide it is from one step to the next, down to nothing at the gaps.
	var wide := func(i: int) -> float:
		var a := i % STEPS * TAU / STEPS
		var gap := minf(absf(angle_difference(a, 0.9)) - 0.30, absf(angle_difference(a, 3.9)) - 0.12)
		return clampf(gap * 8.0, 0.0, 1.0) * (0.0024 + 0.0006 * sin(a * 3.0 + 1.0))
	for i in STEPS:
		if wide.call(i) + wide.call(i + 1) == 0.0:
			continue
		var tone := Color("6b4a2c").lerp(Color("452a16"), exp(-pow(angle_difference(i * TAU / STEPS, 2.3) / 0.5, 2.0)))
		for c: Vector2i in [Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(0, 0), Vector2i(1, 1), Vector2i(1, 0)]:
			var a := (i + c.x) * TAU / STEPS
			var r: float = 0.0325 + (c.y - 0.5) * wide.call(i + c.x)
			verts.append(Vector3(cos(a) * r, 0, sin(a) * r))
			colors.append(tone)
	var normals := PackedVector3Array()
	normals.resize(verts.size())
	normals.fill(Vector3.UP)
	var ring := []
	ring.resize(Mesh.ARRAY_MAX)
	ring[Mesh.ARRAY_VERTEX] = verts
	ring[Mesh.ARRAY_NORMAL] = normals
	ring[Mesh.ARRAY_COLOR] = colors
	_ws._mesh(ring, _ws._mat(Color.WHITE, 0.4), Vector3(0, 0.0016, 0), n)
