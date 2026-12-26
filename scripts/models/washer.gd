class_name Washer
extends RefCounted
## The washing machine: a front loader from 1988, made after the Miele W 723. The report on the real
## one is in reference/props/washer/. Its front is at FRONT from the wall, with room behind it for the hoses.

## In metres. The lettering, the glass of its door and the box on it are on one sheet.
const FRONT := 0.5785  ## From the wall.
const LOW := 0.018     ## The lower edge of the front. Below it is a dark gap.
const DOOR := 0.462    ## The height of the middle of the door.
const PANEL := Vector2(0.1095, 0.753)  ## The middle of the plate with the controls.
## On that plate, in metres from its middle.
const BUTTONS := Vector2(-0.104, -0.013)  ## The middle of the row.
const APART := 0.0174
const LAMP := Vector2(-0.104, 0.036)
const PROGRAMME := Vector2(0.006, 0.0)
const SEQUENCE := Vector2(0.099, 0.0)
const SPIN := Vector2(0.1575, 0.0)
const TURNED := 4      ## Which of SPEEDS is chosen.
const SPEEDS := ["1200", "1100", "1000", "900", "800", "700", "600"]
const PX := 4400.0     ## Pixels to a metre, on the panel.
const SHEET := Vector2i(1620, 984)
const FILM := Rect2(0, 0, 1620, 484)
const GLASS := Rect2(0, 500, 484, 484)
const BOX := Rect2(496, 500, 278, 378)
const BOX_SIDE := Rect2(778, 500, 113, 378)
const NAME := Rect2(940, 500, 300, 80)

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var white := _ws._mat(Color("d5d3c6"), 0.4)
	var enamel := _ws._mat(Color("cbcac0"), 0.4)
	var gap := _ws._mat(Color("1b1d1d"))
	var chrome := _ws._mat(Color("a4a6a6"), 0.2)
	# The lamp is almost straight above the front, so the shadow of anything that sticks out there would be
	# six times as long as it is deep, and ragged. What is on this casts none, and has soft ones painted under it.
	var front := Node3D.new()
	n.add_child(front)
	_ws._moving.append(front)
	var sheet := _ws._drawn(SHEET, _draw_sheet.bind(_ws))
	sheet.roughness = 0.3

	# The cabinet, folded from sheet steel and open in front, with a panel pressed into each side.
	_ws._mesh(Shapes.loft([[0.5905, 0.786, 0.004, 0.566], [0.595, 0.790, 0.006, 0.563], [0.595, 0.790, 0.006, 0.055]], false), enamel, Vector3(0, 0.416, 0), n)
	for s in [-1.0, 1.0]:
		for z in [0.10, 0.50]:
			_ws._cylinder(0.021, 0.012, Vector3(s * 0.245, 0.006, z), gap, n, 0.019, 16)
			_ws._cylinder(0.008, 0.014, Vector3(s * 0.245, 0.017, z), chrome, n, -1.0, 10)
	# The worktop lies on it, over a dark gap. Its edge is only just rounded.
	_ws._box(Vector3(0.570, 0.008, 0.500), Vector3(0, 0.813, 0.315), gap, n, 0.0)
	var lid := []
	for p: Vector2 in Shapes.arc(Vector2(-0.004, -0.004), 0.004, 0.9, 0.0, 4):
		lid.append([0.600 + p.x * 2.0, 0.544 + p.x * 2.0, 0.008 + p.x, 0.850 + p.y])
	_ws._mesh(Shapes.loft(lid + [[0.600, 0.544, 0.008, 0.820], [0.594, 0.538, 0.006, 0.817]], true, true, true), white, Vector3(0, 0, 0.317), n).rotation.x = -PI * 0.5

	# The front, with a round opening. Dark behind it, so that all the seams are.
	_ws._mesh(Shapes.loft([[0.30, 0.30, 0.150, 0.480], [0.40, 0.40, 0.200, 0.5635, 0.0], [0.589, 0.784, 0.004, 0.5640, 0.416 - DOOR]]), gap, Vector3(0, DOOR, 0), n)
	const TALL := 0.703 - LOW
	const MID := LOW + TALL * 0.5 - DOOR
	_ws._mesh(Shapes.loft([[0.382, 0.382, 0.191, 0.5785, 0.0], [0.589, TALL - 0.006, 0.005, 0.5785, MID], [0.595, TALL, 0.007, 0.5755, MID], [0.595, TALL, 0.007, 0.5640, MID]], false, false), enamel, Vector3(0, DOOR, 0), n)
	_ws._box(Vector3(0.5870, 0.0016, 0.001), Vector3(0, 0.6950, FRONT - 0.0002), gap, front, 0.0)  # under the panel
	_ws._mesh(Shapes.turned([[0.1935, 0.5784], [0.1920, 0.5797], [0.1900, 0.5797], [0.1880, 0.5780], [0.1870, 0.5710]], 64), enamel, Vector3(0, DOOR, 0), front).rotation.x = PI * 0.5
	_build_door(n, front, sheet)

	# The flap for the filter, where the coins end up. It is plastic, and has yellowed more than the enamel.
	var flap := Vector3(-0.197, LOW + 0.0805, FRONT)
	_ws._mesh(Shapes.loft([[0.1470, 0.1070, 0.0070, 0.0004], [0.1470, 0.1070, 0.0070, -0.001]], true, false), gap, flap, front)
	_ws._mesh(Shapes.loft([[0.1430, 0.1030, 0.0050, 0.0014], [0.1446, 0.1046, 0.0058, 0.0006], [0.1446, 0.1046, 0.0058, 0.0]], true, false), _ws._mat(Color("d0cbb8"), 0.4), flap, front)

	_build_controls(n, front, sheet)
	_build_pipes(n)
	_build_washing_powder(n, front, sheet)
	_ws._quad(Vector2(0.76, 0.76), Vector3(0, 0.0042, 0.31), _ws._blob, n).rotation.x = -PI * 0.5


## The door: a wide ring around a bowl of glass that reaches into the drum. It has no grip, as a button
## opens it, and the hinge is behind the ring, at the right.
func _build_door(n: Node3D, front: Node3D, sheet: Material) -> void:
	var rubber := _ws._mat(Color("2a2c2d"), 0.4)
	var door := Node3D.new()
	front.add_child(door)
	door.position = Vector3(0, DOOR, FRONT - 0.007)
	var ring := Shapes.turned([[0.1850, -0.004], [0.1855, 0.0050], [0.1845, 0.0095], [0.1820, 0.0118], [0.1797, 0.0116], [0.1785, 0.0100],
		[0.1770, 0.0104], [0.1710, 0.0150], [0.1620, 0.0178], [0.1530, 0.0180], [0.1455, 0.0160], [0.1440, 0.0145],
		[0.1430, 0.0153], [0.1405, 0.0158], [0.1380, 0.0135], [0.1365, 0.0080], [0.1360, -0.004]], 72)
	_mirror(ring)
	_ws._mesh(ring, _ws._mat(Color.WHITE, 0.2), Vector3.ZERO, door).rotation.x = PI * 0.5
	# The gasket shows inside it.
	_ws._mesh(Shapes.turned([[0.1375, -0.004], [0.1355, 0.0010], [0.1325, 0.0020], [0.1300, 0.0005], [0.1285, -0.004], [0.1275, -0.012]], 64), rubber, Vector3.ZERO, door).rotation.x = PI * 0.5
	var bowl := func(p: Vector2) -> Vector3:
		var q := Vector2(p.x - 0.5, 0.5 - p.y) * 2.0
		return Vector3(q.x * 0.1295, q.y * 0.1295, -0.008 - 0.074 * pow(maxf(0.0, 1.0 - q.length_squared()), 0.62))
	_ws._mesh(Shapes.printed(bowl, Vector2i(24, 24), _ws._portion(GLASS, SHEET), true), sheet, Vector3.ZERO, door)
	for y in [-0.030, 0.030]:
		_ws._cylinder(0.0042, 0.026, Vector3(0.1828, y, 0.0030), _ws._mat(Color("a4a6a6"), 0.2), door, -1.0, 10)
	# The shade that the ring throws.
	_shade(Vector3(0, DOOR - 0.010, FRONT + 0.0024), 0.186, 0.020, 0.75, n)


## The ring is polished, but nothing in the station reflects. So it is painted with what it would show:
## a bright room, with something dark at the upper left and the lower right.
func _mirror(ring: Array) -> void:
	var shine := PackedColorArray()
	var normals: PackedVector3Array = ring[Mesh.ARRAY_NORMAL]
	var points: PackedVector3Array = ring[Mesh.ARRAY_VERTEX]
	for i in points.size():
		# It lies on its back here: its top is towards -z.
		var out := Vector2(points[i].x, -points[i].z)
		var lean := Vector2(normals[i].x, -normals[i].z)
		var c := Color("8b9192").lerp(Color("d3d6d3"), smoothstep(-0.7, 0.5, lean.y + lean.dot(out.normalized()) * 0.25))
		var off := minf(absf(angle_difference(out.angle(), 2.50)), absf(angle_difference(out.angle(), -0.80)))
		shine.append(c.lerp(Color("4a5052"), smoothstep(0.30, 0.10, off) * 0.75))
	ring[Mesh.ARRAY_COLOR] = shine


## The panel over the door, in two pieces: the front of the drawer for the powder, and a plate with
## six buttons, a lamp and three dials.
func _build_controls(n: Node3D, front: Node3D, sheet: Material) -> void:
	var white := _ws._mat(Color("d5d3c6"), 0.4)
	var plate := _ws._mat(Color("d5d3c6"), 0.3)
	var gap := _ws._mat(Color("1b1d1d"))
	var chrome := _ws._mat(Color("a4a6a6"), 0.2)
	const Y := PANEL.y
	const Z := 0.584  ## The face of what the two pieces are set in.
	const HIGH := 0.110
	# It reaches forward a little, and so shades the top of the front.
	_ws._mesh(Shapes.loft([[0.586, 0.107, 0.003, Z], [0.591, 0.112, 0.005, Z], [0.595, 0.115, 0.007, Z - 0.004], [0.595, 0.115, 0.007, 0.566], [0.590, 0.110, 0.006, 0.564]], false), white, Vector3(0, Y, 0), n)
	_ws._mesh(Shapes.loft([[0.586, 0.107, 0.003, Z + 0.0004], [0.5905, 0.1123, 0.005, Z + 0.0004]], false, false), gap, Vector3(0, Y, 0), front)
	_ws._box(Vector3(0.006, 0.1115, 0.001), Vector3(-0.0775, Y, Z - 0.003), gap, front, 0.0)  # between them

	# The drawer, with a hollow at its lower edge to reach into, under a lip.
	const HAND := Vector3(0.0, -0.0400, 0.0225)  ## The middle of the hollow, and how high it is.
	var drawer := Vector3(-0.1865, Y, Z + 0.0025)
	_ws._mesh(Shapes.loft([[0.0990, HAND.z, 0.002, -0.0140, HAND.y], [0.0990, HAND.z, 0.002, 0.0005, HAND.y], [0.1005, HAND.z + 0.0015, 0.003, 0.0010, HAND.y],
		[0.2130, HIGH - 0.002, 0.003, 0.0010], [0.2150, HIGH, 0.004, 0.0], [0.2150, HIGH, 0.004, -0.0025]], false, false), plate, drawer, front)
	var rows: Array[PackedVector3Array] = []
	var shades: Array[PackedColorArray] = []
	for row: Array in [[-0.5, -0.0135, "26282a"], [-0.15, -0.0130, "4f5151"], [0.2, -0.0105, "8f8f87"], [0.5, -0.0005, "c4c2b6"]]:
		rows.append(PackedVector3Array([Vector3(-0.0495, row[1], row[0] * HAND.z), Vector3(0.0495, row[1], row[0] * HAND.z)]))
		shades.append(PackedColorArray([Color(row[2]).darkened(0.25), Color(row[2])]))
	_ws._mesh(Shapes.laid(rows, shades), _ws._mat(Color.WHITE, 0.4), drawer + Vector3(0, HAND.y, 0), front).rotation.x = PI * 0.5
	_ws._box(Vector3(0.1010, 0.0050, 0.0060), drawer + Vector3(0, HAND.y + HAND.z * 0.5, 0.0005), plate, front, 0.0015)
	_ws._facing(NAME.size / PX, drawer + Vector3(-0.0400, 0.0280, 0.0018), sheet, NAME, SHEET, front)

	# The plate, and what comes through it.
	var film := Vector3(PANEL.x, Y, Z + 0.0025)
	_ws._mesh(Shapes.loft([[0.3690, HIGH - 0.002, 0.003, 0.0010], [0.3710, HIGH, 0.004, 0.0], [0.3710, HIGH, 0.004, -0.0025]], true, false), plate, film, front)
	film.z += 0.0018
	_ws._facing(FILM.size / PX * 0.998, film, sheet, FILM.grow_individual(-1.6, -0.5, -1.6, -0.5), SHEET, front)
	var button: Array[PackedVector3Array] = []
	for q: Array in [[0.0, 0.0], [0.0001, 0.0034], [0.0010, 0.0049], [0.0025, 0.0056], [0.0045, 0.0059]]:
		var around := PackedVector3Array()
		for p in Shapes.rounded(Vector2(0.0121 - q[0] * 2.0, 0.0237 - q[0] * 2.0), 0.0059 - q[0], 5, 1):
			around.append(Vector3(p.x, q[1], p.y))
		button.append(around)
	for i in 6:
		var at := film + Vector3(BUTTONS.x + (i - 2.5) * APART, BUTTONS.y, 0)
		_ws._mesh(Shapes.loft([[0.0136, 0.0252, 0.0068, 0.0004], [0.0136, 0.0252, 0.0068, -0.001]], true, false), gap, at, front)
		# The one for the door is darker.
		_ws._mesh(Shapes.hull(button), _ws._mat(Color("55585a") if i == 0 else Color("d5d3c6"), 0.4), at, front).rotation.x = PI * 0.5
	var lamp := film + Vector3(LAMP.x, LAMP.y, 0)
	_ws._mesh(Shapes.turned([[0.0044, 0.0], [0.0043, 0.0012], [0.0035, 0.0015]], 20), chrome, lamp, front).rotation.x = PI * 0.5
	_ws._mesh(Shapes.turned([[0.0035, 0.0008], [0.0033, 0.0018], [0.0022, 0.0027], [0.0, 0.0031]], 16), _ws._mat(Color("6b2a1c"), 0.2), lamp, front).rotation.x = PI * 0.5

	# It has finished. The ring in the middle creeps round by itself, to show how far the washing has come.
	for dial: Array in [[PROGRAMME, 0.0255, 0.0], [SPIN, 0.0100, TURNED * PI / 6.0]]:
		var at := film + Vector3(dial[0].x, dial[0].y, 0)
		_build_dial(at, dial[1], dial[2], front)
		_shade(at + Vector3(0.0, -dial[1] * 0.16, 0.0005), dial[1] * 0.98, dial[1] * 0.26, 0.6, n)
	var ring := film + Vector3(SEQUENCE.x, SEQUENCE.y, 0)
	_ws._mesh(Shapes.turned([[0.0260, 0.0], [0.0260, 0.0045], [0.0245, 0.0062], [0.0175, 0.0062], [0.0160, 0.0052], [0.0157, 0.0035]], 48), _ws._mat(Color("4b4e51"), 0.4), ring, front).rotation.x = PI * 0.5
	_ws._mesh(Shapes.turned([[0.0157, 0.0035], [0.0150, 0.0055], [0.0110, 0.0062], [0.0, 0.0065]], 40), white, ring, front).rotation.x = PI * 0.5
	_ws._box(Vector3(0.0016, 0.0068, 0.0008), ring + Vector3(0, 0.0210, 0.0063), _ws._mat(Color("e4e2d4")), front, 0.0)
	_shade(ring + Vector3(0.0, -0.0035, 0.0005), 0.0255, 0.006, 0.6, n)


## A dial you turn by the ridge across it. `aim` is how far it is turned from straight up.
func _build_dial(at: Vector3, r: float, aim: float, parent: Node3D) -> void:
	var pale := _ws._mat(Color("c3c2b8"), 0.4)
	var ink := _ws._mat(Color("2c2e31"), 0.4)
	var dial := Node3D.new()
	parent.add_child(dial)
	dial.position = at
	dial.rotation.z = -aim
	_ws._mesh(Shapes.turned([[r, 0.0], [r, r * 0.17], [r * 0.985, r * 0.21], [r * 0.93, r * 0.23], [r * 0.88, r * 0.30], [r * 0.84, r * 0.32], [r * 0.70, r * 0.30], [0.0, r * 0.28]], 48), pale, Vector3.ZERO, dial).rotation.x = PI * 0.5
	_ws._mesh(Shapes.turned([[r * 1.03, 0.0], [r * 1.03, r * 0.08], [r, r * 0.10]], 48), _ws._mat(Color("a4a6a6"), 0.2), Vector3.ZERO, dial).rotation.x = PI * 0.5
	var tall := r * 1.66
	var deep := r * 0.22 + 0.0095
	_ws._mesh(Shapes.loft([[r * 0.20, tall * 0.94, r * 0.09, deep], [r * 0.30, tall * 0.98, r * 0.14, deep * 0.95], [r * 0.36, tall, r * 0.17, deep * 0.82], [r * 0.46, tall, r * 0.21, r * 0.25]], true, false), pale, Vector3.ZERO, dial)
	_ws._box(Vector3(0.0006 + r * 0.05, r * 0.62, 0.0010), Vector3(0, r * 0.46, deep), ink, dial, 0.0)
	_ws._box(Vector3(0.0006 + r * 0.05, r * 0.12, 0.0010), Vector3(0, r * 0.93, r * 0.235), ink, dial, 0.0)


## A tap for the water and a socket on the wall above it, and a pipe for the waste beside it.
func _build_pipes(n: Node3D) -> void:
	var chrome := _ws._mat(Color("a4a6a6"), 0.2)
	var hose := _ws._mat(Color("7d8080"), 0.4)
	var pipe := _ws._mat(Color("aeada3"), 0.4)
	var dark := _ws._mat(Color("26282b"), 0.4)
	var tap := Vector3(0.045, 1.060, 0.0)
	_ws._mesh(Shapes.turned([[0.027, 0.0], [0.0265, 0.003], [0.022, 0.008], [0.013, 0.012], [0.0105, 0.013], [0.0105, 0.046]], 28), chrome, tap, n).rotation.x = PI * 0.5
	_ws._mesh(Shapes.turned([[0.0100, -0.034], [0.0135, -0.030], [0.0135, 0.010], [0.0120, 0.016], [0.0080, 0.018], [0.0080, 0.026]], 20), chrome, tap + Vector3(0, 0, 0.040), n)
	# The handle has five lobes, with a blue spot for cold.
	var knob := tap + Vector3(0, 0.026, 0.040)
	_ws._mesh(Shapes.turned([[0.0100, 0.0], [0.0150, 0.004], [0.0160, 0.010], [0.0140, 0.015], [0.0, 0.0165]], 20), chrome, knob, n)
	for i in 5:
		var a := i * TAU / 5.0 + 0.3
		_ws._ball(0.0068, knob + Vector3(cos(a) * 0.0155, 0.0080, sin(a) * 0.0155), chrome, n, 10)
	_ws._cylinder(0.0060, 0.0012, knob + Vector3(0, 0.0166, 0), _ws._mat(Color("3a6a9a"), 0.4), n, -1.0, 14)
	# A nut, a sleeve, and the hose down behind the machine.
	_ws._mesh(Shapes.turned([[0.0125, -0.056], [0.0165, -0.053], [0.0165, -0.036], [0.0125, -0.034]], 6, true), chrome, tap + Vector3(0, 0, 0.040), n)
	_ws._mesh(Shapes.turned([[0.0100, -0.080], [0.0115, -0.078], [0.0115, -0.056], [0.0, -0.055]], 14), dark, tap + Vector3(0, 0, 0.040), n)
	_ws._mesh(Shapes.tube([tap + Vector3(0, -0.075, 0.040), tap + Vector3(0.001, -0.130, 0.038), tap + Vector3(0.006, -0.200, 0.027), tap + Vector3(0.016, -0.290, 0.024), tap + Vector3(0.030, -0.420, 0.024)], 0.0085, 5, 10), hose, Vector3.ZERO, n)

	# The cable, with a plug that points down.
	var socket := Vector3(0.205, 1.060, 0.001)
	_ws._socket(socket, n)
	_ws._mesh(Shapes.turned([[0.0180, 0.008], [0.0185, 0.012], [0.0180, 0.030], [0.0140, 0.036], [0.0, 0.037]], 22), pipe, socket, n).rotation.x = PI * 0.5
	_ws._mesh(Shapes.loft([[0.012, 0.012, 0.0055, 0.044], [0.018, 0.018, 0.007, 0.012]]), pipe, socket + Vector3(0, 0, 0.022), n).rotation.x = PI * 0.5
	_ws._mesh(Shapes.tube([socket + Vector3(0, -0.040, 0.022), socket + Vector3(-0.001, -0.075, 0.022), socket + Vector3(-0.012, -0.150, 0.016), socket + Vector3(-0.010, -0.250, 0.012), socket + Vector3(-0.030, -0.400, 0.014)], 0.0038, 5, 7), pipe, Vector3.ZERO, n)

	# The waste: a pipe up from the floor, with the end of the hose hooked over into it.
	var waste := Vector3(-0.338, 0.0, 0.036)
	_ws._mesh(Shapes.turned([[0.030, 0.0], [0.029, 0.004], [0.0205, 0.006], [0.0205, 0.560], [0.0245, 0.562], [0.0245, 0.606], [0.0225, 0.608], [0.0195, 0.606], [0.0190, 0.570], [0.0, 0.568]], 24), pipe, waste, n)
	for y in [0.16, 0.47]:
		_ws._mesh(Shapes.turned([[0.0205, -0.008], [0.0232, -0.007], [0.0232, 0.007], [0.0205, 0.008]], 24), chrome, waste + Vector3(0, y, 0), n)
		_ws._box(Vector3(0.014, 0.014, 0.020), Vector3(waste.x, y, 0.009), chrome, n, 0.001)
	_ws._mesh(Shapes.tube([waste + Vector3(0, 0.58, 0), waste + Vector3(0.0, 0.660, 0), waste + Vector3(0.010, 0.700, 0), waste + Vector3(0.036, 0.715, -0.004), waste + Vector3(0.062, 0.695, -0.008), waste + Vector3(0.075, 0.630, -0.010), waste + Vector3(0.080, 0.420, -0.010)], 0.0115, 6, 12), hose, Vector3.ZERO, n)


## A box of washing powder on top of it, with the scoop and what was found in the filter.
func _build_washing_powder(n: Node3D, front: Node3D, sheet: Material) -> void:
	const TOP := 0.850
	var at := Vector3(-0.185, TOP, 0.140)
	const TURN := 0.24
	var blue := _ws._mat(Color("2f4f7a"), 0.4)
	var chrome := _ws._mat(Color("a4a6a6"), 0.2)
	var box := Node3D.new()
	front.add_child(box)
	box.position = at
	box.rotation.y = TURN
	_ws._box(Vector3(0.150, 0.204, 0.062), Vector3(0, 0.102, 0), blue, box, 0.0015)
	# The lid is folded down again, but not quite shut.
	_ws._box(Vector3(0.1525, 0.0016, 0.0645), Vector3(0, 0.2050, 0.0003), blue, box, 0.0).rotation.x = -0.035
	_ws._facing(Vector2(0.148, 0.201), Vector3(0, 0.1020, 0.0322), sheet, BOX, SHEET, box)
	for s in [-1.0, 1.0]:
		var side := Node3D.new()
		box.add_child(side)
		side.rotation.y = s * PI * 0.5
		_ws._facing(Vector2(0.060, 0.201), Vector3(0, 0.1020, 0.0762), sheet, BOX_SIDE, SHEET, side)
	var under := _ws._mesh(Shapes.halo(Vector2(0.150, 0.062), 0.012, 0.8), _ws._blob, at + Vector3(0, 0.0012, 0), n)
	under.rotation = Vector3(-PI * 0.5, TURN, 0)

	var scoop := Vector3(-0.060, TOP, 0.215)
	var clear := _ws._mat(Color("c3c8c6"), 0.4)
	_ws._mesh(Shapes.turned([[0.0, 0.0], [0.0205, 0.0], [0.0225, 0.002], [0.0265, 0.036], [0.0278, 0.0365], [0.0275, 0.0385], [0.0250, 0.0385], [0.0210, 0.0100]], 28), clear, scoop, n)
	_ws._mesh(Shapes.turned([[0.0212, 0.0115], [0.0120, 0.0135], [0.0, 0.0145]], 24), _ws._mat(Color("dfe0d8")), scoop, n)
	_ws._mesh(Shapes.loft([[0.010, 0.0022, 0.001, 0.066, -0.002], [0.013, 0.0024, 0.001, 0.062, -0.002], [0.011, 0.0024, 0.001, 0.024]]), clear, scoop + Vector3(0, 0.0366, 0), n).rotation.y = 0.9
	for coin: Array in [[Vector2(0.012, 0.196), 0.0105, chrome], [Vector2(0.034, 0.208), 0.0125, chrome], [Vector2(0.030, 0.176), 0.0100, _ws._mat(Color("a98a4a"), 0.3)]]:
		_ws._mesh(Shapes.turned([[coin[1], 0.0], [coin[1], 0.0014], [coin[1] - 0.0008, 0.0019], [coin[1] - 0.0016, 0.0015], [0.0, 0.0015]], 24), coin[2], Vector3(coin[0].x, TOP + 0.0002, coin[0].y), n)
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
	var part := _ws._mesh(arrays, _ws._blob, at, parent)
	if flat:
		part.rotation.x = -PI * 0.5


# --- what is printed on it ---

## The panel has words, in the language of the game, as the real one had in Norway. These are static, as
## the room itself is gone by the time they are called.
static func _draw_sheet(c: Control, st: Workshop) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color("d5d3c6"))
	_draw_film(c)
	_draw_name(c)
	_draw_glass(c)
	_draw_powder(c, st)


## The maker and the model, for the drawer.
static func _draw_name(c: Control) -> void:
	var bold := FontVariation.new()
	bold.base_font = c.get_theme_default_font()
	bold.variation_embolden = 0.7
	bold.spacing_glyph = 4
	c.draw_string(bold, NAME.position + Vector2(20, 42), "VESTRA", HORIZONTAL_ALIGNMENT_LEFT, -1, 44, Color("2f4f7a"))
	c.draw_string(c.get_theme_default_font(), NAME.position + Vector2(21, 68), "Perle", HORIZONTAL_ALIGNMENT_LEFT, -1, 21, Color("34383c"))


static func _draw_film(c: Control) -> void:
	var ink := Color("34383c")
	var font := c.get_theme_default_font()
	var middle := FILM.get_center()
	# In millimetres from `from`, which is in metres from the middle of the plate.
	var at := func(from: Vector2, p: Vector2) -> Vector2:
		return middle + Vector2(from.x + p.x * 0.001, -from.y - p.y * 0.001) * PX
	# Each line of it has its middle (0), its left end (1) or its right end (-1) there. Returns how wide it is, in millimetres.
	var put := func(s: String, from: Vector2, p: Vector2, fs: int, side := 0) -> float:
		var lines := c.tr(s).split("\n")
		var widest := 0.0
		for i in lines.size():
			var w := font.get_string_size(lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			var y := (i - (lines.size() - 1) * 0.5) * fs * 1.05 + fs * 0.36
			c.draw_string(font, (at.call(from, p) + Vector2(w * (side - 1) * 0.5, y)).round(), lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, ink)
			widest = maxf(widest, w)
		return widest / PX * 1000.0
	var line := func(points: Array) -> void:
		var there := PackedVector2Array()
		for p: Vector2 in points:
			there.append(at.call(PROGRAMME, p))
		c.draw_polyline(there, ink, 1.8, true)
	var dot := func(from: Vector2, degrees: float, r: float) -> void:
		c.draw_circle(at.call(from, Vector2.from_angle(PI * 0.5 - deg_to_rad(degrees)) * r), 2.6, ink, true, -1.0, true)

	var labels := ["Door", "Water\nplus", "Rinse\nhold", "Short\nwash", "With\npre-wash", "Gentle\naction"]
	for i in labels.size():
		put.call(labels[i], BUTTONS, Vector2((i - 2.5) * APART * 1000.0, 18.0 if "\n" in c.tr(labels[i]) else 16.2), 17)

	# The big dial has the programmes and their temperatures, with a frame around each group.
	put.call("PROGRAMME SELECTION", PROGRAMME, Vector2(0, 41), 16)
	put.call("Finish", PROGRAMME, Vector2(0, 30.5), 15)
	put.call("°C", PROGRAMME, Vector2(12.5, 33.0), 13)
	for group: Array in [[24, 10.4, "95 80 70 60 50 40 30"], [108, 11, "60 50 40 30"], [163, 12, "60 40 30 cold"], [222, 11, "40 30 cold"]]:
		var steps: PackedStringArray = group[2].split(" ")
		for i in steps.size():
			var a := deg_to_rad(90.0 - group[0] - group[1] * i)
			put.call(steps[i], PROGRAMME, Vector2.from_angle(a) * (30.3 if steps[i] != "cold" else 31.0), 15)
	var wide: float = put.call("COTTONS", PROGRAMME, Vector2(48.0, 36.2), 15, -1)
	line.call([Vector2(8.2, 27.0), Vector2(8.2, 36.2), Vector2(46.5 - wide, 36.2)])
	line.call([Vector2(48.0, 33.5), Vector2(48.0, -2.3), Vector2(28.0, -2.3)])
	wide = put.call("MINIMUM IRON", PROGRAMME, Vector2(48.0, -38.5), 15, -1)
	line.call([Vector2(28.0, -4.8), Vector2(48.0, -4.8), Vector2(48.0, -35.5)])
	line.call([Vector2(46.5 - wide, -38.5), Vector2(14.6, -38.5), Vector2(14.6, -29.0)])
	wide = put.call("DELICATES", PROGRAMME, Vector2(-47.5, -38.5), 15, 1)
	line.call([Vector2(-46.0 + wide, -38.5), Vector2(12.4, -38.5), Vector2(12.4, -30.5)])
	line.call([Vector2(-47.5, -35.5), Vector2(-47.5, -29.0), Vector2(-16.0, -29.0)])
	wide = put.call("WOOLLENS", PROGRAMME, Vector2(-47.5, -25.6), 15, 1)
	line.call([Vector2(-46.0 + wide, -25.6), Vector2(-23.0, -25.6)])
	line.call([Vector2(-47.5, -22.8), Vector2(-47.5, -9.6), Vector2(-28.0, -9.6)])
	# A tub by each shows how high the water stands.
	for tub: Array in [[Vector2(43.5, 30.8), 0.45], [Vector2(43.5, -33.0), 0.45], [Vector2(-42.5, -33.6), 0.8], [Vector2(-42.5, -18.0), 0.8]]:
		var p: Vector2 = at.call(PROGRAMME, tub[0])
		c.draw_polyline(PackedVector2Array([p + Vector2(-13, -8), p + Vector2(-10, 8), p + Vector2(10, 8), p + Vector2(13, -8)]), ink, 2.0, true)
		c.draw_line(p + Vector2(-10, 8 - 14 * tub[1]), p + Vector2(10, 8 - 14 * tub[1]), ink, 1.6, true)
	c.draw_circle(at.call(PROGRAMME, Vector2(-35.5, -18.0)), 8.0, ink, true, -1.0, true)  # a ball of wool
	for turn in [-1.0, 0.0, 1.0]:
		c.draw_line(at.call(PROGRAMME, Vector2(-36.6 + turn * 0.7, -18.8 - turn * 0.7)), at.call(PROGRAMME, Vector2(-34.4 + turn * 0.7, -17.2 - turn * 0.7)), Color("d5d3c6"), 1.3, true)
	for other: Array in [["Starch", 266.0, -1.9], ["Spin", 287.0, 8.0], ["Drain", 311.0, 18.0]]:
		wide = put.call(other[0], PROGRAMME, Vector2(-47.5, other[2]), 15, 1)
		var end := Vector2.from_angle(PI * 0.5 - deg_to_rad(other[1])) * 28.0
		if wide - 46.5 < end.x - 1.0:
			line.call([Vector2(wide - 46.5, other[2]), end])
		dot.call(PROGRAMME, other[1], 28.0)
	put.call("0", PROGRAMME, Vector2(-47.5, 36.2), 15, 1)
	line.call([Vector2(-44.0, 36.2), Vector2(-11.0, 36.2), Vector2(-11.0, 26.5)])
	dot.call(PROGRAMME, 337.0, 28.0)

	put.call("PROGRAMME SEQUENCE", SEQUENCE, Vector2(0, 41), 16)
	for stage: Array in [["Finish", 0.0, Vector2(0, 31.5), 0], ["Pre-wash", 38.0, Vector2(18.5, 25.5), 1], ["Main wash", 140.0, Vector2(18.0, -26.0), 1],
			["Rinses", 220.0, Vector2(-18.0, -26.0), -1], ["Rinse\nhold", 300.0, Vector2(-26.0, 14.0), -1], ["Final spin", 324.0, Vector2(-15.5, 26.5), -1]]:
		put.call(stage[0], SEQUENCE, stage[2], 15, stage[3])
		dot.call(SEQUENCE, stage[1], 28.2)

	put.call("SPIN SPEED\nSELECTOR", SPIN, Vector2(0, 39), 16)
	for i in SPEEDS.size():
		var d := Vector2.from_angle(PI * 0.5 - i * PI / 6.0)
		put.call(SPEEDS[i], SPIN, d * Vector2(17.5, 16.0) + Vector2(0.6 * d.x, 0.0), 14)
		dot.call(SPIN, i * 30.0, 12.2)


## What you see through the glass of the door: the steel drum, with its holes, sinking into the dark.
static func _draw_glass(c: Control) -> void:
	var middle := GLASS.get_center()
	var full := GLASS.size.x * 0.5
	c.draw_rect(GLASS, Color("0a0d0e"))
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
static func _draw_powder(c: Control, st: Workshop) -> void:
	var font := c.get_theme_default_font()
	var bold := FontVariation.new()
	bold.base_font = font
	bold.variation_embolden = 1.0
	var blue := Color("2f4f7a")
	var pale := Color("cfd6d4")
	for r: Rect2 in [BOX, BOX_SIDE]:
		c.draw_rect(r, blue)
		c.draw_rect(Rect2(r.position + Vector2(0, 268), Vector2(r.size.x, 14)), Color("c9a23c"))
		c.draw_rect(Rect2(r.position + Vector2(0, 282), Vector2(r.size.x, r.size.y - 282)), pale)
	var o := BOX.position
	var w := BOX.size.x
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
	var side := BOX_SIDE.position
	for i in 11:
		c.draw_rect(Rect2(side + Vector2(16, 30 + i * 20), Vector2([80, 72, 78, 40, 0, 76, 80, 66, 74, 78, 52][i], 6)), Color("8fa3b4"))
	for i in 3:
		c.draw_rect(Rect2(side + Vector2(16, 304 + i * 20), Vector2(50, 7)), blue)
		c.draw_rect(Rect2(side + Vector2(76, 304 + i * 20), Vector2(20, 7)), blue)
