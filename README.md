# VINZZBEATZ Studio

DAW mini berbasis web untuk menyusun lagu: piano roll, synth vokal, generator lagu 4 suara, impor/ekspor MIDI, ekspor WAV, dan Audio-to-MIDI. Dibungkus jadi aplikasi Android (WebView) yang jalan offline.

> **Status:** logika inti (parser/penulis MIDI, generator, encoder WAV, Audio-to-MIDI) sudah dites lewat Node/jsdom. Tampilan, sentuhan jari, dan hasil suara perlu dicek langsung di HP.

## Fitur

- **Piano roll** dengan 3 alat: Gambar, Pindah (seret not, tarik ujung kanan untuk memanjangkan), Hapus.
- **Snap** 1/1 sampai 1/16, zoom, ketuk penggaris untuk titik mulai, ketuk tuts untuk mendengar nada.
- **Sampai 12 track**, tiap track punya vokal (A/E/I/O/U), volume, layer suara, detune, vibrato, dan napas.
- **Synth vokal formant:** sawtooth lewat 3 filter band-pass paralel, ditambah vibrato, layering, noise napas, dan reverb.
- **Generator lagu:** pilih nada dasar, mayor/minor, progresi, dan panjang (4/8/16 bar). Hasilnya lead, alto, tenor, dan bass.
- **Audio-to-MIDI:** unggah WAV/MP3/OGG, deteksi pitch (melodi/vokal) atau transient drum, lalu pasang ke track.
- **Impor MIDI** (`.mid`): tiap track jadi satu suara, tempo ikut terbaca, drum (channel 10) dilewati.
- **Ekspor:** MIDI, WAV (stereo 44,1 kHz), proyek `.json`, dan daftar not dalam bentuk teks.
- **Urungkan**, simpan otomatis di perangkat (localStorage), tema gelap ala FL Studio.
- **Sample Vault:** sample audio tersimpan di IndexedDB dan bisa dipakai ulang di track audio.

## Batasan

- Bukan Vocaloid: hanya bunyi vokal panjang, tidak bisa menyanyikan lirik.
- Tidak ada resynthesis sample seperti Harmor. Untuk itu, ekspor MIDI lalu buka di FL Studio.
- Tidak ada playlist/pattern terpisah, mixer dengan insert effect, automation, atau rekam audio dari mikrofon (izin mikrofon memang sengaja tidak dipakai).
- Impor MIDI hanya memakai tempo pertama di file.
- Latency audio browser/WebView lebih tinggi daripada DAW desktop. Cocok untuk menyusun ide, bukan rekam langsung.
- Ekspor WAV lagu yang sangat panjang menghasilkan file besar; penyimpanan lewat AndroidBridge memakai base64, jadi di HP lama bisa lambat.

## Isi project

```
vinzzacc/
├── build.gradle, settings.gradle, gradle.properties
├── gradlew, gradlew.bat, gradle/wrapper/   (Gradle 8.7)
├── index.html                              (redirect ke aplikasi web, untuk GitHub Pages)
└── app/
    ├── build.gradle                        (AGP 8.5.2, minSdk 24, target 34)
    ├── proguard-rules.pro
    └── src/main/
        ├── AndroidManifest.xml
        ├── assets/index.html               <- seluruh DAW (satu file HTML)
        ├── java/com/vinzzbeatz/studio/MainActivity.java
        └── res/                            (nama app, tema, ikon)
```

- `assets/index.html` berisi seluruh aplikasi (HTML, CSS, JavaScript). Bisa juga dibuka sendiri di browser.
- `MainActivity.java` membuka `index.html` lewat `WebViewAssetLoader` (origin virtual `https://appassets.androidplatform.net`). Origin https inilah yang membuat localStorage, IndexedDB, dan Worker Audio-to-MIDI bekerja — kalau dimuat lewat `file://`, penyimpanan sering gagal karena origin-nya opaque.
- Ekspor file disimpan ke folder **Download** lewat MediaStore (Android 10+) atau file langsung (Android 9 ke bawah).

## Cara build APK

Kebutuhan: **Android Studio** (versi terbaru), JDK 17 (bawaan Android Studio), dan koneksi internet untuk sinkronisasi Gradle pertama (mengunduh `androidx.webkit`).

1. Buka folder ini di Android Studio (**File → Open**).
2. Tunggu **Gradle sync** selesai.
3. Colok HP (aktifkan USB debugging) lalu klik **Run**, atau pilih **Build → Build Bundle(s)/APK(s) → Build APK(s)**.
4. File APK ada di `app/build/outputs/apk/debug/app-debug.apk`. Kirim ke HP lalu install.

Atau dari terminal (butuh Android SDK + JDK 17):

```sh
./gradlew assembleDebug
```

Syarat perangkat: **Android 7.0 (API 24) atau lebih baru**.

## Cara pakai singkat

1. Buka tab **PROJECT** di Browser: muat contoh, impor file `.mid`/proyek, atau buat lagu lewat generator.
2. Buka **Playlist**: pilih track, ketuk clip untuk masuk ke Piano Roll. Pakai alat Gambar/Pindah/Hapus.
3. Buka tab **PLUGINS / MIXER** di Browser untuk ganti vokal, vibrato, layer, napas, dan reverb per track.
4. Tekan **Putar**. Untuk menyimpan hasil, pakai tombol di tab **PROJECT → Ekspor**.

## Mengganti ikon dan nama

- Nama app: `app/src/main/res/values/strings.xml`.
- Ikon: ganti `app/src/main/res/mipmap-xxxhdpi/ic_launcher.png` (saat ini placeholder, hanya satu densitas — tambahkan densitas lain kalau mau tajam di semua HP).
- Package/applicationId: `com.vinzzbeatz.studio` di `app/build.gradle`, dan folder `java/com/vinzzbeatz/studio` harus sama dengan package di `MainActivity.java`.

## Pemecahan masalah

| Masalah | Coba ini |
|---|---|
| Gradle sync gagal | Pastikan online, lalu **File → Sync Project with Gradle Files**. Cek JDK 17 di pengaturan Gradle. |
| `./gradlew` tidak ditemukan / tidak bisa jalan | File `gradlew`, `gradlew.bat`, dan `gradle/wrapper/gradle-wrapper.jar` sudah ada di repo. Di Linux/Mac jalankan `chmod +x gradlew` dulu. |
| Layar putih saat dibuka | Pastikan `app/src/main/assets/index.html` ada, lalu build ulang (**Build → Clean Project**). |
| Tidak ada suara | Ketuk layar sekali dulu (browser butuh interaksi sebelum audio). Cek volume media HP dan volume track. |
| Proyek/sample tidak tersimpan | Di versi lama app dimuat lewat `file://` sehingga localStorage/IndexedDB gagal. Versi sekarang memakai `WebViewAssetLoader`. Bersihkan data app sekali setelah update, lalu coba lagi. |
| Tidak bisa pilih file MIDI/audio | Pastikan file berekstensi `.mid`/`.midi` atau `.wav`/`.mp3`/`.ogg`. Coba buka dari penyimpanan internal. |
| WAV/MIDI tidak muncul di Download | Cek toast di layar (app menampilkan pesan sukses/gagal beserta alasannya). Cari di folder **Download** lewat app File. |
| Not terlalu tinggi/rendah saat impor | Ubah dengan tombol **Naik oktaf / Turun oktaf** di tab Suara. |
| Error muncul sebagai toast | Ketuk toast-nya untuk menutup. Catat pesan error lengkapnya (pesan + nomor baris) saat melapor. |

## Catatan teknis

- Audio memakai Web Audio API: oscillator sawtooth, filter band-pass, convolver (reverb buatan), dan compressor di master.
- Ekspor WAV merender lewat `OfflineAudioContext`, lalu disimpan ke folder Download lewat jembatan JavaScript `AndroidBridge.save(...)`.
- Impor/ekspor MIDI ditulis sendiri (format 1, 480 PPQ), tanpa library tambahan.
- Audio-to-MIDI jalan di Web Worker (Blob worker) supaya UI tidak nge-freeze saat analisis.
- Lagu contoh dan hasil generator adalah komposisi orisinal untuk latihan.

## Perbaikan 2026-11-30

- `MainActivity.java` dipindah ke folder yang sesuai package (`com/vinzzbeatz/studio`, sebelumnya di `com/melvox/app` — Android Studio memberi warning dan rawan salah resolve).
- WebView beralih dari `file:///android_asset/` ke `WebViewAssetLoader` (origin https), supaya localStorage / IndexedDB / Worker tidak gagal.
- Ekspor ke Download memakai MediaStore di Android 10+, dengan pesan error yang jelas (sebelumnya `File` langsung + toast generik "Gagal menyimpan file").
- `proguard-rules.pro` yang hilang ditambahkan (build release sebelumnya gagal karena file ini dirujuk tapi tidak ada).
- `gradlew` / `gradlew.bat` / `gradle-wrapper.jar` ditambahkan (sebelumnya tidak ada, jadi tidak bisa build dari terminal).
- Tema `Theme.Melvox` diperbaiki (parent AppCompat, dipakai di Manifest — sebelumnya Manifest memakai tema lain dan tema ini menganggur) dan izin `RECORD_AUDIO` yang tidak pernah dipakai dihapus.
- `index.html` di root repo sebelumnya kosong (0 byte) — sekarang redirect ke aplikasi, jadi GitHub Pages tidak blank.
- Nama diseragamkan jadi **VINZZBEATZ Studio** (sebelumnya bercampur: Acapella Studio / Melvox / VINZZBEATZ).
- Topbar di HP portrait sekarang membungkus ke baris kedua dan tombol minimal 32px (sebelumnya overflow horizontal, tombol LCD/Keys tidak kelihatan di layar 360px). Toast error kini bisa ditutup dengan mengetuknya dan pesannya lebih jelas.
- **Visual polish v2:** tetap dark ala FL Studio, tapi palet lebih dalam (background lebih gelap, panel ber-gradient), kontras teks naik, radius konsisten 8-10px, topbar 46px, transport 54px dengan tombol Play 46px + glow, playlist row 52px, clip dengan bayangan dan radius 8px, keyboard lebih tinggi, scrollbar tipis senada tema, dan feedback hover/active di semua tombol. Hanya CSS — tidak ada class/id/JS yang diubah, jadi fungsinya tetap sama.
- **Layout FL Studio Mobile (2026-11-30):** mengikuti pola workspace FLM (Image-Line): Home, Playlist, Rack, Main Mixer, Editors (Piano Roll), Keyboard. Navigasi bawah 5 tab — Playlist, Rack, Piano Roll, Mixer, Browser — dengan tombol Home (🏠) di topbar untuk membuka Project (simpan/ekspor). View **Mixer baru**: strip per channel + Master, fader volume vertikal, tombol Mute/Solo, ketuk channel untuk membuka Piano Roll. Rack/Browser kini bisa fullscreen sebagai workspace, bukan cuma drawer samping. Transport dirombak ala FLM: Play hijau besar (50px), Record merah. Semua logika audio/MIDI lama dipertahankan; `switchWorkspace()` terpisah dari `switchMainView()` supaya playhead dan Piano Roll tidak rusak saat pindah tab.
- **UI v3 dari screenshot HP (2026-11-30 23:26):** topbar dirombak jadi 2 baris tetap — baris atas Home + logo + LCD posisi, baris bawah tools (Snap, Audio→MIDI, Keys, Browser) yang bisa di-scroll; di layar lebar kembali 1 baris. Sebelumnya topbar membungkus jadi 3 baris dan LCD sendirian di baris ke-3. Header track di portrait dilebarkan 144px → 180px (ruler, playhead, dan meter ikut diselaraskan di CSS + JS `headW`) supaya "MASTER", "Plucked", dan "Audio Track" tidak terpotong. Transport kini bisa di-scroll horizontal — sebelumnya UNDO terpotong setengah dan tombol +AUDIO hilang. Area kosong playlist diberi garis grid bar, dan playhead diberi kepala segitiga ala FLM.
