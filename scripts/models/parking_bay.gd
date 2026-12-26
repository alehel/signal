class_name ParkingBay
extends RefCounted
## Where a car stands, with its nose to the door, which is that way (-Z): yellow lines, the marks of its tyres, and the oil
## it leaks. The origin is in the middle of the floor, where the drain is.
## They lie in layers, 1.5 mm apart: first the paint, then the dirt.

const DRAIN := 4.0  ## How far it is from there to the door.
const FRONT := -2.35  ## Where the wheels of the car stand,
const BACK := FRONT + TerrainCar.AXLES[1] - TerrainCar.AXLES[0]
const TRACK := 0.70   ## and how far they are from the middle.
const WEAR := Vector2(9.1, 3.25)  ## Added to where things are, to choose how they are worn.

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	# The lines, with a gap where a joint goes through.
	for s: float in [-1.0, 1.0]:
		_paint_line(Rect2(s * 1.32 - 0.05, -3.20, 0.10, 3.18), [0.05, 0.16, 0.55 + s * 0.12], n)
		_paint_line(Rect2(s * 1.32 - 0.05, 0.02, 0.10, 1.33), [0.80 + s * 0.08], n)
	# Now and then it is backed in too far, over the line at the end.
	_paint_line(Rect2(-1.27, 1.25, 1.25, 0.10), [0.43], n)
	_paint_line(Rect2(0.02, 1.25, 1.25, 0.10), [0.55], n)

	# It is backed in from the door, never quite along the same line.
	for s: float in [-1.0, 1.0]:
		for k: Array in [[0.0, 0.10, BACK, 0.42], [0.075, -0.16, BACK - 0.12, 0.26]]:
			_tyre_mark(s * TRACK + k[0], k[1], 0.06 - DRAIN, k[2], k[3], n)
		for z: float in [FRONT, BACK]:
			_tyre_mark(s * TRACK, 0.0, z - 0.20, z + 0.20, 0.55, n)
	# The oil: a wide old stain, darker where it still drips, and drops around it.
	var under := Vector2(-0.13, FRONT + 0.32)
	_stain(n, under, Vector2(0.36, 0.27), 0.55, 1)
	_stain(n, under + Vector2(0.03, -0.02), Vector2(0.21, 0.16), 0.80, 2)
	_stain(n, under + Vector2(0.05, 0.0), Vector2(0.115, 0.085), 1.0, 3)
	_stain(n, under + Vector2(0.44, 0.21), Vector2(0.13, 0.10), 0.75, 4, 28)
	_stain(n, under + Vector2(0.45, 0.20), Vector2(0.06, 0.045), 1.0, 8, 20)
	var dice := RandomNumberGenerator.new()
	dice.seed = 5
	for i in 16:
		var big := 0.007 + 0.017 * pow(dice.randf(), 2.0)
		var out := Vector2.from_angle(dice.randf() * TAU) * (0.20 + 0.42 * dice.randf())
		_stain(n, under + out * Vector2(1.2, 0.9), Vector2(big, big), 1.0, 20 + i, 12)
	for i in 7:  # and one on the way out, each time
		_stain(n, Vector2(under.x + 0.05 + 0.03 * sin(i * 2.1), under.y - 0.42 - i * 0.21), Vector2(0.016, 0.018) * (1.0 - i * 0.07), 0.95, 50 + i, 12)


## A line of yellow road paint, which has flaked off in places. `bare` are the places where wheels
## have turned on it: how far along the line, as a fraction.
func _paint_line(r: Rect2, bare: Array, n: Node3D) -> void:
	var wears := r.position + WEAR
	var dice := RandomNumberGenerator.new()
	dice.seed = int(wears.x * 100.0) + int(wears.y * 10.0)
	var wear := FastNoiseLite.new()
	wear.seed = 7
	wear.frequency = 2.2
	# Worked out as if it ran along x, from 0, with its middle at y = 0.
	var is_across := r.size.x > r.size.y
	var long := maxf(r.size.x, r.size.y)
	var half := minf(r.size.x, r.size.y) * 0.5
	var chips: Array[PackedVector2Array] = []
	for i in int(long * 11.0):  # small ones, mostly along the edges
		var y := dice.randf_range(-half, half) if i % 4 == 0 else half * (1.0 if i % 2 else -1.0) * dice.randf_range(0.85, 1.05)
		var big := 0.004 + 0.012 * pow(dice.randf(), 2.0)
		chips.append(_chip(Vector2(dice.randf() * long, y), Vector2(big * dice.randf_range(1.0, 2.0), big), 8, dice))
	for k: float in bare:
		# The large ones run into each other, and in from the edge.
		var from := half * (1.0 if dice.randf() < 0.5 else -1.0)
		for i in 5:
			var big := dice.randf_range(0.010, 0.030)
			chips.append(_chip(Vector2(k * long + dice.randfn(0.0, 0.05), from * dice.randf_range(0.1, 1.1)), Vector2(big * dice.randf_range(1.2, 2.6), big), 17, dice, 0.45))
		for i in 12:
			var big := dice.randf_range(0.003, 0.010)
			chips.append(_chip(Vector2(k * long + dice.randfn(0.0, 0.14), dice.randf_range(-half, half)), Vector2(big * 1.4, big), 8, dice))

	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var edge := func(x: float, side: float) -> Vector2:
		return Vector2(x, side * half + 0.0045 * wear.get_noise_2d(x * 9.0 + wears.x * 7.0, side * 50.0 + wears.y))
	var tiles := ceili(long / 0.16)
	for t in tiles:
		var tile := PackedVector2Array()
		for i in 5:
			tile.append(edge.call((t + i * 0.25) / tiles * long, -1.0))
		for i in 5:
			tile.append(edge.call((t + 1.0 - i * 0.25) / tiles * long, 1.0))
		var pieces: Array[PackedVector2Array] = [tile]
		# How faded it is changes evenly from one end of the tile to the other, so its triangles don't show.
		var fade: Array[float] = []
		for i in 2:
			fade.append(clampf(wear.get_noise_2d((t + i) * 0.16, wears.x * 5.0 + wears.y) * 1.8 + 0.35, 0.0, 1.0))
		for chip in chips:
			var left: Array[PackedVector2Array] = []
			for piece in pieces:
				left.append_array(_without(piece, chip))
			pieces = left
		for piece in pieces:
			for i in Geometry2D.triangulate_polygon(piece):
				var p := piece[i]
				var at := r.position + (Vector2(p.x, half + p.y) if is_across else Vector2(half - p.y, p.x))
				verts.append(Vector3(at.x, 0.0030, at.y))
				normals.append(Vector3.UP)
				colors.append(Color("98854d").lerp(Color("6e674f"), lerpf(fade[0], fade[1], p.x / long * tiles - t)))
	# All of it has to face up.
	for i in range(0, verts.size(), 3):
		if (verts[i + 1] - verts[i]).cross(verts[i + 2] - verts[i]).y > 0.0:
			var v := verts[i + 1]
			verts[i + 1] = verts[i + 2]
			verts[i + 2] = v
			var c := colors[i + 1]
			colors[i + 1] = colors[i + 2]
			colors[i + 2] = c
	var out := []
	out.resize(Mesh.ARRAY_MAX)
	out[Mesh.ARRAY_VERTEX] = verts
	out[Mesh.ARRAY_NORMAL] = normals
	out[Mesh.ARRAY_COLOR] = colors
	_ws._mesh(out, _ws._mat(Color.WHITE, 0.9), Vector3.ZERO, n)


## The outline of a flake of paint: many sides, no two alike.
func _chip(at: Vector2, size: Vector2, sides: int, dice: RandomNumberGenerator, ragged := 0.28) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var turn := dice.randf_range(-0.5, 0.5)
	for i in sides:
		var a := (i + dice.randf_range(-0.3, 0.3)) * TAU / sides
		pts.append(at + (Vector2.from_angle(a) * size * dice.randf_range(1.0 - ragged, 1.12)).rotated(turn))
	return pts


## What is left of a piece when `chip` has come off. Where that would leave a hole, it is cut in two through the hole.
func _without(piece: PackedVector2Array, chip: PackedVector2Array) -> Array[PackedVector2Array]:
	var left := Geometry2D.clip_polygons(piece, chip)
	if not left.any(func(p: PackedVector2Array) -> bool: return Geometry2D.is_polygon_clockwise(p)):
		return left
	var x := 0.0
	for p in chip:
		x += p.x / chip.size()
	left.clear()
	for s: float in [-1.0, 1.0]:
		var side := PackedVector2Array([Vector2(x, -1), Vector2(x + s * 10.0, -1), Vector2(x + s * 10.0, 1), Vector2(x, 1)])
		for part in Geometry2D.intersect_polygons(piece, side):
			left.append_array(Geometry2D.clip_polygons(part, chip))
	return left


## Rubber on the floor, from z = `a` to `b`. A tyre presses hardest along its edges. It comes in `off` to one side.
func _tyre_mark(x: float, off: float, a: float, b: float, strength: float, n: Node3D) -> void:
	var wear := FastNoiseLite.new()
	wear.seed = int((x + WEAR.x) * 100.0)
	wear.frequency = 0.9
	var rows: Array[PackedVector3Array] = []
	var shades: Array[PackedColorArray] = []
	var steps := int((b - a) / 0.40) + 5
	for j in steps + 1:
		var k := float(j) / steps
		var z := lerpf(a, b, k)
		var mid := x + off * pow(1.0 - k, 2.0)
		var here := strength * clampf(0.75 + wear.get_noise_1d(z + WEAR.y) * 1.3, 0.15, 1.0) * minf(1.0, minf(j, steps - j) / 2.0)
		var row := PackedVector3Array()
		var shade := PackedColorArray()
		for q: Array in [[-0.092, 0.0], [-0.076, 1.0], [-0.050, 0.9], [-0.036, 0.35], [0.036, 0.35], [0.050, 0.9], [0.076, 1.0], [0.092, 0.0]]:
			row.append(Vector3(mid + q[0], 0.0046, z))
			shade.append(Color(1, 1, 1, q[1] * here))
		rows.append(row)
		shades.append(shade)
	_ws._mesh(Shapes.laid(rows, shades), _ws._blob, Vector3.ZERO, n)


## A stain with an uneven edge, `size` from its middle to each side. It gets darker inwards.
func _stain(n: Node3D, at: Vector2, size: Vector2, strength: float, dice: int, segs := 30) -> void:
	var wear := FastNoiseLite.new()
	wear.seed = dice
	wear.frequency = 0.55
	wear.fractal_octaves = 4 if segs > 12 else 1
	var rows: Array[PackedVector3Array] = []
	var shades: Array[PackedColorArray] = []
	for ring: Array in [[0.0, 1.0], [0.60, 0.92], [0.93, 0.62], [1.0, 0.0]] if segs > 12 else [[0.0, 1.0], [0.75, 1.0], [1.0, 0.0]]:
		var row := PackedVector3Array()
		var shade := PackedColorArray()
		for i in segs + 1:
			var out := Vector2.from_angle(-(i % segs) * TAU / segs)
			var reach := 1.0 + (0.62 if segs > 12 else 0.22) * wear.get_noise_2dv(out * 1.6)
			var p: Vector2 = at + out * size * ring[0] * lerpf(1.0, reach, ring[0])
			row.append(Vector3(p.x, 0.0046, p.y))
			shade.append(Color(1, 1, 1, ring[1] * strength))
		rows.append(row)
		shades.append(shade)
	_ws._mesh(Shapes.laid(rows, shades), _ws._blob, Vector3.ZERO, n)
