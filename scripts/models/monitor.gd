class_name Monitor
extends RefCounted
## The monitor of the computer: a 17-inch tube in a square cabinet, with a sticky note on the corner. It stands on
## a foot that tilts and swivels. The middle of the glass is right above the middle of n. It follows a Sony
## Multiscan 17sf of 1994, with the picture at exactly 4:3:
## reference/props/desktop_computer/README.md has all about the real one.

const GLASS_AT := 0.260  ## How high that is.
const SCREEN_SIZE := Vector2(0.32, 0.24)
const FACE := 0.027  ## The front of the cabinet, before the middle of the glass.
const LABELS := Vector2i(450, 21)

const GLASS_SHADER := """
shader_type spatial;
render_mode unshaded;
uniform sampler2D tex : source_color, filter_linear;
uniform float tube = 1.0;  // how bright the ceiling light is
uniform float lamp = 1.0;  // and the lamp on the desk
uniform float fade = 0.0;  // 1: no scanlines, rim or reflections, ready to hand over to the game
void vertex() {
	vec2 c = UV * 2.0 - 1.0;
	VERTEX.z += 0.010 * (1.0 - c.x * c.x) * (1.0 - c.y * c.y);
}
void fragment() {
	vec2 c = UV * 2.0 - 1.0;
	vec3 col = texture(tex, UV).rgb;
	float sl = 0.86 + 0.14 * sin(UV.y * 150.0 * 6.2832);
	float rim = clamp(1.15 - 0.35 * dot(c, c), 0.0, 1.0);
	// The lit phosphor, and the ceiling tube and the lamp mirrored in the curved glass.
	vec3 glow = vec3(0.012, 0.03, 0.026) * rim;
	vec2 t = (c - vec2(0.52, -0.62 + 0.10 * c.x)) / vec2(0.30, 0.045);
	glow += tube * vec3(0.10, 0.12, 0.11) * exp(-dot(t * t, t * t));
	vec2 l = (c - vec2(-0.80, -0.15)) / vec2(0.10, 0.22);
	glow += lamp * vec3(0.16, 0.10, 0.045) * exp(-dot(l, l));
	ALBEDO = col * mix(sl * rim, 1.0, fade) + glow * (1.0 - fade);
}
"""

var glass: ShaderMaterial  ## What it shows is in `tex`.
var resting: StandardMaterial3D  ## The lamp that is lit when it gets no picture,
var working: StandardMaterial3D  ## and the one that is lit when it does.
var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var beige := _ws._mat(Workshop.BEIGE, 0.55)
	var pale := _ws._mat(Color("ddd4b8"), 0.5)
	var s := SCREEN_SIZE
	var m := _ws._on(n, Vector3(0, GLASS_AT, 0))  # the middle of the glass
	var line := _ws._mat(Color("6d6552"))
	var black := _ws._mat(Workshop.BLACK)
	var ink := Color("5c5747")
	# A sloping frame round the glass, in a flat front with a slightly curved top, on a deep square hood.
	_ws._mesh(Shapes.loft([
		[s.x - 0.003, s.y - 0.003, 0.0055, -0.003],
		[s.x + 0.002, s.y + 0.002, 0.006, 0.008],
		[s.x + 0.015, s.y + 0.015, 0.006, 0.0255],
		[s.x + 0.019, s.y + 0.019, 0.007, FACE],
	], false, false, true), beige, Vector3.ZERO, m)
	# Upside down, as it is the bottom edge that a loft can bow.
	_ws._mesh(Shapes.loft([
		[s.x + 0.019, s.y + 0.019, 0.007, FACE, 0.0, 0.0],
		[0.400, 0.332, 0.007, FACE, 0.006, 0.004],
		[0.406, 0.338, 0.009, 0.023, 0.006, 0.004],
		[0.406, 0.338, 0.009, -0.100, 0.006, 0.004],
		[0.398, 0.330, 0.008, -0.101, 0.006, 0.004],
	], false, false), beige, Vector3.ZERO, m).rotation.z = PI
	# The back shell is smaller, flat above and slanting up below, with air slots in both sides.
	_ws._mesh(Shapes.loft([[0.400, 0.334, 0.008, -0.1005, -0.006], [0.360, 0.300, 0.012, -0.1015, -0.002], [0.352, 0.296, 0.014, -0.270, 0.0],
		[0.344, 0.215, 0.016, FACE - 0.451, 0.036]], false), beige, Vector3.ZERO, m)
	for i in 15:
		var z := -0.125 - i * 0.0095
		for side in [-1.0, 1.0]:
			_ws._box(Vector3(0.001, 0.180, 0.0032), Vector3(side * (0.1800 - (-0.1015 - z) * 0.0237), 0.030, z), line, m, 0.0)

	# On the chin the badge, and below it a panel that hangs down under the edge: a row of buttons for the
	# picture, four arrows, two lamps and the power button.
	DesktopComputer.badge(_ws, m, Vector3(0, -0.1525, FACE), Vector2(0.027, 0.018))
	_ws._text("Meridian Color", Vector3(0.140, 0.1455, FACE + 0.0003), 0.0095, ink, m)
	for part: Array in [[Vector2(0.200, 0.030), Vector2(-0.030, -0.1770), 0.008], [Vector2(0.104, 0.048), Vector2(0.080, -0.1760), 0.016]]:
		var d: Vector2 = part[0]
		_ws._mesh(Shapes.loft([[d.x - 0.003, d.y - 0.003, part[2] - 0.0015, 0.0018], [d.x, d.y, part[2], 0.0], [d.x, d.y, part[2], -0.060]], true, false),
			beige, Vector3(part[1].x, part[1].y, FACE), m)
	var panel := FACE + 0.0018
	_ws._turned([[0.0022, 0.0], [0.0022, 0.0004], [0.0, 0.0004]], Vector3(-0.108, -0.1755, panel), line, m, 10)
	for i in 4:
		var x := -0.078 + i * 0.0225
		_button(Vector2(0.0135, 0.0060), Vector3(x, -0.1755, panel), pale, line, m)
		_ws._turned([[0.0011, 0.0], [0.0011, 0.0005], [0.0, 0.0005]], Vector3(x - 0.0098, -0.1755, panel), black, m, 8)
	_ws._facing(Vector2(0.1125, 0.00525), Vector3(-0.0585, -0.1835, panel + 0.0002), _ws._drawn(LABELS, _draw_labels), Rect2(Vector2.ZERO, LABELS), LABELS, m)
	for way: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
		_button(Vector2(0.0125, 0.0055), Vector3(0.053 + way.x * 0.0092, -0.1765 + way.y * 0.0070, panel), pale, line, m)
	resting = _lamp(Vector3(0.0800, -0.1755, panel), Workshop.AMBER, black, m)
	working = _lamp(Vector3(0.0880, -0.1755, panel), Workshop.GREEN, black, m)
	var power := Vector3(0.1075, -0.1755, panel)
	_button(Vector2(0.021, 0.0155), power, pale, line, m)
	var ring := []
	for i in 11:
		var a := lerpf(0.6, TAU - 0.6, i / 10.0)
		ring.append(power + Vector3(sin(a) * 0.0026, cos(a) * 0.0026, 0.0024))
	_ws._mesh(Shapes.tube(ring, 0.0003, 1, 4), line, Vector3.ZERO, m)
	_ws._box(Vector3(0.0006, 0.0030, 0.0006), power + Vector3(0, 0.0020, 0.0024), line, m, 0.0)

	# The foot: a round neck on a flat plate that narrows towards you.
	var foot := Vector3(0, -GLASS_AT, -0.170)
	var rows: Array[PackedVector3Array] = []
	for k: Array in [[0.0, 0.021], [0.975, 0.021], [1.0, 0.017], [1.01, 0.0]]:
		var row := PackedVector3Array()
		for p: Vector2 in [Vector2(-0.119, -0.09), Vector2(-0.119, 0.055), Vector2(-0.080, 0.125), Vector2(0.080, 0.125), Vector2(0.119, 0.055), Vector2(0.119, -0.09), Vector2(-0.119, -0.09)]:
			row.append(Vector3(p.x * k[0], k[1], p.y * k[0]))
		rows.append(row)
	_ws._mesh(Shapes.grid(rows), beige, foot, m)
	_ws._mesh(Shapes.lathe([[0.088, 0.021], [0.078, 0.026], [0.078, 0.052], [0.095, 0.085]], 32), beige, foot, m)
	_ws._quad(Vector2(0.36, 0.34), Vector3(0, 0.0012, -0.170), _ws._blob, n).rotation.x = -PI * 0.5

	# A sticky note with the bearing, stuck to the corner of the bezel.
	var note := _ws._quad(Vector2(0.05, 0.05), Vector3(-0.1765, 0.1475, FACE + 0.0035), _ws._drawn(Vector2i(128, 128), _draw_note), m)
	note.rotation = Vector3(-0.1, 0, 0.07)

	var glass_mesh := PlaneMesh.new()
	glass_mesh.orientation = PlaneMesh.FACE_Z
	glass_mesh.size = s
	glass_mesh.subdivide_width = 16
	glass_mesh.subdivide_depth = 12
	var sh := Shader.new()
	sh.code = GLASS_SHADER
	glass = ShaderMaterial.new()
	glass.shader = sh
	_ws._mesh(glass_mesh.get_mesh_arrays(), glass, Vector3.ZERO, m)


static func _draw_note(c: Control) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color("e8d45c"))
	for i in 3:
		Workshop.scrawl(c, ["horn B", "fixed!", "(again)"][i], Vector2(12, 40 + i * 34), 18.0, Color("27345a"))


## A push button with rounded ends in a dark gap, facing you.
func _button(d: Vector2, at: Vector3, m: Material, gap: Material, parent: Node3D) -> void:
	var r := d.y * 0.47
	_ws._mesh(Shapes.loft([[d.x + 0.001, d.y + 0.001, r, 0.0003]], true, false), gap, at, parent)
	_ws._mesh(Shapes.loft([[d.x - 0.001, d.y - 0.001, r - 0.0005, 0.0022], [d.x, d.y, r, 0.0015], [d.x, d.y, r, 0.0]], true, false), m, at, parent)


func _lamp(at: Vector3, c: Color, rim: Material, parent: Node3D) -> StandardMaterial3D:
	var m := _ws._glow(c)
	_ws._turned([[0.0026, 0.0], [0.0026, 0.0003], [0.0, 0.0003]], at, rim, parent, 12)
	_ws._turned([[0.0019, 0.0], [0.0019, 0.0009], [0.0, 0.0012]], at, m, parent, 12)
	return m


## What the small buttons do. The equipment is in English in every language.
static func _draw_labels(c: Control) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Workshop.BEIGE)
	for i in 5:
		c.draw_string(c.get_theme_default_font(), Vector2(12 + i * 90 - (30 if i == 0 else 0), 15), ["RESET", "COLOR", "GEOM", "SIZE", "CENTER"][i],
			HORIZONTAL_ALIGNMENT_CENTER, 90, 14, Color("5c5747"))
