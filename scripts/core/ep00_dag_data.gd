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

const CANVAS_WIDTH: float = 9508.0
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
	{"id": "ep00_end", "section_key": "ep00_end", "x": 2636.0, "width": 192.0},
	{"id": "ep01_1", "section_key": "ep01_1", "x": 2872.0, "width": 428.0},
	{"id": "ep01_2", "section_key": "ep01_2", "x": 3344.0, "width": 428.0},
	{"id": "ep01_3", "section_key": "ep01_3", "x": 3816.0, "width": 428.0},
	{"id": "ep01_4", "section_key": "ep01_4", "x": 4288.0, "width": 428.0},
	{"id": "ep01_end", "section_key": "ep01_end", "x": 4760.0, "width": 192.0},
	{"id": "ep02_1", "section_key": "ep02_1", "x": 4996.0, "width": 428.0},
	{"id": "ep02_2", "section_key": "ep02_2", "x": 5468.0, "width": 428.0},
	{"id": "ep02_3", "section_key": "ep02_3", "x": 5940.0, "width": 428.0},
	{"id": "ep02_4", "section_key": "ep02_4", "x": 6412.0, "width": 428.0},
	{"id": "ep02_end", "section_key": "ep02_end", "x": 6884.0, "width": 192.0},
	{"id": "ep03_1", "section_key": "ep03_1", "x": 7120.0, "width": 428.0},
	{"id": "ep03_2", "section_key": "ep03_2", "x": 7592.0, "width": 428.0},
	{"id": "ep03_3", "section_key": "ep03_3", "x": 8064.0, "width": 428.0},
	{"id": "ep03_4", "section_key": "ep03_4", "x": 8536.0, "width": 428.0},
	{"id": "ep03_end", "section_key": "ep03_end", "x": 9008.0, "width": 428.0},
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

	# EP00-END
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

	# EP01-1
	{
		"id": "ep01_1_main",
		"short_code": "01-1",
		"group": "ep01_1",
		"section_key": "ep01_1",
		"role": "main",
		"kind": "main",
		"is_branch": false,
		"pos": Vector2(2872.0, MAIN_Y),
		"size": Vector2(MAIN_W, MAIN_H),
	},
	{
		"id": "ep01_1_self",
		"short_code": "BR-11A",
		"group": "ep01_1",
		"section_key": "ep01_1",
		"role": "help_self",
		"kind": "branch",
		"is_branch": true,
		"pos": Vector2(3108.0, BRANCH_TOP_Y),
		"size": Vector2(BRANCH_W, BRANCH_H),
	},
	{
		"id": "ep01_1_help",
		"short_code": "BR-11B",
		"group": "ep01_1",
		"section_key": "ep01_1",
		"role": "help_levels",
		"kind": "branch",
		"is_branch": true,
		"pos": Vector2(3108.0, BRANCH_BOT_Y),
		"size": Vector2(BRANCH_W, BRANCH_H),
	},

	# EP01-2
	{
		"id": "ep01_2_main",
		"short_code": "01-2",
		"group": "ep01_2",
		"section_key": "ep01_2",
		"role": "main",
		"kind": "main",
		"is_branch": false,
		"pos": Vector2(3344.0, MAIN_Y),
		"size": Vector2(MAIN_W, MAIN_H),
	},
	{
		"id": "ep01_2_self",
		"short_code": "BR-12A",
		"group": "ep01_2",
		"section_key": "ep01_2",
		"role": "help_self",
		"kind": "branch",
		"is_branch": true,
		"pos": Vector2(3580.0, BRANCH_TOP_Y),
		"size": Vector2(BRANCH_W, BRANCH_H),
	},
	{
		"id": "ep01_2_help",
		"short_code": "BR-12B",
		"group": "ep01_2",
		"section_key": "ep01_2",
		"role": "help_levels",
		"kind": "branch",
		"is_branch": true,
		"pos": Vector2(3580.0, BRANCH_BOT_Y),
		"size": Vector2(BRANCH_W, BRANCH_H),
	},

	# EP01-3
	{
		"id": "ep01_3_main",
		"short_code": "01-3",
		"group": "ep01_3",
		"section_key": "ep01_3",
		"role": "main",
		"kind": "main",
		"is_branch": false,
		"pos": Vector2(3816.0, MAIN_Y),
		"size": Vector2(MAIN_W, MAIN_H),
	},
	{
		"id": "ep01_3_self",
		"short_code": "BR-13A",
		"group": "ep01_3",
		"section_key": "ep01_3",
		"role": "help_self",
		"kind": "branch",
		"is_branch": true,
		"pos": Vector2(4052.0, BRANCH_TOP_Y),
		"size": Vector2(BRANCH_W, BRANCH_H),
	},
	{
		"id": "ep01_3_help",
		"short_code": "BR-13B",
		"group": "ep01_3",
		"section_key": "ep01_3",
		"role": "help_levels",
		"kind": "branch",
		"is_branch": true,
		"pos": Vector2(4052.0, BRANCH_BOT_Y),
		"size": Vector2(BRANCH_W, BRANCH_H),
	},

	# EP01-4
	{
		"id": "ep01_4_main",
		"short_code": "01-4",
		"group": "ep01_4",
		"section_key": "ep01_4",
		"role": "main",
		"kind": "main",
		"is_branch": false,
		"pos": Vector2(4288.0, MAIN_Y),
		"size": Vector2(MAIN_W, MAIN_H),
	},
	{
		"id": "ep01_4_self",
		"short_code": "BR-14A",
		"group": "ep01_4",
		"section_key": "ep01_4",
		"role": "help_self",
		"kind": "branch",
		"is_branch": true,
		"pos": Vector2(4524.0, BRANCH_TOP_Y),
		"size": Vector2(BRANCH_W, BRANCH_H),
	},
	{
		"id": "ep01_4_help",
		"short_code": "BR-14B",
		"group": "ep01_4",
		"section_key": "ep01_4",
		"role": "help_levels",
		"kind": "branch",
		"is_branch": true,
		"pos": Vector2(4524.0, BRANCH_BOT_Y),
		"size": Vector2(BRANCH_W, BRANCH_H),
	},

	# EP01-END
	{
		"id": "ep01_end",
		"short_code": "END1",
		"group": "ep01_end",
		"section_key": "ep01_end",
		"role": "end",
		"kind": "end",
		"is_branch": false,
		"pos": Vector2(4760.0, MAIN_Y),
		"size": Vector2(MAIN_W, MAIN_H),
	},

	# EP02-1
	{
		"id": "ep02_1_main",
		"short_code": "02-1",
		"group": "ep02_1",
		"section_key": "ep02_1",
		"role": "main",
		"kind": "main",
		"is_branch": false,
		"pos": Vector2(4996.0, MAIN_Y),
		"size": Vector2(MAIN_W, MAIN_H),
	},
	{
		"id": "ep02_1_self",
		"short_code": "BR-21A",
		"group": "ep02_1",
		"section_key": "ep02_1",
		"role": "help_self",
		"kind": "branch",
		"is_branch": true,
		"pos": Vector2(5232.0, BRANCH_TOP_Y),
		"size": Vector2(BRANCH_W, BRANCH_H),
	},
	{
		"id": "ep02_1_help",
		"short_code": "BR-21B",
		"group": "ep02_1",
		"section_key": "ep02_1",
		"role": "help_levels",
		"kind": "branch",
		"is_branch": true,
		"pos": Vector2(5232.0, BRANCH_BOT_Y),
		"size": Vector2(BRANCH_W, BRANCH_H),
	},

	# EP02-2
	{
		"id": "ep02_2_main",
		"short_code": "02-2",
		"group": "ep02_2",
		"section_key": "ep02_2",
		"role": "main",
		"kind": "main",
		"is_branch": false,
		"pos": Vector2(5468.0, MAIN_Y),
		"size": Vector2(MAIN_W, MAIN_H),
	},
	{
		"id": "ep02_2_self",
		"short_code": "BR-22A",
		"group": "ep02_2",
		"section_key": "ep02_2",
		"role": "help_self",
		"kind": "branch",
		"is_branch": true,
		"pos": Vector2(5704.0, BRANCH_TOP_Y),
		"size": Vector2(BRANCH_W, BRANCH_H),
	},
	{
		"id": "ep02_2_help",
		"short_code": "BR-22B",
		"group": "ep02_2",
		"section_key": "ep02_2",
		"role": "help_levels",
		"kind": "branch",
		"is_branch": true,
		"pos": Vector2(5704.0, BRANCH_BOT_Y),
		"size": Vector2(BRANCH_W, BRANCH_H),
	},

	# EP02-3
	{
		"id": "ep02_3_main",
		"short_code": "02-3",
		"group": "ep02_3",
		"section_key": "ep02_3",
		"role": "main",
		"kind": "main",
		"is_branch": false,
		"pos": Vector2(5940.0, MAIN_Y),
		"size": Vector2(MAIN_W, MAIN_H),
	},
	{
		"id": "ep02_3_self",
		"short_code": "BR-23A",
		"group": "ep02_3",
		"section_key": "ep02_3",
		"role": "help_self",
		"kind": "branch",
		"is_branch": true,
		"pos": Vector2(6176.0, BRANCH_TOP_Y),
		"size": Vector2(BRANCH_W, BRANCH_H),
	},
	{
		"id": "ep02_3_help",
		"short_code": "BR-23B",
		"group": "ep02_3",
		"section_key": "ep02_3",
		"role": "help_levels",
		"kind": "branch",
		"is_branch": true,
		"pos": Vector2(6176.0, BRANCH_BOT_Y),
		"size": Vector2(BRANCH_W, BRANCH_H),
	},

	# EP02-4
	{
		"id": "ep02_4_main",
		"short_code": "02-4",
		"group": "ep02_4",
		"section_key": "ep02_4",
		"role": "main",
		"kind": "main",
		"is_branch": false,
		"pos": Vector2(6412.0, MAIN_Y),
		"size": Vector2(MAIN_W, MAIN_H),
	},
	{
		"id": "ep02_4_self",
		"short_code": "BR-24A",
		"group": "ep02_4",
		"section_key": "ep02_4",
		"role": "help_self",
		"kind": "branch",
		"is_branch": true,
		"pos": Vector2(6648.0, BRANCH_TOP_Y),
		"size": Vector2(BRANCH_W, BRANCH_H),
	},
	{
		"id": "ep02_4_help",
		"short_code": "BR-24B",
		"group": "ep02_4",
		"section_key": "ep02_4",
		"role": "help_levels",
		"kind": "branch",
		"is_branch": true,
		"pos": Vector2(6648.0, BRANCH_BOT_Y),
		"size": Vector2(BRANCH_W, BRANCH_H),
	},

	# EP02-END
	{
		"id": "ep02_end",
		"short_code": "END2",
		"group": "ep02_end",
		"section_key": "ep02_end",
		"role": "end",
		"kind": "end",
		"is_branch": false,
		"pos": Vector2(6884.0, MAIN_Y),
		"size": Vector2(MAIN_W, MAIN_H),
	},

	# EP03-1
	{
		"id": "ep03_1_main",
		"short_code": "03-1",
		"group": "ep03_1",
		"section_key": "ep03_1",
		"role": "main",
		"kind": "main",
		"is_branch": false,
		"pos": Vector2(7120.0, MAIN_Y),
		"size": Vector2(MAIN_W, MAIN_H),
	},
	{
		"id": "ep03_1_self",
		"short_code": "BR-31A",
		"group": "ep03_1",
		"section_key": "ep03_1",
		"role": "help_self",
		"kind": "branch",
		"is_branch": true,
		"pos": Vector2(7356.0, BRANCH_TOP_Y),
		"size": Vector2(BRANCH_W, BRANCH_H),
	},
	{
		"id": "ep03_1_help",
		"short_code": "BR-31B",
		"group": "ep03_1",
		"section_key": "ep03_1",
		"role": "help_levels",
		"kind": "branch",
		"is_branch": true,
		"pos": Vector2(7356.0, BRANCH_BOT_Y),
		"size": Vector2(BRANCH_W, BRANCH_H),
	},

	# EP03-2
	{
		"id": "ep03_2_main",
		"short_code": "03-2",
		"group": "ep03_2",
		"section_key": "ep03_2",
		"role": "main",
		"kind": "main",
		"is_branch": false,
		"pos": Vector2(7592.0, MAIN_Y),
		"size": Vector2(MAIN_W, MAIN_H),
	},
	{
		"id": "ep03_2_self",
		"short_code": "BR-32A",
		"group": "ep03_2",
		"section_key": "ep03_2",
		"role": "help_self",
		"kind": "branch",
		"is_branch": true,
		"pos": Vector2(7828.0, BRANCH_TOP_Y),
		"size": Vector2(BRANCH_W, BRANCH_H),
	},
	{
		"id": "ep03_2_help",
		"short_code": "BR-32B",
		"group": "ep03_2",
		"section_key": "ep03_2",
		"role": "help_levels",
		"kind": "branch",
		"is_branch": true,
		"pos": Vector2(7828.0, BRANCH_BOT_Y),
		"size": Vector2(BRANCH_W, BRANCH_H),
	},

	# EP03-3
	{
		"id": "ep03_3_main",
		"short_code": "03-3",
		"group": "ep03_3",
		"section_key": "ep03_3",
		"role": "main",
		"kind": "main",
		"is_branch": false,
		"pos": Vector2(8064.0, MAIN_Y),
		"size": Vector2(MAIN_W, MAIN_H),
	},
	{
		"id": "ep03_3_self",
		"short_code": "BR-33A",
		"group": "ep03_3",
		"section_key": "ep03_3",
		"role": "help_self",
		"kind": "branch",
		"is_branch": true,
		"pos": Vector2(8300.0, BRANCH_TOP_Y),
		"size": Vector2(BRANCH_W, BRANCH_H),
	},
	{
		"id": "ep03_3_help",
		"short_code": "BR-33B",
		"group": "ep03_3",
		"section_key": "ep03_3",
		"role": "help_levels",
		"kind": "branch",
		"is_branch": true,
		"pos": Vector2(8300.0, BRANCH_BOT_Y),
		"size": Vector2(BRANCH_W, BRANCH_H),
	},

	# EP03-4
	{
		"id": "ep03_4_main",
		"short_code": "03-4",
		"group": "ep03_4",
		"section_key": "ep03_4",
		"role": "main",
		"kind": "main",
		"is_branch": false,
		"pos": Vector2(8536.0, MAIN_Y),
		"size": Vector2(MAIN_W, MAIN_H),
	},
	{
		"id": "ep03_4_self",
		"short_code": "BR-34A",
		"group": "ep03_4",
		"section_key": "ep03_4",
		"role": "help_self",
		"kind": "branch",
		"is_branch": true,
		"pos": Vector2(8772.0, BRANCH_TOP_Y),
		"size": Vector2(BRANCH_W, BRANCH_H),
	},
	{
		"id": "ep03_4_help",
		"short_code": "BR-34B",
		"group": "ep03_4",
		"section_key": "ep03_4",
		"role": "help_levels",
		"kind": "branch",
		"is_branch": true,
		"pos": Vector2(8772.0, BRANCH_BOT_Y),
		"size": Vector2(BRANCH_W, BRANCH_H),
	},

	# EP03-END & CH04
	{
		"id": "ep03_end",
		"short_code": "END3",
		"group": "ep03_end",
		"section_key": "ep03_end",
		"role": "end",
		"kind": "end",
		"is_branch": false,
		"pos": Vector2(9008.0, MAIN_Y),
		"size": Vector2(MAIN_W, MAIN_H),
	},
	{
		"id": "ch04_locked",
		"short_code": "CH04",
		"title": "Chapter 04",
		"requires_ep": "EP03",
		"group": "ep03_end",
		"section_key": "ep03_end",
		"role": "locked",
		"kind": "locked",
		"is_branch": false,
		"pos": Vector2(9244.0, MAIN_Y),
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

	# EP00-END -> EP01-1
	{"from": "ep00_end", "to": "ep01_1_main", "style": "solid", "label": "EP01"},

	# EP01-1 fork & merge
	{"from": "ep01_1_main", "to": "ep01_1_self", "style": "solid", "label": "self"},
	{"from": "ep01_1_main", "to": "ep01_1_help", "style": "dashed", "label": "Lv1-3"},
	{"from": "ep01_1_self", "to": "ep01_2_main", "style": "solid", "label": ""},
	{"from": "ep01_1_help", "to": "ep01_2_main", "style": "dashed", "label": ""},

	# EP01-2 fork & merge
	{"from": "ep01_2_main", "to": "ep01_2_self", "style": "solid", "label": "self"},
	{"from": "ep01_2_main", "to": "ep01_2_help", "style": "dashed", "label": "Lv1-3"},
	{"from": "ep01_2_self", "to": "ep01_3_main", "style": "solid", "label": ""},
	{"from": "ep01_2_help", "to": "ep01_3_main", "style": "dashed", "label": ""},

	# EP01-3 fork & merge
	{"from": "ep01_3_main", "to": "ep01_3_self", "style": "solid", "label": "self"},
	{"from": "ep01_3_main", "to": "ep01_3_help", "style": "dashed", "label": "Lv1-3"},
	{"from": "ep01_3_self", "to": "ep01_4_main", "style": "solid", "label": ""},
	{"from": "ep01_3_help", "to": "ep01_4_main", "style": "dashed", "label": ""},

	# EP01-4 fork & merge
	{"from": "ep01_4_main", "to": "ep01_4_self", "style": "solid", "label": "self"},
	{"from": "ep01_4_main", "to": "ep01_4_help", "style": "dashed", "label": "Lv1-3"},
	{"from": "ep01_4_self", "to": "ep01_end", "style": "solid", "label": ""},
	{"from": "ep01_4_help", "to": "ep01_end", "style": "dashed", "label": ""},

	# EP01-END -> EP02-1
	{"from": "ep01_end", "to": "ep02_1_main", "style": "solid", "label": "EP02"},

	# EP02-1 fork & merge
	{"from": "ep02_1_main", "to": "ep02_1_self", "style": "solid", "label": "self"},
	{"from": "ep02_1_main", "to": "ep02_1_help", "style": "dashed", "label": "Lv1-3"},
	{"from": "ep02_1_self", "to": "ep02_2_main", "style": "solid", "label": ""},
	{"from": "ep02_1_help", "to": "ep02_2_main", "style": "dashed", "label": ""},

	# EP02-2 fork & merge
	{"from": "ep02_2_main", "to": "ep02_2_self", "style": "solid", "label": "self"},
	{"from": "ep02_2_main", "to": "ep02_2_help", "style": "dashed", "label": "Lv1-3"},
	{"from": "ep02_2_self", "to": "ep02_3_main", "style": "solid", "label": ""},
	{"from": "ep02_2_help", "to": "ep02_3_main", "style": "dashed", "label": ""},

	# EP02-3 fork & merge
	{"from": "ep02_3_main", "to": "ep02_3_self", "style": "solid", "label": "self"},
	{"from": "ep02_3_main", "to": "ep02_3_help", "style": "dashed", "label": "Lv1-3"},
	{"from": "ep02_3_self", "to": "ep02_4_main", "style": "solid", "label": ""},
	{"from": "ep02_3_help", "to": "ep02_4_main", "style": "dashed", "label": ""},

	# EP02-4 fork & merge
	{"from": "ep02_4_main", "to": "ep02_4_self", "style": "solid", "label": "self"},
	{"from": "ep02_4_main", "to": "ep02_4_help", "style": "dashed", "label": "Lv1-3"},
	{"from": "ep02_4_self", "to": "ep02_end", "style": "solid", "label": ""},
	{"from": "ep02_4_help", "to": "ep02_end", "style": "dashed", "label": ""},

	# EP02-END -> EP03-1
	{"from": "ep02_end", "to": "ep03_1_main", "style": "solid", "label": "EP03"},

	# EP03-1 fork & merge
	{"from": "ep03_1_main", "to": "ep03_1_self", "style": "solid", "label": "self"},
	{"from": "ep03_1_main", "to": "ep03_1_help", "style": "dashed", "label": "Lv1-3"},
	{"from": "ep03_1_self", "to": "ep03_2_main", "style": "solid", "label": ""},
	{"from": "ep03_1_help", "to": "ep03_2_main", "style": "dashed", "label": ""},

	# EP03-2 fork & merge
	{"from": "ep03_2_main", "to": "ep03_2_self", "style": "solid", "label": "self"},
	{"from": "ep03_2_main", "to": "ep03_2_help", "style": "dashed", "label": "Lv1-3"},
	{"from": "ep03_2_self", "to": "ep03_3_main", "style": "solid", "label": ""},
	{"from": "ep03_2_help", "to": "ep03_3_main", "style": "dashed", "label": ""},

	# EP03-3 fork & merge
	{"from": "ep03_3_main", "to": "ep03_3_self", "style": "solid", "label": "self"},
	{"from": "ep03_3_main", "to": "ep03_3_help", "style": "dashed", "label": "Lv1-3"},
	{"from": "ep03_3_self", "to": "ep03_4_main", "style": "solid", "label": ""},
	{"from": "ep03_3_help", "to": "ep03_4_main", "style": "dashed", "label": ""},

	# EP03-4 fork & merge
	{"from": "ep03_4_main", "to": "ep03_4_self", "style": "solid", "label": "self"},
	{"from": "ep03_4_main", "to": "ep03_4_help", "style": "dashed", "label": "Lv1-3"},
	{"from": "ep03_4_self", "to": "ep03_end", "style": "solid", "label": ""},
	{"from": "ep03_4_help", "to": "ep03_end", "style": "dashed", "label": ""},

	# EP03-END -> Chapter 04 locked
	{"from": "ep03_end", "to": "ch04_locked", "style": "dashed", "label": "LOCKED"},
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
			"ep01_1_main": NodeStatus.UNVISITED,
			"ep01_1_self": NodeStatus.UNVISITED,
			"ep01_1_help": NodeStatus.UNVISITED,
			"ep01_2_main": NodeStatus.UNVISITED,
			"ep01_2_self": NodeStatus.UNVISITED,
			"ep01_2_help": NodeStatus.UNVISITED,
			"ep01_3_main": NodeStatus.UNVISITED,
			"ep01_3_self": NodeStatus.UNVISITED,
			"ep01_3_help": NodeStatus.UNVISITED,
			"ep01_4_main": NodeStatus.UNVISITED,
			"ep01_4_self": NodeStatus.UNVISITED,
			"ep01_4_help": NodeStatus.UNVISITED,
			"ep01_end": NodeStatus.UNVISITED,
			"ep02_1_main": NodeStatus.UNVISITED,
			"ep02_1_self": NodeStatus.UNVISITED,
			"ep02_1_help": NodeStatus.UNVISITED,
			"ep02_2_main": NodeStatus.UNVISITED,
			"ep02_2_self": NodeStatus.UNVISITED,
			"ep02_2_help": NodeStatus.UNVISITED,
			"ep02_3_main": NodeStatus.UNVISITED,
			"ep02_3_self": NodeStatus.UNVISITED,
			"ep02_3_help": NodeStatus.UNVISITED,
			"ep02_4_main": NodeStatus.UNVISITED,
			"ep02_4_self": NodeStatus.UNVISITED,
			"ep02_4_help": NodeStatus.UNVISITED,
			"ep02_end": NodeStatus.UNVISITED,
			"ep03_1_main": NodeStatus.UNVISITED,
			"ep03_1_self": NodeStatus.UNVISITED,
			"ep03_1_help": NodeStatus.UNVISITED,
			"ep03_2_main": NodeStatus.UNVISITED,
			"ep03_2_self": NodeStatus.UNVISITED,
			"ep03_2_help": NodeStatus.UNVISITED,
			"ep03_3_main": NodeStatus.UNVISITED,
			"ep03_3_self": NodeStatus.UNVISITED,
			"ep03_3_help": NodeStatus.UNVISITED,
			"ep03_4_main": NodeStatus.UNVISITED,
			"ep03_4_self": NodeStatus.UNVISITED,
			"ep03_4_help": NodeStatus.UNVISITED,
			"ep03_end": NodeStatus.UNVISITED,
			"ch04_locked": NodeStatus.LOCKED,
		},
	}


## 将 SaveManager 读取到的真实存档映射为 DAG 节点状态字典。
## 存档字段：current_node_id, player_bg, visited_nodes, passed_nodes, used_help_nodes（可选）。
static func build_state_from_save(save_data: Dictionary) -> Dictionary:
	var statuses: Dictionary = {}
	for n in NODES:
		var nid: String = n["id"]
		statuses[nid] = NodeStatus.LOCKED if n["kind"] == "locked" else NodeStatus.UNVISITED

	if save_data.is_empty():
		statuses["ep00_0_intro"] = NodeStatus.ACTIVE
		var empty_set: Dictionary = {}
		var locked_sections: Array[String] = [
			"ep01_1", "ep01_2", "ep01_3", "ep01_4",
			"ep02_1", "ep02_2", "ep02_3", "ep02_4",
			"ep03_1", "ep03_2", "ep03_3", "ep03_4",
		]
		_apply_episode_section_statuses(statuses, locked_sections, false, "", empty_set, empty_set, "")
		statuses["ep01_end"] = NodeStatus.LOCKED
		statuses["ep02_end"] = NodeStatus.LOCKED
		statuses["ep03_end"] = NodeStatus.LOCKED
		return {"selected_id": "ep00_0_intro", "statuses": statuses}

	var current_sec: String = str(save_data.get("current_node_id", "ep00_0"))
	var player_bg: String = str(save_data.get("player_bg", ""))
	var visited_arr: Array = save_data.get("visited_nodes", [])
	var passed_arr: Array = save_data.get("passed_nodes", [])
	var used_help_arr: Array = save_data.get("used_help_nodes", [])

	var visited_set: Dictionary = {}
	for v in visited_arr:
		visited_set[str(v)] = true
	var passed_set: Dictionary = {}
	for p in passed_arr:
		passed_set[str(p)] = true
	var used_help_set: Dictionary = {}
	for h in used_help_arr:
		used_help_set[str(h)] = true

	var selected_id: String = "ep00_0_intro"

	# EP00-0：一旦选了 player_bg（fresh 或 c_familiar），intro 与对应选项分支标为 PASSED，
	# 只有 ep00_0_terminal 在 current_sec == "ep00_0" 时为 ACTIVE。
	if passed_set.has("ep00_0"):
		statuses["ep00_0_intro"] = NodeStatus.PASSED
		statuses["ep00_0_terminal"] = NodeStatus.PASSED
		if player_bg == "c_familiar":
			statuses["ep00_0_cfamiliar"] = NodeStatus.PASSED
		elif player_bg == "fresh":
			statuses["ep00_0_fresh"] = NodeStatus.PASSED
	elif player_bg == "c_familiar" or player_bg == "fresh":
		statuses["ep00_0_intro"] = NodeStatus.PASSED
		if player_bg == "c_familiar":
			statuses["ep00_0_cfamiliar"] = NodeStatus.PASSED
		else:
			statuses["ep00_0_fresh"] = NodeStatus.PASSED
		if current_sec == "ep00_0":
			statuses["ep00_0_terminal"] = NodeStatus.ACTIVE
			selected_id = "ep00_0_terminal"
	elif current_sec == "ep00_0":
		statuses["ep00_0_intro"] = NodeStatus.ACTIVE
		selected_id = "ep00_0_intro"

	# EP00-1 ~ EP00-4 与 EP00-END
	var ep00_sections: Array[String] = ["ep00_1", "ep00_2", "ep00_3", "ep00_4"]
	selected_id = _apply_episode_section_statuses(statuses, ep00_sections, true, current_sec, passed_set, used_help_set, selected_id)
	selected_id = _apply_episode_end_status(statuses, "ep00_end", true, current_sec, passed_set, selected_id)

	# EP03 ~ EP01 解锁判断（高章解锁时低章一并视为已解锁）
	var ep03_sections: Array[String] = ["ep03_1", "ep03_2", "ep03_3", "ep03_4"]
	var ep02_sections: Array[String] = ["ep02_1", "ep02_2", "ep02_3", "ep02_4"]
	var ep01_sections: Array[String] = ["ep01_1", "ep01_2", "ep01_3", "ep01_4"]

	var ep03_unlocked: bool = _is_episode_unlocked("ep03", "ep02_end", ep03_sections, "ep03_end", current_sec, passed_set, false)
	var ep02_unlocked: bool = _is_episode_unlocked("ep02", "ep01_end", ep02_sections, "ep02_end", current_sec, passed_set, ep03_unlocked)
	var ep01_unlocked: bool = _is_episode_unlocked("ep01", "ep00_end", ep01_sections, "ep01_end", current_sec, passed_set, ep02_unlocked)

	# EP01 ~ EP03 各章节与 END 节点状态填充
	selected_id = _apply_episode_section_statuses(statuses, ep01_sections, ep01_unlocked, current_sec, passed_set, used_help_set, selected_id)
	selected_id = _apply_episode_end_status(statuses, "ep01_end", ep01_unlocked, current_sec, passed_set, selected_id)

	selected_id = _apply_episode_section_statuses(statuses, ep02_sections, ep02_unlocked, current_sec, passed_set, used_help_set, selected_id)
	selected_id = _apply_episode_end_status(statuses, "ep02_end", ep02_unlocked, current_sec, passed_set, selected_id)

	selected_id = _apply_episode_section_statuses(statuses, ep03_sections, ep03_unlocked, current_sec, passed_set, used_help_set, selected_id)
	selected_id = _apply_episode_end_status(statuses, "ep03_end", ep03_unlocked, current_sec, passed_set, selected_id, true)
	if ep03_unlocked and passed_set.has("ep03_end"):
		statuses["ch04_locked"] = NodeStatus.LOCKED

	# 保证若 selected_id 指向的节点不是当前唯一 ACTIVE，则优先选中 ACTIVE 节点
	if int(statuses.get(selected_id, NodeStatus.UNVISITED)) != NodeStatus.ACTIVE:
		for n in NODES:
			var nid: String = n["id"]
			if int(statuses.get(nid, NodeStatus.UNVISITED)) == NodeStatus.ACTIVE:
				selected_id = nid
				break

	return {"selected_id": selected_id, "statuses": statuses}


## 判断指定章节是否已解锁：高章已解锁、上一章 END 通关、当前进度位于本章，或本章已有通关记录。
static func _is_episode_unlocked(
	ep_prefix: String,
	prev_end_id: String,
	section_ids: Array[String],
	end_id: String,
	current_sec: String,
	passed_set: Dictionary,
	higher_unlocked: bool
) -> bool:
	if higher_unlocked or passed_set.has(prev_end_id) or current_sec.begins_with("%s_" % ep_prefix):
		return true
	for sec_id in section_ids:
		if passed_set.has(sec_id):
			return true
	return passed_set.has(end_id)


## 填充某一章各小节的 main / self / help 节点状态，返回更新后的 selected_id。
static func _apply_episode_section_statuses(
	statuses: Dictionary,
	section_ids: Array[String],
	unlocked: bool,
	current_sec: String,
	passed_set: Dictionary,
	used_help_set: Dictionary,
	selected_id: String
) -> String:
	var next_selected: String = selected_id
	for sec_id in section_ids:
		var main_id: String = "%s_main" % sec_id
		var self_id: String = "%s_self" % sec_id
		var help_id: String = "%s_help" % sec_id
		if not unlocked:
			statuses[main_id] = NodeStatus.LOCKED
			statuses[self_id] = NodeStatus.LOCKED
			statuses[help_id] = NodeStatus.LOCKED
			continue
		if passed_set.has(sec_id):
			statuses[main_id] = NodeStatus.PASSED
			statuses[self_id] = NodeStatus.PASSED
		elif current_sec == sec_id:
			statuses[main_id] = NodeStatus.ACTIVE
			next_selected = main_id
		if used_help_set.has(sec_id) or used_help_set.has(help_id):
			statuses[help_id] = NodeStatus.PASSED
	return next_selected


## 填充章节 END 节点状态，返回更新后的 selected_id。
static func _apply_episode_end_status(
	statuses: Dictionary,
	end_id: String,
	unlocked: bool,
	current_sec: String,
	passed_set: Dictionary,
	selected_id: String,
	force_select_on_passed: bool = false
) -> String:
	var next_selected: String = selected_id
	if not unlocked:
		statuses[end_id] = NodeStatus.LOCKED
	elif passed_set.has(end_id):
		statuses[end_id] = NodeStatus.PASSED
		if force_select_on_passed or current_sec == end_id:
			next_selected = end_id
	elif current_sec == end_id:
		statuses[end_id] = NodeStatus.ACTIVE
		next_selected = end_id
	return next_selected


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
