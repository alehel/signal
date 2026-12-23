class_name Power
extends RefCounted
## The cabinet at the foot of the big dish, where its power comes in. When that fails, you have to
## put it right: find a fuse for each of the three that blew, and then start everything up again,
## in the right order. All you need to know is on the two cards inside.
##
## It stands on the gravel in front of the dish; how you get there is in grounds.gd. In here, x and y
## are along its front and up from the ground, and +Z leads out of it, towards you.

signal restored

const AT := Vector2(-25.0, -91.6)       ## The middle of its front: x and z.
const SIZE := Vector3(1.16, 1.50, 0.34)
const FOOT := 0.34                      ## The plinth it stands on.
const PLATE := -0.10                    ## How far in everything is mounted.
const OPEN := 2.05                      ## How far its two doors open, in radians.
const OPEN_SEC := 0.9

## What hangs on each fuse, in amperes. The smallest that carries the sum is the right one.
const LOADS := [["Cooler", [["compressor", 7], ["fan", 5]]], ["Receiver", [["amplifier", 4], ["clock", 3], ["heater", 2]]], ["Drives", [["turning", 11], ["tipping", 6]]]]
const SPARES := [10, 16, 20, 25]
const COLORS := [Color("a02c20"), Color("5c5a55"), Color("2f5d9a"), Color("c9a227")]  ## Of each size, as on real ones.
const SOCKETS: Array[Vector2] = [Vector2(-0.42, 1.165), Vector2(-0.26, 1.165), Vector2(-0.10, 1.165)]
const TRAY: Array[Vector2] = [Vector2(0.13, 1.165), Vector2(0.24, 1.165), Vector2(0.35, 1.165), Vector2(0.46, 1.165)]
const LEVERS := ["DRIVES", "RECEIVER", "MAIN", "BRAKE", "COOLER"]  ## From left to right,
const ORDER := ["MAIN", "COOLER", "RECEIVER", "BRAKE", "DRIVES"]   ## and in the order that works.
const LEVER_Y := 0.80
const HAND := -1           ## Places for a spare fuse: in your hand, in the tray,
const IN_TRAY := -2        ## or the number of a socket.
const WARN_SEC := 2.5

const SHEET := Vector2i(1400, 780)
const CARD := Vector2(700, 560)         ## Two of these, side by side.
const LEVER_LABEL := Vector2(240, 60)
const FUSE_LABEL := Vector2(150, 60)

var is_on := true:
	set(v):
		is_on = v
		_show_lamps()
var is_open := false
var held := IN_TRAY        ## The number of the spare in your hand, or IN_TRAY for none.
var places := [IN_TRAY, IN_TRAY, IN_TRAY, IN_TRAY]
var up: Array[String] = []  ## The levers that are up, in the order you put them there.

var _st: Station
var _root: Node3D
var _doors: Array[Node3D] = []
var _part := 0.0
var _spares: Array[Node3D] = []
var _blown: Array[Node3D] = []
var _handles := {}
var _fuse_lamps: Array[StandardMaterial3D] = []
var _lever_lamps := {}
var _warned := 0.0        ## Seconds that the lamps still show which fuse is wrong,
var _wrong: Array[int] = []  ## and which.


func _init(station: Station) -> void:
	_st = station


func nodes() -> Array[Node3D]:
	return [_root]


# --- building it ---

func build() -> void:
	_root = Node3D.new()
	_st.add_child(_root)
	_root.position = Vector3(AT.x, _st.height_at(AT), AT.y)
	var paint := _st._mat(Color("7d8a88"), 0.5)
	var inside := _st._mat(Color("4d514e"), 0.6)
	var plate := _st._mat(Color("b9bbb2"), 0.5)
	var stone := _st._mat(Color("8b8c86"))
	var dark := _st._mat(Color("17191a"))
	var steel := _st._mat(Color("8f999d"), 0.5)
	var w := SIZE.x
	var h := SIZE.y
	var mid := FOOT + h * 0.5
	_st._box(Vector3(w + 0.16, FOOT + 0.4, SIZE.z + 0.16), Vector3(0, FOOT * 0.5 - 0.2, -SIZE.z * 0.5), stone, _root, 0.012)
	# The case, open in front, with a roof that throws off the rain.
	_st._box(Vector3(w, h, 0.02), Vector3(0, mid, -SIZE.z + 0.01), paint, _root, 0.0)
	for x in [-1.0, 1.0]:
		_st._box(Vector3(0.02, h, SIZE.z), Vector3(x * (w * 0.5 - 0.01), mid, -SIZE.z * 0.5), paint, _root, 0.002)
	for y in [FOOT + 0.01, FOOT + h - 0.01]:
		_st._box(Vector3(w, 0.02, SIZE.z), Vector3(0, y, -SIZE.z * 0.5), paint, _root, 0.002)
	_st._box(Vector3(w + 0.10, 0.03, SIZE.z + 0.14), Vector3(0, FOOT + h + 0.012, -SIZE.z * 0.5 + 0.03), paint, _root, 0.006)
	_st._box(Vector3(w - 0.04, h - 0.04, 0.01), Vector3(0, mid, PLATE - 0.005), plate, _root, 0.0)

	var prints := _st._drawn(SHEET, _draw_sheet, true, 2)
	for i in 2:
		var at := Vector3((i * 2 - 1) * 0.275, 1.575, PLATE)
		_st._box(Vector3(0.512, 0.412, 0.004), at + Vector3(0, 0, 0.002), dark, _root, 0.0)
		_print(Vector2(0.50, 0.40), at + Vector3(0, 0, 0.0052), Rect2(i * CARD.x, 0, CARD.x, CARD.y), prints)
	_print(Vector2(0.44, 0.0415), Vector3(0.295, 1.300, PLATE + 0.002), Rect2(850, 720, 540, 51), prints)

	_build_fuses(prints)
	_build_levers(prints)

	# Its two doors.
	for s: float in [-1.0, 1.0]:
		var leaf := Node3D.new()
		_root.add_child(leaf)
		_st._moving.append(leaf)
		leaf.position = Vector3(s * w * 0.5, mid, 0.004)
		var wide := w * 0.5 - 0.002
		_st._box(Vector3(wide, h - 0.004, 0.024), Vector3(-s * wide * 0.5, 0, 0.012), paint, leaf, 0.003)
		_st._box(Vector3(wide - 0.05, h - 0.06, 0.004), Vector3(-s * wide * 0.5, 0, -0.001), inside, leaf, 0.0)
		for y in [-0.55, 0.0, 0.55]:
			_st._cylinder(0.010, 0.10, Vector3(0, y, 0.024), steel, leaf, -1.0, 10)
		_doors.append(leaf)
	var handle := _doors[1]
	_st._box(Vector3(0.035, 0.17, 0.012), Vector3(-w * 0.5 + 0.055, 0.0, 0.030), steel, handle, 0.004)
	_st._box(Vector3(0.022, 0.13, 0.022), Vector3(-w * 0.5 + 0.055, -0.015, 0.046), dark, handle, 0.005)
	# A sign on the other one: a flash in a triangle.
	_print(Vector2(0.20, 0.18), Vector3(w * 0.25, 0.32, 0.0255), Rect2(1240, 565, 155, 140), prints, _doors[0])
	_st._text("DISH 2", Vector3(w * 0.25, 0.14, 0.0255), 0.055, Color("e4e2d4"), _doors[0]).layers = Station.OUTSIDE

	# A lamp on an arm, on a battery. You see it from far away.
	var arm := Vector3(0.36, FOOT + h + 0.02, -0.12)
	_st._mesh(Shapes.tube([arm, arm + Vector3(0, 0.34, 0), arm + Vector3(0, 0.44, 0.10), arm + Vector3(0, 0.44, 0.44)], 0.014, 4, 8), steel, Vector3.ZERO, _root)
	_st._mesh(Shapes.lathe([[0.03, 0.05], [0.10, 0.0], [0.094, 0.0], [0.026, 0.044], [0.0, 0.044]], 18), paint, arm + Vector3(0, 0.40, 0.46), _root)
	var bulb := _st._glow(Color("ffe2b0"))
	bulb.emission_energy_multiplier = 2.2
	_st._ball(0.034, arm + Vector3(0, 0.415, 0.46), bulb, _root, 12)
	Grounds.lamp(_st, _root.position + arm + Vector3(-0.22, 0.10, 0.80), 0.95, 5.5)
	_place_fuses()
	_show_lamps()


func _print(dims: Vector2, at: Vector3, cut: Rect2, prints: Material, parent: Node3D = null) -> void:
	_st._mesh(Shapes.sheet(dims, _st._portion(cut, SHEET), _st._level, 1), prints, at, parent if parent else _root)


## Something round that faces you.
func _round(profile: Array, at: Vector3, m: Material, parent: Node3D, segs := 20) -> void:
	_st._mesh(Shapes.lathe(profile, segs), m, at, parent).rotation.x = PI * 0.5


func _lamp_at(at: Vector3, c: Color) -> StandardMaterial3D:
	var m := _st._glow(c)
	_round([[0.0135, 0.0], [0.0135, 0.004], [0.010, 0.004]], at, _st._mat(Color("8f999d"), 0.5), _root, 14)
	_st._ball(0.0095, at + Vector3(0, 0, 0.004), m, _root, 10)
	return m


func _build_fuses(prints: Material) -> void:
	var china := _st._mat(Color("d6d1c0"), 0.35)
	var white := _st._mat(Color("dedbd0"), 0.35)
	var brown := _st._mat(Color("2a1f18"), 0.4)
	var ring := _st._mat(Color("a98a4a"), 0.3)
	for i in SOCKETS.size():
		var at := Vector3(SOCKETS[i].x, SOCKETS[i].y, PLATE)
		_st._box(Vector3(0.094, 0.125, 0.030), at + Vector3(0, 0, 0.015), china, _root, 0.006)
		_round([[0.0375, 0.0], [0.0350, 0.010], [0.0310, 0.010], [0.0300, 0.002], [0.0, 0.002]], at + Vector3(0, 0, 0.0295), china, _root)
		_round([[0.0300, 0.0], [0.0, 0.0002]], at + Vector3(0, 0, 0.0322), brown, _root)
		_round([[0.008, 0.0], [0.0, 0.002]], at + Vector3(0, 0, 0.0325), ring, _root, 12)
		_print(Vector2(0.094, 0.0376), at + Vector3(0, -0.088, 0.002), Rect2(i * FUSE_LABEL.x, 640, FUSE_LABEL.x, FUSE_LABEL.y), prints)
		_fuse_lamps.append(_lamp_at(at + Vector3(0, 0.100, 0), Color("5fe87c")))
		# The one that blew: its window is black, and the dot has dropped off.
		var old := _build_cap(white, Color("15110e"))
		old.position = at + Vector3(0, 0, 0.034)
		_blown.append(old)
	# The tray for the spares, with a clip for each.
	var middle := (TRAY[0] + TRAY[3]) * 0.5
	_st._box(Vector3(0.45, 0.125, 0.012), Vector3(middle.x, middle.y, PLATE + 0.006), _st._mat(Color("6c706c"), 0.5), _root, 0.004)
	for i in SPARES.size():
		var at := Vector3(TRAY[i].x, TRAY[i].y, PLATE + 0.012)
		_round([[0.036, 0.0], [0.036, 0.004], [0.029, 0.004], [0.028, 0.001], [0.0, 0.001]], at, _st._mat(Color("3a3e40"), 0.5), _root)
		_print(Vector2(0.094, 0.0376), at + Vector3(0, -0.088, -0.010), Rect2((3 + i) * FUSE_LABEL.x, 640, FUSE_LABEL.x, FUSE_LABEL.y), prints)
		_spares.append(_build_cap(white, COLORS[i], "%d" % SPARES[i]))


## A cap that screws into a socket, with a window in it: behind that is a dot in the colour of its size.
func _build_cap(white: Material, dot: Color, size := "") -> Node3D:
	var n := Node3D.new()
	_root.add_child(n)
	_st._moving.append(n)
	_round([[0.024, 0.0], [0.0285, 0.006], [0.0285, 0.030], [0.0250, 0.036], [0.0190, 0.036], [0.0175, 0.031]], Vector3.ZERO, white, n)
	_round([[0.0175, 0.0], [0.0, 0.0008]], Vector3(0, 0, 0.0312), _st._mat(dot, 0.35), n)
	for i in 10:  # grooves for your fingers
		var a := i * TAU / 10.0
		_st._box(Vector3(0.003, 0.003, 0.020), Vector3(cos(a) * 0.0285, sin(a) * 0.0285, 0.018), _st._mat(Color("b5b1a4"), 0.4), n, 0.0).rotation.z = a
	if size:
		_st._text(size, Vector3(0, 0, 0.0324), 0.019, Color("f0eee4"), n).layers = Station.OUTSIDE
	return n


func _build_levers(prints: Material) -> void:
	var dark := _st._mat(Color("26282b"), 0.5)
	var steel := _st._mat(Color("8f999d"), 0.5)
	for i in LEVERS.size():
		var at := Vector3((i - 2) * 0.205, LEVER_Y, PLATE)
		_st._box(Vector3(0.105, 0.170, 0.034), at + Vector3(0, 0, 0.017), dark, _root, 0.006)
		_st._box(Vector3(0.024, 0.120, 0.002), at + Vector3(0, 0, 0.0345), _st._mat(Color("0b0c0d")), _root, 0.0)
		_print(Vector2(0.186, 0.0465), at + Vector3(0, -0.168, 0.002), Rect2(i * LEVER_LABEL.x, 575, LEVER_LABEL.x, LEVER_LABEL.y), prints)
		_lever_lamps[LEVERS[i]] = _lamp_at(at + Vector3(0, 0.118, 0), Color("ffb04a"))
		var n := Node3D.new()
		_root.add_child(n)
		_st._moving.append(n)
		n.position = at + Vector3(0, 0, 0.022)
		_st._rod(Vector3.ZERO, Vector3(0, 0, 0.062), 0.0075, steel, n)
		_st._ball(0.019, Vector3(0, 0, 0.070), _st._mat(Color("8f2f28") if LEVERS[i] == "MAIN" else Color("1c1e20"), 0.4), n, 14)
		n.rotation.x = 0.62
		_handles[LEVERS[i]] = n


func _draw_sheet(c: Control) -> void:
	var ink := Station.PRINT
	var red := Color("a8322a")
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Station.SIGN_WHITE)
	# What hangs on each fuse.
	_st._centred(c, "FUSES", 62, CARD.x, 44, ink)
	c.draw_line(Vector2(34, 82), Vector2(666, 82), ink, 3.0)
	for i in LOADS.size():
		var y := 132.0 + i * 112.0
		c.draw_rect(Rect2(34, y - 34, 74, 48), ink)
		_st._write(c, "F%d" % (i + 1), Vector2(46, y + 2), 34, Station.SIGN_WHITE)
		_st._write(c, LOADS[i][0], Vector2(130, y + 2), 34, ink)
		for k in LOADS[i][1].size():
			var load_: Array = LOADS[i][1][k]
			_st._write(c, load_[0], Vector2(130 + k * 182, y + 40), 28, ink)
			_st._write(c, "%d A" % load_[1], Vector2(130 + k * 182, y + 72), 32, red)
	c.draw_line(Vector2(34, 448), Vector2(666, 448), ink, 3.0)
	_st._centred(c, "Add up what hangs on each. Take the", 484, CARD.x, 27, ink)
	_st._centred(c, "smallest fuse that can carry all of it.", 520, CARD.x, 27, ink)

	# How to start.
	_st._centred(c, "STARTING UP", 62, CARD.x, 44, ink, CARD.x)
	c.draw_line(Vector2(734, 82), Vector2(1366, 82), ink, 3.0)
	var rules := ["Nothing works before the main switch.", "Cool the receiver before you", "switch it on.", "Do not let go of the brake before", "the receiver is running.", "Never drive with the brake on."]
	var line := 0
	for i in rules.size():
		if not i in [2, 4]:
			line += 1
			c.draw_circle(Vector2(750, 125 + i * 48 + line * 12), 7.0, red, true, -1.0, true)
		_st._write(c, rules[i], Vector2(776, 136 + i * 48 + line * 12), 32, ink)
	Station.scrawl(c, "trips if you get it wrong!", Vector2(776, 520), 30.0, Station.RED_PEN)

	for i in LEVERS.size():
		var r := Rect2(Vector2(i * LEVER_LABEL.x, 575), LEVER_LABEL)
		c.draw_rect(r.grow(-2), Color("dcd8ca"))
		_st._centred(c, "BRAKE OFF" if LEVERS[i] == "BRAKE" else LEVERS[i], r.position.y + 42, r.size.x, 34, red if LEVERS[i] == "MAIN" else ink, r.position.x)
	for i in 7:
		var r := Rect2(Vector2(i * FUSE_LABEL.x, 640), FUSE_LABEL)
		c.draw_rect(r.grow(-2), Color("dcd8ca"))
		_st._centred(c, "F%d" % (i + 1) if i < 3 else "%d A" % SPARES[i - 3], r.position.y + 45, r.size.x, 40, ink, r.position.x)
	c.draw_rect(Rect2(850, 720, 540, 51), Color("b9bbb2"))
	_st._centred(c, "SPARE FUSES", 758, 540, 34, ink, 850)
	# Danger.
	c.draw_rect(Rect2(1240, 565, 155, 140), Color("c9a832"))
	var tip := Vector2(1317, 575)
	c.draw_colored_polygon(PackedVector2Array([tip, tip + Vector2(68, 120), tip + Vector2(-68, 120)]), ink)
	c.draw_colored_polygon(PackedVector2Array([tip + Vector2(0, 20), tip + Vector2(52, 110), tip + Vector2(-52, 110)]), Color("c9a832"))
	c.draw_colored_polygon(PackedVector2Array([tip + Vector2(6, 38), tip + Vector2(-16, 78), tip + Vector2(0, 78), tip + Vector2(-6, 106), tip + Vector2(16, 66), tip + Vector2(0, 66)]), ink)


# --- the state of it ---

## The power fails: three fuses are gone, and every lever has dropped.
func fail() -> void:
	is_open = false
	_part = 0.0
	held = IN_TRAY
	places = [IN_TRAY, IN_TRAY, IN_TRAY, IN_TRAY]
	up.clear()
	_warned = 0.0
	for old in _blown:
		old.visible = true
	is_on = false
	_place_fuses()


## Everything as it should be, without you.
func mend() -> void:
	for old in _blown:
		old.visible = false
	places = [1, 0, 2, IN_TRAY]
	up.assign(ORDER)
	is_on = true
	_place_fuses()


static func load_on(socket: int) -> int:
	return LOADS[socket][1].reduce(func(sum: int, it: Array) -> int: return sum + it[1], 0)


## The number of the spare that belongs in a socket.
static func right_spare(socket: int) -> int:
	for i in SPARES.size():
		if SPARES[i] >= load_on(socket):
			return i
	return -1


func _in_socket(socket: int) -> int:
	return places.find(socket)


func _place_fuses() -> void:
	for i in _spares.size():
		_spares[i].visible = true
		if places[i] == IN_TRAY:
			_spares[i].transform = Transform3D(Basis.IDENTITY, Vector3(TRAY[i].x, TRAY[i].y, PLATE + 0.014))
		elif places[i] != HAND:
			_spares[i].transform = Transform3D(Basis.IDENTITY, Vector3(SOCKETS[places[i]].x, SOCKETS[places[i]].y, PLATE + 0.034))


func _show_lamps() -> void:
	for i in _fuse_lamps.size():
		var m := _fuse_lamps[i]
		var c := Station.RED if i in _wrong else Color("5fe87c")
		m.albedo_color = c * 0.3
		m.emission = c
		m.emission_energy_multiplier = 1.4 if _warned > 0.0 or "MAIN" in up else 0.05
	for lever: String in _lever_lamps:
		_lever_lamps[lever].emission_energy_multiplier = 1.4 if lever in up else 0.05


# --- using it ---

func things() -> Array:
	if is_on:
		return []
	if not is_open:
		return ["cabinet doors"]
	var all := []
	for i in SOCKETS.size():
		all.append("socket %d" % i)
	for i in SPARES.size():
		all.append("spare %d" % i)
	for lever: String in LEVERS:
		all.append("lever " + lever)
	return all


func has(thing: String) -> bool:
	return thing == "cabinet doors" or thing.begins_with("socket ") or thing.begins_with("spare ") or thing.begins_with("lever ")


func box(thing: String) -> AABB:
	var at := Vector3(0, FOOT + SIZE.y * 0.5, 0.03)
	var half := Vector3(SIZE.x * 0.5, SIZE.y * 0.5, 0.03)
	if thing.begins_with("lever "):
		at = Vector3((LEVERS.find(thing.trim_prefix("lever ")) - 2) * 0.205, LEVER_Y, PLATE + 0.045)
		half = Vector3(0.065, 0.105, 0.03)
	elif thing != "cabinet doors":
		var spot: Vector2 = (SOCKETS if thing.begins_with("socket ") else TRAY)[int(thing[-1])]
		# Not as deep as they are, or one would be in front of the next, seen from the side.
		at = Vector3(spot.x, spot.y, PLATE + 0.03)
		half = Vector3(0.050, 0.065, 0.01)
	return AABB(_root.position + at - half, half * 2.0)


## Uses one of them. Returns what happened: "doors", "take", "put", "stuck", "lever", "trip" or "on".
func use(thing: String) -> String:
	if thing == "cabinet doors":
		is_open = true
		return "doors"
	if thing.begins_with("lever "):
		return _pull(thing.trim_prefix("lever "))
	if up:
		return "stuck"  # not with the power on
	var i := int(thing[-1])
	if thing.begins_with("spare "):
		if places[i] == IN_TRAY:
			_put_back()
			_take(i)
			return "take"
		if held == IN_TRAY:
			return "stuck"  # that clip is empty, and so is your hand
		_put_back()
		return "put"
	var here := _in_socket(i)
	if held != IN_TRAY:
		_blown[i].visible = false
		places[held] = i
		held = IN_TRAY
		if here >= 0:
			_take(here)
		_place_fuses()
		return "put"
	if here >= 0:
		_take(here)
		return "take"
	if _blown[i].visible:
		_blown[i].visible = false  # into your pocket
		return "take"
	return "stuck"


func _take(i: int) -> void:
	held = i
	places[i] = HAND
	_place_fuses()


func _put_back() -> void:
	if held != IN_TRAY:
		places[held] = IN_TRAY
		held = IN_TRAY
		_place_fuses()


## A lever goes up if it is its turn, and otherwise all of them drop.
func _pull(lever: String) -> String:
	if lever in up or lever != ORDER[up.size()]:
		up.clear()
		_show_lamps()
		return "trip"
	if lever == "MAIN":
		_wrong.clear()
		for i in SOCKETS.size():
			if _in_socket(i) != right_spare(i):
				_wrong.append(i)
		if _wrong:
			_warned = WARN_SEC
			_show_lamps()
			return "trip"
	up.append(lever)
	_show_lamps()
	if up.size() < ORDER.size():
		return "lever"
	is_on = true
	restored.emit()
	return "on"


## Moves what is on its way. `eyes` is where you look from: a fuse in your hand goes with you.
func run(delta: float, eyes: Transform3D) -> void:
	_part = move_toward(_part, float(is_open), delta / OPEN_SEC)
	var far := smoothstep(0.0, 1.0, _part) * OPEN
	if _doors[0].rotation.y != -far:
		_doors[0].rotation.y = -far
		_doors[1].rotation.y = far
	for lever: String in _handles:
		_handles[lever].rotation.x = lerpf(_handles[lever].rotation.x, -0.62 if lever in up else 0.62, 1.0 - exp(-16.0 * delta))
	if _warned > 0.0:
		_warned -= delta
		if _warned <= 0.0:
			_wrong.clear()
			_show_lamps()
	if held != IN_TRAY:
		_spares[held].transform = _root.transform.affine_inverse() * eyes * Transform3D(Basis.from_euler(Vector3(0.35, -0.25, 0.0)), Vector3(0.13, -0.125, -0.34))
