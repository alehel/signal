class_name Bed
extends RefCounted
## A steel bed for the long nights. Somebody got up in a hurry: the phone rang. The pillows and the quilt
## are built as they were left, and can move to their place; see make().
##
## The origin is on the floor, in the middle. The head is at +Z, and the wall along its side at -X.

const SIZE := Vector2(0.92, 1.98)
const PILLOW_LANDS := [0.6, 0.8, 1.0]  ## When each pillow is in its place, as parts of the time it takes to do them all.
const PILLOW_TAKES := 0.6
const QUILT_FOOT := -0.915  ## Where the quilt starts, from the middle of the bed.
const QUILT_HEAD := 0.36   ## And where it ends when the bed is made.

## How far it has been made: 0 slept in, 1 with the pillows in place, 2 with the quilt too.
var made := 0

var _on: Node3D
var _pillows: Array[Dictionary] = []  ## Each with its shape, where it goes `from` and `to`, and the point it passes `over`.
var _cloths: Array[MeshInstance3D] = []  ## The sheets and the quilt.
var _crease_noise := FastNoiseLite.new()  ## For rumpled cloth.
var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	_on = n
	_crease_noise.seed = 7
	_crease_noise.frequency = 1.0
	_crease_noise.fractal_type = FastNoiseLite.FRACTAL_NONE
	var w := SIZE.x * 0.5
	var l := SIZE.y * 0.5
	var enamel := _ws._mat(Color("8d9288"), 0.4)
	var sheet := _ws._mat(Color("c9c6b8"))
	var flat := Vector3(-PI * 0.5, 0, 0)
	# A bent tube at each end, with bars, on rubber feet. The head is taller.
	for end in [-1.0, 1.0]:
		var top := 0.70 if end < 0.0 else 0.92
		var z: float = end * (l - 0.018)
		var x := w - 0.018
		_ws._mesh(Shapes.tube([Vector3(-x, 0.02, z), Vector3(-x, top * 0.5, z), Vector3(-x, top - 0.09, z), Vector3(-x + 0.026, top - 0.026, z), Vector3(-x + 0.09, top, z),
			Vector3(0, top, z), Vector3(x - 0.09, top, z), Vector3(x - 0.026, top - 0.026, z), Vector3(x, top - 0.09, z), Vector3(x, top * 0.5, z), Vector3(x, 0.02, z)], 0.016, 5, 10), enamel, Vector3.ZERO, n)
		_ws._rod(Vector3(-x, 0.30, z), Vector3(x, 0.30, z), 0.011, enamel, n)
		for i in 5:
			var at := (i - 2) * 0.145
			_ws._rod(Vector3(at, 0.30, z), Vector3(at, top, z), 0.007, enamel, n)
		for side in [-1.0, 1.0]:
			_ws._cylinder(0.021, 0.035, Vector3(side * x, 0.0175, z), _ws._mat(Workshop.BLACK), n, -1.0, 12)
	for side in [-1.0, 1.0]:
		_ws._box(Vector3(0.022, 0.045, l * 2.0 - 0.05), Vector3(side * (w - 0.022), 0.285, 0), enamel, n, 0.004)
	# The mattress, in its sheet.
	var level := func(v: Vector3) -> Vector3: return v
	_ws._mesh(Shapes.cushion(Vector2(w * 2.0 - 0.06, l * 2.0 - 0.08), 0.06, [[0.05, 0.16], [0.02, 0.153], [0.005, 0.135], [0.0, 0.11], [0.0, 0.05], [0.005, 0.02], [0.03, 0.0]], level),
		sheet, Vector3(0, 0.30, 0), n).rotation = flat
	var rust := _ws._mat(Color("a8604a"))
	var white := _ws._mat(Color("e2dac6"))
	var mustard := _ws._grained(Color("c08a35"), "speck", 5.0)
	# The pillows as they were left, with the cushion on the floor, and shaken out,
	# leaning on the head of the bed. In between they are lifted over each other.
	_pillow(Vector2(0.66, 0.42), rust, [0.22, Vector3(-0.07, 0.605, l - 0.085), Vector3(-2.50, 0.0, 0.10)],
		[0.08, Vector3(-0.01, 0.640, l - 0.075), Vector3(-2.62, 0.0, 0.0)], Vector3(0.0, 0.10, -0.02))
	_pillow(Vector2(0.62, 0.40), white, [0.62, Vector3(0.05, 0.480, l - 0.315), Vector3(-1.72, 0.0, -0.20)],
		[0.08, Vector3(0.01, 0.600, l - 0.205), Vector3(-2.36, 0.0, 0.0)], Vector3(0.0, 0.26, -0.14))
	_pillow(Vector2(0.33, 0.33), mustard, [0.22, Vector3(w + 0.17, 0.012, 0.42), Vector3(-1.50, 0.05, 0.5)],
		[0.12, Vector3(0.0, 0.590, l - 0.345), Vector3(-2.25, 0.0, 0.0)], Vector3(0.24, 0.62, -0.10))
	# The creased sheet, and a plump tartan quilt thrown back from it, showing its lining.
	# Then smoothed out, with its end folded down neatly. The lining stays in view all
	# the way, so that nothing seems to change colour.
	var tartan := _ws._grained(Color.WHITE, "speck", 1.0 / 0.24)
	tartan.albedo_texture = _tartan()
	var foot := func(_u): return QUILT_FOOT
	var low := func(_u): return -0.45
	var high := func(_u): return l - 0.10
	_cloth(_drape(w, low, high, "sheet"), _drape(w, low, high, "smooth sheet"), sheet)
	_cloth(_drape(w, foot, _quilt_edge, "quilt"), _drape(w, foot, func(_u): return QUILT_HEAD, "smooth quilt"), tartan)
	_cloth(_turned_back(w, false), _turned_back(w, true), _ws._mat(Color("c9a77c")))
	_move()
	_ws._quad(SIZE + Vector2(0.30, 0.30), Vector3(0, 0.0036, 0), _ws._blob, n).rotation.x = -PI * 0.5


## Moves the next things on the bed towards their place: first the pillows, then the
## quilt. `part` goes from 0 to 1, when they are there.
func make(part: float) -> void:
	if part >= 1.0:
		made = mini(made + 1, 2)
		part = 0.0
	_move(part)


func _move(part := 0.0) -> void:
	var pillows := clampf(made + part, 0.0, 1.0)
	var quilt := clampf(made + part - 1.0, 0.0, 1.0)
	for i in _pillows.size():
		# One after the other.
		var p := _pillows[i]
		var k := smoothstep(PILLOW_LANDS[i] - PILLOW_TAKES, PILLOW_LANDS[i], pillows)
		var from: Transform3D = p.from
		var to: Transform3D = p.to
		var at := from.origin.lerp(p.over, k).lerp((p.over as Vector3).lerp(to.origin, k), k)
		p.mesh.transform = Transform3D(Basis(from.basis.get_rotation_quaternion().slerp(to.basis.get_rotation_quaternion(), k)), at)
		p.mesh.set_blend_shape_value(0, k)
	for cloth in _cloths:
		cloth.set_blend_shape_value(0, smoothstep(0.0, 1.0, quilt))


## A pillow, a little lumpy, with a dent in the middle where a head has been.
## `left` and `placed` are how deep that is, where the pillow is and how it is turned,
## before and after. On the way it rises by about half of `lift`.
func _pillow(dims: Vector2, m: Material, left: Array, placed: Array, lift: Vector3) -> void:
	var bend := func(v: Vector3, dent: float) -> Vector3:
		var in_dent := exp(-pow(v.x / 0.13, 2.0) - pow(v.y / 0.10, 2.0))
		return Vector3(v.x, v.y, v.z * (1.0 - dent * in_dent) + 0.006 * sin(v.x * 21.0 + v.y * 9.0) + 0.004 * sin(v.x * 47.0 - v.y * 30.0) * smoothstep(0.03, 0.08, v.z))
	var half := minf(dims.x, dims.y) * 0.5
	var profile := []
	for q in [[0.92, 0.114], [0.78, 0.113], [0.64, 0.111], [0.50, 0.107], [0.36, 0.098], [0.24, 0.084], [0.13, 0.066], [0.04, 0.046], [0.0, 0.032], [0.06, 0.014], [0.3, 0.0]]:
		profile.append([q[0] * half, q[1]])
	var from := Transform3D(Basis.from_euler(left[2]), left[1])
	var to := Transform3D(Basis.from_euler(placed[2]), placed[1])
	var mesh := _morph(Shapes.cushion(dims, 0.07, profile, bend.bind(left[0])), Shapes.cushion(dims, 0.07, profile, bend.bind(placed[0])), m)
	_pillows.append({"mesh": mesh, "from": from, "to": to, "over": (from.origin + to.origin) * 0.5 + lift})


## A piece of cloth on the bed, as it was left and in its place.
func _cloth(left: Array, placed: Array, m: Material) -> void:
	_cloths.append(_morph(left, placed, m))


## Something on the bed that can change from one shape to another, made of the same points.
func _morph(from: Array, to: Array, m: Material) -> MeshInstance3D:
	var before := []
	before.resize(Mesh.ARRAY_MAX)
	var after := []
	after.resize(3)  # points, normals and tangents
	for i in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL]:
		before[i] = from[i]
		after[i] = to[i]
	var mesh := ArrayMesh.new()
	mesh.blend_shape_mode = Mesh.BLEND_SHAPE_MODE_NORMALIZED
	mesh.add_blend_shape("placed")
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, before, [after])
	var shown := MeshInstance3D.new()
	shown.mesh = mesh
	shown.material_override = m
	shown.layers = _ws._layer
	_on.add_child(shown)
	return shown


## One repeat of a red tartan: broad bands both ways, and thin lines over them.
static func _tartan() -> ImageTexture:
	var px := 128
	var img := Image.create_empty(px, px, false, Image.FORMAT_RGB8)
	var bands := func(i: int) -> Color:
		if absi(i - 32) < 2 or absi(i - 96) < 2:
			return Color("d9b56a")
		return Color("2f4238") if i < 20 or i >= 108 else Color("9a3f30")
	for y in px:
		for x in px:
			# Threads of the two directions alternate, which mixes their colours.
			img.set_pixel(x, y, (bands.call(x) as Color).lerp(bands.call(y), 0.42 if (x + y) % 4 < 2 else 0.58))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


## Where the quilt ends, along the bed: it is pulled down on the side you get out.
## `u` goes from 0 at the wall to 1 at the hem on the open side, here and below.
static func _quilt_edge(u: float) -> float:
	return 0.40 - 0.52 * smoothstep(0.1, 0.8, u) + 0.025 * sin(u * 11.0)


## Creases, from 0 to 1: rounded ridges with soft hollows between them.
func _creases(at: Vector2, size: float) -> float:
	var n := _crease_noise.get_noise_2dv(at / size)
	return exp(-n * n * 14.0)


## How far the top of the quilt is above the sheet when it is smooth. It is stitched into channels.
func _smooth_height(z: float) -> float:
	return smoothstep(QUILT_FOOT, QUILT_FOOT + 0.10, z) * 0.036 * (0.62 + 0.38 * sqrt(absf(sin((z - QUILT_FOOT) * PI / 0.2))))


## The same as it was left.
func _quilt_height(u: float, z: float) -> float:
	# It is bunched up near where it was thrown back.
	var bunched := smoothstep(0.45, 0.0, _quilt_edge(u) - z)
	return _smooth_height(z) + smoothstep(QUILT_FOOT, QUILT_FOOT + 0.10, z) * (0.012 + 0.030 * bunched) * _creases(Vector2(u * 0.9 + z * 0.5, z * 0.8 - u * 0.2), 0.42)


## The line cloth follows across the bed: from the wall, over the mattress, and down.
func _across(w: float) -> Array[Vector2]:
	var line: Array[Vector2] = [Vector2(-w + 0.022, 0.38), Vector2(-w + 0.026, 0.44), Vector2(-w + 0.055, 0.466)]
	for i in 33:
		line.append(Vector2(lerpf(-w + 0.08, w - 0.075, i / 32.0), 0.468))
	line.append_array([Vector2(w - 0.055, 0.466), Vector2(w - 0.028, 0.452), Vector2(w - 0.016, 0.425), Vector2(w - 0.010, 0.395),
		Vector2(w - 0.006, 0.36), Vector2(w - 0.002, 0.32), Vector2(w + 0.002, 0.285), Vector2(w + 0.004, 0.25)])
	return line


## A point of cloth that is `up` above the line at `q`, or outside it where it hangs.
func _lie(q: Vector2, z: float, up: float) -> Vector3:
	var side := clampf((0.47 - q.y) / 0.05, 0.0, 1.0)
	var hang := clampf((0.45 - q.y) / 0.2, 0.0, 1.0) if q.x > 0.0 else 0.0
	var fold := sin(z * 19.0) + 0.6 * sin(z * 31.0 + 1.3)
	return Vector3(q.x + (up * 0.7 * side if q.x > 0.0 else 0.0) + fold * 0.007 * hang, q.y + up * (1.0 - side) + 0.012 * hang * sin(z * 4.0), z)


## Cloth lying over the bed and hanging down its open side. `from` and `to` give where it
## starts and ends along the bed for each `u`. `kind` is "sheet" or "quilt", either of them
## "smooth". A quilt also hangs down over the foot of the mattress.
func _drape(w: float, from: Callable, to: Callable, kind: String) -> Array:
	var line := _across(w)
	var rows: Array[PackedVector3Array] = []
	var count := 64
	if kind.ends_with("quilt"):
		for down: Vector2 in [Vector2(-0.957, 0.17), Vector2(-0.957, 0.11), Vector2(-0.957, 0.05), Vector2(-0.950, 0.016), Vector2(-0.935, 0.003)]:
			var end := PackedVector3Array()
			for q in line:
				var at := _lie(q, down.x, 0.0)
				end.append(Vector3(at.x, minf(at.y, 0.468 - down.y), at.z))
			rows.append(end)
	for j in count + 1:
		var row := PackedVector3Array()
		for i in line.size():
			var u := i / (line.size() - 1.0)
			var z: float = lerpf(from.call(u), to.call(u), float(j) / count)
			var up := 0.0
			match kind:
				"sheet": up = 0.013 * _creases(Vector2(line[i].x * 0.5 + z * 0.8, z * 0.25 - line[i].x * 0.9), 0.26)
				"smooth sheet": up = 0.001
				"quilt": up = _quilt_height(u, z)
				"smooth quilt": up = _smooth_height(z)
			row.append(_lie(line[i], z, up))
		rows.append(row)
	return Shapes.grid(rows, 0.1)


## The end of the quilt, rolled over at its edge and lying back on top of itself.
## When that is `neat`, it is a straight band at the end of the smooth quilt, thick enough
## that the stitching below doesn't show through.
func _turned_back(w: float, neat: bool) -> Array:
	var line := _across(w)
	var rows: Array[PackedVector3Array] = []
	for j in 31:
		var row := PackedVector3Array()
		for i in line.size():
			var u := i / (line.size() - 1.0)
			var edge := QUILT_HEAD if neat else _quilt_edge(u)
			var high := (_smooth_height(edge) if neat else _quilt_height(u, edge)) + 0.034
			if j <= 10:
				# Round the edge, from the sheet up to the top.
				var a := j / 10.0 * PI
				row.append(_lie(line[i], edge + sin(a) * 0.032, high * 0.5 * (1.0 - cos(a))))
			else:
				var k := (j - 10) / 20.0
				var z := edge - k * (0.15 if neat else 0.13 + 0.17 * smoothstep(0.1, 0.8, u) + 0.02 * sin(u * 17.0))
				var above := lerpf(0.034, 0.024, k)
				if not neat:
					above += 0.016 * _creases(Vector2(u * 0.9, z * 0.7 + u * 0.7), 0.30) * sin(k * PI)
				# The last bit bends down to the quilt.
				row.append(_lie(line[i], z, (_smooth_height(edge) if neat else _quilt_height(u, z)) + above * sqrt(maxf(0.0, 1.0 - pow(k, 8.0)))))
		rows.append(row)
	return Shapes.grid(rows, 0.1)
