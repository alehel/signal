class_name Monitor
extends RefCounted
## The monitor of the computer: a tube in a square cabinet, with a speaker on each side and a sticky note on
## the corner. It stands on a foot that tilts and swivels. The middle of the glass is right above the middle of n.

const GLASS_AT := 0.311  ## How high that is.
const SCREEN_SIZE := Vector2(0.44, 0.33)

const GLASS_SHADER := """
shader_type spatial;
render_mode unshaded;
uniform sampler2D tex : source_color, filter_linear;
uniform float tube = 1.0;  // how bright the ceiling light is
uniform float lamp = 1.0;  // and the lamp on the desk
uniform float fade = 0.0;  // 1: no scanlines, rim or reflections, ready to hand over to the game
void vertex() {
	vec2 c = UV * 2.0 - 1.0;
	VERTEX.z += 0.014 * (1.0 - c.x * c.x) * (1.0 - c.y * c.y);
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
var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	var beige := _ws._mat(Workshop.BEIGE, 0.55)
	var dark := _ws._mat(Workshop.BEIGE_DARK, 0.6)
	var s := SCREEN_SIZE
	var m := _ws._on(n, Vector3(0, GLASS_AT, 0))  # the middle of the glass
	var line := _ws._mat(Color("6d6552"))
	var ink := Color("5c5747")
	# A square cabinet: a soft dish round the glass, a flat front with crisp edges
	# whose chin bows down, narrow at the sides so that the speakers show beside the
	# glass during the game (see room.gd), then straight back before it narrows round the tube.
	var low := -0.008  # the front reaches further below the glass than above it
	_ws._mesh(Shapes.loft([
		[s.x - 0.004, s.y - 0.004, 0.008, -0.004],
		[s.x + 0.004, s.y + 0.004, 0.009, 0.010],
		[s.x + 0.014, s.y + 0.014, 0.011, 0.022],
		[s.x + 0.030, s.y + 0.030, 0.015, 0.032],
		[s.x + 0.046, s.y + 0.046, 0.018, 0.037],
	], false, false, true), beige, Vector3.ZERO, m)
	_ws._mesh(Shapes.loft([
		[s.x + 0.046, s.y + 0.046, 0.018, 0.037, 0.0, 0.0],
		[0.500, 0.460, 0.005, 0.037, low, 0.014],
		[0.506, 0.466, 0.007, 0.033, low, 0.014],
		[0.506, 0.466, 0.007, -0.070, low, 0.014],
		[0.496, 0.456, 0.006, -0.072, low, 0.012],
		[0.496, 0.456, 0.006, -0.077, low, 0.012],
		[0.500, 0.460, 0.007, -0.079, low, 0.012],
		[0.486, 0.446, 0.010, -0.120, low, 0.0],
		[0.470, 0.420, 0.012, -0.290, low, 0.0],
		[0.400, 0.310, 0.014, -0.365, low, 0.0],
		[0.400, 0.310, 0.014, -0.420, low, 0.0],
	], false), beige, Vector3.ZERO, m)
	# The seam between the front and the back shell, then vents over the top.
	_ws._mesh(Shapes.loft([[0.498, 0.458, 0.006, -0.072, low, 0.012], [0.498, 0.458, 0.006, -0.077, low, 0.012]], false, false), line, Vector3.ZERO, m)
	for i in 11:
		var z := -0.135 - i * 0.0125
		var top := low + 0.223 - (-0.120 - z) * 0.0765
		for x in [-0.118, 0.118]:
			_ws._box(Vector3(0.2, 0.003, 0.005), Vector3(x, top, z), line, m)

	# The speakers: a pod on each side, set back and turned outwards, with a
	# perforated metal grille over the whole front.
	var holes := _ws._drawn(Vector2i(64, 64), _draw_grille)
	var face := Vector2(0.093, 0.362)
	for side in [-1.0, 1.0]:
		var pod := Node3D.new()
		m.add_child(pod)
		pod.position = Vector3(side * 0.272, -0.012, 0.0)
		pod.rotation.y = side * 0.28
		_ws._mesh(Shapes.loft([[face.x - 0.001, face.y - 0.001, 0.003, -0.002], [face.x, face.y, 0.003, 0.0], [0.097, 0.366, 0.004, 0.0],
			[0.100, 0.369, 0.005, -0.003], [0.100, 0.369, 0.005, -0.075], [0.080, 0.340, 0.010, -0.115]], false), beige, Vector3.ZERO, pod)
		var grille := _ws._quad(face, Vector3(0, 0, -0.001), holes, pod)
		var uvs: PackedVector2Array = grille.arrays[Mesh.ARRAY_TEX_UV]
		for i in uvs.size():
			uvs[i] *= (face / 0.0066).round()  # the drawing is one 6.6 mm tile
		grille.arrays[Mesh.ARRAY_TEX_UV] = uvs

	# On the chin: maker's mark, mode lights, picture buttons and power.
	_ws._box(Vector3(0.017, 0.017, 0.002), Vector3(-0.193, -0.210, 0.0375), _ws._mat(Color("4d5a78"), 0.35), m, 0.0005)
	_ws._text("H", Vector3(-0.193, -0.210, 0.0388), 0.015, Color("e4e2d4"), m)
	_ws._text("HELION", Vector3(-0.148, -0.2085, 0.0376), 0.016, ink, m)
	for i in 6:
		_ws._box(Vector3(0.0036, 0.0036, 0.002), Vector3(-0.158 + i * 0.0115, -0.224, 0.0372), _ws._mat(Workshop.BLACK), m, 0.0)
	for i in 3:
		_ws._round_button(Vector3(-0.074 + i * 0.022, -0.224, 0.037), 0.0066, beige, line, m)
	var power := Vector3(0.134, -0.222, 0.037)
	_ws._round_button(power, 0.0125, beige, line, m)
	var ring := []
	for i in 13:
		var a := lerpf(0.6, TAU - 0.6, i / 12.0)
		ring.append(power + Vector3(sin(a) * 0.0042, cos(a) * 0.0042, 0.0042))
	_ws._mesh(Shapes.tube(ring, 0.0005, 1, 4), dark, Vector3.ZERO, m)
	_ws._box(Vector3(0.001, 0.005, 0.001), power + Vector3(0, 0.0032, 0.0042), dark, m, 0.0)
	_ws._box(Vector3(0.006, 0.004, 0.003), Vector3(0.164, -0.222, 0.0375), _ws._glow(Workshop.GREEN), m)

	# The tilt-and-swivel stand: a ball joint in a collar, on a low round foot.
	var foot := Vector3(0, -GLASS_AT, -0.12)
	_ws._mesh(Shapes.lathe([[0.150, 0.0], [0.153, 0.008], [0.146, 0.014], [0.102, 0.023], [0.092, 0.029], [0.090, 0.040],
		[0.0, 0.042]], 48), beige, foot, m)
	_ws._mesh(Shapes.lathe([[0.076, 0.040], [0.105, 0.056], [0.135, 0.090]], 48), dark, foot, m)
	_ws._quad(Vector2(0.42, 0.40), Vector3(0, 0.0012, -0.13), _ws._blob, n).rotation.x = -PI * 0.5

	# A sticky note with the bearing, stuck to the corner of the bezel.
	var note := _ws._quad(Vector2(0.05, 0.05), Vector3(-0.230, 0.194, 0.0405), _ws._drawn(Vector2i(128, 128), _draw_note), m)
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


## One tile of a speaker grille: staggered holes punched in painted metal.
static func _draw_grille(c: Control) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color("c4bca4"))
	for at in [Vector2(16, 16), Vector2(48, 16), Vector2(0, 48), Vector2(32, 48), Vector2(64, 48)]:
		c.draw_circle(at, 10.5, Color("2b2923"), true, -1.0, true)
