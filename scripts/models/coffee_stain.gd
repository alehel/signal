class_name CoffeeStain
extends RefCounted
## A ring from a mug that is still a little wet: darkest at its rim, and not quite closed.

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var uvs := PackedVector2Array()
	var steps := 48
	for i in steps:
		for lane in 3:
			for c: Vector2i in [Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(0, 0), Vector2i(1, 1), Vector2i(1, 0)]:
				var a := (i + c.x) % steps * TAU / steps
				var thick := 1.0 + 0.45 * sin(a * 2.0 + 0.6) + 0.2 * sin(a * 5.0)
				var r: float = 0.0325 + [-0.0070, -0.0014, 0.0006, 0.0024][lane + c.y] * thick
				verts.append(Vector3(cos(a) * r, 0, sin(a) * r))
				normals.append(Vector3.UP)
				var strength := clampf(0.62 + 0.35 * sin(a + 2.2) + 0.15 * sin(a * 3.0), 0.12, 1.0)
				colors.append(Color(1, 1, 1, [0.0, 0.42, 0.85, 0.0][lane + c.y] * strength))
				uvs.append(Vector2(0.5, 0.5))
	var stain := []
	stain.resize(Mesh.ARRAY_MAX)
	stain[Mesh.ARRAY_VERTEX] = verts
	stain[Mesh.ARRAY_NORMAL] = normals
	stain[Mesh.ARRAY_COLOR] = colors
	stain[Mesh.ARRAY_TEX_UV] = uvs
	_ws._mesh(stain, _ws._blob, Vector3(0, 0.0012, 0), n)
