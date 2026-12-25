class_name Lockers
extends RefCounted
## Two lockers of sheet steel, for those on the rota. Each has a card with a name. One is locked, and a
## scarf is caught in the door of the other. The wall is at z = 0.

const LOCKER := Vector3(0.514, 1.80, 0.420)
const RIM := 0.4205  ## How far the rim of a locker door is from the wall,
const FIELD := 0.4165  ## and the panel that is pressed in.
const LATCH := Vector2(0.163, 1.03)
const SHEET := Vector2i(384, 256)
const NAME_CARDS := Rect2(0, 0, 160, 68)  ## The first; the other is below it.
const SATURN := Rect2(176, 4, 176, 176)
const MAKER := Rect2(132, 196, 160, 40)

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var prints := _ws._drawn(SHEET, _draw_sheet.bind(_ws))
	_ws._box(Vector3(0.98, 0.08, 0.375), Vector3(0, 0.04, 0.19), _ws._mat(Color("2a302e")), n, 0.002)
	for i in 2:
		var locker := Node3D.new()
		n.add_child(locker)
		locker.position.x = (i - 0.5) * 0.516  # a dark seam of 2 mm between them
		_build_locker(i, locker, prints)
	_build_padlock(Vector3(-0.258 + LATCH.x, LATCH.y, FIELD), n)
	_build_scarf(Vector3(0.258, 0, 0), n)
	_ws._quad(Vector2(1.20, 0.60), Vector3(0, 0.0042, 0.24), _ws._blob, n).rotation.x = -PI * 0.5


## Folded from sheet steel: a carcass with a frame round its mouth, and a door set in the frame
## with 3 mm to spare. The door has a rim, and a panel that is pressed in.
func _build_locker(i: int, n: Node3D, prints: StandardMaterial3D) -> void:
	var body := _ws._mat(Color("5f6e68"), 0.5)
	var paint := _ws._mat(Color("6f7f78"), 0.5)
	var gap := _ws._mat(Color("1b201e"))
	var w := LOCKER.x
	var h := LOCKER.y
	var middle := Vector3(0, 0.08 + h * 0.5, 0)
	_ws._mesh(Shapes.loft([[w - 0.048, h - 0.060, 0.004, 0.400], [w - 0.048, h - 0.060, 0.004, 0.418], [w - 0.051, h - 0.063, 0.005, LOCKER.z],
		[w - 0.005, h - 0.005, 0.003, LOCKER.z], [w, h, 0.005, LOCKER.z - 0.0025], [w, h, 0.005, 0.0]], false, false), body, middle, n)
	_ws._quad(Vector2(w - 0.04, h - 0.05), middle + Vector3(0, 0, 0.401), gap, n)
	# The top is a lid with a lip.
	_ws._mesh(Shapes.loft([[w - 0.004, 0.428, 0.006, 0.0045], [w, 0.432, 0.008, 0.002], [w, 0.432, 0.008, -0.016], [w - 0.004, 0.428, 0.006, -0.018]]),
		body, Vector3(0, 1.880, 0.216), n).rotation.x = -PI * 0.5

	var d := Vector2(w - 0.054, h - 0.066)
	var p := d - Vector2(0.068, 0.068)
	_ws._mesh(Shapes.loft([[p.x, p.y, 0.008, FIELD], [p.x + 0.007, p.y + 0.007, 0.011, RIM], [d.x - 0.005, d.y - 0.005, 0.004, RIM],
		[d.x, d.y, 0.006, RIM - 0.0025], [d.x, d.y, 0.006, 0.403]], false, false), paint, middle, n)
	# Boots and elbows have left their marks: x, y, how wide and how deep.
	var dents: Array = [[Vector3(-0.05, 0.62, 0.055), 0.0110], [Vector3(0.045, 0.555, 0.036), 0.0060]] if i == 0 else [[Vector3(-0.08, 0.80, 0.050), 0.0090]]
	var pressed := func(q: Vector2) -> Vector3:
		var at := Vector3((q.x - 0.5) * p.x, middle.y + (0.5 - q.y) * p.y, FIELD)
		for dent: Array in dents:
			at.z -= dent[1] * exp(-Vector2(at.x - dent[0].x, at.y - dent[0].y).length_squared() / (dent[0].z * dent[0].z))
		return at
	_ws._mesh(Shapes.printed(pressed, Vector2i(12, 60), Rect2()), paint, Vector3.ZERO, n)

	for low: float in [1.590, 0.265]:
		for k in 5:
			_louvre(Vector3(0, low + k * 0.032, FIELD), 0.110, paint, gap, n)
			if low < 1.0:
				# You see these from above, where the hood hides the slit but not its shadow.
				_ws._box(Vector3(0.206, 0.0070, 0.0008), Vector3(0, low + k * 0.032 - 0.0155, FIELD + 0.0006), _ws._mat(Color("4a5652"), 0.5), n, 0.0)
	# Three hinges, each of three knuckles on a pin.
	for y: float in [0.30, 0.98, 1.66]:
		var hinge := []
		for k in 3:
			var foot := -0.036 + k * 0.024
			hinge.append_array([[0.0045, foot], [0.0062, foot + 0.0012], [0.0062, foot + 0.0228], [0.0045, foot + 0.024]])
		_ws._mesh(Shapes.lathe([[0.0, -0.036]] + hinge + [[0.0, 0.036]], 10), body, Vector3(-d.x * 0.5 - 0.0015, y, 0.4215), n)

	_ws._mesh(Shapes.halo(Vector2(0.076, 0.034), 0.009, 0.6), _ws._blob, Vector3(0.001, 1.497, FIELD + 0.0004), n)
	# The card slides into a holder from above.
	_ws._mesh(Shapes.sheet(Vector2(0.074, 0.0315), _ws._portion(Rect2(NAME_CARDS.position + Vector2(0, i * NAME_CARDS.size.y), NAME_CARDS.size).grow(-2.0), SHEET), _ws._level, 1),
		prints, Vector3(0, 1.500 + i * 0.001, FIELD + 0.0012), n)
	_ws._box(Vector3(0.082, 0.0060, 0.0034), Vector3(0, 1.4820, FIELD + 0.0017), _ws._mat(Color("b4b8ba"), 0.25), n, 0.0012)
	for x: float in [-0.0385, 0.0385]:
		_ws._box(Vector3(0.0060, 0.0400, 0.0034), Vector3(x, 1.4990, FIELD + 0.0017), _ws._mat(Color("b4b8ba"), 0.25), n, 0.0012)
		_small_screw(Vector3(x * 1.26, 1.500, FIELD), 0.0032, n)
		_ws._box(Vector3(0.0135, 0.0095, 0.0014), Vector3(x * 1.23, 1.500, FIELD + 0.0004), _ws._mat(Color("b4b8ba"), 0.25), n, 0.0005)
	_ws._mesh(Shapes.sheet(Vector2(0.048, 0.012), _ws._portion(MAKER, SHEET), _ws._level, 1), prints, Vector3(-0.165, 1.8305, RIM + 0.0006), n)

	_build_latch(Vector3(LATCH.x, LATCH.y, FIELD), n)
	if i == 1:
		_ws._mesh(Shapes.disc(0.041, _ws._portion(SATURN, SHEET), 32), prints, Vector3(-0.105, 1.36, FIELD + 0.0008), n)


## A slit that is pressed out into a small hood, open below.
func _louvre(at: Vector3, half: float, m: Material, gap: Material, parent: Node3D) -> void:
	var rows: Array[PackedVector3Array] = []
	for p: Vector2 in [Vector2(0.0110, 0.0), Vector2(0.0080, 0.0018), Vector2(-0.0050, 0.0078), Vector2(-0.0075, 0.0080), Vector2(-0.0085, 0.0066), Vector2(-0.0070, 0.0050)]:
		var row := PackedVector3Array()
		for k: float in [-1.0, -0.985, -0.95, -0.89, 0.89, 0.95, 0.985, 1.0]:
			var deep := sqrt(maxf(0.0, 1.0 - pow(maxf(0.0, (absf(k) - 0.89) / 0.11), 2.0)))
			row.append(Vector3(k * half, lerpf(0.004, p.x, 0.35 + 0.65 * deep), p.y * deep))
		rows.append(row)
	_ws._mesh(Shapes.grid(rows), m, at, parent)
	_ws._box(Vector3(half * 1.86, 0.0080, 0.0008), at + Vector3(0, -0.0085, 0.0006), gap, parent, 0.0)


## A screw with a slot, no bigger than it has to be. There are many.
func _small_screw(at: Vector3, r: float, parent: Node3D) -> void:
	_ws._turned([[r, 0.0], [r * 0.8, r * 0.4], [0.0, r * 0.5]], at + Vector3(0, 0, 0.0008), _ws._mat(Color("b4b8ba"), 0.25), parent, 8)
	_ws._box(Vector3(r * 1.5, r * 0.35, r * 0.2), at + Vector3(0, 0, 0.0008 + r * 0.45), _ws._mat(Color("2a302e")), parent, 0.0).rotation.z = at.x * 41.0 + at.y * 67.0


## A handle that turns, and drops over an eye that takes a padlock.
func _build_latch(at: Vector3, parent: Node3D) -> void:
	var n := Node3D.new()
	parent.add_child(n)
	n.position = at
	_ws._mesh(Shapes.loft([[0.033, 0.121, 0.0075, 0.0032], [0.036, 0.124, 0.009, 0.0018], [0.036, 0.124, 0.009, 0.0]], true, false), _ws._mat(Color("b4b8ba"), 0.25), Vector3(0, -0.018, 0), n)
	_ws._mesh(Shapes.halo(Vector2(0.026, 0.112), 0.012, 0.6), _ws._blob, Vector3(0.001, -0.021, 0.0006), n)
	for y: float in [0.034, -0.071]:
		_small_screw(Vector3(0, y, 0.0026), 0.0042, n)
	_ws._turned([[0.0150, 0.0030], [0.0150, 0.0060], [0.0125, 0.0075], [0.0125, 0.0100]], Vector3.ZERO, _ws._mat(Color("b4b8ba"), 0.25), n, 20)
	# From the boss down to the tip.
	_ws._mesh(Shapes.loft([[0.0230, 0.0065, 0.0030, 0.0125], [0.0265, 0.0085, 0.0040, 0.0090], [0.0255, 0.0085, 0.0040, -0.0060], [0.0165, 0.0070, 0.0032, -0.0220],
		[0.0165, 0.0060, 0.0028, -0.0540], [0.0140, 0.0045, 0.0020, -0.0585]], true, true, true), _ws._mat(Color("b4b8ba"), 0.25), Vector3(0, 0, 0.0138), n).rotation.x = -PI * 0.5
	_ws._box(Vector3(0.0062, 0.0230, 0.0006), Vector3(0, -0.0430, 0.0170), _ws._mat(Color("1b201e")), n, 0.0)
	var eye := [Vector3(0, -0.0350, 0.004), Vector3(0, -0.0350, 0.0235)]
	for q in Shapes.arc(Vector2(-0.0430, 0.0235), 0.0080, 0.0, 2.0, 6):
		eye.append(Vector3(0, q.x, q.y))
	eye.append(Vector3(0, -0.0510, 0.004))
	_ws._mesh(Shapes.tube(eye, 0.0019, 1, 6), _ws._mat(Color("b4b8ba"), 0.25), Vector3.ZERO, n)


## Hangs from the eye of a latch at `at`.
func _build_padlock(at: Vector3, parent: Node3D) -> void:
	var lock := Node3D.new()
	parent.add_child(lock)
	lock.position = at + Vector3(0, -0.0462, 0.0225)
	lock.rotation.z = 0.05
	_ws._mesh(Shapes.halo(Vector2(0.026, 0.020), 0.013, 0.7), _ws._blob, Vector3(0.002, -0.046, -0.0212), lock)
	var brass := _ws._mat(Color("9a8250"), 0.25)
	var bow := [Vector3(-0.0115, -0.030, 0), Vector3(-0.0115, -0.0115, 0)]
	for q in Shapes.arc(Vector2(0, -0.0115), 0.0115, 2.0, 0.0, 8):
		bow.append(Vector3(q.x, q.y, 0))
	bow.append(Vector3(0.0115, -0.030, 0))
	_ws._mesh(Shapes.tube(bow, 0.0028, 1, 8), _ws._mat(Color("b4b8ba"), 0.25), Vector3.ZERO, lock)
	_ws._mesh(Shapes.loft([[0.0350, 0.0300, 0.0050, 0.0072], [0.0385, 0.0335, 0.0065, 0.0055], [0.0385, 0.0335, 0.0065, -0.0055], [0.0350, 0.0300, 0.0050, -0.0072]]),
		brass, Vector3(0, -0.0405, 0), lock)
	# The bottom third is a cap, and the maker is stamped in an oval.
	_ws._box(Vector3(0.0392, 0.0013, 0.0118), Vector3(0, -0.0500, 0), _ws._mat(Color("5c4a26")), lock, 0.0)
	_ws._mesh(Shapes.loft([[0.0195, 0.0095, 0.0047, 0.0080], [0.0210, 0.0110, 0.0054, 0.0068]], true, false), brass, Vector3(0, -0.0370, 0), lock)


## The end of somebody's scarf, caught in the door.
func _build_scarf(at: Vector3, parent: Node3D) -> void:
	var path := [Vector3(0.2310, 0.690, 0.412), Vector3(0.2290, 0.692, 0.428), Vector3(0.2240, 0.672, 0.4375), Vector3(0.2170, 0.630, 0.4350), Vector3(0.2120, 0.560, 0.4320),
		Vector3(0.2090, 0.480, 0.4315), Vector3(0.2080, 0.400, 0.4315)]
	var folds := func(along: float, around: float) -> Vector2:
		var a := (around * 2.0 - 1.0) * PI
		var open := smoothstep(0.0, 0.75, along)
		var x := sin(a) * lerpf(0.0080, 0.044, open)
		var fold := cos(sin(a) * 7.5 + 0.8 + along * 0.7) * 0.0042 * (1.0 - 0.45 * along) * smoothstep(0.1, 0.35, along)
		return Vector2(x, cos(a) * lerpf(0.017, 0.0048, smoothstep(0.0, 0.4, along)) + (fold if absf(a) < PI * 0.5 else 0.0) * absf(cos(a)))
	const AROUND := 32
	var cloth := Shapes.swept(path, 6, AROUND, folds)
	var red := Color("7d3029")
	var cream := Color("b9b099")
	var colors := PackedColorArray()
	for v in (cloth[Mesh.ARRAY_VERTEX] as PackedVector3Array).size():
		# Six points to each cell of the grid. It is darker down in the folds.
		var row := v / 6 / AROUND
		var cell: int = v / 6 % AROUND + [0, 1, 1, 0, 1, 0][v % 6]
		var deep := 0.5 - 0.5 * cos(sin((cell * 2.0 / AROUND - 1.0) * PI) * 7.5 + 0.8 + row * 0.02)
		colors.append((cream if row in [14, 15, 18, 19, 27, 28, 31, 32] else red).darkened(0.34 * deep))
	cloth[Mesh.ARRAY_COLOR] = colors
	_ws._mesh(cloth, _ws._mat(Color.WHITE), at, parent)
	for i in 8:
		var x := 0.2080 + (i - 3.5) * 0.0112
		var foot := Vector3(x + sin(i * 2.3) * 0.0025, 0.356 + sin(i * 4.1) * 0.003, 0.4305)
		_ws._rod(at + Vector3(x, 0.402, 0.4315), at + foot, 0.0026, _ws._mat([cream, red.darkened(0.1)][i % 2]), parent, 0.0040)
	_ws._mesh(Shapes.halo(Vector2(0.060, 0.22), 0.022, 0.6), _ws._blob, at + Vector3(0.206, 0.475, RIM + 0.0006), parent)


## The name cards, the sticker and the maker's plates.
static func _draw_sheet(c: Control, ws: Workshop) -> void:
	var font := c.get_theme_default_font()
	var card := Color("d3cfb8")
	c.draw_rect(Rect2(Vector2.ZERO, c.size), card)
	for i in 2:
		var o := NAME_CARDS.position + Vector2(0, i * NAME_CARDS.size.y)
		c.draw_line(o + Vector2(42, 8), o + Vector2(42, 60), Color("8c2f2a"), 2.0)
		c.draw_string(font, o + Vector2(0, 48), str(i + 1), HORIZONTAL_ALIGNMENT_CENTER, 42, 36, Workshop.PRINT)
		c.draw_line(o + Vector2(50, 52), o + Vector2(152, 52), Color("a5a28f"), 1.5)
		Workshop.scrawl(c, ["Lind", "Okoro"][i], o + Vector2(54, 48), 21.0, Workshop.PEN)
	# From somebody's holiday, or a cereal box.
	var night := Color("22344f")
	var gold := Color("c39a4e")
	c.draw_rect(SATURN.grow(4), Color("cfc9b4"))
	var o := SATURN.get_center()
	c.draw_circle(o, 80, night, true, -1.0, true)
	for star: Array in [[-52, -30, 2.5], [-30, -56, 2.0], [40, -50, 3.0], [58, -14, 2.0], [-58, 22, 2.0], [16, -62, 1.8]]:
		c.draw_circle(o + Vector2(star[0], star[1]), star[2], card, true, -1.0, true)
	c.draw_set_transform(o + Vector2(0, -8), -0.35)
	var ring := func(from: float, to: float) -> void:
		var pts := PackedVector2Array()
		for k in 25:
			pts.append(Vector2.from_angle(lerpf(from, to, k / 24.0)) * Vector2(56, 14))
		c.draw_polyline(pts, Color("d9c48c"), 7.0, true)
	ring.call(PI, TAU)
	c.draw_circle(Vector2.ZERO, 31, gold, true, -1.0, true)
	c.draw_line(Vector2(-29, -8), Vector2(29, -8), gold.darkened(0.18), 5.0)
	c.draw_line(Vector2(-25, 14), Vector2(25, 14), gold.darkened(0.18), 5.0)
	ring.call(0.0, PI)
	c.draw_set_transform(Vector2.ZERO)
	ws._centred(c, "NIGHT OWL", o.y + 56, 120, 17, card, o.x - 60)
	c.draw_rect(MAKER.grow(4), Color("3a3b3a"))
	c.draw_string(font, MAKER.position + Vector2(0, 30), "CORVAL", HORIZONTAL_ALIGNMENT_CENTER, MAKER.size.x, 28, Color("c9c7b8"))
