extends RefCounted
class_name NakamaBinaryCodec

const FIELD_CID := 1
const FIELD_ERROR := 11
const FIELD_MATCH_DATA := 14
const FIELD_MATCH_DATA_SEND := 15
const FIELD_STREAM_DATA := 30

const MESSAGE_FIELDS := {
	"match_data_send": FIELD_MATCH_DATA_SEND,
	"stream_data": FIELD_STREAM_DATA,
}

static func varint(value: int) -> PackedByteArray:
	var out := PackedByteArray()
	var v := value
	while v >= 0x80:
		out.append((v & 0x7F) | 0x80)
		v >>= 7
	out.append(v)
	return out

static func append_key(out: PackedByteArray, field: int, wire: int) -> void:
	out.append_array(varint((field << 3) | wire))

static func append_bytes_field(out: PackedByteArray, field: int, data: PackedByteArray) -> void:
	append_key(out, field, 2)
	out.append_array(varint(data.size()))
	out.append_array(data)

static func append_string_field(out: PackedByteArray, field: int, text: String) -> void:
	append_bytes_field(out, field, text.to_utf8_buffer())

static func append_int_field(out: PackedByteArray, field: int, value: int) -> void:
	append_key(out, field, 0)
	out.append_array(varint(value))

static func read_varint(data: PackedByteArray, pos: int) -> Array:
	var result := 0
	var shift := 0
	var b := 0
	while pos < data.size():
		b = data[pos]
		pos += 1
		result |= (b & 0x7F) << shift
		if (b & 0x80) == 0:
			break
		shift += 7
	return [result, pos]

static func read_field(data: PackedByteArray, pos: int) -> Array:
	var key_part := read_varint(data, pos)
	var key: int = key_part[0]
	pos = int(key_part[1])
	var field := key >> 3
	var wire := key & 7
	var value: Variant = null
	if wire == 0:
		var part := read_varint(data, pos)
		value = int(part[0])
		pos = int(part[1])
	elif wire == 2:
		var length_part := read_varint(data, pos)
		var size := int(length_part[0])
		pos = int(length_part[1])
		value = data.slice(pos, pos + size)
		pos += size
	elif wire == 5:
		value = data.slice(pos, pos + 4)
		pos += 4
	elif wire == 1:
		value = data.slice(pos, pos + 8)
		pos += 8
	return [field, wire, value, pos]

static func encode_message(msg_key: String, payload: Dictionary) -> PackedByteArray:
	var body := PackedByteArray()
	if msg_key == "match_data_send":
		append_string_field(body, 1, String(payload.get("match_id", "")))
		append_int_field(body, 2, int(payload.get("op_code", 0)))
		var raw: PackedByteArray = Marshalls.base64_to_raw(String(payload.get("data", "")))
		append_bytes_field(body, 3, raw)
		if bool(payload.get("reliable", false)):
			append_int_field(body, 5, 1)
	elif msg_key == "stream_data":
		var stream: Dictionary = payload.get("stream", {})
		var stream_body := PackedByteArray()
		append_int_field(stream_body, 1, int(stream.get("mode", 0)))
		append_string_field(stream_body, 2, String(stream.get("subject", "")))
		append_string_field(stream_body, 3, String(stream.get("subcontext", "")))
		append_string_field(stream_body, 4, String(stream.get("label", "")))
		append_bytes_field(body, 1, stream_body)
		append_string_field(body, 3, String(payload.get("data", "")))
		if bool(payload.get("reliable", false)):
			append_int_field(body, 4, 1)
	return body

static func encode_envelope(cid: String, msg_key: String, payload: Dictionary) -> PackedByteArray:
	var out := PackedByteArray()
	append_string_field(out, FIELD_CID, cid)
	if MESSAGE_FIELDS.has(msg_key):
		append_bytes_field(out, int(MESSAGE_FIELDS[msg_key]), encode_message(msg_key, payload))
	return out

static func decode_stream(data: PackedByteArray) -> Dictionary:
	var result := {"mode": 0, "subject": "", "subcontext": "", "label": ""}
	var pos := 0
	while pos < data.size():
		var part := read_field(data, pos)
		var field: int = part[0]
		var value: Variant = part[2]
		pos = int(part[3])
		if field == 1:
			result["mode"] = int(value)
		elif field == 2:
			result["subject"] = (value as PackedByteArray).get_string_from_utf8()
		elif field == 3:
			result["subcontext"] = (value as PackedByteArray).get_string_from_utf8()
		elif field == 4:
			result["label"] = (value as PackedByteArray).get_string_from_utf8()
	return result

static func decode_match_data(data: PackedByteArray) -> Dictionary:
	var result := {"match_id": "", "op_code": 0, "data": "", "reliable": false}
	var pos := 0
	while pos < data.size():
		var part := read_field(data, pos)
		var field: int = part[0]
		var value: Variant = part[2]
		pos = int(part[3])
		if field == 1:
			result["match_id"] = (value as PackedByteArray).get_string_from_utf8()
		elif field == 3:
			result["op_code"] = int(value)
		elif field == 4:
			result["data"] = Marshalls.raw_to_base64(value as PackedByteArray)
		elif field == 5:
			result["reliable"] = int(value) != 0
	return result

static func decode_stream_data(data: PackedByteArray) -> Dictionary:
	var result := {"stream": {}, "data": "", "reliable": false}
	var pos := 0
	while pos < data.size():
		var part := read_field(data, pos)
		var field: int = part[0]
		var value: Variant = part[2]
		pos = int(part[3])
		if field == 1:
			result["stream"] = decode_stream(value as PackedByteArray)
		elif field == 3:
			result["data"] = (value as PackedByteArray).get_string_from_utf8()
		elif field == 4:
			result["reliable"] = int(value) != 0
	return result

static func decode_error(data: PackedByteArray) -> Dictionary:
	var result := {"code": 0, "message": ""}
	var pos := 0
	while pos < data.size():
		var part := read_field(data, pos)
		var field: int = part[0]
		var value: Variant = part[2]
		pos = int(part[3])
		if field == 1:
			result["code"] = int(value)
		elif field == 2:
			result["message"] = (value as PackedByteArray).get_string_from_utf8()
	return result

static func decode_envelope(data: PackedByteArray) -> Dictionary:
	var result: Dictionary = {}
	var pos := 0
	while pos < data.size():
		var part := read_field(data, pos)
		var field: int = part[0]
		var value: Variant = part[2]
		pos = int(part[3])
		if value is PackedByteArray:
			if field == FIELD_CID:
				result["cid"] = (value as PackedByteArray).get_string_from_utf8()
			elif field == FIELD_ERROR:
				result["error"] = decode_error(value as PackedByteArray)
			elif field == FIELD_MATCH_DATA:
				result["match_data"] = decode_match_data(value as PackedByteArray)
			elif field == FIELD_STREAM_DATA:
				result["stream_data"] = decode_stream_data(value as PackedByteArray)
	return result
