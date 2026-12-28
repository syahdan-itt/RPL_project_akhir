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
| PIC GitHub | Belum ditugaskan |
| Branch aktif | Belum ditetapkan |

## Kontrak data dan batas tugas

notifications dan reminders. Pengiriman ke perangkat belum teruji. Penjadwalan dan pengiriman merupakan tanggung jawab layanan.

## Kriteria penerimaan

- [ ] Tampilkan hanya notifikasi pengguna aktif, termasuk perubahan jadwal tanpa reminder_id. Bedakan status sudah dan belum dibaca.
- [ ] Simpan read_at ketika dibaca, jangan menimpa sent_at. Buka detail hanya jika masih berhak. Tangani jadwal ditutup tanpa menampilkan aksi lama.
- [ ] Untuk uji integrasi, catat waktu tiba di perangkat terpisah dari waktu pengiriman. Tampilkan pengingat terbaru setelah jadwal diubah atau ditutup.
- [ ] Bandingkan nilai mutlak sent_at dikurangi remind_at. Selisih 60 detik memenuhi target dan 61 detik gagal. Jika waktu kirim belum tersedia, catat pengujian terhambat.

## Bukti pengerjaan

- Perubahan Flutter dan berkas terkait
- Perintah uji dan hasil aktual
- Hasil uji integrasi atau bukti layar dengan data sintetis
- Hambatan atau kontrak yang masih ditunggu

Ikuti [panduan Kanban](../README.md). Status mengikuti lokasi berkas. Pertahankan nama berkas saat dipindah.
