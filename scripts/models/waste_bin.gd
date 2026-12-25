class_name WasteBin
extends RefCounted
## A waste bin with a rolled rim, and paper that was thrown at it.

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


## `rng` says how the paper lies.
func build(n: Node3D, rng := RandomNumberGenerator.new()) -> void:
	var tin := _ws._mat(Color("3a4148"), 0.5)
	_ws._mesh(Shapes.lathe([[0.096, 0.0], [0.1, 0.004], [0.1, 0.012], [0.098, 0.016], [0.1245, 0.225], [0.1275, 0.228], [0.130, 0.272]], 36), tin, Vector3.ZERO, n)
	_ws._mesh(Shapes.lathe([[0.130, 0.271], [0.1335, 0.272], [0.1355, 0.2755], [0.1345, 0.280], [0.131, 0.282], [0.1270, 0.2795], [0.1262, 0.272]], 36), _ws._mat(Color("525a62"), 0.4), Vector3.ZERO, n)
	_ws._mesh(Shapes.lathe([[0.1272, 0.276], [0.095, 0.01], [0.0, 0.01]], 36), _ws._mat(Color("2a2f35"), 0.6), Vector3.ZERO, n)
	for i in 5:
		var out := Vector3(cos(i * 2.4), 0, sin(i * 2.4)) * (0.045 if i < 4 else 0.01)
		_crumple(out + Vector3(rng.randf_range(-0.01, 0.01), 0.215 + i * 0.013, rng.randf_range(-0.01, 0.01)), 0.043, i, n, rng)
	_crumple(Vector3(0.24, 0.033, 0.24), 0.037, 5, n, rng)
	_ws._quad(Vector2(0.36, 0.36), Vector3(0, 0.0036, 0), _ws._blob, n).rotation.x = -PI * 0.5


func _crumple(at: Vector3, r: float, dice: int, n: Node3D, rng: RandomNumberGenerator) -> void:
	var ball := _ws._mesh(Shapes.crumple(r, Workshop.PAPER.darkened([0.04, 0.14, 0.08][dice % 3]), dice), _ws._mat(Color.WHITE), at, n)
	ball.rotation = Vector3(rng.randf(), rng.randf(), rng.randf()) * TAU
