class_name NetEvents
extends RefCounted
## A step may be played three times, but its sounds and sparks must come once. Give it the events of every step, also of
## those played again; it returns what is new.
##   back(step)            the rules go back to this step: what was shown since then must prove itself again
##   take(step, events)    -> the events to show now
##   settle(sure)          -> events that had to wait until they were certain, and fills `ghosts`: shown, but never happened

const NEAR: int = 8                  # the same blow, corrected, may land this many steps earlier or later

## These wait for the truth. A knock-out that is taken back again is worse than one that comes 3 steps late.
var wait_for: Array[String] = ["ko", "round", "over", "time"]
var ghosts: Array[Dictionary] = []   # filled by settle(): events shown by a wrong guess, to take off the picture
var saved: int = 0                   # how many were held back because they had been shown
var _shown: Array = []               # [step, key, true while it is still believed, event]
var _waiting: Array = []             # [step, event]


func back(step: int) -> void:
	for s: Array in _shown:
		if s[0] >= step:
			s[2] = false
	_waiting = _waiting.filter(func(w: Array) -> bool: return w[0] < step)


func take(step: int, events: Array[Dictionary]) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for e in events:
		if wait_for.has(e.id):
			_waiting.append([step, e.duplicate()])
			continue
		var key: String = "%s%d" % [e.id, e.get("who", 0)]
		var best: Array = []
		for s: Array in _shown:
			if not s[2] and s[1] == key and absi(s[0] - step) <= NEAR and (best.is_empty() or absi(s[0] - step) < absi(best[0] - step)):
				best = s
		if best.is_empty():
			_shown.append([step, key, true, e.duplicate()])
			out.append(e.duplicate())
		else:
			best[0] = step
			best[2] = true
			saved += 1
	return out


func settle(sure: int) -> Array[Dictionary]:
	ghosts.clear()
	var out: Array[Dictionary] = []
	while not _waiting.is_empty() and _waiting[0][0] < sure:
		var w: Array = _waiting.pop_front()
		w[1]["step"] = w[0]                  # it comes later than it happened, and how much later is not the same at both ends
		out.append(w[1])
	var keep: Array = []
	for s: Array in _shown:
		if s[0] + NEAR >= sure:
			keep.append(s)
		elif not s[2]:
			ghosts.append(s[3])
	_shown = keep
	return out
