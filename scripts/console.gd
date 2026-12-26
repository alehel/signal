class_name Console
extends Control
## The station's computer, before the signal: it starts up, dials a bulletin board where
## hobbyists talk about something they hear, looks up stars, and steers the dish and tunes the
## receiver.
##
## Each of them only knows roughly where it is. A star chart turns that into a bearing
## (the catalogue says which one has the stars they name, see charts.gd), and the setup that one of them posted turns the reading of his receiver into
## a frequency. With both about right, the signal can be heard, and steering finds the rest.
##
## Drawn on the monitor in the 3D room (see intro.gd), and laid out in SIZE.

signal dialled
signal print_asked
signal locked

const SIZE := Vector2(640, 480)
const TARGET := Vector2(19.37, 27.05)  ## Right ascension in hours, declination in degrees.
const START := Vector2(21.6, 8.0)      ## Where the dish points at first.
const FREQ := 14204                    ## In tenths of a MHz, like all of them here.
const RANGE := [10000, 18000]          ## What the receiver can be tuned to.

const TOPIC := "ANYONE ELSE HEARING THIS?"
## On this evening the place they mean is still well up. By three in the morning it has set.
const POSTS := [
	["Ray", "19:12", ["It's pulsing again! Somewhere between", "Vega, Deneb and Altair."]],
	["Ingrid", "19:40", ["Me too! It's between the Harp and the Arrow."]],
	["Tobias", "20:21", ["Right by the Swan's beak. Three beats,", "then a rest. I hear it at 70.0.", "My setup is attached. (Print to view)"]],
	["Pete", "21:05", ["It's a satellite. Get a hobby."]],
	["Ray", "21:48", ["It sets 4 minutes earlier every night,", "like the stars do! Who has a BIG dish?", "Use a chart with all 3 stars for RA and DEC."]],
]
## What only shows on paper: Tobias can't tune high enough, so a converter brings it down.
const SETUP := [
	"Attached: SETUP.TXT (Tobias)",
	"",
	" ANTENNA --> CONVERTER --> RECEIVER",
	"             takes off     reads",
	"             1350.4 MHz    70.0 MHz",
]
## The mail, the newest first: from, when, about what, and the message. The first one is about the
## code of the gate to the dishes (Grounds.CODE). The radio in the bedroom is on that channel.
const MAIL := [
	["Vance", "13 OCT", "NEW GATE CODE", ["I changed the code to the radio channel you're",
		"always listening to. Maybe you'll remember this", "one."]],
	["Moe", "12 OCT", "DISH 2 IS SLOW", ["Dish 2 is slow again. Could whoever is out there", "next please oil it?"]],
	["Okoro", "10 OCT", "COFFEE", ["We are out of coffee. Again. I bought the last", "three bags, so I know it isn't my turn."]],
]
## The first one comes later: it is there from when the dish has lost its power. The van drove away before that (see departure.gd).
const NEW_MAIL := ["Vance", "14 OCT", "THE VAN", ["Went back for my tools, and now the van won't", "start. I left it by the dish and got a lift", "home. I'll fetch it tomorrow."]]
const BOOT := ["HELION MERIDIAN  BIOS 3.02", "", "640K BASE  15360K EXTENDED  OK", "DISK C:  OK", "PRINTER  OK", "MODEM  OK", "DISH 2  OK", "RECEIVER  OK", "", "NO CARRIER"]
const BOOT_STEP := 0.32
const DIAL_SEC := 4.6
const BEATS := [0.4, 0.95, 1.5]  ## When it beats, in every BEAT_EVERY seconds.
const BEAT_EVERY := 3.2
const NUDGE := 0.5               ## Degrees that one click or one press of a key steers, however short.
const LOCK_SEC := 2.0
const LOCKED_SEC := 4.2          ## To hear it once you have it.

const DRIFT := Vector2(1.1, -15.0)  ## How far the dish drifts off when its power fails, as hours and degrees.
const MISSING := "Altair"      ## The star that has gone out, which the signal asks for. It is one of those in Charts.STARS.
const SENT_SEC := 1.8          ## Until it answers,
const ANSWER_SEC := 2.6        ## and how long that shows.

const RETURN_SPEED := 4.0        ## Degrees per second, on its way back.

const INK := Token.INK
const DIM := Color("6f9a8f")
const TABS := {"board": Rect2(24, 16, 120, 34), "catalogue": Rect2(152, 16, 156, 34), "receiver": Rect2(316, 16, 156, 34), "mail": Rect2(480, 16, 136, 34)}
const LOST_TABS := {"status": Rect2(24, 16, 136, 34), "mail": Rect2(168, 16, 136, 34)}  ## When the dish has no power.
const ASK_TABS := {"signal": Rect2(24, 16, 136, 34), "catalogue": Rect2(168, 16, 156, 34), "mail": Rect2(332, 16, 136, 34)}  ## When the signal asks for a star.
const PRINT := Rect2(24, 428, 250, 36)
const NAME := Rect2(24, 90, 197, 20)  ## The first name in the catalogue. They go down, in COLUMNS.
const COLUMNS := 3
const SEND := Rect2(496, 428, 120, 36)
const DIGIT := Rect2(34, 114, 44, 60)
const GRAPH := Rect2(24, 262, 592, 150)
const STEER := {"up": Rect2(500, 84, 48, 44), "down": Rect2(500, 188, 48, 44), "left": Rect2(442, 136, 48, 44), "right": Rect2(558, 136, 48, 44)}
const WAYS := {"up": Vector2.DOWN, "down": Vector2.UP, "left": Vector2.RIGHT, "right": Vector2.LEFT}  ## On (right ascension, declination). East is to the left, as on the chart.

var synth: Synth
## "off", "boot", "dial", "on", "locked" or "done". Or "lost", when the dish has no power. Or "ask", when
## the signal wants to know which star has gone, and "sent" until it has answered.
var state := "off"
var tab := "board"
var aim := START
var freq := 13000
var printed := false
var powered := true       ## Whether the dish has power.
var seated := false       ## Whether you sit at it. It only locks on to the signal, and goes on from there, while you do.
var hover := Vector2.INF  ## The place on the screen that is pointed at, or INF.
var keys := Vector2.ZERO  ## Which arrow keys are held down: right and up are positive.

var _t := 0.0
var _clock := 0.0
var _said := 0            ## Lines of the start-up shown so far.
var _digit := 0           ## The next one to type.
var _search := ""         ## What is typed in the catalogue,
var _star := ""           ## and the star it shows.
var _is_late := false     ## Whether NEW_MAIL has come.
var _mail := 0            ## The message that is open.
var _held := ""           ## The steering button that is held down.
var _speed := 0.0
var _lock := 0.0
var _trace := PackedFloat32Array()
var _sampled := 0.0


func _ready() -> void:
	size = SIZE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_trace.resize(220)


## You sit down at it. The first time, it starts up.
func wake() -> void:
	if state == "off":
		_go("boot")
		synth.play("computer/start", 0.05, 0.3)


## Straight to where everything works.
func finish_dialling() -> void:
	_go("on")


## The dish loses its power, in the middle of the message.
func lose() -> void:
	powered = false
	_is_late = true
	aim = TARGET + DRIFT
	freq = FREQ
	printed = true
	tab = "status"
	_go("lost")


## The signal asks which star has gone.
func ask() -> void:
	_is_late = true
	aim = TARGET
	freq = FREQ
	printed = true
	tab = "signal"
	_go("ask")


func is_on() -> bool:
	return state in ["on", "locked", "done"]


## How loud the signal is, 0 to 1. Close by, the dish hears it clearly; further away only
## a little of it gets in from the side.
func strength() -> float:
	if freq != FREQ:
		return 0.0
	var d := off_target()
	return minf(1.0, 0.62 * exp(-pow(d / 0.7, 2)) + 0.28 * exp(-pow(d / 3.0, 2)) + 0.10 * exp(-pow(d / 8.0, 2)))


## Degrees between where the dish points and the signal.
func off_target() -> float:
	return rad_to_deg(_on_sphere(aim).angle_to(_on_sphere(TARGET)))


static func _on_sphere(at: Vector2) -> Vector3:
	var ra := at.x * TAU / 24.0
	var dec := deg_to_rad(at.y)
	return Vector3(cos(dec) * cos(ra), sin(dec), cos(dec) * sin(ra))


## How strongly it beats right now, 0 to 1.
func beat() -> float:
	var at := fmod(_clock, BEAT_EVERY)
	var on := 0.0
	for b in BEATS:
		on = maxf(on, 1.0 - absf(at - b) / 0.16)
	return on


func _go(to: String) -> void:
	state = to
	_t = 0.0
	match to:
		"dial":
			dialled.emit()
			synth.modem()
		"locked":
			synth.good()


# --- input ---

## What is under a point on the screen: the name of a button, or "".
func button_at(at: Vector2) -> String:
	if not state in ["on", "lost", "ask"] or not at.is_finite():
		return ""
	var tabs := _tabs()
	for t: String in tabs:
		if tabs[t].has_point(at):
			return t if t != tab else ""
	if tab == "mail":
		for i in _mails().size():
			if _mail_at(i).has_point(at) and i != _mail:
				return "mail%d" % i
		return ""
	if tab in ["status", "signal"]:
		return ""
	if tab == "board":
		return "print" if PRINT.has_point(at) and not printed else ""
	if tab == "catalogue":
		if _can_send() and SEND.has_point(at):
			return "send"
		var found := _found()
		for i in found.size():
			if _name_at(i).has_point(at):
				return found[i]
		return ""
	for way: String in STEER:
		if STEER[way].has_point(at):
			return way
	for i in 5:
		for up in 2:
			if _digit_button(i, up == 1).has_point(at):
				return "digit%d%s" % [i, "+" if up else "-"]
	return ""


func _tabs() -> Dictionary:
	return LOST_TABS if state == "lost" else TABS if is_on() else ASK_TABS


func _can_send() -> bool:
	return state == "ask" and _star != ""


## The line of a message in the list.
## The messages there are, the newest first.
func _mails() -> Array:
	return [NEW_MAIL] + MAIL if _is_late else MAIL


static func _mail_at(i: int) -> Rect2:
	return Rect2(24, 66 + i * 32, 592, 28)


## The stars whose names start with what is typed.
func _found() -> Array:
	return Charts.STARS.keys().filter(func(star: String) -> bool: return star.to_upper().begins_with(_search))


static func _name_at(i: int) -> Rect2:
	var rows := ceili(float(Charts.STARS.size()) / COLUMNS)
	return Rect2(NAME.position + Vector2(i / rows, i % rows) * NAME.size, NAME.size)


static func _digit_at(i: int) -> Rect2:
	return Rect2(DIGIT.position + Vector2(i * DIGIT.size.x + (14.0 if i == 4 else 0.0), 0), DIGIT.size)


static func _digit_button(i: int, up: bool) -> Rect2:
	var d := _digit_at(i)
	return Rect2(d.position.x, d.position.y - 32 if up else d.end.y, d.size.x, 30)


func press(at: Vector2) -> void:
	var b := button_at(at)
	if b == "":
		return
	if b in STEER:
		_held = b
		_nudge(WAYS[b])
		return
	synth.play("computer/key", 0.05)
	if b in _tabs():
		tab = b
	elif b.begins_with("mail"):
		_mail = int(b[4])
	elif b in Charts.STARS:
		_star = b
	elif b == "send":
		_go("sent")
	elif b == "print":
		_print()
	else:
		var i := int(b[5])
		var n := _digits()
		n[i] = posmod(n[i] + (1 if b[6] == "+" else -1), 10)
		_tune(n)


func release() -> void:
	_held = ""


## A key of the keyboard. Returns whether it did something. The arrows only steer a little
## here; `keys` goes on for as long as they are held down. In the catalogue, every letter is typed.
func type(key: InputEventKey) -> bool:
	if not state in ["on", "lost", "ask"] or not key.pressed:
		return false
	if tab == "catalogue" and _type_name(key):
		return true
	if key.echo:
		return false
	var c := key.keycode
	if c >= KEY_KP_0 and c <= KEY_KP_9:
		c = (c - KEY_KP_0 + KEY_0) as Key
	var ways := {KEY_UP: "up", KEY_DOWN: "down", KEY_LEFT: "left", KEY_RIGHT: "right"}
	if tab == "receiver" and ways.has(c):
		_nudge(WAYS[ways[c]])
		return true
	if c == KEY_TAB:
		var tabs := _tabs().keys()
		tab = tabs[(tabs.find(tab) + 1) % tabs.size()]
	elif tab == "mail" and c in [KEY_UP, KEY_DOWN]:
		_mail = posmod(_mail + (1 if c == KEY_DOWN else -1), _mails().size())
	elif c == KEY_P and tab == "board" and not printed:
		_print()
	elif tab == "receiver" and c >= KEY_0 and c <= KEY_9:
		var n := _digits()
		n[_digit] = c - KEY_0
		_digit = (_digit + 1) % 5
		_tune(n)
	elif tab == "receiver" and c == KEY_BACKSPACE:
		_digit = maxi(0, _digit - 1)
	else:
		return false
	synth.play("computer/key", 0.05)
	return true


## Enter shows the first name, and so does typing until there is only one left.
func _type_name(key: InputEventKey) -> bool:
	var letter := char(key.unicode).to_upper() if key.unicode else ""
	if _search == "" and _can_send() and key.is_action_pressed("ui_text_submit"):
		_go("sent")
		return true
	if key.keycode == KEY_BACKSPACE:
		_search = _search.left(-1)
	elif letter.length() == 1 and letter >= "A" and letter <= "Z":
		if _search.length() < 14:
			_search += letter
	elif not key.is_action_pressed("ui_text_submit"):
		return false
	var found := _found()
	if found and (found.size() == 1 or key.is_action_pressed("ui_text_submit")):
		_star = found[0]
	if key.is_action_pressed("ui_text_submit"):
		_search = ""  # for the next one
	synth.play("computer/key", 0.05)
	return true


func _print() -> void:
	printed = true
	print_asked.emit()


func _digits() -> Array:
	return Array(("%05d" % freq).split("")).map(func(d: String) -> int: return int(d))


func _tune(n: Array) -> void:
	freq = 0
	for d: int in n:
		freq = freq * 10 + d


# --- running ---

func _process(delta: float) -> void:
	_t += delta
	var before := _clock
	_clock += delta
	match state:
		"boot":
			var now := mini(int(_t / BOOT_STEP), BOOT.size())
			if now > _said:
				_said = now
				if BOOT[now - 1]:
					synth.play("computer/boot_line", 0.025)
			if _t > (BOOT.size() + 3) * BOOT_STEP:
				_go("dial")
		"dial":
			if _t > DIAL_SEC:
				_go("on")
		"lost":
			# Once it has power, the dish turns back, and then waits for you.
			if powered and off_target() > 0.05:
				if fmod(_clock, 0.12) < delta:
					synth.dish_motor(9.0)
				aim.x = move_toward(aim.x, TARGET.x, RETURN_SPEED * delta / 15.0)
				aim.y = move_toward(aim.y, TARGET.y, RETURN_SPEED * delta)
			elif powered and seated and _t > 1.0:
				tab = "receiver"
				_go("locked")
		"sent":
			if _t >= SENT_SEC and _t - delta < SENT_SEC:
				synth.glyph(_answer())
			if _t > SENT_SEC + ANSWER_SEC:
				if _star != MISSING:
					_go("ask")
				elif seated:  # or it waits with its answer until you are back
					state = "done"
					locked.emit()
		"on":
			_steer(delta)
			var still := keys == Vector2.ZERO and _held == ""
			_lock = _lock + delta if seated and still and freq == FREQ and off_target() < 0.6 else 0.0
			if _lock > LOCK_SEC:
				_go("locked")
		"locked":
			# The dish finds the last bit by itself. If you got up meanwhile, it waits for you.
			aim = aim.lerp(TARGET, 1.0 - exp(-2.0 * delta))
			if _t > LOCKED_SEC and seated:
				state = "done"
				locked.emit()
	if is_on():
		var now := fmod(_clock, BEAT_EVERY)
		for i in 3:
			if now >= BEATS[i] and fmod(before, BEAT_EVERY) < BEATS[i] and strength() > 0.01:
				synth.play("computer/pulse", 0.17 * sqrt(strength()))
		_sampled += delta
		while _sampled > 0.045:
			_sampled -= 0.045
			_trace.remove_at(0)
			_trace.append(randf() * 0.09 + beat() * sqrt(strength()) * 0.85)
	synth.hiss(0.02 * (1.0 - 0.6 * strength()) if is_on() and (tab == "receiver" or state != "on") else 0.0)
	queue_redraw()


## A click or a tap can be over before the next frame, so it moves the dish right away.
func _nudge(way: Vector2) -> void:
	synth.play("computer/key", 0.05)
	_turn(way * NUDGE)


func _turn(degrees: Vector2) -> void:
	aim.x = fposmod(aim.x + degrees.x / 15.0, 24.0)
	aim.y = clampf(aim.y + degrees.y, -15.0, 89.0)


## For as long as it is held: slowly at first, and then faster.
func _steer(delta: float) -> void:
	var way := keys * Vector2(-1, 1)
	if _held:
		way = WAYS[_held]
	if way == Vector2.ZERO or tab != "receiver":
		_speed = 0.0
		return
	if _speed == 0.0:
		_speed = 0.8
	_speed = minf(40.0, _speed * exp(delta * 1.7))
	if fmod(_clock, 0.12) < delta:
		synth.dish_motor(_speed)
	_turn(way * _speed * delta)


# --- drawing ---

func _write(s: String, at: Vector2, dot := 2.0, color := INK) -> void:
	DotFont.write(self, s, at, dot, color)


func _button(r: Rect2, name_: String, lit := false) -> void:
	var over := hover.is_finite() and button_at(hover) == name_
	draw_rect(r, Color(INK, 0.22 if over or _held == name_ else (0.12 if lit else 0.04)))
	draw_rect(r, Color(INK, 0.9 if over or lit else 0.4), false, 2.0)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, SIZE), Color("010303") if state == "off" else Intro.GAME_BG)
	match state:
		"off":
			return
		"boot":
			for i in _said:
				_write(BOOT[i], Vector2(28, 28 + i * 26), 2.0, Token.WARM if BOOT[i] == "NO CARRIER" else INK)
			if fmod(_clock, 0.8) < 0.45:
				draw_rect(Rect2(28, 28 + _said * 26, 10, 15), INK)
			return
		"dial":
			_write("DIALLING SKYWATCH BBS" + ".".repeat(int(_t * 2.0) % 4), Vector2(28, 28))
			if _t > DIAL_SEC - 1.0:
				_write("CONNECT 2400", Vector2(28, 54), 2.0, Token.WARM)
			return
	if state == "sent" or state == "done" and _star == MISSING and tab == "catalogue":
		_draw_sent()
		return
	var tabs := _tabs()
	for t: String in tabs:
		_button(tabs[t], t, t == tab)
		_write(t.to_upper(), tabs[t].position + Vector2((tabs[t].size.x - DotFont.width(t, 2.0) + 2) * 0.5, 10), 2.0, INK if t == tab else DIM)
	if tab == "board":
		_draw_board()
	elif tab == "catalogue":
		_draw_catalogue()
	elif tab == "mail":
		_draw_mail()
	elif tab == "status":
		_draw_lost()
	elif tab == "signal":
		_draw_asked()
	else:
		_draw_receiver()


func _draw_mail() -> void:
	var mails := _mails()
	var low := _mail_at(mails.size()).position.y + 10.0  # where the list ends
	for i in mails.size():
		var r := _mail_at(i)
		var over := hover.is_finite() and r.has_point(hover)
		if over or i == _mail:
			draw_rect(r, Color(INK, 0.22 if over else 0.12))
		var color := INK if over or i == _mail else DIM
		_write(mails[i][0], r.position + Vector2(8, 7), 2.0, color)
		_write(mails[i][1], r.position + Vector2(100, 7), 2.0, color)
		_write(mails[i][2], r.position + Vector2(200, 7), 2.0, color)
	draw_line(Vector2(24, low), Vector2(616, low), Color(INK, 0.4), 1.5)
	_write(mails[_mail][2], Vector2(24, low + 18), 2.0, Token.WARM)
	_write("FROM %s" % mails[_mail][0], Vector2(24, low + 42), 2.0, DIM)
	for i in mails[_mail][3].size():
		_write(mails[_mail][3][i], Vector2(24, low + 80 + i * 24))


func _draw_lost() -> void:
	var word := "DISH 2 IS BACK" if powered else "SIGNAL LOST"
	var color := Token.WARM if powered else Token.THREAT
	if powered or fmod(_clock, 1.4) < 1.0:
		_write(word, Vector2((SIZE.x - DotFont.width(word, 6.0) + 6) * 0.5, 180), 6.0, color)
	if not powered:
		var why := "DISH 2: NO POWER"
		_write(why, Vector2((SIZE.x - DotFont.width(why, 3.0) + 3) * 0.5, 262), 3.0, color)


func _answer() -> String:
	return "yes" if _star == MISSING else "no"


## The chain of stars, with one of them gone, and the glyph for what you don't know.
func _draw_asked() -> void:
	for i in 6:
		var p := (Picture._path_pos(i) - Vector2(200, 0)) * 1.55 + Vector2(320, 100)
		if i < 5:
			var next := (Picture._path_pos(i + 1) - Vector2(200, 0)) * 1.55 + Vector2(320, 100)
			for k in range(1, 9):
				draw_circle(p.lerp(next, k / 9.0), 1.4, Color(INK, 0.35))
		match i:
			4:
				var ring := fmod(_clock, 1.8) / 1.8
				draw_circle(p, 5.0, Color(Token.THREAT, 0.35))
				draw_arc(p, 14.0 + 12.0 * ring, 0.0, TAU, 48, Color(INK, 1.0 - ring), 2.0, true)
				Glyphs.draw(self, "q", p - Vector2(40, 124), 80.0, 1.0, INK)
			5:
				draw_circle(p, 7.0, Token.WARM)
			_:
				draw_circle(p, 5.0, Color(Token.THREAT, 0.35))


## The star you sent, and then what the signal says to that.
func _draw_sent() -> void:
	var word := _star.to_upper()
	_write(word, Vector2((SIZE.x - DotFont.width(word, 4.0) + 4) * 0.5, 110), 4.0, Token.WARM)
	if _t < SENT_SEC and state == "sent":
		var dots := ".".repeat(1 + int(_t * 3.0) % 3)
		_write("SENDING" + dots, Vector2((SIZE.x - DotFont.width("SENDING...", 2.0)) * 0.5, 240), 2.0, DIM)
	else:
		var k := 1.0 if state == "done" else clampf((_t - SENT_SEC) / 0.7, 0.0, 1.0)
		Glyphs.draw(self, _answer(), Vector2(SIZE.x * 0.5 - 90, 190), 180.0, k, INK)


func _draw_board() -> void:
	_write(TOPIC, Vector2(24, 64), 2.0, Token.WARM)
	var y := 90.0
	for post: Array in POSTS:
		_write("%s  %s" % [post[0], post[1]], Vector2(24, y), 2.0, DIM)
		y += 19
		for line: String in post[2]:
			_write(line, Vector2(48, y))
			y += 19
		y += 9
	_button(PRINT, "print")
	_write("SENT TO PRINTER" if printed else "PRINT THREAD", PRINT.position + Vector2(16, 11), 2.0, DIM if printed else INK)


func _draw_catalogue() -> void:
	_write("STAR: " + _search, Vector2(24, 64))
	if fmod(_clock, 0.8) < 0.45:
		draw_rect(Rect2(26 + DotFont.width("STAR: " + _search, 2.0), 64, 10, 15), INK)
	var found := _found()
	if not found:
		_write("NOT FOUND", NAME.position, 2.0, Token.THREAT)
	for i in found.size():
		var r := _name_at(i)
		var over := hover.is_finite() and r.has_point(hover)
		if over or found[i] == _star:
			draw_rect(r, Color(INK, 0.22 if over else 0.12))
		_write(found[i], r.position + Vector2(4, 3), 2.0, INK if over or found[i] == _star else DIM)
	draw_line(Vector2(24, 382), Vector2(616, 382), Color(INK, 0.4), 1.5)
	if _star:
		_write(_star.to_upper(), Vector2(24, 394), 2.0, Token.WARM)
		_write("IN " + Charts.STARS[_star][2], Vector2(24, 418), 2.0, DIM)
		_write("ON CHART  " + "  ".join(Charts.with_star(_star)), Vector2(24, 442))
	if _can_send():
		_button(SEND, "send")
		_write("SEND", SEND.position + Vector2((SEND.size.x - DotFont.width("SEND", 2.0) + 2) * 0.5, 11))


func _draw_receiver() -> void:
	_write("RECEIVER  MHz", Vector2(34, 62), 2.0, DIM)
	var n := _digits()
	var good: bool = freq >= RANGE[0] and freq <= RANGE[1]
	for i in 5:
		var d := _digit_at(i)
		_write(str(n[i]), d.position + Vector2(7, 8), 6.0, INK if good else Token.THREAT)
		if i == _digit:
			draw_rect(Rect2(d.position.x + 6, d.end.y - 5, 30, 3), Color(INK, 0.7))
		for up: bool in [true, false]:
			var r := _digit_button(i, up).grow(-2)
			_button(r, "digit%d%s" % [i, "+" if up else "-"])
			_arrow(r.get_center(), Vector2.UP if up else Vector2.DOWN)
	draw_rect(Rect2(_digit_at(4).position + Vector2(-12, 44), Vector2(6, 6)), INK if good else Token.THREAT)
	if not good:
		_write("OUT OF RANGE  1000-1800", Vector2(34, 220), 2.0, Token.THREAT)

	_write("DISH 2", Vector2(320, 62), 2.0, DIM)
	var minutes := roundi(aim.x * 60.0) % 1440
	var arc := roundi(aim.y * 60.0)
	_write("RA", Vector2(320, 104), 2.0, DIM)
	_write("%02dh %02dm" % [minutes / 60, minutes % 60], Vector2(320, 124))
	_write("DEC", Vector2(320, 158), 2.0, DIM)
	_write("%s%02d %02d'" % ["-" if arc < 0 else "+", absi(arc) / 60, absi(arc) % 60], Vector2(320, 178))
	for way: String in STEER:
		_button(STEER[way], way)
		_arrow(STEER[way].get_center(), -WAYS[way])

	draw_rect(GRAPH, Color(INK, 0.03))
	for i in range(1, 8):
		draw_line(GRAPH.position + Vector2(GRAPH.size.x * i / 8.0, 0), GRAPH.position + Vector2(GRAPH.size.x * i / 8.0, GRAPH.size.y), Color(INK, 0.1), 1.0)
	draw_rect(GRAPH, Color(INK, 0.35), false, 1.5)
	var pts := PackedVector2Array()
	for i in _trace.size():
		pts.append(GRAPH.position + Vector2(i * GRAPH.size.x / (_trace.size() - 1.0), GRAPH.size.y - 8 - _trace[i] * (GRAPH.size.y - 20)))
	draw_polyline(pts, INK, 2.0, true)
	var text := "NO CARRIER"
	var color := Color(DIM, 1.0 if fmod(_clock, 1.2) < 0.7 else 0.4)
	if state != "on":
		text = "LOCKED  " + Receiver.FREQ
		color = Token.WARM
	elif _lock > 0.2:
		text = "LOCKING" + ".".repeat(int(_lock * 4.0) % 4)
		color = Token.WARM
	elif strength() > 0.02:
		text = "WEAK SIGNAL"
		color = INK
	_write(text, Vector2(24, 432), 2.0, color)


func _arrow(at: Vector2, way: Vector2) -> void:
	var side := way.orthogonal()
	draw_colored_polygon(PackedVector2Array([at + way * 7, at - way * 5 + side * 8, at - way * 5 - side * 8]), INK)
