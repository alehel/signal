class_name Goggles
extends RefCounted
## The star goggles, which know the constellations. They lie on the table in the control room until
## you take them. Then they are out of sight, and a key puts them on and takes them off (the action
## "goggles" in the Input Map). Through them, the figures light up between the stars, and the one
## you look at gets its name. When a star has gone, they can't finish its figure: they begin to draw it,
## stop short, report an error, and try again.

const PLACE := Vector3(1.86, Station.TOP, 4.08)  ## Where they lie, on the table in the control room.
const TURN := PI + 0.3
const SIZE := Vector3(0.168, 0.074, 0.040)       ## Of the part in front of your eyes, without the lenses and the strap.
const LENS := Vector2(0.041, 0.031)              ## How far each lens is from the middle, and its radius.
const AWAY := Vector3(-0.04, -0.17, -0.20)       ## Where they come from as you put them on, seen from your eyes: just out of view.
const AWAY_TURN := Vector3(0.45, 0.50, 0.12)
const AT_EYES := Vector3(0.0, 0.0, -0.09)
const WORN_SIZE := 0.55    ## Small and close to your eyes, as the chart you carry, so that they don't reach into the walls.
const WEAR_SEC := 0.8      ## To put them on or take them off.
const DARK_AT := 0.65      ## When they cover your eyes, as a part of that: just before you see through them.
const FADE_SEC := 0.5

const LINE := Color("7fb4d6")
const AIMED := Color("d2f0ff")  ## The figure you look at.
const FAINT := 0.34        ## How clear the others are.
const WIDE := 0.30         ## Of a line, in degrees. It is soft, so it looks about half of that.
const GAP := 0.65          ## Between a line and its star, in degrees.
const NEAR := 9.0          ## This close to a figure, in degrees, you look at it.
const NAME_AT := 20.0      ## How far away the name is, in metres. Further out it would fade in the haze.
const NAME_HIGH := 0.028   ## How high it is, per metre of that.

const ERROR := "STAR NOT FOUND"
const FAILED := Color("ff6a4d")
const DRAW_SEC := 1.8      ## To draw a figure that has lost a star, as far as it goes,
const FAIL_SEC := 2.2      ## to report the error,
const RETRY_SEC := 0.6     ## and until the next try.
const REACHED := 0.55      ## How much there is of the line to the lost star.

## Figures that don't fit on any of the charts, as in Charts.FIGURES but without a place for the name.
const FIGURES := {
	"THE GREAT BEAR": [[13.79, 49.3, 13.40, 54.9, 12.90, 56.0, 12.26, 57.0, 11.90, 53.7, 11.03, 56.4, 11.06, 61.75, 12.26, 57.0]],
	"CASSIOPEIA": [[0.15, 59.15, 0.675, 56.5, 0.945, 60.7, 1.43, 60.2, 1.91, 63.7]],
	"THE TRIANGLE": [[1.88, 29.6, 2.16, 35.0, 2.29, 33.8, 1.88, 29.6]],
	"THE DOLPHIN": [[20.55, 11.3, 20.63, 14.6, 20.66, 15.9, 20.78, 16.1, 20.72, 15.1, 20.63, 14.6]],
	"THE WATER CARRIER": [[21.53, -5.6, 22.10, -0.3, 22.36, -1.4, 22.48, 0.0, 22.59, -0.1]],
	"THE FISHES": [[23.67, 5.6, 23.47, 6.4, 23.29, 3.3, 23.45, 1.3, 23.70, 1.8, 23.67, 5.6, 23.99, 6.9, 0.81, 7.6, 1.05, 7.9, 1.50, 6.1, 1.69, 5.5, 2.03, 2.8, 1.76, 9.2, 1.52, 15.3]],
	"THE WHALE": [[3.04, 4.1, 2.72, 3.2, 2.66, 0.33, 2.32, -3.0, 1.86, -10.3, 1.14, -10.2, 0.32, -8.8, 0.73, -18.0]],
	"THE HUNTING DOGS": [[12.93, 38.3, 12.56, 41.4]],
}

## The inside of the goggles: two round lenses that run together, with the bridge of the nose between them.
const VISOR := "shader_type canvas_item;
uniform vec2 size = vec2(1280.0, 720.0);
uniform float worn;
uniform float dark;
void fragment() {
	// Half the height is 1, and x goes by how wide the window is.
	vec2 at = (UV * 2.0 - 1.0) * vec2(size.x / size.y, 1.0);
	float apart = max(size.x / size.y - 0.98, 0.0);
	vec2 eye = vec2(max(abs(at.x) - apart, 0.0), at.y);
	float edge = 0.94 - length(eye);  // one wide window with round ends,
	float nose = length((at - vec2(0.0, 1.22)) * vec2(1.0, 0.8)) - 0.42;  // less the nose
	edge = -log(exp(-edge * 14.0) + exp(-nose * 14.0)) / 14.0;
	float rim = smoothstep(0.012, 0.0, edge);
	float shade = 0.55 * exp(-max(edge, 0.0) * 9.0);
	vec3 c = mix(vec3(0.0), vec3(0.10, 0.20, 0.27), smoothstep(-0.03, 0.0, edge) * rim * worn);
	COLOR = vec4(c * (1.0 - dark), max(max(rim, shade) * worn, dark));
}"

var held := false
var front := 0.0       ## How far the dark has spread at the end, in degrees from where the missing star was.
var worn := false      ## Whether they are on, or on their way there.
var aimed := ""        ## The figure you look at, or "".

var _st: Station
var _body: Node3D
var _shade: Node3D     ## What only shows on the table: their shadow.
var _layer := 1
var _raised := 0.0     ## How far they are from out of view (0) to your eyes (1).
var _visor: ColorRect  ## What you see of them when they are on.
var _sky: Node3D       ## The figures and the name, around your eyes.
var _name: Label3D
var _named := ""
var _figures := {}     ## Each has its `lines`, as pairs of directions; its `mat`; and how `bright` it is, 0 to 1.
var _on := 0.0         ## How far the figures have faded in.
var _broken := ""      ## The figure that has lost a star, or "".
var _path: Array[PackedVector3Array] = []  ## Its lines as they are drawn. The last goes to the lost star.
var _try := 0.0        ## Seconds into this try.
var _shown := -1.0     ## How many of its lines the mesh has now, or -1 when that has to be made again.


func _init(station: Station) -> void:
	_st = station


# --- building ---

func build() -> void:
	_build_body()
	_sky = Node3D.new()
	_st.sky.add_child(_sky)
	var soft := Shapes.radial(Color.WHITE, Color(1, 1, 1, 0), 0.3)
	for figure: String in all_figures():
		_build_figure(figure, all_figures()[figure], soft)
	_name = _st._text("", Vector3.ZERO, NAME_HIGH * NAME_AT, AIMED, _sky)
	_name.shaded = false


## Every figure they know: the name, and the lines through its stars.
static func all_figures() -> Dictionary:
	var all := FIGURES.merged(Charts.AROUND)
	for figure: String in Charts.FIGURES:
		all[figure] = Charts.FIGURES[figure].slice(1)  # without the place for the name
	return all


## A dark housing with two lenses in front, two rubber cups for your eyes, and a strap.
## The lenses are towards +Z, away from your eyes.
func _build_body() -> void:
	_body = Node3D.new()
	_st.add_child(_body)
	_st._moving.append(_body)
	var grey := _st._mat(Color("5a6266"), 0.55)
	var dark := _st._mat(Color("1d2022"), 0.6)
	var steel := _st._mat(Color("a4a6a6"), 0.3)
	var w := SIZE.x
	var h := SIZE.y
	var z := SIZE.z * 0.5
	_st._mesh(Shapes.loft([[w - 0.014, h - 0.014, 0.024, z], [w, h, 0.030, z - 0.007], [w, h, 0.030, 0.007 - z], [w - 0.014, h - 0.014, 0.024, -z]]), grey, Vector3.ZERO, _body)
	var glass := _st._glow(Color("4f8fc4"))
	glass.albedo_color = Color("16283f")
	glass.emission_energy_multiplier = 0.22
	for side in [-1.0, 1.0]:
		var at := Vector3(side * LENS.x, 0, 0)
		var r := LENS.y
		# A barrel around each lens, with a ring to focus it.
		_turned([[r + 0.002, 0.0], [r + 0.002, 0.020], [r, 0.022], [r - 0.004, 0.022], [r - 0.005, 0.014]], at + Vector3(0, 0, z), dark, 1.0)
		_turned([[r + 0.0035, 0.007], [r + 0.0035, 0.013], [r + 0.002, 0.014]], at + Vector3(0, 0, z), steel, 1.0)
		_turned([[r - 0.005, 0.014], [r * 0.5, 0.017], [0.0, 0.018]], at + Vector3(0, 0, z), glass, 1.0)
		# And a cup for the eye behind it.
		_turned([[r - 0.002, 0.0], [r + 0.002, 0.016], [r - 0.001, 0.018], [r - 0.006, 0.006]], at - Vector3(0, 0, z), dark, -1.0)
		_turned([[r - 0.006, 0.006], [0.0, 0.007]], at - Vector3(0, 0, z), glass, -1.0)
		_st._box(Vector3(0.008, 0.034, 0.016), Vector3(side * (w * 0.5 + 0.001), 0, -0.004), steel, _body, 0.002)
	_st._cylinder(0.008, 0.007, Vector3(0.0, h * 0.5 + 0.002, 0), _st._mat(Color("d9702c"), 0.6), _body)
	_st._text("STAR FINDER", Vector3(0, h * 0.5 - 0.0125, z + 0.0006), 0.0050, Color("d8d6c8"), _body)
	# The strap goes round the back of your head. On its own, it falls together a little.
	var loop := []
	for i in 13:
		var a := i * PI / 12.0
		loop.append(Vector3(cos(a) * (w * 0.5 + 0.004), 0, -0.006 - sin(a) * 0.062 + 0.006 * sin(a * 6.0)))
	_st._mesh(Shapes.tube(loop, 0.0018, 3, 6), _st._mat(Color("30383a"), 0.9), Vector3.ZERO, _body).scale.y = 6.5
	_shade = Node3D.new()
	_body.add_child(_shade)
	_st._moving.append(_shade)
	_st._mesh(Shapes.halo(Vector2(w - 0.02, 0.10), 0.03, 0.8), _st._blob, Vector3(0, 0.0012 - h * 0.5, -0.015), _shade).rotation.x = -PI * 0.5
	_body.transform = Transform3D(Basis(Vector3.UP, TURN), PLACE + Vector3(0, h * 0.5, 0))


## Something round that points forward (1) or back (-1).
func _turned(profile: Array, at: Vector3, m: Material, way: float) -> void:
	_st._mesh(Shapes.lathe(profile, 32), m, at, _body).rotation.x = way * PI * 0.5


## Its lines, as soft strips that each cover a piece of the sky.
func _build_figure(figure: String, lines: Array, soft: Texture2D) -> void:
	var pairs: Array[PackedVector3Array] = []
	for line: Array in lines:
		for i in range(2, line.size(), 2):
			var a := _st.sky.place(line[i - 2], line[i - 1])
			var b := _st.sky.place(line[i], line[i + 1])
			pairs.append(PackedVector3Array([a, b]))
	var m := _st._flat(LINE)
	m.albedo_texture = soft
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	var it := MeshInstance3D.new()
	it.mesh = _strips(pairs, pairs.size())
	it.material_override = m
	it.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_sky.add_child(it)
	var nest := _st.sky.place(Charts.STARS[Console.MISSING][0], Charts.STARS[Console.MISSING][1])
	var near := INF
	for pair in pairs:
		near = minf(near, rad_to_deg(minf(pair[0].angle_to(nest), pair[1].angle_to(nest))))
	# The figure of that star itself has its own way to fail; see lose().
	_figures[figure] = {"lines": pairs, "mat": m, "bright": 0.0, "node": it, "near": near if near > 0.2 else INF}


## The lines, up to a number of them: 2.5 is two and a half.
func _strips(pairs: Array[PackedVector3Array], count: float) -> ArrayMesh:
	var verts := PackedVector3Array()
	var uvs := PackedVector2Array()
	for i in ceili(count):
		var a := pairs[i][0]
		var b := pairs[i][1]
		var part := minf(deg_to_rad(GAP) / a.angle_to(b), 0.3)
		var from := a.slerp(b, part)
		var to := a.slerp(b, lerpf(part, 1.0 - part, minf(1.0, count - i)))
		var side := a.cross(b).normalized() * deg_to_rad(WIDE) * 0.5
		var corners := [from - side, from + side, to + side, to - side]
		for k: int in [0, 1, 2, 0, 2, 3]:
			verts.append(corners[k] * (NightSky.RADIUS - 2.0))
			uvs.append(Vector2(0.5, 1.0 if k in [1, 2] else 0.0))
	var mesh := ArrayMesh.new()
	if verts:
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = verts
		arrays[Mesh.ARRAY_TEX_UV] = uvs
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


## The star at `way` is gone. Its figure is drawn from the far ends, and then towards where it was.
func lose(way: Vector3) -> void:
	for figure: String in _figures:
		var others: Array[PackedVector3Array] = []
		var broken: Array[PackedVector3Array] = []
		for pair: PackedVector3Array in _figures[figure].lines:
			var at := 0 if pair[0].angle_to(way) < 0.002 else 1 if pair[1].angle_to(way) < 0.002 else -1
			if at < 0:
				others.push_front(PackedVector3Array([pair[1], pair[0]]))
			else:
				broken.append(PackedVector3Array([pair[1 - at], pair[at]]))
		if broken:
			# Of the lines to it, the one that goes on from the others.
			var last := broken[0]
			for line in broken:
				if others.any(func(o: PackedVector3Array) -> bool: return line[0] in o):
					last = line
			_broken = figure
			_path = others
			_path.append(last)
			_shown = -1.0
			return


## Whether the dark has reached any star of a figure; see nightfall.gd.
func is_lost(figure: String) -> bool:
	return _figures[figure].near < front


func nodes() -> Array[Node3D]:
	return [_body]


# --- using it ---

## The box to click on, while they lie on the table.
func box() -> AABB:
	return AABB(PLACE - Vector3(0.10, 0.0, 0.06), Vector3(0.20, 0.08, 0.14))


func take() -> void:
	held = true
	_shade.visible = false
	_body.visible = false


## Puts them on or takes them off. Returns whether they are to be on now.
func use() -> bool:
	worn = held and not worn
	return worn


## A sheet over the whole view that shows the inside of the goggles while they are on.
func add_visor(parent: Control) -> void:
	_visor = ColorRect.new()
	_visor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shader := Shader.new()
	shader.code = VISOR
	var m := ShaderMaterial.new()
	m.shader = shader
	_visor.material = m
	_visor.visible = false
	parent.add_child(_visor)
	_visor.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func remove_visor() -> void:
	_visor.queue_free()


## Shows them on their way to your `eyes` or on them, with the figures on the sky. They come off
## when your hands or your eyes are needed elsewhere, and you are not `free`.
func carry(delta: float, eyes: Transform3D, free: bool) -> void:
	worn = worn and free
	_raised = move_toward(_raised, float(worn), delta / WEAR_SEC)
	# You see the figures through the lenses, so not before those are there.
	_on = minf(move_toward(_on, float(worn and _raised == 1.0), delta / FADE_SEC), smoothstep(DARK_AT, 1.0, _raised))
	if held:
		_body.visible = _raised > 0.0 and _raised < DARK_AT
		var k := smoothstep(0.0, DARK_AT, _raised)
		var turned := Basis(Quaternion.from_euler(AWAY_TURN).slerp(Quaternion(Vector3.UP, PI), k)).scaled(Vector3.ONE * WORN_SIZE)
		_body.transform = eyes * Transform3D(turned, AWAY.lerp(AT_EYES, k))
		var layer: int = Quarters.LAYERS[_st.room]
		if layer != _layer:
			_layer = layer
			Charts._set_layer(_body, layer)
	if is_instance_valid(_visor):
		_visor.visible = _raised > DARK_AT * 0.6
		if _visor.visible:
			var m := _visor.material as ShaderMaterial
			m.set_shader_parameter("size", _visor.size)
			m.set_shader_parameter("worn", float(_raised >= DARK_AT))
			m.set_shader_parameter("dark", smoothstep(DARK_AT * 0.6, DARK_AT, _raised) if _raised < DARK_AT else 1.0 - smoothstep(DARK_AT, 1.0, _raised))
	_sky.visible = _on > 0.0 or not _st.warm  # so that its shaders are compiled with the others
	aimed = _find_aimed(-eyes.basis.z) if _on > 0.0 and worn else ""
	if _on > 0.0:
		_light_up(delta, eyes.basis)
	else:
		_try = 0.0


## The figure nearest to the middle of your view, or "".
func _find_aimed(ahead: Vector3) -> String:
	var best := ""
	var least := deg_to_rad(NEAR)
	for figure: String in _figures:
		for pair: PackedVector3Array in _figures[figure].lines:
			var near := Geometry3D.get_closest_point_to_segment(ahead, pair[0], pair[1])
			var off := ahead.angle_to(near)
			if off < least and _st.skyline.is_clear(near.normalized()):
				least = off
				best = figure
	return best


func _light_up(delta: float, view: Basis) -> void:
	for figure: String in _figures:
		var f: Dictionary = _figures[figure]
		f.bright = move_toward(f.bright, float(figure == aimed), delta * 5.0)
		(f.mat as StandardMaterial3D).albedo_color = Color(FAILED if is_lost(figure) else LINE.lerp(AIMED, f.bright), lerpf(FAINT, 1.0, f.bright) * _on)
	var failed := false
	if _broken:
		_try = fmod(_try + delta, DRAW_SEC + FAIL_SEC + RETRY_SEC)
		failed = _try > DRAW_SEC and _try < DRAW_SEC + FAIL_SEC
		var f: Dictionary = _figures[_broken]
		var far := _path.size() - 1.0 + REACHED
		var count := minf(1.0, _try / DRAW_SEC) * far if _try < DRAW_SEC + FAIL_SEC else 0.0
		if count != _shown:  # it stands still most of the time
			_shown = count
			(f.node as MeshInstance3D).mesh = _strips(_path, count)
		if failed:
			var blink := 1.0 if fmod(_try - DRAW_SEC, 0.4) < 0.25 or _try > DRAW_SEC + 1.2 else 0.3
			(f.mat as StandardMaterial3D).albedo_color = Color(FAILED, lerpf(FAINT, 1.0, f.bright) * _on * blink)
	# The old name goes before the new one comes.
	var clear := _name.modulate.a
	if _named != aimed and clear <= 0.0:
		_named = aimed
	if _named:
		var is_error := failed and _named == _broken or is_lost(_named)
		_name.text = ERROR if is_error else _named
		_name.modulate = FAILED if is_error else AIMED
	_name.modulate.a = move_toward(clear, float(_named != "" and _named == aimed), delta * 6.0)
	if _named:
		_name.transform = Transform3D(view, _name_place(view) * NAME_AT)


## Where the name of a figure goes, as a direction: under it as you see it, or over it if that
## would be behind the land. It goes by the stars that are up, and stays in view when they don't.
func _name_place(view: Basis) -> Vector3:
	var low := Vector2.INF
	var high := -Vector2.INF
	for pair: PackedVector3Array in _figures[_named].lines:
		for star in pair:
			var p := star * view  # seen from your eyes, -z is ahead
			if p.z < -0.2 and _st.skyline.is_clear(star):
				low = low.min(Vector2(p.x, p.y) / -p.z)
				high = high.max(Vector2(p.x, p.y) / -p.z)
	if not low.is_finite():
		return -view.z
	var x := clampf((low.x + high.x) * 0.5, -0.38, 0.38)
	var under := view * Vector3(x, clampf(low.y - NAME_HIGH * 1.3, -0.26, 0.36), -1.0)
	if _st.skyline.is_clear((under - view.y * NAME_HIGH).normalized()):
		return under
	return view * Vector3(x, clampf(high.y + NAME_HIGH * 1.3, -0.26, 0.36), -1.0)
