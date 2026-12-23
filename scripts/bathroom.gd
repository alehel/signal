class_name Bathroom
extends RefCounted
## The bathroom: the toilet, the basin, the shower and the washing machine.
##
## Built with the station's own functions, as the other rooms are. What they share is in quarters.gd.

## The washing machine, in metres. The lettering, the glass of its door and the box on it are on one sheet.
const WASHER_FRONT := 0.5785  ## From the wall.
const WASHER_DOOR := 0.394    ## The height of the middle of the door.
const WASHER_PANEL := Vector2(0.0885, 0.757)  ## The middle of the printed film.
## On the film, in metres from its middle. The dials have their radius as z.
const WASHER_BUTTONS := [-0.180, -0.152, -0.124, -0.096]
const WASHER_BUTTONS_Y := -0.013
const WASHER_LAMP := Vector2(-0.060, -0.013)
const WASHER_HEAT := Vector3(0.006, -0.002, 0.0185)
const WASHER_DIAL := Vector3(0.133, 0.0, 0.0265)
const WASHER_PX := 3000.0     ## Pixels to a metre.
const WASHER_SHEET := Vector2i(1188, 748)
const WASHER_FILM := Rect2(0, 0, 1188, 258)
const WASHER_LIST := Rect2(0, 262, 444, 102)
const WASHER_BOX := Rect2(0, 368, 278, 378)
const WASHER_BOX_SIDE := Rect2(282, 368, 113, 378)
const WASHER_GLASS := Rect2(450, 262, 484, 484)

var _q: Quarters
var _st: Station


func _init(quarters: Quarters) -> void:
	_q = quarters
	_st = quarters._st


func build() -> void:
	var r: Rect2 = FloorPlan.ROOMS.bathroom
	var tiles := _st._grained(Color("c9cfc6"), "tiles", 1.0)
	tiles.roughness = 0.35
	tiles.uv1_scale = Vector3.ONE / 1.2
	var slabs := _st._grained(Color("6f8a88"), "tiles", 1.0)
	slabs.roughness = 0.45
	slabs.uv1_scale = Vector3.ONE / 0.8
	_q._shell("bathroom", tiles, slabs, false)
	_q._batten("bathroom light", Vector2(r.get_center().x, 8.9), 0.64, true, 0.62, 4.0)
	_st._build_switch("bathroom light")
	_build_toilet()
	_build_basin()
	_build_shower()
	_build_washer()


## The toilet, and the paper on the wall beside it.
func _build_toilet() -> void:
	var r: Rect2 = FloorPlan.ROOMS.bathroom
	var china := _st._mat(Color("dfe0d8"), 0.2)
	var chrome := _st._mat(Color("a4a6a6"), 0.2)
	var white := _st._mat(Color("d5d3c6"), 0.4)
	var black := _st._mat(Color("26282b"), 0.4)
	var gap := _st._mat(Color("3a3d3a"))
	var n := _st._on_wall(Vector3(0.75, 0, r.end.y), PI)
	_st._shadow(Vector2(0.54, 0.88), Vector3(0.75, 0.003 - Station.TOP, r.end.y - 0.40))

	# The body is one piece, from the foot to the shelf that the cistern stands on.
	# Each ring is [half the width, back, where it is widest, front, y, how square the back is].
	var body: Array[PackedVector3Array] = []
	var rings := [[0.119, 0.050, 0.27, 0.512, 0.003, 2.8], [0.121, 0.048, 0.27, 0.514, 0.010, 2.8], [0.119, 0.050, 0.27, 0.512, 0.020, 2.8], [0.111, 0.056, 0.27, 0.502, 0.034, 2.8],
		[0.102, 0.062, 0.27, 0.490, 0.060, 2.8], [0.096, 0.066, 0.28, 0.482, 0.100, 2.8], [0.095, 0.066, 0.28, 0.482, 0.150, 2.8], [0.101, 0.062, 0.29, 0.494, 0.200, 2.9],
		[0.116, 0.054, 0.31, 0.522, 0.245, 3.1], [0.137, 0.042, 0.34, 0.563, 0.285, 3.4], [0.158, 0.030, 0.38, 0.608, 0.322, 3.7], [0.173, 0.022, 0.41, 0.642, 0.354, 4.0],
		[0.180, 0.018, 0.42, 0.657, 0.376, 4.2], [0.181, 0.017, 0.42, 0.660, 0.388, 4.2], [0.179, 0.019, 0.42, 0.658, 0.395, 4.2], [0.174, 0.024, 0.42, 0.653, 0.399, 4.2], [0.165, 0.033, 0.42, 0.644, 0.400, 4.2]]
	for k in rings.size() * 2 - 1:
		# Half way between two of them is another, on a curve through them all.
		var q: Array = rings[k / 2]
		if k % 2:
			q = range(6).map(func(i: int) -> float:
				return cubic_interpolate(rings[k / 2][i], rings[k / 2 + 1][i], rings[maxi(k / 2 - 1, 0)][i], rings[mini(k / 2 + 2, rings.size() - 1)][i], 0.5))
		body.append(_egg(q[0], q[1], q[2], q[3], q[4], q[5]))
	_st._mesh(_skin(body), china, Vector3.ZERO, n)
	# A bead of sealant along the floor.
	_st._mesh(_skin([_egg(0.125, 0.044, 0.27, 0.518, 0.0), _egg(0.123, 0.046, 0.27, 0.516, 0.004), _egg(0.117, 0.052, 0.27, 0.510, 0.006)]), _st._mat(Color("9a9b92"), 0.4), Vector3.ZERO, n)
	# The screws in the foot, under caps.
	for s in [-1.0, 1.0]:
		var cap := _st._mesh(Shapes.turned([[0.0125, -0.006], [0.0125, 0.003], [0.0100, 0.007], [0.0050, 0.009], [0.0, 0.0095]], 16), white, Vector3(s * 0.108, 0.041, 0.275), n)
		cap.rotation.z = -s * 1.05

	# The seat and the lid rest on small buffers, with shadow in between.
	var ring := func(inset: float, y: float) -> PackedVector3Array:
		return _egg(0.185 - inset, 0.222 + inset, 0.42, 0.665 - inset, y, 3.2)
	_st._mesh(_skin([ring.call(0.016, 0.400), ring.call(0.016, 0.432)]), gap, Vector3.ZERO, n)
	_st._mesh(_skin([ring.call(0.010, 0.4065), ring.call(0.004, 0.4070), ring.call(0.001, 0.4095), ring.call(0.0, 0.4130), ring.call(0.001, 0.4180), ring.call(0.004, 0.4215), ring.call(0.010, 0.4230)]),
		white, Vector3.ZERO, n)
	_st._mesh(_skin([ring.call(0.008, 0.4280), ring.call(0.003, 0.4285), ring.call(0.001, 0.4300), ring.call(0.0, 0.4340), ring.call(0.001, 0.4395), ring.call(0.004, 0.4440), ring.call(0.010, 0.4470),
		ring.call(0.020, 0.4487), ring.call(0.050, 0.4510), ring.call(0.100, 0.4530)]), white, Vector3.ZERO, n)
	for at: Vector2 in [Vector2(0.098, 0.585), Vector2(0.160, 0.350)]:
		for s in [-1.0, 1.0]:
			_st._cylinder(0.010, 0.030, Vector3(s * at.x, 0.4148, at.y), black, n, -1.0, 12)
	# Two hinges: a cap over the bolt, and a barrel that the seat and the lid turn on.
	for s in [-1.0, 1.0]:
		_st._mesh(Shapes.turned([[0.0175, 0.0], [0.0175, 0.006], [0.0155, 0.009], [0.0100, 0.010], [0.0100, 0.026], [0.0, 0.027]], 20), white, Vector3(s * 0.082, 0.399, 0.206), n)
		_st._mesh(Shapes.turned([[0.0, -0.029], [0.0085, -0.029], [0.0105, -0.027], [0.0105, 0.027], [0.0085, 0.029], [0.0, 0.029]], 16), white, Vector3(s * 0.082, 0.430, 0.207), n).rotation.z = PI * 0.5
		_st._box(Vector3(0.017, 0.010, 0.034), Vector3(s * 0.0985, 0.434, 0.224), white, n, 0.003)
		_st._box(Vector3(0.017, 0.010, 0.034), Vector3(s * 0.0655, 0.418, 0.224), white, n, 0.003)

	_build_cistern(n, china, chrome, black, gap)

	# A brush in its pot, in the corner by the wall.
	var pot := Vector3(0.355, 0, 0.115)
	var green := _st._mat(Color("4f7a74"), 0.3)
	_st._shadow(Vector2(0.20, 0.20), Vector3(0.75 - pot.x, 0.004 - Station.TOP, r.end.y - pot.z))
	_st._mesh(Shapes.turned([[0.050, 0.0], [0.053, 0.003], [0.053, 0.010], [0.046, 0.016], [0.049, 0.110], [0.051, 0.113], [0.050, 0.117], [0.047, 0.117], [0.045, 0.090], [0.0, 0.090]], 28), green, pot, n)
	var brush := Node3D.new()
	n.add_child(brush)
	brush.position = pot + Vector3(0, 0.090, 0)
	brush.rotation = Vector3(0.05, 0, -0.07)
	_st._mesh(Shapes.turned([[0.040, 0.0], [0.040, 0.018], [0.036, 0.024], [0.014, 0.029], [0.0075, 0.038], [0.0065, 0.120], [0.0070, 0.160], [0.0105, 0.190], [0.0115, 0.250], [0.0095, 0.268], [0.0, 0.273]], 18), white, Vector3.ZERO, brush)

	_build_paper(_st._on_wall(Vector3(r.position.x, 0.72, 10.15), PI * 0.5), chrome)


## The cistern, with its loose lid, the knob you pull and the water that comes to it.
func _build_cistern(n: Node3D, china: Material, chrome: Material, black: Material, gap: Material) -> void:
	# Lofts face you, so these are laid on their backs: the sections run up, and their y is towards the wall.
	var stack := func(sections: Array, m: Material) -> void:
		_st._mesh(Shapes.loft(sections, true, true, true), m, Vector3.ZERO, n).rotation.x = -PI * 0.5
	stack.call([[0.280, 0.100, 0.026, 0.408, -0.080], [0.280, 0.100, 0.026, 0.398, -0.080]], gap)
	stack.call([[0.374, 0.168, 0.034, 0.762, -0.094], [0.378, 0.170, 0.035, 0.752, -0.095], [0.376, 0.169, 0.035, 0.700, -0.0945], [0.360, 0.160, 0.036, 0.520, -0.090], [0.350, 0.154, 0.037, 0.450, -0.087],
		[0.344, 0.151, 0.037, 0.424, -0.0855], [0.337, 0.146, 0.035, 0.411, -0.083], [0.327, 0.138, 0.032, 0.405, -0.081], [0.312, 0.124, 0.028, 0.403, -0.080]], china)
	stack.call([[0.362, 0.156, 0.030, 0.768, -0.094], [0.362, 0.156, 0.030, 0.758, -0.094]], gap)
	stack.call([[0.240, 0.080, 0.020, 0.8045, -0.098], [0.340, 0.140, 0.030, 0.8030, -0.098], [0.372, 0.166, 0.034, 0.8010, -0.098], [0.385, 0.177, 0.036, 0.7975, -0.098], [0.392, 0.184, 0.038, 0.7920, -0.098], [0.395, 0.187, 0.039, 0.7850, -0.098],
		[0.395, 0.187, 0.039, 0.7740, -0.098], [0.393, 0.185, 0.038, 0.7690, -0.098], [0.386, 0.178, 0.036, 0.7665, -0.098], [0.350, 0.150, 0.030, 0.7660, -0.098]], china)
	_st._text("MARNOR", Vector3(0, 0.722, 0.1812), 0.013, Color("6f8088"), n).rotation.x = -0.05

	# You pull the knob up.
	var knob := Vector3(0, 0.8040, 0.098)
	_st._mesh(Shapes.turned([[0.0290, 0.0], [0.0285, 0.003], [0.0250, 0.005], [0.0200, 0.0055]], 28), chrome, knob, n)
	_st._mesh(Shapes.turned([[0.0235, 0.0052], [0.0225, 0.0075], [0.0130, 0.0080], [0.0, 0.0080]], 24), black, knob, n)
	_st._mesh(Shapes.turned([[0.0095, 0.004], [0.0095, 0.013], [0.0140, 0.016], [0.0185, 0.019], [0.0195, 0.022], [0.0195, 0.027], [0.0180, 0.030], [0.0140, 0.0315], [0.0125, 0.0305], [0.0, 0.0300]], 28), chrome, knob, n)

	# The water: a stop valve on the wall, and a thin pipe up to the side of the cistern.
	var tap := Vector3(-0.262, 0.330, 0.0)
	var facing := func(profile: Array, z: float, m: Material, segs := 20, flats := false) -> void:
		_st._mesh(Shapes.turned(profile, segs, flats), m, tap + Vector3(0, 0, z), n).rotation.x = PI * 0.5
	facing.call([[0.027, 0.001], [0.026, 0.004], [0.018, 0.010], [0.011, 0.012], [0.0105, 0.030], [0.014, 0.031], [0.014, 0.060], [0.012, 0.062], [0.007, 0.063], [0.007, 0.070], [0.0, 0.070]], 0.0, chrome)
	facing.call([[0.0, 0.066], [0.0150, 0.066], [0.0170, 0.069], [0.0170, 0.080], [0.0150, 0.083], [0.0110, 0.0835]], 0.0, black, 12, true)
	facing.call([[0.0110, 0.0835], [0.0100, 0.0850], [0.0, 0.0855]], 0.0, chrome)
	var pipe := tap + Vector3(0, 0, 0.046)
	var inlet := Vector3(-0.181, 0.690, 0.075)
	_st._mesh(Shapes.turned([[0.0090, 0.0], [0.0090, 0.018], [0.0125, 0.019], [0.0125, 0.032], [0.0105, 0.034], [0.0, 0.034]], 6, true), chrome, pipe, n)
	_st._mesh(Shapes.tube([pipe + Vector3(0, 0.03, 0), Vector3(-0.262, 0.46, 0.048), Vector3(-0.260, 0.62, 0.068), Vector3(-0.249, 0.674, 0.074), Vector3(-0.222, 0.690, 0.075), inlet], 0.0055, 5, 10), chrome, Vector3.ZERO, n)
	_st._mesh(Shapes.turned([[0.0160, -0.006], [0.0160, 0.004], [0.0125, 0.005], [0.0125, 0.019], [0.0105, 0.021], [0.0, 0.021]], 6, true), chrome, inlet, n).rotation.z = PI * 0.5

	# The next roll of paper stands ready.
	_roll(Vector3(0.126, 0.8040 + 0.0495, 0.096), n)


## The paper on its holder: an arm from the wall, and a lid that lies on the roll.
func _build_paper(n: Node3D, chrome: Material) -> void:
	const Z := 0.066  # from the wall to the middle of the roll
	_st._mesh(Shapes.loft([[0.130, 0.066, 0.010, 0.0045], [0.134, 0.070, 0.012, 0.003], [0.134, 0.070, 0.012, 0.0]]), chrome, Vector3(0, 0.030, 0), n)
	for x in [-0.053, 0.053]:
		_st._screw(Vector3(x, 0.050, 0.0045), 0.0045, n)
	# The arm comes round the end that is nearest the corner. The other is open, for a new roll.
	_st._mesh(Shapes.tube([Vector3(-0.0635, 0.020, 0.002), Vector3(-0.0635, 0.019, 0.022), Vector3(-0.0635, 0.008, Z - 0.012), Vector3(-0.058, 0.0, Z), Vector3(0.0, 0.0, Z), Vector3(0.060, 0.0, Z)], 0.0045, 6, 10),
		chrome, Vector3.ZERO, n)
	_st._ball(0.0075, Vector3(0.060, 0.0, Z), chrome, n, 14)
	# The roll hangs from the arm by the inside of its core.
	var paper := Node3D.new()
	n.add_child(paper)
	paper.position = Vector3(0, -0.0135, Z)
	var roll := Node3D.new()
	paper.add_child(roll)
	roll.rotation.z = PI * 0.5
	_roll(Vector3.ZERO, roll)
	_loose_sheet(paper)

	# The lid: a bent plate with a rolled edge, on a hinge at the wall.
	var arc := func(radius: float, from: float, to: float) -> PackedVector2Array:
		return Shapes.arc(Vector2.ZERO, radius, from, to, 14)
	var plate: PackedVector2Array = arc.call(0.0555, 0.42, 1.72)
	plate.append_array(arc.call(0.0540, 1.72, 0.42))
	plate.append(plate[0])
	# With a hair of a miter its ends stay open. The beads cover them.
	_st._mesh(Shapes.moulding(plate, 0.116, Vector2(0.001, 0.001)), chrome, Vector3.ZERO, paper)
	for s in [-1.0, 1.0]:
		var edge := []
		for p: Vector2 in arc.call(0.0548, 0.42, 1.72):
			edge.append(Vector3(s * 0.058, p.y, p.x))
		_st._mesh(Shapes.tube(edge, 0.0016, 1, 6), chrome, Vector3.ZERO, paper)
	var lip := Vector2.from_angle(0.42 * PI * 0.5) * 0.0555
	_st._rod(Vector3(-0.059, lip.y, lip.x), Vector3(0.059, lip.y, lip.x), 0.0028, chrome, paper)
	_st._rod(Vector3(-0.0585, 0.012, 0.0135), Vector3(0.0585, 0.012, 0.0135), 0.0042, chrome, n)
	for x in [-0.040, 0.040]:
		_st._box(Vector3(0.012, 0.012, 0.014), Vector3(x, 0.012, 0.0085), chrome, n, 0.002)


## A roll of toilet paper, standing on its end, around `at`. You see its layers and its core.
func _roll(at: Vector3, parent: Node3D) -> void:
	const H := 0.0495
	const R := 0.0505
	const CORE := 0.0215
	var paper := _st._mat(Color("e4e2d8"))
	var shade := _st._mat(Color("d3d0c4"))
	_st._mesh(Shapes.turned([[R - 0.0015, -H], [R, -H + 0.0015], [R, H - 0.0015], [R - 0.0015, H]], 40), paper, at, parent)
	for s in [-1.0, 1.0]:
		var end := Node3D.new()
		parent.add_child(end)
		end.position = at
		end.rotation.x = 0.0 if s > 0.0 else PI
		# The layers bulge a little, and lie closer in some places than in others.
		var layers := [R - 0.0015, 0.0465, 0.0440, 0.0400, 0.0375, 0.0330, 0.0300, 0.0255, CORE]
		for i in layers.size() - 1:
			var y0 := H + 0.0012 * sin(float(i) / (layers.size() - 1) * PI)
			var y1 := H + 0.0012 * sin(float(i + 1) / (layers.size() - 1) * PI)
			_st._mesh(Shapes.lathe([[layers[i], y0], [layers[i + 1], y1]], 40), shade if i % 2 else paper, Vector3.ZERO, end)
		_st._mesh(Shapes.turned([[CORE, H], [CORE - 0.0016, H], [CORE - 0.0016, 0.0]], 24), _st._mat(Color("8f7355")), Vector3.ZERO, end)


## What hangs from the roll: a sheet with a curl in it, and a ragged edge where the last one was torn off.
func _loose_sheet(paper: Node3D) -> void:
	const W := 0.098
	const TEETH := 14
	var path := PackedVector3Array()
	for i in 9:
		path.append(Vector3(0, sin(1.2 - i * 0.15), cos(1.2 - i * 0.15)) * 0.0516)
	for p: Vector2 in [Vector2(0.0510, -0.020), Vector2(0.0492, -0.040), Vector2(0.0470, -0.060), Vector2(0.0455, -0.080), Vector2(0.0458, -0.098), Vector2(0.0485, -0.114), Vector2(0.0535, -0.128)]:
		path.append(Vector3(0, p.y, p.x))
	var m := _st._mat(Color("e4e2d8"))
	_st._mesh(Shapes.ribbon(path, W, Rect2(0, 0, 1, 1)), m, Vector3.ZERO, paper)
	var down := (path[-1] - path[-2]).normalized()
	var out := Vector3.RIGHT.cross(-down).normalized()
	var st := Shapes._begin()
	for i in TEETH:
		var a := path[-1] + Vector3.RIGHT * W * (float(i) / TEETH - 0.5)
		var b := a + Vector3.RIGHT * W / TEETH
		var tip: Vector3 = (a + b) * 0.5 + down * [0.0042, 0.0030, 0.0050, 0.0036, 0.0026][i % 5]
		for face: Vector3 in [out, -out]:
			Shapes._tri(st, a, b, tip, face, face, face)
	_st._mesh(st.commit_to_arrays(), m, Vector3.ZERO, paper)


## An egg-shaped outline at the height `y`: rounded in front, and squarer at the back the higher
## `square` is. `w` is half its width, which it has at `middle`.
static func _egg(w: float, back: float, middle: float, front: float, y: float, square := 2.8) -> PackedVector3Array:
	const POINTS := 64
	var pts := PackedVector3Array()
	for i in POINTS:
		var d := Vector2.from_angle((i + 0.5) * TAU / POINTS)
		if d.y < 0.0:
			d = d.sign() * Vector2(pow(absf(d.x), 2.0 / square), pow(absf(d.y), 2.0 / square))
		pts.append(Vector3(d.x * w, y, middle + d.y * (front - middle if d.y > 0.0 else middle - back)))
	return pts


## One smooth surface through rings of points, from the lowest to the highest, with a lid on top.
static func _skin(rings: Array) -> Array:
	var st := Shapes._begin()
	st.set_smooth_group(0)
	var count: int = rings[0].size()
	for i in count:
		var j := (i + 1) % count
		for k in rings.size() - 1:
			for v: Vector3 in [rings[k][i], rings[k][j], rings[k + 1][i], rings[k][j], rings[k + 1][j], rings[k + 1][i]]:
				st.add_vertex(v)
	var top: PackedVector3Array = rings[-1]
	for i in range(1, count - 1):
		for v: Vector3 in [top[0], top[i], top[i + 1]]:
			st.add_vertex(v)
	st.generate_normals()
	return st.commit_to_arrays()


## The basin, its tap, a mirror with a shelf under it, and a towel on a rail.
func _build_basin() -> void:
	var r: Rect2 = FloorPlan.ROOMS.bathroom
	var n := _st._on_wall(Vector3(r.end.x, 0, 8.325), -PI * 0.5)
	var prints := _st._drawn(BASIN_SHEET, _draw_basin_sheet.bind(_st), true, 2)
	prints.roughness = 0.4
	_build_bowl(n)
	_build_pedestal(n)
	_build_tap(n)
	_build_bevelled_mirror(Vector2(0.44, 0.58), Vector3(0, 1.57, 0), n)
	_build_shelf(n, prints)
	_build_towel(_st._on_wall(Vector3(r.end.x, 0, 7.72), -PI * 0.5))
	_st._shadow(Vector2(0.36, 0.40), Vector3(r.end.x - 0.19, 0.003 - Station.TOP, 8.325))


## The bowl, in one piece: up the outside, over the rim, across the ledge and down to the waste.
func _build_bowl(n: Node3D) -> void:
	var china := _st._mat(Color("dfe0d8"), 0.2)
	var dark := _st._mat(Color("23292a"), 0.4)
	const AROUND := 84
	var rings: Array[PackedVector3Array] = []
	# Width, back, front, where it is widest, how square the back is, and height.
	for s: Array in [
			[0.186, 0.100, 0.284, 0.18, 3.0, 0.664], [0.190, 0.098, 0.286, 0.18, 3.0, 0.667], [0.194, 0.095, 0.288, 0.18, 3.0, 0.684],
			[0.225, 0.074, 0.303, 0.18, 3.0, 0.696], [0.305, 0.032, 0.337, 0.18, 3.6, 0.722], [0.390, 0.008, 0.374, 0.18, 4.6, 0.757],
			[0.448, 0.003, 0.399, 0.18, 6.0, 0.793], [0.476, 0.002, 0.411, 0.18, 7.0, 0.818], [0.487, 0.002, 0.417, 0.18, 7.0, 0.832],
			[0.490, 0.002, 0.419, 0.18, 7.0, 0.843], [0.486, 0.004, 0.417, 0.18, 7.0, 0.851], [0.477, 0.008, 0.412, 0.18, 7.0, 0.8548],
			[0.467, 0.013, 0.407, 0.18, 7.0, 0.8545], [0.459, 0.017, 0.403, 0.18, 7.0, 0.8515]]:
		rings.append(_plan(s, AROUND))
	# The ledge, with a hollow for soap on either side of the tap.
	var edge := rings[-1]
	var mouth := _plan([0.410, 0.128, 0.381, 0.235, 2.6, 0.8495], AROUND)
	for k in range(1, 12):
		var ring := PackedVector3Array()
		for i in AROUND:
			var p := edge[i].lerp(mouth[i], k / 11.0)
			var off := Vector2((absf(p.x) - 0.155) / 0.053, (p.z - 0.073) / 0.032).abs()
			p.y -= 0.013 * (1.0 - smoothstep(0.55, 1.0, pow(pow(off.x, 3.0) + pow(off.y, 3.0), 1.0 / 3.0)))
			ring.append(p)
		rings.append(ring)
	# How much of the mouth is left at each height, on the way down to the waste.
	for s: Array in [[0.985, 0.8475], [0.968, 0.842], [0.950, 0.830], [0.925, 0.810], [0.885, 0.788], [0.82, 0.767], [0.72, 0.749], [0.58, 0.736], [0.42, 0.728], [0.26, 0.7235], [0.12, 0.720]]:
		var ring := PackedVector3Array()
		for p in mouth:
			ring.append(Vector3(p.x * s[0], s[1], WASTE.z + (p.z - WASTE.z) * s[0]))
		rings.append(ring)
	_st._mesh(_hull(rings), china, Vector3.ZERO, n)

	# The waste, which the knob behind the tap opens and shuts.
	_chrome(Shapes.turned([[0.033, 0.0], [0.032, 0.0025], [0.028, 0.0035], [0.025, 0.002], [0.024, -0.001]], 28), WASTE, n)
	_st._mesh(Shapes.turned([[0.0245, 0.0], [0.0, 0.0005]], 24), dark, WASTE + Vector3(0, 0.0004, 0), n)
	_chrome(Shapes.turned([[0.010, 0.0], [0.0205, 0.0035], [0.0205, 0.0055], [0.017, 0.0072], [0.0, 0.0085]], 28), WASTE, n)
	# The overflow, high up under the tap.
	var hole := Node3D.new()
	n.add_child(hole)
	hole.position = Vector3(0, 0.815, 0.1385)
	hole.rotation.x = -0.36
	# From the inside of the slot out over its lip.
	_chrome(Shapes.loft([[0.030, 0.0065, 0.0032, 0.0], [0.030, 0.0065, 0.0032, 0.0022], [0.0325, 0.0090, 0.0045, 0.0032], [0.0380, 0.0145, 0.0072, 0.0032], [0.0405, 0.0170, 0.0085, 0.0020], [0.0405, 0.0170, 0.0085, -0.005]], false, false), Vector3.ZERO, hole)
	_st._mesh(Shapes.loft([[0.031, 0.0075, 0.0037, 0.0004], [0.031, 0.0075, 0.0037, -0.002]]), dark, Vector3.ZERO, hole)

	# The soap, worn hollow, and a comb across the other hollow.
	var bar: Array[PackedVector3Array] = []
	for s: Array in [[0.056, 0.0], [0.068, 0.003], [0.073, 0.009], [0.070, 0.015], [0.062, 0.0185], [0.048, 0.0195], [0.026, 0.0188], [0.006, 0.0186]]:
		var w: float = s[0]
		var ring := PackedVector3Array()
		for i in 28:
			var a := Vector2.from_angle(i * TAU / 28)
			var p := Vector2(signf(a.x) * pow(absf(a.x), 0.75) * w * 0.5, signf(a.y) * pow(absf(a.y), 0.80) * w * 0.32)
			ring.append(Vector3(p.x, s[1] - 3.0 * p.x * p.x, p.y))
		bar.append(ring)
	_st._mesh(_hull(bar), _st._mat(Color("b3bd95"), 0.4), Vector3(0.156, 0.8385, 0.074), n).rotation.y = 0.16
	var comb := Node3D.new()
	n.add_child(comb)
	comb.position = Vector3(-0.158, 0.8535, 0.074)
	comb.rotation.y = 0.13
	var horn := _st._mat(Color("3a2a22"), 0.3)
	_st._box(Vector3(0.128, 0.0036, 0.009), Vector3(0, 0, -0.009), horn, comb, 0.0014)
	for x in [-0.0625, 0.0625]:
		_st._box(Vector3(0.004, 0.0032, 0.024), Vector3(x, 0, 0.002), horn, comb, 0.001)
	for i in 17:
		_st._box(Vector3(0.0038, 0.0026, 0.020), Vector3((i - 8) * 0.0069, 0, 0.003), horn, comb, 0.0)


## The foot under the bowl, and the plumbing in the gap behind it.
func _build_pedestal(n: Node3D) -> void:
	var china := _st._mat(Color("dfe0d8"), 0.2)
	var white := _st._mat(Color("d5d3c6"), 0.4)
	var dark := _st._mat(Color("23292a"), 0.4)
	var rings: Array[PackedVector3Array] = []
	for s: Array in [
			[0.204, 0.100, 0.302, 0.19, 3.4, 0.0], [0.206, 0.099, 0.303, 0.19, 3.4, 0.022], [0.200, 0.101, 0.299, 0.19, 3.4, 0.032], [0.184, 0.104, 0.286, 0.19, 3.4, 0.046],
			[0.164, 0.106, 0.268, 0.19, 3.4, 0.090], [0.150, 0.108, 0.255, 0.18, 3.4, 0.180], [0.144, 0.108, 0.250, 0.18, 3.4, 0.320], [0.148, 0.106, 0.253, 0.18, 3.2, 0.460],
			[0.162, 0.103, 0.264, 0.18, 3.1, 0.570], [0.182, 0.099, 0.281, 0.18, 3.0, 0.636], [0.190, 0.098, 0.286, 0.18, 3.0, 0.654], [0.187, 0.100, 0.284, 0.18, 3.0, 0.6595], [0.170, 0.108, 0.274, 0.18, 3.0, 0.6605]]:
		rings.append(_plan(s, 36))
	_st._mesh(_hull(rings, [1]), china, Vector3.ZERO, n)
	# The joint: the bowl rests on it, with a dark line between.
	_st._mesh(_hull([_plan([0.180, 0.104, 0.279, 0.18, 3.0, 0.658], 40), _plan([0.180, 0.104, 0.279, 0.18, 3.0, 0.667], 40)]), dark, Vector3.ZERO, n)

	# A bottle trap, and its pipe into the wall.
	_st._mesh(Shapes.turned([[0.0, 0.470], [0.022, 0.471], [0.026, 0.478], [0.027, 0.494], [0.0245, 0.496], [0.0245, 0.560], [0.028, 0.562], [0.028, 0.580], [0.017, 0.583], [0.015, 0.584], [0.015, 0.735]], 24),
		white, Vector3(0, 0, 0.058), n)
	_chrome(_rounded_bar(Vector3(0, 0.540, 0.030), Vector3(0, 0.540, 0.002), 0.016, 16), Vector3.ZERO, n)
	# Cold and hot: out of the wall, through a stop valve and up to the tap.
	for s in [-1.0, 1.0]:
		var valve := Vector3(s * 0.118, 0.545, 0.046)
		_chrome(Shapes.turned([[0.026, 0.0], [0.025, 0.004], [0.012, 0.009], [0.0085, 0.010], [0.0085, 0.040]], 14), Vector3(valve.x, valve.y, 0.001), n, Basis(Vector3.RIGHT, PI * 0.5))
		_chrome(Shapes.turned([[0.0, -0.016], [0.0105, -0.015], [0.0115, -0.008], [0.0115, 0.010], [0.0135, 0.011], [0.0135, 0.022], [0.0115, 0.024], [0.006, 0.025]], 6, true), valve, n)
		_chrome(_rounded_bar(valve, valve + Vector3(0, 0, 0.024), 0.007, 12), Vector3.ZERO, n)
		_chrome(_lobed([[0.012, 0.0], [0.0150, 0.002], [0.0150, 0.010], [0.0125, 0.012]], 5, 0.14, 20), valve + Vector3(0, 0, 0.022), n, Basis(Vector3.RIGHT, PI * 0.5))
		_chrome(Shapes.tube([valve + Vector3(0, 0.020, 0), valve + Vector3(0, 0.080, 0), valve + Vector3(-s * 0.012, 0.150, 0.004), valve + Vector3(-s * 0.040, 0.225, 0.014)], 0.005, 3, 8), Vector3.ZERO, n)


## A mixer with a handle each for hot and cold.
func _build_tap(n: Node3D) -> void:
	var at := Vector3(0, 0.8495, 0.066)
	var plinth: Array[PackedVector3Array] = []
	for s: Array in [[0.0, 0.0], [0.0, 0.008], [0.0015, 0.011], [0.005, 0.013], [0.012, 0.0138]]:
		plinth.append(_plan([0.158 - s[0] * 2.0, -0.025 + s[0], 0.025 - s[0], 0.0, 2.8, s[1], 2.8], 36))
	_chrome(_hull(plinth), at, n)
	_st._mesh(_hull([_plan([0.154, -0.023, 0.023, 0.0, 2.8, -0.002, 2.8], 40), _plan([0.154, -0.023, 0.023, 0.0, 2.8, 0.001, 2.8], 40)]), _st._mat(Color("23292a"), 0.4), at, n)
	# The spout swings on the post in the middle.
	_chrome(Shapes.turned([[0.021, 0.013], [0.0185, 0.018], [0.0175, 0.036], [0.0190, 0.038], [0.0190, 0.045], [0.0165, 0.0465], [0.0150, 0.056], [0.0120, 0.062], [0.011, 0.064]], 28), at, n)
	var spout := [Vector3(0, 0.056, 0), Vector3(0, 0.082, 0.004), Vector3(0, 0.102, 0.026), Vector3(0, 0.104, 0.058), Vector3(0, 0.090, 0.086), Vector3(0, 0.066, 0.099)]
	_chrome(Shapes.tube(spout, 0.0105, 4, 14), at, n)
	var down := Basis(Vector3.RIGHT, PI - 0.45)
	var tip: Vector3 = at + spout[-1]
	_chrome(Shapes.turned([[0.0105, -0.004], [0.0132, -0.003], [0.0132, 0.010], [0.0120, 0.0115], [0.0100, 0.0115], [0.0095, 0.009]], 24), tip, n, down)
	_st._mesh(Shapes.turned([[0.0098, 0.0095], [0.0, 0.0095]], 18), _st._mat(Color("4d5556"), 0.4), tip, n).basis = down
	for s in [-1.0, 1.0]:
		var stem := at + Vector3(s * 0.053, 0.0, 0)
		_chrome(Shapes.turned([[0.0195, 0.0125], [0.0190, 0.018], [0.0155, 0.026], [0.0115, 0.030], [0.0115, 0.034]], 18), stem, n)
		_chrome(_lobed([[0.0140, 0.032], [0.0200, 0.035], [0.0215, 0.040], [0.0205, 0.056], [0.0180, 0.0600], [0.0115, 0.0612]], 6, 0.09, 36), stem, n, Basis(Vector3.UP, s * 0.3))
		_st._mesh(Shapes.turned([[0.0098, 0.0600], [0.0094, 0.0622], [0.0, 0.0632]], 20), _st._mat(Color("a13a2e") if s < 0.0 else Color("35618c"), 0.3), stem, n)
	# The knob that works the plug.
	_chrome(_rounded_bar(at + Vector3(0, 0.010, -0.0205), at + Vector3(0, 0.072, -0.0205), 0.0024, 8), Vector3.ZERO, n)
	_chrome(Shapes.turned([[0.0024, 0.070], [0.0055, 0.074], [0.0065, 0.079], [0.0050, 0.084], [0.0, 0.0855]], 14), at + Vector3(0, 0, -0.0205), n)


## Clear glass with a ground edge, held off the wall by four clips. There is nothing to see in it but
## the light in the room, as in the mirror in the bedroom.
func _build_bevelled_mirror(dims: Vector2, at: Vector3, n: Node3D) -> void:
	const BEVEL := 0.018
	_st._mesh(Shapes.halo(dims - Vector2(0.01, 0.01), 0.022, 0.8), _st._blob, at + Vector3(0.0, -0.007, 0.0012), n)
	var white := _st._mat(Color.WHITE, 0.2)
	var tone := func(x: float, y: float) -> Color:
		var k := 0.5 + 0.5 * (x / dims.x + y / dims.y)
		var c := Color("596763").lerp(Color("a3b0aa"), k)
		# Two streaks across, a wide one and a narrow one.
		var d := x * 0.8 + y * 0.6
		var streak := (1.0 - smoothstep(0.045, 0.075, absf(d - 0.035))) + 0.7 * (1.0 - smoothstep(0.004, 0.030, absf(d + 0.095)))
		return c.lerp(Color("c3cec8"), 0.24 * streak)
	var inner := dims * 0.5 - Vector2(BEVEL, BEVEL)
	# The points stand in lines along the streaks, so that these have smooth edges.
	var slant := 0.75
	var reach := inner.x + inner.y * slant
	var st := Shapes._begin()
	for j in 6:
		for i in 34:
			var p := []
			for k: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1)]:
				var y := lerpf(inner.y, -inner.y, (j + k.y) / 6.0)
				p.append(Vector3(clampf(lerpf(-reach, reach, (i + k.x) / 34.0) - y * slant, -inner.x, inner.x), y, 0.0100))
			for k: int in [0, 1, 2, 0, 2, 3]:
				st.set_color(tone.call(p[k].x, p[k].y))
				st.set_normal(Vector3.BACK)
				st.add_vertex(p[k])
	# The bevel shows another part of the room on each side.
	for i in 4:
		var a: Vector2 = [Vector2(-1, 1), Vector2(1, 1), Vector2(1, -1), Vector2(-1, -1)][i]
		var b: Vector2 = [Vector2(1, 1), Vector2(1, -1), Vector2(-1, -1), Vector2(-1, 1)][i]
		var out := Vector3(a.x + b.x, a.y + b.y, 0) * 0.5
		var face := (Vector3.BACK * 3.0 + out).normalized()
		var p := [a * inner, b * inner, b * dims * 0.5, a * dims * 0.5]
		st.set_color([Color("c9d3cd"), Color("8d9b96"), Color("66746f"), Color("aab6b0")][i])
		var on := func(k: int, z: float) -> Vector3: return Vector3(p[k].x, p[k].y, z)
		Shapes._quad(st, on.call(0, 0.0100), on.call(1, 0.0100), on.call(2, 0.0075), on.call(3, 0.0075), face, face, face, face)
		st.set_color(Color("4c6a60"))
		Shapes._quad(st, on.call(3, 0.0075), on.call(2, 0.0075), on.call(2, 0.0035), on.call(3, 0.0035), out, out, out, out)
	_st._mesh(st.commit_to_arrays(), white, at, n)
	for x in [-1.0, 1.0]:
		for y in [-1.0, 1.0]:
			var clip := at + Vector3(x * 0.135, y * dims.y * 0.5, 0)
			_chrome(Shapes.box(Vector3(0.020, 0.005, 0.0145), 0.0015), clip + Vector3(0, y * 0.0030, 0.0074), n)
			_chrome(Shapes.loft([[0.016, 0.013, 0.004, 0.0142], [0.020, 0.017, 0.005, 0.0130], [0.020, 0.017, 0.005, 0.0110]]), clip + Vector3(0, -y * 0.0030, 0), n)


## White glass on two chromed brackets, with a rail so that nothing slides off.
func _build_shelf(n: Node3D, prints: Material) -> void:
	const TOP := 1.186
	const HALF := 0.24
	_st._mesh(Shapes.loft([[HALF * 2.0, 0.112, 0.014, 0.0080], [HALF * 2.0, 0.112, 0.014, 0.0070], [HALF * 2.0 - 0.003, 0.109, 0.013, 0.0]]),
		_st._mat(Color("d3d8d0"), 0.2), Vector3(0, TOP - 0.008, 0.064), n).rotation.x = -PI * 0.5
	for x in [-0.165, 0.165]:
		_chrome(Shapes.turned([[0.017, 0.0], [0.0165, 0.004], [0.011, 0.007], [0.0075, 0.009], [0.0070, 0.016]], 22), Vector3(x, TOP - 0.020, 0.001), n, Basis(Vector3.RIGHT, PI * 0.5))
		_chrome(Shapes.loft([[0.012, 0.007, 0.003, 0.108], [0.014, 0.010, 0.004, 0.104], [0.014, 0.013, 0.005, 0.010]]), Vector3(x, TOP - 0.0155, 0), n)
	for x in [-0.222, 0.0, 0.222]:
		_chrome(Shapes.turned([[0.0065, 0.0], [0.0060, 0.003], [0.0036, 0.004], [0.0036, 0.018]], 12), Vector3(x, TOP, 0.111), n)
	_chrome(_rounded_bar(Vector3(-0.230, TOP + 0.020, 0.111), Vector3(0.230, TOP + 0.020, 0.111), 0.0040, 10), Vector3.ZERO, n)

	# A tumbler with two toothbrushes.
	var cup := Vector3(-0.170, TOP, 0.058)
	_st._mesh(Shapes.turned([[0.0, 0.002], [0.026, 0.002], [0.0275, 0.0], [0.0290, 0.002], [0.0297, 0.014], [0.0288, 0.0155], [0.0289, 0.0175], [0.0300, 0.019], [0.0334, 0.086], [0.0345, 0.0880], [0.0346, 0.0905], [0.0335, 0.0920], [0.0322, 0.0905], [0.0285, 0.010], [0.0, 0.009]], 24),
		_st._mat(Color("4f7a74"), 0.3), cup, n)
	_toothbrush(cup + Vector3(0.012, 0.011, 0.006), cup + Vector3(-0.041, 0.186, -0.010), 0.5, Color("a8463a"), n)
	_toothbrush(cup + Vector3(-0.014, 0.011, 0.004), cup + Vector3(0.040, 0.183, 0.002), -0.6, Color("3c6592"), n)

	# Toothpaste, rolled up from the end.
	var tube := Node3D.new()
	n.add_child(tube)
	tube.position = Vector3(-0.034, TOP, 0.066)
	tube.rotation.y = -0.09
	var skin := func(u: float, a: float, more: float) -> Vector3:
		var flat := smoothstep(0.0, 1.0, u)
		var tall := lerpf(0.0165, 0.0032, flat) - 0.0022 * sin(u * PI) * sin(u * 7.0)
		var wide := lerpf(0.0165, 0.0245, flat)
		return Vector3(0.044 - u * 0.104, tall + sin(a) * (tall + more), cos(a) * (wide + more))
	var rings: Array[PackedVector3Array] = []
	for k in 11:
		var ring := PackedVector3Array()
		for i in 22:
			ring.append(skin.call(1.0 - k / 10.0, i * TAU / 22, 0.0))
		rings.append(ring)
	var cream := _st._mat(Color("d9d8cc"), 0.4)
	_st._mesh(_hull(rings), cream, Vector3.ZERO, tube)
	_st._mesh(Shapes.printed(func(p: Vector2) -> Vector3: return skin.call(0.94 - p.x * 0.92, PI * (0.90 - 0.80 * p.y), 0.0006), Vector2i(10, 9), _st._portion(PASTE, BASIN_SHEET)), prints, Vector3.ZERO, tube)
	_st._mesh(_rounded_bar(Vector3(-0.064, 0.0052, -0.0245), Vector3(-0.064, 0.0052, 0.0245), 0.0052, 12), cream, Vector3.ZERO, tube)
	var out := Basis(Vector3.BACK, -PI * 0.5)
	_st._mesh(Shapes.turned([[0.0165, 0.0], [0.0160, 0.002], [0.0070, 0.008], [0.0070, 0.010]], 24), cream, Vector3(0.044, 0.0165, 0), tube).basis = out
	_st._mesh(_lobed([[0.0110, 0.009], [0.0112, 0.010], [0.0095, 0.024], [0.0080, 0.0255]], 14, 0.05, 42), _st._mat(Color("3f7a6a"), 0.4), Vector3(0.044, 0.0165, 0), tube).basis = out

	# Shaving foam.
	var can := Vector3(0.090, TOP, 0.055)
	_st._mesh(Shapes.turned([[0.0, 0.002], [0.0215, 0.002], [0.0235, 0.0], [0.0252, 0.002], [0.0245, 0.004], [0.0245, 0.112], [0.0252, 0.114], [0.0240, 0.117], [0.0200, 0.120]], 26), _st._mat(Color("b4b8ba"), 0.3), can, n)
	_st._mesh(Shapes.printed(func(p: Vector2) -> Vector3:
		var a := (0.5 - p.x) * TAU * 0.96
		return Vector3(-sin(a) * 0.0250, 0.110 - p.y * 0.104, cos(a) * 0.0250), Vector2i(26, 1), _st._portion(FOAM, BASIN_SHEET)), prints, can, n).rotation.y = -0.10
	_st._mesh(Shapes.turned([[0.0225, 0.1165], [0.0225, 0.139], [0.0215, 0.1425], [0.0185, 0.1445], [0.0, 0.145]], 26), _st._mat(Color("a33b30"), 0.3), can, n)

	# Hair tonic in a flat bottle.
	var bottle := Node3D.new()
	n.add_child(bottle)
	bottle.position = Vector3(0.166, TOP, 0.052)
	bottle.rotation.y = -0.22
	var glass := _st._mat(Color("3e5f46"), 0.3)
	# Lofted lying down, from the top to the bottom.
	_st._mesh(Shapes.loft([[0.019, 0.019, 0.0095, 0.112], [0.024, 0.021, 0.0104, 0.107], [0.042, 0.027, 0.012, 0.099], [0.052, 0.031, 0.013, 0.088], [0.054, 0.032, 0.013, 0.078], [0.054, 0.032, 0.013, 0.006], [0.051, 0.029, 0.012, 0.001], [0.048, 0.026, 0.010, 0.0]], true, true, true),
		glass, Vector3.ZERO, bottle).rotation.x = -PI * 0.5
	_st._mesh(Shapes.sheet(Vector2(0.026, 0.056), _st._portion(TONIC, BASIN_SHEET), _st._level, 1), prints, Vector3(0, 0.045, 0.0168), bottle)
	_st._mesh(_lobed([[0.0115, 0.111], [0.0118, 0.112], [0.0112, 0.128], [0.0100, 0.1295]], 14, 0.04, 42), _st._mat(Color("d5d3c6"), 0.4), Vector3.ZERO, bottle)


## A toothbrush that stands on `foot` with its head at `tip`, turned by `spin` around itself.
func _toothbrush(foot: Vector3, tip: Vector3, spin: float, c: Color, n: Node3D) -> void:
	var brush := Node3D.new()
	n.add_child(brush)
	brush.position = foot
	brush.quaternion = Quaternion(Vector3.UP, (tip - foot).normalized()) * Quaternion(Vector3.UP, spin)
	var plastic := _st._mat(c, 0.3)
	var rings: Array[PackedVector3Array] = []
	# Width, thickness and height.
	for s: Array in [[0.007, 0.004, 0.0], [0.011, 0.0055, 0.004], [0.012, 0.006, 0.050], [0.0125, 0.007, 0.090], [0.0085, 0.006, 0.112], [0.0055, 0.0048, 0.130], [0.0055, 0.0046, 0.146], [0.0105, 0.0050, 0.153], [0.0115, 0.0050, 0.160], [0.0110, 0.0050, 0.178], [0.0060, 0.0040, 0.183]]:
		rings.append(_plan([s[0], -s[1] * 0.5, s[1] * 0.5, 0.0, 2.6, s[2], 2.6], 12))
	_st._mesh(_hull(rings), plastic, Vector3.ZERO, brush)
	for i in 5:
		for side in [-1.0, 1.0]:
			_st._box(Vector3(0.0042, 0.0042, 0.0095), Vector3(side * 0.0027, 0.1555 + i * 0.0053, 0.0070), _st._mat(Color("dcdacd") if i != 2 else c.lerp(Color("dcdacd"), 0.45), 0.4), brush, 0.0)


## A towel, folded double and hung over a rail, a little unevenly.
func _build_towel(rail: Node3D) -> void:
	const RAIL := Vector3(0, 1.20, 0.066)
	_chrome(_rounded_bar(RAIL + Vector3(-0.236, 0, 0), RAIL + Vector3(0.236, 0, 0), 0.0085, 16), Vector3.ZERO, rail)
	for s in [-1.0, 1.0]:
		_chrome(Shapes.turned([[0.024, 0.0], [0.0235, 0.005], [0.019, 0.008], [0.011, 0.011], [0.0095, 0.016], [0.0095, 0.052], [0.0135, 0.056]], 18), Vector3(s * 0.236, RAIL.y, 0.001), rail, Basis(Vector3.RIGHT, PI * 0.5))
		_chrome(Shapes.turned([[0.0, -0.0155], [0.010, -0.0150], [0.0140, -0.011], [0.0150, -0.006], [0.0150, 0.006], [0.0140, 0.011], [0.010, 0.0150], [0.0, 0.0155]], 18), RAIL + Vector3(s * 0.236, 0, 0), rail, Basis(Vector3.BACK, PI * 0.5))
	_st._mesh(Shapes.halo(Vector2(0.29, 0.46), 0.05, 0.5), _st._blob, Vector3(-0.005, 0.95, 0.0012), rail)

	var plain := Color("b7764f")
	var pale := Color("d8c39a")
	var deep := Color("7c4632")
	# From the hem in front, over the rail, to the hem behind: how far down as a part of the
	# length, the thickness, and the colour from there on. The woven bands are thinner than the pile.
	var rows := [[1.0, 0.55, plain], [0.996, 0.95, plain], [0.985, 1.05, plain], [0.966, 1.0, plain], [0.962, 0.90, plain], [0.956, 1.0, plain], [0.93, 1.0, plain], [0.895, 1.0, plain],
		[0.892, 0.88, deep], [0.876, 0.88, plain], [0.873, 1.0, plain], [0.857, 1.0, plain], [0.854, 0.88, pale], [0.820, 0.88, pale], [0.786, 0.88, plain], [0.783, 1.0, plain], [0.767, 1.0, plain], [0.764, 0.88, deep], [0.748, 0.88, plain], [0.745, 1.0, plain]]
	for f in [0.66, 0.55, 0.44, 0.33, 0.22, 0.11, 0.03]:
		rows.append([f, 1.0, plain])
	var over := rows.size()  # the bend over the rail
	for i in 7:
		rows.append([i / 6.0, 1.0, plain])
	for f in [0.05, 0.25, 0.50, 0.75, 0.95, 0.995]:
		rows.append([f, 1.0, plain])
	rows.append([1.0, 0.55, plain])

	const THICK := 0.0060  # half of it
	const BEND := 0.0190  # from the middle of the rail to the middle of the cloth
	const ACROSS := 24
	var rings: Array[PackedVector3Array] = []
	var tints: Array[Color] = []
	for k in rows.size():
		var f: float = rows[k][0]
		var thick: float = THICK * rows[k][1]
		var front := k < over
		var back := k > over + 6
		var ring := PackedVector3Array()
		# Along the front, round the fold at one side, back along the inside, and past the two
		# loose edges at the other.
		var way := []
		for i in ACROSS + 1:
			way.append(Vector2(1.0 - i * 2.0 / ACROSS, 1.0))
		way.append_array([Vector2(-1.012, 0.75), Vector2(-1.008, 0.35), Vector2(-0.985, 0.0), Vector2(-1.008, -0.35), Vector2(-1.012, -0.75)])
		for i in ACROSS + 1:
			way.append(Vector2(-1.0 + i * 2.0 / ACROSS, -1.0))
		way.append_array([Vector2(1.018, -0.8), Vector2(1.030, -0.3), Vector2(1.030, 0.3), Vector2(1.018, 0.8)])
		way.reverse()
		for q: Vector2 in way:
			var down := f if front or back else 0.0
			# Gathered a little on the rail, and a little askew below it.
			var x := q.x * 0.168 * (1.0 - 0.035 * down) - 0.006 * down * (1.0 if front else -1.0)
			var fold := (sin(q.x * 7.4 + 0.9 + down * 0.4) + 0.35 * sin(q.x * 12.5 + 0.4 - down * 0.7)) * 0.0105 * smoothstep(0.0, 0.85, down)
			fold += 0.0012 * sin(q.x * 15.0) * (1.0 - down)
			var off := q.y * thick + fold
			if front:
				var drop := f * (0.555 + 0.014 * q.x + 0.004 * sin(q.x * 5.0))
				ring.append(RAIL + Vector3(x, -drop, BEND + off + 0.004 * down))
			elif back:
				ring.append(RAIL + Vector3(x, -f * (0.44 - 0.010 * q.x), -BEND - q.y * thick - fold * 0.7))
			else:
				ring.append(RAIL + Vector3(x, 0, 0) + Vector3(0, sin(f * PI), cos(f * PI)) * (BEND + off))
		rings.append(ring)
		tints.append(rows[k][2])
	var cloth := _st._grained(Color.WHITE, "carpet", 5.0)
	cloth.vertex_color_use_as_albedo = true
	cloth.vertex_color_is_srgb = true
	_st._mesh(_hull(rings, [], tints), cloth, Vector3.ZERO, rail)


const WASTE := Vector3(0, 0.7215, 0.245)

const BASIN_SHEET := Vector2i(1060, 440)
const PASTE := Rect2(0, 0, 420, 210)
const FOAM := Rect2(430, 0, 620, 430)
const TONIC := Rect2(0, 220, 104, 218)


## The print on the things on the shelf. It is static, since this object is gone by the time it is drawn.
static func _draw_basin_sheet(c: Control, st: Station) -> void:
	var paper := Color("d9d8cc")
	var ink := Color("2d3a44")
	var green := Color("3f7a6a")
	c.draw_rect(PASTE, paper)
	c.draw_rect(Rect2(0, 62, 420, 86), green)
	c.draw_rect(Rect2(0, 154, 420, 7), Color("a33b30"))
	st._centred(c, "MINTA", 126, 270, 62, paper, 90)
	st._centred(c, "TOOTHPASTE WITH FLUORIDE", 184, 330, 20, ink, 60)
	# All around the can, with its front in the middle.
	var o := FOAM.position
	c.draw_rect(FOAM, Color("2f4a63"))
	c.draw_rect(Rect2(o + Vector2(0, 26), Vector2(620, 12)), paper)
	c.draw_rect(Rect2(o + Vector2(0, 330), Vector2(620, 62)), Color("a33b30"))
	c.draw_rect(Rect2(o + Vector2(0, 398), Vector2(620, 8)), paper)
	st._centred(c, "BARTO", o.y + 140, 200, 60, paper, o.x + 210)
	st._centred(c, "SHAVING FOAM", o.y + 186, 200, 23, paper, o.x + 210)
	c.draw_line(o + Vector2(250, 206), o + Vector2(370, 206), paper, 4.0)
	st._centred(c, "MENTHOL", o.y + 240, 200, 20, Color("9fb8b0"), o.x + 210)
	st._centred(c, "200 ml", o.y + 372, 200, 28, paper, o.x + 210)
	for i in 9:  # the small print on the back
		c.draw_rect(Rect2(o + Vector2(20, 90 + i * 20), Vector2([120, 104, 114, 90, 118, 110, 60, 112, 80][i], 6)), Color("9aa8ac"))
	o = TONIC.position
	c.draw_rect(TONIC, paper)
	c.draw_rect(Rect2(o + Vector2(7, 7), TONIC.size - Vector2(14, 14)), Color("3e5f46"), false, 3.0)
	for i in 3:  # a spruce
		var y := o.y + 26 + i * 18
		var w := 15.0 + i * 8.0
		c.draw_colored_polygon(PackedVector2Array([Vector2(o.x + 52, y), Vector2(o.x + 52 + w, y + 30), Vector2(o.x + 52 - w, y + 30)]), Color("3e5f46"))
	c.draw_rect(Rect2(o + Vector2(48, 92), Vector2(8, 12)), Color("6b4a33"))
	st._centred(c, "GRANA", o.y + 138, 104, 25, Color("3e5f46"), o.x)
	st._centred(c, "HAIR TONIC", o.y + 162, 104, 16, ink, o.x)
	st._centred(c, "250 ml", o.y + 198, 104, 15, ink, o.x)


## The outline of a basin, seen from above: rounded in front and squarer behind. `s` is its width,
## where its back and its front are, where it is widest, how square the back is (2 is an ellipse),
## its height, and how square the front is if it isn't nearly an ellipse. The points are evenly spaced.
static func _plan(s: Array, count: int) -> PackedVector3Array:
	const FINE := 720
	var fine := PackedVector2Array()
	var length := PackedFloat32Array([0.0])
	for i in FINE + 1:
		var a := Vector2.from_angle((0.25 + float(i) / FINE) * TAU)
		var e: float = 2.0 / (s[4] if a.y < 0.0 else (s[6] if s.size() > 6 else 2.2))
		var deep: float = s[3] - s[1] if a.y < 0.0 else s[2] - s[3]
		fine.append(Vector2(signf(a.x) * pow(absf(a.x), e) * s[0] * 0.5, s[3] + signf(a.y) * pow(absf(a.y), e) * deep))
		if i > 0:
			length.append(length[-1] + fine[i].distance_to(fine[i - 1]))
	var ring := PackedVector3Array()
	var k := 0
	for i in count:
		var want := length[-1] * i / count
		while length[k + 1] < want:
			k += 1
		var p := fine[k].lerp(fine[k + 1], inverse_lerp(length[k], length[k + 1], want))
		ring.append(Vector3(p.x, s[5], p.y))
	return ring


## A closed surface through rings with the same number of points, which run from X to Z as seen
## from the first to the last going up. It is shaded as one curved surface, but for an edge at
## the rings in `crisp`. `tints` colours each stretch, from its ring to the next.
static func _hull(rings: Array[PackedVector3Array], crisp: Array[int] = [], tints: Array[Color] = []) -> Array:
	var st := Shapes._begin()
	var group := 0
	st.set_smooth_group(group)
	for k in rings.size() - 1:
		if k in crisp:
			group += 1
			st.set_smooth_group(group)
		if tints:
			st.set_color(tints[k])
		var count := rings[k].size()
		for i in count:
			var j := (i + 1) % count
			for v: Vector3 in [rings[k][i], rings[k][j], rings[k + 1][i], rings[k][j], rings[k + 1][j], rings[k + 1][i]]:
				st.add_vertex(v)
	for end in [0, rings.size() - 1]:
		if tints:
			st.set_color(tints[end])
		st.set_smooth_group(100 + end)
		var ring := rings[end]
		# In strips across, since the end of a cloth is long and bent.
		var count := ring.size()
		for i in count / 2 - 1:
			var a := ring[i]
			var b := ring[i + 1]
			var c := ring[count - 1 - i]
			var d := ring[count - 2 - i]
			for v: Vector3 in ([a, c, b, b, c, d] if end == 0 else [a, b, c, b, d, c]):
				st.add_vertex(v)
	st.generate_normals()
	return st.commit_to_arrays()


## A knob with `lobes` to grip it by, from a list of [radius, y] going up.
static func _lobed(profile: Array, lobes: int, depth: float, count: int) -> Array:
	var rings: Array[PackedVector3Array] = []
	for s: Array in profile:
		var ring := PackedVector3Array()
		for i in count:
			var a := i * TAU / count
			var r: float = s[0] * (1.0 - depth * (0.5 - 0.5 * cos(a * lobes)))
			ring.append(Vector3(cos(a) * r, s[1], sin(a) * r))
		rings.append(ring)
	return _hull(rings)


## A round bar from a to b, with flat ends.
static func _rounded_bar(a: Vector3, b: Vector3, r: float, sides: int) -> Array:
	var h := a.distance_to(b)
	var bar := Shapes.turned([[0.0, 0.0], [r * 0.85, 0.0], [r, r * 0.15], [r, h - r * 0.15], [r * 0.85, h], [0.0, h]], sides)
	var turn := Transform3D(Basis(Quaternion(Vector3.UP, (b - a).normalized())), a)
	bar[Mesh.ARRAY_VERTEX] = turn * (bar[Mesh.ARRAY_VERTEX] as PackedVector3Array)
	bar[Mesh.ARRAY_NORMAL] = Transform3D(turn.basis, Vector3.ZERO) * (bar[Mesh.ARRAY_NORMAL] as PackedVector3Array)
	return bar


## Something chromed on the wall of `n`. Nothing in the station reflects, so each point gets the
## brightness of what it would show to someone standing in front: the lamp, the tiles or the floor.
func _chrome(arrays: Array, at: Vector3, n: Node3D, turn := Basis.IDENTITY) -> Station.Part:
	var eye := Vector3(0.0, 0.5, 1.0).normalized()
	var shine := PackedColorArray()
	for v: Vector3 in arrays[Mesh.ARRAY_NORMAL]:
		var up := (turn * v).normalized()
		var to := up * up.dot(eye) * 2.0 - eye
		var k := to.y + 0.25 * to.x
		var c := Color("4b5655").lerp(Color("8f9897"), smoothstep(-0.55, -0.05, k))
		shine.append(c.lerp(Color("cdd2cf"), smoothstep(0.25, 0.75, k)))
	arrays[Mesh.ARRAY_COLOR] = shine
	var part := _st._mesh(arrays, _st._mat(Color.WHITE, 0.2), at, n)
	part.basis = turn
	return part


## The shower, in the corner behind a curtain that is pulled half aside, and the mat in front of it.
func _build_shower() -> void:
	var r: Rect2 = FloorPlan.ROOMS.bathroom
	var chrome := _st._mat(Color("a4a6a6"), 0.2)
	_build_tray(Vector3(1.675, 0, 10.425))
	# The rail, bent round the corner in one piece. It runs just inside the rim of the tray.
	var corner := Vector3(1.285, RAIL, 10.035)
	const BEND := 0.07
	var path := [Vector3(corner.x, RAIL, r.end.y), Vector3(corner.x, RAIL, corner.z + BEND + 0.001)]
	for i in 9:
		var a := i / 8.0 * PI * 0.5
		path.append(corner + Vector3(BEND * (1.0 - cos(a)), 0, BEND * (1.0 - sin(a))))
	path.append_array([corner + Vector3(BEND + 0.001, 0, 0), Vector3(r.end.x, RAIL, corner.z)])
	_st._mesh(Shapes.tube(path, 0.0125, 1, 12), chrome)
	_flange(_st._on_wall(Vector3(corner.x, RAIL, r.end.y), PI), chrome)
	_flange(_st._on_wall(Vector3(r.end.x, RAIL, corner.z), -PI * 0.5), chrome)
	# A stay from the bend to the ceiling carries the weight.
	var stay := corner + Vector3(1, 0, 1) * BEND * (1.0 - sqrt(0.5))
	_st._cylinder(0.0065, Quarters.HEIGHT - RAIL, Vector3(stay.x, (RAIL + Quarters.HEIGHT) * 0.5, stay.z), chrome, null, -1.0, 10)
	_st._mesh(Shapes.turned([[0.012, 0.0], [0.0165, 0.004], [0.0165, 0.026], [0.010, 0.034], [0.0, 0.034]], 16), chrome, stay - Vector3(0, 0.014, 0))
	var up := Node3D.new()
	_st._here.add_child(up)
	up.position = Vector3(stay.x, Quarters.HEIGHT, stay.z)
	up.rotation = Vector3(PI * 0.5, PI * 0.25, 0)
	_flange(up, chrome)

	# One curtain is pushed back against the wall, and the other hangs between you and the toilet.
	var front := _st._on_wall(Vector3(r.end.x - 0.015, RAIL, corner.z), PI)
	_hang_curtain(front, 0.375, Vector2(0.0, 0.455), 8, 1.0)
	var side := _st._on_wall(Vector3(corner.x, RAIL, corner.z + BEND + 0.012), -PI * 0.5)
	_hang_curtain(side, 0.695, Vector2(-0.035, 0.715), 9, 4.0)

	var prints := _st._drawn(SHOWER_SHEET, _draw_shower_sheet.bind(_st))
	_build_mixer(_st._on_wall(Vector3(1.60, 0, r.end.y), PI), prints)
	_build_basket(_st._on_wall(Vector3(r.end.x, 1.12, r.end.y), PI), prints)
	_build_mat(Vector3(1.36, 0, 9.715))


const RAIL := 2.02  ## Height of the curtain rail.
const SHOWER_SHEET := Vector2i(688, 256)
const SHAMPOO := Rect2(0, 0, 176, 256)
const HEAT_SCALE := Rect2(184, 0, 320, 124)
const FLOW_SCALE := Rect2(184, 130, 320, 124)
const MIXER_NAME := Rect2(520, 0, 160, 40)


## What is printed on the shampoo and the mixer. It is static, as this object is gone by the time it is drawn.
static func _draw_shower_sheet(c: Control, st: Station) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color("a4a6a6"))
	var ink := Color("2b3a34")
	c.draw_rect(SHAMPOO, Color("d9d4bd"))
	c.draw_rect(Rect2(0, 26, 176, 74), Color("4c6b45"))
	st._centred(c, "BJERKA", 78, 176, 40, Color("e6e1cc"))
	st._centred(c, "SHAMPOO", 134, 176, 27, ink)
	st._centred(c, "with birch leaf", 158, 176, 17, ink)
	# A sprig of birch.
	for i in 5:
		var side := -1.0 if i % 2 else 1.0
		c.draw_set_transform(Vector2(88 + side * 11, 214 - i * 9), side * 0.7, Vector2(1.0, 0.55))
		c.draw_circle(Vector2.ZERO, 10, Color("4c6b45"))
	c.draw_set_transform(Vector2.ZERO)
	c.draw_line(Vector2(88, 226), Vector2(88, 170), Color("4c6b45"), 2.5)
	c.draw_rect(Rect2(0, 232, 176, 10), Color("4c6b45"))
	# The scales go round the ends of the mixer, so they lie on their side here: up is to the right.
	var font := c.get_theme_default_font()
	for i in 6:
		var x := HEAT_SCALE.position.x + 30 + i * 52
		var col := Color("2f5d8a") if i < 2 else Color("9a2c22") if i > 3 else ink
		c.draw_rect(Rect2(x - 3, 92, 6, 30), col)
		c.draw_set_transform(Vector2(x - 12, 20), PI * 0.5)
		c.draw_string(font, Vector2.ZERO, ["20", "30", "35", "38", "42", "50"][i], HORIZONTAL_ALIGNMENT_CENTER, 64, 34, col)
		c.draw_set_transform(Vector2.ZERO)
	var o := FLOW_SCALE.position
	c.draw_colored_polygon(PackedVector2Array([o + Vector2(120, 96), o + Vector2(300, 24), o + Vector2(300, 96)]), Color("2f5d8a"))
	c.draw_circle(o + Vector2(64, 72), 22, ink)
	c.draw_circle(o + Vector2(64, 72), 14, Color("a4a6a6"))
	c.draw_string(font, MIXER_NAME.position + Vector2(0, 31), "NORDVA", HORIZONTAL_ALIGNMENT_CENTER, MIXER_NAME.size.x, 32, ink)


## The same piece in many places, as one mesh.
static func _repeat(piece: Array, places: Array[Transform3D]) -> Array:
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var from: PackedVector3Array = piece[Mesh.ARRAY_VERTEX]
	var ways: PackedVector3Array = piece[Mesh.ARRAY_NORMAL]
	if piece[Mesh.ARRAY_INDEX] != null:
		var v := PackedVector3Array()
		var n := PackedVector3Array()
		for i: int in piece[Mesh.ARRAY_INDEX]:
			v.append(from[i])
			n.append(ways[i])
		from = v
		ways = n
	for p in places:
		verts.append_array(p * from)
		normals.append_array(Transform3D(p.basis, Vector3.ZERO) * ways)
	var out := []
	out.resize(Mesh.ARRAY_MAX)
	out[Mesh.ARRAY_VERTEX] = verts
	out[Mesh.ARRAY_NORMAL] = normals
	return out


## The plate that holds a rail to the wall, facing +Z, with a screw on each side.
func _flange(n: Node3D, m: Material) -> void:
	_st._mesh(Shapes.turned([[0.031, 0.0], [0.031, 0.003], [0.029, 0.005], [0.019, 0.007], [0.017, 0.010], [0.017, 0.024], [0.0155, 0.026], [0.012, 0.026]], 24), m, Vector3.ZERO, n).rotation.x = PI * 0.5
	for s in [-1.0, 1.0]:
		_st._mesh(Shapes.turned([[0.0042, 0.0], [0.0035, 0.0018], [0.0, 0.0024]], 8), m, Vector3(s * 0.0235, 0, 0.0055), n).rotation.x = PI * 0.5


## The tray: a rounded rim, and a floor that falls towards the drain, with studs to stand on.
func _build_tray(at: Vector3) -> void:
	var china := _st._mat(Color("dfe0d8"), 0.2)
	var chrome := _st._mat(Color("a4a6a6"), 0.2)
	var dark := _st._mat(Color("26282b"), 0.4)
	const LOW := 0.052   # the floor by the drain
	const HIGH := 0.063  # and along the edges
	# From the middle, up over the rim, and down to a plinth that is set back a little.
	var profile := [[0.365, LOW], [0.080, HIGH], [0.066, HIGH + 0.0015], [0.055, 0.070], [0.050, 0.080], [0.047, 0.091], [0.043, 0.0975], [0.036, 0.100],
		[0.012, 0.100], [0.005, 0.0985], [0.001, 0.094], [0.0, 0.088], [0.0, 0.082], [0.0, 0.026], [0.001, 0.022], [0.004, 0.020], [0.008, 0.020], [0.008, 0.017], [0.008, 0.0]]
	_st._mesh(Shapes.cushion(Vector2(0.85, 0.85), 0.035, profile, func(v: Vector3) -> Vector3: return v), china, at).rotation.x = -PI * 0.5
	_st._shadow(Vector2(1.0, 1.0), Vector3(at.x - 0.02, 0.003 - Station.TOP, at.z - 0.02))
	var studs: Array[Transform3D] = []
	for i in 11:
		for j in 11:
			var p := Vector2(i - 5, j - 5) * 0.060
			# None by the drain, nor in the corners.
			if p.length() > 0.08 and absf(p.x) + absf(p.y) < 0.56:
				studs.append(Transform3D(Basis.IDENTITY, Vector3(p.x, lerpf(LOW, HIGH, (maxf(absf(p.x), absf(p.y)) - 0.06) / 0.285) - 0.0002, p.y)))
	_st._mesh(_repeat(Shapes.turned([[0.0125, 0.0], [0.0095, 0.0017], [0.0, 0.0020]], 6), studs), _st._mat(Color("c6c8bf"), 0.2), at)
	# The drain, with a grate over the hole.
	var drain := at + Vector3(0, LOW, 0)
	_st._mesh(Shapes.turned([[0.049, 0.0], [0.048, 0.0025], [0.045, 0.0035], [0.039, 0.0030], [0.037, 0.0008]], 28), chrome, drain)
	_st._cylinder(0.038, 0.001, drain + Vector3(0, 0.0006, 0), dark, null, -1.0, 24)
	var bars: Array[Transform3D] = []
	for i in 5:
		var x := (i - 2) * 0.0145
		bars.append(Transform3D(Basis.from_scale(Vector3(1, 1, sqrt(0.038 * 0.038 - x * x) * 2.0)), Vector3(x, 0.0022, 0)))
	bars.append(Transform3D(Basis(Vector3.UP, PI * 0.5).scaled_local(Vector3(1, 1, 0.076)), Vector3(0, 0.0022, 0)))
	_st._mesh(_repeat(Shapes.box(Vector3(0.0048, 0.0016, 1.0), 0.0), bars), chrome, drain)
	_st._mesh(Shapes.turned([[0.0085, 0.0], [0.0075, 0.0018], [0.0, 0.0022]], 12), chrome, drain + Vector3(0, 0.0026, 0))


## A curtain of coated cloth on rings, in the plane of `n`, whose middle is the rail. It starts at
## x = 0 and is `wide` at the top. `foot` says from where to where it reaches at the bottom.
## Up by the rings there are `folds` tight ones, and further down they run together two by two.
func _hang_curtain(n: Node3D, wide: float, foot: Vector2, folds: int, dice: float) -> void:
	const DEEP := 0.020   # how far the folds reach out at the rings
	const EYE := 0.027    # how far down the eyelets are
	const LONG := 1.875
	var place := func(u: float, v: float) -> Vector3:
		var a := u * folds * TAU
		# No two of the folds below are the same.
		var b := a * 0.5 + 0.55 * sin(u * 8.3 + dice) + 0.35 * sin(u * 17.0 + dice * 2.3)
		var open := smoothstep(0.02, 0.85, v)
		var spread := lerpf(wide, foot.y - foot.x, open)
		var x := foot.x * open + u * spread
		# The cloth bulges a little at the peaks, and is steep between them.
		x += (sin(a * 2.0) * (1.0 - open) + sin(b * 2.0) * 1.5 * open * sin(u * PI)) * 0.40 * spread / (folds * TAU)
		var big := 0.033 * (0.82 + 0.30 * sin(u * 11.0 + dice * 1.7))
		var z := DEEP * cos(a) * (1.0 - 0.72 * open) + big * cos(b) * open
		z += 0.010 * sin(v * 5.0 + u * 4.0 + dice) * open - 0.013 * open
		# It sags between the rings, and the hem isn't straight.
		var y := EYE - 0.012 + 0.0045 * (1.0 - cos(a)) * (1.0 - v) + v * LONG + 0.009 * v * sin(u * 5.0 + dice)
		return Vector3(x, z, y)
	# A hem at the top and the bottom, and two woven stripes. The colours are of the row that starts there: seams and stripes.
	var rows := [0.0, 0.020, 0.0215, 0.07, 0.19, 0.32, 0.46, 0.60, 0.73, 0.80, 0.826, 0.838, 0.847, 0.90, 0.970, 0.9715, 1.0]
	var plain := Color("a9bdb4")
	var stripes := {1: Color("87a096"), 9: Color("5f857d"), 11: Color("5f857d"), 14: Color("87a096")}
	var across := folds * 8
	var faces: Array[Array] = [[], []]
	for v: float in rows:
		var thick := 0.0030 if v < 0.021 or v > 0.971 else 0.0010
		var pair := [PackedVector3Array(), PackedVector3Array()]
		for i in across + 1:
			var u := float(i) / across
			var p: Vector3 = place.call(u, v)
			var along: Vector3 = place.call(u + 0.002, v) - place.call(u - 0.002, v)
			var down: Vector3 = place.call(u, v + 0.002) - place.call(u, v - 0.002)
			var out := down.cross(along).normalized() * thick
			# The near side goes round the edges, to close them.
			if i == 0:
				pair[0].append(p - out)
			pair[0].append(p + out)
			pair[1].append(p - out)
			if i == across:
				pair[0].append(p - out)
		faces[0].append(pair[0])
		faces[1].append(pair[1])
	faces[0].append((faces[1][-1] as PackedVector3Array).duplicate())
	faces[0][-1].insert(0, faces[0][-1][0])
	faces[0][-1].append(faces[0][-1][-1])
	for side in 2:
		var grid: Array[PackedVector3Array] = []
		grid.assign(faces[side])
		var cloth := Shapes.grid(grid, 0.1)
		var verts: PackedVector3Array = cloth[Mesh.ARRAY_VERTEX]
		var normals: PackedVector3Array = cloth[Mesh.ARRAY_NORMAL]
		if side == 1:
			# The far side faces the other way.
			for i in range(0, verts.size(), 3):
				var swap := verts[i]
				verts[i] = verts[i + 1]
				verts[i + 1] = swap
				var turn := normals[i]
				normals[i] = -normals[i + 1]
				normals[i + 1] = -turn
				normals[i + 2] = -normals[i + 2]
			cloth[Mesh.ARRAY_VERTEX] = verts
			cloth[Mesh.ARRAY_NORMAL] = normals
		var colors := PackedColorArray()
		var step := (grid[0].size() - 1) * 6
		for i in verts.size():
			colors.append(stripes.get(i / step, plain))
		cloth[Mesh.ARRAY_COLOR] = colors
		# White, so that it joins what else has this gloss.
		_st._mesh(cloth, _st._mat(Color.WHITE, 0.4), Vector3.ZERO, n).rotation.x = PI * 0.5
	# The rings, through brass eyelets in the peaks of the folds.
	var loop := []
	for i in 11:
		var a := i * TAU / 10.0
		loop.append(Vector3(0, sin(a) * 0.030, cos(a) * 0.022))
	var rings: Array[Transform3D] = []
	var eyes: Array[Transform3D] = []
	for k in folds + 1:
		var x := clampf(k * wide / folds, 0.008, wide - 0.008)
		rings.append(Transform3D(Basis(Vector3.UP, 0.22 * sin(k * 2.7 + dice)), Vector3(x, -0.0145, 0)))
		eyes.append(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(x, -EYE, DEEP + 0.0022)))
	_st._mesh(_repeat(Shapes.tube(loop, 0.0021, 1, 5), rings), _st._mat(Color("d5d3c6"), 0.4), Vector3.ZERO, n)
	_st._mesh(_repeat(Shapes.turned([[0.0078, 0.0], [0.0070, 0.0014], [0.0040, 0.0010]], 10), eyes), _st._mat(Color("9a8a58"), 0.3), Vector3.ZERO, n)


## A mixer with a thermostat, and a hand shower on a rail over it.
func _build_mixer(n: Node3D, prints: Material) -> void:
	var chrome := _st._mat(Color("a4a6a6"), 0.2)
	var white := _st._mat(Color("d5d3c6"), 0.4)
	var dark := _st._mat(Color("26282b"), 0.4)
	const Y := 1.08
	const Z := 0.058
	const R := 0.0215
	# Hot and cold come out of the wall, through a plate and a nut each.
	for s in [-1.0, 1.0]:
		var pipe := Vector3(s * 0.075, Y, 0)
		_st._mesh(Shapes.turned([[0.034, 0.0], [0.034, 0.003], [0.030, 0.007], [0.018, 0.011], [0.013, 0.012], [0.013, Z]], 26), chrome, pipe, n).rotation.x = PI * 0.5
		_st._mesh(Shapes.turned([[0.0175, 0.017], [0.0195, 0.0185], [0.0195, 0.032], [0.0175, 0.0335], [0.0, 0.0335]], 6, true), chrome, pipe, n).rotation.x = PI * 0.5
	# The body lies along X. Its profile goes from left to right.
	var bar := Node3D.new()
	n.add_child(bar)
	bar.position = Vector3(0, Y, Z)
	var body := _st._mesh(Shapes.turned([[0.0, -0.106], [R - 0.002, -0.106], [R, -0.104], [R, -0.066], [R + 0.002, -0.063], [R + 0.002, 0.063], [R, 0.066], [R, 0.104], [R - 0.002, 0.106], [0.0, 0.106]], 22), chrome, Vector3.ZERO, bar)
	body.rotation.z = -PI * 0.5
	for s in [-1.0, 1.0]:
		var grip := Node3D.new()
		bar.add_child(grip)
		grip.position.x = s * 0.108
		grip.rotation = Vector3(0.35 if s > 0.0 else -0.2, 0, -s * PI * 0.5)
		_st._mesh(Shapes.turned([[0.019, -0.003], [0.019, 0.001]], 20), dark, Vector3.ZERO, grip)
		_st._mesh(Shapes.turned([[0.022, 0.0005], [0.0245, 0.002], [0.0250, 0.006], [0.0240, 0.040], [0.0225, 0.046], [0.018, 0.0495], [0.0, 0.051]], 22), white, Vector3.ZERO, grip)
		var ribs: Array[Transform3D] = []
		for i in 14:
			var a := (i + 0.5) * TAU / 14.0
			ribs.append(Transform3D(Basis(Vector3.UP, -a), Vector3(cos(a) * 0.0245, 0.024, sin(a) * 0.0245)))
		_st._mesh(_repeat(Shapes.box(Vector3(0.0036, 0.031, 0.0042), 0.0), ribs), white, Vector3.ZERO, grip)
		# The mark to set against the scale.
		_st._box(Vector3(0.0012, 0.005, 0.003), Vector3(0, 0.0045, 0.0247), dark, grip, 0.0)
		# The scale itself, round the end of the body.
		var cut: Rect2 = HEAT_SCALE if s > 0.0 else FLOW_SCALE
		var curl := func(p: Vector2) -> Vector3:
			# It is printed along a strip, which goes round from below to the top.
			var a := lerpf(-0.75, 1.45, p.x)
			var r := R + 0.0005
			return Vector3(s * lerpf(0.082, 0.103, p.y), sin(a) * r, cos(a) * r)
		_st._mesh(_outward(Shapes.printed(curl, Vector2i(12, 1), _st._portion(cut, SHOWER_SHEET))), prints, Vector3.ZERO, bar)
	# A red button on the hot side: past 38 degrees you have to hold it in.
	_st._mesh(Shapes.turned([[0.0050, 0.0], [0.0050, 0.003], [0.0040, 0.0042], [0.0, 0.0046]], 12), _st._mat(Color("8f2f26"), 0.4), Vector3(0.132, 0.0175, 0.0175), bar).rotation.x = PI * 0.25
	var name_plate := func(x: float, y: float) -> float:
		return sqrt(pow(R + 0.0026, 2.0) - pow(y * 0.0058, 2.0)) + x * 0.0
	_st._mesh(Shapes.sheet(Vector2(0.046, 0.0116), _st._portion(MIXER_NAME, SHOWER_SHEET), name_plate, 4), prints, Vector3.ZERO, bar)
	# The outlet underneath.
	_st._mesh(Shapes.turned([[0.0, -0.046], [0.0085, -0.046], [0.0100, -0.044], [0.0100, -0.031], [0.0120, -0.030], [0.0120, -0.018]], 16), chrome, Vector3(0.0, 0.0, 0.0), bar)

	# The rail.
	const RISER := 0.052
	_st._cylinder(0.009, 0.74, Vector3(0, 1.62, RISER), chrome, n, -1.0, 16)
	for y in [1.262, 1.978]:
		_st._mesh(Shapes.turned([[0.021, 0.0], [0.021, 0.003], [0.017, 0.006], [0.0115, 0.010], [0.0110, RISER]], 18), chrome, Vector3(0, y, 0), n).rotation.x = PI * 0.5
		_st._mesh(Shapes.turned([[0.0, -0.015], [0.0125, -0.015], [0.0140, -0.013], [0.0140, 0.013], [0.0125, 0.015], [0.0, 0.015]], 18), chrome, Vector3(0, y, RISER), n)
	# The holder slides on it, and a knob on the side clamps it.
	var slider := Node3D.new()
	n.add_child(slider)
	slider.position = Vector3(0, 1.755, RISER)
	_st._box(Vector3(0.034, 0.046, 0.034), Vector3.ZERO, white, slider, 0.006)
	_st._box(Vector3(0.018, 0.026, 0.026), Vector3(0, 0, 0.024), white, slider, 0.003)
	_st._cylinder(0.006, 0.010, Vector3(0.020, 0, 0), dark, slider, -1.0, 12).rotation.z = PI * 0.5
	_st._mesh(Shapes.turned([[0.012, 0.0], [0.0145, 0.0015], [0.0145, 0.013], [0.012, 0.016], [0.0, 0.017]], 10, true), white, Vector3(0.022, 0, 0), slider).rotation.z = -PI * 0.5
	var hand := Node3D.new()
	slider.add_child(hand)
	hand.position = Vector3(0, 0.0, 0.046)
	hand.rotation.x = 0.36
	_st._mesh(Shapes.turned([[0.0125, -0.019], [0.0165, -0.018], [0.0195, 0.016], [0.0180, 0.018], [0.0145, 0.018]], 20), white, Vector3.ZERO, hand)
	# The hand shower: a handle that thickens upwards, and a round head set at an angle.
	_st._mesh(Shapes.turned([[0.0, -0.082], [0.0085, -0.082], [0.0105, -0.080], [0.0105, -0.064], [0.0085, -0.062]], 6, true), chrome, Vector3.ZERO, hand)
	_st._mesh(Shapes.turned([[0.0085, -0.063], [0.0095, -0.058], [0.0110, -0.030], [0.0135, 0.018], [0.0150, 0.060], [0.0150, 0.090], [0.0140, 0.112]], 20), white, Vector3.ZERO, hand)
	_st._mesh(Shapes.turned([[0.0148, 0.018], [0.0160, 0.020], [0.0160, 0.026], [0.0148, 0.028]], 20), chrome, Vector3.ZERO, hand)
	_st._mesh(Shapes.tube([Vector3(0, 0.104, 0), Vector3(0, 0.125, 0.0005), Vector3(0, 0.146, 0.006), Vector3(0, 0.158, 0.018)], 0.0142, 3, 16), white, Vector3.ZERO, hand)
	var head := Node3D.new()
	hand.add_child(head)
	head.position = Vector3(0, 0.158, 0.036)
	head.rotation.x = 0.28
	_st._mesh(Shapes.turned([[0.0, -0.031], [0.014, -0.030], [0.026, -0.025], [0.035, -0.015], [0.0395, -0.004]], 26), white, Vector3.ZERO, head).rotation.x = PI * 0.5
	_st._mesh(Shapes.turned([[0.0395, -0.0045], [0.0415, -0.003], [0.0415, 0.003], [0.0395, 0.0050], [0.0365, 0.0050], [0.0355, 0.0020]], 26), chrome, Vector3.ZERO, head).rotation.x = PI * 0.5
	_st._mesh(Shapes.turned([[0.0360, 0.0020], [0.0, 0.0040]], 22), white, Vector3.ZERO, head).rotation.x = PI * 0.5
	var holes: Array[Transform3D] = []
	for ring: Array in [[1, 0.0], [6, 0.0095], [12, 0.0190], [18, 0.0285]]:
		for i: int in ring[0]:
			var a: float = i * TAU / ring[0]
			holes.append(Transform3D(Basis.IDENTITY, Vector3(cos(a) * ring[1], sin(a) * ring[1], 0.0045 - ring[1] / 0.0360 * 0.0020)))
	_st._mesh(_repeat(Shapes.disc(0.0020, Rect2(0, 0, 1, 1), 6), holes), dark, Vector3.ZERO, head)
	# The hose hangs in a loop from the mixer, and comes up past its right end.
	var into := slider.transform * hand.transform
	var hose := [Vector3(0, Y - 0.044, Z), Vector3(0.002, Y - 0.12, Z), Vector3(0.018, 0.72, Z + 0.004), Vector3(0.075, 0.545, Z + 0.014), Vector3(0.150, 0.60, Z + 0.024), Vector3(0.196, 0.80, Z + 0.032), Vector3(0.196, 1.10, Z + 0.036), Vector3(0.140, 1.36, Z + 0.032),
		Vector3(0.050, 1.53, Z + 0.012), into * Vector3(0.004, -0.135, 0), into * Vector3(0, -0.080, 0)]
	_st._mesh(_ribbed(hose, 0.0074, 0.013), chrome, Vector3.ZERO, n)


## Turns a print round if it faces the X axis instead of away from it.
static func _outward(print: Array) -> Array:
	var verts: PackedVector3Array = print[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = print[Mesh.ARRAY_NORMAL]
	if normals[0].dot(Vector3(0, verts[0].y, verts[0].z)) > 0.0:
		return print
	var uvs: PackedVector2Array = print[Mesh.ARRAY_TEX_UV]
	var order := PackedInt32Array()
	for i in range(0, verts.size(), 3):
		order.append_array(PackedInt32Array([i, i + 2, i + 1]))
	for i in normals.size():
		normals[i] = -normals[i]
	print[Mesh.ARRAY_NORMAL] = normals
	print[Mesh.ARRAY_TEX_UV] = uvs
	print[Mesh.ARRAY_INDEX] = order
	return print


## A metal hose through the points: rounded ribs, one every `pitch`, with a groove between them.
static func _ribbed(points: Array, r: float, pitch: float) -> Array:
	var curve := Curve3D.new()
	for i in points.size():
		var hold: Vector3 = (points[mini(i + 1, points.size() - 1)] - points[maxi(i - 1, 0)]) / 6.0
		curve.add_point(points[i], -hold, hold)
	var count := int(curve.get_baked_length() / pitch)
	const SIDES := 6
	var st := Shapes._begin()
	var x := Vector3.RIGHT
	var last: Array = []
	for i in count * 2 + 1:
		var at := i * 0.5 / count * curve.get_baked_length()
		var dir := (curve.sample_baked(at + 0.004, true) - curve.sample_baked(at - 0.004, true)).normalized()
		x = (x - dir * x.dot(dir)).normalized()
		var y := dir.cross(x)
		var ring := []
		for s in SIDES:
			ring.append((x * cos(s * TAU / SIDES) + y * sin(s * TAU / SIDES)))
		var now := [curve.sample_baked(at, true), ring, r if i % 2 else r * 0.80, dir]
		if last:
			# Shaded as if the ribs were round, though they are only a ridge.
			var lean := 0.9 if i % 2 else -0.9
			for s in SIDES:
				var t := (s + 1) % SIDES
				var a: Vector3 = last[1][s]
				var b: Vector3 = last[1][t]
				var c: Vector3 = ring[t]
				var d: Vector3 = ring[s]
				var first: float = lean if i % 2 else 0.0
				var second: float = 0.0 if i % 2 else lean
				Shapes._quad(st, last[0] + a * last[2], last[0] + b * last[2], now[0] + c * now[2], now[0] + d * now[2],
					(a - last[3] * first).normalized(), (b - last[3] * first).normalized(), (c - dir * second).normalized(), (d - dir * second).normalized())
		last = now
	return st.commit_to_arrays()


## A basket of wire in the corner, with shampoo and a soap. `n` is in the corner, at its floor,
## with one wall along X and the other along Z.
func _build_basket(n: Node3D, prints: Material) -> void:
	var chrome := _st._mat(Color("a4a6a6"), 0.2)
	const R := 0.205
	const IN := 0.012  # from the walls to the wire
	for y in [0.0, 0.055]:
		var hoop := [Vector3(IN, y, IN), Vector3(IN + 0.001, y, IN)]
		for i in 15:
			var a := i / 14.0 * PI * 0.5
			hoop.append(Vector3(IN + cos(a) * R, y, IN + sin(a) * R))
		hoop.append_array([Vector3(IN, y, IN + 0.001), Vector3(IN, y, IN)])
		_st._mesh(Shapes.tube(hoop, 0.0026, 1, 6), chrome, Vector3.ZERO, n)
	for i in 8:
		var x := IN + (i + 1) * 0.0225
		_st._rod(Vector3(x, 0, IN), Vector3(x, 0, IN + sqrt(R * R - pow(x - IN, 2.0))), 0.0018, chrome, n)
	for a: float in [0.0, 0.25, 0.5, 0.75, 1.0]:
		var foot := Vector3(IN + cos(a * PI * 0.5) * R, 0, IN + sin(a * PI * 0.5) * R)
		_st._rod(foot, foot + Vector3(0, 0.055, 0), 0.0022, chrome, n)
	# A lug on each wall, with a screw through it.
	for turn in [0.0, PI * 0.5]:
		var lug := Node3D.new()
		n.add_child(lug)
		lug.position = Vector3(0.10, 0.055, 0) if turn == 0.0 else Vector3(0, 0.055, 0.10)
		lug.rotation.y = turn
		_st._box(Vector3(0.022, 0.034, 0.010), Vector3(0, -0.006, 0.005), chrome, lug, 0.003)
		_st._mesh(Shapes.turned([[0.0045, 0.0], [0.0036, 0.0016], [0.0, 0.0022]], 10), chrome, Vector3(0, -0.013, 0.010), lug).rotation.x = PI * 0.5
	# The shampoo: a flat bottle with round sides.
	var bottle := Node3D.new()
	n.add_child(bottle)
	bottle.position = Vector3(0.070, 0.0022, 0.112)
	bottle.rotation.y = 0.62
	var skin := _st._mat(Color("5d7a4e"), 0.3)
	var shape := [[0.030, 0.024, 0.0119, 0.150], [0.032, 0.025, 0.0124, 0.146], [0.040, 0.030, 0.0149, 0.142], [0.054, 0.034, 0.0169, 0.134], [0.061, 0.036, 0.0179, 0.123], [0.062, 0.036, 0.0179, 0.112], [0.062, 0.036, 0.0179, 0.006], [0.060, 0.034, 0.0169, 0.001], [0.056, 0.030, 0.0149, 0.0]]
	_st._mesh(Shapes.loft(shape, false, false, true), skin, Vector3.ZERO, bottle).rotation.x = -PI * 0.5
	_st._mesh(Shapes.turned([[0.0135, 0.150], [0.0145, 0.1515], [0.0140, 0.176], [0.0125, 0.179], [0.0, 0.1795]], 18), _st._mat(Color("d5d3c6"), 0.4), Vector3.ZERO, bottle)
	var wrap := func(x: float, _y: float) -> float:
		return sqrt(maxf(0.0, 0.018 * 0.018 - pow(maxf(absf(x) * 0.0235 - 0.013, 0.0), 2.0))) + 0.0006
	_st._mesh(Shapes.sheet(Vector2(0.047, 0.084), _st._portion(SHAMPOO, SHOWER_SHEET), wrap, 10), prints, Vector3(0, 0.062, 0), bottle)
	# The soap, worn hollow.
	var worn := func(v: Vector3) -> Vector3: return Vector3(v.x, v.y, v.z - 0.004 * exp(-(v.x * v.x + v.y * v.y) * 1800.0))
	var soap := _st._mesh(Shapes.cushion(Vector2(0.074, 0.046), 0.018, [[0.010, 0.022], [0.005, 0.0205], [0.001, 0.016], [0.0, 0.011], [0.002, 0.005], [0.008, 0.001]], worn), _st._mat(Color("b98d78"), 0.4), Vector3(0.140, 0.002, 0.058), n)
	soap.rotation = Vector3(-PI * 0.5, 0.45, 0)


## A tufted mat with a woven border, a little askew, with a corner that has curled up.
func _build_mat(at: Vector3) -> void:
	var cotton := _st._mat(Color("a3937a"))
	var mat := Node3D.new()
	_st._here.add_child(mat)
	mat.position = at
	mat.rotation.y = 0.07
	var size := Vector2(0.62, 0.42)
	var curl := func(p: Vector2) -> float:
		return 0.030 * pow(clampf(1.0 - p.distance_to(Vector2(-0.31, 0.21)) / 0.17, 0.0, 1.0), 1.6)
	# Under the tufts it is lower, so that it never shows between them. Lying flat, Y of the shape is away from you, towards the tray.
	var lie := func(v: Vector3) -> Vector3: return Vector3(v.x, v.y, v.z + curl.call(Vector2(v.x, -v.y)))
	_st._mesh(Shapes.cushion(size, 0.045, [[0.15, 0.002], [0.10, 0.002], [0.055, 0.002], [0.042, 0.0055], [0.010, 0.0055], [0.004, 0.0065], [0.001, 0.0050], [0.0, 0.0030], [0.002, 0.0005]], lie), cotton, Vector3.ZERO, mat).rotation.x = -PI * 0.5
	var dice := RandomNumberGenerator.new()
	dice.seed = 5
	var half := size * 0.5 - Vector2(0.040, 0.040)
	var cells := Vector2i(44, 28)
	var rows: Array[PackedVector3Array] = []
	for j in cells.y + 1:
		var row := PackedVector3Array()
		var y := (j * 2.0 / cells.y - 1.0) * half.y
		# Rounded corners.
		var deep := maxf(absf(y) - half.y + 0.03, 0.0)
		var reach := half.x - 0.03 + sqrt(0.03 * 0.03 - deep * deep)
		for i in cells.x + 1:
			var x := (i * 2.0 / cells.x - 1.0) * reach
			var rim := i == 0 or j == 0 or i == cells.x or j == cells.y
			# Cords of tufts, lying side by side.
			var p := Vector2(x, y)
			var high := 0.004
			if not rim:
				p += Vector2(dice.randf_range(-1, 1), dice.randf_range(-1, 1)) * 0.0022
				high = (0.0190 if i % 2 else 0.0160) if j % 2 else 0.0095
				high += dice.randf_range(-1, 1) * 0.0013
			row.append(Vector3(p.x, high + curl.call(p), p.y))
		rows.append(row)
	var field := Shapes.grid(rows, 0.9)
	var colors := PackedColorArray()
	for v: Vector3 in field[Mesh.ARRAY_VERTEX]:
		# Darker down between the tufts.
		var high: float = v.y - curl.call(Vector2(v.x, v.z))
		colors.append(Color("7d7060").lerp(Color("c0b091"), smoothstep(0.006, 0.020, high)))
	field[Mesh.ARRAY_COLOR] = colors
	_st._mesh(field, _st._mat(Color.WHITE), Vector3.ZERO, mat)


## The washing machine: a front loader from about 1988. Its front is at WASHER_FRONT from the wall, with
## room behind it for the hoses.
func _build_washer() -> void:
	var r: Rect2 = FloorPlan.ROOMS.bathroom
	var white := _st._mat(Color("d5d3c6"), 0.4)
	var enamel := _st._mat(Color("cbcac0"), 0.4)
	var gap := _st._mat(Color("1b1d1d"))
	var chrome := _st._mat(Color("a4a6a6"), 0.2)
	var n := _st._on_wall(Vector3(r.position.x, 0, 8.57), PI * 0.5)
	# The lamp is almost straight above the front, so the shadow of anything that sticks out there would be
	# six times as long as it is deep, and ragged. What is on this casts none, and has soft ones painted under it.
	var front := Node3D.new()
	n.add_child(front)
	_st._moving.append(front)
	var sheet := _st._drawn(WASHER_SHEET, _draw_washer_sheet.bind(_st))
	sheet.roughness = 0.3

	# The cabinet, folded from sheet steel and open in front, with a panel pressed into each side.
	_st._mesh(Shapes.loft([[0.5905, 0.786, 0.004, 0.566], [0.595, 0.790, 0.006, 0.563], [0.595, 0.790, 0.006, 0.055]], false), enamel, Vector3(0, 0.416, 0), n)
	for s in [-1.0, 1.0]:
		_st._mesh(Shapes.loft([[0.400, 0.620, 0.020, 0.0005], [0.408, 0.628, 0.024, 0.0025], [0.424, 0.644, 0.030, 0.0025], [0.432, 0.652, 0.034, -0.001]]),
			enamel, Vector3(s * 0.2975, 0.420, 0.305), n).rotation.y = s * PI * 0.5
		for z in [0.10, 0.50]:
			_st._cylinder(0.021, 0.012, Vector3(s * 0.245, 0.006, z), gap, n, 0.019, 16)
			_st._cylinder(0.008, 0.014, Vector3(s * 0.245, 0.017, z), chrome, n, -1.0, 10)
		_st._screw(Vector3(s * 0.2978, 0.795, 0.080), 0.005, n)
	# The worktop lies on it, over a dark gap. Its edge is rounded.
	_st._box(Vector3(0.570, 0.008, 0.500), Vector3(0, 0.813, 0.315), gap, n, 0.0)
	var lid := []
	for p: Vector2 in Shapes.arc(Vector2(-0.008, -0.008), 0.008, 0.9, 0.0, 5):
		lid.append([0.600 + p.x * 2.0, 0.544 + p.x * 2.0, 0.012 + p.x, 0.850 + p.y])
	_st._mesh(Shapes.loft(lid + [[0.600, 0.544, 0.012, 0.820], [0.594, 0.538, 0.010, 0.817]], true, true, true), white, Vector3(0, 0, 0.317), n).rotation.x = -PI * 0.5

	# The front, with a round opening. Dark behind it, so that all the seams are.
	const DOOR := WASHER_DOOR
	_st._mesh(Shapes.loft([[0.30, 0.30, 0.150, 0.480], [0.40, 0.40, 0.200, 0.5635, 0.0], [0.589, 0.784, 0.004, 0.5640, 0.416 - DOOR]]), gap, Vector3(0, DOOR, 0), front)
	_st._mesh(Shapes.loft([[0.394, 0.394, 0.197, 0.5785, 0.0], [0.583, 0.606, 0.005, 0.5785], [0.589, 0.612, 0.007, 0.5755], [0.589, 0.612, 0.007, 0.5690]], false, false), enamel, Vector3(0, DOOR, 0), n)
	_st._mesh(Shapes.turned([[0.2005, 0.5784], [0.1985, 0.5802], [0.1955, 0.5802], [0.1915, 0.5775], [0.1895, 0.5710]], 64), enamel, Vector3(0, DOOR, 0), front).rotation.x = PI * 0.5
	_build_washer_door(n, front, sheet)

	# The kickplate is set back. The flap in it is for the filter, where the coins end up.
	var kick := _st._mat(Color("aeada3"), 0.4)
	_st._mesh(Shapes.loft([[0.583, 0.055, 0.004, 0.5700], [0.587, 0.059, 0.005, 0.5680], [0.587, 0.059, 0.005, 0.5500]]), kick, Vector3(0, 0.0525, 0), n)
	_st._box(Vector3(0.126, 0.046, 0.001), Vector3(0.200, 0.0525, 0.5702), gap, front, 0.0)
	_st._mesh(Shapes.loft([[0.030, 0.006, 0.003, 0.5705, 0.012], [0.034, 0.010, 0.005, 0.5725, 0.012], [0.119, 0.039, 0.003, 0.5725], [0.122, 0.042, 0.004, 0.5710], [0.122, 0.042, 0.004, 0.5690]]), kick, Vector3(0.200, 0.0525, 0), front)

	_build_washer_controls(n, front, sheet)
	_build_washer_pipes(n)
	_build_washing_powder(n, front, sheet)
	_st._shadow(Vector2(0.76, 0.76), Vector3(r.position.x + 0.31, 0.003 - Station.TOP, 8.57))


## The door: a ring around a bowl of glass that reaches into the drum, with a hinge and a grip.
func _build_washer_door(n: Node3D, front: Node3D, sheet: Material) -> void:
	var chrome := _st._mat(Color("a4a6a6"), 0.2)
	var rubber := _st._mat(Color("2a2c2d"), 0.4)
	var gap := _st._mat(Color("1b1d1d"))
	var door := Node3D.new()
	front.add_child(door)
	door.position = Vector3(0, WASHER_DOOR, WASHER_FRONT - 0.007)
	var around := func(profile: Array, m: Material) -> void:
		_st._mesh(Shapes.turned(profile, 64), m, Vector3.ZERO, door).rotation.x = PI * 0.5
	around.call([[0.1835, -0.014], [0.1840, 0.004], [0.1825, 0.010], [0.1785, 0.0150], [0.1720, 0.0180], [0.1640, 0.0185], [0.1545, 0.0165], [0.1460, 0.0115], [0.1405, 0.0045], [0.1385, -0.004]], chrome)
	# The gasket shows inside it.
	around.call([[0.1400, -0.004], [0.1385, 0.0005], [0.1350, 0.0022], [0.1310, 0.0005], [0.1290, -0.004], [0.1280, -0.012]], rubber)
	var bowl := func(p: Vector2) -> Vector3:
		var q := Vector2(p.x - 0.5, 0.5 - p.y) * 2.0
		return Vector3(q.x * 0.1295, q.y * 0.1295, -0.008 - 0.074 * pow(maxf(0.0, 1.0 - q.length_squared()), 0.62))
	_st._mesh(Shapes.printed(bowl, Vector2i(24, 24), _st._portion(WASHER_GLASS, WASHER_SHEET), true), sheet, Vector3.ZERO, door)

	# The grip: a bar along the ring, with a hollow in the ring behind it for your fingers.
	var rows: Array[PackedVector3Array] = []
	for i in 25:
		var k := sin((i / 12.0 - 1.0) * PI * 0.5)  # closer together towards the ends, which are round
		var swell := sqrt(maxf(0.0, 1.0 - pow(absf(k), 6.0)))
		var row := PackedVector3Array()
		for q: Vector2 in [Vector2(0.1900, 0.008), Vector2(0.1900, 0.022), Vector2(0.1880, 0.0285), Vector2(0.1835, 0.0325), Vector2(0.1770, 0.0340), Vector2(0.1705, 0.0325), Vector2(0.1665, 0.0285), Vector2(0.1655, 0.0100)]:
			var out := lerpf(0.1780, q.x, sqrt(swell))
			row.append(Vector3(cos(k * 0.33) * out, lerpf(0.012, q.y, swell), -sin(k * 0.33) * out))
		rows.append(row)
	_st._mesh(Shapes.grid(rows, 0.7), _st._mat(Color("3a3d41"), 0.4), Vector3.ZERO, door).rotation.x = PI * 0.5
	var hollow: Array[PackedVector3Array] = []
	for i in 19:
		var k := sin((i / 9.0 - 1.0) * PI * 0.5)
		var half := 0.0075 * sqrt(maxf(0.0, 1.0 - pow(absf(k), 6.0)))
		var row := PackedVector3Array()
		for q in [-1.0, -0.36, 0.4, 1.0]:
			var out: float = 0.1572 + q * half
			# Just over the ring, which is steeper towards the glass.
			var ring := 0.0165 + (out - 0.1545) * (0.21 if out > 0.1545 else 0.60)
			row.append(Vector3(cos(k * 0.28) * out, ring + 0.0008, -sin(k * 0.28) * out))
		hollow.append(row)
	_st._mesh(Shapes.grid(hollow), gap, Vector3.ZERO, door).rotation.x = PI * 0.5

	# The hinge: a plate screwed to the front, and a barrel between it and the ring.
	_st._mesh(Shapes.loft([[0.026, 0.108, 0.005, 0.0110], [0.029, 0.111, 0.006, 0.0095], [0.029, 0.111, 0.006, 0.0068]]), chrome, Vector3(-0.2150, 0, 0), door)
	for y in [-0.040, 0.040]:
		_st._screw(Vector3(-0.2185, y, 0.0110), 0.0048, door)
	for y in [-0.0335, 0.0, 0.0335]:
		_st._cylinder(0.0078, 0.0315, Vector3(-0.1935, y, 0.0110), chrome, door, -1.0, 16)
	_st._cylinder(0.0070, 0.098, Vector3(-0.1935, 0, 0.0110), gap, door, -1.0, 12)
	for s in [-1.0, 1.0]:
		_st._mesh(Shapes.turned([[0.0078, 0.0], [0.0060, 0.0022], [0.0, 0.0030]], 16), chrome, Vector3(-0.1935, s * 0.0492, 0.0110), door).rotation.x = 0.0 if s > 0.0 else PI
	_st._box(Vector3(0.020, 0.030, 0.006), Vector3(-0.184, 0, 0.0125), chrome, door, 0.002)
	# The shade that ring and hinge throw.
	_shade(Vector3(0, WASHER_DOOR - 0.012, WASHER_FRONT + 0.0024), 0.186, 0.022, 0.85, n)


## The panel over the door: the detergent drawer, four buttons, a pilot lamp and two dials.
func _build_washer_controls(n: Node3D, front: Node3D, sheet: Material) -> void:
	var white := _st._mat(Color("d5d3c6"), 0.4)
	var plastic := _st._mat(Color("bfbeb3"), 0.4)
	var gap := _st._mat(Color("1b1d1d"))
	var chrome := _st._mat(Color("a4a6a6"), 0.2)
	const Y := WASHER_PANEL.y
	const Z := 0.586  ## The face of it.
	# It reaches forward a little, and so shades the top of the front.
	_st._mesh(Shapes.loft([[0.589, 0.100, 0.005, Z], [0.595, 0.106, 0.007, Z - 0.004], [0.595, 0.106, 0.007, 0.566], [0.590, 0.101, 0.006, 0.564]]), white, Vector3(0, Y, 0), n)

	# The drawer for the powder wasn't pushed quite home. Under the list of programmes on it is a hollow for your fingers.
	var drawer := Vector3(-0.2055, Y, Z + 0.0025)
	_st._box(Vector3(0.1660, 0.0890, 0.001), Vector3(drawer.x, Y, Z + 0.0002), gap, front, 0.0)
	_st._box(Vector3(0.155, 0.078, 0.010), drawer + Vector3(0, 0, -0.002), gap, front, 0.0)
	_st._mesh(Shapes.loft([[0.100, 0.018, 0.004, -0.0055, -0.0215], [0.110, 0.028, 0.008, 0.0050, -0.0215], [0.112, 0.030, 0.009, 0.0060, -0.0215],
		[0.159, 0.082, 0.004, 0.0060], [0.163, 0.086, 0.005, 0.0040], [0.163, 0.086, 0.005, 0.0]]), white, drawer, front)
	_st._box(Vector3(0.106, 0.013, 0.0015), drawer + Vector3(0, -0.0155, 0.0004), gap, front, 0.0)
	_st._mesh(Shapes.loft([[0.104, 0.0085, 0.003, 0.0072], [0.108, 0.0115, 0.004, 0.0060], [0.108, 0.0115, 0.004, 0.0010]]), plastic, drawer + Vector3(0, -0.0105, 0), front)
	_st._facing(Vector2(0.148, 0.034), drawer + Vector3(0, 0.0205, 0.0070), sheet, WASHER_LIST, WASHER_SHEET, front)

	# The printed film, and what comes through it.
	var film := Vector3(WASHER_PANEL.x, Y, Z)
	_st._mesh(Shapes.loft([[0.3985, 0.0885, 0.003, 0.0004], [0.4005, 0.0905, 0.004, -0.001]]), plastic, film, front)
	_st._facing(Vector2(0.396, 0.086), film + Vector3(0, 0, 0.0014), sheet, WASHER_FILM, WASHER_SHEET, front)
	for i in WASHER_BUTTONS.size():
		var at := film + Vector3(WASHER_BUTTONS[i], WASHER_BUTTONS_Y, 0.0015)
		_st._mesh(Shapes.loft([[0.0215, 0.0165, 0.003, 0.0006], [0.0215, 0.0165, 0.003, -0.001]]), gap, at, front)
		# The second one is pressed in.
		var out := 0.0030 if i == 1 else 0.0075
		_st._mesh(Shapes.loft([[0.0150, 0.0100, 0.002, out - 0.0008], [0.0165, 0.0115, 0.0025, out], [0.0180, 0.0130, 0.003, out - 0.0012], [0.0185, 0.0135, 0.003, 0.0]]),
			_st._mat(Color("8f4a34") if i == 0 else Color("d5d3c6"), 0.4), at, front)
	var lamp := film + Vector3(WASHER_LAMP.x, WASHER_LAMP.y, 0.0014)
	_st._mesh(Shapes.turned([[0.0062, 0.0], [0.0060, 0.0018], [0.0046, 0.0022]], 20), chrome, lamp, front).rotation.x = PI * 0.5
	_st._mesh(Shapes.turned([[0.0046, 0.001], [0.0044, 0.0028], [0.0030, 0.0042], [0.0, 0.0047]], 16), _st._mat(Color("6b2a1c"), 0.2), lamp, front).rotation.x = PI * 0.5
	# Thirty degrees, and a programme for wool.
	for dial: Array in [[WASHER_HEAT, -0.95], [WASHER_DIAL, -1.45]]:
		var at := film + Vector3(dial[0].x, dial[0].y, 0.0014)
		_build_washer_dial(at, dial[0].z, dial[1], front)
		_shade(at + Vector3(0.0, -0.007, 0.0008), dial[0].z * 0.98, 0.009, 0.75, n)


## A dial you turn by the ridge across it. `aim` is how far it is turned from straight up.
func _build_washer_dial(at: Vector3, r: float, aim: float, parent: Node3D) -> void:
	var dark := _st._mat(Color("3a3d41"), 0.4)
	var dial := Node3D.new()
	parent.add_child(dial)
	dial.position = at
	dial.rotation.z = -aim
	_st._mesh(Shapes.turned([[r, 0.0], [r, 0.0045], [r * 0.985, 0.0055], [r * 0.93, 0.0060], [r * 0.88, 0.0090], [r * 0.84, 0.0098], [r * 0.70, 0.0088], [0.0, 0.0078]], 48), dark, Vector3.ZERO, dial).rotation.x = PI * 0.5
	_st._mesh(Shapes.turned([[r * 1.03, 0.0], [r * 1.03, 0.0020], [r, 0.0026]], 48), _st._mat(Color("a4a6a6"), 0.2), Vector3.ZERO, dial).rotation.x = PI * 0.5
	var tall := r * 1.66
	_st._mesh(Shapes.loft([[r * 0.20, tall * 0.94, r * 0.09, 0.0165], [r * 0.30, tall * 0.98, r * 0.14, 0.0156], [r * 0.36, tall, r * 0.17, 0.0135], [r * 0.46, tall, r * 0.21, 0.0070]], true, false), dark, Vector3.ZERO, dial)
	_st._box(Vector3(0.0024, r * 0.62, 0.0010), Vector3(0, r * 0.46, 0.0166), _st._mat(Color("e4e2d4")), dial, 0.0)
	_st._box(Vector3(0.0024, r * 0.12, 0.0010), Vector3(0, r * 0.93, 0.0060), _st._mat(Color("e4e2d4")), dial, 0.0)


## A tap for the water and a socket on the wall above it, and a pipe for the waste beside it.
func _build_washer_pipes(n: Node3D) -> void:
	var chrome := _st._mat(Color("a4a6a6"), 0.2)
	var hose := _st._mat(Color("7d8080"), 0.4)
	var pipe := _st._mat(Color("aeada3"), 0.4)
	var dark := _st._mat(Color("26282b"), 0.4)
	var tap := Vector3(0.045, 1.060, 0.0)
	_st._mesh(Shapes.turned([[0.027, 0.0], [0.0265, 0.003], [0.022, 0.008], [0.013, 0.012], [0.0105, 0.013], [0.0105, 0.046]], 28), chrome, tap, n).rotation.x = PI * 0.5
	_st._mesh(Shapes.turned([[0.0100, -0.034], [0.0135, -0.030], [0.0135, 0.010], [0.0120, 0.016], [0.0080, 0.018], [0.0080, 0.026]], 20), chrome, tap + Vector3(0, 0, 0.040), n)
	# The handle has five lobes, with a blue spot for cold.
	var knob := tap + Vector3(0, 0.026, 0.040)
	_st._mesh(Shapes.turned([[0.0100, 0.0], [0.0150, 0.004], [0.0160, 0.010], [0.0140, 0.015], [0.0, 0.0165]], 20), chrome, knob, n)
	for i in 5:
		var a := i * TAU / 5.0 + 0.3
		_st._ball(0.0068, knob + Vector3(cos(a) * 0.0155, 0.0080, sin(a) * 0.0155), chrome, n, 10)
	_st._cylinder(0.0060, 0.0012, knob + Vector3(0, 0.0166, 0), _st._mat(Color("3a6a9a"), 0.4), n, -1.0, 14)
	# A nut, a sleeve, and the hose down behind the machine.
	_st._mesh(Shapes.turned([[0.0125, -0.056], [0.0165, -0.053], [0.0165, -0.036], [0.0125, -0.034]], 6, true), chrome, tap + Vector3(0, 0, 0.040), n)
	_st._mesh(Shapes.turned([[0.0100, -0.080], [0.0115, -0.078], [0.0115, -0.056], [0.0, -0.055]], 14), dark, tap + Vector3(0, 0, 0.040), n)
	_st._mesh(Shapes.tube([tap + Vector3(0, -0.075, 0.040), tap + Vector3(0.001, -0.130, 0.038), tap + Vector3(0.006, -0.200, 0.027), tap + Vector3(0.016, -0.290, 0.024), tap + Vector3(0.030, -0.420, 0.024)], 0.0085, 5, 10), hose, Vector3.ZERO, n)

	# The cable, with a plug that points down.
	var socket := Vector3(0.205, 1.060, 0.001)
	_st._socket(socket, n)
	_st._mesh(Shapes.turned([[0.0180, 0.008], [0.0185, 0.012], [0.0180, 0.030], [0.0140, 0.036], [0.0, 0.037]], 22), pipe, socket, n).rotation.x = PI * 0.5
	_st._mesh(Shapes.loft([[0.012, 0.012, 0.0055, 0.044], [0.018, 0.018, 0.007, 0.012]]), pipe, socket + Vector3(0, 0, 0.022), n).rotation.x = PI * 0.5
	_st._mesh(Shapes.tube([socket + Vector3(0, -0.040, 0.022), socket + Vector3(-0.001, -0.075, 0.022), socket + Vector3(-0.012, -0.150, 0.016), socket + Vector3(-0.010, -0.250, 0.012), socket + Vector3(-0.030, -0.400, 0.014)], 0.0038, 5, 7), pipe, Vector3.ZERO, n)

	# The waste: a pipe up from the floor, with the end of the hose hooked over into it.
	var waste := Vector3(-0.338, 0.0, 0.036)
	_st._mesh(Shapes.turned([[0.030, 0.0], [0.029, 0.004], [0.0205, 0.006], [0.0205, 0.560], [0.0245, 0.562], [0.0245, 0.606], [0.0225, 0.608], [0.0195, 0.606], [0.0190, 0.570], [0.0, 0.568]], 24), pipe, waste, n)
	for y in [0.16, 0.47]:
		_st._mesh(Shapes.turned([[0.0205, -0.008], [0.0232, -0.007], [0.0232, 0.007], [0.0205, 0.008]], 24), chrome, waste + Vector3(0, y, 0), n)
		_st._box(Vector3(0.014, 0.014, 0.020), Vector3(waste.x, y, 0.009), chrome, n, 0.001)
	_st._mesh(Shapes.tube([waste + Vector3(0, 0.58, 0), waste + Vector3(0.0, 0.660, 0), waste + Vector3(0.010, 0.700, 0), waste + Vector3(0.036, 0.715, -0.004), waste + Vector3(0.062, 0.695, -0.008), waste + Vector3(0.075, 0.630, -0.010), waste + Vector3(0.080, 0.420, -0.010)], 0.0115, 6, 12), hose, Vector3.ZERO, n)


## A box of washing powder on top of it, with the scoop and what was found in the filter.
func _build_washing_powder(n: Node3D, front: Node3D, sheet: Material) -> void:
	const TOP := 0.850
	var at := Vector3(-0.185, TOP, 0.140)
	const TURN := 0.24
	var blue := _st._mat(Color("2f4f7a"), 0.4)
	var chrome := _st._mat(Color("a4a6a6"), 0.2)
	var box := Node3D.new()
	front.add_child(box)
	box.position = at
	box.rotation.y = TURN
	_st._box(Vector3(0.150, 0.204, 0.062), Vector3(0, 0.102, 0), blue, box, 0.0015)
	# The lid is folded down again, but not quite shut.
	_st._box(Vector3(0.1525, 0.0016, 0.0645), Vector3(0, 0.2050, 0.0003), blue, box, 0.0).rotation.x = -0.035
	_st._facing(Vector2(0.148, 0.201), Vector3(0, 0.1020, 0.0322), sheet, WASHER_BOX, WASHER_SHEET, box)
	for s in [-1.0, 1.0]:
		var side := Node3D.new()
		box.add_child(side)
		side.rotation.y = s * PI * 0.5
		_st._facing(Vector2(0.060, 0.201), Vector3(0, 0.1020, 0.0762), sheet, WASHER_BOX_SIDE, WASHER_SHEET, side)
	var under := _st._mesh(Shapes.halo(Vector2(0.150, 0.062), 0.012, 0.8), _st._blob, at + Vector3(0, 0.0012, 0), n)
	under.rotation = Vector3(-PI * 0.5, TURN, 0)

	var scoop := Vector3(-0.060, TOP, 0.215)
	var clear := _st._mat(Color("c3c8c6"), 0.4)
	_st._mesh(Shapes.turned([[0.0, 0.0], [0.0205, 0.0], [0.0225, 0.002], [0.0265, 0.036], [0.0278, 0.0365], [0.0275, 0.0385], [0.0250, 0.0385], [0.0210, 0.0100]], 28), clear, scoop, n)
	_st._mesh(Shapes.turned([[0.0212, 0.0115], [0.0120, 0.0135], [0.0, 0.0145]], 24), _st._mat(Color("dfe0d8")), scoop, n)
	_st._mesh(Shapes.loft([[0.010, 0.0022, 0.001, 0.066, -0.002], [0.013, 0.0024, 0.001, 0.062, -0.002], [0.011, 0.0024, 0.001, 0.024]]), clear, scoop + Vector3(0, 0.0366, 0), n).rotation.y = 0.9
	for coin: Array in [[Vector2(0.012, 0.196), 0.0105, chrome], [Vector2(0.034, 0.208), 0.0125, chrome], [Vector2(0.030, 0.176), 0.0100, _st._mat(Color("a98a4a"), 0.3)]]:
		_st._mesh(Shapes.turned([[coin[1], 0.0], [coin[1], 0.0014], [coin[1] - 0.0008, 0.0019], [coin[1] - 0.0016, 0.0015], [0.0, 0.0015]], 24), coin[2], Vector3(coin[0].x, TOP + 0.0002, coin[0].y), n)
	_shade(scoop + Vector3(0, 0.0012, 0), 0.020, 0.010, 0.8, n, true)


## A soft round shadow that fades out over `spread`, on a wall or, if `flat`, on the ground.
func _shade(at: Vector3, r: float, spread: float, strength: float, parent: Node3D, flat := false) -> void:
	const SEGS := 40
	var verts := PackedVector3Array([Vector3.ZERO])
	var uvs := PackedVector2Array([Vector2(0.5, 0.5)])
	var colors := PackedColorArray([Color(1, 1, 1, strength)])
	var indices := PackedInt32Array()
	for i in SEGS:
		var d := Vector2.from_angle(-i * TAU / SEGS)
		var next := (i + 1) % SEGS
		for ring in 2:
			verts.append(Vector3(d.x, d.y, 0) * (r + ring * spread))
			uvs.append(Vector2(0.5, 0.5))
			colors.append(Color(1, 1, 1, 0.0 if ring else strength))
		var a := 1 + i * 2
		var b := 1 + next * 2
		indices.append_array([0, a, b, a, a + 1, b + 1, a, b + 1, b])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = indices
	var part := _st._mesh(arrays, _st._blob, at, parent)
	if flat:
		part.rotation.x = -PI * 0.5


# --- what is printed on the washing machine ---

## The lettering is that of equipment, so it isn't translated. Most of it is in symbols, as it was
## sold in many countries. These are static, as the room itself is gone by the time they are called.
static func _draw_washer_sheet(c: Control, st: Station) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color("d5d3c6"))
	_draw_washer_film(c)
	_draw_washer_list(c)
	_draw_washer_glass(c)
	_draw_powder(c, st)


static func _draw_washer_film(c: Control) -> void:
	var ink := Color("34383c")
	var teal := Color("3f6f74")
	c.draw_rect(WASHER_FILM, Color("c6c6bc"))
	var middle := WASHER_FILM.get_center()
	var at := func(p: Vector2) -> Vector2: return middle + Vector2(p.x, -p.y) * WASHER_PX
	var font := c.get_theme_default_font()
	var put := func(s: String, p: Vector2, fs: int, col: Color) -> void:
		var w := font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		c.draw_string(font, (p + Vector2(-w * 0.5, fs * 0.36)).round(), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)

	# The maker's name, the model, and a line under both.
	var bold := FontVariation.new()
	bold.base_font = font
	bold.variation_embolden = 0.7
	bold.spacing_glyph = 5
	c.draw_string(bold, Vector2(28, 58), "VESTRA", HORIZONTAL_ALIGNMENT_LEFT, -1, 50, Color("2f4f7a"))
	c.draw_string(font, Vector2(300, 57), "VM 850", HORIZONTAL_ALIGNMENT_LEFT, -1, 27, ink)
	c.draw_rect(Rect2(28, 74, 420, 5), teal)

	# Under the buttons: on, half a load, no spin, and stop with water in it.
	for i in 4:
		var p: Vector2 = at.call(Vector2(WASHER_BUTTONS[i], WASHER_BUTTONS_Y - 0.0190))
		match i:
			0:
				c.draw_line(p + Vector2(-17, -11), p + Vector2(-17, 11), ink, 4.0, true)
				c.draw_arc(p + Vector2(9, 0), 10, 0, TAU, 24, ink, 4.0, true)
			1:
				put.call("1/2", p, 28, ink)
			2:
				var turns := PackedVector2Array()
				for k in 40:
					turns.append(p + Vector2.from_angle(k * 0.38) * (1.5 + k * 0.29))
				c.draw_polyline(turns, ink, 3.0, true)
				c.draw_line(p + Vector2(-15, 12), p + Vector2(15, -12), ink, 3.5, true)
			3:
				c.draw_polyline(PackedVector2Array([p + Vector2(-16, -11), p + Vector2(-12, 11), p + Vector2(12, 11), p + Vector2(16, -11)]), ink, 3.5, true)
				c.draw_polyline(PackedVector2Array([p + Vector2(-13, -2), p + Vector2(-6, -6), p + Vector2(0, -2), p + Vector2(6, -6), p + Vector2(13, -2)]), ink, 3.0, true)

	# The marks around the dials. Those of the programmes are grouped: cotton, easy-care and wool.
	var heat: Vector2 = at.call(Vector2(WASHER_HEAT.x, WASHER_HEAT.y))
	var degrees := ["*", "30", "40", "60", "95"]
	for i in degrees.size():
		var d := Vector2.from_angle(lerpf(-1.9, 1.9, i / 4.0) - PI * 0.5)
		c.draw_line(heat + d * 63, heat + d * 72, ink, 4.0, true)
		if degrees[i] == "*":
			for k in 3:
				var arm := Vector2.from_angle(k * PI / 3.0 + PI * 0.5) * 11.0
				c.draw_line(heat + d * 90 - arm, heat + d * 90 + arm, ink, 3.0, true)
		else:
			put.call(degrees[i], heat + d * 94, 28, ink)
	put.call("°C", heat + Vector2(0, 96), 24, ink)
	var dial: Vector2 = at.call(Vector2(WASHER_DIAL.x, WASHER_DIAL.y))
	for group: Array in [[0, 5, Color("8c3b30")], [5, 9, Color("3a6a9a")], [9, 12, Color("4c7a55")]]:
		c.draw_arc(dial, 89, (group[0] + 0.62) * TAU / 13.0 - PI * 0.5, (group[1] + 0.38) * TAU / 13.0 - PI * 0.5, 40, group[2], 6.0, true)
	for i in 13:
		var d := Vector2.from_angle(i * TAU / 13.0 - PI * 0.5)
		c.draw_line(dial + d * 87, dial + d * 98, ink, 4.0, true)
		if i == 0:
			c.draw_circle(dial + d * 111, 6.0, ink)
		else:
			put.call(str(i), dial + d * 113, 25, ink)


## On the drawer: which programmes are for what, each with the tub of the washing labels.
static func _draw_washer_list(c: Control) -> void:
	var ink := Color("34383c")
	var font := c.get_theme_default_font()
	var o := WASHER_LIST.position
	for i in 3:
		var x := o.x + 14 + i * 146
		var col: Color = [Color("8c3b30"), Color("3a6a9a"), Color("4c7a55")][i]
		c.draw_rect(Rect2(x, o.y + 8, 126, 6), col)
		c.draw_string(font, Vector2(x, o.y + 48), ["1-5", "6-9", "10-12"][i], HORIZONTAL_ALIGNMENT_LEFT, -1, 32, ink)
		var tub := Vector2(x + 22, o.y + 76)
		c.draw_polyline(PackedVector2Array([tub + Vector2(-22, -15), tub + Vector2(-16, 15), tub + Vector2(16, 15), tub + Vector2(22, -15)]), ink, 3.0, true)
		c.draw_polyline(PackedVector2Array([tub + Vector2(-20, -9), tub + Vector2(-10, -14), tub, tub + Vector2(10, -14), tub + Vector2(20, -9)]), ink, 3.0, true)
		c.draw_string(font, Vector2(x + 54, o.y + 90), ["95°", "60°", "30°"][i], HORIZONTAL_ALIGNMENT_LEFT, -1, 30, ink)


## What you see through the glass of the door: the steel drum, with its holes, sinking into the dark.
static func _draw_washer_glass(c: Control) -> void:
	var middle := WASHER_GLASS.get_center()
	var full := WASHER_GLASS.size.x * 0.5
	c.draw_rect(WASHER_GLASS, Color("0a0d0e"))
	# The side of the bowl is thick and greenish. Behind that is the drum: its wall, then its back.
	for i in 40:
		var k := 1.0 - i / 40.0
		var col := Color("0c1011")
		if k > 0.93:
			col = Color("39474a").lerp(Color("1a2223"), (1.0 - k) / 0.07)
		elif k > 0.62:
			col = Color("1a2122").lerp(Color("3b4446"), (0.93 - k) / 0.31)
		else:
			col = Color("2b3234").lerp(Color("14181a"), k / 0.62)
		c.draw_circle(middle, full * k, col)
	# Rows of holes, closer together the further in.
	for row in 5:
		var out := full * (0.88 - row * 0.058)
		var count := 42
		for i in count:
			c.draw_circle(middle + Vector2.from_angle((i + row * 0.5) * TAU / count) * out, 6.2 - row * 0.7, Color("06080a"))
	c.draw_arc(middle, full * 0.62, 0, TAU, 80, Color("454e50"), 4.0, true)
	for ring in range(1, 5):
		var count := ring * 7
		for i in count:
			c.draw_circle(middle + Vector2.from_angle((i + ring * 0.3) * TAU / count) * full * 0.128 * ring, 4.6, Color("06080a"))
	# The paddles that lift the clothes.
	for a: float in [2.5, 4.6, 6.7]:
		var d := Vector2.from_angle(a)
		var w := d.orthogonal()
		c.draw_colored_polygon(PackedVector2Array([middle + d * full * 0.91 + w * 26, middle + d * full * 0.91 - w * 26, middle + d * full * 0.63 - w * 15, middle + d * full * 0.63 + w * 15]), Color("353d3f"))
		c.draw_line(middle + d * full * 0.905 - w * 20, middle + d * full * 0.635 - w * 11, Color("566063"), 5.0, true)


## The box of washing powder.
static func _draw_powder(c: Control, st: Station) -> void:
	var font := c.get_theme_default_font()
	var bold := FontVariation.new()
	bold.base_font = font
	bold.variation_embolden = 1.0
	var blue := Color("2f4f7a")
	var pale := Color("cfd6d4")
	for r: Rect2 in [WASHER_BOX, WASHER_BOX_SIDE]:
		c.draw_rect(r, blue)
		c.draw_rect(Rect2(r.position + Vector2(0, 268), Vector2(r.size.x, 14)), Color("c9a23c"))
		c.draw_rect(Rect2(r.position + Vector2(0, 282), Vector2(r.size.x, r.size.y - 282)), pale)
	var o := WASHER_BOX.position
	var w := WASHER_BOX.size.x
	# A snow crystal over the name.
	for i in 6:
		var d := Vector2.from_angle(i * TAU / 6.0 + PI * 0.5)
		var m := o + Vector2(w * 0.5, 84)
		c.draw_line(m, m + d * 58, pale, 6.0, true)
		for s in [-1.0, 1.0]:
			c.draw_line(m + d * 32, m + d * 32 + d.rotated(s * 0.95) * 22, pale, 5.0, true)
	c.draw_string(bold, o + Vector2(0, 218), "SNØLIN", HORIZONTAL_ALIGNMENT_CENTER, w, 62, Color("e4e2d4"))
	st._centred(c, "Washing powder", o.y + 250, w, 24, pale, o.x)
	st._centred(c, "White and coloured", o.y + 318, w, 22, blue, o.x)
	c.draw_string(font, o + Vector2(0, 356), "40 - 95 °C      1,2 kg", HORIZONTAL_ALIGNMENT_CENTER, w, 20, blue)
	# On the side, how much to use, in lines too small to read.
	var side := WASHER_BOX_SIDE.position
	for i in 11:
		c.draw_rect(Rect2(side + Vector2(16, 30 + i * 20), Vector2([80, 72, 78, 40, 0, 76, 80, 66, 74, 78, 52][i], 6)), Color("8fa3b4"))
	for i in 3:
		c.draw_rect(Rect2(side + Vector2(16, 304 + i * 20), Vector2(50, 7)), blue)
		c.draw_rect(Rect2(side + Vector2(76, 304 + i * 20), Vector2(20, 7)), blue)
