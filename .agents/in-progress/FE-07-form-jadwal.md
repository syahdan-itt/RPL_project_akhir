# FE-07 Pilih lahan, acuan dan tanggal tanam

**Petani** — Saya ingin melihat rekomendasi waktu tanam yang sesuai dengan lahan dan varietas saya.

| Informasi | Rincian |
|---|---|
| Layar | PTN-06, Buat Jadwal Tanam |
| Kebutuhan | REQ-F-04, REQ-F-06 |
| Prioritas G2 v2 | Tidak ditetapkan di §1.3 |
| Rujukan | §1.3, §4.2.1, §6.1, diagram 04 dan 10 |
| Dependensi integrasi Flutter | FE-03 |
| Usulan branch baru | `feat/fe-07-form-jadwal` |
| PIC GitHub | @syahdan-itt |
| Branch aktif | feature/planting-schedule |

## Kontrak data dan batas tugas

Butuh data uji Katam terverifikasi dan versi acuan varietas terverifikasi yang tidak diarsipkan. Tidak harus menunggu UI desa.

## Kriteria penerimaan

- [ ] Tampilkan kecamatan, luas, pilihan varietas dan rentang Katam yang sesuai. Jika belum tersedia, jelaskan alasannya dan tunda pembuatan jadwal.
- [ ] Untuk HSS, tampilkan dan wajibkan tanggal semai yang tidak melewati tanggal tanam. Untuk HST, gunakan tanggal tanam sebagai dasar.
- [ ] Saat lahan atau varietas berganti, periksa ulang acuan serta tanggal dan hapus hasil pratinjau lama. Lanjutkan hanya dari isian yang sah.
- [ ] Ganti HST ke HSS tanpa tanggal semai. Pastikan pratinjau tertahan. Ganti kecamatan dan pastikan pedoman lama tidak dipakai.

## Bukti pengerjaan

- Perubahan Flutter dan berkas terkait
- Perintah uji dan hasil aktual
- Hasil uji integrasi atau bukti layar dengan data sintetis
- Hambatan atau kontrak yang masih ditunggu

Ikuti [panduan Kanban](../README.md). Status mengikuti lokasi berkas. Pertahankan nama berkas saat dipindah.
