# FE-08 Tinjau estimasi panen dan kebutuhan pupuk

**Petani** — Saya ingin memeriksa tanggal panen, rencana kegiatan dan dosis sebelum menyimpan jadwal.

| Informasi | Rincian |
|---|---|
| Layar | PTN-06, pratinjau jadwal |
| Kebutuhan | REQ-F-04, REQ-F-06 |
| Prioritas G2 v2 | Tidak ditetapkan di §1.3 |
| Rujukan | §2.3.2, §3.1.3, §6.1, diagram 10 |
| Dependensi integrasi Flutter | FE-07 |
| Usulan branch baru | `feat/fe-08-pratinjau` |
| PIC GitHub | @syahdan-itt |
| Branch aktif | feature/planting-schedule |

## Kontrak data dan batas tugas

Kontrak CalendarService. Tampilkan hasil layanan atau gunakan perhitungan lokal untuk pratinjau sesuai arsitektur repo. Server memvalidasi saat simpan.

## Kriteria penerimaan

- [ ] Tampilkan lahan, varietas, versi, basis umur dan label Estimasi. Hari awal adalah hari ke-0. Estimasi berbasis HSS = tanggal semai + umur dalam hari. Estimasi berbasis HST = tanggal tanam + umur dalam hari.
- [ ] Tanggal pupuk = tanggal tanam + hari tahap. Kebutuhan kg = dosis kg/ha × luas jadwal dalam ha. Tampilkan satuan secara eksplisit.
- [ ] Pratinjau tidak menulis data. Pengguna bisa kembali memperbaiki formulir tanpa memulai siklus.
- [ ] Uji 1 Januari 2027 + 120 HSS = 1 Mei 2027 dan 15 Januari 2027 + 110 HST = 5 Mei 2027. Uji 50 kg/ha × 1,5 ha = 75 kg.

## Bukti pengerjaan

- Perubahan Flutter dan berkas terkait
- Perintah uji dan hasil aktual
- Hasil uji integrasi atau bukti layar dengan data sintetis
- Hambatan atau kontrak yang masih ditunggu

Ikuti [panduan Kanban](../README.md). Status mengikuti lokasi berkas. Pertahankan nama berkas saat dipindah.
