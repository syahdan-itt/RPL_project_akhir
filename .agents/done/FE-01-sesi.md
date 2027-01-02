# FE-01 Masuk dan buka beranda sesuai peran

**Semua pengguna** — Saya ingin masuk dan melihat menu sesuai kewenangan saya.

| Informasi | Rincian |
|---|---|
| Layar | Login dan navigasi |
| Kebutuhan | Sesi dan peran |
| Prioritas G2 v2 | Tidak ditetapkan di §1.3 |
| Rujukan | §2.3, §3.1.1, §3.2–3.3, diagram 01–03 |
| Dependensi integrasi Flutter | Dapat dimulai mandiri |
| Usulan branch baru | `feat/fe-01-sesi` |
| PIC GitHub | @syahdan-itt |
| Branch aktif | feature/authentication |

## Kontrak data dan batas tugas

Supabase Auth dan profil aplikasi. Relasi profil tersedia, login Flutter belum teruji.

## Kriteria penerimaan

- [x] Pulihkan sesi yang masih sah. Arahkan petani, pemilik lahan, tengkulak dan perangkat desa ke beranda masing-masing.
- [x] Jika profil atau peran belum siap, tampilkan status aktivasi. Jangan memberi peran petani secara otomatis.
- [x] Tangani kredensial salah dan sesi kedaluwarsa. Saat keluar, kosongkan data pribadi dan cegah kembali ke halaman privat lewat tombol Kembali.
- [x] Uji empat peran, akun tanpa peran dan logout lalu tekan Kembali. Pastikan layar milik akun sebelumnya tidak muncul.

## Bukti pengerjaan

- lib/features/auth/presentation/pages/auth_gate.dart dan auth_pages.dart — AuthGate membaca profiles, user_roles, roles dan profil khusus. Rute privat mengikuti peran. Pergantian sesi membangun ulang navigator.
- Dart format selesai. Test sesi dan widget mencakup empat peran, role kosong, logout/back, sesi kedaluwarsa, dan kredensial login salah. `flutter test --no-pub` dan `flutter analyze --no-pub` dicoba ulang pada checkout ini, tetapi proses Flutter tidak mengeluarkan hasil dan harus dihentikan; verifikasi CI tetap diperlukan.
- Widget test/session_test.dart memakai sesi sintetis untuk empat peran, rute terlarang, logout lalu Kembali, peran kosong dan kedaluwarsa. SQL RLS empat akun contoh mengembalikan tepat satu profil dan peran masing-masing.
- GET anonim ke profiles, user_roles, data_consents ditolak dengan HTTP 401. SQL RLS diuji sebagai authenticated dengan identitas akun contoh dalam transaksi ROLLBACK. Login nyata melalui aplikasi belum diuji.
- [Contoh UI kelompok](../../docs/ui/authentication.png) — Render widget 390 × 844 dari salinan gabungan lokal memakai data sintetis dan Segoe UI. Font Plus Jakarta Sans belum tersedia. Kesesuaian penuh pada perangkat belum diverifikasi.
- Masuk ulang dengan Supabase Auth dan pemulihan sesi perangkat belum diuji.

## Perubahan FE-01

- `AuthRepository` kini menyediakan `resetPassword`, sehingga alur lupa kata sandi dapat diinjeksikan dan diuji tanpa memanggil singleton Supabase langsung.
- Pesan `AuthException` login dibedakan untuk kredensial salah dan email belum terverifikasi, tanpa membocorkan detail akun.
- Test widget menutup jalur kredensial salah; test sesi yang ada menutup pemulihan sesi, pembatasan rute, logout/back, role kosong, dan expiry.

## Catatan verifikasi

Login nyata, pemulihan sesi perangkat, email verifikasi, dan expiry token dari proyek Supabase masih harus diverifikasi manual/CI dengan kredensial uji. Tidak diperlukan Edge Function untuk FE-01; otorisasi tetap ditentukan oleh Supabase Auth, query profil, dan RLS.

Ikuti [panduan Kanban](../README.md).
