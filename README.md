# Veldez Mobile

Aplikasi Android untuk menjalankan agen AI langsung di ponsel. Chat, kendalikan perangkat, sambungkan ke komputer, dan personalisasi tampilan — semuanya dari satu aplikasi.

## Fitur

- **Agen AI di ponsel** — jalankan percakapan dan tugas langsung di perangkat, tanpa perlu server terpisah.
- **Remote desktop** — hubungkan Veldez ke komputer dan kendalikan dari mana saja.
- **Kontrol perangkat** — aksesibilitas, tugas latar belakang, Shizuku/ADB, dan kontrol layar.
- **Tema** — beberapa tema bawaan dan kustomisasi tampilan aplikasi.
- **Pet & kompanion** — karakter interaktif dan kompanion yang tampil di layar.
- **Plugin** — dukungan plugin lokal dan katalog komunitas.
- **Suara & visual** — input suara, balasan visual, dan kartu interaktif.
- **Multi-bahasa** — antarmuka tersedia dalam banyak bahasa.

## Unduh

APK rilis tersedia di halaman [Releases](https://github.com/dezzaiz/veldez-mobile/releases).

- Paket: `veldez-mobile-arm64.apk` (arm64)
- Checksum: `veldez-mobile-arm64.apk.sha256`
- APK rilis saat ini ditandatangani dengan debug key untuk pemasangan manual (sideload).

## Build

### GitHub Actions

Workflow ada di `.github/workflows/build-veldez.yml`.

- Push ke `main` atau jalankan manual lewat **Actions → Build Veldez Mobile → Run workflow**.
- Hasil build diunggah sebagai artifact `veldez-mobile-arm64`.
- Push tag `vX.Y.Z` akan membuat GitHub Release dan melampirkan APK.
- Build berjalan di runner `ubuntu-24.04` dan menyiapkan Flutter, Node, Java, Gradle, Android SDK, serta NDK yang dibutuhkan.

### Lokal

Kebutuhan: Flutter `3.47.7`, Node `24.22.3`, Java 17, Gradle `9.3.1`, Android SDK, dan NDK `28.2.13676358`.

```sh
bash runtime/build-runtime.sh arm64-v8a

cd app
flutter pub get --enforce-lockfile
printf 'sdk.dir=%s\nflutter.sdk=%s\n' "$ANDROID_HOME" "$FLUTTER_ROOT" > android/local.properties
cd ..

DSH_MAVEN_MIRRORS=0 bash tooling/build-apk.sh --no-companion --no-star -f arm64
```

APK akan berada di `app/build/app/outputs/flutter-apk/app-arm64-release.apk`.

## Struktur

```text
app/        aplikasi Flutter (UI, state, host Android)
packages/   paket Dart internal
runtime/    runtime agen dan bridge
tooling/    skrip build dan helper
sdk/        plugin SDK
market/     katalog plugin dan tema
```

## Lisensi

Proyek ini dilisensikan di bawah **AGPL-3.0**. Lihat [LICENSE](LICENSE) untuk teks lengkapnya.
