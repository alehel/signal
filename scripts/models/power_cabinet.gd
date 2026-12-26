class_name PowerCabinet
extends RefCounted
## The cabinet with the power of the big dish: three fuses, a place for a tray with spares, five levers, and two cards that
## say how it all works. n is on the ground under the middle of its front, and +Z leads out of it, towards you.
## What the fuses and the levers do is in power.gd.

const SIZE := Vector3(1.16, 1.50, 0.34)
const FOOT := 0.34                      ## The plinth it stands on.
const PLATE := -0.10                    ## How far in everything is mounted.
const SOCKETS: Array[Vector2] = [Vector2(-0.42, 1.165), Vector2(-0.26, 1.165), Vector2(-0.10, 1.165)]
const TRAY: Array[Vector2] = [Vector2(0.13, 1.165), Vector2(0.24, 1.165), Vector2(0.35, 1.165), Vector2(0.46, 1.165)]
const LEVER_Y := 0.80
const COLORS := [Color("a02c20"), Color("5c5a55"), Color("2f5d9a"), Color("c9a227")]  ## Of each size, as on real ones.
const ARM := Vector3(0.36, FOOT + SIZE.y + 0.02, -0.12)  ## Where the arm with the lamp starts.

const SHEET := Vector2i(1400, 780)
const CARD := Vector2(700, 560)         ## Two of these, side by side.
const LEVER_LABEL := Vector2(240, 60)
const FUSE_LABEL := Vector2(150, 60)

var doors: Array[Node3D] = []   ## The left one, and the right one.
var spares: Array[Node3D] = []  ## In the order of Power.SPARES.
var tray: Node3D               ## What the spares are in. You carry it here from the utility room.
var blown: Array[Node3D] = []   ## The old fuse in each socket.
var handles := {}               ## Of each lever,
var lever_lamps := {}           ## and its lamp.
var fuse_lamps: Array[StandardMaterial3D] = []
var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var paint := _ws._mat(Color("7d8a88"), 0.5)
	var inside := _ws._mat(Color("4d514e"), 0.6)
	var plate := _ws._mat(Color("b9bbb2"), 0.5)
	var stone := _ws._mat(Color("8b8c86"))
	var dark := _ws._mat(Color("17191a"))
	var steel := _ws._mat(Color("8f999d"), 0.5)
	var w := SIZE.x
	var h := SIZE.y
	var mid := FOOT + h * 0.5
	_ws._box(Vector3(w + 0.16, FOOT + 0.4, SIZE.z + 0.16), Vector3(0, FOOT * 0.5 - 0.2, -SIZE.z * 0.5), stone, n, 0.012)
	# The case, open in front, with a roof that throws off the rain.
	_ws._box(Vector3(w, h, 0.02), Vector3(0, mid, -SIZE.z + 0.01), paint, n, 0.0)
	for x in [-1.0, 1.0]:
		_ws._box(Vector3(0.02, h, SIZE.z), Vector3(x * (w * 0.5 - 0.01), mid, -SIZE.z * 0.5), paint, n, 0.002)
	for y in [FOOT + 0.01, FOOT + h - 0.01]:
		_ws._box(Vector3(w, 0.02, SIZE.z), Vector3(0, y, -SIZE.z * 0.5), paint, n, 0.002)
	_ws._box(Vector3(w + 0.10, 0.03, SIZE.z + 0.14), Vector3(0, FOOT + h + 0.012, -SIZE.z * 0.5 + 0.03), paint, n, 0.006)
	_ws._box(Vector3(w - 0.04, h - 0.04, 0.01), Vector3(0, mid, PLATE - 0.005), plate, n, 0.0)

	var prints := _ws._drawn(SHEET, _draw_sheet.bind(_ws), true, 2)
	for i in 2:
		var at := Vector3((i * 2 - 1) * 0.275, 1.575, PLATE)
		_ws._box(Vector3(0.512, 0.412, 0.004), at + Vector3(0, 0, 0.002), dark, n, 0.0)
		_print(Vector2(0.50, 0.40), at + Vector3(0, 0, 0.0052), Rect2(i * CARD.x, 0, CARD.x, CARD.y), prints, n)
	_print(Vector2(0.44, 0.0415), Vector3(0.295, 1.300, PLATE + 0.002), Rect2(850, 720, 540, 51), prints, n)

	_build_fuses(n, prints)
	_build_levers(n, prints)

	# Its two doors.
	for s: float in [-1.0, 1.0]:
		var leaf := Node3D.new()
		n.add_child(leaf)
		_ws._moving.append(leaf)
		leaf.position = Vector3(s * w * 0.5, mid, 0.004)
		var wide := w * 0.5 - 0.002
		_ws._box(Vector3(wide, h - 0.004, 0.024), Vector3(-s * wide * 0.5, 0, 0.012), paint, leaf, 0.003)
		_ws._box(Vector3(wide - 0.05, h - 0.06, 0.004), Vector3(-s * wide * 0.5, 0, -0.001), inside, leaf, 0.0)
		for y in [-0.55, 0.0, 0.55]:
			_ws._cylinder(0.010, 0.10, Vector3(0, y, 0.024), steel, leaf, -1.0, 10)
		doors.append(leaf)
	var handle := doors[1]
	_ws._box(Vector3(0.035, 0.17, 0.012), Vector3(-w * 0.5 + 0.055, 0.0, 0.030), steel, handle, 0.004)
	_ws._box(Vector3(0.022, 0.13, 0.022), Vector3(-w * 0.5 + 0.055, -0.015, 0.046), dark, handle, 0.005)
	# A sign on the other one: a flash in a triangle.
	_print(Vector2(0.20, 0.18), Vector3(w * 0.25, 0.32, 0.0255), Rect2(1240, 565, 155, 140), prints, doors[0])
	_ws._text("DISH 2", Vector3(w * 0.25, 0.14, 0.0255), 0.055, Color("e4e2d4"), doors[0])

	# A lamp on an arm, on a battery. You see it from far away.
	_ws._mesh(Shapes.tube([ARM, ARM + Vector3(0, 0.34, 0), ARM + Vector3(0, 0.44, 0.10), ARM + Vector3(0, 0.44, 0.44)], 0.014, 4, 8), steel, Vector3.ZERO, n)
	_ws._mesh(Shapes.lathe([[0.03, 0.05], [0.10, 0.0], [0.094, 0.0], [0.026, 0.044], [0.0, 0.044]], 18), paint, ARM + Vector3(0, 0.40, 0.46), n)
	var bulb := _ws._glow(Color("ffe2b0"))
	bulb.emission_energy_multiplier = 2.2
	_ws._ball(0.034, ARM + Vector3(0, 0.415, 0.46), bulb, n, 12)


## Opens the doors this far, in radians.
func swing(far: float) -> void:
	doors[0].rotation.y = -far
	doors[1].rotation.y = far


## Where a fuse sits in a socket,
static func in_socket(i: int) -> Vector3:
	return Vector3(SOCKETS[i].x, SOCKETS[i].y, PLATE + 0.034)


## in its clip, seen from the middle of the tray,
static func in_tray(i: int) -> Vector3:
	return Vector3(TRAY[i].x - tray_place().x, 0, 0.014)


## and where that hangs in the cabinet.
static func tray_place() -> Vector3:
	return Vector3((TRAY[0].x + TRAY[3].x) * 0.5, TRAY[0].y, PLATE + 0.004)


func _print(dims: Vector2, at: Vector3, cut: Rect2, prints: Material, parent: Node3D) -> void:
	_ws._mesh(Shapes.sheet(dims, _ws._portion(cut, SHEET), _ws._level, 1), prints, at, parent)


## Something round that faces you.
func _round(profile: Array, at: Vector3, m: Material, parent: Node3D, segs := 20) -> void:
	_ws._mesh(Shapes.lathe(profile, segs), m, at, parent).rotation.x = PI * 0.5


func _lamp_at(at: Vector3, c: Color, n: Node3D) -> StandardMaterial3D:
	var m := _ws._glow(c)
	_round([[0.0135, 0.0], [0.0135, 0.004], [0.010, 0.004]], at, _ws._mat(Color("8f999d"), 0.5), n, 14)
	_ws._ball(0.0095, at + Vector3(0, 0, 0.004), m, n, 10)
	return m


func _build_fuses(n: Node3D, prints: Material) -> void:
	var china := _ws._mat(Color("d6d1c0"), 0.35)
	var white := _ws._mat(Color("dedbd0"), 0.35)
	var brown := _ws._mat(Color("2a1f18"), 0.4)
	var ring := _ws._mat(Color("a98a4a"), 0.3)
	for i in SOCKETS.size():
		var at := Vector3(SOCKETS[i].x, SOCKETS[i].y, PLATE)
		_ws._box(Vector3(0.094, 0.125, 0.030), at + Vector3(0, 0, 0.015), china, n, 0.006)
		_round([[0.0375, 0.0], [0.0350, 0.010], [0.0310, 0.010], [0.0300, 0.002], [0.0, 0.002]], at + Vector3(0, 0, 0.0295), china, n)
		_round([[0.0300, 0.0], [0.0, 0.0002]], at + Vector3(0, 0, 0.0322), brown, n)
		_round([[0.008, 0.0], [0.0, 0.002]], at + Vector3(0, 0, 0.0325), ring, n, 12)
		_print(Vector2(0.094, 0.0376), at + Vector3(0, -0.088, 0.002), Rect2(i * FUSE_LABEL.x, 640, FUSE_LABEL.x, FUSE_LABEL.y), prints, n)
		fuse_lamps.append(_lamp_at(at + Vector3(0, 0.100, 0), Color("5fe87c"), n))
		# The one that blew: its window is black, and the dot has dropped off.
		var old := _build_cap(n, white, Color("15110e"))
		old.position = in_socket(i)
		blown.append(old)
	# Where the tray for the spares goes: two hooks below, a spring on each side, and paint that it has kept clean.
	var middle := tray_place()
	var steel := _ws._mat(Color("8f999d"), 0.5)
	_ws._box(Vector3(0.44, 0.116, 0.002), Vector3(middle.x, middle.y, PLATE + 0.001), _ws._mat(Color("8f928b"), 0.6), n, 0.0)
	for s: float in [-1.0, 1.0]:
		_ws._box(Vector3(0.030, 0.003, 0.030), Vector3(middle.x + s * 0.11, middle.y - 0.0655, PLATE + 0.015), steel, n, 0.0)
		_ws._box(Vector3(0.003, 0.050, 0.034), Vector3(middle.x + s * 0.2305, middle.y, PLATE + 0.017), steel, n, 0.0)
	build_tray(n)
	for i in Power.SPARES.size():
		var at := Vector3(TRAY[i].x, TRAY[i].y, PLATE)
		_print(Vector2(0.094, 0.0376), at + Vector3(0, -0.088, 0.002), Rect2((3 + i) * FUSE_LABEL.x, 640, FUSE_LABEL.x, FUSE_LABEL.y), prints, n)


## The tray, with a rim and a clip for each spare, and the spares.
func build_tray(n: Node3D) -> void:
	tray = Node3D.new()
	n.add_child(tray)
	_ws._moving.append(tray)
	var grey := _ws._mat(Color("6c706c"), 0.5)
	_ws._box(Vector3(0.45, 0.125, 0.010), Vector3(0, 0, 0.005), grey, tray, 0.003)
	for s: float in [-1.0, 1.0]:
		_ws._box(Vector3(0.45, 0.004, 0.026), Vector3(0, s * 0.0605, 0.013), grey, tray, 0.001)
		_ws._box(Vector3(0.004, 0.125, 0.026), Vector3(s * 0.223, 0, 0.013), grey, tray, 0.001)
	for i in Power.SPARES.size():
		_round([[0.036, 0.0], [0.036, 0.004], [0.029, 0.004], [0.028, 0.001], [0.0, 0.001]], in_tray(i) - Vector3(0, 0, 0.004), _ws._mat(Color("3a3e40"), 0.5), tray)
		spares.append(_build_cap(n, _ws._mat(Color("dedbd0"), 0.35), COLORS[i], "%d" % Power.SPARES[i]))
	put_tray(Transform3D(Basis.IDENTITY, tray_place()))


## Moves the tray, with all of the spares in it.
func put_tray(at: Transform3D) -> void:
	tray.transform = at
	for i in spares.size():
		spares[i].transform = at.translated_local(in_tray(i))


## A cap that screws into a socket, with a window in it: behind that is a dot in the colour of its size.
func _build_cap(under: Node3D, white: Material, dot: Color, size := "") -> Node3D:
	var n := Node3D.new()
	under.add_child(n)
	_ws._moving.append(n)
	_round([[0.024, 0.0], [0.0285, 0.006], [0.0285, 0.030], [0.0250, 0.036], [0.0190, 0.036], [0.0175, 0.031]], Vector3.ZERO, white, n)
	_round([[0.0175, 0.0], [0.0, 0.0008]], Vector3(0, 0, 0.0312), _ws._mat(dot, 0.35), n)
	for i in 10:  # grooves for your fingers
		var a := i * TAU / 10.0
		_ws._box(Vector3(0.003, 0.003, 0.020), Vector3(cos(a) * 0.0285, sin(a) * 0.0285, 0.018), _ws._mat(Color("b5b1a4"), 0.4), n, 0.0).rotation.z = a
	if size:
		_ws._text(size, Vector3(0, 0, 0.0324), 0.019, Color("f0eee4"), n)
	return n


func _build_levers(n: Node3D, prints: Material) -> void:
	var dark := _ws._mat(Color("26282b"), 0.5)
	var steel := _ws._mat(Color("8f999d"), 0.5)
	for i in Power.LEVERS.size():
		var at := Vector3((i - 2) * 0.205, LEVER_Y, PLATE)
		_ws._box(Vector3(0.105, 0.170, 0.034), at + Vector3(0, 0, 0.017), dark, n, 0.006)
		_ws._box(Vector3(0.024, 0.120, 0.002), at + Vector3(0, 0, 0.0345), _ws._mat(Color("0b0c0d")), n, 0.0)
		_print(Vector2(0.186, 0.0465), at + Vector3(0, -0.168, 0.002), Rect2(i * LEVER_LABEL.x, 575, LEVER_LABEL.x, LEVER_LABEL.y), prints, n)
		lever_lamps[Power.LEVERS[i]] = _lamp_at(at + Vector3(0, 0.118, 0), Color("ffb04a"), n)
		var handle := Node3D.new()
		n.add_child(handle)
		_ws._moving.append(handle)
		handle.position = at + Vector3(0, 0, 0.022)
		_ws._rod(Vector3.ZERO, Vector3(0, 0, 0.062), 0.0075, steel, handle)
		_ws._ball(0.019, Vector3(0, 0, 0.070), _ws._mat(Color("8f2f28") if Power.LEVERS[i] == "MAIN" else Color("1c1e20"), 0.4), handle, 14)
		handle.rotation.x = 0.62
		handles[Power.LEVERS[i]] = handle


static func _draw_sheet(c: Control, ws: Workshop) -> void:
	var ink := Workshop.PRINT
	var red := Color("a8322a")
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Workshop.SIGN_WHITE)
	# What hangs on each fuse.
	ws._centred(c, "FUSES", 62, CARD.x, 44, ink)
	c.draw_line(Vector2(34, 82), Vector2(666, 82), ink, 3.0)
	for i in Power.LOADS.size():
		var y := 132.0 + i * 112.0
		c.draw_rect(Rect2(34, y - 34, 74, 48), ink)
		ws._write(c, "F%d" % (i + 1), Vector2(46, y + 2), 34, Workshop.SIGN_WHITE)
		ws._write(c, Power.LOADS[i][0], Vector2(130, y + 2), 34, ink)
		for k in Power.LOADS[i][1].size():
			var load_: Array = Power.LOADS[i][1][k]
			ws._write(c, load_[0], Vector2(130 + k * 182, y + 40), 28, ink)
			ws._write(c, "%d A" % load_[1], Vector2(130 + k * 182, y + 72), 32, red)
	c.draw_line(Vector2(34, 448), Vector2(666, 448), ink, 3.0)
	ws._centred(c, "Add up what hangs on each. Take the", 484, CARD.x, 27, ink)
	ws._centred(c, "smallest fuse that can carry all of it.", 520, CARD.x, 27, ink)

	# How to start.
	ws._centred(c, "STARTING UP", 62, CARD.x, 44, ink, CARD.x)
	c.draw_line(Vector2(734, 82), Vector2(1366, 82), ink, 3.0)
	var rules := ["Nothing works before the main switch.", "Cool the receiver before you", "switch it on.", "Do not let go of the brake before", "the receiver is running.", "Never drive with the brake on."]
	var line := 0
	for i in rules.size():
		if not i in [2, 4]:
			line += 1
			c.draw_circle(Vector2(750, 125 + i * 48 + line * 12), 7.0, red, true, -1.0, true)
		ws._write(c, rules[i], Vector2(776, 136 + i * 48 + line * 12), 32, ink)
	Workshop.scrawl(c, "trips if you get it wrong!", Vector2(776, 520), 30.0, Workshop.RED_PEN)

	for i in Power.LEVERS.size():
		var r := Rect2(Vector2(i * LEVER_LABEL.x, 575), LEVER_LABEL)
		c.draw_rect(r.grow(-2), Color("dcd8ca"))
		ws._centred(c, "BRAKE OFF" if Power.LEVERS[i] == "BRAKE" else Power.LEVERS[i], r.position.y + 42, r.size.x, 34, red if Power.LEVERS[i] == "MAIN" else ink, r.position.x)
	for i in 7:
		var r := Rect2(Vector2(i * FUSE_LABEL.x, 640), FUSE_LABEL)
		c.draw_rect(r.grow(-2), Color("dcd8ca"))
		ws._centred(c, "F%d" % (i + 1) if i < 3 else "%d A" % Power.SPARES[i - 3], r.position.y + 45, r.size.x, 40, ink, r.position.x)
	c.draw_rect(Rect2(850, 720, 540, 51), Color("b9bbb2"))
	ws._centred(c, "SPARE FUSES", 758, 540, 34, ink, 850)
	# Danger.
	c.draw_rect(Rect2(1240, 565, 155, 140), Color("c9a832"))
	var tip := Vector2(1317, 575)
	c.draw_colored_polygon(PackedVector2Array([tip, tip + Vector2(68, 120), tip + Vector2(-68, 120)]), ink)
	c.draw_colored_polygon(PackedVector2Array([tip + Vector2(0, 20), tip + Vector2(52, 110), tip + Vector2(-52, 110)]), Color("c9a832"))
	c.draw_colored_polygon(PackedVector2Array([tip + Vector2(6, 38), tip + Vector2(-16, 78), tip + Vector2(0, 78), tip + Vector2(-6, 106), tip + Vector2(16, 66), tip + Vector2(0, 66)]), ink)
