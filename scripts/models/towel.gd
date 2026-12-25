class_name Towel
extends RefCounted
## A towel, folded double and hung over a rail, a little unevenly. The wall is at z = 0, and the rail at
## y = 0.

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	const RAIL := Vector3(0, 0, 0.066)
	_ws._chrome(Shapes.rounded_bar(RAIL + Vector3(-0.236, 0, 0), RAIL + Vector3(0.236, 0, 0), 0.0085, 16), Vector3.ZERO, n)
	for s in [-1.0, 1.0]:
		_ws._chrome(Shapes.turned([[0.024, 0.0], [0.0235, 0.005], [0.019, 0.008], [0.011, 0.011], [0.0095, 0.016], [0.0095, 0.052], [0.0135, 0.056]], 18), Vector3(s * 0.236, RAIL.y, 0.001), n, Basis(Vector3.RIGHT, PI * 0.5))
		_ws._chrome(Shapes.turned([[0.0, -0.0155], [0.010, -0.0150], [0.0140, -0.011], [0.0150, -0.006], [0.0150, 0.006], [0.0140, 0.011], [0.010, 0.0150], [0.0, 0.0155]], 18), RAIL + Vector3(s * 0.236, 0, 0), n, Basis(Vector3.BACK, PI * 0.5))
	_ws._mesh(Shapes.halo(Vector2(0.29, 0.46), 0.05, 0.5), _ws._blob, Vector3(-0.005, -0.25, 0.0012), n)

	var plain := Color("b7764f")
	var pale := Color("d8c39a")
	var deep := Color("7c4632")
	# From the hem in front, over the rail, to the hem behind: how far down as a part of the
	# length, the thickness, and the colour from there on. The woven bands are thinner than the pile.
	var rows := [[1.0, 0.55, plain], [0.996, 0.95, plain], [0.985, 1.05, plain], [0.966, 1.0, plain], [0.962, 0.90, plain], [0.956, 1.0, plain], [0.93, 1.0, plain], [0.895, 1.0, plain],
		[0.892, 0.88, deep], [0.876, 0.88, plain], [0.873, 1.0, plain], [0.857, 1.0, plain], [0.854, 0.88, pale], [0.820, 0.88, pale], [0.786, 0.88, plain], [0.783, 1.0, plain], [0.767, 1.0, plain], [0.764, 0.88, deep], [0.748, 0.88, plain], [0.745, 1.0, plain]]
	for f in [0.66, 0.55, 0.44, 0.33, 0.22, 0.11, 0.03]:
		rows.append([f, 1.0, plain])
	var over := rows.size()  # the bend over the rail
	for i in 7:
		rows.append([i / 6.0, 1.0, plain])
	for f in [0.05, 0.25, 0.50, 0.75, 0.95, 0.995]:
		rows.append([f, 1.0, plain])
	rows.append([1.0, 0.55, plain])

	const THICK := 0.0060  # half of it
	const BEND := 0.0190  # from the middle of the rail to the middle of the cloth
	const ACROSS := 24
	var rings: Array[PackedVector3Array] = []
	var tints: Array[Color] = []
	for k in rows.size():
		var f: float = rows[k][0]
		var thick: float = THICK * rows[k][1]
		var front := k < over
		var back := k > over + 6
		var ring := PackedVector3Array()
		# Along the front, round the fold at one side, back along the inside, and past the two
		# loose edges at the other.
		var way := []
		for i in ACROSS + 1:
			way.append(Vector2(1.0 - i * 2.0 / ACROSS, 1.0))
		way.append_array([Vector2(-1.012, 0.75), Vector2(-1.008, 0.35), Vector2(-0.985, 0.0), Vector2(-1.008, -0.35), Vector2(-1.012, -0.75)])
		for i in ACROSS + 1:
			way.append(Vector2(-1.0 + i * 2.0 / ACROSS, -1.0))
		way.append_array([Vector2(1.018, -0.8), Vector2(1.030, -0.3), Vector2(1.030, 0.3), Vector2(1.018, 0.8)])
		way.reverse()
		for q: Vector2 in way:
			var down := f if front or back else 0.0
			# Gathered a little on the n, and a little askew below it.
			var x := q.x * 0.168 * (1.0 - 0.035 * down) - 0.006 * down * (1.0 if front else -1.0)
			var fold := (sin(q.x * 7.4 + 0.9 + down * 0.4) + 0.35 * sin(q.x * 12.5 + 0.4 - down * 0.7)) * 0.0105 * smoothstep(0.0, 0.85, down)
			fold += 0.0012 * sin(q.x * 15.0) * (1.0 - down)
			var off := q.y * thick + fold
			if front:
				var drop := f * (0.555 + 0.014 * q.x + 0.004 * sin(q.x * 5.0))
				ring.append(RAIL + Vector3(x, -drop, BEND + off + 0.004 * down))
			elif back:
				ring.append(RAIL + Vector3(x, -f * (0.44 - 0.010 * q.x), -BEND - q.y * thick - fold * 0.7))
			else:
				ring.append(RAIL + Vector3(x, 0, 0) + Vector3(0, sin(f * PI), cos(f * PI)) * (BEND + off))
		rings.append(ring)
		tints.append(rows[k][2])
	var cloth := _ws._grained(Color.WHITE, "carpet", 5.0)
	cloth.vertex_color_use_as_albedo = true
	cloth.vertex_color_is_srgb = true
	_ws._mesh(Shapes.hull(rings, [], tints), cloth, Vector3.ZERO, n)
