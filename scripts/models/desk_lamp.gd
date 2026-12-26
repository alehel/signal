class_name DeskLamp
extends RefCounted
## A Norwegian architect's lamp in grey-beige enamel: two sprung arms on a round iron foot, and a stepped
## shade with slots in its neck. It is full size, but folded, so that the shade hangs low over the desk. Its
## flex goes off behind the desk. The foot stands at the origin.
## reference/props/desk_lamp/README.md has its measures, how it works, and pictures of this model.

const MOUTH := Vector3(0.265, 0.455, 0.230)  ## The middle of the mouth of the shade. The light in station.gd shines from there.
const TILT := deg_to_rad(38.0)  ## How far the shade leans, so that it shines away from the foot.
const LOWER := 0.440            ## The arms, between their joints.
const UPPER := 0.470
const STEM := 0.106             ## How far up the shade its stem is, and how far out the joint at the end of that.
const REACH := 0.0775

## The joints, seen from the side, with the shade to the right. Each arm has two bars, and the frames at their
## ends keep them parallel. ANKLE is where the back bar of the lower arm turns. The rest are from there, or
## from the same bar's upper end.
const ANKLE := Vector3(0.0, 0.094, 0.0)
const FRONT := Vector3(0.031, -0.018, 0.0)  ## The front bars of the lower arm, and the lower bar of the upper one.
const HORN := Vector3(0.034, 0.052, 0.0)    ## Where the lower springs hang.
const TOP := Vector3(0.031, 0.023, 0.0)     ## The upper bar of the upper arm, with the upper springs.
const WRIST := Vector3(0.039, -0.017, 0.0)  ## From the end of that bar to the joint of the shade.

const ENAMEL := Color("b6ad97")
const SHEET := Vector2i(200, 1260)  ## The mark, and at the right edge the windings of a spring.
const TURNS := 180  ## A third of them are on the long part of the spring, and the rest on its ends.

var glows := {}  ## What shines, with its colour when the lamp is off.

var _ws: Workshop
var _enamel: Material
var _steel: Material
var _sheet: Material


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	_enamel = _ws._mat(ENAMEL, 0.35)
	_steel = _ws._mat(Color("a4a6a6"), 0.25)
	_sheet = _ws._drawn(SHEET, _draw_sheet)
	_sheet.roughness = 0.35
	_build_foot(n)

	# All that moves lies in one upright plane, which turns on the foot: x is out towards the shade, z to the side.
	var side := Node3D.new()
	n.add_child(side)
	side.rotation.y = -atan2(MOUTH.z, MOUTH.x)
	var mouth := Vector3(Vector2(MOUTH.x, MOUTH.z).length(), MOUTH.y, 0)
	var shade := _ws._stand(mouth, Vector3(-sin(TILT), cos(TILT), 0), Vector3.RIGHT, side)
	var joint: Vector3 = shade.transform * Vector3(-REACH, STEM, 0)
	# Where the elbow is follows from how long the arms are.
	var span := joint - WRIST - TOP - ANKLE
	var bend := acos((LOWER * LOWER + span.length_squared() - UPPER * UPPER) / (2.0 * LOWER * span.length()))
	var lower := span.normalized().rotated(Vector3.BACK, bend)
	var elbow := ANKLE + lower * LOWER
	var wrist := joint - WRIST
	var upper := (wrist - elbow - TOP).normalized()

	_build_lower_arm(lower, elbow, side)
	_build_upper_arm(elbow, upper, side)
	_build_shade(shade)
	_build_wrist(joint, wrist, side)
	_build_flex(lower, elbow, upper, wrist, shade, side, n)
	_ws._quad(Vector2(0.32, 0.32), Vector3(0, 0.0012, 0), _ws._blob, n).rotation.x = -PI * 0.5


## A low dome with an upright edge, and a cone in the middle with the hole for the pin of the lamp.
func _build_foot(n: Node3D) -> void:
	_ws._mesh(Shapes.turned([[0.1060, 0.0], [0.1075, 0.0020], [0.1064, 0.0180], [0.1048, 0.0232], [0.1005, 0.0276], [0.0900, 0.0313], [0.0650, 0.0352], [0.0400, 0.0382],
		[0.0290, 0.0400], [0.0240, 0.0427], [0.0212, 0.0480], [0.0188, 0.0600], [0.0174, 0.0638], [0.0150, 0.0650], [0.0080, 0.0650]], 40), _enamel, Vector3.ZERO, n)
	_ws._mesh(Shapes.turned([[0.0132, 0.0650], [0.0136, 0.0656], [0.0136, 0.0694], [0.0132, 0.0700], [0.0080, 0.0700]], 20), _ws._mat(Color("d2ccba"), 0.5), Vector3.ZERO, n)


func _build_lower_arm(way: Vector3, elbow: Vector3, side: Node3D) -> void:
	# The frame: a sheet folded round the pin, with a horn for the springs.
	_ws._mesh(Shapes.turned([[0.0106, 0.0705], [0.0106, 0.0960], [0.0090, 0.0985], [0.0, 0.0990]], 18), _enamel, Vector3.ZERO, side)
	var web := PackedVector2Array([Vector2(-3, -16), Vector2(-3, 1), Vector2(34, 52), Vector2(20, 8), Vector2(31, -18)])
	for z: float in [-0.0068, 0.0052]:
		_ws._mesh(_plate(Geometry2D.offset_polygon(web, 6.5, Geometry2D.JOIN_ROUND)[0]), _enamel, ANKLE + Vector3(0, 0, z), side)
	_ws._facing(Vector2(0.0120, 0.0220), ANKLE + Vector3(0.0190, 0.0170, 0.0070), _sheet, Rect2(10, 10, 150, 275), SHEET, side)

	_build_bar(ANKLE, elbow, side)
	_build_pin(ANKLE, 0.0085, side)
	# The front bars stand wide apart below, with rollers between them and the frame, and close in on the elbow.
	var foot := ANKLE + FRONT
	var hang := foot + way * 0.230
	for s: float in [-1.0, 1.0]:
		_build_bar(foot + Vector3(0, 0, s * 0.0240), elbow + FRONT + Vector3(0, 0, s * 0.0120), side)
		_ws._cylinder(0.0070, 0.0110, foot + Vector3(0, 0, s * 0.0130), _steel, side, -1.0, 14).rotation.x = PI * 0.5
		_build_spring(ANKLE + HORN + Vector3(0, 0, s * 0.0135), hang + Vector3(0, 0, s * 0.0072), side)
	_build_pin(foot, 0.0285, side)
	_build_pin(ANKLE + HORN, 0.0185, side)
	_build_pin(hang, 0.0225, side)


func _build_upper_arm(elbow: Vector3, way: Vector3, side: Node3D) -> void:
	_build_frame(elbow, TOP, FRONT, side)
	_build_bar(elbow + TOP, elbow + TOP + way * UPPER, side)
	_build_bar(elbow + FRONT, elbow + FRONT + way * UPPER, side)
	_build_pin(elbow, 0.0070, side)
	_build_pin(elbow + TOP, 0.0185, side)
	var hang := elbow + FRONT + way * 0.215
	_build_pin(hang, 0.0145, side)
	for s: float in [-1.0, 1.0]:
		_build_spring(elbow + TOP + Vector3(0, 0, s * 0.0135), hang + Vector3(0, 0, s * 0.0105), side)
	# A shiny cap hides the bolt that both arms turn on.
	_build_pin(elbow + FRONT, 0.0160, side)
	_ws._mesh(Shapes.turned([[0.0125, 0.0], [0.0125, 0.0035], [0.0108, 0.0080], [0.0070, 0.0112], [0.0, 0.0126]], 20), _steel, elbow + FRONT + Vector3(0, 0, 0.0165), side).rotation.x = PI * 0.5


## The frame at the end of the upper arm, and what holds the stem of the shade.
func _build_wrist(joint: Vector3, wrist: Vector3, side: Node3D) -> void:
	_build_frame(joint, -WRIST, FRONT - TOP - WRIST, side)
	_build_pin(wrist, 0.0070, side)
	_build_pin(wrist + FRONT - TOP, 0.0070, side)
	_build_pin(joint, 0.0070, side)


## One bar of an arm: a square tube, a little longer than from bolt to bolt.
func _build_bar(a: Vector3, b: Vector3, side: Node3D) -> void:
	var bar := _ws._stand(a, b - a, Vector3.RIGHT, side)
	_ws._box(Vector3(0.0085, a.distance_to(b) + 0.013, 0.0085), Vector3(0, a.distance_to(b) * 0.5, 0), _enamel, bar, 0.0010)


## Two steel plates in a V, one on either side of the bars. The corner is at `at`, and its arms end at `a` and `b` from there.
func _build_frame(at: Vector3, a: Vector3, b: Vector3, side: Node3D) -> void:
	var line := PackedVector2Array([Vector2(a.x, a.y) * 1000.0, Vector2.ZERO, Vector2(b.x, b.y) * 1000.0])
	var outline := Geometry2D.offset_polyline(line, 6.8, Geometry2D.JOIN_ROUND, Geometry2D.END_ROUND)[0]
	for z: float in [-0.0068, 0.0052]:
		_ws._mesh(_plate(outline), _enamel, at + Vector3(0, 0, z), side)


## A flat plate, 1.6 mm thick, with this outline in millimetres.
func _plate(outline: PackedVector2Array) -> Array:
	var st := Shapes._begin()
	var spots: Array[Vector3] = []
	for p in outline:
		spots.append(Vector3(p.x, p.y, 0) * 0.001)
	var up := Vector3(0, 0, 0.0016)
	var corners := Geometry2D.triangulate_polygon(outline)
	for i in range(0, corners.size(), 3):
		var a := spots[corners[i]]
		var b := spots[corners[i + 1]]
		var c := spots[corners[i + 2]]
		Shapes._tri(st, a + up, b + up, c + up, Vector3.BACK, Vector3.BACK, Vector3.BACK)
		Shapes._tri(st, a, b, c, Vector3.FORWARD, Vector3.FORWARD, Vector3.FORWARD)
	var turn := -1.0 if Geometry2D.is_polygon_clockwise(outline) else 1.0
	for i in spots.size():
		var a := spots[i]
		var b := spots[(i + 1) % spots.size()]
		var out := (b - a).cross(Vector3.BACK).normalized() * turn
		Shapes._quad(st, a, b, b + up, a + up, out, out, out, out)
	return st.commit_to_arrays()


## A bolt through a joint, with a nut on each end. `half` is how far out they sit.
func _build_pin(at: Vector3, half: float, side: Node3D) -> void:
	_ws._cylinder(0.0024, half * 2.0, at, _steel, side, -1.0, 8).rotation.x = PI * 0.5
	_ws._bolt(at + Vector3(0, 0, half), 0.0046, side)
	_ws._mesh(Shapes.turned([[0.0046, 0.0], [0.0041, 0.0032], [0.0, 0.0032]], 6, true), _steel, at - Vector3(0, 0, half), side).rotation.x = -PI * 0.5


## A spring that is wound tight, with an open eye at each end. Its windings are drawn, not modelled.
func _build_spring(a: Vector3, b: Vector3, side: Node3D) -> void:
	var spring := _ws._stand(a, b - a, Vector3.RIGHT, side)
	var length := a.distance_to(b)
	var shape := [Vector2(0.0015, length - 0.0115), Vector2(0.0055, length - 0.0125), Vector2(0.0055, 0.0125), Vector2(0.0015, 0.0115)]
	var place := func(q: Vector2) -> Vector3:
		var p: Vector2 = shape[roundi(q.y * 3.0)]
		return Vector3(cos(q.x * TAU) * p.x, p.y, -sin(q.x * TAU) * p.x)
	_ws._mesh(Shapes.printed(place, Vector2i(10, 3), Rect2(0.95, 0.0, 0.0, 1.0)), _sheet, Vector3.ZERO, spring)
	for y: float in [0.0, length]:
		var into := signf(length * 0.5 - y)
		_ws._mesh(Shapes.tube([Vector3(0.0040, y + into * 0.0125, 0), Vector3(0.0042, y + into * 0.0020, 0), Vector3(0, y - into * 0.0040, 0), Vector3(-0.0042, y + into * 0.0020, 0), Vector3(-0.0015, y + into * 0.0075, 0)],
			0.0008, 3, 4), _steel, Vector3.ZERO, spring)


## The shade, standing on its mouth. The arm is at its left, and the switch at its right.
func _build_shade(shade: Node3D) -> void:
	var black := _ws._mat(Workshop.BLACK, 0.4)
	_ws._mesh(Shapes.turned([[0.0850, 0.0], [0.0843, 0.0080], [0.0815, 0.0190], [0.0762, 0.0310], [0.0685, 0.0425], [0.0590, 0.0520], [0.0500, 0.0585], [0.0480, 0.0605],
		[0.0480, 0.0660], [0.0462, 0.0735], [0.0425, 0.0805], [0.0378, 0.0860], [0.0338, 0.0905], [0.0317, 0.0960], [0.0310, 0.1030],
		[0.0274, 0.1600], [0.0262, 0.1680], [0.0232, 0.1750], [0.0185, 0.1798], [0.0110, 0.1826], [0.0, 0.1832]], 40), _enamel, Vector3.ZERO, shade)
	# The rim is rolled over a wire.
	var lip := []
	for i in 7:
		var a := i * TAU / 6.0
		lip.append([0.0852 + sin(a) * 0.0017, 0.0002 - cos(a) * 0.0017])
	_ws._mesh(Shapes.turned(lip, 40), _enamel, Vector3.ZERO, shade)
	# There is room for 16 slots, but not where the arm is. Behind them is the black holder of the bulb.
	for i in range(2, 15):
		var out := Node3D.new()
		shade.add_child(out)
		out.rotation.y = PI + i * TAU / 16.0
		_ws._box(Vector3(0.0008, 0.0280, 0.0030), Vector3(0.0298, 0.1190, 0), black, out, 0.0).rotation.z = 0.063

	# The stem flares out where it meets the neck.
	var stem := _ws._stand(Vector3(-REACH, STEM, 0), Vector3.RIGHT, Vector3.UP, shade)
	_ws._box(Vector3(0.0100, 0.0190, 0.0100), Vector3(0, 0.0055, 0), black, stem, 0.0010)
	_ws._mesh(Shapes.turned([[0.0062, 0.0140], [0.0062, 0.0165], [0.0045, 0.0167]], 14), _steel, Vector3.ZERO, stem)
	_ws._mesh(Shapes.turned([[0.0045, 0.0150], [0.0046, 0.0270], [0.0054, 0.0340], [0.0076, 0.0400], [0.0108, 0.0440], [0.0122, 0.0470], [0.0122, 0.0500]], 16), _enamel, Vector3.ZERO, stem)
	# The key that switches it, in a black collar.
	var key := _ws._stand(Vector3(0.0270, 0.1450, 0), Vector3(1.0, 0.063, 0), Vector3.UP, shade)
	_ws._mesh(Shapes.turned([[0.0070, 0.0], [0.0070, 0.0035], [0.0058, 0.0042], [0.0040, 0.0042], [0.0040, 0.0060]], 16), black, Vector3.ZERO, key)
	var grip := _ws._mesh(Shapes.loft([[0.0125, 0.0062, 0.0030, 0.0170], [0.0140, 0.0076, 0.0036, 0.0155], [0.0140, 0.0080, 0.0038, 0.0085], [0.0095, 0.0080, 0.0038, 0.0050]]),
		_ws._mat(Color("ddd8c8"), 0.4), Vector3.ZERO, key)
	grip.basis = Basis(Vector3.UP, 0.5) * Basis(Vector3.RIGHT, -PI * 0.5)

	var liner := _ws._glow(Color("ffcf90"))
	liner.emission_energy_multiplier = 0.55
	var bulb := _ws._glow(Color("fff0d0"))
	glows = {liner: Color("b8b4a6"), bulb: Color("d6d3c8")}
	for m: StandardMaterial3D in glows:
		_ws._shine("desk lamp", m, glows[m])
	_ws._mesh(Shapes.turned([[0.0310, 0.0960], [0.0330, 0.0895], [0.0372, 0.0850], [0.0418, 0.0795], [0.0454, 0.0728], [0.0470, 0.0660], [0.0470, 0.0600], [0.0492, 0.0574], [0.0582, 0.0510], [0.0676, 0.0417],
		[0.0752, 0.0303], [0.0805, 0.0185], [0.0833, 0.0078], [0.0840, 0.0002]], 40), liner, Vector3.ZERO, shade)
	# Only the end of the bulb is down in the bowl. Its holder is in the dark of the neck.
	var glass := []
	for i in 10:
		var a := i * 0.253
		glass.append([sin(a) * 0.0290, 0.0760 - cos(a) * 0.0290])
	glass.append([0.0170, 0.1050])
	_ws._mesh(Shapes.turned(glass, 28), bulb, Vector3.ZERO, shade)
	_ws._mesh(Shapes.turned([[0.0, 0.1040], [0.0315, 0.0950]], 24), black, Vector3.ZERO, shade)


## The flex runs inside the bars, and shows only where they meet, at the shade and at the foot. From there it goes off
## behind the desk.
func _build_flex(lower: Vector3, elbow: Vector3, upper: Vector3, wrist: Vector3, shade: Node3D, side: Node3D, n: Node3D) -> void:
	var cream := _ws._mat(Color("d6ccb0"), 0.5)
	var out := Vector3(-upper.y, upper.x, 0)
	_ws._mesh(Shapes.tube([elbow, elbow + lower * 0.012, elbow + lower * 0.030 + Vector3(0.006, 0.004, 0), elbow + TOP + out * 0.012 - upper * 0.008, elbow + TOP + upper * 0.006 + out * 0.004, elbow + TOP + upper * 0.020],
		0.0029, 5, 6), cream, Vector3.ZERO, side)
	var into: Vector3 = shade.transform * Vector3(-0.0290, 0.1360, 0)
	_ws._mesh(Shapes.tube([wrist - upper * 0.010, wrist + upper * 0.010 + out * 0.004, shade.transform * Vector3(-0.0600, 0.1400, 0), into],
		0.0029, 5, 6), cream, Vector3.ZERO, side)
	_ws._mesh(Shapes.turned([[0.0052, 0.0], [0.0052, 0.0030], [0.0040, 0.0042], [0.0029, 0.0042]], 12), cream, into, side).basis = shade.basis * Basis(Vector3.BACK, PI * 0.5)

	var from_side := side.transform
	_ws._mesh(Shapes.turned([[0.0055, 0.0], [0.0055, 0.0030], [0.0042, 0.0042], [0.0029, 0.0042]], 12), cream, Vector3(-0.0100, 0.0830, 0), side).rotation.z = PI * 0.5
	_ws._mesh(Shapes.tube([from_side * Vector3(-0.010, 0.083, 0), from_side * Vector3(-0.026, 0.080, 0), from_side * Vector3(-0.070, 0.050, 0), from_side * Vector3(-0.112, 0.024, 0), Vector3(-0.092, 0.003, -0.112),
		Vector3(-0.045, 0.003, -0.162), Vector3(0.07, 0.003, -0.20), Vector3(0.20, 0.003, -0.22), Vector3(0.30, -0.14, -0.29)], 0.0029, 6, 6), cream, Vector3.ZERO, n)


## The maker's mark is pressed into the frame: a name in a diamond, and a cut-off one below it.
static func _draw_sheet(c: Control) -> void:
	c.draw_rect(Rect2(0, 0, 176, SHEET.y), ENAMEL)
	var font := c.get_theme_default_font()
	# Each line has a dark side and a light one, as the light comes from above.
	for pressed: Array in [[Vector2(1.5, 1.5), ENAMEL.lightened(0.35)], [Vector2.ZERO, ENAMEL.darkened(0.42)]]:
		c.draw_set_transform(Vector2(85, 140) + pressed[0])
		c.draw_polyline(PackedVector2Array([Vector2(0, -122), Vector2(58, -28), Vector2(0, 66), Vector2(-58, -28), Vector2(0, -122)]), pressed[1], 4.0, true)
		c.draw_polyline(PackedVector2Array([Vector2(-28, 22), Vector2(-52, 120), Vector2(52, 120), Vector2(28, 22)]), pressed[1], 4.0, true)
		c.draw_string(font, Vector2(-60, -16), "LYSA", HORIZONTAL_ALIGNMENT_CENTER, 120, 34, pressed[1])
		c.draw_string(font, Vector2(-60, 108), "LAMP", HORIZONTAL_ALIGNMENT_CENTER, 120, 30, pressed[1])
	c.draw_set_transform(Vector2.ZERO)
	var pitch := float(SHEET.y) / TURNS
	for y in SHEET.y:
		var k := sin(fposmod(y / pitch, 1.0) * PI)
		c.draw_rect(Rect2(176, y, 24, 1), Color("34373a").lerp(Color("c6c9c9"), k))
