class_name Printer
extends RefCounted
## A narrow 24-pin printer of 1991, after a real one: reference/props/printer/README.md has its measures, what its
## buttons and lamps are for, and pictures of this model. The page with the thread comes out of it, and its lamps follow.

const PAPER := Vector2(0.240, 0.240 * 660.0 / 520.0)  ## One page of its fan-folded paper, 12 inches long. Sheet.PAGE has the same shape.
const SLOT := Vector2(0.1445, -0.1045)  ## Where the paper comes out: its height, and its z.
const PAGE_OUT := 0.285   ## How far the printed page comes out of the printer.
const PAGE_EDGE := 0.014  ## And how far the paper sticks out when there is nothing on it.

const STATES := {"off": [], "idle": ["operate", "draft"], "printing": ["operate", "draft", "data"], "done": ["operate", "draft", "tear off"]}  ## Which lamps are lit.

const BODY := Color("c4c1b4")
const LOWER := Color("b5b2a5")
const KEY := Color("cfccbf")
const BLUE := Color("8fabbd")
const PURPLE := Color("4a4183")
const INK := Color("2b2e31")

## The panel is laid out in millimetres from its top left corner.
const PANEL := Rect2(-56, 59, 261, 38)  ## Its place on the front: from the middle, and up from the ground.
const LEAN := 0.0945                    ## How far the front leans back, in radians.
const BLUES := [Rect2(2, 1.5, 65, 35), Rect2(69, 1.5, 26, 35), Rect2(97, 15, 46.5, 21.5), Rect2(232, 1.5, 27.5, 17.5)]
const FONTS := ["Draft", "Courier", "Roman", "Sans Serif", "Prestige", "Script", "Script C", "Orator", "Orator-S", "OCR-B"]
const BUTTONS := {"FONT": 58.5, "CONDENSED": 82.0, "": 136.0, "ALT": 157.0, "LF/FF": 177.0, "LOAD/EJECT": 199.0, "PAUSE": 221.0}
const BUTTON_Y := 30.5
const STATUS := {"MULTI-PART": Vector2(99, 5), "PAPER OUT": Vector2(99, 11.2), "DATA": Vector2(128, 5), "BIN 1": Vector2(99, 19.5), "BIN 2": Vector2(99, 25.7), "TEAR OFF": Vector2(99, 31.9)}
const OPERATE := Vector2(245.7, 5)
const PX := 4.0                         ## Pixels to a millimetre on the sheet of lettering.
const SHEET := Vector2i(1044, 216)      ## The panel, and below it the name, the badge and the label at the back.
const NAME := Rect2(0, 160, 312, 44)
const BADGE := Rect2(320, 160, 150, 50)
const LABEL := Rect2(480, 158, 240, 56)

var state := "idle"  ## One of STATES.
var _lamps := {}     ## The materials of those that can be lit.
var _page: Node3D    ## What has been printed,
var _edge: Node3D    ## and the edge of the blank paper that shows when nothing has.
var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var sheet := _ws._drawn(SHEET, _draw_sheet, true, 2)
	_build_case(n)
	_build_cover(n)
	_build_front(n, sheet)
	_build_back(n, sheet)
	_build_paper(n)
	feed(0.0)


## The page with the thread, `part` of the way out of the printer. At 0 only the blank edge
## of the paper shows, ready for what comes next.
func feed(part: float) -> void:
	_page.position.y = lerpf(PAGE_EDGE - PAGE_OUT, 0.0, minf(part, 1.0))
	_page.visible = part > 0.0
	_edge.visible = not _page.visible
	show_state("idle" if part <= 0.0 else "printing" if part < 1.0 else "done")


func show_state(now: String) -> void:
	state = now
	for lamp: String in _lamps:
		_lamps[lamp].emission_energy_multiplier = 1.5 if lamp in STATES[state] else 0.0


## A box that juts out over a narrower base. At the back there is a shelf for the paper, between two ribbed cheeks.
func _build_case(n: Node3D) -> void:
	var body := _ws._mat(BODY, 0.6)
	var lower := _ws._mat(LOWER, 0.6)
	var gap := _ws._mat(Color("6f6c60"))
	for x in [-0.17, 0.17]:
		for z in [-0.14, 0.13]:
			_ws._cylinder(0.009, 0.005, Vector3(x, 0.0025, z), _ws._mat(Workshop.BLACK), n, -1.0, 12)
	_stack([[0.400, 0.334, 0.010, 0.0035, 0.002], [0.406, 0.340, 0.012, 0.006, 0.002], [0.410, 0.340, 0.012, 0.043, 0.002]], lower, n)
	# Towards the back the upper part comes down to the ground.
	_stack([[0.434, 0.130, 0.010, 0.0035, 0.119], [0.434, 0.215, 0.010, 0.0430, 0.0765]], body, n)
	_stack([[0.430, 0.364, 0.011, 0.0420, 0.0], [0.434, 0.368, 0.012, 0.0450, 0.0], [0.434, 0.364, 0.012, 0.0880, 0.002]], body, n)
	_stack([[0.434, 0.285, 0.012, 0.0870, -0.0375], [0.434, 0.2835, 0.012, 0.1040, -0.03675], [0.430, 0.279, 0.011, 0.1090, -0.0345], [0.420, 0.268, 0.009, 0.1115, -0.0290]], body, n)

	var cheek := PackedVector2Array([Vector2(-0.030, 0.087), Vector2(-0.030, 0.1115), Vector2(-0.158, 0.1455), Vector2(-0.166, 0.1440), Vector2(-0.172, 0.087), Vector2(-0.030, 0.087)])
	for side in [-1.0, 1.0]:
		_ws._mesh(Shapes.moulding(cheek, 0.030), lower, Vector3(side * 0.2005, 0, 0), n)
		for i in 14:
			var high := lerpf(0.1145, 0.1475, i / 13.0) - 0.087
			_ws._box(Vector3(0.0335, high, 0.0056), Vector3(side * 0.2002, 0.087 + high * 0.5, -0.037 - i * 0.0093), body, n, 0.0008)
		# Slots for air in the base, by the front.
		for i in 12:
			_ws._box(Vector3(0.0010, 0.026, 0.0040), Vector3(side * 0.2050, 0.026, 0.150 - i * 0.0080), gap, n, 0.0)

	# The knob on the right, sunk into a dish.
	var knob := Node3D.new()
	n.add_child(knob)
	knob.position = Vector3(0.2168, 0.076, 0.010)
	knob.rotation.z = -PI * 0.5
	_ws._mesh(Shapes.lathe([[0.0235, 0.0], [0.0235, 0.0008], [0.0, 0.0008]], 32), gap, Vector3.ZERO, knob)
	_ws._mesh(Shapes.lathe([[0.0215, 0.0], [0.0215, 0.0060], [0.0205, 0.0072], [0.0170, 0.0072], [0.0155, 0.0045], [0.0, 0.0045]], 32), _ws._mat(KEY, 0.5), Vector3.ZERO, knob)
	for i in 24:
		var a := i * TAU / 24.0
		_ws._box(Vector3(0.0012, 0.0055, 0.0020), Vector3(cos(a) * 0.0216, 0.0034, sin(a) * 0.0216), gap, knob, 0.0).rotation.y = -a


## Sections going up: [width, depth, corner, height, how far back its middle is].
func _stack(sections: Array, m: Material, n: Node3D) -> void:
	sections = sections.duplicate()
	sections.reverse()
	_ws._mesh(Shapes.loft(sections), m, Vector3.ZERO, n).rotation.x = -PI * 0.5


## Smoked plastic with a grid of ribs: a sloping front, a step, and a lid behind that would tip up.
func _build_cover(n: Node3D) -> void:
	var smoke := _ws._mat(Color("3d372f"), 0.22)
	var rib := _ws._mat(Color("211d19"), 0.3)
	var well := _ws._mat(Color("1d1e1c"))
	_ws._box(Vector3(0.372, 0.0010, 0.268), Vector3(0, 0.1116, 0.030), well, n, 0.0)
	_ws._mesh(Shapes.moulding(PackedVector2Array([Vector2(0.156, 0.1110), Vector2(0.155, 0.1135), Vector2(0.0400, 0.1385), Vector2(0.0365, 0.1475), Vector2(0.0320, 0.1500),
		Vector2(-0.0310, 0.1510), Vector2(-0.0320, 0.1495), Vector2(-0.0345, 0.1495), Vector2(-0.0355, 0.1510), Vector2(-0.0950, 0.1470), Vector2(-0.1005, 0.1420), Vector2(-0.1010, 0.1110),
		Vector2(0.156, 0.1110)]), 0.364), smoke, Vector3.ZERO, n)
	for i in 18:
		var x := -0.1785 + i * 0.021
		_ws._box(Vector3(0.0012, 0.0010, 0.062), Vector3(x, 0.1506, 0.0005), rib, n, 0.0).rotation.x = 0.0159
		_ws._box(Vector3(0.0012, 0.0010, 0.060), Vector3(x, 0.1491, -0.0652), rib, n, 0.0).rotation.x = -0.0671
		_ws._box(Vector3(0.0012, 0.0095, 0.0012), Vector3(x, 0.1430, 0.0384), rib, n, 0.0).rotation.x = -0.37
	for z in [0.012, -0.010]:
		_ws._box(Vector3(0.360, 0.0010, 0.0010), Vector3(0, 0.1506 - z * 0.0159, z), rib, n, 0.0)
	for z in [-0.050, -0.066, -0.082]:
		_ws._box(Vector3(0.360, 0.0010, 0.0010), Vector3(0, 0.1510 + (z + 0.0355) * 0.0672, z), rib, n, 0.0)
	for side in [-1.0, 1.0]:
		_ws._rod(Vector3(side * 0.176, 0.1505, -0.033), Vector3(side * 0.184, 0.1505, -0.033), 0.0028, rib, n)
	# The levers: for thick paper on the left, and for the kind of paper on the right.
	_ws._box(Vector3(0.0060, 0.022, 0.0090), Vector3(-0.1890, 0.120, 0.050), _ws._mat(Color("5f7cb4"), 0.5), n, 0.0015).rotation.x = -0.15
	_ws._box(Vector3(0.0060, 0.022, 0.0090), Vector3(0.1890, 0.120, 0.062), _ws._mat(KEY, 0.5), n, 0.0015).rotation.x = -0.15
	for side in [-1.0, 1.0]:
		_ws._box(Vector3(0.0070, 0.0008, 0.050), Vector3(side * 0.1890, 0.1117, 0.056), well, n, 0.0)


func _build_front(n: Node3D, sheet: StandardMaterial3D) -> void:
	var body := _ws._mat(BODY, 0.6)
	var key := _ws._mat(KEY, 0.5)
	var gap := _ws._mat(Color("6f6c60"))
	# The leaning face, with y = 0 on the ground.
	var face := Node3D.new()
	n.add_child(face)
	face.rotation.x = -LEAN
	face.position = Vector3(0, 0.0, 0.18835)
	var middle := PANEL.get_center() * 0.001
	_ws._box(Vector3(PANEL.size.x + 1.6, PANEL.size.y + 1.6, 2.0) * 0.001, Vector3(middle.x, middle.y, 0.0), key, face, 0.0006)
	_ws._facing(PANEL.size * 0.001, Vector3(middle.x, middle.y, 0.0012), sheet, Rect2(0, 0, PANEL.size.x * PX, PANEL.size.y * PX), SHEET, face)
	for label: String in BUTTONS:
		_button(Vector2(BUTTONS[label], BUTTON_Y), Vector2(11.5, 7.5), key, gap, face)
	_button(Vector2(OPERATE.x, 28.5), Vector2(23.0, 13.0), key, gap, face)
	# The lamps. Those that never light in the game share one material.
	var off := _ws._mat(Color("3b3e42"), 0.4)
	for i in FONTS.size():
		_lamp(_font_at(i), _lit("draft", Workshop.GREEN) if i == 0 else off, face)
	for label: String in STATUS:
		_lamp(STATUS[label], _lit("data", Workshop.AMBER) if label == "DATA" else _lit("tear off", Color("ffd23d")) if label == "TEAR OFF" else off, face)
	_lamp(Vector2(73, 5), off, face)
	_lamp(Vector2(BUTTONS.PAUSE, 17.5), off, face)
	_lamp(OPERATE, _lit("operate", Workshop.GREEN), face)

	# The small door over the switches, the name and the badge.
	_ws._box(Vector3(0.0370, 0.0385, 0.0010), Vector3(-0.0770, 0.078, 0.0002), gap, face, 0.0)
	_ws._box(Vector3(0.0360, 0.0375, 0.0022), Vector3(-0.0770, 0.078, 0.0002), body, face, 0.0006)
	_ws._box(Vector3(0.0200, 0.0030, 0.0016), Vector3(-0.0770, 0.0925, 0.0010), gap, face, 0.0004)
	for i in 3:
		_ws._box(Vector3(0.0330, 0.0008, 0.0012), Vector3(-0.0770, 0.0880 - i * 0.0022, 0.0012), key, face, 0.0)
	_ws._facing(NAME.size / PX * 0.001, Vector3(-0.1590, 0.0915, 0.0004), sheet, NAME, SHEET, face)
	_ws._facing(BADGE.size / PX * 0.001, Vector3(-0.1790, 0.0720, 0.0004), sheet, BADGE, SHEET, face)

	# The ridge along the front, and the flap below for single sheets, which has part of the ridge to pull it by.
	for part: Vector2 in [Vector2(-0.205, -0.1492), Vector2(-0.1480, 0.1200), Vector2(0.1212, 0.205)]:
		_ws._box(Vector3(part.y - part.x, 0.0100, 0.0110), Vector3((part.x + part.y) * 0.5, 0.0480, 0.1840), body, n, 0.0035)
	_ws._box(Vector3(0.2705, 0.0360, 0.0020), Vector3(-0.0140, 0.0245, 0.1676), gap, n, 0.0)
	_ws._box(Vector3(0.2680, 0.0365, 0.0040), Vector3(-0.0140, 0.0250, 0.1676), _ws._mat(LOWER, 0.6), n, 0.0010)
	for x in [-0.1350, 0.1070]:
		_ws._box(Vector3(0.0120, 0.0010, 0.0060), Vector3(x, 0.0531, 0.1845), gap, n, 0.0)


func _build_back(n: Node3D, sheet: StandardMaterial3D) -> void:
	var gap := _ws._mat(Color("6f6c60"))
	var steel := _ws._mat(Color("a9adaf"), 0.25)
	var cord := _ws._mat(Color("77746a"), 0.55)
	var back := Node3D.new()  # seen from behind
	n.add_child(back)
	back.position.z = -0.184
	back.rotation.y = PI
	# The socket for the computer on a plate with two screws, and the two for earth.
	_ws._box(Vector3(0.0940, 0.0560, 0.0012), Vector3(-0.1530, 0.0580, 0.0), gap, back, 0.0)
	_ws._box(Vector3(0.0928, 0.0548, 0.0020), Vector3(-0.1530, 0.0580, 0.0), _ws._mat(BODY, 0.6), back, 0.0004)
	for x in [-0.1920, -0.1140]:
		_ws._screw(Vector3(x, 0.0780, 0.0012), 0.0030, back)
	_ws._box(Vector3(0.0660, 0.0170, 0.0060), Vector3(-0.1530, 0.0530, 0.0020), steel, back, 0.0015)
	_ws._box(Vector3(0.0560, 0.0140, 0.0200), Vector3(-0.1530, 0.0530, 0.0120), cord, back, 0.0025)
	for y in [0.0480, 0.0640]:
		_ws._box(Vector3(0.0220, 0.0080, 0.0012), Vector3(-0.0900, y, 0.0), gap, back, 0.0005)
		_ws._screw(Vector3(-0.0850, y, 0.0008), 0.0026, back)
	_ws._facing(LABEL.size / PX * 0.001, Vector3(0.0180, 0.0560, 0.0006), sheet, LABEL, SHEET, back)
	# The mains.
	_ws._box(Vector3(0.0560, 0.0560, 0.0012), Vector3(0.1700, 0.0560, 0.0), gap, back, 0.0)
	_ws._box(Vector3(0.0548, 0.0548, 0.0020), Vector3(0.1700, 0.0560, 0.0), _ws._mat(BODY, 0.6), back, 0.0004)
	_ws._box(Vector3(0.0270, 0.0200, 0.0200), Vector3(0.1650, 0.0620, 0.0100), cord, back, 0.0030)
	# Both cables drop down behind what it stands on.
	for x in [0.153, -0.165]:
		_ws._mesh(Shapes.tube([Vector3(x, 0.056, -0.200), Vector3(x, 0.048, -0.235), Vector3(x + 0.008, 0.012, -0.280), Vector3(x + 0.014, 0.0055, -0.320),
			Vector3(x + 0.016, -0.030, -0.352), Vector3(x + 0.012, -0.20, -0.354)], 0.0040), cord, Vector3.ZERO, n)


func _build_paper(n: Node3D) -> void:
	var key := _ws._mat(KEY, 0.6)
	var trim := _ws._mat(LOWER, 0.6)
	# The guide for single sheets lies flat over the paper, with its two edge guides pushed to the middle.
	_ws._box(Vector3(0.366, 0.0030, 0.0640), Vector3(0, 0.1220, -0.1420), key, n, 0.0010)
	for i in 36:
		_ws._box(Vector3(0.0040, 0.0090, 0.0050), Vector3(-0.1785 + i * 0.0102, 0.1180, -0.1735), key, n, 0.0)
	for side in [-1.0, 1.0]:
		_ws._box(Vector3(0.0360, 0.0050, 0.0660), Vector3(side * 0.0290, 0.1255, -0.1430), trim, n, 0.0012)
		_ws._box(Vector3(0.0060, 0.0100, 0.0660), Vector3(side * 0.0445, 0.1285, -0.1430), trim, n, 0.0012)
		# The tractors under it, which pull the paper by its holes.
		_ws._box(Vector3(0.0220, 0.0100, 0.0500), Vector3(side * 0.1150, 0.1085, -0.1450), _ws._mat(Workshop.BLACK, 0.4), n, 0.0015)

	# Blank paper comes up from a pile on the floor behind, goes in over the back, and ends at the slot.
	var page := _ws._drawn(Vector2i(Sheet.PAGE), Sheet.draw_paper)
	var curve := Curve3D.new()
	curve.bake_interval = 0.005
	for p: Array in [[-0.62, -0.356, 0.0, 0.1], [-0.05, -0.356, -0.1, 0.06], [0.086, -0.262, -0.055, 0.055], [0.0995, -0.186, -0.03, 0.02], [0.1010, -0.125, -0.02, 0.012], [0.1160, -0.1052, 0.0, 0.0], [SLOT.x, SLOT.y, 0.0, 0.0]]:
		var upright: bool = p[0] < 0.0
		var way := Vector3.UP if upright else Vector3(0, 0.45, 0.89) if p[1] < -0.2 else Vector3.BACK
		curve.add_point(Vector3(0, p[0], p[1]), way * p[2], way * p[3])
	var length := curve.get_baked_length()
	var from := length
	while from > 0.0:  # a page at a time, from the slot and back
		var to := maxf(from - PAPER.y, 0.0)
		var path := PackedVector3Array()
		for i in 25:
			path.append(curve.sample_baked(lerpf(to, from, i / 24.0)))
		_ws._mesh(Shapes.ribbon(path, PAPER.x, Rect2(0, 0, 1, (from - to) / PAPER.y)), page, Vector3.ZERO, n)
		from = to

	_edge = Node3D.new()
	n.add_child(_edge)
	_ws._moving.append(_edge)
	_ws._mesh(Shapes.sheet(Vector2(PAPER.x, PAGE_EDGE + 0.01), Rect2(0, 0, 1, (PAGE_EDGE + 0.01) / PAPER.y), _ws._level), page, Vector3(0, SLOT.x + PAGE_EDGE * 0.5 - 0.005, SLOT.y), _edge)
	# The end of that paper, with the thread on it. It rises out of the slot; see feed().
	_page = Node3D.new()
	n.add_child(_page)
	_ws._moving.append(_page)
	var printed := _ws._drawn(Vector2i(Sheet.PAGE), func(c: Control) -> void:
		Sheet.draw_paper(c)
		Sheet.draw_thread(c), true, 2)
	# The last of it, which is blank, stays inside.
	_ws._mesh(Shapes.sheet(PAPER, Rect2(0, 0, 1, 1), func(_x: float, y: float) -> float: return -0.025 * maxf(y, 0.0) * y), printed,
		Vector3(0, SLOT.x + PAGE_OUT - PAPER.y * 0.5, SLOT.y), _page)


## A place on the panel, in metres on the face.
static func _on_panel(at: Vector2) -> Vector3:
	return Vector3(PANEL.position.x + at.x, PANEL.end.y - at.y, 0.0) * 0.001


static func _font_at(i: int) -> Vector2:
	return Vector2(5.5 + 27.0 * (i / 5), 5.5 + 6.6 * (i % 5))


func _button(at: Vector2, size: Vector2, m: Material, gap: Material, face: Node3D) -> void:
	_ws._box(Vector3(size.x + 1.0, size.y + 1.0, 0.8) * 0.001, _on_panel(at) + Vector3(0, 0, 0.0012), gap, face, 0.0)
	_ws._box(Vector3(size.x, size.y, 6.0) * 0.001, _on_panel(at) + Vector3(0, 0, 0.0025), m, face, 0.0012)


func _lamp(at: Vector2, m: Material, face: Node3D) -> void:
	_ws._box(Vector3(0.0034, 0.0014, 0.0010), _on_panel(at) + Vector3(0, 0, 0.0014), m, face, 0.0)


func _lit(lamp: String, c: Color) -> StandardMaterial3D:
	_lamps[lamp] = _ws._glow(c)
	return _lamps[lamp]


## What is on the panel, the name, the badge and the label at the back. It is equipment, so it is always in English.
static func _draw_sheet(c: Control) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color("d3d8d8"))
	for r: Rect2 in BLUES:
		c.draw_rect(Rect2(r.position * PX, r.size * PX), BLUE)
	for i in FONTS.size():
		_say(c, FONTS[i], _font_at(i) + Vector2(3.2, 0.9), 11)
	for label: String in STATUS:
		_say(c, label, STATUS[label] + Vector2(3.2, 0.9), 11)
	for label: String in BUTTONS:
		_say(c, label, Vector2(BUTTONS[label], 24.6), 10, true)
	_say(c, "OPERATE", Vector2(OPERATE.x, 17.0), 11, true)
	c.draw_arc(Vector2(OPERATE.x, 11.0) * PX, 5.0, -PI * 0.5 + 0.6, PI * 1.5 - 0.6, 16, INK, 1.5, true)
	c.draw_line(Vector2(OPERATE.x, 8.9) * PX, Vector2(OPERATE.x, 11.0) * PX, INK, 1.5, true)
	# ALT and PAUSE together empty its memory; ALT and the two between them move the paper a little.
	var bracket := PackedVector2Array([Vector2(150, 24.5), Vector2(150, 5), Vector2(228.5, 5), Vector2(228.5, 24.5)])
	for i in bracket.size():
		bracket[i] *= PX
	c.draw_polyline(bracket, PURPLE, 4.0)
	c.draw_rect(Rect2(Vector2(170, 2.6) * PX, Vector2(38, 4.8) * PX), PURPLE)
	_say(c, "BUFFER CLEAR", Vector2(189, 6.0), 11, true, Color("e4e6ee"))
	_say(c, "MICRO FEED", Vector2(188, 11.6), 10, true)
	for x in [177.0, 199.0]:
		c.draw_rect(Rect2(Vector2(x - 4.0, 13.2) * PX, Vector2(8, 7.4) * PX), BLUE)
		var tip := Vector2(x, 19.4 if x < 188.0 else 14.4) * PX
		var up := -1.0 if x < 188.0 else 1.0
		c.draw_line(tip, tip + Vector2(0, 20.0 * up), Color.WHITE, 3.0)
		c.draw_polyline(PackedVector2Array([tip + Vector2(-6, 7 * up), tip, tip + Vector2(6, 7 * up)]), Color.WHITE, 3.0)

	c.draw_rect(NAME, Color("bcbaad"))
	c.draw_string(c.get_theme_default_font(), NAME.position + Vector2(10, 32), "HELION", HORIZONTAL_ALIGNMENT_LEFT, -1, 29, INK)
	c.draw_string(c.get_theme_default_font(), NAME.position + Vector2(140, 32), "Tracer 24", HORIZONTAL_ALIGNMENT_LEFT, -1, 27, Color("55585a"))
	c.draw_rect(BADGE, Color("bcbaad"))
	c.draw_rect(BADGE.grow(-5), Color("4a6fb5"))
	c.draw_string(c.get_theme_default_font(), BADGE.position + Vector2(5, 35), "24 PIN", HORIZONTAL_ALIGNMENT_CENTER, BADGE.size.x - 10, 28, Color("dfe3ea"))
	c.draw_rect(LABEL, Color("d8d8d0"))
	for line: Array in [["HELION  Tracer 24", 14, 12], ["220-240 V~  50/60 Hz  1.0 A", 29, 10], ["SERIAL No. 1T24 008317", 42, 10]]:
		c.draw_string(c.get_theme_default_font(), LABEL.position + Vector2(8, line[1]), line[0], HORIZONTAL_ALIGNMENT_LEFT, -1, line[2], INK)


static func _say(c: Control, s: String, at: Vector2, size: int, centred := false, color := INK) -> void:
	var font := c.get_theme_default_font()
	var wide := font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x if centred else 0.0
	c.draw_string(font, at * PX - Vector2(wide * 0.5, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)
