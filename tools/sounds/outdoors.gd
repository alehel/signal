extends RefCounted
## On the way to the big dish: the gate, and the power cabinet.


static func recipes() -> Dictionary:
	return {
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
