class_name GateLock
extends RefCounted
## The lock of the gate to the dishes: a box with four wheels, a handle and a lamp. n is at its middle,
## on the post.

const BOLT := Vector3(0.0, -0.078, 0.09)  ## Where the handle is.

var _digits: Array[Label3D] = []
var _lamp: StandardMaterial3D
var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var steel := _ws._mat(Color("8f999d"), 0.6)
	var grey := _ws._mat(Color("59686b"), 0.5)
	var dark := _ws._mat(Color("17191a"))
	_ws._box(Vector3(0.46, 0.27, 0.07), Vector3(0.0, 0, 0.035), grey, n, 0.008)
	_ws._box(Vector3(0.50, 0.03, 0.12), Vector3(0.0, 0.155, 0.055), grey, n, 0.004)  # a small roof
	_ws._box(Vector3(0.345, 0.115, 0.006), Vector3(-0.02, 0.035, 0.071), dark, n, 0.002)
	for i in 4:
		var at := wheel_at(i)
		var wheel := _ws._cylinder(0.047, 0.066, Vector3(at.x, at.y, 0.042), _ws._mat(Color("c9c3ae"), 0.4), n, -1.0, 20)
		wheel.rotation.z = PI * 0.5
		_digits.append(_ws._text("0", Vector3(at.x, at.y, 0.0905), 0.075, Color("1c1f20"), n))
	_ws._cylinder(0.024, 0.03, Vector3(0.0, -0.078, 0.08), steel, n).rotation.x = PI * 0.5
	_ws._box(Vector3(0.17, 0.032, 0.018), Vector3(0.0, -0.078, 0.102), _ws._mat(Color("8f2f28"), 0.5), n, 0.006)
	_lamp = _ws._glow(Workshop.RED)
	_ws._ball(0.012, Vector3(0.195, 0.075, 0.075), _lamp, n, 10)


## Where you take hold of a wheel, 0 to 3 from the left.
static func wheel_at(i: int) -> Vector3:
	return Vector3(-0.02 + (i - 1.5) * 0.083, 0.035, 0.06)


## Shows a number on a wheel.
func turn(i: int, number: int) -> void:
	_digits[i].text = str(number)


## The lamp goes from red to green.
func unlock() -> void:
	_lamp.albedo_color = Color("5fe87c") * 0.3
	_lamp.emission = Color("5fe87c")
