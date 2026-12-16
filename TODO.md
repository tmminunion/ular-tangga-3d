# TODO — Ular Tangga 3D Nusantara (`id.nufat.ulartangga3d`)

Status Versi: **v1.2.0 (code 3)** — Godot 4.5.2-stable (GL Compatibility)

## Phase 1: Core Game & CI/CD (Done)
- [x] Inisialisasi proyek Godot 4.5 (`project.godot`, `export_presets.cfg`, ikon 512/192/adaptive, boot splash)
- [x] Katalog 4 tema papan 3D (`scripts/BoardThemes.gd`): Candi Nusantara, Taman Sakura, Kutub Kristal, Neon Cyberpunk
- [x] Pembangun papan 3D 10×10 zig-zag (`scripts/BoardBuilder3D.gd`): ubin bernomor 1–100, tangga 3D, ular 3D melengkung bermata bercahaya, pion 3D, dadu 3D ber-pip asli
- [x] Gameplay lengkap (`scripts/GameArena.gd`): lempar dadu 3D, lompat petak, bounce-back di puncak, bonus dadu 6 (maks 2×), naik tangga, turun ular, Mode Turbo (Tameng Anti-Ular 🛡️ & Boost +3 ⚡), kamera orbit 360° + zoom, 2P–4P Solo AI & Pass & Play
- [x] Lobby responsif (`scripts/LobbyScreen.gd`), audio prosedural (`scripts/Sfx.gd`), & layar loading instan (`scripts/Main.gd`)
- [x] GitHub Actions CI/CD (`.github/workflows/build-apk.yml` & `release-production.yml`) + validator GDScript (`tools/check_gd.py`) + patch Android 16 large-screen (`tools/patch_android_large_screen.py`)

## Phase 1.5: Mode Menara Kota 3D — 10 Lantai & Perosotan Spiral (Done)
- [x] Tambah arena unggulan `menara_kota` (`layout: "tower"`, `max_tile: 50`) di `scripts/BoardThemes.gd`
- [x] Bangun generator prosedural `scripts/TowerBuilder3D.gd`: gedung 10 lantai × 5 petak, plang angka warna-warni 1–10, gerbang START karpet merah + 2 banner tiang, mahkota atap "ULAR TANGGA" + dadu 3D & bintang emas, tangga besar kiri berlampu kuning, tangga kayu antar-lantai, perosotan spiral raksasa merah–kuning, pepohonan & latar kota
- [x] Integrasi Mode Menara di `scripts/GameArena.gd`: langit biru cerah (`ProceduralSkyMaterial`), auto-follow kamera vertikal, pan vertikal + orbit, animasi meluncur spiral mengikuti kurva perosotan, HUD `Lt.X · Petak Y / 50`
- [x] Upgrade UI `scripts/LobbyScreen.gd`: kartu Unggulan lebar penuh untuk Menara Kota 3D + grid 2×2 Papan Klasik 10×10
- [x] Poles kejelasan gameplay Menara 3D (v1.2.0): pion besar + badge `P1/P2/B2` + cincin sorotan emas, balkon lebih maju & plang `LT.1–10` tidak menghalangi pion, label tujuan (`3 🪜13`, `15 🎢5`) menghadap depan, panah arah zig-zag `▶/◀`, corong perosotan kanan, kamera `🎯 FOKUS` & `🏢 FULL`, banner hasil dadu, legenda mini, serta auto-kirim APK via GitHub Actions ke Telegram

## Phase 2: Ekspansi & Online (Next)
- [ ] Integrasi Mabar Online (WebSocket room `thecuptip.nufat.id`) + Google Sign-In & Leaderboard
- [ ] Integrasi Google AdMob (Rewarded + Interstitial) & Hybrid DLC Map/Pion `.glb`
- [ ] Efek cuaca 3D per tema (sakura jatuh, salju kristal, kunang-kunang candi)
- [ ] Tambah keystore release (`ANDROID_KEYSTORE_BASE64`) & `PLAY_STORE_SERVICE_ACCOUNT_JSON` ke GitHub Secrets untuk rilis Play Store Production
