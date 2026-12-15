extends Node3D

signal exit_requested
signal restart_requested

var _theme: Dictionary = {}
var _turbo_mode: bool = false
var _player_count: int = 2
var _human_count: int = 1

var _players: Array[Dictionary] = []
var _pawns: Array[Node3D] = []
var _turn_idx: int = 0
var _six_streak: int = 0
var _is_busy: bool = false
var _game_over: bool = false

var _cam_pivot: Node3D = null
var _cam: Camera3D = null
var _cam_yaw: float = 0.0
var _cam_pitch: float = -52.0
var _cam_dist: float = 15.5
var _dragging_cam: bool = false
var _last_drag_pos: Vector2 = Vector2.ZERO

var _dice_node: Node3D = null
var _hud_layer: CanvasLayer = null
var _roll_btn: Button = null
var _turn_lbl: Label = null
var _banner_panel: PanelContainer = null
var _banner_lbl: Label = null
var _player_cards: Array[Dictionary] = []
var _win_modal: Control = null

func setup_match(opts: Dictionary) -> void:
	var theme_id: String = String(opts.get("theme_id", "candi_nusantara"))
	_theme = BoardThemes.get_theme(theme_id)
	_turbo_mode = bool(opts.get("turbo", false))
	_player_count = clampi(int(opts.get("players", 2)), 2, 4)
	_human_count = clampi(int(opts.get("humans", 1)), 1, _player_count)

	_build_environment()
	BoardBuilder3D.build_board(self, _theme, _turbo_mode)
	_build_players_and_pawns()
	_build_dice()
	_build_hud()
	_refresh_hud()
	_check_ai_turn()

func _build_environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = _theme["bg_color"] as Color
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.85, 0.90, 1.0)
	env.ambient_light_energy = 0.72
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52.0, 32.0, 0.0)
	sun.light_energy = 1.35
	add_child(sun)

	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-28.0, -145.0, 0.0)
	fill.light_energy = 0.45
	fill.light_color = _theme["accent"] as Color
	add_child(fill)

	_cam_pivot = Node3D.new()
	add_child(_cam_pivot)
	_cam = Camera3D.new()
	_cam.fov = 44.0
	_cam_pivot.add_child(_cam)
	_update_camera()

func _update_camera() -> void:
	if _cam == null or _cam_pivot == null:
		return
	var yaw_r: float = deg_to_rad(_cam_yaw)
	var pitch_r: float = deg_to_rad(_cam_pitch)
	var horiz: float = cos(pitch_r) * _cam_dist
	var cy: float = -sin(pitch_r) * _cam_dist
	_cam.position = Vector3(sin(yaw_r) * horiz, cy, cos(yaw_r) * horiz)
	_cam.look_at(Vector3(0.0, 0.2, 0.0), Vector3.UP)

func _build_players_and_pawns() -> void:
	_players.clear()
	_pawns.clear()
	for i in range(_player_count):
		var pal: Dictionary = BoardThemes.PLAYER_COLORS[i]
		var is_ai: bool = i >= _human_count
		var pname: String = ("Bot " + String(pal["name"])) if is_ai else ("Pemain " + str(i + 1))
		_players.append({
			"idx": i,
			"name": pname,
			"is_ai": is_ai,
			"tile": 1,
			"shield": false,
			"color": pal["main"] as Color,
			"dark": pal["dark"] as Color,
		})
		var pawn := BoardBuilder3D.build_pawn(pal["main"] as Color)
		pawn.position = _pawn_slot_pos(1, i)
		add_child(pawn)
		_pawns.append(pawn)

func _pawn_slot_pos(tile_num: int, player_idx: int) -> Vector3:
	var base: Vector3 = BoardBuilder3D.tile_to_world(tile_num, 0.04)
	var offsets: Array[Vector2] = [
		Vector2(-0.24, -0.24),
		Vector2(0.24, -0.24),
		Vector2(-0.24, 0.24),
		Vector2(0.24, 0.24),
	]
	var off: Vector2 = offsets[player_idx % 4]
	return Vector3(base.x + off.x, base.y, base.z + off.y)

func _build_dice() -> void:
	_dice_node = BoardBuilder3D.build_dice_3d()
	_dice_node.position = Vector3(0.0, 1.35, 0.0)
	_dice_node.visible = false
	add_child(_dice_node)

func _make_sb(bg: Color, border: Color, rad: int = 12, bw: int = 2) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(rad)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 7
	sb.content_margin_bottom = 7
	return sb

func _build_hud() -> void:
	_hud_layer = CanvasLayer.new()
	_hud_layer.layer = 15
	add_child(_hud_layer)

	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_layer.add_child(root)

	# TOP BAR
	var top_bar := HBoxContainer.new()
	top_bar.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top_bar.offset_left = 16
	top_bar.offset_right = -16
	top_bar.offset_top = 12
	top_bar.offset_bottom = 60
	top_bar.add_theme_constant_override("separation", 10)
	root.add_child(top_bar)

	var back_btn := Button.new()
	back_btn.text = "← LOBI"
	back_btn.focus_mode = Control.FOCUS_NONE
	back_btn.custom_minimum_size = Vector2(104, 42)
	back_btn.add_theme_font_size_override("font_size", 15)
	back_btn.add_theme_stylebox_override("normal", _make_sb(Color(0.08, 0.14, 0.28, 0.90), Color(0.36, 0.78, 1.0, 0.75), 12))
	back_btn.pressed.connect(func(): exit_requested.emit())
	top_bar.add_child(back_btn)

	var title_box := PanelContainer.new()
	title_box.add_theme_stylebox_override("panel", _make_sb(Color(0.05, 0.10, 0.22, 0.88), _theme["accent"] as Color, 14))
	top_bar.add_child(title_box)
	var mode_tag: String = "TURBO ⚡" if _turbo_mode else "KLASIK"
	var t_lbl := Label.new()
	t_lbl.text = "%s · %s" % [String(_theme["name"]).to_upper(), mode_tag]
	t_lbl.add_theme_font_size_override("font_size", 15)
	t_lbl.add_theme_color_override("font_color", Color(1.0, 0.92, 0.45))
	title_box.add_child(t_lbl)

	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_bar.add_child(sp)

	for cam_item in [["−", "out"], ["+", "in"], ["⟳ RESET", "reset"]]:
		var cb := Button.new()
		cb.text = String(cam_item[0])
		cb.focus_mode = Control.FOCUS_NONE
		cb.custom_minimum_size = Vector2(44 if String(cam_item[1]) != "reset" else 92, 42)
		cb.add_theme_font_size_override("font_size", 14)
		cb.add_theme_stylebox_override("normal", _make_sb(Color(0.07, 0.13, 0.26, 0.88), Color(0.45, 0.75, 1.0, 0.55), 10))
		var act: String = String(cam_item[1])
		cb.pressed.connect(func():
			if act == "in":
				_cam_dist = clampf(_cam_dist - 1.8, 9.5, 22.0)
			elif act == "out":
				_cam_dist = clampf(_cam_dist + 1.8, 9.5, 22.0)
			else:
				_cam_yaw = 0.0
				_cam_pitch = -52.0
				_cam_dist = 15.5
			_update_camera()
		)
		top_bar.add_child(cb)

	# LEFT PLAYER LIST
	var left_col := VBoxContainer.new()
	left_col.anchor_left = 0.0
	left_col.anchor_top = 0.0
	left_col.offset_left = 16
	left_col.offset_top = 74
	left_col.offset_right = 248
	left_col.add_theme_constant_override("separation", 8)
	left_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(left_col)

	_player_cards.clear()
	for p in _players:
		var pc := PanelContainer.new()
		pc.custom_minimum_size = Vector2(226, 54)
		left_col.add_child(pc)
		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 10)
		pc.add_child(hb)
		var dot := ColorRect.new()
		dot.custom_minimum_size = Vector2(14, 34)
		dot.color = p["color"] as Color
		hb.add_child(dot)
		var vb := VBoxContainer.new()
		vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hb.add_child(vb)
		var nl := Label.new()
		nl.text = String(p["name"])
		nl.add_theme_font_size_override("font_size", 14)
		vb.add_child(nl)
		var pl := Label.new()
		pl.text = "Petak 1 / 100"
		pl.add_theme_font_size_override("font_size", 12)
		pl.add_theme_color_override("font_color", Color(0.76, 0.88, 1.0))
		vb.add_child(pl)
		_player_cards.append({"panel": pc, "name_lbl": nl, "pos_lbl": pl})

	# CENTER EVENT BANNER
	_banner_panel = PanelContainer.new()
	_banner_panel.anchor_left = 0.5
	_banner_panel.anchor_right = 0.5
	_banner_panel.anchor_top = 0.0
	_banner_panel.offset_left = -220
	_banner_panel.offset_right = 220
	_banner_panel.offset_top = 74
	_banner_panel.offset_bottom = 122
	_banner_panel.visible = false
	_banner_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner_panel.add_theme_stylebox_override("panel", _make_sb(Color(0.05, 0.12, 0.26, 0.94), Color(1.0, 0.82, 0.24), 16, 2))
	root.add_child(_banner_panel)
	_banner_lbl = Label.new()
	_banner_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_banner_lbl.add_theme_font_size_override("font_size", 17)
	_banner_lbl.add_theme_color_override("font_color", Color(1.0, 0.96, 0.72))
	_banner_panel.add_child(_banner_lbl)

	# BOTTOM-RIGHT ROLL BUTTON + TURN INFO
	var bot_box := VBoxContainer.new()
	bot_box.anchor_left = 1.0
	bot_box.anchor_right = 1.0
	bot_box.anchor_top = 1.0
	bot_box.anchor_bottom = 1.0
	bot_box.offset_left = -264
	bot_box.offset_right = -18
	bot_box.offset_top = -120
	bot_box.offset_bottom = -18
	bot_box.add_theme_constant_override("separation", 6)
	root.add_child(bot_box)

	_turn_lbl = Label.new()
	_turn_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_turn_lbl.add_theme_font_size_override("font_size", 14)
	_turn_lbl.add_theme_color_override("font_color", Color(0.92, 0.96, 1.0))
	bot_box.add_child(_turn_lbl)

	_roll_btn = Button.new()
	_roll_btn.text = "🎲  LEMPAR DADU"
	_roll_btn.focus_mode = Control.FOCUS_NONE
	_roll_btn.custom_minimum_size = Vector2(246, 66)
	_roll_btn.add_theme_font_size_override("font_size", 20)
	_roll_btn.pressed.connect(_on_roll_pressed)
	bot_box.add_child(_roll_btn)

func _show_banner(msg: String, col: Color = Color(1.0, 0.84, 0.24)) -> void:
	if _banner_panel == null or _banner_lbl == null:
		return
	_banner_lbl.text = msg
	_banner_panel.add_theme_stylebox_override("panel", _make_sb(Color(0.05, 0.12, 0.26, 0.94), col, 16, 2))
	_banner_panel.visible = true
	_banner_panel.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_interval(1.6)
	tw.tween_property(_banner_panel, "modulate:a", 0.0, 0.35)
	tw.finished.connect(func():
		if is_instance_valid(_banner_panel):
			_banner_panel.visible = false
	)

func _refresh_hud() -> void:
	for i in range(_players.size()):
		var p: Dictionary = _players[i]
		var card: Dictionary = _player_cards[i]
		var is_active: bool = (i == _turn_idx and not _game_over)
		var pcol: Color = p["color"] as Color
		var pc: PanelContainer = card["panel"] as PanelContainer
		pc.add_theme_stylebox_override("panel", _make_sb(
			Color(0.08, 0.18, 0.36, 0.94) if is_active else Color(0.04, 0.09, 0.20, 0.78),
			pcol.lightened(0.25) if is_active else Color(0.30, 0.44, 0.68, 0.40),
			12,
			3 if is_active else 1
		))
		var shield_txt: String = " 🛡️" if bool(p["shield"]) else ""
		(card["name_lbl"] as Label).text = ("▶ " if is_active else "") + String(p["name"]) + shield_txt
		(card["pos_lbl"] as Label).text = "Petak %d / 100" % int(p["tile"])

	if _game_over:
		_roll_btn.disabled = true
		_turn_lbl.text = "Pertandingan Selesai!"
		return
	var cur: Dictionary = _players[_turn_idx]
	var ccol: Color = cur["color"] as Color
	var is_ai: bool = bool(cur["is_ai"])
	_turn_lbl.text = ("Giliran %s (AI)..." if is_ai else "Giliran %s") % String(cur["name"])
	_roll_btn.disabled = _is_busy or is_ai
	_roll_btn.text = "🤖 AI BERMAIN..." if is_ai else ("🎲  MENGOCOK..." if _is_busy else "🎲  LEMPAR DADU")
	_roll_btn.add_theme_stylebox_override("normal", _make_sb(ccol.darkened(0.10), Color(1.0, 0.94, 0.65), 18, 3))
	_roll_btn.add_theme_stylebox_override("hover", _make_sb(ccol, Color(1.0, 1.0, 1.0), 18, 3))
	_roll_btn.add_theme_stylebox_override("disabled", _make_sb(Color(0.18, 0.22, 0.32, 0.85), Color(0.40, 0.48, 0.62, 0.55), 18, 2))

func _check_ai_turn() -> void:
	if _game_over or _is_busy:
		return
	var cur: Dictionary = _players[_turn_idx]
	if bool(cur["is_ai"]):
		await get_tree().create_timer(0.65).timeout
		if is_inside_tree() and not _game_over and not _is_busy:
			_on_roll_pressed()

func _on_roll_pressed() -> void:
	if _is_busy or _game_over:
		return
	_is_busy = true
	_refresh_hud()

	var sfx: Node = get_node_or_null("/root/Sfx")
	if sfx != null and sfx.has_method("play_dice"):
		sfx.call("play_dice")

	var roll: int = randi_range(1, 6)
	await _animate_dice(roll)
	if not is_inside_tree():
		return

	var cur: Dictionary = _players[_turn_idx]
	var start_tile: int = int(cur["tile"])
	var pawn: Node3D = _pawns[_turn_idx]

	# Langkah maju petak demi petak (bounce-back jika melewati 100)
	var cur_t: int = start_tile
	var dir: int = 1
	for _s in range(roll):
		if cur_t >= 100:
			dir = -1
		cur_t += dir
		await _hop_pawn_to(pawn, cur_t, _turn_idx)
		if not is_inside_tree():
			return
		cur["tile"] = cur_t
		_refresh_hud()

	if dir == -1:
		_show_banner("Mantul dari 100 ke Petak %d!" % cur_t, Color(0.98, 0.72, 0.22))

	# Cek Menang tepat di 100
	if cur_t == 100:
		_game_over = true
		_is_busy = false
		_refresh_hud()
		if sfx != null and sfx.has_method("play_win"):
			sfx.call("play_win")
		_show_victory_modal(cur)
		return

	# Cek Tangga
	var ladders: Dictionary = _theme["ladders"] as Dictionary
	var snakes: Dictionary = _theme["snakes"] as Dictionary
	var stars: Array = _theme["stars"] as Array

	if ladders.has(cur_t):
		var dst: int = int(ladders[cur_t])
		_show_banner("🪜 NAIK TANGGA! %d → %d" % [cur_t, dst], Color(0.24, 0.94, 0.56))
		if sfx != null and sfx.has_method("play_ladder"):
			sfx.call("play_ladder")
		await _slide_pawn_to(pawn, dst, _turn_idx, 0.55)
		cur["tile"] = dst
		_refresh_hud()
	elif snakes.has(cur_t):
		var dst_s: int = int(snakes[cur_t])
		if bool(cur["shield"]):
			cur["shield"] = false
			_show_banner("🛡️ TAMENG MENANGKIS ULAR!", Color(0.30, 0.88, 1.0))
			if sfx != null and sfx.has_method("play_ladder"):
				sfx.call("play_ladder")
			_refresh_hud()
		else:
			_show_banner("🐍 DIGIGIT ULAR! %d → %d" % [cur_t, dst_s], Color(0.98, 0.30, 0.36))
			if sfx != null and sfx.has_method("play_snake"):
				sfx.call("play_snake")
			await _slide_pawn_to(pawn, dst_s, _turn_idx, 0.65)
			cur["tile"] = dst_s
			_refresh_hud()
	elif _turbo_mode and stars.has(cur_t):
		if not bool(cur["shield"]):
			cur["shield"] = true
			_show_banner("★ POWER-UP: TAMENG ANTI-ULAR! 🛡️", Color(0.32, 0.92, 1.0))
			if sfx != null and sfx.has_method("play_ladder"):
				sfx.call("play_ladder")
			_refresh_hud()
		else:
			var boost_dst: int = mini(99, cur_t + 3)
			_show_banner("⚡ TURBO BOOST +3 LANGKAH!", Color(1.0, 0.86, 0.22))
			await _slide_pawn_to(pawn, boost_dst, _turn_idx, 0.40)
			cur["tile"] = boost_dst
			_refresh_hud()

	# Aturan Bonus Lempar Dadu 6 (maks 2x beruntun)
	if roll == 6 and _six_streak < 2:
		_six_streak += 1
		_show_banner("🎲 DADU 6! BONUS LEMPAR LAGI!", Color(1.0, 0.86, 0.24))
	else:
		_six_streak = 0
		_turn_idx = (_turn_idx + 1) % _players.size()

	_is_busy = false
	_refresh_hud()
	_check_ai_turn()

func _animate_dice(roll: int) -> void:
	if _dice_node == null:
		return
	_dice_node.visible = true
	_dice_node.position = Vector3(0.0, 3.2, 0.0)
	var target_rot: Vector3 = _dice_face_rotation(roll)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(_dice_node, "position:y", 1.15, 0.45).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	tw.tween_property(_dice_node, "rotation_degrees", target_rot + Vector3(360.0, 540.0, 360.0), 0.45).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	await tw.finished
	_dice_node.rotation_degrees = target_rot
	await get_tree().create_timer(0.30).timeout
	if is_instance_valid(_dice_node):
		_dice_node.visible = false

func _dice_face_rotation(val: int) -> Vector3:
	match val:
		1:
			return Vector3(0.0, 0.0, 0.0)
		2:
			return Vector3(-90.0, 0.0, 0.0)
		3:
			return Vector3(0.0, 0.0, 90.0)
		4:
			return Vector3(0.0, 0.0, -90.0)
		5:
			return Vector3(90.0, 0.0, 0.0)
		_:
			return Vector3(180.0, 0.0, 0.0)

func _hop_pawn_to(pawn: Node3D, tile_num: int, pidx: int) -> void:
	var sfx: Node = get_node_or_null("/root/Sfx")
	if sfx != null and sfx.has_method("play_hop"):
		sfx.call("play_hop")
	var start_p: Vector3 = pawn.position
	var end_p: Vector3 = _pawn_slot_pos(tile_num, pidx)
	var mid_p: Vector3 = (start_p + end_p) * 0.5 + Vector3(0.0, 0.55, 0.0)
	var tw := create_tween()
	tw.tween_property(pawn, "position", mid_p, 0.09).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(pawn, "position", end_p, 0.09).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await tw.finished

func _slide_pawn_to(pawn: Node3D, tile_num: int, pidx: int, dur: float) -> void:
	var end_p: Vector3 = _pawn_slot_pos(tile_num, pidx)
	var tw := create_tween()
	tw.tween_property(pawn, "position", end_p, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tw.finished

func _show_victory_modal(winner: Dictionary) -> void:
	if _win_modal != null and is_instance_valid(_win_modal):
		_win_modal.queue_free()
	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.02, 0.04, 0.12, 0.78)
	_hud_layer.add_child(dim)
	_win_modal = dim

	var cc := CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.add_child(cc)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(440, 0)
	card.add_theme_stylebox_override("panel", _make_sb(Color(0.06, 0.13, 0.28, 0.96), Color(1.0, 0.84, 0.24), 22, 3))
	cc.add_child(card)

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 14)
	card.add_child(vb)

	var crown := Label.new()
	crown.text = "👑 KEMENANGAN! 👑"
	crown.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	crown.add_theme_font_size_override("font_size", 26)
	crown.add_theme_color_override("font_color", Color(1.0, 0.86, 0.24))
	vb.add_child(crown)

	var wlbl := Label.new()
	wlbl.text = "%s Mencapai Petak 100!" % String(winner["name"])
	wlbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	wlbl.add_theme_font_size_override("font_size", 18)
	vb.add_child(wlbl)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 12)
	vb.add_child(btn_row)

	var again_btn := Button.new()
	again_btn.text = "🔄 MAIN LAGI"
	again_btn.focus_mode = Control.FOCUS_NONE
	again_btn.custom_minimum_size = Vector2(170, 48)
	again_btn.add_theme_font_size_override("font_size", 16)
	again_btn.add_theme_stylebox_override("normal", _make_sb(Color(0.14, 0.70, 0.42), Color(0.65, 1.0, 0.80), 14, 2))
	again_btn.pressed.connect(func(): restart_requested.emit())
	btn_row.add_child(again_btn)

	var lobby_btn := Button.new()
	lobby_btn.text = "🏠 KE LOBI"
	lobby_btn.focus_mode = Control.FOCUS_NONE
	lobby_btn.custom_minimum_size = Vector2(170, 48)
	lobby_btn.add_theme_font_size_override("font_size", 16)
	lobby_btn.add_theme_stylebox_override("normal", _make_sb(Color(0.14, 0.34, 0.72), Color(0.45, 0.82, 1.0), 14, 2))
	lobby_btn.pressed.connect(func(): exit_requested.emit())
	btn_row.add_child(lobby_btn)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var te := event as InputEventScreenTouch
		_dragging_cam = te.pressed
		_last_drag_pos = te.position
	elif event is InputEventScreenDrag:
		var de := event as InputEventScreenDrag
		_cam_yaw -= de.relative.x * 0.35
		_cam_pitch = clampf(_cam_pitch - de.relative.y * 0.25, -78.0, -24.0)
		_update_camera()
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			_dragging_cam = mb.pressed
			_last_drag_pos = mb.position
		elif mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			_cam_dist = clampf(_cam_dist - 1.0, 9.5, 22.0)
			_update_camera()
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			_cam_dist = clampf(_cam_dist + 1.0, 9.5, 22.0)
			_update_camera()
	elif event is InputEventMouseMotion and _dragging_cam:
		var mm := event as InputEventMouseMotion
		_cam_yaw -= mm.relative.x * 0.35
		_cam_pitch = clampf(_cam_pitch - mm.relative.y * 0.25, -78.0, -24.0)
		_update_camera()
