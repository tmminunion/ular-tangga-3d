extends RefCounted
class_name BoardBuilder3D

const GRID_SIZE: int = 10
const TILE_SIZE: float = 1.12
const BOARD_HALF: float = (float(GRID_SIZE) * TILE_SIZE) * 0.5

# Konversi nomor petak (1..100) ke posisi 3D (pola zig-zag boustrophedon)
static func tile_to_world(tile_num: int, y_offset: float = 0.0) -> Vector3:
	var idx: int = clampi(tile_num, 1, 100) - 1
	var row: int = idx / GRID_SIZE
	var col_raw: int = idx % GRID_SIZE
	var col: int = col_raw if (row % 2 == 0) else (GRID_SIZE - 1 - col_raw)
	var wx: float = -BOARD_HALF + (float(col) + 0.5) * TILE_SIZE
	var wz: float = BOARD_HALF - (float(row) + 0.5) * TILE_SIZE
	return Vector3(wx, y_offset, wz)

static func _make_mat(col: Color, rough: float = 0.52, metal: float = 0.08, emit_strength: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metal
	if emit_strength > 0.0:
		m.emission_enabled = true
		m.emission = col
		m.emission_energy_multiplier = emit_strength
	return m

static func build_board(parent: Node3D, theme: Dictionary, turbo_mode: bool) -> void:
	var board_root := Node3D.new()
	board_root.name = "BoardRoot"
	parent.add_child(board_root)

	# Alas bingkai papan 3D
	var frame_mesh := BoxMesh.new()
	frame_mesh.size = Vector3(BOARD_HALF * 2.0 + 0.9, 0.42, BOARD_HALF * 2.0 + 0.9)
	var frame_mi := MeshInstance3D.new()
	frame_mi.mesh = frame_mesh
	frame_mi.material_override = _make_mat(theme["frame_color"] as Color, 0.55, 0.20)
	frame_mi.position = Vector3(0.0, -0.24, 0.0)
	board_root.add_child(frame_mi)

	# Trim emas / aksen sekeliling papan
	var trim_mesh := BoxMesh.new()
	trim_mesh.size = Vector3(BOARD_HALF * 2.0 + 1.02, 0.10, BOARD_HALF * 2.0 + 1.02)
	var trim_mi := MeshInstance3D.new()
	trim_mi.mesh = trim_mesh
	trim_mi.material_override = _make_mat(theme["accent"] as Color, 0.30, 0.55, 0.25)
	trim_mi.position = Vector3(0.0, -0.02, 0.0)
	board_root.add_child(trim_mi)

	var ladders: Dictionary = theme["ladders"] as Dictionary
	var snakes: Dictionary = theme["snakes"] as Dictionary
	var stars: Array = theme["stars"] as Array

	var tile_box := BoxMesh.new()
	tile_box.size = Vector3(TILE_SIZE - 0.06, 0.14, TILE_SIZE - 0.06)

	var mat_a := _make_mat(theme["tile_a"] as Color, 0.55, 0.05)
	var mat_b := _make_mat(theme["tile_b"] as Color, 0.55, 0.05)
	var mat_finish := _make_mat(theme["tile_special"] as Color, 0.25, 0.55, 0.35)
	var mat_ladder_tile := _make_mat((theme["ladder_rail"] as Color).lightened(0.18), 0.38, 0.25, 0.15)
	var mat_snake_tile := _make_mat((theme["snake_body"] as Color).darkened(0.08), 0.42, 0.15, 0.14)
	var mat_star_tile := _make_mat(Color(0.98, 0.80, 0.18), 0.28, 0.45, 0.30)

	var is_dark_board: bool = String(theme.get("id", "")) == "neon_cyber"
	var text_col: Color = Color(0.94, 0.98, 1.0) if is_dark_board else Color(0.12, 0.14, 0.22)

	for num in range(1, 101):
		var pos: Vector3 = tile_to_world(num, 0.0)
		var mi := MeshInstance3D.new()
		mi.mesh = tile_box
		mi.position = Vector3(pos.x, -0.04, pos.z)

		var row: int = (num - 1) / GRID_SIZE
		var col: int = (num - 1) % GRID_SIZE
		if num == 100:
			mi.material_override = mat_finish
		elif ladders.has(num):
			mi.material_override = mat_ladder_tile
		elif snakes.has(num):
			mi.material_override = mat_snake_tile
		elif turbo_mode and stars.has(num):
			mi.material_override = mat_star_tile
		else:
			mi.material_override = mat_a if ((row + col) % 2 == 0) else mat_b
		board_root.add_child(mi)

		# Nomor petak 3D di atas ubin
		var lbl := Label3D.new()
		lbl.text = "★" if (turbo_mode and stars.has(num)) else (str(num) if num < 100 else "100\n👑")
		lbl.font_size = 42 if num < 100 else 36
		lbl.pixel_size = 0.0085
		lbl.modulate = Color(1.0, 0.98, 0.82) if (num == 100 or ladders.has(num) or snakes.has(num)) else text_col
		lbl.outline_size = 8
		lbl.outline_modulate = Color(0.04, 0.06, 0.12, 0.85)
		lbl.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
		lbl.position = Vector3(pos.x, 0.045, pos.z)
		board_root.add_child(lbl)

	# Bangun semua Tangga 3D
	for from_k in ladders.keys():
		var start_t: int = int(from_k)
		var end_t: int = int(ladders[from_k])
		_build_ladder_3d(board_root, tile_to_world(start_t, 0.06), tile_to_world(end_t, 0.06), theme)

	# Bangun semua Ular 3D melengkung
	for head_k in snakes.keys():
		var head_t: int = int(head_k)
		var tail_t: int = int(snakes[head_k])
		_build_snake_3d(board_root, tile_to_world(head_t, 0.10), tile_to_world(tail_t, 0.08), theme)

static func _build_ladder_3d(parent: Node3D, p_start: Vector3, p_end: Vector3, theme: Dictionary) -> void:
	var diff: Vector3 = p_end - p_start
	var length: float = diff.length()
	if length < 0.2:
		return
	var dir: Vector3 = diff.normalized()
	var side: Vector3 = Vector3(-dir.z, 0.0, dir.x).normalized() * 0.18
	var mid: Vector3 = (p_start + p_end) * 0.5 + Vector3(0.0, 0.07, 0.0)
	var yaw: float = atan2(dir.x, dir.z)

	var rail_mat := _make_mat(theme["ladder_rail"] as Color, 0.35, 0.35, 0.12)
	var rung_mat := _make_mat(theme["ladder_rung"] as Color, 0.30, 0.40, 0.18)

	var rail_mesh := BoxMesh.new()
	rail_mesh.size = Vector3(0.065, 0.065, length)
	for s_sign in [-1.0, 1.0]:
		var rail := MeshInstance3D.new()
		rail.mesh = rail_mesh
		rail.material_override = rail_mat
		rail.position = mid + side * float(s_sign)
		rail.rotation.y = yaw
		parent.add_child(rail)

	var rung_count: int = maxi(3, int(floor(length / 0.45)))
	var rung_mesh := BoxMesh.new()
	rung_mesh.size = Vector3(0.36, 0.05, 0.055)
	for i in range(1, rung_count):
		var t: float = float(i) / float(rung_count)
		var r_pos: Vector3 = p_start.lerp(p_end, t) + Vector3(0.0, 0.07, 0.0)
		var rung := MeshInstance3D.new()
		rung.mesh = rung_mesh
		rung.material_override = rung_mat
		rung.position = r_pos
		rung.rotation.y = yaw
		parent.add_child(rung)

static func _build_snake_3d(parent: Node3D, p_head: Vector3, p_tail: Vector3, theme: Dictionary) -> void:
	var diff: Vector3 = p_tail - p_head
	var length: float = diff.length()
	if length < 0.2:
		return
	var dir: Vector3 = diff.normalized()
	var side: Vector3 = Vector3(-dir.z, 0.0, dir.x).normalized()

	var body_mat := _make_mat(theme["snake_body"] as Color, 0.35, 0.15, 0.14)
	var stripe_mat := _make_mat(theme["snake_stripe"] as Color, 0.30, 0.20, 0.20)
	var eye_mat := _make_mat(Color(1.0, 0.96, 0.24), 0.15, 0.10, 0.85)

	var segs: int = clampi(int(round(length * 3.8)), 10, 26)
	var amp: float = minf(0.42, length * 0.12)
	var sph := SphereMesh.new()
	sph.radial_segments = 10
	sph.rings = 6

	for i in range(segs + 1):
		var t: float = float(i) / float(segs)
		var wave: float = sin(t * TAU * 1.5) * amp * sin(t * PI)
		var arch_y: float = 0.08 + sin(t * PI) * 0.14
		var pt: Vector3 = p_head.lerp(p_tail, t) + side * wave + Vector3(0.0, arch_y, 0.0)
		var rad: float = lerpf(0.14, 0.055, t)
		if i == 0:
			rad = 0.20
		var seg := MeshInstance3D.new()
		seg.mesh = sph
		seg.scale = Vector3(rad, rad * 0.85, rad)
		seg.material_override = body_mat if (i % 3 != 1) else stripe_mat
		seg.position = pt
		parent.add_child(seg)

		# Mata bercahaya di kepala ular
		if i == 0:
			var eye_mesh := SphereMesh.new()
			eye_mesh.radius = 0.042
			eye_mesh.height = 0.084
			for e_sign in [-1.0, 1.0]:
				var eye := MeshInstance3D.new()
				eye.mesh = eye_mesh
				eye.material_override = eye_mat
				eye.position = pt + side * (0.09 * float(e_sign)) + Vector3(0.0, 0.11, 0.0) - dir * 0.08
				parent.add_child(eye)

static func build_pawn(col: Color) -> Node3D:
	var root := Node3D.new()
	var main_mat := _make_mat(col, 0.28, 0.25, 0.12)
	var rim_mat := _make_mat(Color(1.0, 0.94, 0.65), 0.22, 0.60, 0.18)

	var base_m := CylinderMesh.new()
	base_m.top_radius = 0.22
	base_m.bottom_radius = 0.28
	base_m.height = 0.14
	var base := MeshInstance3D.new()
	base.mesh = base_m
	base.material_override = rim_mat
	base.position = Vector3(0.0, 0.07, 0.0)
	root.add_child(base)

	var body_m := CylinderMesh.new()
	body_m.top_radius = 0.12
	body_m.bottom_radius = 0.22
	body_m.height = 0.42
	var body := MeshInstance3D.new()
	body.mesh = body_m
	body.material_override = main_mat
	body.position = Vector3(0.0, 0.34, 0.0)
	root.add_child(body)

	var head_m := SphereMesh.new()
	head_m.radius = 0.18
	head_m.height = 0.36
	var head := MeshInstance3D.new()
	head.mesh = head_m
	head.material_override = main_mat
	head.position = Vector3(0.0, 0.64, 0.0)
	root.add_child(head)

	return root

static func build_dice_3d() -> Node3D:
	var root := Node3D.new()
	var cube_m := BoxMesh.new()
	cube_m.size = Vector3(0.92, 0.92, 0.92)
	var cube := MeshInstance3D.new()
	cube.mesh = cube_m
	cube.material_override = _make_mat(Color(0.98, 0.98, 1.0), 0.22, 0.10)
	root.add_child(cube)

	var pip_m := SphereMesh.new()
	pip_m.radius = 0.085
	pip_m.height = 0.09
	var red_pip := _make_mat(Color(0.90, 0.16, 0.22), 0.25, 0.10)
	var dark_pip := _make_mat(Color(0.10, 0.14, 0.24), 0.25, 0.10)

	# 6 sisi dadu: +Y=1, -Y=6, +Z=2, -Z=5, +X=3, -X=4
	var o: float = 0.465
	var s: float = 0.24
	var faces: Array[Dictionary] = [
		{"n": Vector3.UP, "u": Vector3.RIGHT, "v": Vector3.FORWARD, "pts": [Vector2(0, 0)], "red": true},
		{"n": Vector3.DOWN, "u": Vector3.RIGHT, "v": Vector3.BACK, "pts": [Vector2(-s, -s), Vector2(-s, 0), Vector2(-s, s), Vector2(s, -s), Vector2(s, 0), Vector2(s, s)], "red": false},
		{"n": Vector3.BACK, "u": Vector3.RIGHT, "v": Vector3.UP, "pts": [Vector2(-s, -s), Vector2(s, s)], "red": false},
		{"n": Vector3.FORWARD, "u": Vector3.LEFT, "v": Vector3.UP, "pts": [Vector2(-s, -s), Vector2(s, -s), Vector2(0, 0), Vector2(-s, s), Vector2(s, s)], "red": false},
		{"n": Vector3.RIGHT, "u": Vector3.FORWARD, "v": Vector3.UP, "pts": [Vector2(-s, -s), Vector2(0, 0), Vector2(s, s)], "red": false},
		{"n": Vector3.LEFT, "u": Vector3.BACK, "v": Vector3.UP, "pts": [Vector2(-s, -s), Vector2(s, -s), Vector2(-s, s), Vector2(s, s)], "red": true},
	]
	for f in faces:
		var n_vec: Vector3 = f["n"] as Vector3
		var u_vec: Vector3 = f["u"] as Vector3
		var v_vec: Vector3 = f["v"] as Vector3
		var p_mat: StandardMaterial3D = red_pip if bool(f["red"]) else dark_pip
		for pt_v in (f["pts"] as Array):
			var pt: Vector2 = pt_v as Vector2
			var pm := MeshInstance3D.new()
			pm.mesh = pip_m
			pm.material_override = p_mat
			pm.position = n_vec * o + u_vec * pt.x + v_vec * pt.y
			root.add_child(pm)
	return root
