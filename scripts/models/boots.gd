class_name Boots
extends RefCounted
## The boots in the entrance: a pair of green rubber boots, and a pair of brown leather ones with laces.
##
## A boot is one skin through rings. The lowest ring is the outline of the sole. As the rings go up, their
## backs climb the heel while their fronts climb over the toes and the instep, until they lie level round
## the leg. What is sewn or moulded on is laid over the skin, on places given as (ring, angle): the angle
## is 0 at the back, a quarter turn on the outer side and PI at the front.
##
## They are made as left boots, with the toes towards +Z and the back of the heel at z = 0.

enum {RUBBER, LEATHER}

const AROUND := 32  ## Points in a ring.
const FINE := 3     ## Rings for each one that is listed.

## [front z, front y, back z, back y, how far it is a leg rather than a foot, half the width of the leg]
const RUBBER_RINGS := [
	[0.286, 0.027, 0.004, 0.027, 0.0, 0.040], [0.2855, 0.042, 0.000, 0.037, 0.0, 0.040], [0.279, 0.060, 0.000, 0.047, 0.0, 0.040],
	[0.262, 0.075, 0.002, 0.057, 0.0, 0.040], [0.235, 0.085, 0.005, 0.069, 0.0, 0.040], [0.201, 0.095, 0.008, 0.081, 0.10, 0.040],
	[0.169, 0.111, 0.011, 0.095, 0.35, 0.040], [0.145, 0.134, 0.013, 0.112, 0.68, 0.041], [0.132, 0.161, 0.013, 0.135, 0.92, 0.043],
	[0.127, 0.190, 0.010, 0.165, 1.0, 0.046], [0.128, 0.225, 0.004, 0.203, 1.0, 0.050], [0.132, 0.268, -0.003, 0.256, 1.0, 0.055],
	[0.136, 0.312, -0.008, 0.306, 1.0, 0.059], [0.139, 0.345, -0.011, 0.345, 1.0, 0.061]]
const LEATHER_RINGS := [
	[0.286, 0.032, 0.006, 0.034, 0.0, 0.038], [0.285, 0.048, 0.001, 0.044, 0.0, 0.038], [0.276, 0.066, 0.000, 0.054, 0.0, 0.038],
	[0.256, 0.079, 0.001, 0.064, 0.0, 0.038], [0.228, 0.088, 0.004, 0.075, 0.0, 0.038], [0.197, 0.099, 0.008, 0.087, 0.10, 0.038],
	[0.168, 0.115, 0.011, 0.100, 0.35, 0.038], [0.146, 0.135, 0.013, 0.115, 0.65, 0.039], [0.132, 0.157, 0.012, 0.134, 0.90, 0.040],
	[0.126, 0.180, 0.008, 0.156, 1.0, 0.042], [0.124, 0.201, 0.003, 0.178, 1.0, 0.045], [0.125, 0.214, 0.001, 0.193, 1.0, 0.046]]

var _ws: Workshop
var _kind: int
var _rings: Array = []
var _skin: Array[PackedVector3Array] = []
var _ups: Array[PackedVector3Array] = []
var _pieces: Array = []  ## [arrays, material] of the boot being made.


func _init(workshop: Workshop, kind: int) -> void:
	_ws = workshop
	_kind = kind


## The pair, standing side by side with the backs of their heels to z = 0.
func build(n: Node3D) -> void:
	if _kind == RUBBER:
		_make_rubber()
	else:
		_make_leather()
	# Right boot, then left. [x, z, turn]
	var stand := [[-0.064, 0.046, -0.10], [0.064, 0.040, 0.05]] if _kind == RUBBER else [[-0.0675, 0.042, -0.06], [0.0675, 0.050, 0.27]]
	for i in 2:
		var q: Array = stand[i]
		var side := i * 2.0 - 1.0
		var boot := Node3D.new()
		n.add_child(boot)
		boot.position = Vector3(q[0], 0, q[1])
		boot.rotation.y = q[2]
		_place(boot, side)
		_ws._quad(Vector2(0.15, 0.36), Vector3(0, 0.0012, 0.142), _ws._blob, boot).rotation.x = -PI * 0.5
		if _kind == LEATHER:
			_lace(boot, side, _lace_ends(side))


## Puts down what has been made, `side` being 1 for the left boot and -1 for the right.
func _place(n: Node3D, side: float) -> void:
	for p: Array in _pieces:
		_ws._mesh(p[0] if side > 0.0 else _mirrored(p[0]), p[1], Vector3.ZERO, n)


## Where the two ends of the laces hang, down the outer side and down the inner side of a boot.
func _lace_ends(side: float) -> Array:
	if side > 0.0:
		return [[Vector3(0.058, 0.110, 0.140), Vector3(0.066, 0.040, 0.150), Vector3(0.075, 0.004, 0.175), Vector3(0.068, 0.0025, 0.215), Vector3(0.084, 0.0025, 0.235)],
			[Vector3(-0.045, 0.112, 0.165), Vector3(-0.052, 0.050, 0.195), Vector3(-0.060, 0.004, 0.220), Vector3(-0.074, 0.0025, 0.250)]]
	return [[Vector3(-0.056, 0.110, 0.150), Vector3(-0.064, 0.045, 0.170), Vector3(-0.074, 0.004, 0.200), Vector3(-0.066, 0.0025, 0.240), Vector3(-0.080, 0.0025, 0.262)],
		[Vector3(0.030, 0.118, 0.172), Vector3(0.046, 0.085, 0.190), Vector3(0.053, 0.040, 0.215), Vector3(0.060, 0.004, 0.240), Vector3(0.066, 0.0025, 0.262)]]


# --- the green ones ---

func _make_rubber() -> void:
	var green := Color("4d573e")
	var pale := Color("a3946c")
	var rubber := _ws._mat(Color.WHITE, 0.4)
	# The rubber folds where the foot bends, and sags a little above the ankle.
	_shape(RUBBER_RINGS, func(s: float, a: float) -> float:
		var front := maxf(0.0, 0.25 - 0.75 * cos(a))
		var behind := pow(maxf(0.0, cos(a)), 1.5)
		return front * (_wave(s, 7.7, 0.5) * -0.0055 + _wave(s, 6.8, 0.5) * 0.0020 + _wave(s, 8.7, 0.55) * 0.0022) \
			+ behind * (_wave(s, 9.4, 0.7) * -0.0035 + _wave(s, 8.3, 0.5) * 0.0015))
	var top := RUBBER_RINGS.size() - 1.0
	# Up the outside, over the rim and down into the leg. A step in the list is a [ring, lift, colour].
	var steps := []
	var guard := green.darkened(0.16)
	for s: float in [0.0, 0.5, 1.0, 1.5, 1.92]:
		# Wiped, but not quite clean along the sole.
		steps.append([s, 0.0022, guard.lerp(Color("6b5c45"), 0.45 * maxf(0.0, 1.0 - s / 1.4))])
	steps += [[2.0, 0.0014, guard], [2.02, 0.0, green], [2.02, 0.0, green]]
	for i in range(2 * FINE + 1, int(12.4 * FINE) + 1):
		# The leg above the folds needs only a few.
		if i < 9.5 * FINE or i % (FINE * 2) == 0:
			steps.append([i / float(FINE), 0.0, green])
	steps += [[12.46, 0.0, green], [12.46, 0.0, guard], [12.5, 0.0020, guard], [12.6, 0.0026, guard], [12.9, 0.0026, guard], [top, 0.0016, guard],
		[top, -0.0004, guard], [top, -0.0022, guard], [top, -0.0022, Color("9a9478")]]
	var lining := Color("8d886d")
	for i in range(1, 5):
		# Darker further down, where hardly any light comes.
		steps.append([top - i * 1.7, -0.0042, lining.darkened(0.10 + i * 0.185)])
	_pieces.append([_layers(steps, true), rubber])
	_make_sole(pale, _ws._mat(Color.WHITE), 0.0046, 0.010, [[0.0, 0.30], [0.44, 0.52], [0.545, 0.625], [0.65, 0.73], [0.755, 0.835], [0.86, 1.0]])
	# A line moulded into the edge of the sole.
	_pieces.append([_band(0.0050, 0.0165, 0.0195), _ws._mat(Color("7d7152"))])
	# The seam up the back.
	_patch(func(u: float, v: float) -> Vector2: return Vector2(lerpf(2.1, 12.4, v), lerpf(-0.17, 0.17, u)), 2, 14, Vector2(0.3, 0.012), 0.0014, green.darkened(0.08), rubber)
	# The strap at the top, on the outer side: a tab, the strap with its holes, a keeper and a buckle.
	var strap := green.darkened(0.30)
	var steel := _ws._mat(Color("b4b8ba"), 0.25)
	_patch(func(u: float, v: float) -> Vector2: return Vector2(lerpf(11.50, 12.02, v), lerpf(2.15, 2.58, u)), 4, 3, Vector2(0.08, 0.12), 0.0020, strap, rubber)
	_patch(func(u: float, v: float) -> Vector2: return Vector2(lerpf(11.56, 11.96, v), lerpf(0.62, 2.30, u)), 9, 2, Vector2(0.02, 0.14), 0.0040, strap, rubber)
	_patch(func(u: float, v: float) -> Vector2: return Vector2(lerpf(11.52, 12.00, v), lerpf(1.16, 1.28, u)), 2, 2, Vector2(0.2, 0.12), 0.0060, strap, rubber)
	_add(Shapes.turned([[0.0036, 0.0], [0.0030, 0.0012], [0.0, 0.0018]], 10), steel, on(11.76, 2.44, 0.0019), up(11.76, 2.44))
	for a: float in [0.74, 0.88, 1.02, 1.42]:
		_add(Shapes.turned([[0.0016, 0.0], [0.0, 0.0002]], 8), _ws._mat(Color("17130f")), on(11.76, a, 0.0042), up(11.76, a))
	var frame := []
	for q: Vector2 in [Vector2(0, 1), Vector2(0.75, 1), Vector2(1, 0.8), Vector2(1, 0), Vector2(1, -0.8), Vector2(0.75, -1), Vector2(0, -1),
		Vector2(-0.75, -1), Vector2(-1, -0.8), Vector2(-1, 0), Vector2(-1, 0.8), Vector2(-0.75, 1), Vector2(0, 1)]:
		frame.append(on(11.76 + q.x * 0.29, 1.80 + q.y * 0.17, 0.0056))
	_pieces.append([Shapes.tube(frame, 0.0015, 1, 6), steel])
	_pieces.append([Shapes.tube([on(11.76, 1.98, 0.0058), on(11.76, 1.80, 0.0068), on(11.76, 1.60, 0.0062)], 0.0012, 2, 5), steel])


# --- the brown ones ---

func _make_leather() -> void:
	var brown := Color("674428")
	var dark := Color("452c1b")
	var thread := Color("b08a55")
	var hide := _ws._mat(Color.WHITE, 0.5)
	var dull := _ws._mat(Color.WHITE)
	_shape(LEATHER_RINGS, func(s: float, a: float) -> float:
		var front := pow(maxf(0.0, -cos(a)), 1.2)
		var padded := smoothstep(9.3, 10.0, s) * (1.0 - smoothstep(2.35, 2.65, absf(angle_difference(a, 0.0))))
		return front * (_wave(s, 4.5, 0.35) * -0.0022 + _wave(s, 5.1, 0.35) * 0.0012) + padded * 0.0046 * sqrt(maxf(0.0, 1.0 - pow((s - 10.2) / 0.95, 2.0))))
	var top := LEATHER_RINGS.size() - 1.0
	var steps := []
	for i in int(top) * FINE + 1:
		steps.append([i / float(FINE), 0.0, brown])
	steps += [[top, -0.0025, dark], [top, -0.0060, dark], [top - 0.3, -0.0085, dark]]
	var lining := Color("9a8460")
	steps.append([top - 0.3, -0.0085, lining])
	for i in range(1, 4):
		steps.append([top - 0.3 - i * 1.5, -0.0075, lining.darkened(0.12 + i * 0.19)])
	var skin := _layers(steps, true)
	# The collar is of a darker, softer leather, and between the laces the tongue shows.
	var colors: PackedColorArray = skin[Mesh.ARRAY_COLOR]
	for j in int(top) * FINE + 1:
		for i in AROUND + 1:
			var s := j / float(FINE)
			var a := absf(angle_difference(i * TAU / AROUND, 0.0))
			if s > 5.0 and a > PI - 0.75:
				colors[j * (AROUND + 1) + i] = dark.lightened(0.04)
			elif s > 9.4:
				colors[j * (AROUND + 1) + i] = dark.lightened(0.07)
	skin[Mesh.ARRAY_COLOR] = colors
	_pieces.append([skin, hide])
	_make_sole(Color("2b2622"), dull, 0.0062, 0.012, [[0.0, 0.10], [0.125, 0.205], [0.23, 0.31], [0.44, 0.50], [0.53, 0.59], [0.62, 0.68], [0.71, 0.77], [0.80, 0.86], [0.89, 1.0]])
	# The welt between the sole and the leather, sewn on with thick thread.
	_pieces.append([_band(0.0066, 0.0262, 0.0330, 1.0), _ws._mat(Color("8a6238"), 0.5)])
	_pieces.append([_welt_stitches(0.0040, 46, thread), dull])
	# Toe cap and heel counter, laid over the rest.
	var cap := func(u: float, v: float) -> Vector2:
		var x := u * 2.0 - 1.0
		return Vector2(lerpf(0.0, 3.75, v), PI + x * lerpf(0.98, 1.15, v))
	_patch(cap, 12, 8, Vector2(0.02, 0.05), 0.0016, brown.darkened(0.10), hide)
	_stitch(func(k: float) -> Vector2: return cap.call(lerpf(0.05, 0.95, k), 0.90), 17, 0.0022, thread, dull)
	var counter := func(u: float, v: float) -> Vector2:
		var x := u * 2.0 - 1.0
		return Vector2(lerpf(0.0, 7.6 - 3.6 * x * x, v), x * 1.25)
	_patch(counter, 10, 6, Vector2(0.03, 0.05), 0.0016, brown.darkened(0.10), hide)
	_stitch(func(k: float) -> Vector2: return counter.call(lerpf(0.05, 0.95, k), 0.92), 26, 0.0022, thread, dull)
	# The strip up the back, with a loop to pull the boot on by.
	_patch(func(u: float, v: float) -> Vector2: return Vector2(lerpf(7.2, 10.9, v), lerpf(-0.20, 0.20, u)), 2, 6, Vector2(0.25, 0.03), 0.0020, brown, hide)
	_pieces.append([_loop(on(10.0, 0.0, 0.002), on(10.7, 0.0, -0.009)), _ws._mat(dark, 0.5)])
	# The seam that parts the front of the boot from its sides, and the sides with the eyelets, open at the front.
	for side: float in [-1.0, 1.0]:
		var facing := func(u: float, v: float) -> Vector2:
			var inner := lerpf(0.26, 0.40, v)
			var outer := lerpf(1.02, 0.82, v)
			return Vector2(lerpf(4.7, 10.95, v), PI + side * lerpf(inner, outer, u if side > 0.0 else 1.0 - u))
		_patch(facing, 3, 13, Vector2(0.10, 0.03), 0.0030, brown.darkened(0.05), hide)
		_stitch(func(k: float) -> Vector2: return facing.call(0.86 if side > 0.0 else 0.14, lerpf(0.05, 0.97, k)), 20, 0.0036, thread, dull)
	var brass := _ws._mat(Color("a58a52"), 0.25)
	for i in 7:
		for side: float in [-1.0, 1.0]:
			var p := _eyelet(i, side)
			var out := up(p.x, p.y)
			var at := on(p.x, p.y, 0.0030)
			if i < 4:
				_add(Shapes.turned([[0.0040, 0.0], [0.0038, 0.0010], [0.0026, 0.0013], [0.0020, 0.0004]], 9), brass, at, out)
				_add(Shapes.turned([[0.0021, 0.0003], [0.0, 0.0004]], 6), _ws._mat(Color("17130f")), at, out)
			else:
				# A hook: a plate, and a tongue of brass bent back over it.
				_add(Shapes.turned([[0.0040, 0.0], [0.0036, 0.0012], [0.0, 0.0014]], 8), brass, at, out)
				var away := (on(p.x, p.y + side * 0.12, 0.003) - at).normalized()
				_pieces.append([Shapes.tube([at - away * 0.002, at - away * 0.003 + out * 0.0045, at + away * 0.003 + out * 0.0060, at + away * 0.0055 + out * 0.0050], 0.0014, 2, 5), brass])
	_make_tongue(dark.lightened(0.04), hide)


## Where the laces go through: four pairs of eyelets, then three of hooks. `side` is 1 or -1.
func _eyelet(i: int, side: float) -> Vector2:
	var s: float = [5.15, 5.95, 6.75, 7.55, 8.45, 9.35, 10.25][i]
	return Vector2(s, PI + side * lerpf(0.40, 0.52, i / 6.0))


## The laces: crossed as far as the hooks, which they have been pulled off, with both ends hanging down
## to the mat. `ends` holds the points that each end goes by, in the boot's own space.
func _lace(n: Node3D, side: float, ends: Array) -> void:
	var cord := _ws._mat(Color("8f7b56"))
	var tips := _ws._mat(Color("a58a52"), 0.25)
	var flip := Vector3(side, 1, 1)
	var through := func(i: int, s: float, lift: float) -> Vector3:
		var p := _eyelet(i, s)
		return on(p.x, p.y, lift) * flip
	var across := [through.call(0, -1.0, 0.0030), through.call(0, -0.7, 0.0050), through.call(0, 0.7, 0.0050), through.call(0, 1.0, 0.0030)]
	_ws._mesh(Shapes.tube(across, 0.0016, 1, 5), cord, Vector3.ZERO, n)
	for i in 3:
		for s: float in [-1.0, 1.0]:
			# One passes over the other in the middle.
			var middle: Vector3 = (through.call(i, 0.0, 0.0) + through.call(i + 1, 0.0, 0.0)) * 0.5
			middle += up((_eyelet(i, 0).x + _eyelet(i + 1, 0).x) * 0.5, PI) * flip * (0.0048 if s > 0.0 else 0.0082)
			_ws._mesh(Shapes.tube([through.call(i, s, 0.0036), through.call(i, s * 0.6, 0.0060), middle, through.call(i + 1, -s * 0.6, 0.0060), through.call(i + 1, -s, 0.0036)], 0.0016, 2, 5),
				cord, Vector3.ZERO, n)
	for k in 2:
		var s := -1.0 if k == 0 else 1.0  # the outer one first
		var path := [through.call(3, s, 0.0030), through.call(3, s * 1.25, 0.0085)]
		path.append_array(ends[k])
		_ws._mesh(Shapes.tube(path, 0.0016, 4, 5), cord, Vector3.ZERO, n)
		_ws._mesh(Shapes.tube([path[-1], path[-1] + (path[-1] - path[-2]).normalized() * 0.014], 0.0017, 1, 6), tips, Vector3.ZERO, n)


## The end of the tongue, which stands up out of the boot and leans forward.
func _make_tongue(c: Color, m: Material) -> void:
	var rows: Array[PackedVector3Array] = []
	var from := on(9.6, PI, -0.004)
	for q: Array in [[0.0, 0.0, 1.0], [0.30, 0.003, 1.0], [0.60, 0.009, 1.0], [0.82, 0.015, 0.95], [0.94, 0.019, 0.82], [1.0, 0.0205, 0.62]]:
		rows.append(_flat_ring(from + Vector3(0, q[0] * 0.052, q[1]), 0.029 * q[2], 0.0034 if q[0] < 0.95 else 0.0022, 0.010))
	rows.append(_flat_ring(from + Vector3(0, 0.0535, 0.021), 0.012, 0.0004, 0.003))
	_pieces.append([_skinned(rows, [], c), m])


# --- how a boot is put together ---

## A bump, 1 at `at` and gone some way from it.
static func _wave(s: float, at: float, wide: float) -> float:
	return exp(-pow((s - at) / wide, 2.0))


## Half the width of a foot, and how far to the outer side its middle is. `u` runs from heel to toe.
static func _foot(u: float) -> Vector2:
	const HALF := [0.0325, 0.0340, 0.0332, 0.0335, 0.0370, 0.0425, 0.0468, 0.0480, 0.0455, 0.0420, 0.0390]
	const MIDDLE := [0.0, 0.0, 0.001, 0.003, 0.005, 0.005, 0.003, 0.0005, -0.003, -0.006, -0.008]
	var x := clampf(u, 0.0, 1.0) * 10.0
	var i := mini(int(x), 9)
	var half := cubic_interpolate(HALF[i], HALF[i + 1], HALF[maxi(i - 1, 0)], HALF[mini(i + 2, 10)], x - i)
	var middle := cubic_interpolate(MIDDLE[i], MIDDLE[i + 1], MIDDLE[maxi(i - 1, 0)], MIDDLE[mini(i + 2, 10)], x - i)
	if u < 0.14:
		half *= sqrt(maxf(0.0, 1.0 - pow(1.0 - u / 0.14, 2.0)))
	elif u > 0.72:
		half *= pow(maxf(0.0, 1.0 - pow((u - 0.72) / 0.28, 2.3)), 1.0 / 2.3)
	return Vector2(half, middle)


## Makes the skin from a list of rings. `bump` gives how far it stands out at a ring and an angle.
func _shape(rings: Array, bump: Callable) -> void:
	_pieces.clear()
	_rings.clear()
	var last := rings.size() - 1
	for j in last * FINE + 1:
		var k := mini(j / FINE, last - 1)
		var w := j / float(FINE) - k
		var ring := []
		for q in 6:
			ring.append(cubic_interpolate(rings[k][q], rings[k + 1][q], rings[maxi(k - 1, 0)][q], rings[mini(k + 2, last)][q], w))
		_rings.append(ring)
	_skin.clear()
	var toe: float = rings[0][0]
	for r: Array in _rings:
		var points := PackedVector3Array()
		for i in AROUND + 1:
			var a := i * TAU / AROUND
			var t := (1.0 - cos(a)) * 0.5
			var side := sin(a) if i % (AROUND / 2) else 0.0
			var z := lerpf(r[2], r[0], t)
			var y := lerpf(r[3], r[1], t)
			var foot := _foot((z - r[2]) / (toe - r[2]))
			# The foot is rounded off towards its upper side.
			var low := lerpf(rings[0][3], rings[0][1], z / toe)
			var high := clampf((y - low) / maxf(_instep(z) - low, 0.001), 0.0, 1.0)
			var x := foot.x * pow(1.0 - pow(high, 2.3), 1.0 / 2.3)
			if i == AROUND / 2:
				x = 0.0
			points.append(Vector3(lerpf(foot.y + signf(side) * x, side * r[5], r[4]), y, z))
		_skin.append(points)
	_ups = _normals(_skin)
	for j in _skin.size():
		for i in AROUND + 1:
			_skin[j][i] += _ups[j][i] * bump.call(j / float(FINE), i * TAU / AROUND)
	_ups = _normals(_skin)


## How high the front of the boot is, seen from the side.
func _instep(z: float) -> float:
	for j in _rings.size() - 1:
		var a: Array = _rings[j]
		var b: Array = _rings[j + 1]
		if z <= a[0] and z >= b[0]:
			return lerpf(a[1], b[1], (a[0] - z) / maxf(a[0] - b[0], 0.00001))
	return 10.0 if z < 0.2 else 0.0


## A point on the skin, `lift` above it, and the way the skin faces there.
func on(s: float, a: float, lift := 0.0) -> Vector3:
	return _between(_skin, s, a) + up(s, a) * lift


func up(s: float, a: float) -> Vector3:
	return _between(_ups, s, a).normalized()


func _between(rows: Array[PackedVector3Array], s: float, a: float) -> Vector3:
	var y := clampf(s * FINE, 0.0, rows.size() - 1.0)
	var x := fposmod(a, TAU) / TAU * AROUND
	var j := mini(int(y), rows.size() - 2)
	var i := mini(int(x), AROUND - 1)
	return rows[j][i].lerp(rows[j][i + 1], x - i).lerp(rows[j + 1][i].lerp(rows[j + 1][i + 1], x - i), y - j)


## Rings of the skin, each [ring, lift, colour], from the bottom up and over. Listing one twice makes a crisp edge.
func _layers(steps: Array, shut: bool) -> Array:
	var rows: Array[PackedVector3Array] = []
	var colors := PackedColorArray()
	for q: Array in steps:
		var row := PackedVector3Array()
		for i in AROUND + 1:
			row.append(on(q[0], i * TAU / AROUND, q[1]))
			colors.append(q[2])
		rows.append(row)
	if shut:
		# The last one shrinks to a point: the insole, down in the dark.
		var middle := Vector3.ZERO
		for i in AROUND:
			middle += rows[-1][i] / AROUND
		var point := PackedVector3Array()
		for i in AROUND + 1:
			point.append(middle)
			colors.append((steps[-1][2] as Color).darkened(0.3))
		rows.append(point)
	return _skinned(rows, colors)


## Something laid on the skin. `place` gives the ring and the angle for u and v from 0 to 1, with u going round
## and v up. It is `lift` thick, and `edge` is how much of its width and height is rounded off.
func _patch(place_at: Callable, across: int, along: int, edge: Vector2, lift: float, c: Color, m: Material) -> void:
	var us := _spaced(across, edge.x)
	var vs := _spaced(along, edge.y)
	var rows: Array[PackedVector3Array] = []
	for j in vs.size():
		var row := PackedVector3Array()
		for i in us.size():
			var p: Vector2 = place_at.call(us[i], vs[j])
			var rim := i in [0, us.size() - 1] or j in [0, vs.size() - 1]
			row.append(on(p.x, p.y, -0.0006 if rim else lift))
		rows.append(row)
	_pieces.append([_skinned(rows, [], c), m])


static func _spaced(cells: int, edge: float) -> PackedFloat32Array:
	var out := PackedFloat32Array([0.0])
	for i in cells + 1:
		out.append(lerpf(edge, 1.0 - edge, float(i) / cells))
	out.append(1.0)
	return out


## Stitches along a line on the skin. `line` gives the ring and the angle for 0 to 1.
func _stitch(line: Callable, count: int, lift: float, c: Color, m: Material) -> void:
	var ends := []
	for i in count:
		var a: Vector2 = line.call((i + 0.18) / count)
		var b: Vector2 = line.call((i + 0.82) / count)
		ends.append([on(a.x, a.y, lift), on(b.x, b.y, lift), up((a.x + b.x) * 0.5, (a.y + b.y) * 0.5)])
	_pieces.append([_threads(ends, c), m])


## Short threads, each [from, to, the way it faces]: a flat strip, 1.4 mm wide.
func _threads(ends: Array, c: Color) -> Array:
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	for e: Array in ends:
		var n: Vector3 = e[2]
		var wide: Vector3 = (e[1] - e[0]).cross(n).normalized() * 0.0007
		var k := verts.size()
		for p: Vector3 in [e[0] - wide, e[0] + wide, e[1] - wide, e[1] + wide]:
			verts.append(p)
			normals.append(n)
			colors.append(c)
		indices.append_array(PackedInt32Array([k, k + 2, k + 1, k + 1, k + 2, k + 3]))
	return _arrays(verts, normals, colors, indices)


## The outline of the sole, `grow` wider than the foot.
func _outline(grow: float) -> PackedVector3Array:
	var ring := PackedVector3Array()
	for i in AROUND + 1:
		var k := i % AROUND
		var along := _skin[0][(k + 1) % AROUND] - _skin[0][posmod(k - 1, AROUND)]
		ring.append(_skin[0][k] + Vector3(-along.z, 0, along.x).normalized() * -grow)
	return ring


## A band round the edge of the sole, `grow` out from the foot, between two heights. `tilt` makes it follow
## the slant of the foot. It has a top, but nothing below.
func _band(grow: float, low: float, high: float, tilt := 0.0) -> Array:
	var rows: Array[PackedVector3Array] = []
	for q: Array in [[grow - 0.004, low], [grow, low], [grow, low], [grow, high - 0.0008], [grow - 0.0010, high], [grow - 0.0010, high], [-0.004, high]]:
		var row := _outline(q[0])
		for i in row.size():
			row[i].y = q[1] + (row[i].y - 0.031) * tilt
		rows.append(row)
	return _plain(_skinned(rows, []))


## The sole: a plate all the way round up to the foot, and under it the heel and the tread, as parts from one
## place along the foot to another. `thick` is how high those are.
func _make_sole(c: Color, m: Material, grow: float, thick: float, tread: Array) -> void:
	var rows: Array[PackedVector3Array] = []
	var colors := PackedColorArray()
	for q: Array in [[-0.03, 0.0], [grow - 0.0015, 0.0], [grow, 0.0015], [grow, 1.0], [grow - 0.0016, 2.0], [grow - 0.0016, 2.0], [-0.004, 2.0]]:
		var row := _outline(maxf(q[0], -0.004))
		for i in row.size():
			var high := row[i].y
			row[i].y = thick + q[1] if q[1] < 1.0 else high - (0.0016 if q[1] == 1.0 else 0.0)
			colors.append(c)
		rows.append(row)
	_pieces.append([_skinned(rows, colors), m])
	# Cut out of the same outline, a little further in.
	var ring := _outline(grow - 0.0010)
	var heel := ring[0].z
	var length := ring[AROUND / 2].z - heel
	for part: Array in tread:
		var line := PackedVector3Array()
		for i in AROUND:
			var a := ring[i]
			var b := ring[i + 1]
			if (a.z - heel) / length >= part[0] and (a.z - heel) / length <= part[1]:
				line.append(a)
			var cuts := []
			for u: float in part:
				var k := (heel + u * length - a.z) / (b.z - a.z)
				if k > 0.0 and k < 1.0 and u > 0.0 and u < 1.0:
					cuts.append(k)
			cuts.sort()
			for k: float in cuts:
				# Twice at the corners, which keeps them crisp.
				line.append(a.lerp(b, k))
				line.append(a.lerp(b, k))
		line.append(line[0])
		var low := PackedVector3Array()
		var high := PackedVector3Array()
		for p in line:
			low.append(Vector3(p.x, 0.0002, p.z))
			high.append(Vector3(p.x, thick + 0.001, p.z))
		_pieces.append([_skinned([low, high] as Array[PackedVector3Array], [], c.darkened(0.12)), m])


## The stitches that hold the welt, seen from above.
func _welt_stitches(grow: float, count: int, c: Color) -> Array:
	var ring := _outline(grow)
	var length := PackedFloat32Array([0.0])
	for i in range(1, ring.size()):
		length.append(length[-1] + ring[i].distance_to(ring[i - 1]))
	var at := func(d: float) -> Vector3:
		var i := 1
		while i < ring.size() - 1 and length[i] < d:
			i += 1
		var p := ring[i - 1].lerp(ring[i], clampf((d - length[i - 1]) / (length[i] - length[i - 1]), 0.0, 1.0))
		return Vector3(p.x, p.y + 0.0026, p.z)
	var ends := []
	for i in count:
		ends.append([at.call((i + 0.2) / count * length[-1]), at.call((i + 0.8) / count * length[-1]), Vector3.UP])
	return _threads(ends, c)


## A loop of tape from a up and over to b, in the plane of the foot.
func _loop(a: Vector3, b: Vector3) -> Array:
	var rows: Array[PackedVector3Array] = []
	var top := Vector3(0, maxf(a.y, b.y) + 0.020, (a.z + b.z) * 0.5 - 0.003)
	for q: Array in [[a, Vector3.FORWARD], [a.lerp(top, 0.55) + Vector3(0, 0, -0.004), Vector3.FORWARD], [top + Vector3(0, 0, -0.004), Vector3(0, 1, -1)],
		[top + Vector3(0, 0.002, 0), Vector3.UP], [top + Vector3(0, 0, 0.004), Vector3(0, 1, 1)], [b.lerp(top, 0.55) + Vector3(0, 0, 0.004), Vector3.BACK], [b, Vector3.BACK]]:
		var out: Vector3 = q[1].normalized() * 0.0010
		var p: Vector3 = q[0]
		var w := Vector3(0.0065, 0, 0)
		rows.append(PackedVector3Array([p + out - w, p + out + w, p + out + w, p - out + w, p - out + w, p - out - w, p - out - w, p + out - w, p + out - w]))
	return _plain(_skinned(rows, []))


## A ring round something flat that lies across, such as the tongue. It bends back by `bow` at the sides.
static func _flat_ring(at: Vector3, half: float, thick: float, bow: float) -> PackedVector3Array:
	var ring := PackedVector3Array()
	for i in 17:
		var a := i * TAU / 16
		var x := sin(a)
		ring.append(at + Vector3(x * half, 0, -cos(a) * thick - x * x * bow))
	return ring


## Adds something made round the Y axis, with that axis along `out`.
func _add(arrays: Array, m: Material, at: Vector3, out: Vector3) -> void:
	var xf := Transform3D(Basis(Quaternion(Vector3.UP, out)), at)
	arrays[Mesh.ARRAY_VERTEX] = xf * (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array)
	arrays[Mesh.ARRAY_NORMAL] = Transform3D(xf.basis, Vector3.ZERO) * (arrays[Mesh.ARRAY_NORMAL] as PackedVector3Array)
	_pieces.append([arrays, m])


# --- meshes ---

## A surface through rows of points, shaded as one curve. Seen from outside, the points run to the left and
## the rows upwards. The colours are one for each point, or `c` for all.
static func _skinned(rows: Array[PackedVector3Array], colors: PackedColorArray, c := Color.WHITE) -> Array:
	var ups := _normals(rows)
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var indices := PackedInt32Array()
	var w := rows[0].size()
	for j in rows.size():
		verts.append_array(rows[j])
		normals.append_array(ups[j])
		if j == rows.size() - 1:
			break
		for i in w - 1:
			# Where two points are the same, half of the square has no area, or all of it.
			var k := j * w + i
			var low := rows[j][i] != rows[j][i + 1]
			var high := rows[j + 1][i] != rows[j + 1][i + 1]
			if low and rows[j][i] != rows[j + 1][i]:
				indices.append_array(PackedInt32Array([k, k + 1, k + w]))
			if high and rows[j][i + 1] != rows[j + 1][i + 1]:
				indices.append_array(PackedInt32Array([k + 1, k + w + 1, k + w]))
	if colors.is_empty():
		colors.resize(verts.size())
		colors.fill(c)
	return _arrays(verts, normals, colors, indices)


static func _normals(rows: Array[PackedVector3Array]) -> Array[PackedVector3Array]:
	var h := rows.size()
	var w := rows[0].size()
	var out: Array[PackedVector3Array] = []
	for row in rows:
		var blank := PackedVector3Array()
		blank.resize(w)
		out.append(blank)
	for j in h - 1:
		for i in w - 1:
			var n := (rows[j + 1][i + 1] - rows[j][i]).cross(rows[j][i + 1] - rows[j + 1][i])
			for c: Vector2i in [Vector2i(i, j), Vector2i(i + 1, j), Vector2i(i, j + 1), Vector2i(i + 1, j + 1)]:
				out[c.y][c.x] += n
	for j in h:
		# Rows that go all the way round are smooth across the join too.
		if rows[j][0].is_equal_approx(rows[j][w - 1]) and not rows[j][0].is_equal_approx(rows[j][1]):
			out[j][0] += out[j][w - 1]
			out[j][w - 1] = out[j][0]
		for i in w:
			out[j][i] = out[j][i].normalized()
	return out


static func _arrays(verts: PackedVector3Array, normals: PackedVector3Array, colors: PackedColorArray, indices: PackedInt32Array) -> Array:
	var out := []
	out.resize(Mesh.ARRAY_MAX)
	out[Mesh.ARRAY_VERTEX] = verts
	out[Mesh.ARRAY_NORMAL] = normals
	out[Mesh.ARRAY_COLOR] = colors
	out[Mesh.ARRAY_INDEX] = indices
	return out


## Without colours of its own, so that it takes that of its material.
static func _plain(arrays: Array) -> Array:
	arrays[Mesh.ARRAY_COLOR] = null
	return arrays


## The other boot of the pair.
static func _mirrored(arrays: Array) -> Array:
	var flip := Transform3D(Basis.from_scale(Vector3(-1, 1, 1)), Vector3.ZERO)
	var out := arrays.duplicate()
	out[Mesh.ARRAY_VERTEX] = flip * (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array)
	out[Mesh.ARRAY_NORMAL] = flip * (arrays[Mesh.ARRAY_NORMAL] as PackedVector3Array)
	# Turned inside out by that, so the corners go the other way round.
	var order: PackedInt32Array = PackedInt32Array(range(arrays[Mesh.ARRAY_VERTEX].size())) if arrays[Mesh.ARRAY_INDEX] == null else arrays[Mesh.ARRAY_INDEX].duplicate()
	for i in range(0, order.size(), 3):
		var k := order[i]
		order[i] = order[i + 1]
		order[i + 1] = k
	out[Mesh.ARRAY_INDEX] = order
	return out
