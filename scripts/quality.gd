class_name Quality
extends Node
## Watches the frame rate and, on a computer that can't keep up, gives up the
## things that cost the most and show the least. Nothing changes on one that can.
##
## In the intro: the room without lamp shadows and with coarser smoothing, then
## at a lower resolution. In the game: the phone version of the monitor effect.

const SLOW := 1.0 / 40.0  ## Seconds per frame that count as too slow.
const WINDOW := 1.5       ## Seconds to measure before deciding.
const SETTLE := 1.0       ## Seconds to leave out after a change or a pause.

## The lines the player chose in the settings, or 0 to let the game choose.
static var room_lines := 0

var main: Main
var _room_level := 0
var _last := 0
var _wait := SETTLE
var _sum := 0.0
var _frames := 0


## The 3D resolution for the intro. Big screens get at most 1440 lines (phones
## 1080), which can't be told apart at that size and saves a lot of drawing. A
## resolution chosen in the settings goes before that.
static func room_scale(view: Viewport) -> float:
	var px := (view as Window).size
	var most := 1080.0 if OS.has_feature("mobile") else 1440.0
	if room_lines:
		most = room_lines
	var k := most / maxf(1.0, minf(px.x, px.y))
	return k if k < 0.9 else 1.0  # just under full size only blurs


func _process(_delta: float) -> void:
	# Real time, so that --fast doesn't matter.
	var now := Time.get_ticks_usec()
	var dt := (now - _last) / 1e6
	_last = now
	# A covered or unfocused window is slowed down by the system, not by us, and
	# the room is still being prepared while its shaders compile.
	if not get_window().has_focus() or dt > 0.5 or (main.intro and not main.intro.is_ready()):
		_restart_count()
		return
	if _wait > 0.0:
		_wait -= dt
		return
	_sum += dt
	_frames += 1
	if _sum < WINDOW:
		return
	var slow := _sum / _frames > SLOW
	_sum = 0.0
	_frames = 0
	if slow:
		_step_down()


func _restart_count() -> void:
	_wait = SETTLE
	_sum = 0.0
	_frames = 0


func _step_down() -> void:
	if main.intro and main.intro.has_room():
		if _room_level < 2:
			_room_level += 1
			main.intro.lighten(_room_level)
			_restart_count()
	elif not main.crt.is_light:
		main.crt.lighten()
		_restart_count()
