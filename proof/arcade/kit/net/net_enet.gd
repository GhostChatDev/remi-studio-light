class_name NetEnet
extends NetLine
## A real line over UDP, through Godot's ENet, to an address that can be reached: the same machine, the same house, or a
## machine whose router lets the port in. See NOTES.md for what play across the internet needs on top.
##   var line := NetEnet.host(7777)      var line := NetEnet.join("192.168.1.20", 7777)      state "opening" -> "open" -> "closed"

const PORT: int = 47810
const OPENING_MS: int = 8000

var peer: ENetPacketPeer
var is_host: bool = false
var _net: ENetConnection
var _began: int = 0
var _in: Array[PackedByteArray] = []


static func host(port: int = PORT) -> NetEnet:
	var line := NetEnet.new()
	line.is_host = true
	line._net = ENetConnection.new()
	var probe := PacketPeerUDP.new()   # asks quietly first; ENet itself would shout an error
	var free: bool = probe.bind(port) == OK
	probe.close()
	if not free or line._net.create_host_bound("*", port, 1, 1) != OK:
		line._fail("Port %d is in use by another program." % port)
	return line


static func join(to: String, port: int = PORT) -> NetEnet:
	var line := NetEnet.new()
	line._net = ENetConnection.new()
	line._began = Time.get_ticks_msec()
	if line._net.create_host(1, 1) != OK:
		line._fail("This machine gives no network.")
		return line
	line.peer = line._net.connect_to_host(to, port, 1)
	if line.peer == null:
		line._fail("The address \"%s\" is not known." % to)
	return line


## "host" or "host:port" as typed by a person -> [host, port]; empty when it cannot be read.
static func parse(text: String) -> Array:
	text = text.strip_edges()
	var port: int = PORT
	if text.count(":") == 1:
		var after: String = text.get_slice(":", 1)
		if not after.is_valid_int() or after.to_int() < 1 or after.to_int() > 65535:
			return []
		port = after.to_int()
		text = text.get_slice(":", 0)
	return [] if text == "" or text.contains(" ") else [text, port]


## The addresses other machines in the same house can use.
static func my_addresses() -> Array[String]:
	var out: Array[String] = []
	for a in IP.get_local_addresses():
		if a.count(".") == 3 and not a.begins_with("127.") and not a.begins_with("169.254."):
			out.append(a)
	return out


func poll() -> Array[PackedByteArray]:
	if _net != null and state != CLOSED:
		_service()
	if state == OPENING and not is_host and Time.get_ticks_msec() - _began > OPENING_MS:
		_fail("Nobody answers at this address.")
	var out := _in
	_in = []
	return out


func _service() -> void:
	for i in 1000:
		var event: Array = _net.service(0)
		match event[0]:
			ENetConnection.EVENT_CONNECT:
				peer = event[1]
				peer.throttle_configure(5000, 32, 0)   # ENet throws packets away by itself when the ping rises; we never want that
				peer.set_timeout(0, 6000, 8000)
				state = OPEN
			ENetConnection.EVENT_DISCONNECT:
				_fail("The line was closed." if state == OPEN else "Nobody answers at this address.")
				return
			ENetConnection.EVENT_RECEIVE:
				_in.append((event[1] as ENetPacketPeer).get_packet())
			ENetConnection.EVENT_ERROR:
				_fail("The network of this machine gave up.")
				return
			_:
				return


## Unsequenced: ENet would otherwise drop a packet that was overtaken, and ours are useful in any order.
func send(packet: PackedByteArray) -> void:
	if state == OPEN and peer != null and peer.is_active():
		packets_out += 1
		bytes_out += packet.size()
		peer.send(0, packet, ENetPacketPeer.FLAG_UNSEQUENCED if packet.size() < 1300 else ENetPacketPeer.FLAG_UNRELIABLE_FRAGMENT)


func flush() -> void:
	if _net != null and state == OPEN:
		_net.flush()


func close() -> void:
	if _net != null:
		if peer != null and peer.is_active():
			_net.flush()
			peer.peer_disconnect_now()
		_net.destroy()
		_net = null
	peer = null
	state = CLOSED


func address() -> String:
	return "%s:%d" % [peer.get_remote_address(), peer.get_remote_port()] if peer != null and peer.is_active() else ""


func _fail(why: String) -> void:
	trouble = why
	state = CLOSED
