class_name CodeEvaluator
extends RefCounted
## 代码运行与教学校验调度层：
## - 优先通过 MioRunner.run_source() 调用本机 mio 编译器；
## - 若未找到本机编译器，回退至本地轻量预览；
## - 集中处理 string 声明提取、ep00_0/ep00_1 的 call_you/call_mio 检测与报错吐槽分支判定。

const EXPECTED_CALL_MIO: String = "Mio大小姐～我是"
const DEFAULT_CALL_YOU_PLACEHOLDER: String = "你的名字"


static func evaluate(runner: MioRunner, src: String) -> Dictionary:
	var vars: Dictionary = extract_string_decls(src)
	var bool_vars: Dictionary = extract_bool_decls(src)
	for k in bool_vars.keys():
		vars[k] = bool_vars[k]
	var run_res: Dictionary = runner.run_source(src)
	var used_real_compiler: bool = bool(run_res.get("found", false))
	var outputs: Array[String] = []
	var errors: Array[String] = []

	if used_real_compiler:
		outputs = run_res.get("outputs", [])
		errors = run_res.get("errors", [])
	else:
		var preview: Dictionary = evaluate_local_mio_preview(src)
		outputs = preview["outputs"]
		errors = preview["errors"]
		vars = preview.get("vars", vars)

	return {
		"used_real_compiler": used_real_compiler,
		"outputs": outputs,
		"errors": errors,
		"vars": vars,
	}


static func extract_string_decls(src: String) -> Dictionary:
	var decls: Dictionary = {}
	var re_decl := RegEx.new()
	re_decl.compile("^(?:kaku|teisu)\\s+([A-Za-z_][A-Za-z0-9_]*)\\s*=\\s*\"([^\"]*)\"\\s*;$")
	for raw_line in src.replace("\r\n", "\n").split("\n"):
		var m := re_decl.search(raw_line.strip_edges())
		if m != null:
			decls[m.get_string(1)] = m.get_string(2)
	return decls


static func extract_bool_decls(src: String) -> Dictionary:
	var decls: Dictionary = {}
	var re_decl := RegEx.new()
	re_decl.compile("^(?:kaku|teisu)\\s+([A-Za-z_][A-Za-z0-9_]*)\\s*=\\s*(hai|iie)\\s*;$")
	for raw_line in src.replace("\r\n", "\n").split("\n"):
		var m := re_decl.search(raw_line.strip_edges())
		if m != null:
			decls[m.get_string(1)] = m.get_string(2)
	return decls


static func evaluate_local_mio_preview(src: String) -> Dictionary:
	var vars: Dictionary = {}
	var constants: Dictionary = {}
	var outputs: Array[String] = []
	var errors: Array[String] = []
	var re_decl := RegEx.new()
	re_decl.compile("^(kaku|teisu)\\s+([A-Za-z_][A-Za-z0-9_]*)\\s*=\\s*(.+);$")
	var re_assign := RegEx.new()
	re_assign.compile("^([A-Za-z_][A-Za-z0-9_]*)\\s*=\\s*(.+);$")
	var re_chant := RegEx.new()
	re_chant.compile("^chant\\((.+)\\);$")

	var lines: PackedStringArray = src.replace("\r\n", "\n").split("\n")
	for idx in range(lines.size()):
		var raw: String = lines[idx].strip_edges()
		if raw.is_empty() or raw.begins_with("//"):
			continue
		if raw.begins_with("let ") or raw.begins_with("const ") or raw.begins_with("printf(") or raw.begins_with("console.log("):
			errors.append("[行 %d] 检测到非 Mio 关键字，请使用 kaku / teisu / chant" % (idx + 1))
			continue
		if not raw.ends_with(";") and not raw.ends_with("{") and not raw.ends_with("}"):
			errors.append("[行 %d] 缺少句尾分号 ; -> %s" % [idx + 1, raw])
			continue

		var dm := re_decl.search(raw)
		if dm != null:
			var decl_kind: String = dm.get_string(1)
			var vname: String = dm.get_string(2)
			var val_expr: String = dm.get_string(3).strip_edges()
			if val_expr.begins_with("\"") and val_expr.ends_with("\"") and val_expr.length() >= 2:
				vars[vname] = val_expr.substr(1, val_expr.length() - 2)
			else:
				vars[vname] = val_expr
			if decl_kind == "teisu":
				constants[vname] = true
			continue

		var am := re_assign.search(raw)
		if am != null:
			var aname: String = am.get_string(1)
			var aval_expr: String = am.get_string(2).strip_edges()
			if constants.has(aname):
				errors.append("[行 %d] 常量报错：无法重新给 teisu 常量 %s 赋值" % [idx + 1, aname])
				continue
			if aval_expr.begins_with("\"") and aval_expr.ends_with("\"") and aval_expr.length() >= 2:
				vars[aname] = aval_expr.substr(1, aval_expr.length() - 2)
			else:
				vars[aname] = aval_expr
			continue

		var cm := re_chant.search(raw)
		if cm != null:
			var arg: String = cm.get_string(1).strip_edges()
			if arg.begins_with("\"") and arg.ends_with("\"") and arg.length() >= 2:
				outputs.append(arg.substr(1, arg.length() - 2))
			elif vars.has(arg):
				outputs.append(str(vars[arg]))
			else:
				outputs.append(arg)

	return {"outputs": outputs, "errors": errors, "vars": vars}


## 检测 ep00_0 / ep00_1 的 call_you / call_mio 特殊规则与吐槽分支。
## 返回 { "intercepted": bool, "queue": Array[Dictionary], "player_name": String, "has_player_name": bool }
static func check_call_vars_feedback(
	parser: EP00ScriptParser,
	section_key: String,
	tab_filename: String,
	vars: Dictionary,
	story_vars: Dictionary,
	src: String = ""
) -> Dictionary:
	var result: Dictionary = {
		"intercepted": false,
		"queue": [] as Array[Dictionary],
		"player_name": "",
		"has_player_name": false,
	}
	var current_name: String = str(story_vars.get("player_name", ""))

	if section_key == "ep00_0" or section_key == "ep00_1" or tab_filename == "ch00_01_hello.mio":
		if vars.has("call_you"):
			current_name = str(vars["call_you"]).strip_edges()
			result["player_name"] = current_name
			result["has_player_name"] = true
		if vars.has("call_mio"):
			var actual_mio: String = str(vars["call_mio"])
			if actual_mio != EXPECTED_CALL_MIO:
				var extra := story_vars.duplicate()
				extra["player_name"] = current_name
				extra["new_call_mio"] = actual_mio
				var fb1: Dictionary = parser.get_fail_branch("ep00_1", "tamper_call_mio_literal", extra)
				var fb2: Dictionary = parser.get_fail_branch("ep00_1", "tamper_call_mio_followup", extra)
				var tamper_queue: Array[Dictionary] = []
				if not fb1.is_empty():
					tamper_queue.append(fb1)
				if not fb2.is_empty():
					tamper_queue.append(fb2)
				if not tamper_queue.is_empty():
					result["intercepted"] = true
					result["queue"] = tamper_queue
					return result
		if vars.has("call_you") and (current_name.is_empty() or current_name == DEFAULT_CALL_YOU_PLACEHOLDER):
			var vars_for_def := story_vars.duplicate()
			vars_for_def["player_name"] = current_name
			var def_fb: Dictionary = parser.get_fail_branch("ep00_1", "default_call_you", vars_for_def)
			if not def_fb.is_empty():
				result["intercepted"] = true
				result["queue"] = [def_fb]
				return result

	if section_key == "ep00_0":
		var raw_name: String = ""
		if vars.has("call_you"):
			raw_name = str(vars["call_you"]).strip_edges()
		elif vars.has("name"):
			raw_name = str(vars["name"]).strip_edges()
		if not raw_name.is_empty() and raw_name != DEFAULT_CALL_YOU_PLACEHOLDER:
			result["player_name"] = raw_name
			result["has_player_name"] = true

	if section_key == "ep00_2" or tab_filename == "ch00_02_branch.mio":
		if vars.has("ready") and str(vars["ready"]).strip_edges() == "hai":
			var fb1: Dictionary = parser.get_fail_branch("ep00_2", "still_hai", story_vars)
			var fb2: Dictionary = parser.get_fail_branch("ep00_2", "still_hai_followup", story_vars)
			var hai_queue: Array[Dictionary] = []
			if not fb1.is_empty():
				hai_queue.append(fb1)
			if not fb2.is_empty():
				hai_queue.append(fb2)
			if not hai_queue.is_empty():
				result["intercepted"] = true
				result["reason"] = "still_hai"
				result["queue"] = hai_queue
				return result

	if (section_key == "ep00_3" or tab_filename == "ch00_03_loop.mio") and not src.is_empty():
		var re_skip2 := RegEx.new()
		re_skip2.compile("moshi\\s*\\(\\s*i\\s*==\\s*2\\s*\\)")
		if re_skip2.search(src) != null:
			var fb1: Dictionary = parser.get_fail_branch("ep00_3", "still_skip_2", story_vars)
			var fb2: Dictionary = parser.get_fail_branch("ep00_3", "still_skip_2_followup", story_vars)
			var q3: Array[Dictionary] = []
			if not fb1.is_empty():
				q3.append(fb1)
			if not fb2.is_empty():
				q3.append(fb2)
			if not q3.is_empty():
				result["intercepted"] = true
				result["reason"] = "still_skip_2"
				result["queue"] = q3
				return result

	if (section_key == "ep00_4" or tab_filename == "ch00_04_waza_and_mu.mio") and not src.is_empty():
		var re_d21 := RegEx.new()
		re_d21.compile("double\\s*\\(\\s*21\\s*\\)")
		if re_d21.search(src) != null:
			var fb1: Dictionary = parser.get_fail_branch("ep00_4", "still_default_21", story_vars)
			var fb2: Dictionary = parser.get_fail_branch("ep00_4", "still_default_21_followup", story_vars)
			var q4: Array[Dictionary] = []
			if not fb1.is_empty():
				q4.append(fb1)
			if not fb2.is_empty():
				q4.append(fb2)
			if not q4.is_empty():
				result["intercepted"] = true
				result["reason"] = "still_default_21"
				result["queue"] = q4
				return result

	return result


static func pick_error_feedback(
	parser: EP00ScriptParser,
	section_key: String,
	src: String,
	err_text: String,
	story_vars: Dictionary
) -> Dictionary:
	var sec: Dictionary = parser.get_section(section_key)
	var errs: Array = sec.get("errors", [])
	if errs.is_empty():
		return {}

	var picked: Dictionary = {}
	if err_text.contains("teisu 常量") or err_text.contains("constant") or err_text.contains("immutable") or err_text.contains("cannot assign") or err_text.contains("reassign") or (src.contains("teisu call_mio") and src.count("call_mio =") >= 2):
		picked = parser.get_fail_branch(section_key, "reassign_teisu", story_vars)
	if picked.is_empty() and (src.contains("let ") or src.contains("const ") or src.contains("printf") or src.contains("console.log")):
		picked = parser.get_fail_branch(section_key, "c_keyword", story_vars)
		if picked.is_empty():
			picked = parser.get_fail_branch(section_key, "c_keyword_fresh", story_vars)
	if picked.is_empty():
		picked = parser.get_fail_branch(section_key, "missing_semicolon", story_vars)
	if picked.is_empty():
		picked = errs[0]
	return picked
