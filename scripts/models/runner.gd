class_name Runner
extends RefCounted
## A woven cloth with a border at each end and knotted tassels, for the top of a chest. The second half
## is the first turned round, so one drawing does for both.

const CLOTH := Color("a3987c")  ## The bare cloth.
const SHEET := Vector2i(1120, 1440)  ## Pixels in the drawing of one half: 112 x 144 stitches of 10.

var _ws: Workshop


func _init(workshop: Workshop) -> void:
	_ws = workshop


func build(n: Node3D) -> void:
	const HALF := Vector2(0.210, 0.270)
	var woven := _ws._drawn(SHEET, _draw_sheet)
	var yarn := _ws._mat(CLOTH.darkened(0.04))
	for turn in 2:
		var half := Node3D.new()
		n.add_child(half)
		half.rotation.y = turn * PI
		var side := 1.0 - turn * 2.0
		# Flat under the radio, and not quite flat around it.
		var high := func(x: float, z: float) -> float:
			var u := x * side
			var v := z * side
			var loose := smoothstep(0.004, 0.055, maxf(absf(u) - 0.138, absf(v + 0.010) - 0.052))
			return 0.0023 + loose * (0.0012 + 0.0008 * sin(u * 47.0 + v * 26.0) + 0.0007 * sin(v * 61.0 - u * 19.0 + 1.0))
		var top := func(p: Vector2) -> Vector3:
			var x := (p.x - 1.0) * HALF.x
			var z := (p.y - 0.5) * HALF.y
			return Vector3(x, high.call(x, z), z)
		_ws._mesh(Shapes.printed(top, Vector2i(24, 32), Rect2(0, 0, 1, 1)), woven, Vector3.ZERO, half)
		# Its edges, down to the wood.
		var end := func(p: Vector2) -> Vector3:
			var v: Vector3 = top.call(Vector2(0, p.x))
			return Vector3(v.x - 0.0004 * p.y, v.y * (1.0 - p.y), v.z)
		_ws._mesh(Shapes.printed(end, Vector2i(32, 1), Rect2()), yarn, Vector3.ZERO, half)
		for s in [-1.0, 1.0]:
			var long := func(p: Vector2) -> Vector3:
				var v: Vector3 = top.call(Vector2(p.x if s > 0.0 else 1.0 - p.x, 0.5 + s * 0.5))
				return Vector3(v.x, v.y * (1.0 - p.y), v.z + s * 0.0004 * p.y)
			_ws._mesh(Shapes.printed(long, Vector2i(24, 1), Rect2()), yarn, Vector3.ZERO, half)
		# The tassels: the ends of the threads, knotted together and fallen as they like.
		for i in 36:
			var z := (i - 17.5) * 0.0075
			var knot := Vector3(-HALF.x - 0.0032, 0.0021, z + 0.0005 * sin(i * 5.1 + turn))
			_ws._rod(Vector3(-HALF.x + 0.0010, high.call(-HALF.x, z) - 0.0006, z), knot, 0.0011, yarn, half)
			_ws._ball(0.0019, knot, yarn, half, 8)
			var lean := 0.22 * sin(i * 2.3 + turn * 1.7)
			for k in 4:
				var out := lean + (k - 1.5) * 0.15 + 0.05 * sin(i * 3.7 + k * 2.1)
				var far := 0.0165 + 0.0020 * sin(i * 1.9 + k * 4.3)
				var tip := knot + Vector3(-cos(out) * far, -0.0014, sin(out) * far)
				var bend := knot.lerp(tip, 0.5) + Vector3(0, -0.0004, 0.0012 * sin(i * 4.1 + k * 1.3))
				_ws._mesh(Shapes.tube([knot, bend, tip], 0.0006, 2, 4), yarn, Vector3.ZERO, half)


## One half of it, with its end to the left: eight-petalled stars between rows of teeth.
static func _draw_sheet(c: Control) -> void:
	var red := Color("7a3b30")
	var green := Color("4a5a4a")
	var gold := Color("94753c")
	c.draw_rect(Rect2(Vector2.ZERO, c.size), CLOTH)
	var stitch := func(x: int, y: int, col: Color, wide := 1, tall := 1) -> void:
		c.draw_rect(Rect2(x * 10, y * 10, wide * 10, tall * 10), col)
	# Small diamonds in the cloth itself, hardly darker than the rest.
	var faint := CLOTH.darkened(0.13)
	for j in 18:
		for i in 9:
			var x := 45 + i * 8 + (j % 2) * 4
			for d: Vector2i in [Vector2i(0, -1), Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, 1)]:
				stitch.call(x + d.x, 4 + j * 8 + d.y, faint)
	# The border, from the end inwards.
	for stripe: Array in [[4, 2, red], [7, 1, gold], [38, 1, gold], [40, 2, red]]:
		stitch.call(stripe[0], 0, stripe[2], stripe[1], 144)
	for j in 144:
		var tooth := 1 + absi(j % 8 - 4)  # 1 to 5
		stitch.call(9, j, green, tooth - 1)
		stitch.call(37 - tooth + 1, j, green, tooth - 1)
	for star in 9:
		var mid := Vector2i(23, star * 16 + 8)
		var col := red if star % 2 == 0 else green
		for a in range(2, 8):
			for b in range(maxi(1, a - 4), mini(a - 1, 4) + 1):
				for sx in [-1, 1]:
					for sy in [-1, 1]:
						stitch.call(mid.x + sx * a, mid.y + sy * b, col)
						stitch.call(mid.x + sx * b, mid.y + sy * a, col)
		stitch.call(mid.x, mid.y, gold)
		# A cross between two stars; the one at the edge is cut by the hem.
		for d: Vector2i in [Vector2i(0, 0), Vector2i(0, -1), Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, 1)]:
			stitch.call(mid.x + d.x, mid.y + 8 + d.y, gold)
	# The hem along the sides, folded over and sewn down, and the last row at the end.
	for y in [0, 1410]:
		var seam := 32.0 if y == 0 else 1408.0
		c.draw_line(Vector2(0, seam), Vector2(1120, seam), Color(0.10, 0.07, 0.03, 0.30), 4.0)
		for i in 56:
			c.draw_line(Vector2(i * 20 + 4, seam - signf(seam - 700.0) * -7.0), Vector2(i * 20 + 14, seam - signf(seam - 700.0) * -7.0), CLOTH.lightened(0.25), 3.0)
	for i in 144:
		c.draw_line(Vector2(3, i * 10 + 1), Vector2(16, i * 10 + 8), CLOTH.darkened(0.28), 3.0)

	# The threads, over and under each other, each a little thicker or thinner than the next. It is kept
	# with the sheet, which is drawn after this returns.
	const CELL := 5
	const COUNT := 48
	var weave := Image.create(CELL * COUNT, CELL * COUNT, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1971
	var across := []
	var down := []
	for i in COUNT:
		across.append(rng.randf_range(-0.045, 0.045))
		down.append(rng.randf_range(-0.045, 0.045))
	for y in CELL * COUNT:
		for x in CELL * COUNT:
			var i := x / CELL
			var j := y / CELL
			var over := (i + j) % 2 == 0
			var k := absf(((y if over else x) % CELL) - 2.0) / 2.0  # 0 in the middle of the thread, 1 at its edge
			var light: float = 0.07 - 0.34 * k * k + (across[j] if over else down[i]) - (0.0 if over else 0.07)
			weave.set_pixel(x, y, Color(1.0, 0.92, 0.76, light) if light > 0.0 else Color(0.09, 0.06, 0.03, -light))
	var texture := ImageTexture.create_from_image(weave)
	c.set_meta("weave", texture)
	c.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	c.draw_texture_rect(texture, Rect2(Vector2.ZERO, c.size), true)
