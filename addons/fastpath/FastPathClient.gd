extends Node
class_name FastPathClient

signal connected(session_id: int)
signal data_received(session_id: int, match_id: String, op_code: int, seq: int, payload: PackedByteArray)
signal pong(timestamp: int)
signal failed(message: String)

@export var server_host: String = "127.0.0.1"
@export var server_port: int = 7351
@export var auth_token: String = ""
@export var delta_compression: bool = true

var session_id: int = 0
var socket: PacketPeerUDP = PacketPeerUDP.new()
var baselines: Dictionary = {}
var pending: Dictionary = {}

const MAGIC := 0x47
const VERSION := 1
const TYPE_HELLO := 1
const TYPE_ACK := 2
const TYPE_DATA := 3
const TYPE_PING := 4
const FLAG_RELIABLE := 1
const FLAG_DELTA := 2

func put_u16(out: PackedByteArray, offset: int, value: int) -> void:
	out[offset] = value & 0xFF
	out[offset + 1] = (value >> 8) & 0xFF

func put_u32(out: PackedByteArray, offset: int, value: int) -> void:
	out[offset] = value & 0xFF
	out[offset + 1] = (value >> 8) & 0xFF
	out[offset + 2] = (value >> 16) & 0xFF
	out[offset + 3] = (value >> 24) & 0xFF

func put_u64(out: PackedByteArray, offset: int, value: int) -> void:
	for i in 8:
		out[offset + i] = (value >> (8 * i)) & 0xFF

func get_u16(data: PackedByteArray, offset: int) -> int:
	return data[offset] | (data[offset + 1] << 8)

func get_u32(data: PackedByteArray, offset: int) -> int:
	var value := 0
	for i in 4:
		value |= data[offset + i] << (8 * i)
	return value

func get_u64(data: PackedByteArray, offset: int) -> int:
	var value := 0
	for i in 8:
		value |= data[offset + i] << (8 * i)
	return value

func connect_to_host(host: String = server_host, port: int = server_port, token: String = auth_token) -> Error:
	server_host = host
	server_port = port
	auth_token = token
	session_id = 0
	var err := socket.connect_to_host(host, port)
	if err != OK:
		failed.emit("connect failed: %d" % err)
		return err
	var hello := PackedByteArray()
	hello.resize(5 + token.length())
	hello[0] = MAGIC
	hello[1] = VERSION
	hello[2] = TYPE_HELLO
	put_u16(hello, 3, token.length())
	for i in token.length():
		hello[5 + i] = token.unicode_at(i)
	err = socket.put_packet(hello)
	if err != OK:
		failed.emit("hello failed: %d" % err)
	return err

func build_delta(old: PackedByteArray, current: PackedByteArray, version: int) -> PackedByteArray:
	var out := PackedByteArray()
	out.resize(4)
	put_u16(out, 0, version)
	var count := 0
	for i in mini(old.size(), current.size()):
		if old[i] != current[i]:
			count += 1
	if current.size() > old.size():
		count += 1
	put_u16(out, 2, count)
	for i in mini(old.size(), current.size()):
		if old[i] != current[i]:
			var entry := PackedByteArray()
			entry.resize(5)
			put_u16(entry, 0, i)
			put_u16(entry, 2, 1)
			entry[4] = current[i]
			out.append_array(entry)
	if current.size() > old.size():
		var tail := PackedByteArray()
		tail.resize(4 + current.size() - old.size())
		put_u16(tail, 0, old.size())
		put_u16(tail, 2, current.size() - old.size())
		for i in current.size() - old.size():
			tail[4 + i] = current[old.size() + i]
		out.append_array(tail)
	return out

func apply_delta(base: PackedByteArray, delta: PackedByteArray) -> PackedByteArray:
	if delta.size() < 4:
		return PackedByteArray()
	var out := base.duplicate()
	var count := get_u16(delta, 2)
	var pos := 4
	for _i in count:
		if delta.size() < pos + 4:
			return PackedByteArray()
		var offset := get_u16(delta, pos)
		var length := get_u16(delta, pos + 2)
		pos += 4
		while out.size() < offset + length:
			out.append(0)
		for j in length:
			out[offset + j] = delta[pos + j]
		pos += length
	return out

func send_data(match_id: String, op_code: int, seq: int, payload: PackedByteArray, reliable: bool = false) -> Error:
	if session_id == 0:
		return ERR_UNCONFIGURED
	var body := payload
	var flags := 0
	if reliable:
		flags |= FLAG_RELIABLE
	var key := "%s|%d" % [match_id, op_code]
	if delta_compression and baselines.has(key):
		var old: Dictionary = baselines[key]
		var version: int = int(old["version"]) + 1
		body = build_delta(old["payload"] as PackedByteArray, payload, version)
		pending[str(seq)] = {
			"baseline": (old["payload"] as PackedByteArray).duplicate(),
			"expected": payload.duplicate(),
		}
		baselines[key] = {"payload": payload.duplicate(), "version": version}
		flags |= FLAG_DELTA
	elif delta_compression:
		baselines[key] = {"payload": payload.duplicate(), "version": 1}
	var match_bytes := match_id.to_utf8_buffer()
	var out := PackedByteArray()
	out.resize(23 + match_bytes.size() + body.size())
	out[0] = MAGIC
	out[1] = VERSION
	out[2] = TYPE_DATA
	put_u64(out, 3, session_id)
	put_u32(out, 11, op_code)
	put_u32(out, 15, seq)
	out[19] = flags
	out[20] = match_bytes.size()
	for i in match_bytes.size():
		out[21 + i] = match_bytes[i]
	var pos := 21 + match_bytes.size()
	put_u16(out, pos, body.size())
	for i in body.size():
		out[pos + 2 + i] = body[i]
	return socket.put_packet(out)

func send_ping() -> Error:
	var out := PackedByteArray()
	out.resize(11)
	out[0] = MAGIC
	out[1] = VERSION
	out[2] = TYPE_PING
	put_u64(out, 3, Time.get_ticks_usec())
	return socket.put_packet(out)

func _process(_delta: float) -> void:
	while socket.get_available_packet_count() > 0:
		var packet := socket.get_packet()
		if packet.size() < 3 or packet[0] != MAGIC or packet[1] != VERSION:
			continue
		match packet[2]:
			TYPE_ACK:
				if packet.size() >= 11:
					session_id = get_u64(packet, 3)
					connected.emit(session_id)
			TYPE_DATA:
				if packet.size() < 23:
					continue
				var match_len := packet[20]
				var match_id := packet.slice(21, 21 + match_len).get_string_from_utf8()
				var pos := 21 + match_len
				var payload_len := get_u16(packet, pos)
				var payload := packet.slice(pos + 2, pos + 2 + payload_len)
				var flags := packet[19]
				var final_payload := payload
				if (flags & FLAG_DELTA) != 0:
					var seq_key := str(get_u32(packet, 15))
					if pending.has(seq_key):
						var p: Dictionary = pending[seq_key]
						final_payload = apply_delta(p["baseline"] as PackedByteArray, payload)
						pending.erase(seq_key)
					else:
						var key := "%s|%d" % [match_id, get_u32(packet, 11)]
						if baselines.has(key):
							var b: Dictionary = baselines[key]
							final_payload = apply_delta(b["payload"] as PackedByteArray, payload)
							baselines[key] = {"payload": final_payload.duplicate(), "version": int(b["version"]) + 1}
				data_received.emit(get_u64(packet, 3), match_id, get_u32(packet, 11), get_u32(packet, 15), final_payload)
			TYPE_PING:
				if packet.size() >= 11:
					pong.emit(get_u64(packet, 3))
			_:
				failed.emit("unknown packet type %d" % packet[2])

func close() -> void:
	socket.close()
	session_id = 0
