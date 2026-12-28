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

- [ ] Pulihkan sesi yang masih sah. Arahkan petani, pemilik lahan, tengkulak dan perangkat desa ke beranda masing-masing.
- [ ] Jika profil atau peran belum siap, tampilkan status aktivasi. Jangan memberi peran petani secara otomatis.
- [ ] Tangani kredensial salah dan sesi kedaluwarsa. Saat keluar, kosongkan data pribadi dan cegah kembali ke halaman privat lewat tombol Kembali.
- [ ] Uji empat peran, akun tanpa peran dan logout lalu tekan Kembali. Pastikan layar milik akun sebelumnya tidak muncul.

## Bukti pengerjaan

- lib/features/auth/presentation/pages/auth_gate.dart dan auth_pages.dart — AuthGate membaca profiles, user_roles, roles dan profil khusus. Rute privat mengikuti peran. Pergantian sesi membangun ulang navigator.
- Dart format selesai. flutter test --no-pub lulus (2 tes termasuk test/widget_test.dart). flutter analyze --no-pub mengembalikan satu info bawaan di desa_pages.dart baris 406. Perbaikan berada di PR #6.
- Pemetaan empat peran dan penolakan peran kosong.
- GET anonim ke profiles, user_roles, data_consents ditolak dengan HTTP 401. Uji akun terautentikasi belum dijalankan.
- [Contoh UI kelompok](../../docs/ui/authentication.png) — Render widget 390 × 844 dari salinan gabungan lokal memakai data sintetis dan Segoe UI. Font Plus Jakarta Sans belum tersedia. Kesesuaian penuh pada perangkat belum diverifikasi.
- Pemulihan sesi, kedaluwarsa, logout dan tombol Kembali perlu diuji dengan akun nyata.

Ikuti [panduan Kanban](../README.md).
