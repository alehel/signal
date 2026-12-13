class_name Main
extends Node
## Builds the screen, handles taps, keeps the save, and starts the transmission.
##
## Debug flags (after `--` on the command line):
##   --autoplay        play the whole thing by itself (answers one question wrong on purpose)
##   --fast            run at 4× speed
##   --returning       start as a returning visitor
##   --shots=DIR       save screenshots of key moments to DIR (needs a real renderer)

signal touched(pos: Vector2)

const SAVE_PATH := "user://signal.cfg"

var learned := {}
var sky: Starfield
var stage: Stage
var synth: Synth
var kb: GlyphKeyboard
var lexicon: Lexicon
var lex_button: CornerButton
var sound_button: CornerButton
var again_button: CornerButton
var transmission: Transmission

var _started := false
var _autoplay := false
var _force_returning := false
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

	sky = Starfield.new()
	add_child(sky)
	stage = Stage.new()
	add_child(stage)
	synth = Synth.new()
	add_child(synth)
	kb = GlyphKeyboard.new()
	add_child(kb)

	lex_button = CornerButton.make("lexicon")
	add_child(lex_button)
	lex_button.position = Vector2(14, 16)
	lex_button.visible = false
	lex_button.tooltip_text = "Decoded glyphs"
	lex_button.pressed.connect(func(): lexicon.open_sheet())

	sound_button = CornerButton.make("sound")
	add_child(sound_button)
	sound_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	sound_button.offset_left = -58
	sound_button.offset_right = -14
	sound_button.offset_top = 16
	sound_button.offset_bottom = 60
	sound_button.tooltip_text = "Sound on or off"
	sound_button.pressed.connect(_toggle_sound)

	again_button = CornerButton.make("again", true)
	add_child(again_button)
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
	add_child(lexicon)

	transmission = Transmission.new()
	transmission.main = self
	transmission.sky = sky
	transmission.stage = stage
	transmission.kb = kb
	transmission.synth = synth
	transmission.autoplay = _autoplay
	add_child(transmission)
	sky.call_pulse.connect(func(): synth.glyph("q"))
	if _autoplay:
		transmission.finished.connect(_on_autoplay_done)
		await get_tree().create_timer(1.5).timeout
		shot("00-start")
		await get_tree().create_timer(0.5).timeout
		_start()


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	get_viewport().set_input_as_handled()
	if lexicon.is_open:
		lexicon.close_sheet()
		return
	if not _started:
		_start()
		return
	synth.start()
	touched.emit(event.position)


func _start() -> void:
	_started = true
	synth.start()
	synth.bell(Glyphs.PITCH["q"], 0.14)
	sky.set_mode("")
	sky.ripple(sky.center(), maxf(sky.size.x, sky.size.y), Starfield.SEA, 0.5, 2.6, 2.0, sky.r)
	sky.pulse = 1.0
	sky.tg = 0.9
	transmission.run(is_done())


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


func is_done() -> bool:
	if _autoplay:
		return _force_returning
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return false
	return cfg.get_value("progress", "done", false)


func save_done(done: bool) -> void:
	if _autoplay:
		return
	var cfg := ConfigFile.new()
	cfg.set_value("progress", "done", done)
	cfg.save(SAVE_PATH)


func shot(shot_name: String) -> void:
	if _shots_dir == "" or DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(_shots_dir.path_join(shot_name + ".png"))


func _toggle_sound() -> void:
	sound_button.crossed = not sound_button.crossed
	synth.set_muted(sound_button.crossed)


func _again() -> void:
	save_done(false)
	get_tree().reload_current_scene()


func _on_autoplay_done() -> void:
	await get_tree().create_timer(1.0).timeout
	print("SIGNAL: transmission finished")
	get_tree().quit()
