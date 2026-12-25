class_name CoffeeMaker
extends RefCounted
## A filter machine of the kind that every workplace had: a tower of aluminium with the water on top, a loose
## holder for the filter, and a jug that is kept warm. It stands at y = 0.

const JUG := [[0.0520, 0.003], [0.0580, 0.014], [0.0605, 0.030], [0.0606, 0.048], [0.0600, 0.062], [0.0580, 0.080], [0.0535, 0.099], [0.0470, 0.118]]
const JUG_FULL := 0.062  ## How high the coffee stands in it.
const SHEET := Vector2i(308, 330)
const BRAND := Rect2(4, 4, 300, 65)
const SCALE := Rect2(4, 80, 76, 246)

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var sheet := _ws._drawn(SHEET, _draw_sheet.bind(_ws))
	sheet.roughness = 0.5
	var metal := _ws._mat(Color("b4b2a6"), 0.4)
	var black := _ws._mat(Color("26282b"), 0.4)
	var gap := _ws._mat(Color("101113"))
	var steel := _ws._mat(Color("a4a6a6"), 0.25)
	const TOWER := -0.085  # the middle of the tower, and that of the jug
	const POT := 0.060
	_ws._quad(Vector2(0.40, 0.27), Vector3(0, 0.0010, 0), _ws._blob, n).rotation.x = -PI * 0.5
	# The base, on a black foot, with a seam round it.
	_standing([[0.273, 0.153, 0.028, 0.006], [0.273, 0.153, 0.028, 0.0]], gap, Vector3.ZERO, n)
	_standing([[0.281, 0.161, 0.028, 0.0370], [0.286, 0.166, 0.031, 0.0358], [0.289, 0.169, 0.033, 0.0325], [0.289, 0.169, 0.033, 0.0125]], metal, Vector3.ZERO, n)
	_standing([[0.289, 0.169, 0.033, 0.0105], [0.287, 0.167, 0.032, 0.0040]], black, Vector3.ZERO, n, true)
	_standing([[0.284, 0.164, 0.030, 0.0126], [0.284, 0.164, 0.030, 0.0100]], gap, Vector3.ZERO, n)
	# The hot plate, sunk in a ring.
	_ws._mesh(Shapes.turned([[0.0655, 0.0368], [0.0650, 0.0400], [0.0630, 0.0408], [0.0610, 0.0400], [0.0605, 0.0385]], 36), steel, Vector3(POT, 0, 0), n)
	_ws._mesh(Shapes.turned([[0.0605, 0.0385], [0.0585, 0.0410], [0.0, 0.0415]], 36), black, Vector3(POT, 0, 0), n)

	# The tower, and the shelf at its top with a ring for the filter holder.
	_standing([[0.098, 0.122, 0.022, 0.2190], [0.098, 0.122, 0.022, 0.0370]], metal, Vector3(TOWER, 0, 0), n)
	_standing([[0.101, 0.125, 0.0235, 0.0400], [0.101, 0.125, 0.0235, 0.0365]], gap, Vector3(TOWER, 0, 0), n)
	_ws._box(Vector3(0.080, 0.013, 0.066), Vector3(-0.006, 0.2115, 0), metal, n, 0.002)
	_ws._mesh(Shapes.turned([[0.0380, 0.2050], [0.0510, 0.2050], [0.0530, 0.2070], [0.0530, 0.2160], [0.0510, 0.2180], [0.0380, 0.2180]], 36), metal, Vector3(POT, 0, 0), n)

	# The tank is smoked plastic, so the water shows as a darker part. There isn't much left.
	const WATER := 0.252
	var tank := [[0.1060, 0.1300, 0.0250, 0.3380], [0.1022, 0.1262, 0.0238, WATER], [0.1010, 0.1250, 0.0235, 0.2250]]
	_standing([[0.095, 0.119, 0.020, 0.2260], [0.095, 0.119, 0.020, 0.2180]], gap, Vector3(TOWER, 0, 0), n)
	_standing(tank.slice(0, 2), _ws._mat(Color("7f918f"), 0.25), Vector3(TOWER, 0, 0), n)
	_standing(tank.slice(1), _ws._mat(Color("425a60"), 0.25), Vector3(TOWER, 0, 0), n, true)
	_standing([[0.1027, 0.1267, 0.0240, WATER + 0.0012], [0.1027, 0.1267, 0.0240, WATER - 0.0012]], _ws._mat(Color("a9bab6"), 0.25), Vector3(TOWER, 0, 0), n, true)
	# The print follows the front, which leans out a little.
	var lean := atan2(0.0019, 0.086)
	var scale_ := _ws._mesh(Shapes.sheet(Vector2(0.0190, 0.0920), _ws._portion(SCALE, SHEET), _ws._level, 1), sheet, Vector3(TOWER, 0.2830, 0.0650), n)
	scale_.rotation.x = lean
	_standing([[0.0980, 0.1220, 0.0230, 0.3530], [0.1080, 0.1320, 0.0260, 0.3510], [0.1110, 0.1350, 0.0275, 0.3475], [0.1110, 0.1350, 0.0275, 0.3390]], black, Vector3(TOWER, 0, 0), n, true)
	_standing([[0.0380, 0.0080, 0.0030, 0.3600], [0.0420, 0.0120, 0.0040, 0.3580], [0.0440, 0.0160, 0.0050, 0.3525]], black, Vector3(TOWER, 0, 0.040), n)

	# The hot water goes up through the lid, over, and down on the coffee.
	_ws._mesh(Shapes.lathe([[0.0150, 0.3525], [0.0140, 0.3570], [0.0095, 0.3590], [0.0060, 0.3590]], 18), black, Vector3(TOWER, 0, -0.006), n)
	_ws._mesh(Shapes.tube([Vector3(TOWER, 0.350, -0.006), Vector3(TOWER, 0.366, -0.006), Vector3(TOWER + 0.008, 0.381, -0.005), Vector3(TOWER + 0.026, 0.387, -0.004), Vector3(0.0, 0.387, -0.002),
		Vector3(POT - 0.024, 0.387, 0), Vector3(POT - 0.007, 0.381, 0), Vector3(POT, 0.366, 0), Vector3(POT, 0.324, 0)], 0.0065, 3, 10), steel, Vector3.ZERO, n)
	_ws._mesh(Shapes.turned([[0.0, 0.3000], [0.0170, 0.3000], [0.0190, 0.3020], [0.0190, 0.3070], [0.0110, 0.3130], [0.0095, 0.3260], [0.0060, 0.3265]], 20), black, Vector3(POT, 0, 0), n)

	# The holder, with a brown filter in it and what is left of the last pot.
	_ws._mesh(Shapes.turned([[0.0060, 0.1930], [0.0085, 0.1930], [0.0100, 0.2040], [0.0340, 0.2070], [0.0385, 0.2190], [0.0590, 0.2880], [0.0625, 0.2900], [0.0630, 0.2920], [0.0630, 0.2975], [0.0615, 0.2995],
		[0.0590, 0.2990], [0.0560, 0.2860]], 36), black, Vector3(POT, 0, 0), n)
	_ws._mesh(Shapes.turned([[0.0578, 0.2960], [0.0592, 0.3075], [0.0584, 0.3078], [0.0540, 0.2850], [0.0440, 0.2560]], 32), _ws._mat(Color("9a7448")), Vector3(POT, 0, 0), n)
	_ws._mesh(Shapes.turned([[0.0490, 0.2730], [0.0455, 0.2665], [0.0300, 0.2600], [0.0, 0.2570]], 32), _ws._mat(Color("2a1a10")), Vector3(POT, 0, 0), n)
	_ws._mesh(Shapes.loft([[0.0150, 0.0100, 0.0045, 0.1270, 0.2835], [0.0200, 0.0150, 0.0060, 0.1240, 0.2835], [0.0230, 0.0170, 0.0070, 0.1080, 0.2835], [0.0200, 0.0150, 0.0060, 0.0800, 0.2830], [0.0240, 0.0170, 0.0060, 0.0540, 0.2820]], true, false, true),
		black, Vector3(POT, 0, 0), n).rotation.y = 0.75

	# The maker's name, and the switch, which is on.
	_ws._mesh(Shapes.loft([[0.0620, 0.0150, 0.0020, 0.0625], [0.0630, 0.0160, 0.0024, 0.0620], [0.0630, 0.0160, 0.0024, 0.0600]], true, false), black, Vector3(TOWER, 0.1880, 0), n)
	_ws._facing(Vector2(0.0600, 0.0130), Vector3(TOWER, 0.1880, 0.0628), sheet, BRAND, SHEET, n)
	var plate := Vector3(TOWER, 0.0850, 0.0610)
	_ws._mesh(Shapes.loft([[0.0260, 0.0500, 0.0030, 0.0026], [0.0280, 0.0520, 0.0040, 0.0020], [0.0280, 0.0520, 0.0040, -0.0010]], true, false), black, plate, n)
	_ws._box(Vector3(0.0165, 0.0250, 0.0010), plate + Vector3(0, -0.0080, 0.0026), gap, n, 0.0)
	_ws._box(Vector3(0.0145, 0.0225, 0.0070), plate + Vector3(0, -0.0080, 0.0030), _ws._mat(Color("3a3d41"), 0.4), n, 0.0012).rotation.x = 0.16
	_ws._box(Vector3(0.0022, 0.0060, 0.0006), plate + Vector3(0, -0.0030, 0.0072), _ws._mat(Color("dcd8ca"), 0.5), n, 0.0).rotation.x = 0.16
	_ws._led(plate + Vector3(0, 0.0150, 0.0030), Workshop.RED, 0.0, n)
	_build_jug(Vector3(POT, 0.0415, 0), n)


## Something of a rounded shape that stands up: a loft whose sections go from the top down, with
## their depth for a height, and how high they are for a z.
func _standing(sections: Array, m: Material, at: Vector3, parent: Node3D, bottom := false, soft := false) -> void:
	_ws._mesh(Shapes.loft(sections, true, bottom, soft), m, at, parent).rotation.x = -PI * 0.5


## There is no transparency: the glass above the coffee is only its far side, seen from within, so
## that you look in at the coffee. What shows that there is a near side is the light on it.
func _build_jug(at: Vector3, n: Node3D) -> void:
	var black := _ws._mat(Color("26282b"), 0.4)
	var white := _ws._mat(Color("d4d1c4"), 0.5)
	var jug := Node3D.new()
	n.add_child(jug)
	jug.position = at
	var low := JUG.filter(func(q: Array) -> bool: return q[1] <= JUG_FULL)
	var above := JUG.filter(func(q: Array) -> bool: return q[1] >= JUG_FULL)
	above.reverse()
	_ws._mesh(Shapes.turned([[0.0, 0.0], [0.0460, 0.0], [0.0520, 0.003]], 36), _ws._mat(Color("4c5450"), 0.25), Vector3.ZERO, jug)
	_ws._mesh(Shapes.turned(low, 40), _ws._mat(Color("1d100a"), 0.25), Vector3.ZERO, jug)
	_ws._mesh(Shapes.turned([[0.0600, JUG_FULL], [0.0575, JUG_FULL - 0.0008]], 40), _ws._mat(Color("6a3a1a"), 0.25), Vector3.ZERO, jug)
	_ws._mesh(Shapes.turned([[0.0575, JUG_FULL - 0.0008], [0.0, JUG_FULL - 0.0008]], 40), _ws._mat(Color("1d100a"), 0.25), Vector3.ZERO, jug)
	_ws._mesh(Shapes.turned(above, 40), _ws._mat(Color("5b6a62"), 0.25), Vector3.ZERO, jug)
	# The light on the near side: a tall window of it, and a thin line where the glass turns away.
	var shine := _ws._mat(Color("b9c6bd"), 0.25)
	for streak: Array in [[2.02, 0.17, 0.0690, 0.1060], [1.82, 0.05, 0.0690, 0.1060], [0.62, 0.05, 0.0670, 0.1100]]:
		_ws._mesh(Shapes.printed(Shapes.around(_outside(0.0006), streak[0], streak[1], streak[2], streak[3]), Vector2i(2, 5), Rect2()), shine, Vector3.ZERO, jug)
	_ws._mesh(Shapes.printed(Shapes.around(_outside(0.0006), 2.02, 0.15, 0.0150, 0.0540), Vector2i(2, 5), Rect2()), _ws._mat(Color("4a3a30"), 0.25), Vector3.ZERO, jug)
	# Marks for two, four, six and eight cups.
	for i in 4:
		var y := 0.0230 + i * 0.0190
		_ws._mesh(Shapes.printed(Shapes.around(_outside(0.0008), 1.36, 0.22, y - 0.0009, y + 0.0009), Vector2i(4, 1), Rect2()), white, Vector3.ZERO, jug)
		if i < 3:
			_ws._mesh(Shapes.printed(Shapes.around(_outside(0.0008), 1.41, 0.12, y + 0.0086, y + 0.0104), Vector2i(3, 1), Rect2()), white, Vector3.ZERO, jug)
	# The collar, with the lid and the spout, and the handle that is clamped to it.
	_ws._mesh(Shapes.turned([[0.0465, 0.1150], [0.0490, 0.1160], [0.0490, 0.1280], [0.0475, 0.1295], [0.0460, 0.1295], [0.0460, 0.1320], [0.0440, 0.1360], [0.0280, 0.1405], [0.0130, 0.1415],
		[0.0115, 0.1400], [0.0100, 0.1370], [0.0, 0.1365]], 36), black, Vector3.ZERO, jug)
	_ws._mesh(Shapes.turned([[0.0494, 0.1190], [0.0497, 0.1195], [0.0497, 0.1225], [0.0494, 0.1230]], 36), _ws._mat(Color("a4a6a6"), 0.25), Vector3.ZERO, jug)
	_ws._mesh(Shapes.loft([[0.0120, 0.0030, 0.0014, 0.0680, 0.1300], [0.0200, 0.0070, 0.0030, 0.0600, 0.1275], [0.0340, 0.0110, 0.0050, 0.0430, 0.1240]], true, false, true), black, Vector3.ZERO, jug).rotation.y = -PI * 0.5
	var ear := Node3D.new()
	jug.add_child(ear)
	ear.rotation.y = -0.50
	ear.scale.z = 1.75
	_ws._mesh(Shapes.tube([Vector3(0.0440, 0.1230, 0), Vector3(0.0640, 0.1255, 0), Vector3(0.0840, 0.1220, 0), Vector3(0.0950, 0.1080, 0), Vector3(0.0960, 0.0850, 0), Vector3(0.0920, 0.0600, 0), Vector3(0.0850, 0.0400, 0)], 0.0062, 4, 10), black, Vector3.ZERO, ear)
	_ws._ball(0.0062, Vector3(0.0850, 0.0400, 0), black, ear, 10)


## The profile of the jug, `by` further out.
func _outside(by: float) -> Array:
	return JUG.map(func(q: Array) -> Array: return [q[0] + by, q[1]])


static func _draw_sheet(c: Control, ws: Workshop) -> void:
	c.draw_set_transform(BRAND.position)
	_draw_brand(c, BRAND.size, ws)
	c.draw_set_transform(SCALE.position)
	_draw_scale(c, SCALE.size, ws)


## Cups on the tank, from its foot to its rim.
static func _draw_scale(c: Control, d: Vector2, ws: Workshop) -> void:
	var white := Color("d4d1c4")
	c.draw_rect(Rect2(Vector2.ZERO, d), Color("26282b"))
	for i in 9:
		var y := d.y - 26.0 - i * 24.0
		var whole := i % 2 == 0
		c.draw_rect(Rect2(8, y - 2.5, 26 if whole else 15, 5), white)
		if whole:
			ws._centred(c, str(2 + i), y + 9, 36, 25, white, 37)


static func _draw_brand(c: Control, d: Vector2, _workshop: Workshop) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, d), Color("26282b"))
	c.draw_rect(Rect2(14, 16, 8, 33), Color("b2622c"))
	c.draw_string(c.get_theme_default_font(), Vector2(34, 48), "NORTRAKT", HORIZONTAL_ALIGNMENT_LEFT, -1, 42, Color("d4d1c4"))
