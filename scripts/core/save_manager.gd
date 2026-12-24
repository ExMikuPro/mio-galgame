class_name SaveManager
extends RefCounted
## 轻量本地存档管理器：存取 user://mio_save.json。
## 记录 current_node_id、player_bg、player_name、visited_nodes、passed_nodes、code_draft。

const DEFAULT_SAVE_PATH: String = "user://mio_save.json"

var save_path: String = DEFAULT_SAVE_PATH
var last_error: String = ""


static func create_default_data() -> Dictionary:
	return {
		"version": 1,
		"current_node_id": "ep00_1_main",
		"player_bg": "fresh",
		"player_name": "",
		"visited_nodes": ["ep00_0_intro", "ep00_1_main"],
		"passed_nodes": [],
		"code_draft": "",
		"updated_at": "",
	}


func _init(path: String = DEFAULT_SAVE_PATH) -> void:
	save_path = path


func has_save() -> bool:
	return FileAccess.file_exists(save_path)


func save_data(data: Dictionary) -> bool:
	last_error = ""
	var payload: Dictionary = _normalize_data(data)
	payload["updated_at"] = Time.get_datetime_string_from_system(false, true)

	var json_str: String = JSON.stringify(payload, "\t")
	var file := FileAccess.open(save_path, FileAccess.WRITE)
	if file == null:
		last_error = "Failed to open save file for writing: %s (err=%d)" % [save_path, FileAccess.get_open_error()]
		push_warning("[SaveManager] %s" % last_error)
		return false

	file.store_string(json_str)
	file.close()
	return true


func load_data() -> Dictionary:
	last_error = ""
	if not has_save():
		last_error = "Save file not found: %s" % save_path
		return {}

	var file := FileAccess.open(save_path, FileAccess.READ)
	if file == null:
		last_error = "Failed to open save file for reading: %s (err=%d)" % [save_path, FileAccess.get_open_error()]
		push_warning("[SaveManager] %s" % last_error)
		return {}

	var raw: String = file.get_as_text()
	file.close()

	var parsed: Variant = JSON.parse_string(raw)
	if typeof(parsed) != TYPE_DICTIONARY:
		last_error = "Invalid JSON format in save file: %s" % save_path
		push_warning("[SaveManager] %s" % last_error)
		return {}

	return _normalize_data(parsed as Dictionary)


func _normalize_data(raw: Dictionary) -> Dictionary:
	var defaults := create_default_data()
	var out: Dictionary = {
		"version": int(raw.get("version", defaults["version"])),
		"current_node_id": str(raw.get("current_node_id", defaults["current_node_id"])),
		"player_bg": str(raw.get("player_bg", defaults["player_bg"])),
		"player_name": str(raw.get("player_name", defaults["player_name"])),
		"visited_nodes": _to_string_array(raw.get("visited_nodes", defaults["visited_nodes"])),
		"passed_nodes": _to_string_array(raw.get("passed_nodes", defaults["passed_nodes"])),
		"code_draft": str(raw.get("code_draft", defaults["code_draft"])),
		"updated_at": str(raw.get("updated_at", "")),
	}
	return out


func _to_string_array(value: Variant) -> Array[String]:
	var result: Array[String] = []
	if value is Array:
		for item in value:
			var s: String = str(item)
			if not s.is_empty() and not result.has(s):
				result.append(s)
	return result
