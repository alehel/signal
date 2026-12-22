class_name Coats
extends RefCounted
## The coats on the rail in the hall: a long green one of wool, a quilted red jacket with a hood
## and a dark blue pea coat.
##
## Each hangs on its hook by the loop inside the neck. So you see the back of it, the shoulders
## have slumped, the cloth falls in folds from that one point, and the open front is at the wall.
## `_skin()` gives the points of the cloth, and what is sewn on follows that.

## The cloth from the neck down: metres below it, half the width, half the depth, and how far
## from the wall the middle of the back is.
const SHAPE := [[0.0, 0.066, 0.034, 0.100], [0.04, 0.076, 0.040, 0.108], [0.10, 0.098, 0.048, 0.120], [0.18, 0.124, 0.058, 0.132], [0.28, 0.142, 0.064, 0.138], [0.42, 0.150, 0.066, 0.136], [0.66, 0.154, 0.066, 0.132], [1.0, 0.164, 0.068, 0.134]]
const AROUND := 72  ## Points around a whole turn.
const EDGE := 0.15  ## Where the open front begins, on both sides, as a part of the turn.
const NECK := 1.728 ## Height of the seam of the collar, right at the loop.

var _st: Station
var _long := 1.0    ## Of the coat that is being made.
var _seed := 0.0
var _quilt := 0.0   ## How high each quilted band is, or 0.
var _n: Node3D


func _init(station: Station) -> void:
	_st = station


## Hangs them on the rail: `hooks` are the places along it.
func build(rail: Node3D, hooks: Array) -> void:
	var horn := _st._mat(Color("2a211b"), 0.4)

	# Green wool, down to the knees, with a half belt and a vent.
	var wool := _st._grained(Color("5c6b4c"), "carpet", 6.0)
	var shade := _st._grained(Color("4c593f"), "carpet", 6.0)
	_start(rail, hooks[0], 0.98, 1.3)
	_cloth(wool, _st._mat(Color("4a3f33"), 0.5))
	_sleeves(wool, 0.62, 0.0)
	_collar(wool, 0.062, 0.030)
	_panel(0.496, 0.504, 0.07, 0.66, 0.0035, wool)
	_panel(0.494, 0.512, 0.66, 0.985, 0.007, shade)
	_panel(0.385, 0.615, 0.400, 0.448, 0.013, _st._grained(Color("3c4632"), "carpet", 6.0))
	for u: float in [0.405, 0.595]:
		_button(u, 0.424, 0.0115, horn)

	# A quilted jacket with a hood.
	var nylon := _st._mat(Color("8a4334"), 0.55)
	var trim := _st._mat(Color("37302e"), 0.7)
	_start(rail, hooks[1], 0.70, 4.1)
	_quilt = 0.075
	_cloth(nylon, trim)
	_sleeves(nylon, 0.56, 0.055)
	_panel(EDGE + 0.01, 0.99 - EDGE, 0.945, 1.0, 0.007, trim)
	_quilt = 0.0
	_collar(nylon, 0.030, 0.034)
	_hood(nylon, trim)

	# The pea coat, with a wide collar.
	var navy := _st._grained(Color("445673"), "carpet", 6.0)
	_start(rail, hooks[2], 0.84, 7.7)
	_cloth(navy, _st._mat(Color("6b5548"), 0.5))
	_sleeves(navy, 0.61, 0.0)
	_collar(navy, 0.088, 0.030)
	_panel(0.497, 0.503, 0.09, 0.62, 0.0035, navy)
	_panel(0.488, 0.506, 0.62, 0.985, 0.007, navy)


func _start(rail: Node3D, x: float, long: float, seed_: float) -> void:
	_n = Node3D.new()
	rail.add_child(_n)
	_n.position = Vector3(x, 0, 0)
	_long = long
	_seed = seed_
	_quilt = 0.0


## A point on the coat. `u` goes round it: 0.5 is the middle of its back, which is towards you, 0.25
## the side to your left, and 0 the wall. `down` is metres below the neck.
func _skin(u: float, down: float, out := 0.0) -> Vector3:
	var k := 1
	while k < SHAPE.size() - 1 and down > SHAPE[k][0]:
		k += 1
	var a: Array = SHAPE[k - 1]
	var b: Array = SHAPE[k]
	var part := smoothstep(0.0, 1.0, (down - a[0]) / (b[0] - a[0])) * 0.35 + 0.65 * clampf((down - a[0]) / (b[0] - a[0]), 0.0, 1.0)
	var size := Vector2(lerpf(a[1], b[1], part), lerpf(a[2], b[2], part))
	var turn := u * TAU
	# The folds start at the loop and spread out from there. Some reach the hem, some don't.
	var loose := smoothstep(0.02, 0.22, down)
	var fold := 0.60 * sin(turn * 6.0 + _seed + down * 0.7) + 0.35 * sin(turn * 9.0 + _seed * 1.7 - down * 1.1) * (1.0 - 0.5 * smoothstep(0.3, 0.8, down)) + 0.30 * sin(turn * 3.0 + _seed * 2.3)
	fold = signf(fold) * pow(absf(fold), 0.85)
	var deep := 0.17 * loose
	var r := 1.0 + deep * fold
	if _quilt > 0.0:
		r = 1.0 + 0.45 * deep * fold + 0.11 * sqrt(absf(sin(down / _quilt * PI))) * smoothstep(0.03, 0.10, down)
	var at := Vector2(-sin(turn) * size.x, -cos(turn) * size.y) * r + Vector2(-sin(turn), -cos(turn)) * out
	# Only the loop holds it, so the neck sags on both sides of that.
	var sag := 0.052 * pow(absf(sin(turn)), 2.2) * (1.0 - smoothstep(0.0, 0.40, down))
	if cos(turn) > 0.0:
		sag = 0.052 * (1.0 + 0.8 * cos(turn)) * (1.0 - smoothstep(0.0, 0.40, down))
	var hem := 0.014 * sin(turn * 2.0 + _seed) * smoothstep(0.2, 0.8, down)
	return Vector3(at.x + 0.022 * sin(_seed) * down, NECK - down - sag + hem, maxf(0.006, lerpf(a[3], b[3], part) - size.y + at.y))


## The rows of a grid over a part of the coat.
func _rows(us: Array, downs: Array, outs: Callable) -> Array[PackedVector3Array]:
	var rows: Array[PackedVector3Array] = []
	for j in downs.size():
		var row := PackedVector3Array()
		for i in us.size():
			row.append(_skin(us[i], downs[j], outs.call(i, j)))
		rows.append(row)
	return rows


static func _steps(from: float, to: float, count: int) -> Array:
	return range(count + 1).map(func(i: int) -> float: return lerpf(from, to, float(i) / count))


## The body: the cloth, and its lining a little inside of that.
func _cloth(m: Material, lining: Material) -> void:
	var us := _steps(EDGE, 1.0 - EDGE, AROUND)
	var downs := _steps(0.0, _long, 90 if _quilt > 0.0 else 44)
	var outer := _rows(us, downs, func(_i: int, _j: int) -> float: return 0.0)
	var inner := _rows(us, downs, func(_i: int, _j: int) -> float: return -0.006)
	outer.append(inner[-1])  # the hem
	_st._mesh(Shapes.grid(outer, 0.2, true), m, Vector3.ZERO, _n)
	for row in inner:
		row.reverse()
	_st._mesh(Shapes.grid(inner, 0.2, true), lining, Vector3.ZERO, _n)
	# The loop, over the hook.
	_st._mesh(Shapes.tube([Vector3(-0.018, NECK - 0.020, 0.092), Vector3(-0.010, NECK - 0.006, 0.076), Vector3(0, NECK + 0.004, 0.064), Vector3(0.010, NECK - 0.006, 0.076), Vector3(0.018, NECK - 0.020, 0.092)], 0.0022, 4, 6), lining, Vector3.ZERO, _n)


## Closes the end of a sleeve.
static func _lid(ring: PackedVector3Array) -> Array:
	var middle := Vector3.ZERO
	for p in ring:
		middle += p / ring.size()
	var centre := PackedVector3Array()
	centre.resize(ring.size())
	centre.fill(middle)
	var rows: Array[PackedVector3Array] = [ring, centre]
	return Shapes.grid(rows, 0.2, true)


## Two sleeves. The shoulders have dropped, so they hang straight down at the sides, half behind.
## A `cuff` is a tight band at the end, as high as that.
func _sleeves(m: Material, long: float, cuff: float) -> void:
	const TURNS := 22
	for side: float in [-1.0, 1.0]:
		var rows: Array[PackedVector3Array] = []
		var count := 60 if _quilt > 0.0 else 34
		var body := long - cuff
		for j in count + 1:
			var t := float(j) / count
			var down := t * body
			# The top of it is inside the coat and follows the slope of the shoulder.
			var x := side * lerpf(0.082, 0.147 + 0.008 * sin(_seed + side), 1.0 - pow(1.0 - minf(t / 0.40, 1.0), 1.8))
			x -= side * 0.010 * smoothstep(0.5, 1.0, t)
			var z := lerpf(0.078, 0.062, smoothstep(0.0, 0.5, t)) + 0.012 * sin(t * 5.0 + _seed + side)
			var r := lerpf(0.050, 0.041, t) * sqrt(smoothstep(-0.004, 0.20, t))
			if _quilt > 0.0:
				r *= 0.94 + 0.17 * sqrt(absf(sin(down / 0.070 * PI)))
			var row := PackedVector3Array()
			for i in TURNS + 1:
				var turn := i * TAU / TURNS
				var crease := 0.055 * sin(t * 46.0 + turn * 1.0 + _seed) * exp(-pow((t - 0.50) / 0.16, 2.0)) + 0.05 * sin(turn * 3.0 + _seed + side) * smoothstep(0.2, 1.0, t)
				if _quilt > 0.0:
					crease *= 0.4
				row.append(Vector3(x - sin(turn) * r * (1.0 + crease), NECK - 0.105 - down, maxf(0.008, z - cos(turn) * r * 0.92 * (1.0 + crease))))
			rows.append(row)
		_st._mesh(Shapes.grid(rows, 0.2, true), m, Vector3.ZERO, _n)
		var end := rows[-1]
		var middle := Vector3.ZERO
		for p in end.slice(1):
			middle += p / TURNS
		if cuff > 0.0:
			var band: Array[PackedVector3Array] = []
			for q: Array in [[0.90, 0.004], [0.74, -0.006], [0.72, -cuff * 0.5], [0.74, -cuff]]:
				var row := PackedVector3Array()
				for p in end:
					row.append(middle + (p - middle) * q[0] + Vector3(0, q[1], 0))
				band.append(row)
			_st._mesh(Shapes.grid(band, 0.4, true), _st._mat(Color("37302e"), 0.7), Vector3.ZERO, _n)
			end = band[-1]
		else:
			# A seam near the end of a sleeve without one.
			var seam: Array[PackedVector3Array] = []
			for q: Array in [[1.0, 0.060], [1.075, 0.058], [1.085, 0.030], [1.075, 0.0], [0.98, -0.002]]:
				var row := PackedVector3Array()
				for p in end:
					row.append(middle + (p - middle) * q[0] + Vector3(0, q[1], 0))
				seam.append(row)
			_st._mesh(Shapes.grid(seam, 0.5, true), m, Vector3.ZERO, _n)
			end = seam[-1]
		_st._mesh(_lid(end), _st._mat(Color("1d1b1a")), Vector3.ZERO, _n)


## A collar that stands up `high` over the hook and folds over, down to `fall` below its seam.
func _collar(m: Material, fall: float, high: float) -> void:
	var rows: Array[PackedVector3Array] = []
	const COLS := 40
	for q: Array in [[0.0, -0.004], [0.9, -0.003], [1.08, 0.003], [1.0, 0.010], [0.5, 0.014], [0.0, 0.016], [-0.5, 0.017], [-0.96, 0.017], [-1.02, 0.012], [-0.96, 0.004]]:
		var row := PackedVector3Array()
		for i in COLS + 1:
			var side := 2.0 * i / COLS - 1.0
			var u := 0.5 + 0.31 * side
			# The corners are longer, and stand off a little.
			var corner := smoothstep(0.55, 1.0, absf(side))
			var y: float = q[0] * (high * (1.0 - 0.35 * corner) if q[0] > 0.0 else fall * (1.0 + 0.35 * corner))
			var p := _skin(u, maxf(0.0, -y), q[1] + 0.003 * sin(side * 7.0 + _seed) * maxf(0.0, -q[0]))
			p.y += maxf(0.0, y)
			row.append(p)
		rows.append(row)
	_st._mesh(Shapes.grid(rows, 0.35), m, Vector3.ZERO, _n)


## An empty hood, slumped on the back below the collar.
func _hood(m: Material, trim: Material) -> void:
	const COLS := 28
	const ROWS := 26
	var at := func(side: float, t: float, lift: float) -> Vector3:
		var wide := 0.215 * pow(sin(PI * clampf(0.10 + 0.90 * t, 0.0, 1.0)), 0.55)
		var full := (1.0 - pow(absf(side), 2.6)) * pow(sin(PI * pow(t, 1.25)), 0.7)
		var crease := 0.007 * sin(t * 17.0 + side * side * 5.0) * full
		return _skin(0.5 + wide * side, 0.012 + 0.235 * t, lift + 0.050 * full + crease)
	var rows: Array[PackedVector3Array] = []
	for j in ROWS + 1:
		var row := PackedVector3Array()
		for i in COLS + 1:
			row.append(at.call(2.0 * i / COLS - 1.0, float(j) / ROWS, 0.004))
		rows.append(row)
	_st._mesh(Shapes.grid(rows, 0.3, true), m, Vector3.ZERO, _n)
	# The seam over the middle of it.
	var seam := []
	for j in 13:
		seam.append(at.call(0.0, 0.10 + 0.84 * j / 12.0, 0.0042))
	_st._mesh(Shapes.tube(seam, 0.0018, 3, 6), trim, Vector3.ZERO, _n)


## Something flat that is sewn on: from `u` to `to_u` around the coat and from `down` to `to_down`,
## `thick` over it.
func _panel(u: float, to_u: float, down: float, to_down: float, thick: float, m: Material) -> void:
	var across := maxi(4, ceili((to_u - u) * AROUND * 1.5))
	var along := maxi(4, ceili((to_down - down) / 0.015))
	var us := [u] + _steps(u + 0.0015, to_u - 0.0015, across) + [to_u]
	var downs := [down] + _steps(down + 0.002, to_down - 0.002, along) + [to_down]
	# Fractions of the coat for one that runs along all of it, and metres for the others.
	if to_down > 0.9:
		downs = downs.map(func(v: float) -> float: return v * _long)
	var rows := _rows(us, downs, func(i: int, j: int) -> float: return 0.0 if i in [0, us.size() - 1] or j in [0, downs.size() - 1] else thick)
	_st._mesh(Shapes.grid(rows, 0.6, true), m, Vector3.ZERO, _n)


func _button(u: float, down: float, r: float, m: Material) -> void:
	var at := _skin(u, down, 0.012)
	var out := (_skin(u + 0.01, down) - _skin(u - 0.01, down)).cross(_skin(u, down - 0.01) - _skin(u, down + 0.01)).normalized()
	var b := _st._mesh(Shapes.lathe([[r, 0.0], [r, 0.0025], [r * 0.82, 0.0042], [r * 0.6, 0.0032], [0.0, 0.0030]], 18), m, at, _n)
	b.quaternion = Quaternion(Vector3.UP, out)
