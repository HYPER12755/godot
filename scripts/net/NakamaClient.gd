extends Node

@export var server_url: String = "http://127.0.0.1:7350"
var session_token: String = ""

func authenticate(device_id: String) -> Error:
	var request := HTTPRequest.new()
	add_child(request)
	var body := JSON.stringify({"device_id": device_id})
	var headers := PackedStringArray(["Content-Type: application/json"])
	var err := request.request(server_url + "/v2/account/authenticate/device?create=true", headers, HTTPClient.METHOD_POST, body)
	if err != OK:
		request.free()
		return err
	var response: Array = await request.request_completed
	var code: int = response[1]
	var response_body: PackedByteArray = response[3]
	if code == 200:
		var parsed = JSON.parse_string(response_body.get_string_from_utf8())
		if parsed is Dictionary and parsed.has("token"):
			session_token = String(parsed["token"])
	request.free()
	return OK if code == 200 else ERR_INVALID_DATA
