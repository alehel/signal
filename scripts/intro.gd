class_name Intro
extends Control
## The opening. It is dark, and a phone starts to ring. The light comes on, and you
## are standing in the station at night, free to walk around. Answer the phone, and
## someone tells you what hobbyists are talking about. Use the computer, and you sit down
## at it, and look for the signal (see console.gd). You can get up again at any time: to
## fetch what the printer has printed, and to read the star chart. Once you have the
## signal, you lean into the screen, and the game begins on it.
##
## You can also make the bed, in two goes, and turn the lamps and the ceiling light on and off.
## The door behind you leads to the stairs, and those to the roof, where you can look at the stars.
##
## Phases: "dark" (the phone rings), "light" (the light comes on), "roam" (you walk
## around), "pick up" (you lift the handset to your ear), "talk" (the call; you can move
## as far as the cord lets you), "hang up" (you put the handset down), "roam" again, "sit", "console" (you are at the
## computer), "stand" (you get up), and at last "zoom" and "reveal". In "tidy", the
## pillows or the quilt move to their place. The computer can be used without answering
## the phone. Everything is used from where you stand, as long as it is within reach.
## skip() jumps to the reveal, where the game comes up on the monitor.

signal finished

const SPEAKER := "DR. MOE"
const LINES := [
	"Are you up? Have you seen the board tonight?",
	"Amateurs. A handful of them, and they all hear the same thing.",
	"It's probably nothing. But you're the one with the big dish.",
	"Take a look, would you?",
]
const LETTERS_PER_SEC := 38.0
const GAME_BG := Color(0.0196, 0.051, 0.047)

const EYES := 1.64             ## Height of your eyes when standing.
const START := Vector2(-0.35, 3.6)  ## Where you start: just out of bed, with a clear view of the phone. On the floor: x and z.
const REACH := 1.25            ## How close, along the floor, something must be for you to use it.
const STOPS := {               ## Where --autoplay stands to use things.
	"phone": Vector2(-0.66, 0.82), "bed": Vector2(-1.0, 2.75), "computer": Vector2(0.62, 1.35),
	"ceiling light": Vector2(Station.SWITCH_AT.x - 0.06, 3.95), "desk lamp": Vector2(-0.85, 0.75), "bed lamp": Vector2(-0.97, 3.95), "printer": Vector2(-1.7, 0.75), "door": Vector2(Station.DOOR_X, 4.2)}
const FLOOR := Rect2(-2.3, 0.7, 4.6, 3.6)  ## Where you can walk: clear of the walls and all but the chair, the bed and the night stand.
const CHAIR := Vector2(0.0, 0.98)
const CHAIR_ROOM := 0.56       ## How close to the middle of the chair you can get.
const BED_CORNER := Vector2(-1.4, 2.38)  ## You can't be both left of this and behind it.
const STAND_CORNER := Vector2(-0.98, 4.04)  ## The same for the night stand.
const PATH := Vector2(0.44, 0.96)  ## Where you can walk on the stairs and through the doors at both ends: x.
const SWING := 5.72            ## On the stairs, the door swings as far as this: z.
const ROOF := Rect2(-2.55, -0.4, 5.1, 14.65)  ## Where you can walk on the roof, apart from the next.
const STAIRHOUSE := Rect2(-0.22, 6.2, 1.84, 5.25)
const DOOR_FREE := 2.0         ## The door falls shut once you are this far from it.
const HIGHEST := 1.5           ## How far up you can look, in radians: almost straight up.
const SPEED := 1.5             ## Metres per second.
const TURN_SPEED := 1.7        ## Radians per second, with the arrow keys.
const STEP := 0.72             ## Metres between footsteps.
const LOOK_SPEED := 0.0018     ## Radians per pixel that the mouse moves.
const POINTER_LIT := Color("ff8126")  ## Stronger than Token.WARM, which is lost in the lamplight.
const RING_EVERY := 4.0
const DARK_SEC := 2.2          ## Until the light is switched on: long enough to hear one ring.
const LIFT_SEC := 0.65         ## For the handset to get from the phone to your ear, or back.
const TIDY_SEC := [1.3, 0.9]   ## For the pillows to get to their place, and then the quilt.
const PHONE := Vector2(Station.CORD_JACK.x, Station.CORD_JACK.z)
const CORD_REACH := 1.2        ## How far from the phone you can go with the handset, along the floor, and pick it up from.

const SEAT := Vector3(0.0, 1.40, 0.72)  ## High enough to see the dish over the monitor.
const GLANCE := Vector3(0.0, -0.125, 0.0)  ## From the glass to where you look once seated, so the desk is in view.
const SIT_SEC := 2.2
const STAND_SEC := 1.0
const PRINT_SEC := 4.4
const AWAY := 0.75             ## How far you must look away from the monitor for a click to mean you get up, in radians.
const ZOOM_SEC := 3.2
const REVEAL_SEC := 1.6

var main: Main
var synth: Synth
var crt: Crt
var room: Room
var sky: Starfield
var autoplay := false

var _phase := "dark"
var _t := 0.0          ## Seconds into the phase.
var _clock := 0.0
var _line := -1
var _letters := 0.0
var _shot_done := {}
var _chores := ["bed lamp", "ceiling light", "desk lamp", "ceiling light"]  ## Lights left for --autoplay.

var _at := START
var _place := "room"       ## Where that is: in the "room", on the "stairs" or on the "roof", which is above the room.
var _strolled := false     ## Whether --autoplay has been to the roof,
var _strolling := false    ## and whether it is there now.
var _yaw := 0.0            ## 0 faces the desk; positive is to the left.
var _pitch := 0.0
var _gaze := Vector3.INF   ## Something --autoplay turns your head towards, or INF.
var _goal := Vector2.INF   ## Where you are walking to by yourself, or INF.
var _errand := ""          ## What --autoplay will use when it gets there.
var _pace := 0.0           ## 0 standing, 1 walking.
var _walked := 0.0         ## Metres, for the footsteps.
var _from := Vector3.ZERO  ## Where your eyes were when you began to sit down.
var _answered := false
var _next_ring := 0.5
var _by_keys := false      ## Whether you look around with the arrow keys, and not the mouse.
var _over := 0.0           ## How lit the pointer is: 1 on something you can use.

var _old_msaa: Viewport.MSAA
var _coarser := 1.0        ## Less than 1 on a computer that can't keep up.

var _station: Station
var _camera: Camera3D
var _scan_view: SubViewport
var _console: Console
var _printing := -1.0      ## Seconds since the printer started, or -1. INF once you have the page.
var _shade: ColorRect
var _dimming: Control      ## Darkens the room, but not the monitor, while you lean in.
var _prepared := false     ## The still of the room is being drawn; see room.gd.
var _dimmed := 0.0         ## How far that is, 0 to 1.
var _box: PanelContainer
var _text: Label
var _more: Label
var _pointer: Control      ## The dot in the middle of the view.


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_old_msaa = get_viewport().msaa_3d
	get_viewport().msaa_3d = Viewport.MSAA_4X
	rescale()
	crt.visible = false

	_scan_view = SubViewport.new()
	_scan_view.size = Vector2i(Console.SIZE) * 2
	_scan_view.disable_3d = true
	_scan_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_scan_view)
	var bg := ColorRect.new()
	bg.color = GAME_BG
	bg.size = _scan_view.size
	_scan_view.add_child(bg)
	_console = Console.new()
	_console.synth = synth
	_console.scale = Vector2(2, 2)
	_console.dialled.connect(_on_dialled)
	_console.print_asked.connect(_print)
	_console.locked.connect(_enter.bind("zoom"))
	_scan_view.add_child(_console)

	_station = room.station
	_station.show_on_screen(_scan_view.get_texture())
	_station.chair.rotation.y = deg_to_rad(-65)
	_camera = Camera3D.new()
	_camera.near = 0.02
	_camera.far = 500.0
	add_child(_camera)
	_camera.make_current()

	_dimming = Control.new()
	_dimming.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dimming.draw.connect(_draw_dimming)
	add_child(_dimming)
	_shade = ColorRect.new()
	_shade.color = Color.BLACK
	_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_shade)
	_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_build_dialog()
	_pointer = Control.new()
	_pointer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pointer.modulate.a = 0.0
	_pointer.draw.connect(_draw_pointer)
	add_child(_pointer)
	_face(Vector3(-0.1, 1.35, -0.7), 1.0)
	_place_camera()
	# Right away, and not when the light comes on: a browser only allows it soon after a click.
	hold_mouse()


func _exit_tree() -> void:
	_free_mouse()
	get_viewport().msaa_3d = _old_msaa
	get_viewport().scaling_3d_scale = 1.0


func has_room() -> bool:
	return _station != null


## Makes the room cheaper to draw; see quality.gd.
func lighten(level: int) -> void:
	_station.lighten()
	get_viewport().msaa_3d = Viewport.MSAA_2X
	if level > 1:
		_coarser = 0.65
		rescale()


## Fits the room's resolution to the window and the settings.
func rescale() -> void:
	get_viewport().scaling_3d_scale = Quality.room_scale(get_viewport()) * _coarser


func _build_dialog() -> void:
	_box = PanelContainer.new()
	_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.03, 0.07, 0.065, 0.93)
	sb.border_color = Color("3b6459")
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 24
	sb.content_margin_right = 24
	sb.content_margin_top = 16
	sb.content_margin_bottom = 16
	_box.add_theme_stylebox_override("panel", sb)
	add_child(_box)
	var rows := VBoxContainer.new()
	rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rows.add_theme_constant_override("separation", 6)
	_box.add_child(rows)
	var who := Label.new()
	who.text = SPEAKER
	who.add_theme_font_size_override("font_size", 14)
	who.add_theme_color_override("font_color", Token.WARM)
	rows.add_child(who)
	_text = Label.new()
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	_text.add_theme_font_size_override("font_size", 22)
	_text.add_theme_color_override("font_color", Token.INK)
	_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rows.add_child(_text)
	_more = Label.new()
	_more.text = "▼"
	_more.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_more.add_theme_font_size_override("font_size", 14)
	_more.add_theme_color_override("font_color", Token.WARM)
	rows.add_child(_more)
	_box.modulate.a = 0.0


## Takes the mouse for looking around, while there is a room to look at. In a browser
## this can be refused; then the next click tries again.
func hold_mouse() -> void:
	if _station and not autoplay:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _free_mouse() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


static func _has_mouse() -> bool:
	return Input.mouse_mode == Input.MOUSE_MODE_CAPTURED


## The mouse: moving it looks around, a click uses or walks. If it is free, a click only
## takes it back. Also E, which uses what you point at. Returns whether the event was for us.
func handle(event: InputEvent) -> bool:
	var button := event as InputEventMouseButton
	if button and button.button_index == MOUSE_BUTTON_LEFT:
		if button.pressed:
			if _has_mouse():
				_click()
			else:
				hold_mouse()
		else:
			_console.release()
		return true
	var motion := event as InputEventMouseMotion
	if motion:
		# On the way to use something, your head turns towards it by itself.
		if _has_mouse() and (_can_walk() or _phase == "console") and not _errand:
			_by_keys = false
			_turn(-motion.screen_relative.x * LOOK_SPEED, -motion.screen_relative.y * LOOK_SPEED)
		return true
	var key := event as InputEventKey
	if key and _phase == "console" and _console.type(key):
		return true
	if key and key.pressed and not key.echo and key.physical_keycode == KEY_E and (_can_walk() or _phase == "console"):
		tap()
		return true
	return false


func _click() -> void:
	if _phase in ["talk", "console"]:
		tap()
	elif _phase == "roam":
		var thing := _target()
		if thing:
			_use(thing)
			return
		var spot := _spot_ahead()
		if spot.is_finite():
			_goal = spot


## Space, Enter or E: use what you point at. During the call, or for a tap then:
## finish the line being typed, or go on to the next.
func tap() -> void:
	if _phase == "roam":
		var thing := _target()
		if thing:
			_use(thing)
		return
	if _phase == "console":
		var at := _on_glass()
		if OS.is_stdout_verbose():
			print("click at the computer: %s on '%s', %s, %s" % [at, _console.button_at(at), _console.state, _console.tab])
		if at.is_finite():
			_console.press(at)
		elif absf(angle_difference(_yaw, 0.0)) > AWAY:
			_enter("stand")
		return
	if _phase != "talk" or _line < 0:
		return
	if _letters < _text.text.length():
		_letters = _text.text.length()
	elif _line + 1 < LINES.size():
		_say(_line + 1)
	else:
		_enter("hang up")


func skip() -> void:
	if _phase != "reveal":
		_enter("reveal")


func _say(i: int) -> void:
	_line = i
	_letters = 0.0
	_text.text = LINES[i]
	_text.visible_characters = 0


func _enter(phase: String) -> void:
	_phase = phase
	_t = 0.0
	match phase:
		"light":
			_click_switch(true)
		"pick up":
			_answered = true  # no more ringing
			_station.phone = "call"
			# Off the cradle, and the hook clicks.
			synth.tone(196.0, 0.04, "tri", 0.10)
			synth.tone(1100.0, 0.03, "tri", 0.05, 0.09)
		"tidy":
			if _station.bed_made == 0:
				# A soft pat as each pillow lands.
				for i in 3:
					synth.tone([73.4, 69.3, 82.4][i], 0.12, "tri", 0.11, Station.PILLOW_LANDS[i] * TIDY_SEC[0] - 0.08)
			else:
				# Two, to smooth it out.
				synth.tone(73.4, 0.12, "tri", 0.12, TIDY_SEC[1] - 0.2)
				synth.tone(65.4, 0.14, "tri", 0.10, TIDY_SEC[1] - 0.03)
		"sit":
			_from = _eyes()
			synth.tone(82.4, 0.2, "tri", 0.1, 1.1)  # the chair takes your weight
		"console":
			var to := _angles(SEAT, Station.SCREEN_AT + GLANCE)
			_yaw = to.x
			_pitch = to.y
			_console.wake()
		"stand":
			_console.release()
			_console.keys = Vector2.ZERO
			_from = _eyes()
			synth.tone(98.0, 0.12, "tri", 0.08)
		"reveal":
			_pointer.visible = false
			# The monitor is now nearly as high as the window. The room around it becomes a
			# still, and the game's own monitor effect takes over.
			_box.visible = false
			_console.set_process(false)  # or it would hiss once more
			synth.hiss(0.0)
			main.sheet.give_thread()  # you may have come here without it
			main.sheet.close_sheet()
			main.receiver.status = "locked"
			Room.face_glass(_camera, get_viewport_rect().size)
			room.surround()
			_station.aim_dish(Console.TARGET)
			_station.feed(0.0)
			_station = null
			main.glass.whole = false
			_scan_view.queue_free()
			_dimming.visible = false
			_shade.color = GAME_BG
			crt.visible = true
			crt.power = 1.0
			crt.glitch(0.8)
			_free_mouse()
			sky.visible = true
			main.receiver.visible = true
			sky.r = 0.0
			sky.glow = 0.0
			sky.set_mode("hint", 1.5)


## The click of the switch by the door, and the tube when it catches (see Station.strike()).
func _click_switch(on: bool) -> void:
	synth.tone(1568.0 if on else 1318.5, 0.03, "tri", 0.12)
	synth.tone(392.0 if on else 329.6, 0.04, "tri", 0.12, 0.02)
	if on:
		synth.tone(2637.0, 0.05, "sin", 0.03, 0.15)
		synth.tone(2637.0, 0.05, "sin", 0.04, 0.6)


func _process(delta: float) -> void:
	_t += delta
	_clock += delta
	if _station:
		_shade.color.a = _darkness()
		if _phase != "talk":
			_box.modulate.a = move_toward(_box.modulate.a, 0.0, delta * 4.0)
		_ring()
		_feed(delta)
		_console.seated = _phase == "console"
		_station.beat = _console.beat() * _console.strength() if _console.is_on() else 0.0
		_station.aim_dish(_console.aim)
		_walk(delta)
		_tend_door(delta)
		_show_pointer(delta)
	match _phase:
		"dark":
			_shot_at(1.0, "00a-intro-dark")
			if _t >= DARK_SEC and _station.warm:
				_enter("light")
		"light":
			if _t >= Station.STRIKE_SEC:
				_enter("roam")
		"roam":
			if not _answered:
				_shot_at(2.6, "00a-intro-room")
			if autoplay and (_answered or _t > 3.0) and not _errand and not _strolling:
				if _answered:
					_play_on()
				else:
					_visit("phone")
		"tidy":
			_tidy()
		"pick up":
			_shot_at(LIFT_SEC * 0.5, "00b-intro-lift")
			if _t >= LIFT_SEC:
				_enter("talk")
		"hang up":
			if _t >= LIFT_SEC:
				_station.phone = "idle"
				# One end lands before the other.
				synth.tone(146.8, 0.05, "tri", 0.12)
				synth.tone(123.5, 0.06, "tri", 0.12, 0.07)
				_enter("roam")
				_shot_at(0.0, "00b-intro-hung-up")
		"talk":
			_talk(delta)
		"sit":
			if _t >= SIT_SEC:
				_enter("console")
		"console":
			var way := Input.get_vector("ui_left", "ui_right", "ui_down", "ui_up")
			_console.keys = way
			if not autoplay:
				_console.hover = _on_glass()
			for k in [KEY_W, KEY_A, KEY_S, KEY_D]:
				if Input.is_physical_key_pressed(k):
					_enter("stand")
					break
		"stand":
			if _t >= STAND_SEC:
				_enter("roam")
		"zoom":
			var k := minf(1.0, _t / ZOOM_SEC)
			_dimmed = smoothstep(0.0, 0.85, k)
			_console.modulate.a = 1.0 - smoothstep(0.6, 0.95, k)
			_station.set_glass_fade(smoothstep(0.7, 1.0, k))
			_shot_at(ZOOM_SEC * 0.5, "00d-intro-zoom")
			_shot_at(ZOOM_SEC * 0.98, "00d-intro-close")
			if _prepared:
				_enter("reveal")
			elif k >= 1.0:
				_prepared = true
				room.prepare()
		"reveal":
			_shade.color.a = 1.0 - smoothstep(0.0, REVEAL_SEC, _t)
			if _t >= REVEAL_SEC:
				finished.emit()
				queue_free()
				set_process(false)
				return
	if _station:
		_place_camera()
		if _dimmed > 0.0:
			_dimming.queue_redraw()
	_layout()


## How black the view is, 0 to 1.
func _darkness() -> float:
	match _phase:
		"dark":
			return 1.0
		"light":
			return 1.0 - Station.strike(_t)
	return 0.0


## How far the handset is from the phone (0) to your ear (1).
func _lifted() -> float:
	match _phase:
		"pick up":
			return smoothstep(0.0, LIFT_SEC, _t)
		"talk":
			return 1.0
		"hang up":
			return 1.0 - smoothstep(0.0, LIFT_SEC, _t)
	return 0.0


func _talk(delta: float) -> void:
	if _line < 0:
		if _t > 0.6:
			_say(0)
		return
	_box.modulate.a = move_toward(_box.modulate.a, 1.0, delta * 4.0)
	var total := _text.text.length()
	var before := int(_letters)
	_letters = minf(_letters + delta * LETTERS_PER_SEC, total)
	var now := int(_letters)
	_text.visible_characters = now
	# A muffled telephone voice: one short tone every few letters.
	if now / 3 != before / 3 and now < total and _text.text[now] != " ":
		synth.tone([196.0, 220.0, 233.1, 207.7][now % 4], 0.06, "tri", 0.05)
	_more.modulate.a = 1.0 if now == total and fmod(_clock, 0.9) < 0.55 else 0.0
	if now == total and _line == 1:
		_shot_at(0.0, "00b-intro-talk")
	if autoplay:
		if now < total:
			_t = 0.0
		elif _t > 1.2:
			_t = 0.0
			tap()


## What --autoplay does after the call: makes the bed, turns every light off, and the ceiling
## light on again, and sits down.
func _play_on() -> void:
	if _station.bed_made < 2:
		_visit("bed")
	elif _chores.is_empty() and not _strolled:
		_strolled = true
		_stroll()
	elif _chores.is_empty():
		if _printing < 0.0:
			_visit("computer")
			_work()
		elif is_finite(_printing):
			_visit("printer")
		elif _t > 2.0:
			_visit("computer")
	elif _t > 1.5:
		_shot_at(0.0, "00b-intro-lights%d" % _chores.size())
		_t = 0.0
		_visit(_chores.pop_front())


## The way --autoplay takes to the roof, and back.
func _stroll() -> void:
	_strolling = true
	_visit("door")
	while not _station.is_passable():
		await _pause(0.1)
	_shot_once("00b-stairs-door")
	# [where to go, where to look from there, the name of a picture]
	var x := Station.DOOR_X
	for leg: Array in [[Vector2(x, 5.5), Vector3(x, 2.6, 9.0), "00b-stairs-up"], [Vector2(x, 10.6), Vector3(x, 5.4, 14.0), "00b-stairs-out"],
			[Vector2(x, 12.6), Vector3(x, 14.0, 20.0), "00b-roof-north"], [Vector2(x, 12.8), Vector3(x, 4.6, 9.0), "00b-roof-stairhouse"],
			[Vector2(1.9, 4.0), Vector3(0.0, 5.0, -9.0), "00b-roof-south"], [Vector2(1.9, -0.4), Vector3(-6.0, 9.0, -20.0), "00b-roof-moon"],
			[Vector2(-2.0, -0.4), Vector3(-12.0, 0.0, -14.0), "00b-roof-down"], [Vector2(-2.0, 9.0), Vector3(-20.0, 22.0, 9.0), "00b-roof-west"],
			[Vector2(x, 7.5), Vector3(x, 1.0, 4.7), "00b-stairs-down"], [Vector2(x, Station.DOORWAY + 1.1), Vector3(x, 1.0, 4.7), "00b-stairs-back"]]:
		_goal = leg[0]
		while _goal.is_finite():
			await _pause(0.05)
		_gaze = leg[1]
		while _gaze.is_finite():
			await _pause(0.05)
		await _pause(0.5)
		_shot_once(leg[2])
	assert(_things() == ["door"])
	_use("door")
	while not _station.is_passable():
		await _pause(0.1)
	_goal = Vector2(x, 3.9)
	while _goal.is_finite():
		await _pause(0.05)
	assert(_place == "room")
	_strolling = false


## What --autoplay does at the computer: prints the thread and gets up for it, and then
## finds the signal.
func _work() -> void:
	while not _console.is_on():
		await _pause(0.2)
		if _console.state == "boot":
			_shot_once("00c-computer-boot")
	await _pause(1.0)
	_shot_once("00c-computer-board")
	_console.press(Console.PRINT.get_center())
	await _pause(PRINT_SEC + 0.5)
	_enter("stand")
	while is_finite(_printing) or _phase != "console":
		await _pause(0.2)
	main.sheet.close_sheet()
	_console.press(Console.TABS.receiver.get_center())
	for d in str(Console.FREQ):
		var key := InputEventKey.new()
		key.keycode = (KEY_0 + int(d)) as Key
		key.pressed = true
		_console.type(key)
		await _pause(0.2)
	_shot_once("00c-computer-tuned")
	for way: String in ["right", "up"]:
		_console.press(Console.STEER[way].get_center())
		while _console.aim.x > Console.TARGET.x + 0.2 if way == "right" else _console.aim.y < Console.TARGET.y - 2.0:
			await _pause(0.02)
		_console.release()
		await _pause(0.6)
	_shot_once("00c-computer-near")
	_console.aim = Console.TARGET + Vector2(0.02, 0.2)
	await _console.locked
	_shot_once("00c-computer-locked")


func _pause(sec: float) -> void:
	await get_tree().create_timer(sec, false).timeout


func _shot_once(shot_name: String) -> void:
	_shot_at(-1.0, shot_name)


## Walks up to something, and then uses it.
func _visit(thing: String) -> void:
	_errand = thing
	_goal = STOPS[thing]
	_gaze = _middle(thing)


## Tidying the bed.
func _tidy() -> void:
	var part: float = _t / TIDY_SEC[_station.bed_made]
	_station.make_bed(part)
	if part >= 0.5:
		_shot_at(0.0, "00b-intro-tidy%d" % _station.bed_made)
	if part >= 1.0:
		_shot_at(0.0, "00b-intro-bed%d" % _station.bed_made)
		_enter("roam")


## The phone rings until you answer it, louder the closer you are.
func _ring() -> void:
	if _answered or _clock < _next_ring:
		return
	_next_ring = _clock + RING_EVERY
	_station.ring()
	synth.ring((0.12 if _place == "room" else 0.03) / maxf(1.0, _at.distance_to(PHONE) * 0.6))


## The modem needs the line, so a phone that you didn't answer goes quiet.
func _on_dialled() -> void:
	_answered = true
	_station.phone = "idle"


func _print() -> void:
	_printing = 0.0
	synth.printer(PRINT_SEC)


## The page rises out of the printer, a line at a time, until you tear it off.
func _feed(delta: float) -> void:
	if _printing < 0.0 or not is_finite(_printing):
		return
	_printing += delta
	_station.feed(snappedf(minf(1.0, _printing / PRINT_SEC), 1.0 / 36.0))


## Where you point on the monitor's glass, in the console's own measure, or INF.
func _on_glass() -> Vector2:
	var from := _camera.position
	var ray := _direction(_yaw, _pitch)
	if ray.z > -0.01:
		return Vector2.INF
	var p := from + ray * ((Station.SCREEN_AT.z - from.z) / ray.z) - Station.SCREEN_AT
	var at := Vector2(p.x / Station.SCREEN_SIZE.x + 0.5, 0.5 - p.y / Station.SCREEN_SIZE.y)
	return at * Console.SIZE if Rect2(0, 0, 1, 1).has_point(at) else Vector2.INF


# --- walking ---

func _can_walk() -> bool:
	return _phase in ["roam", "talk"]


func _walk(delta: float) -> void:
	var before := _at
	var speed := SPEED * (0.75 if _on_steps() else 1.0)
	if _can_walk():
		var steer := _steer(delta)
		if steer != Vector2.ZERO:
			_goal = Vector2.INF
			_errand = ""
			_gaze = Vector3.INF
			var to := _clear(_at + steer * speed * delta)
			if _phase == "talk":
				to = _tethered(to)
			_at = to
		elif _goal.is_finite():
			_at = _clear(_at.move_toward(_way_to(_goal), speed * delta))
			if _at.distance_to(_goal) < 0.02:
				_goal = Vector2.INF
		if _gaze.is_finite() and _face(_gaze, 1.0 - exp(-4.0 * delta)):
			_gaze = Vector3.INF
		if _errand and not _goal.is_finite() and not _gaze.is_finite():
			var thing := _errand
			_errand = ""
			assert(_in_reach(thing))
			_use(thing)
	match _place:
		"room":
			if _at.y > Station.DOORWAY:
				_place = "stairs"
		"stairs":
			if _at.y < Station.DOORWAY:
				_place = "room"
			elif _at.y > Station.EXIT:
				_place = "roof"
		"roof":
			# Not beside the stairhouse, only through its door.
			if _at.y < Station.EXIT and _at.x > STAIRHOUSE.position.x + 0.1 and _at.x < STAIRHOUSE.end.x - 0.1 and _at.y > STAIRHOUSE.position.y + 0.1:
				_place = "stairs"
	var moved := _at.distance_to(before)
	_pace = move_toward(_pace, minf(1.0, moved / maxf(delta * SPEED, 0.0001)), delta * 5.0)
	if floorf((_walked + moved) / STEP) > floorf(_walked / STEP):
		synth.tone(62.0 if int(_walked / STEP) % 2 else 55.0, 0.12, "tri", 0.16)
	_walked += moved


## Which way the keys say to walk, on the floor. Left and right arrow turn you instead.
func _steer(delta: float) -> Vector2:
	var turn := Input.get_axis("ui_right", "ui_left")
	if turn:
		_turn(turn * TURN_SPEED * delta, 0.0)
	var ahead := float(Input.is_physical_key_pressed(KEY_W) or Input.is_action_pressed("ui_up")) \
		- float(Input.is_physical_key_pressed(KEY_S) or Input.is_action_pressed("ui_down"))
	var side := float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A))
	# Not W A S D: those go with the mouse.
	if turn or Input.is_action_pressed("ui_up") or Input.is_action_pressed("ui_down"):
		_by_keys = true
	return Vector2(side, -ahead).normalized().rotated(-_yaw)


func _on_steps() -> bool:
	return _place == "stairs" and Station.climb(_at.y) > 0.0 and Station.climb(_at.y) < Station.ROOF


## Height of the floor in one of the places you can be.
static func _floor_at(place: String, z: float) -> float:
	return {"room": 0.0, "stairs": Station.climb(z), "roof": Station.ROOF}[place]


## Where your eyes are when you stand.
func _eyes() -> Vector3:
	return Vector3(_at.x, EYES + _floor_at(_place, _at.y), _at.y)


## The door falls shut behind you. If it opens while you stand behind it, you step back.
func _tend_door(delta: float) -> void:
	if _station.is_door_open() and _at.distance_to(Vector2(Station.DOOR_X, Station.DOORWAY)) > DOOR_FREE:
		_station.open_door(false)
	if _place == "stairs" and _station.is_door_open() and not _station.is_passable() and _at.y < SWING:
		_at.y = move_toward(_at.y, SWING, delta * 2.5)
	if _station.tend_door(delta, _place != "room"):
		synth.tone(61.7, 0.16, "tri", 0.16)
		synth.tone(932.3, 0.03, "tri", 0.05, 0.03)  # the latch
	_station.outdoors = {"room": 0.0, "stairs": smoothstep(7.0, Station.EXIT, _at.y), "roof": 1.0}[_place]


## Where you point at the floor, the steps or the roof, or the nearest place to that where you
## can stand. INF for nowhere. Follows your gaze through the doors, but not through walls.
func _spot_ahead() -> Vector2:
	var place := _place
	var p := _camera.position
	var ray := _direction(_yaw, _pitch) * 0.05
	for i in 1600:
		var last := p
		p += ray
		var beside := absf(p.x - Station.DOOR_X) > Station.DOOR.x * 0.5
		var hit := false
		match place:
			"room":
				if p.z > Station.DOORWAY:
					if beside or p.y > Station.DOOR.y or not _station.is_passable():
						hit = true
					else:
						place = "stairs"
			"stairs":
				if p.z < Station.DOORWAY:
					if beside or p.y > Station.DOOR.y or not _station.is_passable():
						hit = true
					else:
						place = "room"
				elif p.z > Station.EXIT:
					if beside or p.y > Station.ROOF + Station.EXIT_HIGH:
						hit = true
					else:
						place = "roof"
				elif p.x < Station.WELL.x or p.x > Station.WELL.y:
					hit = true
				elif p.y > Station._stair_ceiling(p.z):
					return Vector2.INF
			"roof":
				if Station.STAIRHOUSE.has_point(Vector2(p.x, p.z)) and p.y < Station.ROOF + 2.4:
					if last.z < Station.EXIT or beside or p.y > Station.ROOF + Station.EXIT_HIGH:
						hit = true
					else:
						place = "stairs"
		if hit and ray.y >= 0.0:
			return Vector2.INF
		if hit or p.y <= _floor_at(place, p.z):
			var at := Vector2(p.x, p.z)
			match place:
				"stairs":
					return at.clamp(Vector2(PATH.x, _landing()), Vector2(PATH.y, Station.EXIT))
				"roof":
					return _clear_roof(at)
			return _clear_room(at)
	return Vector2.INF


## How near the door you can stand on the stairs: right up to it, or through it.
func _landing() -> float:
	return FLOOR.end.y if _station.is_passable() else Station.DOORWAY + 0.3


## The nearest place to `p` where there is room to stand, for a step from where you are.
func _clear(p: Vector2) -> Vector2:
	match _place:
		"room":
			# In the doorway you can't step aside.
			if _at.y > FLOOR.end.y:
				p.x = clampf(p.x, PATH.x, PATH.y)
			if p.y > FLOOR.end.y and _station.is_passable() and p.x >= PATH.x and p.x <= PATH.y:
				return p
			return _clear_room(p)
		"stairs":
			return Vector2(clampf(p.x, PATH.x, PATH.y), maxf(p.y, _landing()))
	if _at.y < STAIRHOUSE.end.y and _at.x >= PATH.x and _at.x <= PATH.y and _at.y > Station.EXIT - 0.01:
		p.x = clampf(p.x, PATH.x, PATH.y)
	if p.y > Station.EXIT - 0.3 and p.y < STAIRHOUSE.end.y and p.x >= PATH.x and p.x <= PATH.y:
		return p
	return _clear_roof(p)


## The same on the roof, away from the parapet and the stairhouse.
static func _clear_roof(p: Vector2) -> Vector2:
	p = p.clamp(ROOF.position, ROOF.end)
	var house := STAIRHOUSE
	if not house.has_point(p):
		return p
	var gaps := [p.x - house.position.x, house.end.x - p.x, p.y - house.position.y, house.end.y - p.y]
	match gaps.find(gaps.min()):
		0:
			p.x = house.position.x
		1:
			p.x = house.end.x
		2:
			p.y = house.position.y
		3:
			p.y = house.end.y
	return p


## And in the room.
static func _clear_room(p: Vector2) -> Vector2:
	p = p.clamp(FLOOR.position, FLOOR.end)
	# The bed first: stepping out from it can lead to the night stand, but not back.
	for corner: Vector2 in [BED_CORNER, STAND_CORNER]:
		if p.x < corner.x and p.y > corner.y:
			if corner.x - p.x < p.y - corner.y:
				p.x = corner.x
			else:
				p.y = corner.y
	var out := p - CHAIR
	if out.length() >= CHAIR_ROOM:
		return p
	p = CHAIR + (out.normalized() if out else Vector2.DOWN) * CHAIR_ROOM
	if p.y < FLOOR.position.y:
		# Pushed against the desk: stand beside the chair.
		var dy := FLOOR.position.y - CHAIR.y
		p = Vector2(CHAIR.x + (1.0 if out.x >= 0.0 else -1.0) * sqrt(CHAIR_ROOM * CHAIR_ROOM - dy * dy), FLOOR.position.y)
	return p


## The nearest place to `p` that the cord of the phone reaches, or where you are.
func _tethered(p: Vector2) -> Vector2:
	p = _clear(PHONE + (p - PHONE).limit_length(CORD_REACH))
	return p if p.distance_to(PHONE) <= CORD_REACH + 0.001 else _at


## Where to head for to reach `goal`: straight there, or past the bed or the chair if
## one is in the way. Through the doors you go straight.
func _way_to(goal: Vector2) -> Vector2:
	match _place:
		"stairs":
			return goal if goal.x >= PATH.x and goal.x <= PATH.y else Vector2(Station.DOOR_X, goal.y)
		"roof":
			return _way_round(goal)
	if _at.y > FLOOR.end.y - 0.02 and goal.y > FLOOR.end.y and _at.x >= PATH.x and _at.x <= PATH.y:
		return goal
	if _at.y > FLOOR.end.y:
		return Vector2(_at.x, FLOOR.end.y - 0.05)
	if goal.y > FLOOR.end.y:
		goal = Vector2(Station.DOOR_X, FLOOR.end.y)
	if (_at.y > BED_CORNER.y) != (goal.y > BED_CORNER.y):
		# Where the straight line passes the foot of the bed.
		var x := lerpf(_at.x, goal.x, (BED_CORNER.y - _at.y) / (goal.y - _at.y))
		if x < BED_CORNER.x - 0.001:
			goal = BED_CORNER
	var near := Geometry2D.get_closest_point_to_segment(CHAIR, _at, goal)
	if near.distance_to(CHAIR) >= CHAIR_ROOM - 0.01:
		return goal
	# You can't get between the chair and the desk, so always go round behind it.
	# Angles are from straight behind the chair, so they never need to wrap.
	var here := _at - CHAIR
	var there := goal - CHAIR
	var sense := signf(atan2(there.x, there.y) - atan2(here.x, here.y))
	var past := asin(minf(1.0, (CHAIR_ROOM + 0.02) / here.length()))
	return _at + (-here.normalized()).rotated(sense * past) * maxf(0.1, here.length() * cos(past))


## The same on the roof, where only the stairhouse is in the way.
func _way_round(goal: Vector2) -> Vector2:
	var house := STAIRHOUSE
	var front := Vector2(Station.DOOR_X, house.end.y)
	if _at.y < house.end.y and _at.x >= PATH.x and _at.x <= PATH.y and _at.y >= Station.EXIT - 0.01:
		return goal if goal.x >= PATH.x and goal.x <= PATH.y else Vector2(_at.x, house.end.y + 0.01)
	if house.grow(-0.01).has_point(goal):
		if _at.distance_to(front) < 0.05:
			return goal
		goal = front
	if not _is_behind_house(_at, goal):
		return goal
	# By way of a corner: the one you can see that makes the way shortest. A little outside it, to get past.
	house = house.grow(0.05)
	var corners := [house.position, Vector2(house.end.x, house.position.y), house.end, Vector2(house.position.x, house.end.y)]
	var best := goal
	var least := INF
	for i in 4:
		var c: Vector2 = corners[i]
		if _at.distance_to(c) < 0.03 or _is_behind_house(_at, c):
			continue
		var rest := c.distance_to(goal)
		if _is_behind_house(c, goal):
			rest = INF
			for k: int in [(i + 1) % 4, (i + 3) % 4]:
				rest = minf(rest, c.distance_to(corners[k]) + corners[k].distance_to(goal))
		if _at.distance_to(c) + rest < least:
			least = _at.distance_to(c) + rest
			best = c
	return best


## Whether the stairhouse is between two places on the roof.
static func _is_behind_house(a: Vector2, b: Vector2) -> bool:
	var house := STAIRHOUSE.grow(-0.02)
	var corners := [house.position, Vector2(house.end.x, house.position.y), house.end, Vector2(house.position.x, house.end.y)]
	if house.has_point(a) or house.has_point(b):
		return true
	for i in 4:
		if Geometry2D.segment_intersects_segment(a, b, corners[i], corners[(i + 1) % 4]) != null:
			return true
	return false


## Turns your head by hand, which stops it turning by itself.
func _turn(yaw: float, pitch: float) -> void:
	_gaze = Vector3.INF
	_yaw = wrapf(_yaw + yaw, -PI, PI)
	_pitch = clampf(_pitch + pitch, -1.2, HIGHEST)


## Turns your head part of the way towards something. True once you face it.
func _face(at: Vector3, part: float) -> bool:
	var to := _angles(_eyes(), at)
	_yaw = lerp_angle(_yaw, to.x, part)
	_pitch = lerpf(_pitch, to.y, part)
	return absf(angle_difference(_yaw, to.x)) + absf(_pitch - to.y) < 0.04


## Yaw and pitch for looking from one point to another.
static func _angles(from: Vector3, to: Vector3) -> Vector2:
	var d := to - from
	return Vector2(atan2(-d.x, -d.z), atan2(d.y, Vector2(d.x, d.z).length()))


static func _direction(yaw: float, pitch: float) -> Vector3:
	return Vector3(-sin(yaw) * cos(pitch), sin(pitch), -cos(yaw) * cos(pitch))


# --- the phone, the computer, the bed and the lights ---

## What can be used now, from where you are.
func _things() -> Array:
	if _phase != "roam" or _place == "roof":
		return []
	var door := [] if _station.is_door_open() else ["door"]
	if _place == "stairs":
		return door.filter(_in_reach)
	var things := ["computer"] if _answered else ["phone", "computer"]
	if _station.bed_made < 2:
		things.append("bed")
	if _printing > PRINT_SEC and is_finite(_printing):
		things.append("printer")
	return (things + door + Station.LIGHTS).filter(_in_reach)


## The boxes to click on.
func _boxes(thing: String) -> Array:
	var boxes: Array = Station.USABLE[thing]
	return boxes + [Station.CUSHION] if thing == "bed" and _station.bed_made == 0 else boxes


func _in_reach(thing: String) -> bool:
	match thing:
		"phone":
			return _at.distance_to(PHONE) <= CORD_REACH  # or the cord would pull you in
		"computer":
			return _at.distance_to(CHAIR) <= REACH  # you use it by sitting down
	return _boxes(thing).any(func(box: AABB):
		return _at.distance_to(_at.clamp(Vector2(box.position.x, box.position.z), Vector2(box.end.x, box.end.z))) <= REACH)


## Uses something that is within reach, from where you are.
func _use(thing: String) -> void:
	if thing in Station.LIGHTS:
		_flip(thing)
		return
	if thing == "door":
		_station.open_door(true)
		synth.tone(1046.5, 0.03, "tri", 0.07)
		synth.tone(103.8, 0.10, "tri", 0.07, 0.08)
		return
	if thing == "printer":
		_printing = INF
		_station.feed(0.0)
		synth.tone(1480.0, 0.03, "tri", 0.10)  # along the perforation
		synth.tone(1174.7, 0.05, "tri", 0.10, 0.05)
		main.sheet.give_thread(true)
		return
	_goal = Vector2.INF
	_enter({"phone": "pick up", "bed": "tidy", "computer": "sit"}[thing])


func _flip(light: String) -> void:
	var on := _station.flip(light)
	if light == "ceiling light":
		_click_switch(on)
	else:
		# A smaller switch than the one on the wall.
		synth.tone(1760.0 if on else 1480.0, 0.025, "tri", 0.07)


static func _middle(thing: String) -> Vector3:
	return (Station.USABLE[thing][0] as AABB).get_center()


## What a click or a key would use now, or "". The arrow keys can't look up or down, so
## with those it is enough to face it.
func _target() -> String:
	return _thing_ahead() if _by_keys else _thing_pointed_at()


## The thing in the very middle of your view, or "".
func _thing_pointed_at() -> String:
	var from := _camera.position
	var ray := _direction(_yaw, _pitch)
	var best := ""
	var least := INF
	for thing in _things():
		for box: AABB in _boxes(thing):
			# Easier to hit from further away.
			var hit: Variant = box.grow(0.012 * from.distance_to(box.get_center())).intersects_ray(from, ray)
			if hit != null and from.distance_to(hit) < least:
				least = from.distance_to(hit)
				best = thing
	return best


## The thing nearest the middle of your view, or "". A ringing phone counts as nearer.
func _thing_ahead() -> String:
	var best := ""
	var least := deg_to_rad(32.0)
	for thing in _things():
		var off := _direction(_yaw, _pitch).angle_to(_middle(thing) - _camera.position)
		if thing == "phone":
			off -= deg_to_rad(12.0)
		if off < least:
			least = off
			best = thing
	return best


## The pointer lights up on what you can use. Nothing else tells you what to do.
func _show_pointer(delta: float) -> void:
	var shown := (_can_walk() or _phase == "console") and not _errand and (_has_mouse() or _by_keys)
	_pointer.modulate.a = move_toward(_pointer.modulate.a, 1.0 if shown else 0.0, delta * 6.0)
	_over = move_toward(_over, 1.0 if shown and (_target() or _console.button_at(_console.hover) and _phase == "console") else 0.0, delta * 10.0)
	_pointer.position = get_viewport_rect().size * 0.5
	_pointer.queue_redraw()


func _draw_pointer() -> void:
	var radius := lerpf(2.5, 5.0, _over)
	# A dark rim, so it shows on the lit monitor as well.
	_pointer.draw_circle(Vector2.ZERO, radius + 1.5, Color(0.01, 0.03, 0.03, 0.45), true, -1.0, true)
	_pointer.draw_circle(Vector2.ZERO, radius, Color(Token.INK, 0.5).lerp(POINTER_LIT, _over), true, -1.0, true)


func _shot_at(at: float, shot_name: String) -> void:
	if _t >= at and not _shot_done.has(shot_name):
		_shot_done[shot_name] = true
		main.shot(shot_name)


# --- the camera: your eyes ---

func _place_camera() -> void:
	var view := get_viewport_rect().size
	_camera.fov = 50.0

	var screen := Station.SCREEN_AT
	var eye := _eyes()
	var look := eye + _direction(_yaw, _pitch)
	var sway := Vector3.ZERO
	var calm := 1.0
	match _phase:
		"roam", "talk", "tidy", "pick up", "hang up":
			sway.y = sin(_walked / STEP * TAU) * 0.008 * _pace
		"sit":
			var down := smoothstep(0.1, 1.9, _t)
			var turned := smoothstep(0.0, 1.7, _t)
			var to := _angles(SEAT, screen + GLANCE)
			eye = _from.lerp(SEAT, down)
			look = eye + _direction(lerp_angle(_yaw, to.x, turned), lerpf(_pitch, to.y, turned))
			_station.chair.rotation.y = deg_to_rad(-65) * (1.0 - smoothstep(0.3, 1.9, _t))
		"console":
			eye = SEAT
			look = eye + _direction(_yaw, _pitch)
		"stand":
			eye = SEAT.lerp(_from, smoothstep(0.0, STAND_SEC, _t))
			look = eye + _direction(_yaw, _pitch)
			_station.chair.rotation.y = deg_to_rad(-65) * smoothstep(0.0, STAND_SEC, _t)
		"zoom":
			# Stop where the glass is nearly as high as the window; see room.gd.
			var k := smoothstep(0.0, 1.0, _t / ZOOM_SEC)
			eye = SEAT.lerp(screen + Vector3(0, 0, Room.distance(view)), k)
			_camera.fov = lerpf(50.0, Room.LENS, k)
			# You may be looking at something else when it begins.
			var to := _angles(eye, screen + GLANCE * (1.0 - k))
			var turned := smoothstep(0.0, 0.35, _t / ZOOM_SEC)
			look = eye + _direction(lerp_angle(_yaw, to.x, turned), lerpf(_pitch, to.y, turned))
			calm = 1.0 - k
	# Steps and breathing move your head but don't turn it. Aiming from the swayed
	# position would tilt the view, and swing everything far outside the window.
	sway += Vector3(sin(_clock * 0.6) * 0.0012, sin(_clock * 1.3) * 0.001, 0.0) * calm
	_camera.look_at_from_position(eye, look)
	_camera.position += sway
	_station.hold_handset(_camera.transform, _lifted())


## A dark sheet over the view, with a hole where the monitor's glass is, so that its light
## stays as it was. It ends at the brightness the room has during the game.
func _draw_dimming() -> void:
	if _dimmed == 0.0:
		return
	# A little inside the edge, where the bezel overlaps the glass, or it would be left as a bright line.
	var half := Station.SCREEN_SIZE * 0.5 - Vector2(0.002, 0.002)
	var radius := Station.SCREEN_SIZE.y * Crt.CORNER
	var middle := _camera.unproject_position(Station.SCREEN_AT)
	var points := PackedVector2Array()
	var indices := PackedInt32Array()
	const STEPS := 6  # in each rounded corner
	const COUNT := 4 * (STEPS + 1)
	for corner in 4:
		var turn := corner * PI * 0.5
		var way := Vector2(1, 1).rotated(turn).sign()
		for i in STEPS + 1:
			var p := way * (half - Vector2(radius, radius)) + Vector2.from_angle(turn + i * PI * 0.5 / STEPS) * radius
			var edge := _camera.unproject_position(Station.SCREEN_AT + Vector3(p.x, p.y, 0.0))
			# Each point of the hole, and one straight out from it, far outside the window.
			var a := points.size()
			points.append(edge)
			points.append(middle + (edge - middle) * 40.0)
			var b := (a + 2) % (COUNT * 2)
			indices.append_array([a, a + 1, b + 1, a, b + 1, b])
	RenderingServer.canvas_item_add_triangle_array(_dimming.get_canvas_item(), indices, points,
		PackedColorArray([Color(0, 0, 0, _dimmed * (1.0 - Room.DIM))]))


func _layout() -> void:
	var view := get_parent_area_size()
	position = Vector2.ZERO
	size = view
	_box.size = Vector2(760.0, 138.0)
	_box.position = Vector2((view.x - _box.size.x) * 0.5, view.y - _box.size.y - 36.0)
