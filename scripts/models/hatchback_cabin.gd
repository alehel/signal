class_name HatchbackCabin
extends RefCounted
## The inside of the car in the garage: see hatchback.gd, which it is built with. All of it is seen through the
## windows only. x is to the right as you sit in it, y up, and z backwards from the tip of the front bumper.

const TRIM := Color("2c2f30")
const LINING := Color("9c9a90")
const DASH := Color("323639")
const VINYL := Color("17181a")
const ORANGE := Color("d59a3a")
const DRIVER := -0.305  ## The middle of the driver's seat, and of the steering wheel.
const FLOOR := 0.275

var _ws: Workshop
var _sheet: StandardMaterial3D
var _cloth: StandardMaterial3D
var _dash: Material
var _dark: Material
var _trim: Material
var _vinyl: Material
var _carpet: Material


func _init(workshop: Workshop, sheet: StandardMaterial3D) -> void:
	_ws = workshop
	_sheet = sheet


func build(n: Node3D) -> void:
	_dash = _ws._mat(DASH, 0.8)
	_dark = _ws._mat(Color("1d1f20"), 0.6)
	_trim = _ws._mat(TRIM, 0.8)
	_vinyl = _ws._mat(VINYL, 0.5)
	_carpet = _ws._mat(Color("232426"), 1.0)
	_cloth = _ws._grained(Color.WHITE, "plaster", 1.0)
	_cloth.albedo_texture = _check()
	_cloth.uv1_scale = Vector3.ONE / 0.028
	_build_floor(n)
	for s: float in [-1.0, 1.0]:
		_build_door(s, n)
		_build_seat(s * absf(DRIVER), n)
	_build_bench(n)
	_build_dash(n)
	_build_wheel(n)
	_build_console(n)


## The cloth: a small black check on off-white. One picture is four of them each way.
static func _check() -> ImageTexture:
	var img := Image.create(64, 64, false, Image.FORMAT_RGB8)
	var dice := RandomNumberGenerator.new()
	dice.seed = 3
	for y in 64:
		for x in 64:
			var across := x % 16 < 9
			var down := y % 16 < 9
			var c := Color("a9a79c") if across != down else (Color("1c1d1f") if across else Color("b9b7ac"))
			# The threads.
			img.set_pixel(x, y, c.darkened(0.10 * float((x + y) % 4 < 2) + dice.randf() * 0.10))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


func _build_floor(n: Node3D) -> void:
	_ws._box(Vector3(1.44, 0.02, 1.95), Vector3(0, FLOOR - 0.01, 2.20), _carpet, n, 0.0)
	_ws._mesh(Shapes.loft([[0.24, 0.17, 0.05, 0.95], [0.20, 0.13, 0.05, -0.75]]), _carpet, Vector3(0, FLOOR + 0.04, 2.10), n)
	# The wall towards the engine, sloping under your feet.
	_ws._box(Vector3(1.44, 0.62, 0.02), Vector3(0, 0.58, 1.27), _carpet, n, 0.0)
	_ws._box(Vector3(1.40, 0.02, 0.30), Vector3(0, 0.355, 1.37), _carpet, n, 0.0).rotation.x = 0.65
	for p: Array in [[-0.46, 0.055], [-0.33, 0.060], [-0.20, 0.045]]:
		var high := 0.15 if p[0] == -0.20 else 0.06
		_ws._rod(Vector3(p[0], 0.72, 1.36), Vector3(p[0], 0.46, 1.43), 0.007, _dark, n)
		_ws._box(Vector3(p[1], high, 0.014), Vector3(p[0], 0.45, 1.435), _vinyl, n, 0.004).rotation.x = -0.5


func _build_door(s: float, n: Node3D) -> void:
	# One piece from the dashboard to the seat, and one beside the bench.
	for part: Array in [[1.30, 2.50, 0.0], [2.53, 2.80, 0.0], [2.80, 3.55, 0.66]]:
		var rows: Array[PackedVector3Array] = []
		for q: Array in [[0.245, 0.085], [0.300, 0.075], [0.345, 0.072], [0.352, 0.080], [0.366, 0.080], [0.373, 0.072], [0.400, 0.072], [0.407, 0.080], [0.421, 0.080], [0.428, 0.072], [0.455, 0.072], [0.462, 0.080], [0.476, 0.080], [0.483, 0.072],
				[0.530, 0.068], [0.700, 0.070], [0.780, 0.070], [0.790, 0.052], [0.860, 0.050], [0.905, 0.035], [0.915, 0.010]]:
			if q[0] < part[2]:  # the wheel is there
				continue
			var row := PackedVector3Array()
			for i in 9:
				var z := lerpf(part[0], part[1], i / 8.0)
				row.append(Vector3(s * (Hatchback.at(Hatchback.WIDE, z) - 0.03 - q[1]), q[0], z))
			rows.append(row)
		_ws._mesh(Hatchback.skin(rows, Vector3(s * 3.0, 0.6, 2.2), 0.75), _trim, Vector3.ZERO, n)
	var wall := s * 0.712
	# The armrest you pull it shut by, the handle that opens it, the crank for the window, and the pocket.
	_ws._mesh(Shapes.swept([Vector3(wall, 0.690, 1.80), Vector3(wall - s * 0.045, 0.655, 1.84), Vector3(wall - s * 0.052, 0.650, 2.00), Vector3(wall - s * 0.048, 0.650, 2.18), Vector3(wall, 0.655, 2.24)], 6, 12,
		func(_k: float, a: float) -> Vector2: return Vector2(cos(a * TAU) * 0.026, sin(a * TAU) * 0.024)), _dash, Vector3.ZERO, n)
	_ws._box(Vector3(0.012, 0.050, 0.120), Vector3(wall - s * 0.004, 0.745, 1.72), _dark, n, 0.004)
	_ws._box(Vector3(0.012, 0.018, 0.075), Vector3(wall - s * 0.012, 0.745, 1.725), _ws._mat(Color("8b8f8e"), 0.3), n, 0.004)
	var hub := Vector3(wall - s * 0.010, 0.560, 1.690)
	_ws._cylinder(0.024, 0.022, hub, _dash, n, -1.0, 18).rotation.z = PI * 0.5
	var grip := hub + Vector3(-s * 0.018, -0.040, 0.095)
	_ws._rod(hub + Vector3(-s * 0.012, 0, 0), grip, 0.008, _dash, n)
	_ws._rod(grip, grip + Vector3(-s * 0.032, 0, 0), 0.011, _dark, n)
	_ws._box(Vector3(0.035, 0.012, 0.560), Vector3(wall - s * 0.012, 0.415, 1.70), _dash, n, 0.004)
	_ws._box(Vector3(0.008, 0.115, 0.560), Vector3(wall - s * 0.026, 0.355, 1.70), _carpet, n, 0.003)
	# The knob that locks it.
	_ws._rod(Vector3(s * 0.706, 0.905, 2.40), Vector3(s * 0.704, 0.940, 2.40), 0.005, _dark, n)
	# The belt comes from the post, and hangs beside the seat.
	var strap := [Vector3(s * 0.585, 1.215, 2.535), Vector3(s * 0.640, 0.95, 2.500), Vector3(s * 0.662, 0.62, 2.440), Vector3(s * 0.664, 0.335, 2.420)]
	_ws._mesh(Shapes.swept(strap, 6, 8, func(_k: float, a: float) -> Vector2: return Vector2(cos(a * TAU) * 0.0015, sin(a * TAU) * 0.023)), _vinyl, Vector3.ZERO, n)
	_ws._box(Vector3(0.016, 0.050, 0.062), Vector3(s * 0.650, 0.780, 2.470), _dark, n, 0.004)
	_ws._box(Vector3(0.014, 0.060, 0.050), Vector3(s * 0.584, 1.220, 2.535), _dark, n, 0.005)


## Cloth that faces you and vinyl round the sides: `d` is its size, and `bend` moves its points.
func _pad(d: Vector2, r: float, deep: float, bend: Callable, at: Node3D) -> void:
	_ws._mesh(Shapes.cushion(d - Vector2(0.012, 0.012), r, [[0.060, 0.0], [0.030, -0.006], [0.010, -0.022], [0.0, -0.040], [0.004, -0.060]], bend), _cloth, Vector3.ZERO, at)
	_ws._mesh(Shapes.cushion(d, r + 0.006, [[0.020, -0.040], [0.0, -0.046], [0.0, -deep * 0.7], [0.018, -deep * 0.94], [0.045, -deep]], bend), _vinyl, Vector3.ZERO, at)
	# The piping, in the seam between them.
	var seam := PackedVector3Array()
	for p in Shapes.rounded(d + Vector2(0.002, 0.002), r + 0.006, 6, 4):
		seam.append(bend.call(Vector3(p.x, p.y, -0.043)))
	seam.append(seam[0])
	_ws._mesh(Shapes.tube(Array(seam), 0.0035, 1, 5), _vinyl, Vector3.ZERO, at)


func _build_seat(x: float, n: Node3D) -> void:
	# The sides stand up, to hold you.
	var hollow := func(p: Vector3) -> Vector3:
		return p + Vector3(0, 0, 0.034 * smoothstep(0.11, 0.21, absf(p.x)) * (1.0 if p.z > -0.05 else 0.4) - 0.010)
	var low := _ws._on(n, Vector3(x, 0.500, 1.925))
	low.rotation.x = -PI * 0.5 + 0.13
	_pad(Vector2(0.480, 0.490), 0.075, 0.150, hollow, low)
	# Quilted across.
	for y: float in [-0.10, 0.0, 0.10]:
		_ws._box(Vector3(0.215, 0.0035, 0.002), Vector3(0, y, -0.0098), _vinyl, low, 0.0)
	var back := _ws._on(n, Vector3(x, 0.700, 2.250), PI)
	back.rotation.x = -0.38
	_pad(Vector2(0.480, 0.600), 0.110, 0.130, func(p: Vector3) -> Vector3:
		var q: Vector3 = hollow.call(p)
		q.x *= 1.0 - 0.16 * smoothstep(0.0, 0.30, p.y)
		return q, back)
	for y: float in [-0.14, -0.05, 0.04]:
		_ws._box(Vector3(0.215, 0.0035, 0.002), Vector3(0, y, -0.0098), _vinyl, back, 0.0)
	for s: float in [-1.0, 1.0]:
		_ws._rod(Vector3(s * 0.055, 0.28, -0.060), Vector3(s * 0.055, 0.355, -0.060), 0.006, _ws._mat(Hatchback.CHROME, 0.2), back)
	var head := _ws._on(back, Vector3(0, 0.405, -0.012))
	_pad(Vector2(0.265, 0.165), 0.055, 0.095, func(p: Vector3) -> Vector3: return p - Vector3(0, 0, p.x * p.x * 0.8), head)
	# The hinge, the lever beside it, and the rails.
	for s: float in [-1.0, 1.0]:
		_ws._box(Vector3(0.022, 0.105, 0.180), Vector3(x + s * 0.243, 0.420, 2.150), _dark, n, 0.008)
		_ws._box(Vector3(0.030, 0.045, 0.520), Vector3(x + s * 0.170, 0.302, 1.930), _dark, n, 0.004)
	_ws._box(Vector3(0.014, 0.018, 0.110), Vector3(x + signf(x) * 0.262, 0.425, 2.060), _dark, n, 0.005)
	_ws._box(Vector3(0.400, 0.050, 0.440), Vector3(x, 0.350, 1.940), _dark, n, 0.010)
	# The buckle is fixed to the seat, on the inside.
	var buckle := Vector3(x - signf(x) * 0.262, 0.505, 2.110)
	_ws._rod(buckle + Vector3(0, -0.14, 0.03), buckle, 0.010, _dark, n)
	_ws._box(Vector3(0.024, 0.075, 0.046), buckle + Vector3(0, 0.030, -0.008), _dark, n, 0.006).rotation.x = -0.25
	_ws._box(Vector3(0.018, 0.010, 0.030), buckle + Vector3(0, 0.067, -0.018), _ws._mat(Color("a02a22"), 0.4), n, 0.003).rotation.x = -0.25


func _build_bench(n: Node3D) -> void:
	var low := _ws._on(n, Vector3(0, 0.455, 2.815))
	low.rotation.x = -PI * 0.5 + 0.10
	_pad(Vector2(1.180, 0.480), 0.070, 0.160, func(p: Vector3) -> Vector3: return p, low)
	# The back folds down in two halves.
	for s: float in [-1.0, 1.0]:
		var back := _ws._on(n, Vector3(s * 0.292, 0.690, 3.115), PI)
		back.rotation.x = -0.36
		_pad(Vector2(0.575, 0.540), 0.060, 0.110, func(p: Vector3) -> Vector3: return p, back)
		for y: float in [-0.12, -0.01, 0.10]:
			_ws._box(Vector3(0.400, 0.0035, 0.002), Vector3(0, y, 0.0006), _vinyl, back, 0.0)
		# Over the wheels, beside it.
		_ws._box(Vector3(0.050, 0.430, 0.900), Vector3(s * 0.535, 0.460, 3.180), _trim, n, 0.02)
		_ws._box(Vector3(0.230, 0.024, 0.900), Vector3(s * 0.625, 0.655, 3.180), _trim, n, 0.01)
		_ws._box(Vector3(0.024, 0.045, 0.060), Vector3(s * 0.085, 0.485, 2.985), _dark, n, 0.006)
		_ws._box(Vector3(0.016, 0.010, 0.022), Vector3(s * 0.085, 0.507, 2.968), _ws._mat(Color("a02a22"), 0.4), n, 0.003)
		var strap := [Vector3(s * 0.560, 1.000, 3.300), Vector3(s * 0.560, 0.93, 3.195), Vector3(s * 0.585, 0.70, 3.080), Vector3(s * 0.600, 0.50, 3.000)]
		_ws._mesh(Shapes.swept(strap, 5, 8, func(_k: float, a: float) -> Vector2: return Vector2(cos(a * TAU) * 0.023, sin(a * TAU) * 0.0015)), _vinyl, Vector3.ZERO, n)
	# The shelf over the boot, which rises with the tailgate.
	_ws._box(Vector3(1.260, 0.018, 0.560), Vector3(0, 0.900, 3.555), _carpet, n, 0.004)
	for s: float in [-1.0, 1.0]:
		_ws._box(Vector3(0.060, 0.260, 0.500), Vector3(s * 0.640, 0.760, 3.530), _trim, n, 0.010)


func _build_dash(n: Node3D) -> void:
	# The same section all the way across: the top, the raised edge of the shelf, and the face below.
	var section := PackedVector2Array([Vector2(1.255, 0.925), Vector2(1.360, 0.932), Vector2(1.470, 0.930), Vector2(1.505, 0.915), Vector2(1.530, 0.872), Vector2(1.548, 0.860), Vector2(1.580, 0.862), Vector2(1.600, 0.853),
		Vector2(1.606, 0.835), Vector2(1.600, 0.770), Vector2(1.590, 0.745), Vector2(1.560, 0.735), Vector2(1.535, 0.560), Vector2(1.480, 0.520), Vector2(1.360, 0.510)])
	var rows: Array[PackedVector3Array] = []
	for i in 9:
		var row := PackedVector3Array()
		for p in section:
			row.append(Vector3(lerpf(-0.700, 0.700, i / 8.0), p.y, p.x))
		rows.append(row)
	_ws._mesh(Hatchback.skin(rows, Vector3(0, 0.72, 1.38), 0.75), _dash, Vector3.ZERO, n)

	# The hood over the instruments.
	var hood := _ws._on(n, Vector3(DRIVER, 0.910, 1.480))
	var shell: Array[PackedVector3Array] = []
	for q: Array in [[0.175, 0.020, -0.150], [0.200, 0.075, -0.090], [0.205, 0.105, 0.060], [0.205, 0.103, 0.135], [0.202, 0.098, 0.143], [0.192, 0.086, 0.140], [0.180, 0.074, 0.040]]:
		var row := PackedVector3Array()
		for p: Vector2 in [Vector2(-1.0, -1.0), Vector2(-1.0, -0.2), Vector2(-0.97, 0.35), Vector2(-0.88, 0.80), Vector2(-0.80, 0.95), Vector2(-0.70, 1.0), Vector2(0.70, 1.0), Vector2(0.80, 0.95), Vector2(0.88, 0.80), Vector2(0.97, 0.35), Vector2(1.0, -0.2), Vector2(1.0, -1.0)]:
			row.append(Vector3(p.x * q[0], (p.y * q[1]) if p.y > 0.0 else p.y * 0.115, q[2]))
		shell.append(row)
	_ws._mesh(Hatchback.skin(shell.slice(0, 5), Vector3(0, 0, 0), 0.7), _dash, Vector3.ZERO, hood)
	_ws._mesh(Hatchback.skin(shell.slice(4), Vector3(0, 0.6, 0.05), 0.7), _dark, Vector3.ZERO, hood)
	_ws._box(Vector3(0.360, 0.190, 0.010), Vector3(0, -0.015, 0.030), _dark, hood, 0.0)
	var face := _ws._on(hood, Vector3(0, -0.006, 0.050))
	face.rotation.x = -0.20
	_facing(Vector2(0.305, 0.120), Vector3.ZERO, Hatchback.CLUSTER, face)
	# The switches on both sides of them, on two steps that reach out.
	for s: float in [-1.0, 1.0]:
		var pod := _ws._on(hood, Vector3(s * 0.179, -0.030, 0.132))
		pod.rotation.x = -0.12
		_ws._box(Vector3(0.044, 0.112, 0.110), Vector3(0, 0, -0.056), _dark, pod, 0.004)
		_facing(Vector2(0.0415, 0.0766), Vector3(0, 0.010, 0.0004), Hatchback.LEFT_PANEL if s < 0.0 else Hatchback.RIGHT_PANEL, pod)
		var knobs := [[0.034, 0.0150], [0.002, 0.0090], [-0.020, 0.0090]] if s < 0.0 else []
		for k: Array in knobs:
			_ws._mesh(Shapes.turned([[k[1], 0.0], [k[1], 0.008], [k[1] * 0.9, 0.0095], [0.0, 0.0095]], 20), _dash, Vector3(-0.004, k[0], 0.0), pod).rotation.x = PI * 0.5
		if s < 0.0:
			_ws._box(Vector3(0.016, 0.006, 0.006), Vector3(-0.022, 0.044, 0.004), _dash, pod, 0.002).rotation.z = -0.5

	# The clock.
	_ws._box(Vector3(0.122, 0.052, 0.070), Vector3(0, 0.900, 1.497), _dash, n, 0.006)
	_facing(Vector2(0.110, 0.042), Vector3(0, 0.900, 1.5325), Hatchback.CLOCK, n)
	# Vents: two in the middle, and one at each end.
	_ws._mesh(Shapes.loft([[0.222, 0.146, 0.008, 0.024], [0.230, 0.154, 0.012, 0.018], [0.234, 0.158, 0.014, -0.06]]), _dark, Vector3(0, 0.762, 1.600), n)
	for x: float in [-0.052, 0.052, -0.560, 0.560]:
		var end := absf(x) > 0.3
		var size := Vector2(0.066, 0.076) if end else Vector2(0.094, 0.050)
		var v := _ws._on(n, Vector3(x, 0.800 if end else 0.805, 1.606 if end else 1.6245))
		_ws._frame(size, Vector3.ZERO, PackedVector2Array([Vector2(0.0, -0.002), Vector2(0.001, 0.005), Vector2(0.005, 0.005), Vector2(0.007, -0.002)]), _dash, v)
		_ws._box(Vector3(size.x, size.y, 0.001), Vector3.ZERO, _ws._mat(Color("08090a")), v, 0.0)
		for i in 4:
			_ws._box(Vector3(size.x, 0.0022, 0.010), Vector3(0, (i - 1.5) * size.y / 4.6, 0.0), _dark, v, 0.0).rotation.x = 0.35
		_ws._box(Vector3(0.022, 0.0045, 0.004), Vector3(0, -size.y * 0.5 - 0.010, 0.002), _dash, v, 0.001)
	_facing(Vector2(0.205, 0.0534), Vector3(0, 0.730, 1.6246), Hatchback.HEATER, n)
	for p: Array in [[-0.088, 0.0135], [-0.088, -0.0135], [0.032, 0.0135], [0.032, -0.0135]]:
		_ws._box(Vector3(0.009, 0.018, 0.012), Vector3(p[0], 0.730 + p[1], 1.630), _dash, n, 0.002)
		_ws._box(Vector3(0.0014, 0.017, 0.0006), Vector3(p[0], 0.730 + p[1], 1.6363), _ws._mat(ORANGE), n, 0.0)

	# Below that a lighter, an ashtray and a hole for a radio, which nobody has bought.
	var stack := _ws._on(n, Vector3(0, 0.605, 1.585))
	stack.rotation.x = 0.16
	_ws._mesh(Shapes.loft([[0.236, 0.160, 0.008, 0.012], [0.244, 0.168, 0.012, 0.006], [0.250, 0.174, 0.014, -0.16]]), _dash, Vector3.ZERO, stack)
	_ws._mesh(Shapes.turned([[0.017, 0.0], [0.018, 0.004], [0.0155, 0.005], [0.0145, 0.002], [0.012, 0.006], [0.0, 0.007]], 22), _ws._mat(Color("55595a"), 0.3), Vector3(-0.090, 0.045, 0.012), stack).rotation.x = PI * 0.5
	_ws._box(Vector3(0.126, 0.034, 0.012), Vector3(0.022, 0.047, 0.013), _ws._mat(Color("3a3f42"), 0.7), stack, 0.004)
	for i in 4:
		_ws._box(Vector3(0.084, 0.0012, 0.001), Vector3(0.022, 0.039 + i * 0.0028, 0.0193), _dark, stack, 0.0)
	_ws._mesh(Shapes.loft([[0.182, 0.052, 0.004, 0.0126], [0.182, 0.052, 0.004, 0.0120]]), _ws._mat(Color("0a0b0b")), Vector3(0, -0.025, 0), stack)
	_ws._frame(Vector2(0.182, 0.052), Vector3(0, -0.025, 0.012), PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.001, 0.003), Vector2(0.003, 0.003), Vector2(0.004, 0.0)]), _dark, stack)

	# The glovebox: a gap round its lid, a lock and a handle.
	var box := _ws._on(n, Vector3(0.420, 0.645, 1.5535))
	box.rotation.x = 0.142
	_ws._mesh(Shapes.loft([[0.470, 0.160, 0.008, 0.001], [0.470, 0.160, 0.008, 0.0]]), _dark, Vector3.ZERO, box)
	_ws._mesh(Shapes.loft([[0.456, 0.146, 0.008, 0.008], [0.464, 0.154, 0.010, 0.004], [0.464, 0.154, 0.010, 0.0]]), _dash, Vector3.ZERO, box)
	_ws._mesh(Shapes.turned([[0.010, 0.0], [0.010, 0.003], [0.0, 0.004]], 18), _ws._mat(Hatchback.CHROME, 0.2), Vector3(-0.115, 0.045, 0.008), box).rotation.x = PI * 0.5
	_ws._box(Vector3(0.086, 0.030, 0.010), Vector3(-0.050, 0.045, 0.010), _dark, box, 0.003)
	# Below the vent by the driver: the grille of a speaker, and a tray for coins.
	for i in 7:
		_ws._box(Vector3(0.080, 0.002, 0.003), Vector3(-0.590, 0.680 - i * 0.008, 1.557 - i * 0.0012), _dark, n, 0.0)
	_ws._box(Vector3(0.120, 0.032, 0.010), Vector3(-0.575, 0.590, 1.5425), _dash, n, 0.003)


func _build_wheel(n: Node3D) -> void:
	var column := _ws._on(n, Vector3(DRIVER, 0.862, 1.705))
	column.rotation.x = -0.45  # Y is along the rim, and Z towards the driver.
	_ws._mesh(Shapes.loft([[0.098, 0.088, 0.020, -0.050], [0.106, 0.098, 0.024, -0.070], [0.112, 0.120, 0.026, -0.215]]), _dark, Vector3(0, -0.012, 0), column)
	# The lock for the key is on the right.
	var lock := Vector3(0.066, -0.040, -0.100)
	_ws._cylinder(0.017, 0.030, lock, _dark, column, 0.015, 18).rotation.z = -PI * 0.5
	_ws._cylinder(0.011, 0.004, lock + Vector3(0.016, 0, 0), _ws._mat(Hatchback.CHROME, 0.2), column, -1.0, 16).rotation.z = -PI * 0.5
	# The rim, with thumb rests over the spokes.
	var ring: Array[PackedVector3Array] = []
	for i in 65:
		var a := i * TAU / 64.0
		var rest := 0.0035 * (exp(-pow((sin(a) - 0.10) / 0.16, 2.0)))
		var row := PackedVector3Array()
		for j in 13:
			var b := j * TAU / 12.0
			var r := 0.1665 + cos(b) * (0.0135 + (rest if cos(b) < 0.0 else 0.0))
			row.append(Vector3(cos(a) * r, sin(a) * r, sin(b) * 0.0145))
		ring.append(row)
	# Outwards is away from the middle of the bar, not of the wheel, and most of a ring faces that way too.
	_ws._mesh(Hatchback.skin(ring, Vector3.ZERO, 0.5), _dash, Vector3.ZERO, column)
	for s: float in [-1.0, 1.0]:
		var spoke: Array[PackedVector3Array] = []
		for q: Array in [[0.070, 0.000, 0.060, -0.018], [0.115, -0.010, 0.056, -0.010], [0.160, -0.020, 0.066, -0.002]]:
			spoke.append(PackedVector3Array([Vector3(s * q[0], q[1] - q[2], q[3] - 0.008), Vector3(s * q[0], q[1] - q[2] + 0.006, q[3]), Vector3(s * q[0], q[1] - 0.006, q[3]), Vector3(s * q[0], q[1], q[3] - 0.008)]))
		_ws._mesh(Hatchback.skin(spoke, Vector3(s * 0.11, -0.03, -0.3), 0.6), _dash, Vector3.ZERO, column)
	# The pad, with six sides.
	var pad: Array[PackedVector3Array] = []
	for q: Array in [[1.04, -0.030], [1.03, -0.004], [0.99, 0.006], [0.94, 0.010]]:
		var row := PackedVector3Array()
		for p: Vector2 in [Vector2(-0.050, 0.050), Vector2(0.050, 0.050), Vector2(0.104, -0.016), Vector2(0.092, -0.060), Vector2(-0.092, -0.060), Vector2(-0.104, -0.016)]:
			row.append(Vector3(p.x * q[0], p.y * q[0], q[1]))
		pad.append(row)
	_ws._mesh(Hatchback.band(pad, Vector3(0, 0, -0.03), 0.6), _dash, Vector3.ZERO, column)
	var top := pad[-1]
	_ws._mesh(Hatchback.skin([PackedVector3Array([top[0], top[1]]), PackedVector3Array([top[5], top[2]]), PackedVector3Array([top[4], top[3]])], Vector3(0, 0, -1)), _dash, Vector3.ZERO, column)
	_facing(Vector2(0.050, 0.0108), Vector3(0, -0.012, 0.0106), Hatchback.LOGO, column)
	# The stalks.
	for s: float in [-1.0, 1.0]:
		var stalk := _ws._on(column, Vector3(s * 0.050, 0.020, -0.085))
		stalk.rotation.z = s * 0.12
		_ws._mesh(Shapes.loft([[0.020, 0.012, 0.005, 0.0], [0.024, 0.015, 0.006, 0.05], [0.026, 0.017, 0.007, 0.120], [0.022, 0.013, 0.006, 0.126]]), _dark, Vector3.ZERO, stalk).rotation = Vector3(0, s * PI * 0.5, 0)
		_facing(Vector2(0.066, 0.0152), Vector3(s * 0.082, 0, 0.0132), Hatchback.LEFT_STALK if s < 0.0 else Hatchback.RIGHT_STALK, stalk)


func _build_console(n: Node3D) -> void:
	_ws._mesh(Shapes.loft([[0.170, 0.110, 0.020, 0.15], [0.180, 0.120, 0.024, 0.10], [0.200, 0.130, 0.024, -0.24]]), _dash, Vector3(0, 0.385, 1.700), n)
	# The gear lever, with a boot.
	var foot := Vector3(0, 0.448, 1.735)
	_ws._mesh(Shapes.turned([[0.050, 0.0], [0.050, 0.006], [0.043, 0.010], [0.045, 0.016], [0.036, 0.022], [0.038, 0.028], [0.028, 0.036], [0.029, 0.042], [0.018, 0.056], [0.010, 0.066]], 24), _vinyl, foot, n)
	var knob := foot + Vector3(0, 0.178, 0.022)
	_ws._rod(foot + Vector3(0, 0.05, 0.005), knob, 0.0075, _dark, n)
	_ws._mesh(Shapes.turned([[0.013, -0.040], [0.017, -0.022], [0.024, 0.0], [0.0245, 0.012], [0.021, 0.021], [0.013, 0.0245], [0.0, 0.0255]], 24), _vinyl, knob, n)
	_ws._sticker(Vector2(0.022, 0.022), knob + Vector3(0, 0.0262, 0), _sheet, Hatchback.GEARS, n, Hatchback.SHEET)
	# The handbrake is on.
	_ws._mesh(Shapes.loft([[0.105, 0.075, 0.018, 0.26], [0.115, 0.085, 0.020, 0.22], [0.115, 0.085, 0.020, -0.20]]), _dark, Vector3(0, 0.375, 2.100), n)
	var pivot := Vector3(0, 0.405, 2.150)
	var end := pivot + Vector3(0, 0.125, -0.285)
	_ws._rod(pivot, end, 0.011, _dark, n)
	_ws._mesh(Shapes.rounded_bar(pivot.lerp(end, 0.55), end, 0.0155, 14), _vinyl, Vector3.ZERO, n)
	_ws._cylinder(0.007, 0.012, end + Vector3(0, 0.003, -0.007), _dash, n, -1.0, 12).rotation.x = 1.16
	# The visors.
	for s: float in [-1.0, 1.0]:
		var visor := _ws._box(Vector3(0.400, 0.014, 0.150), Vector3(s * 0.285, 1.312, 1.955), _ws._mat(LINING, 0.9), n, 0.006)
		visor.rotation.x = -0.13


## Part of the sheet, facing the driver.
func _facing(size: Vector2, where: Vector3, cut: Rect2, parent: Node3D) -> void:
	_ws._facing(size, where, _sheet, cut, Hatchback.SHEET, parent)


# --- the lettering ---

## Draws the instruments and the switches on the sheet. `put` writes centred on a place.
static func draw(c: Control, put: Callable) -> void:
	var line := func(a: Vector2, b: Vector2, wide: float, col := ORANGE) -> void:
		c.draw_line(a, b, col, wide, true)
	var o := Hatchback.CLUSTER.position
	c.draw_rect(Hatchback.CLUSTER, Color("121414"))
	# The speedometer: from straight left, clockwise to straight down.
	var hub := o + Vector2(165, 150)
	for v in range(0, 221, 5):
		var a := PI + v / 220.0 * PI * 1.5
		var dir := Vector2.from_angle(a)
		line.call(hub + dir * (104.0 if v % 20 == 0 else 112.0 if v % 10 == 0 else 117.0), hub + dir * 124.0, 4.0 if v % 20 == 0 else 2.0)
		if v % 20 == 0 and v > 0:
			put.call(str(v), hub + dir * 84.0, 18, ORANGE)
	put.call("km/h", o + Vector2(44, 176), 14, ORANGE)
	for counter: Array in [["148 263", 112.0], ["071 6", 190.0]]:
		c.draw_rect(Rect2(hub.x - 38, o.y + counter[1] - 10, 76, 20), Color.BLACK)
		put.call(counter[0], Vector2(hub.x, o.y + counter[1]), 16, Color("c9c7bb"))
	line.call(hub, hub + Vector2(-120, 0), 5.0)
	c.draw_circle(hub, 17, Color("0a0b0b"))
	line.call(o + Vector2(312, 6), o + Vector2(312, 294), 2.0, Color("2c3031"))
	# Fuel and water. The needles lie down, as the ignition is off.
	for gauge: Array in [[490.0, "E", "F", 0.0], [690.0, "C", "H", 1.0]]:
		var pin: Vector2 = o + Vector2(gauge[0], 152)
		c.draw_arc(pin, 124, PI, PI + 1.08, 24, ORANGE, 3.0, true)
		for i in 5:
			var dir := Vector2.from_angle(PI + i * 0.27)
			line.call(pin + dir * 110.0, pin + dir * 124.0, 3.0)
		c.draw_arc(pin, 115, PI + gauge[3] * 0.94, PI + gauge[3] * 0.94 + 0.13, 6, Color("b03a2c"), 14.0)
		put.call(gauge[1], pin + Vector2(-142, 0), 18, ORANGE)
		put.call(gauge[2], pin + Vector2(-68, -122), 18, ORANGE)
		line.call(pin + Vector2(24, 0), pin + Vector2(-112, 0), 5.0)
		c.draw_circle(pin, 15, Color("0a0b0b"))
	var pump := o + Vector2(428, 112)
	c.draw_rect(Rect2(pump - Vector2(6, 9), Vector2(11, 18)), ORANGE, false, 2.0)
	line.call(pump + Vector2(6, 2), pump + Vector2(11, 5), 2.0)
	line.call(pump + Vector2(11, 5), pump + Vector2(10, -8), 2.0)
	var water := o + Vector2(630, 112)
	line.call(water + Vector2(0, -10), water + Vector2(0, 4), 3.0)
	line.call(water + Vector2(-9, 8), water + Vector2(9, 8), 2.0)
	# The arrows and the warning lamps are out.
	for s: float in [-1.0, 1.0]:
		var tip := o + Vector2(275 if s < 0.0 else 525, 28)
		c.draw_colored_polygon(PackedVector2Array([tip + Vector2(s * 12, 0), tip + Vector2(0, -9), tip + Vector2(0, -4), tip + Vector2(-s * 12, -4), tip + Vector2(-s * 12, 4), tip + Vector2(0, 4), tip + Vector2(0, 9)]), Color("24392b"))
	for i in 6:
		c.draw_rect(Rect2(o + Vector2(388 + i * 50, 220), Vector2(42, 28)), Color("231917"))
	c.draw_rect(Rect2(o + Vector2(399, 228), Vector2(20, 13)), Color("8a6530"), false, 2.0)
	c.draw_circle(o + Vector2(26, 262), 7, Color("060707"))

	# The heater.
	o = Hatchback.HEATER.position
	c.draw_rect(Hatchback.HEATER, Color("16181a"))
	for y: float in [33.0, 105.0]:
		line.call(o + Vector2(36, y), o + Vector2(300, y), 7.0, Color("050606"))
		line.call(o + Vector2(340, y), o + Vector2(496, y), 7.0, Color("050606"))
	line.call(o + Vector2(44, 80), o + Vector2(168, 80), 8.0, Color("35569c"))
	line.call(o + Vector2(168, 80), o + Vector2(292, 80), 8.0, Color("b0402f"))
	for i in 5:
		# A seat with the air on your face, on your feet, or on the glass.
		var p := o + Vector2(52 + i * 58, 57)
		if i < 4:
			line.call(p + Vector2(4, -8), p + Vector2(4, 6), 2.5)
			line.call(p + Vector2(4, 6), p + Vector2(12, 6), 2.5)
		if i in [0, 1]:
			line.call(p + Vector2(-10, -5), p + Vector2(0, -5), 2.0)
		if i in [1, 2, 3]:
			line.call(p + Vector2(-10, 5), p + Vector2(0, 5), 2.0)
		if i in [3, 4]:
			c.draw_arc(p + Vector2(-4, 6), 12, PI * 1.2, PI * 1.8, 8, ORANGE, 2.0, true)
	put.call("OFF", o + Vector2(372, 80), 13, ORANGE)
	for i in 4:
		put.call(str(i + 1), o + Vector2(408 + i * 28, 80), 17, ORANGE)
	line.call(o + Vector2(462, 60), o + Vector2(496, 60), 2.5)
	c.draw_arc(o + Vector2(479, 60), 11, PI, TAU, 10, ORANGE, 2.0, true)

	# The clock is dark without the ignition.
	o = Hatchback.CLOCK.position
	c.draw_rect(Hatchback.CLOCK, Color("2a2e30"))
	put.call("QUARTZ", o + Vector2(137, 22), 13, Color("a8a69a"))
	c.draw_rect(Rect2(o + Vector2(84, 42), Vector2(108, 46)), Color("0a0b0b"))
	c.draw_rect(Rect2(o + Vector2(92, 48), Vector2(92, 34)), Color("3b3a2c"))
	for b: Array in [["HOUR", 48.0, 50.0], ["MIN", 48.0, 76.0], ["RESET", 228.0, 76.0]]:
		put.call(b[0], o + Vector2(b[1], b[2]), 11, Color("a8a69a"))
		c.draw_rect(Rect2(o + Vector2(b[1] - 8, b[2] + 6), Vector2(16, 5)), Color("121414"))

	# The stalks: lamps on the left, wipers on the right.
	o = Hatchback.LEFT_STALK.position
	c.draw_rect(Hatchback.LEFT_STALK, Color("1d1f20"))
	c.draw_arc(o + Vector2(36, 26), 8, 0, TAU, 14, ORANGE, 2.0, true)
	line.call(o + Vector2(18, 50), o + Vector2(56, 50), 3.0)
	line.call(o + Vector2(76, 0), o + Vector2(76, 60), 2.0, Color.BLACK)
	put.call("OFF", o + Vector2(108, 48), 14, ORANGE)
	for x: float in [98.0, 126.0]:
		c.draw_arc(o + Vector2(x, 18), 8, -PI * 0.5, PI * 0.5, 8, ORANGE, 2.0, true)
		for i in 3:
			line.call(o + Vector2(x - 12, 12 + i * 6), o + Vector2(x - 2, 12 + i * 6), 1.5)
	for s: float in [-1.0, 1.0]:
		line.call(o + Vector2(188, 30), o + Vector2(188 + s * 20, 30), 3.0)
		line.call(o + Vector2(188 + s * 20, 30), o + Vector2(188 + s * 11, 23), 3.0)
		line.call(o + Vector2(188 + s * 20, 30), o + Vector2(188 + s * 11, 37), 3.0)
	o = Hatchback.RIGHT_STALK.position
	c.draw_rect(Hatchback.RIGHT_STALK, Color("1d1f20"))
	for i in 4:
		line.call(o + Vector2(24, 24 + i * 4), o + Vector2(66, 9 + i * 14), 2.0)
		put.call(["OFF", "INT", "I", "II"][i], o + Vector2(90, 9 + i * 14), 13, ORANGE)
	for x: float in [160.0, 220.0]:
		c.draw_arc(o + Vector2(x, 42), 24, PI * 1.25, PI * 1.75, 10, ORANGE, 2.5, true)
		line.call(o + Vector2(x, 42), o + Vector2(x - 8, 20), 2.5)

	# Beside the switches: the wiper at the back, the fog lamp and the heated window; and the hazard lights.
	o = Hatchback.LEFT_PANEL.position
	c.draw_rect(Hatchback.LEFT_PANEL, Color("1d1f20"))
	put.call("ON", o + Vector2(108, 14), 13, ORANGE)
	put.call("OFF", o + Vector2(108, 82), 13, ORANGE)
	c.draw_arc(o + Vector2(108, 60), 14, PI * 1.25, PI * 1.75, 8, ORANGE, 2.0, true)
	for i in 2:
		var p := o + Vector2(106, 144 + i * 68)
		c.draw_arc(p, 8, -PI * 0.5, PI * 0.5, 8, ORANGE, 2.0, true)
		for k in 3:
			line.call(p + Vector2(-14, -6 + k * 6), p + Vector2(-3, -6 + k * 6), 1.5)
	o = Hatchback.RIGHT_PANEL.position
	c.draw_rect(Hatchback.RIGHT_PANEL, Color("1d1f20"))
	c.draw_rect(Rect2(o + Vector2(24, 86), Vector2(82, 62)), Color("282b2d"))
	c.draw_polyline(PackedVector2Array([o + Vector2(65, 98), o + Vector2(83, 132), o + Vector2(47, 132), o + Vector2(65, 98)]), Color("c5532f"), 3.0, true)

	o = Hatchback.GEARS.position
	c.draw_rect(Hatchback.GEARS, VINYL)
	for i in 3:
		line.call(o + Vector2(20 + i * 20, 26), o + Vector2(20 + i * 20, 54), 2.0, Color("b5b3a8"))
		put.call(["1", "3", "5"][i], o + Vector2(20 + i * 20, 15), 14, Color("b5b3a8"))
		put.call(["2", "4", "R"][i], o + Vector2(20 + i * 20, 65), 14, Color("b5b3a8"))
	line.call(o + Vector2(20, 40), o + Vector2(60, 40), 2.0, Color("b5b3a8"))
