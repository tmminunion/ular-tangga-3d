extends RefCounted
class_name BoardThemes

# Katalog 4 tema papan Ular Tangga 3D Nusantara & Fantasi
const THEMES: Array[Dictionary] = [
	{
		"id": "candi_nusantara",
		"name": "Candi Nusantara",
		"subtitle": "Batu andesit hangat, tangga bambu emas & naga zamrud",
		"accent": Color(1.0, 0.78, 0.22),
		"bg_color": Color(0.06, 0.09, 0.17),
		"frame_color": Color(0.32, 0.22, 0.14),
		"tile_a": Color(0.86, 0.78, 0.64),
		"tile_b": Color(0.72, 0.61, 0.46),
		"tile_special": Color(0.98, 0.80, 0.26),
		"ladder_rail": Color(0.86, 0.64, 0.20),
		"ladder_rung": Color(1.0, 0.88, 0.46),
		"snake_body": Color(0.10, 0.68, 0.44),
		"snake_stripe": Color(0.95, 0.78, 0.20),
		"ladders": {4: 25, 13: 46, 33: 49, 42: 63, 50: 69, 62: 81, 74: 92},
		"snakes": {27: 5, 40: 3, 43: 18, 54: 31, 66: 45, 76: 58, 89: 53, 99: 41},
		"stars": [9, 21, 37, 56, 71, 85],
	},
	{
		"id": "taman_sakura",
		"name": "Taman Sakura",
		"subtitle": "Marmer merah muda, jembatan kayu merah & ular koi",
		"accent": Color(1.0, 0.56, 0.78),
		"bg_color": Color(0.10, 0.06, 0.15),
		"frame_color": Color(0.42, 0.18, 0.28),
		"tile_a": Color(0.98, 0.88, 0.92),
		"tile_b": Color(0.90, 0.72, 0.80),
		"tile_special": Color(1.0, 0.76, 0.30),
		"ladder_rail": Color(0.82, 0.22, 0.26),
		"ladder_rung": Color(1.0, 0.86, 0.72),
		"snake_body": Color(0.92, 0.32, 0.24),
		"snake_stripe": Color(1.0, 0.96, 0.92),
		"ladders": {3: 22, 11: 30, 28: 55, 39: 60, 52: 72, 68: 88, 79: 95},
		"snakes": {24: 7, 36: 16, 48: 26, 64: 44, 77: 49, 91: 70, 97: 62},
		"stars": [8, 19, 34, 51, 67, 83],
	},
	{
		"id": "kutub_kristal",
		"name": "Kutub Kristal",
		"subtitle": "Es berkilau aurora, tangga kristal & ular frost",
		"accent": Color(0.36, 0.88, 1.0),
		"bg_color": Color(0.04, 0.10, 0.20),
		"frame_color": Color(0.14, 0.30, 0.52),
		"tile_a": Color(0.82, 0.94, 1.0),
		"tile_b": Color(0.60, 0.80, 0.96),
		"tile_special": Color(0.30, 0.96, 0.84),
		"ladder_rail": Color(0.24, 0.78, 0.98),
		"ladder_rung": Color(0.86, 0.98, 1.0),
		"snake_body": Color(0.16, 0.44, 0.88),
		"snake_stripe": Color(0.56, 0.94, 1.0),
		"ladders": {6: 26, 15: 38, 29: 50, 44: 65, 57: 78, 70: 90, 80: 96},
		"snakes": {23: 4, 41: 20, 53: 32, 61: 42, 75: 54, 88: 66, 98: 59},
		"stars": [10, 24, 35, 49, 69, 86],
	},
	{
		"id": "neon_cyber",
		"name": "Neon Cyberpunk",
		"subtitle": "Sirkuit futuristik gelap, tangga plasma & ular laser",
		"accent": Color(0.18, 0.96, 0.86),
		"bg_color": Color(0.03, 0.03, 0.09),
		"frame_color": Color(0.12, 0.14, 0.28),
		"tile_a": Color(0.12, 0.16, 0.30),
		"tile_b": Color(0.08, 0.10, 0.22),
		"tile_special": Color(1.0, 0.26, 0.72),
		"ladder_rail": Color(0.14, 0.95, 0.86),
		"ladder_rung": Color(0.96, 0.98, 1.0),
		"snake_body": Color(0.94, 0.18, 0.56),
		"snake_stripe": Color(0.20, 0.96, 0.92),
		"ladders": {5: 27, 14: 36, 25: 47, 41: 62, 55: 76, 67: 86, 78: 94},
		"snakes": {29: 9, 43: 22, 58: 35, 69: 48, 82: 60, 92: 71, 99: 52},
		"stars": [11, 20, 38, 53, 73, 88],
	},
]

const PLAYER_COLORS: Array[Dictionary] = [
	{"name": "Biru", "main": Color(0.18, 0.56, 0.98), "dark": Color(0.08, 0.26, 0.58)},
	{"name": "Merah", "main": Color(0.95, 0.24, 0.28), "dark": Color(0.56, 0.10, 0.14)},
	{"name": "Kuning", "main": Color(0.98, 0.78, 0.14), "dark": Color(0.62, 0.44, 0.04)},
	{"name": "Hijau", "main": Color(0.16, 0.82, 0.42), "dark": Color(0.06, 0.44, 0.20)},
]

static func get_theme(theme_id: String) -> Dictionary:
	for t in THEMES:
		if String(t.get("id", "")) == theme_id:
			return t
	return THEMES[0]
