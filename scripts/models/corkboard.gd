class_name Corkboard
extends RefCounted
## The corkboard, with everything the people here have pinned to it.

const SHEET := Vector2i(1024, 640)
const PAPERS := {
	"rota": Rect2(0, 0, 240, 320),
	"schedule": Rect2(244, 0, 240, 320),
	"calendar": Rect2(488, 0, 270, 405),
	"sky": Rect2(762, 0, 262, 230),
	"photo": Rect2(762, 234, 174, 120),
	"postcard": Rect2(762, 358, 174, 120),
	"spectrum": Rect2(0, 324, 310, 230),
	"strip": Rect2(0, 558, 412, 80),
	"again": Rect2(314, 324, 88, 88),
	"horn": Rect2(314, 416, 88, 88),
	"coffee": Rect2(406, 416, 88, 88),
	"people": Rect2(498, 410, 146, 88),
}
## Besides those in Charts.AROUND, for the small map.
const MORE_FIGURES := [
	[21.31, 62.6, 21.48, 70.6, 23.66, 77.6, 22.83, 66.2, 22.18, 58.2, 21.31, 62.6],  # Cepheus
	[17.94, 51.5, 17.51, 52.3, 17.54, 55.2, 17.89, 56.9, 17.94, 51.5], [17.89, 56.9, 19.21, 67.7, 17.15, 65.7, 16.40, 61.5],  # Draco
	[16.71, 38.9, 16.69, 31.6, 17.00, 30.9, 17.25, 36.8, 16.71, 38.9],  # Hercules
	[23.08, 15.2, 21.74, 9.9],  # Pegasus
]
## The brightest: right ascension, declination, and where the name goes beside the star.
const BRIGHT := {"Vega": [18.62, 38.8, -34, -7], "Deneb": [20.69, 45.3, -20, -9], "Altair": [19.85, 8.9, 9, 5]}

## The photos among the papers, by their names in Photos.ALL: where each is on the board, and its size.
var photos := {}
var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var size := Vector2(1.36, 0.96)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1994
	_ws._mesh(Shapes.halo(size - Vector2(0.01, 0.01), 0.035), _ws._blob, Vector3(0, -0.012, 0.0012), n)
	_ws._box(Vector3(1.29, 0.89, 0.016), Vector3(0, 0, 0.009), _ws._grained(Color("b98a5a"), "speck", 9.0), n, 0.0)
	# The frame: moulded, and mitred at the corners.
	var wood := _ws._mat(Color("7d5a3a"), 0.5)
	_ws._mesh(Shapes.loft([[1.288, 0.888, 0.0, 0.017], [1.288, 0.888, 0.0, 0.024], [1.294, 0.894, 0.0, 0.026]], false, false), _ws._mat(Color("4f3823"), 0.5), Vector3.ZERO, n)
	_ws._mesh(Shapes.loft([[1.294, 0.894, 0.0, 0.026], [1.302, 0.902, 0.0, 0.0315], [1.318, 0.918, 0.0, 0.034], [1.338, 0.938, 0.0, 0.034],
		[1.352, 0.952, 0.0, 0.031], [1.36, 0.96, 0.0, 0.025], [1.36, 0.96, 0.0, 0.0]], false, false), wood, Vector3.ZERO, n)
	for x in [-1.0, 1.0]:
		for y in [-1.0, 1.0]:
			_ws._box(Vector3(0.044, 0.0009, 0.0008), Vector3(x * 0.663, y * 0.463, 0.0341), _ws._mat(Color("3b2918")), n, 0.0).rotation.z = x * y * PI * 0.25
	# Darker and lighter crumbs in the cork.
	var tones := [Color("7c5530"), Color("8d6337"), Color("cda272")]
	for i in 120:
		var at := Vector3(rng.randf_range(-0.635, 0.635), rng.randf_range(-0.435, 0.435), 0.0174)
		_ws._quad(Vector2(rng.randf_range(0.003, 0.008), rng.randf_range(0.002, 0.005)), at, _ws._mat(tones[i % 3]), n).rotation.z = rng.randf() * PI

	# All the papers come from one drawn sheet. Only the right third shows from the door.
	var sheet := _ws._drawn(SHEET, _draw_sheet.bind(_ws), true, 2)
	var red := Color("b8392d")
	var blue := Color("3767a8")
	var yellow := Color("d0a02c")
	var white := Color("dcdac8")
	for p in [
		# [which, width, x, y, tilt, curl, pin]
		["rota", 0.21, 0.455, 0.215, -0.025, 0.013, red],
		["spectrum", 0.268, 0.452, -0.12, 0.03, 0.011, yellow],
		["horn", 0.076, 0.555, -0.335, -0.06, 0.012, null],
		["postcard", 0.15, 0.40, -0.345, -0.05, 0.006, blue],
		["schedule", 0.21, 0.185, 0.2, 0.02, 0.016, blue],
		["photo", 0.152, 0.165, -0.055, -0.045, 0.006, white],
		["again", 0.076, 0.235, -0.215, 0.07, 0.014, null],
		["sky", 0.225, -0.09, 0.265, 0.035, 0.010, red],
		["people", 0.13, -0.06, 0.06, -0.03, 0.005, yellow],
		["calendar", 0.24, -0.40, 0.165, 0.0, 0.008, red],
		["coffee", 0.076, -0.06, -0.085, -0.05, 0.013, null],
		["strip", 0.37, -0.27, -0.27, 0.02, 0.009, blue],
	]:
		var cut: Rect2 = PAPERS[p[0]]
		var dims: Vector2 = cut.size * (p[1] / cut.size.x)
		var paper := Node3D.new()
		n.add_child(paper)
		paper.position = Vector3(p[2], p[3], 0.0185)
		paper.rotation.z = p[4]
		var photo: String = {"photo": "crescent", "postcard": "earth"}.get(p[0], "")
		if photo:
			photos[photo] = [paper.transform, dims]
		var curl: float = p[5]
		var lean := rng.randf_range(-0.5, 0.5)
		# Held at the top: the bottom comes forward, its corners most of all.
		var lift := func(x: float, y: float) -> float:
			var t := (1.0 - y) * 0.5
			return curl * (t * t * (0.35 + 0.65 * x * x) * (1.0 + lean * x) + 0.12 * absf(x * x * x))
		_ws._mesh(Shapes.halo(dims - Vector2(0.006, 0.006), 0.012 + curl * 0.6, 0.75), _ws._blob, Vector3(0.002, -0.004 - curl * 0.5, 0), paper)
		_ws._mesh(Shapes.sheet(dims, _ws._portion(cut, SHEET), lift), sheet, Vector3(0, 0, 0.0016), paper)
		if p[6] == null:
			continue  # sticky notes need no pin
		var places := {"strip": [-0.45, 0.45], "people": [0.36], "spectrum": [0.33]}  # clear of the lettering
		for x in places.get(p[0], [0.0]):
			_push_pin(Vector3(x * dims.x + rng.randf_range(-0.004, 0.004), dims.y * 0.5 - 0.011, 0.0014), p[6], paper, rng)
	# Two spare pins, stuck in where there is room.
	for at in [Vector3(0.61, 0.395, 0.017), Vector3(0.592, 0.402, 0.017)]:
		_push_pin(at, white, n, rng)


func _push_pin(at: Vector3, c: Color, parent: Node3D, rng: RandomNumberGenerator) -> void:
	var pin := _ws._mesh(Shapes.lathe([[0.0056, 0.0], [0.0060, 0.0016], [0.0034, 0.0030], [0.0030, 0.0085], [0.0052, 0.0102], [0.0050, 0.0122], [0.0, 0.0130]], 9),
		_ws._mat(c, 0.3), at, parent)
	pin.rotation = Vector3(PI * 0.5 + rng.randf_range(-0.12, 0.2), 0, rng.randf_range(-0.15, 0.15))


static func _draw_sheet(c: Control, ws: Workshop) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Workshop.PAPER)
	var drawers := {
		"rota": _draw_rota, "schedule": _draw_schedule, "calendar": _draw_calendar, "sky": _draw_sky_map, "photo": _draw_snapshot,
		"postcard": _draw_postcard, "spectrum": _draw_spectrum, "strip": _draw_strip, "people": _draw_people,
	}
	for kind in drawers:
		var r: Rect2 = PAPERS[kind]
		c.draw_set_transform(r.position)
		drawers[kind].call(c, ws, r.size)
	c.draw_set_transform(Vector2.ZERO)
	for note in [["again", Color("e0cc5a"), ["dish 2", "slow in", "the cold"], 13.0], ["horn", Color("e2a9a0"), ["horn B", "loose!", "tell Moe"], 13.0],
		["coffee", Color("a9cbb0"), ["buy", "coffee", "(real)"], 13.0]]:
		var r: Rect2 = PAPERS[note[0]]
		c.draw_rect(r, note[1])
		c.draw_rect(Rect2(r.position, Vector2(r.size.x, 14)), Color(0, 0, 0, 0.05))  # the glued strip lies flat
		for i in 3:
			Workshop.scrawl(c, note[2][i], r.position + Vector2(8, 32 + i * 22), note[3], Workshop.PEN)


static func _draw_rota(c: Control, ws: Workshop, d: Vector2) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, d), Workshop.PAPER)
	ws._centred(c, "NIGHT SHIFT", 36, d.x, 27, Workshop.PRINT)
	ws._centred(c, "R.R.O.  10 - 16 October", 58, d.x, 15, Workshop.PRINT)
	var line := Color(Workshop.PRINT, 0.75)
	var rows := ["Mon", "Moe", "Tue", "Lind", "Wed", "Okoro", "Thu", "Vance", "Fri", "Lind", "Sat", "Moe", "Sun", "Okoro"]
	c.draw_rect(Rect2(18, 70, 60, 224), Color("c5cdc6"))
	for i in 8:
		c.draw_line(Vector2(18, 70 + i * 32), Vector2(222, 70 + i * 32), line, 1.6)
	for x in [18, 78, 222]:
		c.draw_line(Vector2(x, 70), Vector2(x, 294), line, 1.6)
	for i in 7:
		ws._write(c, rows[i * 2], Vector2(26, 93 + i * 32), 19, Workshop.PRINT)
		Workshop.scrawl(c, rows[i * 2 + 1], Vector2(92, 94 + i * 32), 16.0, Workshop.PEN)
	# Tonight.
	var ring := PackedVector2Array()
	for i in 34:
		var a := 0.4 + i * TAU / 30.0
		ring.append(Vector2(122 + cos(a) * (52 + i * 0.12), 214 + sin(a) * (17 + i * 0.05)))
	c.draw_polyline(ring, Workshop.RED_PEN, 2.4, true)


## From before the dish broke down. Nothing is booked for tonight: it has only just been mended.
static func _draw_schedule(c: Control, ws: Workshop, d: Vector2) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, d), Color("d5d6ca"))
	c.draw_rect(Rect2(0, 0, d.x, 40), Color("41586b"))
	ws._write(c, "OBSERVING", Vector2(12, 28), 22, Color("dfe3dc"))
	ws._write(c, "11/12", Vector2(180, 28), 18, Color("dfe3dc"))
	var plan := ["18:00", "Cas A", "18:45", "W51", "19:30", "HI survey 7", "20:30", "M31 map", "22:15", "SKY 07", "01:00", "3C 48", "05:30", "Stow dish"]
	for i in 7:
		var y := 66 + i * 28
		if i % 2 == 0:
			c.draw_rect(Rect2(8, y - 19, d.x - 16, 27), Color("c6cdc6"))
		ws._write(c, plan[i * 2], Vector2(16, y), 17, Workshop.PRINT)
		ws._write(c, plan[i * 2 + 1], Vector2(82, y), 17, Workshop.PRINT)
	c.draw_line(Vector2(79, 230), Vector2(160, 226), Workshop.RED_PEN, 2.4, true)
	Workshop.scrawl(c, "stay on it!", Vector2(100, 282), 17.0, Workshop.RED_PEN)
	c.draw_polyline(PackedVector2Array([Vector2(90, 280), Vector2(70, 268), Vector2(66, 246)]), Workshop.RED_PEN, 2.2, true)
	ws._write(c, "Wind limit 45 km/h", Vector2(16, 308), 13, Color(Workshop.PRINT, 0.8))


static func _draw_calendar(c: Control, ws: Workshop, d: Vector2) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, d), Workshop.PAPER)
	# The picture for the month: hills at dusk.
	var bands := [Color("5e7488"), Color("879293"), Color("b59f86"), Color("c9a578")]
	for i in 4:
		c.draw_rect(Rect2(10, 10 + i * 32, d.x - 20, 33), bands[i])
	c.draw_circle(Vector2(188, 104), 13, Color("e6d3a4"), true, -1.0, true)
	for hill in [[118.0, 16.0, 0.035, 0.6, Color("6d7a80")], [136.0, 10.0, 0.05, 2.1, Color("4c5f58")], [150.0, 6.0, 0.03, 4.0, Color("35473c")]]:
		var pts := PackedVector2Array()
		for i in 26:
			var x: float = 10 + i * (d.x - 20) / 25.0
			pts.append(Vector2(x, hill[0] - hill[1] * (sin(x * hill[2] + hill[3]) + 0.5 * sin(x * hill[2] * 2.7))))
		pts.append(Vector2(d.x - 10, 166))
		pts.append(Vector2(10, 166))
		c.draw_colored_polygon(pts, hill[4])
	# The wire it is bound with.
	for i in 16:
		c.draw_rect(Rect2(14 + i * 16, 172, 7, 10), Color("6f7173"))
	ws._write(c, "OCTOBER", Vector2(14, 210), 25, Color("8c2f2a"))
	ws._write(c, "1994", Vector2(200, 210), 25, Color("8c2f2a"))
	for i in 7:
		ws._centred(c, c.tr("SMTWTFS")[i], 232, 34, 15, Color("7a7467"), 16 + i * 34)
	c.draw_line(Vector2(14, 238), Vector2(d.x - 14, 238), Color("7a7467"), 1.5)
	# The first was a Saturday.
	for day in 31:
		var at := Vector2(16 + ((day + 6) % 7) * 34, 260 + ((day + 6) / 7) * 26)
		ws._centred(c, str(day + 1), at.y, 34, 18, Color("8c2f2a") if (day + 6) % 7 == 0 else Workshop.PRINT, at.x)
		if day < 13:
			c.draw_line(at + Vector2(5, 2), at + Vector2(28 + day % 3, -15 + day % 2), Color(Workshop.RED_PEN, 0.8), 2.4, true)
			c.draw_line(at + Vector2(6, -14 + day % 2), at + Vector2(28, 1 + day % 3), Color(Workshop.RED_PEN, 0.8), 2.4, true)


## The part of the sky the signal comes from, cut out of an atlas.
static func _draw_sky_map(c: Control, ws: Workshop, d: Vector2) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, d), Color("d5d6cb"))
	var frame := Rect2(12, 12, d.x - 24, d.y - 40)
	c.draw_rect(frame, Color("e3e3d6"))
	var pole := Vector2(131, -183)
	var turn := PI * 0.5 + 19.5 * TAU / 24.0  # the target is in the middle
	for i in 6:
		var arc := PackedVector2Array()
		for k in 40:
			var at := Charts.sky_at(16.5 + k * 0.15, 10.0 + i * 10.0, pole, 4.6, turn)
			if frame.has_point(at):
				arc.append(at)
		if arc.size() > 1:
			c.draw_polyline(arc, Color("8fa6ab"), 1.2, true)
	for h in 6:
		var a := Charts.sky_at(17.0 + h, 62.0, pole, 4.6, turn)
		var b := Charts.sky_at(17.0 + h, 4.0, pole, 4.6, turn)
		var line := Geometry2D.intersect_polyline_with_polygon(PackedVector2Array([a, b]), PackedVector2Array([frame.position,
			Vector2(frame.end.x, frame.position.y), frame.end, Vector2(frame.position.x, frame.end.y)]))
		for piece in line:
			c.draw_polyline(piece, Color("8fa6ab"), 1.2, true)
	_draw_stars(c, ws, frame.grow(-4), pole, 4.6, turn, Color("55708a"), Color("23262b"), 14)
	c.draw_rect(frame, Workshop.PRINT, false, 1.6)
	ws._write(c, "SURVEY FIELD 7", Vector2(14, d.y - 10), 15, Workshop.PRINT)


static func _draw_snapshot(c: Control, _ws: Workshop, d: Vector2) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, d), Workshop.PAPER)
	Photos.paint(c, "crescent", Rect2(Vector2.ZERO, d).grow(-6))


static func _draw_postcard(c: Control, ws: Workshop, d: Vector2) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, d), Workshop.PAPER)
	var pic := Rect2(5, 5, d.x - 10, 92)
	c.draw_rect(pic, Color.BLACK)
	Photos.paint(c, "earth", Rect2(pic.position + Vector2((pic.size.x - 138) * 0.5, 0), Vector2(138, 92)))
	Workshop.scrawl(c, "wish you were here", Vector2(14, 112), 12.0, Workshop.PEN)


static func _draw_spectrum(c: Control, ws: Workshop, d: Vector2) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, d), Color("d3dcd6"))
	var box := Rect2(42, 34, d.x - 72, d.y - 78)
	c.draw_rect(box, Color("dfe5dd"))
	for i in 11:
		var x := box.position.x + i * box.size.x / 10.0
		c.draw_line(Vector2(x, box.position.y), Vector2(x, box.end.y + (6 if i % 5 == 0 else 3)), Color("8fa9a7") if i % 5 else Color("5f7c7c"), 1.2)
	for i in 6:
		var y := box.position.y + i * box.size.y / 5.0
		c.draw_line(Vector2(box.position.x - 4, y), Vector2(box.end.x, y), Color("8fa9a7"), 1.2)
		ws._write(c, str(50 - i * 10), Vector2(18, y + 5), 13, Workshop.PRINT)
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	var pts := PackedVector2Array()
	for i in 127:
		var peak := exp(-pow((i - 72) / 4.2, 2)) + 0.14 * exp(-pow((i - 58) / 9.0, 2))
		pts.append(Vector2(box.position.x + i * box.size.x / 126.0, box.end.y - 16 - 104 * peak + rng.randf_range(-5, 5)))
	c.draw_polyline(pts, Color("2b3f7a"), 2.2, true)
	c.draw_rect(box, Workshop.PRINT, false, 1.8)
	ws._write(c, "H I LINE   13 OCT 94", Vector2(42, 24), 16, Workshop.PRINT)
	ws._write(c, "dB", Vector2(12, 24), 14, Workshop.PRINT)
	for i in 3:
		ws._centred(c, ["1420.0", "1420.4", "1420.8"][i], box.end.y + 20, 60, 13, Workshop.PRINT, box.position.x - 30 + i * box.size.x * 0.5)
	ws._centred(c, "MHz", d.y - 8, d.x + 26, 14, Workshop.PRINT)
	Workshop.scrawl(c, "14 dB!", Vector2(208, 66), 17.0, Workshop.RED_PEN)
	c.draw_line(Vector2(204, 62), Vector2(191, 64), Workshop.RED_PEN, 2.2, true)


## A length of chart recorder paper, with a star passing through the beam.
static func _draw_strip(c: Control, ws: Workshop, d: Vector2) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, d), Color("dad5c0"))
	for i in 27:
		c.draw_line(Vector2(8 + i * 15.2, 10), Vector2(8 + i * 15.2, d.y - 10), Color(Color("b9907f"), 0.5), 1.0)
		c.draw_circle(Vector2(8 + i * 15.2, 4.5), 1.8, Color("8f8b78"))
		c.draw_circle(Vector2(8 + i * 15.2, d.y - 4.5), 1.8, Color("8f8b78"))
	for i in 5:
		c.draw_line(Vector2(0, 12 + i * 14), Vector2(d.x, 12 + i * 14), Color(Color("b9907f"), 0.5), 1.0)
	var pts := PackedVector2Array()
	for i in 199:
		var x := i * d.x / 198.0
		var up := 0.0
		for at in [188]:
			up = maxf(up, exp(-pow((x - at) / 26.0, 2)))
		pts.append(Vector2(x, 60 + sin(i * 2.3) * 1.6 + sin(i * 0.9) - up * 42))
	c.draw_polyline(pts, Color("2a4f8f"), 2.0, true)
	Workshop.scrawl(c, "?", Vector2(350, 48), 26.0, Workshop.RED_PEN)


static func _draw_people(c: Control, ws: Workshop, d: Vector2) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, d), Color("dcd7c0"))
	c.draw_line(Vector2(0, 22), Vector2(d.x, 22), Workshop.RED_PEN, 1.4)
	ws._write(c, "EMERGENCY", Vector2(8, 17), 13, Workshop.PRINT)
	for i in 3:
		c.draw_line(Vector2(0, 42 + i * 20), Vector2(d.x, 42 + i * 20), Color("8fa6b4"), 1.0)
		Workshop.scrawl(c, ["Gate", "Power", "Dr. Moe"][i], Vector2(8, 38 + i * 20), 11.0, Workshop.PEN)
		Workshop.scrawl(c, ["12", "31", "40"][i], Vector2(118, 38 + i * 20), 11.0, Workshop.PEN)


## The figures and bright stars that fall inside `frame`.
static func _draw_stars(c: Control, ws: Workshop, frame: Rect2, pole: Vector2, per_degree: float, turn: float, line: Color, star: Color, fs: int) -> void:
	var figures := MORE_FIGURES.duplicate()
	for figure_name: String in Charts.AROUND:
		figures.append_array(Charts.AROUND[figure_name])
	for figure: Array in figures:
		var last := Vector2.INF
		for i in range(0, figure.size(), 2):
			var at := Charts.sky_at(figure[i], figure[i + 1], pole, per_degree, turn)
			if not frame.has_point(at):
				last = Vector2.INF
				continue
			if last != Vector2.INF:
				c.draw_line(last, at, line, 1.6, true)
			c.draw_circle(at, 2.0 + 0.4 * (i % 3), star, true, -1.0, true)
			last = at
	for star_name in BRIGHT:
		var b: Array = BRIGHT[star_name]
		var at := Charts.sky_at(b[0], b[1], pole, per_degree, turn)
		if frame.has_point(at):
			c.draw_circle(at, 4.2, star, true, -1.0, true)
			ws._write(c, star_name, at + Vector2(b[2], b[3]), fs, line.lerp(star, 0.4))
