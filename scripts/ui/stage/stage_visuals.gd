class_name StageVisuals
extends RefCounted
## 舞台视觉管理器：
## - 背景缓存与 white_fade 转场叠加层
## - 立绘缓存与 center / left / right / hide 平滑位移动画

const DEFAULT_PORTRAIT_SIZE: Vector2 = Vector2(616.0, 822.0)
const DEFAULT_PORTRAIT_TOP: float = 78.0
const STAGE_WIDTH: float = 1440.0

const PORTRAIT_PATHS: Dictionary = {
	"smile": "res://assets/characters/mio_smile.png",
	"shy_smile": "res://assets/characters/mio_smile.png",
	"proud": "res://assets/characters/mio_smile.png",
	"praise": "res://assets/characters/mio_praise.jpg",
	"normal": "res://assets/title/mio_normal.png",
	"smug": "res://assets/title/mio_normal.png",
	"shock": "res://assets/title/mio_normal.png",
	"annoyed": "res://assets/characters/mio_annoyed.jpg",
	"tsundere": "res://assets/characters/mio_tsundere_point.jpg",
}

var _host: Control
var _bg_rect: TextureRect
var _portrait: TextureRect
var _parser: EP00ScriptParser

var _portrait_tween: Tween
var _last_portrait_slot: String = ""
var _portrait_cache: Dictionary = {}
var _bg_cache: Dictionary = {}
var _current_bg_path: String = ""
var _bg_fade_rect: ColorRect
var _bg_fade_tween: Tween


func setup(host: Control, bg_rect: TextureRect, portrait_rect: TextureRect, parser: EP00ScriptParser) -> void:
	_host = host
	_bg_rect = bg_rect
	_portrait = portrait_rect
	_parser = parser
	_setup_bg_transition_overlay()
	_portrait.pivot_offset = Vector2(DEFAULT_PORTRAIT_SIZE.x * 0.5, DEFAULT_PORTRAIT_SIZE.y)


func _setup_bg_transition_overlay() -> void:
	_bg_fade_rect = ColorRect.new()
	_bg_fade_rect.name = "BG_WhiteFadeOverlay"
	_bg_fade_rect.color = Color(1.0, 1.0, 1.0, 0.0)
	_bg_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bg_fade_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_host.add_child(_bg_fade_rect)
	_host.move_child(_bg_fade_rect, _portrait.get_index() + 1)


func set_portrait_path(path: String) -> void:
	if path.is_empty():
		return
	if not _portrait_cache.has(path):
		var tex: Texture2D = load(path)
		if tex != null:
			_portrait_cache[path] = tex
	if _portrait_cache.has(path):
		_portrait.texture = _portrait_cache[path]


func set_portrait_expression(expr: String) -> void:
	var path: String = _parser.get_portrait_path(expr) if _parser != null else str(PORTRAIT_PATHS.get("smile", ""))
	set_portrait_path(path)


func apply_portrait_transform(slot: String, p_scale: float) -> void:
	if slot == "hide":
		_portrait.visible = false
		_last_portrait_slot = "hide"
		return

	var target_pos: Vector2
	match slot:
		"center":
			target_pos = Vector2((STAGE_WIDTH - DEFAULT_PORTRAIT_SIZE.x) * 0.5, DEFAULT_PORTRAIT_TOP)
		"right":
			target_pos = Vector2(STAGE_WIDTH - DEFAULT_PORTRAIT_SIZE.x, DEFAULT_PORTRAIT_TOP)
		_:
			target_pos = Vector2(0.0, DEFAULT_PORTRAIT_TOP)

	var was_visible: bool = _portrait.visible and not _last_portrait_slot.is_empty() and _last_portrait_slot != "hide"
	_portrait.visible = true
	_portrait.size = DEFAULT_PORTRAIT_SIZE
	_portrait.pivot_offset = Vector2(DEFAULT_PORTRAIT_SIZE.x * 0.5, DEFAULT_PORTRAIT_SIZE.y)

	if _portrait_tween != null and _portrait_tween.is_valid():
		_portrait_tween.kill()

	if was_visible and _last_portrait_slot != slot:
		_portrait_tween = _host.create_tween()
		_portrait_tween.set_parallel(true)
		_portrait_tween.tween_property(_portrait, "position", target_pos, 0.42).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_portrait_tween.tween_property(_portrait, "scale", Vector2(p_scale, p_scale), 0.35).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	else:
		_portrait.position = target_pos
		_portrait.scale = Vector2(p_scale, p_scale)

	_last_portrait_slot = slot


func set_background_path(path: String, transition: String = "", duration: float = 0.4) -> void:
	var resolved: String = _parser.resolve_background_path(path) if _parser != null else path
	if resolved.is_empty() or resolved == _current_bg_path:
		return
	if not _bg_cache.has(resolved):
		var loaded_tex: Texture2D = load(resolved)
		if loaded_tex != null:
			_bg_cache[resolved] = loaded_tex
	if not _bg_cache.has(resolved):
		push_warning("[StageVisuals] Background not found: %s" % resolved)
		return

	_current_bg_path = resolved
	var next_tex: Texture2D = _bg_cache[resolved]
	if transition == "white_fade" and _bg_fade_rect != null:
		if _bg_fade_tween != null and _bg_fade_tween.is_valid():
			_bg_fade_tween.kill()
		var half: float = maxf(0.12, duration * 0.5)
		_bg_fade_tween = _host.create_tween()
		_bg_fade_tween.tween_property(_bg_fade_rect, "color:a", 0.92, half).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		_bg_fade_tween.tween_callback(func() -> void:
			_bg_rect.texture = next_tex
		)
		_bg_fade_tween.tween_property(_bg_fade_rect, "color:a", 0.0, half).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	else:
		_bg_rect.texture = next_tex
