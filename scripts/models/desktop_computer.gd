class_name DesktopComputer
extends RefCounted
## The computer: a flat desktop case for the monitor to stand on, with a floppy drive and a CD-ROM drive.
## The middle of its front is at n. It follows an IBM PS/ValuePoint of 1993, but the maker is made up:
## reference/props/desktop_computer/README.md has all about the real one.

const DIMS := Vector3(0.404, 0.147, 0.420)
const FLOOR := 0.014  ## How high the case is off the desk.
const LEDGE := 0.080  ## Above this, the front is set back, but for the part at the left.
const SET_BACK := -0.018
const LETTERING := Color("6b6962")  ## Of the maker's badge.

var lamps: Array[StandardMaterial3D] = []  ## For the disk and for power. They are lit while it is on.
var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var beige := _ws._mat(Workshop.BEIGE, 0.55)
	var grey := _ws._mat(Color("b9b4a2"), 0.55)
	var pale := _ws._mat(Color("e2dcc6"), 0.45)
	var line := _ws._mat(Color("6d6552"))
	var black := _ws._mat(Workshop.BLACK)
	var ink := Color("6d6552")
	var half := DIMS.x * 0.5
	# The painted steel cover, and the moulded front that is a little larger.
	_ws._box(Vector3(0.400, DIMS.y - FLOOR - 0.002, 0.398), Vector3(0, (DIMS.y + FLOOR) * 0.5 - 0.001, -0.221), _ws._mat(Color("c4bea9"), 0.5), n, 0.003)
	for x in [-0.17, 0.17]:
		for z in [-0.05, -0.38]:
			_ws._cylinder(0.013, FLOOR + 0.001, Vector3(x, FLOOR * 0.5, z), black, n, -1.0, 16)
	_slab(-half, half, FLOOR, DIMS.y, -0.034, SET_BACK, beige, n)
	_slab(-half, half, 0.038, LEDGE, -0.030, 0.0, beige, n)
	_slab(-half, -0.092, LEDGE, DIMS.y, -0.030, 0.0, beige, n)
	_slab(0.1965, half, LEDGE, DIMS.y, -0.030, 0.0, beige, n)
	# From there it slopes back to the drives: a shelf below them, and a side to the left, which meet in a corner.
	var top := DIMS.y
	_ws._mesh(Shapes.moulding(PackedVector2Array([Vector2(0, 0), Vector2(SET_BACK, 0.015)]), 0.2885, Vector2(-5.0 / 3.0, 0)),
		beige, Vector3(0.05225, LEDGE, 0), n)
	_ws._mesh(Shapes.moulding(PackedVector2Array([Vector2(0, 0), Vector2(SET_BACK, 0.025), Vector2(SET_BACK, 0), Vector2(0, 0)]), top - LEDGE, Vector2(0, -0.6)),
		beige, Vector3(-0.092, (top + LEDGE) * 0.5, 0), n).rotation.z = -PI * 0.5

	# The strip along the bottom, in fields between small ribs: the name, nothing, nothing, the lock, and the switch.
	_slab(-half, half, FLOOR, 0.0375, -0.030, -0.0025, beige, n)
	for x in [-0.199, -0.115, -0.029, 0.057, 0.127, 0.199]:
		_ws._box(Vector3(0.0045, 0.026, 0.006), Vector3(x, 0.0245, -0.0015), beige, n, 0.0008)
	_ws._text("Meridian", Vector3(-0.170, 0.0265, -0.002), 0.0115, Color("7d81b4"), n)
	_ws._turned([[0.0070, 0.0], [0.0070, 0.0012], [0.0060, 0.0018], [0.0, 0.0018]], Vector3(0.088, 0.0255, -0.0025), _ws._mat(Color("a9acab"), 0.3), n, 20)
	_ws._box(Vector3(0.0052, 0.0016, 0.0004), Vector3(0.088, 0.0255, -0.0006), black, n, 0.0)
	# The symbols above the lamps: a disk, and power.
	_ws._facing(Vector2(0.022, 0.0065), Vector3(0.1465, 0.0325, -0.0021), _ws._drawn(Vector2i(176, 52), _draw_symbols), Rect2(0, 0, 176, 52), Vector2i(176, 52), n)
	for lamp: Array in [[0.139, Workshop.AMBER, 11.0], [0.154, Workshop.GREEN, 0.0]]:
		_ws._box(Vector3(0.0078, 0.0048, 0.001), Vector3(lamp[0], 0.0255, -0.0023), black, n, 0.0)
		var small := _ws._on(n, Vector3(lamp[0], 0.0255, -0.0025))
		small.scale = Vector3(0.68, 0.46, 0.4)
		lamps.append(_ws._led(Vector3.ZERO, lamp[1], lamp[2], small))
	_ws._box(Vector3(0.0225, 0.0135, 0.001), Vector3(0.180, 0.0255, -0.0023), line, n, 0.0)
	_ws._box(Vector3(0.021, 0.012, 0.005), Vector3(0.180, 0.0255, -0.0015), pale, n, 0.0012)

	# The badge, and the two stickers every computer came with.
	badge(_ws, n, Vector3(-0.163, 0.119, 0.0), Vector2(0.036, 0.025))
	_ws._quad(Vector2(0.0445, 0.02), Vector3(-0.1585, 0.058, 0.0006), _ws._drawn(Vector2i(285, 128), _draw_stickers), n)

	# The floppy drive, in an opening of its own.
	var fd := Vector3(-0.005, 0.1215, SET_BACK)
	_ws._box(Vector3(0.0965, 0.0230, 0.001), fd, line, n, 0.0)
	_ws._box(Vector3(0.0950, 0.0215, 0.002), fd, _ws._mat(Color("c9bb92"), 0.5), n, 0.0006)
	_ws._box(Vector3(0.088, 0.0042, 0.001), fd + Vector3(0, 0.0045, 0.0009), black, n, 0.0)
	_ws._box(Vector3(0.028, 0.0135, 0.001), fd + Vector3(0, 0.0010, 0.0010), _ws._mat(Workshop.BEIGE_DARK, 0.6), n, 0.0)
	_ws._box(Vector3(0.028, 0.0020, 0.001), fd + Vector3(0, 0.0045, 0.0014), black, n, 0.0)
	_ws._box(Vector3(0.0125, 0.0052, 0.003), fd + Vector3(0.0285, -0.0055, 0.0015), beige, n, 0.0008)
	_ws._box(Vector3(0.0046, 0.0022, 0.001), fd + Vector3(-0.0295, -0.0058, 0.0008), _ws._mat(Color("2c4a34"), 0.3), n, 0.0)

	# The CD-ROM drive, with an empty bay below it.
	var cd := Vector3(0.1235, 0.1185, SET_BACK)
	_ws._box(Vector3(0.1455, 0.042, 0.001), cd, line, n, 0.0)
	_ws._box(Vector3(0.1435, 0.040, 0.004), cd, grey, n, 0.001)
	_ws._box(Vector3(0.1290, 0.0170, 0.001), cd + Vector3(0, 0.0080, 0.0018), line, n, 0.0)
	_ws._box(Vector3(0.1270, 0.0150, 0.003), cd + Vector3(0, 0.0080, 0.0018), grey, n, 0.001)
	_ws._cylinder(0.0026, 0.001, cd + Vector3(-0.0565, -0.0108, 0.0021), black, n, -1.0, 12).rotation.x = PI * 0.5
	_ws._turned([[0.0045, 0.0], [0.0042, 0.003], [0.0, 0.003]], cd + Vector3(-0.042, -0.0108, 0.002), _ws._mat(Workshop.BEIGE_DARK, 0.6), n)
	_ws._box(Vector3(0.0055, 0.0025, 0.001), cd + Vector3(-0.026, -0.0108, 0.0018), _ws._mat(Color("4a3a1c"), 0.3), n, 0.0)
	_ws._text("COMPACT DISC", cd + Vector3(0.0100, -0.0108, 0.0022), 0.0056, ink, n)
	_ws._box(Vector3(0.0145, 0.005, 0.004), cd + Vector3(0.0530, -0.0108, 0.0018), beige, n, 0.001)
	_ws._box(Vector3(0.1455, 0.0395, 0.001), Vector3(0.1235, 0.0595, 0), line, n, 0.0)
	_ws._box(Vector3(0.1435, 0.0375, 0.002), Vector3(0.1235, 0.0595, 0), beige, n, 0.0008)

	# Air slots in the left side. The back is out of sight, so nothing is there.
	for i in 12:
		_ws._box(Vector3(0.001, 0.070, 0.0030), Vector3(-0.2000, 0.082, -0.075 - i * 0.0085), black, n, 0.0)
	_ws._quad(Vector2(0.56, 0.57), Vector3(0, 0.0012, -0.210), _ws._blob, n).rotation.x = -PI * 0.5


## A block of the front, from one x, y and z to another.
func _slab(x0: float, x1: float, y0: float, y1: float, z0: float, z1: float, m: Material, n: Node3D) -> void:
	_ws._box(Vector3(x1 - x0, y1 - y0, z1 - z0), Vector3(x0 + x1, y0 + y1, z0 + z1) * 0.5, m, n, 0.0)


## The maker's badge: a grey oval with a thin dark edge, and the name climbing to the right. The keyboard
## and the monitor have the same one. It faces the +Z of `parent`.
static func badge(ws: Workshop, parent: Node3D, at: Vector3, size: Vector2) -> void:
	var edge := size + Vector2(0.0008, 0.0008)
	ws._mesh(Shapes.loft([[edge.x, edge.y, edge.y * 0.47, 0.0003]], true, false), ws._mat(Color("55524a")), at, parent)
	ws._mesh(Shapes.loft([[size.x, size.y, size.y * 0.47, 0.0006]], true, false), ws._mat(Color("b9b6aa"), 0.45), at, parent)
	var name := ws._text("HELION", at + Vector3(0, 0, 0.0008), size.y * 0.335, LETTERING, parent)
	var slanted := FontVariation.new()
	slanted.base_font = ThemeDB.fallback_font
	slanted.variation_embolden = 0.7
	slanted.variation_transform = Transform2D(Vector2(1, 0.28), Vector2(0, 1), Vector2.ZERO)
	name.font = slanted
	name.rotation.z = 0.42


static func _draw_symbols(c: Control) -> void:
	var ink := Color("6d6552")
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Workshop.BEIGE)
	c.draw_set_transform(Vector2(28, 12), 0.0, Vector2(1.0, 0.45))
	c.draw_arc(Vector2.ZERO, 15, 0, TAU, 24, ink, 4.0, true)
	c.draw_set_transform(Vector2(28, 40), 0.0, Vector2(1.0, 0.45))
	c.draw_arc(Vector2.ZERO, 15, 0, PI, 16, ink, 4.0, true)
	c.draw_set_transform(Vector2.ZERO)
	for x in [13, 43]:
		c.draw_line(Vector2(x, 12), Vector2(x, 40), ink, 3.0, true)
	c.draw_arc(Vector2(148, 26), 17, 0, TAU, 32, ink, 3.0, true)
	c.draw_line(Vector2(148, 15), Vector2(148, 37), ink, 3.0, true)


## The two stickers on the front of the computer, with a gap between them.
static func _draw_stickers(c: Control) -> void:
	var font := c.get_theme_default_font()
	var blue := Color("2d5a86")
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Workshop.BEIGE)
	c.draw_rect(Rect2(0, 0, 134, 128), Color("b4bcc4"))
	c.draw_set_transform(Vector2(67, 52), -0.15, Vector2(1.0, 0.72))
	c.draw_arc(Vector2.ZERO, 50, 0.3, TAU - 0.2, 40, blue, 6.0, true)
	c.draw_set_transform(Vector2.ZERO)
	c.draw_string(font, Vector2(0, 68), "486", HORIZONTAL_ALIGNMENT_CENTER, 134, 42, blue)
	c.draw_string(font, Vector2(0, 118), "PROCESSOR", HORIZONTAL_ALIGNMENT_CENTER, 134, 18, blue)
	c.draw_rect(Rect2(151, 0, 134, 128), Color("d2d6d8"))
	c.draw_string(font, Vector2(151, 24), "Ready for", HORIZONTAL_ALIGNMENT_CENTER, 134, 18, Workshop.BLACK)
	for i in 5:
		c.draw_rect(Rect2(170 + i * 20, 76 - i * 9, 15, 14 + i * 9), [Color("c23b2e"), Color("d9a62c"), Color("3f8f4f"), Color("2f5d8a"), Color("6a4a8a")][i])
	c.draw_string(font, Vector2(151, 116), "MULTIMEDIA", HORIZONTAL_ALIGNMENT_CENTER, 134, 18, Workshop.BLACK)
