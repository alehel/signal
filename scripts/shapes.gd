class_name Shapes
extends RefCounted
## Mesh and texture recipes for the intro's 3D room: bevelled boxes, rounded
## housings, cables, terrain, and grain for the surfaces.
##
## Meshes are plain surface arrays, not Mesh objects: the room is made of about
## a thousand parts, and sending each to the graphics card and reading it back
## to join them takes over a second.


## Every box has the same triangles, so they are worked out once: each corner is
## _box_in * (half size - bevel) + _box_out * bevel.
static var _box_in: PackedVector3Array
static var _box_out: PackedVector3Array
static var _box_normals: PackedVector3Array
const _FACES := 36  ## The six faces come first; a box without a bevel needs only those.


## A box with chamfered edges. The bevel is shaded smoothly, so edges catch light.
static func box(d: Vector3, bevel := -1.0) -> Array:
	if _box_in.is_empty():
		_make_box_template()
	var h := d * 0.5
	var b := bevel if bevel >= 0.0 else minf(0.006, minf(d.x, minf(d.y, d.z)) * 0.22)
	var inner := h - Vector3(b, b, b)
	var out := []
	out.resize(Mesh.ARRAY_MAX)
	if b <= 0.0:
		out[Mesh.ARRAY_VERTEX] = Transform3D(Basis.from_scale(h), Vector3.ZERO) * _box_in.slice(0, _FACES)
		out[Mesh.ARRAY_NORMAL] = _box_normals.slice(0, _FACES)
		return out
	var verts := Transform3D(Basis.from_scale(inner), Vector3.ZERO) * _box_in
	for i in verts.size():
		verts[i] += _box_out[i] * b
	out[Mesh.ARRAY_VERTEX] = verts
	out[Mesh.ARRAY_NORMAL] = _box_normals
	return out


static func _make_box_template() -> void:
	# Built with half size 2 and bevel 1, where the two parts are easy to tell
	# apart: a coordinate of 2 is on a face, and 1 is a bevel in from it.
	var arrays := _bevelled_box(Vector3(2, 2, 2), 1.0)
	_box_normals = arrays[Mesh.ARRAY_NORMAL]
	for v: Vector3 in arrays[Mesh.ARRAY_VERTEX]:
		_box_in.append(v.sign())
		_box_out.append(v - v.sign())


static func _bevelled_box(h: Vector3, b: float) -> Array:
	var st := _begin()
	var axes := [Vector3.RIGHT, Vector3.UP, Vector3.BACK]
	# The corner of the face along `axis` nearest to box corner `s`.
	var at := func(s: Vector3, axis: int) -> Vector3:
		var v := h - Vector3(b, b, b)
		v[axis] = h[axis]
		return v * s
	for axis in 3:
		var u := (axis + 1) % 3
		var w := (axis + 2) % 3
		for side in [-1.0, 1.0]:
			var n: Vector3 = axes[axis] * side
			var c := []
			for k in [[-1, -1], [1, -1], [1, 1], [-1, 1]]:
				var s := Vector3.ZERO
				s[axis] = side
				s[u] = k[0]
				s[w] = k[1]
				c.append(at.call(s, axis))
			_quad(st, c[0], c[1], c[2], c[3], n, n, n, n)
	# The four chamfers that run along each axis.
	for axis in 3:
		var u := (axis + 1) % 3
		var w := (axis + 2) % 3
		for su in [-1.0, 1.0]:
			for sw in [-1.0, 1.0]:
				var s0 := Vector3.ZERO
				s0[axis] = -1.0
				s0[u] = su
				s0[w] = sw
				var s1 := s0
				s1[axis] = 1.0
				var nu: Vector3 = axes[u] * su
				var nw: Vector3 = axes[w] * sw
				_quad(st, at.call(s0, u), at.call(s1, u), at.call(s1, w), at.call(s0, w), nu, nu, nw, nw)
	for sx in [-1.0, 1.0]:
		for sy in [-1.0, 1.0]:
			for sz in [-1.0, 1.0]:
				var s := Vector3(sx, sy, sz)
				_tri(st, at.call(s, 0), at.call(s, 1), at.call(s, 2),
					Vector3(sx, 0, 0), Vector3(0, sy, 0), Vector3(0, 0, sz))
	return st.commit_to_arrays()


## A housing with rounded corners, lofted through sections from front to back.
## Each section is [width, height, corner radius, z, y offset, belly]. The last two
## are optional; `belly` is how far the bottom edge bows down, for all sections or none.
## `soft` shades it as one curved surface, instead of with an edge at every section.
static func loft(sections: Array, cap_front := true, cap_back := true, soft := false) -> Array:
	var st := _begin()
	var rings := []
	for s in sections:
		rings.append(_outline(s[0], s[1], s[2], s[3], s[4] if s.size() > 4 else 0.0, s[5] if s.size() > 5 else -1.0))
	var count: int = rings[0].size()
	for k in rings.size() - 1:
		st.set_smooth_group(0 if soft else k)
		for i in count:
			var j := (i + 1) % count
			for v in [rings[k][i], rings[k][j], rings[k + 1][i], rings[k][j], rings[k + 1][j], rings[k + 1][i]]:
				st.add_vertex(v)
	for cap in [[cap_front, 0, false], [cap_back, rings.size() - 1, true]]:
		if not cap[0]:
			continue
		st.set_smooth_group(100 + cap[1])
		var ring: PackedVector3Array = rings[cap[1]]
		for i in range(1, count - 1):
			for v in ([ring[0], ring[i], ring[i + 1]] if cap[2] else [ring[0], ring[i + 1], ring[i]]):
				st.add_vertex(v)
	st.generate_normals()
	return st.commit_to_arrays()


static func _outline(w: float, h: float, r: float, z: float, oy: float, belly: float) -> PackedVector3Array:
	var pts := PackedVector3Array()
	var rr := maxf(r, 0.0002)
	var e := rr * 0.05  # an extra point just before and after each curve keeps the flats flat
	for q in 4:
		var a0 := q * PI * 0.5
		var c := Vector2([1, -1, -1, 1][q] * (w * 0.5 - rr), [1, 1, -1, -1][q] * (h * 0.5 - rr))
		var along := Vector2(sin(a0), -cos(a0)) * e
		var first := c + Vector2(cos(a0), sin(a0)) * rr + along
		pts.append(Vector3(first.x, first.y + oy, z))
		for i in 6:
			var a := a0 + i / 5.0 * PI * 0.5
			pts.append(Vector3(c.x + cos(a) * rr, c.y + sin(a) * rr + oy, z))
		var a1 := a0 + PI * 0.5
		var last := c + Vector2(cos(a1), sin(a1)) * rr + Vector2(-sin(a1), cos(a1)) * e
		pts.append(Vector3(last.x, last.y + oy, z))
		if q == 2 and belly >= 0.0:
			for i in range(1, 16):
				var k := i / 8.0 - 1.0
				pts.append(Vector3(k * (w * 0.5 - rr - e), last.y + oy - belly * (1.0 - k * k), z))
	return pts


## A surface turned around the Y axis, from a list of [radius, y] going up.
static func lathe(profile: Array, segs := 28) -> Array:
	var st := _begin()
	for k in profile.size() - 1:
		var a: Array = profile[k]
		var b: Array = profile[k + 1]
		var slope := Vector2(b[1] - a[1], a[0] - b[0]).normalized()
		for i in segs:
			var t0 := i * TAU / segs
			var t1 := (i + 1) * TAU / segs
			var d0 := Vector3(cos(t0), 0, sin(t0))
			var d1 := Vector3(cos(t1), 0, sin(t1))
			var up := Vector3.UP * slope.y
			var n0 := d0 * slope.x + up
			var n1 := d1 * slope.x + up
			_quad(st, d0 * a[0] + Vector3.UP * a[1], d1 * a[0] + Vector3.UP * a[1],
				d1 * b[0] + Vector3.UP * b[1], d0 * b[0] + Vector3.UP * b[1], n0, n1, n1, n0)
	return st.commit_to_arrays()


## A cable through the points, smoothed.
static func tube(points: Array, r: float, steps := 6, sides := 6) -> Array:
	var path := PackedVector3Array()
	for i in points.size() - 1:
		for k in steps:
			path.append((points[i] as Vector3).cubic_interpolate(points[i + 1],
				points[maxi(i - 1, 0)], points[mini(i + 2, points.size() - 1)], float(k) / steps))
	path.append(points[-1])
	var st := _begin()
	var prev: PackedVector3Array
	var x := Vector3.RIGHT
	for i in path.size():
		var dir := (path[mini(i + 1, path.size() - 1)] - path[maxi(i - 1, 0)]).normalized()
		x = x - dir * x.dot(dir)
		if x.length() < 0.01:
			x = dir.cross(Vector3.FORWARD if absf(dir.z) < 0.9 else Vector3.UP)
		x = x.normalized()
		var y := dir.cross(x)
		var ring := PackedVector3Array()
		for s in sides:
			var a := s * TAU / sides
			ring.append(x * cos(a) + y * sin(a))
		if i > 0:
			for s in sides:
				var s2 := (s + 1) % sides
				_quad(st, path[i - 1] + prev[s] * r, path[i - 1] + prev[s2] * r, path[i] + ring[s2] * r,
					path[i] + ring[s] * r, prev[s], prev[s2], ring[s2], ring[s])
		prev = ring
	return st.commit_to_arrays()


## The points of a coiled cord from a to b that sags in the middle.
static func coil(a: Vector3, b: Vector3, turns: int, r: float, sag: float) -> Array:
	var pts := []
	var dir := (b - a).normalized()
	var side := dir.cross(Vector3.UP).normalized()
	var up := side.cross(dir)
	for i in turns * 6 + 1:
		var k := float(i) / (turns * 6)
		var th := i * TAU / 6.0
		pts.append(a.lerp(b, k) + Vector3.DOWN * sag * sin(k * PI) + (side * cos(th) + up * sin(th)) * r)
	return pts


## One mesh from many: `parts` is a list of [arrays, transform, colour]. The parts
## may differ in what they carry (indices, UVs, colours); gaps are filled in, with
## `colour` where a part has no colours of its own.
static func join(parts: Array) -> ArrayMesh:
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	for part in parts:
		var a: Array = part[0]
		var xf: Transform3D = part[1]
		var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var first := verts.size()
		verts.append_array(xf * v)
		# Normals need the inverse transpose, for parts that are squashed.
		var turn := xf.basis.inverse().transposed()
		if a[Mesh.ARRAY_NORMAL] == null:
			var back := PackedVector3Array()
			back.resize(v.size())
			back.fill(Vector3.BACK)
			normals.append_array(back)
		else:
			# Their length doesn't matter: only the direction is stored in the mesh.
			normals.append_array(Transform3D(turn, Vector3.ZERO) * (a[Mesh.ARRAY_NORMAL] as PackedVector3Array))
		if a[Mesh.ARRAY_TEX_UV] == null:
			var blank := PackedVector2Array()
			blank.resize(v.size())
			uvs.append_array(blank)
		else:
			uvs.append_array(a[Mesh.ARRAY_TEX_UV])
		if a[Mesh.ARRAY_COLOR] == null:
			var plain := PackedColorArray()
			plain.resize(v.size())
			plain.fill(part[2])
			colors.append_array(plain)
		else:
			colors.append_array(a[Mesh.ARRAY_COLOR])
		if a[Mesh.ARRAY_INDEX] == null:
			indices.append_array(PackedInt32Array(range(first, first + v.size())))
		else:
			for i in a[Mesh.ARRAY_INDEX]:
				indices.append(first + i)
	var out := []
	out.resize(Mesh.ARRAY_MAX)
	out[Mesh.ARRAY_VERTEX] = verts
	out[Mesh.ARRAY_NORMAL] = normals
	out[Mesh.ARRAY_TEX_UV] = uvs
	out[Mesh.ARRAY_COLOR] = colors
	out[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, out)
	return mesh


## Rolling ground. `height` takes x and z; `paint` takes a point and gives its colour.
static func terrain(area: Rect2, cells: Vector2i, height: Callable, paint: Callable) -> Array:
	var w := cells.x + 1
	var step := area.size / Vector2(cells)
	var verts := PackedVector3Array()
	var colors := PackedColorArray()
	var normals := PackedVector3Array()
	var indices := PackedInt32Array()
	for j in cells.y + 1:
		for i in w:
			var x := area.position.x + step.x * i
			var z := area.position.y + step.y * j
			var at := Vector3(x, height.call(x, z), z)
			verts.append(at)
			colors.append(paint.call(at))
	for j in cells.y + 1:
		for i in w:
			var i0 := maxi(i - 1, 0)
			var i1 := mini(i + 1, cells.x)
			var j0 := maxi(j - 1, 0)
			var j1 := mini(j + 1, cells.y)
			var dx := (verts[j * w + i1].y - verts[j * w + i0].y) / (step.x * (i1 - i0))
			var dz := (verts[j1 * w + i].y - verts[j0 * w + i].y) / (step.y * (j1 - j0))
			normals.append(Vector3(-dx, 1.0, -dz).normalized())
			if i < cells.x and j < cells.y:
				var k := j * w + i
				indices.append_array(PackedInt32Array([k, k + 1, k + w, k + 1, k + w + 1, k + w]))
	var out := []
	out.resize(Mesh.ARRAY_MAX)
	out[Mesh.ARRAY_VERTEX] = verts
	out[Mesh.ARRAY_NORMAL] = normals
	out[Mesh.ARRAY_COLOR] = colors
	out[Mesh.ARRAY_INDEX] = indices
	return out


## Fine light-and-dark grain to multiply over a colour, averaging near white.
static func grain(freq: float, strength: float, octaves := 4) -> ImageTexture:
	var n := FastNoiseLite.new()
	n.noise_type = FastNoiseLite.TYPE_SIMPLEX
	n.frequency = freq
	n.fractal_octaves = octaves
	var img := n.get_seamless_image(256, 256)
	img.convert(Image.FORMAT_RGB8)
	img.adjust_bcs(1.0, strength, 1.0)
	img.adjust_bcs(1.75, 1.0, 1.0)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


static func radial(inner: Color, outer: Color, mid := 0.5) -> GradientTexture2D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, mid, 1.0])
	g.colors = PackedColorArray([inner, inner.lerp(outer, 0.55), outer])
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	t.width = 64
	t.height = 64
	return t


static func _begin() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


static func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3,
		na: Vector3, nb: Vector3, nc: Vector3, nd: Vector3) -> void:
	_tri(st, a, b, c, na, nb, nc)
	_tri(st, a, c, d, na, nc, nd)


## Adds a triangle, wound so that it faces the way its normals point.
static func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, na: Vector3, nb: Vector3, nc: Vector3) -> void:
	var flip := (b - a).cross(c - a).dot(na + nb + nc) > 0.0
	for v in ([[a, na], [c, nc], [b, nb]] if flip else [[a, na], [b, nb], [c, nc]]):
		st.set_normal(v[1])
		st.add_vertex(v[0])
