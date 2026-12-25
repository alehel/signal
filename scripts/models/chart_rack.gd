class_name ChartRack
extends RefCounted
## A rack of pigeonholes, for charts that are kept rolled up. The wall is at z = 0.

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	const CELL := 0.206
	const COLS := 6
	const ROWS := 7
	const DEEP := 0.46
	var w := COLS * CELL
	var h := ROWS * CELL
	_ws._box(Vector3(w + 0.016, 0.10, DEEP - 0.04), Vector3(0, 0.05, DEEP * 0.5 - 0.02), _ws._mat(Color("38281c"), 0.6), n, 0.0)
	_ws._box(Vector3(w, h, 0.01), Vector3(0, 0.10 + h * 0.5, 0.006), _ws._mat(Color("4a3322")), n, 0.0)
	for i in COLS + 1:
		_ws._box(Vector3(0.014, h + 0.014, DEEP), Vector3(i * CELL - w * 0.5, 0.10 + h * 0.5, DEEP * 0.5), _ws._pine(n, Vector3.UP), n, 0.002)
	for j in ROWS + 1:
		_ws._box(Vector3(w, 0.014, DEEP - 0.002), Vector3(0, 0.10 + j * CELL, DEEP * 0.5), _ws._pine(n, Vector3.RIGHT), n, 0.002)
	var dice := RandomNumberGenerator.new()
	dice.seed = 1420
	for i in COLS:
		for j in ROWS:
			var count := dice.randi_range(0, 4)
			var x := (i + 0.5) * CELL - w * 0.5
			var y := 0.107 + j * CELL
			for k in count:
				# Two on the bottom, and more on top of those.
				var radius := dice.randf_range(0.030, 0.042)
				var place := Vector3(x + (-0.046 if k % 2 == 0 else 0.046), y + radius + (0.076 if k > 1 else 0.0), DEEP - 0.02 + dice.randf_range(-0.05, 0.05))
				RolledChart.new(_ws, radius, 0.40).build(n, place)
	_ws._quad(Vector2(w + 0.16, 0.62), Vector3(0, 0.0042, 0.24), _ws._blob, n).rotation.x = -PI * 0.5
