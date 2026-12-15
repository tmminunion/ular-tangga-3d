# PLAN — Ular Tangga 3D Nusantara

## Arsitektur Proyek
- **Engine**: Godot 4.5.2-stable (`GL Compatibility`, `1280×720`, `canvas_items` + `expand`, `sensorLandscape`).
- **Package ID**: `id.nufat.ulartangga3d`.
- **Peta File Utama**:
  - `scenes/Main.tscn` + `scripts/Main.gd`: Root controller & transisi instan dengan loading overlay.
  - `scripts/LobbyScreen.gd`: UI Lobby 2 kolom (4 tema arena + pengaturan jumlah pemain, Solo AI / Pass & Play, Klasik / Turbo).
  - `scripts/BoardThemes.gd`: Data 4 tema visual + konfigurasi pasangan tangga, ular, dan petak bintang Turbo.
  - `scripts/BoardBuilder3D.gd`: Generator prosedural papan 10×10 zig-zag (1–100), tangga 3D, ular 3D melengkung, pion 3D, dan dadu 3D.
  - `scripts/GameArena.gd`: State machine permainan, animasi dadu/pion/tangga/ular, AI otomatis, kamera orbit 360°, HUD, dan modal kemenangan.
  - `scripts/Sfx.gd`: Autoload audio synthesizer prosedural ringan (tanpa file audio eksternal).
  - `.github/workflows/build-apk.yml`: CI/CD otomatis build APK (+ Signed AAB bila secrets tersedia) & publish ke GitHub Releases.
  - `.github/workflows/release-production.yml`: Workflow rilis produksi bump versi & upload Google Play Store.
