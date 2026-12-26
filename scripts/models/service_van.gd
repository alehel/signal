class_name ServiceVan
extends RefCounted
## The van that the dishes are looked after from: a white one of 1992 with four-wheel drive, and mud all over it. What
## the real one is like is in reference/props/service_van/README.md.
##
## You only see it drive away, at night and from the window of the control room: see departure.gd. So it is little more
## than its outline, dark windows and its lamps.
##
## Its nose is at +Z and its left side at +X, and the origin is on the ground in the middle of its length.

const SIZE := Vector3(1.69, 1.98, 4.69)  ## Without the rack.
const AXLES: Array[float] = [1.375, -1.215]
const WHEEL := 0.34
const CORNER := 0.10
const PAINT := Color("c6c8c4")
const MUD := Color("5e4c38")
const BLACK := Color("232527")

## Half its width, and the front and the back of it, by how far up. The last three are the roof.
const OUTLINE: Array[Array] = [
	[0.376, 0.812, 2.250, -2.250], [0.62, 0.840, 2.275, -2.270], [1.03, 0.840, 2.245, -2.255], [1.29, 0.818, 2.060, -2.230],
	[1.55, 0.785, 1.830, -2.180], [1.83, 0.738, 1.570, -2.090], [1.89, 0.700, 1.500, -2.030], [1.94, 0.560, 1.300, -1.850], [1.97, 0.01, 0.0, -0.4]]

var body: Node3D                 ## All of it. It drives off at the start of the game.
var lights: Node3D               ## The glow of the lamps in front and behind, for when it drives.

var _ws: Workshop
var _glare: StandardMaterial3D


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	body = Node3D.new()  # n may be hidden with the rest of the land, and this by itself
	n.add_child(body)
	_ws._moving.append(body)
	_build_body(body)
	_build_lights(body)


func nodes() -> Array[Node3D]:
	return [body.get_parent()]


func _build_body(n: Node3D) -> void:
	var loops := []
	for r: Array in OUTLINE:
		var loop := PackedVector3Array()
		var cut := minf(CORNER, r[1] * 0.5)
		for c: Vector2 in [Vector2(1, 1), Vector2(-1, 1), Vector2(-1, -1), Vector2(1, -1)]:
			var end: float = r[2] if c.y > 0.0 else r[3]
			var round_ := [Vector3(c.x * r[1], r[0], end - c.y * cut), Vector3(c.x * (r[1] - cut * 0.3), r[0], end - c.y * cut * 0.3), Vector3(c.x * (r[1] - cut), r[0], end)]
			if c.x * c.y < 0.0:
				round_.reverse()
			loop.append_array(PackedVector3Array(round_))
		loops.append(loop)
	var shell := Hatchback.band(loops, Vector3(0, 1.0, 0), 0.8)
	# Mud, as far up as the wheels throw it.
	var colors := PackedColorArray()
	for p: Vector3 in shell[Mesh.ARRAY_VERTEX]:
		colors.append(PAINT.lerp(MUD, 0.08 + 0.8 * smoothstep(1.25 if p.z < -2.0 else 1.05, 0.40, p.y)))
	shell[Mesh.ARRAY_COLOR] = colors
	_ws._mesh(shell, _ws._mat(Color.WHITE, 0.45), Vector3.ZERO, n)

	var black := _ws._mat(BLACK, 0.8)
	var glass := _ws._mat(Color("0d1112"), 0.15)
	for s: float in [-1.0, 1.0]:
		_pane(func(k: float, y: float) -> Vector3: return Vector3(s * (_at(1, y) + 0.004), y, lerpf(0.97, minf(2.0, _at(2, y) - 0.14), k)), glass, n)
		_pane(func(k: float, y: float) -> Vector3: return Vector3(s * (_at(1, y) + 0.004), y, lerpf(-0.42, 0.76, k)), glass, n)
		for z in AXLES:
			_ws._barrel(Vector3(s * 0.62, WHEEL, z), Vector3(s * 0.852, WHEEL, z), WHEEL, _ws._mat(Color("1d1b19"), 0.9), n, 16)
			_ws._barrel(Vector3(s * 0.80, WHEEL, z), Vector3(s * 0.860, WHEEL, z), 0.20, _ws._mat(Color("77736b"), 0.6), n, 12)
		_ws._box(Vector3(0.24, 0.16, 0.03), Vector3(s * 0.60, 0.93, 2.265), _ws._mat(Color("9fa9a9"), 0.2), n, 0.0)
		_ws._box(Vector3(0.10, 0.42, 0.05), Vector3(s * 0.755, 0.96, -2.255), _ws._mat(Color("7c1a18"), 0.3), n, 0.0)
		_ws._box(Vector3(0.13, 0.22, 0.05), Vector3(s * 0.95, 1.41, 2.04), black, n, 0.0)  # a mirror
		_ws._box(Vector3(0.03, 0.03, 2.95), Vector3(s * 0.66, 2.085, -0.50), black, n, 0.0)  # the rack
	_pane(func(k: float, y: float) -> Vector3: return Vector3(lerpf(-0.70, 0.70, k) * _at(1, y) / 0.8, y, _at(2, y) + 0.006), glass, n)
	_pane(func(k: float, y: float) -> Vector3: return Vector3(lerpf(-0.70, 0.70, k) * _at(1, y) / 0.8, y, _at(3, y) - 0.006), glass, n)
	_ws._box(Vector3(0.92, 0.17, 0.02), Vector3(0, 0.93, 2.255), black, n, 0.0)  # the grille
	for r: Array in [[2.27, 0.63, 0.36], [-2.27, 0.54, 0.24]]:
		_ws._box(Vector3(1.72, r[2], 0.16), Vector3(0, r[1], r[0]), black, n, 0.0)  # the bumpers
	for z: float in [0.93, -0.50, -1.92]:
		_ws._box(Vector3(1.36, 0.03, 0.03), Vector3(0, 2.085, z), black, n, 0.0)
	_ws._box(Vector3(0.42, 0.09, 3.20), Vector3(-0.36, 2.14, -0.50), _ws._mat(Color("8b9090"), 0.4), n, 0.0)  # a ladder
	_ws._barrel(Vector3(0, 1.95, 1.10), Vector3(0, 2.11, 1.10), 0.075, _ws._mat(Color("b8641a"), 0.3), n, 10)  # a beacon


## One column of OUTLINE at a height.
static func _at(which: int, y: float) -> float:
	for i in OUTLINE.size() - 1:
		if y <= OUTLINE[i + 1][0]:
			return remap(y, OUTLINE[i][0], OUTLINE[i + 1][0], OUTLINE[i][which], OUTLINE[i + 1][which])
	return OUTLINE[-1][which]


## A window. `place` tells where it is, from 0 to 1 across and by how far up.
func _pane(place: Callable, glass: Material, n: Node3D) -> void:
	var rows: Array[PackedVector3Array] = []
	for y: float in [1.29, 1.55, 1.75]:
		rows.append(PackedVector3Array([place.call(0.0, y), place.call(1.0, y)]))
	_ws._mesh(Hatchback.skin(rows, Vector3(0, 1.4, 0)), glass, Vector3.ZERO, n)


## What you see of its lamps from far away, when they are lit. Each only shows from the side that it shines to.
func _build_lights(n: Node3D) -> void:
	lights = _ws._on(n, Vector3.ZERO)
	_ws._moving.append(lights)
	_glare = _ws._flat(Color.WHITE)
	_glare.albedo_texture = Shapes.radial(Color.WHITE, Color(1, 1, 1, 0), 0.25)
	_glare.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	for s: float in [-1.0, 1.0]:
		for q: Array in [[Vector3(s * 0.60, 0.93, 2.42), 1.9, Color("fff0cc")], [Vector3(s * 0.70, 0.92, -2.46), 1.3, Color("ff2a1c")]]:
			var glow := _ws._quad(Vector2.ONE * q[1], q[0], _glare, lights)
			if q[0].z < 0.0:
				glow.rotation.y = PI
			var colors := PackedColorArray()
			colors.resize((glow.arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size())
			colors.fill(q[2])
			glow.arrays[Mesh.ARRAY_COLOR] = colors
	lights.visible = false


## How bright they are, 0 to 1.
func dim(lit: float) -> void:
	_glare.albedo_color.a = lit
