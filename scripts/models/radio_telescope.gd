class_name RadioTelescope
extends RefCounted
## One of the radio telescopes. n is on the ground, and turns with the tower: at 0 the dish tips towards +Z.

var head: Node3D  ## The part that tips, around x.
var lamp: StandardMaterial3D  ## The red one that warns aircraft. Only a fine one has it.
var _radius: float
var _is_fine: bool
var _ws: Workshop


## `radius` is that of the dish. `is_fine` is for the big one near you: smoother, with a full frame, a
## railing and a lamp.
func _init(workshop: Workshop, radius: float, is_fine: bool) -> void:
	_ws = workshop
	_radius = radius
	_is_fine = is_fine


func build(n: Node3D) -> void:
	var white := _ws._mat(Color("e6eaea"))
	var grey := _ws._mat(Color("a9b2b6"))
	var dark := _ws._mat(Color("6d787e"))
	var segs := 48 if _is_fine else 24
	# Everything below is for a dish of radius 1.
	n.scale = Vector3.ONE * _radius
	_ws._mesh(Shapes.lathe([[0.46, -0.1], [0.46, 0.05], [0.43, 0.07], [0.0, 0.07]], segs), dark, Vector3.ZERO, n)
	_ws._mesh(Shapes.lathe([[0.3, 0.07], [0.3, 0.1], [0.21, 0.22], [0.18, 0.58], [0.25, 0.62], [0.25, 0.67], [0.0, 0.67]], segs), white, Vector3.ZERO, n)
	# Two arms carry the axle that the dish tips on.
	for x in [-0.2, 0.2]:
		_ws._box(Vector3(0.05, 0.1, 0.34), Vector3(x, 0.71, 0), grey, n, 0.01)
		for z in [-0.15, 0.15]:
			_ws._rod(Vector3(x, 0.72, z), Vector3(x, 1.1, 0), 0.032, white, n)
		var hub := _ws._cylinder(0.075, 0.09, Vector3(x, 1.1, 0), grey, n, -1.0, 16)
		hub.rotation.z = PI * 0.5
	head = Node3D.new()
	n.add_child(head)
	head.position = Vector3(0, 1.1, 0)
	var axle := _ws._cylinder(0.04, 0.44, Vector3.ZERO, dark, head, -1.0, 10)
	axle.rotation.z = PI * 0.5
	_ws._mesh(Shapes.lathe([[0.0, -0.06], [0.15, -0.06], [0.24, 0.1], [0.24, 0.16]], 20), grey, Vector3.ZERO, head)
	for x in [-0.09, 0.09]:
		_ws._box(Vector3(0.05, 0.34, 0.07), Vector3(x, -0.2, -0.04), grey, head, 0.01)
	_ws._box(Vector3(0.28, 0.13, 0.16), Vector3(0, -0.4, -0.04), dark, head, 0.02)

	# The bowl: panels in slightly different whites, with dark seams between the rings of them.
	var base := 0.16
	var curve := func(k: float) -> float: return base + k * k * 0.29
	var rings := [1.0, 0.8, 0.79, 0.58, 0.57, 0.34, 0.33, 0.12, 0.0]
	var bowl := Shapes.lathe(rings.map(func(k: float) -> Array: return [k, curve.call(k)]), segs)
	var tones := PackedColorArray()
	for k in rings.size() - 1:
		for i in segs:
			var c := Color("9aa3a6") if k % 2 else Color("f2f4f2").darkened(0.045 * ((i / 2 + k / 2) % 2) + 0.03 * ((i * 7 + k * 5) % 3) * 0.5)
			c = c.darkened(0.1 + 0.1 * cos(i * TAU / segs - 2.2))  # a little rounder than the moon alone makes it
			for v in 6:
				tones.append(c)
	bowl[Mesh.ARRAY_COLOR] = tones
	_ws._mesh(bowl, _ws._mat(Color.WHITE), Vector3.ZERO, head)
	_ws._mesh(Shapes.lathe([[0.2, base - 0.01], [0.5, curve.call(0.5) - 0.03], [0.78, curve.call(0.78) - 0.03], [1.0, curve.call(1.0) - 0.03],
		[1.012, curve.call(1.0) - 0.025], [1.012, curve.call(1.0) + 0.004], [1.0, curve.call(1.0)]], segs), grey, Vector3.ZERO, head)
	# Behind it, a frame of ribs and rings.
	var ribs := 16 if _is_fine else 8
	var spoke := func(i: int, k: float, y: float) -> Vector3:
		return Vector3(cos(i * TAU / ribs) * k, y, sin(i * TAU / ribs) * k)
	for i in ribs:
		var knee: Vector3 = spoke.call(i, 0.58, curve.call(0.58) - 0.19)
		_ws._rod(spoke.call(i, 0.2, base - 0.12), knee, 0.011, white, head)
		_ws._rod(knee, spoke.call(i, 0.95, curve.call(0.95) - 0.04), 0.011, white, head)
		if _is_fine:
			_ws._rod(knee, spoke.call(i, 0.58, curve.call(0.58) - 0.03), 0.009, white, head)
			_ws._rod(knee, spoke.call(i + 1, 0.58, curve.call(0.58) - 0.19), 0.009, white, head)
	# Four legs hold the receiver where the bowl focuses.
	for i in 4:
		var a := (i + 0.5) * PI * 0.5
		_ws._rod(Vector3(cos(a) * 0.6, curve.call(0.6), sin(a) * 0.6), Vector3(cos(a) * 0.06, 0.96, sin(a) * 0.06), 0.017, white, head)
	_ws._cylinder(0.075, 0.12, Vector3(0, 0.98, 0), white, head, -1.0, 14)
	_ws._mesh(Shapes.lathe([[0.0, 0.86], [0.05, 0.86], [0.1, 0.92]], 14), grey, Vector3.ZERO, head)
	_ws._mesh(Shapes.lathe([[0.05, 0.16], [0.09, 0.2], [0.06, 0.36], [0.0, 0.36]], 14), grey, Vector3.ZERO, head)
	if _is_fine:
		# The red lamp that warns aircraft, on top of the receiver. It blinks slowly.
		lamp = _ws._glow(Workshop.RED)
		_ws._ball(0.028, Vector3(0, 1.07, 0), lamp, head, 10)
		# A door and a small light window in the tower, and a railing round the platform.
		for d in [[0.07, 0.23, 0.13, 0.235], [0.05, 0.05, 0.47, 0.19]]:
			var side := Vector3(-0.42, 0, 0.9).normalized()
			_ws._box(Vector3(d[0] * 1.3, d[1], 0.06), side * (d[3] - 0.005) + Vector3(0, d[2] + d[1] * 0.35, 0), dark, n, 0.0).rotation.y = atan2(side.x, side.z)
		for i in 12:
			var p := Vector3(cos(i * TAU / 12) * 0.25, 0.67, sin(i * TAU / 12) * 0.25)
			var q := Vector3(cos((i + 1) * TAU / 12) * 0.25, 0.76, sin((i + 1) * TAU / 12) * 0.25)
			_ws._rod(p, Vector3(p.x, 0.76, p.z), 0.006, white, n)
			_ws._rod(Vector3(p.x, 0.76, p.z), q, 0.006, white, n)
