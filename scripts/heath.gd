class_name Heath
extends RefCounted
## What the low plants in wilds.gd look like: grass that has faded, heather, crowberry, and juniper.
##
## They are drawn once, on a sheet, and stand on the ground as bent pieces of that, like the petals of
## a flower. From above you then see leaves as well, and not only the edges of them.

const SHEET := Vector2i(2048, 512)
const CELLS := 8           ## Next to each other on it, in two rows.
## The upper row: fine grass, moor grass, and a dead willowherb.
const FINE := 4
const MOOR := 3
const WILLOWHERB := 7
## The lower one: heather, crowberry, sprays of juniper, and something solid.
const HEATHER := 3
const CROWBERRY := 2
const SPRAY := 5
const SOLID := 7


static func draw(c: Control) -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = 19
	var w := c.size.x / CELLS
	var h := c.size.y / 2.0
	for i in FINE + MOOR:
		var is_fine := i < FINE
		for n in 105 if is_fine else 65:
			var lean := dice.randfn(0.0, 0.24)
			_draw_blade(c, Vector2((i + 0.5) * w + dice.randfn(0.0, 0.05) * w, h), lean, h * dice.randf_range(0.5, 0.92), signf(lean) * dice.randf_range(0.2, 1.3),
				1.35 if is_fine else 2.1, Color.WHITE.darkened(dice.randf() * 0.4).lerp(Color("d9b98a"), dice.randf() * 0.5), w * 0.36)
	for i in 3:
		_draw_willowherb(c, Vector2((WILLOWHERB + 0.35 + 0.15 * i) * w, h), h, dice)
	for i in HEATHER + CROWBERRY:
		var is_low := i >= HEATHER
		for n in 26 if is_low else 14:
			var lean := dice.randf_range(-0.8, 0.8)
			var from := Vector2((i + 0.5 + dice.randf_range(-0.2, 0.2)) * w, c.size.y)
			var to := from + Vector2.UP.rotated(lean) * h * dice.randf_range(0.5, 0.85) * cos(lean)
			to.x = clampf(to.x, (i + 0.08) * w, (i + 0.92) * w)
			Trees._draw_shoot(c, from, to, dice)
			for k: float in [0.4, 0.6, 0.8]:
				Trees._draw_shoot(c, from.lerp(to, k), from.lerp(to, k) + Vector2.UP.rotated(lean + dice.randf_range(-0.7, 0.7)) * h * 0.16, dice)
	for i: int in [SPRAY, SPRAY + 1]:
		var foot := Vector2((i + 0.5) * w, c.size.y)
		Trees._draw_shoot(c, foot, foot - Vector2(0, h * 0.9), dice)
		for n in 18:
			var from := foot - Vector2(0, h * n / 18.0 * 0.8)
			var way := Vector2(1.0 if n % 2 else -1.0, -dice.randf_range(0.8, 1.4)).normalized()
			Trees._draw_shoot(c, from, from + way * w * 0.42 * (1.0 - 0.6 * n / 18.0), dice)
	c.draw_rect(Rect2((SOLID + 0.3) * w, h * 1.3, w * 0.4, h * 0.4), Color.WHITE)


## A blade of grass that hangs over, dark at the foot. `half` is how far it may go to each side.
static func _draw_blade(c: Control, foot: Vector2, lean: float, long: float, droop: float, thick: float, tone: Color, half: float) -> void:
	var pts := PackedVector2Array()
	var tones := PackedColorArray()
	var at := foot
	var way := Vector2.UP.rotated(lean)
	for n in 7:
		pts.append(at)
		tones.append(tone.darkened(0.55 * pow(1.0 - n / 6.0, 2.0)))
		at += way * long / 6.0
		at.x = clampf(at.x, foot.x - half, foot.x + half)
		way = way.rotated(droop / 6.0)
	c.draw_polyline_colors(pts, tones, thick, true)


## A dead stalk, with leaves that have curled up and the empty seed pods.
static func _draw_willowherb(c: Control, foot: Vector2, h: float, dice: RandomNumberGenerator) -> void:
	var top := foot + Vector2(dice.randf_range(-14.0, 14.0), -h * dice.randf_range(0.75, 0.95))
	var brown := Color("a8815f").darkened(dice.randf() * 0.2)
	c.draw_line(foot, top, brown, 3.0, true)
	for n in 26:
		var k := lerpf(0.2, 0.98, n / 26.0)
		var from := foot.lerp(top, k)
		var side := 1.0 if n % 2 else -1.0
		var long := 17.0 * (1.1 - 0.6 * k)
		var tip := from + Vector2(side * long, (-0.8 if k > 0.7 else 0.5) * long)
		c.draw_polyline(PackedVector2Array([from, from + Vector2(side * long * 0.6, -long * 0.25), tip]), brown.lightened(dice.randf() * 0.25), 2.4, true)


static func _cut(cell: float, row: int, low := 0.0, top := 1.0) -> Rect2:
	return Rect2((cell + 0.04) / CELLS, row * 0.5 + 0.5 * (1.0 - top), 0.92 / CELLS, 0.5 * (top - low))


## A tuft of one metre: pieces of the sheet that lean outwards, with a bend at `knee`.
static func tuft(row: int, knee: Vector2, tip: Vector2, half: float) -> ArrayMesh:
	const PETALS := 4
	const PART := [0.0, 0.6, 1.0]
	const FREE := [0.0, 0.4, 0.9]
	var greys := [Color(0.58, 0.58, 0.58), Color(0.88, 0.85, 0.85), Color.WHITE]
	var dice := RandomNumberGenerator.new()
	dice.seed = 31 + row
	var s := Wilds.Sprout.new()
	for i in PETALS:
		var out := Vector3.RIGHT.rotated(Vector3.UP, (i + dice.randf_range(-0.3, 0.3)) * TAU / PETALS)
		var side := out.cross(Vector3.UP) * half
		var tall := dice.randf_range(0.8, 1.1)
		var at := [out * -0.05, out * knee.x + Vector3.UP * knee.y * tall, out * tip.x + Vector3.UP * tip.y * tall]
		var n := out * 0.3 + Vector3.UP
		for j in 2:
			s.quad([at[j] - side, at[j + 1] - side, at[j + 1] + side, at[j] + side], [n, n, n, n], [greys[j], greys[j + 1], greys[j + 1], greys[j]],
				_cut(0, row, PART[j], PART[j + 1]), [i + FREE[j], i + FREE[j + 1], i + FREE[j + 1], i + FREE[j]])
	return s.commit()


## The same from further away: two pieces that cross.
static func far_tuft(row: int) -> ArrayMesh:
	var s := Wilds.Sprout.new()
	for i in 2:
		var side := Vector3.RIGHT.rotated(Vector3.UP, i * PI * 0.5) * 0.5
		var n := Vector3.UP
		var low := Color(0.55, 0.55, 0.55)
		s.quad([-side, Vector3.UP - side, Vector3.UP + side, side], [n, n, n, n], [low, Color.WHITE, Color.WHITE, low], _cut(0, row), [0.0, i + 0.7, i + 0.7, 0.0])
	return s.commit()


## A low juniper: sprays that rise outwards and hang over, around something dark. It is one metre high
## and about as wide to each side.
static func juniper() -> ArrayMesh:
	const SPRAYS := 24
	var s := Wilds.Sprout.new()
	var dice := RandomNumberGenerator.new()
	dice.seed = 77
	for i in SPRAYS:
		var out := Vector3.RIGHT.rotated(Vector3.UP, i * 2.4)
		var k := sqrt((i + 0.5) / SPRAYS)
		var side := out.cross(Vector3.UP).rotated(out, dice.randf_range(-0.5, 0.5)) * dice.randf_range(0.16, 0.24)
		var top := lerpf(1.0, 0.40, k * k) * dice.randf_range(0.85, 1.1)
		var from := out * 0.18 * k
		var tip := out * lerpf(0.12, 0.56, k) + Vector3.UP * top * 0.92
		var knee := from.lerp(tip, 0.6) + Vector3.UP * top * 0.16
		var n := out * k + Vector3.UP * 0.7
		var tone := Color("c98f66") if i % 9 == 4 else Color.WHITE
		var tones := [tone * 0.4, tone * 0.8, tone]
		var at := [from, knee, tip]
		for j in 2:
			s.quad([at[j] - side, at[j + 1] - side, at[j + 1] + side, at[j] + side], [n, n, n, n], [tones[j], tones[j + 1], tones[j + 1], tones[j]],
				_cut(SPRAY + i % 2, 1, 0.55 * j, 0.55 + 0.45 * j), [i + 0.1 * j, i + 0.4 + 0.4 * j, i + 0.4 + 0.4 * j, i + 0.1 * j])
	var solid := Vector2((SOLID + 0.5) / CELLS, 0.75)
	var dark := Color(0.42, 0.45, 0.40)
	for i in 8:
		var a := Vector3.RIGHT.rotated(Vector3.UP, i * TAU / 8.0)
		var b := Vector3.RIGHT.rotated(Vector3.UP, (i + 1) * TAU / 8.0)
		var q := [a * 0.26, a * 0.24 + Vector3.UP * 0.32, b * 0.24 + Vector3.UP * 0.32, b * 0.26]
		for k: int in [0, 1, 2, 0, 2, 3]:
			s.point(q[k], a + Vector3.UP * 0.4, dark, solid)
		for p: Vector3 in [q[1], Vector3.UP * 0.52, q[2]]:
			s.point(p, a + Vector3.UP, dark, solid)
	return s.commit()
