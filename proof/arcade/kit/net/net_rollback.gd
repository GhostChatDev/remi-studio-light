class_name NetRollback
extends RefCounted
## Two machines play the same match by sending only their buttons. Each one goes on at once with a guess for the other
## (the last buttons it knows); when the truth is different it goes back, puts the truth in and plays the steps again.
##   var net := NetRollback.new(sim, line, who, 2)      net.tick(my_buttons)   once per step of 1/60 s
## `sim` needs step(a, b), save() -> PackedInt64Array and load_state(it). Whole numbers only, or two machines will not agree.
## Step n leads from state n to state n + 1. Everything before `sure` is final.

enum State { PLAY, DESYNC, LOST, LEFT }

const PLAY_PACKET: int = 1
const STATE_PACKET: int = 2
const RING: int = 32                 # states kept; must be more than the longest way back
const MOST_BACK: int = 10
const CHECK_EVERY: int = 30          # steps between two check numbers
const SYNC_EVERY: int = 20           # steps between two looks at who is ahead
const SYNC_WAIT: int = 2             # the one ahead never waits longer than this at once
const TROUBLE_STEPS: int = 45        # silence until the player is told
const LOST_STEPS: int = 300          # silence until the match is given up
const MOST_INPUTS: int = 64          # in one packet
const HEAD_BYTES: int = 44
const LOSS_WINDOW: int = 120         # packets

var sim: Object
var line: NetLine
var who: int = 0
var delay: int = 2                   # steps between a press and its use, 0..4: hides ping, costs feel
var max_back: int = 8
var match_no: int = 0                # packets of another match are not ours
var prelude: PackedByteArray = []    # sent along until the other one is heard, e.g. the start signal
var other_mail: Array[PackedByteArray] = []   # packets that are not for the match; the owner reads and empties it

var state: State = State.PLAY
var now: int = 0                     # the step that comes next
var sure: int = 0                    # all steps before this one have the true buttons of both
var real: Array[PackedInt32Array] = [[], []]   # true buttons of both from step 0 on: also the replay
var sums: PackedInt64Array = []      # agreed check numbers, one every CHECK_EVERY steps
var report: Dictionary = {}          # filled when the two machines do not agree
var stepped: bool = false            # this tick played a new step
var went_back_to: int = -1           # this tick played again from here; -1 = did not
var watcher: NetEvents               # when set, `fresh` holds what this tick should show and sound, each thing once
var fresh: Array[Dictionary] = []

# numbers for the panel and for tests
var ping: float = 0.0                # ms, there and back
var lead: float = 0.0                # steps this end is ahead of the other
var loss: float = 0.0                # 0..1, of the last LOSS_WINDOW packets that should have come in
var rollbacks: int = 0
var deepest: int = 0
var replayed: int = 0                # steps played again in all
var waits: int = 0                   # ticks that stood still because the other one was too far behind
var syncs: int = 0                   # ticks given away to let the other one catch up
var worst_us: int = 0                # longest tick of the rules, microseconds
var silent: int = 0                  # ticks since the last packet
var heard: int = 0

var _states: Array[PackedInt64Array] = []
var _used: PackedInt32Array = []     # what was taken for the other one, by step, a ring
var _bad: int = -1                   # first step played with a wrong guess
var _seq: int = 0
var _their_seq: int = 0
var _their_now: int = 0
var _their_ack: int = 0
var _their_lead: float = 0.0
var _my_lead: float = 0.0
var _echo: int = 0
var _echo_at: int = 0
var _seen: PackedByteArray = []      # the last sequence numbers, for the loss
var _give: int = 0                   # ticks still to give away
var _carry: int = 0                  # presses that fell into a tick without a step
var _last_bits: int = 0
var _my_sums: Dictionary[int, int] = {}
var _their_sums: Dictionary[int, int] = {}
var _kept: Dictionary[int, PackedInt64Array] = {}   # states of the last few check steps, for a report
var _next_check: int = CHECK_EVERY
var _leaving: bool = false
var _they_left: bool = false
var _state_sends: int = 0


func _init(a_sim: Object, a_line: NetLine, i_am: int, my_delay: int = 2, way_back: int = 8) -> void:
	sim = a_sim
	line = a_line
	who = i_am
	delay = clampi(my_delay, 0, 4)
	max_back = clampi(way_back, 1, MOST_BACK)
	for i in delay:                  # nothing is pressed in the first steps
		real[who].append(0)
	_states.resize(RING)
	_used.resize(RING)
	_seen.resize(LOSS_WINDOW)
	_seen.fill(1)


## The delay that hides most of a line without being felt too much: half the way there, 1 to 4.
@warning_ignore("integer_division")
static func good_delay(ping_ms: float) -> int:
	return clampi(int(ceil(ping_ms / 2.0 / 16.7 / 2.0)) + 1, 1, 4) if ping_ms > 5.0 else 1


## One tick of 1/60 s. Reads the line, corrects the past, plays one step if it may, sends.
func tick(bits: int) -> void:
	stepped = false
	went_back_to = -1
	fresh.clear()
	silent += 1
	for packet in line.poll():
		_read(packet)
	if state != State.PLAY:
		_after()
		return
	var began: int = Time.get_ticks_usec()
	_go_back()
	_check()
	if state == State.PLAY and _may_step(bits):
		real[who].append((bits | _carry) & 0xffff)
		_carry = 0
		_play(now)
		now += 1
		stepped = true
	if watcher != null:
		fresh.append_array(watcher.settle(mini(now, real[1 - who].size())))
	_last_bits = bits
	worst_us = maxi(worst_us, Time.get_ticks_usec() - began)
	_send()
	if state == State.PLAY and not _they_left and (silent > LOST_STEPS or line.state == NetLine.CLOSED):
		state = State.LOST


## Says goodbye, a few times because one may get lost. The last buttons go with it, so the other one can finish.
func leave() -> void:
	_leaving = true
	for i in 4:
		_send()
	line.flush()


## The other one has all our buttons up to this step, so leaving takes nothing from it.
func other_knows(step: int) -> bool:
	return _their_ack >= step


## Steps between the last true buttons of the other one and now.
func guessed() -> int:
	return maxi(0, now - real[1 - who].size())


## True when the player should be told that the line has trouble.
func in_trouble() -> bool:
	return silent > TROUBLE_STEPS


func _may_step(bits: int) -> bool:
	if _they_left:                   # play what they still sent, then stop; no sense in guessing for nobody
		if now >= real[1 - who].size():
			state = State.LEFT
			return false
		return true
	if guessed() >= max_back:
		waits += 1
	elif _give > 0:
		_give -= 1
		syncs += 1
	else:
		_time_sync()
		return true
	_carry |= bits & ~_last_bits     # a short press must not vanish because this tick stood still
	return false


## Both ends see the other one `ping / 2` too late, so half the difference is the true lead, whatever the ping is.
func _time_sync() -> void:
	lead = (_my_lead - _their_lead) / 2.0
	if now % SYNC_EVERY != 0 or heard < 10 or lead < 0.8:
		return
	_give = clampi(int(roundf(lead)), 1, SYNC_WAIT)
	_my_lead -= _give
	_their_lead += _give


func _guess(step: int) -> int:
	var theirs: PackedInt32Array = real[1 - who]
	if step < theirs.size():
		return theirs[step]
	return theirs[theirs.size() - 1] if not theirs.is_empty() else 0


func _play(step: int) -> void:
	var theirs: int = _guess(step)
	_states[step % RING] = sim.save()
	_used[step % RING] = theirs
	if who == 0:
		sim.step(real[0][step], theirs)
	else:
		sim.step(theirs, real[1][step])
	if watcher != null:
		fresh.append_array(watcher.take(step, sim.events))


func _go_back() -> void:
	if _bad < 0:
		return
	went_back_to = _bad
	rollbacks += 1
	deepest = maxi(deepest, now - _bad)
	replayed += now - _bad
	sim.load_state(_states[_bad % RING])
	if watcher != null:
		watcher.back(_bad)
	for step in range(_bad, now):
		_play(step)
	_bad = -1


## Compares check numbers of steps that are final for both.
func _check() -> void:
	sure = mini(now, real[1 - who].size())
	while _next_check < now and _next_check <= sure:
		_kept[_next_check] = _states[_next_check % RING]
		_my_sums[_next_check] = FightMath.check_number(_kept[_next_check])
		sums.append(_my_sums[_next_check])
		_kept.erase(_next_check - CHECK_EVERY * 8)
		_next_check += CHECK_EVERY
	for step: int in _their_sums.keys():
		if not _my_sums.has(step):
			continue
		if _my_sums[step] != _their_sums[step]:
			report = {"step": step, "mine": _my_sums[step], "theirs": _their_sums[step], "who": who, "match_no": match_no, "state": _kept.get(step, PackedInt64Array())}
			state = State.DESYNC
			return
		_their_sums.erase(step)
		for old: int in _my_sums.keys():
			if old < step - CHECK_EVERY * 8:
				_my_sums.erase(old)


## The match is over for us, but the other one may still need something.
func _after() -> void:
	if state == State.DESYNC and _state_sends < 60:
		_state_sends += 1
		_send()
		if _state_sends % 6 == 1:
			var out := StreamPeerBuffer.new()
			out.put_u8(STATE_PACKET)
			out.put_u8(match_no)
			out.put_u32(report.step)
			for v: int in report.state:
				out.put_64(v)
			line.send(out.data_array)


func _send() -> void:
	if heard == 0 and not prelude.is_empty() and _seq % 6 == 0:
		line.send(prelude)
	var mine: PackedInt32Array = real[who]
	var from: int = mini(_their_ack, mine.size())
	var count: int = mini(mine.size() - from, MOST_INPUTS)
	var out := StreamPeerBuffer.new()
	out.put_u8(PLAY_PACKET)
	out.put_u8(match_no)
	out.put_u8(1 if _leaving else 0)
	_seq += 1
	out.put_u32(_seq)
	out.put_u32(now)
	out.put_16(clampi(int(_my_lead * 100.0), -30000, 30000))
	out.put_u32(line.now_ms())
	out.put_u32(_echo)
	out.put_u16(clampi(line.now_ms() - _echo_at, 0, 65535))
	out.put_u32(real[1 - who].size())
	var checked: int = _next_check - CHECK_EVERY
	out.put_u32(checked)
	out.put_64(_my_sums.get(checked, 0))
	out.put_u32(from)
	out.put_u8(count)
	for i in count:
		out.put_u16(mine[from + i])
	line.send(out.data_array)


## A packet from outside: every number in it may be wrong, on purpose or not. Nothing true is ever changed afterwards.
func _read(packet: PackedByteArray) -> void:
	if packet.size() < 2 or packet[0] != PLAY_PACKET and packet[0] != STATE_PACKET:
		if not packet.is_empty() and other_mail.size() < 32:
			other_mail.append(packet)
			silent = 0
		return
	if packet[1] != match_no:
		return
	var data := StreamPeerBuffer.new()
	data.data_array = packet
	data.seek(2)
	if packet[0] == STATE_PACKET:
		_read_state(data)
		return
	if packet.size() < HEAD_BYTES:
		return
	var bye: bool = data.get_u8() == 1
	var seq: int = data.get_u32()
	var their_now: int = data.get_u32()
	var their_lead: float = data.get_16() / 100.0
	var stamp: int = data.get_u32()
	var echo: int = data.get_u32()
	var hold: int = data.get_u16()
	var ack: int = data.get_u32()
	var check_step: int = data.get_u32()
	var check_sum: int = data.get_64()
	var from: int = data.get_u32()
	var count: int = data.get_u8()
	if packet.size() != HEAD_BYTES + count * 2 or count > MOST_INPUTS or ack > real[who].size() or from > real[1 - who].size() or their_now > now + 600:
		return
	silent = 0
	heard += 1
	_count_loss(seq)
	_their_ack = maxi(_their_ack, ack)
	if seq > _their_seq:
		_their_seq = seq
		_their_now = their_now
		_their_lead = their_lead
		_echo = stamp
		_echo_at = line.now_ms()
		var sample: float = now - their_now
		_my_lead = sample if heard == 1 else lerpf(_my_lead, sample, 0.08)
		if echo > 0:
			var trip: float = clampf(line.now_ms() - echo - hold, 0.0, 5000.0)
			ping = trip if ping == 0.0 else lerpf(ping, trip, 0.1)
	if check_step > 0 and check_step % CHECK_EVERY == 0 and check_step > sure - CHECK_EVERY * 8:
		_their_sums[check_step] = check_sum
	var theirs: PackedInt32Array = real[1 - who]
	for i in count:
		var bits: int = data.get_u16()
		var step: int = from + i
		if step != theirs.size() or step > now + MOST_INPUTS:
			continue
		theirs.append(bits)
		if step < now and _used[step % RING] != bits and _bad < 0:
			_bad = step
	real[1 - who] = theirs
	_they_left = _they_left or bye


func _count_loss(seq: int) -> void:
	if seq > _their_seq:
		for i in range(maxi(_their_seq + 1, seq - LOSS_WINDOW + 1), seq):
			_seen[i % LOSS_WINDOW] = 0
	elif seq <= _their_seq - LOSS_WINDOW:
		return
	_seen[seq % LOSS_WINDOW] = 1
	loss = float(_seen.count(0)) / LOSS_WINDOW


## The other end's state at the step where the two went apart: now the report can say what is different.
func _read_state(data: StreamPeerBuffer) -> void:
	var step: int = data.get_u32()
	var theirs: PackedInt64Array = []
	while data.get_available_bytes() >= 8 and theirs.size() < 1000:
		theirs.append(data.get_64())
	if not report.has("other_state") and _kept.has(step) and (state == State.DESYNC or theirs != _kept[step]):
		if state == State.PLAY:
			report = {"step": step, "mine": FightMath.check_number(_kept[step]), "theirs": FightMath.check_number(theirs), "who": who, "match_no": match_no, "state": _kept[step]}
			state = State.DESYNC
		if report.step == step:
			report.other_state = theirs
