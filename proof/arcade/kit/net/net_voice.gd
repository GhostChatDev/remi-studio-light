class_name NetVoice
extends Node
## From the microphone to small packets: 16 kHz, one channel, 8 bits a sample, 20 ms in a packet.
##   var voice := NetVoice.new(); add_child(voice); voice.start()      voice.talking = key held
##   voice.packet.connect(func(p): send it, unreliable)                the other end: NetSpeaker.feed(p)
## start(stream) takes any other sound instead of the microphone: tests and machines without one use that.

signal packet(data: PackedByteArray)

const RATE: int = 16000
const FRAMES: int = 320              # samples in a packet, 20 ms
const BYTES: int = FRAMES + 2        # with the number of the packet
const BUS: String = "Voice"
const QUIET: float = 0.006           # softer than this is not sent
const HANG: int = 12                 # packets still sent after the last loud one, so words do not lose their ends

var talking: bool = false
var level: float = 0.0               # loudness of the last packet, 0..1
var sent: int = 0
var trouble: String = ""             # why there is no microphone

var _player: AudioStreamPlayer
var _capture: AudioEffectCapture
var _at: float = 0.0                 # place between two frames of the sound card
var _left: PackedFloat32Array = []   # samples at RATE that wait for a full packet
var _hang: int = 0
var _number: int = 0


## Bus -> capture; the bus itself is mute, so nobody hears himself.
func start(instead: AudioStream = null) -> void:
	var bus := AudioServer.get_bus_index(BUS)
	if bus < 0:
		AudioServer.add_bus()
		bus = AudioServer.bus_count - 1
		AudioServer.set_bus_name(bus, BUS)
		AudioServer.set_bus_mute(bus, true)
		_capture = AudioEffectCapture.new()
		_capture.buffer_length = 0.5
		AudioServer.add_bus_effect(bus, _capture)
	_capture = AudioServer.get_bus_effect(bus, 0)
	_capture.clear_buffer()
	if instead == null:
		if AudioServer.get_input_device_list().size() < 1 or not ProjectSettings.get_setting("audio/driver/enable_input", false):
			trouble = "No microphone: switch on audio/driver/enable_input in the project settings and allow it in the system."
			return
		instead = AudioStreamMicrophone.new()
	_player = AudioStreamPlayer.new()
	_player.stream = instead
	_player.bus = BUS
	add_child(_player)
	_player.play()


func _process(_delta: float) -> void:
	if _capture == null:
		return
	var n: int = _capture.get_frames_available()
	if n > 0:
		take(_capture.get_buffer(n), AudioServer.get_mix_rate())


## Frames of the sound card -> packets. Each new sample is the mean of the old ones it covers, which also takes the hiss away.
func take(frames: PackedVector2Array, rate: float) -> void:
	var step: float = rate / RATE
	while _at + step <= frames.size():
		var sum: float = 0.0
		var from: int = int(_at)
		var to: int = maxi(from + 1, int(_at + step))
		for i in range(from, to):
			sum += frames[i].x + frames[i].y
		_left.append(sum / (2.0 * (to - from)))
		_at += step
	_at -= frames.size()
	while _left.size() >= FRAMES:
		_make(_left.slice(0, FRAMES))
		_left = _left.slice(FRAMES)


func _make(samples: PackedFloat32Array) -> void:
	var power: float = 0.0
	for s in samples:
		power += s * s
	level = sqrt(power / FRAMES) if talking else 0.0
	_hang = HANG if level > QUIET else _hang - 1
	_number = (_number + 1) & 0xffff       # counts on in silence, so the other end knows a pause from a loss
	if not talking or _hang <= 0:
		return
	sent += 1
	var out := PackedByteArray()
	out.resize(BYTES)
	out.encode_u16(0, _number)
	for i in FRAMES:
		out[i + 2] = squeeze(samples[i])
	packet.emit(out)


## The old telephone curve: soft sounds keep more steps than loud ones, so 8 bits are enough for speech.
static func squeeze(v: float) -> int:
	var loud: float = log(1.0 + 255.0 * minf(absf(v), 1.0)) / log(256.0)
	return clampi(int(roundf(loud * 127.0)), 0, 127) | (128 if v < 0.0 else 0)


static func widen(b: int) -> float:
	var loud: float = (pow(256.0, (b & 127) / 127.0) - 1.0) / 255.0
	return -loud if b & 128 else loud
