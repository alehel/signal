class_name Shapes
extends RefCounted
## Mesh and texture recipes for the intro's 3D room: bevelled boxes, rounded
## housings, cables, and grain for the surfaces.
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


## The outline of a rounded rectangle, with points along the straight sides too so that it
## can be bent. It runs the same way round as the sections of a loft.
static func rounded(d: Vector2, r: float, turn := 7, along := 2) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var c := d * 0.5 - Vector2(r, r)
	for q in 4:
		var at := Vector2([1, -1, -1, 1][q], [1, 1, -1, -1][q]) * c
		var next := Vector2([-1, -1, 1, 1][q], [1, -1, -1, 1][q]) * c
		for i in turn + 1:
			pts.append(at + Vector2.from_angle((q + float(i) / turn) * PI * 0.5) * r)
		for i in range(1, along + 1):
			pts.append(at.lerp(next, float(i) / (along + 1)) + Vector2.from_angle((q + 1) * PI * 0.5) * r)
	return pts


## Upholstery, or the moulded shell behind it: rounded, shaded as one curved surface, and
## facing +Z. `profile` lists [inset, z] from the front to the back, the inset being how far
## in from the outline. `bend` takes each point and gives where it goes.
static func cushion(d: Vector2, r: float, profile: Array, bend: Callable) -> Array:
	var st := _begin()
	st.set_smooth_group(0)
	var rings: Array[PackedVector3Array] = []
	for p: Array in profile:
		var ring := PackedVector3Array()
		for v in rounded(d - Vector2(p[0], p[0]) * 2.0, maxf(r - p[0], 0.012)):
			ring.append(bend.call(Vector3(v.x, v.y, p[1])))
		rings.append(ring)
	var count := rings[0].size()
	var front: Vector3 = bend.call(Vector3(0, 0, profile[0][1]))
	var back: Vector3 = bend.call(Vector3(0, 0, profile[-1][1]))
	for i in count:
		var j := (i + 1) % count
		for v: Vector3 in [front, rings[0][j], rings[0][i], back, rings[-1][i], rings[-1][j]]:
			st.add_vertex(v)
		for k in rings.size() - 1:
			for v: Vector3 in [rings[k][i], rings[k][j], rings[k + 1][i], rings[k][j], rings[k + 1][j], rings[k + 1][i]]:
				st.add_vertex(v)
	st.generate_normals()
	return st.commit_to_arrays()


## A crumpled ball of paper: flat facets of uneven size, darker down in the folds.
static func crumple(r: float, paper: Color, dice: int) -> Array:
	var n := FastNoiseLite.new()
	n.seed = dice
	n.frequency = 1.0
	n.fractal_octaves = 2
	n.fractal_type = FastNoiseLite.FRACTAL_RIDGED
	var st := _begin()
	var cells := 5  # along each edge of an octahedron
	for side in 8:
		var a := Vector3(1 if side & 1 else -1, 0, 0)
		var b := Vector3(0, 1 if side & 2 else -1, 0)
		var c := Vector3(0, 0, 1 if side & 4 else -1)
		var at := func(i: int, j: int) -> Vector3:
			var v := (a * (cells - i - j) + b * i + c * j).normalized()
			# Shift the points about, or the facets would show the octahedron.
			v += Vector3(n.get_noise_3dv(v * 5.0), n.get_noise_3dv(v * 5.0 + Vector3(9, 0, 0)), n.get_noise_3dv(v * 5.0 + Vector3(0, 9, 0))) * 0.17
			return v * (0.84 + 0.34 * n.get_noise_3dv(v * 1.7 + Vector3(4, 4, 4)))
		for i in cells:
			for j in cells - i:
				var tris := [[at.call(i, j), at.call(i + 1, j), at.call(i, j + 1)]]
				if i + j < cells - 1:
					tris.append([at.call(i + 1, j), at.call(i + 1, j + 1), at.call(i, j + 1)])
				for t: Array in tris:
					var mid: Vector3 = (t[0] + t[1] + t[2]) / 3.0
					var up: Vector3 = (t[1] - t[0]).cross(t[2] - t[0]).normalized()
					if up.dot(mid) < 0.0:
						up = -up
					st.set_color(paper.darkened(clampf((0.92 - mid.length()) * 1.8, 0.0, 0.5)))
					# Half way to the shading of a smooth ball, which keeps the folds soft.
					var nm := func(v: Vector3) -> Vector3: return (up * 2.6 + v.normalized()).normalized()
					_tri(st, t[0] * r, t[1] * r, t[2] * r, nm.call(t[0]), nm.call(t[1]), nm.call(t[2]))
	return st.commit_to_arrays()


## A surface through a grid of points, facing up, for shapes that are easiest to give
## as cross-sections. Gentle bends are shaded smoothly and sharp ones stay crisp;
## a lower `crisp_at` smooths sharper ones too, as for cloth.
static func grid(rows: Array[PackedVector3Array], crisp_at := 0.85) -> Array:
	var h := rows.size() - 1
	var w := rows[0].size() - 1
	var faces := PackedVector3Array()
	var total := 0.0
	for j in h:
		for i in w:
			# The diagonals still give a normal where one side has shrunk to a point.
			var n := (rows[j + 1][i + 1] - rows[j][i]).cross(rows[j + 1][i] - rows[j][i + 1])
			total += n.y
			faces.append(n.normalized())
	var flip := signf(total)
	var st := _begin()
	for j in h:
		for i in w:
			var n := faces[j * w + i]
			if n == Vector3.ZERO:
				continue
			var normals: Array[Vector3] = []
			for c: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1)]:
				var sum := Vector3.ZERO
				for y in range(maxi(j + c.y - 1, 0), mini(j + c.y, h - 1) + 1):
					for x in range(maxi(i + c.x - 1, 0), mini(i + c.x, w - 1) + 1):
						if faces[y * w + x].dot(n) > crisp_at:
							sum += faces[y * w + x]
				normals.append(sum.normalized() * flip)
			_quad(st, rows[j][i], rows[j][i + 1], rows[j + 1][i + 1], rows[j + 1][i],
				normals[0], normals[1], normals[2], normals[3])
	return st.commit_to_arrays()


## A bar with the same cross-section all along the X axis, such as a skirting board or
## a window frame. `profile` holds (z, y) points, going up the side that faces +Z and
## back over the top. Gentle bends are shaded smoothly and sharp ones stay crisp.
## A `miter` of 1 cuts that end at 45 degrees, so that the bar is longest at the top.
static func moulding(profile: PackedVector2Array, length: float, miter := Vector2.ZERO) -> Array:
	var st := _begin()
	var count := profile.size() - 1
	var closed := profile[0].is_equal_approx(profile[count])
	var normals: Array[Vector3] = []
	for i in count:
		var along := (profile[i + 1] - profile[i]).normalized()
		normals.append(Vector3(0.0, -along.x, along.y))
	var at := func(i: int, side: int) -> Vector3:
		var q := profile[i]
		return Vector3(-length * 0.5 - q.y * miter.x if side == 0 else length * 0.5 + q.y * miter.y, q.y, q.x)
	for i in count:
		var n := normals[i]
		var na := n
		var nb := n
		if i > 0 or closed:
			var before := normals[posmod(i - 1, count)]
			if before.dot(n) > 0.85:
				na = (n + before).normalized()
		if i < count - 1 or closed:
			var after := normals[(i + 1) % count]
			if after.dot(n) > 0.85:
				nb = (n + after).normalized()
		_quad(st, at.call(i, 0), at.call(i, 1), at.call(i + 1, 1), at.call(i + 1, 0), na, na, nb, nb)
	# Close the ends that are cut square.
	for side in 2:
		if miter[side] != 0.0:
			continue
		var out := Vector3.LEFT if side == 0 else Vector3.RIGHT
		var middle := Vector3.ZERO
		for i in count:
			middle += at.call(i, side) / count
		for i in count:
			_tri(st, middle, at.call(i, side), at.call(i + 1, side), out, out, out)
	return st.commit_to_arrays()


## Points along an arc, for the rounded parts of a profile. Angles are in quarter turns.
static func arc(center: Vector2, r: float, from: float, to: float, steps := 4) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in steps + 1:
		pts.append(center + Vector2.from_angle(lerpf(from, to, float(i) / steps) * PI * 0.5) * r)
	return pts


## A tile facing up, with its face at y = 0 and edges that slope down and out by `lip`.
static func tile(size: Vector2, lip: float) -> Array:
	var st := _begin()
	var face: Array[Vector3] = []
	var foot: Array[Vector3] = []
	for k in [Vector2(-0.5, -0.5), Vector2(0.5, -0.5), Vector2(0.5, 0.5), Vector2(-0.5, 0.5)]:
		foot.append(Vector3(k.x * size.x, -lip, k.y * size.y))
		face.append(Vector3(k.x * (size.x - lip * 2.0), 0.0, k.y * (size.y - lip * 2.0)))
	_quad(st, face[0], face[1], face[2], face[3], Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP)
	for i in 4:
		var j := (i + 1) % 4
		var n := Vector3([0, 1, 0, -1][i], 1, [-1, 0, 1, 0][i]).normalized()
		_quad(st, foot[i], foot[j], face[j], face[i], n, n, n, n)
	return st.commit_to_arrays()


## The face of something moulded, facing up at height `face`: a rounded rectangle, with `sunk` places in
## it that go down to `bottom` with sloping sides.
static func sunken(d: Vector2, r: float, sunk: Array[Rect2], face: float, bottom: float) -> Array:
	const SLOPE := 0.0006
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var add := func(corners: PackedVector3Array, normal: Vector3) -> void:
		if (corners[2] - corners[0]).cross(corners[1] - corners[0]).dot(normal) < 0.0:
			corners.reverse()
		verts.append_array(corners)
		for i in 3:
			normals.append(normal)
	# Cut along every edge of the sunken places, all the way across, or there would be gaps where a
	# corner of one piece meets the side of another.
	var xs := [-d.x, d.x]
	var ys := [-d.y, d.y]
	for hole in sunk:
		xs.append_array([hole.position.x, hole.end.x])
		ys.append_array([hole.position.y, hole.end.y])
	xs.sort()
	ys.sort()
	var outline := rounded(d, r)
	for k in ys.size() - 1:
		for h in xs.size() - 1:
			var piece := Rect2(xs[h], ys[k], xs[h + 1] - xs[h], ys[k + 1] - ys[k])
			if minf(piece.size.x, piece.size.y) < 0.00001 or sunk.any(func(hole: Rect2) -> bool: return hole.has_point(piece.get_center())):
				continue
			var corners := PackedVector2Array([piece.position, Vector2(piece.end.x, piece.position.y), piece.end, Vector2(piece.position.x, piece.end.y)])
			for part in Geometry2D.intersect_polygons(outline, corners):
				var order := Geometry2D.triangulate_polygon(part)
				for i in range(0, order.size(), 3):
					var three := PackedVector3Array()
					for m in 3:
						three.append(Vector3(part[order[i + m]].x, face, part[order[i + m]].y))
					add.call(three, Vector3.UP)
	for hole in sunk:
		var low := hole.grow(-SLOPE)
		var ring := func(q: Rect2, y: float) -> Array:
			return [Vector3(q.position.x, y, q.position.y), Vector3(q.end.x, y, q.position.y), Vector3(q.end.x, y, q.end.y), Vector3(q.position.x, y, q.end.y)]
		var top: Array = ring.call(hole, face)
		var under: Array = ring.call(low, bottom)
		for i in 4:
			var j := (i + 1) % 4
			var inward: Vector3 = [Vector3.BACK, Vector3.LEFT, Vector3.FORWARD, Vector3.RIGHT][i]
			var normal := (inward * (face - bottom) + Vector3.UP * SLOPE).normalized()
			add.call(PackedVector3Array([top[i], top[j], under[j]]), normal)
			add.call(PackedVector3Array([top[i], under[j], under[i]]), normal)
		add.call(PackedVector3Array([under[0], under[1], under[2]]), Vector3.UP)
		add.call(PackedVector3Array([under[0], under[2], under[3]]), Vector3.UP)
	var out := []
	out.resize(Mesh.ARRAY_MAX)
	out[Mesh.ARRAY_VERTEX] = verts
	out[Mesh.ARRAY_NORMAL] = normals
	return out


## A sheet of paper or a label facing +Z, showing `cut` (0 to 1) of its texture.
## `lift` gives how far each point stands forward, from x and y between -1 and 1.
static func sheet(d: Vector2, cut: Rect2, lift: Callable, cells := 6) -> Array:
	var w := cells + 1
	var h := d * 0.5
	var e := 0.02
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	for j in w:
		for i in w:
			var x := i * 2.0 / cells - 1.0
			var y := 1.0 - j * 2.0 / cells
			var z: float = lift.call(x, y)
			verts.append(Vector3(x * h.x, y * h.y, z))
			normals.append(Vector3((z - lift.call(x + e, y)) / (e * h.x), (z - lift.call(x, y + e)) / (e * h.y), 1.0).normalized())
			uvs.append(cut.position + cut.size * Vector2(float(i) / cells, float(j) / cells))
			if i < cells and j < cells:
				var k := j * w + i
				indices.append_array(PackedInt32Array([k, k + 1, k + w, k + 1, k + w + 1, k + w]))
	return _flat_arrays(verts, normals, uvs, indices)


## A round label facing +Z, showing the largest circle in `cut` (0 to 1) of its texture.
static func disc(r: float, cut: Rect2, segs := 40) -> Array:
	var verts := PackedVector3Array([Vector3.ZERO])
	var normals := PackedVector3Array([Vector3.BACK])
	var uvs := PackedVector2Array([cut.get_center()])
	var indices := PackedInt32Array()
	for i in segs:
		var d := Vector2.from_angle(-i * TAU / segs)
		verts.append(Vector3(d.x, d.y, 0) * r)
		normals.append(Vector3.BACK)
		uvs.append(cut.get_center() + Vector2(d.x, -d.y) * cut.size * 0.5)
		indices.append_array(PackedInt32Array([0, i + 1, (i + 1) % segs + 1]))
	return _flat_arrays(verts, normals, uvs, indices)


## A soft shadow behind something rectangular, facing +Z: solid as far as `d`, then
## fading out over `spread`. For a material that is darkest in the middle of its texture.
static func halo(d: Vector2, spread: float, strength := 1.0) -> Array:
	var h := d * 0.5
	var xs := [-h.x - spread, -h.x, h.x, h.x + spread]
	var ys := [h.y + spread, h.y, -h.y, -h.y - spread]
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	for j in 4:
		for i in 4:
			var inside: bool = i in [1, 2] and j in [1, 2]
			verts.append(Vector3(xs[i], ys[j], 0))
			normals.append(Vector3.BACK)
			uvs.append(Vector2(0.5, 0.5))
			colors.append(Color(1, 1, 1, strength if inside else 0.0))
			if i < 3 and j < 3:
				# The corners are split so that they fade evenly.
				var k := j * 4 + i
				indices.append_array(PackedInt32Array([k, k + 1, k + 4, k + 1, k + 5, k + 4] if i == j
					else [k, k + 1, k + 5, k, k + 5, k + 4]))
	var out := _flat_arrays(verts, normals, uvs, indices)
	out[Mesh.ARRAY_COLOR] = colors
	return out


static func _flat_arrays(verts: PackedVector3Array, normals: PackedVector3Array, uvs: PackedVector2Array, indices: PackedInt32Array) -> Array:
	var out := []
	out.resize(Mesh.ARRAY_MAX)
	out[Mesh.ARRAY_VERTEX] = verts
	out[Mesh.ARRAY_NORMAL] = normals
	out[Mesh.ARRAY_TEX_UV] = uvs
	out[Mesh.ARRAY_INDEX] = indices
	return out


## A sculpted keycap, standing on y = 0 with its front towards +Z. The sides lean in
## to a smaller face, moved by `shift` and hollowed by `dish` from side to side. A
## negative dish arches from front to back instead, like a space bar.
## The UVs are metres from the middle of the cap, seen from above. Points on the
## sides take the UV of the nearest edge of the face, so they get its plain colour.
static func keycap(base: Vector2, face: Vector2, shift: Vector2, height: float, dish: float) -> Array:
	var top := func(p: Vector2) -> Vector3:
		var k := p / (face * 0.5)
		var drop := dish * (1.0 - k.x * k.x) if dish >= 0.0 else -dish * k.y * k.y
		return Vector3(p.x + shift.x, height - drop, p.y + shift.y)
	var up := func(p: Vector2) -> Vector3:
		var k := p / (face * 0.5)
		if dish >= 0.0:
			return Vector3(-dish * 4.0 * k.x / face.x, 1.0, 0.0).normalized()
		return Vector3(0.0, 1.0, -dish * 4.0 * k.y / face.y).normalized()
	var foot := _cap_outline(base, 0.0012)
	var edge := _cap_outline(face, 0.0022)
	var rim := _cap_outline(face - Vector2(0.0009, 0.0009), 0.0019)
	var st := _begin()
	var count := edge.size()
	for i in count:
		var j := (i + 1) % count
		var a: Vector3 = top.call(edge[i]) - Vector3(0, 0.0004, 0)
		var b: Vector3 = top.call(edge[j]) - Vector3(0, 0.0004, 0)
		var na := _cap_side(i, count)
		var nb := _cap_side(j, count)
		_quad(st, Vector3(foot[i].x, 0, foot[i].y), Vector3(foot[j].x, 0, foot[j].y), b, a, na, nb, nb, na)
		var ra: Vector3 = top.call(rim[i])
		var rb: Vector3 = top.call(rim[j])
		var ua: Vector3 = up.call(rim[i])
		var ub: Vector3 = up.call(rim[j])
		_quad(st, a, b, rb, ra, na, nb, ub, ua)
		var ha: Vector3 = top.call(rim[i] * 0.5)
		var hb: Vector3 = top.call(rim[j] * 0.5)
		var va: Vector3 = up.call(rim[i] * 0.5)
		var vb: Vector3 = up.call(rim[j] * 0.5)
		_quad(st, ra, rb, hb, ha, ua, ub, vb, va)
		_tri(st, ha, hb, top.call(Vector2.ZERO), va, vb, Vector3.UP)
	var out := st.commit_to_arrays()
	var inner := face * 0.5 - Vector2(0.0004, 0.0004)
	var uvs := PackedVector2Array()
	for v: Vector3 in out[Mesh.ARRAY_VERTEX]:
		uvs.append((Vector2(v.x, v.z) - shift).clamp(-inner, inner) + shift)
	out[Mesh.ARRAY_TEX_UV] = uvs
	return out


## A rounded rectangle, with extra points along the front and back for the dish to bend.
static func _cap_outline(d: Vector2, r: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var c := d * 0.5 - Vector2(r, r)
	for q in 4:
		var at := Vector2([1, -1, -1, 1][q], [1, 1, -1, -1][q]) * c
		for i in 3:
			pts.append(at + Vector2.from_angle((q + i * 0.5) * PI * 0.5) * r)
		if q % 2 == 0:
			var side := 1.0 if q == 0 else -1.0
			for i in range(1, 4):
				pts.append(Vector2(side * c.x * (1.0 - i * 0.5), side * d.y * 0.5))
	return pts


## The way the side of a cap faces at point `i` of its outline.
static func _cap_side(i: int, count: int) -> Vector3:
	var half := count / 2
	var k := i % half  # three points round a corner, three along the front or back, three round a corner
	var a := PI * 0.25 * (k if k < 3 else maxi(2, k - 4))
	if i >= half:
		a += PI
	return Vector3(cos(a), 0.32, sin(a)).normalized()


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


## Colours a mesh from grid() or lathe(), which is `across` cells wide: shade(row, cell, point) gives
## the colour of each corner.
static func tinted(mesh: Array, across: int, shade: Callable) -> Array:
	var verts: PackedVector3Array = mesh[Mesh.ARRAY_VERTEX]
	var colors := PackedColorArray()
	for v in verts.size():
		colors.append(shade.call(v / 6 / across, v / 6 % across, verts[v]))
	mesh[Mesh.ARRAY_COLOR] = colors
	return mesh


## Many square bars in one mesh, without ends. Each is [from, to, radius].
static func struts(list: Array) -> Array:
	var st := _begin()
	for s: Array in list:
		var dir: Vector3 = (s[1] - s[0]).normalized()
		var x := dir.cross(Vector3.UP if absf(dir.y) < 0.9 else Vector3.RIGHT).normalized()
		for i in 4:
			var a: Vector3 = x.rotated(dir, i * PI * 0.5)
			var b: Vector3 = x.rotated(dir, (i + 1) * PI * 0.5)
			var n := (a + b).normalized()
			_quad(st, s[0] + a * s[2], s[0] + b * s[2], s[1] + b * s[2], s[1] + a * s[2], n, n, n, n)
	return st.commit_to_arrays()


## Like lathe, but gentle bends in the profile are shaded smoothly and sharp ones stay
## crisp. `flats` leaves the sides flat, for things with few of them, like a pencil.
static func turned(profile: Array, segs := 32, flats := false) -> Array:
	var slopes := PackedVector2Array()
	for k in profile.size() - 1:
		slopes.append(Vector2(profile[k + 1][1] - profile[k][1], profile[k][0] - profile[k + 1][0]).normalized())
	var bend := func(k: int, near: int) -> Vector2:
		if near < 0 or near >= slopes.size() or slopes[k].dot(slopes[near]) < 0.75:
			return slopes[k]
		return (slopes[k] + slopes[near]).normalized()
	var st := _begin()
	for k in slopes.size():
		var low: Vector2 = bend.call(k, k - 1)
		var high: Vector2 = bend.call(k, k + 1)
		var a: Array = profile[k]
		var b: Array = profile[k + 1]
		for i in segs:
			var t0 := i * TAU / segs
			var t1 := (i + 1) * TAU / segs
			var d0 := Vector3(cos(t0), 0, sin(t0))
			var d1 := Vector3(cos(t1), 0, sin(t1))
			var f0 := (d0 + d1).normalized() if flats else d0
			var f1 := f0 if flats else d1
			var p := [d0 * a[0] + Vector3.UP * a[1], d1 * a[0] + Vector3.UP * a[1],
				d1 * b[0] + Vector3.UP * b[1], d0 * b[0] + Vector3.UP * b[1]]
			var n := [f0 * low.x + Vector3.UP * low.y, f1 * low.x + Vector3.UP * low.y,
				f1 * high.x + Vector3.UP * high.y, f0 * high.x + Vector3.UP * high.y]
			# Where the profile touches the axis, half of the quad has no area.
			if a[0] > 0.0:
				_tri(st, p[0], p[1], p[2], n[0], n[1], n[2])
			if b[0] > 0.0:
				_tri(st, p[0], p[2], p[3], n[0], n[2], n[3])
	return st.commit_to_arrays()


## A thin printed surface, bent into any shape. `place` gives the point for a place on the
## print, which runs from (0, 0) at the top left to (1, 1). `cut` is the part of the drawn
## sheet it shows, as fractions. `disc` cuts it round.
static func printed(place: Callable, cells: Vector2i, cut: Rect2, disc := false) -> Array:
	var points := PackedVector3Array()
	var spots := PackedVector2Array()
	for j in cells.y + 1:
		for i in cells.x + 1:
			var p := Vector2(float(i) / cells.x, float(j) / cells.y)
			if disc:
				var q := p * 2.0 - Vector2.ONE
				p = (Vector2(q.x * sqrt(1.0 - q.y * q.y * 0.5), q.y * sqrt(1.0 - q.x * q.x * 0.5)) + Vector2.ONE) * 0.5
			points.append(place.call(p))
			spots.append(cut.position + p * cut.size)
	var w := cells.x + 1
	var ups := PackedVector3Array()
	for k in points.size():
		var i := k % w
		var j := k / w
		var across := points[j * w + mini(i + 1, cells.x)] - points[j * w + maxi(i - 1, 0)]
		var down := points[mini(j + 1, cells.y) * w + i] - points[maxi(j - 1, 0) * w + i]
		ups.append(down.cross(across).normalized())
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	for j in cells.y:
		for i in cells.x:
			var a := j * w + i
			for k in [a, a + 1, a + w + 1, a, a + w + 1, a + w]:
				verts.append(points[k])
				normals.append(ups[k])
				uvs.append(spots[k])
	var out := []
	out.resize(Mesh.ARRAY_MAX)
	out[Mesh.ARRAY_VERTEX] = verts
	out[Mesh.ARRAY_NORMAL] = normals
	out[Mesh.ARRAY_TEX_UV] = uvs
	return out


## For printed: around something turned, whose `profile` is [radius, y] going up. The middle
## of the print is at the angle `mid`, where a quarter of a turn is straight ahead, and is `span` wide.
static func around(profile: Array, mid: float, span: float, low: float, high: float) -> Callable:
	return func(p: Vector2) -> Vector3:
		var a := mid - (p.x - 0.5) * span
		var y := lerpf(high, low, p.y)
		var r: float = profile[-1][0]
		for k in range(profile.size() - 1, 0, -1):
			if y <= profile[k][1]:
				r = remap(y, profile[k - 1][1], profile[k][1], profile[k - 1][0], profile[k][0])
		return Vector3(cos(a) * r, y, sin(a) * r)


## A strip of paper along `path`, which runs across the X axis. It shows on both
## sides, with the last point at the top of `cut`, the part of the texture it carries.
static func ribbon(path: PackedVector3Array, width: float, cut: Rect2) -> Array:
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	var along := PackedFloat32Array([0.0])
	for i in range(1, path.size()):
		along.append(along[-1] + path[i].distance_to(path[i - 1]))
	for face in [1.0, -1.0]:
		var first := verts.size()
		for i in path.size():
			var dir := path[mini(i + 1, path.size() - 1)] - path[maxi(i - 1, 0)]
			for side in 2:
				verts.append(path[i] + Vector3((side - 0.5) * width, 0, 0))
				normals.append(Vector3.RIGHT.cross(dir).normalized() * face)
				uvs.append(Vector2(cut.position.x + side * cut.size.x, cut.end.y - cut.size.y * along[i] / along[-1]))
		for i in path.size() - 1:
			var k := first + i * 2
			indices.append_array(PackedInt32Array([k, k + 2, k + 1, k + 1, k + 2, k + 3] if face > 0.0 else [k, k + 1, k + 2, k + 1, k + 3, k + 2]))
	var out := []
	out.resize(Mesh.ARRAY_MAX)
	out[Mesh.ARRAY_VERTEX] = verts
	out[Mesh.ARRAY_NORMAL] = normals
	out[Mesh.ARRAY_TEX_UV] = uvs
	out[Mesh.ARRAY_INDEX] = indices
	return out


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


## Thin three-sided spikes in one mesh. Each is [base, tip, radius at the base].
static func spikes(list: Array) -> Array:
	var st := _begin()
	for s in list:
		var dir: Vector3 = (s[1] - s[0]).normalized()
		var x := dir.cross(Vector3.UP if absf(dir.y) < 0.9 else Vector3.RIGHT).normalized()
		for i in 3:
			var a := x.rotated(dir, i * TAU / 3.0)
			var b := x.rotated(dir, (i + 1) * TAU / 3.0)
			_tri(st, s[0] + a * s[2], s[0] + b * s[2], s[1], a, b, (a + b).normalized())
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


## The outline of a basin, seen from above: rounded in front and squarer behind. `s` is its width,
## where its back and its front are, where it is widest, how square the back is (2 is an ellipse),
## its height, and how square the front is if it isn't nearly an ellipse. The points are evenly spaced.
static func plan(s: Array, count: int) -> PackedVector3Array:
	const FINE := 720
	var fine := PackedVector2Array()
	var length := PackedFloat32Array([0.0])
	for i in FINE + 1:
		var a := Vector2.from_angle((0.25 + float(i) / FINE) * TAU)
		var e: float = 2.0 / (s[4] if a.y < 0.0 else (s[6] if s.size() > 6 else 2.2))
		var deep: float = s[3] - s[1] if a.y < 0.0 else s[2] - s[3]
		fine.append(Vector2(signf(a.x) * pow(absf(a.x), e) * s[0] * 0.5, s[3] + signf(a.y) * pow(absf(a.y), e) * deep))
		if i > 0:
			length.append(length[-1] + fine[i].distance_to(fine[i - 1]))
	var ring := PackedVector3Array()
	var k := 0
	for i in count:
		var want := length[-1] * i / count
		while length[k + 1] < want:
			k += 1
		var p := fine[k].lerp(fine[k + 1], inverse_lerp(length[k], length[k + 1], want))
		ring.append(Vector3(p.x, s[5], p.y))
	return ring


## A closed surface through rings with the same number of points, which run from X to Z as seen
## from the first to the last going up. It is shaded as one curved surface, but for an edge at
## the rings in `crisp`. `tints` colours each stretch, from its ring to the next.
static func hull(rings: Array[PackedVector3Array], crisp: Array[int] = [], tints: Array[Color] = []) -> Array:
	var st := _begin()
	var group := 0
	st.set_smooth_group(group)
	for k in rings.size() - 1:
		if k in crisp:
			group += 1
			st.set_smooth_group(group)
		if tints:
			st.set_color(tints[k])
		var count := rings[k].size()
		for i in count:
			var j := (i + 1) % count
			for v: Vector3 in [rings[k][i], rings[k][j], rings[k + 1][i], rings[k][j], rings[k + 1][j], rings[k + 1][i]]:
				st.add_vertex(v)
	for end in [0, rings.size() - 1]:
		if tints:
			st.set_color(tints[end])
		st.set_smooth_group(100 + end)
		var ring := rings[end]
		# In strips across, since the end of a cloth is long and bent.
		var count := ring.size()
		for i in count / 2 - 1:
			var a := ring[i]
			var b := ring[i + 1]
			var c := ring[count - 1 - i]
			var d := ring[count - 2 - i]
			for v: Vector3 in ([a, c, b, b, c, d] if end == 0 else [a, b, c, b, d, c]):
				st.add_vertex(v)
	st.generate_normals()
	return st.commit_to_arrays()


## A knob with `lobes` to grip it by, from a list of [radius, y] going up.
static func lobed(profile: Array, lobes: int, depth: float, count: int) -> Array:
	var rings: Array[PackedVector3Array] = []
	for s: Array in profile:
		var ring := PackedVector3Array()
		for i in count:
			var a := i * TAU / count
			var r: float = s[0] * (1.0 - depth * (0.5 - 0.5 * cos(a * lobes)))
			ring.append(Vector3(cos(a) * r, s[1], sin(a) * r))
		rings.append(ring)
	return hull(rings)


## A round bar from a to b, with flat ends.
static func rounded_bar(a: Vector3, b: Vector3, r: float, sides: int) -> Array:
	var h := a.distance_to(b)
	var bar := turned([[0.0, 0.0], [r * 0.85, 0.0], [r, r * 0.15], [r, h - r * 0.15], [r * 0.85, h], [0.0, h]], sides)
	var turn := Transform3D(Basis(Quaternion(Vector3.UP, (b - a).normalized())), a)
	bar[Mesh.ARRAY_VERTEX] = turn * (bar[Mesh.ARRAY_VERTEX] as PackedVector3Array)
	bar[Mesh.ARRAY_NORMAL] = Transform3D(turn.basis, Vector3.ZERO) * (bar[Mesh.ARRAY_NORMAL] as PackedVector3Array)
	return bar


## Something flat or round along a path, such as a strap, seen from all sides. `section` gives the
## outline for how far along you are (0 to 1) and how far round (0 to 1, from the back): x across, y out.
static func swept(points: Array, steps: int, around: int, section: Callable) -> Array:
	var path := PackedVector3Array()
	for i in points.size() - 1:
		for k in steps:
			path.append((points[i] as Vector3).cubic_interpolate(points[i + 1], points[maxi(i - 1, 0)], points[mini(i + 2, points.size() - 1)], float(k) / steps))
	path.append(points[-1])
	var last := path.size() - 1
	var place := func(q: Vector2) -> Vector3:
		var i := roundi(q.y * last)
		var dir := (path[mini(i + 1, last)] - path[maxi(i - 1, 0)]).normalized()
		var across := (Vector3.RIGHT - dir * dir.x).normalized()
		var s: Vector2 = section.call(q.y, q.x)
		return path[i] + across * s.x + dir.cross(across) * s.y
	return printed(place, Vector2i(around, last), Rect2())


## Something that lies on the floor, given as rows of points with their colours: the rows go towards +z, and the points in them towards +x.
static func laid(rows: Array[PackedVector3Array], shades: Array[PackedColorArray]) -> Array:
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	var w := rows[0].size()
	for j in rows.size():
		verts.append_array(rows[j])
		colors.append_array(shades[j])
		for i in w:
			normals.append(Vector3.UP)
			uvs.append(Vector2(0.5, 0.5))  # the darkest place on _blob
			if j < rows.size() - 1 and i < w - 1:
				var k := j * w + i
				indices.append_array(PackedInt32Array([k, k + 1, k + w, k + 1, k + w + 1, k + w]))
	var out := _flat_arrays(verts, normals, uvs, indices)
	out[Mesh.ARRAY_COLOR] = colors
	return out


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


## Square tiles with grout between them, to multiply over a colour: `count` of them each way.
## No two are quite as bright.
static func tiles(count: int) -> ImageTexture:
	const PX := 64
	var img := Image.create_empty(count * PX, count * PX, false, Image.FORMAT_RGB8)
	img.fill(Color(0.74, 0.73, 0.69))
	var dice := RandomNumberGenerator.new()
	dice.seed = 11
	for i in count * count:
		var at := Vector2i(i % count, i / count) * PX
		var shade := dice.randf_range(0.93, 1.0)
		img.fill_rect(Rect2i(at + Vector2i(1, 1), Vector2i(PX - 2, PX - 2)), Color(shade, shade, shade) * 0.93)
		img.fill_rect(Rect2i(at + Vector2i(3, 3), Vector2i(PX - 6, PX - 6)), Color(shade, shade, shade))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


## Wood laminate to multiply over a colour: bands and fine fibres that run along the width.
## One picture covers a whole desk top, so nothing repeats.
static func laminate() -> ImageTexture:
	var n := FastNoiseLite.new()
	n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	n.frequency = 0.006
	n.fractal_octaves = 5
	n.fractal_lacunarity = 3.1
	n.fractal_gain = 0.72
	# Few pixels along the grain and many across it stretch the noise into fibres.
	var img := n.get_image(72, 1536, false, false, true)
	img.convert(Image.FORMAT_RGB8)
	img.adjust_bcs(1.0, 0.42, 1.0)
	img.adjust_bcs(1.6, 1.0, 1.0)
	img.resize(256, 1536, Image.INTERPOLATE_CUBIC)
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
