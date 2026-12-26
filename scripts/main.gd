class_name Main
extends Node
## Builds the screen, handles taps, keeps the save, and starts the transmission.
##
## Debug flags (after `--` on the command line):
##   --autoplay        play the whole thing by itself (answers one question wrong on purpose)
##   --fast            run at 4× speed
##   --returning       start as a returning visitor
##   --chapter=N       start at chapter N, as if resuming a save (see Transmission.CHAPTERS)
##   --until=N         stop after chapter N
##   --shots=DIR       save screenshots of key moments to DIR (needs a real renderer)
##   --lang=CODE       play in this language, "en" or "nb" (--autoplay is in English without it)
##   --crt-overlay     use the cheap version of the CRT effect (see crt.gd)
##
## The game is for computers, in a window of its own or in a browser. It is laid out on
## a 1280×720 design size, which stretches to fill the window: the view is never smaller
## than that, but it can be wider or taller.
##
## The menu (menu.gd) comes first, over the night sky. For a new game it fades away, and the intro
## (intro.gd) goes on from there: you are on the roof of the station, and the phone rings below.
## The player then sits at a radio telescope's monitor: an old CRT with the
## receiver's readout along the bottom. Progress is saved at the start of each
## chapter. In the middle of it, the dish loses its power, and the player walks out there to put it
## right. Esc pauses the game and brings the menu back, with the settings, and a new
## game, which wipes the save and goes back to the roof.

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
var sheet: Sheet  ## The printouts and your notes on them.
var again_button: CornerButton
var transmission: Transmission
var room: Room    ## The station, around the monitor. Not there in the menu.
var intro: Intro  ## Only while the opening plays. It is also the sky behind the menu.
var settings: Settings
var menu: Menu    ## The opening menu. Only while it is up, or giving way to the game.
var pause: Menu   ## The menu that Esc brings up during the game. Only while it is up.

## Set by restart(), which goes past the menu when the scene loads again.
static var _past_menu := false
static var _fitted := false  ## The window is only set up once, not when the scene loads again.

static var _refit := false  ## The window must be sized when it comes back from fullscreen.
var powered := false  ## Whether the outage at the dish is over; see Transmission.OUTAGE_AT.
var named := false    ## Whether you have told the signal which star has gone; see Transmission._search().
var _started := false
var _autoplay := false
var _force_returning := false
var _force_chapter := -1
var until := -1  ## The last chapter to play, or -1 for all.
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
		elif a.begins_with("--until="):
			until = int(a.trim_prefix("--until="))

	settings = Settings.new()
	if _autoplay:
		settings.language = "en"
	settings.keep = not _autoplay
	if settings.keep:
		settings.load_saved()
	else:
		settings.fullscreen = false
	for a in args:
		if a.begins_with("--lang=") and Settings.LANGUAGES.has(a.trim_prefix("--lang=")):
			settings.language = a.trim_prefix("--lang=")
	TranslationServer.set_locale(settings.locale())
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

	again_button = CornerButton.make()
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

	sheet = Sheet.new()
	add_child(sheet)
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


## The menu, until something is chosen: "new" or "continue". The sky behind it is the start of
## the intro, which a new game just goes on with.
func _show_menu() -> String:
	menu = Menu.new()
	menu.process_mode = Node.PROCESS_MODE_PAUSABLE
	menu.has_save = has_progress()
	menu.settings_asked.connect(_open_settings)
	glass.add_child(menu)
	glass.move_child(menu, again_button.get_index())
	synth.play_menu_music()
	var picked: Array[String] = []
	menu.chosen.connect(func(it: String): picked.append(it))
	# Building the station stops everything for a few seconds, so the words come first.
	await menu.shown
	_open_intro()
	menu.uncover()
	if _autoplay:
		_autoplay_menu()
	if picked.is_empty():
		await menu.chosen
	var what := picked[0]
	if what == "new":
		_forget()
		intro.begin()
		await menu.hide_words(1.2)
	else:
		synth.end_menu_music(3.0)
		menu.hide_words(Intro.LEAVE_SEC)
		await intro.leave()
		intro = null
		sky.visible = true
		receiver.visible = true
		await _sit_down()
	if menu:
		menu.queue_free()
		menu = null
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
	if not room:
		_build_room()
	# The van has left by now. Once the power is back, it stands by the dish again.
	if not _autoplay and _force_chapter < 0 and _load().get_value("progress", "powered", false):
		room.station.departure.come_back()
	else:
		room.station.departure.finish()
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
	while not room.is_ready():
		await get_tree().process_frame
	await get_tree().create_timer(Intro.STARS_SEC + 0.5).timeout
	shot("00-menu")
	await get_tree().create_timer(0.5).timeout
	menu.press_first()


## Gets the opening ready, on top of the game's screen but under its monitor effect. It
## only shows the stars until it is told to begin.
func _open_intro() -> void:
	sky.visible = false
	receiver.visible = false
	_build_room()
	_make_intro()


func _make_intro(outage := false, asked := false, ending := false) -> void:
	intro = Intro.new()
	intro.ending = ending
	intro.outage = outage
	intro.asked = asked
	intro.room = room
	intro.process_mode = Node.PROCESS_MODE_PAUSABLE
	intro.main = self
	intro.synth = synth
	intro.crt = crt
	intro.sky = sky
	intro.autoplay = _autoplay
	glass.add_child(intro)
	glass.move_child(intro, crt.get_index())


## The opening, until the game begins on the monitor.
func _play_intro() -> void:
	if not intro:  # there was no menu, but a new game has its music all the same
		synth.play_menu_music()
		_open_intro()
		intro.begin()
	await intro.finished
	intro = null
	sheet.clickable = true
	_save("tuned", true)


## The dish has no power: the player gets up from the monitor, puts that right, and comes back.
func restore_power() -> void:
	sheet.close_sheet()
	sheet.clickable = false
	_make_intro(true)
	await intro.finished
	intro = null
	sheet.clickable = true


## The signal asks which star has gone: the player gets up from the monitor, finds out, and comes back.
func name_star() -> void:
	sheet.close_sheet()
	sheet.clickable = false
	_make_intro(false, true)
	await intro.finished
	intro = null
	sheet.clickable = true
	named = true
	_save("named", true)


## It is too late: the player gets up from the dead monitor, and sees the world end from the roof. The
## intro stays, as the black behind the button that starts again.
func watch_end() -> void:
	sheet.close_sheet()
	sheet.clickable = false
	sheet.is_known = true  # no help on the screen now
	_make_intro(false, false, true)
	await intro.finished
	save_done(true)


## The power is back. From here on, a save goes on with the message.
func on_power_restored() -> void:
	powered = true
	_save("powered", true)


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
##   Shift           hold up the papers, as the right mouse button does (see sheet.gd)
##   Esc             close the sheet, or pause and open the menu; again to go back
## In the intro's room, the mouse looks around, W A S D or the arrows walk and turn, and E
## does the same as Space (see intro.gd).
func _unhandled_input(event: InputEvent) -> void:
	if settings.visible:
		if event.is_action_pressed("ui_cancel"):
			settings.close()
		get_viewport().set_input_as_handled()
		return
	if pause:
		if event.is_action_pressed("ui_cancel"):
			_resume()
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
		if sheet.pinned:
			sheet.close_sheet()
		elif not menu:
			_pause()
	elif _is_navigation(event):
		if sheet.is_open and not intro:
			sheet.flip()
		else:
			handled = kb.focus_first()
	elif event.is_action_pressed("ui_accept") and not menu:
		# During a question, Enter first moves onto the keys; otherwise it taps
		# just below the line.
		if sheet.pinned or not kb.focus_first():
			_tap(glass.size * Vector2(0.5, 0.8))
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
	if sheet.pinned:
		sheet.close_sheet()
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
	_is_fullscreen()  # tells Godot when the browser has left fullscreen
	if intro and intro.has_room():
		intro.rescale()
	if room:
		room.refresh()


func _is_fullscreen() -> bool:
	return get_window().mode in [Window.MODE_FULLSCREEN, Window.MODE_EXCLUSIVE_FULLSCREEN]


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


## Stops the game and brings up the menu over it.
func _pause() -> void:
	pause = Menu.new()
	pause.paused = true
	pause.can_skip = intro != null and intro.has_room() and not intro.is_back()
	pause.has_save = _started or has_progress()
	pause.settings_asked.connect(_open_settings)
	pause.chosen.connect(_on_pause_chosen)
	add_child(pause)
	move_child(pause, settings.get_index())  # the settings open on top of it
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE  # the intro may be holding it
	get_tree().paused = true
	synth.hold_effects(true)


func _resume() -> void:
	pause.close()
	pause = null
	synth.hold_effects(false)
	get_tree().paused = false
	if intro:
		intro.hold_mouse()


func _on_pause_chosen(what: String) -> void:
	if what == "skip":
		intro.skip()
	_resume()
	if what == "new":
		restart()


func _open_settings() -> void:
	settings.fullscreen = _is_fullscreen()  # the system can change it, too
	settings.open()
	get_tree().paused = true
	synth.hold_effects(true)


## Back in the menu it was opened from. If that is the pause menu, the game stays stopped.
func _on_settings_closed() -> void:
	synth.end_sample()
	if pause:
		return
	synth.hold_effects(false)
	get_tree().paused = false


func _apply_setting(what: String) -> void:
	var win := get_window()
	match what:
		"master", "music", "effects":
			synth.set_volume(what.capitalize(), settings.get(what))
			if what != "effects":
				synth.sample_music()
			if what != "music":
				synth.glyph("q")
		"language":
			TranslationServer.set_locale(settings.locale())
			if room:
				await room.station.reprint()
				if room:
					room.refresh()  # the still around the monitor, too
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
	synth.play("glyphs/q", 0.14)
	sky.set_mode("")
	sky.ripple(sky.center(), maxf(sky.size.x, sky.size.y), Starfield.SEA, 0.5, 2.6, 2.0, sky.r)
	sky.pulse = 1.0
	sky.tg = 0.9
	receiver.status = "locked"
	sheet.clickable = true
	sheet.give_thread()
	if not _autoplay:
		powered = _force_chapter < 0 and _load().get_value("progress", "powered", false)
		named = _force_chapter < 0 and _load().get_value("progress", "named", false)
	transmission.run(saved_chapter(), is_done())


## The printer adds glyphs to your notes. `known` ones are from before a game was resumed.
func learn(keys: Array, known := false) -> void:
	for k in keys:
		learned[k] = true
	sheet.add_glyphs(keys, known)
	if not known:
		synth.printer(1.2 + keys.size() * 0.4, 0.05)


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
	return is_done() or saved_chapter() > 0 or (not _autoplay and _load().get_value("progress", "tuned", false))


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


## Forgets everything and starts again from the roof.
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


func shot(shot_name: String) -> void:
	if _shots_dir == "" or DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(_shots_dir.path_join(shot_name + ".png"))


func _again() -> void:
	restart()


func _on_autoplay_done() -> void:
	await get_tree().create_timer(1.0).timeout
	print("SIGNAL: transmission finished")
	get_tree().quit()
