extends RefCounted
## The wind, and what is on the way to the big dish: the gate, and the power cabinet.


static func recipes() -> Dictionary:
	return {
		"wind": _wind(),
		# The lock of the gate.
		"lock_wheel": SoundRenderer.tone(1174.7, 0.025, "tri"),
		"gate_locked": SoundRenderer.notes([[98.0, 0.10, "tri"], [92.5, 0.10, "tri", 0.833, 0.12]]),
		"gate_open": SoundRenderer.tone(146.8, 0.12, "tri"),
		# The cabinet.
		"cabinet_doors": SoundRenderer.notes([[196.0, 0.08, "tri"], [92.5, 0.12, "tri", 1.0, 0.5]]),
		"fuse_take": SoundRenderer.tone(987.8, 0.04, "tri"),
		"fuse_put": SoundRenderer.notes([[783.99, 0.04, "tri", 0.857], [587.3, 0.05, "tri", 1.0, 0.10]]),
		"stuck": SoundRenderer.tone(130.8, 0.06, "tri"),
		"lever": SoundRenderer.notes([[164.8, 0.08, "tri"], [659.3, 0.10, "sin", 0.3125, 0.08]]),
		"lever_main": SoundRenderer.tone(164.8, 0.08, "tri"),  # the one that brings the power back
		"lever_trip": SoundRenderer.tone(110.0, 0.08, "tri")}


## A moderate breeze over open land: a low rush that hardly changes, and the thinner sound of bare twigs that comes and goes.
## How loud it is follows the gusts, and that is up to the game.
static func _wind() -> Dictionary:
	const HELD := 100000.0  # so long that it doesn't fade
	var parts := [[0.0, "deep noise", 0.34, 0.0, 0.0], [240.0, "snap", 0.30, 0.01, HELD], [900.0, "snap", 0.045, 0.01, HELD]]
	for swell: Array in [[430.0, 0.30, 0.0], [620.0, 0.20, 3.1], [380.0, 0.32, 6.4], [1500.0, 0.05, 5.0], [540.0, 0.24, 9.8], [1900.0, 0.045, 11.0]]:
		parts.append([swell[0], "snap", swell[1], 2.2, 9.0, swell[2]])
	return {"length": 18.0, "loop": true, "blend": 1.5, "parts": parts}
