class_name EP00ScriptParser
extends RefCounted
## 运行时解析 JSON 驱动的 EP00 剧本（res://data/ep00_story.json），
## 避免在代码或场景中硬编码台词、选项、立绘路径与初始代码。
##
## 【导出提醒】
## 使用 Godot 导出可执行文件时，请务必在 `export_presets.cfg` 的
## `include_filter`（non-resource filters）中添加 `*.json`，确保剧本 JSON 文件随包导出。
## （`docs/EP00_Script_v0.2.txt` 仅作为纯文字草稿归档，运行时不再读取 .txt。）

const DEFAULT_SCRIPT_PATH: String = "res://data/ep00_story.json"
const EP01_SCRIPT_PATH: String = "res://data/ep01_story.json"
const EP02_SCRIPT_PATH: String = "res://data/ep02_story.json"
const EP03_SCRIPT_PATH: String = "res://data/ep03_story.json"
const ALL_SCRIPT_PATHS: Array[String] = [
	DEFAULT_SCRIPT_PATH,
	EP01_SCRIPT_PATH,
	EP02_SCRIPT_PATH,
	EP03_SCRIPT_PATH,
]

const DEFAULT_PORTRAITS: Dictionary = {
	"normal": "res://assets/title/mio_normal.png",
	"smug": "res://assets/title/mio_normal.png",
	"shock": "res://assets/title/mio_normal.png",
	"smile": "res://assets/characters/mio_smile.png",
	"shy_smile": "res://assets/characters/mio_smile.png",
	"proud": "res://assets/characters/mio_smile.png",
	"praise": "res://assets/characters/mio_praise.jpg",
	"annoyed": "res://assets/characters/mio_annoyed.jpg",
	"tsundere": "res://assets/characters/mio_tsundere_point.jpg",
}

var source_path: String = DEFAULT_SCRIPT_PATH
var story_meta: Dictionary = {}
var portraits: Dictionary = DEFAULT_PORTRAITS.duplicate()
var backgrounds: Dictionary = {}
var nodes: Dictionary = {}          # node_id -> raw/normalized node Dictionary
var sections: Dictionary = {}       # 兼容视图：node_id -> normalized section Dictionary
var node_order: Array[String] = []
var loaded: bool = false
var last_error: String = ""


static func load_default() -> EP00ScriptParser:
	var parser := EP00ScriptParser.new()
	parser.load_from_path(DEFAULT_SCRIPT_PATH)
	return parser


static func load_all_episodes() -> EP00ScriptParser:
	var parser := EP00ScriptParser.new()
	parser.load_from_paths(ALL_SCRIPT_PATHS)
	return parser


func load_from_paths(paths: Array[String]) -> bool:
	var any_loaded: bool = false
	for i in range(paths.size()):
		var p: String = paths[i]
		if i == 0:
			any_loaded = load_from_path(p) or any_loaded
		elif FileAccess.file_exists(p):
			any_loaded = merge_from_path(p) or any_loaded
	return any_loaded


func merge_from_path(path: String) -> bool:
	if not FileAccess.file_exists(path):
		push_warning("[EP00ScriptParser] Story JSON file not found for merge: %s" % path)
		return false
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_warning("[EP00ScriptParser] Failed to open story JSON file for merge: %s (err=%d)" % [path, FileAccess.get_open_error()])
		return false
	var raw_text: String = file.get_as_text()
	file.close()
	return _parse_json_text_internal(raw_text, path, true)


func load_from_path(path: String = DEFAULT_SCRIPT_PATH) -> bool:
	source_path = path
	story_meta.clear()
	portraits = DEFAULT_PORTRAITS.duplicate()
	backgrounds.clear()
	nodes.clear()
	sections.clear()
	node_order.clear()
	loaded = false
	last_error = ""

	if not FileAccess.file_exists(path):
		last_error = "Story JSON file not found: %s" % path
		push_warning("[EP00ScriptParser] %s" % last_error)
		return false

	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		last_error = "Failed to open story JSON file: %s (err=%d)" % [path, FileAccess.get_open_error()]
		push_warning("[EP00ScriptParser] %s" % last_error)
		return false

	var raw_text: String = file.get_as_text()
	file.close()

	return parse_json_text(raw_text)


func parse_json_text(raw_text: String) -> bool:
	return _parse_json_text_internal(raw_text, source_path, false)


func _parse_json_text_internal(raw_text: String, path_label: String, merge_mode: bool) -> bool:
	if not merge_mode:
		story_meta.clear()
		portraits = DEFAULT_PORTRAITS.duplicate()
		backgrounds.clear()
		nodes.clear()
		sections.clear()
		node_order.clear()
		loaded = false
	last_error = ""

	var parsed: Variant = JSON.parse_string(raw_text)
	if parsed == null or not (parsed is Dictionary):
		last_error = "Invalid JSON root in %s (expected Dictionary)" % path_label
		push_warning("[EP00ScriptParser] %s" % last_error)
		return false

	var root: Dictionary = parsed
	var file_episode: String = str(root.get("episode", "EP00"))
	if not merge_mode:
		story_meta = {
			"schema_version": str(root.get("schema_version", "1.0")),
			"episode": file_episode,
			"title": str(root.get("title", "")),
		}

	if root.has("portraits") and root["portraits"] is Dictionary:
		for k in (root["portraits"] as Dictionary).keys():
			portraits[str(k).to_lower()] = str(root["portraits"][k])
	if root.has("backgrounds") and root["backgrounds"] is Dictionary:
		for k in (root["backgrounds"] as Dictionary).keys():
			backgrounds[str(k)] = str(root["backgrounds"][k])

	var raw_nodes: Variant = root.get("nodes", null)
	if raw_nodes == null or not (raw_nodes is Array):
		last_error = "Missing or invalid 'nodes' array in %s" % path_label
		push_warning("[EP00ScriptParser] %s" % last_error)
		return false

	for idx in range((raw_nodes as Array).size()):
		var item: Variant = (raw_nodes as Array)[idx]
		if not (item is Dictionary):
			push_warning("[EP00ScriptParser] nodes[%d] is not a Dictionary in %s, skipping." % [idx, path_label])
			continue
		var raw_node: Dictionary = item
		var nid: String = str(raw_node.get("id", "")).strip_edges()
		if nid.is_empty():
			push_warning("[EP00ScriptParser] nodes[%d] missing 'id' in %s, skipping." % [idx, path_label])
			continue
		var norm: Dictionary = _normalize_node(raw_node, nid, file_episode)
		nodes[nid] = norm
		sections[nid] = norm
		if not node_order.has(nid):
			node_order.append(nid)

	loaded = true
	return true


func _normalize_node(raw: Dictionary, nid: String, default_episode: String = "EP00") -> Dictionary:
	if not raw.has("title"):
		push_warning("[EP00ScriptParser] Node '%s' missing 'title', falling back to id." % nid)
	if not raw.has("steps"):
		push_warning("[EP00ScriptParser] Node '%s' missing 'steps', falling back to empty array." % nid)

	var code_file: String = str(raw.get("code_file", raw.get("mio_file", "")))
	var initial_code_lines: Array[String] = []
	var raw_code: Variant = raw.get("initial_code", "")
	if raw_code is String:
		var code_str: String = raw_code
		if not code_str.is_empty():
			for ln in code_str.replace("\r\n", "\n").split("\n"):
				initial_code_lines.append(ln)
	elif raw_code is Array:
		for ln in (raw_code as Array):
			initial_code_lines.append(str(ln))

	var keywords: Array[String] = []
	var raw_kw: Variant = raw.get("keywords", [])
	if raw_kw is Array:
		for k in (raw_kw as Array):
			keywords.append(str(k))
	elif raw_kw is String and not str(raw_kw).is_empty():
		keywords.append(str(raw_kw))

	var kw_hint: String = str(raw.get("keywords_hint", ""))
	if kw_hint.is_empty() and not keywords.is_empty():
		kw_hint = " / ".join(PackedStringArray(keywords))

	var ref_out: Array[String] = []
	var raw_ref: Variant = raw.get("reference_output", [])
	if raw_ref is Array:
		for r in (raw_ref as Array):
			ref_out.append(str(r))

	# Normalize steps with inheritance for optional fields
	var node_bg: String = resolve_background_path(str(raw.get("bg", "")))
	var raw_steps: Array = raw.get("steps", []) if raw.get("steps", []) is Array else []
	var norm_steps: Array[Dictionary] = _resolve_step_inheritance(raw_steps, nid, node_bg)

	# Build compatibility collections (shots, options, branches, main_lines)
	var shots: Dictionary = {}
	var options: Array[Dictionary] = []
	var branches: Dictionary = {}
	var main_lines: Array[Dictionary] = []

	for step in norm_steps:
		var stype: String = str(step.get("type", "dialogue"))
		if stype == "choice":
			var save_key: String = str(step.get("save_key", ""))
			var raw_opts: Array = step.get("options", []) if step.get("options", []) is Array else []
			for opt_i in range(raw_opts.size()):
				var opt_d: Dictionary = raw_opts[opt_i] if raw_opts[opt_i] is Dictionary else {}
				var label: String = str(opt_d.get("label", ""))
				var value: String = str(opt_d.get("value", ""))
				var next_id: String = str(opt_d.get("next", ""))
				var state_str: String = "%s = \"%s\"" % [save_key, value] if not save_key.is_empty() else value
				options.append({
					"index": opt_i + 1,
					"label": label,
					"text": label,
					"value": value,
					"save_key": save_key,
					"next": next_id,
					"state": state_str,
				})
			continue

		var branch_key: String = str(step.get("branch", ""))
		var when_cond: String = str(step.get("when", ""))
		var shot_id: String = str(step.get("shot", ""))

		if not branch_key.is_empty():
			if not branches.has(branch_key):
				branches[branch_key] = {
					"condition": when_cond,
					"lines": [],
				}
			(branches[branch_key]["lines"] as Array).append(step)
		elif not shot_id.is_empty():
			if not shots.has(shot_id):
				shots[shot_id] = []
			(shots[shot_id] as Array).append(step)
		else:
			main_lines.append(step)

	# Fail branches (compatibility with `errors` in main_stage_normal.gd)
	var fail_branches: Array[Dictionary] = []
	var errors_compat: Array[Dictionary] = []
	var raw_fails: Variant = raw.get("fail_branches", [])
	if raw_fails is Array:
		for fb in (raw_fails as Array):
			if fb is Dictionary:
				var d: Dictionary = fb
				var expr: String = str(d.get("expression", "annoyed"))
				var text: String = str(d.get("text", d.get("dialogue", "")))
				var entry := d.duplicate(true)
				entry["id"] = str(d.get("id", ""))
				entry["when"] = str(d.get("when", ""))
				entry["trigger"] = str(d.get("trigger", ""))
				entry["speaker"] = str(d.get("speaker", "Mio"))
				entry["expression"] = expr
				entry["portrait"] = str(d.get("portrait", get_portrait_path(expr)))
				entry["text"] = text
				entry["dialogue"] = text
				entry["tts_id"] = str(d.get("tts_id", ""))
				fail_branches.append(entry)
				errors_compat.append(entry)

	# Three-stage MCP hints (compatibility with `help` in ci_progress_tree.gd)
	var raw_mcp: Dictionary = raw.get("mcp_hints", {}) if raw.get("mcp_hints", {}) is Dictionary else {}
	var self_reply: Dictionary = raw_mcp.get("self_reply", {}) if raw_mcp.get("self_reply", {}) is Dictionary else {}
	var help_levels: Dictionary = {}
	var raw_levels: Variant = raw_mcp.get("levels", [])
	if raw_levels is Array:
		for lv_item in (raw_levels as Array):
			if lv_item is Dictionary:
				var lv_num: int = int(lv_item.get("level", 0))
				var lv_key: String = "lv%d" % lv_num
				var lv_text: String = str(lv_item.get("text", lv_item.get("dialogue", "")))
				help_levels[lv_key] = {
					"level": lv_num,
					"name": str(lv_item.get("name", "")),
					"speaker": str(lv_item.get("speaker", "Mio")),
					"expression": str(lv_item.get("expression", "normal")),
					"portrait": str(lv_item.get("portrait", get_portrait_path(str(lv_item.get("expression", "normal"))))),
					"text": lv_text,
					"dialogue": lv_text,
					"tts_id": str(lv_item.get("tts_id", "")),
				}

	var help_compat: Dictionary = {
		"self_label": str(raw_mcp.get("self_label", "")),
		"self_dialogue": str(self_reply.get("text", self_reply.get("dialogue", ""))),
		"self_expression": str(self_reply.get("expression", "normal")),
		"self_portrait": str(self_reply.get("portrait", get_portrait_path(str(self_reply.get("expression", "normal"))))),
		"help_label": str(raw_mcp.get("help_label", "")),
		"levels": help_levels,
	}

	# Pass feedback (supports {player_name} placeholder)
	var pass_feedback: Array[Dictionary] = []
	var raw_pass: Variant = raw.get("pass_feedback", [])
	if raw_pass is Array:
		for pf in (raw_pass as Array):
			if pf is Dictionary:
				var pexpr: String = str(pf.get("expression", "smile"))
				var ptxt: String = str(pf.get("text", ""))
				var pf_entry := {
					"speaker": str(pf.get("speaker", "Mio")),
					"expression": pexpr,
					"portrait": str(pf.get("portrait", get_portrait_path(pexpr))),
					"delay_sec": float(pf.get("delay_sec", 0.0)),
					"sfx": str(pf.get("sfx", "")),
					"when": str(pf.get("when", "")),
					"text": ptxt,
					"tts_id": str(pf.get("tts_id", "")),
				}
				if pf.has("cursor_action") and pf["cursor_action"] is Dictionary:
					pf_entry["cursor_action"] = (pf["cursor_action"] as Dictionary).duplicate(true)
				pass_feedback.append(pf_entry)

	var pass_feedback_autofix: Array[Dictionary] = []
	var raw_pass_autofix: Variant = raw.get("pass_feedback_autofix", [])
	if raw_pass_autofix is Array:
		for pf in (raw_pass_autofix as Array):
			if pf is Dictionary:
				var pexpr: String = str(pf.get("expression", "smile"))
				var ptxt: String = str(pf.get("text", ""))
				pass_feedback_autofix.append({
					"speaker": str(pf.get("speaker", "Mio")),
					"expression": pexpr,
					"portrait": str(pf.get("portrait", get_portrait_path(pexpr))),
					"delay_sec": float(pf.get("delay_sec", 0.0)),
					"sfx": str(pf.get("sfx", "")),
					"when": str(pf.get("when", "")),
					"text": ptxt,
					"tts_id": str(pf.get("tts_id", "")),
				})

	var next_val: Variant = raw.get("next", null)
	var next_id_str: String = "" if next_val == null else str(next_val)

	var norm_node := {
		"id": nid,
		"key": nid,
		"episode": str(raw.get("episode", default_episode)),
		"header": str(raw.get("header", nid.to_upper())),
		"title": str(raw.get("title", nid)),
		"full_title": "%s %s" % [str(raw.get("header", nid)), str(raw.get("title", nid))],
		"keywords": keywords,
		"keywords_hint": kw_hint,
		"goal": str(raw.get("goal", "")),
		"c_mapping": str(raw.get("c_mapping", "")),
		"portrait": str(raw.get("portrait", "")),
		"bg": node_bg,
		"code_file": code_file,
		"mio_file": code_file,
		"initial_code": initial_code_lines,
		"initial_code_text": "\n".join(PackedStringArray(initial_code_lines)),
		"reference_output": ref_out,
		"next": next_id_str,
		"next_chapter": str(raw.get("next_chapter", "")),
		"next_keywords_preview": str(raw.get("next_keywords_preview", "")),
		"steps": norm_steps,
		"options": options,
		"branches": branches,
		"shots": shots,
		"main_lines": main_lines,
		"fail_branches": fail_branches,
		"errors": errors_compat,
		"mcp_hints": raw_mcp,
		"help": help_compat,
		"pass_feedback": pass_feedback,
		"pass_feedback_autofix": pass_feedback_autofix,
		"pass_lines": pass_feedback,
	}
	# Preserve any extra custom fields declared in JSON (e.g. nudge_keyword)
	for rk in raw.keys():
		var rks: String = str(rk)
		if not norm_node.has(rks):
			norm_node[rks] = raw[rk]
	return norm_node


## 按顺序解析 step 的可选字段：若当前 step 未声明，则继承上一句状态。
func _resolve_step_inheritance(raw_steps: Array, nid: String, initial_bg: String = "") -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var state_bg: String = initial_bg
	var state_speaker: String = "Mio"
	var state_expr: String = "normal"
	var state_portrait: String = get_portrait_path("normal")
	var state_slot: String = "left"
	var state_scale: float = 1.0
	var state_ui: Dictionary = {
		"show_editor": true,
		"show_file_tree": false,
		"show_run_btn": true,
		"show_mcp": false,
	}

	for i in range(raw_steps.size()):
		var item: Variant = raw_steps[i]
		if not (item is Dictionary):
			push_warning("[EP00ScriptParser] Node '%s' steps[%d] is not a Dictionary, skipping." % [nid, i])
			continue
		var s: Dictionary = item
		var stype: String = str(s.get("type", "dialogue"))

		if stype == "choice":
			if not s.has("options") or not (s["options"] is Array):
				push_warning("[EP00ScriptParser] Node '%s' choice step[%d] missing 'options' array." % [nid, i])
			var choice_entry := s.duplicate(true)
			choice_entry["type"] = "choice"
			result.append(choice_entry)
			continue

		if s.has("bg"):
			state_bg = resolve_background_path(str(s["bg"]))
		if s.has("speaker"):
			state_speaker = str(s["speaker"])
		if s.has("expression"):
			state_expr = str(s["expression"])
			if not s.has("portrait"):
				state_portrait = get_portrait_path(state_expr)
		if s.has("portrait"):
			state_portrait = str(s["portrait"])
		if s.has("slot"):
			var slot_val: String = str(s["slot"])
			if slot_val in ["left", "center", "right", "hide"]:
				state_slot = slot_val
			else:
				push_warning("[EP00ScriptParser] Node '%s' steps[%d] invalid slot '%s', keeping '%s'." % [nid, i, slot_val, state_slot])
		if s.has("scale"):
			state_scale = float(s["scale"])
		if s.has("ui") and s["ui"] is Dictionary:
			var ui_d: Dictionary = s["ui"]
			for uk in ui_d.keys():
				state_ui[str(uk)] = ui_d[uk]

		var resolved := {
			"type": stype,
			"bg": state_bg,
			"transition": str(s.get("transition", "")),
			"transition_sec": float(s.get("transition_sec", 0.4)),
			"sfx": str(s.get("sfx", "")),
			"delay_sec": float(s.get("delay_sec", 0.0)),
			"speaker": state_speaker,
			"expression": state_expr,
			"portrait": state_portrait,
			"slot": state_slot,
			"scale": state_scale,
			"text": str(s.get("text", "")),
			"tts_id": str(s.get("tts_id", "")),
			"when": str(s.get("when", "")),
			"shot": str(s.get("shot", "")),
			"branch": str(s.get("branch", "")),
			"ui": state_ui.duplicate(),
		}
		if s.has("cursor_action") and s["cursor_action"] is Dictionary:
			resolved["cursor_action"] = (s["cursor_action"] as Dictionary).duplicate(true)
		if s.has("select_file"):
			resolved["select_file"] = str(s["select_file"])
		if s.has("demo_console") and s["demo_console"] is Dictionary:
			resolved["demo_console"] = (s["demo_console"] as Dictionary).duplicate(true)
		result.append(resolved)

	return result


func resolve_background_path(bg_or_key: String) -> String:
	var key: String = bg_or_key.strip_edges()
	if key.is_empty():
		return ""
	if backgrounds.has(key):
		return str(backgrounds[key])
	return key


func get_portrait_path(expr_or_key: String) -> String:
	var key: String = expr_or_key.strip_edges().to_lower()
	if key.contains("->"):
		key = key.split("->")[0].strip_edges()
	if portraits.has(key):
		return str(portraits[key])
	return str(DEFAULT_PORTRAITS.get("smile", "res://assets/characters/mio_smile.png"))


func get_node_ids() -> Array[String]:
	return node_order.duplicate()


func get_node_data(node_id: String) -> Dictionary:
	return get_section(node_id)


func get_section(section_key: String) -> Dictionary:
	if sections.has(section_key):
		return sections[section_key]
	if not section_key.is_empty():
		push_warning("[EP00ScriptParser] Missing node/section '%s' in %s" % [section_key, source_path])
	return {}


## 返回经过条件过滤（如 when: "player_bg == 'fresh'"）和占位符替换后的可执行步骤列表。
func get_resolved_steps(node_id: String, vars: Dictionary = {}) -> Array[Dictionary]:
	var sec: Dictionary = get_section(node_id)
	if sec.is_empty():
		return []
	var out: Array[Dictionary] = []
	for step in sec.get("steps", []):
		var when_expr: String = str(step.get("when", ""))
		if not when_expr.is_empty() and not _eval_when(when_expr, vars):
			continue
		var copy: Dictionary = step.duplicate(true)
		if copy.has("text"):
			copy["text"] = _replace_placeholders(str(copy["text"]), vars)
		out.append(copy)
	return out


func format_feedback(entry: Dictionary, vars: Dictionary = {}) -> String:
	return _replace_placeholders(str(entry.get("text", "")), vars)


## 按 id 查找当前节点的 fail_branches 项（支持 when 过滤与占位符替换）。
func get_fail_branch(node_id: String, fail_id: String, vars: Dictionary = {}) -> Dictionary:
	var sec: Dictionary = get_section(node_id)
	for fb in sec.get("fail_branches", []):
		if not (fb is Dictionary):
			continue
		if str(fb.get("id", "")) != fail_id:
			continue
		var when_expr: String = str(fb.get("when", ""))
		if not when_expr.is_empty() and not _eval_when(when_expr, vars):
			continue
		var copy: Dictionary = (fb as Dictionary).duplicate(true)
		copy["text"] = _replace_placeholders(str(copy.get("text", "")), vars)
		copy["dialogue"] = copy["text"]
		return copy
	return {}


## 返回经过占位符替换的 pass_feedback 步骤列表。
func get_pass_feedback(node_id: String, vars: Dictionary = {}) -> Array[Dictionary]:
	var sec: Dictionary = get_section(node_id)
	var out: Array[Dictionary] = []
	for pf in sec.get("pass_feedback", []):
		if not (pf is Dictionary):
			continue
		var when_expr: String = str(pf.get("when", ""))
		if not when_expr.is_empty() and not _eval_when(when_expr, vars):
			continue
		var copy: Dictionary = (pf as Dictionary).duplicate(true)
		copy["text"] = _replace_placeholders(str(copy.get("text", "")), vars)
		out.append(copy)
	return out


func _replace_placeholders(text: String, vars: Dictionary) -> String:
	var out: String = text
	var pname: String = str(vars.get("player_name", ""))
	if not pname.is_empty():
		out = out.replace("{player_name}", pname)
	else:
		out = out.replace("{player_name}", "搭档")
	for k in vars.keys():
		var ks: String = str(k)
		if ks == "player_name":
			continue
		out = out.replace("{%s}" % ks, str(vars[k]))
	return out


func _eval_when(expr: String, vars: Dictionary) -> bool:
	var cleaned: String = expr.strip_edges()
	if cleaned.is_empty():
		return true
	if cleaned.contains("=="):
		var parts: PackedStringArray = cleaned.split("==", false, 1)
		var lhs: String = parts[0].strip_edges()
		var rhs: String = parts[1].strip_edges().trim_prefix("'").trim_suffix("'").trim_prefix("\"").trim_suffix("\"")
		return str(vars.get(lhs, "")) == rhs
	if cleaned.contains("!="):
		var parts: PackedStringArray = cleaned.split("!=", false, 1)
		var lhs: String = parts[0].strip_edges()
		var rhs: String = parts[1].strip_edges().trim_prefix("'").trim_suffix("'").trim_prefix("\"").trim_suffix("\"")
		return str(vars.get(lhs, "")) != rhs
	return true


## 根据 DAG 节点锚点字典动态生成节点的展示文案（标题、副标题、文件、关键字、条件、台词、表情、初始代码预览）。
func resolve_node_content(node_meta: Dictionary) -> Dictionary:
	var nid: String = str(node_meta.get("id", ""))
	var sec_key: String = str(node_meta.get("section_key", ""))
	var role: String = str(node_meta.get("role", "main"))

	var out: Dictionary = {
		"title": nid,
		"subtitle": "",
		"mio_file": "",
		"code_file": "",
		"keywords": "",
		"condition": "",
		"tag": "",
		"dialogue": "",
		"expression": "",
		"portrait": "",
		"code_preview": "",
	}

	if sec_key.is_empty():
		return out

	var sec: Dictionary = get_section(sec_key)
	if sec.is_empty():
		return out

	var cf: String = str(sec.get("code_file", sec.get("mio_file", "")))
	out["mio_file"] = cf
	out["code_file"] = cf
	out["keywords"] = str(sec.get("keywords_hint", ""))
	var code_lines: Array = sec.get("initial_code", [])
	if not code_lines.is_empty():
		out["code_preview"] = "\n".join(PackedStringArray(code_lines))

	match role:
		"shot":
			var shot_id: String = str(node_meta.get("shot_id", ""))
			out["title"] = str(sec.get("title", nid))
			var shots: Dictionary = sec.get("shots", {})
			var s_lines: Array = shots.get(shot_id, [])
			if not s_lines.is_empty():
				var picked: Dictionary = s_lines[s_lines.size() - 1]
				out["dialogue"] = str(picked.get("text", ""))
				out["expression"] = str(picked.get("expression", ""))
				out["portrait"] = str(picked.get("portrait", ""))
			out["subtitle"] = "镜头 %s" % shot_id if not shot_id.is_empty() else str(sec.get("header", ""))
			if shot_id == "3":
				out["condition"] = "开场二选一入口"
			elif shot_id == "4":
				out["title"] = "唤出空白终端"
				out["subtitle"] = "mio_cursor_arrow 敲字框选"
				out["condition"] = "由任一分支汇合"

		"option_branch":
			var opt_idx: int = int(node_meta.get("option_index", 1))
			var options: Array = sec.get("options", [])
			for opt in options:
				if int(opt.get("index", -1)) == opt_idx:
					var opt_label: String = str(opt.get("label", opt.get("text", nid)))
					out["title"] = "「%s」" % opt_label
					out["tag"] = str(opt.get("state", ""))
					out["condition"] = str(opt.get("state", ""))
					out["subtitle"] = str(opt.get("state", ""))
					break
			var br_key: String = str(node_meta.get("branch_key", "branch_%d" % opt_idx))
			var branches: Dictionary = sec.get("branches", {})
			if branches.has(br_key):
				var br_lines: Array = branches[br_key].get("lines", [])
				if not br_lines.is_empty():
					var pick_idx: int = mini(1, br_lines.size() - 1)
					out["dialogue"] = str(br_lines[pick_idx].get("text", ""))
					out["expression"] = str(br_lines[pick_idx].get("expression", ""))
					out["portrait"] = str(br_lines[pick_idx].get("portrait", ""))

		"main":
			out["title"] = str(sec.get("title", nid))
			var kw: String = str(sec.get("keywords_hint", ""))
			out["subtitle"] = kw if not kw.is_empty() else str(sec.get("goal", ""))
			out["condition"] = str(sec.get("c_mapping", sec.get("goal", "")))
			var m_lines: Array = sec.get("main_lines", [])
			if not m_lines.is_empty():
				out["dialogue"] = str(m_lines[0].get("text", ""))
				out["expression"] = str(m_lines[0].get("expression", ""))
				out["portrait"] = str(m_lines[0].get("portrait", ""))

		"help_self":
			var help_d: Dictionary = sec.get("help", {})
			var lbl: String = str(help_d.get("self_label", ""))
			out["title"] = lbl if not lbl.is_empty() else nid
			out["tag"] = "self"
			out["subtitle"] = "hint_level = 0"
			out["condition"] = "未使用求救提示"
			out["dialogue"] = str(help_d.get("self_dialogue", ""))
			out["expression"] = str(help_d.get("self_expression", ""))
			out["portrait"] = str(help_d.get("self_portrait", ""))

		"help_levels":
			var help_d: Dictionary = sec.get("help", {})
			var lbl: String = str(help_d.get("help_label", ""))
			out["title"] = lbl if not lbl.is_empty() else nid
			var lvs: Dictionary = help_d.get("levels", {})
			var lv_tags: Array[String] = []
			for lv_k in ["lv1", "lv2", "lv3"]:
				if lvs.has(lv_k):
					lv_tags.append("Lv%d" % int(lvs[lv_k].get("level", 0)))
			var tag_str: String = " → ".join(PackedStringArray(lv_tags))
			out["tag"] = tag_str
			out["subtitle"] = tag_str
			var cond_parts: Array[String] = []
			for lv_k in ["lv1", "lv2", "lv3"]:
				if lvs.has(lv_k):
					cond_parts.append("Lv%d %s" % [int(lvs[lv_k].get("level", 0)), str(lvs[lv_k].get("name", ""))])
			out["condition"] = " → ".join(PackedStringArray(cond_parts))
			if lvs.has("lv3"):
				out["dialogue"] = str(lvs["lv3"].get("dialogue", ""))
				out["expression"] = str(lvs["lv3"].get("expression", ""))
				out["portrait"] = str(lvs["lv3"].get("portrait", ""))
			elif lvs.has("lv1"):
				out["dialogue"] = str(lvs["lv1"].get("dialogue", ""))
				out["expression"] = str(lvs["lv1"].get("expression", ""))
				out["portrait"] = str(lvs["lv1"].get("portrait", ""))

		"end":
			out["title"] = str(sec.get("title", nid))
			var end_expr: String = ""
			var m_lines: Array = sec.get("main_lines", [])
			if not m_lines.is_empty():
				out["dialogue"] = str(m_lines[0].get("text", ""))
				end_expr = str(m_lines[0].get("expression", ""))
				out["expression"] = end_expr
				out["portrait"] = str(m_lines[0].get("portrait", ""))
			out["tag"] = end_expr
			out["subtitle"] = end_expr
			var ep_label: String = str(sec.get("episode", "EP00"))
			out["condition"] = "%s-1 ~ %s-4" % [ep_label, ep_label]

		"locked":
			out["title"] = str(node_meta.get("title", "Chapter 02"))
			var next_ch: String = str(sec.get("next_chapter", ""))
			out["subtitle"] = next_ch if not next_ch.is_empty() else "LOCKED"
			out["dialogue"] = next_ch
			var req_ep: String = str(node_meta.get("requires_ep", "EP01"))
			out["condition"] = "LOCKED · 需先完成 %s" % req_ep
			out["tag"] = "LOCKED"

	return out
