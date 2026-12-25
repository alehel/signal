class_name Door
extends RefCounted
## A door between two rooms, or to the roof. The front door is another kind; see front_door.gd. n is at the
## middle of its lower edge.

const SIZE := Vector2(0.88, 2.035)  ## A little smaller than its doorway.
const THICK := 0.04

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


## Seen from +Z, the handle is on the right (1) or the left (-1). `words` are what it says on the side
## `towards` (1 is +Z).
func build(n: Node3D, handle: float, words := "", towards := 1.0) -> void:
	_ws._box(Vector3(SIZE.x, SIZE.y, THICK), Vector3(0, SIZE.y * 0.5, 0), _ws._mat(Color("59686b"), 0.5), n, 0.002)
	for side in [-1.0, 1.0]:
		var face := Node3D.new()
		n.add_child(face)
		face.position.z = side * (THICK * 0.5 - 0.014)
		face.rotation.y = 0.0 if side > 0.0 else PI
		_build_face(face, handle * side)
		if words and side == towards:
			_ws._box(Vector3(0.26, 0.07, 0.004), Vector3(0, 1.60, 0.018), _ws._mat(Workshop.SIGN_WHITE), face, 0.001)
			_ws._text(words, Vector3(0, 1.60, 0.0206), 0.034, Color("2b2d2f"), face)


## What is on one side of it, whose surface is at z = 0.014: two panels, a kick plate, and the handle, on
## the right (1) or the left (-1).
func _build_face(n: Node3D, side: float) -> void:
	var paint := _ws._mat(Color("59686b"), 0.5)
	var groove := _ws._mat(Color("3a4648"), 0.6)
	var steel := _ws._mat(Color("b4b8ba"), 0.25)
	for y in [0.62, 1.50]:
		var h := 0.72 if y < 1.0 else 0.80
		_ws._box(Vector3(0.64, h, 0.002), Vector3(0, y, 0.0142), groove, n, 0.0)
		_ws._box(Vector3(0.625, h - 0.015, 0.004), Vector3(0, y, 0.0145), paint, n, 0.0015)
	_ws._box(Vector3(0.80, 0.17, 0.002), Vector3(0, 0.105, 0.0150), steel, n, 0.0008)
	# The handle: a plate with a lever and a keyhole.
	var hand := Vector3(side * 0.395, 1.03, 0.014)
	_ws._box(Vector3(0.042, 0.20, 0.006), hand + Vector3(0, -0.02, 0.003), steel, n, 0.002)
	_ws._rod(hand + Vector3(0, 0.02, 0.0), hand + Vector3(0, 0.02, 0.050), 0.009, steel, n)
	_ws._rod(hand + Vector3(side * 0.006, 0.02, 0.046), hand + Vector3(-side * 0.115, 0.02, 0.046), 0.0085, steel, n)
	_ws._box(Vector3(0.006, 0.016, 0.001), hand + Vector3(0, -0.07, 0.0064), _ws._mat(Workshop.BLACK), n, 0.0)
