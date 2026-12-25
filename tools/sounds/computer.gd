extends RefCounted
## The station's computer, before the signal: the bulletin board, the receiver, and the steering of the dish.


static func recipes() -> Dictionary:
	return {
		"start": SoundRenderer.tone(1046.5, 0.12, "tri"),
		"boot_line": SoundRenderer.tone(1760.0, 0.02, "tri"),
		"key": SoundRenderer.tone(1318.5, 0.03, "tri"),
		"modem": _modem(),
		"pulse": SoundRenderer.tone(293.7, 0.35),  # the signal, in the noise
		"hiss": {"length": 3.0, "loop": true, "parts": [[0.0, "noise", 0.6, 0.0, 0.0]]}}


## The number, the answer, and then the two of them agreeing.
static func _modem() -> Dictionary:
	const LOW := [941.0, 697.0, 697.0, 697.0, 770.0, 770.0]  # the two notes of each digit
	const HIGH := [1336.0, 1209.0, 1336.0, 1477.0, 1209.0, 1336.0]
	var dialled := []
	for i in 7:
		var n: int = [5, 5, 5, 0, 1, 4, 2][i]
		dialled += [[LOW[n], 0.09, "sin", 0.8, 0.3 + i * 0.13], [HIGH[n], 0.09, "sin", 0.8, 0.3 + i * 0.13]]
	dialled.append([2100.0, 0.8, "sin", 0.8, 1.8])
	var parts: Array = SoundRenderer.notes(dialled).parts
	parts += [[1200.0, "sin", 0.5, 0.02, 1.0, 2.7], [2400.0, "sin", 0.4, 0.02, 1.2, 3.0], [1800.0, "tri", 0.3, 0.02, 1.1, 3.2], [0.0, "noise", 0.6, 0.05, 1.2, 3.2]]
	return {"length": 4.4, "parts": parts}
