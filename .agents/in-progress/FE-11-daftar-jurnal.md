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

- [ ] Tampilkan kegiatan milik pengguna untuk jadwal terpilih. Cantumkan nama kegiatan, rencana tanggal serta status Belum, Selesai atau Ditunda.
- [ ] Tangani daftar kosong dan kegagalan memuat. Ganti lahan tanpa menampilkan daftar dari pilihan lama.
- [ ] Buka PTN-11 dengan ID kegiatan yang dipilih. Perbarui daftar ketika kembali dari detail.
- [ ] Uji dua lahan dengan nama kegiatan sama dan respons jaringan yang terlambat. Pastikan detail dan daftar selalu sesuai pilihan terbaru.

## Bukti pengerjaan

- Perubahan Flutter dan berkas terkait
- Perintah uji dan hasil aktual
- Hasil uji integrasi atau bukti layar dengan data sintetis
- Hambatan atau kontrak yang masih ditunggu

Ikuti [panduan Kanban](../README.md). Status mengikuti lokasi berkas. Pertahankan nama berkas saat dipindah.
