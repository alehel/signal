class_name Bookcase
extends RefCounted
## A bookcase, full of books, reels of tape and papers, with a model of the dish on top. The wall is at z = 0.

const SIZE := Vector3(0.90, 1.72, 0.29)

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var w := SIZE.x
	var h := SIZE.y
	var d := SIZE.z
	var wood := _ws._mat(Color("7d5030"), 0.5)
	var dark := _ws._mat(Color("4a3322"), 0.7)
	const SHELVES := [0.09, 0.45, 0.79, 1.11, 1.41]
	_ws._box(Vector3(w - 0.03, 0.08, d - 0.03), Vector3(0, 0.04, (d - 0.03) * 0.5), dark, n, 0.0)
	_ws._box(Vector3(w - 0.02, h - 0.02, 0.008), Vector3(0, h * 0.5, 0.005), dark, n, 0.0)
	for side in [-1.0, 1.0]:
		_ws._box(Vector3(0.022, h, d), Vector3(side * (w - 0.022) * 0.5, h * 0.5, d * 0.5), wood, n, 0.002)
	_ws._box(Vector3(w + 0.02, 0.024, d + 0.012), Vector3(0, h + 0.012, (d + 0.012) * 0.5), wood, n, 0.004)
	for y: float in SHELVES:
		_ws._box(Vector3(w - 0.044, 0.020, d - 0.012), Vector3(0, y - 0.010, (d - 0.012) * 0.5), wood, n, 0.002)
	_ws._quad(Vector2(w + 0.18, d + 0.18), Vector3(0, 0.0036, d * 0.5), _ws._blob, n).rotation.x = -PI * 0.5

	# Each shelf is filled from one side up to a point, and then something else stands there.
	var dice := RandomNumberGenerator.new()
	dice.seed = 1951
	var left := -w * 0.5 + 0.026
	var fill := [0.80, 0.60, 0.83, 0.50, 0.66]
	for k in SHELVES.size():
		var x := left
		var room_: float = (SHELVES[k + 1] if k < SHELVES.size() - 1 else h) - SHELVES[k] - 0.05
		var series := 0
		var c := Color.WHITE
		var tall := 0.0
		var thick := 0.0
		while true:
			if series == 0:
				# Now and then several volumes of the same work.
				series = dice.randi_range(3, 6) if dice.randf() < 0.22 else 1
				c = [Color("5f3430"), Color("34475a"), Color("9a927c"), Color("38503f"), Color("75603a"), Color("44474c"), Color("6b5a48"), Color("7f5138"), Color("4a5a50")][dice.randi() % 9]
				tall = minf(dice.randf_range(0.19, 0.29), room_)
				thick = dice.randf_range(0.018, 0.046)
			series -= 1
			if x + thick > left + fill[k]:
				break
			_volume(Vector3(thick, tall, tall * 0.70), c, Vector3(x + thick * 0.5, SHELVES[k], 0.245 + dice.randf_range(-0.012, 0.004)), 0.0, n)
			x += thick + 0.001
		if fill[k] < 0.80:
			# The last one leans on the others.
			_volume(Vector3(0.026, 0.225, 0.16), Color("8c2f2a"), Vector3(x + 0.052, SHELVES[k] + 0.001, 0.24), 0.20, n)

	# Reels of tape in their boxes, a pile that lies flat, and a model of the dish on top.
	for i in 5:
		var box := _ws._mat([Color("4d5a60"), Color("8f8465"), Color("4d5a60"), Color("6b3a34"), Color("8f8465")][i], 0.7)
		var at := Vector3(0.315 + 0.004 * (i % 2), 0.45 + 0.011 + i * 0.0225, 0.150)
		_ws._box(Vector3(0.180, 0.021, 0.185), at, box, n, 0.002)
		_ws._box(Vector3(0.090, 0.012, 0.001), at + Vector3(-0.02, 0, 0.0930), _ws._mat(Workshop.PAPER), n, 0.0)
	var y := 1.11
	for b: Array in [[Color("5b6b3c"), 0.036, 0.06], [Color("b3ab92"), 0.028, -0.08], [Color("2d4d68"), 0.032, 0.03], [Color("7a3d33"), 0.022, 0.16]]:
		y = _ws._book(b[0], Vector3(0.215, b[1], 0.155), Vector3(0.295, y, 0.165), b[2], n)
	DishModel.new(_ws).build(_ws._on(n, Vector3(0.20, h + 0.024, 0.150), 0.5))
	for i in 3:
		_ws._box(Vector3(0.23, 0.014, 0.30), Vector3(-0.24, h + 0.031 + i * 0.0145, 0.148), _ws._mat([Color("8b8e8f"), Workshop.PAPER, Color("6d7a78")][i], 0.8), n, 0.001).rotation.y = [0.03, -0.05, 0.08][i]


## A book standing up, its spine at `at` and towards you. `lean` is to the left.
func _volume(dims: Vector3, c: Color, at: Vector3, lean: float, parent: Node3D) -> void:
	var b := Node3D.new()
	parent.add_child(b)
	b.position = at
	b.rotation.z = lean
	var cover := _ws._mat(c, 0.6)
	for side in [-1.0, 1.0]:
		_ws._box(Vector3(0.0025, dims.y, dims.z), Vector3(side * (dims.x * 0.5 - 0.00125), dims.y * 0.5, -dims.z * 0.5), cover, b, 0.0)
	_ws._box(Vector3(dims.x, dims.y, 0.005), Vector3(0, dims.y * 0.5, -0.0025), cover, b, 0.0018)
	_ws._box(Vector3(dims.x - 0.005, dims.y - 0.008, dims.z - 0.010), Vector3(0, dims.y * 0.5, -dims.z * 0.5), _ws._mat(Color("d9d2bb")), b, 0.0)
	# Bands of gilt, and a field for the title.
	var gilt := _ws._mat(Color("94835a") if c.get_luminance() < 0.35 else c.darkened(0.45), 0.5)
	for k in [0.12, 0.60, 0.86]:
		_ws._box(Vector3(dims.x - 0.004, 0.0022, 0.0006), Vector3(0, dims.y * k, 0.0002), gilt, b, 0.0)
	_ws._box(Vector3(dims.x * 0.34, dims.y * 0.11, 0.0006), Vector3(0, dims.y * 0.73, 0.0002), gilt, b, 0.0)
