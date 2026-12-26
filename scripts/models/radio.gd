class_name Radio
extends RefCounted
## The radio in the bedroom, after a Tandberg Portable 43, made in Oslo in 1975. A case of teak with slats in
## front and behind, and everything you turn and press on the top, where the scale is too. Its cable goes down
## behind what it stands on. reference/props/radio/ has a report on the real one.

const SHEET := Vector2i(1060, 1609)  ## Pixels in the sheet with the lettering.
const MM := 1040.0 / 131.0           ## Pixels to a millimetre of the top of the radio, in two halves.
const SOCKETS := Rect2(0, 1172, 216, 432)  ## Where the plate with the sockets is on it.
## Where the two pointers are, in millimetres from the left end of the glass. The short one is only for FM: this
## is NRK P3, on 102,6, which tells what opens the gate (Grounds.CODE). The long one is for the other bands.
const FM_AT := 149.05
const LMS_AT := 87.0

var _ws: Workshop
var _print: StandardMaterial3D  ## Shows SHEET.


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	const W := 0.270
	const D := 0.080
	const FOOT := 0.003
	const WOOD := 0.165  # where the case ends and the metal begins
	const TOP := 0.180
	var teak := _ws._pine(n, Vector3.RIGHT).duplicate() as StandardMaterial3D
	teak.albedo_color = Color("835a3a")
	var upright := _ws._pine(n, Vector3.UP).duplicate() as StandardMaterial3D
	upright.albedo_color = Color("775033")
	var black := _ws._mat(Color("17171a"), 0.45)
	var deep := _ws._mat(Color("0d0c0b"))
	var metal := _ws._mat(Color("b2b2ac"), 0.35)
	var steel := _ws._mat(Color("b4b8ba"), 0.25)
	_print = _ws._drawn(SHEET, _draw_sheet)
	_ws._quad(Vector2(0.330, 0.140), Vector3(0, 0.0022, 0), _ws._blob, n).rotation.x = -PI * 0.5
	_ws._box(Vector3(W - 0.012, 0.006, D - 0.012), Vector3(0, 0.003, 0), black, n, 0.001)

	# The case, with the opening for the slats.
	var hole := Rect2(-0.124, 0.023, 0.248, 0.107)
	var mid := (FOOT + WOOD) * 0.5
	var h := WOOD - FOOT
	var low := hole.get_center().y - mid
	var f := D * 0.5
	_ws._mesh(Shapes.loft([[hole.size.x, hole.size.y, 0.003, f - 0.0070, low], [hole.size.x, hole.size.y, 0.003, f - 0.0005, low], [hole.size.x + 0.001, hole.size.y + 0.001, 0.0035, f, low],
		[W - 0.006, h - 0.006, 0.002, f, 0.0], [W - 0.0018, h - 0.0018, 0.003, f - 0.0012, 0.0], [W, h, 0.0035, f - 0.0040, 0.0],
		[W, h, 0.0035, 0.0040 - f, 0.0], [W - 0.0018, h - 0.0018, 0.003, 0.0012 - f, 0.0], [W - 0.006, h - 0.006, 0.002, -f, 0.0],
		[hole.size.x + 0.001, hole.size.y + 0.001, 0.0035, -f, low], [hole.size.x, hole.size.y, 0.003, 0.0005 - f, low], [hole.size.x, hole.size.y, 0.003, 0.0070 - f, low]], false, false), teak, Vector3(0, mid, 0), n)
	for s in [-1.0, 1.0]:
		_ws._quad(hole.size, Vector3(0, hole.get_center().y, s * (f - 0.0068)), deep, n).rotation.y = 0.0 if s > 0.0 else PI
		for i in 40:
			_ws._box(Vector3(0.0036, hole.size.y, 0.0050), Vector3((i - 19.5) * 0.0062, hole.get_center().y, s * (f - 0.0040)), upright, n, 0.0005)
	_ws._box(Vector3(0.0620, 0.0056, 0.0016), Vector3(0.0800, 0.1450, f + 0.0006), black, n, 0.0005)
	_ws._quad(Vector2(0.0612, 0.0050), Vector3(0.0800, 0.1450, f + 0.0016), _print, n)
	_cut_to(Rect2(0, 582, 612, 50))

	# The top: brushed metal between two black ends, with the scale under glass in front.
	var high := TOP - WOOD
	_ws._box(Vector3(W - 0.004, 0.002, D - 0.001), Vector3(0, WOOD, 0), deep, n, 0.0)
	_ws._box(Vector3(W - 0.006, high - 0.0006, D + 0.0010), Vector3(0, WOOD + high * 0.5 + 0.0003, 0), metal, n, 0.0014)
	for s in [-1.0, 1.0]:
		_ws._box(Vector3(0.0034, high + 0.0002, D + 0.0020), Vector3(s * (W * 0.5 - 0.0015), WOOD + high * 0.5 + 0.0005, 0), black, n, 0.0012)
	const LONG := 0.262
	var glass := Rect2(-LONG * 0.5, -0.0035, LONG, 0.0360)
	var plate := Rect2(-LONG * 0.5, -0.0395, LONG, 0.0325)
	_ws._box(Vector3(LONG, 0.0012, glass.size.y), Vector3(0, TOP + 0.0002, glass.get_center().y), black, n, 0.0004)
	_ws._box(Vector3(LONG, 0.0006, 0.0011), Vector3(0, TOP, -0.0056), deep, n, 0.0)
	# Printed in two halves, a left and a right, so that the small letters are sharp.
	for part: Array in [[glass, 0.0010, 0.0, 290.0], [plate, 0.0002, 643.0, 907.0]]:
		var r: Rect2 = part[0]
		for i in 2:
			_ws._quad(Vector2(LONG * 0.5, r.size.y), Vector3((i - 0.5) * LONG * 0.5, TOP + part[1], r.get_center().y), _print, n).rotation.x = -PI * 0.5
			_cut_to(Rect2(0, part[2 + i], 1040, r.size.y * MM * 1000.0))
	# Markers for the stations you like, pushed aside in the groove behind the glass.
	var clear := _ws._mat(Color("6c757b"), 0.4)
	for x: float in [-0.0455, -0.0375, -0.0275]:
		_ws._box(Vector3(0.0056, 0.0012, 0.0030), Vector3(x, TOP + 0.0008, -0.0056), clear, n, 0.0003)
		_ws._box(Vector3(0.0018, 0.0020, 0.0040), Vector3(x + 0.0012, TOP + 0.0010, -0.0056), clear, n, 0.0004)

	# [x, z, where it points, if it has a mark]
	for k: Array in [[-0.1130, 0.0135, -1.6], [-0.0930, -0.0185, -1.3], [-0.0730, -0.0185, -1.1], [0.0800, -0.0185, INF], [0.1110, -0.0185, INF]]:
		_ribbed_knob(Vector3(k[0], TOP + 0.0004, k[1]), k[2], black, n)
	for i in 7:
		var x := -0.0460 + i * 0.0150
		_ws._box(Vector3(0.0138, 0.0008, 0.0138), Vector3(x, TOP + 0.0002, -0.0165), deep, n, 0.0)
		var up := 0.0032 if i == 5 else 0.0078  # FM is pressed
		# With a round hollow for the finger.
		_ws._mesh(Shapes.loft([[0.0040, 0.0040, 0.0020, up - 0.0012], [0.0070, 0.0070, 0.0035, up - 0.0008], [0.0092, 0.0092, 0.0046, up], [0.0116, 0.0116, 0.0008, up],
			[0.0124, 0.0124, 0.0010, up - 0.0005], [0.0126, 0.0126, 0.0010, 0.0]], true, false), black, Vector3(x, TOP, -0.0165), n).rotation.x = -PI * 0.5

	# The straps down its sides, and the handle that turns on them.
	for s in [-1.0, 1.0]:
		_ws._box(Vector3(0.0016, 0.1590, 0.0145), Vector3(s * (W * 0.5 + 0.0006), 0.0825, 0), metal, n, 0.0005)
	# Leaning back, clear of the knobs.
	var handle := Node3D.new()
	n.add_child(handle)
	handle.position = Vector3(0, 0.1500, 0)
	handle.rotation.x = -0.85
	const REACH := 0.0620
	const BEND := 0.0130
	var side := W * 0.5 + 0.0026
	for s in [-1.0, 1.0]:
		var path: Array[Vector2] = [Vector2(side, 0.0)]
		for i in 7:
			var a := i / 6.0 * PI * 0.5
			path.append(Vector2(side - BEND + cos(a) * BEND, REACH - BEND + sin(a) * BEND))
		path.append(Vector2(0.095, REACH))
		for i in path.size() - 1:
			var a := path[i]
			var b := path[i + 1]
			var along := b - a
			_ws._box(Vector3(0.0022, along.length() + 0.0006, 0.0145), Vector3(s * (a.x + b.x) * 0.5, (a.y + b.y) * 0.5, 0), metal, handle, 0.0004).rotation.z = -s * atan2(along.x, along.y)
		var pivot := Vector3(s * (side - 0.0011), 0, 0)
		for ring: Array in [[0.0065, 0.0022, metal], [0.0052, 0.0036, black], [0.0030, 0.0042, steel]]:
			_ws._mesh(Shapes.turned([[ring[0], 0.0], [ring[0], ring[1] - 0.0004], [ring[0] - 0.0004, ring[1]], [0.0, ring[1]]], 20), ring[2], pivot, handle).rotation.z = -s * PI * 0.5
	_ws._box(Vector3(0.2140, 0.0070, 0.0170), Vector3(0, REACH, 0), black, handle, 0.0018)
	for i in 5:
		_ws._box(Vector3(0.2136, 0.0016, 0.0018), Vector3(0, REACH + 0.0038, (i - 2) * 0.0033), black, handle, 0.0005)

	# The sockets on the left side, behind the strap, on a plate that slants above and below: a tape recorder,
	# a loudspeaker, and aerials. The small ones are only printed.
	var out := -W * 0.5
	_ws._mesh(Shapes.moulding(PackedVector2Array([Vector2(-0.0050, 0.0160), Vector2(-0.0050, 0.0810), Vector2(-0.0320, 0.0740), Vector2(-0.0320, 0.0190), Vector2(-0.0050, 0.0160)]), 0.0012), black, Vector3(out - 0.0002, 0, 0), n)
	_ws._quad(Vector2(0.0270, 0.0540), Vector3(out - 0.0009, 0.0470, -0.0185), _print, n).rotation.y = -PI * 0.5
	_cut_to(SOCKETS)
	for hole_at: Array in [[0.0665, -0.0135, 0.0060], [0.0255, -0.0265, 0.0040]]:
		var spot := Vector3(out - 0.0008, hole_at[0], hole_at[1])
		_ws._mesh(Shapes.turned([[hole_at[2] + 0.0008, 0.0], [hole_at[2] + 0.0008, 0.0006], [hole_at[2], 0.0006], [hole_at[2], 0.0003]], 20), black, spot, n).rotation.z = PI * 0.5
		_ws._mesh(Shapes.turned([[hole_at[2], 0.0003], [0.0, 0.0003]], 20), deep, spot, n).rotation.z = PI * 0.5

	# The aerial, pulled out.
	var from := Vector3(-0.1130, TOP, -0.0185)
	_ws._mesh(Shapes.turned([[0.0078, 0.0], [0.0078, 0.0010], [0.0066, 0.0020], [0.0056, 0.0050], [0.0048, 0.0070], [0.0, 0.0070]], 20), steel, from, n)
	var way := Vector3(-0.13, 1.0, -0.02).normalized()
	var reach := 0.004
	for part: Array in [[0.0030, 0.105], [0.0024, 0.095], [0.0018, 0.090], [0.0013, 0.080]]:
		_ws._rod(from + way * reach, from + way * (reach + part[1]), part[0], steel, n)
		reach += part[1]
	_ws._rod(from + way * reach, from + way * (reach + 0.011), 0.0038, steel, n)

	# The cable, from the back of it, over the edge of the chest and down.
	_ws._mesh(Shapes.loft([[0.0250, 0.0170, 0.0084, -0.036], [0.0250, 0.0170, 0.0084, -0.0408], [0.0240, 0.0160, 0.0079, -0.0414]], false), black, Vector3(0, 0.0340, 0), n)
	_ws._mesh(Shapes.loft([[0.0200, 0.0120, 0.0059, -0.040], [0.0200, 0.0120, 0.0059, -0.0465], [0.0180, 0.0100, 0.0049, -0.0480]], false), black, Vector3(0, 0.0340, 0), n)
	_ws._mesh(Shapes.tube([Vector3(0.0, 0.0340, -0.046), Vector3(-0.004, 0.0300, -0.066), Vector3(-0.030, 0.0065, -0.092), Vector3(-0.080, 0.0050, -0.120), Vector3(-0.125, 0.0045, -0.165), Vector3(-0.138, 0.0035, -0.190),
		Vector3(-0.141, 0.0010, -0.201), Vector3(-0.142, -0.008, -0.2075), Vector3(-0.142, -0.030, -0.2080), Vector3(-0.142, -0.400, -0.2080)], 0.0026, 4, 6), black, Vector3.ZERO, n)


## A black knob with ribs all round and a metal face, standing up. `aim` is where its mark points, from
## straight back; the two for tuning go round and round, and have none.
func _ribbed_knob(at: Vector3, aim: float, black: Material, parent: Node3D) -> void:
	_ws._mesh(Shapes.turned([[0.0040, 0.0], [0.0040, 0.0020], [0.0084, 0.0020], [0.0084, 0.0126], [0.0078, 0.0134], [0.0068, 0.0134], [0.0068, 0.0126]], 24), black, at, parent)
	for i in 28:
		var a := i * TAU / 28.0
		_ws._box(Vector3(0.0009, 0.0098, 0.0012), at + Vector3(sin(a) * 0.0085, 0.0073, cos(a) * 0.0085), black, parent, 0.0).rotation.y = a
	_ws._mesh(Shapes.turned([[0.0068, 0.0127], [0.0, 0.0129]], 24), _ws._mat(Color("aba591"), 0.4), at, parent)
	if is_finite(aim):
		_ws._box(Vector3(0.0014, 0.0010, 0.0046), at + Vector3(sin(aim) * 0.0046, 0.0130, -cos(aim) * 0.0046), black, parent, 0.0).rotation.y = -aim


## Makes the last thing that was built show just this part of the sheet (pixels).
func _cut_to(cut: Rect2) -> void:
	var part: Workshop.Part = _ws._parts[-1]
	var uvs: PackedVector2Array = part.arrays[Mesh.ARRAY_TEX_UV]
	for i in uvs.size():
		uvs[i] = (cut.position + uvs[i] * cut.size) / Vector2(SHEET)
	part.arrays[Mesh.ARRAY_TEX_UV] = uvs


## The lettering, read off a real one. It is that of the equipment, so it isn't translated. Places are in millimetres from the back left corner
## of each plate; both are drawn twice, once for each half.
static func _draw_sheet(c: Control) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color("121113"))
	var font := c.get_theme_default_font()
	var white := Color("c4c0b0")
	var glow := Color("94896f")  # the strips that the numbers are on
	var red := Color("a22c1c")
	var ink := Color("201d18")
	for half in 2:
		var from := Vector2(-131.0 * half, 0.0)
		# `side` is 0 to begin at the place, and 0.5 to have it in the middle.
		var say := func(s: String, x: float, y: float, fs: int, col: Color, origin: Vector2, side := 0.5) -> void:
			var wide := font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			c.draw_string(font, (origin + Vector2(x, y)) * MM + Vector2(-wide * side, fs * 0.36), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
		var bar := func(r: Rect2, col: Color, origin: Vector2) -> void:
			c.draw_rect(Rect2((origin + r.position) * MM, r.size * MM), col)
		var frame := func(r: Rect2, origin: Vector2) -> void:
			c.draw_rect(Rect2((origin + r.position) * MM, r.size * MM), white.darkened(0.15), false, 2.0)

		# The glass, 262 x 36.
		var o := from + Vector2(0, 290.0 * half / MM)
		c.draw_rect(Rect2(0, 290 * half, 1060, 288), Color("121113"))
		for r: Rect2 in [Rect2(1.5, 2.5, 29, 31), Rect2(31.5, 2.5, 199.5, 31), Rect2(232, 2.5, 28.5, 31)]:
			frame.call(r, o)
		say.call("VOLUME", 20, 5.6, 17, white, o)
		for y: float in [10.6, 15.0, 24.6]:
			bar.call(Rect2(31.5, y, 199.5, 0.2), white.darkened(0.15), o)
		# [name, unit, y, size of the numbers, what is written on it]
		for band: Array in [
			["FM", "MHz", 4.9, 23, {"88": 53.5, "90": 74.0, "92": 87.0, "94": 99.6, "96": 111.0, "98": 121.5, "100": 133.5, "102": 145.0, "104": 158.5, "106": 176.5, "108": 205.0}],
			["S", "MHz", 12.8, 19, {"6": 47.0, "7": 75.0, "8": 95.0, "10": 122.7, "12": 146.0, "14": 164.6, "16": 184.6, "18": 204.6}],
			["M", "kHz", 22.3, 19, {"550": 54.6, "600": 72.7, "700": 97.3, "800": 114.6, "1000": 138.0, "1200": 164.2, "1400": 186.0, "1600": 208.8}],
			["L", "kHz", 30.0, 19, {"160": 59.0, "180": 89.0, "200": 111.5, "220": 132.3, "240": 156.5, "260": 191.5}]]:
			bar.call(Rect2(39.5, band[2] - 1.45, 179.5, 2.9), glow, o)
			# The pointer, behind the numbers.
			bar.call(Rect2((FM_AT if band[0] == "FM" else LMS_AT) - 1.3, band[2] - 1.45, 2.6, 2.9), red, o)
			say.call(band[0], 35.5, band[2], 21, white, o)
			say.call(band[1], 225, band[2], 17, white, o)
			for number: String in band[4]:
				say.call(number, band[4][number], band[2], band[3], ink, o)
		for metres: Array in [["49m", 53.5], ["41m", 81.0], ["31m", 116.5], ["25m", 139.0], ["19m", 177.7], ["16m", 198.0]]:
			say.call(metres[0], metres[1], 12.9, 11, ink, o)
			var wide := 10.0 if metres[0] == "49m" else 4.0  # how much of the scale the band takes
			bar.call(Rect2(metres[1] - wide * 0.5, 10.85, wide, 0.3), glow, o)
		# Fine tuning on short wave.
		say.call("ΔS", 35.5, 8.6, 13, white, o)
		for i in 11:
			say.call(str(absi(i - 5)), 51.0 + i * 15.86, 8.6, 13, white, o)
		var towns := {
			17.0: {"BEROMÜNST.": 44.6, "WIEN": 65.0, "VIGRA": 80.0, "BODØ": 91.5, "HILVERSUM": 104.0, "PARIS": 122.0, "HAMBURG": 134.5, "NORW.": 151.0, "MÜNCH.": 162.0, "STAVANG.": 174.5, "LUXEMB.": 189.0, "LANGENB.": 204.5},
			19.3: {"BUDAPEST": 48.5, "SUNDSV.": 67.5, "BBC 3": 82.0, "BBC 4": 93.5, "STOCKH.": 107.5, "NORWAY": 124.0, "HILVERSUM": 138.5, "HØRBY": 158.0, "BBC WS": 173.0, "SKIVE": 188.0, "FREDRIKST.": 202.5},
			26.6: {"TROMSØ": 49.6, "ALLOUIS": 65.4, "SAAR": 81.5, "MOTALA": 92.5, "BBC 2": 110.0, "OSLO": 130.4, "LUXEMB.": 146.5, "KALUNDB.": 162.5, "LAHTI": 179.0, "BERLIN E.": 197.3}}
		for y: float in towns:
			for town: String in towns[y]:
				# Two of them have the mark after the name.
				var after: bool = town in ["SAAR", "MOTALA"]
				var long := font.get_string_size(town, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x / MM
				bar.call(Rect2(towns[y][town] + (long + 0.6 if after else 0.0), y - 0.5, 1.6, 1.0), glow, o)
				say.call(town, towns[y][town] + (0.0 if after else 2.2), y, 13, white, o, 0.0)
		c.draw_set_transform((o + Vector2(246.2, 14.5)) * MM, 0.0, Vector2(1.45, 1.0))
		c.draw_string(font, Vector2(-100, 7), "VARDAL", HORIZONTAL_ALIGNMENT_CENTER, 200, 21, white)
		c.draw_set_transform(Vector2.ZERO)
		say.call("PORTABLE", 246.2, 20.0, 17, white, o)

		# The metal behind it, 262 x 32.5.
		o = from + Vector2(0, (643.0 + 264.0 * half) / MM)
		c.draw_rect(Rect2(0, 640 + 264 * half, 1060, 261), Color("b2b2ac"))
		var rng := RandomNumberGenerator.new()
		rng.seed = 43 + half
		for i in 150:
			var y := 642.0 + 264.0 * half + rng.randf() * 256.0
			var x := rng.randf_range(-300, 1000)
			c.draw_line(Vector2(x, y), Vector2(x + rng.randf_range(200, 700), y), Color("a5a59f") if i % 2 else Color("bbbbb5"), 1.0)
		for label: Array in [["FM-S ANT", 18.0], ["BASS", 38.0], ["TREBLE", 58.0], ["ON-OFF", 85.0], ["L", 100.0], ["M", 115.0], ["ANT", 130.0], ["S", 145.0], ["FM", 160.0], ["AFC", 175.0], ["L-M-S", 211.0], ["FM-ΔS", 242.0]]:
			say.call(label[0], label[1], 7.0, 19, ink, o)
		say.call("OFF", 175, 10.0, 14, ink, o)
		say.call("PHONO", 152.5, 10.0, 14, ink, o)
		for s in [-1.0, 1.0]:
			bar.call(Rect2(152.5 + s * 6.4 - 1.5, 10.0, 3.0, 0.2), ink, o)

	# The badge on the front, 612 x 50.
	c.draw_rect(Rect2(0, 578, 640, 60), Color("121113"))
	c.draw_set_transform(Vector2(306, 607), 0.0, Vector2(1.75, 1.0))
	for bold in 2:
		c.draw_string(font, Vector2(-170 + bold, 14), "V A R D A L", HORIZONTAL_ALIGNMENT_CENTER, 340, 40, Color("c2c4c4"))
	c.draw_set_transform(Vector2.ZERO)

	# The sockets: 8 pixels to a millimetre, from the back to the strap. The symbols are raised on the real one.
	c.draw_rect(Rect2(0, 1169, 1060, 440), Color("17171a"))
	var raised := Color("3d3d42")
	var at := SOCKETS.position
	for k in 2:  # a tape
		c.draw_arc(at + Vector2(24 + k * 32, 84), 11, 0, TAU, 16, raised, 3.0)
	c.draw_line(at + Vector2(24, 95), at + Vector2(56, 95), raised, 3.0)
	c.draw_polyline(PackedVector2Array([at + Vector2(176, 194), at + Vector2(188, 194), at + Vector2(202, 180), at + Vector2(202, 228), at + Vector2(188, 214), at + Vector2(176, 214), at + Vector2(176, 194)]), raised, 3.0)
	for hole: Vector2 in [Vector2(144, 192), Vector2(144, 220), Vector2(30, 258), Vector2(30, 286), Vector2(30, 314), Vector2(150, 306), Vector2(150, 384)]:
		c.draw_rect(Rect2(at + hole - Vector2(10, 10), Vector2(20, 20)), Color("050505"))
	c.draw_string(font, at + Vector2(52, 296), "FM", HORIZONTAL_ALIGNMENT_LEFT, -1, 26, raised)
	c.draw_string(font, at + Vector2(168, 354), "AM", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, raised)
	c.draw_line(at + Vector2(188, 296), at + Vector2(188, 322), raised, 3.0)
	c.draw_polyline(PackedVector2Array([at + Vector2(176, 292), at + Vector2(188, 306), at + Vector2(200, 292)]), raised, 3.0)
	for k in 3:
		c.draw_line(at + Vector2(174 + k * 5, 384 + k * 7), at + Vector2(202 - k * 5, 384 + k * 7), raised, 3.0)
