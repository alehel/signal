class_name Transmission
extends Node
## The message itself, told as a sequence of chapters.
##
## Each chapter teaches a little more of the language and only moves on once
## the player has shown they understand it. To grow the language: add glyphs
## in glyphs.gd, write a new chapter below, and add it to CHAPTERS.
##
## The story: something far away teaches a radio astronomer to count, then to
## say "I" and "you". Then it sends pictures. Its world was eaten by "them",
## who move from star to star; it is the beacon left behind to warn the next
## world in their path. Yours is next.

signal finished

const N5 := ["n1", "n2", "n3", "n4", "n5"]
const N6 := ["n0", "n1", "n2", "n3", "n4", "n5"]

## In order. Progress is saved at the start of each one, so a player who
## leaves comes back to the start of the chapter they were in.
const CHAPTERS := ["counting", "adding", "truth", "zero", "you", "home", "them", "path", "final"]
## What each chapter teaches, so a resumed game knows what was learned before.
const LEARNS := {
	"counting": N5, "adding": ["plus", "eq"], "truth": ["yes", "no"], "zero": ["n0"],
	"you": ["q", "me", "you"], "home": ["home"], "them": ["them"],
}

const OUTAGE_AT := "you"  ## Before this one, the dish loses its power, once.

var main: Main
var sky: Starfield
var picture: Picture
var receiver: Receiver
var crt: Crt
var stage: Stage
var kb: GlyphKeyboard
var synth: Synth
var autoplay := false
var _wrong_once := false


func sleep(sec: float) -> void:
	await get_tree().create_timer(sec, false).timeout


func run(start: int, returning: bool) -> void:
	if returning:
		await _returning()
	else:
		await sleep(0.9)
		sky.ty = 0.24
		sky.tr = 0.075
		sky.tg = 0.85
		await sleep(1.4)
		start = clampi(start, 0, CHAPTERS.size() - 1)
		var known: Array = []
		for i in start:
			known.append_array(LEARNS.get(CHAPTERS[i], []))
		if not known.is_empty():
			main.learn(known, true)
		for i in range(start, CHAPTERS.size()):
			main.save_chapter(i)
			if CHAPTERS[i] == OUTAGE_AT and not main.powered:
				await _outage()
			await Callable(self, "_" + CHAPTERS[i]).call()
			if i == main.until:
				break
	finished.emit()


# ---------------------------------------------------------------- helpers

func _n(v: int, dots := false) -> Dictionary:
	var t := {"g": "n%d" % v}
	if dots:
		t["d"] = v
	return t


func _sum(a: int, b: int, c: int, dots := false) -> Array:
	return [_n(a, dots), {"g": "plus"}, _n(b, dots), {"g": "eq"}, _n(c, dots)]


## Fades the old line, then writes a new one token by token.
## A token with "count" has its dots counted out loud; "empty" leaves them dark.
func show_line(ts: Array, step := 0.34) -> void:
	await clear_line()
	stage.build(ts)
	for i in ts.size():
		await sleep(step)
		var t: Dictionary = ts[i]
		var e: Token = stage.tokens[i]
		e.appear()
		if t.has("g") and not t.get("pre", false):
			synth.glyph(t.g)
		if t.get("d", 0) != null and int(t.get("d", 0)) > 0:
			if t.get("count", false):
				await count_dots(e)
			elif not t.get("empty", false):
				e.all_dots_on()


func clear_line() -> void:
	if stage.is_empty():
		return
	stage.fade_out()
	await sleep(0.55)
	stage.clear_now()


func append(t: Dictionary) -> Token:
	var e := stage.append(t)
	if t.has("g"):
		synth.glyph(t.g)
	return e


func count_dots(e: Token, gap := 0.3) -> void:
	for i in e.dots_total():
		e.set_dot(i, true)
		synth.blip(i)
		await sleep(gap)


func recount(e: Token) -> void:
	var lit := e.lit_dots()
	for i in lit.size():
		e.heat(lit[i])
		synth.blip(i)
		await sleep(0.28)
	await sleep(0.2)


## Shows a line with a blank and waits until the player fills it correctly.
## After a wrong answer it explains again; after two it highlights the key.
## A "grim" question is one whose right answer is bad news: no celebration.
func ask(ts: Array, options: Array, answer: String, mood := "") -> void:
	await show_line(ts)
	var si := -1
	for i in ts.size():
		if ts[i].get("slot", false):
			si = i
	var slot: Token = stage.tokens[si]
	var tries := 0
	await sleep(0.4)
	kb.show_keys(options, _labels())
	main.shot("question-%s" % answer)
	while true:
		var k: String = await _next_key(options, answer)
		slot.set_glyph(k)
		synth.glyph(k)
		if k == answer:
			kb.set_busy(true)
			await sleep(0.65)
			kb.hide_keys()
			if mood == "grim":
				synth.glyph("them")
				slot.tint(Token.THREAT)
				sky.tg = 0.2
				crt.glitch(0.3)
			else:
				synth.good()
				sky.pulse = 1.0
				slot.tint(Token.WARM)
				sky.ripple(sky.center(), sky.r * 6.0, Starfield.SEA, 0.5, 1.6, 1.5, sky.r)
			await sleep(1.6)
			return
		tries += 1
		kb.set_busy(true)
		await sleep(0.55)
		synth.bad()
		sky.tg = 0.3
		slot.shake()
		await sleep(0.65)
		slot.reset_slot()
		sky.tg = 0.85
		var counted := false
		for e in stage.tokens:
			if e != slot and not e.lit_dots().is_empty():
				await recount(e)
				counted = true
		if not counted:
			for i in si:
				var e := stage.tokens[i]
				e.ping()
				synth.glyph(e.key)
				await sleep(0.42)
		if tries >= 2:
			kb.hint(answer)
		kb.set_busy(false)


func _next_key(options: Array, answer: String) -> String:
	if autoplay:
		await sleep(0.7)
		var k := answer
		if not _wrong_once:
			_wrong_once = true
			k = options[0] if options[0] != answer else options[1]
		kb.press(k)
		return k
	return await kb.chosen


func _labels() -> Dictionary:
	var out := {}
	for k in main.learned:
		out[k] = Glyphs.MEANING[k]
	return out


# ---------------------------------------------------------------- chapters

## 1. Counting: dots, then the glyph for that many dots.
func _counting() -> void:
	var ts: Array = []
	for n in range(1, 6):
		ts.append({"g": "n%d" % n, "d": n, "pre": true})
	stage.build(ts)
	for e in stage.tokens:
		e.appear()
		await sleep(0.45)
		await count_dots(e)
		await sleep(0.25)
		e.reveal()
		synth.glyph(e.key)
		await sleep(0.9)
	main.shot("01-counting")
	await sleep(1.4)
	for e in stage.tokens:
		e.fade_dots()
	await sleep(1.6)
	for e in stage.tokens:
		e.ping()
		synth.glyph(e.key)
		await sleep(0.33)
	await sleep(1.2)
	for n in [3, 5, 2]:
		await ask([{"d": n, "big": true}, {"slot": true, "gap": true}], N5, "n%d" % n)
	main.learn(N5)


## 2. Adding: the dots of both sides pour into the answer.
func _add_demo(a: int, b: int) -> void:
	await show_line([_n(a, true), {"g": "plus"}, _n(b, true), {"g": "eq"},
		{"g": "n%d" % (a + b), "d": a + b, "pre": true, "empty": true}])
	await sleep(0.5)
	var result: Token = stage.tokens[4]
	var j := 0
	for src in [stage.tokens[0], stage.tokens[2]]:
		for i in src.dots_total():
			src.heat(i)
			result.set_dot(j, true)
			result.heat(j)
			synth.blip(j)
			j += 1
			await sleep(0.38)
	await sleep(0.35)
	result.reveal()
	synth.glyph(result.key)
	sky.pulse = 0.6
	await sleep(1.9)


func _adding() -> void:
	for pair in [[1, 1], [2, 1], [3, 2]]:
		await _add_demo(pair[0], pair[1])
		if pair[0] == 2:
			main.shot("02-adding")
	await ask([_n(2, true), {"g": "plus"}, _n(2, true), {"g": "eq"}, {"slot": true}], N5, "n4")
	await ask([_n(1), {"g": "plus"}, _n(4), {"g": "eq"}, {"slot": true}], N5, "n5")
	main.learn(["plus", "eq"])


## 3. True and false.
func _truth() -> void:
	for abc in [[1, 2, 3], [2, 2, 5], [3, 1, 4], [1, 1, 4]]:
		var ok: bool = abc[0] + abc[1] == abc[2]
		await show_line(_sum(abc[0], abc[1], abc[2]), 0.26)
		await sleep(0.7)
		append({"g": "yes" if ok else "no", "gap": true})
		if ok:
			synth.good()
			sky.pulse = 0.9
			for e in stage.tokens:
				e.tint(Token.WARM)
		else:
			synth.bad()
			sky.tg = 0.3
			stage.shake()
			main.shot("03-false")
		await sleep(2.0)
		sky.tg = 0.85
	for abc in [[2, 3, 5], [1, 2, 5], [4, 1, 5]]:
		var ts := _sum(abc[0], abc[1], abc[2])
		ts.append({"slot": true, "gap": true})
		await ask(ts, ["yes", "no"], "yes" if abc[0] + abc[1] == abc[2] else "no")
	main.learn(["yes", "no"])


## 4. Nothing: dots taken away until none are left.
func _zero() -> void:
	await show_line([{"d": 2, "big": true, "count": true}, {"g": "n0", "pre": true, "gap": true}])
	await sleep(0.8)
	var e: Token = stage.tokens[0]
	var lit := e.lit_dots()
	lit.reverse()
	for i in lit.size():
		e.set_dot(lit[i], false)
		synth.tone(660.0 - i * 120.0, 0.2, "sin", 0.06)
		await sleep(0.6)
	await sleep(0.5)
	e.make_zero()
	await sleep(0.7)
	stage.tokens[1].reveal()
	synth.glyph("n0")
	await sleep(2.0)
	for ab in [[3, 0], [0, 0]]:
		await show_line(_sum(ab[0], ab[1], ab[0] + ab[1], true), 0.26)
		await sleep(0.6)
		append({"g": "yes", "gap": true})
		synth.good()
		for t in stage.tokens:
			t.tint(Token.WARM)
		await sleep(1.8)
	await ask([_n(2), {"g": "plus"}, _n(0), {"g": "eq"}, {"slot": true}], N6, "n2")
	main.learn(["n0"])


## Between 4 and 5: it begins to say something new, and the dish loses its power. The player walks
## there to restore it (see intro.gd), and then it starts again.
func _outage() -> void:
	await clear_line()
	sky.ty = 0.34
	sky.tr = 0.13
	sky.tg = 1.05
	await sleep(1.8)
	await show_line([{"g": "me"}])
	await sleep(1.6)
	stage.tokens[0].ping()
	synth.glyph("me")
	await sleep(0.5)
	crt.glitch(1.0)
	stage.shake()
	synth.tone(98.0, 0.6, "tri", 0.14)
	await sleep(0.45)
	crt.glitch(1.0)
	synth.switch_off()
	stage.clear_now()
	sky.set_mode("")
	sky.tr = 0.0
	sky.tg = 0.0
	sky.r = 0.0
	receiver.status = "no power"
	synth.hiss(0.02)
	await sleep(0.7)
	main.shot("04-signal-lost")
	await sleep(3.6)
	await main.restore_power()
	sky.set_mode("")
	sky.ty = 0.24
	sky.tr = 0.075
	sky.tg = 0.85
	synth.drone_level(1.0)
	await sleep(1.5)


## 5–7. I, alone, and you.
func _you() -> void:
	await _self()
	await _alone()
	await _meet()


## 5. "I": it points at itself.
func _self() -> void:
	await clear_line()
	sky.ty = 0.34
	sky.tr = 0.13
	sky.tg = 1.05
	synth.drone_level(1.3)
	await sleep(1.8)
	await show_line([{"g": "me"}])
	await sleep(0.6)
	for i in 3:
		var c := stage.tokens[0].glyph_center()
		sky.beam(c - Vector2(0, stage.tokens[0].s * 0.5), sky.center() + Vector2(0, sky.r * 0.4))
		sky.pulse = 1.0
		stage.tokens[0].ping()
		synth.glyph("me")
		if i == 1:
			main.shot("04-self")
		await sleep(1.3)
	await sleep(0.6)
	sky.ty = 0.24
	sky.tr = 0.075
	sky.tg = 0.9
	synth.drone_level(1.0)
	await show_line([{"g": "me"}, {"g": "eq"}, _n(1, true)])
	await sleep(0.6)
	append({"g": "yes", "gap": true})
	synth.good()
	await sleep(2.4)


## 6. Alone: I + nothing = one, again and again, while time rushes past.
func _alone() -> void:
	for i in 3:
		await show_line([{"g": "me"}, {"g": "plus"}, {"g": "n0", "d": 0}, {"g": "eq"}, _n(1)], 0.42 if i > 0 else 0.32)
		await sleep(1.5)
		stage.fade_out()
		sky.target_speed = 1.7
		sky.tr = 0.065 - i * 0.012
		sky.tg = 0.7 - i * 0.17
		synth.drone_level(0.85 - i * 0.25)
		if i == 1:
			get_tree().create_timer(1.2, false).timeout.connect(main.shot.bind("05-alone"))
		await sleep(3.2)
		sky.target_speed = 0.02
		await sleep(0.9)
	await clear_line()
	await sleep(3.0)
	sky.tr = 0.05
	sky.tg = 0.6
	await show_line([{"g": "me"}, {"g": "plus"}, {"slot": true}, {"g": "eq"}, _n(2)], 0.52)
	await sleep(3.2)
	stage.tokens[2].set_reach(true)
	sky.tg = 0.8


## 7. You: the blank is answered by the player's own touch.
func _meet() -> void:
	sky.set_mode("invite")
	main.shot("06-invite")
	var p: Vector2 = await _next_touch()
	sky.set_mode("")
	sky.ripple(p, maxf(sky.size.x, sky.size.y) * 0.5, Starfield.WARM, 0.7, 2.2, 2.2)
	sky.ripple(p, 90.0, Starfield.WARM, 0.9, 1.0, 1.5)
	synth.bell(Glyphs.PITCH["you"], 0.16)
	synth.bell(Glyphs.PITCH["you"] * 1.5, 0.06, 0.15)
	var ghost := stage.float_at({"g": "you", "warm": true}, p, 76.0)
	sky.beam(sky.center(), p, Starfield.WARM)
	sky.pulse = 1.2
	sky.tg = 1.05
	sky.tr = 0.075
	synth.drone_level(1.0)
	await sleep(1.5)
	var slot: Token = stage.tokens[2]
	slot.set_reach(false)
	slot.set_glyph("you")
	slot.tint(Token.WARM)
	synth.glyph("you")
	ghost.fade_out()
	get_tree().create_timer(1.3, false).timeout.connect(ghost.queue_free)
	await sleep(2.6)
	await ask([{"g": "you", "warm": true}, {"g": "eq"}, {"slot": true}], N6, "n1")
	await ask([{"g": "me"}, {"g": "plus"}, {"g": "you", "warm": true}, {"g": "eq"}, {"slot": true}], N6, "n2")
	# The moment.
	append({"g": "yes", "gap": true})
	synth.swell()
	for e in stage.tokens:
		e.tint(Token.WARM)
	sky.tw = 1.0
	sky.tr = 0.11
	sky.tg = 1.2
	sky.pulse = 1.5
	sky.target_speed = 2.4
	synth.drone_level(1.3, 1.0)
	var diag := sky.size.length()
	for i in 7:
		get_tree().create_timer(i * 0.26, false).timeout.connect(
			sky.ripple.bind(sky.center(), diag * (0.5 + i * 0.08), Starfield.WARM if i % 2 == 1 else Starfield.SEA, 0.6, 3.0 + i * 0.3, 1.5 + i * 0.3, sky.r))
	main.learn(["q", "me", "you"])
	get_tree().create_timer(1.0, false).timeout.connect(main.shot.bind("07-climax"))
	await sleep(3.8)
	sky.target_speed = 0.04
	sky.tr = 0.08
	sky.tg = 1.0
	await sleep(3.0)


func _next_touch() -> Vector2:
	if autoplay:
		await sleep(1.5)
		return sky.size * Vector2(0.62, 0.78)
	return await main.touched


## Waits while a picture comes in, chirping like slow-scan radio.
func _receive(scene: String, sec := 3.2) -> void:
	crt.glitch(0.6)
	picture.receive(scene, sec)
	while picture.is_receiving():
		synth.chirp(randi())
		await sleep(0.11)


func _picture_light() -> void:
	sky.ty = 0.24
	sky.tr = 0.07
	sky.tg = 0.4
	sky.tw = 0.0
	sky.target_speed = 0.02


## 8. Home: now that it can talk to you, it shows you where it is from.
func _home() -> void:
	await clear_line()
	_picture_light()
	synth.drone_level(1.0)
	picture.params.damage = 0.0
	picture.params.front = -0.3
	await sleep(1.0)
	await _receive("home")
	main.shot("10-home")
	await sleep(1.0)
	# That light in the sky above it is the signal: "me".
	picture.focus = "beacon"
	await show_line([{"g": "me"}])
	for i in 2:
		stage.tokens[0].ping()
		synth.glyph("me")
		await sleep(1.4)
	# And the world below it: "home".
	picture.focus = "world"
	await show_line([{"g": "home", "pre": true}])
	await sleep(0.8)
	stage.tokens[0].reveal()
	synth.glyph("home")
	await sleep(1.6)
	stage.tokens[0].ping()
	synth.glyph("home")
	await sleep(1.2)
	picture.focus = ""
	await show_line([{"g": "me"}, {"g": "home"}])
	await sleep(0.8)
	picture.mark("beacon")
	stage.tokens[0].ping()
	await sleep(0.9)
	picture.mark("world")
	stage.tokens[1].ping()
	await sleep(1.8)
	main.learn(["home"])
	# Check: what is that?
	picture.focus = "world"
	await ask([{"slot": true}], ["me", "you", "home"], "home")
	main.sheet.revise("home")
	picture.focus = "beacon"
	await ask([{"slot": true}], ["me", "you", "home"], "me")
	picture.focus = ""


## 9. Them: something comes out of the dark and eats the world.
## home + them = nothing. And that is why it was alone.
func _them() -> void:
	await clear_line()
	_picture_light()
	if picture.params.damage > 0.0 or not picture.visible:
		picture.params.damage = 0.0
		picture.params.front = -0.3
		await _receive("home", 2.0)
	await show_line([{"g": "home", "d": 5}])
	await sleep(1.2)
	# They arrive.
	synth.rumble()
	crt.glitch(0.5)
	picture.tween_param("front", 0.22, 3.0)
	await sleep(1.6)
	append({"g": "plus"})
	await sleep(0.5)
	var them := append({"g": "them", "threat": true})
	stage.shake()
	sky.tg = 0.25
	synth.drone_level(0.7)
	await sleep(2.0)
	main.shot("11-them")
	append({"g": "eq"})
	await sleep(0.6)
	var result := append({"g": "n0", "pre": true})
	await sleep(0.6)
	# The tide crosses the world. Its lights go out one by one.
	synth.rumble()
	picture.tween_param("front", 1.25, 7.0)
	picture.tween_param("damage", 1.0, 6.5)
	var home: Token = stage.tokens[0]
	var lit := home.lit_dots()
	lit.reverse()
	await sleep(1.0)
	for i in lit.size():
		home.set_dot(lit[i], false)
		synth.tone(660.0 - i * 120.0, 0.2, "sin", 0.06)
		if i == 2:
			crt.glitch(0.7)
			stage.shake()
		await sleep(1.05)
	home.make_zero()
	them.ping()
	await sleep(0.8)
	result.reveal()
	synth.glyph("n0")
	await sleep(2.6)
	main.learn(["them"])
	main.shot("12-ruin")
	# Only the beacon is left.
	picture.focus = "beacon"
	synth.drone_level(0.5)
	await show_line([{"g": "me"}, {"g": "plus"}, {"g": "n0", "d": 0}, {"g": "eq"}, _n(1)], 0.42)
	await sleep(2.4)
	picture.focus = ""
	await ask([{"g": "me"}, {"g": "plus"}, {"g": "home"}, {"g": "eq"}, {"slot": true}], N6, "n1", "grim")
	main.sheet.revise("them")


## 10. The path: they go from star to star. Each world they reach goes dark.
## The beacon calls ahead of them, to the next world. Yours is at the end.
func _path() -> void:
	await clear_line()
	_picture_light()
	synth.drone_level(0.7)
	picture.params.front = 0.2
	picture.params.warn = 0.0
	picture.params.target = 0.0
	await _receive("path")
	await sleep(0.8)
	# Its own world, far left, is already gone. The beacon calls to the others.
	picture.focus = "beacon"
	await show_line([{"g": "me"}])
	stage.tokens[0].ping()
	synth.glyph("me")
	picture.tween_param("warn", 1.0, 2.0)
	await sleep(2.6)
	picture.focus = ""
	main.shot("13-path")
	# World after world.
	for i in 4:
		var fx := 44.0 + (i + 1) * 62.0 + 10.0
		var line := [{"g": "home"}, {"g": "plus"}, {"g": "them", "threat": true}, {"g": "eq"}]
		if i == 1:
			picture.tween_param("front", (fx + 40.0) / 480.0, 3.0)
			synth.rumble()
			line.append({"slot": true})
			await ask(line, N6, "n0", "grim")
			continue
		line.append(_n(0))
		await show_line(line, 0.3 if i > 1 else 0.34)
		synth.rumble()
		picture.tween_param("front", (fx + 40.0) / 480.0, 2.6 if i == 0 else 1.6)
		await sleep(2.8 if i == 0 else 1.8)
		stage.tokens[4].ping()
		synth.glyph("n0")
		await sleep(1.0)
	# Which one was the last?
	if not main.named:
		await _search()
	# Who is next?
	await clear_line()
	await sleep(0.8)
	picture.tween_param("target", 1.0, 1.0)
	picture.focus = "sun"
	await sleep(1.6)
	await show_line([{"g": "you", "warm": true}, {"g": "home"}], 0.5)
	await sleep(1.0)
	for i in 2:
		stage.tokens[0].ping()
		synth.glyph("you")
		await sleep(0.6)
		stage.tokens[1].ping()
		synth.glyph("home")
		await sleep(1.2)
	picture.focus = ""
	await sleep(1.0)


## In the middle of 10: the star next to yours has gone dark, and the signal asks which one that was. The
## player looks for it in the sky (see intro.gd), and sends its name.
func _search() -> void:
	await clear_line()
	await sleep(0.8)
	picture.focus = "last"
	await show_line([{"g": "q"}])
	for i in 2:
		await sleep(1.5)
		stage.tokens[0].ping()
		synth.glyph("q")
	await sleep(1.6)
	main.shot("13-asked")
	synth.drone_level(0.0)
	await main.name_star()
	picture.focus = ""
	sky.set_mode("")
	_picture_light()
	synth.drone_level(0.7)
	await sleep(1.0)


## 11. The ending. It shows you your own world, with them at the edge of the
## picture. You do the sum yourself; it tells you that answer is not settled
## yet. But it is: they cross the picture while the signal still calls, and the answer
## fills itself in. Then the carrier drops, and all you can do is go up and look (see nightfall.gd).
func _final(returning := false) -> void:
	await clear_line()
	_picture_light()
	synth.drone_level(0.8)
	picture.params.front = -0.3
	await _receive("earth", 3.6)
	await sleep(0.8)
	picture.focus = "world"
	await show_line([{"g": "you", "warm": true}, {"g": "home"}], 0.5)
	await sleep(2.2)
	picture.focus = ""
	synth.rumble()
	crt.glitch(0.4)
	picture.tween_param("front", 0.1, 5.0)
	await sleep(2.0)
	var line := [{"g": "you", "warm": true}, {"g": "home"}, {"g": "plus"}, {"g": "them", "threat": true},
		{"g": "eq"}, {"slot": true}]
	if returning:
		await show_line(line, 0.5)
	else:
		await ask(line, N6, "n0", "grim")
		await sleep(1.4)
		# No. Not yet. Not if you are ready.
		append({"g": "no", "gap": true})
		sky.tg = 0.8
		sky.tw = 0.6
		sky.pulse = 1.2
		synth.drone_level(1.0, 0.6)
		await sleep(2.4)
		stage.tokens[5].reset_slot()
		synth.glyph("q")
		await sleep(1.6)
		stage.drop_last()
	var slot: Token = stage.tokens[5]
	slot.set_reach(true)
	sky.set_mode("calling", 1.5)
	main.shot("14-final")
	await sleep(6.0)
	# Too late. They don't wait for the answer.
	sky.set_mode("")
	sky.tg = 0.25
	sky.tw = 0.0
	synth.drone_level(0.7)
	synth.rumble()
	crt.glitch(0.7)
	stage.shake()
	picture.tween_param("front", 1.25, 7.0)
	await sleep(2.6)
	main.shot("14-too-late")
	synth.rumble()
	await sleep(3.0)
	slot.set_glyph("n0")
	slot.tint(Token.THREAT)
	synth.glyph("n0")
	await sleep(2.0)
	append({"g": "yes", "gap": true})
	main.shot("14-zero")
	await sleep(3.0)
	# The carrier drops. The monitor goes dark.
	receiver.status = "lost"
	crt.glitch(1.0)
	await sleep(2.6)
	synth.switch_off()
	crt.switch_off()
	await sleep(2.4)
	main.shot("15-off")
	if autoplay:
		main.sheet.open_sheet()
		await sleep(1.0)
		main.shot("16-notes")
	await main.watch_end()
	main.show_again()
	if autoplay:
		await sleep(2.5)
		main.shot("19-over")


## Someone who has been here before is recognised.
func _returning() -> void:
	sky.ty = 0.3
	sky.tr = 0.11
	sky.tw = 0.6
	sky.tg = 1.0
	synth.drone_level(1.0, 0.6)
	await sleep(1.5)
	await show_line([{"g": "you", "warm": true}])
	await sleep(0.5)
	var e: Token = stage.tokens[0]
	sky.beam(e.glyph_center() - Vector2(0, e.s * 0.5), sky.center() + Vector2(0, sky.r * 0.4), Starfield.WARM)
	sky.pulse = 1.2
	e.ping()
	await sleep(1.2)
	append({"g": "yes", "gap": true})
	synth.good()
	main.learn(Glyphs.ORDER)
	await sleep(2.8)
	await _final(true)
