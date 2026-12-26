class_name Intro
extends Control
## The opening. First there are only stars, behind the menu (menu.gd). Once a game starts, you
## lower your head, and it turns out that you are standing on the roof of the station, looking up. Then you are
## free to walk around, and somewhere below you a phone starts to ring. It is in the control room. Answer it, and
## someone tells you what hobbyists are talking about. Use the computer, and you sit down
## at it, and look for the signal (see console.gd). You can get up again at any time: to
## fetch what the printer has printed, and to find the right star chart in the archive and hang
## it up (see charts.gd). Once you have the
## signal, you lean into the screen, and the game begins on it.
##
## You can also make the bed, in two goes, turn the lights on and off, open and close the doors, and brew a pot of coffee.
## The one at the end of the hall leads to the stairs, and those to the roof, where you can look at the stars.
## A click on a photo on a wall shows it up close (see photo_view.gd).
## On the table in the control room are goggles that show you the constellations there (see goggles.gd).
##
## Later on, the dish loses its power, and all this happens again as an `outage`: you lean back from the
## monitor, and have to leave the station by the front door, which you don't do before that. The way
## to the dish is in grounds.gd, and what you do there in power.gd. When you sit down at the computer
## after that, you lean into the screen again, and the message goes on. That starts with "cover" (the game's
## screen goes blank) and "lean back".
##
## Near the end it happens once more, when the signal has `asked` which star is gone. That star has then
## gone from the sky, and you send its name from the computer (see Console.ask()).
##
## And once more at the `ending`: the monitor has gone dark, and you can't do anything at the computer. When
## you go up to the roof, you see the world end (see nightfall.gd). After that comes "over", which is black.
##
## Phases: "menu" (the stars, until begin()), "gaze" (you lower your head), "roam" (you walk
## around), "pick up" (you lift the handset to your ear), "talk" (the call; you can move
## as far as the cord lets you), "hang up" (you put the handset down), "roam" again, "sit", "console" (you are at the
## computer), "stand" (you get up), and at last "zoom" and "reveal". In "tidy", the
## pillows or the quilt move to their place, and in "look", you look at a photo. The computer can be used without answering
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
const ON_DUTY := "I'm still on duty."  ## What you think when you try the front door.
const THOUGHT_SEC := 2.5      ## How long that shows.
const LETTERS_PER_SEC := 38.0
const GAME_BG := Color(0.0196, 0.051, 0.047)

const EYES := 1.64             ## Height of your eyes when standing.
const START := Vector2(11.0, 3.2)  ## Where you start, on the roof: x and z. The way down is behind you, to the right.
const STARS := Vector2(-0.96, 0.92)  ## Where you look then, as yaw and pitch: at the Swan, where the signal is.
const HORIZON := Vector2(-1.25, -0.04)  ## And where to when you lower your head.
const WARM_AT := Vector2(-0.75, 9.4)  ## Where the shaders are compiled from: indoors, with the lamps in view, or the
                               ## game would stop for a moment when you come down to them.
const REACH := 1.25            ## How close, along the floor, something must be for you to use it.
const STOPS := {               ## Where --autoplay stands to use things.
	"phone": Vector2(-0.66, 0.82), "bed": Vector2(-1.0, 8.95), "computer": Vector2(0.62, 1.35), "printer": Vector2(-1.7, 0.75), "coffee maker": Vector2(-1.7, 4.1),
	"ceiling light": Vector2(-0.70, 3.95), "desk lamp": Vector2(-0.85, 0.75), "bed lamp": Vector2(-0.87, 10.10),
	"hall light": Vector2(-1.0, 6.5), "bedroom light": Vector2(-1.0, 8.0), "bathroom light": Vector2(1.3, 8.0), "archive light": Vector2(3.4, 8.0),
	"control door": Vector2(-1.0, 4.1), "bedroom door": Vector2(-0.7, 8.5), "bathroom door": Vector2(1.0, 6.5), "archive door": Vector2(2.7, 6.5), "stair door": Vector2(2.9, 6.4),
	"entrance door": Vector2(2.9, 5.4), "entrance light": Vector2(5.0, 5.2), "front door": Vector2(4.2, 0.3), "garage door": Vector2(4.9, 3.0), "garage light": Vector2(6.5, 2.2),
	"utility door": Vector2(11.4, 5.2), "utility light": Vector2(10.8, 6.5),
	Charts.HOOK: Vector2(1.5, 0.75), "goggles": Vector2(1.8, 3.45),
	"orion": Vector2(-1.1, 9.4), "mars": Vector2(0.98, 6.0), "earthrise": Vector2(1.5, 6.0), "saturn": Vector2(2.02, 6.0),
	"m83": Vector2(1.64, 3.2), "m27": Vector2(0.96, 3.2), "jupiter": Vector2(-1.2, 2.9), "crescent": Vector2(-1.7, 0.9), "earth": Vector2(-1.8, 0.8)}
const AT_CABINET := Vector2(3.6, 9.3)  ## And for the drawers.
const CABINET_REACH := 2.1     ## The hooks behind the cabinet, and its top, are further away than REACH.
const PHOTO_REACH := 2.2       ## You don't have to touch a photo to look at it.
const HIGHEST := 1.5           ## How far up you can look, in radians: almost straight up.
const SPEED := 1.5             ## Metres per second.
const STRIDE := 1.8            ## How much faster that is outside, where it is a long way,
const LONG_STEP := 1.4         ## and how much longer the steps are.
const TURN_SPEED := 1.7        ## Radians per second, with the arrow keys.
const STEP := 0.72             ## Metres between footsteps.
const LOOK_SPEED := 0.0018     ## Radians per pixel that the mouse moves.
const POINTER_LIT := Color("ff8126")  ## Stronger than Token.WARM, which is lost in the lamplight.
const RING_EVERY := 4.0
const FIRST_RING := 1.5        ## Seconds from when you can walk until the phone rings.
const MUSIC_SEC := 8.0         ## How long the music from the menu takes to fade, from the first ring.
const ROOF_RING := 0.07        ## How loud it is upstairs, against RING downstairs. Distance takes more off both.
const RING := 0.12
const STARS_SEC := 2.5         ## For the stars to come out.
const LEAVE_SEC := 0.35        ## For them to go again, when you continue a save.
const HOLD_SEC := 2.0          ## How long you go on looking up once the game starts.
const LOWER_SEC := 4.0         ## For your head to come down after that.
const LIFT_SEC := 0.65         ## For the handset to get from the phone to your ear, or back.
const TIDY_SEC := [1.3, 0.9]   ## For the pillows to get to their place, and then the quilt.
const CORD_REACH := 1.2        ## How far from the phone you can go with the handset, along the floor, and pick it up from.

const SEAT := Vector3(0.0, 1.40, 0.45)  ## High enough to see the dish over the monitor.
const GLANCE := Vector3(0.0, 0.017, 0.0)  ## From the glass to where you look once seated, so the dish is in view.
const SIT_SEC := 2.2
const STAND_SEC := 1.0
const PRINT_SEC := 4.4
const HINT_SEC := 5.0          ## How long the line about the goggles shows.
const AWAY := 0.75             ## How far you must look away from the monitor for a click to mean you get up, in radians.
const ZOOM_SEC := 3.2
const REVEAL_SEC := 1.6
const COVER_SEC := 0.8
const COARSE := 0.65
## At the end you are knocked over: how long until you are back on your feet, how high your eyes are
## while you lie there, and how far the blast throws you.
const DOWN_SEC := 5.6
const LOW := 0.24
const THROWN := 1.4
const WATCH_SEC := 5.0     ## The second time, you can't look away from the telescopes until this long after they begin to fall: when the last one is down.
const SHAKE := 0.010           ## How far the ground shakes your head at the end, in radians.
const OVER_SEC := 11.0         ## How long it is black at the end, before you can start again.
const TITLE_AT := 3.0          ## Until then there is nothing at all. Then the title fades in,
const BY_AT := 5.5             ## and then who made it,
const TITLE_SEC := 2.5         ## each in this many seconds.

var main: Main
var synth: Synth
var crt: Crt
var room: Room
var sky: Starfield
var autoplay := false
var asked := false     ## Or whether the signal has asked which star is gone (see Console.ask()).
var ending := false    ## Or whether the message is over, and the world ends.
var outage := false    ## Whether this is not the opening, but the dish without power.

var _phase := "menu"
var _t := 0.0          ## Seconds into the phase.
var _clock := 0.0
var _line := -1
var _letters := 0.0
var _shot_done := {}
## What is left for --autoplay to try.
var _chores := ["bed lamp", "bedroom light", "bedroom light", "orion", "bathroom door", "bathroom light", "bathroom door", "archive door", "archive light", "drawer 7", "in drawer 7", Charts.HOOK, "drawer 6", "in drawer 6", Charts.HOOK, "hall light",
	"hall light", "stair door", "mars", "earthrise", "saturn", "ceiling light", "desk lamp", "ceiling light", "coffee maker", "crescent", "earth", "jupiter", "m27", "m83", "goggles", "entrance door", "entrance door", "entrance light", "entrance light", "front door",
	"garage door", "garage light", "utility door", "utility light"]

var _at := START
var _phone_at := Vector2(Station.phone_jack().x, Station.phone_jack().z)
var _strolled := false     ## Whether --autoplay has been to the roof,
var _strolling := false    ## and whether it is there now.
var _yaw := STARS.x        ## 0 faces the desk; positive is to the left.
var _pitch := STARS.y
var _gaze := Vector3.INF   ## Something --autoplay turns your head towards, or INF.
var _goal := Vector2.INF   ## Where you are walking to by yourself, or INF.
var _goal_up := false      ## Whether that is upstairs.
var _errand := ""          ## What --autoplay will use when it gets there.
var _pace := 0.0           ## 0 standing, 1 walking.
var _walked := 0.0         ## Steps.
var _uncovered := 0        ## Frames since the room itself is being drawn again, during "cover".
var _from := Vector3.ZERO  ## Where your eyes were when you began to sit down.
var _answered := false
var _next_ring := INF
var _begun := false        ## Whether the player has started the game,
var _leaving := false      ## or goes on with a save instead.
var _dark := 1.0           ## How black the view is, 0 to 1.
var _by_keys := false      ## Whether you look around with the arrow keys, and not the mouse.
var _over := 0.0           ## How lit the pointer is: 1 on something you can use.

var _old_msaa: Viewport.MSAA
var _coarser := 1.0        ## Less than 1 on a computer that can't keep up.

var _nightfall: Nightfall  ## Only at the ending.
var _down := -1.0          ## Seconds since you were knocked over then, or less than 0 when you are on your feet.
var _falls := 0            ## How many times that has happened,
var _side := 1.0           ## and which side you landed on.
var _push := Vector2.ZERO  ## Where the blast throws you.
var _dropped := false      ## Whether it knocked the papers out of your hands.
var _close := 0.0          ## How intently you look at something far away, 0 to 1.
var _station: Station
var _camera: Camera3D
var _scan_view: SubViewport
var _console: Console
var _rescuing := false     ## Whether --autoplay is on its way to the dish, or to look for the star.
var _printing := -1.0      ## Seconds since the printer started, or -1. INF once you have the page.
var _shade: ColorRect
var _title: Label  ## At the very end, and who made it.
var _by: Label
var _dimming: Control      ## Darkens the room, but not the monitor, while you lean in.
var _prepared := false     ## The still of the room is being drawn; see room.gd.
var _dimmed := 0.0         ## How far that is, 0 to 1.
var _box: PanelContainer
var _who: Label
var _thought_left := 0.0   ## Seconds that a thought of your own still shows in the box.
var _text: Label
var _more: Label
var _goggles_hint: Label    ## Says which key puts the goggles on, when you have just taken them.
var _goggles_key := ""
var _hint_left := HINT_SEC  ## Seconds that it still shows, unless you press the key before that.
var _photo: PhotoView       ## The photo you look at up close, or null.
var _pointer: Control      ## The dot in the middle of the view.


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_old_msaa = get_viewport().msaa_3d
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

	_camera = Camera3D.new()
	_camera.near = 0.02
	_camera.far = 500.0
	add_child(_camera)

	_dimming = Control.new()
	_dimming.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dimming.draw.connect(_draw_dimming)
	add_child(_dimming)
	_shade = ColorRect.new()
	_shade.color = Color.BLACK
	_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_shade)
	_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if ending:
		_title = _end_line("Signal", 72, 14, -50.0)
		_by = _end_line("By Aleksander Helgaker", 24, 3, 28.0)

	_build_dialog()
	# What is printed on that key depends on the keyboard.
	var event: InputEventKey = InputMap.action_get_events("goggles")[0]
	var letter := event.physical_keycode
	if OS.has_feature("pc") and DisplayServer.get_name() != "headless":  # a browser doesn't tell
		letter = DisplayServer.keyboard_get_label_from_physical(letter)
	_goggles_key = OS.get_keycode_string(letter)
	_goggles_hint = Sheet.hint("", 1)  # over the one for the papers
	_word_hint()
	add_child(_goggles_hint)
	_pointer = Control.new()
	_pointer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pointer.modulate.a = 0.0
	_pointer.draw.connect(_draw_pointer)
	add_child(_pointer)
	if is_back():
		_begun = true
		_answered = true
		_dark = 0.0
		_shade.color = Color(Color.BLACK if ending else GAME_BG, 0.0)
		if outage:
			_console.lose()
		elif asked:
			_console.ask()
		_enter("cover")
		return
	_take_room()
	_station.chair.rotation.y = deg_to_rad(-65)
	_station.plan.is_up = true
	_station.plan.doors["stair door"] = {"open": true, "part": 1.0}  # you came up that way
	_place_camera()


## From here on, you are in the room, and not at the game's screen.
func _take_room() -> void:
	# As simple as it was before, if it had to be.
	get_viewport().msaa_3d = Viewport.MSAA_2X if Quality.room_level else Viewport.MSAA_4X
	_coarser = COARSE if Quality.room_level > 1 else 1.0
	rescale()
	crt.visible = false
	_station = room.station
	_station.show_on_screen(_scan_view.get_texture())
	_station.goggles.add_visor(self)
	move_child(_station.goggles._visor, _dimming.get_index() + 1)
	_camera.make_current()


## The same, from the middle of the game: the screen has gone blank, and the room takes its place
## with your eyes where they were.
func _leave_screen() -> void:
	_take_room()
	room.visible = false
	room.light = 0.0
	main.glass.whole = true
	sky.visible = false
	main.receiver.visible = false
	_shade.color = Color(0, 0, 0, 0)
	_station.phone = "idle"
	_station.chair.rotation.y = 0.0
	_station.plan.is_up = false
	_station.coffee.finish()  # hours have gone by
	if outage:
		_station.power.fail()
		_station.power.restored.connect(_on_power_restored)
	else:
		_station.lose_star(Console.MISSING)
	if ending:
		_nightfall = Nightfall.new(_station, synth)
		_nightfall.blasted.connect(_knock_over)
		if Quality.room_level:
			_nightfall.ruin.lighten()  # as the rest was, when the computer couldn't keep up
	main.stage.clear_now()
	main.picture.visible = false
	_at = _station.plan.clear(STOPS.computer, false)
	var to := _angles(SEAT, Station.SCREEN_AT + GLANCE)
	_yaw = to.x
	_pitch = to.y
	hold_mouse()
	_enter("lean back")


## Whether you have come back to the room from the middle of the game.
func is_back() -> bool:
	return outage or asked or ending


## The game starts: from looking at the stars to walking around.
func begin() -> void:
	_begun = true
	# Right away, and not when you can look around: a browser only allows it soon after a click.
	hold_mouse()


## Goes black and away, for the game on the monitor, without the opening.
func leave() -> void:
	_leaving = true
	while _dark < 1.0:
		await get_tree().process_frame
	_station.chair.rotation.y = 0.0
	_station.aim_dish(Console.TARGET)
	_station.goggles.remove_visor()
	_station.leave_be()
	_station = null
	crt.visible = true
	queue_free()


func _word_hint() -> void:
	_goggles_hint.text = tr("Press %s to wear the star goggles") % _goggles_key


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and _goggles_hint:
		_word_hint()


func _exit_tree() -> void:
	_free_mouse()
	get_viewport().msaa_3d = _old_msaa
	get_viewport().scaling_3d_scale = 1.0


func has_room() -> bool:
	return _station != null


## Makes the room cheaper to draw; see quality.gd.
func lighten(level: int) -> void:
	_station.lighten()
	if _nightfall:
		_nightfall.ruin.lighten()
	get_viewport().msaa_3d = Viewport.MSAA_2X
	if level > 1:
		_coarser = COARSE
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
	_who = Label.new()
	_who.text = SPEAKER
	_who.add_theme_font_size_override("font_size", 14)
	_who.add_theme_color_override("font_color", Token.WARM)
	rows.add_child(_who)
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
	if _station and not autoplay and _phase != "over":
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _free_mouse() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


static func _has_mouse() -> bool:
	return Input.mouse_mode == Input.MOUSE_MODE_CAPTURED


## The mouse: moving it looks around, a click uses or walks. If it is free, a click only
## takes it back. Also E, which uses what you point at, and the key for the goggles. Returns whether the event was for us.
func handle(event: InputEvent) -> bool:
	if not _begun or _phase == "over":
		return false
	var button := event as InputEventMouseButton
	if button and button.button_index == MOUSE_BUTTON_LEFT:
		if button.pressed:
			if _phase == "look":
				tap()
				hold_mouse()  # Esc may have freed it
			elif _has_mouse():
				_click()
			else:
				hold_mouse()
		else:
			_console.release()
		return true
	var motion := event as InputEventMouseMotion
	if motion:
		# On the way to use something, your head turns towards it by itself.
		if _has_mouse() and (_can_walk() or _phase == "console" or _is_sinking()) and not _errand:
			_by_keys = false
			_turn(-motion.screen_relative.x * LOOK_SPEED, -motion.screen_relative.y * LOOK_SPEED)
		return true
	if _phase == "roam" and _can_walk() and event.is_action_pressed("goggles"):
		_wear_goggles()
		return true
	if _phase == "look" and event.is_action_pressed("ui_cancel"):
		tap()
		return true
	var key := event as InputEventKey
	if key and _phase == "console" and _console.type(key):
		return true
	if key and key.pressed and not key.echo and key.physical_keycode == KEY_E and (_can_walk() or _phase in ["console", "look"]):
		tap()
		return true
	return false


func _click() -> void:
	if _phase in ["talk", "console"]:
		tap()
	elif _can_walk():
		var thing := _target()
		if thing:
			_use(thing)
			return
		_head_for_spot()


## Space, Enter or E: use what you point at. During the call, or for a tap then:
## finish the line being typed, or go on to the next. From a photo, back to the room.
func tap() -> void:
	if _phase == "look":
		synth.play("station/photo_close", 0.05)
		_enter("roam")
		return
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
	# The label translates its text itself, so this is not as long as what it shows.
	var total := tr(_text.text).length()
	if _letters < total:
		_letters = total
	elif _line + 1 < LINES.size():
		_say(_line + 1)
	else:
		_enter("hang up")


func skip() -> void:
	synth.end_menu_music(3.0)
	if _phase != "reveal":
		_enter("reveal")


func _say(i: int) -> void:
	_line = i
	_letters = 0.0
	_who.visible = true
	_text.remove_theme_font_override("font")
	_text.text = LINES[i]
	_text.visible_characters = 0


## Shows something you think yourself, for a moment. It is in italics, unlike what people say.
func _think(thought: String) -> void:
	_thought_left = THOUGHT_SEC
	_who.visible = false
	var italic := FontVariation.new()
	italic.base_font = get_theme_default_font()
	italic.variation_transform = Transform2D(Vector2(1.0, 0.2), Vector2(0.0, 1.0), Vector2.ZERO)
	_text.add_theme_font_override("font", italic)
	_text.text = thought
	_text.visible_characters = -1
	_more.modulate.a = 0.0


func _enter(phase: String) -> void:
	_phase = phase
	_t = 0.0
	if _photo and phase != "look":
		_photo.close()
		_photo = null
	main.sheet.visible = not phase in ["look", "over"] and not _dropped  # or a corner of it would lie over the photo
	match phase:
		"pick up":
			_answered = true  # no more ringing
			_station.phone = "call"
			synth.play("station/phone_lift", 0.10)
		"tidy":
			if _station.bed.made == 0:
				# A soft pat as each pillow lands.
				for i in 3:
					synth.play("station/pillow_%d" % i, 0.11, Bed.PILLOW_LANDS[i] * TIDY_SEC[0] - 0.08)
			else:
				synth.play("station/quilt", 0.12, TIDY_SEC[1] - 0.2)
		"sit":
			_from = _eyes()
			synth.play("station/sit", 0.1, 1.1)
		"console":
			var to := _angles(SEAT, Station.SCREEN_AT + GLANCE)
			_yaw = to.x
			_pitch = to.y
			_console.wake()
			if autoplay and not _rescuing and (outage and not _console.powered or asked):
				_rescuing = true
				if outage:
					_rescue()
				else:
					_seek()
		"over":
			_station.goggles.worn = false
		"stand":
			_console.release()
			_console.keys = Vector2.ZERO
			_from = _eyes()
			synth.play("station/stand_up", 0.08)
		"reveal":
			if outage:
				_station.power.restored.disconnect(_on_power_restored)
			_pointer.visible = false
			_goggles_hint.visible = false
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
			_station.goggles.remove_visor()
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
			main.picture.visible = asked
			sky.r = 0.0
			sky.glow = 0.0
			sky.set_mode("hint", 1.5)


func _process(delta: float) -> void:
	_t += delta
	_clock += delta
	if _station:
		_station.room = _station.plan.follow(_at)
		_station.outdoors = {"roof": 1.0, "stairs": smoothstep(5.95, Rooftop.EXIT, _at.x), "outside": smoothstep(FloorPlan.FRONT + 0.3, -3.0, _at.y)}.get(_station.room, 0.0)
		_dark = move_toward(_dark, float(_leaving or not _station.warm or _phase == "over"), delta / (LEAVE_SEC if _leaving else STARS_SEC))
		_shade.color.a = _dark
		if _phase != "talk":
			_thought_left = maxf(0.0, _thought_left - delta) if _phase == "roam" else 0.0
			_box.modulate.a = move_toward(_box.modulate.a, float(_thought_left > 0.0), delta * 4.0)
		_ring()
		_feed(delta)
		_console.seated = _phase == "console"
		_station.computer_on = _console.state != "off"
		_station.beat = _console.beat() * _console.strength() if _console.is_on() else 0.0
		_station.aim_dish(_console.aim if not ending else Console.TARGET)
		_walk(delta)
		if _nightfall:
			_nightfall.run(delta, _station.room, _at)
			_get_up(delta)
			# The papers in your hand get dark with the rest, but not where there are lamps.
			var lit := Color.BLACK
			if not _station.is_dead or _station.outdoors > 0.0:
				lit = (Color.BLACK if _station.is_dead else Color.WHITE).lerp(Color.BLACK.lerp(Color.WHITE, _station.daylight).lerp(Color("c8794e"), _station.blaze * 0.7), _station.outdoors)
			main.sheet.modulate = main.sheet.modulate.lerp(lit, minf(1.0, delta * 4.0))
			_shade.color.a = maxf(_dark, _faint())
			if _nightfall.is_over and _phase != "over":
				_enter("over")
				_dark = 1.0
				_shade.color.a = 1.0
		_station.grounds.swing(delta)
		_brew(delta)
		_show_pointer(delta)
		var hinted := _station.goggles.held and _hint_left > 0.0 and _phase == "roam"
		if hinted:
			_hint_left -= delta
		_goggles_hint.modulate.a = move_toward(_goggles_hint.modulate.a, float(hinted), delta * 3.0)
	match _phase:
		"menu":
			if _begun and _dark == 0.0:
				_enter("gaze")
		"gaze":
			var k := smoothstep(0.0, 1.0, (_t - HOLD_SEC) / LOWER_SEC)
			_yaw = lerpf(STARS.x, HORIZON.x, k)
			_pitch = lerpf(STARS.y, HORIZON.y, k)
			_shot_at(HOLD_SEC - 0.2, "00a-intro-stars")
			_shot_at(HOLD_SEC + LOWER_SEC * 0.55, "00a-intro-lowering")
			if _t >= HOLD_SEC + LOWER_SEC:
				_next_ring = _clock + FIRST_RING
				_enter("roam")
		"roam":
			if not _answered:
				_shot_at(2.6, "00a-intro-roof")
			if autoplay and not is_back() and (_answered or _t > 3.0) and not _errand and not _strolling:
				if _answered:
					_play_on()
				else:
					_visit("phone")
		"cover":
			_shade.color.a = smoothstep(0.0, COVER_SEC, _t)
			if _t > COVER_SEC:
				# Behind the still, the room takes a few frames to be there again.
				if _uncovered == 0:
					room.wake()
					room.station.room = "control"
					Room.face_glass(_camera, get_viewport_rect().size)
					_camera.make_current()
				_uncovered += 1
				if _uncovered > 4:
					synth.hiss(0.0)
					_leave_screen()
		"lean back":
			_lean(1.0 - minf(1.0, _t / ZOOM_SEC))
			_shot_at(ZOOM_SEC * 0.5, "04b-lean-back")
			if _t >= ZOOM_SEC:
				_enter("stand" if ending else "console")
				if ending and autoplay:
					_watch()
		"tidy":
			_tidy()
		"look":
			_shot_at(0.6, "00b-photo-" + _photo.which)
			if autoplay and _t > 1.0:
				tap()
		"pick up":
			_shot_at(LIFT_SEC * 0.5, "00b-intro-lift")
			if _t >= LIFT_SEC:
				_enter("talk")
		"hang up":
			if _t >= LIFT_SEC:
				_station.phone = "idle"
				synth.play("station/phone_hang_up", 0.12)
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
			for k in [KEY_W, KEY_A, KEY_S, KEY_D] if _console.tab != "catalogue" else []:  # you type there
				if Input.is_physical_key_pressed(k):
					_enter("stand")
					break
		"stand":
			if _t >= STAND_SEC:
				_enter("roam")
		"zoom":
			var k := minf(1.0, _t / ZOOM_SEC)
			_lean(k)
			_shot_at(ZOOM_SEC * 0.5, "00d-intro-zoom")
			_shot_at(ZOOM_SEC * 0.98, "00d-intro-close")
			if _prepared:
				_enter("reveal")
			elif k >= 1.0:
				_prepared = true
				room.prepare()
		"over":
			_title.modulate.a = smoothstep(TITLE_AT, TITLE_AT + TITLE_SEC, _t)
			_by.modulate.a = smoothstep(BY_AT, BY_AT + TITLE_SEC, _t)
			if _t >= OVER_SEC and _dark == 1.0:
				# This stays, as the black behind the button that starts the game again.
				_free_mouse()
				get_window().disable_3d = true
				set_process(false)
				finished.emit()
				return
		"reveal":
			_shade.color.a = 1.0 - smoothstep(0.0, REVEAL_SEC, _t)
			if _t >= REVEAL_SEC:
				finished.emit()
				queue_free()
				set_process(false)
				return
	if _station:
		_place_camera()
		_station.goggles.carry(delta, _camera.transform, _phase in ["roam", "tidy"])
		_station.van.run(delta)
		_station.power.run(delta, _camera.transform)
		_dimming.queue_redraw()
	_layout()


## What changes as you lean into the screen, from 0 to 1, or back.
func _lean(k: float) -> void:
	_dimmed = smoothstep(0.0, 0.85, k)
	_console.modulate.a = 1.0 - smoothstep(0.6, 0.95, k)
	_station.set_glass_fade(smoothstep(0.7, 1.0, k))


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
	var line := tr(_text.text)
	var total := line.length()
	var before := int(_letters)
	_letters = minf(_letters + delta * LETTERS_PER_SEC, total)
	var now := int(_letters)
	_text.visible_characters = now
	# A muffled telephone voice: one short tone every few letters.
	if now / 3 != before / 3 and now < total and line[now] != " ":
		synth.phone_voice(now)
	_more.modulate.a = 1.0 if now == total and fmod(_clock, 0.9) < 0.55 else 0.0
	if now == total and _line == 1:
		_shot_at(0.0, "00b-intro-talk")
	if autoplay:
		if now < total:
			_t = 0.0
		elif _t > 1.2:
			_t = 0.0
			tap()


## What --autoplay does after the call: makes the bed, looks into every room, turns lights off
## and on, and sits down.
func _play_on() -> void:
	if _station.bed.made < 2:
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
	elif _t > 1.5 and _station.plan.is_still():
		_shot_at(0.0, "00b-intro-chores%02d" % _chores.size())
		_t = 0.0
		_visit(_chores.pop_front())


## The way --autoplay takes to the roof, and back.
func _stroll() -> void:
	_strolling = true
	_visit("stair door")
	while not _station.plan.is_passable("stair door"):
		await _pause(0.1)
	# [where to go, whether that is upstairs, where to look from there, the name of a picture]
	var z := Rooftop.DOOR_AT.y
	var out := Rooftop.EXIT
	for leg: Array in [[Vector2(2.7, z), false, Vector3(6.0, 1.6, z), "00b-stairs-door"], [Vector2(4.4, z), false, Vector3(8.0, 2.6, z), "00b-stairs-up"],
			[Vector2(out - 0.6, z), true, Vector3(out + 3.0, 5.4, z), "00b-stairs-out"], [Vector2(out + 1.4, z), true, Vector3(20.0, 14.0, z), "00b-roof-east"],
			[Vector2(out + 1.6, z), true, Vector3(7.0, 4.6, z), "00b-roof-stairhouse"], [Vector2(3.0, 2.0), true, Vector3(0.0, 6.0, -9.0), "00b-roof-south"],
			[Vector2(1.9, -0.3), true, Vector3(-6.0, 9.0, -20.0), "00b-roof-moon"], [Vector2(-2.2, -0.3), true, Vector3(-12.0, 0.0, -14.0), "00b-roof-down"],
			[Vector2(-2.1, 8.0), true, Vector3(-20.0, 22.0, 9.0), "00b-roof-west"], [Vector2(2.0, 10.3), true, Vector3(2.0, 6.0, 20.0), "00b-roof-north"],
			[Vector2(out - 1.5, z), true, Vector3(3.65, 1.0, z), "00b-stairs-down"], [Vector2(2.7, z), false, Vector3(5.0, 1.4, z), "00b-stairs-back"]]:
		_goal = leg[0]
		_goal_up = leg[1]
		while _goal.is_finite():
			await _pause(0.05)
		assert(_station.plan.is_up == leg[1] and _at.distance_to(leg[0]) < 0.05, "%s, not %s" % [_at, leg[0]])
		_gaze = leg[2]
		while _gaze.is_finite():
			await _pause(0.05)
		await _pause(0.5)
		_shot_once(leg[3])
		if leg[3] == "00b-roof-west":
			_wear_goggles()
			await _pause(2.0)
			_shot_once("00b-roof-goggles")
		elif leg[3] == "00b-roof-north":
			_wear_goggles()
	assert(_station.goggles.held and not _station.goggles.worn)
	_use("stair door")
	_strolling = false


## What --autoplay does at the computer: prints the thread and gets up for it, and then
## finds the signal.
func _work() -> void:
	assert(_station.charts.spots[Charts.HOOK].chart == Charts.NEEDED)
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
	_console.press(Console.TABS.catalogue.get_center())
	for star: String in Charts.TRIANGLE:
		await _type(star + "\n")
		_shot_once("00c-computer-" + star.to_lower())
	_console.press(Console.TABS.receiver.get_center())
	await _type(str(Console.FREQ))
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


## What --autoplay looks at on its way to a place: always just as far ahead, or its head would go down
## to the floor every time it gets near a corner. INF once it is there.
func _along(next: Vector2) -> Vector3:
	var way := next - _at
	if way.length() < 0.5:
		return Vector3.INF
	way = way.normalized() * 4.0
	return _eyes() + Vector3(way.x, -0.3, way.y)


## Walks to a place outside, or as near as it gets, and looks at something.
func _go(to: Vector2, look: Vector3, shot_name := "") -> void:
	_goal = _station.plan.clear(to, false)
	_goal_up = false
	while _goal.is_finite():
		if _at.distance_to(_goal) > 3.0:
			var next := _station.plan.way(_at, _goal)
			_gaze = _along(next)
		await _pause(0.05)
	_gaze = look
	while _gaze.is_finite():
		await _pause(0.05)
	if shot_name:
		await _pause(0.4)
		_shot_once(shot_name)


## Points at something from where --autoplay stands, and uses it.
func _do(thing: String) -> void:
	assert(thing in _things(), "%s from %s" % [thing, _at])
	_gaze = _middle(thing)
	while _gaze.is_finite():
		await _pause(0.05)
	var to := _angles(_eyes(), _middle(thing))
	_yaw = to.x
	_pitch = to.y
	await _pause(0.1)
	assert(_thing_pointed_at() == thing, "%s instead of %s" % [_thing_pointed_at(), thing])
	_use(thing)
	await _pause(0.2)


## Points at a place on the computer's screen, and clicks.
func _click_glass(r: Rect2) -> void:
	var at := (r.get_center() / Console.SIZE - Vector2(0.5, 0.5)) * Vector2(1, -1) * Station.SCREEN_SIZE
	var to := _angles(_camera.position, Station.SCREEN_AT + Vector3(at.x, at.y, 0.0))
	_yaw = to.x
	_pitch = to.y
	tap()
	await _pause(0.1)


## What --autoplay does when the dish has lost its power. It gets most things wrong first.
func _rescue() -> void:
	var plan := _station.plan
	var grounds := _station.grounds
	var power := _station.power
	await _pause(2.0)
	_shot_once("04c-no-power")
	await _click_glass(Console.LOST_TABS.mail)
	for i in [2, 1, 0]:
		await _click_glass(Console._mail_at(i))
		assert(_console.tab == "mail" and _console._mail == i)
	await _pause(0.3)
	_shot_once("04c-mail")
	await _pause(0.1)
	# Up, down again to read the other page, and up.
	_enter("stand")
	while _phase != "roam":
		await _pause(0.1)
	assert("computer" in _things())
	_use("computer")
	while _phase != "console":
		await _pause(0.1)
	await _click_glass(Console.LOST_TABS.status)
	assert(_console.tab == "status")
	_enter("stand")
	while _phase != "roam":
		await _pause(0.1)
	for door: String in ["control door", "bedroom door", "entrance door", "front door"]:
		if not plan.doors[door].open:
			_visit(door)
		while not plan.is_passable(door):
			await _pause(0.1)
		if door == "bedroom door":
			await _go(Vector2(-0.55, 9.44), Vector3(0.02, 0.86, 9.62), "04c-radio-note")
			assert(_station.room == "bedroom")
	await _go(Vector2(4.15, -1.5), Vector3(3.0, -1.0, -20.0), "04d-door")
	assert(_station.room == "outside")
	await _go(Vector2(5.0, -9.0), Vector3(4.0, 0.8, 0.0), "04d-station")
	# A click on the ground.
	await _go(Vector2(5.0, -9.0), Vector3(5.5, -1.6, -18.0))
	await _pause(0.1)
	_head_for_spot()
	assert(_goal.distance_to(Vector2(5.5, -18.0)) < 2.0, "a click leads to %s" % _goal)
	# Not across the fence, nor the river, nor through either gate.
	var area := Grounds.outline()
	for beyond: Vector2 in [Vector2(-12.0, -20.0), Vector2(30.0, -30.0), Vector2(-42.0, -66.0), Vector2(2.0, -70.0)]:
		_goal = beyond
		while _goal.is_finite():
			await _pause(0.05)
		assert(Geometry2D.is_point_in_polygon(_at, area) and _at.y > Grounds.gate_posts()[1].y and _at.distance_to(beyond) > 3.0, "%s towards %s" % [_at, beyond])
	await _go(Vector2(-8.0, -46.0), Vector3(3.0, -4.0, -48.0), "04e-river")
	await _go(Vector2(-23.0, -58.5), Vector3(-34.0, -2.8, -63.0), "04e-farm-gate")
	_goal = Power.AT + Vector2(0, 0.9)
	while _goal.is_finite():
		await _pause(0.05)
	assert(_at.y > Grounds.gate_posts()[1].y - 0.5, "through the gate at %s" % _at)
	await _go(grounds.stop(), _middle("wheel 1"), "04f-gate")
	await _do("gate bolt")
	assert(not grounds.gate_open)
	for i in 4:
		for turn in Grounds.CODE[i]:
			await _do("wheel %d" % i)
	_shot_once("04f-gate-code")
	await _do("gate bolt")
	assert(grounds.gate_open)
	while not plan.is_gate_open:
		await _pause(0.1)
	_shot_once("04f-gate-open")
	await _go(Power.AT + Vector2(0, 0.95), _middle("cabinet doors"), "04g-cabinet")
	await _do("cabinet doors")
	await _pause(1.2)
	await _do("lever MAIN")  # with no fuses in it
	assert(power.up.is_empty())
	await _pause(0.3)
	_shot_once("04g-no-fuses")
	await _do("tray place")  # it is in the van
	assert(power.tray == "van")
	for door: String in ["van door left", "van door right"]:
		await _go(_station.van.stop(door), _middle(door), "04g-van")
		assert(not "fuse tray" in _things())
		await _do(door)
		await _pause(1.2)
		assert("fuse tray" in _things())
	_shot_once("04g-van-open")
	await _do("van door right")
	await _pause(1.2)
	assert(not "fuse tray" in _things())  # from this side
	await _do("van door right")
	await _pause(1.2)
	await _do("fuse tray")
	assert(power.tray == "hand")
	await _pause(0.3)
	_shot_once("04g-tray-in-hand")
	await _go(Power.AT + Vector2(0, 0.95), _middle("tray place"), "04g-tray-at-cabinet")
	await _do("socket 0")  # your hands are full
	assert(power._cabinet.blown[0].visible)
	await _do("tray place")
	assert(power.tray == "cabinet")
	_shot_once("04g-tray-in-place")
	for wrong: Array in [["spare 3", "socket 0"], ["spare 0", "socket 1"], ["spare 2", "socket 2"]]:
		await _do(wrong[0])
		_shot_once("04g-in-hand")
		await _pause(0.1)
		await _do(wrong[1])
	await _do("lever MAIN")  # one of them is too big
	assert(power.up.is_empty() and power._wrong == [0])
	await _do("socket 0")
	await _do("spare 3")
	assert(power.held == Power.IN_TRAY and power.places[3] == Power.IN_TRAY)
	await _do("spare 1")
	await _do("socket 0")
	await _do("lever MAIN")
	await _do("socket 0")  # not with the power on
	assert(power.held == Power.IN_TRAY)
	await _do("lever RECEIVER")  # before the cooler
	assert(power.up.is_empty() and not power.is_on)
	for lever: String in Power.ORDER:
		await _do("lever " + lever)
	assert(power.is_on and _console.powered)
	await _pause(0.5)
	_shot_once("04h-power")
	await _go(Vector2(-27.0, -82.0), Vector3(Station.DISH_AT.x, 5.0, Station.DISH_AT.y), "04h-dish")
	_visit("computer")


## What --autoplay does when the signal asks for a star: sends a wrong one, looks for the right one from
## the roof, and sends that.
func _seek() -> void:
	var plan := _station.plan
	await _pause(1.5)
	_shot_once("13b-asked")
	await _click_glass(Console.ASK_TABS.catalogue)
	assert(_console.button_at(Console.SEND.get_center()) == "")
	await _type("vega\n")
	await _pause(0.2)
	_shot_once("13b-catalogue")
	await _click_glass(Console.SEND)
	assert(_console.state == "sent")
	await _pause(Console.SENT_SEC + 1.2)
	_shot_once("13b-no")
	while _console.state != "ask":
		await _pause(0.1)
	_enter("stand")
	while _phase != "roam":
		await _pause(0.1)
	if not _station.goggles.held:
		_visit("goggles")
		while not _station.goggles.held:
			await _pause(0.1)
	for door: String in ["control door", "stair door"]:
		if not plan.doors[door].open:
			_visit(door)
		while not plan.is_passable(door):
			await _pause(0.1)
	var star := _station.sky.place(Charts.STARS[Console.MISSING][0], Charts.STARS[Console.MISSING][1])
	assert(_station.skyline.is_clear(star))
	_goal = Vector2(3.0, 2.0)
	_goal_up = true
	while _goal.is_finite():
		await _pause(0.05)
	assert(plan.is_up)
	_gaze = _eyes() + star * 50.0
	while _gaze.is_finite():
		await _pause(0.05)
	await _pause(0.5)
	_shot_once("13c-sky")
	_wear_goggles()
	await _pause(Goggles.WEAR_SEC + Goggles.FADE_SEC + 0.6)
	_shot_once("13c-drawing")
	assert(_station.goggles.aimed == _station.goggles._broken and _station.goggles.aimed)
	await _pause(1.6)
	_shot_once("13c-error")
	_wear_goggles()
	await _pause(1.0)
	_visit("computer")
	while _phase != "console":
		await _pause(0.1)
	await _type(Console.MISSING + "\n")
	await _type("\n")
	assert(_console.state == "sent")
	await _pause(Console.SENT_SEC + 1.2)
	_shot_once("13d-yes")


## What --autoplay does at the end: goes up to the roof, and watches.
func _watch() -> void:
	var plan := _station.plan
	while _phase != "roam":
		await _pause(0.1)
	assert(not "computer" in _things())
	await _pause(1.0)
	_shot_once("17-dark-room")
	for door: String in ["control door", "stair door"]:
		if not plan.doors[door].open:
			_visit(door)
		while not plan.is_passable(door):
			await _pause(0.1)
	assert(not _nightfall.has_begun())
	_goal = Vector2(9.0, 3.5)
	_goal_up = true
	while _goal.is_finite():
		await _pause(0.05)
	assert(plan.is_up and _nightfall.has_begun())
	var ahead := _eyes() + _nightfall.nest() * 50.0
	# [seconds, where to look until then (or nowhere, when it isn't up to you), the name of a picture]
	for step: Array in [[4.5, _eyes() + _station.sky.moon * 50.0, "18-moon"], [8.8, ahead, "18-spreading"], [11.0, null, "18-down"], [19.0, ahead, "18-torn"],
			[24.6, Vector3(-30.0, 8.0, -18.0), "18-north"], [27.0, null, "18-down-again"], [32.6, null, "18-dishes"], [35.9, null, "18-cracks"], [37.6, null, "18-pit"]]:
		if step[1] != null:
			_gaze = step[1]
		while _nightfall.clock() < step[0]:
			await _pause(0.05)
		_shot_once(step[2])


func _type(text: String) -> void:
	for letter in text:
		var key := InputEventKey.new()
		key.keycode = KEY_ENTER if letter == "\n" else OS.find_keycode_from_string(letter.to_upper())
		key.unicode = letter.unicode_at(0) if letter != "\n" else 0
		key.pressed = true
		_console.type(key)
		await _pause(0.2)


func _pause(sec: float) -> void:
	await get_tree().create_timer(sec, false).timeout


func _shot_once(shot_name: String) -> void:
	_shot_at(-1.0, shot_name)


## Walks up to something, and then uses it.
func _visit(thing: String) -> void:
	_errand = thing
	_goal = _station.plan.clear(STOPS.get(thing, AT_CABINET), false)
	_goal_up = false
	_gaze = _middle(thing)


## Tidying the bed.
func _tidy() -> void:
	var part: float = _t / TIDY_SEC[_station.bed.made]
	_station.bed.make(part)
	if part >= 0.5:
		_shot_at(0.0, "00b-intro-tidy%d" % _station.bed.made)
	if part >= 1.0:
		_shot_at(0.0, "00b-intro-bed%d" % _station.bed.made)
		_enter("roam")


## The phone rings until you answer it, louder the closer you are. Out on the roof it is muffled.
func _ring() -> void:
	if _answered or _clock < _next_ring:
		return
	_next_ring = _clock + RING_EVERY
	synth.end_menu_music(MUSIC_SEC)
	synth.ring(lerpf(RING, ROOF_RING, _floor() / Rooftop.HEIGHT) / maxf(1.0, _at.distance_to(_phone_at) * 0.3), _station.room == "roof")


## The modem needs the line, so a phone that you didn't answer goes quiet.
func _on_dialled() -> void:
	_answered = true
	if not _phase in ["pick up", "talk", "hang up"]:  # or its lamp would go out in the middle of the call
		_station.phone = "idle"


func _print() -> void:
	_printing = 0.0
	synth.printer(PRINT_SEC)


## The coffee maker bubbles, louder the closer you are. You only hear it in the same room, or a little in the next.
func _brew(delta: float) -> void:
	if not _station.brew(delta) or _phase in ["cover", "zoom", "reveal", "over"]:
		return
	var there := _middle("coffee maker")
	var loud := {"control": 1.0, "hall": 0.3, "entrance": 0.3}.get(_station.room, 0.0) as float
	if loud > 0.0:
		synth.coffee(0.05 * loud / maxf(1.0, _at.distance_to(Vector2(there.x, there.z)) * 0.8), _station.coffee.brewed)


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

## A line in the middle of the black at the end, `down` from the middle, that you don't see yet.
func _end_line(text: String, font_size: int, spacing: int, down: float) -> Label:
	var line := Label.new()
	line.text = text
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	line.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var spaced := FontVariation.new()
	spaced.base_font = get_theme_default_font()
	spaced.spacing_glyph = spacing
	line.add_theme_font_override("font", spaced)
	line.add_theme_font_size_override("font_size", font_size)
	line.add_theme_color_override("font_color", Token.INK)
	line.modulate.a = 0.0
	add_child(line)
	line.set_anchors_preset(Control.PRESET_HCENTER_WIDE)
	line.offset_left = spacing  # the last letter has a space after it too
	line.offset_right = 0.0
	line.offset_top = down - 50.0
	line.offset_bottom = down + 50.0
	return line


## A blast at `from` knocks you off your feet, and whatever you held out of your hands.
func _knock_over(from: Vector3) -> void:
	_falls += 1
	if _phase == "look":
		_enter("roam")
	if _phase != "roam":
		return
	_down = 0.0
	_side = -1.0 if _falls % 2 else 1.0
	_push = (_at - Vector2(from.x, from.z)).normalized() * THROWN
	_goal = Vector2.INF
	_gaze = Vector3.INF
	_errand = ""
	_station.goggles.worn = false
	main.sheet.close_sheet()
	main.sheet.hide()
	_dropped = true
	synth.ringing(0.10)
	synth.play("station/fall", 0.4, 0.45)  # you hit the floor


## Lets you slide where the blast threw you, and get back on your feet.
func _get_up(delta: float) -> void:
	_close = move_toward(_close, float(_is_watching()), delta * (2.0 if _is_sinking() else 0.5))
	if _down >= 0.0:
		_at = _clear(_at + _push * delta * 2.0 * (1.0 - smoothstep(0.0, 1.0, _down)))
		_down += delta
		if _down >= DOWN_SEC:
			_down = -1.0
	# The second time you come up facing the telescopes, wherever you looked before.
	if _is_watching() or _is_last_fall() and _down > 2.0:
		_face(_station.dishes[0].position + Vector3(5.0, 8.0, 0.0), 1.0 - exp(-4.0 * delta))


func _is_last_fall() -> bool:
	return _falls == Nightfall.BLASTS_AT.size() and _station.room in ["roof", "outside"]


## Whether the telescopes fall right now, before your eyes.
func _is_watching() -> bool:
	if not _nightfall or not _is_last_fall() or _phase != "roam":
		return false
	var since := _nightfall.clock() - Nightfall.DISHES_AT
	return since > -0.6 and since < WATCH_SEC


## How dark it is before your eyes, 0 to 1: you nearly pass out.
func _faint() -> float:
	if _down < 0.0:
		return 0.0
	return 0.94 * smoothstep(0.30, 0.55, _down) * (1.0 - smoothstep(0.8, 1.9, _down)) + 0.6 * smoothstep(2.0, 2.3, _down) * (1.0 - smoothstep(2.3, 2.8, _down))


func _is_sinking() -> bool:
	return _nightfall != null and _nightfall.sinking() >= 0.0


## The end of the world throws your head about: moves the camera after everything else has.
func _stagger() -> void:
	if _down >= 0.0:
		var fall := pow(minf(1.0, _down / 0.5), 2.0)
		var kneel := smoothstep(2.7, 3.7, _down)
		var stand := smoothstep(4.1, DOWN_SEC, _down)
		var bounce := 0.10 * sin(clampf((_down - 0.5) / 0.3, 0.0, 1.0) * PI)
		_camera.position.y -= (EYES - LOW) * fall * lerpf(1.0, 0.5, kneel) * (1.0 - stand) - bounce
		_camera.rotation.z += _side * (1.15 * fall * (1.0 - kneel) + 0.22 * kneel * (1.0 - stand))
		_camera.rotation.y += _side * 0.45 * fall * (1.0 - kneel)
		_camera.rotation.x = lerpf(_camera.rotation.x, 0.30, fall * (1.0 - kneel)) - 0.45 * kneel * (1.0 - stand)
	if _is_sinking():
		var t := maxf(0.0, _nightfall.sinking() - Wreck.HOLD_SEC)
		var strain := smoothstep(0.0, Wreck.HOLD_SEC, _nightfall.sinking())
		_camera.position.y -= 0.12 * strain + Wreck.fallen(_nightfall.sinking())
		_camera.rotation.z += 0.10 * strain + 0.32 * t
		_camera.rotation.x = lerpf(_camera.rotation.x - 0.25 * strain, 0.12, smoothstep(0.0, 0.8, t))  # you see the walls of the pit go by
	var much := _nightfall.ruin.shake * SHAKE
	_camera.rotation += Vector3(sin(_clock * 47.0) + sin(_clock * 31.0 + 1.0), 0.7 * sin(_clock * 39.0 + 2.0), 0.6 * sin(_clock * 28.0)) * much
	_camera.position.y += sin(_clock * 53.0) * much


func _can_walk() -> bool:
	return _phase in ["roam", "talk"] and _down < 0.0 and not _is_watching() and not _is_sinking()


func _walk(delta: float) -> void:
	var before := _at
	var plan := _station.plan
	var rise := _floor()
	var is_out := _station.room == "outside"
	var speed := SPEED * (STRIDE if is_out else 0.75 if rise > 0.0 and rise < Rooftop.HEIGHT else 1.0)
	for door in _station.swing_doors(delta, _at):
		synth.play("station/door_shut", 0.14)
	if _station.charts.slide(delta, _at):
		synth.play("station/drawer_shut", 0.10)
	if _can_walk():
		var ahead := Vector3.INF  # what --autoplay looks at on a longer way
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
			var next := plan.way(_at, _goal, _goal_up)
			_at = _at.move_toward(next, speed * delta)
			if next == before or _goal_up == plan.is_up and _at.distance_to(_goal) < 0.02:
				_goal = Vector2.INF  # there, or as near as it gets
			elif _errand and _at.distance_to(_goal) > 1.5:
				ahead = _along(next)
		elif _phase == "roam":
			_at = _at.move_toward(_clear(_at), SPEED * delta)  # back from a drawer that opens
		if ahead.is_finite():
			_face(ahead, 1.0 - exp(-4.0 * delta))
		elif _gaze.is_finite() and _face(_gaze, 1.0 - exp(-4.0 * delta)) and not _goal.is_finite():
			_gaze = Vector3.INF
		if _errand and not _goal.is_finite() and not _gaze.is_finite():
			var thing := _errand
			_errand = ""
			assert(_in_reach(thing), "%s from %s" % [thing, _at])
			_use(thing)
	var moved := _at.distance_to(before)
	_pace = move_toward(_pace, minf(1.0, moved / maxf(delta * SPEED, 0.0001)), delta * 5.0)
	var steps := moved / (STEP * (LONG_STEP if is_out else 1.0))
	if floorf(_walked + steps) > floorf(_walked):
		synth.step(int(_walked), is_out)
	_walked += steps


## Which way the keys say to walk, on the floor. Left and right arrow turn you instead.
func _steer(delta: float) -> Vector2:
	var turn := Input.get_axis("ui_right", "ui_left")
	var tilt := Input.get_axis("ui_page_down", "ui_page_up")
	if turn or tilt:
		_turn(turn * TURN_SPEED * delta, tilt * TURN_SPEED * 0.6 * delta)
	var ahead := float(Input.is_physical_key_pressed(KEY_W) or Input.is_action_pressed("ui_up")) \
		- float(Input.is_physical_key_pressed(KEY_S) or Input.is_action_pressed("ui_down"))
	var side := float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A))
	# Not W A S D: those go with the mouse.
	if turn or tilt or Input.is_action_pressed("ui_up") or Input.is_action_pressed("ui_down"):
		_by_keys = true
	return Vector2(side, -ahead).normalized().rotated(-_yaw)


## Height of the floor where you stand.
func _floor() -> float:
	return _floor_at(_station.room, _at)


func _floor_at(room_: String, at: Vector2) -> float:
	return Rooftop.HEIGHT if room_ == "roof" else _station.grounds.floor_at(at) if room_ == "outside" else Rooftop.climb(at.x) if room_ == "stairs" else 0.0


## Where your eyes are when you stand.
func _eyes() -> Vector3:
	return Vector3(_at.x, EYES + _floor(), _at.y)


## Sets out for the place on the floor, the steps or the roof that you point at, or the nearest to
## it where there is room to stand. Follows your gaze through the doors, but not through walls.
func _head_for_spot() -> void:
	const EXIT_TOP := Rooftop.HEIGHT + Rooftop.EXIT_HIGH
	var place := _station.room
	var p := _camera.position
	var ray := _direction(_yaw, _pitch) * 0.03
	for i in 2600:
		var last := p
		p += ray
		var at := Vector2(p.x, p.z)
		var is_in_exit := absf(at.y - Rooftop.DOOR_AT.y) < Rooftop.DOOR.x * 0.5 and p.y < EXIT_TOP
		var hit := false
		match place:
			"roof":
				if Rooftop.HOUSE.has_point(at) and p.y < Rooftop.HEIGHT + Rooftop.HOUSE_HIGH:
					hit = last.x < Rooftop.EXIT or not is_in_exit
					place = "roof" if hit else "stairs"
			"stairs":
				if at.x > Rooftop.EXIT:
					hit = not is_in_exit
					place = "stairs" if hit else "roof"
				elif at.x < (FloorPlan.ROOMS.stairs as Rect2).position.x:
					hit = p.y > FloorPlan.DOORWAY.y or not _station.plan.is_open(at)
					place = "stairs" if hit else "hall"
				elif p.y > Rooftop.ceiling(at.x):
					return
				else:
					hit = absf(at.y - Rooftop.DOOR_AT.y) > Rooftop.WELL.y
			_:
				hit = not _station.plan.is_open(at)
				if not hit:
					place = FloorPlan.room_at(at)
		if hit and ray.y >= 0.0:
			return
		if hit or p.y <= _floor_at(place, at):
			_goal_up = place == "roof" or place == "stairs" and at.x > FloorPlan.TURN
			_goal = _station.plan.clear(Vector2(last.x, last.z) if hit else at, _goal_up)
			return


## The nearest place to `p` where there is room to stand.
func _clear(p: Vector2) -> Vector2:
	return _station.plan.clear(p)


## The nearest place to `p` that the cord of the phone reaches, or where you are.
func _tethered(p: Vector2) -> Vector2:
	p = _clear(_phone_at + (p - _phone_at).limit_length(CORD_REACH))
	return p if p.distance_to(_phone_at) <= CORD_REACH + 0.001 else _at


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


# --- the phone, the computer, the bed, the lights and the doors ---

## What can be used now, from where you are.
func _things() -> Array:
	if _phase != "roam" or _station.plan.is_up:
		return []
	var things := [] if ending else ["computer"] if _answered else ["phone", "computer"]
	if outage:
		things += _station.grounds.things() + _station.van.things() + _station.power.things()
	if _station.bed.made < 2:
		things.append("bed")
	if _printing > PRINT_SEC and is_finite(_printing):
		things.append("printer")
	things.append("coffee maker")
	things += _station.charts.things()
	if not _station.goggles.held:
		things.append("goggles")
	things += _station.photos.keys()
	return (things + Station.LIGHTS + FloorPlan.DOORS.keys()).filter(_in_reach)


## The boxes to click on.
func _boxes(thing: String) -> Array:
	if FloorPlan.DOORS.has(thing):
		return [_station.door_box(thing)]
	if Station.SWITCHES.has(thing):
		return [Station.switch_box(thing)]
	if _station.charts.has(thing):
		return [_station.charts.box(thing)]
	if _station.grounds.has(thing):
		return [_station.grounds.box(thing)]
	if _station.van.has(thing):
		return _station.van.boxes(thing)
	if _station.power.has(thing):
		return [_station.power.box(thing)]
	if thing == "goggles":
		return [_station.goggles.box()]
	if _station.photos.has(thing):
		return [_station.photos[thing]]
	var boxes: Array = Station.USABLE[thing]
	return boxes + [Station.CUSHION] if thing == "bed" and _station.bed.made == 0 else boxes


func _in_reach(thing: String) -> bool:
	match thing:
		"phone":
			return _at.distance_to(_phone_at) <= CORD_REACH  # or the cord would pull you in
		"computer":
			return _at.distance_to(FloorPlan.CHAIR) <= REACH  # you use it by sitting down
		"fuse tray":
			if not _station.van.lets_in(_at):
				return false
	var near := func(box: AABB) -> Vector2:
		return _at.clamp(Vector2(box.position.x, box.position.z), Vector2(box.end.x, box.end.z))
	if FloorPlan.DOORS.has(thing):
		# From either side of it, but not through a wall.
		return FloorPlan.room_at(_at) in FloorPlan.sides(thing) and _at.distance_to(near.call(_boxes(thing)[0])) <= REACH
	var reach := CABINET_REACH if thing in ["left hook", "right hook", "cabinet"] else PHOTO_REACH if _station.photos.has(thing) else REACH
	return _boxes(thing).any(func(box: AABB):
		var to: Vector2 = near.call(box)
		return _at.distance_to(to) <= reach and _station.plan.sight(_at, to).distance_to(to) < 0.05)


## Uses something that is within reach, from where you are.
func _use(thing: String) -> void:
	if thing in Station.LIGHTS:
		_flip(thing)
		return
	if thing == "front door" and not outage:
		_think(ON_DUTY)
		return
	if _station.grounds.has(thing):
		_use_lock(thing)
		return
	if _station.van.has(thing):
		synth.play("outdoors/van_open" if _station.van.use(thing) else "outdoors/van_shut", 0.14)
		return
	if _station.power.has(thing):
		_use_power(thing)
		return
	if FloorPlan.DOORS.has(thing):
		# The latch. It clicks again when the door falls shut.
		if _station.use_door(thing):
			synth.play("station/door_latch", 0.08)
		return
	if _station.charts.has(thing):
		_station.charts.use(thing)
		if thing.begins_with("drawer"):
			synth.play("station/drawer_open", 0.08)
		else:
			synth.play("station/chart", 0.08)
		return
	if thing == "coffee maker":
		synth.click(thing, _station.use_coffee())
		return
	if thing == "goggles":
		_station.goggles.take()
		synth.play("station/goggles_take", 0.08)
		return
	if thing == "printer":
		_printing = INF
		_station.feed(0.0)
		synth.play("station/printer_tear", 0.10)
		main.sheet.give_thread(true)
		return
	_goal = Vector2.INF
	if _station.photos.has(thing):
		_photo = PhotoView.new(thing)
		add_child(_photo)
		synth.play("station/photo_open", 0.05)
		_enter("look")
		return
	_enter({"phone": "pick up", "bed": "tidy", "computer": "sit"}[thing])


## The lock of the gate to the dishes.
func _use_lock(thing: String) -> void:
	if _station.grounds.use(thing):
		synth.good()
		synth.play("outdoors/gate_open", 0.14)
	elif thing == "gate bolt":
		synth.play("outdoors/gate_locked", 0.12)
	else:
		synth.play("outdoors/lock_wheel", 0.08)


## The cabinet at the dish: its doors, the fuses and the levers.
func _use_power(thing: String) -> void:
	match _station.power.use(thing):
		"doors":
			synth.play("outdoors/cabinet_doors", 0.10)
		"take":
			synth.play("outdoors/fuse_take", 0.06)
		"put":
			synth.play("outdoors/fuse_put", 0.07)
		"stuck":
			synth.play("outdoors/stuck", 0.08)
		"lever":
			synth.play("outdoors/lever", 0.16)
		"trip":
			synth.play("outdoors/lever_trip", 0.18)
			synth.bad()
		"on":
			synth.play("outdoors/lever_main", 0.16)
			synth.good()


func _on_power_restored() -> void:
	_console.powered = true
	main.on_power_restored()


## Puts the goggles on or takes them off, if you have them.
func _wear_goggles() -> void:
	if not _station.goggles.held:
		return
	_hint_left = 0.0
	var on := _station.goggles.use()
	synth.play("station/goggles_on" if on else "station/goggles_off", 0.06)


func _flip(light: String) -> void:
	var on := _station.flip(light)
	synth.click(light if light in ["desk lamp", "bed lamp"] else "wall", on)
	var tube := _station.tube_length(light)
	if on and tube:
		synth.strike(light, tube)
	else:
		synth.end_strike(light)


func _middle(thing: String) -> Vector3:
	return (_boxes(thing)[0] as AABB).get_center()


## What a click or a key would use now, or "". The arrow keys turn in
## coarser steps, so with those it is enough to face it.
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
			var is_exact := _station.charts.is_exact(thing) or _station.grounds.has(thing) or _station.van.has(thing) or _station.power.has(thing)
			var wider := 0.0 if is_exact else 0.012 * from.distance_to(box.get_center())
			var hit: Variant = box.grow(wider).intersects_ray(from, ray)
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
	if not _station.warm:
		eye = Vector3(WARM_AT.x, EYES, WARM_AT.y)
		look = eye + Vector3.FORWARD
	match _phase:
		"roam", "talk", "tidy", "pick up", "hang up":
			sway.y = sin(_walked * TAU) * 0.008 * _pace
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
		"lean back":
			var k := 1.0 - smoothstep(0.0, 1.0, _t / ZOOM_SEC)
			eye = SEAT.lerp(screen + Vector3(0, 0, Room.distance(view)), k)
			_camera.fov = lerpf(50.0, Room.LENS, k)
			look = screen + GLANCE * (1.0 - k)
			calm = 1.0 - k
	# Steps and breathing move your head but don't turn it. Aiming from the swayed
	# position would tilt the view, and swing everything far outside the window.
	sway += Vector3(sin(_clock * 0.6) * 0.0012, sin(_clock * 1.3) * 0.001, 0.0) * calm
	_camera.look_at_from_position(eye, look)
	_camera.position += sway
	if _nightfall:
		_camera.fov = lerpf(_camera.fov, 33.0, smoothstep(0.0, 1.0, _close))
		_stagger()
	_station.hold_handset(_camera.transform, _lifted())
	_station.charts.carry(_camera.transform, _phase in ["roam", "talk", "tidy", "pick up", "hang up"] and not _station.goggles.worn)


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
