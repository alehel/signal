class_name FuseBox
extends RefCounted
## A steel cabinet with its door open. In it are three rows of screw-in fuses in porcelain, two or three for each
## circuit, with the main fuses at the end of the last row. Below them are the meter and the main switch, and at
## the top the bar where all the earth wires meet. Its cables go up through the ceiling and down into the floor.
## The wall is at z = 0. What the real ones are like is in reference/props/fuse_box/README.md.

const HIGH := 1.46  ## The middle of it, over the floor.
const SHEET := Vector2i(1060, 600)  ## Pixels in the sheet with all the print for the fuse box, 2 to a millimetre or more.
const LIST := Rect2(0, 0, 420, 594)
const NUMBER := Vector2(104, 32)  ## The number of one circuit. They are drawn six to a line.
const MAINS := Rect2(430, 104, 306, 40)
const METER_FACE := Rect2(430, 150, 258, 351)
const SWITCH_FACE := Rect2(700, 150, 170, 200)
const WARNING := Rect2(700, 360, 300, 120)
const HOLDER := Vector2(0.043, 0.074)  ## The porcelain of one fuse,
const MAIN_HOLDER := Vector2(0.051, 0.090)  ## and of a main fuse.
const STEP := 0.0435  ## From one fuse to the next in the same circuit,
const GAP := 0.014    ## and what is left open between two circuits.
const ROWS := [0.262, 0.150, 0.034]  ## How high the middle of each row is.
const IN_ROW := 6     ## Circuits.
const ROAD := -0.120  ## Where the cable from the road comes up, under the meter.
const BLOWN := 11     ## The dot of its first fuse has come off. Counted from 0, as they are below.
## What each circuit is for, how many amperes its fuses take, and how many it has: one for each wire, as none
## of them is neutral. Those for 0 A are not in use.
const CIRCUITS := [
	["Lights indoors, fire alarm", 10, 2], ["Lights outside, gate, mast", 10, 2], ["Control room, sockets", 16, 2],
	["Desk and computer", 10, 2], ["Receivers", 10, 2], ["Bedroom, bathroom, archive", 10, 2],
	["Garage, stairs, roof", 10, 2], ["Radiators, control room", 10, 2], ["Radiators, other rooms", 16, 2],
	["Hot water", 16, 2], ["Washing machine", 16, 2], ["Engine heater, garage", 10, 2],
	["Dish 1, motors and heating", 16, 3], ["Dish 2, motors and heating", 25, 3], ["Not in use", 0, 2],
]
## The colour of each size: of the dot on the fuse, and of the ring at the bottom of its socket.
const COLORS := {10: Color("a02c20"), 16: Color("5c5a55"), 25: Color("c9a227"), 63: Color("a8522f")}

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(wall: Node3D) -> void:
	var n := _ws._on(wall, Vector3(0, HIGH, 0))
	var paint := _ws._mat(Color("cdcec5"), 0.35)
	var inside := _ws._mat(Color("4d514e"), 0.6)
	var black := _ws._mat(Workshop.BLACK, 0.5)
	var prints := _ws._drawn(SHEET, _draw_sheet.bind(_ws), true, 2)  # sharp enough to read the list
	const W := 0.70
	const H := 0.95
	const D := 0.16
	# The case, and the wide rim that is folded in around the opening, with a step in it.
	_ws._mesh(Shapes.loft([[W - 0.012, H - 0.012, 0.004, 0.012], [W - 0.012, H - 0.012, 0.004, D - 0.018], [W - 0.074, H - 0.074, 0.004, D - 0.018]], true, false),
		inside, Vector3.ZERO, n)
	_ws._mesh(Shapes.loft([[W - 0.074, H - 0.074, 0.004, D - 0.018], [W - 0.074, H - 0.074, 0.004, D - 0.004], [W - 0.070, H - 0.070, 0.005, D - 0.002],
		[W - 0.026, H - 0.026, 0.005, D - 0.002], [W - 0.022, H - 0.022, 0.005, D + 0.001], [W - 0.006, H - 0.006, 0.006, D + 0.001],
		[W, H, 0.006, D - 0.002], [W, H, 0.006, 0.0]], false, false), paint, Vector3.ZERO, n)
	for x in [-1.0, 1.0]:
		for y in [-0.40, 0.0, 0.40]:
			_ws._screw(Vector3(x * (W * 0.5 - 0.024), y, D - 0.002), 0.0035, n)

	# The fuses, on rails.
	for y: float in ROWS:
		for dy in [-0.020, 0.020]:
			_ws._box(Vector3(0.62, 0.014, 0.006), Vector3(0, y + dy, 0.036), _ws._mat(Color("b4b8ba"), 0.25), n, 0.0)
	var left := 0.0
	for i in CIRCUITS.size():
		if i % IN_ROW == 0:
			left = -0.296
		var many: int = CIRCUITS[i][2]
		for k in many:
			var at := Vector3(left + (k + 0.5) * STEP, ROWS[i / IN_ROW], 0.039)
			_fuse(at, HOLDER, CIRCUITS[i][1], i == BLOWN and k == 0, n)
			_print(Vector2(0.026, 0.008), at + Vector3(0, -0.0215, 0.0504), Rect2(Vector2(430, 0) + Vector2(i % 6, i / 6) * NUMBER, NUMBER), prints, n)
		left += many * STEP + GAP
	for i in 3:
		_fuse(Vector3(0.219 + (i - 1) * 0.0515, ROWS[2], 0.039), MAIN_HOLDER, 63, false, n)
	_ws._box(Vector3(0.1545, 0.022, 0.014), Vector3(0.219, ROWS[2] - 0.0575, 0.070), paint, n, 0.002)
	_print(Vector2(0.153, 0.020), Vector3(0.219, ROWS[2] - 0.0575, 0.0782), MAINS, prints, n)

	# The main switch, turned to on.
	var turn := Vector3(0.219, -0.115, 0.0)
	_ws._mesh(Shapes.loft([[0.092, 0.110, 0.008, 0.092], [0.100, 0.118, 0.011, 0.088], [0.102, 0.120, 0.011, 0.040]], true, false), _ws._mat(Color("c9c3ae"), 0.35), turn, n)
	_print(Vector2(0.085, 0.100), turn + Vector3(0, 0, 0.0932), SWITCH_FACE, prints, n)
	_ws._turned([[0.027, 0.093], [0.027, 0.098], [0.024, 0.101], [0.0, 0.101]], turn, black, n, 28)
	_ws._mesh(Shapes.loft([[0.009, 0.044, 0.004, 0.121], [0.012, 0.048, 0.005, 0.118], [0.015, 0.050, 0.006, 0.100]], true, false), black, turn, n)
	_ws._box(Vector3(0.003, 0.012, 0.0015), turn + Vector3(0, 0.014, 0.1215), _ws._mat(Color("dedacb"), 0.35), n, 0.0)

	_build_meter(Vector3(ROAD, -0.180, 0.0), prints, n)
	_build_wiring(n)
	_build_spare_fuses(Vector3(0.120, -0.463, 0.100), n)

	# Its door, open towards the bags. It is a shallow tray, with a list of the circuits taped to it.
	var leaf := Node3D.new()
	n.add_child(leaf)
	leaf.position = Vector3(W * 0.5 + 0.003, 0, D + 0.002)
	leaf.rotation.y = -deg_to_rad(14.0)
	_ws._mesh(Shapes.loft([[W - 0.034, H - 0.034, 0.004, -0.016], [W - 0.032, H - 0.032, 0.004, -0.002], [W - 0.028, H - 0.028, 0.004, 0.0],
		[W - 0.004, H - 0.004, 0.005, 0.0], [W, H, 0.006, -0.002], [W, H, 0.006, -0.020]]), paint, Vector3(W * 0.5 + 0.003, 0, 0), leaf)
	for y in [-0.34, 0.34]:
		_ws._cylinder(0.0055, 0.060, Vector3(0, y, 0.002), _ws._mat(Color("b4b8ba"), 0.25), leaf, -1.0, 10)
	var lock := Vector3(W - 0.030, 0, 0)
	_ws._turned([[0.013, -0.016], [0.013, -0.006], [0.011, -0.004], [0.0, -0.004]], lock, _ws._mat(Color("b4b8ba"), 0.25), leaf, 16)
	_ws._box(Vector3(0.050, 0.014, 0.003), lock + Vector3(0.008, 0, 0.0), _ws._mat(Color("b4b8ba"), 0.25), leaf, 0.001)
	_ws._screw(lock + Vector3(0, 0, 0.0015), 0.004, leaf)
	var card := Vector3(0.30, 0.095, -0.0148)
	_print(Vector2(0.210, 0.297), card, LIST, prints, leaf)
	for x in [-1.0, 1.0]:
		for y in [-1.0, 1.0]:
			_ws._box(Vector3(0.040, 0.014, 0.0006), card + Vector3(x * 0.101, y * 0.1445, 0.0011), _ws._mat(Color("c3b98f"), 0.5), leaf, 0.0).rotation.z = x * y * -0.7 + y * 0.06
	_print(Vector2(0.150, 0.060), Vector3(0.30, -0.150, -0.0148), WARNING, prints, leaf)

	# The cable of each circuit goes up through the ceiling, and the one from the road comes up from the floor.
	var sheath := _ws._mat(Color("c4c2b4"), 0.6)
	var top := Quarters.LOW - HIGH
	for i in CIRCUITS.size():
		if CIRCUITS[i][1] == 0:
			continue
		var x := _cable(i)
		var r: float = 0.0085 if CIRCUITS[i][2] == 3 else 0.0065
		_ws._cylinder(r, top - 0.392, Vector3(x, (top + 0.392) * 0.5, 0.022), sheath, n, -1.0, 8)
		_ws._cylinder(0.0125, 0.014, Vector3(x, H * 0.5 + 0.007, 0.022), black, n, -1.0, 6)
	_ws._box(Vector3(0.500, 0.018, 0.004), Vector3(0, H * 0.5 + 0.14, 0.032), _ws._mat(Color("b4b8ba"), 0.25), n, 0.001)
	for x in [-0.244, 0.244]:
		_ws._box(Vector3(0.012, 0.018, 0.030), Vector3(x, H * 0.5 + 0.14, 0.015), _ws._mat(Color("b4b8ba"), 0.25), n, 0.001)
		_ws._screw(Vector3(x, H * 0.5 + 0.14, 0.034), 0.004, n)
	_ws._rod(Vector3(ROAD, -HIGH, 0.030), Vector3(ROAD, -H * 0.5, 0.030), 0.014, _ws._mat(Color("35383a"), 0.6), n)
	_ws._cylinder(0.022, 0.018, Vector3(ROAD, -H * 0.5 - 0.009, 0.030), black, n, -1.0, 6)
	for y in [-0.65, -1.05]:
		_ws._box(Vector3(0.036, 0.016, 0.047), Vector3(ROAD, y, 0.0235), _ws._mat(Color("b4b8ba"), 0.25), n, 0.003)
		for s in [-1.0, 1.0]:
			_ws._box(Vector3(0.020, 0.016, 0.003), Vector3(ROAD + s * 0.026, y, 0.0015), _ws._mat(Color("b4b8ba"), 0.25), n, 0.001)
			_ws._screw(Vector3(ROAD + s * 0.028, y, 0.003), 0.0035, n)


## How far to the side the cable of circuit `i` is.
func _cable(i: int) -> float:
	return (i - 6.5) * 0.036


## A part of the sheet of print for the fuse box.
func _print(dims: Vector2, at: Vector3, cut: Rect2, prints: Material, parent: Node3D) -> void:
	_ws._mesh(Shapes.sheet(dims, _ws._portion(cut, SHEET), _ws._level, 1), prints, at, parent)


## A screw-in fuse: a porcelain cover of the size `d`, with a raised ring around its opening, and in that a cap
## with a window. The dot behind the window drops off when the fuse blows. For 0 A it is an empty socket.
func _fuse(at: Vector3, d: Vector2, amps: int, blown: bool, parent: Node3D) -> void:
	var china := Color("d6d1c0") if d == HOLDER else Color("d9cfba")
	var k := d.x / HOLDER.x
	var hole := at + Vector3(0, d.y * 0.085, 0.050)  # the middle of the opening, a little over that of the cover
	var body: Array[PackedVector2Array] = []
	for size in [d, d, Vector2(d.x - 0.004, d.y - 0.014 * k)]:
		body.append(Shapes.rounded(size, 0.005, 3, 1))
	var around := PackedVector2Array()
	for p in body[2]:
		around.append(Vector2(0, d.y * 0.085) + (p - Vector2(0, d.y * 0.085)).normalized() * 0.0165 * k)
	body.append(around)
	_shell(body, [0.0, 0.037, 0.050, 0.050], _ws._mat(china, 0.35), at, parent)
	_round([[0.0208 * k, 0.0], [0.0202 * k, 0.0035], [0.0186 * k, 0.0045], [0.0166 * k, 0.0]], hole, china, parent, 18)
	# The bulge in the ring, with the screw that holds the cover.
	var bulge := hole + Vector3(-0.0140, 0.0140, 0.0) * k
	_round([[0.0052, 0.0], [0.0048, 0.0040], [0.0028, 0.0040]], bulge, china, parent, 7)
	_round([[0.0029, 0.0039], [0.0, 0.0039]], bulge, Color("1d1916"), parent, 6)
	if amps == 0:
		# You see down into the thread. The ring at the bottom only lets in a fuse of its size or less.
		var thread := []
		for t in 3:
			thread.append([0.0166, -0.002 - t * 0.009])
			thread.append([0.0148, -0.0065 - t * 0.009])
		_round(thread + [[0.0148, -0.0300]], hole, Color("8d877a"), parent, 18)
		_round([[0.0148, -0.0290], [0.0125, -0.0270], [0.0060, -0.0270], [0.0045, -0.0330], [0.0, -0.0330]], hole, COLORS[10], parent, 18)
		_round([[0.0045, -0.0325], [0.0, -0.0322]], hole, Color("5c4729"), parent, 8)
		return
	_round([[0.0168 * k, 0.0004], [0.0, 0.0004]], hole, Color("1d1916"), parent, 10)
	# The cap: a neck, an edge like a doughnut, and the window.
	var shape := [[0.0148, 0.0004], [0.0150, 0.0125], [0.0179, 0.0170], [0.0181, 0.0215], [0.0163, 0.0256], [0.0130, 0.0260], [0.0110, 0.0232]]
	_round(shape.map(func(p: Array) -> Array: return [p[0] * k, p[1]]), hole, Color("dedbd0"), parent, 18)
	_round([[0.0112 * k, 0.0238], [0.0098 * k, 0.0238]], hole, Color("9a958a"), parent, 14)
	_round([[0.0099 * k, 0.0236], [0.0, 0.0236]], hole, Color("b9b3a4"), parent, 12)
	for s: float in [-1.0, 1.0]:  # two tiny holes
		var way := Vector2.from_angle(at.x * 61.0 + at.y * 47.0) * 0.0152 * k * s
		_round([[0.0010, 0.0264], [0.0, 0.0265]], hole + Vector3(way.x, way.y, 0), Color("4a443c"), parent, 5)
	if blown:
		# It lies at the bottom of the window, and has left a dark hole.
		_round([[0.0024, 0.0239], [0.0, 0.0239]], hole, Color("1d1916"), parent, 8)
		_round([[0.0025, 0.0236], [0.0025, 0.0246], [0.0, 0.0248]], hole + Vector3(0.0022, -0.0066, 0), COLORS[amps], parent, 8)
		return
	_round([[0.0026 * k, 0.0236], [0.0026 * k, 0.0244], [0.0, 0.0247]], hole, COLORS[amps], parent, 8)


## A case that faces you, through outlines with equally many points, each so far out from `at`.
func _shell(outlines: Array[PackedVector2Array], out: Array, m: Material, at: Vector3, parent: Node3D) -> void:
	var rows: Array[PackedVector3Array] = []
	for k in outlines.size():
		var ring := PackedVector3Array()
		for p in outlines[k]:
			ring.append(Vector3(p.x, out[k], -p.y))
		ring.append(ring[0])
		rows.append(ring)
	_ws._mesh(Shapes.grid(rows), m, at, parent).rotation.x = PI * 0.5


## Something round that faces you, with the shine of porcelain.
func _round(profile: Array, at: Vector3, c: Color, parent: Node3D, segs: int) -> void:
	_ws._mesh(Shapes.turned(profile, segs), _ws._mat(c, 0.35), at, parent).rotation.x = PI * 0.5


## The meter: a tall black case with a small window high up, over the cover of the block where the cables go in. The
## power company has sealed it. `at` is the middle of the case.
func _build_meter(at: Vector3, prints: Material, n: Node3D) -> void:
	var black := _ws._mat(Color("1b1c1f"), 0.3)
	var window := Vector2(0, 0.052)
	# A little wider at the bottom, and in front it turns in to the window.
	var case: Array[PackedVector2Array] = []
	for size: Vector2 in [Vector2(0.178, 0.260), Vector2(0.178, 0.260), Vector2(0.173, 0.255), Vector2(0.162, 0.244)]:
		var ring := Shapes.rounded(size, 0.016, 4, 1)
		for i in ring.size():
			ring[i].x *= 1.0 - 0.26 * ring[i].y
		case.append(ring)
	for size: Vector2 in [Vector2(0.092, 0.123), Vector2(0.087, 0.118), Vector2(0.086, 0.117)]:
		var ring := Shapes.rounded(size, 0.004, 4, 1)
		for i in ring.size():
			ring[i] += window
		case.append(ring)
	_shell(case, [0.012, 0.118, 0.130, 0.135, 0.135, 0.133, 0.120], black, at, n)
	for x in [-0.052, 0.054]:
		for y in [0.120, -0.018]:
			_round([[0.0036, 0.1350], [0.0033, 0.1354], [0.0, 0.1354]], at + Vector3(x, y, 0), Color("26272a"), n, 10)
	var face := at + Vector3(window.x, window.y, 0.1205)
	_print(Vector2(0.086, 0.117), face, METER_FACE, prints, n)
	# The edge of the disc, in its slot, with the red mark that you count.
	_ws._cylinder(0.040, 0.0018, face + Vector3(0, -0.0245, -0.034), _ws._mat(Color("b4b8ba"), 0.25), n, -1.0, 28)
	_ws._box(Vector3(0.005, 0.0022, 0.002), face + Vector3(0.007, -0.0245, 0.0047), _ws._mat(Color("a02c20"), 0.35), n, 0.0)
	# The cover over the cables. It gets narrower downwards.
	var low := at + Vector3(0, -0.164, 0)
	var cover: Array[PackedVector2Array] = []
	for size: Vector2 in [Vector2(0.136, 0.072), Vector2(0.136, 0.072), Vector2(0.130, 0.066), Vector2.ZERO]:
		var ring := Shapes.rounded(size, 0.006 if size else 0.0, 3, 0)
		for i in ring.size():
			ring[i].x *= 1.0 + 3.6 * ring[i].y
		cover.append(ring)
	_shell(cover, [0.012, 0.094, 0.099, 0.099], black, low, n)
	for x in [-0.062, 0.062]:
		_ws._screw(low + Vector3(x, 0.024, 0.099), 0.0045, n)
	var seal := low + Vector3(0.062, 0.024, 0.102)
	_ws._mesh(Shapes.tube([seal, seal + Vector3(-0.006, -0.012, 0.002), seal + Vector3(-0.012, -0.018, 0.0)], 0.0008, 3, 4), _ws._mat(Color("b4b8ba"), 0.25), Vector3.ZERO, n)
	_ws._turned([[0.0050, -0.003], [0.0050, 0.001], [0.0040, 0.002], [0.0, 0.002]], seal + Vector3(-0.013, -0.021, 0.0), _ws._mat(Color("8c9192"), 0.5), n, 10)


func _wire(points: Array, r: float, c: Color, parent: Node3D, steps := 4) -> void:
	_ws._mesh(Shapes.tube(points, r, steps, 6 if r > 0.0030 else 4), _ws._mat(c, 0.5), Vector3.ZERO, parent)


## Earth is yellow and green: a green stripe along a yellow wire.
func _earth_wire(points: Array, parent: Node3D, steps := 4) -> void:
	_wire(points, 0.0021, Color("b79f2b"), parent, steps)
	_wire(points.map(func(p: Vector3) -> Vector3: return p + Vector3(-0.0010, 0.0006, 0.0010)), 0.0014, Color("3f6e35"), parent, steps)


## The little wiring that shows: the ends of the cables at the top, and the thick wires at the meter. The rest is
## behind the porcelain.
func _build_wiring(n: Node3D) -> void:
	const BLACK := Color("232527")
	const WHITE := Color("b9b6a8")
	const BROWN := Color("5a3a2a")
	# The bar at the top, where the earth wires are screwed down.
	var brass := _ws._mat(Color("a98a4a"), 0.3)
	_ws._box(Vector3(0.360, 0.036, 0.004), Vector3(0, 0.385, 0.060), _ws._mat(Color("b4b8ba"), 0.25), n, 0.001)
	_ws._box(Vector3(0.290, 0.014, 0.014), Vector3(0, 0.385, 0.074), brass, n, 0.0015)
	for x in [-0.155, 0.155]:
		_ws._box(Vector3(0.022, 0.030, 0.024), Vector3(x, 0.385, 0.072), _ws._mat(Color("8d9089"), 0.5), n, 0.002)
		_ws._box(Vector3(0.012, 0.026, 0.050), Vector3(x, 0.385, 0.035), _ws._mat(Color("b4b8ba"), 0.25), n, 0.001)
	for i in 14:
		var x := (i - 6.5) * 0.0195
		var out := _cable(i)
		_ws._screw(Vector3(x, 0.385, 0.081), 0.0045, n)
		_earth_wire([Vector3(x, 0.380, 0.074), Vector3(x, 0.364, 0.075), Vector3(lerpf(x, out, 0.5), 0.352, 0.056), Vector3(out, 0.362, 0.034), Vector3(out, 0.394, 0.024)], n, 2)
		# The others go straight down behind the porcelain.
		for k in CIRCUITS[i][2]:
			var dx: float = (k - (CIRCUITS[i][2] - 1) * 0.5) * 0.0055
			_wire([Vector3(out + dx * 0.6, 0.394, 0.020), Vector3(out + dx, 0.345, 0.024), Vector3(out + dx, 0.285, 0.020)], 0.0019, [BLACK, WHITE, BROWN][k], n, 2)
	# From the road into the meter, and from that to the main switch and the main fuses.
	for i in 3:
		var c: Color = [BLACK, WHITE, BROWN][i]
		_wire([Vector3(ROAD + (i - 1) * 0.009, -0.468, 0.030), Vector3(ROAD - 0.034 + i * 0.011, -0.420, 0.046), Vector3(ROAD - 0.040 + i * 0.013, -0.370, 0.050)], 0.0042, c, n, 3)
		_wire([Vector3(ROAD + 0.014 + i * 0.013, -0.370, 0.050), Vector3(ROAD + 0.022 + i * 0.012, -0.392 + i * 0.004, 0.050), Vector3(ROAD + 0.060, -0.412 + i * 0.010, 0.050), Vector3(0.130, -0.412 + i * 0.010, 0.050),
			Vector3(0.209 - i * 0.012, -0.385 + i * 0.010, 0.050), Vector3(0.231 - i * 0.012, -0.300, 0.050), Vector3(0.231 - i * 0.012, -0.160, 0.050)], 0.0042, c, n, 4)
	_ws._cylinder(0.020, 0.014, Vector3(ROAD, -0.460, 0.032), _ws._mat(Workshop.BLACK, 0.5), n, -1.0, 14)
	# The main earth, in a clamp, and up along the side to the bar.
	var clamp := Vector3(-0.262, -0.370, 0.040)
	_ws._box(Vector3(0.046, 0.020, 0.030), clamp, _ws._mat(Color("8d9089"), 0.5), n, 0.002)
	_ws._box(Vector3(0.036, 0.013, 0.012), clamp + Vector3(0, 0, 0.018), brass, n, 0.0015)
	for s in [-1.0, 1.0]:
		_ws._screw(clamp + Vector3(s * 0.009, 0, 0.024), 0.0045, n)
	_earth_wire([Vector3(-0.250, -0.378, 0.058), Vector3(-0.240, -0.410, 0.056), Vector3(-0.180, -0.432, 0.046), Vector3(ROAD - 0.012, -0.468, 0.038)], n)
	_earth_wire([Vector3(-0.272, -0.362, 0.058), Vector3(-0.284, -0.320, 0.050), Vector3(-0.286, -0.100, 0.026), Vector3(-0.286, 0.034, 0.018)], n)


## Spare fuses, in a small carton on the bottom of the case. Someone took one out.
func _build_spare_fuses(at: Vector3, n: Node3D) -> void:
	var card := _ws._mat(Color("8f7a57"), 0.9)
	var china := _ws._mat(Color("dedbd0"), 0.35)
	var ends := _ws._mat(Color("a98a4a"), 0.3)
	var cartridge := func(place: Transform3D, amps: int) -> void:
		var foot := 0.0040 if amps == 10 else 0.0050
		var spare := Node3D.new()
		n.add_child(spare)
		spare.transform = place
		# The narrow end only fits where the fuse is not too big.
		_ws._mesh(Shapes.turned([[0.0, 0.0], [foot, 0.0], [foot, 0.007]], 12), ends, Vector3.ZERO, spare)
		_ws._mesh(Shapes.turned([[0.0055, 0.007], [0.0060, 0.013], [0.0105, 0.017], [0.0105, 0.043]], 14), china, Vector3.ZERO, spare)
		_ws._mesh(Shapes.turned([[0.0108, 0.043], [0.0108, 0.048], [0.0, 0.049]], 14), ends, Vector3.ZERO, spare)
		_ws._mesh(Shapes.turned([[0.0028, 0.049], [0.0028, 0.0502], [0.0, 0.0503]], 8), _ws._mat(COLORS[amps], 0.35), Vector3.ZERO, spare)
	for s in [-1.0, 1.0]:
		_ws._box(Vector3(0.076, 0.036, 0.002), at + Vector3(0, 0.018, s * 0.013), card, n, 0.0)
		_ws._box(Vector3(0.002, 0.036, 0.028), at + Vector3(s * 0.038, 0.018, 0), card, n, 0.0)
	for i in 2:
		cartridge.call(Transform3D(Basis(Vector3.BACK, 0.05 - i * 0.12), at + Vector3(-0.024 + i * 0.024, 0.002, 0)), [10, 16][i])
	cartridge.call(Transform3D(Basis(Vector3.UP, 0.5) * Basis(Vector3.BACK, -PI * 0.5), at + Vector3(0.052, 0.0110, 0.0)), 10)


## All the print in the fuse box. Static, since it is drawn again when the language changes, and this object is
## gone by then.
static func _draw_sheet(c: Control, ws: Workshop) -> void:
	var ink := Color("2b2d2f")
	var font := c.get_theme_default_font()
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Workshop.PAPER)
	# The list of circuits: typed, but for what had to be added.
	var w := LIST.size.x
	ws._centred(c, "FUSE BOX", 34, w, 22, ink)
	ws._centred(c, "R.R.O.  230 V", 52, w, 12, ink)
	for i in CIRCUITS.size():
		var y := 92.0 + i * 30.0 + (i / IN_ROW) * 12.0
		var amps: int = CIRCUITS[i][1]
		if i % IN_ROW == 0:
			c.draw_line(Vector2(24, y - 24), Vector2(w - 24, y - 24), ink, 1.5)
		c.draw_string(font, Vector2(24, y), str(i + 1), HORIZONTAL_ALIGNMENT_RIGHT, 24, 16, ink)
		ws._write(c, CIRCUITS[i][0], Vector2(64, y), 16, ink if amps else Color(ink, 0.6))
		if amps:
			c.draw_string(font, Vector2(w - 114, y), "%d x %d A" % [CIRCUITS[i][2], amps], HORIZONTAL_ALIGNMENT_RIGHT, 90, 16, ink)
		if i == BLOWN:
			Workshop.scrawl(c, "again!", Vector2(246, y + 1), 17.0, Color("a8322a"))
	# Their numbers.
	for i in CIRCUITS.size():
		c.draw_string(font, Vector2(430, 27) + Vector2(i % 6, i / 6) * NUMBER, str(i + 1), HORIZONTAL_ALIGNMENT_CENTER, NUMBER.x, 30, ink)
	ws._centred(c, "MAIN FUSES  63 A", MAINS.position.y + 28, MAINS.size.x, 23, ink, MAINS.position.x)
	_draw_meter_face(c, ws, METER_FACE.position)
	# The main switch: on when the grip points up.
	var o := SWITCH_FACE.get_center()
	c.draw_rect(SWITCH_FACE, Color("c9c3ae"))
	c.draw_string(font, o + Vector2(-30, -65), "1", HORIZONTAL_ALIGNMENT_CENTER, 60, 28, ink)
	c.draw_string(font, o + Vector2(50, 10), "0", HORIZONTAL_ALIGNMENT_CENTER, 60 - 26, 28, Color("a02c20"))
	c.draw_string(font, o + Vector2(-85, 88), "63 A  500 V", HORIZONTAL_ALIGNMENT_CENTER, 170, 15, ink)
	# The warning.
	var r := WARNING
	c.draw_rect(r, Color("c9a832"))
	c.draw_rect(r.grow(-6), ink, false, 2.5)
	var tip := r.position + Vector2(50, 26)
	c.draw_colored_polygon(PackedVector2Array([tip, tip + Vector2(34, 62), tip + Vector2(-34, 62)]), ink)
	c.draw_colored_polygon(PackedVector2Array([tip + Vector2(0, 10), tip + Vector2(25, 56), tip + Vector2(-25, 56)]), Color("c9a832"))
	c.draw_colored_polygon(PackedVector2Array([tip + Vector2(3, 19), tip + Vector2(-8, 40), tip + Vector2(0, 40), tip + Vector2(-3, 54), tip + Vector2(8, 34), tip + Vector2(0, 34)]), ink)
	ws._centred(c, "Main switch off", r.position.y + 52, 196, 18, ink, r.position.x + 94)
	ws._centred(c, "before you change a fuse", r.position.y + 78, 196, 14, ink, r.position.x + 94)


## Two rows of number wheels, over the slot with the disc. One counts all the power, and the other only what is
## used while it is over the limit in the small window.
static func _draw_meter_face(c: Control, ws: Workshop, at: Vector2) -> void:
	var ink := Color("2b2d2f")
	var font := c.get_theme_default_font()
	var w := METER_FACE.size.x
	c.draw_rect(Rect2(at, METER_FACE.size), Color("d3d3cb"))
	c.draw_string(font, at + Vector2(0, 24), "CORVAL", HORIZONTAL_ALIGNMENT_CENTER, w, 17, ink)
	for row in 2:
		var o := at + Vector2(38, 50 + row * 92)
		ws._centred(c, ["OVER LIMIT", "TOTAL"][row], o.y - 6, w, 13, ink, at.x)
		c.draw_rect(Rect2(o, Vector2(182, 38)), Workshop.BLACK)
		for i in 6:
			var wheel := Rect2(o + Vector2(5 + i * 30, 5), Vector2(22, 28))
			c.draw_rect(wheel, Color("3a3d3f"))
			c.draw_string(font, wheel.position + Vector2(0, 22), ["043740", "482136"][row][i], HORIZONTAL_ALIGNMENT_CENTER, 22, 22, Color("dedbd0"))
		c.draw_rect(Rect2(o + Vector2(152, 2), Vector2(28, 34)), Color("a83a2a"), false, 3.0)
		c.draw_string(font, o + Vector2(148, 35), ",", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color("dedbd0"))
	c.draw_string(font, at + Vector2(0, 114), "No. 730 418", HORIZONTAL_ALIGNMENT_CENTER, w, 12, ink)
	for x in [40.0, w - 40.0]:
		c.draw_circle(at + Vector2(x, 108), 6.0, Color("8f9290"), true, -1.0, true)
		c.draw_line(at + Vector2(x - 4, 110), at + Vector2(x + 4, 106), ink, 1.5)
	c.draw_string(font, at + Vector2(0, 202), "3 x 230 V    10 (60) A    50 Hz", HORIZONTAL_ALIGNMENT_CENTER, w, 13, ink)
	c.draw_string(font, at + Vector2(0, 222), "120 r / kWh", HORIZONTAL_ALIGNMENT_CENTER, w, 13, ink)
	# The slot is 24.5 mm below the middle. The arrows show which way the disc turns.
	var slot := at + Vector2(w * 0.5, METER_FACE.size.y * 0.5 + 73.5)
	c.draw_rect(Rect2(slot - Vector2(74, 10), Vector2(148, 20)), Workshop.BLACK)
	for x in [-94.0, 82.0]:
		c.draw_line(slot + Vector2(x, 0), slot + Vector2(x + 10, 0), ink, 2.0)
		c.draw_colored_polygon(PackedVector2Array([slot + Vector2(x + 5, -5), slot + Vector2(x + 14, 0), slot + Vector2(x + 5, 5)]), ink)
	c.draw_string(font, at + Vector2(16, 300), "1968", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, ink)
	ws._write(c, "LIMIT", at + Vector2(84, 300), 13, ink)
	c.draw_rect(Rect2(at + Vector2(154, 284), Vector2(56, 22)), Color("eeeee8"))
	c.draw_rect(Rect2(at + Vector2(154, 284), Vector2(56, 22)), ink, false, 1.0)
	c.draw_string(font, at + Vector2(154, 300), "8000", HORIZONTAL_ALIGNMENT_CENTER, 56, 14, ink)
	c.draw_string(font, at + Vector2(216, 300), "W", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, ink)
	# A reflection in the glass.
	c.draw_colored_polygon(PackedVector2Array([at + Vector2(0, 250), at + Vector2(150, 0), at + Vector2(215, 0), at + Vector2(0, 340)]), Color(1, 1, 1, 0.10))
