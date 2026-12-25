class_name Curtains
extends RefCounted
## The curtains, drawn: at this hour there is nothing to see but the dark. The wall is at z = 0.

const ROD := Vector2(2.12, 0.085)  ## The curtain rod: how high, and how far from the wall.
const ROD_R := 0.011

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var brass := _ws._mat(Color("a98a4a"), 0.3)
	var trim := _ws._mat(Quarters.TRIM, 0.6)
	# What shows of the window past their edges: the casing, and the dark between.
	_ws._box(Vector3(1.32, 1.26, 0.004), Vector3(0, 1.43, 0.003), _ws._mat(Color("14181b"), 0.3), n, 0.0)
	var casing := PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.012, 0.0), Vector2(0.016, 0.004), Vector2(0.016, 0.012), Vector2(0.012, 0.018),
		Vector2(0.015, 0.046), Vector2(0.022, 0.054), Vector2(0.024, 0.060), Vector2(0.024, 0.072), Vector2(0.020, 0.076), Vector2(0.0, 0.076)])
	_ws._mesh(Shapes.moulding(casing, 1.31, Vector2.ONE), trim, Vector3(0, 2.000, 0), n)
	for s in [-1.0, 1.0]:
		_ws._mesh(Shapes.moulding(casing, 1.20, Vector2(0, 1) if s < 0.0 else Vector2(1, 0)), trim, Vector3(s * 0.655, 1.40, 0), n).rotation.z = -s * PI * 0.5
	var sill := PackedVector2Array([Vector2(0.0, -0.028), Vector2(0.112, -0.028)])
	sill.append_array(Shapes.arc(Vector2(0.116, -0.014), 0.014, -1.0, 1.0, 6))
	sill.append(Vector2(0.0, 0.0))
	_ws._mesh(Shapes.moulding(sill, 1.478), trim, Vector3(0, 0.800, 0), n)
	var apron := PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.013, 0.0), Vector2(0.017, 0.004), Vector2(0.017, 0.036), Vector2(0.013, 0.040)])
	apron.append_array(Shapes.arc(Vector2(0.033, 0.040), 0.020, 2.0, 1.0))
	apron.append(Vector2(0.0, 0.060))
	_ws._mesh(Shapes.moulding(apron, 1.42), trim, Vector3(0, 0.712, 0), n)

	_ws._mesh(Shapes.turned([[ROD_R, -0.75], [ROD_R, 0.75]], 14), brass, Vector3(0, ROD.x, ROD.y), n).rotation.z = PI * 0.5
	for s in [-1.0, 1.0]:
		_ws._mesh(Shapes.turned([[0.0135, 0.0], [0.0150, 0.002], [0.0150, 0.006], [0.0090, 0.009], [0.0085, 0.012], [0.0150, 0.017], [0.0195, 0.025], [0.0200, 0.031],
			[0.0170, 0.039], [0.0095, 0.046], [0.0065, 0.049], [0.0060, 0.053], [0.0, 0.055]], 18), brass, Vector3(s * 0.748, ROD.x, ROD.y), n).rotation.z = -s * PI * 0.5
		# A bracket: a rose on the wall, an arm, and the cup that the rod lies in.
		var at := Vector3(s * 0.728, ROD.x - 0.020, 0)
		_ws._mesh(Shapes.turned([[0.022, 0.0], [0.022, 0.003], [0.018, 0.006], [0.010, 0.008], [0.007, 0.014], [0.006, 0.030], [0.006, ROD.y]], 14), brass, at, n).rotation.x = PI * 0.5
		var cup := []
		for i in 9:
			var a := lerpf(-1.15, 1.15, i / 8.0) * PI * 0.5
			cup.append(Vector3(at.x, ROD.x - cos(a) * 0.0145, ROD.y + sin(a) * 0.0145))
		_ws._mesh(Shapes.tube(cup, 0.0040, 1, 6), brass, Vector3.ZERO, n)

	# Dark at the bottom of the folds, where little light gets in.
	var cloth := _ws._grained(Color.WHITE, "speck", 8.0)
	cloth.vertex_color_use_as_albedo = true
	cloth.vertex_color_is_srgb = true
	# They overlap in the middle: the one on the right hangs in front.
	_hang_curtain(-1.0, cloth, n)
	_hang_curtain(1.0, cloth, n)


## One of the two curtains, on its rings: gathered into pleats at the top, from which the folds fall
## and spread, no two alike. `s` is the side it is on.
func _hang_curtain(s: float, m: Material, parent: Node3D) -> void:
	const PLEATS := 7
	const STEPS := 16  # points across each fold
	const OUTER := 0.705
	const INNER := -0.050
	const TOP := 2.090
	const FOOT := 0.816
	var brass := _ws._mat(Color("a98a4a"), 0.3)
	var gap := (OUTER - INNER) / PLEATS
	var place := func(i: int, y: float) -> Vector3:
		var down := TOP - y
		var k := down / (TOP - FOOT)
		var fall := smoothstep(0.10, 0.60, down)
		# From the middle of a pleat. The points stand closest there, where the stitches are.
		var q := float(i % STEPS) / STEPS - 0.5
		var p := lerpf(q * (0.34 + 0.66 * pow(q * 2.0, 2.0)), q, fall)
		var f := i / STEPS + p + 0.5
		var t := f * 1.7 + s * 4.0
		# Each pleat is three fingers of cloth, stitched together 8 cm down and spread at the top.
		var nip := smoothstep(0.0, 0.075, down) * (1.0 - smoothstep(0.085, 0.22, down))
		var pinched := 0.025 * exp(-pow(p / 0.165, 4.0)) * (0.66 + 0.34 * cos(p * TAU / 0.105)) * (1.0 - 0.25 * nip)
		# Below that they open into one round fold.
		var crest := pow(0.5 + 0.5 * cos(p * TAU), lerpf(3.2, 1.15, smoothstep(0.09, 0.50, down)))
		var deep := lerpf(0.034, 0.054 * (1.0 + 0.42 * k * sin(t * 1.9 + 0.7)), fall)
		var z := ROD.y - 0.012 + lerpf(pinched - 0.010, deep * (crest - 0.42), smoothstep(0.080, 0.17, down))
		z += 0.007 * k * sin(t * 2.6 + k * 3.0) + 0.003 * k * sin(f * 11.0 + k * 5.0)
		var x := OUTER - (f - p * 0.42 * nip * (1.0 - smoothstep(0.14, 0.42, absf(p)))) * gap
		# The folds bulge over their sides, and wander as they come down.
		x -= 0.0055 * fall * sin(p * TAU * 2.0) + 0.022 * k * k * sin(t * 1.3 + k * 1.5) * sin(PI * f / PLEATS)
		# In the middle one passes in front of the other.
		var over := smoothstep(0.17, 0.03, x)
		z = lerpf(z, z + 0.020, over) if s < 0.0 else lerpf(z, 0.052 + (z - ROD.y) * 0.25, over)
		# The outer edge goes back to the wall, and the other is turned in.
		z = lerpf(0.030, z, smoothstep(0.0, 0.30, f))
		if i == PLEATS * STEPS:
			z -= 0.012
		return Vector3(x * s, z, -y)
	# Pieces from the top down: the last height of each, how many rows it has and its colour. There is
	# a woven border over the hem, which is folded double.
	var y := TOP
	for piece: Array in [[2.005, 5, 0], [1.80, 6, 0], [1.10, 6, 0], [1.028, 1, 0], [1.018, 1, 1], [1.006, 1, 0], [0.980, 1, 1], [0.968, 1, 0], [0.958, 1, 1], [0.895, 1, 0], [FOOT, 2, 2]]:
		var rows: Array[PackedVector3Array] = []
		if piece[2] == 2:
			rows.append(PackedVector3Array(range(PLEATS * STEPS + 1).map(func(i: int) -> Vector3: return place.call(i, y))))
		for j in piece[1] + 1:
			var row := PackedVector3Array()
			for i in PLEATS * STEPS + 1:
				var v: Vector3 = place.call(i, lerpf(y, piece[0], float(j) / piece[1]))
				if piece[2] == 2:
					v.y += 0.003
					v.z += 0.003 * sin(i * 0.13 + s) * j / piece[1]
				row.append(v)
			rows.append(row)
		if piece[2] == 2:
			# The fold under the hem, seen from low down.
			var under := PackedVector3Array()
			for v in rows[-1]:
				under.append(v + Vector3(0, -0.008, -0.001))
			rows.append(under)
		var part := Shapes.grid(rows, 0.2)
		var colors := PackedColorArray()
		var base := Color("a87f4c") if piece[2] == 1 else Color("7a4539")
		for v: Vector3 in part[Mesh.ARRAY_VERTEX]:
			colors.append(base.darkened(0.55 * (1.0 - smoothstep(0.045, 0.100, v.y)) * smoothstep(TOP + 0.02, TOP - 0.15, -v.z)))
		part[Mesh.ARRAY_COLOR] = colors
		# Made lying down, as a grid faces up.
		_ws._mesh(part, m, Vector3.ZERO, parent).rotation.x = PI * 0.5
		y = piece[0]
	# A ring to each pleat, with the hook that the cloth hangs from.
	for i in PLEATS:
		var at: Vector3 = place.call(i * STEPS + STEPS / 2, TOP - 0.01)
		var ring := []
		for k in 13:
			ring.append(Vector3(0.0015 * sin(k * TAU / 12.0), cos(k * TAU / 12.0) * 0.0185, sin(k * TAU / 12.0) * 0.0185))
		_ws._mesh(Shapes.tube(ring, 0.0022, 1, 6), brass, Vector3(at.x, ROD.x - 0.0055, ROD.y), parent).rotation.y = 0.25 * sin(i * 2.3 + s)
		_ws._rod(Vector3(at.x, ROD.x - 0.024, ROD.y), Vector3(at.x, TOP - 0.020, at.y - 0.004), 0.0018, brass, parent)
