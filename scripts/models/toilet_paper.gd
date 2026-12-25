class_name ToiletPaper
extends RefCounted
## Toilet paper on its holder: an arm from the wall, and a lid that lies on the roll. The wall is at
## z = 0, and it faces +Z.

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var chrome := _ws._mat(Color("a4a6a6"), 0.2)
	const Z := 0.066  # from the wall to the middle of the roll
	_ws._mesh(Shapes.loft([[0.130, 0.066, 0.010, 0.0045], [0.134, 0.070, 0.012, 0.003], [0.134, 0.070, 0.012, 0.0]]), chrome, Vector3(0, 0.030, 0), n)
	for x in [-0.053, 0.053]:
		_ws._screw(Vector3(x, 0.050, 0.0045), 0.0045, n)
	# The arm comes round the end that is nearest the corner. The other is open, for a new roll.
	_ws._mesh(Shapes.tube([Vector3(-0.0635, 0.020, 0.002), Vector3(-0.0635, 0.019, 0.022), Vector3(-0.0635, 0.008, Z - 0.012), Vector3(-0.058, 0.0, Z), Vector3(0.0, 0.0, Z), Vector3(0.060, 0.0, Z)], 0.0045, 6, 10),
		chrome, Vector3.ZERO, n)
	_ws._ball(0.0075, Vector3(0.060, 0.0, Z), chrome, n, 14)
	# The roll hangs from the arm by the inside of its core.
	var paper := Node3D.new()
	n.add_child(paper)
	paper.position = Vector3(0, -0.0135, Z)
	var roll := Node3D.new()
	paper.add_child(roll)
	roll.rotation.z = PI * 0.5
	add_roll(Vector3.ZERO, roll)
	_loose_sheet(paper)

	# The lid: a bent plate with a rolled edge, on a hinge at the wall.
	var arc := func(radius: float, from: float, to: float) -> PackedVector2Array:
		return Shapes.arc(Vector2.ZERO, radius, from, to, 14)
	var plate: PackedVector2Array = arc.call(0.0555, 0.42, 1.72)
	plate.append_array(arc.call(0.0540, 1.72, 0.42))
	plate.append(plate[0])
	# With a hair of a miter its ends stay open. The beads cover them.
	_ws._mesh(Shapes.moulding(plate, 0.116, Vector2(0.001, 0.001)), chrome, Vector3.ZERO, paper)
	for s in [-1.0, 1.0]:
		var edge := []
		for p: Vector2 in arc.call(0.0548, 0.42, 1.72):
			edge.append(Vector3(s * 0.058, p.y, p.x))
		_ws._mesh(Shapes.tube(edge, 0.0016, 1, 6), chrome, Vector3.ZERO, paper)
	var lip := Vector2.from_angle(0.42 * PI * 0.5) * 0.0555
	_ws._rod(Vector3(-0.059, lip.y, lip.x), Vector3(0.059, lip.y, lip.x), 0.0028, chrome, paper)
	_ws._rod(Vector3(-0.0585, 0.012, 0.0135), Vector3(0.0585, 0.012, 0.0135), 0.0042, chrome, n)
	for x in [-0.040, 0.040]:
		_ws._box(Vector3(0.012, 0.012, 0.014), Vector3(x, 0.012, 0.0085), chrome, n, 0.002)


## A roll of toilet paper, standing on its end, around `at`. You see its layers and its core.
func add_roll(at: Vector3, parent: Node3D) -> void:
	const H := 0.0495
	const R := 0.0505
	const CORE := 0.0215
	var paper := _ws._mat(Color("e4e2d8"))
	var shade := _ws._mat(Color("d3d0c4"))
	_ws._mesh(Shapes.turned([[R - 0.0015, -H], [R, -H + 0.0015], [R, H - 0.0015], [R - 0.0015, H]], 40), paper, at, parent)
	for s in [-1.0, 1.0]:
		var end := Node3D.new()
		parent.add_child(end)
		end.position = at
		end.rotation.x = 0.0 if s > 0.0 else PI
		# The layers bulge a little, and lie closer in some places than in others.
		var layers := [R - 0.0015, 0.0465, 0.0440, 0.0400, 0.0375, 0.0330, 0.0300, 0.0255, CORE]
		for i in layers.size() - 1:
			var y0 := H + 0.0012 * sin(float(i) / (layers.size() - 1) * PI)
			var y1 := H + 0.0012 * sin(float(i + 1) / (layers.size() - 1) * PI)
			_ws._mesh(Shapes.lathe([[layers[i], y0], [layers[i + 1], y1]], 40), shade if i % 2 else paper, Vector3.ZERO, end)
		_ws._mesh(Shapes.turned([[CORE, H], [CORE - 0.0016, H], [CORE - 0.0016, 0.0]], 24), _ws._mat(Color("8f7355")), Vector3.ZERO, end)


## What hangs from the roll: a sheet with a curl in it, and a ragged edge where the last one was torn off.
func _loose_sheet(paper: Node3D) -> void:
	const W := 0.098
	const TEETH := 14
	var path := PackedVector3Array()
	for i in 9:
		path.append(Vector3(0, sin(1.2 - i * 0.15), cos(1.2 - i * 0.15)) * 0.0516)
	for p: Vector2 in [Vector2(0.0510, -0.020), Vector2(0.0492, -0.040), Vector2(0.0470, -0.060), Vector2(0.0455, -0.080), Vector2(0.0458, -0.098), Vector2(0.0485, -0.114), Vector2(0.0535, -0.128)]:
		path.append(Vector3(0, p.y, p.x))
	var m := _ws._mat(Color("e4e2d8"))
	_ws._mesh(Shapes.ribbon(path, W, Rect2(0, 0, 1, 1)), m, Vector3.ZERO, paper)
	var down := (path[-1] - path[-2]).normalized()
	var out := Vector3.RIGHT.cross(-down).normalized()
	var st := Shapes._begin()
	for i in TEETH:
		var a := path[-1] + Vector3.RIGHT * W * (float(i) / TEETH - 0.5)
		var b := a + Vector3.RIGHT * W / TEETH
		var tip: Vector3 = (a + b) * 0.5 + down * [0.0042, 0.0030, 0.0050, 0.0036, 0.0026][i % 5]
		for face: Vector3 in [out, -out]:
			Shapes._tri(st, a, b, tip, face, face, face)
	_ws._mesh(st.commit_to_arrays(), m, Vector3.ZERO, paper)
