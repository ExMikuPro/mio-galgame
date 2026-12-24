class_name CodeEvaluator
extends RefCounted
## 代码运行与教学校验调度层：
## - 优先通过 MioRunner.run_source() 调用本机 mio 编译器；
## - 若未找到本机编译器，回退至本地轻量预览；
## - 集中处理 string 声明提取、ep00_0/ep00_1 的 call_you/call_mio 检测与报错吐槽分支判定。

const EXPECTED_CALL_MIO: String = "Mio大小姐～我是"
const DEFAULT_CALL_YOU_PLACEHOLDER: String = "你的名字"


static func evaluate(runner: MioRunner, src: String, project_cfg: Dictionary = {}) -> Dictionary:
	var vars: Dictionary = extract_string_decls(src)
	var bool_vars: Dictionary = extract_bool_decls(src)
	for k in bool_vars.keys():
		vars[k] = bool_vars[k]
	var run_res: Dictionary = {}
	if not project_cfg.is_empty() and project_cfg.has("edit_path"):
		var files: Dictionary = {}
		var companions: Variant = project_cfg.get("companion_files", {})
		if companions is Dictionary:
			for ck in (companions as Dictionary).keys():
				files[str(ck)] = str((companions as Dictionary)[ck])
		files[str(project_cfg["edit_path"])] = src
		if str(project_cfg.get("mode", "run")) == "test":
			run_res = runner.run_test_project(files)
		elif project_cfg.has("entry"):
			run_res = runner.run_project(str(project_cfg["entry"]), files)
		else:
			run_res = runner.run_source(src)
	else:
		run_res = runner.run_source(src)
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

	# EP01-1: yobu "kiso/math" — intercept bunko/ prefix, absolute/.. path, unchanged 144.0 & gcd(84, 30)
	if (section_key == "ep01_1" or tab_filename == "ch01_01_yobu_math.mio") and not src.is_empty():
		var path_fb: Dictionary = _check_yobu_path_error(parser, "ep01_1", src, story_vars)
		if not path_fb.is_empty():
			result["intercepted"] = true
			result["reason"] = str(path_fb.get("id", "bad_import_path"))
			result["queue"] = [path_fb]
			return result
		var re_144 := RegEx.new()
		re_144.compile("=\\s*144\\.0\\s*;")
		var re_gcd_def := RegEx.new()
		re_gcd_def.compile("math\\.gcd\\s*\\(\\s*84\\s*,\\s*30\\s*\\)")
		if re_144.search(src) != null and re_gcd_def.search(src) != null:
			var fb1: Dictionary = parser.get_fail_branch("ep01_1", "still_default_144", story_vars)
			var fb2: Dictionary = parser.get_fail_branch("ep01_1", "still_default_144_followup", story_vars)
			var q_e1: Array[Dictionary] = []
			if not fb1.is_empty():
				q_e1.append(fb1)
			if not fb2.is_empty():
				q_e1.append(fb2)
			if not q_e1.is_empty():
				result["intercepted"] = true
				result["reason"] = "still_default_144"
				result["queue"] = q_e1
				return result

	# EP01-2: koukai visibility — require koukai before waza greet
	if (section_key == "ep01_2" or tab_filename == "ch01_02_koukai.mio") and not src.is_empty():
		var re_koukai := RegEx.new()
		re_koukai.compile("koukai\\s+waza\\s+greet\\b")
		if re_koukai.search(src) == null:
			var fb1: Dictionary = parser.get_fail_branch("ep01_2", "missing_koukai", story_vars)
			var fb2: Dictionary = parser.get_fail_branch("ep01_2", "missing_koukai_followup", story_vars)
			var q_e2: Array[Dictionary] = []
			if not fb1.is_empty():
				q_e2.append(fb1)
			if not fb2.is_empty():
				q_e2.append(fb2)
			if not q_e2.is_empty():
				result["intercepted"] = true
				result["reason"] = "missing_koukai"
				result["queue"] = q_e2
				return result

	# EP01-3: kiso/string Builder — intercept string + concat & unchanged default strings
	if (section_key == "ep01_3" or tab_filename == "ch01_03_string_builder.mio") and not src.is_empty():
		var path_fb3: Dictionary = _check_yobu_path_error(parser, "ep01_3", src, story_vars)
		if not path_fb3.is_empty():
			result["intercepted"] = true
			result["reason"] = str(path_fb3.get("id", "bad_import_path"))
			result["queue"] = [path_fb3]
			return result
		if _has_string_plus_concat(src):
			var plus_fb: Dictionary = parser.get_fail_branch("ep01_3", "string_plus_concat", story_vars)
			if not plus_fb.is_empty():
				result["intercepted"] = true
				result["reason"] = "string_plus_concat"
				result["queue"] = [plus_fb]
				return result
		var has_def_mio: bool = src.contains("string.write_string(builder, \"Mio\")")
		var has_def_ver: bool = src.contains("string.write_string(builder, \" v2.0.0\")")
		if has_def_mio and has_def_ver:
			var fb1: Dictionary = parser.get_fail_branch("ep01_3", "still_default_str", story_vars)
			var fb2: Dictionary = parser.get_fail_branch("ep01_3", "still_default_str_followup", story_vars)
			var q_e3: Array[Dictionary] = []
			if not fb1.is_empty():
				q_e3.append(fb1)
			if not fb2.is_empty():
				q_e3.append(fb2)
			if not q_e3.is_empty():
				result["intercepted"] = true
				result["reason"] = "still_default_str"
				result["queue"] = q_e3
				return result

	# EP01-4: kiso/convert + mu narrowing — intercept bunko/ prefix, bad path & unchanged "42"
	if (section_key == "ep01_4" or tab_filename == "ch01_04_convert.mio") and not src.is_empty():
		var path_fb4: Dictionary = _check_yobu_path_error(parser, "ep01_4", src, story_vars)
		if not path_fb4.is_empty():
			result["intercepted"] = true
			result["reason"] = str(path_fb4.get("id", "bad_import_path"))
			result["queue"] = [path_fb4]
			return result
		var re_42 := RegEx.new()
		re_42.compile("convert\\.parse_int\\s*\\(\\s*\"42\"\\s*\\)")
		if re_42.search(src) != null:
			var fb1: Dictionary = parser.get_fail_branch("ep01_4", "still_default_42", story_vars)
			var fb2: Dictionary = parser.get_fail_branch("ep01_4", "still_default_42_followup", story_vars)
			var q_e4: Array[Dictionary] = []
			if not fb1.is_empty():
				q_e4.append(fb1)
			if not fb2.is_empty():
				q_e4.append(fb2)
			if not q_e4.is_empty():
				result["intercepted"] = true
				result["reason"] = "still_default_42"
				result["queue"] = q_e4
				return result

	return result


static func _check_yobu_path_error(
	parser: EP00ScriptParser,
	section_key: String,
	src: String,
	story_vars: Dictionary
) -> Dictionary:
	var re_yobu := RegEx.new()
	re_yobu.compile("yobu\\s+\"([^\"]+)\"")
	for m in re_yobu.search_all(src):
		var imp: String = m.get_string(1).strip_edges()
		if imp.begins_with("bunko/") or imp == "bunko":
			var fb: Dictionary = parser.get_fail_branch(section_key, "bunko_prefix", story_vars)
			if not fb.is_empty():
				return fb
		if imp.begins_with("/") or imp.contains("..") or imp.contains("\\"):
			var fb: Dictionary = parser.get_fail_branch(section_key, "bad_import_path", story_vars)
			if not fb.is_empty():
				return fb
	return {}


static func _has_string_plus_concat(src: String) -> bool:
	var re_str_plus := RegEx.new()
	re_str_plus.compile("\"[^\"]*\"\\s*\\+|\\+\\s*\"[^\"]*\"")
	return re_str_plus.search(src) != null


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
	if section_key.begins_with("ep01_"):
		picked = _check_yobu_path_error(parser, section_key, src, story_vars)
		if picked.is_empty() and (err_text.contains("bunko") or src.contains("yobu \"bunko/")):
			picked = parser.get_fail_branch(section_key, "bunko_prefix", story_vars)
		if picked.is_empty() and (_has_string_plus_concat(src) or (err_text.contains("string") and err_text.contains("+"))):
			picked = parser.get_fail_branch(section_key, "string_plus_concat", story_vars)
		if picked.is_empty() and err_text.contains("E0205"):
			if section_key == "ep01_2":
				picked = parser.get_fail_branch(section_key, "missing_koukai", story_vars)
		if picked.is_empty() and (err_text.contains("E0301") or err_text.contains("type mismatch") or err_text.contains("expected/actual")):
			if section_key == "ep01_4" and (err_text.contains("parse_int") or src.contains("convert.parse_int") or err_text.contains("string / int64") or err_text.contains("string / float64")):
				picked = parser.get_fail_branch(section_key, "parse_int_type_mismatch", story_vars)
			if picked.is_empty():
				picked = parser.get_fail_branch(section_key, "type_mismatch", story_vars)
	if section_key.begins_with("ep02_"):
		if picked.is_empty() and err_text.contains("E0101") and section_key == "ep02_1":
			picked = parser.get_fail_branch(section_key, "field_mutate_syntax", story_vars)
		if picked.is_empty() and err_text.contains("E0311") and section_key == "ep02_3":
			picked = parser.get_fail_branch(section_key, "missing_baai", story_vars)
		if picked.is_empty() and err_text.contains("E0303") and section_key == "ep02_4":
			picked = parser.get_fail_branch(section_key, "chant_nullable", story_vars)
		if picked.is_empty():
			picked = parser.get_fail_branch(section_key, "generic_compile_error", story_vars)
	if section_key.begins_with("ep03_"):
		if picked.is_empty() and err_text.contains("E0301") and section_key == "ep03_1":
			picked = parser.get_fail_branch(section_key, "pair_type_mismatch", story_vars)
		if picked.is_empty() and err_text.contains("E0311") and section_key == "ep03_2":
			picked = parser.get_fail_branch(section_key, "missing_err_branch", story_vars)
		if picked.is_empty() and err_text.contains("E0306"):
			picked = parser.get_fail_branch(section_key, "generic_enum_infer", story_vars)
		if picked.is_empty() and (err_text.contains("FAIL:") or err_text.contains("failed")):
			picked = parser.get_fail_branch(section_key, "test_failed", story_vars)
		if picked.is_empty():
			picked = parser.get_fail_branch(section_key, "generic_compile_error", story_vars)
	if picked.is_empty() and (err_text.contains("teisu 常量") or err_text.contains("constant") or err_text.contains("immutable") or err_text.contains("cannot assign") or err_text.contains("reassign") or (src.contains("teisu call_mio") and src.count("call_mio =") >= 2)):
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
