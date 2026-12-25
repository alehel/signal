extends RefCounted
## The end of the world.


static func recipes() -> Dictionary:
	var all := {"crash": _crash(), "roar": _roar(), "howl": _howl(), "groan": _groan(), "ears": _ears()}
	for i in 4:
		all["boom_%d" % i] = _boom(i)
	return all


## The ground bursts open. The first two are close by, and the others far away: no crack, and it rolls in over the mountains.
static func _boom(which: int) -> Dictionary:
	if which > 1:
		return {"length": 5.0, "drive": 2.0, "parts": [[[41.0, 36.0][which - 2], "drop", 0.6, 0.05, 1.8],
			[900.0, "blast", 0.8, 0.10, 3.4], [500.0, "blast", 0.6, 0.5, 3.8, 0.7 + which * 0.1]]}
	return {"length": 4.6, "drive": 3.0, "parts": [[[52.0, 45.0][which], "drop", 1.0, 0.002, 1.3], [0.0, "noise", 0.7, 0.0005, 0.06],
		[5000.0, "blast", 1.0, 0.002, 2.8], [1200.0, "blast", 0.5, 0.25, 3.6, 0.6 + which * 0.2]]}


## Fire everywhere. It swells and dies away.
static func _roar() -> Dictionary:
	return {"length": 5.6, "parts": [[0.0, "deep noise", 0.8, 1.8, 5.6]]}


## Something enormous comes down.
static func _crash() -> Dictionary:
	var parts := [[0.0, "noise", 1.0, 0.0005, 0.09], [44.0, "drop", 1.3, 0.001, 2.0], [7000.0, "blast", 1.4, 0.001, 4.0],
		[38.0, "drop", 0.9, 0.002, 1.8, 0.17], [3000.0, "blast", 0.7, 0.004, 2.5, 0.17],  # it goes off twice
		[1100.0, "blast", 0.45, 0.5, 5.0, 0.8]]  # and comes back from the mountains
	for i in 7:  # and what falls after it
		parts.append([2600.0 - i * 250.0, "blast", 0.55 - i * 0.05, 0.003, 0.5, [0.55, 0.83, 1.02, 1.4, 1.75, 2.3, 2.9][i]])
	return {"length": 6.0, "drive": 2.4, "parts": parts}


## "Them". It is felt more than heard, and no two of its notes go together.
static func _howl() -> Dictionary:
	var parts := []
	for i in 7:
		parts.append([[41.2, 43.9, 61.7, 65.9, 87.3, 92.6, 130.0][i], "tri", [0.30, 0.30, 0.22, 0.22, 0.14, 0.14, 0.07][i], 1.1 + i * 0.12, 5.4 - i * 0.2])
	return {"length": 5.5, "parts": parts}


## Steel that gives way.
static func _groan() -> Dictionary:
	var parts := [[0.0, "deep noise", 0.4, 0.8, 5.0]]
	for i in 7:
		parts.append([[61.0, 97.5, 88.0, 73.4, 116.0, 66.5, 55.0][i], "tri", 0.30, 0.25, 1.1, i * 0.62 + (i % 3) * 0.11])
	return {"length": 5.6, "parts": parts}


## What is left in your ears after a blast.
static func _ears() -> Dictionary:
	return {"length": 5.0, "parts": [[3140.0, "sin", 0.6, 0.02, 5.0], [3155.0, "sin", 0.4, 0.02, 4.0]]}
