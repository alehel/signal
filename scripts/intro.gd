class_name Intro
extends Control
## The opening. It is dark, and a phone starts to ring. The light comes on, and you
## are standing in the station at night, free to walk around. Answer the phone, and
## someone says a signal has been picked up. Use the computer, and you sit down and
## lean into its screen, the title comes up, and then the game begins on that screen.
##
## You can also make the bed, in two goes.
##
## Phases: "dark" (the phone rings), "light" (the light comes on), "roam" (you walk
## around), "tidy" (the view goes dark for a moment while something on the bed is put
## in place), "talk" (the call; it's on speaker, so you can still walk), "roam" again,
## and then "sit", "zoom", "title", "reveal". The computer can be used without
## answering the phone. skip() jumps to the title.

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

const EYES := 1.64             ## Height of your eyes when standing.
const DOOR := Vector2(-0.35, 3.6)  ## Where you start. On the floor: x and z.
const AT_PHONE := Vector2(-0.66, 0.82)
const AT_BED := Vector2(-1.0, 2.75)
const ASIDE := Vector2(0.62, 1.35)  ## Beside the chair, where you sit down from.
const FLOOR := Rect2(-2.3, 0.7, 4.6, 3.6)  ## Where you can walk: clear of the walls and all but the chair, the bed and the night stand.
const CHAIR := Vector2(0.0, 0.98)
const CHAIR_ROOM := 0.56       ## How close to the middle of the chair you can get.
const BED_CORNER := Vector2(-1.4, 2.38)  ## You can't be both left of this and behind it.
const STAND_CORNER := Vector2(-0.98, 4.04)  ## The same for the night stand.
const SPEED := 1.5             ## Metres per second.
const TURN_SPEED := 1.7        ## Radians per second, with the arrow keys.
const STEP := 0.72             ## Metres between footsteps.
const DRAG := 8.0              ## A press that moves further than this looks around instead of clicking.
const RING_EVERY := 4.0
const DARK_SEC := 2.2          ## Until the light is switched on: long enough to hear one ring.
const LIGHT_SEC := 1.2         ## From the click of the switch to a steady light.
const TIDY_SEC := 1.3
const TIDY_AT := 0.5           ## When things have moved: halfway through the dark.

const SEAT := Vector3(0.0, 1.3, 0.83)
const GLANCE := Vector3(0.0, -0.125, 0.0)  ## From the glass to where you look once seated, so the desk is in view.
const SIT_SEC := 2.6
const ZOOM_SEC := 3.2
const TITLE_SEC := 4.0
const REVEAL_SEC := 1.6

var main: Main
var synth: Synth
var crt: Crt
var sky: Starfield
var autoplay := false

var _phase := "dark"
var _t := 0.0          ## Seconds into the phase.
var _clock := 0.0
var _line := -1
var _letters := 0.0
var _shot_done := {}

var _at := DOOR
var _yaw := 0.0            ## 0 faces the desk; positive is to the left.
var _pitch := 0.0
var _gaze := Vector3.INF   ## Something your head is turning towards, or INF.
var _goal := Vector2.INF   ## Where you are walking to by yourself, or INF.
var _errand := ""          ## What you will use when you get there.
var _pace := 0.0           ## 0 standing, 1 walking.
var _walked := 0.0         ## Metres, for the footsteps.
var _from := Vector3.ZERO  ## Where your eyes were when you began to sit down.
var _answered := false
var _next_ring := 0.5
var _tidied := false       ## Whether this go at the bed has been done.
var _pressed := false
var _dragged := 0.0
var _by_keys := false      ## Whether the keyboard was used last, and not the mouse.
var _pointing := false     ## Whether the mouse has moved since the keyboard was used.

var _old_msaa: Viewport.MSAA
var _coarser := 1.0        ## Less than 1 on a computer that can't keep up.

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
var _hint: Label
var _tag: Label            ## Names the thing you are pointing at.


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_old_msaa = get_viewport().msaa_3d
	# 4× takes over 100 MB on a big screen, which a phone may not have to spare.
	get_viewport().msaa_3d = Viewport.MSAA_2X if OS.has_feature("mobile") else Viewport.MSAA_4X
	rescale()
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
	_skip_button.visible = false
	_build_hints()
	_face(Vector3(-0.1, 1.35, -0.7), 1.0)
	_place_camera()


func _exit_tree() -> void:
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)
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


func _build_hints() -> void:
	_hint = Label.new()
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hint.add_theme_font_size_override("font_size", 17)
	_hint.text = "Tap the floor to walk. Drag to look around.\nThe phone is ringing: tap it to answer." if _is_touch() \
		else "Walk with W A S D or the arrow keys, or click the floor. Drag to look around.\nThe phone is ringing: click it to answer."
	_tag = Label.new()
	_tag.add_theme_font_size_override("font_size", 16)
	for l: Label in [_hint, _tag]:
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		l.add_theme_color_override("font_color", Token.INK)
		l.add_theme_color_override("font_outline_color", Color(0.01, 0.03, 0.03, 0.9))
		l.add_theme_constant_override("outline_size", 8)
		l.modulate.a = 0.0
		add_child(l)


static func _is_touch() -> bool:
	return OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios")


## The mouse, or a finger: a drag looks around, a click uses or walks. Also E, which
## uses what you face. Returns whether the event was for us.
func handle(event: InputEvent) -> bool:
	var button := event as InputEventMouseButton
	if button and button.button_index == MOUSE_BUTTON_LEFT:
		_by_keys = false
		if button.pressed:
			_pressed = true
			_dragged = 0.0
		elif _pressed:
			_pressed = false
			if _dragged < DRAG:
				_click(button.position)
		return true
	var motion := event as InputEventMouseMotion
	if motion:
		_by_keys = false
		_pointing = true
		if _pressed and _can_walk():
			_dragged += motion.relative.length()
			if _dragged >= DRAG:
				# The room follows the pointer, as if you had taken hold of it.
				var view := get_viewport_rect().size
				var per_px := deg_to_rad(_camera.fov) / minf(view.x, view.y) * 1.3
				_turn(motion.relative.x * per_px, motion.relative.y * per_px)
		return true
	var key := event as InputEventKey
	if key and key.pressed and not key.echo and key.physical_keycode == KEY_E and _can_walk():
		tap()
		return true
	return false


func _click(pos: Vector2) -> void:
	if _phase == "talk":
		tap()
	elif _phase == "roam":
		var thing := _thing_at(pos)
		if thing:
			_use(thing)
			return
		var ray := _camera.project_ray_normal(pos)
		if ray.y < -0.02:
			var spot := _camera.position - ray * (_camera.position.y / ray.y)
			_goal = _clear(Vector2(spot.x, spot.z))
			_errand = ""
			_gaze = Vector3.INF


## Space, Enter or E: use what you are facing. During the call, or for a tap then:
## finish the line being typed, or go on to the next.
func tap() -> void:
	if _phase == "roam":
		var thing := _thing_ahead()
		if thing:
			_use(thing)
		return
	if _phase != "talk" or _line < 0:
		return
	if _letters < _text.text.length():
		_letters = _text.text.length()
	elif _line + 1 < LINES.size():
		_say(_line + 1)
	else:
		_enter("roam")


func skip() -> void:
	if _phase in ["dark", "light", "roam", "tidy", "talk", "sit", "zoom"]:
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
		"light":
			main.show_corners(true)
			_skip_button.visible = true
			# The click of the switch. The tube tries once before it catches.
			synth.tone(1568.0, 0.03, "tri", 0.12)
			synth.tone(392.0, 0.04, "tri", 0.12, 0.02)
			synth.tone(2637.0, 0.05, "sin", 0.03, 0.15)
			synth.tone(2637.0, 0.05, "sin", 0.04, 0.6)
		"talk":
			_answered = true
			_station.phone = "speaker"
			synth.tone(1100.0, 0.06, "tri", 0.05)
			_gaze = Station.SCREEN_AT + Vector3(-0.2, 0.05, 0.0)
		"roam":
			_station.phone = "idle"
			synth.tone(880.0, 0.06, "tri", 0.05)
			_hint.text = "%s the computer to sit down." % ("Tap" if _is_touch() else "Click")
		"tidy":
			_tidied = false
		"sit":
			_from = Vector3(_at.x, EYES, _at.y)
			synth.tone(82.4, 0.2, "tri", 0.1, 1.3)  # the chair takes your weight
		"title":
			main.show_corners(true)  # in case the light never came on
			_hint.visible = false
			_tag.visible = false
			Input.set_default_cursor_shape(Input.CURSOR_ARROW)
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
	_t += delta
	_clock += delta
	if _station:
		_shade.color.a = _darkness()
		if _phase != "talk":
			_box.modulate.a = move_toward(_box.modulate.a, 0.0, delta * 4.0)
		_ring()
		_walk(delta)
		_show_hints(delta)
	match _phase:
		"dark":
			_shot_at(1.0, "00a-intro-dark")
			if _t >= DARK_SEC and _station.warm:
				_enter("light")
		"light":
			if _t >= LIGHT_SEC:
				# Not _enter(), which is for the end of the call.
				_phase = "roam"
				_t = 0.0
		"roam":
			if not _answered:
				_shot_at(2.6, "00a-intro-room")
			if autoplay and (_answered or _t > 3.0) and not _errand:
				if _answered:
					_use("bed" if _station.bed_made < 2 else "computer")
				else:
					_use("phone")
		"tidy":
			_tidy()
		"talk":
			_talk(delta)
		"sit":
			_shot_at(2.5, "00c-intro-seated")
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


## How black the view is, 0 to 1.
func _darkness() -> float:
	match _phase:
		"dark":
			return 1.0
		"light":
			# One dim flash, dark again, and then on. No faster: flicker can trigger seizures.
			if _t < 0.6:
				return 0.55 if _t > 0.15 and _t < 0.24 else 1.0
			return 0.35 * (1.0 - smoothstep(0.6, LIGHT_SEC, _t))
		"tidy":
			return smoothstep(0.0, 0.42, _t) * (1.0 - smoothstep(0.62, TIDY_SEC, _t))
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


## One go at the bed. What moves does so while the view is dark.
func _tidy() -> void:
	if not _tidied and _t >= TIDY_AT:
		_tidied = true
		_station.make_bed()
		# Two soft pats.
		synth.tone(73.4, 0.12, "tri", 0.12)
		synth.tone(65.4, 0.14, "tri", 0.10, 0.17)
	if _t >= TIDY_SEC:
		_shot_at(0.0, "00b-intro-bed%d" % _station.bed_made)
		# Not _enter(), which is for the end of the call.
		_phase = "roam"
		_t = 0.0


## The phone rings until you answer it, louder the closer you are.
func _ring() -> void:
	if _answered or _clock < _next_ring:
		return
	_next_ring = _clock + RING_EVERY
	_station.ring()
	synth.ring(0.12 / maxf(1.0, _at.distance_to(AT_PHONE) * 0.6))


# --- walking ---

func _can_walk() -> bool:
	return _phase in ["roam", "talk"]


func _walk(delta: float) -> void:
	var before := _at
	if _can_walk():
		var steer := _steer(delta)
		if steer != Vector2.ZERO:
			_goal = Vector2.INF
			_errand = ""
			_gaze = Vector3.INF
			_at = _clear(_at + steer * SPEED * delta)
		elif _goal.is_finite():
			_at = _clear(_at.move_toward(_way_to(_goal), SPEED * delta))
			if _at.distance_to(_goal) < 0.02:
				_goal = Vector2.INF
		if _gaze.is_finite() and _face(_gaze, 1.0 - exp(-4.0 * delta)):
			_gaze = Vector3.INF
		if _errand and not _goal.is_finite() and not _gaze.is_finite():
			var thing := _errand
			_errand = ""
			_enter({"phone": "talk", "bed": "tidy", "computer": "sit"}[thing])
	var moved := _at.distance_to(before)
	_pace = move_toward(_pace, minf(1.0, moved / maxf(delta * SPEED, 0.0001)), delta * 5.0)
	if floorf((_walked + moved) / STEP) > floorf(_walked / STEP):
		synth.tone(62.0 if int(_walked / STEP) % 2 else 55.0, 0.12, "tri", 0.16)
	_walked += moved


## Which way the keys say to walk, on the floor. Left and right arrow turn you instead.
func _steer(delta: float) -> Vector2:
	if main.settings.visible:
		return Vector2.ZERO  # the keys are for that
	var turn := Input.get_axis("ui_right", "ui_left")
	if turn:
		_turn(turn * TURN_SPEED * delta, 0.0)
	var ahead := float(Input.is_physical_key_pressed(KEY_W) or Input.is_action_pressed("ui_up")) \
		- float(Input.is_physical_key_pressed(KEY_S) or Input.is_action_pressed("ui_down"))
	var side := float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A))
	if turn or ahead or side:
		_by_keys = true
		_pointing = false
	return Vector2(side, -ahead).normalized().rotated(-_yaw)


## The nearest place to `p` where there is room to stand.
func _clear(p: Vector2) -> Vector2:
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


## Where to head for to reach `goal`: straight there, or past the bed or the chair if
## one is in the way.
func _way_to(goal: Vector2) -> Vector2:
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


## Turns your head by hand, which stops it turning by itself.
func _turn(yaw: float, pitch: float) -> void:
	_gaze = Vector3.INF
	_yaw = wrapf(_yaw + yaw, -PI, PI)
	_pitch = clampf(_pitch + pitch, -1.2, 0.9)


## Turns your head part of the way towards something. True once you face it.
func _face(at: Vector3, part: float) -> bool:
	var to := _angles(Vector3(_at.x, EYES, _at.y), at)
	_yaw = lerp_angle(_yaw, to.x, part)
	_pitch = lerpf(_pitch, to.y, part)
	return absf(angle_difference(_yaw, to.x)) + absf(_pitch - to.y) < 0.04


## Yaw and pitch for looking from one point to another.
static func _angles(from: Vector3, to: Vector3) -> Vector2:
	var d := to - from
	return Vector2(atan2(-d.x, -d.z), atan2(d.y, Vector2(d.x, d.z).length()))


static func _direction(yaw: float, pitch: float) -> Vector3:
	return Vector3(-sin(yaw) * cos(pitch), sin(pitch), -cos(yaw) * cos(pitch))


# --- the phone, the computer and the bed ---

## What can be used now.
func _things() -> Array:
	if _phase != "roam":
		return []
	var things := ["computer"] if _answered else ["phone", "computer"]
	if _station.bed_made < 2:
		things.append("bed")
	return things


## What using it does, in words.
func _label(thing: String) -> String:
	match thing:
		"phone": return "Answer the phone"
		"computer": return "Sit down at the computer"
	return "Straighten the pillows" if _station.bed_made == 0 else "Straighten the duvet"


## Walk up to something, and then use it.
func _use(thing: String) -> void:
	_errand = thing
	_goal = {"phone": AT_PHONE, "bed": AT_BED, "computer": ASIDE}[thing]
	_gaze = _middle(thing)


static func _middle(thing: String) -> Vector3:
	return (Station.USABLE[thing][0] as AABB).get_center()


## The thing under a point on the screen, or "".
func _thing_at(pos: Vector2) -> String:
	var from := _camera.project_ray_origin(pos)
	var ray := _camera.project_ray_normal(pos)
	for thing in _things():
		var boxes: Array = Station.USABLE[thing]
		if thing == "bed" and _station.bed_made == 0:
			boxes = boxes + [Station.CUSHION]
		for box: AABB in boxes:
			# Easier to hit from across the room.
			if box.grow(0.012 * from.distance_to(box.get_center())).intersects_ray(from, ray) != null:
				return thing
	return ""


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


func _show_hints(delta: float) -> void:
	var idle := _phase == "roam" and not _errand
	_hint.modulate.a = move_toward(_hint.modulate.a, 1.0 if idle else 0.0, delta * 2.0)
	var thing := ""
	if idle and not _pressed:
		if _by_keys:
			thing = _thing_ahead()
		elif _pointing and not _is_touch() and not get_viewport().gui_get_hovered_control() is BaseButton:
			thing = _thing_at(get_viewport().get_mouse_position())
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if thing and not _by_keys else Input.CURSOR_ARROW)
	if not thing and _hint.modulate.a > 0.5:
		# Point out what comes next, while it's in view.
		var next := "computer" if _answered else "phone"
		if _camera.is_position_in_frustum(_middle(next)):
			thing = next
		else:
			thing = _thing_ahead()
	_tag.modulate.a = move_toward(_tag.modulate.a, 1.0 if thing else 0.0, delta * 6.0)
	if thing:
		_tag.text = _label(thing)
		_tag.reset_size()
		var box: AABB = Station.USABLE[thing][0]
		var top := _camera.unproject_position(box.get_center() + Vector3(0, box.size.y * 0.5 + 0.03, 0))
		var room := get_viewport_rect().size - _tag.size - Vector2(8, 8)
		_tag.position = (top - Vector2(_tag.size.x * 0.5, _tag.size.y)).clamp(Vector2(8, 8), room)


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
	var eye := Vector3(_at.x, EYES, _at.y)
	var look := eye + _direction(_yaw, _pitch)
	var sway := Vector3.ZERO
	var calm := 1.0
	match _phase:
		"roam", "tidy", "talk":
			sway.y = sin(_walked / STEP * TAU) * 0.008 * _pace
		"sit":
			var down := smoothstep(0.1, 2.0, _t)
			var turned := smoothstep(0.0, 1.8, _t)
			var to := _angles(SEAT, screen + GLANCE)
			eye = _from.lerp(SEAT, down)
			look = eye + _direction(lerp_angle(_yaw, to.x, turned), lerpf(_pitch, to.y, turned))
			_station.chair.rotation.y = deg_to_rad(-65) * (1.0 - smoothstep(0.3, 2.0, _t))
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
	_hint.size = Vector2(w, 60.0)
	_hint.position = Vector2((view.x - w) * 0.5, view.y - 60.0 - 28.0)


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
