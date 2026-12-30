extends TestKit
## Voice without a microphone: a made sound goes through the same bus, capture, packets, a line with losses and a speaker in the world.

const TONE: float = 440.0


func run() -> void:
	_curve()
	await _whole_way()
	_silence()
	_late_and_lost()


func tone(seconds: float, loud: float) -> AudioStreamWAV:
	var data := PackedByteArray()
	var n := int(seconds * 44100)
	data.resize(n * 2)
	for i in n:
		data.encode_s16(i * 2, int(sin(TAU * TONE * i / 44100.0) * loud * 32000))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = 44100
	s.data = data
	return s


## How often the sound goes through zero upwards, times a second.
func pitch_of(samples: PackedFloat32Array) -> float:
	var n: int = 0
	for i in range(1, samples.size()):
		n += 1 if samples[i - 1] < 0.0 and samples[i] >= 0.0 else 0
	return float(n) * NetVoice.RATE / samples.size()


func _curve() -> void:
	var worst: float = 0.0
	for i in range(-100, 101):
		var v: float = i / 100.0
		worst = maxf(worst, absf(NetVoice.widen(NetVoice.squeeze(v)) - v) / maxf(absf(v), 0.02))
	check(worst < 0.05, "8 bits keep every loudness within %.1f percent" % (worst * 100))


func _whole_way() -> void:
	var voice := NetVoice.new()
	root.add_child(voice)
	var speaker := NetSpeaker.new()
	root.add_child(speaker)
	var cam := Camera3D.new()
	root.add_child(cam)
	speaker.position = Vector3(0, 0, -3)
	var heard: PackedFloat32Array = []
	var bytes: Array[int] = [0]
	var dropped: Array[int] = [0]
	voice.packet.connect(func(p: PackedByteArray) -> void:
		bytes[0] += p.size()
		for i in NetVoice.FRAMES:
			heard.append(NetVoice.widen(p[i + 2]))
		if voice.sent % 10 == 5:
			dropped[0] += 1
		else:
			speaker.feed(p))
	voice.start(tone(3.0, 0.5))
	var began := Time.get_ticks_msec()
	while Time.get_ticks_msec() - began < 300:
		await process_frame
		OS.delay_msec(5)
	check(voice.sent == 0, "without the talk key nothing leaves the machine")
	voice.talking = true
	began = Time.get_ticks_msec()
	var loudest: float = 0.0
	while Time.get_ticks_msec() - began < 1500:
		await process_frame
		loudest = maxf(loudest, speaker.level)
		OS.delay_msec(5)
	near(voice.sent, 75, 12, "packets in 1.5 seconds")
	near(pitch_of(heard), TONE, 12, "the tone keeps its pitch")
	check(speaker.playing and speaker.got == voice.sent - dropped[0] and loudest > 0.2, "and it plays at the other end, loudness %.2f, %d of %d packets in time" % [loudest, speaker.got, voice.sent])
	check(speaker.filled >= dropped[0] - 1 and speaker.filled <= dropped[0], "each lost packet is filled (%d of %d)" % [speaker.filled, dropped[0]])
	near(float(bytes[0]) / 1.5, 16100, 2600, "bytes a second")
	check(speaker.max_distance == NetSpeaker.NEAR_M, "farther than %d m nobody hears it" % NetSpeaker.NEAR_M)
	voice.free()
	speaker.free()
	cam.free()


func _silence() -> void:
	var voice := NetVoice.new()
	voice.talking = true
	var quiet := PackedVector2Array()
	quiet.resize(44100)
	voice.take(quiet, 44100.0)
	check(voice.sent == 0, "silence is not sent although the key is held")
	voice.free()


func _late_and_lost() -> void:
	var packets: Array[PackedByteArray] = []
	var voice := NetVoice.new()
	voice.talking = true
	voice._number = 65530            # the counter runs over in the middle
	voice.packet.connect(func(p: PackedByteArray) -> void: packets.append(p))
	var frames := PackedVector2Array()
	for i in 44100:
		frames.append(Vector2.ONE * sin(TAU * TONE * i / 44100.0) * 0.4)
	voice.take(frames, 44100.0)
	check(packets.size() == 50, "a second is 50 packets (%d)" % packets.size())
	var speaker := NetSpeaker.new()
	for i: int in [2, 0, 1, 4]:
		speaker.feed(packets[i])
	check(speaker._first() == packets[0].decode_u16(0), "mixed packets are put in order")
	for p in packets:
		speaker.feed(p)
	check(speaker._waiting.size() <= NetSpeaker.MOST, "a jam is cut to %d packets, so the voice never runs behind" % speaker._waiting.size())
	speaker.feed(PackedByteArray([1, 2, 3]))
	check(speaker._waiting.size() <= NetSpeaker.MOST, "a wrong packet does nothing")
	voice.free()
	speaker.free()
