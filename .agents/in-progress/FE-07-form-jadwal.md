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

- [x] Tampilkan kecamatan, luas, pilihan varietas dan rentang Katam yang sesuai. Jika belum tersedia, jelaskan alasannya dan tunda pembuatan jadwal.
- [x] Untuk HSS, tampilkan dan wajibkan tanggal semai yang tidak melewati tanggal tanam. Untuk HST, gunakan tanggal tanam sebagai dasar.
- [ ] Saat lahan atau varietas berganti, periksa ulang acuan serta tanggal dan hapus hasil pratinjau lama. Lanjutkan hanya dari isian yang sah.
- [ ] Ganti HST ke HSS tanpa tanggal semai. Pastikan pratinjau tertahan. Ganti kecamatan dan pastikan pedoman lama tidak dipakai.

## Bukti pengerjaan

- lib/features/petani/presentation/pages/plan.dart — Form memilih lahan, Katam padi sesuai kecamatan dan versi terverifikasi dengan tahap pemupukan. Pergantian pilihan menghapus tanggal.
- Dart format selesai. flutter test --no-pub lulus (5 tes termasuk test/plan_test.dart). flutter analyze --no-pub mengembalikan satu info bawaan di desa_pages.dart baris 406. Perbaikan berada di PR #6.
- Lahan kosong, HSS tanpa semai dan tanggal semai terlambat. RPC menerima Katam dan varietas terverifikasi pada lahan sementara.
- GET anonim ke planting_schedules ditolak dengan HTTP 401. SQL RLS diuji sebagai authenticated dengan identitas akun contoh dalam transaksi ROLLBACK. Login nyata melalui aplikasi belum diuji.
- [Contoh UI kelompok](../../docs/ui/planting-schedule.png) — Render widget 390 × 844 dari salinan gabungan lokal memakai data sintetis dan Segoe UI. Font Plus Jakarta Sans belum tersedia. Kesesuaian penuh pada perangkat belum diverifikasi.
- Peralihan antarwilayah dengan data terverifikasi belum diuji.

Ikuti [panduan Kanban](../README.md).
