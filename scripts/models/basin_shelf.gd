class_name BasinShelf
extends RefCounted
## The mirror over the basin, and the glass shelf under it with what you wash with. The wall is at z = 0,
## and the top of the shelf at y = 0.

const SHEET := Vector2i(1060, 440)
const PASTE := Rect2(0, 0, 420, 210)
const FOAM := Rect2(430, 0, 620, 430)
const TONIC := Rect2(0, 220, 104, 218)

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var prints := _ws._drawn(SHEET, _draw_sheet.bind(_ws), true, 2)
	prints.roughness = 0.4
	_build_mirror(Vector2(0.44, 0.58), Vector3(0, 0.384, 0), n)
	_build_shelf(n, prints)


## Clear glass with a ground edge, held off the wall by four clips. There is nothing to see in it but
## the light in the room, as in the mirror in the bedroom.
func _build_mirror(dims: Vector2, at: Vector3, n: Node3D) -> void:
	const BEVEL := 0.018
	_ws._mesh(Shapes.halo(dims - Vector2(0.01, 0.01), 0.022, 0.8), _ws._blob, at + Vector3(0.0, -0.007, 0.0012), n)
	var white := _ws._mat(Color.WHITE, 0.2)
	var tone := func(x: float, y: float) -> Color:
		var k := 0.5 + 0.5 * (x / dims.x + y / dims.y)
		var c := Color("596763").lerp(Color("a3b0aa"), k)
		# Two streaks across, a wide one and a narrow one.
		var d := x * 0.8 + y * 0.6
		var streak := (1.0 - smoothstep(0.045, 0.075, absf(d - 0.035))) + 0.7 * (1.0 - smoothstep(0.004, 0.030, absf(d + 0.095)))
		return c.lerp(Color("c3cec8"), 0.24 * streak)
	var inner := dims * 0.5 - Vector2(BEVEL, BEVEL)
	# The points stand in lines along the streaks, so that these have smooth edges.
	var slant := 0.75
	var reach := inner.x + inner.y * slant
	var st := Shapes._begin()
	for j in 6:
		for i in 34:
			var p := []
			for k: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1)]:
				var y := lerpf(inner.y, -inner.y, (j + k.y) / 6.0)
				p.append(Vector3(clampf(lerpf(-reach, reach, (i + k.x) / 34.0) - y * slant, -inner.x, inner.x), y, 0.0100))
			for k: int in [0, 1, 2, 0, 2, 3]:
				st.set_color(tone.call(p[k].x, p[k].y))
				st.set_normal(Vector3.BACK)
				st.add_vertex(p[k])
	# The bevel shows another part of the room on each side.
	for i in 4:
		var a: Vector2 = [Vector2(-1, 1), Vector2(1, 1), Vector2(1, -1), Vector2(-1, -1)][i]
		var b: Vector2 = [Vector2(1, 1), Vector2(1, -1), Vector2(-1, -1), Vector2(-1, 1)][i]
		var out := Vector3(a.x + b.x, a.y + b.y, 0) * 0.5
		var face := (Vector3.BACK * 3.0 + out).normalized()
		var p := [a * inner, b * inner, b * dims * 0.5, a * dims * 0.5]
		st.set_color([Color("c9d3cd"), Color("8d9b96"), Color("66746f"), Color("aab6b0")][i])
		var on := func(k: int, z: float) -> Vector3: return Vector3(p[k].x, p[k].y, z)
		Shapes._quad(st, on.call(0, 0.0100), on.call(1, 0.0100), on.call(2, 0.0075), on.call(3, 0.0075), face, face, face, face)
		st.set_color(Color("4c6a60"))
		Shapes._quad(st, on.call(3, 0.0075), on.call(2, 0.0075), on.call(2, 0.0035), on.call(3, 0.0035), out, out, out, out)
	_ws._mesh(st.commit_to_arrays(), white, at, n)
	for x in [-1.0, 1.0]:
		for y in [-1.0, 1.0]:
			var clip := at + Vector3(x * 0.135, y * dims.y * 0.5, 0)
			_ws._chrome(Shapes.box(Vector3(0.020, 0.005, 0.0145), 0.0015), clip + Vector3(0, y * 0.0030, 0.0074), n)
			_ws._chrome(Shapes.loft([[0.016, 0.013, 0.004, 0.0142], [0.020, 0.017, 0.005, 0.0130], [0.020, 0.017, 0.005, 0.0110]]), clip + Vector3(0, -y * 0.0030, 0), n)


## White glass on two chromed brackets, with a rail so that nothing slides off.
func _build_shelf(n: Node3D, prints: Material) -> void:
	const HALF := 0.24
	_ws._mesh(Shapes.loft([[HALF * 2.0, 0.112, 0.014, 0.0080], [HALF * 2.0, 0.112, 0.014, 0.0070], [HALF * 2.0 - 0.003, 0.109, 0.013, 0.0]]),
		_ws._mat(Color("d3d8d0"), 0.2), Vector3(0, -0.008, 0.064), n).rotation.x = -PI * 0.5
	for x in [-0.165, 0.165]:
		_ws._chrome(Shapes.turned([[0.017, 0.0], [0.0165, 0.004], [0.011, 0.007], [0.0075, 0.009], [0.0070, 0.016]], 22), Vector3(x, -0.020, 0.001), n, Basis(Vector3.RIGHT, PI * 0.5))
		_ws._chrome(Shapes.loft([[0.012, 0.007, 0.003, 0.108], [0.014, 0.010, 0.004, 0.104], [0.014, 0.013, 0.005, 0.010]]), Vector3(x, -0.0155, 0), n)
	for x in [-0.222, 0.0, 0.222]:
		_ws._chrome(Shapes.turned([[0.0065, 0.0], [0.0060, 0.003], [0.0036, 0.004], [0.0036, 0.018]], 12), Vector3(x, 0.0, 0.111), n)
	_ws._chrome(Shapes.rounded_bar(Vector3(-0.230, 0.020, 0.111), Vector3(0.230, 0.020, 0.111), 0.0040, 10), Vector3.ZERO, n)

	# A tumbler with two toothbrushes.
	var cup := Vector3(-0.170, 0.0, 0.058)
	_ws._mesh(Shapes.turned([[0.0, 0.002], [0.026, 0.002], [0.0275, 0.0], [0.0290, 0.002], [0.0297, 0.014], [0.0288, 0.0155], [0.0289, 0.0175], [0.0300, 0.019], [0.0334, 0.086], [0.0345, 0.0880], [0.0346, 0.0905], [0.0335, 0.0920], [0.0322, 0.0905], [0.0285, 0.010], [0.0, 0.009]], 24),
		_ws._mat(Color("4f7a74"), 0.3), cup, n)
	_toothbrush(cup + Vector3(0.012, 0.011, 0.006), cup + Vector3(-0.041, 0.186, -0.010), 0.5, Color("a8463a"), n)
	_toothbrush(cup + Vector3(-0.014, 0.011, 0.004), cup + Vector3(0.040, 0.183, 0.002), -0.6, Color("3c6592"), n)

	# Toothpaste, rolled up from the end.
	var tube := Node3D.new()
	n.add_child(tube)
	tube.position = Vector3(-0.034, 0.0, 0.066)
	tube.rotation.y = -0.09
	var skin := func(u: float, a: float, more: float) -> Vector3:
		var flat := smoothstep(0.0, 1.0, u)
		var tall := lerpf(0.0165, 0.0032, flat) - 0.0022 * sin(u * PI) * sin(u * 7.0)
		var wide := lerpf(0.0165, 0.0245, flat)
		return Vector3(0.044 - u * 0.104, tall + sin(a) * (tall + more), cos(a) * (wide + more))
	var rings: Array[PackedVector3Array] = []
	for k in 11:
		var ring := PackedVector3Array()
		for i in 22:
			ring.append(skin.call(1.0 - k / 10.0, i * TAU / 22, 0.0))
		rings.append(ring)
	var cream := _ws._mat(Color("d9d8cc"), 0.4)
	_ws._mesh(Shapes.hull(rings), cream, Vector3.ZERO, tube)
	_ws._mesh(Shapes.printed(func(p: Vector2) -> Vector3: return skin.call(0.94 - p.x * 0.92, PI * (0.90 - 0.80 * p.y), 0.0006), Vector2i(10, 9), _ws._portion(PASTE, SHEET)), prints, Vector3.ZERO, tube)
	_ws._mesh(Shapes.rounded_bar(Vector3(-0.064, 0.0052, -0.0245), Vector3(-0.064, 0.0052, 0.0245), 0.0052, 12), cream, Vector3.ZERO, tube)
	var out := Basis(Vector3.BACK, -PI * 0.5)
	_ws._mesh(Shapes.turned([[0.0165, 0.0], [0.0160, 0.002], [0.0070, 0.008], [0.0070, 0.010]], 24), cream, Vector3(0.044, 0.0165, 0), tube).basis = out
	_ws._mesh(Shapes.lobed([[0.0110, 0.009], [0.0112, 0.010], [0.0095, 0.024], [0.0080, 0.0255]], 14, 0.05, 42), _ws._mat(Color("3f7a6a"), 0.4), Vector3(0.044, 0.0165, 0), tube).basis = out

	# Shaving foam.
	var can := Vector3(0.090, 0.0, 0.055)
	_ws._mesh(Shapes.turned([[0.0, 0.002], [0.0215, 0.002], [0.0235, 0.0], [0.0252, 0.002], [0.0245, 0.004], [0.0245, 0.112], [0.0252, 0.114], [0.0240, 0.117], [0.0200, 0.120]], 26), _ws._mat(Color("b4b8ba"), 0.3), can, n)
	_ws._mesh(Shapes.printed(func(p: Vector2) -> Vector3:
		var a := (0.5 - p.x) * TAU * 0.96
		return Vector3(-sin(a) * 0.0250, 0.110 - p.y * 0.104, cos(a) * 0.0250), Vector2i(26, 1), _ws._portion(FOAM, SHEET)), prints, can, n).rotation.y = -0.10
	_ws._mesh(Shapes.turned([[0.0225, 0.1165], [0.0225, 0.139], [0.0215, 0.1425], [0.0185, 0.1445], [0.0, 0.145]], 26), _ws._mat(Color("a33b30"), 0.3), can, n)

	# Hair tonic in a flat bottle.
	var bottle := Node3D.new()
	n.add_child(bottle)
	bottle.position = Vector3(0.166, 0.0, 0.052)
	bottle.rotation.y = -0.22
	var glass := _ws._mat(Color("3e5f46"), 0.3)
	# Lofted lying down, from the top to the bottom.
	_ws._mesh(Shapes.loft([[0.019, 0.019, 0.0095, 0.112], [0.024, 0.021, 0.0104, 0.107], [0.042, 0.027, 0.012, 0.099], [0.052, 0.031, 0.013, 0.088], [0.054, 0.032, 0.013, 0.078], [0.054, 0.032, 0.013, 0.006], [0.051, 0.029, 0.012, 0.001], [0.048, 0.026, 0.010, 0.0]], true, true, true),
		glass, Vector3.ZERO, bottle).rotation.x = -PI * 0.5
	_ws._mesh(Shapes.sheet(Vector2(0.026, 0.056), _ws._portion(TONIC, SHEET), _ws._level, 1), prints, Vector3(0, 0.045, 0.0168), bottle)
	_ws._mesh(Shapes.lobed([[0.0115, 0.111], [0.0118, 0.112], [0.0112, 0.128], [0.0100, 0.1295]], 14, 0.04, 42), _ws._mat(Color("d5d3c6"), 0.4), Vector3.ZERO, bottle)


## A toothbrush that stands on `foot` with its head at `tip`, turned by `spin` around itself.
func _toothbrush(foot: Vector3, tip: Vector3, spin: float, c: Color, n: Node3D) -> void:
	var brush := Node3D.new()
	n.add_child(brush)
	brush.position = foot
	brush.quaternion = Quaternion(Vector3.UP, (tip - foot).normalized()) * Quaternion(Vector3.UP, spin)
	var plastic := _ws._mat(c, 0.3)
	var rings: Array[PackedVector3Array] = []
	# Width, thickness and height.
	for s: Array in [[0.007, 0.004, 0.0], [0.011, 0.0055, 0.004], [0.012, 0.006, 0.050], [0.0125, 0.007, 0.090], [0.0085, 0.006, 0.112], [0.0055, 0.0048, 0.130], [0.0055, 0.0046, 0.146], [0.0105, 0.0050, 0.153], [0.0115, 0.0050, 0.160], [0.0110, 0.0050, 0.178], [0.0060, 0.0040, 0.183]]:
		rings.append(Shapes.plan([s[0], -s[1] * 0.5, s[1] * 0.5, 0.0, 2.6, s[2], 2.6], 12))
	_ws._mesh(Shapes.hull(rings), plastic, Vector3.ZERO, brush)
	for i in 5:
		for side in [-1.0, 1.0]:
			_ws._box(Vector3(0.0042, 0.0042, 0.0095), Vector3(side * 0.0027, 0.1555 + i * 0.0053, 0.0070), _ws._mat(Color("dcdacd") if i != 2 else c.lerp(Color("dcdacd"), 0.45), 0.4), brush, 0.0)


## The print on the things on the shelf. It is static, since this object is gone by the time it is drawn.
static func _draw_sheet(c: Control, st: Workshop) -> void:
	var paper := Color("d9d8cc")
	var ink := Color("2d3a44")
	var green := Color("3f7a6a")
	c.draw_rect(PASTE, paper)
	c.draw_rect(Rect2(0, 62, 420, 86), green)
	c.draw_rect(Rect2(0, 154, 420, 7), Color("a33b30"))
	st._centred(c, "MINTA", 126, 270, 62, paper, 90)
	st._centred(c, "TOOTHPASTE WITH FLUORIDE", 184, 330, 20, ink, 60)
	# All around the can, with its front in the middle.
	var o := FOAM.position
	c.draw_rect(FOAM, Color("2f4a63"))
	c.draw_rect(Rect2(o + Vector2(0, 26), Vector2(620, 12)), paper)
	c.draw_rect(Rect2(o + Vector2(0, 330), Vector2(620, 62)), Color("a33b30"))
	c.draw_rect(Rect2(o + Vector2(0, 398), Vector2(620, 8)), paper)
	st._centred(c, "BARTO", o.y + 140, 200, 60, paper, o.x + 210)
	st._centred(c, "SHAVING FOAM", o.y + 186, 200, 23, paper, o.x + 210)
	c.draw_line(o + Vector2(250, 206), o + Vector2(370, 206), paper, 4.0)
	st._centred(c, "MENTHOL", o.y + 240, 200, 20, Color("9fb8b0"), o.x + 210)
	st._centred(c, "200 ml", o.y + 372, 200, 28, paper, o.x + 210)
	for i in 9:  # the small print on the back
		c.draw_rect(Rect2(o + Vector2(20, 90 + i * 20), Vector2([120, 104, 114, 90, 118, 110, 60, 112, 80][i], 6)), Color("9aa8ac"))
	o = TONIC.position
	c.draw_rect(TONIC, paper)
	c.draw_rect(Rect2(o + Vector2(7, 7), TONIC.size - Vector2(14, 14)), Color("3e5f46"), false, 3.0)
	for i in 3:  # a spruce
		var y := o.y + 26 + i * 18
		var w := 15.0 + i * 8.0
		c.draw_colored_polygon(PackedVector2Array([Vector2(o.x + 52, y), Vector2(o.x + 52 + w, y + 30), Vector2(o.x + 52 - w, y + 30)]), Color("3e5f46"))
	c.draw_rect(Rect2(o + Vector2(48, 92), Vector2(8, 12)), Color("6b4a33"))
	st._centred(c, "GRANA", o.y + 138, 104, 25, Color("3e5f46"), o.x)
	st._centred(c, "HAIR TONIC", o.y + 162, 104, 16, ink, o.x)
	st._centred(c, "250 ml", o.y + 198, 104, 15, ink, o.x)
