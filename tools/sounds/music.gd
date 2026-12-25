extends RefCounted
## What plays under the game. The music of the menu isn't here, but in make_menu_music.gd.
##
## Every partial of a loop has to fit a whole number of cycles in its length, so that it repeats seamlessly.


static func recipes() -> Dictionary:
	return {"drone": _drone(), "drone_warm": _drone_warm(), "swell": _swell()}


## The 0.25 Hz offsets give it its slow beat.
static func _drone() -> Dictionary:
	return {"length": 4.0, "loop": true, "parts": [
		[55.0, "tri", 0.25, 0.0, 0.0], [55.25, "tri", 0.10, 0.0, 0.0], [82.5, "sin", 0.15, 0.0, 0.0],
		[110.0, "sin", 0.09, 0.0, 0.0], [110.25, "sin", 0.04, 0.0, 0.0]]}


## Comes in over the drone when it gets warmer.
static func _drone_warm() -> Dictionary:
	return {"length": 4.0, "loop": true, "parts": [[69.25, "sin", 0.45, 0.0, 0.0], [138.5, "sin", 0.15, 0.0, 0.0]]}


static func _swell() -> Dictionary:
	var parts := []
	var chord := [220.0, 277.2, 329.6, 440.0, 554.4, 659.3]
	for i in chord.size():
		parts.append([chord[i], "sin", 0.11, 1.0 + i * 0.18, 7.0])
	return {"length": 7.05, "parts": parts}
