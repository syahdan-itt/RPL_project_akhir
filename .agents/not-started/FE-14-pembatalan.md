# FE-14 Batalkan jadwal dengan alasan

**Petani** — Saya ingin membatalkan siklus tanpa kehilangan riwayat.

| Informasi | Rincian |
|---|---|
| Layar | PTN-08A |
| Kebutuhan | REQ-F-07 |
| Prioritas G2 v2 | Tidak ditetapkan di §1.3 |
| Rujukan | §1.3, §4.3, §5.3, diagram 09 |
| Dependensi integrasi Flutter | FE-10 |
| Usulan branch baru | `feat/fe-14-pembatalan` |
| PIC GitHub | Belum ditugaskan |
| Branch aktif | Belum ditetapkan |

## Kontrak data dan batas tugas

Layanan pembatalan harus menghentikan pengingat dan mempertahankan riwayat dalam satu transaksi.

## Kriteria penerimaan

- [ ] Terima pembatalan pada draf tersimpan, jadwal aktif atau yang sudah disesuaikan. Wajibkan alasan yang berisi teks.
- [ ] Jelaskan bahwa pengingat mendatang berhenti dan minta konfirmasi. Kembali dari dialog tidak mengirim perubahan.
- [ ] Sesudah sukses, tampilkan Dibatalkan, riwayat dan akses baca saja. Saat gagal, pertahankan status yang terakhir dikonfirmasi server.
- [ ] Uji alasan berisi spasi, batal dialog dan keberhasilan. Pastikan tidak ada tombol aktifkan kembali atau pengingat mendatang untuk jadwal batal.

## Bukti pengerjaan

- Perubahan Flutter dan berkas terkait
- Perintah uji dan hasil aktual
- Hasil uji integrasi atau bukti layar dengan data sintetis
- Hambatan atau kontrak yang masih ditunggu

Ikuti [panduan Kanban](../README.md). Status mengikuti lokasi berkas. Pertahankan nama berkas saat dipindah.
