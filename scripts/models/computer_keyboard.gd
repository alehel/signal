class_name ComputerKeyboard
extends RefCounted
## The keyboard of the computer, on its flip-out feet, with a cord that goes back along the desk. It follows a
## 1990s IBM Model M with the US (ANSI) layout of 101 keys.

const KEY := 0.01905  ## From one key to the next.
const RIM_SLOPE := 0.092  ## The case is this much higher at the back, per metre.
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
	[0, 2, false, ["~\n`", "!\n1", "@\n2", "#\n3", "$\n4", "%\n5", "^\n6", "&\n7", "*\n8", "(\n9", ")\n0", "_\n-", "+\n="]],
	[13, 2, true, [["← Backspace", 2]]],
	[0, 3, true, [["Tab", 1.5]]],
	[1.5, 3, false, ["Q", "W", "E", "R", "T", "Y", "U", "I", "O", "P", "{\n[", "}\n]", ["|\n\\", 1.5]]],
	[0, 4, true, [["Caps Lock", 1.75]]],
	[1.75, 4, false, ["A", "S", "D", "F", "G", "H", "J", "K", "L", ":\n;", "\"\n'"]],
	[12.75, 4, true, [["↵ Enter", 2.25]]],
	[0, 5, true, [["⇧ Shift", 2.25]]],
	[2.25, 5, false, ["Z", "X", "C", "V", "B", "N", "M", "<\n,", ">\n.", "?\n/"]],
	[12.25, 5, true, [["⇧ Shift", 2.75]]],
	[0, 6, true, [["Ctrl", 1.5]]],
	[2.5, 6, true, [["Alt", 1.5]]],
	[4, 6, false, [["", 7]]],
	[11, 6, true, [["Alt", 1.5]]],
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
	[PAD, 6, false, [["0\nIns", 2], ".\nDel"]],
	[PAD + 3, 3, true, [["+", 1, 2]]],
	[PAD + 3, 5, true, [["Enter", 1, 2]]],
]
## The openings the keys stand in, in key widths.
const WELLS: Array[Rect2] = [
	Rect2(0, 0, 1, 1), Rect2(2, 0, 4, 1), Rect2(6.5, 0, 4, 1), Rect2(11, 0, 4, 1), Rect2(NAV, 0, 3, 1),
	Rect2(0, 2, 15, 4), Rect2(0, 6, 1.5, 1), Rect2(2.5, 6, 10, 1), Rect2(13.5, 6, 1.5, 1),
	Rect2(NAV, 2, 3, 2), Rect2(NAV + 1, 5, 1, 1), Rect2(NAV, 6, 3, 1), Rect2(PAD, 2, 4, 5),
]

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var kb := Node3D.new()
	n.add_child(kb)
	var tilt := deg_to_rad(4)  # on its flip-out feet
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
			rim = 0.006
			deck = rim
		elif absf(z) > 0.1045:
			rim -= 0.002
			deck = rim
		var row := PackedVector3Array()
		for side in [-1.0, 1.0]:
			var half := [Vector2(0.246, 0.006), Vector2(0.246, minf(rim, _rim_height(z) - 0.002)), Vector2(0.244, rim),
				Vector2(0.228, rim), Vector2(0.2272, maxf(deck, rim - 0.0006)), Vector2(0.2235, deck)]
			if side > 0.0:
				half.reverse()
			for q in half:
				row.append(Vector3(q.x * side, q.y, z))
		rows.append(row)
	_ws._mesh(Shapes.grid(rows), pebble, Vector3.ZERO, kb)
	# The bottom shell, under a dark seam that runs all the way round.
	_ws._box(Vector3(0.488, 0.003, 0.206), Vector3(0, 0.0055, 0), line, kb, 0.0)
	_ws._box(Vector3(0.491, 0.005, 0.209), Vector3(0, 0.0025, 0), pebble, kb, 0.0015)
	for x in [-0.2, 0.2]:
		_ws._box(Vector3(0.03, 0.016, 0.006), Vector3(x, -0.006, -0.092), pebble, kb, 0.001)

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
	var sheet := _ws._drawn(SHEET, _draw_sheet.bind(_ws))
	sheet.roughness = 0.6
	var caps := {}  # keys of the same size share a shape
	for key in _keys():
		var r: Rect2 = key.rect
		if key.legend == "Caps Lock":
			# Its cap stops short, with a low step beside it so you don't hit it by mistake.
			_key(Rect2(r.position + Vector2(1.2, 0), Vector2(0.55, 1)), 0.0045, sheet, caps, kb)
			r.size.x = 1.35
		_key(r, 0.0095, sheet, caps, kb)

	# The panel of lock lights, level with the function keys.
	var panel := Node3D.new()
	kb.add_child(panel)
	var panel_z := _key_z(LOCK_PANEL.get_center().y)
	panel.position = Vector3(LEFT + LOCK_PANEL.get_center().x * KEY, _deck_height(panel_z) + 0.0007, panel_z)
	panel.rotation.x = _deck_tilt(panel_z)
	_ws._box(Vector3(LOCK_PANEL.size.x * KEY + 0.002, 0.0022, KEY + 0.002), Vector3.ZERO, well, panel, 0.0006)
	_ws._sticker(LOCK_PANEL.size * KEY, Vector3(0, 0.0013, 0), sheet, Rect2(LOCK_PANEL.position * KEY_PX, LOCK_PANEL.size * KEY_PX), panel, SHEET)
	for i in 3:
		_ws._box(Vector3(0.0058, 0.0012, 0.0022), Vector3((i - 1.5) * 1.333 * KEY + 0.0065, 0.0014, 0.0058),
			_ws._glow(Workshop.GREEN) if i == 0 else _ws._mat(Color("37402f"), 0.35), panel, 0.0004)

	# The maker's badge: a pale oval on the rim, with slanted lettering.
	var badge := Node3D.new()
	kb.add_child(badge)
	badge.position = Vector3(-0.190, _rim_height(-0.083), -0.083)
	badge.rotation.x = atan(RIM_SLOPE)
	_ws._mesh(Shapes.lathe([[1.0, 0.0], [1.0, 0.0004], [0.0, 0.0004]], 32), line, Vector3.ZERO, badge).scale = Vector3(0.0185, 1, 0.0098)
	_ws._mesh(Shapes.lathe([[1.0, 0.0], [0.97, 0.0009], [0.0, 0.001]], 32), _ws._mat(Color("c9c6ba"), 0.4), Vector3.ZERO, badge).scale = Vector3(0.0178, 1, 0.0091)
	var slanted := FontVariation.new()
	slanted.base_font = ThemeDB.fallback_font
	slanted.variation_transform = Transform2D(Vector2(1, 0.28), Vector2(0, 1), Vector2.ZERO)
	var maker := _ws._text("HELION", Vector3(0, 0.0014, 0), 0.0082, Color("3b5a94"), badge)
	maker.font = slanted
	maker.rotation.x = -PI * 0.5

	# The cord leaves the back, coils along the desk and goes behind the computer.
	var back := -0.105
	var cord := _ws._mat(Color("b5ae9a"), 0.6)
	var lead := Vector3(-0.247, 0.0105, -0.260)
	var tail := Vector3(-0.257, 0.0105, -0.485)
	_ws._mesh(Shapes.lathe([[0.0055, 0.0], [0.0045, 0.012], [0.0, 0.012]], 12), cord, Vector3(-0.110, 0.032, back + 0.001), n).rotation.x = -PI * 0.5
	_ws._mesh(Shapes.tube([Vector3(-0.110, 0.032, back), Vector3(-0.114, 0.020, back - 0.030), Vector3(-0.160, 0.004, back - 0.055),
		Vector3(-0.220, 0.004, back - 0.075), lead], 0.0026), cord, Vector3.ZERO, n)
	_ws._mesh(Shapes.tube(Shapes.coil(lead, tail, 24, 0.0075, 0.0), 0.0026, 2, 6), cord, Vector3.ZERO, n)
	_ws._mesh(Shapes.tube([tail, Vector3(-0.255, 0.005, -0.545), Vector3(-0.185, 0.004, -0.645), Vector3(-0.085, 0.02, -0.685)], 0.0026), cord, Vector3.ZERO, n)


## Height of the keyboard's rim, `z` in front of its middle.
func _rim_height(z: float) -> float:
	return 0.0325 - z * RIM_SLOPE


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


## The lettering for the keyboard, laid out like the keys themselves. The empty row
## under the function keys isn't used.
static func _draw_sheet(c: Control, ws: Workshop) -> void:
	var ink := Color("2b2b2a")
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
			ws._write(c, legend, at + Vector2(0, 40), 15, ink)
			for y in [25, 43]:
				var stop := 38 if y == 25 else 58
				_key_arrow(c, "←" if y == 25 else "→", at + Vector2(38, y), 20, ink)
				c.draw_line(at + Vector2(stop, y - 6), at + Vector2(stop, y + 6), ink, 2.0)
		elif legend.length() == 1 and legend in arrows:
			_key_arrow(c, legend, at + Vector2(10, 33), 22, ink)
		elif lines[0].length() == 1 and second.length() == 1 and not second in arrows:
			ws._write(c, lines[0], at + Vector2(0, 27), 23, ink)
			ws._write(c, second, at + Vector2(0, 53), 23, ink)
		elif lines[0].length() == 1:
			# The tail of the J reaches back past where the letter starts.
			ws._write(c, lines[0], at + Vector2(5 if legend == "J" else 0, 31), 29, ink)
			if second.length() == 1:
				_key_arrow(c, second, at + Vector2(1, 47), 13, ink)
			else:
				ws._write(c, second, at + Vector2(0, 53), 14, ink)
		elif legend[0] in arrows:
			_key_arrow(c, legend[0], at + Vector2(0, 33), 18, ink)
			ws._write(c, legend.substr(2), at + Vector2(24, 38), 15, ink)
		else:
			for i in lines.size():
				ws._write(c, lines[i], at + Vector2(0, (38 if second == "" else 29) + i * 17), 15, ink)
	# The lock lights: three labels on a darker strip.
	var panel := Rect2(LOCK_PANEL.position * KEY_PX, LOCK_PANEL.size * KEY_PX)
	c.draw_rect(panel, Color("8f8b79"))
	for i in 3:
		var x := panel.position.x + i * panel.size.x / 3.0
		ws._write(c, ["Num", "Caps", "Scroll"][i], Vector2(x + 14, 24), 17, ink)
		ws._write(c, "Lock", Vector2(x + 14, 42), 17, ink)
		if i > 0:
			c.draw_line(Vector2(x, 0), Vector2(x, KEY_PX), ink, 3.0)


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
