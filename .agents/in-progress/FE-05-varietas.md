# FE-05 Atur umur dan versi acuan varietas

**Perangkat desa** — Saya ingin menetapkan dasar umur agar estimasi dihitung dari tanggal yang benar.

| Informasi | Rincian |
|---|---|
| Layar | DSA-05, Edit Acuan |
| Kebutuhan | Acuan varietas |
| Prioritas G2 v2 | Tidak ditetapkan di §1.3 |
| Rujukan | §2.3.2, §3.1.2, §6.1, diagram 14 dan 19 |
| Dependensi integrasi Flutter | FE-01 |
| Usulan branch baru | `feat/fe-05-varietas` |
| PIC GitHub | @syahdan-itt |
| Branch aktif | feature/agricultural-guidelines |

## Kontrak data dan batas tugas

rice_varieties dan variety_guidelines. Pisahkan referensi publikasi dari pedoman operasional.

## Kriteria penerimaan

- [x] Tampilkan varietas, umur dalam hari, versi dan pilihan Sejak semai (HSS) atau Sejak tanam (HST). Umur harus positif.
- [x] Tampilkan status verifikasi dan arsip. Untuk perubahan pada acuan terpakai, buat versi baru dan pertahankan versi lama.
- [x] Tampilkan penolakan versi ganda dari layanan. Pedoman baru tidak otomatis mengganti acuan pada siklus lama.
- [ ] Ubah basis pada acuan terverifikasi. Pastikan versi lama tetap dapat ditampilkan pada jadwal sebelumnya.

## Bukti pengerjaan

- lib/features/perangkat_desa/presentation/pages/guide.dart — Form memisahkan rice_varieties dari variety_guidelines. Versi baru memakai INSERT, menampilkan HSS/HST, status dan arsip. Kesalahan 23505 ditangani.
- Dart format selesai. flutter test --no-pub lulus (3 tes termasuk test/guide_test.dart). flutter analyze --no-pub bersih.
- Tes lokal menolak umur nol. SQL RLS menolak versi ganda dan mempertahankan v1 HST setelah pembuatan v2 HSS.
- GET anonim ke katam_guidelines, variety_guidelines, fertilization_stages ditolak dengan HTTP 401. SQL RLS diuji sebagai authenticated dengan identitas akun contoh dalam transaksi ROLLBACK. Login nyata melalui aplikasi belum diuji.
- [Contoh UI kelompok](../../docs/ui/agricultural-guidelines.png) — Render widget 390 × 844 dari salinan gabungan lokal memakai data sintetis dan Segoe UI. Font Plus Jakarta Sans belum tersedia. Kesesuaian penuh pada perangkat belum diverifikasi.
- Perlu pemeriksaan layar jadwal lama dengan versi berbeda.

Ikuti [panduan Kanban](../README.md).
