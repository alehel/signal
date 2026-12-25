class_name Telephone
extends RefCounted
## An office phone of 1991, after a real one: reference/props/telephone/README.md has its measures, what its
## keys and lamps are for, and pictures of this model. Its handset can be lifted to your ear, and the curly cord follows it.

const SIZE := Vector2(0.220, 0.195)  ## The case, without the handset.
const HIGH := 0.038   ## How high the middle of the sloping top is,
const SLOPE := 0.123  ## and how much it rises for each metre towards the back.
const JACK := Vector3(-0.1080, 0.010, -0.0548)  ## Where the cord to the handset leaves it.
const TURNS := 64
const CORD_REST := Vector3(-0.166, 0.002, 0.213)  ## What the cord bends towards as the handset leaves the phone or lands.
const HANDSET_AT := Vector3(-0.079, 0.072, 0.0)  ## The middle of the handset on the phone.
const HANDSET_END := Vector3(-0.079, 0.033, 0.107)  ## Where the cord goes into it.
const EAR := Vector3(-0.24, -0.16, 0.0)  ## Where that end is while you hold it, seen from your eyes: at your left side, always out of view.

const STATES := ["idle", "ringing", "call"]  ## What it can be doing. Each has a picture on the display.
const FLASH := 0.5     ## Seconds from one flash of the lamp to the next while it rings.
const EXTENSION := "21"  ## Its own number, on the display and on a slip under the handset.
const NAMES := ["Control", "Dish 2", "Gate", "Weather", "Dr. Moe", "Home"]  ## Beside the speed-dial keys. The other six are free.

## Darker than the real ones, or the lamp on the desk would bleach them.
const BODY := Color("9b9589")
const HANDSET := Color("8b8478")
const PANEL := Color("93918a")
const OVAL := Color("9e988c")
const DIGIT := Color("443a37")
const RED := Color("86261b")
const PAPER := Color("c6c3b8")
const LCD := Color("96a18a")

## The keys and the lettering are placed in millimetres from the middle of the top, x to the right and y towards you.
const KEYS := Rect2(-35, -31, 132, 123)     ## The panel with the keys,
const UPPER := Rect2(-35, -95, 132, 55)     ## and the part above it, with the display.
const WINDOW := Rect2(-10, -80, 80, 26)     ## The display.
const COLUMNS := [-21.0, -4.0, 13.0, 30.0, 56.0, 82.0]
const UP := 1.3                              ## How much higher than the others in their row the digits are.
const ROWS := [-18.5, -2.0, 14.5, 31.0, 47.5, 64.0, 80.5]
const GRID := Rect2(41, -13.6, 52, 99)        ## The red lines round the speed-dial keys.
const PX := 4.0                             ## Pixels to a millimetre on the sheet of lettering.
const SHEET := Vector2i(528, 788)           ## KEYS, then UPPER, then the digits, then the slip under the handset.
const DIGITS_Y := 712
const SLIP_Y := 752
const LCD_SHEET := Vector2i(256, 252)       ## One picture for each of STATES, below each other.

## The curly cord while you hold the handset: a coil along a curve from `jack` to
## `hand`, pulled towards `bend`. UV is how far along the cord a point is and the angle round the coil;
## UV2.x is the angle round the wire.
const CORD_SHADER := """
shader_type spatial;
uniform vec3 jack;
uniform vec3 hand;
uniform vec3 bend;
uniform float turns;
uniform vec3 color : source_color;
const float COIL = 0.007;
const float WIRE = 0.0022;
void vertex() {
	float k = UV.x;
	vec3 at = mix(mix(jack, bend, k), mix(bend, hand, k), k);
	vec3 along = 2.0 * mix(bend - jack, hand - bend, k);
	vec3 dir = normalize(along);
	vec3 side = normalize(vec3(jack.z - hand.z, 0.0, hand.x - jack.x));
	vec3 up = cross(side, dir);
	vec3 out_dir = side * cos(UV.y) + up * sin(UV.y);
	float r = COIL * smoothstep(0.0, 0.03, k);
	vec3 wire = normalize(along / (turns * TAU) + (up * cos(UV.y) - side * sin(UV.y)) * r);
	NORMAL = out_dir * cos(UV2.x) + cross(wire, out_dir) * sin(UV2.x);
	VERTEX = at + out_dir * r + NORMAL * WIRE;
}
void fragment() {
	ALBEDO = color;
	ROUGHNESS = 0.5;
}
"""

var lamp: StandardMaterial3D  ## The lamp of the line that rings and that you talk on.
var handset: Node3D
var rest_cord: Node3D     ## The cord while the handset is on the phone.
var cord: MeshInstance3D  ## The cord while you hold the handset.
var _state := "idle"
var _display: StandardMaterial3D
var _cord_mat: ShaderMaterial
var _lift := 0.0  ## 0 with the handset on the phone, 1 with it at your ear.
var _place: Node3D
var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	_place = n
	var beige := _ws._mat(BODY, 0.6)
	var shade := _ws._mat(Color("8f8672"), 0.7)
	var hole := _ws._mat(Color("1d1a17"))
	# Everything sits on the sloping top, which is y = 0 on `deck`.
	var deck := Node3D.new()
	n.add_child(deck)
	deck.position.y = HIGH
	deck.rotation.x = atan(SLOPE)
	_build_case(n, deck, beige, shade, hole)
	_build_handset(n, deck, shade, hole)

	# All the lettering is on one sheet, drawn in _draw_sheet().
	var sheet := _ws._drawn(SHEET, _draw_sheet.bind(_ws), true, 2)
	_plate(UPPER, 1.2, beige, deck)
	_print(UPPER, 1.9, sheet, Rect2(0, KEYS.size.y * PX, SHEET.x, UPPER.size.y * PX), deck)
	_plate(KEYS, 0.3, _ws._mat(PANEL, 0.6), deck)
	_print(KEYS, 1.0, sheet, Rect2(0, 0, SHEET.x, KEYS.size.y * PX), deck)
	_ws._mesh(Shapes.box(Vector3(0.132, 0.0030, 0.0075), 0.0014), beige, Vector3(0.031, 0.0010, -0.0355), deck)  # the ridge between them
	_print(Rect2(-109, -36, 71, 7.5), 0.3, sheet, Rect2(0, SLIP_Y, 284, 30), deck)

	# The display, in a dark frame. show_state() moves the picture on it.
	_plate(WINDOW.grow(1.2), 2.2, _ws._mat(Color("3b3a34"), 0.4), deck)
	_display = _ws._drawn(LCD_SHEET, _draw_lcd.bind(_ws), false, 2)
	_print(WINDOW, 2.9, _display, Rect2(0, 0, LCD_SHEET.x, LCD_SHEET.y / 3.0), deck, LCD_SHEET)

	_build_keys(sheet, deck)
	_build_rest_cord()
	_build_cord(n)
	# The plug of the line at the back.
	_ws._box(Vector3(0.014, 0.012, 0.008), Vector3(0.05, 0.022, -0.099), _ws._mat(Color("3a3d41"), 0.55), n, 0.001)
	_ws._quad(Vector2(0.34, 0.32), Vector3(0, 0.0012, 0), _ws._blob, n).rotation.x = -PI * 0.5
	show_state(_state)


## A wedge on four feet, with two wells for the ends of the handset, and the loudspeaker between them.
func _build_case(n: Node3D, deck: Node3D, beige: Material, shade: Material, hole: Material) -> void:
	var case := Shapes.loft([[SIZE.x - 0.0036, SIZE.y - 0.0036, 0.0045, HIGH], [SIZE.x - 0.0010, SIZE.y - 0.0010, 0.0055, HIGH - 0.0012], [SIZE.x, SIZE.y, 0.006, HIGH - 0.003],
		[SIZE.x, SIZE.y, 0.006, 0.0165], [SIZE.x - 0.002, SIZE.y - 0.002, 0.005, 0.0155]], false, false)
	_ws._mesh(_slanted(case), beige, Vector3.ZERO, n)
	var base := Shapes.loft([[SIZE.x - 0.002, SIZE.y - 0.002, 0.005, 0.0156], [SIZE.x - 0.007, SIZE.y - 0.007, 0.005, 0.0146], [SIZE.x - 0.010, SIZE.y - 0.010, 0.005, 0.002]], false, true)
	_ws._mesh(_slanted(base), _ws._mat(BODY.darkened(0.06), 0.6), Vector3.ZERO, n)
	for x in [-0.09, 0.09]:
		for z in [-0.078, 0.078]:
			_ws._cylinder(0.006, 0.003, Vector3(x, 0.0015, z), hole, n, -1.0, 10)
	var wells: Array[Rect2] = [Rect2(-0.1065, -0.0890, 0.0560, 0.0460), Rect2(-0.1065, 0.0520, 0.0560, 0.0390)]
	_ws._mesh(Shapes.sunken(Vector2(SIZE.x - 0.0036, (SIZE.y - 0.0036) * sqrt(1.0 + SLOPE * SLOPE)), 0.0045, wells, 0.0, -0.012), beige, Vector3.ZERO, deck)
	_ws._box(Vector3(0.0007, 0.0004, 0.189), Vector3(-0.0370, 0, 0), shade, deck, 0.0)
	for i in 21:
		_ws._box(Vector3(0.067, 0.0006, 0.0016), Vector3(-0.0735, 0, -0.0240 + i * 0.0035), hole, deck, 0.0)
	# The hook that the handset holds down.
	_ws._box(Vector3(0.010, 0.012, 0.006), Vector3(-0.079, -0.003, -0.0465), beige, deck, 0.0015)
	# The volume of the bell on the right side, the grip of the tray in front, and the hole for the microphone.
	_ws._box(Vector3(0.0006, 0.004, 0.022), Vector3(0.1101, 0.026, 0.012), hole, n, 0.0)
	_ws._box(Vector3(0.0035, 0.0032, 0.007), Vector3(0.1108, 0.026, 0.006), beige, n, 0.001)
	_ws._box(Vector3(0.105, 0.0008, 0.0008), Vector3(0.017, 0.0088, 0.0937), hole, n, 0.0)
	_ws._mesh(Shapes.loft([[0.020, 0.012, 0.004, 0.0075], [0.021, 0.013, 0.004, 0.0065], [0.021, 0.013, 0.004, 0.0045]]), beige, Vector3(0.017, 0, 0.0965), n).rotation.x = -PI * 0.5
	for i in 3:
		_ws._box(Vector3(0.0022, 0.0006, 0.0008), Vector3(0.080 + i * 0.0034, 0.0195, 0.0975), hole, n, 0.0)


## Makes the top of something, which goes up along its z, rise towards the back like the case.
func _slanted(arrays: Array) -> Array:
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	for i in points.size():
		var p := points[i]
		var q := normals[i]
		var more := 1.0 + SLOPE * p.y / HIGH
		points[i] = Vector3(p.x, p.z * more, -p.y)
		q = Vector3(q.x, q.y - q.z / more * p.z * SLOPE / HIGH, q.z / more).normalized()
		normals[i] = Vector3(q.x, q.z, -q.y)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_NORMAL] = normals
	return arrays


## One angular piece with a bend in it, nearer to you than to the back. What you lift is merged by itself, so it can move.
func _build_handset(n: Node3D, deck: Node3D, shade: Material, hole: Material) -> void:
	handset = Node3D.new()
	n.add_child(handset)
	_ws._moving.append(handset)
	rest_cord = Node3D.new()
	n.add_child(rest_cord)
	_ws._moving.append(rest_cord)
	var raised := Node3D.new()  # level with the deck
	handset.add_child(raised)
	raised.transform = deck.transform
	var plastic := _ws._mat(HANDSET, 0.65)
	# [width, underside, top, z], in millimetres, from the end near you to the back.
	var sections := []
	for q: Array in [[45, 0, 19, 95.5], [50, -4, 24, 92.5], [52, -5, 33, 61], [52, 13, 35.5, 54], [52, 27, 48.5, 18.5], [52, 28, 49, 16.5], [52, 27.5, 48.7, 14.5],
			[52, 18, 38.5, -45], [52, -5, 37, -52], [50, -4, 30.5, -101], [45, 0, 26, -104]]:
		sections.append([q[0] * 0.001, (q[2] - q[1]) * 0.001, 0.0052, q[3] * 0.001, (q[1] + q[2]) * 0.0005])
	_ws._mesh(Shapes.loft(sections), plastic, Vector3(HANDSET_AT.x, 0, 0), raised)
	# The holes to talk and listen through.
	for z in [-0.076, 0.077]:
		for i in 5:
			_ws._box(Vector3(0.0018, 0.0006, 0.010), Vector3(HANDSET_AT.x - 0.010 + i * 0.005, -0.0049, z), hole, raised, 0.0)
	_ws._rod(HANDSET_END - Vector3(0, 0, 0.014), HANDSET_END, 0.0032, shade, handset)


func _build_keys(sheet: StandardMaterial3D, deck: Node3D) -> void:
	var oval := _ws._mat(OVAL, 0.5)
	var brown := _ws._mat(DIGIT, 0.45)
	var off := _ws._mat(Color("5d6068"), 0.35)
	lamp = _ws._glow(Workshop.RED)
	for q in _keys():
		var at := Vector3(COLUMNS[q.x] * 0.001, 0.0010, ROWS[q.y] * 0.001)
		_ws._mesh(Shapes.loft([[0.0112, 0.0047, 0.0022, 0.0046], [0.0126, 0.0061, 0.0029, 0.0038], [0.0130, 0.0065, 0.0030, 0.0]], true, false), oval, at, deck).rotation.x = -PI * 0.5
	for i in 12:
		var at := Vector3(COLUMNS[1 + i % 3], 1.0, ROWS[1 + i / 3] - UP) * 0.001
		_ws._mesh(Shapes.loft([[0.0110, 0.0080, 0.0022, 0.0052], [0.0125, 0.0095, 0.0028, 0.0043], [0.0130, 0.0100, 0.0030, 0.0]], true, false), brown, at, deck).rotation.x = -PI * 0.5
		_ws._sticker(Vector2(0.0080, 0.0076), at + Vector3(0, 0.0054, 0), sheet, Rect2(i * 44 + 2, DIGITS_Y + 1, 40, 38), deck, SHEET)
	for q in _lamps():
		var is_line := q == Vector2i(0, 3)  # beside Access 1
		_ws._cylinder(0.0014, 0.0012, Vector3(COLUMNS[q.x] - 11.0, 1.4, ROWS[q.y] + 1.2) * 0.001, lamp if is_line else off, deck, -1.0, 10)
	# The volume of the loudspeaker: a knob in a slot.
	_ws._box(Vector3(0.020, 0.0006, 0.0032), Vector3(-0.0135, 0.0011, ROWS[5] * 0.001), _ws._mat(Color("3b3a34"), 0.5), deck, 0.0)
	_ws._mesh(Shapes.loft([[0.0112, 0.0047, 0.0022, 0.0050], [0.0126, 0.0061, 0.0029, 0.0042], [0.0130, 0.0065, 0.0030, 0.0]], true, false), oval,
		Vector3(-0.0050, 0.0010, ROWS[5] * 0.001), deck).rotation.x = -PI * 0.5
	_ws._box(Vector3(0.0008, 0.0010, 0.0040), Vector3(-0.0050, 0.0062, ROWS[5] * 0.001), oval, deck, 0.0)


## The column and the row of every oval key.
static func _keys() -> Array[Vector2i]:
	var keys: Array[Vector2i] = [Vector2i(1, 6), Vector2i(3, 5), Vector2i(3, 6)]
	for i in 6:
		keys.append(Vector2i(i, 0))
		keys.append(Vector2i(4, i + 1))
		keys.append(Vector2i(5, i + 1))
		if i != 5:
			keys.append(Vector2i(0, [1, 2, 3, 4, 6][i]))
	return keys


## Those that have a lamp to their left.
static func _lamps() -> Array[Vector2i]:
	return _keys().filter(func(q: Vector2i) -> bool: return q.x == 0 or q.x >= 4 and q.y > 0 or q == Vector2i(3, 5))


## A thin plate on the deck, with its face `up` millimetres above it.
func _plate(r: Rect2, up: float, m: Material, deck: Node3D) -> void:
	_ws._box(Vector3(r.size.x, 2.0, r.size.y) * 0.001, Vector3(r.get_center().x, up - 0.4, r.get_center().y) * 0.001, m, deck, 0.0005)


## The part of a drawn sheet inside `cut`, lying `up` millimetres above the deck.
func _print(r: Rect2, up: float, m: StandardMaterial3D, cut: Rect2, deck: Node3D, whole := SHEET) -> void:
	_ws._sticker(r.size * 0.001, Vector3(r.get_center().x, up, r.get_center().y) * 0.001, m, cut, deck, whole)


## What it is doing, which is one of STATES.
func show_state(state: String) -> void:
	_state = state
	_display.uv1_offset.y = STATES.find(state) / 3.0
	blink(0.0)


## The lamp of the line flashes while it rings, and is steady while you talk.
func blink(t: float) -> void:
	var lit := _state == "call" or _state == "ringing" and fmod(t, FLASH) < FLASH * 0.5
	lamp.emission_energy_multiplier = 1.4 if lit else 0.0


## From the handset it goes round the left side, and in under the case.
func _build_rest_cord() -> void:
	var bend := Vector3(-0.135, 0.011, 0.122)
	_ws._mesh(Shapes.tube(Shapes.coil(HANDSET_END, bend, 10, 0.007, 0.008)
		+ Shapes.coil(bend, Vector3(-0.128, 0.011, -0.06), 17, 0.007, 0.0), 0.0022, 2, 5), _ws._mat(HANDSET, 0.5), Vector3.ZERO, rest_cord)


## The cord while you hold the handset. CORD_SHADER bends it, as you move about with it.
func _build_cord(n: Node3D) -> void:
	var steps := TURNS * 10
	var sides := 5
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var along := PackedVector2Array()
	var around := PackedVector2Array()
	var indices := PackedInt32Array()
	for i in steps + 1:
		for s in sides:
			verts.append(JACK)
			normals.append(Vector3.UP)
			along.append(Vector2(float(i) / steps, i * TAU / 10.0))
			around.append(Vector2(s * TAU / sides, 0))
			if i < steps:
				var a := i * sides + s
				var b := i * sides + (s + 1) % sides
				indices.append_array([a, a + sides, b, b, a + sides, b + sides])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TEX_UV] = along
	arrays[Mesh.ARRAY_TEX_UV2] = around
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var shader := Shader.new()
	shader.code = CORD_SHADER
	_cord_mat = ShaderMaterial.new()
	_cord_mat.shader = shader
	_cord_mat.set_shader_parameter("jack", JACK)
	_cord_mat.set_shader_parameter("hand", JACK + Vector3(0, 0.7, 0.9))
	_cord_mat.set_shader_parameter("bend", JACK + Vector3(0, 0.1, 0.45))
	_cord_mat.set_shader_parameter("turns", float(TURNS))
	_cord_mat.set_shader_parameter("color", HANDSET)
	cord = MeshInstance3D.new()
	cord.mesh = mesh
	cord.material_override = _cord_mat
	cord.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cord.custom_aabb = AABB(Vector3(-2, -1, -2), Vector3(4, 3, 4))  # wherever it is bent to
	n.add_child(cord)
	show_handset()


## At your ear the handset is out of view, and only its cord is seen, going from the phone to you.
func show_handset() -> void:
	handset.visible = _lift < 1.0
	rest_cord.visible = _lift == 0.0
	cord.visible = _lift > 0.0
	# No shadow on the way: the lamps would redraw all of theirs in every frame.
	for part: GeometryInstance3D in handset.find_children("*", "GeometryInstance3D", true, false):
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if _lift == 0.0 \
			else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Puts the handset on its way from the phone (0) to your ear (1). `eyes` is where you
## look from: your end of the cord follows you.
func hold(eyes: Transform3D, lift: float) -> void:
	if lift != _lift:
		_lift = lift
		show_handset()
	if lift == 0.0:
		handset.transform = Transform3D.IDENTITY
		return
	# From here on, everything is seen from the phone.
	var from_room := _place.transform.affine_inverse()
	eyes = from_room * eyes
	# At your ear it is upright, with its back to the left and the mouthpiece a little forward.
	var down := Vector3(0.0, -0.94, -0.34)
	var held := eyes.basis * Basis(Vector3.LEFT.cross(down), Vector3.LEFT, down)
	var from := HANDSET_AT
	var to := eyes * EAR + held * (HANDSET_AT - HANDSET_END)
	# Straight up off the phone first, and then to you.
	var over := from + from_room.basis * Vector3(0.0, 0.3, 0.05)
	var turned := Basis(Quaternion.IDENTITY.slerp(held.get_rotation_quaternion(), smoothstep(0.1, 1.0, lift)))
	var at := from.lerp(over, lift).lerp(over.lerp(to, lift), lift)
	var placed := Transform3D(turned, at - turned * HANDSET_AT)
	handset.transform = placed
	var hand := placed * HANDSET_END
	# In your hand, the cord leaves the phone nearly flat and then rises to you.
	var bend := Vector3((JACK.x + hand.x) * 0.5, JACK.y + 0.10, (JACK.z + hand.z) * 0.5)
	_cord_mat.set_shader_parameter("hand", hand)
	_cord_mat.set_shader_parameter("bend", CORD_REST.lerp(bend, smoothstep(0.0, 0.5, lift)))


## The lettering: KEYS, UPPER, the digits, and the slip with its own number.
static func _draw_sheet(c: Control, ws: Workshop) -> void:
	var font := c.get_theme_default_font()
	c.draw_rect(Rect2(Vector2.ZERO, c.size), PANEL)
	var line := Color(RED, 0.9)
	var on := func(x: float, y: float) -> Vector2: return (Vector2(x, y) - KEYS.position) * PX  # from millimetres on the deck
	# The strips of paper, the grid round them, and the lines between the digits.
	for i in 6:
		var y := GRID.position.y + i * 16.5
		c.draw_rect(Rect2(on.call(GRID.position.x, y), Vector2(GRID.size.x, 7.2) * PX), PAPER)
	for i in 7:
		var y := GRID.position.y + i * 16.5
		c.draw_line(on.call(GRID.position.x if i > 4 else -11.0, y), on.call(GRID.end.x, y), line, 2.0)
	for i in 3:
		var x := GRID.position.x + i * 26.0
		c.draw_line(on.call(x, GRID.position.y), on.call(x, GRID.end.y), line, 2.0)
	for i in NAMES.size():
		Workshop.scrawl(c, NAMES[i], on.call(GRID.position.x + 1.6 + i / 3 * 26.0, GRID.position.y + 5.4 + i % 3 * 16.5), 14.0, Workshop.PEN)
	# The gaps round the keys.
	for q in _keys():
		_gap(c, on.call(COLUMNS[q.x], ROWS[q.y]), Vector2(14.2, 7.7) * PX, 15)
	for i in 12:
		_gap(c, on.call(COLUMNS[1 + i % 3], ROWS[1 + i / 3] - UP), Vector2(14.2, 11.2) * PX, 13)
	_gap(c, on.call(-5.0, ROWS[5]), Vector2(14.2, 7.7) * PX, 15)
	# The names above the keys.
	for q: Array in [["Prog", 0, 0], ["F1", 1, 0], ["F2", 2, 0], ["F3", 3, 0], ["F4", 4, 0], ["Menu", 5, 0], ["Access 2", 0, 2], ["Access 1", 0, 3],
			["Mute", 0, 4], ["Inquiry", 3, 5], ["Speaker", 0, 6], ["Clear", 1, 6], ["Transfer", 3, 6]]:
		var at: Vector2 = on.call(COLUMNS[q[1]], ROWS[q[2]] - 4.9)
		ws._centred(c, q[0], at.y, 80, 13, RED, at.x - 40)
	for i in 12:
		c.draw_circle(on.call(-27.0 + i * 1.1, ROWS[1] - 5.2), 0.9, RED)
	# Bars that get higher, for the volume.
	for i in 7:
		var foot: Vector2 = on.call(-27.0 + i * 1.1, ROWS[5] - 4.2)
		c.draw_line(foot, foot - Vector2(0, 4 + i * 2.2), RED, 2.0)

	# Round the display: two grooves, the names of the keys that belong to its last line, and the maker.
	var upper := func(x: float, y: float) -> Vector2: return (Vector2(x, y) - UPPER.position + Vector2(0, KEYS.size.y)) * PX
	c.draw_rect(Rect2(0, KEYS.size.y * PX, SHEET.x, UPPER.size.y * PX), BODY)
	for y in [-83.0, -51.5]:
		c.draw_line(upper.call(UPPER.position.x, y), upper.call(UPPER.end.x, y), Color("9b917c"), 1.6)
	for i in 4:
		c.draw_string(font, upper.call(WINDOW.position.x + i * 20.0, -45.5), "F%d" % (i + 1), HORIZONTAL_ALIGNMENT_CENTER, 80, 13, RED)
	c.draw_string(font, upper.call(-31, -86.2), "SX 40", HORIZONTAL_ALIGNMENT_LEFT, -1, 23, RED)
	c.draw_string(font, upper.call(54, -86.6), "SAMBAND", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, RED)
	for i in 3:
		c.draw_arc(upper.call(86.0, -86.8), 5.0 + i * 5.0, -PI * 0.5, 0.0, 10, RED, 2.6, true)

	c.draw_rect(Rect2(0, DIGITS_Y, SHEET.x, 40), DIGIT)
	for i in 12:
		c.draw_string(font, Vector2(i * 44, DIGITS_Y + (40 if i == 9 else 33)), "123456789*0#"[i], HORIZONTAL_ALIGNMENT_CENTER, 44, 38 if i == 9 else 34, Color("f0ede2"))
	c.draw_rect(Rect2(0, SLIP_Y, SHEET.x, 36), PAPER)
	Workshop.scrawl(c, EXTENSION, Vector2(252, SLIP_Y + 23), 17.0, Workshop.PEN)


static func _gap(c: Control, at: Vector2, d: Vector2, r: int) -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = Color("3c3630")
	box.set_corner_radius_all(r)
	c.draw_style_box(box, Rect2(at - d * 0.5, d))


## What the display shows in each of STATES: four lines of twenty letters.
static func _draw_lcd(c: Control, ws: Workshop) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), LCD)
	var top := "%-11s%9s" % ["22:07", ws.tr("14 OCT 94")]
	var keys := ""
	for key: String in ["NAME", "DIV", "LAST", "TIME"]:
		keys += "%-5s" % ws.tr(key)
	var pages := [[top, "", "%s %s" % [ws.tr("CONTROL ROOM"), EXTENSION], keys],
		[top, "", ws.tr("INCOMING CALL"), ws.tr("LINE 1")],
		[top, "", ws.tr("CONNECTED"), ws.tr("LINE 1")]]
	for page in 3:
		for i in 4:
			DotFont.write(c, pages[page][i], Vector2(8, page * 84 + 6 + i * 18.5), 2.0, Color("22291f"))
