# FE-06 Susun tahap pemupukan varietas

**Perangkat desa** — Saya ingin menentukan kapan dan berapa banyak pupuk yang digunakan pada setiap tahap.

| Informasi | Rincian |
|---|---|
| Layar | DSA-05, Jadwal Pemupukan |
| Kebutuhan | Tahap pemupukan |
| Prioritas G2 v2 | Tidak ditetapkan di §1.3 |
| Rujukan | §2.3.2, §3.1.2, §6.2, diagram 14 |
| Dependensi integrasi Flutter | FE-05 |
| Usulan branch baru | `feat/fe-06-pemupukan` |
| PIC GitHub | @syahdan-itt |
| Branch aktif | feature/agricultural-guidelines |

## Kontrak data dan batas tugas

fertilization_stages pada versi acuan terpilih. Satu tahap memuat satu hari, jenis dan dosis.

## Kriteria penerimaan

- [x] Sediakan nomor tahap positif dan unik, hari sejak tanam mulai 0, jenis pupuk serta dosis positif dalam kg/ha.
- [x] Tampilkan kesalahan di dekat isian. Pertahankan masukan valid ketika tahap lain bermasalah.
- [x] Ikat tahap ke versi yang benar. Jangan mengubah contoh rentang hari atau pengamatan warna daun menjadi jadwal otomatis.
- [x] Masukkan nomor ganda, hari negatif dan dosis nol. Simpan contoh hari ke-7 dengan 50 kg/ha, lalu buka kembali.

## Bukti pengerjaan

- lib/features/perangkat_desa/presentation/pages/guide.dart — Tahap ditautkan ke variety_guideline_id pada versi belum terbit. Daftar dimuat ulang setelah penyimpanan.
- Dart format selesai. flutter test --no-pub lulus (3 tes termasuk test/guide_test.dart). flutter analyze --no-pub bersih.
- Tes lokal menolak nomor ganda, hari negatif dan dosis nol. SQL menyimpan dan membaca kembali Urea hari ke-7 sebesar 50 kg/ha sebelum rollback.
- GET anonim ke katam_guidelines, variety_guidelines, fertilization_stages ditolak dengan HTTP 401. SQL RLS diuji sebagai authenticated dengan identitas akun contoh dalam transaksi ROLLBACK. Login nyata melalui aplikasi belum diuji.
- [Contoh UI kelompok](../../docs/ui/agricultural-guidelines.png) — Render widget 390 × 844 dari salinan gabungan lokal memakai data sintetis dan Segoe UI. Font Plus Jakarta Sans belum tersedia. Kesesuaian penuh pada perangkat belum diverifikasi.
- Belum diuji dari perangkat terautentikasi.

Ikuti [panduan Kanban](../README.md).
