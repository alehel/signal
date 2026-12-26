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

var _was := {}  ## `params` as they were when it was last drawn.
var _old: _Layer
var _new: _Layer
var _fx: Control
var _fx_busy := true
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


## One picture: the still part, redrawn only when it changes, under the part
## that is always moving.
class _Layer extends Control:
	var pic: Picture
	var scene := ""
	var still: Control
	var live: Control
	var kept := {}  ## The numbers it was last shown with, once it is the old picture. Empty for the new one.
	var _shown := []

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		clip_contents = true
		still = _sheet(func(ci: CanvasItem, brush: Brush): pic.draw_still(ci, brush, scene))
		live = _sheet(func(_ci: CanvasItem, brush: Brush): pic.draw_live(brush, scene))

	func _sheet(paint: Callable) -> Control:
		var c := Control.new()
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(c)
		c.draw.connect(func() -> void:
			if scene == "":
				return
			var k := pic.size.x / W
			c.draw_set_transform(Vector2.ZERO, 0.0, Vector2(k, k))
			var brush := Brush.new()
			var theirs := _mine()
			paint.call(c, brush)
			pic.params = theirs
			brush.draw(c))
		return c

	## Lets the picture draw with this layer's numbers. Returns the ones to put back afterwards.
	func _mine() -> Dictionary:
		var theirs := pic.params
		if not kept.is_empty():
			pic.params = kept
		return theirs

	func refresh() -> void:
		var theirs := _mine()
		var now := [scene, pic.size, pic.still_state(scene)]
		pic.params = theirs
		if now != _shown:
			_shown = now
			still.queue_redraw()
		live.queue_redraw()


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

	_old = _make_layer()
	_new = _make_layer()
	_fx = Control.new()
	_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fx.clip_contents = true
	add_child(_fx)
	_fx.draw.connect(_draw_fx)


func _make_layer() -> _Layer:
	var l := _Layer.new()
	l.pic = self
	add_child(l)
	return l


# --- what the transmission can ask for ---

## Starts receiving a picture. It paints down over whatever was there.
func receive(scene: String, sec := 3.2) -> void:
	# The old picture stays as it was while the new one comes in, whatever the numbers are set to for that.
	_old.scene = _new.scene if visible else ""
	_old.kept = _was.duplicate()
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
		"last":
			return _path_pos(4)
		"sun":
			return _path_pos(5)
		"world":
			return Vector2(200, 165)
	return Vector2(W, H) * 0.5


# --- frame ---

func _process(delta: float) -> void:
	_t += delta
	if not visible:
		return
	var vp := get_parent_area_size()
	var h := vp.y * 0.4
	var w := h * W / H
	if w > vp.x - 40.0:
		w = vp.x - 40.0
		h = w * H / W
	if size != Vector2(w, h):
		size = Vector2(w, h)
		_fx_busy = true
	position = Vector2((vp.x - w) * 0.5, vp.y * 0.075)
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
	# Once the new picture is all there, nothing of the old one shows.
	_old.visible = _scan < 1.0 and _old.scene != ""
	if _old.visible:
		_old.refresh()
	_new.refresh()
	_was = params.duplicate()
	# One more redraw after the last effect ends, to clear it away.
	var busy := _scan < 1.0 or focus != "" or not _marks.is_empty()
	if busy or _fx_busy:
		_fx.queue_redraw()
	_fx_busy = busy


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), BG)


## The scan line, marks and the frame, over everything.
func _draw_fx() -> void:
	var ci := _fx
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE * (size.x / W))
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

## What the still part of a scene depends on. It is redrawn when this changes.
func still_state(scene: String) -> Variant:
	match scene:
		"home":
			return params.damage
		"path":
			var gone := 0
			for i in 6:
				gone += int(_is_gone(i))
			return gone
		"earth":
			return _city.filter(_is_dark).size()
	return null


func draw_still(ci: CanvasItem, brush: Brush, scene: String) -> void:
	ci.draw_rect(Rect2(0, 0, W, H), BG)
	for s in _stars:
		ci.draw_rect(Rect2(s.x, s.y, 1.2, 1.2), Color(Token.INK, 0.15 + s.z * 0.45))
	match scene:
		"home":
			_draw_home(brush)
		"path":
			_draw_path(brush)
		"earth":
			_draw_earth(brush)


func draw_live(brush: Brush, scene: String) -> void:
	match scene:
		"home":
			_draw_swarm(brush)
			_draw_beacon(brush, Vector2(86, 72))
		"path":
			_draw_path_live(brush)
		"earth":
			_draw_swarm(brush)


func _circle(c: Vector2, r: float, n := 56) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in n:
		var a := i * TAU / n
		pts.append(c + Vector2(cos(a), sin(a)) * r)
	return pts


func _fill(brush: Brush, polys: Array, c: Color) -> void:
	for p in polys:
		if p.size() >= 3:
			brush.polygon(p, c)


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
func _draw_home(brush: Brush) -> void:
	var d: float = params.damage
	var c := Vector2(200, 165)
	var r := 84.0
	var light := Vector2(-36, -28)
	# Ring, back half.
	_ring(brush, c, d, true)
	brush.polygon(_circle(c, r), Color("174a44").lerp(Color("120807"), d))
	_fill(brush, _lit(c, r, light), Color("2b7f72").lerp(Color("3a1d18"), d * 0.85))
	# Bands of weather.
	for i in 3:
		var y := -0.45 + i * 0.4
		var hw := sqrt(maxf(0.0, 1.0 - y * y)) * r
		brush.polyline([c + Vector2(-hw * 0.9, y * r), c + Vector2(hw * 0.9, y * r + 4.0)], Color(Starfield.SEA, 0.12 * (1.0 - d)), 3.0)
	# Cities.
	for l in _lights:
		if l.z < d:
			continue
		var p := c + Vector2(l.x, l.y) * r
		var a := 0.9 if (p - (c + light)).length() > r else 0.45
		brush.circle(p, 3.2, Color(Starfield.WARM, 0.15 * a))
		brush.circle(p, 1.3, Color(Starfield.WARM, a))
	# Wounds.
	if d > 0.0:
		brush.polygon(_circle(c, r), Color(0, 0, 0, 0.35 * d))
		for pl in _cracks:
			var n := maxi(2, int(ceil(pl.size() * clampf(d * 1.4, 0.0, 1.0))))
			var pts := PackedVector2Array()
			for j in mini(n, pl.size()):
				pts.append(c + pl[j] * r)
			brush.polyline(pts, Color(Token.THREAT, 0.25), 5.0)
			brush.polyline(pts, Color(Token.THREAT, 0.9), 1.4)
		if d > 0.35:
			var k := (d - 0.35) / 0.65
			for b in _debris:
				var p := c + Vector2.from_angle(b.x) * (r + 4.0 + k * 70.0 * b.y)
				var s: float = b.z
				brush.triangle(p + Vector2(-s, 0), p + Vector2(0, -s * 0.8), p + Vector2(s * 0.7, s * 0.6),
					Color("6b4a44", minf(1.0, k * 2.0)))
	_ring(brush, c, d, false)
	# Moon.
	var mc := Vector2(332, 62)
	brush.circle(mc, 12.0, Color("1d3a36"))
	_fill(brush, _lit(mc, 12.0, Vector2(-5, -4)), Color("5f8c84").lerp(Color("4a3a36"), d))


func _ring(brush: Brush, c: Vector2, d: float, back: bool) -> void:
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
		brush.polyline([p0, p1], Color(Starfield.SEA, (0.35 if back else 0.6) * (1.0 - d * 0.5)), 2.2)


## The signal itself: one small light, still calling.
func _draw_beacon(brush: Brush, p: Vector2) -> void:
	var ph := fmod(_t, 2.2) / 2.2
	brush.arc(p, 4.0 + ph * 22.0, 0.0, TAU, 32, Color(Starfield.SEA, (1.0 - ph) * 0.6), 1.2)
	brush.circle(p, 7.0, Color(Starfield.SEA, 0.18))
	brush.circle(p, 2.6, Starfield.SEA)


## Them: a tide of dark, its edge full of red teeth, moving left to right.
func _draw_swarm(brush: Brush) -> void:
	var fx := _front_x()
	if fx < -8.0:
		return
	var line := PackedVector2Array()
	var y := -20.0
	while y <= H + 20.0:
		line.append(Vector2(fx + sin(y * 0.11 + _t * 1.6) * 7.0 + sin(y * 0.37) * 5.0, y))
		y += 10.0
	for i in line.size() - 1:
		var a := line[i]
		var b := line[i + 1]
		brush.quad(Vector2(-20, a.y), a, b, Vector2(-20, b.y), Color("070202", 0.78))
	brush.polyline(line, Color(Token.THREAT, 0.18), 9.0)
	brush.polyline(line, Color(Token.THREAT, 0.75), 1.4)
	for s in _shards:
		var p := Vector2(fx + s.x + sin(_t * 2.0 + s.y) * 3.0, s.y)
		if p.x < -10.0:
			continue
		var a := 0.9 if s.x > -12.0 else 0.35
		a *= 0.6 + 0.4 * sin(_t * 7.0 + s.y * 3.1)
		var z: float = s.z
		brush.triangle(p + Vector2(z, 0), p + Vector2(-z * 0.6, -z * 0.5), p + Vector2(-z * 0.6, z * 0.5),
			Color(Token.THREAT, a))


## Where the edge of "them" is now.
func _front_x() -> float:
	return float(params.front) * (W + 80.0) - 40.0


## Whether "them" have passed star system i of the path.
func _is_gone(i: int) -> bool:
	return _path_pos(i).x < _front_x() - 6.0


static func _path_pos(i: int) -> Vector2:
	return Vector2(44.0 + i * 62.0, 168.0 + sin(i * 1.1) * 34.0 - i * 6.0)


## A chain of star systems: the signal's on the left, yours on the right.
func _draw_path(brush: Brush) -> void:
	for i in 5:
		var a := _path_pos(i)
		var b := _path_pos(i + 1)
		var n := 9
		for j in n:
			var p := a.lerp(b, (j + 0.5) / n)
			brush.circle(p, 0.9, Color(Token.INK, 0.35))
	for i in 6:
		var p := _path_pos(i)
		var c := Token.INK
		if i == 0:
			c = Starfield.SEA
		elif i == 5:
			c = SUN
		if _is_gone(i):
			brush.circle(p, 3.0, Color(Token.THREAT, 0.25))
			continue
		brush.circle(p, 10.0, Color(c, 0.1))
		brush.circle(p, 3.4, c)
		if i == 5:
			# Your world, a small blue speck beside its star.
			var e := p + Vector2(12, 9)
			brush.circle(e, 2.2, Color("4b9be0"))


func _draw_path_live(brush: Brush) -> void:
	var warn: float = params.warn
	if warn > 0.0:
		var src := _path_pos(0)
		for j in 3:
			var ph := fmod(_t * 0.45 + j / 3.0, 1.0)
			brush.arc(src, 10.0 + ph * 360.0, -0.6, 0.6, 40, Color(Starfield.SEA, warn * (1.0 - ph) * 0.7), 1.5)
	_draw_swarm(brush)
	# The signal's world is gone, but its beacon still shines over the ruin.
	_draw_beacon(brush, _path_pos(0) + Vector2(0, -12))
	var tg: float = params.target
	if tg > 0.0:
		var p := _path_pos(5)
		var ph := fmod(_t, 1.6) / 1.6
		brush.arc(p, 14.0 + ph * 6.0, 0.0, TAU, 40, Color(Token.WARM, tg * (1.0 - ph * 0.6)), 1.4)


## Whether "them" have passed a city of your world.
func _is_dark(city: Vector2) -> bool:
	return 200.0 + city.x * 90.0 < _front_x()


## Your world: oceans, land, cloud, city lights on the night side, a moon.
func _draw_earth(brush: Brush) -> void:
	var c := Vector2(200, 165)
	var r := 90.0
	var light := Vector2(-40, -30)
	var disc := _circle(c, r)
	brush.arc(c, r + 3.0, 0.0, TAU, 72, Color("7cc4ff", 0.22), 6.0)
	brush.polygon(disc, Color("1b4f86"))
	_fill(brush, _lit(c, r, light), Color("2f7fc8"))
	if not _cache.has("land"):
		var land := []
		for pl in _land:
			var pts := PackedVector2Array()
			for p in pl:
				pts.append(c + p * r)
			land.append_array(Geometry2D.intersect_polygons(pts, disc))
		_cache["land"] = land
	_fill(brush, _cache["land"], Color("4f9a5c"))
	for i in 4:
		var a0 := -2.4 + i * 0.9
		brush.arc(c + Vector2(sin(i * 2.3) * 20.0, cos(i * 1.7) * 25.0), r * (0.45 + i * 0.12), a0, a0 + 0.9, 18,
			Color(1, 1, 1, 0.35), 2.5)
	_fill(brush, _night(c, r, light), Color(0.0, 0.02, 0.06, 0.66))
	for p in _city:
		var q := c + p * r
		if (q - (c + light)).length() < r * 1.06 or _is_dark(p):
			continue
		brush.circle(q, 2.4, Color(Starfield.WARM, 0.15))
		brush.circle(q, 0.9, Color(Starfield.WARM, 0.9))
	var mc := Vector2(326, 70)
	brush.circle(mc, 15.0, Color("3a4442"))
	_fill(brush, _lit(mc, 15.0, Vector2(-6, -5)), Color("b4bfbc"))
