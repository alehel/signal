class_name Desk
extends RefCounted
## The desk: a laminate top on a steel frame, with three drawers. n is on the floor.

const HEIGHT := 0.74
const SHEET := Vector2i(272, 376)  ## For the cards on the drawers and the tag.

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	# 1.1 m deep: a tube monitor needs that much to stand at a comfortable distance.
	# The laminate lies in a band of dark plastic that goes round the edge.
	var laminate := _ws._grained(Color("966844"), "wood", 1.0)
	laminate.albedo_texture = Shapes.laminate()
	laminate.roughness = 0.5
	laminate.uv1_scale = Vector3(1 / 2.4, 1 / 1.2, 1 / 1.2)
	laminate.uv1_offset = Vector3(0.5, 0.5, 0.6)
	var steel := _ws._mat(Color("605d52"), 0.5)
	var fold := _ws._mat(Color("716d60"), 0.5)
	var chrome := _ws._mat(Color("a4a6a6"), 0.25)
	var edge := _ws._mat(Color("38281c"), 0.6)
	var flat := Vector3(-PI * 0.5, 0, 0)
	_ws._mesh(Shapes.loft([[2.293, 1.105, 0.0165, 0.0], [2.293, 1.105, 0.0165, -0.004]], true, false), laminate, Vector3(0, HEIGHT, -0.119), n).rotation = flat
	_ws._mesh(Shapes.loft([[2.293, 1.105, 0.0165, -0.0006], [2.297, 1.109, 0.0185, -0.0006], [2.300, 1.112, 0.020, -0.0028], [2.300, 1.112, 0.020, -0.0365],
		[2.296, 1.108, 0.018, -0.0395]], false), edge, Vector3(0, HEIGHT, -0.119), n).rotation = flat

	# Steel under it: a panel at each end, between two posts on levelling feet.
	for x: float in [-1.1, 1.1]:
		for z: float in [-0.6, 0.35]:
			_ws._box(Vector3(0.05, 0.673, 0.05), Vector3(x, 0.3635, z), steel, n, 0.009)
			_ws._mesh(Shapes.lathe([[0.021, 0.0], [0.021, 0.006], [0.017, 0.011], [0.006, 0.012]], 14), _ws._mat(Workshop.BLACK, 0.5), Vector3(x, 0, z), n)
			_ws._cylinder(0.006, 0.02, Vector3(x, 0.02, z), chrome, n, -1.0, 10)
		_ws._box(Vector3(0.026, 0.60, 0.91), Vector3(x, 0.375, -0.125), steel, n)
		_ws._box(Vector3(0.042, 0.05, 0.91), Vector3(x, 0.075, -0.125), fold, n, 0.005)
		_ws._box(Vector3(0.042, 0.04, 0.91), Vector3(x, 0.679, -0.125), fold, n, 0.005)
	# The rail under the front, and the modesty panel with its folded lower edge.
	_ws._box(Vector3(1.735, 0.04, 0.022), Vector3(-0.2125, 0.679, 0.352), fold, n)
	_ws._box(Vector3(2.15, 0.35, 0.014), Vector3(0, 0.525, -0.555), steel, n, 0.002)
	_ws._box(Vector3(2.15, 0.014, 0.03), Vector3(0, 0.352, -0.545), fold, n, 0.003)
	for x: float in [-0.72, 0.0, 0.52]:
		_ws._box(Vector3(0.05, 0.32, 0.012), Vector3(x, 0.525, -0.546), fold, n, 0.004)
		for y: float in [0.40, 0.65]:
			_ws._mesh(Shapes.lathe([[0.006, 0.0], [0.005, 0.002], [0.0, 0.0026]], 10), chrome, Vector3(x, y, -0.540), n).rotation.x = PI * 0.5
	_build_pedestal(steel, fold, chrome, n)
	_build_grommet(n)
	# Nothing casts a shadow right at the floor, so the feet get a soft one of their own.
	_ws._quad(Vector2(0.16, 0.16), Vector3(-1.1, 0.0036, 0.35), _ws._blob, n).rotation.x = -PI * 0.5
	_ws._quad(Vector2(0.62, 1.16), Vector3(0.86, 0.0036, -0.12), _ws._blob, n).rotation.x = -PI * 0.5


## The drawers: a steel case with the fronts set back a little inside it.
func _build_pedestal(steel: Material, fold: Material, chrome: Material, n: Node3D) -> void:
	var putty := _ws._mat(Color("b6ab8c"), 0.5)
	var pale := _ws._mat(Color("c2b89a"), 0.5)
	var dark := _ws._mat(Color("24231f"))
	var sheet := _ws._drawn(SHEET, _draw_sheet)
	_ws._box(Vector3(0.36, 0.05, 0.88), Vector3(0.86, 0.025, -0.14), dark, n, 0.0)
	_ws._box(Vector3(0.40, 0.64, 0.92), Vector3(0.86, 0.37, -0.13), dark, n, 0.0)
	for x: float in [-0.204, 0.204]:
		_ws._box(Vector3(0.012, 0.65, 0.97), Vector3(0.86 + x, 0.37, -0.113), steel, n, 0.003)
	_ws._box(Vector3(0.40, 0.012, 0.95), Vector3(0.86, 0.051, -0.105), steel, n, 0.003)
	_ws._box(Vector3(0.40, 0.012, 0.95), Vector3(0.86, 0.689, -0.105), steel, n, 0.003)
	# A pressed panel in the side towards your knees.
	_ws._box(Vector3(0.004, 0.53, 0.78), Vector3(0.6495, 0.37, -0.12), fold, n, 0.0015)
	var y := 0.6805
	for i in 3:
		var h: float = [0.148, 0.148, 0.312][i]
		y -= h * 0.5
		_ws._mesh(Shapes.loft([[0.378, h - 0.010, 0.004, 0.0], [0.386, h - 0.002, 0.006, -0.006], [0.386, h - 0.002, 0.006, -0.024]], true, false),
			putty, Vector3(0.86, y, 0.367), n)
		var top := y + h * 0.5
		# A cup to pull it by, in a shallow pressing, and a card in a frame.
		_ws._mesh(Shapes.loft([[0.128, 0.040, 0.010, 0.0012], [0.132, 0.044, 0.012, 0.0]], true, false), pale, Vector3(0.86, top - 0.093, 0.367), n)
		_ws._mesh(_ws._cup_pull(), _ws._mat(Color("85867f"), 0.25), Vector3(0.86, top - 0.103, 0.368), n)
		_ws._box(Vector3(0.076, 0.028, 0.004), Vector3(0.86, top - 0.036, 0.367), chrome, n, 0.0015)
		_card(Vector2(0.068, 0.020), Vector3(0.86, top - 0.036, 0.3702), 0.0, sheet, Rect2(0, i * 80, 272, 80), n)
		y -= h * 0.5 + 0.005
	# The lock, with its key left in.
	var lock := Vector3(1.012, 0.642, 0.367)
	_ws._mesh(Shapes.lathe([[0.0125, 0.0], [0.0125, 0.002], [0.0105, 0.004], [0.008, 0.004], [0.008, 0.0032], [0.0, 0.0032]], 20), chrome, lock, n).rotation.x = PI * 0.5
	_ws._box(Vector3(0.0022, 0.007, 0.012), lock + Vector3(0, 0, 0.009), chrome, n).rotation.z = 0.7
	_ws._box(Vector3(0.0030, 0.019, 0.015), lock + Vector3(0, 0, 0.021), chrome, n, 0.0013).rotation.z = 0.7
	_card(Vector2(0.068, 0.034), Vector3(0.647, 0.60, 0.21), -PI * 0.5, sheet, Rect2(0, 240, 272, 136), n)


## A card standing up, showing the part of a drawn sheet inside `cut`. It faces you, or
## to the side when turned by `yaw`.
func _card(dims: Vector2, at: Vector3, yaw: float, sheet: StandardMaterial3D, cut: Rect2, n: Node3D) -> void:
	var stand := Node3D.new()
	n.add_child(stand)
	stand.position = at
	stand.rotation = Vector3(PI * 0.5, yaw, 0)
	_ws._sticker(dims, Vector3.ZERO, sheet, cut, stand, SHEET)


## The hole in the desk behind the computer, where its cables go down.
func _build_grommet(n: Node3D) -> void:
	var plastic := _ws._mat(Color("2c231c"), 0.5)
	var at := Vector3(0.40, HEIGHT, -0.50)
	_ws._mesh(Shapes.lathe([[0.037, 0.0], [0.037, 0.0015], [0.0345, 0.0032], [0.030, 0.0032], [0.028, 0.0012]], 24), plastic, at, n)
	_ws._mesh(Shapes.lathe([[0.029, 0.0011], [0.0, 0.0011]], 24), _ws._mat(Color("0c0b0a")), at, n)
	# The lid covers all but a slot at the back.
	var lid := _ws._mesh(Shapes.loft([[0.053, 0.036, 0.012, 0.0032], [0.055, 0.038, 0.013, 0.0014]], true, false), _ws._mat(Color("3a3027"), 0.5), at + Vector3(0, 0, 0.0075), n)
	lid.rotation.x = -PI * 0.5


## The cards on the three drawers, and below them the tag with the desk's number.
static func _draw_sheet(c: Control) -> void:
	var font := c.get_theme_default_font()
	var ink := Color("27345a")
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Workshop.PAPER)
	for i in 3:
		c.draw_string(font, Vector2(0, 56 + i * 80), c.tr(["FORMS", "TAPE LOGS", "MANUALS"][i]), HORIZONTAL_ALIGNMENT_CENTER, 272, 42, ink)
	c.draw_rect(Rect2(0, 240, 272, 136), Color("a9aba6"))
	c.draw_rect(Rect2(8, 248, 256, 120), Color("4b4f50"), false, 3.0)
	c.draw_string(font, Vector2(0, 288), c.tr("R.R.O. PROPERTY"), HORIZONTAL_ALIGNMENT_CENTER, 272, 23, Color("33373a"))
	c.draw_string(font, Vector2(0, 340), c.tr("No. 0417"), HORIZONTAL_ALIGNMENT_CENTER, 272, 42, Color("33373a"))
