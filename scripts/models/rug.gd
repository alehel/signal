class_name Rug
extends RefCounted
## A rug to put your feet on, woven in bands, with a fringe at both ends. It lies around its origin.

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var red := _ws._grained(Color("8f4334"), "carpet", 3.4)
	var cream := _ws._grained(Color("cdb98c"), "carpet", 3.4)
	var green := _ws._grained(Color("46584a"), "carpet", 3.4)
	var z := -0.62
	for band: Array in [[red, 0.14], [cream, 0.03], [green, 0.10], [cream, 0.03], [red, 0.64], [cream, 0.03], [green, 0.10], [cream, 0.03], [red, 0.14]]:
		_ws._box(Vector3(0.74, 0.010, band[1]), Vector3(0, 0.005, z + band[1] * 0.5), band[0], n, 0.0)
		z += band[1]
	var thread := _ws._mat(Color("cdb98c"))
	for i in 38:
		for end in [-1.0, 1.0]:
			_ws._box(Vector3(0.007, 0.004, 0.045), Vector3(-0.36 + i * 0.01946, 0.003, end * 0.640), thread, n, 0.0).rotation.y = 0.16 * sin(i * 2.1 + end)
