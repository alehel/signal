class_name WindGauge
extends RefCounted
## The mast in the corner of the roof that measures the wind: three cups that turn with it, and a vane
## that points into it.

const HIGH := 2.7          ## Where the crossbar is on the mast.
const ARM := 0.10          ## From the middle to each cup.
const SPEED := 5.4        ## Metres a second, on average: 6 at ten metres up, as wind is measured, and less at this height.
const RATIO := 0.33        ## The cups go about a third as fast as the wind.

var _w: Workshop
var _cups: Node3D
var _vane: Node3D
var _spin := 0.0           ## In radians a second.
var _t := 0.0


func _init(workshop: Workshop) -> void:
	_w = workshop


func build(n: Node3D) -> void:
	var zinc := _w._mat(Color("8d979c"), 0.85)
	var dark := _w._mat(Color("34383a"), 0.7)
	_w._rod(Vector3.ZERO, Vector3(0, 3.0, 0), 0.022, zinc, n, 0.014)
	var bar := Vector3(0, HIGH, 0)
	_w._rod(bar - Vector3(0.3, 0, 0), bar + Vector3(0.3, 0, 0), 0.009, zinc, n)
	for x: float in [-0.3, 0.3]:
		_w._rod(bar + Vector3(x, 0, 0), bar + Vector3(x, 0.10, 0), 0.009, dark, n)

	_cups = _turning(n, bar + Vector3(-0.3, 0.12, 0))
	_w._cylinder(0.012, 0.03, Vector3.ZERO, dark, _cups)
	for i in 3:
		var out := Vector3.RIGHT.rotated(Vector3.UP, i * TAU / 3.0)
		_w._rod(Vector3.ZERO, out * ARM, 0.004, zinc, _cups)
		# Hollow, with the round side ahead.
		var ahead := Vector3.UP.cross(out)
		for shell: Array in [[0.034, 0.0], [0.030, 0.001]]:
			var bowl := []
			for k in 6:
				var a := k * PI / 10.0
				bowl.append([shell[0] * cos(a), shell[0] * sin(a) + shell[1]])
			var cup := _w._mesh(Shapes.lathe(bowl if shell[1] == 0.0 else _inside_out(bowl), 14), dark, out * ARM, _cups)
			cup.quaternion = Quaternion(Vector3.UP, ahead)

	_vane = _turning(n, bar + Vector3(0.3, 0.12, 0))
	_w._cylinder(0.012, 0.03, Vector3.ZERO, dark, _vane)
	_w._rod(Vector3(-0.13, 0, 0), Vector3(0.17, 0, 0), 0.005, zinc, _vane)
	_w._ball(0.013, Vector3(-0.13, 0, 0), dark, _vane, 10)
	_w._box(Vector3(0.12, 0.09, 0.004), Vector3(0.19, 0.012, 0), dark, _vane, 0.0)


## `gust` is how hard it blows here, as in Wilds.gust().
func tick(gust: float, delta: float) -> void:
	_t += delta
	# They take half a second to follow the wind, and a little longer when it drops.
	var goal := gust * SPEED * RATIO / ARM
	_spin = lerpf(_spin, goal, 1.0 - exp(-delta / (0.40 if goal > _spin else 0.55)))
	_cups.rotate_y(_spin * delta)
	# The wind never comes from quite the same side.
	var away := 0.16 * sin(_t * 0.53) + 0.10 * sin(_t * 1.27 + 2.0) + 0.05 * gust * sin(_t * 3.9 + 1.0)
	_vane.rotation.y = -Wilds.DOWNWIND.angle() + away


func _turning(n: Node3D, where: Vector3) -> Node3D:
	var part := _w._on(n, where)
	_w._moving.append(part)
	return part


static func _inside_out(bowl: Array) -> Array:
	var other := bowl.duplicate()
	other.reverse()
	return other
