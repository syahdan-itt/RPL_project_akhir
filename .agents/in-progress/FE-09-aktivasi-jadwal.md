# FE-09 Simpan draf dan konfirmasi jadwal

**Petani** — Saya ingin membedakan menyimpan rencana dan memulai siklus tanam.

| Informasi | Rincian |
|---|---|
| Layar | Konfirmasi jadwal dari PTN-06 |
| Kebutuhan | REQ-F-04, REQ-F-06 |
| Prioritas G2 v2 | Tidak ditetapkan di §1.3 |
| Rujukan | §4.2.1, §4.3, diagram 04, 09 dan 20 |
| Dependensi integrasi Flutter | FE-08 |
| Usulan branch baru | `feat/fe-09-aktivasi-jadwal` |
| PIC GitHub | @syahdan-itt |
| Branch aktif | feature/planting-schedule |

## Kontrak data dan batas tugas

Layanan transaksi jadwal masih dirancang. Gunakan kontrak yang sudah disepakati dan jangan merangkai beberapa penulisan dari Flutter.

## Kriteria penerimaan

- [ ] Keluar tanpa menyimpan tidak membuat baris. Draf lengkap yang disimpan belum mengaktifkan pengingat.
- [ ] Setelah konfirmasi, kirim hanya satu permintaan. Cegah ketukan berulang selama proses.
- [ ] Tampilkan status aktif hanya setelah konfirmasi server. Saat gagal atau acuan berubah, pertahankan isian dan izinkan muat ulang.
- [ ] Uji kembali tanpa simpan, draf tersimpan, ketuk ganda dan respons gagal. Periksa bahwa kegagalan tidak menampilkan siklus aktif.

## Bukti pengerjaan

- Perubahan Flutter dan berkas terkait
- Perintah uji dan hasil aktual
- Hasil uji integrasi atau bukti layar dengan data sintetis
- Hambatan atau kontrak yang masih ditunggu

Ikuti [panduan Kanban](../README.md). Status mengikuti lokasi berkas. Pertahankan nama berkas saat dipindah.
