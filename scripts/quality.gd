class_name Quality
extends RefCounted
## How well the game is drawn, as chosen in the settings. It never changes by itself.

## What each choice stands for.
const PRESETS := {
	"high": {"smoothing": 4, "shadows": true, "grass": true, "monitor": true},
	"medium": {"smoothing": 2, "shadows": true, "grass": false, "monitor": true},
	"low": {"smoothing": 0, "shadows": false, "grass": false, "monitor": false},
}

static var _chosen: Dictionary = PRESETS.high

## How many lines the 3D room is drawn with at most, or 0 for as many as the screen has.
static var room_lines := 0


## Takes what was chosen in the settings.
static func choose(settings: Settings) -> void:
	_chosen = settings.drawing()


## How finely to draw the 3D room, where 1 is as finely as the window.
static func room_scale(view: Viewport) -> float:
	if not room_lines:
		return 1.0
	var px := (view as Window).size
	var k := room_lines / maxf(1.0, minf(px.x, px.y))
	return k if k < 0.9 else 1.0  # just under full size only blurs


static func smoothing() -> Viewport.MSAA:
	match int(_chosen.smoothing):
		4: return Viewport.MSAA_4X
		2: return Viewport.MSAA_2X
	return Viewport.MSAA_DISABLED


static func has_shadows() -> bool:
	return _chosen.shadows


## Whether all of the grass is there, and at the end all of the stones and smoke.
static func has_all_grass() -> bool:
	return _chosen.grass


## Whether the monitor has the good version of its effect; see crt.gd.
static func has_full_monitor() -> bool:
	return _chosen.monitor
