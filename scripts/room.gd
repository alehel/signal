class_name Room
extends Control
## The station, and what you see of it around the monitor during the game: its bezel and
## the wall behind, from where the intro's camera ends up.
##
## Nothing moves out there, so the game only shows a still of it, which costs next to
## nothing. The still is drawn again when the window changes.

const LENS := 25.0       ## The camera's field of view in front of the monitor. Narrow, so the bezel doesn't hide what is behind it.
const LIVE_SEC := 1.5    ## Until the picture is frozen: long enough for a light that was just switched on.
const FADE_SEC := 1.2
const DIM := 0.5         ## How bright the still is during the game: with every lamp on, it would outshine the monitor.
                         ## The intro gets there while you lean in (see _draw_dimming() in intro.gd).

var station: Station

## How bright the still is, 0 to 1. The monitor's effect needs it as well (see crt.gd).
var light := 0.0:
	set(v):
		light = v
		_still.modulate.a = v

var _view: SubViewport
var _camera: Camera3D
var _still: TextureRect
var _live := 0.0  ## Seconds left until the still is frozen.


func _init() -> void:
	station = Station.new()


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	get_window().disable_3d = false
	add_child(station)
	var dark := ColorRect.new()
	dark.color = Color.BLACK
	dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dark)
	dark.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_view = SubViewport.new()
	_view.msaa_3d = Viewport.MSAA_4X
	_view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	# The same shadows as the window has.
	var win := get_window()
	_view.positional_shadow_atlas_size = win.positional_shadow_atlas_size
	_view.positional_shadow_atlas_16_bits = win.positional_shadow_atlas_16_bits
	for i in 4:
		_view.set_positional_shadow_atlas_quadrant_subdiv(i, win.get_positional_shadow_atlas_quadrant_subdiv(i))
	add_child(_view)
	_camera = Camera3D.new()
	_view.add_child(_camera)
	_still = TextureRect.new()
	_still.texture = _view.get_texture()
	_still.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_still.stretch_mode = TextureRect.STRETCH_SCALE
	_still.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_still)
	_still.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	light = 0.0


func _exit_tree() -> void:
	get_window().disable_3d = false


func is_ready() -> bool:
	return station.warm


func texture() -> Texture2D:
	return _view.get_texture()


## How far from the glass the camera must be for it to fill the monitor's part of the window.
static func distance(view: Vector2) -> float:
	return Station.SCREEN_SIZE.y * 0.5 * view.y / Glass.monitor_size(view).y / tan(deg_to_rad(LENS) * 0.5)


static func face_glass(camera: Camera3D, view: Vector2) -> void:
	camera.fov = LENS
	camera.near = 0.02
	camera.far = 500.0
	camera.look_at_from_position(Station.SCREEN_AT + Vector3(0, 0, distance(view)), Station.SCREEN_AT)


## Starts drawing the still, which takes a frame. Done just before surround(), nothing
## shows of the change.
func prepare() -> void:
	station.shows_all = true
	_live = INF
	refresh()
	_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS


## Shows the still instead of the room itself. Comes up from black if the room is still
## being prepared, or if asked to.
func surround(from_black := false) -> void:
	station.leave_be()
	visible = true
	get_window().disable_3d = true
	if not station.warm:
		from_black = true
	if _live == 0.0:
		prepare()
		if DisplayServer.get_name() != "headless":
			await RenderingServer.frame_post_draw  # there is no picture before that
	while not station.warm:
		await get_tree().process_frame
	_live = LIVE_SEC
	if from_black:
		create_tween().tween_property(self, "light", DIM, FADE_SEC)
	else:
		light = DIM


## The room itself again, instead of the still: you get up from the monitor.
func wake() -> void:
	_live = 0.0
	_view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	station.shows_all = false
	station.process_mode = Node.PROCESS_MODE_INHERIT
	get_window().disable_3d = false


## Fits the still to the window and the settings.
func refresh() -> void:
	if _live == 0.0 and not visible:
		return  # the intro is still in the room
	_view.size = Vector2i(Vector2(get_window().size) * Quality.room_scale(get_window())).max(Vector2i(2, 2))
	face_glass(_camera, get_viewport_rect().size)
	if _live <= 0.0:
		_view.render_target_update_mode = SubViewport.UPDATE_ONCE


func _process(delta: float) -> void:
	if _live > 0.0:
		_live -= delta
		if _live <= 0.0:
			_live = 0.0
			_view.render_target_update_mode = SubViewport.UPDATE_DISABLED
			station.process_mode = Node.PROCESS_MODE_DISABLED
