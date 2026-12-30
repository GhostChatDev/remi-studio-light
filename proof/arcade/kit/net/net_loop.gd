class_name NetLoop
extends NetLine
## A made line between two ends in one program, as bad as you like, and the same every time for one seed.
##   var ends := NetLoop.pair(1)      ends[0].wire.delay_ms = 60 (one way)      ends[0].wire.tick(1000.0 / 60.0) once per step

class Wire:
	extends RefCounted
	var delay_ms: float = 0.0        # one way; a ping of 120 is a delay of 60
	var jitter_ms: float = 0.0       # each packet is up to this much later, so some overtake others
	var loss: float = 0.0            # 0..1
	var twice: float = 0.0           # 0..1, packets that arrive two times
	var cut: bool = false            # the cable is out: nothing arrives any more
	var clock: float = 0.0
	var sent: int = 0
	var lost: int = 0
	var overtaken: int = 0
	var rng := RandomNumberGenerator.new()
	var on_way: Array = [[], []]     # by the end they go to: [time of arrival, number, packet]

	func tick(ms: float) -> void:
		clock += ms

	func put(to: int, packet: PackedByteArray) -> void:
		sent += 1
		var chance: float = rng.randf()          # always drawn, so a change of one number does not move the others
		var late: float = rng.randf() * jitter_ms
		var again: float = rng.randf()
		if cut or chance < loss:
			lost += 1
			return
		on_way[to].append([clock + delay_ms + late, sent, packet])
		if again < twice:
			on_way[to].append([clock + delay_ms + late + 5.0, sent, packet])

	func take(to: int) -> Array[PackedByteArray]:
		var here: Array = on_way[to].filter(func(p: Array) -> bool: return p[0] <= clock)
		on_way[to] = on_way[to].filter(func(p: Array) -> bool: return p[0] > clock)
		here.sort_custom(func(p: Array, q: Array) -> bool: return p[0] < q[0] or p[0] == q[0] and p[1] < q[1])
		var out: Array[PackedByteArray] = []
		var newest: int = 0
		for p: Array in here:
			overtaken += 1 if p[1] < newest else 0
			newest = maxi(newest, p[1])
			out.append(p[2])
		return out


var wire: Wire
var end: int = 0


static func pair(rng_seed: int, delay_ms: float = 0.0, jitter_ms: float = 0.0, loss: float = 0.0) -> Array[NetLoop]:
	var w := Wire.new()
	w.rng.seed = rng_seed
	w.delay_ms = delay_ms
	w.jitter_ms = jitter_ms
	w.loss = loss
	var out: Array[NetLoop] = []
	for i in 2:
		var line := NetLoop.new()
		line.wire = w
		line.end = i
		line.state = OPEN
		out.append(line)
	return out


func send(packet: PackedByteArray) -> void:
	if state == OPEN:
		packets_out += 1
		bytes_out += packet.size()
		wire.put(1 - end, packet.duplicate())


func poll() -> Array[PackedByteArray]:
	return wire.take(end)


func now_ms() -> int:
	return int(wire.clock) + end * 5000    # two machines never have the same clock


func address() -> String:
	return "this machine"
