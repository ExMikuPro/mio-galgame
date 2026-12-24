class_name EP00DagData
extends RefCounted
## EP00 横向 CI 进度树（DAG）的纯拓扑与布局定义。
## 注意：本文件不存储任何角色台词、旁白、分支选项文案或初始代码；
## 所有展示文案均由 `EP00ScriptParser` 在运行时从 `res://data/ep00_story.json` 动态解析。
## 【导出提醒】请在 `export_presets.cfg` 的 `include_filter` 中包含 `*.json`。

enum NodeStatus {
	PASSED,
	ACTIVE,
	UNVISITED,
	LOCKED,
}

const CANVAS_WIDTH: float = 3140.0
const CANVAS_HEIGHT: float = 528.0

const MAIN_W: float = 192.0
const MAIN_H: float = 96.0
const BRANCH_W: float = 192.0
const BRANCH_H: float = 78.0

const MAIN_Y: float = 236.0
const BRANCH_TOP_Y: float = 108.0
const BRANCH_BOT_Y: float = 384.0

const GROUPS: Array[Dictionary] = [
	{"id": "ep00_0", "section_key": "ep00_0", "x": 40.0, "width": 664.0},
	{"id": "ep00_1", "section_key": "ep00_1", "x": 748.0, "width": 428.0},
	{"id": "ep00_2", "section_key": "ep00_2", "x": 1220.0, "width": 428.0},
	{"id": "ep00_3", "section_key": "ep00_3", "x": 1692.0, "width": 428.0},
	{"id": "ep00_4", "section_key": "ep00_4", "x": 2164.0, "width": 428.0},
	{"id": "ep00_end", "section_key": "ep00_end", "x": 2636.0, "width": 428.0},
]

const STATUS_META: Dictionary = {
	NodeStatus.PASSED: {"label": "PASSED", "glyph": "✓"},
	NodeStatus.ACTIVE: {"label": "ACTIVE", "glyph": "●"},
	NodeStatus.UNVISITED: {"label": "UNVISITED", "glyph": "○"},
	NodeStatus.LOCKED: {"label": "LOCKED", "glyph": "■"},
}

## 节点表：仅保留稳定 ID、短编号、拓扑位置、分支标记与剧本锚点键。
const NODES: Array[Dictionary] = [
	# EP00-0
	{
		"id": "ep00_0_intro",
		"short_code": "00-0",
		"group": "ep00_0",
		"section_key": "ep00_0",
		"role": "shot",
		"shot_id": "3",
		"kind": "main",
		"is_branch": false,
		"pos": Vector2(40.0, MAIN_Y),
		"size": Vector2(MAIN_W, MAIN_H),
	},
	{
		"id": "ep00_0_fresh",
		"short_code": "BR-0A",
		"group": "ep00_0",
		"section_key": "ep00_0",
		"role": "option_branch",
		"option_index": 1,
		"branch_key": "branch_1",
		"kind": "branch",
		"is_branch": true,
		"pos": Vector2(276.0, BRANCH_TOP_Y),
		"size": Vector2(BRANCH_W, BRANCH_H),
	},
	{
		"id": "ep00_0_cfamiliar",
		"short_code": "BR-0B",
		"group": "ep00_0",
		"section_key": "ep00_0",
		"role": "option_branch",
		"option_index": 2,
		"branch_key": "branch_2",
		"kind": "branch",
		"is_branch": true,
		"pos": Vector2(276.0, BRANCH_BOT_Y),
		"size": Vector2(BRANCH_W, BRANCH_H),
	},
	{
		"id": "ep00_0_terminal",
		"short_code": "00-T",
		"group": "ep00_0",
		"section_key": "ep00_0",
		"role": "shot",
		"shot_id": "4",
		"kind": "main",
		"is_branch": false,
		"pos": Vector2(512.0, MAIN_Y),
		"size": Vector2(MAIN_W, MAIN_H),
	},

	# EP00-1
	{
		"id": "ep00_1_main",
		"short_code": "00-1",
		"group": "ep00_1",
		"section_key": "ep00_1",
		"role": "main",
		"kind": "main",
		"is_branch": false,
		"pos": Vector2(748.0, MAIN_Y),
		"size": Vector2(MAIN_W, MAIN_H),
	},
	{
		"id": "ep00_1_self",
		"short_code": "BR-1A",
		"group": "ep00_1",
		"section_key": "ep00_1",
		"role": "help_self",
		"kind": "branch",
		"is_branch": true,
		"pos": Vector2(984.0, BRANCH_TOP_Y),
		"size": Vector2(BRANCH_W, BRANCH_H),
	},
	{
		"id": "ep00_1_help",
		"short_code": "BR-1B",
		"group": "ep00_1",
		"section_key": "ep00_1",
		"role": "help_levels",
		"kind": "branch",
		"is_branch": true,
		"pos": Vector2(984.0, BRANCH_BOT_Y),
		"size": Vector2(BRANCH_W, BRANCH_H),
	},

	# EP00-2
	{
		"id": "ep00_2_main",
		"short_code": "00-2",
		"group": "ep00_2",
		"section_key": "ep00_2",
		"role": "main",
		"kind": "main",
		"is_branch": false,
		"pos": Vector2(1220.0, MAIN_Y),
		"size": Vector2(MAIN_W, MAIN_H),
	},
	{
		"id": "ep00_2_self",
		"short_code": "BR-2A",
		"group": "ep00_2",
		"section_key": "ep00_2",
		"role": "help_self",
		"kind": "branch",
		"is_branch": true,
		"pos": Vector2(1456.0, BRANCH_TOP_Y),
		"size": Vector2(BRANCH_W, BRANCH_H),
	},
	{
		"id": "ep00_2_help",
		"short_code": "BR-2B",
		"group": "ep00_2",
		"section_key": "ep00_2",
		"role": "help_levels",
		"kind": "branch",
		"is_branch": true,
		"pos": Vector2(1456.0, BRANCH_BOT_Y),
		"size": Vector2(BRANCH_W, BRANCH_H),
	},

	# EP00-3
	{
		"id": "ep00_3_main",
		"short_code": "00-3",
		"group": "ep00_3",
		"section_key": "ep00_3",
		"role": "main",
		"kind": "main",
		"is_branch": false,
		"pos": Vector2(1692.0, MAIN_Y),
		"size": Vector2(MAIN_W, MAIN_H),
	},
	{
		"id": "ep00_3_self",
		"short_code": "BR-3A",
		"group": "ep00_3",
		"section_key": "ep00_3",
		"role": "help_self",
		"kind": "branch",
		"is_branch": true,
		"pos": Vector2(1928.0, BRANCH_TOP_Y),
		"size": Vector2(BRANCH_W, BRANCH_H),
	},
	{
		"id": "ep00_3_help",
		"short_code": "BR-3B",
		"group": "ep00_3",
		"section_key": "ep00_3",
		"role": "help_levels",
		"kind": "branch",
		"is_branch": true,
		"pos": Vector2(1928.0, BRANCH_BOT_Y),
		"size": Vector2(BRANCH_W, BRANCH_H),
	},

	# EP00-4
	{
		"id": "ep00_4_main",
		"short_code": "00-4",
		"group": "ep00_4",
		"section_key": "ep00_4",
		"role": "main",
		"kind": "main",
		"is_branch": false,
		"pos": Vector2(2164.0, MAIN_Y),
		"size": Vector2(MAIN_W, MAIN_H),
	},
	{
		"id": "ep00_4_self",
		"short_code": "BR-4A",
		"group": "ep00_4",
		"section_key": "ep00_4",
		"role": "help_self",
		"kind": "branch",
		"is_branch": true,
		"pos": Vector2(2400.0, BRANCH_TOP_Y),
		"size": Vector2(BRANCH_W, BRANCH_H),
	},
	{
		"id": "ep00_4_help",
		"short_code": "BR-4B",
		"group": "ep00_4",
		"section_key": "ep00_4",
		"role": "help_levels",
		"kind": "branch",
		"is_branch": true,
		"pos": Vector2(2400.0, BRANCH_BOT_Y),
		"size": Vector2(BRANCH_W, BRANCH_H),
	},

	# EP00-END & CH01
	{
		"id": "ep00_end",
		"short_code": "END",
		"group": "ep00_end",
		"section_key": "ep00_end",
		"role": "end",
		"kind": "end",
		"is_branch": false,
		"pos": Vector2(2636.0, MAIN_Y),
		"size": Vector2(MAIN_W, MAIN_H),
	},
	{
		"id": "ch01_locked",
		"short_code": "CH01",
		"group": "ep00_end",
		"section_key": "ep00_end",
		"role": "locked",
		"kind": "locked",
		"is_branch": false,
		"pos": Vector2(2872.0, MAIN_Y),
		"size": Vector2(MAIN_W, MAIN_H),
	},
]

const EDGES: Array[Dictionary] = [
	# EP00-0 fork & merge
	{"from": "ep00_0_intro", "to": "ep00_0_fresh", "style": "solid", "label": "opt_1"},
	{"from": "ep00_0_intro", "to": "ep00_0_cfamiliar", "style": "solid", "label": "opt_2"},
	{"from": "ep00_0_fresh", "to": "ep00_0_terminal", "style": "solid", "label": ""},
	{"from": "ep00_0_cfamiliar", "to": "ep00_0_terminal", "style": "solid", "label": ""},
	{"from": "ep00_0_terminal", "to": "ep00_1_main", "style": "solid", "label": ""},

	# EP00-1 fork & merge
	{"from": "ep00_1_main", "to": "ep00_1_self", "style": "solid", "label": "self"},
	{"from": "ep00_1_main", "to": "ep00_1_help", "style": "dashed", "label": "Lv1-3"},
	{"from": "ep00_1_self", "to": "ep00_2_main", "style": "solid", "label": ""},
	{"from": "ep00_1_help", "to": "ep00_2_main", "style": "dashed", "label": ""},

	# EP00-2 fork & merge
	{"from": "ep00_2_main", "to": "ep00_2_self", "style": "solid", "label": "self"},
	{"from": "ep00_2_main", "to": "ep00_2_help", "style": "dashed", "label": "Lv1-3"},
	{"from": "ep00_2_self", "to": "ep00_3_main", "style": "solid", "label": ""},
	{"from": "ep00_2_help", "to": "ep00_3_main", "style": "dashed", "label": ""},

	# EP00-3 fork & merge
	{"from": "ep00_3_main", "to": "ep00_3_self", "style": "solid", "label": "self"},
	{"from": "ep00_3_main", "to": "ep00_3_help", "style": "dashed", "label": "Lv1-3"},
	{"from": "ep00_3_self", "to": "ep00_4_main", "style": "solid", "label": ""},
	{"from": "ep00_3_help", "to": "ep00_4_main", "style": "dashed", "label": ""},

	# EP00-4 fork & merge
	{"from": "ep00_4_main", "to": "ep00_4_self", "style": "solid", "label": "self"},
	{"from": "ep00_4_main", "to": "ep00_4_help", "style": "dashed", "label": "Lv1-3"},
	{"from": "ep00_4_self", "to": "ep00_end", "style": "solid", "label": ""},
	{"from": "ep00_4_help", "to": "ep00_end", "style": "dashed", "label": ""},

	# EP00-END -> Chapter 01 locked
	{"from": "ep00_end", "to": "ch01_locked", "style": "dashed", "label": "LOCKED"},
]


static func get_default_demo_state() -> Dictionary:
	return {
		"selected_id": "ep00_2_main",
		"statuses": {
			"ep00_0_intro": NodeStatus.PASSED,
			"ep00_0_fresh": NodeStatus.UNVISITED,
			"ep00_0_cfamiliar": NodeStatus.PASSED,
			"ep00_0_terminal": NodeStatus.PASSED,
			"ep00_1_main": NodeStatus.PASSED,
			"ep00_1_self": NodeStatus.PASSED,
			"ep00_1_help": NodeStatus.UNVISITED,
			"ep00_2_main": NodeStatus.ACTIVE,
			"ep00_2_self": NodeStatus.UNVISITED,
			"ep00_2_help": NodeStatus.UNVISITED,
			"ep00_3_main": NodeStatus.UNVISITED,
			"ep00_3_self": NodeStatus.UNVISITED,
			"ep00_3_help": NodeStatus.UNVISITED,
			"ep00_4_main": NodeStatus.UNVISITED,
			"ep00_4_self": NodeStatus.UNVISITED,
			"ep00_4_help": NodeStatus.UNVISITED,
			"ep00_end": NodeStatus.UNVISITED,
			"ch01_locked": NodeStatus.LOCKED,
		},
	}


## 将 SaveManager 读取到的真实存档映射为 DAG 节点状态字典。
## 存档字段：current_node_id, player_bg, visited_nodes, passed_nodes。
static func build_state_from_save(save_data: Dictionary) -> Dictionary:
	var statuses: Dictionary = {}
	for n in NODES:
		var nid: String = n["id"]
		statuses[nid] = NodeStatus.LOCKED if n["kind"] == "locked" else NodeStatus.UNVISITED

	if save_data.is_empty():
		statuses["ep00_0_intro"] = NodeStatus.ACTIVE
		return {"selected_id": "ep00_0_intro", "statuses": statuses}

	var current_sec: String = str(save_data.get("current_node_id", "ep00_0"))
	var player_bg: String = str(save_data.get("player_bg", ""))
	var visited_arr: Array = save_data.get("visited_nodes", [])
	var passed_arr: Array = save_data.get("passed_nodes", [])

	var visited_set: Dictionary = {}
	for v in visited_arr:
		visited_set[str(v)] = true
	var passed_set: Dictionary = {}
	for p in passed_arr:
		passed_set[str(p)] = true

	# EP00-0
	if passed_set.has("ep00_0"):
		statuses["ep00_0_intro"] = NodeStatus.PASSED
		statuses["ep00_0_terminal"] = NodeStatus.PASSED
		if player_bg == "c_familiar":
			statuses["ep00_0_cfamiliar"] = NodeStatus.PASSED
		elif player_bg == "fresh":
			statuses["ep00_0_fresh"] = NodeStatus.PASSED
	elif current_sec == "ep00_0" or visited_set.has("ep00_0"):
		statuses["ep00_0_intro"] = NodeStatus.ACTIVE
		if player_bg == "c_familiar":
			statuses["ep00_0_cfamiliar"] = NodeStatus.PASSED
			statuses["ep00_0_terminal"] = NodeStatus.ACTIVE
		elif player_bg == "fresh":
			statuses["ep00_0_fresh"] = NodeStatus.PASSED
			statuses["ep00_0_terminal"] = NodeStatus.ACTIVE

	# EP00-1 ~ EP00-4
	var selected_id: String = "ep00_0_intro"
	for sec_id in ["ep00_1", "ep00_2", "ep00_3", "ep00_4"]:
		var main_id: String = "%s_main" % sec_id
		var self_id: String = "%s_self" % sec_id
		if passed_set.has(sec_id):
			statuses[main_id] = NodeStatus.PASSED
			statuses[self_id] = NodeStatus.PASSED
		elif current_sec == sec_id:
			statuses[main_id] = NodeStatus.ACTIVE
			selected_id = main_id
		elif visited_set.has(sec_id):
			statuses[main_id] = NodeStatus.ACTIVE

	# EP00-END
	if passed_set.has("ep00_end"):
		statuses["ep00_end"] = NodeStatus.PASSED
		statuses["ch01_locked"] = NodeStatus.LOCKED
		selected_id = "ep00_end"
	elif current_sec == "ep00_end" or visited_set.has("ep00_end"):
		statuses["ep00_end"] = NodeStatus.ACTIVE
		selected_id = "ep00_end"
	elif current_sec == "ep00_0":
		selected_id = "ep00_0_terminal" if (player_bg == "fresh" or player_bg == "c_familiar") else "ep00_0_intro"

	return {"selected_id": selected_id, "statuses": statuses}


static func get_node_map() -> Dictionary:
	var m: Dictionary = {}
	for n in NODES:
		m[n["id"]] = n
	return m


## 直接从 JSON 剧本解析器读取指定 DAG 节点的标题、选项文案、台词预览、关键字与 .mio 文件名。
static func resolve_node_from_story(node_id: String, parser: EP00ScriptParser = null) -> Dictionary:
	var p: EP00ScriptParser = parser if parser != null else EP00ScriptParser.load_default()
	var nm: Dictionary = get_node_map()
	if not nm.has(node_id):
		push_warning("[EP00DagData] Unknown DAG node id: %s" % node_id)
		return {}
	return p.resolve_node_content(nm[node_id])


static func get_upstream_nodes(start_id: String) -> Dictionary:
	var visited: Dictionary = {}
	var stack: Array[String] = [start_id]
	while not stack.is_empty():
		var cur: String = stack.pop_back()
		for e in EDGES:
			if e["to"] == cur:
				var src: String = e["from"]
				if not visited.has(src):
					visited[src] = true
					stack.append(src)
	return visited


static func get_downstream_nodes(start_id: String) -> Dictionary:
	var visited: Dictionary = {}
	var stack: Array[String] = [start_id]
	while not stack.is_empty():
		var cur: String = stack.pop_back()
		for e in EDGES:
			if e["from"] == cur:
				var dst: String = e["to"]
				if not visited.has(dst):
					visited[dst] = true
					stack.append(dst)
	return visited


static func compute_stats(statuses: Dictionary) -> Dictionary:
	var main_total: int = 0
	var main_passed: int = 0
	var branch_total: int = 0
	var branch_passed: int = 0
	var active_count: int = 0
	var locked_count: int = 0

	for n in NODES:
		var nid: String = n["id"]
		var st: int = int(statuses.get(nid, NodeStatus.UNVISITED))
		if n["is_branch"]:
			branch_total += 1
			if st == NodeStatus.PASSED:
				branch_passed += 1
		else:
			if n["kind"] != "locked":
				main_total += 1
				if st == NodeStatus.PASSED:
					main_passed += 1
		if st == NodeStatus.ACTIVE:
			active_count += 1
		elif st == NodeStatus.LOCKED:
			locked_count += 1

	return {
		"main_passed": main_passed,
		"main_total": main_total,
		"branch_passed": branch_passed,
		"branch_total": branch_total,
		"active": active_count,
		"locked": locked_count,
	}
