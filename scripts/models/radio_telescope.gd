class_name RadioTelescope
extends RefCounted
## One of the radio telescopes. n is on the ground: the foot and the tower stand still, `turret` on top of them
## turns, and `head` tips. With both at 0 the dish looks straight up; it tips towards +Z.

const AXLE := 1.2                    ## How high the axle is that the dish tips on, for a dish of radius 1.
const TRUSS_AT := [0.24, 0.42, 0.62, 0.82, 0.985]    ## The frame behind the dish: how far out its hoops are,
const TRUSS_DEEP := [0.107, 0.12, 0.11, 0.075, 0.02]  ## and how thick it is there.
const WAY_IN := Vector3(-0.25, 0, 0.97)  ## Where the door is, as the world is turned.

var turret: Node3D
var head: Node3D
var lamp: StandardMaterial3D  ## The red one that warns aircraft. Only a fine one has it.
var _radius: float
var _is_fine: bool
var _ws: Workshop


## `radius` is that of the dish. `is_fine` is for the big one near you: smoother, with a full frame, a
## way up, a railing and a lamp.
func _init(workshop: Workshop, radius: float, is_fine: bool) -> void:
	_ws = workshop
	_radius = radius
	_is_fine = is_fine


func build(n: Node3D) -> void:
	var white := _ws._mat(Color("d3d9d9"))
	var grey := _ws._mat(Color("a9b2b6"))
	var dark := _ws._mat(Color("4a5256"))
	var segs := 48 if _is_fine else 24
	# Everything below is for a dish of radius 1.
	n.scale = Vector3.ONE * _radius
	_build_tower(n, segs)
	head = _ws._on(turret, Vector3(0, AXLE, 0))
	_ws._cylinder(0.04, 0.44, Vector3.ZERO, dark, head, -1.0, 10).rotation.z = PI * 0.5
	_ws._mesh(Shapes.lathe([[0.0, -0.06], [0.15, -0.06], [0.24, 0.1], [0.24, 0.16]], 20), grey, Vector3.ZERO, head)
	_build_gear(white, dark)
	_build_back(segs)

	# The bowl: panels in slightly different whites, with dark seams between the rings of them.
	var rings := [1.0, 0.8, 0.796, 0.58, 0.576, 0.34, 0.336, 0.12, 0.0]
	_ws._mesh(Shapes.tinted(Shapes.lathe(rings.map(func(k: float) -> Array: return [k, _curve(k)]), segs), segs, func(k: int, i: int, _p: Vector3) -> Color:
		var c := Color("9aa3a6") if k % 2 else Color("f2f4f2").darkened(0.045 * ((i / 2 + k / 2) % 2) + 0.03 * ((i * 7 + k * 5) % 3) * 0.5)
		return c.darkened(0.1 + 0.1 * cos(i * TAU / segs - 2.2))), _ws._mat(Color.WHITE), Vector3.ZERO, head)  # a little rounder than the moon alone makes it
	# Four legs hold the receiver where the bowl focuses. Its cable hangs along one of them.
	for i in 4:
		var a := (i + 0.5) * PI * 0.5
		var from := Vector3(cos(a) * 0.6, _curve(0.6), sin(a) * 0.6)
		var to := Vector3(cos(a) * 0.06, 0.96, sin(a) * 0.06)
		_ws._rod(from, to, 0.015, white, head)
		if i == 0 and _is_fine:
			_ws._rod(from + Vector3(0.02, 0.005, -0.012), to + Vector3(0.012, -0.03, -0.018), 0.004, dark, head)
	_ws._cylinder(0.075, 0.12, Vector3(0, 0.98, 0), white, head, -1.0, 14)
	_ws._mesh(Shapes.lathe([[0.0, 0.86], [0.05, 0.86], [0.1, 0.92]], 14), grey, Vector3.ZERO, head)
	_ws._mesh(Shapes.lathe([[0.05, 0.16], [0.09, 0.2], [0.06, 0.36], [0.0, 0.36]], 14), grey, Vector3.ZERO, head)
	if _is_fine:
		# The red lamp that warns aircraft, on top of the receiver. It blinks slowly.
		lamp = _ws._glow(Workshop.RED)
		_ws._ball(0.028, Vector3(0, 1.07, 0), lamp, head, 10)


## How high the bowl is, this far from its middle.
static func _curve(k: float) -> float:
	return 0.16 + k * k * 0.29


## The foot, and the tower of concrete, which has streaks where the rain runs down. Then what turns: the
## bearing, the platform, and the two plates that carry the axle.
func _build_tower(n: Node3D, segs: int) -> void:
	var plain := _ws._mat(Color.WHITE)
	var dark := _ws._mat(Color("4a5256"))
	var grey := _ws._mat(Color("a9b2b6"))
	var white := _ws._mat(Color("d3d9d9"))
	var wall := [[0.46, -0.1], [0.46, 0.05], [0.45, 0.06], [0.3, 0.06], [0.3, 0.1], [0.21, 0.22]]
	for j in range(1, 5):  # the joints between the pours
		var y := 0.22 + j * 0.072
		var r := lerpf(0.21, 0.18, j / 5.0)
		wall.append_array([[r, y - 0.0015], [r, y + 0.0015]])
	wall.append_array([[0.18, 0.58], [0.205, 0.60], [0.0, 0.60]])
	_ws._mesh(Shapes.tinted(Shapes.lathe(wall, segs), segs, func(row: int, _i: int, p: Vector3) -> Color:
		var a := atan2(p.z, p.x)
		var streak := pow(0.5 + 0.5 * sin(a * 9.0 + 2.0 * sin(a * 23.0)), 4.0)
		var c := Color("c4c8c3").darkened(0.35 if row >= 6 and row <= 12 and row % 2 == 0 else 0.0)
		c = c.lerp(Color("6e6b60"), 0.5 * streak * smoothstep(0.18, 0.58, p.y))
		return c.lerp(Color("5f6652"), 0.5 * smoothstep(0.22, 0.05, p.y))), plain, Vector3.ZERO, n)
	turret = _ws._on(n, Vector3.ZERO)
	_ws._mesh(Shapes.lathe([[0.17, 0.60], [0.17, 0.625]], segs), dark, Vector3.ZERO, turret)
	_ws._mesh(Shapes.lathe([[0.17, 0.625], [0.22, 0.625], [0.22, 0.685], [0.0, 0.685]], segs), grey, Vector3.ZERO, turret)
	for x: float in [-0.2, 0.2]:
		_ws._mesh(Shapes.loft([[0.05, 0.15, 0.01, AXLE + 0.04], [0.055, 0.20, 0.01, 1.0], [0.06, 0.36, 0.01, 0.685]]), white, Vector3(x, 0, 0), turret).rotation.x = -PI * 0.5
		_ws._cylinder(0.065, 0.075, Vector3(x, AXLE, 0), grey, turret, -1.0, 16).rotation.z = PI * 0.5
	_ws._box(Vector3(0.10, 0.12, 0.16), Vector3(0, 0.745, 0), dark, turret, 0.01)  # the motor and its gears
	if _is_fine:
		_build_way_up(n, grey, dark)


## The big gear that tips the dish, from straight down to straight ahead, so that it stays on the motor
## however far that goes; and the weights that balance it.
func _build_gear(white: Material, dark: Material) -> void:
	for part: Array in [[0.24, 0.352, 0.014, white], [0.352, 0.36, 0.018, dark]]:
		var rings: Array[PackedVector3Array] = []
		for y: float in [-part[2], part[2]]:
			var ring := PackedVector3Array()
			for i in 34:
				var a := deg_to_rad(lerpf(88.0, 186.0, mini(i, 33 - i) / 16.0))
				ring.append(Vector3(cos(a), 0, sin(a)) * (part[1] if i < 17 else part[0]) + Vector3(0, y, 0))
			rings.append(ring)
		_ws._mesh(Shapes.hull(rings), part[3], Vector3.ZERO, head).rotation.z = PI * 0.5
	for x: float in [-0.095, 0.095]:
		_ws._box(Vector3(0.04, 0.34, 0.08), Vector3(x, -0.2, -0.04), white, head, 0.006)
		_ws._box(Vector3(0.09, 0.13, 0.18), Vector3(x, -0.4, -0.04), dark, head, 0.008)


## The back of the bowl, and the frame of bars that keeps it in shape.
func _build_back(segs: int) -> void:
	var plain := _ws._mat(Color.WHITE)
	var rim := _curve(1.0)
	var back := [0.2, 0.3, 0.42, 0.52, 0.62, 0.72, 0.82, 0.91].map(func(k: float) -> Array: return [k, _curve(k) - 0.008])
	back.append_array([[1.0, rim - 0.02], [1.012, rim - 0.015], [1.012, rim + 0.004], [1.0, rim]])
	_ws._mesh(Shapes.tinted(Shapes.lathe(back, segs), segs, func(row: int, i: int, p: Vector3) -> Color:
		var k := Vector2(p.x, p.z).length()
		return Color("a7b0b2").darkened(0.07 * ((i / 2 + row) % 2) + 0.38 * (1.0 - k) * (1.0 - k))), plain, Vector3.ZERO, head)
	var ribs := 24 if _is_fine else 12
	var thick := maxf(0.0055, 0.05 / _radius)  # thinner than this flickers from the house
	var thin := maxf(0.0035, 0.035 / _radius)
	var top := func(i: int, j: int) -> Vector3:
		return Vector3(cos(i * TAU / ribs) * TRUSS_AT[j], _curve(TRUSS_AT[j]) - 0.012, sin(i * TAU / ribs) * TRUSS_AT[j])
	var low := func(i: int, j: int) -> Vector3:
		return top.call(i, j) - Vector3(0, TRUSS_DEEP[j] - 0.012, 0)
	var bars := []
	for i in ribs:
		for j in 5:
			bars.append([low.call(i, j), low.call(i + 1, j), thin])
			if j > 0:
				bars.append([top.call(i, j), top.call(i + 1, j), thin])
			if j < 4:
				bars.append([low.call(i, j), low.call(i, j + 1), thick])
				bars.append([top.call(i, j), top.call(i, j + 1), thin])
				bars.append([low.call(i, j), top.call(i, j), thin])
				bars.append([top.call(i, j), low.call(i, j + 1), thin])
				bars.append([low.call(i, j), low.call(i + 1, j + 1), thin] if (i + j) % 2 else [low.call(i + 1, j), low.call(i, j + 1), thin])
	_ws._mesh(Shapes.tinted(Shapes.struts(bars), 1, func(_r: int, _i: int, p: Vector3) -> Color:
		return Color("cfd6d6").darkened(0.30 * (1.0 - Vector2(p.x, p.z).length()))), plain, Vector3.ZERO, head)


## The door with its steps, the ladder in its cage, and the railing, which leaves room in front for the dish.
func _build_way_up(n: Node3D, grey: Material, dark: Material) -> void:
	var out := WAY_IN.normalized().rotated(Vector3.UP, -n.rotation.y)
	var turn := atan2(out.x, out.z)
	var stone := _ws._mat(Color("aeb2ac"))
	for b: Array in [[Vector3(0.14, 0.21, 0.12), 0.245, 0.165, stone], [Vector3(0.16, 0.012, 0.15), 0.25, 0.276, dark], [Vector3(0.090, 0.185, 0.004), 0.306, 0.153, dark],
			[Vector3(0.082, 0.180, 0.006), 0.307, 0.150, _ws._mat(Color("5d7068"), 0.35)]]:
		_ws._box(b[0], out * b[1] + Vector3.UP * b[2], b[3], n, 0.0).rotation.y = turn
	for i in 3:
		var y := 0.06 - 0.0145 * (i + 1)
		_ws._box(Vector3(0.14, y + 0.05, 0.026), out * (0.472 + 0.026 * i) + Vector3.UP * (y - 0.05) * 0.5, stone, n, 0.0).rotation.y = turn
	var bars := []
	var side := out.rotated(Vector3.UP, 1.2)
	var wide := side.cross(Vector3.UP) * 0.02
	var up := func(y: float) -> Vector3: return side * remap(y, 0.06, 0.70, 0.315, 0.235) + Vector3.UP * y
	for s: float in [-1.0, 1.0]:
		bars.append([up.call(0.06) + wide * s, up.call(0.70) + wide * s, 0.0022])
	for i in 24:
		var p: Vector3 = up.call(0.08 + i * 0.026)
		bars.append([p - wide, p + wide, 0.0013])
	for i in 6:
		var p: Vector3 = up.call(0.27 + i * 0.08)
		bars.append([p, side * 0.18 + Vector3.UP * p.y, 0.002])
		for k in 5:
			var a := PI * k / 5.0
			var b := PI * (k + 1) / 5.0
			bars.append([p + wide * cos(a) * 1.5 + side * sin(a) * 0.055, p + wide * cos(b) * 1.5 + side * sin(b) * 0.055, 0.0013])
	for k in range(1, 4):
		var off := wide * cos(PI * k / 4.0) * 1.5 + side * sin(PI * k / 4.0) * 0.053
		bars.append([up.call(0.27) + off, up.call(0.67) + off, 0.0013])
	_ws._mesh(Shapes.struts(bars), grey, Vector3.ZERO, n)
	var rail := []
	var post := func(i: int) -> Vector3:
		var a := deg_to_rad(150 + i * 20)
		return Vector3(cos(a) * 0.215, 0.685, sin(a) * 0.215)
	for i in 13:
		rail.append([post.call(i), post.call(i) + Vector3.UP * 0.096, 0.0025])
		if i < 12:
			for y: float in [0.048, 0.096]:
				rail.append([post.call(i) + Vector3.UP * y, post.call(i + 1) + Vector3.UP * y, 0.0022])
	_ws._mesh(Shapes.struts(rail), _ws._mat(Color("d3d9d9")), Vector3.ZERO, turret)
