class_name NightStand
extends RefCounted
## A night stand with a lamp that is on, a clock, a book and a mug. The wall is at z = 0.

const SIZE := Vector2(0.42, 0.34)

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var w := SIZE.x
	var d := SIZE.y
	var wood := _ws._mat(Color("7d5030"), 0.5)
	var dark := _ws._mat(Color("38281c"), 0.6)
	var brass := _ws._mat(Color("a98a4a"), 0.3)
	var top := 0.56
	_ws._box(Vector3(w, 0.022, d), Vector3(0, top - 0.011, d * 0.5), wood, n, 0.005)
	for x in [-1.0, 1.0]:
		_ws._box(Vector3(0.018, 0.36, d - 0.03), Vector3(x * (w * 0.5 - 0.022), 0.36, d * 0.5), wood, n, 0.002)
		for z in [0.045, d - 0.045]:
			_ws._cylinder(0.011, 0.18, Vector3(x * (w * 0.5 - 0.035), 0.09, z), wood, n, 0.018, 12)
	_ws._box(Vector3(w - 0.05, 0.36, 0.010), Vector3(0, 0.36, 0.022), dark, n, 0.0)
	_ws._box(Vector3(w - 0.05, 0.016, d - 0.035), Vector3(0, 0.188, d * 0.5), wood, n, 0.002)
	_ws._box(Vector3(w - 0.05, 0.016, d - 0.035), Vector3(0, 0.400, d * 0.5), wood, n, 0.002)
	# The drawer, over an open shelf with a few books lying on it.
	_ws._box(Vector3(w - 0.068, 0.124, 0.018), Vector3(0, 0.474, d - 0.022), wood, n, 0.004)
	_ws._ball(0.012, Vector3(0, 0.474, d - 0.002), brass, n, 12)
	var y := 0.196
	for b: Array in [[Color("2c4a66"), 0.034, 0.06], [Color("8c2f2a"), 0.026, -0.10], [Color("a8802f"), 0.030, 0.03]]:
		y = _ws._book(b[0], Vector3(0.20, b[1], 0.145), Vector3(-0.02, y, d * 0.5 + 0.02), b[2], n)

	# The lamp: a glazed foot, a brass neck, and a cloth shade glowing from inside.
	var lamp := Vector3(0.075, top, 0.13)
	_ws._mesh(Shapes.lathe([[0.050, 0.0], [0.052, 0.006], [0.046, 0.012], [0.058, 0.040], [0.062, 0.068], [0.052, 0.100], [0.028, 0.126], [0.016, 0.136], [0.0, 0.137]], 28), _ws._mat(Color("4f7a74"), 0.3), lamp, n)
	_ws._cylinder(0.006, 0.07, lamp + Vector3(0, 0.165, 0), brass, n, -1.0, 10)
	var shade := _ws._glow(Color("ffb765"))
	shade.albedo_color = Color("c99a62")
	shade.emission_energy_multiplier = 0.72
	_ws._shine("bed lamp", shade, shade.albedo_color)
	_ws._mesh(Shapes.lathe([[0.112, 0.175], [0.074, 0.325], [0.071, 0.325], [0.109, 0.175], [0.112, 0.175]], 32), shade, lamp, n)
	for ring in [[0.1125, 0.175], [0.0745, 0.323]]:
		_ws._mesh(Shapes.lathe([[ring[0] - 0.004, ring[1] - 0.002], [ring[0] + 0.001, ring[1] - 0.002], [ring[0] + 0.001, ring[1] + 0.005], [ring[0] - 0.004, ring[1] + 0.005]], 32), _ws._mat(Color("8a5f38")), lamp, n)
	var bulb := _ws._shine("bed lamp", _ws._glow(Color("ffe2b0")), Color("d6d3c8"))
	_ws._ball(0.026, lamp + Vector3(0, 0.225, 0), bulb, n, 14)
	_ws._switched("bed lamp", _ws._omni(lamp + Vector3(0.0, 0.30, 0.10), Color("ffb468"), 0.75, 2.6, n))

	# A clock radio that agrees with the clock on the wall, a book face down, and a mug.
	var radio := Node3D.new()
	n.add_child(radio)
	radio.position = Vector3(-0.095, top, 0.10)
	radio.rotation.y = -0.18
	_ws._box(Vector3(0.150, 0.052, 0.085), Vector3(0, 0.028, 0), _ws._mat(Color("2b2622"), 0.5), radio, 0.006)
	_ws._box(Vector3(0.090, 0.032, 0.002), Vector3(-0.018, 0.028, 0.0425), _ws._mat(Color("140907"), 0.3), radio, 0.0)
	_ws._text("22:07", Vector3(-0.018, 0.028, 0.0440), 0.030, Color("ff5a3c"), radio).shaded = false
	_ws._book(Color("5d3a52"), Vector3(0.115, 0.022, 0.170), Vector3(-0.115, top, 0.245), 0.25, n)
	_ws._mesh(Shapes.lathe([[0.0, 0.004], [0.030, 0.0], [0.034, 0.004], [0.036, 0.082], [0.034, 0.084], [0.032, 0.082], [0.031, 0.066], [0.0, 0.066]], 24), _ws._mat(Color("d8c9a4"), 0.4), Vector3(0.10, top, 0.275), n)
	_ws._mesh(Shapes.tube([Vector3(0.134, top + 0.066, 0.275), Vector3(0.158, top + 0.060, 0.275), Vector3(0.160, top + 0.034, 0.275), Vector3(0.134, top + 0.022, 0.275)], 0.0048, 5, 7), _ws._mat(Color("d8c9a4"), 0.4), Vector3.ZERO, n)
	_ws._quad(SIZE + Vector2(0.16, 0.16), Vector3(0, 0.0036, d * 0.5), _ws._blob, n).rotation.x = -PI * 0.5
