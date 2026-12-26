class_name ComputerSpeaker
extends RefCounted
## One of a pair of loose loudspeakers for the computer, on a stand of its own that holds it at the height of the
## screen. n is on the desk under it. It follows a Yamaha YST-M10 of 1994: reference/props/desktop_computer/README.md.

const SIZE := Vector3(0.094, 0.225, 0.130)
const RAISED := 0.300  ## How high up it stands.
const CONTROLS := Vector2i(280, 104)

var _ws: Workshop
var _is_right: bool  ## This one has the controls.


func _init(workshop: Workshop, is_right: bool) -> void:
	_ws = workshop
	_is_right = is_right


func build(n: Node3D) -> void:
	var beige := _ws._mat(Workshop.BEIGE, 0.55)
	var steel := _ws._mat(Color("4a4a45"), 0.5)
	# The stand: a heavy foot, a post at the back, and a small shelf.
	_ws._mesh(Shapes.loft([[0.074, 0.114, 0.012, 0.007], [0.078, 0.118, 0.014, 0.005], [0.078, 0.118, 0.014, 0.0]], true, false), steel, Vector3.ZERO, n).rotation.x = -PI * 0.5
	_ws._cylinder(0.0075, RAISED - 0.008, Vector3(0, RAISED * 0.5, -0.020), steel, n, -1.0, 14)
	_ws._box(Vector3(0.070, 0.005, 0.096), Vector3(0, RAISED - 0.0025, 0), steel, n, 0.001)
	_ws._quad(Vector2(0.13, 0.17), Vector3(0, 0.0012, 0), _ws._blob, n).rotation.x = -PI * 0.5

	# Its cable goes down behind it, and in behind the computer.
	var inwards := -1.0 if _is_right else 1.0
	_ws._mesh(Shapes.tube([Vector3(0, RAISED + 0.06, -0.055), Vector3(0, RAISED + 0.04, -0.085), Vector3(0, 0.12, -0.075), Vector3(0, 0.004, -0.110),
		Vector3(0.01 * inwards, 0.003, -0.24), Vector3(0.11 * inwards, 0.003, -0.345)], 0.0018, 4, 5), _ws._mat(Workshop.BLACK, 0.6), Vector3.ZERO, n)

	# The box narrows upwards. A grille covers all of its front but the foot of it.
	var middle := Vector3(0, RAISED + SIZE.y * 0.5, 0)
	var half := SIZE * 0.5
	var sections := []
	for k: Array in [[0.0, 1.0, 1.0], [0.5, 0.965, 0.97], [1.0, 0.90, 0.90]]:
		var deep: float = SIZE.z * k[2]
		sections.push_front([SIZE.x * k[1], deep, 0.004, RAISED + SIZE.y * k[0], deep * 0.5 - half.z])
	_ws._mesh(Shapes.loft(sections, true, false), beige, Vector3.ZERO, n).rotation.x = -PI * 0.5
	var face := Vector2(0.076, 0.176)
	var grille := _ws._quad(face, middle + Vector3(0, 0.017, half.z + 0.0006), _ws._drawn(Vector2i(64, 64), _draw_grille), n)
	var uvs: PackedVector2Array = grille.arrays[Mesh.ARRAY_TEX_UV]
	for i in uvs.size():
		uvs[i] *= (face / 0.0066).round()  # the drawing is one 6.6 mm tile
	grille.arrays[Mesh.ARRAY_TEX_UV] = uvs
	# A darker plate at the foot, with three knobs on the right one.
	var plate := Vector3(0, RAISED + 0.021, half.z)
	_ws._box(Vector3(0.070, 0.026, 0.002), plate, _ws._mat(Workshop.BEIGE_DARK, 0.5), n, 0.0006)
	if _is_right:
		_ws._facing(Vector2(0.070, 0.026), plate + Vector3(0, 0, 0.0012), _ws._drawn(CONTROLS, _draw_controls), Rect2(Vector2.ZERO, CONTROLS), CONTROLS, n)
		for i in 3:
			_ws._turned([[0.0058, 0.0], [0.0054, 0.006], [0.0, 0.006]], plate + Vector3((i - 1) * 0.021, -0.003, 0.001), beige, n)


static func _draw_controls(c: Control) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Workshop.BEIGE_DARK)
	for i in 3:
		c.draw_string(c.get_theme_default_font(), Vector2(i * 84 + 6, 20), ["POWER", "PRESENCE", "VOLUME"][i], HORIZONTAL_ALIGNMENT_CENTER, 100, 13, Color("3f3b30"))


## One tile of a grille: staggered holes punched in painted metal.
static func _draw_grille(c: Control) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color("c4bca4"))
	for at in [Vector2(16, 16), Vector2(48, 16), Vector2(0, 48), Vector2(32, 48), Vector2(64, 48)]:
		c.draw_circle(at, 10.5, Color("2b2923"), true, -1.0, true)
