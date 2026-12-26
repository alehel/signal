class_name WireGate
extends RefCounted
## The gate to the dishes: steel bars with wire mesh between them, and a sign. n is at the foot of the post
## with the hinges, on the ground. The gate goes along +X from there, and swings with n.

## Chain link: meshes of 5 cm of wire of 3 mm. UV is in metres. Further away it is an even veil, or it would flicker.
const LINK := "shader_type spatial;
render_mode cull_disabled, diffuse_lambert, depth_draw_never, shadows_disabled;
const float WIRE = 0.03;  // half as thick, in meshes
varying vec2 at;
void vertex() {
	at = UV;
}
void fragment() {
	vec2 d = vec2(at.x + at.y, at.x - at.y) / 0.0707;
	vec2 px = max(fwidth(d), vec2(0.0001));
	vec2 r = max(vec2(WIRE), px * 0.5);
	vec2 c = clamp((r + px * 0.5 - abs(fract(d + 0.5) - 0.5)) / px, 0.0, 1.0) * WIRE / r;
	c = mix(c, vec2(WIRE * 2.0), smoothstep(0.4, 1.0, px));
	ALBEDO = vec3(0.133, 0.165, 0.197);
	ALPHA = 1.0 - (1.0 - c.x) * (1.0 - c.y);
}"

const SHEET := Vector2i(640, 256)

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


## `long` is from post to post, and `rise` how much higher the ground is at the other one.
func build(n: Node3D, long: float, rise: float) -> void:
	var steel := _ws._mat(Color("8f999d"), 0.6)
	var wire := _ws._mat(Color("66717a"), 0.6)
	var from := Vector3(0.12, 0.0, 0)
	var to := Vector3(long - 0.12, rise, 0)
	for y in [0.14, 1.0, 1.86]:
		_ws._rod(from + Vector3(0, y, 0), to + Vector3(0, y, 0), 0.024, steel, n)
	for k in [0.0, 0.5, 1.0]:
		var foot := from.lerp(to, k)
		_ws._rod(foot + Vector3(0, 0.14, 0), foot + Vector3(0, 1.86, 0), 0.024, steel, n)
	wires(_ws, from, to, 1.82, wire, link(), n)
	for y: float in [0.32, 1.68]:  # the hinges
		_ws._cylinder(0.036, 0.10, Vector3(0.10, y, 0), steel, n, -1.0, 10)
		_ws._box(Vector3(0.12, 0.05, 0.012), Vector3(0.08, y, 0), steel, n, 0.0)
	var prints := _ws._drawn(SHEET, _draw_sheet.bind(_ws))
	var plate := from.lerp(to, 0.5) + Vector3(0, 1.36, 0.032)
	_ws._box(Vector3(0.94, 0.39, 0.006), plate, steel, n, 0.002)
	_ws._mesh(Shapes.sheet(Vector2(0.92, 0.368), Rect2(0, 0, 1, 1), _ws._level, 1), prints, plate + Vector3(0, 0, 0.0036), n)


## Each fence has one of its own, since ruin.gd changes it.
static func link() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = LINK
	return m


## Chain link from one post to the next, tied to three wires. The fence has the same.
static func wires(ws: Workshop, a: Vector3, b: Vector3, high: float, wire: Material, mesh: Material, parent: Node3D) -> void:
	for y: float in [0.05, high * 0.5, high - 0.02]:
		_thread(ws, a + Vector3(0, y, 0), b + Vector3(0, y, 0), 0.004, wire, parent)
	var long := a.distance_to(b)
	var corners := [a + Vector3(0, 0.03, 0), a + Vector3(0, high, 0), b + Vector3(0, high, 0), b + Vector3(0, 0.03, 0)]
	var uv := [Vector2.ZERO, Vector2(0, high), Vector2(long, high), Vector2(long, 0)]
	var out := (b - a).cross(Vector3.UP).normalized()
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array(corners)
	arrays[Mesh.ARRAY_NORMAL] = PackedVector3Array([out, out, out, out])
	arrays[Mesh.ARRAY_TEX_UV] = PackedVector2Array(uv)
	arrays[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3])
	ws._mesh(arrays, mesh, Vector3.ZERO, parent)


## A wire with only three sides.
static func _thread(ws: Workshop, a: Vector3, b: Vector3, r: float, m: Material, parent: Node3D) -> void:
	var it := ws._cylinder(r, a.distance_to(b), (a + b) * 0.5, m, parent, -1.0, 3)
	it.quaternion = Quaternion(Vector3.UP, (b - a).normalized())


static func _draw_sheet(c: Control, ws: Workshop) -> void:
	var ink := Workshop.PRINT
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Workshop.SIGN_WHITE)
	c.draw_rect(Rect2(Vector2.ZERO, c.size).grow(-9), Color("a8322a"), false, 7.0)
	ws._centred(c, "DISHES 1, 2 AND 3", 82, SHEET.x, 48, ink)
	ws._centred(c, "They move without warning", 140, SHEET.x, 33, ink)
	ws._centred(c, "Keep the gate shut", 188, SHEET.x, 33, ink)
	ws._centred(c, "R.R.O.", 228, SHEET.x, 20, Color("a8322a"))
