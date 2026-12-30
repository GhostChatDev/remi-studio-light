class_name NetLine
extends RefCounted
## A line to one other player: small packets that may get lost, come late, twice or out of order. Nothing above it may ask for more.
## NetLoop is a made line in memory, NetEnet is real UDP. Another way (a relay, a platform's own network) only has to fill these six functions.

const OPENING: String = "opening"
const OPEN: String = "open"
const CLOSED: String = "closed"

var state: String = OPENING
var trouble: String = ""             # why it is closed, in plain words
var bytes_out: int = 0
var packets_out: int = 0


## Sends one packet, at most about 1200 bytes. It may never arrive.
func send(_packet: PackedByteArray) -> void:
	pass


## All packets that have come in since the last call.
func poll() -> Array[PackedByteArray]:
	return []


## A clock in milliseconds; only differences count, and each end has its own.
func now_ms() -> int:
	return Time.get_ticks_msec()


func close() -> void:
	state = CLOSED


## Pushes out what waits. Call it once at the end of a step.
func flush() -> void:
	pass


## Where the other one is, for the screen.
func address() -> String:
	return ""
