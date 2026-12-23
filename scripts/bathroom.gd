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
	var n := _st._on_wall(Vector3(0.75, 0, r.end.y), PI)
	var oval := func(profile: Array, at: Vector3, m: Material) -> void:
		_st._mesh(Shapes.turned(profile, 36), m, at, n).scale = Vector3(1.0, 1.0, 1.28)
	oval.call([[0.115, 0.0], [0.110, 0.03], [0.092, 0.12], [0.098, 0.20], [0.140, 0.30], [0.172, 0.365], [0.176, 0.39], [0.168, 0.40], [0.0, 0.40]], Vector3(0, 0, 0.43), china)
	oval.call([[0.180, 0.0], [0.184, 0.008], [0.182, 0.018], [0.0, 0.021]], Vector3(0, 0.402, 0.43), white)
	oval.call([[0.182, 0.0], [0.185, 0.008], [0.178, 0.020], [0.10, 0.026], [0.0, 0.027]], Vector3(0, 0.425, 0.43), white)
	_st._box(Vector3(0.20, 0.40, 0.26), Vector3(0, 0.20, 0.15), china, n, 0.03)
	_st._box(Vector3(0.38, 0.34, 0.17), Vector3(0, 0.60, 0.095), china, n, 0.022)
	_st._box(Vector3(0.40, 0.035, 0.19), Vector3(0, 0.785, 0.10), china, n, 0.010)
	_st._cylinder(0.022, 0.010, Vector3(0, 0.806, 0.10), chrome, n, -1.0, 20)
	_st._shadow(Vector2(0.54, 0.88), Vector3(0.75, 0.003 - Station.TOP, r.end.y - 0.40))

	# The paper, on the wall beside it.
	var holder := _st._on_wall(Vector3(r.position.x, 0.72, 10.15), PI * 0.5)
	_st._rod(Vector3(-0.07, 0.03, 0.0), Vector3(-0.07, 0.03, 0.062), 0.005, chrome, holder)
	_st._rod(Vector3(-0.07, 0.03, 0.060), Vector3(0.065, 0.03, 0.060), 0.005, chrome, holder)
	_st._cylinder(0.050, 0.10, Vector3(0, 0.0, 0.060), _st._mat(Color("e4e2d8")), holder, -1.0, 24).rotation.z = PI * 0.5
	_st._box(Vector3(0.10, 0.12, 0.001), Vector3(0, -0.06, 0.110), _st._mat(Color("e4e2d8")), holder, 0.0)


## The basin, its tap, a mirror with a shelf under it, and a towel on a rail.
func _build_basin() -> void:
	var r: Rect2 = FloorPlan.ROOMS.bathroom
	var china := _st._mat(Color("dfe0d8"), 0.2)
	var chrome := _st._mat(Color("a4a6a6"), 0.2)
	var white := _st._mat(Color("d5d3c6"), 0.4)
	var n := _st._on_wall(Vector3(r.end.x, 0, 8.325), -PI * 0.5)
	_st._mesh(Shapes.turned([[0.075, 0.0], [0.066, 0.05], [0.060, 0.40], [0.085, 0.70]], 28), china, Vector3(0, 0, 0.17), n)
	var bowl := _st._mesh(Shapes.turned([[0.07, 0.68], [0.15, 0.72], [0.225, 0.80], [0.243, 0.845], [0.240, 0.855], [0.226, 0.855], [0.205, 0.82], [0.13, 0.755], [0.02, 0.745], [0.0, 0.745]], 40), china, Vector3(0, 0, 0.215), n)
	bowl.scale.z = 0.84
	_st._box(Vector3(0.40, 0.06, 0.09), Vector3(0, 0.825, 0.045), china, n, 0.014)
	_st._cylinder(0.018, 0.002, Vector3(0, 0.748, 0.215), chrome, n, -1.0, 18)
	_st._cylinder(0.020, 0.07, Vector3(0, 0.888, 0.055), chrome, n, 0.017, 18)
	_st._mesh(Shapes.tube([Vector3(0, 0.905, 0.055), Vector3(0, 0.930, 0.09), Vector3(0, 0.928, 0.15), Vector3(0, 0.905, 0.165)], 0.010, 5, 10), chrome, Vector3.ZERO, n)
	_st._rod(Vector3(0, 0.925, 0.05), Vector3(0, 0.960, 0.012), 0.006, chrome, n)
	_st._box(Vector3(0.075, 0.022, 0.05), Vector3(0.16, 0.866, 0.05), _st._mat(Color("b9c7a4"), 0.4), n, 0.008)
	_q._mirror(Vector2(0.44, 0.58), Vector3(0, 1.56, 0), n, chrome)
	_st._box(Vector3(0.46, 0.012, 0.11), Vector3(0, 1.18, 0.06), white, n, 0.003)
	_st._mesh(Shapes.lathe([[0.032, 0.0], [0.035, 0.09], [0.032, 0.09], [0.030, 0.008], [0.0, 0.008]], 20), _st._mat(Color("4f7a74"), 0.3), Vector3(-0.14, 1.186, 0.06), n)
	for brush: Array in [[Color("b8463a"), 0.35], [Color("3a6a9a"), -0.25]]:
		_st._rod(Vector3(-0.14, 1.20, 0.06), Vector3(-0.14 + brush[1] * 0.12, 1.36, 0.052), 0.004, _st._mat(brush[0], 0.4), n)
	_st._mesh(Shapes.lathe([[0.022, 0.0], [0.024, 0.09], [0.012, 0.105], [0.012, 0.125], [0.0, 0.126]], 18), _st._mat(Color("3e5f46"), 0.3), Vector3(0.13, 1.186, 0.055), n)

	# A towel on a rail next to it.
	var rail := _st._on_wall(Vector3(r.end.x, 0, 7.72), -PI * 0.5)
	_st._rod(Vector3(-0.24, 1.20, 0.06), Vector3(0.24, 1.20, 0.06), 0.008, chrome, rail)
	for s in [-1.0, 1.0]:
		_st._rod(Vector3(s * 0.235, 1.20, 0.0), Vector3(s * 0.235, 1.20, 0.06), 0.007, chrome, rail)
	var towel := PackedVector2Array([Vector2(0.074, -0.56), Vector2(0.076, -0.05), Vector2(0.072, 0.006), Vector2(0.060, 0.014), Vector2(0.048, 0.006), Vector2(0.044, -0.42)])
	_st._mesh(Shapes.moulding(towel, 0.34), _st._grained(Color("b7764f"), "carpet", 5.0), Vector3(0, 1.20, 0), rail)


## The shower, in the corner behind a curtain that is pulled half aside.
func _build_shower() -> void:
	var r: Rect2 = FloorPlan.ROOMS.bathroom
	var china := _st._mat(Color("dfe0d8"), 0.2)
	var chrome := _st._mat(Color("a4a6a6"), 0.2)
	var white := _st._mat(Color("d5d3c6"), 0.4)
	var tray := Vector3(1.675, 0, 10.425)
	_st._box(Vector3(0.85, 0.10, 0.85), tray + Vector3(0, 0.05, 0), china, null, 0.012)
	_st._box(Vector3(0.75, 0.002, 0.75), tray + Vector3(0, 0.1005, 0), _st._mat(Color("b9bbb2"), 0.3), null, 0.0)
	_st._cylinder(0.035, 0.003, tray + Vector3(0, 0.103, 0), chrome, null, -1.0, 20)
	var post := Vector3(1.25, 2.02, 10.00)
	_st._rod(post, Vector3(r.end.x, 2.02, 10.00), 0.010, chrome)
	_st._rod(post, Vector3(1.25, 2.02, r.end.y), 0.010, chrome)
	_st._ball(0.014, post, chrome, null, 10)
	var cloth := _st._mat(Color("a9bdb4"), 0.5)
	Bedroom.curtain(0.44, 1.84, Vector3(1.88, 1.09, 10.00), 8.0, cloth, _st._here, _st)
	var side := Node3D.new()
	_st._here.add_child(side)
	side.position = Vector3(1.25, 1.09, 10.425)
	side.rotation.y = -PI * 0.5
	Bedroom.curtain(0.83, 1.84, Vector3.ZERO, 9.0, cloth, side, _st)
	var n := _st._on_wall(Vector3(1.72, 0, r.end.y), PI)
	_st._rod(Vector3(0, 1.12, 0.035), Vector3(0, 1.95, 0.035), 0.008, chrome, n)
	_st._rod(Vector3(0, 1.94, 0.035), Vector3(0, 1.97, 0.14), 0.008, chrome, n)
	_st._mesh(Shapes.lathe([[0.012, 0.0], [0.020, 0.012], [0.050, 0.030], [0.050, 0.040], [0.0, 0.040]], 24), chrome, Vector3(0, 1.98, 0.15), n).rotation.x = PI * 0.78
	_st._cylinder(0.022, 0.24, Vector3(0, 1.10, 0.045), chrome, n, -1.0, 18).rotation.z = PI * 0.5
	for s in [-1.0, 1.0]:
		_st._cylinder(0.026, 0.04, Vector3(s * 0.135, 1.10, 0.045), white, n, -1.0, 18).rotation.z = PI * 0.5
	_st._box(Vector3(0.62, 0.014, 0.42), Vector3(1.05, 0.007, 9.70), _st._grained(Color("b7a68a"), "carpet", 5.0), null, 0.005)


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
