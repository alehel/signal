class_name EngineHeater
extends RefCounted
## The timer for the heater in the engine, and the cable to the car. The supply comes down from the ceiling
## to a socket for damp rooms, the timer sits in that, and the cable sits in the timer. The wall is at z = 0.
##
## What the real ones are like is in reference/props/engine_heater/README.md. Read it before you change
## anything here, and take its pictures again afterwards.

const HIGH := 1.42  ## The middle of the timer, over the floor.
const NOW := 22.0 + 7.0 / 60.0  ## What the dial shows: 22:07, like the clock on the wall.
const ON := [5, 7]  ## The heater is on between these hours, so that the engine is warm at seven.
const DARK := Color("1f2221")
const CABLE := 0.0045  ## Half as thick as the cable is.
const SHEET := Vector2i(512, 384)
const DIAL := Rect2(0, 0, 384, 384)
const MAKER := Rect2(388, 4, 120, 30)

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var b := Node3D.new()
	n.add_child(b)
	b.position.y = HIGH
	var outlet := Vector2(0, 0.0355)  # of the wall and of the timer: one is straight in front of the other
	_build_supply(outlet, b)
	_build_timer(outlet, 0.046, b)
	_build_cable(Vector3(outlet.x, outlet.y, 0.095), b)


## A box with a lid, which leans on the pipe behind it while there is something in the socket.
func _build_supply(at: Vector2, b: Node3D) -> void:
	var ivory := _ws._mat(Color("b9b6a4"), 0.5)
	var dark := _ws._mat(DARK, 0.5)
	var mid := Vector3(at.x, at.y, 0)
	_ws._mesh(Shapes.halo(Vector2(0.066, 0.070), 0.026, 0.7), _ws._blob, mid + Vector3(0, -0.008, 0.0012), b)
	_ws._mesh(Shapes.loft([[0.074, 0.078, 0.007, 0.046], [0.078, 0.082, 0.009, 0.043], [0.078, 0.082, 0.009, 0.0]], true, false), ivory, mid, b)
	var top := at.y + 0.041
	var lid := _ws._on(b, Vector3(0, top + 0.002, 0.034))
	lid.rotation.x = -0.09
	_ws._mesh(Shapes.loft([[0.068, 0.070, 0.008, 0.010], [0.072, 0.074, 0.010, 0.007], [0.072, 0.074, 0.010, 0.0]]), ivory, Vector3(0, 0.037, 0), lid)
	_ws._mesh(Shapes.disc(0.026, Rect2(), 28), dark, Vector3(0, 0.035, 0.0104), lid)  # the seal
	for x in [-0.024, 0.024]:
		_ws._barrel(Vector3(x - 0.007, top + 0.001, 0.040), Vector3(x + 0.007, top + 0.001, 0.040), 0.0038, ivory, b, 8)
	# The pipe, and the nut that holds it.
	var up := Quarters.HEIGHT - HIGH
	_ws._barrel(Vector3(0, top + 0.010, 0.014), Vector3(0, up, 0.014), 0.009, ivory, b, 10)
	_ws._barrel(Vector3(0, top, 0.014), Vector3(0, top + 0.014, 0.014), 0.0135, dark, b, 10)
	for y: float in [0.36, 0.72, up - 0.06]:
		_ws._box(Vector3(0.032, 0.016, 0.025), Vector3(0, y, 0.0125), ivory, b, 0.003)


## It is plugged in at `z` from the wall, with the outlet above and the dial under it, each behind a lid.
func _build_timer(outlet: Vector2, z: float, b: Node3D) -> void:
	var prints := _ws._drawn(SHEET, _draw_sheet)
	prints.roughness = 0.5
	var grey := _ws._mat(Color("a0a5a1"), 0.5)
	var dark := _ws._mat(DARK, 0.5)
	const WIDE := 0.065
	const TALL := 0.126
	const DEEP := 0.045
	var face := z + DEEP
	# Two halves, with a seam between them.
	_ws._mesh(Shapes.loft([[WIDE, TALL, 0.007, z + 0.021], [WIDE, TALL, 0.007, z + 0.003], [WIDE - 0.005, TALL - 0.005, 0.006, z]], false), grey, Vector3.ZERO, b)
	_ws._mesh(Shapes.loft([[WIDE - 0.003, TALL - 0.003, 0.006, z + 0.023], [WIDE - 0.003, TALL - 0.003, 0.006, z + 0.020]], false, false), dark, Vector3.ZERO, b)
	_ws._mesh(Shapes.loft([[WIDE - 0.004, TALL - 0.004, 0.006, face], [WIDE, TALL, 0.007, face - 0.003], [WIDE, TALL, 0.007, z + 0.022]], true, false), grey, Vector3.ZERO, b)
	# A slide on the left side, with ribs under it.
	_ws._box(Vector3(0.0010, 0.012, 0.009), Vector3(-WIDE * 0.5, 0.036, z + 0.011), dark, b, 0.0)
	_ws._box(Vector3(0.0040, 0.005, 0.006), Vector3(-WIDE * 0.5, 0.038, z + 0.011), grey, b, 0.0)
	for i in 6:
		_ws._box(Vector3(0.0030, 0.0018, 0.012), Vector3(-WIDE * 0.5, 0.025 - i * 0.0036, z + 0.011), _ws._mat(Color("858a86"), 0.5), b, 0.0)
	# The outlet, and its lid, which rests on the plug.
	var out := Vector3(outlet.x, outlet.y, face)
	_ws._turned([[0.0240, 0.0], [0.0235, 0.0035], [0.0225, 0.0045], [0.0205, 0.0045], [0.0200, 0.0005]], out, grey, b, 24)
	_ws._turned([[0.0205, 0.0004], [0.0, 0.0004]], out, dark, b, 20)
	var lid := _ws._on(b, Vector3(0, TALL * 0.5 - 0.003, face - 0.001))
	lid.rotation.x = -1.46
	_ws._mesh(Shapes.loft([[0.060, 0.056, 0.005, 0.0120], [0.063, 0.059, 0.006, 0.0100], [0.063, 0.059, 0.006, 0.0]]), grey, Vector3(0, -0.0300, 0), lid)
	_ws._facing(Vector2(0.024, 0.006), Vector3(0.0150, -0.050, 0.0122), prints, MAKER, SHEET, lid)
	_ws._barrel(Vector3(-0.026, TALL * 0.5 - 0.002, face + 0.001), Vector3(0.026, TALL * 0.5 - 0.002, face + 0.001), 0.0036, grey, b, 8)
	# The dial goes round once a day, past the pointer in the middle. On its edge are 96 parts, one for each
	# quarter of an hour. Those that are pushed stand out.
	var dial := Vector3(0, -0.0290, face)
	_ws._turned([[0.0290, 0.0], [0.0290, 0.0030], [0.0284, 0.0036]], dial, dark, b, 32)
	_ws._mesh(Shapes.disc(0.0284, _ws._portion(DIAL, SHEET), 32), prints, dial + Vector3(0, 0, 0.0036), b)
	var pushed := _ws._mat(Color("b5642c"), 0.5)
	for i in range(ON[0] * 4, ON[1] * 4):
		var a := _angle((i + 0.5) / 4.0)
		_ws._box(Vector3(0.0014, 0.0034, 0.0020), dial + Vector3(sin(a), cos(a), 0) * 0.0266 + Vector3(0, 0, 0.0040), pushed, b, 0.0).rotation.z = -a
	# Two grips to turn it by.
	for side: float in [-1.0, 1.0]:
		var grip := []
		for k in 5:
			var a := (k / 4.0 - 0.5) * 1.5
			grip.append(dial + Vector3(cos(a) * side * 0.0090, sin(a) * 0.0090, 0.0040))
		_ws._mesh(Shapes.tube(grip, 0.0008, 1, 5), _ws._mat(Color("55584f"), 0.5), Vector3.ZERO, b)
	# Its lid is clear, and shut.
	_ws._mesh(Shapes.loft([[0.058, 0.057, 0.004, face + 0.0085], [0.061, 0.060, 0.005, face + 0.0070], [0.061, 0.060, 0.005, face]], true, false), _clear(), dial * Vector3(1, 1, 0), b)
	for x: float in [-0.025, 0.025]:
		_ws._barrel(Vector3(x - 0.004, 0.0035, face + 0.002), Vector3(x + 0.004, 0.0035, face + 0.002), 0.0036, grey, b, 8)
	_ws._barrel(Vector3(-0.021, 0.0035, face + 0.002), Vector3(0.021, 0.0035, face + 0.002), 0.0022, _ws._mat(Color("85887c"), 0.5), b, 6)


## Where an hour is, clockwise from the top. The dial turns clockwise, so its hours go the other way round.
static func _angle(hour: float) -> float:
	return (NOW - hour) * TAU / 24.0


func _clear() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.80, 0.84, 0.82, 0.13)
	m.roughness = 0.2
	_ws._share(m)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return m


## Its plug is in the timer, at `outlet`. The rest hangs in a coil on a hook, with the end for the car.
func _build_cable(outlet: Vector3, b: Node3D) -> void:
	var black := _ws._mat(DARK, 0.5)
	_ws._turned([[0.0190, -0.004], [0.0190, 0.014], [0.0175, 0.018], [0.0125, 0.022], [0.0100, 0.040], [0.0060, 0.044], [0.0, 0.044]], outlet, black, b, 18)
	var hook := Vector3(0.0, -0.235, 0.0)
	_ws._box(Vector3(0.030, 0.060, 0.004), hook + Vector3(0, 0, 0.002), black, b, 0.0015)
	_ws._mesh(Shapes.tube([hook + Vector3(0, -0.010, 0.002), hook + Vector3(0, -0.014, 0.040), hook + Vector3(0, -0.006, 0.070), hook + Vector3(0, 0.020, 0.076)], 0.006, 3, 6), black, Vector3.ZERO, b)
	_lay(_coil(hook + Vector3(0, -0.006, 0.036), Vector2(0.105, 0.36), 5, 0.042), 1, b)
	# From the plug it goes to the side of the dial.
	_lay([outlet + Vector3(0, 0, 0.038), outlet + Vector3(0.004, -0.003, 0.058), outlet + Vector3(0.032, -0.030, 0.066), outlet + Vector3(0.064, -0.090, 0.040), Vector3(0.090, -0.190, 0.072),
		Vector3(0.104, -0.354, 0.038), Vector3(0.095, -0.484, 0.034), Vector3(0.050, -0.569, 0.034)], 4, b)
	var end := hook + Vector3(-0.060, -0.430, 0.040)
	_lay([hook + Vector3(-0.030, -0.030, 0.026), hook + Vector3(-0.100, -0.180, 0.036), hook + Vector3(-0.090, -0.300, 0.050), end + Vector3(0.002, 0.050, 0.004), end], 4, b)
	# The end for the car is wider in front, and hollow, with a nose that goes under the cap of the inlet.
	var plug := _ws._on(b, end)
	plug.rotation.z = 0.05
	_ws._mesh(Shapes.turned([[0.0, -0.064], [0.0190, -0.064], [0.0195, -0.088], [0.0215, -0.088], [0.0225, -0.086], [0.0225, -0.052], [0.0215, -0.050], [0.0180, -0.049], [0.0175, -0.016], [0.0150, -0.010], [0.0085, -0.006], [0.0070, 0.012], [0.0, 0.013]], 18), black, Vector3.ZERO, plug)
	for i in 8:
		var a := i * TAU / 8.0
		_ws._box(Vector3(0.0022, 0.030, 0.0022), Vector3(sin(a) * 0.0180, -0.034, cos(a) * 0.0180), black, plug, 0.0).rotation.y = a
	_ws._box(Vector3(0.010, 0.012, 0.006), Vector3(0, -0.076, 0.0235), black, plug, 0.001)


## Turns of cable that hang from a point: `size` is how far they reach to the side and down.
func _coil(at: Vector3, size: Vector2, turns: int, deep: float) -> Array:
	const STEPS := 24
	var path := []
	for i in turns * STEPS + 1:
		var a := i * TAU / STEPS
		var k := float(i) / (turns * STEPS)
		# No two turns are as long. They hang from the same place, and spread on the way down.
		var long := size.y * (1.0 - 0.10 * (0.5 + 0.5 * sin(k * turns * 2.4)))
		var down := 0.5 - 0.5 * cos(a)
		path.append(at + Vector3(sin(a) * size.x * pow(down, 0.25) * (1.0 - 0.12 * sin(k * turns * 3.1)) if down > 0.0 else 0.0, -down * long + CABLE,
			(k - 0.5) * deep + 0.004 * sin(k * turns * 5.0)))
	return path


## Black cable through the points, with thin yellow lines along it.
func _lay(points: Array, steps: int, parent: Node3D) -> void:
	const SIDES := 6
	var rubber := Shapes.tube(points, CABLE, steps, SIDES)
	_ws._mesh(rubber, _ws._mat(DARK, 0.5), Vector3.ZERO, parent)
	# A line is the middle of one side, a little further out. Each side of each step of the tube is two
	# triangles, whose corners are 0 2 on the step before and 4 1 on this one.
	var at: PackedVector3Array = rubber[Mesh.ARRAY_VERTEX]
	var ups: PackedVector3Array = rubber[Mesh.ARRAY_NORMAL]
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	for side in [0, 2]:
		for k in range(side * 6, at.size(), SIDES * 6):
			var up := (ups[k] + ups[k + 2]).normalized()
			var a := at[k].lerp(at[k + 2], 0.36) + up * 0.0002
			var b := at[k].lerp(at[k + 2], 0.64) + up * 0.0002
			var c := at[k + 4].lerp(at[k + 1], 0.64) + up * 0.0002
			var d := at[k + 4].lerp(at[k + 1], 0.36) + up * 0.0002
			verts.append_array(PackedVector3Array([a, c, b, a, d, c]))
			normals.append_array(PackedVector3Array([up, up, up, up, up, up]))
	var lines := []
	lines.resize(Mesh.ARRAY_MAX)
	lines[Mesh.ARRAY_VERTEX] = verts
	lines[Mesh.ARRAY_NORMAL] = normals
	_ws._mesh(lines, _ws._mat(Color("b39a2e"), 0.5), Vector3.ZERO, parent)


## The dial and the name of the maker, which are the same in every language.
static func _draw_sheet(c: Control) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, SHEET), Color("262826"))
	var pale := Color("c9cabb")
	var font := c.get_theme_default_font()
	var mid := DIAL.get_center()
	const R := 192.0
	# The parts round the edge, with a gap between them.
	for i in 96:
		var out := Vector2.UP.rotated(_angle(i / 4.0))
		c.draw_line(mid + out * R * 0.86, mid + out * R, Color("0f1010"), 3.0, true)
	c.draw_arc(mid, R * 0.85, 0.0, TAU, 96, Color("0f1010"), 3.0, true)
	for i in 24:
		var a := _angle(i)
		var out := Vector2.UP.rotated(a)
		if i % 2:
			c.draw_circle(mid + out * R * 0.68, 5.0, pale, true, -1.0, true)
		else:
			c.draw_set_transform(mid + out * R * 0.68, a)
			c.draw_string(font, Vector2(-30, 11), str(i if i else 24), HORIZONTAL_ALIGNMENT_CENTER, 60, 30, pale)
			c.draw_set_transform(Vector2.ZERO)
		c.draw_line(mid + out * R * 0.79, mid + out * R * 0.84, pale, 4.0, true)
	# The pointer stands still, and shows what the time is.
	c.draw_colored_polygon(PackedVector2Array([mid + Vector2(-9, -R * 0.38), mid + Vector2(0, -R * 0.54), mid + Vector2(9, -R * 0.38)]), Color("e6e6da"))
	c.draw_line(mid + Vector2(0, -R * 0.40), mid + Vector2(0, -R * 0.26), Color("e6e6da"), 6.0, true)
	c.draw_rect(MAKER.grow(4), Color("a0a5a1"))
	c.draw_string(font, MAKER.position + Vector2(0, 23), "KESSLING", HORIZONTAL_ALIGNMENT_CENTER, MAKER.size.x, 23, Color("2a2c2b"))
