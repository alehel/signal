extends RefCounted
## On the way to the big dish: the gate, and the power cabinet.


static func recipes() -> Dictionary:
	return {
		# The lock of the gate.
		"lock_wheel": SoundRenderer.tone(1174.7, 0.025, "tri"),
		"gate_locked": SoundRenderer.notes([[98.0, 0.10, "tri"], [92.5, 0.10, "tri", 0.833, 0.12]]),
		"gate_open": SoundRenderer.tone(146.8, 0.12, "tri"),
		# The sliding doors of the van: the latch, the wheels on the rail, and the end of it.
		"van_open": {"length": 1.3, "parts": [[1700.0, "snap", 0.9, 0.0, 0.035], [420.0, "snap", 0.8, 0.0, 0.060, 0.02], [0.0, "deep noise", 0.7, 0.35, 1.3, 0.10], [140.0, "snap", 1.4, 0.0, 0.14, 0.92], [900.0, "snap", 0.4, 0.0, 0.04, 0.92]]},
		"van_shut": {"length": 1.4, "parts": [[420.0, "snap", 0.4, 0.0, 0.050], [0.0, "deep noise", 0.7, 0.45, 1.2, 0.02], [95.0, "snap", 2.2, 0.0, 0.24, 0.86], [1300.0, "snap", 0.9, 0.0, 0.045, 0.87], [2100.0, "snap", 0.5, 0.0, 0.03, 0.91]]},
		# The cabinet.
		"cabinet_doors": SoundRenderer.notes([[196.0, 0.08, "tri"], [92.5, 0.12, "tri", 1.0, 0.5]]),
		"fuse_take": SoundRenderer.tone(987.8, 0.04, "tri"),
		"fuse_put": SoundRenderer.notes([[783.99, 0.04, "tri", 0.857], [587.3, 0.05, "tri", 1.0, 0.10]]),
		"stuck": SoundRenderer.tone(130.8, 0.06, "tri"),
		"lever": SoundRenderer.notes([[164.8, 0.08, "tri"], [659.3, 0.10, "sin", 0.3125, 0.08]]),
		"lever_main": SoundRenderer.tone(164.8, 0.08, "tri"),  # the one that brings the power back
		"lever_trip": SoundRenderer.tone(110.0, 0.08, "tri")}
