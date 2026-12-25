class_name Rucksack
extends RefCounted
## An old canvas rucksack with leather straps, leaning on the wall at z = 0. One strap hangs over the edge
## of what it stands on, which is 40 cm deep.

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var bag := Node3D.new()
	n.add_child(bag)
	bag.position.y = 0.170
	var canvas := _ws._mat(Color("6d6347"))
	var pocket := _ws._mat(Color("665c41"))
	var leather := _ws._mat(Color("4a3122"), 0.5)
	# It isn't full: wide at the foot, and slack at the top.
	var slump := func(v: Vector3) -> Vector3:
		var up := v.y / 0.17
		return Vector3(v.x * (1.0 - 0.09 * up) + sin(v.y * 31.0) * 0.003, v.y + (0.012 * cos(v.x * 14.0) if up > 0.5 else 0.0), v.z * (1.0 - 0.13 * up) + 0.004 * sin(v.x * 23.0 + v.y * 17.0) * smoothstep(0.03, 0.12, v.z))
	_ws._mesh(Shapes.cushion(Vector2(0.340, 0.340), 0.070, [[0.110, 0.186], [0.060, 0.182], [0.030, 0.170], [0.010, 0.145], [0.0, 0.110], [0.0, 0.060], [0.012, 0.025], [0.045, 0.0]], slump),
		canvas, Vector3.ZERO, bag)
	var out := func(v: Vector3) -> Vector3: return v + Vector3(0, 0, 0.010 * -v.y / 0.07)
	_ws._mesh(Shapes.cushion(Vector2(0.200, 0.140), 0.030, [[0.050, 0.046], [0.022, 0.043], [0.007, 0.032], [0.0, 0.015], [0.0, 0.0]], out), pocket, Vector3(0, -0.078, 0.180), bag)
	# The flap over the top, a small one over the pocket, and the straps that hold them. The hems
	# are flaps of their own, a little larger and just behind.
	var flap := _ws._mat(Color("776c4e"))
	var hem := _ws._mat(Color("3f3626"))
	for k in 2:
		_ws._mesh(Shapes.swept([Vector3(0, 0.130, 0.004), Vector3(0, 0.182, 0.030), Vector3(0, 0.196, 0.085), Vector3(0, 0.180, 0.140), Vector3(0, 0.120, 0.180), Vector3(0, 0.040 - k * 0.005, 0.196)], 5, 10,
			_flat_section(0.152 + k * 0.004, 0.006 - k * 0.003, 0.035)), [flap, hem][k], Vector3.ZERO, bag)
		_ws._mesh(Shapes.swept([Vector3(0, -0.012, 0.176), Vector3(0, -0.012, 0.205), Vector3(0, -0.030, 0.224), Vector3(0, -0.066 - k * 0.004, 0.231)], 6, 10,
			_flat_section(0.100 + k * 0.003, 0.005 - k * 0.003, 0.030)), [flap, hem][k], Vector3.ZERO, bag)
	for x: float in [-0.085, 0.085]:
		_ws._mesh(Shapes.swept([Vector3(x, 0.196, 0.110), Vector3(x, 0.170, 0.158), Vector3(x, 0.120, 0.1855), Vector3(x, 0.040, 0.2015), Vector3(x, -0.004, 0.2080 + 0.004)], 3, 10,
			_flat_section(0.0100, 0.0035)), leather, Vector3.ZERO, bag)
		_buckle(Vector3(x, 0.068, 0.1995), bag)
	_ws._mesh(Shapes.swept([Vector3(0, -0.018, 0.2190), Vector3(0, -0.040, 0.2300), Vector3(0, -0.066, 0.2350), Vector3(0, -0.106, 0.2350)], 3, 10, _flat_section(0.0085, 0.0035)), leather, Vector3.ZERO, bag)
	_buckle(Vector3(0, -0.074, 0.2365), bag)
	# A loop to carry it by, and a strap for the shoulder that was left hanging over the edge.
	_ws._mesh(Shapes.tube([Vector3(-0.045, 0.185, 0.030), Vector3(-0.032, 0.222, 0.026), Vector3(0.0, 0.235, 0.024), Vector3(0.032, 0.222, 0.026), Vector3(0.045, 0.185, 0.030)], 0.0055, 4, 6), leather, Vector3.ZERO, bag)
	_ws._mesh(Shapes.swept([Vector3(0.176, -0.130, 0.080), Vector3(0.186, -0.160, 0.150), Vector3(0.184, -0.1655, 0.240), Vector3(0.180, -0.1655, 0.340), Vector3(0.179, -0.1665, 0.3760),
		Vector3(0.179, -0.1780, 0.3940), Vector3(0.179, -0.2050, 0.3960), Vector3(0.179, -0.2650, 0.3945)], 3, 10, _flat_section(0.0130, 0.0035)), leather, Vector3.ZERO, bag)
	for k in 3:
		_ws._turned([[0.0022, 0.0], [0.0, 0.0002]], Vector3(0.179, -0.206 - k * 0.018, 0.3982), _ws._mat(Color("1b201e")), bag, 8)


## The outline of a strap `half` wide each way and `thick` through. It gets narrower by `less` at the
## very end, which rounds the corners of a flap.
func _flat_section(half: float, thick: float, less := 0.0) -> Callable:
	return func(along: float, around: float) -> Vector2:
		const RING := [[0, -1], [-0.9, -1], [-1, -0.4], [-1, 0.4], [-0.9, 1], [0, 1], [0.9, 1], [1, 0.4], [1, -0.4], [0.9, -1], [0, -1]]
		var k: Array = RING[roundi(around * 10)]
		return Vector2(k[0] * (half - less * pow(maxf(0.0, along * 5.0 - 4.0), 2.0)), k[1] * thick * 0.5)


func _buckle(at: Vector3, parent: Node3D) -> void:
	_ws._mesh(Shapes.loft([[0.0200, 0.0140, 0.002, 0.0], [0.0200, 0.0140, 0.002, 0.0040], [0.0275, 0.0215, 0.004, 0.0040], [0.0275, 0.0215, 0.004, 0.0]], false, false), _ws._mat(Color("b4b8ba"), 0.25), at, parent)
	_ws._box(Vector3(0.0028, 0.0180, 0.0024), at + Vector3(0, 0, 0.0042), _ws._mat(Color("b4b8ba"), 0.25), parent, 0.0)
