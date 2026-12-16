# PLAN — Ular Tangga 3D Nusantara

## Arsitektur Proyek
- **Engine**: Godot 4.5.2-stable (`GL Compatibility`, `1280×720`, `canvas_items` + `expand`, `sensorLandscape`).
- **Package ID**: `id.nufat.ulartangga3d`.
- **Konsep 2 Gaya Arena 3D**:
  1. **🏢 Menara Kota 3D (Featured / Default — 50 Petak, 10 Lantai × 5 Petak)**: Gedung bertingkat 10 lantai bergaya *stylized 3D* cerah (plaza karpet merah START, 2 banner tiang, balkon kaca + interior hangat, plang angka warna-warni 1–10, mahkota atap "ULAR TANGGA" + dadu 3D & bintang emas, tangga besar kiri berlampu kuning, tangga kayu antar-lantai, dan perosotan spiral raksasa merah–kuning di sisi kanan).
  2. **🎲 Papan Klasik 3D (100 Petak, 10×10 Zig-Zag)**: 4 tema papan horizontal (Candi Nusantara, Taman Sakura, Kutub Kristal, Neon Cyberpunk).
- **Peta File Utama**:
  - `scenes/Main.tscn` + `scripts/Main.gd`: Root controller & transisi instan dengan loading overlay.
  - `scripts/LobbyScreen.gd`: UI Lobby 2 kolom (kartu unggulan Menara Kota 3D + grid 2×2 Papan Klasik 10×10 + pengaturan pemain, Solo AI / Pass & Play, Klasik / Turbo).
  - `scripts/BoardThemes.gd`: Katalog 5 arena (`layout: "tower" | "flat"`, `max_tile: 50 | 100`), konfigurasi tangga, ular/perosotan, dan petak bintang Turbo.
  - `scripts/TowerBuilder3D.gd`: Generator prosedural Menara Kota 3D 10 lantai, perosotan spiral merah-kuning, kurva meluncur pion (`sample_slide_point`), tangga besar berlampu, mahkota atap, taman, dan latar kota.
  - `scripts/BoardBuilder3D.gd`: Generator prosedural papan datar 10×10 zig-zag (1–100), tangga 3D, ular 3D melengkung, pion 3D, dan dadu 3D.
  - `scripts/GameArena.gd`: State machine permainan lintas layout (Menara 50 petak & Papan 100 petak), animasi dadu/pion/tangga/ular/perosotan spiral, kamera orbit 360° + auto-follow vertikal di Menara, HUD, dan modal kemenangan.
  - `scripts/Sfx.gd`: Autoload audio synthesizer prosedural ringan (tanpa file audio eksternal).
  - `.github/workflows/build-apk.yml`: CI/CD otomatis build APK (+ Signed AAB bila secrets tersedia) & publish ke GitHub Releases.
  - `.github/workflows/release-production.yml`: Workflow rilis produksi bump versi & upload Google Play Store.
