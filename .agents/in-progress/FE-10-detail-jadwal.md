# FE-10 Baca jadwal, estimasi dan riwayat

**Petani** — Saya ingin memahami status tiap siklus dan tindakan yang masih bisa dilakukan.

| Informasi | Rincian |
|---|---|
| Layar | Daftar dan detail jadwal |
| Kebutuhan | REQ-F-03 / UC-10 |
| Prioritas G2 v2 | Should |
| Rujukan | §3.1.3, §4.3, diagram 09, 13 dan 20 |
| Dependensi integrasi Flutter | FE-03 |
| Usulan branch baru | `feat/fe-10-detail-jadwal` |
| PIC GitHub | @syahdan-itt |
| Branch aktif | feature/planting-schedule |

## Kontrak data dan batas tugas

planting_schedules, schedule_histories dan harvests. Gunakan data contoh untuk kelima status sebelum integrasi.

## Kriteria penerimaan

- [ ] Tampilkan status draft, active, rescheduled, cancelled dan harvested dengan label Bahasa Indonesia. Pisahkan tanggal semai, tanam, estimasi dan realisasi.
- [ ] Tawarkan aktivasi atau pembatalan untuk draf tersimpan. Jurnal, ubah tanggal, pembatalan dan panen tersedia pada siklus aktif atau disesuaikan.
- [ ] Tampilkan riwayat perubahan beserta alasan dan tanggal. Siklus dibatalkan atau panen hanya dapat dibaca. Siklus baru memakai jadwal baru.
- [ ] Uji tombol pada kelima status dan akses langsung lewat rute. Aksi yang tidak sah tetap tertutup saat pengguna kembali ke layar lama.

## Bukti pengerjaan

- Perubahan Flutter dan berkas terkait
- Perintah uji dan hasil aktual
- Hasil uji integrasi atau bukti layar dengan data sintetis
- Hambatan atau kontrak yang masih ditunggu

Ikuti [panduan Kanban](../README.md). Status mengikuti lokasi berkas. Pertahankan nama berkas saat dipindah.
