# Veldez Mobile

Veldez Mobile adalah fork/rebrand dari [dsh-go](https://github.com/ccch1mneyyy/dsh-Go)
(snapshot `main` commit `8d197d8`): aplikasi Flutter Android untuk DeepSeek Harness di ponsel. Nama tampilan diganti
menjadi **Veldez**; fitur hudup tetap diambil langsung dari source upstream,
termasuk **tema**, **pet/kompanion**, dan katalog komunitas.

## Yang berubah dari dsh-go

- Nama aplikasi: `Veldez` (launcher, notifikasi, UI, dialog).
- `applicationId`: `com.veldez.mobile` — bisa terpasang berdampingan dengan dsh-go.
- Update APK otomatis ke dsh-go dimatikan (`updatesDisabled` di
  `app/lib/update/update_config.dart`), jadi aplikasi tidak akan memasang APK
  dsh-go yang ditandatangani kunci berbeda.
- URL katalog komunitas (tema/pet/workshop) tetap menunjuk repo upstream, supaya
  isi komunitas yang sudah ada tetap bisa diakses.
- Package internal Kotlin (`io.github.ccch1mneyyy.dsh_app`) tidak di-rename; ini
  hanya namespace compile-time dan tidak terlihat pengguna.

## Build lewat GitHub Actions

Workflow: `.github/workflows/build-veldez.yml`.

- Push ke `main` atau jalankan manual **Actions → Build Veldez Mobile → Run workflow**.
- Hasil: artifact `veldez-mobile-arm64` berisi
  `veldez-mobile-arm64.apk` dan file SHA-256.
- Push tag `vX.Y.Z` (mis. `v2.3.4`) akan membuat GitHub Release dan melampirkan APK.
- APK release dibangun dengan debug key karena repo ini tidak menyimpan keystore
  produksi. Untuk distribusi publik, tambahkan keystore dan signing config sendiri.

Build lokal (butuh Flutter `3.47.7`, Node `24.22.3`, Java 17, Gradle `9.3.1`,
Android SDK + NDK `28.2.13676358`):

```sh
bash runtime/build-runtime.sh arm64-v8a
cd app && flutter pub get --enforce-lockfile
printf 'sdk.dir=%s\nflutter.sdk=%s\n' "$ANDROID_HOME" "$FLUTTER_ROOT" > android/local.properties
cd ..
DSH_MAVEN_MIRRORS=0 bash tooling/build-apk.sh --no-companion --no-star -f arm64
```

## Lisensi

Source upstream berlisensi AGPL-3.0; lihat [LICENSE](LICENSE) dan
[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md). Kredit untuk pembuat asli
dsh-go tetap berlaku.
