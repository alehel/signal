class_name ChestOfDrawers
extends RefCounted
## A chest of four drawers, on legs. It stands a little out from the wall, at z = 0, as the skirting
## makes it, so the cable of the radio can go down behind.

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var dark := _ws._mat(Color("1d1510"))
	var brass := _ws._mat(Color("a98a4a"), 0.3)
	var across := _ws._pine(n, Vector3.RIGHT)
	const FOOT := 0.135  # where the legs end
	const BACK := 0.022
	# Two sides, a bottom, and a top that reaches out past them, with rounded corners.
	for s in [-1.0, 1.0]:
		_ws._box(Vector3(0.020, 0.790 - FOOT, 0.380 - BACK), Vector3(s * 0.440, (0.790 + FOOT) * 0.5, (0.380 + BACK) * 0.5), _ws._pine(n, Vector3.UP), n, 0.002)
	_ws._box(Vector3(0.862, 0.018, 0.378 - BACK), Vector3(0, FOOT + 0.009, (0.378 + BACK) * 0.5), across, n, 0.002)
	_ws._mesh(Shapes.loft([[0.938, 0.400, 0.010, 0.0240], [0.946, 0.408, 0.013, 0.0225], [0.950, 0.412, 0.014, 0.0190], [0.950, 0.412, 0.014, 0.0080], [0.942, 0.404, 0.012, 0.0030], [0.924, 0.386, 0.010, 0.0]]),
		across, Vector3(0, 0.790, 0.214), n).rotation.x = -PI * 0.5
	# Turned legs that lean out a little, in brass shoes, under a frame that is set back.
	_ws._box(Vector3(0.800, 0.030, 0.270), Vector3(0, FOOT - 0.014, 0.200), _ws._mat(Color("38281c"), 0.6), n, 0.002)
	for x in [-1.0, 1.0]:
		for z in [-1.0, 1.0]:
			var leg := Node3D.new()
			n.add_child(leg)
			leg.position = Vector3(x * 0.368, FOOT, 0.200 + z * 0.115)
			leg.rotation = Vector3(-z * 0.09, 0, x * 0.09)
			_ws._mesh(Shapes.turned([[0.0115, -0.112], [0.0190, -0.020], [0.0200, 0.0]], 16), _ws._mat(Color("7d5030"), 0.5), Vector3.ZERO, leg)
			_ws._mesh(Shapes.turned([[0.0, -0.1352], [0.0095, -0.1350], [0.0108, -0.1330], [0.0128, -0.1110], [0.0110, -0.1100]], 16), brass, Vector3.ZERO, leg)

	var top := 0.787
	for i in 4:
		var h: float = [0.132, 0.150, 0.165, 0.175][i]
		var y := top - h * 0.5
		# The second was left open a little.
		var out := 0.056 if i == 1 else 0.0
		_ws._box(Vector3(0.860, h + 0.003, 0.330 if i != 1 else 0.150), Vector3(0, y, 0.195 if i != 1 else 0.105), dark, n, 0.0)
		var d := Node3D.new()
		n.add_child(d)
		d.position = Vector3(0, y, out)
		_ws._mesh(Shapes.loft([[0.844, h - 0.010, 0.003, 0.3825], [0.852, h - 0.002, 0.004, 0.3800], [0.854, h, 0.004, 0.3770], [0.854, h, 0.004, 0.3640]]), across, Vector3.ZERO, d)
		for x in [-0.25, 0.25]:
			_pull(Vector3(x, 0, 0.3823), brass, d)
		if i == 1:
			_fill_drawer(h, d)
		if i == 0:
			# A plate round the keyhole. Nobody has seen the key for years.
			_ws._mesh(Shapes.loft([[0.018, 0.030, 0.0088, 0.0018], [0.020, 0.032, 0.0098, 0.0]], true, false), brass, Vector3(0, 0.008, 0.3823), d)
			_ws._turned([[0.0032, 0.0], [0.0, 0.0002]], Vector3(0, 0.0115, 0.3853), dark, d, 12)
			_ws._box(Vector3(0.0032, 0.0100, 0.0010), Vector3(0, 0.0060, 0.3850), dark, d, 0.0)
		top -= h + 0.003
	_ws._quad(Vector2(1.06, 0.56), Vector3(0, 0.0042, 0.22), _ws._blob, n).rotation.x = -PI * 0.5


## A turned brass knob on a plate.
func _pull(at: Vector3, m: Material, parent: Node3D) -> void:
	_ws._mesh(Shapes.turned([[0.0185, 0.0], [0.0185, 0.0012], [0.0170, 0.0026], [0.0095, 0.0034], [0.0066, 0.0060], [0.0062, 0.0105], [0.0095, 0.0135], [0.0132, 0.0170],
		[0.0142, 0.0205], [0.0132, 0.0240], [0.0095, 0.0268], [0.0, 0.0280]], 20), m, at, parent).rotation.x = PI * 0.5


## What shows of a drawer that isn't shut: its sides of pale wood, and the clothes in it.
func _fill_drawer(h: float, d: Node3D) -> void:
	var birch := _ws._mat(Color("a58a62"), 0.6)
	for s in [-1.0, 1.0]:
		_ws._box(Vector3(0.012, h - 0.030, 0.200), Vector3(s * 0.412, -0.006, 0.266), birch, d, 0.001)
	_ws._box(Vector3(0.812, h - 0.030, 0.010), Vector3(0, -0.006, 0.359), birch, d, 0.001)
	_ws._box(Vector3(0.812, 0.006, 0.200), Vector3(0, -h * 0.5 + 0.018, 0.262), birch, d, 0.0)
	# Folded: [x, width, colour, how high it reaches]
	for c: Array in [[-0.265, 0.250, Color("56636b"), 0.040], [0.000, 0.246, Color("b3ab96"), 0.026], [0.262, 0.248, Color("6b3a33"), 0.044]]:
		for k in 2:
			var y: float = c[3] - k * 0.026
			_ws._mesh(Shapes.loft([[c[1] - 0.020, 0.006, 0.003, 0.352], [c[1] - 0.004, 0.020, 0.010, 0.346], [c[1], 0.025, 0.012, 0.336], [c[1], 0.025, 0.012, 0.200]], true, false, true),
				_ws._mat(c[2] if k == 0 else (c[2] as Color).darkened(0.10)), Vector3(c[0], y - 0.0125, -0.004 * k), d)
