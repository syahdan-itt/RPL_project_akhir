# FE-03 Tambah, pilih dan perbarui lahan

**Petani** — Saya ingin mengelola lahan sendiri agar jadwal dan jurnal tidak tertukar.

| Informasi | Rincian |
|---|---|
| Layar | Daftar dan formulir lahan |
| Kebutuhan | REQ-F-04 |
| Prioritas G2 v2 | Tidak ditetapkan di §1.3 |
| Rujukan | §2.3, §3.1.3, diagram 18, DBML lands |
| Dependensi integrasi Flutter | FE-01 |
| Usulan branch baru | `feat/fe-03-lahan` |
| PIC GitHub | @syahdan-itt |
| Branch aktif | feature/land-management |

## Kontrak data dan batas tugas

PostgREST, lands dan districts. Identitas pengelola berasal dari sesi petani.

## Kriteria penerimaan

- [ ] Tampilkan hanya lahan sendiri serta keadaan kosong. Sediakan nama, lokasi, kecamatan dan luas positif dalam hektare.
- [x] Koordinat boleh kosong. Jika diisi, wajib berpasangan dengan lintang −90 sampai 90 dan bujur −180 sampai 180. Jangan paksa GPS.
- [ ] Setelah tersimpan, perbarui pilihan lahan. Jangan sediakan pergantian pengelola atau persetujuan sewa. Pertahankan salinan luas pada jadwal lama.
- [ ] Uji lahan tanpa koordinat, hanya satu koordinat, luas nol dan dua akun petani. Pastikan data antarakun terpisah.

## Bukti pengerjaan

- lib/features/petani/presentation/pages/land.dart — Daftar, detail, tambah dan edit lands mengikuti farmers.user_id dan districts. PATCH tidak mengirim pengelola, kecamatan atau luas siklus lama.
- Dart format selesai. flutter test --no-pub lulus (3 tes termasuk test/land_test.dart). flutter analyze --no-pub mengembalikan satu info bawaan di desa_pages.dart baris 406. Perbaikan berada di PR #6.
- Koordinat kosong, parsial, bujur di luar rentang, luas nol dan daftar kecamatan kosong.
- GET anonim ke lands ditolak dengan HTTP 401. Uji akun terautentikasi belum dijalankan.
- [Contoh UI kelompok](../../docs/ui/land-management.png) — Render widget 390 × 844 dari salinan gabungan lokal memakai data sintetis dan Segoe UI. Font Plus Jakarta Sans belum tersedia. Kesesuaian penuh pada perangkat belum diverifikasi.
- Perlu dua akun petani. GRANT UPDATE tidak mencakup district_id sehingga kecamatan dikunci setelah pembuatan.

Ikuti [panduan Kanban](../README.md).
