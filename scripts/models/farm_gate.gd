class_name FarmGate
extends RefCounted
## The gate across the road to the coast: steel bars and a chain. It is shut, but for when
## the service van leaves at the start of the game (see departure.gd). n is at the foot of the post
## on the left, on the ground, and the gate goes along +X from there, and swings with n.

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


## `long` is from post to post, and `rise` how much higher the ground is at the other one.
func build(n: Node3D, long: float, rise: float) -> void:
	var steel := _ws._mat(Color("8f999d"), 0.6)
	var post := Vector3(long, rise, 0)
	var a := post * 0.05
	var b := post * 0.95
	for y in [0.25, 0.48, 0.71, 0.94, 1.2]:
		_ws._rod(a + Vector3(0, y, 0), b + Vector3(0, y, 0), 0.022, steel, n)
	for k in [0.0, 0.5, 1.0]:
		var foot := a.lerp(b, k)
		_ws._rod(foot + Vector3(0, 0.25, 0), foot + Vector3(0, 1.2, 0), 0.022, steel, n)
	_ws._rod(a + Vector3(0, 0.25, 0), b + Vector3(0, 1.2, 0), 0.015, steel, n)
	_ws._mesh(Shapes.tube([b + Vector3(-0.077, 0.94, -0.067), b + Vector3(-0.047, 0.80, 0.037), post + Vector3(-0.079, 0.95, 0.062)], 0.014, 3, 6), _ws._mat(Color("4a4f52"), 0.5), Vector3.ZERO, n)
