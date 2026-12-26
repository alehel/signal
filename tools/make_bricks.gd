extends SceneTree
## Makes the pictures of the brick outside: textures/bricks.webp, and textures/bricks_normal.webp for how
## the light falls on them. It is done ahead of time, since every pixel is worked out by itself.
##
##   godot --headless --path . --script tools/make_bricks.gd

const SIDE := 2048
const JOINT := 11.0        ## Millimetres, like all lengths here.
const ROUND := 5.0         ## The corners of a brick.
const DEEP := 5.0          ## How far the joints lie behind the bricks.
const MORTAR := Color("4b443b")
const TONES := [Color("49321f"), Color("432d1e"), Color("4d3624"), Color("3e2a1e"), Color("50372a")]
const FLASHED := Color("2c211c")  ## Where the fire of the kiln turned them nearly black.

var _soft: PackedByteArray   ## Seamless noise, coarse,
var _fine: PackedByteArray   ## and fine.
var _bricks := []
var _rows: Array[PackedFloat32Array] = []  ## Heights.
var _paint: Array[PackedByteArray] = []
var _bumps: Array[PackedByteArray] = []


func _initialize() -> void:
	_soft = _noise(0.012, 3, 5)
	_fine = _noise(0.16, 3, 9)
	var dice := RandomNumberGenerator.new()
	dice.seed = 71
	for i in Masonry.PICTURE.x * Masonry.PICTURE.y:
		var c: Color = TONES[dice.randi() % TONES.size()]
		c = c.lerp(TONES[0], 0.35) * dice.randf_range(0.93, 1.07)
		_bricks.append({"tone": c, "flash": dice.randf_range(0.3, 0.8) if dice.randf() < 0.16 else 0.0, "side": -1.0 if dice.randf() < 0.5 else 1.0,
			"lean": Vector2(dice.randf_range(-1, 1), dice.randf_range(-1, 1)) * 0.012, "out": dice.randf_range(-0.6, 0.6), "size": Vector2(dice.randf_range(-1.5, 1.0), dice.randf_range(-1.2, 0.8))})
	_rows.resize(SIDE)
	_paint.resize(SIDE)
	_bumps.resize(SIDE)
	for job: Callable in [_lay, _light]:
		WorkerThreadPool.wait_for_group_task_completion(WorkerThreadPool.add_group_task(job, SIDE))
	for made: Array in [["bricks", _paint], ["bricks_normal", _bumps]]:
		var all := PackedByteArray()
		for row: PackedByteArray in made[1]:
			all.append_array(row)
		Image.create_from_data(SIDE, SIDE, false, Image.FORMAT_RGB8, all).save_webp("res://textures/%s.webp" % made[0], true, 0.88)
	quit()


func _noise(frequency: float, octaves: int, number: int) -> PackedByteArray:
	var n := FastNoiseLite.new()
	n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	n.frequency = frequency
	n.fractal_octaves = octaves
	n.seed = number
	var img := n.get_seamless_image(SIDE, SIDE)
	img.convert(Image.FORMAT_L8)
	return img.get_data()


## One row of pixels: its colours and heights.
func _lay(y: int) -> void:
	var count := Masonry.PICTURE
	var brick := Masonry.BRICK * 1000.0
	var scale := Vector2(count) * brick / SIDE
	var heights := PackedFloat32Array()
	heights.resize(SIDE)
	var paint := PackedByteArray()
	paint.resize(SIDE * 3)
	var v := (y + 0.5) * scale.y
	var row := int(v / brick.y)
	for x in SIDE:
		var soft := _soft[y * SIDE + x] / 127.5 - 1.0
		var fine := _fine[y * SIDE + x] / 127.5 - 1.0
		var u := (x + 0.5) * scale.x - (brick.x * 0.5 if row % 2 else 0.0)
		var column := posmod(floori(u / brick.x), count.x)
		var b: Dictionary = _bricks[row * count.x + column]
		var at: Vector2 = Vector2(fposmod(u, brick.x), fposmod(v, brick.y)) - brick * 0.5
		var half: Vector2 = (brick - Vector2.ONE * JOINT + b.size) * 0.5
		var q: Vector2 = at.abs() - half + Vector2.ONE * ROUND
		var inside: float = ROUND - q.max(Vector2.ZERO).length() - minf(maxf(q.x, q.y), 0.0) + soft * 1.1 + fine * 0.9
		var is_brick := smoothstep(-0.8, 0.8, inside)
		# Wire-cut faces: rough, with fine drag marks along them.
		var drag := _fine[(y * 2 % SIDE) * SIDE + x / 7] / 127.5 - 1.0
		heights[x] = smoothstep(-1.0, 4.0, inside) * DEEP + is_brick * (b.out + b.lean.dot(at) + fine * 0.35 + drag * 0.30 + soft * 0.5) + (1.0 - is_brick) * fine * 0.7
		var c: Color = b.tone
		c = c.lerp(FLASHED, b.flash * smoothstep(-0.9, 0.7, at.x / half.x * b.side + soft))
		c *= 1.0 + fine * 0.13 + drag * 0.09 + soft * 0.10
		c *= lerpf(0.82, 1.0, smoothstep(0.0, 5.0, inside))
		var m := MORTAR * (1.0 + fine * 0.16 + soft * 0.12) * lerpf(0.62, 1.0, smoothstep(0.0, 5.0, -inside))
		c = m.lerp(c, is_brick)
		paint[x * 3] = clampi(roundi(c.r * 255.0), 0, 255)
		paint[x * 3 + 1] = clampi(roundi(c.g * 255.0), 0, 255)
		paint[x * 3 + 2] = clampi(roundi(c.b * 255.0), 0, 255)
	_rows[y] = heights
	_paint[y] = paint


## Which way a row of pixels faces.
func _light(y: int) -> void:
	var mm := Masonry.PICTURE.x * Masonry.BRICK.x * 1000.0 / SIDE
	var here := _rows[y]
	var above := _rows[posmod(y - 1, SIDE)]
	var below := _rows[(y + 1) % SIDE]
	var out := PackedByteArray()
	out.resize(SIDE * 3)
	for x in SIDE:
		var n := Vector3(here[posmod(x - 1, SIDE)] - here[(x + 1) % SIDE], below[x] - above[x], 2.0 * mm).normalized()
		for i in 3:
			out[x * 3 + i] = roundi((n[i] * 0.5 + 0.5) * 255.0)
	_bumps[y] = out
