extends RefCounted
class_name TowerBuilder3D

const FLOORS: int = 10
const COLS: int = 5
const MAX_TILE: int = 50
const FLOOR_H: float = 1.62
const TILE_STEP_X: float = 1.50
const TOWER_W: float = 8.40
const TOWER_D: float = 4.20
const BALCONY_Z: float = 2.45

# Warna plang nomor lantai 1..10 sesuai referensi Menara Ular Tangga
const FLOOR_BADGE_COLORS: Array[Color] = [
	Color(0.32, 0.78, 0.22), # 1 Hijau
	Color(0.18, 0.36, 0.90), # 2 Biru Royal
	Color(0.54, 0.24, 0.90), # 3 Ungu
	Color(0.42, 0.84, 0.16), # 4 Hijau Limau
	Color(0.14, 0.58, 0.96), # 5 Biru Langit
	Color(0.96, 0.48, 0.10), # 6 Oranye
	Color(0.38, 0.82, 0.18), # 7 Hijau Cerah
	Color(0.16, 0.56, 0.95), # 8 Biru Cerah
	Color(0.54, 0.24, 0.90), # 9 Ungu
	Color(0.98, 0.74, 0.10), # 10 Emas
]

static func tile_to_floor(tile_num: int) -> int:
	var idx: int = clampi(tile_num, 1, MAX_TILE) - 1
	return (idx / COLS) + 1

static func tile_to_world(tile_num: int, y_offset: float = 0.0) -> Vector3:
	var idx: int = clampi(tile_num, 1, MAX_TILE) - 1
	var fl: int = idx / COLS
	var c_raw: int = idx % COLS
	var c: int = c_raw if (fl % 2 == 0) else (COLS - 1 - c_raw)
	var wx: float = -3.0 + float(c) * TILE_STEP_X
	var wy: float = 0.28 + float(fl) * FLOOR_H + y_offset
	return Vector3(wx, wy, BALCONY_Z)

# Jalur kurva spiral merah-kuning di sisi kanan gedung saat pion meluncur turun
static func sample_slide_point(from_pos: Vector3, to_pos: Vector3, t: float) -> Vector3:
	var u: float = clampf(t, 0.0, 1.0)
	if u < 0.16:
		var k: float = u / 0.16
		var entry := Vector3(5.35, from_pos.y + 0.15, 2.2)
		return from_pos.lerp(entry, k)
	elif u > 0.84:
		var k2: float = (u - 0.84) / 0.16
		var exit_p := Vector3(5.25, to_pos.y + 0.20, 2.35)
		return exit_p.lerp(to_pos, k2)
	else:
		var k_mid: float = (u - 0.16) / 0.68
		var sy: float = lerpf(from_pos.y + 0.15, to_pos.y + 0.20, k_mid)
		var ang: float = k_mid * TAU * 1.25
		var sx: float = 5.45 + cos(ang) * 1.15
		var sz: float = 1.65 + sin(ang) * 1.45
		return Vector3(sx, sy, sz)

static func _make_mat(col: Color, rough: float = 0.45, metal: float = 0.10, emit_strength: float = 0.0, alpha: float = 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(col.r, col.g, col.b, alpha)
	m.roughness = rough
	m.metallic = metal
	if alpha < 0.99:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if emit_strength > 0.0:
		m.emission_enabled = true
		m.emission = col
		m.emission_energy_multiplier = emit_strength
	return m

static func _add_box(parent: Node3D, sz: Vector3, pos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var bm := BoxMesh.new()
	bm.size = sz
	var mi := MeshInstance3D.new()
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi

static func _add_cyl(parent: Node3D, r_top: float, r_bot: float, h: float, pos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var cm := CylinderMesh.new()
	cm.top_radius = r_top
	cm.bottom_radius = r_bot
	cm.height = h
	cm.radial_segments = 14
	var mi := MeshInstance3D.new()
	mi.mesh = cm
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi

static func build_tower(parent: Node3D, theme: Dictionary, turbo_mode: bool) -> void:
	var root := Node3D.new()
	root.name = "TowerRoot"
	parent.add_child(root)

	_build_plaza_and_entrance(root)
	_build_tower_structure(root, theme, turbo_mode)
	_build_crown_header(root)
	_build_left_grand_stairs(root)
	_build_right_spiral_slide(root)
	_build_ladders(root, theme)
	_build_scenery(root)

static func _build_plaza_and_entrance(root: Node3D) -> void:
	var plaza_mat := _make_mat(Color(0.92, 0.86, 0.78), 0.72, 0.02)
	var border_mat := _make_mat(Color(0.76, 0.78, 0.84), 0.60, 0.08)
	var carpet_mat := _make_mat(Color(0.88, 0.14, 0.18), 0.65, 0.05)
	var gold_mat := _make_mat(Color(1.0, 0.78, 0.18), 0.25, 0.65, 0.15)
	var blue_gate_mat := _make_mat(Color(0.10, 0.42, 0.90), 0.28, 0.25, 0.14)

	# Lantai plaza luas
	_add_box(root, Vector3(38.0, 0.40, 26.0), Vector3(0.0, -0.22, 2.0), plaza_mat)
	_add_box(root, Vector3(16.0, 0.10, 10.0), Vector3(0.0, 0.02, 1.5), border_mat)

	# Karpet merah START bertangga di depan pintu masuk
	for s in range(5):
		var sy: float = 0.06 + float(s) * 0.06
		var sz: float = 5.2 - float(s) * 0.36
		_add_box(root, Vector3(2.8, 0.12, 0.42), Vector3(0.0, sy, sz), carpet_mat)
	# Pagar emas kiri-kanan karpet merah
	for sx in [-1.55, 1.55]:
		_add_box(root, Vector3(0.22, 0.48, 2.1), Vector3(sx, 0.30, 4.4), gold_mat, Vector3(-12.0, 0.0, 0.0))

	# Gerbang START biru berbingkai emas
	_add_box(root, Vector3(4.2, 0.95, 0.38), Vector3(0.0, 0.66, 3.25), blue_gate_mat)
	_add_box(root, Vector3(4.42, 0.14, 0.46), Vector3(0.0, 1.16, 3.25), gold_mat)
	_add_box(root, Vector3(4.42, 0.10, 0.46), Vector3(0.0, 0.16, 3.25), gold_mat)

	var start_lbl := Label3D.new()
	start_lbl.text = "★  START  ★"
	start_lbl.font_size = 54
	start_lbl.pixel_size = 0.011
	start_lbl.modulate = Color(1.0, 0.98, 0.88)
	start_lbl.outline_size = 10
	start_lbl.outline_modulate = Color(0.05, 0.14, 0.42)
	start_lbl.position = Vector3(0.0, 0.66, 3.48)
	root.add_child(start_lbl)

	# 2 Banner tiang "ULAR TANGGA" di kiri & kanan depan
	var pole_mat := _make_mat(Color(0.76, 0.82, 0.90), 0.30, 0.65)
	var banner_mat := _make_mat(Color(0.08, 0.36, 0.84), 0.35, 0.12)
	for bx in [-6.4, 6.4]:
		var b_node := Node3D.new()
		b_node.position = Vector3(bx, 0.0, 5.2)
		root.add_child(b_node)
		_add_cyl(b_node, 0.09, 0.11, 3.6, Vector3(0.0, 1.8, 0.0), pole_mat)
		_add_box(b_node, Vector3(1.55, 0.10, 0.10), Vector3(0.0, 3.25, 0.0), gold_mat)
		_add_box(b_node, Vector3(1.42, 2.15, 0.08), Vector3(0.0, 2.12, 0.0), banner_mat)
		_add_box(b_node, Vector3(1.50, 0.08, 0.10), Vector3(0.0, 1.02, 0.0), gold_mat)
		var blbl := Label3D.new()
		blbl.text = "👑\nULAR\nTANGGA\n🎲"
		blbl.font_size = 36
		blbl.pixel_size = 0.0085
		blbl.modulate = Color(1.0, 0.90, 0.28)
		blbl.outline_size = 7
		blbl.outline_modulate = Color(0.04, 0.12, 0.36)
		blbl.position = Vector3(0.0, 2.12, 0.08)
		b_node.add_child(blbl)

static func _build_tower_structure(root: Node3D, theme: Dictionary, turbo_mode: bool) -> void:
	var slab_mat := _make_mat(Color(0.92, 0.86, 0.78), 0.45, 0.08)
	var trim_mat := _make_mat(Color(0.78, 0.70, 0.60), 0.48, 0.12)
	var pillar_mat := _make_mat(Color(0.86, 0.80, 0.74), 0.42, 0.10)
	var core_mat := _make_mat(Color(0.95, 0.76, 0.48), 0.55, 0.05, 0.32)
	var glass_mat := _make_mat(Color(0.18, 0.52, 0.88), 0.12, 0.25, 0.06, 0.56)
	var rail_glass := _make_mat(Color(0.28, 0.72, 0.98), 0.12, 0.20, 0.08, 0.42)
	var gold_rail := _make_mat(Color(0.98, 0.78, 0.22), 0.25, 0.65)

	var total_h: float = float(FLOORS) * FLOOR_H + 0.5
	# Inti gedung hangat di belakang kaca
	_add_box(root, Vector3(TOWER_W - 0.6, total_h, TOWER_D - 0.9), Vector3(0.0, total_h * 0.5, -0.35), core_mat)
	# Dinding kaca depan gedung
	_add_box(root, Vector3(TOWER_W - 0.3, total_h, 0.14), Vector3(0.0, total_h * 0.5, 1.55), glass_mat)

	# 4 Pilar vertikal kokoh kiri-kanan fasad
	for px in [-TOWER_W * 0.5 + 0.18, -1.65, 1.65, TOWER_W * 0.5 - 0.18]:
		_add_box(root, Vector3(0.32, total_h + 0.2, 0.32), Vector3(px, total_h * 0.5, 1.72), pillar_mat)

	var ladders: Dictionary = theme["ladders"] as Dictionary
	var snakes: Dictionary = theme["snakes"] as Dictionary
	var stars: Array = theme["stars"] as Array

	var mat_a := _make_mat(theme["tile_a"] as Color, 0.42, 0.06)
	var mat_b := _make_mat(theme["tile_b"] as Color, 0.42, 0.06)
	var mat_finish := _make_mat(Color(1.0, 0.82, 0.16), 0.20, 0.60, 0.40)
	var mat_lad := _make_mat(Color(0.34, 0.82, 0.38), 0.35, 0.18, 0.18)
	var mat_snk := _make_mat(Color(0.94, 0.24, 0.20), 0.32, 0.18, 0.20)
	var mat_star := _make_mat(Color(1.0, 0.82, 0.18), 0.25, 0.45, 0.32)

	var tile_box := BoxMesh.new()
	tile_box.size = Vector3(1.26, 0.10, 1.05)

	# Bangun 10 lantai balkon + plang angka warna-warni + ubin petak
	for fl in range(FLOORS):
		var fy: float = 0.15 + float(fl) * FLOOR_H
		# Pelat balkon lantai
		_add_box(root, Vector3(TOWER_W + 0.85, 0.24, TOWER_D + 1.55), Vector3(0.0, fy, 0.45), slab_mat)
		_add_box(root, Vector3(TOWER_W + 0.94, 0.09, TOWER_D + 1.64), Vector3(0.0, fy - 0.09, 0.45), trim_mat)

		# Pagar kaca tipis di tepi depan balkon (kiri & kanan plang nomor)
		_add_box(root, Vector3(3.35, 0.42, 0.06), Vector3(-2.65, fy + 0.33, 3.04), rail_glass)
		_add_box(root, Vector3(3.35, 0.42, 0.06), Vector3(2.65, fy + 0.33, 3.04), rail_glass)
		_add_box(root, Vector3(TOWER_W + 0.72, 0.06, 0.09), Vector3(0.0, fy + 0.56, 3.04), gold_rail)

		# Plang Nomor Lantai 1..10 Warna-Warni besar di tengah fasad
		var badge_col: Color = FLOOR_BADGE_COLORS[fl % FLOOR_BADGE_COLORS.size()]
		var badge_mat := _make_mat(badge_col, 0.26, 0.18, 0.18)
		_add_box(root, Vector3(1.18, 1.02, 0.20), Vector3(0.0, fy + 0.72, 3.12), badge_mat)
		var fl_lbl := Label3D.new()
		fl_lbl.text = str(fl + 1)
		fl_lbl.font_size = 76
		fl_lbl.pixel_size = 0.011
		fl_lbl.modulate = Color(1.0, 1.0, 1.0)
		fl_lbl.outline_size = 12
		fl_lbl.outline_modulate = Color(0.06, 0.08, 0.16)
		fl_lbl.position = Vector3(0.0, fy + 0.72, 3.25)
		root.add_child(fl_lbl)

		# 5 Ubin petak di atas balkon lantai ini
		for c_raw in range(COLS):
			var tile_num: int = fl * COLS + c_raw + 1
			var pos: Vector3 = tile_to_world(tile_num, 0.0)
			var mi := MeshInstance3D.new()
			mi.mesh = tile_box
			mi.position = Vector3(pos.x, pos.y - 0.05, pos.z)
			if tile_num == MAX_TILE:
				mi.material_override = mat_finish
			elif ladders.has(tile_num):
				mi.material_override = mat_lad
			elif snakes.has(tile_num):
				mi.material_override = mat_snk
			elif turbo_mode and stars.has(tile_num):
				mi.material_override = mat_star
			else:
				mi.material_override = mat_a if ((fl + c_raw) % 2 == 0) else mat_b
			root.add_child(mi)

			# Label nomor petak kecil menghadap depan+atas agar mudah dibaca
			var tlbl := Label3D.new()
			if tile_num == MAX_TILE:
				tlbl.text = "50👑"
			elif turbo_mode and stars.has(tile_num):
				tlbl.text = "★%d" % tile_num
			else:
				tlbl.text = str(tile_num)
			tlbl.font_size = 38
			tlbl.pixel_size = 0.0085
			tlbl.modulate = Color(1.0, 0.98, 0.85) if (tile_num == MAX_TILE or ladders.has(tile_num) or snakes.has(tile_num)) else Color(0.12, 0.16, 0.26)
			tlbl.outline_size = 7
			tlbl.outline_modulate = Color(0.05, 0.08, 0.16, 0.85)
			tlbl.rotation_degrees = Vector3(-58.0, 0.0, 0.0)
			tlbl.position = Vector3(pos.x, pos.y + 0.05, pos.z + 0.20)
			root.add_child(tlbl)

	# Pelat atap lantai 10
	var roof_y: float = 0.15 + float(FLOORS) * FLOOR_H
	_add_box(root, Vector3(TOWER_W + 1.0, 0.36, TOWER_D + 1.65), Vector3(0.0, roof_y, 0.45), gold_rail)

static func _build_crown_header(root: Node3D) -> void:
	var base_y: float = 0.35 + float(FLOORS) * FLOOR_H
	var gold_mat := _make_mat(Color(1.0, 0.78, 0.14), 0.22, 0.68, 0.22)
	var royal_mat := _make_mat(Color(0.24, 0.16, 0.62), 0.32, 0.22, 0.18)
	var star_mat := _make_mat(Color(1.0, 0.86, 0.18), 0.20, 0.55, 0.45)

	# Kubah & papan plang utama "ULAR TANGGA"
	_add_box(root, Vector3(7.6, 2.35, 1.15), Vector3(0.0, base_y + 1.25, 1.35), gold_mat)
	_add_box(root, Vector3(7.0, 1.95, 1.25), Vector3(0.0, base_y + 1.25, 1.42), royal_mat)

	# Menara kubah kecil kiri-kanan atap
	for sx in [-4.15, 4.15]:
		_add_cyl(root, 0.65, 0.78, 1.8, Vector3(sx, base_y + 0.9, 1.25), gold_mat)
		_add_cyl(root, 0.08, 0.65, 0.7, Vector3(sx, base_y + 2.1, 1.25), star_mat)

	var lbl_ular := Label3D.new()
	lbl_ular.text = "ULAR"
	lbl_ular.font_size = 96
	lbl_ular.pixel_size = 0.013
	lbl_ular.modulate = Color(1.0, 0.84, 0.16)
	lbl_ular.outline_size = 14
	lbl_ular.outline_modulate = Color(0.12, 0.10, 0.34)
	lbl_ular.position = Vector3(0.0, base_y + 1.72, 2.12)
	root.add_child(lbl_ular)

	var lbl_tangga := Label3D.new()
	lbl_tangga.text = "TANGGA"
	lbl_tangga.font_size = 86
	lbl_tangga.pixel_size = 0.012
	lbl_tangga.modulate = Color(0.94, 0.98, 1.0)
	lbl_tangga.outline_size = 14
	lbl_tangga.outline_modulate = Color(0.10, 0.22, 0.64)
	lbl_tangga.position = Vector3(0.0, base_y + 0.82, 2.12)
	root.add_child(lbl_tangga)

	# Dadu 3D raksasa miring di puncak tengah
	var top_dice: Node3D = BoardBuilder3D.build_dice_3d()
	top_dice.scale = Vector3(1.55, 1.55, 1.55)
	top_dice.position = Vector3(0.0, base_y + 3.05, 1.55)
	top_dice.rotation_degrees = Vector3(24.0, 32.0, -18.0)
	root.add_child(top_dice)

	# Bintang emas kiri & kanan atas
	for sx in [-3.15, 3.15]:
		var st := Label3D.new()
		st.text = "★"
		st.font_size = 92
		st.pixel_size = 0.013
		st.modulate = Color(1.0, 0.88, 0.18)
		st.outline_size = 10
		st.outline_modulate = Color(0.68, 0.36, 0.04)
		st.position = Vector3(sx, base_y + 2.65, 1.75)
		root.add_child(st)

static func _build_left_grand_stairs(root: Node3D) -> void:
	var step_mat := _make_mat(Color(0.70, 0.64, 0.58), 0.58, 0.08)
	var rail_mat := _make_mat(Color(0.42, 0.48, 0.60), 0.40, 0.30)
	var lamp_mat := _make_mat(Color(1.0, 0.86, 0.28), 0.15, 0.10, 1.15)
	var lamp_cap := _make_mat(Color(0.32, 0.36, 0.46), 0.35, 0.45)

	var total_steps: int = 38
	var top_y: float = float(FLOORS - 1) * FLOOR_H + 0.35
	for i in range(total_steps):
		var t: float = float(i) / float(total_steps - 1)
		var sy: float = lerpf(0.18, top_y, t)
		var sz: float = lerpf(4.40, 1.20, t)
		var sx: float = lerpf(-5.35, -4.95, t)
		_add_box(root, Vector3(1.55, 0.22, 0.52), Vector3(sx, sy, sz), step_mat)
		_add_box(root, Vector3(0.16, 0.55, 0.52), Vector3(sx - 0.82, sy + 0.22, sz), rail_mat)
		_add_box(root, Vector3(0.16, 0.55, 0.52), Vector3(sx + 0.82, sy + 0.22, sz), rail_mat)

	# Lampu lentera kuning hangat di setiap lantai tangga kiri
	for fl in range(FLOORS):
		var t: float = float(fl) / float(FLOORS - 1)
		var ly: float = lerpf(0.85, top_y + 0.72, t)
		var lz: float = lerpf(4.35, 1.25, t)
		var lx: float = lerpf(-5.35, -4.95, t)
		for side_x in [-0.82, 0.82]:
			_add_cyl(root, 0.13, 0.13, 0.32, Vector3(lx + side_x, ly, lz), lamp_mat)
			_add_box(root, Vector3(0.30, 0.08, 0.30), Vector3(lx + side_x, ly + 0.18, lz), lamp_cap)

static func _build_right_spiral_slide(root: Node3D) -> void:
	var red_mat := _make_mat(Color(0.94, 0.16, 0.14), 0.20, 0.18, 0.12)
	var yellow_mat := _make_mat(Color(1.0, 0.80, 0.10), 0.20, 0.18, 0.14)
	var support_mat := _make_mat(Color(0.68, 0.74, 0.84), 0.35, 0.55)

	var segs: int = 84
	var top_y: float = float(FLOORS - 1) * FLOOR_H + 0.35
	var bot_y: float = 0.55

	# Tiang penyangga vertikal di sisi kanan perosotan
	_add_cyl(root, 0.16, 0.18, top_y, Vector3(5.45, top_y * 0.5, 1.65), support_mat)

	var prev_p := Vector3.ZERO
	for i in range(segs + 1):
		var t: float = float(i) / float(segs)
		var sy: float = lerpf(top_y, bot_y, t)
		var ang: float = t * TAU * 2.15 + 0.35
		var rad_x: float = 1.38
		var rad_z: float = 1.58
		var pt := Vector3(5.55 + cos(ang) * rad_x, sy, 1.65 + sin(ang) * rad_z)

		if i > 0:
			var diff: Vector3 = pt - prev_p
			var seg_len: float = diff.length()
			if seg_len > 0.02:
				var mid: Vector3 = (prev_p + pt) * 0.5
				var band_mat: Material = red_mat if ((i / 6) % 2 == 0) else yellow_mat
				var holder := Node3D.new()
				holder.position = mid
				root.add_child(holder)
				holder.look_at(pt, Vector3.UP)

				# Alas perosotan cekung (trough) + dinding samping kiri-kanan
				_add_box(holder, Vector3(1.12, 0.14, seg_len + 0.16), Vector3(0.0, -0.18, 0.0), band_mat)
				_add_box(holder, Vector3(0.14, 0.44, seg_len + 0.16), Vector3(-0.54, 0.02, 0.0), band_mat, Vector3(0.0, 0.0, -14.0))
				_add_box(holder, Vector3(0.14, 0.44, seg_len + 0.16), Vector3(0.54, 0.02, 0.0), band_mat, Vector3(0.0, 0.0, 14.0))
		prev_p = pt

static func _build_ladders(root: Node3D, theme: Dictionary) -> void:
	var ladders: Dictionary = theme["ladders"] as Dictionary
	var rail_mat := _make_mat(theme["ladder_rail"] as Color, 0.38, 0.18, 0.10)
	var rung_mat := _make_mat(theme["ladder_rung"] as Color, 0.32, 0.22, 0.14)

	for from_k in ladders.keys():
		var start_t: int = int(from_k)
		var end_t: int = int(ladders[from_k])
		var p1: Vector3 = tile_to_world(start_t, 0.08) + Vector3(0.0, 0.0, 0.62)
		var p2: Vector3 = tile_to_world(end_t, 0.08) + Vector3(0.0, 0.0, 0.62)
		_build_vertical_ladder(root, p1, p2, rail_mat, rung_mat)

static func _build_vertical_ladder(root: Node3D, p1: Vector3, p2: Vector3, rail_mat: Material, rung_mat: Material) -> void:
	var diff: Vector3 = p2 - p1
	var length: float = diff.length()
	if length < 0.3:
		return
	var mid: Vector3 = (p1 + p2) * 0.5
	var holder := Node3D.new()
	holder.position = mid
	root.add_child(holder)
	holder.look_at(p2, Vector3.BACK)

	# 2 rel kayu vertikal
	for sx in [-0.26, 0.26]:
		_add_box(holder, Vector3(0.085, 0.085, length), Vector3(sx, 0.0, 0.0), rail_mat)

	# Anak tangga kayu
	var rungs: int = maxi(4, int(floor(length / 0.42)))
	for i in range(1, rungs):
		var t: float = float(i) / float(rungs)
		var rz: float = lerpf(length * 0.5, -length * 0.5, t)
		_add_box(holder, Vector3(0.56, 0.065, 0.075), Vector3(0.0, 0.0, rz), rung_mat)

static func _build_scenery(root: Node3D) -> void:
	var leaf_a := _make_mat(Color(0.24, 0.72, 0.22), 0.65, 0.02)
	var leaf_b := _make_mat(Color(0.38, 0.82, 0.24), 0.62, 0.02)
	var trunk_mat := _make_mat(Color(0.46, 0.28, 0.16), 0.75, 0.02)
	var city_a := _make_mat(Color(0.76, 0.86, 0.96), 0.42, 0.12)
	var city_b := _make_mat(Color(0.62, 0.78, 0.94), 0.42, 0.15)
	var cloud_mat := _make_mat(Color(1.0, 1.0, 1.0), 0.90, 0.0, 0.25)

	# Pepohonan & semak hijau di kiri-kanan plaza
	var bush_positions: Array[Vector3] = [
		Vector3(-4.2, 0.45, 5.2), Vector3(-2.8, 0.38, 5.5),
		Vector3(2.8, 0.38, 5.5), Vector3(4.2, 0.45, 5.2),
		Vector3(-8.4, 0.80, 2.6), Vector3(-9.5, 0.95, -0.5),
		Vector3(8.6, 0.80, 2.8), Vector3(9.6, 0.95, -0.4),
	]
	var sph := SphereMesh.new()
	sph.radial_segments = 12
	sph.rings = 8
	for i in range(bush_positions.size()):
		var bp: Vector3 = bush_positions[i]
		var is_tree: bool = absf(bp.x) > 7.0
		if is_tree:
			_add_cyl(root, 0.18, 0.24, 1.8, Vector3(bp.x, 0.9, bp.z), trunk_mat)
		var m := MeshInstance3D.new()
		m.mesh = sph
		var rad: float = 1.45 if is_tree else 0.72
		m.scale = Vector3(rad, rad * 0.85, rad)
		m.position = Vector3(bp.x, 2.2 if is_tree else bp.y, bp.z)
		m.material_override = leaf_a if (i % 2 == 0) else leaf_b
		root.add_child(m)

	# Siluet gedung kota modern di latar belakang
	var bg_buildings: Array[Array] = [
		[Vector3(-13.5, 6.0, -7.5), Vector3(3.6, 12.0, 3.6), true],
		[Vector3(-10.2, 4.5, -10.0), Vector3(2.8, 9.0, 2.8), false],
		[Vector3(13.2, 6.5, -7.0), Vector3(3.8, 13.0, 3.8), true],
		[Vector3(10.0, 4.2, -9.8), Vector3(2.8, 8.4, 2.8), false],
		[Vector3(-16.5, 3.8, -4.5), Vector3(3.2, 7.6, 3.2), false],
		[Vector3(16.2, 4.4, -4.2), Vector3(3.2, 8.8, 3.2), true],
	]
	for b in bg_buildings:
		var pos: Vector3 = b[0] as Vector3
		var sz: Vector3 = b[1] as Vector3
		var use_a: bool = bool(b[2])
		_add_box(root, sz, pos, city_a if use_a else city_b)

	# Awan putih stylized melayang di langit
	var clouds: Array[Vector3] = [
		Vector3(-12.5, 16.5, -8.5),
		Vector3(12.0, 18.2, -9.0),
		Vector3(-7.5, 22.0, -11.0),
		Vector3(8.5, 21.5, -10.5),
	]
	for cp in clouds:
		for off in [Vector3(-1.1, -0.1, 0.0), Vector3(0.0, 0.25, 0.0), Vector3(1.1, -0.1, 0.0)]:
			var cm := MeshInstance3D.new()
			cm.mesh = sph
			cm.scale = Vector3(1.35, 0.82, 0.95)
			cm.position = cp + off
			cm.material_override = cloud_mat
			root.add_child(cm)
