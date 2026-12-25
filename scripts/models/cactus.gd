class_name Cactus
extends RefCounted
## A cactus in a terracotta pot, in flower.

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var clay := _ws._mat(Color("a65a3a"))
	_ws._mesh(Shapes.lathe([[0.04, 0.0], [0.05, 0.004], [0.053, 0.012], [0.051, 0.013], [0.048, 0.006], [0.0, 0.005]], 36), _ws._mat(Color("8f4c31")), Vector3.ZERO, n)
	_ws._mesh(Shapes.lathe([[0.03, 0.006], [0.031, 0.007], [0.0405, 0.051]], 36), clay, Vector3.ZERO, n)
	_ws._mesh(Shapes.lathe([[0.0405, 0.0505], [0.0455, 0.051], [0.0465, 0.053], [0.0475, 0.068], [0.0465, 0.0705], [0.044, 0.0705], [0.0425, 0.069], [0.041, 0.058]], 36), _ws._mat(Color("b06443")), Vector3.ZERO, n)
	_ws._mesh(Shapes.lathe([[0.042, 0.061], [0.024, 0.0645], [0.0, 0.066]], 24), _ws._mat(Color("3a2b20")), Vector3.ZERO, n)
	# Pebbles on the soil.
	var dice := RandomNumberGenerator.new()
	dice.seed = 9
	for i in 8:
		var a := i * 2.4
		var r := dice.randf_range(0.033, 0.0385)
		var stone := _ws._ball(dice.randf_range(0.0022, 0.0038), Vector3(cos(a) * r, 0.0635, sin(a) * r),
			_ws._mat([Color("8b8370"), Color("a99e82"), Color("6b6250")][i % 3]), n, 6)
		stone.scale.y = 0.7
	_ribbed(Vector3(-0.004, 0.06, -0.004), [[0.02, 0.0], [0.0265, 0.012], [0.0305, 0.034], [0.0315, 0.06], [0.0305, 0.086], [0.0265, 0.107], [0.0195, 0.122], [0.011, 0.13], [0.0, 0.131]], 11, 6, dice, n)
	_ribbed(Vector3(0.0265, 0.06, 0.012), [[0.007, 0.0], [0.0115, 0.006], [0.0135, 0.016], [0.0125, 0.026], [0.008, 0.034], [0.0, 0.037]], 8, 4, dice, n)
	# One flower, a little to the side of the crown.
	var bloom := Vector3(0.006, 0.187, 0.006)
	var out := Vector3(0.35, 1.0, 0.45).normalized()
	var side := out.cross(Vector3.RIGHT).normalized()
	for ring in [[11, 0.017, 0.75, Color("b0607a")], [8, 0.014, 0.35, Color("cc8a9a")]]:
		var petals := []
		for i in ring[0]:
			var way := side.rotated(out, i * TAU / ring[0] + ring[2])
			petals.append([bloom + way * 0.003, bloom + (way * ring[2] + out).normalized() * ring[1], 0.0034])
		_ws._mesh(Shapes.spikes(petals), _ws._mat(ring[3], 0.6), Vector3.ZERO, n)
	_ws._ball(0.0028, bloom + out * 0.007, _ws._mat(Color("d9b35a")), n, 8)


## The ribbed body of a cactus, from a list of [radius, height], with spines along the
## ribs. `detail` is the number of points round each rib.
func _ribbed(at: Vector3, profile: Array, ribs: int, detail: int, dice: RandomNumberGenerator, n: Node3D) -> void:
	var rows: Array[PackedVector3Array] = []
	var steps := profile.size() * 2 - 1
	for j in steps:
		# Rounded off between the given points.
		var k := j / 2.0
		var i := mini(int(k), profile.size() - 2)
		var p := func(q: int) -> Vector2:
			var point: Array = profile[clampi(q, 0, profile.size() - 1)]
			return Vector2(point[0], point[1])
		var ring: Vector2 = (p.call(i) as Vector2).cubic_interpolate(p.call(i + 1), p.call(i - 1), p.call(i + 2), k - i)
		var row := PackedVector3Array()
		for s in ribs * detail + 1:
			var a := s * TAU / (ribs * detail)
			var r := maxf(ring.x, 0.0) * (0.8 + 0.2 * sqrt(absf(cos(a * ribs * 0.5))))
			row.append(Vector3(cos(a) * r, ring.y, sin(a) * r))
		rows.append(row)
	var body := Shapes.grid(rows)
	# Darker down in the grooves.
	var colors := PackedColorArray()
	for v: Vector3 in body[Mesh.ARRAY_VERTEX]:
		var crest := sqrt(absf(cos(atan2(v.z, v.x) * ribs * 0.5)))
		colors.append(Color("2f5236").lerp(Color("6f9a5c"), crest * 0.85))
	body[Mesh.ARRAY_COLOR] = colors
	_ws._mesh(body, _ws._mat(Color.WHITE, 0.6), at, n)

	var tufts := []
	var spines := []
	for rib in ribs:
		var a := rib * TAU / ribs
		for j in range(1, rows.size() - 1):
			if (j + rib) % 2:
				continue
			var spot := rows[j][rib * detail]
			var slope := rows[j + 1][rib * detail] - rows[j - 1][rib * detail]
			var out := slope.cross(Vector3(-sin(a), 0, cos(a))).normalized()
			if out.dot(Vector3(cos(a), 0.2, sin(a))) < 0.0:
				out = -out
			tufts.append([spot - out * 0.0004, spot + out * 0.0014, 0.0013])
			for s in 5:
				var lean := Vector3(-sin(a), 0, cos(a)) * cos(s * TAU / 5.0) + slope.normalized() * sin(s * TAU / 5.0)
				spines.append([spot, spot + (out + lean * dice.randf_range(0.7, 1.2)).normalized() * dice.randf_range(0.006, 0.0095), 0.00042])
	_ws._mesh(Shapes.spikes(tufts), _ws._mat(Color("d9d2b4")), at, n)
	_ws._mesh(Shapes.spikes(spines), _ws._mat(Color("cdbb8c")), at, n)
