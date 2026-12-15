extends Node3D

const LobbyScreenScript = preload("res://scripts/LobbyScreen.gd")
const GameArenaScript = preload("res://scripts/GameArena.gd")

var _ui_layer: CanvasLayer = null
var _lobby: Control = null
var _arena: Node3D = null
var _last_opts: Dictionary = {}
var _is_launching: bool = false

func _ready() -> void:
	_ui_layer = CanvasLayer.new()
	_ui_layer.layer = 10
	add_child(_ui_layer)
	_show_lobby()

func _clear_arena() -> void:
	if _arena != null and is_instance_valid(_arena):
		_arena.queue_free()
	_arena = null

func _clear_ui(keep_node: Node = null) -> void:
	for ch in _ui_layer.get_children():
		if keep_node != null and ch == keep_node:
			continue
		ch.queue_free()
	_lobby = null

func _show_lobby() -> void:
	_clear_arena()
	_clear_ui()
	_lobby = LobbyScreenScript.new()
	_ui_layer.add_child(_lobby)
	_lobby.connect("start_game_requested", Callable(self, "_launch_game"))

func _show_loading_overlay(theme_name: String) -> Control:
	var ov := ColorRect.new()
	ov.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ov.color = Color(0.04, 0.07, 0.16, 0.96)
	ov.z_index = 120
	ov.mouse_filter = Control.MOUSE_FILTER_STOP
	_ui_layer.add_child(ov)

	var cc := CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ov.add_child(cc)

	var lbl := Label.new()
	lbl.text = "🎲  MENYIAPKAN ARENA %s..." % theme_name.to_upper()
	lbl.add_theme_font_size_override("font_size", 24)
	lbl.add_theme_color_override("font_color", Color(1.0, 0.86, 0.24))
	cc.add_child(lbl)
	return ov

func _launch_game(opts: Dictionary) -> void:
	if _is_launching:
		return
	_is_launching = true
	_last_opts = opts.duplicate(true)
	var t_def: Dictionary = BoardThemes.get_theme(String(opts.get("theme_id", "candi_nusantara")))
	var ov: Control = _show_loading_overlay(String(t_def.get("name", "ULAR TANGGA")))
	await get_tree().process_frame
	await get_tree().process_frame
	if not is_inside_tree():
		_is_launching = false
		return

	_clear_ui(ov)
	_clear_arena()
	_arena = GameArenaScript.new()
	add_child(_arena)
	_arena.connect("exit_requested", Callable(self, "_show_lobby"))
	_arena.connect("restart_requested", Callable(self, "_on_restart"))
	_arena.call("setup_match", _last_opts)

	await get_tree().process_frame
	await get_tree().process_frame
	_is_launching = false
	if is_instance_valid(ov):
		var tw := create_tween()
		tw.tween_property(ov, "modulate:a", 0.0, 0.22)
		tw.finished.connect(func():
			if is_instance_valid(ov):
				ov.queue_free()
		)

func _on_restart() -> void:
	_launch_game(_last_opts)
