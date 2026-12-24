class_name MioRunner
extends Node
## 解耦的 Mio 编译器与外部进程接口层：
## - `run_source(source)` 直接调用本机 `mio run <tmp.mio>` 编译运行教学代码并返回 stdout / stderr；
## - `start_preview(...)` 用于拉起独立的 OS 预览窗口（kiso/window + GPU 渲染）。

signal output_received(line: String)
signal process_exited(exit_code: int)

const CANDIDATE_BINARIES: PackedStringArray = [
	"/opt/homebrew/bin/mio",
	"/usr/local/bin/mio",
	"/usr/bin/mio",
]
const TEMP_SCRIPT_VIRTUAL_PATH: String = "user://tmp_stage_run.mio"

var _pid: int = -1
var _last_binary: String = ""
var _last_script: String = ""
var _resolved_binary: String = ""


func resolve_mio_binary() -> String:
	if not _resolved_binary.is_empty() and FileAccess.file_exists(_resolved_binary):
		return _resolved_binary

	# 1. Prefer bundled standalone Mio compiler inside the game project / exported app
	var bundled_candidates: PackedStringArray = [
		ProjectSettings.globalize_path("res://bin/mio"),
		OS.get_executable_path().get_base_dir().path_join("bin/mio"),
	]
	for bundled in bundled_candidates:
		if not bundled.is_empty() and FileAccess.file_exists(bundled):
			_resolved_binary = bundled
			return _resolved_binary

	# 2. Fallback to system-installed Mio binaries
	for candidate in CANDIDATE_BINARIES:
		if FileAccess.file_exists(candidate):
			_resolved_binary = candidate
			return _resolved_binary

	# 3. Fallback: try PATH lookup via `which mio`
	var probe_out: Array = []
	var code: int = OS.execute("/usr/bin/which", PackedStringArray(["mio"]), probe_out, false, false)
	if code == 0 and not probe_out.is_empty():
		var found: String = str(probe_out[0]).strip_edges()
		if not found.is_empty() and FileAccess.file_exists(found):
			_resolved_binary = found
			return _resolved_binary

	return ""


func run_source(source: String, mio_binary: String = "") -> Dictionary:
	var bin: String = mio_binary if not mio_binary.is_empty() else resolve_mio_binary()
	if bin.is_empty():
		return {
			"found": false,
			"ok": false,
			"exit_code": -1,
			"outputs": [] as Array[String],
			"errors": ["[MioRunner] 未找到本机 mio 编译器（已检查 /opt/homebrew/bin/mio、/usr/local/bin/mio 与 PATH）"] as Array[String],
			"raw": "",
			"binary": "",
		}

	var f := FileAccess.open(TEMP_SCRIPT_VIRTUAL_PATH, FileAccess.WRITE)
	if f == null:
		return {
			"found": true,
			"ok": false,
			"exit_code": -1,
			"outputs": [] as Array[String],
			"errors": ["[MioRunner] 无法写入临时脚本：%s" % TEMP_SCRIPT_VIRTUAL_PATH] as Array[String],
			"raw": "",
			"binary": bin,
		}
	f.store_string(source)
	f.close()

	var abs_script: String = ProjectSettings.globalize_path(TEMP_SCRIPT_VIRTUAL_PATH)
	var exec_out: Array = []
	var exit_code: int = OS.execute(bin, PackedStringArray(["run", abs_script]), exec_out, true, false)

	var combined: String = ""
	if not exec_out.is_empty():
		combined = str(exec_out[0]).replace("\r\n", "\n")

	var lines: Array[String] = []
	for ln in combined.split("\n"):
		if not ln.is_empty():
			lines.append(ln)

	var outputs: Array[String] = []
	var errors: Array[String] = []
	if exit_code == 0:
		outputs = lines
	else:
		errors = lines if not lines.is_empty() else ["[MioRunner] 编译或运行失败（exit_code=%d）" % exit_code]

	return {
		"found": true,
		"ok": exit_code == 0,
		"exit_code": exit_code,
		"outputs": outputs,
		"errors": errors,
		"raw": combined,
		"binary": bin,
	}


func run_project(entry_rel: String, files: Dictionary, mio_binary: String = "") -> Dictionary:
	var bin: String = mio_binary if not mio_binary.is_empty() else resolve_mio_binary()
	if bin.is_empty():
		return {
			"found": false,
			"ok": false,
			"exit_code": -1,
			"outputs": [] as Array[String],
			"errors": ["[MioRunner] 未找到本机 mio 编译器（已检查 /opt/homebrew/bin/mio、/usr/local/bin/mio 与 PATH）"] as Array[String],
			"raw": "",
			"binary": "",
		}

	var base_virtual: String = "user://tmp_stage_pkg"
	var base_abs: String = ProjectSettings.globalize_path(base_virtual)
	_remove_dir_recursive(base_abs)
	DirAccess.make_dir_recursive_absolute(base_abs)

	for raw_rel in files.keys():
		var rel: String = str(raw_rel).trim_prefix("/")
		var target_abs: String = base_abs.path_join(rel)
		DirAccess.make_dir_recursive_absolute(target_abs.get_base_dir())
		var wf := FileAccess.open(target_abs, FileAccess.WRITE)
		if wf == null:
			return {
				"found": true,
				"ok": false,
				"exit_code": -1,
				"outputs": [] as Array[String],
				"errors": ["[MioRunner] 无法写入临时项目文件：%s" % rel] as Array[String],
				"raw": "",
				"binary": bin,
			}
		wf.store_string(str(files[raw_rel]))
		wf.close()

	var abs_entry: String = base_abs.path_join(entry_rel.trim_prefix("/"))
	var exec_out: Array = []
	var exit_code: int = OS.execute(bin, PackedStringArray(["run", abs_entry]), exec_out, true, false)

	var combined: String = ""
	if not exec_out.is_empty():
		combined = str(exec_out[0]).replace("\r\n", "\n")

	var lines: Array[String] = []
	for ln in combined.split("\n"):
		if not ln.is_empty():
			lines.append(ln)

	var outputs: Array[String] = []
	var errors: Array[String] = []
	if exit_code == 0:
		outputs = lines
	else:
		errors = lines if not lines.is_empty() else ["[MioRunner] 编译或运行失败（exit_code=%d）" % exit_code]

	return {
		"found": true,
		"ok": exit_code == 0,
		"exit_code": exit_code,
		"outputs": outputs,
		"errors": errors,
		"raw": combined,
		"binary": bin,
	}


func run_test_project(files: Dictionary, mio_binary: String = "") -> Dictionary:
	var bin: String = mio_binary if not mio_binary.is_empty() else resolve_mio_binary()
	if bin.is_empty():
		return {
			"found": false,
			"ok": false,
			"exit_code": -1,
			"outputs": [] as Array[String],
			"errors": ["[MioRunner] 未找到独立 mio 编译器（res://bin/mio 或系统 PATH）"] as Array[String],
			"raw": "",
			"binary": "",
		}

	var base_virtual: String = "user://tmp_stage_test"
	var base_abs: String = ProjectSettings.globalize_path(base_virtual)
	_remove_dir_recursive(base_abs)
	DirAccess.make_dir_recursive_absolute(base_abs)

	for raw_rel in files.keys():
		var rel: String = str(raw_rel).trim_prefix("/")
		var target_abs: String = base_abs.path_join(rel)
		DirAccess.make_dir_recursive_absolute(target_abs.get_base_dir())
		var wf := FileAccess.open(target_abs, FileAccess.WRITE)
		if wf == null:
			return {
				"found": true,
				"ok": false,
				"exit_code": -1,
				"outputs": [] as Array[String],
				"errors": ["[MioRunner] 无法写入临时测试文件：%s" % rel] as Array[String],
				"raw": "",
				"binary": bin,
			}
		wf.store_string(str(files[raw_rel]))
		wf.close()

	var exec_out: Array = []
	var exit_code: int = OS.execute(bin, PackedStringArray(["test", base_abs]), exec_out, true, false)

	var combined: String = ""
	if not exec_out.is_empty():
		combined = str(exec_out[0]).replace("\r\n", "\n")

	var lines: Array[String] = []
	for ln in combined.split("\n"):
		if not ln.is_empty():
			lines.append(ln)

	var outputs: Array[String] = []
	var errors: Array[String] = []
	if exit_code == 0:
		outputs = lines
	else:
		errors = lines if not lines.is_empty() else ["[MioRunner] 测试失败（exit_code=%d）" % exit_code]

	return {
		"found": true,
		"ok": exit_code == 0,
		"exit_code": exit_code,
		"outputs": outputs,
		"errors": errors,
		"raw": combined,
		"binary": bin,
	}


func _remove_dir_recursive(abs_path: String) -> void:
	if not DirAccess.dir_exists_absolute(abs_path):
		return
	var d := DirAccess.open(abs_path)
	if d == null:
		return
	d.list_dir_begin()
	var item: String = d.get_next()
	while not item.is_empty():
		if item != "." and item != "..":
			var full: String = abs_path.path_join(item)
			if d.current_is_dir():
				_remove_dir_recursive(full)
			else:
				DirAccess.remove_absolute(full)
		item = d.get_next()
	d.list_dir_end()
	DirAccess.remove_absolute(abs_path)


func start_preview(mio_binary: String, script_path: String) -> int:
	if is_running():
		stop_preview()

	_last_binary = mio_binary
	_last_script = script_path

	if mio_binary.is_empty():
		output_received.emit("[MioRunner] 错误：mio_binary 路径为空。")
		return -1

	var args := PackedStringArray()
	if not script_path.is_empty():
		args.append(script_path)

	var pid: int = OS.create_process(mio_binary, args)
	if pid <= 0:
		output_received.emit("[MioRunner] 无法启动外部预览进程：%s" % mio_binary)
		_pid = -1
		return -1

	_pid = pid
	output_received.emit("[MioRunner] 已启动预览进程 PID=%d (%s %s)" % [_pid, mio_binary, script_path])
	return _pid


func stop_preview() -> void:
	if _pid <= 0:
		return

	var target_pid: int = _pid
	_pid = -1
	if OS.is_process_running(target_pid):
		var err: Error = OS.kill(target_pid)
		output_received.emit("[MioRunner] 已发送停止信号 PID=%d (err=%d)" % [target_pid, err])
	process_exited.emit(0)


func is_running() -> bool:
	return _pid > 0 and OS.is_process_running(_pid)


func get_pid() -> int:
	return _pid


func _process(_delta: float) -> void:
	if _pid > 0 and not OS.is_process_running(_pid):
		var finished_pid: int = _pid
		_pid = -1
		output_received.emit("[MioRunner] 预览进程已退出 PID=%d" % finished_pid)
		process_exited.emit(0)


func _exit_tree() -> void:
	stop_preview()
