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
| PIC GitHub | @yanuarizz |
| Branch aktif | feature/remaining-features |

## Kontrak data dan batas tugas

Layanan pembatalan harus menghentikan pengingat dan mempertahankan riwayat dalam satu transaksi.

## Kriteria penerimaan

- [ ] Terima pembatalan pada draf tersimpan, jadwal aktif atau yang sudah disesuaikan. Wajibkan alasan yang berisi teks.
- [ ] Jelaskan bahwa pengingat mendatang berhenti dan minta konfirmasi. Kembali dari dialog tidak mengirim perubahan.
- [ ] Sesudah sukses, tampilkan Dibatalkan, riwayat dan akses baca saja. Saat gagal, pertahankan status yang terakhir dikonfirmasi server.
- [ ] Uji alasan berisi spasi, batal dialog dan keberhasilan. Pastikan tidak ada tombol aktifkan kembali atau pengingat mendatang untuk jadwal batal.

## Bukti pengerjaan

- Backend diperbarui melalui plugin Supabase atas izin administrator pengguna.
- Migrasi `20261229025010`: `change_schedule` menerima pembatalan draf, termasuk tanpa baris panen. Alasan, kepemilikan, status akhir, riwayat, dan transaksi tetap diperiksa.
- Sumber: `docs/backend/fe14-draft-cancellation.sql`.
- Uji SQL aktual: `docs/backend/fe14-fe24-regression.sql`, 13 skenario gabungan lulus, 0 gagal. RPC diuji sebagai `authenticated` dengan identitas sintetis; seluruh fixture di-rollback dan diverifikasi tidak tersisa.
- Rincian: `docs/backend/README.md`. Ini bukti backend, bukan bukti alur Flutter.
- Belum selesai: integrasi UI pembatalan draf, widget test, Flutter analyze/test, dan pengujian perangkat. Checklist penerimaan tetap belum dicentang.

Ikuti [panduan Kanban](../README.md). Status mengikuti lokasi berkas. Pertahankan nama berkas saat dipindah.
