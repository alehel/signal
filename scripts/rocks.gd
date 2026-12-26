class_name Rocks
extends RefCounted
## The stones on the heath and in the river, and the stumps of what was cut for the view. Where they are is in wilds.gd.
##
## The ice left the ones on the heath: blocks with worn edges, some split into slabs along their
## layers, half sunk into the ground and covered with lichen. The river has rounded the others.

enum { BLOCK, WEATHERED, SLAB, COBBLE }

## Half of their size, how far their sides tilt, how many corners are knocked off, how close to the
## middle, and how sharp the edges are: 4 is a cobble, and above 11 they turn jagged.
const KINDS := {
	BLOCK: [Vector3(1.0, 0.62, 0.74), 0.25, 5, Vector2(0.60, 0.78), 9.0],
	WEATHERED: [Vector3(1.0, 0.72, 0.80), 0.30, 7, Vector2(0.58, 0.74), 6.0],
	SLAB: [Vector3(1.0, 0.34, 0.70), 0.13, 5, Vector2(0.66, 0.85), 11.0],
	COBBLE: [Vector3(1.0, 0.60, 0.78), 0.25, 3, Vector2(0.62, 0.75), 4.0]}
## The shapes there are, each as [kind, how many pieces along an edge, and what makes it differ from the others].
const SMALL := [[COBBLE, 2, 1], [WEATHERED, 2, 2]]
const MIDDLE := [[BLOCK, 3, 3], [WEATHERED, 3, 4], [SLAB, 3, 5]]
const LARGE := [[BLOCK, 6, 6], [WEATHERED, 6, 7], [SLAB, 6, 8]]
const RIVER := [[COBBLE, 3, 9], [COBBLE, 3, 10]]

const STUMPS := 2          ## One that was sawn not long ago, and one that has rotted.
const STUMP_SIDES := 14

## What both looks below know: the place on the thing in metres, which way it faces, a number of its
## own, how high the ground or the water is on it, and whether it is in the river.
const KNOWS := "uniform sampler2D grain : filter_linear_mipmap, repeat_enable;
varying vec3 spot;
varying vec3 face;
varying float own;
varying vec2 line;"
const AT_VERTEX := "spot = mat3(MODEL_MATRIX) * VERTEX;
	face = normalize(mat3(MODEL_MATRIX) * NORMAL);
	own = fract(dot(MODEL_MATRIX[3].xz, vec2(0.37, 0.71)));
	line = INSTANCE_CUSTOM.zw;"

const LOOK := "vec3 w = pow(abs(normalize(face)), vec3(6.0));
	w /= w.x + w.y + w.z;
	vec3 s = spot * 1.3 + own * 7.0;
	vec3 a = texture(grain, s.zy).rgb * w.x + texture(grain, s.xz).rgb * w.y + texture(grain, s.xy).rgb * w.z;
	float crust = texture(grain, s.xz * 0.45 + s.y * 0.3).b * 0.65 + a.b * 0.35;
	float h = spot.y - line.x;
	float river = line.y;
	vec3 c = mix(vec3(0.075, 0.078, 0.082), vec3(0.200, 0.200, 0.192), a.r) * (0.8 + 0.5 * own);
	c *= 1.0 - 0.25 * step(0.6, own) * smoothstep(0.2, 0.9, sin(spot.y * 95.0 + spot.x * 22.0 + a.g * 5.0));  // layers
	// Lichen where the sky is: pale crusts, and the yellow-green kind with a black rim.
	float open_ = smoothstep(-0.3, 0.5, face.y) * mix(1.0, smoothstep(0.12, 0.30, h), river);
	c = mix(c, vec3(0.31, 0.32, 0.29), 0.75 * open_ * smoothstep(0.53, 0.62, crust));
	float colony = open_ * smoothstep(0.50, 0.40, crust);
	c = mix(c, vec3(0.015), 0.8 * colony * smoothstep(0.62, 0.68, a.g));
	c = mix(c, vec3(0.19, 0.21, 0.065), 0.9 * colony * smoothstep(0.68, 0.73, a.g));
	// Moss on top of some, and around the foot.
	float moss = max(smoothstep(0.70, 0.90, face.y + (a.r - 0.5) * 0.7) * step(0.45, fract(own * 7.3)), smoothstep(0.10, 0.0, h - a.b * 0.10));
	c = mix(c, vec3(0.040, 0.055, 0.020) * (0.6 + a.r), moss * (1.0 - river));
	// Dark at the ground, or wet up to a little above the water.
	c *= mix(mix(0.35, 1.0, smoothstep(0.0, 0.12, h)), mix(0.45, 1.0, smoothstep(0.03, 0.08, h + (a.r - 0.5) * 0.05)), river);
	ALBEDO *= c;
	float bump = (a.r + a.g) * 0.006;
	vec3 px = dFdx(VERTEX);
	vec3 py = dFdy(VERTEX);
	vec3 r1 = cross(py, NORMAL);
	vec3 r2 = cross(NORMAL, px);
	float d = dot(px, r1);
	NORMAL = normalize(abs(d) * NORMAL - sign(d) * (dFdx(bump) * r1 + dFdy(bump) * r2));"

## The colours of a stump are in its mesh. This adds the fibres and the moss.
const STUMP_LOOK := "float fibre = texture(grain, vec2((spot.x - spot.z) * 3.1 + own, spot.y * 0.5 + own)).r;
	float patchy = texture(grain, spot.xz * 1.7 + spot.y + own).b;
	ALBEDO *= 0.45 + 1.1 * fibre;
	float moss = max(smoothstep(0.3, 0.9, face.y), smoothstep(0.12, 0.02, spot.y)) * smoothstep(0.40, 0.55, patchy) * step(0.4, own);
	ALBEDO = mix(ALBEDO, vec3(0.040, 0.055, 0.020) * (0.6 + fibre), moss);
	ALBEDO *= mix(0.4, 1.0, smoothstep(0.0, 0.10, spot.y));"


## How high the top of a kind of stone is above its middle, for a length of 1 to each side.
static func height(kind: int) -> float:
	return KINDS[kind][0].y


## A stone: a ball, pushed out in every direction as far as the planes around it let it. Where two of
## them meet it is rounded, and each point has the exact normal.
static func stone(shape: Array) -> ArrayMesh:
	var how: Array = KINDS[shape[0]]
	var pieces: int = shape[1]
	var half: Vector3 = how[0]
	var tilt: float = how[1]
	var worn: float = how[4]
	var dice := RandomNumberGenerator.new()
	dice.seed = shape[2]
	var cuts: Array[Vector3] = []
	for axis in 3:
		for side: float in [-1.0, 1.0]:
			var v := Vector3(dice.randf_range(-tilt, tilt), dice.randf_range(-tilt, tilt), dice.randf_range(-tilt, tilt))
			v[axis] += side
			cuts.append(v.normalized() / (half[axis] * dice.randf_range(0.88, 1.08)))
	for i: int in how[2]:
		var v := Vector3(dice.randfn(), dice.randfn() * 0.8, dice.randfn()).normalized()
		cuts.append(v / (v.abs().dot(half) * dice.randf_range(how[3].x, how[3].y)))
	var s := Wilds.Sprout.new()
	var add := func(way: Vector3) -> void:
		way = way.normalized()
		var sum := 0.0
		for c in cuts:
			sum += pow(maxf(c.dot(way), 0.0), worn)
		var at := way * pow(sum, -1.0 / worn)
		var out := Vector3.ZERO
		for c in cuts:
			out += c * pow(maxf(c.dot(at), 0.0), worn - 1.0)
		s.point(at, out, Color.WHITE)
	# The ball is made of the twenty triangles of an icosahedron.
	var ring := func(low: int, i: int) -> Vector3:
		var a := (i + low * 0.5) * TAU / 5.0
		return Vector3(cos(a) * 0.8944, 0.4472 - 0.8944 * low, sin(a) * 0.8944)
	for i in 5:
		for f: Array in [[Vector3.UP, ring.call(0, i), ring.call(0, i + 1)], [ring.call(0, i), ring.call(1, i), ring.call(0, i + 1)],
				[ring.call(0, i + 1), ring.call(1, i), ring.call(1, i + 1)], [Vector3.DOWN, ring.call(1, i + 1), ring.call(1, i)]]:
			var a: Vector3 = f[0]
			var u: Vector3 = (f[1] - a) / pieces
			var v: Vector3 = (f[2] - a) / pieces
			for x in pieces:
				for y in pieces - x:
					for c: Vector2i in [Vector2i(x, y), Vector2i(x + 1, y), Vector2i(x, y + 1)]:
						add.call(a + u * c.x + v * c.y)
					if x + y < pieces - 1:
						for c: Vector2i in [Vector2i(x + 1, y), Vector2i(x + 1, y + 1), Vector2i(x, y + 1)]:
							add.call(a + u * c.x + v * c.y)
	return s.commit()


## A stump, in metres: wide at the foot, where the roots begin, and grey by now. The second one has
## rotted: its rim is uneven, and its middle has sunk.
static func stump(which: int) -> ArrayMesh:
	var is_rotten := which == 1
	var dice := RandomNumberGenerator.new()
	dice.seed = 40 + which
	var rim: Array[float] = []
	for i in STUMP_SIDES:
		rim.append(0.17 + 0.035 * sin(i * TAU / STUMP_SIDES + 1.0) + dice.randf_range(-0.02, 0.025) if is_rotten else 0.20 + 0.011 * cos(i * TAU / STUMP_SIDES))
	var bark := Color("4a4541")
	var wood := Color("726d66")
	var at := func(ring: int, i: int) -> Vector3:
		i %= STUMP_SIDES
		var a := i * TAU / STUMP_SIDES
		var up: float = [-0.05, 0.02, 0.06, 0.12, 1.0][ring]
		var y := rim[i] if ring == 4 else minf(up, rim[i] - 0.01)
		var foot := smoothstep(0.13, -0.02, y)
		var r := lerpf(0.09, 0.15, foot * foot) * (1.0 + (0.18 * cos(3.0 * a + which) + 0.10 * cos(7.0 * a)) * foot + 0.04 * cos(5.0 * a))
		return Vector3(cos(a) * r, y, sin(a) * r)
	var s := Wilds.Sprout.new()
	for ring in 4:
		for i in STUMP_SIDES:
			var q := [at.call(ring, i), at.call(ring + 1, i), at.call(ring + 1, i + 1), at.call(ring, i + 1)]
			var a := Vector3(q[0].x, 0.02, q[0].z)
			var b := Vector3(q[3].x, 0.02, q[3].z)
			s.quad(q, [a, a, b, b], [bark, bark, bark, bark])
	for i in STUMP_SIDES:  # the top, with cracks from the middle
		var tone := wood.darkened(0.55 if i % 5 == 0 else dice.randf() * 0.2)
		s.point(Vector3(0.01, 0.09 if is_rotten else 0.20, 0), Vector3.UP, wood.darkened(0.6 if is_rotten else 0.25))
		s.point(at.call(4, i), Vector3.UP, tone)
		s.point(at.call(4, i + 1), Vector3.UP, tone)
	return s.commit()
