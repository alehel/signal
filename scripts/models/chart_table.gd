class_name ChartTable
extends RefCounted
## A table to unroll charts on, with some that nobody has put back. The wall is at z = 0.

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var steel := _ws._mat(Color("605d52"), 0.5)
	_ws._box(Vector3(1.6, 0.028, 0.80), Vector3(0, 0.726, 0.42), _ws._pine(n, Vector3.RIGHT), n, 0.006)
	for x in [-0.74, 0.74]:
		for z in [0.08, 0.76]:
			_ws._box(Vector3(0.04, 0.712, 0.04), Vector3(x, 0.356, z), steel, n, 0.004)
		_ws._box(Vector3(0.03, 0.05, 0.64), Vector3(x, 0.685, 0.42), steel, n, 0.003)
	for z in [0.08, 0.76]:
		_ws._box(Vector3(1.44, 0.05, 0.03), Vector3(0, 0.685, z), steel, n, 0.003)
	# Rolled charts that nobody has put back.
	for roll: Array in [[Vector3(0.52, 0.776, 0.40), 0.036, 1.36], [Vector3(0.44, 0.772, 0.52), 0.032, 1.52]]:
		var turned := Node3D.new()
		n.add_child(turned)
		turned.position = roll[0]
		turned.rotation.y = roll[2]
		RolledChart.new(_ws, roll[1], 0.80).build(turned)
