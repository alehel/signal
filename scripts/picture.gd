class_name Picture
extends Control
## Pictures the signal sends, received line by line the way slow-scan images
## come in over radio: each new picture paints down over the last one.
##
## Everything is drawn on a 400×300 grid and scaled to fit the frame. A scene
## is steered by a few numbers in `params` (see the scene functions below),
## which the transmission can animate with tween_param().
##
## Scenes:
##   "home"   the signal's world, whole. damage 0..1 wrecks it.
##   "path"   a chain of star systems, from the signal's to yours.
##   "earth"  your world.
## In every scene, `front` 0..1 is how far "them" have swept across, left to right.

const W := 400.0
const H := 300.0
const BG := Color("030b0a")
const SUN := Color("ffe6a8")

var receiver: Receiver
## A place that keeps pulsing until cleared: "beacon", "world", "sun" or "".
var focus := ""
var params := {"damage": 0.0, "front": -0.3, "warn": 0.0, "target": 0.0}

var _old: _Layer
var _new: _Layer
var _fx: _Layer
var _scan := 1.0
var _scan_speed := 0.0
var _t := 0.0
var _marks: Array[Dictionary] = []
var _stars: Array[Vector3] = []
var _lights: Array[Vector3] = []     ## x, y (unit disc), threshold
var _cracks: Array[PackedVector2Array] = []
var _debris: Array[Vector3] = []     ## angle, speed, size
var _shards: Array[Vector3] = []     ## dx, y, size
var _land: Array[PackedVector2Array] = []
var _city: Array[Vector2] = []
var _cache := {}


class _Layer extends Control:
	var pic: Picture
	var scene := ""
	var fx := false

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var k := pic.size.x / W
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(k, k))
		if fx:
			pic.draw_fx(self)
		elif scene != "":
			pic.draw_scene(self, scene)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	modulate.a = 0.0
	visible = false
	var rng := RandomNumberGenerator.new()
	rng.seed = 1420
	for i in 140:
		_stars.append(Vector3(rng.randf() * W, rng.randf() * H, rng.randf()))
	for i in 54:
		var a := rng.randf() * TAU
		var d := sqrt(rng.randf()) * 0.9
		_lights.append(Vector3(cos(a) * d, sin(a) * d * 0.95, rng.randf() * 0.9 + 0.05))
	for i in 6:
		var a := rng.randf() * TAU
		var p := Vector2(cos(a), sin(a)) * rng.randf_range(0.0, 0.5)
		var dir := Vector2.from_angle(rng.randf() * TAU)
		var pl := PackedVector2Array([p])
		for j in 7:
			dir = dir.rotated(rng.randf_range(-0.9, 0.9))
			p += dir * rng.randf_range(0.08, 0.16)
			if p.length() > 0.98:
				p = p.normalized() * 0.98
			pl.append(p)
		_cracks.append(pl)
	for i in 22:
		_debris.append(Vector3(rng.randf() * TAU, rng.randf_range(0.4, 1.0), rng.randf_range(1.5, 4.0)))
	for i in 46:
		_shards.append(Vector3(rng.randf_range(-70.0, 26.0), rng.randf() * (H + 20.0) - 10.0, rng.randf_range(3.0, 8.0)))
	for blob in [[Vector2(-0.35, -0.3), 0.32], [Vector2(0.2, -0.45), 0.22], [Vector2(0.1, 0.25), 0.36],
			[Vector2(-0.5, 0.45), 0.2], [Vector2(0.62, 0.05), 0.18]]:
		var pl := PackedVector2Array()
		for j in 28:
			var a := j * TAU / 28.0
			var r: float = blob[1] * rng.randf_range(0.7, 1.25)
			pl.append(blob[0] + Vector2(cos(a), sin(a)) * r)
		_land.append(pl)
	for i in 40:
		var a := rng.randf_range(-0.2, 1.7)
		var d := sqrt(rng.randf()) * 0.9
		_city.append(Vector2(cos(a), sin(a)) * d)

	_old = _make_layer(false)
	_new = _make_layer(false)
	_fx = _make_layer(true)


func _make_layer(is_fx: bool) -> _Layer:
	var l := _Layer.new()
	l.pic = self
	l.fx = is_fx
	l.clip_contents = true
	add_child(l)
	return l


# --- what the transmission can ask for ---

## Starts receiving a picture. It paints down over whatever was there.
func receive(scene: String, sec := 3.2) -> void:
	_old.scene = _new.scene if visible else ""
	_new.scene = scene
	_scan = 0.0
	_scan_speed = 1.0 / sec
	visible = true
	create_tween().tween_property(self, "modulate:a", 1.0, 0.6)
	if receiver:
		receiver.status = "image"


func is_receiving() -> bool:
	return _scan < 1.0


func hide_picture(sec := 1.0) -> void:
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, sec)
	tw.tween_callback(func(): visible = false)


func tween_param(key: String, to: float, sec: float) -> void:
	create_tween().tween_method(func(v: float): params[key] = v, float(params.get(key, 0.0)), to, sec)


## Rings that draw the eye to a place in the picture: "beacon", "world", "sun".
func mark(at: String, c := Starfield.SEA) -> void:
	_marks.append({"p": _point(at), "t": 0.0, "c": c})


func _point(at: String) -> Vector2:
	match at:
		"beacon":
			return _path_pos(0) + Vector2(0, -12) if _new.scene == "path" else Vector2(86, 72)
		"sun":
			return _path_pos(5)
		"world":
			return Vector2(200, 165)
	return Vector2(W, H) * 0.5


# --- frame ---

func _process(delta: float) -> void:
	_t += delta
	var vp := get_viewport_rect().size
	var wide := vp.x > vp.y
	var h := vp.y * (0.4 if wide else 0.36)
	var w := h * W / H
	if w > vp.x - 40.0:
		w = vp.x - 40.0
		h = w * H / W
	size = Vector2(w, h)
	position = Vector2((vp.x - w) * 0.5, vp.y * (0.075 if wide else 0.09))
	if _scan < 1.0:
		_scan = minf(1.0, _scan + delta * _scan_speed)
		if receiver:
			receiver.image_progress = _scan
			if _scan >= 1.0:
				receiver.status = "locked"
	_old.size = size
	_new.size = Vector2(w, h * _scan)
	_fx.size = size
	for i in range(_marks.size() - 1, -1, -1):
		_marks[i].t += delta
		if _marks[i].t > 2.4:
			_marks.remove_at(i)
	queue_redraw()
	_old.queue_redraw()
	_new.queue_redraw()
	_fx.queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), BG)


## The scan line, marks and the frame, over everything.
func draw_fx(ci: CanvasItem) -> void:
	if _scan < 1.0:
		var y := _scan * H
		ci.draw_rect(Rect2(0, y - 1.0, W, 2.0), Color(Starfield.SEA, 0.55))
		ci.draw_rect(Rect2(0, y - 6.0, W, 6.0), Color(Starfield.SEA, 0.08))
		for i in 3:
			var ny := fposmod(y + 20.0 + i * 37.0 + sin(_t * 23.0 + i) * 9.0, H)
			ci.draw_rect(Rect2(0, ny, W, 1.0), Color(Starfield.SEA, 0.05))
	if focus != "":
		var ph := fmod(_t, 1.8) / 1.8
		var fp := _point(focus)
		var fr := 34.0 if focus == "world" else 10.0
		var rr := fr * (1.0 + 0.25 * ph) + (60.0 if focus == "world" else 0.0)
		ci.draw_arc(fp, rr, 0.0, TAU, 64, Color(Starfield.SEA, (1.0 - ph) * 0.8), 1.5, true)
	for m in _marks:
		var t: float = m.t
		for j in 2:
			var tt := t - j * 0.5
			if tt <= 0.0 or tt > 1.6:
				continue
			var p := tt / 1.6
			ci.draw_arc(m.p, 6.0 + 30.0 * (1.0 - pow(1.0 - p, 3.0)), 0.0, TAU, 40, Color(m.c, (1.0 - p) * 0.9), 1.5, true)
	var fc := Color("1d3832")
	ci.draw_rect(Rect2(0.5, 0.5, W - 1.0, H - 1.0), fc, false, 1.0)
	for cnr in [Vector2(6, 6), Vector2(W - 6, 6), Vector2(W - 6, H - 6), Vector2(6, H - 6)]:
		var d := Vector2(signf(W * 0.5 - cnr.x), signf(H * 0.5 - cnr.y)) * 10.0
		ci.draw_polyline(PackedVector2Array([cnr + Vector2(d.x, 0), cnr, cnr + Vector2(0, d.y)]), Color(Starfield.SEA, 0.35), 1.0)


# --- scenes ---

func draw_scene(ci: CanvasItem, scene: String) -> void:
	ci.draw_rect(Rect2(0, 0, W, H), BG)
	for s in _stars:
		ci.draw_rect(Rect2(s.x, s.y, 1.2, 1.2), Color(Token.INK, 0.15 + s.z * 0.45))
	var front: float = params.front
	match scene:
		"home":
			_draw_home(ci)
			_draw_swarm(ci, front)
			_draw_beacon(ci, Vector2(86, 72))
		"path":
			_draw_path(ci, front)
		"earth":
			_draw_earth(ci)
			_draw_swarm(ci, front)


func _circle(c: Vector2, r: float, n := 56) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in n:
		var a := i * TAU / n
		pts.append(c + Vector2(cos(a), sin(a)) * r)
	return pts


func _fill(ci: CanvasItem, polys: Array, c: Color) -> void:
	for p in polys:
		if p.size() >= 3:
			ci.draw_colored_polygon(p, c)


## The part of a disc that the light falls on, cached.
func _lit(c: Vector2, r: float, light: Vector2) -> Array:
	var key := "%s%s%s" % [c, r, light]
	if not _cache.has(key):
		_cache[key] = Geometry2D.intersect_polygons(_circle(c, r), _circle(c + light, r * 1.06))
	return _cache[key]


func _night(c: Vector2, r: float, light: Vector2) -> Array:
	var key := "n%s%s%s" % [c, r, light]
	if not _cache.has(key):
		_cache[key] = Geometry2D.clip_polygons(_circle(c, r), _circle(c + light, r * 1.06))
	return _cache[key]


## The signal's world: a ringed planet, its cities' lights, and a moon.
func _draw_home(ci: CanvasItem) -> void:
	var d: float = params.damage
	var c := Vector2(200, 165)
	var r := 84.0
	var light := Vector2(-36, -28)
	# Ring, back half.
	_ring(ci, c, d, true)
	ci.draw_colored_polygon(_circle(c, r), Color("174a44").lerp(Color("120807"), d))
	_fill(ci, _lit(c, r, light), Color("2b7f72").lerp(Color("3a1d18"), d * 0.85))
	# Bands of weather.
	for i in 3:
		var y := -0.45 + i * 0.4
		var hw := sqrt(maxf(0.0, 1.0 - y * y)) * r
		ci.draw_line(c + Vector2(-hw * 0.9, y * r), c + Vector2(hw * 0.9, y * r + 4.0), Color(Starfield.SEA, 0.12 * (1.0 - d)), 3.0)
	# Cities.
	for l in _lights:
		if l.z < d:
			continue
		var p := c + Vector2(l.x, l.y) * r
		var a := 0.9 if (p - (c + light)).length() > r else 0.45
		ci.draw_circle(p, 3.2, Color(Starfield.WARM, 0.15 * a))
		ci.draw_circle(p, 1.3, Color(Starfield.WARM, a))
	# Wounds.
	if d > 0.0:
		ci.draw_colored_polygon(_circle(c, r), Color(0, 0, 0, 0.35 * d))
		for pl in _cracks:
			var n := maxi(2, int(ceil(pl.size() * clampf(d * 1.4, 0.0, 1.0))))
			var pts := PackedVector2Array()
			for j in mini(n, pl.size()):
				pts.append(c + pl[j] * r)
			ci.draw_polyline(pts, Color(Token.THREAT, 0.25), 5.0, true)
			ci.draw_polyline(pts, Color(Token.THREAT, 0.9), 1.4, true)
		if d > 0.35:
			var k := (d - 0.35) / 0.65
			for b in _debris:
				var p := c + Vector2.from_angle(b.x) * (r + 4.0 + k * 70.0 * b.y)
				var s: float = b.z
				ci.draw_colored_polygon(PackedVector2Array([p + Vector2(-s, 0), p + Vector2(0, -s * 0.8), p + Vector2(s * 0.7, s * 0.6)]),
					Color("6b4a44", minf(1.0, k * 2.0)))
	_ring(ci, c, d, false)
	# Moon.
	var mc := Vector2(332, 62)
	ci.draw_circle(mc, 12.0, Color("1d3a36"))
	_fill(ci, _lit(mc, 12.0, Vector2(-5, -4)), Color("5f8c84").lerp(Color("4a3a36"), d))


func _ring(ci: CanvasItem, c: Vector2, d: float, back: bool) -> void:
	var rot := deg_to_rad(-12.0)
	var n := 64
	for i in n:
		var a0 := i * TAU / n
		var a1 := (i + 1) * TAU / n
		var is_back := sin((a0 + a1) * 0.5) < 0.0
		if is_back != back:
			continue
		# A damaged ring loses pieces.
		if fposmod(sin(i * 91.7) * 437.0, 1.0) < d * 0.8:
			continue
		var p0 := c + Vector2(cos(a0) * 150.0, sin(a0) * 30.0).rotated(rot)
		var p1 := c + Vector2(cos(a1) * 150.0, sin(a1) * 30.0).rotated(rot)
		ci.draw_line(p0, p1, Color(Starfield.SEA, (0.35 if back else 0.6) * (1.0 - d * 0.5)), 2.2, true)


## The signal itself: one small light, still calling.
func _draw_beacon(ci: CanvasItem, p: Vector2) -> void:
	var ph := fmod(_t, 2.2) / 2.2
	ci.draw_arc(p, 4.0 + ph * 22.0, 0.0, TAU, 32, Color(Starfield.SEA, (1.0 - ph) * 0.6), 1.2, true)
	ci.draw_circle(p, 7.0, Color(Starfield.SEA, 0.18))
	ci.draw_circle(p, 2.6, Starfield.SEA)


## Them: a tide of dark, its edge full of red teeth, moving left to right.
func _draw_swarm(ci: CanvasItem, front: float) -> void:
	var fx := front * (W + 80.0) - 40.0
	if fx < -8.0:
		return
	var edge := PackedVector2Array([Vector2(-20, -20)])
	var y := -20.0
	while y <= H + 20.0:
		edge.append(Vector2(fx + sin(y * 0.11 + _t * 1.6) * 7.0 + sin(y * 0.37) * 5.0, y))
		y += 10.0
	edge.append(Vector2(-20, H + 20.0))
	ci.draw_colored_polygon(edge, Color("070202", 0.78))
	var line := edge.slice(1, edge.size() - 1)
	ci.draw_polyline(line, Color(Token.THREAT, 0.18), 9.0, true)
	ci.draw_polyline(line, Color(Token.THREAT, 0.75), 1.4, true)
	for s in _shards:
		var p := Vector2(fx + s.x + sin(_t * 2.0 + s.y) * 3.0, s.y)
		if p.x < -10.0:
			continue
		var a := 0.9 if s.x > -12.0 else 0.35
		a *= 0.6 + 0.4 * sin(_t * 7.0 + s.y * 3.1)
		var z: float = s.z
		ci.draw_colored_polygon(PackedVector2Array([p + Vector2(z, 0), p + Vector2(-z * 0.6, -z * 0.5), p + Vector2(-z * 0.6, z * 0.5)]),
			Color(Token.THREAT, a))


func _path_pos(i: int) -> Vector2:
	return Vector2(44.0 + i * 62.0, 168.0 + sin(i * 1.1) * 34.0 - i * 6.0)


## A chain of star systems: the signal's on the left, yours on the right.
func _draw_path(ci: CanvasItem, front: float) -> void:
	var fx := front * (W + 80.0) - 40.0
	for i in 5:
		var a := _path_pos(i)
		var b := _path_pos(i + 1)
		var n := 9
		for j in n:
			var p := a.lerp(b, (j + 0.5) / n)
			ci.draw_circle(p, 0.9, Color(Token.INK, 0.35))
	var warn: float = params.warn
	if warn > 0.0:
		var src := _path_pos(0)
		for j in 3:
			var ph := fmod(_t * 0.45 + j / 3.0, 1.0)
			ci.draw_arc(src, 10.0 + ph * 360.0, -0.6, 0.6, 40, Color(Starfield.SEA, warn * (1.0 - ph) * 0.7), 1.5, true)
	for i in 6:
		var p := _path_pos(i)
		var gone := p.x < fx - 6.0
		var c := Token.INK
		if i == 0:
			c = Starfield.SEA
		elif i == 5:
			c = SUN
		if gone:
			ci.draw_circle(p, 3.0, Color(Token.THREAT, 0.25))
			continue
		ci.draw_circle(p, 10.0, Color(c, 0.1))
		ci.draw_circle(p, 3.4, c)
		if i == 5:
			# Your world, a small blue speck beside its star.
			var e := p + Vector2(12, 9)
			ci.draw_circle(e, 2.2, Color("4b9be0"))
	_draw_swarm(ci, front)
	# The signal's world is gone, but its beacon still shines over the ruin.
	_draw_beacon(ci, _path_pos(0) + Vector2(0, -12))
	var tg: float = params.target
	if tg > 0.0:
		var p := _path_pos(5)
		var ph := fmod(_t, 1.6) / 1.6
		ci.draw_arc(p, 14.0 + ph * 6.0, 0.0, TAU, 40, Color(Token.WARM, tg * (1.0 - ph * 0.6)), 1.4, true)


## Your world: oceans, land, cloud, city lights on the night side, a moon.
func _draw_earth(ci: CanvasItem) -> void:
	var c := Vector2(200, 165)
	var r := 90.0
	var light := Vector2(-40, -30)
	var disc := _circle(c, r)
	ci.draw_arc(c, r + 3.0, 0.0, TAU, 72, Color("7cc4ff", 0.22), 6.0, true)
	ci.draw_colored_polygon(disc, Color("1b4f86"))
	_fill(ci, _lit(c, r, light), Color("2f7fc8"))
	if not _cache.has("land"):
		var land := []
		for pl in _land:
			var pts := PackedVector2Array()
			for p in pl:
				pts.append(c + p * r)
			land.append_array(Geometry2D.intersect_polygons(pts, disc))
		_cache["land"] = land
	_fill(ci, _cache["land"], Color("4f9a5c"))
	for i in 4:
		var a0 := -2.4 + i * 0.9
		ci.draw_arc(c + Vector2(sin(i * 2.3) * 20.0, cos(i * 1.7) * 25.0), r * (0.45 + i * 0.12), a0, a0 + 0.9, 18,
			Color(1, 1, 1, 0.35), 2.5, true)
	_fill(ci, _night(c, r, light), Color(0.0, 0.02, 0.06, 0.66))
	for p in _city:
		var q := c + p * r
		if (q - (c + light)).length() < r * 1.06:
			continue
		ci.draw_circle(q, 2.4, Color(Starfield.WARM, 0.15))
		ci.draw_circle(q, 0.9, Color(Starfield.WARM, 0.9))
	var mc := Vector2(326, 70)
	ci.draw_circle(mc, 15.0, Color("3a4442"))
	_fill(ci, _lit(mc, 15.0, Vector2(-6, -5)), Color("b4bfbc"))
