class_name Bench
extends RefCounted
## A bench to sit on while you tie your boots: slats screwed to a frame of bent steel tube, with bars to
## put the boots on. The wall is at z = 0.

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var enamel := _ws._mat(Color("4a5551"), 0.5)
	var rubber := _ws._mat(Color("1b1d1e"))
	const TUBE := 0.0135
	var under_slats := 0.432
	for i in 4:
		var slat := [[0.0710, 0.0220, 0.005, 0.650], [0.0760, 0.0265, 0.007, 0.6475], [0.0780, 0.0280, 0.0075, 0.644],
			[0.0780, 0.0280, 0.0075, -0.644], [0.0760, 0.0265, 0.007, -0.6475], [0.0710, 0.0220, 0.005, -0.650]]
		_ws._mesh(Shapes.loft(slat), _ws._pine(n, Vector3.RIGHT), Vector3(0, under_slats + 0.014, 0.070 + i * 0.0900), n).rotation.y = PI * 0.5
		for x: float in [-0.52, 0.52]:
			for side: float in [-0.020, 0.020]:
				var screw := Node3D.new()
				n.add_child(screw)
				screw.position = Vector3(x, under_slats + 0.0282, 0.070 + i * 0.0900 + side)
				screw.rotation.x = -PI * 0.5
				_ws._turned([[0.0062, 0.0], [0.0062, 0.0002], [0.0, 0.0002]], Vector3.ZERO, _ws._mat(Color("2a1a10")), screw, 12)
				_ws._turned([[0.0052, 0.0004], [0.0, 0.0010]], Vector3.ZERO, _ws._mat(Color("83888a"), 0.25), screw, 10)
				_ws._box(Vector3(0.0080, 0.0016, 0.0004), Vector3(0, 0, 0.0012), rubber, screw, 0.0).rotation.z = x * 3.0 + i * 1.9 + side * 40.0
	for x: float in [-0.52, 0.52]:
		# Each end is one tube, bent twice.
		var top := under_slats - TUBE
		var bend := 0.050
		var tube := [Vector3(x, 0.012, 0.052)]
		for q in Shapes.arc(Vector2(0.052 + bend, top - bend), bend, 2.0, 1.0, 6):
			tube.append(Vector3(x, q.y, q.x))
		for q in Shapes.arc(Vector2(0.358 - bend, top - bend), bend, 1.0, 0.0, 6):
			tube.append(Vector3(x, q.y, q.x))
		tube.append(Vector3(x, 0.012, 0.358))
		_ws._mesh(Shapes.tube(tube, TUBE, 1, 12), enamel, Vector3.ZERO, n)
		_ws._rod(Vector3(x, 0.130, 0.052), Vector3(x, 0.130, 0.358), 0.0095, enamel, n)
		for z: float in [0.052, 0.358]:
			_ws._mesh(Shapes.lathe([[0.0, 0.0], [0.0175, 0.0], [0.0185, 0.004], [0.0165, 0.034], [0.0145, 0.036], [0.0130, 0.036]], 14), rubber, Vector3(x, 0, z), n)
			# A bead of weld where the bar meets the leg.
			_ws._mesh(Shapes.lathe([[0.0125, -0.004], [0.0110, 0.0], [0.0095, 0.004]], 10), enamel, Vector3(x, 0.130, z + (TUBE if z < 0.2 else -TUBE)), n).rotation.x = PI * 0.5 if z < 0.2 else -PI * 0.5
	for z: float in [0.100, 0.1525, 0.205, 0.2575, 0.310]:
		_ws._rod(Vector3(-0.535, 0.1435, z), Vector3(0.535, 0.1435, z), 0.0050, enamel, n)
	# A stay under the slats keeps the ends upright.
	_ws._rod(Vector3(-0.52, 0.360, 0.052), Vector3(0.52, 0.360, 0.052), 0.0095, enamel, n)
	_ws._quad(Vector2(1.44, 0.52), Vector3(0, 0.0042, 0.20), _ws._blob, n).rotation.x = -PI * 0.5
