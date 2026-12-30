class_name NetReplay
extends RefCounted
## A whole match as a small file: the setup, the buttons of both and a check number every 30 steps. No picture is stored.
##   var log := NetReplay.of(match); log.save(NetReplay.LAST)      NetReplay.read(NetReplay.LAST) -> null when it cannot be read

const LAST: String = "user://last_match.rep"

static var last: String = LAST         # where save() and read() go when nobody names a file; a test gives its own, or two of them overwrite each other
const FORMAT: int = 1
const MOST_STEPS: int = 60 * 60 * 30

var setup: Dictionary = {}
var names: Array = ["", ""]
var inputs: Array[PackedInt32Array] = [[], []]
var sums: PackedInt64Array = []
var print_number: int = 0            # fingerprint of the rules it was played with
var steps: int:
	get:
		return mini(inputs[0].size(), inputs[1].size())


## Same buttons for many steps become one pair: value, how often.
static func pack(bits: PackedInt32Array) -> PackedInt32Array:
	var out: PackedInt32Array = []
	for b in bits:
		if out.size() > 0 and out[out.size() - 2] == b:
			out[out.size() - 1] += 1
		else:
			out.append(b)
			out.append(1)
	return out


static func unpack(runs: PackedInt32Array) -> PackedInt32Array:
	var out: PackedInt32Array = []
	for i in range(0, runs.size() - 1, 2):
		var from: int = out.size()
		if runs[i + 1] < 1 or from + runs[i + 1] > MOST_STEPS:
			return []
		out.resize(from + runs[i + 1])
		for k in range(from, out.size()):
			out[k] = runs[i]
	return out


func save(path: String = last) -> Error:
	var file := FileAccess.open_compressed(path, FileAccess.WRITE, FileAccess.COMPRESSION_ZSTD)
	if file == null:
		return FileAccess.get_open_error()
	file.store_var({"format": FORMAT, "setup": setup, "names": names, "a": pack(inputs[0]), "b": pack(inputs[1]), "sums": sums, "print": print_number})
	return file.get_error()


## Null when there is no file or it is not a replay.
static func read(path: String = last) -> NetReplay:
	if not FileAccess.file_exists(path):
		return null
	var file := FileAccess.open_compressed(path, FileAccess.READ, FileAccess.COMPRESSION_ZSTD)
	if file == null or file.get_length() < 8:
		return null
	var d: Variant = file.get_var(false)
	if not d is Dictionary or d.get("format") != FORMAT or not d.get("a") is PackedInt32Array or not d.get("b") is PackedInt32Array or not d.get("sums") is PackedInt64Array or not d.get("names") is Array or not d.get("print") is int:
		return null
	if not d.get("setup") is Dictionary or not d.setup.has_all(["rules", "a", "b", "seed"]):
		return null
	var r := NetReplay.new()
	r.setup = d.setup
	r.names = d.names
	r.inputs = [unpack(d.a), unpack(d.b)]
	r.sums = d.sums
	r.print_number = d.print
	return r


## Plays it through without a picture. Returns the first check step that differs, or -1 when all is as it was.
func first_wrong() -> int:
	var sim := NetSetup.make_sim(setup)
	for i in steps:
		@warning_ignore("integer_division")
		var k: int = i / NetRollback.CHECK_EVERY - 1
		if i % NetRollback.CHECK_EVERY == 0 and k >= 0 and k < sums.size() and sums[k] != sim.checksum():
			return i
		sim.step(inputs[0][i], inputs[1][i])
	return -1
