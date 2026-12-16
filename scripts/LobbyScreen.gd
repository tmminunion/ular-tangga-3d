extends Control

signal start_game_requested(opts: Dictionary)

var _sel_theme: String = "menara_kota"
var _sel_players: int = 2
var _sel_pass_play: bool = false
var _sel_turbo: bool = true

var _theme_btns: Dictionary = {}
var _player_btns: Dictionary = {}
var _mode_btns: Dictionary = {}
var _rule_btns: Dictionary = {}

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	_refresh_selection()

func _make_sb(bg: Color, border: Color, rad: int = 14, bw: int = 2) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(rad)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	return sb

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.05, 0.09, 0.20, 1.0)
	add_child(bg)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 20)
	add_child(margin)

	var root := VBoxContainer.new()
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_theme_constant_override("separation", 16)
	margin.add_child(root)

	# HEADER
	var hdr := HBoxContainer.new()
	hdr.alignment = BoxContainer.ALIGNMENT_CENTER
	hdr.add_theme_constant_override("separation", 12)
	root.add_child(hdr)

	var title_box := VBoxContainer.new()
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(title_box)

	var title := Label.new()
	title.text = "🐍  ULAR TANGGA 3D NUSANTARA  🪜"
	title.add_theme_font_size_override("font_size", 30)
	title.add_theme_color_override("font_color", Color(1.0, 0.86, 0.24))
	title_box.add_child(title)

	var sub := Label.new()
	sub.text = "Papan 3D Interaktif 360° · Tangga & Ular Animasi · Solo AI & Pass & Play"
	sub.add_theme_font_size_override("font_size", 14)
	sub.add_theme_color_override("font_color", Color(0.72, 0.86, 1.0))
	title_box.add_child(sub)

	var mute_btn := Button.new()
	mute_btn.text = "🔊 SUARA"
	mute_btn.focus_mode = Control.FOCUS_NONE
	mute_btn.custom_minimum_size = Vector2(124, 44)
	mute_btn.add_theme_font_size_override("font_size", 14)
	mute_btn.add_theme_stylebox_override("normal", _make_sb(Color(0.09, 0.17, 0.34), Color(0.32, 0.78, 1.0, 0.70), 12))
	mute_btn.pressed.connect(func():
		var sfx: Node = get_node_or_null("/root/Sfx")
		if sfx != null:
			sfx.muted = not bool(sfx.muted)
			mute_btn.text = "🔇 BISU" if bool(sfx.muted) else "🔊 SUARA"
	)
	hdr.add_child(mute_btn)

	# BODY 2 KOLOM
	var body := HBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 18)
	root.add_child(body)

	# KOLOM KIRI: PILIH TEMA PAPAN 3D (GRID 2x2)
	var left_panel := PanelContainer.new()
	left_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_panel.size_flags_stretch_ratio = 1.25
	left_panel.add_theme_stylebox_override("panel", _make_sb(Color(0.06, 0.12, 0.25, 0.92), Color(0.24, 0.68, 1.0, 0.45), 18, 2))
	body.add_child(left_panel)

	var l_vb := VBoxContainer.new()
	l_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l_vb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	l_vb.add_theme_constant_override("separation", 12)
	left_panel.add_child(l_vb)

	var l_hdr := Label.new()
	l_hdr.text = "PILIH ARENA 3D (MENARA & PAPAN KLASIK)"
	l_hdr.add_theme_font_size_override("font_size", 16)
	l_hdr.add_theme_color_override("font_color", Color(1.0, 0.86, 0.28))
	l_vb.add_child(l_hdr)

	_theme_btns.clear()

	# Kartu UNGGULAN lebar penuh untuk Menara 3D
	var featured_t: Dictionary = BoardThemes.THEMES[0]
	var ft_id: String = String(featured_t["id"])
	var ft_btn := Button.new()
	ft_btn.focus_mode = Control.FOCUS_NONE
	ft_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ft_btn.custom_minimum_size = Vector2(0, 94)
	ft_btn.text = "🏢  %s  [UNGGULAN · 10 LANTAI]\n%s" % [String(featured_t["name"]).to_upper(), String(featured_t["subtitle"])]
	ft_btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ft_btn.add_theme_font_size_override("font_size", 16)
	ft_btn.pressed.connect(func():
		_sel_theme = ft_id
		_play_click()
		_refresh_selection()
	)
	l_vb.add_child(ft_btn)
	_theme_btns[ft_id] = ft_btn

	var flat_lbl := Label.new()
	flat_lbl.text = "🎲  PAPAN KLASIK 10×10 (100 PETAK)"
	flat_lbl.add_theme_font_size_override("font_size", 13)
	flat_lbl.add_theme_color_override("font_color", Color(0.76, 0.88, 1.0))
	l_vb.add_child(flat_lbl)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	l_vb.add_child(grid)

	for i in range(1, BoardThemes.THEMES.size()):
		var t: Dictionary = BoardThemes.THEMES[i]
		var tid: String = String(t["id"])
		var btn := Button.new()
		btn.focus_mode = Control.FOCUS_NONE
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.size_flags_vertical = Control.SIZE_EXPAND_FILL
		btn.text = "%s\n%s" % [String(t["name"]).to_upper(), String(t["subtitle"])]
		btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		btn.add_theme_font_size_override("font_size", 14)
		btn.pressed.connect(func():
			_sel_theme = tid
			_play_click()
			_refresh_selection()
		)
		grid.add_child(btn)
		_theme_btns[tid] = btn

	# KOLOM KANAN: PENGATURAN PERTANDINGAN + CTA MULAI
	var right_panel := PanelContainer.new()
	right_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_panel.size_flags_stretch_ratio = 0.85
	right_panel.add_theme_stylebox_override("panel", _make_sb(Color(0.06, 0.12, 0.25, 0.92), Color(1.0, 0.82, 0.24, 0.55), 18, 2))
	body.add_child(right_panel)

	var r_vb := VBoxContainer.new()
	r_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r_vb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	r_vb.add_theme_constant_override("separation", 14)
	right_panel.add_child(r_vb)

	var r_hdr := Label.new()
	r_hdr.text = "PENGATURAN MAIN"
	r_hdr.add_theme_font_size_override("font_size", 16)
	r_hdr.add_theme_color_override("font_color", Color(1.0, 0.86, 0.28))
	r_vb.add_child(r_hdr)

	# Jumlah Pemain
	r_vb.add_child(_section_label("Jumlah Pemain"))
	var p_row := HBoxContainer.new()
	p_row.add_theme_constant_override("separation", 8)
	r_vb.add_child(p_row)
	_player_btns.clear()
	for cnt in [2, 3, 4]:
		var pb := Button.new()
		pb.text = "%d PEMAIN" % cnt
		pb.focus_mode = Control.FOCUS_NONE
		pb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pb.custom_minimum_size = Vector2(0, 44)
		pb.add_theme_font_size_override("font_size", 14)
		var cap_cnt: int = cnt
		pb.pressed.connect(func():
			_sel_players = cap_cnt
			_play_click()
			_refresh_selection()
		)
		p_row.add_child(pb)
		_player_btns[cnt] = pb

	# Mode Lawan
	r_vb.add_child(_section_label("Mode Lawan"))
	var m_row := HBoxContainer.new()
	m_row.add_theme_constant_override("separation", 8)
	r_vb.add_child(m_row)
	_mode_btns.clear()
	for m_item in [[false, "🤖 Solo vs AI"], [true, "👥 Pass & Play (1 HP)"]]:
		var mb := Button.new()
		mb.text = String(m_item[1])
		mb.focus_mode = Control.FOCUS_NONE
		mb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		mb.custom_minimum_size = Vector2(0, 44)
		mb.add_theme_font_size_override("font_size", 14)
		var cap_pp: bool = bool(m_item[0])
		mb.pressed.connect(func():
			_sel_pass_play = cap_pp
			_play_click()
			_refresh_selection()
		)
		m_row.add_child(mb)
		_mode_btns[cap_pp] = mb

	# Aturan Power-Up
	r_vb.add_child(_section_label("Aturan Permainan"))
	var rule_row := HBoxContainer.new()
	rule_row.add_theme_constant_override("separation", 8)
	r_vb.add_child(rule_row)
	_rule_btns.clear()
	for r_item in [[true, "⚡ Turbo (Tameng & Boost)"], [false, "🎲 Klasik Murni"]]:
		var rb := Button.new()
		rb.text = String(r_item[1])
		rb.focus_mode = Control.FOCUS_NONE
		rb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rb.custom_minimum_size = Vector2(0, 44)
		rb.add_theme_font_size_override("font_size", 14)
		var cap_t: bool = bool(r_item[0])
		rb.pressed.connect(func():
			_sel_turbo = cap_t
			_play_click()
			_refresh_selection()
		)
		rule_row.add_child(rb)
		_rule_btns[cap_t] = rb

	var sp := Control.new()
	sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	r_vb.add_child(sp)

	var play_btn := Button.new()
	play_btn.text = "🎲  MULAI MAIN SEKARANG"
	play_btn.focus_mode = Control.FOCUS_NONE
	play_btn.custom_minimum_size = Vector2(0, 62)
	play_btn.add_theme_font_size_override("font_size", 20)
	play_btn.add_theme_color_override("font_color", Color(0.06, 0.10, 0.22))
	play_btn.add_theme_stylebox_override("normal", _make_sb(Color(1.0, 0.80, 0.18), Color(1.0, 0.96, 0.72), 16, 3))
	play_btn.add_theme_stylebox_override("hover", _make_sb(Color(1.0, 0.88, 0.34), Color(1.0, 1.0, 1.0), 16, 3))
	play_btn.pressed.connect(func():
		_play_click()
		start_game_requested.emit({
			"theme_id": _sel_theme,
			"players": _sel_players,
			"humans": _sel_players if _sel_pass_play else 1,
			"turbo": _sel_turbo,
		})
	)
	r_vb.add_child(play_btn)

func _section_label(txt: String) -> Label:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", 13)
	l.add_theme_color_override("font_color", Color(0.76, 0.88, 1.0))
	return l

func _play_click() -> void:
	var sfx: Node = get_node_or_null("/root/Sfx")
	if sfx != null and sfx.has_method("play_click"):
		sfx.call("play_click")

func _refresh_selection() -> void:
	for t in BoardThemes.THEMES:
		var tid: String = String(t["id"])
		var btn: Button = _theme_btns.get(tid, null) as Button
		if btn == null:
			continue
		var acc: Color = t["accent"] as Color
		var active: bool = (tid == _sel_theme)
		btn.add_theme_stylebox_override("normal", _make_sb(
			(t["frame_color"] as Color).lightened(0.12) if active else Color(0.08, 0.14, 0.28, 0.85),
			acc if active else Color(0.28, 0.42, 0.65, 0.45),
			14,
			3 if active else 1
		))

	for k in _player_btns.keys():
		var pb: Button = _player_btns[k] as Button
		var active: bool = (int(k) == _sel_players)
		pb.add_theme_stylebox_override("normal", _make_sb(
			Color(0.16, 0.48, 0.92) if active else Color(0.09, 0.16, 0.32),
			Color(0.45, 0.90, 1.0) if active else Color(0.30, 0.44, 0.68, 0.45),
			12,
			2 if active else 1
		))

	for k in _mode_btns.keys():
		var mb: Button = _mode_btns[k] as Button
		var active: bool = (bool(k) == _sel_pass_play)
		mb.add_theme_stylebox_override("normal", _make_sb(
			Color(0.16, 0.48, 0.92) if active else Color(0.09, 0.16, 0.32),
			Color(0.45, 0.90, 1.0) if active else Color(0.30, 0.44, 0.68, 0.45),
			12,
			2 if active else 1
		))

	for k in _rule_btns.keys():
		var rb: Button = _rule_btns[k] as Button
		var active: bool = (bool(k) == _sel_turbo)
		rb.add_theme_stylebox_override("normal", _make_sb(
			Color(0.14, 0.64, 0.42) if active else Color(0.09, 0.16, 0.32),
			Color(0.45, 1.0, 0.72) if active else Color(0.30, 0.44, 0.68, 0.45),
			12,
			2 if active else 1
		))
