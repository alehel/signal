class_name Workshop
extends Node3D
## Where things are made: the materials, the parts, the sheets of lettering, and what joins it all
## together at the end. The mesh recipes are in shapes.gd.
##
## The station is one, with everything in it. The scripts in models/ need no more than this, so
## tools/viewer.gd can show each of them alone. Units are metres.
##
## Things that share a workshop share their materials too, and parts with the same material are
## merged across things. That keeps hundreds of small parts cheap to draw.

## One piece of the room, until _merge() joins it with the others.
class Part extends Node3D:
	var arrays: Array
	var material: Material
	var layers := 1

const TWIN := &"twin"  ## Where a part keeps what throws its shadow for it; see Station._give_shade().
const BLACK := Color("1b1c1e")
const GREEN := Color("5cff7a")
const AMBER := Color("ffa63d")
const RED := Color("ff5a3c")
const BEIGE := Color("d3c8aa")
const BEIGE_DARK := Color("a99e82")
const PAPER := Color("dcdac8")
const DESK_PAPER := Color("b9b5a2")  ## Darker than PAPER, for what lies close to the lamp on the desk.
const SIGN_WHITE := Color("dcd8c8")
const PRINT := Color("33363a")
const PEN := Color("27345a")
const RED_PEN := Color("b3261e")

## Real handwriting, traced from paper. The font has up to eight versions of each of these characters,
## as they never come out quite the same twice: they are at U+E000 + 8 * its place in HAND, and on.
const HANDWRITING: FontFile = preload("res://fonts/hand.ttf")
const HAND := "ABCDEFGHIJKLMNOPQRSTUVWXYZÆØÅabcdefghijklmnopqrstuvwxyzæøå0123456789.,:;!?'\"-()/+=&%"
const HAND_CAPITAL := 0.74  ## How high a capital is, of the size of the font.

## True once every shader has been compiled and everything can be shown.
var warm := false

var _here: Node3D = self   ## The room that is being built,
var _layer := 1            ## and its render layer.
var _parts: Array[Part] = []
var _moving: Array[Node3D] = []  ## Merged separately, so they can turn.
var _mats := {}
var _plain := {}  ## The materials in _mats, to look them up by.
var _grains := {}
var _boards: Array[StandardMaterial3D] = []  ## The stained pine; see _pines().
var _papers: Array[Dictionary] = []
var _sheets: Array[Dictionary] = []  ## How to draw each of them again.
var _outdated := false
var _reprinting := false
var _blob: StandardMaterial3D


func _ready() -> void:
	_grains = {
		"plaster": Shapes.grain(0.07, 0.035),
		"speck": Shapes.grain(0.2, 0.35, 2),
		"carpet": Shapes.grain(0.3, 0.5, 2),
		"wood": Shapes.grain(0.02, 0.3),
		"tiles": Shapes.tiles(8),
		"bricks": load("res://textures/bricks.webp"),
	}
	_blob = _flat(Color.WHITE)
	_blob.albedo_texture = Shapes.radial(Color(0, 0, 0, 0.62), Color(0, 0, 0, 0))
	_blob.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA


## Something flat against a wall: +Z leads away from the wall, and y is up.
func _on_wall(at: Vector3, turn: float) -> Node3D:
	var n := Node3D.new()
	_here.add_child(n)
	n.position = at
	n.rotation.y = turn
	return n


## Something of its own that stands along `up`, with its X axis turned towards `side`.
func _stand(at: Vector3, up: Vector3, side := Vector3.RIGHT, parent: Node3D = null) -> Node3D:
	var node := Node3D.new()
	(parent if parent else _here).add_child(node)
	var y := up.normalized()
	var x := (side - y * side.dot(y)).normalized()
	node.transform = Transform3D(Basis(x, y, x.cross(y)), at)
	return node


## A place for something that stands on `under`.
func _on(under: Node3D, at: Vector3, turn := 0.0) -> Node3D:
	var n := Node3D.new()
	under.add_child(n)
	n.position = at
	n.rotation.y = turn
	return n


# --- materials ---

## A plain surface. The same colour and roughness always give the same material.
func _mat(c: Color, rough := 0.9) -> StandardMaterial3D:
	var key := "%s/%.2f" % [c.to_html(), rough]
	if not _mats.has(key):
		var m := StandardMaterial3D.new()
		m.albedo_color = c
		m.roughness = rough
		_share(m)
		_mats[key] = m
		_plain[m] = true
	return _mats[key]


## Every distinct set of material features is another shader to compile, which
## holds up the first frame. So all plain surfaces carry vertex colours (used by
## the landscape) and emission (used by the lamps), whether they need them or not.
func _share(m: StandardMaterial3D) -> void:
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.emission_enabled = true


## A surface with grain from _grains, laid on from all sides so nothing needs UVs.
func _grained(c: Color, kind: String, density: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.albedo_texture = _grains[kind]
	m.roughness = 0.92
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3.ONE * density
	return m


## Stained pine, with its grain along the x (0), y (1) or z (2) of the room.
func _pines(along: int) -> StandardMaterial3D:
	while _boards.size() < 3:
		var m := _grained(Color("85583a"), "plaster", 9.0)
		m.roughness = 0.5
		m.uv1_scale[_boards.size()] = 0.45
		_boards.append(m)
	return _boards[along]


## The same for a part of `n`, with its grain along `way` as that is turned, to the nearest of the three.
func _pine(n: Node3D, way: Vector3) -> StandardMaterial3D:
	return _pines((n.global_basis * way).abs().max_axis_index())


func _flat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	_unshade(m)
	return m


func _unshade(m: StandardMaterial3D) -> void:
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.disable_fog = true


func _glow(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c * 0.3
	_share(m)
	m.emission = c
	return m


# --- parts ---

func _mesh(arrays: Array, m: Material, at := Vector3.ZERO, parent: Node3D = null) -> Part:
	var part := Part.new()
	part.arrays = arrays
	part.material = m
	part.position = at
	part.layers = _layer
	(parent if parent else _here).add_child(part)
	_parts.append(part)
	return part


func _box(dims: Vector3, at: Vector3, m: Material, parent: Node3D = null, bevel := -1.0) -> Part:
	return _mesh(Shapes.box(dims, bevel), m, at, parent)


func _quad(dims: Vector2, at: Vector3, m: Material, parent: Node3D = null) -> Part:
	var mesh := QuadMesh.new()
	mesh.size = dims
	return _mesh(mesh.get_mesh_arrays(), m, at, parent)


func _ball(r: float, at: Vector3, m: Material, parent: Node3D = null, segs := 20) -> Part:
	var mesh := SphereMesh.new()
	mesh.radius = r
	mesh.height = r * 2.0
	mesh.radial_segments = segs
	mesh.rings = maxi(3, segs / 2)
	return _mesh(mesh.get_mesh_arrays(), m, at, parent)


func _cylinder(r: float, h: float, at: Vector3, m: Material, parent: Node3D = null, r_top := -1.0, segs := 24) -> Part:
	var mesh := CylinderMesh.new()
	mesh.top_radius = r_top if r_top >= 0.0 else r
	mesh.bottom_radius = r
	mesh.height = h
	mesh.radial_segments = segs
	mesh.rings = 0
	return _mesh(mesh.get_mesh_arrays(), m, at, parent)


## A round bar from a to b, `r_a` thick, or tapering to `r_b` at b.
func _rod(a: Vector3, b: Vector3, r_a: float, m: Material, parent: Node3D = null, r_b := -1.0) -> Part:
	var bar := _cylinder(r_a, a.distance_to(b), (a + b) * 0.5, m, parent, r_b, 8)
	bar.quaternion = Quaternion(Vector3.UP, (b - a).normalized())
	return bar


## A turned part that faces you: a list of [radius, height above the panel].
func _turned(profile: Array, at: Vector3, m: Material, parent: Node3D, segs := 16) -> void:
	_mesh(Shapes.lathe(profile, segs), m, at, parent).rotation.x = PI * 0.5


## Four mouldings with mitred corners around an opening, facing +Z. The profile's y runs
## from the opening outwards.
func _frame(opening: Vector2, at: Vector3, profile: PackedVector2Array, m: Material, parent: Node3D = null) -> void:
	for i in 4:
		var across := opening.x if i % 2 == 0 else opening.y
		var out := Vector2.from_angle((i + 1) * PI * 0.5)
		var bar := _mesh(Shapes.moulding(profile, across, Vector2.ONE), m,
			at + Vector3(out.x * opening.x, out.y * opening.y, 0) * 0.5, parent)
		bar.rotation.z = i * PI * 0.5


## A label lying flat, face up, showing the part of a drawn sheet inside `cut` (pixels).
func _sticker(dims: Vector2, at: Vector3, m: StandardMaterial3D, cut: Rect2, parent: Node3D, whole: Vector2i) -> void:
	var label := _quad(dims, at, m, parent)
	label.rotation.x = -PI * 0.5
	var uvs: PackedVector2Array = label.arrays[Mesh.ARRAY_TEX_UV]
	for i in uvs.size():
		uvs[i] = (cut.position + uvs[i] * cut.size) / Vector2(whole)
	label.arrays[Mesh.ARRAY_TEX_UV] = uvs


## An upright label, showing the part of a drawn sheet inside `cut` (pixels).
func _facing(dims: Vector2, at: Vector3, m: Material, cut: Rect2, whole: Vector2i, parent: Node3D) -> void:
	var label := _quad(dims, at, m, parent)
	var uvs: PackedVector2Array = label.arrays[Mesh.ARRAY_TEX_UV]
	for i in uvs.size():
		uvs[i] = (cut.position + uvs[i] * cut.size) / Vector2(whole)
	label.arrays[Mesh.ARRAY_TEX_UV] = uvs


## Printed lettering, `h` metres tall.
func _text(s: String, at: Vector3, h: float, c: Color, parent: Node3D) -> Label3D:
	var l := Label3D.new()
	l.text = s
	l.font_size = 48
	l.pixel_size = h / 48.0
	l.outline_size = 0
	l.modulate = c
	l.shaded = true
	l.double_sided = false
	l.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	l.position = at
	l.layers = _layer
	parent.add_child(l)
	return l


func _screw(at: Vector3, r: float, parent: Node3D) -> void:
	_mesh(Shapes.lathe([[r, 0.0], [r * 0.85, r * 0.35], [0.0, r * 0.5]], 10), _mat(Color("b4b8ba"), 0.3), at, parent).rotation.x = PI * 0.5
	var slot := _box(Vector3(r * 1.5, r * 0.3, r * 0.2), at + Vector3(0, 0, r * 0.45), _mat(Color("4d4b44")), parent, 0.0)
	slot.rotation.z = at.x * 41.0 + at.y * 67.0  # no two alike


## The head of a screw that is sunk into what it holds, facing +Z.
func _countersunk(at: Vector3, parent: Node3D) -> void:
	var s := Node3D.new()
	parent.add_child(s)
	s.position = at
	_mesh(Shapes.lathe([[0.0052, 0.0], [0.0044, 0.0012], [0.0, 0.0014]], 10), _mat(Color("8d9294"), 0.25), Vector3.ZERO, s).rotation.x = PI * 0.5
	_box(Vector3(0.0070, 0.0016, 0.0006), Vector3(0, 0, 0.0015), _mat(Color("2a2d2f"), 0.25), s, 0.0).rotation.z = fmod(at.x * 37.0 + at.y * 53.0, PI)


## The head of a bolt with six sides, on a surface that faces you.
func _bolt(at: Vector3, r: float, parent: Node3D) -> void:
	_mesh(Shapes.turned([[r, 0.0], [r * 0.9, r * 0.7], [0.0, r * 0.7]], 6, true), _mat(Color("b4b8ba"), 0.5), at, parent).basis = Basis(Vector3.RIGHT, PI * 0.5) * Basis(Vector3.UP, at.y * 47.0 + at.x * 31.0)


## A round bar with flat ends and smooth sides.
func _barrel(a: Vector3, b: Vector3, r: float, m: Material, parent: Node3D, segs := 8) -> void:
	_cylinder(r, a.distance_to(b), (a + b) * 0.5, m, parent, -1.0, segs).quaternion = Quaternion(Vector3.UP, (b - a).normalized())


## Half a shell, open below.
func _cup_pull() -> Array:
	var rows: Array[PackedVector3Array] = []
	for j in 6:
		var a := j / 5.0 * PI * 0.55
		var row := PackedVector3Array()
		for i in 13:
			var k := sin((i / 6.0 - 1.0) * PI * 0.5)
			var bulge := pow(1.0 - pow(absf(k), 3.0), 0.5)
			row.append(Vector3(k * 0.053, cos(a) * 0.024 * bulge, sin(a) * 0.021 * bulge))
		rows.append(row)
	return Shapes.grid(rows)


## A square plate with a round socket sunk into a collar, facing +Z.
func _socket(at: Vector3, parent: Node3D) -> void:
	var plate := _mat(Color("bdb89f"), 0.5)
	_box(Vector3(0.074, 0.07, 0.008), at + Vector3(0, 0, 0.003), plate, parent, 0.0025)
	_mesh(Shapes.lathe([[0.0235, 0.0], [0.0235, 0.003], [0.0225, 0.004], [0.0205, 0.004], [0.019, 0.0006]], 24), plate, at + Vector3(0, 0, 0.007), parent).rotation.x = PI * 0.5
	_mesh(Shapes.lathe([[0.0195, 0.0], [0.0, 0.0]], 24), _mat(Color("8f8b77"), 0.5), at + Vector3(0, 0, 0.0078), parent).rotation.x = PI * 0.5
	for x in [-0.0075, 0.0075]:
		_cylinder(0.0024, 0.001, at + Vector3(x, 0, 0.0083), _mat(BLACK, 0.6), parent, -1.0, 8).rotation.x = PI * 0.5
	for y in [-0.0165, 0.0165]:
		_box(Vector3(0.005, 0.005, 0.0024), at + Vector3(0, y, 0.0088), _mat(Color("a4a6a6"), 0.25), parent, 0.0)


## A round knob on a skirt, turned `aim` from straight up.
func _knob(at: Vector3, r: float, parent: Node3D, aim := 0.0) -> void:
	var black := _mat(BLACK, 0.4)
	_turned([[r * 1.35, 0.0], [r * 1.35, 0.0018], [r, 0.0045], [r * 0.93, r * 0.9 + 0.004], [r * 0.82, r + 0.005]], at, black, parent, 22)
	_turned([[r * 0.82, r + 0.005], [0.0, r + 0.0051]], at, _mat(Color("8c9192"), 0.3), parent, 22)
	var out := Vector3(sin(aim), cos(aim), 0)
	_box(Vector3(0.0018, r * 0.62, 0.0008), at + out * r * 0.42 + Vector3(0, 0, r + 0.0052), _mat(Color("2c2e31"), 0.4), parent, 0.0).rotation.z = -aim
	_box(Vector3(0.0018, r * 0.30, 0.0010), at + out * r * 1.18 + Vector3(0, 0, 0.0035), _mat(Color("e4e2d4")), parent, 0.0).rotation.z = -aim


## Something chromed on the wall of `n`. Nothing in the station reflects, so each point gets the
## brightness of what it would show to someone standing in front: the lamp, the tiles or the floor.
func _chrome(arrays: Array, at: Vector3, n: Node3D, turn := Basis.IDENTITY) -> Part:
	var eye := Vector3(0.0, 0.5, 1.0).normalized()
	var shine := PackedColorArray()
	for v: Vector3 in arrays[Mesh.ARRAY_NORMAL]:
		var up := (turn * v).normalized()
		var to := up * up.dot(eye) * 2.0 - eye
		var k := to.y + 0.25 * to.x
		var c := Color("4b5655").lerp(Color("8f9897"), smoothstep(-0.55, -0.05, k))
		shine.append(c.lerp(Color("cdd2cf"), smoothstep(0.25, 0.75, k)))
	arrays[Mesh.ARRAY_COLOR] = shine
	var part := _mesh(arrays, _mat(Color.WHITE, 0.2), at, n)
	part.basis = turn
	return part


## A push button in a dark ring, facing you.
func _round_button(at: Vector3, r: float, m: Material, gap: Material, parent: Node3D) -> void:
	_mesh(Shapes.lathe([[r * 1.15, 0.0], [r * 1.15, 0.0006], [0.0, 0.0006]], 24), gap, at, parent).rotation.x = PI * 0.5
	_mesh(Shapes.lathe([[r, 0.0], [r, 0.003], [r * 0.85, 0.004], [0.0, 0.004]], 24), m, at, parent).rotation.x = PI * 0.5


## A closed book lying down: covers, spine and pages. Returns the height of its top.
func _book(c: Color, dims: Vector3, at: Vector3, turn: float, parent: Node3D) -> float:
	var b := Node3D.new()
	parent.add_child(b)
	b.position = at
	b.rotation.y = turn
	var cover := _mat(c, 0.6)
	for y in [0.0015, dims.y - 0.0015]:
		_box(Vector3(dims.x, 0.003, dims.z), Vector3(0, y, 0), cover, b, 0.0)
	_box(Vector3(dims.x, dims.y, 0.004), Vector3(0, dims.y * 0.5, dims.z * 0.5), cover, b, 0.0015)
	_box(Vector3(dims.x - 0.008, dims.y - 0.006, dims.z - 0.006), Vector3(0, dims.y * 0.5, 0), _mat(Color("d9d2bb")), b, 0.0)
	return at.y + dims.y


# --- lamps ---

## A lamp that shines on the room being built. `at` is in `parent`, or else in the room.
func _omni(at: Vector3, c: Color, energy: float, reach: float, parent: Node3D = null) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.position = at
	l.light_color = c
	l.light_energy = energy
	l.omni_range = reach
	l.light_cull_mask = _layer
	(parent if parent else _here).add_child(l)
	return l


## Makes a light go on and off with the one of that name. The station does it: here they stay on.
func _switched(_light: String, _source: Light3D) -> void:
	pass


## The same for a glowing material. `_off` is its colour then.
func _shine(_light: String, m: StandardMaterial3D, _off: Color) -> StandardMaterial3D:
	return m


## A small light on a panel. The station makes it blink `_rate` times faster or slower: here it is steady.
func _led(at: Vector3, c: Color, _rate: float, parent: Node3D) -> StandardMaterial3D:
	var m := _glow(c)
	_box(Vector3(0.009, 0.007, 0.005), at, m, parent)
	return m


# --- what is printed on things ---

func _oval(at: Vector2, size: Vector2, turn := 0.0) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 20:
		pts.append(at + (Vector2.from_angle(i * TAU / 20.0) * size).rotated(turn))
	return pts


## A material showing what `draw` paints, rendered once. `draw` gets the canvas.
## `density` is how many pixels there are to each of those that `draw` counts in.
func _drawn(px: Vector2i, draw: Callable, opaque := true, density := 1) -> StandardMaterial3D:
	var m := _mat(Color.WHITE).duplicate() as StandardMaterial3D
	_sheets.append({"px": px, "draw": draw, "density": density, "mat": m})
	m.albedo_texture = _print_sheet(_sheets[-1]).get_texture()
	if not opaque:
		_unshade(m)
	return m


## The same for materials with their own shaders, where the picture goes into `slot`: this one, and
## `others` that need it too.
func draw_into(m: ShaderMaterial, slot: String, px: Vector2i, draw: Callable, others: Array[ShaderMaterial] = []) -> void:
	var view := _print_sheet({"px": px, "draw": draw, "density": 1, "mat": m})
	_papers[-1].merge({"slot": slot, "others": others})
	for each: ShaderMaterial in [m] + others:
		each.set_shader_parameter(slot, view.get_texture())


func _print_sheet(sheet: Dictionary) -> SubViewport:
	var view := SubViewport.new()
	view.size = sheet.px * sheet.density
	view.disable_3d = true
	view.transparent_bg = true
	view.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(view)
	var c := Control.new()
	c.size = sheet.px
	c.scale = Vector2.ONE * sheet.density
	c.draw.connect((sheet.draw as Callable).bind(c))
	view.add_child(c)
	_papers.append({"view": view, "mat": sheet.mat})
	return view


## Draws everything again, in the language that was just chosen. The lettering that is made of
## Label3D follows by itself.
func reprint() -> void:
	_outdated = true
	if _reprinting or DisplayServer.get_name() == "headless":
		return
	_reprinting = true
	while not warm:
		await get_tree().process_frame
	while _outdated:
		_outdated = false
		for sheet in _sheets:
			_print_sheet(sheet)
		await _settle_papers()
	_reprinting = false


## Swaps the drawn papers for copies with mipmaps, so small print doesn't shimmer.
func _settle_papers() -> void:
	if DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	for p in _papers:
		var img: Image = p.view.get_texture().get_image()
		img.generate_mipmaps()
		var picture := ImageTexture.create_from_image(img)
		if p.has("slot"):
			for m: ShaderMaterial in [p.mat] + p.others:
				m.set_shader_parameter(p.slot, picture)
		else:
			p.mat.albedo_texture = picture
		p.view.queue_free()
	_papers.clear()


## A piece of a drawn sheet, from pixels to texture coordinates.
func _portion(r: Rect2, whole: Vector2i) -> Rect2:
	return Rect2(r.position / Vector2(whole), r.size / Vector2(whole))


## For Shapes.sheet(), when the sheet is flat.
func _level(_x: float, _y: float) -> float:
	return 0.0


## In the language of the player, if locale/ has it. So do _centred() and scrawl().
func _write(c: Control, s: String, at: Vector2, fs: int, col: Color) -> void:
	c.draw_string(c.get_theme_default_font(), at, tr(s), HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)


func _centred(c: Control, s: String, y: float, w: float, fs: int, col: Color, x := 0.0) -> void:
	c.draw_string(c.get_theme_default_font(), Vector2(x, y), tr(s), HORIZONTAL_ALIGNMENT_CENTER, w, fs, col)


## Writes `s` by hand from `at` on the baseline; `h` is the height of a capital, and the line rises by
## `slope` along the way. Only the first `count` letters, if that is given. Returns how wide it all is.
static func scrawl(c: CanvasItem, s: String, at: Vector2, h: float, col: Color, count := 999, slope := 0.0) -> float:
	s = TranslationServer.translate(s)
	var rng := RandomNumberGenerator.new()
	rng.seed = s.hash()
	var fs := roundi(h / HAND_CAPITAL)
	var x := at.x
	var used := {}  # the version of each letter that was written last
	for n in s.length():
		var code := s.unicode_at(n)
		var place := HAND.find(s[n])
		if place >= 0:
			var first := 0xE000 + place * 8
			var versions := 1
			while versions < 8 and HANDWRITING.has_char(first + versions):
				versions += 1
			var v := rng.randi_range(0, versions - 1)
			if versions > 1 and used.get(place, -1) == v:
				v = (v + 1) % versions
			used[place] = v
			code = first + v
		var foot := at.y - slope * (x - at.x) + rng.randf_range(-0.01, 0.01) * h
		if n < count:
			HANDWRITING.draw_char(c.get_canvas_item(), Vector2(x, foot), code, fs, col)
		x += HANDWRITING.get_char_size(code, fs).x
	return x - at.x


# --- joining it all ---

## Joins all parts that share a kind of surface and layer into one mesh.
func _merge() -> void:
	var groups := {}
	for part in _parts:
		var root: Node3D = self
		# What moves inside a room comes after the room itself, and wins.
		for m in _moving:
			if m.is_ancestor_of(part):
				root = m
		var xf := part.transform
		var up := part.get_parent()
		while up != root:
			xf = (up as Node3D).transform * xf
			up = up.get_parent()
		# Plain surfaces that differ only in colour become one: the colour moves
		# from the material to the mesh.
		var material := part.material as StandardMaterial3D
		var color := Color.WHITE
		if material and _plain.has(material) and part.arrays[Mesh.ARRAY_COLOR] == null:
			color = material.albedo_color
			material = _mat(Color.WHITE, material.roughness)
		var key := [root, material if material else part.material, part.layers]
		if not groups.has(key):
			groups[key] = []
		groups[key].append([part.arrays, xf, color])
	for key in groups:
		var joined := MeshInstance3D.new()
		joined.mesh = Shapes.join(groups[key])
		joined.material_override = key[1]
		joined.layers = key[2]
		var is_clear: bool = key[1] is BaseMaterial3D and key[1].transparency == BaseMaterial3D.TRANSPARENCY_ALPHA
		if is_clear or not _casts_shadow(key[0]):  # glass would throw the shadow of a wall
			joined.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		key[0].add_child(joined)
	for part in _parts:
		part.queue_free()
	_parts.clear()


## Makes something throw a shadow, or not.
static func throw_shadow(part: GeometryInstance3D, on: bool) -> void:
	if part.has_meta(TWIN):
		(part.get_meta(TWIN) as Node3D).visible = on
	else:
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if on else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Whether what is merged under this node throws shadows. A lamp redraws all of its shadows whenever
## something that casts one moves, so what moves doesn't, unless it says so here.
func _casts_shadow(root: Node3D) -> bool:
	return root == self
