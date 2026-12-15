# TODO — Ular Tangga 3D Nusantara (`id.nufat.ulartangga3d`)

Status Versi: **v1.0.0 (code 1)** — Godot 4.5.2-stable (GL Compatibility)

## Phase 1: Core Game & CI/CD (Done)
- [x] Inisialisasi proyek Godot 4.5 (`project.godot`, `export_presets.cfg`, ikon 512/192/adaptive, boot splash)
- [x] Katalog 4 tema papan 3D (`scripts/BoardThemes.gd`): Candi Nusantara, Taman Sakura, Kutub Kristal, Neon Cyberpunk
- [x] Pembangun papan 3D 10×10 zig-zag (`scripts/BoardBuilder3D.gd`): ubin bernomor 1–100, tangga 3D, ular 3D melengkung bermata bercahaya, pion 3D, dadu 3D ber-pip asli
- [x] Gameplay lengkap (`scripts/GameArena.gd`): lempar dadu 3D, lompat petak, bounce-back di 100, bonus dadu 6 (maks 2×), naik tangga, turun ular, Mode Turbo (Tameng Anti-Ular 🛡️ & Boost +3 ⚡), kamera orbit 360° + zoom, 2P–4P Solo AI & Pass & Play
- [x] Lobby responsif (`scripts/LobbyScreen.gd`), audio prosedural (`scripts/Sfx.gd`), & layar loading instan (`scripts/Main.gd`)
- [x] GitHub Actions CI/CD (`.github/workflows/build-apk.yml` & `release-production.yml`) + validator GDScript (`tools/check_gd.py`) + patch Android 16 large-screen (`tools/patch_android_large_screen.py`)

## Phase 2: Ekspansi & Online (Next)
- [ ] Integrasi Mabar Online (WebSocket room `thecuptip.nufat.id`) + Google Sign-In & Leaderboard
- [ ] Integrasi Google AdMob (Rewarded + Interstitial) & Hybrid DLC Map/Pion `.glb`
- [ ] Efek cuaca 3D per tema (sakura jatuh, salju kristal, kunang-kunang candi)
- [ ] Tambah keystore release (`ANDROID_KEYSTORE_BASE64`) & `PLAY_STORE_SERVICE_ACCOUNT_JSON` ke GitHub Secrets untuk rilis Play Store Production
