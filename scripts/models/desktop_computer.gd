class_name DesktopComputer
extends RefCounted
## The computer: a flat desktop case for the monitor to stand on, with a floppy drive and a CD-ROM drive.
## The middle of its front is at n.

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var beige := _ws._mat(Workshop.BEIGE, 0.55)
	var grey := _ws._mat(Color("b9b4a2"), 0.55)
	var dark := _ws._mat(Workshop.BEIGE_DARK, 0.6)
	var line := _ws._mat(Color("6d6552"))
	var black := _ws._mat(Workshop.BLACK)
	# The painted steel cover, and the moulded front that is a little larger.
	_ws._box(Vector3(0.426, 0.114, 0.39), Vector3(0, 0.066, -0.215), _ws._mat(Color("bdbcbe"), 0.45), n, 0.003)
	_ws._mesh(Shapes.loft([[0.432, 0.108, 0.004, 0.0, 0.0675], [0.440, 0.116, 0.006, -0.004, 0.0655], [0.440, 0.117, 0.006, -0.026, 0.0655],
		[0.432, 0.112, 0.005, -0.030, 0.0655]]), beige, Vector3.ZERO, n)
	for x in [-0.19, 0.19]:
		for z in [-0.04, -0.38]:
			_ws._cylinder(0.013, 0.010, Vector3(x, 0.005, z), black, n)
	# The seam across the front, and the undercut that slants up to the right.
	_ws._box(Vector3(0.163, 0.001, 0.001), Vector3(-0.1345, 0.0672, 0), line, n, 0.0)
	_ws._box(Vector3(0.355, 0.0011, 0.001), Vector3(0.036, 0.0245, 0), line, n, 0.0).rotation.z = 0.032

	# Maker's mark and the model's name plate.
	_ws._box(Vector3(0.012, 0.010, 0.0015), Vector3(-0.200, 0.1055, 0.0002), _ws._mat(Color("4d5a78"), 0.35), n, 0.0004)
	_ws._text("H", Vector3(-0.200, 0.1055, 0.0013), 0.0095, Color("e4e2d4"), n)
	_ws._text("HELION", Vector3(-0.1765, 0.1055, 0.0004), 0.0085, Color("5c5747"), n)
	_ws._mesh(Shapes.loft([[0.0475, 0.0155, 0.002, 0.0006], [0.0475, 0.0155, 0.002, -0.001]]), line, Vector3(-0.130, 0.1055, 0), n)
	_ws._mesh(Shapes.loft([[0.0460, 0.0140, 0.0015, 0.0012], [0.0460, 0.0140, 0.0015, -0.001]]), beige, Vector3(-0.130, 0.1055, 0), n)
	var slanted := FontVariation.new()
	slanted.base_font = ThemeDB.fallback_font
	slanted.variation_transform = Transform2D(Vector2(1, 0.28), Vector2(0, 1), Vector2.ZERO)
	_ws._text("Meridian", Vector3(-0.1305, 0.1055, 0.0015), 0.0095, Color("3b4fae"), n).font = slanted

	# The power switch and three lights, in a grey strip.
	_ws._mesh(Shapes.loft([[0.084, 0.0195, 0.0095, 0.0008], [0.0855, 0.021, 0.0104, -0.001]]), grey, Vector3(-0.0925, 0.0815, 0), n)
	_ws._round_button(Vector3(-0.1225, 0.0815, 0.0008), 0.0080, beige, line, n)
	_ws._box(Vector3(0.0008, 0.004, 0.0006), Vector3(-0.1225, 0.0815, 0.0049), line, n, 0.0)
	_ws._led(Vector3(-0.103, 0.0815, 0.0005), Workshop.GREEN, 0.0, n)
	_ws._led(Vector3(-0.0825, 0.0815, 0.0005), Workshop.AMBER, 11.0, n)
	_ws._box(Vector3(0.009, 0.007, 0.005), Vector3(-0.062, 0.0815, 0.0005), _ws._mat(Color("4a4a40"), 0.3), n)

	# The floppy drive, behind a plate of its own with a scoop for your thumb.
	var fd := Vector3(0.0066, 0.0715, 0.0)
	_ws._mesh(Shapes.loft([[0.1225, 0.0525, 0.004, 0.0006], [0.1225, 0.0525, 0.004, -0.001]]), line, fd, n)
	_ws._mesh(Shapes.loft([[0.1185, 0.0485, 0.004, 0.0030], [0.1210, 0.0510, 0.004, 0.0018], [0.1210, 0.0510, 0.004, 0.0]]), beige, fd, n)
	_ws._mesh(Shapes.loft([[0.054, 0.002, 0.0008, 0.0034, 0.0, 0.0155], [0.055, 0.002, 0.0008, 0.0028, 0.0, 0.0165]]), dark, fd + Vector3(0, -0.0015, 0), n)
	_ws._box(Vector3(0.094, 0.0075, 0.001), fd + Vector3(0, 0.0035, 0.0034), black, n, 0.0)
	_ws._box(Vector3(0.090, 0.0012, 0.001), fd + Vector3(0, 0.0015, 0.0038), _ws._mat(Color("3d4a5c"), 0.4), n, 0.0)
	_ws._mesh(Shapes.loft([[0.0100, 0.004, 0.001, 0.0062, 0.0, 0.0035], [0.0112, 0.005, 0.001, 0.0028, 0.0, 0.004]]), grey, fd + Vector3(0.0425, -0.0095, 0), n)
	_ws._box(Vector3(0.004, 0.003, 0.001), fd + Vector3(-0.037, -0.013, 0.0032), _ws._mat(Color("2c4a34"), 0.3), n, 0.0)

	# The CD-ROM drive, with a blank bay below it.
	var cd := Vector3(0.143, 0.0955, 0.0)
	_ws._box(Vector3(0.137, 0.039, 0.001), cd, line, n, 0.0)
	_ws._box(Vector3(0.134, 0.036, 0.003), cd, grey, n, 0.001)
	_ws._box(Vector3(0.1225, 0.0165, 0.001), cd + Vector3(-0.001, 0.0075, 0.0013), line, n, 0.0)
	_ws._box(Vector3(0.1205, 0.0145, 0.003), cd + Vector3(-0.001, 0.0075, 0.0013), grey, n, 0.001)
	_ws._cylinder(0.0026, 0.001, cd + Vector3(-0.0525, -0.0105, 0.0016), black, n, -1.0, 12).rotation.x = PI * 0.5
	_ws._box(Vector3(0.013, 0.0045, 0.004), cd + Vector3(-0.036, -0.0105, 0.001), dark, n, 0.001)
	_ws._box(Vector3(0.006, 0.0025, 0.001), cd + Vector3(-0.018, -0.0105, 0.0014), _ws._mat(Color("4a3a1c"), 0.3), n, 0.0)
	_ws._text("COMPACT DISC", cd + Vector3(0.0135, -0.0105, 0.0017), 0.0052, Color("6d6552"), n)
	_ws._box(Vector3(0.0145, 0.005, 0.004), cd + Vector3(0.0495, -0.0105, 0.0014), beige, n, 0.001)
	_ws._box(Vector3(0.137, 0.040, 0.001), Vector3(0.143, 0.0535, 0), line, n, 0.0)
	_ws._box(Vector3(0.1355, 0.0385, 0.002), Vector3(0.143, 0.0535, 0), beige, n, 0.0008)

	# Air slots, and the two stickers every computer came with.
	for i in 3:
		_ws._box(Vector3(0.052, 0.0022, 0.001), Vector3(-0.176, 0.0325 + i * 0.0092, 0), black, n, 0.0)
	_ws._quad(Vector2(0.0445, 0.02), Vector3(-0.121, 0.0425, 0.0008), _ws._drawn(Vector2i(285, 128), _draw_stickers), n)
	_ws._quad(Vector2(0.60, 0.56), Vector3(0, 0.0012, -0.198), _ws._blob, n).rotation.x = -PI * 0.5


## The two stickers on the front of the computer, with a gap between them.
static func _draw_stickers(c: Control) -> void:
	var font := c.get_theme_default_font()
	var blue := Color("2d5a86")
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Workshop.BEIGE)
	c.draw_rect(Rect2(0, 0, 134, 128), Color("b4bcc4"))
	c.draw_set_transform(Vector2(67, 52), -0.15, Vector2(1.0, 0.72))
	c.draw_arc(Vector2.ZERO, 50, 0.3, TAU - 0.2, 40, blue, 6.0, true)
	c.draw_set_transform(Vector2.ZERO)
	c.draw_string(font, Vector2(0, 68), "586", HORIZONTAL_ALIGNMENT_CENTER, 134, 42, blue)
	c.draw_string(font, Vector2(0, 118), "PROCESSOR", HORIZONTAL_ALIGNMENT_CENTER, 134, 18, blue)
	c.draw_rect(Rect2(151, 0, 134, 128), Color("d2d6d8"))
	c.draw_string(font, Vector2(151, 24), "Ready for", HORIZONTAL_ALIGNMENT_CENTER, 134, 18, Workshop.BLACK)
	for i in 5:
		c.draw_rect(Rect2(170 + i * 20, 76 - i * 9, 15, 14 + i * 9), [Color("c23b2e"), Color("d9a62c"), Color("3f8f4f"), Color("2f5d8a"), Color("6a4a8a")][i])
	c.draw_string(font, Vector2(151, 116), "MULTIMEDIA", HORIZONTAL_ALIGNMENT_CENTER, 134, 18, Workshop.BLACK)
