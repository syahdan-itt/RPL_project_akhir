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

- [x] Tampilkan lahan, varietas, versi, basis umur dan label Estimasi. Hari awal adalah hari ke-0. Estimasi berbasis HSS = tanggal semai + umur dalam hari. Estimasi berbasis HST = tanggal tanam + umur dalam hari.
- [x] Tanggal pupuk = tanggal tanam + hari tahap. Kebutuhan kg = dosis kg/ha × luas jadwal dalam ha. Tampilkan satuan secara eksplisit.
- [x] Pratinjau tidak menulis data. Pengguna bisa kembali memperbaiki formulir tanpa memulai siklus.
- [x] Uji 1 Januari 2027 + 120 HSS = 1 Mei 2027 dan 15 Januari 2027 + 110 HST = 5 Mei 2027. Uji 50 kg/ha × 1,5 ha = 75 kg.

## Bukti pengerjaan

- lib/features/petani/presentation/pages/plan.dart — Pratinjau memakai plan_schedule dengan p_confirm=false. Hasil dibandingkan dengan umur, luas dan tahap pemupukan.
- Dart format selesai. flutter test --no-pub lulus (5 tes termasuk test/plan_test.dart). flutter analyze --no-pub mengembalikan satu info bawaan di desa_pages.dart baris 406. Perbaikan berada di PR #6.
- 1 Januari + 120 HSS = 1 Mei, 15 Januari + 110 HST = 5 Mei 2027 dan 50 kg/ha × 1,5 ha = 75 kg. RPC tanpa konfirmasi tidak membuat baris jadwal.
- GET anonim ke planting_schedules ditolak dengan HTTP 401. SQL RLS diuji sebagai authenticated dengan identitas akun contoh dalam transaksi ROLLBACK. Login nyata melalui aplikasi belum diuji.
- [Contoh UI kelompok](../../docs/ui/planting-schedule.png) — Render widget 390 × 844 dari salinan gabungan lokal memakai data sintetis dan Segoe UI. Font Plus Jakarta Sans belum tersedia. Kesesuaian penuh pada perangkat belum diverifikasi.
- Belum dibandingkan langsung dari perangkat terautentikasi.

Ikuti [panduan Kanban](../README.md).
