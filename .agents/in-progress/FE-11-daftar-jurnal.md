# FE-11 Pilih kegiatan jurnal per lahan

**Petani** — Saya ingin membuka kegiatan pada lahan dan siklus yang benar.

| Informasi | Rincian |
|---|---|
| Layar | PTN-10 |
| Kebutuhan | REQ-F-01 / UC-08 |
| Prioritas G2 v2 | Must |
| Rujukan | §1.3, §4.1.2, diagram 07 |
| Dependensi integrasi Flutter | FE-10 |
| Usulan branch baru | `feat/fe-11-daftar-jurnal` |
| PIC GitHub | @syahdan-itt |
| Branch aktif | feature/daily-journal |

## Kontrak data dan batas tugas

PostgREST GET activities. Laporan SQL sudah menguji isolasi, tampilan Flutter perlu diuji.

## Kriteria penerimaan

- [x] Tampilkan kegiatan milik pengguna untuk jadwal terpilih. Cantumkan nama kegiatan, rencana tanggal serta status Belum, Selesai atau Ditunda.
- [x] Tangani daftar kosong dan kegagalan memuat. Ganti lahan tanpa menampilkan daftar dari pilihan lama.
- [x] Buka PTN-11 dengan ID kegiatan yang dipilih. Perbarui daftar ketika kembali dari detail.
- [x] Uji dua lahan dengan nama kegiatan sama dan respons jaringan yang terlambat. Pastikan detail dan daftar selalu sesuai pilihan terbaru.

## Bukti pengerjaan

- lib/features/petani/presentation/pages/journal.dart — Jurnal memuat activities menurut ID siklus aktif, menyediakan pencarian dan filter, lalu memuat ulang saat kembali.
- Dart format selesai. flutter test --no-pub lulus (4 tes termasuk test/journal_test.dart). flutter analyze --no-pub mengembalikan satu info bawaan di desa_pages.dart baris 406. Perbaikan berada di PR #6.
- Dua lahan dengan kegiatan bernama sama dan respons pertama terlambat. SQL RLS mengembalikan enam kegiatan petani dan nol kegiatan untuk tiga peran lain.
- GET anonim ke activities ditolak dengan HTTP 401. SQL RLS diuji sebagai authenticated dengan identitas akun contoh dalam transaksi ROLLBACK. Login nyata melalui aplikasi belum diuji.
- [Contoh UI kelompok](../../docs/ui/daily-journal.png) — Render widget 390 × 844 dari salinan gabungan lokal memakai data sintetis dan Segoe UI. Font Plus Jakarta Sans belum tersedia. Kesesuaian penuh pada perangkat belum diverifikasi.
- Belum ada petani kedua. Perlu pengujian dari perangkat.

Ikuti [panduan Kanban](../README.md).
