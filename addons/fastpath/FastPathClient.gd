extends Node
class_name FastPathClient

signal connected(session_id: int)
signal data_received(session_id: int, match_id: String, op_code: int, seq: int, payload: PackedByteArray)
signal pong(timestamp: int)
signal failed(message: String)

@export var server_host: String = "127.0.0.1"
@export var server_port: int = 7351
@export var auth_token: String = ""

var session_id: int = 0
var socket: PacketPeerUDP = PacketPeerUDP.new()

const MAGIC := 0x47
const VERSION := 1
const TYPE_HELLO := 1
const TYPE_ACK := 2
const TYPE_DATA := 3
const TYPE_PING := 4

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

func send_data(match_id: String, op_code: int, seq: int, payload: PackedByteArray, reliable: bool = false) -> Error:
	if session_id == 0:
		return ERR_UNCONFIGURED
	var match_bytes := match_id.to_utf8_buffer()
	var out := PackedByteArray()
	out.resize(23 + match_bytes.size() + payload.size())
	out[0] = MAGIC
	out[1] = VERSION
	out[2] = TYPE_DATA
	put_u64(out, 3, session_id)
	put_u32(out, 11, op_code)
	put_u32(out, 15, seq)
	out[19] = 1 if reliable else 0
	out[20] = match_bytes.size()
	for i in match_bytes.size():
		out[21 + i] = match_bytes[i]
	var pos := 21 + match_bytes.size()
	put_u16(out, pos, payload.size())
	for i in payload.size():
		out[pos + 2 + i] = payload[i]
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
				data_received.emit(get_u64(packet, 3), match_id, get_u32(packet, 11), get_u32(packet, 15), payload)
			TYPE_PING:
				if packet.size() >= 11:
					pong.emit(get_u64(packet, 3))
			_:
				failed.emit("unknown packet type %d" % packet[2])

func close() -> void:
	socket.close()
	session_id = 0
