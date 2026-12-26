class_name LiveSounds
extends RefCounted
## The recipes for the sounds that depend on what happens in the game, which are made while you play. Those that are
## always the same are files instead, and their recipes are in tools/sounds/. sound_renderer.gd says how a recipe is written.
##
## Keep them short: a long one would hold up the game while it is made.


## One foot is a bit heavier than the other. `foot` is 0 or 1.
static func step(foot: int) -> Dictionary:
	return SoundRenderer.tone([55.0, 62.0][foot], 0.12, "tri")


## On top of the step itself. No two are the same.
static func gravel() -> Dictionary:
	var it := SoundRenderer.tone(0.0, 0.09, "noise")
	it.seed = randi()
	return it


## `speed` is in degrees a second.
static func dish_motor(speed: float) -> Dictionary:
	return SoundRenderer.tone(73.4 + speed, 0.12, "tri")


## `note` is 0 to 3.
static func phone_voice(note: int) -> Dictionary:
	return SoundRenderer.tone([196.0, 220.0, 233.1, 207.7][note], 0.06, "tri")


## Lower as the end comes closer. `part` is how far it has come, from 0 to 1.
static func lights_out(part: float) -> Dictionary:
	return SoundRenderer.tone(lerpf(660.0, 220.0, part), 0.2)


## One dot more. `i` is how many there were.
static func count(i: int) -> Dictionary:
	return SoundRenderer.tone(880.0 + i * 110.0, 0.14)


## One dot less. `i` is how many have gone.
static func take_away(i: int) -> Dictionary:
	return SoundRenderer.tone(660.0 - i * 120.0, 0.2)


## A bit of a picture coming in, like slow-scan radio. `i` is 0 to 5.
static func chirp(i: int) -> Dictionary:
	return SoundRenderer.tone(1200.0 + i * 180.0, 0.05)


## A burst of hot water in the coffee maker: bubbles that push their way up a narrow pipe. No two are the same.
## `part` is how much of the water has come up, from 0 to 1. The last of it spits, as steam comes with it.
static func coffee(part: float) -> Dictionary:
	var spit := smoothstep(0.85, 1.0, part)
	var parts := [[2600.0, "snap", 0.10 + 0.25 * spit, 0.10, 0.60, 0.0]]
	for i in randi_range(5, 8) + roundi(4.0 * spit):
		var pitch := randf_range(260.0, 620.0) * (1.0 + 0.8 * spit)
		parts.append([pitch, "snap", randf_range(0.4, 1.0), 0.008, randf_range(0.05, 0.11), randf_range(0.0, 0.50)])
	return {"length": 0.65, "parts": parts}
