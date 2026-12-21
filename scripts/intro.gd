class_name Intro
extends Control
## The opening. You are standing in the station at night; someone on the phone
## says a signal has been picked up. You sit down at the computer, lean into
## its screen, the title comes up, and then the game begins on that screen.
##
## Phases run in order: "talk" (waits for taps), "sit", "zoom", "title",
## "reveal". skip() jumps to the title from any of the first three.

signal finished

const SPEAKER := "CONTROL ROOM"
const LINES := [
	"You still up? Good.",
	"The dish has picked up a signal. It's not one of ours.",
	"It keeps repeating. Like somebody's waiting for an answer.",
	"I've put it through to your terminal. Sit down and take a look.",
]
const LETTERS_PER_SEC := 38.0
const GAME_BG := Color(0.0196, 0.051, 0.047)

const DOOR := Vector3(0.75, 1.66, 3.5)
const ASIDE := Vector3(0.62, 1.62, 1.35)
const SEAT := Vector3(0.0, 1.3, 0.83)
const GLANCE := Vector3(0.0, -0.125, 0.0)  ## From the glass to where you look once seated, so the desk is in view.
const SIT_SEC := 5.0
const ZOOM_SEC := 3.2
const TITLE_SEC := 4.0
const REVEAL_SEC := 1.6

var main: Main
var synth: Synth
var crt: Crt
var sky: Starfield
var autoplay := false

var _phase := "talk"
var _t := 0.0          ## Seconds into the phase.
var _clock := 0.0
var _line := -1
var _letters := 0.0
var _steps := 0
var _shot_done := {}
var _old_msaa: Viewport.MSAA

var _station: Station
var _camera: Camera3D
var _scan_view: SubViewport
var _scan: Control
var _shade: ColorRect
var _title: Label
var _box: PanelContainer
var _text: Label
var _more: Label
var _skip_button: CornerButton


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_old_msaa = get_viewport().msaa_3d
	# 4× takes over 100 MB on a big screen, which a phone may not have to spare.
	get_viewport().msaa_3d = Viewport.MSAA_2X if OS.has_feature("mobile") else Viewport.MSAA_4X
	get_viewport().scaling_3d_scale = Quality.room_scale(get_viewport())
	crt.visible = false

	_scan_view = SubViewport.new()
	_scan_view.size = Vector2i(640, 480)
	_scan_view.disable_3d = true
	_scan_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_scan_view)
	var bg := ColorRect.new()
	bg.color = GAME_BG
	bg.size = _scan_view.size
	_scan_view.add_child(bg)
	_scan = Control.new()
	_scan.size = _scan_view.size
	_scan.draw.connect(_draw_scan)
	_scan_view.add_child(_scan)

	_station = Station.new()
	_station.screen_texture = _scan_view.get_texture()
	add_child(_station)
	_station.chair.rotation.y = deg_to_rad(-65)
	_camera = Camera3D.new()
	_camera.near = 0.02
	_camera.far = 400.0
	_station.add_child(_camera)
	_camera.make_current()

	_shade = ColorRect.new()
	_shade.color = Color.BLACK
	_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_shade)
	_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_title = Label.new()
	_title.text = "Signal"
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	var spaced := FontVariation.new()
	spaced.base_font = get_theme_default_font()
	spaced.spacing_glyph = 14
	_title.add_theme_font_override("font", spaced)
	_title.add_theme_font_size_override("font_size", 84)
	_title.add_theme_color_override("font_color", Token.INK)
	_title.modulate.a = 0.0
	add_child(_title)
	_title.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_build_dialog()
	_skip_button = CornerButton.make("skip")
	_skip_button.tooltip_text = "Skip the intro (Esc)"
	_skip_button.pressed.connect(skip)
	add_child(_skip_button)
	_skip_button.position = Vector2(14, 16)
	_place_camera()


func _exit_tree() -> void:
	get_viewport().msaa_3d = _old_msaa
	get_viewport().scaling_3d_scale = 1.0


## Whether the room is on screen, and not just being prepared.
func is_ready() -> bool:
	return _station == null or _station.warm


func has_room() -> bool:
	return _station != null


## Makes the room cheaper to draw; see quality.gd.
func lighten(level: int) -> void:
	_station.lighten()
	get_viewport().msaa_3d = Viewport.MSAA_2X
	if level > 1:
		get_viewport().scaling_3d_scale = Quality.room_scale(get_viewport()) * 0.65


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


## A tap or Space: finish the line being typed, or go on to the next.
func tap() -> void:
	if _phase != "talk" or _line < 0:
		return
	if _letters < _text.text.length():
		_letters = _text.text.length()
	elif _line + 1 < LINES.size():
		_say(_line + 1)
	else:
		_enter("sit")


func skip() -> void:
	if _phase in ["talk", "sit", "zoom"]:
		_enter("title")


func _say(i: int) -> void:
	_line = i
	_letters = 0.0
	_text.text = LINES[i]
	_text.visible_characters = 0


func _enter(phase: String) -> void:
	_phase = phase
	_t = 0.0
	match phase:
		"title":
			# The monitor now fills the view, so the room can go and the game's
			# own monitor effect takes over.
			_box.visible = false
			_skip_button.visible = false
			_station.queue_free()
			_station = null
			_scan_view.queue_free()
			_shade.color = GAME_BG
			crt.visible = true
			crt.power = 1.0
			crt.glitch(0.8)
			synth.bell(261.6, 0.1, 0.5)
			synth.bell(392.0, 0.08, 0.7)
			synth.bell(523.3, 0.06, 0.9)
		"reveal":
			sky.visible = true
			main.receiver.visible = true
			sky.r = 0.0
			sky.glow = 0.0
			sky.set_mode("hint", 1.5)


func _process(delta: float) -> void:
	if _station and not _station.warm:
		_layout()  # still black
		return
	_t += delta
	_clock += delta
	match _phase:
		"talk":
			_talk(delta)
		"sit":
			_box.modulate.a = move_toward(_box.modulate.a, 0.0, delta * 4.0)
			_footsteps()
			_shot_at(2.2, "00b-intro-walk")
			_shot_at(4.9, "00c-intro-seated")
			if _t >= SIT_SEC:
				_enter("zoom")
		"zoom":
			var k := _t / ZOOM_SEC
			_scan.modulate.a = 1.0 - smoothstep(0.6, 0.95, k)
			_station.set_glass_fade(smoothstep(0.7, 1.0, k))
			_shot_at(ZOOM_SEC * 0.5, "00d-intro-zoom")
			if k >= 1.0:
				_enter("title")
		"title":
			_title.modulate.a = smoothstep(0.4, 1.2, _t) * (1.0 - smoothstep(TITLE_SEC - 0.8, TITLE_SEC, _t))
			_shot_at(2.2, "00e-intro-title")
			if _t >= TITLE_SEC:
				_enter("reveal")
		"reveal":
			_shade.color.a = 1.0 - smoothstep(0.0, REVEAL_SEC, _t)
			if _t >= REVEAL_SEC:
				finished.emit()
				queue_free()
				set_process(false)
				return
	if _station:
		_place_camera()
		_scan.queue_redraw()
	_layout()


func _talk(delta: float) -> void:
	_shade.color.a = 1.0 - smoothstep(0.3, 2.0, _clock)
	if _line < 0:
		if _clock > 2.2:
			synth.tone(880.0, 0.14, "sin", 0.05)
			synth.tone(1100.0, 0.14, "sin", 0.05, 0.16)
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
		_shot_at(0.0, "00a-intro-talk")
	if autoplay:
		if now < total:
			_t = 0.0
		elif _t > 1.2:
			_t = 0.0
			tap()


func _footsteps() -> void:
	if _steps < 4 and _t > 0.35 + _steps * 0.62:
		_steps += 1
		synth.tone(62.0 if _steps % 2 else 55.0, 0.12, "tri", 0.16)
	elif _steps == 4 and _t > 3.9:
		_steps += 1
		synth.tone(82.4, 0.2, "tri", 0.1)  # the chair takes your weight


func _shot_at(at: float, shot_name: String) -> void:
	if _t >= at and not _shot_done.has(shot_name):
		_shot_done[shot_name] = true
		main.shot(shot_name)


# --- the camera: your eyes ---

func _place_camera() -> void:
	var view := get_viewport_rect().size
	var portrait := view.y > view.x
	# In portrait the width is the scarce side, so that is the angle to fix.
	_camera.keep_aspect = Camera3D.KEEP_WIDTH if portrait else Camera3D.KEEP_HEIGHT
	_camera.fov = 44.0 if portrait else 50.0

	var screen := Station.SCREEN_AT
	var from_door := Vector3(0.0, 1.5, -0.7)
	var eye := DOOR
	var look := from_door
	var sway := Vector3.ZERO
	var calm := 1.0
	match _phase:
		"sit":
			var walk := smoothstep(0.0, 2.9, _t)
			var down := smoothstep(2.6, 4.4, _t)
			eye = DOOR.lerp(ASIDE, walk).lerp(SEAT, down)
			sway.y = sin(_t / 0.62 * TAU * 0.5) * 0.008 * smoothstep(0.0, 0.5, _t) * (1.0 - smoothstep(2.3, 2.9, _t))
			look = from_door.lerp(screen + GLANCE, smoothstep(0.8, 3.6, _t))
			_station.chair.rotation.y = deg_to_rad(-65) * (1.0 - smoothstep(2.8, 4.4, _t))
		"zoom":
			# Stop where the glass just overfills the view, whatever its shape.
			var half := tan(deg_to_rad(_camera.fov) * 0.5)
			var tan_v := half * view.y / view.x if portrait else half
			var tan_h := half if portrait else half * view.x / view.y
			var near := minf(Station.SCREEN_SIZE.y * 0.5 / tan_v, Station.SCREEN_SIZE.x * 0.5 / tan_h) * 0.94
			var k := smoothstep(0.0, 1.0, _t / ZOOM_SEC)
			eye = SEAT.lerp(screen + Vector3(0, 0, near), k)
			look = screen + GLANCE * (1.0 - k)
			calm = 1.0 - k
	# Steps and breathing move your head but don't turn it. Aiming from the swayed
	# position would tilt the view, and swing everything far outside the window.
	sway += Vector3(sin(_clock * 0.6) * 0.0012, sin(_clock * 1.3) * 0.001, 0.0) * calm
	_camera.look_at_from_position(eye, look)
	_camera.position += sway


func _layout() -> void:
	var view := get_viewport_rect().size
	position = Vector2.ZERO
	size = view
	var w := minf(view.x - 40.0, 760.0)
	var h := 138.0 if view.x > view.y else 168.0
	_box.size = Vector2(w, h)
	_box.position = Vector2((view.x - w) * 0.5, view.y - h - 36.0)


# --- what the monitor shows ---

func _draw_scan() -> void:
	var font := get_theme_default_font()
	var s := _scan.size
	var ink := Token.INK
	for i in range(1, 8):
		_scan.draw_line(Vector2(s.x * i / 8.0, 70), Vector2(s.x * i / 8.0, 400), Color(ink, 0.1), 1.0)
	for i in 6:
		_scan.draw_line(Vector2(30, 70 + i * 66), Vector2(s.x - 30, 70 + i * 66), Color(ink, 0.1), 1.0)
	# Noise floor, with one spike that comes and goes: three beats, then a rest.
	var beat := fmod(_clock, 3.2)
	var on := 0.12
	for i in 3:
		on = maxf(on, 1.0 - absf(beat - 0.4 - i * 0.55) / 0.22)
	var pts := PackedVector2Array()
	for i in 145:
		var x := 30.0 + i * (s.x - 60.0) / 144.0
		var y := 360.0 - randf() * 16.0 - sin(i * 0.31 + _clock) * 4.0
		y -= 250.0 * on * exp(-pow((x - s.x * 0.5) / 9.0, 2.0))
		pts.append(Vector2(x, y))
	_scan.draw_polyline(pts, ink, 2.5, true)
	_scan.draw_string(font, Vector2(30, 48), Receiver.FREQ, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, ink)
	if fmod(_clock, 1.0) < 0.6:
		_scan.draw_string(font, Vector2(30, 446), "SOURCE UNKNOWN", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Token.WARM)
