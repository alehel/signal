class_name ReceiverRack
extends RefCounted
## The rack with the receiver: data acquisition unit, tape drives, patch bay, scope, IF amplifier,
## synthesizer and notch filter. Log books, a carton and a coil of cable lie on top of it.
## Made after the racks at Jodrell Bank, and a real unit for each place: see
## reference/props/receiver_rack/README.md.

const UNIT := 0.04445    ## The height of one unit. All panels are a whole number of them.
const WIDTH := 0.4826    ## Width of the panels: 19 inches.
const TOP := 1.971       ## Where the first unit begins, and
const FACE := 0.295      ## how far forward the panels are.
const BODY := 0.426      ## Width of the instruments that stand out from their panel.
const PX := 2500.0       ## Pixels per metre in the sheet of lettering.
const SHEET := Vector2i(1208, 2668)
const LIT := Vector2i(900, 512)  ## The sheet of things that glow.
const GREY := Color("4a5156")
const PALE := Color("8a9fa1")
## What is in the rack, from the top: how many units down it begins, how many it takes, how many units
## down the sheet its lettering is (or -1), and its colour. What isn't here is left open.
const UNITS := {
	"exhaust": [0, 2, -1, GREY],
	"daq": [2, 4, 0, Color("a9a79b")],
	"drives": [6, 3, 4, GREY],
	"patch": [10, 2, 7, Color("979c9a")],
	"behind the cords": [12, 2, -1, PALE],
	"scope": [14, 3, 9, Color("a5a49c")],
	"amp": [17, 4, 12, Color("a3a6a9")],
	"synth": [22, 4, 16, Color("9fa5a6")],
	"notch": [27, 2, 20, PALE],
	"spare": [31, 5, -1, PALE],
	"filler": [36, 2, -1, GREY],
	"vent": [38, 4, -1, GREY],
}
const LETTERED := 22  ## Units on the sheet. Below them are ODDS.
## Odds and ends on the sheet, in metres from there: a piece of rail, labels, and spines for the log books.
const ODDS := {
	"rail": Rect2(0.0, 0.0, 0.0435, UNIT * 2.0),
	"name": Rect2(0.05, 0.0, 0.17, 0.022),
	"tag": Rect2(0.23, 0.0, 0.045, 0.022),
	"patch": Rect2(0.29, 0.0, 0.066, 0.011),
	"book 1": Rect2(0.05, 0.026, 0.13, 0.024),
	"book 2": Rect2(0.05, 0.054, 0.13, 0.024),
	"tape 1": Rect2(0.23, 0.026, 0.076, 0.010),
	"tape 2": Rect2(0.23, 0.040, 0.076, 0.010),
}
const SCREW_X := 0.2326

# The colours of keys and buttons.
const KEY := Color("cbc9bb")
const DARK := Color("34332f")
const GREEN := Color("4a6338")
const BLUE := Color("5d7f97")
const CREAM := Color("d2c8a4")
const STRIP := Color("3b3a34")  ## Behind the displays.

const DRIVES := [-0.106, 0.046]
const DRIVE_SIZE := Vector2(0.146, 0.0825)
const DRIVE_Y := -0.0125
const DRIVE := Color("b3ae9f")
const JACK_ROWS := [0.0127, -0.0127]
const JACK_STEP := 0.0363
const SCREEN := Vector2(0.134, 0.109)
const SCREEN_X := -0.121
const PLUG_INS := [0.0455, 0.1125, 0.1795]  ## The three places beside the screen. The middle one isn't used.
const PLUG_IN := Vector2(0.0655, 0.126)
const AMP_ROWS := [0.034, -0.030]  ## The two channels of the amplifier.
const AMP_METER := -0.045
const AMP_SLIDERS := [-0.123, 0.040]
const AMP_SOCKETS := [-0.184, 0.115, 0.160]
const NOTCHES := [-0.1395, 0.0, 0.1395]
const NOTCH_SIZE := Vector2(0.1372, 0.0711)
const NOTCH_KNOB := Vector2(-0.034, -0.014)  ## From the middle of each filter, and so is the switch.
const NOTCH_SWITCH := Vector2(0.036, -0.016)
const LAMPS := {"green": "5fe87c", "amber": "ffb04a", "red": "ff5a3c", "off": "1c3322"}

var _needles: Array[Node3D] = []
var _lit: StandardMaterial3D  ## Everything on it that glows.
var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	# Everything printed is on one sheet. What glows (the scope, dials, digits and
	# small lamps) is on another, which isn't shaded.
	var sheet := _ws._drawn(SHEET, _draw_sheet)
	sheet.roughness = 0.5
	var lit := _ws._drawn(LIT, _draw_lit.bind(_ws), false)
	_lit = lit
	_build_cabinet(n, sheet)
	for unit: String in UNITS:
		var u := Node3D.new()
		n.add_child(u)
		u.position = _at(unit, Vector2.ZERO)
		var h := _height(unit)
		if unit != "drives":
			_build_panel(u, UNITS[unit][1], UNITS[unit][3])
		if UNITS[unit][2] >= 0 and unit != "drives":
			_ws._facing(Vector2(WIDTH, h) - Vector2(0.005, 0.005), Vector3(0, 0, 0.0006), sheet, _area(_band(unit), Vector2.ZERO, Vector2(WIDTH, h) - Vector2(0.005, 0.005)), SHEET, u)
		if UNITS[unit][2] >= 0 and not unit in ["patch", "notch", "drives"]:  # its case, seen through the gaps
			_ws._box(Vector3(0.43, h - 0.008, 0.48), Vector3(0, 0, -0.246), _ws._mat(Color("35393b"), 0.5), u, 0.0)
		match unit:
			"daq": _build_daq(u, sheet, lit)
			"drives": _build_drives(u, sheet)
			"patch": _build_patch(u)
			"scope": _build_scope(u, sheet, lit)
			"synth": _build_synth(u, sheet, lit)
			"notch": _build_notch(u, sheet, lit)
			"amp": _build_amp(u, sheet, lit)
			"exhaust", "vent": _build_louvres(u, UNITS[unit][1])
	_ws._facing(ODDS.patch.size, _at("behind the cords", Vector2(-0.180, -0.030), 0.0008), sheet, _odd("patch"), SHEET, n)
	_ws._facing(ODDS.tag.size, _at("filler", Vector2(0.185, 0.0), 0.0008), sheet, _odd("tag"), SHEET, n)
	_build_cords(n)
	_build_top(n, sheet)


## It has lost its power for good.
func go_dark() -> void:
	_lit.albedo_color = Color(0.02, 0.02, 0.02)


## The meters jump with the signal. `level` is how strong it is and `t` the time.
func sway(level: float, t: float, delta: float) -> void:
	for i in _needles.size():
		var aim := lerpf(0.8, -0.6, level * (1.0 - i * 0.25)) + sin(t * (5.0 + i)) * 0.03
		_needles[i].rotation.z = lerpf(_needles[i].rotation.z, aim, minf(1.0, delta * 9.0))


## The case: rounded posts, side panels with louvres, rails full of holes, and castors.
func _build_cabinet(n: Node3D, sheet: Material) -> void:
	var steel := _ws._mat(Color("424a51"), 0.5)
	var side := _ws._mat(Color("394046"), 0.5)
	var dark := _ws._mat(Color("2b3035"), 0.5)
	var hole := _ws._mat(Color("101113"))
	var rail := _odd("rail")
	# The back is a door, with a seam all round.
	_ws._box(Vector3(0.54, 1.87, 0.006), Vector3(0, 1.038, -0.292), hole, n, 0.0)
	_ws._box(Vector3(0.524, 1.855, 0.010), Vector3(0, 1.038, -0.297), side, n, 0.002)
	_ws._box(Vector3(0.022, 0.09, 0.006), Vector3(-0.235, 1.04, -0.303), dark, n, 0.0015)
	for x in [-1.0, 1.0]:
		for z in [-0.293, 0.293]:
			_ws._mesh(Shapes.loft([[0.034, 0.034, 0.008, 1.98], [0.034, 0.034, 0.008, 0.1]], false, false), steel, Vector3(x * 0.283, 0, z), n).rotation.x = -PI * 0.5
		# The side lifts off: a seam all round, two latches, and louvres high and low.
		_ws._box(Vector3(0.012, 1.87, 0.55), Vector3(x * 0.282, 1.038, 0), hole, n, 0.0)
		_ws._box(Vector3(0.014, 1.84, 0.53), Vector3(x * 0.287, 1.04, 0), side, n, 0.003)
		for z in [-0.12, 0.12]:
			for i in 16:
				var louvre := _ws._box(Vector3(0.007, 0.012, 0.19), Vector3(x * 0.2945, (1.6 if i < 8 else 0.18) + (i % 8) * 0.024, z), steel, n, 0.0)
				louvre.rotation.z = x * 0.35
				_ws._box(Vector3(0.001, 0.006, 0.186), Vector3(x * 0.2944, (1.59 if i < 8 else 0.17) + (i % 8) * 0.024, z), hole, n, 0.0)
		for z in [-0.2, 0.2]:
			_ws._box(Vector3(0.004, 0.05, 0.022), Vector3(x * 0.295, 1.04, z), dark, n, 0.0015)
			_ws._box(Vector3(0.004, 0.022, 0.012), Vector3(x * 0.2975, 1.035, z), _ws._mat(Color("b4b8ba"), 0.3), n, 0.0015)
		# The rail the panels are screwed to, two units at a time.
		for i in 21:
			_ws._facing(ODDS.rail.size, Vector3(x * 0.24425, TOP - (i * 2 + 1) * UNIT, FACE - 0.0055), sheet, rail if x > 0.0 else Rect2(rail.end.x, rail.position.y, -rail.size.x, rail.size.y), SHEET, n)
	# The top and the plinth, with a groove where they meet the posts.
	for y in [[1.973, 2.025], [0.05, 0.102]]:
		_ws._mesh(Shapes.loft([[0.588, 0.610, 0.010, y[1]], [0.598, 0.620, 0.013, y[1] - 0.004], [0.601, 0.623, 0.014, y[1] - 0.009], [0.601, 0.623, 0.014, y[0] + 0.004],
			[0.597, 0.619, 0.013, y[0]]]), steel, Vector3.ZERO, n).rotation.x = -PI * 0.5
	_ws._facing(ODDS.name.size, Vector3(-0.18, 1.999, 0.3135), sheet, _odd("name"), SHEET, n)
	for x in [-0.234, 0.234]:
		for z in [-0.24, 0.24]:
			_ws._box(Vector3(0.05, 0.006, 0.05), Vector3(x, 0.048, z), _ws._mat(Color("b4b8ba"), 0.3), n, 0.0)
			for k in [-0.0135, 0.0135]:
				_ws._box(Vector3(0.003, 0.03, 0.026), Vector3(x + k, 0.034, z - 0.004), _ws._mat(Color("b4b8ba"), 0.3), n, 0.0)
			_ws._mesh(Shapes.lathe([[0.0, -0.01], [0.019, -0.01], [0.022, -0.007], [0.022, 0.007], [0.019, 0.01], [0.0, 0.01]], 14), _ws._mat(Workshop.BLACK, 0.4), Vector3(x, 0.022, z - 0.008), n).rotation.z = PI * 0.5


## A blank panel, its face at z = 0, held by a screw in each corner. They fit the holes in the rail.
func _build_panel(u: Node3D, units: int, c: Color) -> void:
	var h := units * UNIT - 0.0008
	_ws._box(Vector3(WIDTH, h, 0.005), Vector3(0, 0, -0.0025), _ws._mat(c, 0.5), u, 0.0008)
	_build_screws(u, units)


func _build_screws(u: Node3D, units: int) -> void:
	for x in [-SCREW_X, SCREW_X]:
		for s in [-1.0, 1.0]:
			_build_screw(Vector3(x, s * (0.0381 if units == 2 else units * UNIT * 0.5 - 0.0381), 0.0006), u)


## A slotted screw.
func _build_screw(at: Vector3, parent: Node3D) -> void:
	_ws._turned([[0.0050, 0.0], [0.0040, 0.0016], [0.0, 0.0022]], at, _ws._mat(Color("b4b8ba"), 0.3), parent, 8)
	_ws._box(Vector3(0.0011, 0.0070, 0.0006), at + Vector3(0, 0, 0.0020), _ws._mat(Color("101113")), parent, 0.0).rotation.z = at.x * 40.0 + at.y * 25.0


func _build_louvres(u: Node3D, units: int) -> void:
	var count := units * 2
	for i in count:
		for x in [-0.108, 0.108]:
			var y := (i - (count - 1) * 0.5) * 0.013
			_ws._box(Vector3(0.18, 0.0055, 0.005), Vector3(x, y, 0.001), _ws._mat(GREY, 0.5), u, 0.0)
			_ws._box(Vector3(0.176, 0.003, 0.001), Vector3(x, y - 0.0042, 0.0005), _ws._mat(Color("101113")), u, 0.0)


## A bar to pull a unit out by, on two round mounts.
func _build_handle(x: float, reach: float, u: Node3D) -> void:
	var chrome := _ws._mat(Color("b4b8ba"), 0.3)
	var points := []
	for s in [-1.0, 1.0]:
		_ws._turned([[0.0075, 0.0], [0.0070, 0.0025], [0.0040, 0.003]], Vector3(x, s * reach, 0.0006), chrome, u, 10)
		var bend := [Vector3(x, s * reach, 0.002), Vector3(x, s * reach, 0.024), Vector3(x, s * (reach - 0.0025), 0.0315), Vector3(x, s * (reach - 0.010), 0.034)]
		if s > 0.0:
			bend.reverse()
		points.append_array(bend)
	_ws._mesh(Shapes.tube(points, 0.0040, 2, 6), chrome, Vector3.ZERO, u)


## An instrument that stands out from its panel. Returns the node for what is on its face.
func _build_body(unit: String, u: Node3D, sheet: Material) -> Node3D:
	var h := _height(unit) - 0.004
	_raise(unit, Vector2.ZERO, Vector2(BODY, h), 0.008, u, sheet, 0.0015)
	return _ws._on(u, Vector3(0, 0, 0.008))


## The computer that samples the signal: a display of two lines, and a keyboard. The cards are at the back.
func _build_daq(u: Node3D, sheet: Material, lit: Material) -> void:
	var f := _build_body("daq", u, sheet)
	_ws._facing(Vector2(0.236, 0.046), Vector3(-0.068, 0.041, 0.0006), lit, Rect2(0, 0, 810, 158), LIT, f)
	_build_keys("daq", f, sheet)


## Two drives for 8 mm cartridges on an open shelf, with cartridges lying on them. The left one is
## writing, and the right one is empty. A drive has one button and two lamps, and says no more.
func _build_drives(u: Node3D, sheet: Material) -> void:
	var steel := _ws._mat(GREY, 0.5)
	var h := _height("drives")
	for x in [-1.0, 1.0]:
		_ws._box(Vector3(0.026, h - 0.0008, 0.005), Vector3(x * 0.2283, 0, -0.0025), steel, u, 0.0008)
	_ws._box(Vector3(0.432, 0.012, 0.004), Vector3(0, -h * 0.5 + 0.0064, -0.002), steel, u, 0.0)
	_ws._box(Vector3(0.432, 0.002, 0.40), Vector3(0, -h * 0.5 + 0.0114, -0.204), steel, u, 0.0)
	_build_screws(u, 3)
	for i in 2:
		var o := Vector2(DRIVES[i], DRIVE_Y)
		_ws._box(Vector3(0.142, 0.079, 0.198), Vector3(o.x, o.y, -0.100), _ws._mat(Color("26282a"), 0.5), u, 0.0)
		_raise("drives", o, DRIVE_SIZE, 0.007, u, sheet, 0.0012)
		_raise("drives", o + Vector2(-0.048, -0.0275), Vector2(0.0095, 0.0095), 0.0030, u, sheet, 0.0010, 0.007)
		if i == 0:
			for k in 2:
				var tiny := _ws._on(u, Vector3(o.x - 0.037, o.y - 0.0255 - k * 0.0045, 0.0066))
				tiny.scale = Vector3(0.30, 0.38, 0.30)
				_ws._led(Vector3.ZERO, [Workshop.GREEN, Workshop.AMBER][k], [TAU, 7.3][k], tiny)
	for i in 2:
		var tape := _ws._on(u, Vector3([-0.118, -0.112][i], 0.0346 + i * 0.0152, -0.045), [0.05, -0.12][i])
		_ws._box(Vector3(0.095, 0.015, 0.0625), Vector3.ZERO, _ws._mat(Color("3a3d40"), 0.4), tape, 0.001)
		_ws._facing(ODDS["tape 1"].size, Vector3(0, 0, 0.0316), sheet, _odd("tape %d" % (i + 1)), SHEET, tape)


## Two rows of sockets in a plain plate.
func _build_patch(u: Node3D) -> void:
	for i in 24:
		_build_socket(_jack(i), u)


static func _jack(i: int) -> Vector3:
	return Vector3((i % 12 - 5.5) * JACK_STEP, JACK_ROWS[i / 12], 0.0006)


func _build_scope(u: Node3D, sheet: Material, lit: Material) -> void:
	var f := _build_body("scope", u, sheet)
	var pale := _ws._mat(Color("b0ab9b"), 0.5)
	# A thick frame stands out around the screen, and keeps the ceiling lights off it.
	_ws._mesh(Shapes.loft([[0.132, 0.107, 0.004, 0.001], [0.140, 0.115, 0.005, 0.016], [0.156, 0.124, 0.008, 0.016], [0.162, 0.127, 0.009, 0.011], [0.162, 0.127, 0.009, 0.0]], false, false),
		pale, Vector3(SCREEN_X, 0, 0), f)
	_ws._facing(SCREEN, Vector3(SCREEN_X, 0, 0.0015), lit, Rect2(0, 160, 430, 350), LIT, f)
	for y in [0.026, 0.005]:
		_build_knob(Vector3(-0.014, y, 0.0006), 0.0058, 0.4, f)
	_build_socket(Vector3(-0.014, -0.0175, 0.0006), f)
	_ws._turned([[0.0048, 0.0], [0.0048, 0.011], [0.0, 0.012]], Vector3(-0.014, -0.040, 0.0006), _ws._mat(KEY, 0.5), f, 10)  # pulled out: it is on
	# The loop with the test signal.
	_ws._mesh(Shapes.tube([Vector3(-0.022, -0.0585, 0.0), Vector3(-0.022, -0.0585, 0.008), Vector3(-0.006, -0.0585, 0.008), Vector3(-0.006, -0.0585, 0.0)], 0.0011, 2, 4),
		_ws._mat(Color("b4b8ba"), 0.3), Vector3.ZERO, f)
	_build_keys("scope", f, sheet)
	# Two channels at the left, and the time base at the right.
	for at: Vector2 in [Vector2(PLUG_INS[0], 0.019), Vector2(PLUG_INS[0], -0.0245), Vector2(PLUG_INS[2], 0.020)]:
		_ws._turned([[0.0092, 0.0], [0.0088, 0.010], [0.0070, 0.0105]], Vector3(at.x, at.y, 0.0006), _ws._mat(Color("55554c"), 0.5), f, 16)
		_ws._turned([[0.0070, 0.010], [0.0066, 0.018], [0.0, 0.0185]], Vector3(at.x, at.y, 0.0006), _ws._mat(Color("8c2a30"), 0.4), f, 14)
	for at: Vector3 in [Vector3(PLUG_INS[0] + 0.024, 0.047, -0.5), Vector3(PLUG_INS[0] + 0.024, -0.050, 0.2), Vector3(PLUG_INS[2] - 0.022, 0.046, -0.4), Vector3(PLUG_INS[2] - 0.022, -0.015, 0.7)]:
		_build_knob(Vector3(at.x, at.y, 0.0006), 0.0056, at.z, f)
	for at: Vector2 in [Vector2(PLUG_INS[0] - 0.025, 0.048), Vector2(PLUG_INS[0] - 0.025, -0.044), Vector2(PLUG_INS[2] - 0.022, -0.0385)]:
		_build_socket(Vector3(at.x, at.y, 0.0006), f)


## The amplifier was made in the observatory's own workshop. Each of its two channels has a meter,
## with an attenuator on either side, and a line on the panel shows the way of the signal.
func _build_amp(u: Node3D, sheet: Material, lit: Material) -> void:
	for x in [-0.211, 0.211]:
		_build_handle(x, 0.045, u)
	_lamp(Vector3(-0.150, 0.075, 0.0006), 0.0028, "red", lit, u)
	for i in 2:
		_build_meter(Vector3(AMP_METER, AMP_ROWS[i], 0.0006), Rect2(440 + i * 230, 330, 220, 117), u, lit)
		for k in 2:
			if i == 1 and k == 1:
				continue  # nothing was put in here
			var at := Vector2(AMP_SLIDERS[k], AMP_ROWS[i])
			_raise("amp", at, Vector2(0.074, 0.055), 0.002, u, sheet, 0.0006)
			_ws._box(Vector3(0.006, 0.013, 0.012), Vector3(at.x + [[-0.006, 0.014], [0.004, 0.0]][i][k], at.y - 0.004, 0.0085), _ws._mat(Workshop.BLACK, 0.4), u, 0.0015)
		for x in AMP_SOCKETS:
			_build_socket(Vector3(x, AMP_ROWS[i], 0.0006), u)


## A needle meter. The needle hangs from a pivot behind the cover at the bottom.
func _build_meter(at: Vector3, face: Rect2, u: Node3D, lit: Material) -> void:
	var black := _ws._mat(Workshop.BLACK, 0.4)
	_ws._facing(Vector2(0.066, 0.0351), at + Vector3(0, 0.0095, 0.0025), lit, face, LIT, u)
	_ws._mesh(Shapes.loft([[0.064, 0.054, 0.002, 0.001], [0.0645, 0.0545, 0.002, 0.010], [0.071, 0.059, 0.003, 0.010], [0.072, 0.060, 0.004, 0.0]], false, false), black, at, u)
	_ws._box(Vector3(0.065, 0.020, 0.010), at + Vector3(0, -0.0180, 0.005), black, u, 0.0)
	_ws._turned([[0.0030, 0.0], [0.0, 0.0010]], at + Vector3(0, -0.0165, 0.0100), _ws._mat(Color("6f7475"), 0.3), u, 10)
	var needle := Node3D.new()
	u.add_child(needle)
	needle.position = at + Vector3(0, -0.0165, 0.0060)
	_ws._rod(Vector3.ZERO, Vector3(0, 0.037, 0), 0.0008, _ws._mat(Color("a01f18")), needle, 0.0004)
	needle.rotation.z = 0.8
	_needles.append(needle)
	_ws._moving.append(needle)


## The local oscillator: the frequency in red digits, many keys, and a knob.
func _build_synth(u: Node3D, sheet: Material, lit: Material) -> void:
	var f := _build_body("synth", u, sheet)
	for x in [-0.2200, 0.2200]:
		_build_handle(x, 0.060, u)
	_ws._facing(Vector2(0.116, 0.020), Vector3(-0.114, 0.060, 0.0006), lit, Rect2(440, 160, 450, 77), LIT, f)
	_ws._facing(Vector2(0.045, 0.020), Vector3(0.150, 0.060, 0.0006), lit, Rect2(440, 245, 174, 77), LIT, f)
	_build_keys("synth", f, sheet)
	_ws._turned([[0.0168, 0.0], [0.0164, 0.012], [0.0150, 0.0135], [0.0, 0.0135]], Vector3(0.140, -0.041, 0.0006), _ws._mat(Color("b9b8ae"), 0.4), f, 24)
	_ws._turned([[0.0042, 0.0], [0.0, 0.0004]], Vector3(0.134, -0.034, 0.0142), _ws._mat(Color("7d7d76"), 0.4), f, 10)  # for a finger
	for y in [0.0216, -0.0056, -0.033, -0.071]:
		_build_socket(Vector3(0.196, y, 0.0006), f)


## Three notches for interference: black boxes, each with a knob, and a switch that was added here.
## The middle one is out, as the hydrogen line is at 70 MHz here.
func _build_notch(u: Node3D, sheet: Material, lit: Material) -> void:
	for i in 3:
		var o := Vector2(NOTCHES[i], 0)
		_raise("notch", o, NOTCH_SIZE, 0.010, u, sheet, 0.0010)
		var f := _ws._on(u, Vector3(o.x, 0, 0.0104))
		_build_knob(Vector3(NOTCH_KNOB.x, NOTCH_KNOB.y, 0), 0.0125, [-0.4, 0.0, 0.8][i], f)
		_toggle(Vector3(NOTCH_SWITCH.x, NOTCH_SWITCH.y, 0), i != 1, false, f)
		_lamp(Vector3(NOTCH_SWITCH.x + 0.017, NOTCH_SWITCH.y, 0), 0.0028, "off" if i == 1 else "green", lit, f)


## Black cords with blue plugs: from the antenna and the oscillator to the mixer, from the notch filter to the
## converter, from the reference to the clock, and from the detector to the scope. The others go in through the gaps.
func _build_cords(n: Node3D) -> void:
	var cords := [[0, 5, 0.060], [2, 16, 0.082], [14, 23, 0.104], [7, 10, 0.045]]
	for i in cords.size():
		var ends: Array[Vector3] = []
		for k in 2:
			ends.append(_at("patch") + _jack(cords[i][k]))
			_build_plug(ends[k], n)
		# Each hangs in its own plane, so that they pass in front of each other.
		_hang(ends[0], ends[1], cords[i][2], 0.047 + i * 0.0085, n)
	var from := _at("patch") + _jack(13)
	var to := _at("scope", Vector2(PLUG_INS[0] - 0.025, 0.048), 0.0086)
	_build_plug(from, n)
	_build_plug(to, n)
	_hang(from, to, 0.030, 0.085, n)
	var black := _ws._mat(Color("1f2123"), 0.4)
	# Where each comes out, how far to the side it goes in, and how far down.
	for c: Array in [[_at("amp", Vector2(AMP_SOCKETS[0], AMP_ROWS[0])), 0.045, 0.150], [_at("amp", Vector2(AMP_SOCKETS[1], AMP_ROWS[0])), -0.030, 0.148], [_at("amp", Vector2(AMP_SOCKETS[2], AMP_ROWS[1])), 0.018, 0.084],
			[_at("synth", Vector2(0.196, -0.071), 0.008), -0.040, 0.046]]:
		var a: Vector3 = c[0]
		var gap := a + Vector3(c[1], -c[2], 0)
		_build_plug(a, n)
		_ws._mesh(Shapes.tube([a + Vector3(0, 0, 0.034), a + Vector3(c[1] * 0.1, -0.008, 0.047), a + Vector3(c[1] * 0.5, -c[2] * 0.5, 0.050), gap + Vector3(0, 0.012, 0.030), gap + Vector3(0, 0, -0.030),
			gap + Vector3(0.02, -0.012, -0.20)], 0.0032, 3, 6), black, Vector3.ZERO, n)
	# A tag on one of them, tied on with a thread.
	var tag := _ws._box(Vector3(0.022, 0.034, 0.0006), _at("amp", Vector2(AMP_SOCKETS[0] + 0.026, -0.048), 0.056), _ws._mat(Workshop.PAPER), n, 0.0)
	tag.rotation = Vector3(0.1, 0.3, 0.25)


## A plug on a socket, with a blue sleeve where the cord goes in.
func _build_plug(at: Vector3, n: Node3D) -> void:
	_ws._turned([[0.0066, 0.004], [0.0070, 0.005], [0.0070, 0.015], [0.0050, 0.017]], at, _ws._mat(Color("b4b8ba"), 0.3), n, 10)
	_ws._turned([[0.0056, 0.0155], [0.0054, 0.030], [0.0036, 0.036]], at, _ws._mat(Color("2c5fa8"), 0.5), n, 10)


## A cord between two sockets, `sag` below them in the middle and `front` forward of them.
func _hang(a: Vector3, b: Vector3, sag: float, front: float, n: Node3D) -> void:
	var start := a + Vector3(0, 0, 0.034)
	var end := b + Vector3(0, 0, 0.034)
	var points := [start]
	for k in [0.03, 0.12, 0.3, 0.5, 0.7, 0.88, 0.97]:
		var p := start.lerp(end, k)
		p.y -= sag * (1.0 - pow(absf(2.0 * k - 1.0), 2.6))
		p.z = lerpf(a.z, b.z, k) + front
		points.append(p)
	points.append(end)
	_ws._mesh(Shapes.tube(points, 0.0032, 3, 6), _ws._mat(Color("1f2123"), 0.4), Vector3.ZERO, n)


## Left on top of the rack: two log books, a loose folder, and a coil of cable.
func _build_top(n: Node3D, sheet: Material) -> void:
	var page := _ws._mat(Workshop.PAPER)
	var y := 2.025
	for i in 2:
		var book := Node3D.new()
		n.add_child(book)
		var thick: float = [0.052, 0.040][i]
		book.position = Vector3([-0.128, -0.113][i], y + thick * 0.5, 0.13)
		book.rotation.y = [0.03, -0.09][i]
		y += thick
		var cover := _ws._mat([Color("2f5a45"), Color("7a2d2a")][i], 0.5)
		var worn := _ws._mat([Color("3c6b54"), Color("8b3a35")][i], 0.5)
		# Boards, a rounded spine towards the room, and pages set in from the edges.
		for s in [-1.0, 1.0]:
			_ws._box(Vector3(0.30, 0.003, 0.215), Vector3(0, s * (thick * 0.5 - 0.0015), 0), cover, book, 0.001)
			_ws._box(Vector3(0.298, 0.0022, 0.003), Vector3(0, s * (thick * 0.5 - 0.004), 0.1115), worn, book, 0.0005)
		_ws._box(Vector3(0.288, thick - 0.007, 0.20), Vector3(0, 0, -0.004), page, book, 0.0)
		_ws._mesh(Shapes.loft([[0.296, thick - 0.012, 0.006, 0.0065], [0.300, thick - 0.004, 0.008, 0.003], [0.300, thick - 0.0005, 0.004, 0.0]], true, false), cover, Vector3(0, 0, 0.106), book)
		for x in [-0.125, -0.060, 0.125]:
			_ws._box(Vector3(0.004, thick - 0.008, 0.001), Vector3(x, 0, 0.1125), worn, book, 0.0004)
		_ws._facing(Vector2(0.13, 0.024), Vector3(0.032, 0, 0.1136), sheet, _odd("book %d" % (i + 1)), SHEET, book)
	# A carton of spares, with the coil leaning on it, tied in two places.
	_ws._box(Vector3(0.150, 0.110, 0.120), Vector3(0.175, 2.080, 0.028), _ws._mat(Color("8d7354")), n, 0.002)
	_ws._box(Vector3(0.040, 0.0006, 0.121), Vector3(0.175, 2.1352, 0.028), _ws._mat(Color("b09a6e"), 0.5), n, 0.0)
	_ws._box(Vector3(0.040, 0.030, 0.0006), Vector3(0.175, 2.1202, 0.0884), _ws._mat(Color("b09a6e"), 0.5), n, 0.0)
	var coil := Node3D.new()
	n.add_child(coil)
	coil.position = Vector3(0.155, 2.107, 0.127)
	coil.rotation = Vector3(0.95, 0.0, 0.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	var points := []
	for i in 5 * 20 + 1:
		var a := i * TAU / 20.0
		var r := 0.088 + sin(i * 0.36) * 0.005 + rng.randf_range(-0.0004, 0.0004)
		points.append(Vector3(cos(a) * r, -0.013 + i / 100.0 * 0.026 + sin(i * 0.27) * 0.004, sin(a) * r))
	points.append_array([Vector3(0.092, 0.013, 0.026), Vector3(0.101, 0.012, 0.050), Vector3(0.114, 0.008, 0.068)])
	_ws._mesh(Shapes.tube(points, 0.0040, 1, 6), _ws._mat(Color("2c2e31"), 0.4), Vector3.ZERO, coil)
	for a in [0.9, 3.8]:
		var tie := _ws._box(Vector3(0.026, 0.040, 0.011), Vector3(cos(a) * 0.088, 0, sin(a) * 0.088), _ws._mat(Color("d8d4c4"), 0.5), coil, 0.005)
		tie.rotation.y = -a


# --- small parts ---

## Where a place on a unit is in the rack.
static func _at(unit: String, at := Vector2.ZERO, front := 0.0) -> Vector3:
	return Vector3(at.x, TOP - (UNITS[unit][0] + UNITS[unit][1] * 0.5) * UNIT + at.y, FACE + front)


static func _height(unit: String) -> float:
	return UNITS[unit][1] * UNIT


## Part of a unit's face that stands out by `high`, from `base`: it carries what is printed there, and its
## sides lean in by `lean`, in the colour along its edge.
func _raise(unit: String, at: Vector2, dims: Vector2, high: float, u: Node3D, sheet: Material, lean: float, base := 0.0) -> void:
	var o := _band(unit)
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	var foot := dims * 0.5
	var face := foot - Vector2(lean, lean)
	var turns := [Vector2(-1, 1), Vector2(1, 1), Vector2(1, -1), Vector2(-1, -1)]
	for i in 5:
		var corners := []
		var normal := Vector3.BACK
		if i == 4:
			for t: Vector2 in turns:
				corners.append(Vector3(face.x * t.x, face.y * t.y, high))
		else:
			var a: Vector2 = turns[i]
			var b: Vector2 = turns[(i + 1) % 4]
			corners = [Vector3(foot.x * a.x, foot.y * a.y, 0), Vector3(foot.x * b.x, foot.y * b.y, 0), Vector3(face.x * b.x, face.y * b.y, high), Vector3(face.x * a.x, face.y * a.y, high)]
			var out := (a + b) * 0.5
			normal = Vector3(out.x * high, out.y * high, lean).normalized()
		for k in 4:
			var p: Vector3 = corners[k]
			verts.append(p)
			normals.append(normal)
			var on := Vector2(clampf(p.x, -face.x, face.x), clampf(p.y, -face.y, face.y)) + at
			uvs.append((o + Vector2(on.x, -on.y) * PX) / Vector2(SHEET))
		for k in [0, 1, 2, 0, 2, 3]:
			indices.append(i * 4 + k)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = indices
	_ws._mesh(arrays, sheet, Vector3(at.x, at.y, base), u)


func _build_keys(unit: String, f: Node3D, sheet: Material) -> void:
	for key: Array in _keys(unit):
		_raise(unit, key[0], key[1], 0.0045, f, sheet, 0.0010, 0.0006)


## The keys of a unit: where each is from the middle of it, its size, its colour, and what it says.
static func _keys(unit: String) -> Array:
	var keys := []
	match unit:
		"daq":
			var small := Vector2(0.0120, 0.0090)
			for i in 8:
				keys.append([Vector2([-0.175, -0.1385, -0.102, -0.065, -0.029, 0.0073, 0.025, 0.0437][i], 0.0065), small, DARK if i == 0 else KEY, ["SEL", "f1", "f2", "f3", "f4", "f5", "MORE", "PREV"][i]])
			for i in 12:
				keys.append([Vector2([0.089, 0.108, 0.130][i % 3], 0.0534 - i / 3 * 0.0154), small, KEY, ["CLR", "RCL", "RUN", "DEL", "RCL", "WAIT", "^", "v", "CONT", "<", ">", "STOP"][i]])
			for row in 4:
				var letters: String = ["~1234567890-=", "`QWERTYUIOP[]\\", "`ASDFGHJKL;'``", "ZXCVBNM,./"][row]
				for i in letters.length():
					var s := letters[i]
					keys.append([Vector2(-0.1556 + (i + (2 if row == 3 else 0)) * 0.0181, -0.0130 - row * 0.0143), small, KEY, "" if s == "`" else s])
			keys.append([Vector2(0.0797, -0.0130), small, KEY, "BACK"])
			for i in 2:
				keys.append([Vector2(0.0978, -0.0130 - i * 0.0143), small, GREEN, ["CLR", "RST"][i]])
			keys.append([Vector2(-0.1465, -0.0559), Vector2(0.030, 0.0090), KEY, "SHIFT"])
			keys.append([Vector2(0.0705, -0.0559), Vector2(0.030, 0.0090), DARK, "RETURN"])
			keys.append([Vector2(-0.037, -0.0700), Vector2(0.046, 0.0080), KEY, ""])
			keys.append([Vector2(-0.174, -0.0700), Vector2(0.013, 0.0085), Color("dad7c8"), ""])
		"scope":
			var button := Vector2(0.0086, 0.0098)
			var x: float = PLUG_INS[0]
			keys.append([Vector2(x, 0.051), button, CREAM, "ON"])
			for i in 4:
				keys.append([Vector2(x - 0.0265, [0.023, 0.0125, -0.0080, -0.0185][i]), button, CREAM, ["AC", "GND"][i % 2]])
			for i in 5:
				keys.append([Vector2(x + 0.0265, 0.0230 - i * 0.0106), button, CREAM, ["CH1", "CH2", "ADD", "CH1", "CH2"][i]])
			keys.append([Vector2(x, -0.052), button, CREAM, "INV"])
			x = PLUG_INS[2]
			keys.append([Vector2(x, 0.050), button, CREAM, "CHOP"])
			keys.append([Vector2(x + 0.0255, 0.024), button, CREAM, "MAG"])
			for i in 4:
				keys.append([Vector2(x + 0.005, -0.0160 - i * 0.0106), button, CREAM, ["LEFT", "RIGHT", "LINE", "EXT"][i]])
			for i in 5:
				keys.append([Vector2(x + 0.0255, -0.0054 - i * 0.0106), button, CREAM, ["AUTO", "AC", "+", "SINGL", "RESET"][i]])
		"synth":
			var small := Vector2(0.0092, 0.0092)
			var mid := Vector2(0.0145, 0.0105)
			var big := Vector2(0.0150, 0.0142)
			var wide := Vector2(0.0350, 0.0142)
			for i in 3:
				keys.append([Vector2(-0.196, 0.0165 - i * 0.0290), big, DARK, ["START", "STOP", "SPAN"][i]])
			for i in 10:
				keys.append([Vector2(-0.1675 + i % 2 * 0.0185, 0.0164 - i / 2 * 0.0145), small, KEY, ""])
			for i in 4:
				keys.append([Vector2(-0.119, 0.0164 - i * 0.0194), mid, KEY, ["OFF", "AUTO", "MAN", "SGL"][i]])
			for i in 6:
				keys.append([Vector2(-0.1587 + i % 3 * 0.0197, -0.0625 - i / 3 * 0.0130), small, KEY, ["1", "2", "3", "4", "5", ""][i]])
			keys.append([Vector2(-0.197, -0.0690), Vector2(0.0125, 0.0100), Color("dad7c8"), ""])
			for i in 8:
				keys.append([Vector2(-0.0880 + i % 2 * 0.0146, [0.0225, -0.0085, -0.0277, -0.0465][i / 2]), small, BLUE if i == 0 else KEY, ""])
			for i in 6:
				keys.append([[Vector2(-0.040, 0.001), Vector2(-0.050, -0.0190), Vector2(-0.030, -0.0190), Vector2(-0.050, -0.0380), Vector2(-0.030, -0.0380), Vector2(-0.040, -0.0570)][i], wide if i in [0, 5] else big, DARK,
					["FREQ", "MOD", "PM", "AM", "FM", "AMPL"][i]])
			keys.append([Vector2(-0.005, -0.0277), Vector2(0.0150, 0.0300), KEY, ""])
			keys.append([Vector2(-0.005, -0.0577), mid, KEY, "OFF"])
			for i in 3:
				keys.append([Vector2(0.020 + i * 0.0197, 0.0240), mid, KEY, ["STO", "RCL", "SEQ"][i]])
			for i in 12:
				keys.append([Vector2(0.020 + i % 3 * 0.0197, 0.001 - i / 3 * 0.0192), big, KEY, "7894561230.<"[i]])
			for i in 4:
				keys.append([Vector2(0.0836, 0.001 - i * 0.0192), mid, KEY, ["GHz", "MHz", "kHz", "Hz"][i]])
			for i in 2:
				keys.append([Vector2(0.119 + i * 0.035, 0.0014), Vector2(0.0310, 0.0142), KEY, ["v", "^"][i]])
				keys.append([Vector2(0.112 + i * 0.055, -0.0180), small, KEY, ""])
			keys.append([Vector2(0.111, -0.0600), small, KEY, ""])
	return keys


## A small round lamp that doesn't blink. It takes its colour from a spot on the
## glowing sheet, so that all of them are drawn together.
func _lamp(at: Vector3, r: float, kind: String, lit: Material, parent: Node3D) -> void:
	_ws._turned([[r * 1.6, 0.0], [r * 1.5, r * 0.5], [r, r * 0.6]], at, _ws._mat(Color("b4b8ba"), 0.3), parent, 14)
	var dome := Shapes.lathe([[r, 0.0], [r * 0.95, r * 0.7], [r * 0.6, r * 1.15], [0.0, r * 1.3]], 12)
	var uvs := PackedVector2Array()
	uvs.resize((dome[Mesh.ARRAY_VERTEX] as PackedVector3Array).size())
	uvs.fill((Vector2(480, 460) + Vector2(LAMPS.keys().find(kind) * 30, 0) + Vector2(10, 10)) / Vector2(LIT))
	dome[Mesh.ARRAY_TEX_UV] = uvs
	_ws._mesh(dome, lit, at, parent).rotation.x = PI * 0.5


## A lever switch, up or down. Fingers can't knock one between guards.
func _toggle(at: Vector3, up: bool, guarded: bool, parent: Node3D) -> void:
	var chrome := _ws._mat(Color("b4b8ba"), 0.3)
	var tip := at + Vector3(0, 0.0085 if up else -0.0085, 0.023)
	_ws._turned([[0.0070, 0.0], [0.0070, 0.0025], [0.0052, 0.0030], [0.0048, 0.0065], [0.0030, 0.0070]], at, chrome, parent, 12)
	_ws._rod(at + Vector3(0, 0, 0.005), tip, 0.0018, chrome, parent, 0.0030)
	_ws._ball(0.0031, tip, chrome, parent, 8)
	if guarded:
		for x in [-0.0125, 0.0125]:
			_ws._box(Vector3(0.0022, 0.032, 0.022), at + Vector3(x, 0, 0.011), _ws._mat(Color("8f3128"), 0.5), parent, 0.001)


## A coaxial socket.
func _build_socket(at: Vector3, parent: Node3D) -> void:
	_ws._turned([[0.0078, 0.0], [0.0076, 0.0018], [0.0050, 0.0022], [0.0048, 0.0100], [0.0037, 0.0100]], at, _ws._mat(Color("b4b8ba"), 0.3), parent, 10)
	_ws._turned([[0.0038, 0.0075], [0.0010, 0.0075]], at, _ws._mat(Color("c9c5b5"), 0.5), parent, 8)
	_ws._turned([[0.0011, 0.0076], [0.0, 0.0076]], at, _ws._mat(Color("101113")), parent, 6)


## A knob with a white mark, turned `aim` from straight up.
func _build_knob(at: Vector3, r: float, aim: float, parent: Node3D) -> void:
	_ws._turned([[r * 1.12, 0.0], [r, 0.003], [r * 0.94, r * 0.7 + 0.005], [r * 0.84, r * 0.7 + 0.006], [0.0, r * 0.7 + 0.006]], at, _ws._mat(Color("232527"), 0.4), parent, 16)
	var out := Vector3(sin(aim), cos(aim), 0)
	_ws._box(Vector3(0.0014, r * 0.6, 0.0006), at + out * r * 0.55 + Vector3(0, 0, r * 0.7 + 0.0061), _ws._mat(Color("e4e2d4")), parent, 0.0).rotation.z = -aim


# --- what is printed on it, and what glows ---

## Everything printed on the rack. Each unit has a band across the sheet, where
## places are given in metres from the middle of the unit, just as for its parts.
static func _draw_sheet(c: Control) -> void:
	var ink := Color("23292a")
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color("9da19f"))
	for unit: String in UNITS:
		if UNITS[unit][2] >= 0:
			c.draw_rect(Rect2(0, UNITS[unit][2] * UNIT * PX, c.size.x, _height(unit) * PX), UNITS[unit][3])
	_draw_daq_panel(c, ink)
	_draw_drives(c)
	_draw_patch(c, ink)
	_draw_scope_panel(c, ink)
	_draw_amp(c, ink)
	_draw_synth(c, ink)
	_draw_notch(c)
	for unit in ["daq", "scope", "synth"]:
		for key: Array in _keys(unit):
			var o := _band(unit)
			c.draw_rect(_area(o, key[0], key[1] + Vector2(0.0012, 0.0012)), Color("191a1a"))
			c.draw_rect(_area(o, key[0], key[1]), key[2])
			var dark: bool = (key[2] as Color).get_luminance() < 0.3
			_print(c, o, key[3], key[0], minf(0.0062, key[1].x * 1.12 / maxf(1.0, (key[3] as String).length())), Color("d6d4c8") if dark else ink)
	_draw_odds(c)


static func _draw_odds(c: Control) -> void:
	# The rail at the right: three holes to each unit, not quite evenly spaced. The left one is its mirror image.
	var rail := _odd("rail")
	c.draw_rect(rail.grow(2.0), Color("5a636a"))
	for unit in 2:
		for y in [0.00635, 0.02223, 0.0381]:
			var at := rail.position + Vector2(SCREW_X - 0.2225, unit * UNIT + y) * PX
			c.draw_rect(Rect2(at - Vector2(13, 13), Vector2(26, 26)), Color("353c42"))
			c.draw_rect(Rect2(at - Vector2(11, 11), Vector2(22, 22)), Color("0d0e0f"))
	c.draw_rect(_odd("name"), Color("23282c"))
	c.draw_rect(_odd("name").grow(-5.0), Color("8b9396"), false, 2.0)
	_print(c, _odd("name").get_center(), "21 cm LINE RECEIVER", Vector2.ZERO, 0.0125, Color("d8dad4"))
	var pen := Color("35322a")
	c.draw_rect(_odd("tag"), Color("dcdac8"))
	_print(c, _odd("tag").get_center(), "R.R.O.", Vector2(0, 0.004), 0.0095, pen)
	_print(c, _odd("tag").get_center(), "No. 0231", Vector2(0, -0.0055), 0.0068, pen)
	c.draw_rect(_odd("patch"), Color("1d1f20"))
	_print(c, _odd("patch").get_center(), "SIGNAL PATCH", Vector2.ZERO, 0.0085, Color("d8dad4"))
	for i in 2:
		c.draw_rect(_odd("book %d" % (i + 1)).grow(3.0), Workshop.PAPER)
		_print(c, _odd("book %d" % (i + 1)).get_center(), ["R.R.O.  SKY LOG  1994", "R.R.O.  RECEIVER"][i], Vector2.ZERO, 0.012, pen)
		c.draw_rect(_odd("tape %d" % (i + 1)), Workshop.PAPER)
		_print(c, _odd("tape %d" % (i + 1)).get_center(), ["CLEANING", "SPARE"][i], Vector2.ZERO, 0.0080, Workshop.PEN)


static func _draw_daq_panel(c: Control, ink: Color) -> void:
	var o := _band("daq")
	var white := Color("cfcdc2")
	c.draw_rect(_area(o, Vector2(-0.026, 0.0385), Vector2(0.348, 0.083)), STRIP)
	c.draw_rect(_area(o, Vector2(-0.068, 0.041), Vector2(0.241, 0.051)), Color("1b1b19"))
	_print(c, o, "KESTREL 2400", Vector2(-0.166, 0.0725), 0.0080, white)
	_print(c, o, "DATA ACQUISITION", Vector2(-0.098, 0.0725), 0.0064, white)
	for g: Array in [["EDIT", 0.0985, 0.035], ["BASIC", 0.130, 0.017]]:
		c.draw_rect(_area(o, Vector2(g[1], 0.0310), Vector2(g[2], 0.0625)), white.darkened(0.35), false, 1.5)
		_print(c, o, g[0], Vector2(g[1], 0.0675), 0.0056, white)
	# The place for a disk drive, with a blank in it.
	c.draw_rect(_area(o, Vector2(0.176, 0), Vector2(0.063, 0.160)), Color("978f82"))
	c.draw_rect(_area(o, Vector2(0.171, 0.0), Vector2(0.038, 0.100)), Color("7b7468"))
	c.draw_rect(_area(o, Vector2(0.171, -0.0008), Vector2(0.0365, 0.0980)), Color("918a7d"))
	_print(c, o, "POWER", Vector2(-0.174, -0.0612), 0.0050, ink)


static func _draw_drives(c: Control) -> void:
	var o := _band("drives")
	for i in 2:
		var at := Vector2(DRIVES[i], DRIVE_Y)
		c.draw_rect(_area(o, at, DRIVE_SIZE), DRIVE)
		# The door, which tips out from its lower edge, and a window to see the cartridge through.
		c.draw_rect(_area(o, at + Vector2(0, 0.0100), Vector2(0.1290, 0.0540)), Color("34332f"))
		c.draw_rect(_area(o, at + Vector2(0, 0.0095), Vector2(0.1278, 0.0530)), DRIVE.darkened(0.06))
		c.draw_rect(_area(o, at + Vector2(0, -0.0190), Vector2(0.1290, 0.0045)), DRIVE.darkened(0.22))
		var glass := at + Vector2(-0.009, 0.0120)
		c.draw_rect(_area(o, glass, Vector2(0.0740, 0.0240)), Color("5c5a54"))
		c.draw_rect(_area(o, glass, Vector2(0.0720, 0.0220)), Color("17191b"))
		if i == 0:  # a cartridge, with its label
			c.draw_rect(_area(o, glass + Vector2(0, -0.0020), Vector2(0.0690, 0.0130)), Color("2e3134"))
			c.draw_rect(_area(o, glass + Vector2(-0.004, -0.0010), Vector2(0.0500, 0.0070)), Color("77776f"))
		c.draw_colored_polygon(PackedVector2Array([_area(o, glass + Vector2(-0.030, 0.011), Vector2.ZERO).position, _area(o, glass + Vector2(-0.012, 0.011), Vector2.ZERO).position,
			_area(o, glass + Vector2(-0.024, -0.011), Vector2.ZERO).position, _area(o, glass + Vector2(-0.036, -0.011), Vector2.ZERO).position]), Color(1, 1, 1, 0.07))
		var button := at + Vector2(-0.048, -0.0275)
		c.draw_rect(_area(o, button, Vector2(0.0103, 0.0103)), Color("4d4b44"))
		c.draw_rect(_area(o, button, Vector2(0.0095, 0.0095)), DRIVE.lightened(0.15))
		for k in 2:
			c.draw_circle(_area(o, at + Vector2(-0.037, -0.0255 - k * 0.0045), Vector2.ZERO).position, 0.0014 * PX, Color("24261f"))
		_print(c, o, "MAGNAR", at + Vector2(0.050, -0.0310), 0.0062, Color("4d4b44"))


## The patch bay: strips of paper behind clear plastic, over and under the sockets they name.
static func _draw_patch(c: Control, ink: Color) -> void:
	var o := _band("patch")
	for row in 2:
		var y: float = [0.0320, -0.0320][row]
		c.draw_rect(_area(o, Vector2(0, y), Vector2(0.4400, 0.0150)), Color("5f6464"))
		c.draw_rect(_area(o, Vector2(0, y), Vector2(0.4385, 0.0135)), Workshop.PAPER)
		for i in 12:
			var x := _jack(i).x
			_print(c, o, str(row * 12 + i + 1), Vector2(x, y - [0.0040, -0.0040][row]), 0.0050, ink)
			_print(c, o, [["LNA A", "LNA B", "LO", "NOISE", "CAL", "MIX A", "MIX B", "NOTCH", "IF 1", "IF 2", "ADC 1", "ADC 2"],
				["TEST", "DET 1", "10 MHz", "DET 2", "A LO", "B LO", "ADC 3", "ADC 4", "SCOPE", "AUX", "SPKR", "CLOCK"]][row][i], Vector2(x, y + [0.0014, -0.0014][row]), 0.0080, Workshop.PEN)
			if i:
				_rule(c, o, Vector2(x - JACK_STEP * 0.5, y - 0.0065), Vector2(x - JACK_STEP * 0.5, y + 0.0065), Color("a5a28f"))


static func _draw_scope_panel(c: Control, ink: Color) -> void:
	var o := _band("scope")
	_rule(c, o, Vector2(0.0095, 0.064), Vector2(0.0095, -0.064), Color("4b4a44"))
	_print(c, o, "OSCILLOSCOPE", Vector2(-0.014, 0.0560), 0.0058, ink)
	for i in 4:
		_print(c, o, ["INTENSITY", "FOCUS", "EXT INPUT", "POWER"][i], Vector2(-0.014, [0.0385, 0.0165, -0.0065, -0.0310][i]), 0.0052, ink)
	c.draw_rect(_area(o, Vector2(-0.014, -0.0575), Vector2(0.030, 0.0080)), Color("26272a"))
	_print(c, o, "CALIBRATOR", Vector2(-0.014, -0.0505), 0.0048, ink)
	for i in 3:
		c.draw_rect(_area(o, Vector2(PLUG_INS[i], 0), PLUG_IN), Color("6d6f64"))
		c.draw_rect(_area(o, Vector2(PLUG_INS[i], 0), PLUG_IN - Vector2(0.0018, 0.0018)), Color("b1b0a9"))
	# Two channels.
	var x: float = PLUG_INS[0]
	c.draw_rect(_area(o, Vector2(x, 0.052), Vector2(0.021, 0.0135)), Color("8f9aa3"))
	c.draw_rect(_area(o, Vector2(x + 0.0265, 0.0125), Vector2(0.0106, 0.034)), Color("8f9aa3"))
	c.draw_rect(_area(o, Vector2(x + 0.0265, -0.0145), Vector2(0.0106, 0.0215)), Color("929d8a"))
	for i in 2:
		var y: float = [0.019, -0.0245][i]
		_dial(c, o, Vector2(x, y), 0.0185, Color("1c1f26"), Color("8b8d90"), ["5", "2", "1", ".5", ".2", ".1", "50", "20", "10", "5", "2", "1"], 3)
		_print(c, o, "CH %d  VOLTS/DIV" % (i + 1), Vector2(x, y + 0.0212), 0.0046, ink)
	_print(c, o, "DUAL TRACE AMPL", Vector2(x + 0.004, -0.0597), 0.0046, ink)
	# The time base. Half a second to a square.
	x = PLUG_INS[2]
	c.draw_rect(_area(o, Vector2(x, 0.051), Vector2(0.022, 0.0135)), Color("8f9aa3"))
	c.draw_rect(_area(o, Vector2(x, -0.0275), Vector2(0.0635, 0.0525)), Color("98a493"))
	_dial(c, o, Vector2(x, 0.020), 0.0190, Color("bdbcb4"), ink, ["2", "1", ".5", ".2", ".1", "50", "20", "10", "5", "2", "1", ".5", ".2", ".1", "50", "20", "10", "5"], 2)
	_print(c, o, "SECONDS/DIV", Vector2(x, 0.0420), 0.0050, ink)
	_print(c, o, "TRIGGERING", Vector2(x - 0.010, -0.0035), 0.0050, ink)
	_print(c, o, "LEVEL", Vector2(x - 0.022, -0.0245), 0.0046, ink)
	_print(c, o, "TIME BASE", Vector2(x - 0.010, -0.0597), 0.0046, ink)


## A round scale that turns with its knob. The value in use is at the top, and is lit.
static func _dial(c: Control, o: Vector2, at: Vector2, r: float, face: Color, ink: Color, values: Array, now: int) -> void:
	var mid := o + Vector2(at.x, -at.y) * PX
	c.draw_circle(mid, r * PX, face, true, -1.0, true)
	c.draw_circle(mid, r * PX, Color("4b4a44"), false, 2.0, true)
	c.draw_rect(_area(o, at + Vector2(0, r - 0.0038), Vector2(0.0056, 0.0062)), Color("ffcf7a"))
	for i in values.size():
		var d := Vector2.UP.rotated((i - now) * TAU / (values.size() + 2.0))
		_print(c, o, values[i], at + Vector2(d.x, -d.y) * (r - 0.0040), 0.0056, Color("231a0c") if i == now else ink)


static func _draw_amp(c: Control, ink: Color) -> void:
	var o := _band("amp")
	_print(c, o, "DUAL CHANNEL I.F. AMPLIFIER", Vector2(-0.045, 0.0765), 0.0090, ink)
	_rule(c, o, Vector2(-0.108, 0.0705), Vector2(0.018, 0.0705), ink)
	for i in 3:
		_print(c, o, ["INPUT", "OUTPUT", "DETECTOR"][i], Vector2(AMP_SOCKETS[i], 0.0530), 0.0062, ink)
	for i in 2:
		var y: float = AMP_ROWS[i]
		# The way of the signal, which passes behind the meter and the attenuators.
		_rule(c, o, Vector2(AMP_SOCKETS[0], y), Vector2(AMP_SOCKETS[2], y), ink)
		_print(c, o, "AB"[i], Vector2(AMP_SOCKETS[0], y - 0.0150), 0.0085, ink)
		var tip := o + Vector2(0.090, -y) * PX
		c.draw_colored_polygon(PackedVector2Array([tip + Vector2(0, -10), tip + Vector2(18, 0), tip + Vector2(0, 10)]), ink)
		c.draw_rect(_area(o, Vector2(0.1375, y), Vector2(0.007, 0.007)), UNITS.amp[3])
		c.draw_rect(_area(o, Vector2(0.1375, y), Vector2(0.007, 0.007)), ink, false, 1.6)
		for k in 2:
			var at := Vector2(AMP_SLIDERS[k], y)
			if i == 1 and k == 1:  # a hole that nothing was put in
				c.draw_rect(_area(o, at, Vector2(0.0740, 0.0550)), Color("6d7072"))
				c.draw_rect(_area(o, at, Vector2(0.0720, 0.0530)), Color("121314"))
				continue
			c.draw_rect(_area(o, at, Vector2(0.0740, 0.0550)), Color("b0b2b2"))
			_print(c, o, ["ATTENUATOR", "GAIN"][k], at + Vector2(0, 0.0205), 0.0060, ink)
			c.draw_rect(_area(o, at + Vector2(0, -0.004), Vector2(0.058, 0.0030)), Color("151617"))
			for m in 7:
				var x := (m - 3) * 0.009
				_rule(c, o, at + Vector2(x, 0.0060), at + Vector2(x, 0.0085 if m % 2 else 0.0100), ink)
				if m % 2 == 0:
					_print(c, o, str(m * 5), at + Vector2(x, 0.0135), 0.0052, ink)
			_print(c, o, "dB", at + Vector2(0, -0.0200), 0.0056, ink)
	_print(c, o, "70 MHz   100 dB", Vector2(-0.045, -0.0700), 0.0075, ink)
	c.draw_rect(_area(o, Vector2(0.138, -0.0700), Vector2(0.070, 0.0110)), Workshop.PAPER)
	_print(c, o, "CALIBRATED  12 SEP 94", Vector2(0.138, -0.0700), 0.0060, Workshop.PEN)


static func _draw_synth(c: Control, ink: Color) -> void:
	var o := _band("synth")
	var white := Color("cfcdc2")
	c.draw_rect(_area(o, Vector2(0, 0.0640), Vector2(BODY, 0.0440)), Color("201f1d"))
	_print(c, o, "KESTREL 860", Vector2(-0.180, 0.0795), 0.0074, white)
	_print(c, o, "LO SYNTHESIZER", Vector2(-0.116, 0.0795), 0.0062, white)
	for w: Array in [["FREQUENCY", -0.114, 0.124], ["MODULATION", 0.037, 0.128], ["AMPLITUDE", 0.150, 0.054]]:
		c.draw_rect(_area(o, Vector2(w[1], 0.0600), Vector2(w[2], 0.0245)), white.darkened(0.55), false, 1.5)
		_print(c, o, w[0], Vector2(w[1], 0.0455), 0.0048, white)
	# Frames around the groups of keys.
	var line := Color("6e7272")
	c.draw_rect(_area(o, Vector2(-0.158, -0.0225), Vector2(0.100, 0.1180)), line, false, 1.6)
	c.draw_rect(_area(o, Vector2(0.040, -0.0180), Vector2(0.283, 0.1090)), line, false, 1.6)
	for g: Array in [["SWEEP", -0.158, 0.0305], ["STEPS", -0.1675, 0.0250], ["TIME", -0.149, 0.0250], ["MODE", -0.119, 0.0250], ["MARKERS", -0.139, -0.0540], ["STANDBY", -0.193, -0.0590], ["STATUS", -0.0740, 0.0300],
			["MODULATION", -0.0805, 0.0050], ["FUNCTION", -0.040, 0.0125], ["DATA", 0.0397, 0.0125], ["UNITS", 0.0836, 0.0125], ["INCREMENT", 0.1365, 0.0125], ["AM IN", 0.196, 0.0330], ["FM IN", 0.196, 0.0058],
			["PM IN", 0.196, -0.0215], ["RF OUTPUT", 0.196, -0.0570]]:
		_print(c, o, g[0], Vector2(g[1], g[2]), 0.0044, ink)


## Three black boxes, with white lettering.
static func _draw_notch(c: Control) -> void:
	var o := _band("notch")
	var white := Color("d5d3c6")
	for i in 3:
		var at := Vector2(NOTCHES[i], 0)
		c.draw_rect(_area(o, at, NOTCH_SIZE), Color("232527"))
		var mid := at + NOTCH_KNOB
		c.draw_arc(o + Vector2(mid.x, -mid.y) * PX, 0.0260 * PX, -PI * 0.5 - 1.42, -PI * 0.5 + 1.42, 40, Workshop.PAPER, 0.0140 * PX, true)
		for k in 7:
			var a := (k - 3) * 0.4
			var d := Vector2(sin(a), cos(a))
			_rule(c, o, mid + d * 0.0192, mid + d * 0.0222, Color("23292a"))
			_print(c, o, [["55", "57", "59", "61", "63", "65", "67"], ["64", "66", "68", "70", "72", "74", "76"], ["73", "75", "77", "79", "81", "83", "85"]][i][k], mid + d * 0.0272, 0.0064, Color("23292a"))
		c.draw_rect(_area(o, at + Vector2(0.036, 0.0200), Vector2(0.050, 0.0200)), Color("8d9294"))
		_print(c, o, "KESTREL 312", at + Vector2(0.036, 0.0240), 0.0064, Color("23292a"))
		_print(c, o, "NOTCH FILTER", at + Vector2(0.036, 0.0160), 0.0052, Color("23292a"))
		_print(c, o, "%d" % (i + 1), at + Vector2(0.012, -0.0160), 0.0120, white)
		_print(c, o, "IN", at + NOTCH_SWITCH + Vector2(0, 0.0130), 0.0056, white)
		_print(c, o, "OUT", at + NOTCH_SWITCH + Vector2(0, -0.0130), 0.0056, white)
		_print(c, o, "MHz", at + NOTCH_KNOB + Vector2(-0.0230, -0.0140), 0.0052, white)


## The middle of a unit's band on the sheet, in pixels.
static func _band(unit: String) -> Vector2:
	return Vector2(WIDTH * 0.5, (UNITS[unit][2] + UNITS[unit][1] * 0.5) * UNIT) * PX


## One of ODDS, in pixels.
static func _odd(what: String) -> Rect2:
	var r: Rect2 = ODDS[what]
	return Rect2((r.position + Vector2(0, LETTERED * UNIT)) * PX, r.size * PX)


static func _area(o: Vector2, at: Vector2, dims: Vector2) -> Rect2:
	return Rect2(o + Vector2(at.x - dims.x * 0.5, -at.y - dims.y * 0.5) * PX, dims * PX)


## Lettering centred on a point. `size` is the height of the font, in metres.
static func _print(c: Control, o: Vector2, s: String, at: Vector2, size: float, col: Color) -> void:
	var fs := roundi(size * PX)
	var font := c.get_theme_default_font()
	var w := font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	c.draw_string(font, (o + Vector2(at.x, -at.y) * PX + Vector2(-w * 0.5, fs * 0.36)).round(), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)


static func _rule(c: Control, o: Vector2, a: Vector2, b: Vector2, col: Color) -> void:
	c.draw_line(o + Vector2(a.x, -a.y) * PX, o + Vector2(b.x, -b.y) * PX, col, 1.6, true)


## Everything on the rack that glows. The colours are toned down, as the room is dim.
static func _draw_lit(c: Control, ws: Workshop) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color("0b0c0d"))
	_draw_daq(c)
	_draw_scope(c)
	for i in 2:
		_draw_meter(c, Vector2(440 + i * 230, 330))
	for i in LAMPS.size():
		c.draw_rect(Rect2(480 + i * 30, 460, 20, 20), Color(LAMPS.values()[i]))
	# The local oscillator: 70 MHz below where the receiver was tuned last, in seven-segment digits.
	# It stays there: following the console, it would give away the numbers from Tobias.
	c.draw_rect(Rect2(440, 160, 450, 77), Color("170808"))
	_draw_number(c, "1230.0000", Vector2(450, 169))
	ws._write(c, "MHz", Vector2(840, 226), 21, Color("c04030"))
	c.draw_rect(Rect2(440, 245, 174, 77), Color("170808"))
	for way: Vector2 in [Vector2(9, 0), Vector2(0, 9)]:
		c.draw_line(Vector2(454, 283) - way, Vector2(454, 283) + way, Color("ff4a34"), 5.0)
	_draw_number(c, "10", Vector2(466, 254))
	ws._write(c, "dBm", Vector2(564, 311), 21, Color("c04030"))


static func _draw_number(c: Control, s: String, at: Vector2) -> void:
	for digit in s:
		if digit == ".":
			c.draw_circle(at + Vector2(-6, 58), 4.5, Color("ff4a34"))
			at.x += 8.0
		else:
			_draw_digit(c, at, int(digit))
			at.x += 44.0


static func _draw_digit(c: Control, at: Vector2, n: int) -> void:
	# Which of the bars are lit: top, two on the right, bottom, two on the left, middle.
	var on: String = ["1111110", "0110000", "1101101", "1111001", "0110011", "1011011", "1011111", "1110000", "1111111", "1111011"][n]
	var corners := [Vector2(0, 0), Vector2(26, 0), Vector2(26, 29), Vector2(26, 58), Vector2(0, 58), Vector2(0, 29)]
	for i in 7:
		var a: Vector2 = corners[i] if i < 6 else corners[5]
		var b: Vector2 = corners[(i + 1) % 6] if i < 6 else corners[2]
		var inset := (b - a).normalized() * 3.5
		var lean := func(p: Vector2) -> Vector2: return at + p + Vector2((58 - p.y) * 0.12, 0)
		c.draw_line(lean.call(a + inset), lean.call(b - inset), Color("ff4a34") if on[i] == "1" else Color("35100c"), 5.5, true)


## The screen of the scope. The three beats would be there to see, at half a second to a square, but the
## receiver stands where there is only noise.
static func _draw_scope(c: Control) -> void:
	var o := Vector2(0, 160)
	c.draw_rect(Rect2(o, Vector2(430, 350)), Color("22332d"))
	for i in 6:
		c.draw_rect(Rect2(o, Vector2(430, 350)).grow(-6.0 - i * 9.0), Color(0.35, 0.60, 0.50, 0.045))
	var step := 40.6
	var corner := o + Vector2(215 - step * 5.0, 175 - step * 4.0)
	var grid := Color(0.03, 0.07, 0.05, 0.75)
	for i in 11:
		c.draw_line(corner + Vector2(i * step, 0), corner + Vector2(i * step, step * 8.0), grid, 1.5)
	for i in 9:
		c.draw_line(corner + Vector2(0, i * step), corner + Vector2(step * 10.0, i * step), grid, 1.5)
	for i in 51:
		c.draw_line(corner + Vector2(i * step * 0.2, step * 4.0 - 4), corner + Vector2(i * step * 0.2, step * 4.0 + 4), grid, 1.5)
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	var pts := PackedVector2Array()
	for i in 204:
		pts.append(corner + Vector2(i * 2, step * 5.0 + rng.randfn(0.0, 3.2)))
	c.draw_polyline(pts, Color(0.3, 1.0, 0.6, 0.12), 13.0, true)
	c.draw_polyline(pts, Color("a5f2cd"), 2.5, true)


static func _draw_meter(c: Control, at: Vector2) -> void:
	var ink := Color("2b2a26")
	c.draw_rect(Rect2(at, Vector2(220, 117)), Color("a4a48e"))
	# The marks are centred on the pivot of the needle.
	var o := at + Vector2(110, 145)
	c.draw_arc(o, 102, PI * 1.5 - 0.78, PI * 1.5 + 0.35, 30, ink, 2.0, true)
	c.draw_arc(o, 102, PI * 1.5 + 0.35, PI * 1.5 + 0.78, 12, Color("a8281e"), 5.0, true)
	var font := c.get_theme_default_font()
	for i in 21:
		var a := lerpf(-0.78, 0.78, i / 20.0)
		var d := Vector2(sin(a), -cos(a))
		c.draw_line(o + d * 102, o + d * (113 if i % 4 == 0 else 108), ink if a < 0.36 else Color("a8281e"), 2.0, true)
		if i % 4 == 0:
			c.draw_string(font, o + d * 121 + Vector2(-20, 5), str(i / 4 * 10), HORIZONTAL_ALIGNMENT_CENTER, 40, 14, ink)
	c.draw_string(font, at + Vector2(0, 88), "dB", HORIZONTAL_ALIGNMENT_CENTER, 220, 19, ink)


## The display of the data acquisition unit: two lines of 40 characters. The scan being recorded, and
## its spectrum in bars, one for each character. It is all noise: the receiver isn't at the hydrogen line.
static func _draw_daq(c: Control) -> void:
	var glow := Color("62d8c4")
	c.draw_rect(Rect2(0, 0, 810, 158), Color("04110f"))
	DotFont.write(c, "SCAN 0127  RECORDING   1024 CH  INT 10 s", Vector2(105, 42), 2.5, glow)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1024
	for i in 40:
		for dot in rng.randi_range(1, 4):
			c.draw_rect(Rect2(105 + i * 15, 104 - dot * 2.5, 12.5, 2.0), glow)
