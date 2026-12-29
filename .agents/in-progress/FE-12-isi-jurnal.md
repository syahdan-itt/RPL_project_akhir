# FE-12 Simpan catatan dan status kegiatan

**Petani** — Saya ingin mencatat kegiatan yang benar-benar sudah dilakukan atau ditunda.

| Informasi | Rincian |
|---|---|
| Layar | PTN-11 |
| Kebutuhan | REQ-F-01 / UC-08 |
| Prioritas G2 v2 | Must |
| Rujukan | §4.1.2, §5.3, diagram 07 dan 20 |
| Dependensi integrasi Flutter | FE-11 |
| Usulan branch baru | `feat/fe-12-isi-jurnal` |
| PIC GitHub | @syahdan-itt |
| Branch aktif | feature/daily-journal |

## Kontrak data dan batas tugas

PostgREST PATCH activities. Periksa jumlah baris yang benar-benar berubah.

## Kriteria penerimaan

- [x] Petakan Belum ke not_started, Selesai ke done dan Ditunda ke postponed. Sertakan journal_note.
- [x] Minta konfirmasi untuk Selesai. Isi completed_at hanya untuk done dan kosongkan untuk status lain.
- [x] Hanya respons satu baris target yang boleh ditampilkan sebagai sukses. Jika ditolak atau nol baris, simpan isian di layar dan tawarkan coba lagi.
- [x] Uji batal konfirmasi, done ke postponed, catatan kosong dan PATCH nol baris. Periksa waktu selesai dan pesan yang tampil.

## Bukti pengerjaan

- lib/features/petani/presentation/pages/journal.dart — PATCH activities membatasi ID kegiatan dan jadwal. Sukses mensyaratkan satu baris target. Pengguna dapat mencoba lagi tanpa mengetik ulang.
- Dart format selesai. flutter test --no-pub lulus (4 tes termasuk test/journal_test.dart). flutter analyze --no-pub mengembalikan satu info bawaan di desa_pages.dart baris 406. Perbaikan berada di PR #6.
- Konfirmasi dibatalkan, done menjadi postponed, waktu selesai, catatan kosong dan hasil gagal setara nol baris. SQL berhasil mengubah done menjadi postponed dengan completed_at kosong dan mengembalikan nol baris untuk ID jadwal lain.
- GET anonim ke activities ditolak dengan HTTP 401. SQL RLS diuji sebagai authenticated dengan identitas akun contoh dalam transaksi ROLLBACK. Login nyata melalui aplikasi belum diuji.
- [Contoh UI kelompok](../../docs/ui/daily-journal.png) — Render widget 390 × 844 dari salinan gabungan lokal memakai data sintetis dan Segoe UI. Font Plus Jakarta Sans belum tersedia. Kesesuaian penuh pada perangkat belum diverifikasi.
- PATCH melalui aplikasi terautentikasi belum diuji.

Ikuti [panduan Kanban](../README.md).
