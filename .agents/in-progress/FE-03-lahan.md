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
- [ ] Koordinat boleh kosong. Jika diisi, wajib berpasangan dengan lintang −90 sampai 90 dan bujur −180 sampai 180. Jangan paksa GPS.
- [ ] Setelah tersimpan, perbarui pilihan lahan. Jangan sediakan pergantian pengelola atau persetujuan sewa. Pertahankan salinan luas pada jadwal lama.
- [ ] Uji lahan tanpa koordinat, hanya satu koordinat, luas nol dan dua akun petani. Pastikan data antarakun terpisah.

## Bukti pengerjaan

- Perubahan Flutter dan berkas terkait
- Perintah uji dan hasil aktual
- Hasil uji integrasi atau bukti layar dengan data sintetis
- Hambatan atau kontrak yang masih ditunggu

Ikuti [panduan Kanban](../README.md). Status mengikuti lokasi berkas. Pertahankan nama berkas saat dipindah.
