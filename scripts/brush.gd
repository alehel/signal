class_name Brush
extends RefCounted
## Collects many flat shapes and draws them as one.
##
## Every draw_circle() or antialiased line is a draw call of its own, and a
## picture has hundreds, which is what slow graphics drivers choke on. A brush
## gathers the triangles instead; draw() sends them in a single call, and
## mesh() keeps them for shapes that never change. Shapes overlap in the order
## they were added.

const FEATHER := 1.25  ## Width of the soft edge, the same as Godot's own.

var _points := PackedVector2Array()
var _colors := PackedColorArray()
var _indices := PackedInt32Array()


func is_empty() -> bool:
	return _indices.is_empty()


func draw(ci: CanvasItem) -> void:
	if not is_empty():
		RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(), _indices, _points, _colors)


## The shapes as a mesh for draw_mesh(), whose modulate can then tint them.
func mesh() -> ArrayMesh:
	var m := ArrayMesh.new()
	if not is_empty():
		var out := []
		out.resize(Mesh.ARRAY_MAX)
		out[Mesh.ARRAY_VERTEX] = _points
		out[Mesh.ARRAY_COLOR] = _colors
		out[Mesh.ARRAY_INDEX] = _indices
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, out)
	return m


func triangle(a: Vector2, b: Vector2, c: Vector2, col: Color) -> void:
	var n := _points.size()
	_points.append(a)
	_points.append(b)
	_points.append(c)
	for i in 3:
		_colors.append(col)
		_indices.append(n + i)


func rect(at: Vector2, dims: Vector2, col: Color) -> void:
	quad(at, at + Vector2(dims.x, 0.0), at + dims, at + Vector2(0.0, dims.y), col)


func quad(a: Vector2, b: Vector2, c: Vector2, d: Vector2, col: Color) -> void:
	var n := _points.size()
	_points.append(a)
	_points.append(b)
	_points.append(c)
	_points.append(d)
	for i in 4:
		_colors.append(col)
	for i: int in [0, 1, 2, 0, 2, 3]:
		_indices.append(n + i)


func polygon(pts: PackedVector2Array, col: Color) -> void:
	var n := _points.size()
	for i in Geometry2D.triangulate_polygon(pts):
		_indices.append(n + i)
	_points.append_array(pts)
	for i in pts.size():
		_colors.append(col)


## A filled circle; `soft` gives it an antialiased edge.
func circle(c: Vector2, r: float, col: Color, soft := false) -> void:
	var sides := clampi(int(r * 3.0) + 8, 10, 64)
	if soft:
		r = maxf(r - FEATHER * 0.25, 0.0)
	var n := _points.size()
	_points.append(c)
	_colors.append(col)
	var clear := Color(col, 0.0)
	var rings := 2 if soft else 1
	for i in sides:
		var d := Vector2.from_angle(i * TAU / sides)
		_points.append(c + d * r)
		_colors.append(col)
		if soft:
			_points.append(c + d * (r + FEATHER))
			_colors.append(clear)
		var a := n + 1 + i * rings
		var b := n + 1 + (i + 1) % sides * rings
		_indices.append(n)
		_indices.append(a)
		_indices.append(b)
		if soft:
			_band(a, b)


## An antialiased line through the points.
func polyline(pts: PackedVector2Array, col: Color, width: float) -> void:
	var count := pts.size()
	if count < 2:
		return
	var clear := Color(col, 0.0)
	var h := _solid(width)
	var soft := h + FEATHER * minf(1.0, width * 0.5)
	var n := _points.size()
	var before := (pts[1] - pts[0]).normalized().orthogonal()
	for i in count:
		var after := before
		if i < count - 1 and pts[i + 1] != pts[i]:
			after = (pts[i + 1] - pts[i]).normalized().orthogonal()
		# Halfway round the corner, and longer the sharper it is.
		var side := (before + after).normalized()
		side /= maxf(side.dot(after), 0.35)
		before = after
		var p := pts[i]
		_points.append(p + side * soft)
		_points.append(p + side * h)
		_points.append(p - side * h)
		_points.append(p - side * soft)
		_colors.append(clear)
		_colors.append(col)
		_colors.append(col)
		_colors.append(clear)
		if i > 0:
			var k := n + i * 4
			for j in 3:
				_indices.append(k + j - 4)
				_indices.append(k + j - 3)
				_indices.append(k + j)
				_indices.append(k + j - 3)
				_indices.append(k + j + 1)
				_indices.append(k + j)


## Half the solid part of an antialiased line. Measured from Godot's own lines,
## so a glyph doesn't change weight when its finished mesh takes over.
static func _solid(width: float) -> float:
	if width <= 2.0:
		return width * 0.25
	if width >= 5.0:
		return (width - FEATHER * 0.5) * 0.5
	var x := width - 2.0
	return 0.5 + 0.22 * x + 0.12 * x * x


func arc(c: Vector2, r: float, from: float, to: float, steps: int, col: Color, width: float) -> void:
	var pts := PackedVector2Array()
	for i in steps + 1:
		pts.append(c + Vector2.from_angle(lerpf(from, to, float(i) / steps)) * r)
	polyline(pts, col, width)


## Two triangles between neighbours a and b on a ring and the points after them.
func _band(a: int, b: int) -> void:
	_indices.append(a)
	_indices.append(a + 1)
	_indices.append(b)
	_indices.append(b)
	_indices.append(a + 1)
	_indices.append(b + 1)
