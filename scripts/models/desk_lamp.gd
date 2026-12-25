class_name DeskLamp
extends RefCounted
## A spring-balanced lamp: a heavy base, two arms and an enamel shade. Its flex goes off behind the desk.

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var enamel := _ws._mat(Color("2a5548"), 0.35)
	var shadow := _ws._mat(Color("1d3f36"), 0.35)
	var steel := _ws._mat(Color("a4a6a6"), 0.25)
	var foot := Vector3(0, 0.066, 0)
	var elbow := Vector3(-0.09, 0.36, -0.03)
	var neck := Vector3(0.15, 0.57, 0.11)
	# Both arms bend in one plane; `side` points out of it, away from you.
	var side := (elbow - foot).cross(neck - elbow).normalized()
	_ws._mesh(Shapes.turned([[0.0820, 0.0], [0.0820, 0.0030]], 36), _ws._mat(Workshop.BLACK), Vector3.ZERO, n)
	_ws._mesh(Shapes.turned([[0.0830, 0.0026], [0.0866, 0.0034], [0.0880, 0.0056], [0.0880, 0.0130], [0.0870, 0.0165], [0.0838, 0.0195], [0.0780, 0.0214],
		[0.0600, 0.0238], [0.0360, 0.0262], [0.0260, 0.0285], [0.0215, 0.0320], [0.0200, 0.0370], [0.0196, 0.0410], [0.0184, 0.0425], [0.0, 0.0425]], 36), enamel, Vector3.ZERO, n)
	# A steel collar, which the whole lamp turns on, and the fork that holds the arm.
	_ws._mesh(Shapes.turned([[0.0140, 0.0420], [0.0140, 0.0470], [0.0130, 0.0480], [0.0090, 0.0482], [0.0090, 0.0600]], 24), steel, Vector3.ZERO, n)
	_build_joint(foot + Vector3(0, 0.004, 0), Vector3.UP, side, shadow, steel, true, n)
	_build_arm(foot, elbow, side, enamel, steel, 0.030, n)
	_build_joint(elbow, neck - foot, side, shadow, steel, true, n)
	_build_arm(elbow, neck, side, enamel, steel, 0.034, n)

	# The shade. Its axis runs from the middle of its mouth to the end of the arm.
	var mouth := Vector3(0.215, 0.455, 0.18)
	var shade := _ws._stand(mouth, neck - mouth, side, n)
	var reach := mouth.distance_to(neck)
	_build_joint(neck, neck - mouth, side, shadow, steel, false, n)
	_ws._mesh(Shapes.turned([[0.0862, 0.0], [0.0842, 0.012], [0.0796, 0.028], [0.0720, 0.045], [0.0610, 0.061], [0.0490, 0.0745], [0.0395, 0.0850], [0.0338, 0.0935], [0.0318, 0.1010],
		[0.0300, 0.1020], [0.0300, 0.1270], [0.0288, 0.1310], [0.0250, 0.1335], [0.0100, 0.1350], [0.0, 0.1350]], 36), enamel, Vector3.ZERO, shade)
	_ws._mesh(Shapes.turned([[0.0300, 0.1005], [0.0326, 0.1012], [0.0326, 0.1034], [0.0300, 0.1042]], 36), shadow, Vector3.ZERO, shade)
	# The lip is rolled over a wire.
	var lip := []
	for i in 7:
		var a := i * TAU / 6.0
		lip.append([0.0866 + sin(a) * 0.0019, 0.0002 - cos(a) * 0.0019])
	_ws._mesh(Shapes.turned(lip, 36), enamel, Vector3.ZERO, shade)
	_ws._cylinder(0.0075, reach - 0.138, Vector3(0, (reach + 0.132) * 0.5, 0), steel, shade, -1.0, 16)
	for i in 14:
		var a := i * TAU / 14.0
		_ws._box(Vector3(0.0028, 0.0150, 0.0010), Vector3(sin(a) * 0.0300, 0.1155, cos(a) * 0.0300), _ws._mat(Workshop.BLACK), shade, 0.0).rotation.y = a
	# A switch to turn, on top.
	_ws._mesh(Shapes.turned([[0.0060, 0.0], [0.0060, 0.0020], [0.0044, 0.0022], [0.0040, 0.0100], [0.0032, 0.0108], [0.0, 0.0108]], 14), _ws._mat(Workshop.BLACK, 0.4), Vector3(-0.0175, 0.1340, 0.0), shade)

	var liner := _ws._glow(Color("ffcf90"))
	liner.emission_energy_multiplier = 0.55
	_ws._shine("desk lamp", liner, Color("b8b4a6"))
	_ws._mesh(Shapes.turned([[0.0, 0.0900], [0.0300, 0.0900], [0.0372, 0.0845], [0.0468, 0.0738], [0.0590, 0.0600], [0.0702, 0.0440], [0.0780, 0.0274], [0.0828, 0.0114], [0.0852, 0.0002]], 36),
		liner, Vector3.ZERO, shade)
	# The bulb hangs from a brass cap in a black holder.
	var glass := []
	for i in 10:
		var a := i * 0.253
		glass.append([sin(a) * 0.0287, 0.0197 - cos(a) * 0.0287])
	glass.append_array([[0.0180, 0.0480], [0.0150, 0.0540], [0.0132, 0.0600]])
	_ws._mesh(Shapes.turned(glass, 28), _ws._shine("desk lamp", _ws._glow(Color("fff0d0")), Color("d6d3c8")), Vector3.ZERO, shade)
	var thread := []
	for i in 3:
		thread.append_array([[0.0122, 0.0595 + i * 0.0040], [0.0134, 0.0610 + i * 0.0040], [0.0134, 0.0618 + i * 0.0040]])
	_ws._mesh(Shapes.turned(thread, 12), _ws._mat(Color("a8894e"), 0.25), Vector3.ZERO, shade)
	_ws._mesh(Shapes.turned([[0.0130, 0.0720], [0.0180, 0.0720], [0.0190, 0.0740], [0.0190, 0.0920]], 24), _ws._mat(Workshop.BLACK, 0.4), Vector3.ZERO, shade)

	# The flex follows the arms down, with slack at the joints, and goes off behind the desk.
	var black := _ws._mat(Workshop.BLACK, 0.6)
	var off := side * 0.017
	var cap: Vector3 = shade.transform * Vector3(0.016, 0.1330, -0.012)
	_ws._mesh(Shapes.tube([cap, cap + Vector3(-0.012, 0.022, -0.012), neck + (elbow - neck) * 0.16 + off, elbow + (neck - elbow) * 0.22 + off, elbow + off * 1.2 + Vector3(-0.034, 0.004, -0.015),
		elbow + (foot - elbow) * 0.25 + off, foot + (elbow - foot) * 0.25 + off, Vector3(0.012, 0.040, -0.045), Vector3(0.006, 0.0140, -0.090), Vector3(-0.004, 0.0030, -0.118), Vector3(-0.03, 0.003, -0.17),
		Vector3(0.15, 0.003, -0.27), Vector3(0.25, -0.14, -0.34)], 0.0026, 5, 5), black, Vector3.ZERO, n)
	_ws._quad(Vector2(0.26, 0.26), Vector3(0, 0.0012, 0), _ws._blob, n).rotation.x = -PI * 0.5


## One arm of the lamp: two square bars side by side, with a spring on either side of them.
func _build_arm(a: Vector3, b: Vector3, side: Vector3, enamel: Material, steel: Material, start: float, n: Node3D) -> void:
	var arm := _ws._stand(a, b - a, side, n)
	var length := a.distance_to(b)
	for z in [-0.0105, 0.0105]:
		_ws._box(Vector3(0.0070, length - 0.026, 0.0070), Vector3(0, length * 0.5, z), enamel, arm, 0.0012)
	# The springs hang between two pins, by a straight end of wire.
	var from := start + 0.018
	var to := from + 0.125
	for y in [start, to + 0.030]:
		_ws._cylinder(0.0019, 0.035, Vector3(0, y, 0), steel, arm, -1.0, 8).rotation.z = PI * 0.5
		_ws._box(Vector3(0.0090, 0.0080, 0.0200), Vector3(0, y, 0), enamel, arm, 0.0010)
	var spring := Shapes.tube(Shapes.coil(Vector3.ZERO, Vector3(to - from, 0, 0), 20, 0.0044, 0.0), 0.0011, 1, 3)
	for x in [-0.0128, 0.0128]:
		_ws._mesh(spring, steel, Vector3(x, from, 0), arm).rotation.z = PI * 0.5
		_ws._rod(Vector3(x, start, 0), Vector3(x, from + 0.001, 0), 0.0010, steel, arm)
		_ws._rod(Vector3(x, to - 0.001, 0), Vector3(x, to + 0.030, 0), 0.0010, steel, arm)


## The plates that hold two parts of the lamp together. `nut` adds a wing nut on your side.
func _build_joint(at: Vector3, up: Vector3, side: Vector3, plate: Material, steel: Material, nut: bool, n: Node3D) -> void:
	var joint := _ws._stand(at, up, side, n)
	for x in [-0.0052, 0.0052]:
		_ws._mesh(Shapes.loft([[0.0352, 0.0442, 0.0131, 0.0010], [0.0362, 0.0452, 0.0136, 0.0003], [0.0362, 0.0452, 0.0136, -0.0010]]),
			plate, Vector3(x, 0, 0), joint).rotation.y = PI * 0.5
	for y in [-0.0130, 0.0130]:
		_ws._mesh(Shapes.turned([[0.0, -0.0086], [0.0028, -0.0082], [0.0036, -0.0068], [0.0036, 0.0068], [0.0028, 0.0082], [0.0, 0.0086]], 10), steel, Vector3(0, y, 0), joint).rotation.z = PI * 0.5
	if not nut:
		return
	_ws._mesh(Shapes.turned([[0.0062, 0.0060], [0.0062, 0.0072], [0.0050, 0.0074], [0.0040, 0.0140], [0.0022, 0.0142], [0.0022, 0.0170], [0.0, 0.0172]], 14), steel, Vector3.ZERO, joint).rotation.z = PI * 0.5
	for s in [-1.0, 1.0]:
		var wing := _ws._mesh(Shapes.loft([[0.0110, 0.0075, 0.0030, 0.0009], [0.0110, 0.0075, 0.0030, -0.0009]]), steel, Vector3(-0.0135, s * 0.0040, s * 0.0058), joint)
		wing.rotation = Vector3(s * 0.6, PI * 0.5, 0.0)
