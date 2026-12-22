class_name Main
extends Node
## Builds the screen, handles taps, keeps the save, and starts the transmission.
##
## Debug flags (after `--` on the command line):
##   --autoplay        play the whole thing by itself (answers one question wrong on purpose)
##   --fast            run at 4× speed
##   --returning       start as a returning visitor
##   --chapter=N       start at chapter N, as if resuming a save (see Transmission.CHAPTERS)
##   --shots=DIR       save screenshots of key moments to DIR (needs a real renderer)
##   --crt-overlay     use the cheap version of the CRT effect (see crt.gd)
##
## The game is for computers, in a window of its own or in a browser. It is laid out on
## a 1280×720 design size, which stretches to fill the window: the view is never smaller
## than that, but it can be wider or taller.
##
## The menu (menu.gd) comes first, on black. A new game then opens with the intro
## (intro.gd): the phone rings in the dark, the light comes on, and you are in the station.
## The player then sits at a radio telescope's monitor: an old CRT with the
## receiver's readout along the bottom. Progress is saved at the start of each
## chapter, and "start over" (top right, or R) wipes it and goes back to the dark.

signal touched(pos: Vector2)

const SAVE_PATH := "user://signal.cfg"

var learned := {}
var glass: Glass  ## The monitor: everything below is on it.
var sky: Starfield
var picture: Picture
var stage: Stage
var receiver: Receiver
var crt: Crt
var synth: Synth
var kb: GlyphKeyboard
var lexicon: Lexicon
var lex_button: CornerButton
var sound_button: CornerButton
var fullscreen_button: CornerButton  ## Only on desktop platforms.
var settings_button: CornerButton
var again_button: CornerButton
var restart_button: CornerButton
var _restart_label: Label
var _restart_armed := 0.0  ## Seconds left to confirm "start over".
var transmission: Transmission
var room: Room    ## The station, around the monitor. Not there in the menu.
var intro: Intro  ## Only while the opening plays.
var settings: Settings
var menu: Menu    ## Only while it is up, or giving way to the game.

## Set by "start over", which goes past the menu when the scene loads again.
static var _past_menu := false
static var _fitted := false  ## The window is only set up once, not when the scene loads again.

static var _refit := false  ## The window must be sized when it comes back from fullscreen.
var _started := false
var _autoplay := false
var _force_returning := false
var _force_chapter := -1
var _shots_dir := ""


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	_autoplay = "--autoplay" in args
	_force_returning = "--returning" in args
	if "--fast" in args:
		Engine.time_scale = 4.0
	for a in args:
		if a.begins_with("--shots="):
			_shots_dir = a.trim_prefix("--shots=")
			DirAccess.make_dir_recursive_absolute(_shots_dir)
		elif a.begins_with("--chapter="):
			_force_chapter = int(a.trim_prefix("--chapter="))

	settings = Settings.new()
	settings.keep = not _autoplay
	if settings.keep:
		settings.load_saved()
	else:
		settings.fullscreen = false
	Quality.room_lines = settings.resolution.y
	if not _fitted:
		_fitted = true
		if _has_window():
			_set_up_window()
	get_window().size_changed.connect(_on_window_resized)
	_on_window_resized()

	glass = Glass.new()
	add_child(glass)
	sky = Starfield.new()
	glass.add_child(sky)
	picture = Picture.new()
	glass.add_child(picture)
	stage = Stage.new()
	glass.add_child(stage)
	receiver = Receiver.new()
	glass.add_child(receiver)
	picture.receiver = receiver
	crt = Crt.new()
	glass.add_child(crt)
	synth = Synth.new()
	add_child(synth)
	synth.set_volume("Master", settings.master)
	synth.set_volume("Music", settings.music)
	synth.set_volume("Effects", settings.effects)
	kb = GlyphKeyboard.new()
	glass.add_child(kb)
	receiver.keys = kb

	lex_button = CornerButton.make("lexicon")
	glass.add_child(lex_button)
	lex_button.position = Vector2(14, 16)
	lex_button.visible = false
	lex_button.tooltip_text = "Decoded glyphs (L)"
	lex_button.pressed.connect(func(): lexicon.open_sheet())

	sound_button = CornerButton.make("sound")
	glass.add_child(sound_button)
	sound_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	sound_button.offset_left = -58
	sound_button.offset_right = -14
	sound_button.offset_top = 16
	sound_button.offset_bottom = 60
	sound_button.tooltip_text = "Sound on or off (M)"
	sound_button.pressed.connect(_toggle_sound)

	if OS.has_feature("pc"):
		fullscreen_button = CornerButton.make("fullscreen")
		glass.add_child(fullscreen_button)
		fullscreen_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		fullscreen_button.offset_left = -110
		fullscreen_button.offset_right = -66
		fullscreen_button.offset_top = 16
		fullscreen_button.offset_bottom = 60
		# F11 is taken by the system on a Mac.
		fullscreen_button.tooltip_text = "Fullscreen (Ctrl+Cmd+F)" if OS.has_feature("macos") else "Fullscreen (F11)"
		fullscreen_button.pressed.connect(_toggle_fullscreen)
		fullscreen_button.inward = _is_fullscreen()

	var rx := -162 if fullscreen_button else -110
	settings_button = CornerButton.make("settings")
	glass.add_child(settings_button)
	settings_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	settings_button.offset_left = rx
	settings_button.offset_right = rx + 44
	settings_button.offset_top = 16
	settings_button.offset_bottom = 60
	settings_button.tooltip_text = "Settings (O)"
	settings_button.pressed.connect(_open_settings)

	restart_button = CornerButton.make("restart")
	glass.add_child(restart_button)
	restart_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	restart_button.offset_left = rx - 52
	restart_button.offset_right = rx - 8
	restart_button.offset_top = 16
	restart_button.offset_bottom = 60
	restart_button.tooltip_text = "Start over (R)"
	restart_button.pressed.connect(_ask_restart)
	restart_button.visible = has_progress()
	_restart_label = Label.new()
	_restart_label.text = "Start over? Press again"
	_restart_label.add_theme_font_size_override("font_size", 13)
	_restart_label.add_theme_color_override("font_color", Token.WARM)
	_restart_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_restart_label.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_restart_label.offset_left = -360
	_restart_label.offset_right = -14
	_restart_label.offset_top = 66
	_restart_label.offset_bottom = 86
	_restart_label.modulate.a = 0.0
	glass.add_child(_restart_label)

	again_button = CornerButton.make("again", true)
	glass.add_child(again_button)
	again_button.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	again_button.offset_left = -24
	again_button.offset_right = 24
	again_button.offset_top = -80
	again_button.offset_bottom = -32
	again_button.tooltip_text = "Listen again"
	again_button.modulate.a = 0.0
	again_button.visible = false
	again_button.pressed.connect(_again)

	lexicon = Lexicon.new()
	glass.add_child(lexicon)
	add_child(settings)
	settings.changed.connect(_apply_setting)
	settings.closed.connect(_on_settings_closed)

	transmission = Transmission.new()
	transmission.main = self
	transmission.sky = sky
	transmission.picture = picture
	transmission.receiver = receiver
	transmission.crt = crt
	transmission.stage = stage
	transmission.kb = kb
	transmission.synth = synth
	transmission.autoplay = _autoplay
	add_child(transmission)
	if DisplayServer.get_name() != "headless":
		var quality := Quality.new()
		quality.main = self
		add_child(quality)
	# Everything stops while the settings are open, except them, this and the music.
	process_mode = Node.PROCESS_MODE_ALWAYS
	for n in get_children():
		if n != synth and n != settings:
			n.process_mode = Node.PROCESS_MODE_PAUSABLE
	sky.call_pulse.connect(func(): synth.glyph("q"))
	if _autoplay:
		transmission.finished.connect(_on_autoplay_done)
	var past_menu := _past_menu or _force_chapter >= 0
	_past_menu = false
	if not past_menu:
		if await _show_menu() == "continue":
			_start()
			return
		await _play_intro()
	elif not has_progress() and _force_chapter < 0:
		await _play_intro()
	else:
		await _sit_down()
	if _autoplay:
		await get_tree().create_timer(1.5).timeout
		shot("00-start")
		await get_tree().create_timer(0.5).timeout
		_start()


## The menu, until something is chosen: "new" or "continue". For a new game its black
## stays up until the intro takes over.
func _show_menu() -> String:
	restart_button.visible = false
	menu = Menu.new()
	menu.process_mode = Node.PROCESS_MODE_PAUSABLE
	menu.has_save = has_progress()
	menu.settings_asked.connect(_open_settings)
	settings_button.visible = false  # the menu has a line for it
	glass.add_child(menu)
	glass.move_child(menu, lex_button.get_index())
	if _autoplay:
		_autoplay_menu()
	var what: String = await menu.chosen
	if what == "new":
		_forget()
		show_corners(false)
		await menu.hide_words(0.35)
	else:
		await menu.hide_words(0.35)
		await _sit_down()
		show_corners(true)
	return what


func _build_room() -> void:
	room = Room.new()
	room.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(room)
	move_child(room, 0)
	crt.room = room


## Straight to the monitor, without the intro: black until the room is ready, and then
## the monitor switches on in it.
func _sit_down() -> void:
	crt.power = 0.0
	_build_room()
	if not menu:
		glass.whole = false
	await room.surround(true)
	glass.whole = false
	if menu:
		menu.queue_free()
		menu = null
	if DisplayServer.get_name() != "headless":
		crt.switch_on()
	else:
		crt.power = 1.0


func _autoplay_menu() -> void:
	await get_tree().create_timer(2.5).timeout
	shot("00-menu")
	await get_tree().create_timer(0.5).timeout
	menu.press_first()


## The buttons that are always there, which would spoil the dark.
func show_corners(on: bool) -> void:
	sound_button.visible = on
	settings_button.visible = on
	if fullscreen_button:
		fullscreen_button.visible = on


func fade_corners(to: float, sec: float) -> void:
	var fade := create_tween().set_parallel()
	for b: CornerButton in [sound_button, settings_button, fullscreen_button]:
		if b:
			fade.tween_property(b, "modulate:a", to, sec)


## The opening, on top of the game's screen but under its monitor effect.
func _play_intro() -> void:
	sky.visible = false
	receiver.visible = false
	_build_room()
	intro = Intro.new()
	intro.room = room
	intro.process_mode = Node.PROCESS_MODE_PAUSABLE
	intro.main = self
	intro.synth = synth
	intro.crt = crt
	intro.sky = sky
	intro.autoplay = _autoplay
	glass.add_child(intro)
	glass.move_child(intro, crt.get_index())
	if menu:
		menu.queue_free()
		menu = null
	await intro.finished
	intro = null


## Godot has already switched to or from fullscreen when this runs (see
## ui_toggle_fullscreen in the Input Map). Before the GUI sees it, so that the Enter in
## Alt+Enter doesn't press anything as well.
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_toggle_fullscreen"):
		get_viewport().set_input_as_handled()
		if not _has_window():
			return  # a browser hasn't finished switching yet, so don't ask it
		if _is_fullscreen():
			get_window().mode = Window.MODE_EXCLUSIVE_FULLSCREEN  # what Godot advises for games
		_keep_fullscreen(_is_fullscreen())
		_refit_window()


## A click or tap anywhere the buttons don't catch, plus the keyboard:
##   Space/Enter     tap (or pick the focused glyph key)
##   arrows, Tab     move between the glyph keys
##   L               open or close "Decoded so far"
##   M               sound on or off
##   O               open or close the settings
##   R               start over (press twice)
##   Esc             close the sheet, or leave fullscreen
## In the intro's room, the mouse looks around, W A S D or the arrows walk and turn, and E
## does the same as Space. Esc frees the mouse, and then skips the intro (see intro.gd).
func _unhandled_input(event: InputEvent) -> void:
	if settings.visible:
		if event.is_action_pressed("ui_cancel") or _is_plain_key(event, KEY_O):
			settings.close()
		elif _is_plain_key(event, KEY_M):
			_toggle_sound()
		get_viewport().set_input_as_handled()
		return
	if intro and intro.handle(event):
		get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			get_viewport().set_input_as_handled()
			_tap(glass.place(event.position))
		return
	var handled := true
	if event.is_action_pressed("ui_cancel"):
		if intro:
			intro.cancel()
		elif lexicon.is_open:
			lexicon.close_sheet()
		elif _is_fullscreen():
			_toggle_fullscreen()
		else:
			handled = false
	elif _is_navigation(event):
		handled = not lexicon.is_open and kb.focus_first()
	elif event.is_action_pressed("ui_accept") and not menu:
		# During a question, Enter first moves onto the keys; otherwise it taps
		# just below the line.
		if lexicon.is_open or not kb.focus_first():
			_tap(glass.size * Vector2(0.5, 0.8))
	elif _is_plain_key(event, KEY_L) and lex_button.visible:
		if lexicon.is_open:
			lexicon.close_sheet()
		else:
			lexicon.open_sheet()
	elif _is_plain_key(event, KEY_M):
		_toggle_sound()
	elif _is_plain_key(event, KEY_O) and (menu or settings_button.visible):
		_open_settings()
	elif _is_plain_key(event, KEY_R) and restart_button.visible:
		_ask_restart()
	else:
		handled = false
	if handled:
		get_viewport().set_input_as_handled()


func _tap(pos: Vector2) -> void:
	if menu:
		return
	if intro:
		intro.tap()
		return
	if room and not room.is_ready():
		return
	if lexicon.is_open:
		lexicon.close_sheet()
		return
	if not _started:
		_start()
		return
	synth.start()
	touched.emit(pos)


static func _is_navigation(event: InputEvent) -> bool:
	for action in ["ui_left", "ui_right", "ui_up", "ui_down", "ui_focus_next", "ui_focus_prev"]:
		if event.is_action_pressed(action):
			return true
	return false


static func _is_plain_key(event: InputEvent, key: Key) -> bool:
	var k := event as InputEventKey
	return k != null and k.pressed and not k.echo and k.keycode == key \
		and not (k.ctrl_pressed or k.meta_pressed or k.alt_pressed)


## The project starts in fullscreen, or as the settings were left (see Settings.save()).
## Run from the editor it starts in a window, so this switches it.
func _set_up_window() -> void:
	if settings.fullscreen:
		get_window().mode = Window.MODE_EXCLUSIVE_FULLSCREEN
		_refit = true
	else:
		_fit_window()


## On desktop, sizes the window to the resolution in the settings, as far as the screen
## has room for it. If that is automatic, to three quarters of the screen. Leaves it
## alone in the browser, when embedded in the editor, or when it already started fullscreen.
func _fit_window() -> void:
	var win := get_window()
	if not _has_window() or win.mode != Window.MODE_WINDOWED:
		return
	var screen := win.current_screen
	var area := DisplayServer.screen_get_usable_rect(screen)
	var aspect := 16.0 / 9.0
	var h := minf(area.size.y * 0.75, area.size.x * 0.75 / aspect)
	win.size = Vector2i(roundi(h * aspect), roundi(h))
	if settings.resolution:
		var px := Vector2(settings.resolution)
		win.size = Vector2i(px * minf(1.0, minf(area.size.x / px.x, area.size.y / px.y)))
	win.min_size = Vector2i(Vector2(640, 360) * DisplayServer.screen_get_scale(screen))
	win.move_to_center()


## Whether there is a window of our own to size.
static func _has_window() -> bool:
	return OS.has_feature("pc") and DisplayServer.get_name() != "headless" and not Engine.is_embedded_in_editor()


func _on_window_resized() -> void:
	var full := _is_fullscreen()  # also tells Godot when the browser has left fullscreen
	if fullscreen_button:
		fullscreen_button.inward = full
	if intro and intro.has_room():
		intro.rescale()
	if room:
		room.refresh()


func _is_fullscreen() -> bool:
	return get_window().mode in [Window.MODE_FULLSCREEN, Window.MODE_EXCLUSIVE_FULLSCREEN]


func _toggle_fullscreen() -> void:
	_keep_fullscreen(not _is_fullscreen())
	_apply_setting("fullscreen")


func _keep_fullscreen(on: bool) -> void:
	settings.fullscreen = on
	settings.save()
	settings.refresh()


## Back from fullscreen, gives the window the resolution that was chosen meanwhile.
func _refit_window() -> void:
	if _refit and not _is_fullscreen():
		_refit = false
		get_window().mode = Window.MODE_WINDOWED  # it may be maximised
		_fit_window.call_deferred()


func _open_settings() -> void:
	settings.fullscreen = _is_fullscreen()  # the system can change it, too
	settings.open(menu != null)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE  # the intro may be holding it
	get_tree().paused = true
	synth.hold_effects(true)


func _on_settings_closed() -> void:
	synth.end_sample()
	synth.hold_effects(false)
	get_tree().paused = false
	if intro:
		intro.hold_mouse()


func _apply_setting(what: String) -> void:
	var win := get_window()
	match what:
		"master", "music", "effects":
			if sound_button.crossed:
				_toggle_sound()  # you can't judge a volume you can't hear
			synth.set_volume(what.capitalize(), settings.get(what))
			if what != "effects":
				synth.sample_music()
			if what != "music":
				synth.glyph("q")
		"resolution":
			Quality.room_lines = settings.resolution.y
			if intro and intro.has_room():
				intro.rescale()
			if room:
				room.refresh()
			if _is_fullscreen():
				_refit = true  # the window changes when you get back to it
			elif _has_window():
				win.mode = Window.MODE_WINDOWED  # it may be maximised
				_fit_window()
		"fullscreen":
			win.mode = Window.MODE_EXCLUSIVE_FULLSCREEN if settings.fullscreen else Window.MODE_WINDOWED
			_refit_window()


func _start() -> void:
	_started = true
	synth.start()
	synth.bell(Glyphs.PITCH["q"], 0.14)
	sky.set_mode("")
	sky.ripple(sky.center(), maxf(sky.size.x, sky.size.y), Starfield.SEA, 0.5, 2.6, 2.0, sky.r)
	sky.pulse = 1.0
	sky.tg = 0.9
	receiver.status = "locked"
	restart_button.visible = true
	transmission.run(saved_chapter(), is_done())


func learn(keys: Array) -> void:
	for k in keys:
		learned[k] = true
	lex_button.visible = true
	lex_button.badge.text = str(learned.size())
	lex_button.pop()
	synth.bell(1318.5, 0.04, 0.2)
	lexicon.refresh(learned)


func show_again() -> void:
	again_button.visible = true
	create_tween().tween_property(again_button, "modulate:a", 0.8, 2.0)


func _load() -> ConfigFile:
	var cfg := ConfigFile.new()
	cfg.load(SAVE_PATH)
	return cfg


func is_done() -> bool:
	if _autoplay or _force_returning:
		return _force_returning
	return _load().get_value("progress", "done", false)


## The chapter to start at: where the player left off, or 0.
func saved_chapter() -> int:
	if _force_chapter >= 0:
		return _force_chapter
	if _autoplay:
		return 0
	return _load().get_value("progress", "chapter", 0)


func has_progress() -> bool:
	return is_done() or saved_chapter() > 0


func save_chapter(i: int) -> void:
	_save("chapter", i)


func save_done(done: bool) -> void:
	_save("done", done)


func _save(key: String, value: Variant) -> void:
	if _autoplay:
		return
	var cfg := _load()
	cfg.set_value("progress", key, value)
	cfg.save(SAVE_PATH)


## Forgets everything and starts again from the dark.
func restart() -> void:
	_forget()
	_past_menu = true
	get_tree().reload_current_scene.call_deferred()  # after the key or click that asked for it


func _forget() -> void:
	_force_returning = false
	if not _autoplay:
		var cfg := ConfigFile.new()
		cfg.set_value("progress", "chapter", 0)
		cfg.set_value("progress", "done", false)
		cfg.save(SAVE_PATH)


## The first press asks; a second press within a few seconds starts over.
func _ask_restart() -> void:
	if _restart_armed > 0.0:
		restart()
		return
	_restart_armed = 3.0
	_restart_label.modulate.a = 1.0
	restart_button.pop()


func _process(delta: float) -> void:
	if _restart_armed > 0.0:
		_restart_armed -= delta
		if _restart_armed <= 0.0:
			create_tween().tween_property(_restart_label, "modulate:a", 0.0, 0.4)


func shot(shot_name: String) -> void:
	if _shots_dir == "" or DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(_shots_dir.path_join(shot_name + ".png"))


func _toggle_sound() -> void:
	sound_button.crossed = not sound_button.crossed
	synth.set_muted(sound_button.crossed)


func _again() -> void:
	restart()


func _on_autoplay_done() -> void:
	await get_tree().create_timer(1.0).timeout
	print("SIGNAL: transmission finished")
	get_tree().quit()
