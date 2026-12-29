# FE-23 Baca notifikasi dan buka kegiatan terkait

**Petani** — Saya ingin melihat pengingat yang masih relevan serta membedakan notifikasi yang sudah saya baca.

| Informasi | Rincian |
|---|---|
| Layar | PTN-14 |
| Kebutuhan | REQ-N-03 |
| Prioritas G2 v2 | Tidak ditetapkan di §1.3 |
| Rujukan | §1.3, §5.3, §6.2, DBML reminders dan notifications |
| Dependensi integrasi Flutter | FE-01 |
| Usulan branch baru | `feat/fe-23-notifikasi` |
| PIC GitHub | @yanuarizz |
| Branch aktif | feature/remaining-features |

## Kontrak data dan batas tugas

notifications dan reminders. Pengiriman ke perangkat belum teruji. Penjadwalan dan pengiriman merupakan tanggung jawab layanan.

## Kriteria penerimaan

- [ ] Tampilkan hanya notifikasi pengguna aktif, termasuk perubahan jadwal tanpa reminder_id. Bedakan status sudah dan belum dibaca.
- [ ] Simpan read_at ketika dibaca, jangan menimpa sent_at. Buka detail hanya jika masih berhak. Tangani jadwal ditutup tanpa menampilkan aksi lama.
- [ ] Untuk uji integrasi, catat waktu tiba di perangkat terpisah dari waktu pengiriman. Tampilkan pengingat terbaru setelah jadwal diubah atau ditutup.
- [ ] Bandingkan nilai mutlak sent_at dikurangi remind_at. Selisih 60 detik memenuhi target dan 61 detik gagal. Jika waktu kirim belum tersedia, catat pengujian terhambat.

## Bukti pengerjaan

- `notifications_page.dart` membaca notifikasi user sesi aktif, termasuk tanpa reminder. Penyimpanan baca hanya mengubah read_at; sent_at tetap dibaca dari reminders.
- Tujuan aktivitas/jadwal dibaca ulang sesuai RLS sebelum navigasi. Siklus ditutup diarahkan ke detail baca saja; tujuan yang hilang tidak membuka aksi lama.
- Waktu kirim layanan dibedakan dari kedatangan Realtime pada perangkat; jika waktu belum tersedia, UI menyatakan belum terukur.
- `flutter analyze --no-pub`: tanpa issue. `flutter test --no-pub`: 49 test lulus; tiga test FE-23 mencakup batas absolut 60/61 detik, null sent_at, baca sekali, notifikasi tanpa reminder dan tujuan tidak berhak.
- Pengiriman ke perangkat/target waktu produksi belum diklaim lulus dari mock; verifikasi Realtime nyata menyusul pada FE-24.

Ikuti [panduan Kanban](../README.md). Status mengikuti lokasi berkas. Pertahankan nama berkas saat dipindah.
