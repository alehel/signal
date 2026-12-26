class_name Settings
extends Control
## The settings: how loud it all is, and the music and the effects within that, the language, and on a page
## of their own the graphics. Opened from the menu.
##
## Holds the values and keeps them in a file of their own, so that starting over
## doesn't wipe them. main.gd puts them into effect whenever `changed` is emitted.

signal changed(what: String)  ## "master", "music", "effects", "language", "quality", "resolution" or "fullscreen".
signal closed

const PATH := "user://settings.cfg"
const STARTUP_PATH := "user://startup.cfg"
const STEP := 0.05
const SIZES: Array[Vector2i] = [Vector2i(1280, 720), Vector2i(1600, 900), Vector2i(1920, 1080),
	Vector2i(2560, 1440), Vector2i(3840, 2160)]
## The languages by their codes, in their own words. The texts are in locale/, except for English,
## which is what the code says.
const LANGUAGES := {"": "Automatic", "en": "English", "nb": "Norsk"}
## What to call the choices of `quality`: those of Quality.PRESETS, and your own.
const QUALITIES := {"high": "High", "medium": "Medium", "low": "Low", "custom": "Custom"}
const SMOOTHING := {0: "Off", 2: "2×", 4: "4×"}
const TITLES := {"main": "Settings", "graphics": "Graphics", "credits": "Picture credits"}
const COLUMN := 204.0  ## From the names to the values.
const INDENT := 30.0   ## How far in a line is that belongs to the one above.

var master := 1.0
var music := 1.0
var effects := 1.0
## One of LANGUAGES. Empty: that of the system, if there is a translation.
var language := ""
## Zero: that of the screen.
var resolution := Vector2i.ZERO
var fullscreen := true
var quality := "high"  ## One of QUALITIES.
var custom: Dictionary = Quality.PRESETS.high.duplicate()  ## What is drawn if that is "custom".
## Whether to keep changes; --autoplay doesn't.
var keep := true

var _dark: ColorRect
var _title: Label
var _rows: VBoxContainer
var _credits: Label    ## Who took the photos on the walls.
var _pages := {"main": [], "graphics": [], "credits": []}  ## The lines on each. "Back" is on all of them.
var _page := "main"
var _back: Line
var _before: Control  ## What had the focus when this was opened.


## One line: a name, and a value to its right. The selected one is bright, like in
## the menu. Left and right change it, and so does a click or a drag.
class Line extends Control:
	var label := ""
	var is_level := false
	var part := ""              ## Part of a line above: "middle", or "last" of its parts.
	var level := 0.0            ## For a volume, 0 to 1.
	var value: Callable         ## For the rest, returns the text to show.
	var change: Callable        ## Called with the new level, or with -1 or 1.
	var _held := false

	func _init() -> void:
		custom_minimum_size.y = 46
		focus_mode = Control.FOCUS_ALL
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		modulate.a = Menu.UNPICKED
		focus_entered.connect(_light.bind(1.0))
		focus_exited.connect(_light.bind(Menu.UNPICKED))

	func _notification(what: int) -> void:
		if what == NOTIFICATION_TRANSLATION_CHANGED:
			queue_redraw()

	func _light(a: float) -> void:
		modulate.a = a
		queue_redraw()

	func _track() -> Vector2:  ## Where the slider starts and ends.
		return Vector2(COLUMN + 6.0 + (INDENT if part else 0.0), size.x - 76.0)

	func _gui_input(event: InputEvent) -> void:
		var button := event as InputEventMouseButton
		if event is InputEventMouseMotion:
			grab_focus()
			# The button may have been let go while this was closed, or elsewhere.
			_held = _held and event.button_mask & MOUSE_BUTTON_MASK_LEFT
			if _held:
				_slide(event.position.x)
		elif button and button.button_index == MOUSE_BUTTON_LEFT:
			_held = button.pressed and is_level
			if _held:
				_slide(button.position.x)
			elif button.pressed and not is_level:
				change.call(-1 if value and button.position.x > COLUMN - 12.0 and button.position.x < COLUMN + 24.0 else 1)
				queue_redraw()
			accept_event()
		elif event.is_action_pressed("ui_left", true) or event.is_action_pressed("ui_right", true):
			var way := 1 if event.is_action("ui_right") else -1
			if is_level:
				_set_level(level + way * STEP)
			elif value:
				change.call(way)
				queue_redraw()
			accept_event()
		elif event.is_action_pressed("ui_accept"):
			if not is_level:
				change.call(1)
				queue_redraw()
			accept_event()

	func _slide(x: float) -> void:
		var track := _track()
		_set_level((x - track.x) / (track.y - track.x))

	func _set_level(v: float) -> void:
		v = clampf(snappedf(v, STEP), 0.0, 1.0)
		if not is_equal_approx(v, level):
			level = v
			change.call(v)
			queue_redraw()

	func _draw() -> void:
		var font := get_theme_default_font()
		var y := size.y * 0.5 + 9.0
		if part:
			# A branch from the line this belongs to, equally bright on every line.
			var twig := Color(Token.INK, 0.3 / modulate.a)
			var bend := size.y * 0.5
			draw_line(Vector2(5, -8), Vector2(5, bend if part == "last" else size.y - 6.0), twig, 1.5)
			draw_line(Vector2(5, bend), Vector2(INDENT - 8.0, bend), twig, 1.5)
			draw_string(font, Vector2(INDENT, y - 2.0), tr(label), HORIZONTAL_ALIGNMENT_LEFT, -1, 21, Token.INK)
		else:
			draw_string(font, Vector2(0, y), tr(label), HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Token.INK)
		if is_level:
			var track := _track()
			var mid := size.y * 0.5
			var x := lerpf(track.x, track.y, level)
			draw_line(Vector2(track.x, mid), Vector2(track.y, mid), Color(Token.INK, 0.3), 2.0)
			draw_line(Vector2(track.x, mid), Vector2(x, mid), Token.INK, 2.0 if part else 3.0)
			draw_circle(Vector2(x, mid), 4.5 if part else 7.0, Token.INK, true, -1.0, true)
			draw_string(font, Vector2(track.y + 20.0, y - 2.0), "%d%%" % roundi(level * 100.0), HORIZONTAL_ALIGNMENT_LEFT, -1, 18 if part else 20, Token.INK)
		elif value:
			draw_string(font, Vector2(COLUMN, y - 2.0), "‹  %s  ›" % tr(value.call()), HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Token.INK)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_dark = ColorRect.new()
	_dark.color = Color.BLACK
	_dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_dark)
	_dark.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_title = Label.new()
	_title.text = "Settings"
	_title.add_theme_font_size_override("font_size", 44)
	_title.add_theme_color_override("font_color", Token.INK)
	add_child(_title)
	_rows = VBoxContainer.new()
	_rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rows.add_theme_constant_override("separation", 2)
	add_child(_rows)

	_add_level("Master volume", "master")
	_add_level("Music", "music", "middle")
	_add_level("Effects", "effects", "last")
	_add("Language", _change_language, func(): return LANGUAGES[language])
	_add("Graphics", func(_way: int): _show_page("graphics"))
	_add("Picture credits", func(_way: int): _show_page("credits"))
	_page = "graphics"
	_add("Resolution", _change_resolution, _resolution_text)
	if OS.has_feature("pc") and not Engine.is_embedded_in_editor():
		_add("Fullscreen", func(_way: int):
			fullscreen = not fullscreen
			refresh()  # the resolution says something else then
			_changed("fullscreen"), func(): return "On" if fullscreen else "Off")
	_add("Quality", _change_quality, func(): return QUALITIES[quality])
	_add("Smoothing", func(way: int): _customise("smoothing", wrapi(drawing().smoothing + 2 * signi(way), 0, 6)),
		func(): return SMOOTHING[int(drawing().smoothing)])
	_add("Shadows", func(_way: int): _customise("shadows", not drawing().shadows),
		func(): return "On" if drawing().shadows else "Off")
	_add("Grass", func(_way: int): _customise("grass", not drawing().grass),
		func(): return "Dense" if drawing().grass else "Sparse")
	_add("Monitor effect", func(_way: int): _customise("monitor", not drawing().monitor),
		func(): return "Full" if drawing().monitor else "Simple")
	_back = _add("Back", func(_way: int): close())
	_credits = Label.new()
	_credits.visible = false
	_credits.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_credits.add_theme_font_size_override("font_size", 18)
	_credits.add_theme_constant_override("line_spacing", 10)
	_credits.add_theme_color_override("font_color", Token.INK)
	_credits.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	add_child(_credits)
	_pages.graphics.erase(_back)
	_show_page("main")


func _add(label: String, change: Callable, value := Callable()) -> Line:
	var line := Line.new()
	line.label = label
	line.change = change
	line.value = value
	_rows.add_child(line)
	_pages[_page].append(line)
	return line


func _add_level(label: String, what: String, part := "") -> void:
	var line := _add(label, func(v: float):
		set(what, v)
		_changed(what))
	line.is_level = true
	line.part = part
	line.level = get(what)


func open() -> void:
	if visible:
		return
	_before = get_viewport().gui_get_focus_owner()
	visible = true
	_show_page("main")


## From one of the other pages, goes back to the first.
func close() -> void:
	if not visible:
		return
	if _page != "main":
		_show_page("main")
		return
	visible = false
	if is_instance_valid(_before) and _before.is_visible_in_tree():
		_before.grab_focus()
	else:
		get_viewport().gui_release_focus()
	closed.emit()


func _show_page(page: String) -> void:
	var from := _page
	_page = page
	_credits.visible = page == "credits"
	_credits.text = Photos.credits()
	_title.text = TITLES[page]
	for line: Line in _rows.get_children():
		line.visible = line == _back or line in _pages[page]
	# The keyboard goes round these lines, and not to what is underneath.
	var lines: Array = _pages[page] + [_back]
	var n := lines.size()
	for i in n:
		var line: Line = lines[i]
		var up := line.get_path_to(lines[(i + n - 1) % n])
		var down := line.get_path_to(lines[(i + 1) % n])
		line.focus_neighbor_top = up
		line.focus_previous = up
		line.focus_neighbor_bottom = down
		line.focus_next = down
	_layout()
	if visible:
		var first: Line = lines[0]
		for line: Line in lines:
			if from != page and line.label == TITLES[from]:
				first = line  # the one that led to the page you come from
		first.grab_focus()


## Shows values that were changed from elsewhere.
func refresh() -> void:
	for line: Control in _rows.get_children():
		line.queue_redraw()


func load_saved() -> void:
	var cfg := ConfigFile.new()
	cfg.load(PATH)
	master = clampf(float(cfg.get_value("sound", "master", 1.0)), 0.0, 1.0)
	music = clampf(float(cfg.get_value("sound", "music", 1.0)), 0.0, 1.0)
	effects = clampf(float(cfg.get_value("sound", "effects", 1.0)), 0.0, 1.0)
	language = str(cfg.get_value("text", "language", ""))
	if not LANGUAGES.has(language):
		language = ""
	var size_px := Vector2i(cfg.get_value("screen", "resolution", Vector2i.ZERO))
	resolution = size_px if size_px in SIZES else Vector2i.ZERO
	fullscreen = cfg.get_value("screen", "fullscreen", true)
	quality = str(cfg.get_value("graphics", "quality", "high"))
	if not QUALITIES.has(quality):
		quality = "high"
	custom.smoothing = int(cfg.get_value("graphics", "smoothing", 4))
	if not SMOOTHING.has(custom.smoothing):
		custom.smoothing = 4
	for key: String in ["shadows", "grass", "monitor"]:
		custom[key] = bool(cfg.get_value("graphics", key, true))


func save() -> void:
	if not keep:
		return
	var cfg := ConfigFile.new()
	cfg.set_value("sound", "master", master)
	cfg.set_value("sound", "music", music)
	cfg.set_value("sound", "effects", effects)
	cfg.set_value("text", "language", language)
	cfg.set_value("screen", "resolution", resolution)
	cfg.set_value("screen", "fullscreen", fullscreen)
	cfg.set_value("graphics", "quality", quality)
	if quality == "custom":
		for key: String in custom:
			cfg.set_value("graphics", key, custom[key])
	cfg.save(PATH)
	# Godot reads this one before it opens the window (see project_settings_override in the
	# project settings), so that the game starts the way it was left.
	var startup := ConfigFile.new()
	startup.set_value("display", "window/size/mode",
		Window.MODE_EXCLUSIVE_FULLSCREEN if fullscreen else Window.MODE_WINDOWED)
	startup.save(STARTUP_PATH)


func _changed(what: String) -> void:
	save()
	changed.emit(what)


func _change_language(way: int) -> void:
	var codes := LANGUAGES.keys()
	language = codes[posmod(codes.find(language) + way, codes.size())]
	_changed("language")


## What is drawn and what isn't, with the keys of Quality.PRESETS.
func drawing() -> Dictionary:
	return custom if quality == "custom" else Quality.PRESETS[quality]


## Goes through all but your own, which you get by changing one of the lines below.
func _change_quality(way: int) -> void:
	var all := QUALITIES.keys().slice(0, -1)
	var at := all.find(quality)
	quality = all[posmod(at + way, all.size())] if at >= 0 else all[0]
	refresh()
	_changed("quality")


func _customise(key: String, v: Variant) -> void:
	custom = drawing().duplicate()
	custom[key] = v
	quality = "custom"
	refresh()
	_changed("quality")


## The code of the language to show.
func locale() -> String:
	if language:
		return language
	# A system may call Norwegian any of these.
	return "nb" if OS.get_locale_language() in ["nb", "no", "nn"] else "en"


## That of the screen, and then the sizes that this screen has room for.
func _change_resolution(way: int) -> void:
	var screen := DisplayServer.screen_get_size(get_window().current_screen)
	var sizes: Array[Vector2i] = [Vector2i.ZERO]
	for s in SIZES:
		if s == SIZES[0] or (s.x <= screen.x and s.y <= screen.y):
			sizes.append(s)
	resolution = sizes[posmod(maxi(sizes.find(resolution), 0) + way, sizes.size())]
	_changed("resolution")


func _resolution_text() -> String:
	if resolution:
		return "%d × %d" % [resolution.x, resolution.y]
	# A window of our own is a bit smaller than the screen; see Main._fit_window().
	return "Same as screen" if fullscreen or not OS.has_feature("pc") else "Fit to screen"


func _process(_delta: float) -> void:
	if visible:
		_layout()


## On the same left edge as the menu.
func _layout() -> void:
	var view := get_viewport_rect().size
	position = Vector2.ZERO
	size = view
	var left := Menu.left_edge(view)
	var words := _credits.get_combined_minimum_size().y + 24.0 if _credits.visible else 0.0
	var high := _rows.get_combined_minimum_size().y + 84.0 + words
	var top := maxf(24.0, (view.y - high) * 0.42)
	_title.position = Vector2(left - 2.0, top)
	_credits.position = Vector2(left, top + 84.0)
	_rows.position = Vector2(left, top + 84.0 + words)
	_rows.size = Vector2(540.0, high - 84.0 - words)
