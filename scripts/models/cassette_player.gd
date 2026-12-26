class_name CassettePlayer
extends RefCounted
## A cheap portable cassette player of 1994 with the headphones it came with, after real ones:
## reference/props/cassette_player/README.md has their measures, what everything on them is for, and pictures of
## this model. The player lies on its back, on its belt clip, with the headphones plugged in beside it.

const HALF := Vector2(0.0435, 0.05575)  ## Half the width and the height of the player, as you hold it up.
const LYING := 0.006    ## How high the belt clip lifts the body.
const DEEP := 0.030     ## From the back of the body to its front.
const SEAM := 0.0218    ## Where the lid meets the rest.
const BODY := Color("26272b")
const INK := Color("c9c8c0")
const GOLD := Color("c98f2c")

const PX := 10.0        ## Pixels to a millimetre on the sheet of lettering.
const SHEET := Vector2i(870, 1370)  ## The lid, and below it what is printed on the ends and the back.
const TOP_END := Rect2(0, 1125, 600, 70)
const LOW_END := Rect2(0, 1205, 600, 70)
const BACK := Rect2(0, 1285, 520, 80)
const LENS := Vector2(22.5, 16.0)   ## Half the window, in millimetres.
const LENS_SHEET := Vector2i(675, 480)

const EAR := 0.029      ## The radius of a foam pad, which is what the headphones rest on.
const EAR_Z := 0.055    ## How far towards you the pads are, from the middle of the headphones.
const FLARE := 0.42     ## How far each pad is turned from facing the other, in radians.

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var player := _ws._on(n, Vector3(-0.072, 0, 0.010), 0.16)
	build_player(player)
	var phones := _ws._on(n, Vector3(0.092, 0, -0.012), -0.20)
	_build_headphones(phones)
	_build_cord(n, player.transform, phones.transform)


## Only the player, without the headphones.
func build_player(n: Node3D) -> void:
	var sheet := _ws._drawn(SHEET, _draw_sheet)
	sheet.roughness = 0.55
	_ws._quad(HALF * 2.0 + Vector2(0.030, 0.030), Vector3(0, 0.0006, 0), _ws._blob, n).rotation.x = -PI * 0.5
	var body := _ws._on(n, Vector3(0, LYING, 0))
	_build_case(body)
	_build_lid(body, sheet)
	_build_keys(body)
	_build_ends(body, sheet)
	_build_back(body, sheet)


## From millimetres on the front, from its top left corner, to a place on the model.
static func _spot(x: float, y: float, high: float) -> Vector3:
	return Vector3(x * 0.001 - HALF.x, high, y * 0.001 - HALF.y)


## The outline of the player: small corners by the hinge on the left, and large ones on the right, where the side is bowed.
static func _outline(inset: float, high: float) -> PackedVector3Array:
	var pts := PackedVector3Array()
	var left := -HALF.x + inset * 0.35
	var right := HALF.x - 0.0016 - inset
	var h := HALF.y - inset
	for q in 4:
		var r := Vector2(0.013, 0.019) if q in [0, 3] else Vector2(0.0045, 0.0045)
		var c := Vector2(right - r.x if q in [0, 3] else left + r.x, h - r.y if q < 2 else r.y - h)
		for i in 9:
			var p := c + Vector2.from_angle((q + i / 8.0) * PI * 0.5) * r
			if p.x > 0.0:
				p.x += 0.0016 * (1.0 - pow(p.y / HALF.y, 2.0)) * smoothstep(0.0, right, p.x)
			pts.append(Vector3(p.x, high, p.y))
	return pts


func _build_case(n: Node3D) -> void:
	var rings: Array[PackedVector3Array] = []
	for s: Array in [[0.0040, 0.0], [0.0012, 0.0016], [0.0, 0.0050], [0.0, SEAM - 0.0003], [0.0006, SEAM - 0.0003], [0.0006, SEAM + 0.0003],
		[0.0, SEAM + 0.0003], [0.0, 0.0248], [0.0008, 0.0268], [0.0042, DEEP - 0.0003], [0.0050, DEEP]]:
		rings.append(_outline(s[0], s[1]))
	# The seam between them is dark.
	var tints: Array[Color] = []
	for i in rings.size():
		tints.append(Color("08090a") if i in [3, 4, 5] else BODY)
	_ws._mesh(Shapes.hull(rings, [3, 4, 5, 6], tints), _ws._mat(Color.WHITE, 0.55), Vector3.ZERO, n)
	# Grooves along the hinge.
	for i in 4:
		_ws._box(Vector3(0.0006, 0.0011, 0.098), Vector3(-HALF.x - 0.00005, 0.0052 + i * 0.0040, 0), _ws._mat(Color("0f1012")), n, 0.0)


func _build_lid(n: Node3D, sheet: Material) -> void:
	# What is printed on the lid, right on top of it.
	var ring := _outline(0.0050, DEEP + 0.00006)
	var points := PackedVector3Array()
	var uvs := PackedVector2Array()
	for i in ring.size():
		for v: Vector3 in [Vector3(0, ring[0].y, 0), ring[i], ring[(i + 1) % ring.size()]]:
			points.append(v)
			uvs.append(Vector2(v.x + HALF.x, v.z + HALF.y) * 1000.0 * PX / Vector2(SHEET))
	var normals := PackedVector3Array()
	normals.resize(points.size())
	normals.fill(Vector3.UP)
	var face := []
	face.resize(Mesh.ARRAY_MAX)
	face[Mesh.ARRAY_VERTEX] = points
	face[Mesh.ARRAY_NORMAL] = normals
	face[Mesh.ARRAY_TEX_UV] = uvs
	_ws._mesh(face, sheet, Vector3.ZERO, n)

	# The window: a rim, and a smoked lens that shows a little of the tape.
	var window := _ws._on(n, _spot(43.6, 37.0, DEEP), deg_to_rad(-15.0))
	var oval := func(grow: float, high: float) -> PackedVector3Array:
		var pts := PackedVector3Array()
		for i in 40:
			var p := Vector2.from_angle(i * TAU / 40.0) * (LENS + Vector2(grow, grow)) * 0.001
			pts.append(Vector3(p.x, high, p.y))
		return pts
	var rim: Array[PackedVector3Array] = [oval.call(1.5, 0.0), oval.call(1.2, 0.0004), oval.call(0.4, 0.0004)]
	_ws._mesh(Shapes.hull(rim, [1]), _ws._mat(Color("17181a"), 0.45), Vector3.ZERO, window)
	var smoke := _ws._drawn(LENS_SHEET, _draw_lens)
	smoke.roughness = 0.16
	var bulge := func(p: Vector2) -> Vector3:
		var q := p * 2.0 - Vector2.ONE
		return Vector3(q.x * LENS.x * 0.001, 0.0005 + 0.0007 * (1.0 - q.length_squared()), q.y * LENS.y * 0.001)
	_ws._mesh(Shapes.printed(bulge, Vector2i(14, 14), Rect2(0, 0, 1, 1), true), smoke, Vector3.ZERO, window)

	# The switch for more bass, which is off.
	var at := _spot(18.3, 82.0, DEEP)
	_ws._box(Vector3(0.0118, 0.0006, 0.0092), at + Vector3(0, 0.0002, 0), _ws._mat(Color("0c0d0e")), n, 0.0)
	_ws._box(Vector3(0.0108, 0.0018, 0.0064), at + Vector3(0, 0.0007, 0.0009), _ws._mat(Color("1b1c1f"), 0.4), n, 0.0006)
	_ws._box(Vector3(0.0100, 0.0007, 0.0009), at + Vector3(0, 0.0018, 0.0009), _ws._mat(Color("303237"), 0.4), n, 0.0002)


## PLAY is the long one next to the lid. Under it are the two for winding, and stop is by itself, nearer the top.
func _build_keys(n: Node3D) -> void:
	var key := _ws._mat(Color("1a1b1d"), 0.42)
	var x := HALF.x
	_ws._box(Vector3(0.0050, 0.0190, 0.0320), Vector3(x - 0.0021, 0.0115, -0.0021), _ws._mat(Color("121315")), n, 0.0012)
	for k: Array in [[-0.0021, 0.0162, 0.0286, 0.0070, 0.0037], [-0.0094, 0.0073, 0.0132, 0.0078, 0.0030], [0.0052, 0.0073, 0.0142, 0.0078, 0.0030], [-0.0252, 0.0100, 0.0092, 0.0074, 0.0026]]:
		_ws._box(Vector3(0.0070, k[3], k[2]), Vector3(x - 0.0035 + k[4], k[1], k[0]), key, n, 0.0013)
	# What each does is moulded into it.
	var mark := func(y: float, z: float, out: float, points: Array) -> void:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		st.set_normal(Vector3.RIGHT)
		for p: Vector2 in points:
			st.add_vertex(Vector3(x + out + 0.00008, y + p.y * 0.001, z + p.x * 0.001))
		_ws._mesh(st.commit_to_arrays(), _ws._mat(Color("4b4d52"), 0.5), Vector3.ZERO, n)
	var arrow := func(at: float, way: float) -> Array:
		var a := [Vector2(at - way * 0.9, 1.1), Vector2(at - way * 0.9, -1.1), Vector2(at + way * 0.9, 0.0)]
		if way < 0.0:
			a.reverse()
		return a
	mark.call(0.0162, -0.0021, 0.0037, arrow.call(0.0, 1.0))
	mark.call(0.0073, -0.0094, 0.0030, arrow.call(-0.9, -1.0) + arrow.call(0.9, -1.0))
	mark.call(0.0073, 0.0052, 0.0030, arrow.call(-0.9, 1.0) + arrow.call(0.9, 1.0))
	_ws._box(Vector3(0.0002, 0.0018, 0.0018), Vector3(x + 0.0026, 0.0100, -0.0252), _ws._mat(Color("4b4d52"), 0.5), n, 0.0)


func _build_ends(n: Node3D, sheet: Material) -> void:
	var dark := _ws._mat(Color("0c0d0e"))
	var knob := _ws._mat(Color("3a3c41"), 0.45)
	# The end with the controls. Its lettering is the right way up when you look down at it with the lid towards you.
	var top := _ws._on(n, Vector3(0, 0, -HALF.y))
	top.rotation.x = PI
	_ws._facing(Vector2(0.060, 0.0070), Vector3(-0.0025, -0.0172, 0.00008), sheet, TOP_END, SHEET, top)
	_socket(Vector3(-0.0325, -0.0105, 0), _ws._mat(Color("2f8f56"), 0.4), top)
	for s: Array in [[-0.0170, -0.0018], [0.0200, -0.0012]]:  # the limiter, and the kind of tape
		_ws._box(Vector3(0.0072, 0.0038, 0.0004), Vector3(s[0], -0.0098, 0.0001), dark, top, 0.0)
		_ws._box(Vector3(0.0028, 0.0032, 0.0016), Vector3(s[0] + s[1], -0.0098, 0.0006), knob, top, 0.0004)
	# The volume is a wheel, and only its edge comes out.
	_ws._box(Vector3(0.0110, 0.0046, 0.0004), Vector3(0.0025, -0.0098, 0.0001), dark, top, 0.0)
	_ws._cylinder(0.0080, 0.0034, Vector3(0.0025, -0.0098, -0.0062), knob, top, -1.0, 40)
	for i in 9:
		var a := (i - 4) * 0.13
		_ws._box(Vector3(0.0003, 0.0034, 0.0004), Vector3(0.0025 + sin(a) * 0.0080, -0.0098, cos(a) * 0.0080 - 0.0062), dark, top, 0.0).rotation.y = a

	# The other end: the socket for a mains adaptor, and a hollow for the finger that opens the lid.
	var low := _ws._on(n, Vector3(0, 0, HALF.y))
	_ws._facing(Vector2(0.060, 0.0070), Vector3(-0.0025, 0.0125, 0.00008), sheet, LOW_END, SHEET, low)
	_socket(Vector3(-0.0330, 0.0125, 0), _ws._mat(Color("8b7a45"), 0.35), low)
	_ws._mesh(Shapes.loft([[0.0170, 0.0046, 0.0022, 0.0003], [0.0176, 0.0052, 0.0025, 0.0]], true, false), _ws._mat(Color("101113"), 0.6), Vector3(0.0165, SEAM - 0.0022, 0), low)


## A round hole with a ring in it.
func _socket(at: Vector3, ring: Material, n: Node3D) -> void:
	_ws._turned([[0.0040, 0.0], [0.0038, 0.0005], [0.0031, 0.0006]], at, _ws._mat(Color("1a1b1d"), 0.4), n, 24)
	_ws._turned([[0.0031, 0.0004], [0.0031, 0.0008], [0.0020, 0.0008], [0.0019, 0.0004]], at, ring, n, 24)
	_ws._turned([[0.0020, 0.0005], [0.0, 0.0005]], at, _ws._mat(Color("060607")), n, 24)


## You only see this when it is turned over.
func _build_back(n: Node3D, sheet: Material) -> void:
	var clip := _ws._mat(Color("202125"), 0.5)
	var gap := _ws._mat(Color("0f1012"))
	# The lid over the batteries, by the hinge.
	for b: Array in [[Vector3(0.0004, 0.0004, 0.0580), _spot(21.5, 39.0, 0)], [Vector3(0.0180, 0.0004, 0.0004), _spot(12.5, 10.0, 0)], [Vector3(0.0180, 0.0004, 0.0004), _spot(12.5, 68.0, 0)]]:
		_ws._box(b[0], b[1], gap, n, 0.0)
	# The belt clip on its two rails.
	var mid := _spot(46.0, 52.5, 0)
	for x in [-0.0170, 0.0170]:
		_ws._box(Vector3(0.0050, 0.0034, 0.0180), Vector3(mid.x + x, -0.0008, -0.0268), clip, n, 0.0008)
	_ws._box(Vector3(0.0290, 0.0040, 0.0200), Vector3(mid.x, -0.0018, -0.0275), clip, n, 0.0008)
	_ws._box(Vector3(0.0300, 0.0022, 0.0710), Vector3(mid.x, -0.0049, mid.z), clip, n, 0.0009)
	_ws._box(Vector3(0.0140, 0.0004, 0.0240), Vector3(mid.x, -0.0060, -0.0230), gap, n, 0.0)
	_ws._box(Vector3(0.0126, 0.0006, 0.0226), Vector3(mid.x, -0.0060, -0.0230), clip, n, 0.0)
	_ws._cylinder(0.0014, 0.0004, _spot(30.0, 97.0, 0), gap, n, -1.0, 12)
	var under := _ws._on(n, Vector3.ZERO)
	under.rotation = Vector3(PI * 0.5, 0, 0)
	_ws._facing(Vector2(0.0390, 0.0060), Vector3(-0.0300, 0.0330, 0.00010), sheet, BACK, SHEET, under)
	under.get_child(0).rotation.z = PI * 0.5
	_ws._text("ONKAI", Vector3(mid.x, 0.0140, 0.0061), 0.0060, Color("4b4d52"), under).rotation.z = PI


## A band of thin steel between two long arms, each with a cup and its foam pad. They lie on their pads and the top of
## the band.
func _build_headphones(n: Node3D) -> void:
	var black := _ws._mat(Color("18191b"), 0.42)
	var gloss := _ws._mat(Color("0b0b0c"), 0.12)
	var foam := _ws._grained(Color("2a2726"), "speck", 26.0)
	foam.roughness = 1.0
	_ws._quad(Vector2(0.150, 0.110), Vector3(0, 0.0006, 0.052), _ws._blob, n).rotation.x = -PI * 0.5
	var set := _headset(n)

	# The band, seen as an arch from above. X is across it here, which is up in the room.
	var arch := []
	for i in 13:
		var a := PI * i / 12.0
		arch.append(Vector3(0, -cos(a) * 0.0595, sin(a) * 0.0650 + 0.0200))
	arch.push_front(Vector3(0, -0.0597, 0.0150))
	arch.push_back(Vector3(0, 0.0597, 0.0150))
	var strip := func(_k: float, round: float) -> Vector2:
		var a := round * TAU
		return Vector2(signf(cos(a)) * pow(absf(cos(a)), 0.4) * 0.0027, sin(a) * 0.0004)
	var band := _ws._stand(Vector3.ZERO, Vector3.RIGHT, Vector3.UP, set)
	_ws._mesh(Shapes.swept(arch, 3, 12, strip), _ws._mat(Color("aeb2b4"), 0.22), Vector3.ZERO, band)

	for s: float in [-1.0, 1.0]:
		var out := Vector3(s * cos(FLARE), 0, sin(FLARE))      # away from the ear
		var along := Vector3(-s * sin(FLARE), 0, cos(FLARE))   # to the end where the cord comes out
		var ear := Vector3(s * 0.0118, 0, EAR_Z)
		var cup := _ws._stand(ear, out, along, set)  # Y is out here, and X towards the cord.
		_ws._mesh(Shapes.turned([[0.0, 0.0030], [0.0120, 0.0020], [0.0190, 0.0004], [0.0240, 0.0004], [0.0268, 0.0016], [0.0284, 0.0042], [EAR, 0.0070], [0.0282, 0.0098], [0.0262, 0.0118], [0.0200, 0.0128], [0.0, 0.0128]], 48), foam, Vector3.ZERO, cup)
		# The arm widens into the cup in one piece.
		var side := func(along_it: float, up: float) -> Vector3:
			var p := ear + out * up + along * along_it
			return Vector3(0, p.x, -p.z)
		var path := [Vector3(0, s * 0.0600, 0.0280), Vector3(0, s * 0.0597, 0.0050), Vector3(0, s * 0.0555, -0.0180), side.call(-0.0220, 0.0178), side.call(-0.0080, 0.0185), side.call(0.0080, 0.0183), side.call(0.0235, 0.0150)]
		var shell := func(k: float, round: float) -> Vector2:
			var a := round * TAU
			var wide := lerpf(0.0042, 0.0058, smoothstep(0.0, 0.40, k))
			wide = maxf(wide, 0.0172 * sqrt(maxf(0.0, 1.0 - pow((k - 0.74) / 0.262, 2.0))))
			var thick := lerpf(0.0026, 0.0040, smoothstep(0.35, 0.65, k))
			if k < 0.001 or k > 0.999:
				wide = 0.0002
				thick = 0.0002
			return Vector2(signf(cos(a)) * pow(absf(cos(a)), 0.8) * wide, sin(a) * thick)
		var arm := _ws._stand(Vector3.ZERO, Vector3.RIGHT, Vector3.UP, set)
		_ws._mesh(Shapes.swept(path, 6, 20, shell), black, Vector3.ZERO, arm)
		# A window at the end of the arm, where you see the band, and a long slot that it slides along.
		_ws._box(Vector3(0.0006, 0.0050, 0.0110), Vector3(s * 0.0625, 0, -0.0190), _ws._mat(Color("0a0a0b")), set, 0.0)
		_ws._box(Vector3(0.0006, 0.0038, 0.0098), Vector3(s * 0.0626, 0, -0.0190), _ws._mat(Color("aeb2b4"), 0.22), set, 0.0)

		# A glossy oval on the outside, with the name and a slit.
		var rings: Array[PackedVector3Array] = []
		for r: Array in [[1.0, 0.0], [0.97, 0.0009], [0.80, 0.0015], [0.45, 0.0019]]:
			var ring := PackedVector3Array()
			for i in 32:
				var a := i * TAU / 32.0
				ring.append(Vector3(cos(a) * 0.0165 * r[0], r[1], sin(a) * 0.0108 * r[0]))
			rings.append(ring)
		var cap := _ws._on(cup, Vector3(0.0035, 0.0216, 0))
		_ws._mesh(Shapes.hull(rings), gloss, Vector3.ZERO, cap)
		_ws._box(Vector3(0.0170, 0.0008, 0.0011), Vector3(0.0010, 0.0016, 0.0052), _ws._mat(Color("050506")), cap, 0.0002)
		var name := _ws._text("ONKAI", Vector3(0, 0.0024, -0.0012), 0.0050, Color("d8d8d4"), cap)
		name.rotation = Vector3(-PI * 0.5, 0, 0)


## The headphones tip so that the band comes down to what they lie on.
func _headset(n: Node3D) -> Node3D:
	var set := Node3D.new()
	n.add_child(set)
	var tip := asin((EAR - 0.0032) / (EAR_Z + 0.0850))
	set.rotation.x = -tip
	set.position = Vector3(0, EAR - sin(tip) * EAR_Z, EAR_Z * (1.0 - cos(tip)))
	return set


## A thin cord from each cup, joined in a short tube, and then one to the plug, which is angled. The rest of it
## lies in loose turns inside the band.
func _build_cord(n: Node3D, player: Transform3D, phones: Transform3D) -> void:
	var rubber := _ws._mat(Color("141416"), 0.5)
	var plug := _ws._mat(Color("1c1d1f"), 0.45)
	var on := func(points: Array) -> Array:
		return points.map(func(v: Vector3) -> Vector3: return phones * v)
	var from: Array = on.call([Vector3(-0.0165, 0.0290, 0.0830), Vector3(-0.0270, 0.0160, 0.0935), Vector3(-0.0420, 0.0030, 0.0900), Vector3(-0.0540, 0.0010, 0.0700),
		Vector3(-0.0520, 0.0010, 0.0420), Vector3(-0.0330, 0.0010, 0.0140), Vector3(-0.0060, 0.0014, 0.0050), Vector3(0.0100, 0.0014, 0.0000)])
	var other: Array = on.call([Vector3(0.0165, 0.0290, 0.0830), Vector3(0.0270, 0.0160, 0.0935), Vector3(0.0420, 0.0030, 0.0880), Vector3(0.0520, 0.0010, 0.0640),
		Vector3(0.0460, 0.0010, 0.0350), Vector3(0.0280, 0.0010, 0.0160), Vector3(0.0000, 0.0032, 0.0105), Vector3(-0.0060, 0.0030, 0.0060), Vector3(0.0100, 0.0016, 0.0012)])
	for strand: Array in [from, other]:
		_ws._mesh(Shapes.tube(strand, 0.0009, 8, 6), rubber, Vector3.ZERO, n)
	var joint: Vector3 = phones * Vector3(0.0100, 0.0016, 0.0006)
	var turns := [Vector3(0.0100, 0.0016, 0.0004), Vector3(0.0230, 0.0014, -0.0060)]
	for i in 18:
		var a := 0.35 - i * PI / 6.0
		var r := 0.0310 - 0.0004 * i + 0.0022 * sin(i * 0.8)
		turns.append(Vector3(cos(a) * r - 0.0010 + 0.0004 * i, 0.0014 + minf(i, 12) * 0.00020, sin(a) * r - 0.0300))
	turns.append_array([Vector3(-0.0420, 0.0022, -0.0340), Vector3(-0.0640, 0.0012, -0.0270)])
	var way: Array = on.call(turns)
	_ws._mesh(Shapes.rounded_bar(joint, joint.lerp(way[1], 0.75), 0.0016, 10), rubber, Vector3.ZERO, n)

	# The plug, in the socket for headphones at the top of the player.
	var hole := player * Vector3(-0.0325, LYING + 0.0105, -HALF.y)
	var back := (player.basis * Vector3.FORWARD).normalized()
	var right := (player.basis * Vector3.RIGHT).normalized()
	var bend := hole + back * 0.0095
	_ws._barrel(hole, hole + back * 0.0030, 0.0016, _ws._mat(Color("b9b38f"), 0.2), n, 12)
	_ws._mesh(Shapes.rounded_bar(hole + back * 0.0018, bend + back * 0.0030, 0.0036, 16), plug, Vector3.ZERO, n)
	_ws._mesh(Shapes.rounded_bar(bend, bend + right * 0.0110, 0.0032, 16), plug, Vector3.ZERO, n)
	for i in 5:
		_ws._mesh(Shapes.rounded_bar(bend + right * (0.0110 + i * 0.0021), bend + right * (0.0126 + i * 0.0021), 0.0023 - i * 0.00015, 10), plug, Vector3.ZERO, n)
	_ws._barrel(bend + right * 0.0100, bend + right * 0.0215, 0.0012, rubber, n, 8)
	way.append_array([bend + right * 0.0700 + Vector3(0, 0.0012 - bend.y, 0) + back * 0.0050, bend + right * 0.0440 + Vector3(0, -0.0100, 0) + back * 0.0030, bend + right * 0.0215, bend + right * 0.0190])
	_ws._mesh(Shapes.tube(way, 0.0011, 8, 6), rubber, Vector3.ZERO, n)


# --- what is printed on it ---

## A name in wide letters, with its middle at `x`.
static func _wide(c: Control, font: Font, s: String, x: float, y: float, fs: int, stretch: float, col: Color, slant := 0.0) -> void:
	var w := font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	c.draw_set_transform_matrix(Transform2D(Vector2(stretch, 0), Vector2(-slant, 1), Vector2(x, y)))
	c.draw_string(font, Vector2(-w * 0.5, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)
	c.draw_set_transform_matrix(Transform2D.IDENTITY)


static func _draw_sheet(c: Control) -> void:
	var font := c.get_theme_default_font()
	var bold := FontVariation.new()
	bold.base_font = font
	bold.variation_embolden = 0.9
	c.draw_rect(Rect2(Vector2.ZERO, c.size), BODY)
	_wide(c, bold, "ONKAI", 583, 143, 66, 1.22, Color("d4d4d0"))
	_wide(c, bold, "SUPER BASS", 213, 728, 32, 0.92, GOLD, 0.25)
	for i in 2:
		var y := 797.0 + i * 32.0
		c.draw_circle(Vector2(256, y), 3.5, INK, true, -1.0, true)
		c.draw_string(font, Vector2(266, y + 9), ["ON", "OFF"][i], HORIZONTAL_ALIGNMENT_LEFT, -1, 25, INK)
	_wide(c, bold, "STROLLER", 583, 894, 62, 0.98, Color("cfcbb8"))
	c.draw_string(font, Vector2(560, 937), "KS-20", HORIZONTAL_ALIGNMENT_LEFT, -1, 30, INK)
	c.draw_string(font, Vector2(650, 937), "STEREO", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, INK)

	# The ends. x counts from 325 pixels left of the middle of the player.
	var small := func(s: String, x: float, y: float, fs := 21) -> void:
		var w := font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		c.draw_string(font, Vector2(x - w * 0.5, y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, INK)
	var t := TOP_END.position
	c.draw_arc(t + Vector2(22, 34), 13, PI, TAU, 16, INK, 3.0, true)  # headphones
	for x in [9, 35]:
		c.draw_rect(Rect2(t + Vector2(x - 4, 34), Vector2(8, 14)), INK)
	small.call("OFF 1 2", t.x + 155, t.y + 26)
	small.call("LIMITER", t.x + 155, t.y + 54)
	c.draw_colored_polygon(PackedVector2Array([t + Vector2(310, 24), t + Vector2(390, 10), t + Vector2(390, 24)]), INK)
	small.call("VOLUME", t.x + 350, t.y + 54)
	small.call("NORM  CrO₂/", t.x + 525, t.y + 26)
	small.call("METAL", t.x + 555, t.y + 54)
	var l := LOW_END.position
	small.call("DC IN 3V", l.x + 125, l.y + 42, 24)
	var x := l.x + 200
	for sign: String in ["-", "+"]:
		c.draw_arc(Vector2(x, l.y + 34), 10, 0, TAU, 20, INK, 2.0, true)
		c.draw_line(Vector2(x - 5, l.y + 34), Vector2(x + 5, l.y + 34), INK, 2.0)
		if sign == "+":
			c.draw_line(Vector2(x, l.y + 29), Vector2(x, l.y + 39), INK, 2.0)
		x += 38
	small.call("OPEN", l.x + 400, l.y + 30, 24)
	var faint := Color("55575d")
	c.draw_string(font, BACK.position + Vector2(4, 30), "ONKAI  CASSETTE PLAYER  KS-20", HORIZONTAL_ALIGNMENT_LEFT, -1, 27, faint)
	c.draw_string(font, BACK.position + Vector2(4, 66), "DC 3V  R6 (AA) x 2   MADE IN MALAYSIA", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, faint)


## Smoked grey, with a clear part below the middle, where you see the tape in it.
static func _draw_lens(c: Control) -> void:
	var font := c.get_theme_default_font()
	var mm := c.size.x / (LENS.x * 2.0)
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color("4a4b4f"))
	_wide(c, font, "ANTI-ROLLING MECHANISM", c.size.x * 0.5, c.size.y * 0.44, 34, 1.0, Color("a9aaad"))
	var clear := PackedVector2Array([Vector2(-14.5, 3.0), Vector2(14.5, 3.0)])
	for i in 15:
		var a := lerpf(0.12, PI - 0.12, i / 14.0)
		clear.append(Vector2(cos(a) * 14.5, 3.0 + sin(a) * 8.0))
	var at := func(p: Vector2) -> Vector2: return c.size * 0.5 + p * mm
	var shown := PackedVector2Array()
	for p in clear:
		shown.append(at.call(p))
	c.draw_colored_polygon(shown, Color("0d0d0e"))
	# The reel: brown tape round a white hub with teeth.
	var part := func(r: float, col: Color) -> void:
		var piece := PackedVector2Array()
		var from := asin(4.0 / r)  # only what is below the upper edge
		for i in 33:
			piece.append(at.call(Vector2(-1.0, -1.0) + Vector2.from_angle(lerpf(from, PI - from, i / 32.0)) * r))
		c.draw_colored_polygon(piece, col)
	part.call(10.8, Color("2a1b14"))
	part.call(6.6, Color("77766e"))
	part.call(4.9, Color("111112"))
