# RPL Flutter

Fondasi aplikasi Flutter dengan struktur berbasis fitur.

## Struktur `lib/`

```text
lib/
  features/
    auth/
      data/                 # Integrasi Supabase Auth
      presentation/pages/   # Login, registrasi, dan session gate
    home/
      presentation/pages/
  core/
    theme/                  # Tema dan style global
  main.dart                 # Entry point, konfigurasi app, dan daftar route
```

Pisahkan kode berikutnya berdasarkan fitur. Letakkan widget yang dipakai lintas
fitur di `lib/core/widgets/`, lalu tambahkan lapisan `data/` atau `domain/`
hanya saat fitur membutuhkannya.

## Assets

Simpan gambar di `assets/images/`, ikon di `assets/icons/`, dan file font di
`assets/fonts/`. Direktori gambar dan ikon sudah didaftarkan pada `pubspec.yaml`.
Daftarkan font di bagian `flutter.fonts` pada `pubspec.yaml` ketika file font
ditambahkan.

Setelah menambah aset, jalankan `flutter pub get`. Contoh pemakaian:

```dart
Image.asset('assets/images/nama_gambar.png')
```

## Halaman dan route

`lib/main.dart` adalah tempat mendaftarkan halaman pada `MyApp.routes` dan
menentukan halaman awal melalui `MyApp.initialRoute`. Implementasi UI halaman
berada pada folder fitur terkait. Tambahkan route di `main.dart` saat halaman
baru dibuat.

## Supabase Auth dan environment

1. Salin `.env.example` menjadi `.env`.
2. Isi `SUPABASE_URL` dan `SUPABASE_PUBLISHABLE_KEY` dari pengaturan API project
   Supabase, lalu jalankan `flutter pub get`.
3. Aktifkan provider Email di Supabase Authentication. Jika konfirmasi email
   aktif, atur juga URL redirect untuk aplikasi di pengaturan Authentication.

Aplikasi memakai anon/publishable key untuk client. Jangan masukkan `service_role`
key ke aplikasi mobile: file `.env` ikut dibundel ke aplikasi dan bukan tempat
penyimpanan rahasia. Lindungi data dengan Row Level Security (RLS) dan policies
di Supabase. File `.env` lokal diabaikan Git; jangan commit nilai konfigurasi
privat.

## Menjalankan dan memeriksa

```sh
flutter pub get
flutter run
flutter analyze
flutter test
```

## VS Code

Pengaturan workspace di `.vscode/settings.json` membatasi Java ke mode ringan
dan mematikan auto-detect Gradle agar tooling Java tidak mengimpor proyek
Android untuk pekerjaan Flutter sehari-hari. `.vscode/extensions.json` juga
menandai ekstensi Java dan Gradle sebagai tidak direkomendasikan.

VS Code tidak menyediakan cara untuk menonaktifkan ekstensi yang sudah terpasang
melalui file pengaturan workspace. Untuk mematikannya khusus di proyek ini,
buka Extensions, pilih ekstensi Java/Gradle, klik ikon roda gigi, lalu pilih
**Disable (Workspace)**. Pengaturan Flutter/Dart tetap aktif.
