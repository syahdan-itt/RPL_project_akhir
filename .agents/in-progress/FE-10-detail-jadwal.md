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

- [x] Tampilkan status draft, active, rescheduled, cancelled dan harvested dengan label Bahasa Indonesia. Pisahkan tanggal semai, tanam, estimasi dan realisasi.
- [ ] Tawarkan aktivasi atau pembatalan untuk draf tersimpan. Jurnal, ubah tanggal, pembatalan dan panen tersedia pada siklus aktif atau disesuaikan.
- [ ] Tampilkan riwayat perubahan beserta alasan dan tanggal. Siklus dibatalkan atau panen hanya dapat dibaca. Siklus baru memakai jadwal baru.
- [ ] Uji tombol pada kelima status dan akses langsung lewat rute. Aksi yang tidak sah tetap tertutup saat pengguna kembali ke layar lama.

## Bukti pengerjaan

- lib/features/petani/presentation/pages/plan.dart — Daftar dan detail membaca planting_schedules, harvests serta schedule_histories. Filter lima status dan tautan jurnal memakai ID.
- Dart format selesai. flutter test --no-pub lulus (5 tes termasuk test/plan_test.dart). flutter analyze --no-pub mengembalikan satu info bawaan di desa_pages.dart baris 406. Perbaikan berada di PR #6.
- Matriks aksi lima status. Hasil RPC terkonfirmasi memiliki baris harvests dan schedule_histories.
- GET anonim ke planting_schedules ditolak dengan HTTP 401. SQL RLS diuji sebagai authenticated dengan identitas akun contoh dalam transaksi ROLLBACK. Login nyata melalui aplikasi belum diuji.
- [Contoh UI kelompok](../../docs/ui/planting-schedule.png) — Render widget 390 × 844 dari salinan gabungan lokal memakai data sintetis dan Segoe UI. Font Plus Jakarta Sans belum tersedia. Kesesuaian penuh pada perangkat belum diverifikasi.
- Aktivasi dan pembatalan draf belum didukung. Tombol FE-13–15 dinonaktifkan sampai integrasi. Perlu uji rute langsung dan status berubah.

Ikuti [panduan Kanban](../README.md).
