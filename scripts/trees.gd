class_name Trees
extends RefCounted
## What the trees in wilds.gd look like: birches that have dropped nearly all their leaves,
## the bushes between them, and spruce. All are one metre high here, and their root is at the origin.
##
## A birch is worked out once, as a skeleton: stems, limbs that fork, and where the sprays of fine twigs
## sit. Those near a road are modelled from it, and the pictures of those further away are drawn from
## it too, so that you can't see where one becomes the other.
##
## The second texture coordinate says how a point moves in the wind; see loose().

const Sprout := Wilds.Sprout

## How each birch grows: stems, limbs on each, and how far up its crown begins.
const BIRCHES: Array[Array] = [[1, 15, 0.33], [1, 13, 0.20], [2, 9, 0.34], [4, 6, 0.28]]
const BUSHES := 3          ## Shapes of bush, whose kinds come after those.
const SPRUCES := {true: 3, false: 2}  ## Shapes of spruce near you, and further away.
const REACH := 0.34        ## The longest limb. One that long moves the most in the wind.

const SPRAYS := 4          ## Pictures of twigs. Only the last has leaves on it.
const SPRAY_SHEET := Vector2i(1024, 256)
const PICTURES := 8        ## Pictures of a whole birch.
const PICTURE_SHEET := Vector2i(2560, 512)
const PICTURE_WIDE := 0.625  ## How wide one is, for its height.
const PICTURE_FILL := 0.85 ## How much of its height the stem takes: the twigs reach higher.
const BOUGHS := 4          ## Pictures of a spruce bough: seen from above, and below them what hangs from it.
const BOUGH_SHEET := Vector2i(1024, 512)

const BARK := Color("aca59c")
const TWIG := Color("8a7672")
const LEAF := Color("a8803c")

## Birch bark: pale where the stem is thick and dark brown where it is thin, with lenticels across it. Black
## lichen grows on it, but only above where the snow lies in winter. The foot is dark and cracked, and
## less light comes from the sides, so that the stem looks round.
const BARK_LOOK := "vec3 big = texture(grain, vec2((spot.x * 0.8 + spot.z * 0.6) * 3.1, spot.y * 0.9) + own).rgb;
	float dash = texture(grain, vec2((spot.x * 0.8 + spot.z * 0.6) * 1.6, spot.y * 7.0) + own).g;
	vec3 bark = mix(vec3(0.115, 0.080, 0.066), vec3(0.36, 0.33, 0.295), smoothstep(0.010, 0.028, thick));
	bark *= 0.75 + 0.5 * big.r;
	bark *= 1.0 - 0.55 * smoothstep(0.62, 0.78, dash);
	float lichen = smoothstep(0.54, 0.64, big.b + (dash - 0.5) * 0.20) * smoothstep(-0.15, 0.25, spot.y - 0.5 - 0.5 * own + (big.r - 0.5) * 0.6);
	bark = mix(bark, vec3(0.040, 0.032, 0.026), lichen * 0.85);
	float old = smoothstep(0.05, 0.95, spot.y / (0.6 + 0.8 * own) + (big.r - 0.5) * 0.9 + (dash - 0.5) * 0.5);
	bark = mix(vec3(0.060, 0.050, 0.043) * (0.6 + 0.8 * big.g), bark, mix(1.0, old, smoothstep(0.012, 0.03, thick)));
	bark *= mix(0.35, 1.0, smoothstep(0.0, 0.18, spot.y));
	float facing = abs(dot(normalize(outwards), normalize(VERTEX)));
	bark *= mix(1.0, 0.42 + 0.68 * smoothstep(0.0, 0.8, facing), smoothstep(0.008, 0.02, thick));
	ALBEDO *= bark;"
const BARK_VERTEX := "outwards = mat3(VIEW_MATRIX) * mat3(MODEL_MATRIX) * NORMAL;
	spot = mat3(MODEL_MATRIX) * VERTEX;
	thick = UV.y * length(MODEL_MATRIX[0].xyz);
	own = fract(dot(MODEL_MATRIX[3].xz, vec2(0.37, 0.71)));"
const BARK_KNOWS := "uniform sampler2D grain : filter_linear_mipmap, repeat_enable;
varying vec3 spot;  // from the foot of the tree, in metres
varying float thick;
varying vec3 outwards;
varying float own;"

## A spray seen from its edge is only a line. It fades out before that.
const SPRAY_LOOK := "vec3 flat_ = normalize(cross(dFdx(VERTEX), dFdy(VERTEX)));
	ALPHA *= smoothstep(0.08, 0.30, abs(dot(flat_, normalize(VERTEX))));"

## Needles are there or not, with nothing in between, so that they can hide each other in any order. Far
## away the gaps between them would grow, as the picture blurs.
const NEEDLE_LOOK := "vec4 c = texture(tex, UV);
	vec2 px = fwidth(UV) * vec2(textureSize(tex, 0));
	ALPHA = c.a * (1.0 + 0.25 * max(0.0, log2(max(px.x, px.y))));
	ALPHA_SCISSOR_THRESHOLD = 0.4;
	ALBEDO *= pow(c.rgb / max(c.a, 0.04), vec3(2.2));"


## A tree in the making. Everything is in metres for a tree of one metre.
class Skeleton:
	var stems: Array[Array] = []   ## Each is rings: [place, thickness].
	var limbs: Array[Array] = []   ## [from, to, thickness there, and there, which limb, how far out on it, and at its end]
	var sprays: Array[Array] = []  ## [from, direction, length, which limb, how far out, whether it has leaves]


static func kinds() -> int:
	return BIRCHES.size() + BUSHES


static func is_bush(kind: int) -> bool:
	return kind >= BIRCHES.size()


## How a point moves in the wind: along with limb number `limb`, and the more the further `out` on it.
static func loose(limb: int, out: float) -> float:
	return limb + 0.9 * clampf(out / REACH, 0.0, 1.0)


static func skeleton(kind: int) -> Skeleton:
	var dice := RandomNumberGenerator.new()
	dice.seed = 60 + kind
	return _bush(dice) if is_bush(kind) else _birch(BIRCHES[kind], dice)


static func _birch(how: Array, dice: RandomNumberGenerator) -> Skeleton:
	var made := Skeleton.new()
	var stems: int = how[0]
	var first := dice.randf() * TAU
	for s in stems:
		var way := first + s * TAU / stems + dice.randf_range(-0.4, 0.4)
		var out := Vector3(cos(way), 0, sin(way))
		var foot := out * (0.0 if stems == 1 else dice.randf_range(0.020, 0.045))
		var sweep := 0.06 if stems == 1 else dice.randf_range(0.10, 0.19)
		var tall := 1.0 if s == 0 else dice.randf_range(0.65, 0.92)
		# It is never quite straight: it grows a little to one side, and then to another.
		var bends: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
		for i in 9:
			bends.append(bends[-1] * 0.85 + Vector3.RIGHT.rotated(Vector3.UP, dice.randf() * TAU) * dice.randf_range(0.010, 0.028))
		var stem := func(k: float) -> Vector3:
			var part := clampf(k, 0.0, 0.999) * 10.0
			var bend := bends[int(part)].lerp(bends[int(part) + 1], fposmod(part, 1.0))
			return (foot + out * sweep * (1.0 - exp(-3.0 * maxf(k, 0.0))) + bend + Vector3.UP * k) * tall
		var thick := dice.randf_range(0.0105, 0.0135) * (1.0 if s == 0 else dice.randf_range(0.55, 0.85))
		var rings := []
		for k: float in [-0.02, 0.003, 0.012, 0.03, 0.06, 0.12, 0.2, 0.32, 0.45, 0.6, 0.78, 0.96] if s == 0 else [-0.02, 0.003, 0.02, 0.05, 0.12, 0.32, 0.45, 0.78, 0.96]:
			rings.append([stem.call(k), (thick * pow(1.0 - k, 0.85) if k > 0.0 else thick) * (1.0 + 1.0 * exp(-maxf(k, 0.0) / 0.016)) + 0.0006])
		made.stems.append(rings)

		var turn := dice.randf() * TAU
		for i: int in how[1]:
			turn += 2.4 + dice.randf_range(-0.5, 0.5)
			var k := lerpf(how[2], 0.92, (i + dice.randf()) / how[1])
			var side := Vector3(cos(turn), 0, sin(turn))
			if stems > 1 and side.dot(out) < -0.3 and dice.randf() < 0.6:
				side = side.bounce(out)  # away from the other stems
			var axis := Vector3.UP.cross(side)
			var long := (0.30 * pow(1.0 - k, 0.7) + 0.04) * dice.randf_range(0.65, 1.25) * tall
			var d := Vector3.UP.rotated(axis, deg_to_rad(70.0 - 42.0 * k + dice.randf_range(-10.0, 10.0)))
			var p: Vector3 = stem.call(k)
			var r := (0.0050 * (1.0 - k) + 0.0015) * tall
			var drop := -0.35 if k < 0.45 else 0.1  # only the twigs low down hang
			var limb := made.limbs.size() + 1
			var gone := 0.0
			for j in 3:
				if j == 1:
					d = d.rotated(axis, dice.randf_range(0.2, 0.45) * (1.0 - k))  # it arches out,
				elif j == 2:
					d = d.rotated(axis, -dice.randf_range(0.1, 0.45))  # and its tip rises
				d = d.rotated(Vector3.UP, dice.randf_range(-0.25, 0.25))
				var n := p + d * long / 3.0
				made.limbs.append([p, n, r, r * 0.65, limb, gone, gone + long / 3.0])
				gone += long / 3.0
				p = n
				r *= 0.65
				if j < (2 if stems == 1 else 1):
					var s_ := 1.0 if (i + j) % 2 else -1.0
					var e := (d.rotated(Vector3.UP, s_ * dice.randf_range(0.5, 0.9)) + Vector3.UP * 0.3).normalized()
					var m := p + e * long * 0.3
					made.limbs.append([p, m, r * 0.8, r * 0.5, limb, gone, gone + long * 0.3])
					made.sprays.append([m, (e + Vector3.UP * drop).normalized(), dice.randf_range(0.13, 0.18) * tall, limb, gone + long * 0.3, dice.randf() < 0.12])
					made.sprays.append([p, (d.rotated(Vector3.UP, -s_ * 0.8) + Vector3.UP * 0.4).normalized(), dice.randf_range(0.11, 0.15) * tall, limb, gone, false])
			made.sprays.append([p, (d + Vector3.UP * drop).normalized(), dice.randf_range(0.13, 0.18) * tall, limb, gone, dice.randf() < 0.12])
		# The top of the stem has twigs of its own.
		for k: float in [0.80, 0.87, 0.94]:
			turn += 2.4
			made.sprays.append([stem.call(k), Vector3(cos(turn) * 0.6, 1, sin(turn) * 0.6).normalized(), 0.13 * tall, 0, 0.0, false])
	return made


## Willow and dwarf birch: many thin stems from one root, that spread and then rise.
static func _bush(dice: RandomNumberGenerator) -> Skeleton:
	var made := Skeleton.new()
	var stems := dice.randi_range(7, 9)
	for i in stems:
		var way := (i + dice.randf_range(-0.3, 0.3)) * TAU / stems
		var side := Vector3(cos(way), 0, sin(way))
		var axis := Vector3.UP.cross(side)
		var steep := deg_to_rad(dice.randf_range(12.0, 52.0))
		var long := dice.randf_range(0.6, 0.95)
		var from := side * 0.03 - Vector3(0, 0.03, 0)
		var d := Vector3.UP.rotated(axis, steep)
		var knee := from + d * long * 0.5
		d = d.rotated(axis, -steep * dice.randf_range(0.2, 0.6)).rotated(Vector3.UP, dice.randf_range(-0.4, 0.4))
		var tip := knee + d * long * 0.35
		made.limbs.append([from, knee, 0.009, 0.006, i + 1, 0.0, 0.17])
		made.limbs.append([knee, tip, 0.006, 0.003, i + 1, 0.17, 0.26])
		var aside := d.rotated(Vector3.UP, dice.randf_range(0.5, 0.9) * (1.0 if i % 2 else -1.0))
		made.sprays.append([knee, aside, dice.randf_range(0.28, 0.36), i + 1, 0.17, false])
		made.sprays.append([knee.lerp(tip, 0.6), d.rotated(axis, dice.randf_range(-0.5, 0.5)), dice.randf_range(0.26, 0.34), i + 1, 0.22, false])
		made.sprays.append([tip, d, dice.randf_range(0.24, 0.32), i + 1, 0.26, false])
	return made


# --- the models ---

## The stems and limbs. How thick they are is in UV.y, for the bark. That of a bush is brown even
## where a birch would be white.
static func wood(bones: Skeleton) -> ArrayMesh:
	var s := Sprout.new()
	for i in bones.stems.size():
		_stem(s, bones.stems[i], 9 if i == 0 else 7, i * 1.7)
	for limb in bones.limbs:
		_limb(s, limb, 1.0 if bones.stems else 0.3)
	return s.commit()


static func _stem(s: Sprout, rings: Array, sides: int, turn: float) -> void:
	var rim := func(ring: Array, i: int) -> Vector3:
		var a := i * TAU / sides
		# The roots begin as ridges at the foot.
		var ridge := 1.0 + 0.42 * exp(-maxf(ring[0].y, 0.0) / 0.016) * cos(3.0 * a + turn)
		return Vector3(cos(a), 0, sin(a)) * ring[1] * ridge
	for j in rings.size() - 1:
		for i in sides:
			var corners := []
			var outs := []
			for at: Array in [[j, i], [j + 1, i], [j + 1, i + 1], [j, i + 1]]:
				var out: Vector3 = rim.call(rings[at[0]], at[1])
				corners.append(rings[at[0]][0] + out)
				outs.append(out)
			for n: int in [0, 1, 2, 0, 2, 3]:
				s.point(corners[n], outs[n], Color.WHITE, Vector2(0, rings[j + int(n in [1, 2])][1]))


static func _limb(s: Sprout, limb: Array, pale: float) -> void:
	var d: Vector3 = (limb[1] - limb[0]).normalized()
	var u := d.cross(Vector3.UP if absf(d.y) < 0.9 else Vector3.RIGHT).normalized()
	var v := u.cross(d)
	for i in 3:
		var p := u * cos(i * TAU / 3.0) + v * sin(i * TAU / 3.0)
		var q := u * cos((i + 1) * TAU / 3.0) + v * sin((i + 1) * TAU / 3.0)
		for n: Array in [[0, p], [1, p], [1, q], [0, p], [1, q], [0, q]]:
			var end: int = n[0]
			s.loose = loose(limb[4], limb[5 + end])
			s.point(limb[end] + n[1] * limb[2 + end], n[1], Color.WHITE, Vector2(0, limb[2 + end] * pale))


## The fine twigs, as pictures.
static func crown(bones: Skeleton, bush: bool) -> ArrayMesh:
	var s := Sprout.new()
	var dice := RandomNumberGenerator.new()
	dice.seed = 5 + bones.sprays.size()
	var middle := Vector3(0, 0.25 if bush else 0.6, 0)
	for spray in bones.sprays:
		var from: Vector3 = spray[0]
		var up: Vector3 = spray[1]
		var long: float = spray[2]
		var across := up.cross(Vector3.UP if absf(up.y) < 0.95 else Vector3.RIGHT).normalized().rotated(up, dice.randf_range(-1.2, 1.2)) * long * 0.35
		var cell := SPRAYS - 1 if spray[5] else dice.randi() % (SPRAYS - 1)
		var cut := Rect2((cell + 0.15) / SPRAYS, 0, 0.7 / SPRAYS, 1)
		var corners := [from - across, from - across + up * long, from + across + up * long, from + across]
		var uv := [Vector2(cut.position.x, 1), cut.position, Vector2(cut.end.x, 0), Vector2(cut.end.x, 1)]
		for i: int in [0, 1, 2, 0, 2, 3]:
			var corner: Vector3 = corners[i]
			# Darker in the middle of the crown, where less light gets.
			var open := smoothstep(0.03, 0.34, Vector2(corner.x, corner.z).length()) * 0.6 + corner.y * 0.4
			s.loose = loose(spray[3], spray[4] + (long if i in [1, 2] else 0.0))
			s.point(corner, corner - middle + Vector3(0, 0.08, 0), Color.WHITE.darkened(0.45 * (1.0 - open)), uv[i])
	return s.commit()


## A spruce: whorls of boughs that rise near the top, lie level in the middle, and hang at the foot with
## their tips turned up. Between the whorls there are smaller ones. Near you each bough is bent.
static func spruce(shape: int, is_near: bool) -> ArrayMesh:
	var s := Sprout.new()
	var dice := RandomNumberGenerator.new()
	dice.seed = 90 + shape
	var bark := Color(0.55, 0.46, 0.42)
	s.stem([[Vector3(0, -0.02, 0), 0.012, bark.darkened(0.4)], [Vector3(0, 0.5, 0), 0.006, bark.darkened(0.5)], [Vector3(0, 0.97, 0), 0.0015, bark]], 5 if is_near else 3)
	var whorls := 15 if is_near else 11
	var most := 6 if is_near else 5
	var limb := 1
	for j in whorls:
		var k := j / (whorls - 1.0)
		var high := lerpf(0.05, 0.94, pow(k, 0.9))
		var turn := dice.randf() * TAU
		var small := (3 if is_near else 1) if j < whorls - 1 else 0
		for i in most + small:
			if dice.randf() < 0.07 and k < 0.9:
				continue  # broken off
			var between := i >= most
			var way := turn + (i + dice.randf_range(-0.2, 0.2)) * TAU / (small if between else most)
			var at := k + (dice.randf_range(0.3, 0.7) / whorls if between else 0.0)
			var long := (0.25 * pow(maxf(0.0, 1.0 - at), 0.62) + 0.030) * dice.randf_range(0.80, 1.18) * (0.62 if between else 1.0)
			var rise := deg_to_rad(lerpf(-20.0, 52.0, smoothstep(0.0, 1.0, at)) + dice.randfn(0.0, 6.0))
			var root := Vector3(0, high + (dice.randf_range(0.3, 0.7) * 0.9 / whorls if between else 0.0), 0)
			_bough(s, root, Vector3(cos(way), 0, sin(way)), long, rise, deg_to_rad(lerpf(28.0, 8.0, k)), dice.randi() % BOUGHS, 2 if is_near and not between else 1, limb, 1.0 - dice.randf() * 0.25)
			limb += 1
	# The shoot at the top.
	for i in 2:
		var out := Vector3.RIGHT.rotated(Vector3.UP, i * PI * 0.5 + shape)
		var wide := out * 0.016
		var tip := Vector3(0, 1.0, 0)
		var from := Vector3(0, 0.915, 0)
		s.quad([from - wide, tip - wide, tip + wide, from + wide], [Vector3.UP - out, Vector3.UP - out, Vector3.UP + out, Vector3.UP + out],
			[Color(0.7, 0.7, 0.7), Color.WHITE, Color.WHITE, Color(0.7, 0.7, 0.7)], Rect2(0.10 / BOUGHS, 0.0, 0.8 / BOUGHS, 0.5))
	return s.commit()


## One bough: a roof of twigs to both sides, and a curtain of those that hang from it. `curl` is how far it
## turns up towards the tip.
static func _bough(s: Sprout, root: Vector3, out: Vector3, long: float, rise: float, curl: float, cell: int, parts: int, limb: int, light: float) -> void:
	var side := out.cross(Vector3.UP)
	var drop := Vector3.DOWN * long * 0.32
	var n := out + Vector3.UP * 0.6
	var at := root
	for i in parts:
		var a := rise + curl * (float(i) / maxf(1.0, parts - 1.0) if parts > 1 else 0.5)
		var to := at + (out * cos(a) + Vector3.UP * sin(a)) * long / parts
		var up := 0.5 * (parts - 1 - i) / parts
		var high := 0.5 / parts
		# Less light gets in to the stem.
		var low := Color.WHITE.darkened(0.45 * (1.0 - float(i) / parts) + 1.0 - light)
		var top := Color.WHITE.darkened(0.45 * (1.0 - float(i + 1) / parts) + 1.0 - light)
		var near := loose(limb, long * i / parts)
		var far := loose(limb, long * (i + 1) / parts)
		var moves := [near, far, far, near]
		for w: float in [-1.0, 1.0]:
			var edge := side * w * long * 0.36 + Vector3.DOWN * long * 0.16
			s.quad([at, to, to + edge, at + edge], [n, n, n + side * w * 0.6, n + side * w * 0.6], [low, top, top, low],
				Rect2((cell + 0.5) / BOUGHS, up, 0.5 / BOUGHS * w, high), moves)
		s.quad([at, to, to + drop, at + drop], [n, n, n, n], [low, top, top.darkened(0.2), low.darkened(0.2)], Rect2(float(cell) / BOUGHS, 0.5 + up, 1.0 / BOUGHS, high), moves)
		at = to


# --- the pictures ---

## Twigs that grow from the middle of the lower edge of each.
static func draw_sprays(c: Control) -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = 17
	var w := c.size.x / SPRAYS
	for i in SPRAYS:
		_draw_spray(c, Vector2((i + 0.5) * w, c.size.y), Vector2.UP, c.size.y * 0.90, dice, 1.0, 2, 4 if i == SPRAYS - 1 else 0)


## A twig that turns a little at each bud, with others to either side by turns.
static func _draw_spray(c: Control, from: Vector2, way: Vector2, long: float, dice: RandomNumberGenerator, thick: float, orders: int, leaves := 0) -> void:
	const NODES := 9
	var last := from
	var turn := 1.0 if dice.randf() < 0.5 else -1.0
	for i in NODES:
		turn = -turn
		way = way.rotated(turn * dice.randf_range(0.08, 0.22))
		var part := (i + 1.0) / NODES
		var at := last + way * long / NODES
		c.draw_line(last, at, TWIG.darkened(dice.randf() * 0.25), lerpf(2.4, 1.3, part) * thick, true)
		last = at
		if orders > 0 and i < NODES - 1:
			var side := way.rotated(-turn * dice.randf_range(0.5, 0.9))
			_draw_spray(c, at, side, long * 0.46 * (1.0 - 0.55 * part) * dice.randf_range(0.75, 1.2), dice, thick * 0.78, orders - 1)
			if leaves > 0 and i % 2:
				leaves -= 1
				var foot := at + side * long * dice.randf_range(0.1, 0.25)
				var oval := PackedVector2Array()
				var lean := dice.randf_range(-0.5, 0.5)
				for n in 10:
					oval.append(foot + (Vector2(0, 5.5) + Vector2(cos(n * TAU / 10.0) * 3.6, sin(n * TAU / 10.0) * 5.5)).rotated(lean))
				c.draw_colored_polygon(oval, LEAF.darkened(dice.randf() * 0.5))


## Whole birches, for those far away.
static func draw_birches(c: Control) -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = 41
	var w := c.size.x / PICTURES
	for i in PICTURES:
		var turn := dice.randf() * TAU
		var bones := skeleton(i % BIRCHES.size())
		var foot := Vector2((i + 0.5) * w, c.size.y)
		var flat := func(at: Vector3) -> Vector2:
			var turned := at.rotated(Vector3.UP, turn)
			return foot + Vector2(turned.x, -turned.y) * c.size.y * PICTURE_FILL
		for spray in bones.sprays:
			var from: Vector2 = flat.call(spray[0])
			var tip: Vector2 = flat.call(spray[0] + spray[1] * spray[2])
			_draw_spray(c, from, (tip - from).normalized(), maxf(12.0, from.distance_to(tip)), dice, 0.62, 1)
		for limb in bones.limbs:
			c.draw_line(flat.call(limb[0]), flat.call(limb[1]), TWIG.darkened(0.2), maxf(1.4, limb[2] * 2.0 * c.size.y), true)
		for rings: Array in bones.stems:
			for k in rings.size() - 1:
				var a: Vector2 = flat.call(rings[k][0])
				var b: Vector2 = flat.call(rings[k + 1][0])
				for n in 6:
					var part := (n + 0.5) / 6.0
					var thick: float = lerpf(rings[k][1], rings[k + 1][1], part)
					var tone := TWIG.darkened(0.25).lerp(BARK, smoothstep(0.002, 0.0065, thick))
					var high := (foot.y - a.lerp(b, part).y) / c.size.y
					tone = tone.darkened(0.75 * (1.0 - smoothstep(0.0, 0.05 + 0.10 * dice.randf(), high)))  # the foot
					var wide := maxf(1.6, thick * 2.0 * c.size.y)
					# Darker to the sides, so that it looks round.
					for layer: Array in [[1.0, 0.55], [0.72, 0.25], [0.42, 0.0]]:
						if layer[0] == 1.0 or wide > 3.0:
							c.draw_line(a.lerp(b, n / 6.0), a.lerp(b, (n + 1) / 6.0), tone.darkened(layer[1] if wide > 3.0 else 0.2), wide * layer[0], true)
					if high > 0.12 and dice.randf() < 0.6:  # patches of lichen, to one side or the other
						var patch := a.lerp(b, (n + dice.randf()) / 6.0) + Vector2(wide * dice.randf_range(-0.4, 0.4), 0)
						c.draw_line(patch, patch + Vector2(0, dice.randf_range(2.0, 7.0)), tone.darkened(0.65), wide * dice.randf_range(0.3, 0.6), true)


## Boughs of spruce, that grow from the lower edge. Above as they are seen from above, and below what
## hangs from them: from the left edge, towards the right.
static func draw_boughs(c: Control) -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = 23
	var w := c.size.x / BOUGHS
	var h := c.size.y * 0.5
	for i in BOUGHS:
		var foot := Vector2((i + 0.5) * w, h - 1.0)
		for side: float in [-1.0, 1.0]:
			for n in 13:
				var part := (n + dice.randf_range(0.1, 0.7)) / 13.0
				# Widest a third of the way out.
				var reach := w * 0.47 * minf(1.0, 0.45 + part * 1.9) * (1.0 - 0.82 * smoothstep(0.25, 1.0, part)) * dice.randf_range(0.75, 1.0)
				var way := Vector2(side, -dice.randf_range(0.55, 0.95)).normalized()
				var from := foot - Vector2(0, part * h * 0.90)
				_draw_shoot(c, from, from + way * reach, dice)
				if reach > 45.0:
					_draw_shoot(c, from + way * reach * 0.4, from + way * reach * 0.4 + way.rotated(-0.6 * side) * reach * 0.42, dice)
					_draw_shoot(c, from + way * reach * 0.5, from + way * reach * 0.5 + way.rotated(0.6 * side) * reach * 0.36, dice)
		_draw_shoot(c, foot, foot - Vector2(0, h * 0.95), dice)

		var left := i * w
		for n in 15:
			var part := (n + dice.randf_range(0.0, 1.0)) / 15.0
			var reach := w * lerpf(0.22, 0.95, pow(dice.randf(), 1.4)) * (1.0 - 0.85 * part * part)
			var from := Vector2(left + 2.0, c.size.y - part * h * 0.90 - 6.0)
			var way := Vector2(1.0, -dice.randf_range(0.05, 0.45)).normalized()
			_draw_shoot(c, from, from + way * reach, dice)
			if reach > 70.0:  # they fork as well
				_draw_shoot(c, from + way * reach * 0.45, from + way.rotated(-0.35) * reach * 0.8, dice)


## A brown twig with needles all along it.
static func _draw_shoot(c: Control, from: Vector2, to: Vector2, dice: RandomNumberGenerator) -> void:
	var way := (to - from).normalized()
	var needles := PackedVector2Array()
	var long := from.distance_to(to)
	for i in int(long / 1.8):
		var at := from + way * i * 1.8
		for side: float in [-1.0, 1.0]:
			needles.append(at)
			needles.append(at + way.rotated(side * dice.randf_range(0.6, 1.0)) * dice.randf_range(4.0, 6.5) * (1.0 - 0.5 * i * 1.8 / long))
	c.draw_line(from, to, Color(0.62, 0.52, 0.45), 2.2, true)
	if needles:
		c.draw_multiline(needles, Color.WHITE.darkened(dice.randf() * 0.3), 1.7, true)
