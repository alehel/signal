class_name Telephone
extends RefCounted
## A desk speakerphone. Its handset can be lifted to your ear, and the curly cord follows it.

const JACK := Vector3(-0.1112, 0.016, -0.0548)  ## Where the cord to the handset leaves it.
const TURNS := 64
const CORD_REST := Vector3(-0.166, 0.002, 0.213)  ## What the cord bends towards as the handset leaves the phone or lands.
const HANDSET_AT := Vector3(-0.079, 0.080, 0.0)  ## The middle of the handset on the phone.
const HANDSET_END := Vector3(-0.079, 0.066, 0.122)  ## Where the cord goes into it.
const EAR := Vector3(-0.24, -0.16, 0.0)  ## Where that end is while you hold it, seen from your eyes: at your left side, always out of view.
const SHEET := Vector2i(392, 348)  ## Pixels in the sheet of lettering.

## The curly cord while you hold the handset: a coil along a curve from `jack` to
## `hand`, pulled towards `bend`. UV is how far along the cord a point is and the angle round the coil;
## UV2.x is the angle round the wire.
const CORD_SHADER := """
shader_type spatial;
uniform vec3 jack;
uniform vec3 hand;
uniform vec3 bend;
uniform float turns;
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
	ALBEDO = vec3(0.020, 0.022, 0.025);
	ROUGHNESS = 0.4;
}
"""

var lamp: StandardMaterial3D  ## Lights up the message lamp and the first of the one-touch keys.
var handset: Node3D
var rest_cord: Node3D     ## The cord while the handset is on the phone.
var cord: MeshInstance3D  ## The cord while you hold the handset.
var _cord_mat: ShaderMaterial
var _lift := 0.0  ## 0 with the handset on the phone, 1 with it at your ear.
var _place: Node3D
var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	_place = n
	var grey := _ws._mat(Color("6a6d70"), 0.55)
	var dark := _ws._mat(Color("3a3d41"), 0.55)
	var black := _ws._mat(Color("26282b"), 0.4)
	var hole := _ws._mat(Color("101113"))
	# Everything sits on the sloping case, whose top is at `y`.
	var deck := Node3D.new()
	n.add_child(deck)
	deck.position.y = 0.010
	deck.rotation.x = 0.09
	var y := 0.040
	_ws._mesh(Shapes.loft([[0.222, 0.211, 0.012, y], [0.232, 0.221, 0.016, y - 0.005], [0.236, 0.225, 0.017, 0.015], [0.231, 0.220, 0.015, 0.014],
		[0.231, 0.220, 0.015, 0.011]], true, false), grey, Vector3.ZERO, deck).rotation.x = -PI * 0.5
	_ws._mesh(Shapes.loft([[0.236, 0.225, 0.017, 0.011], [0.234, 0.223, 0.017, 0.0]]), dark, Vector3.ZERO, deck).rotation.x = -PI * 0.5

	# The cradle: two raised beds with cups sunk in them, and the hook switch.
	var hx := HANDSET_AT.x
	for z in [-0.080, 0.080]:
		_ws._mesh(Shapes.loft([[0.052, 0.046, 0.008, 0.008], [0.058, 0.052, 0.009, 0.004], [0.060, 0.054, 0.009, -0.001]]), grey,
			Vector3(hx, y, z), deck).rotation.x = -PI * 0.5
		_ws._mesh(Shapes.lathe([[0.0235, 0.0], [0.0225, 0.001], [0.0, 0.0012]]), hole, Vector3(hx, y + 0.008, z), deck)
	_ws._box(Vector3(0.012, 0.012, 0.008), Vector3(hx, y + 0.004, -0.046), _ws._mat(Color("dcd8ca"), 0.5), deck, 0.002)
	# What you lift is merged by itself, so it can move. `raised` is level with the deck.
	handset = Node3D.new()
	n.add_child(handset)
	_ws._moving.append(handset)
	rest_cord = Node3D.new()
	n.add_child(rest_cord)
	_ws._moving.append(rest_cord)
	var raised := Node3D.new()
	handset.add_child(raised)
	raised.transform = deck.transform
	# The handset: a squared-off grip that bends down to an earpiece and a mouthpiece.
	var half := [[0.040, 0.016, 0.007, 0.107, 0.066], [0.048, 0.026, 0.010, 0.103, 0.065], [0.052, 0.030, 0.011, 0.094, 0.066],
		[0.052, 0.030, 0.011, 0.070, 0.068], [0.047, 0.026, 0.010, 0.054, 0.075], [0.041, 0.022, 0.009, 0.036, 0.081], [0.038, 0.020, 0.009, 0.012, 0.083]]
	var back := half.map(func(q): return [q[0], q[1], q[2], -q[3], q[4]])
	back.reverse()
	_ws._mesh(Shapes.loft(half + back, true, true, true), black, Vector3(hx, y - 0.036, 0), raised)
	for z in [-0.080, 0.080]:
		_ws._mesh(Shapes.lathe([[0.019, 0.0], [0.0215, 0.003], [0.0225, 0.012]]), black, Vector3(hx, y + 0.008, z), raised)
	_ws._box(Vector3(0.022, 0.001, 0.07), Vector3(hx, y + 0.0572, 0), dark, raised, 0.0)

	# The display, the maker's name, and the big message lamp.
	_ws._box(Vector3(0.106, 0.007, 0.040), Vector3(0.008, y + 0.002, -0.082), black, deck, 0.002)
	_ws._quad(Vector2(0.092, 0.027), Vector3(0.008, y + 0.0058, -0.084), _ws._drawn(Vector2i(276, 81), _draw_lcd.bind(_ws), false), deck).rotation.x = -PI * 0.5
	lamp = _ws._glow(Workshop.RED)
	_ws._box(Vector3(0.030, 0.008, 0.013), Vector3(0.086, y + 0.002, -0.092), lamp, deck, 0.003)
	_ws._text("MESSAGE", Vector3(0.086, y + 0.0006, -0.079), 0.0055, Color("d8d6cc"), deck).rotation.x = -PI * 0.5

	# All the lettering on the keys is on one sheet, drawn in _draw_sheet().
	var sheet := _ws._drawn(SHEET, _draw_sheet)
	var ivory := _ws._mat(Color("dcd8ca"), 0.5)
	_ws._box(Vector3(0.068, 0.002, 0.084), Vector3(0.0, y, -0.012), dark, deck, 0.001)
	for i in 12:
		var at := Vector3((i % 3 - 1) * 0.022, y + 0.004, -0.042 + (i / 3) * 0.020)
		_ws._box(Vector3(0.0185, 0.009, 0.0155), at, ivory, deck, 0.0015)
		_ws._sticker(Vector2(0.0155, 0.0125), at + Vector3(0, 0.0047, 0), sheet, Rect2((i % 3) * 96, (i / 3) * 78, 96, 78), deck, SHEET)
	# One-touch keys, each with a lamp, beside a card with names on it.
	for i in 6:
		var z := -0.0485 + i * 0.0146
		_ws._box(Vector3(0.013, 0.007, 0.0095), Vector3(0.049, y + 0.003, z), _ws._mat(Color("a9aaa5"), 0.5), deck, 0.0015)
		_ws._box(Vector3(0.0035, 0.003, 0.0035), Vector3(0.0605, y + 0.001, z), lamp if i == 0 else _ws._mat(Color("4a1c16"), 0.3), deck, 0.0008)
	_ws._box(Vector3(0.043, 0.002, 0.090), Vector3(0.0865, y, -0.012), dark, deck, 0.0008)
	_ws._sticker(Vector2(0.038, 0.0855), Vector3(0.0865, y + 0.0014, -0.012), sheet, Rect2(288, 0, 104, 234), deck, SHEET)

	# Hold, mute, redial and speaker, which has a lamp. It is off: you use the handset.
	for i in 4:
		var at := Vector3(-0.020 + i * 0.034, y + 0.003, 0.047)
		_ws._box(Vector3(0.029, 0.007, 0.0125), at, _ws._mat(Color("a9aaa5"), 0.5), deck, 0.0015)
		_ws._sticker(Vector2(0.026, 0.0095), at + Vector3(0, 0.0037, 0), sheet, Rect2(i * 98, 312, 98, 36), deck, SHEET)
	_ws._box(Vector3(0.012, 0.0025, 0.0028), Vector3(0.082, y + 0.0008, 0.0585), _ws._mat(Workshop.GREEN.darkened(0.75), 0.4), deck, 0.0008)

	# The loudspeaker, its volume rocker, and the hole for the microphone.
	for i in 6:
		_ws._box(Vector3(0.094, 0.0016, 0.0026), Vector3(0.013, y, 0.070 + i * 0.0056), hole, deck, 0.0)
	_ws._box(Vector3(0.014, 0.006, 0.030), Vector3(0.088, y + 0.002, 0.084), _ws._mat(Color("a9aaa5"), 0.5), deck, 0.002)
	for z in [0.076, 0.092]:
		_ws._box(Vector3(0.006, 0.001, 0.0013), Vector3(0.088, y + 0.0052, z), black, deck, 0.0)
	_ws._box(Vector3(0.0013, 0.001, 0.006), Vector3(0.088, y + 0.0052, 0.076), black, deck, 0.0)
	_ws._cylinder(0.0016, 0.001, Vector3(0.104, y + 0.0002, 0.084), hole, deck, -1.0, 8)

	# The curly cord to the handset, and the plug of the line at the back.
	_ws._rod(Vector3(hx, 0.069, 0.104), HANDSET_END, 0.004, black, handset)
	var bend := Vector3(-0.135, 0.011, 0.122)
	_ws._mesh(Shapes.tube(Shapes.coil(HANDSET_END, bend, 10, 0.007, 0.008)
		+ Shapes.coil(bend, Vector3(-0.128, 0.011, -0.06), 17, 0.007, 0.0), 0.0022, 2, 5), black, Vector3.ZERO, rest_cord)
	_build_cord(n)
	_ws._box(Vector3(0.014, 0.012, 0.008), Vector3(0.05, 0.022, -0.112), black, deck, 0.001)
	_ws._quad(Vector2(0.36, 0.34), Vector3(0, 0.0012, 0), _ws._blob, n).rotation.x = -PI * 0.5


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


## The lettering for the phone: digits, a card of names, and the function keys.
static func _draw_sheet(c: Control) -> void:
	var font := c.get_theme_default_font()
	var ink := Color("2a2c30")
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color("dcd8ca"))
	var letters := ["", "ABC", "DEF", "GHI", "JKL", "MNO", "PRS", "TUV", "WXY", "", "OPER", ""]
	for i in 12:
		var at := Vector2((i % 3) * 96, (i / 3) * 78)
		var tall: bool = letters[i] == ""
		c.draw_string(font, at + Vector2(0, 58 if tall else 46), "123456789*0#"[i], HORIZONTAL_ALIGNMENT_CENTER, 96, 52 if tall else 46, ink)
		c.draw_string(font, at + Vector2(0, 70), letters[i], HORIZONTAL_ALIGNMENT_CENTER, 96, 20, ink)
	c.draw_rect(Rect2(288, 0, 104, 234), Workshop.PAPER)
	var names := ["Control", "Dish 2", "Gate", "Weather", "Dr. Moe", "Home"]
	for i in names.size():
		Workshop.scrawl(c, names[i], Vector2(294, 28 + i * 39), 15.0, Color("27345a"))
		c.draw_line(Vector2(292, 37 + i * 39), Vector2(388, 37 + i * 39), Color("a5a28f"), 1.5)
	c.draw_rect(Rect2(0, 312, 392, 36), Color("a9aaa5"))
	for i in 4:
		c.draw_string(font, Vector2(i * 98, 338), ["HOLD", "MUTE", "REDIAL", "SPKR"][i], HORIZONTAL_ALIGNMENT_CENTER, 98, 23, ink)


static func _draw_lcd(c: Control, ws: Workshop) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color("8fa07c"))
	var ink := Color("1d271a")
	ws._write(c, "CONTROL ROOM", Vector2(12, 34), 27, ink)
	ws._write(c, "LINE 1", Vector2(12, 68), 24, ink)
	c.draw_string(c.get_theme_default_font(), Vector2(0, 68), "22:07", HORIZONTAL_ALIGNMENT_RIGHT, c.size.x - 12, 24, ink)
