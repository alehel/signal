class_name ComputerKeyboard
extends RefCounted
## The keyboard of the computer, on its flip-out feet, with a cord that goes back along the desk. It follows an
## IBM Model M of the late 1980s with the Norwegian layout of 102 keys, but the maker is made up. The keys are
## the same in every language: reference/props/computer_keyboard/README.md has all about the real one.

const KEY := 0.01905  ## From one key to the next.
const RIM_SLOPE := 0.119  ## The case is this much higher at the back, per metre.
const LEFT := -11.375 * KEY  ## Left edge of the Esc key. The keys span 22.75 widths.
const KEY_PX := 80  ## Pixels per key in the sheet of lettering.
const SHEET := Vector2i(1820, 560)
const KEY_WHITE := Color("e8e3d2")
const KEY_GREY := Color("aaa590")
const NAV := 15.375  ## Column where Insert, Home and so on start.
const PAD := 18.75   ## Column where the number pad starts.
const LOCK_PANEL := Rect2(PAD, 0, 4, 1)  ## Where the lock lights are, in key widths.
## Runs of keys: [column, row, grey, legends], measured in key widths.
## A legend may be [legend, width], or [legend, width, height] for the tall keys.
## Arrows are drawn, not typed: the font has none.
const KEYS := [
	[0, 0, true, ["Esc"]],
	[2, 0, false, ["F1", "F2", "F3", "F4"]],
	[6.5, 0, true, ["F5", "F6", "F7", "F8"]],
	[11, 0, false, ["F9", "F10", "F11", "F12"]],
	[0, 2, false, ["§\n|", "!\n1", "\"\n2", "#\n3", "¤\n4", "%\n5", "&\n6", "/\n7", "(\n8", ")\n9", "=\n0", "?\n+", "`\n\\"]],
	[13, 2, true, [["←", 2]]],
	[0, 3, true, [["Tab", 1.5]]],
	[1.5, 3, false, ["Q", "W", "E", "R", "T", "Y", "U", "I", "O", "P", "Å", "^\n¨"]],
	[13.75, 3, true, [["↵", 1.25, 2]]],
	[0, 4, true, [["Caps\nLock", 1.75]]],
	[1.75, 4, false, ["A", "S", "D", "F", "G", "H", "J", "K", "L", "Ø", "Æ", "*\n'"]],
	[0, 5, true, [["⇧", 1.25]]],
	[1.25, 5, false, [">\n<", "Z", "X", "C", "V", "B", "N", "M", ";\n,", ":\n.", "_\n-"]],
	[12.25, 5, true, [["⇧", 2.75]]],
	[0, 6, true, [["Ctrl", 1.5]]],
	[2.5, 6, true, [["Alt", 1.5]]],
	[4, 6, false, [["", 7]]],
	[11, 6, true, [["Alt Gr", 1.5]]],
	[13.5, 6, true, [["Ctrl", 1.5]]],
	[NAV, 0, true, ["Print\nScreen", "Scroll\nLock", "Pause"]],
	[NAV, 2, true, ["Insert", "Home", "Page\nUp"]],
	[NAV, 3, true, ["Delete", "End", "Page\nDown"]],
	[NAV + 1, 5, true, ["↑"]],
	[NAV, 6, true, ["←", "↓", "→"]],
	[PAD, 2, true, ["Num\nLock", "/", "*", "-"]],
	[PAD, 3, false, ["7\nHome", "8\n↑", "9\nPgUp"]],
	[PAD, 4, false, ["4\n←", "5", "6\n→"]],
	[PAD, 5, false, ["1\nEnd", "2\n↓", "3\nPgDn"]],
	[PAD, 6, false, [["0\nIns", 2], ",\nDel"]],
	[PAD + 3, 3, true, [["+", 1, 2]]],
	[PAD + 3, 5, true, [["Enter", 1, 2]]],
]
## What is printed small on the side of a key that faces you, by its column and row. It is typed with Alt Gr,
## but for the last two.
const FRONTS := {Vector2(2, 2): "@", Vector2(3, 2): "£", Vector2(4, 2): "$", Vector2(7, 2): "{", Vector2(8, 2): "[", Vector2(9, 2): "]",
	Vector2(10, 2): "}", Vector2(12, 2): "´", Vector2(12.5, 3): "~", Vector2(NAV, 0): "SysRq", Vector2(NAV + 2, 0): "Break"}
const FRONT_CUT := Rect2(8, 84, 64, 24)  ## Where that is in the sheet, in pixels from the key's column: in the row without keys.
## The openings the keys stand in, in key widths.
const WELLS: Array[Rect2] = [
	Rect2(0, 0, 1, 1), Rect2(2, 0, 4, 1), Rect2(6.5, 0, 4, 1), Rect2(11, 0, 4, 1), Rect2(NAV, 0, 3, 1),
	Rect2(0, 2, 15, 4), Rect2(0, 6, 1.5, 1), Rect2(2.5, 6, 10, 1), Rect2(13.5, 6, 1.5, 1),
	Rect2(NAV, 2, 3, 2), Rect2(NAV + 1, 5, 1, 1), Rect2(NAV, 6, 3, 1), Rect2(PAD, 2, 4, 5),
]

var num_lock: StandardMaterial3D  ## The lamp for Num Lock. It is lit while the computer is on.
var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var kb := Node3D.new()
	n.add_child(kb)
	var tilt := deg_to_rad(6)  # on its flip-out feet
	kb.position.y = 0.105 * sin(tilt)
	kb.rotation.x = tilt
	var pebble := _ws._mat(Color("a5a192"), 0.6)  # greyer than it will look under the warm lamp
	var line := _ws._mat(Color("6d6552"))
	_ws._quad(Vector2(0.64, 0.33), Vector3(0, 0.0012, 0), _ws._blob, n).rotation.x = -PI * 0.5

	# The top shell, as cross-sections from back to front: a rim that slopes down
	# towards you, round a sunken deck that curves with the rows of keys.
	var depths := [-0.105, -0.105, -0.103, -0.08, -0.061, -0.060, -0.045, -0.03, -0.015, 0.0, 0.015, 0.03, 0.045, 0.06, 0.075,
		0.0855, 0.087, 0.101, 0.104, 0.105, 0.105]
	var rows: Array[PackedVector3Array] = []
	for k in depths.size():
		var z: float = depths[k]
		var rim := _rim_height(z)
		var deck := _deck_height(z) if z > -0.0605 and z < 0.086 else rim
		if k == 0 or k == depths.size() - 1:
			rim = 0.003
			deck = rim
		elif absf(z) > 0.1045:
			rim -= 0.002
			deck = rim
		var row := PackedVector3Array()
		for side in [-1.0, 1.0]:
			var half := [Vector2(0.246, 0.003), Vector2(0.246, minf(rim, _rim_height(z) - 0.002)), Vector2(0.244, rim),
				Vector2(0.228, rim), Vector2(0.2272, maxf(deck, rim - 0.0006)), Vector2(0.2235, deck)]
			if side > 0.0:
				half.reverse()
			for q in half:
				row.append(Vector3(q.x * side, q.y, z))
		rows.append(row)
	_ws._mesh(Shapes.grid(rows), pebble, Vector3.ZERO, kb)
	# The bottom shell: the seam is right at the lower edge.
	_ws._box(Vector3(0.489, 0.0012, 0.207), Vector3(0, 0.0026, 0), line, kb, 0.0)
	_ws._box(Vector3(0.490, 0.002, 0.208), Vector3(0, 0.001, 0), pebble, kb, 0.0)
	for x in [-0.223, 0.223]:
		_ws._box(Vector3(0.020, 0.022, 0.008), Vector3(x, -0.0094, -0.092), pebble, kb, 0.001)

	# The dark openings, and the keys that stand in them.
	var well := _ws._mat(Color("2c2921"))
	for r in WELLS:
		var gap := 0.0011
		var strip: Array[PackedVector3Array] = []
		for i in 7:
			var z := lerpf(_key_z(r.position.y) - gap, _key_z(r.end.y) + gap, i / 6.0)
			var y := _deck_height(z) + 0.0004
			strip.append(PackedVector3Array([Vector3(LEFT + r.position.x * KEY - gap, y, z), Vector3(LEFT + r.end.x * KEY + gap, y, z)]))
		_ws._mesh(Shapes.grid(strip), well, Vector3.ZERO, kb)
	var sheet := _ws._drawn(SHEET, _draw_sheet)
	sheet.roughness = 0.6
	var caps := {}  # keys of the same size share a shape
	for key in _keys():
		var r: Rect2 = key.rect
		if key.legend == "Caps\nLock":
			# Its cap stops short, with a low step beside it so you don't hit it by mistake.
			_key(Rect2(r.position + Vector2(1.2, 0), Vector2(0.55, 1)), 0.0045, sheet, caps, kb)
			r.size.x = 1.35
		elif key.legend == "↵":
			# The upper half is wider, and that part is low too.
			_key(Rect2(r.position - Vector2(0.25, 0), Vector2(0.55, 1)), 0.0045, sheet, caps, kb)
		_key(r, 0.0095, sheet, caps, kb)
	for at: Vector2 in FRONTS:
		var z := _key_z(at.y + 0.5)
		var key := Node3D.new()
		kb.add_child(key)
		key.position = Vector3(LEFT + (at.x + 0.5) * KEY, _deck_height(z) + 0.0012, z)
		key.rotation.x = _deck_tilt(z)
		_ws._facing(Vector2(0.0125, 0.0047), Vector3(0, 0.0050, 0.00785), sheet, Rect2(Vector2(at.x * KEY_PX, 0) + FRONT_CUT.position, FRONT_CUT.size), SHEET, key)
		(key.get_child(0) as Node3D).rotation.x = -0.31  # as the key slopes

	# The panel of lock lights, level with the function keys.
	var panel := Node3D.new()
	kb.add_child(panel)
	var panel_z := _key_z(LOCK_PANEL.get_center().y)
	panel.position = Vector3(LEFT + LOCK_PANEL.get_center().x * KEY, _deck_height(panel_z) + 0.0007, panel_z)
	panel.rotation.x = _deck_tilt(panel_z)
	_ws._box(Vector3(LOCK_PANEL.size.x * KEY + 0.002, 0.0022, KEY + 0.002), Vector3.ZERO, well, panel, 0.0006)
	_ws._sticker(LOCK_PANEL.size * KEY, Vector3(0, 0.0013, 0), sheet, Rect2(LOCK_PANEL.position * KEY_PX, LOCK_PANEL.size * KEY_PX), panel, SHEET)
	num_lock = _ws._glow(Workshop.GREEN)
	for i in 3:
		_ws._box(Vector3(0.0058, 0.0012, 0.0022), Vector3((i - 1.5) * 1.333 * KEY + 0.0065, 0.0014, 0.0058),
			num_lock if i == 0 else _ws._mat(Color("37402f"), 0.35), panel, 0.0004)

	# The maker's badge on the rim.
	var badge := Node3D.new()
	kb.add_child(badge)
	badge.position = Vector3(-0.191, _rim_height(-0.085), -0.085)
	badge.rotation.x = -PI * 0.5 + atan(RIM_SLOPE)
	DesktopComputer.badge(_ws, badge, Vector3.ZERO, Vector2(0.027, 0.018))

	# The cord leaves the back, coils along the desk and goes behind the computer.
	var back := -0.105
	var cord := _ws._mat(Color("b5ae9a"), 0.6)
	var lead := Vector3(-0.197, 0.0105, -0.270)
	var tail := Vector3(-0.198, 0.0105, -0.500)
	_ws._mesh(Shapes.lathe([[0.0055, 0.0], [0.0045, 0.012], [0.0, 0.012]], 12), cord, Vector3(-0.115, 0.037, back + 0.001), n).rotation.x = -PI * 0.5
	_ws._mesh(Shapes.tube([Vector3(-0.115, 0.037, back), Vector3(-0.117, 0.024, back - 0.030), Vector3(-0.145, 0.004, back - 0.065),
		Vector3(-0.182, 0.004, back - 0.105), lead], 0.0026), cord, Vector3.ZERO, n)
	_ws._mesh(Shapes.tube(Shapes.coil(lead, tail, 24, 0.0075, 0.0), 0.0026, 2, 6), cord, Vector3.ZERO, n)
	_ws._mesh(Shapes.tube([tail, Vector3(-0.200, 0.005, -0.555), Vector3(-0.165, 0.004, -0.665), Vector3(-0.085, 0.02, -0.685)], 0.0026), cord, Vector3.ZERO, n)


## Height of the keyboard's rim, `z` in front of its middle.
func _rim_height(z: float) -> float:
	return 0.0225 - z * RIM_SLOPE


## Height of the hollow deck that the keys stand on.
func _deck_height(z: float) -> float:
	var k := (z - 0.0135) / 0.0735
	return _rim_height(z) - 0.0022 - 0.0045 * (1.0 - k * k)


## How far the deck leans towards you.
func _deck_tilt(z: float) -> float:
	return atan2(_deck_height(z - 0.001) - _deck_height(z + 0.001), 0.002)


## How far in front of the keyboard's middle a row of keys starts.
func _key_z(row: float) -> float:
	return -0.0520 + row * KEY


## Every key in KEYS by itself, with its place in key widths.
static func _keys() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for run in KEYS:
		var x: float = run[0]
		for k in run[3]:
			var full: Array = k if k is Array else [k, 1]
			var dims := Vector2(full[1], full[2] if full.size() > 2 else 1)
			out.append({"rect": Rect2(Vector2(x, run[1]), dims), "grey": run[2], "legend": full[0]})
			x += dims.x
	return out


func _key(r: Rect2, height: float, sheet: Material, caps: Dictionary, kb: Node3D) -> void:
	var shape := [r.size, height]
	if not caps.has(shape):
		var base := r.size * KEY - Vector2(0.0009, 0.0009)
		var face := base - (Vector2(0.0050, 0.0044) if height > 0.006 else Vector2(0.0014, 0.0030))
		caps[shape] = Shapes.keycap(base, face, Vector2(0, -0.0012), height, -0.0008 if r.size.x > 6.0 else 0.0009)
	var arrays: Array = caps[shape].duplicate()
	var centre := r.get_center()
	var px := KEY_PX / KEY
	var to_sheet := Transform2D(Vector2(px / SHEET.x, 0), Vector2(0, px / SHEET.y), centre * KEY_PX / Vector2(SHEET))
	arrays[Mesh.ARRAY_TEX_UV] = to_sheet * (arrays[Mesh.ARRAY_TEX_UV] as PackedVector2Array)
	var z := _key_z(centre.y)
	_ws._mesh(arrays, sheet, Vector3(LEFT + centre.x * KEY, _deck_height(z) + 0.0012, z), kb).rotation.x = _deck_tilt(z)


## The lettering for the keyboard, laid out like the keys themselves. In the empty row under the function
## keys is what goes on the front of some of them. None of it is translated.
static func _draw_sheet(c: Control) -> void:
	var ink := Color("2b2b2a")
	var faint := Color("6a6962")
	var arrows := "↑↓←→↵⇧"
	c.draw_rect(Rect2(Vector2.ZERO, c.size), KEY_GREY)
	for key in _keys():
		var r := Rect2(key.rect.position * KEY_PX, key.rect.size * KEY_PX)
		c.draw_rect(r, KEY_GREY if key.grey else KEY_WHITE)
		var at := r.position + Vector2(20, 3)
		var legend: String = key.legend
		if legend == "":
			continue
		var lines := legend.split("\n")
		var second := lines[1] if lines.size() > 1 else ""
		if legend == "Tab":
			for y in [18, 40]:
				var stop := 1 if y == 18 else 24
				_key_arrow(c, "←" if y == 18 else "→", at + Vector2(3, y), 20, ink)
				c.draw_line(at + Vector2(stop, y - 6), at + Vector2(stop, y + 6), ink, 2.0)
		elif legend.length() == 1 and legend in arrows:
			_key_arrow(c, legend, at + Vector2(2 if r.size.x > KEY_PX else 10, 30), 22, ink)
		elif lines[0].length() == 1 and second.length() == 1 and not second in arrows:
			_letter(c, lines[0], at + Vector2(0, 27), 23, ink)
			_letter(c, second, at + Vector2(0, 53), 23, ink)
		elif lines[0].length() == 1:
			# The tail of the J reaches back past where the letter starts.
			_letter(c, lines[0], at + Vector2(5 if legend == "J" else 0, 31), 29, ink)
			if second.length() == 1:
				_key_arrow(c, second, at + Vector2(1, 47), 13, faint)
			else:
				_letter(c, second, at + Vector2(0, 53), 14, faint)
		else:
			for i in lines.size():
				_letter(c, lines[i], at + Vector2(-4 if lines[i].length() > 5 else 0, (38 if second == "" else 29) + i * 17), 15, ink)
	for at: Vector2 in FRONTS:
		var cut := Rect2(Vector2(at.x * KEY_PX, 0) + FRONT_CUT.position, FRONT_CUT.size)
		c.draw_rect(cut.grow(4), KEY_GREY if at.x >= NAV else KEY_WHITE)
		c.draw_string(c.get_theme_default_font(), cut.position + Vector2(0, 18), FRONTS[at], HORIZONTAL_ALIGNMENT_CENTER, cut.size.x, 17 if at.x >= NAV else 20, ink)
	# The lock lights: three labels on a darker strip.
	var panel := Rect2(LOCK_PANEL.position * KEY_PX, LOCK_PANEL.size * KEY_PX)
	c.draw_rect(panel, Color("8f8b79"))
	for i in 3:
		var x := panel.position.x + i * panel.size.x / 3.0
		_letter(c, ["Num", "Caps", "Scroll"][i], Vector2(x + 14, 24), 17, ink)
		_letter(c, "Lock", Vector2(x + 14, 42), 17, ink)
		if i > 0:
			c.draw_line(Vector2(x, 0), Vector2(x, KEY_PX), ink, 3.0)


static func _letter(c: Control, s: String, at: Vector2, fs: int, col: Color) -> void:
	c.draw_string(c.get_theme_default_font(), at, s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)


## The arrows printed on keys, `size` long. `at` is the middle of the left end.
static func _key_arrow(c: Control, kind: String, at: Vector2, size: float, ink: Color) -> void:
	var mid := at + Vector2(size * 0.5, 0)
	if kind == "⇧":
		var pts := PackedVector2Array()
		for p in [[0, -8], [8, 0], [4, 0], [4, 7], [-4, 7], [-4, 0], [-8, 0], [0, -8]]:
			pts.append(mid + Vector2(p[0], p[1]))
		c.draw_polyline(pts, ink, 1.8, true)
		return
	if kind == "↵":
		c.draw_line(at + Vector2(size - 1, 0), at + Vector2(size - 1, -9), ink, 2.0, true)
		kind = "←"
	var dir: Vector2 = {"↑": Vector2.UP, "↓": Vector2.DOWN, "←": Vector2.LEFT, "→": Vector2.RIGHT}[kind]
	var tip := mid + dir * size * 0.5
	var neck := tip - dir * size * 0.45
	var wing := dir.orthogonal() * size * 0.26
	c.draw_line(mid - dir * size * 0.5, neck, ink, 2.2, true)
	c.draw_colored_polygon(PackedVector2Array([tip, neck + wing, neck - wing]), ink)
