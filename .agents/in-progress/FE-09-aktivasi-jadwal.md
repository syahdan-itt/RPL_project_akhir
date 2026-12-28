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
- [x] Setelah konfirmasi, kirim hanya satu permintaan. Cegah ketukan berulang selama proses.
- [ ] Tampilkan status aktif hanya setelah konfirmasi server. Saat gagal atau acuan berubah, pertahankan isian dan izinkan muat ulang.
- [ ] Uji kembali tanpa simpan, draf tersimpan, ketuk ganda dan respons gagal. Periksa bahwa kegagalan tidak menampilkan siklus aktif.

## Bukti pengerjaan

- lib/features/petani/presentation/pages/plan.dart — Konfirmasi mengirim satu RPC plan_schedule dengan p_confirm=true. Detail dimuat melalui ID balasan.
- Dart format selesai. flutter test --no-pub lulus (5 tes termasuk test/plan_test.dart). flutter analyze --no-pub mengembalikan satu info bawaan di desa_pages.dart baris 406. Perbaikan berada di PR #6.
- Widget dengan respons tanpa ID menahan navigasi dan mengirim satu permintaan saat diketuk dua kali. SQL memastikan konfirmasi menghasilkan jadwal aktif, estimasi, riwayat dan kegiatan.
- GET anonim ke planting_schedules ditolak dengan HTTP 401. SQL RLS diuji sebagai authenticated dengan identitas akun contoh dalam transaksi ROLLBACK. Login nyata melalui aplikasi belum diuji.
- [Contoh UI kelompok](../../docs/ui/planting-schedule.png) — Render widget 390 × 844 dari salinan gabungan lokal memakai data sintetis dan Segoe UI. Font Plus Jakarta Sans belum tersedia. Kesesuaian penuh pada perangkat belum diverifikasi.
- RPC hanya mendukung pratinjau dan aktivasi. Draf persisten tidak tersedia. Tidak ada penulisan lintas tabel dari klien.

Ikuti [panduan Kanban](../README.md).
