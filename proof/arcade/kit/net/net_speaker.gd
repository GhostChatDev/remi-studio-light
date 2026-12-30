class_name NetSpeaker
extends AudioStreamPlayer3D
## A voice at a place in the world: put it at the head of the one who talks and feed it the packets. Farther than NEAR_M nobody hears it.
## Waits for three packets before it begins, so a packet that comes 40 ms late makes no hole; a lost one is filled with a fading copy.

const NEAR_M: float = 14.0
const WAIT: int = 3                  # packets
const MOST: int = 10                 # more than this waiting = too late, the oldest go

var got: int = 0
var filled: int = 0                  # holes closed
var level: float = 0.0               # loudness now, for a sign over the head

var _waiting: Dictionary[int, PackedByteArray] = {}
var _next: int = -1
var _last: PackedVector2Array = []
var _playback: AudioStreamGeneratorPlayback
var _dry: int = 0


func _ready() -> void:
	var s := AudioStreamGenerator.new()
	s.mix_rate = NetVoice.RATE
	s.buffer_length = 0.12
	stream = s
	max_distance = NEAR_M
	unit_size = 4.0
	if AudioServer.get_bus_index("Sfx") >= 0:
		bus = "Sfx"


func feed(p: PackedByteArray) -> void:
	if p.size() != NetVoice.BYTES:
		return
	var number: int = p.decode_u16(0)
	if _next >= 0 and ((number - _next) & 0xffff) > 0x8000:
		return                       # its time has passed
	got += 1
	_dry = 0
	_waiting[number] = p
	while _waiting.size() > MOST:
		_next = _first()
		_waiting.erase(_next)
		_next = (_next + 1) & 0xffff


## The oldest packet, also where the numbers go over 65535.
func _first() -> int:
	var best: int = -1
	for n: int in _waiting:
		if best < 0 or ((n - best) & 0xffff) > 0x8000:
			best = n
	return best


func _process(_delta: float) -> void:
	level = move_toward(level, 0.0, 0.02)
	if _next < 0:
		if _waiting.size() < WAIT:
			return
		_next = _first()
		play()
		_playback = get_stream_playback()
	while _playback != null and _playback.can_push_buffer(NetVoice.FRAMES):
		if _waiting.has(_next):
			_last = _open(_waiting[_next])
			_waiting.erase(_next)
		elif not _waiting.is_empty():   # a later one is here already: this one is lost
			filled += 1
			for i in _last.size():
				_last[i] *= 0.4
		else:                        # nothing here at all: wait, and after half a second the sentence is over
			_dry += 1
			if _dry > 30:
				_next = -1
				stop()
				_playback = null
			return
		_next = (_next + 1) & 0xffff
		if _last.size() > 0:
			_playback.push_buffer(_last)


func _open(p: PackedByteArray) -> PackedVector2Array:
	var out := PackedVector2Array()
	out.resize(NetVoice.FRAMES)
	var power: float = 0.0
	for i in NetVoice.FRAMES:
		var v: float = NetVoice.widen(p[i + 2])
		out[i] = Vector2(v, v)
		power += v * v
	level = maxf(level, sqrt(power / NetVoice.FRAMES))
	return out
