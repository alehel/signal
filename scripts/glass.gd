class_name Glass
extends Control
## The part of the window that shows what is on the monitor. The game, its keys and its
## buttons are all inside it, and are laid out by its size and not by the window's.
##
## In the menu and while you walk around the station it is the whole window. In the game
## it is a 4:3 screen nearly as high as the window, with the room around it (see room.gd).

const FILL := 0.92  ## How much of the window's height the monitor takes. The rest is bezel, above and below.

## Whether it is the whole window, and not just the monitor.
var whole := true:
	set(v):
		whole = v
		fit()

var _ground: ColorRect  ## Hides the room behind the game.


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	_ground = ColorRect.new()
	_ground.color = Intro.GAME_BG
	_ground.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_ground)
	_ground.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fit()


func _process(_delta: float) -> void:
	fit()


func fit() -> void:
	if not is_inside_tree():
		return
	var view := get_viewport_rect().size
	size = view if whole else monitor_size(view)
	position = (view - size) * 0.5
	_ground.visible = not whole


## The biggest screen of the monitor's shape that fits in a window, with some bezel round it.
static func monitor_size(view: Vector2) -> Vector2:
	var shape := Station.SCREEN_SIZE.x / Station.SCREEN_SIZE.y
	return Vector2(minf(view.x, view.y * shape), minf(view.y, view.x / shape)) * FILL


## From a place in the window to one in here. Outside the monitor, the nearest place on it.
func place(at: Vector2) -> Vector2:
	var rim := Vector2(48, 48)
	return at - position if whole else (at - position).clamp(rim, size - rim)
