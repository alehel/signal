class_name ReceiverRack
extends RefCounted
## The rack with the receiver: data acquisition unit, tape drives, patch bay, scope and meters, and three
## filter panels. Log books, a carton and a coil of cable lie on top of it.

const WIDTH := 0.56  ## Width of the panels.
const FACE := 0.295  ## How far forward they are.
const PX := 1800.0  ## Pixels per metre in the sheet of lettering.
const SHEET := Vector2i(1008, 3050)
const LIT := Vector2i(640, 872)  ## The sheet of things that glow.
const EXTRAS := 1.599  ## Where the odds and ends start on the sheet, in metres.
## Units in the rack: the height of the middle, how tall it is, how far down the
## sheet its lettering is (or -1), and its colour. Blank panels fill the gaps.
const UNITS := {
	"top": [1.9510, 0.032, -1.0, Color("4a5156")],
	"exhaust": [1.8965, 0.067, -1.0, Color("4a5156")],
	"daq": [1.7255, 0.265, 0.0, Color("aeac9d")],
	"drives": [1.5210, 0.134, 0.265, Color("aeac9d")],
	"patch": [1.3240, 0.250, 0.399, Color("979e99")],
	"scope": [1.0440, 0.300, 0.649, Color("88939a")],
	"filler": [0.8640, 0.050, -1.0, Color("4a5156")],
	"synth": [0.7210, 0.225, 0.949, Color("979e99")],
	"notch": [0.4980, 0.210, 1.174, Color("a5a18c")],
	"amp": [0.2805, 0.215, 1.384, Color("979e99")],
	"vent": [0.1390, 0.058, -1.0, Color("4a5156")],
}
const RAIL_STEP := 0.0889   ## Two units of rail.
const DAQ_KEYS := Vector2(0.076, 0.078)  ## The top left key of the keypad. All these are from the middle.
const DAQ_LAMPS := 0.186   ## The column of lamps beside it.
const DAQ_CARDS := -0.068  ## The middle of the row of plug-in cards.
const CARD_STEP := 0.056
const DRIVE_SIZE := Vector2(0.148, 0.084)
const DRIVES := [-0.140, 0.022]
const DRIVE_Y := -0.010
const SCSI_X := 0.125  ## The socket on the drives for the cable from the card.
const DRIVE := Color("303336")
const JACK_ROWS := [0.068, 0.002]
const SCOPE_KNOBS := -0.191
const SYNTH_KEYS := -0.203
const NOTCH_LEFT := -0.172
const NOTCH_STEP := 0.1
const AMP_LEVELS := [6, 8, 4, 7]  ## Lamps lit on each channel of the amplifier.
const LAMPS := {"green": "5fe87c", "amber": "ffb04a", "red": "ff5a3c", "off": "1c3322"}

var _needles: Array[Node3D] = []
var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	# Everything printed is on one sheet. What glows (the scope, dials, digits and
	# small lamps) is on another, which isn't shaded.
	var sheet := _ws._drawn(SHEET, _draw_sheet)
	sheet.roughness = 0.5
	var lit := _ws._drawn(LIT, _draw_lit.bind(_ws), false)
	_build_cabinet(n, sheet)
	for unit: String in UNITS:
		var u := Node3D.new()
		n.add_child(u)
		u.position = Vector3(0, UNITS[unit][0], FACE)
		_build_panel(u, UNITS[unit][1], UNITS[unit][3])
		if UNITS[unit][2] >= 0.0:
			_ws._facing(Vector2(WIDTH - 0.006, UNITS[unit][1] - 0.006), Vector3(0, 0, 0.001), sheet, _lettering(unit), SHEET, u)
			for x in [-0.246, 0.246]:
				_build_handle(x, UNITS[unit][1] * 0.33, u)
		match unit:
			"daq": _build_daq(u, lit)
			"drives": _build_drives(u, sheet, lit)
			"patch": _build_patch(u)
			"scope": _build_scope(u, lit)
			"synth": _build_synth(u, lit)
			"notch": _build_notch(u, lit)
			"amp": _build_amp(u, lit)
	# Louvres in the blank panels at the top and bottom.
	for unit in ["exhaust", "vent"]:
		for i in 4:
			for x in [-0.125, 0.125]:
				var y: float = UNITS[unit][0] - 0.0195 + i * 0.012
				_ws._box(Vector3(0.21, 0.0055, 0.005), Vector3(x, y, FACE + 0.001), _ws._mat(Color("4a5156"), 0.5), n, 0.002)
				_ws._box(Vector3(0.206, 0.003, 0.001), Vector3(x, y - 0.0042, FACE + 0.0005), _ws._mat(Color("101113")), n, 0.0)
	# A coax cable joins the amplifier to the notch filter.
	var from := Vector3(0.18, UNITS.amp[0] - 0.055, FACE + 0.034)
	var to := Vector3(0.18, UNITS.notch[0] - 0.045, FACE + 0.034)
	_ws._mesh(Shapes.tube([from, from + Vector3(0, 0, 0.012), from + Vector3(0.012, 0.016, 0.030), (from + to) * 0.5 + Vector3(0.026, -0.006, 0.036),
		to + Vector3(0.010, -0.018, 0.030), to + Vector3(0, 0, 0.012), to], 0.0032, 5), _ws._mat(Color("26282b"), 0.4), Vector3.ZERO, n)
	# A thicker one joins the acquisition unit to the drives.
	var card := Vector3(2.5 * CARD_STEP, UNITS.daq[0] + DAQ_CARDS - 0.018, FACE + 0.022)
	var drives := Vector3(SCSI_X, UNITS.drives[0] + 0.008, FACE + 0.022)
	_ws._mesh(Shapes.tube([card, card + Vector3(0, 0, 0.010), card + Vector3(0, -0.016, 0.026), (card + drives) * 0.5 + Vector3(0.004, 0, 0.034),
		drives + Vector3(0, 0.016, 0.026), drives + Vector3(0, 0, 0.010), drives], 0.0042, 5), _ws._mat(Color("26282b"), 0.4), Vector3.ZERO, n)
	_build_top(n, sheet)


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
	_ws._box(Vector3(0.61, 1.9, 0.54), Vector3(0, 1.03, 0), _ws._mat(Color("17191b")), n, 0.0)
	for x in [-1.0, 1.0]:
		for z in [-0.293, 0.293]:
			_ws._mesh(Shapes.loft([[0.034, 0.034, 0.008, 1.98], [0.034, 0.034, 0.008, 0.1]], false, false), steel, Vector3(x * 0.319, 0, z), n).rotation.x = -PI * 0.5
		# The side lifts off: a seam all round, two latches, and louvres high and low.
		_ws._box(Vector3(0.012, 1.86, 0.55), Vector3(x * 0.318, 1.04, 0), hole, n, 0.0)
		_ws._box(Vector3(0.014, 1.84, 0.53), Vector3(x * 0.323, 1.04, 0), side, n, 0.003)
		for z in [-0.12, 0.12]:
			for i in 16:
				var louvre := _ws._box(Vector3(0.007, 0.012, 0.19), Vector3(x * 0.3305, (1.6 if i < 8 else 0.18) + (i % 8) * 0.024, z), steel, n, 0.002)
				louvre.rotation.z = x * 0.35
				_ws._box(Vector3(0.001, 0.006, 0.186), Vector3(x * 0.3304, (1.59 if i < 8 else 0.17) + (i % 8) * 0.024, z), hole, n, 0.0)
		for z in [-0.2, 0.2]:
			_ws._box(Vector3(0.004, 0.05, 0.022), Vector3(x * 0.331, 1.04, z), dark, n, 0.0015)
			_ws._box(Vector3(0.004, 0.022, 0.012), Vector3(x * 0.3335, 1.035, z), _ws._mat(Color("b4b8ba"), 0.3), n, 0.0015)
		# The rail the panels are screwed to, two units at a time.
		for i in 21:
			_ws._facing(Vector2(0.024, RAIL_STEP), Vector3(x * 0.2915, 0.105 + (i + 0.5) * RAIL_STEP, FACE - 0.013), sheet, Rect2(0, EXTRAS * PX, 0.024 * PX, RAIL_STEP * PX), SHEET, n)
	# The top and the plinth, with a groove where they meet the posts.
	for y in [[1.973, 2.025], [0.05, 0.102]]:
		_ws._mesh(Shapes.loft([[0.660, 0.610, 0.010, y[1]], [0.670, 0.620, 0.013, y[1] - 0.004], [0.673, 0.623, 0.014, y[1] - 0.009], [0.673, 0.623, 0.014, y[0] + 0.004],
			[0.669, 0.619, 0.013, y[0]]]), steel, Vector3.ZERO, n).rotation.x = -PI * 0.5
	_ws._facing(Vector2(0.17, 0.022), Vector3(-0.21, 1.999, 0.3135), sheet, Rect2(0.13 * PX, EXTRAS * PX, 0.17 * PX, 0.022 * PX), SHEET, n)
	_ws._facing(Vector2(0.045, 0.022), Vector3(0.235, UNITS.filler[0], FACE + 0.001), sheet, Rect2(0.32 * PX, EXTRAS * PX, 0.045 * PX, 0.022 * PX), SHEET, n)
	for x in [-0.27, 0.27]:
		for z in [-0.24, 0.24]:
			_ws._box(Vector3(0.05, 0.006, 0.05), Vector3(x, 0.048, z), _ws._mat(Color("b4b8ba"), 0.3), n, 0.001)
			for k in [-0.0135, 0.0135]:
				_ws._box(Vector3(0.003, 0.03, 0.026), Vector3(x + k, 0.034, z - 0.004), _ws._mat(Color("b4b8ba"), 0.3), n, 0.001)
			_ws._mesh(Shapes.lathe([[0.0, -0.01], [0.019, -0.01], [0.022, -0.007], [0.022, 0.007], [0.019, 0.01], [0.0, 0.01]], 14), _ws._mat(Workshop.BLACK, 0.4), Vector3(x, 0.022, z - 0.008), n).rotation.z = PI * 0.5


## A blank panel, its face at z = 0, held by a screw in each corner.
func _build_panel(u: Node3D, h: float, c: Color) -> void:
	_ws._box(Vector3(WIDTH, h, 0.012), Vector3(0, 0, -0.006), _ws._mat(c, 0.5), u, 0.0025)
	for x in [-0.269, 0.269]:
		for y in ([-h * 0.5 + 0.022, h * 0.5 - 0.022] if h > 0.07 else [0.0]):
			_build_screw(Vector3(x, y, 0.001), u)


## A slotted screw in a cup washer.
func _build_screw(at: Vector3, parent: Node3D) -> void:
	_ws._turned([[0.0072, 0.0], [0.0064, 0.002], [0.0046, 0.001], [0.0042, 0.0028], [0.0, 0.0036]], at, _ws._mat(Color("b4b8ba"), 0.3), parent, 10)
	_ws._box(Vector3(0.0011, 0.0076, 0.0004), at + Vector3(0, 0, 0.0036), _ws._mat(Color("101113")), parent, 0.0).rotation.z = at.x * 40.0 + at.y * 25.0


## A bar to pull a unit out by, on two round mounts.
func _build_handle(x: float, reach: float, u: Node3D) -> void:
	var chrome := _ws._mat(Color("b4b8ba"), 0.3)
	var points := []
	for s in [-1.0, 1.0]:
		_ws._turned([[0.0098, 0.0], [0.0098, 0.0025], [0.0065, 0.004]], Vector3(x, s * reach, 0.001), chrome, u, 12)
		var bend := [Vector3(x, s * reach, 0.002), Vector3(x, s * reach, 0.024), Vector3(x, s * (reach - 0.0025), 0.0315), Vector3(x, s * (reach - 0.010), 0.034)]
		if s > 0.0:
			bend.reverse()
		points.append_array(bend)
	_ws._mesh(Shapes.tube(points, 0.0048, 2, 7), chrome, Vector3.ZERO, u)


## The computer that samples the signal: a display, a keypad, and a row of cards.
func _build_daq(u: Node3D, lit: Material) -> void:
	var black := _ws._mat(Workshop.BLACK, 0.4)
	var hole := _ws._mat(Color("101113"))
	var key := _ws._mat(Color("cfcdbf"), 0.5)
	_ws._facing(Vector2(0.242, 0.0605), Vector3(-0.098, 0.060, 0.002), lit, Rect2(0, 712, 640, 160), LIT, u)
	_bezel(Vector2(0.240, 0.0585), 0.004, 0.007, 0.007, Vector3(-0.098, 0.060, 0.001), black, u)
	# Five keys whose meaning is shown above them on the display.
	for i in 5:
		var at := Vector3(-0.194 + i * 0.048, 0.010, 0.001)
		_ws._box(Vector3(0.030, 0.012, 0.002), at, hole, u, 0.0)
		_ws._box(Vector3(0.0275, 0.0095, 0.007), at + Vector3(0, 0, 0.003), _ws._mat(Color("8b9396"), 0.5), u, 0.002)
	for i in 12:
		var at := Vector3(DAQ_KEYS.x + (i % 4) * 0.026, DAQ_KEYS.y - (i / 4) * 0.025, 0.001)
		_ws._box(Vector3(0.0205, 0.0165, 0.002), at, hole, u, 0.0)
		_ws._box(Vector3(0.018, 0.014, 0.007), at + Vector3(0, 0, 0.003), _ws._mat(Color("8b9396"), 0.5) if i in [3, 11] else key, u, 0.002)
	for i in 3:
		_ws._led(Vector3(DAQ_LAMPS, DAQ_KEYS.y - i * 0.025, 0.002), [Workshop.GREEN, Workshop.RED, Workshop.AMBER][i], [0.0, 0.0, 2.1][i], u)
	# The cards slide into a cage. Each has a lever at both ends to pull it out by.
	_bezel(Vector2(CARD_STEP * 8.0, 0.106), 0.002, 0.004, 0.005, Vector3(0, DAQ_CARDS, 0.001), _ws._mat(Color("6f7475"), 0.3), u)
	for i in 8:
		var x := (i - 3.5) * CARD_STEP
		for y in [-0.0465, 0.0465]:
			_ws._box(Vector3(0.030, 0.007, 0.007), Vector3(x + 0.006, DAQ_CARDS + y, 0.004), black, u, 0.002)
			_ws._turned([[0.0036, 0.0], [0.0034, 0.003], [0.0, 0.0034]], Vector3(x - 0.0195, DAQ_CARDS + y, 0.001), _ws._mat(Color("b4b8ba"), 0.3), u, 10)
		if i == 7:
			continue  # an empty slot, with a blank plate over it
		_ws._led(Vector3(x, DAQ_CARDS + 0.014, 0.002), Workshop.AMBER if i == 6 else Workshop.GREEN, [0.0, 4.3, 4.9, 5.6, 6.1, 0.0, 9.0][i], u)
		if i in [1, 2, 3, 4, 5]:  # to look at a signal; it comes in at the back
			_connector(Vector3(x, DAQ_CARDS - 0.012, 0.001), u, false)
		elif i == 0:
			_ws._box(Vector3(0.008, 0.008, 0.005), Vector3(x, DAQ_CARDS - 0.012, 0.002), _ws._mat(Color("9a3a30"), 0.5), u, 0.001)
		else:
			_scsi_socket(Vector3(x, DAQ_CARDS - 0.018, 0.001), u)


## Two drives for 8 mm cartridges. The left one is recording, and the right one
## has pushed its cartridge out.
func _build_drives(u: Node3D, sheet: Material, lit: Material) -> void:
	var black := _ws._mat(Workshop.BLACK, 0.4)
	var charcoal := _ws._mat(DRIVE, 0.5)
	var hole := _ws._mat(Color("08090a"))
	for i in 2:
		var o := Vector3(DRIVES[i], DRIVE_Y, 0.001)
		_ws._mesh(Shapes.loft([[DRIVE_SIZE.x - 0.002, DRIVE_SIZE.y - 0.002, 0.003, 0.010], [DRIVE_SIZE.x, DRIVE_SIZE.y, 0.004, 0.008], [DRIVE_SIZE.x, DRIVE_SIZE.y, 0.004, 0.0]], true, false), charcoal, o, u)
		var face := DRIVE_SIZE - Vector2(0.006, 0.006)
		_ws._facing(face, o + Vector3(0, 0, 0.0104), sheet, _area(_band("drives"), Vector2(o.x, o.y), face), SHEET, u)
		# The door in the slot tips inwards when a cartridge is pushed at it.
		var slot := o + Vector3(0, 0.017, 0.0106)
		_ws._box(Vector3(0.108, 0.023, 0.0006), slot, hole, u, 0.0)
		_bezel(Vector2(0.106, 0.021), 0.002, 0.003, 0.003, slot, black, u)
		if i == 0:
			_ws._box(Vector3(0.104, 0.018, 0.0016), slot + Vector3(0, -0.0008, 0.0008), _ws._mat(Color("3a3d40"), 0.4), u, 0.0006)
		else:
			_ws._box(Vector3(0.095, 0.015, 0.030), slot + Vector3(0, -0.001, 0.0145), _ws._mat(Color("5b5f63"), 0.5), u, 0.0015)
			_ws._box(Vector3(0.072, 0.0095, 0.0006), slot + Vector3(0, -0.001, 0.0297), _ws._mat(Workshop.PAPER), u, 0.0)
			_ws._box(Vector3(0.072, 0.0018, 0.0004), slot + Vector3(0, 0.0022, 0.0301), _ws._mat(Color("a23b32")), u, 0.0)
		_ws._facing(Vector2(0.0465, 0.0149), o + Vector3(-0.038, -0.017, 0.0110), lit, Rect2(400 + i * 116, 300, 112, 36), LIT, u)
		_bezel(Vector2(0.0455, 0.0139), 0.001, 0.002, 0.002, o + Vector3(-0.038, -0.017, 0.0104), black, u)
		if i == 0:
			_ws._led(o + Vector3(0.006, -0.017, 0.0115), Workshop.GREEN, 0.0, u)
			_ws._led(o + Vector3(0.024, -0.017, 0.0115), Workshop.AMBER, 7.3, u)
		else:
			_led_off(o + Vector3(0.006, -0.017, 0.0115), Workshop.GREEN, u)
			_led_off(o + Vector3(0.024, -0.017, 0.0115), Workshop.AMBER, u)
		_ws._box(Vector3(0.020, 0.010, 0.006), o + Vector3(0.052, -0.017, 0.0120), _ws._mat(Color("8b9396"), 0.5), u, 0.002)
	_scsi_socket(Vector3(SCSI_X, 0.008, 0.001), u)
	# The mains switch for both.
	var at := Vector3(0.165, 0.008, 0.001)
	_bezel(Vector2(0.017, 0.028), 0.002, 0.003, 0.004, at, black, u)
	for s in [-1.0, 1.0]:
		_ws._box(Vector3(0.0165, 0.0145, 0.007), at + Vector3(0, s * 0.0065, 0.002), black, u, 0.0015).rotation.x = s * 0.25
	_lamp(Vector3(0.205, 0.008, 0.001), 0.0038, "green", lit, u)


func _build_patch(u: Node3D) -> void:
	# Two strips of jacks, and cords hanging between some of them: amplifier to mixer,
	# oscillator to mixer, detector to scope, reference to clock, and filter to converter.
	var chrome := _ws._mat(Color("b4b8ba"), 0.3)
	for y in JACK_ROWS:
		_ws._box(Vector3(0.436, 0.026, 0.005), Vector3(0, y, 0.0025), _ws._mat(Workshop.BLACK, 0.4), u, 0.0015)
	for i in 24:
		_ws._turned([[0.0092, 0.0], [0.0092, 0.0025], [0.0075, 0.0035], [0.0046, 0.0035], [0.0042, 0.0005]], _jack(i), chrome, u, 10)
		_ws._turned([[0.0046, 0.0004], [0.0, 0.0004]], _jack(i), _ws._mat(Color("101113")), u, 8)
	var cords := [[0, 5, "a23b32", 0.105], [2, 16, "d9a62c", 0.10], [13, 20, "2f5d8a", 0.095], [14, 23, "23262b", 0.13], [7, 10, "4e7a4a", 0.085]]
	for n in cords.size():
		var color := _ws._mat(Color(cords[n][2]), 0.5)
		var points := []
		var ends := [_jack(cords[n][0]), _jack(cords[n][1])]
		for e: Vector3 in ends:
			_ws._turned([[0.0066, 0.002], [0.0070, 0.003], [0.0070, 0.021], [0.0060, 0.023], [0.0044, 0.0235], [0.0040, 0.034], [0.0030, 0.036]], e, color, u, 10)
			_ws._turned([[0.0073, 0.0065], [0.0073, 0.0085]], e, chrome, u, 12)
		# Each hangs in its own plane, so that they pass in front of each other.
		var front := 0.047 + n * 0.0085
		var start: Vector3 = ends[0] + Vector3(0, 0, 0.034)
		var end: Vector3 = ends[1] + Vector3(0, 0, 0.034)
		points.append(start)
		for k in [0.03, 0.12, 0.3, 0.5, 0.7, 0.88, 0.97]:
			var p: Vector3 = start.lerp(end, k)
			p.y -= cords[n][3] * (1.0 - pow(absf(2.0 * k - 1.0), 2.6))
			p.z = front
			points.append(p)
		points.append(end)
		_ws._mesh(Shapes.tube(points, 0.0036, 3, 6), color, Vector3.ZERO, u)


func _jack(i: int) -> Vector3:
	return Vector3(-0.198 + (i % 12) * 0.036, JACK_ROWS[i / 12], 0.005)


func _build_scope(u: Node3D, lit: Material) -> void:
	var black := _ws._mat(Workshop.BLACK, 0.4)
	# A deep hood around the tube keeps the ceiling lights off it.
	var tube := Vector3(-0.122, 0.036, 0.001)
	_ws._mesh(Shapes.loft([[0.160, 0.160, 0.030, 0.001], [0.172, 0.172, 0.032, 0.026], [0.176, 0.176, 0.034, 0.028], [0.184, 0.184, 0.034, 0.026], [0.190, 0.190, 0.030, 0.006], [0.198, 0.198, 0.016, 0.004],
		[0.198, 0.198, 0.016, 0.0]], false, false), black, tube, u)
	_ws._facing(Vector2(0.166, 0.166), tube + Vector3(0, 0, 0.002), lit, Rect2(0, 0, 400, 400), LIT, u)
	for x in [-0.091, 0.091]:
		for y in [-0.091, 0.091]:
			_ws._turned([[0.0032, 0.0], [0.0028, 0.0012], [0.0, 0.0014]], tube + Vector3(x, y, 0.004), _ws._mat(Color("b4b8ba"), 0.3), u, 10)
	for i in 4:
		_ws._knob(Vector3(SCOPE_KNOBS + i * 0.046, -0.105, 0.001), 0.0095, u, [-0.6, 0.3, 0.0, 0.9][i])
	for i in 2:
		_build_meter(Vector3([0.044, 0.158][i], 0.085, 0.001), Rect2(400, i * 150, 220, 148), u, lit)
		_ws._knob(Vector3([0.044, 0.158][i], -0.025, 0.001), 0.017, u, [-1.575, 0.0][i])  # 2 V and 50 us, as on the screen
	_toggle(Vector3(0.020, -0.108, 0.001), true, false, u)
	_lamp(Vector3(0.053, -0.108, 0.001), 0.0038, "amber", lit, u)
	for x in [0.100, 0.145, 0.190]:
		_connector(Vector3(x, -0.108, 0.001), u, false)


## A needle meter. The needle hangs from a pivot behind the cover at the bottom.
func _build_meter(at: Vector3, face: Rect2, u: Node3D, lit: Material) -> void:
	var black := _ws._mat(Workshop.BLACK, 0.4)
	_ws._facing(Vector2(0.092, 0.062), at + Vector3(0, 0.004, 0.002), lit, face, LIT, u)
	_ws._mesh(Shapes.loft([[0.090, 0.066, 0.004, 0.001], [0.091, 0.067, 0.005, 0.011], [0.097, 0.073, 0.008, 0.012], [0.104, 0.080, 0.010, 0.009], [0.104, 0.080, 0.010, 0.0]], false, false),
		black, at + Vector3(0, 0.002, 0), u)
	_ws._mesh(Shapes.loft([[0.092, 0.017, 0.002, 0.0105], [0.093, 0.019, 0.003, 0.009], [0.093, 0.019, 0.003, 0.0]], true, false), black, at + Vector3(0, -0.0245, 0.001), u)
	_ws._turned([[0.0042, 0.0], [0.0036, 0.0012], [0.0, 0.0014]], at + Vector3(0, -0.0245, 0.0115), _ws._mat(Color("6f7475"), 0.3), u, 12)
	_ws._box(Vector3(0.006, 0.0009, 0.0004), at + Vector3(0, -0.0245, 0.0130), _ws._mat(Color("101113")), u, 0.0).rotation.z = 0.5
	var needle := Node3D.new()
	u.add_child(needle)
	needle.position = at + Vector3(0, -0.028, 0.0065)
	_ws._rod(Vector3.ZERO, Vector3(0, 0.051, 0), 0.0011, _ws._mat(Color("a01f18")), needle, 0.0005)
	needle.rotation.z = 0.8
	_needles.append(needle)
	_ws._moving.append(needle)


func _build_synth(u: Node3D, lit: Material) -> void:
	# The local oscillator: the frequency in red digits, and a big tuning wheel.
	var black := _ws._mat(Workshop.BLACK, 0.4)
	var chrome := _ws._mat(Color("b4b8ba"), 0.3)
	_ws._facing(Vector2(0.206, 0.054), Vector3(-0.112, 0.034, 0.002), lit, Rect2(0, 400, 458, 120), LIT, u)
	_bezel(Vector2(0.204, 0.052), 0.005, 0.007, 0.009, Vector3(-0.112, 0.034, 0.001), black, u)
	for i in 6:
		var at := Vector3(SYNTH_KEYS + i * 0.031, -0.046, 0.001)
		_ws._box(Vector3(0.024, 0.018, 0.002), at, _ws._mat(Color("101113")), u, 0.0)
		_ws._box(Vector3(0.0215, 0.0155, 0.009), at + Vector3(0, 0, 0.003), _ws._mat(Color("cfcdbf") if i != 3 else Color("8b9396"), 0.5), u, 0.0025)
	_ws._led(Vector3(SYNTH_KEYS, -0.022, 0.002), Workshop.GREEN, 0.0, u)
	_led_off(Vector3(SYNTH_KEYS + 0.062, -0.022, 0.002), Workshop.AMBER, u)
	# The wheel is spun with a finger in the dimple.
	var wheel := Vector3(0.074, 0.004, 0.001)
	_ws._turned([[0.037, 0.0], [0.037, 0.003], [0.034, 0.004], [0.034, 0.017], [0.032, 0.020], [0.029, 0.021]], wheel, black, u, 36)
	_ws._turned([[0.029, 0.0208], [0.0285, 0.0215], [0.0, 0.0215]], wheel, chrome, u, 36)
	_ws._turned([[0.0072, 0.0], [0.0062, 0.0006], [0.005, 0.0001], [0.0, 0.0]], wheel + Vector3(-0.012, 0.013, 0.0217), _ws._mat(Color("6f7475"), 0.3), u, 14)
	for i in 18:
		var a := i * TAU / 18.0
		_ws._box(Vector3(0.0022, 0.0022, 0.012), wheel + Vector3(cos(a) * 0.0341, sin(a) * 0.0341, 0.0105), _ws._mat(Color("2c2e31"), 0.4), u, 0.0).rotation.z = a
	for y in [0.045, -0.040]:
		_connector(Vector3(0.180, y, 0.001), u, false)


func _build_notch(u: Node3D, lit: Material) -> void:
	# Three notches for interference, each with a stepped switch and a guarded toggle.
	# The middle one is out, as the hydrogen line is at 70 MHz here.
	for i in 3:
		var x := NOTCH_LEFT + i * NOTCH_STEP
		_pointer(Vector3(x, 0.014, 0.001), [-0.7, 0.0, 1.4][i], u)
		_toggle(Vector3(x, -0.066, 0.001), i != 1, true, u)
		_lamp(Vector3(x + 0.030, -0.066, 0.001), 0.0038, "off" if i == 1 else "green", lit, u)
	_led_off(Vector3(0.180, 0.004, 0.002), Workshop.RED, u)
	_connector(Vector3(0.180, 0.050, 0.001), u, false)
	_connector(Vector3(0.180, -0.045, 0.001), u, true)


func _build_amp(u: Node3D, lit: Material) -> void:
	# The amplifier: a bar of lamps for each channel, whose last one flickers.
	var black := _ws._mat(Workshop.BLACK, 0.4)
	_ws._facing(Vector2(0.166, 0.081), Vector3(-0.120, 0.014, 0.002), lit, Rect2(0, 520, 396, 192), LIT, u)
	_bezel(Vector2(0.164, 0.079), 0.005, 0.006, 0.007, Vector3(-0.120, 0.014, 0.001), black, u)
	for i in 4:
		_ws._led(Vector3(-0.203 + (43.0 + AMP_LEVELS[i] * 27.0 + 11.0) / 396.0 * 0.166, 0.014 + 0.0405 - (28.0 + i * 45.0) / 192.0 * 0.081, 0.0012),
			Workshop.AMBER if AMP_LEVELS[i] > 7 else Workshop.GREEN, [2.3, 5.9, 3.7, 6.7][i], u)
		_ws._knob(Vector3(0.016 + (i % 2) * 0.068, 0.040 - (i / 2) * 0.072, 0.001), 0.0145, u, [-0.4, 0.8, 0.2, -1.1][i])
	# The mains switch, a fuse, and the way out to the notch filter.
	_bezel(Vector2(0.017, 0.028), 0.002, 0.003, 0.004, Vector3(0.166, 0.044, 0.001), black, u)
	for s in [-1.0, 1.0]:
		_ws._box(Vector3(0.0165, 0.0145, 0.007), Vector3(0.166, 0.044 + s * 0.0065, 0.003), _ws._mat(Color("8f3128"), 0.4), u, 0.0015).rotation.x = s * 0.25
	_ws._turned([[0.0085, 0.0], [0.0085, 0.002], [0.0065, 0.003], [0.006, 0.013], [0.005, 0.014], [0.0, 0.014]], Vector3(0.203, 0.044, 0.001), black, u, 16)
	_ws._box(Vector3(0.009, 0.0014, 0.0006), Vector3(0.203, 0.044, 0.0152), _ws._mat(Color("6f7475"), 0.3), u, 0.0)
	_connector(Vector3(0.180, -0.055, 0.001), u, true)


## Left on top of the rack: two log books, a loose folder, and a coil of cable.
func _build_top(n: Node3D, sheet: Material) -> void:
	var page := _ws._mat(Workshop.PAPER)
	var y := 2.025
	for i in 2:
		var book := Node3D.new()
		n.add_child(book)
		var thick: float = [0.052, 0.040][i]
		book.position = Vector3([-0.120, -0.105][i], y + thick * 0.5, 0.13)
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
		_ws._facing(Vector2(0.13, 0.024), Vector3(0.032, 0, 0.1136), sheet, Rect2(0.13 * PX, (EXTRAS + 0.026 + i * 0.028) * PX, 0.13 * PX, 0.024 * PX), SHEET, book)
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

## A raised frame around a window `dims` wide.
func _bezel(dims: Vector2, r: float, border: float, height: float, at: Vector3, m: Material, parent: Node3D) -> void:
	var full := dims + Vector2(border, border) * 2.0
	_ws._mesh(Shapes.loft([[dims.x, dims.y, r, 0.0005], [dims.x + 0.001, dims.y + 0.001, r, height], [full.x - 0.002, full.y - 0.002, r + border, height], [full.x, full.y, r + border, height - 0.0015],
		[full.x, full.y, r + border, 0.0]], false, false), m, at, parent)


## The part of the printed sheet with the lettering for a unit.
func _lettering(unit: String) -> Rect2:
	return Rect2(0, UNITS[unit][2] * PX, WIDTH * PX, UNITS[unit][1] * PX).grow(-0.0025 * PX)


## A small round lamp that doesn't blink. It takes its colour from a spot on the
## glowing sheet, so that all of them are drawn together.
func _lamp(at: Vector3, r: float, kind: String, lit: Material, parent: Node3D) -> void:
	_ws._turned([[r * 1.6, 0.0], [r * 1.5, r * 0.5], [r, r * 0.6]], at, _ws._mat(Color("b4b8ba"), 0.3), parent, 14)
	var dome := Shapes.lathe([[r, 0.0], [r * 0.95, r * 0.7], [r * 0.6, r * 1.15], [0.0, r * 1.3]], 12)
	var uvs := PackedVector2Array()
	uvs.resize((dome[Mesh.ARRAY_VERTEX] as PackedVector3Array).size())
	uvs.fill((Vector2(480, 410) + Vector2(LAMPS.keys().find(kind) * 30, 0) + Vector2(10, 10)) / Vector2(LIT))
	dome[Mesh.ARRAY_TEX_UV] = uvs
	_ws._mesh(dome, lit, at, parent).rotation.x = PI * 0.5


## The same kind of light, not lit.
func _led_off(at: Vector3, c: Color, parent: Node3D) -> void:
	_ws._box(Vector3(0.009, 0.007, 0.005), at, _ws._mat(c.darkened(0.75), 0.4), parent)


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


## A coaxial socket, with or without a plug on it.
func _connector(at: Vector3, parent: Node3D, plugged: bool) -> void:
	var chrome := _ws._mat(Color("b4b8ba"), 0.3)
	_ws._turned([[0.0105, 0.0], [0.0105, 0.0020], [0.0075, 0.0025], [0.0062, 0.0025], [0.0062, 0.0130], [0.0050, 0.0135], [0.0048, 0.0040]], at, chrome, parent, 12)
	if plugged:
		_ws._turned([[0.0078, 0.005], [0.0082, 0.006], [0.0082, 0.016], [0.0062, 0.018], [0.0058, 0.028], [0.0046, 0.029]], at, chrome, parent, 12)
		_ws._turned([[0.0048, 0.027], [0.0044, 0.037], [0.0032, 0.040]], at, _ws._mat(Color("26282b"), 0.4), parent, 12)
	else:
		_ws._turned([[0.0050, 0.0042], [0.0022, 0.0042]], at, _ws._mat(Color("d8d4c4"), 0.5), parent, 12)
		_ws._turned([[0.0016, 0.004], [0.0012, 0.0105], [0.0, 0.0105]], at, _ws._mat(Color("a9853f"), 0.3), parent, 8)
		for x in [-0.0068, 0.0068]:
			_ws._box(Vector3(0.0022, 0.0022, 0.0022), at + Vector3(x, 0, 0.0095), chrome, parent, 0.0)


## A wide socket with the plug of a thick cable in it.
func _scsi_socket(at: Vector3, parent: Node3D) -> void:
	_ws._box(Vector3(0.018, 0.040, 0.006), at + Vector3(0, 0, 0.002), _ws._mat(Color("6f7475"), 0.3), parent, 0.002)
	_ws._box(Vector3(0.013, 0.034, 0.018), at + Vector3(0, 0, 0.012), _ws._mat(Workshop.BLACK, 0.4), parent, 0.003)


## A bar-shaped knob for a switch with steps, turned `aim` from straight up.
func _pointer(at: Vector3, aim: float, parent: Node3D) -> void:
	var black := _ws._mat(Workshop.BLACK, 0.4)
	_ws._turned([[0.0165, 0.0], [0.0165, 0.003], [0.0145, 0.005], [0.0, 0.005]], at, black, parent, 24)
	var bar := Node3D.new()
	parent.add_child(bar)
	bar.position = at
	bar.rotation.z = -aim
	_ws._mesh(Shapes.loft([[0.0075, 0.034, 0.0030, 0.019], [0.0100, 0.037, 0.0040, 0.0175], [0.0125, 0.039, 0.0050, 0.004]], true, false), black, Vector3(0, 0.0015, 0), bar)
	_ws._box(Vector3(0.0018, 0.013, 0.0006), Vector3(0, 0.0115, 0.0193), _ws._mat(Color("e4e2d4")), bar, 0.0)


# --- what is printed on it, and what glows ---

## Everything printed on the rack. Each unit has a band across the sheet, where
## places are given in metres from the middle of the unit, just as for its parts.
static func _draw_sheet(c: Control) -> void:
	var ink := Color("23292a")
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color("9da19f"))
	for unit: String in UNITS:
		if UNITS[unit][2] >= 0.0:
			c.draw_rect(Rect2(0, UNITS[unit][2] * PX, c.size.x, UNITS[unit][1] * PX), UNITS[unit][3])

	_draw_recorder(c, ink)

	# The patch bay: a number under each jack, and a strip of paper over it.
	var o := _band("patch")
	_print(c, o, "SIGNAL PATCH", Vector2(-0.158, 0.106), 0.0095, ink)
	_print(c, o, "50 OHM   KEEP CORDS SHORT", Vector2(0.130, 0.106), 0.0062, ink)
	for row in 2:
		var y: float = JACK_ROWS[row]
		c.draw_rect(_area(o, Vector2(0, y + 0.0205), Vector2(0.436, 0.012)), Workshop.PAPER)
		for i in 12:
			var x := -0.198 + i * 0.036
			_print(c, o, str(row * 12 + i + 1), Vector2(x, y - 0.0185), 0.0068, ink)
			_print(c, o, [["LNA A", "LNA B", "LO", "NOISE", "CAL", "MIX A", "MIX B", "NOTCH", "IF 1", "IF 2", "ADC 1", "ADC 2"],
				["TEST", "DET 1", "10 MHz", "DET 2", "A LO", "B LO", "ADC 3", "ADC 4", "SCOPE", "AUX", "SPKR", "CLOCK"]][row][i], Vector2(x, y + 0.0205), 0.0076, Color("27345a"))
			if i:
				_rule(c, o, Vector2(x - 0.018, y + 0.0145), Vector2(x - 0.018, y + 0.0265), Color("a5a28f"))
	_draw_controls(c, ink)

	# Odds and ends: two units of rail, the name plate, an inventory tag, and spines for the log books.
	var y := EXTRAS * PX
	c.draw_rect(Rect2(0, y, 0.024 * PX, RAIL_STEP * PX), Color("5a636a"))
	for i in 6:
		var at := Vector2(0.012 * PX, y + (i + 0.5) * RAIL_STEP * PX / 6.0)
		c.draw_rect(Rect2(at - Vector2(8, 8), Vector2(16, 16)), Color("353c42"))
		c.draw_rect(Rect2(at - Vector2(7, 7), Vector2(14, 14)), Color("0d0e0f"))
	o = Vector2((0.13 + 0.085) * PX, y + 0.011 * PX)
	c.draw_rect(_area(o, Vector2.ZERO, Vector2(0.17, 0.022)), Color("23282c"))
	c.draw_rect(_area(o, Vector2.ZERO, Vector2(0.166, 0.018)), Color("8b9396"), false, 1.5)
	_print(c, o, "21 cm LINE RECEIVER", Vector2(0, 0), 0.0125, Color("d8dad4"))
	o = Vector2((0.32 + 0.0225) * PX, y + 0.011 * PX)
	c.draw_rect(_area(o, Vector2.ZERO, Vector2(0.045, 0.022)), Color("dcdac8"))
	_print(c, o, "R.R.O.", Vector2(0, 0.004), 0.0095, Color("35322a"))
	_print(c, o, "No. 0231", Vector2(0, -0.0055), 0.0068, Color("35322a"))
	for i in 2:
		o = Vector2((0.13 + 0.065) * PX, y + (0.026 + 0.012 + i * 0.028) * PX)
		c.draw_rect(_area(o, Vector2.ZERO, Vector2(0.134, 0.026)), Workshop.PAPER)
		_print(c, o, ["R.R.O.  SKY LOG  1994", "R.R.O.  RECEIVER"][i], Vector2.ZERO, 0.012, Color("35322a"))


## The lettering on the data acquisition unit, its cards, and the tape drives.
static func _draw_recorder(c: Control, ink: Color) -> void:
	var o := _band("daq")
	_print(c, o, "DATA ACQUISITION", Vector2(-0.152, 0.117), 0.0105, ink)
	_print(c, o, "KESTREL 2400", Vector2(0.180, 0.117), 0.0075, ink)
	_rule(c, o, Vector2(-0.222, 0.104), Vector2(0.222, 0.104), ink)
	for i in 12:
		_print(c, o, ["7", "8", "9", "RUN", "4", "5", "6", "0", "1", "2", "3", "ENTER"][i],
			DAQ_KEYS + Vector2((i % 4) * 0.026, -(i / 4) * 0.025 - 0.0122), 0.0058, ink)
	for i in 3:
		_print(c, o, ["LOCK", "REC", "DISK"][i], Vector2(DAQ_LAMPS + 0.019, DAQ_KEYS.y - i * 0.025), 0.0066, ink)
	c.draw_rect(_area(o, Vector2(0, DAQ_CARDS), Vector2(CARD_STEP * 8.0 + 0.002, 0.108)), Color("141618"))
	for i in 8:
		var x := (i - 3.5) * CARD_STEP
		c.draw_rect(_area(o, Vector2(x, DAQ_CARDS), Vector2(CARD_STEP - 0.0016, 0.104)), Color("bfc2bd") if i < 7 else Color("a4a8a5"))
		_print(c, o, ["CPU", "A/D 1", "A/D 2", "A/D 3", "A/D 4", "CLOCK", "SCSI", ""][i], Vector2(x, DAQ_CARDS + 0.031), 0.0082, ink)
		_print(c, o, ["RESET", "MON", "MON", "MON", "MON", "MON", "", ""][i], Vector2(x, DAQ_CARDS - 0.031), 0.0062, ink)

	o = _band("drives")
	_print(c, o, "8 mm DATA CARTRIDGE", Vector2(-0.142, 0.0505), 0.0085, ink)
	_print(c, o, "MAGNAR 8500", Vector2(0.050, 0.0505), 0.0075, ink)
	_print(c, o, "SCSI", Vector2(SCSI_X, -0.020), 0.0066, ink)
	_print(c, o, "POWER", Vector2(0.165, -0.020), 0.0066, ink)
	for i in 2:
		var at := Vector2(DRIVES[i], DRIVE_Y)
		c.draw_rect(_area(o, at, DRIVE_SIZE), DRIVE)
		var pale := Color("b9bcb8")
		_print(c, o, "MAGNAR", at + Vector2(-0.053, 0.0345), 0.0062, pale)
		_print(c, o, "5.0 GB", at + Vector2(0.055, 0.0345), 0.0058, pale)
		_print(c, o, "DRIVE %d" % (i + 1), at + Vector2(-0.038, -0.0325), 0.0062, pale)
		for k in 3:
			_print(c, o, ["READY", "WRITE", "UNLOAD"][k], at + Vector2([0.006, 0.026, 0.052][k], -0.0325), 0.0052, pale)


## The lettering around the knobs and switches of the four units below the patch bay.
static func _draw_controls(c: Control, ink: Color) -> void:
	var o := _band("scope")
	for i in 4:
		_print(c, o, ["INTEN", "FOCUS", "X POS", "Y POS"][i], Vector2(SCOPE_KNOBS + i * 0.046, -0.1265), 0.0066, ink)
	for i in 2:
		var x: float = [0.044, 0.158][i]
		_scale(c, o, Vector2(x, -0.025), 0.0255, 9, [["5", "2", "1", ".5", ".2", ".1", "50", "20", "10"], ["1ms", ".5", ".2", ".1", "50", "20", "10", "5", "2"]][i], ink)
		_print(c, o, ["VOLTS/DIV", "TIME/DIV"][i], Vector2(x, -0.0565), 0.0075, ink)
		_print(c, o, ["SIGNAL", "NOISE"][i], Vector2(x, 0.136), 0.0075, ink)
	_rule(c, o, Vector2(-0.002, -0.074), Vector2(0.212, -0.074), ink)
	_rule(c, o, Vector2(0.101, -0.066), Vector2(0.101, 0.010), ink)
	_print(c, o, "POWER", Vector2(0.036, -0.0885), 0.0066, ink)
	for i in 3:
		_print(c, o, ["AUX 1", "AUX 2", "TRIG"][i], Vector2(0.100 + i * 0.045, -0.0885), 0.0066, ink)

	o = _band("synth")
	_print(c, o, "LO SYNTHESIZER", Vector2(-0.152, 0.089), 0.0105, ink)
	_print(c, o, "KESTREL 860", Vector2(0.060, 0.089), 0.0075, ink)
	_rule(c, o, Vector2(-0.222, 0.075), Vector2(0.222, 0.075), ink)
	for i in 6:
		_print(c, o, ["10M", "1M", "100k", "10k", "1k", "100"][i], Vector2(SYNTH_KEYS + i * 0.031, -0.0645), 0.0068, ink)
	_print(c, o, "LOCK", Vector2(SYNTH_KEYS + 0.022, -0.022), 0.0066, ink)
	_print(c, o, "SWEEP", Vector2(SYNTH_KEYS + 0.088, -0.022), 0.0066, ink)
	_rule(c, o, Vector2(SYNTH_KEYS - 0.013, -0.075), Vector2(SYNTH_KEYS + 0.168, -0.075), ink)
	_print(c, o, "STEP  Hz", Vector2(SYNTH_KEYS + 0.078, -0.084), 0.0068, ink)
	for i in 40:
		var d := Vector2.from_angle(i * TAU / 40.0)
		_rule(c, o, Vector2(0.074, 0.004) + d * 0.0395, Vector2(0.074, 0.004) + d * (0.0465 if i % 5 == 0 else 0.043), ink)
	_print(c, o, "TUNE", Vector2(0.074, -0.056), 0.0085, ink)
	_print(c, o, "LO MON", Vector2(0.180, 0.025), 0.0068, ink)
	_print(c, o, "REF MON", Vector2(0.180, -0.060), 0.0068, ink)

	o = _band("notch")
	_print(c, o, "NOTCH FILTER", Vector2(-0.160, 0.084), 0.0105, ink)
	_print(c, o, "KESTREL 312", Vector2(0.090, 0.084), 0.0075, ink)
	_rule(c, o, Vector2(-0.222, 0.071), Vector2(0.222, 0.071), ink)
	for i in 3:
		var x := NOTCH_LEFT + i * NOTCH_STEP
		_scale(c, o, Vector2(x, 0.014), 0.026, 7, [["55", "57", "59", "61", "63", "65", "67"], ["64", "66", "68", "70", "72", "74", "76"],
			["73", "75", "77", "79", "81", "83", "85"]][i], ink)
		_print(c, o, "NOTCH %d  MHz" % (i + 1), Vector2(x, -0.029), 0.0072, ink)
		_print(c, o, "IN", Vector2(x - 0.0285, -0.058), 0.0066, ink)
		_print(c, o, "OUT", Vector2(x - 0.0285, -0.074), 0.0066, ink)
		_rule(c, o, Vector2(x + NOTCH_STEP * 0.5, -0.085), Vector2(x + NOTCH_STEP * 0.5, 0.060), ink)
	_print(c, o, "MON", Vector2(0.180, 0.030), 0.0068, ink)
	_print(c, o, "OVLD", Vector2(0.180, -0.009), 0.0066, ink)
	_print(c, o, "IN", Vector2(0.180, -0.066), 0.0068, ink)

	o = _band("amp")
	_print(c, o, "IF AMPLIFIER", Vector2(-0.162, 0.086), 0.0105, ink)
	_print(c, o, "KESTREL 104", Vector2(0.050, 0.086), 0.0075, ink)
	_rule(c, o, Vector2(-0.222, 0.073), Vector2(0.222, 0.073), ink)
	_print(c, o, "-30      -20      -10       0      +3 dB", Vector2(-0.110, -0.040), 0.0066, ink)
	for i in 4:
		var at := Vector2(0.016 + (i % 2) * 0.068, 0.040 - (i / 2) * 0.072)
		_scale(c, o, at, 0.0215, 11, [], ink)
		_print(c, o, "GAIN " + "ABCD"[i], at + Vector2(0, -0.0275), 0.0070, ink)
	c.draw_rect(_area(o, Vector2(0.050, 0.001), Vector2(0.136, 0.142)), ink, false, 1.5)
	_print(c, o, "MAINS", Vector2(0.166, 0.020), 0.0066, ink)
	_print(c, o, "2 A", Vector2(0.203, 0.020), 0.0066, ink)
	_print(c, o, "IF OUT", Vector2(0.180, -0.078), 0.0068, ink)
	_print(c, o, "70 MHz   100 dB", Vector2(-0.120, -0.062), 0.0075, ink)
	_print(c, o, "CALIBRATED  12 SEP 94", Vector2(-0.120, -0.078), 0.0060, Color("27345a"))


## The middle of a unit's band on the sheet, in pixels.
static func _band(unit: String) -> Vector2:
	return Vector2(WIDTH * 0.5, UNITS[unit][2] + UNITS[unit][1] * 0.5) * PX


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


## Marks around a knob from lower left to lower right, with a value at each.
static func _scale(c: Control, o: Vector2, at: Vector2, r: float, count: int, values: Array, col: Color) -> void:
	for i in count:
		var a := lerpf(-2.1, 2.1, i / (count - 1.0))
		var d := Vector2(sin(a), cos(a))
		_rule(c, o, at + d * r * 0.93, at + d * (r * 1.06 + 0.001), col)
		if values:
			_print(c, o, values[i], at + d * (r + 0.0075), 0.0062, col)


## Everything on the rack that glows. The colours are toned down, as the room is dim.
static func _draw_lit(c: Control, ws: Workshop) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color("0b0c0d"))
	_draw_scope(c, ws)
	_draw_meter(c, Vector2(400, 0), "dB")
	_draw_meter(c, Vector2(400, 150), "K")
	_draw_daq(c, Vector2(0, 712), ws)
	for i in 2:
		c.draw_rect(Rect2(400 + i * 116, 300, 112, 36), Color("0a1f16"))
		ws._write(c, ["WR 3.1 GB", "EJECTED"][i], Vector2(408 + i * 116, 325), 19, Color("6fe0a0"))
	for i in LAMPS.size():
		c.draw_rect(Rect2(480 + i * 30, 410, 20, 20), Color(LAMPS.values()[i]))
	# The local oscillator: 70 MHz below where the receiver was tuned last, in seven-segment digits.
	c.draw_rect(Rect2(0, 400, 458, 120), Color("170808"))
	var x := 24.0
	for i in 9:
		if "1230.0000"[i] == ".":
			c.draw_circle(Vector2(x - 6, 488), 4.5, Color("ff4a34"))
			x += 8.0
			continue
		_draw_digit(c, Vector2(x, 430), int("1230.0000"[i]))
		x += 44.0
	ws._write(c, "MHz", Vector2(396, 490), 24, Color("c04030"))
	# Twelve lamps for each channel of the amplifier; the last one lit is a real lamp.
	for i in 4:
		var y := 28.0 + i * 45.0
		ws._write(c, "ABCD"[i], Vector2(14, 520 + y + 7), 20, Color("8a8d88"))
		for k in 12:
			var col := Color("4fd86a") if k < 8 else (Color("e8973a") if k < 10 else Color("e8513a"))
			c.draw_rect(Rect2(43 + k * 27, 520 + y - 9, 22, 18), col if k < AMP_LEVELS[i] else col * Color(0.17, 0.17, 0.17))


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


static func _draw_scope(c: Control, ws: Workshop) -> void:
	# The tube is a little darker towards its edge.
	c.draw_rect(Rect2(0, 0, 400, 400), Color("03100a"))
	for i in 8:
		c.draw_circle(Vector2(200, 200), 235 - i * 22, Color("03100a").lerp(Color("072519"), (i + 1) / 8.0))
	var grid := Color(0.35, 0.8, 0.5, 0.28)
	for i in 9:
		c.draw_line(Vector2(40 + i * 40, 40), Vector2(40 + i * 40, 360), grid, 1.5)
		c.draw_line(Vector2(40, 40 + i * 40), Vector2(360, 40 + i * 40), grid, 1.5)
	for i in 41:
		c.draw_line(Vector2(40 + i * 8, 195), Vector2(40 + i * 8, 205), grid, 1.5)
		c.draw_line(Vector2(195, 40 + i * 8), Vector2(205, 40 + i * 8), grid, 1.5)
	var pts := PackedVector2Array()
	for i in 161:
		pts.append(Vector2(40 + i * 2, 200 + sin(i * 0.16) * 105 * exp(-pow((i - 80) / 45.0, 2))))
	c.draw_polyline(pts, Color(0.3, 1.0, 0.5, 0.12), 22.0, true)
	c.draw_polyline(pts, Color(0.3, 1.0, 0.5, 0.25), 11.0, true)
	c.draw_polyline(pts, Color("9dffb8"), 4.0, true)
	ws._write(c, "2 V   50 us", Vector2(46, 30), 17, Color(0.5, 0.95, 0.65, 0.7))
	# A soft reflection of the room in the glass.
	c.draw_colored_polygon(PackedVector2Array([Vector2(30, 60), Vector2(130, 20), Vector2(170, 20), Vector2(30, 110)]), Color(0.8, 0.95, 0.9, 0.05))


static func _draw_meter(c: Control, at: Vector2, unit: String) -> void:
	var ink := Color("2b2a26")
	c.draw_rect(Rect2(at, Vector2(220, 148)), Color("aca081"))
	c.draw_rect(Rect2(at + Vector2(10, 8), Vector2(200, 132)), Color("b9ad8c"))
	# The marks are centred on the pivot of the needle.
	var o := at + Vector2(110, 150)
	c.draw_arc(o, 104, PI * 0.5 + PI - 0.78, PI * 1.5 + 0.35, 30, ink, 2.0, true)
	c.draw_arc(o, 104, PI * 1.5 + 0.35, PI * 1.5 + 0.78, 12, Color("a8281e"), 6.0, true)
	var font := c.get_theme_default_font()
	for i in 21:
		var a := lerpf(-0.78, 0.78, i / 20.0)
		var d := Vector2(sin(a), -cos(a))
		c.draw_line(o + d * 104, o + d * (117 if i % 4 == 0 else 111), ink if a < 0.36 else Color("a8281e"), 2.0, true)
		if i % 4 == 0:
			c.draw_string(font, o + d * 126 + Vector2(-20, 5), str(i / 4 * 10), HORIZONTAL_ALIGNMENT_CENTER, 40, 14, ink)
	c.draw_string(font, at + Vector2(0, 92), unit, HORIZONTAL_ALIGNMENT_CENTER, 220, 21, ink)
	c.draw_colored_polygon(PackedVector2Array([at + Vector2(12, 60), at + Vector2(70, 8), at + Vector2(105, 8), at + Vector2(12, 92)]), Color(1, 1, 1, 0.09))


## The display of the data acquisition unit: the scan being recorded, and its spectrum.
static func _draw_daq(c: Control, at: Vector2, ws: Workshop) -> void:
	var glow := Color("62d8c4")
	var dim := Color("2f7a70")
	c.draw_rect(Rect2(at, Vector2(640, 160)), Color("04110f"))
	ws._write(c, "SCAN 0127", at + Vector2(24, 40), 27, glow)
	ws._write(c, "RECORDING", at + Vector2(24, 76), 27, glow)
	ws._write(c, "1024 CH   INT 10 s", at + Vector2(24, 106), 18, dim)
	# The hydrogen line stands out of the noise.
	var rng := RandomNumberGenerator.new()
	rng.seed = 1024
	for i in 48:
		var h := 14.0 + rng.randf() * 12.0 + 66.0 * exp(-pow((i - 27) / 2.6, 2))
		c.draw_rect(Rect2(at + Vector2(280 + i * 7, 112 - h), Vector2(5, h)), glow)
	c.draw_line(at + Vector2(276, 115), at + Vector2(618, 115), dim, 2.0)
	for i in 5:
		c.draw_string(c.get_theme_default_font(), at + Vector2(2 + i * 127, 146), ["SCAN", "SPECT", "GAIN", "TAPE", "STOP"][i], HORIZONTAL_ALIGNMENT_CENTER, 128, 17, dim)
