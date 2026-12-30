class_name TalVoice
extends RefCounted
## Soft small sounds while letters appear: a round short tone, one for every few letters, higher or lower for each person.
##   TalVoice.letter("a", 1.15)          pitch 0.6 deep to 1.8 high; vowels sound a little higher; spaces and points are silent

const RATE: int = 22050
const TONES: int = 7                      # ready pitches

static var _ready_: bool = false


static func _make() -> void:
	_ready_ = true
	for i in TONES:
		var s := SndChip.silence(0.075, RATE)
		var f := 175.0 * pow(1.24, i)
		SndChip.voice(s, RATE, {"wave": "sine", "f0": f, "f1": f * 0.94, "len": 0.07, "attack": 0.008, "decay": 26.0, "release": 0.02, "vol": 0.9})
		SndChip.voice(s, RATE, {"wave": "tri", "f0": f * 2.0, "len": 0.05, "attack": 0.006, "decay": 40.0, "release": 0.02, "vol": 0.22, "lp": 1800.0})
		SndBox.add("tal_voice_%d" % i, SndChip.stream(SndChip.finish(s, RATE, 0.055), RATE), -9.0)


static func letter(c: String, pitch: float) -> void:
	if not TalSettings.is_on("blips") or c.strip_edges() == "" or c in ".,!?:;'\"-":
		return
	if not _ready_:
		_make()
	var up := 1 if c.to_lower() in "aeiouy" else 0
	SndBox.play("tal_voice_%d" % clampi(roundi(log(maxf(pitch, 0.3)) / log(1.24)) + 2 + up, 0, TONES - 1), null, 0.05)
