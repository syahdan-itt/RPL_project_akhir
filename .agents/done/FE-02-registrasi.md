# FE-02 Daftar sebagai petani dan beri persetujuan

**Calon petani** — Saya ingin membaca tujuan pemakaian data sebelum membuat akun petani.

| Informasi | Rincian |
|---|---|
| Layar | AUTH-02 dan AUTH-03 |
| Kebutuhan | REQ-D-01 / UC-01 |
| Prioritas G2 v2 | Must |
| Rujukan | §1.3, §4.1.3, §5.3, diagram 08 |
| Dependensi integrasi Flutter | FE-01 |
| Usulan branch baru | `feat/fe-02-registrasi` |
| PIC GitHub | @syahdan-itt |
| Branch aktif | feature/authentication |

## Kontrak data dan batas tugas

Supabase Auth dan layanan aktivasi tepercaya. Pencatatan lengkap peran, profil dan persetujuan masih dirancang.

## Kriteria penerimaan

- [x] Sediakan pendaftaran mandiri hanya untuk petani. Tampilkan tujuan dan versi kebijakan sebelum meminta persetujuan eksplisit.
- [x] Jika ditolak, hentikan alur sebelum membuat akun. Jika setuju, kirim satu permintaan dan tampilkan langkah verifikasi.
- [x] Setelah verifikasi, tunggu layanan mengonfirmasi profil petani, satu peran dan satu persetujuan aktif. Tampilkan cara melanjutkan bila aktivasi tertunda.
- [x] Uji tolak, setuju, ketuk dua kali dan kegagalan aktivasi. Pastikan penolakan tidak memanggil registrasi dan kegagalan tidak membuka beranda.

## Bukti pengerjaan

- lib/features/auth/presentation/pages/auth_gate.dart dan auth_pages.dart — AuthPages meminta persetujuan G2-v2 sebelum Auth signUp. Trigger provision menentukan peran dan data_consents. Akses petani menunggu profil serta satu persetujuan aktif.
- Dart format selesai. flutter test --no-pub lulus (7 tes termasuk test/widget_test.dart). flutter analyze --no-pub mengembalikan satu info bawaan di desa_pages.dart baris 406. Perbaikan berada di PR #6.
- `test/widget_test.dart` kini juga menguji persetujuan berhasil: satu panggilan `signUp` meski tombol diketuk dua kali, lalu kembali ke layar masuk dengan instruksi verifikasi. FakeAuth menguji penolakan, ketukan ganda dan kegagalan. SQL RLS mengonfirmasi satu persetujuan G2-v2 aktif pada petani contoh.
- GET anonim ke profiles, user_roles, data_consents ditolak dengan HTTP 401. SQL RLS diuji sebagai authenticated dengan identitas akun contoh dalam transaksi ROLLBACK. Login nyata melalui aplikasi belum diuji.
- [Contoh UI kelompok](../../docs/ui/authentication.png) — Render widget 390 × 844 dari salinan gabungan lokal memakai data sintetis dan Segoe UI. Font Plus Jakarta Sans belum tersedia. Kesesuaian penuh pada perangkat belum diverifikasi.
- Verifikasi email dan aktivasi akun baru secara live belum diuji; jalur UI dan guard aktivasi sudah diuji dengan fake repository.

Ikuti [panduan Kanban](../README.md).
