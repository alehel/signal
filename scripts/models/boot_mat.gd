class_name BootMat
extends RefCounted
## A rubber mat for wet boots: ribs, and an edge that keeps the water in. There is dried mud between the
## ribs. The wall is at z = 0.

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	const SIZE := Vector2(0.95, 0.32)
	const RIBS := 48
	const ALONG := 5
	var rubber := Color("303231")
	var mud := Color("5b4d3a")
	var damp := FastNoiseLite.new()
	damp.seed = 7
	damp.frequency = 14.0
	var pitch := (SIZE.x - 0.022) / RIBS
	var rows: Array[PackedVector3Array] = []
	var colors := PackedColorArray()
	# Each rib is a floor, a slope, a top and a slope.
	var lines := []
	for i in RIBS:
		for q: Array in [[0.0, 0.003], [0.38, 0.003], [0.38, 0.003], [0.50, 0.0070], [0.50, 0.0070], [0.88, 0.0070], [0.88, 0.0070], [1.0, 0.003]]:
			lines.append(Vector2((i + q[0]) * pitch - (SIZE.x - 0.022) * 0.5, q[1]))
	for j in ALONG + 1:
		var z := lerpf(0.011 - SIZE.y * 0.5, SIZE.y * 0.5 - 0.011, float(j) / ALONG)
		var row := PackedVector3Array()
		for p: Vector2 in lines:
			row.append(Vector3(p.x, p.y, z))
			# Mostly where the rubber boots stand, and in front of them.
			var near := exp(-pow((p.x + 0.24) / 0.17, 2.0) - pow((z - 0.07) / 0.13, 2.0))
			var much := clampf(near * 1.1 + damp.get_noise_2d(p.x, z) * 0.75 - 0.35, 0.0, 0.8)
			colors.append(rubber.lerp(mud, much * (1.0 if p.y < 0.005 else 0.35)))
		rows.append(row)
	var at := Vector3(0, 0, 0.19)
	_ws._mesh(Boots._skinned(rows, colors), _ws._mat(Color.WHITE), at, n)
	var rim := _ws._mesh(Shapes.loft([[SIZE.x - 0.030, SIZE.y - 0.030, 0.008, 0.002], [SIZE.x - 0.022, SIZE.y - 0.022, 0.011, 0.0075], [SIZE.x - 0.014, SIZE.y - 0.014, 0.015, 0.0115],
		[SIZE.x - 0.005, SIZE.y - 0.005, 0.0195, 0.0115], [SIZE.x, SIZE.y, 0.022, 0.0085], [SIZE.x, SIZE.y, 0.022, 0.0]], false, false), _ws._mat(rubber), at, n)
	rim.rotation.x = -PI * 0.5
	# A few crumbs that fell out of the treads.
	for q: Array in [[-0.335, 0.337, 0.0040], [-0.300, 0.330, 0.0028], [-0.125, 0.318, 0.0045], [-0.110, 0.300, 0.0026], [-0.215, 0.335, 0.0030], [-0.392, 0.240, 0.0036]]:
		_ws._ball(q[2], Vector3(q[0], 0.0080, q[1]), _ws._mat(mud), n, 6).scale = Vector3(1.0, 0.5, 0.75)
