class_name NetLobby
extends RefCounted
## Before a match: both tell again and again who they are and what they want, until both are ready; then the host sends the
## start. Everything is repeated, so a lost packet does no harm. The host is side 0 and decides the rules.
##   var lobby := NetLobby.new(line, true, "Ann")      lobby.tick() once per step      when lobby.setup is not empty: NetMatch.online(...)

const HELLO: int = 10
const START: int = 11
const BYE: int = 12
const EVERY: int = 6                 # ticks between two hellos

var line: NetLine
var is_host: bool = false
var me: Dictionary                   # {"name", "pick" (place in the list of fighters), "ready", "round"}
var them: Dictionary = {}            # empty until heard
var rules: String = "arena_3d"
var known: Dictionary = NetSetup.known_fighters()
var print_number: int = 0            # a game with fighters of its own puts its own fingerprint here; 0 = the one of the kit
var extra: Dictionary = {}           # "rounds", "clock", "intro" for this match, set by the host
var setup: Dictionary = {}           # filled when the match may begin
var start_packet: PackedByteArray = []   # the host gives it to NetRollback.prelude
var trouble: String = ""             # why no match is possible, in plain words
var ping: float = 0.0
var silent: int = 0
var _tick: int = 0
var _echo: int = 0
var _echo_at: int = 0


func _init(a_line: NetLine, host: bool, name: String, matches_played: int = 0) -> void:
	line = a_line
	is_host = host
	me = {"name": name.left(16), "pick": 0 if host else 1, "ready": false, "round": matches_played}


func fighters() -> Array:
	return known[rules]


func fighter_of(player: Dictionary) -> String:
	return fighters()[posmod(player.get("pick", 0), fighters().size())]


func tick() -> void:
	silent += 1
	for packet in line.poll():
		read(packet)
	if line.state == NetLine.CLOSED and trouble == "":
		trouble = line.trouble if line.trouble != "" else "The line was closed."
	if trouble != "" and trouble != "version" or setup.size() > 0 or line.state != NetLine.OPEN:
		return
	if not them.is_empty() and silent > NetRollback.LOST_STEPS:
		trouble = "The other player does not answer any more."
		return
	if is_host and me.ready and them.get("ready", false) and them.round == me.round and them.rules == rules:
		_begin()
	if _tick % EVERY == 0:
		_say_hello()
	_tick += 1


func _print() -> int:
	return print_number if print_number != 0 else NetSetup.fingerprint()


func leave() -> void:
	for i in 3:
		line.send(PackedByteArray([BYE]))
	line.flush()


func _say_hello() -> void:
	var out := PackedByteArray([HELLO, NetSetup.PROTOCOL])
	out.append_array(var_to_bytes({"print": _print(), "name": me.name, "pick": me.pick, "ready": me.ready, "round": me.round, "rules": rules,
		"stamp": line.now_ms(), "echo": _echo, "hold": line.now_ms() - _echo_at}))
	line.send(out)


func _begin() -> void:
	setup = {"rules": rules, "a": fighter_of(me), "b": fighter_of(them), "seed": randi() & 0xffffff, "match_no": (me.round + 1) & 0xff}
	setup.merge(extra)
	start_packet = PackedByteArray([START])
	start_packet.append_array(var_to_bytes(setup))
	line.send(start_packet)


## Also for packets that came in while a match was still on the screen.
func read(packet: PackedByteArray) -> void:
	if packet.is_empty():
		return
	match packet[0]:
		HELLO:
			if packet.size() > 2 and packet.size() < 600:
				_read_hello(packet)
		START:
			if is_host or packet.size() > 600:
				return
			var got: Variant = bytes_to_var(packet.slice(1)) if packet.size() > 8 else null
			if NetSetup.problems(got, known).is_empty() and got.get("match_no") == ((me.round + 1) & 0xff):
				setup = got
		BYE:
			trouble = "The other player has left."
		NetRollback.PLAY_PACKET:
			silent = 0


func _read_hello(packet: PackedByteArray) -> void:
	silent = 0
	var got: Variant = bytes_to_var(packet.slice(2)) if packet[1] == NetSetup.PROTOCOL else null
	if packet[1] != NetSetup.PROTOCOL or got is Dictionary and got.get("print") != _print():
		trouble = "version"
		return
	if not got is Dictionary:
		return
	var types: Dictionary = {"name": TYPE_STRING, "pick": TYPE_INT, "ready": TYPE_BOOL, "round": TYPE_INT, "rules": TYPE_STRING, "stamp": TYPE_INT, "echo": TYPE_INT, "hold": TYPE_INT}
	for key: String in types:
		if typeof(got.get(key)) != types[key]:
			return
	got.name = (got.name as String).left(16).strip_escapes()
	them = got
	if not is_host and known.has(got.rules) and rules != got.rules:
		rules = got.rules
		me.ready = false
	_echo = got.stamp
	_echo_at = line.now_ms()
	if got.echo > 0:
		var trip: float = clampf(line.now_ms() - got.echo - got.hold, 0.0, 5000.0)
		ping = trip if ping == 0.0 else lerpf(ping, trip, 0.2)


## Words for the screen.
func trouble_text() -> String:
	return "The other game is another version. Both need the same one." if trouble == "version" else trouble
