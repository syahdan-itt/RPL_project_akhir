# FE-04 Kelola pedoman Katam per kecamatan

**Perangkat desa** — Saya ingin menerbitkan rentang tanam yang sesuai dengan musim dan wilayah tugas.

| Informasi | Rincian |
|---|---|
| Layar | Kelola Acuan, Pedoman Katam |
| Kebutuhan | REQ-F-06 |
| Prioritas G2 v2 | Tidak ditetapkan di §1.3 |
| Rujukan | §3.1.2, §4.2.1, §6.1, diagram 14 dan 19 |
| Dependensi integrasi Flutter | FE-01 |
| Usulan branch baru | `feat/fe-04-katam` |
| PIC GitHub | @syahdan-itt |
| Branch aktif | feature/agricultural-guidelines |

## Kontrak data dan batas tugas

Data wilayah petugas dan katam_guidelines. Periksa kontrak verifikasi yang tersedia.

## Kriteria penerimaan

- [x] Tampilkan kecamatan tugas, musim 1–3, awal dan akhir periode, sumber serta tahun sumber.
- [x] Tolak musim di luar batas dan tanggal akhir sebelum tanggal awal. Bedakan pedoman yang belum diverifikasi dari yang sudah terbit.
- [x] Minta konfirmasi verifikasi. Segarkan daftar setelah berhasil. Jangan menimpa pedoman yang masih dirujuk jadwal lama.
- [ ] Coba musim 4, rentang terbalik dan akses wilayah lain. Pastikan pengguna tanpa peran desa tidak bisa menerbitkan pedoman.

## Bukti pengerjaan

- lib/features/perangkat_desa/presentation/pages/guide.dart — Kecamatan mengikuti village_officials. Pedoman katam_guidelines yang belum terbit dapat diedit dan memerlukan konfirmasi verifikasi terpisah.
- Dart format selesai. flutter test --no-pub lulus (3 tes termasuk test/guide_test.dart). flutter analyze --no-pub bersih.
- Tes lokal menolak musim 4 dan rentang terbalik. SQL RLS menolak wilayah lain, menerima verifikasi, lalu mencegah perubahan pedoman terbit.
- GET anonim ke katam_guidelines, variety_guidelines, fertilization_stages ditolak dengan HTTP 401. SQL RLS diuji sebagai authenticated dengan identitas akun contoh dalam transaksi ROLLBACK. Login nyata melalui aplikasi belum diuji.
- [Contoh UI kelompok](../../docs/ui/agricultural-guidelines.png) — Render widget 390 × 844 dari salinan gabungan lokal memakai data sintetis dan Segoe UI. Font Plus Jakarta Sans belum tersedia. Kesesuaian penuh pada perangkat belum diverifikasi.
- Alur penerbitan dari perangkat belum diuji.

Ikuti [panduan Kanban](../README.md).
