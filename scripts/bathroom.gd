class_name Bathroom
extends RefCounted
## The bathroom: the toilet, the basin, the shower and the washing machine.
##
## Built with the station's own functions, as the other rooms are. What they share is in quarters.gd.

var _q: Quarters
var _st: Station


func _init(quarters: Quarters) -> void:
	_q = quarters
	_st = quarters._st


func build() -> void:
	var r: Rect2 = FloorPlan.ROOMS.bathroom
	var tiles := _st._grained(Color("c9cfc6"), "tiles", 1.0)
	tiles.roughness = 0.35
	tiles.uv1_scale = Vector3.ONE / 1.2
	var slabs := _st._grained(Color("6f8a88"), "tiles", 1.0)
	slabs.roughness = 0.45
	slabs.uv1_scale = Vector3.ONE / 0.8
	_q._shell("bathroom", tiles, slabs, false)
	_q._batten("bathroom light", Vector2(r.get_center().x, 8.9), 0.64, true, 0.62, 4.0)
	_st._build_switch("bathroom light")
	_build_toilet()
	_build_basin()
	_build_shower()
	_build_washer()


## The toilet, and the paper on the wall beside it.
func _build_toilet() -> void:
	var r: Rect2 = FloorPlan.ROOMS.bathroom
	var china := _st._mat(Color("dfe0d8"), 0.2)
	var chrome := _st._mat(Color("a4a6a6"), 0.2)
	var white := _st._mat(Color("d5d3c6"), 0.4)
	var n := _st._on_wall(Vector3(0.75, 0, r.end.y), PI)
	var oval := func(profile: Array, at: Vector3, m: Material) -> void:
		_st._mesh(Shapes.turned(profile, 36), m, at, n).scale = Vector3(1.0, 1.0, 1.28)
	oval.call([[0.115, 0.0], [0.110, 0.03], [0.092, 0.12], [0.098, 0.20], [0.140, 0.30], [0.172, 0.365], [0.176, 0.39], [0.168, 0.40], [0.0, 0.40]], Vector3(0, 0, 0.43), china)
	oval.call([[0.180, 0.0], [0.184, 0.008], [0.182, 0.018], [0.0, 0.021]], Vector3(0, 0.402, 0.43), white)
	oval.call([[0.182, 0.0], [0.185, 0.008], [0.178, 0.020], [0.10, 0.026], [0.0, 0.027]], Vector3(0, 0.425, 0.43), white)
	_st._box(Vector3(0.20, 0.40, 0.26), Vector3(0, 0.20, 0.15), china, n, 0.03)
	_st._box(Vector3(0.38, 0.34, 0.17), Vector3(0, 0.60, 0.095), china, n, 0.022)
	_st._box(Vector3(0.40, 0.035, 0.19), Vector3(0, 0.785, 0.10), china, n, 0.010)
	_st._cylinder(0.022, 0.010, Vector3(0, 0.806, 0.10), chrome, n, -1.0, 20)
	_st._shadow(Vector2(0.54, 0.88), Vector3(0.75, 0.003 - Station.TOP, r.end.y - 0.40))

	# The paper, on the wall beside it.
	var holder := _st._on_wall(Vector3(r.position.x, 0.72, 10.15), PI * 0.5)
	_st._rod(Vector3(-0.07, 0.03, 0.0), Vector3(-0.07, 0.03, 0.062), 0.005, chrome, holder)
	_st._rod(Vector3(-0.07, 0.03, 0.060), Vector3(0.065, 0.03, 0.060), 0.005, chrome, holder)
	_st._cylinder(0.050, 0.10, Vector3(0, 0.0, 0.060), _st._mat(Color("e4e2d8")), holder, -1.0, 24).rotation.z = PI * 0.5
	_st._box(Vector3(0.10, 0.12, 0.001), Vector3(0, -0.06, 0.110), _st._mat(Color("e4e2d8")), holder, 0.0)


## The basin, its tap, a mirror with a shelf under it, and a towel on a rail.
func _build_basin() -> void:
	var r: Rect2 = FloorPlan.ROOMS.bathroom
	var china := _st._mat(Color("dfe0d8"), 0.2)
	var chrome := _st._mat(Color("a4a6a6"), 0.2)
	var white := _st._mat(Color("d5d3c6"), 0.4)
	var n := _st._on_wall(Vector3(r.end.x, 0, 8.325), -PI * 0.5)
	_st._mesh(Shapes.turned([[0.075, 0.0], [0.066, 0.05], [0.060, 0.40], [0.085, 0.70]], 28), china, Vector3(0, 0, 0.17), n)
	var bowl := _st._mesh(Shapes.turned([[0.07, 0.68], [0.15, 0.72], [0.225, 0.80], [0.243, 0.845], [0.240, 0.855], [0.226, 0.855], [0.205, 0.82], [0.13, 0.755], [0.02, 0.745], [0.0, 0.745]], 40), china, Vector3(0, 0, 0.215), n)
	bowl.scale.z = 0.84
	_st._box(Vector3(0.40, 0.06, 0.09), Vector3(0, 0.825, 0.045), china, n, 0.014)
	_st._cylinder(0.018, 0.002, Vector3(0, 0.748, 0.215), chrome, n, -1.0, 18)
	_st._cylinder(0.020, 0.07, Vector3(0, 0.888, 0.055), chrome, n, 0.017, 18)
	_st._mesh(Shapes.tube([Vector3(0, 0.905, 0.055), Vector3(0, 0.930, 0.09), Vector3(0, 0.928, 0.15), Vector3(0, 0.905, 0.165)], 0.010, 5, 10), chrome, Vector3.ZERO, n)
	_st._rod(Vector3(0, 0.925, 0.05), Vector3(0, 0.960, 0.012), 0.006, chrome, n)
	_st._box(Vector3(0.075, 0.022, 0.05), Vector3(0.16, 0.866, 0.05), _st._mat(Color("b9c7a4"), 0.4), n, 0.008)
	_q._mirror(Vector2(0.44, 0.58), Vector3(0, 1.56, 0), n, chrome)
	_st._box(Vector3(0.46, 0.012, 0.11), Vector3(0, 1.18, 0.06), white, n, 0.003)
	_st._mesh(Shapes.lathe([[0.032, 0.0], [0.035, 0.09], [0.032, 0.09], [0.030, 0.008], [0.0, 0.008]], 20), _st._mat(Color("4f7a74"), 0.3), Vector3(-0.14, 1.186, 0.06), n)
	for brush: Array in [[Color("b8463a"), 0.35], [Color("3a6a9a"), -0.25]]:
		_st._rod(Vector3(-0.14, 1.20, 0.06), Vector3(-0.14 + brush[1] * 0.12, 1.36, 0.052), 0.004, _st._mat(brush[0], 0.4), n)
	_st._mesh(Shapes.lathe([[0.022, 0.0], [0.024, 0.09], [0.012, 0.105], [0.012, 0.125], [0.0, 0.126]], 18), _st._mat(Color("3e5f46"), 0.3), Vector3(0.13, 1.186, 0.055), n)

	# A towel on a rail next to it.
	var rail := _st._on_wall(Vector3(r.end.x, 0, 7.72), -PI * 0.5)
	_st._rod(Vector3(-0.24, 1.20, 0.06), Vector3(0.24, 1.20, 0.06), 0.008, chrome, rail)
	for s in [-1.0, 1.0]:
		_st._rod(Vector3(s * 0.235, 1.20, 0.0), Vector3(s * 0.235, 1.20, 0.06), 0.007, chrome, rail)
	var towel := PackedVector2Array([Vector2(0.074, -0.56), Vector2(0.076, -0.05), Vector2(0.072, 0.006), Vector2(0.060, 0.014), Vector2(0.048, 0.006), Vector2(0.044, -0.42)])
	_st._mesh(Shapes.moulding(towel, 0.34), _st._grained(Color("b7764f"), "carpet", 5.0), Vector3(0, 1.20, 0), rail)


## The shower, in the corner behind a curtain that is pulled half aside, and the mat in front of it.
func _build_shower() -> void:
	var r: Rect2 = FloorPlan.ROOMS.bathroom
	var chrome := _st._mat(Color("a4a6a6"), 0.2)
	_build_tray(Vector3(1.675, 0, 10.425))
	# The rail, bent round the corner in one piece. It runs just inside the rim of the tray.
	var corner := Vector3(1.285, RAIL, 10.035)
	const BEND := 0.07
	var path := [Vector3(corner.x, RAIL, r.end.y), Vector3(corner.x, RAIL, corner.z + BEND + 0.001)]
	for i in 9:
		var a := i / 8.0 * PI * 0.5
		path.append(corner + Vector3(BEND * (1.0 - cos(a)), 0, BEND * (1.0 - sin(a))))
	path.append_array([corner + Vector3(BEND + 0.001, 0, 0), Vector3(r.end.x, RAIL, corner.z)])
	_st._mesh(Shapes.tube(path, 0.0125, 1, 12), chrome)
	_flange(_st._on_wall(Vector3(corner.x, RAIL, r.end.y), PI), chrome)
	_flange(_st._on_wall(Vector3(r.end.x, RAIL, corner.z), -PI * 0.5), chrome)
	# A stay from the bend to the ceiling carries the weight.
	var stay := corner + Vector3(1, 0, 1) * BEND * (1.0 - sqrt(0.5))
	_st._cylinder(0.0065, Quarters.HEIGHT - RAIL, Vector3(stay.x, (RAIL + Quarters.HEIGHT) * 0.5, stay.z), chrome, null, -1.0, 10)
	_st._mesh(Shapes.turned([[0.012, 0.0], [0.0165, 0.004], [0.0165, 0.026], [0.010, 0.034], [0.0, 0.034]], 16), chrome, stay - Vector3(0, 0.014, 0))
	var up := Node3D.new()
	_st._here.add_child(up)
	up.position = Vector3(stay.x, Quarters.HEIGHT, stay.z)
	up.rotation = Vector3(PI * 0.5, PI * 0.25, 0)
	_flange(up, chrome)

	# One curtain is pushed back against the wall, and the other hangs between you and the toilet.
	var front := _st._on_wall(Vector3(r.end.x - 0.015, RAIL, corner.z), PI)
	_hang_curtain(front, 0.375, Vector2(0.0, 0.455), 8, 1.0)
	var side := _st._on_wall(Vector3(corner.x, RAIL, corner.z + BEND + 0.012), -PI * 0.5)
	_hang_curtain(side, 0.695, Vector2(-0.035, 0.715), 9, 4.0)

	var prints := _st._drawn(SHOWER_SHEET, _draw_shower_sheet.bind(_st))
	_build_mixer(_st._on_wall(Vector3(1.60, 0, r.end.y), PI), prints)
	_build_basket(_st._on_wall(Vector3(r.end.x, 1.12, r.end.y), PI), prints)
	_build_mat(Vector3(1.36, 0, 9.715))


const RAIL := 2.02  ## Height of the curtain rail.
const SHOWER_SHEET := Vector2i(688, 256)
const SHAMPOO := Rect2(0, 0, 176, 256)
const HEAT_SCALE := Rect2(184, 0, 320, 124)
const FLOW_SCALE := Rect2(184, 130, 320, 124)
const MIXER_NAME := Rect2(520, 0, 160, 40)


## What is printed on the shampoo and the mixer. It is static, as this object is gone by the time it is drawn.
static func _draw_shower_sheet(c: Control, st: Station) -> void:
	c.draw_rect(Rect2(Vector2.ZERO, c.size), Color("a4a6a6"))
	var ink := Color("2b3a34")
	c.draw_rect(SHAMPOO, Color("d9d4bd"))
	c.draw_rect(Rect2(0, 26, 176, 74), Color("4c6b45"))
	st._centred(c, "BJERKA", 78, 176, 40, Color("e6e1cc"))
	st._centred(c, "SHAMPOO", 134, 176, 27, ink)
	st._centred(c, "with birch leaf", 158, 176, 17, ink)
	# A sprig of birch.
	for i in 5:
		var side := -1.0 if i % 2 else 1.0
		c.draw_set_transform(Vector2(88 + side * 11, 214 - i * 9), side * 0.7, Vector2(1.0, 0.55))
		c.draw_circle(Vector2.ZERO, 10, Color("4c6b45"))
	c.draw_set_transform(Vector2.ZERO)
	c.draw_line(Vector2(88, 226), Vector2(88, 170), Color("4c6b45"), 2.5)
	c.draw_rect(Rect2(0, 232, 176, 10), Color("4c6b45"))
	# The scales go round the ends of the mixer, so they lie on their side here: up is to the right.
	var font := c.get_theme_default_font()
	for i in 6:
		var x := HEAT_SCALE.position.x + 30 + i * 52
		var col := Color("2f5d8a") if i < 2 else Color("9a2c22") if i > 3 else ink
		c.draw_rect(Rect2(x - 3, 92, 6, 30), col)
		c.draw_set_transform(Vector2(x - 12, 20), PI * 0.5)
		c.draw_string(font, Vector2.ZERO, ["20", "30", "35", "38", "42", "50"][i], HORIZONTAL_ALIGNMENT_CENTER, 64, 34, col)
		c.draw_set_transform(Vector2.ZERO)
	var o := FLOW_SCALE.position
	c.draw_colored_polygon(PackedVector2Array([o + Vector2(120, 96), o + Vector2(300, 24), o + Vector2(300, 96)]), Color("2f5d8a"))
	c.draw_circle(o + Vector2(64, 72), 22, ink)
	c.draw_circle(o + Vector2(64, 72), 14, Color("a4a6a6"))
	c.draw_string(font, MIXER_NAME.position + Vector2(0, 31), "NORDVA", HORIZONTAL_ALIGNMENT_CENTER, MIXER_NAME.size.x, 32, ink)


## The same piece in many places, as one mesh.
static func _repeat(piece: Array, places: Array[Transform3D]) -> Array:
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var from: PackedVector3Array = piece[Mesh.ARRAY_VERTEX]
	var ways: PackedVector3Array = piece[Mesh.ARRAY_NORMAL]
	if piece[Mesh.ARRAY_INDEX] != null:
		var v := PackedVector3Array()
		var n := PackedVector3Array()
		for i: int in piece[Mesh.ARRAY_INDEX]:
			v.append(from[i])
			n.append(ways[i])
		from = v
		ways = n
	for p in places:
		verts.append_array(p * from)
		normals.append_array(Transform3D(p.basis, Vector3.ZERO) * ways)
	var out := []
	out.resize(Mesh.ARRAY_MAX)
	out[Mesh.ARRAY_VERTEX] = verts
	out[Mesh.ARRAY_NORMAL] = normals
	return out


## The plate that holds a rail to the wall, facing +Z, with a screw on each side.
func _flange(n: Node3D, m: Material) -> void:
	_st._mesh(Shapes.turned([[0.031, 0.0], [0.031, 0.003], [0.029, 0.005], [0.019, 0.007], [0.017, 0.010], [0.017, 0.024], [0.0155, 0.026], [0.012, 0.026]], 24), m, Vector3.ZERO, n).rotation.x = PI * 0.5
	for s in [-1.0, 1.0]:
		_st._mesh(Shapes.turned([[0.0042, 0.0], [0.0035, 0.0018], [0.0, 0.0024]], 8), m, Vector3(s * 0.0235, 0, 0.0055), n).rotation.x = PI * 0.5


## The tray: a rounded rim, and a floor that falls towards the drain, with studs to stand on.
func _build_tray(at: Vector3) -> void:
	var china := _st._mat(Color("dfe0d8"), 0.2)
	var chrome := _st._mat(Color("a4a6a6"), 0.2)
	var dark := _st._mat(Color("26282b"), 0.4)
	const LOW := 0.052   # the floor by the drain
	const HIGH := 0.063  # and along the edges
	# From the middle, up over the rim, and down to a plinth that is set back a little.
	var profile := [[0.365, LOW], [0.080, HIGH], [0.066, HIGH + 0.0015], [0.055, 0.070], [0.050, 0.080], [0.047, 0.091], [0.043, 0.0975], [0.036, 0.100],
		[0.012, 0.100], [0.005, 0.0985], [0.001, 0.094], [0.0, 0.088], [0.0, 0.082], [0.0, 0.026], [0.001, 0.022], [0.004, 0.020], [0.008, 0.020], [0.008, 0.017], [0.008, 0.0]]
	_st._mesh(Shapes.cushion(Vector2(0.85, 0.85), 0.035, profile, func(v: Vector3) -> Vector3: return v), china, at).rotation.x = -PI * 0.5
	_st._shadow(Vector2(1.0, 1.0), Vector3(at.x - 0.02, 0.003 - Station.TOP, at.z - 0.02))
	var studs: Array[Transform3D] = []
	for i in 11:
		for j in 11:
			var p := Vector2(i - 5, j - 5) * 0.060
			# None by the drain, nor in the corners.
			if p.length() > 0.08 and absf(p.x) + absf(p.y) < 0.56:
				studs.append(Transform3D(Basis.IDENTITY, Vector3(p.x, lerpf(LOW, HIGH, (maxf(absf(p.x), absf(p.y)) - 0.06) / 0.285) - 0.0002, p.y)))
	_st._mesh(_repeat(Shapes.turned([[0.0125, 0.0], [0.0095, 0.0017], [0.0, 0.0020]], 6), studs), _st._mat(Color("c6c8bf"), 0.2), at)
	# The drain, with a grate over the hole.
	var drain := at + Vector3(0, LOW, 0)
	_st._mesh(Shapes.turned([[0.049, 0.0], [0.048, 0.0025], [0.045, 0.0035], [0.039, 0.0030], [0.037, 0.0008]], 28), chrome, drain)
	_st._cylinder(0.038, 0.001, drain + Vector3(0, 0.0006, 0), dark, null, -1.0, 24)
	var bars: Array[Transform3D] = []
	for i in 5:
		var x := (i - 2) * 0.0145
		bars.append(Transform3D(Basis.from_scale(Vector3(1, 1, sqrt(0.038 * 0.038 - x * x) * 2.0)), Vector3(x, 0.0022, 0)))
	bars.append(Transform3D(Basis(Vector3.UP, PI * 0.5).scaled_local(Vector3(1, 1, 0.076)), Vector3(0, 0.0022, 0)))
	_st._mesh(_repeat(Shapes.box(Vector3(0.0048, 0.0016, 1.0), 0.0), bars), chrome, drain)
	_st._mesh(Shapes.turned([[0.0085, 0.0], [0.0075, 0.0018], [0.0, 0.0022]], 12), chrome, drain + Vector3(0, 0.0026, 0))


## A curtain of coated cloth on rings, in the plane of `n`, whose middle is the rail. It starts at
## x = 0 and is `wide` at the top. `foot` says from where to where it reaches at the bottom.
## Up by the rings there are `folds` tight ones, and further down they run together two by two.
func _hang_curtain(n: Node3D, wide: float, foot: Vector2, folds: int, dice: float) -> void:
	const DEEP := 0.020   # how far the folds reach out at the rings
	const EYE := 0.027    # how far down the eyelets are
	const LONG := 1.875
	var place := func(u: float, v: float) -> Vector3:
		var a := u * folds * TAU
		# No two of the folds below are the same.
		var b := a * 0.5 + 0.55 * sin(u * 8.3 + dice) + 0.35 * sin(u * 17.0 + dice * 2.3)
		var open := smoothstep(0.02, 0.85, v)
		var spread := lerpf(wide, foot.y - foot.x, open)
		var x := foot.x * open + u * spread
		# The cloth bulges a little at the peaks, and is steep between them.
		x += (sin(a * 2.0) * (1.0 - open) + sin(b * 2.0) * 1.5 * open * sin(u * PI)) * 0.40 * spread / (folds * TAU)
		var big := 0.033 * (0.82 + 0.30 * sin(u * 11.0 + dice * 1.7))
		var z := DEEP * cos(a) * (1.0 - 0.72 * open) + big * cos(b) * open
		z += 0.010 * sin(v * 5.0 + u * 4.0 + dice) * open - 0.013 * open
		# It sags between the rings, and the hem isn't straight.
		var y := EYE - 0.012 + 0.0045 * (1.0 - cos(a)) * (1.0 - v) + v * LONG + 0.009 * v * sin(u * 5.0 + dice)
		return Vector3(x, z, y)
	# A hem at the top and the bottom, and two woven stripes. The colours are of the row that starts there: seams and stripes.
	var rows := [0.0, 0.020, 0.0215, 0.07, 0.19, 0.32, 0.46, 0.60, 0.73, 0.80, 0.826, 0.838, 0.847, 0.90, 0.970, 0.9715, 1.0]
	var plain := Color("a9bdb4")
	var stripes := {1: Color("87a096"), 9: Color("5f857d"), 11: Color("5f857d"), 14: Color("87a096")}
	var across := folds * 8
	var faces: Array[Array] = [[], []]
	for v: float in rows:
		var thick := 0.0030 if v < 0.021 or v > 0.971 else 0.0010
		var pair := [PackedVector3Array(), PackedVector3Array()]
		for i in across + 1:
			var u := float(i) / across
			var p: Vector3 = place.call(u, v)
			var along: Vector3 = place.call(u + 0.002, v) - place.call(u - 0.002, v)
			var down: Vector3 = place.call(u, v + 0.002) - place.call(u, v - 0.002)
			var out := down.cross(along).normalized() * thick
			# The near side goes round the edges, to close them.
			if i == 0:
				pair[0].append(p - out)
			pair[0].append(p + out)
			pair[1].append(p - out)
			if i == across:
				pair[0].append(p - out)
		faces[0].append(pair[0])
		faces[1].append(pair[1])
	faces[0].append((faces[1][-1] as PackedVector3Array).duplicate())
	faces[0][-1].insert(0, faces[0][-1][0])
	faces[0][-1].append(faces[0][-1][-1])
	for side in 2:
		var grid: Array[PackedVector3Array] = []
		grid.assign(faces[side])
		var cloth := Shapes.grid(grid, 0.1)
		var verts: PackedVector3Array = cloth[Mesh.ARRAY_VERTEX]
		var normals: PackedVector3Array = cloth[Mesh.ARRAY_NORMAL]
		if side == 1:
			# The far side faces the other way.
			for i in range(0, verts.size(), 3):
				var swap := verts[i]
				verts[i] = verts[i + 1]
				verts[i + 1] = swap
				var turn := normals[i]
				normals[i] = -normals[i + 1]
				normals[i + 1] = -turn
				normals[i + 2] = -normals[i + 2]
			cloth[Mesh.ARRAY_VERTEX] = verts
			cloth[Mesh.ARRAY_NORMAL] = normals
		var colors := PackedColorArray()
		var step := (grid[0].size() - 1) * 6
		for i in verts.size():
			colors.append(stripes.get(i / step, plain))
		cloth[Mesh.ARRAY_COLOR] = colors
		# White, so that it joins what else has this gloss.
		_st._mesh(cloth, _st._mat(Color.WHITE, 0.4), Vector3.ZERO, n).rotation.x = PI * 0.5
	# The rings, through brass eyelets in the peaks of the folds.
	var loop := []
	for i in 11:
		var a := i * TAU / 10.0
		loop.append(Vector3(0, sin(a) * 0.030, cos(a) * 0.022))
	var rings: Array[Transform3D] = []
	var eyes: Array[Transform3D] = []
	for k in folds + 1:
		var x := clampf(k * wide / folds, 0.008, wide - 0.008)
		rings.append(Transform3D(Basis(Vector3.UP, 0.22 * sin(k * 2.7 + dice)), Vector3(x, -0.0145, 0)))
		eyes.append(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(x, -EYE, DEEP + 0.0022)))
	_st._mesh(_repeat(Shapes.tube(loop, 0.0021, 1, 5), rings), _st._mat(Color("d5d3c6"), 0.4), Vector3.ZERO, n)
	_st._mesh(_repeat(Shapes.turned([[0.0078, 0.0], [0.0070, 0.0014], [0.0040, 0.0010]], 10), eyes), _st._mat(Color("9a8a58"), 0.3), Vector3.ZERO, n)


## A mixer with a thermostat, and a hand shower on a rail over it.
func _build_mixer(n: Node3D, prints: Material) -> void:
	var chrome := _st._mat(Color("a4a6a6"), 0.2)
	var white := _st._mat(Color("d5d3c6"), 0.4)
	var dark := _st._mat(Color("26282b"), 0.4)
	const Y := 1.08
	const Z := 0.058
	const R := 0.0215
	# Hot and cold come out of the wall, through a plate and a nut each.
	for s in [-1.0, 1.0]:
		var pipe := Vector3(s * 0.075, Y, 0)
		_st._mesh(Shapes.turned([[0.034, 0.0], [0.034, 0.003], [0.030, 0.007], [0.018, 0.011], [0.013, 0.012], [0.013, Z]], 26), chrome, pipe, n).rotation.x = PI * 0.5
		_st._mesh(Shapes.turned([[0.0175, 0.017], [0.0195, 0.0185], [0.0195, 0.032], [0.0175, 0.0335], [0.0, 0.0335]], 6, true), chrome, pipe, n).rotation.x = PI * 0.5
	# The body lies along X. Its profile goes from left to right.
	var bar := Node3D.new()
	n.add_child(bar)
	bar.position = Vector3(0, Y, Z)
	var body := _st._mesh(Shapes.turned([[0.0, -0.106], [R - 0.002, -0.106], [R, -0.104], [R, -0.066], [R + 0.002, -0.063], [R + 0.002, 0.063], [R, 0.066], [R, 0.104], [R - 0.002, 0.106], [0.0, 0.106]], 22), chrome, Vector3.ZERO, bar)
	body.rotation.z = -PI * 0.5
	for s in [-1.0, 1.0]:
		var grip := Node3D.new()
		bar.add_child(grip)
		grip.position.x = s * 0.108
		grip.rotation = Vector3(0.35 if s > 0.0 else -0.2, 0, -s * PI * 0.5)
		_st._mesh(Shapes.turned([[0.019, -0.003], [0.019, 0.001]], 20), dark, Vector3.ZERO, grip)
		_st._mesh(Shapes.turned([[0.022, 0.0005], [0.0245, 0.002], [0.0250, 0.006], [0.0240, 0.040], [0.0225, 0.046], [0.018, 0.0495], [0.0, 0.051]], 22), white, Vector3.ZERO, grip)
		var ribs: Array[Transform3D] = []
		for i in 14:
			var a := (i + 0.5) * TAU / 14.0
			ribs.append(Transform3D(Basis(Vector3.UP, -a), Vector3(cos(a) * 0.0245, 0.024, sin(a) * 0.0245)))
		_st._mesh(_repeat(Shapes.box(Vector3(0.0036, 0.031, 0.0042), 0.0), ribs), white, Vector3.ZERO, grip)
		# The mark to set against the scale.
		_st._box(Vector3(0.0012, 0.005, 0.003), Vector3(0, 0.0045, 0.0247), dark, grip, 0.0)
		# The scale itself, round the end of the body.
		var cut: Rect2 = HEAT_SCALE if s > 0.0 else FLOW_SCALE
		var curl := func(p: Vector2) -> Vector3:
			# It is printed along a strip, which goes round from below to the top.
			var a := lerpf(-0.75, 1.45, p.x)
			var r := R + 0.0005
			return Vector3(s * lerpf(0.082, 0.103, p.y), sin(a) * r, cos(a) * r)
		_st._mesh(_outward(Shapes.printed(curl, Vector2i(12, 1), _st._portion(cut, SHOWER_SHEET))), prints, Vector3.ZERO, bar)
	# A red button on the hot side: past 38 degrees you have to hold it in.
	_st._mesh(Shapes.turned([[0.0050, 0.0], [0.0050, 0.003], [0.0040, 0.0042], [0.0, 0.0046]], 12), _st._mat(Color("8f2f26"), 0.4), Vector3(0.132, 0.0175, 0.0175), bar).rotation.x = PI * 0.25
	var name_plate := func(x: float, y: float) -> float:
		return sqrt(pow(R + 0.0026, 2.0) - pow(y * 0.0058, 2.0)) + x * 0.0
	_st._mesh(Shapes.sheet(Vector2(0.046, 0.0116), _st._portion(MIXER_NAME, SHOWER_SHEET), name_plate, 4), prints, Vector3.ZERO, bar)
	# The outlet underneath.
	_st._mesh(Shapes.turned([[0.0, -0.046], [0.0085, -0.046], [0.0100, -0.044], [0.0100, -0.031], [0.0120, -0.030], [0.0120, -0.018]], 16), chrome, Vector3(0.0, 0.0, 0.0), bar)

	# The rail.
	const RISER := 0.052
	_st._cylinder(0.009, 0.74, Vector3(0, 1.62, RISER), chrome, n, -1.0, 16)
	for y in [1.262, 1.978]:
		_st._mesh(Shapes.turned([[0.021, 0.0], [0.021, 0.003], [0.017, 0.006], [0.0115, 0.010], [0.0110, RISER]], 18), chrome, Vector3(0, y, 0), n).rotation.x = PI * 0.5
		_st._mesh(Shapes.turned([[0.0, -0.015], [0.0125, -0.015], [0.0140, -0.013], [0.0140, 0.013], [0.0125, 0.015], [0.0, 0.015]], 18), chrome, Vector3(0, y, RISER), n)
	# The holder slides on it, and a knob on the side clamps it.
	var slider := Node3D.new()
	n.add_child(slider)
	slider.position = Vector3(0, 1.755, RISER)
	_st._box(Vector3(0.034, 0.046, 0.034), Vector3.ZERO, white, slider, 0.006)
	_st._box(Vector3(0.018, 0.026, 0.026), Vector3(0, 0, 0.024), white, slider, 0.003)
	_st._cylinder(0.006, 0.010, Vector3(0.020, 0, 0), dark, slider, -1.0, 12).rotation.z = PI * 0.5
	_st._mesh(Shapes.turned([[0.012, 0.0], [0.0145, 0.0015], [0.0145, 0.013], [0.012, 0.016], [0.0, 0.017]], 10, true), white, Vector3(0.022, 0, 0), slider).rotation.z = -PI * 0.5
	var hand := Node3D.new()
	slider.add_child(hand)
	hand.position = Vector3(0, 0.0, 0.046)
	hand.rotation.x = 0.36
	_st._mesh(Shapes.turned([[0.0125, -0.019], [0.0165, -0.018], [0.0195, 0.016], [0.0180, 0.018], [0.0145, 0.018]], 20), white, Vector3.ZERO, hand)
	# The hand shower: a handle that thickens upwards, and a round head set at an angle.
	_st._mesh(Shapes.turned([[0.0, -0.082], [0.0085, -0.082], [0.0105, -0.080], [0.0105, -0.064], [0.0085, -0.062]], 6, true), chrome, Vector3.ZERO, hand)
	_st._mesh(Shapes.turned([[0.0085, -0.063], [0.0095, -0.058], [0.0110, -0.030], [0.0135, 0.018], [0.0150, 0.060], [0.0150, 0.090], [0.0140, 0.112]], 20), white, Vector3.ZERO, hand)
	_st._mesh(Shapes.turned([[0.0148, 0.018], [0.0160, 0.020], [0.0160, 0.026], [0.0148, 0.028]], 20), chrome, Vector3.ZERO, hand)
	_st._mesh(Shapes.tube([Vector3(0, 0.104, 0), Vector3(0, 0.125, 0.0005), Vector3(0, 0.146, 0.006), Vector3(0, 0.158, 0.018)], 0.0142, 3, 16), white, Vector3.ZERO, hand)
	var head := Node3D.new()
	hand.add_child(head)
	head.position = Vector3(0, 0.158, 0.036)
	head.rotation.x = 0.28
	_st._mesh(Shapes.turned([[0.0, -0.031], [0.014, -0.030], [0.026, -0.025], [0.035, -0.015], [0.0395, -0.004]], 26), white, Vector3.ZERO, head).rotation.x = PI * 0.5
	_st._mesh(Shapes.turned([[0.0395, -0.0045], [0.0415, -0.003], [0.0415, 0.003], [0.0395, 0.0050], [0.0365, 0.0050], [0.0355, 0.0020]], 26), chrome, Vector3.ZERO, head).rotation.x = PI * 0.5
	_st._mesh(Shapes.turned([[0.0360, 0.0020], [0.0, 0.0040]], 22), white, Vector3.ZERO, head).rotation.x = PI * 0.5
	var holes: Array[Transform3D] = []
	for ring: Array in [[1, 0.0], [6, 0.0095], [12, 0.0190], [18, 0.0285]]:
		for i: int in ring[0]:
			var a: float = i * TAU / ring[0]
			holes.append(Transform3D(Basis.IDENTITY, Vector3(cos(a) * ring[1], sin(a) * ring[1], 0.0045 - ring[1] / 0.0360 * 0.0020)))
	_st._mesh(_repeat(Shapes.disc(0.0020, Rect2(0, 0, 1, 1), 6), holes), dark, Vector3.ZERO, head)
	# The hose hangs in a loop from the mixer, and comes up past its right end.
	var into := slider.transform * hand.transform
	var hose := [Vector3(0, Y - 0.044, Z), Vector3(0.002, Y - 0.12, Z), Vector3(0.018, 0.72, Z + 0.004), Vector3(0.075, 0.545, Z + 0.014), Vector3(0.150, 0.60, Z + 0.024), Vector3(0.196, 0.80, Z + 0.032), Vector3(0.196, 1.10, Z + 0.036), Vector3(0.140, 1.36, Z + 0.032),
		Vector3(0.050, 1.53, Z + 0.012), into * Vector3(0.004, -0.135, 0), into * Vector3(0, -0.080, 0)]
	_st._mesh(_ribbed(hose, 0.0074, 0.013), chrome, Vector3.ZERO, n)


## Turns a print round if it faces the X axis instead of away from it.
static func _outward(print: Array) -> Array:
	var verts: PackedVector3Array = print[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = print[Mesh.ARRAY_NORMAL]
	if normals[0].dot(Vector3(0, verts[0].y, verts[0].z)) > 0.0:
		return print
	var uvs: PackedVector2Array = print[Mesh.ARRAY_TEX_UV]
	var order := PackedInt32Array()
	for i in range(0, verts.size(), 3):
		order.append_array(PackedInt32Array([i, i + 2, i + 1]))
	for i in normals.size():
		normals[i] = -normals[i]
	print[Mesh.ARRAY_NORMAL] = normals
	print[Mesh.ARRAY_TEX_UV] = uvs
	print[Mesh.ARRAY_INDEX] = order
	return print


## A metal hose through the points: rounded ribs, one every `pitch`, with a groove between them.
static func _ribbed(points: Array, r: float, pitch: float) -> Array:
	var curve := Curve3D.new()
	for i in points.size():
		var hold: Vector3 = (points[mini(i + 1, points.size() - 1)] - points[maxi(i - 1, 0)]) / 6.0
		curve.add_point(points[i], -hold, hold)
	var count := int(curve.get_baked_length() / pitch)
	const SIDES := 6
	var st := Shapes._begin()
	var x := Vector3.RIGHT
	var last: Array = []
	for i in count * 2 + 1:
		var at := i * 0.5 / count * curve.get_baked_length()
		var dir := (curve.sample_baked(at + 0.004, true) - curve.sample_baked(at - 0.004, true)).normalized()
		x = (x - dir * x.dot(dir)).normalized()
		var y := dir.cross(x)
		var ring := []
		for s in SIDES:
			ring.append((x * cos(s * TAU / SIDES) + y * sin(s * TAU / SIDES)))
		var now := [curve.sample_baked(at, true), ring, r if i % 2 else r * 0.80, dir]
		if last:
			# Shaded as if the ribs were round, though they are only a ridge.
			var lean := 0.9 if i % 2 else -0.9
			for s in SIDES:
				var t := (s + 1) % SIDES
				var a: Vector3 = last[1][s]
				var b: Vector3 = last[1][t]
				var c: Vector3 = ring[t]
				var d: Vector3 = ring[s]
				var first: float = lean if i % 2 else 0.0
				var second: float = 0.0 if i % 2 else lean
				Shapes._quad(st, last[0] + a * last[2], last[0] + b * last[2], now[0] + c * now[2], now[0] + d * now[2],
					(a - last[3] * first).normalized(), (b - last[3] * first).normalized(), (c - dir * second).normalized(), (d - dir * second).normalized())
		last = now
	return st.commit_to_arrays()


## A basket of wire in the corner, with shampoo and a soap. `n` is in the corner, at its floor,
## with one wall along X and the other along Z.
func _build_basket(n: Node3D, prints: Material) -> void:
	var chrome := _st._mat(Color("a4a6a6"), 0.2)
	const R := 0.205
	const IN := 0.012  # from the walls to the wire
	for y in [0.0, 0.055]:
		var hoop := [Vector3(IN, y, IN), Vector3(IN + 0.001, y, IN)]
		for i in 15:
			var a := i / 14.0 * PI * 0.5
			hoop.append(Vector3(IN + cos(a) * R, y, IN + sin(a) * R))
		hoop.append_array([Vector3(IN, y, IN + 0.001), Vector3(IN, y, IN)])
		_st._mesh(Shapes.tube(hoop, 0.0026, 1, 6), chrome, Vector3.ZERO, n)
	for i in 8:
		var x := IN + (i + 1) * 0.0225
		_st._rod(Vector3(x, 0, IN), Vector3(x, 0, IN + sqrt(R * R - pow(x - IN, 2.0))), 0.0018, chrome, n)
	for a: float in [0.0, 0.25, 0.5, 0.75, 1.0]:
		var foot := Vector3(IN + cos(a * PI * 0.5) * R, 0, IN + sin(a * PI * 0.5) * R)
		_st._rod(foot, foot + Vector3(0, 0.055, 0), 0.0022, chrome, n)
	# A lug on each wall, with a screw through it.
	for turn in [0.0, PI * 0.5]:
		var lug := Node3D.new()
		n.add_child(lug)
		lug.position = Vector3(0.10, 0.055, 0) if turn == 0.0 else Vector3(0, 0.055, 0.10)
		lug.rotation.y = turn
		_st._box(Vector3(0.022, 0.034, 0.010), Vector3(0, -0.006, 0.005), chrome, lug, 0.003)
		_st._mesh(Shapes.turned([[0.0045, 0.0], [0.0036, 0.0016], [0.0, 0.0022]], 10), chrome, Vector3(0, -0.013, 0.010), lug).rotation.x = PI * 0.5
	# The shampoo: a flat bottle with round sides.
	var bottle := Node3D.new()
	n.add_child(bottle)
	bottle.position = Vector3(0.070, 0.0022, 0.112)
	bottle.rotation.y = 0.62
	var skin := _st._mat(Color("5d7a4e"), 0.3)
	var shape := [[0.030, 0.024, 0.0119, 0.150], [0.032, 0.025, 0.0124, 0.146], [0.040, 0.030, 0.0149, 0.142], [0.054, 0.034, 0.0169, 0.134], [0.061, 0.036, 0.0179, 0.123], [0.062, 0.036, 0.0179, 0.112], [0.062, 0.036, 0.0179, 0.006], [0.060, 0.034, 0.0169, 0.001], [0.056, 0.030, 0.0149, 0.0]]
	_st._mesh(Shapes.loft(shape, false, false, true), skin, Vector3.ZERO, bottle).rotation.x = -PI * 0.5
	_st._mesh(Shapes.turned([[0.0135, 0.150], [0.0145, 0.1515], [0.0140, 0.176], [0.0125, 0.179], [0.0, 0.1795]], 18), _st._mat(Color("d5d3c6"), 0.4), Vector3.ZERO, bottle)
	var wrap := func(x: float, _y: float) -> float:
		return sqrt(maxf(0.0, 0.018 * 0.018 - pow(maxf(absf(x) * 0.0235 - 0.013, 0.0), 2.0))) + 0.0006
	_st._mesh(Shapes.sheet(Vector2(0.047, 0.084), _st._portion(SHAMPOO, SHOWER_SHEET), wrap, 10), prints, Vector3(0, 0.062, 0), bottle)
	# The soap, worn hollow.
	var worn := func(v: Vector3) -> Vector3: return Vector3(v.x, v.y, v.z - 0.004 * exp(-(v.x * v.x + v.y * v.y) * 1800.0))
	var soap := _st._mesh(Shapes.cushion(Vector2(0.074, 0.046), 0.018, [[0.010, 0.022], [0.005, 0.0205], [0.001, 0.016], [0.0, 0.011], [0.002, 0.005], [0.008, 0.001]], worn), _st._mat(Color("b98d78"), 0.4), Vector3(0.140, 0.002, 0.058), n)
	soap.rotation = Vector3(-PI * 0.5, 0.45, 0)


## A tufted mat with a woven border, a little askew, with a corner that has curled up.
func _build_mat(at: Vector3) -> void:
	var cotton := _st._mat(Color("a3937a"))
	var mat := Node3D.new()
	_st._here.add_child(mat)
	mat.position = at
	mat.rotation.y = 0.07
	var size := Vector2(0.62, 0.42)
	var curl := func(p: Vector2) -> float:
		return 0.030 * pow(clampf(1.0 - p.distance_to(Vector2(-0.31, 0.21)) / 0.17, 0.0, 1.0), 1.6)
	# Under the tufts it is lower, so that it never shows between them. Lying flat, Y of the shape is away from you, towards the tray.
	var lie := func(v: Vector3) -> Vector3: return Vector3(v.x, v.y, v.z + curl.call(Vector2(v.x, -v.y)))
	_st._mesh(Shapes.cushion(size, 0.045, [[0.15, 0.002], [0.10, 0.002], [0.055, 0.002], [0.042, 0.0055], [0.010, 0.0055], [0.004, 0.0065], [0.001, 0.0050], [0.0, 0.0030], [0.002, 0.0005]], lie), cotton, Vector3.ZERO, mat).rotation.x = -PI * 0.5
	var dice := RandomNumberGenerator.new()
	dice.seed = 5
	var half := size * 0.5 - Vector2(0.040, 0.040)
	var cells := Vector2i(44, 28)
	var rows: Array[PackedVector3Array] = []
	for j in cells.y + 1:
		var row := PackedVector3Array()
		var y := (j * 2.0 / cells.y - 1.0) * half.y
		# Rounded corners.
		var deep := maxf(absf(y) - half.y + 0.03, 0.0)
		var reach := half.x - 0.03 + sqrt(0.03 * 0.03 - deep * deep)
		for i in cells.x + 1:
			var x := (i * 2.0 / cells.x - 1.0) * reach
			var rim := i == 0 or j == 0 or i == cells.x or j == cells.y
			# Cords of tufts, lying side by side.
			var p := Vector2(x, y)
			var high := 0.004
			if not rim:
				p += Vector2(dice.randf_range(-1, 1), dice.randf_range(-1, 1)) * 0.0022
				high = (0.0190 if i % 2 else 0.0160) if j % 2 else 0.0095
				high += dice.randf_range(-1, 1) * 0.0013
			row.append(Vector3(p.x, high + curl.call(p), p.y))
		rows.append(row)
	var field := Shapes.grid(rows, 0.9)
	var colors := PackedColorArray()
	for v: Vector3 in field[Mesh.ARRAY_VERTEX]:
		# Darker down between the tufts.
		var high: float = v.y - curl.call(Vector2(v.x, v.z))
		colors.append(Color("7d7060").lerp(Color("c0b091"), smoothstep(0.006, 0.020, high)))
	field[Mesh.ARRAY_COLOR] = colors
	_st._mesh(field, _st._mat(Color.WHITE), Vector3.ZERO, mat)


## A washing machine, with a round door.
func _build_washer() -> void:
	var r: Rect2 = FloorPlan.ROOMS.bathroom
	var chrome := _st._mat(Color("a4a6a6"), 0.2)
	var white := _st._mat(Color("d5d3c6"), 0.4)
	var n := _st._on_wall(Vector3(r.position.x, 0, 8.57), PI * 0.5)
	_st._box(Vector3(0.595, 0.84, 0.58), Vector3(0, 0.43, 0.30), white, n, 0.010)
	_st._box(Vector3(0.56, 0.09, 0.004), Vector3(0, 0.785, 0.591), _st._mat(Color("b9bbb2"), 0.4), n, 0.001)
	_st._box(Vector3(0.17, 0.055, 0.006), Vector3(-0.18, 0.785, 0.594), white, n, 0.002)
	for x in [0.10, 0.20]:
		_st._cylinder(0.024, 0.020, Vector3(x, 0.785, 0.602), chrome, n, -1.0, 18).rotation.x = PI * 0.5
	_st._mesh(Shapes.lathe([[0.175, 0.0], [0.172, 0.018], [0.140, 0.024], [0.132, 0.010], [0.0, 0.016]], 32), chrome, Vector3(0, 0.45, 0.590), n).rotation.x = PI * 0.5
	_st._mesh(Shapes.lathe([[0.130, 0.0], [0.09, 0.012], [0.0, 0.016]], 28), _st._mat(Color("20282c"), 0.15), Vector3(0, 0.45, 0.602), n).rotation.x = PI * 0.5
	_st._shadow(Vector2(0.76, 0.76), Vector3(r.position.x + 0.31, 0.003 - Station.TOP, 8.57))
