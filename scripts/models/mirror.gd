class_name Mirror
extends RefCounted
## A framed mirror. It shows no reflection, only a sheen like that of the window. The origin is on the wall,
## behind the middle of it.

const SIZE := Vector2(0.50, 0.70)

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	_ws._mesh(Shapes.halo(SIZE + Vector2(0.03, 0.03), 0.03, 0.7), _ws._blob, Vector3(0, -0.01, 0.0012), n)
	var rim := PackedVector2Array([Vector2(0.004, -0.004), Vector2(0.018, 0.0), Vector2(0.022, 0.008), Vector2(0.018, 0.026), Vector2(0.0, 0.028)])
	_ws._frame(SIZE, Vector3.ZERO, rim, _ws._pine(n, Vector3.RIGHT), n)
	var glass := _ws._quad(SIZE, Vector3(0, 0, 0.006), _ws._mat(Color.WHITE, 0.15), n)
	var sheen := PackedColorArray()
	for v: Vector3 in glass.arrays[Mesh.ARRAY_VERTEX]:
		sheen.append(Color("66736f").lerp(Color("a9b4ae"), 0.5 + 0.5 * (v.x / SIZE.x + v.y / SIZE.y)))
	glass.arrays[Mesh.ARRAY_COLOR] = sheen
