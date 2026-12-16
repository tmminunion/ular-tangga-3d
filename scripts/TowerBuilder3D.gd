extends RefCounted
class_name TowerBuilder3D

const FLOORS: int = 10
const COLS: int = 5
const MAX_TILE: int = 50
const FLOOR_H: float = 1.90
const TILE_STEP_X: float = 1.56
const TOWER_W: float = 8.80
const TOWER_D: float = 4.20
const BALCONY_Z: float = 2.95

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
	var wx: float = -3.12 + float(c) * TILE_STEP_X
	var wy: float = 0.32 + float(fl) * FLOOR_H + y_offset
	return Vector3(wx, wy, BALCONY_Z)

# Jalur kurva spiral merah-kuning di sisi kanan gedung saat pion meluncur turun
static func sample_slide_point(from_pos: Vector3, to_pos: Vector3, t: float) -> Vector3:
	var u: float = clampf(t, 0.0, 1.0)
	if u < 0.15:
		var k: float = u / 0.15
		var entry := Vector3(5.65, from_pos.y + 0.18, 2.35)
		return from_pos.lerp(entry, k)
	elif u > 0.85:
		var k2: float = (u - 0.85) / 0.15
		var exit_p := Vector3(5.45, to_pos.y + 0.22, 2.55)
		return exit_p.lerp(to_pos, k2)
	else:
		var k_mid: float = (u - 0.15) / 0.70
		var sy: float = lerpf(from_pos.y + 0.18, to_pos.y + 0.22, k_mid)
		var ang: float = k_mid * TAU * 1.35
		var sx: float = 5.75 + cos(ang) * 1.25
		var sz: float = 1.75 + sin(ang) * 1.55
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
	_add_box(root, Vector3(40.0, 0.40, 28.0), Vector3(0.0, -0.22, 2.5), plaza_mat)
	_add_box(root, Vector3(17.0, 0.10, 11.0), Vector3(0.0, 0.02, 2.0), border_mat)

	# Karpet merah START bertangga di depan pintu masuk
	for s in range(5):
		var sy: float = 0.06 + float(s) * 0.05
		var sz: float = 6.2 - float(s) * 0.38
		_add_box(root, Vector3(2.9, 0.12, 0.44), Vector3(0.0, sy, sz), carpet_mat)
	# Pagar emas kiri-kanan karpet merah
	for sx in [-1.60, 1.60]:
		_add_box(root, Vector3(0.22, 0.46, 2.2), Vector3(sx, 0.28, 5.4), gold_mat, Vector3(-11.0, 0.0, 0.0))

	# Gerbang START biru berbingkai emas (diletakkan lebih rendah/depan agar tidak menutup Lantai 1)
	_add_box(root, Vector3(4.2, 0.78, 0.34), Vector3(0.0, 0.42, 4.35), blue_gate_mat)
	_add_box(root, Vector3(4.42, 0.12, 0.42), Vector3(0.0, 0.82, 4.35), gold_mat)
	_add_box(root, Vector3(4.42, 0.10, 0.42), Vector3(0.0, 0.05, 4.35), gold_mat)

	var start_lbl := Label3D.new()
	start_lbl.text = "★  START  ★"
	start_lbl.font_size = 50
	start_lbl.pixel_size = 0.0105
	start_lbl.modulate = Color(1.0, 0.98, 0.88)
	start_lbl.outline_size = 10
	start_lbl.outline_modulate = Color(0.05, 0.14, 0.42)
	start_lbl.position = Vector3(0.0, 0.43, 4.56)
	root.add_child(start_lbl)

	# 2 Banner tiang "ULAR TANGGA" di kiri & kanan depan
	var pole_mat := _make_mat(Color(0.76, 0.82, 0.90), 0.30, 0.65)
	var banner_mat := _make_mat(Color(0.08, 0.36, 0.84), 0.35, 0.12)
	for bx in [-6.8, 6.8]:
		var b_node := Node3D.new()
		b_node.position = Vector3(bx, 0.0, 5.8)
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
	var trim_mat := _make_mat(Color(0.76, 0.68, 0.58), 0.48, 0.12)
	var pillar_mat := _make_mat(Color(0.86, 0.80, 0.74), 0.42, 0.10)
	var core_mat := _make_mat(Color(0.95, 0.76, 0.48), 0.55, 0.05, 0.30)
	var glass_mat := _make_mat(Color(0.16, 0.48, 0.86), 0.14, 0.22, 0.06, 0.58)
	var gold_rail := _make_mat(Color(0.98, 0.78, 0.22), 0.25, 0.65)
	var slide_chute_mat := _make_mat(Color(0.96, 0.20, 0.14), 0.22, 0.18, 0.16)

	var total_h: float = float(FLOORS) * FLOOR_H + 0.5
	# Inti gedung hangat di belakang kaca
	_add_box(root, Vector3(TOWER_W - 0.6, total_h, TOWER_D - 0.9), Vector3(0.0, total_h * 0.5, -0.45), core_mat)
	# Dinding kaca depan gedung
	_add_box(root, Vector3(TOWER_W - 0.3, total_h, 0.14), Vector3(0.0, total_h * 0.5, 1.55), glass_mat)

	# 4 Pilar vertikal kokoh kiri-kanan fasad
	for px in [-TOWER_W * 0.5 + 0.18, -1.75, 1.75, TOWER_W * 0.5 - 0.18]:
		_add_box(root, Vector3(0.32, total_h + 0.2, 0.32), Vector3(px, total_h * 0.5, 1.72), pillar_mat)

	var ladders: Dictionary = theme["ladders"] as Dictionary
	var snakes: Dictionary = theme["snakes"] as Dictionary
	var stars: Array = theme["stars"] as Array

	var mat_a := _make_mat(theme["tile_a"] as Color, 0.40, 0.06)
	var mat_b := _make_mat(theme["tile_b"] as Color, 0.40, 0.06)
	var mat_finish := _make_mat(Color(1.0, 0.82, 0.16), 0.20, 0.60, 0.42)
	var mat_lad := _make_mat(Color(0.20, 0.78, 0.32), 0.32, 0.18, 0.22)
	var mat_snk := _make_mat(Color(0.94, 0.20, 0.18), 0.30, 0.18, 0.24)
	var mat_star := _make_mat(Color(1.0, 0.82, 0.18), 0.25, 0.45, 0.32)

	var tile_box := BoxMesh.new()
	tile_box.size = Vector3(1.36, 0.16, 1.24)

	# Bangun 10 lantai balkon + plang angka warna-warni (di dinding belakang atas agar TIDAK menutupi pion!)
	for fl in range(FLOORS):
		var fy: float = 0.16 + float(fl) * FLOOR_H
		# Pelat balkon lebar ke depan agar pion berdiri leluasa & 100% terlihat
		_add_box(root, Vector3(TOWER_W + 0.90, 0.26, TOWER_D + 2.35), Vector3(0.0, fy, 0.85), slab_mat)
		_add_box(root, Vector3(TOWER_W + 0.98, 0.10, TOWER_D + 2.44), Vector3(0.0, fy - 0.10, 0.85), trim_mat)

		# Lis emas tipis di bibir depan balkon (rendah agar pion tidak terhalang)
		_add_box(root, Vector3(TOWER_W + 0.84, 0.08, 0.10), Vector3(0.0, fy + 0.16, 3.68), gold_rail)

		# Plang Nomor Lantai 1..10 Warna-Warni di dinding tengah belakang balkon (jelas terlihat & tidak menghalangi pion!)
		var badge_col: Color = FLOOR_BADGE_COLORS[fl % FLOOR_BADGE_COLORS.size()]
		var badge_mat := _make_mat(badge_col, 0.26, 0.18, 0.22)
		_add_box(root, Vector3(1.16, 0.92, 0.18), Vector3(0.0, fy + 1.15, 1.72), badge_mat)
		var fl_lbl := Label3D.new()
		fl_lbl.text = "LT.%d" % (fl + 1)
		fl_lbl.font_size = 56
		fl_lbl.pixel_size = 0.010
		fl_lbl.modulate = Color(1.0, 1.0, 1.0)
		fl_lbl.outline_size = 11
		fl_lbl.outline_modulate = Color(0.06, 0.08, 0.16)
		fl_lbl.position = Vector3(0.0, fy + 1.15, 1.84)
		root.add_child(fl_lbl)

		# Panah arah lantai di dinding kaca kiri & kanan (jelas menunjukkan zig-zag → atau ←)
		var dir_arrow: String = "▶  ▶  ▶" if (fl % 2 == 0) else "◀  ◀  ◀"
		var dir_lbl := Label3D.new()
		dir_lbl.text = dir_arrow
		dir_lbl.font_size = 34
		dir_lbl.pixel_size = 0.008
		dir_lbl.modulate = Color(1.0, 0.94, 0.62, 0.85)
		dir_lbl.outline_size = 6
		dir_lbl.outline_modulate = Color(0.06, 0.12, 0.28, 0.75)
		dir_lbl.position = Vector3(-2.65 if (fl % 2 == 0) else 2.65, fy + 1.18, 1.78)
		root.add_child(dir_lbl)

		# 5 Ubin petak di atas balkon lantai ini
		for c_raw in range(COLS):
			var tile_num: int = fl * COLS + c_raw + 1
			var pos: Vector3 = tile_to_world(tile_num, 0.0)
			var is_lad: bool = ladders.has(tile_num)
			var is_snk: bool = snakes.has(tile_num)
			var is_star: bool = turbo_mode and stars.has(tile_num)

			var mi := MeshInstance3D.new()
			mi.mesh = tile_box
			mi.position = Vector3(pos.x, pos.y - 0.08, pos.z)
			if tile_num == MAX_TILE:
				mi.material_override = mat_finish
			elif is_lad:
				mi.material_override = mat_lad
			elif is_snk:
				mi.material_override = mat_snk
			elif is_star:
				mi.material_override = mat_star
			else:
				mi.material_override = mat_a if ((fl + c_raw) % 2 == 0) else mat_b
			root.add_child(mi)

			# Label nomor petak BESAR menghadap langsung ke kamera di sisi depan tiap ubin!
			var front_lbl := Label3D.new()
			if tile_num == MAX_TILE:
				front_lbl.text = "50 👑"
			elif is_lad:
				front_lbl.text = "%d 🪜%d" % [tile_num, int(ladders[tile_num])]
			elif is_snk:
				front_lbl.text = "%d 🎢%d" % [tile_num, int(snakes[tile_num])]
			elif is_star:
				front_lbl.text = "★ %d" % tile_num
			else:
				front_lbl.text = str(tile_num)
			front_lbl.font_size = 44 if (not is_lad and not is_snk) else 34
			front_lbl.pixel_size = 0.0085
			front_lbl.modulate = Color(1.0, 0.98, 0.85) if (tile_num == MAX_TILE or is_lad or is_snk or is_star) else Color(0.10, 0.14, 0.24)
			front_lbl.outline_size = 8
			front_lbl.outline_modulate = Color(0.05, 0.08, 0.16, 0.92)
			front_lbl.position = Vector3(pos.x, pos.y - 0.06, pos.z + 0.66)
			root.add_child(front_lbl)

			# Jika petak perosotan di sisi kanan, pasang corong merah-kuning menyambung ke perosotan spiral!
			if is_snk and pos.x > 2.0:
				_add_box(root, Vector3(1.45, 0.14, 0.85), Vector3(pos.x + 1.25, pos.y - 0.04, pos.z - 0.35), slide_chute_mat, Vector3(0.0, 0.0, -10.0))

	# Pelat atap lantai 10
	var roof_y: float = 0.16 + float(FLOORS) * FLOOR_H
	_add_box(root, Vector3(TOWER_W + 1.0, 0.36, TOWER_D + 2.40), Vector3(0.0, roof_y, 0.85), gold_rail)

static func _build_crown_header(root: Node3D) -> void:
	var base_y: float = 0.36 + float(FLOORS) * FLOOR_H
	var gold_mat := _make_mat(Color(1.0, 0.78, 0.14), 0.22, 0.68, 0.22)
	var royal_mat := _make_mat(Color(0.24, 0.16, 0.62), 0.32, 0.22, 0.18)
	var star_mat := _make_mat(Color(1.0, 0.86, 0.18), 0.20, 0.55, 0.45)

	# Kubah & papan plang utama "ULAR TANGGA"
	_add_box(root, Vector3(7.8, 2.35, 1.15), Vector3(0.0, base_y + 1.25, 1.35), gold_mat)
	_add_box(root, Vector3(7.2, 1.95, 1.25), Vector3(0.0, base_y + 1.25, 1.42), royal_mat)

	# Menara kubah kecil kiri-kanan atap
	for sx in [-4.30, 4.30]:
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
	for sx in [-3.25, 3.25]:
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

	var total_steps: int = 42
	var top_y: float = float(FLOORS - 1) * FLOOR_H + 0.38
	for i in range(total_steps):
		var t: float = float(i) / float(total_steps - 1)
		var sy: float = lerpf(0.18, top_y, t)
		var sz: float = lerpf(4.90, 1.40, t)
		var sx: float = lerpf(-5.65, -5.25, t)
		_add_box(root, Vector3(1.55, 0.22, 0.54), Vector3(sx, sy, sz), step_mat)
		_add_box(root, Vector3(0.16, 0.55, 0.54), Vector3(sx - 0.82, sy + 0.22, sz), rail_mat)
		_add_box(root, Vector3(0.16, 0.55, 0.54), Vector3(sx + 0.82, sy + 0.22, sz), rail_mat)

	# Lampu lentera kuning hangat di setiap lantai tangga kiri
	for fl in range(FLOORS):
		var t: float = float(fl) / float(FLOORS - 1)
		var ly: float = lerpf(0.85, top_y + 0.72, t)
		var lz: float = lerpf(4.85, 1.45, t)
		var lx: float = lerpf(-5.65, -5.25, t)
		for side_x in [-0.82, 0.82]:
			_add_cyl(root, 0.13, 0.13, 0.32, Vector3(lx + side_x, ly, lz), lamp_mat)
			_add_box(root, Vector3(0.30, 0.08, 0.30), Vector3(lx + side_x, ly + 0.18, lz), lamp_cap)

static func _build_right_spiral_slide(root: Node3D) -> void:
	var red_mat := _make_mat(Color(0.94, 0.16, 0.14), 0.20, 0.18, 0.12)
	var yellow_mat := _make_mat(Color(1.0, 0.80, 0.10), 0.20, 0.18, 0.14)
	var support_mat := _make_mat(Color(0.68, 0.74, 0.84), 0.35, 0.55)

	var segs: int = 92
	var top_y: float = float(FLOORS - 1) * FLOOR_H + 0.45
	var bot_y: float = 0.55

	# Tiang penyangga vertikal di sisi kanan perosotan
	_add_cyl(root, 0.16, 0.18, top_y, Vector3(5.85, top_y * 0.5, 1.75), support_mat)

	var prev_p := Vector3.ZERO
	for i in range(segs + 1):
		var t: float = float(i) / float(segs)
		var sy: float = lerpf(top_y, bot_y, t)
		var ang: float = t * TAU * 2.20 + 0.35
		var rad_x: float = 1.42
		var rad_z: float = 1.62
		var pt := Vector3(5.90 + cos(ang) * rad_x, sy, 1.75 + sin(ang) * rad_z)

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
				_add_box(holder, Vector3(1.16, 0.14, seg_len + 0.18), Vector3(0.0, -0.18, 0.0), band_mat)
				_add_box(holder, Vector3(0.14, 0.46, seg_len + 0.18), Vector3(-0.56, 0.02, 0.0), band_mat, Vector3(0.0, 0.0, -14.0))
				_add_box(holder, Vector3(0.14, 0.46, seg_len + 0.18), Vector3(0.56, 0.02, 0.0), band_mat, Vector3(0.0, 0.0, 14.0))
		prev_p = pt

static func _build_ladders(root: Node3D, theme: Dictionary) -> void:
	var ladders: Dictionary = theme["ladders"] as Dictionary
	var rail_mat := _make_mat(theme["ladder_rail"] as Color, 0.38, 0.18, 0.12)
	var rung_mat := _make_mat(theme["ladder_rung"] as Color, 0.32, 0.22, 0.16)

	for from_k in ladders.keys():
		var start_t: int = int(from_k)
		var end_t: int = int(ladders[from_k])
		# Diletakkan sedikit di belakang tepi pion agar menghubungkan lantai tanpa menghalangi nomor petak
		var p1: Vector3 = tile_to_world(start_t, 0.06) + Vector3(0.0, 0.0, -0.58)
		var p2: Vector3 = tile_to_world(end_t, 0.06) + Vector3(0.0, 0.0, -0.58)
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
	for sx in [-0.28, 0.28]:
		_add_box(holder, Vector3(0.09, 0.09, length), Vector3(sx, 0.0, 0.0), rail_mat)

	# Anak tangga kayu
	var rungs: int = maxi(4, int(floor(length / 0.44)))
	for i in range(1, rungs):
		var t: float = float(i) / float(rungs)
		var rz: float = lerpf(length * 0.5, -length * 0.5, t)
		_add_box(holder, Vector3(0.60, 0.07, 0.08), Vector3(0.0, 0.0, rz), rung_mat)

static func _build_scenery(root: Node3D) -> void:
	var leaf_a := _make_mat(Color(0.24, 0.72, 0.22), 0.65, 0.02)
	var leaf_b := _make_mat(Color(0.38, 0.82, 0.24), 0.62, 0.02)
	var trunk_mat := _make_mat(Color(0.46, 0.28, 0.16), 0.75, 0.02)
	var city_a := _make_mat(Color(0.76, 0.86, 0.96), 0.42, 0.12)
	var city_b := _make_mat(Color(0.62, 0.78, 0.94), 0.42, 0.15)
	var cloud_mat := _make_mat(Color(1.0, 1.0, 1.0), 0.90, 0.0, 0.25)

	# Pepohonan & semak hijau di kiri-kanan plaza
	var bush_positions: Array[Vector3] = [
		Vector3(-4.4, 0.45, 5.8), Vector3(-3.0, 0.38, 6.1),
		Vector3(3.0, 0.38, 6.1), Vector3(4.4, 0.45, 5.8),
		Vector3(-8.8, 0.80, 2.8), Vector3(-9.9, 0.95, -0.5),
		Vector3(9.0, 0.80, 2.9), Vector3(10.0, 0.95, -0.4),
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
		[Vector3(-14.0, 6.5, -7.8), Vector3(3.6, 13.0, 3.6), true],
		[Vector3(-10.6, 4.8, -10.5), Vector3(2.8, 9.6, 2.8), false],
		[Vector3(13.8, 7.0, -7.2), Vector3(3.8, 14.0, 3.8), true],
		[Vector3(10.4, 4.5, -10.0), Vector3(2.8, 9.0, 2.8), false],
		[Vector3(-17.0, 4.2, -4.5), Vector3(3.2, 8.4, 3.2), false],
		[Vector3(16.8, 4.8, -4.2), Vector3(3.2, 9.6, 3.2), true],
	]
	for b in bg_buildings:
		var pos: Vector3 = b[0] as Vector3
		var sz: Vector3 = b[1] as Vector3
		var use_a: bool = bool(b[2])
		_add_box(root, sz, pos, city_a if use_a else city_b)

	# Awan putih stylized melayang di langit
	var clouds: Array[Vector3] = [
		Vector3(-12.5, 19.0, -8.5),
		Vector3(12.2, 20.5, -9.0),
		Vector3(-7.5, 24.5, -11.0),
		Vector3(8.5, 24.0, -10.5),
	]
	for cp in clouds:
		for off in [Vector3(-1.1, -0.1, 0.0), Vector3(0.0, 0.25, 0.0), Vector3(1.1, -0.1, 0.0)]:
			var cm := MeshInstance3D.new()
			cm.mesh = sph
			cm.scale = Vector3(1.35, 0.82, 0.95)
			cm.position = cp + off
			cm.material_override = cloud_mat
			root.add_child(cm)
