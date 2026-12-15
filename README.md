# Ular Tangga 3D Nusantara (`id.nufat.ulartangga3d`)

Game papan **Ular Tangga 3D** berbasis **Godot 4.5** untuk Android dengan 4 tema arena Nusantara & Fantasi, tangga & ular 3D animasi, dadu 3D, kamera orbit 360°, mode **Klasik** & **Turbo Power-Up**, serta **Solo vs AI** dan **Pass & Play (2P–4P)**.

## CI/CD GitHub Actions
- **Build otomatis (`build-apk.yml`)**: berjalan di setiap push ke `main` untuk validasi GDScript, export APK Android, dan publikasi ke GitHub Releases.
- **Rilis Produksi (`release-production.yml`)**: `workflow_dispatch` untuk bump versi otomatis, export Signed AAB, dan publikasi ke Google Play Store Production.
