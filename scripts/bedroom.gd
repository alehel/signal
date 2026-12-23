class_name Bedroom
extends RefCounted
## The bedroom: the wardrobe, the chest of drawers with the radio, and the curtains. The bed and the
## night stand are in station.gd.
##
## Built with the station's own functions, as the other rooms are. What they share is in quarters.gd.

const PRINT := Vector2i(1060, 1240)  ## Pixels in the sheet for the radio, the books and the runner.
const CLOTH := Color("a3987c")       ## The runner, and what is behind the slats of the radio.
const BOOKS := [Color("4f5d38"), Color("70382f"), Color("2f465e")]

var _q: Quarters
var _st: Station
var _print: StandardMaterial3D  ## Shows PRINT.


func _init(quarters: Quarters) -> void:
	_q = quarters
	_st = quarters._st


func build() -> void:
	var r: Rect2 = FloorPlan.ROOMS.bedroom
	_q._shell("bedroom", _st._grained(Color("b5ab90"), "plaster", 5.0), _st._grained(Color("5d5a50"), "carpet", 3.4))
	_q._batten("bedroom light", Vector2(-0.9, 8.85), 1.24, false, 0.70, 5.0)
	_st._build_switch("bedroom light")
	_st._build_bed()
	_st._build_night_stand()
	Photos.hang(_st, "orion", 0.52, _q._wood[1], _st._on_wall(Vector3(r.position.x, 1.62, 9.70), PI * 0.5))
	# What the lamp by the bed throws back off the walls. Without it, the pillows lose
	# their colour as they are turned away from the lamp.
	var bounce := _st._omni(Vector3(-1.4, 1.3, 8.6), Color("ffbe80"), 0.36, 2.8)
	bounce.omni_attenuation = 0.5
	bounce.light_specular = 0.0
	_st._switched("bed lamp", bounce)

	_build_wardrobe()
	_build_drawers()
	_build_window()


## At the foot of the bed, with one door not quite shut.
func _build_wardrobe() -> void:
	var r: Rect2 = FloorPlan.ROOMS.bedroom
	var n := _st._on_wall(Vector3(r.position.x, 0, 7.80), PI * 0.5)
	var dark := _st._mat(Color("38281c"), 0.6)
	var brass := _st._mat(Color("a98a4a"), 0.3)
	_st._box(Vector3(0.96, 0.07, 0.50), Vector3(0, 0.035, 0.26), dark, n, 0.0)
	_st._box(Vector3(1.0, 1.86, 0.54), Vector3(0, 1.0, 0.27), _q._wood[1], n, 0.004)
	_st._box(Vector3(1.04, 0.03, 0.58), Vector3(0, 1.945, 0.285), _q._wood[1], n, 0.006)
	_st._box(Vector3(0.95, 1.80, 0.004), Vector3(0, 1.0, 0.541), dark, n, 0.0)
	for s in [-1.0, 1.0]:
		var leaf := Node3D.new()
		n.add_child(leaf)
		leaf.position = Vector3(s * 0.485, 1.0, 0.545)
		leaf.rotation.y = 0.06 if s > 0.0 else 0.0
		_st._box(Vector3(0.478, 1.80, 0.018), Vector3(-s * 0.240, 0, 0.009), _q._wood[1], leaf, 0.003)
		_st._box(Vector3(0.36, 1.62, 0.005), Vector3(-s * 0.240, 0, 0.0195), _q._wood[1], leaf, 0.002)
		_st._ball(0.014, Vector3(-s * 0.450, 0, 0.032), brass, leaf, 12)
	_st._shadow(Vector2(0.72, 1.16), Vector3(r.position.x + 0.30, 0.003 - Station.TOP, 7.80))


## A chest of drawers, with a radio on it and a mirror over it. It stands a little out from the wall,
## as the skirting makes it, so the cable of the radio can go down behind.
func _build_drawers() -> void:
	var r: Rect2 = FloorPlan.ROOMS.bedroom
	var dark := _st._mat(Color("1d1510"))
	var brass := _st._mat(Color("a98a4a"), 0.3)
	var across := _q._wood[2]
	_print = _st._drawn(PRINT, _draw_print)
	var n := _st._on_wall(Vector3(r.end.x, 0, 9.575), -PI * 0.5)
	const FOOT := 0.135  # where the legs end
	const BACK := 0.022
	# Two sides, a bottom, and a top that reaches out past them, with rounded corners.
	for s in [-1.0, 1.0]:
		_st._box(Vector3(0.020, 0.790 - FOOT, 0.380 - BACK), Vector3(s * 0.440, (0.790 + FOOT) * 0.5, (0.380 + BACK) * 0.5), _q._wood[1], n, 0.002)
	_st._box(Vector3(0.862, 0.018, 0.378 - BACK), Vector3(0, FOOT + 0.009, (0.378 + BACK) * 0.5), across, n, 0.002)
	_st._mesh(Shapes.loft([[0.938, 0.400, 0.010, 0.0240], [0.946, 0.408, 0.013, 0.0225], [0.950, 0.412, 0.014, 0.0190], [0.950, 0.412, 0.014, 0.0080], [0.942, 0.404, 0.012, 0.0030], [0.924, 0.386, 0.010, 0.0]]),
		across, Vector3(0, 0.790, 0.214), n).rotation.x = -PI * 0.5
	# Turned legs that lean out a little, in brass shoes, under a frame that is set back.
	_st._box(Vector3(0.800, 0.030, 0.270), Vector3(0, FOOT - 0.014, 0.200), _st._mat(Color("38281c"), 0.6), n, 0.002)
	for x in [-1.0, 1.0]:
		for z in [-1.0, 1.0]:
			var leg := Node3D.new()
			n.add_child(leg)
			leg.position = Vector3(x * 0.368, FOOT, 0.200 + z * 0.115)
			leg.rotation = Vector3(-z * 0.09, 0, x * 0.09)
			_st._mesh(Shapes.turned([[0.0115, -0.112], [0.0190, -0.020], [0.0200, 0.0]], 16), _st._mat(Color("7d5030"), 0.5), Vector3.ZERO, leg)
			_st._mesh(Shapes.turned([[0.0, -0.1352], [0.0095, -0.1350], [0.0108, -0.1330], [0.0128, -0.1110], [0.0110, -0.1100]], 16), brass, Vector3.ZERO, leg)

	var top := 0.787
	for i in 4:
		var h: float = [0.132, 0.150, 0.165, 0.175][i]
		var y := top - h * 0.5
		# The second was left open a little.
		var out := 0.056 if i == 1 else 0.0
		_st._box(Vector3(0.860, h + 0.003, 0.330 if i != 1 else 0.150), Vector3(0, y, 0.195 if i != 1 else 0.105), dark, n, 0.0)
		var d := Node3D.new()
		n.add_child(d)
		d.position = Vector3(0, y, out)
		_st._mesh(Shapes.loft([[0.844, h - 0.010, 0.003, 0.3825], [0.852, h - 0.002, 0.004, 0.3800], [0.854, h, 0.004, 0.3770], [0.854, h, 0.004, 0.3640]]), across, Vector3.ZERO, d)
		for x in [-0.25, 0.25]:
			_pull(Vector3(x, 0, 0.3823), brass, d)
		if i == 1:
			_fill_drawer(h, d)
		if i == 0:
			# A plate round the keyhole. Nobody has seen the key for years.
			_st._mesh(Shapes.loft([[0.018, 0.030, 0.0088, 0.0018], [0.020, 0.032, 0.0098, 0.0]], true, false), brass, Vector3(0, 0.008, 0.3823), d)
			_st._turned([[0.0032, 0.0], [0.0, 0.0002]], Vector3(0, 0.0115, 0.3853), dark, d, 12)
			_st._box(Vector3(0.0032, 0.0100, 0.0010), Vector3(0, 0.0060, 0.3850), dark, d, 0.0)
		top -= h + 0.003

	_build_runner(Vector3(-0.215, 0.814, 0.222), n)
	_build_radio(Vector3(-0.215, 0.8165, 0.212), n)
	_build_books(Vector3(0.245, 0.8142, 0.215), n)
	_q._mirror(Vector2(0.50, 0.70), Vector3(0, 1.52, 0), n, _q._wood[2])
	_st._shadow(Vector2(0.56, 1.06), Vector3(r.end.x - 0.22, 0.003 - Station.TOP, 9.575))


## A turned brass knob on a plate.
func _pull(at: Vector3, m: Material, parent: Node3D) -> void:
	_st._mesh(Shapes.turned([[0.0185, 0.0], [0.0185, 0.0012], [0.0170, 0.0026], [0.0095, 0.0034], [0.0066, 0.0060], [0.0062, 0.0105], [0.0095, 0.0135], [0.0132, 0.0170],
		[0.0142, 0.0205], [0.0132, 0.0240], [0.0095, 0.0268], [0.0, 0.0280]], 20), m, at, parent).rotation.x = PI * 0.5


## What shows of a drawer that isn't shut: its sides of pale wood, and the clothes in it.
func _fill_drawer(h: float, d: Node3D) -> void:
	var birch := _st._mat(Color("a58a62"), 0.6)
	for s in [-1.0, 1.0]:
		_st._box(Vector3(0.012, h - 0.030, 0.200), Vector3(s * 0.412, -0.006, 0.266), birch, d, 0.001)
	_st._box(Vector3(0.812, h - 0.030, 0.010), Vector3(0, -0.006, 0.359), birch, d, 0.001)
	_st._box(Vector3(0.812, 0.006, 0.200), Vector3(0, -h * 0.5 + 0.018, 0.262), birch, d, 0.0)
	# Folded: [x, width, colour, how high it reaches]
	for c: Array in [[-0.265, 0.250, Color("56636b"), 0.040], [0.000, 0.246, Color("b3ab96"), 0.026], [0.262, 0.248, Color("6b3a33"), 0.044]]:
		for k in 2:
			var y: float = c[3] - k * 0.026
			_st._mesh(Shapes.loft([[c[1] - 0.020, 0.006, 0.003, 0.352], [c[1] - 0.004, 0.020, 0.010, 0.346], [c[1], 0.025, 0.012, 0.336], [c[1], 0.025, 0.012, 0.200]], true, false, true),
				_st._mat(c[2] if k == 0 else (c[2] as Color).darkened(0.10)), Vector3(c[0], y - 0.0125, -0.004 * k), d)


## A woven runner under the radio, with a border at both ends and a fringe.
func _build_runner(at: Vector3, n: Node3D) -> void:
	var cloth := _st._mat(CLOTH)
	var d := Vector2(0.420, 0.270)
	_st._box(Vector3(d.x, 0.0024, d.y), at + Vector3(0, 0.0012, 0), cloth, n, 0.0008)
	for s in [-1.0, 1.0]:
		var place := func(p: Vector2) -> Vector3:
			return at + Vector3(s * 0.176 + (p.x - 0.5) * 0.048, 0.0036, (p.y - 0.5) * (d.y - 0.001))
		_st._mesh(Shapes.printed(place, Vector2i(1, 1), _st._portion(Rect2(960, 660, 96, 540), PRINT)), _print, Vector3.ZERO, n)
		for i in 27:
			_st._box(Vector3(0.020, 0.0018, 0.0046), at + Vector3(s * (d.x * 0.5 + 0.009), 0.0010, (i - 13) * 0.0100), cloth, n, 0.0).rotation.y = 0.14 * sin(i * 2.3 + s)


## The radio: a table set of about 1970, in rosewood, with a Norwegian name.
func _build_radio(at: Vector3, n: Node3D) -> void:
	var rosewood := _q._wood[2].duplicate() as StandardMaterial3D
	rosewood.albedo_color = Color("613a27")
	var dark := _st._mat(Color("1d1510"))
	var brass := _st._mat(Color("a98a4a"), 0.3)
	var steel := _st._mat(Color("b4b8ba"), 0.25)
	var ivory := _st._mat(Color("c9c0a4"), 0.5)
	var rd := Node3D.new()
	n.add_child(rd)
	rd.position = at
	rd.rotation.y = 0.05
	_st._quad(Vector2(0.46, 0.20), Vector3(0, 0.0022, 0), _st._blob, rd).rotation.x = -PI * 0.5
	var foot := 0.007
	for x in [-0.165, 0.165]:
		for z in [-0.045, 0.045]:
			_st._mesh(Shapes.turned([[0.0085, 0.0], [0.0095, 0.002], [0.0095, foot + 0.001]], 14), dark, Vector3(x, 0, z), rd)
	# The case, and the front that is set back in it.
	const W := 0.400
	const H := 0.165
	var mid := foot + H * 0.5
	_st._mesh(Shapes.loft([[W - 0.022, H - 0.022, 0.008, 0.0500], [W - 0.022, H - 0.022, 0.008, 0.0655], [W - 0.019, H - 0.019, 0.009, 0.0675], [W - 0.006, H - 0.006, 0.015, 0.0675], [W - 0.0015, H - 0.0015, 0.017, 0.0655],
		[W, H, 0.018, 0.0620], [W, H, 0.018, -0.0640], [W - 0.004, H - 0.004, 0.017, -0.0670]], false), rosewood, Vector3(0, mid, 0), rd)
	var face := Node3D.new()  # z = 0 is the bottom of the recess
	rd.add_child(face)
	face.position = Vector3(0, mid, 0.0525)
	_st._box(Vector3(W - 0.021, H - 0.021, 0.004), Vector3(0, 0, -0.002), dark, face, 0.0)

	# The loudspeaker: cloth behind slats.
	var ls := Vector2(-0.1135, 0.0)
	_st._quad(Vector2(0.150, 0.142), Vector3(ls.x, ls.y, 0.0012), _print, face)
	_cut_to(Rect2(0, 1010, 300, 220))
	for i in 9:
		_st._box(Vector3(0.151, 0.0078, 0.0072), Vector3(ls.x, (i - 4) * 0.01590, 0.0074), rosewood, face, 0.0022)
	_st._box(Vector3(0.006, H - 0.022, 0.012), Vector3(-0.0355, 0, 0.0060), rosewood, face, 0.002)

	# The front to the right of it: the glass of the scale over a plate with the knobs and the keys.
	var x0 := 0.0780
	_st._box(Vector3(0.2210, 0.0755, 0.005), Vector3(x0, -0.0335, 0.0015), _st._mat(Color("8f866f"), 0.5), face, 0.0015)
	_st._quad(Vector2(0.2190, 0.0735), Vector3(x0, -0.0335, 0.0052), _print, face)
	_cut_to(Rect2(0, 304, 1040, 349))
	var scale := Vector2(0.2090, 0.0560)
	var sy := 0.0385
	_st._quad(scale, Vector3(x0, sy, 0.0030), _print, face)
	_cut_to(Rect2(0, 0, 1040, 279))
	_st._bezel(scale, 0.003, 0.0035, 0.0072, Vector3(x0, sy, 0), brass, face)
	_st._box(Vector3(0.0018, scale.y - 0.006, 0.0010), Vector3(x0 - 0.0015, sy, 0.0046), _st._mat(Color("b03a24"), 0.5), face, 0.0)

	for s in [-1.0, 1.0]:
		_dial_knob(Vector3(x0 + s * 0.0850, -0.0290, 0.0052), 0.9 if s > 0.0 else -1.9, brass, steel, face)
	_st._mesh(Shapes.loft([[0.1130, 0.0165, 0.002, 0.0062], [0.1130, 0.0165, 0.002, 0.0040]], true, false), dark, Vector3(x0, -0.0420, 0), face)
	for i in 5:
		var key := Vector3(x0 + (i - 2) * 0.0222, -0.0420, 0.0060 - (0.0055 if i == 4 else 0.0))  # FM is pressed
		_st._mesh(Shapes.loft([[0.0182, 0.0112, 0.0015, 0.0135], [0.0200, 0.0130, 0.0022, 0.0125], [0.0208, 0.0138, 0.0022, 0.0]], true, false), ivory, key, face)
		_st._quad(Vector2(0.0170, 0.0100), key + Vector3(0, 0, 0.0146), _print, face)
		_cut_to(Rect2(310 + i * 86, 1164, 85, 50))

	# The aerial, pulled out, in a hinge at the back, with the clip it lies in otherwise.
	var up := foot + H
	var hinge := Vector3(0.158, up, -0.045)
	_st._box(Vector3(0.026, 0.004, 0.018), hinge + Vector3(0, 0.0015, 0), steel, rd, 0.0015)
	for z in [-0.0062, 0.0062]:
		_st._box(Vector3(0.012, 0.015, 0.0028), hinge + Vector3(0, 0.0090, z), steel, rd, 0.001)
	_st._cylinder(0.0030, 0.018, hinge + Vector3(0, 0.0110, 0), brass, rd, -1.0, 10).rotation.x = PI * 0.5
	_st._box(Vector3(0.012, 0.003, 0.016), Vector3(-0.150, up + 0.001, -0.045), dark, rd, 0.001)
	for z in [-0.0062, 0.0062]:
		_st._box(Vector3(0.010, 0.009, 0.0030), Vector3(-0.150, up + 0.005, -0.045 + z), dark, rd, 0.001)
	var from := hinge + Vector3(0, 0.0110, 0)
	var way := Vector3(0.34, 1.0, -0.05).normalized()
	_st._rod(from, from + way * 0.020, 0.0046, steel, rd)
	var reach := 0.016
	for part: Array in [[0.0038, 0.100], [0.0031, 0.095], [0.0024, 0.090], [0.0017, 0.080]]:
		_st._rod(from + way * reach, from + way * (reach + part[1]), part[0], steel, rd)
		reach += part[1]
	_st._ball(0.0042, from + way * reach, steel, rd, 12)

	# The cable, over the back of the chest and down.
	_st._mesh(Shapes.tube([Vector3(-0.120, 0.030, -0.064), Vector3(-0.122, 0.022, -0.090), Vector3(-0.130, 0.0055, -0.120), Vector3(-0.142, 0.0050, -0.165), Vector3(-0.146, 0.0020, -0.194),
		Vector3(-0.147, -0.030, -0.201), Vector3(-0.147, -0.400, -0.201)], 0.0030, 4, 6), dark, Vector3.ZERO, rd)
	_st._box(Vector3(0.016, 0.012, 0.006), Vector3(-0.120, 0.030, -0.068), dark, rd, 0.001)


## A knob of dark bakelite in a metal ring, with a metal face, turned `aim` from straight up.
func _dial_knob(at: Vector3, aim: float, brass: Material, steel: Material, parent: Node3D) -> void:
	var bakelite := _st._mat(Color("2b2019"), 0.4)
	_st._mesh(Shapes.turned([[0.0205, 0.0], [0.0205, 0.0014], [0.0190, 0.0022], [0.0160, 0.0022]], 28), brass, at, parent).rotation.x = PI * 0.5
	_st._mesh(Shapes.turned([[0.0172, 0.001], [0.0172, 0.0120], [0.0166, 0.0142], [0.0150, 0.0152], [0.0128, 0.0152]], 28), bakelite, at, parent).rotation.x = PI * 0.5
	# Ribs to hold it by.
	for i in 20:
		var a := i * TAU / 20.0
		_st._box(Vector3(0.0018, 0.0026, 0.0110), at + Vector3(sin(a) * 0.0170, cos(a) * 0.0170, 0.0072), bakelite, parent, 0.0).rotation.z = -a
	_st._mesh(Shapes.turned([[0.0130, 0.0150], [0.0124, 0.0162], [0.0112, 0.0158], [0.0, 0.0150]], 28), steel, at, parent).rotation.x = PI * 0.5
	_st._box(Vector3(0.0020, 0.0060, 0.0010), at + Vector3(sin(aim), cos(aim), 0) * 0.0080 + Vector3(0, 0, 0.0162), bakelite, parent, 0.0).rotation.z = -aim


## Three books in a pile.
func _build_books(at: Vector3, n: Node3D) -> void:
	_st._quad(Vector2(0.27, 0.21), at + Vector3(0, 0.0010, 0), _st._blob, n).rotation.x = -PI * 0.5
	var y := 0.0
	# [size, turn, shift]
	for b: Array in [[Vector3(0.214, 0.031, 0.150), 0.10, Vector3.ZERO], [Vector3(0.190, 0.025, 0.128), -0.12, Vector3(0.004, 0, 0.006)], [Vector3(0.204, 0.037, 0.142), 0.04, Vector3(-0.004, 0, 0.0)]]:
		var i := int(y > 0.0) + int(y > 0.04)
		var book := Node3D.new()
		n.add_child(book)
		book.position = at + b[2] + Vector3(0, y, 0)
		book.rotation.y = b[1]
		_volume(BOOKS[i], b[0], Rect2(0, 660 + i * 114, 640, 108), book)
		y += b[0].y + 0.0004
		if i == 2:
			_cover(b[0], book)


## A book lying down with its back towards you: boards that reach past the pages, and a round back with
## its title, which is the part of the print inside `cut`.
func _volume(c: Color, d: Vector3, cut: Rect2, book: Node3D) -> void:
	var cloth := _st._mat(c)
	var paper := _st._mat(Color("bdb498"))
	var gap := _st._mat(Color("bdb498").darkened(0.3))
	for y in [0.0014, d.y - 0.0014]:
		_st._box(Vector3(d.x, 0.0028, d.z - 0.004), Vector3(0, y, -0.002), cloth, book, 0.0008)
	_st._box(Vector3(d.x - 0.008, d.y - 0.0056, d.z - 0.008), Vector3(0, d.y * 0.5, 0), paper, book, 0.0)
	for i in 4:
		_st._box(Vector3(d.x - 0.0074, 0.0006, d.z - 0.0074), Vector3(0, 0.0028 + (d.y - 0.0056) * (i + 1) / 5.0, 0), gap, book, 0.0)
	# The bands at the ends of the back, where the pages are sewn in.
	_st._box(Vector3(d.x - 0.0050, d.y - 0.0060, 0.004), Vector3(0, d.y * 0.5, d.z * 0.5 - 0.0035), _st._mat(Color("8c4a35")), book, 0.0)
	var back := func(p: Vector2, out: float) -> Vector3:
		var k := p.y * 2.0 - 1.0
		return Vector3((p.x - 0.5) * d.x, d.y * (0.5 - k * 0.5), d.z * 0.5 - 0.004 + out + 0.0075 * sqrt(1.0 - k * k * 0.92))
	_st._mesh(Shapes.printed(back.bind(0.0), Vector2i(1, 10), _st._portion(cut, PRINT)), _print, Vector3.ZERO, book)
	# The inside of it, seen at the ends.
	_st._mesh(Shapes.printed(func(p: Vector2) -> Vector3: return back.call(Vector2(1.0 - p.x, p.y), -0.0016), Vector2i(1, 10), Rect2()), cloth, Vector3.ZERO, book)
	_st._box(Vector3(d.x - 0.002, 0.0006, 0.0018), Vector3(0, d.y, d.z * 0.5 - 0.0110), _st._mat(c.darkened(0.35)), book, 0.0)


## The front of the book on top.
func _cover(d: Vector3, book: Node3D) -> void:
	# Its top is to the left, as it is the title on the back that you read.
	var place := func(p: Vector2) -> Vector3:
		return Vector3((p.y - 0.5) * (d.x - 0.004), d.y + 0.0010, d.z * 0.5 - 0.0150 - p.x * (d.z - 0.0170))
	_st._mesh(Shapes.printed(place, Vector2i(1, 1), _st._portion(Rect2(650, 660, 300, 480), PRINT)), _print, Vector3.ZERO, book)


## Makes the last thing that was built show just this part of the print (pixels).
func _cut_to(cut: Rect2) -> void:
	var part: Station.Part = _st._parts[-1]
	var uvs: PackedVector2Array = part.arrays[Mesh.ARRAY_TEX_UV]
	for i in uvs.size():
		uvs[i] = (cut.position + uvs[i] * cut.size) / Vector2(PRINT)
	part.arrays[Mesh.ARRAY_TEX_UV] = uvs


## Everything printed for the radio, the books and the runner. What is on the radio is equipment
## lettering, and isn't translated. Static, as the station draws it when this object is gone.
static func _draw_print(c: Control) -> void:
	var font := c.get_theme_default_font()
	var say := func(s: String, x: float, y: float, fs: int, col: Color) -> void:
		c.draw_string(font, Vector2(x - 150, y), s, HORIZONTAL_ALIGNMENT_CENTER, 300, fs, col)
	c.draw_rect(Rect2(Vector2.ZERO, c.size), CLOTH)

	# The scale, 1040 x 279: [name, unit, from, to, numbers, towns, height of its line]
	var cream := Color("cfc49c")
	var amber := Color("c98a4a")
	c.draw_rect(Rect2(0, 0, 1040, 290), Color("16120f"))
	for band: Array in [
		["FM", "MHz", 87.0, 105.0, [88, 90, 92, 94, 96, 98, 100, 102, 104], {}, 48],
		["SW", "m", 0.0, 7.0, [49, 41, 31, 25, 19, 16], {}, 98],
		["MW", "kHz", 520.0, 1620.0, [600, 700, 800, 900, 1000, 1200, 1400, 1600],
			{"Vigra": 625, "Vadsø": 715, "Stockholm": 828, "Bergen": 962, "København": 1165, "Stavanger": 1345, "Luxembourg": 1510}, 150],
		["LW", "kHz", 145.0, 285.0, [150, 170, 190, 210, 230, 250, 270], {"Tromsø": 155, "Luleå": 176, "Motala": 194, "Oslo": 219, "Kalundborg": 244, "Lahti": 267}, 226]]:
		var y: float = band[6]
		var spot := func(v: float) -> float: return remap(v, band[2], band[3], 86.0, 960.0)
		c.draw_line(Vector2(86, y), Vector2(960, y), cream, 2.0, true)
		say.call(band[0], 45, y + 9, 28, amber)
		say.call(band[1], 1000, y + 8, 20, amber)
		for i in band[4].size():
			var x: float = spot.call(i + 1.0 if band[0] == "SW" else float(band[4][i]))
			c.draw_line(Vector2(x, y - 7), Vector2(x, y + 7), cream, 3.0, true)
			say.call(str(band[4][i]), x, y - 11, 22, cream)
		for i in 45:
			var x := 96.0 + i * 19.2
			c.draw_line(Vector2(x, y), Vector2(x, y + 6), cream.darkened(0.3), 2.0, true)
		for town: String in band[5]:
			say.call(town, spot.call(float(band[5][town])), y + 29, 22, Color("b9b9a4"))
	# The light that falls on its glass.
	c.draw_colored_polygon(PackedVector2Array([Vector2(560, 0), Vector2(800, 0), Vector2(640, 290), Vector2(400, 290)]), Color(1, 0.95, 0.8, 0.05))
	c.draw_colored_polygon(PackedVector2Array([Vector2(840, 0), Vector2(890, 0), Vector2(730, 290), Vector2(680, 290)]), Color(1, 0.95, 0.8, 0.05))

	# The plate under it, 1040 x 349.
	var ink := Color("2d2519")
	c.draw_rect(Rect2(0, 296, 1040, 362), Color("9c927a"))
	c.draw_rect(Rect2(10, 314, 1020, 329), Color("5e563f"), false, 3.0)
	say.call("FJELLTONE", 520, 398, 50, ink)
	c.draw_line(Vector2(300, 414), Vector2(740, 414), Color("5e563f"), 3.0)
	say.call("VOLUME", 116, 622, 24, ink)
	say.call("TUNING", 924, 622, 24, ink)
	say.call("TRANSISTOR 4", 520, 622, 22, ink)

	# The cloth of the loudspeaker: threads over and under each other.
	c.draw_rect(Rect2(0, 1006, 304, 230), Color("6e6045"))
	for j in 37:
		for i in 50:
			var at := Vector2(i * 6, 1010 + j * 6)
			c.draw_rect(Rect2(at + Vector2(0, 1), Vector2(6, 4)) if (i + j) % 2 else Rect2(at + Vector2(1, 0), Vector2(4, 6)), Color("a8966c") if (i + j) % 2 else Color("94825b"))
	# The keys.
	c.draw_rect(Rect2(306, 1160, 440, 58), Color("c9c0a4"))
	for i in 5:
		say.call(["GRAM", "LW", "MW", "SW", "FM"][i], 352 + i * 86, 1199, 26, ink)

	# The backs of the books, 640 x 108 each, and the front of the one on top.
	var gold := Color("b99a5a")
	for i in 3:
		var y := 660.0 + i * 114.0
		c.draw_rect(Rect2(0, y - 3, 645, 114), BOOKS[i])
		for x: float in [18, 30, 606, 618]:
			c.draw_line(Vector2(x, y), Vector2(x, y + 108), gold, 4.0)
		var title: String = ["BIRDS OF THE NORTHERN COAST", "NIGHT FERRY", "THE LONG POLAR NIGHT"][i]
		c.draw_string(font, Vector2(50, y + 66), c.tr(title), HORIZONTAL_ALIGNMENT_LEFT, 410, [25, 36, 32][i], gold)
		c.draw_string(font, Vector2(470, y + 64), ["A. MYHRE", "K. SOLLI", "E. TVEIT"][i], HORIZONTAL_ALIGNMENT_RIGHT, 122, 24, gold)
	c.draw_rect(Rect2(647, 657, 306, 486), BOOKS[2])
	c.draw_rect(Rect2(666, 676, 268, 448), gold, false, 3.0)
	c.draw_multiline_string(font, Vector2(680, 750), c.tr("THE LONG POLAR NIGHT"), HORIZONTAL_ALIGNMENT_CENTER, 240, 34, -1, gold)
	# A star over a mountain.
	var ridge := PackedVector2Array([Vector2(700, 1030), Vector2(765, 945), Vector2(790, 975), Vector2(825, 920), Vector2(900, 1030)])
	c.draw_colored_polygon(ridge, BOOKS[2].lerp(gold, 0.35))
	c.draw_polyline(ridge, gold, 4.0, true)
	c.draw_line(Vector2(700, 1030), Vector2(900, 1030), gold, 4.0)
	for a in 4:
		var ray := Vector2.from_angle(a * PI * 0.25) * (22.0 if a % 2 == 0 else 11.0)
		c.draw_line(Vector2(755, 900) - ray, Vector2(755, 900) + ray, gold, 3.0, true)
	c.draw_string(font, Vector2(680, 1090), "E. TVEIT", HORIZONTAL_ALIGNMENT_CENTER, 240, 26, gold)

	# The border of the runner, 96 x 540: stepped diamonds between two stripes.
	c.draw_rect(Rect2(956, 656, 104, 548), CLOTH)
	for x: float in [962, 1044]:
		c.draw_rect(Rect2(x, 656, 10, 548), Color("7a3b30"))
	for i in 12:
		var mid := Vector2(1008, 660 + 22.5 + i * 45)
		for k in 4:
			c.draw_rect(Rect2(mid - Vector2(28 - k * 7, 5 + k * 5), Vector2(56 - k * 14, 10 + k * 10)), Color("7a3b30") if i % 2 else Color("4a5a4a"))
		c.draw_rect(Rect2(mid - Vector2(6, 5), Vector2(12, 10)), CLOTH)


## The curtains are drawn: at this hour there is nothing to see but the dark.
func _build_window() -> void:
	var r: Rect2 = FloorPlan.ROOMS.bedroom
	var brass := _st._mat(Color("a98a4a"), 0.3)
	var n := _st._on_wall(Vector3(-0.62, 0, r.end.y), PI)
	_st._rod(Vector3(-0.78, 2.12, 0.07), Vector3(0.78, 2.12, 0.07), 0.011, brass, n)
	# They overlap a little in the middle.
	for s in [-1.0, 1.0]:
		_st._ball(0.020, Vector3(s * 0.79, 2.12, 0.07), brass, n, 12)
		_st._rod(Vector3(s * 0.72, 2.12, 0.0), Vector3(s * 0.72, 2.12, 0.07), 0.007, brass, n)
		curtain(0.74, 1.28, Vector3(s * 0.352, 1.46, 0.07), 7.0, _st._grained(Color("6d4038"), "speck", 4.0), n, _st)
	_st._mesh(Shapes.moulding(PackedVector2Array([Vector2(0, -0.03), Vector2(0.06, -0.03), Vector2(0.066, -0.015), Vector2(0.06, 0.0), Vector2(0, 0.0)]), 1.46), _q._trim, Vector3(0, 0.80, 0), n)


## Cloth that hangs in folds.
static func curtain(wide: float, tall: float, at: Vector3, folds: float, m: Material, parent: Node3D, st: Station) -> void:
	var wave := PackedVector2Array()
	var count := int(folds * 10.0)
	for i in count + 1:
		var k := float(i) / count
		wave.append(Vector2(0.024 * sin(k * folds * TAU) + 0.008 * sin(k * folds * 2.3 + 1.0), (k - 0.5) * wide))
	# Down one side and up the other, so that it can be seen from both.
	for i in range(count, -1, -1):
		wave.append(wave[i] - Vector2(0.004, 0.0))
	st._mesh(Shapes.moulding(wave, tall), m, at, parent).rotation.z = PI * 0.5
