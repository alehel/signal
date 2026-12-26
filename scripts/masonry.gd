class_name Masonry
extends RefCounted
## The outside of the house: dark brown brick between bands of concrete, as so much was built with
## in the 1970s. Piers lean against the walls, and thin ribs run along the top. Around the front door,
## courses of bricks curve in rings, like waves that spread from the lamp over it.
##
## The bricks are a picture, made by tools/make_bricks.gd and laid from the corner of the house by the
## road. What sticks out is placed by the same measures, so that the joints meet. The walls are darker
## where rain runs down them and light doesn't get in; that is in the colours of their corners.

const BRICK := Vector2(15.3 / 63.5, 0.075)  ## With its joints. The front is a whole number of half bricks long.
const PICTURE := Vector2i(10, 32)           ## Bricks across and up before they repeat.
const CORNER := Vector2(-2.75, -0.85)       ## Where they are laid from: Rooftop.EDGE[0].

const BAND := Vector2(2.85, 3.15)  ## The concrete at the height of the roof: its bottom and its top.
const BAND_OUT := 0.03
const CAST := 24                   ## Bricks from one joint in the concrete to the next.
const PLINTH_OUT := 0.02
const RIB_OUT := 0.045
const FACE_OUT := 0.006            ## The shaded face of the wall around the roof lies this far in front of it.
const PIER_OUT := Vector2(0.36, 0.11)  ## At the ground, and under the concrete.
const PIER_EVERY := 12

const RINGS_AT := Vector2(4.2, 2.34)  ## The lamp over the door: x and y.
const RINGS := [1.2, 1.8, 2.4]     ## How far out each of them is.
const HEADER := Vector3(0.109, 0.063, 0.04)  ## The end of a brick, and how far it sticks out.
const TONES := [Color("5a3f2b"), Color("523826"), Color("614530"), Color("4a3426")]
## What sits on the front: the window, the door, the lamp, the roof over it, and the garage.
const OPENINGS: Array[Rect2] = [Rect2(-1.37, 1.24, 2.74, 1.2), Rect2(3.68, 0, 1.04, 2.12), Rect2(4.08, 2.28, 0.24, 0.12),
	Rect2(3.35, 2.58, 1.7, 0.17), Rect2(7.175, 0, 3.85, 2.525)]
const FRONT_PIERS := [1, 60]       ## Bricks from the corner. There is no room for more on the front.

var brick: StandardMaterial3D
var concrete: StandardMaterial3D
var _st: Station
var _streaks := FastNoiseLite.new()


func _init(station: Station) -> void:
	_st = station
	brick = _st._grained(Color(1.18, 1.18, 1.18), "bricks", 1.0)
	brick.uv1_scale = Vector3(1.0 / (PICTURE.x * BRICK.x), 1.0 / (PICTURE.y * BRICK.y), 1.0 / (PICTURE.x * BRICK.x))
	# Half a brick on along z, so that they take turns at the corner.
	brick.uv1_offset = Vector3(-CORNER.x, 0, BRICK.x * 0.5 - CORNER.y) * brick.uv1_scale
	brick.uv1_triplanar_sharpness = 8.0
	brick.normal_enabled = true
	brick.normal_texture = load("res://textures/bricks_normal.webp")
	brick.vertex_color_use_as_albedo = true
	brick.metallic_specular = 0.05  # or the moon turns a wall that it only just reaches white
	concrete = _st._grained(Color("85827a"), "speck", 3.0)
	_streaks.frequency = 0.9


## What the wall from `a` to `b`, which faces `out`, looks like from outside.
func wall(n: Node3D, a: Vector2, b: Vector2, out: Vector2, is_front: bool) -> void:
	var long := a.distance_to(b)
	var bricks := floori(long / BRICK.x)
	var top := Rooftop.HEIGHT + Rooftop.PARAPET.y
	var door: float = FloorPlan.DOORS["front door"].x - a.x
	var gap := FloorPlan.DOORWAY
	if is_front:
		_face(n, a, b, out, Rect2(0, 0, door - gap.x * 0.5, BAND.x))
		_face(n, a, b, out, Rect2(door + gap.x * 0.5, 0, long - door - gap.x * 0.5, BAND.x))
		_face(n, a, b, out, Rect2(door - gap.x * 0.5, gap.y, gap.x, BAND.x - gap.y))
	else:
		_face(n, a, b, out, Rect2(0, 0, long, BAND.x))
	_face(n, a, b, out, Rect2(0, BAND.y, long, top - BAND.y), FACE_OUT)

	# The concrete reaches round the corners.
	_strip(n, a, b, out, -BAND_OUT, long + BAND_OUT, BAND.x, BAND.y, BAND_OUT, concrete)
	for k in range(CAST / 2, bricks - 2, CAST):
		_strip(n, a, b, out, k * BRICK.x - 0.005, k * BRICK.x + 0.005, BAND.x - 0.001, BAND.y, BAND_OUT + 0.001, _st._mat(Color("3a3834")))
	for run: Array in [[-PLINTH_OUT, door - gap.x * 0.5], [door + gap.x * 0.5, long + PLINTH_OUT]] if is_front else [[-PLINTH_OUT, long + PLINTH_OUT]]:
		_strip(n, a, b, out, run[0], run[1], -3.0, 0.0, PLINTH_OUT, concrete)
	for k in range(1, bricks):
		_strip(n, a, b, out, (k - 0.25) * BRICK.x, (k + 0.25) * BRICK.x, BAND.y, top, RIB_OUT, brick)
	for k: int in FRONT_PIERS if is_front else range(1, bricks - 1, PIER_EVERY):
		_pier(n, a, b, out, k * BRICK.x)


## The rings around the door, in the wall at `z`. Every brick is turned towards the lamp.
func rings(n: Node3D, z: float) -> void:
	for ring: float in RINGS:
		var count := roundi(TAU * ring / BRICK.y)
		for i in count:
			var turn := i * TAU / count
			var at := RINGS_AT + Vector2.from_angle(turn) * ring
			var room := HEADER.x * 0.5 + 0.015
			if at.y > BAND.x - room or at.y < room or OPENINGS.any(func(r: Rect2) -> bool: return r.grow(room).has_point(at)):
				continue
			var one := _st._box(HEADER, Vector3(at.x, at.y, z - HEADER.z * 0.5 + 0.004), _st._mat(TONES[hash(Vector2i(i, count)) % TONES.size()]), n, 0.004)
			one.rotation.z = turn


## How much light and dirt there is on a wall, 0 to 1. `at` is a place on it: x along it and y up.
func _shade(at: Vector2, start: Vector2, is_front: bool) -> Color:
	var top := Rooftop.HEIGHT + Rooftop.PARAPET.y
	var light := 1.0
	var ledge := BAND.x if at.y <= BAND.x else top
	var wet := 0.5 + 0.5 * _streaks.get_noise_2d((at.x + start.x * 3.0 + start.y * 7.0) * 1.7, ledge * 40.0)
	light *= 1.0 - 0.38 * exp((at.y - ledge) / (0.08 + 0.55 * wet * wet))
	if at.y <= BAND.x:
		light *= 1.0 - 0.32 * exp(-at.y / (0.12 + 0.35 * wet))
	else:
		light *= 0.8  # between the ribs
	light *= 1.0 + 0.10 * _streaks.get_noise_2d(at.x * 0.8 + start.y * 5.0, at.y * 0.8 + start.x * 5.0)
	if is_front:
		for r in OPENINGS:
			var p := at + Vector2(start.x, 0)
			var far := (p - p.clamp(r.position, r.end)).length()
			light *= 1.0 - 0.28 * exp(-far / 0.12)
	return Color(light, light, light)


## A piece of the wall from `a` to `b`: x along it, y up. It is a net, fine enough for the shade on it.
func _face(n: Node3D, a: Vector2, b: Vector2, out: Vector2, piece: Rect2, off := 0.0) -> void:
	var along := (b - a).normalized()
	var is_front := a == CORNER and along.x > 0.5
	var columns := maxi(1, ceili(piece.size.x / 0.24))
	var levels: Array[float] = []
	for k: float in [0.0, 0.03, 0.09, 0.2, 0.35, 0.5, 0.65, 0.8, 0.91, 0.97, 1.0]:
		levels.append(k)
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	for j in levels.size():
		for i in columns + 1:
			var p := piece.position + piece.size * Vector2(float(i) / columns, levels[j])
			var at := a + along * p.x + out * off
			verts.append(Vector3(at.x, p.y, at.y))
			normals.append(Vector3(out.x, 0, out.y))
			colors.append(_shade(p, a, is_front))
			if i > 0 and j > 0:
				var k := j * (columns + 1) + i
				var under := k - columns - 1
				# `along` is always to the same side of `out`.
				indices.append_array([under - 1, k, under, under - 1, k - 1, k])
	if (Vector3(along.x, 0, along.y)).cross(Vector3.UP).dot(Vector3(out.x, 0, out.y)) < 0.0:
		indices.reverse()
	_add(n, verts, normals, colors, indices)


## A pier that is deepest at the ground, `from` metres along the wall from `a` to `b`.
func _pier(n: Node3D, a: Vector2, b: Vector2, out: Vector2, from: float) -> void:
	var along := (b - a).normalized()
	var wide := BRICK.x * 2.0
	var place := func(x: float, y: float, deep: float) -> Vector3:
		var at := a + along * x + out * deep
		return Vector3(at.x, y, at.y)
	var low := [place.call(from, 0.0, PIER_OUT.x), place.call(from + wide, 0.0, PIER_OUT.x)]
	var high := [place.call(from, BAND.x, PIER_OUT.y), place.call(from + wide, BAND.x, PIER_OUT.y)]
	var side := Vector3(along.x, 0, along.y)
	var front := Vector3(out.x, (PIER_OUT.x - PIER_OUT.y) / BAND.x, out.y).normalized()
	_flat(n, [low[0], low[1], high[1], high[0]], front)
	_flat(n, [place.call(from, 0.0, 0.0), low[0], high[0], place.call(from, BAND.x, 0.0)], -side)
	_flat(n, [place.call(from + wide, 0.0, 0.0), low[1], high[1], place.call(from + wide, BAND.x, 0.0)], side)
	_strip(n, a, b, out, from - PLINTH_OUT, from + wide + PLINTH_OUT, -3.0, 0.0, PIER_OUT.x + PLINTH_OUT, concrete)


## Four corners, the first two at the bottom, seen from the side that `out` points to.
func _flat(n: Node3D, corners: Array, out: Vector3) -> void:
	var verts := PackedVector3Array(corners)
	var normals := PackedVector3Array([out, out, out, out])
	var dark := Color(0.7, 0.7, 0.7)
	var indices := PackedInt32Array([0, 1, 2, 0, 2, 3])
	if (verts[2] - verts[0]).cross(verts[1] - verts[0]).dot(out) < 0.0:
		indices.reverse()
	_add(n, verts, normals, PackedColorArray([dark, dark, Color(0.9, 0.9, 0.9), Color(0.9, 0.9, 0.9)]), indices)


func _add(n: Node3D, verts: PackedVector3Array, normals: PackedVector3Array, colors: PackedColorArray, indices: PackedInt32Array) -> void:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = indices
	_st._mesh(arrays, brick, Vector3.ZERO, n)


## A box against the wall from `a` to `b`: from `from` to `to` along it, `low` to `high`, and `deep` out from it.
func _strip(n: Node3D, a: Vector2, b: Vector2, out: Vector2, from: float, to: float, low: float, high: float, deep: float, m: Material) -> void:
	var along := (b - a).normalized()
	var mid := a + along * (from + to) * 0.5 + out * deep * 0.5
	var size := (along * (to - from)).abs() + (out * deep).abs()
	_st._box(Vector3(size.x, high - low, size.y), Vector3(mid.x, (low + high) * 0.5, mid.y), m, n, 0.0)
